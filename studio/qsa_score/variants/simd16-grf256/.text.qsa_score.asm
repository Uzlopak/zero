// As ocloc compiled it from a scratch .cl: SIMD16 subgroups with 256 GRF, two blocks a subgroup iteration (lanes 0-7 and 8-15), lane sums by an xor butterfly 4, 2, 1. Not hand-edited.
L0:
(W)     mov (8|M0)               r255.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r255.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r255.2<1>:ud  r255.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r255    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r224.0<1>:ud  r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     mov (1|M0)               r225.3<1>:d   r224.7<0;1,0>:d                  {A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     shl (1|M0)               r2.5<1>:d     r225.3<0;1,0>:d   2:w               {I@1}
(W)     shl (1|M0)               r2.6<1>:d     r2.5<0;1,0>:d     2:w               {I@1}
(W)     shr (1|M0)               r3.0<1>:ud    r2.5<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r4.0<1>:ud    r2.6<0;1,0>:ud    r1.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r4.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r6.1<2>:ud    r5.0<0;0>:ud      r3.0<0;0>:ud      r1.7<0>:ud       {I@1}
(W)     send.ugm (1|M0)          r7       r6      null:0  0x0            0x02108580           {A@1,$1} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     add (1|M0)               r8.0<1>:d     r7.0<0;1,0>:d     1:w               {Compacted,$1.dst}
(W)     shr (1|M0)               r225.0<1>:ud  r8.0<0;1,0>:ud    2:w               {I@1}
(W)     cmp (16|M0)   (gt)f1.0   null<1>:d     r225.0<0;1,0>:ud  r2.0<0;1,0>:ud   {I@1}
(~f1.0) goto (16|M0)                         L5440                  L5440                
L288:
(W)     mov (8|M0)               r3.0<1>:w     0x76543210:v                              
(W)     shl (1|M0)               r2.5<1>:d     r225.3<0;1,0>:d   7:w              
(W)     mov (1|M0)               r225.2<1>:d   r1.4<0;1,0>:d                   
(W)     mov (1|M0)               r225.1<1>:d   r1.5<0;1,0>:d                   
(W)     add (8|M0)               r3.8<1>:w     r3.0<1;1,0>:w     8:w               {I@4}
(W)     shl (1|M0)               r2.6<1>:d     r2.5<0;1,0>:d     4:w               {I@4}
(W)     shr (1|M0)               r4.0<1>:ud    r2.5<0;1,0>:ud    28:w              
(W)     shl (1|M0)               r2.5<1>:d     r224.1<0;1,0>:d   4:w              
        mov (16|M0)              r214.0<1>:d   r3.0<1;1,0>:uw                   {I@4}
(W)     addc (1|M0)              r5.0<1>:ud    r2.6<0;1,0>:ud    r1.0<0;1,0>:ud   {AccWrEn,I@4}
(W)     shl (1|M0)               r2.6<1>:d     r224.8<0;1,0>:ub  1:w              
        and (16|M0)              r216.0<1>:d   r214.0<1;1,0>:d   7:w               {Compacted,I@3}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r2.0<1>:d     r2.5<0;1,0>:d     r2.6<0;1,0>:d    {I@3}
        shl (16|M0)              r8.0<1>:d     r216.0<1;1,0>:d   4:w               {Compacted,I@3}
(W)     add3 (1|M0)              r5.1<1>:ud    r6.0<0;0>:ud      r4.0<0;0>:ud      r1.1<0>:ud       {I@3}
        or (16|M0)               r6.0<1>:d     r214.0<1;1,0>:d   24:w               {Compacted}
        addc (8|M0)              r248.0<1>:ud  r5.0<0;1,0>:ud    r8.0<1;1,0>:ud   {AccWrEn,Compacted,I@3}
(W)     cmp (16|M0)   (lt)f0.1   null<1>:d     r2.0<0;1,0>:ud    r225.0<0;1,0>:ud
        shl (16|M0)              r10.0<1>:d    r6.0<1;1,0>:d     4:w               {Compacted,I@3}
        add (8|M0)               r246.0<1>:ud  acc0.0<1;1,0>:ud  r5.1<0;1,0>:ud  
        addc (8|M8)              r249.0<1>:ud  r5.0<0;1,0>:ud    r9.0<1;1,0>:ud   {AccWrEn}
        shl (16|M0)              r6.0<1>:d     r214.0<1;1,0>:d   4:w               {Compacted}
        add (8|M8)               r247.0<1>:ud  acc0.0<1;1,0>:ud  r5.1<0;1,0>:ud  
        addc (8|M0)              r14.0<1>:ud   r248.0<1;1,0>:ud  0x80:ud              {AccWrEn,Compacted,I@7}
        or (16|M0)               r8.0<1>:d     r6.0<1;1,0>:d     896:w               {Compacted,I@3}
        add (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud  r246.0<1;1,0>:ud
        addc (8|M8)              r15.0<1>:ud   r249.0<1;1,0>:ud  0x80:ud              {AccWrEn}
        add (8|M8)               r13.0<1>:ud   acc0.0<1;1,0>:ud  r247.0<1;1,0>:ud {I@5}
        addc (8|M0)              r18.0<1>:ud   r248.0<1;1,0>:ud  0x100:ud              {AccWrEn,Compacted}
        add (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud  r246.0<1;1,0>:ud
        addc (8|M8)              r19.0<1>:ud   r249.0<1;1,0>:ud  0x100:ud              {AccWrEn}
        add (8|M8)               r17.0<1>:ud   acc0.0<1;1,0>:ud  r247.0<1;1,0>:ud
        addc (8|M0)              r22.0<1>:ud   r5.0<0;1,0>:ud    r10.0<1;1,0>:ud  {AccWrEn,Compacted}
        add (8|M0)               r20.0<1>:ud   acc0.0<1;1,0>:ud  r5.1<0;1,0>:ud  
        addc (8|M8)              r23.0<1>:ud   r5.0<0;1,0>:ud    r11.0<1;1,0>:ud  {AccWrEn}
        add (8|M8)               r21.0<1>:ud   acc0.0<1;1,0>:ud  r5.1<0;1,0>:ud  
        addc (8|M0)              r26.0<1>:ud   r248.0<1;1,0>:ud  0x200:ud              {AccWrEn,Compacted}
        add (8|M0)               r24.0<1>:ud   acc0.0<1;1,0>:ud  r246.0<1;1,0>:ud
        addc (8|M8)              r27.0<1>:ud   r249.0<1;1,0>:ud  0x200:ud              {AccWrEn}
        add (8|M8)               r25.0<1>:ud   acc0.0<1;1,0>:ud  r247.0<1;1,0>:ud
        addc (8|M0)              r30.0<1>:ud   r248.0<1;1,0>:ud  0x280:ud              {AccWrEn,Compacted}
        add (8|M0)               r28.0<1>:ud   acc0.0<1;1,0>:ud  r246.0<1;1,0>:ud
        addc (8|M8)              r31.0<1>:ud   r249.0<1;1,0>:ud  0x280:ud              {AccWrEn}
        add (8|M8)               r29.0<1>:ud   acc0.0<1;1,0>:ud  r247.0<1;1,0>:ud
        addc (8|M0)              r34.0<1>:ud   r248.0<1;1,0>:ud  0x300:ud              {AccWrEn,Compacted}
        add (8|M0)               r32.0<1>:ud   acc0.0<1;1,0>:ud  r246.0<1;1,0>:ud
        addc (8|M8)              r35.0<1>:ud   r249.0<1;1,0>:ud  0x300:ud              {AccWrEn}
        add (8|M8)               r33.0<1>:ud   acc0.0<1;1,0>:ud  r247.0<1;1,0>:ud
        addc (8|M0)              r38.0<1>:ud   r5.0<0;1,0>:ud    r8.0<1;1,0>:ud   {AccWrEn,Compacted}
        add (8|M0)               r36.0<1>:ud   acc0.0<1;1,0>:ud  r5.1<0;1,0>:ud  
        addc (8|M8)              r39.0<1>:ud   r5.0<0;1,0>:ud    r9.0<1;1,0>:ud   {AccWrEn}
        or (16|M0)               r8.0<1>:d     r6.0<1;1,0>:d     1408:w               {Compacted}
        add (8|M8)               r37.0<1>:ud   acc0.0<1;1,0>:ud  r5.1<0;1,0>:ud  
        addc (8|M0)              r42.0<1>:ud   r248.0<1;1,0>:ud  0x400:ud              {AccWrEn,Compacted}
        add (8|M0)               r40.0<1>:ud   acc0.0<1;1,0>:ud  r246.0<1;1,0>:ud
        addc (8|M8)              r43.0<1>:ud   r249.0<1;1,0>:ud  0x400:ud              {AccWrEn}
        add (8|M8)               r41.0<1>:ud   acc0.0<1;1,0>:ud  r247.0<1;1,0>:ud
        addc (8|M0)              r46.0<1>:ud   r248.0<1;1,0>:ud  0x480:ud              {AccWrEn,Compacted}
        add (8|M0)               r44.0<1>:ud   acc0.0<1;1,0>:ud  r246.0<1;1,0>:ud
        addc (8|M8)              r47.0<1>:ud   r249.0<1;1,0>:ud  0x480:ud              {AccWrEn}
        add (8|M8)               r45.0<1>:ud   acc0.0<1;1,0>:ud  r247.0<1;1,0>:ud
        addc (8|M0)              r244.0<1>:ud  r248.0<1;1,0>:ud  0x500:ud              {AccWrEn,Compacted}
        add (8|M0)               r242.0<1>:ud  acc0.0<1;1,0>:ud  r246.0<1;1,0>:ud
        addc (8|M8)              r245.0<1>:ud  r249.0<1;1,0>:ud  0x500:ud              {AccWrEn}
        add (8|M8)               r243.0<1>:ud  acc0.0<1;1,0>:ud  r247.0<1;1,0>:ud
        addc (8|M0)              r240.0<1>:ud  r5.0<0;1,0>:ud    r8.0<1;1,0>:ud   {AccWrEn,Compacted}
        add (8|M0)               r238.0<1>:ud  acc0.0<1;1,0>:ud  r5.1<0;1,0>:ud  
        addc (8|M8)              r241.0<1>:ud  r5.0<0;1,0>:ud    r9.0<1;1,0>:ud   {AccWrEn}
        or (16|M0)               r8.0<1>:d     r6.0<1;1,0>:d     1920:w               {Compacted}
        add (8|M8)               r239.0<1>:ud  acc0.0<1;1,0>:ud  r5.1<0;1,0>:ud  
        addc (8|M0)              r236.0<1>:ud  r248.0<1;1,0>:ud  0x600:ud              {AccWrEn,Compacted}
        add (8|M0)               r234.0<1>:ud  acc0.0<1;1,0>:ud  r246.0<1;1,0>:ud
        addc (8|M8)              r237.0<1>:ud  r249.0<1;1,0>:ud  0x600:ud              {AccWrEn}
        add (8|M8)               r235.0<1>:ud  acc0.0<1;1,0>:ud  r247.0<1;1,0>:ud
        addc (8|M0)              r232.0<1>:ud  r248.0<1;1,0>:ud  0x680:ud              {AccWrEn,Compacted}
        add (8|M0)               r230.0<1>:ud  acc0.0<1;1,0>:ud  r246.0<1;1,0>:ud
        addc (8|M8)              r233.0<1>:ud  r249.0<1;1,0>:ud  0x680:ud              {AccWrEn}
        add (8|M8)               r231.0<1>:ud  acc0.0<1;1,0>:ud  r247.0<1;1,0>:ud
        addc (8|M0)              r228.0<1>:ud  r248.0<1;1,0>:ud  0x700:ud              {AccWrEn,Compacted}
        add (8|M0)               r226.0<1>:ud  acc0.0<1;1,0>:ud  r246.0<1;1,0>:ud
        addc (8|M8)              r229.0<1>:ud  r249.0<1;1,0>:ud  0x700:ud              {AccWrEn}
        add (8|M8)               r227.0<1>:ud  acc0.0<1;1,0>:ud  r247.0<1;1,0>:ud
        addc (8|M0)              r222.0<1>:ud  r5.0<0;1,0>:ud    r8.0<1;1,0>:ud   {AccWrEn,Compacted}
        add (8|M0)               r220.0<1>:ud  acc0.0<1;1,0>:ud  r5.1<0;1,0>:ud  
        addc (8|M8)              r223.0<1>:ud  r5.0<0;1,0>:ud    r9.0<1;1,0>:ud   {AccWrEn}
        add (8|M8)               r221.0<1>:ud  acc0.0<1;1,0>:ud  r5.1<0;1,0>:ud  
(~f0.1) goto (16|M0)                         L5440                  L5440                
L1496:
        mov (8|M0)               r7.0<2>:d     r14.0<1;1,0>:d                  
        mov (8|M8)               r9.0<2>:d     r15.0<1;1,0>:d                  
        mov (8|M0)               r7.1<2>:d     r12.0<1;1,0>:d                  
        mov (8|M8)               r9.1<2>:d     r13.0<1;1,0>:d                  
        mov (8|M0)               r11.0<2>:d    r18.0<1;1,0>:d                  
        mov (8|M8)               r13.0<2>:d    r19.0<1;1,0>:d                  
        mov (8|M0)               r11.1<2>:d    r16.0<1;1,0>:d                  
        mov (8|M8)               r13.1<2>:d    r17.0<1;1,0>:d                  
        mov (8|M0)               r15.0<2>:d    r22.0<1;1,0>:d                  
        mov (8|M8)               r17.0<2>:d    r23.0<1;1,0>:d                  
        mov (8|M0)               r15.1<2>:d    r20.0<1;1,0>:d                  
        mov (8|M8)               r17.1<2>:d    r21.0<1;1,0>:d                  
        mov (8|M0)               r19.0<2>:d    r26.0<1;1,0>:d                  
        mov (8|M8)               r21.0<2>:d    r27.0<1;1,0>:d                  
        mov (8|M0)               r19.1<2>:d    r24.0<1;1,0>:d                  
        mov (8|M8)               r21.1<2>:d    r25.0<1;1,0>:d                  
        mov (8|M0)               r23.0<2>:d    r30.0<1;1,0>:d                  
        mov (8|M8)               r25.0<2>:d    r31.0<1;1,0>:d                  
        mov (8|M0)               r23.1<2>:d    r28.0<1;1,0>:d                  
        mov (8|M8)               r25.1<2>:d    r29.0<1;1,0>:d                  
        mov (8|M0)               r27.0<2>:d    r34.0<1;1,0>:d                  
        mov (8|M8)               r29.0<2>:d    r35.0<1;1,0>:d                  
        mov (8|M0)               r27.1<2>:d    r32.0<1;1,0>:d                  
        mov (8|M8)               r29.1<2>:d    r33.0<1;1,0>:d                  
        mov (8|M0)               r31.0<2>:d    r38.0<1;1,0>:d                  
        mov (8|M8)               r33.0<2>:d    r39.0<1;1,0>:d                  
        mov (8|M0)               r31.1<2>:d    r36.0<1;1,0>:d                  
        mov (8|M8)               r33.1<2>:d    r37.0<1;1,0>:d                  
        mov (8|M0)               r35.0<2>:d    r42.0<1;1,0>:d                  
        mov (8|M8)               r37.0<2>:d    r43.0<1;1,0>:d                  
        mov (8|M0)               r35.1<2>:d    r40.0<1;1,0>:d                  
        mov (8|M8)               r37.1<2>:d    r41.0<1;1,0>:d                  
        mov (8|M0)               r39.0<2>:d    r46.0<1;1,0>:d                  
        mov (8|M8)               r41.0<2>:d    r47.0<1;1,0>:d                  
        mov (8|M0)               r39.1<2>:d    r44.0<1;1,0>:d                  
        mov (8|M8)               r41.1<2>:d    r45.0<1;1,0>:d                  
        mov (8|M0)               r3.0<2>:d     r248.0<1;1,0>:d                 
        mov (8|M8)               r5.0<2>:d     r249.0<1;1,0>:d                 
        mov (8|M8)               r49.0<2>:d    r241.0<1;1,0>:d                 
        mov (8|M0)               r51.0<2>:d    r236.0<1;1,0>:d                 
        mov (8|M8)               r53.0<2>:d    r237.0<1;1,0>:d                 
        mov (8|M0)               r55.0<2>:d    r232.0<1;1,0>:d                 
        mov (8|M8)               r57.0<2>:d    r233.0<1;1,0>:d                 
        mov (8|M0)               r59.0<2>:d    r228.0<1;1,0>:d                 
        mov (8|M8)               r61.0<2>:d    r229.0<1;1,0>:d                 
        mov (8|M0)               r63.0<2>:d    r222.0<1;1,0>:d                 
        mov (8|M8)               r65.0<2>:d    r223.0<1;1,0>:d                 
        mov (8|M0)               r47.0<2>:d    r240.0<1;1,0>:d                 
        mov (8|M0)               r43.0<2>:d    r244.0<1;1,0>:d                 
        mov (8|M8)               r45.0<2>:d    r245.0<1;1,0>:d                 
        mov (8|M0)               r3.1<2>:d     r246.0<1;1,0>:d                 
        mov (8|M8)               r5.1<2>:d     r247.0<1;1,0>:d                 
        mov (8|M8)               r49.1<2>:d    r239.0<1;1,0>:d                 
        mov (8|M0)               r51.1<2>:d    r234.0<1;1,0>:d                 
        mov (8|M8)               r53.1<2>:d    r235.0<1;1,0>:d                 
        mov (8|M0)               r55.1<2>:d    r230.0<1;1,0>:d                 
        mov (8|M8)               r57.1<2>:d    r231.0<1;1,0>:d                 
        mov (8|M0)               r59.1<2>:d    r226.0<1;1,0>:d                 
        mov (8|M8)               r61.1<2>:d    r227.0<1;1,0>:d                 
        mov (8|M0)               r63.1<2>:d    r220.0<1;1,0>:d                 
        mov (8|M8)               r65.1<2>:d    r221.0<1;1,0>:d                 
        mov (8|M0)               r47.1<2>:d    r238.0<1;1,0>:d                 
        mov (8|M0)               r43.1<2>:d    r242.0<1;1,0>:d                 
        mov (8|M8)               r45.1<2>:d    r243.0<1;1,0>:d                 
(W)     mul (1|M0)               acc0.0<1>:d   r225.3<0;1,0>:d   r2.2<0;1,0>:uw  
        send.ugm (16|M0)         r196     r7      null:0  0x0            0x08803580           {$2} // wr:4+0, rd:8; load.ugm.d32x4.a64
        send.ugm (16|M0)         r188     r11     null:0  0x0            0x08803580           {$3} // wr:4+0, rd:8; load.ugm.d32x4.a64
        send.ugm (16|M0)         r180     r15     null:0  0x0            0x08803580           {$4} // wr:4+0, rd:8; load.ugm.d32x4.a64
        send.ugm (16|M0)         r172     r19     null:0  0x0            0x08803580           {$5} // wr:4+0, rd:8; load.ugm.d32x4.a64
        send.ugm (16|M0)         r164     r23     null:0  0x0            0x08803580           {$6} // wr:4+0, rd:8; load.ugm.d32x4.a64
        send.ugm (16|M0)         r156     r27     null:0  0x0            0x08803580           {$7} // wr:4+0, rd:8; load.ugm.d32x4.a64
        send.ugm (16|M0)         r148     r31     null:0  0x0            0x08803580           {$8} // wr:4+0, rd:8; load.ugm.d32x4.a64
        send.ugm (16|M0)         r140     r35     null:0  0x0            0x08803580           {$9} // wr:4+0, rd:8; load.ugm.d32x4.a64
        send.ugm (16|M0)         r132     r39     null:0  0x0            0x08803580           {$10} // wr:4+0, rd:8; load.ugm.d32x4.a64
        send.ugm (16|M0)         r204     r3      null:0  0x0            0x08803580           {$11} // wr:4+0, rd:8; load.ugm.d32x4.a64
        send.ugm (16|M0)         r108     r51     null:0  0x0            0x08803580           {A@7,$12} // wr:4+0, rd:8; load.ugm.d32x4.a64
        send.ugm (16|M0)         r100     r55     null:0  0x0            0x08803580           {A@7,$13} // wr:4+0, rd:8; load.ugm.d32x4.a64
        send.ugm (16|M0)         r92      r59     null:0  0x0            0x08803580           {A@7,$14} // wr:4+0, rd:8; load.ugm.d32x4.a64
        send.ugm (16|M0)         r84      r63     null:0  0x0            0x08803580           {A@5,$15} // wr:4+0, rd:8; load.ugm.d32x4.a64
        send.ugm (16|M0)         r116     r47     null:0  0x0            0x08803580           {A@4,$0} // wr:4+0, rd:8; load.ugm.d32x4.a64
        send.ugm (16|M0)         r124     r43     null:0  0x0            0x08803580           {A@2,$1} // wr:4+0, rd:8; load.ugm.d32x4.a64
        shr (16|M0)              r218.0<1>:ud  r214.0<1;1,0>:ud  3:w              
(W)     shl (1|M0)               r2.5<1>:d     r2.2<0;1,0>:d     4:w              
(W)     mach (1|M0)              r220.0<1>:d   r225.3<0;1,0>:d   r2.1<0;1,0>:d   
(W)     add (1|M0)               r2.6<1>:d     r225.0<0;1,0>:d   -1:w               {Compacted}
(W)     mov (1|M0)               r2.4<1>:d     24:w                              
(W)     mov (1|M0)               r2.3<1>:d     7:w                              
(W)     mov (1|M0)               r2.2<1>:f     r1.2<0;1,0>:f                    {I@5}
(W)     mov (1|M0)               r2.1<1>:d     r1.3<0;1,0>:d                   
L2912:
        add (16|M0)              r212.0<1>:d   r2.0<0;1,0>:d     r218.0<1;1,0>:d  {Compacted}
        sync.nop                             null                             {Compacted,$11.src}
        sel (16|M0)   (lt)f0.0   r4.0<1>:ud    r212.0<1;1,0>:ud  r2.6<0;1,0>:ud   {Compacted,I@1}
        cmp (16|M0)   (lt)f1.1   null<1>:d     r212.0<1;1,0>:ud  r225.0<0;1,0>:ud
        sync.nop                             null                             {Compacted,$2.src}
        shl (16|M0)              r6.0<1>:d     r4.0<1;1,0>:d     5:w               {Compacted,I@2}
        bfn.0xEA (16|M0)         r8.0<1>:ud    r6.0<1;0>:ud      r214.0<1;0>:ud    r2.3<0>:ud       {I@1} // s0|s1&s2
        bfn.0xFE (16|M0)         r20.0<1>:ud   r6.0<1;0>:ud      r214.0<1;0>:ud    r2.4<0>:ud       {$5.src} // s0|s1|s2
(f1.1)  cmp (16|M0)   (eq)f1.1   null<1>:d     r216.0<1;1,0>:d   0:w              
        sync.nop                             null                             {Compacted,$3.src}
        shl (16|M0)              r10.0<1>:d    r8.0<1;1,0>:d     4:w               {Compacted,I@3}
        shr (16|M0)              r8.0<1>:ud    r8.0<1;1,0>:ud    28:w              
        sync.nop                             null                             {Compacted,$6.src}
        shl (16|M0)              r24.0<1>:d    r20.0<1;1,0>:d    4:w               {Compacted,I@4}
        addc (8|M0)              r12.0<1>:ud   r10.0<1;1,0>:ud   r2.2<0;1,0>:ud   {AccWrEn,Compacted,A@1}
        shr (16|M0)              r20.0<1>:ud   r20.0<1;1,0>:ud   28:w              
        add3 (8|M0)              r14.0<1>:ud   acc0.0<1;0>:ud    r8.0<1;0>:ud      r2.1<0>:ud       {I@4}
        addc (8|M8)              r13.0<1>:ud   r11.0<1;1,0>:ud   r2.2<0;1,0>:ud   {AccWrEn}
        sync.nop                             null                             {Compacted,$7.src}
        mov (8|M0)               r27.0<2>:d    r12.0<1;1,0>:d                   {I@4}
        mov (8|M0)               r27.1<2>:d    r14.0<1;1,0>:d                   {I@3}
        add3 (8|M8)              r15.0<1>:ud   acc0.0<1;0>:ud    r9.0<1;0>:ud      r2.1<0>:ud       {$4.src}
        addc (8|M0)              r16.0<1>:ud   r12.0<1;1,0>:ud   0x80:ud              {AccWrEn,Compacted}
        mov (8|M8)               r29.0<2>:d    r13.0<1;1,0>:d                   {I@5}
        mov (8|M8)               r29.1<2>:d    r15.0<1;1,0>:d                   {I@3}
        mov (8|M0)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r17.0<1>:ud   r13.0<1;1,0>:ud   0x80:ud              {AccWrEn}
        send.ugm (16|M0)         r32      r27     null:0  0x0            0x08803580           {A@3,$5} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mov (8|M8)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r22.0<1>:ud   r12.0<1;1,0>:ud   0x100:ud              {AccWrEn,Compacted}
        sync.nop                             null                             {Compacted,$10.src}
        add (8|M0)               r40.1<2>:ud   r18.0<1;1,0>:ud   r14.0<1;1,0>:ud  {Compacted,I@4}
        mov (8|M0)               r40.0<2>:d    r16.0<1;1,0>:d                  
        sync.nop                             null                             {Compacted,$1.src}
        add (8|M8)               r42.1<2>:ud   r4.0<1;1,0>:ud    r15.0<1;1,0>:ud  {Compacted,I@4}
        mov (8|M0)               r26.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r23.0<1>:ud   r13.0<1;1,0>:ud   0x100:ud              {AccWrEn}
        mov (8|M8)               r42.0<2>:d    r17.0<1;1,0>:d                  
        sync.nop                             null                             {Compacted,$12.src}
        add (8|M0)               r52.1<2>:ud   r26.0<1;1,0>:ud   r14.0<1;1,0>:ud  {Compacted,I@3}
        mov (8|M8)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r10.0<1>:ud   r24.0<1;1,0>:ud   r2.2<0;1,0>:ud   {AccWrEn,Compacted}
        send.ugm (16|M0)         r44      r40     null:0  0x0            0x08803580           {A@4,$3} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mov (8|M0)               r52.0<2>:d    r22.0<1;1,0>:d                  
        sync.nop                             null                             {Compacted,$13.src}
        add (8|M8)               r54.1<2>:ud   r8.0<1;1,0>:ud    r15.0<1;1,0>:ud  {Compacted,I@3}
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r25.0<1;1,0>:ud   r2.2<0;1,0>:ud   {AccWrEn}
        mov (8|M8)               r54.0<2>:d    r23.0<1;1,0>:d                  
        sync.nop                             null                             {Compacted,$5.src}
        add3 (8|M0)              r27.1<2>:ud   r6.0<1;0>:ud      r20.0<1;0>:ud     r2.1<0>:ud       {I@3}
        mov (8|M8)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        send.ugm (16|M0)         r56      r52     null:0  0x0            0x08803580           {A@3,$4} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mov (8|M0)               r27.0<2>:d    r10.0<1;1,0>:d                  
        add3 (8|M8)              r29.1<2>:ud   r12.0<1;0>:ud     r21.0<1;0>:ud     r2.1<0>:ud       {I@2}
        mov (8|M8)               r29.0<2>:d    r11.0<1;1,0>:d                  
        send.ugm (16|M0)         r64      r27     null:0  0x0            0x08803580           {A@1,$6} // wr:4+0, rd:8; load.ugm.d32x4.a64
        sync.nop                             null                             {Compacted,$5.dst}
        mul (16|M0)              acc0.0<1>:f   r38.0<1;1,0>:f    r210.0<1;1,0>:f  {Compacted,$11.dst}
        mul (16|M0)              acc2.0<1>:f   r38.0<1;1,0>:f    r178.0<1;1,0>:f  {Compacted}
        mul (16|M0)              acc4.0<1>:f   r38.0<1;1,0>:f    r146.0<1;1,0>:f  {Compacted,$9.dst}
        mul (16|M0)              acc6.0<1>:f   r38.0<1;1,0>:f    r114.0<1;1,0>:f  {Compacted,$12.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r208.0<1;0>:f     r36.0<1>:f      
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r176.0<1;0>:f     r36.0<1>:f      
        mad (16|M0)              acc4.0<1>:f   acc4.0<1;0>:f     r144.0<1;0>:f     r36.0<1>:f      
        mad (16|M0)              acc6.0<1>:f   acc6.0<1;0>:f     r112.0<1;0>:f     r36.0<1>:f      
        sync.nop                             null                             {Compacted,$3.dst}
        mul (16|M0)              r6.0<1>:f     r50.0<1;1,0>:f    r202.0<1;1,0>:f  {Compacted,$2.dst}
        mul (16|M0)              r12.0<1>:f    r50.0<1;1,0>:f    r170.0<1;1,0>:f  {Compacted,$6.dst}
        mul (16|M0)              r20.0<1>:f    r50.0<1;1,0>:f    r138.0<1;1,0>:f  {Compacted,$10.dst}
        mul (16|M0)              r10.0<1>:f    r50.0<1;1,0>:f    r106.0<1;1,0>:f  {Compacted,$13.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r206.0<1;0>:f     r34.0<1>:f      
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r174.0<1;0>:f     r34.0<1>:f      
        mad (16|M0)              acc4.0<1>:f   acc4.0<1;0>:f     r142.0<1;0>:f     r34.0<1>:f      
        mad (16|M0)              acc6.0<1>:f   acc6.0<1;0>:f     r110.0<1;0>:f     r34.0<1>:f      
        mad (16|M0)              r4.0<1>:f     r6.0<1;0>:f       r200.0<1;0>:f     r48.0<1>:f       {Compacted,F@7}
        mad (16|M0)              r16.0<1>:f    r12.0<1;0>:f      r168.0<1;0>:f     r48.0<1>:f       {Compacted,F@7}
        mad (16|M0)              r8.0<1>:f     r20.0<1;0>:f      r136.0<1;0>:f     r48.0<1>:f       {Compacted,F@7}
        mad (16|M0)              r14.0<1>:f    r10.0<1;0>:f      r104.0<1;0>:f     r48.0<1>:f       {Compacted,F@7}
        mul (16|M0)              r52.0<1>:f    r62.0<1;1,0>:f    r194.0<1;1,0>:f  {Compacted,$4.dst}
        mul (16|M0)              r54.0<1>:f    r62.0<1;1,0>:f    r162.0<1;1,0>:f  {Compacted,$7.dst}
        mul (16|M0)              r72.0<1>:f    r62.0<1;1,0>:f    r130.0<1;1,0>:f  {Compacted,$1.dst}
        mul (16|M0)              r74.0<1>:f    r62.0<1;1,0>:f    r98.0<1;1,0>:f   {Compacted,$14.dst}
        mad (16|M0)              r18.0<1>:f    acc0.0<1;0>:f     r204.0<1;0>:f     r32.0<1>:f      
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r172.0<1;0>:f     r32.0<1>:f      
        mad (16|M0)              acc4.0<1>:f   acc4.0<1;0>:f     r140.0<1;0>:f     r32.0<1>:f      
        mad (16|M0)              acc6.0<1>:f   acc6.0<1;0>:f     r108.0<1;0>:f     r32.0<1>:f      
        mad (16|M0)              r6.0<1>:f     r4.0<1;0>:f       r198.0<1;0>:f     r46.0<1>:f       {Compacted}
        mad (16|M0)              r12.0<1>:f    r16.0<1;0>:f      r166.0<1;0>:f     r46.0<1>:f       {Compacted}
        mad (16|M0)              r20.0<1>:f    r8.0<1;0>:f       r134.0<1;0>:f     r46.0<1>:f       {Compacted}
        mad (16|M0)              r10.0<1>:f    r14.0<1;0>:f      r102.0<1;0>:f     r46.0<1>:f       {Compacted}
        mad (16|M0)              r76.0<1>:f    r52.0<1;0>:f      r192.0<1;0>:f     r60.0<1>:f       {Compacted}
        mad (16|M0)              r78.0<1>:f    r54.0<1;0>:f      r160.0<1;0>:f     r60.0<1>:f       {Compacted}
        mad (16|M0)              r80.0<1>:f    r72.0<1;0>:f      r128.0<1;0>:f     r60.0<1>:f       {Compacted}
        sync.nop                             null                             {Compacted,$6.dst}
        mul (16|M0)              r26.0<1>:f    r70.0<1;1,0>:f    r186.0<1;1,0>:f  {Compacted,$4.dst}
        mad (16|M0)              r82.0<1>:f    r74.0<1;0>:f      r96.0<1;0>:f      r60.0<1>:f       {Compacted}
        mul (16|M0)              r28.0<1>:f    r70.0<1;1,0>:f    r154.0<1;1,0>:f  {Compacted,$8.dst}
        mul (16|M0)              r30.0<1>:f    r70.0<1;1,0>:f    r122.0<1;1,0>:f  {Compacted,$0.dst}
        mul (16|M0)              r32.0<1>:f    r70.0<1;1,0>:f    r90.0<1;1,0>:f   {Compacted,$15.dst}
        add (16|M0)              r4.0<1>:f     r18.0<1;1,0>:f    0.0:f               {Compacted}
        add (16|M0)              r16.0<1>:f    acc2.0<1;1,0>:f   0.0:f               {Compacted}
        add (16|M0)              r8.0<1>:f     acc4.0<1;1,0>:f   0.0:f               {Compacted}
        add (16|M0)              r14.0<1>:f    acc6.0<1;1,0>:f   0.0:f               {Compacted}
        mad (16|M0)              acc2.0<1>:f   r6.0<1;0>:f       r196.0<1;0>:f     r44.0<1>:f       {Compacted}
        mad (16|M0)              acc4.0<1>:f   r12.0<1;0>:f      r164.0<1;0>:f     r44.0<1>:f       {Compacted}
        mad (16|M0)              acc6.0<1>:f   r20.0<1;0>:f      r132.0<1;0>:f     r44.0<1>:f       {Compacted}
        mad (16|M0)              acc0.0<1>:f   r10.0<1;0>:f      r100.0<1;0>:f     r44.0<1>:f       {Compacted}
        mad (16|M0)              r52.0<1>:f    r76.0<1;0>:f      r190.0<1;0>:f     r58.0<1>:f       {Compacted}
        mad (16|M0)              r54.0<1>:f    r78.0<1;0>:f      r158.0<1;0>:f     r58.0<1>:f       {Compacted}
        mad (16|M0)              r72.0<1>:f    r80.0<1;0>:f      r126.0<1;0>:f     r58.0<1>:f       {Compacted}
        mad (16|M0)              r74.0<1>:f    r82.0<1;0>:f      r94.0<1;0>:f      r58.0<1>:f       {Compacted}
        mad (16|M0)              r18.0<1>:f    r26.0<1;0>:f      r184.0<1;0>:f     r68.0<1>:f       {Compacted}
        mad (16|M0)              r22.0<1>:f    r28.0<1;0>:f      r152.0<1;0>:f     r68.0<1>:f       {Compacted}
        mad (16|M0)              r24.0<1>:f    r30.0<1;0>:f      r120.0<1;0>:f     r68.0<1>:f       {Compacted}
        mad (16|M0)              r40.0<1>:f    r32.0<1;0>:f      r88.0<1;0>:f      r68.0<1>:f       {Compacted}
        add (16|M0)              r6.0<1>:f     r4.0<1;1,0>:f     acc2.0<1;1,0>:f 
        add (16|M0)              r12.0<1>:f    r16.0<1;1,0>:f    acc4.0<1;1,0>:f 
        add (16|M0)              r20.0<1>:f    r8.0<1;1,0>:f     acc6.0<1;1,0>:f 
        add (16|M0)              r10.0<1>:f    r14.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (16|M0)              acc2.0<1>:f   r52.0<1;0>:f      r188.0<1;0>:f     r56.0<1>:f       {Compacted}
        mad (16|M0)              acc4.0<1>:f   r54.0<1;0>:f      r156.0<1;0>:f     r56.0<1>:f       {Compacted}
        mad (16|M0)              acc6.0<1>:f   r72.0<1;0>:f      r124.0<1;0>:f     r56.0<1>:f       {Compacted}
        mad (16|M0)              acc0.0<1>:f   r74.0<1;0>:f      r92.0<1;0>:f      r56.0<1>:f       {Compacted}
        mad (16|M0)              r26.0<1>:f    r18.0<1;0>:f      r182.0<1;0>:f     r66.0<1>:f       {Compacted}
        mad (16|M0)              r28.0<1>:f    r22.0<1;0>:f      r150.0<1;0>:f     r66.0<1>:f       {Compacted}
        mad (16|M0)              r30.0<1>:f    r24.0<1;0>:f      r118.0<1;0>:f     r66.0<1>:f       {Compacted}
        mad (16|M0)              r32.0<1>:f    r40.0<1;0>:f      r86.0<1;0>:f      r66.0<1>:f       {Compacted}
        add (16|M0)              r4.0<1>:f     r6.0<1;1,0>:f     acc2.0<1;1,0>:f 
        add (16|M0)              r16.0<1>:f    r12.0<1;1,0>:f    acc4.0<1;1,0>:f 
        add (16|M0)              r8.0<1>:f     r20.0<1;1,0>:f    acc6.0<1;1,0>:f 
        add (16|M0)              r14.0<1>:f    r10.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (16|M0)              acc2.0<1>:f   r26.0<1;0>:f      r180.0<1;0>:f     r64.0<1>:f       {Compacted,F@7}
        mad (16|M0)              acc4.0<1>:f   r28.0<1;0>:f      r148.0<1;0>:f     r64.0<1>:f       {Compacted,F@7}
        mad (16|M0)              acc6.0<1>:f   r30.0<1;0>:f      r116.0<1;0>:f     r64.0<1>:f       {Compacted,F@7}
        mad (16|M0)              acc0.0<1>:f   r32.0<1;0>:f      r84.0<1;0>:f      r64.0<1>:f       {Compacted,F@7}
(W)     mov (16|M0)              r18.0<1>:ud   0x0:ud                             
(W)     mov (16|M0)              r22.0<1>:ud   0x0:ud                             
(W)     mov (16|M0)              r24.0<1>:ud   0x0:ud                             
(W)     mov (16|M0)              r40.0<1>:ud   0x0:ud                             
        add (16|M0)              r18.0<1>:f    r4.0<1;1,0>:f     acc2.0<1;1,0>:f  {A@4}
        add (16|M0)              r22.0<1>:f    r16.0<1;1,0>:f    acc4.0<1;1,0>:f  {A@3}
        add (16|M0)              r24.0<1>:f    r8.0<1;1,0>:f     acc6.0<1;1,0>:f  {A@2}
        add (16|M0)              r40.0<1>:f    r14.0<1;1,0>:f    acc0.0<1;1,0>:f  {A@1}
(W)     mov (8|M0)               r3.0<1>:ud    r18.0<2;1,0>:ud                  {F@4}
(W)     mov (8|M0)               r6.0<1>:ud    r18.1<2;1,0>:ud                 
(W)     mov (8|M0)               r7.0<1>:ud    r22.0<2;1,0>:ud                  {F@3}
(W)     mov (8|M0)               r10.0<1>:ud   r22.1<2;1,0>:ud                 
(W)     mov (8|M0)               r11.0<1>:ud   r24.0<2;1,0>:ud                  {F@2}
(W)     mov (8|M0)               r12.0<1>:ud   r24.1<2;1,0>:ud                 
(W)     mov (8|M0)               r4.0<1>:ud    r40.0<2;1,0>:ud                  {F@1}
(W)     mov (8|M0)               r5.0<1>:ud    r40.1<2;1,0>:ud                 
(W)     add (8|M0)               r18.0<1>:f    r3.0<1;1,0>:f     r6.0<1;1,0>:f    {Compacted,A@7}
(W)     add (8|M0)               r22.0<1>:f    r7.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,A@5}
(W)     add (8|M0)               r24.0<1>:f    r11.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted,A@3}
(W)     add (8|M0)               r40.0<1>:f    r4.0<1;1,0>:f     r5.0<1;1,0>:f    {Compacted,A@1}
(W)     mov (4|M0)               r8.0<1>:ud    r18.0<2;1,0>:ud                  {F@4}
(W)     mov (4|M0)               r9.0<1>:ud    r18.1<2;1,0>:ud                 
(W)     mov (4|M0)               r3.0<1>:ud    r22.0<2;1,0>:ud                  {F@3}
(W)     mov (4|M0)               r6.0<1>:ud    r22.1<2;1,0>:ud                 
(W)     mov (4|M0)               r7.0<1>:ud    r24.0<2;1,0>:ud                  {F@2}
(W)     mov (4|M0)               r10.0<1>:ud   r24.1<2;1,0>:ud                 
(W)     mov (4|M0)               r11.0<1>:ud   r40.0<2;1,0>:ud                  {F@1}
(W)     mov (4|M0)               r12.0<1>:ud   r40.1<2;1,0>:ud                 
(W)     add (4|M0)               r18.0<1>:f    r8.0<1;1,0>:f     r9.0<1;1,0>:f    {A@7}
(W)     add (4|M0)               r22.0<1>:f    r3.0<1;1,0>:f     r6.0<1;1,0>:f    {A@5}
(W)     add (4|M0)               r24.0<1>:f    r7.0<1;1,0>:f     r10.0<1;1,0>:f   {A@3}
(W)     add (4|M0)               r40.0<1>:f    r11.0<1;1,0>:f    r12.0<1;1,0>:f   {A@1}
(W)     add (1|M0)               r4.0<1>:f     r18.0<0;1,0>:f    r18.1<0;1,0>:f   {Compacted,F@4}
(W)     add (1|M0)               r4.1<1>:f     r18.2<0;1,0>:f    r18.3<0;1,0>:f  
(W)     add (1|M0)               r8.0<1>:f     r22.0<0;1,0>:f    r22.1<0;1,0>:f   {Compacted,F@5}
(W)     add (1|M0)               r8.1<1>:f     r22.2<0;1,0>:f    r22.3<0;1,0>:f  
(W)     add (1|M0)               r13.0<1>:f    r24.0<0;1,0>:f    r24.1<0;1,0>:f   {Compacted,F@6}
(W)     add (1|M0)               r13.1<1>:f    r24.2<0;1,0>:f    r24.3<0;1,0>:f  
(W)     add (1|M0)               r15.0<1>:f    r40.0<0;1,0>:f    r40.1<0;1,0>:f   {Compacted,F@7}
(W)     add (1|M0)               r15.1<1>:f    r40.2<0;1,0>:f    r40.3<0;1,0>:f  
        mov (16|M0)              r6.0<1>:ud    r4.0<1;8,0>:ud                   {A@7}
        mov (16|M0)              r254.0<1>:ud  r8.0<1;8,0>:ud                   {A@5}
        mov (16|M0)              r252.0<1>:ud  r13.0<1;8,0>:ud                  {A@3}
        mov (16|M0)              r250.0<1>:ud  r15.0<1;8,0>:ud                  {A@1}
(~f1.1) goto (16|M0)                         L5384                  L5384                
L5040:
        cmp (16|M0)   (ge)f0.0   null<1>:f     r6.0<1;1,0>:f     0.0:f               {Compacted,I@5}
        addc (8|M0)              r14.0<1>:ud   r220.0<0;1,0>:ud  r212.0<1;1,0>:ud {AccWrEn,Compacted}
        cmp (16|M0)   (ge)f1.1   null<1>:f     r254.0<1;1,0>:f   0.0:f               {A@2}
        cmp (16|M0)   (ge)f1.0   null<1>:f     r252.0<1;1,0>:f   0.0:f              
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(f0.0)  sel (16|M0)              r4.0<1>:f     r6.0<1;1,0>:f     0.0:f               {Compacted}
        addc (8|M8)              r15.0<1>:ud   r220.0<0;1,0>:ud  r213.0<1;1,0>:ud {AccWrEn}
(f1.1)  sel (16|M0)              acc2.0<1>:f   r254.0<1;1,0>:f   0.0:f               {Compacted}
        add (16|M0)              acc4.0<1>:f   r4.0<1;1,0>:f     0.0:f               {Compacted,F@2}
        shl (16|M0)              r18.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted,I@1}
        cmp (16|M0)   (ge)f0.1   null<1>:f     r250.0<1;1,0>:f   0.0:f              
(f1.0)  sel (16|M0)              acc6.0<1>:f   r252.0<1;1,0>:f   0.0:f               {Compacted}
        mov (8|M8)               r17.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add (16|M0)              r4.0<1>:f     acc4.0<1;1,0>:f   acc2.0<1;1,0>:f 
        addc (8|M0)              r6.0<1>:ud    r18.0<1;1,0>:ud   r225.2<0;1,0>:ud {AccWrEn,Compacted,I@2}
(f0.1)  sel (16|M0)              acc2.0<1>:f   r250.0<1;1,0>:f   0.0:f               {Compacted}
        add (16|M0)              acc4.0<1>:f   r4.0<1;1,0>:f     acc6.0<1;1,0>:f  {F@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        shr (16|M0)              r14.0<1>:ud   r14.0<1;1,0>:ud   30:w              
        shl (16|M0)              r16.0<1>:d    r16.0<1;1,0>:d    2:w               {Compacted,I@4}
        addc (8|M8)              r7.0<1>:ud    r19.0<1;1,0>:ud   r225.2<0;1,0>:ud {AccWrEn}
        add (16|M0)              r12.0<1>:f    acc4.0<1;1,0>:f   acc2.0<1;1,0>:f 
        or (16|M0)               r16.0<1>:d    r16.0<1;1,0>:d    r14.0<1;1,0>:d   {Compacted,I@2}
        mov (8|M8)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,F@2}
        add3 (8|M0)              r20.1<2>:ud   r8.0<1;0>:ud      r16.0<1;0>:ud     r225.1<0>:ud     {I@2}
        mov (8|M0)               r20.0<2>:d    r6.0<1;1,0>:d                   
        add3 (8|M8)              r22.1<2>:ud   r4.0<1;0>:ud      r17.0<1;0>:ud     r225.1<0>:ud     {I@3}
        mov (8|M8)               r22.0<2>:d    r7.0<1;1,0>:d                   
        send.ugm (16|M0)         null     r20     r12:2   0x0            0x08000584           {A@1,$2} // wr:4+2, rd:0; store.ugm.d32.a64
L5384:
        join (16|M0)                         L5440                                
L5400:
(W)     add (1|M0)               r2.0<1>:d     r2.5<0;1,0>:d     r2.0<0;1,0>:d    {Compacted}
(W)     cmp (16|M0)   (lt)f0.0   null<1>:d     r2.0<0;1,0>:ud    r225.0<0;1,0>:ud {I@1}
(f0.0)  goto.b (16|M0)                       L5440                  L2912                
L5440:
        join (16|M0)                         L5456                                
L5456:
(W)     mov (8|M0)               r255.0<1>:f   r224.0<1;1,0>:f                  {Compacted}
(W)     send.gtwy (1|M0)         null     r255    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L5480:
(W)     mov (16|M0)              null<1>:ud    0x9B1890AE:ud                             
(W)     mov (16|M0)              null<1>:ud    0x23D99E57:ud                             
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
