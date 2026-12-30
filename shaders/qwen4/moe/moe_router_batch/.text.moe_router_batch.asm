// moe_router_batch(x, w, y, m, k, n, stride): y[token * stride + row] = dot(w[row], x[token]), FP32. SIMD16;
// two rows and eight tokens per thread, 16 values per step. Baseline moe_router_batch.cl.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
// Load the arguments.
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r28.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     shl (1|M0)               r29.1<1>:d    r28.6<0;1,0>:d    3:w               {A@1}
(W)     shl (1|M0)               r2.2<1>:d     r28.1<0;1,0>:d    4:w               {$0.dst}
// Bit 31 selects compact weights. Form byte shifts and the row pointer increment once.
(W)     shr (1|M0) r114.0<1>:ud r2.0<0;1,0>:ud 31:w
(W)     and (1|M0) r2.0<1>:ud r2.0<0;1,0>:ud 0x7FFFFFFF:ud {I@1}
(W)     add (1|M0) r114.1<1>:d -r114.0<0;1,0>:d 2:w {I@2}
(W)     add (1|M0) r114.2<1>:d r114.0<0;1,0>:d 30:w
(W)     shl (1|M0) r114.3<1>:ud r114.1<0;1,0>:ud 5:w {I@2}
(W)     shl (1|M0)               r2.3<1>:d     r28.8<0;1,0>:ub   1:w              
(W)     cmp (16|M0)   (lt)f1.0   null<1>:d     r29.1<0;1,0>:ud   r1.6<0;1,0>:ud   {I@3}
(W)     add (1|M0)               r29.0<1>:d    r2.2<0;1,0>:d     r2.3<0;1,0>:d    {I@2}
(W&f1.0) cmp (16|M0)  (lt)f1.0   null<1>:d     r29.0<0;1,0>:ud   r2.0<0;1,0>:ud   {I@1}
(~f1.0) goto (16|M0)                         L9336                  L9336                
L208:
(W)     add (1|M0)               r2.2<1>:d     r2.0<0;1,0>:d     -1:w               {Compacted}
(W)     or (1|M0)                r29.6<1>:d    r29.0<0;1,0>:d    1:w               {Compacted}
(W)     sel (1|M0)    (lt)f0.0   r2.3<1>:ud    r29.0<0;1,0>:ud   r2.2<0;1,0>:ud   {I@2}
(W)     sel (1|M0)    (lt)f0.0   r5.0<1>:ud    r29.6<0;1,0>:ud   r2.2<0;1,0>:ud   {I@2}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r1.14<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r1.7<0;1,0>:ud   {AccWrEn}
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
(~f1.0) goto (16|M0)                         L816                  L816                
L608:
        mov (16|M0)              r36.0<1>:ud   0x0:ud                             
        mov (16|M0)              r44.0<1>:ud   0x0:ud                             
        mov (16|M0)              r40.0<1>:ud   0x0:ud                             
        mov (16|M0)              r48.0<1>:ud   0x0:ud                             
        mov (16|M0)              r52.0<1>:ud   0x0:ud                             
        mov (16|M0)              r54.0<1>:ud   0x0:ud                             
        mov (16|M0)              r56.0<1>:ud   0x0:ud                             
        mov (16|M0)              r58.0<1>:ud   0x0:ud                             
        mov (16|M0)              r60.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r64.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r66.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r68.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r70.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r72.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r74.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r76.0<1>:f    0.0:f                               {Compacted}
        goto (16|M0)                         L816                  L3024                
L816:
        join (16|M0)                         L3024                                
L832:
(W)     sel (1|M0)    (lt)f0.0   r2.2<1>:ud    r33.1<0;1,0>:ud   0x8:uw             
(W)     shr (1|M0)               r9.1<1>:ud    r1.7<0;1,0>:ud    30:w              
(W)     add (1|M0)               r3.0<1>:d     r2.2<0;1,0>:d     -1:w               {Compacted,I@2}
        mov (16|M0)              r76.0<1>:f    0.0:f                               {Compacted}
(W)     sel (1|M0)    (lt)f0.0   r3.1<1>:ud    r3.0<0;1,0>:ud    0x2:uw              {I@1}
(W)     sel (1|M0)    (lt)f0.0   r6.0<1>:ud    r3.0<0;1,0>:ud    0x3:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r3.1<0;1,0>:ud    r1.14<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r5.0<1>:ud    r3.1<0;1,0>:ud    r1.7<0;1,0>:ud   {AccWrEn}
(W)     sel (1|M0)    (lt)f0.0   r9.0<1>:ud    r3.0<0;1,0>:ud    0x4:uw             
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r6.0<0;1,0>:ud    r1.14<0;1,0>:uw  {I@5}
(W)     mach (1|M0)              r8.0<1>:ud    r6.0<0;1,0>:ud    r1.7<0;1,0>:ud   {AccWrEn}
(W)     sel (1|M0)    (lt)f0.0   r2.2<1>:ud    r3.0<0;1,0>:ud    0x5:uw             
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,F@7}
(W)     mul (1|M0)               acc0.0<1>:ud  r9.0<0;1,0>:ud    r1.14<0;1,0>:uw  {I@6}
(W)     mach (1|M0)              r11.0<1>:ud   r9.0<0;1,0>:ud    r1.7<0;1,0>:ud   {AccWrEn}
(W)     sel (1|M0)    (lt)f0.0   r3.1<1>:ud    r3.0<0;1,0>:ud    0x6:uw             
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.2<0;1,0>:ud    r1.14<0;1,0>:uw  {I@6}
(W)     mach (1|M0)              r13.0<1>:ud   r2.2<0;1,0>:ud    r1.7<0;1,0>:ud   {AccWrEn}
(W)     sel (1|M0)    (lt)f0.0   r6.0<1>:ud    r3.0<0;1,0>:ud    0x7:uw             
(W)     mov (1|M0)               r12.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r3.1<0;1,0>:ud    r1.14<0;1,0>:uw  {I@6}
(W)     mach (1|M0)              r15.0<1>:ud   r3.1<0;1,0>:ud    r1.7<0;1,0>:ud   {AccWrEn}
(W)     cmp (16|M0)   (eq)f1.1   null<1>:d     r3.0<0;1,0>:d     0:w              
(W)     mov (1|M0)               r14.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r6.0<0;1,0>:ud    r1.14<0;1,0>:uw  {I@6}
(W)     mach (1|M0)              r17.0<1>:ud   r6.0<0;1,0>:ud    r1.7<0;1,0>:ud   {AccWrEn}
(W)     shl (1|M0)               r2.3<1>:d     r5.0<0;1,0>:d     2:w               {Compacted}
(W)     shl (1|M0)               r9.0<1>:d     r1.7<0;1,0>:d     2:w               {Compacted}
(W)     shr (1|M0)               r2.2<1>:ud    r4.0<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r16.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r78.0<1>:d    r4.0<0;1,0>:d     2:w               {Compacted}
(W)     shl (1|M0)               r6.1<1>:d     r8.0<0;1,0>:d     2:w               {Compacted}
(W)     shl (1|M0)               r3.1<1>:d     r11.0<0;1,0>:d    2:w               {Compacted}
(W)     shr (1|M0)               r3.0<1>:ud    r10.0<0;1,0>:ud   30:w              
(W)     shr (1|M0)               r6.0<1>:ud    r7.0<0;1,0>:ud    30:w              
(W)     shl (1|M0)               r5.1<1>:d     r17.0<0;1,0>:d    2:w               {Compacted,I@7}
(W&~f1.1) sel (1|M0)             r33.6<1>:d    r9.0<0;1,0>:d     0:w               {I@7}
(W)     or (1|M0)                r78.1<1>:d    r2.3<0;1,0>:d     r2.2<0;1,0>:d    {I@7}
(W)     shl (1|M0)               r4.0<1>:d     r13.0<0;1,0>:d    2:w               {Compacted}
(W)     shr (1|M0)               r5.0<1>:ud    r16.0<0;1,0>:ud   30:w               {I@7}
(W)     shr (1|M0)               r9.0<1>:ud    r12.0<0;1,0>:ud   30:w              
(W)     shr (1|M0)               r2.2<1>:ud    r14.0<0;1,0>:ud   30:w              
(W)     shl (1|M0)               r2.3<1>:d     r15.0<0;1,0>:d    2:w               {Compacted}
        mov (16|M0)              r56.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r74.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r58.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r36.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r60.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r44.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r64.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r40.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r66.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r48.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r68.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r52.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r70.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r54.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r72.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r79.4<1>:d    0:w                              
