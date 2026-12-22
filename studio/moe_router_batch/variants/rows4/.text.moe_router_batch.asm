// rows4: four rows and eight tokens a subgroup (grid x = ceil(n / 32)), instead of two rows.
// Compiled by ocloc from the baseline moe_router_batch.cl with -DR=4 -DT=8; not hand-edited.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r120.0<1>:ud  r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     shl (1|M0)               r31.1<1>:d    r120.6<0;1,0>:d   3:w               {A@1}
(W)     shl (1|M0)               r2.2<1>:d     r120.1<0;1,0>:d   5:w               {$0.dst}
(W)     shl (1|M0)               r2.3<1>:d     r120.8<0;1,0>:ub  2:w              
(W)     cmp (16|M0)   (lt)f0.0   null<1>:d     r31.1<0;1,0>:ud   r1.6<0;1,0>:ud   {I@3}
(W)     and (1|M0)               r33.5<1>:d    r2.0<0;1,0>:d     2147483647:d              
(W)     add (1|M0)               r33.6<1>:d    r2.2<0;1,0>:d     r2.3<0;1,0>:d    {I@3}
(W&f0.0) cmp (16|M0)  (lt)f0.0   null<1>:d     r33.6<0;1,0>:ud   r33.5<0;1,0>:ud  {I@1}
(~f0.0) goto (16|M0)                         L17968                  L17968                
L224:
(W)     add (1|M0)               r2.2<1>:d     r33.5<0;1,0>:d    -1:w              
(W)     or (1|M0)                r123.1<1>:d   r33.6<0;1,0>:d    1:w              
(W)     sel (1|M0)    (lt)f0.0   r2.3<1>:ud    r33.6<0;1,0>:ud   r2.2<0;1,0>:ud   {I@2}
(W)     sel (1|M0)    (lt)f0.0   r5.0<1>:ud    r123.1<0;1,0>:ud  r2.2<0;1,0>:ud   {I@2}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r1.14<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r1.7<0;1,0>:ud   {AccWrEn}
(W)     or (1|M0)                r123.2<1>:d   r33.6<0;1,0>:d    2:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r5.0<0;1,0>:ud    r1.14<0;1,0>:uw  {I@5}
(W)     sel (1|M0)    (lt)f0.0   r2.3<1>:ud    r123.2<0;1,0>:ud  r2.2<0;1,0>:ud   {I@3}
(W)     mach (1|M0)              r7.0<1>:ud    r5.0<0;1,0>:ud    r1.7<0;1,0>:ud   {AccWrEn}
(W)     or (1|M0)                r123.3<1>:d   r33.6<0;1,0>:d    3:w              
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r1.14<0;1,0>:uw  {I@4}
(W)     mov (1|M0)               r33.4<1>:ud   r3.0<0;1,0>:ud                  
(W)     mach (1|M0)              r9.0<1>:ud    r2.3<0;1,0>:ud    r1.7<0;1,0>:ud   {AccWrEn}
(W)     sel (1|M0)    (lt)f0.0   r3.0<1>:ud    r123.3<0;1,0>:ud  r2.2<0;1,0>:ud   {I@5}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r3.0<0;1,0>:ud    r1.14<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r5.0<1>:ud    r3.0<0;1,0>:ud    r1.7<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r33.3<1>:d    r4.0<0;1,0>:d                   
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r31.1<0;1,0>:ud   r1.14<0;1,0>:uw 
(W)     cmp (16|M0)   (eq)f1.0   null<1>:d     r1.7<0;1,0>:d     0:w              
(W)     mov (1|M0)               r33.1<1>:d    r7.0<0;1,0>:d                   
(W)     mach (1|M0)              r7.0<1>:ud    r31.1<0;1,0>:ud   r1.7<0;1,0>:ud   {AccWrEn}
(W)     mov (8|M0)               r121.0<1>:w   0x76543210:v                              
(W)     mov (1|M0)               r33.2<1>:ud   r6.0<0;1,0>:ud                  
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r31.0<1>:d    r1.6<0;1,0>:d     -r31.1<0;1,0>:d 
(W)     mov (1|M0)               r122.6<1>:d   r1.0<0;1,0>:d                   
(W)     mov (1|M0)               r122.5<1>:d   r1.1<0;1,0>:d                   
(W)     mov (1|M0)               r31.7<1>:d    r9.0<0;1,0>:d                   
(W)     mov (1|M0)               r33.0<1>:f    r8.0<0;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r31.5<1>:d    r5.0<0;1,0>:d                   
(W)     mov (1|M0)               r31.6<1>:ud   r4.0<0;1,0>:ud                  
(W)     mov (1|M0)               r122.7<1>:d   r7.0<0;1,0>:d                    {I@7}
(W)     add (8|M0)               r121.8<1>:w   r121.0<1;1,0>:w   8:w               {I@7}
(W)     mov (1|M0)               r123.0<1>:f   r6.0<0;1,0>:f                    {Compacted,I@7}
(~f1.0) goto (16|M0)                         L1208                  L1208                
L808:
        mov (16|M0)              r110.0<1>:ud  0x0:ud                             
        mov (16|M0)              r108.0<1>:ud  0x0:ud                             
        mov (16|M0)              r106.0<1>:ud  0x0:ud                             
        mov (16|M0)              r104.0<1>:ud  0x0:ud                             
        mov (16|M0)              r102.0<1>:ud  0x0:ud                             
        mov (16|M0)              r100.0<1>:ud  0x0:ud                             
        mov (16|M0)              r98.0<1>:ud   0x0:ud                             
        mov (16|M0)              r96.0<1>:ud   0x0:ud                             
        mov (16|M0)              r94.0<1>:ud   0x0:ud                             
        mov (16|M0)              r92.0<1>:ud   0x0:ud                             
        mov (16|M0)              r90.0<1>:ud   0x0:ud                             
        mov (16|M0)              r88.0<1>:ud   0x0:ud                             
        mov (16|M0)              r86.0<1>:ud   0x0:ud                             
        mov (16|M0)              r84.0<1>:ud   0x0:ud                             
        mov (16|M0)              r82.0<1>:ud   0x0:ud                             
        mov (16|M0)              r80.0<1>:ud   0x0:ud                             
        mov (16|M0)              r78.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r76.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r74.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r72.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r70.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r60.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r58.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r56.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r54.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r52.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r50.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r48.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r112.0<1>:f   0.0:f                               {Compacted}
        mov (16|M0)              r114.0<1>:f   0.0:f                               {Compacted}
        mov (16|M0)              r116.0<1>:f   0.0:f                               {Compacted}
        mov (16|M0)              r118.0<1>:f   0.0:f                               {Compacted}
        goto (16|M0)                         L1208                  L5272                
L1208:
        join (16|M0)                         L5272                                
L1224:
        mov (16|M0)              r4.0<1>:d     r121.0<1;1,0>:uw                
(W)     sel (1|M0)    (lt)f0.0   r2.2<1>:ud    r31.0<0;1,0>:ud   0x8:uw             
(W)     mov (1|M0)               r31.2<1>:f    r1.2<0;1,0>:f                   
        shl (16|M0)              r6.0<1>:d     r4.0<1;1,0>:d     1:w               {Compacted,I@2}
(W)     mov (1|M0)               r31.4<1>:d    r1.3<0;1,0>:d                   
(W)     add (1|M0)               r3.0<1>:d     r2.2<0;1,0>:d     -1:w               {Compacted,I@3}
        shr (16|M0)              r4.0<1>:ud    r4.0<1;1,0>:ud    31:w              
        addc (8|M0)              r46.0<1>:ud   r6.0<1;1,0>:ud    r31.2<0;1,0>:ud  {AccWrEn,Compacted,A@1}
(W)     sel (1|M0)    (lt)f0.0   r3.1<1>:ud    r3.0<0;1,0>:ud    0x2:uw              {I@3}
        add3 (8|M0)              r44.0<1>:ud   acc0.0<1;0>:ud    r4.0<1;0>:ud      r31.4<0>:ud      {I@3}
        addc (8|M8)              r47.0<1>:ud   r7.0<1;1,0>:ud    r31.2<0;1,0>:ud  {AccWrEn}
(W)     sel (1|M0)    (lt)f0.0   r10.0<1>:ud   r3.0<0;1,0>:ud    0x3:uw             
        add3 (8|M8)              r45.0<1>:ud   acc0.0<1;0>:ud    r5.0<1;0>:ud      r31.4<0>:ud     
