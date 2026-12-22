// As ocloc compiled it: one expert per lane, SIMD8, a work-item per expert. Not hand-edited. The count-zero case branches.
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
(W)     shl (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     3:w               {Compacted,A@1}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        add3 (8|M0)              r6.0<1>:d     r3.0<0;0>:d       r1.0<1;0>:uw      r4.0<0>:d        {I@2}
        shl (8|M0)               r7.0<1>:d     r6.0<1;1,0>:d     2:w               {Compacted,I@1}
        send.ugm (8|M0)          r8       r7      null:0  a0.0        0x22100500           {ExBSO,A@1,$3} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        cmp (8|M0)    (eq)f0.0   null<1>:d     r8.0<1;1,0>:d     0:w               {Compacted,$3.dst}
(f0.0)  goto (8|M0)                          L552                  L552                
L400:
(W)     mul (8|M0)               acc0.0<1>:d   r6.0<1;1,0>:d     r5.4<0;1,0>:uw   {Compacted}
        mach (8|M0)              r9.0<1>:d     r6.0<1;1,0>:d     r5.2<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r9.0<1;1,0>:d     r8.0<1;1,0>:d    {I@2}
(W)     and (1|M0)               r3.1<1>:d     r5.3<0;1,0>:d     31:w              
        shl (8|M0)               r9.0<1>:d     acc0.0<1;1,0>:d   2:w              
        add (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     -4:w               {Compacted,I@1}
        send.ugm (8|M0)          r10      r9      null:0  a0.0        0x22100500           {ExBSO,A@1,$4} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        shr (8|M0)               r11.0<1>:ud   r10.0<1;1,0>:ud   r3.1<0;1,0>:d    {$4.dst}
        shl (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    11:w               {Compacted,I@1}
        add (8|M0)               r12.0<1>:d    r11.0<1;1,0>:d    r8.0<1;1,0>:d    {Compacted,I@1}
        goto (8|M0)                          L552                  L584                
L552:
        join (8|M0)                          L584                                
L568:
        mov (8|M0)               r12.0<1>:d    0:w                              
L584:
        join (8|M0)                          L600                                
L600:
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
(W)     mov (8|M0)               r127.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
        send.ugm (8|M0)          null     r7      r12:1   a0.0        0x22000504           {ExBSO,A@3,$5} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L656:
(W)     mov (16|M0)              null<1>:ud    0x288C42F3:ud                             
(W)     mov (16|M0)              null<1>:ud    0xA2DBBFB8:ud                             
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
