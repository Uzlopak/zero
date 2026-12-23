// grf256 as ocloc compiled it (-cl-intel-256-GRF-per-thread): the shipped SIMD16 kernel, 256 GRF, not hand-edited.
L0:
(W)     mov (8|M0)               r255.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r255.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r255.2<1>:ud  r255.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r255    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r29.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     shl (1|M0)               r32.1<1>:d    r29.6<0;1,0>:d    3:w               {A@1}
(W)     shl (1|M0)               r2.1<1>:d     r29.1<0;1,0>:d    4:w               {Compacted,$0.dst}
(W)     shl (1|M0)               r2.2<1>:d     r29.8<0;1,0>:ub   1:w              
(W)     cmp (16|M0)   (lt)f1.0   null<1>:d     r32.1<0;1,0>:ud   r1.6<0;1,0>:ud   {I@3}
(W)     add (1|M0)               r32.0<1>:d    r2.1<0;1,0>:d     r2.2<0;1,0>:d    {I@2}
(W&f1.0) cmp (16|M0)  (lt)f1.0   null<1>:d     r32.0<0;1,0>:ud   r2.0<0;1,0>:ud   {I@1}
(~f1.0) goto (16|M0)                         L8920                  L8920                
L200:
(W)     add (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     -1:w               {Compacted}
(W)     or (1|M0)                r32.3<1>:d    r32.0<0;1,0>:d    1:w               {Compacted}
(W)     add (1|M0)               r32.5<1>:d    r1.6<0;1,0>:d     -r32.1<0;1,0>:d 
(W)     cmp (16|M0)   (eq)f0.0   null<1>:d     r1.7<0;1,0>:d     0:w               {Compacted}
(W)     sel (1|M0)    (lt)f0.0   r2.2<1>:ud    r32.0<0;1,0>:ud   r2.1<0;1,0>:ud   {I@4}
(W)     sel (1|M0)    (lt)f0.0   r8.0<1>:ud    r32.3<0;1,0>:ud   r2.1<0;1,0>:ud   {I@4}
(W)     sel (1|M0)    (lt)f0.0   r2.1<1>:ud    r32.5<0;1,0>:ud   0x8:uw              {I@4}
(W)     mov (8|M0)               r33.0<1>:w    0x76543210:v                              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.2<0;1,0>:ud    r1.14<0;1,0>:uw  {I@4}
(W)     mach (1|M0)              r4.0<1>:ud    r2.2<0;1,0>:ud    r1.7<0;1,0>:ud   {AccWrEn}
(W)     add (8|M0)               r33.8<1>:w    r33.0<1;1,0>:w    8:w               {I@3}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     1:w               {Compacted,I@3}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     1:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    31:w              
(W)     addc (1|M0)              r36.0<1>:ud   r5.0<0;1,0>:ud    r1.2<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r8.0<0;1,0>:ud    r1.14<0;1,0>:uw 
(W)     mach (1|M0)              r10.0<1>:ud   r8.0<0;1,0>:ud    r1.7<0;1,0>:ud   {AccWrEn}
(W)     add3 (1|M0)              r32.2<1>:ud   r7.0<0;0>:ud      r6.0<0;0>:ud      r1.3<0>:ud       {I@3}
(W)     add (1|M0)               r6.0<1>:d     r2.1<0;1,0>:d     -1:w               {Compacted}
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r3.0<1>:d     r10.0<0;1,0>:d    1:w               {Compacted,I@4}
(W)     shl (1|M0)               r11.0<1>:d    r9.0<0;1,0>:d     1:w               {Compacted,I@2}
(W)     shr (1|M0)               r11.1<1>:ud   r9.0<0;1,0>:ud    31:w              
(W)     addc (1|M0)              r4.0<1>:ud    r11.0<0;1,0>:ud   r1.2<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r14.0<1>:d    r3.0<0;1,0>:d     r11.1<0;1,0>:d   {Compacted,I@2}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r32.1<0;1,0>:ud   r1.14<0;1,0>:uw 
(W)     mov (1|M0)               r101.1<1>:ud  r4.0<0;1,0>:ud                   {I@4}
(W)     mach (1|M0)              r8.0<1>:ud    r32.1<0;1,0>:ud   r1.7<0;1,0>:ud   {AccWrEn}
(W)     add3 (1|M0)              r32.4<1>:ud   r5.0<0;0>:ud      r14.0<0;0>:ud     r1.3<0>:ud       {I@4}
(W)     cmp (1|M0)    (ne)f0.1   r5.0<1>:d     r6.0<0;1,0>:d     0:w              
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r3.1<1>:d     r8.0<0;1,0>:d     2:w               {Compacted,I@4}
(W)     shl (1|M0)               r6.1<1>:d     r7.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     mov (1|M0)               r2.1<1>:d     -r5.0<0;1,0>:d                  
(W)     shr (1|M0)               r3.0<1>:ud    r7.0<0;1,0>:ud    30:w              
(W)     sel (1|M0)    (lt)f0.0   r5.0<1>:ud    r6.0<0;1,0>:ud    0x2:uw             
(W)     addc (1|M0)              r101.0<1>:ud  r6.1<0;1,0>:ud    r1.0<0;1,0>:ud   {AccWrEn,I@4}
(W)     or (1|M0)                r9.0<1>:d     r2.1<0;1,0>:d     r32.1<0;1,0>:d   {I@4}
(W)     or (1|M0)                r6.2<1>:d     r3.1<0;1,0>:d     r3.0<0;1,0>:d    {I@4}
(W)     or (1|M0)                r2.1<1>:d     r32.1<0;1,0>:d    r5.0<0;1,0>:d    {Compacted,I@4}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r9.0<0;1,0>:ud    r1.14<0;1,0>:uw  {I@4}
(W)     mach (1|M0)              r11.0<1>:ud   r9.0<0;1,0>:ud    r1.7<0;1,0>:ud   {AccWrEn}
(W)     add3 (1|M0)              r32.6<1>:ud   r4.0<0;0>:ud      r6.2<0;0>:ud      r1.1<0>:ud       {I@3}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r3.0<1>:d     r11.0<0;1,0>:d    2:w               {Compacted,I@3}
(W)     shl (1|M0)               r12.0<1>:d    r10.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r7.0<1>:ud    r10.0<0;1,0>:ud   30:w              
(W)     addc (1|M0)              r37.0<1>:ud   r12.0<0;1,0>:ud   r1.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r14.0<1>:d    r3.0<0;1,0>:d     r7.0<0;1,0>:d    {Compacted,I@2}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.1<0;1,0>:ud    r1.14<0;1,0>:uw 
(W)     mach (1|M0)              r9.0<1>:ud    r2.1<0;1,0>:ud    r1.7<0;1,0>:ud   {AccWrEn}
(W)     add3 (1|M0)              r32.7<1>:ud   r4.0<0;0>:ud      r14.0<0;0>:ud     r1.1<0>:ud       {I@3}
(W)     sel (1|M0)    (lt)f0.0   r4.0<1>:ud    r6.0<0;1,0>:ud    0x3:uw             
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r6.3<1>:d     r9.0<0;1,0>:d     2:w               {Compacted,I@4}
(W)     or (1|M0)                r5.0<1>:d     r32.1<0;1,0>:d    r4.0<0;1,0>:d    {Compacted,I@3}
(W)     shl (1|M0)               r6.1<1>:d     r8.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shr (1|M0)               r6.2<1>:ud    r8.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r40.0<1>:ud   r6.1<0;1,0>:ud    r1.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r3.0<1>:d     r6.3<0;1,0>:d     r6.2<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r5.0<0;1,0>:ud    r1.14<0;1,0>:uw 
(W)     mach (1|M0)              r11.0<1>:ud   r5.0<0;1,0>:ud    r1.7<0;1,0>:ud   {AccWrEn}
(W)     add3 (1|M0)              r36.1<1>:ud   r7.0<0;0>:ud      r3.0<0;0>:ud      r1.1<0>:ud       {I@3}
(W)     sel (1|M0)    (lt)f0.0   r3.0<1>:ud    r6.0<0;1,0>:ud    0x4:uw             
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r2.3<1>:d     r11.0<0;1,0>:d    2:w               {Compacted,I@4}
(W)     or (1|M0)                r4.0<1>:d     r32.1<0;1,0>:d    r3.0<0;1,0>:d    {Compacted,I@3}
(W)     shl (1|M0)               r2.1<1>:d     r10.0<0;1,0>:d    2:w               {Compacted,I@3}
(W)     shr (1|M0)               r2.2<1>:ud    r10.0<0;1,0>:ud   30:w              
(W)     addc (1|M0)              r41.0<1>:ud   r2.1<0;1,0>:ud    r1.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     sel (1|M0)    (lt)f0.0   r2.1<1>:ud    r6.0<0;1,0>:ud    0x5:uw             
(W)     or (1|M0)                r14.0<1>:d    r2.3<0;1,0>:d     r2.2<0;1,0>:d    {I@3}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r4.0<0;1,0>:ud    r1.14<0;1,0>:uw 
(W)     or (1|M0)                r3.0<1>:d     r32.1<0;1,0>:d    r2.1<0;1,0>:d    {I@4}
(W)     mach (1|M0)              r13.0<1>:ud   r4.0<0;1,0>:ud    r1.7<0;1,0>:ud   {AccWrEn}
(W)     add3 (1|M0)              r36.2<1>:ud   r8.0<0;0>:ud      r14.0<0;0>:ud     r1.1<0>:ud       {I@4}
(W)     mov (1|M0)               r12.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r13.0<0;1,0>:d    2:w               {Compacted,I@3}
(W)     shl (1|M0)               r5.0<1>:d     r12.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r12.0<0;1,0>:ud   30:w              
(W)     addc (1|M0)              r44.0<1>:ud   r5.0<0;1,0>:ud    r1.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.1<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r3.0<0;1,0>:ud    r1.14<0;1,0>:uw 
(W)     mach (1|M0)              r9.0<1>:ud    r3.0<0;1,0>:ud    r1.7<0;1,0>:ud   {AccWrEn}
(W)     add3 (1|M0)              r36.3<1>:ud   r7.0<0;0>:ud      r6.1<0;0>:ud      r1.1<0>:ud       {I@3}
(W)     sel (1|M0)    (lt)f0.0   r6.1<1>:ud    r6.0<0;1,0>:ud    0x6:uw             
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r4.2<1>:d     r9.0<0;1,0>:d     2:w               {Compacted,I@4}
(W)     or (1|M0)                r2.1<1>:d     r32.1<0;1,0>:d    r6.1<0;1,0>:d    {I@3}
(W)     shl (1|M0)               r4.0<1>:d     r8.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shr (1|M0)               r4.1<1>:ud    r8.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r45.0<1>:ud   r4.0<0;1,0>:ud    r1.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r10.0<1>:d    r4.2<0;1,0>:d     r4.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.1<0;1,0>:ud    r1.14<0;1,0>:uw 
(W)     mach (1|M0)              r12.0<1>:ud   r2.1<0;1,0>:ud    r1.7<0;1,0>:ud   {AccWrEn}
(W)     add3 (1|M0)              r36.4<1>:ud   r5.0<0;0>:ud      r10.0<0;0>:ud     r1.1<0>:ud       {I@3}
(W)     sel (1|M0)    (lt)f0.0   r5.0<1>:ud    r6.0<0;1,0>:ud    0x7:uw             
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r3.2<1>:d     r12.0<0;1,0>:d    2:w               {Compacted,I@4}
(W)     or (1|M0)                r8.0<1>:d     r32.1<0;1,0>:d    r5.0<0;1,0>:d    {Compacted,I@3}
(W)     shl (1|M0)               r3.0<1>:d     r11.0<0;1,0>:d    2:w               {Compacted,I@3}
(W)     shr (1|M0)               r3.1<1>:ud    r11.0<0;1,0>:ud   30:w              
(W)     addc (1|M0)              r48.0<1>:ud   r3.0<0;1,0>:ud    r1.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r7.0<1>:d     r3.2<0;1,0>:d     r3.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r8.0<0;1,0>:ud    r1.14<0;1,0>:uw 
(W)     mach (1|M0)              r10.0<1>:ud   r8.0<0;1,0>:ud    r1.7<0;1,0>:ud   {AccWrEn}
(W)     add3 (1|M0)              r36.5<1>:ud   r4.0<0;0>:ud      r7.0<0;0>:ud      r1.1<0>:ud       {I@3}
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r2.3<1>:d     r10.0<0;1,0>:d    2:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.1<1>:d     r9.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.2<1>:ud    r9.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r49.0<1>:ud   r2.1<0;1,0>:ud    r1.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r11.0<1>:d    r2.3<0;1,0>:d     r2.2<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r36.6<1>:ud   r3.0<0;0>:ud      r11.0<0;0>:ud     r1.1<0>:ud       {I@1}
(~f0.0) goto (16|M0)                         L2040                  L2040                
L1832:
        mov (16|M0)              r50.0<1>:ud   0x0:ud                             
        mov (16|M0)              r52.0<1>:ud   0x0:ud                             
        mov (16|M0)              r54.0<1>:ud   0x0:ud                             
        mov (16|M0)              r56.0<1>:ud   0x0:ud                             
        mov (16|M0)              r58.0<1>:ud   0x0:ud                             
        mov (16|M0)              r60.0<1>:ud   0x0:ud                             
        mov (16|M0)              r62.0<1>:ud   0x0:ud                             
        mov (16|M0)              r64.0<1>:ud   0x0:ud                             
        mov (16|M0)              r66.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r68.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r72.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r70.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r74.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r76.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r78.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r84.0<1>:f    0.0:f                               {Compacted}
        goto (16|M0)                         L2040                  L3840                
L2040:
        join (16|M0)                         L3840                                
L2056:
        mov (16|M0)              r50.0<1>:ud   0x0:ud                             
        mov (16|M0)              r66.0<1>:ud   0x0:ud                              {F@7}
        mov (16|M0)              r52.0<1>:ud   0x0:ud                             
        mov (16|M0)              r68.0<1>:ud   0x0:ud                              {F@7}
        mov (16|M0)              r54.0<1>:ud   0x0:ud                             
        mov (16|M0)              r72.0<1>:ud   0x0:ud                              {F@6}
        mov (16|M0)              r56.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r70.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r58.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r74.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r60.0<1>:f    0.0:f                               {Compacted,I@7}
        mov (16|M0)              r76.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r62.0<1>:f    0.0:f                               {Compacted,I@7}
        mov (16|M0)              r78.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r64.0<1>:f    0.0:f                               {Compacted,I@7}
        mov (16|M0)              r84.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r44.4<1>:d    r49.0<0;1,0>:d                  
(W)     mov (1|M0)               r44.5<1>:d    r48.0<0;1,0>:d                  
(W)     mov (1|M0)               r44.6<1>:d    r45.0<0;1,0>:d                  
(W)     mov (1|M0)               r44.7<1>:d    r44.0<0;1,0>:d                  
(W)     mov (1|M0)               r45.4<1>:d    r41.0<0;1,0>:d                  
(W)     mov (1|M0)               r45.5<1>:d    r40.0<0;1,0>:d                  
(W)     mov (1|M0)               r36.7<1>:d    r37.0<0;1,0>:d                  
(W)     mov (2|M0)               r41.4<1>:d    r101.0<1;1,0>:d                 
(W)     mov (1|M0)               r37.1<1>:d    r36.0<0;1,0>:d                  
(W)     mov (1|M0)               r37.2<1>:d    0:w                              
L2392:
(W)     mov (1|M0)               r2.2<2>:d     r37.1<0;1,0>:d                   {I@2}
(W)     mov (1|M0)               r2.3<2>:d     r32.2<0;1,0>:d                  
(W)     mov (1|M0)               r2.4<2>:d     r41.5<0;1,0>:d                  
(W)     mov (1|M0)               r2.5<2>:d     r32.4<0;1,0>:d                  
(W)     mov (1|M0)               r7.0<2>:d     r41.4<0;1,0>:d                  
(W)     mov (1|M0)               r7.1<2>:d     r32.6<0;1,0>:d                  
(W)     mov (2|M0)               r3.0<1>:ud    r2.2<1;1,0>:ud                   {I@5}
(W)     mov (1|M0)               r7.2<2>:d     r36.7<0;1,0>:d                  
(W)     mov (2|M0)               r4.0<1>:ud    r2.4<1;1,0>:ud                   {I@5}
(W)     mov (1|M0)               r7.3<2>:d     r32.7<0;1,0>:d                  
(W)     mov (1|M0)               r7.4<2>:d     r45.5<0;1,0>:d                  
(W)     send.ugm (1|M0)          r5       r3      null:0  0x0            0x0210C580           {A@5,$1} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     mov (1|M0)               r7.5<2>:d     r36.1<0;1,0>:d                  
(W)     send.ugm (1|M0)          r6       r4      null:0  0x0            0x0210C580           {A@4,$2} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     mov (1|M0)               r7.6<2>:d     r45.4<0;1,0>:d                  
(W)     mov (1|M0)               r7.7<2>:d     r36.2<0;1,0>:d                  
(W)     mov (1|M0)               r8.0<2>:d     r44.7<0;1,0>:d                  
(W)     mov (1|M0)               r8.1<2>:d     r36.3<0;1,0>:d                  
(W)     mov (1|M0)               r2.6<2>:d     r44.4<0;1,0>:d                  
(W)     mov (1|M0)               r2.7<2>:d     r36.6<0;1,0>:d                  
(W)     mov (1|M0)               r2.2<2>:d     r44.6<0;1,0>:d                  
(W)     mov (1|M0)               r2.3<2>:d     r36.4<0;1,0>:d                  
(W)     mov (1|M0)               r2.4<2>:d     r44.5<0;1,0>:d                  
(W)     mov (1|M0)               r2.5<2>:f     r36.5<0;1,0>:f                  
(W)     mov (2|M0)               r3.0<1>:f     r7.0<1;1,0>:f                    {Compacted,$1.src}
(W)     mov (2|M0)               r4.0<1>:ud    r7.2<1;1,0>:ud                   {$2.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.4<1;1,0>:ud                   {I@7}
(W)     mov (2|M0)               r10.0<1>:ud   r7.6<1;1,0>:ud                   {I@7}
(W)     mov (2|M0)               r11.0<1>:f    r8.0<1;1,0>:f                    {Compacted,A@7}
(W)     mov (2|M0)               r14.0<1>:ud   r2.6<1;1,0>:ud                   {I@7}
(W)     mov (2|M0)               r12.0<1>:ud   r2.2<1;1,0>:ud                   {I@6}
(W)     mov (2|M0)               r13.0<1>:ud   r2.4<1;1,0>:ud                   {A@3}
        sync.nop                             null                             {Compacted,F@2}
(W)     send.ugm (1|M0)          r18      r3      null:0  0x0            0x0220D580           {$3} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     send.ugm (1|M0)          r22      r4      null:0  0x0            0x0220D580           {A@6,$4} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     send.ugm (1|M0)          r26      r9      null:0  0x0            0x0220D580           {A@5,$5} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     send.ugm (1|M0)          r30      r10     null:0  0x0            0x0220D580           {A@4,$6} // wr:1+0, rd:2; load.ugm.d32x16t.a64
        sync.nop                             null                             {Compacted,F@1}
(W)     send.ugm (1|M0)          r34      r11     null:0  0x0            0x0220D580           {$7} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     send.ugm (1|M0)          r46      r14     null:0  0x0            0x0220D580           {A@3,$8} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     send.ugm (1|M0)          r38      r12     null:0  0x0            0x0220D580           {A@2,$9} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     send.ugm (1|M0)          r42      r13     null:0  0x0            0x0220D580           {A@1,$10} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     addc (1|M0)              r80.0<1>:ud   r37.1<0;1,0>:ud   0x20:ud              {AccWrEn}
(W)     add (1|M0)               r37.2<1>:d    r37.2<0;1,0>:d    16:w              
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r81.0<1>:ud   r41.5<0;1,0>:ud   0x20:ud              {AccWrEn}
(W)     cmp (16|M0)   (lt)f0.1   null<1>:d     r37.2<0;1,0>:ud   r1.7<0;1,0>:ud   {I@3}
(W)     add (1|M0)               r32.2<1>:ud   r7.0<0;1,0>:ud    r32.2<0;1,0>:ud  {I@3}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r82.0<1>:ud   r41.4<0;1,0>:ud   0x40:ud              {AccWrEn}
(W)     add (1|M0)               r32.4<1>:ud   r8.0<0;1,0>:ud    r32.4<0;1,0>:ud  {I@2}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$3.src}
(W)     addc (1|M0)              r83.0<1>:ud   r36.7<0;1,0>:ud   0x40:ud              {AccWrEn}
(W)     add (1|M0)               r32.6<1>:ud   r3.0<0;1,0>:ud    r32.6<0;1,0>:ud  {I@2}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$4.src}
(W)     addc (1|M0)              r9.0<1>:ud    r45.5<0;1,0>:ud   0x40:ud              {AccWrEn,$5.src}
(W)     add (1|M0)               r32.7<1>:ud   r4.0<0;1,0>:ud    r32.7<0;1,0>:ud  {I@2}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted,$6.src}
(W)     addc (1|M0)              r105.0<1>:ud  r45.4<0;1,0>:ud   0x40:ud              {AccWrEn}
(W)     mov (1|M0)               r105.1<1>:ud  r9.0<0;1,0>:ud                   {I@4}
(W)     add (1|M0)               r36.1<1>:ud   r10.0<0;1,0>:ud   r36.1<0;1,0>:ud  {I@3}
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted,$7.src}
(W)     addc (1|M0)              r12.0<1>:ud   r44.7<0;1,0>:ud   0x40:ud              {AccWrEn,$9.src}
(W)     add (1|M0)               r36.2<1>:ud   r11.0<0;1,0>:ud   r36.2<0;1,0>:ud  {I@2}
(W)     mov (1|M0)               r13.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted,$10.src}
(W)     addc (1|M0)              r14.0<1>:ud   r44.6<0;1,0>:ud   0x40:ud              {AccWrEn,$8.src}
(W)     mov (1|M0)               r103.3<1>:ud  r12.0<0;1,0>:ud                  {I@4}
(W)     add (1|M0)               r36.3<1>:ud   r13.0<0;1,0>:ud   r36.3<0;1,0>:ud  {I@3}
(W)     mov (1|M0)               r15.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r16.0<1>:ud   r44.5<0;1,0>:ud   0x40:ud              {AccWrEn}
(W)     mov (1|M0)               r103.2<1>:ud  r14.0<0;1,0>:ud                  {I@5}
(W)     add (1|M0)               r36.4<1>:ud   r15.0<0;1,0>:ud   r36.4<0;1,0>:ud  {I@3}
(W)     mov (1|M0)               r17.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r103.0<1>:ud  r44.4<0;1,0>:ud   0x40:ud              {AccWrEn}
(W)     mov (1|M0)               r103.1<1>:ud  r16.0<0;1,0>:ud                  {I@5}
(W)     add (1|M0)               r36.5<1>:ud   r17.0<0;1,0>:ud   r36.5<0;1,0>:ud  {I@3}
(W)     mov (1|M0)               r28.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r36.6<1>:ud   r28.0<0;1,0>:ud   r36.6<0;1,0>:ud  {I@1}
        mov (16|M0)              r20.0<1>:d    r5.0<1;1,0>:uw                   {$1.dst}
        mov (16|M0)              r24.0<1>:d    r6.0<1;1,0>:uw                   {$2.dst}
        shl (16|M0)              r20.0<1>:d    r20.0<1;1,0>:d    16:w               {Compacted,I@2}
        shl (16|M0)              r24.0<1>:d    r24.0<1;1,0>:d    16:w               {Compacted,I@2}
        sync.nop                             null                             {Compacted,$3.dst}
        mad (16|M0)              r84.0<1>:f    r84.0<1;0>:f      r18.0<1;0>:f      r20.0<1>:f       {Compacted,I@2}
        mad (16|M0)              r64.0<1>:f    r64.0<1;0>:f      r18.0<1;0>:f      r24.0<1>:f       {Compacted,I@1}
        mad (16|M0)              r78.0<1>:f    r78.0<1;0>:f      r22.0<1;0>:f      r20.0<1>:f       {Compacted,$4.dst}
        mad (16|M0)              r62.0<1>:f    r62.0<1;0>:f      r22.0<1;0>:f      r24.0<1>:f       {Compacted}
        mad (16|M0)              r76.0<1>:f    r76.0<1;0>:f      r26.0<1;0>:f      r20.0<1>:f       {Compacted,$5.dst}
        mad (16|M0)              r60.0<1>:f    r60.0<1;0>:f      r26.0<1;0>:f      r24.0<1>:f       {Compacted}
        mad (16|M0)              r74.0<1>:f    r74.0<1;0>:f      r30.0<1;0>:f      r20.0<1>:f       {Compacted,$6.dst}
        mad (16|M0)              r58.0<1>:f    r58.0<1;0>:f      r30.0<1;0>:f      r24.0<1>:f       {Compacted}
        mad (16|M0)              r70.0<1>:f    r70.0<1;0>:f      r34.0<1;0>:f      r20.0<1>:f       {Compacted,$7.dst}
        mad (16|M0)              r56.0<1>:f    r56.0<1;0>:f      r34.0<1;0>:f      r24.0<1>:f       {Compacted}
        mad (16|M0)              r66.0<1>:f    r66.0<1;0>:f      r46.0<1;0>:f      r20.0<1>:f       {Compacted,$8.dst}
        mad (16|M0)              r50.0<1>:f    r50.0<1;0>:f      r46.0<1;0>:f      r24.0<1>:f       {Compacted}
        mad (16|M0)              r72.0<1>:f    r72.0<1;0>:f      r38.0<1;0>:f      r20.0<1>:f       {Compacted,$9.dst}
        mad (16|M0)              r54.0<1>:f    r54.0<1;0>:f      r38.0<1;0>:f      r24.0<1>:f       {Compacted}
        mad (16|M0)              r68.0<1>:f    r68.0<1;0>:f      r42.0<1;0>:f      r20.0<1>:f       {Compacted,$10.dst}
        mad (16|M0)              r52.0<1>:f    r52.0<1;0>:f      r42.0<1;0>:f      r24.0<1>:f       {Compacted}
