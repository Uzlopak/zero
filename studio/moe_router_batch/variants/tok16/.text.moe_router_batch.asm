// tok16: two rows and sixteen tokens a subgroup (grid y = m / 16), so each weight is read once per sixteen tokens.
// Compiled by ocloc from the baseline moe_router_batch.cl with -DR=2 -DT=16; not hand-edited.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r106.0<1>:ud  r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     shl (1|M0)               r107.5<1>:d   r106.6<0;1,0>:d   4:w               {A@1}
(W)     shl (1|M0)               r2.2<1>:d     r106.1<0;1,0>:d   4:w               {$0.dst}
(W)     shl (1|M0)               r2.3<1>:d     r106.8<0;1,0>:ub  1:w              
(W)     cmp (16|M0)   (lt)f1.1   null<1>:d     r107.5<0;1,0>:ud  r1.6<0;1,0>:ud   {I@3}
(W)     and (1|M0)               r113.3<1>:d   r2.0<0;1,0>:d     2147483647:d              
(W)     add (1|M0)               r107.6<1>:d   r2.2<0;1,0>:d     r2.3<0;1,0>:d    {I@3}
(W&f1.1) cmp (16|M0)  (lt)f1.1   null<1>:d     r107.6<0;1,0>:ud  r113.3<0;1,0>:ud {I@1}
(~f1.1) goto (16|M0)                         L17952                  L17952                
L224:
(W)     add (1|M0)               r2.2<1>:d     r113.3<0;1,0>:d   -1:w              
(W)     or (1|M0)                r113.4<1>:d   r107.6<0;1,0>:d   1:w              
(W)     sel (1|M0)    (lt)f0.0   r2.3<1>:ud    r107.6<0;1,0>:ud  r2.2<0;1,0>:ud   {I@2}
(W)     sel (1|M0)    (lt)f0.0   r5.0<1>:ud    r113.4<0;1,0>:ud  r2.2<0;1,0>:ud   {I@2}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r1.14<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r1.7<0;1,0>:ud   {AccWrEn}
(W)     cmp (16|M0)   (eq)f0.0   null<1>:d     r1.7<0;1,0>:d     0:w               {Compacted}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r5.0<0;1,0>:ud    r1.14<0;1,0>:uw  {I@5}
(W)     mach (1|M0)              r7.0<1>:ud    r5.0<0;1,0>:ud    r1.7<0;1,0>:ud   {AccWrEn}
(W)     mov (8|M0)               r108.0<1>:w   0x76543210:v                              
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r107.5<0;1,0>:ud  r1.14<0;1,0>:uw 
(W)     mach (1|M0)              r9.0<1>:ud    r107.5<0;1,0>:ud  r1.7<0;1,0>:ud   {AccWrEn}
(W)     add (1|M0)               r107.0<1>:d   r1.6<0;1,0>:d     -r107.5<0;1,0>:d
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r113.0<1>:f   r1.0<0;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r112.7<1>:d   r1.1<0;1,0>:d                   
(W)     mov (1|M0)               r107.3<1>:d   r4.0<0;1,0>:d                   
(W)     mov (1|M0)               r107.4<1>:ud  r3.0<0;1,0>:ud                   {I@7}
(W)     mov (1|M0)               r107.1<1>:d   r7.0<0;1,0>:d                    {I@7}
(W)     add (8|M0)               r108.8<1>:w   r108.0<1;1,0>:w   8:w               {I@7}
(W)     mov (1|M0)               r107.2<1>:ud  r6.0<0;1,0>:ud                   {I@7}
(W)     mov (1|M0)               r113.1<1>:d   r9.0<0;1,0>:d                    {I@7}
(W)     mov (1|M0)               r113.2<1>:ud  r8.0<0;1,0>:ud                   {I@7}
(~f0.0) goto (16|M0)                         L1000                  L1000                
L600:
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
        mov (16|M0)              r78.0<1>:ud   0x0:ud                             
        mov (16|M0)              r76.0<1>:ud   0x0:ud                             
        mov (16|M0)              r74.0<1>:ud   0x0:ud                             
        mov (16|M0)              r72.0<1>:ud   0x0:ud                             
        mov (16|M0)              r66.0<1>:ud   0x0:ud                             
        mov (16|M0)              r64.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r62.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r60.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r58.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r56.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r54.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r52.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r50.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r48.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r46.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r40.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r38.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r36.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r34.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r102.0<1>:f   0.0:f                               {Compacted}
        mov (16|M0)              r104.0<1>:f   0.0:f                               {Compacted}
        goto (16|M0)                         L1000                  L5688                
L1000:
        join (16|M0)                         L5688                                
L1016:
        mov (16|M0)              r4.0<1>:d     r108.0<1;1,0>:uw                
(W)     sel (1|M0)    (lt)f0.0   r2.2<1>:ud    r107.0<0;1,0>:ud  0x10:uw             
(W)     mov (1|M0)               r107.7<1>:d   r1.2<0;1,0>:d                   
        shl (16|M0)              r6.0<1>:d     r4.0<1;1,0>:d     1:w               {Compacted,I@3}
(W)     mov (1|M0)               r109.6<1>:d   r1.3<0;1,0>:d                   
(W)     add (1|M0)               r3.0<1>:d     r2.2<0;1,0>:d     -1:w               {Compacted,I@4}
        shr (16|M0)              r4.0<1>:ud    r4.0<1;1,0>:ud    31:w              
        addc (8|M0)              r44.0<1>:ud   r6.0<1;1,0>:ud    r107.7<0;1,0>:ud {AccWrEn,Compacted,I@4}
(W)     sel (1|M0)    (lt)f0.0   r3.1<1>:ud    r3.0<0;1,0>:ud    0x2:uw              {I@3}
        add3 (8|M0)              r42.0<1>:ud   acc0.0<1;0>:ud    r4.0<1;0>:ud      r109.6<0>:ud     {I@3}
        addc (8|M8)              r45.0<1>:ud   r7.0<1;1,0>:ud    r107.7<0;1,0>:ud {AccWrEn}