(W)     mul (1|M0)               acc0.0<1>:ud  r3.1<0;1,0>:ud    r1.14<0;1,0>:uw  {I@5}
(W)     mach (1|M0)              r9.0<1>:ud    r3.1<0;1,0>:ud    r1.7<0;1,0>:ud   {AccWrEn}
(W)     sel (1|M0)    (lt)f0.0   r13.0<1>:ud   r3.0<0;1,0>:ud    0x4:uw             
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r10.0<0;1,0>:ud   r1.14<0;1,0>:uw  {I@6}
(W)     mach (1|M0)              r12.0<1>:ud   r10.0<0;1,0>:ud   r1.7<0;1,0>:ud   {AccWrEn}
(W)     sel (1|M0)    (lt)f0.0   r2.2<1>:ud    r3.0<0;1,0>:ud    0x5:uw             
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r13.0<0;1,0>:ud   r1.14<0;1,0>:uw  {I@6}
(W)     mach (1|M0)              r5.0<1>:ud    r13.0<0;1,0>:ud   r1.7<0;1,0>:ud   {AccWrEn}
(W)     sel (1|M0)    (lt)f0.0   r3.1<1>:ud    r3.0<0;1,0>:ud    0x6:uw             
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.2<0;1,0>:ud    r1.14<0;1,0>:uw  {I@6}
(W)     mach (1|M0)              r7.0<1>:ud    r2.2<0;1,0>:ud    r1.7<0;1,0>:ud   {AccWrEn}
(W)     sel (1|M0)    (lt)f0.0   r10.0<1>:ud   r3.0<0;1,0>:ud    0x7:uw             
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r3.1<0;1,0>:ud    r1.14<0;1,0>:uw  {I@6}
(W)     mach (1|M0)              r15.0<1>:ud   r3.1<0;1,0>:ud    r1.7<0;1,0>:ud   {AccWrEn}
(W)     cmp (16|M0)   (eq)f1.0   null<1>:d     r3.0<0;1,0>:d     0:w              
(W)     mov (1|M0)               r14.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r10.0<0;1,0>:ud   r1.14<0;1,0>:uw  {I@6}
(W)     mach (1|M0)              r17.0<1>:ud   r10.0<0;1,0>:ud   r1.7<0;1,0>:ud   {AccWrEn}
(W)     shl (1|M0)               r2.3<1>:d     r9.0<0;1,0>:d     2:w               {Compacted}
(W)     shl (1|M0)               r13.0<1>:d    r1.7<0;1,0>:d     2:w               {Compacted}
(W)     shr (1|M0)               r2.2<1>:ud    r8.0<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r16.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shr (1|M0)               r13.1<1>:ud   r1.7<0;1,0>:ud    30:w              
(W)     shl (1|M0)               r122.2<1>:d   r8.0<0;1,0>:d     2:w               {Compacted}
(W)     shl (1|M0)               r10.1<1>:d    r12.0<0;1,0>:d    2:w               {Compacted}
(W)     shl (1|M0)               r43.6<1>:d    r4.0<0;1,0>:d     2:w               {Compacted}
(W)     shl (1|M0)               r3.1<1>:d     r5.0<0;1,0>:d     2:w               {Compacted}
(W)     shr (1|M0)               r3.0<1>:ud    r4.0<0;1,0>:ud    30:w              
(W)     shr (1|M0)               r10.0<1>:ud   r11.0<0;1,0>:ud   30:w              
(W&~f1.0) sel (1|M0)             r122.4<1>:d   r13.0<0;1,0>:d    0:w               {I@7}
(W)     or (1|M0)                r122.1<1>:d   r2.3<0;1,0>:d     r2.2<0;1,0>:d    {I@7}
(W)     shr (1|M0)               r9.0<1>:ud    r16.0<0;1,0>:ud   30:w               {I@7}
(W)     shl (1|M0)               r8.0<1>:d     r7.0<0;1,0>:d     2:w               {Compacted}
(W)     shl (1|M0)               r4.0<1>:d     r17.0<0;1,0>:d    2:w               {Compacted}
(W)     shr (1|M0)               r13.0<1>:ud   r6.0<0;1,0>:ud    30:w              
(W)     shr (1|M0)               r2.2<1>:ud    r14.0<0;1,0>:ud   30:w              
(W)     shl (1|M0)               r2.3<1>:d     r15.0<0;1,0>:d    2:w               {Compacted}
(W)     cmp (16|M0)   (gt)f0.1   null<1>:d     r2.0<0;1,0>:d     -1:w              
        mov (16|M0)              r118.0<1>:f   0.0:f                               {Compacted}
        mov (16|M0)              r102.0<1>:f   0.0:f                               {Compacted}
        mov (16|M0)              r86.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r70.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r116.0<1>:f   0.0:f                               {Compacted}
        mov (16|M0)              r100.0<1>:f   0.0:f                               {Compacted}
        mov (16|M0)              r84.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r60.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r114.0<1>:f   0.0:f                               {Compacted}
        mov (16|M0)              r98.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r82.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r58.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r112.0<1>:f   0.0:f                               {Compacted}
        mov (16|M0)              r96.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r80.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r56.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r110.0<1>:f   0.0:f                               {Compacted}
        mov (16|M0)              r94.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r78.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r54.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r108.0<1>:f   0.0:f                               {Compacted}
        mov (16|M0)              r92.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r76.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r52.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r106.0<1>:f   0.0:f                               {Compacted}
        mov (16|M0)              r90.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r74.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r50.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r104.0<1>:f   0.0:f                               {Compacted}
        mov (16|M0)              r88.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r72.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r48.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r31.3<1>:d    0:w                              
(W)     shl (1|M0)               r122.0<1>:d   r11.0<0;1,0>:d    2:w               {Compacted}
(W)     shl (1|M0)               r43.4<1>:d    r6.0<0;1,0>:d     2:w               {Compacted}
(W)     shl (1|M0)               r43.2<1>:d    r14.0<0;1,0>:d    2:w               {Compacted}
(W)     shl (1|M0)               r43.0<1>:d    r16.0<0;1,0>:d    2:w               {Compacted}
(W&~f1.0) sel (1|M0)             r122.3<1>:d   r13.1<0;1,0>:d    0:w              
(W)     or (1|M0)                r43.5<1>:d    r3.1<0;1,0>:d     r3.0<0;1,0>:d   
(W)     or (1|M0)                r43.7<1>:d    r10.1<0;1,0>:d    r10.0<0;1,0>:d  
(W)     or (1|M0)                r33.7<1>:d    r4.0<0;1,0>:d     r9.0<0;1,0>:d    {Compacted}
(W)     or (1|M0)                r43.3<1>:d    r8.0<0;1,0>:d     r13.0<0;1,0>:d   {Compacted}
(W)     or (1|M0)                r43.1<1>:d    r2.3<0;1,0>:d     r2.2<0;1,0>:d   
L2344:
(f0.1)  goto (16|M0)                         L3416                  L3416                
L2360:
(W)     addc (1|M0)              r3.0<1>:ud    r33.4<0;1,0>:ud   r31.3<0;1,0>:ud  {AccWrEn}
(W)     shl (1|M0)               r2.2<1>:d     r3.0<0;1,0>:d     1:w               {Compacted,I@1}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r6.0<1>:ud    r2.2<0;1,0>:ud    r46.0<1;1,0>:ud  {AccWrEn,Compacted,I@2}
(W)     shr (1|M0)               r2.3<1>:ud    r3.0<0;1,0>:ud    31:w              
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r7.0<1>:ud    r2.2<0;1,0>:ud    r47.0<1;1,0>:ud  {AccWrEn}
(W)     add (1|M0)               r2.2<1>:ud    r4.0<0;1,0>:ud    r33.3<0;1,0>:ud  {I@5}
        mov (8|M8)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r5.0<1>:ud    r33.2<0;1,0>:ud   r31.3<0;1,0>:ud  {AccWrEn}
(W)     shl (1|M0)               r5.2<1>:d     r2.2<0;1,0>:d     1:w               {I@3}
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     or (1|M0)                r15.1<1>:d    r5.2<0;1,0>:d     r2.3<0;1,0>:d    {I@2}
(W)     add (1|M0)               r5.1<1>:ud    r9.0<0;1,0>:ud    r33.1<0;1,0>:ud  {I@2}
        add3 (8|M0)              r24.0<1>:ud   r8.0<1;0>:ud      r15.1<0;0>:ud     r44.0<1>:ud      {I@2}
(W)     shl (2|M0)               r3.4<1>:d     r5.0<1;1,0>:d     1:w               {Compacted,I@2}
(W)     shr (1|M0)               r9.2<1>:ud    r5.0<0;1,0>:ud    31:w              
        addc (8|M0)              r12.0<1>:ud   r3.4<0;1,0>:ud    r46.0<1;1,0>:ud  {AccWrEn,Compacted,I@2}
        mov (8|M0)               r35.1<2>:ud   r24.0<1;1,0>:ud                 
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r13.0<1>:ud   r3.4<0;1,0>:ud    r47.0<1;1,0>:ud  {AccWrEn}
(W)     or (1|M0)                r15.2<1>:d    r3.5<0;1,0>:d     r9.2<0;1,0>:d    {I@5}
        mov (8|M8)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r11.0<1>:ud   r33.0<0;1,0>:ud   r31.3<0;1,0>:ud  {AccWrEn}
        mov (8|M0)               r35.0<2>:d    r6.0<1;1,0>:d                   
(W)     mov (1|M0)               r15.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shr (1|M0)               r9.3<1>:ud    r11.0<0;1,0>:ud   31:w               {I@3}
(W)     add (1|M0)               r11.1<1>:ud   r15.0<0;1,0>:ud   r31.7<0;1,0>:ud  {I@2}
        add3 (8|M8)              r26.0<1>:ud   r10.0<1;0>:ud     r15.1<0;0>:ud     r45.0<1>:ud     