(W)     shl (1|M0)               r78.2<1>:d    r7.0<0;1,0>:d     2:w               {Compacted}
(W)     shl (1|M0)               r78.4<1>:d    r10.0<0;1,0>:d    2:w               {Compacted}
(W)     shl (1|M0)               r78.6<1>:d    r12.0<0;1,0>:d    2:w               {Compacted}
(W&~f1.1) sel (1|M0)             r33.7<1>:d    r9.1<0;1,0>:d     0:w              
(W)     shl (1|M0)               r79.0<1>:d    r14.0<0;1,0>:d    2:w               {Compacted}
(W)     shl (1|M0)               r79.2<1>:d    r16.0<0;1,0>:d    2:w               {Compacted}
(W)     or (1|M0)                r78.5<1>:d    r3.1<0;1,0>:d     r3.0<0;1,0>:d   
(W)     or (1|M0)                r78.3<1>:d    r6.1<0;1,0>:d     r6.0<0;1,0>:d   
(W)     or (1|M0)                r79.3<1>:d    r5.1<0;1,0>:d     r5.0<0;1,0>:d   
(W)     or (1|M0)                r78.7<1>:d    r4.0<0;1,0>:d     r9.0<0;1,0>:d    {Compacted}
(W)     or (1|M0)                r79.1<1>:d    r2.3<0;1,0>:d     r2.2<0;1,0>:d   
// Loop over the k / 16 blocks.
// Build both weight pointers and the eight clamped input pointers only once.
(W)     addc (1|M0)              r3.0<1>:ud    r29.2<0;1,0>:ud   r79.4<0;1,0>:ud  {AccWrEn}
(W)     shl (1|M0)               r2.2<1>:d     r3.0<0;1,0>:d     r114.1<0;1,0>:ud               {I@1}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r5.0<1>:ud    r2.2<0;1,0>:ud    r29.4<0;1,0>:ud  {AccWrEn,I@2}
(W)     add (1|M0)               r2.3<1>:ud    r4.0<0;1,0>:ud    r29.3<0;1,0>:ud  {I@2}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r7.0<1>:ud    r29.7<0;1,0>:ud   r79.4<0;1,0>:ud  {AccWrEn}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    r114.2<0;1,0>:ud
(W)     shl (1|M0)               r3.1<1>:d     r7.0<0;1,0>:d     r114.1<0;1,0>:ud               {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r9.0<1>:ud    r3.1<0;1,0>:ud    r29.4<0;1,0>:ud  {AccWrEn,I@2}
(W)     add (1|M0)               r2.4<1>:ud    r8.0<0;1,0>:ud    r33.0<0;1,0>:ud  {Compacted,I@2}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r11.0<1>:ud   r33.2<0;1,0>:ud   r79.4<0;1,0>:ud  {AccWrEn}
(W)     shl (1|M0)               r5.2<1>:d     r2.3<0;1,0>:d     r114.1<0;1,0>:ud
(W)     shl (1|M0)               r4.1<1>:d     r11.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     mov (1|M0)               r12.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r13.0<1>:ud   r4.1<0;1,0>:ud    r33.4<0;1,0>:ud  {AccWrEn,I@2}
(W)     add (1|M0)               r2.2<1>:ud    r12.0<0;1,0>:ud   r33.3<0;1,0>:ud  {I@2}
(W)     mov (1|M0)               r14.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r15.0<1>:ud   r13.0<0;1,0>:ud   r33.6<0;1,0>:ud  {AccWrEn,I@3}
(W)     shr (1|M0)               r2.5<1>:ud    r11.0<0;1,0>:ud   30:w              
(W)     mov (1|M0)               r18.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r16.0<1>:ud   r13.0<0;1,0>:ud   r78.0<0;1,0>:ud  {AccWrEn}
(W)     shl (1|M0)               r3.1<1>:d     r2.2<0;1,0>:d     2:w               {I@6}
(W)     mov (1|M0)               r19.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r17.0<1>:ud   r13.0<0;1,0>:ud   r78.2<0;1,0>:ud  {AccWrEn}
(W)     shr (1|M0)               r5.3<1>:ud    r7.0<0;1,0>:ud    r114.2<0;1,0>:ud
(W)     mov (1|M0)               r22.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r20.0<1>:ud   r13.0<0;1,0>:ud   r78.4<0;1,0>:ud  {AccWrEn}
(W)     shl (1|M0)               r5.4<1>:d     r2.4<0;1,0>:d     r114.1<0;1,0>:ud
(W)     mov (1|M0)               r23.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r21.0<1>:ud   r13.0<0;1,0>:ud   r78.6<0;1,0>:ud  {AccWrEn}
(W)     or (1|M0)                r5.5<1>:d     r3.1<0;1,0>:d     r2.5<0;1,0>:d    {I@7}
(W)     mov (1|M0)               r26.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r24.0<1>:ud   r13.0<0;1,0>:ud   r79.0<0;1,0>:ud  {AccWrEn}
(W)     or (1|M0)                r4.1<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d   
(W)     mov (1|M0)               r27.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r4.0<1>:ud    r13.0<0;1,0>:ud   r79.2<0;1,0>:ud  {AccWrEn}
(W)     or (1|M0)                r4.2<1>:d     r5.4<0;1,0>:d     r5.3<0;1,0>:d    {I@7}
(W)     add3 (1|M0)              r4.3<1>:ud    r14.0<0;0>:ud     r5.5<0;0>:ud      r33.5<0>:ud      {I@7}
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r8.0<2>:f     r5.0<0;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r8.2<2>:d     r9.0<0;1,0>:d                   
(W)     mov (1|M0)               r2.2<2>:d     r15.0<0;1,0>:d                  
(W)     mov (1|M0)               r7.0<2>:f     r13.0<0;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r2.6<2>:d     r17.0<0;1,0>:d                  
(W)     mov (1|M0)               r2.4<2>:d     r16.0<0;1,0>:d                  
(W)     mov (1|M0)               r3.0<2>:f     r20.0<0;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r3.2<2>:d     r21.0<0;1,0>:d                  
(W)     mov (1|M0)               r3.4<2>:d     r24.0<0;1,0>:d                  
(W)     add3 (1|M0)              r8.1<2>:ud    r6.0<0;0>:ud      r4.1<0;0>:ud      r29.5<0>:ud     
(W)     mov (1|M0)               r3.6<2>:d     r4.0<0;1,0>:d                    {I@7}
(W)     add3 (1|M0)              r8.3<2>:ud    r10.0<0;0>:ud     r4.2<0;0>:ud      r29.5<0>:ud      {I@7}
(W)     mov (1|M0)               r7.1<2>:d     r4.3<0;1,0>:d                    {I@7}
(W)     add3 (1|M0)              r2.3<2>:ud    r18.0<0;0>:ud     r4.3<0;0>:ud      r33.7<0>:ud     
(W)     add3 (1|M0)              r2.5<2>:ud    r19.0<0;0>:ud     r4.3<0;0>:ud      r78.1<0>:ud     
(W)     add3 (1|M0)              r2.7<2>:ud    r22.0<0;0>:ud     r4.3<0;0>:ud      r78.3<0>:ud     
(W)     add3 (1|M0)              r3.1<2>:ud    r23.0<0;0>:ud     r4.3<0;0>:ud      r78.5<0>:ud     
(W)     add3 (1|M0)              r3.3<2>:ud    r26.0<0;0>:ud     r4.3<0;0>:ud      r78.7<0>:ud     
(W)     add3 (1|M0)              r3.5<2>:ud    r27.0<0;0>:ud     r4.3<0;0>:ud      r79.1<0>:ud     
(W)     add3 (1|M0)              r3.7<2>:ud    r11.0<0;0>:ud     r4.3<0;0>:ud      r79.3<0>:ud     
(W)     mov (2|M0)               r5.0<1>:f     r8.0<1;1,0>:f                    {Compacted,A@3}
(W)     mov (2|M0)               r6.0<1>:ud    r8.2<1;1,0>:ud                   {I@7}
(W)     mov (2|M0)               r9.0<1>:f     r7.0<1;1,0>:f                    {Compacted,A@3}
(W)     mov (2|M0)               r10.0<1>:ud   r2.2<1;1,0>:ud                   {I@7}
(W)     mov (2|M0)               r12.0<1>:ud   r2.4<1;1,0>:ud                   {I@7}
(W)     mov (2|M0)               r13.0<1>:ud   r2.6<1;1,0>:ud                   {I@7}
(W)     mov (2|M0)               r14.0<1>:f    r3.0<1;1,0>:f                    {Compacted,A@3}
(W)     mov (2|M0)               r15.0<1>:ud   r3.2<1;1,0>:ud                   {I@7}
(W)     mov (2|M0)               r16.0<1>:ud   r3.4<1;1,0>:ud                   {I@7}
(W)     mov (2|M0)               r17.0<1>:ud   r3.6<1;1,0>:ud                   {I@7}
        sync.nop                             null                             {Compacted,F@3}
(W)     sync.nop null {A@1}
(W)     cmp (16|M0) (eq)f0.0 null<1>:ud r114.0<0;1,0>:ud 0:uw
(W&f0.0) jmpi L1688
// Compact rows have whole 128-column tiles. Process two consecutive groups
// of 16 at once. Lane l owns l and l+16 and updates its FP32 sums in order.
Lcompact:
(W)     send.ugm (1|M0) r20 r5 null:0 0x0 0x0220D580 {A@1,$1} // load.ugm.d32x16t.a64
(W)     send.ugm (1|M0) r24 r6 null:0 0x0 0x0220D580 {A@1,$2} // load.ugm.d32x16t.a64
(W)     send.ugm (1|M0) r80 r9 null:0 0x0 0x0240E580 {A@1,$3} // load.ugm.d32x32t.a64
// A token's sums share no bank with its tile: tokens 1 and 2, 4 and 5, 6 and 7 trade response registers.
(W)     send.ugm (1|M0) r88 r10 null:0 0x0 0x0240E580 {A@1,$4} // load.ugm.d32x32t.a64
(W)     send.ugm (1|M0) r84 r12 null:0 0x0 0x0240E580 {A@1,$5} // load.ugm.d32x32t.a64
(W)     send.ugm (1|M0) r92 r13 null:0 0x0 0x0240E580 {A@1,$6} // load.ugm.d32x32t.a64
(W)     send.ugm (1|M0) r100 r14 null:0 0x0 0x0240E580 {A@1,$7} // load.ugm.d32x32t.a64
(W)     send.ugm (1|M0) r96 r15 null:0 0x0 0x0240E580 {A@1,$8} // load.ugm.d32x32t.a64
(W)     send.ugm (1|M0) r108 r16 null:0 0x0 0x0240E580 {A@1,$9} // load.ugm.d32x32t.a64
(W)     send.ugm (1|M0) r104 r17 null:0 0x0 0x0240E580 {A@1,$10} // load.ugm.d32x32t.a64
(W)     add (1|M0) r79.4<1>:d r79.4<0;1,0>:d 32:w
(W)     cmp (16|M0) (lt)f1.1 null<1>:ud r79.4<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
// Advance both weight and all eight activation pointers while the reads are in flight.
// Copy each carry out of acc0 before updating its pointer high word.
(W)     addc (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud 64:ud {AccWrEn,$1.src}
(W)     mov (1|M0) r115.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r5.1<1>:ud r5.1<0;1,0>:ud r115.0<0;1,0>:ud {I@1}
(W)     addc (1|M0) r6.0<1>:ud r6.0<0;1,0>:ud 64:ud {AccWrEn,$2.src}
(W)     mov (1|M0) r115.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r6.1<1>:ud r6.1<0;1,0>:ud r115.0<0;1,0>:ud {I@1}
(W)     addc (1|M0) r9.0<1>:ud r9.0<0;1,0>:ud 128:ud {AccWrEn,$3.src}
(W)     mov (1|M0) r115.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r9.1<1>:ud r9.1<0;1,0>:ud r115.0<0;1,0>:ud {I@1}
(W)     addc (1|M0) r10.0<1>:ud r10.0<0;1,0>:ud 128:ud {AccWrEn,$4.src}
(W)     mov (1|M0) r115.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r10.1<1>:ud r10.1<0;1,0>:ud r115.0<0;1,0>:ud {I@1}
(W)     addc (1|M0) r12.0<1>:ud r12.0<0;1,0>:ud 128:ud {AccWrEn,$5.src}
(W)     mov (1|M0) r115.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r12.1<1>:ud r12.1<0;1,0>:ud r115.0<0;1,0>:ud {I@1}
(W)     addc (1|M0) r13.0<1>:ud r13.0<0;1,0>:ud 128:ud {AccWrEn,$6.src}
(W)     mov (1|M0) r115.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r13.1<1>:ud r13.1<0;1,0>:ud r115.0<0;1,0>:ud {I@1}
(W)     addc (1|M0) r14.0<1>:ud r14.0<0;1,0>:ud 128:ud {AccWrEn,$7.src}
(W)     mov (1|M0) r115.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r14.1<1>:ud r14.1<0;1,0>:ud r115.0<0;1,0>:ud {I@1}
(W)     addc (1|M0) r15.0<1>:ud r15.0<0;1,0>:ud 128:ud {AccWrEn,$8.src}
(W)     mov (1|M0) r115.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r15.1<1>:ud r15.1<0;1,0>:ud r115.0<0;1,0>:ud {I@1}
(W)     addc (1|M0) r16.0<1>:ud r16.0<0;1,0>:ud 128:ud {AccWrEn,$9.src}
(W)     mov (1|M0) r115.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r16.1<1>:ud r16.1<0;1,0>:ud r115.0<0;1,0>:ud {I@1}
(W)     addc (1|M0) r17.0<1>:ud r17.0<0;1,0>:ud 128:ud {AccWrEn,$10.src}
(W)     mov (1|M0) r115.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r17.1<1>:ud r17.1<0;1,0>:ud r115.0<0;1,0>:ud {I@1}
// The weights start on odd registers, so that a mad reads both parities: r113 and r121 hold the two rows'
// first halves, r117 and r125 the second halves.
(W)     shl (16|M0) r113.0<1>:ud r20.0<1;1,0>:uw 16:ud {$1.dst}
(W)     shl (16|M0) r121.0<1>:ud r24.0<1;1,0>:uw 16:ud {$2.dst}
(W)     shl (16|M0) r117.0<1>:ud r21.0<1;1,0>:uw 16:ud
(W)     shl (16|M0) r125.0<1>:ud r25.0<1;1,0>:uw 16:ud
(W)     sync.nop null {I@1}
        mad (16|M0) r72.0<1>:f r72.0<1;0>:f r80.0<1;0>:f r113.0<1>:f {$3.dst}
        mad (16|M0) r54.0<1>:f r54.0<1;0>:f r80.0<1;0>:f r121.0<1>:f {F@7}
        mad (16|M0) r70.0<1>:f r70.0<1;0>:f r88.0<1;0>:f r113.0<1>:f {$4.dst}
        mad (16|M0) r52.0<1>:f r52.0<1;0>:f r88.0<1;0>:f r121.0<1>:f {F@7}
        mad (16|M0) r68.0<1>:f r68.0<1;0>:f r84.0<1;0>:f r113.0<1>:f {$5.dst}
        mad (16|M0) r48.0<1>:f r48.0<1;0>:f r84.0<1;0>:f r121.0<1>:f {F@7}
        mad (16|M0) r66.0<1>:f r66.0<1;0>:f r92.0<1;0>:f r113.0<1>:f {$6.dst}
        mad (16|M0) r40.0<1>:f r40.0<1;0>:f r92.0<1;0>:f r121.0<1>:f {F@7}
        mad (16|M0) r64.0<1>:f r64.0<1;0>:f r100.0<1;0>:f r113.0<1>:f {$7.dst}
        mad (16|M0) r44.0<1>:f r44.0<1;0>:f r100.0<1;0>:f r121.0<1>:f {F@7}
        mad (16|M0) r60.0<1>:f r60.0<1;0>:f r96.0<1;0>:f r113.0<1>:f {$8.dst}
        mad (16|M0) r36.0<1>:f r36.0<1;0>:f r96.0<1;0>:f r121.0<1>:f {F@7}
        mad (16|M0) r58.0<1>:f r58.0<1;0>:f r108.0<1;0>:f r113.0<1>:f {$9.dst}
        mad (16|M0) r74.0<1>:f r74.0<1;0>:f r108.0<1;0>:f r121.0<1>:f {F@7}
        mad (16|M0) r56.0<1>:f r56.0<1;0>:f r104.0<1;0>:f r113.0<1>:f {$10.dst}
        mad (16|M0) r76.0<1>:f r76.0<1;0>:f r104.0<1;0>:f r121.0<1>:f {F@7}
        mad (16|M0) r72.0<1>:f r72.0<1;0>:f r82.0<1;0>:f r117.0<1>:f {F@7}
        mad (16|M0) r54.0<1>:f r54.0<1;0>:f r82.0<1;0>:f r125.0<1>:f {F@7}
        mad (16|M0) r70.0<1>:f r70.0<1;0>:f r90.0<1;0>:f r117.0<1>:f {F@7}
        mad (16|M0) r52.0<1>:f r52.0<1;0>:f r90.0<1;0>:f r125.0<1>:f {F@7}
        mad (16|M0) r68.0<1>:f r68.0<1;0>:f r86.0<1;0>:f r117.0<1>:f {F@7}
        mad (16|M0) r48.0<1>:f r48.0<1;0>:f r86.0<1;0>:f r125.0<1>:f {F@7}
        mad (16|M0) r66.0<1>:f r66.0<1;0>:f r94.0<1;0>:f r117.0<1>:f {F@7}
        mad (16|M0) r40.0<1>:f r40.0<1;0>:f r94.0<1;0>:f r125.0<1>:f {F@7}
        mad (16|M0) r64.0<1>:f r64.0<1;0>:f r102.0<1;0>:f r117.0<1>:f {F@7}
        mad (16|M0) r44.0<1>:f r44.0<1;0>:f r102.0<1;0>:f r125.0<1>:f {F@7}
        mad (16|M0) r60.0<1>:f r60.0<1;0>:f r98.0<1;0>:f r117.0<1>:f {F@7}
        mad (16|M0) r36.0<1>:f r36.0<1;0>:f r98.0<1;0>:f r125.0<1>:f {F@7}
        mad (16|M0) r58.0<1>:f r58.0<1;0>:f r110.0<1;0>:f r117.0<1>:f {F@7}
        mad (16|M0) r74.0<1>:f r74.0<1;0>:f r110.0<1;0>:f r125.0<1>:f {F@7}
        mad (16|M0) r56.0<1>:f r56.0<1;0>:f r106.0<1;0>:f r117.0<1>:f {F@7}
        mad (16|M0) r76.0<1>:f r76.0<1;0>:f r106.0<1;0>:f r125.0<1>:f {F@7}
(W&f1.1) jmpi Lcompact
(W)     jmpi L3024
// Full FP32 rows can have just 16 columns left.
L1688:
// The rows land on odd registers (r117 and r123), so that a mad reads both parities and shares no bank.
(W)     send.ugm (1|M0)          r117     r5      null:0  0x0            0x0220D580           {$1} // wr:1+0, rd:2; load.ugm.d32x16t.a64
// Block read: 16 floats of one of the two rows or of one of the eight tokens.
(W)     send.ugm (1|M0)          r123     r6      null:0  0x0            0x0220D580           {A@7,$2} // wr:1+0, rd:2; load.ugm.d32x16t.a64
        sync.nop                             null                             {Compacted,F@2}
// Block read: 16 floats of one of the two rows or of one of the eight tokens.
(W)     send.ugm (1|M0)          r18      r9      null:0  0x0            0x0220D580           {$3} // wr:1+0, rd:2; load.ugm.d32x16t.a64
// Block read: 16 floats of one of the two rows or of one of the eight tokens.
(W)     send.ugm (1|M0)          r30      r10     null:0  0x0            0x0220D580           {A@6,$4} // wr:1+0, rd:2; load.ugm.d32x16t.a64
// Block read: 16 floats of one of the two rows or of one of the eight tokens.
(W)     send.ugm (1|M0)          r34      r12     null:0  0x0            0x0220D580           {A@5,$5} // wr:1+0, rd:2; load.ugm.d32x16t.a64
// Block read: 16 floats of one of the two rows or of one of the eight tokens.
(W)     send.ugm (1|M0)          r38      r13     null:0  0x0            0x0220D580           {A@4,$6} // wr:1+0, rd:2; load.ugm.d32x16t.a64
        sync.nop                             null                             {Compacted,F@1}
// Block read: 16 floats of one of the two rows or of one of the eight tokens.
(W)     send.ugm (1|M0)          r42      r14     null:0  0x0            0x0220D580           {$7} // wr:1+0, rd:2; load.ugm.d32x16t.a64
// Block read: 16 floats of one of the two rows or of one of the eight tokens.
(W)     send.ugm (1|M0)          r46      r15     null:0  0x0            0x0220D580           {A@3,$8} // wr:1+0, rd:2; load.ugm.d32x16t.a64
// Block read: 16 floats of one of the two rows or of one of the eight tokens.
(W)     send.ugm (1|M0)          r50      r16     null:0  0x0            0x0220D580           {A@2,$9} // wr:1+0, rd:2; load.ugm.d32x16t.a64
// Block read: 16 floats of one of the two rows or of one of the eight tokens.
(W)     send.ugm (1|M0)          r62      r17     null:0  0x0            0x0220D580           {A@1,$10} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     add (1|M0)               r79.4<1>:d    r79.4<0;1,0>:d    16:w              
(W)     cmp (16|M0)   (lt)f1.1   null<1>:d     r79.4<0;1,0>:ud   r1.7<0;1,0>:ud   {I@1}
        sync.nop                             null                             {Compacted,$3.dst}
        mad (16|M0)              r72.0<1>:f    r72.0<1;0>:f      r18.0<1;0>:f      r117.0<1>:f      {$1.dst}
        mad (16|M0)              r54.0<1>:f    r54.0<1;0>:f      r18.0<1;0>:f      r123.0<1>:f      {$2.dst}
        mad (16|M0)              r70.0<1>:f    r70.0<1;0>:f      r30.0<1;0>:f      r117.0<1>:f      {$4.dst}
        mad (16|M0)              r52.0<1>:f    r52.0<1;0>:f      r30.0<1;0>:f      r123.0<1>:f
        mad (16|M0)              r68.0<1>:f    r68.0<1;0>:f      r34.0<1;0>:f      r117.0<1>:f      {$5.dst}
        mad (16|M0)              r48.0<1>:f    r48.0<1;0>:f      r34.0<1;0>:f      r123.0<1>:f
        mad (16|M0)              r66.0<1>:f    r66.0<1;0>:f      r38.0<1;0>:f      r117.0<1>:f      {$6.dst}
        mad (16|M0)              r40.0<1>:f    r40.0<1;0>:f      r38.0<1;0>:f      r123.0<1>:f
        mad (16|M0)              r64.0<1>:f    r64.0<1;0>:f      r42.0<1;0>:f      r117.0<1>:f      {$7.dst}
        mad (16|M0)              r44.0<1>:f    r44.0<1;0>:f      r42.0<1;0>:f      r123.0<1>:f
        mad (16|M0)              r60.0<1>:f    r60.0<1;0>:f      r46.0<1;0>:f      r117.0<1>:f      {$8.dst}
        mad (16|M0)              r36.0<1>:f    r36.0<1;0>:f      r46.0<1;0>:f      r123.0<1>:f
        mad (16|M0)              r58.0<1>:f    r58.0<1;0>:f      r50.0<1;0>:f      r117.0<1>:f      {$9.dst}
        mad (16|M0)              r74.0<1>:f    r74.0<1;0>:f      r50.0<1;0>:f      r123.0<1>:f
        mad (16|M0)              r56.0<1>:f    r56.0<1;0>:f      r62.0<1;0>:f      r117.0<1>:f      {$10.dst}
        mad (16|M0)              r76.0<1>:f    r76.0<1;0>:f      r62.0<1;0>:f      r123.0<1>:f
// A64 carries are independent for each row and token. All loads have retired.
(W)     addc (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r114.3<0;1,0>:ud {AccWrEn}
(W)     mov (1|M0) r115.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r5.1<1>:ud r5.1<0;1,0>:ud r115.0<0;1,0>:ud {I@1}
(W)     addc (1|M0) r6.0<1>:ud r6.0<0;1,0>:ud r114.3<0;1,0>:ud {AccWrEn}
(W)     mov (1|M0) r115.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r6.1<1>:ud r6.1<0;1,0>:ud r115.0<0;1,0>:ud {I@1}
(W)     addc (1|M0) r9.0<1>:ud r9.0<0;1,0>:ud 64:uw {AccWrEn}
(W)     mov (1|M0) r115.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r9.1<1>:ud r9.1<0;1,0>:ud r115.0<0;1,0>:ud {I@1}
(W)     addc (1|M0) r10.0<1>:ud r10.0<0;1,0>:ud 64:uw {AccWrEn}
(W)     mov (1|M0) r115.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r10.1<1>:ud r10.1<0;1,0>:ud r115.0<0;1,0>:ud {I@1}
(W)     addc (1|M0) r12.0<1>:ud r12.0<0;1,0>:ud 64:uw {AccWrEn}
(W)     mov (1|M0) r115.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r12.1<1>:ud r12.1<0;1,0>:ud r115.0<0;1,0>:ud {I@1}
(W)     addc (1|M0) r13.0<1>:ud r13.0<0;1,0>:ud 64:uw {AccWrEn}
(W)     mov (1|M0) r115.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r13.1<1>:ud r13.1<0;1,0>:ud r115.0<0;1,0>:ud {I@1}
(W)     addc (1|M0) r14.0<1>:ud r14.0<0;1,0>:ud 64:uw {AccWrEn}
(W)     mov (1|M0) r115.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r14.1<1>:ud r14.1<0;1,0>:ud r115.0<0;1,0>:ud {I@1}
(W)     addc (1|M0) r15.0<1>:ud r15.0<0;1,0>:ud 64:uw {AccWrEn}
(W)     mov (1|M0) r115.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r15.1<1>:ud r15.1<0;1,0>:ud r115.0<0;1,0>:ud {I@1}
(W)     addc (1|M0) r16.0<1>:ud r16.0<0;1,0>:ud 64:uw {AccWrEn}
(W)     mov (1|M0) r115.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r16.1<1>:ud r16.1<0;1,0>:ud r115.0<0;1,0>:ud {I@1}
(W)     addc (1|M0) r17.0<1>:ud r17.0<0;1,0>:ud 64:uw {AccWrEn}
(W)     mov (1|M0) r115.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r17.1<1>:ud r17.1<0;1,0>:ud r115.0<0;1,0>:ud {I@1}
(W)     sync.nop null {I@1}
// Next block.
(f1.1)  goto.b (16|M0)                       L3024                  L1688                
// Sum each (row, token) over the lanes; lane 0 stores those inside n and m.
L3024:
        join (16|M0)                         L9336                                
L3040:
(W)     mov (16|M0)              r4.0<1>:f     0.0:f                               {Compacted}
        mov (16|M0)              r4.0<1>:f     r72.0<1;1,0>:f                   {Compacted}
        cmp (16|M0)   (eq)f0.1   null<1>:w     r32.0<1;1,0>:w    0:w              
(W)     add (8|M0)               r6.0<1>:f     r4.0<1;1,0>:f     r5.0<1;1,0>:f    {Compacted,F@1}
(W)     shl (1|M0)               r2.2<1>:d     r29.0<0;1,0>:d    2:w               {Compacted}
(W)     mov (4|M0)               r7.0<1>:ud    r6.4<1;1,0>:ud                   {F@1}
(f0.1)  cmp (16|M0)   (ne)f0.1   null<1>:d     r1.6<0;1,0>:d     r29.1<0;1,0>:d  
(W)     addc (1|M0)              r80.0<1>:ud   r2.2<0;1,0>:ud    r1.4<0;1,0>:ud   {AccWrEn,I@3}
(W)     add (4|M0)               r8.0<1>:f     r6.0<1;1,0>:f     r7.0<1;1,0>:f    {I@3}
(W)     shr (1|M0)               r2.3<1>:ud    r29.0<0;1,0>:ud   30:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r8.4<1>:f     r8.0<0;1,0>:f     r8.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r8.5<1>:f     r8.1<0;1,0>:f     r8.3<0;1,0>:f   
(W)     add3 (1|M0)              r79.5<1>:ud   r3.0<0;0>:ud      r2.3<0;0>:ud      r1.5<0>:ud       {I@1}
(W)     add (1|M0)               r82.0<1>:f    r8.4<0;1,0>:f     r8.5<0;1,0>:f    {F@1}
(~f0.1) goto (16|M0)                         L3408                  L3408                
L3256:
(W)     mul (1|M0)               acc0.0<1>:ud  r29.1<0;1,0>:ud   r2.2<0;1,0>:uw  
(W)     mach (1|M0)              r4.0<1>:ud    r29.1<0;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r2.4<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r2.2<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.3<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r6.0<1>:ud    r80.0<0;1,0>:ud   r2.2<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r5.0<1>:d     r2.4<0;1,0>:d     r2.3<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r8.0<2>:f     r6.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r8.1<2>:ud    r7.0<0;0>:ud      r79.5<0;0>:ud     r5.0<0>:ud       {I@1}
// Store one y[token * stride + row].
(W)     send.ugm (1|M0)          null     r8      r82:1   0x0            0x02008584           {A@1,$11} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L3408:
        join (16|M0)                         L9336                                
L3424:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                             
        mov (16|M0)              r3.0<1>:ud    r70.0<1;1,0>:ud                 
        cmp (16|M0)   (eq)f0.0   null<1>:w     r32.0<1;1,0>:w    0:w              
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,I@2}
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
(f0.0)  cmp (16|M0)   (gt)f0.0   null<1>:d     r33.1<0;1,0>:ud   0x1:uw             
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.2<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.3<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r84.0<1>:f    r2.2<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(~f0.0) goto (16|M0)                         L3768                  L3768                
L3592:
(W)     add (1|M0)               r2.2<1>:d     r29.1<0;1,0>:d    1:w               {F@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.2<0;1,0>:ud    r2.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.2<0;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r6.0<1>:ud    r80.0<0;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,I@2}
        sync.nop                             null                             {Compacted,$11.src}
(W)     or (1|M0)                r8.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r10.0<2>:f    r6.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r10.1<2>:ud   r7.0<0;0>:ud      r79.5<0;0>:ud     r8.0<0>:ud       {I@1}
// Store one y[token * stride + row].
(W)     send.ugm (1|M0)          null     r10     r84:1   0x0            0x02008584           {A@1,$12} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L3768:
        join (16|M0)                         L9336                                
L3784:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                             
        mov (16|M0)              r3.0<1>:ud    r68.0<1;1,0>:ud                 
        cmp (16|M0)   (eq)f1.1   null<1>:w     r32.0<1;1,0>:w    0:w              
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,I@2}
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
(f1.1)  cmp (16|M0)   (gt)f1.1   null<1>:d     r33.1<0;1,0>:ud   0x2:uw             
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.2<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.3<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r86.0<1>:f    r2.2<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(~f1.1) goto (16|M0)                         L4136                  L4136                
L3952:
(W)     add (1|M0)               r2.2<1>:d     r29.1<0;1,0>:d    2:w               {F@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.2<0;1,0>:ud    r2.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.2<0;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r6.0<1>:ud    r80.0<0;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,I@2}
        sync.nop                             null                             {Compacted,$11.src}
(W)     or (1|M0)                r8.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$12.src}
(W)     mov (1|M0)               r10.0<2>:f    r6.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r10.1<2>:ud   r7.0<0;0>:ud      r79.5<0;0>:ud     r8.0<0>:ud       {I@1}
// Store one y[token * stride + row].
(W)     send.ugm (1|M0)          null     r10     r86:1   0x0            0x02008584           {A@1,$13} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L4136:
        join (16|M0)                         L9336                                
