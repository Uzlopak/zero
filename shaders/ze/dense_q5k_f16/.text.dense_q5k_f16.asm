// dense_q5k_f16(words, low, weights, y, m, k, n): a batch's Q5_K projection on the matrix engine with FP16
// activations (words) and their FP16 rounding errors (low), y[token * n + row]. Subgroup of 8 = 8 tokens x 32 rows
// (four column tiles, lane = row); 256 registers per thread. Baseline ../dense_q5k_f16.cl.
L0:
(W)     mov (8|M0)               r255.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r255.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r255.2<1>:ud  r255.2<0;1,0>:ud  0x0:ud              {I@1}
// Prologue block read: local ids, the arguments and work-group sizes.
(W)     send.dc0 (8|M0)          r2       r255    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r44.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     shl (1|M0)               r2.3<1>:d     r44.6<0;1,0>:d    8:w               {A@1}
(W)     shl (1|M0)               r2.4<1>:d     r44.8<0;1,0>:ub   5:w              
(W)     shl (1|M0)               r77.0<1>:d    r44.1<0;1,0>:d    3:w               {Compacted}
(W)     add (1|M0)               r77.1<1>:d    r2.3<0;1,0>:d     r2.4<0;1,0>:d    {I@2}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r77.1<0;1,0>:ud   r2.2<0;1,0>:ud   {I@1}
(W&f0.0) cmp (8|M0)   (lt)f0.0   null<1>:ud    r77.0<0;1,0>:ud   r2.0<0;1,0>:ud  
// A token tile past m or a column tile past n stops.
(~f0.0) goto (8|M0)                          L23832                  L23832                
L216:
(W)     shr (1|M0)               r77.3<1>:ud   r2.1<0;1,0>:ud    8:w              
        mov (8|M0)               r3.0<1>:w     0x76543210:v                              
(W)     add (1|M0)               r77.2<1>:d    r2.0<0;1,0>:d     -r77.0<0;1,0>:d  {Compacted}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r77.3<0;1,0>:d    0:w               {I@3}
        mov (8|M0)               r78.0<1>:d    r3.0<1;1,0>:w                    {I@3}
        or (8|M0)                r79.0<1>:d    r77.1<0;1,0>:d    r78.0<1;1,0>:d   {Compacted,I@1}
(~f0.0) goto (8|M0)                          L712                  L712                
L312:
        mov (8|M0)               r80.0<1>:ud   0x0:ud                             
        mov (8|M0)               r81.0<1>:ud   0x0:ud                             
        mov (8|M0)               r82.0<1>:ud   0x0:ud                             
        mov (8|M0)               r83.0<1>:ud   0x0:ud                             
        mov (8|M0)               r84.0<1>:ud   0x0:ud                             
        mov (8|M0)               r85.0<1>:ud   0x0:ud                             
        mov (8|M0)               r86.0<1>:ud   0x0:ud                             
        mov (8|M0)               r87.0<1>:ud   0x0:ud                             
        mov (8|M0)               r88.0<1>:ud   0x0:ud                             
        mov (8|M0)               r89.0<1>:ud   0x0:ud                             
        mov (8|M0)               r90.0<1>:ud   0x0:ud                             
        mov (8|M0)               r91.0<1>:ud   0x0:ud                             
        mov (8|M0)               r92.0<1>:ud   0x0:ud                             
        mov (8|M0)               r93.0<1>:ud   0x0:ud                             
        mov (8|M0)               r94.0<1>:ud   0x0:ud                             
        mov (8|M0)               r95.0<1>:ud   0x0:ud                             
        mov (8|M0)               r96.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r97.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r98.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r99.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r100.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r101.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r102.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r103.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r104.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r105.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r106.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r107.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r108.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r109.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r110.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r111.0<1>:f   0.0:f                               {Compacted}
        goto (8|M0)                          L712                  L17056                
L712:
        join (8|M0)                          L17056                                
L728:
(W)     mul (1|M0)               r3.1<1>:d     r77.3<0;1,0>:d    176:w              
(W)     or (1|M0)                r3.2<1>:d     r77.1<0;1,0>:d    8:w              
(W)     sel (1|M0)    (lt)f0.0   r2.3<1>:ud    r77.2<0;1,0>:ud   0x8:uw             
(W)     shr (1|M0)               r2.4<1>:ud    r2.1<0;1,0>:ud    1:w              
        add (8|M0)               r112.0<1>:d   r78.0<1;1,0>:d    8:w               {Compacted}
        mul (8|M0)               acc0.0<1>:ud  r79.0<1;1,0>:ud   r3.2<0;1,0>:uw   {I@5}
        add (8|M0)               r6.0<1>:d     r3.2<0;1,0>:d     r78.0<1;1,0>:d   {Compacted,I@5}
(W)     add3 (1|M0)              r3.0<1>:d     r77.0<0;0>:d      r2.3<0;0>:d       -1:w               {I@5}
        mach (8|M0)              r5.0<1>:ud    r79.0<1;1,0>:ud   r3.1<0;1,0>:ud   {AccWrEn,Compacted}
