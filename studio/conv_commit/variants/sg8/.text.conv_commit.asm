// Variant sg8: ocloc dump of the shipped conv_commit .cl recompiled with intel_reqd_sub_group_size(8) (SIMD8 logical subgroups), same 128-wide group. Not hand-edited.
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
        sync.nop                             null                             {Compacted,$2.dst}
(W)     addc (1|M0)              r10.0<1>:ud   r5.0<0;1,0>:ud    0x4:ud              {AccWrEn,A@1}
        sync.nop                             null                             {Compacted,$1.dst}
(W)     shl (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     7:w               {Compacted,I@3}
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r12.0<2>:f    r10.0<0;1,0>:f                   {Compacted,I@3}
(W)     add (1|M0)               r12.1<2>:ud   r11.0<0;1,0>:ud   r5.1<0;1,0>:ud   {I@1}
        add3 (8|M0)              r9.0<1>:d     r3.0<0;0>:d       r1.0<1;0>:uw      r4.0<0>:d       
(W)     send.ugm (1|M0)          r13      r12     null:0  0x0            0x02108580           {A@1,$3} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r13.0<0;1,0>:d    0:w               {$3.dst}
(~f0.1) cmp (8|M0)    (ge)f0.1   null<1>:ud    r9.0<1;1,0>:ud    r5.2<0;1,0>:ud   {I@2}
(f0.1)  goto (8|M0)                          L1000                  L1000                
L448:
        mul (8|M0)               r14.0<1>:d    r9.0<1;1,0>:d     3:w               {Compacted}
(W)     mov (1|M0)               r3.1<1>:d     r4.6<0;1,0>:d                   
        add (8|M0)               r16.0<1>:d    r14.0<1;1,0>:d    1:w               {Compacted,I@2}
(W)     mov (1|M0)               r3.2<1>:d     r4.7<0;1,0>:d                   
        shl (8|M0)               r15.0<1>:d    r16.0<1;1,0>:d    2:w               {Compacted,I@2}
        shr (8|M0)               r16.0<1>:ud   r16.0<1;1,0>:ud   30:w              
        addc (8|M0)              r17.0<1>:ud   r15.0<1;1,0>:ud   r3.1<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        shl (8|M0)               r24.0<1>:d    r9.0<1;1,0>:d     2:w               {Compacted}
        mov (8|M0)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        shr (8|M0)               r26.0<1>:ud   r9.0<1;1,0>:ud    30:w              
        add3 (8|M0)              r18.1<2>:ud   r22.0<1;0>:ud     r16.0<1;0>:ud     r3.2<0>:ud       {I@2}
        mov (8|M0)               r18.0<2>:d    r17.0<1;1,0>:d                  
        addc (8|M0)              r25.0<1>:ud   r24.0<1;1,0>:ud   r4.4<0;1,0>:ud   {AccWrEn,Compacted}
        send.ugm (8|M0)          r20      r18     null:0  0x0            0x04201580           {A@2,$4} // wr:2+0, rd:2; load.ugm.d32x2.a64
(W)     shl (1|M0)               r3.3<1>:d     r5.2<0;1,0>:d     2:w              
(W)     shr (1|M0)               r4.3<1>:ud    r5.2<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r3.4<1>:d     0:w                              
        add3 (8|M0)              r27.0<1>:ud   acc0.0<1;0>:ud    r26.0<1;0>:ud     r4.5<0>:ud      
        mov (8|M0)               r23.0<1>:f    r20.0<1;1,0>:f                   {Compacted,$4.dst}
        mov (8|M0)               r28.0<1>:f    r23.0<1;1,0>:f                   {Compacted,F@1}
        mov (8|M0)               r23.0<1>:f    r21.0<1;1,0>:f                   {Compacted}
L704:
        mov (8|M0)               r29.0<2>:d    r25.0<1;1,0>:d                   {I@5}
        mov (8|M0)               r29.1<2>:d    r27.0<1;1,0>:d                   {I@2}
(W)     add (1|M0)               r3.4<1>:d     r3.4<0;1,0>:d     1:w              
        send.ugm (8|M0)          r32      r29     null:0  0x0            0x04100580           {A@2,$5} // wr:2+0, rd:1; load.ugm.d32.a64
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r3.4<0;1,0>:ud    r13.0<0;1,0>:ud  {I@1}
        addc (8|M0)              r31.0<1>:ud   r25.0<1;1,0>:ud   r3.3<0;1,0>:ud   {AccWrEn,Compacted}
        mov (8|M0)               r6.0<1>:f     r28.0<1;1,0>:f                   {Compacted,F@2}
        add3 (8|M0)              r27.0<1>:ud   acc0.0<1;0>:ud    r27.0<1;0>:ud     r4.3<0>:ud      
        mov (8|M0)               r8.0<1>:f     r32.0<1;1,0>:f                   {Compacted,$5.dst}
(~f0.0) goto (8|M0)                          L888                  L888                
L840:
        mov (8|M0)               r25.0<1>:d    r31.0<1;1,0>:d                   {I@3}
        mov (8|M0)               r28.0<1>:f    r23.0<1;1,0>:f                   {Compacted,F@3}
        mov (8|M0)               r23.0<1>:f    r32.0<1;1,0>:f                   {Compacted}
(W)     jmpi                                 L704                                
L888:
        join (8|M0)                          L1000                                
L904:
        shl (8|M0)               r33.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted}
        shr (8|M0)               r40.0<1>:ud   r14.0<1;1,0>:ud   30:w              
        addc (8|M0)              r34.0<1>:ud   r33.0<1;1,0>:ud   r3.1<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               r7.0<1>:f     r23.0<1;1,0>:f                   {Compacted,F@1}
        mov (8|M0)               r35.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r36.1<2>:ud   r35.0<1;0>:ud     r40.0<1;0>:ud     r3.2<0>:ud       {I@1}
        mov (8|M0)               r36.0<2>:d    r34.0<1;1,0>:d                  
        send.ugm (8|M0)          null     r36     r6:3    0x0            0x04002584           {A@1,$6} // wr:2+3, rd:0; store.ugm.d32x3.a64
L1000:
        join (8|M0)                          L1016                                
L1016:
(W)     mov (8|M0)               r127.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L1040:
(W)     mov (16|M0)              null<1>:ud    0x2284DB12:ud                             
(W)     mov (16|M0)              null<1>:ud    0x9E0C89BA:ud                             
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