L4152:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                             
        mov (16|M0)              r3.0<1>:ud    r66.0<1;1,0>:ud                 
        cmp (16|M0)   (eq)f1.0   null<1>:w     r32.0<1;1,0>:w    0:w              
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,I@2}
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
(f1.0)  cmp (16|M0)   (gt)f1.0   null<1>:d     r33.1<0;1,0>:ud   0x3:uw             
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.2<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.3<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r88.0<1>:f    r2.2<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(~f1.0) goto (16|M0)                         L4512                  L4512                
L4320:
(W)     add (1|M0)               r2.2<1>:d     r29.1<0;1,0>:d    3:w               {F@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.2<0;1,0>:ud    r2.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.2<0;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r6.0<1>:ud    r80.0<0;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,I@2}
        sync.nop                             null                             {Compacted,$11.src}
(W)     or (1|M0)                r8.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.allrd                           ($12,$13)                
(W)     mov (1|M0)               r10.0<2>:f    r6.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r10.1<2>:ud   r7.0<0;0>:ud      r79.5<0;0>:ud     r8.0<0>:ud       {I@1}
// Store one y[token * stride + row].
(W)     send.ugm (1|M0)          null     r10     r88:1   0x0            0x02008584           {A@1,$14} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L4512:
        join (16|M0)                         L9336                                
