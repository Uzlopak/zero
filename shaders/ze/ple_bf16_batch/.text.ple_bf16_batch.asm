// ple_bf16_batch(x, w, y, m, k, n): y[token * n + row] = dot(w[row], x[token]), BF16 w. SIMD16; two rows and
// eight tokens per thread, 16 values per step; bit-identical to ple_bf16. Baseline ple_bf16_batch.cl.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
// Load the arguments.
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r28.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     shl (1|M0)               r29.1<1>:d    r28.6<0;1,0>:d    3:w               {A@1}
(W)     shl (1|M0)               r2.1<1>:d     r28.1<0;1,0>:d    4:w               {Compacted,$0.dst}
(W)     shl (1|M0)               r2.2<1>:d     r28.8<0;1,0>:ub   1:w              
(W)     cmp (16|M0)   (lt)f1.0   null<1>:d     r29.1<0;1,0>:ud   r1.6<0;1,0>:ud   {I@3}
(W)     add (1|M0)               r29.0<1>:d    r2.1<0;1,0>:d     r2.2<0;1,0>:d    {I@2}
(W&f1.0) cmp (16|M0)  (lt)f1.0   null<1>:d     r29.0<0;1,0>:ud   r2.0<0;1,0>:ud   {I@1}
(~f1.0) goto (16|M0)                         L9280                  L9280                
L200:
(W)     add (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     -1:w               {Compacted}
(W)     or (1|M0)                r29.6<1>:d    r29.0<0;1,0>:d    1:w               {Compacted}
(W)     sel (1|M0)    (lt)f0.0   r2.2<1>:ud    r29.0<0;1,0>:ud   r2.1<0;1,0>:ud   {I@2}
(W)     sel (1|M0)    (lt)f0.0   r5.0<1>:ud    r29.6<0;1,0>:ud   r2.1<0;1,0>:ud   {I@2}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.2<0;1,0>:ud    r1.14<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.2<0;1,0>:ud    r1.7<0;1,0>:ud   {AccWrEn}
(W)     cmp (16|M0)   (eq)f1.0   null<1>:d     r1.7<0;1,0>:d     0:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r5.0<0;1,0>:ud    r1.14<0;1,0>:uw  {I@5}
(W)     mach (1|M0)              r7.0<1>:ud    r5.0<0;1,0>:ud    r1.7<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r29.3<1>:d    r4.0<0;1,0>:d                    {I@5}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r29.1<0;1,0>:ud   r1.14<0;1,0>:uw 
(W)     mach (1|M0)              r4.0<1>:ud    r29.1<0;1,0>:ud   r1.7<0;1,0>:ud   {AccWrEn}
(W)     mov (8|M0)               r32.0<1>:w    0x76543210:v                              
(W)     mov (1|M0)               r29.2<1>:ud   r3.0<0;1,0>:ud                   {I@7}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r29.4<1>:d    r1.2<0;1,0>:d                   
(W)     mov (1|M0)               r29.5<1>:d    r1.3<0;1,0>:d                   
(W)     add (1|M0)               r33.1<1>:d    r1.6<0;1,0>:d     -r29.1<0;1,0>:d 
(W)     mov (1|M0)               r33.4<1>:d    r1.0<0;1,0>:d                   
(W)     mov (1|M0)               r33.5<1>:d    r1.1<0;1,0>:d                   
(W)     mov (1|M0)               r33.0<1>:f    r7.0<0;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r29.7<1>:ud   r6.0<0;1,0>:ud                   {I@7}
(W)     mov (1|M0)               r33.3<1>:d    r4.0<0;1,0>:d                    {I@7}
(W)     add (8|M0)               r32.8<1>:w    r32.0<1;1,0>:w    8:w               {I@7}
(W)     mov (1|M0)               r33.2<1>:ud   r3.0<0;1,0>:ud                   {I@7}
(~f1.0) goto (16|M0)                         L808                  L808                
L600:
        mov (16|M0)              r40.0<1>:ud   0x0:ud                             
        mov (16|M0)              r36.0<1>:ud   0x0:ud                             
        mov (16|M0)              r44.0<1>:ud   0x0:ud                             
        mov (16|M0)              r48.0<1>:ud   0x0:ud                             
        mov (16|M0)              r50.0<1>:ud   0x0:ud                             
        mov (16|M0)              r52.0<1>:ud   0x0:ud                             
        mov (16|M0)              r54.0<1>:ud   0x0:ud                             
        mov (16|M0)              r56.0<1>:ud   0x0:ud                             
        mov (16|M0)              r58.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r60.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r64.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r62.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r66.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r68.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r70.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r72.0<1>:f    0.0:f                               {Compacted}
        goto (16|M0)                         L808                  L3080                
L808:
        join (16|M0)                         L3080                                
L824:
(W)     sel (1|M0)    (lt)f0.0   r2.1<1>:ud    r33.1<0;1,0>:ud   0x8:uw             
(W)     shr (1|M0)               r9.1<1>:ud    r1.7<0;1,0>:ud    30:w              
(W)     add (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     -1:w               {Compacted,I@2}
        mov (16|M0)              r72.0<1>:f    0.0:f                               {Compacted}
(W)     sel (1|M0)    (lt)f0.0   r3.1<1>:ud    r3.0<0;1,0>:ud    0x2:uw              {I@1}
(W)     sel (1|M0)    (lt)f0.0   r6.0<1>:ud    r3.0<0;1,0>:ud    0x3:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r3.1<0;1,0>:ud    r1.14<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r5.0<1>:ud    r3.1<0;1,0>:ud    r1.7<0;1,0>:ud   {AccWrEn}
(W)     sel (1|M0)    (lt)f0.0   r9.0<1>:ud    r3.0<0;1,0>:ud    0x4:uw             
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r6.0<0;1,0>:ud    r1.14<0;1,0>:uw  {I@5}
(W)     mach (1|M0)              r8.0<1>:ud    r6.0<0;1,0>:ud    r1.7<0;1,0>:ud   {AccWrEn}
(W)     sel (1|M0)    (lt)f0.0   r2.1<1>:ud    r3.0<0;1,0>:ud    0x5:uw             
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,F@7}
(W)     mul (1|M0)               acc0.0<1>:ud  r9.0<0;1,0>:ud    r1.14<0;1,0>:uw  {I@6}
(W)     mach (1|M0)              r11.0<1>:ud   r9.0<0;1,0>:ud    r1.7<0;1,0>:ud   {AccWrEn}
(W)     sel (1|M0)    (lt)f0.0   r3.1<1>:ud    r3.0<0;1,0>:ud    0x6:uw             
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.1<0;1,0>:ud    r1.14<0;1,0>:uw  {I@6}
(W)     mach (1|M0)              r13.0<1>:ud   r2.1<0;1,0>:ud    r1.7<0;1,0>:ud   {AccWrEn}
(W)     sel (1|M0)    (lt)f0.0   r6.0<1>:ud    r3.0<0;1,0>:ud    0x7:uw             
(W)     mov (1|M0)               r12.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r3.1<0;1,0>:ud    r1.14<0;1,0>:uw  {I@6}
(W)     mach (1|M0)              r15.0<1>:ud   r3.1<0;1,0>:ud    r1.7<0;1,0>:ud   {AccWrEn}
(W)     cmp (16|M0)   (eq)f1.1   null<1>:d     r3.0<0;1,0>:d     0:w              
(W)     mov (1|M0)               r14.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r6.0<0;1,0>:ud    r1.14<0;1,0>:uw  {I@6}
(W)     mach (1|M0)              r17.0<1>:ud   r6.0<0;1,0>:ud    r1.7<0;1,0>:ud   {AccWrEn}
(W)     shl (1|M0)               r2.2<1>:d     r5.0<0;1,0>:d     2:w               {Compacted}
(W)     shl (1|M0)               r9.0<1>:d     r1.7<0;1,0>:d     2:w               {Compacted}
(W)     shr (1|M0)               r2.1<1>:ud    r4.0<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r16.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r74.0<1>:d    r4.0<0;1,0>:d     2:w               {Compacted}
(W)     shl (1|M0)               r6.1<1>:d     r8.0<0;1,0>:d     2:w               {Compacted}
(W)     shl (1|M0)               r3.1<1>:d     r11.0<0;1,0>:d    2:w               {Compacted}
(W)     shr (1|M0)               r3.0<1>:ud    r10.0<0;1,0>:ud   30:w              
(W)     shr (1|M0)               r6.0<1>:ud    r7.0<0;1,0>:ud    30:w              
(W)     shl (1|M0)               r5.1<1>:d     r17.0<0;1,0>:d    2:w               {Compacted,I@7}
(W&~f1.1) sel (1|M0)             r33.6<1>:d    r9.0<0;1,0>:d     0:w               {I@7}
(W)     or (1|M0)                r74.1<1>:d    r2.2<0;1,0>:d     r2.1<0;1,0>:d    {I@7}
(W)     shl (1|M0)               r4.0<1>:d     r13.0<0;1,0>:d    2:w               {Compacted}
(W)     shr (1|M0)               r5.0<1>:ud    r16.0<0;1,0>:ud   30:w               {I@7}
(W)     shr (1|M0)               r9.0<1>:ud    r12.0<0;1,0>:ud   30:w              
(W)     shr (1|M0)               r2.1<1>:ud    r14.0<0;1,0>:ud   30:w              
(W)     shl (1|M0)               r2.2<1>:d     r15.0<0;1,0>:d    2:w               {Compacted}
        mov (16|M0)              r54.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r70.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r56.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r40.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r58.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r36.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r60.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r44.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r64.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r48.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r62.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r50.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r66.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r52.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r68.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r75.4<1>:d    0:w                              
(W)     shl (1|M0)               r74.2<1>:d    r7.0<0;1,0>:d     2:w               {Compacted}
(W)     shl (1|M0)               r74.4<1>:d    r10.0<0;1,0>:d    2:w               {Compacted}
(W)     shl (1|M0)               r74.6<1>:d    r12.0<0;1,0>:d    2:w               {Compacted}
(W&~f1.1) sel (1|M0)             r33.7<1>:d    r9.1<0;1,0>:d     0:w              
(W)     shl (1|M0)               r75.0<1>:d    r14.0<0;1,0>:d    2:w               {Compacted}
(W)     shl (1|M0)               r75.2<1>:d    r16.0<0;1,0>:d    2:w               {Compacted}
(W)     or (1|M0)                r74.5<1>:d    r3.1<0;1,0>:d     r3.0<0;1,0>:d   
(W)     or (1|M0)                r74.3<1>:d    r6.1<0;1,0>:d     r6.0<0;1,0>:d   
(W)     or (1|M0)                r75.3<1>:d    r5.1<0;1,0>:d     r5.0<0;1,0>:d   
(W)     or (1|M0)                r74.7<1>:d    r4.0<0;1,0>:d     r9.0<0;1,0>:d    {Compacted}
(W)     or (1|M0)                r75.1<1>:d    r2.2<0;1,0>:d     r2.1<0;1,0>:d   
// Loop over the k / 16 blocks.
L1680:
(W)     addc (1|M0)              r3.0<1>:ud    r29.2<0;1,0>:ud   r75.4<0;1,0>:ud  {AccWrEn}
(W)     shl (1|M0)               r2.1<1>:d     r3.0<0;1,0>:d     1:w               {Compacted,I@1}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r5.0<1>:ud    r2.1<0;1,0>:ud    r29.4<0;1,0>:ud  {AccWrEn,I@2}
(W)     add (1|M0)               r2.1<1>:ud    r4.0<0;1,0>:ud    r29.3<0;1,0>:ud  {I@2}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r7.0<1>:ud    r29.7<0;1,0>:ud   r75.4<0;1,0>:ud  {AccWrEn}
(W)     shr (1|M0)               r2.3<1>:ud    r3.0<0;1,0>:ud    31:w              
(W)     shl (1|M0)               r3.1<1>:d     r7.0<0;1,0>:d     1:w               {Compacted,I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r9.0<1>:ud    r3.1<0;1,0>:ud    r29.4<0;1,0>:ud  {AccWrEn,I@2}
(W)     add (1|M0)               r2.2<1>:ud    r8.0<0;1,0>:ud    r33.0<0;1,0>:ud  {Compacted,I@2}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r11.0<1>:ud   r33.2<0;1,0>:ud   r75.4<0;1,0>:ud  {AccWrEn}
(W)     shl (1|M0)               r5.1<1>:d     r2.1<0;1,0>:d     1:w               {Compacted}
(W)     shl (1|M0)               r4.1<1>:d     r11.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     mov (1|M0)               r12.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r13.0<1>:ud   r4.1<0;1,0>:ud    r33.4<0;1,0>:ud  {AccWrEn,I@2}
(W)     shr (1|M0)               r5.2<1>:ud    r7.0<0;1,0>:ud    31:w              
(W)     mov (1|M0)               r14.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r15.0<1>:ud   r13.0<0;1,0>:ud   r33.6<0;1,0>:ud  {AccWrEn,I@3}
(W)     shl (1|M0)               r5.3<1>:d     r2.2<0;1,0>:d     1:w              
(W)     mov (1|M0)               r18.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r16.0<1>:ud   r13.0<0;1,0>:ud   r74.0<0;1,0>:ud  {AccWrEn}
(W)     add (1|M0)               r5.4<1>:ud    r12.0<0;1,0>:ud   r33.3<0;1,0>:ud 
(W)     mov (1|M0)               r19.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r17.0<1>:ud   r13.0<0;1,0>:ud   r74.2<0;1,0>:ud  {AccWrEn}
(W)     or (1|M0)                r9.1<1>:d     r5.1<0;1,0>:d     r2.3<0;1,0>:d   
(W)     mov (1|M0)               r22.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r20.0<1>:ud   r13.0<0;1,0>:ud   r74.4<0;1,0>:ud  {AccWrEn}
(W)     shr (1|M0)               r4.1<1>:ud    r11.0<0;1,0>:ud   30:w              
(W)     mov (1|M0)               r23.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r21.0<1>:ud   r13.0<0;1,0>:ud   r74.6<0;1,0>:ud  {AccWrEn}
(W)     or (1|M0)                r4.0<1>:d     r5.3<0;1,0>:d     r5.2<0;1,0>:d   
(W)     shl (1|M0)               r4.2<1>:d     r5.4<0;1,0>:d     2:w               {I@7}
(W)     mov (1|M0)               r26.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r3.0<1>:ud    r13.0<0;1,0>:ud   r75.0<0;1,0>:ud  {AccWrEn}
(W)     mov (1|M0)               r3.2<2>:d     r5.0<0;1,0>:d                   
(W)     mov (1|M0)               r3.4<2>:d     r9.0<0;1,0>:d                   
(W)     add3 (1|M0)              r3.3<2>:ud    r6.0<0;0>:ud      r9.1<0;0>:ud      r29.5<0>:ud     
(W)     add3 (1|M0)              r3.5<2>:ud    r10.0<0;0>:ud     r4.0<0;0>:ud      r29.5<0>:ud      {I@7}
(W)     or (1|M0)                r8.0<1>:d     r4.2<0;1,0>:d     r4.1<0;1,0>:d    {I@7}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r12.0<1>:ud   r13.0<0;1,0>:ud   r75.2<0;1,0>:ud  {AccWrEn}
(W)     mov (2|M0)               r24.0<1>:ud   r3.2<1;1,0>:ud                   {I@5}
(W)     mov (2|M0)               r11.0<1>:ud   r3.4<1;1,0>:ud                   {I@5}
(W)     add3 (1|M0)              r12.1<1>:ud   r14.0<0;0>:ud     r8.0<0;0>:ud      r33.5<0>:ud      {I@5}
(W)     mov (1|M0)               r27.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
// Block read: 16 BF16 values of one of the two rows.
(W)     send.ugm (1|M0)          r25      r24     null:0  0x0            0x0210C580           {A@4,$1} // wr:1+0, rd:1; load.ugm.d32x8t.a64
// Block read: 16 BF16 values of one of the two rows.
(W)     send.ugm (1|M0)          r6       r11     null:0  0x0            0x0210C580           {A@3,$2} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     mov (1|M0)               r2.2<2>:d     r13.0<0;1,0>:d                  
(W)     mov (1|M0)               r2.4<2>:d     r15.0<0;1,0>:d                  
(W)     mov (1|M0)               r2.6<2>:d     r16.0<0;1,0>:d                  
(W)     mov (1|M0)               r3.6<2>:d     r3.0<0;1,0>:d                   
(W)     mov (1|M0)               r4.0<2>:f     r17.0<0;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r3.2<2>:d     r20.0<0;1,0>:d                  
(W)     mov (1|M0)               r4.2<2>:d     r12.0<0;1,0>:d                  
(W)     mov (1|M0)               r3.4<2>:d     r21.0<0;1,0>:d                  
(W)     mov (1|M0)               r2.3<2>:d     r12.1<0;1,0>:d                   {I@7}
(W)     add3 (1|M0)              r2.5<2>:ud    r18.0<0;0>:ud     r12.1<0;0>:ud     r33.7<0>:ud     
(W)     add3 (1|M0)              r2.7<2>:ud    r19.0<0;0>:ud     r12.1<0;0>:ud     r74.1<0>:ud     
(W)     add3 (1|M0)              r4.1<2>:ud    r22.0<0;0>:ud     r12.1<0;0>:ud     r74.3<0>:ud     
(W)     add3 (1|M0)              r3.3<2>:ud    r23.0<0;0>:ud     r12.1<0;0>:ud     r74.5<0>:ud     
(W)     add3 (1|M0)              r3.5<2>:ud    r26.0<0;0>:ud     r12.1<0;0>:ud     r74.7<0>:ud     
(W)     add3 (1|M0)              r3.7<2>:ud    r7.0<0;0>:ud      r12.1<0;0>:ud     r75.1<0>:ud     
(W)     add3 (1|M0)              r4.3<2>:ud    r27.0<0;0>:ud     r12.1<0;0>:ud     r75.3<0>:ud     
(W)     mov (2|M0)               r5.0<1>:ud    r2.2<1;1,0>:ud                   {I@7}
(W)     mov (2|M0)               r8.0<1>:ud    r2.4<1;1,0>:ud                   {I@7}
(W)     mov (2|M0)               r9.0<1>:ud    r2.6<1;1,0>:ud                   {I@7}
(W)     mov (2|M0)               r10.0<1>:f    r4.0<1;1,0>:f                    {Compacted,A@1}
        sync.nop                             null                             {Compacted,$2.src}
(W)     mov (2|M0)               r11.0<1>:ud   r3.2<1;1,0>:ud                   {I@7}
(W)     mov (2|M0)               r13.0<1>:ud   r3.4<1;1,0>:ud                   {I@7}
(W)     mov (2|M0)               r14.0<1>:ud   r3.6<1;1,0>:ud                   {I@7}
(W)     mov (2|M0)               r15.0<1>:ud   r4.2<1;1,0>:ud                   {I@7}
// Block read: 16 floats of one of the eight tokens.
(W)     send.ugm (1|M0)          r18      r5      null:0  0x0            0x0220D580           {A@7,$3} // wr:1+0, rd:2; load.ugm.d32x16t.a64
// Block read: 16 floats of one of the eight tokens.
(W)     send.ugm (1|M0)          r22      r8      null:0  0x0            0x0220D580           {A@6,$4} // wr:1+0, rd:2; load.ugm.d32x16t.a64
// Block read: 16 floats of one of the eight tokens.
(W)     send.ugm (1|M0)          r26      r9      null:0  0x0            0x0220D580           {A@5,$5} // wr:1+0, rd:2; load.ugm.d32x16t.a64
        sync.nop                             null                             {Compacted,F@1}
// Block read: 16 floats of one of the eight tokens.
(W)     send.ugm (1|M0)          r30      r10     null:0  0x0            0x0220D580           {$6} // wr:1+0, rd:2; load.ugm.d32x16t.a64
// Block read: 16 floats of one of the eight tokens.
(W)     send.ugm (1|M0)          r34      r11     null:0  0x0            0x0220D580           {A@4,$7} // wr:1+0, rd:2; load.ugm.d32x16t.a64
// Block read: 16 floats of one of the eight tokens.
(W)     send.ugm (1|M0)          r38      r13     null:0  0x0            0x0220D580           {A@3,$8} // wr:1+0, rd:2; load.ugm.d32x16t.a64
// Block read: 16 floats of one of the eight tokens.
(W)     send.ugm (1|M0)          r42      r14     null:0  0x0            0x0220D580           {A@2,$9} // wr:1+0, rd:2; load.ugm.d32x16t.a64
// Block read: 16 floats of one of the eight tokens.
(W)     send.ugm (1|M0)          r46      r15     null:0  0x0            0x0220D580           {A@1,$10} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     add (1|M0)               r75.4<1>:d    r75.4<0;1,0>:d    16:w              
(W)     cmp (16|M0)   (lt)f1.1   null<1>:d     r75.4<0;1,0>:ud   r1.7<0;1,0>:ud   {I@1}
        mov (16|M0)              r16.0<1>:d    r25.0<1;1,0>:uw                  {$1.dst}
        mov (16|M0)              r20.0<1>:d    r6.0<1;1,0>:uw                   {$2.dst}
        shl (16|M0)              r16.0<1>:d    r16.0<1;1,0>:d    16:w               {Compacted,I@2}
        shl (16|M0)              r20.0<1>:d    r20.0<1;1,0>:d    16:w               {Compacted,I@2}
        sync.nop                             null                             {Compacted,$3.dst}
        mad (16|M0)              r68.0<1>:f    r68.0<1;0>:f      r18.0<1;0>:f      r16.0<1>:f       {Compacted,I@2}
        mad (16|M0)              r52.0<1>:f    r52.0<1;0>:f      r18.0<1;0>:f      r20.0<1>:f       {Compacted,I@1}
        mad (16|M0)              r66.0<1>:f    r66.0<1;0>:f      r22.0<1;0>:f      r16.0<1>:f       {Compacted,$4.dst}
        mad (16|M0)              r50.0<1>:f    r50.0<1;0>:f      r22.0<1;0>:f      r20.0<1>:f       {Compacted}
        mad (16|M0)              r62.0<1>:f    r62.0<1;0>:f      r26.0<1;0>:f      r16.0<1>:f       {Compacted,$5.dst}
        mad (16|M0)              r48.0<1>:f    r48.0<1;0>:f      r26.0<1;0>:f      r20.0<1>:f       {Compacted}
        mad (16|M0)              r64.0<1>:f    r64.0<1;0>:f      r30.0<1;0>:f      r16.0<1>:f       {Compacted,$6.dst}
        mad (16|M0)              r44.0<1>:f    r44.0<1;0>:f      r30.0<1;0>:f      r20.0<1>:f       {Compacted}
        mad (16|M0)              r60.0<1>:f    r60.0<1;0>:f      r34.0<1;0>:f      r16.0<1>:f       {Compacted,$7.dst}
        mad (16|M0)              r36.0<1>:f    r36.0<1;0>:f      r34.0<1;0>:f      r20.0<1>:f       {Compacted}
        mad (16|M0)              r58.0<1>:f    r58.0<1;0>:f      r38.0<1;0>:f      r16.0<1>:f       {Compacted,$8.dst}
        mad (16|M0)              r40.0<1>:f    r40.0<1;0>:f      r38.0<1;0>:f      r20.0<1>:f       {Compacted}
        mad (16|M0)              r56.0<1>:f    r56.0<1;0>:f      r42.0<1;0>:f      r16.0<1>:f       {Compacted,$9.dst}
        mad (16|M0)              r70.0<1>:f    r70.0<1;0>:f      r42.0<1;0>:f      r20.0<1>:f       {Compacted}
        mad (16|M0)              r54.0<1>:f    r54.0<1;0>:f      r46.0<1;0>:f      r16.0<1>:f       {Compacted,$10.dst}
        mad (16|M0)              r72.0<1>:f    r72.0<1;0>:f      r46.0<1;0>:f      r20.0<1>:f       {Compacted}
// Next block.
(f1.1)  goto.b (16|M0)                       L3080                  L1680                
// Sum each (row, token) over the lanes; lane 0 stores those inside n and m.
L3080:
        join (16|M0)                         L9280                                
L3096:
(W)     mov (16|M0)              r4.0<1>:f     0.0:f                               {Compacted}
        mov (16|M0)              r4.0<1>:f     r68.0<1;1,0>:f                   {Compacted}
        cmp (16|M0)   (eq)f0.1   null<1>:w     r32.0<1;1,0>:w    0:w              
(W)     add (8|M0)               r6.0<1>:f     r4.0<1;1,0>:f     r5.0<1;1,0>:f    {Compacted,F@1}
(W)     shl (1|M0)               r2.1<1>:d     r29.0<0;1,0>:d    2:w               {Compacted}
(W)     mov (4|M0)               r7.0<1>:ud    r6.4<1;1,0>:ud                   {F@1}
(f0.1)  cmp (16|M0)   (ne)f0.1   null<1>:d     r1.6<0;1,0>:d     r29.1<0;1,0>:d  
(W)     addc (1|M0)              r76.0<1>:ud   r2.1<0;1,0>:ud    r1.4<0;1,0>:ud   {AccWrEn,I@3}
(W)     add (4|M0)               r8.0<1>:f     r6.0<1;1,0>:f     r7.0<1;1,0>:f    {I@3}
(W)     shr (1|M0)               r2.2<1>:ud    r29.0<0;1,0>:ud   30:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r8.4<1>:f     r8.0<0;1,0>:f     r8.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r8.5<1>:f     r8.1<0;1,0>:f     r8.3<0;1,0>:f   
(W)     add3 (1|M0)              r75.5<1>:ud   r3.0<0;0>:ud      r2.2<0;0>:ud      r1.5<0>:ud       {I@1}
(W)     add (1|M0)               r78.0<1>:f    r8.4<0;1,0>:f     r8.5<0;1,0>:f    {F@1}
(~f0.1) goto (16|M0)                         L3464                  L3464                
L3312:
(W)     mul (1|M0)               acc0.0<1>:ud  r29.1<0;1,0>:ud   r2.0<0;1,0>:uw  
(W)     mach (1|M0)              r4.0<1>:ud    r29.1<0;1,0>:ud   r2.0<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r2.3<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r2.1<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.2<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r6.0<1>:ud    r76.0<0;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r5.0<1>:d     r2.3<0;1,0>:d     r2.2<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r8.0<2>:f     r6.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r8.1<2>:ud    r7.0<0;0>:ud      r75.5<0;0>:ud     r5.0<0>:ud       {I@1}
// Store one y[token * n + row].
(W)     send.ugm (1|M0)          null     r8      r78:1   0x0            0x02008584           {A@1,$11} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L3464:
        join (16|M0)                         L9280                                
L3480:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                             
        mov (16|M0)              r3.0<1>:ud    r66.0<1;1,0>:ud                 
        cmp (16|M0)   (eq)f0.0   null<1>:w     r32.0<1;1,0>:w    0:w              
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,I@2}
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
(f0.0)  cmp (16|M0)   (gt)f0.0   null<1>:d     r33.1<0;1,0>:ud   0x1:uw             
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.1<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r80.0<1>:f    r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f0.0) goto (16|M0)                         L3816                  L3816                
L3648:
(W)     add (1|M0)               r2.1<1>:d     r29.1<0;1,0>:d    1:w               {Compacted,F@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.1<0;1,0>:ud    r2.0<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.1<0;1,0>:ud    r2.0<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r6.0<1>:ud    r76.0<0;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,I@2}
        sync.nop                             null                             {Compacted,$11.src}