(W)     or (1|M0)                r2.3<1>:d     r77.1<0;1,0>:d    16:w              
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r3.2<0;1,0>:ud    r2.2<0;1,0>:ud  
(W)     or (1|M0)                r3.2<1>:d     r77.1<0;1,0>:d    24:w              
(W)     mov (1|M0)               r77.4<1>:f    r1.4<0;1,0>:f                   
        mov (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mul (8|M0)               acc0.0<1>:ud  r6.0<1;1,0>:ud    r3.2<0;1,0>:uw   {I@7}
        add (8|M0)               r9.0<1>:d     r2.3<0;1,0>:d     r78.0<1;1,0>:d   {Compacted,I@5}
        mov (8|M0)               r114.0<1>:f   r5.0<1;1,0>:f                    {Compacted}
        mach (8|M0)              r8.0<1>:ud    r6.0<1;1,0>:ud    r3.1<0;1,0>:ud   {AccWrEn,Compacted}
        add (8|M0)               r6.0<1>:d     r3.2<0;1,0>:d     r78.0<1;1,0>:d   {Compacted,I@5}
        mov (8|M0)               r113.0<1>:f   r4.0<1;1,0>:f                    {Compacted,I@5}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r2.3<1>:ud    r77.0<0;1,0>:ud   r3.0<0;1,0>:ud  
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mul (8|M0)               acc0.0<1>:ud  r9.0<1;1,0>:ud    r3.2<0;1,0>:uw   {I@6}
        mov (8|M0)               r116.0<1>:f   r8.0<1;1,0>:f                    {Compacted,I@6}
(W)     mov (1|M0)               r77.5<1>:f    r1.5<0;1,0>:f                   
        mach (8|M0)              r5.0<1>:ud    r9.0<1;1,0>:ud    r3.1<0;1,0>:ud   {AccWrEn,Compacted,F@4}
        mov (8|M0)               r115.0<1>:f   r7.0<1;1,0>:f                    {Compacted,I@3}
(W)     add (1|M0)               r9.0<1>:d     r77.0<0;1,0>:d    2:w               {Compacted}
(W)     mov (1|M0)               r77.6<1>:d    r1.0<0;1,0>:d                   
(W)     mov (1|M0)               r77.7<1>:d    r1.1<0;1,0>:d                   
        mov (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,F@4}
        mul (8|M0)               acc0.0<1>:ud  r6.0<1;1,0>:ud    r3.2<0;1,0>:uw  
        mov (8|M0)               r118.0<1>:f   r5.0<1;1,0>:f                    {Compacted,I@6}
(W)     mov (1|M0)               r121.1<1>:d   r1.2<0;1,0>:d                   
        mach (8|M0)              r8.0<1>:ud    r6.0<1;1,0>:ud    r3.1<0;1,0>:ud   {AccWrEn,Compacted,F@4}
        mov (8|M0)               r117.0<1>:f   r4.0<1;1,0>:f                    {Compacted,I@4}
(W)     add (1|M0)               r4.0<1>:d     r77.0<0;1,0>:d    1:w               {Compacted,F@1}
(W)     add (1|M0)               r6.0<1>:d     r77.0<0;1,0>:d    3:w               {Compacted}
(W)     sel (1|M0)    (lt)f0.0   r3.1<1>:ud    r9.0<0;1,0>:ud    r3.0<0;1,0>:ud  
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r2.3<0;1,0>:d     r2.8<0;1,0>:uw  
(W)     sel (1|M0)    (lt)f0.0   r5.0<1>:ud    r4.0<0;1,0>:ud    r3.0<0;1,0>:ud   {I@5}
        mov (8|M0)               r120.0<1>:f   r8.0<1;1,0>:f                    {Compacted}
(W)     mach (1|M0)              r121.0<1>:d   r2.3<0;1,0>:d     r2.4<0;1,0>:d   
        mov (8|M0)               r119.0<1>:f   r7.0<1;1,0>:f                    {Compacted,I@4}
(W)     add (1|M0)               r2.3<1>:d     r77.0<0;1,0>:d    4:w               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r2.8<0;1,0>:uw   {Compacted,I@3}
(W)     sel (1|M0)    (lt)f0.0   r7.0<1>:ud    r6.0<0;1,0>:ud    r3.0<0;1,0>:ud   {F@1}
(W)     mov (1|M0)               r121.2<1>:d   r1.3<0;1,0>:d                   
(W)     mach (1|M0)              r122.0<1>:d   r5.0<0;1,0>:d     r2.4<0;1,0>:d    {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r3.1<0;1,0>:d     r2.8<0;1,0>:uw  
(W)     add (1|M0)               r5.0<1>:d     r77.0<0;1,0>:d    5:w               {Compacted}
(W)     sel (1|M0)    (lt)f0.0   r4.0<1>:ud    r2.3<0;1,0>:ud    r3.0<0;1,0>:ud   {I@7}
(W)     mach (1|M0)              r123.0<1>:d   r3.1<0;1,0>:d     r2.4<0;1,0>:d   
(W)     mul (1|M0)               acc0.0<1>:d   r7.0<0;1,0>:d     r2.8<0;1,0>:uw   {Compacted,I@7}
(W)     add (1|M0)               r3.1<1>:d     r77.0<0;1,0>:d    6:w               {Compacted}
(W)     sel (1|M0)    (lt)f0.0   r8.0<1>:ud    r5.0<0;1,0>:ud    r3.0<0;1,0>:ud   {I@5}
(W)     mach (1|M0)              r124.0<1>:d   r7.0<0;1,0>:d     r2.4<0;1,0>:d    {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r4.0<0;1,0>:d     r2.8<0;1,0>:uw   {Compacted,I@6}
(W)     add (1|M0)               r7.0<1>:d     r77.0<0;1,0>:d    7:w               {Compacted}
(W)     sel (1|M0)    (lt)f0.0   r6.0<1>:ud    r3.1<0;1,0>:ud    r3.0<0;1,0>:ud   {I@5}
(W)     mach (1|M0)              r125.0<1>:d   r4.0<0;1,0>:d     r2.4<0;1,0>:d    {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r8.0<0;1,0>:d     r2.8<0;1,0>:uw   {Compacted,I@6}
        mov (8|M0)               r136.0<1>:f   r135.0<0;1,0>:f                  {Compacted}
(W)     sel (1|M0)    (lt)f0.0   r2.3<1>:ud    r7.0<0;1,0>:ud    r3.0<0;1,0>:ud   {I@4}
(W)     mach (1|M0)              r126.0<1>:d   r8.0<0;1,0>:d     r2.4<0;1,0>:d    {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r6.0<0;1,0>:d     r2.8<0;1,0>:uw   {Compacted,I@5}
        mov (8|M0)               r137.0<1>:d   r135.1<0;1,0>:d                 
        mov (8|M0)               r138.0<1>:d   r135.2<0;1,0>:d                 
(W)     mach (1|M0)              r127.0<1>:d   r6.0<0;1,0>:d     r2.4<0;1,0>:d    {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r2.3<0;1,0>:d     r2.8<0;1,0>:uw   {I@6}
        mov (8|M0)               r139.0<1>:d   r135.3<0;1,0>:d                 
        mov (8|M0)               r141.0<1>:f   r140.0<0;1,0>:f                  {Compacted}
        mov (8|M0)               r142.0<1>:d   r140.1<0;1,0>:d                 
        mov (8|M0)               r143.0<1>:d   r140.2<0;1,0>:d                 
        mov (8|M0)               r144.0<1>:d   r140.3<0;1,0>:d                 
        mov (8|M0)               r146.0<1>:f   r145.0<0;1,0>:f                  {Compacted}
        mov (8|M0)               r147.0<1>:d   r145.1<0;1,0>:d                 
        mov (8|M0)               r148.0<1>:d   r145.2<0;1,0>:d                 
        mov (8|M0)               r149.0<1>:d   r145.3<0;1,0>:d                 
        mov (8|M0)               r80.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r81.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r82.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r83.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r84.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r85.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r86.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r87.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r88.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r89.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r90.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r91.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r92.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r93.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r94.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r95.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r96.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r97.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r98.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r99.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r100.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r101.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r102.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r103.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r150.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r151.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r152.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r153.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r154.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r155.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r156.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r157.0<1>:f   0.0:f                               {Compacted}
(W)     mov (1|M0)               r121.3<1>:d   0:w                              
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r3.2<0;1,0>:ud    r2.2<0;1,0>:ud  
(W)     mach (1|M0)              r128.0<1>:d   r2.3<0;1,0>:d     r2.4<0;1,0>:d   
// Loop over the k / 256 blocks: per column tile its block header, then the 8 sub-blocks.
L2008:
(W)     mul (1|M0)               r2.3<1>:d     r121.3<0;1,0>:d   176:w               {Compacted,I@3}
(W)     addc (1|M0)              r158.0<1>:ud  r77.4<0;1,0>:ud   r2.3<0;1,0>:ud   {AccWrEn,I@1}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r159.0<1>:ud  r158.0<0;1,0>:ud  r113.0<1;1,0>:ud {AccWrEn,Compacted,I@2}
(W)     add (1|M0)               r121.4<1>:ud  r3.0<0;1,0>:ud    r77.5<0;1,0>:ud  {I@2}
        mov (8|M0)               r4.0<2>:d     r159.0<1;1,0>:d                  {I@2}
        add3 (8|M0)              r160.0<1>:ud  acc0.0<1;0>:ud    r121.4<0;0>:ud    r114.0<1>:ud     {I@2}
        addc (8|M0)              r7.0<1>:ud    r159.0<1;1,0>:ud  0x2:ud              {AccWrEn,Compacted}
        mov (8|M0)               r4.1<2>:d     r160.0<1;1,0>:d                  {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r3.0<1>:ud    r159.0<1;1,0>:ud  0x4:ud              {AccWrEn,Compacted}
// Load the tile's d (half).
        send.ugm (8|M0)          r6       r4      null:0  0x0            0x04100B80           {A@3,$1} // wr:2+0, rd:1; load.ugm.d16u32.a64
        add (8|M0)               r10.1<2>:ud   r8.0<1;1,0>:ud    r160.0<1;1,0>:ud {Compacted,I@2}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
        add (8|M0)               r14.1<2>:ud   r12.0<1;1,0>:ud   r160.0<1;1,0>:ud {Compacted,I@2}
        mov (8|M0)               r14.0<2>:d    r3.0<1;1,0>:d                   
// Load the tile's dmin (half).
        send.ugm (8|M0)          r9       r10     null:0  0x0            0x04100B80           {A@3,$2} // wr:2+0, rd:1; load.ugm.d16u32.a64
// Load the tile's 12 bytes of 6-bit scales and mins.
        send.ugm (8|M0)          r163     r14     null:0  0x0            0x04302580           {A@1,$3} // wr:2+0, rd:3; load.ugm.d32x3.a64
        mov (8|M0)               r161.0<1>:uw  r6.0<2;1,0>:uw                   {$1.dst}
        mov (8|M0)               r162.0<1>:uw  r9.0<2;1,0>:uw                   {$2.dst}
(~f1.0) goto (8|M0)                          L2560                  L2560                
L2288:
        addc (8|M0)              r3.0<1>:ud    r158.0<0;1,0>:ud  r115.0<1;1,0>:ud {AccWrEn,Compacted}
        add3 (8|M0)              r4.0<1>:ud    acc0.0<1;0>:ud    r121.4<0;0>:ud    r116.0<1>:ud    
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
        mov (8|M0)               r131.0<1>:f   r15.0<1;1,0>:hf                  {I@1}
        mov (8|M0)               r6.0<1>:uw    r12.0<2;1,0>:uw                  {$5.dst}
        mov (8|M0)               r134.0<1>:f   r6.0<1;1,0>:hf                   {I@1}
        mov (8|M0)               r146.0<1>:f   r18.0<1;1,0>:f                   {Compacted,$6.dst}
        mov (8|M0)               r147.0<1>:f   r19.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r148.0<1>:f   r20.0<1;1,0>:f                   {Compacted}
L2560:
        join (8|M0)                          L17056                                
L2576:
(~f0.1) goto (8|M0)                          L2864                  L2864                
L2592:
        addc (8|M0)              r3.0<1>:ud    r158.0<0;1,0>:ud  r117.0<1;1,0>:ud {AccWrEn,Compacted}
        add3 (8|M0)              r4.0<1>:ud    acc0.0<1;0>:ud    r121.4<0;0>:ud    r118.0<1>:ud    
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
        mov (8|M0)               r130.0<1>:f   r15.0<1;1,0>:hf                  {I@1}
        mov (8|M0)               r6.0<1>:uw    r12.0<2;1,0>:uw                  {$8.dst}
        mov (8|M0)               r133.0<1>:f   r6.0<1;1,0>:hf                   {I@1}
        mov (8|M0)               r141.0<1>:f   r18.0<1;1,0>:f                   {Compacted,$9.dst}
        mov (8|M0)               r142.0<1>:f   r19.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r143.0<1>:f   r20.0<1;1,0>:f                   {Compacted}
L2864:
        join (8|M0)                          L17056                                
L2880:
(~f0.0) goto (8|M0)                          L3168                  L3168                
L2896:
        addc (8|M0)              r3.0<1>:ud    r158.0<0;1,0>:ud  r119.0<1;1,0>:ud {AccWrEn,Compacted}
        add3 (8|M0)              r4.0<1>:ud    acc0.0<1;0>:ud    r121.4<0;0>:ud    r120.0<1>:ud    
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
        mov (8|M0)               r129.0<1>:f   r15.0<1;1,0>:hf                  {I@1}
        mov (8|M0)               r6.0<1>:uw    r12.0<2;1,0>:uw                  {$11.dst}
        mov (8|M0)               r132.0<1>:f   r6.0<1;1,0>:hf                   {I@1}
        mov (8|M0)               r136.0<1>:f   r18.0<1;1,0>:f                   {Compacted,$12.dst}
        mov (8|M0)               r137.0<1>:f   r19.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r138.0<1>:f   r20.0<1;1,0>:f                   {Compacted}
L3168:
        join (8|M0)                          L17056                                
L3184:
        addc (8|M0)              r166.0<1>:ud  r159.0<1;1,0>:ud  0x30:ud              {AccWrEn,Compacted}
(W)     shl (1|M0)               r121.5<1>:d   r121.3<0;1,0>:d   7:w              
        mov (8|M0)               r188.0<1>:f   r162.0<1;1,0>:hf                
        mov (8|M0)               r189.0<1>:f   r148.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r190.0<1>:f   r146.0<1;1,0>:f                  {Compacted}
        add (8|M0)               r167.0<1>:ud  acc0.0<1;1,0>:ud  r160.0<1;1,0>:ud
        addc (8|M0)              r3.0<1>:ud    r159.0<1;1,0>:ud  0x10:ud              {AccWrEn,Compacted}
        mov (8|M0)               r191.0<1>:f   r147.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r192.0<1>:f   r143.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r193.0<1>:f   r141.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r194.0<1>:f   r142.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r5.0<1>:ud    r158.0<0;1,0>:ud  r115.0<1;1,0>:ud {AccWrEn,Compacted}
        mov (8|M0)               r195.0<1>:f   r138.0<1;1,0>:f                  {Compacted,F@7}
        mov (8|M0)               r196.0<1>:f   r136.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r197.0<1>:f   r137.0<1;1,0>:f                  {Compacted}
        add (8|M0)               r6.1<2>:ud    r4.0<1;1,0>:ud    r160.0<1;1,0>:ud {Compacted,I@2}
        add3 (8|M0)              r8.0<1>:ud    acc0.0<1;0>:ud    r121.4<0;0>:ud    r116.0<1>:ud    
        addc (8|M0)              r168.0<1>:ud  r5.0<1;1,0>:ud    0x30:ud              {AccWrEn,Compacted,I@3}
        mov (8|M0)               r6.0<2>:d     r3.0<1;1,0>:d                   
        mov (8|M0)               r198.0<1>:f   r161.0<1;1,0>:hf                
(W)     mov (1|M0)               r121.6<1>:f   0xF0F0F0F:f                              
(W)     mov (1|M0)               r121.7<1>:d   15:w                              
        add (8|M0)               r169.0<1>:ud  acc0.0<1;1,0>:ud  r8.0<1;1,0>:ud   {I@4}
        addc (8|M0)              r9.0<1>:ud    r5.0<1;1,0>:ud    0x10:ud              {AccWrEn,Compacted}
// Load column tile 0's 32 bytes of fifth bits (kept for the block).
        send.ugm (8|M0)          r180     r6      null:0  0x0            0x04804580           {A@4,$13} // wr:2+0, rd:8; load.ugm.d32x8.a64
(W)     mov (1|M0)               r122.1<1>:d   0:w                              
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r11.0<1>:ud   r158.0<0;1,0>:ud  r117.0<1;1,0>:ud {AccWrEn,Compacted}
        add (8|M0)               r170.1<2>:ud  r10.0<1;1,0>:ud   r8.0<1;1,0>:ud   {Compacted,I@2}
        add3 (8|M0)              r12.0<1>:ud   acc0.0<1;0>:ud    r121.4<0;0>:ud    r118.0<1>:ud    
        addc (8|M0)              r172.0<1>:ud  r11.0<1;1,0>:ud   0x30:ud              {AccWrEn,Compacted,I@3}
        mov (8|M0)               r170.0<2>:d   r9.0<1;1,0>:d                   
        add (8|M0)               r173.0<1>:ud  acc0.0<1;1,0>:ud  r12.0<1;1,0>:ud  {I@3}
        addc (8|M0)              r3.0<1>:ud    r11.0<1;1,0>:ud   0x10:ud              {AccWrEn,Compacted}
        mov (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r5.0<1>:ud    r158.0<0;1,0>:ud  r119.0<1;1,0>:ud {AccWrEn,Compacted}
        add (8|M0)               r174.1<2>:ud  r4.0<1;1,0>:ud    r12.0<1;1,0>:ud  {Compacted,I@2}
        add3 (8|M0)              r13.0<1>:ud   acc0.0<1;0>:ud    r121.4<0;0>:ud    r120.0<1>:ud    
        addc (8|M0)              r176.0<1>:ud  r5.0<1;1,0>:ud    0x30:ud              {AccWrEn,Compacted,I@3}
        mov (8|M0)               r174.0<2>:d   r3.0<1;1,0>:d                   
        add (8|M0)               r177.0<1>:ud  acc0.0<1;1,0>:ud  r13.0<1;1,0>:ud  {I@3}
        addc (8|M0)              r8.0<1>:ud    r5.0<1;1,0>:ud    0x10:ud              {AccWrEn,Compacted}
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M0)               r178.1<2>:ud  r9.0<1;1,0>:ud    r13.0<1;1,0>:ud  {Compacted,I@1}
        mov (8|M0)               r178.0<2>:d   r8.0<1;1,0>:d                   
// Loop over the 8 sub-blocks j: 8 tokens' activations and errors, then each tile's 32 values.
L3696:
(W)     shl (1|M0)               r2.3<1>:d     r122.1<0;1,0>:d   4:w              
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r122.1<0;1,0>:ud  0x4:uw             
(W)     shl (1|M0)               r122.2<1>:d   r122.1<0;1,0>:d   3:w              
(W)     or (1|M0)                r2.4<1>:d     r121.5<0;1,0>:d   r2.3<0;1,0>:d    {I@3}
(W)     and (1|M0)               r122.4<1>:d   r2.3<0;1,0>:d     96:w              
(W)     add (1|M0)               r122.3<1>:d   r122.2<0;1,0>:d   -32:w               {I@3}
        add3 (8|M0)              r3.0<1>:d     r121.0<0;0>:d     r2.4<0;0>:d       r78.0<1>:d       {I@3}
        add3 (8|M0)              r10.0<1>:d    r121.0<0;0>:d     r2.4<0;0>:d       r112.0<1>:d     
        shl (8|M0)               r4.0<1>:d     r3.0<1;1,0>:d     2:w               {Compacted,I@2}
        shl (8|M0)               r11.0<1>:d    r10.0<1;1,0>:d    2:w               {Compacted,I@2}
        shr (8|M0)               r5.0<1>:ud    r3.0<1;1,0>:ud    30:w              
        shr (8|M0)               r12.0<1>:ud   r10.0<1;1,0>:ud   30:w              
        add3 (8|M0)              r10.0<1>:d    r122.0<0;0>:d     r2.4<0;0>:d       r78.0<1>:d      
        sync.nop                             null                             {Compacted,$13.src}
        addc (8|M0)              r6.0<1>:ud    r4.0<1;1,0>:ud    r77.6<0;1,0>:ud  {AccWrEn,Compacted,I@5}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r13.0<1>:ud   r11.0<1;1,0>:ud   r77.6<0;1,0>:ud  {AccWrEn,Compacted,I@6}
        add3 (8|M0)              r8.1<2>:ud    r7.0<1;0>:ud      r5.0<1;0>:ud      r77.7<0>:ud      {I@2}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$3.src}
        addc (8|M0)              r3.0<1>:ud    r4.0<1;1,0>:ud    r121.1<0;1,0>:ud {AccWrEn,Compacted}
        mov (8|M0)               r8.0<2>:d     r6.0<1;1,0>:d                   
        shr (8|M0)               r4.0<1>:ud    r10.0<1;1,0>:ud   30:w              
        add3 (8|M0)              r16.1<2>:ud   r14.0<1;0>:ud     r12.0<1;0>:ud     r77.7<0>:ud      {I@4}
        mov (8|M0)               r15.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r16.0<2>:d    r13.0<1;1,0>:d                  
        addc (8|M0)              r6.0<1>:ud    r11.0<1;1,0>:ud   r121.1<0;1,0>:ud {AccWrEn,Compacted}
        shl (8|M0)               r13.0<1>:d    r10.0<1;1,0>:d    2:w               {Compacted}
// Load one dword (two FP16 values) of a token's activations or rounding errors.
        send.ugm (8|M0)          r45      r8      null:0  0x0            0x04100580           {A@7,$14} // wr:2+0, rd:1; load.ugm.d32.a64
        add3 (8|M0)              r18.1<2>:ud   r15.0<1;0>:ud     r5.0<1;0>:ud      r121.2<0>:ud     {I@4}
        mov (8|M0)               r18.0<2>:d    r3.0<1;1,0>:d                   
        add3 (8|M0)              r3.0<1>:d     r122.0<0;0>:d     r2.4<0;0>:d       r112.0<1>:d     
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r14.0<1>:ud   r13.0<1;1,0>:ud   r77.6<0;1,0>:ud  {AccWrEn,Compacted,I@5}
// Load one dword (two FP16 values) of a token's activations or rounding errors.
        send.ugm (8|M0)          r53      r16     null:0  0x0            0x04100580           {$15} // wr:2+0, rd:1; load.ugm.d32.a64
// Load one dword (two FP16 values) of a token's activations or rounding errors.
        send.ugm (8|M0)          r61      r18     null:0  0x0            0x04100580           {A@4,$0} // wr:2+0, rd:1; load.ugm.d32.a64
        shl (8|M0)               r5.0<1>:d     r3.0<1;1,0>:d     2:w               {Compacted,I@3}
        sync.nop                             null                             {Compacted,$14.src}
        add3 (8|M0)              r8.1<2>:ud    r7.0<1;0>:ud      r12.0<1;0>:ud     r121.2<0>:ud     {I@3}
        mov (8|M0)               r8.0<2>:d     r6.0<1;1,0>:d                   
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$15.src}
        shr (8|M0)               r7.0<1>:ud    r3.0<1;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r5.0<1;1,0>:ud    r77.6<0;1,0>:ud  {AccWrEn,Compacted,I@5}
// Load one dword (two FP16 values) of a token's activations or rounding errors.
        send.ugm (8|M0)          r69      r8      null:0  0x0            0x04100580           {A@4,$1} // wr:2+0, rd:1; load.ugm.d32.a64
        add3 (8|M0)              r20.1<2>:ud   r16.0<1;0>:ud     r4.0<1;0>:ud      r77.7<0>:ud      {I@3}
        mov (8|M0)               r20.0<2>:d    r14.0<1;1,0>:d                  
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,$1.src}
        addc (8|M0)              r9.0<1>:ud    r13.0<1;1,0>:ud   r121.1<0;1,0>:ud {AccWrEn,Compacted}
// Load one dword (two FP16 values) of a token's activations or rounding errors.
        send.ugm (8|M0)          r46      r20     null:0  0x0            0x04100580           {A@3,$2} // wr:2+0, rd:1; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$0.src}
        add3 (8|M0)              r18.1<2>:ud   r8.0<1;0>:ud      r7.0<1;0>:ud      r77.7<0>:ud      {I@2}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r8.0<1>:d     r123.0<0;0>:d     r2.4<0;0>:d       r78.0<1>:d      
        mov (8|M0)               r18.0<2>:d    r6.0<1;1,0>:d                   
        addc (8|M0)              r11.0<1>:ud   r5.0<1;1,0>:ud    r121.1<0;1,0>:ud {AccWrEn,Compacted}
        add3 (8|M0)              r16.1<2>:ud   r10.0<1;0>:ud     r4.0<1;0>:ud      r121.2<0>:ud     {I@4}
        shl (8|M0)               r6.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@4}
        add3 (8|M0)              r4.0<1>:d     r123.0<0;0>:d     r2.4<0;0>:d       r112.0<1>:d     
        mov (8|M0)               r3.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
// Load one dword (two FP16 values) of a token's activations or rounding errors.
        send.ugm (8|M0)          r54      r18     null:0  0x0            0x04100580           {A@6,$4} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r16.0<2>:d    r9.0<1;1,0>:d                   
        addc (8|M0)              r13.0<1>:ud   r6.0<1;1,0>:ud    r77.6<0;1,0>:ud  {AccWrEn,Compacted,I@4}
        shl (8|M0)               r5.0<1>:d     r4.0<1;1,0>:d     2:w               {Compacted,I@4}
        add3 (8|M0)              r14.1<2>:ud   r3.0<1;0>:ud      r7.0<1;0>:ud      r121.2<0>:ud     {I@4}
        shr (8|M0)               r3.0<1>:ud    r4.0<1;1,0>:ud    30:w              
        shr (8|M0)               r12.0<1>:ud   r8.0<1;1,0>:ud    30:w              
        mov (8|M0)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$4.src}
        addc (8|M0)              r7.0<1>:ud    r5.0<1;1,0>:ud    r77.6<0;1,0>:ud  {AccWrEn,Compacted,I@5}
        mov (8|M0)               r14.0<2>:d    r11.0<1;1,0>:d                  
// Load one dword (two FP16 values) of a token's activations or rounding errors.
        send.ugm (8|M0)          r62      r16     null:0  0x0            0x04100580           {$5} // wr:2+0, rd:1; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$2.src}
        add3 (8|M0)              r20.1<2>:ud   r18.0<1;0>:ud     r12.0<1;0>:ud     r77.7<0>:ud      {I@3}
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r8.0<1>:ud    r6.0<1;1,0>:ud    r121.1<0;1,0>:ud {AccWrEn,Compacted}
// Load one dword (two FP16 values) of a token's activations or rounding errors.
        send.ugm (8|M0)          r70      r14     null:0  0x0            0x04100580           {A@4,$6} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r20.0<2>:d    r13.0<1;1,0>:d                  
        add3 (8|M0)              r10.1<2>:ud   r9.0<1;0>:ud      r3.0<1;0>:ud      r77.7<0>:ud      {I@3}
        add3 (8|M0)              r9.0<1>:d     r124.0<0;0>:d     r2.4<0;0>:d       r78.0<1>:d      
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$6.src}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
        addc (8|M0)              r13.0<1>:ud   r5.0<1;1,0>:ud    r121.1<0;1,0>:ud {AccWrEn,Compacted}
        add3 (8|M0)              r5.0<1>:d     r124.0<0;0>:d     r2.4<0;0>:d       r112.0<1>:d     
        shl (8|M0)               r7.0<1>:d     r9.0<1;1,0>:d     2:w               {Compacted,I@5}
        sync.nop                             null                             {Compacted,$5.src}
        add3 (8|M0)              r16.1<2>:ud   r14.0<1;0>:ud     r12.0<1;0>:ud     r121.2<0>:ud     {I@5}
// Load one dword (two FP16 values) of a token's activations or rounding errors.
        send.ugm (8|M0)          r55      r10     null:0  0x0            0x04100580           {A@5,$7} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r16.0<2>:d    r8.0<1;1,0>:d                   
        sync.nop                             null                             {Compacted,$7.src}
        addc (8|M0)              r10.0<1>:ud   r7.0<1;1,0>:ud    r77.6<0;1,0>:ud  {AccWrEn,Compacted,I@4}
        shl (8|M0)               r8.0<1>:d     r5.0<1;1,0>:d     2:w               {Compacted}
        shr (8|M0)               r6.0<1>:ud    r9.0<1;1,0>:ud    30:w              
        add3 (8|M0)              r18.1<2>:ud   r4.0<1;0>:ud      r3.0<1;0>:ud      r121.2<0>:ud     {I@5}
        shr (8|M0)               r3.0<1>:ud    r5.0<1;1,0>:ud    30:w              
        mov (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r4.0<1>:ud    r8.0<1;1,0>:ud    r77.6<0;1,0>:ud  {AccWrEn,Compacted,I@5}
        mov (8|M0)               r18.0<2>:d    r13.0<1;1,0>:d                  
// Load one dword (two FP16 values) of a token's activations or rounding errors.
        send.ugm (8|M0)          r63      r16     null:0  0x0            0x04100580           {$8} // wr:2+0, rd:1; load.ugm.d32.a64
// Load one dword (two FP16 values) of a token's activations or rounding errors.
        send.ugm (8|M0)          r47      r20     null:0  0x0            0x04100580           {$9} // wr:2+0, rd:1; load.ugm.d32.a64
        add3 (8|M0)              r14.1<2>:ud   r11.0<1;0>:ud     r6.0<1;0>:ud      r77.7<0>:ud      {I@3}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r9.0<1>:ud    r7.0<1;1,0>:ud    r121.1<0;1,0>:ud {AccWrEn,Compacted}
        add3 (8|M0)              r11.0<1>:d    r125.0<0;0>:d     r2.4<0;0>:d       r78.0<1>:d      
        mov (8|M0)               r14.0<2>:d    r10.0<1;1,0>:d                  
// Load one dword (two FP16 values) of a token's activations or rounding errors.
        send.ugm (8|M0)          r71      r18     null:0  0x0            0x04100580           {A@6,$10} // wr:2+0, rd:1; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$8.src}
        add3 (8|M0)              r16.1<2>:ud   r12.0<1;0>:ud     r3.0<1;0>:ud      r77.7<0>:ud      {I@4}
        mov (8|M0)               r13.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r16.0<2>:d    r4.0<1;1,0>:d                   
        addc (8|M0)              r10.0<1>:ud   r8.0<1;1,0>:ud    r121.1<0;1,0>:ud {AccWrEn,Compacted}
        shl (8|M0)               r4.0<1>:d     r11.0<1;1,0>:d    2:w               {Compacted,I@6}
// Load one dword (two FP16 values) of a token's activations or rounding errors.
        send.ugm (8|M0)          r48      r14     null:0  0x0            0x04100580           {A@6,$11} // wr:2+0, rd:1; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$10.src}
        add3 (8|M0)              r18.1<2>:ud   r13.0<1;0>:ud     r6.0<1;0>:ud      r121.2<0>:ud     {I@4}
        add3 (8|M0)              r6.0<1>:d     r125.0<0;0>:d     r2.4<0;0>:d       r112.0<1>:d     
        mov (8|M0)               r5.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r12.0<1>:ud   r4.0<1;1,0>:ud    r77.6<0;1,0>:ud  {AccWrEn,Compacted,I@4}
// Load one dword (two FP16 values) of a token's activations or rounding errors.
        send.ugm (8|M0)          r56      r16     null:0  0x0            0x04100580           {$12} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r18.0<2>:d    r9.0<1;1,0>:d                   
        shl (8|M0)               r8.0<1>:d     r6.0<1;1,0>:d     2:w               {Compacted,I@4}
        sync.nop                             null                             {Compacted,$11.src}
        add3 (8|M0)              r14.1<2>:ud   r5.0<1;0>:ud      r3.0<1;0>:ud      r121.2<0>:ud     {I@4}
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$12.src}
        mov (8|M0)               r14.0<2>:d    r10.0<1;1,0>:d                  
        shr (8|M0)               r3.0<1>:ud    r6.0<1;1,0>:ud    30:w              
        addc (8|M0)              r5.0<1>:ud    r8.0<1;1,0>:ud    r77.6<0;1,0>:ud  {AccWrEn,Compacted,I@5}
        shr (8|M0)               r7.0<1>:ud    r11.0<1;1,0>:ud   30:w              
// Load one dword (two FP16 values) of a token's activations or rounding errors.
        send.ugm (8|M0)          r64      r18     null:0  0x0            0x04100580           {$3} // wr:2+0, rd:1; load.ugm.d32.a64
// Load one dword (two FP16 values) of a token's activations or rounding errors.
        send.ugm (8|M0)          r72      r14     null:0  0x0            0x04100580           {A@4,$13} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r10.0<1>:ud   r4.0<1;1,0>:ud    r121.1<0;1,0>:ud {AccWrEn,Compacted}
        sync.nop                             null                             {Compacted,$9.src}
        add3 (8|M0)              r20.1<2>:ud   r16.0<1;0>:ud     r7.0<1;0>:ud      r77.7<0>:ud      {I@3}
        mov (8|M0)               r20.0<2>:d    r12.0<1;1,0>:d                  
        sync.nop                             null                             {Compacted,$13.src}
        add3 (8|M0)              r14.1<2>:ud   r9.0<1;0>:ud      r3.0<1;0>:ud      r77.7<0>:ud      {I@4}
        mov (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r9.0<1>:d     r126.0<0;0>:d     r2.4<0;0>:d       r78.0<1>:d      
        mov (8|M0)               r14.0<2>:d    r5.0<1;1,0>:d                   
        addc (8|M0)              r12.0<1>:ud   r8.0<1;1,0>:ud    r121.1<0;1,0>:ud {AccWrEn,Compacted}
// Load one dword (two FP16 values) of a token's activations or rounding errors.
        send.ugm (8|M0)          r49      r20     null:0  0x0            0x04100580           {A@6,$14} // wr:2+0, rd:1; load.ugm.d32.a64
        add3 (8|M0)              r16.1<2>:ud   r11.0<1;0>:ud     r7.0<1;0>:ud      r121.2<0>:ud     {I@4}
        shl (8|M0)               r5.0<1>:d     r9.0<1;1,0>:d     2:w               {Compacted,I@4}
        add3 (8|M0)              r7.0<1>:d     r126.0<0;0>:d     r2.4<0;0>:d       r112.0<1>:d     
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
// Load one dword (two FP16 values) of a token's activations or rounding errors.
        send.ugm (8|M0)          r57      r14     null:0  0x0            0x04100580           {A@6,$15} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r16.0<2>:d    r10.0<1;1,0>:d                  
        addc (8|M0)              r13.0<1>:ud   r5.0<1;1,0>:ud    r77.6<0;1,0>:ud  {AccWrEn,Compacted,I@4}
        shl (8|M0)               r8.0<1>:d     r7.0<1;1,0>:d     2:w               {Compacted,I@4}
        sync.nop                             null                             {Compacted,$3.src}
        add3 (8|M0)              r18.1<2>:ud   r6.0<1;0>:ud      r3.0<1;0>:ud      r121.2<0>:ud     {I@4}
        shr (8|M0)               r4.0<1>:ud    r9.0<1;1,0>:ud    30:w              
        shr (8|M0)               r3.0<1>:ud    r7.0<1;1,0>:ud    30:w              
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$15.src}
        addc (8|M0)              r6.0<1>:ud    r8.0<1;1,0>:ud    r77.6<0;1,0>:ud  {AccWrEn,Compacted,I@5}
// Load one dword (two FP16 values) of a token's activations or rounding errors.
        send.ugm (8|M0)          r65      r16     null:0  0x0            0x04100580           {$0} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r18.0<2>:d    r12.0<1;1,0>:d                  
        sync.nop                             null                             {Compacted,$14.src}
        add3 (8|M0)              r20.1<2>:ud   r14.0<1;0>:ud     r4.0<1;0>:ud      r77.7<0>:ud      {I@3}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r9.0<1>:ud    r5.0<1;1,0>:ud    r121.1<0;1,0>:ud {AccWrEn,Compacted}
        mov (8|M0)               r20.0<2>:d    r13.0<1;1,0>:d                  
// Load one dword (two FP16 values) of a token's activations or rounding errors.
        send.ugm (8|M0)          r73      r18     null:0  0x0            0x04100580           {A@5,$1} // wr:2+0, rd:1; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$0.src}
        add3 (8|M0)              r16.1<2>:ud   r10.0<1;0>:ud     r3.0<1;0>:ud      r77.7<0>:ud      {I@3}
        mov (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r10.0<1>:d    r127.0<0;0>:d     r2.4<0;0>:d       r78.0<1>:d      
        mov (8|M0)               r16.0<2>:d    r6.0<1;1,0>:d                   
        addc (8|M0)              r12.0<1>:ud   r8.0<1;1,0>:ud    r121.1<0;1,0>:ud {AccWrEn,Compacted}
// Load one dword (two FP16 values) of a token's activations or rounding errors.
        send.ugm (8|M0)          r50      r20     null:0  0x0            0x04100580           {A@6,$2} // wr:2+0, rd:1; load.ugm.d32.a64
        add3 (8|M0)              r14.1<2>:ud   r11.0<1;0>:ud     r4.0<1;0>:ud      r121.2<0>:ud     {I@4}
        shl (8|M0)               r6.0<1>:d     r10.0<1;1,0>:d    2:w               {Compacted,I@4}
        add3 (8|M0)              r4.0<1>:d     r127.0<0;0>:d     r2.4<0;0>:d       r112.0<1>:d     
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
// Load one dword (two FP16 values) of a token's activations or rounding errors.
        send.ugm (8|M0)          r58      r16     null:0  0x0            0x04100580           {A@6,$4} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r14.0<2>:d    r9.0<1;1,0>:d                   
        addc (8|M0)              r13.0<1>:ud   r6.0<1;1,0>:ud    r77.6<0;1,0>:ud  {AccWrEn,Compacted,I@4}
        shl (8|M0)               r8.0<1>:d     r4.0<1;1,0>:d     2:w               {Compacted,I@4}
        sync.nop                             null                             {Compacted,$1.src}
        add3 (8|M0)              r18.1<2>:ud   r7.0<1;0>:ud      r3.0<1;0>:ud      r121.2<0>:ud     {I@4}
        shr (8|M0)               r3.0<1>:ud    r4.0<1;1,0>:ud    30:w              
        shr (8|M0)               r5.0<1>:ud    r10.0<1;1,0>:ud   30:w              
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$4.src}
        addc (8|M0)              r7.0<1>:ud    r8.0<1;1,0>:ud    r77.6<0;1,0>:ud  {AccWrEn,Compacted,I@5}
// Load one dword (two FP16 values) of a token's activations or rounding errors.
        send.ugm (8|M0)          r66      r14     null:0  0x0            0x04100580           {$5} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r18.0<2>:d    r12.0<1;1,0>:d                  
        sync.nop                             null                             {Compacted,$2.src}
        add3 (8|M0)              r20.1<2>:ud   r16.0<1;0>:ud     r5.0<1;0>:ud      r77.7<0>:ud      {I@3}
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r10.0<1>:ud   r6.0<1;1,0>:ud    r121.1<0;1,0>:ud {AccWrEn,Compacted}
        mov (8|M0)               r20.0<2>:d    r13.0<1;1,0>:d                  
// Load one dword (two FP16 values) of a token's activations or rounding errors.
        send.ugm (8|M0)          r74      r18     null:0  0x0            0x04100580           {A@5,$6} // wr:2+0, rd:1; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$5.src}
        add3 (8|M0)              r14.1<2>:ud   r9.0<1;0>:ud      r3.0<1;0>:ud      r77.7<0>:ud      {I@3}
        add3 (8|M0)              r9.0<1>:d     r128.0<0;0>:d     r2.4<0;0>:d       r78.0<1>:d      
        mov (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r14.0<2>:d    r7.0<1;1,0>:d                   
        addc (8|M0)              r12.0<1>:ud   r8.0<1;1,0>:ud    r121.1<0;1,0>:ud {AccWrEn,Compacted}
// Load one dword (two FP16 values) of a token's activations or rounding errors.
        send.ugm (8|M0)          r51      r20     null:0  0x0            0x04100580           {A@6,$7} // wr:2+0, rd:1; load.ugm.d32.a64
        shl (8|M0)               r7.0<1>:d     r9.0<1;1,0>:d     2:w               {Compacted,I@4}
        shr (8|M0)               r6.0<1>:ud    r9.0<1;1,0>:ud    30:w              
// Load one dword (two FP16 values) of a token's activations or rounding errors.
        send.ugm (8|M0)          r59      r14     null:0  0x0            0x04100580           {A@4,$8} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r16.1<2>:ud   r11.0<1;0>:ud     r5.0<1;0>:ud      r121.2<0>:ud    
        addc (8|M0)              r13.0<1>:ud   r7.0<1;1,0>:ud    r77.6<0;1,0>:ud  {AccWrEn,Compacted,I@4}
        add3 (8|M0)              r5.0<1>:d     r128.0<0;0>:d     r2.4<0;0>:d       r112.0<1>:d     
        mov (8|M0)               r16.0<2>:d    r10.0<1;1,0>:d                  
        sync.nop                             null                             {Compacted,$6.src}
        add3 (8|M0)              r18.1<2>:ud   r4.0<1;0>:ud      r3.0<1;0>:ud      r121.2<0>:ud     {I@5}
        mov (8|M0)               r18.0<2>:d    r12.0<1;1,0>:d                  
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$8.src}
        shl (8|M0)               r8.0<1>:d     r5.0<1;1,0>:d     2:w               {Compacted,I@5}
        shr (8|M0)               r3.0<1>:ud    r5.0<1;1,0>:ud    30:w              
// Load one dword (two FP16 values) of a token's activations or rounding errors.
        send.ugm (8|M0)          r67      r16     null:0  0x0            0x04100580           {A@6,$9} // wr:2+0, rd:1; load.ugm.d32.a64
// Load one dword (two FP16 values) of a token's activations or rounding errors.
        send.ugm (8|M0)          r75      r18     null:0  0x0            0x04100580           {A@4,$10} // wr:2+0, rd:1; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$7.src}
        add3 (8|M0)              r20.1<2>:ud   r14.0<1;0>:ud     r6.0<1;0>:ud      r77.7<0>:ud      {I@3}
        mov (8|M0)               r20.0<2>:d    r13.0<1;1,0>:d                  
        addc (8|M0)              r4.0<1>:ud    r8.0<1;1,0>:ud    r77.6<0;1,0>:ud  {AccWrEn,Compacted,I@4}
// Load one dword (two FP16 values) of a token's activations or rounding errors.
        send.ugm (8|M0)          r52      r20     null:0  0x0            0x04100580           {A@2,$11} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r9.0<1>:ud    r7.0<1;1,0>:ud    r121.1<0;1,0>:ud {AccWrEn,Compacted}
        sync.nop                             null                             {Compacted,$9.src}
        add3 (8|M0)              r16.1<2>:ud   r10.0<1;0>:ud     r3.0<1;0>:ud      r77.7<0>:ud      {I@2}
        mov (8|M0)               r16.0<2>:d    r4.0<1;1,0>:d                   
        mov (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r12.0<1>:ud   r8.0<1;1,0>:ud    r121.1<0;1,0>:ud {AccWrEn,Compacted}
(W)     mov (8|M0)               r10.0<1>:f    7.826805e-03:f                               {I@4}
// Load one dword (two FP16 values) of a token's activations or rounding errors.
        send.ugm (8|M0)          r60      r16     null:0  0x0            0x04100580           {A@3,$12} // wr:2+0, rd:1; load.ugm.d32.a64
        add3 (8|M0)              r14.1<2>:ud   r11.0<1;0>:ud     r6.0<1;0>:ud      r121.2<0>:ud     {I@2}
        mov (8|M0)               r14.0<2>:d    r9.0<1;1,0>:d                   
        mov (8|M0)               r5.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$11.src}
        mov (8|M0)               r20.0<1>:f    r10.0<0;1,0>:f                   {Compacted,F@1}
        mov (8|M0)               r21.0<1>:d    r10.1<0;1,0>:d                  
        mov (8|M0)               r22.0<1>:d    r10.2<0;1,0>:d                  
// Load one dword (two FP16 values) of a token's activations or rounding errors.
        send.ugm (8|M0)          r68      r14     null:0  0x0            0x04100580           {A@4,$3} // wr:2+0, rd:1; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$10.src}
        add3 (8|M0)              r18.1<2>:ud   r5.0<1;0>:ud      r3.0<1;0>:ud      r121.2<0>:ud     {I@3}
        mov (8|M0)               r18.0<2>:d    r12.0<1;1,0>:d                  
        mov (8|M0)               r23.0<1>:d    r10.3<0;1,0>:d                  
        mov (8|M0)               r24.0<1>:d    r10.4<0;1,0>:d                  
        mov (8|M0)               r25.0<1>:d    r10.5<0;1,0>:d                  
        mov (8|M0)               r26.0<1>:d    r10.6<0;1,0>:d                  
// Load one dword (two FP16 values) of a token's activations or rounding errors.
        send.ugm (8|M0)          r76      r18     null:0  0x0            0x04100580           {A@5,$13} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r27.0<1>:d    r10.7<0;1,0>:d                  
        mov (8|M0)               r36.0<1>:f    r10.0<0;1,0>:f                   {Compacted}
        mov (8|M0)               r37.0<1>:d    r10.1<0;1,0>:d                  
        mov (8|M0)               r38.0<1>:d    r10.2<0;1,0>:d                  
        mov (8|M0)               r39.0<1>:d    r10.3<0;1,0>:d                  
        mov (8|M0)               r40.0<1>:d    r10.4<0;1,0>:d                  
        mov (8|M0)               r41.0<1>:d    r10.5<0;1,0>:d                  
        mov (8|M0)               r42.0<1>:d    r10.6<0;1,0>:d                  
        mov (8|M0)               r43.0<1>:d    r10.7<0;1,0>:d                  
        mov (8|M0)               r11.0<1>:f    r10.0<0;1,0>:f                   {Compacted}
        mov (8|M0)               r13.0<1>:d    r10.2<0;1,0>:d                  
        mov (8|M0)               r16.0<1>:d    r10.5<0;1,0>:d                   {$12.src}
        mov (8|M0)               r17.0<1>:d    r10.6<0;1,0>:d                  
        mov (8|M0)               r14.0<1>:d    r10.3<0;1,0>:d                   {$3.src}
        mov (8|M0)               r15.0<1>:d    r10.4<0;1,0>:d                  
        mov (8|M0)               r12.0<1>:d    r10.1<0;1,0>:d                  
        mov (8|M0)               r18.0<1>:d    r10.7<0;1,0>:d                   {$13.src}
        mov (8|M0)               r19.0<1>:f    r10.0<0;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r3.0<1>:d     r122.1<0;1,0>:d   2:w               {Compacted}
(W)     and (1|M0)               r122.5<1>:d   r3.0<0;1,0>:d     4:w               {Compacted,I@1}
        sync.nop                             null                             {Compacted,F@4}
        sync.allwr                           ($7,$9,$11,$14)                
// DPAS with ones: the 8 tokens' activation sums (values and errors) for the minimum.
        dpas.8x8 (8|M0)          r28:f         null:f            r20:hf            r45.0:hf         {$2}
        mov (8|M0)               r20.0<1>:d    r10.1<0;1,0>:d                   {$2.src}
        mov (8|M0)               r21.0<1>:d    r10.2<0;1,0>:d                  
        mov (8|M0)               r22.0<1>:d    r10.3<0;1,0>:d                  
        mov (8|M0)               r23.0<1>:d    r10.4<0;1,0>:d                  
        mov (8|M0)               r24.0<1>:d    r10.5<0;1,0>:d                  
        mov (8|M0)               r25.0<1>:d    r10.6<0;1,0>:d                  
        mov (8|M0)               r26.0<1>:d    r10.7<0;1,0>:d                  
        sync.nop                             null                             {Compacted,F@3}
        sync.allwr                           ($2,$8,$12,$15)                
// DPAS with ones: the 8 tokens' activation sums (values and errors) for the minimum.
        dpas.8x8 (8|M0)          r28:f         r28:f             r36:hf            r53.0:hf         {$4}
        sync.nop                             null                             {Compacted,F@2}
        sync.allwr                           ($0,$3,$4)                
// DPAS with ones: the 8 tokens' activation sums (values and errors) for the minimum.
        dpas.8x8 (8|M0)          r28:f         r28:f             r11:hf            r61.0:hf         {$5}
        sync.nop                             null                             {Compacted,A@1}
        sync.allwr                           ($1,$5,$10,$13)                
// DPAS with ones: the 8 tokens' activation sums (values and errors) for the minimum.
        dpas.8x8 (8|M0)          r28:f         r28:f             r19:hf            r69.0:hf         {$6}
        mov (8|M0)               r199.0<1>:f   r28.0<1;1,0>:f                   {Compacted,$6.dst}
        mov (8|M0)               r200.0<1>:f   r29.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r201.0<1>:f   r30.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r202.0<1>:f   r31.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r203.0<1>:f   r32.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r204.0<1>:f   r33.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r205.0<1>:f   r34.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r206.0<1>:f   r35.0<1;1,0>:f                   {Compacted}
(f1.1)  goto (8|M0)                          L7568                  L7568                
L7408:
        shr (8|M0)               acc0.0<1>:ud  r163.0<1;1,0>:ud  r122.3<0;1,0>:d  {$3.dst}
        shr (8|M0)               acc2.0<1>:ud  r164.0<1;1,0>:ud  r122.3<0;1,0>:d 
        shr (8|M0)               acc4.0<1>:ud  r165.0<1;1,0>:ud  r122.3<0;1,0>:d 
        shr (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud  2:w              
        shr (8|M0)               r5.0<1>:ud    acc2.0<1;1,0>:ud  2:w              
        and (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     48:w               {Compacted,I@2}
        and (8|M0)               r5.0<1>:d     r5.0<1;1,0>:d     48:w               {Compacted,I@2}
        bfn.0xF8 (8|M0)          r207.0<1>:ud  acc4.0<1;0>:ud    r121.7<0;0>:ud    r4.0<1>:ud       {I@2} // s0&s1|s2
        shr (8|M0)               acc0.0<1>:ud  acc4.0<1;1,0>:ud  4:w              
        bfn.0xF8 (8|M0)          r208.0<1>:ud  acc0.0<1;0>:ud    r121.7<0;0>:ud    r5.0<1>:ud       {I@3} // s0&s1|s2
        goto (8|M0)                          L7568                  L7632                
L7568:
        join (8|M0)                          L7632                                
L7584:
        shr (8|M0)               r3.0<1>:ud    r163.0<1;1,0>:ud  r122.2<0;1,0>:d  {$3.dst}
        shr (8|M0)               r4.0<1>:ud    r164.0<1;1,0>:ud  r122.2<0;1,0>:d 
        and (8|M0)               r207.0<1>:d   r3.0<1;1,0>:d     63:w               {Compacted,I@2}
        and (8|M0)               r208.0<1>:d   r4.0<1;1,0>:d     63:w               {Compacted,I@2}
L7632:
        join (8|M0)                          L17000                                
L7648:
        addc (8|M0)              r3.0<1>:ud    r166.0<1;1,0>:ud  r122.4<0;1,0>:ud {AccWrEn,Compacted}
        shr (8|M0)               r23.0<1>:ud   r180.0<1;1,0>:ud  r122.1<0;1,0>:d  {$13.dst}
        shr (8|M0)               r24.0<1>:ud   r181.0<1;1,0>:ud  r122.1<0;1,0>:d 
        shr (8|M0)               r25.0<1>:ud   r186.0<1;1,0>:ud  r122.1<0;1,0>:d 
        shr (8|M0)               r26.0<1>:ud   r187.0<1;1,0>:ud  r122.1<0;1,0>:d 
        mov (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        shl (8|M0)               r23.0<1>:d    r23.0<1;1,0>:d    4:w               {Compacted,I@5}
        shl (8|M0)               r24.0<1>:d    r24.0<1;1,0>:d    4:w               {Compacted,I@5}
        shl (8|M0)               r25.0<1>:d    r25.0<1;1,0>:d    4:w               {Compacted,I@5}
        shl (8|M0)               r26.0<1>:d    r26.0<1;1,0>:d    4:w               {Compacted,I@5}
        add (8|M0)               r6.1<2>:ud    r4.0<1;1,0>:ud    r167.0<1;1,0>:ud {Compacted,I@5}
        mov (8|M0)               r6.0<2>:d     r3.0<1;1,0>:d                   
        shr (8|M0)               r4.0<1>:ud    r182.0<1;1,0>:ud  r122.1<0;1,0>:d 
        shr (8|M0)               r3.0<1>:ud    r183.0<1;1,0>:ud  r122.1<0;1,0>:d 
        and (8|M0)               r23.0<1>:d    r23.0<1;1,0>:d    269488144:d               {I@7}
        and (8|M0)               r24.0<1>:d    r24.0<1;1,0>:d    269488144:d               {I@7}
// Load tile 0's 32 nibble bytes of the sub-block pair.
        send.ugm (8|M0)          r8       r6      null:0  0x0            0x04804580           {A@5,$14} // wr:2+0, rd:8; load.ugm.d32x8.a64
        shl (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     4:w               {Compacted,I@4}
        shl (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     4:w               {Compacted,I@4}
        shr (8|M0)               r6.0<1>:ud    r184.0<1;1,0>:ud  r122.1<0;1,0>:d  {$14.src}
        shr (8|M0)               r7.0<1>:ud    r185.0<1;1,0>:ud  r122.1<0;1,0>:d 
        and (8|M0)               r25.0<1>:d    r25.0<1;1,0>:d    269488144:d              
        and (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     269488144:d               {I@5}
        and (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     269488144:d               {I@5}
        shl (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     4:w               {Compacted,I@5}
        shl (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     4:w               {Compacted,I@5}
        and (8|M0)               r26.0<1>:d    r26.0<1;1,0>:d    269488144:d              
        and (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     269488144:d               {I@3}
        and (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     269488144:d               {I@3}
        shr (8|M0)               acc0.0<1>:ud  r8.0<1;1,0>:ud    r122.5<0;1,0>:d  {$14.dst}
        shr (8|M0)               acc2.0<1>:ud  r10.0<1;1,0>:ud   r122.5<0;1,0>:d 
        shr (8|M0)               acc4.0<1>:ud  r9.0<1;1,0>:ud    r122.5<0;1,0>:d 
        shr (8|M0)               acc6.0<1>:ud  r11.0<1;1,0>:ud   r122.5<0;1,0>:d 
        shr (8|M0)               r19.0<1>:ud   r12.0<1;1,0>:ud   r122.5<0;1,0>:d 
        bfn.0xF8 (8|M0)          r23.0<1>:ud   acc0.0<1;0>:ud    r121.6<0;0>:ud    r23.0<1>:ud      // s0&s1|s2
        bfn.0xF8 (8|M0)          r9.0<1>:ud    acc2.0<1;0>:ud    r121.6<0;0>:ud    r4.0<1>:ud       // s0&s1|s2
        bfn.0xF8 (8|M0)          r8.0<1>:ud    acc4.0<1;0>:ud    r121.6<0;0>:ud    r24.0<1>:ud      // s0&s1|s2
        bfn.0xF8 (8|M0)          r10.0<1>:ud   acc6.0<1;0>:ud    r121.6<0;0>:ud    r3.0<1>:ud       // s0&s1|s2
        shr (8|M0)               acc0.0<1>:ud  r15.0<1;1,0>:ud   r122.5<0;1,0>:d 
        mov (8|M0)               r4.0<4>:ub    r23.3<4;1,0>:ub                  {I@5}
        mov (8|M0)               r5.0<4>:ub    r23.2<4;1,0>:ub                 
        shr (8|M0)               acc2.0<1>:ud  r13.0<1;1,0>:ud   r122.5<0;1,0>:d 
        bfn.0xF8 (8|M0)          r11.0<1>:ud   r19.0<1;0>:ud     r121.6<0;0>:ud    r6.0<1>:ud       // s0&s1|s2
        mov (8|M0)               r15.0<4>:ub   r23.1<4;1,0>:ub                 
        mov (8|M0)               r3.0<2>:hf    r4.0<4;1,0>:ub                   {I@5}
        mov (8|M0)               r4.0<4>:ub    r9.1<4;1,0>:ub                   {F@1}
        mov (8|M0)               r28.0<2>:hf   r5.0<4;1,0>:ub                   {I@5}
        mov (8|M0)               r6.0<4>:ub    r8.1<4;1,0>:ub                  
        mov (8|M0)               r31.0<2>:hf   r9.0<4;1,0>:ub                  
        mov (8|M0)               r28.1<2>:uw   r3.0<2;1,0>:uw                   {F@2}
        mov (8|M0)               r3.0<2>:hf    r4.0<4;1,0>:ub                   {A@1}
        mov (8|M0)               r16.0<4>:ub   r8.2<4;1,0>:ub                  
        bfn.0xF8 (8|M0)          r12.0<1>:ud   acc2.0<1;0>:ud    r121.6<0;0>:ud    r7.0<1>:ud       // s0&s1|s2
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
        shr (8|M0)               acc2.0<1>:ud  r14.0<1;1,0>:ud   r122.5<0;1,0>:d 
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
        bfn.0xF8 (8|M0)          r13.0<1>:ud   acc2.0<1;0>:ud    r121.6<0;0>:ud    r25.0<1>:ud      // s0&s1|s2
        mov (8|M0)               r8.0<4>:ub    r11.3<4;1,0>:ub                 
        sync.nop                             null                             {Compacted,A@5}
// DPAS: 8 tokens x 8 rows x 16 values (activations or errors, low or high half of the sub-block).
        dpas.8x8 (8|M0)          r35:f         null:f            r27:hf            r45.0:hf         {$15}
        mov (8|M0)               r6.0<2>:hf    r5.0<4;1,0>:ub                   {I@4}
        mov (8|M0)               r18.0<2>:hf   r7.0<4;1,0>:ub                   {I@3}
        mov (8|M0)               r3.0<4>:ub    r12.1<4;1,0>:ub                 
        mov (8|M0)               r5.0<4>:ub    r12.3<4;1,0>:ub                  {F@2}
        mov (8|M0)               r7.0<4>:ub    r13.1<4;1,0>:ub                  {A@1}
        bfn.0xF8 (8|M0)          r14.0<1>:ud   acc0.0<1;0>:ud    r121.6<0;0>:ud    r26.0<1>:ud      // s0&s1|s2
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
        mov (8|M0)               r3.0<1>:f     r207.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r13.0<1>:f    r208.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,A@1}
// DPAS: 8 tokens x 8 rows x 16 values (activations or errors, low or high half of the sub-block).
        dpas.8x8 (8|M0)          r35:f         r35:f             r17:hf            r53.0:hf         {$15}
        mul (8|M0)               acc0.0<1>:f   r198.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,F@2}
        mul (8|M0)               acc1.0<1>:f   -r188.0<1;1,0>:f  r13.0<1;1,0>:f   {Compacted,F@2}
// DPAS: 8 tokens x 8 rows x 16 values (activations or errors, low or high half of the sub-block).
        dpas.8x8 (8|M0)          r35:f         r35:f             r27:hf            r61.0:hf         {$15}
// DPAS: 8 tokens x 8 rows x 16 values (activations or errors, low or high half of the sub-block).
        dpas.8x8 (8|M0)          r35:f         r35:f             r17:hf            r69.0:hf         {$15}
        mad (8|M0)               acc2.0<1>:f   r150.0<1;0>:f     acc0.0<1;0>:f     r35.0<1>:f       {Compacted,$15.dst}
        mad (8|M0)               acc3.0<1>:f   r151.0<1;0>:f     acc0.0<1;0>:f     r36.0<1>:f       {Compacted}
        mad (8|M0)               acc4.0<1>:f   r152.0<1;0>:f     acc0.0<1;0>:f     r37.0<1>:f       {Compacted}
        mad (8|M0)               acc5.0<1>:f   r153.0<1;0>:f     acc0.0<1;0>:f     r38.0<1>:f       {Compacted}
        mad (8|M0)               acc6.0<1>:f   r154.0<1;0>:f     acc0.0<1;0>:f     r39.0<1>:f       {Compacted}
        mad (8|M0)               acc7.0<1>:f   r155.0<1;0>:f     acc0.0<1;0>:f     r40.0<1>:f       {Compacted}
        mad (8|M0)               r11.0<1>:f    r156.0<1;0>:f     acc0.0<1;0>:f     r41.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r157.0<1;0>:f     acc0.0<1;0>:f     r42.0<1>:f       {Compacted}
        mad (8|M0)               r104.0<1>:f   acc2.0<1;0>:f     acc1.0<1;0>:f     r199.0<1>:f     
        mad (8|M0)               r105.0<1>:f   acc3.0<1;0>:f     acc1.0<1;0>:f     r200.0<1>:f     
        mad (8|M0)               r106.0<1>:f   acc4.0<1;0>:f     acc1.0<1;0>:f     r201.0<1>:f     
        mad (8|M0)               r107.0<1>:f   acc5.0<1;0>:f     acc1.0<1;0>:f     r202.0<1>:f     
        mad (8|M0)               r108.0<1>:f   acc6.0<1;0>:f     acc1.0<1;0>:f     r203.0<1>:f     
        mad (8|M0)               r109.0<1>:f   acc7.0<1;0>:f     acc1.0<1;0>:f     r204.0<1>:f     
        mad (8|M0)               r110.0<1>:f   r11.0<1;0>:f      acc1.0<1;0>:f     r205.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r111.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r206.0<1>:f     
        mov (8|M0)               r150.0<1>:f   r104.0<1;1,0>:f                  {Compacted,F@7}
        mov (8|M0)               r151.0<1>:f   r105.0<1;1,0>:f                  {Compacted,F@7}
        mov (8|M0)               r152.0<1>:f   r106.0<1;1,0>:f                  {Compacted,F@7}
        mov (8|M0)               r153.0<1>:f   r107.0<1;1,0>:f                  {Compacted,F@7}
        mov (8|M0)               r154.0<1>:f   r108.0<1;1,0>:f                  {Compacted,F@7}
        mov (8|M0)               r155.0<1>:f   r109.0<1;1,0>:f                  {Compacted,F@7}
        mov (8|M0)               r156.0<1>:f   r110.0<1;1,0>:f                  {Compacted,F@7}
        mov (8|M0)               r157.0<1>:f   r111.0<1;1,0>:f                  {Compacted,F@7}
// Skip a column tile past n.
(~f1.0) goto (8|M0)                          L12160                  L12160                
L9808:
(f1.1)  goto (8|M0)                          L9984                  L9984                
L9824:
        shr (8|M0)               acc0.0<1>:ud  r190.0<1;1,0>:ud  r122.3<0;1,0>:d 
        shr (8|M0)               acc2.0<1>:ud  r191.0<1;1,0>:ud  r122.3<0;1,0>:d 
        shr (8|M0)               acc4.0<1>:ud  r189.0<1;1,0>:ud  r122.3<0;1,0>:d 
        shr (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud  2:w              
        shr (8|M0)               r5.0<1>:ud    acc2.0<1;1,0>:ud  2:w              
        and (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     48:w               {Compacted,I@2}
        and (8|M0)               r5.0<1>:d     r5.0<1;1,0>:d     48:w               {Compacted,I@2}
        bfn.0xF8 (8|M0)          r209.0<1>:ud  acc4.0<1;0>:ud    r121.7<0;0>:ud    r4.0<1>:ud       {I@2} // s0&s1|s2
        shr (8|M0)               acc0.0<1>:ud  acc4.0<1;1,0>:ud  4:w              
        bfn.0xF8 (8|M0)          r210.0<1>:ud  acc0.0<1;0>:ud    r121.7<0;0>:ud    r5.0<1>:ud       {I@3} // s0&s1|s2
        goto (8|M0)                          L9984                  L10048                
L9984:
        join (8|M0)                          L10048                                
L10000:
        shr (8|M0)               r3.0<1>:ud    r190.0<1;1,0>:ud  r122.2<0;1,0>:d 
        shr (8|M0)               r4.0<1>:ud    r191.0<1;1,0>:ud  r122.2<0;1,0>:d 
        and (8|M0)               r209.0<1>:d   r3.0<1;1,0>:d     63:w               {Compacted,I@2}
        and (8|M0)               r210.0<1>:d   r4.0<1;1,0>:d     63:w               {Compacted,I@2}
L10048:
        join (8|M0)                          L12160                                
L10064:
        addc (8|M0)              r3.0<1>:ud    r168.0<1;1,0>:ud  r122.4<0;1,0>:ud {AccWrEn,Compacted}
// Load the tile's 32 bytes of fifth bits.
        send.ugm (8|M0)          r23      r170    null:0  0x0            0x04804580           {$0} // wr:2+0, rd:8; load.ugm.d32x8.a64
        mov (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M0)               r6.1<2>:ud    r4.0<1;1,0>:ud    r169.0<1;1,0>:ud {Compacted,I@1}
        mov (8|M0)               r6.0<2>:d     r3.0<1;1,0>:d                   
// Load the tile's 32 nibble bytes of the sub-block pair.
        send.ugm (8|M0)          r8       r6      null:0  0x0            0x04804580           {A@1,$1} // wr:2+0, rd:8; load.ugm.d32x8.a64
        shr (8|M0)               r31.0<1>:ud   r23.0<1;1,0>:ud   r122.1<0;1,0>:d  {$0.dst}
        shr (8|M0)               r3.0<1>:ud    r25.0<1;1,0>:ud   r122.1<0;1,0>:d 
        shr (8|M0)               r4.0<1>:ud    r24.0<1;1,0>:ud   r122.1<0;1,0>:d 
        shr (8|M0)               r6.0<1>:ud    r26.0<1;1,0>:ud   r122.1<0;1,0>:d  {$1.src}
        shr (8|M0)               r7.0<1>:ud    r27.0<1;1,0>:ud   r122.1<0;1,0>:d 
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
        shr (8|M0)               acc0.0<1>:ud  r8.0<1;1,0>:ud    r122.5<0;1,0>:d  {$1.dst}
        shr (8|M0)               acc2.0<1>:ud  r10.0<1;1,0>:ud   r122.5<0;1,0>:d 
        shr (8|M0)               acc4.0<1>:ud  r9.0<1;1,0>:ud    r122.5<0;1,0>:d 
        shr (8|M0)               acc6.0<1>:ud  r11.0<1;1,0>:ud   r122.5<0;1,0>:d 
        shr (8|M0)               r22.0<1>:ud   r15.0<1;1,0>:ud   r122.5<0;1,0>:d 
        bfn.0xF8 (8|M0)          r31.0<1>:ud   acc0.0<1;0>:ud    r121.6<0;0>:ud    r31.0<1>:ud      {I@7} // s0&s1|s2
        bfn.0xF8 (8|M0)          r9.0<1>:ud    acc2.0<1;0>:ud    r121.6<0;0>:ud    r3.0<1>:ud       {I@7} // s0&s1|s2
        bfn.0xF8 (8|M0)          r8.0<1>:ud    acc4.0<1;0>:ud    r121.6<0;0>:ud    r4.0<1>:ud       {I@7} // s0&s1|s2
        shr (8|M0)               acc0.0<1>:ud  r12.0<1;1,0>:ud   r122.5<0;1,0>:d 
        bfn.0xF8 (8|M0)          r10.0<1>:ud   acc6.0<1;0>:ud    r121.6<0;0>:ud    r6.0<1>:ud       {I@7} // s0&s1|s2
        mov (8|M0)               r3.0<4>:ub    r31.3<4;1,0>:ub                  {I@5}
        mov (8|M0)               r5.0<4>:ub    r31.2<4;1,0>:ub                 
        mov (8|M0)               r15.0<4>:ub   r31.1<4;1,0>:ub                 
        mov (8|M0)               r6.0<4>:ub    r8.1<4;1,0>:ub                   {I@6}
        shr (8|M0)               r32.0<1>:ud   r28.0<1;1,0>:ud   r122.1<0;1,0>:d 
        mov (8|M0)               r4.0<2>:hf    r3.0<4;1,0>:ub                   {I@5}
        mov (8|M0)               r3.0<4>:ub    r9.1<4;1,0>:ub                   {F@1}
        shr (8|M0)               r33.0<1>:ud   r29.0<1;1,0>:ud   r122.1<0;1,0>:d 
        mov (8|M0)               r24.0<2>:hf   r5.0<4;1,0>:ub                   {I@6}
        mov (8|M0)               r16.0<4>:ub   r8.2<4;1,0>:ub                  
        bfn.0xF8 (8|M0)          r11.0<1>:ud   acc0.0<1;0>:ud    r121.6<0;0>:ud    r7.0<1>:ud       // s0&s1|s2
        mov (8|M0)               r35.0<2>:hf   r15.0<4;1,0>:ub                  {I@7}
        mov (8|M0)               r24.1<2>:uw   r4.0<2;1,0>:uw                   {F@2}
        shr (8|M0)               r34.0<1>:ud   r30.0<1;1,0>:ud   r122.1<0;1,0>:d 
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
        shr (8|M0)               acc0.0<1>:ud  r13.0<1;1,0>:ud   r122.5<0;1,0>:d 
        shr (8|M0)               acc2.0<1>:ud  r14.0<1;1,0>:ud   r122.5<0;1,0>:d 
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
        bfn.0xF8 (8|M0)          r12.0<1>:ud   acc0.0<1;0>:ud    r121.6<0;0>:ud    r32.0<1>:ud      {I@7} // s0&s1|s2
        bfn.0xF8 (8|M0)          r13.0<1>:ud   acc2.0<1;0>:ud    r121.6<0;0>:ud    r33.0<1>:ud      {I@7} // s0&s1|s2
        bfn.0xF8 (8|M0)          r14.0<1>:ud   r22.0<1;0>:ud     r121.6<0;0>:ud    r34.0<1>:ud      {I@7} // s0&s1|s2
        sync.nop                             null                             {Compacted,A@1}
// DPAS: 8 tokens x 8 rows x 16 values (activations or errors, low or high half of the sub-block).
        dpas.8x8 (8|M0)          r15:f         null:f            r23:hf            r45.0:hf         {$2}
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
        mov (8|M0)               r3.0<1>:f     r209.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r13.0<1>:f    r210.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,A@1}
// DPAS: 8 tokens x 8 rows x 16 values (activations or errors, low or high half of the sub-block).
        dpas.8x8 (8|M0)          r15:f         r15:f             r31:hf            r53.0:hf         {$2}
        mul (8|M0)               acc0.0<1>:f   r131.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,F@2}
        mul (8|M0)               acc1.0<1>:f   -r134.0<1;1,0>:f  r13.0<1;1,0>:f   {Compacted,F@2}
// DPAS: 8 tokens x 8 rows x 16 values (activations or errors, low or high half of the sub-block).
        dpas.8x8 (8|M0)          r15:f         r15:f             r23:hf            r61.0:hf         {$2}
// DPAS: 8 tokens x 8 rows x 16 values (activations or errors, low or high half of the sub-block).
        dpas.8x8 (8|M0)          r15:f         r15:f             r31:hf            r69.0:hf         {$2}
        mad (8|M0)               acc2.0<1>:f   r96.0<1;0>:f      acc0.0<1;0>:f     r15.0<1>:f       {Compacted,$2.dst}
        mad (8|M0)               acc3.0<1>:f   r97.0<1;0>:f      acc0.0<1;0>:f     r16.0<1>:f       {Compacted}
        mad (8|M0)               acc4.0<1>:f   r98.0<1;0>:f      acc0.0<1;0>:f     r17.0<1>:f       {Compacted}
        mad (8|M0)               acc5.0<1>:f   r99.0<1;0>:f      acc0.0<1;0>:f     r18.0<1>:f       {Compacted}
        mad (8|M0)               acc6.0<1>:f   r100.0<1;0>:f     acc0.0<1;0>:f     r19.0<1>:f       {Compacted}
        mad (8|M0)               acc7.0<1>:f   r101.0<1;0>:f     acc0.0<1;0>:f     r20.0<1>:f       {Compacted}
        mad (8|M0)               r11.0<1>:f    r102.0<1;0>:f     acc0.0<1;0>:f     r21.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r103.0<1;0>:f     acc0.0<1;0>:f     r22.0<1>:f       {Compacted}
        mad (8|M0)               r96.0<1>:f    acc2.0<1;0>:f     acc1.0<1;0>:f     r199.0<1>:f     
        mad (8|M0)               r97.0<1>:f    acc3.0<1;0>:f     acc1.0<1;0>:f     r200.0<1>:f     
        mad (8|M0)               r98.0<1>:f    acc4.0<1;0>:f     acc1.0<1;0>:f     r201.0<1>:f     
        mad (8|M0)               r99.0<1>:f    acc5.0<1;0>:f     acc1.0<1;0>:f     r202.0<1>:f     
        mad (8|M0)               r100.0<1>:f   acc6.0<1;0>:f     acc1.0<1;0>:f     r203.0<1>:f     
        mad (8|M0)               r101.0<1>:f   acc7.0<1;0>:f     acc1.0<1;0>:f     r204.0<1>:f     
        mad (8|M0)               r102.0<1>:f   r11.0<1;0>:f      acc1.0<1;0>:f     r205.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r103.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r206.0<1>:f     
L12160:
        join (8|M0)                          L17000                                
L12176:
// Skip a column tile past n.
(~f0.1) goto (8|M0)                          L14544                  L14544                
L12192:
(f1.1)  goto (8|M0)                          L12368                  L12368                
L12208:
        shr (8|M0)               acc0.0<1>:ud  r193.0<1;1,0>:ud  r122.3<0;1,0>:d  {A@1}
        shr (8|M0)               acc2.0<1>:ud  r194.0<1;1,0>:ud  r122.3<0;1,0>:d 
        shr (8|M0)               acc4.0<1>:ud  r192.0<1;1,0>:ud  r122.3<0;1,0>:d 
        shr (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud  2:w              
        shr (8|M0)               r5.0<1>:ud    acc2.0<1;1,0>:ud  2:w              
        and (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     48:w               {Compacted,I@2}
        and (8|M0)               r5.0<1>:d     r5.0<1;1,0>:d     48:w               {Compacted,I@2}
        bfn.0xF8 (8|M0)          r211.0<1>:ud  acc4.0<1;0>:ud    r121.7<0;0>:ud    r4.0<1>:ud       {I@2} // s0&s1|s2
        shr (8|M0)               acc0.0<1>:ud  acc4.0<1;1,0>:ud  4:w              
        bfn.0xF8 (8|M0)          r212.0<1>:ud  acc0.0<1;0>:ud    r121.7<0;0>:ud    r5.0<1>:ud       {I@3} // s0&s1|s2
        goto (8|M0)                          L12368                  L12432                
L12368:
        join (8|M0)                          L12432                                
L12384:
        shr (8|M0)               r3.0<1>:ud    r193.0<1;1,0>:ud  r122.2<0;1,0>:d 
        shr (8|M0)               r4.0<1>:ud    r194.0<1;1,0>:ud  r122.2<0;1,0>:d 
        and (8|M0)               r211.0<1>:d   r3.0<1;1,0>:d     63:w               {Compacted,I@2}
        and (8|M0)               r212.0<1>:d   r4.0<1;1,0>:d     63:w               {Compacted,I@2}
L12432:
        join (8|M0)                          L14544                                
L12448:
        addc (8|M0)              r3.0<1>:ud    r172.0<1;1,0>:ud  r122.4<0;1,0>:ud {AccWrEn,Compacted}
// Load the tile's 32 bytes of fifth bits.
        send.ugm (8|M0)          r23      r174    null:0  0x0            0x04804580           {$4} // wr:2+0, rd:8; load.ugm.d32x8.a64
        mov (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M0)               r6.1<2>:ud    r4.0<1;1,0>:ud    r173.0<1;1,0>:ud {Compacted,I@1}
        mov (8|M0)               r6.0<2>:d     r3.0<1;1,0>:d                   
// Load the tile's 32 nibble bytes of the sub-block pair.
        send.ugm (8|M0)          r8       r6      null:0  0x0            0x04804580           {A@1,$5} // wr:2+0, rd:8; load.ugm.d32x8.a64
        shr (8|M0)               r31.0<1>:ud   r23.0<1;1,0>:ud   r122.1<0;1,0>:d  {$4.dst}
        shr (8|M0)               r3.0<1>:ud    r25.0<1;1,0>:ud   r122.1<0;1,0>:d 
        shr (8|M0)               r4.0<1>:ud    r24.0<1;1,0>:ud   r122.1<0;1,0>:d 
        shr (8|M0)               r6.0<1>:ud    r26.0<1;1,0>:ud   r122.1<0;1,0>:d  {$5.src}
        shr (8|M0)               r7.0<1>:ud    r27.0<1;1,0>:ud   r122.1<0;1,0>:d 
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
        shr (8|M0)               acc0.0<1>:ud  r8.0<1;1,0>:ud    r122.5<0;1,0>:d  {$5.dst}
        shr (8|M0)               acc2.0<1>:ud  r10.0<1;1,0>:ud   r122.5<0;1,0>:d 
        shr (8|M0)               acc4.0<1>:ud  r9.0<1;1,0>:ud    r122.5<0;1,0>:d 
        shr (8|M0)               acc6.0<1>:ud  r11.0<1;1,0>:ud   r122.5<0;1,0>:d 
        shr (8|M0)               r22.0<1>:ud   r15.0<1;1,0>:ud   r122.5<0;1,0>:d 
        bfn.0xF8 (8|M0)          r31.0<1>:ud   acc0.0<1;0>:ud    r121.6<0;0>:ud    r31.0<1>:ud      {I@7} // s0&s1|s2
        bfn.0xF8 (8|M0)          r9.0<1>:ud    acc2.0<1;0>:ud    r121.6<0;0>:ud    r3.0<1>:ud       {I@7} // s0&s1|s2
        bfn.0xF8 (8|M0)          r8.0<1>:ud    acc4.0<1;0>:ud    r121.6<0;0>:ud    r4.0<1>:ud       {I@7} // s0&s1|s2
        shr (8|M0)               acc0.0<1>:ud  r12.0<1;1,0>:ud   r122.5<0;1,0>:d 
        bfn.0xF8 (8|M0)          r10.0<1>:ud   acc6.0<1;0>:ud    r121.6<0;0>:ud    r6.0<1>:ud       {I@7} // s0&s1|s2
        mov (8|M0)               r3.0<4>:ub    r31.3<4;1,0>:ub                  {I@5}
        mov (8|M0)               r5.0<4>:ub    r31.2<4;1,0>:ub                 
        mov (8|M0)               r15.0<4>:ub   r31.1<4;1,0>:ub                 
        mov (8|M0)               r6.0<4>:ub    r8.1<4;1,0>:ub                   {I@6}
        shr (8|M0)               r32.0<1>:ud   r28.0<1;1,0>:ud   r122.1<0;1,0>:d 
        mov (8|M0)               r4.0<2>:hf    r3.0<4;1,0>:ub                   {I@5}
        mov (8|M0)               r3.0<4>:ub    r9.1<4;1,0>:ub                   {F@1}
        shr (8|M0)               r33.0<1>:ud   r29.0<1;1,0>:ud   r122.1<0;1,0>:d 
        mov (8|M0)               r24.0<2>:hf   r5.0<4;1,0>:ub                   {I@6}
        mov (8|M0)               r16.0<4>:ub   r8.2<4;1,0>:ub                  
        bfn.0xF8 (8|M0)          r11.0<1>:ud   acc0.0<1;0>:ud    r121.6<0;0>:ud    r7.0<1>:ud       // s0&s1|s2
        mov (8|M0)               r35.0<2>:hf   r15.0<4;1,0>:ub                  {I@7}
        mov (8|M0)               r24.1<2>:uw   r4.0<2;1,0>:uw                   {F@2}
        shr (8|M0)               r34.0<1>:ud   r30.0<1;1,0>:ud   r122.1<0;1,0>:d 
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
        shr (8|M0)               acc0.0<1>:ud  r13.0<1;1,0>:ud   r122.5<0;1,0>:d 
        shr (8|M0)               acc2.0<1>:ud  r14.0<1;1,0>:ud   r122.5<0;1,0>:d 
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
        bfn.0xF8 (8|M0)          r12.0<1>:ud   acc0.0<1;0>:ud    r121.6<0;0>:ud    r32.0<1>:ud      {I@7} // s0&s1|s2
        bfn.0xF8 (8|M0)          r13.0<1>:ud   acc2.0<1;0>:ud    r121.6<0;0>:ud    r33.0<1>:ud      {I@7} // s0&s1|s2
        bfn.0xF8 (8|M0)          r14.0<1>:ud   r22.0<1;0>:ud     r121.6<0;0>:ud    r34.0<1>:ud      {I@7} // s0&s1|s2
        sync.nop                             null                             {Compacted,A@1}
// DPAS: 8 tokens x 8 rows x 16 values (activations or errors, low or high half of the sub-block).
        dpas.8x8 (8|M0)          r15:f         null:f            r23:hf            r45.0:hf         {$6}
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
        mov (8|M0)               r3.0<1>:f     r211.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r13.0<1>:f    r212.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,A@1}
// DPAS: 8 tokens x 8 rows x 16 values (activations or errors, low or high half of the sub-block).
        dpas.8x8 (8|M0)          r15:f         r15:f             r31:hf            r53.0:hf         {$6}
        mul (8|M0)               acc0.0<1>:f   r130.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,F@2}
        mul (8|M0)               acc1.0<1>:f   -r133.0<1;1,0>:f  r13.0<1;1,0>:f   {Compacted,F@2}
// DPAS: 8 tokens x 8 rows x 16 values (activations or errors, low or high half of the sub-block).
        dpas.8x8 (8|M0)          r15:f         r15:f             r23:hf            r61.0:hf         {$6}
// DPAS: 8 tokens x 8 rows x 16 values (activations or errors, low or high half of the sub-block).
        dpas.8x8 (8|M0)          r15:f         r15:f             r31:hf            r69.0:hf         {$6}
        mad (8|M0)               acc2.0<1>:f   r88.0<1;0>:f      acc0.0<1;0>:f     r15.0<1>:f       {Compacted,$6.dst}
        mad (8|M0)               acc3.0<1>:f   r89.0<1;0>:f      acc0.0<1;0>:f     r16.0<1>:f       {Compacted}
        mad (8|M0)               acc4.0<1>:f   r90.0<1;0>:f      acc0.0<1;0>:f     r17.0<1>:f       {Compacted}
        mad (8|M0)               acc5.0<1>:f   r91.0<1;0>:f      acc0.0<1;0>:f     r18.0<1>:f       {Compacted}
        mad (8|M0)               acc6.0<1>:f   r92.0<1;0>:f      acc0.0<1;0>:f     r19.0<1>:f       {Compacted}
        mad (8|M0)               acc7.0<1>:f   r93.0<1;0>:f      acc0.0<1;0>:f     r20.0<1>:f       {Compacted}
        mad (8|M0)               r11.0<1>:f    r94.0<1;0>:f      acc0.0<1;0>:f     r21.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r95.0<1;0>:f      acc0.0<1;0>:f     r22.0<1>:f       {Compacted}
        mad (8|M0)               r88.0<1>:f    acc2.0<1;0>:f     acc1.0<1;0>:f     r199.0<1>:f     
        mad (8|M0)               r89.0<1>:f    acc3.0<1;0>:f     acc1.0<1;0>:f     r200.0<1>:f     
        mad (8|M0)               r90.0<1>:f    acc4.0<1;0>:f     acc1.0<1;0>:f     r201.0<1>:f     
        mad (8|M0)               r91.0<1>:f    acc5.0<1;0>:f     acc1.0<1;0>:f     r202.0<1>:f     
        mad (8|M0)               r92.0<1>:f    acc6.0<1;0>:f     acc1.0<1;0>:f     r203.0<1>:f     
        mad (8|M0)               r93.0<1>:f    acc7.0<1;0>:f     acc1.0<1;0>:f     r204.0<1>:f     
        mad (8|M0)               r94.0<1>:f    r11.0<1;0>:f      acc1.0<1;0>:f     r205.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r95.0<1>:f    acc0.0<1;0>:f     acc1.0<1;0>:f     r206.0<1>:f     
L14544:
        join (8|M0)                          L17000                                
L14560:
// Skip a column tile past n.
(~f0.0) goto (8|M0)                          L16928                  L16928                
L14576:
(f1.1)  goto (8|M0)                          L14752                  L14752                
L14592:
        shr (8|M0)               acc0.0<1>:ud  r196.0<1;1,0>:ud  r122.3<0;1,0>:d  {A@1}
        shr (8|M0)               acc2.0<1>:ud  r197.0<1;1,0>:ud  r122.3<0;1,0>:d 
        shr (8|M0)               acc4.0<1>:ud  r195.0<1;1,0>:ud  r122.3<0;1,0>:d 
        shr (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud  2:w              
        shr (8|M0)               r5.0<1>:ud    acc2.0<1;1,0>:ud  2:w              
        and (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     48:w               {Compacted,I@2}
        and (8|M0)               r5.0<1>:d     r5.0<1;1,0>:d     48:w               {Compacted,I@2}
        bfn.0xF8 (8|M0)          r213.0<1>:ud  acc4.0<1;0>:ud    r121.7<0;0>:ud    r4.0<1>:ud       {I@2} // s0&s1|s2
        shr (8|M0)               acc0.0<1>:ud  acc4.0<1;1,0>:ud  4:w              
        bfn.0xF8 (8|M0)          r214.0<1>:ud  acc0.0<1;0>:ud    r121.7<0;0>:ud    r5.0<1>:ud       {I@3} // s0&s1|s2
        goto (8|M0)                          L14752                  L14816                
L14752:
        join (8|M0)                          L14816                                
L14768:
        shr (8|M0)               r3.0<1>:ud    r196.0<1;1,0>:ud  r122.2<0;1,0>:d 
        shr (8|M0)               r4.0<1>:ud    r197.0<1;1,0>:ud  r122.2<0;1,0>:d 
        and (8|M0)               r213.0<1>:d   r3.0<1;1,0>:d     63:w               {Compacted,I@2}
        and (8|M0)               r214.0<1>:d   r4.0<1;1,0>:d     63:w               {Compacted,I@2}
L14816:
        join (8|M0)                          L16928                                
L14832:
        addc (8|M0)              r3.0<1>:ud    r176.0<1;1,0>:ud  r122.4<0;1,0>:ud {AccWrEn,Compacted}
// Load the tile's 32 bytes of fifth bits.
        send.ugm (8|M0)          r23      r178    null:0  0x0            0x04804580           {$7} // wr:2+0, rd:8; load.ugm.d32x8.a64
        mov (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M0)               r6.1<2>:ud    r4.0<1;1,0>:ud    r177.0<1;1,0>:ud {Compacted,I@1}
        mov (8|M0)               r6.0<2>:d     r3.0<1;1,0>:d                   
// Load the tile's 32 nibble bytes of the sub-block pair.
        send.ugm (8|M0)          r8       r6      null:0  0x0            0x04804580           {A@1,$8} // wr:2+0, rd:8; load.ugm.d32x8.a64
        shr (8|M0)               r31.0<1>:ud   r23.0<1;1,0>:ud   r122.1<0;1,0>:d  {$7.dst}
        shr (8|M0)               r3.0<1>:ud    r25.0<1;1,0>:ud   r122.1<0;1,0>:d 
        shr (8|M0)               r4.0<1>:ud    r24.0<1;1,0>:ud   r122.1<0;1,0>:d 
        shr (8|M0)               r6.0<1>:ud    r26.0<1;1,0>:ud   r122.1<0;1,0>:d  {$8.src}
        shr (8|M0)               r7.0<1>:ud    r27.0<1;1,0>:ud   r122.1<0;1,0>:d 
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
        shr (8|M0)               acc0.0<1>:ud  r8.0<1;1,0>:ud    r122.5<0;1,0>:d  {$8.dst}
        shr (8|M0)               acc2.0<1>:ud  r10.0<1;1,0>:ud   r122.5<0;1,0>:d 
        shr (8|M0)               acc4.0<1>:ud  r9.0<1;1,0>:ud    r122.5<0;1,0>:d 
        shr (8|M0)               acc6.0<1>:ud  r11.0<1;1,0>:ud   r122.5<0;1,0>:d 
        shr (8|M0)               r22.0<1>:ud   r15.0<1;1,0>:ud   r122.5<0;1,0>:d 
        bfn.0xF8 (8|M0)          r31.0<1>:ud   acc0.0<1;0>:ud    r121.6<0;0>:ud    r31.0<1>:ud      {I@7} // s0&s1|s2
        bfn.0xF8 (8|M0)          r9.0<1>:ud    acc2.0<1;0>:ud    r121.6<0;0>:ud    r3.0<1>:ud       {I@7} // s0&s1|s2
        bfn.0xF8 (8|M0)          r8.0<1>:ud    acc4.0<1;0>:ud    r121.6<0;0>:ud    r4.0<1>:ud       {I@7} // s0&s1|s2
        shr (8|M0)               acc0.0<1>:ud  r12.0<1;1,0>:ud   r122.5<0;1,0>:d 
        bfn.0xF8 (8|M0)          r10.0<1>:ud   acc6.0<1;0>:ud    r121.6<0;0>:ud    r6.0<1>:ud       {I@7} // s0&s1|s2
        mov (8|M0)               r3.0<4>:ub    r31.3<4;1,0>:ub                  {I@5}
        mov (8|M0)               r5.0<4>:ub    r31.2<4;1,0>:ub                 
        mov (8|M0)               r15.0<4>:ub   r31.1<4;1,0>:ub                 
        mov (8|M0)               r6.0<4>:ub    r8.1<4;1,0>:ub                   {I@6}
        shr (8|M0)               r32.0<1>:ud   r28.0<1;1,0>:ud   r122.1<0;1,0>:d 
        mov (8|M0)               r4.0<2>:hf    r3.0<4;1,0>:ub                   {I@5}
        mov (8|M0)               r3.0<4>:ub    r9.1<4;1,0>:ub                   {F@1}
        shr (8|M0)               r33.0<1>:ud   r29.0<1;1,0>:ud   r122.1<0;1,0>:d 
        mov (8|M0)               r24.0<2>:hf   r5.0<4;1,0>:ub                   {I@6}
        mov (8|M0)               r16.0<4>:ub   r8.2<4;1,0>:ub                  
        bfn.0xF8 (8|M0)          r11.0<1>:ud   acc0.0<1;0>:ud    r121.6<0;0>:ud    r7.0<1>:ud       // s0&s1|s2
        mov (8|M0)               r35.0<2>:hf   r15.0<4;1,0>:ub                  {I@7}
        mov (8|M0)               r24.1<2>:uw   r4.0<2;1,0>:uw                   {F@2}
        shr (8|M0)               r34.0<1>:ud   r30.0<1;1,0>:ud   r122.1<0;1,0>:d 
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
        shr (8|M0)               acc0.0<1>:ud  r13.0<1;1,0>:ud   r122.5<0;1,0>:d 
        shr (8|M0)               acc2.0<1>:ud  r14.0<1;1,0>:ud   r122.5<0;1,0>:d 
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
        bfn.0xF8 (8|M0)          r12.0<1>:ud   acc0.0<1;0>:ud    r121.6<0;0>:ud    r32.0<1>:ud      {I@7} // s0&s1|s2
        bfn.0xF8 (8|M0)          r13.0<1>:ud   acc2.0<1;0>:ud    r121.6<0;0>:ud    r33.0<1>:ud      {I@7} // s0&s1|s2
        bfn.0xF8 (8|M0)          r14.0<1>:ud   r22.0<1;0>:ud     r121.6<0;0>:ud    r34.0<1>:ud      {I@7} // s0&s1|s2
        sync.nop                             null                             {Compacted,A@1}
// DPAS: 8 tokens x 8 rows x 16 values (activations or errors, low or high half of the sub-block).
        dpas.8x8 (8|M0)          r15:f         null:f            r23:hf            r45.0:hf         {$9}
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
        mov (8|M0)               r3.0<1>:f     r213.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r13.0<1>:f    r214.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,A@1}
// DPAS: 8 tokens x 8 rows x 16 values (activations or errors, low or high half of the sub-block).
        dpas.8x8 (8|M0)          r15:f         r15:f             r31:hf            r53.0:hf         {$9}
        mul (8|M0)               acc0.0<1>:f   r129.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,F@2}
        mul (8|M0)               acc1.0<1>:f   -r132.0<1;1,0>:f  r13.0<1;1,0>:f   {Compacted,F@2}
// DPAS: 8 tokens x 8 rows x 16 values (activations or errors, low or high half of the sub-block).
        dpas.8x8 (8|M0)          r15:f         r15:f             r23:hf            r61.0:hf         {$9}
// DPAS: 8 tokens x 8 rows x 16 values (activations or errors, low or high half of the sub-block).
        dpas.8x8 (8|M0)          r15:f         r15:f             r31:hf            r69.0:hf         {$9}
        mad (8|M0)               acc2.0<1>:f   r80.0<1;0>:f      acc0.0<1;0>:f     r15.0<1>:f       {Compacted,$9.dst}
        mad (8|M0)               acc3.0<1>:f   r81.0<1;0>:f      acc0.0<1;0>:f     r16.0<1>:f       {Compacted}
        mad (8|M0)               acc4.0<1>:f   r82.0<1;0>:f      acc0.0<1;0>:f     r17.0<1>:f       {Compacted}
        mad (8|M0)               acc5.0<1>:f   r83.0<1;0>:f      acc0.0<1;0>:f     r18.0<1>:f       {Compacted}
        mad (8|M0)               acc6.0<1>:f   r84.0<1;0>:f      acc0.0<1;0>:f     r19.0<1>:f       {Compacted}
        mad (8|M0)               acc7.0<1>:f   r85.0<1;0>:f      acc0.0<1;0>:f     r20.0<1>:f       {Compacted}
        mad (8|M0)               r11.0<1>:f    r86.0<1;0>:f      acc0.0<1;0>:f     r21.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r87.0<1;0>:f      acc0.0<1;0>:f     r22.0<1>:f       {Compacted}
        mad (8|M0)               r80.0<1>:f    acc2.0<1;0>:f     acc1.0<1;0>:f     r199.0<1>:f     
        mad (8|M0)               r81.0<1>:f    acc3.0<1;0>:f     acc1.0<1;0>:f     r200.0<1>:f     
        mad (8|M0)               r82.0<1>:f    acc4.0<1;0>:f     acc1.0<1;0>:f     r201.0<1>:f     
        mad (8|M0)               r83.0<1>:f    acc5.0<1;0>:f     acc1.0<1;0>:f     r202.0<1>:f     
        mad (8|M0)               r84.0<1>:f    acc6.0<1;0>:f     acc1.0<1;0>:f     r203.0<1>:f     
        mad (8|M0)               r85.0<1>:f    acc7.0<1;0>:f     acc1.0<1;0>:f     r204.0<1>:f     
        mad (8|M0)               r86.0<1>:f    r11.0<1;0>:f      acc1.0<1;0>:f     r205.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r87.0<1>:f    acc0.0<1;0>:f     acc1.0<1;0>:f     r206.0<1>:f     
L16928:
        join (8|M0)                          L17000                                
L16944:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r122.1<0;1,0>:ud  0x7:uw             
(~f1.1) goto (8|M0)                          L17000                  L17000                
L16976:
(W)     add (1|M0)               r122.1<1>:d   r122.1<0;1,0>:d   1:w               {Compacted}
// Next sub-block.
(W)     jmpi                                 L3696                                
L17000:
        join (8|M0)                          L17056                                
L17016:
(W)     add (1|M0)               r121.3<1>:d   r121.3<0;1,0>:d   1:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r121.3<0;1,0>:ud  r77.3<0;1,0>:ud  {I@1}
// Next block.
(f1.1)  goto.b (8|M0)                        L17056                  L2008                
L17056:
        join (8|M0)                          L23832                                
L17072:
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r2.0<0;1,0>:d     r77.0<0;1,0>:d  
(~f1.1) cmp (8|M0)    (ge)f1.1   null<1>:ud    r79.0<1;1,0>:ud   r2.2<0;1,0>:ud  
(f1.1)  goto (8|M0)                          L18720                  L18720                
L17120:
        shl (8|M0)               r3.0<1>:d     r79.0<1;1,0>:d    2:w               {Compacted}
        shr (8|M0)               r4.0<1>:ud    r79.0<1;1,0>:ud   30:w              
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r77.2<0;1,0>:ud   0x1:uw             
        addc (8|M0)              r215.0<1>:ud  r3.0<1;1,0>:ud    r1.6<0;1,0>:ud   {AccWrEn,Compacted,A@1}
        add3 (8|M0)              r216.0<1>:ud  acc0.0<1;0>:ud    r4.0<1;0>:ud      r1.7<0>:ud       {I@3}
(W)     mul (1|M0)               acc0.0<1>:ud  r77.0<0;1,0>:ud   r2.4<0;1,0>:uw  
(W)     mach (1|M0)              r6.0<1>:ud    r77.0<0;1,0>:ud   r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r2.5<1>:d     r6.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r2.3<1>:d     r5.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.4<1>:ud    r5.0<0;1,0>:ud    30:w              
        addc (8|M0)              r8.0<1>:ud    r215.0<1;1,0>:ud  r2.3<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r7.0<1>:d     r2.5<0;1,0>:d     r2.4<0;1,0>:d    {I@2}
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r10.1<2>:ud   r9.0<1;0>:ud      r216.0<1;0>:ud    r7.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r8.0<1;1,0>:d                   
// Store y[token * n + row] for one live token of a tile.
        send.ugm (8|M0)          null     r10     r104:1  0x0            0x04000584           {A@1,$10} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.0) goto (8|M0)                          L18720                  L18720                
L17352:
(W)     add (1|M0)               r2.3<1>:d     r77.0<0;1,0>:d    1:w               {Compacted}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r77.2<0;1,0>:d    2:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r215.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$10.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r216.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token of a tile.
        send.ugm (8|M0)          null     r10     r105:1  0x0            0x04000584           {A@1,$11} // wr:2+1, rd:0; store.ugm.d32.a64
(f0.1)  goto (8|M0)                          L18720                  L18720                
L17552:
(W)     add (1|M0)               r2.3<1>:d     r77.0<0;1,0>:d    2:w               {Compacted}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r77.2<0;1,0>:ud   0x3:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r215.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$11.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r216.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token of a tile.
        send.ugm (8|M0)          null     r10     r106:1  0x0            0x04000584           {A@1,$12} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.0) goto (8|M0)                          L18720                  L18720                
L17752:
(W)     add (1|M0)               r2.3<1>:d     r77.0<0;1,0>:d    3:w               {Compacted}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r77.2<0;1,0>:d    4:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r215.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$12.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r216.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token of a tile.
        send.ugm (8|M0)          null     r10     r107:1  0x0            0x04000584           {A@1,$13} // wr:2+1, rd:0; store.ugm.d32.a64
(f1.1)  goto (8|M0)                          L18720                  L18720                
L17952:
(W)     add (1|M0)               r2.3<1>:d     r77.0<0;1,0>:d    4:w               {Compacted}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r77.2<0;1,0>:ud   0x5:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r215.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$13.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r216.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token of a tile.
        send.ugm (8|M0)          null     r10     r108:1  0x0            0x04000584           {A@1,$14} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.0) goto (8|M0)                          L18720                  L18720                
L18152:
(W)     add (1|M0)               r2.3<1>:d     r77.0<0;1,0>:d    5:w               {Compacted}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r77.2<0;1,0>:d    6:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r215.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$14.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r216.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token of a tile.
        send.ugm (8|M0)          null     r10     r109:1  0x0            0x04000584           {A@1,$15} // wr:2+1, rd:0; store.ugm.d32.a64
(f0.1)  goto (8|M0)                          L18720                  L18720                
L18352:
(W)     add (1|M0)               r2.3<1>:d     r77.0<0;1,0>:d    6:w               {Compacted}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r77.2<0;1,0>:ud   0x7:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r215.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$15.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r216.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token of a tile.
        send.ugm (8|M0)          null     r10     r110:1  0x0            0x04000584           {A@1,$0} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.0) goto (8|M0)                          L18720                  L18720                
L18552:
(W)     add (1|M0)               r2.3<1>:d     r77.0<0;1,0>:d    7:w               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r215.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$0.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r216.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token of a tile.
        send.ugm (8|M0)          null     r10     r111:1  0x0            0x04000584           {A@1,$1} // wr:2+1, rd:0; store.ugm.d32.a64
L18720:
        join (8|M0)                          L23832                                
L18736:
(W)     or (1|M0)                r2.3<1>:d     r77.1<0;1,0>:d    8:w              
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r2.0<0;1,0>:d     r77.0<0;1,0>:d  
        add (8|M0)               r217.0<1>:d   r2.3<0;1,0>:d     r78.0<1;1,0>:d   {Compacted,I@2}
(~f1.0) cmp (8|M0)    (ge)f1.0   null<1>:ud    r217.0<1;1,0>:ud  r2.2<0;1,0>:ud   {I@1}
(f1.0)  goto (8|M0)                          L20424                  L20424                
L18808:
        shl (8|M0)               r3.0<1>:d     r217.0<1;1,0>:d   2:w               {Compacted}
        shr (8|M0)               r4.0<1>:ud    r217.0<1;1,0>:ud  30:w              
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r77.2<0;1,0>:ud   0x1:uw             
        addc (8|M0)              r218.0<1>:ud  r3.0<1;1,0>:ud    r1.6<0;1,0>:ud   {AccWrEn,Compacted,I@3}
        add3 (8|M0)              r219.0<1>:ud  acc0.0<1;0>:ud    r4.0<1;0>:ud      r1.7<0>:ud       {I@3}
(W)     mul (1|M0)               acc0.0<1>:ud  r77.0<0;1,0>:ud   r2.4<0;1,0>:uw  
(W)     mach (1|M0)              r6.0<1>:ud    r77.0<0;1,0>:ud   r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r2.5<1>:d     r6.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r2.3<1>:d     r5.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.4<1>:ud    r5.0<0;1,0>:ud    30:w              
        addc (8|M0)              r8.0<1>:ud    r218.0<1;1,0>:ud  r2.3<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r7.0<1>:d     r2.5<0;1,0>:d     r2.4<0;1,0>:d    {I@2}
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.allrd                           ($0,$1,$10,$11,$12,$13,$14,$15)                
        add3 (8|M0)              r10.1<2>:ud   r9.0<1;0>:ud      r219.0<1;0>:ud    r7.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r8.0<1;1,0>:d                   
// Store y[token * n + row] for one live token of a tile.
        send.ugm (8|M0)          null     r10     r96:1   0x0            0x04000584           {A@1,$2} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.1) goto (8|M0)                          L20424                  L20424                
L19056:
(W)     add (1|M0)               r2.3<1>:d     r77.0<0;1,0>:d    1:w               {Compacted}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r77.2<0;1,0>:d    2:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r218.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$2.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r219.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token of a tile.
        send.ugm (8|M0)          null     r10     r97:1   0x0            0x04000584           {A@1,$4} // wr:2+1, rd:0; store.ugm.d32.a64
(f1.0)  goto (8|M0)                          L20424                  L20424                
L19256:
(W)     add (1|M0)               r2.3<1>:d     r77.0<0;1,0>:d    2:w               {Compacted}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r77.2<0;1,0>:ud   0x3:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r218.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$4.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r219.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token of a tile.
        send.ugm (8|M0)          null     r10     r98:1   0x0            0x04000584           {A@1,$5} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.1) goto (8|M0)                          L20424                  L20424                
L19456:
(W)     add (1|M0)               r2.3<1>:d     r77.0<0;1,0>:d    3:w               {Compacted}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r77.2<0;1,0>:d    4:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r218.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$5.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r219.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token of a tile.
        send.ugm (8|M0)          null     r10     r99:1   0x0            0x04000584           {A@1,$6} // wr:2+1, rd:0; store.ugm.d32.a64
(f0.0)  goto (8|M0)                          L20424                  L20424                
L19656:
(W)     add (1|M0)               r2.3<1>:d     r77.0<0;1,0>:d    4:w               {Compacted}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r77.2<0;1,0>:ud   0x5:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r218.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$6.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r219.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token of a tile.
        send.ugm (8|M0)          null     r10     r100:1  0x0            0x04000584           {A@1,$7} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.1) goto (8|M0)                          L20424                  L20424                
L19856:
(W)     add (1|M0)               r2.3<1>:d     r77.0<0;1,0>:d    5:w               {Compacted}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r77.2<0;1,0>:d    6:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r218.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$7.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r219.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token of a tile.
        send.ugm (8|M0)          null     r10     r101:1  0x0            0x04000584           {A@1,$8} // wr:2+1, rd:0; store.ugm.d32.a64
(f1.0)  goto (8|M0)                          L20424                  L20424                
L20056:
(W)     add (1|M0)               r2.3<1>:d     r77.0<0;1,0>:d    6:w               {Compacted}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r77.2<0;1,0>:ud   0x7:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r218.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$8.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r219.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token of a tile.
        send.ugm (8|M0)          null     r10     r102:1  0x0            0x04000584           {A@1,$9} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.1) goto (8|M0)                          L20424                  L20424                
L20256:
(W)     add (1|M0)               r2.3<1>:d     r77.0<0;1,0>:d    7:w               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r218.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$9.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r219.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token of a tile.
        send.ugm (8|M0)          null     r10     r103:1  0x0            0x04000584           {A@1,$3} // wr:2+1, rd:0; store.ugm.d32.a64
L20424:
        join (8|M0)                          L23832                                
L20440:
(W)     or (1|M0)                r2.3<1>:d     r77.1<0;1,0>:d    16:w              
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r2.0<0;1,0>:d     r77.0<0;1,0>:d  
        add (8|M0)               r220.0<1>:d   r2.3<0;1,0>:d     r78.0<1;1,0>:d   {Compacted,I@2}
(~f0.1) cmp (8|M0)    (ge)f0.1   null<1>:ud    r220.0<1;1,0>:ud  r2.2<0;1,0>:ud   {I@1}
(f0.1)  goto (8|M0)                          L22128                  L22128                
L20512:
        shl (8|M0)               r3.0<1>:d     r220.0<1;1,0>:d   2:w               {Compacted}
        shr (8|M0)               r4.0<1>:ud    r220.0<1;1,0>:ud  30:w              
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r77.2<0;1,0>:ud   0x1:uw             
        addc (8|M0)              r221.0<1>:ud  r3.0<1;1,0>:ud    r1.6<0;1,0>:ud   {AccWrEn,Compacted,I@3}
        add3 (8|M0)              r222.0<1>:ud  acc0.0<1;0>:ud    r4.0<1;0>:ud      r1.7<0>:ud       {I@3}
(W)     mul (1|M0)               acc0.0<1>:ud  r77.0<0;1,0>:ud   r2.4<0;1,0>:uw  
(W)     mach (1|M0)              r6.0<1>:ud    r77.0<0;1,0>:ud   r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r2.5<1>:d     r6.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r2.3<1>:d     r5.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.4<1>:ud    r5.0<0;1,0>:ud    30:w              
        addc (8|M0)              r8.0<1>:ud    r221.0<1;1,0>:ud  r2.3<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r7.0<1>:d     r2.5<0;1,0>:d     r2.4<0;1,0>:d    {I@2}
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.allrd                           null                            
        add3 (8|M0)              r10.1<2>:ud   r9.0<1;0>:ud      r222.0<1;0>:ud    r7.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r8.0<1;1,0>:d                   
// Store y[token * n + row] for one live token of a tile.
        send.ugm (8|M0)          null     r10     r88:1   0x0            0x04000584           {A@1,$10} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.0) goto (8|M0)                          L22128                  L22128                
L20760:
(W)     add (1|M0)               r2.3<1>:d     r77.0<0;1,0>:d    1:w               {Compacted}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r77.2<0;1,0>:d    2:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r221.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$10.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r222.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token of a tile.
        send.ugm (8|M0)          null     r10     r89:1   0x0            0x04000584           {A@1,$11} // wr:2+1, rd:0; store.ugm.d32.a64
(f1.1)  goto (8|M0)                          L22128                  L22128                
L20960:
(W)     add (1|M0)               r2.3<1>:d     r77.0<0;1,0>:d    2:w               {Compacted}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r77.2<0;1,0>:ud   0x3:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r221.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$11.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r222.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token of a tile.
        send.ugm (8|M0)          null     r10     r90:1   0x0            0x04000584           {A@1,$12} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.0) goto (8|M0)                          L22128                  L22128                