(W)     shl (2|M0)               r2.4<1>:d     r11.0<1;1,0>:d    1:w               {Compacted,I@2}
        add3 (8|M0)              r28.0<1>:ud   r14.0<1;0>:ud     r15.2<0;0>:ud     r44.0<1>:ud     
        addc (8|M0)              r18.0<1>:ud   r2.4<0;1,0>:ud    r46.0<1;1,0>:ud  {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r15.3<1>:d    r2.5<0;1,0>:d     r9.3<0;1,0>:d   
        mov (8|M0)               r20.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r19.0<1>:ud   r2.4<0;1,0>:ud    r47.0<1;1,0>:ud  {AccWrEn}
        add3 (8|M0)              r32.0<1>:ud   r20.0<1;0>:ud     r15.3<0;0>:ud     r44.0<1>:ud      {I@2}
        mov (8|M8)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r9.0<1>:ud    r31.6<0;1,0>:ud   r31.3<0;1,0>:ud  {AccWrEn}
        add3 (8|M8)              r30.0<1>:ud   r16.0<1;0>:ud     r15.2<0;0>:ud     r45.0<1>:ud     
(W)     mov (1|M0)               r17.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shr (1|M0)               r15.0<1>:ud   r9.0<0;1,0>:ud    31:w               {I@3}
(W)     add (1|M0)               r9.1<1>:ud    r17.0<0;1,0>:ud   r31.5<0;1,0>:ud  {I@2}
        mov (8|M8)               r37.1<2>:ud   r26.0<1;1,0>:ud                 
(W)     shl (2|M0)               r4.4<1>:d     r9.0<1;1,0>:d     1:w               {Compacted,I@2}
        mov (8|M0)               r39.1<2>:ud   r28.0<1;1,0>:ud                 
        addc (8|M0)              r24.0<1>:ud   r4.4<0;1,0>:ud    r46.0<1;1,0>:ud  {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r21.0<1>:d    r4.5<0;1,0>:d     r15.0<0;1,0>:d   {Compacted}
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r25.0<1>:ud   r4.4<0;1,0>:ud    r47.0<1;1,0>:ud  {AccWrEn}
        add3 (8|M8)              r34.0<1>:ud   r22.0<1;0>:ud     r15.3<0;0>:ud     r45.0<1>:ud     
        mov (8|M8)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        mov (8|M0)               r39.0<2>:d    r12.0<1;1,0>:d                  
        add3 (8|M0)              r26.0<1>:ud   r6.0<1;0>:ud      r21.0<0;0>:ud     r44.0<1>:ud      {I@5}
        add3 (8|M8)              r12.0<1>:ud   acc0.0<1;0>:ud    r21.0<0;0>:ud     r45.0<1>:ud     
        mov (8|M8)               r41.1<2>:ud   r30.0<1;1,0>:ud                 
        mov (8|M8)               r37.0<2>:d    r7.0<1;1,0>:d                   
        mov (8|M0)               r8.1<2>:ud    r32.0<1;1,0>:ud                 
        mov (8|M8)               r10.1<2>:ud   r34.0<1;1,0>:ud                  {I@7}
        mov (8|M0)               r27.1<2>:ud   r26.0<1;1,0>:ud                  {I@6}
        mov (8|M8)               r41.0<2>:d    r13.0<1;1,0>:d                  
        mov (8|M8)               r29.1<2>:ud   r12.0<1;1,0>:ud                  {I@7}
        mov (8|M0)               r8.0<2>:d     r18.0<1;1,0>:d                  
        mov (8|M8)               r10.0<2>:d    r19.0<1;1,0>:d                  
        mov (8|M0)               r27.0<2>:d    r24.0<1;1,0>:d                  
        mov (8|M8)               r29.0<2>:d    r25.0<1;1,0>:d                  
        send.ugm (16|M0)         r14      r35     null:0  0x0            0x08200B80           {A@7,$1} // wr:4+0, rd:2; load.ugm.d16u32.a64
        send.ugm (16|M0)         r16      r39     null:0  0x0            0x08200B80           {A@6,$2} // wr:4+0, rd:2; load.ugm.d16u32.a64
        send.ugm (16|M0)         r22      r8      null:0  0x0            0x08200B80           {A@3,$3} // wr:4+0, rd:2; load.ugm.d16u32.a64
        send.ugm (16|M0)         r18      r27     null:0  0x0            0x08200B80           {A@1,$4} // wr:4+0, rd:2; load.ugm.d16u32.a64
        mov (16|M0)              r68.0<1>:d    r14.0<2;1,0>:uw                  {$1.dst}
        mov (16|M0)              r66.0<1>:d    r16.0<2;1,0>:uw                  {$2.dst}
        mov (16|M0)              r64.0<1>:d    r22.0<2;1,0>:uw                  {$3.dst}
        mov (16|M0)              r62.0<1>:d    r18.0<2;1,0>:uw                  {$4.dst}
        shl (16|M0)              r68.0<1>:d    r68.0<1;1,0>:d    16:w               {Compacted,I@4}
        shl (16|M0)              r66.0<1>:d    r66.0<1;1,0>:d    16:w               {Compacted,I@4}
        shl (16|M0)              r64.0<1>:d    r64.0<1;1,0>:d    16:w               {Compacted,I@4}
        shl (16|M0)              r62.0<1>:d    r62.0<1;1,0>:d    16:w               {Compacted,I@4}
        goto (16|M0)                         L3416                  L4136                
L3416:
        join (16|M0)                         L4136                                
L3432:
(W)     addc (1|M0)              r3.0<1>:ud    r33.4<0;1,0>:ud   r31.3<0;1,0>:ud  {AccWrEn}
(W)     shl (1|M0)               r2.2<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r5.0<1>:ud    r2.2<0;1,0>:ud    r31.2<0;1,0>:ud  {AccWrEn,I@2}
(W)     add (1|M0)               r2.2<1>:ud    r4.0<0;1,0>:ud    r33.3<0;1,0>:ud  {I@2}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r7.0<1>:ud    r33.2<0;1,0>:ud   r31.3<0;1,0>:ud  {AccWrEn}
(W)     shr (1|M0)               r2.7<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     shl (1|M0)               r3.1<1>:d     r7.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r9.0<1>:ud    r3.1<0;1,0>:ud    r31.2<0;1,0>:ud  {AccWrEn,I@2}
(W)     add (1|M0)               r2.3<1>:ud    r8.0<0;1,0>:ud    r33.1<0;1,0>:ud  {I@2}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r11.0<1>:ud   r33.0<0;1,0>:ud   r31.3<0;1,0>:ud  {AccWrEn}
(W)     shl (1|M0)               r5.1<1>:d     r2.2<0;1,0>:d     2:w              
(W)     shl (1|M0)               r4.1<1>:d     r11.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     mov (1|M0)               r12.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r13.0<1>:ud   r4.1<0;1,0>:ud    r31.2<0;1,0>:ud  {AccWrEn,I@2}
(W)     add (1|M0)               r2.4<1>:ud    r12.0<0;1,0>:ud   r31.7<0;1,0>:ud  {I@2}
(W)     mov (1|M0)               r14.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r15.0<1>:ud   r31.6<0;1,0>:ud   r31.3<0;1,0>:ud  {AccWrEn}
(W)     shr (1|M0)               r5.2<1>:ud    r7.0<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r16.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r2.6<1>:d     r15.0<0;1,0>:d    2:w               {Compacted,I@3}
(W)     add (1|M0)               r2.5<1>:ud    r16.0<0;1,0>:ud   r31.5<0;1,0>:ud  {I@2}
(W)     shl (1|M0)               r5.3<1>:d     r2.3<0;1,0>:d     2:w               {Compacted}
(W)     shr (1|M0)               r5.4<1>:ud    r11.0<0;1,0>:ud   30:w              
(W)     shl (1|M0)               r5.5<1>:d     r2.4<0;1,0>:d     2:w              
(W)     shr (1|M0)               r5.6<1>:ud    r15.0<0;1,0>:ud   30:w              
(W)     addc (1|M0)              r8.0<1>:ud    r2.6<0;1,0>:ud    r31.2<0;1,0>:ud  {AccWrEn,I@6}
(W)     shl (1|M0)               r4.0<1>:d     r2.5<0;1,0>:d     2:w               {Compacted,I@6}
(W)     or (1|M0)                r4.1<1>:d     r5.1<0;1,0>:d     r2.7<0;1,0>:d   
(W)     or (1|M0)                r4.2<1>:d     r5.3<0;1,0>:d     r5.2<0;1,0>:d    {I@7}
(W)     or (1|M0)                r4.3<1>:d     r5.5<0;1,0>:d     r5.4<0;1,0>:d    {I@6}
(W)     mov (1|M0)               r12.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     or (1|M0)                r3.0<1>:d     r4.0<0;1,0>:d     r5.6<0;1,0>:d    {Compacted,I@5}
(W)     mov (1|M0)               r3.2<2>:d     r5.0<0;1,0>:d                   
(W)     mov (1|M0)               r3.4<2>:d     r9.0<0;1,0>:d                   
(W)     mov (1|M0)               r3.6<2>:d     r13.0<0;1,0>:d                  
(W)     mov (1|M0)               r7.0<2>:f     r8.0<0;1,0>:f                    {Compacted}
(W)     add3 (1|M0)              r3.3<2>:ud    r6.0<0;0>:ud      r4.1<0;0>:ud      r31.4<0>:ud      {I@7}
(W)     add3 (1|M0)              r3.5<2>:ud    r10.0<0;0>:ud     r4.2<0;0>:ud      r31.4<0>:ud      {I@7}
(W)     add3 (1|M0)              r3.7<2>:ud    r14.0<0;0>:ud     r4.3<0;0>:ud      r31.4<0>:ud      {I@7}
(W)     add3 (1|M0)              r7.1<2>:ud    r12.0<0;0>:ud     r3.0<0;0>:ud      r31.4<0>:ud      {I@7}
(W)     mov (2|M0)               r11.0<1>:ud   r3.2<1;1,0>:ud                   {I@4}
(W)     mov (2|M0)               r15.0<1>:ud   r3.4<1;1,0>:ud                   {I@4}
(W)     mov (2|M0)               r16.0<1>:ud   r3.6<1;1,0>:ud                   {I@4}
(W)     mov (2|M0)               r17.0<1>:f    r7.0<1;1,0>:f                    {Compacted,A@1}
(W)     send.ugm (1|M0)          r68      r11     null:0  0x0            0x0220D580           {A@3,$5} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     send.ugm (1|M0)          r66      r15     null:0  0x0            0x0220D580           {A@2,$6} // wr:1+0, rd:2; load.ugm.d32x16t.a64
        sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          r64      r16     null:0  0x0            0x0220D580           {$7} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     send.ugm (1|M0)          r62      r17     null:0  0x0            0x0220D580           {A@1,$8} // wr:1+0, rd:2; load.ugm.d32x16t.a64
L4136:
        join (16|M0)                         L5272                                
L4152:
(W)     addc (1|M0)              r3.0<1>:ud    r123.0<0;1,0>:ud  r31.3<0;1,0>:ud  {AccWrEn}
(W)     add (1|M0)               r31.3<1>:d    r31.3<0;1,0>:d    16:w               {Compacted}
(W)     shl (1|M0)               r2.2<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r5.0<1>:ud    r2.2<0;1,0>:ud    r122.6<0;1,0>:ud {AccWrEn,I@2}
(W)     add (1|M0)               r3.1<1>:ud    r4.0<0;1,0>:ud    r122.7<0;1,0>:ud {I@2}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r7.0<1>:ud    r5.0<0;1,0>:ud    r122.4<0;1,0>:ud {AccWrEn,I@3}
(W)     shr (1|M0)               r2.2<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r9.0<1>:ud    r5.0<0;1,0>:ud    r122.2<0;1,0>:ud {AccWrEn}
(W)     shl (1|M0)               r2.3<1>:d     r3.1<0;1,0>:d     2:w               {I@6}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r11.0<1>:ud   r5.0<0;1,0>:ud    r122.0<0;1,0>:ud {AccWrEn,$5.src}
(W)     or (1|M0)                r5.1<1>:d     r2.3<0;1,0>:d     r2.2<0;1,0>:d    {I@3}
(W)     mov (1|M0)               r12.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r13.0<1>:ud   r5.0<0;1,0>:ud    r43.6<0;1,0>:ud  {AccWrEn}
(W)     add3 (1|M0)              r7.1<1>:ud    r6.0<0;0>:ud      r5.1<0;0>:ud      r122.5<0>:ud     {I@3}
(W)     mov (1|M0)               r14.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r15.0<1>:ud   r5.0<0;1,0>:ud    r43.4<0;1,0>:ud  {AccWrEn,$6.src}
(W)     mov (1|M0)               r4.0<2>:d     r5.0<0;1,0>:d                   
(W)     mov (1|M0)               r16.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted,$7.src}
(W)     addc (1|M0)              r17.0<1>:ud   r5.0<0;1,0>:ud    r43.2<0;1,0>:ud  {AccWrEn,$8.src}
(W)     mov (1|M0)               r4.2<2>:d     r7.0<0;1,0>:d                   
(W)     mov (1|M0)               r18.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r19.0<1>:ud   r5.0<0;1,0>:ud    r43.0<0;1,0>:ud  {AccWrEn}
(W)     mov (1|M0)               r3.0<2>:d     r9.0<0;1,0>:d                   
(W)     mov (1|M0)               r20.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r3.2<2>:d     r11.0<0;1,0>:d                  
(W)     mov (1|M0)               r2.2<2>:d     r13.0<0;1,0>:d                  
(W)     mov (1|M0)               r4.1<2>:d     r7.1<0;1,0>:d                   
(W)     add3 (1|M0)              r4.3<2>:ud    r8.0<0;0>:ud      r7.1<0;0>:ud      r122.3<0>:ud    
(W)     add3 (1|M0)              r3.1<2>:ud    r10.0<0;0>:ud     r7.1<0;0>:ud      r122.1<0>:ud    
(W)     add3 (1|M0)              r3.3<2>:ud    r12.0<0;0>:ud     r7.1<0;0>:ud      r43.7<0>:ud     
(W)     add3 (1|M0)              r2.3<2>:ud    r14.0<0;0>:ud     r7.1<0;0>:ud      r43.5<0>:ud     
(W)     mov (1|M0)               r2.4<2>:d     r15.0<0;1,0>:d                  
(W)     add3 (1|M0)              r2.5<2>:ud    r16.0<0;0>:ud     r7.1<0;0>:ud      r43.3<0>:ud     
(W)     mov (1|M0)               r2.6<2>:d     r17.0<0;1,0>:d                  
(W)     add3 (1|M0)              r2.7<2>:ud    r18.0<0;0>:ud     r7.1<0;0>:ud      r43.1<0>:ud     
(W)     mov (1|M0)               r3.4<2>:d     r19.0<0;1,0>:d                  
(W)     add3 (1|M0)              r3.5<2>:ud    r20.0<0;0>:ud     r7.1<0;0>:ud      r33.7<0>:ud     
(W)     mov (2|M0)               r5.0<1>:ud    r4.0<1;1,0>:ud                   {I@7}
(W)     mov (2|M0)               r6.0<1>:ud    r4.2<1;1,0>:ud                   {I@7}
(W)     mov (2|M0)               r8.0<1>:ud    r3.0<1;1,0>:ud                   {I@7}
(W)     mov (2|M0)               r9.0<1>:ud    r3.2<1;1,0>:ud                   {I@7}
(W)     mov (2|M0)               r10.0<1>:ud   r2.2<1;1,0>:ud                   {I@7}
(W)     mov (2|M0)               r11.0<1>:ud   r2.4<1;1,0>:ud                   {I@7}
(W)     mov (2|M0)               r12.0<1>:ud   r2.6<1;1,0>:ud                   {I@7}
(W)     mov (2|M0)               r13.0<1>:ud   r3.4<1;1,0>:ud                   {I@7}
(W)     send.ugm (1|M0)          r14      r5      null:0  0x0            0x0220D580           {A@7,$9} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     send.ugm (1|M0)          r16      r6      null:0  0x0            0x0220D580           {A@7,$10} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     send.ugm (1|M0)          r20      r8      null:0  0x0            0x0220D580           {A@6,$11} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     send.ugm (1|M0)          r18      r9      null:0  0x0            0x0220D580           {A@5,$12} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     send.ugm (1|M0)          r22      r10     null:0  0x0            0x0220D580           {A@4,$13} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     send.ugm (1|M0)          r24      r11     null:0  0x0            0x0220D580           {A@3,$14} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     send.ugm (1|M0)          r26      r12     null:0  0x0            0x0220D580           {A@2,$15} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     send.ugm (1|M0)          r28      r13     null:0  0x0            0x0220D580           {A@1,$0} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     cmp (16|M0)   (lt)f1.1   null<1>:d     r31.3<0;1,0>:ud   r1.7<0;1,0>:ud  
        sync.nop                             null                             {Compacted,$9.dst}
        mad (16|M0)              r48.0<1>:f    r48.0<1;0>:f      r14.0<1;0>:f      r68.0<1>:f       {Compacted,$5.dst}
        mad (16|M0)              r72.0<1>:f    r72.0<1;0>:f      r14.0<1;0>:f      r66.0<1>:f       {Compacted,$6.dst}
        mad (16|M0)              r88.0<1>:f    r88.0<1;0>:f      r14.0<1;0>:f      r64.0<1>:f       {Compacted,$7.dst}
        mad (16|M0)              r104.0<1>:f   r104.0<1;0>:f     r14.0<1;0>:f      r62.0<1>:f       {Compacted,$8.dst}
        mad (16|M0)              r50.0<1>:f    r50.0<1;0>:f      r16.0<1;0>:f      r68.0<1>:f       {Compacted,$10.dst}
        mad (16|M0)              r74.0<1>:f    r74.0<1;0>:f      r16.0<1;0>:f      r66.0<1>:f       {Compacted}
        mad (16|M0)              r90.0<1>:f    r90.0<1;0>:f      r16.0<1;0>:f      r64.0<1>:f       {Compacted}
        mad (16|M0)              r106.0<1>:f   r106.0<1;0>:f     r16.0<1;0>:f      r62.0<1>:f       {Compacted}
        mad (16|M0)              r52.0<1>:f    r52.0<1;0>:f      r20.0<1;0>:f      r68.0<1>:f       {Compacted,$11.dst}
        mad (16|M0)              r76.0<1>:f    r76.0<1;0>:f      r20.0<1;0>:f      r66.0<1>:f       {Compacted}
        mad (16|M0)              r92.0<1>:f    r92.0<1;0>:f      r20.0<1;0>:f      r64.0<1>:f       {Compacted}
        mad (16|M0)              r108.0<1>:f   r108.0<1;0>:f     r20.0<1;0>:f      r62.0<1>:f       {Compacted}
        mad (16|M0)              r54.0<1>:f    r54.0<1;0>:f      r18.0<1;0>:f      r68.0<1>:f       {Compacted,$12.dst}
        mad (16|M0)              r78.0<1>:f    r78.0<1;0>:f      r18.0<1;0>:f      r66.0<1>:f       {Compacted}
        mad (16|M0)              r94.0<1>:f    r94.0<1;0>:f      r18.0<1;0>:f      r64.0<1>:f       {Compacted}
        mad (16|M0)              r110.0<1>:f   r110.0<1;0>:f     r18.0<1;0>:f      r62.0<1>:f       {Compacted}
        mad (16|M0)              r56.0<1>:f    r56.0<1;0>:f      r22.0<1;0>:f      r68.0<1>:f       {Compacted,$13.dst}
        mad (16|M0)              r80.0<1>:f    r80.0<1;0>:f      r22.0<1;0>:f      r66.0<1>:f       {Compacted}
        mad (16|M0)              r96.0<1>:f    r96.0<1;0>:f      r22.0<1;0>:f      r64.0<1>:f       {Compacted}
        mad (16|M0)              r112.0<1>:f   r112.0<1;0>:f     r22.0<1;0>:f      r62.0<1>:f       {Compacted}
        mad (16|M0)              r58.0<1>:f    r58.0<1;0>:f      r24.0<1;0>:f      r68.0<1>:f       {Compacted,$14.dst}
        mad (16|M0)              r82.0<1>:f    r82.0<1;0>:f      r24.0<1;0>:f      r66.0<1>:f       {Compacted}
        mad (16|M0)              r98.0<1>:f    r98.0<1;0>:f      r24.0<1;0>:f      r64.0<1>:f       {Compacted}
        mad (16|M0)              r114.0<1>:f   r114.0<1;0>:f     r24.0<1;0>:f      r62.0<1>:f       {Compacted}
        mad (16|M0)              r60.0<1>:f    r60.0<1;0>:f      r26.0<1;0>:f      r68.0<1>:f       {Compacted,$15.dst}
        mad (16|M0)              r84.0<1>:f    r84.0<1;0>:f      r26.0<1;0>:f      r66.0<1>:f       {Compacted}
        mad (16|M0)              r100.0<1>:f   r100.0<1;0>:f     r26.0<1;0>:f      r64.0<1>:f       {Compacted}
        mad (16|M0)              r116.0<1>:f   r116.0<1;0>:f     r26.0<1;0>:f      r62.0<1>:f       {Compacted}
        mad (16|M0)              r70.0<1>:f    r70.0<1;0>:f      r28.0<1;0>:f      r68.0<1>:f       {Compacted,$0.dst}
        mad (16|M0)              r86.0<1>:f    r86.0<1;0>:f      r28.0<1;0>:f      r66.0<1>:f       {Compacted}
        mad (16|M0)              r102.0<1>:f   r102.0<1;0>:f     r28.0<1;0>:f      r64.0<1>:f       {Compacted}
        mad (16|M0)              r118.0<1>:f   r118.0<1;0>:f     r28.0<1;0>:f      r62.0<1>:f       {Compacted}
(f1.1)  goto.b (16|M0)                       L5272                  L2344                
L5272:
        join (16|M0)                         L17968                                
L5288:
(W)     mov (16|M0)              r4.0<1>:f     0.0:f                               {Compacted}
        mov (16|M0)              r4.0<1>:f     r48.0<1;1,0>:f                   {Compacted}
        cmp (16|M0)   (eq)f1.1   null<1>:w     r121.0<1;1,0>:w   0:w              
(W)     add (8|M0)               r6.0<1>:f     r4.0<1;1,0>:f     r5.0<1;1,0>:f    {Compacted,F@1}
(W)     shl (1|M0)               r2.2<1>:d     r33.6<0;1,0>:d    2:w              
(W)     mov (4|M0)               r7.0<1>:ud    r6.4<1;1,0>:ud                   {F@1}
(f1.1)  cmp (16|M0)   (ne)f1.1   null<1>:d     r1.6<0;1,0>:d     r31.1<0;1,0>:d  
(W)     addc (1|M0)              r33.0<1>:ud   r2.2<0;1,0>:ud    r1.4<0;1,0>:ud   {AccWrEn,I@3}
(W)     add (4|M0)               r8.0<1>:f     r6.0<1;1,0>:f     r7.0<1;1,0>:f    {I@3}
(W)     shr (1|M0)               r2.3<1>:ud    r33.6<0;1,0>:ud   30:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r8.4<1>:f     r8.0<0;1,0>:f     r8.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r8.5<1>:f     r8.1<0;1,0>:f     r8.3<0;1,0>:f   
(W)     add3 (1|M0)              r12.1<1>:ud   r3.0<0;0>:ud      r2.3<0;0>:ud      r1.5<0>:ud       {I@1}
(W)     add (1|M0)               r10.0<1>:f    r8.4<0;1,0>:f     r8.5<0;1,0>:f    {F@1}
(~f1.1) goto (16|M0)                         L5664                  L5664                
L5512:
(W)     mul (1|M0)               acc0.0<1>:ud  r31.1<0;1,0>:ud   r2.2<0;1,0>:uw  
(W)     mach (1|M0)              r4.0<1>:ud    r31.1<0;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r2.4<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r2.2<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.3<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r6.0<1>:ud    r33.0<0;1,0>:ud   r2.2<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r5.0<1>:d     r2.4<0;1,0>:d     r2.3<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r8.0<2>:f     r6.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r8.1<2>:ud    r7.0<0;0>:ud      r12.1<0;0>:ud     r5.0<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r8      r10:1   0x0            0x02008584           {A@1,$1} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L5664:
        join (16|M0)                         L17968                                
L5680:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                             
        mov (16|M0)              r3.0<1>:ud    r50.0<1;1,0>:ud                 
        cmp (16|M0)   (eq)f1.0   null<1>:w     r121.0<1;1,0>:w   0:w              
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,I@2}
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
(f1.0)  cmp (16|M0)   (gt)f1.0   null<1>:d     r31.0<0;1,0>:ud   0x1:uw             
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.2<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.3<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r12.0<1>:f    r2.2<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(~f1.0) goto (16|M0)                         L6016                  L6016                
L5848:
(W)     add (1|M0)               r2.2<1>:d     r31.1<0;1,0>:d    1:w               {F@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.2<0;1,0>:ud    r2.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.2<0;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r33.0<0;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$1.src}
(W)     mov (1|M0)               r10.0<2>:f    r7.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r10.1<2>:ud   r8.0<0;0>:ud      r12.1<0;0>:ud     r6.0<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r10     r12:1   0x0            0x02008584           {A@1,$2} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L6016:
        join (16|M0)                         L17968                                
