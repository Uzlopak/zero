// Two consecutive K blocks share each pair of barriers, preserving the original FP32 order.
// Native SIMD8 block reads use word 8*c+l for original FP32 channel 4*l+c.
// Output stores are scalar per thread; the lane predicate is uniform.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     and (1|M0)               r127.0<1>:uw  r0.4<0;1,0>:uw    0xFF:uw             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x20:ud              {I@2}
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     mad (1|M0)               r127.2<1>:ud  r127.2<0;0>:ud    r127.0<0;0>:uw    0x60:uw              {I@1}
(W)     mov (8|M0)               r4.0<1>:ud    r1.0<1;1,0>:ud                  
(W)     send.dc0 (8|M0)          r1       r127    null:0  0x0            0x022843FD           {A@1,$0} // wr:1h+0, rd:2; oword aligned block read x4
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x40:uw              {$0.src}
(W)     send.dc0 (8|M0)          r3       r127    null:0  0x0            0x021842FD           {A@1,$1} // wr:1h+0, rd:1; oword aligned block read x2
        nop                    
        nop                    
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                              {$1.src}
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r5       r127    null:0  0x0            0x021842FD           {A@1,$2} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r67.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     shr (1|M0)               r68.1<1>:ud   r5.0<0;1,0>:ud    8:w               {A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     shl (1|M0)               r2.0<1>:d     r67.1<0;1,0>:d    4:w               {Compacted,I@3}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r68.1<0;1,0>:d    0:w               {I@2}
(W)     add (1|M0)               r3.0<1>:d     r5.1<0;1,0>:d     -1:w               {Compacted,$1.dst}
(W)     add (1|M0)               r88.2<1>:d    r67.8<0;1,0>:ub   r2.0<0;1,0>:d    {I@3}
(W)     mov (8|M0)               r77.0<1>:w    0x76543210:v                              
(W)     sel (1|M0)    (lt)f0.0   r68.2<1>:ud   r88.2<0;1,0>:ud   r3.0<0;1,0>:ud   {I@2}
(~f0.0) goto (8|M0)                          L536                  L536                
L424:
        mov (8|M0)               r76.0<1>:ud   0x0:ud                             
        mov (8|M0)               r75.0<1>:ud   0x0:ud                             
        mov (8|M0)               r74.0<1>:ud   0x0:ud                             
        mov (8|M0)               r73.0<1>:ud   0x0:ud                             
        mov (8|M0)               r72.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r71.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r70.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r69.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L536                  L12864                
L536:
        join (8|M0)                          L12864                                
L552:
(W)     shl (1|M0)               r68.0<1>:d    r5.3<0;1,0>:d     6:w               {Compacted}
        mov (8|M0)               r78.0<1>:d    r1.0<1;1,0>:uw                  
(W)     mul (1|M0)               acc0.0<1>:ud  r68.2<0;1,0>:ud   r68.2<0;1,0>:uw  {I@7}
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r68.0<0;1,0>:ud   r78.0<1;1,0>:ud  {I@2}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r5.3<0;1,0>:ud    0x1:uw             
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r5.3<0;1,0>:ud    0x2:uw             
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r5.3<0;1,0>:ud    0x3:uw             
(W)     mach (1|M0)              r3.0<1>:ud    r68.2<0;1,0>:ud   r68.1<0;1,0>:ud  {AccWrEn}
(W)     mov (1|M0)               r68.6<1>:uw   f0.0<0;1,0>:uw                   {Compacted}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r5.3<0;1,0>:ud    0x4:uw             
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r68.6<1>:d    r4.0<0;1,0>:d                   
(W)     mov (1|M0)               r77.6<1>:d    r4.1<0;1,0>:d                   
(W)     mov (1|M0)               r77.5<1>:d    r4.2<0;1,0>:d                   
(W)     mov (1|M0)               r88.1<1>:d    r4.3<0;1,0>:d                   
        mov (8|M0)               r76.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r75.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r74.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r73.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r72.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r71.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r70.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r69.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r87.7<1>:d    0:w                              
(W)     mov (1|M0)               r68.7<1>:uw   f1.1<0;1,0>:uw                  
(W)     mov (1|M0)               r68.7<1>:d    r3.0<0;1,0>:d                    {I@7}
(W)     mov (1|M0)               r68.8<1>:uw   f1.0<0;1,0>:uw                   {Compacted}
(W)     mov (1|M0)               r68.9<1>:uw   f0.1<0;1,0>:uw                  
(W)     mov (1|M0)               r77.4<1>:ud   r2.0<0;1,0>:ud                   {I@7}
(W)     mov (1|M0)               r68.10<1>:uw  f0.0<0;1,0>:uw                   {Compacted}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r5.3<0;1,0>:ud    0x5:uw             
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r5.3<0;1,0>:ud    0x6:uw             
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r5.3<0;1,0>:ud    0x7:uw             
L976:
(W)     mov (1|M0)               f1.1<1>:uw    r68.6<0;1,0>:uw                 
(W)     add (1|M0)               r88.3<1>:d    r68.1<0;1,0>:d    -r87.7<0;1,0>:d  {I@7}
(W)     sel (1|M0)    (lt)f0.0   r87.6<1>:ud   r88.3<0;1,0>:ud   0x2:uw              {I@1}
(~f1.1) goto (8|M0)                          L1480                  L1480                
L1040:
(W)     shl (1|M0)               r88.0<1>:d    r87.7<0;1,0>:d    8:w               {Compacted}
(W)     mov (1|M0)               r77.7<1>:d    896:w                              
        mov (8|M0)               r114.0<1>:f   r78.0<1;1,0>:f                   {Compacted}
L1072:
        shr (8|M0)               r2.0<1>:ud    r114.0<1;1,0>:ud  6:w               {F@1}
        shl (8|M0)               r15.0<1>:d    r114.0<1;1,0>:d   4:w               {Compacted}
        mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    r5.0<0;1,0>:uw   {I@2}
        mach (8|M0)              r9.0<1>:ud    r2.0<1;1,0>:ud    r5.0<0;1,0>:ud   {AccWrEn,Compacted,$4.src}
        and (8|M0)               r15.0<1>:d    r15.0<1;1,0>:d    1008:w               {Compacted,I@3}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r6.0<2>:d     r2.0<1;1,0>:d                   
        addc (8|M0)              r10.0<1>:ud   r8.0<1;1,0>:ud    r88.0<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        shl (8|M0)               r3.0<1>:d     r114.0<1;1,0>:d   2:w               {Compacted,$3.src}
        add (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud  r9.0<1;1,0>:ud  
        shl (8|M0)               r12.0<1>:d    r10.0<1;1,0>:d    2:w               {Compacted,I@3}
        shr (8|M0)               r10.0<1>:ud   r10.0<1;1,0>:ud   30:w              
        shl (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    2:w               {Compacted,I@3}
        addc (8|M0)              r13.0<1>:ud   r12.0<1;1,0>:ud   r68.6<0;1,0>:ud  {AccWrEn,Compacted,I@3}
        or (8|M0)                r11.0<1>:d    r11.0<1;1,0>:d    r10.0<1;1,0>:d   {Compacted,I@2}
        add (8|M0)               r116.0<1>:d   r114.0<1;1,0>:d   128:w               {Compacted}
        add3 (8|M0)              r14.0<1>:ud   acc0.0<1;0>:ud    r11.0<1;0>:ud     r77.6<0>:ud      {I@2}
        addc (8|M0)              r2.0<1>:ud    r13.0<1;1,0>:ud   r15.0<1;1,0>:ud  {AccWrEn,Compacted}
(W)     shl (1|M0)               r5.4<1>:d     r6.0<0;1,0>:d     10:w               {Compacted}
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r8.1<1>:d     r3.0<0;1,0>:d     2:w               {Compacted}
        add (8|M0)               r18.1<2>:ud   r16.0<1;1,0>:ud   r14.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M0)               r18.0<2>:d    r2.0<1;1,0>:d                   
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r116.0<1;1,0>:ud  r68.0<0;1,0>:ud 
        send.ugm (8|M0)          r20      r18     null:0  0x0            0x04403580           {A@2,$5} // wr:2+0, rd:4; load.ugm.d32x4.a64
(W)     add (1|M0)               r8.0<1>:d     r5.4<0;1,0>:d     268435456:d              
        mov (8|M0)               r6.1<2>:d     0:w                              
(W)     bfn.0xEA (1|M0)          r9.0<1>:ud    r8.0<0;0>:ud      r8.1<0;0>:ud      r77.7<0>:ud      {I@2} // s0|s1&s2
(W)     mov (1|M0)               r5.5<2>:ud    r6.1<0;1,0>:ud                   {I@2}
        sync.nop                             null                             {Compacted,$5.dst}
(W)     send.slm (1|M0)          null     r9      r20:4   0x0            0x0200D704           {A@2,$4} // wr:1+4, rd:0; store.slm.d64x16t.a32
(~f1.1) goto (8|M0)                          L1480                  L1480                
L1448:
        mov (8|M0)               r114.0<1>:d   r116.0<1;1,0>:d                 
(W)     jmpi                                 L1072                                
L1480:
        join (8|M0)                          L12864                                
L1496:
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r88.3<0;1,0>:ud   0x1:uw             
(~f1.1) goto (8|M0)                          L2008                  L2008                
L1528:
(W)     mov (1|M0)               f1.1<1>:uw    r68.6<0;1,0>:uw                 
(~f1.1) goto (8|M0)                          L2008                  L2008                
L1560:
(W)     shl (1|M0)               r2.0<1>:d     r87.7<0;1,0>:d    8:w               {Compacted}
        mov (8|M0)               r113.0<1>:f   r78.0<1;1,0>:f                   {Compacted}
(W)     or (1|M0)                r77.7<1>:d    r2.0<0;1,0>:d     256:w               {Compacted,I@1}
L1584:
        shr (8|M0)               r2.0<1>:ud    r113.0<1;1,0>:ud  6:w               {F@1}
        shl (8|M0)               r15.0<1>:d    r113.0<1;1,0>:d   4:w               {Compacted}
        mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    r5.0<0;1,0>:uw   {I@2}
        sync.nop                             null                             {Compacted,$6.src}
        mach (8|M0)              r9.0<1>:ud    r2.0<1;1,0>:ud    r5.0<0;1,0>:ud   {AccWrEn,Compacted,$4.src}
        and (8|M0)               r15.0<1>:d    r15.0<1;1,0>:d    1008:w               {Compacted,I@3}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r6.0<2>:d     r2.0<1;1,0>:d                   
        addc (8|M0)              r10.0<1>:ud   r8.0<1;1,0>:ud    r77.7<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        shl (8|M0)               r3.0<1>:d     r113.0<1;1,0>:d   2:w               {Compacted,$3.src}
        add (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud  r9.0<1;1,0>:ud  
        shl (8|M0)               r12.0<1>:d    r10.0<1;1,0>:d    2:w               {Compacted,I@3}
        shr (8|M0)               r10.0<1>:ud   r10.0<1;1,0>:ud   30:w              
        shl (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    2:w               {Compacted,I@3}
        addc (8|M0)              r13.0<1>:ud   r12.0<1;1,0>:ud   r68.6<0;1,0>:ud  {AccWrEn,Compacted,I@3}
        or (8|M0)                r11.0<1>:d    r11.0<1;1,0>:d    r10.0<1;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r6.1<2>:d     0:w                              
        add3 (8|M0)              r14.0<1>:ud   acc0.0<1;0>:ud    r11.0<1;0>:ud     r77.6<0>:ud      {I@2}
        addc (8|M0)              r2.0<1>:ud    r13.0<1;1,0>:ud   r15.0<1;1,0>:ud  {AccWrEn,Compacted}
        add (8|M0)               r115.0<1>:d   r113.0<1;1,0>:d   128:w               {Compacted}
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r5.5<2>:ud    r6.1<0;1,0>:ud                   {I@5}
        add (8|M0)               r18.1<2>:ud   r16.0<1;1,0>:ud   r14.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M0)               r18.0<2>:d    r2.0<1;1,0>:d                   
(W)     shl (1|M0)               r5.5<1>:d     r3.0<0;1,0>:d     2:w               {Compacted}
        send.ugm (8|M0)          r20      r18     null:0  0x0            0x04403580           {A@2,$7} // wr:2+0, rd:4; load.ugm.d32x4.a64
(W)     shl (1|M0)               r5.4<1>:d     r6.0<0;1,0>:d     10:w               {Compacted}
(W)     mov (1|M0)               r8.1<1>:f     2.52682e-29:f                              
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r115.0<1;1,0>:ud  r68.0<0;1,0>:ud 
(W)     and (1|M0)               r8.0<1>:d     r5.5<0;1,0>:d     896:w               {Compacted,I@3}
(W)     add3 (1|M0)              r9.0<1>:d     r5.4<0;0>:d       r8.1<0;0>:d       r8.0<0>:d        {A@1}
        sync.nop                             null                             {Compacted,$7.dst}
(W)     send.slm (1|M0)          null     r9      r20:4   0x0            0x0200D704           {A@1,$6} // wr:1+4, rd:0; store.slm.d64x16t.a32
(~f1.1) goto (8|M0)                          L2008                  L2008                
L1976:
        mov (8|M0)               r113.0<1>:d   r115.0<1;1,0>:d                 
(W)     jmpi                                 L1584                                
L2008:
        join (8|M0)                          L12864                                
L2024:
(W)     send.slm (1|M0)          r2       r67     null:0  0x0            0x0210001F           {$8} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$3.src}
(W)     mov (2|M0)               r3.10<1>:ub   r67.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$8.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$9} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     addc (1|M0)              r88.0<1>:ud   r77.4<0;1,0>:ud   r87.7<0;1,0>:ud  {AccWrEn}
(W)     mov (1|M0)               r87.4<1>:d    16:w                              
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r87.3<1>:d    48:w                              
(W)     mov (1|M0)               r87.2<1>:d    15:w                              
(W)     mov (1|M0)               r87.4<2>:b    0:w                              
(W)     add (1|M0)               r87.5<1>:ud   r6.0<0;1,0>:ud    r68.7<0;1,0>:ud  {I@4}
L2216:
(W)     mov (1|M0)               r87.0<1>:d    r87.4<0;1,0>:ub                  {I@2}
(W)     mov (1|M0)               f1.1<1>:uw    r68.7<0;1,0>:uw                 
(W)     addc (1|M0)              r2.0<1>:ud    r88.0<0;1,0>:ud   r87.0<0;1,0>:ud  {AccWrEn,I@2}
(W)     shl (1|M0)               r77.7<1>:d    r87.0<0;1,0>:d    13:w               {Compacted}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$9.src}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.0<0;1,0>:ud    0xB0:uw              {I@3}
(W)     mach (1|M0)              r7.0<1>:ud    r2.0<0;1,0>:ud    0xB0:ud              {AccWrEn}
(W)     add (1|M0)               r5.4<1>:ud    r3.0<0;1,0>:ud    r87.5<0;1,0>:ud  {I@3}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               r8.0<1>:d     r5.4<0;1,0>:d     0xB0:uw              {I@2}
        sync.allrd                           ($4,$6)                
