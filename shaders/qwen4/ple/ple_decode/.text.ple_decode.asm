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
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r6.0<1;1,0>:ud    r5.0<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L720                  L720                
L368:
        shr (8|M0)               r7.0<1>:ud    r6.0<1;1,0>:ud    5:w              
        and (8|M0)               r15.0<1>:d    r6.0<1;1,0>:d     31:w               {Compacted}
        mul (8|M0)               acc0.0<1>:ud  r7.0<1;1,0>:ud    0x22:uw              {I@2}
        mach (8|M0)              r11.0<1>:ud   r7.0<1;1,0>:ud    0x22:ud              {AccWrEn,Compacted}
        shl (8|M0)               r25.0<1>:d    r6.0<1;1,0>:d     2:w               {Compacted}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        shr (8|M0)               r26.0<1>:ud   r6.0<1;1,0>:ud    30:w              
        addc (8|M0)              r8.0<1>:ud    r10.0<1;1,0>:ud   r4.4<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        add3 (8|M0)              r9.0<1>:ud    acc0.0<1;0>:ud    r11.0<1;0>:ud     r4.5<0>:ud      
        addc (8|M0)              r16.0<1>:ud   r8.0<1;1,0>:ud    r15.0<1;1,0>:ud  {AccWrEn,Compacted,I@2}
        mov (8|M0)               r12.0<2>:d    r8.0<1;1,0>:d                   
        add (8|M0)               r17.0<1>:ud   acc0.0<1;1,0>:ud  r9.0<1;1,0>:ud   {I@3}
        addc (8|M0)              r18.0<1>:ud   r16.0<1;1,0>:ud   0x2:ud              {AccWrEn,Compacted,I@3}
        mov (8|M0)               r12.1<2>:d    r9.0<1;1,0>:d                   
        mov (8|M0)               r19.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        send.ugm (8|M0)          r14      r12     null:0  0x0            0x04100B80           {A@2,$3} // wr:2+0, rd:1; load.ugm.d16u32.a64
        add (8|M0)               r20.1<2>:ud   r19.0<1;1,0>:ud   r17.0<1;1,0>:ud  {Compacted,I@1}
        mov (8|M0)               r20.0<2>:d    r18.0<1;1,0>:d                  
        addc (8|M0)              r27.0<1>:ud   r25.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn,Compacted}
        send.ugm (8|M0)          r22      r20     null:0  0x0            0x04100980           {A@2,$4} // wr:2+0, rd:1; load.ugm.d8u32.a64
        mov (8|M0)               r28.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r29.1<2>:ud   r28.0<1;0>:ud     r26.0<1;0>:ud     r4.7<0>:ud       {I@1}
        mov (8|M0)               r29.0<2>:d    r27.0<1;1,0>:d                  
        mov (8|M0)               r31.0<1>:uw   r14.0<2;1,0>:uw                  {$3.dst}
        mov (8|M0)               acc0.0<1>:f   r31.0<1;1,0>:hf                  {I@1}
        mov (8|M0)               r24.0<1>:f    r22.0<4;1,0>:b                   {$4.dst}
        mul (8|M0)               r23.0<1>:f    acc0.0<1;1,0>:f   r24.0<1;1,0>:f   {Compacted,F@1}
        send.ugm (8|M0)          null     r29     r23:1   0x0            0x04000584           {A@1,$5} // wr:2+1, rd:0; store.ugm.d32.a64
L720:
        join (8|M0)                          L736                                
L736:
(W)     mov (8|M0)               r127.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L760:
(W)     mov (16|M0)              null<1>:ud    0x8B5AA9EB:ud                             
(W)     mov (16|M0)              null<1>:ud    0xBAC6F8F6:ud                             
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
