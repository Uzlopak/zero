// Variant grf256: ocloc output of a throwaway .cl (logical subgroup 16, 256 GRF, or four values a thread); not hand-edited.
L0:
(W)     mov (8|M0)               r255.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r255.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     and (1|M0)               r255.0<1>:uw  r0.4<0;1,0>:uw    0xFF:uw             
(W)     add (1|M0)               r255.2<1>:ud  r255.2<0;1,0>:ud  0x20:ud              {I@2}
(W)     add (1|M0)               r255.2<1>:ud  r255.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     mad (1|M0)               r255.2<1>:ud  r255.2<0;0>:ud    r255.0<0;0>:uw    0x60:uw              {I@1}
(W)     mov (8|M0)               r4.0<1>:ud    r1.0<1;1,0>:ud                  
(W)     send.dc0 (8|M0)          r1       r255    null:0  0x0            0x022843FD           {A@1,$0} // wr:1h+0, rd:2; oword aligned block read x4
(W)     add (1|M0)               r255.2<1>:ud  r255.2<0;1,0>:ud  0x40:uw              {$0.src}
(W)     send.dc0 (8|M0)          r3       r255    null:0  0x0            0x021842FD           {A@1,$1} // wr:1h+0, rd:1; oword aligned block read x2
        nop                    
        nop                    
(W)     mov (8|M0)               r255.0<1>:ud  0x0:ud                              {$1.src}
(W)     and (1|M0)               r255.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r255.2<1>:ud  r255.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r5       r255    null:0  0x0            0x021842FD           {A@1,$2} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r2.0<1>:ud    r0.0<1;1,0>:ud                   {$0.dst}
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$1.dst}
(W)     shl (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     8:w               {Compacted,A@1}
        add3 (8|M0)              r6.0<1>:d     r3.0<0;0>:d       r1.0<1;0>:uw      r4.0<0>:d        {I@1}
        sync.nop                             null                             {Compacted,$2.dst}
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r6.0<1;1,0>:ud    r5.2<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L576                  L576                
L368:
        shl (8|M0)               r7.0<1>:d     r6.0<1;1,0>:d     2:w               {Compacted}
(W)     mov (1|M0)               a0.2<1>:ud    r5.3<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        and (8|M0)               r9.0<1>:d     r7.0<1;1,0>:d     8188:w               {I@3}
        send.ugm (8|M0)          r8       r7      null:0  a0.2        0x22100500           {ExBSO,$3} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r10      r9      null:0  a0.0        0x22100500           {ExBSO,A@1,$4} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$4.dst}
        add (8|M0)               r11.0<1>:f    r8.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,$3.dst}
        cmp (8|M0)    (eq)f0.1   null<1>:f     (abs)r11.0<1;1,0>:f  inf:f            {F@1}
        send.ugm (8|M0)          null     r7      r11:1   a0.2        0x22000504           {ExBSO,$5} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.2]
(~f0.1) cmp (8|M0)    (ne)f0.1   null<1>:f     (abs)r11.0<1;1,0>:f  (abs)r11.0<1;1,0>:f
(~f0.1) goto (8|M0)                          L576                  L576                
L536:
(W)     mov (2|M0)               r12.0<1>:f    r5.0<1;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r14.0<1>:d    0:w                              
(W)     send.ugm (1|M0)          null     r12     r14:1   0x0            0x04000598           {A@1,$6} // wr:2+1, rd:0; atomic_and.ugm.d32.a64
L576:
        join (8|M0)                          L592                                
L592:
(W)     mov (8|M0)               r255.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
(W)     send.gtwy (1|M0)         null     r255    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L616:
(W)     mov (16|M0)              null<1>:ud    0x9D29CF1C:ud                             
(W)     mov (16|M0)              null<1>:ud    0x197DC938:ud                             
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
