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
(W)     mov (8|M0)               r6.0<1>:ud    r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.allwr                           ($0,$1)                
(W)     add3 (1|M0)              r3.1<1>:d     r6.6<0;0>:d       r2.0<0;0>:uw      r4.1<0>:d        {A@1}
(W)     shl (1|M0)               r3.0<1>:d     r6.1<0;1,0>:d     7:w               {Compacted}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r3.1<0;1,0>:ud    r5.3<0;1,0>:ud   {I@2}
        add3 (8|M0)              r7.0<1>:d     r3.0<0;0>:d       r1.0<1;0>:uw      r4.0<0>:d        {I@2}
(f0.1)  cmp (8|M0)    (lt)f0.1   null<1>:ud    r7.0<1;1,0>:ud    r5.2<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L2320                  L2320                
L408:
(W)     shl (1|M0)               r3.2<1>:d     r3.1<0;1,0>:d     2:w              
(W)     shr (1|M0)               r3.3<1>:ud    r3.1<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r8.0<1>:ud    r3.2<0;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r10.0<2>:f    r8.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r10.1<2>:ud   r9.0<0;0>:ud      r3.3<0;0>:ud      r4.7<0>:ud       {I@1}
(W)     send.ugm (1|M0)          r11      r10     null:0  0x0            0x02108580           {A@1,$3} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r11.0<0;1,0>:d    0:w               {$3.dst}
(f0.0)  goto (8|M0)                          L2168                  L2168                
L536:
(W)     mov (2|M0)               r13.0<1>:ud   r4.4<1;1,0>:ud                  
        mul (8|M0)               r14.0<1>:d    r7.0<1;1,0>:d     3:w               {Compacted}
(W)     send.ugm (1|M0)          r12      r13     null:0  0x0            0x0210A780           {A@2,$4} // wr:1+0, rd:1; load.ugm.d64x3t.a64
        add (8|M0)               r16.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted,I@1}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r11.0<0;1,0>:d    -1:w              
        shl (8|M0)               r15.0<1>:d    r16.0<1;1,0>:d    2:w               {Compacted,I@2}
        shr (8|M0)               r16.0<1>:ud   r16.0<1;1,0>:ud   30:w              
(W)     mov (1|M0)               r3.4<1>:d     r12.2<0;1,0>:d                   {$4.dst}
(W)     mov (1|M0)               r3.5<1>:d     r12.3<0;1,0>:d                  
        addc (8|M0)              r17.0<1>:ud   r3.4<0;1,0>:ud    r15.0<1;1,0>:ud  {AccWrEn,Compacted,I@2}
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        add3 (8|M0)              r73.0<1>:ud   acc0.0<1;0>:ud    r3.5<0;0>:ud      r16.0<1>:ud      {I@3}
        mov (8|M0)               r19.1<2>:ud   r73.0<1;1,0>:ud                  {I@1}
        mov (8|M0)               r19.0<2>:d    r17.0<1;1,0>:d                  
        send.ugm (8|M0)          r21      r19     null:0  0x0            0x04100580           {A@1,$5} // wr:2+0, rd:1; load.ugm.d32.a64
(f1.0)  goto (8|M0)                          L2096                  L2096                
L760:
(W)     mov (1|M0)               r3.6<1>:d     r12.0<0;1,0>:d                  
(W)     mov (1|M0)               r3.7<1>:d     r12.1<0;1,0>:d                  
(W)     mov (1|M0)               r22.0<2>:d    r3.6<0;1,0>:d                    {I@2}
(W)     mov (1|M0)               r22.1<2>:d    r3.7<0;1,0>:d                    {I@2}
(W)     and (1|M0)               r4.3<1>:d     r11.0<0;1,0>:d    16383:w              
(W)     send.ugm (1|M0)          r23      r22     null:0  0x0            0x02108580           {A@2,$6} // wr:1+0, rd:1; load.ugm.d32x1t.a64
        sync.nop                             null                             {Compacted,$6.dst}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r4.3<0;1,0>:ud    r23.0<0;1,0>:ud  {I@1}
