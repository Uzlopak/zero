L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x022843FD           {A@1,$0} // wr:1h+0, rd:2; oword aligned block read x4
(W)     mov (8|M0)               r4.0<1>:ud    r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     shl (1|M0)               r3.2<1>:d     r4.1<0;1,0>:d     3:w               {A@1}
        mov (8|M0)               r6.8<1>:w     0x76543210:v                              
        add (8|M0)               r5.0<1>:d     r3.2<0;1,0>:d     r6.8<1;1,0>:w    {I@1}
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r5.0<1;1,0>:ud    r2.0<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L720                  L720                
L192:
(W)     mul (1|M0)               acc0.0<1>:d   r4.7<0;1,0>:d     r2.2<0;1,0>:uw  
(W)     mach (1|M0)              r6.0<1>:d     r4.7<0;1,0>:d     r2.1<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r3.3<1>:d     r6.0<0;1,0>:d     r4.6<0;1,0>:d    {I@2}
(W)     shl (1|M0)               r3.4<1>:d     r4.7<0;1,0>:d     2:w              
(W)     mul (1|M0)               acc0.0<1>:d   r3.3<0;1,0>:d     r2.0<0;1,0>:uw   {Compacted,I@2}
(W)     mach (1|M0)              r7.0<1>:d     r3.3<0;1,0>:d     r2.0<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               r9.0<1>:ud    r3.4<0;1,0>:d                    {I@3}
        add (8|M0)               acc0.0<1>:d   r7.0<0;1,0>:d     r5.0<1;1,0>:d    {I@2}
(W)     shr (1|M0)               r3.5<1>:ud    r4.7<0;1,0>:ud    4:w              
        shl (8|M0)               r8.0<1>:d     acc0.0<1;1,0>:d   2:w              
(W)     add (1|M0)               r3.6<1>:d     r4.6<0;1,0>:d     1:w              
        add (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     r2.4<0;1,0>:d    {Compacted,I@2}
(W)     mul (1|M0)               acc0.0<1>:d   r3.5<0;1,0>:d     r2.6<0;1,0>:uw  
        send.ugm (8|M0)          r10      r8      null:0  a0.0        0x22100500           {ExBSO,A@2,$1} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
(W)     mach (1|M0)              r14.0<1>:d    r3.5<0;1,0>:d     r2.3<0;1,0>:d   
(W)     mul (1|M0)               acc0.0<1>:d   r3.6<0;1,0>:d     r2.4<0;1,0>:uw  
(W)     mach (1|M0)              r16.0<1>:d    r3.6<0;1,0>:d     r2.2<0;1,0>:d   
(W)     send.ugm (1|M0)          r12      r9      null:0  a0.0        0x22108500           {ExBSO,$2} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.7<0;1,0>:d                    {A@1}
        add3 (8|M0)              acc0.0<1>:d   r14.0<0;0>:d      r16.0<0;0>:d      r5.0<1>:d        {I@2}
(W)     shl (1|M0)               r3.7<1>:d     r4.7<0;1,0>:d     1:w              
        shl (8|M0)               r15.0<1>:d    acc0.0<1;1,0>:d   5:w              
(W)     send.ugm (1|M0)          r11      r9      null:0  a0.0        0x22108500           {ExBSO,$3} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
        sync.allrd                           ($2,$3)                
(W)     and (1|M0)               r9.1<1>:d     r3.7<0;1,0>:d     30:w               {I@2}
        add (8|M0)               acc0.0<1>:d   r2.5<0;1,0>:d     r15.0<1;1,0>:d   {I@2}
(W)     mov (1|M0)               a0.0<1>:ud    r3.1<0;1,0>:d                    {A@1}
        add3 (8|M0)              r18.0<1>:d    acc0.0<1;0>:d     r9.1<0;0>:d       32:w               {I@3}
        sync.allwr                           ($2,$3)                
        mad (8|M0)               r13.0<1>:f    r11.0<0;0>:f      r10.0<1;0>:f      r12.0<0>:f       {Compacted,$1.dst}
        mov (8|M0)               r17.0<1>:hf   r13.0<1;1,0>:f                   {F@1}
        mov (8|M0)               r19.0<1>:ud   r17.0<1;1,0>:uw                  {F@1}
        send.ugm (8|M0)          null     r18     r19:1   a0.0        0x22000B04           {ExBSO,A@1,$4} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L720:
        join (8|M0)                          L736                                
L736:
(W)     mov (8|M0)               r127.0<1>:f   r4.0<1;1,0>:f                    {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L760:
(W)     mov (16|M0)              null<1>:ud    0xA67609D5:ud                             
(W)     mov (16|M0)              null<1>:ud    0x23335CE5:ud                             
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