(~f0.1) goto (16|M0)                         L3840                  L3840                
L3728:
(W)     mov (4|M0)               r44.4<1>:d    r103.0<1;1,0>:d                 
(W)     mov (2|M0)               r45.4<1>:d    r105.0<1;1,0>:d                 
(W)     mov (1|M0)               r36.7<1>:d    r83.0<0;1,0>:d                  
(W)     mov (1|M0)               r41.4<1>:d    r82.0<0;1,0>:d                  
(W)     mov (1|M0)               r41.5<1>:d    r81.0<0;1,0>:d                  
(W)     mov (1|M0)               r37.1<1>:d    r80.0<0;1,0>:d                  
(W)     jmpi                                 L2392                                
L3840:
        join (16|M0)                         L8920                                
L3856:
(W)     mul (1|M0)               acc0.0<1>:ud  r32.1<0;1,0>:ud   r2.0<0;1,0>:uw  
(W)     cmp (16|M0)   (ne)f1.0   null<1>:d     r1.6<0;1,0>:d     r32.1<0;1,0>:d  
(W)     mach (1|M0)              r4.0<1>:ud    r32.1<0;1,0>:ud   r2.0<0;1,0>:ud   {AccWrEn}
(W)     cmp (16|M0)   (ne)f0.0   null<1>:d     r1.6<0;1,0>:d     r32.1<0;1,0>:d  
        cmp (16|M0)   (eq)f1.1   null<1>:w     r33.0<1;1,0>:w    0:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r9.0<1>:hf    0x1:hf                             
