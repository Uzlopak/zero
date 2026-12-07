// hc_up_q6k_batch(x, weights, y, m, n, xstride, ystride): y[token * ystride + row] = dot(Q6_K row, token's x), k = 256,
// in FP32. Native SIMD8, lane = row (8 rows per subgroup, 16 subgroups per group), eight tokens per group: each lane
// decodes its row once; a token's activations are loaded eight at a time into one register and value j is read from
// lane j as a scalar operand of the FMAs, so no lanes are reduced. Baseline ../hc_up_q6k_batch.cl.
// Registers: r100..r109 = the eight tokens' sums; scales and decoded weights are rebuilt per (half, octet).
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
// Prologue block read: local ids and the arguments.
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r80.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     shl (1|M0)               r81.1<1>:d    r80.6<0;1,0>:d    3:w               {A@1}
(W)     shl (1|M0)               r2.2<1>:d     r80.1<0;1,0>:d    7:w               {$0.dst}
(W)     shl (1|M0)               r2.3<1>:d     r80.8<0;1,0>:ub   3:w              
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r81.1<0;1,0>:ud   r1.6<0;1,0>:ud   {I@3}
(W)     add (1|M0)               r81.0<1>:d    r2.2<0;1,0>:d     r2.3<0;1,0>:d    {I@2}
(W&f1.1) cmp (8|M0)   (lt)f1.1   null<1>:ud    r81.0<0;1,0>:ud   r1.7<0;1,0>:ud   {I@1}
// A row group past n or a token tile past m stops.
(~f1.1) goto (8|M0)                          L11704                  L11704                
L208:
(W)     mov (8|M0)               r83.0<1>:w    0x76543210:v                              
(W)     add (1|M0)               r2.2<1>:d     r1.7<0;1,0>:d     -1:w              
        add (8|M0)               r84.0<1>:d    r81.0<0;1,0>:d    r83.0<1;1,0>:uw  {I@2}
(W)     add (1|M0)               r81.2<1>:d    r1.6<0;1,0>:d     -r81.1<0;1,0>:d 
        sel (8|M0)    (lt)f0.0   r3.0<1>:ud    r84.0<1;1,0>:ud   r2.2<0;1,0>:ud   {Compacted,I@2}
(W)     sel (1|M0)    (lt)f0.0   r2.2<1>:ud    r81.2<0;1,0>:ud   0x8:uw              {I@2}
        mul (8|M0)               acc0.0<1>:ud  r3.0<1;1,0>:ud    0xD4:uw              {I@2}
        mach (8|M0)              r7.0<1>:ud    r3.0<1;1,0>:ud    0xD4:ud              {AccWrEn,Compacted}
(W)     add (1|M0)               r3.0<1>:d     r2.2<0;1,0>:d     -1:w               {Compacted,I@3}
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
(W)     cmp (1|M0)    (ne)f0.0   r3.1<1>:d     r3.0<0;1,0>:d     0:w               {I@2}
        addc (8|M0)              r85.0<1>:ud   r6.0<1;1,0>:ud    r1.2<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     sel (1|M0)    (lt)f0.0   r2.2<1>:ud    r3.0<0;1,0>:ud    0x3:uw             
        add3 (8|M0)              r86.0<1>:ud   acc0.0<1;0>:ud    r7.0<1;0>:ud      r1.3<0>:ud      
        addc (8|M0)              r4.0<1>:ud    r85.0<1;1,0>:ud   0xD0:ud              {AccWrEn,Compacted,I@3}
(W)     or (1|M0)                r14.0<1>:d    r81.1<0;1,0>:d    r2.2<0;1,0>:d    {I@3}
        mov (8|M0)               r5.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r88.0<1>:ud   r85.0<1;1,0>:ud   0xC0:ud              {AccWrEn,Compacted}
        add (8|M0)               r8.1<2>:ud    r5.0<1;1,0>:ud    r86.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M0)               r8.0<2>:d     r4.0<1;1,0>:d                   
        add (8|M0)               r89.0<1>:ud   acc0.0<1;1,0>:ud  r86.0<1;1,0>:ud 
// Load the row's d (half).
        send.ugm (8|M0)          r10      r8      null:0  0x0            0x04100B80           {A@2,$1} // wr:2+0, rd:1; load.ugm.d16u32.a64
        addc (8|M0)              r91.0<1>:ud   r85.0<1;1,0>:ud   0x80:ud              {AccWrEn,Compacted}
(W)     mov (1|M0)               r4.0<1>:d     -r3.1<0;1,0>:d                  
        add (8|M0)               r92.0<1>:ud   acc0.0<1;1,0>:ud  r86.0<1;1,0>:ud 
(W)     mul (1|M0)               acc0.0<1>:ud  r81.1<0;1,0>:ud   r2.0<0;1,0>:uw  
(W)     or (1|M0)                r7.0<1>:d     r4.0<0;1,0>:d     r81.1<0;1,0>:d   {Compacted,I@3}
(W)     mach (1|M0)              r6.0<1>:ud    r81.1<0;1,0>:ud   r2.0<0;1,0>:ud   {AccWrEn}
(W)     sel (1|M0)    (lt)f0.0   r3.1<1>:ud    r3.0<0;1,0>:ud    0x4:uw             
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r7.0<0;1,0>:ud    r2.0<0;1,0>:uw   {I@4}
(W)     mach (1|M0)              r9.0<1>:ud    r7.0<0;1,0>:ud    r2.0<0;1,0>:ud   {AccWrEn,$1.src}
(W)     or (1|M0)                r4.0<1>:d     r81.1<0;1,0>:d    r3.1<0;1,0>:d    {I@4}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     sel (1|M0)    (lt)f0.0   r7.0<1>:ud    r3.0<0;1,0>:ud    0x5:uw             
(W)     sel (1|M0)    (lt)f0.0   r2.2<1>:ud    r3.0<0;1,0>:ud    0x6:uw             
(W)     shl (1|M0)               r2.3<1>:d     r6.0<0;1,0>:d     2:w               {Compacted}
(W)     shl (1|M0)               r81.5<1>:d    r5.0<0;1,0>:d     2:w               {Compacted,I@7}
(W)     shl (1|M0)               r3.1<1>:d     r9.0<0;1,0>:d     2:w               {Compacted,I@7}
(W)     mov (1|M0)               r81.3<1>:d    r1.0<0;1,0>:d                   
(W)     mov (1|M0)               r81.4<1>:d    r1.1<0;1,0>:d                   
        mov (8|M0)               r100.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r101.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r102.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r103.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r106.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r107.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r108.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r109.0<1>:f   0.0:f                               {Compacted}
(W)     mov (1|M0)               r94.1<1>:d    0:w                              
(W)     shl (1|M0)               r81.7<1>:d    r8.0<0;1,0>:d     2:w               {Compacted,I@7}
        mov (8|M0)               r11.0<1>:uw   r10.0<2;1,0>:uw                  {$1.dst}
(W)     sel (1|M0)    (lt)f0.0   r10.0<1>:ud   r3.0<0;1,0>:ud    0x2:uw             
        mov (8|M0)               r87.0<1>:f    r11.0<1;1,0>:hf                  {I@2}
