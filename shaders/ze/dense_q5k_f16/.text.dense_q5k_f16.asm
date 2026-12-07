// dense_q5k_f16(words, weights, y, m, k, n, add): a batch's Q5_K projection on FP16 activations. SIMD8;
// eight tokens and 16 rows per thread, one 32-value sub-block per inner step. add: accumulate into y.
// Baseline dense_q5k_f16.cl. r51-r58 and r43-r50 the two A panels; B operands ones, then q as FP16.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
// Load the arguments.
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r67.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     shl (1|M0)               r2.3<1>:d     r67.6<0;1,0>:d    7:w               {A@1}
(W)     shl (1|M0)               r2.2<1>:d     r67.8<0;1,0>:ub   4:w              
(W)     shl (1|M0)               r107.3<1>:d   r67.1<0;1,0>:d    3:w              
(W)     add (1|M0)               r111.3<1>:d   r2.3<0;1,0>:d     r2.2<0;1,0>:d    {I@2}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r111.3<0;1,0>:ud  r2.0<0;1,0>:ud   {I@1}
(W&f1.0) cmp (8|M0)   (lt)f1.0   null<1>:ud    r107.3<0;1,0>:ud  r1.6<0;1,0>:ud  
(~f1.0) goto (8|M0)                          L15656                  L15656                
L224:
(W)     shr (1|M0)               r107.7<1>:ud  r1.7<0;1,0>:ud    8:w              
        mov (8|M0)               r3.0<1>:w     0x76543210:v                              
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r107.7<0;1,0>:d   0:w               {I@2}
        mov (8|M0)               r106.0<1>:d   r3.0<1;1,0>:w                    {I@2}
(W)     add (1|M0)               r107.6<1>:d   r1.6<0;1,0>:d     -r107.3<0;1,0>:d
        add (8|M0)               r108.0<1>:d   r111.3<0;1,0>:d   r106.0<1;1,0>:d  {Compacted,I@2}
(~f0.1) goto (8|M0)                          L536                  L536                
L328:
        mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r4.0<1>:ud    0x0:ud                             
        mov (8|M0)               r5.0<1>:ud    0x0:ud                             
        mov (8|M0)               r6.0<1>:ud    0x0:ud                             
        mov (8|M0)               r7.0<1>:ud    0x0:ud                             
        mov (8|M0)               r8.0<1>:ud    0x0:ud                             
        mov (8|M0)               r9.0<1>:ud    0x0:ud                             
        mov (8|M0)               r10.0<1>:ud   0x0:ud                             
        mov (8|M0)               r83.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r84.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r85.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r86.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r87.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r90.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r91.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r92.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L536                  L9424                
L536:
        join (8|M0)                          L9424                                
L552:
(W)     sel (1|M0)    (lt)f0.0   r2.2<1>:ud    r107.6<0;1,0>:ud  0x8:uw             
(W)     shr (1|M0)               r2.3<1>:ud    r1.7<0;1,0>:ud    1:w              
(W)     add (1|M0)               r2.4<1>:d     r2.2<0;1,0>:d     -1:w               {I@2}
(W)     mul (1|M0)               acc0.0<1>:d   r107.3<0;1,0>:d   r2.6<0;1,0>:uw   {I@2}
(W)     cmp (1|M0)    (ne)f1.0   r2.2<1>:d     r2.4<0;1,0>:d     0:w               {I@2}
(W)     mach (1|M0)              r118.0<1>:d   r107.3<0;1,0>:d   r2.3<0;1,0>:d   
(W)     mov (1|M0)               r111.2<1>:f   r1.2<0;1,0>:f                   
(W)     mov (1|M0)               r111.1<1>:d   r1.3<0;1,0>:d                   
(W)     mov (1|M0)               r2.2<1>:d     -r2.2<0;1,0>:d                   {I@3}
(W)     mov (1|M0)               r2.5<1>:d     r1.0<0;1,0>:d                   
(W)     or (1|M0)                r2.2<1>:d     r2.2<0;1,0>:d     r107.3<0;1,0>:d  {I@2}
        mov (8|M0)               r79.0<1>:f    r11.0<0;1,0>:f                   {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r2.2<0;1,0>:d     r2.6<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r117.0<1>:d   r2.2<0;1,0>:d     r2.3<0;1,0>:d   
(W)     sel (1|M0)    (lt)f0.0   r2.2<1>:ud    r2.4<0;1,0>:ud    0x2:uw             
        mov (8|M0)               r80.0<1>:d    r11.1<0;1,0>:d                  
(W)     or (1|M0)                r2.2<1>:d     r107.3<0;1,0>:d   r2.2<0;1,0>:d    {I@2}
        mov (8|M0)               r81.0<1>:d    r11.2<0;1,0>:d                  
(W)     mul (1|M0)               acc0.0<1>:d   r2.2<0;1,0>:d     r2.6<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r116.0<1>:d   r2.2<0;1,0>:d     r2.3<0;1,0>:d   
(W)     sel (1|M0)    (lt)f0.0   r2.2<1>:ud    r2.4<0;1,0>:ud    0x3:uw             
        mov (8|M0)               r82.0<1>:d    r11.3<0;1,0>:d                  
(W)     or (1|M0)                r2.2<1>:d     r107.3<0;1,0>:d   r2.2<0;1,0>:d    {I@2}
        mov (8|M0)               r5.0<1>:f     0.0:f                               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r2.2<0;1,0>:d     r2.6<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r115.0<1>:d   r2.2<0;1,0>:d     r2.3<0;1,0>:d   
(W)     sel (1|M0)    (lt)f0.0   r2.2<1>:ud    r2.4<0;1,0>:ud    0x4:uw             
        mov (8|M0)               r6.0<1>:f     0.0:f                               {Compacted}
(W)     or (1|M0)                r2.2<1>:d     r107.3<0;1,0>:d   r2.2<0;1,0>:d    {I@1}
        mov (8|M0)               r7.0<1>:f     0.0:f                               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r2.2<0;1,0>:d     r2.6<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r114.0<1>:d   r2.2<0;1,0>:d     r2.3<0;1,0>:d   
(W)     sel (1|M0)    (lt)f0.0   r2.2<1>:ud    r2.4<0;1,0>:ud    0x5:uw             
        mov (8|M0)               r8.0<1>:f     0.0:f                               {Compacted}
(W)     or (1|M0)                r2.2<1>:d     r107.3<0;1,0>:d   r2.2<0;1,0>:d    {I@1}
        mov (8|M0)               r9.0<1>:f     0.0:f                               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r2.2<0;1,0>:d     r2.6<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r113.0<1>:d   r2.2<0;1,0>:d     r2.3<0;1,0>:d   
(W)     sel (1|M0)    (lt)f0.0   r2.2<1>:ud    r2.4<0;1,0>:ud    0x6:uw             
        mov (8|M0)               r10.0<1>:f    0.0:f                               {Compacted}
(W)     or (1|M0)                r2.2<1>:d     r107.3<0;1,0>:d   r2.2<0;1,0>:d    {I@1}
        mov (8|M0)               r19.0<1>:f    0.0:f                               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r2.2<0;1,0>:d     r2.6<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r112.0<1>:d   r2.2<0;1,0>:d     r2.3<0;1,0>:d   
(W)     sel (1|M0)    (lt)f0.0   r2.2<1>:ud    r2.4<0;1,0>:ud    0x7:uw             
        mov (8|M0)               r20.0<1>:f    0.0:f                               {Compacted}
(W)     or (1|M0)                r2.2<1>:d     r107.3<0;1,0>:d   r2.2<0;1,0>:d    {I@1}
        mov (8|M0)               r21.0<1>:f    0.0:f                               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r2.2<0;1,0>:d     r2.6<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r111.0<1>:d   r2.2<0;1,0>:d     r2.3<0;1,0>:d   
(W)     mul (1|M0)               r2.2<1>:d     r107.7<0;1,0>:d   176:w              
(W)     or (1|M0)                r2.3<1>:d     r111.3<0;1,0>:d   8:w               {Compacted}
        mul (8|M0)               acc0.0<1>:ud  r108.0<1;1,0>:ud  r2.4<0;1,0>:uw   {I@2}
        mach (8|M0)              r4.0<1>:ud    r108.0<1;1,0>:ud  r2.2<0;1,0>:ud   {AccWrEn,Compacted}
        mov (8|M0)               r22.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        mov (8|M0)               r119.0<1>:f   r4.0<1;1,0>:f                    {Compacted,I@2}
        mov (8|M0)               r120.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M0)               r3.0<1>:d     r2.3<0;1,0>:d     r106.0<1;1,0>:d  {Compacted}
        mov (8|M0)               r23.0<1>:f    0.0:f                               {Compacted}
        mul (8|M0)               acc0.0<1>:ud  r3.0<1;1,0>:ud    r2.4<0;1,0>:uw   {I@1}
        mach (8|M0)              r4.0<1>:ud    r3.0<1;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn,Compacted,F@2}
        mov (8|M0)               r24.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        mov (8|M0)               r25.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r26.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r107.4<1>:d   0:w                              
(W)     mov (1|M0)               r2.4<1>:d     r1.1<0;1,0>:d                   
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r2.3<0;1,0>:ud    r2.0<0;1,0>:ud  
        mov (8|M0)               r109.0<1>:f   r4.0<1;1,0>:f                    {Compacted,I@5}
        mov (8|M0)               r110.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r4.0<1>:f     0.0:f                               {Compacted}
        mov (8|M0)               r3.0<1>:f     0.0:f                               {Compacted}
// Loop over the k / 256 blocks.
L1520:
(W)     mul (1|M0)               r2.2<1>:d     r107.4<0;1,0>:d   176:w               {I@4}
(W)     addc (1|M0)              r31.0<1>:ud   r111.2<0;1,0>:ud  r2.2<0;1,0>:ud   {AccWrEn,I@1}
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r17.0<1>:ud   r31.0<0;1,0>:ud   r120.0<1;1,0>:ud {AccWrEn,Compacted,I@2}
(W)     add (1|M0)               r2.2<1>:ud    r11.0<0;1,0>:ud   r111.1<0;1,0>:ud {I@2}
        mov (8|M0)               r12.0<2>:d    r17.0<1;1,0>:d                   {I@2}
        add3 (8|M0)              r18.0<1>:ud   acc0.0<1;0>:ud    r2.2<0;0>:ud      r119.0<1>:ud     {I@2}
        addc (8|M0)              r14.0<1>:ud   r17.0<1;1,0>:ud   0x2:ud              {AccWrEn,Compacted}
        mov (8|M0)               r12.1<2>:d    r18.0<1;1,0>:d                   {I@2}
// Load a block's f16 d or dmin, 16 bits per lane (the lane's row).
        send.ugm (8|M0)          r11      r12     null:0  0x0            0x04100B80           {A@1,$1} // wr:2+0, rd:1; load.ugm.d16u32.a64
        mov (8|M0)               r30.0<1>:uw   r11.0<2;1,0>:uw                  {$1.dst}
        mov (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M0)               r12.1<2>:ud   r11.0<1;1,0>:ud   r18.0<1;1,0>:ud  {Compacted,I@1}
        mov (8|M0)               r12.0<2>:d    r14.0<1;1,0>:d                  
        addc (8|M0)              r14.0<1>:ud   r17.0<1;1,0>:ud   0x4:ud              {AccWrEn,Compacted}
// Load a block's f16 d or dmin, 16 bits per lane (the lane's row).
        send.ugm (8|M0)          r11      r12     null:0  0x0            0x04100B80           {A@2,$2} // wr:2+0, rd:1; load.ugm.d16u32.a64
        mov (8|M0)               r29.0<1>:uw   r11.0<2;1,0>:uw                  {$2.dst}
        mov (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M0)               r12.1<2>:ud   r11.0<1;1,0>:ud   r18.0<1;1,0>:ud  {Compacted,I@1}
        mov (8|M0)               r12.0<2>:d    r14.0<1;1,0>:d                  
// Load the block's 12 bytes of 6-bit scales and mins.
        send.ugm (8|M0)          r68      r12     null:0  0x0            0x04302580           {A@1,$3} // wr:2+0, rd:3; load.ugm.d32x3.a64
