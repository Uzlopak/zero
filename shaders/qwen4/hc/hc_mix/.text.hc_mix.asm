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
        sync.nop                             null                             {Compacted,$2.dst}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r5.2<0;1,0>:d     0:w               {A@1}
        sync.nop                             null                             {Compacted,$1.dst}
(W)     shl (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     7:w               {Compacted,I@3}
        add3 (8|M0)              r6.0<1>:d     r3.0<0;0>:d       r1.0<1;0>:uw      r4.0<0>:d        {I@1}
(~f1.0) goto (8|M0)                          L400                  L400                
L368:
        mov (8|M0)               r7.0<1>:d     -1:w                              
        goto (8|M0)                          L400                  L760                
L400:
        join (8|M0)                          L760                                
L416:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r4.3<1>:f     r5.2<0;1,0>:ud                   {A@1}
(W)     mov (1|M0)               r55.4<1>:f    0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r5.4<1>:f     r4.3<0;1,0>:f                    {@2,$3}
        mov (8|M0)               r8.0<1>:f     r6.0<1;1,0>:ud                   {Compacted,I@6}
        sync.nop                             null                             {Compacted,$3.dst}
(W)     mad (1|M0)               r3.3<1>:f     r5.4<0;0>:f       r55.4<0;0>:f      r5.4<0>:f        {F@2}
(W)     mov (1|M0)               r3.1<1>:ud    r4.3<0;1,0>:f                   
        mov (8|M0)               r10.0<1>:ud   r8.0<1;1,0>:f                    {F@2}
        mul (8|M0)               r9.0<1>:f     r8.0<1;1,0>:f     r3.3<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r3.2<1>:d     r5.2<0;1,0>:d     -r3.1<0;1,0>:d   {I@2}
        add (8|M0)               r10.0<1>:d    r6.0<1;1,0>:d     -r10.0<1;1,0>:d  {Compacted,I@2}
        mov (8|M0)               r11.0<1>:ud   r9.0<1;1,0>:f                    {F@1}
(W)     mov (1|M0)               r5.5<1>:f     r3.2<0;1,0>:ud                   {I@3}
        mov (8|M0)               r12.0<1>:f    r10.0<1;1,0>:ud                  {Compacted,I@2}
// In an odd register: r8 and r4 are even, and three registers of one parity read slowly.
        mov (8|M0)               r33.0<1>:f    r11.0<1;1,0>:ud                  {Compacted,I@1}
        mad (8|M0)               acc0.0<1>:f   r8.0<1;0>:f       r33.0<1;0>:f      -r4.3<0>:f       {Compacted,F@1}
        mad (8|M0)               acc1.0<1>:f   r12.0<1;0>:f      r33.0<1;0>:f      -r5.5<0>:f       {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mul (8|M0)               r16.0<1>:f    r3.3<0;1,0>:f     acc0.0<1;1,0>:f 
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
        mov (8|M0)               r17.0<1>:ud   r16.0<1;1,0>:f                   {A@1}
        add (8|M0)               r19.0<1>:d    r17.0<1;1,0>:d    r11.0<1;1,0>:d   {Compacted,I@1}
(W)     mul (8|M0)               acc0.0<1>:d   r19.0<1;1,0>:d    r5.4<0;1,0>:uw   {Compacted,I@1}
        mach (8|M0)              r19.0<1>:d    r19.0<1;1,0>:d    r5.2<0;1,0>:d    {Compacted}
        add (8|M0)               r19.0<1>:d    r6.0<1;1,0>:d     -r19.0<1;1,0>:d  {Compacted,I@1}
        cmp (8|M0)    (ge)f1.1   r20.0<1>:ud   r19.0<1;1,0>:ud   r5.2<0;1,0>:ud   {I@1}
        add3 (8|M0)              r7.0<1>:d     r17.0<1;0>:d      r11.0<1;0>:d      -r20.0<1>:d      {I@1}
L760:
        join (8|M0)                          L776                                
L776:
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r5.3<0;1,0>:d     0:w              
(~f0.1) goto (8|M0)                          L832                  L832                
L808:
        mov (8|M0)               r21.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L832                  L1688                
L832:
        join (8|M0)                          L1688                                
L848:
(W)     mul (8|M0)               acc0.0<1>:d   r7.0<1;1,0>:d     r5.4<0;1,0>:uw   {Compacted,I@6}
        mach (8|M0)              r22.0<1>:d    r7.0<1;1,0>:d     r5.2<0;1,0>:d    {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r7.0<1;1,0>:d     r5.6<0;1,0>:uw   {Compacted}
        mach (8|M0)              r24.0<1>:d    r7.0<1;1,0>:d     r5.3<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               r3.4<1>:f     r4.4<0;1,0>:f                   
(W)     mul (8|M0)               acc0.0<1>:d   r24.0<1;1,0>:d    r5.4<0;1,0>:uw   {Compacted,I@1}
(W)     mov (1|M0)               r3.5<1>:f     r4.5<0;1,0>:f                   
(W)     mov (1|M0)               r3.6<1>:f     r4.6<0;1,0>:f                   
(W)     mov (1|M0)               r3.7<1>:f     r4.7<0;1,0>:f                   
(W)     mov (1|M0)               r5.6<1>:f     0xB5BFBE8E:f                              
(W)     mov (1|M0)               r5.7<1>:f     0xBF317200:f                              
(W)     mov (1|M0)               r23.0<1>:d    0:w                              
        mov (8|M0)               r21.0<1>:f    0.0:f                               {Compacted}
        add (8|M0)               r22.0<1>:d    r6.0<1;1,0>:d     -r22.0<1;1,0>:d  {Compacted}
        mach (8|M0)              r24.0<1>:d    r24.0<1;1,0>:d    r5.2<0;1,0>:d    {Compacted}
L1024:
(W)     mul (1|M0)               acc0.0<1>:d   r23.0<0;1,0>:d    r5.4<0;1,0>:uw   {Compacted,I@3}
(W)     mach (1|M0)              r25.0<1>:d    r23.0<0;1,0>:d    r5.2<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               r25.12<1>:hf  0x1:hf                             
        add3 (8|M0)              r28.0<1>:d    r24.0<1;0>:d      r22.0<1;0>:d      r25.0<0>:d       {I@1}
(W)     mov (1|M0)               r25.5<1>:f    0x4F800000:f                               {Compacted}
        shl (8|M0)               r26.0<1>:d    r28.0<1;1,0>:d    2:w               {Compacted,I@1}
        shr (8|M0)               r28.0<1>:ud   r28.0<1;1,0>:ud   30:w              
        addc (8|M0)              r27.0<1>:ud   r26.0<1;1,0>:ud   r3.4<0;1,0>:ud   {AccWrEn,Compacted,A@2}
(W)     add (1|M0)               r23.0<1>:d    r23.0<0;1,0>:d    1:w               {Compacted}
        mov (8|M0)               r34.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r32.0<1>:ud   r26.0<1;1,0>:ud   r3.6<0;1,0>:ud   {AccWrEn,Compacted,F@7}
        add3 (8|M0)              r29.1<2>:ud   r34.0<1;0>:ud     r28.0<1;0>:ud     r3.5<0>:ud       {I@2}
        mov (8|M0)               r35.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r29.0<2>:d    r27.0<1;1,0>:d                  
        add3 (8|M0)              r36.1<2>:ud   r35.0<1;0>:ud     r28.0<1;0>:ud     r3.7<0>:ud       {A@2}
        mov (8|M0)               r36.0<2>:d    r32.0<1;1,0>:d                  
        send.ugm (8|M0)          r31      r29     null:0  0x0            0x04100580           {A@3,$4} // wr:2+0, rd:1; load.ugm.d32.a64
        send.ugm (8|M0)          r38      r36     null:0  0x0            0x04100580           {A@1,$5} // wr:2+0, rd:1; load.ugm.d32.a64
        mul (8|M0)               acc0.0<1>:f   r38.0<1;1,0>:f    -1.442695e+00:f               {$5.dst}
        cmp (8|M0)    (gt)f1.1   null<1>:f     r38.0<1;1,0>:f    105.0:f              
        rndz (8|M0)              r40.0<1>:f    acc0.0<1;1,0>:f                  {Compacted}
        cmp (8|M0)    (lt)f1.0   null<1>:f     r38.0<1;1,0>:f    -105.0:f              
        mad (8|M0)               acc0.0<1>:f   -r38.0<1;0>:f     r40.0<1;0>:f      r5.7<0>:f        {Compacted,F@2}
        math.exp (8|M0)          r41.0<1>:f    r40.0<1;1,0>:f                   {$6}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r40.0<1;0>:f      r5.6<0>:f        {Compacted}
        mul (8|M0)               r39.0<1>:f    acc0.0<1;1,0>:f   1.442695e+00:f              
        math.exp (8|M0)          r42.0<1>:f    r39.0<1;1,0>:f                   {@1,$7}
        sync.nop                             null                             {Compacted,$7.dst}
        mul (8|M0)               acc0.0<1>:f   r41.0<1;1,0>:f    r42.0<1;1,0>:f   {Compacted,$6.dst}
        add (8|M0)               r41.0<1>:f    acc0.0<1;1,0>:f   1.0:f               {Compacted}
(f1.1)  mov (8|M0)               r41.0<1>:f    1.0:f                              
(~f1.0) sel (8|M0)               r43.0<1>:f    r41.0<1;1,0>:f    inf:f               {F@1}
        and (8|M0)    (eq)f1.1   r44.0<1>:d    r43.0<1;1,0>:d    2139095040:d               {F@1}
        and (8|M0)    (eq)f0.1   null<1>:d     r43.0<1;1,0>:d    8388607:d              
        cmp (8|M0)    (eq)f0.0   null<1>:d     r44.0<1;1,0>:d    0:w               {Compacted,I@2}
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r44.0<1;1,0>:ud   0x64000000:ud             
(f0.1)  sel (8|M0)               r55.0<1>:uw   r25.12<0;1,0>:uw  0x0:uw             
(f1.1)  sel (8|M0)               r45.0<1>:f    r25.5<0;1,0>:f    1.0:f              
(f0.0)  sel (8|M0)               r25.2<1>:uw   r25.12<0;1,0>:uw  0x0:uw             
(f1.0)  mov (8|M0)               r45.0<1>:f    0x2F800000:f                              
        or (8|M0)     (ne)f0.0   null<1>:uw    r25.2<1;1,0>:uw   r55.0<1;1,0>:uw  {I@1}
        mul (8|M0)               r47.0<1>:f    r43.0<1;1,0>:f    r45.0<1;1,0>:f   {Compacted,F@1}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r23.0<0;1,0>:ud   r5.3<0;1,0>:ud  
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r47.0<1>:f    r47.0<1;1,0>:f                   {$8}
(W)     not (1|M0)               f1.1<1>:uw    f0.0<0;1,0>:uw                   {Compacted}
        sync.nop                             null                             {Compacted,$8.dst}
        mul (8|M0)               acc0.0<1>:f   r47.0<1;1,0>:f    r31.0<1;1,0>:f   {Compacted,$4.dst}
        mul (8|M0)               r47.0<1>:f    acc0.0<1;1,0>:f   r45.0<1;1,0>:f   {Compacted}
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     r31.0<1;1,0>:f    r43.0<1;1,0>:f   {I@1}
(f1.1)  mov (8|M0)               r47.0<1>:f    1.0:f                              
        add (8|M0)               r21.0<1>:f    r21.0<1;1,0>:f    r47.0<1;1,0>:f   {Compacted,F@1}
(f0.1)  goto.b (8|M0)                        L1688                  L1024                
L1688:
        join (8|M0)                          L1704                                
L1704:
(W)     mov (1|M0)               r23.1<1>:f    r5.3<0;1,0>:ud                  
(W)     mov (1|M0)               r25.7<1>:f    0x4F800000:f                               {Compacted}
(W)     and (1|M0)    (eq)f1.0   r23.2<1>:d    r23.1<0;1,0>:d    2139095040:d               {F@2}
(W)     and (1|M0)               r23.7<1>:d    r23.1<0;1,0>:d    8388607:d              
        shl (8|M0)               r49.0<1>:d    r6.0<1;1,0>:d     2:w               {Compacted}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r23.7<0;1,0>:d    0:w               {I@2}
(W)     cmp (1|M0)    (ge)f0.0   null<1>:ud    r23.2<0;1,0>:ud   0x64000000:ud             
(W&f1.0) sel (1|M0)              r23.3<1>:f    r25.7<0;1,0>:f    1.0:f               {F@1}
        addc (8|M0)              r51.0<1>:ud   r49.0<1;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@3}
(W&~f0.1) cmp (8|M0)  (eq)f0.1   null<1>:d     r23.2<0;1,0>:d    0:w              
(W&~f0.0) sel (1|M0)             r23.4<1>:f    r23.3<0;1,0>:f    0x2F800000:f               {F@1}
        shr (8|M0)               r50.0<1>:ud   r6.0<1;1,0>:ud    30:w              
(W)     mul (1|M0)               r23.5<1>:f    r23.1<0;1,0>:f    r23.4<0;1,0>:f   {F@1}
(W)     not (1|M0)               f0.0<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
        sync.nop                             null                             {Compacted,F@1}
(W)     math.inv (1|M0)          r23.6<1>:f    r23.5<0;1,0>:f                   {$9}
        sync.nop                             null                             {Compacted,$9.dst}
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:f     r21.0<1;1,0>:f    r23.1<0;1,0>:f   {I@1}
        mov (8|M0)               r52.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mul (8|M0)               acc0.0<1>:f   r23.6<0;1,0>:f    r21.0<1;1,0>:f   {Compacted,I@1}
(W)     mov (8|M0)               r127.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
        add3 (8|M0)              r53.1<2>:ud   r52.0<1;0>:ud     r50.0<1;0>:ud     r5.1<0>:ud      
        mul (8|M0)               r48.0<1>:f    acc0.0<1;1,0>:f   r23.4<0;1,0>:f   {Compacted}
        mov (8|M0)               r53.0<2>:d    r51.0<1;1,0>:d                  
(f0.0)  mov (8|M0)               r48.0<1>:f    1.0:f                              
        send.ugm (8|M0)          null     r53     r48:1   0x0            0x04000584           {A@1,$10} // wr:2+1, rd:0; store.ugm.d32.a64
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT} // wr:1+0, rd:0; end of thread
L2056:
(W)     mov (16|M0)              null<1>:ud    0x66332C1:ud                             
(W)     mov (16|M0)              null<1>:ud    0xBF85CEC4:ud                             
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
