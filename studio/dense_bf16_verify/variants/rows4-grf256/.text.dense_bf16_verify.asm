// dense_bf16_verify with four rows a subgroup (R 4, grid (n + 63) / 64) compiled with 256 GRF per thread (-cl-intel-256-GRF-per-thread). Compiled from a throwaway .cl, not hand-edited; the allocation changes the registers the instructions name, no spills.
L0:
(W)     mov (8|M0)               r255.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r255.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r255.2<1>:ud  r255.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r255    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r32.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     shl (1|M0)               r2.1<1>:d     r32.1<0;1,0>:d    6:w               {Compacted,A@1}
(W)     shl (1|M0)               r2.2<1>:d     r32.8<0;1,0>:ub   2:w              
(W)     add (1|M0)               r33.0<1>:d    r2.1<0;1,0>:d     r2.2<0;1,0>:d    {I@1}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r33.0<0;1,0>:ud   r1.7<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L17128                  L17128                
L184:
(W)     add (1|M0)               r2.1<1>:d     r1.7<0;1,0>:d     -1:w              
(W)     or (1|M0)                r33.2<1>:d    r33.0<0;1,0>:d    1:w               {Compacted}
(W)     or (1|M0)                r33.4<1>:d    r33.0<0;1,0>:d    2:w               {Compacted}
(W)     or (1|M0)                r33.6<1>:d    r33.0<0;1,0>:d    3:w               {Compacted}
(W)     mov (8|M0)               r36.0<1>:w    0x76543210:v                              
(W)     sel (1|M0)    (lt)f0.0   r2.2<1>:ud    r33.0<0;1,0>:ud   r2.1<0;1,0>:ud   {I@5}
(W)     sel (1|M0)    (lt)f0.0   r9.0<1>:ud    r33.2<0;1,0>:ud   r2.1<0;1,0>:ud   {I@5}
(W)     shr (1|M0)               r36.4<1>:ud   r1.6<0;1,0>:ud    6:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.2<0;1,0>:ud    r1.12<0;1,0>:uw  {I@3}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r36.4<0;1,0>:d    0:w               {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.2<0;1,0>:ud    r1.6<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     1:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     1:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    31:w              
(W)     addc (1|M0)              r7.0<1>:ud    r5.0<0;1,0>:ud    r1.2<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r9.0<0;1,0>:ud    r1.12<0;1,0>:uw 
(W)     mov (1|M0)               r141.3<1>:ud  r7.0<0;1,0>:ud                   {I@4}
(W)     mach (1|M0)              r11.0<1>:ud   r9.0<0;1,0>:ud    r1.6<0;1,0>:ud   {AccWrEn}
(W)     add3 (1|M0)              r33.1<1>:ud   r8.0<0;0>:ud      r6.0<0;0>:ud      r1.3<0>:ud       {I@4}
(W)     sel (1|M0)    (lt)f0.0   r6.0<1>:ud    r33.4<0;1,0>:ud   r2.1<0;1,0>:ud  
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r2.4<1>:d     r11.0<0;1,0>:d    1:w               {Compacted,I@4}
(W)     shl (1|M0)               r2.2<1>:d     r10.0<0;1,0>:d    1:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.3<1>:ud    r10.0<0;1,0>:ud   31:w              
(W)     addc (1|M0)              r4.0<1>:ud    r2.2<0;1,0>:ud    r1.2<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r3.0<1>:d     r2.4<0;1,0>:d     r2.3<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r6.0<0;1,0>:ud    r1.12<0;1,0>:uw 
(W)     mov (1|M0)               r141.2<1>:ud  r4.0<0;1,0>:ud                   {I@4}
(W)     mach (1|M0)              r8.0<1>:ud    r6.0<0;1,0>:ud    r1.6<0;1,0>:ud   {AccWrEn}
(W)     add3 (1|M0)              r33.3<1>:ud   r5.0<0;0>:ud      r3.0<0;0>:ud      r1.3<0>:ud       {I@4}
(W)     sel (1|M0)    (lt)f0.0   r5.0<1>:ud    r33.6<0;1,0>:ud   r2.1<0;1,0>:ud  
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r9.2<1>:d     r8.0<0;1,0>:d     1:w               {Compacted,I@4}
(W)     shl (1|M0)               r9.0<1>:d     r7.0<0;1,0>:d     1:w               {Compacted,I@2}
(W)     shr (1|M0)               r9.1<1>:ud    r7.0<0;1,0>:ud    31:w              
(W)     addc (1|M0)              r4.0<1>:ud    r9.0<0;1,0>:ud    r1.2<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r2.2<1>:d     r9.2<0;1,0>:d     r9.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r5.0<0;1,0>:ud    r1.12<0;1,0>:uw 
(W)     mov (1|M0)               r141.1<1>:ud  r4.0<0;1,0>:ud                   {I@4}
(W)     mach (1|M0)              r11.0<1>:ud   r5.0<0;1,0>:ud    r1.6<0;1,0>:ud   {AccWrEn}
(W)     add3 (1|M0)              r33.5<1>:ud   r3.0<0;0>:ud      r2.2<0;0>:ud      r1.3<0>:ud       {I@4}
        shl (8|M0)               r3.0<1>:w     r36.0<1;1,0>:w    1:w              
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r6.2<1>:d     r11.0<0;1,0>:d    1:w               {Compacted,I@4}
        mov (8|M0)               r14.0<1>:d    r3.0<1;1,0>:uw                   {I@3}
(W)     shl (1|M0)               r6.0<1>:d     r10.0<0;1,0>:d    1:w               {Compacted,I@3}
(W)     shr (1|M0)               r6.1<1>:ud    r10.0<0;1,0>:ud   31:w              
        shl (8|M0)               r8.0<1>:d     r14.0<1;1,0>:d    2:w               {Compacted,I@3}
        shr (8|M0)               r14.0<1>:ud   r14.0<1;1,0>:ud   30:w              
(W)     addc (1|M0)              r141.0<1>:ud  r6.0<0;1,0>:ud    r1.2<0;1,0>:ud   {AccWrEn,I@4}
(W)     or (1|M0)                r7.0<1>:d     r6.2<0;1,0>:d     r6.1<0;1,0>:d    {I@4}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r37.0<1>:ud   r8.0<1;1,0>:ud    r1.0<0;1,0>:ud   {AccWrEn,Compacted,I@5}
(W)     add3 (1|M0)              r33.7<1>:ud   r4.0<0;0>:ud      r7.0<0;0>:ud      r1.3<0>:ud       {I@2}
        add3 (8|M0)              r39.0<1>:ud   acc0.0<1;0>:ud    r14.0<1;0>:ud     r1.1<0>:ud      
(~f0.0) goto (8|M0)                          L1392                  L1392                
L992:
        mov (8|M0)               r44.0<1>:ud   0x0:ud                             
        mov (8|M0)               r45.0<1>:ud   0x0:ud                             
        mov (8|M0)               r46.0<1>:ud   0x0:ud                             
        mov (8|M0)               r47.0<1>:ud   0x0:ud                             
        mov (8|M0)               r48.0<1>:ud   0x0:ud                             
        mov (8|M0)               r49.0<1>:ud   0x0:ud                             
        mov (8|M0)               r50.0<1>:ud   0x0:ud                             
        mov (8|M0)               r51.0<1>:ud   0x0:ud                             
        mov (8|M0)               r52.0<1>:ud   0x0:ud                             
        mov (8|M0)               r53.0<1>:ud   0x0:ud                             
        mov (8|M0)               r54.0<1>:ud   0x0:ud                             
        mov (8|M0)               r55.0<1>:ud   0x0:ud                             
        mov (8|M0)               r56.0<1>:ud   0x0:ud                             
        mov (8|M0)               r57.0<1>:ud   0x0:ud                             
        mov (8|M0)               r58.0<1>:ud   0x0:ud                             
        mov (8|M0)               r59.0<1>:ud   0x0:ud                             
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
        mov (8|M0)               r76.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r77.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r78.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r79.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r80.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L1392                  L9216                
L1392:
        join (8|M0)                          L9216                                
L1408:
(W)     mul (1|M0)               acc0.0<1>:ud  r1.6<0;1,0>:ud    0xC:uw             
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r2.0<0;1,0>:d     0:w              
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r2.0<0;1,0>:ud    0x2:uw             
(W)     mach (1|M0)              r4.0<1>:ud    r1.6<0;1,0>:ud    0xC:ud              {AccWrEn}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r2.0<0;1,0>:ud    0x3:uw             
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r2.0<0;1,0>:ud    0x1:uw             
(W)     shl (1|M0)               r36.5<1>:d    r1.6<0;1,0>:d     2:w              
(W)     shr (1|M0)               r36.6<1>:ud   r1.6<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r1.6<0;1,0>:ud    0x14:uw             
(W)     mov (1|M0)               r40.2<1>:d    r4.0<0;1,0>:d                    {I@7}
(W)     mov (1|M0)               r42.14<1>:uw  f0.0<0;1,0>:uw                   {Compacted}
(W)     mach (1|M0)              r6.0<1>:ud    r1.6<0;1,0>:ud    0x14:ud              {AccWrEn}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r2.0<0;1,0>:ud    0x4:uw             
(W)     mov (1|M0)               r40.1<1>:ud   r3.0<0;1,0>:ud                   {I@6}
(W)     mov (1|M0)               r42.12<1>:uw  f1.0<0;1,0>:uw                   {Compacted}
(W)     mov (1|M0)               r42.11<1>:uw  f0.1<0;1,0>:uw                  
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r1.6<0;1,0>:ud    0x18:uw             
(W)     shl (1|M0)               r36.7<1>:d    r1.6<0;1,0>:d     3:w              
(W)     shr (1|M0)               r40.0<1>:ud   r1.6<0;1,0>:ud    29:w              
(W)     mach (1|M0)              r8.0<1>:ud    r1.6<0;1,0>:ud    0x18:ud              {AccWrEn}
(W)     mov (1|M0)               r42.10<1>:uw  f0.0<0;1,0>:uw                   {Compacted}
(W)     shl (1|M0)               r40.3<1>:d    r1.6<0;1,0>:d     4:w              
(W)     shr (1|M0)               r40.4<1>:ud   r1.6<0;1,0>:ud    28:w              
        mov (8|M0)               r80.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r1.6<0;1,0>:ud    0x1C:uw             
        mov (8|M0)               r79.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r78.0<1>:f    0.0:f                               {Compacted}
(W)     mach (1|M0)              r4.0<1>:ud    r1.6<0;1,0>:ud    0x1C:ud              {AccWrEn}
        mov (8|M0)               r77.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r44.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r45.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r46.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        mov (8|M0)               r47.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r48.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r49.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r50.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r51.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r52.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r53.0<1>:f    0.0:f                               {Compacted}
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
        mov (8|M0)               r76.0<1>:f    0.0:f                               {Compacted}
(W)     mov (4|M0)               r43.4<1>:d    r141.0<1;1,0>:d                 
(W)     mov (1|M0)               r41.3<1>:d    0:w                              
(W)     mov (1|M0)               r42.13<1>:uw  f1.1<0;1,0>:uw                  
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r2.0<0;1,0>:ud    0x5:uw             
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r2.0<0;1,0>:ud    0x6:uw             
(W)     mov (1|M0)               r40.6<1>:d    r6.0<0;1,0>:d                   
(W)     mov (1|M0)               r40.5<1>:ud   r5.0<0;1,0>:ud                  
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r2.0<0;1,0>:ud    0x7:uw             
(W)     mov (1|M0)               r41.0<1>:f    r8.0<0;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r40.7<1>:ud   r7.0<0;1,0>:ud                  
(W)     mov (1|M0)               r41.2<1>:d    r4.0<0;1,0>:d                    {I@7}
(W)     mov (1|M0)               r41.1<1>:ud   r3.0<0;1,0>:ud                   {I@7}
L2256:
(W)     mov (1|M0)               r2.2<2>:d     r43.7<0;1,0>:d                   {I@7}
(W)     mov (1|M0)               r2.3<2>:d     r33.1<0;1,0>:d                  
(W)     mov (1|M0)               r2.4<2>:d     r43.6<0;1,0>:d                  
(W)     mov (1|M0)               r2.5<2>:d     r33.3<0;1,0>:d                  
(W)     mov (1|M0)               r2.6<2>:d     r43.5<0;1,0>:d                  
(W)     mov (1|M0)               r2.7<2>:d     r33.5<0;1,0>:d                  
(W)     mov (1|M0)               r3.2<2>:d     r43.4<0;1,0>:d                  
(W)     mov (1|M0)               r3.3<2>:d     r33.7<0;1,0>:d                  
        sync.nop                             null                             {Compacted,$1.src}
(W)     mov (2|M0)               r6.0<1>:ud    r2.2<1;1,0>:ud                   {I@7}
        sync.nop                             null                             {Compacted,$3.src}
(W)     mov (2|M0)               r7.0<1>:ud    r2.4<1;1,0>:ud                   {I@6}
        sync.nop                             null                             {Compacted,$4.src}
(W)     mov (2|M0)               r8.0<1>:ud    r2.6<1;1,0>:ud                   {A@1}
(W)     addc (1|M0)              r42.0<1>:ud   r43.7<0;1,0>:ud   0x80:ud              {AccWrEn}
        sync.nop                             null                             {Compacted,$2.src}
(W)     mov (2|M0)               r9.0<1>:ud    r3.2<1;1,0>:ud                   {I@5}
(W)     send.ugm (1|M0)          r71      r6      null:0  0x0            0x0240E580           {A@5,$1} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     send.ugm (1|M0)          r81      r7      null:0  0x0            0x0240E580           {A@4,$3} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     send.ugm (1|M0)          r85      r8      null:0  0x0            0x0240E580           {A@3,$4} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     send.ugm (1|M0)          r89      r9      null:0  0x0            0x0240E580           {A@2,$2} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     addc (1|M0)              r43.0<1>:ud   r43.6<0;1,0>:ud   0x80:ud              {AccWrEn}
(W)     mov (1|M0)               f1.1<1>:uw    r42.14<0;1,0>:uw                
(W)     add (1|M0)               r33.1<1>:ud   r3.0<0;1,0>:ud    r33.1<0;1,0>:ud  {I@3}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r75.0<1>:ud   r43.5<0;1,0>:ud   0x80:ud              {AccWrEn}
(W)     add (1|M0)               r33.3<1>:ud   r4.0<0;1,0>:ud    r33.3<0;1,0>:ud  {I@2}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r93.0<1>:ud   r43.4<0;1,0>:ud   0x80:ud              {AccWrEn}
(W)     add (1|M0)               r33.5<1>:ud   r5.0<0;1,0>:ud    r33.5<0;1,0>:ud  {I@2}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r33.7<1>:ud   r10.0<0;1,0>:ud   r33.7<0;1,0>:ud  {I@1}
(f1.1)  goto (8|M0)                          L9048                  L9048                
L2736:
        mov (8|M0)               r4.0<2>:d     r37.0<1;1,0>:d                  
        addc (8|M0)              r3.0<1>:ud    r37.0<1;1,0>:ud   0x40:ud              {AccWrEn,Compacted}
        mov (8|M0)               r4.1<2>:d     r39.0<1;1,0>:d                  
        shl (8|M0)               r94.0<1>:d    r71.0<1;1,0>:d    16:w               {Compacted,$1.dst}
        shl (8|M0)               r102.0<1>:d   r81.0<1;1,0>:d    16:w               {Compacted,$3.dst}
        shl (8|M0)               r110.0<1>:d   r85.0<1;1,0>:d    16:w               {Compacted,$4.dst}
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$2.src}
        send.ugm (8|M0)          r8       r4      null:0  0x0            0x04201580           {A@5,$5} // wr:2+0, rd:2; load.ugm.d32x2.a64
        addc (8|M0)              r7.0<1>:ud    r37.0<1;1,0>:ud   0x80:ud              {AccWrEn,Compacted}
        shl (8|M0)               r115.0<1>:d   r89.0<1;1,0>:d    16:w               {Compacted,$2.dst}
        and (8|M0)               r95.0<1>:d    r71.0<1;1,0>:d    -65536:d              
        add (8|M0)               r10.1<2>:ud   r6.0<1;1,0>:ud    r39.0<1;1,0>:ud  {Compacted,I@4}
        mov (8|M0)               r10.0<2>:d    r3.0<1;1,0>:d                   
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r15.0<1>:ud   r37.0<1;1,0>:ud   0xC0:ud              {AccWrEn,Compacted}
        and (8|M0)               r108.0<1>:d   r81.0<1;1,0>:d    -65536:d              
        and (8|M0)               r111.0<1>:d   r85.0<1;1,0>:d    -65536:d              
        send.ugm (8|M0)          r12      r10     null:0  0x0            0x04201580           {A@5,$6} // wr:2+0, rd:2; load.ugm.d32x2.a64
        add (8|M0)               r16.1<2>:ud   r14.0<1;1,0>:ud   r39.0<1;1,0>:ud  {Compacted,I@4}
        mov (8|M0)               r16.0<2>:d    r7.0<1;1,0>:d                   
        mov (8|M0)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        and (8|M0)               r118.0<1>:d   r89.0<1;1,0>:d    -65536:d              
        shl (8|M0)               r96.0<1>:d    r72.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r100.0<1>:d   r82.0<1;1,0>:d    16:w               {Compacted}
        send.ugm (8|M0)          r20      r16     null:0  0x0            0x04201580           {A@5,$7} // wr:2+0, rd:2; load.ugm.d32x2.a64
        add (8|M0)               r22.1<2>:ud   r18.0<1;1,0>:ud   r39.0<1;1,0>:ud  {Compacted,I@4}
        mov (8|M0)               r22.0<2>:d    r15.0<1;1,0>:d                  
        shl (8|M0)               r116.0<1>:d   r86.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r119.0<1>:d   r90.0<1;1,0>:d    16:w               {Compacted}
        and (8|M0)               r97.0<1>:d    r72.0<1;1,0>:d    -65536:d              
        and (8|M0)               r101.0<1>:d   r82.0<1;1,0>:d    -65536:d              
        send.ugm (8|M0)          r4       r22     null:0  0x0            0x04201580           {A@5,$8} // wr:2+0, rd:2; load.ugm.d32x2.a64
        and (8|M0)               r117.0<1>:d   r86.0<1;1,0>:d    -65536:d              
        and (8|M0)               r121.0<1>:d   r90.0<1;1,0>:d    -65536:d              
        shl (8|M0)               r98.0<1>:d    r73.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r103.0<1>:d   r83.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r112.0<1>:d   r87.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r122.0<1>:d   r91.0<1;1,0>:d    16:w               {Compacted}
        and (8|M0)               r99.0<1>:d    r73.0<1;1,0>:d    -65536:d              
        and (8|M0)               r106.0<1>:d   r83.0<1;1,0>:d    -65536:d              
        and (8|M0)               r120.0<1>:d   r87.0<1;1,0>:d    -65536:d              
        and (8|M0)               r123.0<1>:d   r91.0<1;1,0>:d    -65536:d              
        shl (8|M0)               r104.0<1>:d   r74.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r107.0<1>:d   r84.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r113.0<1>:d   r88.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r128.0<1>:d   r92.0<1;1,0>:d    16:w               {Compacted}
