// vec2: each lane handles 2 consecutive floats with 64-bit ugm loads and stores (load/store.ugm.d32x2), bias index in float2 units.
// Not hand-edited: ocloc disasm of a throwaway float2 .cl (same signature, FP_CONTRACT OFF, empty ze-options). Requires count % 2 == 0.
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
        shl (8|M0)               r7.0<1>:d     r6.0<1;1,0>:d     1:w               {Compacted,I@1}
        sync.nop                             null                             {Compacted,$2.dst}
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r7.0<1;1,0>:ud    r5.2<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L720                  L720                
L376:
(W)     mul (8|M0)               acc0.0<1>:ud  r6.0<1;1,0>:ud    0x8E39:uw             
        mach (8|M0)              r11.0<1>:ud   r6.0<1;1,0>:ud    0x38E38E39:ud              {AccWrEn}
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        shr (8|M0)               r12.0<1>:ud   r11.0<1;1,0>:ud   7:w               {I@2}
        shl (8|M0)               r8.0<1>:d     r6.0<1;1,0>:d     3:w               {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r12.0<1;1,0>:d    0xFDC0:uw              {I@2}
        mach (8|M0)              r12.0<1>:d    r12.0<1;1,0>:d    536870336:d              
        send.ugm (8|M0)          r9       r8      null:0  a0.0        0x22201500           {ExBSO,A@3,$3} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        add (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    r6.0<1;1,0>:d    {Compacted,I@1}
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        shl (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    3:w               {Compacted,I@2}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r5.3<0;1,0>:d     2:w              
        send.ugm (8|M0)          r13      r12     null:0  a0.0        0x22201500           {ExBSO,A@2,$4} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$4.dst}
        add (8|M0)               r15.0<1>:f    r9.0<1;1,0>:f     r13.0<1;1,0>:f   {Compacted,$3.dst}
        add (8|M0)               r16.0<1>:f    r10.0<1;1,0>:f    r14.0<1;1,0>:f   {Compacted}
(~f0.1) goto (8|M0)                          L656                  L656                
L600:
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r17      r8      null:0  a0.0        0x22201500           {ExBSO,$5} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$5.dst}
        add (8|M0)               r15.0<1>:f    r15.0<1;1,0>:f    r17.0<1;1,0>:f   {Compacted,F@2}
        add (8|M0)               r16.0<1>:f    r16.0<1;1,0>:f    r18.0<1;1,0>:f   {Compacted,F@2}
L656:
        join (8|M0)                          L720                                
L672:
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        mov (8|M0)               r19.0<1>:f    r15.0<1;1,0>:f                   {Compacted,F@2}
        mov (8|M0)               r20.0<1>:f    r16.0<1;1,0>:f                   {Compacted,F@2}
        send.ugm (8|M0)          null     r8      r19:2   a0.0        0x22001504           {ExBSO,A@1,$6} // wr:1+2, rd:0; store.ugm.d32x2.a32.bss[a0.0]
L720:
        join (8|M0)                          L736                                
L736:
(W)     mov (8|M0)               r127.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L760:
(W)     mov (16|M0)              null<1>:ud    0xA475328D:ud                             
(W)     mov (16|M0)              null<1>:ud    0x48EB17AA:ud                             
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