(W)     addc (1|M0)              r9.0<1>:ud    r6.0<0;1,0>:ud    r77.5<0;1,0>:ud  {AccWrEn,I@2}
(W)     add (1|M0)               r9.1<1>:d     r7.0<0;1,0>:d     r8.0<0;1,0>:d    {Compacted,I@2}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r11.0<1>:ud   r9.0<0;1,0>:ud    0x30:ud              {AccWrEn,I@3}
(W)     add3 (1|M0)              r11.1<1>:ud   r10.0<0;0>:ud     r9.1<0;0>:ud      r88.1<0>:ud      {I@2}
(W)     mov (1|M0)               r12.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r13.0<1>:ud   r9.0<0;1,0>:ud    0x10:ud              {AccWrEn}
(W)     mov (1|M0)               r11.2<2>:d    r11.0<0;1,0>:d                   {I@4}
(W)     add (1|M0)               r11.3<2>:ud   r12.0<0;1,0>:ud   r11.1<0;1,0>:ud  {I@3}
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r3.2<2>:d     r13.0<0;1,0>:d                   {I@4}
(W)     mov (2|M0)               r3.0<1>:ud    r11.2<1;1,0>:ud                  {I@3}
(W)     add (1|M0)               r3.3<2>:ud    r2.0<0;1,0>:ud    r11.1<0;1,0>:ud  {I@3}
(W)     send.ugm (1|M0)          r14      r3      null:0  0x0            0x0240E580           {A@1,$10} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     mov (1|M0)               r6.0<2>:f     r9.0<0;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r6.1<2>:f     r11.1<0;1,0>:f                   {Compacted}
(W)     mov (2|M0)               r7.0<1>:ud    r3.2<1;1,0>:ud                  
(W)     send.ugm (1|M0)          r8       r6      null:0  0x0            0x0210B580           {A@1,$11} // wr:1+0, rd:1; load.ugm.d32x4t.a64
(W)     send.ugm (1|M0)          r10      r7      null:0  0x0            0x0210C580           {A@1,$12} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     or (1|M0)                r3.0<1>:d     r77.7<0;1,0>:d    268435456:d               {$10.src}
(W)     or (1|M0)                r24.0<1>:d    r77.7<0;1,0>:d    268435584:d              
(W)     send.slm (1|M0)          r20      r3      null:0  0x0            0x0240E500           {A@2,$13} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     send.slm (1|M0)          r32      r24     null:0  0x0            0x0240E500           {A@1,$14} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     or (1|M0)                r24.0<1>:d    r77.7<0;1,0>:d    268435840:d               {$14.src}
(W)     send.slm (1|M0)          r50      r24     null:0  0x0            0x0240E500           {A@1,$15} // wr:1+0, rd:4; load.slm.d32x32t.a32
        shr (8|M0)               r12.0<1>:ud   r14.0<1;1,0>:ud   4:w               {$10.dst}
        and (8|M0)               r18.0<1>:d    r14.0<1;1,0>:d    252645135:d              
        and (8|M0)               r9.0<1>:d     r12.0<1;1,0>:d    252645135:d               {I@2}
        mov (8|M0)               r13.0<1>:ud   r18.3<4;1,0>:ub                  {I@2}
(W)     and (2|M0)               r5.4<1>:d     r8.1<1;1,0>:d     63:w               {$11.dst}
        shr (8|M0)               r2.0<1>:ud    r10.0<1;1,0>:ud   20:w               {$12.dst}
(W)     shr (1|M0)               r5.6<1>:ud    r8.1<0;1,0>:ud    8:w              
(W)     shr (1|M0)               r5.7<1>:ud    r8.2<0;1,0>:ud    8:w              
        shr (8|M0)               r19.0<1>:ud   r15.0<1;1,0>:ud   4:w              
        mov (8|M0)               r6.0<1>:ud    r18.2<4;1,0>:ub                 
(W)     mov (1|M0)               r3.2<1>:f     r8.0<0;1,0>:hf                   {$13.src}
(W)     mov (1|M0)               r3.4<1>:f     r8.1<0;1,0>:hf                  
        mov (8|M0)               r12.0<1>:ud   r9.3<4;1,0>:ub                   {I@7}
        shr (8|M0)               acc2.0<1>:ud  r10.0<1;1,0>:ud   12:w              
        shr (8|M0)               acc0.0<1>:ud  r10.0<1;1,0>:ud   21:w              
(W)     mov (1|M0)               r3.1<1>:f     r5.4<0;1,0>:ud                   {I@7}
(W)     mov (1|M0)               r3.3<1>:f     r5.5<0;1,0>:ud                  
        bfn.0xF8 (8|M0)          r13.0<1>:ud   r2.0<1;0>:ud      r87.4<0;0>:ud     r13.0<1>:ud      {I@7} // s0&s1|s2
(W)     shr (1|M0)               r3.7<1>:ud    r8.1<0;1,0>:ud    16:w              
(W)     shr (1|M0)               r8.4<1>:ud    r8.2<0;1,0>:ud    16:w              
(W)     and (1|M0)               r3.5<1>:d     r5.6<0;1,0>:d     63:w               {I@7}
(W)     and (1|M0)               r3.6<1>:d     r5.7<0;1,0>:d     63:w               {I@7}
        and (8|M0)               r2.0<1>:d     r15.0<1;1,0>:d    252645135:d              
        and (8|M0)               r31.0<1>:d    r19.0<1;1,0>:d    252645135:d               {I@7}
        bfn.0xF8 (8|M0)          r6.0<1>:ud    acc2.0<1;0>:ud    r87.4<0;0>:ud     r6.0<1>:ud       {I@7} // s0&s1|s2
        bfn.0xF8 (8|M0)          r12.0<1>:ud   acc0.0<1;0>:ud    r87.4<0;0>:ud     r12.0<1>:ud      {I@7} // s0&s1|s2
(W)     mul (1|M0)               r5.4<1>:f     r3.2<0;1,0>:f     r3.1<0;1,0>:f    {F@2}
(W)     mul (1|M0)               r5.5<1>:f     r3.4<0;1,0>:f     -r3.3<0;1,0>:f   {F@2}
        mov (8|M0)               r27.0<1>:f    r13.0<1;1,0>:ud                  {Compacted,I@7}
(W)     or (1|M0)                r7.0<1>:d     r77.7<0;1,0>:d    268435712:d              
(W)     shr (1|M0)               r13.0<1>:ud   r8.1<0;1,0>:ud    24:w               {F@1}
(W)     shr (1|M0)               r13.1<1>:ud   r8.2<0;1,0>:ud    24:w              
        mov (8|M0)               r26.0<1>:ud   r18.1<4;1,0>:ub                 
        mov (8|M0)               r29.0<1>:ud   r9.2<4;1,0>:ub                  
        shr (8|M0)               r25.0<1>:ud   r10.0<1;1,0>:ud   4:w              
        shr (8|M0)               r28.0<1>:ud   r10.0<1;1,0>:ud   13:w              
        shr (8|M0)               r30.0<1>:ud   r10.0<1;1,0>:ud   22:w              
(W)     and (1|M0)               r8.5<1>:d     r3.7<0;1,0>:d     63:w              
(W)     and (1|M0)               r24.1<1>:d    r8.4<0;1,0>:d     63:w               {$15.src}
(W)     mov (1|M0)               r5.6<1>:f     r3.5<0;1,0>:ud                  
(W)     mov (1|M0)               r5.7<1>:f     r3.6<0;1,0>:ud                  
        mov (8|M0)               r11.0<1>:ud   r2.3<4;1,0>:ub                  
(W)     shr (1|M0)               r13.2<1>:ud   r8.1<0;1,0>:ud    2:w              
(W)     shr (1|M0)               r13.3<1>:ud   r8.2<0;1,0>:ud    2:w              
(W)     send.slm (1|M0)          r43      r7      null:0  0x0            0x0240E500           {$0} // wr:1+0, rd:4; load.slm.d32x32t.a32
        mov (8|M0)               r37.0<1>:ud   r18.0<4;1,0>:ub                 
        mov (8|M0)               r40.0<1>:ud   r9.1<4;1,0>:ub                  
        shl (8|M0)               r36.0<1>:d    r10.0<1;1,0>:d    4:w               {Compacted}
        shr (8|M0)               acc0.0<1>:ud  r10.0<1;1,0>:ud   5:w              
        mov (8|M0)               r38.0<1>:f    r6.0<1;1,0>:ud                   {Compacted}
        mad (8|M0)               r83.0<1>:f    r5.5<0;0>:f       r27.0<1;0>:f      r5.4<0>:f        {Compacted}
(W)     and (1|M0)               r3.7<1>:d     r13.1<0;1,0>:d    63:w              
(W)     and (1|M0)               r3.6<1>:d     r13.0<0;1,0>:d    63:w               {Compacted,F@3}
        mov (8|M0)               r18.0<1>:ud   r31.3<4;1,0>:ub                 
        shr (8|M0)               acc2.0<1>:ud  r10.0<1;1,0>:ud   23:w              
        shr (8|M0)               r41.0<1>:ud   r10.0<1;1,0>:ud   14:w              
        mov (8|M0)               r42.0<1>:ud   r2.2<4;1,0>:ub                  
(W)     shr (1|M0)               r7.2<1>:ud    r8.1<0;1,0>:ud    10:w               {$0.src}
(W)     shr (1|M0)               r7.3<1>:ud    r8.2<0;1,0>:ud    10:w              
        mov (8|M0)               r19.0<1>:f    r12.0<1;1,0>:ud                  {Compacted}
        bfn.0xF8 (8|M0)          r26.0<1>:ud   r25.0<1;0>:ud     r87.4<0;0>:ud     r26.0<1>:ud      // s0&s1|s2
        bfn.0xF8 (8|M0)          r29.0<1>:ud   r28.0<1;0>:ud     r87.4<0;0>:ud     r29.0<1>:ud      // s0&s1|s2
(W)     mov (1|M0)               r3.3<1>:f     r8.5<0;1,0>:ud                  
(W)     mov (1|M0)               r3.5<1>:f     r24.1<0;1,0>:ud                 
(W)     mul (1|M0)               r3.0<1>:f     r3.2<0;1,0>:f     r5.6<0;1,0>:f   
(W)     mul (1|M0)               r3.1<1>:f     r3.4<0;1,0>:f     -r5.7<0;1,0>:f  
        bfn.0xF8 (8|M0)          r11.0<1>:ud   r30.0<1;0>:ud     r87.4<0;0>:ud     r11.0<1>:ud      // s0&s1|s2
(W)     and (1|M0)               r7.1<1>:d     r13.2<0;1,0>:d    48:w              
        shr (8|M0)               r12.0<1>:ud   r16.0<1;1,0>:ud   4:w               {F@5}
        and (8|M0)               r25.0<1>:d    r16.0<1;1,0>:d    252645135:d              
