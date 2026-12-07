// dense_q5k_f16(words, low, weights, y, m, k, n): a batch's Q5_K projection on the matrix engine with FP16
// activations (words) and their FP16 rounding errors (low), y[token * n + row]. Subgroup of 8 = 8 tokens x 32 rows
// (four column tiles, lane = row); 256 registers per thread. Baseline ../dense_q5k_f16.cl.
L0:
(W)     mov (8|M0)               r255.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r255.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r255.2<1>:ud  r255.2<0;1,0>:ud  0x0:ud              {I@1}
// Prologue block read: local ids, the arguments and work-group sizes.
(W)     send.dc0 (8|M0)          r2       r255    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r43.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     shl (1|M0)               r2.3<1>:d     r43.6<0;1,0>:d    8:w               {A@1}
(W)     shl (1|M0)               r2.4<1>:d     r43.8<0;1,0>:ub   5:w              
(W)     shl (1|M0)               r44.0<1>:d    r43.1<0;1,0>:d    3:w               {Compacted}
(W)     add (1|M0)               r44.1<1>:d    r2.3<0;1,0>:d     r2.4<0;1,0>:d    {I@2}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r44.1<0;1,0>:ud   r2.2<0;1,0>:ud   {I@1}
(W&f0.0) cmp (8|M0)   (lt)f0.0   null<1>:ud    r44.0<0;1,0>:ud   r2.0<0;1,0>:ud  
// A token tile past m or a column tile past n stops.
(~f0.0) goto (8|M0)                          L21952                  L21952                
L216:
        mov (8|M0)               r3.0<1>:w     0x76543210:v                              
(W)     add (1|M0)               r44.2<1>:d    r2.0<0;1,0>:d     -r44.0<0;1,0>:d  {Compacted}
(W)     shr (1|M0)               r2.4<1>:ud    r2.1<0;1,0>:ud    1:w              
(W)     shr (1|M0)               r44.3<1>:ud   r2.1<0;1,0>:ud    8:w              
        mov (8|M0)               r45.0<1>:d    r3.0<1;1,0>:w                    {I@4}
(W)     sel (1|M0)    (lt)f0.0   r2.3<1>:ud    r44.2<0;1,0>:ud   0x8:uw              {I@4}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r44.3<0;1,0>:d    0:w               {I@3}
        add (8|M0)               r5.0<1>:d     r44.0<0;1,0>:d    r45.0<1;1,0>:d   {Compacted,I@3}
(W)     add3 (1|M0)              r4.0<1>:d     r44.0<0;0>:d      r2.3<0;0>:d       -1:w               {I@3}
        or (8|M0)                r46.0<1>:d    r44.1<0;1,0>:d    r45.0<1;1,0>:d   {Compacted}
        sel (8|M0)    (lt)f0.0   r6.0<1>:ud    r5.0<1;1,0>:ud    r4.0<0;1,0>:ud   {Compacted,I@2}
        mul (8|M0)               acc0.0<1>:ud  r6.0<1;1,0>:ud    r2.8<0;1,0>:uw   {I@1}
        mach (8|M0)              r8.0<1>:ud    r6.0<1;1,0>:ud    r2.4<0;1,0>:ud   {AccWrEn,Compacted}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        shl (8|M0)               r10.0<1>:d    r8.0<1;1,0>:d     2:w               {Compacted,I@2}
        shl (8|M0)               r3.0<1>:d     r7.0<1;1,0>:d     2:w               {Compacted,I@2}
        shr (8|M0)               r9.0<1>:ud    r7.0<1;1,0>:ud    30:w              
        addc (8|M0)              r47.0<1>:ud   r3.0<1;1,0>:ud    r1.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        or (8|M0)                r10.0<1>:d    r10.0<1;1,0>:d    r9.0<1;1,0>:d    {Compacted,I@2}
        add3 (8|M0)              r48.0<1>:ud   acc0.0<1;0>:ud    r10.0<1;0>:ud     r1.1<0>:ud       {I@1}
        addc (8|M0)              r49.0<1>:ud   r3.0<1;1,0>:ud    r1.2<0;1,0>:ud   {AccWrEn,Compacted}
        add3 (8|M0)              r50.0<1>:ud   acc0.0<1;0>:ud    r10.0<1;0>:ud     r1.3<0>:ud      
(~f0.0) goto (8|M0)                          L896                  L896                
L496:
        mov (8|M0)               r51.0<1>:ud   0x0:ud                             
        mov (8|M0)               r52.0<1>:ud   0x0:ud                             
        mov (8|M0)               r53.0<1>:ud   0x0:ud                             
        mov (8|M0)               r54.0<1>:ud   0x0:ud                             
        mov (8|M0)               r55.0<1>:ud   0x0:ud                             
        mov (8|M0)               r56.0<1>:ud   0x0:ud                             
        mov (8|M0)               r57.0<1>:ud   0x0:ud                             
        mov (8|M0)               r58.0<1>:ud   0x0:ud                             
        mov (8|M0)               r59.0<1>:ud   0x0:ud                             
        mov (8|M0)               r60.0<1>:ud   0x0:ud                             
        mov (8|M0)               r61.0<1>:ud   0x0:ud                             
        mov (8|M0)               r62.0<1>:ud   0x0:ud                             
        mov (8|M0)               r63.0<1>:ud   0x0:ud                             
        mov (8|M0)               r64.0<1>:ud   0x0:ud                             
        mov (8|M0)               r65.0<1>:ud   0x0:ud                             
        mov (8|M0)               r66.0<1>:ud   0x0:ud                             
        mov (8|M0)               r67.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r68.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r69.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r70.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r71.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r72.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r73.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r74.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r75.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r76.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r77.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r78.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r79.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r80.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r81.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r82.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L896                  L15176                
L896:
        join (8|M0)                          L15176                                
L912:
(W)     mul (1|M0)               r2.3<1>:d     r44.3<0;1,0>:d    176:w               {Compacted}
(W)     or (1|M0)                r2.4<1>:d     r44.1<0;1,0>:d    8:w              
(W)     or (1|M0)                r8.0<1>:d     r44.1<0;1,0>:d    16:w               {Compacted}
(W)     mov (1|M0)               r44.4<1>:f    r1.4<0;1,0>:f                   
(W)     mov (1|M0)               r44.5<1>:f    r1.5<0;1,0>:f                   
        mul (8|M0)               acc0.0<1>:ud  r46.0<1;1,0>:ud   r2.6<0;1,0>:uw   {I@3}
        add (8|M0)               r5.0<1>:d     r2.4<0;1,0>:d     r45.0<1;1,0>:d   {Compacted,I@3}
        add (8|M0)               r9.0<1>:d     r8.0<0;1,0>:d     r45.0<1;1,0>:d   {Compacted,I@3}
        mach (8|M0)              r4.0<1>:ud    r46.0<1;1,0>:ud   r2.3<0;1,0>:ud   {AccWrEn,Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r2.4<0;1,0>:ud    r2.2<0;1,0>:ud  
(W)     or (1|M0)                r2.4<1>:d     r44.1<0;1,0>:d    24:w              
        mov (8|M0)               r98.0<1>:f    r97.0<0;1,0>:f                   {Compacted}
        mov (8|M0)               r99.0<1>:d    r97.1<0;1,0>:d                  
        mov (8|M0)               r3.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mul (8|M0)               acc0.0<1>:ud  r5.0<1;1,0>:ud    r2.6<0;1,0>:uw   {I@7}
        mov (8|M0)               r84.0<1>:f    r4.0<1;1,0>:f                    {Compacted,I@6}
        mov (8|M0)               r100.0<1>:d   r97.2<0;1,0>:d                  
        mach (8|M0)              r7.0<1>:ud    r5.0<1;1,0>:ud    r2.3<0;1,0>:ud   {AccWrEn,Compacted}
        add (8|M0)               r5.0<1>:d     r2.4<0;1,0>:d     r45.0<1;1,0>:d   {Compacted,I@6}
        mov (8|M0)               r83.0<1>:f    r3.0<1;1,0>:f                    {Compacted,I@5}
        mov (8|M0)               r101.0<1>:d   r97.3<0;1,0>:d                  
        mov (8|M0)               r103.0<1>:f   r102.0<0;1,0>:f                  {Compacted}
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mul (8|M0)               acc0.0<1>:ud  r9.0<1;1,0>:ud    r2.6<0;1,0>:uw  
        mov (8|M0)               r86.0<1>:d    r7.0<1;1,0>:d                    {I@5}
        mov (8|M0)               r104.0<1>:d   r102.1<0;1,0>:d                 
        mach (8|M0)              r4.0<1>:ud    r9.0<1;1,0>:ud    r2.3<0;1,0>:ud   {AccWrEn,Compacted,F@3}
        mov (8|M0)               r85.0<1>:ud   r6.0<1;1,0>:ud                   {I@5}
        mov (8|M0)               r105.0<1>:d   r102.2<0;1,0>:d                 
        mov (8|M0)               r106.0<1>:d   r102.3<0;1,0>:d                 
        mov (8|M0)               r108.0<1>:d   r107.0<0;1,0>:d                 
        mov (8|M0)               r3.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,F@2}
        mul (8|M0)               acc0.0<1>:ud  r5.0<1;1,0>:ud    r2.6<0;1,0>:uw  
        mov (8|M0)               r109.0<1>:d   r107.1<0;1,0>:d                 
        mov (8|M0)               r110.0<1>:d   r107.2<0;1,0>:d                 
        mach (8|M0)              r7.0<1>:ud    r5.0<1;1,0>:ud    r2.3<0;1,0>:ud   {AccWrEn,Compacted}
        mov (8|M0)               r111.0<1>:d   r107.3<0;1,0>:d                 
        mov (8|M0)               r51.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r52.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r53.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        mov (8|M0)               r54.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r55.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r56.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r57.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r58.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r59.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r60.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r61.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r62.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r63.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r64.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r65.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r66.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r67.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r68.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r69.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r70.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r71.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r72.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r73.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r74.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r112.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r113.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r114.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r115.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r116.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r117.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r118.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r119.0<1>:f   0.0:f                               {Compacted}
(W)     mov (1|M0)               r44.6<1>:d    0:w                              
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r8.0<0;1,0>:ud    r2.2<0;1,0>:ud  
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r2.4<0;1,0>:ud    r2.2<0;1,0>:ud  
        mov (8|M0)               r88.0<1>:d    r4.0<1;1,0>:d                   
        mov (8|M0)               r87.0<1>:ud   r3.0<1;1,0>:ud                   {I@7}
        mov (8|M0)               r90.0<1>:d    r7.0<1;1,0>:d                    {I@7}
        mov (8|M0)               r89.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
// Loop over the k / 256 blocks: per column tile its block header, then the 8 sub-blocks.
L1752:
(W)     mul (1|M0)               r2.3<1>:d     r44.6<0;1,0>:d    176:w               {I@7}
(W)     addc (1|M0)              r120.0<1>:ud  r44.4<0;1,0>:ud   r2.3<0;1,0>:ud   {AccWrEn,I@1}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r121.0<1>:ud  r120.0<0;1,0>:ud  r83.0<1;1,0>:ud  {AccWrEn,Compacted,I@2}
(W)     add (1|M0)               r44.7<1>:ud   r3.0<0;1,0>:ud    r44.5<0;1,0>:ud  {I@2}
        mov (8|M0)               r4.0<2>:d     r121.0<1;1,0>:d                  {I@2}
        add3 (8|M0)              r122.0<1>:ud  acc0.0<1;0>:ud    r44.7<0;0>:ud     r84.0<1>:ud      {I@2}
        addc (8|M0)              r7.0<1>:ud    r121.0<1;1,0>:ud  0x2:ud              {AccWrEn,Compacted}
        mov (8|M0)               r4.1<2>:d     r122.0<1;1,0>:d                  {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r3.0<1>:ud    r121.0<1;1,0>:ud  0x4:ud              {AccWrEn,Compacted}
// Load the tile's d (half).
        send.ugm (8|M0)          r6       r4      null:0  0x0            0x04100B80           {A@3,$1} // wr:2+0, rd:1; load.ugm.d16u32.a64
        add (8|M0)               r10.1<2>:ud   r8.0<1;1,0>:ud    r122.0<1;1,0>:ud {Compacted,I@2}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
        add (8|M0)               r14.1<2>:ud   r12.0<1;1,0>:ud   r122.0<1;1,0>:ud {Compacted,I@2}
        mov (8|M0)               r14.0<2>:d    r3.0<1;1,0>:d                   
// Load the tile's dmin (half).
        send.ugm (8|M0)          r9       r10     null:0  0x0            0x04100B80           {A@3,$2} // wr:2+0, rd:1; load.ugm.d16u32.a64
// Load the tile's 12 bytes of 6-bit scales and mins.
        send.ugm (8|M0)          r125     r14     null:0  0x0            0x04302580           {A@1,$3} // wr:2+0, rd:3; load.ugm.d32x3.a64
        mov (8|M0)               r123.0<1>:uw  r6.0<2;1,0>:uw                   {$1.dst}
        mov (8|M0)               r124.0<1>:uw  r9.0<2;1,0>:uw                   {$2.dst}
(~f1.0) goto (8|M0)                          L2312                  L2312                
L2040:
        addc (8|M0)              r3.0<1>:ud    r120.0<0;1,0>:ud  r85.0<1;1,0>:ud  {AccWrEn,Compacted}
        add3 (8|M0)              r4.0<1>:ud    acc0.0<1;0>:ud    r44.7<0;0>:ud     r86.0<1>:ud     
        addc (8|M0)              r8.0<1>:ud    r3.0<1;1,0>:ud    0x2:ud              {AccWrEn,Compacted,I@2}
        mov (8|M0)               r6.0<2>:d     r3.0<1;1,0>:d                   
        mov (8|M0)               r6.1<2>:d     r4.0<1;1,0>:d                    {I@3}
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r13.0<1>:ud   r3.0<1;1,0>:ud    0x4:ud              {AccWrEn,Compacted}
// Load the tile's d (half).
        send.ugm (8|M0)          r5       r6      null:0  0x0            0x04100B80           {A@3,$4} // wr:2+0, rd:1; load.ugm.d16u32.a64
        add (8|M0)               r10.1<2>:ud   r9.0<1;1,0>:ud    r4.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$3.src}
        mov (8|M0)               r10.0<2>:d    r8.0<1;1,0>:d                   
        add (8|M0)               r16.1<2>:ud   r14.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,I@2}
// Load the tile's dmin (half).
        send.ugm (8|M0)          r12      r10     null:0  0x0            0x04100B80           {A@2,$5} // wr:2+0, rd:1; load.ugm.d16u32.a64
        mov (8|M0)               r16.0<2>:d    r13.0<1;1,0>:d                  
// Load the tile's 12 bytes of 6-bit scales and mins.
        send.ugm (8|M0)          r18      r16     null:0  0x0            0x04302580           {A@1,$6} // wr:2+0, rd:3; load.ugm.d32x3.a64
        mov (8|M0)               r15.0<1>:uw   r5.0<2;1,0>:uw                   {$4.dst}
        mov (8|M0)               r93.0<1>:f    r15.0<1;1,0>:hf                  {I@1}
        mov (8|M0)               r6.0<1>:uw    r12.0<2;1,0>:uw                  {$5.dst}
        mov (8|M0)               r96.0<1>:f    r6.0<1;1,0>:hf                   {I@1}
        mov (8|M0)               r108.0<1>:f   r18.0<1;1,0>:f                   {Compacted,$6.dst}
        mov (8|M0)               r109.0<1>:f   r19.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r110.0<1>:f   r20.0<1;1,0>:f                   {Compacted}
L2312:
        join (8|M0)                          L15176                                
L2328:
(~f0.1) goto (8|M0)                          L2616                  L2616                
L2344:
        addc (8|M0)              r3.0<1>:ud    r120.0<0;1,0>:ud  r87.0<1;1,0>:ud  {AccWrEn,Compacted}
        add3 (8|M0)              r4.0<1>:ud    acc0.0<1;0>:ud    r44.7<0;0>:ud     r88.0<1>:ud     
        addc (8|M0)              r8.0<1>:ud    r3.0<1;1,0>:ud    0x2:ud              {AccWrEn,Compacted,I@2}
        mov (8|M0)               r6.0<2>:d     r3.0<1;1,0>:d                    {F@4}
        mov (8|M0)               r6.1<2>:d     r4.0<1;1,0>:d                    {I@3}
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r13.0<1>:ud   r3.0<1;1,0>:ud    0x4:ud              {AccWrEn,Compacted}
// Load the tile's d (half).
        send.ugm (8|M0)          r5       r6      null:0  0x0            0x04100B80           {A@3,$7} // wr:2+0, rd:1; load.ugm.d16u32.a64
        add (8|M0)               r10.1<2>:ud   r9.0<1;1,0>:ud    r4.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$3.src}
        mov (8|M0)               r10.0<2>:d    r8.0<1;1,0>:d                   
        add (8|M0)               r16.1<2>:ud   r14.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,I@2}
// Load the tile's dmin (half).
        send.ugm (8|M0)          r12      r10     null:0  0x0            0x04100B80           {A@2,$8} // wr:2+0, rd:1; load.ugm.d16u32.a64
        mov (8|M0)               r16.0<2>:d    r13.0<1;1,0>:d                  
