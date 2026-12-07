// dense_q5k_f16(words, low, weights, y, m, k, n): a batch's Q5_K projection, activations as FP16 values (words)
// plus FP16 rounding errors (low). SIMD8; eight tokens and 16 rows per thread, one 32-value sub-block per step.
// Baseline dense_q5k_f16.cl. A panels r82-r89 / r74-r81 (words), r66-r73 / r58-r65 (low); B ones, then q as FP16.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
// Load the arguments.
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r97.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     shl (1|M0)               r2.3<1>:d     r97.6<0;1,0>:d    7:w               {A@1}
(W)     shl (1|M0)               r2.6<1>:d     r97.8<0;1,0>:ub   4:w              
(W)     shl (1|M0)               r99.0<1>:d    r97.1<0;1,0>:d    3:w               {Compacted}
(W)     add (1|M0)               r118.5<1>:d   r2.3<0;1,0>:d     r2.6<0;1,0>:d    {I@2}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r118.5<0;1,0>:ud  r2.2<0;1,0>:ud   {I@1}
(W&f1.1) cmp (8|M0)   (lt)f1.1   null<1>:ud    r99.0<0;1,0>:ud   r2.0<0;1,0>:ud  
(~f1.1) goto (8|M0)                          L12000                  L12000                
L216:
(W)     mov (8|M0)               r3.0<1>:w     0x76543210:v                              
(W)     and (1|M0)               r2.3<1>:ud    sr0.0<0;1,0>:ud   16383:w               {A@1}
(W)     and (1|M0)               r2.6<1>:ud    r2.3<0;1,0>:ud    63:w               {A@1}
(W)     asr (1|M0)               r2.7<1>:ud    r2.3<0;1,0>:ud    1:w              
(W)     mov (1|M0)               r3.4<1>:d     -64:w                              
(W)     shr (1|M0)               r118.7<1>:ud  r2.1<0;1,0>:ud    8:w              
(W)     bfn.0xF8 (1|M0)          r2.3<1>:ud    r2.7<0;0>:ud      r3.4<0;0>:ud      r2.6<0>:ud       {I@2} // s0&s1|s2
(W)     mov (1|M0)               r4.2<1>:d     -8:w                              
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r118.7<0;1,0>:d   0:w               {I@3}
(W)     and (1|M0)               r4.0<1>:ud    r2.3<0;1,0>:ud    7:w               {I@3}
(W)     asr (1|M0)               r4.1<1>:ud    r2.3<0;1,0>:ud    1:w              
(W)     add (1|M0)               r5.0<1>:d     r2.0<0;1,0>:d     -r99.0<0;1,0>:d  {Compacted}
(W)     bfn.0xF8 (1|M0)          r2.3<1>:ud    r4.1<0;0>:ud      r4.2<0;0>:ud      r4.0<0>:ud       {I@2} // s0&s1|s2
        mov (8|M0)               r98.0<1>:d    r3.0<1;1,0>:uw                  
(W)     sel (1|M0)    (lt)f0.0   r118.6<1>:ud  r5.0<0;1,0>:ud    0x8:uw              {I@3}
(W)     mov (1|M0)               r119.0<1>:ud  r2.3<0;1,0>:ud                   {I@3}
(~f0.0) goto (8|M0)                          L688                  L688                
L480:
        mov (8|M0)               r50.0<1>:ud   0x0:ud                             
        mov (8|M0)               r51.0<1>:ud   0x0:ud                             
        mov (8|M0)               r52.0<1>:ud   0x0:ud                             
        mov (8|M0)               r53.0<1>:ud   0x0:ud                             
        mov (8|M0)               r54.0<1>:ud   0x0:ud                             
        mov (8|M0)               r55.0<1>:ud   0x0:ud                             
        mov (8|M0)               r56.0<1>:ud   0x0:ud                             
        mov (8|M0)               r57.0<1>:ud   0x0:ud                             
        mov (8|M0)               r42.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r43.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r44.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r45.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r46.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r47.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r48.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r49.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L688                  L10984                
L688:
        join (8|M0)                          L10984                                
L704:
(W)     shr (1|M0)               r99.5<1>:ud   r2.1<0;1,0>:ud    1:w              
(W)     add3 (1|M0)              r99.4<1>:d    r99.0<0;0>:d      r118.6<0;0>:d     -1:w              
(W)     mul (1|M0)               r99.6<1>:d    r118.7<0;1,0>:d   176:w              
        mov (8|M0)               r50.0<1>:ud   0x0:ud                             
        mov (8|M0)               r51.0<1>:ud   0x0:ud                             
        mov (8|M0)               r52.0<1>:ud   0x0:ud                             
        mov (8|M0)               r53.0<1>:ud   0x0:ud                             
        mov (8|M0)               r54.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r55.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r56.0<1>:f    0.0:f                               {Compacted,I@7}
        mov (8|M0)               r57.0<1>:f    0.0:f                               {Compacted,I@7}
        mov (8|M0)               r42.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r43.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r44.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r45.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r46.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r47.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r48.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r49.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r90.0<1>:d    r3.0<0;1,0>:d                   
        mov (8|M0)               r91.0<1>:d    r3.1<0;1,0>:d                   
        mov (8|M0)               r92.0<1>:d    r3.2<0;1,0>:d                   
        mov (8|M0)               r93.0<1>:d    r3.3<0;1,0>:d                   
(W)     mov (1|M0)               r118.0<1>:d   0:w                              
// Loop over the k / 256 blocks.
L992:
        add (8|M0)               r3.0<1>:d     r118.5<0;1,0>:d   r98.0<1;1,0>:d   {Compacted}
(W)     mov (1|M0)               r118.4<1>:f   r1.4<0;1,0>:f                   
        mul (8|M0)               acc0.0<1>:ud  r3.0<1;1,0>:ud    r99.12<0;1,0>:uw {I@1}
        mach (8|M0)              r5.0<1>:ud    r3.0<1;1,0>:ud    r99.6<0;1,0>:ud  {AccWrEn,Compacted}
(W)     mov (1|M0)               r118.3<1>:d   r1.5<0;1,0>:d                   
        mov (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               r118.2<1>:d   r118.0<0;1,0>:d   176:w               {Compacted}
        addc (8|M0)              r6.0<1>:ud    r4.0<1;1,0>:ud    r118.4<0;1,0>:ud {AccWrEn,Compacted,A@1}
(W)     or (1|M0)                r118.1<1>:d   r118.5<0;1,0>:d   8:w              
        add3 (8|M0)              r7.0<1>:ud    acc0.0<1;0>:ud    r5.0<1;0>:ud      r118.3<0>:ud    
        addc (8|M0)              r113.0<1>:ud  r6.0<1;1,0>:ud    r118.2<0;1,0>:ud {AccWrEn,Compacted,I@3}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r118.1<0;1,0>:ud  r2.2<0;1,0>:ud   {I@3}
        add (8|M0)               r112.0<1>:ud  acc0.0<1;1,0>:ud  r7.0<1;1,0>:ud   {I@3}
        addc (8|M0)              r3.0<1>:ud    r113.0<1;1,0>:ud  0x2:ud              {AccWrEn,Compacted,I@3}
        mov (8|M0)               r8.0<2>:d     r113.0<1;1,0>:d                 
        mov (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r5.0<1>:ud    r113.0<1;1,0>:ud  0x4:ud              {AccWrEn,Compacted}
        mov (8|M0)               r8.1<2>:d     r112.0<1;1,0>:d                  {I@5}
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M0)               r12.1<2>:ud   r11.0<1;1,0>:ud   r112.0<1;1,0>:ud {Compacted,I@4}
        mov (8|M0)               r12.0<2>:d    r3.0<1;1,0>:d                   
        add (8|M0)               r14.1<2>:ud   r6.0<1;1,0>:ud    r112.0<1;1,0>:ud {Compacted,I@3}
        mov (8|M0)               r14.0<2>:d    r5.0<1;1,0>:d                   
// Load a block's f16 d or dmin, 16 bits per lane (the lane's row).
        send.ugm (8|M0)          r10      r8      null:0  0x0            0x04100B80           {$1} // wr:2+0, rd:1; load.ugm.d16u32.a64
// Load a block's f16 d or dmin, 16 bits per lane (the lane's row).
        send.ugm (8|M0)          r4       r12     null:0  0x0            0x04100B80           {A@3,$2} // wr:2+0, rd:1; load.ugm.d16u32.a64
// Load the block's 12 bytes of 6-bit scales and mins.
        send.ugm (8|M0)          r94      r14     null:0  0x0            0x04302580           {A@1,$3} // wr:2+0, rd:3; load.ugm.d32x3.a64
        mov (8|M0)               r22.0<1>:uw   r10.0<2;1,0>:uw                  {$1.dst}
        mov (8|M0)               r21.0<1>:uw   r4.0<2;1,0>:uw                   {$2.dst}
(~f1.0) goto (8|M0)                          L1696                  L1696                
L1360:
        add (8|M0)               r3.0<1>:d     r118.1<0;1,0>:d   r98.0<1;1,0>:d   {Compacted}
        mul (8|M0)               acc0.0<1>:ud  r3.0<1;1,0>:ud    r99.12<0;1,0>:uw {I@1}
        mach (8|M0)              r5.0<1>:ud    r3.0<1;1,0>:ud    r99.6<0;1,0>:ud  {AccWrEn,Compacted}
        mov (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r6.0<1>:ud    r4.0<1;1,0>:ud    r118.4<0;1,0>:ud {AccWrEn,Compacted,I@1}
        add3 (8|M0)              r7.0<1>:ud    acc0.0<1;0>:ud    r5.0<1;0>:ud      r118.3<0>:ud    
        addc (8|M0)              r8.0<1>:ud    r6.0<1;1,0>:ud    r118.2<0;1,0>:ud {AccWrEn,Compacted,I@2}
        add (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud  r7.0<1;1,0>:ud   {I@2}
        addc (8|M0)              r13.0<1>:ud   r8.0<1;1,0>:ud    0x2:ud              {AccWrEn,Compacted,I@2}
        mov (8|M0)               r10.0<2>:d    r8.0<1;1,0>:d                   
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$3.src}
        addc (8|M0)              r15.0<1>:ud   r8.0<1;1,0>:ud    0x4:ud              {AccWrEn,Compacted}
        mov (8|M0)               r10.1<2>:d    r9.0<1;1,0>:d                    {I@5}
        add (8|M0)               r16.1<2>:ud   r14.0<1;1,0>:ud   r9.0<1;1,0>:ud   {Compacted,I@3}
        mov (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r16.0<2>:d    r13.0<1;1,0>:d                  
// Load a block's f16 d or dmin, 16 bits per lane (the lane's row).
        send.ugm (8|M0)          r12      r10     null:0  0x0            0x04100B80           {A@4,$4} // wr:2+0, rd:1; load.ugm.d16u32.a64
// Load a block's f16 d or dmin, 16 bits per lane (the lane's row).
        send.ugm (8|M0)          r3       r16     null:0  0x0            0x04100B80           {A@1,$5} // wr:2+0, rd:1; load.ugm.d16u32.a64
        add (8|M0)               r18.1<2>:ud   r4.0<1;1,0>:ud    r9.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r18.0<2>:d    r15.0<1;1,0>:d                  
// Load the block's 12 bytes of 6-bit scales and mins.
        send.ugm (8|M0)          r5       r18     null:0  0x0            0x04302580           {A@1,$6} // wr:2+0, rd:3; load.ugm.d32x3.a64
        mov (8|M0)               r20.0<1>:uw   r12.0<2;1,0>:uw                  {$4.dst}
        mov (8|M0)               r10.0<1>:uw   r3.0<2;1,0>:uw                   {$5.dst}
        mov (8|M0)               r115.0<1>:f   r20.0<1;1,0>:hf                  {I@2}
        mov (8|M0)               r114.0<1>:f   r10.0<1;1,0>:hf                  {I@1}
        mov (8|M0)               r90.0<1>:f    r5.0<1;1,0>:f                    {Compacted,$6.dst}
        mov (8|M0)               r91.0<1>:f    r6.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r92.0<1>:f    r7.0<1;1,0>:f                    {Compacted}
L1696:
        join (8|M0)                          L10984                                
L1712:
        mov (8|M0)               r111.0<1>:f   r21.0<1;1,0>:hf                 
        mov (8|M0)               r110.0<1>:f   r22.0<1;1,0>:hf                 
(W)     mov (1|M0)               r99.3<1>:d    252645135:d                              
(W)     mov (1|M0)               r99.2<1>:d    15:w                              
(W)     mov (1|M0)               r99.1<1>:d    0:w                              
// Loop over the eight 32-value sub-blocks.
L1792:
(W)     sel (1|M0)    (lt)f0.0   r2.3<1>:ud    r99.0<0;1,0>:ud   r99.4<0;1,0>:ud 
(W)     shl (1|M0)               r3.1<1>:d     r118.0<0;1,0>:d   7:w               {Compacted}
(W)     shl (1|M0)               r99.7<1>:d    r99.1<0;1,0>:d    4:w               {I@3}
(W)     mul (1|M0)               acc0.0<1>:d   r2.3<0;1,0>:d     r99.10<0;1,0>:uw {I@3}
(W)     mach (1|M0)              r3.0<1>:d     r2.3<0;1,0>:d     r99.5<0;1,0>:d  
(W)     or (1|M0)                r4.0<1>:d     r3.1<0;1,0>:d     r99.7<0;1,0>:d   {I@3}
(W)     add (1|M0)               r2.3<1>:d     r99.0<0;1,0>:d    1:w               {Compacted}
(W)     add (1|M0)               r4.1<1>:d     r3.0<0;1,0>:d     r4.0<0;1,0>:d    {Compacted,I@2}
        add3 (8|M0)              r5.0<1>:d     r3.0<0;0>:d       r4.0<0;0>:d       r98.0<1>:d       {F@5}
        add3 (8|M0)              r12.0<1>:d    r4.1<0;0>:d       r98.0<1;0>:d      8:w               {I@2}
        shl (8|M0)               r6.0<1>:d     r5.0<1;1,0>:d     2:w               {Compacted,A@2}
        shl (8|M0)               r13.0<1>:d    r12.0<1;1,0>:d    2:w               {Compacted,I@2}
        addc (8|M0)              r8.0<1>:ud    r6.0<1;1,0>:ud    r1.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        shr (8|M0)               r7.0<1>:ud    r5.0<1;1,0>:ud    30:w               {F@3}
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$3.src}
        addc (8|M0)              r15.0<1>:ud   r13.0<1;1,0>:ud   r1.0<0;1,0>:ud   {AccWrEn,Compacted,I@4}
        shr (8|M0)               r14.0<1>:ud   r12.0<1;1,0>:ud   30:w              
        mov (8|M0)               r3.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r5.0<1>:ud    r6.0<1;1,0>:ud    r1.2<0;1,0>:ud   {AccWrEn,Compacted}
        add3 (8|M0)              r10.1<2>:ud   r9.0<1;0>:ud      r7.0<1;0>:ud      r1.1<0>:ud       {I@5}
        add3 (8|M0)              r16.1<2>:ud   r3.0<1;0>:ud      r14.0<1;0>:ud     r1.1<0>:ud       {I@3}
        mov (8|M0)               r10.0<2>:d    r8.0<1;1,0>:d                   
        mov (8|M0)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     sel (1|M0)    (lt)f0.0   r3.0<1>:ud    r2.3<0;1,0>:ud    r99.4<0;1,0>:ud 
        addc (8|M0)              r8.0<1>:ud    r13.0<1;1,0>:ud   r1.2<0;1,0>:ud   {AccWrEn,Compacted}
        add3 (8|M0)              r20.1<2>:ud   r18.0<1;0>:ud     r7.0<1;0>:ud      r1.3<0>:ud       {A@2}
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r99.10<0;1,0>:uw {Compacted,I@4}
(W)     mach (1|M0)              r6.0<1>:d     r3.0<0;1,0>:d     r99.5<0;1,0>:d   {Compacted}
// Gather one token's two values for this lane (words or low), one dword per lane.
        send.ugm (8|M0)          r82      r10     null:0  0x0            0x04100580           {$7} // wr:2+0, rd:1; load.ugm.d32.a64
(W)     add (1|M0)               r4.1<1>:d     r6.0<0;1,0>:d     r4.0<0;1,0>:d    {Compacted,I@1}
        add3 (8|M0)              r7.0<1>:d     r6.0<0;0>:d       r4.0<0;0>:d       r98.0<1>:d      
        mov (8|M0)               r20.0<2>:d    r5.0<1;1,0>:d                   
        add3 (8|M0)              r10.1<2>:ud   r9.0<1;0>:ud      r14.0<1;0>:ud     r1.3<0>:ud       {$7.src}
        shl (8|M0)               r5.0<1>:d     r7.0<1;1,0>:d     2:w               {Compacted,I@3}
        mov (8|M0)               r10.0<2>:d    r8.0<1;1,0>:d                   
        add3 (8|M0)              r8.0<1>:d     r4.1<0;0>:d       r98.0<1;0>:d      8:w              
        addc (8|M0)              r13.0<1>:ud   r5.0<1;1,0>:ud    r1.0<0;1,0>:ud   {AccWrEn,Compacted,I@3}
        shl (8|M0)               r9.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@2}
// Gather one token's two values for this lane (words or low), one dword per lane.
        send.ugm (8|M0)          r58      r10     null:0  0x0            0x04100580           {$8} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r16.0<2>:d    r15.0<1;1,0>:d                  
        mov (8|M0)               r15.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$8.src}
        addc (8|M0)              r10.0<1>:ud   r9.0<1;1,0>:ud    r1.0<0;1,0>:ud   {AccWrEn,Compacted,I@3}