(W)     sel (1|M0)    (lt)f0.0   r10.0<1>:ud   r3.0<0;1,0>:ud    0x3:uw             
        add3 (8|M8)              r43.0<1>:ud   acc0.0<1;0>:ud    r5.0<1;0>:ud      r109.6<0>:ud    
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
(W)     sel (1|M0)    (lt)f0.0   r13.0<1>:ud   r3.0<0;1,0>:ud    0x8:uw             
(W)     mov (1|M0)               r14.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r10.0<0;1,0>:ud   r1.14<0;1,0>:uw  {I@6}
(W)     mach (1|M0)              r17.0<1>:ud   r10.0<0;1,0>:ud   r1.7<0;1,0>:ud   {AccWrEn}
(W)     sel (1|M0)    (lt)f0.0   r2.2<1>:ud    r3.0<0;1,0>:ud    0x9:uw             
(W)     mov (1|M0)               r16.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r13.0<0;1,0>:ud   r1.14<0;1,0>:uw  {I@6}
(W)     mach (1|M0)              r19.0<1>:ud   r13.0<0;1,0>:ud   r1.7<0;1,0>:ud   {AccWrEn}
(W)     sel (1|M0)    (lt)f0.0   r3.1<1>:ud    r3.0<0;1,0>:ud    0xA:uw             
(W)     mov (1|M0)               r18.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.2<0;1,0>:ud    r1.14<0;1,0>:uw  {I@6}
(W)     mach (1|M0)              r21.0<1>:ud   r2.2<0;1,0>:ud    r1.7<0;1,0>:ud   {AccWrEn}
(W)     sel (1|M0)    (lt)f0.0   r10.0<1>:ud   r3.0<0;1,0>:ud    0xB:uw             
(W)     mov (1|M0)               r20.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r3.1<0;1,0>:ud    r1.14<0;1,0>:uw  {I@6}
(W)     mach (1|M0)              r23.0<1>:ud   r3.1<0;1,0>:ud    r1.7<0;1,0>:ud   {AccWrEn}
(W)     sel (1|M0)    (lt)f0.0   r13.0<1>:ud   r3.0<0;1,0>:ud    0xC:uw             
(W)     mov (1|M0)               r22.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r10.0<0;1,0>:ud   r1.14<0;1,0>:uw  {I@6}
(W)     mach (1|M0)              r25.0<1>:ud   r10.0<0;1,0>:ud   r1.7<0;1,0>:ud   {AccWrEn}
(W)     sel (1|M0)    (lt)f0.0   r2.2<1>:ud    r3.0<0;1,0>:ud    0xD:uw             
(W)     mov (1|M0)               r24.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r13.0<0;1,0>:ud   r1.14<0;1,0>:uw  {I@6}
(W)     mach (1|M0)              r27.0<1>:ud   r13.0<0;1,0>:ud   r1.7<0;1,0>:ud   {AccWrEn}
(W)     sel (1|M0)    (lt)f0.0   r3.1<1>:ud    r3.0<0;1,0>:ud    0xE:uw             
(W)     mov (1|M0)               r26.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.2<0;1,0>:ud    r1.14<0;1,0>:uw  {I@6}
(W)     mach (1|M0)              r29.0<1>:ud   r2.2<0;1,0>:ud    r1.7<0;1,0>:ud   {AccWrEn}
(W)     sel (1|M0)    (lt)f0.0   r10.0<1>:ud   r3.0<0;1,0>:ud    0xF:uw             
(W)     mov (1|M0)               r28.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r3.1<0;1,0>:ud    r1.14<0;1,0>:uw  {I@6}
(W)     mach (1|M0)              r31.0<1>:ud   r3.1<0;1,0>:ud    r1.7<0;1,0>:ud   {AccWrEn}
(W)     shl (1|M0)               r2.3<1>:d     r9.0<0;1,0>:d     2:w               {Compacted}
(W)     shr (1|M0)               r2.2<1>:ud    r8.0<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r30.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r10.0<0;1,0>:ud   r1.14<0;1,0>:uw  {I@7}
(W)     cmp (16|M0)   (eq)f0.1   null<1>:d     r3.0<0;1,0>:d     0:w              
(W)     shl (1|M0)               r112.0<1>:d   r4.0<0;1,0>:d     2:w               {Compacted}
(W)     shl (1|M0)               r3.1<1>:d     r5.0<0;1,0>:d     2:w               {Compacted}
(W)     shr (1|M0)               r9.0<1>:ud    r16.0<0;1,0>:ud   30:w              
(W)     or (1|M0)                r112.3<1>:d   r2.3<0;1,0>:d     r2.2<0;1,0>:d    {I@7}
(W)     mach (1|M0)              r33.0<1>:ud   r10.0<0;1,0>:ud   r1.7<0;1,0>:ud   {AccWrEn}
(W)     shr (1|M0)               r3.0<1>:ud    r4.0<0;1,0>:ud    30:w              
(W)     shr (1|M0)               r2.2<1>:ud    r14.0<0;1,0>:ud   30:w              
(W)     shl (1|M0)               r2.3<1>:d     r15.0<0;1,0>:d    2:w               {Compacted}
(W)     shl (1|M0)               r4.0<1>:d     r17.0<0;1,0>:d    2:w               {Compacted}
(W)     shl (1|M0)               r5.1<1>:d     r21.0<0;1,0>:d    2:w               {Compacted}
(W)     shl (1|M0)               r4.1<1>:d     r25.0<0;1,0>:d    2:w               {Compacted}
(W)     shl (1|M0)               r13.0<1>:d    r1.7<0;1,0>:d     2:w               {Compacted}
(W)     shr (1|M0)               r5.0<1>:ud    r20.0<0;1,0>:ud   30:w              
(W)     mov (1|M0)               r32.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     or (1|M0)                r111.7<1>:d   r3.1<0;1,0>:d     r3.0<0;1,0>:d    {I@7}
(W)     or (1|M0)                r111.3<1>:d   r2.3<0;1,0>:d     r2.2<0;1,0>:d    {I@7}
(W)     or (1|M0)                r111.1<1>:d   r4.0<0;1,0>:d     r9.0<0;1,0>:d    {Compacted,I@7}
(W)     shr (1|M0)               r3.0<1>:ud    r18.0<0;1,0>:ud   30:w              
(W)     shl (1|M0)               r3.1<1>:d     r19.0<0;1,0>:d    2:w               {Compacted}
(W)     shr (1|M0)               r2.2<1>:ud    r22.0<0;1,0>:ud   30:w              
(W)     shl (1|M0)               r2.3<1>:d     r23.0<0;1,0>:d    2:w               {Compacted}
(W)     shr (1|M0)               r4.0<1>:ud    r24.0<0;1,0>:ud   30:w              
(W)     shr (1|M0)               r13.1<1>:ud   r1.7<0;1,0>:ud    30:w              
(W)     shl (1|M0)               r112.4<1>:d   r8.0<0;1,0>:d     2:w               {Compacted}
(W)     shl (1|M0)               r10.1<1>:d    r12.0<0;1,0>:d    2:w               {Compacted}
(W)     shr (1|M0)               r10.0<1>:ud   r11.0<0;1,0>:ud   30:w              
(W&~f0.1) sel (1|M0)             r112.6<1>:d   r13.0<0;1,0>:d    0:w              
(W)     or (1|M0)                r110.5<1>:d   r5.1<0;1,0>:d     r5.0<0;1,0>:d   
(W)     or (1|M0)                r110.7<1>:d   r3.1<0;1,0>:d     r3.0<0;1,0>:d    {I@7}
(W)     or (1|M0)                r110.3<1>:d   r2.3<0;1,0>:d     r2.2<0;1,0>:d    {I@7}
(W)     or (1|M0)                r110.1<1>:d   r4.1<0;1,0>:d     r4.0<0;1,0>:d    {Compacted,I@7}
(W)     shl (1|M0)               r8.0<1>:d     r7.0<0;1,0>:d     2:w               {Compacted}
(W)     shr (1|M0)               r13.0<1>:ud   r6.0<0;1,0>:ud    30:w              
(W)     shr (1|M0)               r5.0<1>:ud    r28.0<0;1,0>:ud   30:w              
(W)     shl (1|M0)               r5.1<1>:d     r29.0<0;1,0>:d    2:w               {Compacted}
(W)     shr (1|M0)               r3.0<1>:ud    r26.0<0;1,0>:ud   30:w              
(W)     shl (1|M0)               r3.1<1>:d     r27.0<0;1,0>:d    2:w               {Compacted}
(W)     shr (1|M0)               r2.2<1>:ud    r30.0<0;1,0>:ud   30:w              
(W)     shl (1|M0)               r2.3<1>:d     r31.0<0;1,0>:d    2:w               {Compacted}
(W)     shr (1|M0)               r4.0<1>:ud    r32.0<0;1,0>:ud   30:w              
(W)     shl (1|M0)               r4.1<1>:d     r33.0<0;1,0>:d    2:w               {Compacted}
(W)     cmp (16|M0)   (gt)f0.0   null<1>:d     r2.0<0;1,0>:d     -1:w              
        mov (16|M0)              r104.0<1>:f   0.0:f                               {Compacted}
        mov (16|M0)              r72.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r102.0<1>:f   0.0:f                               {Compacted}
        mov (16|M0)              r66.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r100.0<1>:f   0.0:f                               {Compacted}
        mov (16|M0)              r64.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r98.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r62.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r96.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r60.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r94.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r58.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r92.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r56.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r90.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r54.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r88.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r52.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r86.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r50.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r84.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r48.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r82.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r46.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r80.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r40.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r78.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r38.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r76.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r36.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r74.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r34.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r109.7<1>:d   0:w                              