// Load the tile's 12 bytes of 6-bit scales and mins.
        send.ugm (8|M0)          r18      r16     null:0  0x0            0x04302580           {A@1,$9} // wr:2+0, rd:3; load.ugm.d32x3.a64
        mov (8|M0)               r15.0<1>:uw   r5.0<2;1,0>:uw                   {$7.dst}
        mov (8|M0)               r92.0<1>:f    r15.0<1;1,0>:hf                  {I@1}
        mov (8|M0)               r6.0<1>:uw    r12.0<2;1,0>:uw                  {$8.dst}
        mov (8|M0)               r95.0<1>:f    r6.0<1;1,0>:hf                   {I@1}
        mov (8|M0)               r103.0<1>:f   r18.0<1;1,0>:f                   {Compacted,$9.dst}
        mov (8|M0)               r104.0<1>:f   r19.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r105.0<1>:f   r20.0<1;1,0>:f                   {Compacted}
L2616:
        join (8|M0)                          L15176                                
L2632:
(~f0.0) goto (8|M0)                          L2920                  L2920                
L2648:
        addc (8|M0)              r3.0<1>:ud    r120.0<0;1,0>:ud  r89.0<1;1,0>:ud  {AccWrEn,Compacted}
        add3 (8|M0)              r4.0<1>:ud    acc0.0<1;0>:ud    r44.7<0;0>:ud     r90.0<1>:ud     
        addc (8|M0)              r8.0<1>:ud    r3.0<1;1,0>:ud    0x2:ud              {AccWrEn,Compacted,I@2}
        mov (8|M0)               r6.0<2>:d     r3.0<1;1,0>:d                    {F@4}
        mov (8|M0)               r6.1<2>:d     r4.0<1;1,0>:d                    {I@3}
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r13.0<1>:ud   r3.0<1;1,0>:ud    0x4:ud              {AccWrEn,Compacted}
// Load the tile's d (half).
        send.ugm (8|M0)          r5       r6      null:0  0x0            0x04100B80           {A@3,$10} // wr:2+0, rd:1; load.ugm.d16u32.a64
        add (8|M0)               r10.1<2>:ud   r9.0<1;1,0>:ud    r4.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$3.src}
        mov (8|M0)               r10.0<2>:d    r8.0<1;1,0>:d                   
        add (8|M0)               r16.1<2>:ud   r14.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,I@2}
// Load the tile's dmin (half).
        send.ugm (8|M0)          r12      r10     null:0  0x0            0x04100B80           {A@2,$11} // wr:2+0, rd:1; load.ugm.d16u32.a64
        mov (8|M0)               r16.0<2>:d    r13.0<1;1,0>:d                  
// Load the tile's 12 bytes of 6-bit scales and mins.
        send.ugm (8|M0)          r18      r16     null:0  0x0            0x04302580           {A@1,$12} // wr:2+0, rd:3; load.ugm.d32x3.a64
        mov (8|M0)               r15.0<1>:uw   r5.0<2;1,0>:uw                   {$10.dst}
        mov (8|M0)               r91.0<1>:f    r15.0<1;1,0>:hf                  {I@1}
        mov (8|M0)               r6.0<1>:uw    r12.0<2;1,0>:uw                  {$11.dst}
        mov (8|M0)               r94.0<1>:f    r6.0<1;1,0>:hf                   {I@1}
        mov (8|M0)               r98.0<1>:f    r18.0<1;1,0>:f                   {Compacted,$12.dst}
        mov (8|M0)               r99.0<1>:f    r19.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r100.0<1>:f   r20.0<1;1,0>:f                   {Compacted}
L2920:
        join (8|M0)                          L15176                                