(W)     add (1|M0)               r2.3<1>:d     r99.0<0;1,0>:d    2:w               {Compacted}
        shr (8|M0)               r12.0<1>:ud   r7.0<1;1,0>:ud    30:w              
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r7.0<1>:ud    r5.0<1;1,0>:ud    r1.2<0;1,0>:ud   {AccWrEn,Compacted}
// Gather one token's two values for this lane (words or low), one dword per lane.
        send.ugm (8|M0)          r74      r16     null:0  0x0            0x04100580           {A@7,$9} // wr:2+0, rd:1; load.ugm.d32.a64
(W)     sel (1|M0)    (lt)f0.0   r4.1<1>:ud    r2.3<0;1,0>:ud    r99.4<0;1,0>:ud  {I@4}
        sync.nop                             null                             {Compacted,$9.src}
        add3 (8|M0)              r16.1<2>:ud   r15.0<1;0>:ud     r12.0<1;0>:ud     r1.1<0>:ud       {I@4}
        mov (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r16.0<2>:d    r13.0<1;1,0>:d                  
        addc (8|M0)              r13.0<1>:ud   r9.0<1;1,0>:ud    r1.2<0;1,0>:ud   {AccWrEn,Compacted}
        shr (8|M0)               r3.0<1>:ud    r8.0<1;1,0>:ud    30:w              
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r4.1<0;1,0>:d     r99.10<0;1,0>:uw {I@7}
(W)     mach (1|M0)              r5.0<1>:d     r4.1<0;1,0>:d     r99.5<0;1,0>:d  
        add3 (8|M0)              r18.1<2>:ud   r6.0<1;0>:ud      r3.0<1;0>:ud      r1.1<0>:ud       {I@4}
(W)     add (1|M0)               r5.1<1>:d     r5.0<0;1,0>:d     r4.0<0;1,0>:d    {Compacted,I@2}
        add3 (8|M0)              r6.0<1>:d     r5.0<0;0>:d       r4.0<0;0>:d       r98.0<1>:d      
// Gather one token's two values for this lane (words or low), one dword per lane.
        send.ugm (8|M0)          r83      r16     null:0  0x0            0x04100580           {$10} // wr:2+0, rd:1; load.ugm.d32.a64
        add3 (8|M0)              r14.1<2>:ud   r11.0<1;0>:ud     r12.0<1;0>:ud     r1.3<0>:ud      
        add3 (8|M0)              r16.1<2>:ud   r8.0<1;0>:ud      r3.0<1;0>:ud      r1.3<0>:ud       {$10.src}
        mov (8|M0)               r14.0<2>:d    r7.0<1;1,0>:d                   
        add3 (8|M0)              r3.0<1>:d     r5.1<0;0>:d       r98.0<1;0>:d      8:w               {I@5}
        shl (8|M0)               r7.0<1>:d     r6.0<1;1,0>:d     2:w               {Compacted,I@5}
        mov (8|M0)               r18.0<2>:d    r10.0<1;1,0>:d                  
        shl (8|M0)               r8.0<1>:d     r3.0<1;1,0>:d     2:w               {Compacted,I@3}
        addc (8|M0)              r10.0<1>:ud   r7.0<1;1,0>:ud    r1.0<0;1,0>:ud   {AccWrEn,Compacted,I@3}
        mov (8|M0)               r16.0<2>:d    r13.0<1;1,0>:d                  
        mov (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r13.0<1>:ud   r8.0<1;1,0>:ud    r1.0<0;1,0>:ud   {AccWrEn,Compacted,I@4}
// Gather one token's two values for this lane (words or low), one dword per lane.
        send.ugm (8|M0)          r59      r16     null:0  0x0            0x04100580           {A@3,$11} // wr:2+0, rd:1; load.ugm.d32.a64
(W)     add (1|M0)               r2.3<1>:d     r99.0<0;1,0>:d    3:w               {Compacted}
        shr (8|M0)               r9.0<1>:ud    r6.0<1;1,0>:ud    30:w              
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$11.src}
        addc (8|M0)              r6.0<1>:ud    r7.0<1;1,0>:ud    r1.2<0;1,0>:ud   {AccWrEn,Compacted}
(W)     sel (1|M0)    (lt)f0.0   r4.1<1>:ud    r2.3<0;1,0>:ud    r99.4<0;1,0>:ud  {I@4}
        mov (8|M0)               r17.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r5.0<1>:ud    r8.0<1;1,0>:ud    r1.2<0;1,0>:ud   {AccWrEn,Compacted}
        shr (8|M0)               r12.0<1>:ud   r3.0<1;1,0>:ud    30:w              
        mov (8|M0)               r3.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r4.1<0;1,0>:d     r99.10<0;1,0>:uw {I@5}
(W)     mach (1|M0)              r7.0<1>:d     r4.1<0;1,0>:d     r99.5<0;1,0>:d  
// Gather one token's two values for this lane (words or low), one dword per lane.
        send.ugm (8|M0)          r66      r20     null:0  0x0            0x04100580           {$12} // wr:2+0, rd:1; load.ugm.d32.a64
// Gather one token's two values for this lane (words or low), one dword per lane.
        send.ugm (8|M0)          r67      r14     null:0  0x0            0x04100580           {$13} // wr:2+0, rd:1; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$12.src}
        add3 (8|M0)              r20.1<2>:ud   r17.0<1;0>:ud     r9.0<1;0>:ud      r1.3<0>:ud       {I@6}
(W)     add (1|M0)               r7.1<1>:d     r7.0<0;1,0>:d     r4.0<0;1,0>:d    {Compacted,I@2}
        add3 (8|M0)              r14.1<2>:ud   r11.0<1;0>:ud     r9.0<1;0>:ud      r1.1<0>:ud       {$13.src}
        add3 (8|M0)              r9.0<1>:d     r7.0<0;0>:d       r4.0<0;0>:d       r98.0<1>:d      
        mov (8|M0)               r20.0<2>:d    r6.0<1;1,0>:d                   
        mov (8|M0)               r14.0<2>:d    r10.0<1;1,0>:d                  
        shl (8|M0)               r6.0<1>:d     r9.0<1;1,0>:d     2:w               {Compacted,I@3}
        add3 (8|M0)              r10.1<2>:ud   r3.0<1;0>:ud      r12.0<1;0>:ud     r1.3<0>:ud      
        add3 (8|M0)              r3.0<1>:d     r7.1<0;0>:d       r98.0<1;0>:d      8:w              
// Gather one token's two values for this lane (words or low), one dword per lane.
        send.ugm (8|M0)          r75      r18     null:0  0x0            0x04100580           {$14} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r10.0<2>:d    r5.0<1;1,0>:d                   
        add3 (8|M0)              r18.1<2>:ud   r16.0<1;0>:ud     r12.0<1;0>:ud     r1.1<0>:ud       {$14.src}
        shl (8|M0)               r5.0<1>:d     r3.0<1;1,0>:d     2:w               {Compacted,I@3}
        mov (8|M0)               r18.0<2>:d    r13.0<1;1,0>:d                  
        addc (8|M0)              r13.0<1>:ud   r6.0<1;1,0>:ud    r1.0<0;1,0>:ud   {AccWrEn,Compacted}
// Gather one token's two values for this lane (words or low), one dword per lane.
        send.ugm (8|M0)          r84      r14     null:0  0x0            0x04100580           {$15} // wr:2+0, rd:1; load.ugm.d32.a64
// Gather one token's two values for this lane (words or low), one dword per lane.
        send.ugm (8|M0)          r60      r10     null:0  0x0            0x04100580           {A@5,$0} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$15.src}
        sync.nop                             null                             {Compacted,$0.src}
        addc (8|M0)              r11.0<1>:ud   r5.0<1;1,0>:ud    r1.0<0;1,0>:ud   {AccWrEn,Compacted,I@4}