(W)     shl (1|M0)               r112.2<1>:d   r11.0<0;1,0>:d    2:w               {Compacted}
(W)     shl (1|M0)               r111.6<1>:d   r6.0<0;1,0>:d     2:w               {Compacted}
(W)     shl (1|M0)               r111.4<1>:d   r14.0<0;1,0>:d    2:w               {Compacted}
(W)     shl (1|M0)               r111.2<1>:d   r16.0<0;1,0>:d    2:w               {Compacted}
(W)     shl (1|M0)               r111.0<1>:d   r18.0<0;1,0>:d    2:w               {Compacted}
(W)     shl (1|M0)               r110.6<1>:d   r20.0<0;1,0>:d    2:w               {Compacted}
(W)     shl (1|M0)               r110.4<1>:d   r22.0<0;1,0>:d    2:w               {Compacted}
(W)     shl (1|M0)               r110.2<1>:d   r24.0<0;1,0>:d    2:w               {Compacted}
(W)     shl (1|M0)               r110.0<1>:d   r26.0<0;1,0>:d    2:w               {Compacted}
(W)     shl (1|M0)               r109.4<1>:d   r28.0<0;1,0>:d    2:w               {Compacted}
(W)     shl (1|M0)               r109.2<1>:d   r30.0<0;1,0>:d    2:w               {Compacted}
(W)     shl (1|M0)               r109.0<1>:d   r32.0<0;1,0>:d    2:w               {Compacted}
(W&~f0.1) sel (1|M0)             r112.5<1>:d   r13.1<0;1,0>:d    0:w              
(W)     or (1|M0)                r112.1<1>:d   r10.1<0;1,0>:d    r10.0<0;1,0>:d   {Compacted}
(W)     or (1|M0)                r111.5<1>:d   r8.0<0;1,0>:d     r13.0<0;1,0>:d   {Compacted}
(W)     or (1|M0)                r109.3<1>:d   r5.1<0;1,0>:d     r5.0<0;1,0>:d   
(W)     or (1|M0)                r109.5<1>:d   r3.1<0;1,0>:d     r3.0<0;1,0>:d   
(W)     or (1|M0)                r109.1<1>:d   r2.3<0;1,0>:d     r2.2<0;1,0>:d   
(W)     or (1|M0)                r33.0<1>:d    r4.1<0;1,0>:d     r4.0<0;1,0>:d    {Compacted}
L2944:
(f0.0)  goto (16|M0)                         L3512                  L3512                
L2960:
(W)     addc (1|M0)              r3.0<1>:ud    r107.4<0;1,0>:ud  r109.7<0;1,0>:ud {AccWrEn}
(W)     shl (1|M0)               r2.2<1>:d     r3.0<0;1,0>:d     1:w               {Compacted,I@1}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r6.0<1>:ud    r2.2<0;1,0>:ud    r44.0<1;1,0>:ud  {AccWrEn,Compacted,I@2}
(W)     add (1|M0)               r3.1<1>:ud    r4.0<0;1,0>:ud    r107.3<0;1,0>:ud {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r7.0<1>:ud    r2.2<0;1,0>:ud    r45.0<1;1,0>:ud  {AccWrEn}
(W)     shr (1|M0)               r5.2<1>:ud    r3.0<0;1,0>:ud    31:w              
        mov (8|M8)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r5.0<1>:ud    r107.2<0;1,0>:ud  r109.7<0;1,0>:ud {AccWrEn}
(W)     shl (1|M0)               r5.3<1>:d     r3.1<0;1,0>:d     1:w               {I@6}
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shr (1|M0)               r11.0<1>:ud   r5.0<0;1,0>:ud    31:w               {I@3}
(W)     add (1|M0)               r5.1<1>:ud    r9.0<0;1,0>:ud    r107.1<0;1,0>:ud {I@2}
(W)     or (1|M0)                r2.2<1>:d     r5.3<0;1,0>:d     r5.2<0;1,0>:d   
(W)     shl (2|M0)               r3.4<1>:d     r5.0<1;1,0>:d     1:w               {Compacted,I@2}
        add3 (8|M0)              r18.0<1>:ud   r8.0<1;0>:ud      r2.2<0;0>:ud      r42.0<1>:ud      {I@2}
        addc (8|M0)              r12.0<1>:ud   r3.4<0;1,0>:ud    r44.0<1;1,0>:ud  {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r2.3<1>:d     r3.5<0;1,0>:d     r11.0<0;1,0>:d  
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r13.0<1>:ud   r3.4<0;1,0>:ud    r45.0<1;1,0>:ud  {AccWrEn}
        add3 (8|M8)              r20.0<1>:ud   r10.0<1;0>:ud     r2.2<0;0>:ud      r43.0<1>:ud     
        mov (8|M8)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        add3 (8|M0)              r4.0<1>:ud    r14.0<1;0>:ud     r2.3<0;0>:ud      r42.0<1>:ud      {I@4}
        add3 (8|M8)              r22.0<1>:ud   acc0.0<1;0>:ud    r2.3<0;0>:ud      r43.0<1>:ud     
        mov (8|M0)               r23.1<2>:ud   r18.0<1;1,0>:ud                 
        mov (8|M8)               r25.1<2>:ud   r20.0<1;1,0>:ud                  {I@5}
        mov (8|M0)               r27.1<2>:ud   r4.0<1;1,0>:ud                   {I@4}
        mov (8|M0)               r23.0<2>:d    r6.0<1;1,0>:d                   
        mov (8|M8)               r29.1<2>:ud   r22.0<1;1,0>:ud                  {I@5}
        mov (8|M8)               r25.0<2>:d    r7.0<1;1,0>:d                   
        mov (8|M0)               r27.0<2>:d    r12.0<1;1,0>:d                  
        mov (8|M8)               r29.0<2>:d    r13.0<1;1,0>:d                  
        send.ugm (16|M0)         r8       r23     null:0  0x0            0x08200B80           {A@3,$1} // wr:4+0, rd:2; load.ugm.d16u32.a64
        send.ugm (16|M0)         r10      r27     null:0  0x0            0x08200B80           {A@1,$2} // wr:4+0, rd:2; load.ugm.d16u32.a64
        mov (16|M0)              r70.0<1>:d    r8.0<2;1,0>:uw                   {$1.dst}
        mov (16|M0)              r68.0<1>:d    r10.0<2;1,0>:uw                  {$2.dst}
        shl (16|M0)              r70.0<1>:d    r70.0<1;1,0>:d    16:w               {Compacted,I@2}
        shl (16|M0)              r68.0<1>:d    r68.0<1;1,0>:d    16:w               {Compacted,I@2}
        goto (16|M0)                         L3512                  L3888                
L3512:
        join (16|M0)                         L3888                                
L3528:
(W)     addc (1|M0)              r3.0<1>:ud    r107.4<0;1,0>:ud  r109.7<0;1,0>:ud {AccWrEn}
(W)     shl (1|M0)               r2.2<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r5.0<1>:ud    r2.2<0;1,0>:ud    r107.7<0;1,0>:ud {AccWrEn,I@2}
(W)     add (1|M0)               r3.1<1>:ud    r4.0<0;1,0>:ud    r107.3<0;1,0>:ud {I@2}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r7.0<1>:ud    r107.2<0;1,0>:ud  r109.7<0;1,0>:ud {AccWrEn}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r3.3<1>:d     r7.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     add (1|M0)               r3.2<1>:ud    r8.0<0;1,0>:ud    r107.1<0;1,0>:ud {I@2}
(W)     shl (1|M0)               r5.2<1>:d     r3.1<0;1,0>:d     2:w              
(W)     shr (1|M0)               r5.3<1>:ud    r7.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r9.0<1>:ud    r3.3<0;1,0>:ud    r107.7<0;1,0>:ud {AccWrEn,I@4}
(W)     shl (1|M0)               r5.4<1>:d     r3.2<0;1,0>:d     2:w               {I@4}
(W)     or (1|M0)                r2.2<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@4}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     or (1|M0)                r2.3<1>:d     r5.4<0;1,0>:d     r5.3<0;1,0>:d    {I@3}
(W)     mov (1|M0)               r9.2<2>:d     r5.0<0;1,0>:d                   
(W)     mov (1|M0)               r4.0<2>:f     r9.0<0;1,0>:f                    {Compacted}
(W)     add3 (1|M0)              r9.3<2>:ud    r6.0<0;0>:ud      r2.2<0;0>:ud      r109.6<0>:ud     {I@4}
(W)     add3 (1|M0)              r4.1<2>:ud    r10.0<0;0>:ud     r2.3<0;0>:ud      r109.6<0>:ud     {I@3}
(W)     mov (2|M0)               r8.0<1>:ud    r9.2<1;1,0>:ud                   {I@2}
(W)     mov (2|M0)               r11.0<1>:f    r4.0<1;1,0>:f                    {Compacted,A@1}
        sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          r70      r8      null:0  0x0            0x0220D580           {$3} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     send.ugm (1|M0)          r68      r11     null:0  0x0            0x0220D580           {A@1,$4} // wr:1+0, rd:2; load.ugm.d32x16t.a64
L3888:
        join (16|M0)                         L5688                                
L3904:
(W)     addc (1|M0)              r3.0<1>:ud    r113.2<0;1,0>:ud  r109.7<0;1,0>:ud {AccWrEn}
(W)     add (1|M0)               r109.7<1>:d   r109.7<0;1,0>:d   16:w              
(W)     shl (1|M0)               r2.2<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r5.0<1>:ud    r2.2<0;1,0>:ud    r113.0<0;1,0>:ud {AccWrEn,I@2}
(W)     add (1|M0)               r2.2<1>:ud    r4.0<0;1,0>:ud    r113.1<0;1,0>:ud {I@2}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r7.0<1>:ud    r5.0<0;1,0>:ud    r112.6<0;1,0>:ud {AccWrEn,I@3}
(W)     shr (1|M0)               r2.3<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     shl (1|M0)               r5.1<1>:d     r2.2<0;1,0>:d     2:w               {I@4}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$3.src}
(W)     addc (1|M0)              r9.0<1>:ud    r5.0<0;1,0>:ud    r112.4<0;1,0>:ud {AccWrEn}
(W)     or (1|M0)                r6.1<1>:d     r5.1<0;1,0>:d     r2.3<0;1,0>:d    {I@3}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r11.0<1>:ud   r5.0<0;1,0>:ud    r112.2<0;1,0>:ud {AccWrEn,$4.src}
(W)     add3 (1|M0)              r7.1<1>:ud    r6.0<0;0>:ud      r6.1<0;0>:ud      r112.7<0>:ud     {I@3}
(W)     mov (1|M0)               r12.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r13.0<1>:ud   r5.0<0;1,0>:ud    r112.0<0;1,0>:ud {AccWrEn}
(W)     mov (1|M0)               r7.4<2>:d     r7.0<0;1,0>:d                   
(W)     add3 (1|M0)              r7.5<2>:ud    r8.0<0;0>:ud      r7.1<0;0>:ud      r112.5<0>:ud     {I@4}
(W)     mov (1|M0)               r14.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r15.0<1>:ud   r5.0<0;1,0>:ud    r111.6<0;1,0>:ud {AccWrEn}
(W)     mov (1|M0)               r11.2<2>:d    r11.0<0;1,0>:d                  
(W)     add3 (1|M0)              r11.3<2>:ud   r12.0<0;0>:ud     r7.1<0;0>:ud      r112.1<0>:ud     {I@7}
(W)     mov (2|M0)               r6.0<1>:ud    r7.4<1;1,0>:ud                   {I@5}
(W)     mov (1|M0)               r16.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r17.0<1>:ud   r5.0<0;1,0>:ud    r111.4<0;1,0>:ud {AccWrEn}
(W)     add3 (1|M0)              r9.3<2>:ud    r10.0<0;0>:ud     r7.1<0;0>:ud      r112.3<0>:ud    
(W)     add3 (1|M0)              r2.3<2>:ud    r16.0<0;0>:ud     r7.1<0;0>:ud      r111.5<0>:ud     {I@3}
(W)     mov (1|M0)               r18.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r2.4<2>:d     r17.0<0;1,0>:d                   {I@4}
(W)     send.ugm (1|M0)          r16      r6      null:0  0x0            0x0220D580           {A@1,$5} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (2|M0)               r10.0<1>:ud   r11.2<1;1,0>:ud                 
(W)     addc (1|M0)              r19.0<1>:ud   r5.0<0;1,0>:ud    r111.2<0;1,0>:ud {AccWrEn}
(W)     add3 (1|M0)              r2.5<2>:ud    r18.0<0;0>:ud     r7.1<0;0>:ud      r111.3<0>:ud    
(W)     mov (1|M0)               r2.6<2>:d     r19.0<0;1,0>:d                   {I@2}
(W)     send.ugm (1|M0)          r18      r10     null:0  0x0            0x0220D580           {A@1,$6} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (1|M0)               r20.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r5.0<0;1,0>:d                   
(W)     mov (1|M0)               r9.2<2>:d     r9.0<0;1,0>:d                   
(W)     mov (1|M0)               r7.3<2>:d     r7.1<0;1,0>:d                   
(W)     mov (1|M0)               r3.0<2>:f     r13.0<0;1,0>:f                   {Compacted}
(W)     add3 (1|M0)              r3.1<2>:ud    r14.0<0;0>:ud     r7.1<0;0>:ud      r111.7<0>:ud    
(W)     mov (1|M0)               r2.2<2>:d     r15.0<0;1,0>:d                  
(W)     add3 (1|M0)              r2.7<2>:ud    r20.0<0;0>:ud     r7.1<0;0>:ud      r111.1<0>:ud     {I@6}
(W)     mov (2|M0)               r8.0<1>:ud    r9.2<1;1,0>:ud                   {I@5}
(W)     mov (2|M0)               r4.0<1>:ud    r7.2<1;1,0>:ud                   {I@5}
(W)     mov (2|M0)               r14.0<1>:ud   r2.4<1;1,0>:ud                  
(W)     mov (2|M0)               r12.0<1>:f    r3.0<1;1,0>:f                    {Compacted,A@1}
(W)     mov (2|M0)               r13.0<1>:ud   r2.2<1;1,0>:ud                   {I@5}
(W)     mov (2|M0)               r15.0<1>:ud   r2.6<1;1,0>:ud                   {I@5}
(W)     send.ugm (1|M0)          r23      r8      null:0  0x0            0x0220D580           {A@5,$7} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     send.ugm (1|M0)          r21      r4      null:0  0x0            0x0220D580           {A@4,$8} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     send.ugm (1|M0)          r29      r14     null:0  0x0            0x0220D580           {A@3,$9} // wr:1+0, rd:2; load.ugm.d32x16t.a64
        sync.nop                             null                             {Compacted,F@1}
