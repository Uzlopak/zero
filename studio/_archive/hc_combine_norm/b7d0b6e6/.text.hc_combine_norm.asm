// hc_combine_norm(residual, block, inject, w, words, low, norms, width, streams, stride, epsilon): hc_combine
// and the next connection's hc_norm_f16 in one pass, bit for bit. One group of 128 (SIMD16) per (token, stream) row,
// row = token * streams + stream; width = 2048, so work-item `lane` holds values lane + 128j (j < 16) in registers.
//   residual[row][c] += block[token][c] * 2 / (1 + exp(-inject[token * stride + stream]))   (as hc_combine)
//   norms[row] = r = rsqrt(sum(x^2) / width + epsilon): each lane sums its 16 squares in order, then the subgroup
//   sum, then the eight subgroup sums in order through SLM (as hc_norm_f16)
//   words = (x * r) * w as FP16 pairs, and their FP16 rounding errors into low (hc_norm_f16 with flags bit 1). Pair
//   (2q, 2q + 1) is held by an even lane and the next one: for j, j + 1 the even lane packs the pair at j, the odd
//   lane the one at j + 1, taking the other value from its neighbour (shuffle xor 1).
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
(W)     mov (8|M0)               r55.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     cmp (16|M0)   (eq)f0.0   null<1>:d     r5.7<0;1,0>:d     0:w               {Compacted,A@1}
(W)     mov (1|M0)               r6.2<1>:d     r55.1<0;1,0>:d                   {I@3}
(f0.0)  goto (16|M0)                         L768                  L768                
// token = row / streams: unsigned division through the float reciprocal with a correction step (the branch
// above is the compiler's guard for streams == 0).
L344:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     mov (1|M0)               r2.3<1>:f     r5.7<0;1,0>:ud                   {A@1}
(W)     mov (1|M0)               r2.2<1>:f     r6.2<0;1,0>:ud                   {I@3}
(W)     mov (1|M0)               r6.3<1>:ud    r2.3<0;1,0>:f                    {F@2}
(W)     math.inv (1|M0)          r2.4<1>:f     r2.3<0;1,0>:f                    {$3}
(W)     add (1|M0)               r2.0<1>:d     r5.7<0;1,0>:d     -r6.3<0;1,0>:d   {I@1}
(W)     mov (1|M0)               r6.3<1>:f     0xB4C00000:f                               {Compacted,I@1}
(W)     mov (1|M0)               r6.4<1>:f     r2.0<0;1,0>:ud                   {Compacted,$3.dst}
(W)     mad (1|M0)               r2.5<1>:f     r2.4<0;0>:f       r6.3<0;0>:f       r2.4<0>:f        {F@2}
(W)     mov (1|M0)               r6.3<1>:ud    r2.2<0;1,0>:f                    {F@1}
(W)     mul (1|M0)               r2.4<1>:f     r2.2<0;1,0>:f     r2.5<0;1,0>:f   
(W)     add (1|M0)               r2.1<1>:d     r6.2<0;1,0>:d     -r6.3<0;1,0>:d   {I@1}
(W)     mov (1|M0)               r2.4<1>:ud    r2.4<0;1,0>:f                    {F@1}
(W)     mov (1|M0)               r6.5<1>:f     r2.1<0;1,0>:ud                   {I@2}
(W)     mov (1|M0)               r2.0<1>:f     r2.4<0;1,0>:ud                   {Compacted,I@1}
(W)     mad (1|M0)               r2.1<1>:f     r2.2<0;0>:f       r2.0<0;0>:f       -r2.3<0>:f       {F@1}
(W)     mad (1|M0)               r6.3<1>:f     r6.5<0;0>:f       r2.0<0;0>:f       -r6.4<0>:f      
(W)     add (1|M0)               r6.3<1>:f     r2.1<0;1,0>:f     r6.3<0;1,0>:f    {F@1}
(W)     mul (1|M0)               r2.0<1>:f     r2.5<0;1,0>:f     r6.3<0;1,0>:f    {F@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r2.1<1>:ud    r2.0<0;1,0>:f                    {A@1}
(W)     add (1|M0)               r2.0<1>:d     r2.1<0;1,0>:d     r2.4<0;1,0>:d    {I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.14<0;1,0>:uw  {Compacted,I@1}
(W)     mach (1|M0)              r2.0<1>:d     r2.0<0;1,0>:d     r5.7<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r6.3<1>:d     r6.2<0;1,0>:d     -r2.0<0;1,0>:d   {I@1}
(W)     cmp (1|M0)    (ge)f1.1   r6.3<1>:ud    r6.3<0;1,0>:ud    r5.7<0;1,0>:ud   {I@1}
(W)     add3 (1|M0)              r6.4<1>:d     r2.1<0;0>:d       r2.4<0;0>:d       -r6.3<0>:d       {I@1}
        goto (16|M0)                         L768                  L800                
L768:
        join (16|M0)                         L800                                
L784:
(W)     mov (1|M0)               r6.4<1>:d     -1:w                              
L800:
        join (16|M0)                         L816                                
L816:
(W)     mul (1|M0)               acc0.0<1>:d   r6.4<0;1,0>:d     r5.14<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r2.0<1>:d     r6.4<0;1,0>:d     r5.7<0;1,0>:d    {$0.dst}
(W)     mul (1|M0)               acc0.0<1>:d   r6.2<0;1,0>:d     r5.12<0;1,0>:uw 
(W)     mach (1|M0)              r118.0<1>:d   r6.2<0;1,0>:d     r5.6<0;1,0>:d   
(W)     mul (1|M0)               acc0.0<1>:d   r6.4<0;1,0>:d     r6.0<0;1,0>:uw   {Compacted}
(W)     mach (1|M0)              r6.0<1>:d     r6.4<0;1,0>:d     r6.0<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r6.3<1>:d     r6.2<0;1,0>:d     -r2.0<0;1,0>:d   {I@5}
(W)     add3 (1|M0)              r5.7<1>:d     r6.0<0;0>:d       r6.2<0;0>:d       -r2.0<0>:d       {I@2}
        mov (16|M0)              r14.0<1>:d    r1.0<1;1,0>:uw                  
(W)     shl (1|M0)               r6.0<1>:d     r5.7<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r3.1<1>:ud    r5.7<0;1,0>:ud    30:w               {$1.dst}
(W)     addc (1|M0)              r3.0<1>:ud    r6.0<0;1,0>:ud    r4.4<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r2.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r2.1<2>:ud    r6.0<0;0>:ud      r3.1<0;0>:ud      r4.5<0>:ud       {I@1}
// send: load inject[token * stride + stream].
(W)     send.ugm (1|M0)          r18      r2      null:0  0x0            0x02108580           {A@1,$4} // wr:1+0, rd:1; load.ugm.d32x1t.a64
        addc (8|M0)              r2.0<1>:ud    r118.0<0;1,0>:ud  r14.0<1;1,0>:ud  {AccWrEn,Compacted,$4.src}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r3.0<1>:ud    r118.0<0;1,0>:ud  r15.0<1;1,0>:ud  {AccWrEn}
        mov (8|M8)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        shl (16|M0)              r10.0<1>:d    r2.0<1;1,0>:d     2:w               {Compacted,I@2}
        shl (16|M0)              r8.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@2}
        shr (16|M0)              r2.0<1>:ud    r2.0<1;1,0>:ud    30:w              
        addc (8|M0)              r56.0<1>:ud   r10.0<1;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn,Compacted,I@3}
        or (16|M0)               r8.0<1>:d     r8.0<1;1,0>:d     r2.0<1;1,0>:d    {Compacted,I@2}
        add3 (8|M0)              r2.0<1>:ud    acc0.0<1;0>:ud    r8.0<1;0>:ud      r4.1<0>:ud       {I@1}
        addc (8|M8)              r57.0<1>:ud   r11.0<1;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn}
        mov (8|M0)               r78.0<2>:d    r56.0<1;1,0>:d                  
        add3 (8|M8)              r3.0<1>:ud    acc0.0<1;0>:ud    r9.0<1;0>:ud      r4.1<0>:ud      
(W)     mul (1|M0)               acc0.0<1>:d   r6.4<0;1,0>:d     r5.12<0;1,0>:uw 
(W)     mach (1|M0)              r6.0<1>:d     r6.4<0;1,0>:d     r5.6<0;1,0>:d   
        mov (8|M8)               r80.0<2>:d    r57.0<1;1,0>:d                   {I@5}
        addc (8|M0)              r12.0<1>:ud   r6.0<0;1,0>:ud    r14.0<1;1,0>:ud  {AccWrEn,Compacted,I@2}
        mov (8|M0)               r78.1<2>:d    r2.0<1;1,0>:d                   
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r13.0<1>:ud   r6.0<0;1,0>:ud    r15.0<1;1,0>:ud  {AccWrEn}
        mov (8|M8)               r80.1<2>:d    r3.0<1;1,0>:d                   
        mov (8|M8)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        shl (16|M0)              r14.0<1>:d    r12.0<1;1,0>:d    2:w               {Compacted,I@3}
        shl (16|M0)              r8.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@2}
        shr (16|M0)              r12.0<1>:ud   r12.0<1;1,0>:ud   30:w              
        addc (8|M0)              r60.0<1>:ud   r14.0<1;1,0>:ud   r4.2<0;1,0>:ud   {AccWrEn,Compacted,I@3}
        or (16|M0)               r8.0<1>:d     r8.0<1;1,0>:d     r12.0<1;1,0>:d   {Compacted,I@2}
        add3 (8|M0)              r58.0<1>:ud   acc0.0<1;0>:ud    r8.0<1;0>:ud      r4.3<0>:ud       {I@1}
        addc (8|M8)              r61.0<1>:ud   r15.0<1;1,0>:ud   r4.2<0;1,0>:ud   {AccWrEn}
        mov (8|M0)               r14.0<2>:d    r60.0<1;1,0>:d                  
        add3 (8|M8)              r59.0<1>:ud   acc0.0<1;0>:ud    r9.0<1;0>:ud      r4.3<0>:ud      
        mov (8|M8)               r16.0<2>:d    r61.0<1;1,0>:d                   {I@3}
        mov (8|M0)               r14.1<2>:d    r58.0<1;1,0>:d                  
        mov (8|M8)               r16.1<2>:d    r59.0<1;1,0>:d                   {I@3}
// send: load 16 values of the row (lane + 128j): the residual or the block.
        send.ugm (16|M0)         r10      r78     null:0  0x0            0x08200580           {$5} // wr:4+0, rd:2; load.ugm.d32.a64
// send: load 16 values of the row (lane + 128j): the residual or the block.
        send.ugm (16|M0)         r12      r14     null:0  0x0            0x08200580           {A@1,$6} // wr:4+0, rd:2; load.ugm.d32.a64
        addc (8|M0)              r14.0<1>:ud   r56.0<1;1,0>:ud   0x200:ud              {AccWrEn,Compacted,$6.src}
(W)     mul (1|M0)               r5.7<1>:f     r18.0<0;1,0>:f    -1.442695e+00:f               {$4.dst}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
(W)     rndz (1|M0)              r7.0<1>:f     r5.7<0;1,0>:f                    {Compacted,F@1}
(W)     mov (1|M0)               r5.7<1>:f     0xBF317200:f                              
        add (8|M0)               r74.1<2>:ud   r8.0<1;1,0>:ud    r2.0<1;1,0>:ud   {Compacted,I@1}
(W)     mad (1|M0)               r6.0<1>:f     -r18.0<0;0>:f     r5.7<0;0>:f       r7.0<0>:f        {F@1}
(W)     mov (1|M0)               r5.7<1>:f     0xB5BFBE8E:f                              
        mov (8|M0)               r74.0<2>:d    r14.0<1;1,0>:d                  
(W)     mad (1|M0)               r5.7<1>:f     r6.0<0;0>:f       r5.7<0;0>:f       r7.0<0>:f        {F@1}
        sync.nop                             null                             {Compacted,I@1}
// gate = 2 / (1 + exp(-inject)): the precise exp as two native exp2 halves, then the reciprocal (math.inv).
(W)     math.exp (1|M0)          r14.0<1>:f    r7.0<0;1,0>:f                    {$7}
(W)     mul (1|M0)               r7.1<1>:f     r5.7<0;1,0>:f     1.442695e+00:f               {F@1}
(W)     cmp (1|M0)    (gt)f1.0   null<1>:f     r18.0<0;1,0>:f    105.0:f              
(W)     math.exp (1|M0)          r14.1<1>:f    r7.1<0;1,0>:f                    {@2,$8}
        sync.nop                             null                             {Compacted,$8.dst}