(W)     add (1|M0)               r2.3<1>:d     r99.0<0;1,0>:d    4:w               {Compacted}
        shr (8|M0)               r8.0<1>:ud    r9.0<1;1,0>:ud    30:w              
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r9.0<1>:ud    r6.0<1;1,0>:ud    r1.2<0;1,0>:ud   {AccWrEn,Compacted}
(W)     sel (1|M0)    (lt)f0.0   r4.1<1>:ud    r2.3<0;1,0>:ud    r99.4<0;1,0>:ud  {I@4}
        mov (8|M0)               r15.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r7.0<1>:ud    r5.0<1;1,0>:ud    r1.2<0;1,0>:ud   {AccWrEn,Compacted}
        shr (8|M0)               r10.0<1>:ud   r3.0<1;1,0>:ud    30:w              
        mov (8|M0)               r3.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r4.1<0;1,0>:d     r99.10<0;1,0>:uw {I@5}
(W)     mach (1|M0)              r6.0<1>:d     r4.1<0;1,0>:d     r99.5<0;1,0>:d  
// Gather one token's two values for this lane (words or low), one dword per lane.
        send.ugm (8|M0)          r68      r20     null:0  0x0            0x04100580           {$1} // wr:2+0, rd:1; load.ugm.d32.a64
        add3 (8|M0)              r16.1<2>:ud   r14.0<1;0>:ud     r8.0<1;0>:ud      r1.1<0>:ud      
        sync.nop                             null                             {Compacted,$1.src}
        add3 (8|M0)              r20.1<2>:ud   r15.0<1;0>:ud     r8.0<1;0>:ud      r1.3<0>:ud       {I@7}
(W)     add (1|M0)               r6.1<1>:d     r6.0<0;1,0>:d     r4.0<0;1,0>:d    {Compacted,I@3}
        mov (8|M0)               r16.0<2>:d    r13.0<1;1,0>:d                  
        add3 (8|M0)              r8.0<1>:d     r6.0<0;0>:d       r4.0<0;0>:d       r98.0<1>:d      
// Gather one token's two values for this lane (words or low), one dword per lane.
        send.ugm (8|M0)          r85      r16     null:0  0x0            0x04100580           {A@2,$2} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r20.0<2>:d    r9.0<1;1,0>:d                   
        add3 (8|M0)              r16.1<2>:ud   r3.0<1;0>:ud      r10.0<1;0>:ud     r1.3<0>:ud       {$2.src}
        shl (8|M0)               r9.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@3}
        add3 (8|M0)              r3.0<1>:d     r6.1<0;0>:d       r98.0<1;0>:d      8:w              
// Gather one token's two values for this lane (words or low), one dword per lane.
        send.ugm (8|M0)          r76      r18     null:0  0x0            0x04100580           {$4} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r16.0<2>:d    r7.0<1;1,0>:d                   
        add3 (8|M0)              r18.1<2>:ud   r12.0<1;0>:ud     r10.0<1;0>:ud     r1.1<0>:ud       {$4.src}
        shl (8|M0)               r7.0<1>:d     r3.0<1;1,0>:d     2:w               {Compacted,I@3}
        mov (8|M0)               r18.0<2>:d    r11.0<1;1,0>:d                  
        addc (8|M0)              r11.0<1>:ud   r9.0<1;1,0>:ud    r1.0<0;1,0>:ud   {AccWrEn,Compacted}
// Gather one token's two values for this lane (words or low), one dword per lane.
        send.ugm (8|M0)          r61      r16     null:0  0x0            0x04100580           {A@5,$5} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r13.0<1>:ud   r7.0<1;1,0>:ud    r1.0<0;1,0>:ud   {AccWrEn,Compacted,I@4}
(W)     add (1|M0)               r2.3<1>:d     r99.0<0;1,0>:d    5:w               {Compacted}
        shr (8|M0)               r5.0<1>:ud    r8.0<1;1,0>:ud    30:w              
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$5.src}
        addc (8|M0)              r8.0<1>:ud    r9.0<1;1,0>:ud    r1.2<0;1,0>:ud   {AccWrEn,Compacted}
(W)     sel (1|M0)    (lt)f0.0   r4.1<1>:ud    r2.3<0;1,0>:ud    r99.4<0;1,0>:ud  {I@4}
        mov (8|M0)               r17.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r6.0<1>:ud    r7.0<1;1,0>:ud    r1.2<0;1,0>:ud   {AccWrEn,Compacted}
        shr (8|M0)               r10.0<1>:ud   r3.0<1;1,0>:ud    30:w              
        mov (8|M0)               r3.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r4.1<0;1,0>:d     r99.10<0;1,0>:uw {I@5}
(W)     mach (1|M0)              r9.0<1>:d     r4.1<0;1,0>:d     r99.5<0;1,0>:d  
// Gather one token's two values for this lane (words or low), one dword per lane.
        send.ugm (8|M0)          r69      r20     null:0  0x0            0x04100580           {$6} // wr:2+0, rd:1; load.ugm.d32.a64
        add3 (8|M0)              r14.1<2>:ud   r12.0<1;0>:ud     r5.0<1;0>:ud      r1.1<0>:ud      
        sync.nop                             null                             {Compacted,$6.src}
        add3 (8|M0)              r20.1<2>:ud   r17.0<1;0>:ud     r5.0<1;0>:ud      r1.3<0>:ud       {I@7}
(W)     add (1|M0)               r9.1<1>:d     r9.0<0;1,0>:d     r4.0<0;1,0>:d    {Compacted,I@3}
        mov (8|M0)               r14.0<2>:d    r11.0<1;1,0>:d                  
        add3 (8|M0)              r5.0<1>:d     r9.0<0;0>:d       r4.0<0;0>:d       r98.0<1>:d      
// Gather one token's two values for this lane (words or low), one dword per lane.
        send.ugm (8|M0)          r86      r14     null:0  0x0            0x04100580           {A@2,$3} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r20.0<2>:d    r8.0<1;1,0>:d                   
        add3 (8|M0)              r14.1<2>:ud   r3.0<1;0>:ud      r10.0<1;0>:ud     r1.3<0>:ud       {$3.src}
        shl (8|M0)               r8.0<1>:d     r5.0<1;1,0>:d     2:w               {Compacted,I@3}
        add3 (8|M0)              r3.0<1>:d     r9.1<0;0>:d       r98.0<1;0>:d      8:w              
        mov (8|M0)               r14.0<2>:d    r6.0<1;1,0>:d                   
        addc (8|M0)              r11.0<1>:ud   r8.0<1;1,0>:ud    r1.0<0;1,0>:ud   {AccWrEn,Compacted,I@3}
        shl (8|M0)               r6.0<1>:d     r3.0<1;1,0>:d     2:w               {Compacted,I@3}
// Gather one token's two values for this lane (words or low), one dword per lane.
        send.ugm (8|M0)          r77      r18     null:0  0x0            0x04100580           {$7} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r18.1<2>:ud   r16.0<1;0>:ud     r10.0<1;0>:ud     r1.1<0>:ud       {$7.src}
        mov (8|M0)               r18.0<2>:d    r13.0<1;1,0>:d                  
        addc (8|M0)              r13.0<1>:ud   r6.0<1;1,0>:ud    r1.0<0;1,0>:ud   {AccWrEn,Compacted,I@4}
// Gather one token's two values for this lane (words or low), one dword per lane.
        send.ugm (8|M0)          r62      r14     null:0  0x0            0x04100580           {$8} // wr:2+0, rd:1; load.ugm.d32.a64
(W)     add (1|M0)               r2.3<1>:d     r99.0<0;1,0>:d    6:w               {Compacted}
        shr (8|M0)               r7.0<1>:ud    r5.0<1;1,0>:ud    30:w              
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$8.src}
        addc (8|M0)              r5.0<1>:ud    r8.0<1;1,0>:ud    r1.2<0;1,0>:ud   {AccWrEn,Compacted}
(W)     sel (1|M0)    (lt)f0.0   r4.1<1>:ud    r2.3<0;1,0>:ud    r99.4<0;1,0>:ud  {I@4}
        mov (8|M0)               r15.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r9.0<1>:ud    r6.0<1;1,0>:ud    r1.2<0;1,0>:ud   {AccWrEn,Compacted}
        shr (8|M0)               r10.0<1>:ud   r3.0<1;1,0>:ud    30:w              
        mov (8|M0)               r3.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r4.1<0;1,0>:d     r99.10<0;1,0>:uw {I@5}
(W)     mach (1|M0)              r8.0<1>:d     r4.1<0;1,0>:d     r99.5<0;1,0>:d  
// Gather one token's two values for this lane (words or low), one dword per lane.
        send.ugm (8|M0)          r70      r20     null:0  0x0            0x04100580           {$9} // wr:2+0, rd:1; load.ugm.d32.a64
        add3 (8|M0)              r16.1<2>:ud   r12.0<1;0>:ud     r7.0<1;0>:ud      r1.1<0>:ud      
        sync.nop                             null                             {Compacted,$9.src}
        add3 (8|M0)              r20.1<2>:ud   r15.0<1;0>:ud     r7.0<1;0>:ud      r1.3<0>:ud       {I@7}
(W)     add (1|M0)               r8.1<1>:d     r8.0<0;1,0>:d     r4.0<0;1,0>:d    {Compacted,I@3}
        mov (8|M0)               r16.0<2>:d    r11.0<1;1,0>:d                  
        add3 (8|M0)              r7.0<1>:d     r8.0<0;0>:d       r4.0<0;0>:d       r98.0<1>:d      
// Gather one token's two values for this lane (words or low), one dword per lane.
        send.ugm (8|M0)          r87      r16     null:0  0x0            0x04100580           {A@2,$10} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r20.0<2>:d    r5.0<1;1,0>:d                   
        add3 (8|M0)              r16.1<2>:ud   r3.0<1;0>:ud      r10.0<1;0>:ud     r1.3<0>:ud       {$10.src}
        shl (8|M0)               r5.0<1>:d     r7.0<1;1,0>:d     2:w               {Compacted,I@3}
        add3 (8|M0)              r3.0<1>:d     r8.1<0;0>:d       r98.0<1;0>:d      8:w              
        mov (8|M0)               r16.0<2>:d    r9.0<1;1,0>:d                   
        addc (8|M0)              r11.0<1>:ud   r5.0<1;1,0>:ud    r1.0<0;1,0>:ud   {AccWrEn,Compacted,I@3}
        shl (8|M0)               r9.0<1>:d     r3.0<1;1,0>:d     2:w               {Compacted,I@3}
