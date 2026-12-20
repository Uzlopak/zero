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
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r10.0<1;1,0>:ud   r5.2<0;1,0>:ud   {I@1}
        add (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud  r9.0<1;1,0>:ud  
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:d     r11.0<1;1,0>:d    0:w               {I@1}
(~f0.0) goto (8|M0)                          L640                  L640                
L448:
        shl (8|M0)               r12.0<1>:d    r10.0<1;1,0>:d    2:w               {Compacted}
        shr (8|M0)               r13.0<1>:ud   r10.0<1;1,0>:ud   30:w              
        shl (8|M0)               r14.0<1>:d    r11.0<1;1,0>:d    2:w               {Compacted}
        addc (8|M0)              r15.0<1>:ud   r12.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn,Compacted,I@3}
(W)     mov (2|M0)               r21.0<1>:f    r5.0<1;1,0>:f                    {Compacted}
        or (8|M0)                r14.0<1>:d    r14.0<1;1,0>:d    r13.0<1;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,F@1}
(W)     send.ugm (1|M0)          r20      r21     null:0  0x0            0x02108580           {$3} // wr:1+0, rd:1; load.ugm.d32x1t.a64
        add3 (8|M0)              r17.1<2>:ud   r16.0<1;0>:ud     r14.0<1;0>:ud     r4.7<0>:ud       {I@1}
        mov (8|M0)               r17.0<2>:d    r15.0<1;1,0>:d                  
        send.ugm (8|M0)          r19      r17     null:0  0x0            0x04100580           {A@1,$4} // wr:2+0, rd:1; load.ugm.d32.a64
(W)     add (1|M0)               r5.3<1>:f     r20.0<0;1,0>:f    -8.0:f               {Compacted,$3.dst}
        sync.nop                             null                             {Compacted,$4.dst}
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   r19.0<1;1,0>:f    r5.3<0;1,0>:f    {Compacted,F@1}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   4.0:f               {Compacted}
        mul (8|M0)               r22.0<1>:f    acc0.0<1;1,0>:f   0.25:f               {Compacted}
        send.ugm (8|M0)          null     r17     r22:1   0x0            0x04000584           {A@1,$5} // wr:2+1, rd:0; store.ugm.d32.a64
L640:
        join (8|M0)                          L656                                
L656:
(W)     mov (8|M0)               r127.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L680:
(W)     mov (16|M0)              null<1>:ud    0xFE646569:ud                             
(W)     mov (16|M0)              null<1>:ud    0xC690649D:ud                             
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