(W)     mul (1|M0)               r5.7<1>:f     r14.0<0;1,0>:f    r14.1<0;1,0>:f   {$7.dst}
(W)     cmp (1|M0)    (lt)f0.1   null<1>:f     r18.0<0;1,0>:f    -105.0:f              
(W)     add (1|M0)               r6.0<1>:f     r5.7<0;1,0>:f     1.0:f               {Compacted,F@2}
(W)     mov (1|M0)               r5.7<1>:f     0x4F800000:f                               {Compacted}
(W)     and (1|M0)    (eq)f1.1   r6.5<1>:d     r6.0<0;1,0>:d     2139095040:d               {F@2}
(W)     and (1|M0)    (eq)f0.0   null<1>:d     r6.0<0;1,0>:d     8388607:d              
        addc (8|M8)              r15.0<1>:ud   r57.0<1;1,0>:ud   0x200:ud              {AccWrEn}
(W&f1.1) sel (1|M0)              r5.7<1>:f     r5.7<0;1,0>:f     1.0:f               {F@1}
(W)     cmp (1|M0)    (ge)f1.1   null<1>:ud    r6.5<0;1,0>:ud    0x64000000:ud              {A@1}
(W&~f0.0) cmp (1|M0)  (eq)f0.0   null<1>:d     r6.5<0;1,0>:d     0:w              
        mov (8|M8)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r16.0<1>:ud   r60.0<1;1,0>:ud   0x200:ud              {AccWrEn,Compacted}
(W&~f1.1) sel (1|M0)             r6.4<1>:f     r5.7<0;1,0>:f     0x2F800000:f              
(W)     not (1|M0)               f1.1<1>:uw    f0.0<0;1,0>:uw                   {Compacted,F@1}
(W)     mul (1|M0)               r5.7<1>:f     r6.0<0;1,0>:f     r6.4<0;1,0>:f   
        add (8|M8)               r76.1<2>:ud   r8.0<1;1,0>:ud    r3.0<1;1,0>:ud   {Compacted,I@3}
        sync.nop                             null                             {Compacted,F@1}
(W)     math.inv (1|M0)          r5.7<1>:f     r5.7<0;1,0>:f                    {$9}
(W)     mul (1|M0)               r5.7<1>:f     r5.7<0;1,0>:f     2.0:f               {$9.dst}
        mov (8|M8)               r76.0<2>:d    r15.0<1;1,0>:d                  
(W)     mul (1|M0)               r6.4<1>:f     r5.7<0;1,0>:f     r6.4<0;1,0>:f    {F@1}
(W)     mov (1|M0)               r5.7<1>:f     2.0:f                               {Compacted}
// send: load 16 values of the row (lane + 128j): the residual or the block.
        send.ugm (16|M0)         r8       r74     null:0  0x0            0x08200580           {A@1,$10} // wr:4+0, rd:2; load.ugm.d32.a64
(W&f1.1) cmp (1|M0)   (eq)f1.1   null<1>:f     r5.7<0;1,0>:f     r6.0<0;1,0>:f    {F@1}
(W&~f1.1) sel (1|M0)             r5.7<1>:f     r6.4<0;1,0>:f     1.0:f              
(W&~f1.0) sel (1|M0)             r5.7<1>:f     r5.7<0;1,0>:f     2.0:f               {F@1}
(W&~f0.1) sel (1|M0)             r5.7<1>:f     r5.7<0;1,0>:f     0.0:f               {F@1}
        sync.allwr                           ($5,$6)                
        mad (16|M0)              r86.0<1>:f    r10.0<1;0>:f      r12.0<1;0>:f      r5.7<0>:f        {Compacted,F@1}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,F@1}
        addc (8|M8)              r17.0<1>:ud   r61.0<1;1,0>:ud   0x200:ud              {AccWrEn}
        add (8|M0)               r12.1<2>:ud   r10.0<1;1,0>:ud   r58.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r12.0<2>:d    r16.0<1;1,0>:d                  
        add (8|M8)               r14.1<2>:ud   r10.0<1;1,0>:ud   r59.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r14.0<2>:d    r17.0<1;1,0>:d                  
// send: load 16 values of the row (lane + 128j): the residual or the block.
        send.ugm (16|M0)         r10      r12     null:0  0x0            0x08200580           {A@1,$11} // wr:4+0, rd:2; load.ugm.d32.a64
        addc (8|M0)              r14.0<1>:ud   r56.0<1;1,0>:ud   0x400:ud              {AccWrEn,Compacted,$11.src}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r15.0<1>:ud   r57.0<1;1,0>:ud   0x400:ud              {AccWrEn}
        add (8|M0)               r70.1<2>:ud   r12.0<1;1,0>:ud   r2.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M8)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r18.0<1>:ud   r60.0<1;1,0>:ud   0x400:ud              {AccWrEn,Compacted}
        add (8|M8)               r72.1<2>:ud   r12.0<1;1,0>:ud   r3.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r19.0<1>:ud   r61.0<1;1,0>:ud   0x400:ud              {AccWrEn}
        add (8|M0)               r12.1<2>:ud   r16.0<1;1,0>:ud   r58.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r70.0<2>:d    r14.0<1;1,0>:d                  
        mov (8|M8)               r72.0<2>:d    r15.0<1;1,0>:d                  
        mov (8|M0)               r12.0<2>:d    r18.0<1;1,0>:d                  
        add (8|M8)               r14.1<2>:ud   r16.0<1;1,0>:ud   r59.0<1;1,0>:ud  {Compacted,I@4}
        mov (8|M8)               r14.0<2>:d    r19.0<1;1,0>:d                  
// send: load 16 values of the row (lane + 128j): the residual or the block.
        send.ugm (16|M0)         r20      r70     null:0  0x0            0x08200580           {A@4,$12} // wr:4+0, rd:2; load.ugm.d32.a64
// send: load 16 values of the row (lane + 128j): the residual or the block.
        send.ugm (16|M0)         r16      r12     null:0  0x0            0x08200580           {A@1,$13} // wr:4+0, rd:2; load.ugm.d32.a64
        addc (8|M0)              r14.0<1>:ud   r56.0<1;1,0>:ud   0x600:ud              {AccWrEn,Compacted,$13.src}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r15.0<1>:ud   r57.0<1;1,0>:ud   0x600:ud              {AccWrEn}
        add (8|M0)               r66.1<2>:ud   r12.0<1;1,0>:ud   r2.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M8)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r66.0<2>:d    r14.0<1;1,0>:d                  
        add (8|M8)               r68.1<2>:ud   r12.0<1;1,0>:ud   r3.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M8)               r68.0<2>:d    r15.0<1;1,0>:d                  
// send: load 16 values of the row (lane + 128j): the residual or the block.
        send.ugm (16|M0)         r14      r66     null:0  0x0            0x08200580           {A@1,$14} // wr:4+0, rd:2; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$11.dst}
        mad (16|M0)              r82.0<1>:f    r8.0<1;0>:f       r10.0<1;0>:f      r5.7<0>:f        {Compacted,$10.dst}
        sync.nop                             null                             {Compacted,$13.dst}
        mad (16|M0)              r90.0<1>:f    r20.0<1;0>:f      r16.0<1;0>:f      r5.7<0>:f        {Compacted,$12.dst}
        addc (8|M0)              r16.0<1>:ud   r60.0<1;1,0>:ud   0x600:ud              {AccWrEn,Compacted,F@1}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r17.0<1>:ud   r61.0<1;1,0>:ud   0x600:ud              {AccWrEn}
        add (8|M0)               r7.1<2>:ud    r12.0<1;1,0>:ud   r58.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r7.0<2>:d     r16.0<1;1,0>:d                  
        add (8|M8)               r9.1<2>:ud    r12.0<1;1,0>:ud   r59.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r9.0<2>:d     r17.0<1;1,0>:d                  
// send: load 16 values of the row (lane + 128j): the residual or the block.
        send.ugm (16|M0)         r12      r7      null:0  0x0            0x08200580           {A@1,$15} // wr:4+0, rd:2; load.ugm.d32.a64
        addc (8|M0)              r10.0<1>:ud   r56.0<1;1,0>:ud   0x800:ud              {AccWrEn,Compacted,$15.src}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r57.0<1;1,0>:ud   0x800:ud              {AccWrEn}
        add (8|M0)               r47.1<2>:ud   r8.0<1;1,0>:ud    r2.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M8)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r18.0<1>:ud   r60.0<1;1,0>:ud   0x800:ud              {AccWrEn,Compacted}
        add (8|M8)               r49.1<2>:ud   r8.0<1;1,0>:ud    r3.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r19.0<1>:ud   r61.0<1;1,0>:ud   0x800:ud              {AccWrEn}
        add (8|M0)               r7.1<2>:ud    r16.0<1;1,0>:ud   r58.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r47.0<2>:d    r10.0<1;1,0>:d                  
        mov (8|M8)               r49.0<2>:d    r11.0<1;1,0>:d                  
        mov (8|M0)               r7.0<2>:d     r18.0<1;1,0>:d                  
        add (8|M8)               r9.1<2>:ud    r16.0<1;1,0>:ud   r59.0<1;1,0>:ud  {Compacted,I@4}
        mov (8|M8)               r9.0<2>:d     r19.0<1;1,0>:d                  
// send: load 16 values of the row (lane + 128j): the residual or the block.
        send.ugm (16|M0)         r20      r47     null:0  0x0            0x08200580           {A@4,$0} // wr:4+0, rd:2; load.ugm.d32.a64
// send: load 16 values of the row (lane + 128j): the residual or the block.
        send.ugm (16|M0)         r16      r7      null:0  0x0            0x08200580           {A@1,$1} // wr:4+0, rd:2; load.ugm.d32.a64
        addc (8|M0)              r10.0<1>:ud   r56.0<1;1,0>:ud   0xA00:ud              {AccWrEn,Compacted,$1.src}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r57.0<1;1,0>:ud   0xA00:ud              {AccWrEn}
        add (8|M0)               r43.1<2>:ud   r8.0<1;1,0>:ud    r2.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M8)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r43.0<2>:d    r10.0<1;1,0>:d                  
        add (8|M8)               r45.1<2>:ud   r8.0<1;1,0>:ud    r3.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M8)               r45.0<2>:d    r11.0<1;1,0>:d                  
// send: load 16 values of the row (lane + 128j): the residual or the block.
        send.ugm (16|M0)         r18      r43     null:0  0x0            0x08200580           {A@1,$2} // wr:4+0, rd:2; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$15.dst}
        mad (16|M0)              r84.0<1>:f    r14.0<1;0>:f      r12.0<1;0>:f      r5.7<0>:f        {Compacted,$14.dst}
        addc (8|M0)              r14.0<1>:ud   r60.0<1;1,0>:ud   0xA00:ud              {AccWrEn,Compacted,F@1}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r15.0<1>:ud   r61.0<1;1,0>:ud   0xA00:ud              {AccWrEn}
        add (8|M0)               r7.1<2>:ud    r12.0<1;1,0>:ud   r58.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r7.0<2>:d     r14.0<1;1,0>:d                  
        add (8|M8)               r9.1<2>:ud    r12.0<1;1,0>:ud   r59.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r9.0<2>:d     r15.0<1;1,0>:d                  
// send: load 16 values of the row (lane + 128j): the residual or the block.
        send.ugm (16|M0)         r12      r7      null:0  0x0            0x08200580           {A@1,$3} // wr:4+0, rd:2; load.ugm.d32.a64
        addc (8|M0)              r10.0<1>:ud   r56.0<1;1,0>:ud   0xC00:ud              {AccWrEn,Compacted,$3.src}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r57.0<1;1,0>:ud   0xC00:ud              {AccWrEn}
        add (8|M0)               r39.1<2>:ud   r8.0<1;1,0>:ud    r2.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M8)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r14.0<1>:ud   r60.0<1;1,0>:ud   0xC00:ud              {AccWrEn,Compacted}
        sync.nop                             null                             {Compacted,$1.dst}
        mad (16|M0)              r94.0<1>:f    r20.0<1;0>:f      r16.0<1;0>:f      r5.7<0>:f        {Compacted,$0.dst}
        mov (8|M0)               r20.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,F@1}
        addc (8|M8)              r15.0<1>:ud   r61.0<1;1,0>:ud   0xC00:ud              {AccWrEn}
        add (8|M8)               r41.1<2>:ud   r8.0<1;1,0>:ud    r3.0<1;1,0>:ud   {Compacted,I@4}
        add (8|M0)               r7.1<2>:ud    r20.0<1;1,0>:ud   r58.0<1;1,0>:ud  {Compacted,I@3}
        mov (8|M8)               r20.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r39.0<2>:d    r10.0<1;1,0>:d                  
        mov (8|M8)               r41.0<2>:d    r11.0<1;1,0>:d                  
        mov (8|M0)               r7.0<2>:d     r14.0<1;1,0>:d                  
        add (8|M8)               r9.1<2>:ud    r20.0<1;1,0>:ud   r59.0<1;1,0>:ud  {Compacted,I@4}
        mov (8|M8)               r9.0<2>:d     r15.0<1;1,0>:d                  
// send: load 16 values of the row (lane + 128j): the residual or the block.
        send.ugm (16|M0)         r16      r39     null:0  0x0            0x08200580           {A@4,$4} // wr:4+0, rd:2; load.ugm.d32.a64