(W)     shr (1|M0)               r5.6<1>:ud    r8.3<0;1,0>:ud    4:w               {F@2}
(W)     and (1|M0)               r5.7<1>:d     r13.3<0;1,0>:d    48:w               {F@1}
        bfn.0xF8 (8|M0)          r37.0<1>:ud   r36.0<1;0>:ud     r87.4<0;0>:ud     r37.0<1>:ud      // s0&s1|s2
        bfn.0xF8 (8|M0)          r40.0<1>:ud   acc0.0<1;0>:ud    r87.4<0;0>:ud     r40.0<1>:ud      // s0&s1|s2
        mad (8|M0)               r84.0<1>:f    r5.5<0;0>:f       r38.0<1;0>:f      r5.4<0>:f        {Compacted}
(W)     mov (1|M0)               r7.6<1>:f     r3.7<0;1,0>:ud                  
(W)     mov (1|M0)               r7.5<1>:f     r3.6<0;1,0>:ud                  
        bfn.0xF8 (8|M0)          r18.0<1>:ud   acc2.0<1;0>:ud    r87.4<0;0>:ud     r18.0<1>:ud      // s0&s1|s2
        sync.nop                             null                             {Compacted,$13.dst}
        mul (8|M0)               r28.0<1>:f    r83.0<1;1,0>:f    r23.0<1;1,0>:f   {Compacted,I@7}
(W)     or (1|M0)                r39.0<1>:d    r77.7<0;1,0>:d    268435968:d              
        mov (8|M0)               r47.0<1>:ud   r9.0<4;1,0>:ub                  
(W)     shr (1|M0)               r8.6<1>:ud    r8.3<0;1,0>:ud    8:w              
        shr (8|M0)               r48.0<1>:ud   r10.0<1;1,0>:ud   6:w              
        mov (8|M0)               r49.0<1>:ud   r2.1<4;1,0>:ub                  
        bfn.0xF8 (8|M0)          r42.0<1>:ud   r41.0<1;0>:ud     r87.4<0;0>:ud     r42.0<1>:ud      // s0&s1|s2
(W)     and (1|M0)               r8.7<1>:d     r7.2<0;1,0>:d     48:w              
        mov (8|M0)               r27.0<1>:f    r26.0<1;1,0>:ud                  {Compacted}
(W)     mul (1|M0)               r7.0<1>:f     r3.2<0;1,0>:f     r3.3<0;1,0>:f   
(W)     mul (1|M0)               r7.4<1>:f     r3.4<0;1,0>:f     -r3.5<0;1,0>:f  
        shl (8|M0)               r30.0<1>:d    r10.0<1;1,0>:d    3:w               {Compacted}
        mad (8|M0)               r80.0<1>:f    r3.1<0;0>:f       r19.0<1;0>:f      r3.0<0>:f        {Compacted}
(W)     bfn.0xF8 (1|M0)          r8.4<1>:ud    r8.3<0;0>:ud      r87.2<0;0>:ud     r7.1<0>:ud       // s0&s1|s2
        mov (8|M0)               r13.0<1>:f    r29.0<1;1,0>:ud                  {Compacted}
        mov (8|M0)               r36.0<1>:f    r11.0<1;1,0>:ud                  {Compacted}
(W)     bfn.0xF8 (1|M0)          r8.5<1>:ud    r5.6<0;0>:ud      r87.2<0;0>:ud     r5.7<0>:ud       // s0&s1|s2
        mov (8|M0)               r38.0<1>:ud   r31.2<4;1,0>:ub                  {F@7}
(W)     shr (1|M0)               r6.0<1>:ud    r8.1<0;1,0>:ud    18:w              
(W)     shr (1|M0)               r6.1<1>:ud    r8.2<0;1,0>:ud    18:w              
        shr (8|M0)               acc2.0<1>:ud  r10.0<1;1,0>:ud   24:w              
        shr (8|M0)               acc0.0<1>:ud  r10.0<1;1,0>:ud   15:w              
        mov (8|M0)               r19.0<1>:ud   r25.3<4;1,0>:ub                  {F@3}
        and (8|M0)               r29.0<1>:d    r12.0<1;1,0>:d    252645135:d               {F@2}
(W)     shr (1|M0)               r11.0<1>:ud   r8.3<0;1,0>:ud    12:w               {F@1}
(W)     and (1|M0)               r11.1<1>:d    r7.3<0;1,0>:d     48:w              
(W)     send.slm (1|M0)          r59      r39     null:0  0x0            0x0240E500           {$1} // wr:1+0, rd:4; load.slm.d32x32t.a32
        mov (8|M0)               r57.0<1>:ud   r2.0<4;1,0>:ub                  
        mad (8|M0)               r54.0<1>:f    r28.0<1;0>:f      r22.0<1;0>:f      r84.0<1>:f       {Compacted}
        mov (8|M0)               r41.0<1>:f    r37.0<1;1,0>:ud                  {Compacted}
(W)     mul (1|M0)               r3.3<1>:f     r3.2<0;1,0>:f     r7.5<0;1,0>:f   
(W)     mul (1|M0)               r3.5<1>:f     r3.4<0;1,0>:f     -r7.6<0;1,0>:f  
        shl (8|M0)               r12.0<1>:d    r10.0<1;1,0>:d    2:w               {Compacted}
        mov (8|M0)               r28.0<1>:f    r18.0<1;1,0>:ud                  {Compacted}
(W)     or (1|M0)                r37.0<1>:d    r77.7<0;1,0>:d    268436096:d               {F@4}
        shr (8|M0)               r24.0<1>:ud   r10.0<1;1,0>:ud   7:w              
        mov (8|M0)               r55.0<1>:f    r40.0<1;1,0>:ud                  {Compacted}
(W)     shr (1|M0)               r3.6<1>:ud    r8.1<0;1,0>:ud    26:w              
        bfn.0xF8 (8|M0)          r49.0<1>:ud   r48.0<1;0>:ud     r87.4<0;0>:ud     r49.0<1>:ud      // s0&s1|s2
        mov (8|M0)               r58.0<1>:f    r42.0<1;1,0>:ud                  {Compacted}
        mad (8|M0)               r85.0<1>:f    r5.5<0;0>:f       r27.0<1;0>:f      r5.4<0>:f        {Compacted}
        bfn.0xF8 (8|M0)          r47.0<1>:ud   r30.0<1;0>:ud     r87.4<0;0>:ud     r47.0<1>:ud      // s0&s1|s2
        mul (8|M0)               r56.0<1>:f    r80.0<1;1,0>:f    r35.0<1;1,0>:f   {Compacted,$14.dst}
        mad (8|M0)               r81.0<1>:f    r3.1<0;0>:f       r13.0<1;0>:f      r3.0<0>:f        {Compacted}
        mad (8|M0)               r79.0<1>:f    r7.4<0;0>:f       r36.0<1;0>:f      r7.0<0>:f        {Compacted}
        bfn.0xF8 (8|M0)          r38.0<1>:ud   acc0.0<1;0>:ud    r87.4<0;0>:ud     r38.0<1>:ud      // s0&s1|s2
        bfn.0xF8 (8|M0)          r19.0<1>:ud   acc2.0<1;0>:ud    r87.4<0;0>:ud     r19.0<1>:ud      // s0&s1|s2
(W)     mov (1|M0)               r2.0<1>:f     r8.4<0;1,0>:ud                   {Compacted,I@7}
(W)     mov (1|M0)               r2.1<1>:f     r8.5<0;1,0>:ud                  
(W)     bfn.0xF8 (1|M0)          r2.2<1>:ud    r8.6<0;0>:ud      r87.2<0;0>:ud     r8.7<0>:ud       // s0&s1|s2
(W)     bfn.0xF8 (1|M0)          r2.3<1>:ud    r11.0<0;0>:ud     r87.2<0;0>:ud     r11.1<0>:ud      // s0&s1|s2
(W)     shr (1|M0)               r2.4<1>:ud    r8.3<0;1,0>:ud    16:w              
(W)     and (1|M0)               r2.5<1>:d     r6.0<0;1,0>:d     48:w               {Compacted}
(W)     shr (1|M0)               r2.6<1>:ud    r8.3<0;1,0>:ud    20:w              
(W)     and (1|M0)               r2.7<1>:d     r6.1<0;1,0>:d     48:w              
        shr (8|M0)               r18.0<1>:ud   r17.0<1;1,0>:ud   4:w               {F@7}
        mov (8|M0)               r27.0<1>:ud   r31.1<4;1,0>:ub                  {F@6}
        mov (8|M0)               r30.0<1>:ud   r25.2<4;1,0>:ub                 
        shr (8|M0)               acc0.0<1>:ud  r10.0<1;1,0>:ud   16:w              
        shr (8|M0)               r36.0<1>:ud   r10.0<1;1,0>:ud   25:w               {F@3}
        mov (8|M0)               r26.0<1>:ud   r29.3<4;1,0>:ub                 
        and (8|M0)               r9.0<1>:d     r17.0<1;1,0>:d    252645135:d              
(W)     send.slm (1|M0)          r63      r37     null:0  0x0            0x0240E500           {$2} // wr:1+0, rd:4; load.slm.d32x32t.a32
        bfn.0xF8 (8|M0)          r57.0<1>:ud   r12.0<1;0>:ud     r87.4<0;0>:ud     r57.0<1>:ud      // s0&s1|s2
        mad (8|M0)               r95.0<1>:f    r3.5<0;0>:f       r28.0<1;0>:f      r3.3<0>:f       
(W)     or (1|M0)                r28.0<1>:d    r77.7<0;1,0>:d    268436224:d               {F@1}
        shl (8|M0)               r14.0<1>:d    r10.0<1;1,0>:d    1:w               {Compacted}
        mov (8|M0)               r15.0<1>:ud   r31.0<4;1,0>:ub                 
(W)     shr (1|M0)               r7.2<1>:ud    r8.3<0;1,0>:ud    24:w              
        mov (8|M0)               r39.0<1>:ud   r25.1<4;1,0>:ub                  {$1.src}
        mad (8|M0)               r86.0<1>:f    r5.5<0;0>:f       r41.0<1;0>:f      r5.4<0>:f        {Compacted}
(W)     shr (1|M0)               r7.5<1>:ud    r8.3<0;1,0>:ud    28:w              
(W)     shr (1|M0)               r7.6<1>:ud    r8.2<0;1,0>:ud    26:w              
        mad (8|M0)               r82.0<1>:f    r3.1<0;0>:f       r55.0<1;0>:f      r3.0<0>:f        {Compacted}
(W)     and (1|M0)               r7.3<1>:d     r3.6<0;1,0>:d     48:w              
        mov (8|M0)               r48.0<1>:f    r49.0<1;1,0>:ud                  {Compacted}
        mad (8|M0)               r99.0<1>:f    r7.4<0;0>:f       r58.0<1;0>:f      r7.0<0>:f        {Compacted}
        mov (8|M0)               r40.0<1>:f    r47.0<1;1,0>:ud                  {Compacted}
        mad (8|M0)               r42.0<1>:f    r56.0<1;0>:f      r34.0<1;0>:f      r81.0<1>:f       {Compacted}
        mov (8|M0)               r16.0<1>:f    r38.0<1;1,0>:ud                  {Compacted}
(W)     mul (1|M0)               r3.7<1>:f     r3.2<0;1,0>:f     r2.0<0;1,0>:f   
        mad (8|M0)               acc2.0<1>:f   r54.0<1;0>:f      r21.0<1;0>:f      r85.0<1>:f       {Compacted}
(W)     mov (1|M0)               r5.6<1>:f     r2.3<0;1,0>:ud                  
(W)     bfn.0xF8 (1|M0)          r5.7<1>:ud    r2.4<0;0>:ud      r87.2<0;0>:ud     r2.5<0>:ud       // s0&s1|s2
        mul (8|M0)               acc3.0<1>:f   r79.0<1;1,0>:f    r46.0<1;1,0>:f   {Compacted,$0.dst}
(W)     bfn.0xF8 (1|M0)          r7.1<1>:ud    r2.6<0;0>:ud      r87.2<0;0>:ud     r2.7<0>:ud       // s0&s1|s2
        bfn.0xF8 (8|M0)          r27.0<1>:ud   r24.0<1;0>:ud     r87.4<0;0>:ud     r27.0<1>:ud      // s0&s1|s2
        bfn.0xF8 (8|M0)          r30.0<1>:ud   acc0.0<1;0>:ud    r87.4<0;0>:ud     r30.0<1>:ud      // s0&s1|s2
        shr (8|M0)               acc0.0<1>:ud  r10.0<1;1,0>:ud   8:w              
        bfn.0xF8 (8|M0)          r26.0<1>:ud   r36.0<1;0>:ud     r87.4<0;0>:ud     r26.0<1>:ud      // s0&s1|s2
        mov (8|M0)               r12.0<1>:f    r19.0<1;1,0>:ud                  {Compacted}
