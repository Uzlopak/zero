// Compiled from asr_pcm16_to_f32.cl with intel_reqd_sub_group_size(16) (logical subgroup 16, one frame per lane); not hand-edited.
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
(W)     mul (1|M0)               acc0.0<1>:d   r4.3<0;1,0>:d     r2.2<0;1,0>:uw   {A@1}
(W)     mach (1|M0)              r3.0<1>:d     r4.3<0;1,0>:d     r2.1<0;1,0>:d    {$1.dst}
        add3 (16|M0)             r6.0<1>:d     r3.0<0;0>:d       r1.0<1;0>:uw      r4.0<0>:d        {I@1}
        sync.nop                             null                             {Compacted,$2.dst}
        cmp (16|M0)   (lt)f0.1   null<1>:d     r6.0<1;1,0>:ud    r5.2<0;1,0>:ud   {I@1}
(~f0.1) goto (16|M0)                         L704                  L704                
L376:
(W)     mul (8|M0)               acc0.0<1>:d   r6.0<1;1,0>:d     r5.6<0;1,0>:uw   {Compacted}
        mach (8|M0)              r8.0<1>:d     r6.0<1;1,0>:d     r5.3<0;1,0>:d    {Compacted}
(W)     mul (8|M8)               acc0.0<1>:d   r7.0<1;1,0>:d     r5.6<0;1,0>:uw  
        mach (8|M8)              r9.0<1>:d     r7.0<1;1,0>:d     r5.3<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        shl (16|M0)              r8.0<1>:d     r8.0<1;1,0>:d     1:w               {Compacted,I@2}
        add (16|M0)              r8.0<1>:d     r5.4<0;1,0>:d     r8.0<1;1,0>:d    {Compacted,I@1}
        send.ugm (16|M0)         r10      r8      null:0  a0.0        0x24200B00           {ExBSO,A@1,$3} // wr:2+0, rd:2; load.ugm.d16u32.a32.bss[a0.0]
(W)     cmp (16|M0)   (eq)f0.0   null<1>:d     r5.3<0;1,0>:d     2:w               {Compacted}
        mov (16|M0)              r12.0<1>:d    r10.0<2;1,0>:w                   {$3.dst}
(~f0.0) goto (16|M0)                         L608                  L608                
L504:
        shl (16|M0)              r16.0<1>:d    r6.0<1;1,0>:d     2:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        add3 (16|M0)             r14.0<1>:d    r5.4<0;0>:d       r16.0<1;0>:d      2:w               {I@2}
(W)     mov (1|M0)               r3.1<1>:f     0x37800000:f                               {Compacted}
        sync.nop                             null                             {Compacted,I@1}
        send.ugm (16|M0)         r18      r14     null:0  a0.0        0x24200B00           {ExBSO,$4} // wr:2+0, rd:2; load.ugm.d16u32.a32.bss[a0.0]
        add (16|M0)              r12.0<1>:d    r12.0<1;1,0>:d    r18.0<2;1,0>:w   {$4.dst}
        goto (16|M0)                         L608                  L632                
L608:
        join (16|M0)                         L632                                
L624:
(W)     mov (1|M0)               r3.1<1>:f     0x38000000:f                               {Compacted}
L632:
        join (16|M0)                         L704                                
L648:
        mov (16|M0)              r20.0<1>:f    r12.0<1;1,0>:d                   {Compacted,I@4}
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        shl (16|M0)              r22.0<1>:d    r6.0<1;1,0>:d     2:w               {Compacted}
        mul (16|M0)              r20.0<1>:f    r3.1<0;1,0>:f     r20.0<1;1,0>:f   {Compacted,F@1}
        send.ugm (16|M0)         null     r22     r20:2   a0.0        0x24000504           {ExBSO,A@1,$5} // wr:2+2, rd:0; store.ugm.d32.a32.bss[a0.0]
L704:
        join (16|M0)                         L720                                
L720:
(W)     mov (8|M0)               r127.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L744:
(W)     mov (16|M0)              null<1>:ud    0x744AB956:ud                             
(W)     mov (16|M0)              null<1>:ud    0x10723045:ud                             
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