// send: load 16 values of the row (lane + 128j): the residual or the block.
        send.ugm (16|M0)         r14      r7      null:0  0x0            0x08200580           {A@1,$5} // wr:4+0, rd:2; load.ugm.d32.a64
        addc (8|M0)              r8.0<1>:ud    r56.0<1;1,0>:ud   0xE00:ud              {AccWrEn,Compacted,$5.src}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r9.0<1>:ud    r57.0<1;1,0>:ud   0xE00:ud              {AccWrEn}
        add (8|M0)               r35.1<2>:ud   r10.0<1;1,0>:ud   r2.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M8)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r35.0<2>:d    r8.0<1;1,0>:d                   
        add (8|M8)               r37.1<2>:ud   r10.0<1;1,0>:ud   r3.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M8)               r37.0<2>:d    r9.0<1;1,0>:d                   
// send: load 16 values of the row (lane + 128j): the residual or the block.
        send.ugm (16|M0)         r20      r35     null:0  0x0            0x08200580           {A@1,$6} // wr:4+0, rd:2; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$3.dst}
        mad (16|M0)              r88.0<1>:f    r18.0<1;0>:f      r12.0<1;0>:f      r5.7<0>:f        {Compacted,$2.dst}
        addc (8|M0)              r12.0<1>:ud   r60.0<1;1,0>:ud   0xE00:ud              {AccWrEn,Compacted,F@1}
        sync.nop                             null                             {Compacted,$5.dst}
        mad (16|M0)              r98.0<1>:f    r16.0<1;0>:f      r14.0<1;0>:f      r5.7<0>:f        {Compacted,$4.dst}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,F@1}
        addc (8|M8)              r13.0<1>:ud   r61.0<1;1,0>:ud   0xE00:ud              {AccWrEn}
        add (8|M0)               r7.1<2>:ud    r14.0<1;1,0>:ud   r58.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r7.0<2>:d     r12.0<1;1,0>:d                  
        add (8|M8)               r9.1<2>:ud    r14.0<1;1,0>:ud   r59.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r9.0<2>:d     r13.0<1;1,0>:d                  
// send: load 16 values of the row (lane + 128j): the residual or the block.
        send.ugm (16|M0)         r16      r7      null:0  0x0            0x08200580           {A@1,$7} // wr:4+0, rd:2; load.ugm.d32.a64
        addc (8|M0)              r8.0<1>:ud    r56.0<1;1,0>:ud   0x1000:ud              {AccWrEn,$7.src}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r9.0<1>:ud    r57.0<1;1,0>:ud   0x1000:ud              {AccWrEn}
        add (8|M0)               r31.1<2>:ud   r10.0<1;1,0>:ud   r2.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M8)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r12.0<1>:ud   r60.0<1;1,0>:ud   0x1000:ud              {AccWrEn}
        mov (8|M0)               r31.0<2>:d    r8.0<1;1,0>:d                   
        mov (8|M0)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r13.0<1>:ud   r61.0<1;1,0>:ud   0x1000:ud              {AccWrEn}
        add (8|M0)               r7.1<2>:ud    r18.0<1;1,0>:ud   r58.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M8)               r33.1<2>:ud   r10.0<1;1,0>:ud   r3.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r7.0<2>:d     r12.0<1;1,0>:d                  
        mov (8|M8)               r33.0<2>:d    r9.0<1;1,0>:d                   
        add (8|M8)               r9.1<2>:ud    r18.0<1;1,0>:ud   r59.0<1;1,0>:ud  {Compacted,I@4}
        mov (8|M8)               r9.0<2>:d     r13.0<1;1,0>:d                  
// send: load 16 values of the row (lane + 128j): the residual or the block.
        send.ugm (16|M0)         r14      r31     null:0  0x0            0x08200580           {A@3,$8} // wr:4+0, rd:2; load.ugm.d32.a64
// send: load 16 values of the row (lane + 128j): the residual or the block.
        send.ugm (16|M0)         r12      r7      null:0  0x0            0x08200580           {A@1,$9} // wr:4+0, rd:2; load.ugm.d32.a64
        addc (8|M0)              r8.0<1>:ud    r56.0<1;1,0>:ud   0x1200:ud              {AccWrEn,$9.src}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r9.0<1>:ud    r57.0<1;1,0>:ud   0x1200:ud              {AccWrEn}
        add (8|M0)               r27.1<2>:ud   r10.0<1;1,0>:ud   r2.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M8)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r27.0<2>:d    r8.0<1;1,0>:d                   
        add (8|M8)               r29.1<2>:ud   r10.0<1;1,0>:ud   r3.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M8)               r29.0<2>:d    r9.0<1;1,0>:d                   
// send: load 16 values of the row (lane + 128j): the residual or the block.
        send.ugm (16|M0)         r62      r27     null:0  0x0            0x08200580           {A@1,$10} // wr:4+0, rd:2; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$7.dst}
        mad (16|M0)              r92.0<1>:f    r20.0<1;0>:f      r16.0<1;0>:f      r5.7<0>:f        {Compacted,$6.dst}
        sync.nop                             null                             {Compacted,$9.dst}
        mad (16|M0)              r102.0<1>:f   r14.0<1;0>:f      r12.0<1;0>:f      r5.7<0>:f        {Compacted,$8.dst}
        addc (8|M0)              r12.0<1>:ud   r60.0<1;1,0>:ud   0x1200:ud              {AccWrEn,F@1}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r13.0<1>:ud   r61.0<1;1,0>:ud   0x1200:ud              {AccWrEn}
        add (8|M0)               r7.1<2>:ud    r14.0<1;1,0>:ud   r58.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r7.0<2>:d     r12.0<1;1,0>:d                  
        add (8|M8)               r9.1<2>:ud    r14.0<1;1,0>:ud   r59.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r9.0<2>:d     r13.0<1;1,0>:d                  
// send: load 16 values of the row (lane + 128j): the residual or the block.
        send.ugm (16|M0)         r52      r7      null:0  0x0            0x08200580           {A@1,$11} // wr:4+0, rd:2; load.ugm.d32.a64
        addc (8|M0)              r8.0<1>:ud    r56.0<1;1,0>:ud   0x1400:ud              {AccWrEn,$11.src}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r9.0<1>:ud    r57.0<1;1,0>:ud   0x1400:ud              {AccWrEn}
        add (8|M0)               r23.1<2>:ud   r10.0<1;1,0>:ud   r2.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M8)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r12.0<1>:ud   r60.0<1;1,0>:ud   0x1400:ud              {AccWrEn}
        mov (8|M0)               r23.0<2>:d    r8.0<1;1,0>:d                   
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r13.0<1>:ud   r61.0<1;1,0>:ud   0x1400:ud              {AccWrEn}
        add (8|M0)               r7.1<2>:ud    r14.0<1;1,0>:ud   r58.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M8)               r25.1<2>:ud   r10.0<1;1,0>:ud   r3.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r7.0<2>:d     r12.0<1;1,0>:d                  
        mov (8|M8)               r25.0<2>:d    r9.0<1;1,0>:d                   
        add (8|M8)               r9.1<2>:ud    r14.0<1;1,0>:ud   r59.0<1;1,0>:ud  {Compacted,I@4}
        mov (8|M8)               r9.0<2>:d     r13.0<1;1,0>:d                  
// send: load 16 values of the row (lane + 128j): the residual or the block.
        send.ugm (16|M0)         r16      r23     null:0  0x0            0x08200580           {A@3,$12} // wr:4+0, rd:2; load.ugm.d32.a64
// send: load 16 values of the row (lane + 128j): the residual or the block.
        send.ugm (16|M0)         r12      r7      null:0  0x0            0x08200580           {A@1,$13} // wr:4+0, rd:2; load.ugm.d32.a64
        addc (8|M0)              r8.0<1>:ud    r56.0<1;1,0>:ud   0x1600:ud              {AccWrEn,$13.src}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r9.0<1>:ud    r57.0<1;1,0>:ud   0x1600:ud              {AccWrEn}
        add (8|M0)               r19.1<2>:ud   r10.0<1;1,0>:ud   r2.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M8)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r19.0<2>:d    r8.0<1;1,0>:d                   
        add (8|M8)               r21.1<2>:ud   r10.0<1;1,0>:ud   r3.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M8)               r21.0<2>:d    r9.0<1;1,0>:d                   
// send: load 16 values of the row (lane + 128j): the residual or the block.
        send.ugm (16|M0)         r106     r19     null:0  0x0            0x08200580           {A@1,$14} // wr:4+0, rd:2; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$11.dst}
        mad (16|M0)              r96.0<1>:f    r62.0<1;0>:f      r52.0<1;0>:f      r5.7<0>:f        {Compacted,$10.dst}
        sync.nop                             null                             {Compacted,$13.dst}
        mad (16|M0)              r104.0<1>:f   r16.0<1;0>:f      r12.0<1;0>:f      r5.7<0>:f        {Compacted,$12.dst}
        addc (8|M0)              r12.0<1>:ud   r60.0<1;1,0>:ud   0x1600:ud              {AccWrEn,F@1}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r13.0<1>:ud   r61.0<1;1,0>:ud   0x1600:ud              {AccWrEn}
        add (8|M0)               r7.1<2>:ud    r14.0<1;1,0>:ud   r58.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r7.0<2>:d     r12.0<1;1,0>:d                  
        add (8|M8)               r9.1<2>:ud    r14.0<1;1,0>:ud   r59.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r9.0<2>:d     r13.0<1;1,0>:d                  
// send: load 16 values of the row (lane + 128j): the residual or the block.
        send.ugm (16|M0)         r100     r7      null:0  0x0            0x08200580           {A@1,$15} // wr:4+0, rd:2; load.ugm.d32.a64
        addc (8|M0)              r8.0<1>:ud    r56.0<1;1,0>:ud   0x1800:ud              {AccWrEn,$15.src}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r9.0<1>:ud    r57.0<1;1,0>:ud   0x1800:ud              {AccWrEn}
        add (8|M0)               r15.1<2>:ud   r10.0<1;1,0>:ud   r2.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M8)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r52.0<1>:ud   r60.0<1;1,0>:ud   0x1800:ud              {AccWrEn}
        mov (8|M0)               r15.0<2>:d    r8.0<1;1,0>:d                   
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r53.0<1>:ud   r61.0<1;1,0>:ud   0x1800:ud              {AccWrEn}
        add (8|M0)               r7.1<2>:ud    r12.0<1;1,0>:ud   r58.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M8)               r17.1<2>:ud   r10.0<1;1,0>:ud   r3.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r7.0<2>:d     r52.0<1;1,0>:d                  
        mov (8|M8)               r17.0<2>:d    r9.0<1;1,0>:d                   
        add (8|M8)               r9.1<2>:ud    r12.0<1;1,0>:ud   r59.0<1;1,0>:ud  {Compacted,I@4}
        mov (8|M8)               r9.0<2>:d     r53.0<1;1,0>:d                  
// send: load 16 values of the row (lane + 128j): the residual or the block.
        send.ugm (16|M0)         r64      r15     null:0  0x0            0x08200580           {A@3,$0} // wr:4+0, rd:2; load.ugm.d32.a64
// send: load 16 values of the row (lane + 128j): the residual or the block.
        send.ugm (16|M0)         r62      r7      null:0  0x0            0x08200580           {A@1,$1} // wr:4+0, rd:2; load.ugm.d32.a64
        addc (8|M0)              r52.0<1>:ud   r56.0<1;1,0>:ud   0x1A00:ud              {AccWrEn}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,$1.src}
        addc (8|M8)              r53.0<1>:ud   r57.0<1;1,0>:ud   0x1A00:ud              {AccWrEn}
        add (8|M0)               r11.1<2>:ud   r8.0<1;1,0>:ud    r2.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M8)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r11.0<2>:d    r52.0<1;1,0>:d                  
        add (8|M8)               r13.1<2>:ud   r8.0<1;1,0>:ud    r3.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M8)               r13.0<2>:d    r53.0<1;1,0>:d                  
// send: load 16 values of the row (lane + 128j): the residual or the block.
        send.ugm (16|M0)         r116     r11     null:0  0x0            0x08200580           {A@1,$2} // wr:4+0, rd:2; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$15.dst}
        mad (16|M0)              r100.0<1>:f   r106.0<1;0>:f     r100.0<1;0>:f     r5.7<0>:f        {Compacted,$14.dst}
        sync.nop                             null                             {Compacted,$1.dst}
        mad (16|M0)              r108.0<1>:f   r64.0<1;0>:f      r62.0<1;0>:f      r5.7<0>:f        {Compacted,$0.dst}
        addc (8|M0)              r62.0<1>:ud   r60.0<1;1,0>:ud   0x1A00:ud              {AccWrEn,F@1}
        mov (8|M0)               r52.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r63.0<1>:ud   r61.0<1;1,0>:ud   0x1A00:ud              {AccWrEn}
        add (8|M0)               r7.1<2>:ud    r52.0<1;1,0>:ud   r58.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r52.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r7.0<2>:d     r62.0<1;1,0>:d                  
        addc (8|M0)              r62.0<1>:ud   r56.0<1;1,0>:ud   0x1C00:ud              {AccWrEn}
        add (8|M8)               r9.1<2>:ud    r52.0<1;1,0>:ud   r59.0<1;1,0>:ud  {Compacted,I@3}
        mov (8|M8)               r9.0<2>:d     r63.0<1;1,0>:d                  
        mov (8|M0)               r52.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r63.0<1>:ud   r57.0<1;1,0>:ud   0x1C00:ud              {AccWrEn}