(W)     send.ugm (1|M0)          r25      r12     null:0  0x0            0x0220D580           {$10} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     send.ugm (1|M0)          r27      r13     null:0  0x0            0x0220D580           {A@2,$11} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     send.ugm (1|M0)          r31      r15     null:0  0x0            0x0220D580           {A@1,$12} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     addc (1|M0)              r3.0<1>:ud    r5.0<0;1,0>:ud    r111.0<0;1,0>:ud {AccWrEn}
(W)     cmp (16|M0)   (lt)f0.1   null<1>:d     r109.7<0;1,0>:ud  r1.7<0;1,0>:ud  
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$8.src}
(W)     addc (1|M0)              r6.0<1>:ud    r5.0<0;1,0>:ud    r110.6<0;1,0>:ud {AccWrEn,$5.src}
(W)     mov (1|M0)               r2.2<2>:d     r3.0<0;1,0>:d                    {I@4}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r8.0<1>:ud    r5.0<0;1,0>:ud    r110.4<0;1,0>:ud {AccWrEn,$7.src}
(W)     add3 (1|M0)              r2.3<2>:ud    r4.0<0;0>:ud      r7.1<0;0>:ud      r110.7<0>:ud     {I@5}
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r10.0<1>:ud   r5.0<0;1,0>:ud    r110.2<0;1,0>:ud {AccWrEn,$6.src}
(W)     mov (1|M0)               r2.4<2>:d     r6.0<0;1,0>:d                    {I@7}
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r12.0<1>:ud   r5.0<0;1,0>:ud    r110.0<0;1,0>:ud {AccWrEn,$10.src}
(W)     add3 (1|M0)              r2.5<2>:ud    r7.0<0;0>:ud      r7.1<0;0>:ud      r110.5<0>:ud     {I@7}
(W)     mov (1|M0)               r13.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted,$11.src}
(W)     addc (1|M0)              r14.0<1>:ud   r5.0<0;1,0>:ud    r109.4<0;1,0>:ud {AccWrEn,$9.src}
(W)     mov (1|M0)               r2.6<2>:d     r8.0<0;1,0>:d                    {I@7}
(W)     mov (1|M0)               r15.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted,$12.src}
(W)     add3 (1|M0)              r2.7<2>:ud    r9.0<0;0>:ud      r7.1<0;0>:ud      r110.3<0>:ud     {I@7}
(W)     mov (1|M0)               r10.2<2>:d    r10.0<0;1,0>:d                   {I@7}
(W)     add3 (1|M0)              r10.3<2>:ud   r11.0<0;0>:ud     r7.1<0;0>:ud      r110.1<0>:ud     {I@7}
(W)     mov (1|M0)               r12.2<2>:d    r12.0<0;1,0>:d                   {I@7}
(W)     add3 (1|M0)              r12.3<2>:ud   r13.0<0;0>:ud     r7.1<0;0>:ud      r109.5<0>:ud     {I@7}
        sync.nop                             null                             {Compacted,$5.dst}
        mad (16|M0)              r36.0<1>:f    r36.0<1;0>:f      r16.0<1;0>:f      r70.0<1>:f       {Compacted,$3.dst}
        mad (16|M0)              r76.0<1>:f    r76.0<1;0>:f      r16.0<1;0>:f      r68.0<1>:f       {Compacted,$4.dst}
(W)     addc (1|M0)              r16.0<1>:ud   r5.0<0;1,0>:ud    r109.2<0;1,0>:ud {AccWrEn,F@1}
(W)     add3 (1|M0)              r5.1<2>:ud    r15.0<0;0>:ud     r7.1<0;0>:ud      r109.3<0>:ud     {I@7}
(W)     mov (1|M0)               r17.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        mad (16|M0)              r40.0<1>:f    r40.0<1;0>:f      r18.0<1;0>:f      r70.0<1>:f       {Compacted,$6.dst}
        mad (16|M0)              r80.0<1>:f    r80.0<1;0>:f      r18.0<1;0>:f      r68.0<1>:f       {Compacted}
(W)     addc (1|M0)              r18.0<1>:ud   r5.0<0;1,0>:ud    r109.0<0;1,0>:ud {AccWrEn,F@1}
(W)     mov (1|M0)               r4.0<2>:f     r16.0<0;1,0>:f                   {Compacted,I@4}
(W)     mov (1|M0)               r19.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r4.1<2>:ud    r17.0<0;0>:ud     r7.1<0;0>:ud      r109.1<0>:ud     {I@3}
(W)     mov (1|M0)               r5.0<2>:f     r14.0<0;1,0>:f                   {Compacted,I@3}
(W)     mov (1|M0)               r3.0<2>:f     r18.0<0;1,0>:f                   {Compacted}
(W)     add3 (1|M0)              r3.1<2>:ud    r19.0<0;0>:ud     r7.1<0;0>:ud      r33.0<0>:ud      {I@2}
(W)     mov (2|M0)               r6.0<1>:ud    r2.2<1;1,0>:ud                  
(W)     mov (2|M0)               r8.0<1>:ud    r2.4<1;1,0>:ud                  
(W)     mov (2|M0)               r9.0<1>:ud    r2.6<1;1,0>:ud                  
(W)     mov (2|M0)               r11.0<1>:ud   r10.2<1;1,0>:ud                 
(W)     mov (2|M0)               r13.0<1>:ud   r12.2<1;1,0>:ud                 
(W)     mov (2|M0)               r15.0<1>:f    r4.0<1;1,0>:f                    {Compacted,A@3}
(W)     mov (2|M0)               r20.0<1>:f    r5.0<1;1,0>:f                    {Compacted,F@3}
(W)     mov (2|M0)               r14.0<1>:f    r3.0<1;1,0>:f                    {Compacted,A@3}
(W)     send.ugm (1|M0)          r16      r8      null:0  0x0            0x0220D580           {A@4,$13} // wr:1+0, rd:2; load.ugm.d32x16t.a64
        sync.nop                             null                             {Compacted,I@2}
(W)     send.ugm (1|M0)          r18      r11     null:0  0x0            0x0220D580           {$14} // wr:1+0, rd:2; load.ugm.d32x16t.a64
        mad (16|M0)              r38.0<1>:f    r38.0<1;0>:f      r23.0<1;0>:f      r70.0<1>:f       {Compacted,$7.dst}
        mad (16|M0)              r78.0<1>:f    r78.0<1;0>:f      r23.0<1;0>:f      r68.0<1>:f       {Compacted}
(W)     send.ugm (1|M0)          r23      r9      null:0  0x0            0x0220D580           {A@1,$15} // wr:1+0, rd:2; load.ugm.d32x16t.a64
        mad (16|M0)              r34.0<1>:f    r34.0<1;0>:f      r21.0<1;0>:f      r70.0<1>:f       {Compacted,$8.dst}
        mad (16|M0)              r74.0<1>:f    r74.0<1;0>:f      r21.0<1;0>:f      r68.0<1>:f       {Compacted}
(W)     send.ugm (1|M0)          r21      r6      null:0  0x0            0x0220D580           {A@1,$0} // wr:1+0, rd:2; load.ugm.d32x16t.a64
        mad (16|M0)              r50.0<1>:f    r50.0<1;0>:f      r29.0<1;0>:f      r70.0<1>:f       {Compacted,$9.dst}
        mad (16|M0)              r86.0<1>:f    r86.0<1;0>:f      r29.0<1;0>:f      r68.0<1>:f       {Compacted}
(W)     send.ugm (1|M0)          r29      r15     null:0  0x0            0x0220D580           {A@1,$1} // wr:1+0, rd:2; load.ugm.d32x16t.a64
        mad (16|M0)              r46.0<1>:f    r46.0<1;0>:f      r25.0<1;0>:f      r70.0<1>:f       {Compacted,$10.dst}
        mad (16|M0)              r82.0<1>:f    r82.0<1;0>:f      r25.0<1;0>:f      r68.0<1>:f       {Compacted}
(W)     send.ugm (1|M0)          r25      r13     null:0  0x0            0x0220D580           {A@1,$2} // wr:1+0, rd:2; load.ugm.d32x16t.a64
        mad (16|M0)              r48.0<1>:f    r48.0<1;0>:f      r27.0<1;0>:f      r70.0<1>:f       {Compacted,$11.dst}
        mad (16|M0)              r84.0<1>:f    r84.0<1;0>:f      r27.0<1;0>:f      r68.0<1>:f       {Compacted}
(W)     send.ugm (1|M0)          r27      r20     null:0  0x0            0x0220D580           {A@1,$5} // wr:1+0, rd:2; load.ugm.d32x16t.a64
        mad (16|M0)              r52.0<1>:f    r52.0<1;0>:f      r31.0<1;0>:f      r70.0<1>:f       {Compacted,$12.dst}
        mad (16|M0)              r88.0<1>:f    r88.0<1;0>:f      r31.0<1;0>:f      r68.0<1>:f       {Compacted}
(W)     send.ugm (1|M0)          r31      r14     null:0  0x0            0x0220D580           {A@1,$6} // wr:1+0, rd:2; load.ugm.d32x16t.a64
        mad (16|M0)              r56.0<1>:f    r56.0<1;0>:f      r16.0<1;0>:f      r70.0<1>:f       {Compacted,$13.dst}
        mad (16|M0)              r92.0<1>:f    r92.0<1;0>:f      r16.0<1;0>:f      r68.0<1>:f       {Compacted}
        mad (16|M0)              r60.0<1>:f    r60.0<1;0>:f      r18.0<1;0>:f      r70.0<1>:f       {Compacted,$14.dst}
        mad (16|M0)              r96.0<1>:f    r96.0<1;0>:f      r18.0<1;0>:f      r68.0<1>:f       {Compacted}
        mad (16|M0)              r58.0<1>:f    r58.0<1;0>:f      r23.0<1;0>:f      r70.0<1>:f       {Compacted,$15.dst}
        mad (16|M0)              r94.0<1>:f    r94.0<1;0>:f      r23.0<1;0>:f      r68.0<1>:f       {Compacted}
        mad (16|M0)              r54.0<1>:f    r54.0<1;0>:f      r21.0<1;0>:f      r70.0<1>:f       {Compacted,$0.dst}
        mad (16|M0)              r90.0<1>:f    r90.0<1;0>:f      r21.0<1;0>:f      r68.0<1>:f       {Compacted}
        mad (16|M0)              r66.0<1>:f    r66.0<1;0>:f      r29.0<1;0>:f      r70.0<1>:f       {Compacted,$1.dst}
        mad (16|M0)              r102.0<1>:f   r102.0<1;0>:f     r29.0<1;0>:f      r68.0<1>:f       {Compacted}
        mad (16|M0)              r62.0<1>:f    r62.0<1;0>:f      r25.0<1;0>:f      r70.0<1>:f       {Compacted,$2.dst}
        mad (16|M0)              r98.0<1>:f    r98.0<1;0>:f      r25.0<1;0>:f      r68.0<1>:f       {Compacted}
        mad (16|M0)              r64.0<1>:f    r64.0<1;0>:f      r27.0<1;0>:f      r70.0<1>:f       {Compacted,$5.dst}
        mad (16|M0)              r100.0<1>:f   r100.0<1;0>:f     r27.0<1;0>:f      r68.0<1>:f       {Compacted}
        mad (16|M0)              r72.0<1>:f    r72.0<1;0>:f      r31.0<1;0>:f      r70.0<1>:f       {Compacted,$6.dst}
        mad (16|M0)              r104.0<1>:f   r104.0<1;0>:f     r31.0<1;0>:f      r68.0<1>:f       {Compacted}