(W)     mov (1|M0)               f1.1<1>:uw    r42.13<0;1,0>:uw                
        and (8|M0)               r105.0<1>:d   r74.0<1;1,0>:d    -65536:d              
        and (8|M0)               r109.0<1>:d   r84.0<1;1,0>:d    -65536:d              
        and (8|M0)               r114.0<1>:d   r88.0<1;1,0>:d    -65536:d              
        and (8|M0)               r136.0<1>:d   r92.0<1;1,0>:d    -65536:d              
        mad (8|M0)               acc0.0<1>:f   r76.0<1;0>:f      r8.0<1;0>:f       r94.0<1>:f       {Compacted,$5.dst}
        mad (8|M0)               acc1.0<1>:f   r70.0<1;0>:f      r8.0<1;0>:f       r102.0<1>:f      {Compacted}
        mad (8|M0)               acc2.0<1>:f   r69.0<1;0>:f      r8.0<1;0>:f       r110.0<1>:f      {Compacted}
        mad (8|M0)               acc3.0<1>:f   r68.0<1;0>:f      r8.0<1;0>:f       r115.0<1>:f      {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r9.0<1;0>:f       r95.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r9.0<1;0>:f       r108.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r9.0<1;0>:f       r111.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r9.0<1;0>:f       r118.0<1>:f     
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r12.0<1;0>:f      r96.0<1>:f       {$6.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r12.0<1;0>:f      r100.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r12.0<1;0>:f      r116.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r12.0<1;0>:f      r119.0<1>:f     
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r13.0<1;0>:f      r97.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r13.0<1;0>:f      r101.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r13.0<1;0>:f      r117.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r13.0<1;0>:f      r121.0<1>:f     
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r20.0<1;0>:f      r98.0<1>:f       {$7.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r20.0<1;0>:f      r103.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r20.0<1;0>:f      r112.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r20.0<1;0>:f      r122.0<1>:f     
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r21.0<1;0>:f      r99.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r21.0<1;0>:f      r106.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r21.0<1;0>:f      r120.0<1>:f      {I@7}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r21.0<1;0>:f      r123.0<1>:f      {I@7}
        sync.nop                             null                             {Compacted,$8.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r4.0<1;0>:f       r104.0<1>:f      {I@7}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r4.0<1;0>:f       r107.0<1>:f      {I@7}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r4.0<1;0>:f       r113.0<1>:f      {I@7}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r4.0<1;0>:f       r128.0<1>:f      {I@6}
        mad (8|M0)               r76.0<1>:f    acc0.0<1;0>:f     r5.0<1;0>:f       r105.0<1>:f      {I@4}
        mad (8|M0)               r70.0<1>:f    acc1.0<1;0>:f     r5.0<1;0>:f       r109.0<1>:f      {I@3}
        mad (8|M0)               r69.0<1>:f    acc2.0<1;0>:f     r5.0<1;0>:f       r114.0<1>:f      {I@2}
        mad (8|M0)               r68.0<1>:f    acc3.0<1;0>:f     r5.0<1;0>:f       r136.0<1>:f      {I@1}
(~f1.1) goto (8|M0)                          L9048                  L9048                
L3864:
        addc (8|M0)              r3.0<1>:ud    r37.0<1;1,0>:ud   r36.5<0;1,0>:ud  {AccWrEn,Compacted,A@3}
(W)     mov (1|M0)               f1.1<1>:uw    r42.12<0;1,0>:uw                
        add3 (8|M0)              r4.0<1>:ud    acc0.0<1;0>:ud    r39.0<1;0>:ud     r36.6<0>:ud     
        mov (8|M0)               r6.0<2>:d     r3.0<1;1,0>:d                    {I@3}
        addc (8|M0)              r5.0<1>:ud    r3.0<1;1,0>:ud    0x40:ud              {AccWrEn,Compacted,F@1}
        mov (8|M0)               r6.1<2>:d     r4.0<1;1,0>:d                    {I@3}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r11.0<1>:ud   r3.0<1;1,0>:ud    0x80:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r8       r6      null:0  0x0            0x04201580           {A@3,$9} // wr:2+0, rd:2; load.ugm.d32x2.a64
        add (8|M0)               r12.1<2>:ud   r10.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r12.0<2>:d    r5.0<1;1,0>:d                   
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r15.0<1>:ud   r3.0<1;1,0>:ud    0xC0:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r16      r12     null:0  0x0            0x04201580           {A@3,$10} // wr:2+0, rd:2; load.ugm.d32x2.a64
        add (8|M0)               r18.1<2>:ud   r14.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r18.0<2>:d    r11.0<1;1,0>:d                  
        mov (8|M0)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        send.ugm (8|M0)          r20      r18     null:0  0x0            0x04201580           {A@2,$11} // wr:2+0, rd:2; load.ugm.d32x2.a64
        add (8|M0)               r24.1<2>:ud   r22.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,I@1}
        mov (8|M0)               r24.0<2>:d    r15.0<1;1,0>:d                  
        send.ugm (8|M0)          r28      r24     null:0  0x0            0x04201580           {A@1,$12} // wr:2+0, rd:2; load.ugm.d32x2.a64
        mad (8|M0)               acc0.0<1>:f   r67.0<1;0>:f      r8.0<1;0>:f       r94.0<1>:f       {Compacted,$9.dst}
        mad (8|M0)               acc1.0<1>:f   r66.0<1;0>:f      r8.0<1;0>:f       r102.0<1>:f      {Compacted}
        mad (8|M0)               acc2.0<1>:f   r65.0<1;0>:f      r8.0<1;0>:f       r110.0<1>:f      {Compacted}
        mad (8|M0)               acc3.0<1>:f   r64.0<1;0>:f      r8.0<1;0>:f       r115.0<1>:f      {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r9.0<1;0>:f       r95.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r9.0<1;0>:f       r108.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r9.0<1;0>:f       r111.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r9.0<1;0>:f       r118.0<1>:f     
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r16.0<1;0>:f      r96.0<1>:f       {$10.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r16.0<1;0>:f      r100.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r16.0<1;0>:f      r116.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r16.0<1;0>:f      r119.0<1>:f     
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r17.0<1;0>:f      r97.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r17.0<1;0>:f      r101.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r17.0<1;0>:f      r117.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r17.0<1;0>:f      r121.0<1>:f     
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r20.0<1;0>:f      r98.0<1>:f       {$11.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r20.0<1;0>:f      r103.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r20.0<1;0>:f      r112.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r20.0<1;0>:f      r122.0<1>:f     
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r21.0<1;0>:f      r99.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r21.0<1;0>:f      r106.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r21.0<1;0>:f      r120.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r21.0<1;0>:f      r123.0<1>:f     
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r28.0<1;0>:f      r104.0<1>:f      {$12.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r28.0<1;0>:f      r107.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r28.0<1;0>:f      r113.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r28.0<1;0>:f      r128.0<1>:f     
        mad (8|M0)               r67.0<1>:f    acc0.0<1;0>:f     r29.0<1;0>:f      r105.0<1>:f     
        mad (8|M0)               r66.0<1>:f    acc1.0<1;0>:f     r29.0<1;0>:f      r109.0<1>:f     
        mad (8|M0)               r65.0<1>:f    acc2.0<1;0>:f     r29.0<1;0>:f      r114.0<1>:f     
        mad (8|M0)               r64.0<1>:f    acc3.0<1;0>:f     r29.0<1;0>:f      r136.0<1>:f     
(~f1.1) goto (8|M0)                          L9048                  L9048                
L4616:
        addc (8|M0)              r3.0<1>:ud    r37.0<1;1,0>:ud   r36.7<0;1,0>:ud  {AccWrEn,Compacted,A@3}
(W)     mov (1|M0)               f1.1<1>:uw    r42.11<0;1,0>:uw                
        add3 (8|M0)              r4.0<1>:ud    acc0.0<1;0>:ud    r39.0<1;0>:ud     r40.0<0>:ud     
        mov (8|M0)               r6.0<2>:d     r3.0<1;1,0>:d                    {I@3}
        addc (8|M0)              r5.0<1>:ud    r3.0<1;1,0>:ud    0x40:ud              {AccWrEn,Compacted}
        mov (8|M0)               r6.1<2>:d     r4.0<1;1,0>:d                    {I@3}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r11.0<1>:ud   r3.0<1;1,0>:ud    0x80:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r8       r6      null:0  0x0            0x04201580           {A@3,$13} // wr:2+0, rd:2; load.ugm.d32x2.a64
        add (8|M0)               r12.1<2>:ud   r10.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r12.0<2>:d    r5.0<1;1,0>:d                   
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r15.0<1>:ud   r3.0<1;1,0>:ud    0xC0:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r16      r12     null:0  0x0            0x04201580           {A@3,$14} // wr:2+0, rd:2; load.ugm.d32x2.a64
        add (8|M0)               r18.1<2>:ud   r14.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r18.0<2>:d    r11.0<1;1,0>:d                  
        mov (8|M0)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        send.ugm (8|M0)          r20      r18     null:0  0x0            0x04201580           {A@2,$15} // wr:2+0, rd:2; load.ugm.d32x2.a64
        add (8|M0)               r24.1<2>:ud   r22.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,I@1}
        mov (8|M0)               r24.0<2>:d    r15.0<1;1,0>:d                  
        send.ugm (8|M0)          r28      r24     null:0  0x0            0x04201580           {A@1,$0} // wr:2+0, rd:2; load.ugm.d32x2.a64
        mad (8|M0)               acc0.0<1>:f   r63.0<1;0>:f      r8.0<1;0>:f       r94.0<1>:f       {Compacted,$13.dst}
        mad (8|M0)               acc1.0<1>:f   r62.0<1;0>:f      r8.0<1;0>:f       r102.0<1>:f      {Compacted}
        mad (8|M0)               acc2.0<1>:f   r61.0<1;0>:f      r8.0<1;0>:f       r110.0<1>:f      {Compacted}
        mad (8|M0)               acc3.0<1>:f   r60.0<1;0>:f      r8.0<1;0>:f       r115.0<1>:f      {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r9.0<1;0>:f       r95.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r9.0<1;0>:f       r108.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r9.0<1;0>:f       r111.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r9.0<1;0>:f       r118.0<1>:f     
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r16.0<1;0>:f      r96.0<1>:f       {$14.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r16.0<1;0>:f      r100.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r16.0<1;0>:f      r116.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r16.0<1;0>:f      r119.0<1>:f     
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r17.0<1;0>:f      r97.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r17.0<1;0>:f      r101.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r17.0<1;0>:f      r117.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r17.0<1;0>:f      r121.0<1>:f     
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r20.0<1;0>:f      r98.0<1>:f       {$15.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r20.0<1;0>:f      r103.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r20.0<1;0>:f      r112.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r20.0<1;0>:f      r122.0<1>:f     
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r21.0<1;0>:f      r99.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r21.0<1;0>:f      r106.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r21.0<1;0>:f      r120.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r21.0<1;0>:f      r123.0<1>:f     
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r28.0<1;0>:f      r104.0<1>:f      {$0.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r28.0<1;0>:f      r107.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r28.0<1;0>:f      r113.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r28.0<1;0>:f      r128.0<1>:f     
        mad (8|M0)               r63.0<1>:f    acc0.0<1;0>:f     r29.0<1;0>:f      r105.0<1>:f     
        mad (8|M0)               r62.0<1>:f    acc1.0<1;0>:f     r29.0<1;0>:f      r109.0<1>:f     
        mad (8|M0)               r61.0<1>:f    acc2.0<1;0>:f     r29.0<1;0>:f      r114.0<1>:f     
        mad (8|M0)               r60.0<1>:f    acc3.0<1;0>:f     r29.0<1;0>:f      r136.0<1>:f     
(~f1.1) goto (8|M0)                          L9048                  L9048                
L5368:
        addc (8|M0)              r3.0<1>:ud    r37.0<1;1,0>:ud   r40.1<0;1,0>:ud  {AccWrEn,Compacted,A@3}
(W)     mov (1|M0)               f1.1<1>:uw    r42.10<0;1,0>:uw                
        add3 (8|M0)              r4.0<1>:ud    acc0.0<1;0>:ud    r39.0<1;0>:ud     r40.2<0>:ud     
        mov (8|M0)               r6.0<2>:d     r3.0<1;1,0>:d                    {I@3}
        addc (8|M0)              r5.0<1>:ud    r3.0<1;1,0>:ud    0x40:ud              {AccWrEn,Compacted}
        mov (8|M0)               r6.1<2>:d     r4.0<1;1,0>:d                    {I@3}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r11.0<1>:ud   r3.0<1;1,0>:ud    0x80:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r8       r6      null:0  0x0            0x04201580           {A@3,$5} // wr:2+0, rd:2; load.ugm.d32x2.a64
        add (8|M0)               r12.1<2>:ud   r10.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r12.0<2>:d    r5.0<1;1,0>:d                   
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r15.0<1>:ud   r3.0<1;1,0>:ud    0xC0:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r16      r12     null:0  0x0            0x04201580           {A@3,$6} // wr:2+0, rd:2; load.ugm.d32x2.a64
        add (8|M0)               r18.1<2>:ud   r14.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r18.0<2>:d    r11.0<1;1,0>:d                  
        mov (8|M0)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        send.ugm (8|M0)          r20      r18     null:0  0x0            0x04201580           {A@2,$7} // wr:2+0, rd:2; load.ugm.d32x2.a64
        add (8|M0)               r24.1<2>:ud   r22.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,I@1}
        mov (8|M0)               r24.0<2>:d    r15.0<1;1,0>:d                  
        send.ugm (8|M0)          r28      r24     null:0  0x0            0x04201580           {A@1,$8} // wr:2+0, rd:2; load.ugm.d32x2.a64
        mad (8|M0)               acc0.0<1>:f   r59.0<1;0>:f      r8.0<1;0>:f       r94.0<1>:f       {Compacted,$5.dst}
        mad (8|M0)               acc1.0<1>:f   r58.0<1;0>:f      r8.0<1;0>:f       r102.0<1>:f      {Compacted}
        mad (8|M0)               acc2.0<1>:f   r57.0<1;0>:f      r8.0<1;0>:f       r110.0<1>:f      {Compacted}
        mad (8|M0)               acc3.0<1>:f   r56.0<1;0>:f      r8.0<1;0>:f       r115.0<1>:f      {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r9.0<1;0>:f       r95.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r9.0<1;0>:f       r108.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r9.0<1;0>:f       r111.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r9.0<1;0>:f       r118.0<1>:f     
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r16.0<1;0>:f      r96.0<1>:f       {$6.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r16.0<1;0>:f      r100.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r16.0<1;0>:f      r116.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r16.0<1;0>:f      r119.0<1>:f     
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r17.0<1;0>:f      r97.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r17.0<1;0>:f      r101.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r17.0<1;0>:f      r117.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r17.0<1;0>:f      r121.0<1>:f     
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r20.0<1;0>:f      r98.0<1>:f       {$7.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r20.0<1;0>:f      r103.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r20.0<1;0>:f      r112.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r20.0<1;0>:f      r122.0<1>:f     
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r21.0<1;0>:f      r99.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r21.0<1;0>:f      r106.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r21.0<1;0>:f      r120.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r21.0<1;0>:f      r123.0<1>:f     
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r28.0<1;0>:f      r104.0<1>:f      {$8.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r28.0<1;0>:f      r107.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r28.0<1;0>:f      r113.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r28.0<1;0>:f      r128.0<1>:f     
        mad (8|M0)               r59.0<1>:f    acc0.0<1;0>:f     r29.0<1;0>:f      r105.0<1>:f     
        mad (8|M0)               r58.0<1>:f    acc1.0<1;0>:f     r29.0<1;0>:f      r109.0<1>:f     
        mad (8|M0)               r57.0<1>:f    acc2.0<1;0>:f     r29.0<1;0>:f      r114.0<1>:f     
        mad (8|M0)               r56.0<1>:f    acc3.0<1;0>:f     r29.0<1;0>:f      r136.0<1>:f     
(~f1.1) goto (8|M0)                          L9048                  L9048                
L6120:
        addc (8|M0)              r3.0<1>:ud    r37.0<1;1,0>:ud   r40.3<0;1,0>:ud  {AccWrEn,Compacted,A@3}
        add3 (8|M0)              r4.0<1>:ud    acc0.0<1;0>:ud    r39.0<1;0>:ud     r40.4<0>:ud     
        mov (8|M0)               r6.0<2>:d     r3.0<1;1,0>:d                    {I@2}
        addc (8|M0)              r5.0<1>:ud    r3.0<1;1,0>:ud    0x40:ud              {AccWrEn,Compacted}
        mov (8|M0)               r6.1<2>:d     r4.0<1;1,0>:d                    {I@3}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r11.0<1>:ud   r3.0<1;1,0>:ud    0x80:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r8       r6      null:0  0x0            0x04201580           {A@3,$9} // wr:2+0, rd:2; load.ugm.d32x2.a64
        add (8|M0)               r12.1<2>:ud   r10.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r12.0<2>:d    r5.0<1;1,0>:d                   
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r15.0<1>:ud   r3.0<1;1,0>:ud    0xC0:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r16      r12     null:0  0x0            0x04201580           {A@3,$10} // wr:2+0, rd:2; load.ugm.d32x2.a64
        add (8|M0)               r18.1<2>:ud   r14.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r18.0<2>:d    r11.0<1;1,0>:d                  
        mov (8|M0)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        send.ugm (8|M0)          r20      r18     null:0  0x0            0x04201580           {A@2,$11} // wr:2+0, rd:2; load.ugm.d32x2.a64
        add (8|M0)               r24.1<2>:ud   r22.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,I@1}
        mov (8|M0)               r24.0<2>:d    r15.0<1;1,0>:d                  
        send.ugm (8|M0)          r28      r24     null:0  0x0            0x04201580           {A@1,$12} // wr:2+0, rd:2; load.ugm.d32x2.a64
        mad (8|M0)               acc0.0<1>:f   r55.0<1;0>:f      r8.0<1;0>:f       r94.0<1>:f       {Compacted,$9.dst}
        mad (8|M0)               acc1.0<1>:f   r54.0<1;0>:f      r8.0<1;0>:f       r102.0<1>:f      {Compacted}
        mad (8|M0)               acc2.0<1>:f   r53.0<1;0>:f      r8.0<1;0>:f       r110.0<1>:f      {Compacted}
        mad (8|M0)               acc3.0<1>:f   r52.0<1;0>:f      r8.0<1;0>:f       r115.0<1>:f      {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r9.0<1;0>:f       r95.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r9.0<1;0>:f       r108.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r9.0<1;0>:f       r111.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r9.0<1;0>:f       r118.0<1>:f     
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r16.0<1;0>:f      r96.0<1>:f       {$10.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r16.0<1;0>:f      r100.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r16.0<1;0>:f      r116.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r16.0<1;0>:f      r119.0<1>:f     
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r17.0<1;0>:f      r97.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r17.0<1;0>:f      r101.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r17.0<1;0>:f      r117.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r17.0<1;0>:f      r121.0<1>:f     
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r20.0<1;0>:f      r98.0<1>:f       {$11.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r20.0<1;0>:f      r103.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r20.0<1;0>:f      r112.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r20.0<1;0>:f      r122.0<1>:f     
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r21.0<1;0>:f      r99.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r21.0<1;0>:f      r106.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r21.0<1;0>:f      r120.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r21.0<1;0>:f      r123.0<1>:f     
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r28.0<1;0>:f      r104.0<1>:f      {$12.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r28.0<1;0>:f      r107.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r28.0<1;0>:f      r113.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r28.0<1;0>:f      r128.0<1>:f     
        mad (8|M0)               r55.0<1>:f    acc0.0<1;0>:f     r29.0<1;0>:f      r105.0<1>:f     
        mad (8|M0)               r54.0<1>:f    acc1.0<1;0>:f     r29.0<1;0>:f      r109.0<1>:f     
        mad (8|M0)               r53.0<1>:f    acc2.0<1;0>:f     r29.0<1;0>:f      r114.0<1>:f     
        mad (8|M0)               r52.0<1>:f    acc3.0<1;0>:f     r29.0<1;0>:f      r136.0<1>:f     
(~f1.0) goto (8|M0)                          L9048                  L9048                
L6856:
        addc (8|M0)              r3.0<1>:ud    r37.0<1;1,0>:ud   r40.5<0;1,0>:ud  {AccWrEn,Compacted,A@3}
        add3 (8|M0)              r4.0<1>:ud    acc0.0<1;0>:ud    r39.0<1;0>:ud     r40.6<0>:ud     
        mov (8|M0)               r6.0<2>:d     r3.0<1;1,0>:d                    {I@2}
        addc (8|M0)              r5.0<1>:ud    r3.0<1;1,0>:ud    0x40:ud              {AccWrEn,Compacted}
        mov (8|M0)               r6.1<2>:d     r4.0<1;1,0>:d                    {I@3}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r11.0<1>:ud   r3.0<1;1,0>:ud    0x80:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r8       r6      null:0  0x0            0x04201580           {A@3,$13} // wr:2+0, rd:2; load.ugm.d32x2.a64
        add (8|M0)               r12.1<2>:ud   r10.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r12.0<2>:d    r5.0<1;1,0>:d                   
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r15.0<1>:ud   r3.0<1;1,0>:ud    0xC0:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r16      r12     null:0  0x0            0x04201580           {A@3,$14} // wr:2+0, rd:2; load.ugm.d32x2.a64
        add (8|M0)               r18.1<2>:ud   r14.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r18.0<2>:d    r11.0<1;1,0>:d                  
        mov (8|M0)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        send.ugm (8|M0)          r20      r18     null:0  0x0            0x04201580           {A@2,$15} // wr:2+0, rd:2; load.ugm.d32x2.a64
        add (8|M0)               r24.1<2>:ud   r22.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,I@1}
        mov (8|M0)               r24.0<2>:d    r15.0<1;1,0>:d                  
        send.ugm (8|M0)          r28      r24     null:0  0x0            0x04201580           {A@1,$0} // wr:2+0, rd:2; load.ugm.d32x2.a64
        mad (8|M0)               acc0.0<1>:f   r51.0<1;0>:f      r8.0<1;0>:f       r94.0<1>:f       {Compacted,$13.dst}
        mad (8|M0)               acc1.0<1>:f   r50.0<1;0>:f      r8.0<1;0>:f       r102.0<1>:f      {Compacted}
        mad (8|M0)               acc2.0<1>:f   r49.0<1;0>:f      r8.0<1;0>:f       r110.0<1>:f      {Compacted}
        mad (8|M0)               acc3.0<1>:f   r48.0<1;0>:f      r8.0<1;0>:f       r115.0<1>:f      {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r9.0<1;0>:f       r95.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r9.0<1;0>:f       r108.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r9.0<1;0>:f       r111.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r9.0<1;0>:f       r118.0<1>:f     
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r16.0<1;0>:f      r96.0<1>:f       {$14.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r16.0<1;0>:f      r100.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r16.0<1;0>:f      r116.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r16.0<1;0>:f      r119.0<1>:f     
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r17.0<1;0>:f      r97.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r17.0<1;0>:f      r101.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r17.0<1;0>:f      r117.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r17.0<1;0>:f      r121.0<1>:f     
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r20.0<1;0>:f      r98.0<1>:f       {$15.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r20.0<1;0>:f      r103.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r20.0<1;0>:f      r112.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r20.0<1;0>:f      r122.0<1>:f     
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r21.0<1;0>:f      r99.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r21.0<1;0>:f      r106.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r21.0<1;0>:f      r120.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r21.0<1;0>:f      r123.0<1>:f     
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r28.0<1;0>:f      r104.0<1>:f      {$0.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r28.0<1;0>:f      r107.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r28.0<1;0>:f      r113.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r28.0<1;0>:f      r128.0<1>:f     
        mad (8|M0)               r51.0<1>:f    acc0.0<1;0>:f     r29.0<1;0>:f      r105.0<1>:f     
        mad (8|M0)               r50.0<1>:f    acc1.0<1;0>:f     r29.0<1;0>:f      r109.0<1>:f     
        mad (8|M0)               r49.0<1>:f    acc2.0<1;0>:f     r29.0<1;0>:f      r114.0<1>:f     
        mad (8|M0)               r48.0<1>:f    acc3.0<1;0>:f     r29.0<1;0>:f      r136.0<1>:f     
(~f0.1) goto (8|M0)                          L9048                  L9048                
L7592:
        addc (8|M0)              r3.0<1>:ud    r37.0<1;1,0>:ud   r40.7<0;1,0>:ud  {AccWrEn,Compacted,A@3}
        add3 (8|M0)              r4.0<1>:ud    acc0.0<1;0>:ud    r39.0<1;0>:ud     r41.0<0>:ud     
        mov (8|M0)               r6.0<2>:d     r3.0<1;1,0>:d                    {I@2}
        addc (8|M0)              r5.0<1>:ud    r3.0<1;1,0>:ud    0x40:ud              {AccWrEn,Compacted}
        mov (8|M0)               r6.1<2>:d     r4.0<1;1,0>:d                    {I@3}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r11.0<1>:ud   r3.0<1;1,0>:ud    0x80:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r8       r6      null:0  0x0            0x04201580           {A@3,$5} // wr:2+0, rd:2; load.ugm.d32x2.a64
        add (8|M0)               r12.1<2>:ud   r10.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r12.0<2>:d    r5.0<1;1,0>:d                   
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r15.0<1>:ud   r3.0<1;1,0>:ud    0xC0:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r16      r12     null:0  0x0            0x04201580           {A@3,$6} // wr:2+0, rd:2; load.ugm.d32x2.a64
        add (8|M0)               r18.1<2>:ud   r14.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r18.0<2>:d    r11.0<1;1,0>:d                  
        mov (8|M0)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        send.ugm (8|M0)          r20      r18     null:0  0x0            0x04201580           {A@2,$7} // wr:2+0, rd:2; load.ugm.d32x2.a64
        add (8|M0)               r24.1<2>:ud   r22.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,I@1}
        mov (8|M0)               r24.0<2>:d    r15.0<1;1,0>:d                  
        send.ugm (8|M0)          r28      r24     null:0  0x0            0x04201580           {A@1,$8} // wr:2+0, rd:2; load.ugm.d32x2.a64
        mad (8|M0)               acc0.0<1>:f   r47.0<1;0>:f      r8.0<1;0>:f       r94.0<1>:f       {Compacted,$5.dst}
        mad (8|M0)               acc1.0<1>:f   r46.0<1;0>:f      r8.0<1;0>:f       r102.0<1>:f      {Compacted}
        mad (8|M0)               acc2.0<1>:f   r45.0<1;0>:f      r8.0<1;0>:f       r110.0<1>:f      {Compacted}
        mad (8|M0)               acc3.0<1>:f   r44.0<1;0>:f      r8.0<1;0>:f       r115.0<1>:f      {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r9.0<1;0>:f       r95.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r9.0<1;0>:f       r108.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r9.0<1;0>:f       r111.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r9.0<1;0>:f       r118.0<1>:f     
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r16.0<1;0>:f      r96.0<1>:f       {$6.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r16.0<1;0>:f      r100.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r16.0<1;0>:f      r116.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r16.0<1;0>:f      r119.0<1>:f     
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r17.0<1;0>:f      r97.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r17.0<1;0>:f      r101.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r17.0<1;0>:f      r117.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r17.0<1;0>:f      r121.0<1>:f     
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r20.0<1;0>:f      r98.0<1>:f       {$7.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r20.0<1;0>:f      r103.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r20.0<1;0>:f      r112.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r20.0<1;0>:f      r122.0<1>:f     
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r21.0<1;0>:f      r99.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r21.0<1;0>:f      r106.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r21.0<1;0>:f      r120.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r21.0<1;0>:f      r123.0<1>:f     
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r28.0<1;0>:f      r104.0<1>:f      {$8.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r28.0<1;0>:f      r107.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r28.0<1;0>:f      r113.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r28.0<1;0>:f      r128.0<1>:f     
        mad (8|M0)               r47.0<1>:f    acc0.0<1;0>:f     r29.0<1;0>:f      r105.0<1>:f     
        mad (8|M0)               r46.0<1>:f    acc1.0<1;0>:f     r29.0<1;0>:f      r109.0<1>:f     
        mad (8|M0)               r45.0<1>:f    acc2.0<1;0>:f     r29.0<1;0>:f      r114.0<1>:f     
        mad (8|M0)               r44.0<1>:f    acc3.0<1;0>:f     r29.0<1;0>:f      r136.0<1>:f     
(~f0.0) goto (8|M0)                          L9048                  L9048                
L8328:
        addc (8|M0)              r3.0<1>:ud    r37.0<1;1,0>:ud   r41.1<0;1,0>:ud  {AccWrEn,Compacted,A@3}
        add3 (8|M0)              r4.0<1>:ud    acc0.0<1;0>:ud    r39.0<1;0>:ud     r41.2<0>:ud     
        mov (8|M0)               r6.0<2>:d     r3.0<1;1,0>:d                    {I@2}
        addc (8|M0)              r5.0<1>:ud    r3.0<1;1,0>:ud    0x40:ud              {AccWrEn,Compacted}
        mov (8|M0)               r6.1<2>:d     r4.0<1;1,0>:d                    {I@3}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r11.0<1>:ud   r3.0<1;1,0>:ud    0x80:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r8       r6      null:0  0x0            0x04201580           {A@3,$9} // wr:2+0, rd:2; load.ugm.d32x2.a64
        add (8|M0)               r12.1<2>:ud   r10.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r12.0<2>:d    r5.0<1;1,0>:d                   
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r15.0<1>:ud   r3.0<1;1,0>:ud    0xC0:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r16      r12     null:0  0x0            0x04201580           {A@3,$10} // wr:2+0, rd:2; load.ugm.d32x2.a64
        add (8|M0)               r18.1<2>:ud   r14.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r18.0<2>:d    r11.0<1;1,0>:d                  
        mov (8|M0)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        send.ugm (8|M0)          r20      r18     null:0  0x0            0x04201580           {A@2,$11} // wr:2+0, rd:2; load.ugm.d32x2.a64
        add (8|M0)               r24.1<2>:ud   r22.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,I@1}
        mov (8|M0)               r24.0<2>:d    r15.0<1;1,0>:d                  
        send.ugm (8|M0)          r28      r24     null:0  0x0            0x04201580           {A@1,$12} // wr:2+0, rd:2; load.ugm.d32x2.a64
        mad (8|M0)               acc0.0<1>:f   r77.0<1;0>:f      r8.0<1;0>:f       r94.0<1>:f       {Compacted,$9.dst}
        mad (8|M0)               acc1.0<1>:f   r78.0<1;0>:f      r8.0<1;0>:f       r102.0<1>:f      {Compacted}
        mad (8|M0)               acc2.0<1>:f   r79.0<1;0>:f      r8.0<1;0>:f       r110.0<1>:f      {Compacted}
        mad (8|M0)               acc3.0<1>:f   r80.0<1;0>:f      r8.0<1;0>:f       r115.0<1>:f      {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r9.0<1;0>:f       r95.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r9.0<1;0>:f       r108.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r9.0<1;0>:f       r111.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r9.0<1;0>:f       r118.0<1>:f     
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r16.0<1;0>:f      r96.0<1>:f       {$10.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r16.0<1;0>:f      r100.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r16.0<1;0>:f      r116.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r16.0<1;0>:f      r119.0<1>:f     
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r17.0<1;0>:f      r97.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r17.0<1;0>:f      r101.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r17.0<1;0>:f      r117.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r17.0<1;0>:f      r121.0<1>:f     
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r20.0<1;0>:f      r98.0<1>:f       {$11.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r20.0<1;0>:f      r103.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r20.0<1;0>:f      r112.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r20.0<1;0>:f      r122.0<1>:f     
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r21.0<1;0>:f      r99.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r21.0<1;0>:f      r106.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r21.0<1;0>:f      r120.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r21.0<1;0>:f      r123.0<1>:f     
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r28.0<1;0>:f      r104.0<1>:f      {$12.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r28.0<1;0>:f      r107.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r28.0<1;0>:f      r113.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r28.0<1;0>:f      r128.0<1>:f     
        mad (8|M0)               r77.0<1>:f    acc0.0<1;0>:f     r29.0<1;0>:f      r105.0<1>:f     
        mad (8|M0)               r78.0<1>:f    acc1.0<1;0>:f     r29.0<1;0>:f      r109.0<1>:f     
        mad (8|M0)               r79.0<1>:f    acc2.0<1;0>:f     r29.0<1;0>:f      r114.0<1>:f     
        mad (8|M0)               r80.0<1>:f    acc3.0<1;0>:f     r29.0<1;0>:f      r136.0<1>:f     
L9048:
        join (8|M0)                          L9216                                
L9064:
(W)     add (1|M0)               r41.3<1>:d    r41.3<0;1,0>:d    1:w               {Compacted}
        addc (8|M0)              r124.0<1>:ud  r37.0<1;1,0>:ud   0x100:ud              {AccWrEn,Compacted,A@3}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r41.3<0;1,0>:ud   r36.4<0;1,0>:ud  {I@2}
        add (8|M0)               r39.0<1>:ud   acc0.0<1;1,0>:ud  r39.0<1;1,0>:ud 
(~f1.1) goto (8|M0)                          L9216                  L9216                
L9128:
(W)     mov (1|M0)               r43.4<1>:d    r93.0<0;1,0>:d                  
(W)     mov (1|M0)               r43.5<1>:d    r75.0<0;1,0>:d                  
(W)     mov (1|M0)               r43.6<1>:d    r43.0<0;1,0>:d                  
(W)     mov (1|M0)               r43.7<1>:d    r42.0<0;1,0>:d                  
        mov (8|M0)               r37.0<1>:f    r124.0<1;1,0>:f                  {Compacted,I@7}
(W)     jmpi                                 L2256                                
L9216:
        join (8|M0)                          L17128                                
L9232:
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r2.0<0;1,0>:d     0:w              
(f0.0)  goto (8|M0)                          L17128                  L17128                
L9264:
(W)     mov (8|M0)               r4.0<1>:f     0.0:f                               {Compacted}
        mov (8|M0)               r4.0<1>:f     r76.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r2.1<1>:d     r33.0<0;1,0>:d    2:w               {Compacted}
        cmp (8|M0)    (eq)f1.1   null<1>:w     r36.0<1;1,0>:w    0:w              
(W)     shr (1|M0)               r2.2<1>:ud    r33.0<0;1,0>:ud   30:w              
(W)     mov (4|M0)               r5.0<1>:ud    r4.4<1;1,0>:ud                   {F@1}
(W)     addc (1|M0)              r125.0<1>:ud  r2.1<0;1,0>:ud    r1.4<0;1,0>:ud   {AccWrEn,I@4}
        sync.nop                             null                             {Compacted,$1.src}
(W)     add (4|M0)               r6.0<1>:f     r4.0<1;1,0>:f     r5.0<1;1,0>:f    {I@2}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r6.4<1>:f     r6.0<0;1,0>:f     r6.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.5<1>:f     r6.1<0;1,0>:f     r6.3<0;1,0>:f   
(W)     add3 (1|M0)              r41.4<1>:ud   r3.0<0;0>:ud      r2.2<0;0>:ud      r1.5<0>:ud       {I@1}
(W)     add (1|M0)               r126.0<1>:f   r6.4<0;1,0>:f     r6.5<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L9504                  L9504                
L9464:
(W)     mov (1|M0)               r4.0<2>:f     r125.0<0;1,0>:f                  {Compacted}
(W)     mov (1|M0)               r4.1<2>:d     r41.4<0;1,0>:d                   {I@2}
(W)     send.ugm (1|M0)          null     r4      r126:1  0x0            0x02008584           {A@1,$13} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L9504:
        join (8|M0)                          L17128                                
L9520:
(W)     mov (8|M0)               r3.0<1>:f     0.0:f                               {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r33.2<0;1,0>:ud   r1.7<0;1,0>:ud  
        cmp (8|M0)    (eq)f0.1   null<1>:w     r36.0<1;1,0>:w    0:w              
        mov (8|M0)               r3.0<1>:f     r70.0<1;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r6.0<1>:uw    0x1:uw                             
        sync.nop                             null                             {Compacted,$13.src}
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {F@1}
        sync.nop                             null                             {Compacted,$4.src}
(f1.0)  sel (8|M0)               r8.0<1>:uw    r6.0<0;1,0>:uw    0x0:uw              {I@2}
(f0.1)  sel (8|M0)               r7.0<1>:uw    r6.0<0;1,0>:uw    0x0:uw              {$3.src}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@3}
        and (8|M0)    (ne)f0.1   null<1>:uw    r7.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@1}
(W)     add (1|M0)               r2.1<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r130.0<1>:f   r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L9808                  L9808                
L9744:
(W)     addc (1|M0)              r3.0<1>:ud    r125.0<0;1,0>:ud  0x4:ud              {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r41.4<0;1,0>:ud  {I@1}
(W)     send.ugm (1|M0)          null     r6      r130:1  0x0            0x02008584           {A@1,$14} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L9808:
        join (8|M0)                          L17128                                
L9824:
(W)     mov (8|M0)               r3.0<1>:f     0.0:f                               {Compacted}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r33.4<0;1,0>:ud   r1.7<0;1,0>:ud  
        cmp (8|M0)    (eq)f0.0   null<1>:w     r36.0<1;1,0>:w    0:w              
        mov (8|M0)               r3.0<1>:f     r69.0<1;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r6.0<1>:uw    0x1:uw                              {$14.src}
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {F@1}
(f1.1)  sel (8|M0)               r8.0<1>:uw    r6.0<0;1,0>:uw    0x0:uw              {I@2}
(f0.0)  sel (8|M0)               r7.0<1>:uw    r6.0<0;1,0>:uw    0x0:uw             
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@3}
        and (8|M0)    (ne)f0.0   null<1>:uw    r7.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@1}
(W)     add (1|M0)               r2.1<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r132.0<1>:f   r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f0.0) goto (8|M0)                          L10096                  L10096                
L10032:
(W)     addc (1|M0)              r3.0<1>:ud    r125.0<0;1,0>:ud  0x8:ud              {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r41.4<0;1,0>:ud  {I@1}
(W)     send.ugm (1|M0)          null     r6      r132:1  0x0            0x02008584           {A@1,$15} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L10096:
        join (8|M0)                          L17128                                
L10112:
(W)     mov (8|M0)               r3.0<1>:f     0.0:f                               {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r33.6<0;1,0>:ud   r1.7<0;1,0>:ud  
        cmp (8|M0)    (eq)f1.1   null<1>:w     r36.0<1;1,0>:w    0:w              
        mov (8|M0)               r3.0<1>:f     r68.0<1;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r6.0<1>:uw    0x1:uw                              {$15.src}
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {F@1}
(f1.0)  sel (8|M0)               r8.0<1>:uw    r6.0<0;1,0>:uw    0x0:uw              {I@2}
(f1.1)  sel (8|M0)               r7.0<1>:uw    r6.0<0;1,0>:uw    0x0:uw             
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@3}
        and (8|M0)    (ne)f1.1   null<1>:uw    r7.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@1}
(W)     add (1|M0)               r2.1<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r134.0<1>:f   r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L10384                  L10384                
L10320:
(W)     addc (1|M0)              r3.0<1>:ud    r125.0<0;1,0>:ud  0xC:ud              {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r41.4<0;1,0>:ud  {I@1}
(W)     send.ugm (1|M0)          null     r6      r134:1  0x0            0x02008584           {A@1,$0} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L10384:
        join (8|M0)                          L17128                                
L10400:
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r2.0<0;1,0>:d     1:w              
(f1.0)  goto (8|M0)                          L17128                  L17128                
L10432:
(W)     mov (8|M0)               r5.0<1>:f     0.0:f                               {Compacted}
        mov (8|M0)               r5.0<1>:f     r67.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r2.1<1>:d     r1.7<0;1,0>:d     2:w              
        cmp (8|M0)    (eq)f1.0   null<1>:w     r36.0<1;1,0>:w    0:w              
(W)     shr (1|M0)               r4.0<1>:ud    r1.7<0;1,0>:ud    30:w              
        sync.nop                             null                             {Compacted,$0.src}
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
(W)     addc (1|M0)              r127.0<1>:ud  r125.0<0;1,0>:ud  r2.1<0;1,0>:ud   {AccWrEn,I@4}
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r7.4<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r7.5<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add3 (1|M0)              r41.5<1>:ud   r3.0<0;0>:ud      r41.4<0;0>:ud     r4.0<0>:ud       {I@1}
(W)     add (1|M0)               r138.0<1>:f   r7.4<0;1,0>:f     r7.5<0;1,0>:f    {F@1}
(~f1.0) goto (8|M0)                          L10680                  L10680                
L10640:
(W)     mov (1|M0)               r4.0<2>:f     r127.0<0;1,0>:f                  {Compacted,I@2}
(W)     mov (1|M0)               r4.1<2>:d     r41.5<0;1,0>:d                  
(W)     send.ugm (1|M0)          null     r4      r138:1  0x0            0x02008584           {A@1,$5} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L10680:
        join (8|M0)                          L17128                                
L10696:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r66.0<1;1,0>:ud                 
        sync.nop                             null                             {Compacted,$5.src}
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.1<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r140.0<1>:f   r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L10896                  L10896                
L10832:
(W)     addc (1|M0)              r3.0<1>:ud    r127.0<0;1,0>:ud  0x4:ud              {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r41.5<0;1,0>:ud  {I@1}
(W)     send.ugm (1|M0)          null     r6      r140:1  0x0            0x02008584           {A@1,$6} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L10896:
        join (8|M0)                          L17128                                
L10912:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r65.0<1;1,0>:ud                 
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.1<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r142.0<1>:f   r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f0.0) goto (8|M0)                          L11112                  L11112                
L11040:
(W)     addc (1|M0)              r3.0<1>:ud    r127.0<0;1,0>:ud  0x8:ud              {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$6.src}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r41.5<0;1,0>:ud  {I@1}
(W)     send.ugm (1|M0)          null     r6      r142:1  0x0            0x02008584           {A@1,$7} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L11112:
        join (8|M0)                          L17128                                
L11128:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r64.0<1;1,0>:ud                 
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.1<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r144.0<1>:f   r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L11336                  L11336                
L11256:
(W)     addc (1|M0)              r3.0<1>:ud    r127.0<0;1,0>:ud  0xC:ud              {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.allrd                           ($6,$7)                
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r41.5<0;1,0>:ud  {I@1}
(W)     send.ugm (1|M0)          null     r6      r144:1  0x0            0x02008584           {A@1,$8} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L11336:
        join (8|M0)                          L17128                                
L11352:
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r2.0<0;1,0>:ud    0x2:uw             
(~f1.0) goto (8|M0)                          L17128                  L17128                
L11384:
(W)     mov (8|M0)               r5.0<1>:f     0.0:f                               {Compacted}
        mov (8|M0)               r5.0<1>:f     r63.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r2.1<1>:d     r1.7<0;1,0>:d     3:w              
        cmp (8|M0)    (eq)f1.0   null<1>:w     r36.0<1;1,0>:w    0:w              
(W)     shr (1|M0)               r4.0<1>:ud    r1.7<0;1,0>:ud    29:w              
        sync.allrd                           ($6,$7,$8)                
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
(W)     addc (1|M0)              r129.0<1>:ud  r125.0<0;1,0>:ud  r2.1<0;1,0>:ud   {AccWrEn,I@4}
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r7.4<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r7.5<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add3 (1|M0)              r41.6<1>:ud   r3.0<0;0>:ud      r41.4<0;0>:ud     r4.0<0>:ud       {I@1}
(W)     add (1|M0)               r146.0<1>:f   r7.4<0;1,0>:f     r7.5<0;1,0>:f    {F@1}
(~f1.0) goto (8|M0)                          L11640                  L11640                
L11600:
(W)     mov (1|M0)               r4.0<2>:f     r129.0<0;1,0>:f                  {Compacted,I@2}
(W)     mov (1|M0)               r4.1<2>:d     r41.6<0;1,0>:d                  
(W)     send.ugm (1|M0)          null     r4      r146:1  0x0            0x02008584           {A@1,$9} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L11640:
        join (8|M0)                          L17128                                
L11656:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r62.0<1;1,0>:ud                 
        sync.nop                             null                             {Compacted,$9.src}
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.1<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r148.0<1>:f   r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L11856                  L11856                
L11792:
(W)     addc (1|M0)              r3.0<1>:ud    r129.0<0;1,0>:ud  0x4:ud              {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r41.6<0;1,0>:ud  {I@1}
(W)     send.ugm (1|M0)          null     r6      r148:1  0x0            0x02008584           {A@1,$10} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L11856:
        join (8|M0)                          L17128                                
L11872:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r61.0<1;1,0>:ud                 
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.1<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r150.0<1>:f   r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f0.0) goto (8|M0)                          L12072                  L12072                
L12000:
(W)     addc (1|M0)              r3.0<1>:ud    r129.0<0;1,0>:ud  0x8:ud              {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$10.src}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r41.6<0;1,0>:ud  {I@1}
(W)     send.ugm (1|M0)          null     r6      r150:1  0x0            0x02008584           {A@1,$11} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L12072:
        join (8|M0)                          L17128                                
L12088:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r60.0<1;1,0>:ud                 
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.1<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r152.0<1>:f   r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L12296                  L12296                
L12216:
(W)     addc (1|M0)              r3.0<1>:ud    r129.0<0;1,0>:ud  0xC:ud              {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.allrd                           ($10,$11)                
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r41.6<0;1,0>:ud  {I@1}
(W)     send.ugm (1|M0)          null     r6      r152:1  0x0            0x02008584           {A@1,$12} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L12296:
        join (8|M0)                          L17128                                
L12312:
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r2.0<0;1,0>:d     3:w              
(f1.0)  goto (8|M0)                          L17128                  L17128                
L12344:
(W)     mul (1|M0)               acc0.0<1>:ud  r1.7<0;1,0>:ud    0xC:uw             
        sync.allrd                           ($11,$12)                
(W)     mov (8|M0)               r6.0<1>:f     0.0:f                               {Compacted,$10.src}
        mov (8|M0)               r6.0<1>:f     r59.0<1;1,0>:f                   {Compacted}
(W)     mach (1|M0)              r5.0<1>:ud    r1.7<0;1,0>:ud    0xC:ud              {AccWrEn}
        cmp (8|M0)    (eq)f1.0   null<1>:w     r36.0<1;1,0>:w    0:w              
(W)     mov (4|M0)               r7.0<1>:ud    r6.4<1;1,0>:ud                   {F@1}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (4|M0)               r8.0<1>:f     r6.0<1;1,0>:f     r7.0<1;1,0>:f    {I@2}
(W)     addc (1|M0)              r131.0<1>:ud  r125.0<0;1,0>:ud  r4.0<0;1,0>:ud   {AccWrEn,I@1}
(W)     add (1|M0)               r2.1<1>:f     r8.0<0;1,0>:f     r8.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r8.1<0;1,0>:f     r8.3<0;1,0>:f   
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r154.0<1>:f   r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(W)     add3 (1|M0)              r41.7<1>:ud   r3.0<0;0>:ud      r41.4<0;0>:ud     r5.0<0>:ud       {I@1}
(~f1.0) goto (8|M0)                          L12608                  L12608                
L12568:
(W)     mov (1|M0)               r4.0<2>:f     r131.0<0;1,0>:f                  {Compacted}
(W)     mov (1|M0)               r4.1<2>:d     r41.7<0;1,0>:d                   {I@2}
(W)     send.ugm (1|M0)          null     r4      r154:1  0x0            0x02008584           {A@1,$13} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L12608:
        join (8|M0)                          L17128                                
L12624:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r58.0<1;1,0>:ud                 
        sync.nop                             null                             {Compacted,$13.src}
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.1<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r156.0<1>:f   r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L12824                  L12824                
L12760:
(W)     addc (1|M0)              r3.0<1>:ud    r131.0<0;1,0>:ud  0x4:ud              {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r41.7<0;1,0>:ud  {I@1}
(W)     send.ugm (1|M0)          null     r6      r156:1  0x0            0x02008584           {A@1,$14} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L12824:
        join (8|M0)                          L17128                                
L12840:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r57.0<1;1,0>:ud                 
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.1<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r158.0<1>:f   r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f0.0) goto (8|M0)                          L13040                  L13040                
L12968:
(W)     addc (1|M0)              r3.0<1>:ud    r131.0<0;1,0>:ud  0x8:ud              {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$14.src}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r41.7<0;1,0>:ud  {I@1}
(W)     send.ugm (1|M0)          null     r6      r158:1  0x0            0x02008584           {A@1,$15} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L13040:
        join (8|M0)                          L17128                                
L13056:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r56.0<1;1,0>:ud                 
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.1<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r160.0<1>:f   r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L13264                  L13264                
L13184:
(W)     addc (1|M0)              r3.0<1>:ud    r131.0<0;1,0>:ud  0xC:ud              {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.allrd                           ($14,$15)                
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r41.7<0;1,0>:ud  {I@1}
(W)     send.ugm (1|M0)          null     r6      r160:1  0x0            0x02008584           {A@1,$0} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L13264:
        join (8|M0)                          L17128                                
L13280:
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r2.0<0;1,0>:ud    0x4:uw             
(~f1.0) goto (8|M0)                          L17128                  L17128                
L13312:
(W)     mov (8|M0)               r5.0<1>:f     0.0:f                               {Compacted}
        mov (8|M0)               r5.0<1>:f     r55.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r2.1<1>:d     r1.7<0;1,0>:d     4:w              
        cmp (8|M0)    (eq)f1.0   null<1>:w     r36.0<1;1,0>:w    0:w              
(W)     shr (1|M0)               r4.0<1>:ud    r1.7<0;1,0>:ud    28:w              
        sync.allrd                           ($0,$14,$15)                
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
(W)     addc (1|M0)              r133.0<1>:ud  r125.0<0;1,0>:ud  r2.1<0;1,0>:ud   {AccWrEn,I@4}
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r7.4<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r7.5<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add3 (1|M0)              r42.1<1>:ud   r3.0<0;0>:ud      r41.4<0;0>:ud     r4.0<0>:ud       {I@1}
(W)     add (1|M0)               r162.0<1>:f   r7.4<0;1,0>:f     r7.5<0;1,0>:f    {F@1}
(~f1.0) goto (8|M0)                          L13568                  L13568                
L13528:
(W)     mov (1|M0)               r4.0<2>:f     r133.0<0;1,0>:f                  {Compacted,I@2}
(W)     mov (1|M0)               r4.1<2>:d     r42.1<0;1,0>:d                  
(W)     send.ugm (1|M0)          null     r4      r162:1  0x0            0x02008584           {A@1,$5} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L13568:
        join (8|M0)                          L17128                                
L13584:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r54.0<1;1,0>:ud                 
        sync.nop                             null                             {Compacted,$5.src}
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.1<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r164.0<1>:f   r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L13784                  L13784                
L13720:
(W)     addc (1|M0)              r3.0<1>:ud    r133.0<0;1,0>:ud  0x4:ud              {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r42.1<0;1,0>:ud  {I@1}
(W)     send.ugm (1|M0)          null     r6      r164:1  0x0            0x02008584           {A@1,$6} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L13784:
        join (8|M0)                          L17128                                
L13800:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r53.0<1;1,0>:ud                 
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.1<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r166.0<1>:f   r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f0.0) goto (8|M0)                          L14000                  L14000                
L13928:
(W)     addc (1|M0)              r3.0<1>:ud    r133.0<0;1,0>:ud  0x8:ud              {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$6.src}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r42.1<0;1,0>:ud  {I@1}
(W)     send.ugm (1|M0)          null     r6      r166:1  0x0            0x02008584           {A@1,$7} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L14000:
        join (8|M0)                          L17128                                
L14016:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r52.0<1;1,0>:ud                 
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.1<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r168.0<1>:f   r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L14224                  L14224                
L14144:
(W)     addc (1|M0)              r3.0<1>:ud    r133.0<0;1,0>:ud  0xC:ud              {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.allrd                           ($6,$7)                
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r42.1<0;1,0>:ud  {I@1}
(W)     send.ugm (1|M0)          null     r6      r168:1  0x0            0x02008584           {A@1,$8} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L14224:
        join (8|M0)                          L17128                                
L14240:
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r2.0<0;1,0>:d     5:w              
(f1.0)  goto (8|M0)                          L17128                  L17128                
L14272:
(W)     mul (1|M0)               acc0.0<1>:ud  r1.7<0;1,0>:ud    0x14:uw             
        sync.allrd                           ($7,$8)                
(W)     mov (8|M0)               r6.0<1>:f     0.0:f                               {Compacted,$6.src}
        mov (8|M0)               r6.0<1>:f     r51.0<1;1,0>:f                   {Compacted}
(W)     mach (1|M0)              r5.0<1>:ud    r1.7<0;1,0>:ud    0x14:ud              {AccWrEn}
        cmp (8|M0)    (eq)f1.0   null<1>:w     r36.0<1;1,0>:w    0:w              
(W)     mov (4|M0)               r7.0<1>:ud    r6.4<1;1,0>:ud                   {F@1}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (4|M0)               r8.0<1>:f     r6.0<1;1,0>:f     r7.0<1;1,0>:f    {I@2}
(W)     addc (1|M0)              r135.0<1>:ud  r125.0<0;1,0>:ud  r4.0<0;1,0>:ud   {AccWrEn,I@1}
(W)     add (1|M0)               r2.1<1>:f     r8.0<0;1,0>:f     r8.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r8.1<0;1,0>:f     r8.3<0;1,0>:f   
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r170.0<1>:f   r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(W)     add3 (1|M0)              r42.2<1>:ud   r3.0<0;0>:ud      r41.4<0;0>:ud     r5.0<0>:ud       {I@1}
(~f1.0) goto (8|M0)                          L14536                  L14536                
L14496:
(W)     mov (1|M0)               r4.0<2>:f     r135.0<0;1,0>:f                  {Compacted}
(W)     mov (1|M0)               r4.1<2>:d     r42.2<0;1,0>:d                   {I@2}
(W)     send.ugm (1|M0)          null     r4      r170:1  0x0            0x02008584           {A@1,$9} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L14536:
        join (8|M0)                          L17128                                
L14552:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r50.0<1;1,0>:ud                 
        sync.nop                             null                             {Compacted,$9.src}
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.1<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r172.0<1>:f   r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L14752                  L14752                
L14688:
(W)     addc (1|M0)              r3.0<1>:ud    r135.0<0;1,0>:ud  0x4:ud              {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r42.2<0;1,0>:ud  {I@1}
(W)     send.ugm (1|M0)          null     r6      r172:1  0x0            0x02008584           {A@1,$10} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L14752:
        join (8|M0)                          L17128                                
L14768:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r49.0<1;1,0>:ud                 
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.1<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r174.0<1>:f   r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f0.0) goto (8|M0)                          L14968                  L14968                
L14896:
(W)     addc (1|M0)              r3.0<1>:ud    r135.0<0;1,0>:ud  0x8:ud              {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$10.src}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r42.2<0;1,0>:ud  {I@1}
(W)     send.ugm (1|M0)          null     r6      r174:1  0x0            0x02008584           {A@1,$11} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L14968:
        join (8|M0)                          L17128                                
L14984:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r48.0<1;1,0>:ud                 
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.1<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r176.0<1>:f   r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L15192                  L15192                
L15112:
(W)     addc (1|M0)              r3.0<1>:ud    r135.0<0;1,0>:ud  0xC:ud              {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.allrd                           ($10,$11)                
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r42.2<0;1,0>:ud  {I@1}
(W)     send.ugm (1|M0)          null     r6      r176:1  0x0            0x02008584           {A@1,$12} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L15192:
        join (8|M0)                          L17128                                
L15208:
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r2.0<0;1,0>:ud    0x6:uw             
(~f1.0) goto (8|M0)                          L17128                  L17128                
L15240:
(W)     mul (1|M0)               acc0.0<1>:ud  r1.7<0;1,0>:ud    0x18:uw             
        sync.allrd                           ($11,$12)                
(W)     mov (8|M0)               r6.0<1>:f     0.0:f                               {Compacted,$10.src}
        mov (8|M0)               r6.0<1>:f     r47.0<1;1,0>:f                   {Compacted}
(W)     mach (1|M0)              r5.0<1>:ud    r1.7<0;1,0>:ud    0x18:ud              {AccWrEn}
        cmp (8|M0)    (eq)f1.0   null<1>:w     r36.0<1;1,0>:w    0:w              
(W)     mov (4|M0)               r7.0<1>:ud    r6.4<1;1,0>:ud                   {F@1}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (4|M0)               r8.0<1>:f     r6.0<1;1,0>:f     r7.0<1;1,0>:f    {I@2}
(W)     addc (1|M0)              r137.0<1>:ud  r125.0<0;1,0>:ud  r4.0<0;1,0>:ud   {AccWrEn,I@1}
(W)     add (1|M0)               r2.1<1>:f     r8.0<0;1,0>:f     r8.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r8.1<0;1,0>:f     r8.3<0;1,0>:f   
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r178.0<1>:f   r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(W)     add3 (1|M0)              r42.3<1>:ud   r3.0<0;0>:ud      r41.4<0;0>:ud     r5.0<0>:ud       {I@1}
(~f1.0) goto (8|M0)                          L15504                  L15504                
L15464:
(W)     mov (1|M0)               r4.0<2>:f     r137.0<0;1,0>:f                  {Compacted}
(W)     mov (1|M0)               r4.1<2>:d     r42.3<0;1,0>:d                   {I@2}
(W)     send.ugm (1|M0)          null     r4      r178:1  0x0            0x02008584           {A@1,$13} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L15504:
        join (8|M0)                          L17128                                
L15520:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r46.0<1;1,0>:ud                 
        sync.nop                             null                             {Compacted,$13.src}
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.1<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r180.0<1>:f   r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L15720                  L15720                
L15656:
(W)     addc (1|M0)              r3.0<1>:ud    r137.0<0;1,0>:ud  0x4:ud              {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r42.3<0;1,0>:ud  {I@1}
(W)     send.ugm (1|M0)          null     r6      r180:1  0x0            0x02008584           {A@1,$14} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L15720:
        join (8|M0)                          L17128                                
L15736:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r45.0<1;1,0>:ud                 
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.1<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r182.0<1>:f   r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f0.0) goto (8|M0)                          L15936                  L15936                
L15864:
(W)     addc (1|M0)              r3.0<1>:ud    r137.0<0;1,0>:ud  0x8:ud              {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$14.src}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r42.3<0;1,0>:ud  {I@1}
(W)     send.ugm (1|M0)          null     r6      r182:1  0x0            0x02008584           {A@1,$15} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L15936:
        join (8|M0)                          L17128                                
L15952:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r44.0<1;1,0>:ud                 
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.1<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r184.0<1>:f   r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L16160                  L16160                
L16080:
(W)     addc (1|M0)              r3.0<1>:ud    r137.0<0;1,0>:ud  0xC:ud              {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.allrd                           ($14,$15)                
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r42.3<0;1,0>:ud  {I@1}
(W)     send.ugm (1|M0)          null     r6      r184:1  0x0            0x02008584           {A@1,$0} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L16160:
        join (8|M0)                          L17128                                
L16176:
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r2.0<0;1,0>:d     7:w              
(f1.0)  goto (8|M0)                          L17128                  L17128                
L16208:
(W)     mul (1|M0)               acc0.0<1>:ud  r1.7<0;1,0>:ud    0x1C:uw             
        sync.allrd                           ($0,$15)                
(W)     mov (8|M0)               r6.0<1>:f     0.0:f                               {Compacted,$14.src}
        mov (8|M0)               r6.0<1>:f     r77.0<1;1,0>:f                   {Compacted}
(W)     mach (1|M0)              r5.0<1>:ud    r1.7<0;1,0>:ud    0x1C:ud              {AccWrEn}
        cmp (8|M0)    (eq)f1.0   null<1>:w     r36.0<1;1,0>:w    0:w              
(W)     mov (4|M0)               r7.0<1>:ud    r6.4<1;1,0>:ud                   {F@1}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (4|M0)               r8.0<1>:f     r6.0<1;1,0>:f     r7.0<1;1,0>:f    {I@2}
(W)     addc (1|M0)              r139.0<1>:ud  r125.0<0;1,0>:ud  r4.0<0;1,0>:ud   {AccWrEn,I@1}
(W)     add (1|M0)               r2.1<1>:f     r8.0<0;1,0>:f     r8.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r8.1<0;1,0>:f     r8.3<0;1,0>:f   
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r186.0<1>:f   r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(W)     add3 (1|M0)              r42.4<1>:ud   r3.0<0;0>:ud      r41.4<0;0>:ud     r5.0<0>:ud       {I@1}
(~f1.0) goto (8|M0)                          L16472                  L16472                
L16432:
(W)     mov (1|M0)               r4.0<2>:f     r139.0<0;1,0>:f                  {Compacted}
(W)     mov (1|M0)               r4.1<2>:d     r42.4<0;1,0>:d                   {I@2}
(W)     send.ugm (1|M0)          null     r4      r186:1  0x0            0x02008584           {A@1,$5} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L16472:
        join (8|M0)                          L17128                                
L16488:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r78.0<1;1,0>:ud                 
        sync.nop                             null                             {Compacted,$5.src}
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.1<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r188.0<1>:f   r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L16688                  L16688                
L16624:
(W)     addc (1|M0)              r3.0<1>:ud    r139.0<0;1,0>:ud  0x4:ud              {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r42.4<0;1,0>:ud  {I@1}
(W)     send.ugm (1|M0)          null     r6      r188:1  0x0            0x02008584           {A@1,$6} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L16688:
        join (8|M0)                          L17128                                
L16704:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r79.0<1;1,0>:ud                 
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.1<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r190.0<1>:f   r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f0.0) goto (8|M0)                          L16904                  L16904                
L16832:
(W)     addc (1|M0)              r3.0<1>:ud    r139.0<0;1,0>:ud  0x8:ud              {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$6.src}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r42.4<0;1,0>:ud  {I@1}
(W)     send.ugm (1|M0)          null     r6      r190:1  0x0            0x02008584           {A@1,$7} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L16904:
        join (8|M0)                          L17128                                
L16920:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r80.0<1;1,0>:ud                 
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.1<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r192.0<1>:f   r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L17128                  L17128                
L17048:
(W)     addc (1|M0)              r3.0<1>:ud    r139.0<0;1,0>:ud  0xC:ud              {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.allrd                           ($6,$7)                
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r42.4<0;1,0>:ud  {I@1}
(W)     send.ugm (1|M0)          null     r6      r192:1  0x0            0x02008584           {A@1,$8} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L17128:
        join (8|M0)                          L17144                                
L17144:
(W)     mov (8|M0)               r255.0<1>:f   r32.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r255    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L17168:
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
        illegal                