(~f0.1) goto (8|M0)                          L2104                  L2104                
L1808:
        addc (8|M0)              r14.0<1>:ud   r31.0<0;1,0>:ud   r110.0<1;1,0>:ud {AccWrEn,Compacted}
        add3 (8|M0)              r15.0<1>:ud   acc0.0<1;0>:ud    r2.2<0;0>:ud      r109.0<1>:ud     {F@3}
        addc (8|M0)              r16.0<1>:ud   r14.0<1;1,0>:ud   0x2:ud              {AccWrEn,Compacted,I@2}
        mov (8|M0)               r12.0<2>:d    r14.0<1;1,0>:d                   {$3.src}
        mov (8|M0)               r12.1<2>:d    r15.0<1;1,0>:d                   {I@3}
        mov (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r14.0<1>:ud   r14.0<1;1,0>:ud   0x4:ud              {AccWrEn,Compacted}
// Load a block's f16 d or dmin, 16 bits per lane (the lane's row).
        send.ugm (8|M0)          r28      r12     null:0  0x0            0x04100B80           {A@3,$4} // wr:2+0, rd:1; load.ugm.d16u32.a64
        sync.nop                             null                             {Compacted,$4.src}
        add (8|M0)               r12.1<2>:ud   r11.0<1;1,0>:ud   r15.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M0)               r12.0<2>:d    r16.0<1;1,0>:d                  
        mov (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
// Load a block's f16 d or dmin, 16 bits per lane (the lane's row).
        send.ugm (8|M0)          r27      r12     null:0  0x0            0x04100B80           {A@2,$5} // wr:2+0, rd:1; load.ugm.d16u32.a64
        sync.nop                             null                             {Compacted,$5.src}
        add (8|M0)               r12.1<2>:ud   r11.0<1;1,0>:ud   r15.0<1;1,0>:ud  {Compacted,I@1}
        mov (8|M0)               r12.0<2>:d    r14.0<1;1,0>:d                  
// Load the block's 12 bytes of 6-bit scales and mins.
        send.ugm (8|M0)          r14      r12     null:0  0x0            0x04302580           {A@1,$6} // wr:2+0, rd:3; load.ugm.d32x3.a64
        mov (8|M0)               r11.0<1>:uw   r28.0<2;1,0>:uw                  {$4.dst}
        mov (8|M0)               r105.0<1>:f   r11.0<1;1,0>:hf                  {I@1}
        sync.nop                             null                             {Compacted,$5.dst}
        mov (8|M0)               r11.0<1>:uw   r27.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r104.0<1>:f   r11.0<1;1,0>:hf                  {I@1}
        mov (8|M0)               r79.0<1>:f    r14.0<1;1,0>:f                   {Compacted,$6.dst}
        mov (8|M0)               r80.0<1>:f    r15.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r81.0<1>:f    r16.0<1;1,0>:f                   {Compacted}
L2104:
        join (8|M0)                          L9424                                
L2120:
        addc (8|M0)              r103.0<1>:ud  r17.0<1;1,0>:ud   0x30:ud              {AccWrEn,Compacted}
(W)     shl (1|M0)               r107.5<1>:d   r107.4<0;1,0>:d   7:w              
        add (8|M0)               r102.0<1>:ud  acc0.0<1;1,0>:ud  r18.0<1;1,0>:ud 
        addc (8|M0)              r14.0<1>:ud   r17.0<1;1,0>:ud   0x10:ud              {AccWrEn,Compacted,F@3}
        mov (8|M0)               r99.0<1>:f    r29.0<1;1,0>:hf                 
        mov (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r98.0<1>:f    r81.0<1;1,0>:f                   {Compacted,F@2}
        sync.nop                             null                             {Compacted,$3.src}
        add (8|M0)               r12.1<2>:ud   r11.0<1;1,0>:ud   r18.0<1;1,0>:ud  {Compacted,I@1}
        addc (8|M0)              r11.0<1>:ud   r31.0<0;1,0>:ud   r110.0<1;1,0>:ud {AccWrEn,Compacted}
        mov (8|M0)               r12.0<2>:d    r14.0<1;1,0>:d                  
        add3 (8|M0)              r14.0<1>:ud   acc0.0<1;0>:ud    r2.2<0;0>:ud      r109.0<1>:ud    
        addc (8|M0)              r97.0<1>:ud   r11.0<1;1,0>:ud   0x30:ud              {AccWrEn,Compacted,I@3}
// Load the lane's 32 bytes of fifth bits or of nibbles for the sub-block pair.
        send.ugm (8|M0)          r59      r12     null:0  0x0            0x04804580           {A@3,$7} // wr:2+0, rd:8; load.ugm.d32x8.a64
        add (8|M0)               r96.0<1>:ud   acc0.0<1;1,0>:ud  r14.0<1;1,0>:ud  {I@2}
        addc (8|M0)              r15.0<1>:ud   r11.0<1;1,0>:ud   0x10:ud              {AccWrEn,Compacted}
        mov (8|M0)               r89.0<1>:f    r79.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r88.0<1>:f    r80.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r93.0<1>:f    r30.0<1;1,0>:hf                 
(W)     mov (1|M0)               r2.3<1>:f     0xF0F0F0F:f                              
(W)     mov (1|M0)               r2.7<1>:d     15:w                              
(W)     mov (1|M0)               r2.2<1>:d     0:w                              
        add (8|M0)               r94.1<2>:ud   r11.0<1;1,0>:ud   r14.0<1;1,0>:ud  {Compacted,I@3}
        mov (8|M0)               r94.0<2>:d    r15.0<1;1,0>:d                  
// Loop over the eight 32-value sub-blocks.
L2416:
(W)     shl (1|M0)               r35.0<1>:d    r2.2<0;1,0>:d     4:w               {Compacted,I@3}
(W)     mov (8|M0)               r36.0<1>:f    7.826805e-03:f                              
(W)     or (1|M0)                r35.1<1>:d    r107.5<0;1,0>:d   r35.0<0;1,0>:d   {I@1}
        mov (8|M0)               r27.0<1>:f    r36.0<0;1,0>:f                   {Compacted,F@1}
        add (8|M0)               r11.0<1>:d    r35.1<0;1,0>:d    r106.0<1;1,0>:d  {Compacted,I@1}
        mov (8|M0)               r28.0<1>:d    r36.1<0;1,0>:d                  
        add (8|M0)               r15.0<1>:d    r118.0<0;1,0>:d   r11.0<1;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r29.0<1>:d    r36.2<0;1,0>:d                  
        sync.nop                             null                             {Compacted,$7.src}
        shl (8|M0)               r12.0<1>:d    r15.0<1;1,0>:d    2:w               {Compacted,I@2}
        shr (8|M0)               r15.0<1>:ud   r15.0<1;1,0>:ud   30:w              
        addc (8|M0)              r16.0<1>:ud   r12.0<1;1,0>:ud   r2.5<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               r30.0<1>:d    r36.3<0;1,0>:d                  
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r31.0<1>:d    r36.4<0;1,0>:d                  
        add3 (8|M0)              r12.1<2>:ud   r14.0<1;0>:ud     r15.0<1;0>:ud     r2.4<0>:ud       {I@2}
        mov (8|M0)               r12.0<2>:d    r16.0<1;1,0>:d                  
        add3 (8|M0)              r15.0<1>:d    r118.0<0;0>:d     r11.0<1;0>:d      8:w              
// Gather one token's two values for this lane, one dword per lane.
        send.ugm (8|M0)          r51      r12     null:0  0x0            0x04100580           {A@2,$8} // wr:2+0, rd:1; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$8.src}
        shl (8|M0)               r12.0<1>:d    r15.0<1;1,0>:d    2:w               {Compacted,I@1}
        shr (8|M0)               r15.0<1>:ud   r15.0<1;1,0>:ud   30:w              
        addc (8|M0)              r16.0<1>:ud   r12.0<1;1,0>:ud   r2.5<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               r32.0<1>:d    r36.5<0;1,0>:d                  
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r33.0<1>:d    r36.6<0;1,0>:d                  
        add3 (8|M0)              r12.1<2>:ud   r14.0<1;0>:ud     r15.0<1;0>:ud     r2.4<0>:ud       {I@2}
        mov (8|M0)               r12.0<2>:d    r16.0<1;1,0>:d                  
        add (8|M0)               r15.0<1>:d    r117.0<0;1,0>:d   r11.0<1;1,0>:d   {Compacted}
// Gather one token's two values for this lane, one dword per lane.
        send.ugm (8|M0)          r43      r12     null:0  0x0            0x04100580           {A@2,$9} // wr:2+0, rd:1; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$9.src}
        shl (8|M0)               r12.0<1>:d    r15.0<1;1,0>:d    2:w               {Compacted,I@1}
        shr (8|M0)               r15.0<1>:ud   r15.0<1;1,0>:ud   30:w              
        addc (8|M0)              r16.0<1>:ud   r12.0<1;1,0>:ud   r2.5<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               r34.0<1>:d    r36.7<0;1,0>:d                  
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r2.2<0;1,0>:ud    0x4:uw             
        add3 (8|M0)              r12.1<2>:ud   r14.0<1;0>:ud     r15.0<1;0>:ud     r2.4<0>:ud       {I@2}
        mov (8|M0)               r12.0<2>:d    r16.0<1;1,0>:d                  
        add3 (8|M0)              r15.0<1>:d    r117.0<0;0>:d     r11.0<1;0>:d      8:w              
// Gather one token's two values for this lane, one dword per lane.
        send.ugm (8|M0)          r52      r12     null:0  0x0            0x04100580           {A@2,$10} // wr:2+0, rd:1; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$10.src}
        shl (8|M0)               r12.0<1>:d    r15.0<1;1,0>:d    2:w               {Compacted,I@1}
        shr (8|M0)               r15.0<1>:ud   r15.0<1;1,0>:ud   30:w              
        addc (8|M0)              r16.0<1>:ud   r12.0<1;1,0>:ud   r2.5<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     shl (1|M0)               r107.0<1>:d   r2.2<0;1,0>:d     3:w               {Compacted}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r111.4<1>:d   r2.2<0;1,0>:d     2:w              
        add3 (8|M0)              r12.1<2>:ud   r14.0<1;0>:ud     r15.0<1;0>:ud     r2.4<0>:ud       {I@2}
        mov (8|M0)               r12.0<2>:d    r16.0<1;1,0>:d                  
        add (8|M0)               r15.0<1>:d    r116.0<0;1,0>:d   r11.0<1;1,0>:d   {Compacted}
// Gather one token's two values for this lane, one dword per lane.
        send.ugm (8|M0)          r44      r12     null:0  0x0            0x04100580           {A@2,$11} // wr:2+0, rd:1; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$11.src}
        shl (8|M0)               r12.0<1>:d    r15.0<1;1,0>:d    2:w               {Compacted,I@1}
        shr (8|M0)               r15.0<1>:ud   r15.0<1;1,0>:ud   30:w              
        addc (8|M0)              r16.0<1>:ud   r12.0<1;1,0>:ud   r2.5<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     and (1|M0)               r107.2<1>:d   r35.0<0;1,0>:d    96:w               {Compacted}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r107.1<1>:d   r107.0<0;1,0>:d   -32:w               {Compacted}
        add3 (8|M0)              r12.1<2>:ud   r14.0<1;0>:ud     r15.0<1;0>:ud     r2.4<0>:ud       {I@2}
        mov (8|M0)               r12.0<2>:d    r16.0<1;1,0>:d                  
        add3 (8|M0)              r15.0<1>:d    r116.0<0;0>:d     r11.0<1;0>:d      8:w              
// Gather one token's two values for this lane, one dword per lane.
        send.ugm (8|M0)          r53      r12     null:0  0x0            0x04100580           {A@2,$12} // wr:2+0, rd:1; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$12.src}
        shl (8|M0)               r12.0<1>:d    r15.0<1;1,0>:d    2:w               {Compacted,I@1}
        shr (8|M0)               r15.0<1>:ud   r15.0<1;1,0>:ud   30:w              
        addc (8|M0)              r16.0<1>:ud   r12.0<1;1,0>:ud   r2.5<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     and (1|M0)               r2.6<1>:d     r111.4<0;1,0>:d   4:w              
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r12.1<2>:ud   r14.0<1;0>:ud     r15.0<1;0>:ud     r2.4<0>:ud       {I@1}
        mov (8|M0)               r12.0<2>:d    r16.0<1;1,0>:d                  
        add (8|M0)               r15.0<1>:d    r115.0<0;1,0>:d   r11.0<1;1,0>:d   {Compacted}
// Gather one token's two values for this lane, one dword per lane.
        send.ugm (8|M0)          r45      r12     null:0  0x0            0x04100580           {A@2,$13} // wr:2+0, rd:1; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$13.src}
        shl (8|M0)               r12.0<1>:d    r15.0<1;1,0>:d    2:w               {Compacted,I@1}
        shr (8|M0)               r15.0<1>:ud   r15.0<1;1,0>:ud   30:w              
        addc (8|M0)              r16.0<1>:ud   r12.0<1;1,0>:ud   r2.5<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r12.1<2>:ud   r14.0<1;0>:ud     r15.0<1;0>:ud     r2.4<0>:ud       {I@1}
        mov (8|M0)               r12.0<2>:d    r16.0<1;1,0>:d                  
        add3 (8|M0)              r15.0<1>:d    r115.0<0;0>:d     r11.0<1;0>:d      8:w              
// Gather one token's two values for this lane, one dword per lane.
        send.ugm (8|M0)          r54      r12     null:0  0x0            0x04100580           {A@2,$14} // wr:2+0, rd:1; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$14.src}
        shl (8|M0)               r12.0<1>:d    r15.0<1;1,0>:d    2:w               {Compacted,I@1}
        shr (8|M0)               r15.0<1>:ud   r15.0<1;1,0>:ud   30:w              
        addc (8|M0)              r16.0<1>:ud   r12.0<1;1,0>:ud   r2.5<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r12.1<2>:ud   r14.0<1;0>:ud     r15.0<1;0>:ud     r2.4<0>:ud       {I@1}
        mov (8|M0)               r12.0<2>:d    r16.0<1;1,0>:d                  
        add (8|M0)               r15.0<1>:d    r114.0<0;1,0>:d   r11.0<1;1,0>:d   {Compacted}
// Gather one token's two values for this lane, one dword per lane.
        send.ugm (8|M0)          r46      r12     null:0  0x0            0x04100580           {A@2,$15} // wr:2+0, rd:1; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$15.src}
        shl (8|M0)               r12.0<1>:d    r15.0<1;1,0>:d    2:w               {Compacted,I@1}
        shr (8|M0)               r15.0<1>:ud   r15.0<1;1,0>:ud   30:w              
        addc (8|M0)              r16.0<1>:ud   r12.0<1;1,0>:ud   r2.5<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r12.1<2>:ud   r14.0<1;0>:ud     r15.0<1;0>:ud     r2.4<0>:ud       {I@1}
        mov (8|M0)               r12.0<2>:d    r16.0<1;1,0>:d                  
        add3 (8|M0)              r15.0<1>:d    r114.0<0;0>:d     r11.0<1;0>:d      8:w              
// Gather one token's two values for this lane, one dword per lane.
        send.ugm (8|M0)          r55      r12     null:0  0x0            0x04100580           {A@2,$0} // wr:2+0, rd:1; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$0.src}
        shl (8|M0)               r12.0<1>:d    r15.0<1;1,0>:d    2:w               {Compacted,I@1}
        shr (8|M0)               r15.0<1>:ud   r15.0<1;1,0>:ud   30:w              
        addc (8|M0)              r16.0<1>:ud   r12.0<1;1,0>:ud   r2.5<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r12.1<2>:ud   r14.0<1;0>:ud     r15.0<1;0>:ud     r2.4<0>:ud       {I@1}
        mov (8|M0)               r12.0<2>:d    r16.0<1;1,0>:d                  
        add (8|M0)               r15.0<1>:d    r113.0<0;1,0>:d   r11.0<1;1,0>:d   {Compacted}
// Gather one token's two values for this lane, one dword per lane.
        send.ugm (8|M0)          r47      r12     null:0  0x0            0x04100580           {A@2,$1} // wr:2+0, rd:1; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$1.src}
        shl (8|M0)               r12.0<1>:d    r15.0<1;1,0>:d    2:w               {Compacted,I@1}
        shr (8|M0)               r15.0<1>:ud   r15.0<1;1,0>:ud   30:w              
        addc (8|M0)              r16.0<1>:ud   r12.0<1;1,0>:ud   r2.5<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r12.1<2>:ud   r14.0<1;0>:ud     r15.0<1;0>:ud     r2.4<0>:ud       {I@1}
        mov (8|M0)               r12.0<2>:d    r16.0<1;1,0>:d                  
        add3 (8|M0)              r15.0<1>:d    r113.0<0;0>:d     r11.0<1;0>:d      8:w              
// Gather one token's two values for this lane, one dword per lane.
        send.ugm (8|M0)          r56      r12     null:0  0x0            0x04100580           {A@2,$2} // wr:2+0, rd:1; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$2.src}
        shl (8|M0)               r12.0<1>:d    r15.0<1;1,0>:d    2:w               {Compacted,I@1}
        shr (8|M0)               r15.0<1>:ud   r15.0<1;1,0>:ud   30:w              
        addc (8|M0)              r16.0<1>:ud   r12.0<1;1,0>:ud   r2.5<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r12.1<2>:ud   r14.0<1;0>:ud     r15.0<1;0>:ud     r2.4<0>:ud       {I@1}
        mov (8|M0)               r12.0<2>:d    r16.0<1;1,0>:d                  
        add (8|M0)               r15.0<1>:d    r112.0<0;1,0>:d   r11.0<1;1,0>:d   {Compacted}
// Gather one token's two values for this lane, one dword per lane.
        send.ugm (8|M0)          r48      r12     null:0  0x0            0x04100580           {A@2,$4} // wr:2+0, rd:1; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$4.src}
        shl (8|M0)               r12.0<1>:d    r15.0<1;1,0>:d    2:w               {Compacted,I@1}
        shr (8|M0)               r15.0<1>:ud   r15.0<1;1,0>:ud   30:w              
        addc (8|M0)              r16.0<1>:ud   r12.0<1;1,0>:ud   r2.5<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r12.1<2>:ud   r14.0<1;0>:ud     r15.0<1;0>:ud     r2.4<0>:ud       {I@1}
        mov (8|M0)               r12.0<2>:d    r16.0<1;1,0>:d                  
        add3 (8|M0)              r15.0<1>:d    r112.0<0;0>:d     r11.0<1;0>:d      8:w              
// Gather one token's two values for this lane, one dword per lane.
        send.ugm (8|M0)          r57      r12     null:0  0x0            0x04100580           {A@2,$5} // wr:2+0, rd:1; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$5.src}
        shl (8|M0)               r12.0<1>:d    r15.0<1;1,0>:d    2:w               {Compacted,I@1}
        shr (8|M0)               r15.0<1>:ud   r15.0<1;1,0>:ud   30:w              
        addc (8|M0)              r16.0<1>:ud   r12.0<1;1,0>:ud   r2.5<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r12.1<2>:ud   r14.0<1;0>:ud     r15.0<1;0>:ud     r2.4<0>:ud       {I@1}
        mov (8|M0)               r12.0<2>:d    r16.0<1;1,0>:d                  
        add (8|M0)               r15.0<1>:d    r111.0<0;1,0>:d   r11.0<1;1,0>:d   {Compacted}
// Gather one token's two values for this lane, one dword per lane.
        send.ugm (8|M0)          r49      r12     null:0  0x0            0x04100580           {A@2,$6} // wr:2+0, rd:1; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$6.src}
        shl (8|M0)               r12.0<1>:d    r15.0<1;1,0>:d    2:w               {Compacted,I@1}
        shr (8|M0)               r15.0<1>:ud   r15.0<1;1,0>:ud   30:w              
        addc (8|M0)              r16.0<1>:ud   r12.0<1;1,0>:ud   r2.5<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r12.1<2>:ud   r14.0<1;0>:ud     r15.0<1;0>:ud     r2.4<0>:ud       {I@1}
        mov (8|M0)               r12.0<2>:d    r16.0<1;1,0>:d                  
        add3 (8|M0)              r14.0<1>:d    r111.0<0;0>:d     r11.0<1;0>:d      8:w              
// Gather one token's two values for this lane, one dword per lane.
        send.ugm (8|M0)          r58      r12     null:0  0x0            0x04100580           {A@2,$3} // wr:2+0, rd:1; load.ugm.d32.a64
        shl (8|M0)               r11.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted,I@1}
        shr (8|M0)               r14.0<1>:ud   r14.0<1;1,0>:ud   30:w              
        addc (8|M0)              r15.0<1>:ud   r11.0<1;1,0>:ud   r2.5<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$3.src}
        add3 (8|M0)              r12.1<2>:ud   r11.0<1;0>:ud     r14.0<1;0>:ud     r2.4<0>:ud       {I@1}
        mov (8|M0)               r12.0<2>:d    r15.0<1;1,0>:d                  