(f0.1)  goto.b (16|M0)                       L5688                  L2944                
L5688:
        join (16|M0)                         L17952                                
L5704:
(W)     mov (16|M0)              r4.0<1>:f     0.0:f                               {Compacted}
        mov (16|M0)              r4.0<1>:f     r34.0<1;1,0>:f                   {Compacted}
        cmp (16|M0)   (eq)f1.0   null<1>:w     r108.0<1;1,0>:w   0:w              
(W)     add (8|M0)               r6.0<1>:f     r4.0<1;1,0>:f     r5.0<1;1,0>:f    {Compacted,F@1}
(W)     shl (1|M0)               r2.2<1>:d     r107.6<0;1,0>:d   2:w              
(W)     mov (4|M0)               r7.0<1>:ud    r6.4<1;1,0>:ud                   {F@1}
(f1.0)  cmp (16|M0)   (ne)f1.0   null<1>:d     r1.6<0;1,0>:d     r107.5<0;1,0>:d 
(W)     addc (1|M0)              r113.0<1>:ud  r2.2<0;1,0>:ud    r1.4<0;1,0>:ud   {AccWrEn,I@3}
        sync.nop                             null                             {Compacted,$3.src}
(W)     add (4|M0)               r8.0<1>:f     r6.0<1;1,0>:f     r7.0<1;1,0>:f    {I@3}
(W)     shr (1|M0)               r2.3<1>:ud    r107.6<0;1,0>:ud  30:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r8.4<1>:f     r8.0<0;1,0>:f     r8.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r8.5<1>:f     r8.1<0;1,0>:f     r8.3<0;1,0>:f   
(W)     add3 (1|M0)              r12.1<1>:ud   r3.0<0;0>:ud      r2.3<0;0>:ud      r1.5<0>:ud       {I@1}
(W)     add (1|M0)               r10.0<1>:f    r8.4<0;1,0>:f     r8.5<0;1,0>:f    {F@1}
(~f1.0) goto (16|M0)                         L6088                  L6088                
L5936:
(W)     mul (1|M0)               acc0.0<1>:ud  r107.5<0;1,0>:ud  r2.2<0;1,0>:uw  
(W)     mach (1|M0)              r4.0<1>:ud    r107.5<0;1,0>:ud  r2.1<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r2.4<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r2.2<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.3<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r6.0<1>:ud    r113.0<0;1,0>:ud  r2.2<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r5.0<1>:d     r2.4<0;1,0>:d     r2.3<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r8.0<2>:f     r6.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r8.1<2>:ud    r7.0<0;0>:ud      r12.1<0;0>:ud     r5.0<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r8      r10:1   0x0            0x02008584           {A@1,$7} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L6088:
        join (16|M0)                         L17952                                
L6104:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                             
        mov (16|M0)              r3.0<1>:ud    r36.0<1;1,0>:ud                 
        cmp (16|M0)   (eq)f0.1   null<1>:w     r108.0<1;1,0>:w   0:w              
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,I@2}
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
(f0.1)  cmp (16|M0)   (gt)f0.1   null<1>:d     r107.0<0;1,0>:ud  0x1:uw             
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.2<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.3<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r12.0<1>:f    r2.2<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(~f0.1) goto (16|M0)                         L6440                  L6440                
L6272:
(W)     add (1|M0)               r2.2<1>:d     r107.5<0;1,0>:d   1:w               {F@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.2<0;1,0>:ud    r2.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.2<0;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r113.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$7.src}
(W)     mov (1|M0)               r10.0<2>:f    r7.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r10.1<2>:ud   r8.0<0;0>:ud      r12.1<0;0>:ud     r6.0<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r10     r12:1   0x0            0x02008584           {A@1,$8} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L6440:
        join (16|M0)                         L17952                                
L6456:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                             
        mov (16|M0)              r3.0<1>:ud    r38.0<1;1,0>:ud                 
        cmp (16|M0)   (eq)f0.0   null<1>:w     r108.0<1;1,0>:w   0:w              
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,I@2}
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
(f0.0)  cmp (16|M0)   (gt)f0.0   null<1>:d     r107.0<0;1,0>:ud  0x2:uw             
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.2<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.3<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
        sync.nop                             null                             {Compacted,$8.src}
(W)     add (1|M0)               r12.0<1>:f    r2.2<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(~f0.0) goto (16|M0)                         L6800                  L6800                
L6632:
(W)     add (1|M0)               r2.2<1>:d     r107.5<0;1,0>:d   2:w               {F@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.2<0;1,0>:ud    r2.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.2<0;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r113.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$7.src}
(W)     mov (1|M0)               r10.0<2>:f    r7.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r10.1<2>:ud   r8.0<0;0>:ud      r12.1<0;0>:ud     r6.0<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r10     r12:1   0x0            0x02008584           {A@1,$9} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L6800:
        join (16|M0)                         L17952                                
L6816:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                             
        mov (16|M0)              r3.0<1>:ud    r40.0<1;1,0>:ud                 
        cmp (16|M0)   (eq)f1.1   null<1>:w     r108.0<1;1,0>:w   0:w              
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,I@2}
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
(f1.1)  cmp (16|M0)   (gt)f1.1   null<1>:d     r107.0<0;1,0>:ud  0x3:uw             
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.2<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.3<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
        sync.nop                             null                             {Compacted,$9.src}
(W)     add (1|M0)               r12.0<1>:f    r2.2<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(~f1.1) goto (16|M0)                         L7160                  L7160                
L6992:
(W)     add (1|M0)               r2.2<1>:d     r107.5<0;1,0>:d   3:w               {F@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.2<0;1,0>:ud    r2.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.2<0;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r113.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$7.src}
(W)     mov (1|M0)               r10.0<2>:f    r7.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r10.1<2>:ud   r8.0<0;0>:ud      r12.1<0;0>:ud     r6.0<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r10     r12:1   0x0            0x02008584           {A@1,$10} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L7160:
        join (16|M0)                         L17952                                
L7176:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                             
        mov (16|M0)              r3.0<1>:ud    r46.0<1;1,0>:ud                 
        cmp (16|M0)   (eq)f1.0   null<1>:w     r108.0<1;1,0>:w   0:w              
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,I@2}
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
(f1.0)  cmp (16|M0)   (gt)f1.0   null<1>:d     r107.0<0;1,0>:ud  0x4:uw             
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.2<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.3<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
        sync.nop                             null                             {Compacted,$10.src}
(W)     add (1|M0)               r12.0<1>:f    r2.2<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(~f1.0) goto (16|M0)                         L7520                  L7520                
L7352:
(W)     add (1|M0)               r2.2<1>:d     r107.5<0;1,0>:d   4:w               {F@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.2<0;1,0>:ud    r2.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.2<0;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r113.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$7.src}
(W)     mov (1|M0)               r10.0<2>:f    r7.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r10.1<2>:ud   r8.0<0;0>:ud      r12.1<0;0>:ud     r6.0<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r10     r12:1   0x0            0x02008584           {A@1,$11} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L7520:
        join (16|M0)                         L17952                                
L7536:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                             
        mov (16|M0)              r3.0<1>:ud    r48.0<1;1,0>:ud                 
        cmp (16|M0)   (eq)f0.1   null<1>:w     r108.0<1;1,0>:w   0:w              
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,I@2}
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
(f0.1)  cmp (16|M0)   (gt)f0.1   null<1>:d     r107.0<0;1,0>:ud  0x5:uw             
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.2<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.3<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
        sync.nop                             null                             {Compacted,$11.src}
(W)     add (1|M0)               r12.0<1>:f    r2.2<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(~f0.1) goto (16|M0)                         L7880                  L7880                
L7712:
(W)     add (1|M0)               r2.2<1>:d     r107.5<0;1,0>:d   5:w               {F@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.2<0;1,0>:ud    r2.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.2<0;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r113.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$7.src}
(W)     mov (1|M0)               r10.0<2>:f    r7.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r10.1<2>:ud   r8.0<0;0>:ud      r12.1<0;0>:ud     r6.0<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r10     r12:1   0x0            0x02008584           {A@1,$12} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L7880:
        join (16|M0)                         L17952                                
L7896:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                             
        mov (16|M0)              r3.0<1>:ud    r50.0<1;1,0>:ud                 
        cmp (16|M0)   (eq)f0.0   null<1>:w     r108.0<1;1,0>:w   0:w              
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,I@2}
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
(f0.0)  cmp (16|M0)   (gt)f0.0   null<1>:d     r107.0<0;1,0>:ud  0x6:uw             
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.2<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.3<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
        sync.nop                             null                             {Compacted,$12.src}
(W)     add (1|M0)               r12.0<1>:f    r2.2<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(~f0.0) goto (16|M0)                         L8240                  L8240                
L8072:
(W)     add (1|M0)               r2.2<1>:d     r107.5<0;1,0>:d   6:w               {F@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.2<0;1,0>:ud    r2.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.2<0;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r113.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$7.src}
(W)     mov (1|M0)               r10.0<2>:f    r7.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r10.1<2>:ud   r8.0<0;0>:ud      r12.1<0;0>:ud     r6.0<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r10     r12:1   0x0            0x02008584           {A@1,$13} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L8240:
        join (16|M0)                         L17952                                
L8256:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                             
        mov (16|M0)              r3.0<1>:ud    r52.0<1;1,0>:ud                 
        cmp (16|M0)   (eq)f1.1   null<1>:w     r108.0<1;1,0>:w   0:w              
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,I@2}
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
(f1.1)  cmp (16|M0)   (gt)f1.1   null<1>:d     r107.0<0;1,0>:ud  0x7:uw             
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.2<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.3<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
        sync.nop                             null                             {Compacted,$13.src}
