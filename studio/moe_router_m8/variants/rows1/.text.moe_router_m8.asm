// Variant rows1: moe_router_m8.cl with R = 1 (one row per subgroup, grid (n + 7) / 8). ocloc compile and disasm output, not hand-edited.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r38.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     shl (1|M0)               r2.5<1>:d     r38.1<0;1,0>:d    3:w               {A@1}
(W)     and (1|M0)               r39.0<1>:d    r2.0<0;1,0>:d     2147483647:d              
(W)     add (1|M0)               r39.1<1>:d    r38.8<0;1,0>:ub   r2.5<0;1,0>:d    {I@2}
(W)     cmp (16|M0)   (lt)f1.0   null<1>:d     r39.1<0;1,0>:ud   r39.0<0;1,0>:ud  {I@1}
(~f1.0) goto (16|M0)                         L7168                  L7168                
L192:
(W)     add (1|M0)               r2.5<1>:d     r39.0<0;1,0>:d    -1:w               {Compacted}
(W)     cmp (16|M0)   (lt)f0.1   null<1>:d     r1.7<0;1,0>:ud    0x80:uw             
(W)     sel (1|M0)    (lt)f0.0   r3.0<1>:ud    r39.1<0;1,0>:ud   r2.5<0;1,0>:ud   {I@2}
(W)     mov (8|M0)               r40.0<1>:w    0x76543210:v                              
(W)     mul (1|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r1.14<0;1,0>:uw  {Compacted,I@2}
(W)     add (8|M0)               r40.8<1>:w    r40.0<1;1,0>:w    8:w               {I@2}
(W)     mach (1|M0)              r41.0<1>:d    r3.0<0;1,0>:d     r1.7<0;1,0>:d    {Compacted}
(~f0.1) goto (16|M0)                         L440                  L440                
L296:
        mov (16|M0)              r42.0<1>:ud   0x0:ud                             
        mov (16|M0)              r44.0<1>:ud   0x0:ud                             
        mov (16|M0)              r46.0<1>:ud   0x0:ud                             
        mov (16|M0)              r48.0<1>:ud   0x0:ud                             
        mov (16|M0)              r50.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r52.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r54.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r56.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r39.2<1>:d    r41.0<0;1,0>:d                   {I@6}
(W)     mov (2|M0)               r76.4<1>:d    0:w                              
        goto (16|M0)                         L440                  L4080                
L440:
        join (16|M0)                         L4080                                
L456:
(W)     cmp (16|M0)   (gt)f0.0   null<1>:d     r2.0<0;1,0>:d     -1:w              
(W)     cmp (16|M0)   (eq)f1.1   null<1>:d     r1.6<0;1,0>:d     0:w              
(W)     cmp (16|M0)   (gt)f0.1   null<1>:d     r1.6<0;1,0>:ud    0x2:uw             
(W)     mov (1|M0)               r77.7<1>:uw   f0.0<0;1,0>:uw                  
(W)     mov (1|M0)               r77.6<1>:uw   f1.1<0;1,0>:uw                  
(W)     cmp (16|M0)   (gt)f0.0   null<1>:d     r1.6<0;1,0>:ud    0x3:uw             
(W)     cmp (16|M0)   (gt)f1.1   null<1>:d     r1.6<0;1,0>:ud    0x4:uw             
(W)     cmp (16|M0)   (gt)f1.0   null<1>:d     r1.6<0;1,0>:ud    0x1:uw             
        mov (16|M0)              r58.0<1>:d    r40.0<1;1,0>:uw                 
        mov (16|M0)              r42.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r44.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r46.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r48.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r50.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r52.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r54.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r56.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r77.4<1>:uw   f0.1<0;1,0>:uw                  
(W)     mov (1|M0)               r76.14<1>:uw  f0.0<0;1,0>:uw                   {Compacted}
(W)     mov (1|M0)               r76.13<1>:uw  f1.1<0;1,0>:uw                  
(W)     cmp (16|M0)   (gt)f0.1   null<1>:d     r1.6<0;1,0>:ud    0x5:uw             
(W)     cmp (16|M0)   (gt)f0.0   null<1>:d     r1.6<0;1,0>:ud    0x6:uw             
(W)     cmp (16|M0)   (gt)f1.1   null<1>:d     r1.6<0;1,0>:ud    0x7:uw             
(W)     shl (1|M0)               r39.3<1>:d    r1.7<0;1,0>:d     3:w              
(W)     shl (1|M0)               r39.4<1>:d    r1.7<0;1,0>:d     4:w              
(W)     mov (1|M0)               r77.0<1>:d    128:w                              
(W)     mov (1|M0)               r76.4<1>:d    0:w                              
(W)     mov (1|M0)               r77.1<1>:d    r41.0<0;1,0>:d                  
(W)     mov (1|M0)               r77.5<1>:uw   f1.0<0;1,0>:uw                  
L848:
(W)     mov (1|M0)               f1.0<1>:uw    r77.7<0;1,0>:uw                 
(W)     add (1|M0)               r77.5<1>:d    r77.1<0;1,0>:d    128:w               {I@3}
(f1.0)  goto (16|M0)                         L1320                  L1320                
L896:
        add (16|M0)              r4.0<1>:d     r77.1<0;1,0>:d    r58.0<1;1,0>:d   {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
        shl (16|M0)              r6.0<1>:d     r4.0<1;1,0>:d     1:w               {Compacted,I@2}
        add (16|M0)              r8.0<1>:d     r6.0<1;1,0>:d     32:w               {Compacted,I@1}
        add (16|M0)              r10.0<1>:d    r6.0<1;1,0>:d     64:w               {Compacted}
        add (16|M0)              r12.0<1>:d    r6.0<1;1,0>:d     96:w               {Compacted}
        add (16|M0)              r14.0<1>:d    r6.0<1;1,0>:d     128:w               {Compacted}
        add (16|M0)              r16.0<1>:d    r6.0<1;1,0>:d     160:w               {Compacted}
        add (16|M0)              r18.0<1>:d    r6.0<1;1,0>:d     192:w               {Compacted}
        add (16|M0)              r20.0<1>:d    r6.0<1;1,0>:d     224:w               {Compacted}
        send.ugm (16|M0)         r22      r6      null:0  a0.0        0x24200B00           {ExBSO,$1} // wr:2+0, rd:2; load.ugm.d16u32.a32.bss[a0.0]
        send.ugm (16|M0)         r24      r8      null:0  a0.0        0x24200B00           {ExBSO,A@7,$2} // wr:2+0, rd:2; load.ugm.d16u32.a32.bss[a0.0]
        send.ugm (16|M0)         r26      r10     null:0  a0.0        0x24200B00           {ExBSO,A@6,$3} // wr:2+0, rd:2; load.ugm.d16u32.a32.bss[a0.0]
        send.ugm (16|M0)         r4       r12     null:0  a0.0        0x24200B00           {ExBSO,A@5,$4} // wr:2+0, rd:2; load.ugm.d16u32.a32.bss[a0.0]
        send.ugm (16|M0)         r28      r14     null:0  a0.0        0x24200B00           {ExBSO,A@4,$5} // wr:2+0, rd:2; load.ugm.d16u32.a32.bss[a0.0]
        send.ugm (16|M0)         r30      r16     null:0  a0.0        0x24200B00           {ExBSO,A@3,$6} // wr:2+0, rd:2; load.ugm.d16u32.a32.bss[a0.0]
        send.ugm (16|M0)         r32      r18     null:0  a0.0        0x24200B00           {ExBSO,A@2,$7} // wr:2+0, rd:2; load.ugm.d16u32.a32.bss[a0.0]
        send.ugm (16|M0)         r34      r20     null:0  a0.0        0x24200B00           {ExBSO,A@1,$8} // wr:2+0, rd:2; load.ugm.d16u32.a32.bss[a0.0]
        mov (16|M0)              r60.0<1>:d    r22.0<2;1,0>:uw                  {$1.dst}
        mov (16|M0)              r62.0<1>:d    r24.0<2;1,0>:uw                  {$2.dst}
        mov (16|M0)              r68.0<1>:d    r26.0<2;1,0>:uw                  {$3.dst}
        mov (16|M0)              r70.0<1>:d    r4.0<2;1,0>:uw                   {$4.dst}
        mov (16|M0)              r64.0<1>:d    r28.0<2;1,0>:uw                  {$5.dst}
        mov (16|M0)              r66.0<1>:d    r30.0<2;1,0>:uw                  {$6.dst}
        mov (16|M0)              r72.0<1>:d    r32.0<2;1,0>:uw                  {$7.dst}
        mov (16|M0)              r74.0<1>:d    r34.0<2;1,0>:uw                  {$8.dst}
        shl (16|M0)              r60.0<1>:d    r60.0<1;1,0>:d    16:w               {Compacted,I@7}
        shl (16|M0)              r62.0<1>:d    r62.0<1;1,0>:d    16:w               {Compacted,I@7}
        shl (16|M0)              r68.0<1>:d    r68.0<1;1,0>:d    16:w               {Compacted,I@7}
        shl (16|M0)              r70.0<1>:d    r70.0<1;1,0>:d    16:w               {Compacted,I@7}
        shl (16|M0)              r64.0<1>:d    r64.0<1;1,0>:d    16:w               {Compacted,I@7}
        shl (16|M0)              r66.0<1>:d    r66.0<1;1,0>:d    16:w               {Compacted,I@7}
        shl (16|M0)              r72.0<1>:d    r72.0<1;1,0>:d    16:w               {Compacted,I@7}
        shl (16|M0)              r74.0<1>:d    r74.0<1;1,0>:d    16:w               {Compacted,I@7}
        goto (16|M0)                         L1320                  L1552                
L1320:
        join (16|M0)                         L1552                                
L1336:
(W)     shl (1|M0)               r3.0<1>:d     r77.1<0;1,0>:d    2:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r4.0<1>:ud    r3.0<0;1,0>:ud    0x80:uw              {I@2}
(W)     add (1|M0)               r5.0<1>:ud    r3.0<0;1,0>:ud    0x100:uw             
(W)     add (1|M0)               r6.0<1>:ud    r3.0<0;1,0>:ud    0x180:uw             
(W)     send.ugm (1|M0)          r7       r3      null:0  a0.0        0x2240E500           {ExBSO,$9} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r11      r4      null:0  a0.0        0x2240E500           {ExBSO,A@3,$10} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r15      r5      null:0  a0.0        0x2240E500           {ExBSO,A@2,$11} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r19      r6      null:0  a0.0        0x2240E500           {ExBSO,A@1,$12} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        mov (16|M0)              r60.0<1>:ud   r7.0<1;1,0>:ud                   {$9.dst}
        mov (16|M0)              r62.0<1>:ud   r9.0<1;1,0>:ud                  
        mov (16|M0)              r68.0<1>:f    r11.0<1;1,0>:f                   {Compacted,$10.dst}
        mov (16|M0)              r70.0<1>:f    r13.0<1;1,0>:f                   {Compacted}
        mov (16|M0)              r64.0<1>:f    r15.0<1;1,0>:f                   {Compacted,$11.dst}
        mov (16|M0)              r66.0<1>:f    r17.0<1;1,0>:f                   {Compacted}
        mov (16|M0)              r72.0<1>:f    r19.0<1;1,0>:f                   {Compacted,$12.dst}
        mov (16|M0)              r74.0<1>:f    r21.0<1;1,0>:f                   {Compacted}
L1552:
        join (16|M0)                         L4048                                
L1568:
(W)     mov (1|M0)               f1.0<1>:uw    r77.6<0;1,0>:uw                 
(f1.0)  goto (16|M0)                         L3912                  L3912                
L1600:
(W)     shl (1|M0)               r39.5<1>:d    r76.4<0;1,0>:d    2:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r3.0<1>:ud    r39.5<0;1,0>:ud                  {I@2}
(W)     mov (1|M0)               f1.0<1>:uw    r77.5<0;1,0>:uw                 
(W)     add (1|M0)               r4.0<1>:ud    r3.0<0;1,0>:ud    0x80:uw              {I@2}
(W)     send.ugm (1|M0)          r6       r3      null:0  a0.0        0x2240E500           {ExBSO,$13} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r10      r4      null:0  a0.0        0x2240E500           {ExBSO,A@1,$14} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     add (1|M0)               r5.0<1>:ud    r3.0<0;1,0>:ud    0x100:uw             
(W)     add (1|M0)               r22.0<1>:ud   r3.0<0;1,0>:ud    0x180:uw              {F@1}
(W)     send.ugm (1|M0)          r14      r5      null:0  a0.0        0x2240E500           {ExBSO,A@2,$15} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r18      r22     null:0  a0.0        0x2240E500           {ExBSO,A@1,$0} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        mad (16|M0)              acc0.0<1>:f   r56.0<1;0>:f      r6.0<1;0>:f       r60.0<1>:f       {Compacted,$13.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r8.0<1;0>:f       r62.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r10.0<1;0>:f      r68.0<1>:f       {$14.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r12.0<1;0>:f      r70.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r14.0<1;0>:f      r64.0<1>:f       {$15.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r16.0<1;0>:f      r66.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r18.0<1;0>:f      r72.0<1>:f       {$0.dst}
        mad (16|M0)              r56.0<1>:f    acc0.0<1;0>:f     r20.0<1;0>:f      r74.0<1>:f      
(~f1.0) goto (16|M0)                         L3912                  L3912                
L1912:
(W)     add (1|M0)               r2.5<1>:d     r76.4<0;1,0>:d    r1.7<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r3.0<1>:d     r2.5<0;1,0>:d     2:w               {Compacted,I@2}
(W)     mov (1|M0)               f1.0<1>:uw    r77.4<0;1,0>:uw                 
(W)     add (1|M0)               r4.0<1>:ud    r3.0<0;1,0>:ud    0x80:uw              {I@2}
(W)     send.ugm (1|M0)          r6       r3      null:0  a0.0        0x2240E500           {ExBSO,A@7,$1} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r10      r4      null:0  a0.0        0x2240E500           {ExBSO,A@1,$2} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     add (1|M0)               r5.0<1>:ud    r3.0<0;1,0>:ud    0x100:uw             
(W)     add (1|M0)               r22.0<1>:ud   r3.0<0;1,0>:ud    0x180:uw             
(W)     send.ugm (1|M0)          r14      r5      null:0  a0.0        0x2240E500           {ExBSO,A@2,$3} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r18      r22     null:0  a0.0        0x2240E500           {ExBSO,A@1,$4} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        mad (16|M0)              acc0.0<1>:f   r54.0<1;0>:f      r6.0<1;0>:f       r60.0<1>:f       {Compacted,$1.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r8.0<1;0>:f       r62.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r10.0<1;0>:f      r68.0<1>:f       {$2.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r12.0<1;0>:f      r70.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r14.0<1;0>:f      r64.0<1>:f       {$3.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r16.0<1;0>:f      r66.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r18.0<1;0>:f      r72.0<1>:f       {$4.dst}
        mad (16|M0)              r54.0<1>:f    acc0.0<1;0>:f     r20.0<1;0>:f      r74.0<1>:f      
(~f1.0) goto (16|M0)                         L3912                  L3912                
L2216:
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r3.0<1>:d     r39.5<0;1,0>:d    r39.3<0;1,0>:d  
(W)     mov (1|M0)               f1.0<1>:uw    r76.14<0;1,0>:uw                
(W)     add (1|M0)               r4.0<1>:ud    r3.0<0;1,0>:ud    0x80:uw              {I@2}
(W)     send.ugm (1|M0)          r6       r3      null:0  a0.0        0x2240E500           {ExBSO,A@7,$5} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r10      r4      null:0  a0.0        0x2240E500           {ExBSO,A@1,$6} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     add (1|M0)               r5.0<1>:ud    r3.0<0;1,0>:ud    0x100:uw             
(W)     add (1|M0)               r22.0<1>:ud   r3.0<0;1,0>:ud    0x180:uw             
(W)     send.ugm (1|M0)          r14      r5      null:0  a0.0        0x2240E500           {ExBSO,A@2,$7} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r18      r22     null:0  a0.0        0x2240E500           {ExBSO,A@1,$8} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        mad (16|M0)              acc0.0<1>:f   r52.0<1;0>:f      r6.0<1;0>:f       r60.0<1>:f       {Compacted,$5.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r8.0<1;0>:f       r62.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r10.0<1;0>:f      r68.0<1>:f       {$6.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r12.0<1;0>:f      r70.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r14.0<1;0>:f      r64.0<1>:f       {$7.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r16.0<1;0>:f      r66.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r18.0<1;0>:f      r72.0<1>:f       {$8.dst}
        mad (16|M0)              r52.0<1>:f    acc0.0<1;0>:f     r20.0<1;0>:f      r74.0<1>:f      
(~f1.0) goto (16|M0)                         L3912                  L3912                
L2512:
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
(W)     mad (1|M0)               r3.0<1>:d     r39.5<0;0>:d      r1.7<0;0>:d       12:w              
(W)     mov (1|M0)               f1.0<1>:uw    r76.13<0;1,0>:uw                
(W)     add (1|M0)               r4.0<1>:ud    r3.0<0;1,0>:ud    0x80:uw              {I@2}
(W)     send.ugm (1|M0)          r6       r3      null:0  a0.0        0x2240E500           {ExBSO,A@7,$9} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r10      r4      null:0  a0.0        0x2240E500           {ExBSO,A@1,$10} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     add (1|M0)               r5.0<1>:ud    r3.0<0;1,0>:ud    0x100:uw             
(W)     add (1|M0)               r22.0<1>:ud   r3.0<0;1,0>:ud    0x180:uw             
(W)     send.ugm (1|M0)          r14      r5      null:0  a0.0        0x2240E500           {ExBSO,A@2,$11} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r18      r22     null:0  a0.0        0x2240E500           {ExBSO,A@1,$12} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        mad (16|M0)              acc0.0<1>:f   r50.0<1;0>:f      r6.0<1;0>:f       r60.0<1>:f       {Compacted,$9.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r8.0<1;0>:f       r62.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r10.0<1;0>:f      r68.0<1>:f       {$10.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r12.0<1;0>:f      r70.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r14.0<1;0>:f      r64.0<1>:f       {$11.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r16.0<1;0>:f      r66.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r18.0<1;0>:f      r72.0<1>:f       {$12.dst}
        mad (16|M0)              r50.0<1>:f    acc0.0<1;0>:f     r20.0<1;0>:f      r74.0<1>:f      
(~f1.0) goto (16|M0)                         L3912                  L3912                
L2808:
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r3.0<1>:d     r39.5<0;1,0>:d    r39.4<0;1,0>:d  
(W)     add (1|M0)               r4.0<1>:ud    r3.0<0;1,0>:ud    0x80:uw              {I@1}
(W)     send.ugm (1|M0)          r6       r3      null:0  a0.0        0x2240E500           {ExBSO,A@7,$13} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r10      r4      null:0  a0.0        0x2240E500           {ExBSO,A@1,$14} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     add (1|M0)               r5.0<1>:ud    r3.0<0;1,0>:ud    0x100:uw             
(W)     add (1|M0)               r22.0<1>:ud   r3.0<0;1,0>:ud    0x180:uw             
(W)     send.ugm (1|M0)          r14      r5      null:0  a0.0        0x2240E500           {ExBSO,A@2,$15} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r18      r22     null:0  a0.0        0x2240E500           {ExBSO,A@1,$0} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        mad (16|M0)              acc0.0<1>:f   r48.0<1;0>:f      r6.0<1;0>:f       r60.0<1>:f       {Compacted,$13.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r8.0<1;0>:f       r62.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r10.0<1;0>:f      r68.0<1>:f       {$14.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r12.0<1;0>:f      r70.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r14.0<1;0>:f      r64.0<1>:f       {$15.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r16.0<1;0>:f      r66.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r18.0<1;0>:f      r72.0<1>:f       {$0.dst}
        mad (16|M0)              r48.0<1>:f    acc0.0<1;0>:f     r20.0<1;0>:f      r74.0<1>:f      
(~f0.1) goto (16|M0)                         L3912                  L3912                
L3088:
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
(W)     mad (1|M0)               r3.0<1>:d     r39.5<0;0>:d      r1.7<0;0>:d       20:w              
(W)     add (1|M0)               r4.0<1>:ud    r3.0<0;1,0>:ud    0x80:uw              {I@1}
(W)     send.ugm (1|M0)          r6       r3      null:0  a0.0        0x2240E500           {ExBSO,A@7,$1} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r10      r4      null:0  a0.0        0x2240E500           {ExBSO,A@1,$2} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     add (1|M0)               r5.0<1>:ud    r3.0<0;1,0>:ud    0x100:uw             
(W)     add (1|M0)               r22.0<1>:ud   r3.0<0;1,0>:ud    0x180:uw             
(W)     send.ugm (1|M0)          r14      r5      null:0  a0.0        0x2240E500           {ExBSO,A@2,$3} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r18      r22     null:0  a0.0        0x2240E500           {ExBSO,A@1,$4} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        mad (16|M0)              acc0.0<1>:f   r46.0<1;0>:f      r6.0<1;0>:f       r60.0<1>:f       {Compacted,$1.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r8.0<1;0>:f       r62.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r10.0<1;0>:f      r68.0<1>:f       {$2.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r12.0<1;0>:f      r70.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r14.0<1;0>:f      r64.0<1>:f       {$3.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r16.0<1;0>:f      r66.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r18.0<1;0>:f      r72.0<1>:f       {$4.dst}
        mad (16|M0)              r46.0<1>:f    acc0.0<1;0>:f     r20.0<1;0>:f      r74.0<1>:f      
(~f0.0) goto (16|M0)                         L3912                  L3912                
L3368:
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
(W)     mad (1|M0)               r3.0<1>:d     r39.5<0;0>:d      r1.7<0;0>:d       24:w              
(W)     add (1|M0)               r4.0<1>:ud    r3.0<0;1,0>:ud    0x80:uw              {I@1}
(W)     send.ugm (1|M0)          r6       r3      null:0  a0.0        0x2240E500           {ExBSO,A@7,$5} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r10      r4      null:0  a0.0        0x2240E500           {ExBSO,A@1,$6} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     add (1|M0)               r5.0<1>:ud    r3.0<0;1,0>:ud    0x100:uw             
(W)     add (1|M0)               r22.0<1>:ud   r3.0<0;1,0>:ud    0x180:uw             
(W)     send.ugm (1|M0)          r14      r5      null:0  a0.0        0x2240E500           {ExBSO,A@2,$7} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r18      r22     null:0  a0.0        0x2240E500           {ExBSO,A@1,$8} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        mad (16|M0)              acc0.0<1>:f   r44.0<1;0>:f      r6.0<1;0>:f       r60.0<1>:f       {Compacted,$5.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r8.0<1;0>:f       r62.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r10.0<1;0>:f      r68.0<1>:f       {$6.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r12.0<1;0>:f      r70.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r14.0<1;0>:f      r64.0<1>:f       {$7.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r16.0<1;0>:f      r66.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r18.0<1;0>:f      r72.0<1>:f       {$8.dst}
        mad (16|M0)              r44.0<1>:f    acc0.0<1;0>:f     r20.0<1;0>:f      r74.0<1>:f      
(~f1.1) goto (16|M0)                         L3912                  L3912                
L3648:
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
(W)     mad (1|M0)               r3.0<1>:d     r39.5<0;0>:d      r1.7<0;0>:d       28:w              
(W)     add (1|M0)               r4.0<1>:ud    r3.0<0;1,0>:ud    0x80:uw              {I@1}
(W)     send.ugm (1|M0)          r6       r3      null:0  a0.0        0x2240E500           {ExBSO,A@7,$9} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r10      r4      null:0  a0.0        0x2240E500           {ExBSO,A@1,$10} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     add (1|M0)               r5.0<1>:ud    r3.0<0;1,0>:ud    0x100:uw             
(W)     add (1|M0)               r22.0<1>:ud   r3.0<0;1,0>:ud    0x180:uw             
(W)     send.ugm (1|M0)          r14      r5      null:0  a0.0        0x2240E500           {ExBSO,A@2,$11} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r18      r22     null:0  a0.0        0x2240E500           {ExBSO,A@1,$12} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        mad (16|M0)              acc0.0<1>:f   r42.0<1;0>:f      r6.0<1;0>:f       r60.0<1>:f       {Compacted,$9.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r8.0<1;0>:f       r62.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r10.0<1;0>:f      r68.0<1>:f       {$10.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r12.0<1;0>:f      r70.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r14.0<1;0>:f      r64.0<1>:f       {$11.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r16.0<1;0>:f      r66.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r18.0<1;0>:f      r72.0<1>:f       {$12.dst}
        mad (16|M0)              r42.0<1>:f    acc0.0<1;0>:f     r20.0<1;0>:f      r74.0<1>:f      
L3912:
        join (16|M0)                         L4048                                
L3928:
(W)     add (1|M0)               r77.4<1>:d    r77.0<0;1,0>:d    128:w               {Compacted}
(W)     add (1|M0)               r76.4<1>:d    r76.4<0;1,0>:d    128:w              
(W)     cmp (16|M0)   (gt)f1.0   null<1>:d     r77.4<0;1,0>:ud   r1.7<0;1,0>:ud   {I@2}
(W)     mov (1|M0)               r76.5<1>:d    r77.0<0;1,0>:d                  
(W)     mov (1|M0)               r39.6<1>:d    r77.5<0;1,0>:d                  
(f1.0)  goto (16|M0)                         L4048                  L4048                
L4016:
(W)     mov (2|M0)               r77.0<1>:d    r77.4<1;1,0>:d                  
(W)     jmpi                                 L848                                
L4048:
        join (16|M0)                         L4080                                
L4064:
(W)     mov (1|M0)               r39.2<1>:d    r39.6<0;1,0>:d                   {I@5}
L4080:
        join (16|M0)                         L7168                                
L4096:
(W)     cmp (16|M0)   (lt)f0.0   null<1>:d     r76.5<0;1,0>:ud   r1.7<0;1,0>:ud  
(~f0.0) goto (16|M0)                         L5176                  L5176                
L4128:
(W)     cmp (16|M0)   (eq)f0.0   null<1>:d     r1.6<0;1,0>:d     0:w               {Compacted}
(W)     cmp (16|M0)   (gt)f1.0   null<1>:d     r1.6<0;1,0>:ud    0x2:uw             
(W)     cmp (16|M0)   (gt)f0.1   null<1>:d     r1.6<0;1,0>:ud    0x3:uw             
(W)     mov (1|M0)               r76.12<1>:uw  f0.0<0;1,0>:uw                   {Compacted}
(W)     cmp (16|M0)   (gt)f0.0   null<1>:d     r1.6<0;1,0>:ud    0x4:uw             
(W)     cmp (16|M0)   (gt)f1.1   null<1>:d     r1.6<0;1,0>:ud    0x1:uw             
(W)     mov (1|M0)               r76.6<1>:uw   f1.0<0;1,0>:uw                   {Compacted}
(W)     mov (1|M0)               r76.5<1>:uw   f0.1<0;1,0>:uw                  
(W)     mov (1|M0)               r76.4<1>:uw   f0.0<0;1,0>:uw                   {Compacted}
(W)     cmp (16|M0)   (gt)f1.0   null<1>:d     r1.6<0;1,0>:ud    0x5:uw             
(W)     cmp (16|M0)   (gt)f0.1   null<1>:d     r1.6<0;1,0>:ud    0x6:uw             
(W)     cmp (16|M0)   (gt)f0.0   null<1>:d     r1.6<0;1,0>:ud    0x7:uw             
(W)     shl (1|M0)               r39.7<1>:d    r1.7<0;1,0>:d     3:w              
(W)     shl (1|M0)               r41.1<1>:d    r1.7<0;1,0>:d     4:w              
(W)     mov (1|M0)               r41.0<1>:d    r39.2<0;1,0>:d                  
(W)     mov (1|M0)               r76.7<1>:uw   f1.1<0;1,0>:uw                  
L4352:
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$13.src}
(W)     shl (1|M0)               r3.0<1>:d     r41.0<0;1,0>:d    2:w               {Compacted,I@3}
(W)     mov (1|M0)               f1.1<1>:uw    r76.12<0;1,0>:uw                
(W)     send.ugm (1|M0)          r78      r3      null:0  a0.0        0x2220D500           {ExBSO,A@2,$13} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
(f1.1)  goto (16|M0)                         L5072                  L5072                
L4432:
(W)     shl (1|M0)               r82.0<1>:d    r76.4<0;1,0>:d    2:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$13.src}
(W)     mov (1|M0)               r3.0<1>:f     r82.0<0;1,0>:f                   {Compacted,I@2}
(W)     mov (1|M0)               f1.1<1>:uw    r76.7<0;1,0>:uw                 
        sync.nop                             null                             {Compacted,F@1}
(W)     send.ugm (1|M0)          r4       r3      null:0  a0.0        0x2220D500           {ExBSO,$14} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$14.dst}
        mad (16|M0)              r56.0<1>:f    r56.0<1;0>:f      r4.0<1;0>:f       r78.0<1>:f       {Compacted,$13.dst}
(~f1.1) goto (16|M0)                         L5072                  L5072                
L4544:
(W)     add (1|M0)               r2.5<1>:d     r76.4<0;1,0>:d    r1.7<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r3.0<1>:d     r2.5<0;1,0>:d     2:w               {Compacted,I@2}
(W)     mov (1|M0)               f1.1<1>:uw    r76.6<0;1,0>:uw                 
(W)     send.ugm (1|M0)          r4       r3      null:0  a0.0        0x2220D500           {ExBSO,A@1,$15} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
        mad (16|M0)              r54.0<1>:f    r54.0<1;0>:f      r4.0<1;0>:f       r78.0<1>:f       {Compacted,$15.dst}
(~f1.1) goto (16|M0)                         L5072                  L5072                
L4640:
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r3.0<1>:d     r82.0<0;1,0>:d    r39.7<0;1,0>:d   {Compacted}
(W)     mov (1|M0)               f1.1<1>:uw    r76.5<0;1,0>:uw                 
(W)     send.ugm (1|M0)          r4       r3      null:0  a0.0        0x2220D500           {ExBSO,A@1,$0} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
        mad (16|M0)              r52.0<1>:f    r52.0<1;0>:f      r4.0<1;0>:f       r78.0<1>:f       {Compacted,$0.dst}
(~f1.1) goto (16|M0)                         L5072                  L5072                
L4720:
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
(W)     mad (1|M0)               r3.0<1>:d     r82.0<0;0>:d      r1.7<0;0>:d       12:w              
(W)     mov (1|M0)               f1.1<1>:uw    r76.4<0;1,0>:uw                 
(W)     send.ugm (1|M0)          r4       r3      null:0  a0.0        0x2220D500           {ExBSO,A@1,$1} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
        mad (16|M0)              r50.0<1>:f    r50.0<1;0>:f      r4.0<1;0>:f       r78.0<1>:f       {Compacted,$1.dst}
(~f1.1) goto (16|M0)                         L5072                  L5072                
L4808:
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r3.0<1>:d     r82.0<0;1,0>:d    r41.1<0;1,0>:d   {Compacted}
(W)     send.ugm (1|M0)          r4       r3      null:0  a0.0        0x2220D500           {ExBSO,A@1,$2} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
        mad (16|M0)              r48.0<1>:f    r48.0<1;0>:f      r4.0<1;0>:f       r78.0<1>:f       {Compacted,$2.dst}
(~f1.0) goto (16|M0)                         L5072                  L5072                
L4872:
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
(W)     mad (1|M0)               r3.0<1>:d     r82.0<0;0>:d      r1.7<0;0>:d       20:w              
(W)     send.ugm (1|M0)          r4       r3      null:0  a0.0        0x2220D500           {ExBSO,A@1,$3} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
        mad (16|M0)              r46.0<1>:f    r46.0<1;0>:f      r4.0<1;0>:f       r78.0<1>:f       {Compacted,$3.dst}
(~f0.1) goto (16|M0)                         L5072                  L5072                
L4944:
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
(W)     mad (1|M0)               r3.0<1>:d     r82.0<0;0>:d      r1.7<0;0>:d       24:w              
(W)     send.ugm (1|M0)          r4       r3      null:0  a0.0        0x2220D500           {ExBSO,A@1,$4} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
        mad (16|M0)              r44.0<1>:f    r44.0<1;0>:f      r4.0<1;0>:f       r78.0<1>:f       {Compacted,$4.dst}
(~f0.0) goto (16|M0)                         L5072                  L5072                
L5016:
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
(W)     mad (1|M0)               r3.0<1>:d     r82.0<0;0>:d      r1.7<0;0>:d       28:w              
(W)     send.ugm (1|M0)          r4       r3      null:0  a0.0        0x2220D500           {ExBSO,A@1,$5} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
        mad (16|M0)              r42.0<1>:f    r42.0<1;0>:f      r4.0<1;0>:f       r78.0<1>:f       {Compacted,$5.dst}
L5072:
        join (16|M0)                         L5176                                
L5088:
(W)     add (1|M0)               r76.5<1>:d    r76.5<0;1,0>:d    16:w              
(W)     cmp (16|M0)   (lt)f1.1   null<1>:d     r76.5<0;1,0>:ud   r1.7<0;1,0>:ud   {I@1}
(~f1.1) goto (16|M0)                         L5176                  L5176                
L5136:
(W)     add (1|M0)               r41.0<1>:d    r41.0<0;1,0>:d    16:w               {Compacted}
(W)     add (1|M0)               r76.4<1>:d    r76.4<0;1,0>:d    16:w              
(W)     jmpi                                 L4352                                
L5176:
        join (16|M0)                         L7168                                
L5192:
(W)     cmp (16|M0)   (eq)f1.0   null<1>:d     r1.6<0;1,0>:d     0:w              
(f1.0)  goto (16|M0)                         L7168                  L7168                
L5224:
        sync.nop                             null                             {Compacted,$13.src}
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                              {F@1}
        mov (16|M0)              r3.0<1>:ud    r56.0<1;1,0>:ud                 
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,I@1}
        cmp (16|M0)   (eq)f1.0   null<1>:w     r40.0<1;1,0>:w    0:w              
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
(W)     shl (1|M0)               r82.1<1>:d    r39.1<0;1,0>:d    2:w               {Compacted}
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.5<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.6<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r41.2<1>:f    r2.5<0;1,0>:f     r2.6<0;1,0>:f    {F@1}
(~f1.0) goto (16|M0)                         L5448                  L5448                
L5392:
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r3.0<1>:ud    r82.1<0;1,0>:d                   {I@3}
(W)     mov (1|M0)               r4.0<1>:f     r41.2<0;1,0>:f                   {Compacted,F@1}
(W)     send.ugm (1|M0)          null     r3      r4:1    a0.0        0x22008504           {ExBSO,A@1,$6} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L5448:
        join (16|M0)                         L7168                                
L5464:
(W)     cmp (16|M0)   (eq)f0.1   null<1>:d     r1.6<0;1,0>:d     1:w              
(f0.1)  goto (16|M0)                         L7168                  L7168                
L5496:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                              {$6.src}
        mov (16|M0)              r3.0<1>:ud    r54.0<1;1,0>:ud                 
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,I@1}
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.5<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.6<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r41.3<1>:f    r2.5<0;1,0>:f     r2.6<0;1,0>:f    {F@1}
(~f1.0) goto (16|M0)                         L5704                  L5704                
L5632:
(W)     add (1|M0)               r2.5<1>:d     r39.1<0;1,0>:d    r2.1<0;1,0>:d    {F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r4.0<1>:f     r41.3<0;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r3.0<1>:ud    r2.5<0;1,0>:d     2:w               {I@2}
(W)     send.ugm (1|M0)          null     r3      r4:1    a0.0        0x22008504           {ExBSO,A@1,$7} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L5704:
        join (16|M0)                         L7168                                
L5720:
(W)     cmp (16|M0)   (gt)f0.0   null<1>:d     r1.6<0;1,0>:ud    0x2:uw             
(~f0.0) goto (16|M0)                         L7168                  L7168                
L5752:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                              {$7.src}
        mov (16|M0)              r3.0<1>:ud    r52.0<1;1,0>:ud                 
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,I@1}
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.5<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.6<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r41.4<1>:f    r2.5<0;1,0>:f     r2.6<0;1,0>:f    {F@1}
(~f1.0) goto (16|M0)                         L5960                  L5960                
L5888:
(W)     shl (1|M0)               r2.5<1>:d     r2.1<0;1,0>:d     3:w               {F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r4.0<1>:f     r41.4<0;1,0>:f                   {Compacted}
(W)     add (1|M0)               r3.0<1>:ud    r82.1<0;1,0>:d    r2.5<0;1,0>:d    {I@2}
(W)     send.ugm (1|M0)          null     r3      r4:1    a0.0        0x22008504           {ExBSO,A@1,$8} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L5960:
        join (16|M0)                         L7168                                
L5976:
(W)     cmp (16|M0)   (eq)f1.1   null<1>:d     r1.6<0;1,0>:d     3:w              
(f1.1)  goto (16|M0)                         L7168                  L7168                
L6008:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                              {$8.src}
        mov (16|M0)              r3.0<1>:ud    r50.0<1;1,0>:ud                 
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,I@1}
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.5<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.6<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r41.5<1>:f    r2.5<0;1,0>:f     r2.6<0;1,0>:f    {F@1}
(~f1.0) goto (16|M0)                         L6200                  L6200                
L6144:
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
(W)     mad (1|M0)               r3.0<1>:ud    r82.1<0;0>:d      r2.1<0;0>:d       12:w              
(W)     mov (1|M0)               r4.0<1>:f     r41.5<0;1,0>:f                   {Compacted,F@1}
(W)     send.ugm (1|M0)          null     r3      r4:1    a0.0        0x22008504           {ExBSO,A@1,$9} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L6200:
        join (16|M0)                         L7168                                
L6216:
(W)     cmp (16|M0)   (gt)f0.1   null<1>:d     r1.6<0;1,0>:ud    0x4:uw             
(~f0.1) goto (16|M0)                         L7168                  L7168                
L6248:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                              {$9.src}
        mov (16|M0)              r3.0<1>:ud    r48.0<1;1,0>:ud                 
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,I@1}
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.5<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.6<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r41.6<1>:f    r2.5<0;1,0>:f     r2.6<0;1,0>:f    {F@1}
(~f1.0) goto (16|M0)                         L6456                  L6456                
L6384:
(W)     shl (1|M0)               r2.5<1>:d     r2.1<0;1,0>:d     4:w               {F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r4.0<1>:f     r41.6<0;1,0>:f                   {Compacted}
(W)     add (1|M0)               r3.0<1>:ud    r82.1<0;1,0>:d    r2.5<0;1,0>:d    {I@2}
(W)     send.ugm (1|M0)          null     r3      r4:1    a0.0        0x22008504           {ExBSO,A@1,$10} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L6456:
        join (16|M0)                         L7168                                
L6472:
(W)     cmp (16|M0)   (eq)f0.0   null<1>:d     r1.6<0;1,0>:d     5:w               {Compacted}
(f0.0)  goto (16|M0)                         L7168                  L7168                
L6496:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                              {$10.src}
        mov (16|M0)              r3.0<1>:ud    r46.0<1;1,0>:ud                 
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,I@1}
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.5<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.6<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r41.7<1>:f    r2.5<0;1,0>:f     r2.6<0;1,0>:f    {F@1}
(~f1.0) goto (16|M0)                         L6688                  L6688                
L6632:
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
(W)     mad (1|M0)               r3.0<1>:ud    r82.1<0;0>:d      r2.1<0;0>:d       20:w              
(W)     mov (1|M0)               r4.0<1>:f     r41.7<0;1,0>:f                   {Compacted,F@1}
(W)     send.ugm (1|M0)          null     r3      r4:1    a0.0        0x22008504           {ExBSO,A@1,$11} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L6688:
        join (16|M0)                         L7168                                
L6704:
(W)     cmp (16|M0)   (gt)f1.1   null<1>:d     r1.6<0;1,0>:ud    0x6:uw             
(~f1.1) goto (16|M0)                         L7168                  L7168                
L6736:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                              {$11.src}
        mov (16|M0)              r3.0<1>:ud    r44.0<1;1,0>:ud                 
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,I@1}
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.5<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.6<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r76.0<1>:f    r2.5<0;1,0>:f     r2.6<0;1,0>:f    {F@1}
(~f1.0) goto (16|M0)                         L6928                  L6928                
L6872:
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
(W)     mad (1|M0)               r3.0<1>:ud    r82.1<0;0>:d      r2.1<0;0>:d       24:w              
(W)     mov (1|M0)               r4.0<1>:f     r76.0<0;1,0>:f                   {Compacted,F@1}
(W)     send.ugm (1|M0)          null     r3      r4:1    a0.0        0x22008504           {ExBSO,A@1,$12} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L6928:
        join (16|M0)                         L7168                                
L6944:
(W)     cmp (16|M0)   (eq)f0.1   null<1>:d     r1.6<0;1,0>:d     7:w              
(f0.1)  goto (16|M0)                         L7168                  L7168                
L6976:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                              {$12.src}
        mov (16|M0)              r3.0<1>:ud    r42.0<1;1,0>:ud                 
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,I@1}
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.5<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.6<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r76.1<1>:f    r2.5<0;1,0>:f     r2.6<0;1,0>:f    {F@1}
(~f1.0) goto (16|M0)                         L7168                  L7168                
L7112:
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
(W)     mad (1|M0)               r3.0<1>:ud    r82.1<0;0>:d      r2.1<0;0>:d       28:w              
(W)     mov (1|M0)               r4.0<1>:f     r76.1<0;1,0>:f                   {Compacted,F@1}
(W)     send.ugm (1|M0)          null     r3      r4:1    a0.0        0x22008504           {ExBSO,A@1,$14} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L7168:
        join (16|M0)                         L7184                                
L7184:
(W)     mov (8|M0)               r127.0<1>:f   r38.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L7208:
(W)     mov (16|M0)              null<1>:ud    0x28C7702B:ud                             
(W)     mov (16|M0)              null<1>:ud    0x8FB4E89D:ud                             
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