(W)     mul (1|M0)               r5.4<1>:f     r3.4<0;1,0>:f     -r2.1<0;1,0>:f  
        shr (8|M0)               r41.0<1>:ud   r10.0<1;1,0>:ud   17:w              
(W)     mov (1|M0)               r5.5<1>:f     r2.2<0;1,0>:ud                  
        mov (8|M0)               r47.0<1>:ud   r29.2<4;1,0>:ub                  {F@7}
        shr (8|M0)               r24.0<1>:ud   r10.0<1;1,0>:ud   26:w              
        mov (8|M0)               r13.0<1>:ud   r9.3<4;1,0>:ub                  
        and (8|M0)               r19.0<1>:d    r18.0<1;1,0>:d    252645135:d               {F@3}
        mov (8|M0)               r36.0<1>:f    r57.0<1;1,0>:ud                  {Compacted,I@6}
(W)     send.slm (1|M0)          r54      r28     null:0  0x0            0x0240E500           {A@1,$5} // wr:1+0, rd:4; load.slm.d32x32t.a32
        mov (8|M0)               r18.0<1>:ud   r25.0<4;1,0>:ub                 
(W)     or (1|M0)                r25.0<1>:d    r77.7<0;1,0>:d    268436352:d              
        shr (8|M0)               r22.0<1>:ud   r10.0<1;1,0>:ud   27:w              
        bfn.0xF8 (8|M0)          r15.0<1>:ud   r14.0<1;0>:ud     r87.4<0;0>:ud     r15.0<1>:ud      // s0&s1|s2
        mul (8|M0)               r8.0<1>:f     r95.0<1;1,0>:f    r53.0<1;1,0>:f   {Compacted,$15.dst}
        mad (8|M0)               r100.0<1>:f   r7.4<0;0>:f       r48.0<1;0>:f      r7.0<0>:f        {Compacted}
        mad (8|M0)               r102.0<1>:f   r3.1<0;0>:f       r40.0<1;0>:f      r3.0<0>:f        {Compacted}
        mad (8|M0)               r96.0<1>:f    r3.5<0;0>:f       r16.0<1;0>:f      r3.3<0>:f       
        mov (8|M0)               r21.0<1>:ud   r29.1<4;1,0>:ub                 
        mad (8|M0)               r31.0<1>:f    acc2.0<1;0>:f     r20.0<1;0>:f      r86.0<1>:f      
(W)     mov (1|M0)               r3.6<1>:f     r5.7<0;1,0>:ud                  
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r45.0<1;0>:f      r99.0<1>:f      
        mov (8|M0)               r49.0<1>:f    r27.0<1;1,0>:ud                  {Compacted}
        bfn.0xF8 (8|M0)          r39.0<1>:ud   acc0.0<1;0>:ud    r87.4<0;0>:ud     r39.0<1>:ud      // s0&s1|s2
        mad (8|M0)               r92.0<1>:f    r5.4<0;0>:f       r12.0<1;0>:f      r3.7<0>:f       
        mad (8|M0)               acc0.0<1>:f   r42.0<1;0>:f      r33.0<1;0>:f      r82.0<1>:f       {Compacted,I@1}
        bfn.0xF8 (8|M0)          r47.0<1>:ud   r41.0<1;0>:ud     r87.4<0;0>:ud     r47.0<1>:ud      // s0&s1|s2
        bfn.0xF8 (8|M0)          r13.0<1>:ud   r24.0<1;0>:ud     r87.4<0;0>:ud     r13.0<1>:ud      // s0&s1|s2
        mov (8|M0)               r23.0<1>:ud   r19.3<4;1,0>:ub                 
        shr (8|M0)               r14.0<1>:ud   r10.0<1;1,0>:ud   18:w              
(W)     mul (1|M0)               r3.0<1>:f     r3.2<0;1,0>:f     r5.5<0;1,0>:f   
(W)     mul (1|M0)               r3.1<1>:f     r3.4<0;1,0>:f     -r5.6<0;1,0>:f  
        mov (8|M0)               r16.0<1>:ud   r9.2<4;1,0>:ub                   {F@7}
        mov (8|M0)               r11.0<1>:f    r30.0<1;1,0>:ud                  {Compacted}
        shr (8|M0)               r20.0<1>:ud   r10.0<1;1,0>:ud   9:w               {F@7}
        mov (8|M0)               r6.0<1>:f     r26.0<1;1,0>:ud                  {Compacted}
(W)     mov (1|M0)               r17.0<1>:f    r7.1<0;1,0>:ud                   {Compacted}
(W)     bfn.0xF8 (1|M0)          r12.0<1>:ud   r7.2<0;0>:ud      r87.2<0;0>:ud     r7.3<0>:ud       {F@7} // s0&s1|s2
(W)     bfn.0xEA (1|M0)          r12.1<1>:ud   r7.5<0;0>:ud      r7.6<0;0>:ud      r87.3<0>:ud      // s0|s1&s2
        mad (8|M0)               r101.0<1>:f   r7.4<0;0>:f       r36.0<1;0>:f      r7.0<0>:f        {Compacted}
