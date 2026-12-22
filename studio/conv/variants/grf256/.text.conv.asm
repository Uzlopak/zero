// conv, grf256: the compiler output of the same conv.cl with -cl-intel-256-GRF-per-thread (no hand edits).
L0:
(W)     mov (8|M0)               r255.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r255.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     and (1|M0)               r255.0<1>:uw  r0.4<0;1,0>:uw    0xFF:uw             
(W)     add (1|M0)               r255.2<1>:ud  r255.2<0;1,0>:ud  0x20:ud              {I@2}
(W)     add (1|M0)               r255.2<1>:ud  r255.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     mad (1|M0)               r255.2<1>:ud  r255.2<0;0>:ud    r255.0<0;0>:uw    0x60:uw              {I@1}
(W)     mov (8|M0)               r4.0<1>:ud    r1.0<1;1,0>:ud                  
(W)     send.dc0 (8|M0)          r1       r255    null:0  0x0            0x022843FD           {A@1,$0} // wr:1h+0, rd:2; oword aligned block read x4
(W)     add (1|M0)               r255.2<1>:ud  r255.2<0;1,0>:ud  0x40:uw              {$0.src}
(W)     send.dc0 (8|M0)          r3       r255    null:0  0x0            0x021842FD           {A@1,$1} // wr:1h+0, rd:1; oword aligned block read x2
        nop                    
        nop                    
(W)     mov (8|M0)               r255.0<1>:ud  0x0:ud                              {$1.src}
(W)     and (1|M0)               r255.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r255.2<1>:ud  r255.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r5       r255    null:0  0x0            0x021842FD           {A@1,$2} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r2.0<1>:ud    r0.0<1;1,0>:ud                   {$0.dst}
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$1.dst}
(W)     mov (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d                    {A@1}
(W)     addc (1|M0)              r8.0<1>:ud    r5.0<0;1,0>:ud    0x4:ud              {AccWrEn,$2.dst}
(W)     shl (1|M0)               r3.1<1>:d     r3.0<0;1,0>:d     7:w               {Compacted,I@2}
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r10.0<2>:f    r8.0<0;1,0>:f                    {Compacted,I@3}
        add (16|M0)              r6.0<1>:d     r3.1<0;1,0>:d     r1.0<1;1,0>:uw   {I@2}
(W)     add (1|M0)               r10.1<2>:ud   r9.0<0;1,0>:ud    r5.1<0;1,0>:ud   {I@2}
        mul (16|M0)              r14.0<1>:d    r6.0<1;1,0>:d     3:w               {Compacted,I@2}
(W)     send.ugm (1|M0)          r11      r10     null:0  0x0            0x02109580           {A@1,$3} // wr:1+0, rd:1; load.ugm.d32x2t.a64
        shl (16|M0)              r42.0<1>:d    r6.0<1;1,0>:d     2:w               {Compacted}
        shl (16|M0)              r12.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted,I@2}
        shr (16|M0)              r14.0<1>:ud   r14.0<1;1,0>:ud   30:w              
        shl (16|M0)              r36.0<1>:d    r42.0<1;1,0>:d    2:w               {Compacted,I@3}
        addc (8|M0)              r16.0<1>:ud   r12.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn,Compacted,I@3}
        shr (16|M0)              r42.0<1>:ud   r42.0<1;1,0>:ud   30:w              
        shl (16|M0)              r44.0<1>:d    r6.0<1;1,0>:d     2:w               {Compacted}
        mov (8|M0)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r17.0<1>:ud   r13.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn}
        shr (16|M0)              r46.0<1>:ud   r6.0<1;1,0>:ud    30:w              
        add3 (8|M0)              r20.1<2>:ud   r18.0<1;0>:ud     r14.0<1;0>:ud     r4.7<0>:ud       {I@3}
        mov (8|M8)               r19.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r20.0<2>:d    r16.0<1;1,0>:d                  
        addc (8|M0)              r38.0<1>:ud   r36.0<1;1,0>:ud   r4.2<0;1,0>:ud   {AccWrEn,Compacted}
        add3 (8|M8)              r22.1<2>:ud   r19.0<1;0>:ud     r15.0<1;0>:ud     r4.7<0>:ud       {I@3}
        mov (8|M8)               r22.0<2>:d    r17.0<1;1,0>:d                  
        add3 (8|M0)              r40.0<1>:ud   acc0.0<1;0>:ud    r42.0<1;0>:ud     r4.3<0>:ud      
        addc (8|M8)              r39.0<1>:ud   r37.0<1;1,0>:ud   r4.2<0;1,0>:ud   {AccWrEn}
        send.ugm (16|M0)         r24      r20     null:0  0x0            0x08602580           {A@3,$4} // wr:4+0, rd:6; load.ugm.d32x3.a64
        add3 (8|M8)              r41.0<1>:ud   acc0.0<1;0>:ud    r43.0<1;0>:ud     r4.3<0>:ud      
        addc (8|M0)              r48.0<1>:ud   r44.0<1;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn,Compacted}
        add3 (8|M0)              r50.0<1>:ud   acc0.0<1;0>:ud    r46.0<1;0>:ud     r4.1<0>:ud      
        addc (8|M8)              r49.0<1>:ud   r45.0<1;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn}
        add3 (8|M8)              r51.0<1>:ud   acc0.0<1;0>:ud    r47.0<1;0>:ud     r4.1<0>:ud      
        addc (8|M0)              r52.0<1>:ud   r44.0<1;1,0>:ud   r4.4<0;1,0>:ud   {AccWrEn,Compacted}
        add3 (8|M0)              r54.0<1>:ud   acc0.0<1;0>:ud    r46.0<1;0>:ud     r4.5<0>:ud      
        addc (8|M8)              r53.0<1>:ud   r45.0<1;1,0>:ud   r4.4<0;1,0>:ud   {AccWrEn}
        add3 (8|M8)              r55.0<1>:ud   acc0.0<1;0>:ud    r47.0<1;0>:ud     r4.5<0>:ud      