(W)     or (1|M0)                r11.0<1>:d    r81.1<0;1,0>:d    r10.0<0;1,0>:d   {Compacted,A@1}
(W)     or (1|M0)                r10.0<1>:d    r81.1<0;1,0>:d    r7.0<0;1,0>:d    {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r11.0<0;1,0>:ud   r2.0<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r13.0<1>:ud   r11.0<0;1,0>:ud   r2.0<0;1,0>:ud   {AccWrEn}
(W)     or (1|M0)                r11.0<1>:d    r81.1<0;1,0>:d    r2.2<0;1,0>:d   
(W)     mov (1|M0)               r12.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r14.0<0;1,0>:ud   r2.0<0;1,0>:uw  
(W)     mach (1|M0)              r16.0<1>:ud   r14.0<0;1,0>:ud   r2.0<0;1,0>:ud   {AccWrEn}
(W)     shr (1|M0)               r2.2<1>:ud    r5.0<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r15.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r4.0<0;1,0>:ud    r2.0<0;1,0>:uw  
(W)     mach (1|M0)              r18.0<1>:ud   r4.0<0;1,0>:ud    r2.0<0;1,0>:ud   {AccWrEn}
(W)     sel (1|M0)    (lt)f0.0   r4.0<1>:ud    r3.0<0;1,0>:ud    0x7:uw             
(W)     mov (1|M0)               r17.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r10.0<0;1,0>:ud   r2.0<0;1,0>:uw  
(W)     mach (1|M0)              r20.0<1>:ud   r10.0<0;1,0>:ud   r2.0<0;1,0>:ud   {AccWrEn}
(W)     or (1|M0)                r14.0<1>:d    r81.1<0;1,0>:d    r4.0<0;1,0>:d    {Compacted,I@4}
(W)     mov (1|M0)               r19.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r11.0<0;1,0>:ud   r2.0<0;1,0>:uw  
(W)     mach (1|M0)              r22.0<1>:ud   r11.0<0;1,0>:ud   r2.0<0;1,0>:ud   {AccWrEn}
(W)     shl (1|M0)               r4.1<1>:d     r13.0<0;1,0>:d    2:w               {Compacted}
(W)     mov (1|M0)               r21.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r14.0<0;1,0>:ud   r2.0<0;1,0>:uw   {I@6}
(W)     mach (1|M0)              r24.0<1>:ud   r14.0<0;1,0>:ud   r2.0<0;1,0>:ud   {AccWrEn}
(W)     shl (1|M0)               r5.0<1>:d     r16.0<0;1,0>:d    2:w               {Compacted}
(W)     shr (1|M0)               r7.0<1>:ud    r15.0<0;1,0>:ud   30:w              
(W)     shr (1|M0)               r3.0<1>:ud    r8.0<0;1,0>:ud    30:w              
(W)     shr (1|M0)               r4.0<1>:ud    r12.0<0;1,0>:ud   30:w              
(W)     mov (1|M0)               r23.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     or (1|M0)                r81.6<1>:d    r2.3<0;1,0>:d     r2.2<0;1,0>:d   
(W)     shl (1|M0)               r5.1<1>:d     r24.0<0;1,0>:d    2:w               {Compacted,I@7}
(W)     or (1|M0)                r93.0<1>:d    r5.0<0;1,0>:d     r7.0<0;1,0>:d    {Compacted,I@6}
(W)     or (1|M0)                r83.4<1>:d    r3.1<0;1,0>:d     r3.0<0;1,0>:d    {I@6}
(W)     or (1|M0)                r83.6<1>:d    r4.1<0;1,0>:d     r4.0<0;1,0>:d    {I@6}
(W)     shr (1|M0)               r2.2<1>:ud    r17.0<0;1,0>:ud   30:w              
(W)     shl (1|M0)               r2.3<1>:d     r18.0<0;1,0>:d    2:w               {Compacted}
(W)     shr (1|M0)               r5.0<1>:ud    r23.0<0;1,0>:ud   30:w               {I@7}
(W)     shr (1|M0)               r3.0<1>:ud    r19.0<0;1,0>:ud   30:w              
(W)     shl (1|M0)               r3.1<1>:d     r20.0<0;1,0>:d    2:w               {Compacted}
(W)     shr (1|M0)               r4.0<1>:ud    r21.0<0;1,0>:ud   30:w              
(W)     shl (1|M0)               r4.1<1>:d     r22.0<0;1,0>:d    2:w               {Compacted}
(W)     shl (1|M0)               r83.5<1>:d    r12.0<0;1,0>:d    2:w               {Compacted}
(W)     shl (1|M0)               r83.7<1>:d    r15.0<0;1,0>:d    2:w               {Compacted}
(W)     shl (1|M0)               r93.1<1>:d    r17.0<0;1,0>:d    2:w               {Compacted}
(W)     shl (1|M0)               r93.3<1>:d    r19.0<0;1,0>:d    2:w               {Compacted}
(W)     shl (1|M0)               r93.5<1>:d    r21.0<0;1,0>:d    2:w               {Compacted}
(W)     shl (1|M0)               r93.7<1>:d    r23.0<0;1,0>:d    2:w               {Compacted}
(W)     or (1|M0)                r93.2<1>:d    r2.3<0;1,0>:d     r2.2<0;1,0>:d   
(W)     or (1|M0)                r94.0<1>:d    r5.1<0;1,0>:d     r5.0<0;1,0>:d    {Compacted}
(W)     or (1|M0)                r93.4<1>:d    r3.1<0;1,0>:d     r3.0<0;1,0>:d    {I@7}
(W)     or (1|M0)                r93.6<1>:d    r4.1<0;1,0>:d     r4.0<0;1,0>:d    {I@7}
// Loop over the block's halves h: 128 values each.
L1504:
(W)     shl (1|M0)               r2.2<1>:d     r94.1<0;1,0>:d    3:w              
(W)     shl (1|M0)               r5.0<1>:d     r94.1<0;1,0>:d    6:w               {Compacted}
        addc (8|M0)              r3.0<1>:ud    r88.0<1;1,0>:ud   r2.2<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     shl (1|M0)               r8.0<1>:d     r94.1<0;1,0>:d    5:w               {Compacted}
        mov (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r97.0<1>:ud   r85.0<1;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@4}
        add (8|M0)               r6.1<2>:ud    r4.0<1;1,0>:ud    r89.0<1;1,0>:ud  {Compacted,I@2}
        add (8|M0)               r98.0<1>:ud   acc0.0<1;1,0>:ud  r86.0<1;1,0>:ud 
        addc (8|M0)              r99.0<1>:ud   r97.0<1;1,0>:ud   0x20:ud              {AccWrEn,Compacted,I@3}
        mov (8|M0)               r6.0<2>:d     r3.0<1;1,0>:d                   
        add (8|M0)               r110.0<1>:ud  acc0.0<1;1,0>:ud  r98.0<1;1,0>:ud  {I@3}
        addc (8|M0)              r111.0<1>:ud  r91.0<1;1,0>:ud   r8.0<0;1,0>:ud   {AccWrEn,Compacted}
// Load scales 8h..8h+7 (two dwords per lane).
        send.ugm (8|M0)          r95      r6      null:0  0x0            0x04201580           {A@3,$2} // wr:2+0, rd:2; load.ugm.d32x2.a64
(W)     shl (1|M0)               r94.2<1>:d    r94.1<0;1,0>:d    7:w              
(W)     mov (1|M0)               r94.3<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r94.4<1>:f    0xF0F0F0F:f                              
(W)     mov (1|M0)               r94.5<1>:d    8:w                              
(W)     mov (1|M0)               r94.6<1>:d    16:w                              
(W)     mov (1|M0)               r94.7<1>:d    0:w                              
        add (8|M0)               r112.0<1>:ud  acc0.0<1;1,0>:ud  r92.0<1;1,0>:ud 
// Loop over the octets o: values l = 8o..8o+7 of each of the four quarters of the half.
L1752:
(W)     shl (1|M0)               r2.2<1>:d     r94.7<0;1,0>:d    3:w               {I@2}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r94.7<0;1,0>:ud   0x3:uw             
        addc (8|M0)              r3.0<1>:ud    r97.0<1;1,0>:ud   r2.2<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r2.3<1>:d     r94.2<0;1,0>:d    r2.2<0;1,0>:d   
        mov (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r5.0<1>:ud    r99.0<1;1,0>:ud   r2.2<0;1,0>:ud   {AccWrEn,Compacted}
(W)     shl (1|M0)               r8.0<1>:d     r2.3<0;1,0>:d     2:w               {Compacted,I@3}
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,$2.src}
        addc (8|M0)              r7.0<1>:ud    r111.0<1;1,0>:ud  r2.2<0;1,0>:ud   {AccWrEn,Compacted}
(W)     or (1|M0)                r2.2<1>:d     r2.3<0;1,0>:d     32:w              
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r10.0<1>:ud   r8.0<0;1,0>:ud    r81.3<0;1,0>:ud  {AccWrEn,I@5}
(W)     shl (1|M0)               r2.4<1>:d     r2.2<0;1,0>:d     2:w               {I@3}
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r12.0<1>:ud   r10.0<0;1,0>:ud   r81.5<0;1,0>:ud  {AccWrEn,I@3}
        add (8|M0)               r52.1<2>:ud   r9.0<1;1,0>:ud    r112.0<1;1,0>:ud {Compacted}
(W)     mov (1|M0)               r14.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r13.0<1>:ud   r10.0<0;1,0>:ud   r81.7<0;1,0>:ud  {AccWrEn}
        mov (8|M0)               r52.0<2>:d    r7.0<1;1,0>:d                   
(W)     mov (1|M0)               r15.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r16.0<1>:ud   r10.0<0;1,0>:ud   r83.5<0;1,0>:ud  {AccWrEn}
// Load ql bytes 64h + 8o.. (two dwords per lane): low nibbles of quarter 0, high of quarter 2.
        send.ugm (8|M0)          r54      r52     null:0  0x0            0x04201580           {A@3,$3} // wr:2+0, rd:2; load.ugm.d32x2.a64
(W)     mov (1|M0)               r18.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r17.0<1>:ud   r10.0<0;1,0>:ud   r83.7<0;1,0>:ud  {AccWrEn}
        add (8|M0)               r56.1<2>:ud   r4.0<1;1,0>:ud    r98.0<1;1,0>:ud  {Compacted}
(W)     mov (1|M0)               r19.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r20.0<1>:ud   r10.0<0;1,0>:ud   r93.1<0;1,0>:ud  {AccWrEn}
        mov (8|M0)               r56.0<2>:d    r3.0<1;1,0>:d                   
(W)     mov (1|M0)               r22.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r8.0<1>:ud    r10.0<0;1,0>:ud   r93.3<0;1,0>:ud  {AccWrEn}
// Load ql bytes 64h + 32 + 8o..: low nibbles of quarter 1, high of quarter 3.
        send.ugm (8|M0)          r58      r56     null:0  0x0            0x04201580           {A@3,$4} // wr:2+0, rd:2; load.ugm.d32x2.a64
(W)     mov (1|M0)               r23.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r21.0<1>:ud   r10.0<0;1,0>:ud   r93.5<0;1,0>:ud  {AccWrEn}
        add (8|M0)               r60.1<2>:ud   r6.0<1;1,0>:ud    r110.0<1;1,0>:ud {Compacted}
(W)     mov (1|M0)               r26.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r24.0<1>:ud   r10.0<0;1,0>:ud   r93.7<0;1,0>:ud  {AccWrEn}
        mov (8|M0)               r60.0<2>:d    r5.0<1;1,0>:d                   
(W)     mov (1|M0)               r27.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r25.0<1>:ud   r2.4<0;1,0>:ud    r81.3<0;1,0>:ud  {AccWrEn}
(W)     or (1|M0)                r2.4<1>:d     r2.3<0;1,0>:d     64:w              
(W)     mov (1|M0)               r30.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r28.0<1>:ud   r25.0<0;1,0>:ud   r81.5<0;1,0>:ud  {AccWrEn,I@3}
// Load qh bytes 32h + 8o..: the two high bits of every quarter's value.
        send.ugm (8|M0)          r62      r60     null:0  0x0            0x04201580           {$5} // wr:2+0, rd:2; load.ugm.d32x2.a64
(W)     mov (1|M0)               r31.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r29.0<1>:ud   r25.0<0;1,0>:ud   r81.7<0;1,0>:ud  {AccWrEn}
(W)     shr (1|M0)               r8.1<1>:ud    r2.3<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r34.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r32.0<1>:ud   r25.0<0;1,0>:ud   r83.5<0;1,0>:ud  {AccWrEn}
(W)     shl (1|M0)               r2.5<1>:d     r2.4<0;1,0>:d     2:w               {I@7}
(W)     mov (1|M0)               r35.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r33.0<1>:ud   r25.0<0;1,0>:ud   r83.7<0;1,0>:ud  {AccWrEn}
(W)     shr (1|M0)               r12.2<1>:ud   r2.2<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r36.0<1>:ud   r25.0<0;1,0>:ud   r93.1<0;1,0>:ud  {AccWrEn}
(W)     add3 (1|M0)              r12.1<1>:ud   r11.0<0;0>:ud     r8.1<0;0>:ud      r81.4<0>:ud      {I@7}
(W)     mov (1|M0)               r38.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r37.0<1>:ud   r25.0<0;1,0>:ud   r93.3<0;1,0>:ud  {AccWrEn}
(W)     mov (1|M0)               r10.2<2>:d    r12.0<0;1,0>:d                  
(W)     mov (1|M0)               r39.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r40.0<1>:ud   r25.0<0;1,0>:ud   r93.5<0;1,0>:ud  {AccWrEn}
(W)     mov (1|M0)               r7.0<2>:f     r13.0<0;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r42.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r41.0<1>:ud   r25.0<0;1,0>:ud   r93.7<0;1,0>:ud  {AccWrEn}
(W)     mov (1|M0)               r4.0<2>:f     r16.0<0;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r43.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r44.0<1>:ud   r2.5<0;1,0>:ud    r81.3<0;1,0>:ud  {AccWrEn}
(W)     mov (1|M0)               r3.0<2>:f     r17.0<0;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r3.2<2>:d     r20.0<0;1,0>:d                  
(W)     mov (1|M0)               r3.4<2>:d     r8.0<0;1,0>:d                   
(W)     mov (1|M0)               r2.6<2>:d     r21.0<0;1,0>:d                  
(W)     mov (1|M0)               r3.6<2>:d     r24.0<0;1,0>:d                  
(W)     shr (1|M0)               r4.3<1>:ud    r2.4<0;1,0>:ud    30:w              
(W)     add3 (1|M0)              r4.2<1>:ud    r30.0<0;0>:ud     r12.2<0;0>:ud     r81.4<0>:ud     
(W)     add3 (1|M0)              r10.3<2>:ud   r14.0<0;0>:ud     r12.1<0;0>:ud     r81.6<0>:ud     
(W)     add3 (1|M0)              r7.1<2>:ud    r15.0<0;0>:ud     r12.1<0;0>:ud     r83.4<0>:ud     
(W)     add3 (1|M0)              r4.1<2>:ud    r18.0<0;0>:ud     r12.1<0;0>:ud     r83.6<0>:ud     
(W)     add3 (1|M0)              r3.1<2>:ud    r19.0<0;0>:ud     r12.1<0;0>:ud     r93.0<0>:ud     
(W)     add3 (1|M0)              r3.3<2>:ud    r22.0<0;0>:ud     r12.1<0;0>:ud     r93.2<0>:ud     
(W)     add3 (1|M0)              r3.5<2>:ud    r23.0<0;0>:ud     r12.1<0;0>:ud     r93.4<0>:ud     
(W)     add3 (1|M0)              r2.7<2>:ud    r26.0<0;0>:ud     r12.1<0;0>:ud     r93.6<0>:ud     
(W)     add3 (1|M0)              r3.7<2>:ud    r27.0<0;0>:ud     r12.1<0;0>:ud     r94.0<0>:ud     
(W)     mov (1|M0)               r46.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r45.0<1>:ud   r44.0<0;1,0>:ud   r81.5<0;1,0>:ud  {AccWrEn}
(W)     mov (1|M0)               r5.2<2>:d     r28.0<0;1,0>:d                  
(W)     mov (1|M0)               r5.4<2>:d     r29.0<0;1,0>:d                  
(W)     mov (1|M0)               r5.6<2>:d     r32.0<0;1,0>:d                  
(W)     mov (1|M0)               r4.4<2>:d     r36.0<0;1,0>:d                  
(W)     mov (1|M0)               r2.4<2>:d     r37.0<0;1,0>:d                  
(W)     add3 (1|M0)              r5.3<2>:ud    r31.0<0;0>:ud     r4.2<0;0>:ud      r81.6<0>:ud     
(W)     add3 (1|M0)              r5.5<2>:ud    r34.0<0;0>:ud     r4.2<0;0>:ud      r83.4<0>:ud     
(W)     add3 (1|M0)              r5.7<2>:ud    r35.0<0;0>:ud     r4.2<0;0>:ud      r83.6<0>:ud     
(W)     add3 (1|M0)              r4.5<2>:ud    r38.0<0;0>:ud     r4.2<0;0>:ud      r93.2<0>:ud     
(W)     add3 (1|M0)              r2.5<2>:ud    r39.0<0;0>:ud     r4.2<0;0>:ud      r93.4<0>:ud     
(W)     mov (2|M0)               r5.0<1>:ud    r10.2<1;1,0>:ud                 
(W)     mov (2|M0)               r6.0<1>:f     r7.0<1;1,0>:f                    {Compacted,F@3}
(W)     mov (2|M0)               r9.0<1>:f     r4.0<1;1,0>:f                    {Compacted,F@3}
(W)     mov (2|M0)               r11.0<1>:f    r3.0<1;1,0>:f                    {Compacted,F@3}
(W)     mov (2|M0)               r13.0<1>:ud   r3.2<1;1,0>:ud                  
(W)     mov (2|M0)               r8.0<1>:ud    r3.4<1;1,0>:ud                  
(W)     mov (2|M0)               r14.0<1>:ud   r2.6<1;1,0>:ud                  
(W)     mov (2|M0)               r15.0<1>:ud   r3.6<1;1,0>:ud                  
(W)     add3 (1|M0)              r8.2<1>:ud    r46.0<0;0>:ud     r4.3<0;0>:ud      r81.4<0>:ud     
(W)     mov (1|M0)               r47.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r4.1<2>:ud    r10.0<0;0>:ud     r4.2<0;0>:ud      r93.0<0>:ud      {F@2}
(W)     mov (1|M0)               r4.0<2>:f     r33.0<0;1,0>:f                   {Compacted}
(W)     add3 (1|M0)              r3.1<2>:ud    r43.0<0;0>:ud     r4.2<0;0>:ud      r94.0<0>:ud      {F@2}
(W)     mov (1|M0)               r3.0<2>:f     r41.0<0;1,0>:f                   {Compacted}
(W)     add3 (1|M0)              r2.7<2>:ud    r42.0<0;0>:ud     r4.2<0;0>:ud      r93.6<0>:ud     
(W)     mov (1|M0)               r2.6<2>:d     r40.0<0;1,0>:d                  
(W)     addc (1|M0)              r48.0<1>:ud   r44.0<0;1,0>:ud   r81.7<0;1,0>:ud  {AccWrEn}
// Load eight activations of one token (128h + 32q + 8o..) into one register, shared by all lanes.
(W)     send.ugm (1|M0)          r12      r5      null:0  0x0            0x0210C580           {$6} // wr:1+0, rd:1; load.ugm.d32x8t.a64
// Load eight activations of one token (128h + 32q + 8o..) into one register, shared by all lanes.
(W)     send.ugm (1|M0)          r16      r6      null:0  0x0            0x0210C580           {$7} // wr:1+0, rd:1; load.ugm.d32x8t.a64
// Load eight activations of one token (128h + 32q + 8o..) into one register, shared by all lanes.
(W)     send.ugm (1|M0)          r17      r9      null:0  0x0            0x0210C580           {$8} // wr:1+0, rd:1; load.ugm.d32x8t.a64
// Load eight activations of one token (128h + 32q + 8o..) into one register, shared by all lanes.
(W)     send.ugm (1|M0)          r20      r11     null:0  0x0            0x0210C580           {$9} // wr:1+0, rd:1; load.ugm.d32x8t.a64
// Load eight activations of one token (128h + 32q + 8o..) into one register, shared by all lanes.
(W)     send.ugm (1|M0)          r21      r13     null:0  0x0            0x0210C580           {A@7,$10} // wr:1+0, rd:1; load.ugm.d32x8t.a64
// Load eight activations of one token (128h + 32q + 8o..) into one register, shared by all lanes.
(W)     send.ugm (1|M0)          r24      r8      null:0  0x0            0x0210C580           {A@7,$11} // wr:1+0, rd:1; load.ugm.d32x8t.a64
// Load eight activations of one token (128h + 32q + 8o..) into one register, shared by all lanes.
(W)     send.ugm (1|M0)          r25      r14     null:0  0x0            0x0210C580           {$12} // wr:1+0, rd:1; load.ugm.d32x8t.a64
// Load eight activations of one token (128h + 32q + 8o..) into one register, shared by all lanes.
(W)     send.ugm (1|M0)          r28      r15     null:0  0x0            0x0210C580           {$13} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     mov (1|M0)               r6.2<2>:d     r45.0<0;1,0>:d                   {$7.src}
(W)     mov (2|M0)               r18.0<1>:ud   r5.6<1;1,0>:ud                  
(W)     mov (2|M0)               r22.0<1>:ud   r4.4<1;1,0>:ud                  
(W)     mov (2|M0)               r23.0<1>:ud   r2.4<1;1,0>:ud                  
(W)     mov (2|M0)               r7.0<1>:ud    r5.2<1;1,0>:ud                  
(W)     mov (2|M0)               r10.0<1>:ud   r5.4<1;1,0>:ud                  
(W)     add3 (1|M0)              r6.3<2>:ud    r47.0<0;0>:ud     r8.2<0;0>:ud      r81.6<0>:ud     
(W)     mov (2|M0)               r19.0<1>:f    r4.0<1;1,0>:f                    {Compacted,F@2}
(W)     mov (1|M0)               r50.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (2|M0)               r6.0<1>:ud    r2.6<1;1,0>:ud                   {I@7}
        sync.nop                             null                             {Compacted,$8.src}
(W)     mov (2|M0)               r9.0<1>:f     r3.0<1;1,0>:f                    {Compacted,F@2}
// Load eight activations of one token (128h + 32q + 8o..) into one register, shared by all lanes.
(W)     send.ugm (1|M0)          r33      r23     null:0  0x0            0x0210C580           {A@6,$14} // wr:1+0, rd:1; load.ugm.d32x8t.a64
        sync.nop                             null                             {Compacted,$10.src}
// Load eight activations of one token (128h + 32q + 8o..) into one register, shared by all lanes.
(W)     send.ugm (1|M0)          r13      r7      null:0  0x0            0x0210C580           {A@5,$15} // wr:1+0, rd:1; load.ugm.d32x8t.a64
        sync.nop                             null                             {Compacted,$6.src}
// Load eight activations of one token (128h + 32q + 8o..) into one register, shared by all lanes.
(W)     send.ugm (1|M0)          r5       r18     null:0  0x0            0x0210C580           {A@4,$0} // wr:1+0, rd:1; load.ugm.d32x8t.a64
// Load eight activations of one token (128h + 32q + 8o..) into one register, shared by all lanes.
(W)     send.ugm (1|M0)          r29      r10     null:0  0x0            0x0210C580           {$1} // wr:1+0, rd:1; load.ugm.d32x8t.a64
        sync.nop                             null                             {Compacted,F@2}
// Load eight activations of one token (128h + 32q + 8o..) into one register, shared by all lanes.
(W)     send.ugm (1|M0)          r4       r22     null:0  0x0            0x0210C580           {$2} // wr:1+0, rd:1; load.ugm.d32x8t.a64
// Load eight activations of one token (128h + 32q + 8o..) into one register, shared by all lanes.
(W)     send.ugm (1|M0)          r32      r19     null:0  0x0            0x0210C580           {$3} // wr:1+0, rd:1; load.ugm.d32x8t.a64
        sync.nop                             null                             {Compacted,I@1}
// Load eight activations of one token (128h + 32q + 8o..) into one register, shared by all lanes.
(W)     send.ugm (1|M0)          r36      r6      null:0  0x0            0x0210C580           {$4} // wr:1+0, rd:1; load.ugm.d32x8t.a64
// Load eight activations of one token (128h + 32q + 8o..) into one register, shared by all lanes.
(W)     send.ugm (1|M0)          r37      r9      null:0  0x0            0x0210C580           {A@1,$5} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     mov (1|M0)               r6.4<2>:d     r48.0<0;1,0>:d                   {$4.src}
(W)     add3 (1|M0)              r6.5<2>:ud    r50.0<0;0>:ud     r8.2<0;0>:ud      r83.4<0>:ud     
(W)     mov (2|M0)               r3.0<1>:ud    r6.2<1;1,0>:ud                  
        sync.nop                             null                             {Compacted,$11.src}
(W)     mov (2|M0)               r8.0<1>:ud    r6.4<1;1,0>:ud                   {I@2}
// Load eight activations of one token (128h + 32q + 8o..) into one register, shared by all lanes.
(W)     send.ugm (1|M0)          r40      r3      null:0  0x0            0x0210C580           {A@2,$6} // wr:1+0, rd:1; load.ugm.d32x8t.a64
// Load eight activations of one token (128h + 32q + 8o..) into one register, shared by all lanes.
(W)     send.ugm (1|M0)          r41      r8      null:0  0x0            0x0210C580           {A@1,$7} // wr:1+0, rd:1; load.ugm.d32x8t.a64
        shl (8|M0)               r45.0<1>:d    r54.0<1;1,0>:d    4:w               {Compacted,$3.dst}
        shl (8|M0)               r48.0<1>:d    r54.0<1;1,0>:d    2:w               {Compacted}
        and (8|M0)               r45.0<1>:d    r45.0<1;1,0>:d    808464432:d               {I@2}
        and (8|M0)               r48.0<1>:d    r48.0<1;1,0>:d    808464432:d               {I@2}
        sync.nop                             null                             {Compacted,$4.dst}
        bfn.0xF8 (8|M0)          r45.0<1>:ud   r58.0<1;0>:ud     r94.4<0;0>:ud     r45.0<1>:ud      {I@2} // s0&s1|s2
        shr (8|M0)               acc0.0<1>:ud  r58.0<1;1,0>:ud   4:w              
        and (8|M0)               r9.0<1>:d     r54.0<1;1,0>:d    808464432:d               {$5.src}
        sync.nop                             null                             {Compacted,$5.dst}
        bfn.0xF8 (8|M0)          r48.0<1>:ud   r62.0<1;0>:ud     r94.4<0;0>:ud     r48.0<1>:ud      {I@4} // s0&s1|s2
        sync.nop                             null                             {Compacted,$1.src}
        add (8|M0)               r10.0<1>:d    r45.0<1;1,0>:d    1616928864:d               {I@4}
        shl (8|M0)               r49.0<1>:d    r55.0<1;1,0>:d    4:w               {Compacted}
        bfn.0xF8 (8|M0)          r9.0<1>:ud    acc0.0<1;0>:ud    r94.4<0;0>:ud     r9.0<1>:ud       {I@4} // s0&s1|s2
        sync.nop                             null                             {Compacted,$12.src}
        add (8|M0)               r14.0<1>:d    r48.0<1;1,0>:d    1616928864:d               {I@4}
        xor (8|M0)               r6.0<2>:b     r10.0<4;1,0>:b    -128:w               {I@4}
        shl (8|M0)               r52.0<1>:d    r55.0<1;1,0>:d    2:w               {Compacted}
        xor (8|M0)               r3.0<2>:b     r10.1<4;1,0>:b    -128:w               {$6.src}
        and (8|M0)               r49.0<1>:d    r49.0<1;1,0>:d    808464432:d               {I@6}
        sync.nop                             null                             {Compacted,$2.src}
        add (8|M0)               r22.0<1>:d    r9.0<1;1,0>:d     1616928864:d               {I@6}
        sync.nop                             null                             {Compacted,$3.src}
        xor (8|M0)               r19.0<2>:b    r14.0<4;1,0>:b    -128:w               {I@6}
        sync.nop                             null                             {Compacted,$0.src}
        mov (8|M0)               r18.0<4>:ub   r6.0<2;1,0>:ub                   {I@6}
        xor (8|M0)               r26.0<2>:b    r10.2<4;1,0>:b    -128:w              
        xor (8|M0)               r7.0<2>:b     r14.1<4;1,0>:b    -128:w               {$15.src}
        and (8|M0)               r52.0<1>:d    r52.0<1;1,0>:d    808464432:d               {I@7}
        mov (8|M0)               r27.0<4>:ub   r3.0<2;1,0>:ub                   {I@7}
        bfn.0xF8 (8|M0)          r49.0<1>:ud   r59.0<1;0>:ud     r94.4<0;0>:ud     r49.0<1>:ud      {I@7} // s0&s1|s2
        xor (8|M0)               r31.0<2>:b    r22.0<4;1,0>:b    -128:w               {I@7}
        mov (8|M0)               r30.0<4>:ub   r19.0<2;1,0>:ub                  {I@7}
        mov (8|M0)               r34.0<1>:f    r18.0<4;1,0>:b                   {I@7}
        and (8|M0)               r48.0<1>:d    r55.0<1;1,0>:d    808464432:d              
        xor (8|M0)               r39.0<2>:b    r14.2<4;1,0>:b    -128:w              
        xor (8|M0)               r43.0<2>:b    r22.1<4;1,0>:b    -128:w              
        xor (8|M0)               r6.0<2>:b     r10.3<4;1,0>:b    -128:w              
        mov (8|M0)               r9.0<4>:ub    r26.0<2;1,0>:ub                  {I@7}
        bfn.0xF8 (8|M0)          r52.0<1>:ud   r63.0<1;0>:ud     r94.4<0;0>:ud     r52.0<1>:ud      {I@7} // s0&s1|s2
        mov (8|M0)               r42.0<1>:f    r27.0<4;1,0>:b                   {I@7}
        add (8|M0)               r49.0<1>:d    r49.0<1;1,0>:d    1616928864:d               {I@7}
        mov (8|M0)               r51.0<4>:ub   r31.0<2;1,0>:ub                  {I@7}
        mov (8|M0)               r50.0<1>:f    r30.0<4;1,0>:b                   {I@7}
        sync.nop                             null                             {Compacted,$6.dst}
// Per quarter and token: part = sum over j of w[j] * activation j (a scalar region of the loaded register), then sum = fma(part, d * scale, sum).
        mad (8|M0)               acc0.0<1>:f   r94.3<0;0>:f      r34.0<1;0>:f      r12.0<0>:f       {Compacted,F@3}
        mad (8|M0)               acc1.0<1>:f   r94.3<0;0>:f      r34.0<1;0>:f      r16.0<0>:f       {Compacted,$7.dst}
        mad (8|M0)               acc2.0<1>:f   r94.3<0;0>:f      r34.0<1;0>:f      r17.0<0>:f       {Compacted,$8.dst}
        mad (8|M0)               acc3.0<1>:f   r94.3<0;0>:f      r34.0<1;0>:f      r20.0<0>:f       {Compacted,$9.dst}
        mad (8|M0)               r45.0<1>:f    r94.3<0;0>:f      r34.0<1;0>:f      r21.0<0>:f       {Compacted,$10.dst}
        mad (8|M0)               r46.0<1>:f    r94.3<0;0>:f      r34.0<1;0>:f      r24.0<0>:f       {Compacted,$11.dst}
        mad (8|M0)               r19.0<1>:f    r94.3<0;0>:f      r34.0<1;0>:f      r25.0<0>:f       {Compacted,$12.dst}
        mad (8|M0)               r47.0<1>:f    r94.3<0;0>:f      r34.0<1;0>:f      r28.0<0>:f       {Compacted,$13.dst}
        shr (8|M0)               r26.0<1>:ud   r59.0<1;1,0>:ud   4:w              
        mov (8|M0)               r27.0<4>:ub   r7.0<2;1,0>:ub                   {F@7}
        mov (8|M0)               r57.0<4>:ub   r6.0<2;1,0>:ub                   {I@7}
        add (8|M0)               r52.0<1>:d    r52.0<1;1,0>:d    1616928864:d               {I@6}
        mov (8|M0)               r11.0<1>:d    r49.0<1;1,0>:d                   {I@6}
        xor (8|M0)               r53.0<2>:b    r49.0<4;1,0>:b    -128:w              
        xor (8|M0)               r31.0<2>:b    r14.3<4;1,0>:b    -128:w              
        mov (8|M0)               r66.0<1>:f    r51.0<4;1,0>:b                   {I@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r42.0<1;0>:f      r12.1<0>:f       {Compacted}
        mov (8|M0)               r34.0<1>:f    r9.0<4;1,0>:b                   
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r42.0<1;0>:f      r16.1<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r42.0<1;0>:f      r17.1<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r42.0<1;0>:f      r20.1<0>:f       {Compacted}
        mad (8|M0)               r58.0<1>:f    r45.0<1;0>:f      r42.0<1;0>:f      r21.1<0>:f       {Compacted,F@7}
        mad (8|M0)               r59.0<1>:f    r46.0<1;0>:f      r42.0<1;0>:f      r24.1<0>:f       {Compacted,A@7}
        mad (8|M0)               r61.0<1>:f    r19.0<1;0>:f      r42.0<1;0>:f      r25.1<0>:f       {Compacted,F@7}
        mad (8|M0)               r68.0<1>:f    r47.0<1;0>:f      r42.0<1;0>:f      r28.1<0>:f       {Compacted,F@7}
        bfn.0xF8 (8|M0)          r48.0<1>:ud   r26.0<1;0>:ud     r94.4<0;0>:ud     r48.0<1>:ud      // s0&s1|s2
        mov (8|M0)               r74.0<1>:f    r27.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r6.0<4>:ub    r39.0<2;1,0>:ub                 
        mad (8|M0)               r35.0<1>:f    r94.3<0;0>:f      r50.0<1;0>:f      r13.0<0>:f       {Compacted,$15.dst}
        xor (8|M0)               r9.0<2>:b     r22.2<4;1,0>:b    -128:w               {F@7}
        mad (8|M0)               r38.0<1>:f    r94.3<0;0>:f      r50.0<1;0>:f      r29.0<0>:f       {Compacted,$1.dst}
        mad (8|M0)               r18.0<1>:f    r94.3<0;0>:f      r50.0<1;0>:f      r5.0<0>:f        {Compacted,$0.dst}
        mad (8|M0)               r3.0<1>:f     r94.3<0;0>:f      r50.0<1;0>:f      r32.0<0>:f       {Compacted,$3.dst}
        mad (8|M0)               r45.0<1>:f    r94.3<0;0>:f      r50.0<1;0>:f      r4.0<0>:f        {Compacted,$2.dst}
        mad (8|M0)               r46.0<1>:f    r94.3<0;0>:f      r50.0<1;0>:f      r33.0<0>:f       {Compacted,$14.dst}
        mad (8|M0)               r19.0<1>:f    r94.3<0;0>:f      r50.0<1;0>:f      r36.0<0>:f       {Compacted}
        mad (8|M0)               r47.0<1>:f    r94.3<0;0>:f      r50.0<1;0>:f      r37.0<0>:f       {Compacted}
        mov (8|M0)               r27.0<4>:ub   r43.0<2;1,0>:ub                  {F@7}
        mov (8|M0)               r67.0<1>:f    r57.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r15.0<1>:d    r52.0<1;1,0>:d                   {I@7}
        mov (8|M0)               r49.0<4>:ub   r53.0<2;1,0>:ub                  {I@7}
        mad (8|M0)               r42.0<1>:f    acc0.0<1;0>:f     r34.0<1;0>:f      r12.2<0>:f       {Compacted}
        add (8|M0)               r48.0<1>:d    r48.0<1;1,0>:d    1616928864:d               {I@6}
        xor (8|M0)               r39.0<2>:b    r11.1<4;1,0>:b    -128:w              
        mov (8|M0)               r82.0<1>:f    r6.0<4;1,0>:b                    {I@7}
        mad (8|M0)               r72.0<1>:f    acc1.0<1;0>:f     r34.0<1;0>:f      r16.2<0>:f       {Compacted}
        mad (8|M0)               r73.0<1>:f    acc2.0<1;0>:f     r34.0<1;0>:f      r17.2<0>:f       {Compacted}
        mad (8|M0)               r75.0<1>:f    acc3.0<1;0>:f     r34.0<1;0>:f      r20.2<0>:f       {Compacted}
        mad (8|M0)               r50.0<1>:f    r58.0<1;0>:f      r34.0<1;0>:f      r21.2<0>:f       {Compacted}
        mad (8|M0)               r26.0<1>:f    r59.0<1;0>:f      r34.0<1;0>:f      r24.2<0>:f       {Compacted}
        mad (8|M0)               r76.0<1>:f    r61.0<1;0>:f      r34.0<1;0>:f      r25.2<0>:f       {Compacted}
        mad (8|M0)               r51.0<1>:f    r68.0<1;0>:f      r34.0<1;0>:f      r28.2<0>:f       {Compacted}
        xor (8|M0)               r43.0<2>:b    r52.0<4;1,0>:b    -128:w              
        mov (8|M0)               r78.0<1>:f    r27.0<4;1,0>:b                   {I@6}
        mov (8|M0)               r53.0<4>:ub   r31.0<2;1,0>:ub                 
        mad (8|M0)               acc1.0<1>:f   r35.0<1;0>:f      r74.0<1;0>:f      r13.1<0>:f       {Compacted}
        mov (8|M0)               r6.0<4>:ub    r9.0<2;1,0>:ub                   {F@7}
        mad (8|M0)               r57.0<1>:f    r38.0<1;0>:f      r74.0<1;0>:f      r29.1<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r18.0<1;0>:f      r74.0<1;0>:f      r5.1<0>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r3.0<1;0>:f       r74.0<1;0>:f      r32.1<0>:f       {Compacted}
        mad (8|M0)               r58.0<1>:f    r45.0<1;0>:f      r74.0<1;0>:f      r4.1<0>:f        {Compacted}
        mad (8|M0)               r59.0<1>:f    r46.0<1;0>:f      r74.0<1;0>:f      r33.1<0>:f       {Compacted}
        mad (8|M0)               r60.0<1>:f    r19.0<1;0>:f      r74.0<1;0>:f      r36.1<0>:f       {Compacted}
        mad (8|M0)               r34.0<1>:f    r47.0<1;0>:f      r74.0<1;0>:f      r37.1<0>:f       {Compacted}
        xor (8|M0)               r52.0<2>:b    r22.3<4;1,0>:b    -128:w              
        mad (8|M0)               acc2.0<1>:f   r94.3<0;0>:f      r66.0<1;0>:f      r40.0<0>:f       {Compacted}
(W)     shl (1|M0)               r8.0<1>:d     r94.7<0;1,0>:d    2:w               {Compacted,$7.src}
        xor (8|M0)               r65.0<2>:b    r15.1<4;1,0>:b    -128:w               {I@7}
        mov (8|M0)               r23.0<1>:d    r48.0<1;1,0>:d                   {I@7}
        sync.nop                             null                             {Compacted,$7.dst}
        mad (8|M0)               r31.0<1>:f    r94.3<0;0>:f      r66.0<1;0>:f      r41.0<0>:f       {Compacted,I@6}
        mad (8|M0)               r68.0<1>:f    acc1.0<1;0>:f     r82.0<1;0>:f      r13.2<0>:f       {Compacted}
        xor (8|M0)               r3.0<2>:b     r11.2<4;1,0>:b    -128:w               {F@7}
        mad (8|M0)               r18.0<1>:f    r42.0<1;0>:f      r67.0<1;0>:f      r12.3<0>:f       {Compacted}
        mov (8|M0)               r38.0<1>:f    r49.0<4;1,0>:b                  
        mov (8|M0)               r19.0<4>:ub   r39.0<2;1,0>:ub                  {F@7}
        mad (8|M0)               r45.0<1>:f    r72.0<1;0>:f      r67.0<1;0>:f      r16.3<0>:f       {Compacted}
        mad (8|M0)               r46.0<1>:f    r73.0<1;0>:f      r67.0<1;0>:f      r17.3<0>:f       {Compacted}
        mad (8|M0)               r47.0<1>:f    r75.0<1;0>:f      r67.0<1;0>:f      r20.3<0>:f       {Compacted}
        mad (8|M0)               r61.0<1>:f    r50.0<1;0>:f      r67.0<1;0>:f      r21.3<0>:f       {Compacted}
        mad (8|M0)               r27.0<1>:f    r26.0<1;0>:f      r67.0<1;0>:f      r24.3<0>:f       {Compacted}
        mad (8|M0)               r9.0<1>:f     r76.0<1;0>:f      r67.0<1;0>:f      r25.3<0>:f       {Compacted,I@7}
        mad (8|M0)               r64.0<1>:f    r51.0<1;0>:f      r67.0<1;0>:f      r28.3<0>:f       {Compacted}
        mov (8|M0)               r42.0<1>:f    r53.0<4;1,0>:b                  
        mov (8|M0)               r49.0<4>:ub   r43.0<2;1,0>:ub                  {F@7}
        xor (8|M0)               r39.0<2>:b    r48.0<4;1,0>:b    -128:w              
        mad (8|M0)               r69.0<1>:f    r57.0<1;0>:f      r82.0<1;0>:f      r29.2<0>:f       {Compacted}
        mad (8|M0)               r70.0<1>:f    acc3.0<1;0>:f     r82.0<1;0>:f      r5.2<0>:f        {Compacted}
        mad (8|M0)               r77.0<1>:f    acc0.0<1;0>:f     r82.0<1;0>:f      r32.2<0>:f       {Compacted}
        mad (8|M0)               r79.0<1>:f    r58.0<1;0>:f      r82.0<1;0>:f      r4.2<0>:f        {Compacted}
        mad (8|M0)               r50.0<1>:f    r59.0<1;0>:f      r82.0<1;0>:f      r33.2<0>:f       {Compacted}
        mad (8|M0)               r26.0<1>:f    r60.0<1;0>:f      r82.0<1;0>:f      r36.2<0>:f       {Compacted}
        mad (8|M0)               r76.0<1>:f    r34.0<1;0>:f      r82.0<1;0>:f      r37.2<0>:f       {Compacted}
        mad (8|M0)               r51.0<1>:f    acc2.0<1;0>:f     r78.0<1;0>:f      r40.1<0>:f       {Compacted}
        mov (8|M0)               r67.0<1>:f    r6.0<4;1,0>:b                   
        mov (8|M0)               r43.0<4>:ub   r52.0<2;1,0>:ub                  {I@7}
(W)     and (1|M0)               r2.2<1>:d     r8.0<0;1,0>:d     8:w               {Compacted,I@7}
        mov (8|M0)               r56.0<4>:ub   r3.0<2;1,0>:ub                   {I@6}
        mov (8|M0)               r71.0<1>:f    r19.0<4;1,0>:b                   {I@6}
        mad (8|M0)               r53.0<1>:f    r31.0<1;0>:f      r78.0<1;0>:f      r41.1<0>:f       {Compacted}
        mad (8|M0)               r10.0<1>:f    r68.0<1;0>:f      r42.0<1;0>:f      r13.3<0>:f       {Compacted}
        xor (8|M0)               r7.0<2>:b     r11.3<4;1,0>:b    -128:w              
        mad (8|M0)               r30.0<1>:f    r18.0<1;0>:f      r38.0<1;0>:f      r12.4<0>:f       {Compacted}
        xor (8|M0)               r6.0<2>:b     r15.2<4;1,0>:b    -128:w               {F@5}
        xor (8|M0)               r19.0<2>:b    r23.1<4;1,0>:b    -128:w               {F@4}
        mad (8|M0)               r34.0<1>:f    r45.0<1;0>:f      r38.0<1;0>:f      r16.4<0>:f       {Compacted}
        mad (8|M0)               r57.0<1>:f    r46.0<1;0>:f      r38.0<1;0>:f      r17.4<0>:f       {Compacted}
        mad (8|M0)               r48.0<1>:f    r47.0<1;0>:f      r38.0<1;0>:f      r20.4<0>:f       {Compacted,I@7}
        mad (8|M0)               r58.0<1>:f    r61.0<1;0>:f      r38.0<1;0>:f      r21.4<0>:f       {Compacted}
        mad (8|M0)               r59.0<1>:f    r27.0<1;0>:f      r38.0<1;0>:f      r24.4<0>:f       {Compacted}
        mad (8|M0)               r52.0<1>:f    r9.0<1;0>:f       r38.0<1;0>:f      r25.4<0>:f       {Compacted,I@6}
        mad (8|M0)               r31.0<1>:f    r64.0<1;0>:f      r38.0<1;0>:f      r28.4<0>:f       {Compacted}
        mov (8|M0)               r11.0<4>:ub   r65.0<2;1,0>:ub                 
        mov (8|M0)               r18.0<1>:f    r49.0<4;1,0>:b                  
        mad (8|M0)               r3.0<1>:f     r69.0<1;0>:f      r42.0<1;0>:f      r29.3<0>:f       {Compacted,I@5}
        mad (8|M0)               r35.0<1>:f    r70.0<1;0>:f      r42.0<1;0>:f      r5.3<0>:f        {Compacted}
        mad (8|M0)               r45.0<1>:f    r77.0<1;0>:f      r42.0<1;0>:f      r32.3<0>:f       {Compacted}
        mad (8|M0)               r46.0<1>:f    r79.0<1;0>:f      r42.0<1;0>:f      r4.3<0>:f        {Compacted}
        mad (8|M0)               r60.0<1>:f    r50.0<1;0>:f      r42.0<1;0>:f      r33.3<0>:f       {Compacted}
        mad (8|M0)               r27.0<1>:f    r26.0<1;0>:f      r42.0<1;0>:f      r36.3<0>:f       {Compacted}
        mad (8|M0)               r9.0<1>:f     r76.0<1;0>:f      r42.0<1;0>:f      r37.3<0>:f       {Compacted}
        mad (8|M0)               r38.0<1>:f    r51.0<1;0>:f      r67.0<1;0>:f      r40.2<0>:f       {Compacted}
        mov (8|M0)               r47.0<1>:f    r43.0<4;1,0>:b                  
        mov (8|M0)               r49.0<4>:ub   r39.0<2;1,0>:ub                  {F@7}
(W)     bfn.0xF8 (1|M0)          r2.4<1>:ud    r8.0<0;0>:ud      r94.5<0;0>:ud     r94.6<0>:ud      // s0&s1|s2
        xor (8|M0)               r14.0<2>:b    r23.2<4;1,0>:b    -128:w              
        mov (8|M0)               r68.0<4>:ub   r7.0<2;1,0>:ub                   {I@7}
        mad (8|M0)               r61.0<1>:f    r53.0<1;0>:f      r67.0<1;0>:f      r41.2<0>:f       {Compacted}
        shr (8|M0)               r64.0<1>:ud   r95.0<1;1,0>:ud   r2.2<0;1,0>:d    {$2.dst}
        mad (8|M0)               acc3.0<1>:f   r30.0<1;0>:f      r71.0<1;0>:f      r12.5<0>:f       {Compacted}
        mov (8|M0)               r74.0<1>:f    r11.0<4;1,0>:b                   {I@6}
        mov (8|M0)               r70.0<1>:f    r56.0<4;1,0>:b                  
        mad (8|M0)               acc0.0<1>:f   r34.0<1;0>:f      r71.0<1;0>:f      r16.5<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   r57.0<1;0>:f      r71.0<1;0>:f      r17.5<0>:f       {Compacted}
        mad (8|M0)               r42.0<1>:f    r48.0<1;0>:f      r71.0<1;0>:f      r20.5<0>:f       {Compacted}
        mad (8|M0)               r72.0<1>:f    r58.0<1;0>:f      r71.0<1;0>:f      r21.5<0>:f       {Compacted}
        mad (8|M0)               r51.0<1>:f    r59.0<1;0>:f      r71.0<1;0>:f      r24.5<0>:f       {Compacted}
        mad (8|M0)               r43.0<1>:f    r52.0<1;0>:f      r71.0<1;0>:f      r25.5<0>:f       {Compacted}
        mad (8|M0)               r73.0<1>:f    r31.0<1;0>:f      r71.0<1;0>:f      r28.5<0>:f       {Compacted}
        xor (8|M0)               r39.0<2>:b    r15.3<4;1,0>:b    -128:w              
        mov (8|M0)               r7.0<4>:ub    r6.0<2;1,0>:ub                  
        mad (8|M0)               acc1.0<1>:f   r10.0<1;0>:f      r18.0<1;0>:f      r13.4<0>:f       {Compacted}
        mad (8|M0)               r34.0<1>:f    r3.0<1;0>:f       r18.0<1;0>:f      r29.4<0>:f       {Compacted}
        mad (8|M0)               r53.0<1>:f    r35.0<1;0>:f      r18.0<1;0>:f      r5.4<0>:f        {Compacted}
        mad (8|M0)               r48.0<1>:f    r45.0<1;0>:f      r18.0<1;0>:f      r32.4<0>:f       {Compacted}
        mad (8|M0)               r56.0<1>:f    r46.0<1;0>:f      r18.0<1;0>:f      r4.4<0>:f        {Compacted}
        mad (8|M0)               r57.0<1>:f    r60.0<1;0>:f      r18.0<1;0>:f      r33.4<0>:f       {Compacted}
        mad (8|M0)               r52.0<1>:f    r27.0<1;0>:f      r18.0<1;0>:f      r36.4<0>:f       {Compacted}
        mad (8|M0)               r31.0<1>:f    r9.0<1;0>:f       r18.0<1;0>:f      r37.4<0>:f       {Compacted}
        mov (8|M0)               r58.0<1>:f    r49.0<4;1,0>:b                   {I@7}
        mad (8|M0)               r15.0<1>:f    r38.0<1;0>:f      r47.0<1;0>:f      r40.3<0>:f       {Compacted,I@2}
        mov (8|M0)               r10.0<4>:ub   r19.0<2;1,0>:ub                  {F@7}
        mad (8|M0)               r11.0<1>:f    acc3.0<1;0>:f     r70.0<1;0>:f      r12.6<0>:f       {Compacted}
        mad (8|M0)               r6.0<1>:f     r61.0<1;0>:f      r47.0<1;0>:f      r41.3<0>:f       {Compacted,I@2}
        mov (8|M0)               r82.0<1>:f    r7.0<4;1,0>:b                   
        mov (8|M0)               r3.0<1>:f     r64.0<4;1,0>:b                  
        mov (8|M0)               r35.0<1>:f    r68.0<4;1,0>:b                  
        mov (8|M0)               r60.0<4>:ub   r39.0<2;1,0>:ub                  {F@7}
        mad (8|M0)               r45.0<1>:f    acc0.0<1;0>:f     r70.0<1;0>:f      r16.6<0>:f       {Compacted}
        mad (8|M0)               r46.0<1>:f    acc2.0<1;0>:f     r70.0<1;0>:f      r17.6<0>:f       {Compacted}
        mad (8|M0)               r27.0<1>:f    r42.0<1;0>:f      r70.0<1;0>:f      r20.6<0>:f       {Compacted}
        mad (8|M0)               r9.0<1>:f     r72.0<1;0>:f      r70.0<1;0>:f      r21.6<0>:f       {Compacted}
        mad (8|M0)               r18.0<1>:f    r51.0<1;0>:f      r70.0<1;0>:f      r24.6<0>:f       {Compacted}
        mad (8|M0)               r59.0<1>:f    r43.0<1;0>:f      r70.0<1;0>:f      r25.6<0>:f       {Compacted}
        mad (8|M0)               r49.0<1>:f    r73.0<1;0>:f      r70.0<1;0>:f      r28.6<0>:f       {Compacted}
        mad (8|M0)               r38.0<1>:f    acc1.0<1;0>:f     r74.0<1;0>:f      r13.5<0>:f       {Compacted}
        shr (8|M0)               r19.0<1>:ud   r95.0<1;1,0>:ud   r2.4<0;1,0>:d   
        mov (8|M0)               r7.0<4>:ub    r14.0<2;1,0>:ub                  {F@7}
        mad (8|M0)               r61.0<1>:f    r34.0<1;0>:f      r74.0<1;0>:f      r29.5<0>:f       {Compacted}
        mad (8|M0)               r64.0<1>:f    r53.0<1;0>:f      r74.0<1;0>:f      r5.5<0>:f        {Compacted}
        mad (8|M0)               r26.0<1>:f    r48.0<1;0>:f      r74.0<1;0>:f      r32.5<0>:f       {Compacted}
        mad (8|M0)               r42.0<1>:f    r56.0<1;0>:f      r74.0<1;0>:f      r4.5<0>:f        {Compacted}
        mad (8|M0)               r65.0<1>:f    r57.0<1;0>:f      r74.0<1;0>:f      r33.5<0>:f       {Compacted}
        mad (8|M0)               r68.0<1>:f    r52.0<1;0>:f      r74.0<1;0>:f      r36.5<0>:f       {Compacted}
        mad (8|M0)               r43.0<1>:f    r31.0<1;0>:f      r74.0<1;0>:f      r37.5<0>:f       {Compacted}
        xor (8|M0)               r50.0<2>:b    r23.3<4;1,0>:b    -128:w              
        mad (8|M0)               r51.0<1>:f    r15.0<1;0>:f      r58.0<1;0>:f      r40.4<0>:f       {Compacted}
        mov (8|M0)               r30.0<1>:f    r10.0<4;1,0>:b                   {I@5}
(W)     addc (1|M0)              r8.0<1>:ud    r44.0<0;1,0>:ud   r83.5<0;1,0>:ud  {AccWrEn,F@7}
        mad (8|M0)               r39.0<1>:f    r6.0<1;0>:f       r58.0<1;0>:f      r41.4<0>:f       {Compacted,I@5}
        mov (8|M0)               r22.0<1>:f    r60.0<4;1,0>:b                  
        mad (8|M0)               r14.0<1>:f    r38.0<1;0>:f      r82.0<1;0>:f      r13.6<0>:f       {Compacted,I@3}
        mul (8|M0)               r34.0<1>:f    r87.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted}
        mad (8|M0)               r53.0<1>:f    r11.0<1;0>:f      r35.0<1;0>:f      r12.7<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r45.0<1;0>:f      r35.0<1;0>:f      r16.7<0>:f       {Compacted}
        mad (8|M0)               r56.0<1>:f    r46.0<1;0>:f      r35.0<1;0>:f      r17.7<0>:f       {Compacted}
        mad (8|M0)               r57.0<1>:f    r27.0<1;0>:f      r35.0<1;0>:f      r20.7<0>:f       {Compacted}
        mad (8|M0)               r52.0<1>:f    r9.0<1;0>:f       r35.0<1;0>:f      r21.7<0>:f       {Compacted}
        mad (8|M0)               r69.0<1>:f    r18.0<1;0>:f      r35.0<1;0>:f      r24.7<0>:f       {Compacted}
        mad (8|M0)               r72.0<1>:f    r59.0<1;0>:f      r35.0<1;0>:f      r25.7<0>:f       {Compacted}
        mad (8|M0)               r73.0<1>:f    r49.0<1;0>:f      r35.0<1;0>:f      r28.7<0>:f       {Compacted}
        mov (8|M0)               r23.0<1>:f    r7.0<4;1,0>:b                    {I@2}
        mov (8|M0)               r10.0<1>:f    r19.0<4;1,0>:b                  
        mad (8|M0)               r3.0<1>:f     r61.0<1;0>:f      r82.0<1;0>:f      r29.6<0>:f       {Compacted}
        mad (8|M0)               r6.0<1>:f     r64.0<1;0>:f      r82.0<1;0>:f      r5.6<0>:f        {Compacted}
        mad (8|M0)               r11.0<1>:f    r26.0<1;0>:f      r82.0<1;0>:f      r32.6<0>:f       {Compacted}
        mad (8|M0)               r12.0<1>:f    r42.0<1;0>:f      r82.0<1;0>:f      r4.6<0>:f        {Compacted}
        mad (8|M0)               r15.0<1>:f    r65.0<1;0>:f      r82.0<1;0>:f      r33.6<0>:f       {Compacted}
        mad (8|M0)               r9.0<1>:f     r68.0<1;0>:f      r82.0<1;0>:f      r36.6<0>:f       {Compacted}
        mad (8|M0)               r16.0<1>:f    r43.0<1;0>:f      r82.0<1;0>:f      r37.6<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   r51.0<1;0>:f      r30.0<1;0>:f      r40.5<0>:f       {Compacted}
        mov (8|M0)               r19.0<4>:ub   r50.0<2;1,0>:ub                  {F@7}
        mad (8|M0)               r20.0<1>:f    r109.0<1;0>:f     r53.0<1;0>:f      r34.0<1>:f       {Compacted}
        mad (8|M0)               r21.0<1>:f    r108.0<1;0>:f     acc3.0<1;0>:f     r34.0<1>:f       {Compacted}
        mad (8|M0)               r24.0<1>:f    r107.0<1;0>:f     r56.0<1;0>:f      r34.0<1>:f       {Compacted}
        mad (8|M0)               r25.0<1>:f    r106.0<1;0>:f     r57.0<1;0>:f      r34.0<1>:f       {Compacted}
        mad (8|M0)               r26.0<1>:f    r103.0<1;0>:f     r52.0<1;0>:f      r34.0<1>:f       {Compacted}
        mad (8|M0)               r27.0<1>:f    r102.0<1;0>:f     r69.0<1;0>:f      r34.0<1>:f       {Compacted}
        mad (8|M0)               r31.0<1>:f    r101.0<1;0>:f     r72.0<1;0>:f      r34.0<1>:f       {Compacted}
        mad (8|M0)               r35.0<1>:f    r100.0<1;0>:f     r73.0<1;0>:f      r34.0<1>:f       {Compacted}
        mul (8|M0)               r42.0<1>:f    r87.0<1;1,0>:f    r10.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r38.0<1>:f    acc2.0<1;0>:f     r23.0<1;0>:f      r40.6<0>:f       {Compacted}
        mad (8|M0)               r45.0<1>:f    r14.0<1;0>:f      r22.0<1;0>:f      r13.7<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r3.0<1;0>:f       r22.0<1;0>:f      r29.7<0>:f       {Compacted}
        mad (8|M0)               r60.0<1>:f    r6.0<1;0>:f       r22.0<1;0>:f      r5.7<0>:f        {Compacted}
        mad (8|M0)               r53.0<1>:f    r11.0<1;0>:f      r22.0<1;0>:f      r32.7<0>:f       {Compacted}
        mad (8|M0)               r48.0<1>:f    r12.0<1;0>:f      r22.0<1;0>:f      r4.7<0>:f        {Compacted}
        mad (8|M0)               r56.0<1>:f    r15.0<1;0>:f      r22.0<1;0>:f      r33.7<0>:f       {Compacted}
        mad (8|M0)               r57.0<1>:f    r9.0<1;0>:f       r22.0<1;0>:f      r36.7<0>:f       {Compacted}
        mad (8|M0)               r52.0<1>:f    r16.0<1;0>:f      r22.0<1;0>:f      r37.7<0>:f       {Compacted}
        mov (8|M0)               r34.0<1>:f    r19.0<4;1,0>:b                   {I@1}
(W)     mov (1|M0)               r18.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r19.0<1>:ud   r44.0<0;1,0>:ud   r83.7<0;1,0>:ud  {AccWrEn,F@1}
        shr (8|M0)               r17.0<1>:ud   r96.0<1;1,0>:ud   r2.2<0;1,0>:d   
        mad (8|M0)               acc2.0<1>:f   r39.0<1;0>:f      r30.0<1;0>:f      r41.5<0>:f       {Compacted}
        mad (8|M0)               r13.0<1>:f    r20.0<1;0>:f      r45.0<1;0>:f      r42.0<1>:f       {Compacted}
        mad (8|M0)               r3.0<1>:f     r21.0<1;0>:f      acc3.0<1;0>:f     r42.0<1>:f       {Compacted}
        mad (8|M0)               r5.0<1>:f     r24.0<1;0>:f      r60.0<1;0>:f      r42.0<1>:f       {Compacted}
        mad (8|M0)               r6.0<1>:f     r25.0<1;0>:f      r53.0<1;0>:f      r42.0<1>:f       {Compacted}
        mad (8|M0)               r4.0<1>:f     r26.0<1;0>:f      r48.0<1;0>:f      r42.0<1>:f       {Compacted}
        mad (8|M0)               r11.0<1>:f    r27.0<1;0>:f      r56.0<1;0>:f      r42.0<1>:f       {Compacted}
        mad (8|M0)               r9.0<1>:f     r31.0<1;0>:f      r57.0<1;0>:f      r42.0<1>:f       {Compacted}
        mad (8|M0)               r12.0<1>:f    r35.0<1;0>:f      r52.0<1;0>:f      r42.0<1>:f       {Compacted}
(W)     mov (1|M0)               r26.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted,F@4}
(W)     addc (1|M0)              r20.0<1>:ud   r44.0<0;1,0>:ud   r93.1<0;1,0>:ud  {AccWrEn}
        mov (8|M0)               r7.0<1>:f     r17.0<4;1,0>:b                   {I@3}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r23.0<1;0>:f      r41.6<0>:f       {Compacted}