L21160:
(W)     add (1|M0)               r2.3<1>:d     r77.0<0;1,0>:d    3:w               {Compacted}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r77.2<0;1,0>:d    4:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r221.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$12.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r222.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token of a tile.
        send.ugm (8|M0)          null     r10     r91:1   0x0            0x04000584           {A@1,$13} // wr:2+1, rd:0; store.ugm.d32.a64
(f0.1)  goto (8|M0)                          L22128                  L22128                
L21360:
(W)     add (1|M0)               r2.3<1>:d     r77.0<0;1,0>:d    4:w               {Compacted}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r77.2<0;1,0>:ud   0x5:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r221.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$13.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r222.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token of a tile.
        send.ugm (8|M0)          null     r10     r92:1   0x0            0x04000584           {A@1,$14} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.0) goto (8|M0)                          L22128                  L22128                
L21560:
(W)     add (1|M0)               r2.3<1>:d     r77.0<0;1,0>:d    5:w               {Compacted}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r77.2<0;1,0>:d    6:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r221.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$14.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r222.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token of a tile.
        send.ugm (8|M0)          null     r10     r93:1   0x0            0x04000584           {A@1,$15} // wr:2+1, rd:0; store.ugm.d32.a64
(f1.1)  goto (8|M0)                          L22128                  L22128                
L21760:
(W)     add (1|M0)               r2.3<1>:d     r77.0<0;1,0>:d    6:w               {Compacted}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r77.2<0;1,0>:ud   0x7:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r221.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$15.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r222.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token of a tile.
        send.ugm (8|M0)          null     r10     r94:1   0x0            0x04000584           {A@1,$0} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.0) goto (8|M0)                          L22128                  L22128                
