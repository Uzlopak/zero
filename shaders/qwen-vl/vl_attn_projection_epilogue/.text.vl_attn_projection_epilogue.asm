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
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r6.0<1;1,0>:ud    r5.2<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L688                  L688                
L368:
(W)     mul (8|M0)               acc0.0<1>:ud  r6.0<1;1,0>:ud    0x8E39:uw             
        mach (8|M0)              r9.0<1>:ud    r6.0<1;1,0>:ud    0x38E38E39:ud              {AccWrEn}
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        shr (8|M0)               r10.0<1>:ud   r9.0<1;1,0>:ud    8:w               {I@2}
        shl (8|M0)               r7.0<1>:d     r6.0<1;1,0>:d     2:w               {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r10.0<1;1,0>:d    0xFB80:uw              {I@2}
        mach (8|M0)              r10.0<1>:d    r10.0<1;1,0>:d    1073740672:d              
        send.ugm (8|M0)          r8       r7      null:0  a0.0        0x22100500           {ExBSO,A@3,$3} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    r6.0<1;1,0>:d    {Compacted,I@1}
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        shl (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    2:w               {Compacted,I@2}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r5.3<0;1,0>:d     2:w              
        send.ugm (8|M0)          r11      r10     null:0  a0.0        0x22100500           {ExBSO,A@2,$4} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$4.dst}
        add (8|M0)               r12.0<1>:f    r8.0<1;1,0>:f     r11.0<1;1,0>:f   {Compacted,$3.dst}
(~f0.1) goto (8|M0)                          L632                  L632                
L584:
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r13      r7      null:0  a0.0        0x22100500           {ExBSO,$5} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$5.dst}
        add (8|M0)               r12.0<1>:f    r12.0<1;1,0>:f    r13.0<1;1,0>:f   {Compacted,F@1}
L632:
        join (8|M0)                          L688                                
L648:
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,F@1}
        send.ugm (8|M0)          null     r7      r12:1   a0.0        0x22000504           {ExBSO,$6} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L688:
        join (8|M0)                          L704                                
L704:
(W)     mov (8|M0)               r127.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L728:
(W)     mov (8|M0)              null<1>:ud    0x99810911:ud                             
(W)     mov (8|M0)              null<1>:ud    0xDBA8AE05:ud                             
(W)     mov (8|M0)              null<1>:ud    0x0:ud                             
(W)     mov (8|M0)              null<1>:ud    0x1:ud                             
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
