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
(W)     shl (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     7:w               {Compacted,A@1}
        add3 (8|M0)              r6.0<1>:d     r3.0<0;0>:d       r1.0<1;0>:uw      r4.0<0>:d        {I@1}
        sync.nop                             null                             {Compacted,$2.dst}
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r6.0<1;1,0>:ud    r5.6<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L1864                  L1864                
L368:
(W)     mul (1|M0)               acc0.0<1>:d   r2.6<0;1,0>:d     r5.12<0;1,0>:uw  {Compacted}
(W)     shl (1|M0)               r3.1<1>:d     r2.6<0;1,0>:d     1:w              
(W)     mach (1|M0)              r7.0<1>:d     r2.6<0;1,0>:d     r5.6<0;1,0>:d    {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r3.1<0;1,0>:d     r5.14<0;1,0>:uw  {I@2}
        add (8|M0)               r8.0<1>:d     r7.0<0;1,0>:d     r6.0<1;1,0>:d    {Compacted,I@2}
(W)     mach (1|M0)              r9.0<1>:d     r3.1<0;1,0>:d     r5.7<0;1,0>:d   
(W)     shl (1|M0)               r3.5<1>:d     r2.6<0;1,0>:d     4:w              
        shl (8|M0)               r12.0<1>:d    r8.0<1;1,0>:d     2:w               {Compacted,I@3}
(W)     addc (1|M0)              r10.0<1>:ud   r9.0<0;1,0>:ud    r5.7<0;1,0>:ud   {AccWrEn,I@3}
(W)     shl (1|M0)               r3.6<1>:d     r3.5<0;1,0>:d     2:w               {I@3}
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r14.0<1>:ud   r12.0<1;1,0>:ud   r4.4<0;1,0>:ud   {AccWrEn,Compacted,I@4}
(W)     shr (1|M0)               r3.7<1>:ud    r3.5<0;1,0>:ud    30:w              
        mov (8|M0)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r19.0<1>:ud   r3.6<0;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,I@5}
        shr (8|M0)               r13.0<1>:ud   r8.0<1;1,0>:ud    30:w              
(W)     mov (1|M0)               r20.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r22.0<2>:f    r19.0<0;1,0>:f                   {Compacted,I@3}
(W)     add3 (1|M0)              r22.1<2>:ud   r20.0<0;0>:ud     r3.7<0;0>:ud      r4.7<0>:ud       {I@1}
        add3 (8|M0)              r15.1<2>:ud   r18.0<1;0>:ud     r13.0<1;0>:ud     r4.5<0>:ud      
(W)     send.ugm (1|M0)          r21      r22     null:0  0x0            0x02108580           {A@1,$3} // wr:1+0, rd:1; load.ugm.d32x1t.a64
        mov (8|M0)               r15.0<2>:d    r14.0<1;1,0>:d                  
(W)     mov (1|M0)               r7.2<1>:f     0xBF317200:f                              
        send.ugm (8|M0)          r17      r15     null:0  0x0            0x04100580           {A@1,$4} // wr:2+0, rd:1; load.ugm.d32.a64
(W)     mov (1|M0)               r7.4<1>:f     0xB5BFBE8E:f                              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.6<0;1,0>:ud    r5.14<0;1,0>:uw 
(W)     mach (1|M0)              r26.0<1>:ud   r2.6<0;1,0>:ud    r5.7<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r11.1<1>:f    0x4F800000:f                               {Compacted}
(W)     mov (1|M0)               r25.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r3.2<1>:f     r5.2<0;1,0>:f                   
(W)     mul (1|M0)               acc0.0<1>:ud  r25.0<0;1,0>:ud   r5.12<0;1,0>:uw  {I@1}
(W)     mach (1|M0)              r28.0<1>:ud   r25.0<0;1,0>:ud   r5.6<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.3<1>:f     r5.3<0;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r27.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r5.6<0;1,0>:ud    r26.0<0;1,0>:uw 
(W)     mach (1|M0)              r29.0<1>:d    r5.6<0;1,0>:ud    r26.0<0;1,0>:d  
        addc (8|M0)              r30.0<1>:ud   r27.0<0;1,0>:ud   r6.0<1;1,0>:ud   {AccWrEn,Compacted,I@3}
(W)     add (1|M0)               r10.1<1>:d    r28.0<0;1,0>:d    r29.0<0;1,0>:d   {Compacted,I@2}
        shl (8|M0)               r32.0<1>:d    r30.0<1;1,0>:d    2:w               {Compacted,I@2}
        add (8|M0)               r31.0<1>:ud   acc0.0<1;1,0>:ud  r10.1<0;1,0>:ud  {I@2}
        shr (8|M0)               r30.0<1>:ud   r30.0<1;1,0>:ud   30:w              
        shl (8|M0)               r31.0<1>:d    r31.0<1;1,0>:d    2:w               {Compacted,I@2}
        addc (8|M0)              r33.0<1>:ud   r32.0<1;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,Compacted}
        or (8|M0)                r31.0<1>:d    r31.0<1;1,0>:d    r30.0<1;1,0>:d   {Compacted,I@2}