(W)     or (1|M0)                r8.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r10.0<2>:f    r6.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r10.1<2>:ud   r7.0<0;0>:ud      r75.5<0;0>:ud     r8.0<0>:ud       {I@1}
// Store one y[token * n + row].
(W)     send.ugm (1|M0)          null     r10     r80:1   0x0            0x02008584           {A@1,$12} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L3816:
        join (16|M0)                         L9280                                
L3832:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                             
        mov (16|M0)              r3.0<1>:ud    r62.0<1;1,0>:ud                 
        cmp (16|M0)   (eq)f1.1   null<1>:w     r32.0<1;1,0>:w    0:w              
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,I@2}
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
(f1.1)  cmp (16|M0)   (gt)f1.1   null<1>:d     r33.1<0;1,0>:ud   0x2:uw             
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.1<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r82.0<1>:f    r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f1.1) goto (16|M0)                         L4176                  L4176                
L4000:
(W)     add (1|M0)               r2.1<1>:d     r29.1<0;1,0>:d    2:w               {Compacted,F@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.1<0;1,0>:ud    r2.0<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.1<0;1,0>:ud    r2.0<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r6.0<1>:ud    r76.0<0;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,I@2}
        sync.nop                             null                             {Compacted,$11.src}
(W)     or (1|M0)                r8.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$12.src}
(W)     mov (1|M0)               r10.0<2>:f    r6.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r10.1<2>:ud   r7.0<0;0>:ud      r75.5<0;0>:ud     r8.0<0>:ud       {I@1}
// Store one y[token * n + row].
(W)     send.ugm (1|M0)          null     r10     r82:1   0x0            0x02008584           {A@1,$13} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L4176:
        join (16|M0)                         L9280                                