// send: load 16 values of the row (lane + 128j): the residual or the block.
        send.ugm (16|M0)         r114     r7      null:0  0x0            0x08200580           {A@3,$3} // wr:4+0, rd:2; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$3.src}
        add (8|M0)               r7.1<2>:ud    r52.0<1;1,0>:ud   r2.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M8)               r52.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r64.0<1>:ud   r60.0<1;1,0>:ud   0x1C00:ud              {AccWrEn}
        mov (8|M0)               r7.0<2>:d     r62.0<1;1,0>:d                  
        mov (8|M0)               r62.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r65.0<1>:ud   r61.0<1;1,0>:ud   0x1C00:ud              {AccWrEn}
        add (8|M8)               r9.1<2>:ud    r52.0<1;1,0>:ud   r3.0<1;1,0>:ud   {Compacted,I@5}
        add (8|M0)               r51.1<2>:ud   r62.0<1;1,0>:ud   r58.0<1;1,0>:ud  {Compacted,I@3}
        mov (8|M8)               r62.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M8)               r9.0<2>:d     r63.0<1;1,0>:d                  
        mov (8|M0)               r51.0<2>:d    r64.0<1;1,0>:d                  
        add (8|M8)               r53.1<2>:ud   r62.0<1;1,0>:ud   r59.0<1;1,0>:ud  {Compacted,I@3}
        mov (8|M8)               r53.0<2>:d    r65.0<1;1,0>:d                  
// send: load 16 values of the row (lane + 128j): the residual or the block.
        send.ugm (16|M0)         r110     r7      null:0  0x0            0x08200580           {A@4,$4} // wr:4+0, rd:2; load.ugm.d32.a64
// send: load 16 values of the row (lane + 128j): the residual or the block.
        send.ugm (16|M0)         r106     r51     null:0  0x0            0x08200580           {A@1,$5} // wr:4+0, rd:2; load.ugm.d32.a64
        addc (8|M0)              r64.0<1>:ud   r56.0<1;1,0>:ud   0x1E00:ud              {AccWrEn}
        mov (8|M0)               r62.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r65.0<1>:ud   r57.0<1;1,0>:ud   0x1E00:ud              {AccWrEn}
        sync.nop                             null                             {Compacted,$5.src}
        add (8|M0)               r51.1<2>:ud   r62.0<1;1,0>:ud   r2.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M8)               r56.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r51.0<2>:d    r64.0<1;1,0>:d                  
        add (8|M8)               r53.1<2>:ud   r56.0<1;1,0>:ud   r3.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M8)               r53.0<2>:d    r65.0<1;1,0>:d                  
// send: load 16 values of the row (lane + 128j): the residual or the block.
        send.ugm (16|M0)         r112     r51     null:0  0x0            0x08200580           {A@1,$6} // wr:4+0, rd:2; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$3.dst}
        mad (16|M0)              r56.0<1>:f    r116.0<1;0>:f     r114.0<1;0>:f     r5.7<0>:f        {Compacted,$2.dst}
        sync.nop                             null                             {Compacted,$5.dst}
        mad (16|M0)              r110.0<1>:f   r110.0<1;0>:f     r106.0<1;0>:f     r5.7<0>:f        {Compacted,$4.dst}
        addc (8|M0)              r106.0<1>:ud  r60.0<1;1,0>:ud   0x1E00:ud              {AccWrEn,F@1}
        mov (8|M0)               r2.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r107.0<1>:ud  r61.0<1;1,0>:ud   0x1E00:ud              {AccWrEn}
        add (8|M0)               r62.1<2>:ud   r2.0<1;1,0>:ud    r58.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r2.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r62.0<2>:d    r106.0<1;1,0>:d                 
        add (8|M8)               r64.1<2>:ud   r2.0<1;1,0>:ud    r59.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r64.0<2>:d    r107.0<1;1,0>:d                 
(W)     mul (1|M0)               acc0.0<1>:d   r6.3<0;1,0>:d     r5.12<0;1,0>:uw 
// send: load 16 values of the row (lane + 128j): the residual or the block.
        send.ugm (16|M0)         r2       r62     null:0  0x0            0x08200580           {A@2,$7} // wr:4+0, rd:2; load.ugm.d32.a64
// send: store 16 updated residual values (lane + 128j).
        send.ugm (16|M0)         null     r78     r86:2   0x0            0x08000584           {$8} // wr:4+2, rd:0; store.ugm.d32.a64
// send: store 16 updated residual values (lane + 128j).
        send.ugm (16|M0)         null     r74     r82:2   0x0            0x08000584           {$9} // wr:4+2, rd:0; store.ugm.d32.a64
// send: store 16 updated residual values (lane + 128j).
        send.ugm (16|M0)         null     r70     r90:2   0x0            0x08000584           {$10} // wr:4+2, rd:0; store.ugm.d32.a64
// send: store 16 updated residual values (lane + 128j).
        send.ugm (16|M0)         null     r66     r84:2   0x0            0x08000584           {$11} // wr:4+2, rd:0; store.ugm.d32.a64
// send: store 16 updated residual values (lane + 128j).
        send.ugm (16|M0)         null     r47     r94:2   0x0            0x08000584           {$12} // wr:4+2, rd:0; store.ugm.d32.a64
// send: store 16 updated residual values (lane + 128j).
        send.ugm (16|M0)         null     r43     r88:2   0x0            0x08000584           {$13} // wr:4+2, rd:0; store.ugm.d32.a64
// send: store 16 updated residual values (lane + 128j).
        send.ugm (16|M0)         null     r39     r98:2   0x0            0x08000584           {$14} // wr:4+2, rd:0; store.ugm.d32.a64
// send: store 16 updated residual values (lane + 128j).
        send.ugm (16|M0)         null     r35     r92:2   0x0            0x08000584           {$15} // wr:4+2, rd:0; store.ugm.d32.a64
// send: store 16 updated residual values (lane + 128j).
        send.ugm (16|M0)         null     r31     r102:2  0x0            0x08000584           {$0} // wr:4+2, rd:0; store.ugm.d32.a64
// send: store 16 updated residual values (lane + 128j).
        send.ugm (16|M0)         null     r27     r96:2   0x0            0x08000584           {$1} // wr:4+2, rd:0; store.ugm.d32.a64
// send: store 16 updated residual values (lane + 128j).
        send.ugm (16|M0)         null     r23     r104:2  0x0            0x08000584           {$2} // wr:4+2, rd:0; store.ugm.d32.a64
// send: store 16 updated residual values (lane + 128j).
        send.ugm (16|M0)         null     r19     r100:2  0x0            0x08000584           {$3} // wr:4+2, rd:0; store.ugm.d32.a64
// send: store 16 updated residual values (lane + 128j).
        send.ugm (16|M0)         null     r15     r108:2  0x0            0x08000584           {$4} // wr:4+2, rd:0; store.ugm.d32.a64
// send: store 16 updated residual values (lane + 128j).
        send.ugm (16|M0)         null     r11     r56:2   0x0            0x08000584           {$5} // wr:4+2, rd:0; store.ugm.d32.a64
// send: store 16 updated residual values (lane + 128j).
        send.ugm (16|M0)         null     r7      r110:2  0x0            0x08000584           {$8} // wr:4+2, rd:0; store.ugm.d32.a64
(W)     mach (1|M0)              r6.0<1>:d     r6.3<0;1,0>:d     r5.6<0;1,0>:d   
(W)     shr (1|M0)               r6.3<1>:ud    r6.0<0;1,0>:ud    30:w               {I@1}
        sync.nop                             null                             {Compacted,$7.dst}
        mad (16|M0)              r2.0<1>:f     r112.0<1;0>:f     r2.0<1;0>:f       r5.7<0>:f        {Compacted,$6.dst}
(W)     mov (1|M0)               r5.7<1>:f     0.0:f                               {Compacted}
// send: store 16 updated residual values (lane + 128j).
        send.ugm (16|M0)         null     r51     r2:2    0x0            0x08000584           {A@2,$6} // wr:4+2, rd:0; store.ugm.d32.a64
// The squares summed in order from 0 (r5.7) into r7, then over the subgroup (halving adds into r7.0); its first
// lane stores the sum.
        mad (16|M0)              acc0.0<1>:f   r5.7<0;0>:f       r86.0<1;0>:f      r86.0<1>:f       {Compacted,F@1}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r82.0<1;0>:f      r82.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r90.0<1;0>:f      r90.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r84.0<1;0>:f      r84.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r94.0<1;0>:f      r94.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r88.0<1;0>:f      r88.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r98.0<1;0>:f      r98.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r92.0<1;0>:f      r92.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r102.0<1;0>:f     r102.0<1>:f     
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r96.0<1;0>:f      r96.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r104.0<1;0>:f     r104.0<1>:f     
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r100.0<1;0>:f     r100.0<1>:f     
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r108.0<1;0>:f     r108.0<1>:f     
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r56.0<1;0>:f      r56.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r110.0<1;0>:f     r110.0<1>:f     
(W)     mov (16|M0)              r7.0<1>:f     0.0:f                               {Compacted,$8.src}
        mad (16|M0)              r7.0<1>:f     acc0.0<1;0>:f     r2.0<1;0>:f       r2.0<1>:f       
(W)     add (8|M0)               r7.0<1>:f     r7.0<1;1,0>:f     r8.0<1;1,0>:f    {Compacted,F@1}
(W)     shl (1|M0)               r5.7<1>:d     r6.0<0;1,0>:d     2:w               {Compacted}
(W)     mov (4|M0)               r4.0<1>:ud    r7.4<1;1,0>:ud                   {F@1}
        sync.nop                             null                             {Compacted,$4.src}
(W)     addc (1|M0)              r16.0<1>:ud   r5.7<0;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     add (4|M0)               r4.0<1>:f     r7.0<1;1,0>:f     r4.0<1;1,0>:f    {I@2}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r4.4<1>:f     r4.0<0;1,0>:f     r4.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r4.5<1>:f     r4.1<0;1,0>:f     r4.3<0;1,0>:f   
(W)     mov (8|M0)               r4.0<1>:w     0x76543210:v                               {A@1}
(W)     add3 (1|M0)              r6.3<1>:ud    r6.0<0;0>:ud      r6.3<0;0>:ud      r4.7<0>:ud       {I@2}
(W)     add (1|M0)               r7.0<1>:f     r4.4<0;1,0>:f     r4.5<0;1,0>:f   
(W)     add (8|M0)               r4.8<1>:w     r4.0<1;1,0>:w     8:w               {A@1}
        cmp (16|M0)   (eq)f0.0   null<1>:w     r4.0<1;1,0>:w     0:w               {I@1}
(~f0.0) goto (16|M0)                         L6296                  L6296                
L6264:
(W)     shl (1|M0)               r6.0<1>:d     r55.8<0;1,0>:ub   2:w              
// send: store the subgroup's sum into partial[subgroup] (SLM).
(W)     send.slm (1|M0)          null     r6      r7:1    0x0            0x02008504           {A@1,$7} // wr:1+1, rd:0; store.slm.d32x1t.a32
L6296:
        join (16|M0)                         L6312                                
L6312:
// send: SLM fence, then the barrier: every partial lands before the total.
(W)     send.slm (1|M0)          r4       r55     null:0  0x0            0x0210001F           {$9} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (8|M0)               null<1>:ud    r4.0<1;1,0>:ud                   {$9.dst}
(W)     mov (1|M0)               r4.2<1>:ud    0x0:ud                             
(W)     mov (2|M0)               r4.10<1>:ub   r55.11<0;1,0>:ub                
// send: signal the barrier.
(W)     send.gtwy (1|M0)         null     r4      null:0  0x0            0x02000004           {A@1,$10} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     mov (1|M0)               r6.0<1>:ud    0x0:uw                              {$7.src}
(W)     mov (1|M0)               r5.6<1>:f     r5.6<0;1,0>:ud                  
        sync.nop                             null                             {Compacted,I@1}
