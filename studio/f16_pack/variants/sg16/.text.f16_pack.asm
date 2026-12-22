// As ocloc compiled it from a SIMD16 f16_pack.cl (intel_reqd_sub_group_size(16), 256 GRF). Not hand-edited.
L0:
(W)     mov (8|M0)               r255.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r255.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     and (1|M0)               r255.0<1>:uw  r0.4<0;1,0>:uw    0xFF:uw             
(W)     add (1|M0)               r255.2<1>:ud  r255.2<0;1,0>:ud  0x40:ud              {I@2}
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
(W)     send.dc0 (8|M0)          r5       r255    null:0  0x0            0x022843FD           {A@1,$2} // wr:1h+0, rd:2; oword aligned block read x4
(W)     mov (8|M0)               r2.0<1>:ud    r0.0<1;1,0>:ud                   {$0.dst}
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$1.dst}
(W)     shl (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     7:w               {Compacted,A@1}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
(W)     and (1|M0)               r3.2<1>:d     r5.4<0;1,0>:d     1:w              
(W)     mov (8|M0)               r9.0<1>:w     0x76543210:v                              
        add3 (16|M0)             r7.0<1>:d     r3.0<0;0>:d       r1.0<1;0>:uw      r4.0<0>:d        {I@4}
(W)     cmp (16|M0)   (eq)f0.1   null<1>:d     r3.2<0;1,0>:d     0:w               {I@3}
(W)     add (8|M0)               r9.8<1>:w     r9.0<1;1,0>:w     8:w               {I@3}
        shl (16|M0)              r10.0<1>:d    r7.0<1;1,0>:d     3:w               {Compacted,I@3}
(W)     add (1|M0)               r3.1<1>:d     r7.0<0;1,0>:d     -r9.0<0;1,0>:uw 
        send.ugm (16|M0)         r12      r10     null:0  a0.0        0x24401500           {ExBSO,A@2,$3} // wr:2+0, rd:4; load.ugm.d32x2.a32.bss[a0.0]
        mov (16|M0)              r16.0<1>:f    r12.0<1;1,0>:f                   {Compacted,$3.dst}
        mov (16|M0)              r18.0<1>:f    r14.0<1;1,0>:f                   {Compacted}
(f0.1)  goto (16|M0)                         L664                  L664                
L488:
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        mul (16|M0)              r20.0<1>:f    r16.0<1;1,0>:f    -1.442695e+00:f               {F@2}
        mul (16|M0)              r24.0<1>:f    r18.0<1;1,0>:f    -1.442695e+00:f               {F@2}
        math.exp (16|M0)         r22.0<1>:f    r20.0<1;1,0>:f                   {@2,$4}
        send.ugm (16|M0)         r32      r10     null:0  a0.0        0x24401500           {ExBSO,$5} // wr:2+0, rd:4; load.ugm.d32x2.a32.bss[a0.0]
        math.exp (16|M0)         r26.0<1>:f    r24.0<1;1,0>:f                   {@1,$6}
        add (16|M0)              r22.0<1>:f    r22.0<1;1,0>:f    1.0:f               {Compacted,$4.dst}
        add (16|M0)              r26.0<1>:f    r26.0<1;1,0>:f    1.0:f               {Compacted,$6.dst}
        math.inv (16|M0)         r22.0<1>:f    r22.0<1;1,0>:f                   {@2,$7}
        math.inv (16|M0)         r26.0<1>:f    r26.0<1;1,0>:f                   {@1,$8}
        mul (16|M0)              acc0.0<1>:f   r16.0<1;1,0>:f    r22.0<1;1,0>:f   {Compacted,$7.dst}
        mul (16|M0)              acc2.0<1>:f   r18.0<1;1,0>:f    r26.0<1;1,0>:f   {Compacted,$8.dst}
        mul (16|M0)              r16.0<1>:f    acc0.0<1;1,0>:f   r32.0<1;1,0>:f   {Compacted,$5.dst}
        mul (16|M0)              r18.0<1>:f    acc2.0<1;1,0>:f   r34.0<1;1,0>:f   {Compacted}
L664:
        join (16|M0)                         L680                                
L680:
(W)     and (1|M0)               r3.4<1>:d     r5.4<0;1,0>:d     2:w              
        mov (8|M0)               r36.0<1>:hf   r16.0<1;1,0>:f                   {F@2}
        mov (8|M8)               r36.8<1>:hf   r17.0<1;1,0>:f                  
        mov (8|M0)               r37.0<1>:hf   r18.0<1;1,0>:f                   {F@3}
        mov (8|M8)               r37.8<1>:hf   r19.0<1;1,0>:f                  
(W)     shl (1|M0)               r3.3<1>:d     r3.1<0;1,0>:d     2:w               {I@5}
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
(W)     cmp (16|M0)   (eq)f0.0   null<1>:d     r3.4<0;1,0>:d     0:w               {Compacted,I@3}
        mov (16|M0)              r38.0<2>:uw   r36.0<1;1,0>:uw                  {A@3}
(W)     mov (1|M0)               r5.0<1>:ud    r3.3<0;1,0>:ud                   {I@4}
        mov (16|M0)              r38.1<2>:uw   r37.0<1;1,0>:uw                  {A@1}
(W)     send.ugm (1|M0)          null     r5      r38:2   a0.0        0x2200C704           {ExBSO,A@1,$9} // wr:1+2, rd:0; store.ugm.d64x8t.a32.bss[a0.0]
(f0.0)  goto (16|M0)                         L1056                  L1056                
L880:
        mov (8|M0)               r42.0<1>:f    r37.0<1;1,0>:hf                 
        mov (8|M8)               r43.0<1>:f    r37.8<1;1,0>:hf                 
        mov (8|M0)               r40.0<1>:f    r36.0<1;1,0>:hf                 
        mov (8|M8)               r41.0<1>:f    r36.8<1;1,0>:hf                 
(W)     mov (1|M0)               a0.0<1>:ud    r6.0<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r46.0<1>:ud   r3.3<0;1,0>:ud                  
        add (16|M0)              acc0.0<1>:f   r18.0<1;1,0>:f    -r42.0<1;1,0>:f  {Compacted,F@3}
        add (16|M0)              acc2.0<1>:f   r16.0<1;1,0>:f    -r40.0<1;1,0>:f  {Compacted,F@2}
        mov (16|M0)              r47.0<2>:hf   acc0.0<1;1,0>:f                 
        mov (16|M0)              r44.0<2>:hf   acc2.0<1;1,0>:f                 
        mov (16|M0)              r44.1<2>:uw   r47.0<2;1,0>:uw                  {A@1}
(W)     send.ugm (1|M0)          null     r46     r44:2   a0.0        0x2200C704           {ExBSO,A@1,$10} // wr:1+2, rd:0; store.ugm.d64x8t.a32.bss[a0.0]
L1056:
        join (16|M0)                         L1072                                
L1072:
(W)     mov (8|M0)               r255.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
(W)     send.gtwy (1|M0)         null     r255    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L1096:
(W)     mov (16|M0)              null<1>:ud    0xD57B7829:ud                             
(W)     mov (16|M0)              null<1>:ud    0xBCF3A6CB:ud                             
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
