// dense_bf16_verify with four rows a subgroup (R 4, 64 rows a group, grid (n + 63) / 64) instead of two: each block read feeds four row sums, the token loop unchanged. Compiled from a throwaway .cl with R 4 (not hand-edited); 128 registers, no spills.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r40.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     shl (1|M0)               r2.1<1>:d     r40.1<0;1,0>:d    6:w               {Compacted,A@1}
(W)     shl (1|M0)               r2.2<1>:d     r40.8<0;1,0>:ub   2:w              
(W)     add (1|M0)               r41.3<1>:d    r2.1<0;1,0>:d     r2.2<0;1,0>:d    {I@1}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r41.3<0;1,0>:ud   r1.7<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L16888                  L16888                
L184:
(W)     add (1|M0)               r2.1<1>:d     r1.7<0;1,0>:d     -1:w              
(W)     or (1|M0)                r79.2<1>:d    r41.3<0;1,0>:d    1:w              
(W)     sel (1|M0)    (lt)f0.0   r2.2<1>:ud    r41.3<0;1,0>:ud   r2.1<0;1,0>:ud   {I@2}
(W)     sel (1|M0)    (lt)f0.0   r9.0<1>:ud    r79.2<0;1,0>:ud   r2.1<0;1,0>:ud   {I@2}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.2<0;1,0>:ud    r1.12<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.2<0;1,0>:ud    r1.6<0;1,0>:ud   {AccWrEn}
(W)     or (1|M0)                r79.3<1>:d    r41.3<0;1,0>:d    2:w               {Compacted}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     1:w               {Compacted,I@3}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     1:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    31:w              
(W)     addc (1|M0)              r7.0<1>:ud    r5.0<0;1,0>:ud    r1.2<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r9.0<0;1,0>:ud    r1.12<0;1,0>:uw 
(W)     mach (1|M0)              r11.0<1>:ud   r9.0<0;1,0>:ud    r1.6<0;1,0>:ud   {AccWrEn}
(W)     add3 (1|M0)              r41.2<1>:ud   r8.0<0;0>:ud      r6.0<0;0>:ud      r1.3<0>:ud       {I@3}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     sel (1|M0)    (lt)f0.0   r6.0<1>:ud    r79.3<0;1,0>:ud   r2.1<0;1,0>:ud  
(W)     shl (1|M0)               r2.2<1>:d     r10.0<0;1,0>:d    1:w               {Compacted,I@2}
(W)     mov (1|M0)               r12.3<1>:ud   r7.0<0;1,0>:ud                  
(W)     addc (1|M0)              r4.0<1>:ud    r2.2<0;1,0>:ud    r1.2<0;1,0>:ud   {AccWrEn,I@2}
(W)     shl (1|M0)               r2.4<1>:d     r11.0<0;1,0>:d    1:w               {Compacted}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r6.0<0;1,0>:ud    r1.12<0;1,0>:uw 
(W)     mach (1|M0)              r8.0<1>:ud    r6.0<0;1,0>:ud    r1.6<0;1,0>:ud   {AccWrEn}
(W)     shr (1|M0)               r2.3<1>:ud    r10.0<0;1,0>:ud   31:w              
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     or (1|M0)                r79.4<1>:d    r41.3<0;1,0>:d    3:w              
(W)     or (1|M0)                r3.0<1>:d     r2.4<0;1,0>:d     r2.3<0;1,0>:d    {I@3}
(W)     shl (1|M0)               r9.0<1>:d     r7.0<0;1,0>:d     1:w               {Compacted,I@3}
(W)     mov (1|M0)               r12.2<1>:ud   r4.0<0;1,0>:ud                  
(W)     add3 (1|M0)              r41.1<1>:ud   r5.0<0;0>:ud      r3.0<0;0>:ud      r1.3<0>:ud       {I@3}
(W)     addc (1|M0)              r4.0<1>:ud    r9.0<0;1,0>:ud    r1.2<0;1,0>:ud   {AccWrEn,I@3}
(W)     sel (1|M0)    (lt)f0.0   r5.0<1>:ud    r79.4<0;1,0>:ud   r2.1<0;1,0>:ud  
(W)     shl (1|M0)               r9.2<1>:d     r8.0<0;1,0>:d     1:w               {Compacted}
(W)     shr (1|M0)               r9.1<1>:ud    r7.0<0;1,0>:ud    31:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r5.0<0;1,0>:ud    r1.12<0;1,0>:uw  {I@4}
(W)     mov (8|M0)               r42.0<1>:w    0x76543210:v                              
(W)     or (1|M0)                r2.2<1>:d     r9.2<0;1,0>:d     r9.1<0;1,0>:d    {I@4}
(W)     mach (1|M0)              r11.0<1>:ud   r5.0<0;1,0>:ud    r1.6<0;1,0>:ud   {AccWrEn}
(W)     add3 (1|M0)              r41.0<1>:ud   r3.0<0;0>:ud      r2.2<0;0>:ud      r1.3<0>:ud       {I@2}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        shl (8|M0)               r3.0<1>:w     r42.0<1;1,0>:w    1:w              
(W)     shr (1|M0)               r42.6<1>:ud   r1.6<0;1,0>:ud    6:w              
(W)     shl (1|M0)               r6.0<1>:d     r10.0<0;1,0>:d    1:w               {Compacted,I@3}
        mov (8|M0)               r8.0<1>:d     r3.0<1;1,0>:uw                   {I@3}
(W)     shl (1|M0)               r6.2<1>:d     r11.0<0;1,0>:d    1:w               {Compacted}
(W)     shr (1|M0)               r6.1<1>:ud    r10.0<0;1,0>:ud   31:w              
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r42.6<0;1,0>:d    0:w               {I@5}
(W)     addc (1|M0)              r12.0<1>:ud   r6.0<0;1,0>:ud    r1.2<0;1,0>:ud   {AccWrEn,I@5}
        shl (8|M0)               r9.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@5}
(W)     mov (1|M0)               r12.1<1>:ud   r4.0<0;1,0>:ud                  
(W)     or (1|M0)                r7.0<1>:d     r6.2<0;1,0>:d     r6.1<0;1,0>:d    {I@5}
        shr (8|M0)               acc2.0<1>:ud  r8.0<1;1,0>:ud    30:w              
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r43.0<1>:ud   r9.0<1;1,0>:ud    r1.0<0;1,0>:ud   {AccWrEn,Compacted,I@5}
(W)     add3 (1|M0)              r41.4<1>:ud   r4.0<0;0>:ud      r7.0<0;0>:ud      r1.3<0>:ud       {I@2}
        add3 (8|M0)              r76.0<1>:ud   acc0.0<1;0>:ud    acc2.0<1;0>:ud    r1.1<0>:ud      
(~f0.0) goto (8|M0)                          L1408                  L1408                
L1008:
        mov (8|M0)               r75.0<1>:ud   0x0:ud                             
        mov (8|M0)               r74.0<1>:ud   0x0:ud                             
        mov (8|M0)               r73.0<1>:ud   0x0:ud                             
        mov (8|M0)               r72.0<1>:ud   0x0:ud                             
        mov (8|M0)               r71.0<1>:ud   0x0:ud                             
        mov (8|M0)               r70.0<1>:ud   0x0:ud                             
        mov (8|M0)               r69.0<1>:ud   0x0:ud                             
        mov (8|M0)               r68.0<1>:ud   0x0:ud                             
        mov (8|M0)               r67.0<1>:ud   0x0:ud                             
        mov (8|M0)               r66.0<1>:ud   0x0:ud                             
        mov (8|M0)               r65.0<1>:ud   0x0:ud                             
        mov (8|M0)               r64.0<1>:ud   0x0:ud                             
        mov (8|M0)               r63.0<1>:ud   0x0:ud                             
        mov (8|M0)               r62.0<1>:ud   0x0:ud                             
        mov (8|M0)               r61.0<1>:ud   0x0:ud                             
        mov (8|M0)               r60.0<1>:ud   0x0:ud                             
        mov (8|M0)               r59.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r58.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r57.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r56.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r55.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r54.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r53.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r52.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r51.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r50.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r49.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r48.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r47.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r46.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r45.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r44.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L1408                  L9240                
L1408:
        join (8|M0)                          L9240                                
L1424:
(W)     mul (1|M0)               acc0.0<1>:ud  r1.6<0;1,0>:ud    0xC:uw             
(W)     mach (1|M0)              r4.0<1>:ud    r1.6<0;1,0>:ud    0xC:ud              {AccWrEn}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r2.0<0;1,0>:d     0:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r1.6<0;1,0>:ud    0x14:uw             
(W)     mach (1|M0)              r6.0<1>:ud    r1.6<0;1,0>:ud    0x14:ud              {AccWrEn}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r2.0<0;1,0>:ud    0x1:uw             
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r1.6<0;1,0>:ud    0x18:uw             
(W)     mach (1|M0)              r8.0<1>:ud    r1.6<0;1,0>:ud    0x18:ud              {AccWrEn}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r2.0<0;1,0>:ud    0x2:uw             
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r1.6<0;1,0>:ud    0x1C:uw             
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r2.0<0;1,0>:ud    0x3:uw             
(W)     mov (1|M0)               r77.7<1>:d    r4.0<0;1,0>:d                   
(W)     mov (1|M0)               r78.12<1>:uw  f0.0<0;1,0>:uw                   {Compacted}
(W)     mach (1|M0)              r4.0<1>:ud    r1.6<0;1,0>:ud    0x1C:ud              {AccWrEn}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r2.0<0;1,0>:ud    0x4:uw             
(W)     mov (1|M0)               r78.1<1>:ud   r3.0<0;1,0>:ud                  
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r78.5<1>:d    r1.6<0;1,0>:d     2:w              
(W)     shr (1|M0)               r78.4<1>:ud   r1.6<0;1,0>:ud    30:w              
(W)     shl (1|M0)               r78.3<1>:d    r1.6<0;1,0>:d     3:w              
(W)     shr (1|M0)               r78.2<1>:ud   r1.6<0;1,0>:ud    29:w              
(W)     shl (1|M0)               r77.6<1>:d    r1.6<0;1,0>:d     4:w              
(W)     shr (1|M0)               r42.5<1>:ud   r1.6<0;1,0>:ud    28:w              
        mov (8|M0)               r44.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r45.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r46.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r47.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r75.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r74.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r73.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r72.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r71.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r70.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r69.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r68.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r67.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r66.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r65.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r64.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r63.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r62.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r61.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r60.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r59.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r58.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r57.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r56.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r55.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r54.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r53.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r52.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r51.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r50.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r49.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r48.0<1>:f    0.0:f                               {Compacted}