L4528:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                             
        mov (16|M0)              r3.0<1>:ud    r64.0<1;1,0>:ud                 
        cmp (16|M0)   (eq)f0.1   null<1>:w     r32.0<1;1,0>:w    0:w              
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,I@2}
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
(f0.1)  cmp (16|M0)   (gt)f0.1   null<1>:d     r33.1<0;1,0>:ud   0x4:uw             
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.2<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.3<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r90.0<1>:f    r2.2<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(~f0.1) goto (16|M0)                         L4888                  L4888                
L4696:
(W)     add (1|M0)               r2.2<1>:d     r29.1<0;1,0>:d    4:w               {F@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.2<0;1,0>:ud    r2.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.2<0;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r6.0<1>:ud    r80.0<0;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,I@2}
        sync.nop                             null                             {Compacted,$11.src}
(W)     or (1|M0)                r8.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.allrd                           ($12,$13,$14)                
(W)     mov (1|M0)               r10.0<2>:f    r6.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r10.1<2>:ud   r7.0<0;0>:ud      r79.5<0;0>:ud     r8.0<0>:ud       {I@1}
// Store one y[token * stride + row].
(W)     send.ugm (1|M0)          null     r10     r90:1   0x0            0x02008584           {A@1,$15} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L4888:
        join (16|M0)                         L9336                                