(W)     add (1|M0)               r12.0<1>:f    r2.2<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(~f1.1) goto (16|M0)                         L8600                  L8600                
L8432:
(W)     add (1|M0)               r2.2<1>:d     r107.5<0;1,0>:d   7:w               {F@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.2<0;1,0>:ud    r2.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.2<0;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r113.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$7.src}
(W)     mov (1|M0)               r10.0<2>:f    r7.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r10.1<2>:ud   r8.0<0;0>:ud      r12.1<0;0>:ud     r6.0<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r10     r12:1   0x0            0x02008584           {A@1,$14} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L8600:
        join (16|M0)                         L17952                                
L8616:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                             
        mov (16|M0)              r3.0<1>:ud    r54.0<1;1,0>:ud                 
        cmp (16|M0)   (eq)f1.0   null<1>:w     r108.0<1;1,0>:w   0:w              
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,I@2}
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
(f1.0)  cmp (16|M0)   (gt)f1.0   null<1>:d     r107.0<0;1,0>:ud  0x8:uw             
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.2<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.3<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
        sync.nop                             null                             {Compacted,$14.src}
(W)     add (1|M0)               r12.0<1>:f    r2.2<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(~f1.0) goto (16|M0)                         L8960                  L8960                
L8792:
(W)     add (1|M0)               r2.2<1>:d     r107.5<0;1,0>:d   8:w               {F@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.2<0;1,0>:ud    r2.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.2<0;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r113.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$7.src}
(W)     mov (1|M0)               r10.0<2>:f    r7.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r10.1<2>:ud   r8.0<0;0>:ud      r12.1<0;0>:ud     r6.0<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r10     r12:1   0x0            0x02008584           {A@1,$15} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L8960:
        join (16|M0)                         L17952                                
L8976:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                             
        mov (16|M0)              r3.0<1>:ud    r56.0<1;1,0>:ud                 
        cmp (16|M0)   (eq)f0.1   null<1>:w     r108.0<1;1,0>:w   0:w              
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,I@2}
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
(f0.1)  cmp (16|M0)   (gt)f0.1   null<1>:d     r107.0<0;1,0>:ud  0x9:uw             
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.2<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.3<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
        sync.nop                             null                             {Compacted,$15.src}
(W)     add (1|M0)               r12.0<1>:f    r2.2<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(~f0.1) goto (16|M0)                         L9320                  L9320                
L9152:
(W)     add (1|M0)               r2.2<1>:d     r107.5<0;1,0>:d   9:w               {F@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.2<0;1,0>:ud    r2.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.2<0;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r113.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$7.src}
(W)     mov (1|M0)               r10.0<2>:f    r7.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r10.1<2>:ud   r8.0<0;0>:ud      r12.1<0;0>:ud     r6.0<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r10     r12:1   0x0            0x02008584           {A@1,$0} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L9320:
        join (16|M0)                         L17952                                
L9336:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                             
        mov (16|M0)              r3.0<1>:ud    r58.0<1;1,0>:ud                 
        cmp (16|M0)   (eq)f0.0   null<1>:w     r108.0<1;1,0>:w   0:w              
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,I@2}
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
(f0.0)  cmp (16|M0)   (gt)f0.0   null<1>:d     r107.0<0;1,0>:ud  0xA:uw             
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.2<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.3<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
        sync.nop                             null                             {Compacted,$0.src}
(W)     add (1|M0)               r12.0<1>:f    r2.2<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(~f0.0) goto (16|M0)                         L9680                  L9680                
L9512:
(W)     add (1|M0)               r2.2<1>:d     r107.5<0;1,0>:d   10:w               {F@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.2<0;1,0>:ud    r2.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.2<0;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r113.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$7.src}
(W)     mov (1|M0)               r10.0<2>:f    r7.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r10.1<2>:ud   r8.0<0;0>:ud      r12.1<0;0>:ud     r6.0<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r10     r12:1   0x0            0x02008584           {A@1,$1} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L9680:
        join (16|M0)                         L17952                                
L9696:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                             
        mov (16|M0)              r3.0<1>:ud    r60.0<1;1,0>:ud                 
        cmp (16|M0)   (eq)f1.1   null<1>:w     r108.0<1;1,0>:w   0:w              
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,I@2}
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
(f1.1)  cmp (16|M0)   (gt)f1.1   null<1>:d     r107.0<0;1,0>:ud  0xB:uw             
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.2<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.3<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
        sync.nop                             null                             {Compacted,$1.src}
(W)     add (1|M0)               r12.0<1>:f    r2.2<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(~f1.1) goto (16|M0)                         L10040                  L10040                
L9872:
(W)     add (1|M0)               r2.2<1>:d     r107.5<0;1,0>:d   11:w               {F@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.2<0;1,0>:ud    r2.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.2<0;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r113.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$7.src}
(W)     mov (1|M0)               r10.0<2>:f    r7.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r10.1<2>:ud   r8.0<0;0>:ud      r12.1<0;0>:ud     r6.0<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r10     r12:1   0x0            0x02008584           {A@1,$2} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L10040:
        join (16|M0)                         L17952                                
L10056:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                             
        mov (16|M0)              r3.0<1>:ud    r62.0<1;1,0>:ud                 
        cmp (16|M0)   (eq)f1.0   null<1>:w     r108.0<1;1,0>:w   0:w              
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,I@2}
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
(f1.0)  cmp (16|M0)   (gt)f1.0   null<1>:d     r107.0<0;1,0>:ud  0xC:uw             
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.2<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.3<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
        sync.nop                             null                             {Compacted,$2.src}
(W)     add (1|M0)               r12.0<1>:f    r2.2<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(~f1.0) goto (16|M0)                         L10400                  L10400                
L10232:
(W)     add (1|M0)               r2.2<1>:d     r107.5<0;1,0>:d   12:w               {F@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.2<0;1,0>:ud    r2.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.2<0;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r113.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$7.src}
(W)     mov (1|M0)               r10.0<2>:f    r7.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r10.1<2>:ud   r8.0<0;0>:ud      r12.1<0;0>:ud     r6.0<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r10     r12:1   0x0            0x02008584           {A@1,$3} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L10400:
        join (16|M0)                         L17952                                
L10416:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                             
        mov (16|M0)              r3.0<1>:ud    r64.0<1;1,0>:ud                 
        cmp (16|M0)   (eq)f0.1   null<1>:w     r108.0<1;1,0>:w   0:w              
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,I@2}
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
(f0.1)  cmp (16|M0)   (gt)f0.1   null<1>:d     r107.0<0;1,0>:ud  0xD:uw             
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.2<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.3<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
        sync.nop                             null                             {Compacted,$3.src}
(W)     add (1|M0)               r12.0<1>:f    r2.2<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(~f0.1) goto (16|M0)                         L10760                  L10760                
L10592:
(W)     add (1|M0)               r2.2<1>:d     r107.5<0;1,0>:d   13:w               {F@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.2<0;1,0>:ud    r2.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.2<0;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r113.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$7.src}
(W)     mov (1|M0)               r10.0<2>:f    r7.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r10.1<2>:ud   r8.0<0;0>:ud      r12.1<0;0>:ud     r6.0<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r10     r12:1   0x0            0x02008584           {A@1,$5} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L10760:
        join (16|M0)                         L17952                                
L10776:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                             
        mov (16|M0)              r3.0<1>:ud    r66.0<1;1,0>:ud                 
        cmp (16|M0)   (eq)f0.0   null<1>:w     r108.0<1;1,0>:w   0:w              
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,I@2}
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
(f0.0)  cmp (16|M0)   (gt)f0.0   null<1>:d     r107.0<0;1,0>:ud  0xE:uw             
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.2<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.3<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
        sync.nop                             null                             {Compacted,$5.src}
(W)     add (1|M0)               r12.0<1>:f    r2.2<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(~f0.0) goto (16|M0)                         L11120                  L11120                
L10952:
(W)     add (1|M0)               r2.2<1>:d     r107.5<0;1,0>:d   14:w               {F@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.2<0;1,0>:ud    r2.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.2<0;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r113.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$7.src}
(W)     mov (1|M0)               r10.0<2>:f    r7.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r10.1<2>:ud   r8.0<0;0>:ud      r12.1<0;0>:ud     r6.0<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r10     r12:1   0x0            0x02008584           {A@1,$6} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L11120:
        join (16|M0)                         L17952                                
L11136:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                             
        mov (16|M0)              r3.0<1>:ud    r72.0<1;1,0>:ud                 
        cmp (16|M0)   (eq)f1.1   null<1>:w     r108.0<1;1,0>:w   0:w              
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,I@2}
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
(f1.1)  cmp (16|M0)   (gt)f1.1   null<1>:d     r107.0<0;1,0>:ud  0xF:uw             
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.2<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.3<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
        sync.nop                             null                             {Compacted,$6.src}
(W)     add (1|M0)               r12.0<1>:f    r2.2<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(~f1.1) goto (16|M0)                         L11480                  L11480                
L11312:
(W)     add (1|M0)               r2.2<1>:d     r107.5<0;1,0>:d   15:w               {F@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.2<0;1,0>:ud    r2.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.2<0;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r113.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$7.src}
(W)     mov (1|M0)               r10.0<2>:f    r7.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r10.1<2>:ud   r8.0<0;0>:ud      r12.1<0;0>:ud     r6.0<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r10     r12:1   0x0            0x02008584           {A@1,$8} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L11480:
        join (16|M0)                         L17952                                
L11496:
(W)     cmp (16|M0)   (lt)f1.0   null<1>:d     r113.4<0;1,0>:ud  r113.3<0;1,0>:ud
(W)     mov (1|M0)               r2.4<1>:hf    0x1:hf                             
(W)     mov (16|M0)              r6.0<1>:f     0.0:f                               {Compacted}
(f1.0)  sel (16|M0)              r4.0<1>:uw    r2.4<0;1,0>:uw    0x0:uw              {Compacted,F@2}
(W)     cmp (16|M0)   (lt)f1.0   null<1>:d     r113.4<0;1,0>:ud  r113.3<0;1,0>:ud
        mov (16|M0)              r6.0<1>:f     r74.0<1;1,0>:f                   {Compacted}
        sync.nop                             null                             {Compacted,$7.src}