L4192:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                             
        mov (16|M0)              r3.0<1>:ud    r64.0<1;1,0>:ud                 
        cmp (16|M0)   (eq)f1.0   null<1>:w     r32.0<1;1,0>:w    0:w              
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,I@2}
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
(f1.0)  cmp (16|M0)   (gt)f1.0   null<1>:d     r33.1<0;1,0>:ud   0x3:uw             
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.1<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r84.0<1>:f    r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f1.0) goto (16|M0)                         L4544                  L4544                
L4360:
(W)     add (1|M0)               r2.1<1>:d     r29.1<0;1,0>:d    3:w               {Compacted,F@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.1<0;1,0>:ud    r2.0<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.1<0;1,0>:ud    r2.0<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r6.0<1>:ud    r76.0<0;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,I@2}
        sync.nop                             null                             {Compacted,$11.src}
(W)     or (1|M0)                r8.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.allrd                           ($12,$13)                
(W)     mov (1|M0)               r10.0<2>:f    r6.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r10.1<2>:ud   r7.0<0;0>:ud      r75.5<0;0>:ud     r8.0<0>:ud       {I@1}
// Store one y[token * n + row].
(W)     send.ugm (1|M0)          null     r10     r84:1   0x0            0x02008584           {A@1,$14} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L4544:
        join (16|M0)                         L9280                                
