// Variant block4 (compiled, not hand-edited): one 128-byte block read for the low nibbles and one 64-byte read for the top bits per block, in place of a read2 and a read per half.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r36.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     shl (1|M0)               r2.1<1>:d     r36.1<0;1,0>:d    4:w               {Compacted,A@1}
(W)     add (1|M0)               r37.0<1>:d    r36.8<0;1,0>:ub   r2.1<0;1,0>:d    {I@1}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r37.0<0;1,0>:ud   r1.7<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L14896                  L14896                
L168:
(W)     shr (1|M0)               r37.1<1>:ud   r1.6<0;1,0>:ud    8:w              
(W)     mov (8|M0)               r39.0<1>:w    0x76543210:v                              
(W)     mul (1|M0)               acc0.0<1>:ud  r37.0<0;1,0>:ud   r37.2<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r37.0<0;1,0>:ud   r37.1<0;1,0>:ud  {AccWrEn}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r37.1<0;1,0>:d    0:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               r2.1<1>:d     r4.0<0;1,0>:d     0xD4:uw              {I@3}
(W)     mul (1|M0)               acc0.0<1>:ud  r3.0<0;1,0>:ud    0xD4:uw              {I@2}
(W)     mach (1|M0)              r6.0<1>:ud    r3.0<0;1,0>:ud    0xD4:ud              {AccWrEn}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r7.0<1>:d     r6.0<0;1,0>:d     r2.1<0;1,0>:d    {Compacted,I@2}
(W)     addc (1|M0)              r41.0<1>:ud   r5.0<0;1,0>:ud    r1.2<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r37.2<1>:ud   r8.0<0;0>:ud      r7.0<0;0>:ud      r1.3<0>:ud       {I@1}
(~f0.0) goto (8|M0)                          L488                  L488                
L376:
        mov (8|M0)               r42.0<1>:ud   0x0:ud                             
        mov (8|M0)               r43.0<1>:ud   0x0:ud                             
        mov (8|M0)               r44.0<1>:ud   0x0:ud                             
        mov (8|M0)               r45.0<1>:ud   0x0:ud                             
        mov (8|M0)               r46.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r47.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r48.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r49.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L488                  L12584                
L488:
        join (8|M0)                          L12584                                
L504:
        shl (8|M0)               r4.0<1>:d     r39.0<1;1,0>:uw   4:w              
        shl (8|M0)               r3.0<1>:d     r39.0<1;1,0>:uw   1:w              
        addc (8|M0)              r52.0<1>:ud   r1.0<0;1,0>:ud    r4.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        and (8|M0)               r50.0<1>:d    r3.0<1;1,0>:d     24:w               {Compacted,I@2}
        add (8|M0)               r54.0<1>:ud   acc0.0<1;1,0>:ud  r1.1<0;1,0>:ud  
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
(W)     mov (1|M0)               r41.2<1>:d    r4.0<0;1,0>:d                   
(W)     mov (1|M0)               r55.3<1>:uw   f0.0<0;1,0>:uw                  
(W)     mach (1|M0)              r4.0<1>:ud    r1.6<0;1,0>:ud    0x1C:ud              {AccWrEn}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r2.0<0;1,0>:ud    0x4:uw             
(W)     mov (1|M0)               r39.4<1>:ud   r3.0<0;1,0>:ud                  
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r37.3<1>:d    r1.6<0;1,0>:d     3:w              
(W)     shr (1|M0)               r37.4<1>:ud   r1.6<0;1,0>:ud    29:w              
(W)     shl (1|M0)               r37.5<1>:d    r1.6<0;1,0>:d     4:w              
(W)     shr (1|M0)               r37.6<1>:ud   r1.6<0;1,0>:ud    28:w              
(W)     shl (1|M0)               r37.7<1>:d    r1.6<0;1,0>:d     2:w              
(W)     shr (1|M0)               r41.1<1>:ud   r1.6<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r55.0<1>:f    0xF0F0F0F:f                              
        mov (8|M0)               r42.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r43.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r44.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r45.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r46.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r47.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r48.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r49.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r41.6<1>:d    0:w                              
(W)     mov (1|M0)               r41.7<1>:d    r41.0<0;1,0>:d                  
        xor (8|M0)               r51.0<1>:d    r50.0<1;1,0>:d    16:w               {Compacted}
(W)     mov (1|M0)               r41.3<1>:d    r6.0<0;1,0>:d                   
(W)     mov (1|M0)               r39.5<1>:ud   r5.0<0;1,0>:ud                  
(W)     mov (1|M0)               r55.2<1>:uw   f1.1<0;1,0>:uw                  
(W)     mov (1|M0)               r41.4<1>:d    r8.0<0;1,0>:d                   
(W)     mov (1|M0)               r39.6<1>:ud   r7.0<0;1,0>:ud                  
(W)     mov (1|M0)               r53.14<1>:uw  f1.0<0;1,0>:uw                   {Compacted}
(W)     mov (1|M0)               r53.13<1>:uw  f0.1<0;1,0>:uw                  
(W)     mov (1|M0)               r41.5<1>:d    r4.0<0;1,0>:d                   
(W)     mov (1|M0)               r53.12<1>:uw  f0.0<0;1,0>:uw                   {Compacted}
(W)     mov (1|M0)               r39.7<1>:ud   r3.0<0;1,0>:ud                  
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r2.0<0;1,0>:ud    0x5:uw             
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r2.0<0;1,0>:ud    0x6:uw             
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r2.0<0;1,0>:ud    0x7:uw             
L1264:
(W)     addc (1|M0)              r3.0<1>:ud    r41.7<0;1,0>:ud   0xD0:ud              {AccWrEn}
(W)     mov (1|M0)               r2.4<2>:d     r41.7<0;1,0>:d                  
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r5.0<1>:ud    r41.7<0;1,0>:ud   0xC0:ud              {AccWrEn}
(W)     mov (1|M0)               r2.5<2>:d     r37.2<0;1,0>:d                  
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r7.0<1>:ud    r41.7<0;1,0>:ud   0x80:ud              {AccWrEn}
(W)     mov (2|M0)               r10.0<1>:ud   r2.4<1;1,0>:ud                   {I@3}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r2.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add (1|M0)               r2.3<2>:ud    r8.0<0;1,0>:ud    r37.2<0;1,0>:ud  {I@2}
(W)     send.ugm (1|M0)          r60      r10     null:0  0x0            0x0240E580           {$1} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     mov (2|M0)               r9.0<1>:ud    r2.2<1;1,0>:ud                   {I@1}
(W)     mov (1|M0)               r12.0<2>:f    r5.0<0;1,0>:f                    {Compacted}
        sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          r56      r9      null:0  0x0            0x0220D580           {$2} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     add (1|M0)               r12.1<2>:ud   r6.0<0;1,0>:ud    r37.2<0;1,0>:ud 