L21960:
(W)     add (1|M0)               r2.3<1>:d     r77.0<0;1,0>:d    7:w               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r221.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$0.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r222.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token of a tile.
        send.ugm (8|M0)          null     r10     r95:1   0x0            0x04000584           {A@1,$1} // wr:2+1, rd:0; store.ugm.d32.a64
L22128:
        join (8|M0)                          L23832                                
L22144:
(W)     or (1|M0)                r2.3<1>:d     r77.1<0;1,0>:d    24:w              
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r2.0<0;1,0>:d     r77.0<0;1,0>:d  
        add (8|M0)               r223.0<1>:d   r2.3<0;1,0>:d     r78.0<1;1,0>:d   {Compacted,I@2}
(~f0.0) cmp (8|M0)    (ge)f0.0   null<1>:ud    r223.0<1;1,0>:ud  r2.2<0;1,0>:ud   {I@1}
(f0.0)  goto (8|M0)                          L23832                  L23832                
L22216:
        shl (8|M0)               r3.0<1>:d     r223.0<1;1,0>:d   2:w               {Compacted}
        shr (8|M0)               r4.0<1>:ud    r223.0<1;1,0>:ud  30:w              
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r77.2<0;1,0>:ud   0x1:uw             
        addc (8|M0)              r224.0<1>:ud  r3.0<1;1,0>:ud    r1.6<0;1,0>:ud   {AccWrEn,Compacted,I@3}
        add3 (8|M0)              r225.0<1>:ud  acc0.0<1;0>:ud    r4.0<1;0>:ud      r1.7<0>:ud       {I@3}