L4560:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                             
        mov (16|M0)              r3.0<1>:ud    r60.0<1;1,0>:ud                 
        cmp (16|M0)   (eq)f0.1   null<1>:w     r32.0<1;1,0>:w    0:w              
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,I@2}
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
(f0.1)  cmp (16|M0)   (gt)f0.1   null<1>:d     r33.1<0;1,0>:ud   0x4:uw             
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.1<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r86.0<1>:f    r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f0.1) goto (16|M0)                         L4912                  L4912                
L4728:
(W)     add (1|M0)               r2.1<1>:d     r29.1<0;1,0>:d    4:w               {Compacted,F@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.1<0;1,0>:ud    r2.0<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.1<0;1,0>:ud    r2.0<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r6.0<1>:ud    r76.0<0;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,I@2}
        sync.nop                             null                             {Compacted,$11.src}
(W)     or (1|M0)                r8.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.allrd                           ($12,$13,$14)                
(W)     mov (1|M0)               r10.0<2>:f    r6.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r10.1<2>:ud   r7.0<0;0>:ud      r75.5<0;0>:ud     r8.0<0>:ud       {I@1}
// Store one y[token * n + row].
(W)     send.ugm (1|M0)          null     r10     r86:1   0x0            0x02008584           {A@1,$15} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L4912:
        join (16|M0)                         L9280                                