L6032:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                             
        mov (16|M0)              r3.0<1>:ud    r52.0<1;1,0>:ud                 
        cmp (16|M0)   (eq)f0.1   null<1>:w     r121.0<1;1,0>:w   0:w              
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,I@2}
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
(f0.1)  cmp (16|M0)   (gt)f0.1   null<1>:d     r31.0<0;1,0>:ud   0x2:uw             
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.2<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.3<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
        sync.nop                             null                             {Compacted,$2.src}
(W)     add (1|M0)               r12.0<1>:f    r2.2<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(~f0.1) goto (16|M0)                         L6376                  L6376                
L6208:
(W)     add (1|M0)               r2.2<1>:d     r31.1<0;1,0>:d    2:w               {F@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.2<0;1,0>:ud    r2.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.2<0;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r33.0<0;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$1.src}
(W)     mov (1|M0)               r10.0<2>:f    r7.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r10.1<2>:ud   r8.0<0;0>:ud      r12.1<0;0>:ud     r6.0<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r10     r12:1   0x0            0x02008584           {A@1,$3} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L6376:
        join (16|M0)                         L17968                                
L6392:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                             
        mov (16|M0)              r3.0<1>:ud    r54.0<1;1,0>:ud                 
        cmp (16|M0)   (eq)f0.0   null<1>:w     r121.0<1;1,0>:w   0:w              
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,I@2}
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
(f0.0)  cmp (16|M0)   (gt)f0.0   null<1>:d     r31.0<0;1,0>:ud   0x3:uw             
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.2<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.3<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
        sync.nop                             null                             {Compacted,$3.src}
