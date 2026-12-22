// read_bw variant simd8: ocloc compile of a throwaway .cl with intel_reqd_sub_group_size(8) and the same grid-stride loop; not hand-edited.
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
(W)     shl (1|M0)               r4.3<1>:d     r2.1<0;1,0>:d     7:w               {A@1}
        mov (8|M0)               r8.0<1>:d     r1.0<1;1,0>:uw                  
        sync.nop                             null                             {Compacted,$1.dst}
        add3 (8|M0)              r3.0<1>:d     r4.3<0;0>:d       r8.0<1;0>:d       r4.0<0>:d        {I@1}
        sync.nop                             null                             {Compacted,$2.dst}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r3.0<1;1,0>:ud    r5.0<0;1,0>:ud   {I@1}
(f1.0)  goto (8|M0)                          L448                  L448                
L384:
        mov (8|M0)               r6.0<1>:ud    0x0:ud                             
        mov (8|M0)               r7.0<1>:ud    0x0:ud                             
        mov (8|M0)               r9.0<1>:f     0.0:f                               {Compacted}
        mov (8|M0)               r10.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L448                  L632                
L448:
        join (8|M0)                          L632                                
L464:
        mov (8|M0)               r10.0<1>:ud   0x0:ud                              {F@1}
        mov (8|M0)               r9.0<1>:ud    0x0:ud                             
        mov (8|M0)               r7.0<1>:f     0.0:f                               {Compacted,I@5}
        mov (8|M0)               r6.0<1>:f     0.0:f                               {Compacted}
L512:
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        shl (8|M0)               r11.0<1>:d    r3.0<1;1,0>:d     4:w               {Compacted}
        add (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     r5.1<0;1,0>:d    {Compacted}
        send.ugm (8|M0)          r12      r11     null:0  a0.0        0x22403500           {ExBSO,A@2,$3} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r3.0<1;1,0>:ud    r5.0<0;1,0>:ud   {I@1}
        sync.nop                             null                             {Compacted,$3.dst}
        add (8|M0)               r6.0<1>:f     r6.0<1;1,0>:f     r12.0<1;1,0>:f   {Compacted,F@1}
        add (8|M0)               r7.0<1>:f     r7.0<1;1,0>:f     r13.0<1;1,0>:f   {Compacted}
        add (8|M0)               r9.0<1>:f     r9.0<1;1,0>:f     r14.0<1;1,0>:f   {Compacted}
        add (8|M0)               r10.0<1>:f    r10.0<1;1,0>:f    r15.0<1;1,0>:f   {Compacted}
(f0.1)  goto.b (8|M0)                        L632                  L512                
L632:
        join (8|M0)                          L648                                
L648:
        add (8|M0)               acc0.0<1>:f   r6.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,F@3}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted,F@3}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted,F@3}
        cmp (8|M0)    (eq)f0.0   null<1>:f     acc0.0<1;1,0>:f   123456.0:f              
(~f0.0) goto (8|M0)                          L792                  L792                
L704:
        add (8|M0)               acc0.0<1>:d   r4.0<0;1,0>:d     r8.0<1;1,0>:d    {A@1}
(W)     shl (1|M0)               r4.4<1>:d     r2.1<0;1,0>:d     9:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        shl (8|M0)               r17.0<1>:d    acc0.0<1;1,0>:d   2:w              
        add (8|M0)               r17.0<1>:d    r17.0<1;1,0>:d    r4.4<0;1,0>:d    {Compacted,I@1}
        send.ugm (8|M0)          null     r17     r6:1    a0.0        0x22000504           {ExBSO,A@1,$4} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L792:
        join (8|M0)                          L808                                
L808:
(W)     mov (8|M0)               r127.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L832:
(W)     mov (16|M0)              null<1>:ud    0xF1E6807C:ud                             
(W)     mov (16|M0)              null<1>:ud    0x2E600268:ud                             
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