// Gather one token's two values for this lane, one dword per lane.
        send.ugm (8|M0)          r50      r12     null:0  0x0            0x04100580           {A@1,$7} // wr:2+0, rd:1; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,F@1}
        sync.allwr                           ($0,$2,$3,$5,$8,$12,$14)                
        sync.nop                             null                             {Compacted,$7.src}
// Matrix engine: first A panel by ones.
        dpas.8x8 (8|M0)          r11:f         null:f            r27:hf            r51.0:hf         {$10}
        mov (8|M0)               r27.0<1>:f    r36.0<0;1,0>:f                   {Compacted,$10.src}
        mov (8|M0)               r28.0<1>:d    r36.1<0;1,0>:d                  
        mov (8|M0)               r29.0<1>:d    r36.2<0;1,0>:d                  
        mov (8|M0)               r30.0<1>:d    r36.3<0;1,0>:d                  
        mov (8|M0)               r31.0<1>:d    r36.4<0;1,0>:d                  
        mov (8|M0)               r32.0<1>:d    r36.5<0;1,0>:d                  
        mov (8|M0)               r33.0<1>:d    r36.6<0;1,0>:d                  
        mov (8|M0)               r34.0<1>:d    r36.7<0;1,0>:d                  
        sync.nop                             null                             {Compacted,A@1}
        sync.allwr                           ($1,$4,$6,$7,$9,$10,$13,$15)                
// Matrix engine: second A panel by ones, accumulated: each token's activation sum.
        dpas.8x8 (8|M0)          r11:f         r11:f             r27:hf            r43.0:hf         {$11}
        mov (8|M0)               r78.0<1>:f    r11.0<1;1,0>:f                   {Compacted,$11.dst}
        mov (8|M0)               r77.0<1>:f    r12.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r76.0<1>:f    r13.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r75.0<1>:f    r14.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r74.0<1>:f    r15.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r73.0<1>:f    r16.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r71.0<1>:f    r17.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r72.0<1>:f    r18.0<1;1,0>:f                   {Compacted}