(W)     add (1|M0)               r12.0<1>:f    r2.2<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(~f0.0) goto (16|M0)                         L6736                  L6736                
L6568:
(W)     add (1|M0)               r2.2<1>:d     r31.1<0;1,0>:d    3:w               {F@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.2<0;1,0>:ud    r2.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.2<0;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r33.0<0;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$1.src}
(W)     mov (1|M0)               r10.0<2>:f    r7.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r10.1<2>:ud   r8.0<0;0>:ud      r12.1<0;0>:ud     r6.0<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r10     r12:1   0x0            0x02008584           {A@1,$4} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L6736:
        join (16|M0)                         L17968                                
L6752:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                             
        mov (16|M0)              r3.0<1>:ud    r56.0<1;1,0>:ud                 
        cmp (16|M0)   (eq)f1.1   null<1>:w     r121.0<1;1,0>:w   0:w              
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,I@2}
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
(f1.1)  cmp (16|M0)   (gt)f1.1   null<1>:d     r31.0<0;1,0>:ud   0x4:uw             
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.2<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.3<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
        sync.nop                             null                             {Compacted,$4.src}
(W)     add (1|M0)               r12.0<1>:f    r2.2<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(~f1.1) goto (16|M0)                         L7096                  L7096                
L6928:
(W)     add (1|M0)               r2.2<1>:d     r31.1<0;1,0>:d    4:w               {F@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.2<0;1,0>:ud    r2.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.2<0;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r33.0<0;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$1.src}
(W)     mov (1|M0)               r10.0<2>:f    r7.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r10.1<2>:ud   r8.0<0;0>:ud      r12.1<0;0>:ud     r6.0<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r10     r12:1   0x0            0x02008584           {A@1,$9} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L7096:
        join (16|M0)                         L17968                                
L7112:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                             
        mov (16|M0)              r3.0<1>:ud    r58.0<1;1,0>:ud                 
        cmp (16|M0)   (eq)f1.0   null<1>:w     r121.0<1;1,0>:w   0:w              
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,I@2}
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
(f1.0)  cmp (16|M0)   (gt)f1.0   null<1>:d     r31.0<0;1,0>:ud   0x5:uw             
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.2<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.3<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
        sync.nop                             null                             {Compacted,$9.src}
(W)     add (1|M0)               r12.0<1>:f    r2.2<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(~f1.0) goto (16|M0)                         L7456                  L7456                
L7288:
(W)     add (1|M0)               r2.2<1>:d     r31.1<0;1,0>:d    5:w               {F@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.2<0;1,0>:ud    r2.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.2<0;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r33.0<0;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$1.src}
(W)     mov (1|M0)               r10.0<2>:f    r7.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r10.1<2>:ud   r8.0<0;0>:ud      r12.1<0;0>:ud     r6.0<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r10     r12:1   0x0            0x02008584           {A@1,$10} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L7456:
        join (16|M0)                         L17968                                
L7472:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                             
        mov (16|M0)              r3.0<1>:ud    r60.0<1;1,0>:ud                 
        cmp (16|M0)   (eq)f0.1   null<1>:w     r121.0<1;1,0>:w   0:w              
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,I@2}
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
(f0.1)  cmp (16|M0)   (gt)f0.1   null<1>:d     r31.0<0;1,0>:ud   0x6:uw             
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.2<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.3<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
        sync.nop                             null                             {Compacted,$10.src}
(W)     add (1|M0)               r12.0<1>:f    r2.2<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(~f0.1) goto (16|M0)                         L7816                  L7816                
L7648:
(W)     add (1|M0)               r2.2<1>:d     r31.1<0;1,0>:d    6:w               {F@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.2<0;1,0>:ud    r2.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.2<0;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r33.0<0;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$1.src}
(W)     mov (1|M0)               r10.0<2>:f    r7.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r10.1<2>:ud   r8.0<0;0>:ud      r12.1<0;0>:ud     r6.0<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r10     r12:1   0x0            0x02008584           {A@1,$11} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L7816:
        join (16|M0)                         L17968                                
L7832:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                             
        mov (16|M0)              r3.0<1>:ud    r70.0<1;1,0>:ud                 
        cmp (16|M0)   (eq)f0.0   null<1>:w     r121.0<1;1,0>:w   0:w              
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,I@2}
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
(f0.0)  cmp (16|M0)   (gt)f0.0   null<1>:d     r31.0<0;1,0>:ud   0x7:uw             
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.2<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.3<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
        sync.nop                             null                             {Compacted,$11.src}
(W)     add (1|M0)               r12.0<1>:f    r2.2<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(~f0.0) goto (16|M0)                         L8176                  L8176                
L8008:
(W)     add (1|M0)               r2.2<1>:d     r31.1<0;1,0>:d    7:w               {F@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.2<0;1,0>:ud    r2.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.2<0;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r33.0<0;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$1.src}
(W)     mov (1|M0)               r10.0<2>:f    r7.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r10.1<2>:ud   r8.0<0;0>:ud      r12.1<0;0>:ud     r6.0<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r10     r12:1   0x0            0x02008584           {A@1,$12} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L8176:
        join (16|M0)                         L17968                                
L8192:
(W)     cmp (16|M0)   (lt)f1.1   null<1>:d     r123.1<0;1,0>:ud  r33.5<0;1,0>:ud 
(W)     mov (16|M0)              r6.0<1>:f     0.0:f                               {Compacted}
        mov (16|M0)              r6.0<1>:f     r72.0<1;1,0>:f                   {Compacted}
(f1.1)  cmp (16|M0)   (eq)f1.1   null<1>:w     r121.0<1;1,0>:w   0:w              
        sync.nop                             null                             {Compacted,$1.src}
(W)     add (8|M0)               r8.0<1>:f     r6.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,F@1}
(W)     cmp (16|M0)   (lt)f0.1   null<1>:d     r123.1<0;1,0>:ud  r33.5<0;1,0>:ud 
        cmp (16|M0)   (eq)f1.0   null<1>:w     r121.0<1;1,0>:w   0:w              
(W)     mov (4|M0)               r9.0<1>:ud    r8.4<1;1,0>:ud                   {F@1}
(W)     mov (1|M0)               r2.4<1>:hf    0x1:hf                             
(W)     addc (1|M0)              r123.0<1>:ud  r33.0<0;1,0>:ud   0x4:ud              {AccWrEn}
(f1.1)  cmp (16|M0)   (ne)f1.1   null<1>:d     r1.6<0;1,0>:d     r31.1<0;1,0>:d  
        sync.nop                             null                             {Compacted,$12.src}
(W)     add (4|M0)               r10.0<1>:f    r8.0<1;1,0>:f     r9.0<1;1,0>:f    {I@3}
(f1.0)  sel (16|M0)              r3.0<1>:uw    r2.4<0;1,0>:uw    0x0:uw              {Compacted,F@2}
(f0.1)  sel (16|M0)              acc2.0<1>:uw  r2.4<0;1,0>:uw    0x0:uw             
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r10.4<1>:f    r10.0<0;1,0>:f    r10.2<0;1,0>:f   {F@1}
(W)     add (1|M0)               r10.5<1>:f    r10.1<0;1,0>:f    r10.3<0;1,0>:f  
        and (16|M0)   (ne)f1.0   null<1>:uw    r3.0<1;1,0>:uw    acc2.0<1;1,0>:uw {I@3}
(W)     add (1|M0)               r12.2<1>:ud   r5.0<0;1,0>:ud    r12.1<0;1,0>:ud  {I@2}
(W)     add (1|M0)               r10.0<1>:f    r10.4<0;1,0>:f    r10.5<0;1,0>:f   {F@1}
(~f1.1) goto (16|M0)                         L8656                  L8656                
L8504:
(W)     mul (1|M0)               acc0.0<1>:ud  r31.1<0;1,0>:ud   r2.2<0;1,0>:uw  
(W)     mach (1|M0)              r4.0<1>:ud    r31.1<0;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r2.4<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r2.2<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.3<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r6.0<1>:ud    r123.0<0;1,0>:ud  r2.2<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r5.0<1>:d     r2.4<0;1,0>:d     r2.3<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r8.0<2>:f     r6.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r8.1<2>:ud    r7.0<0;0>:ud      r12.2<0;0>:ud     r5.0<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r8      r10:1   0x0            0x02008584           {A@1,$13} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L8656:
        join (16|M0)                         L17968                                
