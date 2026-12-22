// vl_layer_norm_pack, SIMD16 with 512 threads: each thread carries logical lanes t and t+512 (the shipped 1024-lane order, unchanged), so a 16-lane block is one subgroup. ocloc compile of a copy of the shipped .cl. Not hand-edited.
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
(W)     mov (8|M0)               r40.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     mov (8|M0)               r41.0<1>:w    0x76543210:v                               {A@1}
(W)     add (8|M0)               r41.8<1>:w    r41.0<1;1,0>:w    8:w               {I@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     and (1|M0)               r2.0<1>:ud    sr0.0<0;1,0>:ud   16383:w               {A@1}
(W)     and (1|M0)               r4.0<1>:ud    r2.0<0;1,0>:ud    63:w               {A@1}
(W)     asr (1|M0)               r2.1<1>:ud    r2.0<0;1,0>:ud    1:w              
(W)     mov (1|M0)               r2.2<1>:d     -64:w                              
(W)     mov (1|M0)               r3.1<1>:d     -8:w                               {$1.dst}
(W)     bfn.0xF8 (1|M0)          r2.0<1>:ud    r2.1<0;0>:ud      r2.2<0;0>:ud      r4.0<0>:ud       {I@2} // s0&s1|s2
        cmp (16|M0)   (lt)f1.1   null<1>:w     r1.0<1;1,0>:uw    0x480:uw             
        sync.nop                             null                             {Compacted,$2.dst}
(W)     and (1|M0)               r5.7<1>:ud    r2.0<0;1,0>:ud    7:w               {I@2}
(W)     asr (1|M0)               r3.0<1>:ud    r2.0<0;1,0>:ud    1:w              
        mov (16|M0)              r44.0<1>:d    r1.0<1;1,0>:uw                  
(W)     bfn.0xF8 (1|M0)          r2.0<1>:ud    r3.0<0;0>:ud      r3.1<0;0>:ud      r5.7<0>:ud       {I@2} // s0&s1|s2
        and (16|M0)              r46.0<1>:d    r44.0<1;1,0>:d    15:w               {Compacted,I@2}
(W)     mov (1|M0)               r42.0<1>:f    r2.0<0;1,0>:f                    {Compacted,I@2}
(f1.1)  goto (16|M0)                         L616                  L616                
L544:
        add (16|M0)              r48.0<1>:d    r44.0<1;1,0>:d    512:w               {Compacted}
        mov (16|M0)              r50.0<1>:ud   0x0:ud                             
        mov (16|M0)              r52.0<1>:ud   0x0:ud                             
        mov (16|M0)              r54.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r56.0<1>:f    0.0:f                               {Compacted}
        goto (16|M0)                         L616                  L1008                
L616:
        join (16|M0)                         L1008                                
L632:
(W)     mul (1|M0)               r42.1<1>:d    r40.1<0;1,0>:d    1152:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.3<0;1,0>:d                    {A@1}
        add (16|M0)              r2.0<1>:d     r42.1<0;1,0>:d    r44.0<1;1,0>:d   {Compacted,A@2}
        shl (16|M0)              r2.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@1}
        send.ugm (16|M0)         r6       r2      null:0  a0.0        0x24200500           {ExBSO,A@1,$3} // wr:2+0, rd:2; load.ugm.d32.a32.bss[a0.0]
        cmp (16|M0)   (lt)f1.0   null<1>:w     r1.0<1;1,0>:uw    0x80:uw             
(W)     mov (1|M0)               r42.2<1>:f    0.0:f                               {Compacted}
        add (16|M0)              r50.0<1>:f    r6.0<1;1,0>:f     0.0:f               {Compacted,$3.dst}
        mad (16|M0)              r52.0<1>:f    r42.2<0;0>:f      r6.0<1;0>:f       r6.0<1>:f        {Compacted,F@2}