(W)     mov (1|M0)               r27.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted,F@5}
(W)     addc (1|M0)              r21.0<1>:ud   r44.0<0;1,0>:ud   r93.3<0;1,0>:ud  {AccWrEn}
        mul (8|M0)               r22.0<1>:f    r87.0<1;1,0>:f    r7.0<1;1,0>:f    {Compacted,F@2}
        mad (8|M0)               acc3.0<1>:f   r38.0<1;0>:f      r34.0<1;0>:f      r40.7<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r34.0<1;0>:f      r41.7<0>:f       {Compacted}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,F@3}
(W)     or (1|M0)                r7.1<1>:d     r2.3<0;1,0>:d     96:w              
(W)     addc (1|M0)              r24.0<1>:ud   r44.0<0;1,0>:ud   r93.5<0;1,0>:ud  {AccWrEn}
        mad (8|M0)               r14.0<1>:f    r13.0<1;0>:f      acc3.0<1;0>:f     r22.0<1>:f       {Compacted}
        mad (8|M0)               r15.0<1>:f    r3.0<1;0>:f       acc2.0<1;0>:f     r22.0<1>:f       {Compacted}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r3.1<1>:d     r7.1<0;1,0>:d     2:w               {Compacted,A@1}
(W)     addc (1|M0)              r3.0<1>:ud    r44.0<0;1,0>:ud   r93.7<0;1,0>:ud  {AccWrEn}
(W)     shr (1|M0)               r8.1<1>:ud    r7.1<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r31.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r13.0<1>:ud   r3.1<0;1,0>:ud    r81.3<0;1,0>:ud  {AccWrEn,I@4}
(W)     mov (1|M0)               r2.2<2>:d     r8.0<0;1,0>:d                   
(W)     mov (1|M0)               r35.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r16.0<1>:ud   r13.0<0;1,0>:ud   r81.5<0;1,0>:ud  {AccWrEn,I@3}
(W)     mov (1|M0)               r2.6<2>:d     r19.0<0;1,0>:d                  
(W)     mov (1|M0)               r38.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r17.0<1>:ud   r13.0<0;1,0>:ud   r81.7<0;1,0>:ud  {AccWrEn}
(W)     add3 (1|M0)              r2.7<2>:ud    r26.0<0;0>:ud     r8.2<0;0>:ud      r93.0<0>:ud     
(W)     mov (1|M0)               r39.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r25.0<1>:ud   r13.0<0;1,0>:ud   r83.5<0;1,0>:ud  {AccWrEn}
(W)     add3 (1|M0)              r2.3<2>:ud    r18.0<0;0>:ud     r8.2<0;0>:ud      r83.6<0>:ud     
(W)     mov (1|M0)               r42.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r28.0<1>:ud   r13.0<0;1,0>:ud   r83.7<0;1,0>:ud  {AccWrEn}
(W)     add3 (1|M0)              r3.3<2>:ud    r27.0<0;0>:ud     r8.2<0;0>:ud      r93.2<0>:ud     
(W)     mov (1|M0)               r43.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r29.0<1>:ud   r13.0<0;1,0>:ud   r93.1<0;1,0>:ud  {AccWrEn}
(W)     mov (1|M0)               r3.2<2>:d     r20.0<0;1,0>:d                  
(W)     mov (1|M0)               r46.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r32.0<1>:ud   r13.0<0;1,0>:ud   r93.3<0;1,0>:ud  {AccWrEn}
(W)     add3 (1|M0)              r3.5<2>:ud    r7.0<0;0>:ud      r8.2<0;0>:ud      r93.4<0>:ud     
(W)     mov (1|M0)               r50.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r33.0<1>:ud   r13.0<0;1,0>:ud   r93.5<0;1,0>:ud  {AccWrEn}
(W)     mov (1|M0)               r3.4<2>:d     r21.0<0;1,0>:d                  
(W)     mov (1|M0)               r51.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r36.0<1>:ud   r13.0<0;1,0>:ud   r93.7<0;1,0>:ud  {AccWrEn}
(W)     mov (1|M0)               r3.6<2>:d     r24.0<0;1,0>:d                  
(W)     add3 (1|M0)              r3.7<2>:ud    r10.0<0;0>:ud     r8.2<0;0>:ud      r93.6<0>:ud     
(W)     mov (1|M0)               r16.2<2>:d    r3.0<0;1,0>:d                   
(W)     add3 (1|M0)              r16.3<2>:ud   r31.0<0;0>:ud     r8.2<0;0>:ud      r94.0<0>:ud     
(W)     add3 (1|M0)              r13.0<1>:ud   r35.0<0;0>:ud     r8.1<0;0>:ud      r81.4<0>:ud     
(W)     mov (1|M0)               r18.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r16.0<0;1,0>:d                  
(W)     mov (1|M0)               r7.4<2>:d     r17.0<0;1,0>:d                  
(W)     mov (2|M0)               r19.0<1>:ud   r2.6<1;1,0>:ud                  
(W)     mov (1|M0)               r7.6<2>:d     r25.0<0;1,0>:d                  
(W)     mov (2|M0)               r26.0<1>:ud   r2.2<1;1,0>:ud                  
(W)     mov (1|M0)               r8.0<2>:d     r28.0<0;1,0>:d                  
(W)     mov (2|M0)               r27.0<1>:ud   r3.2<1;1,0>:ud                  
(W)     mov (2|M0)               r20.0<1>:ud   r3.4<1;1,0>:ud                  
(W)     mov (2|M0)               r7.0<1>:ud    r3.6<1;1,0>:ud                  
(W)     mov (1|M0)               r3.0<2>:d     r33.0<0;1,0>:d                  
(W)     mov (2|M0)               r21.0<1>:ud   r16.2<1;1,0>:ud                 
(W)     add3 (1|M0)              r7.3<2>:ud    r38.0<0;0>:ud     r13.0<0;0>:ud     r81.6<0>:ud     
(W)     add3 (1|M0)              r7.5<2>:ud    r39.0<0;0>:ud     r13.0<0;0>:ud     r83.4<0>:ud     
(W)     add3 (1|M0)              r7.7<2>:ud    r42.0<0;0>:ud     r13.0<0;0>:ud     r83.6<0>:ud     
(W)     add3 (1|M0)              r8.1<2>:ud    r43.0<0;0>:ud     r13.0<0;0>:ud     r93.0<0>:ud     
(W)     add3 (1|M0)              r3.1<2>:ud    r51.0<0;0>:ud     r13.0<0;0>:ud     r93.6<0>:ud     
(W)     add3 (1|M0)              r2.7<2>:ud    r50.0<0;0>:ud     r13.0<0;0>:ud     r93.4<0>:ud     
(W)     mov (1|M0)               r2.6<2>:d     r32.0<0;1,0>:d                  
(W)     add3 (1|M0)              r2.3<2>:ud    r46.0<0;0>:ud     r13.0<0;0>:ud     r93.2<0>:ud     
(W)     mov (1|M0)               r2.2<2>:d     r29.0<0;1,0>:d                  
(W)     add3 (1|M0)              r3.3<2>:ud    r18.0<0;0>:ud     r13.0<0;0>:ud     r94.0<0>:ud     
(W)     mov (1|M0)               r3.2<2>:d     r36.0<0;1,0>:d                  
// Load eight activations of one token (128h + 32q + 8o..) into one register, shared by all lanes.
(W)     send.ugm (1|M0)          r41      r19     null:0  0x0            0x0210C580           {$8} // wr:1+0, rd:1; load.ugm.d32x8t.a64
// Load eight activations of one token (128h + 32q + 8o..) into one register, shared by all lanes.
(W)     send.ugm (1|M0)          r40      r26     null:0  0x0            0x0210C580           {$9} // wr:1+0, rd:1; load.ugm.d32x8t.a64
// Load eight activations of one token (128h + 32q + 8o..) into one register, shared by all lanes.
(W)     send.ugm (1|M0)          r72      r27     null:0  0x0            0x0210C580           {$10} // wr:1+0, rd:1; load.ugm.d32x8t.a64
// Load eight activations of one token (128h + 32q + 8o..) into one register, shared by all lanes.
(W)     send.ugm (1|M0)          r73      r20     null:0  0x0            0x0210C580           {$11} // wr:1+0, rd:1; load.ugm.d32x8t.a64
// Load eight activations of one token (128h + 32q + 8o..) into one register, shared by all lanes.
(W)     send.ugm (1|M0)          r104     r7      null:0  0x0            0x0210C580           {A@7,$12} // wr:1+0, rd:1; load.ugm.d32x8t.a64
// Load eight activations of one token (128h + 32q + 8o..) into one register, shared by all lanes.
(W)     send.ugm (1|M0)          r105     r21     null:0  0x0            0x0210C580           {$13} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     mov (2|M0)               r10.0<1>:ud   r7.2<1;1,0>:ud                  
(W)     mov (2|M0)               r16.0<1>:ud   r7.4<1;1,0>:ud                  
(W)     mov (2|M0)               r17.0<1>:ud   r7.6<1;1,0>:ud                  
(W)     mov (2|M0)               r24.0<1>:ud   r8.0<1;1,0>:ud                   {I@7}
(W)     mov (2|M0)               r25.0<1>:ud   r3.0<1;1,0>:ud                   {I@7}
(W)     mov (2|M0)               r13.0<1>:ud   r2.2<1;1,0>:ud                   {I@7}
(W)     mov (2|M0)               r18.0<1>:ud   r2.6<1;1,0>:ud                  
        sync.nop                             null                             {Compacted,$9.src}
