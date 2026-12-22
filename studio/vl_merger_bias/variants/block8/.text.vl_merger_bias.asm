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
        add3 (8|M0)              r6.0<1>:d     r3.0<0;0>:d       r1.0<1;0>:uw      r4.0<0>:d        {I@1}
        shl (8|M0)               r7.0<1>:d     r6.0<1;1,0>:d     3:w               {Compacted,I@1}
        sync.nop                             null                             {Compacted,$2.dst}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r7.0<1;1,0>:ud    r5.2<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L1840                  L1840                
L376:
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r5.3<0;1,0>:d     0:w              
(~f0.1) goto (8|M0)                          L440                  L440                
L408:
        mov (8|M0)               r8.0<1>:d     -1:w                              
        goto (8|M0)                          L440                  L808                
L440:
        join (8|M0)                          L808                                
L456:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r4.3<1>:f     r5.3<0;1,0>:ud                   {Compacted,A@1}
(W)     mov (1|M0)               r3.6<1>:f     0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r4.4<1>:f     r4.3<0;1,0>:f                    {@2,$3}
        mov (8|M0)               r9.0<1>:f     r7.0<1;1,0>:ud                   {Compacted}
        sync.nop                             null                             {Compacted,$3.dst}
(W)     mad (1|M0)               r3.3<1>:f     r4.4<0;0>:f       r3.6<0;0>:f       r4.4<0>:f        {F@2}
(W)     mov (1|M0)               r3.1<1>:ud    r4.3<0;1,0>:f                   
        mov (8|M0)               r11.0<1>:ud   r9.0<1;1,0>:f                    {F@2}
        mul (8|M0)               r10.0<1>:f    r9.0<1;1,0>:f     r3.3<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r3.2<1>:d     r5.3<0;1,0>:d     -r3.1<0;1,0>:d   {I@2}
        add (8|M0)               r11.0<1>:d    r7.0<1;1,0>:d     -r11.0<1;1,0>:d  {Compacted,I@2}
        mov (8|M0)               r12.0<1>:ud   r10.0<1;1,0>:f                   {F@1}