(W)     mov (1|M0)               r14.0<2>:f    r3.0<0;1,0>:f                    {Compacted}
(W)     send.ugm (1|M0)          r53      r12     null:0  0x0            0x0210B580           {A@1,$3} // wr:1+0, rd:1; load.ugm.d32x4t.a64
(W)     add (1|M0)               r14.1<2>:ud   r4.0<0;1,0>:ud    r37.2<0;1,0>:ud 
(W)     shl (1|M0)               r2.1<1>:d     r41.6<0;1,0>:d    8:w              
(W)     send.ugm (1|M0)          r8       r14     null:0  0x0            0x04100B80           {A@1,$4} // wr:2+0, rd:1; load.ugm.d16u32.a64
(W)     mov (1|M0)               f1.1<1>:uw    r55.3<0;1,0>:uw                 
(W)     shl (1|M0)               r2.2<1>:d     r2.1<0;1,0>:d     2:w               {I@2}
(W)     shr (1|M0)               r8.1<1>:ud    r2.1<0;1,0>:ud    30:w               {$4.dst}
        addc (8|M0)              r58.0<1>:ud   r52.0<1;1,0>:ud   r2.2<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        add3 (8|M0)              r59.0<1>:ud   acc0.0<1;0>:ud    r54.0<1;0>:ud     r8.1<0>:ud       {I@2}
        shr (8|M0)               acc0.0<1>:ud  r60.0<1;1,0>:ud   4:w               {$1.dst}
        shr (8|M0)               acc2.0<1>:ud  r61.0<1;1,0>:ud   4:w              
        shl (8|M0)               r13.0<1>:d    r56.0<1;1,0>:d    4:w               {Compacted,$2.dst}
        shl (8|M0)               r16.0<1>:d    r56.0<1;1,0>:d    2:w               {Compacted}
        shr (8|M0)               r17.0<1>:ud   r56.0<1;1,0>:ud   2:w              
        and (8|M0)               r9.0<1>:d     r56.0<1;1,0>:d    808464432:d              
        and (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    808464432:d               {I@4}
        and (8|M0)               r16.0<1>:d    r16.0<1;1,0>:d    808464432:d               {I@4}
        and (8|M0)               r17.0<1>:d    r17.0<1;1,0>:d    808464432:d               {I@4}
        bfn.0xF8 (8|M0)          r9.0<1>:ud    acc0.0<1;0>:ud    r55.0<0;0>:ud     r9.0<1>:ud       {I@4} // s0&s1|s2
        bfn.0xF8 (8|M0)          r4.0<1>:ud    r60.0<1;0>:ud     r55.0<0;0>:ud     r13.0<1>:ud      {I@4} // s0&s1|s2
        bfn.0xF8 (8|M0)          r3.0<1>:ud    r61.0<1;0>:ud     r55.0<0;0>:ud     r16.0<1>:ud      {I@4} // s0&s1|s2
        bfn.0xF8 (8|M0)          r17.0<1>:ud   acc2.0<1;0>:ud    r55.0<0;0>:ud     r17.0<1>:ud      {I@4} // s0&s1|s2
        add (8|M0)               acc0.0<1>:d   r9.0<1;1,0>:d     1616928864:d               {I@4}
        add (8|M0)               acc2.0<1>:d   r4.0<1;1,0>:d     1616928864:d               {I@4}
        add (8|M0)               r10.0<1>:d    r3.0<1;1,0>:d     1616928864:d               {I@4}
        add (8|M0)               r17.0<1>:d    r17.0<1;1,0>:d    1616928864:d               {I@4}
        shr (8|M0)               r15.0<1>:ud   r53.1<0;1,0>:ud   r50.0<1;1,0>:d   {$3.dst}
        shr (8|M0)               r7.0<1>:ud    r53.0<0;1,0>:ud   r50.0<1;1,0>:d  
        shr (8|M0)               r6.0<1>:ud    r53.0<0;1,0>:ud   r51.0<1;1,0>:d  
        xor (8|M0)               r13.0<1>:d    acc0.0<1;1,0>:d   -2139062144:d              
        shr (8|M0)               r4.0<1>:ud    r53.1<0;1,0>:ud   r51.0<1;1,0>:d  
        xor (8|M0)               r11.0<1>:d    acc2.0<1;1,0>:d   -2139062144:d              
        xor (8|M0)               r12.0<1>:d    r10.0<1;1,0>:d    -2139062144:d               {I@7}
        xor (8|M0)               r14.0<1>:d    r17.0<1;1,0>:d    -2139062144:d               {I@7}
(W)     mov (1|M0)               r53.4<1>:f    r8.0<0;1,0>:hf                  
        mov (8|M0)               r3.0<1>:f     r7.0<4;1,0>:b                    {I@7}
        mov (8|M0)               r16.0<1>:f    r6.0<4;1,0>:b                    {I@6}
        mov (8|M0)               r22.0<4>:ub   r13.1<4;1,0>:ub                  {I@5}
        mov (8|M0)               r5.0<1>:f     r15.0<4;1,0>:b                  
        mov (8|M0)               r10.0<1>:f    r4.0<4;1,0>:b                    {A@3}
        mov (8|M0)               r9.0<4>:ub    r11.1<4;1,0>:ub                 
        mov (8|M0)               r18.0<4>:ub   r11.3<4;1,0>:ub                 
        mov (8|M0)               r17.0<4>:ub   r11.2<4;1,0>:ub                 
        mov (8|M0)               r19.0<4>:ub   r12.1<4;1,0>:ub                 
        mov (8|M0)               r20.0<4>:ub   r12.2<4;1,0>:ub                 
        mov (8|M0)               r21.0<4>:ub   r12.3<4;1,0>:ub                 
        mov (8|M0)               r23.0<4>:ub   r14.3<4;1,0>:ub                  {I@7}
        mov (8|M0)               r7.0<4>:ub    r13.2<4;1,0>:ub                  {F@4}
        mov (8|M0)               r6.0<4>:ub    r13.3<4;1,0>:ub                  {F@3}
        mov (8|M0)               r15.0<4>:ub   r14.1<4;1,0>:ub                  {F@2}
        mov (8|M0)               r4.0<4>:ub    r14.2<4;1,0>:ub                  {F@1}
        mov (8|M0)               r74.0<1>:f    r13.0<4;1,0>:b                  
        mov (8|M0)               r67.0<1>:f    r11.0<4;1,0>:b                  
        mov (8|M0)               r69.0<1>:f    r12.0<4;1,0>:b                  
        mov (8|M0)               r79.0<1>:f    r14.0<4;1,0>:b                  
        mul (8|M0)               r66.0<1>:f    r53.4<0;1,0>:f    r3.0<1;1,0>:f    {Compacted}
        mul (8|M0)               r64.0<1>:f    r53.4<0;1,0>:f    r16.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r75.0<1>:f    r22.0<4;1,0>:b                  
        mul (8|M0)               r65.0<1>:f    r53.4<0;1,0>:f    r5.0<1;1,0>:f    {Compacted}
        mul (8|M0)               r72.0<1>:f    r53.4<0;1,0>:f    r10.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r80.0<1>:f    r9.0<4;1,0>:b                    {I@7}
        mov (8|M0)               r68.0<1>:f    r18.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r76.0<1>:f    r17.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r70.0<1>:f    r19.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r71.0<1>:f    r20.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r73.0<1>:f    r21.0<4;1,0>:b                   {I@6}
        mov (8|M0)               r83.0<1>:f    r23.0<4;1,0>:b                   {I@5}
        mov (8|M0)               r77.0<1>:f    r7.0<4;1,0>:b                    {I@4}
        mov (8|M0)               r78.0<1>:f    r6.0<4;1,0>:b                    {I@3}
        mov (8|M0)               r81.0<1>:f    r15.0<4;1,0>:b                   {I@2}
        mov (8|M0)               r82.0<1>:f    r4.0<4;1,0>:b                    {I@1}
(f1.1)  goto (8|M0)                          L3096                  L3096                
L2600:
        addc (8|M0)              r3.0<1>:ud    r58.0<1;1,0>:ud   0x80:ud              {AccWrEn,Compacted}
        mov (8|M0)               r4.0<2>:d     r58.0<1;1,0>:d                   {F@1}
        mov (8|M0)               r4.1<2>:d     r59.0<1;1,0>:d                  
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r7.0<1>:ud    r58.0<1;1,0>:ud   0x100:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r8       r4      null:0  0x0            0x04403580           {A@3,$5} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r12.1<2>:ud   r6.0<1;1,0>:ud    r59.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r12.0<2>:d    r3.0<1;1,0>:d                   
        addc (8|M0)              r15.0<1>:ud   r58.0<1;1,0>:ud   0x180:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r16      r12     null:0  0x0            0x04403580           {A@2,$6} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r20.1<2>:ud   r14.0<1;1,0>:ud   r59.0<1;1,0>:ud  {Compacted}
        mov (8|M0)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r20.0<2>:d    r7.0<1;1,0>:d                   
        add (8|M0)               r28.1<2>:ud   r22.0<1;1,0>:ud   r59.0<1;1,0>:ud  {Compacted,I@2}
        send.ugm (8|M0)          r24      r20     null:0  0x0            0x04403580           {A@2,$7} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r28.0<2>:d    r15.0<1;1,0>:d                  
        send.ugm (8|M0)          r32      r28     null:0  0x0            0x04403580           {A@1,$8} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mul (8|M0)               acc0.0<1>:f   r11.0<1;1,0>:f    r68.0<1;1,0>:f   {Compacted,$5.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r10.0<1;0>:f      r76.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r9.0<1;0>:f       r80.0<1>:f      
        mul (8|M0)               acc1.0<1>:f   r19.0<1;1,0>:f    r73.0<1;1,0>:f   {Compacted,$6.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r8.0<1;0>:f       r67.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r18.0<1;0>:f      r71.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   r49.0<1;0>:f      acc0.0<1;0>:f     r66.0<1>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r17.0<1;0>:f      r70.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r27.0<1;1,0>:f    r78.0<1;1,0>:f   {Compacted,$7.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r16.0<1;0>:f      r69.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r26.0<1;0>:f      r77.0<1>:f      
        mul (8|M0)               acc3.0<1>:f   r35.0<1;1,0>:f    r83.0<1;1,0>:f   {Compacted,$8.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r25.0<1;0>:f      r75.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r34.0<1;0>:f      r82.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r64.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r24.0<1;0>:f      r74.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     r33.0<1;0>:f      r81.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r65.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r32.0<1;0>:f      r79.0<1>:f      
        mad (8|M0)               r49.0<1>:f    acc0.0<1;0>:f     acc1.0<1;0>:f     r72.0<1>:f      
L3096:
        join (8|M0)                          L12584                                
L3112:
(W)     mov (1|M0)               f1.1<1>:uw    r55.2<0;1,0>:uw                 
(~f1.1) goto (8|M0)                          L3664                  L3664                
L3144:
        addc (8|M0)              r3.0<1>:ud    r58.0<1;1,0>:ud   r37.7<0;1,0>:ud  {AccWrEn,Compacted,A@1}
        add3 (8|M0)              r4.0<1>:ud    acc0.0<1;0>:ud    r59.0<1;0>:ud     r41.1<0>:ud     
        addc (8|M0)              r5.0<1>:ud    r3.0<1;1,0>:ud    0x80:ud              {AccWrEn,Compacted,I@2}
        mov (8|M0)               r6.0<2>:d     r3.0<1;1,0>:d                   
        mov (8|M0)               r6.1<2>:d     r4.0<1;1,0>:d                    {I@3}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r9.0<1>:ud    r3.0<1;1,0>:ud    0x100:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r12      r6      null:0  0x0            0x04403580           {A@3,$9} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r10.1<2>:ud   r8.0<1;1,0>:ud    r4.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r10.0<2>:d    r5.0<1;1,0>:d                   
        addc (8|M0)              r17.0<1>:ud   r3.0<1;1,0>:ud    0x180:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r20      r10     null:0  0x0            0x04403580           {A@2,$10} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r18.1<2>:ud   r16.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r18.0<2>:d    r9.0<1;1,0>:d                   
        add (8|M0)               r26.1<2>:ud   r24.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,I@2}
        send.ugm (8|M0)          r28      r18     null:0  0x0            0x04403580           {A@2,$11} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r26.0<2>:d    r17.0<1;1,0>:d                  
        send.ugm (8|M0)          r32      r26     null:0  0x0            0x04403580           {A@1,$12} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mul (8|M0)               acc0.0<1>:f   r15.0<1;1,0>:f    r68.0<1;1,0>:f   {Compacted,$9.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r14.0<1;0>:f      r76.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r13.0<1;0>:f      r80.0<1>:f      
        mul (8|M0)               acc1.0<1>:f   r23.0<1;1,0>:f    r73.0<1;1,0>:f   {Compacted,$10.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r12.0<1;0>:f      r67.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r22.0<1;0>:f      r71.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   r48.0<1;0>:f      acc0.0<1;0>:f     r66.0<1>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r21.0<1;0>:f      r70.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r31.0<1;1,0>:f    r78.0<1;1,0>:f   {Compacted,$11.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r20.0<1;0>:f      r69.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r30.0<1;0>:f      r77.0<1>:f      
        mul (8|M0)               acc3.0<1>:f   r35.0<1;1,0>:f    r83.0<1;1,0>:f   {Compacted,$12.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r29.0<1;0>:f      r75.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r34.0<1;0>:f      r82.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r64.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r28.0<1;0>:f      r74.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     r33.0<1;0>:f      r81.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r65.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r32.0<1;0>:f      r79.0<1>:f      
        mad (8|M0)               r48.0<1>:f    acc0.0<1;0>:f     acc1.0<1;0>:f     r72.0<1>:f      
L3664:
        join (8|M0)                          L12584                                
L3680:
(W)     mov (1|M0)               f1.1<1>:uw    r53.14<0;1,0>:uw                
(~f1.1) goto (8|M0)                          L4232                  L4232                
L3712:
        addc (8|M0)              r3.0<1>:ud    r58.0<1;1,0>:ud   r37.3<0;1,0>:ud  {AccWrEn,Compacted,A@1}
        add3 (8|M0)              r4.0<1>:ud    acc0.0<1;0>:ud    r59.0<1;0>:ud     r37.4<0>:ud     
        addc (8|M0)              r5.0<1>:ud    r3.0<1;1,0>:ud    0x80:ud              {AccWrEn,Compacted,I@2}
        mov (8|M0)               r6.0<2>:d     r3.0<1;1,0>:d                   
        mov (8|M0)               r6.1<2>:d     r4.0<1;1,0>:d                    {I@3}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r9.0<1>:ud    r3.0<1;1,0>:ud    0x100:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r12      r6      null:0  0x0            0x04403580           {A@3,$13} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r10.1<2>:ud   r8.0<1;1,0>:ud    r4.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r10.0<2>:d    r5.0<1;1,0>:d                   
        addc (8|M0)              r17.0<1>:ud   r3.0<1;1,0>:ud    0x180:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r20      r10     null:0  0x0            0x04403580           {A@2,$14} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r18.1<2>:ud   r16.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r18.0<2>:d    r9.0<1;1,0>:d                   
        add (8|M0)               r26.1<2>:ud   r24.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,I@2}
        send.ugm (8|M0)          r28      r18     null:0  0x0            0x04403580           {A@2,$15} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r26.0<2>:d    r17.0<1;1,0>:d                  
        send.ugm (8|M0)          r32      r26     null:0  0x0            0x04403580           {A@1,$0} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mul (8|M0)               acc0.0<1>:f   r15.0<1;1,0>:f    r68.0<1;1,0>:f   {Compacted,$13.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r14.0<1;0>:f      r76.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r13.0<1;0>:f      r80.0<1>:f      
        mul (8|M0)               acc1.0<1>:f   r23.0<1;1,0>:f    r73.0<1;1,0>:f   {Compacted,$14.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r12.0<1;0>:f      r67.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r22.0<1;0>:f      r71.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   r47.0<1;0>:f      acc0.0<1;0>:f     r66.0<1>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r21.0<1;0>:f      r70.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r31.0<1;1,0>:f    r78.0<1;1,0>:f   {Compacted,$15.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r20.0<1;0>:f      r69.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r30.0<1;0>:f      r77.0<1>:f      
        mul (8|M0)               acc3.0<1>:f   r35.0<1;1,0>:f    r83.0<1;1,0>:f   {Compacted,$0.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r29.0<1;0>:f      r75.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r34.0<1;0>:f      r82.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r64.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r28.0<1;0>:f      r74.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     r33.0<1;0>:f      r81.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r65.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r32.0<1;0>:f      r79.0<1>:f      
        mad (8|M0)               r47.0<1>:f    acc0.0<1;0>:f     acc1.0<1;0>:f     r72.0<1>:f      
L4232:
        join (8|M0)                          L12584                                
L4248:
(W)     mov (1|M0)               f1.1<1>:uw    r53.13<0;1,0>:uw                
(~f1.1) goto (8|M0)                          L4800                  L4800                
L4280:
        addc (8|M0)              r3.0<1>:ud    r58.0<1;1,0>:ud   r39.4<0;1,0>:ud  {AccWrEn,Compacted,A@1}
        add3 (8|M0)              r4.0<1>:ud    acc0.0<1;0>:ud    r59.0<1;0>:ud     r41.2<0>:ud     
        addc (8|M0)              r5.0<1>:ud    r3.0<1;1,0>:ud    0x80:ud              {AccWrEn,Compacted,I@2}
        mov (8|M0)               r6.0<2>:d     r3.0<1;1,0>:d                   
        mov (8|M0)               r6.1<2>:d     r4.0<1;1,0>:d                    {I@3}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r9.0<1>:ud    r3.0<1;1,0>:ud    0x100:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r12      r6      null:0  0x0            0x04403580           {A@3,$1} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r10.1<2>:ud   r8.0<1;1,0>:ud    r4.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r10.0<2>:d    r5.0<1;1,0>:d                   
        addc (8|M0)              r17.0<1>:ud   r3.0<1;1,0>:ud    0x180:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r20      r10     null:0  0x0            0x04403580           {A@2,$2} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r18.1<2>:ud   r16.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r18.0<2>:d    r9.0<1;1,0>:d                   
        add (8|M0)               r26.1<2>:ud   r24.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,I@2}
        send.ugm (8|M0)          r28      r18     null:0  0x0            0x04403580           {A@2,$3} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r26.0<2>:d    r17.0<1;1,0>:d                  
        send.ugm (8|M0)          r32      r26     null:0  0x0            0x04403580           {A@1,$4} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mul (8|M0)               acc0.0<1>:f   r15.0<1;1,0>:f    r68.0<1;1,0>:f   {Compacted,$1.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r14.0<1;0>:f      r76.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r13.0<1;0>:f      r80.0<1>:f      
        mul (8|M0)               acc1.0<1>:f   r23.0<1;1,0>:f    r73.0<1;1,0>:f   {Compacted,$2.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r12.0<1;0>:f      r67.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r22.0<1;0>:f      r71.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   r46.0<1;0>:f      acc0.0<1;0>:f     r66.0<1>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r21.0<1;0>:f      r70.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r31.0<1;1,0>:f    r78.0<1;1,0>:f   {Compacted,$3.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r20.0<1;0>:f      r69.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r30.0<1;0>:f      r77.0<1>:f      
        mul (8|M0)               acc3.0<1>:f   r35.0<1;1,0>:f    r83.0<1;1,0>:f   {Compacted,$4.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r29.0<1;0>:f      r75.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r34.0<1;0>:f      r82.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r64.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r28.0<1;0>:f      r74.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     r33.0<1;0>:f      r81.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r65.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r32.0<1;0>:f      r79.0<1>:f      
        mad (8|M0)               r46.0<1>:f    acc0.0<1;0>:f     acc1.0<1;0>:f     r72.0<1>:f      
L4800:
        join (8|M0)                          L12584                                
L4816:
(W)     mov (1|M0)               f1.1<1>:uw    r53.12<0;1,0>:uw                
(~f1.1) goto (8|M0)                          L5368                  L5368                
L4848:
        addc (8|M0)              r3.0<1>:ud    r58.0<1;1,0>:ud   r37.5<0;1,0>:ud  {AccWrEn,Compacted,A@1}
        add3 (8|M0)              r4.0<1>:ud    acc0.0<1;0>:ud    r59.0<1;0>:ud     r37.6<0>:ud     
        addc (8|M0)              r5.0<1>:ud    r3.0<1;1,0>:ud    0x80:ud              {AccWrEn,Compacted,I@2}
        mov (8|M0)               r6.0<2>:d     r3.0<1;1,0>:d                   
        mov (8|M0)               r6.1<2>:d     r4.0<1;1,0>:d                    {I@3}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r9.0<1>:ud    r3.0<1;1,0>:ud    0x100:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r12      r6      null:0  0x0            0x04403580           {A@3,$5} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r10.1<2>:ud   r8.0<1;1,0>:ud    r4.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r10.0<2>:d    r5.0<1;1,0>:d                   
        addc (8|M0)              r17.0<1>:ud   r3.0<1;1,0>:ud    0x180:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r20      r10     null:0  0x0            0x04403580           {A@2,$6} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r18.1<2>:ud   r16.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r18.0<2>:d    r9.0<1;1,0>:d                   
        add (8|M0)               r26.1<2>:ud   r24.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,I@2}
        send.ugm (8|M0)          r28      r18     null:0  0x0            0x04403580           {A@2,$7} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r26.0<2>:d    r17.0<1;1,0>:d                  
        send.ugm (8|M0)          r32      r26     null:0  0x0            0x04403580           {A@1,$8} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mul (8|M0)               acc0.0<1>:f   r15.0<1;1,0>:f    r68.0<1;1,0>:f   {Compacted,$5.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r14.0<1;0>:f      r76.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r13.0<1;0>:f      r80.0<1>:f      
        mul (8|M0)               acc1.0<1>:f   r23.0<1;1,0>:f    r73.0<1;1,0>:f   {Compacted,$6.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r12.0<1;0>:f      r67.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r22.0<1;0>:f      r71.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   r45.0<1;0>:f      acc0.0<1;0>:f     r66.0<1>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r21.0<1;0>:f      r70.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r31.0<1;1,0>:f    r78.0<1;1,0>:f   {Compacted,$7.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r20.0<1;0>:f      r69.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r30.0<1;0>:f      r77.0<1>:f      
        mul (8|M0)               acc3.0<1>:f   r35.0<1;1,0>:f    r83.0<1;1,0>:f   {Compacted,$8.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r29.0<1;0>:f      r75.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r34.0<1;0>:f      r82.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r64.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r28.0<1;0>:f      r74.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     r33.0<1;0>:f      r81.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r65.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r32.0<1;0>:f      r79.0<1>:f      
        mad (8|M0)               r45.0<1>:f    acc0.0<1;0>:f     acc1.0<1;0>:f     r72.0<1>:f      
L5368:
        join (8|M0)                          L12584                                
L5384:
(~f1.0) goto (8|M0)                          L5920                  L5920                
L5400:
        addc (8|M0)              r3.0<1>:ud    r58.0<1;1,0>:ud   r39.5<0;1,0>:ud  {AccWrEn,Compacted,A@1}
        add3 (8|M0)              r4.0<1>:ud    acc0.0<1;0>:ud    r59.0<1;0>:ud     r41.3<0>:ud     
        addc (8|M0)              r5.0<1>:ud    r3.0<1;1,0>:ud    0x80:ud              {AccWrEn,Compacted,I@2}
        mov (8|M0)               r6.0<2>:d     r3.0<1;1,0>:d                   
        mov (8|M0)               r6.1<2>:d     r4.0<1;1,0>:d                    {I@3}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r9.0<1>:ud    r3.0<1;1,0>:ud    0x100:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r12      r6      null:0  0x0            0x04403580           {A@3,$9} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r10.1<2>:ud   r8.0<1;1,0>:ud    r4.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r10.0<2>:d    r5.0<1;1,0>:d                   
        addc (8|M0)              r17.0<1>:ud   r3.0<1;1,0>:ud    0x180:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r20      r10     null:0  0x0            0x04403580           {A@2,$10} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r18.1<2>:ud   r16.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r18.0<2>:d    r9.0<1;1,0>:d                   
        add (8|M0)               r26.1<2>:ud   r24.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,I@2}
        send.ugm (8|M0)          r28      r18     null:0  0x0            0x04403580           {A@2,$11} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r26.0<2>:d    r17.0<1;1,0>:d                  
        send.ugm (8|M0)          r32      r26     null:0  0x0            0x04403580           {A@1,$12} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mul (8|M0)               acc0.0<1>:f   r15.0<1;1,0>:f    r68.0<1;1,0>:f   {Compacted,$9.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r14.0<1;0>:f      r76.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r13.0<1;0>:f      r80.0<1>:f      
        mul (8|M0)               acc1.0<1>:f   r23.0<1;1,0>:f    r73.0<1;1,0>:f   {Compacted,$10.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r12.0<1;0>:f      r67.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r22.0<1;0>:f      r71.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   r44.0<1;0>:f      acc0.0<1;0>:f     r66.0<1>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r21.0<1;0>:f      r70.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r31.0<1;1,0>:f    r78.0<1;1,0>:f   {Compacted,$11.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r20.0<1;0>:f      r69.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r30.0<1;0>:f      r77.0<1>:f      
        mul (8|M0)               acc3.0<1>:f   r35.0<1;1,0>:f    r83.0<1;1,0>:f   {Compacted,$12.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r29.0<1;0>:f      r75.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r34.0<1;0>:f      r82.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r64.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r28.0<1;0>:f      r74.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     r33.0<1;0>:f      r81.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r65.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r32.0<1;0>:f      r79.0<1>:f      
        mad (8|M0)               r44.0<1>:f    acc0.0<1;0>:f     acc1.0<1;0>:f     r72.0<1>:f      
L5920:
        join (8|M0)                          L12584                                
L5936:
(~f0.1) goto (8|M0)                          L6472                  L6472                
L5952:
        addc (8|M0)              r3.0<1>:ud    r58.0<1;1,0>:ud   r39.6<0;1,0>:ud  {AccWrEn,Compacted,A@1}
        add3 (8|M0)              r4.0<1>:ud    acc0.0<1;0>:ud    r59.0<1;0>:ud     r41.4<0>:ud     
        addc (8|M0)              r5.0<1>:ud    r3.0<1;1,0>:ud    0x80:ud              {AccWrEn,Compacted,I@2}
        mov (8|M0)               r6.0<2>:d     r3.0<1;1,0>:d                   
        mov (8|M0)               r6.1<2>:d     r4.0<1;1,0>:d                    {I@3}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r9.0<1>:ud    r3.0<1;1,0>:ud    0x100:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r12      r6      null:0  0x0            0x04403580           {A@3,$13} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r10.1<2>:ud   r8.0<1;1,0>:ud    r4.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r10.0<2>:d    r5.0<1;1,0>:d                   
        addc (8|M0)              r17.0<1>:ud   r3.0<1;1,0>:ud    0x180:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r20      r10     null:0  0x0            0x04403580           {A@2,$14} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r18.1<2>:ud   r16.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r18.0<2>:d    r9.0<1;1,0>:d                   
        add (8|M0)               r26.1<2>:ud   r24.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,I@2}
        send.ugm (8|M0)          r28      r18     null:0  0x0            0x04403580           {A@2,$15} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r26.0<2>:d    r17.0<1;1,0>:d                  
        send.ugm (8|M0)          r32      r26     null:0  0x0            0x04403580           {A@1,$0} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mul (8|M0)               acc0.0<1>:f   r15.0<1;1,0>:f    r68.0<1;1,0>:f   {Compacted,$13.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r14.0<1;0>:f      r76.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r13.0<1;0>:f      r80.0<1>:f      
        mul (8|M0)               acc1.0<1>:f   r23.0<1;1,0>:f    r73.0<1;1,0>:f   {Compacted,$14.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r12.0<1;0>:f      r67.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r22.0<1;0>:f      r71.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   r43.0<1;0>:f      acc0.0<1;0>:f     r66.0<1>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r21.0<1;0>:f      r70.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r31.0<1;1,0>:f    r78.0<1;1,0>:f   {Compacted,$15.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r20.0<1;0>:f      r69.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r30.0<1;0>:f      r77.0<1>:f      
        mul (8|M0)               acc3.0<1>:f   r35.0<1;1,0>:f    r83.0<1;1,0>:f   {Compacted,$0.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r29.0<1;0>:f      r75.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r34.0<1;0>:f      r82.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r64.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r28.0<1;0>:f      r74.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     r33.0<1;0>:f      r81.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r65.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r32.0<1;0>:f      r79.0<1>:f      
        mad (8|M0)               r43.0<1>:f    acc0.0<1;0>:f     acc1.0<1;0>:f     r72.0<1>:f      
L6472:
        join (8|M0)                          L12584                                
L6488:
(~f0.0) goto (8|M0)                          L7024                  L7024                
L6504:
        addc (8|M0)              r3.0<1>:ud    r58.0<1;1,0>:ud   r39.7<0;1,0>:ud  {AccWrEn,Compacted,A@1}
        add3 (8|M0)              r4.0<1>:ud    acc0.0<1;0>:ud    r59.0<1;0>:ud     r41.5<0>:ud     
        addc (8|M0)              r5.0<1>:ud    r3.0<1;1,0>:ud    0x80:ud              {AccWrEn,Compacted,I@2}
        mov (8|M0)               r6.0<2>:d     r3.0<1;1,0>:d                   
        mov (8|M0)               r6.1<2>:d     r4.0<1;1,0>:d                    {I@3}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r9.0<1>:ud    r3.0<1;1,0>:ud    0x100:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r12      r6      null:0  0x0            0x04403580           {A@3,$1} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r10.1<2>:ud   r8.0<1;1,0>:ud    r4.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r10.0<2>:d    r5.0<1;1,0>:d                   
        addc (8|M0)              r17.0<1>:ud   r3.0<1;1,0>:ud    0x180:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r20      r10     null:0  0x0            0x04403580           {A@2,$2} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r18.1<2>:ud   r16.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r18.0<2>:d    r9.0<1;1,0>:d                   
        add (8|M0)               r26.1<2>:ud   r24.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,I@2}
        send.ugm (8|M0)          r28      r18     null:0  0x0            0x04403580           {A@2,$3} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r26.0<2>:d    r17.0<1;1,0>:d                  
        send.ugm (8|M0)          r32      r26     null:0  0x0            0x04403580           {A@1,$4} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mul (8|M0)               acc0.0<1>:f   r15.0<1;1,0>:f    r68.0<1;1,0>:f   {Compacted,$1.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r14.0<1;0>:f      r76.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r13.0<1;0>:f      r80.0<1>:f      
        mul (8|M0)               acc1.0<1>:f   r23.0<1;1,0>:f    r73.0<1;1,0>:f   {Compacted,$2.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r12.0<1;0>:f      r67.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r22.0<1;0>:f      r71.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   r42.0<1;0>:f      acc0.0<1;0>:f     r66.0<1>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r21.0<1;0>:f      r70.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r31.0<1;1,0>:f    r78.0<1;1,0>:f   {Compacted,$3.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r20.0<1;0>:f      r69.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r30.0<1;0>:f      r77.0<1>:f      
        mul (8|M0)               acc3.0<1>:f   r35.0<1;1,0>:f    r83.0<1;1,0>:f   {Compacted,$4.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r29.0<1;0>:f      r75.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r34.0<1;0>:f      r82.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r64.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r28.0<1;0>:f      r74.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     r33.0<1;0>:f      r81.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r65.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r32.0<1;0>:f      r79.0<1>:f      
        mad (8|M0)               r42.0<1>:f    acc0.0<1;0>:f     acc1.0<1;0>:f     r72.0<1>:f      
L7024:
        join (8|M0)                          L12584                                
L7040:
        shl (8|M0)               r4.0<1>:d     r57.0<1;1,0>:d    4:w               {Compacted}
        shl (8|M0)               r5.0<1>:d     r57.0<1;1,0>:d    2:w               {Compacted}
        shr (8|M0)               r12.0<1>:ud   r57.0<1;1,0>:ud   2:w              
        and (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     808464432:d               {I@3}
        and (8|M0)               r5.0<1>:d     r5.0<1;1,0>:d     808464432:d               {I@3}
        shr (8|M0)               acc0.0<1>:ud  r62.0<1;1,0>:ud   4:w               {A@1}
        and (8|M0)               r8.0<1>:d     r57.0<1;1,0>:d    808464432:d              
        shr (8|M0)               acc2.0<1>:ud  r63.0<1;1,0>:ud   4:w              
        and (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    808464432:d               {I@6}
        bfn.0xF8 (8|M0)          r3.0<1>:ud    r62.0<1;0>:ud     r55.0<0;0>:ud     r4.0<1>:ud       {I@6} // s0&s1|s2
        bfn.0xF8 (8|M0)          r6.0<1>:ud    r63.0<1;0>:ud     r55.0<0;0>:ud     r5.0<1>:ud       {I@6} // s0&s1|s2
        shr (8|M0)               r14.0<1>:ud   r53.2<0;1,0>:ud   r50.0<1;1,0>:d  
        shr (8|M0)               r15.0<1>:ud   r53.2<0;1,0>:ud   r51.0<1;1,0>:d  
        bfn.0xF8 (8|M0)          r8.0<1>:ud    acc0.0<1;0>:ud    r55.0<0;0>:ud     r8.0<1>:ud       {I@7} // s0&s1|s2
        bfn.0xF8 (8|M0)          r12.0<1>:ud   acc2.0<1;0>:ud    r55.0<0;0>:ud     r12.0<1>:ud      {I@6} // s0&s1|s2
        add (8|M0)               acc0.0<1>:d   r3.0<1;1,0>:d     1616928864:d               {I@6}
        add (8|M0)               acc2.0<1>:d   r6.0<1;1,0>:d     1616928864:d               {I@6}
        add (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     1616928864:d               {I@4}
        shr (8|M0)               r9.0<1>:ud    r53.3<0;1,0>:ud   r51.0<1;1,0>:d  
        add (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    1616928864:d               {I@5}
        mov (8|M0)               r3.0<1>:f     r14.0<4;1,0>:b                   {I@5}
        xor (8|M0)               r5.0<1>:d     acc0.0<1;1,0>:d   -2139062144:d              
        mov (8|M0)               r6.0<1>:f     r15.0<4;1,0>:b                   {I@5}
        xor (8|M0)               r11.0<1>:d    acc2.0<1;1,0>:d   -2139062144:d              
        shr (8|M0)               r16.0<1>:ud   r53.3<0;1,0>:ud   r50.0<1;1,0>:d  
(W)     mov (1|M0)               f1.1<1>:uw    r55.3<0;1,0>:uw                 
        xor (8|M0)               r13.0<1>:d    r8.0<1;1,0>:d     -2139062144:d               {I@7}
        mov (8|M0)               r18.0<1>:f    r9.0<4;1,0>:b                    {I@7}
        xor (8|M0)               r7.0<1>:d     r12.0<1;1,0>:d    -2139062144:d               {I@6}
        mul (8|M0)               r86.0<1>:f    r53.4<0;1,0>:f    r3.0<1;1,0>:f    {Compacted,F@3}
        mul (8|M0)               r88.0<1>:f    r53.4<0;1,0>:f    r6.0<1;1,0>:f    {Compacted,F@3}
        mov (8|M0)               r4.0<4>:ub    r5.1<4;1,0>:ub                   {I@6}
        mov (8|M0)               r8.0<4>:ub    r5.2<4;1,0>:ub                  
        mov (8|M0)               r9.0<4>:ub    r11.3<4;1,0>:ub                  {A@3}
        mov (8|M0)               r3.0<4>:ub    r11.1<4;1,0>:ub                  {F@2}
        mov (8|M0)               r6.0<4>:ub    r11.2<4;1,0>:ub                  {F@1}
        addc (8|M0)              r104.0<1>:ud  r58.0<1;1,0>:ud   0x200:ud              {AccWrEn,Compacted}
        mov (8|M0)               r85.0<1>:f    r5.0<4;1,0>:b                   
        mov (8|M0)               r10.0<4>:ub   r5.3<4;1,0>:ub                  
        mov (8|M0)               r17.0<1>:f    r16.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r87.0<1>:f    r4.0<4;1,0>:b                    {I@7}
        mov (8|M0)               r89.0<1>:f    r8.0<4;1,0>:b                    {I@6}
        mov (8|M0)               r94.0<1>:f    r9.0<4;1,0>:b                    {I@5}
        mov (8|M0)               r92.0<1>:f    r3.0<4;1,0>:b                    {I@4}
        mov (8|M0)               r93.0<1>:f    r6.0<4;1,0>:b                    {I@3}
        mov (8|M0)               r5.0<4>:ub    r13.2<4;1,0>:ub                  {F@7}
        mov (8|M0)               r4.0<4>:ub    r13.1<4;1,0>:ub                  {F@5}
        mov (8|M0)               r8.0<4>:ub    r13.3<4;1,0>:ub                  {F@4}
        mov (8|M0)               r9.0<4>:ub    r7.3<4;1,0>:ub                   {F@3}
        mov (8|M0)               r3.0<4>:ub    r7.1<4;1,0>:ub                   {F@2}
        mov (8|M0)               r6.0<4>:ub    r7.2<4;1,0>:ub                   {F@1}
        mov (8|M0)               r91.0<1>:f    r11.0<4;1,0>:b                  
        mov (8|M0)               r97.0<1>:f    r13.0<4;1,0>:b                  
        mul (8|M0)               r84.0<1>:f    r53.4<0;1,0>:f    r18.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r100.0<1>:f   r7.0<4;1,0>:b                   
        add (8|M0)               r110.0<1>:ud  acc0.0<1;1,0>:ud  r59.0<1;1,0>:ud 
        mov (8|M0)               r90.0<1>:f    r10.0<4;1,0>:b                   {I@7}
        mul (8|M0)               r96.0<1>:f    r53.4<0;1,0>:f    r17.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r95.0<1>:f    r5.0<4;1,0>:b                    {I@7}
        mov (8|M0)               r98.0<1>:f    r4.0<4;1,0>:b                    {I@6}
        mov (8|M0)               r99.0<1>:f    r8.0<4;1,0>:b                    {I@5}
        mov (8|M0)               r103.0<1>:f   r9.0<4;1,0>:b                    {I@4}
        mov (8|M0)               r101.0<1>:f   r3.0<4;1,0>:b                    {I@3}
        mov (8|M0)               r102.0<1>:f   r6.0<4;1,0>:b                    {I@2}
(f1.1)  goto (8|M0)                          L8520                  L8520                
L8024:
        addc (8|M0)              r3.0<1>:ud    r58.0<1;1,0>:ud   0x280:ud              {AccWrEn,Compacted,F@2}
        mov (8|M0)               r4.0<2>:d     r104.0<1;1,0>:d                 
        mov (8|M0)               r4.1<2>:d     r110.0<1;1,0>:d                  {I@4}
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,F@1}
        addc (8|M0)              r7.0<1>:ud    r58.0<1;1,0>:ud   0x300:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r8       r4      null:0  0x0            0x04403580           {A@3,$5} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r12.1<2>:ud   r6.0<1;1,0>:ud    r59.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r12.0<2>:d    r3.0<1;1,0>:d                   
        addc (8|M0)              r15.0<1>:ud   r58.0<1;1,0>:ud   0x380:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r16      r12     null:0  0x0            0x04403580           {A@2,$6} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r20.1<2>:ud   r14.0<1;1,0>:ud   r59.0<1;1,0>:ud  {Compacted}
        mov (8|M0)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r20.0<2>:d    r7.0<1;1,0>:d                   
        add (8|M0)               r28.1<2>:ud   r22.0<1;1,0>:ud   r59.0<1;1,0>:ud  {Compacted,I@2}
        send.ugm (8|M0)          r24      r20     null:0  0x0            0x04403580           {A@2,$7} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r28.0<2>:d    r15.0<1;1,0>:d                  
        send.ugm (8|M0)          r32      r28     null:0  0x0            0x04403580           {A@1,$8} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mul (8|M0)               acc0.0<1>:f   r11.0<1;1,0>:f    r90.0<1;1,0>:f   {Compacted,$5.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r10.0<1;0>:f      r89.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r9.0<1;0>:f       r87.0<1>:f      
        mul (8|M0)               acc1.0<1>:f   r19.0<1;1,0>:f    r94.0<1;1,0>:f   {Compacted,$6.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r8.0<1;0>:f       r85.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r18.0<1;0>:f      r93.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   r49.0<1;0>:f      acc0.0<1;0>:f     r86.0<1>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r17.0<1;0>:f      r92.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r27.0<1;1,0>:f    r99.0<1;1,0>:f   {Compacted,$7.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r16.0<1;0>:f      r91.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r26.0<1;0>:f      r95.0<1>:f      
        mul (8|M0)               acc3.0<1>:f   r35.0<1;1,0>:f    r103.0<1;1,0>:f  {Compacted,$8.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r25.0<1;0>:f      r98.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r34.0<1;0>:f      r102.0<1>:f     
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r88.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r24.0<1;0>:f      r97.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     r33.0<1;0>:f      r101.0<1>:f     
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r96.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r32.0<1;0>:f      r100.0<1>:f     
        mad (8|M0)               r49.0<1>:f    acc0.0<1;0>:f     acc1.0<1;0>:f     r84.0<1>:f      
L8520:
        join (8|M0)                          L12584                                
L8536:
(W)     mov (1|M0)               f1.1<1>:uw    r55.2<0;1,0>:uw                 
(~f1.1) goto (8|M0)                          L9088                  L9088                
L8568:
        addc (8|M0)              r3.0<1>:ud    r104.0<1;1,0>:ud  r37.7<0;1,0>:ud  {AccWrEn,Compacted,A@1}
        add3 (8|M0)              r4.0<1>:ud    acc0.0<1;0>:ud    r110.0<1;0>:ud    r41.1<0>:ud     
        addc (8|M0)              r5.0<1>:ud    r3.0<1;1,0>:ud    0x80:ud              {AccWrEn,Compacted,I@2}
        mov (8|M0)               r6.0<2>:d     r3.0<1;1,0>:d                   
        mov (8|M0)               r6.1<2>:d     r4.0<1;1,0>:d                    {I@3}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r9.0<1>:ud    r3.0<1;1,0>:ud    0x100:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r12      r6      null:0  0x0            0x04403580           {A@3,$9} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r10.1<2>:ud   r8.0<1;1,0>:ud    r4.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r10.0<2>:d    r5.0<1;1,0>:d                   
        addc (8|M0)              r17.0<1>:ud   r3.0<1;1,0>:ud    0x180:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r20      r10     null:0  0x0            0x04403580           {A@2,$10} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r18.1<2>:ud   r16.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r18.0<2>:d    r9.0<1;1,0>:d                   
        add (8|M0)               r26.1<2>:ud   r24.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,I@2}
        send.ugm (8|M0)          r28      r18     null:0  0x0            0x04403580           {A@2,$11} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r26.0<2>:d    r17.0<1;1,0>:d                  
        send.ugm (8|M0)          r32      r26     null:0  0x0            0x04403580           {A@1,$12} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mul (8|M0)               acc0.0<1>:f   r15.0<1;1,0>:f    r90.0<1;1,0>:f   {Compacted,$9.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r14.0<1;0>:f      r89.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r13.0<1;0>:f      r87.0<1>:f      
        mul (8|M0)               acc1.0<1>:f   r23.0<1;1,0>:f    r94.0<1;1,0>:f   {Compacted,$10.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r12.0<1;0>:f      r85.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r22.0<1;0>:f      r93.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   r48.0<1;0>:f      acc0.0<1;0>:f     r86.0<1>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r21.0<1;0>:f      r92.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r31.0<1;1,0>:f    r99.0<1;1,0>:f   {Compacted,$11.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r20.0<1;0>:f      r91.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r30.0<1;0>:f      r95.0<1>:f      
        mul (8|M0)               acc3.0<1>:f   r35.0<1;1,0>:f    r103.0<1;1,0>:f  {Compacted,$12.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r29.0<1;0>:f      r98.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r34.0<1;0>:f      r102.0<1>:f     
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r88.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r28.0<1;0>:f      r97.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     r33.0<1;0>:f      r101.0<1>:f     
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r96.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r32.0<1;0>:f      r100.0<1>:f     
        mad (8|M0)               r48.0<1>:f    acc0.0<1;0>:f     acc1.0<1;0>:f     r84.0<1>:f      
L9088:
        join (8|M0)                          L12584                                
L9104:
(W)     mov (1|M0)               f1.1<1>:uw    r53.14<0;1,0>:uw                
(~f1.1) goto (8|M0)                          L9656                  L9656                
L9136:
        addc (8|M0)              r3.0<1>:ud    r104.0<1;1,0>:ud  r37.3<0;1,0>:ud  {AccWrEn,Compacted,A@1}
        add3 (8|M0)              r4.0<1>:ud    acc0.0<1;0>:ud    r110.0<1;0>:ud    r37.4<0>:ud     
        addc (8|M0)              r5.0<1>:ud    r3.0<1;1,0>:ud    0x80:ud              {AccWrEn,Compacted,I@2}
        mov (8|M0)               r6.0<2>:d     r3.0<1;1,0>:d                   
        mov (8|M0)               r6.1<2>:d     r4.0<1;1,0>:d                    {I@3}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r9.0<1>:ud    r3.0<1;1,0>:ud    0x100:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r12      r6      null:0  0x0            0x04403580           {A@3,$13} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r10.1<2>:ud   r8.0<1;1,0>:ud    r4.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r10.0<2>:d    r5.0<1;1,0>:d                   
        addc (8|M0)              r17.0<1>:ud   r3.0<1;1,0>:ud    0x180:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r20      r10     null:0  0x0            0x04403580           {A@2,$14} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r18.1<2>:ud   r16.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r18.0<2>:d    r9.0<1;1,0>:d                   
        add (8|M0)               r26.1<2>:ud   r24.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,I@2}
        send.ugm (8|M0)          r28      r18     null:0  0x0            0x04403580           {A@2,$15} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r26.0<2>:d    r17.0<1;1,0>:d                  
        send.ugm (8|M0)          r32      r26     null:0  0x0            0x04403580           {A@1,$0} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mul (8|M0)               acc0.0<1>:f   r15.0<1;1,0>:f    r90.0<1;1,0>:f   {Compacted,$13.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r14.0<1;0>:f      r89.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r13.0<1;0>:f      r87.0<1>:f      
        mul (8|M0)               acc1.0<1>:f   r23.0<1;1,0>:f    r94.0<1;1,0>:f   {Compacted,$14.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r12.0<1;0>:f      r85.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r22.0<1;0>:f      r93.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   r47.0<1;0>:f      acc0.0<1;0>:f     r86.0<1>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r21.0<1;0>:f      r92.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r31.0<1;1,0>:f    r99.0<1;1,0>:f   {Compacted,$15.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r20.0<1;0>:f      r91.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r30.0<1;0>:f      r95.0<1>:f      
        mul (8|M0)               acc3.0<1>:f   r35.0<1;1,0>:f    r103.0<1;1,0>:f  {Compacted,$0.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r29.0<1;0>:f      r98.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r34.0<1;0>:f      r102.0<1>:f     
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r88.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r28.0<1;0>:f      r97.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     r33.0<1;0>:f      r101.0<1>:f     
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r96.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r32.0<1;0>:f      r100.0<1>:f     
        mad (8|M0)               r47.0<1>:f    acc0.0<1;0>:f     acc1.0<1;0>:f     r84.0<1>:f      
L9656:
        join (8|M0)                          L12584                                
L9672:
(W)     mov (1|M0)               f1.1<1>:uw    r53.13<0;1,0>:uw                
(~f1.1) goto (8|M0)                          L10224                  L10224                
L9704:
        addc (8|M0)              r3.0<1>:ud    r104.0<1;1,0>:ud  r39.4<0;1,0>:ud  {AccWrEn,Compacted,A@1}
        add3 (8|M0)              r4.0<1>:ud    acc0.0<1;0>:ud    r110.0<1;0>:ud    r41.2<0>:ud     
        addc (8|M0)              r5.0<1>:ud    r3.0<1;1,0>:ud    0x80:ud              {AccWrEn,Compacted,I@2}
        mov (8|M0)               r6.0<2>:d     r3.0<1;1,0>:d                   
        mov (8|M0)               r6.1<2>:d     r4.0<1;1,0>:d                    {I@3}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r9.0<1>:ud    r3.0<1;1,0>:ud    0x100:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r12      r6      null:0  0x0            0x04403580           {A@3,$1} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r10.1<2>:ud   r8.0<1;1,0>:ud    r4.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r10.0<2>:d    r5.0<1;1,0>:d                   
        addc (8|M0)              r17.0<1>:ud   r3.0<1;1,0>:ud    0x180:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r20      r10     null:0  0x0            0x04403580           {A@2,$2} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r18.1<2>:ud   r16.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r18.0<2>:d    r9.0<1;1,0>:d                   
        add (8|M0)               r26.1<2>:ud   r24.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,I@2}
        send.ugm (8|M0)          r28      r18     null:0  0x0            0x04403580           {A@2,$3} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r26.0<2>:d    r17.0<1;1,0>:d                  
        send.ugm (8|M0)          r32      r26     null:0  0x0            0x04403580           {A@1,$4} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mul (8|M0)               acc0.0<1>:f   r15.0<1;1,0>:f    r90.0<1;1,0>:f   {Compacted,$1.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r14.0<1;0>:f      r89.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r13.0<1;0>:f      r87.0<1>:f      
        mul (8|M0)               acc1.0<1>:f   r23.0<1;1,0>:f    r94.0<1;1,0>:f   {Compacted,$2.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r12.0<1;0>:f      r85.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r22.0<1;0>:f      r93.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   r46.0<1;0>:f      acc0.0<1;0>:f     r86.0<1>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r21.0<1;0>:f      r92.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r31.0<1;1,0>:f    r99.0<1;1,0>:f   {Compacted,$3.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r20.0<1;0>:f      r91.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r30.0<1;0>:f      r95.0<1>:f      
        mul (8|M0)               acc3.0<1>:f   r35.0<1;1,0>:f    r103.0<1;1,0>:f  {Compacted,$4.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r29.0<1;0>:f      r98.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r34.0<1;0>:f      r102.0<1>:f     
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r88.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r28.0<1;0>:f      r97.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     r33.0<1;0>:f      r101.0<1>:f     
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r96.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r32.0<1;0>:f      r100.0<1>:f     
        mad (8|M0)               r46.0<1>:f    acc0.0<1;0>:f     acc1.0<1;0>:f     r84.0<1>:f      
L10224:
        join (8|M0)                          L12584                                
L10240:
(W)     mov (1|M0)               f1.1<1>:uw    r53.12<0;1,0>:uw                
(~f1.1) goto (8|M0)                          L10792                  L10792                
L10272:
        addc (8|M0)              r3.0<1>:ud    r104.0<1;1,0>:ud  r37.5<0;1,0>:ud  {AccWrEn,Compacted,A@1}
        add3 (8|M0)              r4.0<1>:ud    acc0.0<1;0>:ud    r110.0<1;0>:ud    r37.6<0>:ud     
        addc (8|M0)              r5.0<1>:ud    r3.0<1;1,0>:ud    0x80:ud              {AccWrEn,Compacted,I@2}
        mov (8|M0)               r6.0<2>:d     r3.0<1;1,0>:d                   
        mov (8|M0)               r6.1<2>:d     r4.0<1;1,0>:d                    {I@3}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r9.0<1>:ud    r3.0<1;1,0>:ud    0x100:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r12      r6      null:0  0x0            0x04403580           {A@3,$5} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r10.1<2>:ud   r8.0<1;1,0>:ud    r4.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r10.0<2>:d    r5.0<1;1,0>:d                   
        addc (8|M0)              r17.0<1>:ud   r3.0<1;1,0>:ud    0x180:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r20      r10     null:0  0x0            0x04403580           {A@2,$6} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r18.1<2>:ud   r16.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r18.0<2>:d    r9.0<1;1,0>:d                   
        add (8|M0)               r26.1<2>:ud   r24.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,I@2}
        send.ugm (8|M0)          r28      r18     null:0  0x0            0x04403580           {A@2,$7} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r26.0<2>:d    r17.0<1;1,0>:d                  
        send.ugm (8|M0)          r32      r26     null:0  0x0            0x04403580           {A@1,$8} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mul (8|M0)               acc0.0<1>:f   r15.0<1;1,0>:f    r90.0<1;1,0>:f   {Compacted,$5.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r14.0<1;0>:f      r89.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r13.0<1;0>:f      r87.0<1>:f      
        mul (8|M0)               acc1.0<1>:f   r23.0<1;1,0>:f    r94.0<1;1,0>:f   {Compacted,$6.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r12.0<1;0>:f      r85.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r22.0<1;0>:f      r93.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   r45.0<1;0>:f      acc0.0<1;0>:f     r86.0<1>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r21.0<1;0>:f      r92.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r31.0<1;1,0>:f    r99.0<1;1,0>:f   {Compacted,$7.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r20.0<1;0>:f      r91.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r30.0<1;0>:f      r95.0<1>:f      
        mul (8|M0)               acc3.0<1>:f   r35.0<1;1,0>:f    r103.0<1;1,0>:f  {Compacted,$8.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r29.0<1;0>:f      r98.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r34.0<1;0>:f      r102.0<1>:f     
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r88.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r28.0<1;0>:f      r97.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     r33.0<1;0>:f      r101.0<1>:f     
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r96.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r32.0<1;0>:f      r100.0<1>:f     
        mad (8|M0)               r45.0<1>:f    acc0.0<1;0>:f     acc1.0<1;0>:f     r84.0<1>:f      
L10792:
        join (8|M0)                          L12584                                
L10808:
(~f1.0) goto (8|M0)                          L11344                  L11344                
L10824:
        addc (8|M0)              r3.0<1>:ud    r104.0<1;1,0>:ud  r39.5<0;1,0>:ud  {AccWrEn,Compacted,A@1}
        add3 (8|M0)              r4.0<1>:ud    acc0.0<1;0>:ud    r110.0<1;0>:ud    r41.3<0>:ud     
        addc (8|M0)              r5.0<1>:ud    r3.0<1;1,0>:ud    0x80:ud              {AccWrEn,Compacted,I@2}
        mov (8|M0)               r6.0<2>:d     r3.0<1;1,0>:d                   
        mov (8|M0)               r6.1<2>:d     r4.0<1;1,0>:d                    {I@3}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r9.0<1>:ud    r3.0<1;1,0>:ud    0x100:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r12      r6      null:0  0x0            0x04403580           {A@3,$9} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r10.1<2>:ud   r8.0<1;1,0>:ud    r4.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r10.0<2>:d    r5.0<1;1,0>:d                   
        addc (8|M0)              r17.0<1>:ud   r3.0<1;1,0>:ud    0x180:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r20      r10     null:0  0x0            0x04403580           {A@2,$10} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r18.1<2>:ud   r16.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r18.0<2>:d    r9.0<1;1,0>:d                   
        add (8|M0)               r26.1<2>:ud   r24.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,I@2}
        send.ugm (8|M0)          r28      r18     null:0  0x0            0x04403580           {A@2,$11} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r26.0<2>:d    r17.0<1;1,0>:d                  
        send.ugm (8|M0)          r32      r26     null:0  0x0            0x04403580           {A@1,$12} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mul (8|M0)               acc0.0<1>:f   r15.0<1;1,0>:f    r90.0<1;1,0>:f   {Compacted,$9.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r14.0<1;0>:f      r89.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r13.0<1;0>:f      r87.0<1>:f      
        mul (8|M0)               acc1.0<1>:f   r23.0<1;1,0>:f    r94.0<1;1,0>:f   {Compacted,$10.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r12.0<1;0>:f      r85.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r22.0<1;0>:f      r93.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   r44.0<1;0>:f      acc0.0<1;0>:f     r86.0<1>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r21.0<1;0>:f      r92.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r31.0<1;1,0>:f    r99.0<1;1,0>:f   {Compacted,$11.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r20.0<1;0>:f      r91.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r30.0<1;0>:f      r95.0<1>:f      
        mul (8|M0)               acc3.0<1>:f   r35.0<1;1,0>:f    r103.0<1;1,0>:f  {Compacted,$12.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r29.0<1;0>:f      r98.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r34.0<1;0>:f      r102.0<1>:f     
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r88.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r28.0<1;0>:f      r97.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     r33.0<1;0>:f      r101.0<1>:f     
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r96.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r32.0<1;0>:f      r100.0<1>:f     
        mad (8|M0)               r44.0<1>:f    acc0.0<1;0>:f     acc1.0<1;0>:f     r84.0<1>:f      
L11344:
        join (8|M0)                          L12584                                
L11360:
(~f0.1) goto (8|M0)                          L11896                  L11896                
L11376:
        addc (8|M0)              r3.0<1>:ud    r104.0<1;1,0>:ud  r39.6<0;1,0>:ud  {AccWrEn,Compacted,A@1}
        add3 (8|M0)              r4.0<1>:ud    acc0.0<1;0>:ud    r110.0<1;0>:ud    r41.4<0>:ud     
        addc (8|M0)              r5.0<1>:ud    r3.0<1;1,0>:ud    0x80:ud              {AccWrEn,Compacted,I@2}
        mov (8|M0)               r6.0<2>:d     r3.0<1;1,0>:d                   
        mov (8|M0)               r6.1<2>:d     r4.0<1;1,0>:d                    {I@3}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r9.0<1>:ud    r3.0<1;1,0>:ud    0x100:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r12      r6      null:0  0x0            0x04403580           {A@3,$13} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r10.1<2>:ud   r8.0<1;1,0>:ud    r4.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r10.0<2>:d    r5.0<1;1,0>:d                   
        addc (8|M0)              r17.0<1>:ud   r3.0<1;1,0>:ud    0x180:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r20      r10     null:0  0x0            0x04403580           {A@2,$14} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r18.1<2>:ud   r16.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r18.0<2>:d    r9.0<1;1,0>:d                   
        add (8|M0)               r26.1<2>:ud   r24.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,I@2}
        send.ugm (8|M0)          r28      r18     null:0  0x0            0x04403580           {A@2,$15} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r26.0<2>:d    r17.0<1;1,0>:d                  
        send.ugm (8|M0)          r32      r26     null:0  0x0            0x04403580           {A@1,$0} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mul (8|M0)               acc0.0<1>:f   r15.0<1;1,0>:f    r90.0<1;1,0>:f   {Compacted,$13.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r14.0<1;0>:f      r89.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r13.0<1;0>:f      r87.0<1>:f      
        mul (8|M0)               acc1.0<1>:f   r23.0<1;1,0>:f    r94.0<1;1,0>:f   {Compacted,$14.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r12.0<1;0>:f      r85.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r22.0<1;0>:f      r93.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   r43.0<1;0>:f      acc0.0<1;0>:f     r86.0<1>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r21.0<1;0>:f      r92.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r31.0<1;1,0>:f    r99.0<1;1,0>:f   {Compacted,$15.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r20.0<1;0>:f      r91.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r30.0<1;0>:f      r95.0<1>:f      
        mul (8|M0)               acc3.0<1>:f   r35.0<1;1,0>:f    r103.0<1;1,0>:f  {Compacted,$0.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r29.0<1;0>:f      r98.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r34.0<1;0>:f      r102.0<1>:f     
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r88.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r28.0<1;0>:f      r97.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     r33.0<1;0>:f      r101.0<1>:f     
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r96.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r32.0<1;0>:f      r100.0<1>:f     
        mad (8|M0)               r43.0<1>:f    acc0.0<1;0>:f     acc1.0<1;0>:f     r84.0<1>:f      
L11896:
        join (8|M0)                          L12584                                
L11912:
(~f0.0) goto (8|M0)                          L12448                  L12448                
L11928:
        addc (8|M0)              r3.0<1>:ud    r104.0<1;1,0>:ud  r39.7<0;1,0>:ud  {AccWrEn,Compacted,A@1}
        add3 (8|M0)              r4.0<1>:ud    acc0.0<1;0>:ud    r110.0<1;0>:ud    r41.5<0>:ud     
        addc (8|M0)              r5.0<1>:ud    r3.0<1;1,0>:ud    0x80:ud              {AccWrEn,Compacted,I@2}
        mov (8|M0)               r6.0<2>:d     r3.0<1;1,0>:d                   
        mov (8|M0)               r6.1<2>:d     r4.0<1;1,0>:d                    {I@3}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r9.0<1>:ud    r3.0<1;1,0>:ud    0x100:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r12      r6      null:0  0x0            0x04403580           {A@3,$1} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r10.1<2>:ud   r8.0<1;1,0>:ud    r4.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r10.0<2>:d    r5.0<1;1,0>:d                   
        addc (8|M0)              r17.0<1>:ud   r3.0<1;1,0>:ud    0x180:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r20      r10     null:0  0x0            0x04403580           {A@2,$2} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r18.1<2>:ud   r16.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r18.0<2>:d    r9.0<1;1,0>:d                   
        add (8|M0)               r26.1<2>:ud   r24.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,I@2}
        send.ugm (8|M0)          r28      r18     null:0  0x0            0x04403580           {A@2,$3} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r26.0<2>:d    r17.0<1;1,0>:d                  
        send.ugm (8|M0)          r32      r26     null:0  0x0            0x04403580           {A@1,$4} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mul (8|M0)               acc0.0<1>:f   r15.0<1;1,0>:f    r90.0<1;1,0>:f   {Compacted,$1.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r14.0<1;0>:f      r89.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r13.0<1;0>:f      r87.0<1>:f      
        mul (8|M0)               acc1.0<1>:f   r23.0<1;1,0>:f    r94.0<1;1,0>:f   {Compacted,$2.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r12.0<1;0>:f      r85.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r22.0<1;0>:f      r93.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   r42.0<1;0>:f      acc0.0<1;0>:f     r86.0<1>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r21.0<1;0>:f      r92.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r31.0<1;1,0>:f    r99.0<1;1,0>:f   {Compacted,$3.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r20.0<1;0>:f      r91.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r30.0<1;0>:f      r95.0<1>:f      
        mul (8|M0)               acc3.0<1>:f   r35.0<1;1,0>:f    r103.0<1;1,0>:f  {Compacted,$4.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r29.0<1;0>:f      r98.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r34.0<1;0>:f      r102.0<1>:f     
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r88.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r28.0<1;0>:f      r97.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     r33.0<1;0>:f      r101.0<1>:f     
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r96.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r32.0<1;0>:f      r100.0<1>:f     
        mad (8|M0)               r42.0<1>:f    acc0.0<1;0>:f     acc1.0<1;0>:f     r84.0<1>:f      
L12448:
        join (8|M0)                          L12584                                
L12464:
(W)     add (1|M0)               r41.6<1>:d    r41.6<0;1,0>:d    1:w              
(W)     addc (1|M0)              r105.0<1>:ud  r41.7<0;1,0>:ud   0xD4:ud              {AccWrEn,A@1}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r41.6<0;1,0>:ud   r37.1<0;1,0>:ud  {I@2}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r37.2<1>:ud   r3.0<0;1,0>:ud    r37.2<0;1,0>:ud  {I@1}
(~f1.1) goto (8|M0)                          L12584                  L12584                
L12552:
(W)     mov (1|M0)               r41.7<1>:d    r105.0<0;1,0>:d                 
(W)     jmpi                                 L1264                                
L12584:
        join (8|M0)                          L14896                                
L12600:
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r2.0<0;1,0>:d     0:w              
(f1.0)  goto (8|M0)                          L14896                  L14896                
L12632:
(W)     mov (8|M0)               r4.0<1>:f     0.0:f                               {Compacted}
        mov (8|M0)               r4.0<1>:f     r49.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r2.1<1>:d     r37.0<0;1,0>:d    2:w               {Compacted}
(W)     mov (4|M0)               r5.0<1>:ud    r4.4<1;1,0>:ud                   {F@1}
        cmp (8|M0)    (eq)f1.1   null<1>:w     r39.0<1;1,0>:w    0:w              
(W)     addc (1|M0)              r106.0<1>:ud  r2.1<0;1,0>:ud    r1.4<0;1,0>:ud   {AccWrEn,I@3}
(W)     add (4|M0)               r6.0<1>:f     r4.0<1;1,0>:f     r5.0<1;1,0>:f    {I@3}
(W)     shr (1|M0)               r2.2<1>:ud    r37.0<0;1,0>:ud   30:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r6.4<1>:f     r6.0<0;1,0>:f     r6.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.5<1>:f     r6.1<0;1,0>:f     r6.3<0;1,0>:f   
(W)     add3 (1|M0)              r53.5<1>:ud   r3.0<0;0>:ud      r2.2<0;0>:ud      r1.5<0>:ud       {I@1}
(W)     add (1|M0)               r108.0<1>:f   r6.4<0;1,0>:f     r6.5<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L12864                  L12864                
L12824:
(W)     mov (1|M0)               r4.0<2>:f     r106.0<0;1,0>:f                  {Compacted}
(W)     mov (1|M0)               r4.1<2>:d     r53.5<0;1,0>:d                   {I@2}
(W)     send.ugm (1|M0)          null     r4      r108:1  0x0            0x02008584           {A@1,$5} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L12864:
        join (8|M0)                          L14896                                
L12880:
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r2.0<0;1,0>:d     1:w              
(f0.1)  goto (8|M0)                          L14896                  L14896                
L12912:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r48.0<1;1,0>:ud                 
        sync.nop                             null                             {Compacted,$5.src}
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.1<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r112.0<1>:f   r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L13144                  L13144                
L13048:
(W)     shl (1|M0)               r2.1<1>:d     r1.7<0;1,0>:d     2:w               {F@1}
(W)     shr (1|M0)               r4.0<1>:ud    r1.7<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r3.0<1>:ud    r106.0<0;1,0>:ud  r2.1<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r8.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r8.1<2>:ud    r6.0<0;0>:ud      r53.5<0;0>:ud     r4.0<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r8      r112:1  0x0            0x02008584           {A@1,$6} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L13144:
        join (8|M0)                          L14896                                
L13160:
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r2.0<0;1,0>:ud    0x2:uw             
(~f0.0) goto (8|M0)                          L14896                  L14896                
L13192:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r47.0<1;1,0>:ud                 
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.1<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r114.0<1>:f   r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L13424                  L13424                
L13320:
(W)     shl (1|M0)               r2.1<1>:d     r1.7<0;1,0>:d     3:w               {F@1}
(W)     shr (1|M0)               r4.0<1>:ud    r1.7<0;1,0>:ud    29:w              
(W)     addc (1|M0)              r3.0<1>:ud    r106.0<0;1,0>:ud  r2.1<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$6.src}
(W)     mov (1|M0)               r8.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r8.1<2>:ud    r6.0<0;0>:ud      r53.5<0;0>:ud     r4.0<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r8      r114:1  0x0            0x02008584           {A@1,$7} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L13424:
        join (8|M0)                          L14896                                
L13440:
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r2.0<0;1,0>:d     3:w              
(f1.0)  goto (8|M0)                          L14896                  L14896                
L13472:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r46.0<1;1,0>:ud                 
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.1<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r116.0<1>:f   r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L13720                  L13720                
L13600:
(W)     mul (1|M0)               acc0.0<1>:ud  r1.7<0;1,0>:ud    0xC:uw             
(W)     mach (1|M0)              r5.0<1>:ud    r1.7<0;1,0>:ud    0xC:ud              {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r3.0<1>:ud    r106.0<0;1,0>:ud  r4.0<0;1,0>:ud   {AccWrEn,I@1}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.allrd                           ($6,$7)                
(W)     mov (1|M0)               r8.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r8.1<2>:ud    r6.0<0;0>:ud      r53.5<0;0>:ud     r5.0<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r8      r116:1  0x0            0x02008584           {A@1,$8} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L13720:
        join (8|M0)                          L14896                                
L13736:
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r2.0<0;1,0>:ud    0x4:uw             
(~f0.1) goto (8|M0)                          L14896                  L14896                
L13768:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r45.0<1;1,0>:ud                 
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.1<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r118.0<1>:f   r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L14008                  L14008                
L13896:
(W)     shl (1|M0)               r2.1<1>:d     r1.7<0;1,0>:d     4:w               {F@1}
(W)     shr (1|M0)               r4.0<1>:ud    r1.7<0;1,0>:ud    28:w              
(W)     addc (1|M0)              r3.0<1>:ud    r106.0<0;1,0>:ud  r2.1<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.allrd                           ($6,$7,$8)                
(W)     mov (1|M0)               r8.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r8.1<2>:ud    r6.0<0;0>:ud      r53.5<0;0>:ud     r4.0<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r8      r118:1  0x0            0x02008584           {A@1,$9} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L14008:
        join (8|M0)                          L14896                                
L14024:
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r2.0<0;1,0>:d     5:w              
(f0.0)  goto (8|M0)                          L14896                  L14896                
L14056:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r44.0<1;1,0>:ud                 
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.1<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r120.0<1>:f   r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L14304                  L14304                
L14184:
(W)     mul (1|M0)               acc0.0<1>:ud  r1.7<0;1,0>:ud    0x14:uw             
(W)     mach (1|M0)              r5.0<1>:ud    r1.7<0;1,0>:ud    0x14:ud              {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r3.0<1>:ud    r106.0<0;1,0>:ud  r4.0<0;1,0>:ud   {AccWrEn,I@1}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.allrd                           ($6,$7,$8,$9)                
(W)     mov (1|M0)               r8.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r8.1<2>:ud    r6.0<0;0>:ud      r53.5<0;0>:ud     r5.0<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r8      r120:1  0x0            0x02008584           {A@1,$10} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L14304:
        join (8|M0)                          L14896                                
L14320:
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r2.0<0;1,0>:ud    0x6:uw             
(~f1.0) goto (8|M0)                          L14896                  L14896                
L14352:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r43.0<1;1,0>:ud                 
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.1<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r122.0<1>:f   r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L14600                  L14600                
L14480:
(W)     mul (1|M0)               acc0.0<1>:ud  r1.7<0;1,0>:ud    0x18:uw             
(W)     mach (1|M0)              r5.0<1>:ud    r1.7<0;1,0>:ud    0x18:ud              {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r3.0<1>:ud    r106.0<0;1,0>:ud  r4.0<0;1,0>:ud   {AccWrEn,I@1}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.allrd                           ($6,$7,$8,$9,$10)                
(W)     mov (1|M0)               r8.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r8.1<2>:ud    r6.0<0;0>:ud      r53.5<0;0>:ud     r5.0<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r8      r122:1  0x0            0x02008584           {A@1,$11} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L14600:
        join (8|M0)                          L14896                                
L14616:
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r2.0<0;1,0>:d     7:w              
(f0.1)  goto (8|M0)                          L14896                  L14896                
L14648:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r42.0<1;1,0>:ud                 
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.1<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r124.0<1>:f   r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L14896                  L14896                
L14776:
(W)     mul (1|M0)               acc0.0<1>:ud  r1.7<0;1,0>:ud    0x1C:uw             
(W)     mach (1|M0)              r5.0<1>:ud    r1.7<0;1,0>:ud    0x1C:ud              {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r3.0<1>:ud    r106.0<0;1,0>:ud  r4.0<0;1,0>:ud   {AccWrEn,I@1}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.allrd                           ($6,$7,$8,$9,$10,$11)                
(W)     mov (1|M0)               r8.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r8.1<2>:ud    r6.0<0;0>:ud      r53.5<0;0>:ud     r5.0<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r8      r124:1  0x0            0x02008584           {A@1,$12} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L14896:
        join (8|M0)                          L14912                                
L14912:
(W)     mov (8|M0)               r127.0<1>:f   r36.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L14936:
(W)     mov (16|M0)              null<1>:ud    0x1636A74:ud                             
(W)     mov (16|M0)              null<1>:ud    0xA9EC0407:ud                             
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