(W)     mov (2|M0)               r26.0<1>:ud   r3.2<1;1,0>:ud                   {I@7}
// Load eight activations of one token (128h + 32q + 8o..) into one register, shared by all lanes.
(W)     send.ugm (1|M0)          r28      r10     null:0  0x0            0x0210C580           {A@7,$14} // wr:1+0, rd:1; load.ugm.d32x8t.a64
// Load eight activations of one token (128h + 32q + 8o..) into one register, shared by all lanes.
(W)     send.ugm (1|M0)          r29      r16     null:0  0x0            0x0210C580           {A@7,$15} // wr:1+0, rd:1; load.ugm.d32x8t.a64
        sync.nop                             null                             {Compacted,$11.src}
// Load eight activations of one token (128h + 32q + 8o..) into one register, shared by all lanes.
(W)     send.ugm (1|M0)          r20      r17     null:0  0x0            0x0210C580           {A@6,$0} // wr:1+0, rd:1; load.ugm.d32x8t.a64
// Load eight activations of one token (128h + 32q + 8o..) into one register, shared by all lanes.
(W)     send.ugm (1|M0)          r32      r24     null:0  0x0            0x0210C580           {A@5,$1} // wr:1+0, rd:1; load.ugm.d32x8t.a64
// Load eight activations of one token (128h + 32q + 8o..) into one register, shared by all lanes.
(W)     send.ugm (1|M0)          r36      r25     null:0  0x0            0x0210C580           {A@4,$2} // wr:1+0, rd:1; load.ugm.d32x8t.a64
        sync.nop                             null                             {Compacted,$13.src}
