// vec4: compiler output of a .cl copying four words a lane (vload4 and vstore), not hand-edited.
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
        shl (8|M0)               r7.0<1>:d     r6.0<1;1,0>:d     2:w               {Compacted,I@1}
        add (8|M0)               r8.0<1>:d     r7.0<1;1,0>:d     3:w               {Compacted,I@1}
        sync.nop                             null                             {Compacted,$2.dst}
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r8.0<1;1,0>:ud    r5.0<0;1,0>:ud   {I@1}
(f0.1)  goto (8|M0)                          L632                  L632                
L384:
        cmp (8|M0)    (ne)f1.0   null<1>:d     r7.0<1;1,0>:d     -4:w              
(f1.0)  cmp (8|M0)    (lt)f1.0   null<1>:ud    r7.0<1;1,0>:ud    r5.0<0;1,0>:ud  
(~f1.0) goto (8|M0)                          L632                  L752                
L432:
        add (8|M0)               r9.0<1>:d     r7.0<1;1,0>:d     4:w               {Compacted}
        sel (8|M0)    (lt)f0.0   r10.0<1>:ud   r5.0<0;1,0>:ud    r9.0<1;1,0>:ud   {Compacted,I@1}
L448:
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        shl (8|M0)               r11.0<1>:d    r7.0<1;1,0>:d     2:w               {Compacted}
        add (8|M0)               acc0.0<1>:d   r5.1<0;1,0>:d     r7.0<1;1,0>:d   
        add (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     1:w               {Compacted}
        send.ugm (8|M0)          r12      r11     null:0  a0.0        0x22100500           {ExBSO,A@3,$4} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.3<0;1,0>:d                    {A@1}
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r7.0<1;1,0>:ud    r10.0<1;1,0>:ud  {I@2}
        shl (8|M0)               r13.0<1>:d    acc0.0<1;1,0>:d   2:w               {$3.src}
        sync.nop                             null                             {Compacted,$4.dst}
        send.ugm (8|M0)          null     r13     r12:1   a0.0        0x22000504           {ExBSO,A@1,$3} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
(f0.0)  goto.b (8|M0)                        L600                  L448                
L600:
        join (8|M0)                          L632                                
L616:
        goto (8|M0)                          L632                  L752                
L632:
        join (8|M0)                          L752                                
L648:
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        shl (8|M0)               r14.0<1>:d    r6.0<1;1,0>:d     4:w               {Compacted}
        add (8|M0)               acc0.0<1>:d   r5.1<0;1,0>:d     r7.0<1;1,0>:d   
        send.ugm (8|M0)          r15      r14     null:0  a0.0        0x22403500           {ExBSO,A@2,$5} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.3<0;1,0>:d                    {A@1}
        shl (8|M0)               r19.0<1>:d    acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r19     r15:4   a0.0        0x22003504           {ExBSO,A@1,$5} // wr:1+4, rd:0; store.ugm.d32x4.a32.bss[a0.0]
L752:
        join (8|M0)                          L768                                
L768:
(W)     mov (8|M0)               r127.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L792:
(W)     mov (16|M0)              null<1>:ud    0xF98C4C1D:ud                             
(W)     mov (16|M0)              null<1>:ud    0xAF57F1D3:ud                             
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