(W)     add (8|M0)               r8.0<1>:f     r6.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,F@1}
(f1.0)  cmp (16|M0)   (eq)f1.0   null<1>:w     r108.0<1;1,0>:w   0:w              
        cmp (16|M0)   (eq)f0.0   null<1>:w     r108.0<1;1,0>:w   0:w              
(W)     mov (4|M0)               r9.0<1>:ud    r8.4<1;1,0>:ud                   {F@1}
(W)     addc (1|M0)              r113.0<1>:ud  r113.0<0;1,0>:ud  0x4:ud              {AccWrEn}
(f1.0)  cmp (16|M0)   (ne)f1.0   null<1>:d     r1.6<0;1,0>:d     r107.5<0;1,0>:d 
        sync.nop                             null                             {Compacted,$8.src}
(W)     add (4|M0)               r10.0<1>:f    r8.0<1;1,0>:f     r9.0<1;1,0>:f    {I@3}
(f0.0)  sel (16|M0)              acc2.0<1>:uw  r2.4<0;1,0>:uw    0x0:uw             
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r10.4<1>:f    r10.0<0;1,0>:f    r10.2<0;1,0>:f   {F@1}
(W)     add (1|M0)               r10.5<1>:f    r10.1<0;1,0>:f    r10.3<0;1,0>:f  
        and (16|M0)   (ne)f0.0   null<1>:uw    acc2.0<1;1,0>:uw  r4.0<1;1,0>:uw  
(W)     add (1|M0)               r107.1<1>:ud  r5.0<0;1,0>:ud    r12.1<0;1,0>:ud  {I@2}
(W)     add (1|M0)               r10.0<1>:f    r10.4<0;1,0>:f    r10.5<0;1,0>:f   {F@1}
(~f1.0) goto (16|M0)                         L11960                  L11960                
L11808:
(W)     mul (1|M0)               acc0.0<1>:ud  r107.5<0;1,0>:ud  r2.2<0;1,0>:uw  
(W)     mach (1|M0)              r4.0<1>:ud    r107.5<0;1,0>:ud  r2.1<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r2.4<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r2.2<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.3<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r6.0<1>:ud    r113.0<0;1,0>:ud  r2.2<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r5.0<1>:d     r2.4<0;1,0>:d     r2.3<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r8.0<2>:f     r6.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r8.1<2>:ud    r7.0<0;0>:ud      r107.1<0;0>:ud    r5.0<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r8      r10:1   0x0            0x02008584           {A@1,$9} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L11960:
        join (16|M0)                         L17952                                
L11976:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                             
(W)     cmp (16|M0)   (gt)f0.1   null<1>:d     r107.0<0;1,0>:ud  0x1:uw             
        mov (16|M0)              r3.0<1>:f     r76.0<1;1,0>:f                   {Compacted,I@2}
(W)     mov (1|M0)               r8.0<1>:uw    0x1:uw                              {$9.src}
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,F@1}
(f0.1)  sel (16|M0)              acc0.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw              {I@1}
(f0.0)  sel (16|M0)              acc2.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw             
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
        and (16|M0)   (ne)f1.1   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.2<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.3<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r12.0<1>:f    r2.2<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(~f1.1) goto (16|M0)                         L12352                  L12352                
L12184:
(W)     add (1|M0)               r2.2<1>:d     r107.5<0;1,0>:d   1:w               {F@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.2<0;1,0>:ud    r2.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.2<0;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r113.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r10.0<2>:f    r7.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r10.1<2>:ud   r8.0<0;0>:ud      r107.1<0;0>:ud    r6.0<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r10     r12:1   0x0            0x02008584           {A@1,$10} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L12352:
        join (16|M0)                         L17952                                
L12368:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                             
(W)     cmp (16|M0)   (gt)f1.1   null<1>:d     r107.0<0;1,0>:ud  0x2:uw             
        mov (16|M0)              r3.0<1>:f     r78.0<1;1,0>:f                   {Compacted,I@2}
(W)     mov (1|M0)               r8.0<1>:uw    0x1:uw                             
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,F@1}
(f1.1)  sel (16|M0)              acc0.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw              {I@1}
(f0.0)  sel (16|M0)              acc2.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw             
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
        and (16|M0)   (ne)f1.0   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.2<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.3<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
        sync.nop                             null                             {Compacted,$10.src}
(W)     add (1|M0)               r12.0<1>:f    r2.2<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(~f1.0) goto (16|M0)                         L12752                  L12752                
L12584:
(W)     add (1|M0)               r2.2<1>:d     r107.5<0;1,0>:d   2:w               {F@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.2<0;1,0>:ud    r2.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.2<0;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r113.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r10.0<2>:f    r7.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r10.1<2>:ud   r8.0<0;0>:ud      r107.1<0;0>:ud    r6.0<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r10     r12:1   0x0            0x02008584           {A@1,$11} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L12752:
        join (16|M0)                         L17952                                
L12768:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                             
(W)     cmp (16|M0)   (gt)f1.0   null<1>:d     r107.0<0;1,0>:ud  0x3:uw             
        mov (16|M0)              r3.0<1>:f     r80.0<1;1,0>:f                   {Compacted,I@2}
(W)     mov (1|M0)               r8.0<1>:uw    0x1:uw                             
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,F@1}
(f1.0)  sel (16|M0)              acc0.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw              {I@1}
(f0.0)  sel (16|M0)              acc2.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw             
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
        and (16|M0)   (ne)f0.1   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.2<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.3<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
        sync.nop                             null                             {Compacted,$11.src}
(W)     add (1|M0)               r12.0<1>:f    r2.2<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(~f0.1) goto (16|M0)                         L13152                  L13152                
L12984:
(W)     add (1|M0)               r2.2<1>:d     r107.5<0;1,0>:d   3:w               {F@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.2<0;1,0>:ud    r2.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.2<0;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r113.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r10.0<2>:f    r7.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r10.1<2>:ud   r8.0<0;0>:ud      r107.1<0;0>:ud    r6.0<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r10     r12:1   0x0            0x02008584           {A@1,$12} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L13152:
        join (16|M0)                         L17952                                
L13168:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                             
(W)     cmp (16|M0)   (gt)f0.1   null<1>:d     r107.0<0;1,0>:ud  0x4:uw             
        mov (16|M0)              r3.0<1>:f     r82.0<1;1,0>:f                   {Compacted,I@2}
(W)     mov (1|M0)               r8.0<1>:uw    0x1:uw                             
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,F@1}
(f0.1)  sel (16|M0)              acc0.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw              {I@1}
(f0.0)  sel (16|M0)              acc2.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw             
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
        and (16|M0)   (ne)f1.1   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.2<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.3<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
        sync.nop                             null                             {Compacted,$12.src}
(W)     add (1|M0)               r12.0<1>:f    r2.2<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(~f1.1) goto (16|M0)                         L13552                  L13552                
L13384:
(W)     add (1|M0)               r2.2<1>:d     r107.5<0;1,0>:d   4:w               {F@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.2<0;1,0>:ud    r2.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.2<0;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r113.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r10.0<2>:f    r7.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r10.1<2>:ud   r8.0<0;0>:ud      r107.1<0;0>:ud    r6.0<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r10     r12:1   0x0            0x02008584           {A@1,$13} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L13552:
        join (16|M0)                         L17952                                
L13568:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                             
(W)     cmp (16|M0)   (gt)f1.1   null<1>:d     r107.0<0;1,0>:ud  0x5:uw             
        mov (16|M0)              r3.0<1>:f     r84.0<1;1,0>:f                   {Compacted,I@2}
(W)     mov (1|M0)               r8.0<1>:uw    0x1:uw                             
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,F@1}
(f1.1)  sel (16|M0)              acc0.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw              {I@1}
(f0.0)  sel (16|M0)              acc2.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw             
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
        and (16|M0)   (ne)f1.0   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.2<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.3<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
        sync.nop                             null                             {Compacted,$13.src}
(W)     add (1|M0)               r12.0<1>:f    r2.2<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(~f1.0) goto (16|M0)                         L13952                  L13952                
L13784:
(W)     add (1|M0)               r2.2<1>:d     r107.5<0;1,0>:d   5:w               {F@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.2<0;1,0>:ud    r2.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.2<0;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r113.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r10.0<2>:f    r7.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r10.1<2>:ud   r8.0<0;0>:ud      r107.1<0;0>:ud    r6.0<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r10     r12:1   0x0            0x02008584           {A@1,$14} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L13952:
        join (16|M0)                         L17952                                
L13968:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                             
(W)     cmp (16|M0)   (gt)f1.0   null<1>:d     r107.0<0;1,0>:ud  0x6:uw             
        mov (16|M0)              r3.0<1>:f     r86.0<1;1,0>:f                   {Compacted,I@2}
(W)     mov (1|M0)               r8.0<1>:uw    0x1:uw                             
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,F@1}
(f1.0)  sel (16|M0)              acc0.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw              {I@1}
(f0.0)  sel (16|M0)              acc2.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw             
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
        and (16|M0)   (ne)f0.1   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.2<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.3<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
        sync.nop                             null                             {Compacted,$14.src}
(W)     add (1|M0)               r12.0<1>:f    r2.2<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(~f0.1) goto (16|M0)                         L14352                  L14352                
L14184:
(W)     add (1|M0)               r2.2<1>:d     r107.5<0;1,0>:d   6:w               {F@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.2<0;1,0>:ud    r2.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.2<0;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r113.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r10.0<2>:f    r7.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r10.1<2>:ud   r8.0<0;0>:ud      r107.1<0;0>:ud    r6.0<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r10     r12:1   0x0            0x02008584           {A@1,$15} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L14352:
        join (16|M0)                         L17952                                
L14368:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                             
(W)     cmp (16|M0)   (gt)f0.1   null<1>:d     r107.0<0;1,0>:ud  0x7:uw             
        mov (16|M0)              r3.0<1>:f     r88.0<1;1,0>:f                   {Compacted,I@2}
(W)     mov (1|M0)               r8.0<1>:uw    0x1:uw                             
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,F@1}
(f0.1)  sel (16|M0)              acc0.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw              {I@1}
(f0.0)  sel (16|M0)              acc2.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw             
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
        and (16|M0)   (ne)f1.1   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.2<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.3<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
        sync.nop                             null                             {Compacted,$15.src}