// Load eight activations of one token (128h + 32q + 8o..) into one register, shared by all lanes.
(W)     send.ugm (1|M0)          r21      r13     null:0  0x0            0x0210C580           {A@3,$3} // wr:1+0, rd:1; load.ugm.d32x8t.a64
// Load eight activations of one token (128h + 32q + 8o..) into one register, shared by all lanes.
(W)     send.ugm (1|M0)          r33      r18     null:0  0x0            0x0210C580           {A@2,$4} // wr:1+0, rd:1; load.ugm.d32x8t.a64
// Load eight activations of one token (128h + 32q + 8o..) into one register, shared by all lanes.
(W)     send.ugm (1|M0)          r8       r26     null:0  0x0            0x0210C580           {A@1,$5} // wr:1+0, rd:1; load.ugm.d32x8t.a64
        shr (8|M0)               r37.0<1>:ud   r54.0<1;1,0>:ud   2:w              
        shr (8|M0)               acc0.0<1>:ud  r62.0<1;1,0>:ud   4:w              
        and (8|M0)               r37.0<1>:d    r37.0<1;1,0>:d    808464432:d               {I@2}
        shr (8|M0)               r44.0<1>:ud   r55.0<1;1,0>:ud   2:w              
        bfn.0xF8 (8|M0)          r37.0<1>:ud   acc0.0<1;0>:ud    r94.4<0;0>:ud     r37.0<1>:ud      {I@2} // s0&s1|s2
        shr (8|M0)               acc0.0<1>:ud  r63.0<1;1,0>:ud   4:w              
        add (8|M0)               r38.0<1>:d    r37.0<1;1,0>:d    1616928864:d               {I@2}
        and (8|M0)               r44.0<1>:d    r44.0<1;1,0>:d    808464432:d              
        xor (8|M0)               r3.0<2>:b     r38.0<4;1,0>:b    -128:w               {I@2}
        xor (8|M0)               r13.0<2>:b    r38.1<4;1,0>:b    -128:w               {$3.src}
        sync.nop                             null                             {Compacted,$15.src}
        mov (8|M0)               r16.0<4>:ub   r3.0<2;1,0>:ub                   {I@2}
        xor (8|M0)               r26.0<2>:b    r38.2<4;1,0>:b    -128:w               {$5.src}
        bfn.0xF8 (8|M0)          r44.0<1>:ud   acc0.0<1;0>:ud    r94.4<0;0>:ud     r44.0<1>:ud      // s0&s1|s2
        sync.nop                             null                             {Compacted,$10.src}
        mov (8|M0)               r27.0<4>:ub   r13.0<2;1,0>:ub                  {I@4}
        mov (8|M0)               r46.0<1>:f    r16.0<4;1,0>:b                   {I@4}
        xor (8|M0)               r3.0<2>:b     r38.3<4;1,0>:b    -128:w              
        add (8|M0)               r44.0<1>:d    r44.0<1;1,0>:d    1616928864:d               {I@3}
        mov (8|M0)               r79.0<1>:f    r27.0<4;1,0>:b                   {I@3}
        mov (8|M0)               r16.0<4>:ub   r26.0<2;1,0>:ub                  {F@2}
        mov (8|M0)               r39.0<1>:d    r44.0<1;1,0>:d                   {I@2}
        xor (8|M0)               r13.0<2>:b    r44.0<4;1,0>:b    -128:w              
        mad (8|M0)               acc0.0<1>:f   r94.3<0;0>:f      r66.0<1;0>:f      r40.0<0>:f       {Compacted,$9.dst}
        mad (8|M0)               acc1.0<1>:f   r94.3<0;0>:f      r66.0<1;0>:f      r41.0<0>:f       {Compacted,$8.dst}
        mad (8|M0)               acc3.0<1>:f   r94.3<0;0>:f      r66.0<1;0>:f      r72.0<0>:f       {Compacted,$10.dst}
        mad (8|M0)               acc2.0<1>:f   r94.3<0;0>:f      r66.0<1;0>:f      r73.0<0>:f       {Compacted,$11.dst}
        mad (8|M0)               r7.0<1>:f     r94.3<0;0>:f      r66.0<1;0>:f      r104.0<0>:f      {Compacted,$12.dst}
        sync.nop                             null                             {Compacted,$2.src}
        mad (8|M0)               r25.0<1>:f    r94.3<0;0>:f      r66.0<1;0>:f      r105.0<0>:f      {Compacted,$13.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r78.0<1;0>:f      r40.1<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r78.0<1;0>:f      r41.1<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r78.0<1;0>:f      r72.1<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r78.0<1;0>:f      r73.1<0>:f       {Compacted}
        mad (8|M0)               r49.0<1>:f    r7.0<1;0>:f       r78.0<1;0>:f      r104.1<0>:f      {Compacted,F@6}
        mad (8|M0)               r50.0<1>:f    r25.0<1;0>:f      r78.0<1;0>:f      r105.1<0>:f      {Compacted,F@6}
        mov (8|M0)               r78.0<1>:f    r16.0<4;1,0>:b                   {I@3}
        mov (8|M0)               r18.0<4>:ub   r3.0<2;1,0>:ub                   {$4.src}
        mad (8|M0)               r53.0<1>:f    acc0.0<1;0>:f     r67.0<1;0>:f      r40.2<0>:f       {Compacted}
        mad (8|M0)               r54.0<1>:f    acc1.0<1;0>:f     r67.0<1;0>:f      r41.2<0>:f       {Compacted}
        mad (8|M0)               r55.0<1>:f    acc3.0<1;0>:f     r67.0<1;0>:f      r72.2<0>:f       {Compacted}
        mad (8|M0)               r27.0<1>:f    acc2.0<1;0>:f     r67.0<1;0>:f      r73.2<0>:f       {Compacted}
        mad (8|M0)               r26.0<1>:f    r49.0<1;0>:f      r67.0<1;0>:f      r104.2<0>:f      {Compacted,F@7}
        mad (8|M0)               r56.0<1>:f    r50.0<1;0>:f      r67.0<1;0>:f      r105.2<0>:f      {Compacted,F@7}
        mad (8|M0)               acc0.0<1>:f   r94.3<0;0>:f      r46.0<1;0>:f      r28.0<0>:f       {Compacted,$14.dst}
        mad (8|M0)               r17.0<1>:f    acc0.0<1;0>:f     r79.0<1;0>:f      r28.1<0>:f       {Compacted,$0.src}
        mad (8|M0)               acc1.0<1>:f   r94.3<0;0>:f      r46.0<1;0>:f      r29.0<0>:f       {Compacted,$15.dst}
        mad (8|M0)               acc3.0<1>:f   r94.3<0;0>:f      r46.0<1;0>:f      r20.0<0>:f       {Compacted,$0.dst}
        mad (8|M0)               acc2.0<1>:f   r94.3<0;0>:f      r46.0<1;0>:f      r32.0<0>:f       {Compacted,$1.dst}
        mad (8|M0)               acc0.0<1>:f   r94.3<0;0>:f      r46.0<1;0>:f      r21.0<0>:f       {Compacted,$3.dst}
        mad (8|M0)               r24.0<1>:f    r94.3<0;0>:f      r46.0<1;0>:f      r33.0<0>:f       {Compacted,$4.dst}
        mad (8|M0)               r7.0<1>:f     r94.3<0;0>:f      r46.0<1;0>:f      r36.0<0>:f       {Compacted,$2.dst}
        mad (8|M0)               r25.0<1>:f    r94.3<0;0>:f      r46.0<1;0>:f      r8.0<0>:f        {Compacted,$5.dst}
        mov (8|M0)               r46.0<1>:f    r18.0<4;1,0>:b                   {I@1}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r79.0<1;0>:f      r29.1<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r79.0<1;0>:f      r20.1<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r79.0<1;0>:f      r32.1<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r79.0<1;0>:f      r21.1<0>:f       {Compacted}
        mad (8|M0)               r48.0<1>:f    r24.0<1;0>:f      r79.0<1;0>:f      r33.1<0>:f       {Compacted,F@7}
        mad (8|M0)               r49.0<1>:f    r7.0<1;0>:f       r79.0<1;0>:f      r36.1<0>:f       {Compacted,F@7}
        mad (8|M0)               r50.0<1>:f    r25.0<1;0>:f      r79.0<1;0>:f      r8.1<0>:f        {Compacted,F@7}
        mad (8|M0)               r43.0<1>:f    r53.0<1;0>:f      r47.0<1;0>:f      r40.3<0>:f       {Compacted}
        mad (8|M0)               r44.0<1>:f    r54.0<1;0>:f      r47.0<1;0>:f      r41.3<0>:f       {Compacted}
        mad (8|M0)               r10.0<1>:f    r55.0<1;0>:f      r47.0<1;0>:f      r72.3<0>:f       {Compacted}
        mad (8|M0)               r16.0<1>:f    r27.0<1;0>:f      r47.0<1;0>:f      r73.3<0>:f       {Compacted}
        mad (8|M0)               r3.0<1>:f     r26.0<1;0>:f      r47.0<1;0>:f      r104.3<0>:f      {Compacted}
        mad (8|M0)               r31.0<1>:f    r56.0<1;0>:f      r47.0<1;0>:f      r105.3<0>:f      {Compacted}
        xor (8|M0)               r35.0<2>:b    r39.1<4;1,0>:b    -128:w              
        mad (8|M0)               r37.0<1>:f    r17.0<1;0>:f      r78.0<1;0>:f      r28.2<0>:f       {Compacted}
        mov (8|M0)               r24.0<4>:ub   r13.0<2;1,0>:ub                  {F@7}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r78.0<1;0>:f      r29.2<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r78.0<1;0>:f      r20.2<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r78.0<1;0>:f      r32.2<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r78.0<1;0>:f      r21.2<0>:f       {Compacted}
        mad (8|M0)               r54.0<1>:f    r48.0<1;0>:f      r78.0<1;0>:f      r33.2<0>:f       {Compacted}
        mad (8|M0)               r27.0<1>:f    r49.0<1;0>:f      r78.0<1;0>:f      r36.2<0>:f       {Compacted}
        mad (8|M0)               r26.0<1>:f    r50.0<1;0>:f      r78.0<1;0>:f      r8.2<0>:f        {Compacted}
        mad (8|M0)               r45.0<1>:f    r43.0<1;0>:f      r58.0<1;0>:f      r40.4<0>:f       {Compacted}
        mad (8|M0)               r47.0<1>:f    r44.0<1;0>:f      r58.0<1;0>:f      r41.4<0>:f       {Compacted}
        mad (8|M0)               r17.0<1>:f    r10.0<1;0>:f      r58.0<1;0>:f      r72.4<0>:f       {Compacted}
        mad (8|M0)               r18.0<1>:f    r16.0<1;0>:f      r58.0<1;0>:f      r73.4<0>:f       {Compacted}
        mad (8|M0)               r13.0<1>:f    r3.0<1;0>:f       r58.0<1;0>:f      r104.4<0>:f      {Compacted,I@1}
        mad (8|M0)               r19.0<1>:f    r31.0<1;0>:f      r58.0<1;0>:f      r105.4<0>:f      {Compacted}
        xor (8|M0)               r42.0<2>:b    r39.2<4;1,0>:b    -128:w              
        mad (8|M0)               r51.0<1>:f    r37.0<1;0>:f      r46.0<1;0>:f      r28.3<0>:f       {Compacted}
        mov (8|M0)               r90.0<1>:f    r24.0<4;1,0>:b                  
        mov (8|M0)               r48.0<4>:ub   r35.0<2;1,0>:ub                  {F@7}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r46.0<1;0>:f      r29.3<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r46.0<1;0>:f      r20.3<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r46.0<1;0>:f      r32.3<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r46.0<1;0>:f      r21.3<0>:f       {Compacted}
        mad (8|M0)               r10.0<1>:f    r54.0<1;0>:f      r46.0<1;0>:f      r33.3<0>:f       {Compacted}
        mad (8|M0)               r16.0<1>:f    r27.0<1;0>:f      r46.0<1;0>:f      r36.3<0>:f       {Compacted}
        mad (8|M0)               r3.0<1>:f     r26.0<1;0>:f      r46.0<1;0>:f      r8.3<0>:f        {Compacted}
        xor (8|M0)               r24.0<2>:b    r39.3<4;1,0>:b    -128:w               {F@7}
        mad (8|M0)               r31.0<1>:f    r45.0<1;0>:f      r30.0<1;0>:f      r40.5<0>:f       {Compacted}
        mad (8|M0)               r60.0<1>:f    r47.0<1;0>:f      r30.0<1;0>:f      r41.5<0>:f       {Compacted}
        mad (8|M0)               r37.0<1>:f    r17.0<1;0>:f      r30.0<1;0>:f      r72.5<0>:f       {Compacted}
        mad (8|M0)               r61.0<1>:f    r18.0<1;0>:f      r30.0<1;0>:f      r73.5<0>:f       {Compacted}
        mad (8|M0)               r35.0<1>:f    r13.0<1;0>:f      r30.0<1;0>:f      r104.5<0>:f      {Compacted,I@2}
        mad (8|M0)               r7.0<1>:f     r19.0<1;0>:f      r30.0<1;0>:f      r105.5<0>:f      {Compacted}
        mad (8|M0)               r25.0<1>:f    r51.0<1;0>:f      r90.0<1;0>:f      r28.4<0>:f       {Compacted}
        mov (8|M0)               r78.0<1>:f    r48.0<4;1,0>:b                  
        mov (8|M0)               r52.0<4>:ub   r42.0<2;1,0>:ub                 
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r90.0<1;0>:f      r29.4<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r90.0<1;0>:f      r20.4<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r90.0<1;0>:f      r32.4<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r90.0<1;0>:f      r21.4<0>:f       {Compacted}
        mad (8|M0)               r17.0<1>:f    r10.0<1;0>:f      r90.0<1;0>:f      r33.4<0>:f       {Compacted}
        mad (8|M0)               r18.0<1>:f    r16.0<1;0>:f      r90.0<1;0>:f      r36.4<0>:f       {Compacted}
        mad (8|M0)               r55.0<1>:f    r3.0<1;0>:f       r90.0<1;0>:f      r8.4<0>:f        {Compacted}
        shr (8|M0)               r45.0<1>:ud   r96.0<1;1,0>:ud   r2.4<0;1,0>:d   
        mad (8|M0)               r13.0<1>:f    r31.0<1;0>:f      r23.0<1;0>:f      r40.6<0>:f       {Compacted}
        mad (8|M0)               r19.0<1>:f    r60.0<1;0>:f      r23.0<1;0>:f      r41.6<0>:f       {Compacted}
        mad (8|M0)               r30.0<1>:f    r37.0<1;0>:f      r23.0<1;0>:f      r72.6<0>:f       {Compacted}
        mad (8|M0)               r38.0<1>:f    r61.0<1;0>:f      r23.0<1;0>:f      r73.6<0>:f       {Compacted}
        mad (8|M0)               r39.0<1>:f    r35.0<1;0>:f      r23.0<1;0>:f      r104.6<0>:f      {Compacted,I@3}
        mad (8|M0)               r42.0<1>:f    r7.0<1;0>:f       r23.0<1;0>:f      r105.6<0>:f      {Compacted,I@2}
        mad (8|M0)               r43.0<1>:f    r25.0<1;0>:f      r78.0<1;0>:f      r28.5<0>:f       {Compacted}
        mov (8|M0)               r50.0<1>:f    r52.0<4;1,0>:b                  
        mov (8|M0)               r10.0<4>:ub   r24.0<2;1,0>:ub                  {F@7}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r78.0<1;0>:f      r29.5<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r78.0<1;0>:f      r20.5<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r78.0<1;0>:f      r32.5<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r78.0<1;0>:f      r21.5<0>:f       {Compacted}
        mad (8|M0)               r37.0<1>:f    r17.0<1;0>:f      r78.0<1;0>:f      r33.5<0>:f       {Compacted}
        mad (8|M0)               r56.0<1>:f    r18.0<1;0>:f      r78.0<1;0>:f      r36.5<0>:f       {Compacted}
        mad (8|M0)               r35.0<1>:f    r55.0<1;0>:f      r78.0<1;0>:f      r8.5<0>:f        {Compacted}
        mov (8|M0)               r7.0<1>:f     r45.0<4;1,0>:b                   {I@2}
        mad (8|M0)               r16.0<1>:f    r13.0<1;0>:f      r34.0<1;0>:f      r40.7<0>:f       {Compacted}
        mad (8|M0)               r48.0<1>:f    r19.0<1;0>:f      r34.0<1;0>:f      r41.7<0>:f       {Compacted}
        mad (8|M0)               r25.0<1>:f    r30.0<1;0>:f      r34.0<1;0>:f      r72.7<0>:f       {Compacted}
        mad (8|M0)               r49.0<1>:f    r38.0<1;0>:f      r34.0<1;0>:f      r73.7<0>:f       {Compacted}
        mad (8|M0)               r24.0<1>:f    r39.0<1;0>:f      r34.0<1;0>:f      r104.7<0>:f      {Compacted,I@1}
        mad (8|M0)               r57.0<1>:f    r42.0<1;0>:f      r34.0<1;0>:f      r105.7<0>:f      {Compacted}
        mad (8|M0)               r23.0<1>:f    r43.0<1;0>:f      r50.0<1;0>:f      r28.6<0>:f       {Compacted}
        mov (8|M0)               r47.0<1>:f    r10.0<4;1,0>:b                  
        mad (8|M0)               r26.0<1>:f    acc1.0<1;0>:f     r50.0<1;0>:f      r29.6<0>:f       {Compacted}
        mad (8|M0)               r27.0<1>:f    acc3.0<1;0>:f     r50.0<1;0>:f      r20.6<0>:f       {Compacted}
        mad (8|M0)               r52.0<1>:f    acc2.0<1;0>:f     r50.0<1;0>:f      r32.6<0>:f       {Compacted}
        mad (8|M0)               r40.0<1>:f    acc0.0<1;0>:f     r50.0<1;0>:f      r21.6<0>:f       {Compacted}
        mad (8|M0)               r41.0<1>:f    r37.0<1;0>:f      r50.0<1;0>:f      r33.6<0>:f       {Compacted}
        mad (8|M0)               r30.0<1>:f    r56.0<1;0>:f      r50.0<1;0>:f      r36.6<0>:f       {Compacted}
        mad (8|M0)               r38.0<1>:f    r35.0<1;0>:f      r50.0<1;0>:f      r8.6<0>:f        {Compacted}
        mul (8|M0)               r58.0<1>:f    r87.0<1;1,0>:f    r7.0<1;1,0>:f    {Compacted}
        mad (8|M0)               r13.0<1>:f    r5.0<1;0>:f       r16.0<1;0>:f      r22.0<1>:f       {Compacted}
        mad (8|M0)               r17.0<1>:f    r6.0<1;0>:f       r48.0<1;0>:f      r22.0<1>:f       {Compacted}
        mad (8|M0)               r18.0<1>:f    r4.0<1;0>:f       r25.0<1;0>:f      r22.0<1>:f       {Compacted}
        mad (8|M0)               r10.0<1>:f    r11.0<1;0>:f      r49.0<1;0>:f      r22.0<1>:f       {Compacted}
        mad (8|M0)               r19.0<1>:f    r9.0<1;0>:f       r24.0<1;0>:f      r22.0<1>:f       {Compacted}
        mad (8|M0)               r3.0<1>:f     r12.0<1;0>:f      r57.0<1;0>:f      r22.0<1>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   r23.0<1;0>:f      r47.0<1;0>:f      r28.7<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r26.0<1;0>:f      r47.0<1;0>:f      r29.7<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   r27.0<1;0>:f      r47.0<1;0>:f      r20.7<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r52.0<1;0>:f      r47.0<1;0>:f      r32.7<0>:f       {Compacted}
        mad (8|M0)               r60.0<1>:f    r40.0<1;0>:f      r47.0<1;0>:f      r21.7<0>:f       {Compacted}
        mad (8|M0)               r5.0<1>:f     r41.0<1;0>:f      r47.0<1;0>:f      r33.7<0>:f       {Compacted}
        mad (8|M0)               r16.0<1>:f    r30.0<1;0>:f      r47.0<1;0>:f      r36.7<0>:f       {Compacted}
        mad (8|M0)               r4.0<1>:f     r38.0<1;0>:f      r47.0<1;0>:f      r8.7<0>:f        {Compacted}
        mad (8|M0)               r109.0<1>:f   r14.0<1;0>:f      acc1.0<1;0>:f     r58.0<1>:f       {Compacted}
        mad (8|M0)               r108.0<1>:f   r15.0<1;0>:f      acc3.0<1;0>:f     r58.0<1>:f       {Compacted}
        mad (8|M0)               r107.0<1>:f   r13.0<1;0>:f      acc2.0<1;0>:f     r58.0<1>:f       {Compacted}
        mad (8|M0)               r106.0<1>:f   r17.0<1;0>:f      acc0.0<1;0>:f     r58.0<1>:f       {Compacted}
        mad (8|M0)               r103.0<1>:f   r18.0<1;0>:f      r60.0<1;0>:f      r58.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r102.0<1>:f   r10.0<1;0>:f      r5.0<1;0>:f       r58.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r101.0<1>:f   r19.0<1;0>:f      r16.0<1;0>:f      r58.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r100.0<1>:f   r3.0<1;0>:f       r4.0<1;0>:f       r58.0<1>:f       {Compacted,F@7}
// Next octet.
(~f1.0) goto (8|M0)                          L9848                  L9848                
L9816:
(W)     add (1|M0)               r94.7<1>:d    r94.7<0;1,0>:d    1:w              
(W)     jmpi                                 L1752                                
L9848:
        join (8|M0)                          L9920                                
L9864:
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r94.1<0;1,0>:d    0:w              
// Next half.
(~f0.1) goto (8|M0)                          L9920                  L9920                
L9896:
(W)     add (1|M0)               r94.1<1>:d    r94.1<0;1,0>:d    1:w               {Compacted}
(W)     jmpi                                 L1504                                
L9920:
        join (8|M0)                          L11704                                
L9936:
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r84.0<1;1,0>:ud   r1.7<0;1,0>:ud  
// Skip a row past n.
(~f0.0) goto (8|M0)                          L11704                  L11704                
L9968:
        mov (8|M0)               r3.0<1>:d     r83.0<1;1,0>:uw                  {F@1}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r1.6<0;1,0>:d     r81.1<0;1,0>:d  
        addc (8|M0)              r4.0<1>:ud    r81.0<0;1,0>:ud   r3.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        shl (8|M0)               r5.0<1>:d     r4.0<1;1,0>:d     2:w               {Compacted,I@1}
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   2:w              
        shr (8|M0)               r4.0<1>:ud    r4.0<1;1,0>:ud    30:w              
        addc (8|M0)              r113.0<1>:ud  r5.0<1;1,0>:ud    r1.4<0;1,0>:ud   {AccWrEn,Compacted,I@3}
        or (8|M0)                r6.0<1>:d     r6.0<1;1,0>:d     r4.0<1;1,0>:d    {Compacted,I@2}
        add3 (8|M0)              r114.0<1>:ud  acc0.0<1;0>:ud    r6.0<1;0>:ud      r1.5<0>:ud       {I@1}
(f1.1)  goto (8|M0)                          L11704                  L11704                
L10096:
(W)     mul (1|M0)               acc0.0<1>:ud  r81.1<0;1,0>:ud   r2.2<0;1,0>:uw  
(W)     mach (1|M0)              r4.0<1>:ud    r81.1<0;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r81.2<0;1,0>:ud   0x1:uw             
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r2.4<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.2<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.3<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r113.0<1;1,0>:ud  r2.2<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r5.0<1>:d     r2.4<0;1,0>:d     r2.3<0;1,0>:d    {I@2}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r8.1<2>:ud    r7.0<1;0>:ud      r114.0<1;0>:ud    r5.0<0>:ud       {I@1}
        mov (8|M0)               r8.0<2>:d     r6.0<1;1,0>:d                   
// Store y[token * ystride + row] for one live token.
        send.ugm (8|M0)          null     r8      r109:1  0x0            0x04000584           {A@1,$6} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.0) goto (8|M0)                          L11704                  L11704                