(f1.0)  cmp (16|M0)   (eq)f1.0   null<1>:w     r33.0<1;1,0>:w    0:w              
(W)     addc (1|M0)              r5.0<1>:ud    r3.0<0;1,0>:ud    r32.0<0;1,0>:ud  {AccWrEn,I@2}
(f1.1)  sel (16|M0)              acc2.0<1>:uw  r9.0<0;1,0>:uw    0x0:uw              {F@1}
(f0.0)  sel (16|M0)              acc4.0<1>:uw  r9.0<0;1,0>:uw    0x0:uw             
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r2.2<1>:d     r5.0<0;1,0>:d     2:w               {Compacted,I@4}
(W)     shr (1|M0)               r2.3<1>:ud    r5.0<0;1,0>:ud    30:w              
        and (16|M0)   (ne)f1.1   null<1>:uw    acc2.0<1;1,0>:uw  acc4.0<1;1,0>:uw
(W)     add (1|M0)               r2.1<1>:ud    r6.0<0;1,0>:ud    r4.0<0;1,0>:ud   {Compacted,I@4}
(W)     mov (16|M0)              r4.0<1>:f     0.0:f                               {Compacted,I@1}
        mov (16|M0)              r4.0<1>:f     r84.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r7.0<1>:d     r2.1<0;1,0>:d     2:w               {Compacted}