(W)     mul (1|M0)               acc0.0<1>:ud  r77.0<0;1,0>:ud   r2.4<0;1,0>:uw  
(W)     mach (1|M0)              r6.0<1>:ud    r77.0<0;1,0>:ud   r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r2.5<1>:d     r6.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r2.3<1>:d     r5.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.4<1>:ud    r5.0<0;1,0>:ud    30:w              
        addc (8|M0)              r8.0<1>:ud    r224.0<1;1,0>:ud  r2.3<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r7.0<1>:d     r2.5<0;1,0>:d     r2.4<0;1,0>:d    {I@2}
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.allrd                           null                            
        add3 (8|M0)              r10.1<2>:ud   r9.0<1;0>:ud      r225.0<1;0>:ud    r7.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r8.0<1;1,0>:d                   
// Store y[token * n + row] for one live token of a tile.
        send.ugm (8|M0)          null     r10     r80:1   0x0            0x04000584           {A@1,$2} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.1) goto (8|M0)                          L23832                  L23832                
L22464:
(W)     add (1|M0)               r2.3<1>:d     r77.0<0;1,0>:d    1:w               {Compacted}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r77.2<0;1,0>:d    2:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r224.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$2.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r225.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token of a tile.
        send.ugm (8|M0)          null     r10     r81:1   0x0            0x04000584           {A@1,$4} // wr:2+1, rd:0; store.ugm.d32.a64
