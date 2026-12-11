L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     and (1|M0)               r127.0<1>:uw  r0.4<0;1,0>:uw    0xFF:uw             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x40:ud              {I@2}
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
(W)     send.dc0 (8|M0)          r5       r127    null:0  0x0            0x022843FD           {A@1,$2} // wr:1h+0, rd:2; oword aligned block read x4
(W)     mov (8|M0)               r2.0<1>:ud    r0.0<1;1,0>:ud                   {$0.dst}
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$1.dst}
(W)     shl (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     7:w               {Compacted,A@1}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        add3 (8|M0)              r7.0<1>:d     r3.0<0;0>:d       r1.0<1;0>:uw      r4.0<0>:d        {I@2}
(W)     and (1|M0)               r3.2<1>:d     r5.4<0;1,0>:d     1:w              
        shl (8|M0)               r8.0<1>:d     r7.0<1;1,0>:d     3:w               {Compacted,I@2}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r3.2<0;1,0>:d     0:w               {I@2}
        send.ugm (8|M0)          r9       r8      null:0  a0.0        0x22201500           {ExBSO,A@2,$3} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
(W)     mov (8|M0)               r5.0<1>:w     0x76543210:v                              
(W)     add (1|M0)               r3.1<1>:d     r7.0<0;1,0>:d     -r5.0<0;1,0>:uw  {I@1}
        mov (8|M0)               r11.0<1>:f    r9.0<1;1,0>:f                    {Compacted,$3.dst}
        mov (8|M0)               r12.0<1>:f    r10.0<1;1,0>:f                   {Compacted}
(f0.1)  goto (8|M0)                          L648                  L648                
L472:
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        mul (8|M0)               r13.0<1>:f    r11.0<1;1,0>:f    -1.442695e+00:f               {F@2}
        mul (8|M0)               r15.0<1>:f    r12.0<1;1,0>:f    -1.442695e+00:f               {F@2}
        math.exp (8|M0)          r14.0<1>:f    r13.0<1;1,0>:f                   {@2,$4}
        send.ugm (8|M0)          r17      r8      null:0  a0.0        0x22201500           {ExBSO,$5} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        math.exp (8|M0)          r16.0<1>:f    r15.0<1;1,0>:f                   {@1,$6}
        add (8|M0)               r14.0<1>:f    r14.0<1;1,0>:f    1.0:f               {Compacted,$4.dst}
        add (8|M0)               r16.0<1>:f    r16.0<1;1,0>:f    1.0:f               {Compacted,$6.dst}
        math.inv (8|M0)          r14.0<1>:f    r14.0<1;1,0>:f                   {@2,$7}
        math.inv (8|M0)          r16.0<1>:f    r16.0<1;1,0>:f                   {@1,$8}
        mul (8|M0)               acc0.0<1>:f   r11.0<1;1,0>:f    r14.0<1;1,0>:f   {Compacted,$7.dst}
        mul (8|M0)               acc1.0<1>:f   r12.0<1;1,0>:f    r16.0<1;1,0>:f   {Compacted,$8.dst}
        mul (8|M0)               r11.0<1>:f    acc0.0<1;1,0>:f   r17.0<1;1,0>:f   {Compacted,$5.dst}
        mul (8|M0)               r12.0<1>:f    acc1.0<1;1,0>:f   r18.0<1;1,0>:f   {Compacted}
L648:
        join (8|M0)                          L664                                
L664:
(W)     and (1|M0)               r3.4<1>:d     r5.4<0;1,0>:d     2:w              
        mov (8|M0)               r19.0<1>:hf   r11.0<1;1,0>:f                   {F@2}
        mov (8|M0)               r20.0<1>:hf   r12.0<1;1,0>:f                   {F@2}
(W)     shl (1|M0)               r3.3<1>:d     r3.1<0;1,0>:d     2:w               {I@5}
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r3.4<0;1,0>:d     0:w               {I@3}
        mov (8|M0)               r21.0<2>:uw   r19.0<1;1,0>:uw                  {F@2}
(W)     mov (1|M0)               r22.0<1>:ud   r3.3<0;1,0>:ud                   {I@4}
        mov (8|M0)               r21.1<2>:uw   r20.0<1;1,0>:uw                  {F@1}
(W)     send.ugm (1|M0)          null     r22     r21:1   a0.0        0x2200B704           {ExBSO,A@1,$9} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(f0.0)  goto (8|M0)                          L1000                  L1000                
L840:
        mov (8|M0)               acc0.0<1>:f   r20.0<1;1,0>:hf                 
        mov (8|M0)               acc1.0<1>:f   r19.0<1;1,0>:hf                 
        add (8|M0)               r24.0<1>:f    r12.0<1;1,0>:f    -acc0.0<1;1,0>:f
(W)     mov (1|M0)               a0.0<1>:ud    r6.0<0;1,0>:d                    {A@1}
        add (8|M0)               r23.0<1>:f    r11.0<1;1,0>:f    -acc1.0<1;1,0>:f
        mov (8|M0)               r27.0<2>:hf   r24.0<1;1,0>:f                   {F@2}
(W)     mov (1|M0)               r26.0<1>:ud   r3.3<0;1,0>:ud                  
        mov (8|M0)               r25.0<2>:hf   r23.0<1;1,0>:f                   {F@2}
        mov (8|M0)               r25.1<2>:uw   r27.0<2;1,0>:uw                  {A@1}
(W)     send.ugm (1|M0)          null     r26     r25:1   a0.0        0x2200B704           {ExBSO,A@1,$10} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
L1000:
        join (8|M0)                          L1016                                
L1016:
(W)     mov (8|M0)               r127.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L1040:
(W)     mov (16|M0)              null<1>:ud    0xF42A0FEC:ud                             
(W)     mov (16|M0)              null<1>:ud    0xDFCE2367:ud                             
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