(~f1.0) goto (16|M0)                         L824                  L824                
L744:
        or (16|M0)               r2.0<1>:d     r42.1<0;1,0>:d    r44.0<1;1,0>:d   {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.3<0;1,0>:d                    {A@1}
        shl (16|M0)              r2.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@2}
        add (16|M0)              r2.0<1>:d     r2.0<1;1,0>:d     4096:w               {I@1}
        send.ugm (16|M0)         r6       r2      null:0  a0.0        0x24200500           {ExBSO,A@1,$4} // wr:2+0, rd:2; load.ugm.d32.a32.bss[a0.0]
        add (16|M0)              r50.0<1>:f    r50.0<1;1,0>:f    r6.0<1;1,0>:f    {Compacted,$4.dst}
        mad (16|M0)              r52.0<1>:f    r52.0<1;0>:f      r6.0<1;0>:f       r6.0<1>:f        {Compacted}
L824:
        join (16|M0)                         L1008                                
L840:
        cmp (16|M0)   (lt)f0.1   null<1>:w     r1.0<1;1,0>:uw    0x280:uw             
        add (16|M0)              r48.0<1>:d    r44.0<1;1,0>:d    512:w               {Compacted}
(~f0.1) goto (16|M0)                         L968                  L968                
L880:
        add3 (16|M0)             r2.0<1>:d     r42.1<0;0>:d      r44.0<1;0>:d      512:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.3<0;1,0>:d                    {A@1}
        shl (16|M0)              r2.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@2}
        send.ugm (16|M0)         r6       r2      null:0  a0.0        0x24200500           {ExBSO,A@1,$5} // wr:2+0, rd:2; load.ugm.d32.a32.bss[a0.0]
        add (16|M0)              r56.0<1>:f    r6.0<1;1,0>:f     0.0:f               {Compacted,$5.dst}
        mad (16|M0)              r54.0<1>:f    r42.2<0;0>:f      r6.0<1;0>:f       r6.0<1>:f        {Compacted}
        goto (16|M0)                         L968                  L1008                
L968:
        join (16|M0)                         L1008                                
L984:
        mov (16|M0)              r54.0<1>:ud   0x0:ud                              {F@1}
        mov (16|M0)              r56.0<1>:f    0.0:f                               {Compacted}
L1008:
        join (16|M0)                         L1024                                
L1024:
(W)     mov (8|M0)               r2.0<1>:f     r51.0<1;1,0>:f                   {Compacted}
(W)     mov (8|M0)               r3.0<1>:f     r50.0<1;1,0>:f                   {Compacted}
(W)     mov (8|M0)               r8.0<1>:f     r53.0<1;1,0>:f                   {Compacted}
(W)     mov (8|M0)               r9.0<1>:f     r52.0<1;1,0>:f                   {Compacted}
(W)     mov (8|M0)               r12.0<1>:f    r57.0<1;1,0>:f                   {Compacted,F@5}
(W)     mov (8|M0)               r13.0<1>:f    r56.0<1;1,0>:f                   {Compacted}
(W)     mov (8|M0)               r16.0<1>:f    r55.0<1;1,0>:f                   {Compacted,I@2}
(W)     mov (8|M0)               r17.0<1>:f    r54.0<1;1,0>:f                   {Compacted}
        add (16|M0)              r6.0<1>:f     r50.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted,F@7}
        add (16|M0)              r10.0<1>:f    r52.0<1;1,0>:f    r8.0<1;1,0>:f    {Compacted,F@6}
        add (16|M0)              r14.0<1>:f    r56.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted,F@5}
        add (16|M0)              r18.0<1>:f    r54.0<1;1,0>:f    r16.0<1;1,0>:f   {Compacted,F@4}