// send: partial[0..7] in one SLM block load (r7.0..7), added in order from 0 into the total (r5.7); then
// r = rsqrt(total / width + epsilon): the division as a reciprocal-based divide, then the native rsqrt (r6.0).
(W)     send.slm (1|M0)          r7       r6      null:0  0x0            0x0210C500           {$4} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     mov (1|M0)               r6.4<1>:ud    0x4F800000:ud                              {$4.src}
(W)     and (1|M0)    (eq)f0.1   null<1>:d     r5.6<0;1,0>:d     8388607:d               {F@1}
(W)     add (1|M0)               r5.7<1>:f     r7.0<0;1,0>:f     0.0:f               {Compacted,$4.dst}
(W)     add (1|M0)               r6.0<1>:f     r5.7<0;1,0>:f     r7.1<0;1,0>:f    {F@1}
(W)     and (1|M0)    (eq)f0.0   r5.7<1>:d     r5.6<0;1,0>:d     2139095040:d               {F@1}
(W)     add (1|M0)               r6.0<1>:f     r6.0<0;1,0>:f     r7.2<0;1,0>:f    {Compacted}
(W)     add (1|M0)               r6.5<1>:f     r6.0<0;1,0>:f     r7.3<0;1,0>:f    {F@1}
(W)     cmp (1|M0)    (ge)f1.0   null<1>:ud    r5.7<0;1,0>:ud    0x64000000:ud              {I@1}
(W&f0.0) sel (1|M0)              r6.0<1>:f     r6.4<0;1,0>:f     1.0:f              
(W&~f0.1) cmp (1|M0)  (eq)f0.1   null<1>:d     r5.7<0;1,0>:d     0:w              
(W)     add (1|M0)               r6.4<1>:f     r6.5<0;1,0>:f     r7.4<0;1,0>:f    {F@2}
(W&~f1.0) sel (1|M0)             r6.0<1>:f     r6.0<0;1,0>:f     0x2F800000:f               {F@2}
(W)     add (1|M0)               r6.4<1>:f     r6.4<0;1,0>:f     r7.5<0;1,0>:f    {F@2}
(W)     mul (1|M0)               r5.7<1>:f     r5.6<0;1,0>:f     r6.0<0;1,0>:f    {A@1}
(W)     not (1|M0)               f1.0<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
(W)     add (1|M0)               r6.5<1>:f     r6.4<0;1,0>:f     r7.6<0;1,0>:f    {F@2}
        sync.nop                             null                             {Compacted,A@1}
(W)     math.inv (1|M0)          r6.4<1>:f     r5.7<0;1,0>:f                    {$7}
(W)     add (1|M0)               r5.7<1>:f     r6.5<0;1,0>:f     r7.7<0;1,0>:f    {$7.dst}
(W)     mul (1|M0)               r6.4<1>:f     r6.4<0;1,0>:f     r5.7<0;1,0>:f    {F@1}
(W&f1.0) cmp (1|M0)   (eq)f1.0   null<1>:f     r5.7<0;1,0>:f     r5.6<0;1,0>:f    {I@1}
(W)     mul (1|M0)               r5.6<1>:f     r6.4<0;1,0>:f     r6.0<0;1,0>:f    {F@2}
(W&~f1.0) sel (1|M0)             r5.6<1>:f     r5.6<0;1,0>:f     1.0:f               {F@1}
        cmp (16|M0)   (eq)f1.0   null<1>:w     r1.0<1;1,0>:w     0:w               {F@1}
(W)     add (1|M0)               r5.6<1>:f     r5.6<0;1,0>:f     r6.1<0;1,0>:f   
(W)     math.rsqt (1|M0)         r6.0<1>:f     r5.6<0;1,0>:f                    {@1,$4}
// Lane 0 stores norms[row].
(~f1.0) goto (16|M0)                         L6960                  L6960                
L6864:
(W)     shl (1|M0)               r5.6<1>:d     r6.2<0;1,0>:d     2:w               {$4.dst}
(W)     shr (1|M0)               r4.1<1>:ud    r6.2<0;1,0>:ud    30:w               {$10.src}
(W)     addc (1|M0)              r7.0<1>:ud    r5.6<0;1,0>:ud    r5.4<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r4.1<2>:ud    r4.0<0;0>:ud      r4.1<0;0>:ud      r5.5<0>:ud       {I@1}
(W)     mov (1|M0)               r4.0<2>:f     r7.0<0;1,0>:f                    {Compacted,I@1}
// send: store norms[row].
(W)     send.ugm (1|M0)          null     r4      r6:1    0x0            0x02008584           {A@1,$7} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L6960:
        join (16|M0)                         L6976                                
// Pairs, without branches: for j = 0, 2, ..., 14, the shuffled neighbour value, the pair index first + 64 j
// (first = lane / 2 + 64 odd, r20, computed once), value = x * r * w[pair], its FP16 rounding into a word, and the
// rounding errors. words and low are addressed from r4.0:r5.0 and r34.0:r6.1 (the row's width / 2 pairs in).
L6976:
        and (16|M0)   (eq)f0.1   r8.0<1>:d     r1.0<1;1,0>:uw    1:w              
(W)     shr (1|M0)               r5.5<1>:ud    r118.0<0;1,0>:ud  1:w              
        shr (16|M0)              r10.0<1>:ud   r1.0<1;1,0>:uw    1:w               {$5.src}
        shl (16|M0)              r8.0<1>:d     r8.0<1;1,0>:d     6:w               {Compacted,I@3}
(W)     shl (1|M0)               r5.4<1>:d     r5.5<0;1,0>:d     2:w               {I@3}
        sync.nop                             null                             {Compacted,$3.src}
        add (16|M0)              r20.0<1>:d    r8.0<1;1,0>:d     r10.0<1;1,0>:d   {Compacted,I@2}
        sync.allrd                           ($7,$10)                
(W)     addc (1|M0)              r4.0<1>:ud    r5.4<0;1,0>:ud    r5.0<0;1,0>:ud   {AccWrEn,I@2}
        shl (16|M0)              r8.0<1>:d     r20.0<1;1,0>:d    3:w               {Compacted,I@2}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r34.0<1>:ud   r5.4<0;1,0>:ud    r5.2<0;1,0>:ud   {AccWrEn,$0.src}
        shl (16|M0)              r28.0<1>:d    r20.0<1;1,0>:d    2:w               {Compacted,$1.src}
(W)     mov (1|M0)               r30.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r14.0<1>:ud   r16.0<0;1,0>:ud   r8.0<1;1,0>:ud   {AccWrEn,Compacted,I@5}
(W)     shr (1|M0)               r5.4<1>:ud    r5.5<0;1,0>:ud    30:w              
        add (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud  r6.3<0;1,0>:ud   {$4.dst}
        addc (8|M8)              r15.0<1>:ud   r16.0<0;1,0>:ud   r9.0<1;1,0>:ud   {AccWrEn}
        mov (8|M0)               r16.0<2>:d    r14.0<1;1,0>:d                   {I@4}
        add (8|M8)               r13.0<1>:ud   acc0.0<1;1,0>:ud  r6.3<0;1,0>:ud  
        mov (8|M8)               r18.0<2>:d    r15.0<1;1,0>:d                   {I@3}
        mov (8|M0)               r16.1<2>:d    r12.0<1;1,0>:d                  
        mov (8|M8)               r18.1<2>:d    r13.0<1;1,0>:d                   {I@3}
        addc (8|M0)              r22.0<1>:ud   r14.0<1;1,0>:ud   0x400:ud              {AccWrEn,Compacted}
// send: load this lane's pair of w (two dwords).
        send.ugm (16|M0)         r8       r16     null:0  0x0            0x08401580           {A@2,$8} // wr:4+0, rd:4; load.ugm.d32x2.a64
(f0.1)  sel (16|M0)              r18.0<1>:f    r82.0<1;1,0>:f    r86.0<1;1,0>:f   {Compacted,$8.src}
(W)     mov (8|M0)               r16.0<2>:ud   r18.1<2;1,0>:ud                  {F@1}
(W)     mov (8|M0)               r16.1<2>:ud   r18.0<2;1,0>:ud                 
        mov (8|M0)               r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$2.src}
(f0.1)  sel (16|M0)              r18.0<1>:f    r16.0<1;1,0>:f    r82.0<1;1,0>:f   {Compacted,A@2}
(f0.1)  sel (16|M0)              acc2.0<1>:f   r86.0<1;1,0>:f    r16.0<1;1,0>:f   {Compacted}
        addc (8|M8)              r23.0<1>:ud   r15.0<1;1,0>:ud   0x400:ud              {AccWrEn}
        mul (16|M0)              r16.0<1>:f    r18.0<1;1,0>:f    r6.0<0;1,0>:f    {Compacted,F@2}
(W)     add3 (1|M0)              r5.0<1>:ud    r7.0<0;0>:ud      r5.4<0;0>:ud      r5.1<0>:ud      
        mul (16|M0)              acc2.0<1>:f   acc2.0<1;1,0>:f   r6.0<0;1,0>:f    {Compacted}
        mov (8|M8)               r26.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r6.1<1>:ud    r30.0<0;0>:ud     r5.4<0;0>:ud      r5.3<0>:ud      
(W)     mov (8|M0)               r112.0<1>:f   r55.0<1;1,0>:f                   {Compacted}
        sync.nop                             null                             {Compacted,$8.dst}
        mul (16|M0)              r10.0<1>:f    r16.0<1;1,0>:f    r10.0<1;1,0>:f   {Compacted,F@3}
        addc (8|M0)              r16.0<1>:ud   r4.0<0;1,0>:ud    r28.0<1;1,0>:ud  {AccWrEn,Compacted,F@1}
        mul (16|M0)              r32.0<1>:f    acc2.0<1;1,0>:f   r8.0<1;1,0>:f    {Compacted}
        mov (8|M0)               r25.0<1>:hf   r10.0<1;1,0>:f                  
        mov (8|M8)               r25.8<1>:hf   r11.0<1;1,0>:f                  
        add (8|M0)               r20.0<1>:ud   acc0.0<1;1,0>:ud  r5.0<0;1,0>:ud   {I@4}
        addc (8|M8)              r17.0<1>:ud   r4.0<0;1,0>:ud    r29.0<1;1,0>:ud  {AccWrEn}
        mov (8|M0)               r7.0<1>:hf    r32.0<1;1,0>:f                   {F@3}
        mov (8|M8)               r7.8<1>:hf    r33.0<1;1,0>:f                  
        mov (8|M0)               r8.0<1>:f     r25.0<1;1,0>:hf                  {F@4}
        mov (8|M8)               r9.0<1>:f     r25.8<1;1,0>:hf                  {F@4}
        add (8|M8)               r21.0<1>:ud   acc0.0<1;1,0>:ud  r5.0<0;1,0>:ud  
        addc (8|M0)              r18.0<1>:ud   r34.0<0;1,0>:ud   r28.0<1;1,0>:ud  {AccWrEn,Compacted}
        mov (8|M0)               r30.0<1>:f    r7.0<1;1,0>:hf                   {A@4}
        mov (8|M8)               r31.0<1>:f    r7.8<1;1,0>:hf                   {F@4}
        add (16|M0)              acc2.0<1>:f   r10.0<1;1,0>:f    -r8.0<1;1,0>:f   {Compacted,F@3}
        add (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud  r6.1<0;1,0>:ud  
        addc (8|M8)              r19.0<1>:ud   r34.0<0;1,0>:ud   r29.0<1;1,0>:ud  {AccWrEn}
        add (16|M0)              r30.0<1>:f    r32.0<1;1,0>:f    -r30.0<1;1,0>:f  {Compacted,F@2}
        mov (16|M0)              r28.0<2>:uw   r7.0<1;1,0>:uw                  
        add (8|M8)               r5.0<1>:ud    acc0.0<1;1,0>:ud  r6.1<0;1,0>:ud  
        mov (16|M0)              r32.0<2>:hf   acc2.0<1;1,0>:f                 
        mov (16|M0)              r28.1<2>:uw   r25.0<1;1,0>:uw                 
        mov (8|M0)               r7.0<2>:d     r16.0<1;1,0>:d                   {A@3}
        mov (8|M8)               r9.0<2>:d     r17.0<1;1,0>:d                   {I@7}
        mov (8|M0)               r7.1<2>:d     r20.0<1;1,0>:d                  
        mov (8|M8)               r9.1<2>:d     r21.0<1;1,0>:d                   {I@7}
// send: store one pair's FP16 word: the values into words or the rounding errors into low.
        send.ugm (16|M0)         null     r7      r28:2   0x0            0x08000584           {A@1,$9} // wr:4+2, rd:0; store.ugm.d32.a64
        sync.nop                             null                             {Compacted,$9.src}
        mov (16|M0)              r28.0<2>:hf   r30.0<1;1,0>:f                   {F@2}
        mov (8|M0)               r7.0<2>:d     r18.0<1;1,0>:d                  
        mov (8|M8)               r9.0<2>:d     r19.0<1;1,0>:d                  
        mov (16|M0)              r28.1<2>:uw   r32.0<2;1,0>:uw                  {A@1}
        mov (8|M0)               r7.1<2>:d     r4.0<1;1,0>:d                   
        mov (8|M8)               r9.1<2>:d     r5.0<1;1,0>:d                   
// send: store one pair's FP16 word: the values into words or the rounding errors into low.
        send.ugm (16|M0)         null     r7      r28:2   0x0            0x08000584           {A@1,$10} // wr:4+2, rd:0; store.ugm.d32.a64
        add (8|M0)               r7.1<2>:ud    r24.0<1;1,0>:ud   r12.0<1;1,0>:ud  {Compacted,$10.src}
        add (8|M8)               r9.1<2>:ud    r26.0<1;1,0>:ud   r13.0<1;1,0>:ud  {Compacted}
        mov (8|M0)               r7.0<2>:d     r22.0<1;1,0>:d                  
        mov (8|M8)               r9.0<2>:d     r23.0<1;1,0>:d                  
        addc (8|M0)              r28.0<1>:ud   r16.0<1;1,0>:ud   0x200:ud              {AccWrEn,Compacted}
        mov (8|M0)               r38.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$15.src}
        addc (8|M8)              r29.0<1>:ud   r17.0<1;1,0>:ud   0x200:ud              {AccWrEn}
        mov (8|M8)               r36.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
