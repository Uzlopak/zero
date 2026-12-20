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
(W)     mov (8|M0)               r8.0<1>:w     0x76543210:v                               {A@1}
(W)     and (1|M0)               r8.4<1>:ud    sr0.0<0;1,0>:ud   16383:w               {A@1}
(W)     and (1|M0)               r8.6<1>:ud    r8.4<0;1,0>:ud    63:w               {A@1}
(W)     asr (1|M0)               r8.5<1>:ud    r8.4<0;1,0>:ud    1:w              
(W)     mov (1|M0)               r18.3<1>:d    -64:w                              
(W)     mov (1|M0)               r18.4<1>:d    -8:w                              
(W)     bfn.0xF8 (1|M0)          r8.4<1>:ud    r8.5<0;0>:ud      r18.3<0;0>:ud     r8.6<0>:ud       {I@2} // s0&s1|s2
        cmp (8|M0)    (lt)f0.1   null<1>:uw    r1.0<1;1,0>:uw    0x480:uw             
(W)     and (1|M0)               r9.0<1>:ud    r8.4<0;1,0>:ud    7:w               {I@2}
(W)     asr (1|M0)               r8.7<1>:ud    r8.4<0;1,0>:ud    1:w              
        mov (8|M0)               r12.0<1>:d    r1.0<1;1,0>:uw                  
(W)     bfn.0xF8 (1|M0)          r8.4<1>:ud    r8.7<0;0>:ud      r18.4<0;0>:ud     r9.0<0>:ud       {I@2} // s0&s1|s2
        and (8|M0)               r10.0<1>:d    r12.0<1;1,0>:d    15:w               {Compacted,I@2}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     mov (1|M0)               r5.7<1>:ud    r8.4<0;1,0>:ud                   {I@2}
(~f0.1) goto (8|M0)                          L784                  L784                
L528:
(W)     mul (1|M0)               r9.1<1>:d     r2.1<0;1,0>:d     1152:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.3<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r9.1<0;1,0>:d     r12.0<1;1,0>:d   {I@2}
        cmp (8|M0)    (lt)f0.0   null<1>:uw    r1.0<1;1,0>:uw    0x80:uw             
        shl (8|M0)               r11.0<1>:d    acc0.0<1;1,0>:d   2:w              
(W)     mov (1|M0)               r18.0<1>:f    0.0:f                               {Compacted}
        sync.nop                             null                             {Compacted,I@1}
        send.ugm (8|M0)          r13      r11     null:0  a0.0        0x22100500           {ExBSO,$3} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r14.0<1>:f    r13.0<1;1,0>:f    0.0:f               {Compacted,$3.dst}
        mad (8|M0)               r15.0<1>:f    r18.0<0;0>:f      r13.0<1;0>:f      r13.0<1>:f       {Compacted,F@2}
(~f0.0) goto (8|M0)                          L784                  L824                
L664:
        or (8|M0)                acc0.0<1>:d   r9.1<0;1,0>:d     r12.0<1;1,0>:d  
(W)     mov (1|M0)               a0.0<1>:ud    r5.3<0;1,0>:d                    {A@1}
        shl (8|M0)               r16.0<1>:d    acc0.0<1;1,0>:d   2:w              
        add (8|M0)               r16.0<1>:d    r16.0<1;1,0>:d    4096:w               {I@1}
        send.ugm (8|M0)          r20      r16     null:0  a0.0        0x22100500           {ExBSO,A@1,$4} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$4.dst}
        add (8|M0)               r14.0<1>:f    r14.0<1;1,0>:f    r20.0<1;1,0>:f   {Compacted,F@2}
        mad (8|M0)               r15.0<1>:f    r15.0<1;0>:f      r20.0<1;0>:f      r20.0<1>:f       {Compacted,F@2}
        goto (8|M0)                          L784                  L824                
L784:
        join (8|M0)                          L824                                
L800:
        mov (8|M0)               r14.0<1>:ud   0x0:ud                              {F@2}
        mov (8|M0)               r15.0<1>:f    0.0:f                               {Compacted}
L824:
        join (8|M0)                          L840                                
L840:
        mov (8|M0)               r21.0<1>:f    r14.0<1;1,0>:f                   {Compacted,I@2}
        mov (8|M0)               r22.0<1>:f    r15.0<1;1,0>:f                   {Compacted,F@2}
        shl (8|M0)               r17.0<1>:d    r12.0<1;1,0>:d    3:w               {Compacted}
        send.slm (8|M0)          null     r17     r21:2   0x0            0x02001504           {A@1,$5} // wr:1+2, rd:0; store.slm.d32x2.a32