(W)     mov (4|M0)               r20.0<1>:ud   r6.4<1;1,0>:ud                   {F@4}
(W)     mov (4|M0)               r20.4<1>:ud   r6.0<1;1,0>:ud                  
(W)     mov (4|M0)               r21.0<1>:ud   r7.4<1;1,0>:ud                  
(W)     mov (4|M0)               r21.4<1>:ud   r7.0<1;1,0>:ud                  
(W)     mov (4|M0)               r22.0<1>:ud   r10.4<1;1,0>:ud                  {F@3}
(W)     mov (4|M0)               r22.4<1>:ud   r10.0<1;1,0>:ud                 
(W)     mov (4|M0)               r23.0<1>:ud   r11.4<1;1,0>:ud                 
(W)     mov (4|M0)               r23.4<1>:ud   r11.0<1;1,0>:ud                 
(W)     mov (4|M0)               r12.0<1>:ud   r14.4<1;1,0>:ud                  {F@2}
(W)     mov (4|M0)               r12.4<1>:ud   r14.0<1;1,0>:ud                 
(W)     mov (4|M0)               r13.0<1>:ud   r15.4<1;1,0>:ud                 
(W)     mov (4|M0)               r13.4<1>:ud   r15.0<1;1,0>:ud                 
(W)     mov (4|M0)               r24.0<1>:ud   r18.4<1;1,0>:ud                  {F@1}
(W)     mov (4|M0)               r24.4<1>:ud   r18.0<1;1,0>:ud                 
(W)     mov (4|M0)               r25.0<1>:ud   r19.4<1;1,0>:ud                 
(W)     mov (4|M0)               r25.4<1>:ud   r19.0<1;1,0>:ud                 
        add (16|M0)              r2.0<1>:f     r6.0<1;1,0>:f     r20.0<1;1,0>:f   {Compacted}
        add (16|M0)              r8.0<1>:f     r10.0<1;1,0>:f    r22.0<1;1,0>:f   {Compacted,A@7}
        add (16|M0)              r16.0<1>:f    r14.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted,A@5}
        add (16|M0)              r6.0<1>:f     r18.0<1;1,0>:f    r24.0<1;1,0>:f   {Compacted,A@1}
(W)     mov (4|M0)               r20.0<4>:ud   r2.2<4;1,0>:ud                   {F@4}
(W)     mov (4|M0)               r10.0<4>:ud   r8.2<4;1,0>:ud                   {F@3}
(W)     mov (4|M0)               r12.0<4>:ud   r16.2<4;1,0>:ud                  {F@2}
(W)     mov (4|M0)               r14.0<4>:ud   r6.2<4;1,0>:ud                   {F@1}
(W)     mov (4|M0)               r20.2<4>:ud   r2.0<4;1,0>:ud                  
(W)     mov (4|M0)               r10.2<4>:ud   r8.0<4;1,0>:ud                  
(W)     mov (4|M0)               r12.2<4>:ud   r16.0<4;1,0>:ud                 
(W)     mov (4|M0)               r14.2<4>:ud   r6.0<4;1,0>:ud                  
(W)     mov (4|M0)               r20.1<4>:ud   r2.3<4;1,0>:ud                  
(W)     mov (4|M0)               r10.1<4>:ud   r8.3<4;1,0>:ud                  
(W)     mov (4|M0)               r12.1<4>:ud   r16.3<4;1,0>:ud                 
(W)     mov (4|M0)               r14.1<4>:ud   r6.3<4;1,0>:ud                  
(W)     mov (4|M0)               r20.3<4>:ud   r2.1<4;1,0>:ud                  
(W)     mov (4|M0)               r10.3<4>:ud   r8.1<4;1,0>:ud                  
(W)     mov (4|M0)               r12.3<4>:ud   r16.1<4;1,0>:ud                 
(W)     mov (4|M0)               r14.3<4>:ud   r6.1<4;1,0>:ud                  
        cmp (16|M0)   (eq)f0.0   null<1>:d     r46.0<1;1,0>:d    0:w               {Compacted}
        add (16|M0)              r58.0<1>:f    r2.0<1;1,0>:f     r20.0<1;1,0>:f   {Compacted,A@5}
        add (16|M0)              r60.0<1>:f    r8.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,I@4}
        add (16|M0)              r62.0<1>:f    r16.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted,I@3}
        add (16|M0)              r64.0<1>:f    r6.0<1;1,0>:f     r14.0<1;1,0>:f   {Compacted,I@2}
