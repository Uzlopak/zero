L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r36.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     mov (2|M0)               r38.0<1>:ud   r2.4<1;1,0>:ud                   // best; r2 is scratch from here on
(W)     shl (1|M0)               r2.1<1>:d     r36.1<0;1,0>:d    4:w               {Compacted,A@1}
(W)     add (1|M0)               r37.0<1>:d    r36.8<0;1,0>:ub   r2.1<0;1,0>:d    {I@1}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r37.0<0;1,0>:ud   r1.7<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L15056                  L15056                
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
        goto (8|M0)                          L488                  L12744                
L488:
        join (8|M0)                          L12744                                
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
(W)     mov (1|M0)               r53.10<1>:uw  f0.0<0;1,0>:uw                   {Compacted}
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
(W)     mov (1|M0)               r41.6<1>:f    0xF0F0F0F:f                              
        mov (8|M0)               r42.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r43.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r44.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r45.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r46.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r47.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r48.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r49.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r41.7<1>:d    0:w                              
(W)     mov (1|M0)               r53.0<1>:f    r41.0<0;1,0>:f                   {Compacted}
        xor (8|M0)               r51.0<1>:d    r50.0<1;1,0>:d    16:w               {Compacted}
(W)     mov (1|M0)               r41.3<1>:d    r6.0<0;1,0>:d                   
(W)     mov (1|M0)               r39.5<1>:ud   r5.0<0;1,0>:ud                  
(W)     mov (1|M0)               r53.9<1>:uw   f1.1<0;1,0>:uw                  
(W)     mov (1|M0)               r41.4<1>:d    r8.0<0;1,0>:d                   
(W)     mov (1|M0)               r39.6<1>:ud   r7.0<0;1,0>:ud                  
(W)     mov (1|M0)               r53.8<1>:uw   f1.0<0;1,0>:uw                   {Compacted}
(W)     mov (1|M0)               r53.7<1>:uw   f0.1<0;1,0>:uw                  
(W)     mov (1|M0)               r41.5<1>:d    r4.0<0;1,0>:d                   
(W)     mov (1|M0)               r53.6<1>:uw   f0.0<0;1,0>:uw                   {Compacted}
(W)     mov (1|M0)               r39.7<1>:ud   r3.0<0;1,0>:ud                  
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r2.0<0;1,0>:ud    0x5:uw             
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r2.0<0;1,0>:ud    0x6:uw             
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r2.0<0;1,0>:ud    0x7:uw             
L1248:
(W)     addc (1|M0)              r3.0<1>:ud    r53.0<0;1,0>:ud   0xD0:ud              {AccWrEn,F@1}
(W)     mov (1|M0)               r2.4<2>:d     r53.0<0;1,0>:d                  
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r5.0<1>:ud    r53.0<0;1,0>:ud   0xC0:ud              {AccWrEn}
(W)     mov (1|M0)               r2.5<2>:d     r37.2<0;1,0>:d                  
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r7.0<1>:ud    r53.0<0;1,0>:ud   0x80:ud              {AccWrEn}
(W)     mov (2|M0)               r11.0<1>:ud   r2.4<1;1,0>:ud                   {I@3}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r2.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add (1|M0)               r2.3<2>:ud    r8.0<0;1,0>:ud    r37.2<0;1,0>:ud  {I@2}
(W)     send.ugm (1|M0)          r14      r11     null:0  0x0            0x0220D580           {$1} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (2|M0)               r9.0<1>:ud    r2.2<1;1,0>:ud                   {I@1}
(W)     mov (1|M0)               r12.0<2>:f    r5.0<0;1,0>:f                    {Compacted}
        sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          r10      r9      null:0  0x0            0x0210C580           {$2} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     add (1|M0)               r12.1<2>:ud   r6.0<0;1,0>:ud    r37.2<0;1,0>:ud 