(W)     send.slm (1|M0)          r19      r2      null:0  0x0            0x0210001F           {$6} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r23.2<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r23.10<1>:ub  r2.11<0;1,0>:ub                  {F@1}
(W)     mov (8|M0)               null<1>:ud    r19.0<1;1,0>:ud                  {$6.dst}
(W)     send.gtwy (1|M0)         null     r23     null:0  0x0            0x02000004           {A@2,$7} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        xor (8|M0)               r24.0<1>:d    r17.0<1;1,0>:d    64:w               {Compacted}
        cmp (8|M0)    (eq)f1.1   null<1>:d     r10.0<1;1,0>:d    0:w              
        send.slm (8|M0)          r25      r24     null:0  0x0            0x02201500           {A@2,$8} // wr:1+0, rd:2; load.slm.d32x2.a32
        add (8|M0)               r27.0<1>:f    r14.0<1;1,0>:f    r25.0<1;1,0>:f   {Compacted,$8.dst}
        add (8|M0)               r28.0<1>:f    r15.0<1;1,0>:f    r26.0<1;1,0>:f   {Compacted}
(W)     mov (4|M0)               r29.0<1>:ud   r27.4<1;1,0>:ud                  {F@2}
(W)     mov (4|M0)               r29.4<1>:ud   r27.0<1;1,0>:ud                 
(W)     mov (4|M0)               r30.0<1>:ud   r28.4<1;1,0>:ud                  {F@1}
(W)     mov (4|M0)               r30.4<1>:ud   r28.0<1;1,0>:ud                 
        add (8|M0)               r27.0<1>:f    r27.0<1;1,0>:f    r29.0<1;1,0>:f   {Compacted,A@3}
        add (8|M0)               r28.0<1>:f    r28.0<1;1,0>:f    r30.0<1;1,0>:f   {Compacted,A@1}
(W)     mov (2|M0)               r31.0<4>:ud   r27.2<4;1,0>:ud                  {F@2}
(W)     mov (2|M0)               r31.2<4>:ud   r27.0<4;1,0>:ud                 
(W)     mov (2|M0)               r33.0<4>:ud   r28.2<4;1,0>:ud                  {F@1}
(W)     mov (2|M0)               r31.1<4>:ud   r27.3<4;1,0>:ud                 
(W)     mov (2|M0)               r33.2<4>:ud   r28.0<4;1,0>:ud                 
(W)     mov (2|M0)               r31.3<4>:ud   r27.1<4;1,0>:ud                 
(W)     mov (2|M0)               r33.1<4>:ud   r28.3<4;1,0>:ud                 
(W)     mov (2|M0)               r33.3<4>:ud   r28.1<4;1,0>:ud                 
        add (8|M0)               r32.0<1>:f    r27.0<1;1,0>:f    r31.0<1;1,0>:f   {Compacted,A@3}
        add (8|M0)               r34.0<1>:f    r28.0<1;1,0>:f    r33.0<1;1,0>:f   {Compacted,I@1}
(W)     mov (4|M0)               r36.0<2>:ud   r32.1<2;1,0>:ud                  {F@2}
(W)     mov (4|M0)               r36.1<2>:ud   r32.0<2;1,0>:ud                 
(W)     mov (4|M0)               r38.0<2>:ud   r34.1<2;1,0>:ud                  {F@1}
(W)     mov (4|M0)               r38.1<2>:ud   r34.0<2;1,0>:ud                 
(W)     mov (8|M0)               r35.0<1>:f    r36.0<1;1,0>:f                   {Compacted,A@3}
(W)     mov (8|M0)               r37.0<1>:f    r38.0<1;1,0>:f                   {Compacted,A@1}
(~f1.1) goto (8|M0)                          L1416                  L1416                
L1344:
        shr (8|M0)               r39.0<1>:ud   r12.0<1;1,0>:ud   1:w              
        sync.nop                             null                             {Compacted,$1.dst}
        add (8|M0)               r3.0<1>:f     r32.0<1;1,0>:f    r35.0<1;1,0>:f   {Compacted,F@2}
        add (8|M0)               r4.0<1>:f     r34.0<1;1,0>:f    r37.0<1;1,0>:f   {Compacted,F@2}
        add (8|M0)               r39.0<1>:d    r39.0<1;1,0>:d    8192:w               {I@1}
        send.slm (8|M0)          null     r39     r3:2    0x0            0x02001504           {A@1,$9} // wr:1+2, rd:0; store.slm.d32x2.a32