// Gather one token's two values for this lane (words or low), one dword per lane.
        send.ugm (8|M0)          r78      r18     null:0  0x0            0x04100580           {$11} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r18.1<2>:ud   r14.0<1;0>:ud     r10.0<1;0>:ud     r1.1<0>:ud       {$11.src}
        mov (8|M0)               r18.0<2>:d    r13.0<1;1,0>:d                  
        addc (8|M0)              r13.0<1>:ud   r9.0<1;1,0>:ud    r1.0<0;1,0>:ud   {AccWrEn,Compacted,I@4}
// Gather one token's two values for this lane (words or low), one dword per lane.
        send.ugm (8|M0)          r63      r16     null:0  0x0            0x04100580           {$12} // wr:2+0, rd:1; load.ugm.d32.a64
(W)     add (1|M0)               r2.3<1>:d     r99.0<0;1,0>:d    7:w               {Compacted}
        shr (8|M0)               r6.0<1>:ud    r7.0<1;1,0>:ud    30:w              
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$12.src}
        addc (8|M0)              r7.0<1>:ud    r5.0<1;1,0>:ud    r1.2<0;1,0>:ud   {AccWrEn,Compacted}
(W)     sel (1|M0)    (lt)f0.0   r4.1<1>:ud    r2.3<0;1,0>:ud    r99.4<0;1,0>:ud  {I@4}
        mov (8|M0)               r17.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r8.0<1>:ud    r9.0<1;1,0>:ud    r1.2<0;1,0>:ud   {AccWrEn,Compacted}
        shr (8|M0)               r10.0<1>:ud   r3.0<1;1,0>:ud    30:w              
        mov (8|M0)               r3.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r4.1<0;1,0>:d     r99.10<0;1,0>:uw {I@5}
(W)     mach (1|M0)              r5.0<1>:d     r4.1<0;1,0>:d     r99.5<0;1,0>:d  
// Gather one token's two values for this lane (words or low), one dword per lane.
        send.ugm (8|M0)          r71      r20     null:0  0x0            0x04100580           {$13} // wr:2+0, rd:1; load.ugm.d32.a64
        add3 (8|M0)              r14.1<2>:ud   r12.0<1;0>:ud     r6.0<1;0>:ud      r1.1<0>:ud      
        sync.nop                             null                             {Compacted,$13.src}
        add3 (8|M0)              r20.1<2>:ud   r17.0<1;0>:ud     r6.0<1;0>:ud      r1.3<0>:ud       {I@7}
        add3 (8|M0)              r6.0<1>:d     r5.0<0;0>:d       r4.0<0;0>:d       r98.0<1>:d       {I@3}
        mov (8|M0)               r20.0<2>:d    r7.0<1;1,0>:d                   
        shl (8|M0)               r7.0<1>:d     r6.0<1;1,0>:d     2:w               {Compacted,I@2}
        mov (8|M0)               r14.0<2>:d    r11.0<1;1,0>:d                  
        addc (8|M0)              r11.0<1>:ud   r7.0<1;1,0>:ud    r1.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        shr (8|M0)               r9.0<1>:ud    r6.0<1;1,0>:ud    30:w              
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
// Gather one token's two values for this lane (words or low), one dword per lane.
        send.ugm (8|M0)          r79      r18     null:0  0x0            0x04100580           {$14} // wr:2+0, rd:1; load.ugm.d32.a64
        add3 (8|M0)              r18.1<2>:ud   r16.0<1;0>:ud     r10.0<1;0>:ud     r1.1<0>:ud       {$14.src}
        add3 (8|M0)              r16.1<2>:ud   r12.0<1;0>:ud     r9.0<1;0>:ud      r1.1<0>:ud       {I@2}
        mov (8|M0)               r16.0<2>:d    r11.0<1;1,0>:d                  
(W)     add (1|M0)               r5.1<1>:d     r5.0<0;1,0>:d     r4.0<0;1,0>:d    {Compacted}
// Gather one token's two values for this lane (words or low), one dword per lane.
        send.ugm (8|M0)          r88      r14     null:0  0x0            0x04100580           {$15} // wr:2+0, rd:1; load.ugm.d32.a64
// Gather one token's two values for this lane (words or low), one dword per lane.
        send.ugm (8|M0)          r89      r16     null:0  0x0            0x04100580           {A@2,$0} // wr:2+0, rd:1; load.ugm.d32.a64
        add3 (8|M0)              r14.1<2>:ud   r3.0<1;0>:ud      r10.0<1;0>:ud     r1.3<0>:ud       {$15.src}
        add3 (8|M0)              r3.0<1>:d     r5.1<0;0>:d       r98.0<1;0>:d      8:w               {I@2}
        mov (8|M0)               r14.0<2>:d    r8.0<1;1,0>:d                   
        shl (8|M0)               r8.0<1>:d     r3.0<1;1,0>:d     2:w               {Compacted,I@2}
        mov (8|M0)               r18.0<2>:d    r13.0<1;1,0>:d                  
        addc (8|M0)              r13.0<1>:ud   r8.0<1;1,0>:ud    r1.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        shr (8|M0)               r10.0<1>:ud   r3.0<1;1,0>:ud    30:w              
        mov (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
// Gather one token's two values for this lane (words or low), one dword per lane.
        send.ugm (8|M0)          r64      r14     null:0  0x0            0x04100580           {$1} // wr:2+0, rd:1; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$1.src}
        add3 (8|M0)              r14.1<2>:ud   r4.0<1;0>:ud      r10.0<1;0>:ud     r1.1<0>:ud       {I@1}
        mov (8|M0)               r14.0<2>:d    r13.0<1;1,0>:d                  
// Gather one token's two values for this lane (words or low), one dword per lane.
        send.ugm (8|M0)          r80      r18     null:0  0x0            0x04100580           {$2} // wr:2+0, rd:1; load.ugm.d32.a64
// Gather one token's two values for this lane (words or low), one dword per lane.
        send.ugm (8|M0)          r81      r14     null:0  0x0            0x04100580           {A@1,$4} // wr:2+0, rd:1; load.ugm.d32.a64
        addc (8|M0)              r6.0<1>:ud    r7.0<1;1,0>:ud    r1.2<0;1,0>:ud   {AccWrEn,Compacted}
// Gather one token's two values for this lane (words or low), one dword per lane.
        send.ugm (8|M0)          r72      r20     null:0  0x0            0x04100580           {$5} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$2.src}
        addc (8|M0)              r5.0<1>:ud    r8.0<1;1,0>:ud    r1.2<0;1,0>:ud   {AccWrEn,Compacted}
        sync.nop                             null                             {Compacted,$5.src}
        add3 (8|M0)              r20.1<2>:ud   r18.0<1;0>:ud     r9.0<1;0>:ud      r1.3<0>:ud       {I@2}
        mov (8|M0)               r20.0<2>:d    r6.0<1;1,0>:d                   
        mov (8|M0)               r3.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
// Gather one token's two values for this lane (words or low), one dword per lane.
        send.ugm (8|M0)          r73      r20     null:0  0x0            0x04100580           {A@2,$6} // wr:2+0, rd:1; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$0.src}
        add3 (8|M0)              r16.1<2>:ud   r3.0<1;0>:ud      r10.0<1;0>:ud     r1.3<0>:ud       {I@1}
        mov (8|M0)               r16.0<2>:d    r5.0<1;1,0>:d                   
(W)     mov (8|M0)               r4.0<1>:f     7.826805e-03:f                              
// Gather one token's two values for this lane (words or low), one dword per lane.
        send.ugm (8|M0)          r65      r16     null:0  0x0            0x04100580           {A@1,$3} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r22.0<1>:f    r4.0<0;1,0>:f                    {Compacted,F@1}
        mov (8|M0)               r23.0<1>:d    r4.1<0;1,0>:d                   
        mov (8|M0)               r24.0<1>:d    r4.2<0;1,0>:d                   
        mov (8|M0)               r25.0<1>:d    r4.3<0;1,0>:d                   
        mov (8|M0)               r26.0<1>:d    r4.4<0;1,0>:d                   
        mov (8|M0)               r27.0<1>:d    r4.5<0;1,0>:d                   
        mov (8|M0)               r28.0<1>:d    r4.6<0;1,0>:d                   
        mov (8|M0)               r29.0<1>:d    r4.7<0;1,0>:d                   
        mov (8|M0)               r6.0<1>:f     r4.0<0;1,0>:f                    {Compacted}
        mov (8|M0)               r7.0<1>:d     r4.1<0;1,0>:d                   
        mov (8|M0)               r8.0<1>:d     r4.2<0;1,0>:d                   
        mov (8|M0)               r9.0<1>:d     r4.3<0;1,0>:d                   
        mov (8|M0)               r10.0<1>:d    r4.4<0;1,0>:d                   
        mov (8|M0)               r11.0<1>:d    r4.5<0;1,0>:d                   
        mov (8|M0)               r12.0<1>:d    r4.6<0;1,0>:d                   
        mov (8|M0)               r13.0<1>:d    r4.7<0;1,0>:d                   
        mov (8|M0)               r14.0<1>:f    r4.0<0;1,0>:f                    {Compacted,$4.src}
        mov (8|M0)               r15.0<1>:d    r4.1<0;1,0>:d                   
        mov (8|M0)               r16.0<1>:d    r4.2<0;1,0>:d                    {$3.src}
        mov (8|M0)               r17.0<1>:d    r4.3<0;1,0>:d                   
        mov (8|M0)               r18.0<1>:d    r4.4<0;1,0>:d                   
        mov (8|M0)               r19.0<1>:d    r4.5<0;1,0>:d                   
        mov (8|M0)               r20.0<1>:d    r4.6<0;1,0>:d                    {$6.src}
        mov (8|M0)               r21.0<1>:d    r4.7<0;1,0>:d                   
        sync.nop                             null                             {Compacted,F@3}
        sync.allwr                           ($0,$2,$3,$7,$15)                
// Matrix engine, activation sums: the four A panels by ones, accumulated.
        dpas.8x8 (8|M0)          r30:f         null:f            r22:hf            r82.0:hf         {$10}
        mov (8|M0)               r22.0<1>:f    r4.0<0;1,0>:f                    {Compacted,$10.src}
        mov (8|M0)               r23.0<1>:d    r4.1<0;1,0>:d                   
        mov (8|M0)               r24.0<1>:d    r4.2<0;1,0>:d                   
        mov (8|M0)               r25.0<1>:d    r4.3<0;1,0>:d                   
        mov (8|M0)               r26.0<1>:d    r4.4<0;1,0>:d                   
        mov (8|M0)               r27.0<1>:d    r4.5<0;1,0>:d                   
        mov (8|M0)               r28.0<1>:d    r4.6<0;1,0>:d                   
        mov (8|M0)               r29.0<1>:d    r4.7<0;1,0>:d                   
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r99.1<0;1,0>:ud   0x4:uw             
        sync.nop                             null                             {Compacted,F@3}
        sync.allwr                           ($4,$9,$10,$14)                
        dpas.8x8 (8|M0)          r30:f         r30:f             r6:hf             r74.0:hf         {$11}
        sync.nop                             null                             {Compacted,A@2}
        sync.allwr                           ($1,$5,$6,$11,$12)                
        dpas.8x8 (8|M0)          r30:f         r30:f             r14:hf            r66.0:hf         {$13}
        sync.nop                             null                             {Compacted,A@1}
        sync.allwr                           ($8,$13)                
        dpas.8x8 (8|M0)          r30:f         r30:f             r22:hf            r58.0:hf         {$12}
        mov (8|M0)               r109.0<1>:f   r30.0<1;1,0>:f                   {Compacted,$12.dst}
        mov (8|M0)               r108.0<1>:f   r31.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r107.0<1>:f   r32.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r106.0<1>:f   r33.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r105.0<1>:f   r34.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r104.0<1>:f   r35.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r103.0<1>:f   r36.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r102.0<1>:f   r37.0<1;1,0>:f                   {Compacted}
