// Variant grf256: ocloc dump of the shipped conv_commit .cl with -cl-intel-256-GRF-per-thread. Not hand-edited.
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
        sync.nop                             null                             {Compacted,$2.dst}
(W)     addc (1|M0)              r14.0<1>:ud   r5.0<0;1,0>:ud    0x4:ud              {AccWrEn,A@1}
        sync.nop                             null                             {Compacted,$1.dst}
(W)     shl (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     7:w               {Compacted,I@3}
(W)     mov (1|M0)               r15.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r16.0<2>:f    r14.0<0;1,0>:f                   {Compacted,I@3}
        add3 (16|M0)             r12.0<1>:d    r3.0<0;0>:d       r1.0<1;0>:uw      r4.0<0>:d        {I@2}
(W)     add (1|M0)               r16.1<2>:ud   r15.0<0;1,0>:ud   r5.1<0;1,0>:ud   {I@2}
(W)     send.ugm (1|M0)          r17      r16     null:0  0x0            0x02108580           {A@1,$3} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     cmp (16|M0)   (eq)f0.1   null<1>:d     r17.0<0;1,0>:d    0:w               {$3.dst}
(~f0.1) cmp (16|M0)   (ge)f0.1   null<1>:d     r12.0<1;1,0>:ud   r5.2<0;1,0>:ud  
(f0.1)  goto (16|M0)                         L1216                  L1216                
L448:
        mul (16|M0)              r18.0<1>:d    r12.0<1;1,0>:d    3:w               {Compacted}
(W)     mov (1|M0)               r3.1<1>:d     r4.6<0;1,0>:d                   
(W)     mov (1|M0)               r3.2<1>:d     r4.7<0;1,0>:d                   
        shl (16|M0)              r38.0<1>:d    r12.0<1;1,0>:d    2:w               {Compacted}
        add (16|M0)              r20.0<1>:d    r18.0<1;1,0>:d    1:w               {Compacted,I@4}
        shr (16|M0)              r42.0<1>:ud   r12.0<1;1,0>:ud   30:w              
(W)     shl (1|M0)               r3.3<1>:d     r5.2<0;1,0>:d     2:w              
        shl (16|M0)              r22.0<1>:d    r20.0<1;1,0>:d    2:w               {Compacted,I@3}
        shr (16|M0)              r20.0<1>:ud   r20.0<1;1,0>:ud   30:w              
(W)     shr (1|M0)               r4.3<1>:ud    r5.2<0;1,0>:ud    30:w              
        addc (8|M0)              r24.0<1>:ud   r22.0<1;1,0>:ud   r3.1<0;1,0>:ud   {AccWrEn,Compacted,I@3}
(W)     mov (1|M0)               r3.4<1>:d     0:w                              
        mov (8|M0)               r26.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r25.0<1>:ud   r23.0<1;1,0>:ud   r3.1<0;1,0>:ud   {AccWrEn}
        add3 (8|M0)              r28.1<2>:ud   r26.0<1;0>:ud     r20.0<1;0>:ud     r3.2<0>:ud       {I@2}
        mov (8|M8)               r27.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r28.0<2>:d    r24.0<1;1,0>:d                  
        addc (8|M0)              r40.0<1>:ud   r38.0<1;1,0>:ud   r4.4<0;1,0>:ud   {AccWrEn,Compacted}
        add3 (8|M8)              r30.1<2>:ud   r27.0<1;0>:ud     r21.0<1;0>:ud     r3.2<0>:ud       {I@3}
        mov (8|M8)               r30.0<2>:d    r25.0<1;1,0>:d                  
        add3 (8|M0)              r46.0<1>:ud   acc0.0<1;0>:ud    r42.0<1;0>:ud     r4.5<0>:ud      
        addc (8|M8)              r41.0<1>:ud   r39.0<1;1,0>:ud   r4.4<0;1,0>:ud   {AccWrEn}
        send.ugm (16|M0)         r32      r28     null:0  0x0            0x08401580           {A@3,$4} // wr:4+0, rd:4; load.ugm.d32x2.a64
        add3 (8|M8)              r47.0<1>:ud   acc0.0<1;0>:ud    r43.0<1;0>:ud     r4.5<0>:ud      
        mov (16|M0)              r36.0<1>:f    r32.0<1;1,0>:f                   {Compacted,$4.dst}
        mov (16|M0)              r44.0<1>:f    r36.0<1;1,0>:f                   {Compacted,F@1}
        mov (16|M0)              r36.0<1>:f    r34.0<1;1,0>:f                   {Compacted}
L792:
        mov (8|M0)               r48.0<2>:d    r40.0<1;1,0>:d                  
        mov (8|M8)               r50.0<2>:d    r41.0<1;1,0>:d                   {I@3}
        mov (8|M0)               r48.1<2>:d    r46.0<1;1,0>:d                  
        mov (8|M8)               r50.1<2>:d    r47.0<1;1,0>:d                   {I@4}
(W)     add (1|M0)               r3.4<1>:d     r3.4<0;1,0>:d     1:w              
        addc (8|M0)              r52.0<1>:ud   r40.0<1;1,0>:ud   r3.3<0;1,0>:ud   {AccWrEn,Compacted}
        mov (16|M0)              r6.0<1>:f     r44.0<1;1,0>:f                   {Compacted,F@2}
        send.ugm (16|M0)         r54      r48     null:0  0x0            0x08200580           {A@3,$5} // wr:4+0, rd:2; load.ugm.d32.a64
(W)     cmp (16|M0)   (lt)f0.0   null<1>:d     r3.4<0;1,0>:ud    r17.0<0;1,0>:ud  {I@2}
        add3 (8|M0)              r46.0<1>:ud   acc0.0<1;0>:ud    r46.0<1;0>:ud     r4.3<0>:ud      
        addc (8|M8)              r53.0<1>:ud   r41.0<1;1,0>:ud   r3.3<0;1,0>:ud   {AccWrEn}
        add3 (8|M8)              r47.0<1>:ud   acc0.0<1;0>:ud    r47.0<1;0>:ud     r4.3<0>:ud      
        mov (16|M0)              r10.0<1>:f    r54.0<1;1,0>:f                   {Compacted,$5.dst}
(~f0.0) goto (16|M0)                         L1048                  L1048                
L992:
        mov (16|M0)              r44.0<1>:ud   r36.0<1;1,0>:ud                  {A@2}
        mov (16|M0)              r40.0<1>:d    r52.0<1;1,0>:d                   {I@4}
        mov (16|M0)              r36.0<1>:f    r54.0<1;1,0>:f                   {Compacted,I@2}
(W)     jmpi                                 L792                                
L1048:
        join (16|M0)                         L1216                                
L1064:
        shl (16|M0)              r56.0<1>:d    r18.0<1;1,0>:d    2:w               {Compacted}
        shr (16|M0)              r60.0<1>:ud   r18.0<1;1,0>:ud   30:w              
        mov (16|M0)              r8.0<1>:f     r36.0<1;1,0>:f                   {Compacted,F@1}
        addc (8|M0)              r58.0<1>:ud   r56.0<1;1,0>:ud   r3.1<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               r66.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r59.0<1>:ud   r57.0<1;1,0>:ud   r3.1<0;1,0>:ud   {AccWrEn}
        add3 (8|M0)              r62.1<2>:ud   r66.0<1;0>:ud     r60.0<1;0>:ud     r3.2<0>:ud       {I@2}
        mov (8|M8)               r67.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r62.0<2>:d    r58.0<1;1,0>:d                  
        add3 (8|M8)              r64.1<2>:ud   r67.0<1;0>:ud     r61.0<1;0>:ud     r3.2<0>:ud       {I@2}
        mov (8|M8)               r64.0<2>:d    r59.0<1;1,0>:d                  
        send.ugm (16|M0)         null     r62     r6:6    0x0            0x08002584           {A@1,$6} // wr:4+6, rd:0; store.ugm.d32x3.a64
L1216:
        join (16|M0)                         L1232                                
L1232:
(W)     mov (8|M0)               r255.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
(W)     send.gtwy (1|M0)         null     r255    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L1256:
(W)     mov (16|M0)              null<1>:ud    0x698C31DF:ud                             
(W)     mov (16|M0)              null<1>:ud    0x7AA53F52:ud                             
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