(W)     mov (4|M0)               r77.0<1>:f    r12.0<1;1,0>:f                  
(W)     mov (1|M0)               r42.7<1>:d    0:w                              
(W)     mov (1|M0)               r41.7<1>:d    r6.0<0;1,0>:d                   
(W)     mov (1|M0)               r42.4<1>:ud   r5.0<0;1,0>:ud                  
(W)     mov (1|M0)               r78.13<1>:uw  f1.1<0;1,0>:uw                  
(W)     mov (1|M0)               r41.5<1>:d    r8.0<0;1,0>:d                   
(W)     mov (1|M0)               r41.6<1>:ud   r7.0<0;1,0>:ud                  
(W)     mov (1|M0)               r78.14<1>:uw  f1.0<0;1,0>:uw                   {Compacted}
(W)     mov (1|M0)               r78.15<1>:uw  f0.1<0;1,0>:uw                  
(W)     mov (1|M0)               r77.4<1>:d    r4.0<0;1,0>:d                   
(W)     mov (1|M0)               r79.2<1>:uw   f0.0<0;1,0>:uw                   {Compacted}
(W)     mov (1|M0)               r77.5<1>:ud   r3.0<0;1,0>:ud                  
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r2.0<0;1,0>:ud    0x5:uw             
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r2.0<0;1,0>:ud    0x6:uw             
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r2.0<0;1,0>:ud    0x7:uw             
L2280:
(W)     mov (1|M0)               r2.2<2>:d     r77.3<0;1,0>:d                   {F@1}
(W)     mov (1|M0)               r2.3<2>:d     r41.2<0;1,0>:d                  
(W)     mov (1|M0)               r2.4<2>:d     r77.2<0;1,0>:d                  
(W)     mov (1|M0)               r2.5<2>:d     r41.1<0;1,0>:d                  
(W)     mov (1|M0)               r2.6<2>:d     r77.1<0;1,0>:d                  
(W)     mov (1|M0)               r2.7<2>:d     r41.0<0;1,0>:d                  
(W)     mov (1|M0)               r3.2<2>:d     r77.0<0;1,0>:d                  
(W)     mov (1|M0)               r3.3<2>:d     r41.4<0;1,0>:d                  
        sync.nop                             null                             {Compacted,$1.src}
(W)     mov (2|M0)               r6.0<1>:ud    r2.2<1;1,0>:ud                   {I@7}
        sync.nop                             null                             {Compacted,$3.src}
(W)     mov (2|M0)               r7.0<1>:ud    r2.4<1;1,0>:ud                   {I@6}
        sync.nop                             null                             {Compacted,$4.src}
(W)     mov (2|M0)               r8.0<1>:ud    r2.6<1;1,0>:ud                   {I@5}
        sync.nop                             null                             {Compacted,$2.src}
(W)     mov (2|M0)               r9.0<1>:ud    r3.2<1;1,0>:ud                   {I@4}
(W)     send.ugm (1|M0)          r36      r6      null:0  0x0            0x0240E580           {A@4,$1} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     send.ugm (1|M0)          r32      r7      null:0  0x0            0x0240E580           {A@3,$3} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     send.ugm (1|M0)          r28      r8      null:0  0x0            0x0240E580           {A@2,$4} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     send.ugm (1|M0)          r24      r9      null:0  0x0            0x0240E580           {A@1,$2} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     addc (1|M0)              r81.0<1>:ud   r77.3<0;1,0>:ud   0x80:ud              {AccWrEn}
(W)     mov (1|M0)               f1.1<1>:uw    r78.12<0;1,0>:uw                
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r80.0<1>:ud   r77.2<0;1,0>:ud   0x80:ud              {AccWrEn}
(W)     add (1|M0)               r41.2<1>:ud   r3.0<0;1,0>:ud    r41.2<0;1,0>:ud  {I@2}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r79.0<1>:ud   r77.1<0;1,0>:ud   0x80:ud              {AccWrEn}
(W)     add (1|M0)               r41.1<1>:ud   r4.0<0;1,0>:ud    r41.1<0;1,0>:ud  {I@2}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r78.0<1>:ud   r77.0<0;1,0>:ud   0x80:ud              {AccWrEn}
(W)     add (1|M0)               r41.0<1>:ud   r5.0<0;1,0>:ud    r41.0<0;1,0>:ud  {Compacted,I@2}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r41.4<1>:ud   r10.0<0;1,0>:ud   r41.4<0;1,0>:ud  {I@1}
(f1.1)  goto (8|M0)                          L9072                  L9072                
L2752:
        mov (8|M0)               r4.0<2>:d     r43.0<1;1,0>:d                  
        addc (8|M0)              r3.0<1>:ud    r43.0<1;1,0>:ud   0x40:ud              {AccWrEn,Compacted}
        mov (8|M0)               r4.1<2>:d     r76.0<1;1,0>:d                  
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,$4.src}
        sync.allrd                           ($1,$3)                
        send.ugm (8|M0)          r6       r4      null:0  0x0            0x04201580           {A@2,$5} // wr:2+0, rd:2; load.ugm.d32x2.a64
        addc (8|M0)              r9.0<1>:ud    r43.0<1;1,0>:ud   0x80:ud              {AccWrEn,Compacted,$2.src}
        add (8|M0)               r10.1<2>:ud   r8.0<1;1,0>:ud    r76.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M0)               r10.0<2>:d    r3.0<1;1,0>:d                   
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        send.ugm (8|M0)          r12      r10     null:0  0x0            0x04201580           {A@2,$6} // wr:2+0, rd:2; load.ugm.d32x2.a64
        addc (8|M0)              r15.0<1>:ud   r43.0<1;1,0>:ud   0xC0:ud              {AccWrEn,Compacted}
        add (8|M0)               r16.1<2>:ud   r14.0<1;1,0>:ud   r76.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M0)               r16.0<2>:d    r9.0<1;1,0>:d                   
        mov (8|M0)               r20.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        send.ugm (8|M0)          r18      r16     null:0  0x0            0x04201580           {A@2,$7} // wr:2+0, rd:2; load.ugm.d32x2.a64
        add (8|M0)               r22.1<2>:ud   r20.0<1;1,0>:ud   r76.0<1;1,0>:ud  {Compacted,I@1}
        mov (8|M0)               r22.0<2>:d    r15.0<1;1,0>:d                  
        shl (8|M0)               r109.0<1>:d   r36.0<1;1,0>:d    16:w               {Compacted,$1.dst}
        send.ugm (8|M0)          r4       r22     null:0  0x0            0x04201580           {A@2,$8} // wr:2+0, rd:2; load.ugm.d32x2.a64
        shl (8|M0)               r102.0<1>:d   r32.0<1;1,0>:d    16:w               {Compacted,$3.dst}
        shl (8|M0)               r95.0<1>:d    r28.0<1;1,0>:d    16:w               {Compacted,$4.dst}
        shl (8|M0)               r88.0<1>:d    r24.0<1;1,0>:d    16:w               {Compacted,$2.dst}
        and (8|M0)               r108.0<1>:d   r36.0<1;1,0>:d    -65536:d              
        and (8|M0)               r101.0<1>:d   r32.0<1;1,0>:d    -65536:d              
        and (8|M0)               r94.0<1>:d    r28.0<1;1,0>:d    -65536:d              
        and (8|M0)               r87.0<1>:d    r24.0<1;1,0>:d    -65536:d              
        shl (8|M0)               r107.0<1>:d   r37.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r100.0<1>:d   r33.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r93.0<1>:d    r29.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r86.0<1>:d    r25.0<1;1,0>:d    16:w               {Compacted}
        and (8|M0)               r106.0<1>:d   r37.0<1;1,0>:d    -65536:d              
        and (8|M0)               r99.0<1>:d    r33.0<1;1,0>:d    -65536:d              
        and (8|M0)               r92.0<1>:d    r29.0<1;1,0>:d    -65536:d              
        and (8|M0)               r85.0<1>:d    r25.0<1;1,0>:d    -65536:d              
        shl (8|M0)               r105.0<1>:d   r38.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r98.0<1>:d    r34.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r91.0<1>:d    r30.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r84.0<1>:d    r26.0<1;1,0>:d    16:w               {Compacted}
        and (8|M0)               r104.0<1>:d   r38.0<1;1,0>:d    -65536:d              
        and (8|M0)               r97.0<1>:d    r34.0<1;1,0>:d    -65536:d              
        and (8|M0)               r90.0<1>:d    r30.0<1;1,0>:d    -65536:d              
        and (8|M0)               r83.0<1>:d    r26.0<1;1,0>:d    -65536:d              
        shl (8|M0)               r103.0<1>:d   r39.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r96.0<1>:d    r35.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r89.0<1>:d    r31.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r82.0<1>:d    r27.0<1;1,0>:d    16:w               {Compacted}