L4928:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                             
        mov (16|M0)              r3.0<1>:ud    r58.0<1;1,0>:ud                 
        cmp (16|M0)   (eq)f0.0   null<1>:w     r32.0<1;1,0>:w    0:w              
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,I@2}
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
(f0.0)  cmp (16|M0)   (gt)f0.0   null<1>:d     r33.1<0;1,0>:ud   0x5:uw             
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.1<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r88.0<1>:f    r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f0.0) goto (16|M0)                         L5280                  L5280                
L5096:
(W)     add (1|M0)               r2.1<1>:d     r29.1<0;1,0>:d    5:w               {Compacted,F@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.1<0;1,0>:ud    r2.0<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.1<0;1,0>:ud    r2.0<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r6.0<1>:ud    r76.0<0;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,I@2}
        sync.nop                             null                             {Compacted,$11.src}
(W)     or (1|M0)                r8.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.allrd                           ($12,$13,$14,$15)                
(W)     mov (1|M0)               r10.0<2>:f    r6.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r10.1<2>:ud   r7.0<0;0>:ud      r75.5<0;0>:ud     r8.0<0>:ud       {I@1}
// Store one y[token * n + row].
(W)     send.ugm (1|M0)          null     r10     r88:1   0x0            0x02008584           {A@1,$0} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L5280:
        join (16|M0)                         L9280                                