L1416:
        join (8|M0)                          L1432                                
L1432:
(W)     send.slm (1|M0)          r40      r2      null:0  0x0            0x0210001F           {$10} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r41.2<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r41.10<1>:ub  r2.11<0;1,0>:ub                  {F@1}
(W)     mov (8|M0)               null<1>:ud    r40.0<1;1,0>:ud                  {$10.dst}
(W)     send.gtwy (1|M0)         null     r41     null:0  0x0            0x02000004           {A@2,$11} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        shl (8|M0)               r42.0<1>:d    r10.0<1;1,0>:d    3:w               {Compacted}
        or (8|M0)                r43.0<1>:d    r42.0<1;1,0>:d    8192:w               {I@1}
        or (8|M0)                r46.0<1>:d    r42.0<1;1,0>:d    8320:w              
        send.slm (8|M0)          r44      r43     null:0  0x0            0x02201500           {A@2,$12} // wr:1+0, rd:2; load.slm.d32x2.a32
        send.slm (8|M0)          r47      r46     null:0  0x0            0x02201500           {A@1,$13} // wr:1+0, rd:2; load.slm.d32x2.a32
        or (8|M0)                r51.0<1>:d    r42.0<1;1,0>:d    8448:w              
        or (8|M0)                r54.0<1>:d    r42.0<1;1,0>:d    8576:w              
        send.slm (8|M0)          r52      r51     null:0  0x0            0x02201500           {A@2,$14} // wr:1+0, rd:2; load.slm.d32x2.a32
        send.slm (8|M0)          r55      r54     null:0  0x0            0x02201500           {A@1,$15} // wr:1+0, rd:2; load.slm.d32x2.a32
        add (8|M0)               acc0.0<1>:f   r44.0<1;1,0>:f    0.0:f               {Compacted,$12.dst}
        add (8|M0)               acc1.0<1>:f   r45.0<1;1,0>:f    0.0:f               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r47.0<1;1,0>:f   {Compacted,$13.dst}
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r48.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r52.0<1;1,0>:f   {Compacted,$14.dst}
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r53.0<1;1,0>:f   {Compacted}
        add (8|M0)               r6.0<1>:f     acc0.0<1;1,0>:f   r55.0<1;1,0>:f   {Compacted,$15.dst}
        add (8|M0)               r7.0<1>:f     acc1.0<1;1,0>:f   r56.0<1;1,0>:f   {Compacted}
        send.slm (8|M0)          null     r17     r6:2    0x0            0x02001504           {A@1,$0} // wr:1+2, rd:0; store.slm.d32x2.a32
(W)     send.slm (1|M0)          r57      r2      null:0  0x0            0x0210001F           {$2} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r58.2<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r58.10<1>:ub  r2.11<0;1,0>:ub                  {F@1}
(W)     mov (8|M0)               null<1>:ud    r57.0<1;1,0>:ud                  {$2.dst}
(W)     send.gtwy (1|M0)         null     r58     null:0  0x0            0x02000004           {A@2,$3} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        send.slm (8|M0)          r59      r24     null:0  0x0            0x02201500           {$4} // wr:1+0, rd:2; load.slm.d32x2.a32
        add (8|M0)               r61.0<1>:f    r6.0<1;1,0>:f     r59.0<1;1,0>:f   {Compacted,$4.dst}
        add (8|M0)               r62.0<1>:f    r7.0<1;1,0>:f     r60.0<1;1,0>:f   {Compacted}
(W)     mov (4|M0)               r63.0<1>:ud   r61.4<1;1,0>:ud                  {F@2}
(W)     mov (4|M0)               r63.4<1>:ud   r61.0<1;1,0>:ud                 
(W)     mov (4|M0)               r64.0<1>:ud   r62.4<1;1,0>:ud                  {F@1}
(W)     mov (4|M0)               r64.4<1>:ud   r62.0<1;1,0>:ud                 
        add (8|M0)               r61.0<1>:f    r61.0<1;1,0>:f    r63.0<1;1,0>:f   {Compacted,A@3}
        add (8|M0)               r62.0<1>:f    r62.0<1;1,0>:f    r64.0<1;1,0>:f   {Compacted,A@1}