(W)     mov (1|M0)               r3.4<1>:ud    r11.0<0;1,0>:ud                 
        add3 (8|M0)              r34.0<1>:ud   acc0.0<1;0>:ud    r31.0<1;0>:ud     r5.1<0>:ud       {I@2}
(W)     mul (1|M0)               r4.3<1>:f     r21.0<0;1,0>:f    -1.442695e+00:f               {$3.dst}
(W)     cmp (1|M0)    (gt)f1.1   null<1>:f     r21.0<0;1,0>:f    105.0:f              
(W)     rndz (1|M0)              r49.0<1>:f    r4.3<0;1,0>:f                    {Compacted,F@2}
(W)     cmp (1|M0)    (lt)f1.0   null<1>:f     r21.0<0;1,0>:f    -105.0:f              
(W)     mad (1|M0)               r7.1<1>:f     -r21.0<0;0>:f     r7.2<0;0>:f       r49.0<0>:f       {F@2}
(W)     math.exp (1|M0)          r45.0<1>:f    r49.0<0;1,0>:f                   {$5}
(W)     mad (1|M0)               r7.3<1>:f     r7.1<0;0>:f       r7.4<0;0>:f       r49.0<0>:f       {F@1}
(W)     mul (1|M0)               r49.1<1>:f    r7.3<0;1,0>:f     1.442695e+00:f               {F@1}
(W)     math.exp (1|M0)          r45.1<1>:f    r49.1<0;1,0>:f                   {@1,$6}
        sync.nop                             null                             {Compacted,$6.dst}
(W)     mul (1|M0)               r7.5<1>:f     r45.0<0;1,0>:f    r45.1<0;1,0>:f   {$5.dst}
(W)     add (1|M0)               r7.6<1>:f     r7.5<0;1,0>:f     1.0:f               {F@1}
(W&~f1.1) sel (1|M0)             r7.7<1>:f     r7.6<0;1,0>:f     1.0:f               {F@1}
(W&~f1.0) sel (1|M0)             r9.1<1>:f     r7.7<0;1,0>:f     inf:f               {F@1}
(W)     and (1|M0)    (eq)f0.1   r9.2<1>:d     r9.1<0;1,0>:d     2139095040:d               {F@1}
(W)     and (1|M0)               r9.7<1>:d     r9.1<0;1,0>:d     8388607:d              
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r9.7<0;1,0>:d     0:w               {I@1}
(W)     cmp (1|M0)    (ge)f0.0   null<1>:ud    r9.2<0;1,0>:ud    0x64000000:ud             
(W&f0.1) sel (1|M0)              r9.3<1>:f     r11.1<0;1,0>:f    1.0:f              
(W&~f1.1) cmp (8|M0)  (eq)f1.1   null<1>:d     r9.2<0;1,0>:d     0:w              
(W&~f0.0) sel (1|M0)             r9.4<1>:f     r9.3<0;1,0>:f     0x2F800000:f               {F@1}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r5.7<0;1,0>:d     0:w               {F@1}
(W)     mul (1|M0)               r9.5<1>:f     r9.1<0;1,0>:f     r9.4<0;1,0>:f   
(W)     not (1|M0)               f1.0<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
        sync.nop                             null                             {Compacted,F@1}
(W)     math.inv (1|M0)          r9.6<1>:f     r9.5<0;1,0>:f                    {$7}
        sync.allwr                           ($4,$7)                
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:f     r17.0<1;1,0>:f    r9.1<0;1,0>:f    {I@1}
        mul (8|M0)               acc0.0<1>:f   r9.6<0;1,0>:f     r17.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r9.4<0;1,0>:f    {Compacted}