L5296:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                             
        mov (16|M0)              r3.0<1>:ud    r56.0<1;1,0>:ud                 
        cmp (16|M0)   (eq)f1.1   null<1>:w     r32.0<1;1,0>:w    0:w              
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,I@2}
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
(f1.1)  cmp (16|M0)   (gt)f1.1   null<1>:d     r33.1<0;1,0>:ud   0x6:uw             
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.1<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r90.0<1>:f    r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f1.1) goto (16|M0)                         L5648                  L5648                
L5464:
(W)     add (1|M0)               r2.1<1>:d     r29.1<0;1,0>:d    6:w               {Compacted,F@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.1<0;1,0>:ud    r2.0<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.1<0;1,0>:ud    r2.0<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r6.0<1>:ud    r76.0<0;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,I@2}
        sync.nop                             null                             {Compacted,$11.src}
(W)     or (1|M0)                r8.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.allrd                           ($0,$12,$13,$14,$15)                
(W)     mov (1|M0)               r10.0<2>:f    r6.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r10.1<2>:ud   r7.0<0;0>:ud      r75.5<0;0>:ud     r8.0<0>:ud       {I@1}
// Store one y[token * n + row].
(W)     send.ugm (1|M0)          null     r10     r90:1   0x0            0x02008584           {A@1,$1} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L5648:
        join (16|M0)                         L9280                                
L5664:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                             
        mov (16|M0)              r3.0<1>:ud    r54.0<1;1,0>:ud                 
        cmp (16|M0)   (eq)f1.0   null<1>:w     r32.0<1;1,0>:w    0:w              
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,I@2}
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
(f1.0)  cmp (16|M0)   (gt)f1.0   null<1>:d     r33.1<0;1,0>:ud   0x7:uw             
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.1<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r92.0<1>:f    r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f1.0) goto (16|M0)                         L6016                  L6016                
L5832:
(W)     add (1|M0)               r2.1<1>:d     r29.1<0;1,0>:d    7:w               {Compacted,F@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.1<0;1,0>:ud    r2.0<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.1<0;1,0>:ud    r2.0<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r6.0<1>:ud    r76.0<0;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,I@2}
        sync.nop                             null                             {Compacted,$11.src}
(W)     or (1|M0)                r8.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.allrd                           ($0,$1,$12,$13,$14,$15)                
(W)     mov (1|M0)               r10.0<2>:f    r6.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r10.1<2>:ud   r7.0<0;0>:ud      r75.5<0;0>:ud     r8.0<0>:ud       {I@1}
// Store one y[token * n + row].
(W)     send.ugm (1|M0)          null     r10     r92:1   0x0            0x02008584           {A@1,$2} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L6016:
        join (16|M0)                         L9280                                
L6032:
(W)     cmp (16|M0)   (lt)f0.1   null<1>:d     r29.6<0;1,0>:ud   r2.0<0;1,0>:ud  
(W)     mov (16|M0)              r6.0<1>:f     0.0:f                               {Compacted}
        mov (16|M0)              r6.0<1>:f     r52.0<1;1,0>:f                   {Compacted}
(f0.1)  cmp (16|M0)   (eq)f0.1   null<1>:w     r32.0<1;1,0>:w    0:w              
        sync.nop                             null                             {Compacted,$11.src}
(W)     add (8|M0)               r8.0<1>:f     r6.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,F@1}
(W)     cmp (16|M0)   (lt)f1.0   null<1>:d     r29.6<0;1,0>:ud   r2.0<0;1,0>:ud  
        cmp (16|M0)   (eq)f0.0   null<1>:w     r32.0<1;1,0>:w    0:w              
