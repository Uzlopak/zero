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
(W)     mov (8|M0)               r76.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     shl (1|M0)               r2.0<1>:d     r76.1<0;1,0>:d    8:w               {Compacted,A@1}
        add3 (16|M0)             r77.0<1>:d    r2.0<0;0>:d       r1.0<1;0>:uw      r4.0<0>:d        {I@1}
        shl (16|M0)              r79.0<1>:d    r77.0<1;1,0>:d    3:w               {Compacted,I@1}
        sync.nop                             null                             {Compacted,$2.dst}
        cmp (16|M0)   (lt)f1.0   null<1>:d     r79.0<1;1,0>:ud   r5.2<0;1,0>:ud   {I@1}
(~f1.0) goto (16|M0)                         L1888                  L1888                
L376:
(W)     cmp (16|M0)   (eq)f0.1   null<1>:d     r5.3<0;1,0>:d     0:w              
(~f0.1) goto (16|M0)                         L440                  L440                
L408:
        mov (16|M0)              r81.0<1>:d    -1:w                              
        goto (16|M0)                         L440                  L808                
L440:
        join (16|M0)                         L808                                
L456:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r4.3<1>:f     r5.3<0;1,0>:ud                   {Compacted,A@1}
(W)     mov (1|M0)               r10.0<1>:f    0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r9.0<1>:f     r4.3<0;1,0>:f                    {@2,$3}
        mov (16|M0)              r7.0<1>:f     r79.0<1;1,0>:ud                  {Compacted}
        sync.nop                             null                             {Compacted,$3.dst}
(W)     mad (1|M0)               r11.0<1>:f    r9.0<0;0>:f       r10.0<0;0>:f      r9.0<0>:f        {Compacted,F@2}
(W)     mov (1|M0)               r5.0<1>:ud    r4.3<0;1,0>:f                   
        mov (16|M0)              r14.0<1>:ud   r7.0<1;1,0>:f                    {F@2}
        mul (16|M0)              r12.0<1>:f    r7.0<1;1,0>:f     r11.0<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r6.0<1>:d     r5.3<0;1,0>:d     -r5.0<0;1,0>:d   {Compacted,I@2}
        add (16|M0)              r14.0<1>:d    r79.0<1;1,0>:d    -r14.0<1;1,0>:d  {Compacted,I@2}
        mov (16|M0)              r16.0<1>:ud   r12.0<1;1,0>:f                   {F@1}
(W)     mov (1|M0)               r20.0<1>:f    r6.0<0;1,0>:ud                   {Compacted,I@3}
        mov (16|M0)              r21.0<1>:f    r14.0<1;1,0>:ud                  {Compacted,I@2}
        mov (16|M0)              r26.0<1>:f    r16.0<1;1,0>:ud                  {Compacted,I@1}
        mad (16|M0)              acc0.0<1>:f   r7.0<1;0>:f       r26.0<1;0>:f      -r4.3<0>:f       {Compacted,F@1}
        mad (16|M0)              acc2.0<1>:f   r21.0<1;0>:f      r26.0<1;0>:f      -r20.0<0>:f      {Compacted}
        add (16|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f   acc2.0<1;1,0>:f 
        mul (16|M0)              r34.0<1>:f    r11.0<0;1,0>:f    acc0.0<1;1,0>:f 
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
        mov (16|M0)              r38.0<1>:ud   r34.0<1;1,0>:f                   {A@1}
        add (16|M0)              r38.0<1>:d    r38.0<1;1,0>:d    r16.0<1;1,0>:d   {Compacted,I@1}
(W)     mul (8|M0)               acc0.0<1>:d   r38.0<1;1,0>:d    r5.6<0;1,0>:uw   {Compacted,I@1}
        mach (8|M0)              r38.0<1>:d    r38.0<1;1,0>:d    r5.3<0;1,0>:d    {Compacted}
(W)     mul (8|M8)               acc0.0<1>:d   r39.0<1;1,0>:d    r5.6<0;1,0>:uw  
        mach (8|M8)              r39.0<1>:d    r39.0<1;1,0>:d    r5.3<0;1,0>:d    {Compacted}
        add (16|M0)              r40.0<1>:d    r79.0<1;1,0>:d    -r38.0<1;1,0>:d  {Compacted,I@1}
        cmp (16|M0)   (lt)f0.0   null<1>:d     r40.0<1;1,0>:ud   r5.3<0;1,0>:ud   {I@1}
(~f0.0) sel (16|M0)              r44.0<1>:d    r5.3<0;1,0>:d     0:w              
        add3 (16|M0)             r81.0<1>:d    r79.0<1;0>:d      -r38.0<1;0>:d     -r44.0<1>:d      {I@1}
L808:
        join (16|M0)                         L1888                                
L824:
        add (16|M0)              r2.0<1>:d     r79.0<1;1,0>:d    8:w               {Compacted,$1.dst}
        cmp (16|M0)   (gt)f1.1   null<1>:d     r2.0<1;1,0>:ud    r5.2<0;1,0>:ud   {I@1}
(f1.1)  goto (16|M0)                         L1584                  L1584                
L864:
        add (16|M0)              r2.0<1>:d     r81.0<1;1,0>:d    1:w               {Compacted}
        cmp (16|M0)   (eq)f1.0   null<1>:d     r2.0<1;1,0>:d     r5.3<0;1,0>:d    {I@1}
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        shl (16|M0)              r22.0<1>:d    r81.0<1;1,0>:d    2:w               {Compacted}
(f1.0)  mov (16|M0)              r2.0<1>:d     0:w                              
        shl (16|M0)              r6.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@1}
        add (16|M0)              r2.0<1>:d     r2.0<1;1,0>:d     1:w               {Compacted}
        cmp (16|M0)   (eq)f0.1   null<1>:d     r2.0<1;1,0>:d     r5.3<0;1,0>:d    {I@1}
        send.ugm (16|M0)         r26      r22     null:0  a0.0        0x24200500           {ExBSO,$4} // wr:2+0, rd:2; load.ugm.d32.a32.bss[a0.0]