L4904:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                             
        mov (16|M0)              r3.0<1>:ud    r60.0<1;1,0>:ud                 
        cmp (16|M0)   (eq)f0.0   null<1>:w     r32.0<1;1,0>:w    0:w              
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,I@2}
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
(f0.0)  cmp (16|M0)   (gt)f0.0   null<1>:d     r33.1<0;1,0>:ud   0x5:uw             
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.2<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.3<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r92.0<1>:f    r2.2<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(~f0.0) goto (16|M0)                         L5264                  L5264                
L5072:
(W)     add (1|M0)               r2.2<1>:d     r29.1<0;1,0>:d    5:w               {F@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.2<0;1,0>:ud    r2.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.2<0;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r6.0<1>:ud    r80.0<0;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,I@2}
        sync.nop                             null                             {Compacted,$11.src}
(W)     or (1|M0)                r8.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.allrd                           ($12,$13,$14,$15)                
(W)     mov (1|M0)               r10.0<2>:f    r6.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r10.1<2>:ud   r7.0<0;0>:ud      r79.5<0;0>:ud     r8.0<0>:ud       {I@1}
// Store one y[token * stride + row].
(W)     send.ugm (1|M0)          null     r10     r92:1   0x0            0x02008584           {A@1,$0} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L5264:
        join (16|M0)                         L9336                                