(W)     cmp (16|M0)   (eq)f0.0   null<1>:d     r11.0<0;1,0>:d    0:w               {Compacted,$3.dst}
        mov (16|M0)              r30.0<1>:f    r24.0<1;1,0>:f                   {Compacted,$4.dst}
        mov (16|M0)              r32.0<1>:f    r26.0<1;1,0>:f                   {Compacted}
        mov (16|M0)              r34.0<1>:f    r28.0<1;1,0>:f                   {Compacted}
(~f0.0) goto (16|M0)                         L872                  L872                
L832:
        mov (16|M0)              r56.0<1>:ud   r32.0<1;1,0>:ud                  {F@2}
        mov (16|M0)              r58.0<1>:f    r34.0<1;1,0>:f                   {Compacted,F@1}
        goto (16|M0)                         L872                  L2464                
L872:
        join (16|M0)                         L2464                                
L888:
        mov (8|M0)               r60.0<2>:d    r38.0<1;1,0>:d                  
        mov (8|M8)               r62.0<2>:d    r39.0<1;1,0>:d                  
        mov (8|M0)               r60.1<2>:d    r40.0<1;1,0>:d                  
        mov (8|M8)               r62.1<2>:d    r41.0<1;1,0>:d                  
(W)     shl (1|M0)               r3.2<1>:d     r5.2<0;1,0>:d     7:w              
        mov (16|M0)              r66.0<1>:f    r30.0<1;1,0>:f                   {Compacted}
(W)     cmp (16|M0)   (lt)f1.1   null<1>:d     r3.0<0;1,0>:ud    r5.3<0;1,0>:ud  
        send.ugm (16|M0)         r68      r60     null:0  0x0            0x08803580           {A@3,$5} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mov (16|M0)              r78.0<1>:f    r32.0<1;1,0>:f                   {Compacted}
        mov (16|M0)              r30.0<1>:f    r34.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r3.3<1>:d     r2.8<0;1,0>:ub    2:w              