(f1.0)  goto (8|M0)                          L4832                  L4832                
L4672:
        shr (8|M0)               acc0.0<1>:ud  r68.0<1;1,0>:ud   r107.1<0;1,0>:d  {$3.dst}
        shr (8|M0)               acc2.0<1>:ud  r70.0<1;1,0>:ud   r107.1<0;1,0>:d 
        shr (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud  2:w               {F@7}
        and (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    48:w               {Compacted,I@1}
        bfn.0xF8 (8|M0)          r84.0<1>:ud   acc2.0<1;0>:ud    r2.7<0;0>:ud      r11.0<1>:ud      {I@1} // s0&s1|s2
        shr (8|M0)               acc0.0<1>:ud  r69.0<1;1,0>:ud   r107.1<0;1,0>:d 
        shr (8|M0)               acc2.0<1>:ud  acc2.0<1;1,0>:ud  4:w              
        shr (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud  2:w              
        and (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    48:w               {Compacted,I@1}
        bfn.0xF8 (8|M0)          r83.0<1>:ud   acc2.0<1;0>:ud    r2.7<0;0>:ud      r11.0<1>:ud      {I@1} // s0&s1|s2
        goto (8|M0)                          L4832                  L4896                
L4832:
        join (8|M0)                          L4896                                
L4848:
        shr (8|M0)               r11.0<1>:ud   r68.0<1;1,0>:ud   r107.0<0;1,0>:d  {$3.dst}
        and (8|M0)               r84.0<1>:d    r11.0<1;1,0>:d    63:w               {Compacted,I@1}
        shr (8|M0)               r11.0<1>:ud   r69.0<1;1,0>:ud   r107.0<0;1,0>:d 
        and (8|M0)               r83.0<1>:d    r11.0<1;1,0>:d    63:w               {Compacted,I@1}
L4896:
        join (8|M0)                          L9360                                
L4912:
        addc (8|M0)              r12.0<1>:ud   r103.0<1;1,0>:ud  r107.2<0;1,0>:ud {AccWrEn,Compacted,F@7}
        shr (8|M0)               r27.0<1>:ud   r59.0<1;1,0>:ud   r2.2<0;1,0>:d    {$7.dst}
        mov (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        shr (8|M0)               r34.0<1>:ud   r63.0<1;1,0>:ud   r2.2<0;1,0>:d   
        add (8|M0)               r28.1<2>:ud   r11.0<1;1,0>:ud   r102.0<1;1,0>:ud {Compacted,I@2}
        mov (8|M0)               r28.0<2>:d    r12.0<1;1,0>:d                  
        shr (8|M0)               r35.0<1>:ud   r64.0<1;1,0>:ud   r2.2<0;1,0>:d   
// Load the lane's 32 bytes of fifth bits or of nibbles for the sub-block pair.
        send.ugm (8|M0)          r11      r28     null:0  0x0            0x04804580           {A@1,$8} // wr:2+0, rd:8; load.ugm.d32x8.a64
        shr (8|M0)               r32.0<1>:ud   r65.0<1;1,0>:ud   r2.2<0;1,0>:d   
        shl (8|M0)               r27.0<1>:d    r27.0<1;1,0>:d    4:w               {Compacted}
        shl (8|M0)               r34.0<1>:d    r34.0<1;1,0>:d    4:w               {Compacted}
        shl (8|M0)               r35.0<1>:d    r35.0<1;1,0>:d    4:w               {Compacted,I@4}
        shl (8|M0)               r32.0<1>:d    r32.0<1;1,0>:d    4:w               {Compacted,I@4}
        and (8|M0)               r27.0<1>:d    r27.0<1;1,0>:d    269488144:d               {I@4}
        and (8|M0)               r34.0<1>:d    r34.0<1;1,0>:d    269488144:d               {I@4}
        and (8|M0)               r35.0<1>:d    r35.0<1;1,0>:d    269488144:d               {I@4}
        and (8|M0)               r32.0<1>:d    r32.0<1;1,0>:d    269488144:d               {I@4}
        shr (8|M0)               r33.0<1>:ud   r62.0<1;1,0>:ud   r2.2<0;1,0>:d   
        shl (8|M0)               r33.0<1>:d    r33.0<1;1,0>:d    4:w               {Compacted,I@1}
        and (8|M0)               r33.0<1>:d    r33.0<1;1,0>:d    269488144:d               {I@1}
        shr (8|M0)               r29.0<1>:ud   r12.0<1;1,0>:ud   r2.6<0;1,0>:d    {$8.dst}
        shr (8|M0)               r28.0<1>:ud   r13.0<1;1,0>:ud   r2.6<0;1,0>:d   
        shr (8|M0)               r12.0<1>:ud   r14.0<1;1,0>:ud   r2.6<0;1,0>:d   
        shr (8|M0)               r13.0<1>:ud   r16.0<1;1,0>:ud   r2.6<0;1,0>:d   
        shr (8|M0)               r14.0<1>:ud   r15.0<1;1,0>:ud   r2.6<0;1,0>:d   
        shr (8|M0)               r16.0<1>:ud   r66.0<1;1,0>:ud   r2.2<0;1,0>:d   
        shr (8|M0)               r15.0<1>:ud   r60.0<1;1,0>:ud   r2.2<0;1,0>:d   
        shr (8|M0)               acc2.0<1>:ud  r11.0<1;1,0>:ud   r2.6<0;1,0>:d   
        shl (8|M0)               r16.0<1>:d    r16.0<1;1,0>:d    4:w               {Compacted,I@3}
        shl (8|M0)               r15.0<1>:d    r15.0<1;1,0>:d    4:w               {Compacted,I@3}
        shr (8|M0)               r31.0<1>:ud   r18.0<1;1,0>:ud   r2.6<0;1,0>:d   
        shr (8|M0)               acc0.0<1>:ud  r17.0<1;1,0>:ud   r2.6<0;1,0>:d   
        bfn.0xF8 (8|M0)          r27.0<1>:ud   acc2.0<1;0>:ud    r2.3<0;0>:ud      r27.0<1>:ud      // s0&s1|s2
        and (8|M0)               r16.0<1>:d    r16.0<1;1,0>:d    269488144:d               {I@5}
        and (8|M0)               r15.0<1>:d    r15.0<1;1,0>:d    269488144:d               {I@5}
        shr (8|M0)               r17.0<1>:ud   r61.0<1;1,0>:ud   r2.2<0;1,0>:d   
        bfn.0xF8 (8|M0)          r18.0<1>:ud   r29.0<1;0>:ud     r2.3<0;0>:ud      r15.0<1>:ud      {I@2} // s0&s1|s2
        bfn.0xF8 (8|M0)          r15.0<1>:ud   r14.0<1;0>:ud     r2.3<0;0>:ud      r34.0<1>:ud      // s0&s1|s2
        bfn.0xF8 (8|M0)          r14.0<1>:ud   r13.0<1;0>:ud     r2.3<0;0>:ud      r35.0<1>:ud      // s0&s1|s2
        bfn.0xF8 (8|M0)          r13.0<1>:ud   acc0.0<1;0>:ud    r2.3<0;0>:ud      r32.0<1>:ud      // s0&s1|s2
        bfn.0xF8 (8|M0)          r11.0<1>:ud   r31.0<1;0>:ud     r2.3<0;0>:ud      r16.0<1>:ud      // s0&s1|s2
        mov (8|M0)               r16.0<4>:ub   r27.1<4;1,0>:ub                 
        mov (8|M0)               r35.0<2>:hf   r27.0<4;1,0>:ub                  {I@4}
        mov (8|M0)               r16.0<2>:hf   r16.0<4;1,0>:ub                  {I@1}
        shl (8|M0)               r17.0<1>:d    r17.0<1;1,0>:d    4:w               {Compacted}
        mov (8|M0)               r35.1<2>:uw   r16.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r16.0<4>:ub   r27.2<4;1,0>:ub                 
        mov (8|M0)               r37.0<2>:hf   r18.0<4;1,0>:ub                 
        mov (8|M0)               r36.0<2>:hf   r16.0<4;1,0>:ub                  {I@1}
        mov (8|M0)               r16.0<4>:ub   r27.3<4;1,0>:ub                  {F@1}
        and (8|M0)               r17.0<1>:d    r17.0<1;1,0>:d    269488144:d              
        mov (8|M0)               r16.0<2>:hf   r16.0<4;1,0>:ub                  {I@2}
        bfn.0xF8 (8|M0)          r17.0<1>:ud   r28.0<1;0>:ud     r2.3<0;0>:ud      r17.0<1>:ud      {I@1} // s0&s1|s2
        mov (8|M0)               r36.1<2>:uw   r16.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r16.0<4>:ub   r18.1<4;1,0>:ub                 
        mov (8|M0)               r39.0<2>:hf   r17.0<4;1,0>:ub                  {I@3}
        mov (8|M0)               r16.0<2>:hf   r16.0<4;1,0>:ub                  {I@1}
        bfn.0xF8 (8|M0)          r12.0<1>:ud   r12.0<1;0>:ud     r2.3<0;0>:ud      r33.0<1>:ud      // s0&s1|s2
        mov (8|M0)               r37.1<2>:uw   r16.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r16.0<4>:ub   r18.2<4;1,0>:ub                 
        mov (8|M0)               r41.0<2>:hf   r12.0<4;1,0>:ub                  {I@3}
        mov (8|M0)               r38.0<2>:hf   r16.0<4;1,0>:ub                  {I@1}
        mov (8|M0)               r16.0<4>:ub   r18.3<4;1,0>:ub                  {F@1}
        mov (8|M0)               r27.0<2>:hf   r15.0<4;1,0>:ub                 
        mov (8|M0)               r16.0<2>:hf   r16.0<4;1,0>:ub                  {I@1}
        mov (8|M0)               r29.0<2>:hf   r14.0<4;1,0>:ub                 
        mov (8|M0)               r38.1<2>:uw   r16.0<2;1,0>:uw                  {F@2}
        mov (8|M0)               r16.0<4>:ub   r17.1<4;1,0>:ub                 
        mov (8|M0)               r31.0<2>:hf   r13.0<4;1,0>:ub                 
        mov (8|M0)               r16.0<2>:hf   r16.0<4;1,0>:ub                  {I@1}
        mov (8|M0)               r33.0<2>:hf   r11.0<4;1,0>:ub                 
        mov (8|M0)               r39.1<2>:uw   r16.0<2;1,0>:uw                  {F@2}
        mov (8|M0)               r16.0<4>:ub   r17.2<4;1,0>:ub                 
        mov (8|M0)               r40.0<2>:hf   r16.0<4;1,0>:ub                  {I@1}
        mov (8|M0)               r16.0<4>:ub   r17.3<4;1,0>:ub                  {F@1}
        mov (8|M0)               r16.0<2>:hf   r16.0<4;1,0>:ub                  {I@1}
        mov (8|M0)               r40.1<2>:uw   r16.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r16.0<4>:ub   r12.1<4;1,0>:ub                 
        mov (8|M0)               r16.0<2>:hf   r16.0<4;1,0>:ub                  {I@1}
        mov (8|M0)               r41.1<2>:uw   r16.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r16.0<4>:ub   r12.2<4;1,0>:ub                 
        mov (8|M0)               r12.0<4>:ub   r12.3<4;1,0>:ub                 
        mov (8|M0)               r42.0<2>:hf   r16.0<4;1,0>:ub                  {I@2}
        mov (8|M0)               r12.0<2>:hf   r12.0<4;1,0>:ub                  {I@1}
        mov (8|M0)               r42.1<2>:uw   r12.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r12.0<4>:ub   r15.1<4;1,0>:ub                 
        mov (8|M0)               r12.0<2>:hf   r12.0<4;1,0>:ub                  {I@1}
        mov (8|M0)               r27.1<2>:uw   r12.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r12.0<4>:ub   r15.2<4;1,0>:ub                 
        mov (8|M0)               r28.0<2>:hf   r12.0<4;1,0>:ub                  {I@1}
        mov (8|M0)               r12.0<4>:ub   r15.3<4;1,0>:ub                  {F@1}
        mov (8|M0)               r12.0<2>:hf   r12.0<4;1,0>:ub                  {I@1}
        mov (8|M0)               r28.1<2>:uw   r12.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r12.0<4>:ub   r14.1<4;1,0>:ub                 
        mov (8|M0)               r12.0<2>:hf   r12.0<4;1,0>:ub                  {I@1}
        mov (8|M0)               r29.1<2>:uw   r12.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r12.0<4>:ub   r14.2<4;1,0>:ub                 
        mov (8|M0)               r30.0<2>:hf   r12.0<4;1,0>:ub                  {I@1}
        mov (8|M0)               r12.0<4>:ub   r14.3<4;1,0>:ub                  {F@1}
        mov (8|M0)               r12.0<2>:hf   r12.0<4;1,0>:ub                  {I@1}
        mov (8|M0)               r30.1<2>:uw   r12.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r12.0<4>:ub   r13.1<4;1,0>:ub                 
        mov (8|M0)               r12.0<2>:hf   r12.0<4;1,0>:ub                  {I@1}
        mov (8|M0)               r31.1<2>:uw   r12.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r12.0<4>:ub   r13.2<4;1,0>:ub                 
        mov (8|M0)               r32.0<2>:hf   r12.0<4;1,0>:ub                  {I@1}
        mov (8|M0)               r12.0<4>:ub   r13.3<4;1,0>:ub                  {F@1}
        mov (8|M0)               r12.0<2>:hf   r12.0<4;1,0>:ub                  {I@1}
        mov (8|M0)               r32.1<2>:uw   r12.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r12.0<4>:ub   r11.1<4;1,0>:ub                 
        mov (8|M0)               r12.0<2>:hf   r12.0<4;1,0>:ub                  {I@1}
        mov (8|M0)               r33.1<2>:uw   r12.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r12.0<4>:ub   r11.2<4;1,0>:ub                 
        mov (8|M0)               r11.0<4>:ub   r11.3<4;1,0>:ub                 
        mov (8|M0)               r34.0<2>:hf   r12.0<4;1,0>:ub                  {I@2}
        mov (8|M0)               r11.0<2>:hf   r11.0<4;1,0>:ub                  {I@1}
        mov (8|M0)               r34.1<2>:uw   r11.0<2;1,0>:uw                  {F@1}
        sync.nop                             null                             {Compacted,I@1}
// Matrix engine: first column tile, values 0-15.
        dpas.8x8 (8|M0)          r11:f         null:f            r35:hf            r51.0:hf         {$9}
// Matrix engine: first column tile, values 16-31, accumulated.
        dpas.8x8 (8|M0)          r11:f         r11:f             r27:hf            r43.0:hf         {$9}
        mov (8|M0)               r27.0<1>:f    r84.0<1;1,0>:ud                  {Compacted,$9.src}
        mul (8|M0)               acc0.0<1>:f   r93.0<1;1,0>:f    r27.0<1;1,0>:f   {Compacted,F@1}
        mad (8|M0)               r31.0<1>:f    r19.0<1;0>:f      acc0.0<1;0>:f     r11.0<1>:f       {Compacted,$9.dst}
        mad (8|M0)               acc2.0<1>:f   r20.0<1;0>:f      acc0.0<1;0>:f     r12.0<1>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r21.0<1;0>:f      acc0.0<1;0>:f     r13.0<1>:f       {Compacted}
        mad (8|M0)               r34.0<1>:f    r22.0<1;0>:f      acc0.0<1;0>:f     r14.0<1>:f       {Compacted}
        mad (8|M0)               r29.0<1>:f    r23.0<1;0>:f      acc0.0<1;0>:f     r15.0<1>:f       {Compacted}
        mad (8|M0)               r28.0<1>:f    r24.0<1;0>:f      acc0.0<1;0>:f     r16.0<1>:f       {Compacted}
        mad (8|M0)               r27.0<1>:f    r25.0<1;0>:f      acc0.0<1;0>:f     r17.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r26.0<1;0>:f      acc0.0<1;0>:f     r18.0<1>:f       {Compacted}
        mov (8|M0)               r11.0<1>:f    r83.0<1;1,0>:ud                  {Compacted}
        mul (8|M0)               acc1.0<1>:f   -r99.0<1;1,0>:f   r11.0<1;1,0>:f   {Compacted,F@1}
        mad (8|M0)               r83.0<1>:f    r31.0<1;0>:f      acc1.0<1;0>:f     r78.0<1>:f       {Compacted}
        mad (8|M0)               r84.0<1>:f    acc2.0<1;0>:f     acc1.0<1;0>:f     r77.0<1>:f      
        mad (8|M0)               r85.0<1>:f    acc3.0<1;0>:f     acc1.0<1;0>:f     r76.0<1>:f      
        mad (8|M0)               r86.0<1>:f    r34.0<1;0>:f      acc1.0<1;0>:f     r75.0<1>:f       {Compacted}
        mad (8|M0)               r87.0<1>:f    r29.0<1;0>:f      acc1.0<1;0>:f     r74.0<1>:f       {Compacted}
        mad (8|M0)               r90.0<1>:f    r28.0<1;0>:f      acc1.0<1;0>:f     r73.0<1>:f       {Compacted}
        mad (8|M0)               r91.0<1>:f    r27.0<1;0>:f      acc1.0<1;0>:f     r71.0<1>:f       {Compacted}
        mad (8|M0)               r92.0<1>:f    acc0.0<1;0>:f     acc1.0<1;0>:f     r72.0<1>:f      
        mov (8|M0)               r19.0<1>:f    r83.0<1;1,0>:f                   {Compacted,F@7}
        mov (8|M0)               r20.0<1>:f    r84.0<1;1,0>:f                   {Compacted,F@7}
        mov (8|M0)               r21.0<1>:f    r85.0<1;1,0>:f                   {Compacted,F@7}
        mov (8|M0)               r22.0<1>:f    r86.0<1;1,0>:f                   {Compacted,F@7}
        mov (8|M0)               r23.0<1>:f    r87.0<1;1,0>:f                   {Compacted,F@7}
        mov (8|M0)               r24.0<1>:f    r90.0<1;1,0>:f                   {Compacted,F@7}
        mov (8|M0)               r25.0<1>:f    r91.0<1;1,0>:f                   {Compacted,F@7}
        mov (8|M0)               r26.0<1>:f    r92.0<1;1,0>:f                   {Compacted,F@7}
(~f0.1) goto (8|M0)                          L9280                  L9280                
L7000:
(f1.0)  goto (8|M0)                          L7176                  L7176                
L7016:
        shr (8|M0)               acc0.0<1>:ud  r89.0<1;1,0>:ud   r107.1<0;1,0>:d 
        shr (8|M0)               acc2.0<1>:ud  r98.0<1;1,0>:ud   r107.1<0;1,0>:d 
        shr (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud  2:w              
        and (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    48:w               {Compacted,I@1}
        bfn.0xF8 (8|M0)          r101.0<1>:ud  acc2.0<1;0>:ud    r2.7<0;0>:ud      r11.0<1>:ud      {I@1} // s0&s1|s2
        shr (8|M0)               acc0.0<1>:ud  r88.0<1;1,0>:ud   r107.1<0;1,0>:d 
        shr (8|M0)               acc2.0<1>:ud  acc2.0<1;1,0>:ud  4:w              
        shr (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud  2:w              
        and (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    48:w               {Compacted,I@1}
        bfn.0xF8 (8|M0)          r100.0<1>:ud  acc2.0<1;0>:ud    r2.7<0;0>:ud      r11.0<1>:ud      {I@1} // s0&s1|s2
        goto (8|M0)                          L7176                  L7240                
L7176:
        join (8|M0)                          L7240                                
L7192:
        shr (8|M0)               r11.0<1>:ud   r89.0<1;1,0>:ud   r107.0<0;1,0>:d 
        and (8|M0)               r101.0<1>:d   r11.0<1;1,0>:d    63:w               {Compacted,I@1}
        shr (8|M0)               r11.0<1>:ud   r88.0<1;1,0>:ud   r107.0<0;1,0>:d 
        and (8|M0)               r100.0<1>:d   r11.0<1;1,0>:d    63:w               {Compacted,I@1}
L7240:
        join (8|M0)                          L9280                                
L7256:
        addc (8|M0)              r12.0<1>:ud   r97.0<1;1,0>:ud   r107.2<0;1,0>:ud {AccWrEn,Compacted}
        mov (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M0)               r28.1<2>:ud   r11.0<1;1,0>:ud   r96.0<1;1,0>:ud  {Compacted,I@1}
        mov (8|M0)               r28.0<2>:d    r12.0<1;1,0>:d                  
// Load the lane's 32 bytes of fifth bits or of nibbles for the sub-block pair.
        send.ugm (8|M0)          r11      r28     null:0  0x0            0x04804580           {A@1,$10} // wr:2+0, rd:8; load.ugm.d32x8.a64
        shr (8|M0)               r33.0<1>:ud   r11.0<1;1,0>:ud   r2.6<0;1,0>:d    {$10.dst}
        shr (8|M0)               r32.0<1>:ud   r12.0<1;1,0>:ud   r2.6<0;1,0>:d   
        shr (8|M0)               acc2.0<1>:ud  r13.0<1;1,0>:ud   r2.6<0;1,0>:d   
        shr (8|M0)               r30.0<1>:ud   r14.0<1;1,0>:ud   r2.6<0;1,0>:d   
        shr (8|M0)               r29.0<1>:ud   r15.0<1;1,0>:ud   r2.6<0;1,0>:d   
        shr (8|M0)               r28.0<1>:ud   r16.0<1;1,0>:ud   r2.6<0;1,0>:d   
        shr (8|M0)               acc0.0<1>:ud  r17.0<1;1,0>:ud   r2.6<0;1,0>:d   
        shr (8|M0)               r34.0<1>:ud   r18.0<1;1,0>:ud   r2.6<0;1,0>:d   
// Load the lane's 32 bytes of fifth bits or of nibbles for the sub-block pair.
        send.ugm (8|M0)          r11      r94     null:0  0x0            0x04804580           {A@1,$11} // wr:2+0, rd:8; load.ugm.d32x8.a64
        shr (8|M0)               r11.0<1>:ud   r11.0<1;1,0>:ud   r2.2<0;1,0>:d    {$11.dst}
        shr (8|M0)               r38.0<1>:ud   r12.0<1;1,0>:ud   r2.2<0;1,0>:d   
        shr (8|M0)               r37.0<1>:ud   r13.0<1;1,0>:ud   r2.2<0;1,0>:d   
        shr (8|M0)               r12.0<1>:ud   r17.0<1;1,0>:ud   r2.2<0;1,0>:d   
        shl (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    4:w               {Compacted,I@4}
        shl (8|M0)               r37.0<1>:d    r37.0<1;1,0>:d    4:w               {Compacted,I@3}
        shl (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    4:w               {Compacted,I@3}
        and (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    269488144:d               {I@3}
        and (8|M0)               r37.0<1>:d    r37.0<1;1,0>:d    269488144:d               {I@3}
        and (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    269488144:d               {I@3}
        bfn.0xF8 (8|M0)          r11.0<1>:ud   r33.0<1;0>:ud     r2.3<0;0>:ud      r11.0<1>:ud      {I@3} // s0&s1|s2
        shr (8|M0)               r35.0<1>:ud   r15.0<1;1,0>:ud   r2.2<0;1,0>:d   
        bfn.0xF8 (8|M0)          r15.0<1>:ud   acc2.0<1;0>:ud    r2.3<0;0>:ud      r37.0<1>:ud      {I@4} // s0&s1|s2
        bfn.0xF8 (8|M0)          r37.0<1>:ud   acc0.0<1;0>:ud    r2.3<0;0>:ud      r12.0<1>:ud      {I@4} // s0&s1|s2
        mov (8|M0)               r12.0<4>:ub   r11.1<4;1,0>:ub                  {I@4}
        shr (8|M0)               r36.0<1>:ud   r14.0<1;1,0>:ud   r2.2<0;1,0>:d   
        shl (8|M0)               r38.0<1>:d    r38.0<1;1,0>:d    4:w               {Compacted}
        shr (8|M0)               r14.0<1>:ud   r16.0<1;1,0>:ud   r2.2<0;1,0>:d   
        mov (8|M0)               r12.0<2>:hf   r12.0<4;1,0>:ub                  {I@4}
        mov (8|M0)               r27.0<2>:hf   r11.0<4;1,0>:ub                 
        shl (8|M0)               r36.0<1>:d    r36.0<1;1,0>:d    4:w               {Compacted,I@3}
        and (8|M0)               r38.0<1>:d    r38.0<1;1,0>:d    269488144:d               {I@3}
        shl (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    4:w               {Compacted,I@3}
        mov (8|M0)               r27.1<2>:uw   r12.0<2;1,0>:uw                  {A@1}
        mov (8|M0)               r12.0<4>:ub   r11.2<4;1,0>:ub                 
        mov (8|M0)               r11.0<4>:ub   r11.3<4;1,0>:ub                 
        and (8|M0)               r36.0<1>:d    r36.0<1;1,0>:d    269488144:d               {I@6}
        bfn.0xF8 (8|M0)          r13.0<1>:ud   r32.0<1;0>:ud     r2.3<0;0>:ud      r38.0<1>:ud      {I@6} // s0&s1|s2
        and (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    269488144:d               {I@6}
        mov (8|M0)               r11.0<2>:hf   r11.0<4;1,0>:ub                  {I@4}
        shl (8|M0)               r35.0<1>:d    r35.0<1;1,0>:d    4:w               {Compacted}
        bfn.0xF8 (8|M0)          r16.0<1>:ud   r30.0<1;0>:ud     r2.3<0;0>:ud      r36.0<1>:ud      {I@4} // s0&s1|s2
        bfn.0xF8 (8|M0)          r36.0<1>:ud   r28.0<1;0>:ud     r2.3<0;0>:ud      r14.0<1>:ud      {I@3} // s0&s1|s2
        mov (8|M0)               r28.0<2>:hf   r12.0<4;1,0>:ub                  {I@1}
        mov (8|M0)               r28.1<2>:uw   r11.0<2;1,0>:uw                  {A@1}
        mov (8|M0)               r11.0<4>:ub   r13.1<4;1,0>:ub                 
        and (8|M0)               r35.0<1>:d    r35.0<1;1,0>:d    269488144:d              
        mov (8|M0)               r11.0<2>:hf   r11.0<4;1,0>:ub                  {I@2}
        bfn.0xF8 (8|M0)          r35.0<1>:ud   r29.0<1;0>:ud     r2.3<0;0>:ud      r35.0<1>:ud      {I@1} // s0&s1|s2
        mov (8|M0)               r29.0<2>:hf   r13.0<4;1,0>:ub                  {I@1}
        mov (8|M0)               r29.1<2>:uw   r11.0<2;1,0>:uw                  {A@1}
        mov (8|M0)               r11.0<4>:ub   r13.2<4;1,0>:ub                 
        mov (8|M0)               r31.0<2>:hf   r15.0<4;1,0>:ub                 
        mov (8|M0)               r30.0<2>:hf   r11.0<4;1,0>:ub                  {I@1}
        mov (8|M0)               r11.0<4>:ub   r13.3<4;1,0>:ub                  {F@1}
        shr (8|M0)               r17.0<1>:ud   r18.0<1;1,0>:ud   r2.2<0;1,0>:d   
        mov (8|M0)               r11.0<2>:hf   r11.0<4;1,0>:ub                  {I@2}
        shl (8|M0)               r17.0<1>:d    r17.0<1;1,0>:d    4:w               {Compacted,I@1}
        mov (8|M0)               r30.1<2>:uw   r11.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r11.0<4>:ub   r15.1<4;1,0>:ub                 
        mov (8|M0)               r33.0<2>:hf   r16.0<4;1,0>:ub                 
        mov (8|M0)               r11.0<2>:hf   r11.0<4;1,0>:ub                  {I@1}
        and (8|M0)               r17.0<1>:d    r17.0<1;1,0>:d    269488144:d              
        mov (8|M0)               r31.1<2>:uw   r11.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r11.0<4>:ub   r15.2<4;1,0>:ub                 
        mov (8|M0)               r39.0<4>:ub   r35.1<4;1,0>:ub                 
        mov (8|M0)               r32.0<2>:hf   r11.0<4;1,0>:ub                  {I@2}
        mov (8|M0)               r11.0<4>:ub   r15.3<4;1,0>:ub                  {F@1}
        bfn.0xF8 (8|M0)          r38.0<1>:ud   r34.0<1;0>:ud     r2.3<0;0>:ud      r17.0<1>:ud      // s0&s1|s2
        mov (8|M0)               r11.0<2>:hf   r11.0<4;1,0>:ub                  {I@2}
        mov (8|M0)               r39.0<2>:hf   r39.0<4;1,0>:ub                 
        mov (8|M0)               r32.1<2>:uw   r11.0<2;1,0>:uw                  {F@2}
        mov (8|M0)               r11.0<4>:ub   r16.1<4;1,0>:ub                 
        mov (8|M0)               r13.0<2>:hf   r36.0<4;1,0>:ub                 
        mov (8|M0)               r11.0<2>:hf   r11.0<4;1,0>:ub                  {I@1}
        mov (8|M0)               r15.0<2>:hf   r37.0<4;1,0>:ub                 
        mov (8|M0)               r33.1<2>:uw   r11.0<2;1,0>:uw                  {F@2}
        mov (8|M0)               r11.0<4>:ub   r16.2<4;1,0>:ub                 
        mov (8|M0)               r17.0<2>:hf   r38.0<4;1,0>:ub                 
        mov (8|M0)               r34.0<2>:hf   r11.0<4;1,0>:ub                  {I@1}
        mov (8|M0)               r11.0<4>:ub   r16.3<4;1,0>:ub                  {F@1}
        mov (8|M0)               r11.0<2>:hf   r11.0<4;1,0>:ub                  {I@1}
        mov (8|M0)               r34.1<2>:uw   r11.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r11.0<2>:hf   r35.0<4;1,0>:ub                  {I@1}
        mov (8|M0)               r11.1<2>:uw   r39.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r39.0<4>:ub   r35.2<4;1,0>:ub                 
        mov (8|M0)               r35.0<4>:ub   r35.3<4;1,0>:ub                 
        mov (8|M0)               r12.0<2>:hf   r39.0<4;1,0>:ub                  {I@2}
        mov (8|M0)               r35.0<2>:hf   r35.0<4;1,0>:ub                  {I@1}
        mov (8|M0)               r12.1<2>:uw   r35.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r35.0<4>:ub   r36.1<4;1,0>:ub                 
        mov (8|M0)               r35.0<2>:hf   r35.0<4;1,0>:ub                  {I@1}
        mov (8|M0)               r13.1<2>:uw   r35.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r35.0<4>:ub   r36.2<4;1,0>:ub                 
        mov (8|M0)               r14.0<2>:hf   r35.0<4;1,0>:ub                  {I@1}
        mov (8|M0)               r35.0<4>:ub   r36.3<4;1,0>:ub                  {F@1}
        mov (8|M0)               r35.0<2>:hf   r35.0<4;1,0>:ub                  {I@1}
        mov (8|M0)               r14.1<2>:uw   r35.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r35.0<4>:ub   r37.1<4;1,0>:ub                 
        mov (8|M0)               r35.0<2>:hf   r35.0<4;1,0>:ub                  {I@1}
        mov (8|M0)               r15.1<2>:uw   r35.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r35.0<4>:ub   r37.2<4;1,0>:ub                 
        mov (8|M0)               r16.0<2>:hf   r35.0<4;1,0>:ub                  {I@1}
        mov (8|M0)               r35.0<4>:ub   r37.3<4;1,0>:ub                  {F@1}
        mov (8|M0)               r35.0<2>:hf   r35.0<4;1,0>:ub                  {I@1}
        mov (8|M0)               r16.1<2>:uw   r35.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r35.0<4>:ub   r38.1<4;1,0>:ub                 
        mov (8|M0)               r35.0<2>:hf   r35.0<4;1,0>:ub                  {I@1}
        mov (8|M0)               r17.1<2>:uw   r35.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r35.0<4>:ub   r38.2<4;1,0>:ub                 
        mov (8|M0)               r18.0<2>:hf   r35.0<4;1,0>:ub                  {I@1}
        mov (8|M0)               r35.0<4>:ub   r38.3<4;1,0>:ub                  {F@1}
        mov (8|M0)               r35.0<2>:hf   r35.0<4;1,0>:ub                  {I@1}
        mov (8|M0)               r18.1<2>:uw   r35.0<2;1,0>:uw                  {F@1}
        sync.nop                             null                             {Compacted,I@1}
// Matrix engine: second column tile, values 0-15.
        dpas.8x8 (8|M0)          r35:f         null:f            r27:hf            r51.0:hf         {$12}
// Matrix engine: second column tile, values 16-31, accumulated.
        dpas.8x8 (8|M0)          r35:f         r35:f             r11:hf            r43.0:hf         {$12}
        mov (8|M0)               r11.0<1>:f    r101.0<1;1,0>:ud                 {Compacted,$12.src}
        mul (8|M0)               acc0.0<1>:f   r105.0<1;1,0>:f   r11.0<1;1,0>:f   {Compacted,F@1}
        mad (8|M0)               r27.0<1>:f    r3.0<1;0>:f       acc0.0<1;0>:f     r35.0<1>:f       {Compacted,$12.dst}
        mad (8|M0)               acc2.0<1>:f   r4.0<1;0>:f       acc0.0<1;0>:f     r36.0<1>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r5.0<1;0>:f       acc0.0<1;0>:f     r37.0<1>:f       {Compacted}
        mad (8|M0)               r16.0<1>:f    r6.0<1;0>:f       acc0.0<1;0>:f     r38.0<1>:f       {Compacted}
        mad (8|M0)               r15.0<1>:f    r7.0<1;0>:f       acc0.0<1;0>:f     r39.0<1>:f       {Compacted}
        mad (8|M0)               r14.0<1>:f    r8.0<1;0>:f       acc0.0<1;0>:f     r40.0<1>:f       {Compacted}
        mad (8|M0)               r13.0<1>:f    r9.0<1;0>:f       acc0.0<1;0>:f     r41.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r10.0<1;0>:f      acc0.0<1;0>:f     r42.0<1>:f       {Compacted}
        mov (8|M0)               r11.0<1>:f    r100.0<1;1,0>:ud                 {Compacted}
        mul (8|M0)               acc1.0<1>:f   -r104.0<1;1,0>:f  r11.0<1;1,0>:f   {Compacted,F@1}
        mad (8|M0)               r3.0<1>:f     r27.0<1;0>:f      acc1.0<1;0>:f     r78.0<1>:f       {Compacted}
        mad (8|M0)               r4.0<1>:f     acc2.0<1;0>:f     acc1.0<1;0>:f     r77.0<1>:f      
        mad (8|M0)               r5.0<1>:f     acc3.0<1;0>:f     acc1.0<1;0>:f     r76.0<1>:f      
        mad (8|M0)               r6.0<1>:f     r16.0<1;0>:f      acc1.0<1;0>:f     r75.0<1>:f       {Compacted}
        mad (8|M0)               r7.0<1>:f     r15.0<1;0>:f      acc1.0<1;0>:f     r74.0<1>:f       {Compacted}
        mad (8|M0)               r8.0<1>:f     r14.0<1;0>:f      acc1.0<1;0>:f     r73.0<1>:f       {Compacted}
        mad (8|M0)               r9.0<1>:f     r13.0<1;0>:f      acc1.0<1;0>:f     r71.0<1>:f       {Compacted}
        mad (8|M0)               r10.0<1>:f    acc0.0<1;0>:f     acc1.0<1;0>:f     r72.0<1>:f      
L9280:
        join (8|M0)                          L9360                                
L9296:
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r2.2<0;1,0>:ud    0x7:uw             
(~f0.0) goto (8|M0)                          L9360                  L9360                
L9328:
(W)     add (1|M0)               r2.2<1>:d     r2.2<0;1,0>:d     1:w              
// Next sub-block.
(W)     jmpi                                 L2416                                
L9360:
        join (8|M0)                          L9424                                
L9376:
(W)     add (1|M0)               r107.4<1>:d   r107.4<0;1,0>:d   1:w              
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r107.4<0;1,0>:ud  r107.7<0;1,0>:ud {I@1}
// Next block.
(f1.1)  goto.b (8|M0)                        L9424                  L1520                
L9424:
        join (8|M0)                          L15656                                
L9440:
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r1.6<0;1,0>:d     r107.3<0;1,0>:d 
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r2.1<0;1,0>:d     0:w              
(~f0.1) cmp (8|M0)    (ge)f0.1   null<1>:ud    r108.0<1;1,0>:ud  r2.0<0;1,0>:ud  
(f0.1)  goto (8|M0)                          L12368                  L12368                
L9504:
(W)     mul (1|M0)               acc0.0<1>:ud  r107.3<0;1,0>:ud  r2.0<0;1,0>:uw   {F@1}
(W)     mach (1|M0)              r12.0<1>:ud   r107.3<0;1,0>:ud  r2.0<0;1,0>:ud   {AccWrEn,$3.src}
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r13.0<1>:ud   r11.0<0;1,0>:ud   r108.0<1;1,0>:ud {AccWrEn,Compacted,I@1}
        add (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud  r12.0<0;1,0>:ud 
(f0.0)  goto (8|M0)                          L9696                  L9696                
L9584:
        shl (8|M0)               r14.0<1>:d    r13.0<1;1,0>:d    2:w               {Compacted,I@3}
        shr (8|M0)               r11.0<1>:ud   r13.0<1;1,0>:ud   30:w              
        shl (8|M0)               r12.0<1>:d    r16.0<1;1,0>:d    2:w               {Compacted,I@4}
        addc (8|M0)              r17.0<1>:ud   r14.0<1;1,0>:ud   r1.4<0;1,0>:ud   {AccWrEn,Compacted,I@3}
        or (8|M0)                r12.0<1>:d    r12.0<1;1,0>:d    r11.0<1;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r14.1<2>:ud   r11.0<1;0>:ud     r12.0<1;0>:ud     r1.5<0>:ud       {I@1}
        mov (8|M0)               r14.0<2>:d    r17.0<1;1,0>:d                  
// With add set: load y[token * n + row].
        send.ugm (8|M0)          r11      r14     null:0  0x0            0x04100580           {A@1,$13} // wr:2+0, rd:1; load.ugm.d32.a64
        add (8|M0)               r83.0<1>:f    r11.0<1;1,0>:f    r83.0<1;1,0>:f   {Compacted,$13.dst}
L9696:
        join (8|M0)                          L12368                                
L9712:
(W)     mov (1|M0)               r2.2<1>:d     r1.4<0;1,0>:d                   
        shl (8|M0)               r14.0<1>:d    r13.0<1;1,0>:d    2:w               {Compacted}
        shr (8|M0)               r11.0<1>:ud   r13.0<1;1,0>:ud   30:w               {F@1}
        shl (8|M0)               r12.0<1>:d    r16.0<1;1,0>:d    2:w               {Compacted}
        addc (8|M0)              r13.0<1>:ud   r14.0<1;1,0>:ud   r2.2<0;1,0>:ud   {AccWrEn,Compacted,I@3}
(W)     mov (1|M0)               r2.1<1>:d     r1.5<0;1,0>:d                   
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r107.6<0;1,0>:ud  0x1:uw             
        or (8|M0)                r12.0<1>:d    r12.0<1;1,0>:d    r11.0<1;1,0>:d   {Compacted,I@4}
        mov (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r14.1<2>:ud   r11.0<1;0>:ud     r12.0<1;0>:ud     r2.1<0>:ud       {I@1}
        mov (8|M0)               r14.0<2>:d    r13.0<1;1,0>:d                  
// Store the sum (plus the loaded value) for a live token.
        send.ugm (8|M0)          null     r14     r83:1   0x0            0x04000584           {A@1,$14} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.0) goto (8|M0)                          L12368                  L12368                
L9880:
(W)     add (1|M0)               r2.3<1>:d     r107.3<0;1,0>:d   1:w               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.0<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r12.0<1>:ud   r2.3<0;1,0>:ud    r2.0<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r13.0<1>:ud   r11.0<0;1,0>:ud   r108.0<1;1,0>:ud {AccWrEn,Compacted,I@1}
        add (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud  r12.0<0;1,0>:ud 
(f0.0)  goto (8|M0)                          L10088                  L10088                
L9968:
        sync.nop                             null                             {Compacted,$14.src}
        shl (8|M0)               r14.0<1>:d    r13.0<1;1,0>:d    2:w               {Compacted,I@3}
        shr (8|M0)               r11.0<1>:ud   r13.0<1;1,0>:ud   30:w              
        shl (8|M0)               r12.0<1>:d    r16.0<1;1,0>:d    2:w               {Compacted,I@4}
        addc (8|M0)              r17.0<1>:ud   r14.0<1;1,0>:ud   r2.2<0;1,0>:ud   {AccWrEn,Compacted,I@3}
        or (8|M0)                r12.0<1>:d    r12.0<1;1,0>:d    r11.0<1;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r14.1<2>:ud   r11.0<1;0>:ud     r12.0<1;0>:ud     r2.1<0>:ud       {I@1}
        mov (8|M0)               r14.0<2>:d    r17.0<1;1,0>:d                  
// With add set: load y[token * n + row].
        send.ugm (8|M0)          r11      r14     null:0  0x0            0x04100580           {A@1,$15} // wr:2+0, rd:1; load.ugm.d32.a64
        add (8|M0)               r84.0<1>:f    r11.0<1;1,0>:f    r84.0<1;1,0>:f   {Compacted,$15.dst}
L10088:
        join (8|M0)                          L12368                                
L10104:
        shl (8|M0)               r14.0<1>:d    r13.0<1;1,0>:d    2:w               {Compacted,$14.src}
        shr (8|M0)               r11.0<1>:ud   r13.0<1;1,0>:ud   30:w               {F@1}
        shl (8|M0)               r12.0<1>:d    r16.0<1;1,0>:d    2:w               {Compacted}
        addc (8|M0)              r13.0<1>:ud   r14.0<1;1,0>:ud   r2.2<0;1,0>:ud   {AccWrEn,Compacted,I@3}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r107.6<0;1,0>:d   2:w              
        or (8|M0)                r12.0<1>:d    r12.0<1;1,0>:d    r11.0<1;1,0>:d   {Compacted,I@3}
        mov (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r14.1<2>:ud   r11.0<1;0>:ud     r12.0<1;0>:ud     r2.1<0>:ud       {I@1}
        mov (8|M0)               r14.0<2>:d    r13.0<1;1,0>:d                  
// Store the sum (plus the loaded value) for a live token.
        send.ugm (8|M0)          null     r14     r84:1   0x0            0x04000584           {A@1,$0} // wr:2+1, rd:0; store.ugm.d32.a64
(f0.1)  goto (8|M0)                          L12368                  L12368                
L10240:
(W)     add (1|M0)               r2.3<1>:d     r107.3<0;1,0>:d   2:w               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.0<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r12.0<1>:ud   r2.3<0;1,0>:ud    r2.0<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r13.0<1>:ud   r11.0<0;1,0>:ud   r108.0<1;1,0>:ud {AccWrEn,Compacted,I@1}
        add (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud  r12.0<0;1,0>:ud 
(f0.0)  goto (8|M0)                          L10448                  L10448                
L10328:
        sync.nop                             null                             {Compacted,$0.src}
        shl (8|M0)               r14.0<1>:d    r13.0<1;1,0>:d    2:w               {Compacted,I@3}
        shr (8|M0)               r11.0<1>:ud   r13.0<1;1,0>:ud   30:w              
        shl (8|M0)               r12.0<1>:d    r16.0<1;1,0>:d    2:w               {Compacted,I@4}
        addc (8|M0)              r17.0<1>:ud   r14.0<1;1,0>:ud   r2.2<0;1,0>:ud   {AccWrEn,Compacted,I@3}
        or (8|M0)                r12.0<1>:d    r12.0<1;1,0>:d    r11.0<1;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r14.1<2>:ud   r11.0<1;0>:ud     r12.0<1;0>:ud     r2.1<0>:ud       {I@1}
        mov (8|M0)               r14.0<2>:d    r17.0<1;1,0>:d                  
// With add set: load y[token * n + row].
        send.ugm (8|M0)          r11      r14     null:0  0x0            0x04100580           {A@1,$1} // wr:2+0, rd:1; load.ugm.d32.a64
        add (8|M0)               r85.0<1>:f    r11.0<1;1,0>:f    r85.0<1;1,0>:f   {Compacted,$1.dst}
L10448:
        join (8|M0)                          L12368                                
L10464:
        shl (8|M0)               r14.0<1>:d    r13.0<1;1,0>:d    2:w               {Compacted,$0.src}
        shr (8|M0)               r11.0<1>:ud   r13.0<1;1,0>:ud   30:w               {F@1}
        shl (8|M0)               r12.0<1>:d    r16.0<1;1,0>:d    2:w               {Compacted}
        addc (8|M0)              r13.0<1>:ud   r14.0<1;1,0>:ud   r2.2<0;1,0>:ud   {AccWrEn,Compacted,I@3}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r107.6<0;1,0>:ud  0x3:uw             
        or (8|M0)                r12.0<1>:d    r12.0<1;1,0>:d    r11.0<1;1,0>:d   {Compacted,I@3}
        mov (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r14.1<2>:ud   r11.0<1;0>:ud     r12.0<1;0>:ud     r2.1<0>:ud       {I@1}
        mov (8|M0)               r14.0<2>:d    r13.0<1;1,0>:d                  
// Store the sum (plus the loaded value) for a live token.
        send.ugm (8|M0)          null     r14     r85:1   0x0            0x04000584           {A@1,$2} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.1) goto (8|M0)                          L12368                  L12368                
L10600:
(W)     add (1|M0)               r2.3<1>:d     r107.3<0;1,0>:d   3:w               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.0<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r12.0<1>:ud   r2.3<0;1,0>:ud    r2.0<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r13.0<1>:ud   r11.0<0;1,0>:ud   r108.0<1;1,0>:ud {AccWrEn,Compacted,I@1}
        add (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud  r12.0<0;1,0>:ud 
(f0.0)  goto (8|M0)                          L10808                  L10808                
L10688:
        sync.nop                             null                             {Compacted,$2.src}
        shl (8|M0)               r14.0<1>:d    r13.0<1;1,0>:d    2:w               {Compacted,I@3}
        shr (8|M0)               r11.0<1>:ud   r13.0<1;1,0>:ud   30:w              
        shl (8|M0)               r12.0<1>:d    r16.0<1;1,0>:d    2:w               {Compacted,I@4}
        addc (8|M0)              r17.0<1>:ud   r14.0<1;1,0>:ud   r2.2<0;1,0>:ud   {AccWrEn,Compacted,I@3}
        or (8|M0)                r12.0<1>:d    r12.0<1;1,0>:d    r11.0<1;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r14.1<2>:ud   r11.0<1;0>:ud     r12.0<1;0>:ud     r2.1<0>:ud       {I@1}
        mov (8|M0)               r14.0<2>:d    r17.0<1;1,0>:d                  
// With add set: load y[token * n + row].
        send.ugm (8|M0)          r11      r14     null:0  0x0            0x04100580           {A@1,$4} // wr:2+0, rd:1; load.ugm.d32.a64
        add (8|M0)               r86.0<1>:f    r11.0<1;1,0>:f    r86.0<1;1,0>:f   {Compacted,$4.dst}
L10808:
        join (8|M0)                          L12368                                
L10824:
        shl (8|M0)               r14.0<1>:d    r13.0<1;1,0>:d    2:w               {Compacted,$2.src}
        shr (8|M0)               r11.0<1>:ud   r13.0<1;1,0>:ud   30:w               {F@1}
        shl (8|M0)               r12.0<1>:d    r16.0<1;1,0>:d    2:w               {Compacted}
        addc (8|M0)              r13.0<1>:ud   r14.0<1;1,0>:ud   r2.2<0;1,0>:ud   {AccWrEn,Compacted,I@3}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r107.6<0;1,0>:d   4:w              
        or (8|M0)                r12.0<1>:d    r12.0<1;1,0>:d    r11.0<1;1,0>:d   {Compacted,I@3}
        mov (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r14.1<2>:ud   r11.0<1;0>:ud     r12.0<1;0>:ud     r2.1<0>:ud       {I@1}
        mov (8|M0)               r14.0<2>:d    r13.0<1;1,0>:d                  
// Store the sum (plus the loaded value) for a live token.
        send.ugm (8|M0)          null     r14     r86:1   0x0            0x04000584           {A@1,$5} // wr:2+1, rd:0; store.ugm.d32.a64
(f1.0)  goto (8|M0)                          L12368                  L12368                
L10960:
(W)     add (1|M0)               r2.3<1>:d     r107.3<0;1,0>:d   4:w               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.0<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r12.0<1>:ud   r2.3<0;1,0>:ud    r2.0<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r13.0<1>:ud   r11.0<0;1,0>:ud   r108.0<1;1,0>:ud {AccWrEn,Compacted,I@1}
        add (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud  r12.0<0;1,0>:ud 
(f0.0)  goto (8|M0)                          L11168                  L11168                
L11048:
        sync.nop                             null                             {Compacted,$5.src}
        shl (8|M0)               r14.0<1>:d    r13.0<1;1,0>:d    2:w               {Compacted,I@3}
        shr (8|M0)               r11.0<1>:ud   r13.0<1;1,0>:ud   30:w              
        shl (8|M0)               r12.0<1>:d    r16.0<1;1,0>:d    2:w               {Compacted,I@4}
        addc (8|M0)              r17.0<1>:ud   r14.0<1;1,0>:ud   r2.2<0;1,0>:ud   {AccWrEn,Compacted,I@3}
        or (8|M0)                r12.0<1>:d    r12.0<1;1,0>:d    r11.0<1;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r14.1<2>:ud   r11.0<1;0>:ud     r12.0<1;0>:ud     r2.1<0>:ud       {I@1}
        mov (8|M0)               r14.0<2>:d    r17.0<1;1,0>:d                  
// With add set: load y[token * n + row].
        send.ugm (8|M0)          r11      r14     null:0  0x0            0x04100580           {A@1,$6} // wr:2+0, rd:1; load.ugm.d32.a64
        add (8|M0)               r87.0<1>:f    r11.0<1;1,0>:f    r87.0<1;1,0>:f   {Compacted,$6.dst}
L11168:
        join (8|M0)                          L12368                                
L11184:
        shl (8|M0)               r14.0<1>:d    r13.0<1;1,0>:d    2:w               {Compacted,$5.src}
        shr (8|M0)               r11.0<1>:ud   r13.0<1;1,0>:ud   30:w               {F@1}
        shl (8|M0)               r12.0<1>:d    r16.0<1;1,0>:d    2:w               {Compacted}
        addc (8|M0)              r13.0<1>:ud   r14.0<1;1,0>:ud   r2.2<0;1,0>:ud   {AccWrEn,Compacted,I@3}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r107.6<0;1,0>:ud  0x5:uw             
        or (8|M0)                r12.0<1>:d    r12.0<1;1,0>:d    r11.0<1;1,0>:d   {Compacted,I@3}
        mov (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r14.1<2>:ud   r11.0<1;0>:ud     r12.0<1;0>:ud     r2.1<0>:ud       {I@1}
        mov (8|M0)               r14.0<2>:d    r13.0<1;1,0>:d                  
// Store the sum (plus the loaded value) for a live token.
        send.ugm (8|M0)          null     r14     r87:1   0x0            0x04000584           {A@1,$7} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.1) goto (8|M0)                          L12368                  L12368                
L11320:
(W)     add (1|M0)               r2.3<1>:d     r107.3<0;1,0>:d   5:w               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.0<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r12.0<1>:ud   r2.3<0;1,0>:ud    r2.0<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r13.0<1>:ud   r11.0<0;1,0>:ud   r108.0<1;1,0>:ud {AccWrEn,Compacted,I@1}
        add (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud  r12.0<0;1,0>:ud 
(f0.0)  goto (8|M0)                          L11528                  L11528                
L11408:
        sync.nop                             null                             {Compacted,$7.src}
        shl (8|M0)               r14.0<1>:d    r13.0<1;1,0>:d    2:w               {Compacted,I@3}
        shr (8|M0)               r11.0<1>:ud   r13.0<1;1,0>:ud   30:w              
        shl (8|M0)               r12.0<1>:d    r16.0<1;1,0>:d    2:w               {Compacted,I@4}
        addc (8|M0)              r17.0<1>:ud   r14.0<1;1,0>:ud   r2.2<0;1,0>:ud   {AccWrEn,Compacted,I@3}
        or (8|M0)                r12.0<1>:d    r12.0<1;1,0>:d    r11.0<1;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r14.1<2>:ud   r11.0<1;0>:ud     r12.0<1;0>:ud     r2.1<0>:ud       {I@1}
        mov (8|M0)               r14.0<2>:d    r17.0<1;1,0>:d                  
// With add set: load y[token * n + row].
        send.ugm (8|M0)          r11      r14     null:0  0x0            0x04100580           {A@1,$8} // wr:2+0, rd:1; load.ugm.d32.a64
        add (8|M0)               r90.0<1>:f    r11.0<1;1,0>:f    r90.0<1;1,0>:f   {Compacted,$8.dst}
L11528:
        join (8|M0)                          L12368                                
L11544:
        shl (8|M0)               r14.0<1>:d    r13.0<1;1,0>:d    2:w               {Compacted,$7.src}
        shr (8|M0)               r11.0<1>:ud   r13.0<1;1,0>:ud   30:w               {F@1}
        shl (8|M0)               r12.0<1>:d    r16.0<1;1,0>:d    2:w               {Compacted}
        addc (8|M0)              r13.0<1>:ud   r14.0<1;1,0>:ud   r2.2<0;1,0>:ud   {AccWrEn,Compacted,I@3}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r107.6<0;1,0>:d   6:w              
        or (8|M0)                r12.0<1>:d    r12.0<1;1,0>:d    r11.0<1;1,0>:d   {Compacted,I@3}
        mov (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r14.1<2>:ud   r11.0<1;0>:ud     r12.0<1;0>:ud     r2.1<0>:ud       {I@1}
        mov (8|M0)               r14.0<2>:d    r13.0<1;1,0>:d                  
// Store the sum (plus the loaded value) for a live token.
        send.ugm (8|M0)          null     r14     r90:1   0x0            0x04000584           {A@1,$9} // wr:2+1, rd:0; store.ugm.d32.a64
(f1.1)  goto (8|M0)                          L12368                  L12368                
L11680:
(W)     add (1|M0)               r2.3<1>:d     r107.3<0;1,0>:d   6:w               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.0<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r12.0<1>:ud   r2.3<0;1,0>:ud    r2.0<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r13.0<1>:ud   r11.0<0;1,0>:ud   r108.0<1;1,0>:ud {AccWrEn,Compacted,I@1}
        add (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud  r12.0<0;1,0>:ud 
(f0.0)  goto (8|M0)                          L11888                  L11888                
L11768:
        sync.nop                             null                             {Compacted,$9.src}
        shl (8|M0)               r14.0<1>:d    r13.0<1;1,0>:d    2:w               {Compacted,I@3}
        shr (8|M0)               r11.0<1>:ud   r13.0<1;1,0>:ud   30:w              
        shl (8|M0)               r12.0<1>:d    r16.0<1;1,0>:d    2:w               {Compacted,I@4}
        addc (8|M0)              r17.0<1>:ud   r14.0<1;1,0>:ud   r2.2<0;1,0>:ud   {AccWrEn,Compacted,I@3}
        or (8|M0)                r12.0<1>:d    r12.0<1;1,0>:d    r11.0<1;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r14.1<2>:ud   r11.0<1;0>:ud     r12.0<1;0>:ud     r2.1<0>:ud       {I@1}
        mov (8|M0)               r14.0<2>:d    r17.0<1;1,0>:d                  
// With add set: load y[token * n + row].
        send.ugm (8|M0)          r11      r14     null:0  0x0            0x04100580           {A@1,$10} // wr:2+0, rd:1; load.ugm.d32.a64
        add (8|M0)               r91.0<1>:f    r11.0<1;1,0>:f    r91.0<1;1,0>:f   {Compacted,$10.dst}
L11888:
        join (8|M0)                          L12368                                
L11904:
        shl (8|M0)               r14.0<1>:d    r13.0<1;1,0>:d    2:w               {Compacted,$9.src}
        shr (8|M0)               r11.0<1>:ud   r13.0<1;1,0>:ud   30:w               {F@1}
        shl (8|M0)               r12.0<1>:d    r16.0<1;1,0>:d    2:w               {Compacted}
        addc (8|M0)              r13.0<1>:ud   r14.0<1;1,0>:ud   r2.2<0;1,0>:ud   {AccWrEn,Compacted,I@3}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r107.6<0;1,0>:ud  0x7:uw             
        or (8|M0)                r12.0<1>:d    r12.0<1;1,0>:d    r11.0<1;1,0>:d   {Compacted,I@3}
        mov (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r14.1<2>:ud   r11.0<1;0>:ud     r12.0<1;0>:ud     r2.1<0>:ud       {I@1}
        mov (8|M0)               r14.0<2>:d    r13.0<1;1,0>:d                  
// Store the sum (plus the loaded value) for a live token.
        send.ugm (8|M0)          null     r14     r91:1   0x0            0x04000584           {A@1,$11} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.0) goto (8|M0)                          L12368                  L12368                
L12040:
(W)     add (1|M0)               r2.3<1>:d     r107.3<0;1,0>:d   7:w               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.0<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r12.0<1>:ud   r2.3<0;1,0>:ud    r2.0<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r13.0<1>:ud   r11.0<0;1,0>:ud   r108.0<1;1,0>:ud {AccWrEn,Compacted,I@1}
        add (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud  r12.0<0;1,0>:ud 
(f0.0)  goto (8|M0)                          L12248                  L12248                
L12128:
        sync.nop                             null                             {Compacted,$11.src}
        shl (8|M0)               r14.0<1>:d    r13.0<1;1,0>:d    2:w               {Compacted,I@3}
        shr (8|M0)               r11.0<1>:ud   r13.0<1;1,0>:ud   30:w              
        shl (8|M0)               r12.0<1>:d    r16.0<1;1,0>:d    2:w               {Compacted,I@4}
        addc (8|M0)              r17.0<1>:ud   r14.0<1;1,0>:ud   r2.2<0;1,0>:ud   {AccWrEn,Compacted,I@3}
        or (8|M0)                r12.0<1>:d    r12.0<1;1,0>:d    r11.0<1;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r14.1<2>:ud   r11.0<1;0>:ud     r12.0<1;0>:ud     r2.1<0>:ud       {I@1}
        mov (8|M0)               r14.0<2>:d    r17.0<1;1,0>:d                  
// With add set: load y[token * n + row].
        send.ugm (8|M0)          r11      r14     null:0  0x0            0x04100580           {A@1,$12} // wr:2+0, rd:1; load.ugm.d32.a64
        add (8|M0)               r92.0<1>:f    r11.0<1;1,0>:f    r92.0<1;1,0>:f   {Compacted,$12.dst}
L12248:
        join (8|M0)                          L12368                                
L12264:
        shl (8|M0)               r14.0<1>:d    r13.0<1;1,0>:d    2:w               {Compacted,$11.src}
        shr (8|M0)               r11.0<1>:ud   r13.0<1;1,0>:ud   30:w               {F@1}
        shl (8|M0)               r12.0<1>:d    r16.0<1;1,0>:d    2:w               {Compacted}
        addc (8|M0)              r13.0<1>:ud   r14.0<1;1,0>:ud   r2.2<0;1,0>:ud   {AccWrEn,Compacted,I@3}
        or (8|M0)                r12.0<1>:d    r12.0<1;1,0>:d    r11.0<1;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r14.1<2>:ud   r11.0<1;0>:ud     r12.0<1;0>:ud     r2.1<0>:ud       {I@1}
        mov (8|M0)               r14.0<2>:d    r13.0<1;1,0>:d                  
// Store the sum (plus the loaded value) for a live token.
        send.ugm (8|M0)          null     r14     r92:1   0x0            0x04000584           {A@1,$13} // wr:2+1, rd:0; store.ugm.d32.a64
L12368:
        join (8|M0)                          L15656                                
L12384:
(W)     or (1|M0)                r2.1<1>:d     r111.3<0;1,0>:d   8:w              
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r1.6<0;1,0>:d     r107.3<0;1,0>:d 
        add (8|M0)               r11.0<1>:d    r2.1<0;1,0>:d     r106.0<1;1,0>:d  {Compacted,I@2}
(~f1.1) cmp (8|M0)    (ge)f1.1   null<1>:ud    r11.0<1;1,0>:ud   r2.0<0;1,0>:ud   {I@1}
(f1.1)  goto (8|M0)                          L15656                  L15656                
L12456:
(W)     mul (1|M0)               acc0.0<1>:ud  r107.3<0;1,0>:ud  r2.0<0;1,0>:uw  
(W)     mach (1|M0)              r13.0<1>:ud   r107.3<0;1,0>:ud  r2.0<0;1,0>:ud   {AccWrEn,$3.src}
(W)     mov (1|M0)               r12.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.allrd                           ($0,$2,$5,$7,$9,$11,$13,$14)                
        addc (8|M0)              r14.0<1>:ud   r12.0<0;1,0>:ud   r11.0<1;1,0>:ud  {AccWrEn,Compacted,I@1}
        add (8|M0)               r15.0<1>:ud   acc0.0<1;1,0>:ud  r13.0<0;1,0>:ud 
(f0.0)  goto (8|M0)                          L12680                  L12680                
L12552:
        shl (8|M0)               r16.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted,I@3}
        shr (8|M0)               r12.0<1>:ud   r14.0<1;1,0>:ud   30:w              
        shl (8|M0)               r13.0<1>:d    r15.0<1;1,0>:d    2:w               {Compacted,I@4}
        addc (8|M0)              r18.0<1>:ud   r16.0<1;1,0>:ud   r1.4<0;1,0>:ud   {AccWrEn,Compacted,I@3}
        or (8|M0)                r13.0<1>:d    r13.0<1;1,0>:d    r12.0<1;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r16.1<2>:ud   r12.0<1;0>:ud     r13.0<1;0>:ud     r1.5<0>:ud       {I@1}
        mov (8|M0)               r16.0<2>:d    r18.0<1;1,0>:d                  
// With add set: load y[token * n + row].
        send.ugm (8|M0)          r12      r16     null:0  0x0            0x04100580           {A@1,$15} // wr:2+0, rd:1; load.ugm.d32.a64
        add (8|M0)               r16.0<1>:f    r12.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$15.dst}
        goto (8|M0)                          L12680                  L12704                
L12680:
        join (8|M0)                          L12704                                
L12696:
        mov (8|M0)               r16.0<1>:f    r3.0<1;1,0>:f                    {Compacted}
L12704:
        join (8|M0)                          L15656                                
L12720:
(W)     mov (1|M0)               r2.2<1>:d     r1.4<0;1,0>:d                   
        shl (8|M0)               r17.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted}
        shr (8|M0)               r12.0<1>:ud   r14.0<1;1,0>:ud   30:w               {F@2}
        shl (8|M0)               r13.0<1>:d    r15.0<1;1,0>:d    2:w               {Compacted}
        addc (8|M0)              r17.0<1>:ud   r17.0<1;1,0>:ud   r2.2<0;1,0>:ud   {AccWrEn,Compacted,I@3}
(W)     mov (1|M0)               r2.1<1>:d     r1.5<0;1,0>:d                   
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r107.6<0;1,0>:ud  0x1:uw             
        or (8|M0)                r13.0<1>:d    r13.0<1;1,0>:d    r12.0<1;1,0>:d   {Compacted,I@4}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r14.1<2>:ud   r12.0<1;0>:ud     r13.0<1;0>:ud     r2.1<0>:ud       {I@1}
        mov (8|M0)               r14.0<2>:d    r17.0<1;1,0>:d                  
// Store the sum (plus the loaded value) for a live token.
        send.ugm (8|M0)          null     r14     r16:1   0x0            0x04000584           {A@1,$0} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.1) goto (8|M0)                          L15656                  L15656                
L12888:
(W)     add (1|M0)               r2.3<1>:d     r107.3<0;1,0>:d   1:w               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.0<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r13.0<1>:ud   r2.3<0;1,0>:ud    r2.0<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r12.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$0.src}
        addc (8|M0)              r14.0<1>:ud   r12.0<0;1,0>:ud   r11.0<1;1,0>:ud  {AccWrEn,Compacted,I@1}
        add (8|M0)               r15.0<1>:ud   acc0.0<1;1,0>:ud  r13.0<0;1,0>:ud 
(f0.0)  goto (8|M0)                          L13112                  L13112                
L12984:
        shl (8|M0)               r16.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted,I@3}
        shr (8|M0)               r12.0<1>:ud   r14.0<1;1,0>:ud   30:w              
        shl (8|M0)               r13.0<1>:d    r15.0<1;1,0>:d    2:w               {Compacted,I@4}
        addc (8|M0)              r18.0<1>:ud   r16.0<1;1,0>:ud   r2.2<0;1,0>:ud   {AccWrEn,Compacted,I@3}
        or (8|M0)                r13.0<1>:d    r13.0<1;1,0>:d    r12.0<1;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r16.1<2>:ud   r12.0<1;0>:ud     r13.0<1;0>:ud     r2.1<0>:ud       {I@1}
        mov (8|M0)               r16.0<2>:d    r18.0<1;1,0>:d                  
// With add set: load y[token * n + row].
        send.ugm (8|M0)          r12      r16     null:0  0x0            0x04100580           {A@1,$1} // wr:2+0, rd:1; load.ugm.d32.a64
        add (8|M0)               r16.0<1>:f    r12.0<1;1,0>:f    r4.0<1;1,0>:f    {Compacted,$1.dst}
        goto (8|M0)                          L13112                  L13136                
L13112:
        join (8|M0)                          L13136                                
L13128:
        mov (8|M0)               r16.0<1>:f    r4.0<1;1,0>:f                    {Compacted}
L13136:
        join (8|M0)                          L15656                                
L13152:
        shl (8|M0)               r17.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted}
        shr (8|M0)               r12.0<1>:ud   r14.0<1;1,0>:ud   30:w               {F@2}
        shl (8|M0)               r13.0<1>:d    r15.0<1;1,0>:d    2:w               {Compacted}
        addc (8|M0)              r17.0<1>:ud   r17.0<1;1,0>:ud   r2.2<0;1,0>:ud   {AccWrEn,Compacted,I@3}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r107.6<0;1,0>:d   2:w              
        or (8|M0)                r13.0<1>:d    r13.0<1;1,0>:d    r12.0<1;1,0>:d   {Compacted,I@3}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r14.1<2>:ud   r12.0<1;0>:ud     r13.0<1;0>:ud     r2.1<0>:ud       {I@1}
        mov (8|M0)               r14.0<2>:d    r17.0<1;1,0>:d                  
// Store the sum (plus the loaded value) for a live token.
        send.ugm (8|M0)          null     r14     r16:1   0x0            0x04000584           {A@1,$2} // wr:2+1, rd:0; store.ugm.d32.a64
(f1.1)  goto (8|M0)                          L15656                  L15656                
L13288:
(W)     add (1|M0)               r2.3<1>:d     r107.3<0;1,0>:d   2:w               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.0<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r13.0<1>:ud   r2.3<0;1,0>:ud    r2.0<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r12.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$2.src}
        addc (8|M0)              r14.0<1>:ud   r12.0<0;1,0>:ud   r11.0<1;1,0>:ud  {AccWrEn,Compacted,I@1}
        add (8|M0)               r15.0<1>:ud   acc0.0<1;1,0>:ud  r13.0<0;1,0>:ud 
(f0.0)  goto (8|M0)                          L13512                  L13512                
L13384:
        shl (8|M0)               r16.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted,I@3}
        shr (8|M0)               r12.0<1>:ud   r14.0<1;1,0>:ud   30:w              
        shl (8|M0)               r13.0<1>:d    r15.0<1;1,0>:d    2:w               {Compacted,I@4}
        addc (8|M0)              r18.0<1>:ud   r16.0<1;1,0>:ud   r2.2<0;1,0>:ud   {AccWrEn,Compacted,I@3}
        or (8|M0)                r13.0<1>:d    r13.0<1;1,0>:d    r12.0<1;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r16.1<2>:ud   r12.0<1;0>:ud     r13.0<1;0>:ud     r2.1<0>:ud       {I@1}
        mov (8|M0)               r16.0<2>:d    r18.0<1;1,0>:d                  
// With add set: load y[token * n + row].
        send.ugm (8|M0)          r12      r16     null:0  0x0            0x04100580           {A@1,$3} // wr:2+0, rd:1; load.ugm.d32.a64
        add (8|M0)               r16.0<1>:f    r12.0<1;1,0>:f    r5.0<1;1,0>:f    {Compacted,$3.dst}
        goto (8|M0)                          L13512                  L13536                
L13512:
        join (8|M0)                          L13536                                
L13528:
        mov (8|M0)               r16.0<1>:f    r5.0<1;1,0>:f                    {Compacted}
L13536:
        join (8|M0)                          L15656                                
L13552:
        shl (8|M0)               r17.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted}
        shr (8|M0)               r12.0<1>:ud   r14.0<1;1,0>:ud   30:w               {F@2}
        shl (8|M0)               r13.0<1>:d    r15.0<1;1,0>:d    2:w               {Compacted}
        addc (8|M0)              r17.0<1>:ud   r17.0<1;1,0>:ud   r2.2<0;1,0>:ud   {AccWrEn,Compacted,I@3}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r107.6<0;1,0>:ud  0x3:uw             
        or (8|M0)                r13.0<1>:d    r13.0<1;1,0>:d    r12.0<1;1,0>:d   {Compacted,I@3}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r14.1<2>:ud   r12.0<1;0>:ud     r13.0<1;0>:ud     r2.1<0>:ud       {I@1}
        mov (8|M0)               r14.0<2>:d    r17.0<1;1,0>:d                  
// Store the sum (plus the loaded value) for a live token.
        send.ugm (8|M0)          null     r14     r16:1   0x0            0x04000584           {A@1,$4} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.0) goto (8|M0)                          L15656                  L15656                
L13688:
(W)     add (1|M0)               r2.3<1>:d     r107.3<0;1,0>:d   3:w               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.0<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r13.0<1>:ud   r2.3<0;1,0>:ud    r2.0<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r12.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$4.src}
        addc (8|M0)              r14.0<1>:ud   r12.0<0;1,0>:ud   r11.0<1;1,0>:ud  {AccWrEn,Compacted,I@1}
        add (8|M0)               r15.0<1>:ud   acc0.0<1;1,0>:ud  r13.0<0;1,0>:ud 
(f0.0)  goto (8|M0)                          L13912                  L13912                
L13784:
        shl (8|M0)               r16.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted,I@3}
        shr (8|M0)               r12.0<1>:ud   r14.0<1;1,0>:ud   30:w              
        shl (8|M0)               r13.0<1>:d    r15.0<1;1,0>:d    2:w               {Compacted,I@4}
        addc (8|M0)              r18.0<1>:ud   r16.0<1;1,0>:ud   r2.2<0;1,0>:ud   {AccWrEn,Compacted,I@3}
        or (8|M0)                r13.0<1>:d    r13.0<1;1,0>:d    r12.0<1;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r16.1<2>:ud   r12.0<1;0>:ud     r13.0<1;0>:ud     r2.1<0>:ud       {I@1}
        mov (8|M0)               r16.0<2>:d    r18.0<1;1,0>:d                  
// With add set: load y[token * n + row].
        send.ugm (8|M0)          r12      r16     null:0  0x0            0x04100580           {A@1,$5} // wr:2+0, rd:1; load.ugm.d32.a64
        add (8|M0)               r16.0<1>:f    r12.0<1;1,0>:f    r6.0<1;1,0>:f    {Compacted,$5.dst}
        goto (8|M0)                          L13912                  L13936                
L13912:
        join (8|M0)                          L13936                                
L13928:
        mov (8|M0)               r16.0<1>:f    r6.0<1;1,0>:f                    {Compacted}
L13936:
        join (8|M0)                          L15656                                
L13952:
        shl (8|M0)               r17.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted}
        shr (8|M0)               r12.0<1>:ud   r14.0<1;1,0>:ud   30:w               {F@2}
        shl (8|M0)               r13.0<1>:d    r15.0<1;1,0>:d    2:w               {Compacted}
        addc (8|M0)              r17.0<1>:ud   r17.0<1;1,0>:ud   r2.2<0;1,0>:ud   {AccWrEn,Compacted,I@3}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r107.6<0;1,0>:d   4:w              
        or (8|M0)                r13.0<1>:d    r13.0<1;1,0>:d    r12.0<1;1,0>:d   {Compacted,I@3}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r14.1<2>:ud   r12.0<1;0>:ud     r13.0<1;0>:ud     r2.1<0>:ud       {I@1}
        mov (8|M0)               r14.0<2>:d    r17.0<1;1,0>:d                  
// Store the sum (plus the loaded value) for a live token.
        send.ugm (8|M0)          null     r14     r16:1   0x0            0x04000584           {A@1,$6} // wr:2+1, rd:0; store.ugm.d32.a64
(f0.1)  goto (8|M0)                          L15656                  L15656                
L14088:
(W)     add (1|M0)               r2.3<1>:d     r107.3<0;1,0>:d   4:w               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.0<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r13.0<1>:ud   r2.3<0;1,0>:ud    r2.0<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r12.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$6.src}
        addc (8|M0)              r14.0<1>:ud   r12.0<0;1,0>:ud   r11.0<1;1,0>:ud  {AccWrEn,Compacted,I@1}
        add (8|M0)               r15.0<1>:ud   acc0.0<1;1,0>:ud  r13.0<0;1,0>:ud 
(f0.0)  goto (8|M0)                          L14312                  L14312                
L14184:
        shl (8|M0)               r16.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted,I@3}
        shr (8|M0)               r12.0<1>:ud   r14.0<1;1,0>:ud   30:w              
        shl (8|M0)               r13.0<1>:d    r15.0<1;1,0>:d    2:w               {Compacted,I@4}
        addc (8|M0)              r18.0<1>:ud   r16.0<1;1,0>:ud   r2.2<0;1,0>:ud   {AccWrEn,Compacted,I@3}
        or (8|M0)                r13.0<1>:d    r13.0<1;1,0>:d    r12.0<1;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r16.1<2>:ud   r12.0<1;0>:ud     r13.0<1;0>:ud     r2.1<0>:ud       {I@1}
        mov (8|M0)               r16.0<2>:d    r18.0<1;1,0>:d                  
// With add set: load y[token * n + row].
        send.ugm (8|M0)          r12      r16     null:0  0x0            0x04100580           {A@1,$7} // wr:2+0, rd:1; load.ugm.d32.a64
        add (8|M0)               r16.0<1>:f    r12.0<1;1,0>:f    r7.0<1;1,0>:f    {Compacted,$7.dst}
        goto (8|M0)                          L14312                  L14336                
L14312:
        join (8|M0)                          L14336                                
L14328:
        mov (8|M0)               r16.0<1>:f    r7.0<1;1,0>:f                    {Compacted}
L14336:
        join (8|M0)                          L15656                                
L14352:
        shl (8|M0)               r17.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted}
        shr (8|M0)               r12.0<1>:ud   r14.0<1;1,0>:ud   30:w               {F@2}
        shl (8|M0)               r13.0<1>:d    r15.0<1;1,0>:d    2:w               {Compacted}
        addc (8|M0)              r17.0<1>:ud   r17.0<1;1,0>:ud   r2.2<0;1,0>:ud   {AccWrEn,Compacted,I@3}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r107.6<0;1,0>:ud  0x5:uw             
        or (8|M0)                r13.0<1>:d    r13.0<1;1,0>:d    r12.0<1;1,0>:d   {Compacted,I@3}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r14.1<2>:ud   r12.0<1;0>:ud     r13.0<1;0>:ud     r2.1<0>:ud       {I@1}
        mov (8|M0)               r14.0<2>:d    r17.0<1;1,0>:d                  
// Store the sum (plus the loaded value) for a live token.
        send.ugm (8|M0)          null     r14     r16:1   0x0            0x04000584           {A@1,$8} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.1) goto (8|M0)                          L15656                  L15656                
L14488:
(W)     add (1|M0)               r2.3<1>:d     r107.3<0;1,0>:d   5:w               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.0<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r13.0<1>:ud   r2.3<0;1,0>:ud    r2.0<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r12.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$8.src}
        addc (8|M0)              r14.0<1>:ud   r12.0<0;1,0>:ud   r11.0<1;1,0>:ud  {AccWrEn,Compacted,I@1}
        add (8|M0)               r15.0<1>:ud   acc0.0<1;1,0>:ud  r13.0<0;1,0>:ud 
(f0.0)  goto (8|M0)                          L14712                  L14712                
L14584:
        shl (8|M0)               r16.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted,I@3}
        shr (8|M0)               r12.0<1>:ud   r14.0<1;1,0>:ud   30:w              
        shl (8|M0)               r13.0<1>:d    r15.0<1;1,0>:d    2:w               {Compacted,I@4}
        addc (8|M0)              r18.0<1>:ud   r16.0<1;1,0>:ud   r2.2<0;1,0>:ud   {AccWrEn,Compacted,I@3}
        or (8|M0)                r13.0<1>:d    r13.0<1;1,0>:d    r12.0<1;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r16.1<2>:ud   r12.0<1;0>:ud     r13.0<1;0>:ud     r2.1<0>:ud       {I@1}
        mov (8|M0)               r16.0<2>:d    r18.0<1;1,0>:d                  
// With add set: load y[token * n + row].
        send.ugm (8|M0)          r12      r16     null:0  0x0            0x04100580           {A@1,$9} // wr:2+0, rd:1; load.ugm.d32.a64
        add (8|M0)               r16.0<1>:f    r12.0<1;1,0>:f    r8.0<1;1,0>:f    {Compacted,$9.dst}
        goto (8|M0)                          L14712                  L14736                
L14712:
        join (8|M0)                          L14736                                
L14728:
        mov (8|M0)               r16.0<1>:f    r8.0<1;1,0>:f                    {Compacted}
L14736:
        join (8|M0)                          L15656                                
L14752:
        shl (8|M0)               r17.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted}
        shr (8|M0)               r12.0<1>:ud   r14.0<1;1,0>:ud   30:w               {F@2}
        shl (8|M0)               r13.0<1>:d    r15.0<1;1,0>:d    2:w               {Compacted}
        addc (8|M0)              r17.0<1>:ud   r17.0<1;1,0>:ud   r2.2<0;1,0>:ud   {AccWrEn,Compacted,I@3}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r107.6<0;1,0>:d   6:w              
        or (8|M0)                r13.0<1>:d    r13.0<1;1,0>:d    r12.0<1;1,0>:d   {Compacted,I@3}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r14.1<2>:ud   r12.0<1;0>:ud     r13.0<1;0>:ud     r2.1<0>:ud       {I@1}
        mov (8|M0)               r14.0<2>:d    r17.0<1;1,0>:d                  
// Store the sum (plus the loaded value) for a live token.
        send.ugm (8|M0)          null     r14     r16:1   0x0            0x04000584           {A@1,$10} // wr:2+1, rd:0; store.ugm.d32.a64
(f1.0)  goto (8|M0)                          L15656                  L15656                
L14888:
(W)     add (1|M0)               r2.3<1>:d     r107.3<0;1,0>:d   6:w               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.0<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r13.0<1>:ud   r2.3<0;1,0>:ud    r2.0<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r12.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$10.src}
        addc (8|M0)              r14.0<1>:ud   r12.0<0;1,0>:ud   r11.0<1;1,0>:ud  {AccWrEn,Compacted,I@1}
        add (8|M0)               r15.0<1>:ud   acc0.0<1;1,0>:ud  r13.0<0;1,0>:ud 
(f0.0)  goto (8|M0)                          L15112                  L15112                
L14984:
        shl (8|M0)               r16.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted,I@3}
        shr (8|M0)               r12.0<1>:ud   r14.0<1;1,0>:ud   30:w              
        shl (8|M0)               r13.0<1>:d    r15.0<1;1,0>:d    2:w               {Compacted,I@4}
        addc (8|M0)              r18.0<1>:ud   r16.0<1;1,0>:ud   r2.2<0;1,0>:ud   {AccWrEn,Compacted,I@3}
        or (8|M0)                r13.0<1>:d    r13.0<1;1,0>:d    r12.0<1;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r16.1<2>:ud   r12.0<1;0>:ud     r13.0<1;0>:ud     r2.1<0>:ud       {I@1}
        mov (8|M0)               r16.0<2>:d    r18.0<1;1,0>:d                  
// With add set: load y[token * n + row].
        send.ugm (8|M0)          r12      r16     null:0  0x0            0x04100580           {A@1,$11} // wr:2+0, rd:1; load.ugm.d32.a64
        add (8|M0)               r16.0<1>:f    r12.0<1;1,0>:f    r9.0<1;1,0>:f    {Compacted,$11.dst}
        goto (8|M0)                          L15112                  L15136                
L15112:
        join (8|M0)                          L15136                                
L15128:
        mov (8|M0)               r16.0<1>:f    r9.0<1;1,0>:f                    {Compacted}
L15136:
        join (8|M0)                          L15656                                
L15152:
        shl (8|M0)               r17.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted}
        shr (8|M0)               r12.0<1>:ud   r14.0<1;1,0>:ud   30:w               {F@2}
        shl (8|M0)               r13.0<1>:d    r15.0<1;1,0>:d    2:w               {Compacted}
        addc (8|M0)              r17.0<1>:ud   r17.0<1;1,0>:ud   r2.2<0;1,0>:ud   {AccWrEn,Compacted,I@3}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r107.6<0;1,0>:ud  0x7:uw             
        or (8|M0)                r13.0<1>:d    r13.0<1;1,0>:d    r12.0<1;1,0>:d   {Compacted,I@3}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r14.1<2>:ud   r12.0<1;0>:ud     r13.0<1;0>:ud     r2.1<0>:ud       {I@1}
        mov (8|M0)               r14.0<2>:d    r17.0<1;1,0>:d                  
// Store the sum (plus the loaded value) for a live token.
        send.ugm (8|M0)          null     r14     r16:1   0x0            0x04000584           {A@1,$12} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.1) goto (8|M0)                          L15656                  L15656                
L15288:
(W)     add (1|M0)               r2.3<1>:d     r107.3<0;1,0>:d   7:w               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.0<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r13.0<1>:ud   r2.3<0;1,0>:ud    r2.0<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r12.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$12.src}
        addc (8|M0)              r14.0<1>:ud   r12.0<0;1,0>:ud   r11.0<1;1,0>:ud  {AccWrEn,Compacted,I@1}
        add (8|M0)               r13.0<1>:ud   acc0.0<1;1,0>:ud  r13.0<0;1,0>:ud 