(W)     mov (8|M0)               r2.0<2>:ud    r58.1<2;1,0>:ud                  {F@4}
(W)     mov (8|M0)               r8.0<2>:ud    r60.1<2;1,0>:ud                  {F@3}
(W)     mov (8|M0)               r10.0<2>:ud   r62.1<2;1,0>:ud                  {F@2}
(W)     mov (8|M0)               r12.0<2>:ud   r64.1<2;1,0>:ud                  {F@1}
(W)     mov (8|M0)               r2.1<2>:ud    r58.0<2;1,0>:ud                 
(W)     mov (8|M0)               r8.1<2>:ud    r60.0<2;1,0>:ud                 
(W)     mov (8|M0)               r10.1<2>:ud   r62.0<2;1,0>:ud                 
(W)     mov (8|M0)               r12.1<2>:ud   r64.0<2;1,0>:ud                 
(W)     mov (16|M0)              r66.0<1>:f    r2.0<1;1,0>:f                    {Compacted,A@4}
(W)     mov (16|M0)              r68.0<1>:f    r8.0<1;1,0>:f                    {Compacted,I@3}
(W)     mov (16|M0)              r70.0<1>:f    r10.0<1;1,0>:f                   {Compacted,I@2}
(W)     mov (16|M0)              r72.0<1>:f    r12.0<1;1,0>:f                   {Compacted,I@1}
(~f0.0) goto (16|M0)                         L1968                  L1968                
L1880:
        shr (16|M0)              r2.0<1>:ud    r44.0<1;1,0>:ud   1:w               {F@4}
        add (16|M0)              r6.0<1>:f     r58.0<1;1,0>:f    r66.0<1;1,0>:f   {Compacted}
        add (16|M0)              r8.0<1>:f     r60.0<1;1,0>:f    r68.0<1;1,0>:f   {Compacted,F@4}
        add (16|M0)              r10.0<1>:f    r62.0<1;1,0>:f    r70.0<1;1,0>:f   {Compacted,F@4}
        add (16|M0)              r12.0<1>:f    r64.0<1;1,0>:f    r72.0<1;1,0>:f   {Compacted,F@4}
        add (16|M0)              r14.0<1>:d    r2.0<1;1,0>:d     256:w               {Compacted,I@1}
        send.slm (16|M0)         null     r2      r6:4    0x0            0x04001504           {A@3,$6} // wr:2+4, rd:0; store.slm.d32x2.a32
        send.slm (16|M0)         null     r14     r10:4   0x0            0x04001504           {A@1,$7} // wr:2+4, rd:0; store.slm.d32x2.a32
L1968:
        join (16|M0)                         L1984                                
L1984:
        sync.nop                             null                             {Compacted,$6.src}
(W)     send.slm (1|M0)          r2       r40     null:0  0x0            0x0210001F           {$8} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted}
(W)     mov (2|M0)               r3.10<1>:ub   r40.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$8.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$9} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        shl (16|M0)              r6.0<1>:d     r46.0<1;1,0>:d    3:w               {Compacted}
        send.slm (16|M0)         r8       r6      null:0  0x0            0x04401500           {A@1,$10} // wr:2+0, rd:4; load.slm.d32x2.a32
        or (16|M0)               r12.0<1>:d    r6.0<1;1,0>:d     128:w               {Compacted,$7.src}
        send.slm (16|M0)         r14      r12     null:0  0x0            0x04401500           {A@1,$11} // wr:2+0, rd:4; load.slm.d32x2.a32
        or (16|M0)               r18.0<1>:d    r6.0<1;1,0>:d     256:w               {Compacted}
        send.slm (16|M0)         r20      r18     null:0  0x0            0x04401500           {A@1,$12} // wr:2+0, rd:4; load.slm.d32x2.a32
        or (16|M0)               r24.0<1>:d    r6.0<1;1,0>:d     384:w               {Compacted}
        send.slm (16|M0)         r30      r24     null:0  0x0            0x04401500           {A@1,$13} // wr:2+0, rd:4; load.slm.d32x2.a32
        add (16|M0)              acc0.0<1>:f   r8.0<1;1,0>:f     0.0:f               {Compacted,$10.dst}
        add (16|M0)              acc2.0<1>:f   r10.0<1;1,0>:f    0.0:f               {Compacted}
        add (16|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted,$11.dst}
        add (16|M0)              acc2.0<1>:f   acc2.0<1;1,0>:f   r16.0<1;1,0>:f   {Compacted}
        add (16|M0)              r36.0<1>:f    acc0.0<1;1,0>:f   r20.0<1;1,0>:f   {Compacted,$12.dst}
        add (16|M0)              r38.0<1>:f    acc2.0<1;1,0>:f   r22.0<1;1,0>:f   {Compacted}
        sync.nop                             null                             {Compacted,$13.dst}
        add (16|M0)              r36.0<1>:f    r36.0<1;1,0>:f    r30.0<1;1,0>:f   {Compacted,F@2}
        add (16|M0)              r38.0<1>:f    r38.0<1;1,0>:f    r32.0<1;1,0>:f   {Compacted,F@2}
