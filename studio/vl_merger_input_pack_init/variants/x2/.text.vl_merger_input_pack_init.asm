// x2: ocloc compile of a throwaway .cl (not hand-edited). Two words per lane: one 16-byte load (load.ugm.d32x4), two dword stores, guards for an odd word count.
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
(W)     shl (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     8:w               {Compacted,A@1}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     mov (1|M0)               a0.0<1>:ud    r5.3<0;1,0>:d                    {A@1}
        add3 (8|M0)              r6.0<1>:d     r3.0<0;0>:d       r1.0<1;0>:uw      r4.0<0>:d        {I@2}
        shl (8|M0)               r8.0<1>:d     r6.0<1;1,0>:d     4:w               {Compacted,I@1}
        shl (8|M0)               r7.0<1>:d     r6.0<1;1,0>:d     1:w               {Compacted}
        send.ugm (8|M0)          r9       r8      null:0  a0.0        0x22403500           {ExBSO,A@2,$3} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r7.0<1;1,0>:ud    r5.2<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L504                  L504                
L416:
        mov (8|M0)               r20.0<2>:hf   r10.0<1;1,0>:f                   {$3.dst}
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        mov (8|M0)               r14.0<2>:hf   r9.0<1;1,0>:f                   
        shl (8|M0)               r13.0<1>:d    r6.0<1;1,0>:d     3:w               {Compacted}
        mov (8|M0)               r14.1<2>:uw   r20.0<2;1,0>:uw                  {A@1}
        send.ugm (8|M0)          null     r13     r14:1   a0.0        0x22000504           {ExBSO,A@1,$4} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L504:
        join (8|M0)                          L520                                
L520:
        add (8|M0)               r15.0<1>:d    r7.0<1;1,0>:d     1:w               {Compacted}
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r15.0<1;1,0>:ud   r5.2<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L648                  L648                
L560:
        mov (8|M0)               r21.0<2>:hf   r12.0<1;1,0>:f                   {$3.dst}
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        mov (8|M0)               r17.0<2>:hf   r11.0<1;1,0>:f                  
        shl (8|M0)               r16.0<1>:d    r15.0<1;1,0>:d    2:w               {Compacted}
        mov (8|M0)               r17.1<2>:uw   r21.0<2;1,0>:uw                  {A@1}
        send.ugm (8|M0)          null     r16     r17:1   a0.0        0x22000504           {ExBSO,A@1,$5} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L648:
        join (8|M0)                          L664                                
L664:
        cmp (8|M0)    (eq)f0.0   null<1>:d     r7.0<1;1,0>:d     0:w               {Compacted}
(~f0.0) goto (8|M0)                          L728                  L728                
L688:
(W)     mov (2|M0)               r18.0<1>:f    r5.0<1;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r19.0<1>:d    1:w                              
(W)     send.ugm (1|M0)          null     r18     r19:1   0x0            0x02008584           {A@1,$6} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L728:
        join (8|M0)                          L744                                
L744:
(W)     mov (8|M0)               r127.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L768:
(W)     mov (16|M0)              null<1>:ud    0x2BCA9825:ud                             
(W)     mov (16|M0)              null<1>:ud    0xD3866D72:ud                             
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