(W)     mov (1|M0)               f1.1<1>:uw    r78.13<0;1,0>:uw                
        and (8|M0)               r110.0<1>:d   r39.0<1;1,0>:d    -65536:d              
        and (8|M0)               r111.0<1>:d   r35.0<1;1,0>:d    -65536:d              
        and (8|M0)               r112.0<1>:d   r31.0<1;1,0>:d    -65536:d              
        and (8|M0)               r113.0<1>:d   r27.0<1;1,0>:d    -65536:d              
        mad (8|M0)               acc0.0<1>:f   r48.0<1;0>:f      r6.0<1;0>:f       r109.0<1>:f      {Compacted,$5.dst}
        mad (8|M0)               acc1.0<1>:f   r49.0<1;0>:f      r6.0<1;0>:f       r102.0<1>:f      {Compacted}
        mad (8|M0)               acc2.0<1>:f   r50.0<1;0>:f      r6.0<1;0>:f       r95.0<1>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r51.0<1;0>:f      r6.0<1;0>:f       r88.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r7.0<1;0>:f       r108.0<1>:f     
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r7.0<1;0>:f       r101.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r7.0<1;0>:f       r94.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r7.0<1;0>:f       r87.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r12.0<1;0>:f      r107.0<1>:f      {$6.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r12.0<1;0>:f      r100.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r12.0<1;0>:f      r93.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r12.0<1;0>:f      r86.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r13.0<1;0>:f      r106.0<1>:f     
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r13.0<1;0>:f      r99.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r13.0<1;0>:f      r92.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r13.0<1;0>:f      r85.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r18.0<1;0>:f      r105.0<1>:f      {$7.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r18.0<1;0>:f      r98.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r18.0<1;0>:f      r91.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r18.0<1;0>:f      r84.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r19.0<1;0>:f      r104.0<1>:f     
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r19.0<1;0>:f      r97.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r19.0<1;0>:f      r90.0<1>:f       {I@7}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r19.0<1;0>:f      r83.0<1>:f       {I@7}
        sync.nop                             null                             {Compacted,$8.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r4.0<1;0>:f       r103.0<1>:f      {I@7}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r4.0<1;0>:f       r96.0<1>:f       {I@7}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r4.0<1;0>:f       r89.0<1>:f       {I@7}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r4.0<1;0>:f       r82.0<1>:f       {I@6}
        mad (8|M0)               r48.0<1>:f    acc0.0<1;0>:f     r5.0<1;0>:f       r110.0<1>:f      {I@4}
        mad (8|M0)               r49.0<1>:f    acc1.0<1;0>:f     r5.0<1;0>:f       r111.0<1>:f      {I@3}
        mad (8|M0)               r50.0<1>:f    acc2.0<1;0>:f     r5.0<1;0>:f       r112.0<1>:f      {I@2}
        mad (8|M0)               r51.0<1>:f    acc3.0<1;0>:f     r5.0<1;0>:f       r113.0<1>:f      {I@1}
(~f1.1) goto (8|M0)                          L9072                  L9072                
L3888:
        addc (8|M0)              r3.0<1>:ud    r43.0<1;1,0>:ud   r78.5<0;1,0>:ud  {AccWrEn,Compacted,A@3}
(W)     mov (1|M0)               f1.1<1>:uw    r78.14<0;1,0>:uw                
        add3 (8|M0)              r4.0<1>:ud    acc0.0<1;0>:ud    r76.0<1;0>:ud     r78.4<0>:ud     
        mov (8|M0)               r6.0<2>:d     r3.0<1;1,0>:d                    {I@3}
        addc (8|M0)              r5.0<1>:ud    r3.0<1;1,0>:ud    0x40:ud              {AccWrEn,Compacted,F@1}
        mov (8|M0)               r6.1<2>:d     r4.0<1;1,0>:d                    {I@3}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        send.ugm (8|M0)          r8       r6      null:0  0x0            0x04201580           {A@2,$9} // wr:2+0, rd:2; load.ugm.d32x2.a64
        addc (8|M0)              r11.0<1>:ud   r3.0<1;1,0>:ud    0x80:ud              {AccWrEn,Compacted}
        add (8|M0)               r12.1<2>:ud   r10.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r12.0<2>:d    r5.0<1;1,0>:d                   
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        send.ugm (8|M0)          r14      r12     null:0  0x0            0x04201580           {A@2,$10} // wr:2+0, rd:2; load.ugm.d32x2.a64
        addc (8|M0)              r17.0<1>:ud   r3.0<1;1,0>:ud    0xC0:ud              {AccWrEn,Compacted}
        add (8|M0)               r18.1<2>:ud   r16.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r18.0<2>:d    r11.0<1;1,0>:d                  
        mov (8|M0)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        send.ugm (8|M0)          r20      r18     null:0  0x0            0x04201580           {A@2,$11} // wr:2+0, rd:2; load.ugm.d32x2.a64
        add (8|M0)               r24.1<2>:ud   r22.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,I@1}
        mov (8|M0)               r24.0<2>:d    r17.0<1;1,0>:d                  
        send.ugm (8|M0)          r6       r24     null:0  0x0            0x04201580           {A@1,$12} // wr:2+0, rd:2; load.ugm.d32x2.a64
        mad (8|M0)               acc0.0<1>:f   r52.0<1;0>:f      r8.0<1;0>:f       r109.0<1>:f      {Compacted,$9.dst}
        mad (8|M0)               acc1.0<1>:f   r53.0<1;0>:f      r8.0<1;0>:f       r102.0<1>:f      {Compacted}
        mad (8|M0)               acc2.0<1>:f   r54.0<1;0>:f      r8.0<1;0>:f       r95.0<1>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r55.0<1;0>:f      r8.0<1;0>:f       r88.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r9.0<1;0>:f       r108.0<1>:f     
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r9.0<1;0>:f       r101.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r9.0<1;0>:f       r94.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r9.0<1;0>:f       r87.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r14.0<1;0>:f      r107.0<1>:f      {$10.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r14.0<1;0>:f      r100.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r14.0<1;0>:f      r93.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r14.0<1;0>:f      r86.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r15.0<1;0>:f      r106.0<1>:f     
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r15.0<1;0>:f      r99.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r15.0<1;0>:f      r92.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r15.0<1;0>:f      r85.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r20.0<1;0>:f      r105.0<1>:f      {$11.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r20.0<1;0>:f      r98.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r20.0<1;0>:f      r91.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r20.0<1;0>:f      r84.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r21.0<1;0>:f      r104.0<1>:f     
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r21.0<1;0>:f      r97.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r21.0<1;0>:f      r90.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r21.0<1;0>:f      r83.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r6.0<1;0>:f       r103.0<1>:f      {$12.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r6.0<1;0>:f       r96.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r6.0<1;0>:f       r89.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r6.0<1;0>:f       r82.0<1>:f      
        mad (8|M0)               r52.0<1>:f    acc0.0<1;0>:f     r7.0<1;0>:f       r110.0<1>:f     
        mad (8|M0)               r53.0<1>:f    acc1.0<1;0>:f     r7.0<1;0>:f       r111.0<1>:f     
        mad (8|M0)               r54.0<1>:f    acc2.0<1;0>:f     r7.0<1;0>:f       r112.0<1>:f     
        mad (8|M0)               r55.0<1>:f    acc3.0<1;0>:f     r7.0<1;0>:f       r113.0<1>:f     
(~f1.1) goto (8|M0)                          L9072                  L9072                
L4640:
        addc (8|M0)              r3.0<1>:ud    r43.0<1;1,0>:ud   r78.3<0;1,0>:ud  {AccWrEn,Compacted,A@3}
(W)     mov (1|M0)               f1.1<1>:uw    r78.15<0;1,0>:uw                
        add3 (8|M0)              r4.0<1>:ud    acc0.0<1;0>:ud    r76.0<1;0>:ud     r78.2<0>:ud     
        mov (8|M0)               r6.0<2>:d     r3.0<1;1,0>:d                    {A@1}
        addc (8|M0)              r5.0<1>:ud    r3.0<1;1,0>:ud    0x40:ud              {AccWrEn,Compacted}
        mov (8|M0)               r6.1<2>:d     r4.0<1;1,0>:d                    {I@3}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        send.ugm (8|M0)          r8       r6      null:0  0x0            0x04201580           {A@2,$13} // wr:2+0, rd:2; load.ugm.d32x2.a64
        addc (8|M0)              r11.0<1>:ud   r3.0<1;1,0>:ud    0x80:ud              {AccWrEn,Compacted}
        add (8|M0)               r12.1<2>:ud   r10.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r12.0<2>:d    r5.0<1;1,0>:d                   
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        send.ugm (8|M0)          r14      r12     null:0  0x0            0x04201580           {A@2,$14} // wr:2+0, rd:2; load.ugm.d32x2.a64
        addc (8|M0)              r17.0<1>:ud   r3.0<1;1,0>:ud    0xC0:ud              {AccWrEn,Compacted}
        add (8|M0)               r18.1<2>:ud   r16.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r18.0<2>:d    r11.0<1;1,0>:d                  
        mov (8|M0)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        send.ugm (8|M0)          r20      r18     null:0  0x0            0x04201580           {A@2,$15} // wr:2+0, rd:2; load.ugm.d32x2.a64
        add (8|M0)               r24.1<2>:ud   r22.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,I@1}
        mov (8|M0)               r24.0<2>:d    r17.0<1;1,0>:d                  
        send.ugm (8|M0)          r6       r24     null:0  0x0            0x04201580           {A@1,$0} // wr:2+0, rd:2; load.ugm.d32x2.a64
        mad (8|M0)               acc0.0<1>:f   r56.0<1;0>:f      r8.0<1;0>:f       r109.0<1>:f      {Compacted,$13.dst}
        mad (8|M0)               acc1.0<1>:f   r57.0<1;0>:f      r8.0<1;0>:f       r102.0<1>:f      {Compacted}
        mad (8|M0)               acc2.0<1>:f   r58.0<1;0>:f      r8.0<1;0>:f       r95.0<1>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r59.0<1;0>:f      r8.0<1;0>:f       r88.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r9.0<1;0>:f       r108.0<1>:f     
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r9.0<1;0>:f       r101.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r9.0<1;0>:f       r94.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r9.0<1;0>:f       r87.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r14.0<1;0>:f      r107.0<1>:f      {$14.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r14.0<1;0>:f      r100.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r14.0<1;0>:f      r93.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r14.0<1;0>:f      r86.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r15.0<1;0>:f      r106.0<1>:f     
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r15.0<1;0>:f      r99.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r15.0<1;0>:f      r92.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r15.0<1;0>:f      r85.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r20.0<1;0>:f      r105.0<1>:f      {$15.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r20.0<1;0>:f      r98.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r20.0<1;0>:f      r91.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r20.0<1;0>:f      r84.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r21.0<1;0>:f      r104.0<1>:f     
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r21.0<1;0>:f      r97.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r21.0<1;0>:f      r90.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r21.0<1;0>:f      r83.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r6.0<1;0>:f       r103.0<1>:f      {$0.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r6.0<1;0>:f       r96.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r6.0<1;0>:f       r89.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r6.0<1;0>:f       r82.0<1>:f      
        mad (8|M0)               r56.0<1>:f    acc0.0<1;0>:f     r7.0<1;0>:f       r110.0<1>:f     
        mad (8|M0)               r57.0<1>:f    acc1.0<1;0>:f     r7.0<1;0>:f       r111.0<1>:f     
        mad (8|M0)               r58.0<1>:f    acc2.0<1;0>:f     r7.0<1;0>:f       r112.0<1>:f     
        mad (8|M0)               r59.0<1>:f    acc3.0<1;0>:f     r7.0<1;0>:f       r113.0<1>:f     
(~f1.1) goto (8|M0)                          L9072                  L9072                
L5392:
        addc (8|M0)              r3.0<1>:ud    r43.0<1;1,0>:ud   r78.1<0;1,0>:ud  {AccWrEn,Compacted,A@3}
(W)     mov (1|M0)               f1.1<1>:uw    r79.2<0;1,0>:uw                 
        add3 (8|M0)              r4.0<1>:ud    acc0.0<1;0>:ud    r76.0<1;0>:ud     r77.7<0>:ud     
        mov (8|M0)               r6.0<2>:d     r3.0<1;1,0>:d                    {A@1}
        addc (8|M0)              r5.0<1>:ud    r3.0<1;1,0>:ud    0x40:ud              {AccWrEn,Compacted}
        mov (8|M0)               r6.1<2>:d     r4.0<1;1,0>:d                    {I@3}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        send.ugm (8|M0)          r8       r6      null:0  0x0            0x04201580           {A@2,$5} // wr:2+0, rd:2; load.ugm.d32x2.a64
        addc (8|M0)              r11.0<1>:ud   r3.0<1;1,0>:ud    0x80:ud              {AccWrEn,Compacted}
        add (8|M0)               r12.1<2>:ud   r10.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r12.0<2>:d    r5.0<1;1,0>:d                   
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        send.ugm (8|M0)          r14      r12     null:0  0x0            0x04201580           {A@2,$6} // wr:2+0, rd:2; load.ugm.d32x2.a64
        addc (8|M0)              r17.0<1>:ud   r3.0<1;1,0>:ud    0xC0:ud              {AccWrEn,Compacted}
        add (8|M0)               r18.1<2>:ud   r16.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r18.0<2>:d    r11.0<1;1,0>:d                  
        mov (8|M0)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        send.ugm (8|M0)          r20      r18     null:0  0x0            0x04201580           {A@2,$7} // wr:2+0, rd:2; load.ugm.d32x2.a64
        add (8|M0)               r24.1<2>:ud   r22.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,I@1}
        mov (8|M0)               r24.0<2>:d    r17.0<1;1,0>:d                  
        send.ugm (8|M0)          r6       r24     null:0  0x0            0x04201580           {A@1,$8} // wr:2+0, rd:2; load.ugm.d32x2.a64
        mad (8|M0)               acc0.0<1>:f   r60.0<1;0>:f      r8.0<1;0>:f       r109.0<1>:f      {Compacted,$5.dst}
        mad (8|M0)               acc1.0<1>:f   r61.0<1;0>:f      r8.0<1;0>:f       r102.0<1>:f      {Compacted}
        mad (8|M0)               acc2.0<1>:f   r62.0<1;0>:f      r8.0<1;0>:f       r95.0<1>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r63.0<1;0>:f      r8.0<1;0>:f       r88.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r9.0<1;0>:f       r108.0<1>:f     
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r9.0<1;0>:f       r101.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r9.0<1;0>:f       r94.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r9.0<1;0>:f       r87.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r14.0<1;0>:f      r107.0<1>:f      {$6.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r14.0<1;0>:f      r100.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r14.0<1;0>:f      r93.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r14.0<1;0>:f      r86.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r15.0<1;0>:f      r106.0<1>:f     
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r15.0<1;0>:f      r99.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r15.0<1;0>:f      r92.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r15.0<1;0>:f      r85.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r20.0<1;0>:f      r105.0<1>:f      {$7.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r20.0<1;0>:f      r98.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r20.0<1;0>:f      r91.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r20.0<1;0>:f      r84.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r21.0<1;0>:f      r104.0<1>:f     
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r21.0<1;0>:f      r97.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r21.0<1;0>:f      r90.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r21.0<1;0>:f      r83.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r6.0<1;0>:f       r103.0<1>:f      {$8.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r6.0<1;0>:f       r96.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r6.0<1;0>:f       r89.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r6.0<1;0>:f       r82.0<1>:f      
        mad (8|M0)               r60.0<1>:f    acc0.0<1;0>:f     r7.0<1;0>:f       r110.0<1>:f     
        mad (8|M0)               r61.0<1>:f    acc1.0<1;0>:f     r7.0<1;0>:f       r111.0<1>:f     
        mad (8|M0)               r62.0<1>:f    acc2.0<1;0>:f     r7.0<1;0>:f       r112.0<1>:f     
        mad (8|M0)               r63.0<1>:f    acc3.0<1;0>:f     r7.0<1;0>:f       r113.0<1>:f     
(~f1.1) goto (8|M0)                          L9072                  L9072                
L6144:
        addc (8|M0)              r3.0<1>:ud    r43.0<1;1,0>:ud   r77.6<0;1,0>:ud  {AccWrEn,Compacted,A@3}
        add3 (8|M0)              r4.0<1>:ud    acc0.0<1;0>:ud    r76.0<1;0>:ud     r42.5<0>:ud     
        mov (8|M0)               r6.0<2>:d     r3.0<1;1,0>:d                    {A@1}
        addc (8|M0)              r5.0<1>:ud    r3.0<1;1,0>:ud    0x40:ud              {AccWrEn,Compacted}
        mov (8|M0)               r6.1<2>:d     r4.0<1;1,0>:d                    {I@3}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        send.ugm (8|M0)          r8       r6      null:0  0x0            0x04201580           {A@2,$9} // wr:2+0, rd:2; load.ugm.d32x2.a64
        addc (8|M0)              r11.0<1>:ud   r3.0<1;1,0>:ud    0x80:ud              {AccWrEn,Compacted}
        add (8|M0)               r12.1<2>:ud   r10.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r12.0<2>:d    r5.0<1;1,0>:d                   
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        send.ugm (8|M0)          r14      r12     null:0  0x0            0x04201580           {A@2,$10} // wr:2+0, rd:2; load.ugm.d32x2.a64
        addc (8|M0)              r17.0<1>:ud   r3.0<1;1,0>:ud    0xC0:ud              {AccWrEn,Compacted}
        add (8|M0)               r18.1<2>:ud   r16.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r18.0<2>:d    r11.0<1;1,0>:d                  
        mov (8|M0)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        send.ugm (8|M0)          r20      r18     null:0  0x0            0x04201580           {A@2,$11} // wr:2+0, rd:2; load.ugm.d32x2.a64
        add (8|M0)               r24.1<2>:ud   r22.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,I@1}
        mov (8|M0)               r24.0<2>:d    r17.0<1;1,0>:d                  
        send.ugm (8|M0)          r6       r24     null:0  0x0            0x04201580           {A@1,$12} // wr:2+0, rd:2; load.ugm.d32x2.a64
        mad (8|M0)               acc0.0<1>:f   r64.0<1;0>:f      r8.0<1;0>:f       r109.0<1>:f      {Compacted,$9.dst}
        mad (8|M0)               acc1.0<1>:f   r65.0<1;0>:f      r8.0<1;0>:f       r102.0<1>:f      {Compacted}
        mad (8|M0)               acc2.0<1>:f   r66.0<1;0>:f      r8.0<1;0>:f       r95.0<1>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r67.0<1;0>:f      r8.0<1;0>:f       r88.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r9.0<1;0>:f       r108.0<1>:f     
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r9.0<1;0>:f       r101.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r9.0<1;0>:f       r94.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r9.0<1;0>:f       r87.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r14.0<1;0>:f      r107.0<1>:f      {$10.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r14.0<1;0>:f      r100.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r14.0<1;0>:f      r93.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r14.0<1;0>:f      r86.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r15.0<1;0>:f      r106.0<1>:f     
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r15.0<1;0>:f      r99.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r15.0<1;0>:f      r92.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r15.0<1;0>:f      r85.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r20.0<1;0>:f      r105.0<1>:f      {$11.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r20.0<1;0>:f      r98.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r20.0<1;0>:f      r91.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r20.0<1;0>:f      r84.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r21.0<1;0>:f      r104.0<1>:f     
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r21.0<1;0>:f      r97.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r21.0<1;0>:f      r90.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r21.0<1;0>:f      r83.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r6.0<1;0>:f       r103.0<1>:f      {$12.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r6.0<1;0>:f       r96.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r6.0<1;0>:f       r89.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r6.0<1;0>:f       r82.0<1>:f      
        mad (8|M0)               r64.0<1>:f    acc0.0<1;0>:f     r7.0<1;0>:f       r110.0<1>:f     
        mad (8|M0)               r65.0<1>:f    acc1.0<1;0>:f     r7.0<1;0>:f       r111.0<1>:f     
        mad (8|M0)               r66.0<1>:f    acc2.0<1;0>:f     r7.0<1;0>:f       r112.0<1>:f     
        mad (8|M0)               r67.0<1>:f    acc3.0<1;0>:f     r7.0<1;0>:f       r113.0<1>:f     
(~f1.0) goto (8|M0)                          L9072                  L9072                
L6880:
        addc (8|M0)              r3.0<1>:ud    r43.0<1;1,0>:ud   r42.4<0;1,0>:ud  {AccWrEn,Compacted,A@3}
        add3 (8|M0)              r4.0<1>:ud    acc0.0<1;0>:ud    r76.0<1;0>:ud     r41.7<0>:ud     
        mov (8|M0)               r6.0<2>:d     r3.0<1;1,0>:d                    {A@1}
        addc (8|M0)              r5.0<1>:ud    r3.0<1;1,0>:ud    0x40:ud              {AccWrEn,Compacted}
        mov (8|M0)               r6.1<2>:d     r4.0<1;1,0>:d                    {I@3}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        send.ugm (8|M0)          r8       r6      null:0  0x0            0x04201580           {A@2,$13} // wr:2+0, rd:2; load.ugm.d32x2.a64
        addc (8|M0)              r11.0<1>:ud   r3.0<1;1,0>:ud    0x80:ud              {AccWrEn,Compacted}
        add (8|M0)               r12.1<2>:ud   r10.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r12.0<2>:d    r5.0<1;1,0>:d                   
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        send.ugm (8|M0)          r14      r12     null:0  0x0            0x04201580           {A@2,$14} // wr:2+0, rd:2; load.ugm.d32x2.a64
        addc (8|M0)              r17.0<1>:ud   r3.0<1;1,0>:ud    0xC0:ud              {AccWrEn,Compacted}
        add (8|M0)               r18.1<2>:ud   r16.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r18.0<2>:d    r11.0<1;1,0>:d                  
        mov (8|M0)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        send.ugm (8|M0)          r20      r18     null:0  0x0            0x04201580           {A@2,$15} // wr:2+0, rd:2; load.ugm.d32x2.a64
        add (8|M0)               r24.1<2>:ud   r22.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,I@1}
        mov (8|M0)               r24.0<2>:d    r17.0<1;1,0>:d                  
        send.ugm (8|M0)          r6       r24     null:0  0x0            0x04201580           {A@1,$0} // wr:2+0, rd:2; load.ugm.d32x2.a64
        mad (8|M0)               acc0.0<1>:f   r68.0<1;0>:f      r8.0<1;0>:f       r109.0<1>:f      {Compacted,$13.dst}
        mad (8|M0)               acc1.0<1>:f   r69.0<1;0>:f      r8.0<1;0>:f       r102.0<1>:f      {Compacted}
        mad (8|M0)               acc2.0<1>:f   r70.0<1;0>:f      r8.0<1;0>:f       r95.0<1>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r71.0<1;0>:f      r8.0<1;0>:f       r88.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r9.0<1;0>:f       r108.0<1>:f     
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r9.0<1;0>:f       r101.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r9.0<1;0>:f       r94.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r9.0<1;0>:f       r87.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r14.0<1;0>:f      r107.0<1>:f      {$14.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r14.0<1;0>:f      r100.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r14.0<1;0>:f      r93.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r14.0<1;0>:f      r86.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r15.0<1;0>:f      r106.0<1>:f     
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r15.0<1;0>:f      r99.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r15.0<1;0>:f      r92.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r15.0<1;0>:f      r85.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r20.0<1;0>:f      r105.0<1>:f      {$15.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r20.0<1;0>:f      r98.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r20.0<1;0>:f      r91.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r20.0<1;0>:f      r84.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r21.0<1;0>:f      r104.0<1>:f     
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r21.0<1;0>:f      r97.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r21.0<1;0>:f      r90.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r21.0<1;0>:f      r83.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r6.0<1;0>:f       r103.0<1>:f      {$0.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r6.0<1;0>:f       r96.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r6.0<1;0>:f       r89.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r6.0<1;0>:f       r82.0<1>:f      
        mad (8|M0)               r68.0<1>:f    acc0.0<1;0>:f     r7.0<1;0>:f       r110.0<1>:f     
        mad (8|M0)               r69.0<1>:f    acc1.0<1;0>:f     r7.0<1;0>:f       r111.0<1>:f     
        mad (8|M0)               r70.0<1>:f    acc2.0<1;0>:f     r7.0<1;0>:f       r112.0<1>:f     
        mad (8|M0)               r71.0<1>:f    acc3.0<1;0>:f     r7.0<1;0>:f       r113.0<1>:f     
(~f0.1) goto (8|M0)                          L9072                  L9072                
L7616:
        addc (8|M0)              r3.0<1>:ud    r43.0<1;1,0>:ud   r41.6<0;1,0>:ud  {AccWrEn,Compacted,A@3}
        add3 (8|M0)              r4.0<1>:ud    acc0.0<1;0>:ud    r76.0<1;0>:ud     r41.5<0>:ud     
        mov (8|M0)               r6.0<2>:d     r3.0<1;1,0>:d                    {A@1}
        addc (8|M0)              r5.0<1>:ud    r3.0<1;1,0>:ud    0x40:ud              {AccWrEn,Compacted}
        mov (8|M0)               r6.1<2>:d     r4.0<1;1,0>:d                    {I@3}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        send.ugm (8|M0)          r8       r6      null:0  0x0            0x04201580           {A@2,$5} // wr:2+0, rd:2; load.ugm.d32x2.a64
        addc (8|M0)              r11.0<1>:ud   r3.0<1;1,0>:ud    0x80:ud              {AccWrEn,Compacted}
        add (8|M0)               r12.1<2>:ud   r10.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r12.0<2>:d    r5.0<1;1,0>:d                   
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        send.ugm (8|M0)          r14      r12     null:0  0x0            0x04201580           {A@2,$6} // wr:2+0, rd:2; load.ugm.d32x2.a64
        addc (8|M0)              r17.0<1>:ud   r3.0<1;1,0>:ud    0xC0:ud              {AccWrEn,Compacted}
        add (8|M0)               r18.1<2>:ud   r16.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r18.0<2>:d    r11.0<1;1,0>:d                  
        mov (8|M0)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        send.ugm (8|M0)          r20      r18     null:0  0x0            0x04201580           {A@2,$7} // wr:2+0, rd:2; load.ugm.d32x2.a64
        add (8|M0)               r24.1<2>:ud   r22.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,I@1}
        mov (8|M0)               r24.0<2>:d    r17.0<1;1,0>:d                  
        send.ugm (8|M0)          r6       r24     null:0  0x0            0x04201580           {A@1,$8} // wr:2+0, rd:2; load.ugm.d32x2.a64
        mad (8|M0)               acc0.0<1>:f   r72.0<1;0>:f      r8.0<1;0>:f       r109.0<1>:f      {Compacted,$5.dst}
        mad (8|M0)               acc1.0<1>:f   r73.0<1;0>:f      r8.0<1;0>:f       r102.0<1>:f      {Compacted}
        mad (8|M0)               acc2.0<1>:f   r74.0<1;0>:f      r8.0<1;0>:f       r95.0<1>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r75.0<1;0>:f      r8.0<1;0>:f       r88.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r9.0<1;0>:f       r108.0<1>:f     
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r9.0<1;0>:f       r101.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r9.0<1;0>:f       r94.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r9.0<1;0>:f       r87.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r14.0<1;0>:f      r107.0<1>:f      {$6.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r14.0<1;0>:f      r100.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r14.0<1;0>:f      r93.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r14.0<1;0>:f      r86.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r15.0<1;0>:f      r106.0<1>:f     
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r15.0<1;0>:f      r99.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r15.0<1;0>:f      r92.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r15.0<1;0>:f      r85.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r20.0<1;0>:f      r105.0<1>:f      {$7.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r20.0<1;0>:f      r98.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r20.0<1;0>:f      r91.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r20.0<1;0>:f      r84.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r21.0<1;0>:f      r104.0<1>:f     
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r21.0<1;0>:f      r97.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r21.0<1;0>:f      r90.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r21.0<1;0>:f      r83.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r6.0<1;0>:f       r103.0<1>:f      {$8.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r6.0<1;0>:f       r96.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r6.0<1;0>:f       r89.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r6.0<1;0>:f       r82.0<1>:f      
        mad (8|M0)               r72.0<1>:f    acc0.0<1;0>:f     r7.0<1;0>:f       r110.0<1>:f     
        mad (8|M0)               r73.0<1>:f    acc1.0<1;0>:f     r7.0<1;0>:f       r111.0<1>:f     
        mad (8|M0)               r74.0<1>:f    acc2.0<1;0>:f     r7.0<1;0>:f       r112.0<1>:f     
        mad (8|M0)               r75.0<1>:f    acc3.0<1;0>:f     r7.0<1;0>:f       r113.0<1>:f     
(~f0.0) goto (8|M0)                          L9072                  L9072                
L8352:
        addc (8|M0)              r3.0<1>:ud    r43.0<1;1,0>:ud   r77.5<0;1,0>:ud  {AccWrEn,Compacted,A@3}
        add3 (8|M0)              r4.0<1>:ud    acc0.0<1;0>:ud    r76.0<1;0>:ud     r77.4<0>:ud     
        mov (8|M0)               r6.0<2>:d     r3.0<1;1,0>:d                    {A@1}
        addc (8|M0)              r5.0<1>:ud    r3.0<1;1,0>:ud    0x40:ud              {AccWrEn,Compacted}
        mov (8|M0)               r6.1<2>:d     r4.0<1;1,0>:d                    {I@3}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        send.ugm (8|M0)          r8       r6      null:0  0x0            0x04201580           {A@2,$9} // wr:2+0, rd:2; load.ugm.d32x2.a64
        addc (8|M0)              r11.0<1>:ud   r3.0<1;1,0>:ud    0x80:ud              {AccWrEn,Compacted}
        add (8|M0)               r12.1<2>:ud   r10.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r12.0<2>:d    r5.0<1;1,0>:d                   
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        send.ugm (8|M0)          r14      r12     null:0  0x0            0x04201580           {A@2,$10} // wr:2+0, rd:2; load.ugm.d32x2.a64
        addc (8|M0)              r17.0<1>:ud   r3.0<1;1,0>:ud    0xC0:ud              {AccWrEn,Compacted}
        add (8|M0)               r18.1<2>:ud   r16.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r18.0<2>:d    r11.0<1;1,0>:d                  
        mov (8|M0)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        send.ugm (8|M0)          r20      r18     null:0  0x0            0x04201580           {A@2,$11} // wr:2+0, rd:2; load.ugm.d32x2.a64
        add (8|M0)               r24.1<2>:ud   r22.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,I@1}
        mov (8|M0)               r24.0<2>:d    r17.0<1;1,0>:d                  
        send.ugm (8|M0)          r6       r24     null:0  0x0            0x04201580           {A@1,$12} // wr:2+0, rd:2; load.ugm.d32x2.a64
        mad (8|M0)               acc0.0<1>:f   r47.0<1;0>:f      r8.0<1;0>:f       r109.0<1>:f      {Compacted,$9.dst}
        mad (8|M0)               acc1.0<1>:f   r46.0<1;0>:f      r8.0<1;0>:f       r102.0<1>:f      {Compacted}
        mad (8|M0)               acc2.0<1>:f   r45.0<1;0>:f      r8.0<1;0>:f       r95.0<1>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r44.0<1;0>:f      r8.0<1;0>:f       r88.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r9.0<1;0>:f       r108.0<1>:f     
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r9.0<1;0>:f       r101.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r9.0<1;0>:f       r94.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r9.0<1;0>:f       r87.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r14.0<1;0>:f      r107.0<1>:f      {$10.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r14.0<1;0>:f      r100.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r14.0<1;0>:f      r93.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r14.0<1;0>:f      r86.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r15.0<1;0>:f      r106.0<1>:f     
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r15.0<1;0>:f      r99.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r15.0<1;0>:f      r92.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r15.0<1;0>:f      r85.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r20.0<1;0>:f      r105.0<1>:f      {$11.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r20.0<1;0>:f      r98.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r20.0<1;0>:f      r91.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r20.0<1;0>:f      r84.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r21.0<1;0>:f      r104.0<1>:f     
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r21.0<1;0>:f      r97.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r21.0<1;0>:f      r90.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r21.0<1;0>:f      r83.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r6.0<1;0>:f       r103.0<1>:f      {$12.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r6.0<1;0>:f       r96.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r6.0<1;0>:f       r89.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r6.0<1;0>:f       r82.0<1>:f      
        mad (8|M0)               r47.0<1>:f    acc0.0<1;0>:f     r7.0<1;0>:f       r110.0<1>:f     
        mad (8|M0)               r46.0<1>:f    acc1.0<1;0>:f     r7.0<1;0>:f       r111.0<1>:f     
        mad (8|M0)               r45.0<1>:f    acc2.0<1;0>:f     r7.0<1;0>:f       r112.0<1>:f     
        mad (8|M0)               r44.0<1>:f    acc3.0<1;0>:f     r7.0<1;0>:f       r113.0<1>:f     
L9072:
        join (8|M0)                          L9240                                
L9088:
(W)     add (1|M0)               r42.7<1>:d    r42.7<0;1,0>:d    1:w              
        addc (8|M0)              r114.0<1>:ud  r43.0<1;1,0>:ud   0x100:ud              {AccWrEn,Compacted,A@3}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r42.7<0;1,0>:ud   r42.6<0;1,0>:ud  {I@2}
        add (8|M0)               r76.0<1>:ud   acc0.0<1;1,0>:ud  r76.0<1;1,0>:ud 
(~f1.1) goto (8|M0)                          L9240                  L9240                
L9160:
(W)     mov (1|M0)               r77.0<1>:f    r78.0<0;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r77.1<1>:d    r79.0<0;1,0>:d                  
(W)     mov (1|M0)               r77.2<1>:d    r80.0<0;1,0>:d                  
(W)     mov (1|M0)               r77.3<1>:d    r81.0<0;1,0>:d                  
        mov (8|M0)               r43.0<1>:f    r114.0<1;1,0>:f                  {Compacted,I@7}
(W)     jmpi                                 L2280                                
L9240:
        join (8|M0)                          L16888                                
L9256:
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r2.0<0;1,0>:d     0:w              
(f0.0)  goto (8|M0)                          L16888                  L16888                
L9288:
(W)     mov (8|M0)               r4.0<1>:f     0.0:f                               {Compacted}
        mov (8|M0)               r4.0<1>:f     r48.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r2.1<1>:d     r41.3<0;1,0>:d    2:w              
(W)     mov (4|M0)               r5.0<1>:ud    r4.4<1;1,0>:ud                   {F@1}
        cmp (8|M0)    (eq)f1.1   null<1>:w     r42.0<1;1,0>:w    0:w              
(W)     addc (1|M0)              r79.0<1>:ud   r2.1<0;1,0>:ud    r1.4<0;1,0>:ud   {AccWrEn,I@3}
        sync.nop                             null                             {Compacted,$1.src}
(W)     add (4|M0)               r6.0<1>:f     r4.0<1;1,0>:f     r5.0<1;1,0>:f    {I@3}
(W)     shr (1|M0)               r2.2<1>:ud    r41.3<0;1,0>:ud   30:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r6.4<1>:f     r6.0<0;1,0>:f     r6.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.5<1>:f     r6.1<0;1,0>:f     r6.3<0;1,0>:f   
(W)     add3 (1|M0)              r10.1<1>:ud   r3.0<0;0>:ud      r2.2<0;0>:ud      r1.5<0>:ud       {I@1}
(W)     add (1|M0)               r10.0<1>:f    r6.4<0;1,0>:f     r6.5<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L9536                  L9536                
L9496:
(W)     mov (1|M0)               r4.0<2>:f     r79.0<0;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r4.1<2>:d     r10.1<0;1,0>:d                   {I@2}
(W)     send.ugm (1|M0)          null     r4      r10:1   0x0            0x02008584           {A@1,$13} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L9536:
        join (8|M0)                          L16888                                
L9552:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r79.2<0;1,0>:ud   r1.7<0;1,0>:ud  
        cmp (8|M0)    (eq)f0.1   null<1>:w     r42.0<1;1,0>:w    0:w              
(W)     mov (8|M0)               r3.0<1>:f     0.0:f                               {Compacted}
(W)     mov (1|M0)               r6.0<1>:uw    0x1:uw                             
        mov (8|M0)               r3.0<1>:f     r49.0<1;1,0>:f                   {Compacted}
        sync.nop                             null                             {Compacted,$3.src}
(f0.1)  sel (8|M0)               r7.0<1>:uw    r6.0<0;1,0>:uw    0x0:uw              {I@1}
(f1.0)  sel (8|M0)               r8.0<1>:uw    r6.0<0;1,0>:uw    0x0:uw              {$4.src}
        sync.nop                             null                             {Compacted,$13.src}
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {F@1}
        and (8|M0)    (ne)f0.1   null<1>:uw    r7.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@2}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.1<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r10.0<1>:f    r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L9840                  L9840                
L9776:
(W)     addc (1|M0)              r3.0<1>:ud    r79.0<0;1,0>:ud   0x4:ud              {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r10.1<0;1,0>:ud  {I@1}
(W)     send.ugm (1|M0)          null     r6      r10:1   0x0            0x02008584           {A@1,$14} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L9840:
        join (8|M0)                          L16888                                
L9856:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r79.3<0;1,0>:ud   r1.7<0;1,0>:ud  
        cmp (8|M0)    (eq)f0.0   null<1>:w     r42.0<1;1,0>:w    0:w              
(W)     mov (8|M0)               r3.0<1>:f     0.0:f                               {Compacted}
(W)     mov (1|M0)               r6.0<1>:uw    0x1:uw                              {$14.src}
        mov (8|M0)               r3.0<1>:f     r50.0<1;1,0>:f                   {Compacted}
(f0.0)  sel (8|M0)               r7.0<1>:uw    r6.0<0;1,0>:uw    0x0:uw              {I@1}
(f1.1)  sel (8|M0)               r8.0<1>:uw    r6.0<0;1,0>:uw    0x0:uw             
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {F@1}
        and (8|M0)    (ne)f0.0   null<1>:uw    r7.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@2}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.1<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r10.0<1>:f    r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f0.0) goto (8|M0)                          L10128                  L10128                
L10064:
(W)     addc (1|M0)              r3.0<1>:ud    r79.0<0;1,0>:ud   0x8:ud              {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r10.1<0;1,0>:ud  {I@1}
(W)     send.ugm (1|M0)          null     r6      r10:1   0x0            0x02008584           {A@1,$15} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L10128:
        join (8|M0)                          L16888                                
L10144:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r79.4<0;1,0>:ud   r1.7<0;1,0>:ud  
        cmp (8|M0)    (eq)f1.1   null<1>:w     r42.0<1;1,0>:w    0:w              
(W)     mov (8|M0)               r3.0<1>:f     0.0:f                               {Compacted}
(W)     mov (1|M0)               r6.0<1>:uw    0x1:uw                              {$15.src}
        mov (8|M0)               r3.0<1>:f     r51.0<1;1,0>:f                   {Compacted}
(f1.1)  sel (8|M0)               r7.0<1>:uw    r6.0<0;1,0>:uw    0x0:uw              {I@1}
(f1.0)  sel (8|M0)               r8.0<1>:uw    r6.0<0;1,0>:uw    0x0:uw             
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {F@1}
        and (8|M0)    (ne)f1.1   null<1>:uw    r7.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@2}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.1<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r10.0<1>:f    r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L10416                  L10416                
L10352:
(W)     addc (1|M0)              r3.0<1>:ud    r79.0<0;1,0>:ud   0xC:ud              {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r10.1<0;1,0>:ud  {I@1}
(W)     send.ugm (1|M0)          null     r6      r10:1   0x0            0x02008584           {A@1,$0} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L10416:
        join (8|M0)                          L16888                                
L10432:
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r2.0<0;1,0>:d     1:w              
(f1.0)  goto (8|M0)                          L16888                  L16888                
L10464:
(W)     mov (8|M0)               r4.0<1>:f     0.0:f                               {Compacted}
        mov (8|M0)               r4.0<1>:f     r52.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r2.1<1>:d     r1.7<0;1,0>:d     2:w              
(W)     mov (4|M0)               r5.0<1>:ud    r4.4<1;1,0>:ud                   {F@1}
        cmp (8|M0)    (eq)f1.0   null<1>:w     r42.0<1;1,0>:w    0:w              
(W)     addc (1|M0)              r7.0<1>:ud    r79.0<0;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn,I@3}
        sync.nop                             null                             {Compacted,$0.src}
(W)     add (4|M0)               r6.0<1>:f     r4.0<1;1,0>:f     r5.0<1;1,0>:f    {I@3}
(W)     shr (1|M0)               r2.2<1>:ud    r1.7<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r6.4<1>:f     r6.0<0;1,0>:f     r6.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.5<1>:f     r6.1<0;1,0>:f     r6.3<0;1,0>:f   
(W)     add3 (1|M0)              r10.0<1>:ud   r3.0<0;0>:ud      r10.1<0;0>:ud     r2.2<0>:ud       {I@1}
(W)     add (1|M0)               r6.0<1>:f     r6.4<0;1,0>:f     r6.5<0;1,0>:f    {F@1}
(~f1.0) goto (8|M0)                          L10712                  L10712                
L10672:
(W)     mov (1|M0)               r4.0<2>:f     r7.0<0;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r4.1<2>:d     r10.0<0;1,0>:d                   {I@2}
(W)     send.ugm (1|M0)          null     r4      r6:1    0x0            0x02008584           {A@1,$5} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L10712:
        join (8|M0)                          L16888                                
L10728:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r53.0<1;1,0>:ud                 
        sync.nop                             null                             {Compacted,$5.src}
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.1<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r8.0<1>:f     r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L10920                  L10920                
L10864:
(W)     addc (1|M0)              r3.0<1>:ud    r7.0<0;1,0>:ud    0x4:ud              {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r10.0<0;1,0>:ud  {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r6      r8:1    0x0            0x02008584           {A@1,$6} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L10920:
        join (8|M0)                          L16888                                
L10936:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r54.0<1;1,0>:ud                 
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.1<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
        sync.nop                             null                             {Compacted,$6.src}
(W)     add (1|M0)               r8.0<1>:f     r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f0.0) goto (8|M0)                          L11128                  L11128                
L11072:
(W)     addc (1|M0)              r3.0<1>:ud    r7.0<0;1,0>:ud    0x8:ud              {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r10.0<0;1,0>:ud  {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r6      r8:1    0x0            0x02008584           {A@1,$7} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L11128:
        join (8|M0)                          L16888                                
L11144:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r55.0<1;1,0>:ud                 
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.1<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
        sync.nop                             null                             {Compacted,$7.src}
(W)     add (1|M0)               r8.0<1>:f     r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L11336                  L11336                
L11280:
(W)     addc (1|M0)              r3.0<1>:ud    r7.0<0;1,0>:ud    0xC:ud              {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r10.0<0;1,0>:ud  {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r6      r8:1    0x0            0x02008584           {A@1,$8} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L11336:
        join (8|M0)                          L16888                                
L11352:
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r2.0<0;1,0>:ud    0x2:uw             
(~f1.0) goto (8|M0)                          L16888                  L16888                
L11384:
(W)     mov (8|M0)               r4.0<1>:f     0.0:f                               {Compacted}
        mov (8|M0)               r4.0<1>:f     r56.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r2.1<1>:d     r1.7<0;1,0>:d     3:w              
(W)     mov (4|M0)               r5.0<1>:ud    r4.4<1;1,0>:ud                   {F@1}
        cmp (8|M0)    (eq)f1.0   null<1>:w     r42.0<1;1,0>:w    0:w              
(W)     addc (1|M0)              r7.0<1>:ud    r79.0<0;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn,I@3}
        sync.nop                             null                             {Compacted,$8.src}
(W)     add (4|M0)               r6.0<1>:f     r4.0<1;1,0>:f     r5.0<1;1,0>:f    {I@3}
(W)     shr (1|M0)               r2.2<1>:ud    r1.7<0;1,0>:ud    29:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r6.4<1>:f     r6.0<0;1,0>:f     r6.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.5<1>:f     r6.1<0;1,0>:f     r6.3<0;1,0>:f   
(W)     add3 (1|M0)              r10.0<1>:ud   r3.0<0;0>:ud      r10.1<0;0>:ud     r2.2<0>:ud       {I@1}
(W)     add (1|M0)               r6.0<1>:f     r6.4<0;1,0>:f     r6.5<0;1,0>:f    {F@1}
(~f1.0) goto (8|M0)                          L11632                  L11632                
L11592:
(W)     mov (1|M0)               r4.0<2>:f     r7.0<0;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r4.1<2>:d     r10.0<0;1,0>:d                   {I@2}
(W)     send.ugm (1|M0)          null     r4      r6:1    0x0            0x02008584           {A@1,$9} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L11632:
        join (8|M0)                          L16888                                
L11648:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r57.0<1;1,0>:ud                 
        sync.nop                             null                             {Compacted,$9.src}
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.1<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r8.0<1>:f     r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L11840                  L11840                
L11784:
(W)     addc (1|M0)              r3.0<1>:ud    r7.0<0;1,0>:ud    0x4:ud              {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r10.0<0;1,0>:ud  {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r6      r8:1    0x0            0x02008584           {A@1,$10} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L11840:
        join (8|M0)                          L16888                                
L11856:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r58.0<1;1,0>:ud                 
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.1<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
        sync.nop                             null                             {Compacted,$10.src}
(W)     add (1|M0)               r8.0<1>:f     r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f0.0) goto (8|M0)                          L12048                  L12048                
L11992:
(W)     addc (1|M0)              r3.0<1>:ud    r7.0<0;1,0>:ud    0x8:ud              {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r10.0<0;1,0>:ud  {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r6      r8:1    0x0            0x02008584           {A@1,$11} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L12048:
        join (8|M0)                          L16888                                
L12064:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r59.0<1;1,0>:ud                 
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.1<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
        sync.nop                             null                             {Compacted,$11.src}
(W)     add (1|M0)               r8.0<1>:f     r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L12256                  L12256                
L12200:
(W)     addc (1|M0)              r3.0<1>:ud    r7.0<0;1,0>:ud    0xC:ud              {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r10.0<0;1,0>:ud  {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r6      r8:1    0x0            0x02008584           {A@1,$12} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L12256:
        join (8|M0)                          L16888                                
L12272:
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r2.0<0;1,0>:d     3:w              
(f1.0)  goto (8|M0)                          L16888                  L16888                
L12304:
(W)     mul (1|M0)               acc0.0<1>:ud  r1.7<0;1,0>:ud    0xC:uw             
(W)     mov (8|M0)               r6.0<1>:f     0.0:f                               {Compacted,$12.src}
(W)     mach (1|M0)              r4.0<1>:ud    r1.7<0;1,0>:ud    0xC:ud              {AccWrEn}
        mov (8|M0)               r6.0<1>:f     r60.0<1;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (4|M0)               r7.0<1>:ud    r6.4<1;1,0>:ud                   {F@1}
        cmp (8|M0)    (eq)f1.0   null<1>:w     r42.0<1;1,0>:w    0:w              
        sync.nop                             null                             {Compacted,$2.src}
(W)     addc (1|M0)              r9.0<1>:ud    r79.0<0;1,0>:ud   r3.0<0;1,0>:ud   {AccWrEn,I@3}
(W)     add (4|M0)               r8.0<1>:f     r6.0<1;1,0>:f     r7.0<1;1,0>:f    {I@3}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r2.1<1>:f     r8.0<0;1,0>:f     r8.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r8.1<0;1,0>:f     r8.3<0;1,0>:f   
(W)     add3 (1|M0)              r10.0<1>:ud   r5.0<0;0>:ud      r10.1<0;0>:ud     r4.0<0>:ud       {I@1}
(W)     add (1|M0)               r6.0<1>:f     r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f1.0) goto (8|M0)                          L12560                  L12560                
L12520:
(W)     mov (1|M0)               r4.0<2>:f     r9.0<0;1,0>:f                    {Compacted,I@2}
(W)     mov (1|M0)               r4.1<2>:d     r10.0<0;1,0>:d                  
(W)     send.ugm (1|M0)          null     r4      r6:1    0x0            0x02008584           {A@1,$13} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L12560:
        join (8|M0)                          L16888                                
L12576:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r61.0<1;1,0>:ud                 
        sync.nop                             null                             {Compacted,$13.src}
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.1<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r8.0<1>:f     r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L12768                  L12768                
L12712:
(W)     addc (1|M0)              r3.0<1>:ud    r9.0<0;1,0>:ud    0x4:ud              {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r10.0<0;1,0>:ud  {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r6      r8:1    0x0            0x02008584           {A@1,$14} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L12768:
        join (8|M0)                          L16888                                
L12784:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r62.0<1;1,0>:ud                 
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.1<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
        sync.nop                             null                             {Compacted,$14.src}
(W)     add (1|M0)               r8.0<1>:f     r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f0.0) goto (8|M0)                          L12976                  L12976                
L12920:
(W)     addc (1|M0)              r3.0<1>:ud    r9.0<0;1,0>:ud    0x8:ud              {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r10.0<0;1,0>:ud  {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r6      r8:1    0x0            0x02008584           {A@1,$15} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L12976:
        join (8|M0)                          L16888                                
L12992:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r63.0<1;1,0>:ud                 
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.1<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
        sync.nop                             null                             {Compacted,$15.src}
(W)     add (1|M0)               r8.0<1>:f     r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L13184                  L13184                
L13128:
(W)     addc (1|M0)              r3.0<1>:ud    r9.0<0;1,0>:ud    0xC:ud              {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r10.0<0;1,0>:ud  {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r6      r8:1    0x0            0x02008584           {A@1,$0} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L13184:
        join (8|M0)                          L16888                                
L13200:
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r2.0<0;1,0>:ud    0x4:uw             
(~f1.0) goto (8|M0)                          L16888                  L16888                
L13232:
(W)     mov (8|M0)               r4.0<1>:f     0.0:f                               {Compacted}
        mov (8|M0)               r4.0<1>:f     r64.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r2.1<1>:d     r1.7<0;1,0>:d     4:w              
(W)     mov (4|M0)               r5.0<1>:ud    r4.4<1;1,0>:ud                   {F@1}
        cmp (8|M0)    (eq)f1.0   null<1>:w     r42.0<1;1,0>:w    0:w              
(W)     addc (1|M0)              r7.0<1>:ud    r79.0<0;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn,I@3}
        sync.nop                             null                             {Compacted,$0.src}
(W)     add (4|M0)               r6.0<1>:f     r4.0<1;1,0>:f     r5.0<1;1,0>:f    {I@3}
(W)     shr (1|M0)               r2.2<1>:ud    r1.7<0;1,0>:ud    28:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r6.4<1>:f     r6.0<0;1,0>:f     r6.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.5<1>:f     r6.1<0;1,0>:f     r6.3<0;1,0>:f   
(W)     add3 (1|M0)              r10.0<1>:ud   r3.0<0;0>:ud      r10.1<0;0>:ud     r2.2<0>:ud       {I@1}
(W)     add (1|M0)               r6.0<1>:f     r6.4<0;1,0>:f     r6.5<0;1,0>:f    {F@1}
(~f1.0) goto (8|M0)                          L13480                  L13480                
L13440:
(W)     mov (1|M0)               r4.0<2>:f     r7.0<0;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r4.1<2>:d     r10.0<0;1,0>:d                   {I@2}
(W)     send.ugm (1|M0)          null     r4      r6:1    0x0            0x02008584           {A@1,$5} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L13480:
        join (8|M0)                          L16888                                
L13496:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r65.0<1;1,0>:ud                 
        sync.nop                             null                             {Compacted,$5.src}
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.1<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r8.0<1>:f     r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L13688                  L13688                
L13632:
(W)     addc (1|M0)              r3.0<1>:ud    r7.0<0;1,0>:ud    0x4:ud              {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r10.0<0;1,0>:ud  {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r6      r8:1    0x0            0x02008584           {A@1,$6} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L13688:
        join (8|M0)                          L16888                                
L13704:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r66.0<1;1,0>:ud                 
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.1<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
        sync.nop                             null                             {Compacted,$6.src}
(W)     add (1|M0)               r8.0<1>:f     r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f0.0) goto (8|M0)                          L13896                  L13896                
L13840:
(W)     addc (1|M0)              r3.0<1>:ud    r7.0<0;1,0>:ud    0x8:ud              {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r10.0<0;1,0>:ud  {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r6      r8:1    0x0            0x02008584           {A@1,$7} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L13896:
        join (8|M0)                          L16888                                
L13912:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r67.0<1;1,0>:ud                 
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.1<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
        sync.nop                             null                             {Compacted,$7.src}
(W)     add (1|M0)               r8.0<1>:f     r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L14104                  L14104                
L14048:
(W)     addc (1|M0)              r3.0<1>:ud    r7.0<0;1,0>:ud    0xC:ud              {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r10.0<0;1,0>:ud  {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r6      r8:1    0x0            0x02008584           {A@1,$8} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L14104:
        join (8|M0)                          L16888                                
L14120:
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r2.0<0;1,0>:d     5:w              
(f1.0)  goto (8|M0)                          L16888                  L16888                
L14152:
(W)     mul (1|M0)               acc0.0<1>:ud  r1.7<0;1,0>:ud    0x14:uw             
(W)     mov (8|M0)               r6.0<1>:f     0.0:f                               {Compacted,$8.src}
(W)     mach (1|M0)              r4.0<1>:ud    r1.7<0;1,0>:ud    0x14:ud              {AccWrEn}
        mov (8|M0)               r6.0<1>:f     r68.0<1;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (4|M0)               r7.0<1>:ud    r6.4<1;1,0>:ud                   {F@1}
        cmp (8|M0)    (eq)f1.0   null<1>:w     r42.0<1;1,0>:w    0:w              
(W)     addc (1|M0)              r9.0<1>:ud    r79.0<0;1,0>:ud   r3.0<0;1,0>:ud   {AccWrEn,I@3}
(W)     add (4|M0)               r8.0<1>:f     r6.0<1;1,0>:f     r7.0<1;1,0>:f    {I@3}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r2.1<1>:f     r8.0<0;1,0>:f     r8.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r8.1<0;1,0>:f     r8.3<0;1,0>:f   
(W)     add3 (1|M0)              r10.0<1>:ud   r5.0<0;0>:ud      r10.1<0;0>:ud     r4.0<0>:ud       {I@1}
(W)     add (1|M0)               r6.0<1>:f     r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f1.0) goto (8|M0)                          L14400                  L14400                
L14360:
(W)     mov (1|M0)               r4.0<2>:f     r9.0<0;1,0>:f                    {Compacted,I@2}
(W)     mov (1|M0)               r4.1<2>:d     r10.0<0;1,0>:d                  
(W)     send.ugm (1|M0)          null     r4      r6:1    0x0            0x02008584           {A@1,$9} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L14400:
        join (8|M0)                          L16888                                
L14416:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r69.0<1;1,0>:ud                 
        sync.nop                             null                             {Compacted,$9.src}
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.1<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r8.0<1>:f     r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L14608                  L14608                
L14552:
(W)     addc (1|M0)              r3.0<1>:ud    r9.0<0;1,0>:ud    0x4:ud              {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r10.0<0;1,0>:ud  {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r6      r8:1    0x0            0x02008584           {A@1,$10} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L14608:
        join (8|M0)                          L16888                                
L14624:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r70.0<1;1,0>:ud                 
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.1<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
        sync.nop                             null                             {Compacted,$10.src}
(W)     add (1|M0)               r8.0<1>:f     r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f0.0) goto (8|M0)                          L14816                  L14816                
L14760:
(W)     addc (1|M0)              r3.0<1>:ud    r9.0<0;1,0>:ud    0x8:ud              {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r10.0<0;1,0>:ud  {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r6      r8:1    0x0            0x02008584           {A@1,$11} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L14816:
        join (8|M0)                          L16888                                
L14832:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r71.0<1;1,0>:ud                 
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.1<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
        sync.nop                             null                             {Compacted,$11.src}
(W)     add (1|M0)               r8.0<1>:f     r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L15024                  L15024                
L14968:
(W)     addc (1|M0)              r3.0<1>:ud    r9.0<0;1,0>:ud    0xC:ud              {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r10.0<0;1,0>:ud  {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r6      r8:1    0x0            0x02008584           {A@1,$12} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L15024:
        join (8|M0)                          L16888                                
L15040:
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r2.0<0;1,0>:ud    0x6:uw             
(~f1.0) goto (8|M0)                          L16888                  L16888                
L15072:
(W)     mul (1|M0)               acc0.0<1>:ud  r1.7<0;1,0>:ud    0x18:uw             
(W)     mov (8|M0)               r6.0<1>:f     0.0:f                               {Compacted,$12.src}
(W)     mach (1|M0)              r4.0<1>:ud    r1.7<0;1,0>:ud    0x18:ud              {AccWrEn}
        mov (8|M0)               r6.0<1>:f     r72.0<1;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (4|M0)               r7.0<1>:ud    r6.4<1;1,0>:ud                   {F@1}
        cmp (8|M0)    (eq)f1.0   null<1>:w     r42.0<1;1,0>:w    0:w              
(W)     addc (1|M0)              r9.0<1>:ud    r79.0<0;1,0>:ud   r3.0<0;1,0>:ud   {AccWrEn,I@3}
(W)     add (4|M0)               r8.0<1>:f     r6.0<1;1,0>:f     r7.0<1;1,0>:f    {I@3}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r2.1<1>:f     r8.0<0;1,0>:f     r8.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r8.1<0;1,0>:f     r8.3<0;1,0>:f   
(W)     add3 (1|M0)              r10.0<1>:ud   r5.0<0;0>:ud      r10.1<0;0>:ud     r4.0<0>:ud       {I@1}
(W)     add (1|M0)               r6.0<1>:f     r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f1.0) goto (8|M0)                          L15320                  L15320                
L15280:
(W)     mov (1|M0)               r4.0<2>:f     r9.0<0;1,0>:f                    {Compacted,I@2}
(W)     mov (1|M0)               r4.1<2>:d     r10.0<0;1,0>:d                  
(W)     send.ugm (1|M0)          null     r4      r6:1    0x0            0x02008584           {A@1,$13} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L15320:
        join (8|M0)                          L16888                                
L15336:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r73.0<1;1,0>:ud                 
        sync.nop                             null                             {Compacted,$13.src}
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.1<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r8.0<1>:f     r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L15528                  L15528                
L15472:
(W)     addc (1|M0)              r3.0<1>:ud    r9.0<0;1,0>:ud    0x4:ud              {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r10.0<0;1,0>:ud  {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r6      r8:1    0x0            0x02008584           {A@1,$14} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L15528:
        join (8|M0)                          L16888                                
L15544:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r74.0<1;1,0>:ud                 
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.1<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
        sync.nop                             null                             {Compacted,$14.src}
(W)     add (1|M0)               r8.0<1>:f     r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f0.0) goto (8|M0)                          L15736                  L15736                
L15680:
(W)     addc (1|M0)              r3.0<1>:ud    r9.0<0;1,0>:ud    0x8:ud              {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r10.0<0;1,0>:ud  {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r6      r8:1    0x0            0x02008584           {A@1,$15} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L15736:
        join (8|M0)                          L16888                                
L15752:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r75.0<1;1,0>:ud                 
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.1<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
        sync.nop                             null                             {Compacted,$15.src}
(W)     add (1|M0)               r8.0<1>:f     r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L15944                  L15944                
L15888:
(W)     addc (1|M0)              r3.0<1>:ud    r9.0<0;1,0>:ud    0xC:ud              {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r10.0<0;1,0>:ud  {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r6      r8:1    0x0            0x02008584           {A@1,$0} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L15944:
        join (8|M0)                          L16888                                
L15960:
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r2.0<0;1,0>:d     7:w              
(f1.0)  goto (8|M0)                          L16888                  L16888                
L15992:
(W)     mul (1|M0)               acc0.0<1>:ud  r1.7<0;1,0>:ud    0x1C:uw             
(W)     mov (8|M0)               r6.0<1>:f     0.0:f                               {Compacted,$0.src}
(W)     mach (1|M0)              r4.0<1>:ud    r1.7<0;1,0>:ud    0x1C:ud              {AccWrEn}
        mov (8|M0)               r6.0<1>:f     r47.0<1;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (4|M0)               r7.0<1>:ud    r6.4<1;1,0>:ud                   {F@1}
        cmp (8|M0)    (eq)f1.0   null<1>:w     r42.0<1;1,0>:w    0:w              
(W)     addc (1|M0)              r10.0<1>:ud   r79.0<0;1,0>:ud   r3.0<0;1,0>:ud   {AccWrEn,I@3}
(W)     add (4|M0)               r8.0<1>:f     r6.0<1;1,0>:f     r7.0<1;1,0>:f    {I@3}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r2.1<1>:f     r8.0<0;1,0>:f     r8.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r8.1<0;1,0>:f     r8.3<0;1,0>:f   
(W)     add3 (1|M0)              r42.4<1>:ud   r5.0<0;0>:ud      r10.1<0;0>:ud     r4.0<0>:ud       {I@1}
(W)     add (1|M0)               r2.0<1>:f     r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f1.0) goto (8|M0)                          L16240                  L16240                
L16200:
(W)     mov (1|M0)               r4.0<2>:f     r10.0<0;1,0>:f                   {Compacted,I@2}
(W)     mov (1|M0)               r4.1<2>:d     r42.4<0;1,0>:d                  
(W)     send.ugm (1|M0)          null     r4      r2:1    0x0            0x02008584           {A@1,$5} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L16240:
        join (8|M0)                          L16888                                
L16256:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r46.0<1;1,0>:ud                 
        sync.nop                             null                             {Compacted,$5.src}
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.1<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r42.0<1>:f    r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L16456                  L16456                
L16392:
(W)     addc (1|M0)              r3.0<1>:ud    r10.0<0;1,0>:ud   0x4:ud              {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r42.4<0;1,0>:ud  {I@1}
(W)     send.ugm (1|M0)          null     r6      r42:1   0x0            0x02008584           {A@1,$6} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L16456:
        join (8|M0)                          L16888                                
L16472:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r45.0<1;1,0>:ud                 
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.1<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
        sync.nop                             null                             {Compacted,$6.src}
(W)     add (1|M0)               r42.0<1>:f    r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f0.0) goto (8|M0)                          L16672                  L16672                
L16608:
(W)     addc (1|M0)              r3.0<1>:ud    r10.0<0;1,0>:ud   0x8:ud              {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r42.4<0;1,0>:ud  {I@1}
(W)     send.ugm (1|M0)          null     r6      r42:1   0x0            0x02008584           {A@1,$7} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L16672:
        join (8|M0)                          L16888                                
L16688:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r44.0<1;1,0>:ud                 
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.1<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
        sync.nop                             null                             {Compacted,$7.src}
(W)     add (1|M0)               r42.0<1>:f    r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L16888                  L16888                
L16824:
(W)     addc (1|M0)              r3.0<1>:ud    r10.0<0;1,0>:ud   0xC:ud              {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r42.4<0;1,0>:ud  {I@1}
(W)     send.ugm (1|M0)          null     r6      r42:1   0x0            0x02008584           {A@1,$8} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L16888:
        join (8|M0)                          L16904                                
L16904:
(W)     mov (8|M0)               r127.0<1>:f   r40.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L16928:
(W)     mov (16|M0)              null<1>:ud    0x55D6CB2A:ud                             
(W)     mov (16|M0)              null<1>:ud    0xE88BCCD8:ud                             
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