(W)     mov (8|M0)               r12.0<1>:f    r37.0<1;1,0>:f                   {Compacted,F@2}
(W)     mov (8|M0)               r13.0<1>:f    r36.0<1;1,0>:f                   {Compacted}
(W)     mov (8|M0)               r6.0<1>:f     r39.0<1;1,0>:f                   {Compacted,F@3}
(W)     mov (8|M0)               r7.0<1>:f     r38.0<1;1,0>:f                   {Compacted}
        add (16|M0)              r36.0<1>:f    r36.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted,F@3}
        add (16|M0)              r38.0<1>:f    r38.0<1;1,0>:f    r6.0<1;1,0>:f    {Compacted,F@2}
(W)     mov (4|M0)               r8.0<1>:ud    r36.4<1;1,0>:ud                  {F@2}
(W)     mov (4|M0)               r8.4<1>:ud    r36.0<1;1,0>:ud                 
(W)     mov (4|M0)               r9.0<1>:ud    r37.4<1;1,0>:ud                 
(W)     mov (4|M0)               r9.4<1>:ud    r37.0<1;1,0>:ud                 
(W)     mov (4|M0)               r2.0<1>:ud    r38.4<1;1,0>:ud                  {F@1}
(W)     mov (4|M0)               r2.4<1>:ud    r38.0<1;1,0>:ud                 
(W)     mov (4|M0)               r3.0<1>:ud    r39.4<1;1,0>:ud                  {$9.src}
(W)     mov (4|M0)               r3.4<1>:ud    r39.0<1;1,0>:ud                 
        add (16|M0)              r36.0<1>:f    r36.0<1;1,0>:f    r8.0<1;1,0>:f    {Compacted,A@5}
        add (16|M0)              r38.0<1>:f    r38.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted,A@1}
(W)     mov (4|M0)               r10.0<4>:ud   r36.2<4;1,0>:ud                  {F@2}
(W)     mov (4|M0)               r6.0<4>:ud    r38.2<4;1,0>:ud                  {F@1}
(W)     mov (4|M0)               r10.2<4>:ud   r36.0<4;1,0>:ud                 
(W)     mov (4|M0)               r6.2<4>:ud    r38.0<4;1,0>:ud                 
(W)     mov (4|M0)               r10.1<4>:ud   r36.3<4;1,0>:ud                 
(W)     mov (4|M0)               r6.1<4>:ud    r38.3<4;1,0>:ud                 
(W)     mov (4|M0)               r10.3<4>:ud   r36.1<4;1,0>:ud                 
(W)     mov (4|M0)               r6.3<4>:ud    r38.1<4;1,0>:ud                 
        add (16|M0)              r74.0<1>:f    r36.0<1;1,0>:f    r10.0<1;1,0>:f   {Compacted,A@2}
        add (16|M0)              r76.0<1>:f    r38.0<1;1,0>:f    r6.0<1;1,0>:f    {Compacted,I@1}