(f0.1)  mov (16|M0)              r2.0<1>:d     0:w                              
        shl (16|M0)              r8.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@1}
        add (16|M0)              r2.0<1>:d     r2.0<1;1,0>:d     1:w               {Compacted}
        cmp (16|M0)   (eq)f0.0   null<1>:d     r2.0<1;1,0>:d     r5.3<0;1,0>:d    {I@1}
        send.ugm (16|M0)         r28      r6      null:0  a0.0        0x24200500           {ExBSO,$5} // wr:2+0, rd:2; load.ugm.d32.a32.bss[a0.0]
(f0.0)  mov (16|M0)              r2.0<1>:d     0:w                              
        shl (16|M0)              r10.0<1>:d    r2.0<1;1,0>:d     2:w               {Compacted,I@1}
        add (16|M0)              r2.0<1>:d     r2.0<1;1,0>:d     1:w               {Compacted}
        cmp (16|M0)   (eq)f1.1   null<1>:d     r2.0<1;1,0>:d     r5.3<0;1,0>:d    {I@1}
        send.ugm (16|M0)         r30      r8      null:0  a0.0        0x24200500           {ExBSO,$6} // wr:2+0, rd:2; load.ugm.d32.a32.bss[a0.0]
(f1.1)  mov (16|M0)              r2.0<1>:d     0:w                              
        shl (16|M0)              r12.0<1>:d    r2.0<1;1,0>:d     2:w               {Compacted,I@1}
        add (16|M0)              r2.0<1>:d     r2.0<1;1,0>:d     1:w               {Compacted}
        cmp (16|M0)   (eq)f1.0   null<1>:d     r2.0<1;1,0>:d     r5.3<0;1,0>:d    {I@1}
        send.ugm (16|M0)         r32      r10     null:0  a0.0        0x24200500           {ExBSO,$7} // wr:2+0, rd:2; load.ugm.d32.a32.bss[a0.0]
(f1.0)  mov (16|M0)              r2.0<1>:d     0:w                              
        shl (16|M0)              r14.0<1>:d    r2.0<1;1,0>:d     2:w               {Compacted,I@1}
        add (16|M0)              r2.0<1>:d     r2.0<1;1,0>:d     1:w               {Compacted}
        cmp (16|M0)   (eq)f0.1   null<1>:d     r2.0<1;1,0>:d     r5.3<0;1,0>:d    {I@1}
        send.ugm (16|M0)         r34      r12     null:0  a0.0        0x24200500           {ExBSO,$8} // wr:2+0, rd:2; load.ugm.d32.a32.bss[a0.0]
(f0.1)  mov (16|M0)              r2.0<1>:d     0:w                              
        shl (16|M0)              r16.0<1>:d    r2.0<1;1,0>:d     2:w               {Compacted,I@1}
        add (16|M0)              r2.0<1>:d     r2.0<1;1,0>:d     1:w               {Compacted}
        cmp (16|M0)   (eq)f0.0   null<1>:d     r2.0<1;1,0>:d     r5.3<0;1,0>:d    {I@1}
        shl (16|M0)              r20.0<1>:d    r2.0<1;1,0>:d     2:w               {Compacted}