// send: load this lane's pair of w (two dwords).
        send.ugm (16|M0)         r22      r7      null:0  0x0            0x08401580           {A@5,$11} // wr:4+0, rd:4; load.ugm.d32x2.a64
(f0.1)  sel (16|M0)              r8.0<1>:f     r84.0<1;1,0>:f    r90.0<1;1,0>:f   {Compacted,$11.src}
(W)     mov (8|M0)               r10.0<2>:ud   r8.1<2;1,0>:ud                   {F@1}
(W)     mov (8|M0)               r10.1<2>:ud   r8.0<2;1,0>:ud                  
(f0.1)  sel (16|M0)              acc0.0<1>:f   r10.0<1;1,0>:f    r84.0<1;1,0>:f   {Compacted,A@1}
(f0.1)  sel (16|M0)              acc2.0<1>:f   r90.0<1;1,0>:f    r10.0<1;1,0>:f   {Compacted}
        mul (16|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f   r6.0<0;1,0>:f    {Compacted}
        mul (16|M0)              acc2.0<1>:f   acc2.0<1;1,0>:f   r6.0<0;1,0>:f    {Compacted}
        mul (16|M0)              r24.0<1>:f    acc0.0<1;1,0>:f   r24.0<1;1,0>:f   {Compacted,$11.dst}
        mul (16|M0)              r10.0<1>:f    acc2.0<1;1,0>:f   r22.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r7.0<1>:hf    r24.0<1;1,0>:f                   {F@2}
        mov (8|M8)               r7.8<1>:hf    r25.0<1;1,0>:f                  
        mov (8|M0)               r30.0<1>:hf   r10.0<1;1,0>:f                   {F@3}
        mov (8|M8)               r30.8<1>:hf   r11.0<1;1,0>:f                  
        addc (8|M0)              r26.0<1>:ud   r18.0<1;1,0>:ud   0x200:ud              {AccWrEn,Compacted}
        mov (8|M0)               r8.0<1>:f     r7.0<1;1,0>:hf                   {F@4}
        mov (8|M8)               r9.0<1>:f     r7.8<1;1,0>:hf                   {F@4}
        mov (8|M0)               r22.0<1>:f    r30.0<1;1,0>:hf                  {F@4}
        mov (8|M8)               r23.0<1>:f    r30.8<1;1,0>:hf                  {F@4}
        mov (8|M0)               r40.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$14.src}
        add (16|M0)              r8.0<1>:f     r24.0<1;1,0>:f    -r8.0<1;1,0>:f   {Compacted,F@3}
        addc (8|M8)              r27.0<1>:ud   r19.0<1;1,0>:ud   0x200:ud              {AccWrEn}
        add (16|M0)              acc2.0<1>:f   r10.0<1;1,0>:f    -r22.0<1;1,0>:f  {Compacted,F@2}
        mov (16|M0)              r32.0<2>:hf   r8.0<1;1,0>:f                    {F@2}
        mov (16|M0)              r24.0<2>:uw   r30.0<1;1,0>:uw                 
        mov (8|M8)               r34.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M8)               r9.1<2>:ud    r36.0<1;1,0>:ud   r21.0<1;1,0>:ud  {Compacted,F@1}
        mov (16|M0)              r24.1<2>:uw   r7.0<1;1,0>:uw                  
        mov (8|M8)               r9.0<2>:d     r29.0<1;1,0>:d                  
        add (8|M0)               r7.1<2>:ud    r38.0<1;1,0>:ud   r20.0<1;1,0>:ud  {Compacted}
        mov (8|M0)               r7.0<2>:d     r28.0<1;1,0>:d                  
        mov (16|M0)              r22.0<2>:hf   acc2.0<1;1,0>:f                 
// send: store one pair's FP16 word: the values into words or the rounding errors into low.
        send.ugm (16|M0)         null     r7      r24:2   0x0            0x08000584           {A@1,$12} // wr:4+2, rd:0; store.ugm.d32.a64
        mov (16|M0)              r22.1<2>:uw   r32.0<2;1,0>:uw                  {F@1}
        add (8|M0)               r7.1<2>:ud    r40.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,$12.src}
        add (8|M8)               r9.1<2>:ud    r34.0<1;1,0>:ud   r5.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r7.0<2>:d     r26.0<1;1,0>:d                  
        mov (8|M8)               r9.0<2>:d     r27.0<1;1,0>:d                  
// send: store one pair's FP16 word: the values into words or the rounding errors into low.
        send.ugm (16|M0)         null     r7      r22:2   0x0            0x08000584           {A@1,$0} // wr:4+2, rd:0; store.ugm.d32.a64
        addc (8|M0)              r8.0<1>:ud    r14.0<1;1,0>:ud   0x800:ud              {AccWrEn,Compacted,$0.src}
        mov (8|M0)               r26.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r9.0<1>:ud    r15.0<1;1,0>:ud   0x800:ud              {AccWrEn}
        add (8|M0)               r22.1<2>:ud   r26.0<1;1,0>:ud   r12.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r22.0<2>:d    r8.0<1;1,0>:d                   
        add (8|M8)               r24.1<2>:ud   r10.0<1;1,0>:ud   r13.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r24.0<2>:d    r9.0<1;1,0>:d                   
        addc (8|M0)              r26.0<1>:ud   r14.0<1;1,0>:ud   0xC00:ud              {AccWrEn,Compacted}
        mov (8|M0)               r40.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r27.0<1>:ud   r15.0<1;1,0>:ud   0xC00:ud              {AccWrEn}
        mov (8|M8)               r38.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
// send: load this lane's pair of w (two dwords).
        send.ugm (16|M0)         r8       r22     null:0  0x0            0x08401580           {A@5,$1} // wr:4+0, rd:4; load.ugm.d32x2.a64
(f0.1)  sel (16|M0)              r24.0<1>:f    r88.0<1;1,0>:f    r94.0<1;1,0>:f   {Compacted,$1.src}
(W)     mov (8|M0)               r22.0<2>:ud   r24.1<2;1,0>:ud                  {F@1}
(W)     mov (8|M0)               r22.1<2>:ud   r24.0<2;1,0>:ud                 
(f0.1)  sel (16|M0)              acc0.0<1>:f   r22.0<1;1,0>:f    r88.0<1;1,0>:f   {Compacted,A@1}
(f0.1)  sel (16|M0)              acc2.0<1>:f   r94.0<1;1,0>:f    r22.0<1;1,0>:f   {Compacted}
        mul (16|M0)              r22.0<1>:f    acc0.0<1;1,0>:f   r6.0<0;1,0>:f    {Compacted}
        mul (16|M0)              acc2.0<1>:f   acc2.0<1;1,0>:f   r6.0<0;1,0>:f    {Compacted}
        addc (8|M0)              r28.0<1>:ud   r16.0<1;1,0>:ud   0x400:ud              {AccWrEn,Compacted,A@2}
        mov (8|M0)               r36.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r29.0<1>:ud   r17.0<1;1,0>:ud   0x400:ud              {AccWrEn}
        mov (8|M8)               r34.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mul (16|M0)              r24.0<1>:f    r22.0<1;1,0>:f    r10.0<1;1,0>:f   {Compacted,$1.dst}
        mul (16|M0)              r10.0<1>:f    acc2.0<1;1,0>:f   r8.0<1;1,0>:f    {Compacted}
        mov (8|M0)               r7.0<1>:hf    r24.0<1;1,0>:f                   {F@2}
        mov (8|M8)               r7.8<1>:hf    r25.0<1;1,0>:f                  
        mov (8|M0)               r30.0<1>:hf   r10.0<1;1,0>:f                   {F@3}
        mov (8|M8)               r30.8<1>:hf   r11.0<1;1,0>:f                  
        mov (8|M0)               r8.0<1>:f     r7.0<1;1,0>:hf                   {F@4}
        mov (8|M8)               r9.0<1>:f     r7.8<1;1,0>:hf                   {F@4}
        mov (8|M0)               r22.0<1>:f    r30.0<1;1,0>:hf                  {F@4}
        mov (8|M8)               r23.0<1>:f    r30.8<1;1,0>:hf                  {F@4}
        add (16|M0)              acc0.0<1>:f   r24.0<1;1,0>:f    -r8.0<1;1,0>:f   {Compacted,A@1}
        add (16|M0)              acc2.0<1>:f   r10.0<1;1,0>:f    -r22.0<1;1,0>:f  {Compacted,F@2}
        mov (16|M0)              r32.0<2>:hf   acc0.0<1;1,0>:f                 
        mov (16|M0)              r24.0<2>:uw   r30.0<1;1,0>:uw                  {F@3}
        add (8|M8)               r9.1<2>:ud    r34.0<1;1,0>:ud   r21.0<1;1,0>:ud  {Compacted,F@2}
        mov (16|M0)              r24.1<2>:uw   r7.0<1;1,0>:uw                  
        mov (8|M8)               r9.0<2>:d     r29.0<1;1,0>:d                  
        add (8|M0)               r7.1<2>:ud    r36.0<1;1,0>:ud   r20.0<1;1,0>:ud  {Compacted}
        mov (8|M0)               r7.0<2>:d     r28.0<1;1,0>:d                  
        mov (16|M0)              r28.0<2>:hf   acc2.0<1;1,0>:f                  {I@1}
        add (8|M0)               r22.1<2>:ud   r40.0<1;1,0>:ud   r12.0<1;1,0>:ud  {Compacted}
        mov (8|M0)               r22.0<2>:d    r26.0<1;1,0>:d                  
        addc (8|M0)              r26.0<1>:ud   r18.0<1;1,0>:ud   0x400:ud              {AccWrEn,Compacted,F@2}
// send: store one pair's FP16 word: the values into words or the rounding errors into low.
        send.ugm (16|M0)         null     r7      r24:2   0x0            0x08000584           {$2} // wr:4+2, rd:0; store.ugm.d32.a64
        mov (16|M0)              r28.1<2>:uw   r32.0<2;1,0>:uw                  {F@1}
        add (8|M8)               r24.1<2>:ud   r38.0<1;1,0>:ud   r13.0<1;1,0>:ud  {Compacted,$2.src}
        mov (8|M0)               r32.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M8)               r24.0<2>:d    r27.0<1;1,0>:d                  
        addc (8|M8)              r27.0<1>:ud   r19.0<1;1,0>:ud   0x400:ud              {AccWrEn}
        add (8|M0)               r7.1<2>:ud    r32.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,I@3}
        mov (8|M8)               r30.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r7.0<2>:d     r26.0<1;1,0>:d                  
        add (8|M8)               r9.1<2>:ud    r30.0<1;1,0>:ud   r5.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M8)               r9.0<2>:d     r27.0<1;1,0>:d                  
// send: store one pair's FP16 word: the values into words or the rounding errors into low.
        send.ugm (16|M0)         null     r7      r28:2   0x0            0x08000584           {A@1,$3} // wr:4+2, rd:0; store.ugm.d32.a64
        addc (8|M0)              r28.0<1>:ud   r16.0<1;1,0>:ud   0x600:ud              {AccWrEn,Compacted,$3.src}
        mov (8|M0)               r38.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r29.0<1>:ud   r17.0<1;1,0>:ud   0x600:ud              {AccWrEn}
        mov (8|M8)               r36.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
// send: load this lane's pair of w (two dwords).
        send.ugm (16|M0)         r8       r22     null:0  0x0            0x08401580           {$4} // wr:4+0, rd:4; load.ugm.d32x2.a64
