L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r3.0<1>:ud    r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     shl (1|M0)               r2.2<1>:d     r3.1<0;1,0>:d     3:w               {A@1}
        mov (8|M0)               r5.8<1>:w     0x76543210:v                              
        add (8|M0)               r4.0<1>:d     r2.2<0;1,0>:d     r5.8<1;1,0>:w    {I@1}
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r4.0<1;1,0>:ud    r1.4<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L688                  L688                
L192:
(W)     add (1|M0)               r2.3<1>:d     r3.6<0;1,0>:d     1:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.0<0;1,0>:d                    {A@1}
(W)     mul (1|M0)               acc0.0<1>:d   r2.3<0;1,0>:d     r1.10<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r5.0<1>:d     r2.3<0;1,0>:d     r1.5<0;1,0>:d   
(W)     mul (1|M0)               acc0.0<1>:d   r3.6<0;1,0>:d     r1.8<0;1,0>:uw  
        add (8|M0)               acc2.0<1>:d   r5.0<0;1,0>:d     r4.0<1;1,0>:d    {I@2}
(W)     mov (1|M0)               r5.1<1>:f     255.0:f                              
        shl (8|M0)               r8.0<1>:d     acc2.0<1;1,0>:d   6:w              
(W)     mov (1|M0)               r2.4<1>:f     0.5:f                               {Compacted}
        add3 (8|M0)              r6.0<1>:d     r1.6<0;0>:d       r8.0<1;0>:d       64:w               {I@1}
(W)     mach (1|M0)              r24.0<1>:d    r3.6<0;1,0>:d     r1.4<0;1,0>:d   
        send.ugm (8|M0)          r9       r6      null:0  a0.0        0x22403500           {ExBSO,A@2,$1} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        add (8|M0)               acc0.0<1>:d   r24.0<0;1,0>:d    r4.0<1;1,0>:d    {I@1}
(W)     mov (1|M0)               a0.0<1>:ud    r2.1<0;1,0>:d                    {A@1}
        shl (8|M0)               r25.0<1>:d    acc0.0<1;1,0>:d   2:w              
        add (8|M0)               r25.0<1>:d    r25.0<1;1,0>:d    r1.7<0;1,0>:d    {Compacted,I@1}
        add (8|M0)               acc0.0<1>:f   r10.0<1;1,0>:f    1.0:f               {Compacted,$1.dst}
        add (8|M0)               acc1.0<1>:f   r11.0<1;1,0>:f    1.0:f               {Compacted}
        add (8|M0)               acc2.0<1>:f   r12.0<1;1,0>:f    1.0:f               {Compacted}
        add (8|M0)               acc3.0<1>:f   r9.0<1;1,0>:f     1.0:f               {Compacted}
        mul (8|M0)               (sat)acc0.0<1>:f  acc0.0<1;1,0>:f  0.5:f            {Compacted}
        mul (8|M0)               (sat)acc1.0<1>:f  acc1.0<1;1,0>:f  0.5:f            {Compacted}
        mul (8|M0)               (sat)acc2.0<1>:f  acc2.0<1;1,0>:f  0.5:f            {Compacted}
        mul (8|M0)               (sat)acc3.0<1>:f  acc3.0<1;1,0>:f  0.5:f            {Compacted}
        mad (8|M0)               r17.0<1>:f    r2.4<0;0>:f       acc0.0<1;0>:f     r5.1<0>:f        {F@7}
        mad (8|M0)               r20.0<1>:f    r2.4<0;0>:f       acc1.0<1;0>:f     r5.1<0>:f       
        mad (8|M0)               r21.0<1>:f    r2.4<0;0>:f       acc2.0<1;0>:f     r5.1<0>:f       
        mad (8|M0)               r16.0<1>:f    r2.4<0;0>:f       acc3.0<1;0>:f     r5.1<0>:f       
        mov (8|M0)               r29.0<4>:ub   r17.0<1;1,0>:f                   {F@4}
        mov (8|M0)               r27.0<4>:ub   r20.0<1;1,0>:f                   {F@3}
        mov (8|M0)               r28.0<4>:ub   r21.0<1;1,0>:f                   {F@2}
        mov (8|M0)               r26.0<4>:ub   r16.0<1;1,0>:f                   {F@1}
        mov (8|M0)               r26.1<4>:ub   r29.0<4;1,0>:ub                  {I@4}
        mov (8|M0)               r26.2<4>:ub   r27.0<4;1,0>:ub                  {I@4}
        mov (8|M0)               r26.3<4>:ub   r28.0<4;1,0>:ub                  {I@4}
        send.ugm (8|M0)          null     r25     r26:1   a0.0        0x22000504           {ExBSO,A@1,$2} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L688:
        join (8|M0)                          L704                                
L704:
(W)     mov (8|M0)               r127.0<1>:f   r3.0<1;1,0>:f                    {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L728:
(W)     mov (16|M0)              null<1>:ud    0xDD51B695:ud                             
(W)     mov (16|M0)              null<1>:ud    0x27700976:ud                             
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