L10280:
(W)     add (1|M0)               r2.2<1>:d     r81.1<0;1,0>:d    1:w              
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r81.2<0;1,0>:d    2:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.2<0;1,0>:ud    r2.2<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.2<0;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r113.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        sync.nop                             null                             {Compacted,$6.src}
(W)     or (1|M0)                r8.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r10.1<2>:ud   r7.0<1;0>:ud      r114.0<1;0>:ud    r8.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r6.0<1;1,0>:d                   
// Store y[token * ystride + row] for one live token.
        send.ugm (8|M0)          null     r10     r108:1  0x0            0x04000584           {A@1,$7} // wr:2+1, rd:0; store.ugm.d32.a64
(f0.1)  goto (8|M0)                          L11704                  L11704                
L10488:
(W)     add (1|M0)               r2.2<1>:d     r81.1<0;1,0>:d    2:w              
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r81.2<0;1,0>:ud   0x3:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.2<0;1,0>:ud    r2.2<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.2<0;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r113.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r8.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$7.src}
        add3 (8|M0)              r10.1<2>:ud   r7.0<1;0>:ud      r114.0<1;0>:ud    r8.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r6.0<1;1,0>:d                   
// Store y[token * ystride + row] for one live token.
        send.ugm (8|M0)          null     r10     r107:1  0x0            0x04000584           {A@1,$8} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.0) goto (8|M0)                          L11704                  L11704                