(W)     addc (1|M0)              r86.0<1>:ud   r2.2<0;1,0>:ud    r1.4<0;1,0>:ud   {AccWrEn}
(W)     add (8|M0)               r6.0<1>:f     r4.0<1;1,0>:f     r5.0<1;1,0>:f    {Compacted,F@1}
(W)     or (1|M0)                r10.0<1>:d    r7.0<0;1,0>:d     r2.3<0;1,0>:d    {Compacted,I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (4|M0)               r7.0<1>:ud    r6.4<1;1,0>:ud                   {F@1}
(W)     add3 (1|M0)              r37.3<1>:ud   r8.0<0;0>:ud      r10.0<0;0>:ud     r1.5<0>:ud       {I@2}
(W)     add (4|M0)               r12.0<1>:f    r6.0<1;1,0>:f     r7.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.1<1>:f     r12.0<0;1,0>:f    r12.2<0;1,0>:f   {F@1}
(W)     add (1|M0)               r2.2<1>:f     r12.1<0;1,0>:f    r12.3<0;1,0>:f  
(W)     add (1|M0)               r88.0<1>:f    r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f1.0) goto (16|M0)                         L4296                  L4296                
L4256:
(W)     mov (1|M0)               r4.0<2>:f     r86.0<0;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r4.1<2>:d     r37.3<0;1,0>:d                   {I@2}
(W)     send.ugm (1|M0)          null     r4      r88:1   0x0            0x02008584           {A@1,$11} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L4296:
        join (16|M0)                         L8920                                
