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
(W)     mul (1|M0)               acc0.0<1>:ud  r4.3<0;1,0>:ud    r2.2<0;1,0>:uw   {A@1}
(W)     mach (1|M0)              r7.0<1>:ud    r4.3<0;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
        mov (8|M0)               r3.0<1>:d     r1.0<1;1,0>:uw                   {$1.dst}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r8.0<1>:ud    r6.0<0;1,0>:ud    r3.0<1;1,0>:ud   {AccWrEn,Compacted,I@1}
        add (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud  r7.0<0;1,0>:ud  
        addc (8|M0)              r10.0<1>:ud   r8.0<1;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        sync.nop                             null                             {Compacted,$2.dst}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r10.0<1;1,0>:ud   r5.2<0;1,0>:ud   {I@1}
        add (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud  r9.0<1;1,0>:ud  
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:d     r11.0<1;1,0>:d    0:w               {I@1}
(~f1.0) goto (8|M0)                          L1160                  L1160                
L448:
        mul (8|M0)               acc0.0<1>:ud  r10.0<1;1,0>:ud   0x324:uw             
        mach (8|M0)              r13.0<1>:ud   r10.0<1;1,0>:ud   0x324:ud              {AccWrEn,Compacted}
        mul (8|M0)               acc2.0<1>:d   r11.0<1;1,0>:d    0x324:uw             
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M0)               r14.0<1>:d    r13.0<1;1,0>:d    acc2.0<1;1,0>:d  {I@3}
        addc (8|M0)              r16.0<1>:ud   r12.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     mov (1|M0)               r5.3<1>:d     0:w                              
        mov (8|M0)               r18.0<1>:d    1:w                              
        add3 (8|M0)              r17.0<1>:ud   acc0.0<1;0>:ud    r14.0<1;0>:ud     r4.7<0>:ud       {I@4}
L568:
(W)     shl (1|M0)               r5.4<1>:d     r5.3<0;1,0>:d     2:w               {I@3}
(W)     shr (1|M0)               r5.5<1>:ud    r5.3<0;1,0>:ud    30:w              
        addc (8|M0)              r19.0<1>:ud   r16.0<1;1,0>:ud   r5.4<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     mov (1|M0)               r5.12<1>:hf   0x1:hf                             
        mov (8|M0)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r20.1<2>:ud   r22.0<1;0>:ud     r17.0<1;0>:ud     r5.5<0>:ud       {I@1}
        mov (8|M0)               r20.0<2>:d    r19.0<1;1,0>:d                  
        send.ugm (8|M0)          r23      r20     null:0  0x0            0x04302580           {A@1,$3} // wr:2+0, rd:3; load.ugm.d32x3.a64
        and (8|M0)               r27.0<1>:d    r24.0<1;1,0>:d    2139095040:d               {$3.dst}
        and (8|M0)               r28.0<1>:d    r25.0<1;1,0>:d    2139095040:d              
        cmp (8|M0)    (eq)f0.0   null<1>:d     r27.0<1;1,0>:d    2139095040:d               {I@2}
        cmp (8|M0)    (eq)f1.1   null<1>:d     r28.0<1;1,0>:d    2139095040:d               {I@2}
        and (8|M0)               r26.0<1>:d    r23.0<1;1,0>:d    2139095040:d              
(~f0.0) cmp (8|M0)    (lt)f0.0   null<1>:d     r24.0<1;1,0>:d    0:w              
(~f1.1) cmp (8|M0)    (lt)f1.1   null<1>:d     r25.0<1;1,0>:d    0:w              
        cmp (8|M0)    (eq)f0.1   null<1>:d     r26.0<1;1,0>:d    2139095040:d               {I@3}
(~f0.0) cmp (8|M0)    (gt)f0.0   null<1>:f     r24.0<1;1,0>:f    160000.0:f               {I@3}
(~f1.1) cmp (8|M0)    (gt)f1.1   null<1>:f     r25.0<1;1,0>:f    160000.0:f               {I@2}
(~f0.1) cmp (8|M0)    (lt)f0.1   null<1>:d     r23.0<1;1,0>:d    0:w              
(f0.0)  sel (8|M0)               r39.0<1>:uw   r5.12<0;1,0>:uw   0x0:uw              {F@3}
(f1.1)  sel (8|M0)               r38.0<1>:uw   r5.12<0;1,0>:uw   0x0:uw             
(~f0.1) cmp (8|M0)    (gt)f0.1   null<1>:f     r23.0<1;1,0>:f    160000.0:f               {I@3}
        or (8|M0)     (ne)f1.0   null<1>:uw    r38.0<1;1,0>:uw   r39.0<1;1,0>:uw  {I@1}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r5.3<0;1,0>:ud    0xC6:uw              {F@3}
(f0.1)  sel (8|M0)               r37.0<1>:uw   r5.12<0;1,0>:uw   0x0:uw             
(f1.0)  sel (8|M0)               r35.0<1>:uw   r5.12<0;1,0>:uw   0x0:uw             
        or (8|M0)     (ne)f0.1   null<1>:uw    r35.0<1;1,0>:uw   r37.0<1;1,0>:uw  {A@1}
(f0.1)  mov (8|M0)               r18.0<1>:d    0:w                              
(~f0.0) goto (8|M0)                          L1040                  L1040                
L1016:
(W)     add (1|M0)               r5.3<1>:d     r5.3<0;1,0>:d     3:w               {Compacted}
(W)     jmpi                                 L568                                
L1040:
        join (8|M0)                          L1160                                
L1056:
        shl (8|M0)               r29.0<1>:d    r10.0<1;1,0>:d    2:w               {Compacted}
        shr (8|M0)               r30.0<1>:ud   r10.0<1;1,0>:ud   30:w              
        shl (8|M0)               r31.0<1>:d    r11.0<1;1,0>:d    2:w               {Compacted}
        addc (8|M0)              r32.0<1>:ud   r29.0<1;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@3}
        or (8|M0)                r31.0<1>:d    r31.0<1;1,0>:d    r30.0<1;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r36.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r33.1<2>:ud   r36.0<1;0>:ud     r31.0<1;0>:ud     r5.1<0>:ud       {I@1}
        mov (8|M0)               r33.0<2>:d    r32.0<1;1,0>:d                  
        send.ugm (8|M0)          null     r33     r18:1   0x0            0x04000584           {A@1,$4} // wr:2+1, rd:0; store.ugm.d32.a64
L1160:
        join (8|M0)                          L1176                                
L1176:
(W)     mov (8|M0)               r127.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L1200:
(W)     mov (16|M0)              null<1>:ud    0xCA512CE5:ud                             
(W)     mov (16|M0)              null<1>:ud    0x22AD38F5:ud                             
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