(W)     mov (1|M0)               r16.0<2>:f    r3.0<0;1,0>:f                    {Compacted}
(W)     send.ugm (1|M0)          r55      r12     null:0  0x0            0x0210B580           {A@1,$3} // wr:1+0, rd:1; load.ugm.d32x4t.a64
(W)     add (1|M0)               r16.1<2>:ud   r4.0<0;1,0>:ud    r37.2<0;1,0>:ud 
(W)     shl (1|M0)               r2.1<1>:d     r41.7<0;1,0>:d    8:w              
(W)     send.ugm (1|M0)          r8       r16     null:0  0x0            0x04100B80           {A@1,$4} // wr:2+0, rd:1; load.ugm.d16u32.a64
(W)     mov (1|M0)               f1.1<1>:uw    r53.10<0;1,0>:uw                
(W)     shl (1|M0)               r2.2<1>:d     r2.1<0;1,0>:d     2:w               {I@2}
(W)     shr (1|M0)               r8.1<1>:ud    r2.1<0;1,0>:ud    30:w               {$4.dst}
        addc (8|M0)              r56.0<1>:ud   r52.0<1;1,0>:ud   r2.2<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        add3 (8|M0)              r58.0<1>:ud   acc0.0<1;0>:ud    r54.0<1;0>:ud     r8.1<0>:ud       {I@2}
        shr (8|M0)               acc0.0<1>:ud  r14.0<1;1,0>:ud   4:w               {$1.dst}
        shr (8|M0)               acc2.0<1>:ud  r15.0<1;1,0>:ud   4:w              
        shl (8|M0)               r13.0<1>:d    r10.0<1;1,0>:d    4:w               {Compacted,$2.dst}
        shl (8|M0)               r17.0<1>:d    r10.0<1;1,0>:d    2:w               {Compacted}
        shr (8|M0)               r20.0<1>:ud   r10.0<1;1,0>:ud   2:w              
        and (8|M0)               r9.0<1>:d     r10.0<1;1,0>:d    808464432:d              
        and (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    808464432:d               {I@4}
        and (8|M0)               r17.0<1>:d    r17.0<1;1,0>:d    808464432:d               {I@4}
        and (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    808464432:d               {I@4}
        bfn.0xF8 (8|M0)          r9.0<1>:ud    acc0.0<1;0>:ud    r41.6<0;0>:ud     r9.0<1>:ud       {I@4} // s0&s1|s2
        bfn.0xF8 (8|M0)          r4.0<1>:ud    r14.0<1;0>:ud     r41.6<0;0>:ud     r13.0<1>:ud      {I@4} // s0&s1|s2
        bfn.0xF8 (8|M0)          r3.0<1>:ud    r15.0<1;0>:ud     r41.6<0;0>:ud     r17.0<1>:ud      {I@4} // s0&s1|s2
        bfn.0xF8 (8|M0)          r20.0<1>:ud   acc2.0<1;0>:ud    r41.6<0;0>:ud     r20.0<1>:ud      {I@4} // s0&s1|s2
        add (8|M0)               acc0.0<1>:d   r9.0<1;1,0>:d     1616928864:d               {I@4}
        add (8|M0)               acc2.0<1>:d   r4.0<1;1,0>:d     1616928864:d               {I@4}
        add (8|M0)               r11.0<1>:d    r3.0<1;1,0>:d     1616928864:d               {I@4}
        add (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    1616928864:d               {I@4}
        shr (8|M0)               r7.0<1>:ud    r55.0<0;1,0>:ud   r50.0<1;1,0>:d   {$3.dst}
        shr (8|M0)               r15.0<1>:ud   r55.1<0;1,0>:ud   r50.0<1;1,0>:d  
        shr (8|M0)               r6.0<1>:ud    r55.0<0;1,0>:ud   r51.0<1;1,0>:d  
        xor (8|M0)               r13.0<1>:d    acc0.0<1;1,0>:d   -2139062144:d              
        shr (8|M0)               r4.0<1>:ud    r55.1<0;1,0>:ud   r51.0<1;1,0>:d  
        xor (8|M0)               r10.0<1>:d    acc2.0<1;1,0>:d   -2139062144:d              
        xor (8|M0)               r12.0<1>:d    r11.0<1;1,0>:d    -2139062144:d               {I@7}
        xor (8|M0)               r14.0<1>:d    r20.0<1;1,0>:d    -2139062144:d               {I@7}
(W)     mov (1|M0)               r53.1<1>:f    r8.0<0;1,0>:hf                  
        mov (8|M0)               r3.0<1>:f     r7.0<4;1,0>:b                    {I@7}
        mov (8|M0)               r16.0<1>:f    r6.0<4;1,0>:b                    {I@6}
        mov (8|M0)               r22.0<4>:ub   r13.1<4;1,0>:ub                  {I@5}
        mov (8|M0)               r5.0<1>:f     r15.0<4;1,0>:b                  
        mov (8|M0)               r11.0<1>:f    r4.0<4;1,0>:b                    {A@3}
        mov (8|M0)               r9.0<4>:ub    r10.1<4;1,0>:ub                 
        mov (8|M0)               r17.0<4>:ub   r10.2<4;1,0>:ub                 
        mov (8|M0)               r18.0<4>:ub   r10.3<4;1,0>:ub                 
        mov (8|M0)               r19.0<4>:ub   r12.1<4;1,0>:ub                 
        mov (8|M0)               r20.0<4>:ub   r12.2<4;1,0>:ub                 
        mov (8|M0)               r21.0<4>:ub   r12.3<4;1,0>:ub                 
        mov (8|M0)               r23.0<4>:ub   r14.3<4;1,0>:ub                  {I@7}
        mov (8|M0)               r7.0<4>:ub    r13.2<4;1,0>:ub                  {F@4}
        mov (8|M0)               r6.0<4>:ub    r13.3<4;1,0>:ub                  {F@3}
        mov (8|M0)               r15.0<4>:ub   r14.1<4;1,0>:ub                  {F@2}
        mov (8|M0)               r4.0<4>:ub    r14.2<4;1,0>:ub                  {F@1}
        mov (8|M0)               r69.0<1>:f    r13.0<4;1,0>:b                  
        mov (8|M0)               r60.0<1>:f    r10.0<4;1,0>:b                  
        mov (8|M0)               r65.0<1>:f    r12.0<4;1,0>:b                  
        mov (8|M0)               r74.0<1>:f    r14.0<4;1,0>:b                  
        mul (8|M0)               r59.0<1>:f    r53.1<0;1,0>:f    r3.0<1;1,0>:f    {Compacted}
        mul (8|M0)               r57.0<1>:f    r53.1<0;1,0>:f    r16.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r70.0<1>:f    r22.0<4;1,0>:b                  
        mul (8|M0)               r64.0<1>:f    r53.1<0;1,0>:f    r5.0<1;1,0>:f    {Compacted}
        mul (8|M0)               r72.0<1>:f    r53.1<0;1,0>:f    r11.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r61.0<1>:f    r9.0<4;1,0>:b                    {I@7}
        mov (8|M0)               r62.0<1>:f    r17.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r63.0<1>:f    r18.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r66.0<1>:f    r19.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r67.0<1>:f    r20.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r68.0<1>:f    r21.0<4;1,0>:b                   {I@6}
        mov (8|M0)               r77.0<1>:f    r23.0<4;1,0>:b                   {I@5}
        mov (8|M0)               r71.0<1>:f    r7.0<4;1,0>:b                    {I@4}
        mov (8|M0)               r73.0<1>:f    r6.0<4;1,0>:b                    {I@3}
        mov (8|M0)               r75.0<1>:f    r15.0<4;1,0>:b                   {I@2}
        mov (8|M0)               r76.0<1>:f    r4.0<4;1,0>:b                    {I@1}
(f1.1)  goto (8|M0)                          L3080                  L3080                
L2584:
        addc (8|M0)              r3.0<1>:ud    r56.0<1;1,0>:ud   0x80:ud              {AccWrEn,Compacted}
        mov (8|M0)               r4.0<2>:d     r56.0<1;1,0>:d                   {F@1}
        mov (8|M0)               r4.1<2>:d     r58.0<1;1,0>:d                  
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r7.0<1>:ud    r56.0<1;1,0>:ud   0x100:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r8       r4      null:0  0x0            0x04403580           {A@3,$5} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r12.1<2>:ud   r6.0<1;1,0>:ud    r58.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r12.0<2>:d    r3.0<1;1,0>:d                   
        addc (8|M0)              r15.0<1>:ud   r56.0<1;1,0>:ud   0x180:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r16      r12     null:0  0x0            0x04403580           {A@2,$6} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r20.1<2>:ud   r14.0<1;1,0>:ud   r58.0<1;1,0>:ud  {Compacted}
        mov (8|M0)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r20.0<2>:d    r7.0<1;1,0>:d                   
        add (8|M0)               r28.1<2>:ud   r22.0<1;1,0>:ud   r58.0<1;1,0>:ud  {Compacted,I@2}
        send.ugm (8|M0)          r24      r20     null:0  0x0            0x04403580           {A@2,$7} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r28.0<2>:d    r15.0<1;1,0>:d                  
        send.ugm (8|M0)          r32      r28     null:0  0x0            0x04403580           {A@1,$8} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mul (8|M0)               acc0.0<1>:f   r11.0<1;1,0>:f    r63.0<1;1,0>:f   {Compacted,$5.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r10.0<1;0>:f      r62.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r9.0<1;0>:f       r61.0<1>:f      
        mul (8|M0)               acc1.0<1>:f   r19.0<1;1,0>:f    r68.0<1;1,0>:f   {Compacted,$6.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r8.0<1;0>:f       r60.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r18.0<1;0>:f      r67.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   r49.0<1;0>:f      acc0.0<1;0>:f     r59.0<1>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r17.0<1;0>:f      r66.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r27.0<1;1,0>:f    r73.0<1;1,0>:f   {Compacted,$7.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r16.0<1;0>:f      r65.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r26.0<1;0>:f      r71.0<1>:f      
        mul (8|M0)               acc3.0<1>:f   r35.0<1;1,0>:f    r77.0<1;1,0>:f   {Compacted,$8.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r25.0<1;0>:f      r70.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r34.0<1;0>:f      r76.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r57.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r24.0<1;0>:f      r69.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     r33.0<1;0>:f      r75.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r64.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r32.0<1;0>:f      r74.0<1>:f      
        mad (8|M0)               r49.0<1>:f    acc0.0<1;0>:f     acc1.0<1;0>:f     r72.0<1>:f      
L3080:
        join (8|M0)                          L12744                                
L3096:
(W)     mov (1|M0)               f1.1<1>:uw    r53.9<0;1,0>:uw                 
(~f1.1) goto (8|M0)                          L3648                  L3648                
L3128:
        addc (8|M0)              r3.0<1>:ud    r56.0<1;1,0>:ud   r37.7<0;1,0>:ud  {AccWrEn,Compacted,A@1}
        add3 (8|M0)              r4.0<1>:ud    acc0.0<1;0>:ud    r58.0<1;0>:ud     r41.1<0>:ud     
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
        mul (8|M0)               acc0.0<1>:f   r15.0<1;1,0>:f    r63.0<1;1,0>:f   {Compacted,$9.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r14.0<1;0>:f      r62.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r13.0<1;0>:f      r61.0<1>:f      
        mul (8|M0)               acc1.0<1>:f   r23.0<1;1,0>:f    r68.0<1;1,0>:f   {Compacted,$10.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r12.0<1;0>:f      r60.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r22.0<1;0>:f      r67.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   r48.0<1;0>:f      acc0.0<1;0>:f     r59.0<1>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r21.0<1;0>:f      r66.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r31.0<1;1,0>:f    r73.0<1;1,0>:f   {Compacted,$11.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r20.0<1;0>:f      r65.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r30.0<1;0>:f      r71.0<1>:f      
        mul (8|M0)               acc3.0<1>:f   r35.0<1;1,0>:f    r77.0<1;1,0>:f   {Compacted,$12.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r29.0<1;0>:f      r70.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r34.0<1;0>:f      r76.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r57.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r28.0<1;0>:f      r69.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     r33.0<1;0>:f      r75.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r64.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r32.0<1;0>:f      r74.0<1>:f      
        mad (8|M0)               r48.0<1>:f    acc0.0<1;0>:f     acc1.0<1;0>:f     r72.0<1>:f      
L3648:
        join (8|M0)                          L12744                                
L3664:
(W)     mov (1|M0)               f1.1<1>:uw    r53.8<0;1,0>:uw                 
(~f1.1) goto (8|M0)                          L4216                  L4216                
L3696:
        addc (8|M0)              r3.0<1>:ud    r56.0<1;1,0>:ud   r37.3<0;1,0>:ud  {AccWrEn,Compacted,A@1}
        add3 (8|M0)              r4.0<1>:ud    acc0.0<1;0>:ud    r58.0<1;0>:ud     r37.4<0>:ud     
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
        mul (8|M0)               acc0.0<1>:f   r15.0<1;1,0>:f    r63.0<1;1,0>:f   {Compacted,$13.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r14.0<1;0>:f      r62.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r13.0<1;0>:f      r61.0<1>:f      
        mul (8|M0)               acc1.0<1>:f   r23.0<1;1,0>:f    r68.0<1;1,0>:f   {Compacted,$14.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r12.0<1;0>:f      r60.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r22.0<1;0>:f      r67.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   r47.0<1;0>:f      acc0.0<1;0>:f     r59.0<1>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r21.0<1;0>:f      r66.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r31.0<1;1,0>:f    r73.0<1;1,0>:f   {Compacted,$15.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r20.0<1;0>:f      r65.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r30.0<1;0>:f      r71.0<1>:f      
        mul (8|M0)               acc3.0<1>:f   r35.0<1;1,0>:f    r77.0<1;1,0>:f   {Compacted,$0.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r29.0<1;0>:f      r70.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r34.0<1;0>:f      r76.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r57.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r28.0<1;0>:f      r69.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     r33.0<1;0>:f      r75.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r64.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r32.0<1;0>:f      r74.0<1>:f      
        mad (8|M0)               r47.0<1>:f    acc0.0<1;0>:f     acc1.0<1;0>:f     r72.0<1>:f      
L4216:
        join (8|M0)                          L12744                                
L4232:
(W)     mov (1|M0)               f1.1<1>:uw    r53.7<0;1,0>:uw                 
(~f1.1) goto (8|M0)                          L4784                  L4784                
L4264:
        addc (8|M0)              r3.0<1>:ud    r56.0<1;1,0>:ud   r39.4<0;1,0>:ud  {AccWrEn,Compacted,A@1}
        add3 (8|M0)              r4.0<1>:ud    acc0.0<1;0>:ud    r58.0<1;0>:ud     r41.2<0>:ud     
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
        mul (8|M0)               acc0.0<1>:f   r15.0<1;1,0>:f    r63.0<1;1,0>:f   {Compacted,$1.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r14.0<1;0>:f      r62.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r13.0<1;0>:f      r61.0<1>:f      
        mul (8|M0)               acc1.0<1>:f   r23.0<1;1,0>:f    r68.0<1;1,0>:f   {Compacted,$2.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r12.0<1;0>:f      r60.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r22.0<1;0>:f      r67.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   r46.0<1;0>:f      acc0.0<1;0>:f     r59.0<1>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r21.0<1;0>:f      r66.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r31.0<1;1,0>:f    r73.0<1;1,0>:f   {Compacted,$3.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r20.0<1;0>:f      r65.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r30.0<1;0>:f      r71.0<1>:f      
        mul (8|M0)               acc3.0<1>:f   r35.0<1;1,0>:f    r77.0<1;1,0>:f   {Compacted,$4.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r29.0<1;0>:f      r70.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r34.0<1;0>:f      r76.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r57.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r28.0<1;0>:f      r69.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     r33.0<1;0>:f      r75.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r64.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r32.0<1;0>:f      r74.0<1>:f      
        mad (8|M0)               r46.0<1>:f    acc0.0<1;0>:f     acc1.0<1;0>:f     r72.0<1>:f      
L4784:
        join (8|M0)                          L12744                                
L4800:
(W)     mov (1|M0)               f1.1<1>:uw    r53.6<0;1,0>:uw                 
(~f1.1) goto (8|M0)                          L5352                  L5352                
L4832:
        addc (8|M0)              r3.0<1>:ud    r56.0<1;1,0>:ud   r37.5<0;1,0>:ud  {AccWrEn,Compacted,A@1}
        add3 (8|M0)              r4.0<1>:ud    acc0.0<1;0>:ud    r58.0<1;0>:ud     r37.6<0>:ud     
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
        mul (8|M0)               acc0.0<1>:f   r15.0<1;1,0>:f    r63.0<1;1,0>:f   {Compacted,$5.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r14.0<1;0>:f      r62.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r13.0<1;0>:f      r61.0<1>:f      
        mul (8|M0)               acc1.0<1>:f   r23.0<1;1,0>:f    r68.0<1;1,0>:f   {Compacted,$6.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r12.0<1;0>:f      r60.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r22.0<1;0>:f      r67.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   r45.0<1;0>:f      acc0.0<1;0>:f     r59.0<1>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r21.0<1;0>:f      r66.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r31.0<1;1,0>:f    r73.0<1;1,0>:f   {Compacted,$7.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r20.0<1;0>:f      r65.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r30.0<1;0>:f      r71.0<1>:f      
        mul (8|M0)               acc3.0<1>:f   r35.0<1;1,0>:f    r77.0<1;1,0>:f   {Compacted,$8.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r29.0<1;0>:f      r70.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r34.0<1;0>:f      r76.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r57.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r28.0<1;0>:f      r69.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     r33.0<1;0>:f      r75.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r64.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r32.0<1;0>:f      r74.0<1>:f      
        mad (8|M0)               r45.0<1>:f    acc0.0<1;0>:f     acc1.0<1;0>:f     r72.0<1>:f      
L5352:
        join (8|M0)                          L12744                                
L5368:
(~f1.0) goto (8|M0)                          L5904                  L5904                
L5384:
        addc (8|M0)              r3.0<1>:ud    r56.0<1;1,0>:ud   r39.5<0;1,0>:ud  {AccWrEn,Compacted,A@1}
        add3 (8|M0)              r4.0<1>:ud    acc0.0<1;0>:ud    r58.0<1;0>:ud     r41.3<0>:ud     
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
        mul (8|M0)               acc0.0<1>:f   r15.0<1;1,0>:f    r63.0<1;1,0>:f   {Compacted,$9.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r14.0<1;0>:f      r62.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r13.0<1;0>:f      r61.0<1>:f      
        mul (8|M0)               acc1.0<1>:f   r23.0<1;1,0>:f    r68.0<1;1,0>:f   {Compacted,$10.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r12.0<1;0>:f      r60.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r22.0<1;0>:f      r67.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   r44.0<1;0>:f      acc0.0<1;0>:f     r59.0<1>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r21.0<1;0>:f      r66.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r31.0<1;1,0>:f    r73.0<1;1,0>:f   {Compacted,$11.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r20.0<1;0>:f      r65.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r30.0<1;0>:f      r71.0<1>:f      
        mul (8|M0)               acc3.0<1>:f   r35.0<1;1,0>:f    r77.0<1;1,0>:f   {Compacted,$12.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r29.0<1;0>:f      r70.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r34.0<1;0>:f      r76.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r57.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r28.0<1;0>:f      r69.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     r33.0<1;0>:f      r75.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r64.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r32.0<1;0>:f      r74.0<1>:f      
        mad (8|M0)               r44.0<1>:f    acc0.0<1;0>:f     acc1.0<1;0>:f     r72.0<1>:f      
L5904:
        join (8|M0)                          L12744                                
L5920:
(~f0.1) goto (8|M0)                          L6456                  L6456                
L5936:
        addc (8|M0)              r3.0<1>:ud    r56.0<1;1,0>:ud   r39.6<0;1,0>:ud  {AccWrEn,Compacted,A@1}
        add3 (8|M0)              r4.0<1>:ud    acc0.0<1;0>:ud    r58.0<1;0>:ud     r41.4<0>:ud     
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
        mul (8|M0)               acc0.0<1>:f   r15.0<1;1,0>:f    r63.0<1;1,0>:f   {Compacted,$13.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r14.0<1;0>:f      r62.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r13.0<1;0>:f      r61.0<1>:f      
        mul (8|M0)               acc1.0<1>:f   r23.0<1;1,0>:f    r68.0<1;1,0>:f   {Compacted,$14.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r12.0<1;0>:f      r60.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r22.0<1;0>:f      r67.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   r43.0<1;0>:f      acc0.0<1;0>:f     r59.0<1>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r21.0<1;0>:f      r66.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r31.0<1;1,0>:f    r73.0<1;1,0>:f   {Compacted,$15.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r20.0<1;0>:f      r65.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r30.0<1;0>:f      r71.0<1>:f      
        mul (8|M0)               acc3.0<1>:f   r35.0<1;1,0>:f    r77.0<1;1,0>:f   {Compacted,$0.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r29.0<1;0>:f      r70.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r34.0<1;0>:f      r76.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r57.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r28.0<1;0>:f      r69.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     r33.0<1;0>:f      r75.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r64.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r32.0<1;0>:f      r74.0<1>:f      
        mad (8|M0)               r43.0<1>:f    acc0.0<1;0>:f     acc1.0<1;0>:f     r72.0<1>:f      
L6456:
        join (8|M0)                          L12744                                
L6472:
(~f0.0) goto (8|M0)                          L7008                  L7008                
L6488:
        addc (8|M0)              r3.0<1>:ud    r56.0<1;1,0>:ud   r39.7<0;1,0>:ud  {AccWrEn,Compacted,A@1}
        add3 (8|M0)              r4.0<1>:ud    acc0.0<1;0>:ud    r58.0<1;0>:ud     r41.5<0>:ud     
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
        mul (8|M0)               acc0.0<1>:f   r15.0<1;1,0>:f    r63.0<1;1,0>:f   {Compacted,$1.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r14.0<1;0>:f      r62.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r13.0<1;0>:f      r61.0<1>:f      
        mul (8|M0)               acc1.0<1>:f   r23.0<1;1,0>:f    r68.0<1;1,0>:f   {Compacted,$2.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r12.0<1;0>:f      r60.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r22.0<1;0>:f      r67.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   r42.0<1;0>:f      acc0.0<1;0>:f     r59.0<1>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r21.0<1;0>:f      r66.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r31.0<1;1,0>:f    r73.0<1;1,0>:f   {Compacted,$3.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r20.0<1;0>:f      r65.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r30.0<1;0>:f      r71.0<1>:f      
        mul (8|M0)               acc3.0<1>:f   r35.0<1;1,0>:f    r77.0<1;1,0>:f   {Compacted,$4.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r29.0<1;0>:f      r70.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r34.0<1;0>:f      r76.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r57.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r28.0<1;0>:f      r69.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     r33.0<1;0>:f      r75.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r64.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r32.0<1;0>:f      r74.0<1>:f      
        mad (8|M0)               r42.0<1>:f    acc0.0<1;0>:f     acc1.0<1;0>:f     r72.0<1>:f      
L7008:
        join (8|M0)                          L12744                                
L7024:
(W)     addc (1|M0)              r3.0<1>:ud    r53.0<0;1,0>:ud   0x40:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               f1.1<1>:uw    r53.10<0;1,0>:uw                
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r5.0<1>:ud    r53.0<0;1,0>:ud   0xA0:ud              {AccWrEn}
(W)     mov (1|M0)               r2.4<2>:d     r3.0<0;1,0>:d                    {I@4}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r2.2<2>:d     r5.0<0;1,0>:d                    {I@3}
(W)     add (1|M0)               r2.3<2>:ud    r6.0<0;1,0>:ud    r37.2<0;1,0>:ud  {I@2}
(W)     add (1|M0)               r2.5<2>:ud    r4.0<0;1,0>:ud    r37.2<0;1,0>:ud 
(W)     mov (2|M0)               r7.0<1>:ud    r2.2<1;1,0>:ud                   {I@2}
(W)     mov (2|M0)               r9.0<1>:ud    r2.4<1;1,0>:ud                   {I@2}
(W)     send.ugm (1|M0)          r8       r7      null:0  0x0            0x0210C580           {A@2,$5} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     send.ugm (1|M0)          r10      r9      null:0  0x0            0x0220D580           {A@1,$6} // wr:1+0, rd:2; load.ugm.d32x16t.a64
        addc (8|M0)              r93.0<1>:ud   r56.0<1;1,0>:ud   0x200:ud              {AccWrEn,Compacted}
        add (8|M0)               r94.0<1>:ud   acc0.0<1;1,0>:ud  r58.0<1;1,0>:ud 
        shl (8|M0)               r12.0<1>:d    r8.0<1;1,0>:d     4:w               {Compacted,$5.dst}
        shl (8|M0)               r13.0<1>:d    r8.0<1;1,0>:d     2:w               {Compacted}
        shr (8|M0)               r16.0<1>:ud   r8.0<1;1,0>:ud    2:w              
        and (8|M0)               r4.0<1>:d     r8.0<1;1,0>:d     808464432:d              
        shr (8|M0)               acc0.0<1>:ud  r10.0<1;1,0>:ud   4:w               {$6.dst}
        shr (8|M0)               acc2.0<1>:ud  r11.0<1;1,0>:ud   4:w              
        and (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    808464432:d               {I@6}
        and (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    808464432:d               {I@6}
        and (8|M0)               r16.0<1>:d    r16.0<1;1,0>:d    808464432:d               {I@6}
        bfn.0xF8 (8|M0)          r4.0<1>:ud    acc0.0<1;0>:ud    r41.6<0;0>:ud     r4.0<1>:ud       {I@6} // s0&s1|s2
        bfn.0xF8 (8|M0)          r5.0<1>:ud    r10.0<1;0>:ud     r41.6<0;0>:ud     r12.0<1>:ud      {I@4} // s0&s1|s2
        bfn.0xF8 (8|M0)          r7.0<1>:ud    r11.0<1;0>:ud     r41.6<0;0>:ud     r13.0<1>:ud      {I@4} // s0&s1|s2
        bfn.0xF8 (8|M0)          r16.0<1>:ud   acc2.0<1;0>:ud    r41.6<0;0>:ud     r16.0<1>:ud      {I@4} // s0&s1|s2
        add (8|M0)               acc0.0<1>:d   r4.0<1;1,0>:d     1616928864:d               {I@4}
        add (8|M0)               acc2.0<1>:d   r5.0<1;1,0>:d     1616928864:d               {I@4}
        add (8|M0)               r14.0<1>:d    r7.0<1;1,0>:d     1616928864:d               {I@4}
        add (8|M0)               r16.0<1>:d    r16.0<1;1,0>:d    1616928864:d               {I@4}
        shr (8|M0)               r6.0<1>:ud    r55.3<0;1,0>:ud   r50.0<1;1,0>:d  
        shr (8|M0)               r12.0<1>:ud   r55.2<0;1,0>:ud   r50.0<1;1,0>:d  
        shr (8|M0)               r10.0<1>:ud   r55.2<0;1,0>:ud   r51.0<1;1,0>:d  
        shr (8|M0)               r3.0<1>:ud    r55.3<0;1,0>:ud   r51.0<1;1,0>:d  
        xor (8|M0)               r17.0<1>:d    acc0.0<1;1,0>:d   -2139062144:d              
        xor (8|M0)               r15.0<1>:d    acc2.0<1;1,0>:d   -2139062144:d              
        xor (8|M0)               r8.0<1>:d     r14.0<1;1,0>:d    -2139062144:d               {I@7}
        xor (8|M0)               r18.0<1>:d    r16.0<1;1,0>:d    -2139062144:d               {I@7}
        mov (8|M0)               r11.0<1>:f    r6.0<4;1,0>:b                    {I@7}
        mov (8|M0)               r5.0<1>:f     r12.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r7.0<1>:f     r10.0<4;1,0>:b                   {I@6}
        mov (8|M0)               r13.0<1>:f    r3.0<4;1,0>:b                    {I@5}
        mov (8|M0)               r21.0<4>:ub   r17.1<4;1,0>:ub                  {I@4}
        mov (8|M0)               r22.0<4>:ub   r17.2<4;1,0>:ub                 
        mov (8|M0)               r9.0<4>:ub    r15.1<4;1,0>:ub                  {I@5}
        mov (8|M0)               r14.0<4>:ub   r15.2<4;1,0>:ub                 
        mov (8|M0)               r4.0<4>:ub    r15.3<4;1,0>:ub                 
        mov (8|M0)               r16.0<4>:ub   r8.1<4;1,0>:ub                   {I@7}
        mov (8|M0)               r19.0<4>:ub   r8.2<4;1,0>:ub                  
        mov (8|M0)               r20.0<4>:ub   r8.3<4;1,0>:ub                  
        mov (8|M0)               r6.0<4>:ub    r18.2<4;1,0>:ub                  {A@4}
        mov (8|M0)               r12.0<4>:ub   r17.3<4;1,0>:ub                  {F@3}
        mov (8|M0)               r10.0<4>:ub   r18.1<4;1,0>:ub                  {F@2}
        mov (8|M0)               r3.0<4>:ub    r18.3<4;1,0>:ub                  {F@1}
        mov (8|M0)               r97.0<1>:f    r17.0<4;1,0>:b                  
        mov (8|M0)               r80.0<1>:f    r15.0<4;1,0>:b                  
        mov (8|M0)               r88.0<1>:f    r8.0<4;1,0>:b                   
        mov (8|M0)               r90.0<1>:f    r18.0<4;1,0>:b                  
        mul (8|M0)               r96.0<1>:f    r53.1<0;1,0>:f    r11.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r86.0<1>:f    r53.1<0;1,0>:f    r5.0<1;1,0>:f    {Compacted}
        mul (8|M0)               r78.0<1>:f    r53.1<0;1,0>:f    r7.0<1;1,0>:f    {Compacted}
        mul (8|M0)               r79.0<1>:f    r53.1<0;1,0>:f    r13.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r98.0<1>:f    r21.0<4;1,0>:b                  
        mov (8|M0)               r92.0<1>:f    r22.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r81.0<1>:f    r9.0<4;1,0>:b                    {I@7}
        mov (8|M0)               r82.0<1>:f    r14.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r83.0<1>:f    r4.0<4;1,0>:b                    {I@7}
        mov (8|M0)               r89.0<1>:f    r16.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r84.0<1>:f    r19.0<4;1,0>:b                   {I@6}
        mov (8|M0)               r85.0<1>:f    r20.0<4;1,0>:b                   {I@5}
        mov (8|M0)               r99.0<1>:f    r6.0<4;1,0>:b                    {I@4}
        mov (8|M0)               r87.0<1>:f    r12.0<4;1,0>:b                   {I@3}
        mov (8|M0)               r100.0<1>:f   r10.0<4;1,0>:b                   {I@2}
        mov (8|M0)               r91.0<1>:f    r3.0<4;1,0>:b                    {I@1}
(f1.1)  goto (8|M0)                          L8680                  L8680                
L8184:
        addc (8|M0)              r3.0<1>:ud    r56.0<1;1,0>:ud   0x280:ud              {AccWrEn,Compacted,F@1}
        mov (8|M0)               r4.0<2>:d     r93.0<1;1,0>:d                  
        mov (8|M0)               r4.1<2>:d     r94.0<1;1,0>:d                  
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r7.0<1>:ud    r56.0<1;1,0>:ud   0x300:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r8       r4      null:0  0x0            0x04403580           {A@3,$7} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r12.1<2>:ud   r6.0<1;1,0>:ud    r58.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r12.0<2>:d    r3.0<1;1,0>:d                   
        addc (8|M0)              r15.0<1>:ud   r56.0<1;1,0>:ud   0x380:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r16      r12     null:0  0x0            0x04403580           {A@2,$8} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r20.1<2>:ud   r14.0<1;1,0>:ud   r58.0<1;1,0>:ud  {Compacted}
        mov (8|M0)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r20.0<2>:d    r7.0<1;1,0>:d                   
        add (8|M0)               r28.1<2>:ud   r22.0<1;1,0>:ud   r58.0<1;1,0>:ud  {Compacted,I@2}
        send.ugm (8|M0)          r24      r20     null:0  0x0            0x04403580           {A@2,$9} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r28.0<2>:d    r15.0<1;1,0>:d                  
        send.ugm (8|M0)          r32      r28     null:0  0x0            0x04403580           {A@1,$10} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mul (8|M0)               acc0.0<1>:f   r11.0<1;1,0>:f    r83.0<1;1,0>:f   {Compacted,$7.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r10.0<1;0>:f      r82.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r9.0<1;0>:f       r81.0<1>:f      
        mul (8|M0)               acc1.0<1>:f   r19.0<1;1,0>:f    r85.0<1;1,0>:f   {Compacted,$8.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r8.0<1;0>:f       r80.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r18.0<1;0>:f      r84.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   r49.0<1;0>:f      acc0.0<1;0>:f     r86.0<1>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r17.0<1;0>:f      r89.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r27.0<1;1,0>:f    r87.0<1;1,0>:f   {Compacted,$9.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r16.0<1;0>:f      r88.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r26.0<1;0>:f      r92.0<1>:f      
        mul (8|M0)               acc3.0<1>:f   r35.0<1;1,0>:f    r91.0<1;1,0>:f   {Compacted,$10.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r25.0<1;0>:f      r98.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r34.0<1;0>:f      r99.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r78.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r24.0<1;0>:f      r97.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     r33.0<1;0>:f      r100.0<1>:f     
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r96.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r32.0<1;0>:f      r90.0<1>:f      
        mad (8|M0)               r49.0<1>:f    acc0.0<1;0>:f     acc1.0<1;0>:f     r79.0<1>:f      
L8680:
        join (8|M0)                          L12744                                
L8696:
(W)     mov (1|M0)               f1.1<1>:uw    r53.9<0;1,0>:uw                 
(~f1.1) goto (8|M0)                          L9248                  L9248                
L8728:
        addc (8|M0)              r3.0<1>:ud    r93.0<1;1,0>:ud   r37.7<0;1,0>:ud  {AccWrEn,Compacted,A@1}
        add3 (8|M0)              r4.0<1>:ud    acc0.0<1;0>:ud    r94.0<1;0>:ud     r41.1<0>:ud     
        addc (8|M0)              r5.0<1>:ud    r3.0<1;1,0>:ud    0x80:ud              {AccWrEn,Compacted,I@2}
        mov (8|M0)               r6.0<2>:d     r3.0<1;1,0>:d                   
        mov (8|M0)               r6.1<2>:d     r4.0<1;1,0>:d                    {I@3}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r9.0<1>:ud    r3.0<1;1,0>:ud    0x100:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r12      r6      null:0  0x0            0x04403580           {A@3,$11} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r10.1<2>:ud   r8.0<1;1,0>:ud    r4.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r10.0<2>:d    r5.0<1;1,0>:d                   
        addc (8|M0)              r17.0<1>:ud   r3.0<1;1,0>:ud    0x180:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r20      r10     null:0  0x0            0x04403580           {A@2,$12} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r18.1<2>:ud   r16.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r18.0<2>:d    r9.0<1;1,0>:d                   
        add (8|M0)               r26.1<2>:ud   r24.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,I@2}
        send.ugm (8|M0)          r28      r18     null:0  0x0            0x04403580           {A@2,$13} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r26.0<2>:d    r17.0<1;1,0>:d                  
        send.ugm (8|M0)          r32      r26     null:0  0x0            0x04403580           {A@1,$14} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mul (8|M0)               acc0.0<1>:f   r15.0<1;1,0>:f    r83.0<1;1,0>:f   {Compacted,$11.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r14.0<1;0>:f      r82.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r13.0<1;0>:f      r81.0<1>:f      
        mul (8|M0)               acc1.0<1>:f   r23.0<1;1,0>:f    r85.0<1;1,0>:f   {Compacted,$12.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r12.0<1;0>:f      r80.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r22.0<1;0>:f      r84.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   r48.0<1;0>:f      acc0.0<1;0>:f     r86.0<1>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r21.0<1;0>:f      r89.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r31.0<1;1,0>:f    r87.0<1;1,0>:f   {Compacted,$13.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r20.0<1;0>:f      r88.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r30.0<1;0>:f      r92.0<1>:f      
        mul (8|M0)               acc3.0<1>:f   r35.0<1;1,0>:f    r91.0<1;1,0>:f   {Compacted,$14.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r29.0<1;0>:f      r98.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r34.0<1;0>:f      r99.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r78.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r28.0<1;0>:f      r97.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     r33.0<1;0>:f      r100.0<1>:f     
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r96.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r32.0<1;0>:f      r90.0<1>:f      
        mad (8|M0)               r48.0<1>:f    acc0.0<1;0>:f     acc1.0<1;0>:f     r79.0<1>:f      
L9248:
        join (8|M0)                          L12744                                
L9264:
(W)     mov (1|M0)               f1.1<1>:uw    r53.8<0;1,0>:uw                 
(~f1.1) goto (8|M0)                          L9816                  L9816                
L9296:
        addc (8|M0)              r3.0<1>:ud    r93.0<1;1,0>:ud   r37.3<0;1,0>:ud  {AccWrEn,Compacted,A@1}
        add3 (8|M0)              r4.0<1>:ud    acc0.0<1;0>:ud    r94.0<1;0>:ud     r37.4<0>:ud     
        addc (8|M0)              r5.0<1>:ud    r3.0<1;1,0>:ud    0x80:ud              {AccWrEn,Compacted,I@2}
        mov (8|M0)               r6.0<2>:d     r3.0<1;1,0>:d                   
        mov (8|M0)               r6.1<2>:d     r4.0<1;1,0>:d                    {I@3}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r9.0<1>:ud    r3.0<1;1,0>:ud    0x100:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r12      r6      null:0  0x0            0x04403580           {A@3,$15} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r10.1<2>:ud   r8.0<1;1,0>:ud    r4.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r10.0<2>:d    r5.0<1;1,0>:d                   
        addc (8|M0)              r17.0<1>:ud   r3.0<1;1,0>:ud    0x180:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r20      r10     null:0  0x0            0x04403580           {A@2,$0} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r18.1<2>:ud   r16.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r18.0<2>:d    r9.0<1;1,0>:d                   
        add (8|M0)               r26.1<2>:ud   r24.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,I@2}
        send.ugm (8|M0)          r28      r18     null:0  0x0            0x04403580           {A@2,$1} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r26.0<2>:d    r17.0<1;1,0>:d                  
        send.ugm (8|M0)          r32      r26     null:0  0x0            0x04403580           {A@1,$2} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mul (8|M0)               acc0.0<1>:f   r15.0<1;1,0>:f    r83.0<1;1,0>:f   {Compacted,$15.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r14.0<1;0>:f      r82.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r13.0<1;0>:f      r81.0<1>:f      
        mul (8|M0)               acc1.0<1>:f   r23.0<1;1,0>:f    r85.0<1;1,0>:f   {Compacted,$0.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r12.0<1;0>:f      r80.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r22.0<1;0>:f      r84.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   r47.0<1;0>:f      acc0.0<1;0>:f     r86.0<1>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r21.0<1;0>:f      r89.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r31.0<1;1,0>:f    r87.0<1;1,0>:f   {Compacted,$1.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r20.0<1;0>:f      r88.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r30.0<1;0>:f      r92.0<1>:f      
        mul (8|M0)               acc3.0<1>:f   r35.0<1;1,0>:f    r91.0<1;1,0>:f   {Compacted,$2.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r29.0<1;0>:f      r98.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r34.0<1;0>:f      r99.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r78.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r28.0<1;0>:f      r97.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     r33.0<1;0>:f      r100.0<1>:f     
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r96.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r32.0<1;0>:f      r90.0<1>:f      
        mad (8|M0)               r47.0<1>:f    acc0.0<1;0>:f     acc1.0<1;0>:f     r79.0<1>:f      
L9816:
        join (8|M0)                          L12744                                
L9832:
(W)     mov (1|M0)               f1.1<1>:uw    r53.7<0;1,0>:uw                 
(~f1.1) goto (8|M0)                          L10384                  L10384                
L9864:
        addc (8|M0)              r3.0<1>:ud    r93.0<1;1,0>:ud   r39.4<0;1,0>:ud  {AccWrEn,Compacted,A@1}
        add3 (8|M0)              r4.0<1>:ud    acc0.0<1;0>:ud    r94.0<1;0>:ud     r41.2<0>:ud     
        addc (8|M0)              r5.0<1>:ud    r3.0<1;1,0>:ud    0x80:ud              {AccWrEn,Compacted,I@2}
        mov (8|M0)               r6.0<2>:d     r3.0<1;1,0>:d                   
        mov (8|M0)               r6.1<2>:d     r4.0<1;1,0>:d                    {I@3}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r9.0<1>:ud    r3.0<1;1,0>:ud    0x100:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r12      r6      null:0  0x0            0x04403580           {A@3,$3} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r10.1<2>:ud   r8.0<1;1,0>:ud    r4.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r10.0<2>:d    r5.0<1;1,0>:d                   
        addc (8|M0)              r17.0<1>:ud   r3.0<1;1,0>:ud    0x180:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r20      r10     null:0  0x0            0x04403580           {A@2,$4} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r18.1<2>:ud   r16.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r18.0<2>:d    r9.0<1;1,0>:d                   
        add (8|M0)               r26.1<2>:ud   r24.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,I@2}
        send.ugm (8|M0)          r28      r18     null:0  0x0            0x04403580           {A@2,$5} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r26.0<2>:d    r17.0<1;1,0>:d                  
        send.ugm (8|M0)          r32      r26     null:0  0x0            0x04403580           {A@1,$6} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mul (8|M0)               acc0.0<1>:f   r15.0<1;1,0>:f    r83.0<1;1,0>:f   {Compacted,$3.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r14.0<1;0>:f      r82.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r13.0<1;0>:f      r81.0<1>:f      
        mul (8|M0)               acc1.0<1>:f   r23.0<1;1,0>:f    r85.0<1;1,0>:f   {Compacted,$4.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r12.0<1;0>:f      r80.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r22.0<1;0>:f      r84.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   r46.0<1;0>:f      acc0.0<1;0>:f     r86.0<1>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r21.0<1;0>:f      r89.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r31.0<1;1,0>:f    r87.0<1;1,0>:f   {Compacted,$5.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r20.0<1;0>:f      r88.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r30.0<1;0>:f      r92.0<1>:f      
        mul (8|M0)               acc3.0<1>:f   r35.0<1;1,0>:f    r91.0<1;1,0>:f   {Compacted,$6.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r29.0<1;0>:f      r98.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r34.0<1;0>:f      r99.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r78.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r28.0<1;0>:f      r97.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     r33.0<1;0>:f      r100.0<1>:f     
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r96.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r32.0<1;0>:f      r90.0<1>:f      
        mad (8|M0)               r46.0<1>:f    acc0.0<1;0>:f     acc1.0<1;0>:f     r79.0<1>:f      
L10384:
        join (8|M0)                          L12744                                
L10400:
(W)     mov (1|M0)               f1.1<1>:uw    r53.6<0;1,0>:uw                 
(~f1.1) goto (8|M0)                          L10952                  L10952                
L10432:
        addc (8|M0)              r3.0<1>:ud    r93.0<1;1,0>:ud   r37.5<0;1,0>:ud  {AccWrEn,Compacted,A@1}
        add3 (8|M0)              r4.0<1>:ud    acc0.0<1;0>:ud    r94.0<1;0>:ud     r37.6<0>:ud     
        addc (8|M0)              r5.0<1>:ud    r3.0<1;1,0>:ud    0x80:ud              {AccWrEn,Compacted,I@2}
        mov (8|M0)               r6.0<2>:d     r3.0<1;1,0>:d                   
        mov (8|M0)               r6.1<2>:d     r4.0<1;1,0>:d                    {I@3}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r9.0<1>:ud    r3.0<1;1,0>:ud    0x100:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r12      r6      null:0  0x0            0x04403580           {A@3,$7} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r10.1<2>:ud   r8.0<1;1,0>:ud    r4.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r10.0<2>:d    r5.0<1;1,0>:d                   
        addc (8|M0)              r17.0<1>:ud   r3.0<1;1,0>:ud    0x180:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r20      r10     null:0  0x0            0x04403580           {A@2,$8} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r18.1<2>:ud   r16.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r18.0<2>:d    r9.0<1;1,0>:d                   
        add (8|M0)               r26.1<2>:ud   r24.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,I@2}
        send.ugm (8|M0)          r28      r18     null:0  0x0            0x04403580           {A@2,$9} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r26.0<2>:d    r17.0<1;1,0>:d                  
        send.ugm (8|M0)          r32      r26     null:0  0x0            0x04403580           {A@1,$10} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mul (8|M0)               acc0.0<1>:f   r15.0<1;1,0>:f    r83.0<1;1,0>:f   {Compacted,$7.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r14.0<1;0>:f      r82.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r13.0<1;0>:f      r81.0<1>:f      
        mul (8|M0)               acc1.0<1>:f   r23.0<1;1,0>:f    r85.0<1;1,0>:f   {Compacted,$8.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r12.0<1;0>:f      r80.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r22.0<1;0>:f      r84.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   r45.0<1;0>:f      acc0.0<1;0>:f     r86.0<1>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r21.0<1;0>:f      r89.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r31.0<1;1,0>:f    r87.0<1;1,0>:f   {Compacted,$9.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r20.0<1;0>:f      r88.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r30.0<1;0>:f      r92.0<1>:f      
        mul (8|M0)               acc3.0<1>:f   r35.0<1;1,0>:f    r91.0<1;1,0>:f   {Compacted,$10.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r29.0<1;0>:f      r98.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r34.0<1;0>:f      r99.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r78.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r28.0<1;0>:f      r97.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     r33.0<1;0>:f      r100.0<1>:f     
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r96.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r32.0<1;0>:f      r90.0<1>:f      
        mad (8|M0)               r45.0<1>:f    acc0.0<1;0>:f     acc1.0<1;0>:f     r79.0<1>:f      
L10952:
        join (8|M0)                          L12744                                
L10968:
(~f1.0) goto (8|M0)                          L11504                  L11504                
L10984:
        addc (8|M0)              r3.0<1>:ud    r93.0<1;1,0>:ud   r39.5<0;1,0>:ud  {AccWrEn,Compacted,A@1}
        add3 (8|M0)              r4.0<1>:ud    acc0.0<1;0>:ud    r94.0<1;0>:ud     r41.3<0>:ud     
        addc (8|M0)              r5.0<1>:ud    r3.0<1;1,0>:ud    0x80:ud              {AccWrEn,Compacted,I@2}
        mov (8|M0)               r6.0<2>:d     r3.0<1;1,0>:d                   
        mov (8|M0)               r6.1<2>:d     r4.0<1;1,0>:d                    {I@3}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r9.0<1>:ud    r3.0<1;1,0>:ud    0x100:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r12      r6      null:0  0x0            0x04403580           {A@3,$11} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r10.1<2>:ud   r8.0<1;1,0>:ud    r4.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r10.0<2>:d    r5.0<1;1,0>:d                   
        addc (8|M0)              r17.0<1>:ud   r3.0<1;1,0>:ud    0x180:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r20      r10     null:0  0x0            0x04403580           {A@2,$12} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r18.1<2>:ud   r16.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r18.0<2>:d    r9.0<1;1,0>:d                   
        add (8|M0)               r26.1<2>:ud   r24.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,I@2}
        send.ugm (8|M0)          r28      r18     null:0  0x0            0x04403580           {A@2,$13} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r26.0<2>:d    r17.0<1;1,0>:d                  
        send.ugm (8|M0)          r32      r26     null:0  0x0            0x04403580           {A@1,$14} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mul (8|M0)               acc0.0<1>:f   r15.0<1;1,0>:f    r83.0<1;1,0>:f   {Compacted,$11.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r14.0<1;0>:f      r82.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r13.0<1;0>:f      r81.0<1>:f      
        mul (8|M0)               acc1.0<1>:f   r23.0<1;1,0>:f    r85.0<1;1,0>:f   {Compacted,$12.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r12.0<1;0>:f      r80.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r22.0<1;0>:f      r84.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   r44.0<1;0>:f      acc0.0<1;0>:f     r86.0<1>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r21.0<1;0>:f      r89.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r31.0<1;1,0>:f    r87.0<1;1,0>:f   {Compacted,$13.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r20.0<1;0>:f      r88.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r30.0<1;0>:f      r92.0<1>:f      
        mul (8|M0)               acc3.0<1>:f   r35.0<1;1,0>:f    r91.0<1;1,0>:f   {Compacted,$14.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r29.0<1;0>:f      r98.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r34.0<1;0>:f      r99.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r78.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r28.0<1;0>:f      r97.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     r33.0<1;0>:f      r100.0<1>:f     
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r96.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r32.0<1;0>:f      r90.0<1>:f      
        mad (8|M0)               r44.0<1>:f    acc0.0<1;0>:f     acc1.0<1;0>:f     r79.0<1>:f      
L11504:
        join (8|M0)                          L12744                                
L11520:
(~f0.1) goto (8|M0)                          L12056                  L12056                
L11536:
        addc (8|M0)              r3.0<1>:ud    r93.0<1;1,0>:ud   r39.6<0;1,0>:ud  {AccWrEn,Compacted,A@1}
        add3 (8|M0)              r4.0<1>:ud    acc0.0<1;0>:ud    r94.0<1;0>:ud     r41.4<0>:ud     
        addc (8|M0)              r5.0<1>:ud    r3.0<1;1,0>:ud    0x80:ud              {AccWrEn,Compacted,I@2}
        mov (8|M0)               r6.0<2>:d     r3.0<1;1,0>:d                   
        mov (8|M0)               r6.1<2>:d     r4.0<1;1,0>:d                    {I@3}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r9.0<1>:ud    r3.0<1;1,0>:ud    0x100:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r12      r6      null:0  0x0            0x04403580           {A@3,$15} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r10.1<2>:ud   r8.0<1;1,0>:ud    r4.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r10.0<2>:d    r5.0<1;1,0>:d                   
        addc (8|M0)              r17.0<1>:ud   r3.0<1;1,0>:ud    0x180:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r20      r10     null:0  0x0            0x04403580           {A@2,$0} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r18.1<2>:ud   r16.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r18.0<2>:d    r9.0<1;1,0>:d                   
        add (8|M0)               r26.1<2>:ud   r24.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,I@2}
        send.ugm (8|M0)          r28      r18     null:0  0x0            0x04403580           {A@2,$1} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r26.0<2>:d    r17.0<1;1,0>:d                  
        send.ugm (8|M0)          r32      r26     null:0  0x0            0x04403580           {A@1,$2} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mul (8|M0)               acc0.0<1>:f   r15.0<1;1,0>:f    r83.0<1;1,0>:f   {Compacted,$15.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r14.0<1;0>:f      r82.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r13.0<1;0>:f      r81.0<1>:f      
        mul (8|M0)               acc1.0<1>:f   r23.0<1;1,0>:f    r85.0<1;1,0>:f   {Compacted,$0.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r12.0<1;0>:f      r80.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r22.0<1;0>:f      r84.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   r43.0<1;0>:f      acc0.0<1;0>:f     r86.0<1>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r21.0<1;0>:f      r89.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r31.0<1;1,0>:f    r87.0<1;1,0>:f   {Compacted,$1.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r20.0<1;0>:f      r88.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r30.0<1;0>:f      r92.0<1>:f      
        mul (8|M0)               acc3.0<1>:f   r35.0<1;1,0>:f    r91.0<1;1,0>:f   {Compacted,$2.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r29.0<1;0>:f      r98.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r34.0<1;0>:f      r99.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r78.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r28.0<1;0>:f      r97.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     r33.0<1;0>:f      r100.0<1>:f     
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r96.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r32.0<1;0>:f      r90.0<1>:f      
        mad (8|M0)               r43.0<1>:f    acc0.0<1;0>:f     acc1.0<1;0>:f     r79.0<1>:f      
L12056:
        join (8|M0)                          L12744                                
L12072:
(~f0.0) goto (8|M0)                          L12608                  L12608                
L12088:
        addc (8|M0)              r3.0<1>:ud    r93.0<1;1,0>:ud   r39.7<0;1,0>:ud  {AccWrEn,Compacted,A@1}
        add3 (8|M0)              r4.0<1>:ud    acc0.0<1;0>:ud    r94.0<1;0>:ud     r41.5<0>:ud     
        addc (8|M0)              r5.0<1>:ud    r3.0<1;1,0>:ud    0x80:ud              {AccWrEn,Compacted,I@2}
        mov (8|M0)               r6.0<2>:d     r3.0<1;1,0>:d                   
        mov (8|M0)               r6.1<2>:d     r4.0<1;1,0>:d                    {I@3}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r9.0<1>:ud    r3.0<1;1,0>:ud    0x100:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r12      r6      null:0  0x0            0x04403580           {A@3,$3} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r10.1<2>:ud   r8.0<1;1,0>:ud    r4.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r10.0<2>:d    r5.0<1;1,0>:d                   
        addc (8|M0)              r17.0<1>:ud   r3.0<1;1,0>:ud    0x180:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r20      r10     null:0  0x0            0x04403580           {A@2,$4} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r18.1<2>:ud   r16.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r18.0<2>:d    r9.0<1;1,0>:d                   
        add (8|M0)               r26.1<2>:ud   r24.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,I@2}
        send.ugm (8|M0)          r28      r18     null:0  0x0            0x04403580           {A@2,$5} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r26.0<2>:d    r17.0<1;1,0>:d                  
        send.ugm (8|M0)          r32      r26     null:0  0x0            0x04403580           {A@1,$6} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mul (8|M0)               acc0.0<1>:f   r15.0<1;1,0>:f    r83.0<1;1,0>:f   {Compacted,$3.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r14.0<1;0>:f      r82.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r13.0<1;0>:f      r81.0<1>:f      
        mul (8|M0)               acc1.0<1>:f   r23.0<1;1,0>:f    r85.0<1;1,0>:f   {Compacted,$4.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r12.0<1;0>:f      r80.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r22.0<1;0>:f      r84.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   r42.0<1;0>:f      acc0.0<1;0>:f     r86.0<1>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r21.0<1;0>:f      r89.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r31.0<1;1,0>:f    r87.0<1;1,0>:f   {Compacted,$5.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r20.0<1;0>:f      r88.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r30.0<1;0>:f      r92.0<1>:f      
        mul (8|M0)               acc3.0<1>:f   r35.0<1;1,0>:f    r91.0<1;1,0>:f   {Compacted,$6.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r29.0<1;0>:f      r98.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r34.0<1;0>:f      r99.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r78.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r28.0<1;0>:f      r97.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     r33.0<1;0>:f      r100.0<1>:f     
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r96.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r32.0<1;0>:f      r90.0<1>:f      
        mad (8|M0)               r42.0<1>:f    acc0.0<1;0>:f     acc1.0<1;0>:f     r79.0<1>:f      
L12608:
        join (8|M0)                          L12744                                
L12624:
(W)     add (1|M0)               r41.7<1>:d    r41.7<0;1,0>:d    1:w              
(W)     addc (1|M0)              r95.0<1>:ud   r53.0<0;1,0>:ud   0xD4:ud              {AccWrEn,A@1}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r41.7<0;1,0>:ud   r37.1<0;1,0>:ud  {I@2}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r37.2<1>:ud   r3.0<0;1,0>:ud    r37.2<0;1,0>:ud  {I@1}
(~f1.1) goto (8|M0)                          L12744                  L12744                
L12712:
(W)     mov (1|M0)               r53.0<1>:d    r95.0<0;1,0>:d                  
(W)     jmpi                                 L1248                                
L12744:
        join (8|M0)                          L15056                                
L12760:
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r2.0<0;1,0>:d     0:w              
(f1.0)  goto (8|M0)                          L15056                  L15056                
L12792:
(W)     mov (8|M0)               r4.0<1>:f     0.0:f                               {Compacted}
        mov (8|M0)               r4.0<1>:f     r49.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r2.1<1>:d     r37.0<0;1,0>:d    2:w               {Compacted}
(W)     mov (4|M0)               r5.0<1>:ud    r4.4<1;1,0>:ud                   {F@1}
        cmp (8|M0)    (eq)f1.1   null<1>:w     r39.0<1;1,0>:w    0:w              
(W)     addc (1|M0)              r101.0<1>:ud  r2.1<0;1,0>:ud    r1.4<0;1,0>:ud   {AccWrEn,I@3}
(W)     add (4|M0)               r6.0<1>:f     r4.0<1;1,0>:f     r5.0<1;1,0>:f    {I@3}
(W)     shr (1|M0)               r2.2<1>:ud    r37.0<0;1,0>:ud   30:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r6.4<1>:f     r6.0<0;1,0>:f     r6.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.5<1>:f     r6.1<0;1,0>:f     r6.3<0;1,0>:f   
(W)     add3 (1|M0)              r53.2<1>:ud   r3.0<0;0>:ud      r2.2<0;0>:ud      r1.5<0>:ud       {I@1}
(W)     add (1|M0)               r102.0<1>:f   r6.4<0;1,0>:f     r6.5<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L13024                  L13024                
L12984:
(W)     mov (1|M0)               r4.0<2>:f     r101.0<0;1,0>:f                  {Compacted}
(W)     mov (1|M0)               r4.1<2>:d     r53.2<0;1,0>:d                   {I@2}
(W)     send.ugm (1|M0)          null     r4      r102:1  0x0            0x02008584           {A@1,$7} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L13024:
        join (8|M0)                          L15056                                
L13040:
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r2.0<0;1,0>:d     1:w              
(f0.1)  goto (8|M0)                          L15056                  L15056                
L13072:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r48.0<1;1,0>:ud                 
        sync.nop                             null                             {Compacted,$7.src}
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.1<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r104.0<1>:f   r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L13304                  L13304                
L13208:
(W)     shl (1|M0)               r2.1<1>:d     r1.7<0;1,0>:d     2:w               {F@1}
(W)     shr (1|M0)               r4.0<1>:ud    r1.7<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r3.0<1>:ud    r101.0<0;1,0>:ud  r2.1<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r8.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r8.1<2>:ud    r6.0<0;0>:ud      r53.2<0;0>:ud     r4.0<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r8      r104:1  0x0            0x02008584           {A@1,$8} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L13304:
        join (8|M0)                          L15056                                
L13320:
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r2.0<0;1,0>:ud    0x2:uw             
(~f0.0) goto (8|M0)                          L15056                  L15056                
L13352:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r47.0<1;1,0>:ud                 
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.1<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r106.0<1>:f   r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L13584                  L13584                
L13480:
(W)     shl (1|M0)               r2.1<1>:d     r1.7<0;1,0>:d     3:w               {F@1}
(W)     shr (1|M0)               r4.0<1>:ud    r1.7<0;1,0>:ud    29:w              
(W)     addc (1|M0)              r3.0<1>:ud    r101.0<0;1,0>:ud  r2.1<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$8.src}
(W)     mov (1|M0)               r8.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r8.1<2>:ud    r6.0<0;0>:ud      r53.2<0;0>:ud     r4.0<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r8      r106:1  0x0            0x02008584           {A@1,$9} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L13584:
        join (8|M0)                          L15056                                
L13600:
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r2.0<0;1,0>:d     3:w              
(f1.0)  goto (8|M0)                          L15056                  L15056                
L13632:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r46.0<1;1,0>:ud                 
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.1<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r108.0<1>:f   r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L13880                  L13880                
L13760:
(W)     mul (1|M0)               acc0.0<1>:ud  r1.7<0;1,0>:ud    0xC:uw             
(W)     mach (1|M0)              r5.0<1>:ud    r1.7<0;1,0>:ud    0xC:ud              {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r3.0<1>:ud    r101.0<0;1,0>:ud  r4.0<0;1,0>:ud   {AccWrEn,I@1}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.allrd                           ($8,$9)                
(W)     mov (1|M0)               r8.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r8.1<2>:ud    r6.0<0;0>:ud      r53.2<0;0>:ud     r5.0<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r8      r108:1  0x0            0x02008584           {A@1,$10} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L13880:
        join (8|M0)                          L15056                                
L13896:
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r2.0<0;1,0>:ud    0x4:uw             
(~f0.1) goto (8|M0)                          L15056                  L15056                
L13928:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r45.0<1;1,0>:ud                 
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.1<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r110.0<1>:f   r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L14168                  L14168                
L14056:
(W)     shl (1|M0)               r2.1<1>:d     r1.7<0;1,0>:d     4:w               {F@1}
(W)     shr (1|M0)               r4.0<1>:ud    r1.7<0;1,0>:ud    28:w              
(W)     addc (1|M0)              r3.0<1>:ud    r101.0<0;1,0>:ud  r2.1<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.allrd                           ($8,$9,$10)                
(W)     mov (1|M0)               r8.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r8.1<2>:ud    r6.0<0;0>:ud      r53.2<0;0>:ud     r4.0<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r8      r110:1  0x0            0x02008584           {A@1,$11} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L14168:
        join (8|M0)                          L15056                                
L14184:
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r2.0<0;1,0>:d     5:w              
(f0.0)  goto (8|M0)                          L15056                  L15056                
L14216:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r44.0<1;1,0>:ud                 
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.1<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r112.0<1>:f   r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L14464                  L14464                
L14344:
(W)     mul (1|M0)               acc0.0<1>:ud  r1.7<0;1,0>:ud    0x14:uw             
(W)     mach (1|M0)              r5.0<1>:ud    r1.7<0;1,0>:ud    0x14:ud              {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r3.0<1>:ud    r101.0<0;1,0>:ud  r4.0<0;1,0>:ud   {AccWrEn,I@1}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.allrd                           ($8,$9,$10,$11)                
(W)     mov (1|M0)               r8.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r8.1<2>:ud    r6.0<0;0>:ud      r53.2<0;0>:ud     r5.0<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r8      r112:1  0x0            0x02008584           {A@1,$12} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L14464:
        join (8|M0)                          L15056                                
L14480:
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r2.0<0;1,0>:ud    0x6:uw             
(~f1.0) goto (8|M0)                          L15056                  L15056                
L14512:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r43.0<1;1,0>:ud                 
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.1<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r114.0<1>:f   r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L14760                  L14760                
L14640:
(W)     mul (1|M0)               acc0.0<1>:ud  r1.7<0;1,0>:ud    0x18:uw             
(W)     mach (1|M0)              r5.0<1>:ud    r1.7<0;1,0>:ud    0x18:ud              {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r3.0<1>:ud    r101.0<0;1,0>:ud  r4.0<0;1,0>:ud   {AccWrEn,I@1}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.allrd                           ($8,$9,$10,$11,$12)                
(W)     mov (1|M0)               r8.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r8.1<2>:ud    r6.0<0;0>:ud      r53.2<0;0>:ud     r5.0<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r8      r114:1  0x0            0x02008584           {A@1,$13} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L14760:
        join (8|M0)                          L15056                                
L14776:
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r2.0<0;1,0>:d     7:w              
(f0.1)  goto (8|M0)                          L15056                  L15056                
L14808:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r42.0<1;1,0>:ud                 
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.1<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r116.0<1>:f   r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L15056                  L15056                
L14936:
(W)     mul (1|M0)               acc0.0<1>:ud  r1.7<0;1,0>:ud    0x1C:uw             
(W)     mach (1|M0)              r5.0<1>:ud    r1.7<0;1,0>:ud    0x1C:ud              {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r3.0<1>:ud    r101.0<0;1,0>:ud  r4.0<0;1,0>:ud   {AccWrEn,I@1}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.allrd                           ($8,$9,$10,$11,$12,$13)                
(W)     mov (1|M0)               r8.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r8.1<2>:ud    r6.0<0;0>:ud      r53.2<0;0>:ud     r5.0<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r8      r116:1  0x0            0x02008584           {A@1,$14} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L15056:
        join (8|M0)                          L15072                                
L15072:
// best[t] = max(best[t], key << 32 | ~row), the order of dense_q6k_head, for all tokens in one message: lane t is token t.
// Everything here ignores the mask, so f1.0 picks the lanes that count: tokens below m, and none where the row is n or past it.
        sync.nop                             null                             {A@1}
(W)     mov (1|M0)               r60.0<1>:ud   r102.0<0;1,0>:ud
(W)     mov (1|M0)               r60.1<1>:ud   r104.0<0;1,0>:ud
(W)     mov (1|M0)               r60.2<1>:ud   r106.0<0;1,0>:ud
(W)     mov (1|M0)               r60.3<1>:ud   r108.0<0;1,0>:ud
(W)     mov (1|M0)               r60.4<1>:ud   r110.0<0;1,0>:ud
(W)     mov (1|M0)               r60.5<1>:ud   r112.0<0;1,0>:ud
(W)     mov (1|M0)               r60.6<1>:ud   r114.0<0;1,0>:ud
(W)     mov (1|M0)               r60.7<1>:ud   r116.0<0;1,0>:ud
(W)     mov (8|M0)               r61.0<1>:uw   0x76543210:uv
(W)     not (8|M0)               r64.0<2>:ud   r37.0<0;1,0>:ud
(W)     or (8|M0)                r64.1<2>:ud   r60.0<1;1,0>:ud   0x80000000:ud         {I@3}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:d     r60.0<1;1,0>:d    0:w
(W)     cmp (8|M0)    (le)f0.1   null<1>:f     r60.0<1;1,0>:f    0x7F7FFFFF:f
(W)     shl (8|M0)               r66.0<1>:ud   r61.0<1;1,0>:uw   3:uw                  {I@4}
(W&f0.0) mov (8|M0)              r64.1<2>:d    -r60.0<1;1,0>:d                         {I@3}
(W)     addc (8|M0)              r67.0<1>:ud   r66.0<1;1,0>:ud   r38.0<0;1,0>:ud       {AccWrEn,I@2}
(W)     mov (8|M0)               r68.0<1>:ud   acc0.0<1;1,0>:ud
(W&~f0.1) mov (8|M0)             r64.1<2>:ud   0xFFFFFFFF:ud                           {F@1}
(W)     mov (8|M0)               r70.0<2>:ud   r67.0<1;1,0>:ud                         {I@3}
(W)     add (8|M0)               r70.1<2>:ud   r68.0<1;1,0>:ud   r38.1<0;1,0>:ud       {I@3}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r61.0<1;1,0>:uw   r2.0<0;1,0>:ud
(W&f1.0) cmp (8|M0)   (lt)f1.0   null<1>:ud    r37.0<0;1,0>:ud   r1.7<0;1,0>:ud
(W&f1.0) send.ugm (8|M0)         null     r70     r64:2   0x0            0x04000791           {A@1,$15} // atomic_umax.ugm.d64.a64
(W)     mov (8|M0)               r127.0<1>:f   r36.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L15096:
(W)     mov (16|M0)              null<1>:ud    0x8DE5FEE6:ud                             
(W)     mov (16|M0)              null<1>:ud    0x370B4026:ud                             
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