(W)     mov (1|M0)               r4.5<1>:f     r3.2<0;1,0>:ud                   {I@3}
        mov (8|M0)               r13.0<1>:f    r11.0<1;1,0>:ud                  {Compacted,I@2}
        mov (8|M0)               r18.0<1>:f    r12.0<1;1,0>:ud                  {Compacted,I@1}
        mad (8|M0)               acc0.0<1>:f   r9.0<1;0>:f       r18.0<1;0>:f      -r4.3<0>:f       {Compacted,F@1}
        mad (8|M0)               acc1.0<1>:f   r13.0<1;0>:f      r18.0<1;0>:f      -r4.5<0>:f       {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mul (8|M0)               r17.0<1>:f    r3.3<0;1,0>:f     acc0.0<1;1,0>:f 
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
        mov (8|M0)               r19.0<1>:ud   r17.0<1;1,0>:f                   {A@1}
        add (8|M0)               r19.0<1>:d    r19.0<1;1,0>:d    r12.0<1;1,0>:d   {Compacted,I@1}
(W)     mul (8|M0)               acc0.0<1>:d   r19.0<1;1,0>:d    r5.6<0;1,0>:uw   {Compacted,I@1}
        mach (8|M0)              r19.0<1>:d    r19.0<1;1,0>:d    r5.3<0;1,0>:d    {Compacted}
        add (8|M0)               r20.0<1>:d    r7.0<1;1,0>:d     -r19.0<1;1,0>:d  {Compacted,I@1}
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r20.0<1;1,0>:ud   r5.3<0;1,0>:ud   {I@1}
(~f0.0) sel (8|M0)               r24.0<1>:d    r5.3<0;1,0>:d     0:w              
        add3 (8|M0)              r8.0<1>:d     r7.0<1;0>:d       -r19.0<1;0>:d     -r24.0<1>:d      {I@1}
L808:
        join (8|M0)                          L1840                                
L824:
        add (8|M0)               r21.0<1>:d    r7.0<1;1,0>:d     8:w               {Compacted}
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r21.0<1;1,0>:ud   r5.2<0;1,0>:ud   {I@1}
(f1.1)  goto (8|M0)                          L1512                  L1512                
L864:
        add (8|M0)               r25.0<1>:d    r8.0<1;1,0>:d     1:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        cmp (8|M0)    (eq)f1.0   null<1>:d     r25.0<1;1,0>:d    r5.3<0;1,0>:d    {I@2}
        shl (8|M0)               r22.0<1>:d    r8.0<1;1,0>:d     2:w               {Compacted}
        shl (8|M0)               r40.0<1>:d    r6.0<1;1,0>:d     5:w               {Compacted}
        send.ugm (8|M0)          r23      r22     null:0  a0.0        0x22100500           {ExBSO,A@2,$4} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(f1.0)  mov (8|M0)               r25.0<1>:d    0:w                              
        shl (8|M0)               r26.0<1>:d    r25.0<1;1,0>:d    2:w               {Compacted,I@1}
        add (8|M0)               r25.0<1>:d    r25.0<1;1,0>:d    1:w               {Compacted}
        send.ugm (8|M0)          r27      r26     null:0  a0.0        0x22100500           {ExBSO,A@2,$5} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        cmp (8|M0)    (eq)f0.1   null<1>:d     r25.0<1;1,0>:d    r5.3<0;1,0>:d    {I@1}
(f0.1)  mov (8|M0)               r25.0<1>:d    0:w                              
        shl (8|M0)               r28.0<1>:d    r25.0<1;1,0>:d    2:w               {Compacted,I@1}
        add (8|M0)               r25.0<1>:d    r25.0<1;1,0>:d    1:w               {Compacted}
        send.ugm (8|M0)          r29      r28     null:0  a0.0        0x22100500           {ExBSO,A@2,$6} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        cmp (8|M0)    (eq)f0.0   null<1>:d     r25.0<1;1,0>:d    r5.3<0;1,0>:d    {I@1}
(f0.0)  mov (8|M0)               r25.0<1>:d    0:w                              
        shl (8|M0)               r30.0<1>:d    r25.0<1;1,0>:d    2:w               {Compacted,I@1}
        add (8|M0)               r25.0<1>:d    r25.0<1;1,0>:d    1:w               {Compacted}
        send.ugm (8|M0)          r31      r30     null:0  a0.0        0x22100500           {ExBSO,A@2,$7} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        cmp (8|M0)    (eq)f1.1   null<1>:d     r25.0<1;1,0>:d    r5.3<0;1,0>:d    {I@1}
(f1.1)  mov (8|M0)               r25.0<1>:d    0:w                              
        shl (8|M0)               r32.0<1>:d    r25.0<1;1,0>:d    2:w               {Compacted,I@1}
        add (8|M0)               r25.0<1>:d    r25.0<1;1,0>:d    1:w               {Compacted}
        send.ugm (8|M0)          r33      r32     null:0  a0.0        0x22100500           {ExBSO,A@2,$8} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        cmp (8|M0)    (eq)f1.0   null<1>:d     r25.0<1;1,0>:d    r5.3<0;1,0>:d    {I@1}
(f1.0)  mov (8|M0)               r25.0<1>:d    0:w                              
        shl (8|M0)               r34.0<1>:d    r25.0<1;1,0>:d    2:w               {Compacted,I@1}
        add (8|M0)               r25.0<1>:d    r25.0<1;1,0>:d    1:w               {Compacted}
        send.ugm (8|M0)          r35      r34     null:0  a0.0        0x22100500           {ExBSO,A@2,$9} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        cmp (8|M0)    (eq)f0.1   null<1>:d     r25.0<1;1,0>:d    r5.3<0;1,0>:d    {I@1}
(f0.1)  mov (8|M0)               r25.0<1>:d    0:w                              
        shl (8|M0)               r36.0<1>:d    r25.0<1;1,0>:d    2:w               {Compacted,I@1}
        add (8|M0)               r25.0<1>:d    r25.0<1;1,0>:d    1:w               {Compacted}
        send.ugm (8|M0)          r37      r36     null:0  a0.0        0x22100500           {ExBSO,A@2,$10} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        cmp (8|M0)    (eq)f0.0   null<1>:d     r25.0<1;1,0>:d    r5.3<0;1,0>:d    {I@1}
        shl (8|M0)               r38.0<1>:d    r25.0<1;1,0>:d    2:w               {Compacted}
(f0.0)  mov (8|M0)               r38.0<1>:d    0:w                              
        send.ugm (8|M0)          r39      r38     null:0  a0.0        0x22100500           {ExBSO,A@1,$11} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r41      r40     null:0  a0.0        0x22804500           {ExBSO,$12} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$12.dst}
        add (8|M0)               r49.0<1>:f    r41.0<1;1,0>:f    r23.0<1;1,0>:f   {Compacted,$4.dst}
        add (8|M0)               r50.0<1>:f    r42.0<1;1,0>:f    r27.0<1;1,0>:f   {Compacted,$5.dst}
        add (8|M0)               r51.0<1>:f    r43.0<1;1,0>:f    r29.0<1;1,0>:f   {Compacted,$6.dst}
        add (8|M0)               r52.0<1>:f    r44.0<1;1,0>:f    r31.0<1;1,0>:f   {Compacted,$7.dst}
        add (8|M0)               r53.0<1>:f    r45.0<1;1,0>:f    r33.0<1;1,0>:f   {Compacted,$8.dst}
        add (8|M0)               r54.0<1>:f    r46.0<1;1,0>:f    r35.0<1;1,0>:f   {Compacted,$9.dst}
        add (8|M0)               r55.0<1>:f    r47.0<1;1,0>:f    r37.0<1;1,0>:f   {Compacted,$10.dst}
        add (8|M0)               r56.0<1>:f    r48.0<1;1,0>:f    r39.0<1;1,0>:f   {Compacted,$11.dst}
        send.ugm (8|M0)          null     r40     r49:8   a0.0        0x22004504           {ExBSO,A@1,$13} // wr:1+8, rd:0; store.ugm.d32x8.a32.bss[a0.0]
        goto (8|M0)                          L1512                  L1840                