(W)     add (1|M0)               r12.0<1>:f    r2.2<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(~f1.1) goto (16|M0)                         L14752                  L14752                
L14584:
(W)     add (1|M0)               r2.2<1>:d     r107.5<0;1,0>:d   7:w               {F@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.2<0;1,0>:ud    r2.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.2<0;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r113.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r10.0<2>:f    r7.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r10.1<2>:ud   r8.0<0;0>:ud      r107.1<0;0>:ud    r6.0<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r10     r12:1   0x0            0x02008584           {A@1,$0} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L14752:
        join (16|M0)                         L17952                                
L14768:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                             
(W)     cmp (16|M0)   (gt)f1.1   null<1>:d     r107.0<0;1,0>:ud  0x8:uw             
        mov (16|M0)              r3.0<1>:f     r90.0<1;1,0>:f                   {Compacted,I@2}
(W)     mov (1|M0)               r8.0<1>:uw    0x1:uw                             
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,F@1}
(f1.1)  sel (16|M0)              acc0.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw              {I@1}
(f0.0)  sel (16|M0)              acc2.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw             
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
        and (16|M0)   (ne)f1.0   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.2<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.3<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
        sync.nop                             null                             {Compacted,$0.src}
(W)     add (1|M0)               r12.0<1>:f    r2.2<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(~f1.0) goto (16|M0)                         L15152                  L15152                
L14984:
(W)     add (1|M0)               r2.2<1>:d     r107.5<0;1,0>:d   8:w               {F@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.2<0;1,0>:ud    r2.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.2<0;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r113.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r10.0<2>:f    r7.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r10.1<2>:ud   r8.0<0;0>:ud      r107.1<0;0>:ud    r6.0<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r10     r12:1   0x0            0x02008584           {A@1,$1} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L15152:
        join (16|M0)                         L17952                                
L15168:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                             
(W)     cmp (16|M0)   (gt)f1.0   null<1>:d     r107.0<0;1,0>:ud  0x9:uw             
        mov (16|M0)              r3.0<1>:f     r92.0<1;1,0>:f                   {Compacted,I@2}
(W)     mov (1|M0)               r8.0<1>:uw    0x1:uw                             
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,F@1}
(f1.0)  sel (16|M0)              acc0.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw              {I@1}
(f0.0)  sel (16|M0)              acc2.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw             
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
        and (16|M0)   (ne)f0.1   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.2<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.3<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
        sync.nop                             null                             {Compacted,$1.src}
(W)     add (1|M0)               r12.0<1>:f    r2.2<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(~f0.1) goto (16|M0)                         L15552                  L15552                
L15384:
(W)     add (1|M0)               r2.2<1>:d     r107.5<0;1,0>:d   9:w               {F@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.2<0;1,0>:ud    r2.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.2<0;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r113.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r10.0<2>:f    r7.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r10.1<2>:ud   r8.0<0;0>:ud      r107.1<0;0>:ud    r6.0<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r10     r12:1   0x0            0x02008584           {A@1,$2} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L15552:
        join (16|M0)                         L17952                                
L15568:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                             
(W)     cmp (16|M0)   (gt)f0.1   null<1>:d     r107.0<0;1,0>:ud  0xA:uw             
        mov (16|M0)              r3.0<1>:f     r94.0<1;1,0>:f                   {Compacted,I@2}
(W)     mov (1|M0)               r8.0<1>:uw    0x1:uw                             
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,F@1}
(f0.1)  sel (16|M0)              acc0.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw              {I@1}
(f0.0)  sel (16|M0)              acc2.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw             
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
        and (16|M0)   (ne)f1.1   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.2<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.3<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
        sync.nop                             null                             {Compacted,$2.src}
(W)     add (1|M0)               r12.0<1>:f    r2.2<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(~f1.1) goto (16|M0)                         L15952                  L15952                
L15784:
(W)     add (1|M0)               r2.2<1>:d     r107.5<0;1,0>:d   10:w               {F@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.2<0;1,0>:ud    r2.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.2<0;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r113.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r10.0<2>:f    r7.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r10.1<2>:ud   r8.0<0;0>:ud      r107.1<0;0>:ud    r6.0<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r10     r12:1   0x0            0x02008584           {A@1,$3} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L15952:
        join (16|M0)                         L17952                                
L15968:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                             
(W)     cmp (16|M0)   (gt)f1.1   null<1>:d     r107.0<0;1,0>:ud  0xB:uw             
        mov (16|M0)              r3.0<1>:f     r96.0<1;1,0>:f                   {Compacted,I@2}
(W)     mov (1|M0)               r8.0<1>:uw    0x1:uw                             
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,F@1}
(f1.1)  sel (16|M0)              acc0.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw              {I@1}
(f0.0)  sel (16|M0)              acc2.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw             
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
        and (16|M0)   (ne)f1.0   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.2<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.3<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
        sync.nop                             null                             {Compacted,$3.src}
(W)     add (1|M0)               r12.0<1>:f    r2.2<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(~f1.0) goto (16|M0)                         L16352                  L16352                
L16184:
(W)     add (1|M0)               r2.2<1>:d     r107.5<0;1,0>:d   11:w               {F@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.2<0;1,0>:ud    r2.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.2<0;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r113.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r10.0<2>:f    r7.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r10.1<2>:ud   r8.0<0;0>:ud      r107.1<0;0>:ud    r6.0<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r10     r12:1   0x0            0x02008584           {A@1,$5} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L16352:
        join (16|M0)                         L17952                                
L16368:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                             
(W)     cmp (16|M0)   (gt)f1.0   null<1>:d     r107.0<0;1,0>:ud  0xC:uw             
        mov (16|M0)              r3.0<1>:f     r98.0<1;1,0>:f                   {Compacted,I@2}
(W)     mov (1|M0)               r8.0<1>:uw    0x1:uw                             
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,F@1}
(f1.0)  sel (16|M0)              acc0.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw              {I@1}
(f0.0)  sel (16|M0)              acc2.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw             
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
        and (16|M0)   (ne)f0.1   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.2<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.3<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
        sync.nop                             null                             {Compacted,$5.src}
(W)     add (1|M0)               r12.0<1>:f    r2.2<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(~f0.1) goto (16|M0)                         L16752                  L16752                
L16584:
(W)     add (1|M0)               r2.2<1>:d     r107.5<0;1,0>:d   12:w               {F@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.2<0;1,0>:ud    r2.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.2<0;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r113.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r10.0<2>:f    r7.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r10.1<2>:ud   r8.0<0;0>:ud      r107.1<0;0>:ud    r6.0<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r10     r12:1   0x0            0x02008584           {A@1,$6} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L16752:
        join (16|M0)                         L17952                                
L16768:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                             
(W)     cmp (16|M0)   (gt)f0.1   null<1>:d     r107.0<0;1,0>:ud  0xD:uw             
        mov (16|M0)              r3.0<1>:f     r100.0<1;1,0>:f                  {Compacted,I@2}
(W)     mov (1|M0)               r8.0<1>:uw    0x1:uw                             
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,F@1}
(f0.1)  sel (16|M0)              acc0.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw              {I@1}
(f0.0)  sel (16|M0)              acc2.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw             
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
        and (16|M0)   (ne)f1.1   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.2<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.3<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
        sync.nop                             null                             {Compacted,$6.src}
(W)     add (1|M0)               r12.0<1>:f    r2.2<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(~f1.1) goto (16|M0)                         L17152                  L17152                
L16984:
(W)     add (1|M0)               r2.2<1>:d     r107.5<0;1,0>:d   13:w               {F@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.2<0;1,0>:ud    r2.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.2<0;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r113.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r10.0<2>:f    r7.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r10.1<2>:ud   r8.0<0;0>:ud      r107.1<0;0>:ud    r6.0<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r10     r12:1   0x0            0x02008584           {A@1,$7} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L17152:
        join (16|M0)                         L17952                                
L17168:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                             
(W)     cmp (16|M0)   (gt)f1.1   null<1>:d     r107.0<0;1,0>:ud  0xE:uw             
        mov (16|M0)              r3.0<1>:f     r102.0<1;1,0>:f                  {Compacted,I@2}
(W)     mov (1|M0)               r8.0<1>:uw    0x1:uw                             
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,F@1}
(f1.1)  sel (16|M0)              acc0.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw              {I@1}
(f0.0)  sel (16|M0)              acc2.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw             
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
        and (16|M0)   (ne)f1.0   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.2<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.3<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
        sync.nop                             null                             {Compacted,$7.src}
(W)     add (1|M0)               r12.0<1>:f    r2.2<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(~f1.0) goto (16|M0)                         L17552                  L17552                
L17384:
(W)     add (1|M0)               r2.2<1>:d     r107.5<0;1,0>:d   14:w               {F@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.2<0;1,0>:ud    r2.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.2<0;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r113.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r10.0<2>:f    r7.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r10.1<2>:ud   r8.0<0;0>:ud      r107.1<0;0>:ud    r6.0<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r10     r12:1   0x0            0x02008584           {A@1,$8} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L17552:
        join (16|M0)                         L17952                                
L17568:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                             
(W)     cmp (16|M0)   (gt)f1.0   null<1>:d     r107.0<0;1,0>:ud  0xF:uw             
        mov (16|M0)              r3.0<1>:f     r104.0<1;1,0>:f                  {Compacted,I@2}
(W)     mov (1|M0)               r8.0<1>:uw    0x1:uw                             
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,F@1}
(f1.0)  sel (16|M0)              acc0.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw              {I@1}
(f0.0)  sel (16|M0)              acc2.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw             
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
        and (16|M0)   (ne)f0.1   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.2<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.3<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
        sync.nop                             null                             {Compacted,$8.src}
(W)     add (1|M0)               r12.0<1>:f    r2.2<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(~f0.1) goto (16|M0)                         L17952                  L17952                
L17784:
(W)     add (1|M0)               r2.2<1>:d     r107.5<0;1,0>:d   15:w               {F@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.2<0;1,0>:ud    r2.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.2<0;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r113.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r10.0<2>:f    r7.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r10.1<2>:ud   r8.0<0;0>:ud      r107.1<0;0>:ud    r6.0<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r10     r12:1   0x0            0x02008584           {A@1,$9} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L17952:
        join (16|M0)                         L17968                                
L17968:
(W)     mov (8|M0)               r127.0<1>:f   r106.0<1;1,0>:f                  {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L17992:
(W)     mov (16|M0)              null<1>:ud    0xC997082:ud                             
(W)     mov (16|M0)              null<1>:ud    0x8A6F5D33:ud                             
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