(~f1.1) goto (8|M0)                          L2096                  L2168                
L896:
        cmp (8|M0)    (eq)f1.0   null<1>:d     r21.0<1;1,0>:d    1:w               {$5.dst}
(f1.0)  goto (8|M0)                          L1912                  L1912                
L928:
        add (8|M0)               r24.0<1>:d    r14.0<1;1,0>:d    1:w               {Compacted}
(W)     mov (1|M0)               r76.0<1>:f    -qnan(0x3FFFFF):f                              
        shl (8|M0)               r25.0<1>:d    r24.0<1;1,0>:d    2:w               {Compacted,I@1}
        shr (8|M0)               r24.0<1>:ud   r24.0<1;1,0>:ud   30:w              
        addc (8|M0)              r26.0<1>:ud   r3.4<0;1,0>:ud    r25.0<1;1,0>:ud  {AccWrEn,Compacted,I@2}
        add3 (8|M0)              r27.0<1>:ud   acc0.0<1;0>:ud    r3.5<0;0>:ud      r24.0<1>:ud      {I@2}
        addc (8|M0)              r28.0<1>:ud   r26.0<1;1,0>:ud   0xFFFFFFFC:ud              {AccWrEn,I@2}
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        add3 (8|M0)              r75.0<1>:ud   acc0.0<1;0>:ud    r27.0<1;0>:ud     r76.0<0>:ud      {A@1}
        mov (8|M0)               r29.1<2>:ud   r75.0<1;1,0>:ud                  {I@1}
        mov (8|M0)               r29.0<2>:d    r28.0<1;1,0>:d                  
        send.ugm (8|M0)          r33      r29     null:0  0x0            0x04201580           {A@1,$7} // wr:2+0, rd:2; load.ugm.d32x2.a64
        cmp (8|M0)    (eq)f0.0   null<1>:d     r34.0<1;1,0>:d    0:w               {Compacted,$7.dst}
(~f0.0) cmp (8|M0)    (ne)f0.0   null<1>:d     r21.0<1;1,0>:d    0:w              
(f0.0)  goto (8|M0)                          L1912                  L2168                
L1136:
(W)     shr (1|M0)               r5.6<1>:ud    r11.0<0;1,0>:ud   16:w              
(W)     mov (1|M0)               r5.4<1>:f     r12.4<0;1,0>:f                  
(W)     mov (1|M0)               r5.5<1>:f     r12.5<0;1,0>:f                  
(W)     mov (1|M0)               r5.7<1>:d     0:w                              
        mov (8|M0)               r35.0<1>:d    r4.3<0;1,0>:d                   
        mov (8|M0)               r31.0<1>:d    r5.6<0;1,0>:d                    {I@3}