(W)     mov (1|M0)               r3.5<1>:d     0:w                              
(W)     shl (1|M0)               r3.4<1>:d     r3.2<0;1,0>:d     2:w               {I@4}
(W)     shr (1|M0)               r5.5<1>:ud    r3.2<0;1,0>:ud    30:w              
L1088:
        mov (8|M0)               r80.0<2>:d    r48.0<1;1,0>:d                  
        mov (8|M8)               r82.0<2>:d    r49.0<1;1,0>:d                  
        mov (8|M0)               r80.1<2>:d    r50.0<1;1,0>:d                  
        mov (8|M8)               r82.1<2>:d    r51.0<1;1,0>:d                  
        mov (8|M0)               r84.0<2>:d    r52.0<1;1,0>:d                   {$8.src}
        mov (8|M8)               r86.0<2>:d    r53.0<1;1,0>:d                  
        mov (8|M0)               r84.1<2>:d    r54.0<1;1,0>:d                  
        mov (8|M8)               r86.1<2>:d    r55.0<1;1,0>:d                  
        send.ugm (16|M0)         r64      r80     null:0  0x0            0x08200580           {A@5,$9} // wr:4+0, rd:2; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$9.dst}
        mul (16|M0)              acc0.0<1>:f   r64.0<1;1,0>:f    r74.0<1;1,0>:f   {Compacted,$5.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r72.0<1;0>:f      r30.0<1>:f       {F@2}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r70.0<1;0>:f      r78.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r68.0<1;0>:f      r66.0<1>:f      
        mul (16|M0)              r94.0<1>:f    acc0.0<1;1,0>:f   -1.442695e+00:f              
        math.exp (16|M0)         r96.0<1>:f    r94.0<1;1,0>:f                   {@1,$10}
        add (16|M0)              r96.0<1>:f    r96.0<1;1,0>:f    1.0:f               {Compacted,$10.dst}
        math.inv (16|M0)         r96.0<1>:f    r96.0<1;1,0>:f                   {@1,$11}
        mul (16|M0)              r98.0<1>:f    acc0.0<1;1,0>:f   r96.0<1;1,0>:f   {Compacted,$11.dst}
(~f1.1) goto (16|M0)                         L2112                  L2112                
L1376:
(W)     mov (8|M0)               r102.0<1>:w   0x76543210:v                              
        mul (16|M0)              r100.0<1>:f   r98.0<1;1,0>:f    r98.0<1;1,0>:f   {Compacted,F@1}
(W)     shl (1|M0)               r3.6<1>:d     r3.5<0;1,0>:d     5:w              
(W)     add (8|M0)               r102.8<1>:w   r102.0<1;1,0>:w   8:w               {I@2}
(W)     mov (4|M0)               r123.0<1>:f   r100.0<1;1,0>:f                  {F@1}
(W)     mov (4|M0)               r11.4<1>:f    r100.4<1;1,0>:f                 
(W)     mov (4|M0)               r124.0<1>:f   r101.0<1;1,0>:f                 
(W)     mov (4|M0)               r103.4<1>:ud  r101.4<1;1,0>:ud                 {$6.src}
        cmp (16|M0)   (eq)f0.1   null<1>:w     r102.0<1;1,0>:w   0:w               {I@2}
(W)     and (1|M0)               r3.7<1>:d     r3.6<0;1,0>:d     32:w              
(~f0.1) goto (16|M0)                         L1816                  L1816                
L1544:
(W)     add (1|M0)               r5.6<1>:f     r123.0<0;1,0>:f   r123.1<0;1,0>:f  {F@3}
(W)     add (1|M0)               r5.7<1>:f     r123.2<0;1,0>:f   r123.3<0;1,0>:f 
(W)     add (1|M0)               r8.2<1>:f     r11.4<0;1,0>:f    r11.5<0;1,0>:f   {F@4}
(W)     add (1|M0)               r8.3<1>:f     r11.6<0;1,0>:f    r11.7<0;1,0>:f  
(W)     add (1|M0)               r8.6<1>:f     r124.0<0;1,0>:f   r124.1<0;1,0>:f  {F@5}
(W)     add (1|M0)               r8.7<1>:f     r124.2<0;1,0>:f   r124.3<0;1,0>:f 
(W)     add (1|M0)               r9.2<1>:f     r103.4<0;1,0>:f   r103.5<0;1,0>:f  {I@4}
(W)     add (1|M0)               r9.3<1>:f     r103.6<0;1,0>:f   r103.7<0;1,0>:f 
(W)     add (1|M0)               r8.1<1>:f     r5.6<0;1,0>:f     r5.7<0;1,0>:f    {F@7}
(W)     add (1|M0)               r8.4<1>:f     r8.2<0;1,0>:f     r8.3<0;1,0>:f    {F@6}
(W)     add (1|M0)               r9.1<1>:f     r8.6<0;1,0>:f     r8.7<0;1,0>:f    {F@5}
(W)     add (1|M0)               r104.0<1>:d   r3.7<0;1,0>:d     r3.3<0;1,0>:d    {I@2}
(W)     add (1|M0)               r9.4<1>:f     r9.2<0;1,0>:f     r9.3<0;1,0>:f    {F@4}
(W)     add (1|M0)               r8.5<1>:f     r8.1<0;1,0>:f     r8.4<0;1,0>:f    {F@3}
(W)     add (1|M0)               r9.5<1>:f     r9.1<0;1,0>:f     r9.4<0;1,0>:f    {F@2}
(W)     add (1|M0)               r103.0<1>:f   r8.5<0;1,0>:f     r9.5<0;1,0>:f    {F@1}
(W)     send.slm (1|M0)          null     r104    r103:1  0x0            0x02008504           {A@1,$6} // wr:1+1, rd:0; store.slm.d32x1t.a32
L1816:
        join (16|M0)                         L2112                                
L1832:
(W)     send.slm (1|M0)          r105     r2      null:0  0x0            0x0210001F           {$12} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r106.2<1>:ud  0x0:ud                              {$7.src}
(W)     mov (2|M0)               r106.10<1>:ub  r2.11<0;1,0>:ub                
(W)     mov (8|M0)               null<1>:ud    r105.0<1;1,0>:ud                 {$12.dst}
(W)     send.gtwy (1|M0)         null     r106    null:0  0x0            0x02000004           {A@2,$7} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     mov (1|M0)               r108.0<1>:ud  r3.7<0;1,0>:ud                  
(W)     send.slm (1|M0)          r107     r108    null:0  0x0            0x0210C500           {A@1,$13} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     add (1|M0)               r9.6<1>:f     r11.1<0;1,0>:f    r107.0<0;1,0>:f  {$13.dst}
(W)     add (1|M0)               r9.7<1>:f     r9.6<0;1,0>:f     r107.1<0;1,0>:f  {F@1}
(W)     add (1|M0)               r10.2<1>:f    r9.7<0;1,0>:f     r107.2<0;1,0>:f  {F@1}
(W)     add (1|M0)               r10.3<1>:f    r10.2<0;1,0>:f    r107.3<0;1,0>:f  {F@1}
(W)     add (1|M0)               r10.4<1>:f    r10.3<0;1,0>:f    r107.4<0;1,0>:f  {F@1}
(W)     add (1|M0)               r10.5<1>:f    r10.4<0;1,0>:f    r107.5<0;1,0>:f  {F@1}
(W)     add (1|M0)               r10.6<1>:f    r10.5<0;1,0>:f    r107.6<0;1,0>:f  {F@1}
(W)     add (1|M0)               r10.7<1>:f    r10.6<0;1,0>:f    r107.7<0;1,0>:f  {F@1}
(W)     math.rsqt (1|M0)         r11.2<1>:f    r10.7<0;1,0>:f                   {@1,$14}
        mul (16|M0)              r98.0<1>:f    r98.0<1;1,0>:f    r11.2<0;1,0>:f   {Compacted,$14.dst}
L2112:
        join (16|M0)                         L2408                                
L2128:
        addc (8|M0)              r109.0<1>:ud  r48.0<1;1,0>:ud   r3.4<0;1,0>:ud   {AccWrEn,Compacted}
(W)     add (1|M0)               r3.5<1>:d     r3.5<0;1,0>:d     1:w              
        sync.nop                             null                             {Compacted,F@1}
        send.ugm (16|M0)         null     r84     r98:2   0x0            0x08000584           {$8} // wr:4+2, rd:0; store.ugm.d32.a64
        mov (16|M0)              r113.0<1>:f   r78.0<1;1,0>:f                   {Compacted}
        add3 (8|M0)              r50.0<1>:ud   acc0.0<1;0>:ud    r50.0<1;0>:ud     r5.5<0>:ud      
        addc (8|M8)              r110.0<1>:ud  r49.0<1;1,0>:ud   r3.4<0;1,0>:ud   {AccWrEn}
(W)     cmp (16|M0)   (lt)f1.0   null<1>:d     r3.5<0;1,0>:ud    r11.0<0;1,0>:ud  {I@3}
        mov (16|M0)              r115.0<1>:f   r64.0<1;1,0>:f                   {Compacted}
        add3 (8|M8)              r51.0<1>:ud   acc0.0<1;0>:ud    r51.0<1;0>:ud     r5.5<0>:ud      
        addc (8|M0)              r111.0<1>:ud  r52.0<1;1,0>:ud   r3.4<0;1,0>:ud   {AccWrEn,Compacted}
        add3 (8|M0)              r54.0<1>:ud   acc0.0<1;0>:ud    r54.0<1;0>:ud     r5.5<0>:ud      
        addc (8|M8)              r112.0<1>:ud  r53.0<1;1,0>:ud   r3.4<0;1,0>:ud   {AccWrEn}
        add3 (8|M8)              r55.0<1>:ud   acc0.0<1;0>:ud    r55.0<1;0>:ud     r5.5<0>:ud      
(~f1.0) goto (16|M0)                         L2408                  L2408                
L2328:
        mov (16|M0)              r66.0<1>:ud   r78.0<1;1,0>:ud                 
        mov (16|M0)              r78.0<1>:f    r30.0<1;1,0>:f                   {Compacted,I@1}
        mov (16|M0)              r52.0<1>:d    r111.0<1;1,0>:d                 
        mov (16|M0)              r48.0<1>:d    r109.0<1;1,0>:d                 
        mov (16|M0)              r30.0<1>:f    r64.0<1;1,0>:f                   {Compacted}
(W)     jmpi                                 L1088                                
L2408:
        join (16|M0)                         L2464                                
L2424:
        mov (16|M0)              r56.0<1>:ud   r30.0<1;1,0>:ud                  {F@1}
        mov (16|M0)              r58.0<1>:ud   r115.0<1;1,0>:ud                
        mov (16|M0)              r30.0<1>:f    r113.0<1;1,0>:f                  {Compacted,I@2}
L2464:
        join (16|M0)                         L2480                                
L2480:
(W)     and (1|M0)               r11.3<1>:d    r5.4<0;1,0>:d     2:w              
(W)     cmp (16|M0)   (eq)f0.0   null<1>:d     r11.3<0;1,0>:d    0:w               {Compacted,I@1}
(~f0.0) goto (16|M0)                         L2568                  L2568                
L2520:
        mov (16|M0)              r117.0<1>:ud  r30.0<1;1,0>:ud                  {F@1}
        mov (16|M0)              r119.0<1>:f   r56.0<1;1,0>:f                   {Compacted}
        mov (16|M0)              r121.0<1>:f   r58.0<1;1,0>:f                   {Compacted}
        send.ugm (16|M0)         null     r20     r117:6  0x0            0x08002584           {A@1,$15} // wr:4+6, rd:0; store.ugm.d32x3.a64
L2568:
        join (16|M0)                         L2584                                
L2584:
(W)     mov (8|M0)               r255.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
(W)     send.gtwy (1|M0)         null     r255    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L2608:
(W)     mov (16|M0)              null<1>:ud    0x5775998F:ud                             
(W)     mov (16|M0)              null<1>:ud    0xDB5CF467:ud                             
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