(f0.0)  goto (8|M0)                          L15512                  L15512                
L15384:
        shl (8|M0)               r15.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted,I@3}
        shr (8|M0)               r11.0<1>:ud   r14.0<1;1,0>:ud   30:w              
        shl (8|M0)               r12.0<1>:d    r13.0<1;1,0>:d    2:w               {Compacted,I@4}
        addc (8|M0)              r15.0<1>:ud   r15.0<1;1,0>:ud   r2.2<0;1,0>:ud   {AccWrEn,Compacted,I@3}
        or (8|M0)                r12.0<1>:d    r12.0<1;1,0>:d    r11.0<1;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r16.1<2>:ud   r11.0<1;0>:ud     r12.0<1;0>:ud     r2.1<0>:ud       {I@1}
        mov (8|M0)               r16.0<2>:d    r15.0<1;1,0>:d                  
// With add set: load y[token * n + row].
        send.ugm (8|M0)          r11      r16     null:0  0x0            0x04100580           {A@1,$13} // wr:2+0, rd:1; load.ugm.d32.a64
        add (8|M0)               r7.0<1>:f     r11.0<1;1,0>:f    r10.0<1;1,0>:f   {Compacted,$13.dst}
        goto (8|M0)                          L15512                  L15536                
L15512:
        join (8|M0)                          L15536                                