L8672:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                             
(W)     cmp (16|M0)   (gt)f0.0   null<1>:d     r31.0<0;1,0>:ud   0x1:uw             
        mov (16|M0)              r3.0<1>:f     r74.0<1;1,0>:f                   {Compacted,I@2}
(W)     mov (1|M0)               r8.0<1>:uw    0x1:uw                              {$13.src}
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,F@1}
(f0.0)  sel (16|M0)              acc0.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw              {I@1}
(f1.0)  sel (16|M0)              acc2.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw             
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
        and (16|M0)   (ne)f0.1   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.2<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.3<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r12.0<1>:f    r2.2<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(~f0.1) goto (16|M0)                         L9048                  L9048                
L8880:
(W)     add (1|M0)               r2.2<1>:d     r31.1<0;1,0>:d    1:w               {F@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.2<0;1,0>:ud    r2.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.2<0;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r123.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r10.0<2>:f    r7.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r10.1<2>:ud   r8.0<0;0>:ud      r12.2<0;0>:ud     r6.0<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r10     r12:1   0x0            0x02008584           {A@1,$14} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L9048:
        join (16|M0)                         L17968                                
L9064:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                             
(W)     cmp (16|M0)   (gt)f1.1   null<1>:d     r31.0<0;1,0>:ud   0x2:uw             
        mov (16|M0)              r3.0<1>:f     r76.0<1;1,0>:f                   {Compacted,I@2}
(W)     mov (1|M0)               r8.0<1>:uw    0x1:uw                             
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,F@1}
(f1.1)  sel (16|M0)              acc0.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw              {I@1}
(f1.0)  sel (16|M0)              acc2.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw             
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
        and (16|M0)   (ne)f0.0   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.2<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.3<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
        sync.nop                             null                             {Compacted,$14.src}
(W)     add (1|M0)               r12.0<1>:f    r2.2<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(~f0.0) goto (16|M0)                         L9448                  L9448                
L9280:
(W)     add (1|M0)               r2.2<1>:d     r31.1<0;1,0>:d    2:w               {F@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.2<0;1,0>:ud    r2.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.2<0;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r123.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r10.0<2>:f    r7.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r10.1<2>:ud   r8.0<0;0>:ud      r12.2<0;0>:ud     r6.0<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r10     r12:1   0x0            0x02008584           {A@1,$15} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L9448:
        join (16|M0)                         L17968                                
L9464:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                             
(W)     cmp (16|M0)   (gt)f0.1   null<1>:d     r31.0<0;1,0>:ud   0x3:uw             
        mov (16|M0)              r3.0<1>:f     r78.0<1;1,0>:f                   {Compacted,I@2}
(W)     mov (1|M0)               r8.0<1>:uw    0x1:uw                             
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,F@1}
(f0.1)  sel (16|M0)              acc0.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw              {I@1}
(f1.0)  sel (16|M0)              acc2.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw             
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
        and (16|M0)   (ne)f1.1   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.2<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.3<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
        sync.nop                             null                             {Compacted,$15.src}
(W)     add (1|M0)               r12.0<1>:f    r2.2<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(~f1.1) goto (16|M0)                         L9848                  L9848                
L9680:
(W)     add (1|M0)               r2.2<1>:d     r31.1<0;1,0>:d    3:w               {F@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.2<0;1,0>:ud    r2.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.2<0;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r123.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r10.0<2>:f    r7.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r10.1<2>:ud   r8.0<0;0>:ud      r12.2<0;0>:ud     r6.0<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r10     r12:1   0x0            0x02008584           {A@1,$0} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L9848:
        join (16|M0)                         L17968                                
L9864:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                             
(W)     cmp (16|M0)   (gt)f0.0   null<1>:d     r31.0<0;1,0>:ud   0x4:uw             
        mov (16|M0)              r3.0<1>:f     r80.0<1;1,0>:f                   {Compacted,I@2}
(W)     mov (1|M0)               r8.0<1>:uw    0x1:uw                             
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,F@1}
(f0.0)  sel (16|M0)              acc0.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw              {I@1}
(f1.0)  sel (16|M0)              acc2.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw             
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
        and (16|M0)   (ne)f0.1   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.2<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.3<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
        sync.nop                             null                             {Compacted,$0.src}
(W)     add (1|M0)               r12.0<1>:f    r2.2<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(~f0.1) goto (16|M0)                         L10248                  L10248                
L10080:
(W)     add (1|M0)               r2.2<1>:d     r31.1<0;1,0>:d    4:w               {F@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.2<0;1,0>:ud    r2.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.2<0;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r123.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r10.0<2>:f    r7.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r10.1<2>:ud   r8.0<0;0>:ud      r12.2<0;0>:ud     r6.0<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r10     r12:1   0x0            0x02008584           {A@1,$1} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L10248:
        join (16|M0)                         L17968                                
L10264:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                             
(W)     cmp (16|M0)   (gt)f1.1   null<1>:d     r31.0<0;1,0>:ud   0x5:uw             
        mov (16|M0)              r3.0<1>:f     r82.0<1;1,0>:f                   {Compacted,I@2}
(W)     mov (1|M0)               r8.0<1>:uw    0x1:uw                             
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,F@1}
(f1.1)  sel (16|M0)              acc0.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw              {I@1}
(f1.0)  sel (16|M0)              acc2.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw             
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
        and (16|M0)   (ne)f0.0   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.2<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.3<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
        sync.nop                             null                             {Compacted,$1.src}
(W)     add (1|M0)               r12.0<1>:f    r2.2<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(~f0.0) goto (16|M0)                         L10648                  L10648                
L10480:
(W)     add (1|M0)               r2.2<1>:d     r31.1<0;1,0>:d    5:w               {F@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.2<0;1,0>:ud    r2.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.2<0;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r123.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r10.0<2>:f    r7.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r10.1<2>:ud   r8.0<0;0>:ud      r12.2<0;0>:ud     r6.0<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r10     r12:1   0x0            0x02008584           {A@1,$2} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L10648:
        join (16|M0)                         L17968                                
L10664:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                             
(W)     cmp (16|M0)   (gt)f0.1   null<1>:d     r31.0<0;1,0>:ud   0x6:uw             
        mov (16|M0)              r3.0<1>:f     r84.0<1;1,0>:f                   {Compacted,I@2}
(W)     mov (1|M0)               r8.0<1>:uw    0x1:uw                             
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,F@1}
(f0.1)  sel (16|M0)              acc0.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw              {I@1}
(f1.0)  sel (16|M0)              acc2.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw             
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
        and (16|M0)   (ne)f1.1   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.2<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.3<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
        sync.nop                             null                             {Compacted,$2.src}
(W)     add (1|M0)               r12.0<1>:f    r2.2<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(~f1.1) goto (16|M0)                         L11048                  L11048                
L10880:
(W)     add (1|M0)               r2.2<1>:d     r31.1<0;1,0>:d    6:w               {F@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.2<0;1,0>:ud    r2.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.2<0;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r123.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r10.0<2>:f    r7.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r10.1<2>:ud   r8.0<0;0>:ud      r12.2<0;0>:ud     r6.0<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r10     r12:1   0x0            0x02008584           {A@1,$3} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L11048:
        join (16|M0)                         L17968                                
L11064:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                             
(W)     cmp (16|M0)   (gt)f0.0   null<1>:d     r31.0<0;1,0>:ud   0x7:uw             
        mov (16|M0)              r3.0<1>:f     r86.0<1;1,0>:f                   {Compacted,I@2}
(W)     mov (1|M0)               r8.0<1>:uw    0x1:uw                             
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,F@1}
(f0.0)  sel (16|M0)              acc0.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw              {I@1}
(f1.0)  sel (16|M0)              acc2.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw             
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
        and (16|M0)   (ne)f0.1   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.2<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.3<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
        sync.nop                             null                             {Compacted,$3.src}
(W)     add (1|M0)               r12.0<1>:f    r2.2<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(~f0.1) goto (16|M0)                         L11448                  L11448                
L11280:
(W)     add (1|M0)               r2.2<1>:d     r31.1<0;1,0>:d    7:w               {F@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.2<0;1,0>:ud    r2.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.2<0;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r123.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r10.0<2>:f    r7.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r10.1<2>:ud   r8.0<0;0>:ud      r12.2<0;0>:ud     r6.0<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r10     r12:1   0x0            0x02008584           {A@1,$4} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L11448:
        join (16|M0)                         L17968                                
L11464:
(W)     cmp (16|M0)   (lt)f1.0   null<1>:d     r123.2<0;1,0>:ud  r33.5<0;1,0>:ud 
(W)     mov (16|M0)              r6.0<1>:f     0.0:f                               {Compacted}
        mov (16|M0)              r6.0<1>:f     r88.0<1;1,0>:f                   {Compacted}
(f1.0)  cmp (16|M0)   (eq)f1.0   null<1>:w     r121.0<1;1,0>:w   0:w              
(W)     add (8|M0)               r8.0<1>:f     r6.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,F@1}
(W)     cmp (16|M0)   (lt)f1.1   null<1>:d     r123.2<0;1,0>:ud  r33.5<0;1,0>:ud 
        cmp (16|M0)   (eq)f0.1   null<1>:w     r121.0<1;1,0>:w   0:w              
(W)     mov (4|M0)               r9.0<1>:ud    r8.4<1;1,0>:ud                   {F@1}
(W)     mov (1|M0)               r2.4<1>:hf    0x1:hf                             
(W)     addc (1|M0)              r123.0<1>:ud  r33.0<0;1,0>:ud   0x8:ud              {AccWrEn}
(f1.0)  cmp (16|M0)   (ne)f1.0   null<1>:d     r1.6<0;1,0>:d     r31.1<0;1,0>:d  
        sync.nop                             null                             {Compacted,$4.src}
(W)     add (4|M0)               r10.0<1>:f    r8.0<1;1,0>:f     r9.0<1;1,0>:f    {I@3}
(f0.1)  sel (16|M0)              r3.0<1>:uw    r2.4<0;1,0>:uw    0x0:uw              {Compacted,F@2}
(f1.1)  sel (16|M0)              acc2.0<1>:uw  r2.4<0;1,0>:uw    0x0:uw             
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r10.4<1>:f    r10.0<0;1,0>:f    r10.2<0;1,0>:f   {F@1}
(W)     add (1|M0)               r10.5<1>:f    r10.1<0;1,0>:f    r10.3<0;1,0>:f  
        and (16|M0)   (ne)f0.1   null<1>:uw    r3.0<1;1,0>:uw    acc2.0<1;1,0>:uw {I@3}