(f0.1)  sel (16|M0)              r22.0<1>:f    r92.0<1;1,0>:f    r98.0<1;1,0>:f   {Compacted,$4.src}
(W)     mov (8|M0)               r24.0<2>:ud   r22.1<2;1,0>:ud                  {F@1}
(W)     mov (8|M0)               r24.1<2>:ud   r22.0<2;1,0>:ud                 
(f0.1)  sel (16|M0)              acc0.0<1>:f   r24.0<1;1,0>:f    r92.0<1;1,0>:f   {Compacted,A@1}
(f0.1)  sel (16|M0)              acc2.0<1>:f   r98.0<1;1,0>:f    r24.0<1;1,0>:f   {Compacted}
        mul (16|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f   r6.0<0;1,0>:f    {Compacted}
        mul (16|M0)              acc2.0<1>:f   acc2.0<1;1,0>:f   r6.0<0;1,0>:f    {Compacted}
        mul (16|M0)              r24.0<1>:f    acc0.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted,$4.dst}
        mul (16|M0)              r10.0<1>:f    acc2.0<1;1,0>:f   r8.0<1;1,0>:f    {Compacted}
        mov (8|M0)               r7.0<1>:hf    r24.0<1;1,0>:f                   {F@2}
        mov (8|M8)               r7.8<1>:hf    r25.0<1;1,0>:f                  
        mov (8|M0)               r30.0<1>:hf   r10.0<1;1,0>:f                   {F@3}
        mov (8|M8)               r30.8<1>:hf   r11.0<1;1,0>:f                  
        addc (8|M0)              r26.0<1>:ud   r18.0<1;1,0>:ud   0x600:ud              {AccWrEn,Compacted}
        mov (8|M0)               r8.0<1>:f     r7.0<1;1,0>:hf                   {F@4}
        mov (8|M8)               r9.0<1>:f     r7.8<1;1,0>:hf                   {F@4}
        mov (8|M0)               r22.0<1>:f    r30.0<1;1,0>:hf                  {F@4}
        mov (8|M8)               r23.0<1>:f    r30.8<1;1,0>:hf                  {F@4}
        mov (8|M0)               r40.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add (16|M0)              r8.0<1>:f     r24.0<1;1,0>:f    -r8.0<1;1,0>:f   {Compacted,F@3}
        addc (8|M8)              r27.0<1>:ud   r19.0<1;1,0>:ud   0x600:ud              {AccWrEn}
        add (16|M0)              acc2.0<1>:f   r10.0<1;1,0>:f    -r22.0<1;1,0>:f  {Compacted,F@2}
        mov (16|M0)              r32.0<2>:hf   r8.0<1;1,0>:f                    {F@2}
        mov (16|M0)              r24.0<2>:uw   r30.0<1;1,0>:uw                 
        mov (8|M8)               r34.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M8)               r9.1<2>:ud    r36.0<1;1,0>:ud   r21.0<1;1,0>:ud  {Compacted,F@1}
        mov (16|M0)              r24.1<2>:uw   r7.0<1;1,0>:uw                  
        mov (8|M8)               r9.0<2>:d     r29.0<1;1,0>:d                  
        add (8|M0)               r7.1<2>:ud    r38.0<1;1,0>:ud   r20.0<1;1,0>:ud  {Compacted}
        mov (8|M0)               r7.0<2>:d     r28.0<1;1,0>:d                  
        mov (16|M0)              r22.0<2>:hf   acc2.0<1;1,0>:f                 
// send: store one pair's FP16 word: the values into words or the rounding errors into low.
        send.ugm (16|M0)         null     r7      r24:2   0x0            0x08000584           {A@1,$5} // wr:4+2, rd:0; store.ugm.d32.a64
        mov (16|M0)              r22.1<2>:uw   r32.0<2;1,0>:uw                  {F@1}
        add (8|M0)               r7.1<2>:ud    r40.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,$5.src}
        add (8|M8)               r9.1<2>:ud    r34.0<1;1,0>:ud   r5.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r7.0<2>:d     r26.0<1;1,0>:d                  
        mov (8|M8)               r9.0<2>:d     r27.0<1;1,0>:d                  
// send: store one pair's FP16 word: the values into words or the rounding errors into low.
        send.ugm (16|M0)         null     r7      r22:2   0x0            0x08000584           {A@1,$7} // wr:4+2, rd:0; store.ugm.d32.a64
        addc (8|M0)              r8.0<1>:ud    r14.0<1;1,0>:ud   0x1000:ud              {AccWrEn,$7.src}
        mov (8|M0)               r26.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r9.0<1>:ud    r15.0<1;1,0>:ud   0x1000:ud              {AccWrEn}
        add (8|M0)               r22.1<2>:ud   r26.0<1;1,0>:ud   r12.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r22.0<2>:d    r8.0<1;1,0>:d                   
        add (8|M8)               r24.1<2>:ud   r10.0<1;1,0>:ud   r13.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r24.0<2>:d    r9.0<1;1,0>:d                   
// send: load this lane's pair of w (two dwords).
        send.ugm (16|M0)         r8       r22     null:0  0x0            0x08401580           {A@1,$8} // wr:4+0, rd:4; load.ugm.d32x2.a64
(f0.1)  sel (16|M0)              r22.0<1>:f    r96.0<1;1,0>:f    r102.0<1;1,0>:f  {Compacted,$8.src}
(W)     mov (8|M0)               r24.0<2>:ud   r22.1<2;1,0>:ud                  {F@1}
(W)     mov (8|M0)               r24.1<2>:ud   r22.0<2;1,0>:ud                 
        addc (8|M0)              r22.0<1>:ud   r14.0<1;1,0>:ud   0x1400:ud              {AccWrEn}
(f0.1)  sel (16|M0)              acc2.0<1>:f   r24.0<1;1,0>:f    r96.0<1;1,0>:f   {Compacted,A@2}
(f0.1)  sel (16|M0)              r28.0<1>:f    r102.0<1;1,0>:f   r24.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r46.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$13.src}
        mul (16|M0)              r24.0<1>:f    acc2.0<1;1,0>:f   r6.0<0;1,0>:f    {Compacted}
        addc (8|M8)              r23.0<1>:ud   r15.0<1;1,0>:ud   0x1400:ud              {AccWrEn}
        mul (16|M0)              acc2.0<1>:f   r28.0<1;1,0>:f    r6.0<0;1,0>:f    {Compacted,F@2}
        mov (8|M8)               r44.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r28.0<1>:ud   r16.0<1;1,0>:ud   0x800:ud              {AccWrEn,Compacted,F@1}
        mov (8|M0)               r40.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r29.0<1>:ud   r17.0<1;1,0>:ud   0x800:ud              {AccWrEn}
        mov (8|M8)               r38.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mul (16|M0)              r26.0<1>:f    r24.0<1;1,0>:f    r10.0<1;1,0>:f   {Compacted,$8.dst}
        mul (16|M0)              r10.0<1>:f    acc2.0<1;1,0>:f   r8.0<1;1,0>:f    {Compacted}
        mov (8|M0)               r7.0<1>:hf    r26.0<1;1,0>:f                   {F@2}
        mov (8|M8)               r7.8<1>:hf    r27.0<1;1,0>:f                  
        mov (8|M0)               r32.0<1>:hf   r10.0<1;1,0>:f                   {F@3}
        mov (8|M8)               r32.8<1>:hf   r11.0<1;1,0>:f                  
        addc (8|M0)              r30.0<1>:ud   r18.0<1;1,0>:ud   0x800:ud              {AccWrEn,Compacted}
        mov (8|M0)               r8.0<1>:f     r7.0<1;1,0>:hf                   {F@4}
        mov (8|M8)               r9.0<1>:f     r7.8<1;1,0>:hf                   {F@4}
        mov (8|M0)               r24.0<1>:f    r32.0<1;1,0>:hf                  {F@4}
        mov (8|M8)               r25.0<1>:f    r32.8<1;1,0>:hf                  {F@4}
        mov (8|M0)               r42.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add (16|M0)              r8.0<1>:f     r26.0<1;1,0>:f    -r8.0<1;1,0>:f   {Compacted,F@3}
        addc (8|M8)              r31.0<1>:ud   r19.0<1;1,0>:ud   0x800:ud              {AccWrEn}
        add (16|M0)              acc2.0<1>:f   r10.0<1;1,0>:f    -r24.0<1;1,0>:f  {Compacted,F@2}
        mov (16|M0)              r34.0<2>:hf   r8.0<1;1,0>:f                    {F@2}
        mov (16|M0)              r26.0<2>:uw   r32.0<1;1,0>:uw                 
        mov (8|M8)               r36.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M8)               r9.1<2>:ud    r38.0<1;1,0>:ud   r21.0<1;1,0>:ud  {Compacted,A@1}
        mov (16|M0)              r26.1<2>:uw   r7.0<1;1,0>:uw                  
        mov (8|M8)               r9.0<2>:d     r29.0<1;1,0>:d                  
        add (8|M0)               r7.1<2>:ud    r40.0<1;1,0>:ud   r20.0<1;1,0>:ud  {Compacted}
        mov (8|M0)               r7.0<2>:d     r28.0<1;1,0>:d                  
        mov (16|M0)              r24.0<2>:hf   acc2.0<1;1,0>:f                 
// send: store one pair's FP16 word: the values into words or the rounding errors into low.
        send.ugm (16|M0)         null     r7      r26:2   0x0            0x08000584           {A@1,$9} // wr:4+2, rd:0; store.ugm.d32.a64
        mov (16|M0)              r24.1<2>:uw   r34.0<2;1,0>:uw                  {F@1}
        add (8|M0)               r7.1<2>:ud    r42.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,$9.src}
        add (8|M8)               r9.1<2>:ud    r36.0<1;1,0>:ud   r5.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r7.0<2>:d     r30.0<1;1,0>:d                  
        mov (8|M8)               r9.0<2>:d     r31.0<1;1,0>:d                  
        addc (8|M0)              r28.0<1>:ud   r16.0<1;1,0>:ud   0xA00:ud              {AccWrEn,Compacted}
// send: store one pair's FP16 word: the values into words or the rounding errors into low.
        send.ugm (16|M0)         null     r7      r24:2   0x0            0x08000584           {A@2,$10} // wr:4+2, rd:0; store.ugm.d32.a64
        add (8|M0)               r7.1<2>:ud    r46.0<1;1,0>:ud   r12.0<1;1,0>:ud  {Compacted,$10.src}
        add (8|M8)               r9.1<2>:ud    r44.0<1;1,0>:ud   r13.0<1;1,0>:ud  {Compacted}
        mov (8|M0)               r7.0<2>:d     r22.0<1;1,0>:d                  
        mov (8|M8)               r9.0<2>:d     r23.0<1;1,0>:d                  
        mov (8|M0)               r38.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r29.0<1>:ud   r17.0<1;1,0>:ud   0xA00:ud              {AccWrEn}
        mov (8|M8)               r36.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
// send: load this lane's pair of w (two dwords).
        send.ugm (16|M0)         r24      r7      null:0  0x0            0x08401580           {A@4,$11} // wr:4+0, rd:4; load.ugm.d32x2.a64
(f0.1)  sel (16|M0)              r8.0<1>:f     r100.0<1;1,0>:f   r104.0<1;1,0>:f  {Compacted,$11.src}
(W)     mov (8|M0)               r10.0<2>:ud   r8.1<2;1,0>:ud                   {F@1}
(W)     mov (8|M0)               r10.1<2>:ud   r8.0<2;1,0>:ud                  
(f0.1)  sel (16|M0)              acc0.0<1>:f   r10.0<1;1,0>:f    r100.0<1;1,0>:f  {Compacted,A@1}
(f0.1)  sel (16|M0)              acc2.0<1>:f   r104.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted}
        mul (16|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f   r6.0<0;1,0>:f    {Compacted}
        mul (16|M0)              acc2.0<1>:f   acc2.0<1;1,0>:f   r6.0<0;1,0>:f    {Compacted}
        mul (16|M0)              r26.0<1>:f    acc0.0<1;1,0>:f   r26.0<1;1,0>:f   {Compacted,$11.dst}
        mul (16|M0)              r10.0<1>:f    acc2.0<1;1,0>:f   r24.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r7.0<1>:hf    r26.0<1;1,0>:f                   {F@2}
        mov (8|M8)               r7.8<1>:hf    r27.0<1;1,0>:f                  
        mov (8|M0)               r30.0<1>:hf   r10.0<1;1,0>:f                   {F@3}
        mov (8|M8)               r30.8<1>:hf   r11.0<1;1,0>:f                  
        addc (8|M0)              r24.0<1>:ud   r18.0<1;1,0>:ud   0xA00:ud              {AccWrEn,Compacted}
        mov (8|M0)               r8.0<1>:f     r7.0<1;1,0>:hf                   {F@4}
        mov (8|M8)               r9.0<1>:f     r7.8<1;1,0>:hf                   {F@4}
        mov (8|M0)               r22.0<1>:f    r30.0<1;1,0>:hf                  {F@4}
        mov (8|M8)               r23.0<1>:f    r30.8<1;1,0>:hf                  {F@4}
        mov (8|M0)               r40.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add (16|M0)              r8.0<1>:f     r26.0<1;1,0>:f    -r8.0<1;1,0>:f   {Compacted,F@3}
        addc (8|M8)              r25.0<1>:ud   r19.0<1;1,0>:ud   0xA00:ud              {AccWrEn}
        add (16|M0)              acc2.0<1>:f   r10.0<1;1,0>:f    -r22.0<1;1,0>:f  {Compacted,F@2}
        mov (16|M0)              r32.0<2>:hf   r8.0<1;1,0>:f                    {F@2}
        mov (16|M0)              r26.0<2>:uw   r30.0<1;1,0>:uw                 
        mov (8|M8)               r34.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M8)               r9.1<2>:ud    r36.0<1;1,0>:ud   r21.0<1;1,0>:ud  {Compacted,F@1}
        mov (16|M0)              r26.1<2>:uw   r7.0<1;1,0>:uw                  
        mov (8|M8)               r9.0<2>:d     r29.0<1;1,0>:d                  
        add (8|M0)               r7.1<2>:ud    r38.0<1;1,0>:ud   r20.0<1;1,0>:ud  {Compacted}
        mov (8|M0)               r7.0<2>:d     r28.0<1;1,0>:d                  
        mov (16|M0)              r22.0<2>:hf   acc2.0<1;1,0>:f                 