(W)     mov (2|M0)               r65.0<4>:ud   r61.2<4;1,0>:ud                  {F@2}
(W)     mov (2|M0)               r65.2<4>:ud   r61.0<4;1,0>:ud                 
(W)     mov (2|M0)               r67.0<4>:ud   r62.2<4;1,0>:ud                  {F@1}
(W)     mov (2|M0)               r65.1<4>:ud   r61.3<4;1,0>:ud                 
(W)     mov (2|M0)               r67.2<4>:ud   r62.0<4;1,0>:ud                 
(W)     mov (2|M0)               r65.3<4>:ud   r61.1<4;1,0>:ud                 
(W)     mov (2|M0)               r67.1<4>:ud   r62.3<4;1,0>:ud                 
(W)     mov (2|M0)               r67.3<4>:ud   r62.1<4;1,0>:ud                 
        add (8|M0)               r66.0<1>:f    r61.0<1;1,0>:f    r65.0<1;1,0>:f   {Compacted,A@3}
        add (8|M0)               r68.0<1>:f    r62.0<1;1,0>:f    r67.0<1;1,0>:f   {Compacted,I@1}
(W)     mov (4|M0)               r70.0<2>:ud   r66.1<2;1,0>:ud                  {F@2}
(W)     mov (4|M0)               r70.1<2>:ud   r66.0<2;1,0>:ud                 
(W)     mov (4|M0)               r72.0<2>:ud   r68.1<2;1,0>:ud                  {F@1}
(W)     mov (4|M0)               r72.1<2>:ud   r68.0<2;1,0>:ud                 
(W)     mov (8|M0)               r69.0<1>:f    r70.0<1;1,0>:f                   {Compacted,A@3}
(W)     mov (8|M0)               r71.0<1>:f    r72.0<1;1,0>:f                   {Compacted,A@1}
(~f0.1) goto (8|M0)                          L3048                  L3048                
L2176:
(W)     mul (1|M0)               r18.2<1>:d    r2.1<0;1,0>:d     1152:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.3<0;1,0>:d                    {A@1}
        add (8|M0)               r77.0<1>:d    r18.2<0;1,0>:d    r12.0<1;1,0>:d   {Compacted,I@2}
        shl (8|M0)               r88.0<1>:w    r1.0<1;1,0>:w     2:w              
        shl (8|M0)               r78.0<1>:d    r77.0<1;1,0>:d    2:w               {Compacted,I@2}
        mov (8|M0)               r89.0<1>:d    r88.0<1;1,0>:uw                  {I@2}
        send.ugm (8|M0)          r81      r78     null:0  a0.0        0x22100500           {ExBSO,A@2,$6} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        add (8|M0)               r73.0<1>:f    r66.0<1;1,0>:f    r69.0<1;1,0>:f   {Compacted,F@2}
        add (8|M0)               acc2.0<1>:f   r68.0<1;1,0>:f    r71.0<1;1,0>:f   {Compacted,F@2}
        mul (8|M0)               r74.0<1>:f    r73.0<1;1,0>:f    0x3A638E39:f               {F@2}
        sync.nop                             null                             {Compacted,I@2}
        send.ugm (8|M0)          r90      r89     null:0  a0.0        0x22100500           {ExBSO,$8} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               r18.1<1>:f    0x3A638E39:f                              
        mul (8|M0)               acc3.0<1>:f   r74.0<1;1,0>:f    r74.0<1;1,0>:f   {Compacted,F@2}
