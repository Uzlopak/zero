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
(W)     mul (1|M0)               acc0.0<1>:d   r4.3<0;1,0>:d     r2.2<0;1,0>:uw   {A@1}
(W)     mach (1|M0)              r3.0<1>:d     r4.3<0;1,0>:d     r2.1<0;1,0>:d    {$1.dst}
        add3 (8|M0)              r6.0<1>:d     r3.0<0;0>:d       r1.0<1;0>:uw      r4.0<0>:d        {I@1}
        sync.nop                             null                             {Compacted,$2.dst}
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r6.0<1;1,0>:ud    r5.2<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L848                  L848                
L376:
(W)     mul (8|M0)               acc0.0<1>:d   r6.0<1;1,0>:d     r5.6<0;1,0>:uw   {Compacted}
        mach (8|M0)              r8.0<1>:d     r6.0<1;1,0>:d     r5.3<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               r3.1<1>:d     r4.6<0;1,0>:d                   
        shl (8|M0)               r7.0<1>:d     r8.0<1;1,0>:d     1:w               {Compacted,I@2}
(W)     mov (1|M0)               r3.2<1>:d     r4.7<0;1,0>:d                   
        addc (8|M0)              r9.0<1>:ud    r7.0<1;1,0>:ud    r3.1<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    31:w              
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r5.3<0;1,0>:d     2:w              
        add3 (8|M0)              r10.1<2>:ud   r14.0<1;0>:ud     r8.0<1;0>:ud      r3.2<0>:ud       {I@2}
        mov (8|M0)               r10.0<2>:d    r9.0<1;1,0>:d                   
        send.ugm (8|M0)          r12      r10     null:0  0x0            0x04100B80           {A@1,$3} // wr:2+0, rd:1; load.ugm.d16u32.a64
        mov (8|M0)               r13.0<1>:d    r12.0<2;1,0>:w                   {$3.dst}
(~f0.0) goto (8|M0)                          L704                  L704                
L560:
        shl (8|M0)               r16.0<1>:d    r6.0<1;1,0>:d     1:w               {Compacted}
(W)     mov (1|M0)               r3.3<1>:f     0x37800000:f                               {Compacted}
        add (8|M0)               r16.0<1>:d    r16.0<1;1,0>:d    1:w               {Compacted,I@1}
        shl (8|M0)               r15.0<1>:d    r16.0<1;1,0>:d    1:w               {Compacted,I@1}
        shr (8|M0)               r16.0<1>:ud   r16.0<1;1,0>:ud   31:w              
        addc (8|M0)              r17.0<1>:ud   r15.0<1;1,0>:ud   r3.1<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r18.1<2>:ud   r22.0<1;0>:ud     r16.0<1;0>:ud     r3.2<0>:ud       {I@1}
        mov (8|M0)               r18.0<2>:d    r17.0<1;1,0>:d                  
        send.ugm (8|M0)          r20      r18     null:0  0x0            0x04100B80           {A@1,$4} // wr:2+0, rd:1; load.ugm.d16u32.a64
        add (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    r20.0<2;1,0>:w   {$4.dst}
        goto (8|M0)                          L704                  L728                
L704:
        join (8|M0)                          L728                                
L720:
(W)     mov (1|M0)               r3.3<1>:f     0x38000000:f                               {Compacted}
L728:
        join (8|M0)                          L848                                
L744:
        shl (8|M0)               r23.0<1>:d    r6.0<1;1,0>:d     2:w               {Compacted}
        mov (8|M0)               r21.0<1>:f    r13.0<1;1,0>:d                   {Compacted,I@5}
        addc (8|M0)              r24.0<1>:ud   r23.0<1;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@1}
        shr (8|M0)               r26.0<1>:ud   r6.0<1;1,0>:ud    30:w              
        mov (8|M0)               r28.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mul (8|M0)               r21.0<1>:f    r3.3<0;1,0>:f     r21.0<1;1,0>:f   {Compacted,F@1}
        add3 (8|M0)              r29.1<2>:ud   r28.0<1;0>:ud     r26.0<1;0>:ud     r5.1<0>:ud       {I@1}
        mov (8|M0)               r29.0<2>:d    r24.0<1;1,0>:d                  
        send.ugm (8|M0)          null     r29     r21:1   0x0            0x04000584           {A@1,$5} // wr:2+1, rd:0; store.ugm.d32.a64
L848:
        join (8|M0)                          L864                                
L864:
(W)     mov (8|M0)               r127.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L888:
(W)     mov (16|M0)              null<1>:ud    0xA2DFF606:ud                             
(W)     mov (16|M0)              null<1>:ud    0x489C7D0:ud                             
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