L5280:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                             
        mov (16|M0)              r3.0<1>:ud    r58.0<1;1,0>:ud                 
        cmp (16|M0)   (eq)f1.1   null<1>:w     r32.0<1;1,0>:w    0:w              
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,I@2}
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
(f1.1)  cmp (16|M0)   (gt)f1.1   null<1>:d     r33.1<0;1,0>:ud   0x6:uw             
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.2<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.3<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r94.0<1>:f    r2.2<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(~f1.1) goto (16|M0)                         L5640                  L5640                
L5448:
(W)     add (1|M0)               r2.2<1>:d     r29.1<0;1,0>:d    6:w               {F@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.2<0;1,0>:ud    r2.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.2<0;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r6.0<1>:ud    r80.0<0;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,I@2}
        sync.nop                             null                             {Compacted,$11.src}
(W)     or (1|M0)                r8.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.allrd                           ($0,$12,$13,$14,$15)                
(W)     mov (1|M0)               r10.0<2>:f    r6.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r10.1<2>:ud   r7.0<0;0>:ud      r79.5<0;0>:ud     r8.0<0>:ud       {I@1}
// Store one y[token * stride + row].
(W)     send.ugm (1|M0)          null     r10     r94:1   0x0            0x02008584           {A@1,$1} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L5640:
        join (16|M0)                         L9336                                
