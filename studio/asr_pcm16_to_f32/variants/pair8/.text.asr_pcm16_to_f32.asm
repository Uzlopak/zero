// Compiled from a throwaway .cl with intel_reqd_sub_group_size(8), two frames per work item (grid halves); not hand-edited.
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
        add3 (8|M0)              r6.0<1>:d     r3.0<0;0>:d       r1.0<1;0>:uw      r4.0<0>:d        {I@1}
        shl (8|M0)               r7.0<1>:d     r6.0<1;1,0>:d     1:w               {Compacted,I@1}
        sync.nop                             null                             {Compacted,$2.dst}
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r7.0<1;1,0>:ud    r5.2<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L968                  L968                
L384:
(W)     mul (8|M0)               acc0.0<1>:d   r7.0<1;1,0>:d     r5.6<0;1,0>:uw   {Compacted}
        mach (8|M0)              r8.0<1>:d     r7.0<1;1,0>:d     r5.3<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        shl (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     1:w               {Compacted,I@2}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r5.3<0;1,0>:d     2:w              
        add (8|M0)               r8.0<1>:d     r5.4<0;1,0>:d     r8.0<1;1,0>:d    {Compacted,I@2}
        send.ugm (8|M0)          r9       r8      null:0  a0.0        0x22100B00           {ExBSO,A@1,$3} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        mov (8|M0)               r10.0<1>:d    r9.0<2;1,0>:w                    {$3.dst}
(~f1.0) goto (8|M0)                          L600                  L600                
L496:
        shl (8|M0)               r12.0<1>:d    r6.0<1;1,0>:d     3:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        add3 (8|M0)              r11.0<1>:d    r5.4<0;0>:d       r12.0<1;0>:d      2:w               {I@2}
(W)     mov (1|M0)               r3.1<1>:f     0x37800000:f                               {Compacted}
        sync.nop                             null                             {Compacted,I@1}
        send.ugm (8|M0)          r13      r11     null:0  a0.0        0x22100B00           {ExBSO,$4} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        add (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    r13.0<2;1,0>:w   {$4.dst}
        goto (8|M0)                          L600                  L624                
L600:
        join (8|M0)                          L624                                
L616:
(W)     mov (1|M0)               r3.1<1>:f     0x38000000:f                               {Compacted}
L624:
        join (8|M0)                          L968                                
L640:
        add (8|M0)               r15.0<1>:d    r7.0<1;1,0>:d     1:w               {Compacted}
        mov (8|M0)               r14.0<1>:f    r10.0<1;1,0>:d                   {Compacted,I@5}
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r15.0<1;1,0>:ud   r5.2<0;1,0>:ud   {I@2}
        shl (8|M0)               r16.0<1>:d    r6.0<1;1,0>:d     3:w               {Compacted}
        mul (8|M0)               r14.0<1>:f    r3.1<0;1,0>:f     r14.0<1;1,0>:f   {Compacted,F@1}
        send.ugm (8|M0)          null     r16     r14:1   a0.0        0x22000504           {ExBSO,A@1,$5} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
(~f0.0) goto (8|M0)                          L968                  L968                
L736:
(W)     mul (8|M0)               acc0.0<1>:d   r15.0<1;1,0>:d    r5.6<0;1,0>:uw   {Compacted}
        mach (8|M0)              r17.0<1>:d    r15.0<1;1,0>:d    r5.3<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        shl (8|M0)               r17.0<1>:d    r17.0<1;1,0>:d    1:w               {Compacted,I@2}
        add (8|M0)               r17.0<1>:d    r5.4<0;1,0>:d     r17.0<1;1,0>:d   {Compacted,I@1}
        send.ugm (8|M0)          r18      r17     null:0  a0.0        0x22100B00           {ExBSO,A@1,$6} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        mov (8|M0)               r19.0<1>:d    r18.0<2;1,0>:w                   {$6.dst}
(~f1.0) goto (8|M0)                          L896                  L896                
L832:
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        add3 (8|M0)              r20.0<1>:d    r5.4<0;0>:d       r16.0<1;0>:d      6:w              
        send.ugm (8|M0)          r21      r20     null:0  a0.0        0x22100B00           {ExBSO,A@1,$7} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        add (8|M0)               r19.0<1>:d    r19.0<1;1,0>:d    r21.0<2;1,0>:w   {$7.dst}
L896:
        join (8|M0)                          L968                                
L912:
        mov (8|M0)               r22.0<1>:f    r19.0<1;1,0>:d                   {Compacted,I@2}
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        shl (8|M0)               r23.0<1>:d    r15.0<1;1,0>:d    2:w               {Compacted}
        mul (8|M0)               r22.0<1>:f    r3.1<0;1,0>:f     r22.0<1;1,0>:f   {Compacted,F@1}
        send.ugm (8|M0)          null     r23     r22:1   a0.0        0x22000504           {ExBSO,A@1,$8} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L968:
        join (8|M0)                          L984                                
L984:
(W)     mov (8|M0)               r127.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L1008:
(W)     mov (16|M0)              null<1>:ud    0xFF4D4532:ud                             
(W)     mov (16|M0)              null<1>:ud    0x72F65727:ud                             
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