(W)     mov (8|M0)               r12.0<2>:ud   r74.1<2;1,0>:ud                  {F@2}
(W)     mov (8|M0)               r2.0<2>:ud    r76.1<2;1,0>:ud                  {F@1}
(W)     mov (8|M0)               r12.1<2>:ud   r74.0<2;1,0>:ud                 
(W)     mov (8|M0)               r2.1<2>:ud    r76.0<2;1,0>:ud                 
(W)     mov (16|M0)              r78.0<1>:f    r12.0<1;1,0>:f                   {Compacted,A@2}
(W)     mov (16|M0)              r80.0<1>:f    r2.0<1;1,0>:f                    {Compacted,I@1}
(~f1.1) goto (16|M0)                         L3936                  L3936                
L2680:
(W)     mul (1|M0)               r42.4<1>:d    r40.1<0;1,0>:d    1152:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.3<0;1,0>:d                    {A@1}
        add (16|M0)              r2.0<1>:d     r42.4<0;1,0>:d    r44.0<1;1,0>:d   {Compacted,A@1}
        shl (16|M0)              r6.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@1}
        send.ugm (16|M0)         r8       r6      null:0  a0.0        0x24200500           {ExBSO,A@1,$14} // wr:2+0, rd:2; load.ugm.d32.a32.bss[a0.0]
        shl (16|M0)              r4.0<1>:w     r1.0<1;1,0>:w     2:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        mov (16|M0)              r10.0<1>:d    r4.0<1;1,0>:uw                   {I@2}
        add (16|M0)              r82.0<1>:f    r74.0<1;1,0>:f    r78.0<1;1,0>:f   {Compacted}
        sync.nop                             null                             {Compacted,I@1}
        send.ugm (16|M0)         r12      r10     null:0  a0.0        0x24200500           {ExBSO,$15} // wr:2+0, rd:2; load.ugm.d32.a32.bss[a0.0]
        mul (16|M0)              r14.0<1>:f    r82.0<1;1,0>:f    0x3A638E39:f               {F@1}
        add (16|M0)              acc2.0<1>:f   r76.0<1;1,0>:f    r80.0<1;1,0>:f   {Compacted}
(W)     mov (1|M0)               r42.3<1>:f    0x3A638E39:f                              
        mul (16|M0)              acc0.0<1>:f   r14.0<1;1,0>:f    r14.0<1;1,0>:f   {Compacted,F@3}
        mad (16|M0)              acc0.0<1>:f   -acc0.0<1;0>:f    acc2.0<1;0>:f     r42.3<0>:f       {F@2}
        shl (16|M0)              r18.0<1>:d    r41.0<1;1,0>:uw   2:w              
