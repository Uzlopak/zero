// As ocloc compiled it: one expert per lane, SIMD16 (16 experts a group), not hand-edited. The count-zero case branches.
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
(W)     shl (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     4:w               {Compacted,A@1}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        add3 (16|M0)             r6.0<1>:d     r3.0<0;0>:d       r1.0<1;0>:uw      r4.0<0>:d        {I@2}
        shl (16|M0)              r8.0<1>:d     r6.0<1;1,0>:d     2:w               {Compacted,I@1}
        send.ugm (16|M0)         r10      r8      null:0  a0.0        0x24200500           {ExBSO,A@1,$3} // wr:2+0, rd:2; load.ugm.d32.a32.bss[a0.0]
        cmp (16|M0)   (eq)f0.0   null<1>:d     r10.0<1;1,0>:d    0:w               {Compacted,$3.dst}
(f0.0)  goto (16|M0)                         L568                  L568                
L400:
(W)     mul (8|M0)               acc0.0<1>:d   r6.0<1;1,0>:d     r5.4<0;1,0>:uw   {Compacted}
        mach (8|M0)              r12.0<1>:d    r6.0<1;1,0>:d     r5.2<0;1,0>:d    {Compacted}
(W)     mul (8|M8)               acc0.0<1>:d   r7.0<1;1,0>:d     r5.4<0;1,0>:uw  
        mach (8|M8)              r13.0<1>:d    r7.0<1;1,0>:d     r5.2<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        add (16|M0)              r12.0<1>:d    r12.0<1;1,0>:d    r10.0<1;1,0>:d   {Compacted,I@2}
        shl (16|M0)              r12.0<1>:d    r12.0<1;1,0>:d    2:w               {Compacted,I@1}
        add (16|M0)              r12.0<1>:d    r12.0<1;1,0>:d    -4:w               {Compacted,I@1}
        send.ugm (16|M0)         r14      r12     null:0  a0.0        0x24200500           {ExBSO,A@1,$4} // wr:2+0, rd:2; load.ugm.d32.a32.bss[a0.0]
(W)     and (1|M0)               r3.1<1>:d     r5.3<0;1,0>:d     31:w              
        sync.nop                             null                             {Compacted,$4.dst}
        shr (16|M0)              r16.0<1>:ud   r14.0<1;1,0>:ud   r3.1<0;1,0>:d    {I@1}
        shl (16|M0)              r16.0<1>:d    r16.0<1;1,0>:d    11:w               {Compacted,I@1}
        add (16|M0)              r18.0<1>:d    r16.0<1;1,0>:d    r10.0<1;1,0>:d   {Compacted,I@1}
        goto (16|M0)                         L568                  L600                
L568:
        join (16|M0)                         L600                                
L584:
        mov (16|M0)              r18.0<1>:d    0:w                              
L600:
        join (16|M0)                         L616                                
L616:
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
(W)     mov (8|M0)               r127.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
        send.ugm (16|M0)         null     r8      r18:2   a0.0        0x24000504           {ExBSO,A@3,$5} // wr:2+2, rd:0; store.ugm.d32.a32.bss[a0.0]
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L672:
(W)     mov (16|M0)              null<1>:ud    0xFDACD2AC:ud                             
(W)     mov (16|M0)              null<1>:ud    0x971CC70:ud                             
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