(f0.0)  mov (16|M0)              r20.0<1>:d    0:w                              
        send.ugm (16|M0)         r36      r14     null:0  a0.0        0x24200500           {ExBSO,$9} // wr:2+0, rd:2; load.ugm.d32.a32.bss[a0.0]
        send.ugm (16|M0)         r38      r16     null:0  a0.0        0x24200500           {ExBSO,$10} // wr:2+0, rd:2; load.ugm.d32.a32.bss[a0.0]
        send.ugm (16|M0)         r40      r20     null:0  a0.0        0x24200500           {ExBSO,A@1,$11} // wr:2+0, rd:2; load.ugm.d32.a32.bss[a0.0]
        shl (16|M0)              r18.0<1>:d    r77.0<1;1,0>:d    5:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        add (16|M0)              r24.0<1>:d    r18.0<1;1,0>:d    0x10:uw              {I@2}
        add (16|M0)              r74.0<1>:d    r18.0<1;1,0>:d    0x10:uw             
        send.ugm (16|M0)         r42      r18     null:0  a0.0        0x24803500           {ExBSO,$12} // wr:2+0, rd:8; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (16|M0)         r50      r24     null:0  a0.0        0x24803500           {ExBSO,A@2,$13} // wr:2+0, rd:8; load.ugm.d32x4.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$12.dst}
        add (16|M0)              r58.0<1>:f    r42.0<1;1,0>:f    r26.0<1;1,0>:f   {Compacted,$4.dst}
        add (16|M0)              r60.0<1>:f    r44.0<1;1,0>:f    r28.0<1;1,0>:f   {Compacted,$5.dst}
        add (16|M0)              r62.0<1>:f    r46.0<1;1,0>:f    r30.0<1;1,0>:f   {Compacted,$6.dst}
        add (16|M0)              r64.0<1>:f    r48.0<1;1,0>:f    r32.0<1;1,0>:f   {Compacted,$7.dst}
        sync.nop                             null                             {Compacted,$13.dst}
        add (16|M0)              r66.0<1>:f    r50.0<1;1,0>:f    r34.0<1;1,0>:f   {Compacted,$8.dst}
        add (16|M0)              r68.0<1>:f    r52.0<1;1,0>:f    r36.0<1;1,0>:f   {Compacted,$9.dst}
        add (16|M0)              r70.0<1>:f    r54.0<1;1,0>:f    r38.0<1;1,0>:f   {Compacted,$10.dst}
        add (16|M0)              r72.0<1>:f    r56.0<1;1,0>:f    r40.0<1;1,0>:f   {Compacted,$11.dst}
        send.ugm (16|M0)         null     r18     r58:8   a0.0        0x24003504           {ExBSO,A@5,$14} // wr:2+8, rd:0; store.ugm.d32x4.a32.bss[a0.0]
        send.ugm (16|M0)         null     r74     r66:8   a0.0        0x24003504           {ExBSO,A@1,$15} // wr:2+8, rd:0; store.ugm.d32x4.a32.bss[a0.0]
        goto (16|M0)                         L1584                  L1888                
L1584:
        join (16|M0)                         L1888                                
L1600:
(W)     mov (1|M0)               r83.0<1>:d    0:w                              
L1616:
        or (16|M0)               r2.0<1>:d     r79.0<1;1,0>:d    r83.0<0;1,0>:d   {Compacted,I@1}
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        shl (16|M0)              r2.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@2}
        shl (16|M0)              r6.0<1>:d     r81.0<1;1,0>:d    2:w               {Compacted}
        send.ugm (16|M0)         r8       r2      null:0  a0.0        0x24200500           {ExBSO,A@2,$0} // wr:2+0, rd:2; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r83.1<1>:d    r83.0<0;1,0>:d    1:w               {Compacted}
        or (16|M0)               r12.0<1>:d    r83.1<0;1,0>:d    r79.0<1;1,0>:d   {Compacted,I@1}
        send.ugm (16|M0)         r10      r6      null:0  a0.0        0x24200500           {ExBSO,$1} // wr:2+0, rd:2; load.ugm.d32.a32.bss[a0.0]
        cmp (16|M0)   (lt)f1.1   null<1>:d     r12.0<1;1,0>:ud   r5.2<0;1,0>:ud   {I@1}
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
(f1.1)  cmp (16|M0)   (lt)f1.1   null<1>:d     r83.0<0;1,0>:ud   0x7:uw             
        sync.nop                             null                             {Compacted,$1.dst}
        add (16|M0)              r14.0<1>:f    r8.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,$0.dst}
        send.ugm (16|M0)         null     r2      r14:2   a0.0        0x24000504           {ExBSO,A@1,$2} // wr:2+2, rd:0; store.ugm.d32.a32.bss[a0.0]
(~f1.1) goto (16|M0)                         L1888                  L1888                
L1816:
        add (16|M0)              r2.0<1>:d     r81.0<1;1,0>:d    1:w               {Compacted,$2.src}
        cmp (16|M0)   (eq)f0.0   null<1>:d     r2.0<1;1,0>:d     r5.3<0;1,0>:d    {I@1}
(W)     mov (1|M0)               r83.0<1>:d    r83.1<0;1,0>:d                  
(~f0.0) sel (16|M0)              r81.0<1>:d    r2.0<1;1,0>:d     0:w              
(W)     jmpi                                 L1616                                
L1888:
        join (16|M0)                         L1904                                
L1904:
(W)     mov (8|M0)               r127.0<1>:f   r76.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L1928:
(W)     mov (16|M0)              null<1>:ud    0xDCA711B9:ud                             
(W)     mov (16|M0)              null<1>:ud    0x982AFA8E:ud                             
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