L10696:
(W)     add (1|M0)               r2.2<1>:d     r81.1<0;1,0>:d    3:w              
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r81.2<0;1,0>:d    4:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.2<0;1,0>:ud    r2.2<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.2<0;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r113.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r8.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$8.src}
        add3 (8|M0)              r10.1<2>:ud   r7.0<1;0>:ud      r114.0<1;0>:ud    r8.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r6.0<1;1,0>:d                   
// Store y[token * ystride + row] for one live token.
        send.ugm (8|M0)          null     r10     r106:1  0x0            0x04000584           {A@1,$9} // wr:2+1, rd:0; store.ugm.d32.a64
(f1.1)  goto (8|M0)                          L11704                  L11704                
L10904:
(W)     add (1|M0)               r2.2<1>:d     r81.1<0;1,0>:d    4:w              
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r81.2<0;1,0>:ud   0x5:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.2<0;1,0>:ud    r2.2<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.2<0;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r113.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r8.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$9.src}
        add3 (8|M0)              r10.1<2>:ud   r7.0<1;0>:ud      r114.0<1;0>:ud    r8.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r6.0<1;1,0>:d                   
// Store y[token * ystride + row] for one live token.
        send.ugm (8|M0)          null     r10     r103:1  0x0            0x04000584           {A@1,$10} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.0) goto (8|M0)                          L11704                  L11704                