// send: store one pair's FP16 word: the values into words or the rounding errors into low.
        send.ugm (16|M0)         null     r7      r26:2   0x0            0x08000584           {A@1,$12} // wr:4+2, rd:0; store.ugm.d32.a64
        mov (16|M0)              r22.1<2>:uw   r32.0<2;1,0>:uw                  {F@1}
        add (8|M0)               r7.1<2>:ud    r40.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,$12.src}
        add (8|M8)               r9.1<2>:ud    r34.0<1;1,0>:ud   r5.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r7.0<2>:d     r24.0<1;1,0>:d                  
        mov (8|M8)               r9.0<2>:d     r25.0<1;1,0>:d                  
// send: store one pair's FP16 word: the values into words or the rounding errors into low.
        send.ugm (16|M0)         null     r7      r22:2   0x0            0x08000584           {A@1,$13} // wr:4+2, rd:0; store.ugm.d32.a64
(f0.1)  sel (16|M0)              r10.0<1>:f    r56.0<1;1,0>:f    r108.0<1;1,0>:f  {Compacted,$13.src}
(W)     mov (8|M0)               r7.0<2>:ud    r10.1<2;1,0>:ud                  {F@1}
(W)     mov (8|M0)               r7.1<2>:ud    r10.0<2;1,0>:ud                 
(f0.1)  sel (16|M0)              acc0.0<1>:f   r108.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,A@1}
        mul (16|M0)              r28.0<1>:f    acc0.0<1;1,0>:f   r6.0<0;1,0>:f    {Compacted}
        addc (8|M0)              r22.0<1>:ud   r14.0<1;1,0>:ud   0x1800:ud              {AccWrEn,A@1}
(f0.1)  sel (16|M0)              acc2.0<1>:f   r7.0<1;1,0>:f     r56.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r30.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r23.0<1>:ud   r15.0<1;1,0>:ud   0x1800:ud              {AccWrEn}
        mul (16|M0)              acc2.0<1>:f   acc2.0<1;1,0>:f   r6.0<0;1,0>:f    {Compacted}
        mov (8|M8)               r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M0)               r7.1<2>:ud    r30.0<1;1,0>:ud   r12.0<1;1,0>:ud  {Compacted,A@2}
        add (8|M8)               r9.1<2>:ud    r24.0<1;1,0>:ud   r13.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M0)               r7.0<2>:d     r22.0<1;1,0>:d                  
        mov (8|M8)               r9.0<2>:d     r23.0<1;1,0>:d                  
        addc (8|M0)              r30.0<1>:ud   r14.0<1;1,0>:ud   0x1C00:ud              {AccWrEn}
        mov (8|M0)               r44.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r31.0<1>:ud   r15.0<1;1,0>:ud   0x1C00:ud              {AccWrEn}
        mov (8|M8)               r42.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
// send: load this lane's pair of w (two dwords).
        send.ugm (16|M0)         r22      r7      null:0  0x0            0x08401580           {A@5,$14} // wr:4+0, rd:4; load.ugm.d32x2.a64
        mul (16|M0)              r24.0<1>:f    acc2.0<1;1,0>:f   r24.0<1;1,0>:f   {Compacted,$14.dst}
        addc (8|M0)              r26.0<1>:ud   r16.0<1;1,0>:ud   0xC00:ud              {AccWrEn,Compacted}
        mul (16|M0)              r10.0<1>:f    r28.0<1;1,0>:f    r22.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r7.0<1>:hf    r24.0<1;1,0>:f                   {F@2}
        mov (8|M8)               r7.8<1>:hf    r25.0<1;1,0>:f                  
        mov (8|M0)               r38.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r27.0<1>:ud   r17.0<1;1,0>:ud   0xC00:ud              {AccWrEn}
        mov (8|M0)               r28.0<1>:hf   r10.0<1;1,0>:f                   {F@3}
        mov (8|M8)               r28.8<1>:hf   r11.0<1;1,0>:f                  
        mov (8|M0)               r8.0<1>:f     r7.0<1;1,0>:hf                   {F@4}
        mov (8|M8)               r9.0<1>:f     r7.8<1;1,0>:hf                   {F@4}
        mov (8|M8)               r36.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r22.0<1>:ud   r18.0<1;1,0>:ud   0xC00:ud              {AccWrEn,Compacted}
        mov (8|M0)               r14.0<1>:f    r28.0<1;1,0>:hf                  {A@4}
        mov (8|M8)               r15.0<1>:f    r28.8<1;1,0>:hf                  {A@4}
        add (16|M0)              acc2.0<1>:f   r24.0<1;1,0>:f    -r8.0<1;1,0>:f   {Compacted,F@3}
        mov (8|M0)               r40.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r23.0<1>:ud   r19.0<1;1,0>:ud   0xC00:ud              {AccWrEn}
        add (16|M0)              r14.0<1>:f    r10.0<1;1,0>:f    -r14.0<1;1,0>:f  {Compacted,F@2}
        mov (16|M0)              r32.0<2>:hf   acc2.0<1;1,0>:f                 
        mov (16|M0)              r24.0<2>:uw   r28.0<1;1,0>:uw                  {F@3}
        mov (8|M8)               r34.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M8)               r9.1<2>:ud    r36.0<1;1,0>:ud   r21.0<1;1,0>:ud  {Compacted,A@2}
        mov (16|M0)              r24.1<2>:uw   r7.0<1;1,0>:uw                  
        mov (8|M8)               r9.0<2>:d     r27.0<1;1,0>:d                  
        add (8|M0)               r7.1<2>:ud    r38.0<1;1,0>:ud   r20.0<1;1,0>:ud  {Compacted}
        mov (8|M0)               r7.0<2>:d     r26.0<1;1,0>:d                  
        mov (16|M0)              r14.0<2>:hf   r14.0<1;1,0>:f                  
// send: store one pair's FP16 word: the values into words or the rounding errors into low.
        send.ugm (16|M0)         null     r7      r24:2   0x0            0x08000584           {A@1,$15} // wr:4+2, rd:0; store.ugm.d32.a64
        mov (16|M0)              r14.1<2>:uw   r32.0<2;1,0>:uw                  {A@1}
        add (8|M0)               r7.1<2>:ud    r40.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,$15.src}
        add (8|M8)               r9.1<2>:ud    r34.0<1;1,0>:ud   r5.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r7.0<2>:d     r22.0<1;1,0>:d                  
        mov (8|M8)               r9.0<2>:d     r23.0<1;1,0>:d                  
        addc (8|M0)              r22.0<1>:ud   r16.0<1;1,0>:ud   0xE00:ud              {AccWrEn,Compacted}
// send: store one pair's FP16 word: the values into words or the rounding errors into low.
        send.ugm (16|M0)         null     r7      r14:2   0x0            0x08000584           {A@2,$0} // wr:4+2, rd:0; store.ugm.d32.a64
        add (8|M0)               r7.1<2>:ud    r44.0<1;1,0>:ud   r12.0<1;1,0>:ud  {Compacted,$0.src}
        add (8|M8)               r9.1<2>:ud    r42.0<1;1,0>:ud   r13.0<1;1,0>:ud  {Compacted}
        mov (8|M0)               r7.0<2>:d     r30.0<1;1,0>:d                  
        mov (8|M8)               r9.0<2>:d     r31.0<1;1,0>:d                  
        mov (8|M0)               r26.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r23.0<1>:ud   r17.0<1;1,0>:ud   0xE00:ud              {AccWrEn}
        mov (8|M8)               r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
// send: load this lane's pair of w (two dwords).
        send.ugm (16|M0)         r12      r7      null:0  0x0            0x08401580           {A@4,$1} // wr:4+0, rd:4; load.ugm.d32x2.a64
(f0.1)  sel (16|M0)              r10.0<1>:f    r2.0<1;1,0>:f     r110.0<1;1,0>:f  {Compacted,$1.src}
(W)     mov (8|M0)               r7.0<2>:ud    r10.1<2;1,0>:ud                  {F@1}
(W)     mov (8|M0)               r7.1<2>:ud    r10.0<2;1,0>:ud                 
(f0.1)  sel (16|M0)              acc0.0<1>:f   r7.0<1;1,0>:f     r2.0<1;1,0>:f    {Compacted,A@1}
(f0.1)  sel (16|M0)              acc2.0<1>:f   r110.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
        mul (16|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f   r6.0<0;1,0>:f    {Compacted}
        mul (16|M0)              acc2.0<1>:f   acc2.0<1;1,0>:f   r6.0<0;1,0>:f    {Compacted}
        mul (16|M0)              r8.0<1>:f     acc0.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted,$1.dst}
        mul (16|M0)              r6.0<1>:f     acc2.0<1;1,0>:f   r12.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r13.0<1>:hf   r8.0<1;1,0>:f                    {F@2}
        mov (8|M8)               r13.8<1>:hf   r9.0<1;1,0>:f                   
        addc (8|M0)              r14.0<1>:ud   r18.0<1;1,0>:ud   0xE00:ud              {AccWrEn,Compacted}
        mov (8|M0)               r12.0<1>:hf   r6.0<1;1,0>:f                    {F@3}
        mov (8|M8)               r12.8<1>:hf   r7.0<1;1,0>:f                   
        sync.nop                             null                             {Compacted,$6.src}
        mov (8|M0)               r2.0<1>:f     r13.0<1;1,0>:hf                  {F@4}
        mov (8|M8)               r3.0<1>:f     r13.8<1;1,0>:hf                  {F@4}
        mov (8|M0)               r28.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r10.0<1>:f    r12.0<1;1,0>:hf                  {F@4}
        mov (8|M8)               r11.0<1>:f    r12.8<1;1,0>:hf                  {F@4}
        add (16|M0)              r2.0<1>:f     r8.0<1;1,0>:f     -r2.0<1;1,0>:f   {Compacted,F@3}
        addc (8|M8)              r15.0<1>:ud   r19.0<1;1,0>:ud   0xE00:ud              {AccWrEn}
        add (16|M0)              acc2.0<1>:f   r6.0<1;1,0>:f     -r10.0<1;1,0>:f  {Compacted,F@2}
        mov (16|M0)              r16.0<2>:hf   r2.0<1;1,0>:f                    {F@2}
        add (8|M8)               r8.1<2>:ud    r24.0<1;1,0>:ud   r21.0<1;1,0>:ud  {Compacted}
        mov (8|M8)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M0)               r6.1<2>:ud    r26.0<1;1,0>:ud   r20.0<1;1,0>:ud  {Compacted,F@2}
        mov (16|M0)              r2.0<2>:uw    r12.0<1;1,0>:uw                  {F@1}
        mov (8|M8)               r8.0<2>:d     r23.0<1;1,0>:d                  
        mov (8|M0)               r6.0<2>:d     r22.0<1;1,0>:d                  
        mov (16|M0)              r2.1<2>:uw    r13.0<1;1,0>:uw                 
// send: store one pair's FP16 word: the values into words or the rounding errors into low.
        send.ugm (16|M0)         null     r6      r2:2    0x0            0x08000584           {A@1,$2} // wr:4+2, rd:0; store.ugm.d32.a64
        mov (16|M0)              r2.0<2>:hf    acc2.0<1;1,0>:f                  {$2.src}
        add (8|M0)               r6.1<2>:ud    r28.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted}
        add (8|M8)               r8.1<2>:ud    r18.0<1;1,0>:ud   r5.0<1;1,0>:ud   {Compacted}
        mov (16|M0)              r2.1<2>:uw    r16.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r6.0<2>:d     r14.0<1;1,0>:d                  
        mov (8|M8)               r8.0<2>:d     r15.0<1;1,0>:d                  
// send: store one pair's FP16 word: the values into words or the rounding errors into low.
        send.ugm (16|M0)         null     r6      r2:2    0x0            0x08000584           {A@1,$3} // wr:4+2, rd:0; store.ugm.d32.a64
// send: end of thread.
(W)     send.gtwy (1|M0)         null     r112    null:0  0x0            0x02000010           {EOT} // wr:1+0, rd:0; end of thread
// Trailer after the thread ends: compiler marker words and illegal-instruction padding.
L12360:
(W)     mov (16|M0)              null<1>:ud    0x319A3841:ud                             
(W)     mov (16|M0)              null<1>:ud    0x31DF39C8:ud                             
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