(f0.0)  goto (8|M0)                          L23832                  L23832                
L22664:
(W)     add (1|M0)               r2.3<1>:d     r77.0<0;1,0>:d    2:w               {Compacted}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r77.2<0;1,0>:ud   0x3:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r224.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$4.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r225.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token of a tile.
        send.ugm (8|M0)          null     r10     r82:1   0x0            0x04000584           {A@1,$5} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.1) goto (8|M0)                          L23832                  L23832                
L22864:
(W)     add (1|M0)               r2.3<1>:d     r77.0<0;1,0>:d    3:w               {Compacted}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r77.2<0;1,0>:d    4:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r224.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$5.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r225.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token of a tile.
        send.ugm (8|M0)          null     r10     r83:1   0x0            0x04000584           {A@1,$6} // wr:2+1, rd:0; store.ugm.d32.a64
(f1.0)  goto (8|M0)                          L23832                  L23832                
L23064:
(W)     add (1|M0)               r2.3<1>:d     r77.0<0;1,0>:d    4:w               {Compacted}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r77.2<0;1,0>:ud   0x5:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r224.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$6.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r225.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token of a tile.
        send.ugm (8|M0)          null     r10     r84:1   0x0            0x04000584           {A@1,$7} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.1) goto (8|M0)                          L23832                  L23832                