(f0.1)  goto (8|M0)                          L6048                  L6048                
L5856:
(W)     shl (1|M0)               r2.3<1>:d     r99.1<0;1,0>:d    3:w              
(W)     add (1|M0)               r3.0<1>:d     r2.3<0;1,0>:d     -32:w               {Compacted,I@1}
        sync.nop                             null                             {Compacted,$3.dst}
        shr (8|M0)               acc0.0<1>:ud  r94.0<1;1,0>:ud   r3.0<0;1,0>:d    {I@1}
        shr (8|M0)               acc2.0<1>:ud  r95.0<1;1,0>:ud   r3.0<0;1,0>:d   
        shr (8|M0)               r5.0<1>:ud    acc0.0<1;1,0>:ud  2:w              
        shr (8|M0)               acc0.0<1>:ud  r96.0<1;1,0>:ud   r3.0<0;1,0>:d   
        shr (8|M0)               r6.0<1>:ud    acc2.0<1;1,0>:ud  2:w              
        and (8|M0)               r5.0<1>:d     r5.0<1;1,0>:d     48:w               {Compacted,I@3}
        and (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     48:w               {Compacted,I@2}
        bfn.0xF8 (8|M0)          r117.0<1>:ud  acc0.0<1;0>:ud    r99.2<0;0>:ud     r5.0<1>:ud       {I@2} // s0&s1|s2
        shr (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud  4:w              
        bfn.0xF8 (8|M0)          r116.0<1>:ud  acc0.0<1;0>:ud    r99.2<0;0>:ud     r6.0<1>:ud       {I@3} // s0&s1|s2
        goto (8|M0)                          L6048                  L6136                
L6048:
        join (8|M0)                          L6136                                
L6064:
(W)     shl (1|M0)               r2.3<1>:d     r99.1<0;1,0>:d    3:w              
        sync.nop                             null                             {Compacted,$3.dst}
        shr (8|M0)               r3.0<1>:ud    r94.0<1;1,0>:ud   r2.3<0;1,0>:d    {I@1}
        shr (8|M0)               r4.0<1>:ud    r95.0<1;1,0>:ud   r2.3<0;1,0>:d   
        and (8|M0)               r117.0<1>:d   r3.0<1;1,0>:d     63:w               {Compacted,I@2}
        and (8|M0)               r116.0<1>:d   r4.0<1;1,0>:d     63:w               {Compacted,I@2}
L6136:
        join (8|M0)                          L10928                                
L6152:
        addc (8|M0)              r3.0<1>:ud    r113.0<1;1,0>:ud  0x30:ud              {AccWrEn,Compacted}
(W)     and (1|M0)               r40.0<1>:d    r99.7<0;1,0>:d    96:w               {Compacted}
        add (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud  r112.0<1;1,0>:ud
        addc (8|M0)              r5.0<1>:ud    r3.0<1;1,0>:ud    r40.0<0;1,0>:ud  {AccWrEn,Compacted,I@2}
(W)     shl (1|M0)               r2.3<1>:d     r99.1<0;1,0>:d    2:w              
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
(W)     and (1|M0)               r99.7<1>:d    r2.3<0;1,0>:d     4:w               {I@2}
        add (8|M0)               r8.1<2>:ud    r6.0<1;1,0>:ud    r4.0<1;1,0>:ud   {Compacted,I@2}
        addc (8|M0)              r4.0<1>:ud    r113.0<1;1,0>:ud  0x10:ud              {AccWrEn,Compacted}
        mov (8|M0)               r8.0<2>:d     r5.0<1;1,0>:d                   
        mov (8|M0)               r5.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
// Load the lane's 32 bytes of fifth bits or of nibbles.
        send.ugm (8|M0)          r10      r8      null:0  0x0            0x04804580           {A@2,$15} // wr:2+0, rd:8; load.ugm.d32x8.a64
        sync.nop                             null                             {Compacted,$15.src}
        add (8|M0)               r8.1<2>:ud    r5.0<1;1,0>:ud    r112.0<1;1,0>:ud {Compacted,I@1}
        mov (8|M0)               r8.0<2>:d     r4.0<1;1,0>:d                   
// Load the lane's 32 bytes of fifth bits or of nibbles.
        send.ugm (8|M0)          r24      r8      null:0  0x0            0x04804580           {A@1,$0} // wr:2+0, rd:8; load.ugm.d32x8.a64
        shr (8|M0)               r7.0<1>:ud    r10.0<1;1,0>:ud   r99.7<0;1,0>:d   {$15.dst}
        shr (8|M0)               acc2.0<1>:ud  r11.0<1;1,0>:ud   r99.7<0;1,0>:d  
        shr (8|M0)               r19.0<1>:ud   r12.0<1;1,0>:ud   r99.7<0;1,0>:d  
        shr (8|M0)               r20.0<1>:ud   r13.0<1;1,0>:ud   r99.7<0;1,0>:d  
        shr (8|M0)               r6.0<1>:ud    r24.0<1;1,0>:ud   r99.1<0;1,0>:d   {$0.dst}
        shr (8|M0)               r32.0<1>:ud   r25.0<1;1,0>:ud   r99.1<0;1,0>:d   {F@6}
        shr (8|M0)               r33.0<1>:ud   r26.0<1;1,0>:ud   r99.1<0;1,0>:d   {F@5}
        shr (8|M0)               r34.0<1>:ud   r27.0<1;1,0>:ud   r99.1<0;1,0>:d   {F@4}
        shr (8|M0)               r36.0<1>:ud   r29.0<1;1,0>:ud   r99.1<0;1,0>:d   {F@2}
        shl (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     4:w               {Compacted,I@5}
        shl (8|M0)               r32.0<1>:d    r32.0<1;1,0>:d    4:w               {Compacted,I@5}
        shl (8|M0)               r33.0<1>:d    r33.0<1;1,0>:d    4:w               {Compacted,I@5}
        shr (8|M0)               r10.0<1>:ud   r30.0<1;1,0>:ud   r99.1<0;1,0>:d  
        shr (8|M0)               r11.0<1>:ud   r31.0<1;1,0>:ud   r99.1<0;1,0>:d  
        shl (8|M0)               r34.0<1>:d    r34.0<1;1,0>:d    4:w               {Compacted,I@7}
        shl (8|M0)               r36.0<1>:d    r36.0<1;1,0>:d    4:w               {Compacted,I@7}
        and (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     269488144:d               {I@7}
        and (8|M0)               r32.0<1>:d    r32.0<1;1,0>:d    269488144:d               {I@7}
        and (8|M0)               r33.0<1>:d    r33.0<1;1,0>:d    269488144:d               {I@7}
        shr (8|M0)               acc0.0<1>:ud  r15.0<1;1,0>:ud   r99.7<0;1,0>:d  
        shl (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    4:w               {Compacted,I@7}
        shl (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    4:w               {Compacted,I@7}
        and (8|M0)               r34.0<1>:d    r34.0<1;1,0>:d    269488144:d               {I@7}
        and (8|M0)               r36.0<1>:d    r36.0<1;1,0>:d    269488144:d               {I@7}
        bfn.0xF8 (8|M0)          r6.0<1>:ud    r7.0<1;0>:ud      r99.3<0;0>:ud     r6.0<1>:ud       {I@7} // s0&s1|s2
        bfn.0xF8 (8|M0)          r4.0<1>:ud    acc2.0<1;0>:ud    r99.3<0;0>:ud     r32.0<1>:ud      {I@7} // s0&s1|s2
        bfn.0xF8 (8|M0)          r5.0<1>:ud    r19.0<1;0>:ud     r99.3<0;0>:ud     r33.0<1>:ud      {I@7} // s0&s1|s2
        shr (8|M0)               acc2.0<1>:ud  r16.0<1;1,0>:ud   r99.7<0;1,0>:d  
        shr (8|M0)               r23.0<1>:ud   r17.0<1;1,0>:ud   r99.7<0;1,0>:d  
        and (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    269488144:d               {I@7}
        and (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    269488144:d               {I@7}
        bfn.0xF8 (8|M0)          r8.0<1>:ud    r20.0<1;0>:ud     r99.3<0;0>:ud     r34.0<1>:ud      {I@7} // s0&s1|s2
        bfn.0xF8 (8|M0)          r12.0<1>:ud   acc0.0<1;0>:ud    r99.3<0;0>:ud     r36.0<1>:ud      {I@7} // s0&s1|s2
        mov (8|M0)               r24.0<2>:hf   r6.0<4;1,0>:ub                   {I@7}
        mov (8|M0)               r15.0<4>:ub   r6.1<4;1,0>:ub                  
        mov (8|M0)               r7.0<4>:ub    r6.2<4;1,0>:ub                  
        mov (8|M0)               r17.0<4>:ub   r6.3<4;1,0>:ub                  
        mov (8|M0)               r3.0<4>:ub    r4.1<4;1,0>:ub                   {I@7}
        mov (8|M0)               r6.0<4>:ub    r5.1<4;1,0>:ub                   {A@1}
        shr (8|M0)               r35.0<1>:ud   r28.0<1;1,0>:ud   r99.1<0;1,0>:d  
        shr (8|M0)               acc0.0<1>:ud  r14.0<1;1,0>:ud   r99.7<0;1,0>:d  
        mov (8|M0)               r26.0<2>:hf   r4.0<4;1,0>:ub                  
        bfn.0xF8 (8|M0)          r13.0<1>:ud   acc2.0<1;0>:ud    r99.3<0;0>:ud     r10.0<1>:ud      {I@7} // s0&s1|s2
        mov (8|M0)               r16.0<2>:hf   r15.0<4;1,0>:ub                  {I@7}
        mov (8|M0)               r25.0<2>:hf   r7.0<4;1,0>:ub                   {I@7}
        bfn.0xF8 (8|M0)          r14.0<1>:ud   r23.0<1;0>:ud     r99.3<0;0>:ud     r11.0<1>:ud      // s0&s1|s2
        mov (8|M0)               r10.0<2>:hf   r3.0<4;1,0>:ub                   {A@2}
        mov (8|M0)               r15.0<4>:ub   r4.3<4;1,0>:ub                   {F@3}
        mov (8|M0)               r7.0<2>:hf    r6.0<4;1,0>:ub                  
        mov (8|M0)               r11.0<4>:ub   r4.2<4;1,0>:ub                  
        mov (8|M0)               r3.0<4>:ub    r5.3<4;1,0>:ub                   {F@2}
        mov (8|M0)               r6.0<4>:ub    r8.3<4;1,0>:ub                   {F@1}
        mov (8|M0)               r4.0<4>:ub    r8.1<4;1,0>:ub                  
        shl (8|M0)               r35.0<1>:d    r35.0<1;1,0>:d    4:w               {Compacted}
        mov (8|M0)               r18.0<2>:hf   r17.0<4;1,0>:ub                 
        mov (8|M0)               r28.0<2>:hf   r5.0<4;1,0>:ub                  
        mov (8|M0)               r24.1<2>:uw   r16.0<2;1,0>:uw                 
        mov (8|M0)               r26.1<2>:uw   r10.0<2;1,0>:uw                 
        mov (8|M0)               r27.0<2>:hf   r11.0<4;1,0>:ub                  {I@7}
        mov (8|M0)               r17.0<4>:ub   r5.2<4;1,0>:ub                   {F@3}
        mov (8|M0)               r28.1<2>:uw   r7.0<2;1,0>:uw                   {F@2}
        mov (8|M0)               r16.0<2>:hf   r15.0<4;1,0>:ub                  {I@4}
        mov (8|M0)               r10.0<2>:hf   r3.0<4;1,0>:ub                   {I@3}
        mov (8|M0)               r11.0<2>:hf   r4.0<4;1,0>:ub                  
        mov (8|M0)               r7.0<2>:hf    r6.0<4;1,0>:ub                   {I@1}
        mov (8|M0)               r15.0<4>:ub   r8.2<4;1,0>:ub                   {F@4}
        and (8|M0)               r35.0<1>:d    r35.0<1;1,0>:d    269488144:d              
        mov (8|M0)               r30.0<2>:hf   r8.0<4;1,0>:ub                  
        mov (8|M0)               r25.1<2>:uw   r18.0<2;1,0>:uw                 
        mov (8|M0)               r29.0<2>:hf   r17.0<4;1,0>:ub                 
        mov (8|M0)               r27.1<2>:uw   r16.0<2;1,0>:uw                 
        mov (8|M0)               r31.0<2>:hf   r15.0<4;1,0>:ub                  {I@4}
        mov (8|M0)               r30.1<2>:uw   r11.0<2;1,0>:uw                  {A@3}
        mov (8|M0)               r29.1<2>:uw   r10.0<2;1,0>:uw                  {F@2}
        mov (8|M0)               r31.1<2>:uw   r7.0<2;1,0>:uw                   {F@1}
        bfn.0xF8 (8|M0)          r9.0<1>:ud    acc0.0<1;0>:ud    r99.3<0;0>:ud     r35.0<1>:ud      {I@6} // s0&s1|s2
        sync.nop                             null                             {Compacted,A@1}
// Matrix engine, first column tile: words 0-15, words 16-31, low 0-15, low 16-31, accumulated.
        dpas.8x8 (8|M0)          r32:f         null:f            r24:hf            r82.0:hf         {$1}
        mov (8|M0)               r3.0<4>:ub    r9.1<4;1,0>:ub                  
        mov (8|M0)               r4.0<4>:ub    r9.3<4;1,0>:ub                  
        mov (8|M0)               r6.0<4>:ub    r12.1<4;1,0>:ub                 
        mov (8|M0)               r5.0<2>:hf    r3.0<4;1,0>:ub                   {I@3}
        mov (8|M0)               r11.0<2>:hf   r4.0<4;1,0>:ub                   {I@2}
        mov (8|M0)               r3.0<4>:ub    r12.3<4;1,0>:ub                  {F@2}
        mov (8|M0)               r4.0<4>:ub    r13.1<4;1,0>:ub                  {F@1}
        mov (8|M0)               r8.0<4>:ub    r12.2<4;1,0>:ub                 
        mov (8|M0)               r16.0<2>:hf   r9.0<4;1,0>:ub                  
        mov (8|M0)               r10.0<4>:ub   r9.2<4;1,0>:ub                  
        mov (8|M0)               r7.0<2>:hf    r6.0<4;1,0>:ub                   {I@5}
        mov (8|M0)               r16.1<2>:uw   r5.0<2;1,0>:uw                   {F@2}
        mov (8|M0)               r9.0<2>:hf    r4.0<4;1,0>:ub                   {A@2}
        mov (8|M0)               r6.0<4>:ub    r13.3<4;1,0>:ub                  {F@2}
        mov (8|M0)               r5.0<2>:hf    r3.0<4;1,0>:ub                   {I@2}
        mov (8|M0)               r4.0<4>:ub    r14.3<4;1,0>:ub                  {F@2}
        mov (8|M0)               r3.0<4>:ub    r14.1<4;1,0>:ub                  {F@1}
        mov (8|M0)               r20.0<2>:hf   r13.0<4;1,0>:ub                 
        mov (8|M0)               r18.0<2>:hf   r12.0<4;1,0>:ub                 
        mov (8|M0)               r19.0<2>:hf   r8.0<4;1,0>:ub                  
        mov (8|M0)               r17.0<2>:hf   r10.0<4;1,0>:ub                 
        mov (8|M0)               r20.1<2>:uw   r9.0<2;1,0>:uw                   {F@4}
        mov (8|M0)               r18.1<2>:uw   r7.0<2;1,0>:uw                   {F@3}
        mov (8|M0)               r19.1<2>:uw   r5.0<2;1,0>:uw                   {F@2}
        mov (8|M0)               r8.0<4>:ub    r14.2<4;1,0>:ub                 
        mov (8|M0)               r10.0<4>:ub   r13.2<4;1,0>:ub                  {F@1}
        mov (8|M0)               r9.0<2>:hf    r4.0<4;1,0>:ub                   {A@5}
        mov (8|M0)               r7.0<2>:hf    r6.0<4;1,0>:ub                   {I@4}
        mov (8|M0)               r5.0<2>:hf    r3.0<4;1,0>:ub                   {I@3}
        mov (8|M0)               r22.0<2>:hf   r14.0<4;1,0>:ub                 
        mov (8|M0)               r17.1<2>:uw   r11.0<2;1,0>:uw                 
        mov (8|M0)               r23.0<2>:hf   r8.0<4;1,0>:ub                   {I@3}
        mov (8|M0)               r21.0<2>:hf   r10.0<4;1,0>:ub                  {I@2}
        mov (8|M0)               r22.1<2>:uw   r5.0<2;1,0>:uw                   {A@3}
        mov (8|M0)               r23.1<2>:uw   r9.0<2;1,0>:uw                   {F@2}
        mov (8|M0)               r21.1<2>:uw   r7.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r6.0<1>:f     r117.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,A@1}
        dpas.8x8 (8|M0)          r32:f         r32:f             r16:hf            r74.0:hf         {$1}
        mov (8|M0)               r13.0<1>:f    r116.0<1;1,0>:ud                 {Compacted}
        mul (8|M0)               acc0.0<1>:f   r110.0<1;1,0>:f   r6.0<1;1,0>:f    {Compacted,F@2}
        mul (8|M0)               acc1.0<1>:f   -r111.0<1;1,0>:f  r13.0<1;1,0>:f   {Compacted,F@2}
        dpas.8x8 (8|M0)          r32:f         r32:f             r24:hf            r66.0:hf         {$1}
        dpas.8x8 (8|M0)          r32:f         r32:f             r16:hf            r58.0:hf         {$1}
        mad (8|M0)               acc2.0<1>:f   r42.0<1;0>:f      acc0.0<1;0>:f     r32.0<1>:f       {Compacted,$1.dst}
        mad (8|M0)               acc3.0<1>:f   r43.0<1;0>:f      acc0.0<1;0>:f     r33.0<1>:f       {Compacted}
        mad (8|M0)               r8.0<1>:f     r44.0<1;0>:f      acc0.0<1;0>:f     r34.0<1>:f       {Compacted}
        mad (8|M0)               r10.0<1>:f    r45.0<1;0>:f      acc0.0<1;0>:f     r35.0<1>:f       {Compacted}
        mad (8|M0)               r4.0<1>:f     r46.0<1;0>:f      acc0.0<1;0>:f     r36.0<1>:f       {Compacted}
        mad (8|M0)               r9.0<1>:f     r47.0<1;0>:f      acc0.0<1;0>:f     r37.0<1>:f       {Compacted}
        mad (8|M0)               r11.0<1>:f    r48.0<1;0>:f      acc0.0<1;0>:f     r38.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r49.0<1;0>:f      acc0.0<1;0>:f     r39.0<1>:f       {Compacted}
        mad (8|M0)               r42.0<1>:f    acc2.0<1;0>:f     acc1.0<1;0>:f     r109.0<1>:f     
        mad (8|M0)               r43.0<1>:f    acc3.0<1;0>:f     acc1.0<1;0>:f     r108.0<1>:f     
        mad (8|M0)               r44.0<1>:f    r8.0<1;0>:f       acc1.0<1;0>:f     r107.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r45.0<1>:f    r10.0<1;0>:f      acc1.0<1;0>:f     r106.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r46.0<1>:f    r4.0<1;0>:f       acc1.0<1;0>:f     r105.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r47.0<1>:f    r9.0<1;0>:f       acc1.0<1;0>:f     r104.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r48.0<1>:f    r11.0<1;0>:f      acc1.0<1;0>:f     r103.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r49.0<1>:f    acc0.0<1;0>:f     acc1.0<1;0>:f     r102.0<1>:f     
(~f1.0) goto (8|M0)                          L10856                  L10856                
L8344:
(f0.1)  goto (8|M0)                          L8544                  L8544                
L8360:
(W)     shl (1|M0)               r2.3<1>:d     r99.1<0;1,0>:d    3:w              
(W)     add (1|M0)               r3.0<1>:d     r2.3<0;1,0>:d     -32:w               {Compacted,I@1}
        shr (8|M0)               acc0.0<1>:ud  r90.0<1;1,0>:ud   r3.0<0;1,0>:d    {A@1}
        shr (8|M0)               acc2.0<1>:ud  r91.0<1;1,0>:ud   r3.0<0;1,0>:d   
        shr (8|M0)               r5.0<1>:ud    acc0.0<1;1,0>:ud  2:w              
        shr (8|M0)               acc0.0<1>:ud  r92.0<1;1,0>:ud   r3.0<0;1,0>:d   
        shr (8|M0)               r6.0<1>:ud    acc2.0<1;1,0>:ud  2:w              
        and (8|M0)               r5.0<1>:d     r5.0<1;1,0>:d     48:w               {Compacted,I@3}
        and (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     48:w               {Compacted,I@2}
        bfn.0xF8 (8|M0)          r101.0<1>:ud  acc0.0<1;0>:ud    r99.2<0;0>:ud     r5.0<1>:ud       {I@2} // s0&s1|s2
        shr (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud  4:w              
        bfn.0xF8 (8|M0)          r100.0<1>:ud  acc0.0<1;0>:ud    r99.2<0;0>:ud     r6.0<1>:ud       {I@3} // s0&s1|s2
        goto (8|M0)                          L8544                  L8624                
L8544:
        join (8|M0)                          L8624                                
L8560:
(W)     shl (1|M0)               r2.3<1>:d     r99.1<0;1,0>:d    3:w              
        shr (8|M0)               r3.0<1>:ud    r90.0<1;1,0>:ud   r2.3<0;1,0>:d    {I@1}
        shr (8|M0)               r4.0<1>:ud    r91.0<1;1,0>:ud   r2.3<0;1,0>:d   
        and (8|M0)               r101.0<1>:d   r3.0<1;1,0>:d     63:w               {Compacted,I@2}
        and (8|M0)               r100.0<1>:d   r4.0<1;1,0>:d     63:w               {Compacted,I@2}
L8624:
        join (8|M0)                          L10856                                
L8640:
        add (8|M0)               r3.0<1>:d     r118.1<0;1,0>:d   r98.0<1;1,0>:d   {Compacted}
        mul (8|M0)               acc0.0<1>:ud  r3.0<1;1,0>:ud    r99.12<0;1,0>:uw {I@1}
        mach (8|M0)              r5.0<1>:ud    r3.0<1;1,0>:ud    r99.6<0;1,0>:ud  {AccWrEn,Compacted}
        mov (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r6.0<1>:ud    r4.0<1;1,0>:ud    r118.4<0;1,0>:ud {AccWrEn,Compacted,I@1}
        add3 (8|M0)              r7.0<1>:ud    acc0.0<1;0>:ud    r5.0<1;0>:ud      r118.3<0>:ud    
        addc (8|M0)              r8.0<1>:ud    r6.0<1;1,0>:ud    r118.2<0;1,0>:ud {AccWrEn,Compacted,I@2}
        add (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud  r7.0<1;1,0>:ud   {I@2}
        addc (8|M0)              r10.0<1>:ud   r8.0<1;1,0>:ud    0x30:ud              {AccWrEn,Compacted,I@2}
        add (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud  r9.0<1;1,0>:ud   {I@2}
        addc (8|M0)              r12.0<1>:ud   r10.0<1;1,0>:ud   r40.0<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        mov (8|M0)               r13.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r26.0<1>:ud   r8.0<1;1,0>:ud    0x10:ud              {AccWrEn,Compacted}
        add (8|M0)               r14.1<2>:ud   r13.0<1;1,0>:ud   r11.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M0)               r27.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r14.0<2>:d    r12.0<1;1,0>:d                  
        add (8|M0)               r28.1<2>:ud   r27.0<1;1,0>:ud   r9.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r28.0<2>:d    r26.0<1;1,0>:d                  
// Load the lane's 32 bytes of fifth bits or of nibbles.
        send.ugm (8|M0)          r16      r14     null:0  0x0            0x04804580           {A@3,$2} // wr:2+0, rd:8; load.ugm.d32x8.a64
// Load the lane's 32 bytes of fifth bits or of nibbles.
        send.ugm (8|M0)          r30      r28     null:0  0x0            0x04804580           {A@1,$4} // wr:2+0, rd:8; load.ugm.d32x8.a64
        shr (8|M0)               r3.0<1>:ud    r16.0<1;1,0>:ud   r99.7<0;1,0>:d   {$2.dst}
        shr (8|M0)               r11.0<1>:ud   r30.0<1;1,0>:ud   r99.1<0;1,0>:d   {$4.dst}
        shr (8|M0)               r12.0<1>:ud   r31.0<1;1,0>:ud   r99.1<0;1,0>:d  
        shr (8|M0)               r13.0<1>:ud   r32.0<1;1,0>:ud   r99.1<0;1,0>:d  
        shl (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    4:w               {Compacted,I@3}
        shr (8|M0)               r14.0<1>:ud   r33.0<1;1,0>:ud   r99.1<0;1,0>:d  
        shr (8|M0)               r15.0<1>:ud   r34.0<1;1,0>:ud   r99.1<0;1,0>:d  
        shr (8|M0)               r8.0<1>:ud    r37.0<1;1,0>:ud   r99.1<0;1,0>:d  
        shl (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    4:w               {Compacted,I@6}
        shl (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    4:w               {Compacted,I@6}
        and (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    269488144:d               {I@6}
        shr (8|M0)               r24.0<1>:ud   r17.0<1;1,0>:ud   r99.7<0;1,0>:d  
        shr (8|M0)               r4.0<1>:ud    r18.0<1;1,0>:ud   r99.7<0;1,0>:d  
        shr (8|M0)               r38.0<1>:ud   r35.0<1;1,0>:ud   r99.1<0;1,0>:d  
        shl (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    4:w               {Compacted,I@7}
        shl (8|M0)               r15.0<1>:d    r15.0<1;1,0>:d    4:w               {Compacted,I@7}
        shl (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     4:w               {Compacted,I@7}
        and (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    269488144:d               {I@7}
        and (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    269488144:d               {I@7}
        bfn.0xF8 (8|M0)          r11.0<1>:ud   r3.0<1;0>:ud      r99.3<0;0>:ud     r11.0<1>:ud      {I@7} // s0&s1|s2
        shr (8|M0)               acc2.0<1>:ud  r19.0<1;1,0>:ud   r99.7<0;1,0>:d  
        shr (8|M0)               acc0.0<1>:ud  r20.0<1;1,0>:ud   r99.7<0;1,0>:d  
        shr (8|M0)               r10.0<1>:ud   r23.0<1;1,0>:ud   r99.7<0;1,0>:d  
        shl (8|M0)               r38.0<1>:d    r38.0<1;1,0>:d    4:w               {Compacted,I@7}
        and (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    269488144:d               {I@7}
        and (8|M0)               r15.0<1>:d    r15.0<1;1,0>:d    269488144:d               {I@7}
        and (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     269488144:d               {I@7}
        bfn.0xF8 (8|M0)          r9.0<1>:ud    r24.0<1;0>:ud     r99.3<0;0>:ud     r12.0<1>:ud      {I@7} // s0&s1|s2
        bfn.0xF8 (8|M0)          r17.0<1>:ud   r4.0<1;0>:ud      r99.3<0;0>:ud     r13.0<1>:ud      {I@7} // s0&s1|s2
        mov (8|M0)               r3.0<4>:ub    r11.2<4;1,0>:ub                  {I@7}
        shr (8|M0)               r7.0<1>:ud    r21.0<1;1,0>:ud   r99.7<0;1,0>:d  
        shr (8|M0)               r25.0<1>:ud   r22.0<1;1,0>:ud   r99.7<0;1,0>:d  
        and (8|M0)               r38.0<1>:d    r38.0<1;1,0>:d    269488144:d               {I@7}
        bfn.0xF8 (8|M0)          r18.0<1>:ud   acc2.0<1;0>:ud    r99.3<0;0>:ud     r14.0<1>:ud      {I@7} // s0&s1|s2
        bfn.0xF8 (8|M0)          r19.0<1>:ud   acc0.0<1;0>:ud    r99.3<0;0>:ud     r15.0<1>:ud      {I@7} // s0&s1|s2
        mov (8|M0)               r4.0<4>:ub    r11.3<4;1,0>:ub                 
        mov (8|M0)               r27.0<2>:hf   r3.0<4;1,0>:ub                   {I@7}
        bfn.0xF8 (8|M0)          r22.0<1>:ud   r10.0<1;0>:ud     r99.3<0;0>:ud     r8.0<1>:ud       // s0&s1|s2
        mov (8|M0)               r6.0<4>:ub    r9.1<4;1,0>:ub                  
        mov (8|M0)               r3.0<4>:ub    r17.1<4;1,0>:ub                  {F@1}
        mov (8|M0)               r8.0<4>:ub    r9.2<4;1,0>:ub                  
        shr (8|M0)               r16.0<1>:ud   r36.0<1;1,0>:ud   r99.1<0;1,0>:d  
        mov (8|M0)               r23.0<4>:ub   r11.1<4;1,0>:ub                 
        bfn.0xF8 (8|M0)          r20.0<1>:ud   r7.0<1;0>:ud      r99.3<0;0>:ud     r38.0<1>:ud      {I@7} // s0&s1|s2
        mov (8|M0)               r5.0<2>:hf    r4.0<4;1,0>:ub                   {I@7}
        mov (8|M0)               r10.0<4>:ub   r9.3<4;1,0>:ub                  
        mov (8|M0)               r29.0<2>:hf   r8.0<4;1,0>:ub                   {I@5}
        mov (8|M0)               r7.0<2>:hf    r6.0<4;1,0>:ub                   {I@2}
        mov (8|M0)               r4.0<2>:hf    r3.0<4;1,0>:ub                  
        mov (8|M0)               r8.0<4>:ub    r18.1<4;1,0>:ub                  {F@3}
        mov (8|M0)               r6.0<4>:ub    r17.3<4;1,0>:ub                  {F@2}
        mov (8|M0)               r3.0<4>:ub    r18.3<4;1,0>:ub                  {F@1}
        mov (8|M0)               r28.0<2>:hf   r9.0<4;1,0>:ub                  
        mov (8|M0)               r30.0<2>:hf   r17.0<4;1,0>:ub                 
        shl (8|M0)               r16.0<1>:d    r16.0<1;1,0>:d    4:w               {Compacted}
        mov (8|M0)               r34.0<2>:hf   r23.0<4;1,0>:ub                 
        mov (8|M0)               r27.1<2>:uw   r5.0<2;1,0>:uw                  
        mov (8|M0)               r12.0<2>:hf   r10.0<4;1,0>:ub                  {I@6}
        mov (8|M0)               r28.1<2>:uw   r7.0<2;1,0>:uw                   {F@4}
        mov (8|M0)               r9.0<2>:hf    r8.0<4;1,0>:ub                   {I@6}
        mov (8|M0)               r30.1<2>:uw   r4.0<2;1,0>:uw                   {F@4}
        mov (8|M0)               r5.0<4>:ub    r17.2<4;1,0>:ub                 
        mov (8|M0)               r10.0<4>:ub   r18.2<4;1,0>:ub                  {F@2}
        mov (8|M0)               r7.0<2>:hf    r6.0<4;1,0>:ub                   {A@4}
        mov (8|M0)               r4.0<2>:hf    r3.0<4;1,0>:ub                   {I@3}
        mov (8|M0)               r26.0<2>:hf   r11.0<4;1,0>:ub                 
        mov (8|M0)               r32.0<2>:hf   r18.0<4;1,0>:ub                 
        and (8|M0)               r16.0<1>:d    r16.0<1;1,0>:d    269488144:d              
        mov (8|M0)               r29.1<2>:uw   r12.0<2;1,0>:uw                 
        mov (8|M0)               r31.0<2>:hf   r5.0<4;1,0>:ub                   {I@4}
        mov (8|M0)               r33.0<2>:hf   r10.0<4;1,0>:ub                  {I@3}
        mov (8|M0)               r26.1<2>:uw   r34.0<2;1,0>:uw                  {F@4}
        mov (8|M0)               r32.1<2>:uw   r9.0<2;1,0>:uw                   {F@3}
        mov (8|M0)               r31.1<2>:uw   r7.0<2;1,0>:uw                   {F@2}
        mov (8|M0)               r33.1<2>:uw   r4.0<2;1,0>:uw                   {F@1}
        bfn.0xF8 (8|M0)          r21.0<1>:ud   r25.0<1;0>:ud     r99.3<0;0>:ud     r16.0<1>:ud      {I@6} // s0&s1|s2
        sync.nop                             null                             {Compacted,A@1}
// Matrix engine, second column tile: the same four products.
        dpas.8x8 (8|M0)          r11:f         null:f            r26:hf            r82.0:hf         {$5}
        mov (8|M0)               r5.0<4>:ub    r19.1<4;1,0>:ub                 
        mov (8|M0)               r7.0<4>:ub    r19.2<4;1,0>:ub                 
        mov (8|M0)               r8.0<4>:ub    r19.3<4;1,0>:ub                 
        mov (8|M0)               r3.0<4>:ub    r20.1<4;1,0>:ub                 
        mov (8|M0)               r6.0<2>:hf    r5.0<4;1,0>:ub                   {I@4}
        mov (8|M0)               r35.0<2>:hf   r7.0<4;1,0>:ub                   {I@3}
        mov (8|M0)               r5.0<4>:ub    r20.3<4;1,0>:ub                  {F@2}
        mov (8|M0)               r7.0<4>:ub    r21.1<4;1,0>:ub                  {F@1}
        mov (8|M0)               r10.0<4>:ub   r20.2<4;1,0>:ub                 
        mov (8|M0)               r34.0<2>:hf   r19.0<4;1,0>:ub                 
        mov (8|M0)               r9.0<2>:hf    r8.0<4;1,0>:ub                   {I@5}
        mov (8|M0)               r4.0<2>:hf    r3.0<4;1,0>:ub                   {I@4}
        mov (8|M0)               r34.1<2>:uw   r6.0<2;1,0>:uw                   {F@3}
        mov (8|M0)               r8.0<2>:hf    r7.0<4;1,0>:ub                   {I@3}
        mov (8|M0)               r3.0<4>:ub    r21.3<4;1,0>:ub                  {F@2}
        mov (8|M0)               r6.0<2>:hf    r5.0<4;1,0>:ub                   {I@2}
        mov (8|M0)               r7.0<4>:ub    r22.3<4;1,0>:ub                  {F@2}
        mov (8|M0)               r5.0<4>:ub    r22.1<4;1,0>:ub                  {F@1}
        mov (8|M0)               r36.0<2>:hf   r20.0<4;1,0>:ub                 
        mov (8|M0)               r38.0<2>:hf   r21.0<4;1,0>:ub                 
        mov (8|M0)               r37.0<2>:hf   r10.0<4;1,0>:ub                 
        mov (8|M0)               r35.1<2>:uw   r9.0<2;1,0>:uw                  
        mov (8|M0)               r36.1<2>:uw   r4.0<2;1,0>:uw                   {F@3}
        mov (8|M0)               r38.1<2>:uw   r8.0<2;1,0>:uw                   {F@2}
        mov (8|M0)               r37.1<2>:uw   r6.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r10.0<4>:ub   r22.2<4;1,0>:ub                 
        mov (8|M0)               r9.0<4>:ub    r21.2<4;1,0>:ub                 
        mov (8|M0)               r4.0<2>:hf    r3.0<4;1,0>:ub                   {A@5}
        mov (8|M0)               r8.0<2>:hf    r7.0<4;1,0>:ub                   {I@4}
        mov (8|M0)               r6.0<2>:hf    r5.0<4;1,0>:ub                   {I@3}
        mov (8|M0)               r40.0<2>:hf   r22.0<4;1,0>:ub                 
        mov (8|M0)               r41.0<2>:hf   r10.0<4;1,0>:ub                  {I@2}
        mov (8|M0)               r39.0<2>:hf   r9.0<4;1,0>:ub                   {I@1}
        mov (8|M0)               r40.1<2>:uw   r6.0<2;1,0>:uw                   {A@3}
        mov (8|M0)               r41.1<2>:uw   r8.0<2;1,0>:uw                   {F@2}
        mov (8|M0)               r39.1<2>:uw   r4.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r3.0<1>:f     r101.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,I@1}
        dpas.8x8 (8|M0)          r11:f         r11:f             r34:hf            r74.0:hf         {$5}
        mov (8|M0)               r21.0<1>:f    r100.0<1;1,0>:ud                 {Compacted}
        mul (8|M0)               acc0.0<1>:f   r115.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,F@2}
        mul (8|M0)               acc1.0<1>:f   -r114.0<1;1,0>:f  r21.0<1;1,0>:f   {Compacted,F@2}
        dpas.8x8 (8|M0)          r11:f         r11:f             r26:hf            r66.0:hf         {$5}
        dpas.8x8 (8|M0)          r11:f         r11:f             r34:hf            r58.0:hf         {$5}
        mad (8|M0)               acc2.0<1>:f   r50.0<1;0>:f      acc0.0<1;0>:f     r11.0<1>:f       {Compacted,$5.dst}
        mad (8|M0)               acc3.0<1>:f   r51.0<1;0>:f      acc0.0<1;0>:f     r12.0<1>:f       {Compacted}
        mad (8|M0)               r9.0<1>:f     r52.0<1;0>:f      acc0.0<1;0>:f     r13.0<1>:f       {Compacted}
        mad (8|M0)               r10.0<1>:f    r53.0<1;0>:f      acc0.0<1;0>:f     r14.0<1>:f       {Compacted}
        mad (8|M0)               r7.0<1>:f     r54.0<1;0>:f      acc0.0<1;0>:f     r15.0<1>:f       {Compacted}
        mad (8|M0)               r8.0<1>:f     r55.0<1;0>:f      acc0.0<1;0>:f     r16.0<1>:f       {Compacted}
        mad (8|M0)               r19.0<1>:f    r56.0<1;0>:f      acc0.0<1;0>:f     r17.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r57.0<1;0>:f      acc0.0<1;0>:f     r18.0<1>:f       {Compacted}
        mad (8|M0)               r50.0<1>:f    acc2.0<1;0>:f     acc1.0<1;0>:f     r109.0<1>:f     
        mad (8|M0)               r51.0<1>:f    acc3.0<1;0>:f     acc1.0<1;0>:f     r108.0<1>:f     
        mad (8|M0)               r52.0<1>:f    r9.0<1;0>:f       acc1.0<1;0>:f     r107.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r53.0<1>:f    r10.0<1;0>:f      acc1.0<1;0>:f     r106.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r54.0<1>:f    r7.0<1;0>:f       acc1.0<1;0>:f     r105.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r55.0<1>:f    r8.0<1;0>:f       acc1.0<1;0>:f     r104.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r56.0<1>:f    r19.0<1;0>:f      acc1.0<1;0>:f     r103.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r57.0<1>:f    acc0.0<1;0>:f     acc1.0<1;0>:f     r102.0<1>:f     
L10856:
        join (8|M0)                          L10928                                
L10872:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r99.1<0;1,0>:ud   0x7:uw             
(~f1.1) goto (8|M0)                          L10928                  L10928                
L10904:
(W)     add (1|M0)               r99.1<1>:d    r99.1<0;1,0>:d    1:w               {Compacted}
// Next sub-block.
(W)     jmpi                                 L1792                                
L10928:
        join (8|M0)                          L10984                                
L10944:
(W)     add (1|M0)               r118.0<1>:d   r118.0<0;1,0>:d   1:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r118.0<0;1,0>:ud  r118.7<0;1,0>:ud {I@1}
// Next block.
(f1.0)  goto.b (8|M0)                        L10984                  L992                
L10984:
        join (8|M0)                          L12000                                
L11000:
(W)     mul (1|M0)               r2.3<1>:d     r119.0<0;1,0>:d   256:w               {Compacted}
        shl (8|M0)               r3.0<1>:d     r98.0<1;1,0>:d    5:w               {Compacted}
        add (8|M0)               r122.0<1>:d   r118.5<0;1,0>:d   r98.0<1;1,0>:d   {Compacted}
        add (8|M0)               r3.0<1>:d     r2.3<0;1,0>:d     r3.0<1;1,0>:d    {Compacted,I@2}
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r122.0<1;1,0>:ud  r2.2<0;1,0>:ud   {I@2}
        addc (8|M0)              r120.0<1>:ud  r2.4<0;1,0>:ud    r3.0<1;1,0>:ud   {AccWrEn,Compacted,A@1}
        add (8|M0)               r119.0<1>:ud  acc0.0<1;1,0>:ud  r2.5<0;1,0>:ud  
        mov (8|M0)               r124.0<2>:d   r120.0<1;1,0>:d                  {I@2}
        mov (8|M0)               r124.1<2>:d   r119.0<1;1,0>:d                  {I@2}
(~f0.1) goto (8|M0)                          L11520                  L11520                
L11120:
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r2.0<0;1,0>:d     r99.0<0;1,0>:d  
// Store eight tokens' sums at once when all are live and contiguous.
        send.ugm (8|M0)          null     r124    r42:8   0x0            0x040E4584           {A@3,$6} // wr:2+8, rd:0; store.ugm.d32x8.a64.wb.wb
(f0.0)  goto (8|M0)                          L11520                  L11520                
L11168:
(W)     mov (1|M0)               r99.1<1>:d    0:w                              
L11184:
(W)     add (1|M0)               r2.3<1>:d     r99.0<0;1,0>:d    r99.1<0;1,0>:d   {I@1}
(W)     shl (1|M0)               r5.0<1>:d     r99.1<0;1,0>:d    2:w               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     shr (1|M0)               r5.1<1>:ud    r99.1<0;1,0>:ud   30:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r6.0<1>:ud    r120.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@5}
(W)     add (1|M0)               r99.1<1>:d    r99.1<0;1,0>:d    1:w               {Compacted}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r11.0<1>:ud   r3.0<0;1,0>:ud    r122.0<1;1,0>:ud {AccWrEn,Compacted,I@4}
        add3 (8|M0)              r8.1<2>:ud    r7.0<1;0>:ud      r119.0<1;0>:ud    r5.1<0>:ud       {I@2}
        mov (8|M0)               r8.0<2>:d     r6.0<1;1,0>:d                   
        add (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud  r4.0<0;1,0>:ud  
// Otherwise reload the spilled-to-array value of one token.
        send.ugm (8|M0)          r10      r8      null:0  0x0            0x04180580           {A@2,$8} // wr:2+0, rd:1; load.ugm.d32.a64.ca.ca
        shl (8|M0)               r13.0<1>:d    r11.0<1;1,0>:d    2:w               {Compacted}
        shl (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    2:w               {Compacted,I@2}
        shr (8|M0)               r11.0<1>:ud   r11.0<1;1,0>:ud   30:w              
        sync.nop                             null                             {Compacted,$3.src}
        addc (8|M0)              r14.0<1>:ud   r13.0<1;1,0>:ud   r1.6<0;1,0>:ud   {AccWrEn,Compacted,I@3}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r99.1<0;1,0>:ud   r118.6<0;1,0>:ud
        or (8|M0)                r12.0<1>:d    r12.0<1;1,0>:d    r11.0<1;1,0>:d   {Compacted,I@3}
        mov (8|M0)               r15.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$7.src}
        add3 (8|M0)              r16.1<2>:ud   r15.0<1;0>:ud     r12.0<1;0>:ud     r1.7<0>:ud       {I@1}
        mov (8|M0)               r16.0<2>:d    r14.0<1;1,0>:d                  
        sync.nop                             null                             {Compacted,$8.dst}
// Store it at y[token * n + row].
        send.ugm (8|M0)          null     r16     r10:1   0x0            0x04000584           {A@1,$7} // wr:2+1, rd:0; store.ugm.d32.a64
(f1.1)  goto.b (8|M0)                        L11520                  L11184                
L11520:
        join (8|M0)                          L12000                                
L11536:
(W)     or (1|M0)                r2.3<1>:d     r118.5<0;1,0>:d   8:w              
        add (8|M0)               r121.0<1>:d   r2.3<0;1,0>:d     r98.0<1;1,0>:d   {Compacted,I@1}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r121.0<1;1,0>:ud  r2.2<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L12000                  L12000                
L11592:
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r2.0<0;1,0>:d     r99.0<0;1,0>:d  
// Store eight tokens' sums at once when all are live and contiguous.
        send.ugm (8|M0)          null     r124    r50:8   0x0            0x040E4584           {$9} // wr:2+8, rd:0; store.ugm.d32x8.a64.wb.wb
(f0.1)  goto (8|M0)                          L12000                  L12000                
L11640:
(W)     mov (1|M0)               r99.1<1>:d    0:w                              
L11656:
(W)     add (1|M0)               r2.3<1>:d     r99.0<0;1,0>:d    r99.1<0;1,0>:d   {I@1}
(W)     shl (1|M0)               r5.0<1>:d     r99.1<0;1,0>:d    2:w               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     shr (1|M0)               r5.1<1>:ud    r99.1<0;1,0>:ud   30:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r6.0<1>:ud    r120.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@5}
(W)     add (1|M0)               r99.1<1>:d    r99.1<0;1,0>:d    1:w               {Compacted}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r11.0<1>:ud   r3.0<0;1,0>:ud    r121.0<1;1,0>:ud {AccWrEn,Compacted,I@4}
        add3 (8|M0)              r8.1<2>:ud    r7.0<1;0>:ud      r119.0<1;0>:ud    r5.1<0>:ud       {I@2}
        mov (8|M0)               r8.0<2>:d     r6.0<1;1,0>:d                   
        add (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud  r4.0<0;1,0>:ud  
// Otherwise reload the spilled-to-array value of one token.
        send.ugm (8|M0)          r10      r8      null:0  0x0            0x04180580           {A@2,$11} // wr:2+0, rd:1; load.ugm.d32.a64.ca.ca
        shl (8|M0)               r13.0<1>:d    r11.0<1;1,0>:d    2:w               {Compacted}
        shl (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    2:w               {Compacted,I@2}
        shr (8|M0)               r11.0<1>:ud   r11.0<1;1,0>:ud   30:w              
        sync.nop                             null                             {Compacted,$3.src}
        addc (8|M0)              r14.0<1>:ud   r13.0<1;1,0>:ud   r1.6<0;1,0>:ud   {AccWrEn,Compacted,I@3}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r99.1<0;1,0>:ud   r118.6<0;1,0>:ud
        or (8|M0)                r12.0<1>:d    r12.0<1;1,0>:d    r11.0<1;1,0>:d   {Compacted,I@3}
        mov (8|M0)               r15.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.allrd                           ($7,$10)                
        add3 (8|M0)              r16.1<2>:ud   r15.0<1;0>:ud     r12.0<1;0>:ud     r1.7<0>:ud       {I@1}
        mov (8|M0)               r16.0<2>:d    r14.0<1;1,0>:d                  
        sync.nop                             null                             {Compacted,$11.dst}
// Store it at y[token * n + row].
        send.ugm (8|M0)          null     r16     r10:1   0x0            0x04000584           {A@1,$10} // wr:2+1, rd:0; store.ugm.d32.a64
(f0.0)  goto.b (8|M0)                        L12000                  L11656                
L12000:
        join (8|M0)                          L12016                                
L12016:
(W)     mov (8|M0)               r127.0<1>:f   r97.0<1;1,0>:f                   {Compacted}
// End of thread.
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L12040:
(W)     mov (16|M0)              null<1>:ud    0xDE3742AF:ud                             
(W)     mov (16|M0)              null<1>:ud    0x55A157F5:ud                             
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