(W)     add (1|M0)               r12.0<1>:ud   r5.0<0;1,0>:ud    r12.1<0;1,0>:ud  {Compacted,I@2}
(W)     add (1|M0)               r10.0<1>:f    r10.4<0;1,0>:f    r10.5<0;1,0>:f   {F@1}
(~f1.0) goto (16|M0)                         L11912                  L11912                
L11760:
(W)     mul (1|M0)               acc0.0<1>:ud  r31.1<0;1,0>:ud   r2.2<0;1,0>:uw  
(W)     mach (1|M0)              r4.0<1>:ud    r31.1<0;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r2.4<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r2.2<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.3<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r6.0<1>:ud    r123.0<0;1,0>:ud  r2.2<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r5.0<1>:d     r2.4<0;1,0>:d     r2.3<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r8.0<2>:f     r6.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r8.1<2>:ud    r7.0<0;0>:ud      r12.0<0;0>:ud     r5.0<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r8      r10:1   0x0            0x02008584           {A@1,$9} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L11912:
        join (16|M0)                         L17968                                
L11928:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                             
(W)     cmp (16|M0)   (gt)f1.0   null<1>:d     r31.0<0;1,0>:ud   0x1:uw             
        mov (16|M0)              r3.0<1>:f     r90.0<1;1,0>:f                   {Compacted,I@2}
(W)     mov (1|M0)               r8.0<1>:uw    0x1:uw                              {$9.src}
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,F@1}
(f1.0)  sel (16|M0)              acc0.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw              {I@1}
(f0.1)  sel (16|M0)              acc2.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw             
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
        and (16|M0)   (ne)f0.0   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.2<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.3<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r14.0<1>:f    r2.2<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(~f0.0) goto (16|M0)                         L12304                  L12304                
L12136:
(W)     add (1|M0)               r2.2<1>:d     r31.1<0;1,0>:d    1:w               {F@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.2<0;1,0>:ud    r2.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.2<0;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r123.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r10.0<2>:f    r7.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r10.1<2>:ud   r8.0<0;0>:ud      r12.0<0;0>:ud     r6.0<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r10     r14:1   0x0            0x02008584           {A@1,$10} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L12304:
        join (16|M0)                         L17968                                
L12320:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                             
(W)     cmp (16|M0)   (gt)f0.0   null<1>:d     r31.0<0;1,0>:ud   0x2:uw             
        mov (16|M0)              r3.0<1>:f     r92.0<1;1,0>:f                   {Compacted,I@2}
(W)     mov (1|M0)               r8.0<1>:uw    0x1:uw                             
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,F@1}
(f0.0)  sel (16|M0)              acc0.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw              {I@1}
(f0.1)  sel (16|M0)              acc2.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw             
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
        and (16|M0)   (ne)f1.1   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.2<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.3<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
        sync.nop                             null                             {Compacted,$10.src}
(W)     add (1|M0)               r14.0<1>:f    r2.2<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(~f1.1) goto (16|M0)                         L12704                  L12704                
L12536:
(W)     add (1|M0)               r2.2<1>:d     r31.1<0;1,0>:d    2:w               {F@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.2<0;1,0>:ud    r2.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.2<0;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r123.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r10.0<2>:f    r7.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r10.1<2>:ud   r8.0<0;0>:ud      r12.0<0;0>:ud     r6.0<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r10     r14:1   0x0            0x02008584           {A@1,$11} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L12704:
        join (16|M0)                         L17968                                
L12720:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                             
(W)     cmp (16|M0)   (gt)f1.1   null<1>:d     r31.0<0;1,0>:ud   0x3:uw             
        mov (16|M0)              r3.0<1>:f     r94.0<1;1,0>:f                   {Compacted,I@2}
(W)     mov (1|M0)               r8.0<1>:uw    0x1:uw                             
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,F@1}
(f1.1)  sel (16|M0)              acc0.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw              {I@1}
(f0.1)  sel (16|M0)              acc2.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw             
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
        and (16|M0)   (ne)f1.0   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.2<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.3<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
        sync.nop                             null                             {Compacted,$11.src}
(W)     add (1|M0)               r14.0<1>:f    r2.2<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(~f1.0) goto (16|M0)                         L13104                  L13104                
L12936:
(W)     add (1|M0)               r2.2<1>:d     r31.1<0;1,0>:d    3:w               {F@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.2<0;1,0>:ud    r2.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.2<0;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r123.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r10.0<2>:f    r7.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r10.1<2>:ud   r8.0<0;0>:ud      r12.0<0;0>:ud     r6.0<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r10     r14:1   0x0            0x02008584           {A@1,$12} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L13104:
        join (16|M0)                         L17968                                
L13120:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                             
(W)     cmp (16|M0)   (gt)f1.0   null<1>:d     r31.0<0;1,0>:ud   0x4:uw             
        mov (16|M0)              r3.0<1>:f     r96.0<1;1,0>:f                   {Compacted,I@2}
(W)     mov (1|M0)               r8.0<1>:uw    0x1:uw                             
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,F@1}
(f1.0)  sel (16|M0)              acc0.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw              {I@1}
(f0.1)  sel (16|M0)              acc2.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw             
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
        and (16|M0)   (ne)f0.0   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.2<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.3<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
        sync.nop                             null                             {Compacted,$12.src}
(W)     add (1|M0)               r14.0<1>:f    r2.2<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(~f0.0) goto (16|M0)                         L13504                  L13504                
L13336:
(W)     add (1|M0)               r2.2<1>:d     r31.1<0;1,0>:d    4:w               {F@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.2<0;1,0>:ud    r2.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.2<0;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r123.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r10.0<2>:f    r7.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r10.1<2>:ud   r8.0<0;0>:ud      r12.0<0;0>:ud     r6.0<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r10     r14:1   0x0            0x02008584           {A@1,$13} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L13504:
        join (16|M0)                         L17968                                
L13520:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                             
(W)     cmp (16|M0)   (gt)f0.0   null<1>:d     r31.0<0;1,0>:ud   0x5:uw             
        mov (16|M0)              r3.0<1>:f     r98.0<1;1,0>:f                   {Compacted,I@2}
(W)     mov (1|M0)               r8.0<1>:uw    0x1:uw                             
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,F@1}
(f0.0)  sel (16|M0)              acc0.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw              {I@1}
(f0.1)  sel (16|M0)              acc2.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw             
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
        and (16|M0)   (ne)f1.1   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.2<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.3<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
        sync.nop                             null                             {Compacted,$13.src}
(W)     add (1|M0)               r14.0<1>:f    r2.2<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(~f1.1) goto (16|M0)                         L13904                  L13904                
L13736:
(W)     add (1|M0)               r2.2<1>:d     r31.1<0;1,0>:d    5:w               {F@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.2<0;1,0>:ud    r2.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.2<0;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r123.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r10.0<2>:f    r7.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r10.1<2>:ud   r8.0<0;0>:ud      r12.0<0;0>:ud     r6.0<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r10     r14:1   0x0            0x02008584           {A@1,$14} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L13904:
        join (16|M0)                         L17968                                
L13920:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                             
(W)     cmp (16|M0)   (gt)f1.1   null<1>:d     r31.0<0;1,0>:ud   0x6:uw             
        mov (16|M0)              r3.0<1>:f     r100.0<1;1,0>:f                  {Compacted,I@2}
(W)     mov (1|M0)               r8.0<1>:uw    0x1:uw                             
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,F@1}
(f1.1)  sel (16|M0)              acc0.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw              {I@1}
(f0.1)  sel (16|M0)              acc2.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw             
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
        and (16|M0)   (ne)f1.0   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.2<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.3<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
        sync.nop                             null                             {Compacted,$14.src}
(W)     add (1|M0)               r14.0<1>:f    r2.2<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(~f1.0) goto (16|M0)                         L14304                  L14304                
L14136:
(W)     add (1|M0)               r2.2<1>:d     r31.1<0;1,0>:d    6:w               {F@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.2<0;1,0>:ud    r2.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.2<0;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r123.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r10.0<2>:f    r7.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r10.1<2>:ud   r8.0<0;0>:ud      r12.0<0;0>:ud     r6.0<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r10     r14:1   0x0            0x02008584           {A@1,$15} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L14304:
        join (16|M0)                         L17968                                
L14320:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                             
(W)     cmp (16|M0)   (gt)f1.0   null<1>:d     r31.0<0;1,0>:ud   0x7:uw             
        mov (16|M0)              r3.0<1>:f     r102.0<1;1,0>:f                  {Compacted,I@2}
(W)     mov (1|M0)               r8.0<1>:uw    0x1:uw                             
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,F@1}
(f1.0)  sel (16|M0)              acc0.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw              {I@1}
(f0.1)  sel (16|M0)              acc2.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw             
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
        and (16|M0)   (ne)f0.0   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.2<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.3<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
        sync.nop                             null                             {Compacted,$15.src}
(W)     add (1|M0)               r14.0<1>:f    r2.2<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(~f0.0) goto (16|M0)                         L14704                  L14704                
L14536:
(W)     add (1|M0)               r2.2<1>:d     r31.1<0;1,0>:d    7:w               {F@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.2<0;1,0>:ud    r2.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.2<0;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r123.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r10.0<2>:f    r7.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r10.1<2>:ud   r8.0<0;0>:ud      r12.0<0;0>:ud     r6.0<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r10     r14:1   0x0            0x02008584           {A@1,$0} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L14704:
        join (16|M0)                         L17968                                
L14720:
(W)     cmp (16|M0)   (lt)f0.1   null<1>:d     r123.3<0;1,0>:ud  r33.5<0;1,0>:ud 
(W)     mov (1|M0)               r2.4<1>:hf    0x1:hf                             
(W)     mov (16|M0)              r6.0<1>:f     0.0:f                               {Compacted}
(f0.1)  sel (16|M0)              r4.0<1>:uw    r2.4<0;1,0>:uw    0x0:uw              {Compacted,F@2}
(W)     cmp (16|M0)   (lt)f0.1   null<1>:d     r123.3<0;1,0>:ud  r33.5<0;1,0>:ud 
        mov (16|M0)              r6.0<1>:f     r104.0<1;1,0>:f                  {Compacted}
(W)     add (8|M0)               r8.0<1>:f     r6.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,F@1}
(f0.1)  cmp (16|M0)   (eq)f0.1   null<1>:w     r121.0<1;1,0>:w   0:w              
        cmp (16|M0)   (eq)f0.0   null<1>:w     r121.0<1;1,0>:w   0:w              