L1232:
        add (8|M0)               r36.0<1>:d    r33.0<1;1,0>:d    r5.7<0;1,0>:d    {Compacted,I@3}
        shl (8|M0)               r38.0<1>:d    r35.0<1;1,0>:d    8:w               {Compacted,I@3}
        addc (8|M0)              r37.0<1>:ud   r5.4<0;1,0>:ud    r36.0<1;1,0>:ud  {AccWrEn,Compacted,A@2}
        add (8|M0)               acc2.0<1>:d   r23.0<0;1,0>:d    r38.0<1;1,0>:d   {I@2}
        mov (8|M0)               r39.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M0)               r40.1<2>:ud   r39.0<1;1,0>:ud   r5.5<0;1,0>:ud   {A@1}
        mov (8|M0)               r40.0<2>:d    r37.0<1;1,0>:d                  
        send.ugm (8|M0)          r42      r40     null:0  0x0            0x04100980           {A@1,$8} // wr:2+0, rd:1; load.ugm.d8u32.a64
        mov (8|M0)               r44.0<1>:d    r42.0<4;1,0>:ub                  {$8.dst}
        add3 (8|M0)              r45.0<1>:d    acc2.0<1;0>:d     r44.0<1;0>:d      4:w               {I@1}
        shl (8|M0)               r43.0<1>:d    r45.0<1;1,0>:d    2:w               {Compacted,I@1}
        shr (8|M0)               r45.0<1>:ud   r45.0<1;1,0>:ud   30:w              
        addc (8|M0)              r46.0<1>:ud   r3.6<0;1,0>:ud    r43.0<1;1,0>:ud  {AccWrEn,Compacted,I@2}
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        add3 (8|M0)              r77.0<1>:ud   acc0.0<1;0>:ud    r3.7<0;0>:ud      r45.0<1>:ud      {I@3}
        mov (8|M0)               r48.1<2>:ud   r77.0<1;1,0>:ud                  {I@1}
        mov (8|M0)               r48.0<2>:d    r46.0<1;1,0>:d                  
        send.ugm (8|M0)          r50      r48     null:0  0x0            0x04100580           {A@1,$9} // wr:2+0, rd:1; load.ugm.d32.a64
        cmp (8|M0)    (eq)f0.1   null<1>:d     r50.0<1;1,0>:d    0:w               {$9.dst}
(f0.1)  goto (8|M0)                          L1864                  L2168                
L1504:
        shr (8|M0)               r51.0<1>:ud   r50.0<1;1,0>:ud   14:w              
        and (8|M0)               r52.0<1>:d    r51.0<1;1,0>:d    3:w               {Compacted,I@1}
        cmp (8|M0)    (eq)f0.0   null<1>:d     r52.0<1;1,0>:d    2:w               {Compacted,I@1}
(f0.0)  goto (8|M0)                          L1728                  L1728                
L1552:
        cmp (8|M0)    (eq)f1.1   r56.0<1>:d    r52.0<1;1,0>:d    0:w              
        shr (8|M0)               r53.0<1>:ud   r50.0<1;1,0>:ud   16:w              
        bfn.0xD8 (8|M0)          r54.0<1>:ud   r56.0<1;0>:ud     r53.0<1;0>:ud     r31.0<1>:ud      {I@1} // s0&s1|~s0&s2
        cmp (8|M0)    (le)f0.1   null<1>:ud    r54.0<1;1,0>:ud   r53.0<1;1,0>:ud  {I@1}
(~f0.1) cmp (8|M0)    (ne)f0.1   null<1>:d     r52.0<1;1,0>:d    3:w              
(~f0.1) goto (8|M0)                          L1728                  L2168                
L1648:
        cmp (8|M0)    (le)f1.1   null<1>:ud    r54.0<1;1,0>:ud   r53.0<1;1,0>:ud 
        cmp (8|M0)    (ne)f1.0   r58.0<1>:d    r52.0<1;1,0>:d    3:w              
(~f1.1) sel (8|M0)               r57.0<1>:d    r54.0<1;1,0>:d    0:w              
        bfn.0xD8 (8|M0)          r31.0<1>:ud   r58.0<1;0>:ud     r54.0<1;0>:ud     r57.0<1>:ud      {I@1} // s0&s1|~s0&s2
        goto (8|M0)                          L1728                  L1784                
L1728:
        join (8|M0)                          L1784                                
L1744:
        cmp (8|M0)    (eq)f1.0   null<1>:d     r31.0<1;1,0>:d    0:w               {I@3}
(f1.0)  goto (8|M0)                          L1784                  L2168                
L1776:
        add (8|M0)               r31.0<1>:d    r31.0<1;1,0>:d    -1:w               {Compacted}
L1784:
        join (8|M0)                          L1864                                
L1800:
(W)     add (1|M0)               r5.7<1>:d     r5.7<0;1,0>:d     1:w              
        and (8|M0)               r35.0<1>:d    r50.0<1;1,0>:d    16383:w              
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r5.7<0;1,0>:ud    r34.0<1;1,0>:ud  {I@2}
(f0.1)  goto.b (8|M0)                        L1864                  L1232                
L1864:
        join (8|M0)                          L1912                                