L4312:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                              {$11.src}
        mov (16|M0)              r3.0<1>:f     r64.0<1;1,0>:f                   {Compacted,I@1}
        cmp (16|M0)   (lt)f0.1   null<1>:d     r32.3<0;1,0>:ud   r2.0<0;1,0>:ud  
(W)     mov (1|M0)               r8.0<1>:uw    0x1:uw                             
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,F@1}
(f1.1)  sel (16|M0)              acc0.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw              {I@1}
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
(f0.1)  sel (16|M0)              acc2.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw             
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
        and (16|M0)   (ne)f0.1   null<1>:uw    acc2.0<1;1,0>:uw  acc0.0<1;1,0>:uw
(W)     add (1|M0)               r2.1<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r90.0<1>:f    r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f0.1) goto (16|M0)                         L4584                  L4584                
L4520:
(W)     addc (1|M0)              r3.0<1>:ud    r86.0<0;1,0>:ud   0x4:ud              {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r37.3<0;1,0>:ud  {I@1}
(W)     send.ugm (1|M0)          null     r6      r90:1   0x0            0x02008584           {A@1,$12} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L4584:
        join (16|M0)                         L8920                                
L4600:
(W)     mov (16|M0)              r6.0<1>:f     0.0:f                               {Compacted,$12.src}
        mov (16|M0)              r6.0<1>:f     r78.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r37.4<1>:d    r2.0<0;1,0>:d     2:w               {Compacted}
(W)     cmp (16|M0)   (gt)f0.0   null<1>:d     r32.5<0;1,0>:ud   0x1:uw             
(W)     add (8|M0)               r8.0<1>:f     r6.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,F@1}
(W)     cmp (16|M0)   (gt)f1.0   null<1>:d     r32.5<0;1,0>:ud   0x1:uw             
(W)     addc (1|M0)              r87.0<1>:ud   r86.0<0;1,0>:ud   r37.4<0;1,0>:ud  {AccWrEn,I@3}
        cmp (16|M0)   (eq)f0.1   null<1>:w     r33.0<1;1,0>:w    0:w              
(W)     mov (4|M0)               r9.0<1>:ud    r8.4<1;1,0>:ud                   {F@1}
(W)     shr (1|M0)               r82.1<1>:ud   r2.0<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r2.2<1>:hf    0x1:hf                             
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(f0.0)  cmp (16|M0)   (eq)f0.0   null<1>:w     r33.0<1;1,0>:w    0:w              
(W)     add (4|M0)               r10.0<1>:f    r8.0<1;1,0>:f     r9.0<1;1,0>:f    {I@4}
(f0.1)  sel (16|M0)              acc0.0<1>:uw  r2.2<0;1,0>:uw    0x0:uw              {F@2}
(f1.0)  sel (16|M0)              acc2.0<1>:uw  r2.2<0;1,0>:uw    0x0:uw             
(W)     add3 (1|M0)              r37.5<1>:ud   r4.0<0;0>:ud      r37.3<0;0>:ud     r82.1<0>:ud      {I@4}
(W)     add (1|M0)               r4.1<1>:f     r10.1<0;1,0>:f    r10.3<0;1,0>:f   {F@1}
(W)     add (1|M0)               r4.0<1>:f     r10.0<0;1,0>:f    r10.2<0;1,0>:f   {Compacted,I@1}
        and (16|M0)   (ne)f0.1   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(W)     add (1|M0)               r92.0<1>:f    r4.0<0;1,0>:f     r4.1<0;1,0>:f    {Compacted,F@1}
(~f0.0) goto (16|M0)                         L4936                  L4936                
L4896:
(W)     mov (1|M0)               r4.0<2>:f     r87.0<0;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r4.1<2>:d     r37.5<0;1,0>:d                   {F@2}
(W)     send.ugm (1|M0)          null     r4      r92:1   0x0            0x02008584           {A@1,$13} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L4936:
        join (16|M0)                         L8920                                
L4952:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                              {$13.src}
        mov (16|M0)              r3.0<1>:f     r62.0<1;1,0>:f                   {Compacted,I@1}
        cmp (16|M0)   (lt)f1.1   null<1>:d     r32.3<0;1,0>:ud   r2.0<0;1,0>:ud  
(W)     mov (1|M0)               r8.0<1>:uw    0x1:uw                             
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,F@1}
(f0.1)  sel (16|M0)              acc0.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw              {I@1}
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
(f1.1)  sel (16|M0)              acc2.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw             
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
        and (16|M0)   (ne)f1.1   null<1>:uw    acc2.0<1;1,0>:uw  acc0.0<1;1,0>:uw
(W)     add (1|M0)               r2.1<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r94.0<1>:f    r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f1.1) goto (16|M0)                         L5224                  L5224                
L5160:
(W)     addc (1|M0)              r3.0<1>:ud    r87.0<0;1,0>:ud   0x4:ud              {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r37.5<0;1,0>:ud  {I@1}
(W)     send.ugm (1|M0)          null     r6      r94:1   0x0            0x02008584           {A@1,$14} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L5224:
        join (16|M0)                         L8920                                
L5240:
(W)     mov (16|M0)              r6.0<1>:f     0.0:f                               {Compacted,$14.src}
        mov (16|M0)              r6.0<1>:f     r76.0<1;1,0>:f                   {Compacted}
(W)     addc (1|M0)              r89.0<1>:ud   r87.0<0;1,0>:ud   r37.4<0;1,0>:ud  {AccWrEn}
(W)     cmp (16|M0)   (gt)f1.0   null<1>:d     r32.5<0;1,0>:ud   0x2:uw             
(W)     add (8|M0)               r8.0<1>:f     r6.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,F@1}
(W)     cmp (16|M0)   (gt)f0.0   null<1>:d     r32.5<0;1,0>:ud   0x2:uw             
        cmp (16|M0)   (eq)f1.1   null<1>:w     r33.0<1;1,0>:w    0:w              
