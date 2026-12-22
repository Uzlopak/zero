// As ocloc compiled a float4 build (each lane copies 4 columns with d32x4 block sends; grid x is hidden / 512). Not hand-edited.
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
        sync.nop                             null                             {Compacted,$2.dst}
(W)     mov (2|M0)               r5.0<1>:ud    r5.2<1;1,0>:ud                   {A@1}
(W)     mov (1|M0)               a0.0<1>:ud    r6.0<0;1,0>:d                    {A@1}
(W)     send.ugm (1|M0)          r3       r5      null:0  0x0            0x02108580           {A@2,$1} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     add (1|M0)               r3.1<1>:d     r3.0<0;1,0>:d     r2.6<0;1,0>:d    {$1.dst}
(W)     shl (1|M0)               r3.2<1>:d     r3.1<0;1,0>:d     4:w               {I@1}
(W)     add (1|M0)               r7.0<1>:ud    r3.2<0;1,0>:d     12:w               {I@1}
(W)     send.ugm (1|M0)          r8       r7      null:0  a0.0        0x22108500           {ExBSO,A@1,$3} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     mov (1|M0)               r3.3<1>:d     r8.0<0;1,0>:d                    {$3.dst}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r3.3<0;1,0>:d     0:w               {I@1}
(f1.0)  goto (8|M0)                          L864                  L864                
L464:
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r5.5<0;1,0>:d     0:w              
(f0.1)  goto (8|M0)                          L864                  L864                
L496:
(W)     add (1|M0)               r3.5<1>:d     r3.3<0;1,0>:d     268435455:d              
(W)     shr (1|M0)               r3.6<1>:ud    r5.4<0;1,0>:ud    2:w              
(W)     shl (1|M0)               r3.4<1>:d     r2.1<0;1,0>:d     7:w              
        mov (8|M0)               r9.0<1>:d     r1.0<1;1,0>:uw                  
(W)     mul (1|M0)               acc0.0<1>:d   r3.5<0;1,0>:d     r3.12<0;1,0>:uw  {I@3}
        add (8|M0)               r9.0<1>:d     r3.4<0;1,0>:d     r9.0<1;1,0>:d    {Compacted,I@2}
(W)     mach (1|M0)              r12.0<1>:d    r3.5<0;1,0>:d     r3.6<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
        add3 (8|M0)              r10.0<1>:d    r12.0<0;0>:d      r9.0<1;0>:d       r4.0<0>:d        {I@2}
(W)     mul (1|M0)               acc0.0<1>:d   r2.6<0;1,0>:d     r5.10<0;1,0>:uw 
        shl (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    4:w               {Compacted,I@2}
(W)     mov (1|M0)               r3.7<1>:d     0:w                              
        send.ugm (8|M0)          r13      r10     null:0  a0.0        0x22403500           {ExBSO,A@2,$4} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(W)     mach (1|M0)              r11.0<1>:d    r2.6<0;1,0>:d     r5.5<0;1,0>:d   
L704:
(W)     add (1|M0)               r4.3<1>:d     r11.0<0;1,0>:d    r3.7<0;1,0>:d    {I@1}
(W)     add (1|M0)               r3.7<1>:d     r3.7<0;1,0>:d     1:w              
(W)     mul (1|M0)               acc0.0<1>:d   r4.3<0;1,0>:d     r3.12<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r17.0<1>:d    r4.3<0;1,0>:d     r3.6<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r3.7<0;1,0>:ud    r5.5<0;1,0>:ud   {I@4}
        add3 (8|M0)              acc0.0<1>:d   r17.0<0;0>:d      r9.0<1;0>:d       r4.0<0>:d        {I@3}
        shl (8|M0)               r18.0<1>:d    acc0.0<1;1,0>:d   4:w               {$4.src}
        send.ugm (8|M0)          null     r18     r13:4   a0.0        0x22003504           {ExBSO,A@1,$4} // wr:1+4, rd:0; store.ugm.d32x4.a32.bss[a0.0]
(f0.0)  goto.b (8|M0)                        L864                  L704                
L864:
        join (8|M0)                          L880                                
L880:
(W)     mov (8|M0)               r127.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L904:
(W)     mov (16|M0)              null<1>:ud    0x8767CFA8:ud                             
(W)     mov (16|M0)              null<1>:ud    0x4316258:ud                             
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