L5656:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                             
        mov (16|M0)              r3.0<1>:ud    r56.0<1;1,0>:ud                 
        cmp (16|M0)   (eq)f1.0   null<1>:w     r32.0<1;1,0>:w    0:w              
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,I@2}
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
(f1.0)  cmp (16|M0)   (gt)f1.0   null<1>:d     r33.1<0;1,0>:ud   0x7:uw             
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.2<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.3<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r96.0<1>:f    r2.2<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(~f1.0) goto (16|M0)                         L6016                  L6016                
L5824:
(W)     add (1|M0)               r2.2<1>:d     r29.1<0;1,0>:d    7:w               {F@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.2<0;1,0>:ud    r2.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.2<0;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r6.0<1>:ud    r80.0<0;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,I@2}
        sync.nop                             null                             {Compacted,$11.src}
(W)     or (1|M0)                r8.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.allrd                           ($0,$1,$12,$13,$14,$15)                
(W)     mov (1|M0)               r10.0<2>:f    r6.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r10.1<2>:ud   r7.0<0;0>:ud      r79.5<0;0>:ud     r8.0<0>:ud       {I@1}
// Store one y[token * stride + row].
(W)     send.ugm (1|M0)          null     r10     r96:1   0x0            0x02008584           {A@1,$2} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L6016:
        join (16|M0)                         L9336                                
L6032:
(W)     cmp (16|M0)   (lt)f0.1   null<1>:d     r29.6<0;1,0>:ud   r2.0<0;1,0>:ud  
(W)     mov (16|M0)              r6.0<1>:f     0.0:f                               {Compacted}
        mov (16|M0)              r6.0<1>:f     r54.0<1;1,0>:f                   {Compacted}
(f0.1)  cmp (16|M0)   (eq)f0.1   null<1>:w     r32.0<1;1,0>:w    0:w              
        sync.nop                             null                             {Compacted,$11.src}
(W)     add (8|M0)               r8.0<1>:f     r6.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,F@1}
(W)     cmp (16|M0)   (lt)f1.0   null<1>:d     r29.6<0;1,0>:ud   r2.0<0;1,0>:ud  
        cmp (16|M0)   (eq)f0.0   null<1>:w     r32.0<1;1,0>:w    0:w              
(W)     mov (4|M0)               r9.0<1>:ud    r8.4<1;1,0>:ud                   {F@1}
(W)     mov (1|M0)               r2.4<1>:hf    0x1:hf                             
(W)     addc (1|M0)              r81.0<1>:ud   r80.0<0;1,0>:ud   0x4:ud              {AccWrEn}
(f0.1)  cmp (16|M0)   (ne)f0.1   null<1>:d     r1.6<0;1,0>:d     r29.1<0;1,0>:d  
        sync.allrd                           ($0,$1,$2,$12,$13,$14,$15)                
(W)     add (4|M0)               r10.0<1>:f    r8.0<1;1,0>:f     r9.0<1;1,0>:f    {I@3}
(f0.0)  sel (16|M0)              r3.0<1>:uw    r2.4<0;1,0>:uw    0x0:uw              {Compacted,F@2}
(f1.0)  sel (16|M0)              acc2.0<1>:uw  r2.4<0;1,0>:uw    0x0:uw             
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r10.4<1>:f    r10.0<0;1,0>:f    r10.2<0;1,0>:f   {F@1}
(W)     add (1|M0)               r10.5<1>:f    r10.1<0;1,0>:f    r10.3<0;1,0>:f  
        and (16|M0)   (ne)f0.0   null<1>:uw    r3.0<1;1,0>:uw    acc2.0<1;1,0>:uw {I@3}
(W)     add (1|M0)               r79.6<1>:ud   r5.0<0;1,0>:ud    r79.5<0;1,0>:ud  {I@2}
(W)     add (1|M0)               r98.0<1>:f    r10.4<0;1,0>:f    r10.5<0;1,0>:f   {F@1}
(~f0.1) goto (16|M0)                         L6504                  L6504                
L6352:
(W)     mul (1|M0)               acc0.0<1>:ud  r29.1<0;1,0>:ud   r2.2<0;1,0>:uw  
(W)     mach (1|M0)              r4.0<1>:ud    r29.1<0;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r2.4<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r2.2<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.3<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r6.0<1>:ud    r81.0<0;1,0>:ud   r2.2<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r5.0<1>:d     r2.4<0;1,0>:d     r2.3<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r8.0<2>:f     r6.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r8.1<2>:ud    r7.0<0;0>:ud      r79.6<0;0>:ud     r5.0<0>:ud       {I@1}
// Store one y[token * stride + row].
(W)     send.ugm (1|M0)          null     r8      r98:1   0x0            0x02008584           {A@1,$3} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L6504:
        join (16|M0)                         L9336                                
L6520:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                             
(W)     cmp (16|M0)   (gt)f0.1   null<1>:d     r33.1<0;1,0>:ud   0x1:uw             
        mov (16|M0)              r3.0<1>:f     r52.0<1;1,0>:f                   {Compacted,I@2}
(W)     mov (1|M0)               r8.0<1>:uw    0x1:uw                              {$3.src}
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,F@1}
(f0.1)  sel (16|M0)              acc0.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw              {I@1}
(f0.0)  sel (16|M0)              acc2.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw             
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
        and (16|M0)   (ne)f0.1   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.2<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.3<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r100.0<1>:f   r2.2<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(~f0.1) goto (16|M0)                         L6896                  L6896                