(W)     mul (1|M0)               r5.7<1>:d     r42.0<0;1,0>:d    64:w               {Compacted}
        add (16|M0)              r20.0<1>:f    acc0.0<1;1,0>:f   1e-06:f              
        add (16|M0)              r18.0<1>:d    r5.7<0;1,0>:d     r18.0<1;1,0>:d   {Compacted,I@1}
        sync.nop                             null                             {Compacted,F@1}
        math.rsqt (16|M0)        r84.0<1>:f    r20.0<1;1,0>:f                   {$0}
        sync.nop                             null                             {Compacted,$14.src}
        addc (8|M0)              r6.0<1>:ud    r5.0<0;1,0>:ud    r18.0<1;1,0>:ud  {AccWrEn,Compacted,I@1}
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mov (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r7.0<1>:ud    r5.0<0;1,0>:ud    r19.0<1;1,0>:ud  {AccWrEn}
        add (8|M0)               r86.1<2>:ud   r4.0<1;1,0>:ud    r5.1<0;1,0>:ud   {I@2}
        mov (8|M8)               r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r86.0<2>:d    r6.0<1;1,0>:d                   
        add (8|M8)               r88.1<2>:ud   r24.0<1;1,0>:ud   r5.1<0;1,0>:ud   {I@2}
        mov (8|M8)               r88.0<2>:d    r7.0<1;1,0>:d                   
        cmp (16|M0)   (lt)f0.1   null<1>:w     r1.0<1;1,0>:uw    0x280:uw             
        shl (16|M0)              r18.0<1>:d    r2.0<1;1,0>:d     1:w               {Compacted}
        add (16|M0)              r18.0<1>:d    r5.2<0;1,0>:d     r18.0<1;1,0>:d   {Compacted,I@1}
        mad (16|M0)              acc0.0<1>:f   r8.0<1;0>:f       -r82.0<1;0>:f     r42.3<0>:f       {Compacted,$14.dst}
        mul (16|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f   r84.0<1;1,0>:f   {Compacted,$0.dst}
        mul (16|M0)              r16.0<1>:f    acc0.0<1;1,0>:f   r12.0<1;1,0>:f   {Compacted,$15.dst}
        send.ugm (16|M0)         null     r86     r16:2   0x0            0x080E0584           {A@1,$1} // wr:4+2, rd:0; store.ugm.d32.a64.wb.wb
        send.ugm (16|M0)         r8       r10     null:0  a0.0        0x24200500           {ExBSO,$2} // wr:2+0, rd:2; load.ugm.d32.a32.bss[a0.0]
        send.ugm (16|M0)         r20      r86     null:0  0x0            0x08280580           {$3} // wr:4+0, rd:2; load.ugm.d32.a64.ca.ca
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$3.dst}
        add (16|M0)              r20.0<1>:f    r20.0<1;1,0>:f    r8.0<1;1,0>:f    {Compacted,$2.dst}
        mov (8|M0)               r22.0<1>:hf   r20.0<1;1,0>:f                   {F@1}
        mov (8|M8)               r22.8<1>:hf   r21.0<1;1,0>:f                  
        mov (16|M0)              r12.0<1>:ud   r22.0<1;1,0>:uw                  {A@1}
        send.ugm (16|M0)         null     r18     r12:2   a0.0        0x24000B04           {ExBSO,A@1,$4} // wr:2+2, rd:0; store.ugm.d16u32.a32.bss[a0.0]
(~f0.1) goto (16|M0)                         L3936                  L3936                
L3304:
        add (16|M0)              r2.0<1>:d     r42.4<0;1,0>:d    r48.0<1;1,0>:d   {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.3<0;1,0>:d                    {A@1}
        shl (16|M0)              r6.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@2}
        shl (16|M0)              r10.0<1>:d    r48.0<1;1,0>:d    2:w               {Compacted}
        send.ugm (16|M0)         r8       r6      null:0  a0.0        0x24200500           {ExBSO,A@2,$5} // wr:2+0, rd:2; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        cmp (16|M0)   (lt)f0.0   null<1>:d     r48.0<1;1,0>:ud   0x280:uw             
        shl (16|M0)              r20.0<1>:d    r2.0<1;1,0>:d     1:w               {Compacted}
        send.ugm (16|M0)         r12      r10     null:0  a0.0        0x24200500           {ExBSO,A@4,$6} // wr:2+0, rd:2; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        add (16|M0)              r20.0<1>:d    r5.2<0;1,0>:d     r20.0<1;1,0>:d   {Compacted,I@2}
        mad (16|M0)              acc0.0<1>:f   r8.0<1;0>:f       -r82.0<1;0>:f     r42.3<0>:f       {Compacted,$5.dst}
        mul (16|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f   r84.0<1;1,0>:f   {Compacted}
        mul (16|M0)              r14.0<1>:f    acc0.0<1;1,0>:f   r12.0<1;1,0>:f   {Compacted,$6.dst}
        send.ugm (16|M0)         null     r86     r14:2   0x0            0x080E0584           {A@1,$7} // wr:4+2, rd:0; store.ugm.d32.a64.wb.wb
        send.ugm (16|M0)         r16      r10     null:0  a0.0        0x24200500           {ExBSO,$8} // wr:2+0, rd:2; load.ugm.d32.a32.bss[a0.0]
        send.ugm (16|M0)         r18      r86     null:0  0x0            0x08280580           {$9} // wr:4+0, rd:2; load.ugm.d32.a64.ca.ca
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$9.dst}
        add (16|M0)              r18.0<1>:f    r18.0<1;1,0>:f    r16.0<1;1,0>:f   {Compacted,$8.dst}
        mov (8|M0)               r4.0<1>:hf    r18.0<1;1,0>:f                   {F@1}
        mov (8|M8)               r4.8<1>:hf    r19.0<1;1,0>:f                  
        mov (16|M0)              r6.0<1>:ud    r4.0<1;1,0>:uw                   {A@1}
        send.ugm (16|M0)         null     r20     r6:2    a0.0        0x24000B04           {ExBSO,A@1,$10} // wr:2+2, rd:0; store.ugm.d16u32.a32.bss[a0.0]
(~f0.0) goto (16|M0)                         L3936                  L3936                
L3624:
        or (16|M0)               r2.0<1>:d     r44.0<1;1,0>:d    1024:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.3<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$10.src}
        add (16|M0)              r6.0<1>:d     r42.4<0;1,0>:d    r2.0<1;1,0>:d    {Compacted,I@2}
        shl (16|M0)              r8.0<1>:d     r6.0<1;1,0>:d     2:w               {Compacted,I@1}
        send.ugm (16|M0)         r10      r8      null:0  a0.0        0x24200500           {ExBSO,A@1,$11} // wr:2+0, rd:2; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        shl (16|M0)              r12.0<1>:d    r2.0<1;1,0>:d     2:w               {Compacted}
        shl (16|M0)              r22.0<1>:d    r6.0<1;1,0>:d     1:w               {Compacted}
        send.ugm (16|M0)         r14      r12     null:0  a0.0        0x24200500           {ExBSO,A@2,$12} // wr:2+0, rd:2; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        add (16|M0)              r22.0<1>:d    r5.2<0;1,0>:d     r22.0<1;1,0>:d   {Compacted,I@2}
        mad (16|M0)              acc0.0<1>:f   r10.0<1;0>:f      -r82.0<1;0>:f     r42.3<0>:f       {Compacted,$11.dst}
        mul (16|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f   r84.0<1;1,0>:f   {Compacted}
        sync.nop                             null                             {Compacted,$12.dst}
        mul (16|M0)              r16.0<1>:f    acc0.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted,$1.src}
        send.ugm (16|M0)         null     r86     r16:2   0x0            0x080E0584           {A@1,$13} // wr:4+2, rd:0; store.ugm.d32.a64.wb.wb
        send.ugm (16|M0)         r18      r12     null:0  a0.0        0x24200500           {ExBSO,$14} // wr:2+0, rd:2; load.ugm.d32.a32.bss[a0.0]
        send.ugm (16|M0)         r20      r86     null:0  0x0            0x08280580           {$15} // wr:4+0, rd:2; load.ugm.d32.a64.ca.ca
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$15.dst}
        add (16|M0)              r20.0<1>:f    r20.0<1;1,0>:f    r18.0<1;1,0>:f   {Compacted,$14.dst}
        mov (8|M0)               r2.0<1>:hf    r20.0<1;1,0>:f                   {F@1}
        mov (8|M8)               r2.8<1>:hf    r21.0<1;1,0>:f                  
        mov (16|M0)              r8.0<1>:ud    r2.0<1;1,0>:uw                   {A@1}
        send.ugm (16|M0)         null     r22     r8:2    a0.0        0x24000B04           {ExBSO,A@1,$0} // wr:2+2, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L3936:
        join (16|M0)                         L3952                                
L3952:
(W)     mov (8|M0)               r127.0<1>:f   r40.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L3976:
(W)     mov (16|M0)              null<1>:ud    0x6CC691DB:ud                             
(W)     mov (16|M0)              null<1>:ud    0xA9EE625F:ud                             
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