(~f1.0) sel (8|M0)               r24.0<1>:f    acc0.0<1;1,0>:f   1.0:f              
(f0.0)  goto (8|M0)                          L1784                  L1784                
L1416:
(W)     shl (1|M0)               r10.2<1>:d    r5.6<0;1,0>:d     2:w              
(W)     shr (1|M0)               r20.1<1>:ud   r5.6<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r10.3<1>:d    0:w                              
L1464:
(W)     addc (1|M0)              r37.0<1>:ud   r10.0<0;1,0>:ud   r10.3<0;1,0>:ud  {AccWrEn,A@1}
        mov (8|M0)               r35.0<2>:d    r33.0<1;1,0>:d                  
(W)     mov (1|M0)               r38.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r10.5<1>:d    r37.0<0;1,0>:d    2:w               {Compacted,I@3}
(W)     add (1|M0)               r10.4<1>:ud   r38.0<0;1,0>:ud   r3.4<0;1,0>:ud   {I@2}
(W)     shr (1|M0)               r10.6<1>:ud   r37.0<0;1,0>:ud   30:w              
(W)     addc (1|M0)              r39.0<1>:ud   r10.5<0;1,0>:ud   r3.2<0;1,0>:ud   {AccWrEn,I@3}
(W)     shl (1|M0)               r10.7<1>:d    r10.4<0;1,0>:d    2:w               {I@3}
(W)     mov (1|M0)               r42.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     or (1|M0)                r20.2<1>:d    r10.7<0;1,0>:d    r10.6<0;1,0>:d   {I@2}
        mov (8|M0)               r35.1<2>:d    r34.0<1;1,0>:d                  
(W)     mov (1|M0)               r40.0<2>:f    r39.0<0;1,0>:f                   {Compacted}
(W)     add3 (1|M0)              r40.1<2>:ud   r42.0<0;0>:ud     r20.2<0;0>:ud     r3.3<0>:ud       {I@2}
        send.ugm (8|M0)          r46      r35     null:0  0x0            0x04100580           {A@2,$8} // wr:2+0, rd:1; load.ugm.d32.a64
(W)     send.ugm (1|M0)          r41      r40     null:0  0x0            0x02108580           {A@1,$9} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     add (1|M0)               r10.3<1>:d    r10.3<0;1,0>:d    1:w               {Compacted}
        addc (8|M0)              r43.0<1>:ud   r33.0<1;1,0>:ud   r10.2<0;1,0>:ud  {AccWrEn,Compacted}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r10.3<0;1,0>:ud   r5.7<0;1,0>:ud   {I@2}
        add3 (8|M0)              r34.0<1>:ud   acc0.0<1;0>:ud    r34.0<1;0>:ud     r20.1<0>:ud     
        sync.nop                             null                             {Compacted,$9.dst}
        mad (8|M0)               r24.0<1>:f    r24.0<1;0>:f      r46.0<1;0>:f      r41.0<0>:f       {Compacted,$8.dst}
(~f0.1) goto (8|M0)                          L1784                  L1784                
L1752:
        mov (8|M0)               r33.0<1>:d    r43.0<1;1,0>:d                   {I@4}
(W)     jmpi                                 L1464                                
L1784:
        join (8|M0)                          L1864                                
L1800:
        addc (8|M0)              r44.0<1>:ud   r12.0<1;1,0>:ud   r5.4<0;1,0>:ud   {AccWrEn,Compacted}
        mov (8|M0)               r50.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r47.1<2>:ud   r50.0<1;0>:ud     r13.0<1;0>:ud     r5.5<0>:ud       {I@1}
        mov (8|M0)               r47.0<2>:d    r44.0<1;1,0>:d                  
        send.ugm (8|M0)          null     r47     r24:1   0x0            0x04000584           {A@1,$10} // wr:2+1, rd:0; store.ugm.d32.a64
L1864:
        join (8|M0)                          L1880                                
L1880:
(W)     mov (8|M0)               r127.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L1904:
(W)     mov (16|M0)              null<1>:ud    0xD68779DC:ud                             
(W)     mov (16|M0)              null<1>:ud    0x1503CA27:ud                             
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