(W)     mov (4|M0)               r9.0<1>:ud    r8.4<1;1,0>:ud                   {F@1}
(W)     mov (1|M0)               r2.2<1>:hf    0x1:hf                             
(W)     addc (1|M0)              r77.0<1>:ud   r76.0<0;1,0>:ud   0x4:ud              {AccWrEn}
(f0.1)  cmp (16|M0)   (ne)f0.1   null<1>:d     r1.6<0;1,0>:d     r29.1<0;1,0>:d  
        sync.allrd                           ($0,$1,$2,$12,$13,$14,$15)                
(W)     add (4|M0)               r10.0<1>:f    r8.0<1;1,0>:f     r9.0<1;1,0>:f    {I@3}
(f0.0)  sel (16|M0)              r3.0<1>:uw    r2.2<0;1,0>:uw    0x0:uw              {Compacted,F@2}
(f1.0)  sel (16|M0)              acc2.0<1>:uw  r2.2<0;1,0>:uw    0x0:uw             
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r10.4<1>:f    r10.0<0;1,0>:f    r10.2<0;1,0>:f   {F@1}
(W)     add (1|M0)               r10.5<1>:f    r10.1<0;1,0>:f    r10.3<0;1,0>:f  
        and (16|M0)   (ne)f0.0   null<1>:uw    r3.0<1;1,0>:uw    acc2.0<1;1,0>:uw {I@3}
(W)     add (1|M0)               r75.6<1>:ud   r5.0<0;1,0>:ud    r75.5<0;1,0>:ud  {I@2}
(W)     add (1|M0)               r94.0<1>:f    r10.4<0;1,0>:f    r10.5<0;1,0>:f   {F@1}
(~f0.1) goto (16|M0)                         L6504                  L6504                
L6352:
(W)     mul (1|M0)               acc0.0<1>:ud  r29.1<0;1,0>:ud   r2.0<0;1,0>:uw  
(W)     mach (1|M0)              r4.0<1>:ud    r29.1<0;1,0>:ud   r2.0<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r2.3<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r2.1<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.2<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r6.0<1>:ud    r77.0<0;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r5.0<1>:d     r2.3<0;1,0>:d     r2.2<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r8.0<2>:f     r6.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r8.1<2>:ud    r7.0<0;0>:ud      r75.6<0;0>:ud     r5.0<0>:ud       {I@1}
// Store one y[token * n + row].
(W)     send.ugm (1|M0)          null     r8      r94:1   0x0            0x02008584           {A@1,$3} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L6504:
        join (16|M0)                         L9280                                
L6520:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                             
(W)     cmp (16|M0)   (gt)f0.1   null<1>:d     r33.1<0;1,0>:ud   0x1:uw             
        mov (16|M0)              r3.0<1>:f     r50.0<1;1,0>:f                   {Compacted,I@2}
(W)     mov (1|M0)               r8.0<1>:uw    0x1:uw                              {$3.src}
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,F@1}
(f0.1)  sel (16|M0)              acc0.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw              {I@1}
(f0.0)  sel (16|M0)              acc2.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw             
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
        and (16|M0)   (ne)f0.1   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.1<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r96.0<1>:f    r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f0.1) goto (16|M0)                         L6888                  L6888                
L6728:
(W)     add (1|M0)               r2.1<1>:d     r29.1<0;1,0>:d    1:w               {Compacted,F@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.1<0;1,0>:ud    r2.0<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.1<0;1,0>:ud    r2.0<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r6.0<1>:ud    r77.0<0;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r8.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r10.0<2>:f    r6.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r10.1<2>:ud   r7.0<0;0>:ud      r75.6<0;0>:ud     r8.0<0>:ud       {I@1}
// Store one y[token * n + row].
(W)     send.ugm (1|M0)          null     r10     r96:1   0x0            0x02008584           {A@1,$4} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L6888:
        join (16|M0)                         L9280                                
L6904:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                             
(W)     cmp (16|M0)   (gt)f1.1   null<1>:d     r33.1<0;1,0>:ud   0x2:uw             
        mov (16|M0)              r3.0<1>:f     r48.0<1;1,0>:f                   {Compacted,I@2}
(W)     mov (1|M0)               r8.0<1>:uw    0x1:uw                             
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,F@1}
(f1.1)  sel (16|M0)              acc0.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw              {I@1}
(f0.0)  sel (16|M0)              acc2.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw             
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
        and (16|M0)   (ne)f1.1   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.1<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r98.0<1>:f    r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f1.1) goto (16|M0)                         L7280                  L7280                
L7112:
(W)     add (1|M0)               r2.1<1>:d     r29.1<0;1,0>:d    2:w               {Compacted,F@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.1<0;1,0>:ud    r2.0<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.1<0;1,0>:ud    r2.0<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r6.0<1>:ud    r77.0<0;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r8.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$4.src}
(W)     mov (1|M0)               r10.0<2>:f    r6.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r10.1<2>:ud   r7.0<0;0>:ud      r75.6<0;0>:ud     r8.0<0>:ud       {I@1}
// Store one y[token * n + row].
(W)     send.ugm (1|M0)          null     r10     r98:1   0x0            0x02008584           {A@1,$5} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L7280:
        join (16|M0)                         L9280                                
L7296:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                             
(W)     cmp (16|M0)   (gt)f1.0   null<1>:d     r33.1<0;1,0>:ud   0x3:uw             
        mov (16|M0)              r3.0<1>:f     r44.0<1;1,0>:f                   {Compacted,I@2}
(W)     mov (1|M0)               r8.0<1>:uw    0x1:uw                             
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,F@1}
(f1.0)  sel (16|M0)              acc0.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw              {I@1}
(f0.0)  sel (16|M0)              acc2.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw             
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
        and (16|M0)   (ne)f1.0   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.1<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r100.0<1>:f   r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f1.0) goto (16|M0)                         L7680                  L7680                