(W)     mov (4|M0)               r9.0<1>:ud    r8.4<1;1,0>:ud                   {F@1}
(W)     mov (1|M0)               r2.2<1>:hf    0x1:hf                             
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(f1.0)  cmp (16|M0)   (eq)f1.0   null<1>:w     r33.0<1;1,0>:w    0:w              
(W)     add (4|M0)               r10.0<1>:f    r8.0<1;1,0>:f     r9.0<1;1,0>:f    {I@3}
(f1.1)  sel (16|M0)              acc0.0<1>:uw  r2.2<0;1,0>:uw    0x0:uw              {F@2}
(f0.0)  sel (16|M0)              acc2.0<1>:uw  r2.2<0;1,0>:uw    0x0:uw             
(W)     add3 (1|M0)              r37.6<1>:ud   r4.0<0;0>:ud      r37.5<0;0>:ud     r82.1<0>:ud      {I@4}
(W)     add (1|M0)               r4.1<1>:f     r10.1<0;1,0>:f    r10.3<0;1,0>:f   {F@1}
(W)     add (1|M0)               r4.0<1>:f     r10.0<0;1,0>:f    r10.2<0;1,0>:f   {Compacted,I@1}
        and (16|M0)   (ne)f1.1   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(W)     add (1|M0)               r96.0<1>:f    r4.0<0;1,0>:f     r4.1<0;1,0>:f    {Compacted,F@1}
(~f1.0) goto (16|M0)                         L5552                  L5552                
L5512:
(W)     mov (1|M0)               r4.0<2>:f     r89.0<0;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r4.1<2>:d     r37.6<0;1,0>:d                   {F@2}
(W)     send.ugm (1|M0)          null     r4      r96:1   0x0            0x02008584           {A@1,$15} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L5552:
        join (16|M0)                         L8920                                
L5568:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                              {$15.src}
        mov (16|M0)              r3.0<1>:f     r60.0<1;1,0>:f                   {Compacted,I@1}
        cmp (16|M0)   (lt)f0.1   null<1>:d     r32.3<0;1,0>:ud   r2.0<0;1,0>:ud  
(W)     mov (1|M0)               r8.0<1>:uw    0x1:uw                             
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,F@1}
(f1.1)  sel (16|M0)              acc0.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw              {I@1}
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
(f0.1)  sel (16|M0)              acc2.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw             
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
        and (16|M0)   (ne)f0.1   null<1>:uw    acc2.0<1;1,0>:uw  acc0.0<1;1,0>:uw
(W)     add (1|M0)               r2.1<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r98.0<1>:f    r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f0.1) goto (16|M0)                         L5840                  L5840                
L5776:
(W)     addc (1|M0)              r3.0<1>:ud    r89.0<0;1,0>:ud   0x4:ud              {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r37.6<0;1,0>:ud  {I@1}
(W)     send.ugm (1|M0)          null     r6      r98:1   0x0            0x02008584           {A@1,$0} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L5840:
        join (16|M0)                         L8920                                
L5856:
(W)     mov (16|M0)              r6.0<1>:f     0.0:f                               {Compacted,$0.src}
        mov (16|M0)              r6.0<1>:f     r74.0<1;1,0>:f                   {Compacted}
(W)     addc (1|M0)              r91.0<1>:ud   r89.0<0;1,0>:ud   r37.4<0;1,0>:ud  {AccWrEn}
(W)     cmp (16|M0)   (gt)f0.0   null<1>:d     r32.5<0;1,0>:ud   0x3:uw             
(W)     add (8|M0)               r8.0<1>:f     r6.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,F@1}
(W)     cmp (16|M0)   (gt)f1.0   null<1>:d     r32.5<0;1,0>:ud   0x3:uw             
        cmp (16|M0)   (eq)f0.1   null<1>:w     r33.0<1;1,0>:w    0:w              
(W)     mov (4|M0)               r9.0<1>:ud    r8.4<1;1,0>:ud                   {F@1}
(W)     mov (1|M0)               r2.2<1>:hf    0x1:hf                             
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(f0.0)  cmp (16|M0)   (eq)f0.0   null<1>:w     r33.0<1;1,0>:w    0:w              
(W)     add (4|M0)               r10.0<1>:f    r8.0<1;1,0>:f     r9.0<1;1,0>:f    {I@3}
(f0.1)  sel (16|M0)              acc0.0<1>:uw  r2.2<0;1,0>:uw    0x0:uw              {F@2}
(f1.0)  sel (16|M0)              acc2.0<1>:uw  r2.2<0;1,0>:uw    0x0:uw             
(W)     add3 (1|M0)              r37.7<1>:ud   r4.0<0;0>:ud      r37.6<0;0>:ud     r82.1<0>:ud      {I@4}
(W)     add (1|M0)               r4.1<1>:f     r10.1<0;1,0>:f    r10.3<0;1,0>:f   {F@1}
(W)     add (1|M0)               r4.0<1>:f     r10.0<0;1,0>:f    r10.2<0;1,0>:f   {Compacted,I@1}
        and (16|M0)   (ne)f0.1   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(W)     add (1|M0)               r100.0<1>:f   r4.0<0;1,0>:f     r4.1<0;1,0>:f    {Compacted,F@1}
(~f0.0) goto (16|M0)                         L6168                  L6168                
L6128:
(W)     mov (1|M0)               r4.0<2>:f     r91.0<0;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r4.1<2>:d     r37.7<0;1,0>:d                   {F@2}
(W)     send.ugm (1|M0)          null     r4      r100:1  0x0            0x02008584           {A@1,$1} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L6168:
        join (16|M0)                         L8920                                
L6184:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                              {$1.src}
        mov (16|M0)              r3.0<1>:f     r58.0<1;1,0>:f                   {Compacted,I@1}
        cmp (16|M0)   (lt)f1.1   null<1>:d     r32.3<0;1,0>:ud   r2.0<0;1,0>:ud  
(W)     mov (1|M0)               r8.0<1>:uw    0x1:uw                             
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,F@1}
(f0.1)  sel (16|M0)              acc0.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw              {I@1}
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
(f1.1)  sel (16|M0)              acc2.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw             
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
        and (16|M0)   (ne)f1.1   null<1>:uw    acc2.0<1;1,0>:uw  acc0.0<1;1,0>:uw
(W)     add (1|M0)               r2.1<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r102.0<1>:f   r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f1.1) goto (16|M0)                         L6456                  L6456                
L6392:
(W)     addc (1|M0)              r3.0<1>:ud    r91.0<0;1,0>:ud   0x4:ud              {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r37.7<0;1,0>:ud  {I@1}
(W)     send.ugm (1|M0)          null     r6      r102:1  0x0            0x02008584           {A@1,$2} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L6456:
        join (16|M0)                         L8920                                
L6472:
(W)     mov (16|M0)              r6.0<1>:f     0.0:f                               {Compacted,$2.src}
        mov (16|M0)              r6.0<1>:f     r70.0<1;1,0>:f                   {Compacted}
(W)     addc (1|M0)              r93.0<1>:ud   r91.0<0;1,0>:ud   r37.4<0;1,0>:ud  {AccWrEn}
(W)     cmp (16|M0)   (gt)f1.0   null<1>:d     r32.5<0;1,0>:ud   0x4:uw             
(W)     add (8|M0)               r8.0<1>:f     r6.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,F@1}
(W)     cmp (16|M0)   (gt)f0.0   null<1>:d     r32.5<0;1,0>:ud   0x4:uw             
        cmp (16|M0)   (eq)f1.1   null<1>:w     r33.0<1;1,0>:w    0:w              