L11112:
(W)     add (1|M0)               r2.2<1>:d     r81.1<0;1,0>:d    5:w              
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r81.2<0;1,0>:d    6:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.2<0;1,0>:ud    r2.2<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.2<0;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r113.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r8.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$10.src}
        add3 (8|M0)              r10.1<2>:ud   r7.0<1;0>:ud      r114.0<1;0>:ud    r8.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r6.0<1;1,0>:d                   
// Store y[token * ystride + row] for one live token.
        send.ugm (8|M0)          null     r10     r102:1  0x0            0x04000584           {A@1,$11} // wr:2+1, rd:0; store.ugm.d32.a64
(f0.1)  goto (8|M0)                          L11704                  L11704                
L11320:
(W)     add (1|M0)               r2.2<1>:d     r81.1<0;1,0>:d    6:w              
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r81.2<0;1,0>:ud   0x7:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.2<0;1,0>:ud    r2.2<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.2<0;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r113.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r8.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$11.src}
        add3 (8|M0)              r10.1<2>:ud   r7.0<1;0>:ud      r114.0<1;0>:ud    r8.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r6.0<1;1,0>:d                   
// Store y[token * ystride + row] for one live token.
        send.ugm (8|M0)          null     r10     r101:1  0x0            0x04000584           {A@1,$12} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.0) goto (8|M0)                          L11704                  L11704                
L11528:
(W)     add (1|M0)               r2.2<1>:d     r81.1<0;1,0>:d    7:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.2<0;1,0>:ud    r2.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.2<0;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r113.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r8.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$12.src}
        add3 (8|M0)              r10.1<2>:ud   r7.0<1;0>:ud      r114.0<1;0>:ud    r8.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r6.0<1;1,0>:d                   
// Store y[token * ystride + row] for one live token.
        send.ugm (8|M0)          null     r10     r100:1  0x0            0x04000584           {A@1,$13} // wr:2+1, rd:0; store.ugm.d32.a64
L11704:
        join (8|M0)                          L11720                                
L11720:
(W)     mov (8|M0)               r127.0<1>:f   r80.0<1;1,0>:f                   {Compacted}
// End of thread.
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L11744:
(W)     mov (16|M0)              null<1>:ud    0x1A4D3870:ud                             
(W)     mov (16|M0)              null<1>:ud    0x5DB7F39F:ud                             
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