(W)     mul (1|M0)               r9.2<1>:d     r5.7<0;1,0>:d     32:w              
        mad (8|M0)               acc2.0<1>:f   -acc3.0<1;0>:f    acc2.0<1;0>:f     r18.1<0>:f       {F@2}
        shl (8|M0)               r83.0<1>:d    r8.0<1;1,0>:uw    2:w              
        add (8|M0)               r80.0<1>:f    acc2.0<1;1,0>:f   1e-06:f              
        add (8|M0)               r83.0<1>:d    r9.2<0;1,0>:d     r83.0<1;1,0>:d   {Compacted,I@1}
        sync.nop                             null                             {Compacted,F@1}
        math.rsqt (8|M0)         r75.0<1>:f    r80.0<1;1,0>:f                   {$10}
        addc (8|M0)              r84.0<1>:ud   r5.0<0;1,0>:ud    r83.0<1;1,0>:ud  {AccWrEn,Compacted,I@1}
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mov (8|M0)               r85.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        cmp (8|M0)    (lt)f1.0   null<1>:uw    r1.0<1;1,0>:uw    0x80:uw             
        add (8|M0)               r86.1<2>:ud   r85.0<1;1,0>:ud   r5.1<0;1,0>:ud   {I@2}
        mov (8|M0)               r86.0<2>:d    r84.0<1;1,0>:d                  
        shl (8|M0)               r95.0<1>:d    r77.0<1;1,0>:d    1:w               {Compacted}
        add (8|M0)               r95.0<1>:d    r5.2<0;1,0>:d     r95.0<1;1,0>:d   {Compacted,I@1}
        mad (8|M0)               acc0.0<1>:f   r81.0<1;0>:f      -r73.0<1;0>:f     r18.1<0>:f       {Compacted,$6.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r75.0<1;1,0>:f   {Compacted,$10.dst}
        mul (8|M0)               r91.0<1>:f    acc0.0<1;1,0>:f   r90.0<1;1,0>:f   {Compacted,$8.dst}
        sync.nop                             null                             {F@1}
        send.ugm (8|M0)          r93      r89     null:0  a0.0        0x22100500           {ExBSO,$13} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        mov (8|M0)               r92.0<1>:f    r91.0<1;1,0>:f
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        add (8|M0)               r92.0<1>:f    r92.0<1;1,0>:f    r93.0<1;1,0>:f   {Compacted,$13.dst}
        mov (8|M0)               r94.0<1>:hf   r92.0<1;1,0>:f                   {F@1}
        mov (8|M0)               r96.0<1>:ud   r94.0<1;1,0>:uw                  {F@1}
        send.ugm (8|M0)          null     r95     r96:1   a0.0        0x22000B04           {ExBSO,A@1,$15} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
(~f1.0) goto (8|M0)                          L3048                  L3048                
L2728:
        add3 (8|M0)              acc0.0<1>:d   r18.2<0;0>:d      r12.0<1;0>:d      1024:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.3<0;1,0>:d                    {A@1}
        shl (8|M0)               r98.0<1>:d    acc0.0<1;1,0>:d   2:w              
        or (8|M0)                r101.0<1>:w   r88.0<1;1,0>:w    4096:w              
        shl (8|M0)               r107.0<1>:d   acc0.0<1;1,0>:d   1:w              
        send.ugm (8|M0)          r100     r98     null:0  a0.0        0x22100500           {ExBSO,A@3,$2} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        mov (8|M0)               r102.0<1>:d   r101.0<1;1,0>:uw                 {I@3}
        add (8|M0)               r107.0<1>:d   r5.2<0;1,0>:d     r107.0<1;1,0>:d  {Compacted,I@3}
        send.ugm (8|M0)          r103     r102    null:0  a0.0        0x22100500           {ExBSO,A@2,$4} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:f   r100.0<1;0>:f     -r73.0<1;0>:f     r18.1<0>:f       {Compacted,$2.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r75.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r99.0<1>:f    acc0.0<1;1,0>:f   r103.0<1;1,0>:f  {Compacted,$4.dst}
        sync.nop                             null                             {F@1}
        send.ugm (8|M0)          r105     r102    null:0  a0.0        0x22100500           {ExBSO,$8} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        mov (8|M0)               r104.0<1>:f   r99.0<1;1,0>:f
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        add (8|M0)               r104.0<1>:f   r104.0<1;1,0>:f   r105.0<1;1,0>:f  {Compacted,$8.dst}
        mov (8|M0)               r106.0<1>:hf  r104.0<1;1,0>:f                  {F@1}
        mov (8|M0)               r108.0<1>:ud  r106.0<1;1,0>:uw                 {F@1}
        send.ugm (8|M0)          null     r107    r108:1  a0.0        0x22000B04           {ExBSO,A@1,$13} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L3048:
        join (8|M0)                          L3064                                
L3064:
(W)     mov (8|M0)               r127.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L3088:
(W)     mov (16|M0)              null<1>:ud    0xD6216B1E:ud                             
(W)     mov (16|M0)              null<1>:ud    0x877F88FD:ud                             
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