L1512:
        join (8|M0)                          L1840                                
L1528:
(W)     mov (1|M0)               r3.4<1>:d     0:w                              
L1544:
        or (8|M0)                acc0.0<1>:d   r7.0<1;1,0>:d     r3.4<0;1,0>:d    {I@1}
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        shl (8|M0)               r57.0<1>:d    acc0.0<1;1,0>:d   2:w               {$14.src}
        shl (8|M0)               r59.0<1>:d    r8.0<1;1,0>:d     2:w               {Compacted}
(W)     add (1|M0)               r3.5<1>:d     r3.4<0;1,0>:d     1:w              
        send.ugm (8|M0)          r58      r57     null:0  a0.0        0x22100500           {ExBSO,A@3,$15} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        or (8|M0)                r62.0<1>:d    r3.5<0;1,0>:d     r7.0<1;1,0>:d    {Compacted,I@2}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r62.0<1;1,0>:ud   r5.2<0;1,0>:ud   {I@1}
        send.ugm (8|M0)          r60      r59     null:0  a0.0        0x22100500           {ExBSO,$0} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
(f1.1)  cmp (8|M0)    (lt)f1.1   null<1>:ud    r3.4<0;1,0>:ud    0x7:uw             
        sync.nop                             null                             {Compacted,$0.dst}
        add (8|M0)               r61.0<1>:f    r58.0<1;1,0>:f    r60.0<1;1,0>:f   {Compacted,$15.dst}
        send.ugm (8|M0)          null     r57     r61:1   a0.0        0x22000504           {ExBSO,A@1,$14} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
(~f1.1) goto (8|M0)                          L1840                  L1840                
L1768:
        add (8|M0)               r63.0<1>:d    r8.0<1;1,0>:d     1:w               {Compacted}
(W)     mov (1|M0)               r3.4<1>:d     r3.5<0;1,0>:d                   
        cmp (8|M0)    (eq)f0.0   null<1>:d     r63.0<1;1,0>:d    r5.3<0;1,0>:d    {I@2}
(~f0.0) sel (8|M0)               r8.0<1>:d     r63.0<1;1,0>:d    0:w              
(W)     jmpi                                 L1544                                
L1840:
        join (8|M0)                          L1856                                
L1856:
(W)     mov (8|M0)               r127.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L1880:
(W)     mov (16|M0)              null<1>:ud    0xAC941ED0:ud                             
(W)     mov (16|M0)              null<1>:ud    0xC2339F68:ud                             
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