L7504:
(W)     add (1|M0)               r2.1<1>:d     r29.1<0;1,0>:d    3:w               {Compacted,F@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.1<0;1,0>:ud    r2.0<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.1<0;1,0>:ud    r2.0<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r6.0<1>:ud    r77.0<0;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r8.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.allrd                           ($4,$5)                
(W)     mov (1|M0)               r10.0<2>:f    r6.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r10.1<2>:ud   r7.0<0;0>:ud      r75.6<0;0>:ud     r8.0<0>:ud       {I@1}
// Store one y[token * n + row].
(W)     send.ugm (1|M0)          null     r10     r100:1  0x0            0x02008584           {A@1,$6} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L7680:
        join (16|M0)                         L9280                                
L7696:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                             
(W)     cmp (16|M0)   (gt)f0.1   null<1>:d     r33.1<0;1,0>:ud   0x4:uw             
        mov (16|M0)              r3.0<1>:f     r36.0<1;1,0>:f                   {Compacted,I@2}
(W)     mov (1|M0)               r8.0<1>:uw    0x1:uw                             
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,F@1}
(f0.1)  sel (16|M0)              acc0.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw              {I@1}
(f0.0)  sel (16|M0)              acc2.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw             
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
        and (16|M0)   (ne)f0.1   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.1<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r102.0<1>:f   r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f0.1) goto (16|M0)                         L8080                  L8080                
L7904:
(W)     add (1|M0)               r2.1<1>:d     r29.1<0;1,0>:d    4:w               {Compacted,F@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.1<0;1,0>:ud    r2.0<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.1<0;1,0>:ud    r2.0<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r6.0<1>:ud    r77.0<0;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r8.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.allrd                           ($4,$5,$6)                
(W)     mov (1|M0)               r10.0<2>:f    r6.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r10.1<2>:ud   r7.0<0;0>:ud      r75.6<0;0>:ud     r8.0<0>:ud       {I@1}
// Store one y[token * n + row].
(W)     send.ugm (1|M0)          null     r10     r102:1  0x0            0x02008584           {A@1,$7} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L8080:
        join (16|M0)                         L9280                                
L8096:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                             
(W)     cmp (16|M0)   (gt)f1.1   null<1>:d     r33.1<0;1,0>:ud   0x5:uw             
        mov (16|M0)              r3.0<1>:f     r40.0<1;1,0>:f                   {Compacted,I@2}
(W)     mov (1|M0)               r8.0<1>:uw    0x1:uw                             
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,F@1}
(f1.1)  sel (16|M0)              acc0.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw              {I@1}
(f0.0)  sel (16|M0)              acc2.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw             
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
        and (16|M0)   (ne)f1.1   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.1<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r104.0<1>:f   r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f1.1) goto (16|M0)                         L8480                  L8480                
L8304:
(W)     add (1|M0)               r2.1<1>:d     r29.1<0;1,0>:d    5:w               {Compacted,F@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.1<0;1,0>:ud    r2.0<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.1<0;1,0>:ud    r2.0<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r6.0<1>:ud    r77.0<0;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r8.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.allrd                           ($4,$5,$6,$7)                
(W)     mov (1|M0)               r10.0<2>:f    r6.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r10.1<2>:ud   r7.0<0;0>:ud      r75.6<0;0>:ud     r8.0<0>:ud       {I@1}
// Store one y[token * n + row].
(W)     send.ugm (1|M0)          null     r10     r104:1  0x0            0x02008584           {A@1,$8} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L8480:
        join (16|M0)                         L9280                                
L8496:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                             
(W)     cmp (16|M0)   (gt)f1.0   null<1>:d     r33.1<0;1,0>:ud   0x6:uw             
        mov (16|M0)              r3.0<1>:f     r70.0<1;1,0>:f                   {Compacted,I@2}
(W)     mov (1|M0)               r8.0<1>:uw    0x1:uw                             
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,F@1}
(f1.0)  sel (16|M0)              acc0.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw              {I@1}
(f0.0)  sel (16|M0)              acc2.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw             
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
        and (16|M0)   (ne)f1.0   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.1<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r106.0<1>:f   r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f1.0) goto (16|M0)                         L8880                  L8880                
L8704:
(W)     add (1|M0)               r2.1<1>:d     r29.1<0;1,0>:d    6:w               {Compacted,F@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.1<0;1,0>:ud    r2.0<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.1<0;1,0>:ud    r2.0<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r6.0<1>:ud    r77.0<0;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r8.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.allrd                           ($4,$5,$6,$7,$8)                
(W)     mov (1|M0)               r10.0<2>:f    r6.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r10.1<2>:ud   r7.0<0;0>:ud      r75.6<0;0>:ud     r8.0<0>:ud       {I@1}
// Store one y[token * n + row].
(W)     send.ugm (1|M0)          null     r10     r106:1  0x0            0x02008584           {A@1,$9} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L8880:
        join (16|M0)                         L9280                                
L8896:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                             
(W)     cmp (16|M0)   (gt)f0.1   null<1>:d     r33.1<0;1,0>:ud   0x7:uw             
        mov (16|M0)              r3.0<1>:f     r72.0<1;1,0>:f                   {Compacted,I@2}
(W)     mov (1|M0)               r8.0<1>:uw    0x1:uw                             
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,F@1}
(f0.1)  sel (16|M0)              acc0.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw              {I@1}
(f0.0)  sel (16|M0)              acc2.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw             
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
        and (16|M0)   (ne)f0.1   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.1<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r108.0<1>:f   r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f0.1) goto (16|M0)                         L9280                  L9280                
L9104:
(W)     add (1|M0)               r2.1<1>:d     r29.1<0;1,0>:d    7:w               {Compacted,F@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.1<0;1,0>:ud    r2.0<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.1<0;1,0>:ud    r2.0<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r6.0<1>:ud    r77.0<0;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r8.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.allrd                           ($4,$5,$6,$7,$8,$9)                
(W)     mov (1|M0)               r10.0<2>:f    r6.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r10.1<2>:ud   r7.0<0;0>:ud      r75.6<0;0>:ud     r8.0<0>:ud       {I@1}
// Store one y[token * n + row].
(W)     send.ugm (1|M0)          null     r10     r108:1  0x0            0x02008584           {A@1,$10} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L9280:
        join (16|M0)                         L9296                                
L9296:
(W)     mov (8|M0)               r127.0<1>:f   r28.0<1;1,0>:f                   {Compacted}
// End of thread.
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L9320:
(W)     mov (16|M0)              null<1>:ud    0xD73F4420:ud                             
(W)     mov (16|M0)              null<1>:ud    0x4B43CD9C:ud                             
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