(W)     mov (4|M0)               r9.0<1>:ud    r8.4<1;1,0>:ud                   {F@1}
(W)     mov (1|M0)               r2.2<1>:hf    0x1:hf                             
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(f1.0)  cmp (16|M0)   (eq)f1.0   null<1>:w     r33.0<1;1,0>:w    0:w              
(W)     add (4|M0)               r10.0<1>:f    r8.0<1;1,0>:f     r9.0<1;1,0>:f    {I@3}
(f1.1)  sel (16|M0)              acc0.0<1>:uw  r2.2<0;1,0>:uw    0x0:uw              {F@2}
(f0.0)  sel (16|M0)              acc2.0<1>:uw  r2.2<0;1,0>:uw    0x0:uw             
(W)     add3 (1|M0)              r40.1<1>:ud   r4.0<0;0>:ud      r37.7<0;0>:ud     r82.1<0>:ud      {I@4}
(W)     add (1|M0)               r4.1<1>:f     r10.1<0;1,0>:f    r10.3<0;1,0>:f   {F@1}
(W)     add (1|M0)               r4.0<1>:f     r10.0<0;1,0>:f    r10.2<0;1,0>:f   {Compacted,I@1}
        and (16|M0)   (ne)f1.1   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(W)     add (1|M0)               r104.0<1>:f   r4.0<0;1,0>:f     r4.1<0;1,0>:f    {Compacted,F@1}
(~f1.0) goto (16|M0)                         L6784                  L6784                
L6744:
(W)     mov (1|M0)               r4.0<2>:f     r93.0<0;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r4.1<2>:d     r40.1<0;1,0>:d                   {F@2}
(W)     send.ugm (1|M0)          null     r4      r104:1  0x0            0x02008584           {A@1,$3} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L6784:
        join (16|M0)                         L8920                                
L6800:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                              {$3.src}
        mov (16|M0)              r3.0<1>:f     r56.0<1;1,0>:f                   {Compacted,I@1}
        cmp (16|M0)   (lt)f0.1   null<1>:d     r32.3<0;1,0>:ud   r2.0<0;1,0>:ud  
(W)     mov (1|M0)               r8.0<1>:uw    0x1:uw                             
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,F@1}
(f1.1)  sel (16|M0)              acc0.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw              {I@1}
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
(f0.1)  sel (16|M0)              acc2.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw             
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
        and (16|M0)   (ne)f0.1   null<1>:uw    acc2.0<1;1,0>:uw  acc0.0<1;1,0>:uw
(W)     add (1|M0)               r2.1<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r106.0<1>:f   r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f0.1) goto (16|M0)                         L7072                  L7072                
L7008:
(W)     addc (1|M0)              r3.0<1>:ud    r93.0<0;1,0>:ud   0x4:ud              {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r40.1<0;1,0>:ud  {I@1}
(W)     send.ugm (1|M0)          null     r6      r106:1  0x0            0x02008584           {A@1,$4} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L7072:
        join (16|M0)                         L8920                                
L7088:
(W)     mov (16|M0)              r6.0<1>:f     0.0:f                               {Compacted,$4.src}
        mov (16|M0)              r6.0<1>:f     r72.0<1;1,0>:f                   {Compacted}
(W)     addc (1|M0)              r95.0<1>:ud   r93.0<0;1,0>:ud   r37.4<0;1,0>:ud  {AccWrEn}
(W)     cmp (16|M0)   (gt)f0.0   null<1>:d     r32.5<0;1,0>:ud   0x5:uw             
(W)     add (8|M0)               r8.0<1>:f     r6.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,F@1}
(W)     cmp (16|M0)   (gt)f1.0   null<1>:d     r32.5<0;1,0>:ud   0x5:uw             
        cmp (16|M0)   (eq)f0.1   null<1>:w     r33.0<1;1,0>:w    0:w              
(W)     mov (4|M0)               r9.0<1>:ud    r8.4<1;1,0>:ud                   {F@1}
(W)     mov (1|M0)               r2.2<1>:hf    0x1:hf                             
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(f0.0)  cmp (16|M0)   (eq)f0.0   null<1>:w     r33.0<1;1,0>:w    0:w              
(W)     add (4|M0)               r10.0<1>:f    r8.0<1;1,0>:f     r9.0<1;1,0>:f    {I@3}
(f0.1)  sel (16|M0)              acc0.0<1>:uw  r2.2<0;1,0>:uw    0x0:uw              {F@2}
(f1.0)  sel (16|M0)              acc2.0<1>:uw  r2.2<0;1,0>:uw    0x0:uw             
(W)     add3 (1|M0)              r40.2<1>:ud   r4.0<0;0>:ud      r40.1<0;0>:ud     r82.1<0>:ud      {I@4}
(W)     add (1|M0)               r4.1<1>:f     r10.1<0;1,0>:f    r10.3<0;1,0>:f   {F@1}
(W)     add (1|M0)               r4.0<1>:f     r10.0<0;1,0>:f    r10.2<0;1,0>:f   {Compacted,I@1}
        and (16|M0)   (ne)f0.1   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(W)     add (1|M0)               r108.0<1>:f   r4.0<0;1,0>:f     r4.1<0;1,0>:f    {Compacted,F@1}
(~f0.0) goto (16|M0)                         L7400                  L7400                
L7360:
(W)     mov (1|M0)               r4.0<2>:f     r95.0<0;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r4.1<2>:d     r40.2<0;1,0>:d                   {F@2}
(W)     send.ugm (1|M0)          null     r4      r108:1  0x0            0x02008584           {A@1,$5} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L7400:
        join (16|M0)                         L8920                                
L7416:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                              {$5.src}
        mov (16|M0)              r3.0<1>:f     r54.0<1;1,0>:f                   {Compacted,I@1}
        cmp (16|M0)   (lt)f1.1   null<1>:d     r32.3<0;1,0>:ud   r2.0<0;1,0>:ud  
(W)     mov (1|M0)               r8.0<1>:uw    0x1:uw                             
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,F@1}
(f0.1)  sel (16|M0)              acc0.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw              {I@1}
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
(f1.1)  sel (16|M0)              acc2.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw             
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
        and (16|M0)   (ne)f1.1   null<1>:uw    acc2.0<1;1,0>:uw  acc0.0<1;1,0>:uw
(W)     add (1|M0)               r2.1<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r110.0<1>:f   r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f1.1) goto (16|M0)                         L7688                  L7688                
L7624:
(W)     addc (1|M0)              r3.0<1>:ud    r95.0<0;1,0>:ud   0x4:ud              {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r40.2<0;1,0>:ud  {I@1}
(W)     send.ugm (1|M0)          null     r6      r110:1  0x0            0x02008584           {A@1,$6} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L7688:
        join (16|M0)                         L8920                                
L7704:
(W)     mov (16|M0)              r6.0<1>:f     0.0:f                               {Compacted,$6.src}
        mov (16|M0)              r6.0<1>:f     r68.0<1;1,0>:f                   {Compacted}
(W)     addc (1|M0)              r97.0<1>:ud   r95.0<0;1,0>:ud   r37.4<0;1,0>:ud  {AccWrEn}
(W)     cmp (16|M0)   (gt)f1.0   null<1>:d     r32.5<0;1,0>:ud   0x6:uw             
(W)     add (8|M0)               r8.0<1>:f     r6.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,F@1}
(W)     cmp (16|M0)   (gt)f0.1   null<1>:d     r32.5<0;1,0>:ud   0x6:uw             
        cmp (16|M0)   (eq)f1.1   null<1>:w     r33.0<1;1,0>:w    0:w              