L2936:
        addc (8|M0)              r128.0<1>:ud  r121.0<1;1,0>:ud  0x30:ud              {AccWrEn,Compacted}
        mov (8|M0)               r150.0<1>:f   r124.0<1;1,0>:hf                
        mov (8|M0)               r151.0<1>:f   r110.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r152.0<1>:f   r108.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r153.0<1>:f   r109.0<1;1,0>:f                  {Compacted}
        add (8|M0)               r129.0<1>:ud  acc0.0<1;1,0>:ud  r122.0<1;1,0>:ud
        addc (8|M0)              r3.0<1>:ud    r121.0<1;1,0>:ud  0x10:ud              {AccWrEn,Compacted}
        mov (8|M0)               r154.0<1>:f   r105.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r155.0<1>:f   r103.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r156.0<1>:f   r104.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r157.0<1>:f   r100.0<1;1,0>:f                  {Compacted,F@7}
        mov (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r5.0<1>:ud    r120.0<0;1,0>:ud  r85.0<1;1,0>:ud  {AccWrEn,Compacted}
        mov (8|M0)               r158.0<1>:f   r98.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r159.0<1>:f   r99.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r160.0<1>:f   r123.0<1;1,0>:hf                
        add (8|M0)               r6.1<2>:ud    r4.0<1;1,0>:ud    r122.0<1;1,0>:ud {Compacted,I@2}
        add3 (8|M0)              r8.0<1>:ud    acc0.0<1;0>:ud    r44.7<0;0>:ud     r86.0<1>:ud     
        addc (8|M0)              r130.0<1>:ud  r5.0<1;1,0>:ud    0x30:ud              {AccWrEn,Compacted,I@3}
        mov (8|M0)               r6.0<2>:d     r3.0<1;1,0>:d                   
(W)     mov (1|M0)               r97.4<1>:f    0xF0F0F0F:f                              
(W)     mov (1|M0)               r97.5<1>:d    15:w                              
(W)     mov (1|M0)               r97.6<1>:d    0:w                              
        add (8|M0)               r131.0<1>:ud  acc0.0<1;1,0>:ud  r8.0<1;1,0>:ud   {I@5}
        addc (8|M0)              r9.0<1>:ud    r5.0<1;1,0>:ud    0x10:ud              {AccWrEn,Compacted}
// Load column tile 0's 32 bytes of fifth bits (kept for the block).
        send.ugm (8|M0)          r142     r6      null:0  0x0            0x04804580           {A@5,$13} // wr:2+0, rd:8; load.ugm.d32x8.a64
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r11.0<1>:ud   r120.0<0;1,0>:ud  r87.0<1;1,0>:ud  {AccWrEn,Compacted}
        add (8|M0)               r132.1<2>:ud  r10.0<1;1,0>:ud   r8.0<1;1,0>:ud   {Compacted,I@2}
        add3 (8|M0)              r12.0<1>:ud   acc0.0<1;0>:ud    r44.7<0;0>:ud     r88.0<1>:ud     
        addc (8|M0)              r134.0<1>:ud  r11.0<1;1,0>:ud   0x30:ud              {AccWrEn,Compacted,I@3}
        mov (8|M0)               r132.0<2>:d   r9.0<1;1,0>:d                   
        add (8|M0)               r135.0<1>:ud  acc0.0<1;1,0>:ud  r12.0<1;1,0>:ud  {I@3}
        addc (8|M0)              r3.0<1>:ud    r11.0<1;1,0>:ud   0x10:ud              {AccWrEn,Compacted}
        mov (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r5.0<1>:ud    r120.0<0;1,0>:ud  r89.0<1;1,0>:ud  {AccWrEn,Compacted}
        add (8|M0)               r136.1<2>:ud  r4.0<1;1,0>:ud    r12.0<1;1,0>:ud  {Compacted,I@2}
        add3 (8|M0)              r13.0<1>:ud   acc0.0<1;0>:ud    r44.7<0;0>:ud     r90.0<1>:ud     
        addc (8|M0)              r138.0<1>:ud  r5.0<1;1,0>:ud    0x30:ud              {AccWrEn,Compacted,I@3}
        mov (8|M0)               r136.0<2>:d   r3.0<1;1,0>:d                   
        add (8|M0)               r139.0<1>:ud  acc0.0<1;1,0>:ud  r13.0<1;1,0>:ud  {I@3}
        addc (8|M0)              r8.0<1>:ud    r5.0<1;1,0>:ud    0x10:ud              {AccWrEn,Compacted}
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M0)               r140.1<2>:ud  r9.0<1;1,0>:ud    r13.0<1;1,0>:ud  {Compacted,I@1}
        mov (8|M0)               r140.0<2>:d   r8.0<1;1,0>:d                   
// Loop over the 8 sub-blocks j: 8 tokens' activations and errors, then each tile's 32 values.
L3432:
(W)     mov (1|M0)               r2.5<2>:d     r48.0<0;1,0>:d                  
(W)     mov (1|M0)               r2.4<2>:d     r47.0<0;1,0>:d                  
(W)     mov (1|M0)               r10.1<2>:f    r48.1<0;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r10.0<2>:d    r47.1<0;1,0>:d                  
(W)     mov (1|M0)               r6.1<2>:d     r50.0<0;1,0>:d                   {$13.src}
(W)     mov (1|M0)               r6.0<2>:f     r49.0<0;1,0>:f                   {Compacted}
(W)     mov (2|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@3}
(W)     mov (1|M0)               r2.5<2>:d     r48.2<0;1,0>:d                  
(W)     mov (2|M0)               r11.0<1>:f    r10.0<1;1,0>:f                   {Compacted,A@2}
(W)     mov (1|M0)               r2.4<2>:d     r47.2<0;1,0>:d                  
(W)     mov (2|M0)               r7.0<1>:f     r6.0<1;1,0>:f                    {Compacted,A@2}
// Block read of one token's 16 activation or error dwords (address broadcast from its lane): lane l gets words l and 8 + l.
(W)     send.ugm (1|M0)          r4       r3      null:0  0x0            0x0220D580           {A@3,$14} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (1|M0)               r10.1<2>:d    r50.2<0;1,0>:d                   {F@2}
// Block read of one token's 16 activation or error dwords (address broadcast from its lane): lane l gets words l and 8 + l.
(W)     send.ugm (1|M0)          r12      r11     null:0  0x0            0x0220D580           {$15} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (1|M0)               r10.0<2>:d    r49.2<0;1,0>:d                  
        sync.nop                             null                             {Compacted,F@1}
// Block read of one token's 16 activation or error dwords (address broadcast from its lane): lane l gets words l and 8 + l.
(W)     send.ugm (1|M0)          r8       r7      null:0  0x0            0x0220D580           {$0} // wr:1+0, rd:2; load.ugm.d32x16t.a64
        sync.nop                             null                             {Compacted,$14.src}
(W)     mov (2|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@3}
(W)     mov (1|M0)               r14.1<2>:f    r50.1<0;1,0>:f                   {Compacted,$3.src}
(W)     mov (1|M0)               r14.0<2>:d    r49.1<0;1,0>:d                  
(W)     mov (1|M0)               r2.5<2>:d     r50.3<0;1,0>:d                  
(W)     mov (1|M0)               r2.4<2>:d     r49.3<0;1,0>:d                  
        sync.nop                             null                             {Compacted,$0.src}
// Block read of one token's 16 activation or error dwords (address broadcast from its lane): lane l gets words l and 8 + l.
(W)     send.ugm (1|M0)          r6       r3      null:0  0x0            0x0220D580           {A@4,$1} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r97.6<0;1,0>:ud   0x4:uw             
(W)     mov (2|M0)               r15.0<1>:f    r14.0<1;1,0>:f                   {Compacted,A@1}
(W)     shl (1|M0)               r97.7<1>:d    r97.6<0;1,0>:d    3:w              
        sync.nop                             null                             {Compacted,$1.src}
(W)     mov (2|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@3}
(W)     mov (1|M0)               r2.5<2>:f     r48.5<0;1,0>:f                   {I@1}
(W)     mov (1|M0)               r2.4<2>:d     r47.5<0;1,0>:d                  
        sync.nop                             null                             {Compacted,F@2}
// Block read of one token's 16 activation or error dwords (address broadcast from its lane): lane l gets words l and 8 + l.
(W)     send.ugm (1|M0)          r16      r15     null:0  0x0            0x0220D580           {$2} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     shl (1|M0)               r2.3<1>:d     r97.6<0;1,0>:d    4:w              
(W)     add (1|M0)               r102.4<1>:d   r97.7<0;1,0>:d    -32:w              
(W)     and (1|M0)               r102.5<1>:d   r2.3<0;1,0>:d     96:w               {I@2}
        mov (8|M0)               r161.0<1>:f   r4.0<1;1,0>:f                    {Compacted,$14.dst}
(W)     mov (2|M0)               r4.0<1>:f     r10.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r162.0<1>:f   r12.0<1;1,0>:f                   {Compacted,$15.dst}
        mov (8|M0)               r169.0<1>:f   r5.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r185.0<1>:f   r9.0<1;1,0>:f                    {Compacted,$0.dst}
// Block read of one token's 16 activation or error dwords (address broadcast from its lane): lane l gets words l and 8 + l.
(W)     send.ugm (1|M0)          r9       r3      null:0  0x0            0x0220D580           {A@1,$4} // wr:1+0, rd:2; load.ugm.d32x16t.a64
// Block read of one token's 16 activation or error dwords (address broadcast from its lane): lane l gets words l and 8 + l.
(W)     send.ugm (1|M0)          r11      r4      null:0  0x0            0x0220D580           {$5} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (1|M0)               r5.1<2>:d     r48.3<0;1,0>:d                  
(W)     mov (1|M0)               r5.0<2>:d     r47.3<0;1,0>:d                  
(W)     mov (1|M0)               r4.1<2>:d     r48.4<0;1,0>:d                   {$5.src}
(W)     mov (1|M0)               r4.0<2>:d     r47.4<0;1,0>:d                  
        mov (8|M0)               r177.0<1>:f   r8.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r170.0<1>:f   r13.0<1;1,0>:f                   {Compacted}
(W)     mov (2|M0)               r8.0<1>:f     r5.0<1;1,0>:f                    {Compacted,A@3}
        mov (8|M0)               r163.0<1>:f   r6.0<1;1,0>:f                    {Compacted,$1.dst}
(W)     mov (2|M0)               r5.0<1>:f     r4.0<1;1,0>:f                    {Compacted,A@1}
        mov (8|M0)               r171.0<1>:f   r7.0<1;1,0>:f                    {Compacted}
(W)     mov (2|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {$4.src}
// Block read of one token's 16 activation or error dwords (address broadcast from its lane): lane l gets words l and 8 + l.
(W)     send.ugm (1|M0)          r13      r8      null:0  0x0            0x0220D580           {A@4,$6} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (1|M0)               r8.1<2>:d     r50.4<0;1,0>:d                   {$6.src}
// Block read of one token's 16 activation or error dwords (address broadcast from its lane): lane l gets words l and 8 + l.
(W)     send.ugm (1|M0)          r6       r5      null:0  0x0            0x0220D580           {A@1,$7} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (1|M0)               r8.0<2>:d     r49.4<0;1,0>:d                  
        mov (8|M0)               r178.0<1>:f   r16.0<1;1,0>:f                   {Compacted,$2.dst}
(W)     mov (1|M0)               r4.1<2>:d     r50.5<0;1,0>:d                  
(W)     mov (1|M0)               r4.0<2>:d     r49.5<0;1,0>:d                  
(W)     mov (1|M0)               r2.5<2>:d     r50.6<0;1,0>:d                  
(W)     mov (1|M0)               r2.4<2>:d     r49.6<0;1,0>:d                  
        mov (8|M0)               r186.0<1>:f   r17.0<1;1,0>:f                   {Compacted}
        sync.nop                             null                             {Compacted,$7.src}
(W)     mov (2|M0)               r5.0<1>:f     r4.0<1;1,0>:f                    {Compacted,A@3}
(W)     mov (1|M0)               r4.1<2>:d     r48.7<0;1,0>:d                   {F@1}
(W)     mov (1|M0)               r4.0<2>:d     r47.7<0;1,0>:d                  
        mov (8|M0)               r180.0<1>:f   r9.0<1;1,0>:f                    {Compacted,$4.dst}
        mov (8|M0)               r179.0<1>:f   r11.0<1;1,0>:f                   {Compacted,$5.dst}
(W)     mov (2|M0)               r11.0<1>:f    r8.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r188.0<1>:f   r10.0<1;1,0>:f                   {Compacted}
// Block read of one token's 16 activation or error dwords (address broadcast from its lane): lane l gets words l and 8 + l.
(W)     send.ugm (1|M0)          r9       r3      null:0  0x0            0x0220D580           {A@1,$8} // wr:1+0, rd:2; load.ugm.d32x16t.a64
        mov (8|M0)               r187.0<1>:f   r12.0<1;1,0>:f                   {Compacted}
        sync.nop                             null                             {Compacted,$8.src}
(W)     mov (2|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@3}
// Block read of one token's 16 activation or error dwords (address broadcast from its lane): lane l gets words l and 8 + l.
(W)     send.ugm (1|M0)          r15      r11     null:0  0x0            0x0220D580           {$9} // wr:1+0, rd:2; load.ugm.d32x16t.a64
        mov (8|M0)               r164.0<1>:f   r13.0<1;1,0>:f                   {Compacted,$6.dst}
// Block read of one token's 16 activation or error dwords (address broadcast from its lane): lane l gets words l and 8 + l.
(W)     send.ugm (1|M0)          r12      r5      null:0  0x0            0x0220D580           {A@1,$10} // wr:1+0, rd:2; load.ugm.d32x16t.a64
        mov (8|M0)               r165.0<1>:f   r6.0<1;1,0>:f                    {Compacted,$7.dst}
(W)     mov (1|M0)               r6.1<2>:d     r48.6<0;1,0>:d                   {F@1}
(W)     mov (1|M0)               r6.0<2>:d     r47.6<0;1,0>:d                  
        mov (8|M0)               r173.0<1>:f   r7.0<1;1,0>:f                    {Compacted}
        sync.nop                             null                             {Compacted,$10.src}
(W)     mov (2|M0)               r5.0<1>:f     r4.0<1;1,0>:f                    {Compacted,A@4}
        mov (8|M0)               r172.0<1>:f   r14.0<1;1,0>:f                   {Compacted}
(W)     mov (2|M0)               r7.0<1>:f     r6.0<1;1,0>:f                    {Compacted,A@1}
(W)     mov (1|M0)               r6.1<2>:d     r50.7<0;1,0>:d                   {F@1}
(W)     mov (1|M0)               r6.0<2>:d     r49.7<0;1,0>:d                  
        mov (8|M0)               r166.0<1>:f   r9.0<1;1,0>:f                    {Compacted,$8.dst}
// Block read of one token's 16 activation or error dwords (address broadcast from its lane): lane l gets words l and 8 + l.
(W)     send.ugm (1|M0)          r8       r5      null:0  0x0            0x0220D580           {A@1,$11} // wr:1+0, rd:2; load.ugm.d32x16t.a64
        mov (8|M0)               r174.0<1>:f   r10.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r181.0<1>:f   r15.0<1;1,0>:f                   {Compacted,$9.dst}
        mov (8|M0)               r189.0<1>:f   r16.0<1;1,0>:f                   {Compacted}
// Block read of one token's 16 activation or error dwords (address broadcast from its lane): lane l gets words l and 8 + l.
(W)     send.ugm (1|M0)          r14      r7      null:0  0x0            0x0220D580           {A@2,$12} // wr:1+0, rd:2; load.ugm.d32x16t.a64
// Block read of one token's 16 activation or error dwords (address broadcast from its lane): lane l gets words l and 8 + l.
(W)     send.ugm (1|M0)          r16      r3      null:0  0x0            0x0220D580           {A@1,$14} // wr:1+0, rd:2; load.ugm.d32x16t.a64
        sync.nop                             null                             {Compacted,$12.src}
(W)     mov (2|M0)               r7.0<1>:f     r6.0<1;1,0>:f                    {Compacted,A@1}
(W)     mov (8|M0)               r3.0<1>:f     7.826805e-03:f                               {$14.src}
        mov (8|M0)               r182.0<1>:f   r12.0<1;1,0>:f                   {Compacted,$10.dst}
        mov (8|M0)               r190.0<1>:f   r13.0<1;1,0>:f                   {Compacted}
// Block read of one token's 16 activation or error dwords (address broadcast from its lane): lane l gets words l and 8 + l.
(W)     send.ugm (1|M0)          r10      r7      null:0  0x0            0x0220D580           {A@4,$15} // wr:1+0, rd:2; load.ugm.d32x16t.a64
        mov (8|M0)               r12.0<1>:f    r3.0<0;1,0>:f                    {Compacted,F@3}
        mov (8|M0)               r13.0<1>:d    r3.1<0;1,0>:d                    {F@2}
        mov (8|M0)               r18.0<1>:d    r3.6<0;1,0>:d                   
        mov (8|M0)               r19.0<1>:d    r3.7<0;1,0>:d                   
        mov (8|M0)               r28.0<1>:f    r3.0<0;1,0>:f                    {Compacted}
        mov (8|M0)               r29.0<1>:d    r3.1<0;1,0>:d                   
        mov (8|M0)               r30.0<1>:d    r3.2<0;1,0>:d                   
        mov (8|M0)               r31.0<1>:d    r3.3<0;1,0>:d                   
        mov (8|M0)               r32.0<1>:d    r3.4<0;1,0>:d                   
        mov (8|M0)               r33.0<1>:d    r3.5<0;1,0>:d                   
        mov (8|M0)               r34.0<1>:d    r3.6<0;1,0>:d                   
        mov (8|M0)               r35.0<1>:d    r3.7<0;1,0>:d                   
        mov (8|M0)               r4.0<1>:f     r3.0<0;1,0>:f                    {Compacted}
        mov (8|M0)               r5.0<1>:d     r3.1<0;1,0>:d                    {$11.src}
        mov (8|M0)               r6.0<1>:d     r3.2<0;1,0>:d                   
        mov (8|M0)               r7.0<1>:d     r3.3<0;1,0>:d                    {$15.src}
        mov (8|M0)               r168.0<1>:f   r8.0<1;1,0>:f                    {Compacted,$11.dst}
        mov (8|M0)               r176.0<1>:f   r9.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r8.0<1>:d     r3.4<0;1,0>:d                    {F@2}
        mov (8|M0)               r9.0<1>:d     r3.5<0;1,0>:d                    {F@1}
        mov (8|M0)               r167.0<1>:f   r14.0<1;1,0>:f                   {Compacted,$12.dst}
        mov (8|M0)               r175.0<1>:f   r15.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r183.0<1>:f   r16.0<1;1,0>:f                   {Compacted,$14.dst}
        mov (8|M0)               r191.0<1>:f   r17.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r14.0<1>:d    r3.2<0;1,0>:d                    {F@4}
        mov (8|M0)               r15.0<1>:d    r3.3<0;1,0>:d                    {F@3}
        mov (8|M0)               r16.0<1>:d    r3.4<0;1,0>:d                    {F@2}
        mov (8|M0)               r17.0<1>:d    r3.5<0;1,0>:d                    {F@1}
        mov (8|M0)               r184.0<1>:f   r10.0<1;1,0>:f                   {Compacted,$15.dst}
        mov (8|M0)               r192.0<1>:f   r11.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r10.0<1>:d    r3.6<0;1,0>:d                    {F@2}
        mov (8|M0)               r11.0<1>:d    r3.7<0;1,0>:d                    {F@1}
        sync.nop                             null                             {Compacted,A@3}
// DPAS with ones: the 8 tokens' activation sums (values and errors) for the minimum.
        dpas.8x8 (8|M0)          r20:f         null:f            r12:hf            r161.0:hf        {$0}
        mov (8|M0)               r12.0<1>:f    r3.0<0;1,0>:f                    {Compacted,$0.src}
        mov (8|M0)               r13.0<1>:d    r3.1<0;1,0>:d                   
        mov (8|M0)               r14.0<1>:d    r3.2<0;1,0>:d                   
        mov (8|M0)               r15.0<1>:d    r3.3<0;1,0>:d                   
        mov (8|M0)               r16.0<1>:d    r3.4<0;1,0>:d                   
        mov (8|M0)               r17.0<1>:d    r3.5<0;1,0>:d                   
        mov (8|M0)               r18.0<1>:d    r3.6<0;1,0>:d                   
        mov (8|M0)               r19.0<1>:d    r3.7<0;1,0>:d                   
(W)     shl (1|M0)               r3.0<1>:d     r97.6<0;1,0>:d    2:w               {Compacted,F@1}
(W)     and (1|M0)               r102.6<1>:d   r3.0<0;1,0>:d     4:w               {Compacted,I@1}
// DPAS with ones, accumulated.
        dpas.8x8 (8|M0)          r20:f         r20:f             r28:hf            r169.0:hf        {$0}
// DPAS with ones, accumulated.
        dpas.8x8 (8|M0)          r20:f         r20:f             r4:hf             r177.0:hf        {$0}
// DPAS with ones, accumulated.
        dpas.8x8 (8|M0)          r20:f         r20:f             r12:hf            r185.0:hf        {$0}
        mov (8|M0)               r193.0<1>:f   r20.0<1;1,0>:f                   {Compacted,$0.dst}
        mov (8|M0)               r194.0<1>:f   r21.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r195.0<1>:f   r22.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r196.0<1>:f   r23.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r197.0<1>:f   r24.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r198.0<1>:f   r25.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r199.0<1>:f   r26.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r200.0<1>:f   r27.0<1;1,0>:f                   {Compacted}
(f1.1)  goto (8|M0)                          L5576                  L5576                
L5416:
        shr (8|M0)               acc0.0<1>:ud  r125.0<1;1,0>:ud  r102.4<0;1,0>:d  {$3.dst}
        shr (8|M0)               acc2.0<1>:ud  r126.0<1;1,0>:ud  r102.4<0;1,0>:d 
        shr (8|M0)               acc4.0<1>:ud  r127.0<1;1,0>:ud  r102.4<0;1,0>:d 
        shr (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud  2:w              
        shr (8|M0)               r5.0<1>:ud    acc2.0<1;1,0>:ud  2:w              
        and (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     48:w               {Compacted,I@2}
        and (8|M0)               r5.0<1>:d     r5.0<1;1,0>:d     48:w               {Compacted,I@2}
        bfn.0xF8 (8|M0)          r201.0<1>:ud  acc4.0<1;0>:ud    r97.5<0;0>:ud     r4.0<1>:ud       {I@2} // s0&s1|s2
        shr (8|M0)               acc0.0<1>:ud  acc4.0<1;1,0>:ud  4:w              
        bfn.0xF8 (8|M0)          r202.0<1>:ud  acc0.0<1;0>:ud    r97.5<0;0>:ud     r5.0<1>:ud       {I@3} // s0&s1|s2
        goto (8|M0)                          L5576                  L5640                
L5576:
        join (8|M0)                          L5640                                
L5592:
        shr (8|M0)               r3.0<1>:ud    r125.0<1;1,0>:ud  r97.7<0;1,0>:d   {$3.dst}
        shr (8|M0)               r4.0<1>:ud    r126.0<1;1,0>:ud  r97.7<0;1,0>:d  
        and (8|M0)               r201.0<1>:d   r3.0<1;1,0>:d     63:w               {Compacted,I@2}
        and (8|M0)               r202.0<1>:d   r4.0<1;1,0>:d     63:w               {Compacted,I@2}
L5640:
        join (8|M0)                          L15112                                
L5656:
        addc (8|M0)              r3.0<1>:ud    r128.0<1;1,0>:ud  r102.5<0;1,0>:ud {AccWrEn,Compacted}
        sync.nop                             null                             {Compacted,$13.dst}
        shr (8|M0)               r23.0<1>:ud   r142.0<1;1,0>:ud  r97.6<0;1,0>:d   {F@5}
        shr (8|M0)               r24.0<1>:ud   r143.0<1;1,0>:ud  r97.6<0;1,0>:d   {F@4}
        shr (8|M0)               r25.0<1>:ud   r148.0<1;1,0>:ud  r97.6<0;1,0>:d   {F@3}
        shr (8|M0)               r26.0<1>:ud   r149.0<1;1,0>:ud  r97.6<0;1,0>:d   {F@2}
        mov (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        shl (8|M0)               r23.0<1>:d    r23.0<1;1,0>:d    4:w               {Compacted,I@5}
        shl (8|M0)               r24.0<1>:d    r24.0<1;1,0>:d    4:w               {Compacted,I@5}
        shl (8|M0)               r25.0<1>:d    r25.0<1;1,0>:d    4:w               {Compacted,I@5}
        shl (8|M0)               r26.0<1>:d    r26.0<1;1,0>:d    4:w               {Compacted,I@5}
        add (8|M0)               r6.1<2>:ud    r4.0<1;1,0>:ud    r129.0<1;1,0>:ud {Compacted,I@5}
        mov (8|M0)               r6.0<2>:d     r3.0<1;1,0>:d                   
        shr (8|M0)               r4.0<1>:ud    r144.0<1;1,0>:ud  r97.6<0;1,0>:d  
        shr (8|M0)               r3.0<1>:ud    r145.0<1;1,0>:ud  r97.6<0;1,0>:d  
        and (8|M0)               r23.0<1>:d    r23.0<1;1,0>:d    269488144:d               {I@7}
        and (8|M0)               r24.0<1>:d    r24.0<1;1,0>:d    269488144:d               {I@7}
// Load tile 0's 32 nibble bytes of the sub-block pair.
        send.ugm (8|M0)          r8       r6      null:0  0x0            0x04804580           {A@5,$1} // wr:2+0, rd:8; load.ugm.d32x8.a64
        shl (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     4:w               {Compacted,I@4}
        shl (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     4:w               {Compacted,I@4}
        shr (8|M0)               r6.0<1>:ud    r146.0<1;1,0>:ud  r97.6<0;1,0>:d   {$1.src}
        shr (8|M0)               r7.0<1>:ud    r147.0<1;1,0>:ud  r97.6<0;1,0>:d  
        and (8|M0)               r25.0<1>:d    r25.0<1;1,0>:d    269488144:d              
        and (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     269488144:d               {I@5}
        and (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     269488144:d               {I@5}
        shl (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     4:w               {Compacted,I@5}
        shl (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     4:w               {Compacted,I@5}
        and (8|M0)               r26.0<1>:d    r26.0<1;1,0>:d    269488144:d              
        and (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     269488144:d               {I@3}
        and (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     269488144:d               {I@3}
        shr (8|M0)               acc0.0<1>:ud  r8.0<1;1,0>:ud    r102.6<0;1,0>:d  {$1.dst}
        shr (8|M0)               acc2.0<1>:ud  r10.0<1;1,0>:ud   r102.6<0;1,0>:d 
        shr (8|M0)               acc4.0<1>:ud  r9.0<1;1,0>:ud    r102.6<0;1,0>:d 
        shr (8|M0)               acc6.0<1>:ud  r11.0<1;1,0>:ud   r102.6<0;1,0>:d 
        shr (8|M0)               r19.0<1>:ud   r12.0<1;1,0>:ud   r102.6<0;1,0>:d 
        bfn.0xF8 (8|M0)          r23.0<1>:ud   acc0.0<1;0>:ud    r97.4<0;0>:ud     r23.0<1>:ud      // s0&s1|s2
        bfn.0xF8 (8|M0)          r9.0<1>:ud    acc2.0<1;0>:ud    r97.4<0;0>:ud     r4.0<1>:ud       // s0&s1|s2
        bfn.0xF8 (8|M0)          r8.0<1>:ud    acc4.0<1;0>:ud    r97.4<0;0>:ud     r24.0<1>:ud      // s0&s1|s2
        bfn.0xF8 (8|M0)          r10.0<1>:ud   acc6.0<1;0>:ud    r97.4<0;0>:ud     r3.0<1>:ud       // s0&s1|s2
        shr (8|M0)               acc0.0<1>:ud  r15.0<1;1,0>:ud   r102.6<0;1,0>:d 
        mov (8|M0)               r4.0<4>:ub    r23.3<4;1,0>:ub                  {I@5}
        mov (8|M0)               r5.0<4>:ub    r23.2<4;1,0>:ub                 
        shr (8|M0)               acc2.0<1>:ud  r13.0<1;1,0>:ud   r102.6<0;1,0>:d 
        bfn.0xF8 (8|M0)          r11.0<1>:ud   r19.0<1;0>:ud     r97.4<0;0>:ud     r6.0<1>:ud       // s0&s1|s2
        mov (8|M0)               r15.0<4>:ub   r23.1<4;1,0>:ub                 
        mov (8|M0)               r3.0<2>:hf    r4.0<4;1,0>:ub                   {I@5}
        mov (8|M0)               r4.0<4>:ub    r9.1<4;1,0>:ub                   {F@1}
        mov (8|M0)               r28.0<2>:hf   r5.0<4;1,0>:ub                   {I@5}
        mov (8|M0)               r6.0<4>:ub    r8.1<4;1,0>:ub                  
        mov (8|M0)               r31.0<2>:hf   r9.0<4;1,0>:ub                  
        mov (8|M0)               r28.1<2>:uw   r3.0<2;1,0>:uw                   {F@2}
        mov (8|M0)               r3.0<2>:hf    r4.0<4;1,0>:ub                   {A@1}
        mov (8|M0)               r16.0<4>:ub   r8.2<4;1,0>:ub                  
        bfn.0xF8 (8|M0)          r12.0<1>:ud   acc2.0<1;0>:ud    r97.4<0;0>:ud     r7.0<1>:ud       // s0&s1|s2
        mov (8|M0)               r35.0<2>:hf   r15.0<4;1,0>:ub                 
        mov (8|M0)               r29.0<2>:hf   r8.0<4;1,0>:ub                  
        mov (8|M0)               r7.0<2>:hf    r6.0<4;1,0>:ub                   {I@1}
        mov (8|M0)               r15.0<4>:ub   r8.3<4;1,0>:ub                   {F@3}
        mov (8|M0)               r31.1<2>:uw   r3.0<2;1,0>:uw                  
        mov (8|M0)               r6.0<4>:ub    r9.3<4;1,0>:ub                   {F@1}
        mov (8|M0)               r8.0<4>:ub    r10.1<4;1,0>:ub                 
        mov (8|M0)               r3.0<4>:ub    r10.3<4;1,0>:ub                 
        mov (8|M0)               r30.0<2>:hf   r16.0<4;1,0>:ub                 
        mov (8|M0)               r5.0<4>:ub    r9.2<4;1,0>:ub                  
        mov (8|M0)               r29.1<2>:uw   r7.0<2;1,0>:uw                  
        mov (8|M0)               r17.0<2>:hf   r15.0<4;1,0>:ub                  {I@7}
        mov (8|M0)               r16.0<4>:ub   r10.2<4;1,0>:ub                  {F@2}
        mov (8|M0)               r7.0<2>:hf    r6.0<4;1,0>:ub                   {A@2}
        mov (8|M0)               r15.0<2>:hf   r8.0<4;1,0>:ub                  
        mov (8|M0)               r4.0<2>:hf    r3.0<4;1,0>:ub                  
        shr (8|M0)               acc2.0<1>:ud  r14.0<1;1,0>:ud   r102.6<0;1,0>:d 
        mov (8|M0)               r27.0<2>:hf   r23.0<4;1,0>:ub                 
        mov (8|M0)               r33.0<2>:hf   r10.0<4;1,0>:ub                 
        mov (8|M0)               r32.0<2>:hf   r5.0<4;1,0>:ub                  
        mov (8|M0)               r34.0<2>:hf   r16.0<4;1,0>:ub                  {I@2}
        mov (8|M0)               r30.1<2>:uw   r17.0<2;1,0>:uw                  {F@7}
        mov (8|M0)               r27.1<2>:uw   r35.0<2;1,0>:uw                  {F@4}
        mov (8|M0)               r33.1<2>:uw   r15.0<2;1,0>:uw                  {F@3}
        mov (8|M0)               r32.1<2>:uw   r7.0<2;1,0>:uw                   {F@2}
        mov (8|M0)               r34.1<2>:uw   r4.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r5.0<4>:ub    r11.1<4;1,0>:ub                 
        mov (8|M0)               r7.0<4>:ub    r11.2<4;1,0>:ub                 
        bfn.0xF8 (8|M0)          r13.0<1>:ud   acc2.0<1;0>:ud    r97.4<0;0>:ud     r25.0<1>:ud      // s0&s1|s2
        mov (8|M0)               r8.0<4>:ub    r11.3<4;1,0>:ub                 
        sync.nop                             null                             {Compacted,A@5}
// DPAS: 8 tokens x 8 rows x values 0-15 of the activations.
        dpas.8x8 (8|M0)          r35:f         null:f            r27:hf            r161.0:hf        {$2}
        mov (8|M0)               r6.0<2>:hf    r5.0<4;1,0>:ub                   {I@4}
        mov (8|M0)               r18.0<2>:hf   r7.0<4;1,0>:ub                   {I@3}
        mov (8|M0)               r3.0<4>:ub    r12.1<4;1,0>:ub                 
        mov (8|M0)               r5.0<4>:ub    r12.3<4;1,0>:ub                  {F@2}
        mov (8|M0)               r7.0<4>:ub    r13.1<4;1,0>:ub                  {A@1}
        bfn.0xF8 (8|M0)          r14.0<1>:ud   acc0.0<1;0>:ud    r97.4<0;0>:ud     r26.0<1>:ud      // s0&s1|s2
        mov (8|M0)               r17.0<2>:hf   r11.0<4;1,0>:ub                 
        mov (8|M0)               r10.0<4>:ub   r12.2<4;1,0>:ub                 
        mov (8|M0)               r9.0<2>:hf    r8.0<4;1,0>:ub                   {I@6}
        mov (8|M0)               r17.1<2>:uw   r6.0<2;1,0>:uw                   {F@2}
        mov (8|M0)               r4.0<2>:hf    r3.0<4;1,0>:ub                   {I@6}
        mov (8|M0)               r8.0<2>:hf    r7.0<4;1,0>:ub                   {I@4}
        mov (8|M0)               r6.0<2>:hf    r5.0<4;1,0>:ub                   {I@1}
        mov (8|M0)               r3.0<4>:ub    r13.3<4;1,0>:ub                  {F@3}
        mov (8|M0)               r7.0<4>:ub    r14.3<4;1,0>:ub                  {F@2}
        mov (8|M0)               r5.0<4>:ub    r14.1<4;1,0>:ub                  {F@1}
        mov (8|M0)               r19.0<2>:hf   r12.0<4;1,0>:ub                 
        mov (8|M0)               r21.0<2>:hf   r13.0<4;1,0>:ub                 
        mov (8|M0)               r20.0<2>:hf   r10.0<4;1,0>:ub                 
        mov (8|M0)               r18.1<2>:uw   r9.0<2;1,0>:uw                  
        mov (8|M0)               r19.1<2>:uw   r4.0<2;1,0>:uw                   {F@3}
        mov (8|M0)               r21.1<2>:uw   r8.0<2;1,0>:uw                   {F@2}
        mov (8|M0)               r20.1<2>:uw   r6.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r10.0<4>:ub   r14.2<4;1,0>:ub                 
        mov (8|M0)               r9.0<4>:ub    r13.2<4;1,0>:ub                 
        mov (8|M0)               r4.0<2>:hf    r3.0<4;1,0>:ub                   {A@5}
        mov (8|M0)               r8.0<2>:hf    r7.0<4;1,0>:ub                   {I@4}
        mov (8|M0)               r6.0<2>:hf    r5.0<4;1,0>:ub                   {I@3}
        mov (8|M0)               r23.0<2>:hf   r14.0<4;1,0>:ub                 
        mov (8|M0)               r24.0<2>:hf   r10.0<4;1,0>:ub                  {I@2}
        mov (8|M0)               r22.0<2>:hf   r9.0<4;1,0>:ub                   {I@1}
        mov (8|M0)               r22.1<2>:uw   r4.0<2;1,0>:uw                   {A@1}
        mov (8|M0)               r24.1<2>:uw   r8.0<2;1,0>:uw                  
        mov (8|M0)               r23.1<2>:uw   r6.0<2;1,0>:uw                  
        mov (8|M0)               r3.0<1>:f     r201.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r13.0<1>:f    r202.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,A@1}
// DPAS: values 16-31 of the activations.
        dpas.8x8 (8|M0)          r35:f         r35:f             r17:hf            r169.0:hf        {$2}
        mul (8|M0)               acc0.0<1>:f   r160.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,F@2}
        mul (8|M0)               acc1.0<1>:f   -r150.0<1;1,0>:f  r13.0<1;1,0>:f   {Compacted,F@2}
// DPAS: values 0-15 of the rounding errors.
        dpas.8x8 (8|M0)          r35:f         r35:f             r27:hf            r177.0:hf        {$2}
// DPAS: values 16-31 of the rounding errors; then sums = fma(product, d * scale, sums) - dmin * min * total.
        dpas.8x8 (8|M0)          r35:f         r35:f             r17:hf            r185.0:hf        {$2}
        mad (8|M0)               acc2.0<1>:f   r112.0<1;0>:f     acc0.0<1;0>:f     r35.0<1>:f       {Compacted,$2.dst}
        mad (8|M0)               acc3.0<1>:f   r113.0<1;0>:f     acc0.0<1;0>:f     r36.0<1>:f       {Compacted}
        mad (8|M0)               acc4.0<1>:f   r114.0<1;0>:f     acc0.0<1;0>:f     r37.0<1>:f       {Compacted}
        mad (8|M0)               acc5.0<1>:f   r115.0<1;0>:f     acc0.0<1;0>:f     r38.0<1>:f       {Compacted}
        mad (8|M0)               acc6.0<1>:f   r116.0<1;0>:f     acc0.0<1;0>:f     r39.0<1>:f       {Compacted}
        mad (8|M0)               acc7.0<1>:f   r117.0<1;0>:f     acc0.0<1;0>:f     r40.0<1>:f       {Compacted}
        mad (8|M0)               r11.0<1>:f    r118.0<1;0>:f     acc0.0<1;0>:f     r41.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r119.0<1;0>:f     acc0.0<1;0>:f     r42.0<1>:f       {Compacted}
        mad (8|M0)               r75.0<1>:f    acc2.0<1;0>:f     acc1.0<1;0>:f     r193.0<1>:f     
        mad (8|M0)               r76.0<1>:f    acc3.0<1;0>:f     acc1.0<1;0>:f     r194.0<1>:f     
        mad (8|M0)               r77.0<1>:f    acc4.0<1;0>:f     acc1.0<1;0>:f     r195.0<1>:f     
        mad (8|M0)               r78.0<1>:f    acc5.0<1;0>:f     acc1.0<1;0>:f     r196.0<1>:f     
        mad (8|M0)               r79.0<1>:f    acc6.0<1;0>:f     acc1.0<1;0>:f     r197.0<1>:f     
        mad (8|M0)               r80.0<1>:f    acc7.0<1;0>:f     acc1.0<1;0>:f     r198.0<1>:f     
        mad (8|M0)               r81.0<1>:f    r11.0<1;0>:f      acc1.0<1;0>:f     r199.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r82.0<1>:f    acc0.0<1;0>:f     acc1.0<1;0>:f     r200.0<1>:f     
        mov (8|M0)               r112.0<1>:f   r75.0<1;1,0>:f                   {Compacted,F@7}
        mov (8|M0)               r113.0<1>:f   r76.0<1;1,0>:f                   {Compacted,F@7}
        mov (8|M0)               r114.0<1>:f   r77.0<1;1,0>:f                   {Compacted,F@7}
        mov (8|M0)               r115.0<1>:f   r78.0<1;1,0>:f                   {Compacted,F@7}
        mov (8|M0)               r116.0<1>:f   r79.0<1;1,0>:f                   {Compacted,F@7}
        mov (8|M0)               r117.0<1>:f   r80.0<1;1,0>:f                   {Compacted,F@7}
        mov (8|M0)               r118.0<1>:f   r81.0<1;1,0>:f                   {Compacted,F@7}
        mov (8|M0)               r119.0<1>:f   r82.0<1;1,0>:f                   {Compacted,F@7}
// Skip a column tile past n.
(~f1.0) goto (8|M0)                          L10176                  L10176                
L7824:
(f1.1)  goto (8|M0)                          L8000                  L8000                
L7840:
        shr (8|M0)               acc0.0<1>:ud  r152.0<1;1,0>:ud  r102.4<0;1,0>:d 
        shr (8|M0)               acc2.0<1>:ud  r153.0<1;1,0>:ud  r102.4<0;1,0>:d 
        shr (8|M0)               acc4.0<1>:ud  r151.0<1;1,0>:ud  r102.4<0;1,0>:d 
        shr (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud  2:w              
        shr (8|M0)               r5.0<1>:ud    acc2.0<1;1,0>:ud  2:w              
        and (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     48:w               {Compacted,I@2}
        and (8|M0)               r5.0<1>:d     r5.0<1;1,0>:d     48:w               {Compacted,I@2}
        bfn.0xF8 (8|M0)          r203.0<1>:ud  acc4.0<1;0>:ud    r97.5<0;0>:ud     r4.0<1>:ud       {I@2} // s0&s1|s2
        shr (8|M0)               acc0.0<1>:ud  acc4.0<1;1,0>:ud  4:w              
        bfn.0xF8 (8|M0)          r204.0<1>:ud  acc0.0<1;0>:ud    r97.5<0;0>:ud     r5.0<1>:ud       {I@3} // s0&s1|s2
        goto (8|M0)                          L8000                  L8064                
L8000:
        join (8|M0)                          L8064                                
L8016:
        shr (8|M0)               r3.0<1>:ud    r152.0<1;1,0>:ud  r97.7<0;1,0>:d  
        shr (8|M0)               r4.0<1>:ud    r153.0<1;1,0>:ud  r97.7<0;1,0>:d  
        and (8|M0)               r203.0<1>:d   r3.0<1;1,0>:d     63:w               {Compacted,I@2}
        and (8|M0)               r204.0<1>:d   r4.0<1;1,0>:d     63:w               {Compacted,I@2}
L8064:
        join (8|M0)                          L10176                                
L8080:
        addc (8|M0)              r3.0<1>:ud    r130.0<1;1,0>:ud  r102.5<0;1,0>:ud {AccWrEn,Compacted}
// Load the tile's 32 bytes of fifth bits.
        send.ugm (8|M0)          r23      r132    null:0  0x0            0x04804580           {$4} // wr:2+0, rd:8; load.ugm.d32x8.a64
        mov (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M0)               r6.1<2>:ud    r4.0<1;1,0>:ud    r131.0<1;1,0>:ud {Compacted,I@1}
        mov (8|M0)               r6.0<2>:d     r3.0<1;1,0>:d                   
// Load the tile's 32 nibble bytes of the sub-block pair.
        send.ugm (8|M0)          r8       r6      null:0  0x0            0x04804580           {A@1,$5} // wr:2+0, rd:8; load.ugm.d32x8.a64
        shr (8|M0)               r31.0<1>:ud   r23.0<1;1,0>:ud   r97.6<0;1,0>:d   {$4.dst}
        shr (8|M0)               r3.0<1>:ud    r25.0<1;1,0>:ud   r97.6<0;1,0>:d  
        shr (8|M0)               r4.0<1>:ud    r24.0<1;1,0>:ud   r97.6<0;1,0>:d  
        shr (8|M0)               r6.0<1>:ud    r26.0<1;1,0>:ud   r97.6<0;1,0>:d   {$5.src}
        shr (8|M0)               r7.0<1>:ud    r27.0<1;1,0>:ud   r97.6<0;1,0>:d  
        shl (8|M0)               r31.0<1>:d    r31.0<1;1,0>:d    4:w               {Compacted,I@5}
        shl (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     4:w               {Compacted,I@5}
        shl (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     4:w               {Compacted,I@5}
        shl (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     4:w               {Compacted,I@5}
        shl (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     4:w               {Compacted,I@5}
        and (8|M0)               r31.0<1>:d    r31.0<1;1,0>:d    269488144:d               {I@5}
        and (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     269488144:d               {I@5}
        and (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     269488144:d               {I@5}
        and (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     269488144:d               {I@5}
        and (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     269488144:d               {I@5}
        shr (8|M0)               acc0.0<1>:ud  r8.0<1;1,0>:ud    r102.6<0;1,0>:d  {$5.dst}
        shr (8|M0)               acc2.0<1>:ud  r10.0<1;1,0>:ud   r102.6<0;1,0>:d 
        shr (8|M0)               acc4.0<1>:ud  r9.0<1;1,0>:ud    r102.6<0;1,0>:d 
        shr (8|M0)               acc6.0<1>:ud  r11.0<1;1,0>:ud   r102.6<0;1,0>:d 
        shr (8|M0)               r22.0<1>:ud   r15.0<1;1,0>:ud   r102.6<0;1,0>:d 
        bfn.0xF8 (8|M0)          r31.0<1>:ud   acc0.0<1;0>:ud    r97.4<0;0>:ud     r31.0<1>:ud      {I@7} // s0&s1|s2
        bfn.0xF8 (8|M0)          r9.0<1>:ud    acc2.0<1;0>:ud    r97.4<0;0>:ud     r3.0<1>:ud       {I@7} // s0&s1|s2
        bfn.0xF8 (8|M0)          r8.0<1>:ud    acc4.0<1;0>:ud    r97.4<0;0>:ud     r4.0<1>:ud       {I@7} // s0&s1|s2
        shr (8|M0)               acc0.0<1>:ud  r12.0<1;1,0>:ud   r102.6<0;1,0>:d 
        bfn.0xF8 (8|M0)          r10.0<1>:ud   acc6.0<1;0>:ud    r97.4<0;0>:ud     r6.0<1>:ud       {I@7} // s0&s1|s2
        mov (8|M0)               r3.0<4>:ub    r31.3<4;1,0>:ub                  {I@5}
        mov (8|M0)               r5.0<4>:ub    r31.2<4;1,0>:ub                 
        mov (8|M0)               r15.0<4>:ub   r31.1<4;1,0>:ub                 
        mov (8|M0)               r6.0<4>:ub    r8.1<4;1,0>:ub                   {I@6}
        shr (8|M0)               r32.0<1>:ud   r28.0<1;1,0>:ud   r97.6<0;1,0>:d  
        mov (8|M0)               r4.0<2>:hf    r3.0<4;1,0>:ub                   {I@5}
        mov (8|M0)               r3.0<4>:ub    r9.1<4;1,0>:ub                   {F@1}
        shr (8|M0)               r33.0<1>:ud   r29.0<1;1,0>:ud   r97.6<0;1,0>:d  
        mov (8|M0)               r24.0<2>:hf   r5.0<4;1,0>:ub                   {I@6}
        mov (8|M0)               r16.0<4>:ub   r8.2<4;1,0>:ub                  
        bfn.0xF8 (8|M0)          r11.0<1>:ud   acc0.0<1;0>:ud    r97.4<0;0>:ud     r7.0<1>:ud       // s0&s1|s2
        mov (8|M0)               r35.0<2>:hf   r15.0<4;1,0>:ub                  {I@7}
        mov (8|M0)               r24.1<2>:uw   r4.0<2;1,0>:uw                   {F@2}
        shr (8|M0)               r34.0<1>:ud   r30.0<1;1,0>:ud   r97.6<0;1,0>:d  
        mov (8|M0)               r25.0<2>:hf   r8.0<4;1,0>:ub                  
        mov (8|M0)               r7.0<2>:hf    r6.0<4;1,0>:ub                   {A@3}
        mov (8|M0)               r15.0<4>:ub   r8.3<4;1,0>:ub                   {F@3}
        mov (8|M0)               r4.0<2>:hf    r3.0<4;1,0>:ub                   {I@3}
        mov (8|M0)               r6.0<4>:ub    r9.3<4;1,0>:ub                   {F@2}
        mov (8|M0)               r8.0<4>:ub    r10.1<4;1,0>:ub                 
        mov (8|M0)               r3.0<4>:ub    r10.3<4;1,0>:ub                  {F@1}
        shl (8|M0)               r32.0<1>:d    r32.0<1;1,0>:d    4:w               {Compacted}
        shl (8|M0)               r33.0<1>:d    r33.0<1;1,0>:d    4:w               {Compacted}
        mov (8|M0)               r27.0<2>:hf   r9.0<4;1,0>:ub                  
        mov (8|M0)               r26.0<2>:hf   r16.0<4;1,0>:ub                 
        mov (8|M0)               r5.0<4>:ub    r9.2<4;1,0>:ub                  
        shl (8|M0)               r34.0<1>:d    r34.0<1;1,0>:d    4:w               {Compacted,I@7}
        mov (8|M0)               r25.1<2>:uw   r7.0<2;1,0>:uw                  
        mov (8|M0)               r17.0<2>:hf   r15.0<4;1,0>:ub                  {I@7}
        mov (8|M0)               r27.1<2>:uw   r4.0<2;1,0>:uw                   {F@3}
        mov (8|M0)               r16.0<4>:ub   r10.2<4;1,0>:ub                  {F@2}
        mov (8|M0)               r7.0<2>:hf    r6.0<4;1,0>:ub                   {A@3}
        mov (8|M0)               r15.0<2>:hf   r8.0<4;1,0>:ub                  
        mov (8|M0)               r4.0<2>:hf    r3.0<4;1,0>:ub                   {I@2}
        shr (8|M0)               acc0.0<1>:ud  r13.0<1;1,0>:ud   r102.6<0;1,0>:d 
        shr (8|M0)               acc2.0<1>:ud  r14.0<1;1,0>:ud   r102.6<0;1,0>:d 
        and (8|M0)               r32.0<1>:d    r32.0<1;1,0>:d    269488144:d              
        and (8|M0)               r33.0<1>:d    r33.0<1;1,0>:d    269488144:d              
        mov (8|M0)               r23.0<2>:hf   r31.0<4;1,0>:ub                 
        mov (8|M0)               r29.0<2>:hf   r10.0<4;1,0>:ub                 
        mov (8|M0)               r28.0<2>:hf   r5.0<4;1,0>:ub                  
        and (8|M0)               r34.0<1>:d    r34.0<1;1,0>:d    269488144:d              
        mov (8|M0)               r30.0<2>:hf   r16.0<4;1,0>:ub                  {I@6}
        mov (8|M0)               r26.1<2>:uw   r17.0<2;1,0>:uw                  {F@7}
        mov (8|M0)               r23.1<2>:uw   r35.0<2;1,0>:uw                  {F@4}
        mov (8|M0)               r29.1<2>:uw   r15.0<2;1,0>:uw                  {F@3}
        mov (8|M0)               r28.1<2>:uw   r7.0<2;1,0>:uw                   {F@2}
        mov (8|M0)               r30.1<2>:uw   r4.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r5.0<4>:ub    r11.1<4;1,0>:ub                 
        mov (8|M0)               r7.0<4>:ub    r11.2<4;1,0>:ub                 
        bfn.0xF8 (8|M0)          r12.0<1>:ud   acc0.0<1;0>:ud    r97.4<0;0>:ud     r32.0<1>:ud      {I@7} // s0&s1|s2
        bfn.0xF8 (8|M0)          r13.0<1>:ud   acc2.0<1;0>:ud    r97.4<0;0>:ud     r33.0<1>:ud      {I@7} // s0&s1|s2
        bfn.0xF8 (8|M0)          r14.0<1>:ud   r22.0<1;0>:ud     r97.4<0;0>:ud     r34.0<1>:ud      {I@7} // s0&s1|s2
        sync.nop                             null                             {Compacted,A@1}
// DPAS: 8 tokens x 8 rows x values 0-15 of the activations.
        dpas.8x8 (8|M0)          r15:f         null:f            r23:hf            r161.0:hf        {$6}
        mov (8|M0)               r8.0<4>:ub    r11.3<4;1,0>:ub                 
        mov (8|M0)               r6.0<2>:hf    r5.0<4;1,0>:ub                  
        mov (8|M0)               r32.0<2>:hf   r7.0<4;1,0>:ub                  
        mov (8|M0)               r3.0<4>:ub    r12.1<4;1,0>:ub                 
        mov (8|M0)               r5.0<4>:ub    r12.3<4;1,0>:ub                  {F@2}
        mov (8|M0)               r7.0<4>:ub    r13.1<4;1,0>:ub                  {F@1}
        mov (8|M0)               r31.0<2>:hf   r11.0<4;1,0>:ub                 
        mov (8|M0)               r10.0<4>:ub   r12.2<4;1,0>:ub                 
        mov (8|M0)               r9.0<2>:hf    r8.0<4;1,0>:ub                   {I@5}
        mov (8|M0)               r31.1<2>:uw   r6.0<2;1,0>:uw                   {F@2}
        mov (8|M0)               r4.0<2>:hf    r3.0<4;1,0>:ub                   {I@5}
        mov (8|M0)               r6.0<2>:hf    r5.0<4;1,0>:ub                   {A@1}
        mov (8|M0)               r8.0<2>:hf    r7.0<4;1,0>:ub                  
        mov (8|M0)               r3.0<4>:ub    r13.3<4;1,0>:ub                  {F@3}
        mov (8|M0)               r5.0<4>:ub    r14.1<4;1,0>:ub                  {F@2}
        mov (8|M0)               r7.0<4>:ub    r14.3<4;1,0>:ub                  {F@1}
        mov (8|M0)               r33.0<2>:hf   r12.0<4;1,0>:ub                 
        mov (8|M0)               r35.0<2>:hf   r13.0<4;1,0>:ub                 
        mov (8|M0)               r34.0<2>:hf   r10.0<4;1,0>:ub                 
        mov (8|M0)               r32.1<2>:uw   r9.0<2;1,0>:uw                  
        mov (8|M0)               r33.1<2>:uw   r4.0<2;1,0>:uw                   {F@3}
        mov (8|M0)               r35.1<2>:uw   r8.0<2;1,0>:uw                   {F@2}
        mov (8|M0)               r34.1<2>:uw   r6.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r10.0<4>:ub   r14.2<4;1,0>:ub                 
        mov (8|M0)               r9.0<4>:ub    r13.2<4;1,0>:ub                 
        mov (8|M0)               r4.0<2>:hf    r3.0<4;1,0>:ub                   {A@5}
        mov (8|M0)               r8.0<2>:hf    r7.0<4;1,0>:ub                   {I@4}
        mov (8|M0)               r6.0<2>:hf    r5.0<4;1,0>:ub                   {I@3}
        mov (8|M0)               r37.0<2>:hf   r14.0<4;1,0>:ub                 
        mov (8|M0)               r38.0<2>:hf   r10.0<4;1,0>:ub                  {I@2}
        mov (8|M0)               r36.0<2>:hf   r9.0<4;1,0>:ub                   {I@1}
        mov (8|M0)               r36.1<2>:uw   r4.0<2;1,0>:uw                   {A@1}
        mov (8|M0)               r38.1<2>:uw   r8.0<2;1,0>:uw                  
        mov (8|M0)               r37.1<2>:uw   r6.0<2;1,0>:uw                  
        mov (8|M0)               r3.0<1>:f     r203.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r13.0<1>:f    r204.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,A@1}
// DPAS: values 16-31 of the activations.
        dpas.8x8 (8|M0)          r15:f         r15:f             r31:hf            r169.0:hf        {$6}
        mul (8|M0)               acc0.0<1>:f   r93.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,F@2}
        mul (8|M0)               acc1.0<1>:f   -r96.0<1;1,0>:f   r13.0<1;1,0>:f   {Compacted,F@2}
// DPAS: values 0-15 of the rounding errors.
        dpas.8x8 (8|M0)          r15:f         r15:f             r23:hf            r177.0:hf        {$6}
// DPAS: values 16-31 of the rounding errors; then sums = fma(product, d * scale, sums) - dmin * min * total.
        dpas.8x8 (8|M0)          r15:f         r15:f             r31:hf            r185.0:hf        {$6}
        mad (8|M0)               acc2.0<1>:f   r67.0<1;0>:f      acc0.0<1;0>:f     r15.0<1>:f       {Compacted,$6.dst}
        mad (8|M0)               acc3.0<1>:f   r68.0<1;0>:f      acc0.0<1;0>:f     r16.0<1>:f       {Compacted}
        mad (8|M0)               acc4.0<1>:f   r69.0<1;0>:f      acc0.0<1;0>:f     r17.0<1>:f       {Compacted}
        mad (8|M0)               acc5.0<1>:f   r70.0<1;0>:f      acc0.0<1;0>:f     r18.0<1>:f       {Compacted}
        mad (8|M0)               acc6.0<1>:f   r71.0<1;0>:f      acc0.0<1;0>:f     r19.0<1>:f       {Compacted}
        mad (8|M0)               acc7.0<1>:f   r72.0<1;0>:f      acc0.0<1;0>:f     r20.0<1>:f       {Compacted}
        mad (8|M0)               r11.0<1>:f    r73.0<1;0>:f      acc0.0<1;0>:f     r21.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r74.0<1;0>:f      acc0.0<1;0>:f     r22.0<1>:f       {Compacted}
        mad (8|M0)               r67.0<1>:f    acc2.0<1;0>:f     acc1.0<1;0>:f     r193.0<1>:f     
        mad (8|M0)               r68.0<1>:f    acc3.0<1;0>:f     acc1.0<1;0>:f     r194.0<1>:f     
        mad (8|M0)               r69.0<1>:f    acc4.0<1;0>:f     acc1.0<1;0>:f     r195.0<1>:f     
        mad (8|M0)               r70.0<1>:f    acc5.0<1;0>:f     acc1.0<1;0>:f     r196.0<1>:f     
        mad (8|M0)               r71.0<1>:f    acc6.0<1;0>:f     acc1.0<1;0>:f     r197.0<1>:f     
        mad (8|M0)               r72.0<1>:f    acc7.0<1;0>:f     acc1.0<1;0>:f     r198.0<1>:f     
        mad (8|M0)               r73.0<1>:f    r11.0<1;0>:f      acc1.0<1;0>:f     r199.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r74.0<1>:f    acc0.0<1;0>:f     acc1.0<1;0>:f     r200.0<1>:f     
L10176:
        join (8|M0)                          L15112                                
L10192:
// Skip a column tile past n.
(~f0.1) goto (8|M0)                          L12560                  L12560                
L10208:
(f1.1)  goto (8|M0)                          L10384                  L10384                
L10224:
        shr (8|M0)               acc0.0<1>:ud  r155.0<1;1,0>:ud  r102.4<0;1,0>:d  {A@1}
        shr (8|M0)               acc2.0<1>:ud  r156.0<1;1,0>:ud  r102.4<0;1,0>:d 
        shr (8|M0)               acc4.0<1>:ud  r154.0<1;1,0>:ud  r102.4<0;1,0>:d 
        shr (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud  2:w              
        shr (8|M0)               r5.0<1>:ud    acc2.0<1;1,0>:ud  2:w              
        and (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     48:w               {Compacted,I@2}
        and (8|M0)               r5.0<1>:d     r5.0<1;1,0>:d     48:w               {Compacted,I@2}
        bfn.0xF8 (8|M0)          r205.0<1>:ud  acc4.0<1;0>:ud    r97.5<0;0>:ud     r4.0<1>:ud       {I@2} // s0&s1|s2
        shr (8|M0)               acc0.0<1>:ud  acc4.0<1;1,0>:ud  4:w              
        bfn.0xF8 (8|M0)          r206.0<1>:ud  acc0.0<1;0>:ud    r97.5<0;0>:ud     r5.0<1>:ud       {I@3} // s0&s1|s2
        goto (8|M0)                          L10384                  L10448                
L10384:
        join (8|M0)                          L10448                                
L10400:
        shr (8|M0)               r3.0<1>:ud    r155.0<1;1,0>:ud  r97.7<0;1,0>:d  
        shr (8|M0)               r4.0<1>:ud    r156.0<1;1,0>:ud  r97.7<0;1,0>:d  
        and (8|M0)               r205.0<1>:d   r3.0<1;1,0>:d     63:w               {Compacted,I@2}
        and (8|M0)               r206.0<1>:d   r4.0<1;1,0>:d     63:w               {Compacted,I@2}
L10448:
        join (8|M0)                          L12560                                
L10464:
        addc (8|M0)              r3.0<1>:ud    r134.0<1;1,0>:ud  r102.5<0;1,0>:ud {AccWrEn,Compacted}
// Load the tile's 32 bytes of fifth bits.
        send.ugm (8|M0)          r23      r136    null:0  0x0            0x04804580           {$7} // wr:2+0, rd:8; load.ugm.d32x8.a64
        mov (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M0)               r6.1<2>:ud    r4.0<1;1,0>:ud    r135.0<1;1,0>:ud {Compacted,I@1}
        mov (8|M0)               r6.0<2>:d     r3.0<1;1,0>:d                   
// Load the tile's 32 nibble bytes of the sub-block pair.
        send.ugm (8|M0)          r8       r6      null:0  0x0            0x04804580           {A@1,$8} // wr:2+0, rd:8; load.ugm.d32x8.a64
        shr (8|M0)               r31.0<1>:ud   r23.0<1;1,0>:ud   r97.6<0;1,0>:d   {$7.dst}
        shr (8|M0)               r3.0<1>:ud    r25.0<1;1,0>:ud   r97.6<0;1,0>:d  
        shr (8|M0)               r4.0<1>:ud    r24.0<1;1,0>:ud   r97.6<0;1,0>:d  
        shr (8|M0)               r6.0<1>:ud    r26.0<1;1,0>:ud   r97.6<0;1,0>:d   {$8.src}
        shr (8|M0)               r7.0<1>:ud    r27.0<1;1,0>:ud   r97.6<0;1,0>:d  
        shl (8|M0)               r31.0<1>:d    r31.0<1;1,0>:d    4:w               {Compacted,I@5}
        shl (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     4:w               {Compacted,I@5}
        shl (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     4:w               {Compacted,I@5}
        shl (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     4:w               {Compacted,I@5}
        shl (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     4:w               {Compacted,I@5}
        and (8|M0)               r31.0<1>:d    r31.0<1;1,0>:d    269488144:d               {I@5}
        and (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     269488144:d               {I@5}
        and (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     269488144:d               {I@5}
        and (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     269488144:d               {I@5}
        and (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     269488144:d               {I@5}
        shr (8|M0)               acc0.0<1>:ud  r8.0<1;1,0>:ud    r102.6<0;1,0>:d  {$8.dst}
        shr (8|M0)               acc2.0<1>:ud  r10.0<1;1,0>:ud   r102.6<0;1,0>:d 
        shr (8|M0)               acc4.0<1>:ud  r9.0<1;1,0>:ud    r102.6<0;1,0>:d 
        shr (8|M0)               acc6.0<1>:ud  r11.0<1;1,0>:ud   r102.6<0;1,0>:d 
        shr (8|M0)               r22.0<1>:ud   r15.0<1;1,0>:ud   r102.6<0;1,0>:d 
        bfn.0xF8 (8|M0)          r31.0<1>:ud   acc0.0<1;0>:ud    r97.4<0;0>:ud     r31.0<1>:ud      {I@7} // s0&s1|s2
        bfn.0xF8 (8|M0)          r9.0<1>:ud    acc2.0<1;0>:ud    r97.4<0;0>:ud     r3.0<1>:ud       {I@7} // s0&s1|s2
        bfn.0xF8 (8|M0)          r8.0<1>:ud    acc4.0<1;0>:ud    r97.4<0;0>:ud     r4.0<1>:ud       {I@7} // s0&s1|s2
        shr (8|M0)               acc0.0<1>:ud  r12.0<1;1,0>:ud   r102.6<0;1,0>:d 
        bfn.0xF8 (8|M0)          r10.0<1>:ud   acc6.0<1;0>:ud    r97.4<0;0>:ud     r6.0<1>:ud       {I@7} // s0&s1|s2
        mov (8|M0)               r3.0<4>:ub    r31.3<4;1,0>:ub                  {I@5}
        mov (8|M0)               r5.0<4>:ub    r31.2<4;1,0>:ub                 
        mov (8|M0)               r15.0<4>:ub   r31.1<4;1,0>:ub                 
        mov (8|M0)               r6.0<4>:ub    r8.1<4;1,0>:ub                   {I@6}
        shr (8|M0)               r32.0<1>:ud   r28.0<1;1,0>:ud   r97.6<0;1,0>:d  
        mov (8|M0)               r4.0<2>:hf    r3.0<4;1,0>:ub                   {I@5}
        mov (8|M0)               r3.0<4>:ub    r9.1<4;1,0>:ub                   {F@1}
        shr (8|M0)               r33.0<1>:ud   r29.0<1;1,0>:ud   r97.6<0;1,0>:d  
        mov (8|M0)               r24.0<2>:hf   r5.0<4;1,0>:ub                   {I@6}
        mov (8|M0)               r16.0<4>:ub   r8.2<4;1,0>:ub                  
        bfn.0xF8 (8|M0)          r11.0<1>:ud   acc0.0<1;0>:ud    r97.4<0;0>:ud     r7.0<1>:ud       // s0&s1|s2
        mov (8|M0)               r35.0<2>:hf   r15.0<4;1,0>:ub                  {I@7}
        mov (8|M0)               r24.1<2>:uw   r4.0<2;1,0>:uw                   {F@2}
        shr (8|M0)               r34.0<1>:ud   r30.0<1;1,0>:ud   r97.6<0;1,0>:d  
        mov (8|M0)               r25.0<2>:hf   r8.0<4;1,0>:ub                  
        mov (8|M0)               r7.0<2>:hf    r6.0<4;1,0>:ub                   {A@3}
        mov (8|M0)               r15.0<4>:ub   r8.3<4;1,0>:ub                   {F@3}
        mov (8|M0)               r4.0<2>:hf    r3.0<4;1,0>:ub                   {I@3}
        mov (8|M0)               r6.0<4>:ub    r9.3<4;1,0>:ub                   {F@2}
        mov (8|M0)               r8.0<4>:ub    r10.1<4;1,0>:ub                 
        mov (8|M0)               r3.0<4>:ub    r10.3<4;1,0>:ub                  {F@1}
        shl (8|M0)               r32.0<1>:d    r32.0<1;1,0>:d    4:w               {Compacted}
        shl (8|M0)               r33.0<1>:d    r33.0<1;1,0>:d    4:w               {Compacted}
        mov (8|M0)               r27.0<2>:hf   r9.0<4;1,0>:ub                  
        mov (8|M0)               r26.0<2>:hf   r16.0<4;1,0>:ub                 
        mov (8|M0)               r5.0<4>:ub    r9.2<4;1,0>:ub                  
        shl (8|M0)               r34.0<1>:d    r34.0<1;1,0>:d    4:w               {Compacted,I@7}
        mov (8|M0)               r25.1<2>:uw   r7.0<2;1,0>:uw                  
        mov (8|M0)               r17.0<2>:hf   r15.0<4;1,0>:ub                  {I@7}
        mov (8|M0)               r27.1<2>:uw   r4.0<2;1,0>:uw                   {F@3}
        mov (8|M0)               r16.0<4>:ub   r10.2<4;1,0>:ub                  {F@2}
        mov (8|M0)               r7.0<2>:hf    r6.0<4;1,0>:ub                   {A@3}
        mov (8|M0)               r15.0<2>:hf   r8.0<4;1,0>:ub                  
        mov (8|M0)               r4.0<2>:hf    r3.0<4;1,0>:ub                   {I@2}
        shr (8|M0)               acc0.0<1>:ud  r13.0<1;1,0>:ud   r102.6<0;1,0>:d 
        shr (8|M0)               acc2.0<1>:ud  r14.0<1;1,0>:ud   r102.6<0;1,0>:d 
        and (8|M0)               r32.0<1>:d    r32.0<1;1,0>:d    269488144:d              
        and (8|M0)               r33.0<1>:d    r33.0<1;1,0>:d    269488144:d              
        mov (8|M0)               r23.0<2>:hf   r31.0<4;1,0>:ub                 
        mov (8|M0)               r29.0<2>:hf   r10.0<4;1,0>:ub                 
        mov (8|M0)               r28.0<2>:hf   r5.0<4;1,0>:ub                  
        and (8|M0)               r34.0<1>:d    r34.0<1;1,0>:d    269488144:d              
        mov (8|M0)               r30.0<2>:hf   r16.0<4;1,0>:ub                  {I@6}
        mov (8|M0)               r26.1<2>:uw   r17.0<2;1,0>:uw                  {F@7}
        mov (8|M0)               r23.1<2>:uw   r35.0<2;1,0>:uw                  {F@4}
        mov (8|M0)               r29.1<2>:uw   r15.0<2;1,0>:uw                  {F@3}
        mov (8|M0)               r28.1<2>:uw   r7.0<2;1,0>:uw                   {F@2}
        mov (8|M0)               r30.1<2>:uw   r4.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r5.0<4>:ub    r11.1<4;1,0>:ub                 
        mov (8|M0)               r7.0<4>:ub    r11.2<4;1,0>:ub                 
        bfn.0xF8 (8|M0)          r12.0<1>:ud   acc0.0<1;0>:ud    r97.4<0;0>:ud     r32.0<1>:ud      {I@7} // s0&s1|s2
        bfn.0xF8 (8|M0)          r13.0<1>:ud   acc2.0<1;0>:ud    r97.4<0;0>:ud     r33.0<1>:ud      {I@7} // s0&s1|s2
        bfn.0xF8 (8|M0)          r14.0<1>:ud   r22.0<1;0>:ud     r97.4<0;0>:ud     r34.0<1>:ud      {I@7} // s0&s1|s2
        sync.nop                             null                             {Compacted,A@1}
// DPAS: 8 tokens x 8 rows x values 0-15 of the activations.
        dpas.8x8 (8|M0)          r15:f         null:f            r23:hf            r161.0:hf        {$9}
        mov (8|M0)               r8.0<4>:ub    r11.3<4;1,0>:ub                 
        mov (8|M0)               r6.0<2>:hf    r5.0<4;1,0>:ub                  
        mov (8|M0)               r32.0<2>:hf   r7.0<4;1,0>:ub                  
        mov (8|M0)               r3.0<4>:ub    r12.1<4;1,0>:ub                 
        mov (8|M0)               r5.0<4>:ub    r12.3<4;1,0>:ub                  {F@2}
        mov (8|M0)               r7.0<4>:ub    r13.1<4;1,0>:ub                  {F@1}
        mov (8|M0)               r31.0<2>:hf   r11.0<4;1,0>:ub                 
        mov (8|M0)               r10.0<4>:ub   r12.2<4;1,0>:ub                 
        mov (8|M0)               r9.0<2>:hf    r8.0<4;1,0>:ub                   {I@5}
        mov (8|M0)               r31.1<2>:uw   r6.0<2;1,0>:uw                   {F@2}
        mov (8|M0)               r4.0<2>:hf    r3.0<4;1,0>:ub                   {I@5}
        mov (8|M0)               r6.0<2>:hf    r5.0<4;1,0>:ub                   {A@1}
        mov (8|M0)               r8.0<2>:hf    r7.0<4;1,0>:ub                  
        mov (8|M0)               r3.0<4>:ub    r13.3<4;1,0>:ub                  {F@3}
        mov (8|M0)               r5.0<4>:ub    r14.1<4;1,0>:ub                  {F@2}
        mov (8|M0)               r7.0<4>:ub    r14.3<4;1,0>:ub                  {F@1}
        mov (8|M0)               r33.0<2>:hf   r12.0<4;1,0>:ub                 
        mov (8|M0)               r35.0<2>:hf   r13.0<4;1,0>:ub                 
        mov (8|M0)               r34.0<2>:hf   r10.0<4;1,0>:ub                 
        mov (8|M0)               r32.1<2>:uw   r9.0<2;1,0>:uw                  
        mov (8|M0)               r33.1<2>:uw   r4.0<2;1,0>:uw                   {F@3}
        mov (8|M0)               r35.1<2>:uw   r8.0<2;1,0>:uw                   {F@2}
        mov (8|M0)               r34.1<2>:uw   r6.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r10.0<4>:ub   r14.2<4;1,0>:ub                 
        mov (8|M0)               r9.0<4>:ub    r13.2<4;1,0>:ub                 
        mov (8|M0)               r4.0<2>:hf    r3.0<4;1,0>:ub                   {A@5}
        mov (8|M0)               r8.0<2>:hf    r7.0<4;1,0>:ub                   {I@4}
        mov (8|M0)               r6.0<2>:hf    r5.0<4;1,0>:ub                   {I@3}
        mov (8|M0)               r37.0<2>:hf   r14.0<4;1,0>:ub                 
        mov (8|M0)               r38.0<2>:hf   r10.0<4;1,0>:ub                  {I@2}
        mov (8|M0)               r36.0<2>:hf   r9.0<4;1,0>:ub                   {I@1}
        mov (8|M0)               r36.1<2>:uw   r4.0<2;1,0>:uw                   {A@1}
        mov (8|M0)               r38.1<2>:uw   r8.0<2;1,0>:uw                  
        mov (8|M0)               r37.1<2>:uw   r6.0<2;1,0>:uw                  
        mov (8|M0)               r3.0<1>:f     r205.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r13.0<1>:f    r206.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,A@1}
// DPAS: values 16-31 of the activations.
        dpas.8x8 (8|M0)          r15:f         r15:f             r31:hf            r169.0:hf        {$9}
        mul (8|M0)               acc0.0<1>:f   r92.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,F@2}
        mul (8|M0)               acc1.0<1>:f   -r95.0<1;1,0>:f   r13.0<1;1,0>:f   {Compacted,F@2}
// DPAS: values 0-15 of the rounding errors.
        dpas.8x8 (8|M0)          r15:f         r15:f             r23:hf            r177.0:hf        {$9}
// DPAS: values 16-31 of the rounding errors; then sums = fma(product, d * scale, sums) - dmin * min * total.
        dpas.8x8 (8|M0)          r15:f         r15:f             r31:hf            r185.0:hf        {$9}
        mad (8|M0)               acc2.0<1>:f   r59.0<1;0>:f      acc0.0<1;0>:f     r15.0<1>:f       {Compacted,$9.dst}
        mad (8|M0)               acc3.0<1>:f   r60.0<1;0>:f      acc0.0<1;0>:f     r16.0<1>:f       {Compacted}
        mad (8|M0)               acc4.0<1>:f   r61.0<1;0>:f      acc0.0<1;0>:f     r17.0<1>:f       {Compacted}
        mad (8|M0)               acc5.0<1>:f   r62.0<1;0>:f      acc0.0<1;0>:f     r18.0<1>:f       {Compacted}
        mad (8|M0)               acc6.0<1>:f   r63.0<1;0>:f      acc0.0<1;0>:f     r19.0<1>:f       {Compacted}
        mad (8|M0)               acc7.0<1>:f   r64.0<1;0>:f      acc0.0<1;0>:f     r20.0<1>:f       {Compacted}
        mad (8|M0)               r11.0<1>:f    r65.0<1;0>:f      acc0.0<1;0>:f     r21.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r66.0<1;0>:f      acc0.0<1;0>:f     r22.0<1>:f       {Compacted}
        mad (8|M0)               r59.0<1>:f    acc2.0<1;0>:f     acc1.0<1;0>:f     r193.0<1>:f     
        mad (8|M0)               r60.0<1>:f    acc3.0<1;0>:f     acc1.0<1;0>:f     r194.0<1>:f     
        mad (8|M0)               r61.0<1>:f    acc4.0<1;0>:f     acc1.0<1;0>:f     r195.0<1>:f     
        mad (8|M0)               r62.0<1>:f    acc5.0<1;0>:f     acc1.0<1;0>:f     r196.0<1>:f     
        mad (8|M0)               r63.0<1>:f    acc6.0<1;0>:f     acc1.0<1;0>:f     r197.0<1>:f     
        mad (8|M0)               r64.0<1>:f    acc7.0<1;0>:f     acc1.0<1;0>:f     r198.0<1>:f     
        mad (8|M0)               r65.0<1>:f    r11.0<1;0>:f      acc1.0<1;0>:f     r199.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r66.0<1>:f    acc0.0<1;0>:f     acc1.0<1;0>:f     r200.0<1>:f     
L12560:
        join (8|M0)                          L15112                                
L12576:
// Skip a column tile past n.
(~f0.0) goto (8|M0)                          L14944                  L14944                
L12592:
(f1.1)  goto (8|M0)                          L12768                  L12768                
L12608:
        shr (8|M0)               acc0.0<1>:ud  r158.0<1;1,0>:ud  r102.4<0;1,0>:d  {A@1}
        shr (8|M0)               acc2.0<1>:ud  r159.0<1;1,0>:ud  r102.4<0;1,0>:d 
        shr (8|M0)               acc4.0<1>:ud  r157.0<1;1,0>:ud  r102.4<0;1,0>:d 
        shr (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud  2:w              
        shr (8|M0)               r5.0<1>:ud    acc2.0<1;1,0>:ud  2:w              
        and (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     48:w               {Compacted,I@2}
        and (8|M0)               r5.0<1>:d     r5.0<1;1,0>:d     48:w               {Compacted,I@2}
        bfn.0xF8 (8|M0)          r207.0<1>:ud  acc4.0<1;0>:ud    r97.5<0;0>:ud     r4.0<1>:ud       {I@2} // s0&s1|s2
        shr (8|M0)               acc0.0<1>:ud  acc4.0<1;1,0>:ud  4:w              
        bfn.0xF8 (8|M0)          r208.0<1>:ud  acc0.0<1;0>:ud    r97.5<0;0>:ud     r5.0<1>:ud       {I@3} // s0&s1|s2
        goto (8|M0)                          L12768                  L12832                
L12768:
        join (8|M0)                          L12832                                
L12784:
        shr (8|M0)               r3.0<1>:ud    r158.0<1;1,0>:ud  r97.7<0;1,0>:d  
        shr (8|M0)               r4.0<1>:ud    r159.0<1;1,0>:ud  r97.7<0;1,0>:d  
        and (8|M0)               r207.0<1>:d   r3.0<1;1,0>:d     63:w               {Compacted,I@2}
        and (8|M0)               r208.0<1>:d   r4.0<1;1,0>:d     63:w               {Compacted,I@2}
L12832:
        join (8|M0)                          L14944                                
L12848:
        addc (8|M0)              r3.0<1>:ud    r138.0<1;1,0>:ud  r102.5<0;1,0>:ud {AccWrEn,Compacted}
// Load the tile's 32 bytes of fifth bits.
        send.ugm (8|M0)          r23      r140    null:0  0x0            0x04804580           {$10} // wr:2+0, rd:8; load.ugm.d32x8.a64
        mov (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M0)               r6.1<2>:ud    r4.0<1;1,0>:ud    r139.0<1;1,0>:ud {Compacted,I@1}
        mov (8|M0)               r6.0<2>:d     r3.0<1;1,0>:d                   
// Load the tile's 32 nibble bytes of the sub-block pair.
        send.ugm (8|M0)          r8       r6      null:0  0x0            0x04804580           {A@1,$11} // wr:2+0, rd:8; load.ugm.d32x8.a64
        shr (8|M0)               r31.0<1>:ud   r23.0<1;1,0>:ud   r97.6<0;1,0>:d   {$10.dst}
        shr (8|M0)               r3.0<1>:ud    r25.0<1;1,0>:ud   r97.6<0;1,0>:d  
        shr (8|M0)               r4.0<1>:ud    r24.0<1;1,0>:ud   r97.6<0;1,0>:d  
        shr (8|M0)               r6.0<1>:ud    r26.0<1;1,0>:ud   r97.6<0;1,0>:d   {$11.src}
        shr (8|M0)               r7.0<1>:ud    r27.0<1;1,0>:ud   r97.6<0;1,0>:d  
        shl (8|M0)               r31.0<1>:d    r31.0<1;1,0>:d    4:w               {Compacted,I@5}
        shl (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     4:w               {Compacted,I@5}
        shl (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     4:w               {Compacted,I@5}
        shl (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     4:w               {Compacted,I@5}
        shl (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     4:w               {Compacted,I@5}
        and (8|M0)               r31.0<1>:d    r31.0<1;1,0>:d    269488144:d               {I@5}
        and (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     269488144:d               {I@5}
        and (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     269488144:d               {I@5}
        and (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     269488144:d               {I@5}
        and (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     269488144:d               {I@5}
        shr (8|M0)               acc0.0<1>:ud  r8.0<1;1,0>:ud    r102.6<0;1,0>:d  {$11.dst}
        shr (8|M0)               acc2.0<1>:ud  r10.0<1;1,0>:ud   r102.6<0;1,0>:d 
        shr (8|M0)               acc4.0<1>:ud  r9.0<1;1,0>:ud    r102.6<0;1,0>:d 
        shr (8|M0)               acc6.0<1>:ud  r11.0<1;1,0>:ud   r102.6<0;1,0>:d 
        shr (8|M0)               r22.0<1>:ud   r15.0<1;1,0>:ud   r102.6<0;1,0>:d 
        bfn.0xF8 (8|M0)          r31.0<1>:ud   acc0.0<1;0>:ud    r97.4<0;0>:ud     r31.0<1>:ud      {I@7} // s0&s1|s2
        bfn.0xF8 (8|M0)          r9.0<1>:ud    acc2.0<1;0>:ud    r97.4<0;0>:ud     r3.0<1>:ud       {I@7} // s0&s1|s2
        bfn.0xF8 (8|M0)          r8.0<1>:ud    acc4.0<1;0>:ud    r97.4<0;0>:ud     r4.0<1>:ud       {I@7} // s0&s1|s2
        shr (8|M0)               acc0.0<1>:ud  r12.0<1;1,0>:ud   r102.6<0;1,0>:d 
        bfn.0xF8 (8|M0)          r10.0<1>:ud   acc6.0<1;0>:ud    r97.4<0;0>:ud     r6.0<1>:ud       {I@7} // s0&s1|s2
        mov (8|M0)               r3.0<4>:ub    r31.3<4;1,0>:ub                  {I@5}
        mov (8|M0)               r5.0<4>:ub    r31.2<4;1,0>:ub                 
        mov (8|M0)               r15.0<4>:ub   r31.1<4;1,0>:ub                 
        mov (8|M0)               r6.0<4>:ub    r8.1<4;1,0>:ub                   {I@6}
        shr (8|M0)               r32.0<1>:ud   r28.0<1;1,0>:ud   r97.6<0;1,0>:d  
        mov (8|M0)               r4.0<2>:hf    r3.0<4;1,0>:ub                   {I@5}
        mov (8|M0)               r3.0<4>:ub    r9.1<4;1,0>:ub                   {F@1}
        shr (8|M0)               r33.0<1>:ud   r29.0<1;1,0>:ud   r97.6<0;1,0>:d  
        mov (8|M0)               r24.0<2>:hf   r5.0<4;1,0>:ub                   {I@6}
        mov (8|M0)               r16.0<4>:ub   r8.2<4;1,0>:ub                  
        bfn.0xF8 (8|M0)          r11.0<1>:ud   acc0.0<1;0>:ud    r97.4<0;0>:ud     r7.0<1>:ud       // s0&s1|s2
        mov (8|M0)               r35.0<2>:hf   r15.0<4;1,0>:ub                  {I@7}
        mov (8|M0)               r24.1<2>:uw   r4.0<2;1,0>:uw                   {F@2}
        shr (8|M0)               r34.0<1>:ud   r30.0<1;1,0>:ud   r97.6<0;1,0>:d  
        mov (8|M0)               r25.0<2>:hf   r8.0<4;1,0>:ub                  
        mov (8|M0)               r7.0<2>:hf    r6.0<4;1,0>:ub                   {A@3}
        mov (8|M0)               r15.0<4>:ub   r8.3<4;1,0>:ub                   {F@3}
        mov (8|M0)               r4.0<2>:hf    r3.0<4;1,0>:ub                   {I@3}
        mov (8|M0)               r6.0<4>:ub    r9.3<4;1,0>:ub                   {F@2}
        mov (8|M0)               r8.0<4>:ub    r10.1<4;1,0>:ub                 
        mov (8|M0)               r3.0<4>:ub    r10.3<4;1,0>:ub                  {F@1}
        shl (8|M0)               r32.0<1>:d    r32.0<1;1,0>:d    4:w               {Compacted}
        shl (8|M0)               r33.0<1>:d    r33.0<1;1,0>:d    4:w               {Compacted}
        mov (8|M0)               r27.0<2>:hf   r9.0<4;1,0>:ub                  
        mov (8|M0)               r26.0<2>:hf   r16.0<4;1,0>:ub                 
        mov (8|M0)               r5.0<4>:ub    r9.2<4;1,0>:ub                  
        shl (8|M0)               r34.0<1>:d    r34.0<1;1,0>:d    4:w               {Compacted,I@7}
        mov (8|M0)               r25.1<2>:uw   r7.0<2;1,0>:uw                  
        mov (8|M0)               r17.0<2>:hf   r15.0<4;1,0>:ub                  {I@7}
        mov (8|M0)               r27.1<2>:uw   r4.0<2;1,0>:uw                   {F@3}
        mov (8|M0)               r16.0<4>:ub   r10.2<4;1,0>:ub                  {F@2}
        mov (8|M0)               r7.0<2>:hf    r6.0<4;1,0>:ub                   {A@3}
        mov (8|M0)               r15.0<2>:hf   r8.0<4;1,0>:ub                  
        mov (8|M0)               r4.0<2>:hf    r3.0<4;1,0>:ub                   {I@2}
        shr (8|M0)               acc0.0<1>:ud  r13.0<1;1,0>:ud   r102.6<0;1,0>:d 
        shr (8|M0)               acc2.0<1>:ud  r14.0<1;1,0>:ud   r102.6<0;1,0>:d 
        and (8|M0)               r32.0<1>:d    r32.0<1;1,0>:d    269488144:d              
        and (8|M0)               r33.0<1>:d    r33.0<1;1,0>:d    269488144:d              
        mov (8|M0)               r23.0<2>:hf   r31.0<4;1,0>:ub                 
        mov (8|M0)               r29.0<2>:hf   r10.0<4;1,0>:ub                 
        mov (8|M0)               r28.0<2>:hf   r5.0<4;1,0>:ub                  
        and (8|M0)               r34.0<1>:d    r34.0<1;1,0>:d    269488144:d              
        mov (8|M0)               r30.0<2>:hf   r16.0<4;1,0>:ub                  {I@6}
        mov (8|M0)               r26.1<2>:uw   r17.0<2;1,0>:uw                  {F@7}
        mov (8|M0)               r23.1<2>:uw   r35.0<2;1,0>:uw                  {F@4}
        mov (8|M0)               r29.1<2>:uw   r15.0<2;1,0>:uw                  {F@3}
        mov (8|M0)               r28.1<2>:uw   r7.0<2;1,0>:uw                   {F@2}
        mov (8|M0)               r30.1<2>:uw   r4.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r5.0<4>:ub    r11.1<4;1,0>:ub                 
        mov (8|M0)               r7.0<4>:ub    r11.2<4;1,0>:ub                 
        bfn.0xF8 (8|M0)          r12.0<1>:ud   acc0.0<1;0>:ud    r97.4<0;0>:ud     r32.0<1>:ud      {I@7} // s0&s1|s2
        bfn.0xF8 (8|M0)          r13.0<1>:ud   acc2.0<1;0>:ud    r97.4<0;0>:ud     r33.0<1>:ud      {I@7} // s0&s1|s2
        bfn.0xF8 (8|M0)          r14.0<1>:ud   r22.0<1;0>:ud     r97.4<0;0>:ud     r34.0<1>:ud      {I@7} // s0&s1|s2
        sync.nop                             null                             {Compacted,A@1}
// DPAS: 8 tokens x 8 rows x values 0-15 of the activations.
        dpas.8x8 (8|M0)          r15:f         null:f            r23:hf            r161.0:hf        {$12}
        mov (8|M0)               r8.0<4>:ub    r11.3<4;1,0>:ub                 
        mov (8|M0)               r6.0<2>:hf    r5.0<4;1,0>:ub                  
        mov (8|M0)               r32.0<2>:hf   r7.0<4;1,0>:ub                  
        mov (8|M0)               r3.0<4>:ub    r12.1<4;1,0>:ub                 
        mov (8|M0)               r5.0<4>:ub    r12.3<4;1,0>:ub                  {F@2}
        mov (8|M0)               r7.0<4>:ub    r13.1<4;1,0>:ub                  {F@1}
        mov (8|M0)               r31.0<2>:hf   r11.0<4;1,0>:ub                 
        mov (8|M0)               r10.0<4>:ub   r12.2<4;1,0>:ub                 
        mov (8|M0)               r9.0<2>:hf    r8.0<4;1,0>:ub                   {I@5}
        mov (8|M0)               r31.1<2>:uw   r6.0<2;1,0>:uw                   {F@2}
        mov (8|M0)               r4.0<2>:hf    r3.0<4;1,0>:ub                   {I@5}
        mov (8|M0)               r6.0<2>:hf    r5.0<4;1,0>:ub                   {A@1}
        mov (8|M0)               r8.0<2>:hf    r7.0<4;1,0>:ub                  
        mov (8|M0)               r3.0<4>:ub    r13.3<4;1,0>:ub                  {F@3}
        mov (8|M0)               r5.0<4>:ub    r14.1<4;1,0>:ub                  {F@2}
        mov (8|M0)               r7.0<4>:ub    r14.3<4;1,0>:ub                  {F@1}
        mov (8|M0)               r33.0<2>:hf   r12.0<4;1,0>:ub                 
        mov (8|M0)               r35.0<2>:hf   r13.0<4;1,0>:ub                 
        mov (8|M0)               r34.0<2>:hf   r10.0<4;1,0>:ub                 
        mov (8|M0)               r32.1<2>:uw   r9.0<2;1,0>:uw                  
        mov (8|M0)               r33.1<2>:uw   r4.0<2;1,0>:uw                   {F@3}
        mov (8|M0)               r35.1<2>:uw   r8.0<2;1,0>:uw                   {F@2}
        mov (8|M0)               r34.1<2>:uw   r6.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r10.0<4>:ub   r14.2<4;1,0>:ub                 
        mov (8|M0)               r9.0<4>:ub    r13.2<4;1,0>:ub                 
        mov (8|M0)               r4.0<2>:hf    r3.0<4;1,0>:ub                   {A@5}
        mov (8|M0)               r8.0<2>:hf    r7.0<4;1,0>:ub                   {I@4}
        mov (8|M0)               r6.0<2>:hf    r5.0<4;1,0>:ub                   {I@3}
        mov (8|M0)               r37.0<2>:hf   r14.0<4;1,0>:ub                 
        mov (8|M0)               r38.0<2>:hf   r10.0<4;1,0>:ub                  {I@2}
        mov (8|M0)               r36.0<2>:hf   r9.0<4;1,0>:ub                   {I@1}
        mov (8|M0)               r36.1<2>:uw   r4.0<2;1,0>:uw                   {A@1}
        mov (8|M0)               r38.1<2>:uw   r8.0<2;1,0>:uw                  
        mov (8|M0)               r37.1<2>:uw   r6.0<2;1,0>:uw                  
        mov (8|M0)               r3.0<1>:f     r207.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r13.0<1>:f    r208.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,A@1}
// DPAS: values 16-31 of the activations.
        dpas.8x8 (8|M0)          r15:f         r15:f             r31:hf            r169.0:hf        {$12}
        mul (8|M0)               acc0.0<1>:f   r91.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,F@2}
        mul (8|M0)               acc1.0<1>:f   -r94.0<1;1,0>:f   r13.0<1;1,0>:f   {Compacted,F@2}
// DPAS: values 0-15 of the rounding errors.
        dpas.8x8 (8|M0)          r15:f         r15:f             r23:hf            r177.0:hf        {$12}
// DPAS: values 16-31 of the rounding errors; then sums = fma(product, d * scale, sums) - dmin * min * total.
        dpas.8x8 (8|M0)          r15:f         r15:f             r31:hf            r185.0:hf        {$12}
        mad (8|M0)               acc2.0<1>:f   r51.0<1;0>:f      acc0.0<1;0>:f     r15.0<1>:f       {Compacted,$12.dst}
        mad (8|M0)               acc3.0<1>:f   r52.0<1;0>:f      acc0.0<1;0>:f     r16.0<1>:f       {Compacted}
        mad (8|M0)               acc4.0<1>:f   r53.0<1;0>:f      acc0.0<1;0>:f     r17.0<1>:f       {Compacted}
        mad (8|M0)               acc5.0<1>:f   r54.0<1;0>:f      acc0.0<1;0>:f     r18.0<1>:f       {Compacted}
        mad (8|M0)               acc6.0<1>:f   r55.0<1;0>:f      acc0.0<1;0>:f     r19.0<1>:f       {Compacted}
        mad (8|M0)               acc7.0<1>:f   r56.0<1;0>:f      acc0.0<1;0>:f     r20.0<1>:f       {Compacted}
        mad (8|M0)               r11.0<1>:f    r57.0<1;0>:f      acc0.0<1;0>:f     r21.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r58.0<1;0>:f      acc0.0<1;0>:f     r22.0<1>:f       {Compacted}
        mad (8|M0)               r51.0<1>:f    acc2.0<1;0>:f     acc1.0<1;0>:f     r193.0<1>:f     
        mad (8|M0)               r52.0<1>:f    acc3.0<1;0>:f     acc1.0<1;0>:f     r194.0<1>:f     
        mad (8|M0)               r53.0<1>:f    acc4.0<1;0>:f     acc1.0<1;0>:f     r195.0<1>:f     
        mad (8|M0)               r54.0<1>:f    acc5.0<1;0>:f     acc1.0<1;0>:f     r196.0<1>:f     
        mad (8|M0)               r55.0<1>:f    acc6.0<1;0>:f     acc1.0<1;0>:f     r197.0<1>:f     
        mad (8|M0)               r56.0<1>:f    acc7.0<1;0>:f     acc1.0<1;0>:f     r198.0<1>:f     
        mad (8|M0)               r57.0<1>:f    r11.0<1;0>:f      acc1.0<1;0>:f     r199.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r58.0<1>:f    acc0.0<1;0>:f     acc1.0<1;0>:f     r200.0<1>:f     
L14944:
        join (8|M0)                          L15112                                
L14960:
        addc (8|M0)              r209.0<1>:ud  r47.0<1;1,0>:ud   0x40:ud              {AccWrEn,Compacted,A@1}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r97.6<0;1,0>:ud   0x7:uw             
        add (8|M0)               r48.0<1>:ud   acc0.0<1;1,0>:ud  r48.0<1;1,0>:ud 
        addc (8|M0)              r210.0<1>:ud  r49.0<1;1,0>:ud   0x40:ud              {AccWrEn,Compacted}
        mov (8|M0)               r47.0<1>:f    r209.0<1;1,0>:f                  {Compacted,I@4}
        add (8|M0)               r50.0<1>:ud   acc0.0<1;1,0>:ud  r50.0<1;1,0>:ud 
        mov (8|M0)               r49.0<1>:f    r210.0<1;1,0>:f                  {Compacted,I@2}
(~f1.1) goto (8|M0)                          L15112                  L15112                
L15056:
(W)     add (1|M0)               r97.6<1>:d    r97.6<0;1,0>:d    1:w              
        mov (8|M0)               r49.0<1>:f    r210.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r47.0<1>:d    r209.0<1;1,0>:d                  {F@3}
// Next sub-block.
(W)     jmpi                                 L3432                                
L15112:
        join (8|M0)                          L15176                                
L15128:
(W)     add (1|M0)               r44.6<1>:d    r44.6<0;1,0>:d    1:w              
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r44.6<0;1,0>:ud   r44.3<0;1,0>:ud  {I@1}
// Next block.
(f1.1)  goto.b (8|M0)                        L15176                  L1752                
L15176:
        join (8|M0)                          L21952                                
L15192:
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r2.0<0;1,0>:d     r44.0<0;1,0>:d  
(~f1.1) cmp (8|M0)    (ge)f1.1   null<1>:ud    r46.0<1;1,0>:ud   r2.2<0;1,0>:ud  
(f1.1)  goto (8|M0)                          L16840                  L16840                
L15240:
        shl (8|M0)               r3.0<1>:d     r46.0<1;1,0>:d    2:w               {Compacted}
        shr (8|M0)               r4.0<1>:ud    r46.0<1;1,0>:ud   30:w              
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r44.2<0;1,0>:ud   0x1:uw             
        addc (8|M0)              r211.0<1>:ud  r3.0<1;1,0>:ud    r1.6<0;1,0>:ud   {AccWrEn,Compacted,I@3}
        add3 (8|M0)              r212.0<1>:ud  acc0.0<1;0>:ud    r4.0<1;0>:ud      r1.7<0>:ud       {I@3}
(W)     mul (1|M0)               acc0.0<1>:ud  r44.0<0;1,0>:ud   r2.4<0;1,0>:uw  
(W)     mach (1|M0)              r6.0<1>:ud    r44.0<0;1,0>:ud   r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r2.5<1>:d     r6.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r2.3<1>:d     r5.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.4<1>:ud    r5.0<0;1,0>:ud    30:w              
        addc (8|M0)              r8.0<1>:ud    r211.0<1;1,0>:ud  r2.3<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r7.0<1>:d     r2.5<0;1,0>:d     r2.4<0;1,0>:d    {I@2}
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r10.1<2>:ud   r9.0<1;0>:ud      r212.0<1;0>:ud    r7.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r8.0<1;1,0>:d                   
// Store y[token * n + row] for one live token of a tile.
        send.ugm (8|M0)          null     r10     r75:1   0x0            0x04000584           {A@1,$13} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.0) goto (8|M0)                          L16840                  L16840                
L15472:
(W)     add (1|M0)               r2.3<1>:d     r44.0<0;1,0>:d    1:w               {Compacted}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r44.2<0;1,0>:d    2:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r211.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$13.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r212.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token of a tile.
        send.ugm (8|M0)          null     r10     r76:1   0x0            0x04000584           {A@1,$14} // wr:2+1, rd:0; store.ugm.d32.a64
(f0.1)  goto (8|M0)                          L16840                  L16840                
L15672:
(W)     add (1|M0)               r2.3<1>:d     r44.0<0;1,0>:d    2:w               {Compacted}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r44.2<0;1,0>:ud   0x3:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r211.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$14.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r212.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token of a tile.
        send.ugm (8|M0)          null     r10     r77:1   0x0            0x04000584           {A@1,$15} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.0) goto (8|M0)                          L16840                  L16840                
L15872:
(W)     add (1|M0)               r2.3<1>:d     r44.0<0;1,0>:d    3:w               {Compacted}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r44.2<0;1,0>:d    4:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r211.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$15.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r212.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token of a tile.
        send.ugm (8|M0)          null     r10     r78:1   0x0            0x04000584           {A@1,$0} // wr:2+1, rd:0; store.ugm.d32.a64
(f1.1)  goto (8|M0)                          L16840                  L16840                
L16072:
(W)     add (1|M0)               r2.3<1>:d     r44.0<0;1,0>:d    4:w               {Compacted}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r44.2<0;1,0>:ud   0x5:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r211.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$0.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r212.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token of a tile.
        send.ugm (8|M0)          null     r10     r79:1   0x0            0x04000584           {A@1,$1} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.0) goto (8|M0)                          L16840                  L16840                
L16272:
(W)     add (1|M0)               r2.3<1>:d     r44.0<0;1,0>:d    5:w               {Compacted}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r44.2<0;1,0>:d    6:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r211.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$1.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r212.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token of a tile.
        send.ugm (8|M0)          null     r10     r80:1   0x0            0x04000584           {A@1,$2} // wr:2+1, rd:0; store.ugm.d32.a64
(f0.1)  goto (8|M0)                          L16840                  L16840                
L16472:
(W)     add (1|M0)               r2.3<1>:d     r44.0<0;1,0>:d    6:w               {Compacted}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r44.2<0;1,0>:ud   0x7:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r211.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$2.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r212.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token of a tile.
        send.ugm (8|M0)          null     r10     r81:1   0x0            0x04000584           {A@1,$4} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.0) goto (8|M0)                          L16840                  L16840                
L16672:
(W)     add (1|M0)               r2.3<1>:d     r44.0<0;1,0>:d    7:w               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r211.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$4.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r212.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token of a tile.
        send.ugm (8|M0)          null     r10     r82:1   0x0            0x04000584           {A@1,$5} // wr:2+1, rd:0; store.ugm.d32.a64
L16840:
        join (8|M0)                          L21952                                
L16856:
(W)     or (1|M0)                r2.3<1>:d     r44.1<0;1,0>:d    8:w              
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r2.0<0;1,0>:d     r44.0<0;1,0>:d  
        add (8|M0)               r213.0<1>:d   r2.3<0;1,0>:d     r45.0<1;1,0>:d   {Compacted,I@2}
(~f1.0) cmp (8|M0)    (ge)f1.0   null<1>:ud    r213.0<1;1,0>:ud  r2.2<0;1,0>:ud   {I@1}
(f1.0)  goto (8|M0)                          L18544                  L18544                
L16928:
        shl (8|M0)               r3.0<1>:d     r213.0<1;1,0>:d   2:w               {Compacted}
        shr (8|M0)               r4.0<1>:ud    r213.0<1;1,0>:ud  30:w              
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r44.2<0;1,0>:ud   0x1:uw             
        addc (8|M0)              r214.0<1>:ud  r3.0<1;1,0>:ud    r1.6<0;1,0>:ud   {AccWrEn,Compacted,I@3}
        add3 (8|M0)              r215.0<1>:ud  acc0.0<1;0>:ud    r4.0<1;0>:ud      r1.7<0>:ud       {I@3}
(W)     mul (1|M0)               acc0.0<1>:ud  r44.0<0;1,0>:ud   r2.4<0;1,0>:uw  
(W)     mach (1|M0)              r6.0<1>:ud    r44.0<0;1,0>:ud   r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r2.5<1>:d     r6.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r2.3<1>:d     r5.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.4<1>:ud    r5.0<0;1,0>:ud    30:w              
        addc (8|M0)              r8.0<1>:ud    r214.0<1;1,0>:ud  r2.3<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r7.0<1>:d     r2.5<0;1,0>:d     r2.4<0;1,0>:d    {I@2}
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.allrd                           ($0,$1,$2,$4,$5,$13,$14,$15)                
        add3 (8|M0)              r10.1<2>:ud   r9.0<1;0>:ud      r215.0<1;0>:ud    r7.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r8.0<1;1,0>:d                   
// Store y[token * n + row] for one live token of a tile.
        send.ugm (8|M0)          null     r10     r67:1   0x0            0x04000584           {A@1,$6} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.1) goto (8|M0)                          L18544                  L18544                
L17176:
(W)     add (1|M0)               r2.3<1>:d     r44.0<0;1,0>:d    1:w               {Compacted}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r44.2<0;1,0>:d    2:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r214.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$6.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r215.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token of a tile.
        send.ugm (8|M0)          null     r10     r68:1   0x0            0x04000584           {A@1,$7} // wr:2+1, rd:0; store.ugm.d32.a64
(f1.0)  goto (8|M0)                          L18544                  L18544                
L17376:
(W)     add (1|M0)               r2.3<1>:d     r44.0<0;1,0>:d    2:w               {Compacted}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r44.2<0;1,0>:ud   0x3:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r214.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$7.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r215.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token of a tile.
        send.ugm (8|M0)          null     r10     r69:1   0x0            0x04000584           {A@1,$8} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.1) goto (8|M0)                          L18544                  L18544                
L17576:
(W)     add (1|M0)               r2.3<1>:d     r44.0<0;1,0>:d    3:w               {Compacted}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r44.2<0;1,0>:d    4:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r214.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$8.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r215.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token of a tile.
        send.ugm (8|M0)          null     r10     r70:1   0x0            0x04000584           {A@1,$9} // wr:2+1, rd:0; store.ugm.d32.a64
(f0.0)  goto (8|M0)                          L18544                  L18544                
L17776:
(W)     add (1|M0)               r2.3<1>:d     r44.0<0;1,0>:d    4:w               {Compacted}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r44.2<0;1,0>:ud   0x5:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r214.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$9.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r215.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token of a tile.
        send.ugm (8|M0)          null     r10     r71:1   0x0            0x04000584           {A@1,$10} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.1) goto (8|M0)                          L18544                  L18544                
L17976:
(W)     add (1|M0)               r2.3<1>:d     r44.0<0;1,0>:d    5:w               {Compacted}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r44.2<0;1,0>:d    6:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r214.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$10.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r215.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token of a tile.
        send.ugm (8|M0)          null     r10     r72:1   0x0            0x04000584           {A@1,$11} // wr:2+1, rd:0; store.ugm.d32.a64
(f1.0)  goto (8|M0)                          L18544                  L18544                
L18176:
(W)     add (1|M0)               r2.3<1>:d     r44.0<0;1,0>:d    6:w               {Compacted}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r44.2<0;1,0>:ud   0x7:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r214.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$11.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r215.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token of a tile.
        send.ugm (8|M0)          null     r10     r73:1   0x0            0x04000584           {A@1,$12} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.1) goto (8|M0)                          L18544                  L18544                
L18376:
(W)     add (1|M0)               r2.3<1>:d     r44.0<0;1,0>:d    7:w               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r214.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$12.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r215.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token of a tile.
        send.ugm (8|M0)          null     r10     r74:1   0x0            0x04000584           {A@1,$3} // wr:2+1, rd:0; store.ugm.d32.a64
L18544:
        join (8|M0)                          L21952                                
L18560:
(W)     or (1|M0)                r2.3<1>:d     r44.1<0;1,0>:d    16:w              
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r2.0<0;1,0>:d     r44.0<0;1,0>:d  
        add (8|M0)               r216.0<1>:d   r2.3<0;1,0>:d     r45.0<1;1,0>:d   {Compacted,I@2}
(~f0.1) cmp (8|M0)    (ge)f0.1   null<1>:ud    r216.0<1;1,0>:ud  r2.2<0;1,0>:ud   {I@1}
(f0.1)  goto (8|M0)                          L20248                  L20248                
L18632:
        shl (8|M0)               r3.0<1>:d     r216.0<1;1,0>:d   2:w               {Compacted}
        shr (8|M0)               r4.0<1>:ud    r216.0<1;1,0>:ud  30:w              
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r44.2<0;1,0>:ud   0x1:uw             
        addc (8|M0)              r217.0<1>:ud  r3.0<1;1,0>:ud    r1.6<0;1,0>:ud   {AccWrEn,Compacted,I@3}
        add3 (8|M0)              r218.0<1>:ud  acc0.0<1;0>:ud    r4.0<1;0>:ud      r1.7<0>:ud       {I@3}
(W)     mul (1|M0)               acc0.0<1>:ud  r44.0<0;1,0>:ud   r2.4<0;1,0>:uw  
(W)     mach (1|M0)              r6.0<1>:ud    r44.0<0;1,0>:ud   r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r2.5<1>:d     r6.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r2.3<1>:d     r5.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.4<1>:ud    r5.0<0;1,0>:ud    30:w              
        addc (8|M0)              r8.0<1>:ud    r217.0<1;1,0>:ud  r2.3<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r7.0<1>:d     r2.5<0;1,0>:d     r2.4<0;1,0>:d    {I@2}
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.allrd                           null                            
        add3 (8|M0)              r10.1<2>:ud   r9.0<1;0>:ud      r218.0<1;0>:ud    r7.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r8.0<1;1,0>:d                   
// Store y[token * n + row] for one live token of a tile.
        send.ugm (8|M0)          null     r10     r59:1   0x0            0x04000584           {A@1,$13} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.0) goto (8|M0)                          L20248                  L20248                
L18880:
(W)     add (1|M0)               r2.3<1>:d     r44.0<0;1,0>:d    1:w               {Compacted}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r44.2<0;1,0>:d    2:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r217.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$13.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r218.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token of a tile.
        send.ugm (8|M0)          null     r10     r60:1   0x0            0x04000584           {A@1,$14} // wr:2+1, rd:0; store.ugm.d32.a64
(f1.1)  goto (8|M0)                          L20248                  L20248                
L19080:
(W)     add (1|M0)               r2.3<1>:d     r44.0<0;1,0>:d    2:w               {Compacted}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r44.2<0;1,0>:ud   0x3:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r217.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$14.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r218.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token of a tile.
        send.ugm (8|M0)          null     r10     r61:1   0x0            0x04000584           {A@1,$15} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.0) goto (8|M0)                          L20248                  L20248                
L19280:
(W)     add (1|M0)               r2.3<1>:d     r44.0<0;1,0>:d    3:w               {Compacted}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r44.2<0;1,0>:d    4:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r217.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$15.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r218.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token of a tile.
        send.ugm (8|M0)          null     r10     r62:1   0x0            0x04000584           {A@1,$0} // wr:2+1, rd:0; store.ugm.d32.a64
(f0.1)  goto (8|M0)                          L20248                  L20248                
L19480:
(W)     add (1|M0)               r2.3<1>:d     r44.0<0;1,0>:d    4:w               {Compacted}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r44.2<0;1,0>:ud   0x5:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r217.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$0.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r218.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token of a tile.
        send.ugm (8|M0)          null     r10     r63:1   0x0            0x04000584           {A@1,$1} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.0) goto (8|M0)                          L20248                  L20248                
L19680:
(W)     add (1|M0)               r2.3<1>:d     r44.0<0;1,0>:d    5:w               {Compacted}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r44.2<0;1,0>:d    6:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r217.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$1.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r218.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token of a tile.
        send.ugm (8|M0)          null     r10     r64:1   0x0            0x04000584           {A@1,$2} // wr:2+1, rd:0; store.ugm.d32.a64
(f1.1)  goto (8|M0)                          L20248                  L20248                
L19880:
(W)     add (1|M0)               r2.3<1>:d     r44.0<0;1,0>:d    6:w               {Compacted}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r44.2<0;1,0>:ud   0x7:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r217.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$2.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r218.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token of a tile.
        send.ugm (8|M0)          null     r10     r65:1   0x0            0x04000584           {A@1,$4} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.0) goto (8|M0)                          L20248                  L20248                
L20080:
(W)     add (1|M0)               r2.3<1>:d     r44.0<0;1,0>:d    7:w               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r217.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$4.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r218.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token of a tile.
        send.ugm (8|M0)          null     r10     r66:1   0x0            0x04000584           {A@1,$5} // wr:2+1, rd:0; store.ugm.d32.a64
L20248:
        join (8|M0)                          L21952                                
L20264:
(W)     or (1|M0)                r2.3<1>:d     r44.1<0;1,0>:d    24:w              
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r2.0<0;1,0>:d     r44.0<0;1,0>:d  
        add (8|M0)               r219.0<1>:d   r2.3<0;1,0>:d     r45.0<1;1,0>:d   {Compacted,I@2}
(~f0.0) cmp (8|M0)    (ge)f0.0   null<1>:ud    r219.0<1;1,0>:ud  r2.2<0;1,0>:ud   {I@1}
(f0.0)  goto (8|M0)                          L21952                  L21952                
L20336:
        shl (8|M0)               r3.0<1>:d     r219.0<1;1,0>:d   2:w               {Compacted}
        shr (8|M0)               r4.0<1>:ud    r219.0<1;1,0>:ud  30:w              
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r44.2<0;1,0>:ud   0x1:uw             
        addc (8|M0)              r220.0<1>:ud  r3.0<1;1,0>:ud    r1.6<0;1,0>:ud   {AccWrEn,Compacted,I@3}
        add3 (8|M0)              r221.0<1>:ud  acc0.0<1;0>:ud    r4.0<1;0>:ud      r1.7<0>:ud       {I@3}
(W)     mul (1|M0)               acc0.0<1>:ud  r44.0<0;1,0>:ud   r2.4<0;1,0>:uw  
(W)     mach (1|M0)              r6.0<1>:ud    r44.0<0;1,0>:ud   r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r2.5<1>:d     r6.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r2.3<1>:d     r5.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.4<1>:ud    r5.0<0;1,0>:ud    30:w              
        addc (8|M0)              r8.0<1>:ud    r220.0<1;1,0>:ud  r2.3<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r7.0<1>:d     r2.5<0;1,0>:d     r2.4<0;1,0>:d    {I@2}
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.allrd                           null                            
        add3 (8|M0)              r10.1<2>:ud   r9.0<1;0>:ud      r221.0<1;0>:ud    r7.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r8.0<1;1,0>:d                   
// Store y[token * n + row] for one live token of a tile.
        send.ugm (8|M0)          null     r10     r51:1   0x0            0x04000584           {A@1,$6} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.1) goto (8|M0)                          L21952                  L21952                
L20584:
(W)     add (1|M0)               r2.3<1>:d     r44.0<0;1,0>:d    1:w               {Compacted}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r44.2<0;1,0>:d    2:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r220.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$6.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r221.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token of a tile.
        send.ugm (8|M0)          null     r10     r52:1   0x0            0x04000584           {A@1,$7} // wr:2+1, rd:0; store.ugm.d32.a64
(f0.0)  goto (8|M0)                          L21952                  L21952                
L20784:
(W)     add (1|M0)               r2.3<1>:d     r44.0<0;1,0>:d    2:w               {Compacted}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r44.2<0;1,0>:ud   0x3:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r220.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$7.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r221.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token of a tile.
        send.ugm (8|M0)          null     r10     r53:1   0x0            0x04000584           {A@1,$8} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.1) goto (8|M0)                          L21952                  L21952                
L20984:
(W)     add (1|M0)               r2.3<1>:d     r44.0<0;1,0>:d    3:w               {Compacted}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r44.2<0;1,0>:d    4:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r220.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$8.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r221.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token of a tile.
        send.ugm (8|M0)          null     r10     r54:1   0x0            0x04000584           {A@1,$9} // wr:2+1, rd:0; store.ugm.d32.a64
(f1.0)  goto (8|M0)                          L21952                  L21952                
L21184:
(W)     add (1|M0)               r2.3<1>:d     r44.0<0;1,0>:d    4:w               {Compacted}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r44.2<0;1,0>:ud   0x5:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r220.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$9.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r221.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token of a tile.
        send.ugm (8|M0)          null     r10     r55:1   0x0            0x04000584           {A@1,$10} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.1) goto (8|M0)                          L21952                  L21952                
L21384:
(W)     add (1|M0)               r2.3<1>:d     r44.0<0;1,0>:d    5:w               {Compacted}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r44.2<0;1,0>:d    6:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r220.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$10.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r221.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token of a tile.
        send.ugm (8|M0)          null     r10     r56:1   0x0            0x04000584           {A@1,$11} // wr:2+1, rd:0; store.ugm.d32.a64
(f0.0)  goto (8|M0)                          L21952                  L21952                
L21584:
(W)     add (1|M0)               r2.3<1>:d     r44.0<0;1,0>:d    6:w               {Compacted}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r44.2<0;1,0>:ud   0x7:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r220.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$11.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r221.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token of a tile.
        send.ugm (8|M0)          null     r10     r57:1   0x0            0x04000584           {A@1,$12} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.1) goto (8|M0)                          L21952                  L21952                
L21784:
(W)     add (1|M0)               r2.3<1>:d     r44.0<0;1,0>:d    7:w               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r220.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$12.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r221.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token of a tile.
        send.ugm (8|M0)          null     r10     r58:1   0x0            0x04000584           {A@1,$13} // wr:2+1, rd:0; store.ugm.d32.a64
L21952:
        join (8|M0)                          L21968                                
L21968:
(W)     mov (8|M0)               r255.0<1>:f   r43.0<1;1,0>:f                   {Compacted}
// End of thread.
(W)     send.gtwy (1|M0)         null     r255    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L21992:
(W)     mov (16|M0)              null<1>:ud    0x40EAC200:ud                             
(W)     mov (16|M0)              null<1>:ud    0x9765973C:ud                             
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