L1880:
        shl (8|M0)               r55.0<1>:d    r31.0<1;1,0>:d    16:w               {Compacted}
        or (8|M0)                r59.0<1>:d    r35.0<1;1,0>:d    r55.0<1;1,0>:d   {Compacted,I@1}
        goto (8|M0)                          L1912                  L2128                
L1912:
        join (8|M0)                          L2096                                
L1928:
(W)     shl (1|M0)               r8.1<1>:d     r4.3<0;1,0>:d     2:w              
(W)     addc (1|M0)              r60.0<1>:ud   r3.6<0;1,0>:ud    r8.1<0;1,0>:ud   {AccWrEn,I@1}
(W)     mov (1|M0)               r61.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r62.0<1>:ud   r60.0<0;1,0>:ud   0x10:ud              {AccWrEn,I@2}
(W)     add (1|M0)               r8.2<1>:ud    r61.0<0;1,0>:ud   r3.7<0;1,0>:ud   {I@2}
(W)     mov (1|M0)               r63.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r64.0<2>:f    r62.0<0;1,0>:f                   {Compacted,I@3}
(W)     add (1|M0)               r64.1<2>:ud   r63.0<0;1,0>:ud   r8.2<0;1,0>:ud   {I@1}
(W)     send.ugm (1|M0)          r65      r64     null:0  0x0            0x02108580           {A@1,$10} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     cmp (1|M0)    (ne)f0.0   r8.3<1>:d     r65.0<0;1,0>:d    0:w               {$10.dst}
        mov (8|M0)               r59.0<1>:d    r8.3<0;1,0>:d                    {I@1}
        goto (8|M0)                          L2096                  L2128                
L2096:
        join (8|M0)                          L2128                                
L2112:
        cmp (8|M0)    (eq)f1.1   r59.0<1>:d    r21.0<1;1,0>:d    1:w               {$5.dst}
L2128:
        join (8|M0)                          L2168                                
L2144:
        cmp (8|M0)    (eq)f0.0   null<1>:d     r59.0<1;1,0>:d    0:w               {Compacted,I@2}
(~f0.0) goto (8|M0)                          L2168                  L2320                
L2168:
        join (8|M0)                          L2320                                
L2184:
(W)     mul (1|M0)               acc0.0<1>:d   r3.1<0;1,0>:d     r5.4<0;1,0>:uw  
(W)     mach (1|M0)              r66.0<1>:d    r3.1<0;1,0>:d     r5.2<0;1,0>:d   
        mov (8|M0)               r72.0<1>:f    -inf:f                               {Compacted}
        add (8|M0)               r74.0<1>:d    r66.0<0;1,0>:d    r7.0<1;1,0>:d    {Compacted,I@1}
        shl (8|M0)               r67.0<1>:d    r74.0<1;1,0>:d    2:w               {Compacted,I@1}
        shr (8|M0)               r74.0<1>:ud   r74.0<1;1,0>:ud   30:w              
        addc (8|M0)              r68.0<1>:ud   r67.0<1;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               r69.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r70.1<2>:ud   r69.0<1;0>:ud     r74.0<1;0>:ud     r5.1<0>:ud       {I@1}
        mov (8|M0)               r70.0<2>:d    r68.0<1;1,0>:d                  
        send.ugm (8|M0)          null     r70     r72:1   0x0            0x04000584           {A@1,$11} // wr:2+1, rd:0; store.ugm.d32.a64
L2320:
        join (8|M0)                          L2336                                
L2336:
(W)     mov (8|M0)               r127.0<1>:f   r6.0<1;1,0>:f                    {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L2360:
(W)     mov (16|M0)              null<1>:ud    0x30883B38:ud                             
(W)     mov (16|M0)              null<1>:ud    0x24FF1501:ud                             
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