(W)     mov (4|M0)               r9.0<1>:ud    r8.4<1;1,0>:ud                   {F@1}
(W)     mov (1|M0)               r2.2<1>:hf    0x1:hf                             
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(f1.0)  cmp (16|M0)   (eq)f1.0   null<1>:w     r33.0<1;1,0>:w    0:w              
(W)     add (4|M0)               r10.0<1>:f    r8.0<1;1,0>:f     r9.0<1;1,0>:f    {I@3}
(f1.1)  sel (16|M0)              acc0.0<1>:uw  r2.2<0;1,0>:uw    0x0:uw              {F@2}
(f0.1)  sel (16|M0)              acc2.0<1>:uw  r2.2<0;1,0>:uw    0x0:uw             
(W)     add3 (1|M0)              r40.3<1>:ud   r4.0<0;0>:ud      r40.2<0;0>:ud     r82.1<0>:ud      {I@4}
(W)     add (1|M0)               r4.1<1>:f     r10.1<0;1,0>:f    r10.3<0;1,0>:f   {F@1}
(W)     add (1|M0)               r4.0<1>:f     r10.0<0;1,0>:f    r10.2<0;1,0>:f   {Compacted,I@1}
        and (16|M0)   (ne)f1.1   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(W)     add (1|M0)               r112.0<1>:f   r4.0<0;1,0>:f     r4.1<0;1,0>:f    {Compacted,F@1}
(~f1.0) goto (16|M0)                         L8016                  L8016                
L7976:
(W)     mov (1|M0)               r4.0<2>:f     r97.0<0;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r4.1<2>:d     r40.3<0;1,0>:d                   {F@2}
(W)     send.ugm (1|M0)          null     r4      r112:1  0x0            0x02008584           {A@1,$7} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L8016:
        join (16|M0)                         L8920                                
L8032:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                              {$7.src}
        mov (16|M0)              r3.0<1>:f     r52.0<1;1,0>:f                   {Compacted,I@1}
        cmp (16|M0)   (lt)f0.1   null<1>:d     r32.3<0;1,0>:ud   r2.0<0;1,0>:ud  
(W)     mov (1|M0)               r8.0<1>:uw    0x1:uw                             
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,F@1}
(f1.1)  sel (16|M0)              acc0.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw              {I@1}
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
(f0.1)  sel (16|M0)              acc2.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw             
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
        and (16|M0)   (ne)f0.1   null<1>:uw    acc2.0<1;1,0>:uw  acc0.0<1;1,0>:uw
(W)     add (1|M0)               r2.1<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r114.0<1>:f   r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f0.1) goto (16|M0)                         L8304                  L8304                
L8240:
(W)     addc (1|M0)              r3.0<1>:ud    r97.0<0;1,0>:ud   0x4:ud              {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r40.3<0;1,0>:ud  {I@1}
(W)     send.ugm (1|M0)          null     r6      r114:1  0x0            0x02008584           {A@1,$8} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L8304:
        join (16|M0)                         L8920                                
L8320:
(W)     mov (16|M0)              r6.0<1>:f     0.0:f                               {Compacted,$8.src}
(W)     cmp (16|M0)   (gt)f0.0   null<1>:d     r32.5<0;1,0>:ud   0x7:uw             
        mov (16|M0)              r6.0<1>:f     r66.0<1;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r2.2<1>:hf    0x1:hf                             
(W)     addc (1|M0)              r99.0<1>:ud   r97.0<0;1,0>:ud   r37.4<0;1,0>:ud  {AccWrEn}
        cmp (16|M0)   (eq)f0.1   null<1>:w     r33.0<1;1,0>:w    0:w              
(W)     add (8|M0)               r8.0<1>:f     r6.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,F@2}
(f0.0)  sel (16|M0)              acc2.0<1>:uw  r2.2<0;1,0>:uw    0x0:uw              {F@2}
(W)     cmp (16|M0)   (gt)f0.0   null<1>:d     r32.5<0;1,0>:ud   0x7:uw             
(W)     mov (4|M0)               r9.0<1>:ud    r8.4<1;1,0>:ud                   {F@1}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(f0.1)  sel (16|M0)              acc0.0<1>:uw  r2.2<0;1,0>:uw    0x0:uw             
(W)     add (4|M0)               r10.0<1>:f    r8.0<1;1,0>:f     r9.0<1;1,0>:f    {I@3}
(f0.0)  cmp (16|M0)   (eq)f0.0   null<1>:w     r33.0<1;1,0>:w    0:w              
(W)     add3 (1|M0)              r40.4<1>:ud   r4.0<0;0>:ud      r40.3<0;0>:ud     r82.1<0>:ud      {I@3}
        and (16|M0)   (ne)f0.1   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(W)     add (1|M0)               r4.0<1>:f     r10.0<0;1,0>:f    r10.2<0;1,0>:f   {Compacted,A@1}
(W)     add (1|M0)               r4.1<1>:f     r10.1<0;1,0>:f    r10.3<0;1,0>:f  
(W)     add (1|M0)               r116.0<1>:f   r4.0<0;1,0>:f     r4.1<0;1,0>:f    {Compacted,F@1}
(~f0.0) goto (16|M0)                         L8632                  L8632                
L8592:
(W)     mov (1|M0)               r4.0<2>:f     r99.0<0;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r4.1<2>:d     r40.4<0;1,0>:d                   {F@2}
(W)     send.ugm (1|M0)          null     r4      r116:1  0x0            0x02008584           {A@1,$9} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L8632:
        join (16|M0)                         L8920                                
L8648:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                              {$9.src}
        mov (16|M0)              r3.0<1>:f     r50.0<1;1,0>:f                   {Compacted,I@1}
        cmp (16|M0)   (lt)f1.1   null<1>:d     r32.3<0;1,0>:ud   r2.0<0;1,0>:ud  
(W)     mov (1|M0)               r8.0<1>:uw    0x1:uw                             
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,F@1}
(f0.1)  sel (16|M0)              acc0.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw              {I@1}
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
(f1.1)  sel (16|M0)              acc2.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw             
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
        and (16|M0)   (ne)f1.1   null<1>:uw    acc2.0<1;1,0>:uw  acc0.0<1;1,0>:uw
(W)     add (1|M0)               r2.1<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r118.0<1>:f   r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f1.1) goto (16|M0)                         L8920                  L8920                
L8856:
(W)     addc (1|M0)              r3.0<1>:ud    r99.0<0;1,0>:ud   0x4:ud              {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r40.4<0;1,0>:ud  {I@1}
(W)     send.ugm (1|M0)          null     r6      r118:1  0x0            0x02008584           {A@1,$10} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L8920:
        join (16|M0)                         L8936                                
L8936:
(W)     mov (8|M0)               r255.0<1>:f   r29.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r255    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L8960:
(W)     mov (16|M0)              null<1>:ud    0xA753BD5:ud                             
(W)     mov (16|M0)              null<1>:ud    0x7D28CF73:ud                             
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