(W)     mov (4|M0)               r9.0<1>:ud    r8.4<1;1,0>:ud                   {F@1}
(W)     addc (1|M0)              r12.0<1>:ud   r33.0<0;1,0>:ud   0xC:ud              {AccWrEn}
(f0.1)  cmp (16|M0)   (ne)f0.1   null<1>:d     r1.6<0;1,0>:d     r31.1<0;1,0>:d  
        sync.nop                             null                             {Compacted,$0.src}
(W)     add (4|M0)               r10.0<1>:f    r8.0<1;1,0>:f     r9.0<1;1,0>:f    {I@3}
(f0.0)  sel (16|M0)              acc2.0<1>:uw  r2.4<0;1,0>:uw    0x0:uw             
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r10.4<1>:f    r10.0<0;1,0>:f    r10.2<0;1,0>:f   {F@1}
(W)     add (1|M0)               r10.5<1>:f    r10.1<0;1,0>:f    r10.3<0;1,0>:f  
        and (16|M0)   (ne)f0.0   null<1>:uw    acc2.0<1;1,0>:uw  r4.0<1;1,0>:uw  
(W)     add (1|M0)               r31.2<1>:ud   r5.0<0;1,0>:ud    r12.1<0;1,0>:ud  {I@2}
(W)     add (1|M0)               r10.0<1>:f    r10.4<0;1,0>:f    r10.5<0;1,0>:f   {F@1}
(~f0.1) goto (16|M0)                         L15176                  L15176                
L15024:
(W)     mul (1|M0)               acc0.0<1>:ud  r31.1<0;1,0>:ud   r2.2<0;1,0>:uw  
(W)     mach (1|M0)              r4.0<1>:ud    r31.1<0;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r2.4<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r2.2<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.3<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r6.0<1>:ud    r12.0<0;1,0>:ud   r2.2<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r5.0<1>:d     r2.4<0;1,0>:d     r2.3<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r8.0<2>:f     r6.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r8.1<2>:ud    r7.0<0;0>:ud      r31.2<0;0>:ud     r5.0<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r8      r10:1   0x0            0x02008584           {A@1,$1} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L15176:
        join (16|M0)                         L17968                                
L15192:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                             
(W)     cmp (16|M0)   (gt)f1.1   null<1>:d     r31.0<0;1,0>:ud   0x1:uw             
        mov (16|M0)              r3.0<1>:f     r106.0<1;1,0>:f                  {Compacted,I@2}
(W)     mov (1|M0)               r8.0<1>:uw    0x1:uw                              {$1.src}
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,F@1}
(f1.1)  sel (16|M0)              acc0.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw              {I@1}
(f0.0)  sel (16|M0)              acc2.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw             
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
        and (16|M0)   (ne)f1.1   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.2<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.3<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r14.0<1>:f    r2.2<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(~f1.1) goto (16|M0)                         L15568                  L15568                
L15400:
(W)     add (1|M0)               r2.2<1>:d     r31.1<0;1,0>:d    1:w               {F@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.2<0;1,0>:ud    r2.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.2<0;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r12.0<0;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r10.0<2>:f    r7.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r10.1<2>:ud   r8.0<0;0>:ud      r31.2<0;0>:ud     r6.0<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r10     r14:1   0x0            0x02008584           {A@1,$2} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L15568:
        join (16|M0)                         L17968                                
L15584:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                             
(W)     cmp (16|M0)   (gt)f1.0   null<1>:d     r31.0<0;1,0>:ud   0x2:uw             
        mov (16|M0)              r3.0<1>:f     r108.0<1;1,0>:f                  {Compacted,I@2}
(W)     mov (1|M0)               r8.0<1>:uw    0x1:uw                             
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,F@1}
(f1.0)  sel (16|M0)              acc0.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw              {I@1}
(f0.0)  sel (16|M0)              acc2.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw             
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
        and (16|M0)   (ne)f1.0   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.2<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.3<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
        sync.nop                             null                             {Compacted,$2.src}
(W)     add (1|M0)               r14.0<1>:f    r2.2<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(~f1.0) goto (16|M0)                         L15968                  L15968                
L15800:
(W)     add (1|M0)               r2.2<1>:d     r31.1<0;1,0>:d    2:w               {F@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.2<0;1,0>:ud    r2.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.2<0;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r12.0<0;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r10.0<2>:f    r7.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r10.1<2>:ud   r8.0<0;0>:ud      r31.2<0;0>:ud     r6.0<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r10     r14:1   0x0            0x02008584           {A@1,$3} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L15968:
        join (16|M0)                         L17968                                
L15984:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                             
(W)     cmp (16|M0)   (gt)f0.1   null<1>:d     r31.0<0;1,0>:ud   0x3:uw             
        mov (16|M0)              r3.0<1>:f     r110.0<1;1,0>:f                  {Compacted,I@2}
(W)     mov (1|M0)               r8.0<1>:uw    0x1:uw                             
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,F@1}
(f0.1)  sel (16|M0)              acc0.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw              {I@1}
(f0.0)  sel (16|M0)              acc2.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw             
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
        and (16|M0)   (ne)f0.1   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.2<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.3<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
        sync.nop                             null                             {Compacted,$3.src}
(W)     add (1|M0)               r14.0<1>:f    r2.2<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(~f0.1) goto (16|M0)                         L16368                  L16368                
L16200:
(W)     add (1|M0)               r2.2<1>:d     r31.1<0;1,0>:d    3:w               {F@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.2<0;1,0>:ud    r2.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.2<0;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r12.0<0;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r10.0<2>:f    r7.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r10.1<2>:ud   r8.0<0;0>:ud      r31.2<0;0>:ud     r6.0<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r10     r14:1   0x0            0x02008584           {A@1,$4} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L16368:
        join (16|M0)                         L17968                                
L16384:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                             
(W)     cmp (16|M0)   (gt)f1.1   null<1>:d     r31.0<0;1,0>:ud   0x4:uw             
        mov (16|M0)              r3.0<1>:f     r112.0<1;1,0>:f                  {Compacted,I@2}
(W)     mov (1|M0)               r8.0<1>:uw    0x1:uw                             
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,F@1}
(f1.1)  sel (16|M0)              acc0.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw              {I@1}
(f0.0)  sel (16|M0)              acc2.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw             
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
        and (16|M0)   (ne)f1.1   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.2<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.3<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
        sync.nop                             null                             {Compacted,$4.src}
(W)     add (1|M0)               r14.0<1>:f    r2.2<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(~f1.1) goto (16|M0)                         L16768                  L16768                
L16600:
(W)     add (1|M0)               r2.2<1>:d     r31.1<0;1,0>:d    4:w               {F@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.2<0;1,0>:ud    r2.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.2<0;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r12.0<0;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r10.0<2>:f    r7.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r10.1<2>:ud   r8.0<0;0>:ud      r31.2<0;0>:ud     r6.0<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r10     r14:1   0x0            0x02008584           {A@1,$9} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L16768:
        join (16|M0)                         L17968                                
L16784:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                             
(W)     cmp (16|M0)   (gt)f1.0   null<1>:d     r31.0<0;1,0>:ud   0x5:uw             
        mov (16|M0)              r3.0<1>:f     r114.0<1;1,0>:f                  {Compacted,I@2}
(W)     mov (1|M0)               r8.0<1>:uw    0x1:uw                             
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,F@1}
(f1.0)  sel (16|M0)              acc0.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw              {I@1}
(f0.0)  sel (16|M0)              acc2.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw             
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
        and (16|M0)   (ne)f1.0   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.2<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.3<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
        sync.nop                             null                             {Compacted,$9.src}
(W)     add (1|M0)               r14.0<1>:f    r2.2<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(~f1.0) goto (16|M0)                         L17168                  L17168                
L17000:
(W)     add (1|M0)               r2.2<1>:d     r31.1<0;1,0>:d    5:w               {F@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.2<0;1,0>:ud    r2.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.2<0;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r12.0<0;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r10.0<2>:f    r7.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r10.1<2>:ud   r8.0<0;0>:ud      r31.2<0;0>:ud     r6.0<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r10     r14:1   0x0            0x02008584           {A@1,$10} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L17168:
        join (16|M0)                         L17968                                
L17184:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                             
(W)     cmp (16|M0)   (gt)f0.1   null<1>:d     r31.0<0;1,0>:ud   0x6:uw             
        mov (16|M0)              r3.0<1>:f     r116.0<1;1,0>:f                  {Compacted,I@2}
(W)     mov (1|M0)               r8.0<1>:uw    0x1:uw                             
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,F@1}
(f0.1)  sel (16|M0)              acc0.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw              {I@1}
(f0.0)  sel (16|M0)              acc2.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw             
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
        and (16|M0)   (ne)f0.1   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.2<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.3<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
        sync.nop                             null                             {Compacted,$10.src}
(W)     add (1|M0)               r14.0<1>:f    r2.2<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(~f0.1) goto (16|M0)                         L17568                  L17568                
L17400:
(W)     add (1|M0)               r2.2<1>:d     r31.1<0;1,0>:d    6:w               {F@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.2<0;1,0>:ud    r2.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.2<0;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r12.0<0;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r10.0<2>:f    r7.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r10.1<2>:ud   r8.0<0;0>:ud      r31.2<0;0>:ud     r6.0<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r10     r14:1   0x0            0x02008584           {A@1,$11} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L17568:
        join (16|M0)                         L17968                                
L17584:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                             
(W)     cmp (16|M0)   (gt)f1.1   null<1>:d     r31.0<0;1,0>:ud   0x7:uw             
        mov (16|M0)              r3.0<1>:f     r118.0<1;1,0>:f                  {Compacted,I@2}
(W)     mov (1|M0)               r8.0<1>:uw    0x1:uw                             
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,F@1}
(f1.1)  sel (16|M0)              acc0.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw              {I@1}
(f0.0)  sel (16|M0)              acc2.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw             
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
        and (16|M0)   (ne)f1.1   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.2<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.3<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
        sync.nop                             null                             {Compacted,$11.src}
(W)     add (1|M0)               r14.0<1>:f    r2.2<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(~f1.1) goto (16|M0)                         L17968                  L17968                
L17800:
(W)     add (1|M0)               r2.2<1>:d     r31.1<0;1,0>:d    7:w               {F@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.2<0;1,0>:ud    r2.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.2<0;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r12.0<0;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r10.0<2>:f    r7.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r10.1<2>:ud   r8.0<0;0>:ud      r31.2<0;0>:ud     r6.0<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r10     r14:1   0x0            0x02008584           {A@1,$12} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L17968:
        join (16|M0)                         L17984                                
L17984:
(W)     mov (8|M0)               r127.0<1>:f   r120.0<1;1,0>:f                  {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L18008:
(W)     mov (16|M0)              null<1>:ud    0xCC83365A:ud                             
(W)     mov (16|M0)              null<1>:ud    0x12C59EBC:ud                             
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
