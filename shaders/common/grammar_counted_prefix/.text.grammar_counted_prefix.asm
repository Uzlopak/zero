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
(W)     mov (8|M0)               r2.0<1>:ud    r0.0<1;1,0>:ud                   {$0.dst}
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$1.dst}
(W)     shl (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     3:w               {Compacted,A@1}
        mov (8|M0)               r6.0<1>:d     r1.0<1;1,0>:uw                  
(W)     shr (1|M0)               r3.1<1>:ud    r2.1<0;1,0>:ud    29:w              
        addc (8|M0)              r7.0<1>:ud    r3.0<0;1,0>:ud    r6.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        or (8|M0)     (eq)f1.1   null<1>:d     r7.0<1;1,0>:d     r4.0<0;1,0>:d    {I@1}
        add (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud  r3.1<0;1,0>:ud  
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:d     r8.0<1;1,0>:d     0:w               {I@1}
(~f1.1) goto (8|M0)                          L2960                  L2960                
L416:
(W)     addc (1|M0)              r9.0<1>:ud    r4.4<0;1,0>:ud    0x18:ud              {AccWrEn}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r5.3<0;1,0>:ud    0x1:uw              {$2.dst}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r12.0<2>:f    r9.0<0;1,0>:f                    {Compacted,I@3}
(W)     add (1|M0)               r12.1<2>:ud   r10.0<0;1,0>:ud   r4.5<0;1,0>:ud   {I@1}
(W)     mov (2|M0)               r13.0<1>:f    r5.0<1;1,0>:f                    {Compacted}
(W)     send.ugm (1|M0)          r14      r12     null:0  0x0            0x02108780           {A@1,$3} // wr:1+0, rd:1; load.ugm.d64x1t.a64
(W)     send.ugm (1|M0)          r11      r14     null:0  0x0            0x02108580           {$3} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mov (1|M0)               r3.2<1>:d     r11.0<0;1,0>:d                   {$3.dst}
(W)     mov (1|M0)               r15.0<1>:d    r3.2<0;1,0>:d                    {I@1}
(W)     send.ugm (1|M0)          null     r13     r15:1   0x0            0x02008584           {A@1,$4} // wr:1+1, rd:0; store.ugm.d32x1t.a64
(~f0.0) goto (8|M0)                          L2960                  L2960                
L584:
(W)     mov (1|M0)               r3.3<1>:d     r4.6<0;1,0>:d                   
(W)     mov (1|M0)               r3.4<1>:d     r4.7<0;1,0>:d                   
(W)     mov (1|M0)               r3.5<1>:d     r5.0<0;1,0>:d                   
(W)     mov (1|M0)               r3.6<1>:d     r5.1<0;1,0>:d                   
(W)     mov (1|M0)               r3.7<1>:d     1:w                              
(W)     mov (1|M0)               r4.3<1>:d     r3.2<0;1,0>:d                   
L680:
(W)     shl (1|M0)               r5.4<1>:d     r3.7<0;1,0>:d     2:w               {I@2}
(W)     shr (1|M0)               r5.5<1>:ud    r3.7<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r16.0<1>:ud   r5.4<0;1,0>:ud    r3.3<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r17.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r18.0<2>:f    r16.0<0;1,0>:f                   {Compacted,I@2}
(W)     add3 (1|M0)              r18.1<2>:ud   r17.0<0;0>:ud     r5.5<0;0>:ud      r3.4<0>:ud       {I@1}
(W)     send.ugm (1|M0)          r19      r18     null:0  0x0            0x02108580           {A@1,$7} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r19.0<0;1,0>:ud   r5.2<0;1,0>:ud   {$7.dst}
(W&f1.1) cmp (8|M0)   (ne)f1.1   null<1>:d     r4.3<0;1,0>:d     0:w              
(f1.1)  goto (8|M0)                          L856                  L856                
L824:
(W)     mov (1|M0)               r20.0<1>:d    0:w                               {$6.src}
        goto (8|M0)                          L856                  L2800                
L856:
        join (8|M0)                          L2800                                
L872:
(W)     mov (2|M0)               r22.0<1>:ud   r4.4<1;1,0>:ud                  
(W)     mul (1|M0)               r9.1<1>:d     r19.0<0;1,0>:d    3:w               {Compacted}
(W)     send.ugm (1|M0)          r21      r22     null:0  0x0            0x0210A780           {A@2,$8} // wr:1+0, rd:1; load.ugm.d64x3t.a64
(W)     add (1|M0)               r9.2<1>:d     r9.1<0;1,0>:d     2:w               {I@1}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r4.3<0;1,0>:d     -1:w              
(W)     shl (1|M0)               r9.3<1>:d     r9.2<0;1,0>:d     2:w               {I@2}
(W)     shr (1|M0)               r9.4<1>:ud    r9.2<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r5.6<1>:d     r21.2<0;1,0>:d                   {$8.dst}
(W)     mov (1|M0)               r5.7<1>:d     r21.3<0;1,0>:d                  
(W)     addc (1|M0)              r23.0<1>:ud   r5.6<0;1,0>:ud    r9.3<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r26.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$5.src}
(W)     mov (1|M0)               r24.0<2>:f    r23.0<0;1,0>:f                   {Compacted,I@2}
(W)     add3 (1|M0)              r24.1<2>:ud   r26.0<0;0>:ud     r5.7<0;0>:ud      r9.4<0>:ud       {I@1}
(W)     send.ugm (1|M0)          r25      r24     null:0  0x0            0x02108580           {A@1,$5} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(f0.0)  goto (8|M0)                          L2744                  L2744                
L1096:
(W)     mov (1|M0)               r9.5<1>:d     r21.0<0;1,0>:d                  
(W)     mov (1|M0)               r9.6<1>:d     r21.1<0;1,0>:d                  
(W)     mov (1|M0)               r28.0<2>:d    r9.5<0;1,0>:d                    {I@2}
(W)     mov (1|M0)               r28.1<2>:d    r9.6<0;1,0>:d                    {I@2}
(W)     and (1|M0)               r9.7<1>:d     r4.3<0;1,0>:d     16383:w              
(W)     send.ugm (1|M0)          r27      r28     null:0  0x0            0x02108580           {A@2,$9} // wr:1+0, rd:1; load.ugm.d32x1t.a64
        sync.nop                             null                             {Compacted,$9.dst}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r9.7<0;1,0>:ud    r27.0<0;1,0>:ud  {I@1}
(f1.1)  goto (8|M0)                          L1264                  L1264                
L1232:
(W)     mov (1|M0)               r20.0<1>:d    0:w                               {$6.src}
        goto (8|M0)                          L1264                  L2800                
L1264:
        join (8|M0)                          L2744                                
L1280:
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r25.0<0;1,0>:d    1:w               {$5.dst}
(f1.0)  goto (8|M0)                          L2552                  L2552                
L1312:
(W)     add (1|M0)               r10.1<1>:d    r9.1<0;1,0>:d     1:w               {Compacted}
(W)     mov (1|M0)               r53.0<1>:f    -qnan(0x3FFFFF):f                              
(W)     shl (1|M0)               r10.2<1>:d    r10.1<0;1,0>:d    2:w               {I@1}
(W)     shr (1|M0)               r12.2<1>:ud   r10.1<0;1,0>:ud   30:w              
(W)     addc (1|M0)              r29.0<1>:ud   r5.6<0;1,0>:ud    r10.2<0;1,0>:ud  {AccWrEn,I@2}
(W)     mov (1|M0)               r30.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r31.0<1>:ud   r29.0<0;1,0>:ud   0xFFFFFFFC:ud              {AccWrEn,I@2}
(W)     add3 (1|M0)              r10.3<1>:ud   r30.0<0;0>:ud     r5.7<0;0>:ud      r12.2<0>:ud      {I@2}
(W)     mov (1|M0)               r32.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r34.0<2>:f    r31.0<0;1,0>:f                   {Compacted,I@3}
(W)     add3 (1|M0)              r51.0<1>:ud   r32.0<0;0>:ud     r10.3<0;0>:ud     r53.0<0>:ud      {A@1}
(W)     mov (1|M0)               r34.1<2>:ud   r51.0<0;1,0>:ud                  {I@1}
(W)     send.ugm (1|M0)          r33      r34     null:0  0x0            0x02109580           {A@1,$10} // wr:1+0, rd:1; load.ugm.d32x2t.a64
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r33.1<0;1,0>:d    0:w               {$10.dst}
(W&~f1.0) cmp (8|M0)  (ne)f1.0   null<1>:d     r25.0<0;1,0>:d    0:w              
(~f1.0) goto (8|M0)                          L1568                  L1568                
L1536:
(W)     mov (1|M0)               r20.0<1>:d    0:w                               {$6.src}
        goto (8|M0)                          L1568                  L2800                
L1568:
        join (8|M0)                          L2552                                
L1584:
(W)     mov (1|M0)               r10.4<1>:f    r21.4<0;1,0>:f                  
(W)     mov (1|M0)               r10.5<1>:f    r21.5<0;1,0>:f                  
(W)     shr (1|M0)               r10.6<1>:ud   r4.3<0;1,0>:ud    16:w              
(W)     mov (1|M0)               r10.7<1>:d    0:w                              
L1648:
(W)     add (1|M0)               r11.3<1>:d    r33.0<0;1,0>:d    r10.7<0;1,0>:d   {I@1}
(W)     shl (1|M0)               r11.1<1>:d    r9.7<0;1,0>:d     8:w              
(W)     addc (1|M0)              r35.0<1>:ud   r10.4<0;1,0>:ud   r11.3<0;1,0>:ud  {AccWrEn,A@2}
(W)     add (1|M0)               r11.2<1>:d    r27.0<0;1,0>:d    r11.1<0;1,0>:d   {I@2}
(W)     mov (1|M0)               r36.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r38.0<2>:f    r35.0<0;1,0>:f                   {Compacted,I@3}
(W)     add (1|M0)               r38.1<2>:ud   r36.0<0;1,0>:ud   r10.5<0;1,0>:ud  {A@1}
(W)     send.ugm (1|M0)          r40      r38     null:0  0x0            0x04100980           {A@1,$11} // wr:2+0, rd:1; load.ugm.d8u32.a64
(W)     mov (1|M0)               r12.3<1>:d    r40.0<0;1,0>:ub                  {$11.dst}
(W)     add3 (1|M0)              r11.4<1>:d    r11.2<0;0>:d      r12.3<0;0>:d      4:w               {I@1}
(W)     shl (1|M0)               r11.5<1>:d    r11.4<0;1,0>:d    2:w               {I@1}
(W)     shr (1|M0)               r12.4<1>:ud   r11.4<0;1,0>:ud   30:w              
(W)     addc (1|M0)              r37.0<1>:ud   r9.5<0;1,0>:ud    r11.5<0;1,0>:ud  {AccWrEn,I@2}
(W)     mov (1|M0)               r39.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r42.0<2>:f    r37.0<0;1,0>:f                   {Compacted,I@2}
(W)     add3 (1|M0)              r42.1<2>:ud   r39.0<0;0>:ud     r9.6<0;0>:ud      r12.4<0>:ud      {I@1}
(W)     send.ugm (1|M0)          r41      r42     null:0  0x0            0x02108580           {A@1,$12} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r41.0<0;1,0>:d    0:w               {$12.dst}
(f0.1)  goto (8|M0)                          L2384                  L2416                
L1920:
(W)     shr (1|M0)               r11.6<1>:ud   r41.0<0;1,0>:ud   14:w              
(W)     shr (1|M0)               r12.5<1>:ud   r41.0<0;1,0>:ud   16:w              
(W)     and (1|M0)               r11.7<1>:d    r11.6<0;1,0>:d    3:w               {I@2}
(W)     cmp (1|M0)    (eq)f0.1   r12.7<1>:d    r11.7<0;1,0>:d    0:w               {I@1}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r11.7<0;1,0>:d    3:w              
(W)     bfn.0xD8 (1|M0)          r12.6<1>:ud   r12.7<0;0>:ud     r12.5<0;0>:ud     r10.6<0>:ud      {I@2} // s0&s1|~s0&s2
(f0.0)  goto (8|M0)                          L2240                  L2240                
L2032:
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r11.7<0;1,0>:d    2:w              
(f1.1)  goto (8|M0)                          L2104                  L2104                
L2064:
        sync.nop                             null                             {Compacted,$4.src}
(W)     mov (1|M0)               r13.2<1>:d    r12.6<0;1,0>:d                   {I@4}
        goto (8|M0)                          L2104                  L2192                
L2104:
        join (8|M0)                          L2192                                
L2120:
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r10.6<0;1,0>:d    0:w              
(f1.0)  goto (8|M0)                          L2192                  L2416                
L2152:
(W)     add (1|M0)               r10.6<1>:d    r10.6<0;1,0>:d    -1:w              
        sync.nop                             null                             {Compacted,$4.src}
(W)     mov (1|M0)               r13.2<1>:d    r10.6<0;1,0>:d                   {I@1}
L2192:
        join (8|M0)                          L2240                                
L2208:
(W)     mov (1|M0)               r10.6<1>:d    r13.2<0;1,0>:d                   {I@2}
        goto (8|M0)                          L2240                  L2304                
L2240:
        join (8|M0)                          L2304                                
L2256:
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r12.6<0;1,0>:ud   r12.5<0;1,0>:ud 
(f0.0)  goto (8|M0)                          L2304                  L2416                
L2288:
(W&f0.0) sel (1|M0)              r10.6<1>:d    r12.6<0;1,0>:d    0:w              
L2304:
        join (8|M0)                          L2384                                
L2320:
(W)     add (1|M0)               r10.7<1>:d    r10.7<0;1,0>:d    1:w              
(W)     and (1|M0)               r9.7<1>:d     r41.0<0;1,0>:d    16383:w              
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r10.7<0;1,0>:ud   r33.1<0;1,0>:ud  {I@2}
(f0.1)  goto.b (8|M0)                        L2384                  L1648                
L2384:
        join (8|M0)                          L2416                                
L2400:
        goto (8|M0)                          L2416                  L2464                
L2416:
        join (8|M0)                          L2464                                
L2432:
(W)     mov (1|M0)               r20.0<1>:d    0:w                               {$6.src}
        goto (8|M0)                          L2464                  L2800                
L2464:
        join (8|M0)                          L2552                                
L2480:
(W)     shl (1|M0)               r13.3<1>:d    r10.6<0;1,0>:d    16:w               {$4.src}
(W)     or (1|M0)                r3.2<1>:d     r9.7<0;1,0>:d     r13.3<0;1,0>:d   {I@1}
        sync.nop                             null                             {Compacted,$6.src}
(W)     mov (1|M0)               r20.0<1>:d    r3.2<0;1,0>:d                    {I@1}
        goto (8|M0)                          L2552                  L2800                
L2552:
        join (8|M0)                          L2744                                
L2568:
(W)     shl (1|M0)               r13.4<1>:d    r9.7<0;1,0>:d     2:w               {$4.src}
(W)     addc (1|M0)              r43.0<1>:ud   r9.5<0;1,0>:ud    r13.4<0;1,0>:ud  {AccWrEn,I@1}
(W)     mov (1|M0)               r44.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r45.0<1>:ud   r43.0<0;1,0>:ud   0x10:ud              {AccWrEn,I@2}
(W)     add (1|M0)               r13.5<1>:ud   r44.0<0;1,0>:ud   r9.6<0;1,0>:ud   {I@2}
(W)     mov (1|M0)               r46.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r48.0<2>:f    r45.0<0;1,0>:f                   {Compacted,I@3}
(W)     add (1|M0)               r48.1<2>:ud   r46.0<0;1,0>:ud   r13.5<0;1,0>:ud  {I@1}
(W)     send.ugm (1|M0)          r47      r48     null:0  0x0            0x02108580           {A@1,$13} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     cmp (1|M0)    (ne)f1.0   r3.2<1>:d     r47.0<0;1,0>:d    0:w               {$13.dst}
        sync.nop                             null                             {Compacted,$6.src}
(W)     mov (1|M0)               r20.0<1>:d    r3.2<0;1,0>:d                    {I@1}
        goto (8|M0)                          L2744                  L2800                
L2744:
        join (8|M0)                          L2800                                
L2760:
(W)     cmp (1|M0)    (eq)f0.1   r3.2<1>:d     r25.0<0;1,0>:d    1:w               {$5.dst}
        sync.nop                             null                             {Compacted,$6.src}
(W)     mov (1|M0)               r20.0<1>:d    r3.2<0;1,0>:d                    {I@1}
L2800:
        join (8|M0)                          L2960                                
L2816:
(W)     addc (1|M0)              r49.0<1>:ud   r5.4<0;1,0>:ud    r3.5<0;1,0>:ud   {AccWrEn}
(W)     add (1|M0)               r3.7<1>:d     r3.7<0;1,0>:d     1:w              
(W)     mov (1|M0)               r52.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r3.7<0;1,0>:ud    r5.3<0;1,0>:ud   {I@2}
(W)     mov (1|M0)               r50.0<2>:f    r49.0<0;1,0>:f                   {Compacted,$6.src}
(W)     add3 (1|M0)              r50.1<2>:ud   r52.0<0;0>:ud     r5.5<0;0>:ud      r3.6<0>:ud       {I@2}
(W)     send.ugm (1|M0)          null     r50     r20:1   0x0            0x02008584           {A@1,$6} // wr:1+1, rd:0; store.ugm.d32x1t.a64
(~f0.0) goto (8|M0)                          L2960                  L2960                
L2928:
(W)     mov (1|M0)               r4.3<1>:d     r20.0<0;1,0>:d                  
(W)     jmpi                                 L680                                
L2960:
        join (8|M0)                          L2976                                
L2976:
(W)     mov (8|M0)               r127.0<1>:f   r2.0<1;1,0>:f                    {Compacted,$2.src}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L3000:
(W)     mov (16|M0)              null<1>:ud    0xB70D2245:ud                             
(W)     mov (16|M0)              null<1>:ud    0xB381107D:ud                             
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