L6728:
(W)     add (1|M0)               r2.2<1>:d     r29.1<0;1,0>:d    1:w               {F@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.2<0;1,0>:ud    r2.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.2<0;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r6.0<1>:ud    r81.0<0;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r8.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r10.0<2>:f    r6.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r10.1<2>:ud   r7.0<0;0>:ud      r79.6<0;0>:ud     r8.0<0>:ud       {I@1}
// Store one y[token * stride + row].
(W)     send.ugm (1|M0)          null     r10     r100:1  0x0            0x02008584           {A@1,$4} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L6896:
        join (16|M0)                         L9336                                
L6912:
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
(W)     add (1|M0)               r2.2<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.3<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r102.0<1>:f   r2.2<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(~f1.1) goto (16|M0)                         L7296                  L7296                
L7120:
(W)     add (1|M0)               r2.2<1>:d     r29.1<0;1,0>:d    2:w               {F@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.2<0;1,0>:ud    r2.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.2<0;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r6.0<1>:ud    r81.0<0;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r8.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$4.src}
(W)     mov (1|M0)               r10.0<2>:f    r6.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r10.1<2>:ud   r7.0<0;0>:ud      r79.6<0;0>:ud     r8.0<0>:ud       {I@1}
// Store one y[token * stride + row].
(W)     send.ugm (1|M0)          null     r10     r102:1  0x0            0x02008584           {A@1,$5} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L7296:
        join (16|M0)                         L9336                                
L7312:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                             
(W)     cmp (16|M0)   (gt)f1.0   null<1>:d     r33.1<0;1,0>:ud   0x3:uw             
        mov (16|M0)              r3.0<1>:f     r40.0<1;1,0>:f                   {Compacted,I@2}
(W)     mov (1|M0)               r8.0<1>:uw    0x1:uw                             
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,F@1}
(f1.0)  sel (16|M0)              acc0.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw              {I@1}
(f0.0)  sel (16|M0)              acc2.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw             
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
        and (16|M0)   (ne)f1.0   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.2<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.3<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r104.0<1>:f   r2.2<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(~f1.0) goto (16|M0)                         L7704                  L7704                
L7520:
(W)     add (1|M0)               r2.2<1>:d     r29.1<0;1,0>:d    3:w               {F@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.2<0;1,0>:ud    r2.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.2<0;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r6.0<1>:ud    r81.0<0;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r8.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.allrd                           ($4,$5)                
(W)     mov (1|M0)               r10.0<2>:f    r6.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r10.1<2>:ud   r7.0<0;0>:ud      r79.6<0;0>:ud     r8.0<0>:ud       {I@1}
// Store one y[token * stride + row].
(W)     send.ugm (1|M0)          null     r10     r104:1  0x0            0x02008584           {A@1,$6} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L7704:
        join (16|M0)                         L9336                                
L7720:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                             
(W)     cmp (16|M0)   (gt)f0.1   null<1>:d     r33.1<0;1,0>:ud   0x4:uw             
        mov (16|M0)              r3.0<1>:f     r44.0<1;1,0>:f                   {Compacted,I@2}
(W)     mov (1|M0)               r8.0<1>:uw    0x1:uw                             
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,F@1}
(f0.1)  sel (16|M0)              acc0.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw              {I@1}
(f0.0)  sel (16|M0)              acc2.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw             
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
        and (16|M0)   (ne)f0.1   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.2<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.3<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r106.0<1>:f   r2.2<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(~f0.1) goto (16|M0)                         L8112                  L8112                
L7928:
(W)     add (1|M0)               r2.2<1>:d     r29.1<0;1,0>:d    4:w               {F@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.2<0;1,0>:ud    r2.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.2<0;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r6.0<1>:ud    r81.0<0;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r8.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.allrd                           ($4,$5,$6)                
(W)     mov (1|M0)               r10.0<2>:f    r6.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r10.1<2>:ud   r7.0<0;0>:ud      r79.6<0;0>:ud     r8.0<0>:ud       {I@1}
// Store one y[token * stride + row].
(W)     send.ugm (1|M0)          null     r10     r106:1  0x0            0x02008584           {A@1,$7} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L8112:
        join (16|M0)                         L9336                                
L8128:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                             
(W)     cmp (16|M0)   (gt)f1.1   null<1>:d     r33.1<0;1,0>:ud   0x5:uw             
        mov (16|M0)              r3.0<1>:f     r36.0<1;1,0>:f                   {Compacted,I@2}
(W)     mov (1|M0)               r8.0<1>:uw    0x1:uw                             
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,F@1}
(f1.1)  sel (16|M0)              acc0.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw              {I@1}
(f0.0)  sel (16|M0)              acc2.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw             
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
        and (16|M0)   (ne)f1.1   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.2<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.3<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r108.0<1>:f   r2.2<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(~f1.1) goto (16|M0)                         L8520                  L8520                
L8336:
(W)     add (1|M0)               r2.2<1>:d     r29.1<0;1,0>:d    5:w               {F@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.2<0;1,0>:ud    r2.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.2<0;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r6.0<1>:ud    r81.0<0;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r8.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.allrd                           ($4,$5,$6,$7)                
(W)     mov (1|M0)               r10.0<2>:f    r6.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r10.1<2>:ud   r7.0<0;0>:ud      r79.6<0;0>:ud     r8.0<0>:ud       {I@1}
// Store one y[token * stride + row].
(W)     send.ugm (1|M0)          null     r10     r108:1  0x0            0x02008584           {A@1,$8} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L8520:
        join (16|M0)                         L9336                                
L8536:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                             
(W)     cmp (16|M0)   (gt)f1.0   null<1>:d     r33.1<0;1,0>:ud   0x6:uw             
        mov (16|M0)              r3.0<1>:f     r74.0<1;1,0>:f                   {Compacted,I@2}
(W)     mov (1|M0)               r8.0<1>:uw    0x1:uw                             
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,F@1}
(f1.0)  sel (16|M0)              acc0.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw              {I@1}
(f0.0)  sel (16|M0)              acc2.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw             
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
        and (16|M0)   (ne)f1.0   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.2<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.3<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r110.0<1>:f   r2.2<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(~f1.0) goto (16|M0)                         L8928                  L8928                
L8744:
(W)     add (1|M0)               r2.2<1>:d     r29.1<0;1,0>:d    6:w               {F@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.2<0;1,0>:ud    r2.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.2<0;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r6.0<1>:ud    r81.0<0;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r8.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.allrd                           ($4,$5,$6,$7,$8)                
(W)     mov (1|M0)               r10.0<2>:f    r6.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r10.1<2>:ud   r7.0<0;0>:ud      r79.6<0;0>:ud     r8.0<0>:ud       {I@1}
// Store one y[token * stride + row].
(W)     send.ugm (1|M0)          null     r10     r110:1  0x0            0x02008584           {A@1,$9} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L8928:
        join (16|M0)                         L9336                                
L8944:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                             
(W)     cmp (16|M0)   (gt)f0.1   null<1>:d     r33.1<0;1,0>:ud   0x7:uw             
        mov (16|M0)              r3.0<1>:f     r76.0<1;1,0>:f                   {Compacted,I@2}
(W)     mov (1|M0)               r8.0<1>:uw    0x1:uw                             
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,F@1}
(f0.1)  sel (16|M0)              acc0.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw              {I@1}
(f0.0)  sel (16|M0)              acc2.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw             
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
        and (16|M0)   (ne)f0.1   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.2<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.3<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r112.0<1>:f   r2.2<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(~f0.1) goto (16|M0)                         L9336                  L9336                
L9152:
(W)     add (1|M0)               r2.2<1>:d     r29.1<0;1,0>:d    7:w               {F@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.2<0;1,0>:ud    r2.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.2<0;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r6.0<1>:ud    r81.0<0;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r8.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.allrd                           ($4,$5,$6,$7,$8,$9)                
(W)     mov (1|M0)               r10.0<2>:f    r6.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r10.1<2>:ud   r7.0<0;0>:ud      r79.6<0;0>:ud     r8.0<0>:ud       {I@1}
// Store one y[token * stride + row].
(W)     send.ugm (1|M0)          null     r10     r112:1  0x0            0x02008584           {A@1,$10} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L9336:
        join (16|M0)                         L9352                                
L9352:
(W)     mov (8|M0)               r127.0<1>:f   r28.0<1;1,0>:f                   {Compacted}
// End of thread.
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L9376:
(W)     mov (16|M0)              null<1>:ud    0xDDB30FF0:ud                             
(W)     mov (16|M0)              null<1>:ud    0x24C23F80:ud                             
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