(W)     send.slm (1|M0)          r33      r25     null:0  0x0            0x0240E500           {A@1,$7} // wr:1+0, rd:4; load.slm.d32x32t.a32
        shr (8|M0)               r28.0<1>:ud   r10.0<1;1,0>:ud   1:w               {$5.src}
        bfn.0xF8 (8|M0)          r18.0<1>:ud   r10.0<1;0>:ud     r87.4<0;0>:ud     r18.0<1>:ud      // s0&s1|s2
        mad (8|M0)               r37.0<1>:f    r8.0<1;0>:f       r52.0<1;0>:f      r96.0<1>:f       {Compacted,$2.src}
        mad (8|M0)               r97.0<1>:f    r3.5<0;0>:f       r49.0<1;0>:f      r3.3<0>:f       
        mov (8|M0)               r40.0<1>:f    r39.0<1;1,0>:ud                  {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r32.0<1;0>:f      r102.0<1>:f     
        mul (8|M0)               acc2.0<1>:f   r92.0<1;1,0>:f    r62.0<1;1,0>:f   {Compacted,$1.dst}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r44.0<1;0>:f      r100.0<1>:f     
        bfn.0xF8 (8|M0)          r23.0<1>:ud   r22.0<1;0>:ud     r87.4<0;0>:ud     r23.0<1>:ud      {I@7} // s0&s1|s2
(W)     mul (1|M0)               r5.5<1>:f     r3.2<0;1,0>:f     r3.6<0;1,0>:f   
        mov (8|M0)               r30.0<1>:f    r15.0<1;1,0>:ud                  {Compacted}
        bfn.0xF8 (8|M0)          r16.0<1>:ud   r14.0<1;0>:ud     r87.4<0;0>:ud     r16.0<1>:ud      {I@7} // s0&s1|s2
        mad (8|M0)               r93.0<1>:f    r5.4<0;0>:f       r11.0<1;0>:f      r3.7<0>:f       
        add (8|M0)               acc1.0<1>:f   r69.0<1;1,0>:f    r31.0<1;1,0>:f   {Compacted}
        bfn.0xF8 (8|M0)          r21.0<1>:ud   r20.0<1;0>:ud     r87.4<0;0>:ud     r21.0<1>:ud      {I@7} // s0&s1|s2
        mad (8|M0)               r90.0<1>:f    r3.1<0;0>:f       r6.0<1;0>:f       r3.0<0>:f        {Compacted}
(W)     mul (1|M0)               r5.6<1>:f     r3.4<0;1,0>:f     -r17.0<0;1,0>:f 
(W)     mov (1|M0)               r5.7<1>:f     r12.0<0;1,0>:ud                  {Compacted,I@7}
        shr (8|M0)               r7.0<1>:ud    r10.0<1;1,0>:ud   10:w              
        mov (8|M0)               r8.0<1>:f     r13.0<1;1,0>:ud                  {Compacted}
        mov (8|M0)               r2.0<1>:f     r47.0<1;1,0>:ud                  {Compacted}
        mov (8|M0)               r32.0<1>:ud   r19.2<4;1,0>:ub                 
        mov (8|M0)               r15.0<1>:ud   r9.1<4;1,0>:ub                   {F@7}
        shr (8|M0)               r11.0<1>:ud   r10.0<1;1,0>:ud   19:w               {F@7}
        mov (8|M0)               r31.0<1>:ud   r29.0<4;1,0>:ub                  {F@6}
(W)     mov (1|M0)               r20.0<1>:f    r12.1<0;1,0>:ud                  {Compacted,A@6}
        mov (8|M0)               r25.0<1>:ud   r9.0<4;1,0>:ub                   {$7.src}
        mad (8|M0)               r94.0<1>:f    r5.4<0;0>:f       r40.0<1;0>:f      r3.7<0>:f       
        shr (8|M0)               r38.0<1>:ud   r10.0<1;1,0>:ud   2:w              
        mad (8|M0)               r98.0<1>:f    r3.5<0;0>:f       r30.0<1;0>:f      r3.3<0>:f       
        mov (8|M0)               r14.0<1>:f    r18.0<1;1,0>:ud                  {Compacted}
        add (8|M0)               r6.0<1>:f     acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mov (8|M0)               r22.0<1>:f    r21.0<1;1,0>:ud                  {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r61.0<1;0>:f      r93.0<1>:f      
(W)     mul (1|M0)               r20.1<1>:f    r3.2<0;1,0>:f     r5.7<0;1,0>:f    {F@7}
        mad (8|M0)               acc2.0<1>:f   r37.0<1;0>:f      r51.0<1;0>:f      r97.0<1>:f       {Compacted}
        mad (8|M0)               r89.0<1>:f    r5.6<0;0>:f       r8.0<1;0>:f       r5.5<0>:f        {F@7}
        mad (8|M0)               r91.0<1>:f    r3.1<0;0>:f       r2.0<1;0>:f       r3.0<0>:f        {Compacted,F@7}
        bfn.0xF8 (8|M0)          r15.0<1>:ud   r7.0<1;0>:ud      r87.4<0;0>:ud     r15.0<1>:ud      {I@5} // s0&s1|s2
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r43.0<1;0>:f      r101.0<1>:f     
        bfn.0xF8 (8|M0)          r32.0<1>:ud   r11.0<1;0>:ud     r87.4<0;0>:ud     r32.0<1>:ud      {I@5} // s0&s1|s2
        bfn.0xF8 (8|M0)          r31.0<1>:ud   r28.0<1;0>:ud     r87.4<0;0>:ud     r31.0<1>:ud      {I@5} // s0&s1|s2
        mul (8|M0)               acc0.0<1>:f   r90.0<1;1,0>:f    r66.0<1;1,0>:f   {Compacted,$2.dst}
        shr (8|M0)               r18.0<1>:ud   r10.0<1;1,0>:ud   11:w               {F@7}
        mov (8|M0)               r26.0<1>:ud   r19.1<4;1,0>:ub                 
        mov (8|M0)               r27.0<1>:f    r23.0<1;1,0>:ud                  {Compacted}
(W)     mul (1|M0)               r2.0<1>:f     r3.4<0;1,0>:f     -r20.0<0;1,0>:f  {Compacted}
        mov (8|M0)               r24.0<1>:f    r16.0<1;1,0>:ud                  {Compacted}
        bfn.0xF8 (8|M0)          r25.0<1>:ud   r38.0<1;0>:ud     r87.4<0;0>:ud     r25.0<1>:ud      {I@6} // s0&s1|s2
        mad (8|M0)               r106.0<1>:f   r5.4<0;0>:f       r14.0<1;0>:f      r3.7<0>:f       
        mad (8|M0)               r105.0<1>:f   r3.1<0;0>:f       r22.0<1;0>:f      r3.0<0>:f        {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r60.0<1;0>:f      r94.0<1>:f      
        add (8|M0)               r21.0<1>:f    r6.0<1;1,0>:f     acc3.0<1;1,0>:f 
        mov (8|M0)               r11.0<1>:f    r15.0<1;1,0>:ud                  {Compacted,A@5}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r50.0<1;0>:f      r98.0<1>:f      
        mov (8|M0)               r9.0<1>:f     r31.0<1;1,0>:ud                  {Compacted,I@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r65.0<1;0>:f      r91.0<1>:f      
        shr (8|M0)               r23.0<1>:ud   r10.0<1;1,0>:ud   3:w               {F@7}
        bfn.0xF8 (8|M0)          r26.0<1>:ud   r18.0<1;0>:ud     r87.4<0;0>:ud     r26.0<1>:ud      {I@3} // s0&s1|s2
        mul (8|M0)               r16.0<1>:f    r89.0<1;1,0>:f    r57.0<1;1,0>:f   {Compacted,$5.dst}
        mad (8|M0)               r103.0<1>:f   r2.0<0;0>:f       r27.0<1;0>:f      r20.1<0>:f       {Compacted,F@7}
        mad (8|M0)               r104.0<1>:f   r5.6<0;0>:f       r24.0<1;0>:f      r5.5<0>:f        {F@7}
        mov (8|M0)               r6.0<1>:ud    r19.0<4;1,0>:ub                  {F@7}
        mov (8|M0)               r13.0<1>:f    r32.0<1;1,0>:ud                  {Compacted}
        mad (8|M0)               r17.0<1>:f    acc1.0<1;0>:f     r59.0<1;0>:f      r106.0<1>:f     
        mov (8|M0)               r15.0<1>:f    r25.0<1;1,0>:ud                  {Compacted,I@4}
        mad (8|M0)               r108.0<1>:f   r5.6<0;0>:f       r11.0<1;0>:f      r5.5<0>:f        {F@7}
        add (8|M0)               acc2.0<1>:f   r21.0<1;1,0>:f    acc2.0<1;1,0>:f 
        mad (8|M0)               r109.0<1>:f   r3.1<0;0>:f       r9.0<1;0>:f       r3.0<0>:f        {Compacted,F@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r64.0<1;0>:f      r105.0<1>:f     
        mov (8|M0)               r10.0<1>:f    r26.0<1;1,0>:ud                  {Compacted,I@2}
        sync.nop                             null                             {Compacted,$7.dst}
        mul (8|M0)               acc3.0<1>:f   r103.0<1;1,0>:f   r36.0<1;1,0>:f   {Compacted,F@7}
        mad (8|M0)               acc1.0<1>:f   r16.0<1;0>:f      r56.0<1;0>:f      r104.0<1>:f      {Compacted,F@7}
        bfn.0xF8 (8|M0)          r6.0<1>:ud    r23.0<1;0>:ud     r87.4<0;0>:ud     r6.0<1>:ud       {I@1} // s0&s1|s2
        mad (8|M0)               r107.0<1>:f   r2.0<0;0>:f       r13.0<1;0>:f      r20.1<0>:f       {Compacted,F@7}
        mad (8|M0)               r112.0<1>:f   r5.6<0;0>:f       r15.0<1;0>:f      r5.5<0>:f        {F@7}
        add (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r17.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r63.0<1;0>:f      r109.0<1>:f      {F@7}
        mad (8|M0)               r111.0<1>:f   r2.0<0;0>:f       r10.0<1;0>:f      r20.1<0>:f       {Compacted,F@7}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r55.0<1;0>:f      r108.0<1>:f     
        mov (8|M0)               r7.0<1>:f     r6.0<1;1,0>:ud                   {Compacted,I@1}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r35.0<1;0>:f      r107.0<1>:f      {F@7}
        add (8|M0)               acc0.0<1>:f   acc2.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r54.0<1;0>:f      r112.0<1>:f      {F@7}
        mad (8|M0)               r110.0<1>:f   r2.0<0;0>:f       r7.0<1;0>:f       r20.1<0>:f       {Compacted,F@4}
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     r34.0<1;0>:f      r111.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r33.0<1;0>:f      r110.0<1>:f      {F@3}
        add (8|M0)               r69.0<1>:f    acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
(~f1.1) goto (8|M0)                          L12624                  L12624                
L6880:
(W)     or (1|M0)                r2.0<1>:d     r77.7<0;1,0>:d    268436480:d              
(W)     or (1|M0)                r3.0<1>:d     r77.7<0;1,0>:d    268436608:d              
(W)     send.slm (1|M0)          r6       r2      null:0  0x0            0x0240E500           {A@2,$8} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     send.slm (1|M0)          r10      r3      null:0  0x0            0x0240E500           {A@1,$9} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     or (1|M0)                r14.0<1>:d    r77.7<0;1,0>:d    268436736:d              
(W)     or (1|M0)                r19.0<1>:d    r77.7<0;1,0>:d    268436864:d              
(W)     send.slm (1|M0)          r15      r14     null:0  0x0            0x0240E500           {A@2,$10} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     send.slm (1|M0)          r21      r19     null:0  0x0            0x0240E500           {A@1,$11} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     or (1|M0)                r25.0<1>:d    r77.7<0;1,0>:d    268436992:d              
        mul (8|M0)               acc0.0<1>:f   r83.0<1;1,0>:f    r9.0<1;1,0>:f    {Compacted,$8.dst}
        sync.nop                             null                             {Compacted,I@1}
(W)     send.slm (1|M0)          r28      r25     null:0  0x0            0x0240E500           {$12} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     or (1|M0)                r32.0<1>:d    r77.7<0;1,0>:d    268437120:d              
        mul (8|M0)               acc1.0<1>:f   r80.0<1;1,0>:f    r13.0<1;1,0>:f   {Compacted,$9.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r8.0<1;0>:f       r84.0<1>:f      
(W)     send.slm (1|M0)          r34      r32     null:0  0x0            0x0240E500           {A@1,$13} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     or (1|M0)                r14.0<1>:d    r77.7<0;1,0>:d    268437248:d               {$10.src}
        mul (8|M0)               acc2.0<1>:f   r79.0<1;1,0>:f    r18.0<1;1,0>:f   {Compacted,$10.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r12.0<1;0>:f      r81.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r7.0<1;0>:f       r85.0<1>:f      
        sync.nop                             null                             {Compacted,I@1}
(W)     send.slm (1|M0)          r40      r14     null:0  0x0            0x0240E500           {$14} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     or (1|M0)                r44.0<1>:d    r77.7<0;1,0>:d    268437376:d              
        mul (8|M0)               acc3.0<1>:f   r95.0<1;1,0>:f    r24.0<1;1,0>:f   {Compacted,$11.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r17.0<1;0>:f      r99.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r11.0<1;0>:f      r82.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r6.0<1;0>:f       r86.0<1>:f      
        sync.nop                             null                             {Compacted,I@1}
(W)     send.slm (1|M0)          r46      r44     null:0  0x0            0x0240E500           {$15} // wr:1+0, rd:4; load.slm.d32x32t.a32
        mul (8|M0)               r45.0<1>:f    r92.0<1;1,0>:f    r31.0<1;1,0>:f   {Compacted,$12.dst}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r23.0<1;0>:f      r96.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r16.0<1;0>:f      r100.0<1>:f     
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r10.0<1;0>:f      r102.0<1>:f     
        add (8|M0)               acc0.0<1>:f   r70.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mul (8|M0)               r7.0<1>:f     r90.0<1;1,0>:f    r37.0<1;1,0>:f   {Compacted,$13.dst}
        mad (8|M0)               r6.0<1>:f     r45.0<1;0>:f      r30.0<1;0>:f      r93.0<1>:f       {Compacted,F@6}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r22.0<1;0>:f      r97.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r15.0<1;0>:f      r101.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mul (8|M0)               acc1.0<1>:f   r89.0<1;1,0>:f    r43.0<1;1,0>:f   {Compacted,$14.dst}
        mad (8|M0)               r10.0<1>:f    r7.0<1;0>:f       r36.0<1;0>:f      r91.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r9.0<1>:f     r6.0<1;0>:f       r29.0<1;0>:f      r94.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r8.0<1>:f     acc3.0<1;0>:f     r21.0<1;0>:f      r98.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc2.0<1;1,0>:f 
        mul (8|M0)               acc2.0<1>:f   r103.0<1;1,0>:f   r49.0<1;1,0>:f   {Compacted,$15.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r42.0<1;0>:f      r104.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   r10.0<1;0>:f      r35.0<1;0>:f      r105.0<1>:f      {Compacted,F@6}
        mad (8|M0)               r12.0<1>:f    r9.0<1;0>:f       r28.0<1;0>:f      r106.0<1>:f      {Compacted,F@6}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r8.0<1;1,0>:f    {Compacted,F@6}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r48.0<1;0>:f      r107.0<1>:f     
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r41.0<1;0>:f      r108.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r34.0<1;0>:f      r109.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r12.0<1;1,0>:f   {Compacted,F@5}
(W)     mov (1|M0)               f1.1<1>:uw    r68.8<0;1,0>:uw                 
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r47.0<1;0>:f      r111.0<1>:f     
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r40.0<1;0>:f      r112.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc3.0<1;1,0>:f 
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r46.0<1;0>:f      r110.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        add (8|M0)               r70.0<1>:f    acc0.0<1;1,0>:f   acc2.0<1;1,0>:f 
(~f1.1) goto (8|M0)                          L12624                  L12624                
L7712:
(W)     or (1|M0)                r2.0<1>:d     r77.7<0;1,0>:d    268437504:d              
(W)     or (1|M0)                r3.0<1>:d     r77.7<0;1,0>:d    268437632:d              
(W)     send.slm (1|M0)          r6       r2      null:0  0x0            0x0240E500           {A@2,$0} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     send.slm (1|M0)          r10      r3      null:0  0x0            0x0240E500           {A@1,$1} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     or (1|M0)                r14.0<1>:d    r77.7<0;1,0>:d    268437760:d              
(W)     or (1|M0)                r19.0<1>:d    r77.7<0;1,0>:d    268437888:d              
(W)     send.slm (1|M0)          r15      r14     null:0  0x0            0x0240E500           {A@2,$2} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     send.slm (1|M0)          r21      r19     null:0  0x0            0x0240E500           {A@1,$5} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     or (1|M0)                r25.0<1>:d    r77.7<0;1,0>:d    268438016:d              
        mul (8|M0)               acc0.0<1>:f   r83.0<1;1,0>:f    r9.0<1;1,0>:f    {Compacted,$0.dst}
        sync.nop                             null                             {Compacted,I@1}
(W)     send.slm (1|M0)          r28      r25     null:0  0x0            0x0240E500           {$7} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     or (1|M0)                r32.0<1>:d    r77.7<0;1,0>:d    268438144:d              
        mul (8|M0)               acc1.0<1>:f   r80.0<1;1,0>:f    r13.0<1;1,0>:f   {Compacted,$1.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r8.0<1;0>:f       r84.0<1>:f      
        sync.nop                             null                             {Compacted,I@1}
(W)     send.slm (1|M0)          r34      r32     null:0  0x0            0x0240E500           {$8} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     or (1|M0)                r14.0<1>:d    r77.7<0;1,0>:d    268438272:d               {$2.src}
        mul (8|M0)               acc2.0<1>:f   r79.0<1;1,0>:f    r18.0<1;1,0>:f   {Compacted,$2.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r12.0<1;0>:f      r81.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r7.0<1;0>:f       r85.0<1>:f      
(W)     send.slm (1|M0)          r40      r14     null:0  0x0            0x0240E500           {A@1,$9} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     or (1|M0)                r44.0<1>:d    r77.7<0;1,0>:d    268438400:d              
        mul (8|M0)               acc3.0<1>:f   r95.0<1;1,0>:f    r24.0<1;1,0>:f   {Compacted,$5.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r17.0<1;0>:f      r99.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r11.0<1;0>:f      r82.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r6.0<1;0>:f       r86.0<1>:f      
        sync.nop                             null                             {Compacted,I@1}
(W)     send.slm (1|M0)          r46      r44     null:0  0x0            0x0240E500           {$10} // wr:1+0, rd:4; load.slm.d32x32t.a32
        mul (8|M0)               r45.0<1>:f    r92.0<1;1,0>:f    r31.0<1;1,0>:f   {Compacted,$7.dst}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r23.0<1;0>:f      r96.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r16.0<1;0>:f      r100.0<1>:f     
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r10.0<1;0>:f      r102.0<1>:f     
        add (8|M0)               acc0.0<1>:f   r71.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mul (8|M0)               r7.0<1>:f     r90.0<1;1,0>:f    r37.0<1;1,0>:f   {Compacted,$8.dst}
        mad (8|M0)               r6.0<1>:f     r45.0<1;0>:f      r30.0<1;0>:f      r93.0<1>:f       {Compacted,F@6}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r22.0<1;0>:f      r97.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r15.0<1;0>:f      r101.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mul (8|M0)               acc1.0<1>:f   r89.0<1;1,0>:f    r43.0<1;1,0>:f   {Compacted,$9.dst}
        mad (8|M0)               r10.0<1>:f    r7.0<1;0>:f       r36.0<1;0>:f      r91.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r9.0<1>:f     r6.0<1;0>:f       r29.0<1;0>:f      r94.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r8.0<1>:f     acc3.0<1;0>:f     r21.0<1;0>:f      r98.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc2.0<1;1,0>:f 
        mul (8|M0)               acc2.0<1>:f   r103.0<1;1,0>:f   r49.0<1;1,0>:f   {Compacted,$10.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r42.0<1;0>:f      r104.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   r10.0<1;0>:f      r35.0<1;0>:f      r105.0<1>:f      {Compacted,F@6}
        mad (8|M0)               r12.0<1>:f    r9.0<1;0>:f       r28.0<1;0>:f      r106.0<1>:f      {Compacted,F@6}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r8.0<1;1,0>:f    {Compacted,F@6}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r48.0<1;0>:f      r107.0<1>:f     
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r41.0<1;0>:f      r108.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r34.0<1;0>:f      r109.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r12.0<1;1,0>:f   {Compacted,F@5}
(W)     mov (1|M0)               f1.1<1>:uw    r68.9<0;1,0>:uw                 
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r47.0<1;0>:f      r111.0<1>:f     
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r40.0<1;0>:f      r112.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc3.0<1;1,0>:f 
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r46.0<1;0>:f      r110.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        add (8|M0)               r71.0<1>:f    acc0.0<1;1,0>:f   acc2.0<1;1,0>:f 
(~f1.1) goto (8|M0)                          L12624                  L12624                
L8544:
(W)     or (1|M0)                r2.0<1>:d     r77.7<0;1,0>:d    268438528:d              
(W)     or (1|M0)                r3.0<1>:d     r77.7<0;1,0>:d    268438656:d              
(W)     send.slm (1|M0)          r6       r2      null:0  0x0            0x0240E500           {A@2,$11} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     send.slm (1|M0)          r10      r3      null:0  0x0            0x0240E500           {A@1,$12} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     or (1|M0)                r14.0<1>:d    r77.7<0;1,0>:d    268438784:d              
(W)     or (1|M0)                r19.0<1>:d    r77.7<0;1,0>:d    268438912:d              
(W)     send.slm (1|M0)          r15      r14     null:0  0x0            0x0240E500           {A@2,$13} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     send.slm (1|M0)          r21      r19     null:0  0x0            0x0240E500           {A@1,$14} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     or (1|M0)                r25.0<1>:d    r77.7<0;1,0>:d    268439040:d              
        mul (8|M0)               acc0.0<1>:f   r83.0<1;1,0>:f    r9.0<1;1,0>:f    {Compacted,$11.dst}
        sync.nop                             null                             {Compacted,I@1}
(W)     send.slm (1|M0)          r28      r25     null:0  0x0            0x0240E500           {$15} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     or (1|M0)                r32.0<1>:d    r77.7<0;1,0>:d    268439168:d              
        mul (8|M0)               acc1.0<1>:f   r80.0<1;1,0>:f    r13.0<1;1,0>:f   {Compacted,$12.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r8.0<1;0>:f       r84.0<1>:f      
        sync.nop                             null                             {Compacted,I@1}
(W)     send.slm (1|M0)          r34      r32     null:0  0x0            0x0240E500           {$0} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     or (1|M0)                r14.0<1>:d    r77.7<0;1,0>:d    268439296:d               {$13.src}
        mul (8|M0)               acc2.0<1>:f   r79.0<1;1,0>:f    r18.0<1;1,0>:f   {Compacted,$13.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r12.0<1;0>:f      r81.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r7.0<1;0>:f       r85.0<1>:f      
(W)     send.slm (1|M0)          r40      r14     null:0  0x0            0x0240E500           {A@1,$1} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     or (1|M0)                r44.0<1>:d    r77.7<0;1,0>:d    268439424:d              
        mul (8|M0)               acc3.0<1>:f   r95.0<1;1,0>:f    r24.0<1;1,0>:f   {Compacted,$14.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r17.0<1;0>:f      r99.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r11.0<1;0>:f      r82.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r6.0<1;0>:f       r86.0<1>:f      
        sync.nop                             null                             {Compacted,I@1}
(W)     send.slm (1|M0)          r46      r44     null:0  0x0            0x0240E500           {$2} // wr:1+0, rd:4; load.slm.d32x32t.a32
        mul (8|M0)               r45.0<1>:f    r92.0<1;1,0>:f    r31.0<1;1,0>:f   {Compacted,$15.dst}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r23.0<1;0>:f      r96.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r16.0<1;0>:f      r100.0<1>:f     
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r10.0<1;0>:f      r102.0<1>:f     
        add (8|M0)               acc0.0<1>:f   r72.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mul (8|M0)               r7.0<1>:f     r90.0<1;1,0>:f    r37.0<1;1,0>:f   {Compacted,$0.dst}
        mad (8|M0)               r6.0<1>:f     r45.0<1;0>:f      r30.0<1;0>:f      r93.0<1>:f       {Compacted,F@6}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r22.0<1;0>:f      r97.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r15.0<1;0>:f      r101.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mul (8|M0)               acc1.0<1>:f   r89.0<1;1,0>:f    r43.0<1;1,0>:f   {Compacted,$1.dst}
        mad (8|M0)               r10.0<1>:f    r7.0<1;0>:f       r36.0<1;0>:f      r91.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r9.0<1>:f     r6.0<1;0>:f       r29.0<1;0>:f      r94.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r8.0<1>:f     acc3.0<1;0>:f     r21.0<1;0>:f      r98.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc2.0<1;1,0>:f 
        mul (8|M0)               acc2.0<1>:f   r103.0<1;1,0>:f   r49.0<1;1,0>:f   {Compacted,$2.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r42.0<1;0>:f      r104.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   r10.0<1;0>:f      r35.0<1;0>:f      r105.0<1>:f      {Compacted,F@6}
        mad (8|M0)               r12.0<1>:f    r9.0<1;0>:f       r28.0<1;0>:f      r106.0<1>:f      {Compacted,F@6}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r8.0<1;1,0>:f    {Compacted,F@6}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r48.0<1;0>:f      r107.0<1>:f     
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r41.0<1;0>:f      r108.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r34.0<1;0>:f      r109.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r12.0<1;1,0>:f   {Compacted,F@5}
(W)     mov (1|M0)               f1.1<1>:uw    r68.10<0;1,0>:uw                
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r47.0<1;0>:f      r111.0<1>:f     
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r40.0<1;0>:f      r112.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc3.0<1;1,0>:f 
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r46.0<1;0>:f      r110.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        add (8|M0)               r72.0<1>:f    acc0.0<1;1,0>:f   acc2.0<1;1,0>:f 
(~f1.1) goto (8|M0)                          L12624                  L12624                
L9376:
(W)     or (1|M0)                r2.0<1>:d     r77.7<0;1,0>:d    268439552:d              
(W)     or (1|M0)                r3.0<1>:d     r77.7<0;1,0>:d    268439680:d              
(W)     send.slm (1|M0)          r6       r2      null:0  0x0            0x0240E500           {A@2,$5} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     send.slm (1|M0)          r10      r3      null:0  0x0            0x0240E500           {A@1,$7} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     or (1|M0)                r14.0<1>:d    r77.7<0;1,0>:d    268439808:d              
(W)     or (1|M0)                r19.0<1>:d    r77.7<0;1,0>:d    268439936:d              
(W)     send.slm (1|M0)          r15      r14     null:0  0x0            0x0240E500           {A@2,$8} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     send.slm (1|M0)          r21      r19     null:0  0x0            0x0240E500           {A@1,$9} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     or (1|M0)                r25.0<1>:d    r77.7<0;1,0>:d    268440064:d              
        mul (8|M0)               acc0.0<1>:f   r83.0<1;1,0>:f    r9.0<1;1,0>:f    {Compacted,$5.dst}
        sync.nop                             null                             {Compacted,I@1}
(W)     send.slm (1|M0)          r28      r25     null:0  0x0            0x0240E500           {$10} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     or (1|M0)                r32.0<1>:d    r77.7<0;1,0>:d    268440192:d              
        mul (8|M0)               acc1.0<1>:f   r80.0<1;1,0>:f    r13.0<1;1,0>:f   {Compacted,$7.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r8.0<1;0>:f       r84.0<1>:f      
        sync.nop                             null                             {Compacted,I@1}
(W)     send.slm (1|M0)          r34      r32     null:0  0x0            0x0240E500           {$11} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     or (1|M0)                r14.0<1>:d    r77.7<0;1,0>:d    268440320:d               {$8.src}
        mul (8|M0)               acc2.0<1>:f   r79.0<1;1,0>:f    r18.0<1;1,0>:f   {Compacted,$8.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r12.0<1;0>:f      r81.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r7.0<1;0>:f       r85.0<1>:f      
(W)     send.slm (1|M0)          r40      r14     null:0  0x0            0x0240E500           {A@1,$12} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     or (1|M0)                r44.0<1>:d    r77.7<0;1,0>:d    268440448:d              
        mul (8|M0)               acc3.0<1>:f   r95.0<1;1,0>:f    r24.0<1;1,0>:f   {Compacted,$9.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r17.0<1;0>:f      r99.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r11.0<1;0>:f      r82.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r6.0<1;0>:f       r86.0<1>:f      
        sync.nop                             null                             {Compacted,I@1}
(W)     send.slm (1|M0)          r46      r44     null:0  0x0            0x0240E500           {$13} // wr:1+0, rd:4; load.slm.d32x32t.a32
        mul (8|M0)               r45.0<1>:f    r92.0<1;1,0>:f    r31.0<1;1,0>:f   {Compacted,$10.dst}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r23.0<1;0>:f      r96.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r16.0<1;0>:f      r100.0<1>:f     
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r10.0<1;0>:f      r102.0<1>:f     
        add (8|M0)               acc0.0<1>:f   r73.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mul (8|M0)               r7.0<1>:f     r90.0<1;1,0>:f    r37.0<1;1,0>:f   {Compacted,$11.dst}
        mad (8|M0)               r6.0<1>:f     r45.0<1;0>:f      r30.0<1;0>:f      r93.0<1>:f       {Compacted,F@6}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r22.0<1;0>:f      r97.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r15.0<1;0>:f      r101.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mul (8|M0)               acc1.0<1>:f   r89.0<1;1,0>:f    r43.0<1;1,0>:f   {Compacted,$12.dst}
        mad (8|M0)               r10.0<1>:f    r7.0<1;0>:f       r36.0<1;0>:f      r91.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r9.0<1>:f     r6.0<1;0>:f       r29.0<1;0>:f      r94.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r8.0<1>:f     acc3.0<1;0>:f     r21.0<1;0>:f      r98.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc2.0<1;1,0>:f 
        mul (8|M0)               acc2.0<1>:f   r103.0<1;1,0>:f   r49.0<1;1,0>:f   {Compacted,$13.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r42.0<1;0>:f      r104.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   r10.0<1;0>:f      r35.0<1;0>:f      r105.0<1>:f      {Compacted,F@6}
        mad (8|M0)               r12.0<1>:f    r9.0<1;0>:f       r28.0<1;0>:f      r106.0<1>:f      {Compacted,F@6}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r8.0<1;1,0>:f    {Compacted,F@6}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r48.0<1;0>:f      r107.0<1>:f     
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r41.0<1;0>:f      r108.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r34.0<1;0>:f      r109.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r12.0<1;1,0>:f   {Compacted,F@5}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r47.0<1;0>:f      r111.0<1>:f     
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r40.0<1;0>:f      r112.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc3.0<1;1,0>:f 
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r46.0<1;0>:f      r110.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        add (8|M0)               r73.0<1>:f    acc0.0<1;1,0>:f   acc2.0<1;1,0>:f 
(~f1.0) goto (8|M0)                          L12624                  L12624                
L10192:
(W)     or (1|M0)                r2.0<1>:d     r77.7<0;1,0>:d    268440576:d              
(W)     or (1|M0)                r3.0<1>:d     r77.7<0;1,0>:d    268440704:d              
(W)     send.slm (1|M0)          r6       r2      null:0  0x0            0x0240E500           {A@2,$14} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     send.slm (1|M0)          r10      r3      null:0  0x0            0x0240E500           {A@1,$15} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     or (1|M0)                r14.0<1>:d    r77.7<0;1,0>:d    268440832:d              
(W)     or (1|M0)                r19.0<1>:d    r77.7<0;1,0>:d    268440960:d              
(W)     send.slm (1|M0)          r15      r14     null:0  0x0            0x0240E500           {A@2,$0} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     send.slm (1|M0)          r21      r19     null:0  0x0            0x0240E500           {A@1,$1} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     or (1|M0)                r25.0<1>:d    r77.7<0;1,0>:d    268441088:d              
        mul (8|M0)               acc0.0<1>:f   r83.0<1;1,0>:f    r9.0<1;1,0>:f    {Compacted,$14.dst}
        sync.nop                             null                             {Compacted,I@1}
(W)     send.slm (1|M0)          r28      r25     null:0  0x0            0x0240E500           {$2} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     or (1|M0)                r32.0<1>:d    r77.7<0;1,0>:d    268441216:d              
        mul (8|M0)               acc1.0<1>:f   r80.0<1;1,0>:f    r13.0<1;1,0>:f   {Compacted,$15.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r8.0<1;0>:f       r84.0<1>:f      
        sync.nop                             null                             {Compacted,I@1}
(W)     send.slm (1|M0)          r34      r32     null:0  0x0            0x0240E500           {$5} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     or (1|M0)                r14.0<1>:d    r77.7<0;1,0>:d    268441344:d               {$0.src}
        mul (8|M0)               acc2.0<1>:f   r79.0<1;1,0>:f    r18.0<1;1,0>:f   {Compacted,$0.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r12.0<1;0>:f      r81.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r7.0<1;0>:f       r85.0<1>:f      
(W)     send.slm (1|M0)          r40      r14     null:0  0x0            0x0240E500           {A@1,$7} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     or (1|M0)                r44.0<1>:d    r77.7<0;1,0>:d    268441472:d              
        mul (8|M0)               acc3.0<1>:f   r95.0<1;1,0>:f    r24.0<1;1,0>:f   {Compacted,$1.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r17.0<1;0>:f      r99.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r11.0<1;0>:f      r82.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r6.0<1;0>:f       r86.0<1>:f      
        sync.nop                             null                             {Compacted,I@1}
(W)     send.slm (1|M0)          r46      r44     null:0  0x0            0x0240E500           {$8} // wr:1+0, rd:4; load.slm.d32x32t.a32
        mul (8|M0)               r45.0<1>:f    r92.0<1;1,0>:f    r31.0<1;1,0>:f   {Compacted,$2.dst}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r23.0<1;0>:f      r96.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r16.0<1;0>:f      r100.0<1>:f     
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r10.0<1;0>:f      r102.0<1>:f     
        add (8|M0)               acc0.0<1>:f   r74.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mul (8|M0)               r7.0<1>:f     r90.0<1;1,0>:f    r37.0<1;1,0>:f   {Compacted,$5.dst}
        mad (8|M0)               r6.0<1>:f     r45.0<1;0>:f      r30.0<1;0>:f      r93.0<1>:f       {Compacted,F@6}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r22.0<1;0>:f      r97.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r15.0<1;0>:f      r101.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mul (8|M0)               acc1.0<1>:f   r89.0<1;1,0>:f    r43.0<1;1,0>:f   {Compacted,$7.dst}
        mad (8|M0)               r10.0<1>:f    r7.0<1;0>:f       r36.0<1;0>:f      r91.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r9.0<1>:f     r6.0<1;0>:f       r29.0<1;0>:f      r94.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r8.0<1>:f     acc3.0<1;0>:f     r21.0<1;0>:f      r98.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc2.0<1;1,0>:f 
        mul (8|M0)               acc2.0<1>:f   r103.0<1;1,0>:f   r49.0<1;1,0>:f   {Compacted,$8.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r42.0<1;0>:f      r104.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   r10.0<1;0>:f      r35.0<1;0>:f      r105.0<1>:f      {Compacted,F@6}
        mad (8|M0)               r12.0<1>:f    r9.0<1;0>:f       r28.0<1;0>:f      r106.0<1>:f      {Compacted,F@6}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r8.0<1;1,0>:f    {Compacted,F@6}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r48.0<1;0>:f      r107.0<1>:f     
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r41.0<1;0>:f      r108.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r34.0<1;0>:f      r109.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r12.0<1;1,0>:f   {Compacted,F@5}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r47.0<1;0>:f      r111.0<1>:f     
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r40.0<1;0>:f      r112.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc3.0<1;1,0>:f 
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r46.0<1;0>:f      r110.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        add (8|M0)               r74.0<1>:f    acc0.0<1;1,0>:f   acc2.0<1;1,0>:f 
(~f0.1) goto (8|M0)                          L12624                  L12624                
L11008:
(W)     or (1|M0)                r2.0<1>:d     r77.7<0;1,0>:d    268441600:d              
(W)     or (1|M0)                r3.0<1>:d     r77.7<0;1,0>:d    268441728:d              
(W)     send.slm (1|M0)          r6       r2      null:0  0x0            0x0240E500           {A@2,$9} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     send.slm (1|M0)          r10      r3      null:0  0x0            0x0240E500           {A@1,$10} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     or (1|M0)                r14.0<1>:d    r77.7<0;1,0>:d    268441856:d              
(W)     or (1|M0)                r19.0<1>:d    r77.7<0;1,0>:d    268441984:d              
(W)     send.slm (1|M0)          r15      r14     null:0  0x0            0x0240E500           {A@2,$11} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     send.slm (1|M0)          r21      r19     null:0  0x0            0x0240E500           {A@1,$12} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     or (1|M0)                r25.0<1>:d    r77.7<0;1,0>:d    268442112:d              
        mul (8|M0)               acc0.0<1>:f   r83.0<1;1,0>:f    r9.0<1;1,0>:f    {Compacted,$9.dst}
        sync.nop                             null                             {Compacted,I@1}
(W)     send.slm (1|M0)          r28      r25     null:0  0x0            0x0240E500           {$13} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     or (1|M0)                r32.0<1>:d    r77.7<0;1,0>:d    268442240:d              
        mul (8|M0)               acc1.0<1>:f   r80.0<1;1,0>:f    r13.0<1;1,0>:f   {Compacted,$10.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r8.0<1;0>:f       r84.0<1>:f      
        sync.nop                             null                             {Compacted,I@1}
(W)     send.slm (1|M0)          r34      r32     null:0  0x0            0x0240E500           {$14} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     or (1|M0)                r14.0<1>:d    r77.7<0;1,0>:d    268442368:d               {$11.src}
        mul (8|M0)               acc2.0<1>:f   r79.0<1;1,0>:f    r18.0<1;1,0>:f   {Compacted,$11.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r12.0<1;0>:f      r81.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r7.0<1;0>:f       r85.0<1>:f      
(W)     send.slm (1|M0)          r40      r14     null:0  0x0            0x0240E500           {A@1,$15} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     or (1|M0)                r44.0<1>:d    r77.7<0;1,0>:d    268442496:d              
        mul (8|M0)               acc3.0<1>:f   r95.0<1;1,0>:f    r24.0<1;1,0>:f   {Compacted,$12.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r17.0<1;0>:f      r99.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r11.0<1;0>:f      r82.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r6.0<1;0>:f       r86.0<1>:f      
        sync.nop                             null                             {Compacted,I@1}
(W)     send.slm (1|M0)          r46      r44     null:0  0x0            0x0240E500           {$0} // wr:1+0, rd:4; load.slm.d32x32t.a32
        mul (8|M0)               r45.0<1>:f    r92.0<1;1,0>:f    r31.0<1;1,0>:f   {Compacted,$13.dst}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r23.0<1;0>:f      r96.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r16.0<1;0>:f      r100.0<1>:f     
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r10.0<1;0>:f      r102.0<1>:f     
        add (8|M0)               acc0.0<1>:f   r75.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mul (8|M0)               r7.0<1>:f     r90.0<1;1,0>:f    r37.0<1;1,0>:f   {Compacted,$14.dst}
        mad (8|M0)               r6.0<1>:f     r45.0<1;0>:f      r30.0<1;0>:f      r93.0<1>:f       {Compacted,F@6}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r22.0<1;0>:f      r97.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r15.0<1;0>:f      r101.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mul (8|M0)               acc1.0<1>:f   r89.0<1;1,0>:f    r43.0<1;1,0>:f   {Compacted,$15.dst}
        mad (8|M0)               r10.0<1>:f    r7.0<1;0>:f       r36.0<1;0>:f      r91.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r9.0<1>:f     r6.0<1;0>:f       r29.0<1;0>:f      r94.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r8.0<1>:f     acc3.0<1;0>:f     r21.0<1;0>:f      r98.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc2.0<1;1,0>:f 
        mul (8|M0)               acc2.0<1>:f   r103.0<1;1,0>:f   r49.0<1;1,0>:f   {Compacted,$0.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r42.0<1;0>:f      r104.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   r10.0<1;0>:f      r35.0<1;0>:f      r105.0<1>:f      {Compacted,F@6}
        mad (8|M0)               r12.0<1>:f    r9.0<1;0>:f       r28.0<1;0>:f      r106.0<1>:f      {Compacted,F@6}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r8.0<1;1,0>:f    {Compacted,F@6}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r48.0<1;0>:f      r107.0<1>:f     
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r41.0<1;0>:f      r108.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r34.0<1;0>:f      r109.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r12.0<1;1,0>:f   {Compacted,F@5}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r47.0<1;0>:f      r111.0<1>:f     
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r40.0<1;0>:f      r112.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc3.0<1;1,0>:f 
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r46.0<1;0>:f      r110.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        add (8|M0)               r75.0<1>:f    acc0.0<1;1,0>:f   acc2.0<1;1,0>:f 
(~f0.0) goto (8|M0)                          L12624                  L12624                
L11824:
(W)     or (1|M0)                r2.0<1>:d     r77.7<0;1,0>:d    268442624:d              
(W)     or (1|M0)                r3.0<1>:d     r77.7<0;1,0>:d    268442752:d              
(W)     send.slm (1|M0)          r6       r2      null:0  0x0            0x0240E500           {A@2,$1} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     send.slm (1|M0)          r10      r3      null:0  0x0            0x0240E500           {A@1,$2} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     or (1|M0)                r14.0<1>:d    r77.7<0;1,0>:d    268442880:d              
(W)     or (1|M0)                r19.0<1>:d    r77.7<0;1,0>:d    268443008:d              
(W)     send.slm (1|M0)          r15      r14     null:0  0x0            0x0240E500           {A@2,$5} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     send.slm (1|M0)          r21      r19     null:0  0x0            0x0240E500           {A@1,$7} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     or (1|M0)                r25.0<1>:d    r77.7<0;1,0>:d    268443136:d              
        mul (8|M0)               acc0.0<1>:f   r83.0<1;1,0>:f    r9.0<1;1,0>:f    {Compacted,$1.dst}
        sync.nop                             null                             {Compacted,I@1}
(W)     send.slm (1|M0)          r28      r25     null:0  0x0            0x0240E500           {$8} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     or (1|M0)                r32.0<1>:d    r77.7<0;1,0>:d    268443264:d              
        mul (8|M0)               acc1.0<1>:f   r80.0<1;1,0>:f    r13.0<1;1,0>:f   {Compacted,$2.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r8.0<1;0>:f       r84.0<1>:f      
        sync.nop                             null                             {Compacted,I@1}
(W)     send.slm (1|M0)          r34      r32     null:0  0x0            0x0240E500           {$9} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     or (1|M0)                r14.0<1>:d    r77.7<0;1,0>:d    268443392:d               {$5.src}
        mul (8|M0)               acc2.0<1>:f   r79.0<1;1,0>:f    r18.0<1;1,0>:f   {Compacted,$5.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r12.0<1;0>:f      r81.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r7.0<1;0>:f       r85.0<1>:f      
(W)     send.slm (1|M0)          r40      r14     null:0  0x0            0x0240E500           {A@1,$10} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     or (1|M0)                r44.0<1>:d    r77.7<0;1,0>:d    268443520:d              
        mul (8|M0)               acc3.0<1>:f   r95.0<1;1,0>:f    r24.0<1;1,0>:f   {Compacted,$7.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r17.0<1;0>:f      r99.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r11.0<1;0>:f      r82.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r6.0<1;0>:f       r86.0<1>:f      
        sync.nop                             null                             {Compacted,I@1}
(W)     send.slm (1|M0)          r46      r44     null:0  0x0            0x0240E500           {$11} // wr:1+0, rd:4; load.slm.d32x32t.a32
        mul (8|M0)               r45.0<1>:f    r92.0<1;1,0>:f    r31.0<1;1,0>:f   {Compacted,$8.dst}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r23.0<1;0>:f      r96.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r16.0<1;0>:f      r100.0<1>:f     
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r10.0<1;0>:f      r102.0<1>:f     
        add (8|M0)               acc0.0<1>:f   r76.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mul (8|M0)               r7.0<1>:f     r90.0<1;1,0>:f    r37.0<1;1,0>:f   {Compacted,$9.dst}
        mad (8|M0)               r6.0<1>:f     r45.0<1;0>:f      r30.0<1;0>:f      r93.0<1>:f       {Compacted,F@6}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r22.0<1;0>:f      r97.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r15.0<1;0>:f      r101.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mul (8|M0)               acc1.0<1>:f   r89.0<1;1,0>:f    r43.0<1;1,0>:f   {Compacted,$10.dst}
        mad (8|M0)               r10.0<1>:f    r7.0<1;0>:f       r36.0<1;0>:f      r91.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r9.0<1>:f     r6.0<1;0>:f       r29.0<1;0>:f      r94.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r8.0<1>:f     acc3.0<1;0>:f     r21.0<1;0>:f      r98.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc2.0<1;1,0>:f 
        mul (8|M0)               acc2.0<1>:f   r103.0<1;1,0>:f   r49.0<1;1,0>:f   {Compacted,$11.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r42.0<1;0>:f      r104.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   r10.0<1;0>:f      r35.0<1;0>:f      r105.0<1>:f      {Compacted,F@6}
        mad (8|M0)               r12.0<1>:f    r9.0<1;0>:f       r28.0<1;0>:f      r106.0<1>:f      {Compacted,F@6}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r8.0<1;1,0>:f    {Compacted,F@6}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r48.0<1;0>:f      r107.0<1>:f     
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r41.0<1;0>:f      r108.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r34.0<1;0>:f      r109.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r12.0<1;1,0>:f   {Compacted,F@5}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r47.0<1;0>:f      r111.0<1>:f     
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r40.0<1;0>:f      r112.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc3.0<1;1,0>:f 
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r46.0<1;0>:f      r110.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        add (8|M0)               r76.0<1>:f    acc0.0<1;1,0>:f   acc2.0<1;1,0>:f 
L12624:
        join (8|M0)                          L12712                                
L12640:
(W)     add (1|M0)               r2.0<1>:d     r87.0<0;1,0>:d    1:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r2.0<0;1,0>:ud    r87.6<0;1,0>:ud  {I@1}
(~f1.1) goto (8|M0)                          L12712                  L12712                
L12680:
(W)     mov (1|M0)               r87.4<2>:b    1:w                              
(W)     jmpi                                 L2216                                
L12712:
        join (8|M0)                          L12864                                
L12728:
(W)     send.slm (1|M0)          r2       r67     null:0  0x0            0x0210001F           {A@5,$12} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted}
(W)     mov (2|M0)               r3.10<1>:ub   r67.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$12.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$3} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     add (1|M0)               r87.7<1>:d    r87.7<0;1,0>:d    2:w              
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r87.7<0;1,0>:ud   r68.1<0;1,0>:ud  {I@1}
(f1.1)  goto.b (8|M0)                        L12864                  L976                
L12864:
        join (8|M0)                          L12880                                
L12880:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r88.2<0;1,0>:ud   r5.1<0;1,0>:ud  
(~f1.1) goto (8|M0)                          L15336                  L15336                
L12912:
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r68.2<0;1,0>:ud   r5.2<0;1,0>:ud  
(f0.1)  goto (8|M0)                          L13040                  L13040                
L12944:
(W)     add (1|M0)               r2.0<1>:d     r68.2<0;1,0>:d    -r5.2<0;1,0>:d  
(W)     shl (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     shr (1|M0)               r3.0<1>:ud    r2.0<0;1,0>:ud    30:w               {$3.src}
(W)     addc (1|M0)              r68.0<1>:ud   r2.1<0;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r4.0<1>:ud    r6.0<0;0>:ud      r3.0<0;0>:ud      r4.7<0>:ud       {I@1}
        goto (8|M0)                          L13040                  L13120                
L13040:
        join (8|M0)                          L13120                                
L13056:
(W)     shl (1|M0)               r2.0<1>:d     r68.2<0;1,0>:d    2:w               {Compacted}
(W)     shr (1|M0)               r2.1<1>:ud    r68.2<0;1,0>:ud   30:w              
(W)     addc (1|M0)              r68.0<1>:ud   r2.0<0;1,0>:ud    r4.4<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$3.src}
(W)     add3 (1|M0)              r4.0<1>:ud    r3.0<0;0>:ud      r2.1<0;0>:ud      r4.5<0>:ud       {I@1}
L13120:
        join (8|M0)                          L15336                                
L13136:
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r5.3<0;1,0>:d     0:w              
(f1.0)  goto (8|M0)                          L15336                  L15336                
L13168:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                              {$3.src}
        mov (8|M0)               r3.0<1>:f     r69.0<1;1,0>:f                   {Compacted,I@1}
        cmp (8|M0)    (eq)f1.1   null<1>:ud    r67.0<0;1,0>:ud   r67.0<0;1,0>:ud              
(W)     mov (4|M0)               r6.0<1>:ud    r3.4<1;1,0>:ud                   {F@1}
(W)     add (1|M0)               r2.0<1>:d     r5.1<0;1,0>:d     -r5.2<0;1,0>:d  
(W)     add (4|M0)               r7.0<1>:f     r3.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W&f0.1) sel (1|M0)              r77.4<1>:d    r5.2<0;1,0>:d     r2.0<0;1,0>:d    {I@1}
(W)     add (1|M0)               r5.4<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r5.5<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r6.0<1>:f     r5.4<0;1,0>:f     r5.5<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L13376                  L13376                
L13336:
(W)     mov (1|M0)               r2.0<2>:f     r68.0<0;1,0>:f                   {Compacted,I@2}
(W)     mov (1|M0)               r2.1<2>:d     r4.0<0;1,0>:d                   
(W)     send.ugm (1|M0)          null     r2      r6:1    0x0            0x02008584           {A@1,$13} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L13376:
        join (8|M0)                          L15336                                
L13392:
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r5.3<0;1,0>:d     1:w              
(f0.1)  goto (8|M0)                          L15336                  L15336                
L13424:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$13.src}
        mov (8|M0)               r2.0<1>:ud    r70.0<1;1,0>:ud                 
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r6.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r5.4<1>:f     r6.0<0;1,0>:f     r6.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r5.5<1>:f     r6.1<0;1,0>:f     r6.3<0;1,0>:f   
(W)     add (1|M0)               r10.0<1>:f    r5.4<0;1,0>:f     r5.5<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L13640                  L13640                
L13552:
(W)     shl (1|M0)               r2.0<1>:d     r77.4<0;1,0>:d    2:w               {Compacted}
(W)     shr (1|M0)               r2.1<1>:ud    r77.4<0;1,0>:ud   30:w              
(W)     addc (1|M0)              r3.0<1>:ud    r68.0<0;1,0>:ud   r2.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r8.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r8.1<2>:ud    r6.0<0;0>:ud      r4.0<0;0>:ud      r2.1<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r8      r10:1   0x0            0x02008584           {A@1,$14} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L13640:
        join (8|M0)                          L15336                                
L13656:
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r5.3<0;1,0>:ud    0x2:uw             
(~f0.0) goto (8|M0)                          L15336                  L15336                
L13688:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                             
        mov (8|M0)               r2.0<1>:ud    r71.0<1;1,0>:ud                 
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r6.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r5.4<1>:f     r6.0<0;1,0>:f     r6.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r5.5<1>:f     r6.1<0;1,0>:f     r6.3<0;1,0>:f   
        sync.nop                             null                             {Compacted,$14.src}
(W)     add (1|M0)               r10.0<1>:f    r5.4<0;1,0>:f     r5.5<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L13912                  L13912                
L13824:
(W)     shl (1|M0)               r2.0<1>:d     r77.4<0;1,0>:d    3:w               {Compacted}
(W)     shr (1|M0)               r2.1<1>:ud    r77.4<0;1,0>:ud   29:w              
(W)     addc (1|M0)              r3.0<1>:ud    r68.0<0;1,0>:ud   r2.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r8.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r8.1<2>:ud    r6.0<0;0>:ud      r4.0<0;0>:ud      r2.1<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r8      r10:1   0x0            0x02008584           {A@1,$15} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L13912:
        join (8|M0)                          L15336                                
L13928:
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r5.3<0;1,0>:d     3:w              
(f1.0)  goto (8|M0)                          L15336                  L15336                
L13960:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                             
        mov (8|M0)               r2.0<1>:ud    r72.0<1;1,0>:ud                 
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r6.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r5.4<1>:f     r6.0<0;1,0>:f     r6.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r5.5<1>:f     r6.1<0;1,0>:f     r6.3<0;1,0>:f   
        sync.nop                             null                             {Compacted,$15.src}
(W)     add (1|M0)               r10.0<1>:f    r5.4<0;1,0>:f     r5.5<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L14200                  L14200                
L14096:
(W)     mul (1|M0)               acc0.0<1>:ud  r77.4<0;1,0>:ud   0xC:uw             
(W)     mach (1|M0)              r3.0<1>:ud    r77.4<0;1,0>:ud   0xC:ud              {AccWrEn}
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r6.0<1>:ud    r68.0<0;1,0>:ud   r2.0<0;1,0>:ud   {AccWrEn,I@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r8.0<2>:f     r6.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r8.1<2>:ud    r7.0<0;0>:ud      r4.0<0;0>:ud      r3.0<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r8      r10:1   0x0            0x02008584           {A@1,$0} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L14200:
        join (8|M0)                          L15336                                
L14216:
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r5.3<0;1,0>:ud    0x4:uw             
(~f0.1) goto (8|M0)                          L15336                  L15336                
L14248:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                             
        mov (8|M0)               r2.0<1>:ud    r73.0<1;1,0>:ud                 
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r6.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r5.4<1>:f     r6.0<0;1,0>:f     r6.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r5.5<1>:f     r6.1<0;1,0>:f     r6.3<0;1,0>:f   
        sync.nop                             null                             {Compacted,$0.src}
(W)     add (1|M0)               r10.0<1>:f    r5.4<0;1,0>:f     r5.5<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L14472                  L14472                
L14384:
(W)     shl (1|M0)               r2.0<1>:d     r77.4<0;1,0>:d    4:w               {Compacted}
(W)     shr (1|M0)               r2.1<1>:ud    r77.4<0;1,0>:ud   28:w              
(W)     addc (1|M0)              r3.0<1>:ud    r68.0<0;1,0>:ud   r2.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r8.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r8.1<2>:ud    r6.0<0;0>:ud      r4.0<0;0>:ud      r2.1<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r8      r10:1   0x0            0x02008584           {A@1,$1} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L14472:
        join (8|M0)                          L15336                                
L14488:
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r5.3<0;1,0>:d     5:w              
(f0.0)  goto (8|M0)                          L15336                  L15336                
L14520:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                             
        mov (8|M0)               r2.0<1>:ud    r74.0<1;1,0>:ud                 
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r6.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r5.4<1>:f     r6.0<0;1,0>:f     r6.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r5.5<1>:f     r6.1<0;1,0>:f     r6.3<0;1,0>:f   
        sync.nop                             null                             {Compacted,$1.src}
(W)     add (1|M0)               r10.0<1>:f    r5.4<0;1,0>:f     r5.5<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L14760                  L14760                
L14656:
(W)     mul (1|M0)               acc0.0<1>:ud  r77.4<0;1,0>:ud   0x14:uw             
(W)     mach (1|M0)              r3.0<1>:ud    r77.4<0;1,0>:ud   0x14:ud              {AccWrEn}
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r6.0<1>:ud    r68.0<0;1,0>:ud   r2.0<0;1,0>:ud   {AccWrEn,I@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r8.0<2>:f     r6.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r8.1<2>:ud    r7.0<0;0>:ud      r4.0<0;0>:ud      r3.0<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r8      r10:1   0x0            0x02008584           {A@1,$2} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L14760:
        join (8|M0)                          L15336                                
L14776:
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r5.3<0;1,0>:ud    0x6:uw             
(~f1.0) goto (8|M0)                          L15336                  L15336                
L14808:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                             
        mov (8|M0)               r2.0<1>:ud    r75.0<1;1,0>:ud                 
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r6.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r5.4<1>:f     r6.0<0;1,0>:f     r6.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r5.5<1>:f     r6.1<0;1,0>:f     r6.3<0;1,0>:f   
        sync.nop                             null                             {Compacted,$2.src}
(W)     add (1|M0)               r10.0<1>:f    r5.4<0;1,0>:f     r5.5<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L15048                  L15048                
L14944:
(W)     mul (1|M0)               acc0.0<1>:ud  r77.4<0;1,0>:ud   0x18:uw             
(W)     mach (1|M0)              r3.0<1>:ud    r77.4<0;1,0>:ud   0x18:ud              {AccWrEn}
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r6.0<1>:ud    r68.0<0;1,0>:ud   r2.0<0;1,0>:ud   {AccWrEn,I@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r8.0<2>:f     r6.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r8.1<2>:ud    r7.0<0;0>:ud      r4.0<0;0>:ud      r3.0<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r8      r10:1   0x0            0x02008584           {A@1,$3} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L15048:
        join (8|M0)                          L15336                                
L15064:
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r5.3<0;1,0>:d     7:w              
(f0.1)  goto (8|M0)                          L15336                  L15336                
L15096:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                             
        mov (8|M0)               r2.0<1>:ud    r76.0<1;1,0>:ud                 
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r6.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r5.4<1>:f     r6.0<0;1,0>:f     r6.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r5.5<1>:f     r6.1<0;1,0>:f     r6.3<0;1,0>:f   
        sync.nop                             null                             {Compacted,$3.src}
(W)     add (1|M0)               r10.0<1>:f    r5.4<0;1,0>:f     r5.5<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L15336                  L15336                
L15232:
(W)     mul (1|M0)               acc0.0<1>:ud  r77.4<0;1,0>:ud   0x1C:uw             
(W)     mach (1|M0)              r3.0<1>:ud    r77.4<0;1,0>:ud   0x1C:ud              {AccWrEn}
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r6.0<1>:ud    r68.0<0;1,0>:ud   r2.0<0;1,0>:ud   {AccWrEn,I@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r8.0<2>:f     r6.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r8.1<2>:ud    r7.0<0;0>:ud      r4.0<0;0>:ud      r3.0<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r8      r10:1   0x0            0x02008584           {A@1,$5} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L15336:
        join (8|M0)                          L15352                                
L15352:
(W)     mov (8|M0)               r127.0<1>:f   r67.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L15376:
(W)     mov (16|M0)              null<1>:ud    0x77D88F99:ud                             
(W)     mov (16|M0)              null<1>:ud    0xAD369CCB:ud                             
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