L23264:
(W)     add (1|M0)               r2.3<1>:d     r77.0<0;1,0>:d    5:w               {Compacted}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r77.2<0;1,0>:d    6:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r224.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$7.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r225.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token of a tile.
        send.ugm (8|M0)          null     r10     r85:1   0x0            0x04000584           {A@1,$8} // wr:2+1, rd:0; store.ugm.d32.a64
(f0.0)  goto (8|M0)                          L23832                  L23832                
L23464:
(W)     add (1|M0)               r2.3<1>:d     r77.0<0;1,0>:d    6:w               {Compacted}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r77.2<0;1,0>:ud   0x7:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r224.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$8.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r225.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token of a tile.
        send.ugm (8|M0)          null     r10     r86:1   0x0            0x04000584           {A@1,$9} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.1) goto (8|M0)                          L23832                  L23832                
L23664:
(W)     add (1|M0)               r2.3<1>:d     r77.0<0;1,0>:d    7:w               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r224.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$9.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r225.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token of a tile.
        send.ugm (8|M0)          null     r10     r87:1   0x0            0x04000584           {A@1,$10} // wr:2+1, rd:0; store.ugm.d32.a64
L23832:
        join (8|M0)                          L23848                                
L23848:
(W)     mov (8|M0)               r255.0<1>:f   r44.0<1;1,0>:f                   {Compacted}
// End of thread.
(W)     send.gtwy (1|M0)         null     r255    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L23872:
(W)     mov (16|M0)              null<1>:ud    0xFE81C858:ud                             
(W)     mov (16|M0)              null<1>:ud    0xE4BE5F87:ud                             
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