L15528:
        mov (8|M0)               r7.0<1>:f     r10.0<1;1,0>:f                   {Compacted}
L15536:
        join (8|M0)                          L15656                                
L15552:
        shl (8|M0)               r4.0<1>:d     r14.0<1;1,0>:d    2:w               {Compacted}
        shr (8|M0)               r3.0<1>:ud    r14.0<1;1,0>:ud   30:w              
        shl (8|M0)               r6.0<1>:d     r13.0<1;1,0>:d    2:w               {Compacted}
        addc (8|M0)              r8.0<1>:ud    r4.0<1;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn,Compacted,I@3}
        or (8|M0)                r6.0<1>:d     r6.0<1;1,0>:d     r3.0<1;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r3.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r4.1<2>:ud    r3.0<1;0>:ud      r6.0<1;0>:ud      r2.1<0>:ud       {I@1}
        mov (8|M0)               r4.0<2>:d     r8.0<1;1,0>:d                   
// Store the sum (plus the loaded value) for a live token.
        send.ugm (8|M0)          null     r4      r7:1    0x0            0x04000584           {A@1,$14} // wr:2+1, rd:0; store.ugm.d32.a64
L15656:
        join (8|M0)                          L15672                                
L15672:
(W)     mov (8|M0)               r112.0<1>:f   r67.0<1;1,0>:f                   {Compacted}
// End of thread.
(W)     send.gtwy (1|M0)         null     r112    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L15696:
(W)     mov (16|M0)              null<1>:ud    0x469B2BCA:ud                             
(W)     mov (16|M0)              null<1>:ud    0x360113F2:ud                             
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
