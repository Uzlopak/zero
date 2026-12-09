L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x022843FD           {A@1,$0} // wr:1h+0, rd:2; oword aligned block read x4
(W)     mov (8|M0)               r100.0<1>:ud  r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     mov (1|M0)               r121.7<1>:f   r100.7<0;1,0>:f                  {A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     mov (1|M0)               a0.0<1>:ud    r3.2<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r3.6<1>:d     r121.7<0;1,0>:d   2:w               {F@1}
(W)     mul (1|M0)               r121.4<1>:d   r100.1<0;1,0>:d   24:w              
(W)     mov (1|M0)               r5.0<1>:ud    r3.6<0;1,0>:d                    {I@2}
(W)     send.ugm (1|M0)          r4       r5      null:0  a0.0        0x22108500           {ExBSO,A@1,$1} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     mov (1|M0)               r121.5<1>:d   r4.0<0;1,0>:d                    {$1.dst}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r121.4<0;1,0>:ud  r121.5<0;1,0>:ud {I@1}
(~f0.0) goto (8|M0)                          L16256                  L16256                
L248:
(W)     shr (1|M0)               r121.6<1>:ud  r2.4<0;1,0>:ud    5:w              
(W)     shl (1|M0)               r3.7<1>:d     r100.6<0;1,0>:d   7:w              
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r121.6<0;1,0>:d   0:w               {I@2}
(W)     shl (1|M0)               r3.2<1>:d     r100.8<0;1,0>:ub  4:w              
(W)     add3 (1|M0)              r122.1<1>:d   r121.5<0;0>:d     -r121.4<0;0>:d    7:w              
(W)     mov (8|M0)               r123.0<1>:w   0x76543210:v                              
(W)     add (1|M0)               r121.1<1>:d   r121.5<0;1,0>:d   -r121.4<0;1,0>:d
(W)     add (1|M0)               r120.2<1>:d   r3.7<0;1,0>:d     r3.2<0;1,0>:d    {I@4}
(W)     shr (1|M0)               r122.2<1>:ud  r122.1<0;1,0>:ud  3:w               {I@4}
(~f1.1) goto (8|M0)                          L1192                  L1192                
L408:
        mov (8|M0)               r84.0<1>:d    0:w                              
        mov (8|M0)               r85.0<1>:d    0:w                              
        mov (8|M0)               r86.0<1>:d    0:w                              
        mov (8|M0)               r87.0<1>:d    0:w                              
        mov (8|M0)               r88.0<1>:d    0:w                              
        mov (8|M0)               r89.0<1>:d    0:w                              
        mov (8|M0)               r90.0<1>:d    0:w                              
        mov (8|M0)               r91.0<1>:d    0:w                              
        mov (8|M0)               r76.0<1>:d    0:w                              
        mov (8|M0)               r77.0<1>:d    0:w                              
        mov (8|M0)               r78.0<1>:d    0:w                              
        mov (8|M0)               r79.0<1>:d    0:w                              
        mov (8|M0)               r80.0<1>:d    0:w                              
        mov (8|M0)               r81.0<1>:d    0:w                              
        mov (8|M0)               r82.0<1>:d    0:w                              
        mov (8|M0)               r83.0<1>:d    0:w                              
        mov (8|M0)               r68.0<1>:d    0:w                              
        mov (8|M0)               r69.0<1>:d    0:w                              
        mov (8|M0)               r70.0<1>:d    0:w                              
        mov (8|M0)               r71.0<1>:d    0:w                              
        mov (8|M0)               r72.0<1>:d    0:w                              
        mov (8|M0)               r73.0<1>:d    0:w                              
        mov (8|M0)               r74.0<1>:d    0:w                              
        mov (8|M0)               r75.0<1>:d    0:w                              
        mov (8|M0)               r60.0<1>:d    0:w                              
        mov (8|M0)               r61.0<1>:d    0:w                              
        mov (8|M0)               r62.0<1>:d    0:w                              
        mov (8|M0)               r63.0<1>:d    0:w                              
        mov (8|M0)               r64.0<1>:d    0:w                              
        mov (8|M0)               r65.0<1>:d    0:w                              
        mov (8|M0)               r66.0<1>:d    0:w                              
        mov (8|M0)               r67.0<1>:d    0:w                              
        mov (8|M0)               r52.0<1>:d    0:w                              
        mov (8|M0)               r53.0<1>:d    0:w                              
        mov (8|M0)               r54.0<1>:d    0:w                              
        mov (8|M0)               r55.0<1>:d    0:w                              
        mov (8|M0)               r56.0<1>:d    0:w                              
        mov (8|M0)               r57.0<1>:d    0:w                              
        mov (8|M0)               r58.0<1>:d    0:w                              
        mov (8|M0)               r59.0<1>:d    0:w                              
        mov (8|M0)               r4.0<1>:d     0:w                              
        mov (8|M0)               r5.0<1>:d     0:w                              
        mov (8|M0)               r6.0<1>:d     0:w                              
        mov (8|M0)               r7.0<1>:d     0:w                              
        mov (8|M0)               r8.0<1>:d     0:w                              
        mov (8|M0)               r9.0<1>:d     0:w                              
        mov (8|M0)               r10.0<1>:d    0:w                              
        mov (8|M0)               r11.0<1>:d    0:w                              
        goto (8|M0)                          L1192                  L9952                
L1192:
        join (8|M0)                          L9952                                
L1208:
(W)     mov (1|M0)               a0.0<1>:ud    r3.4<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r122.0<1>:ud  r3.6<0;1,0>:d                   
(W)     shr (1|M0)               r3.2<1>:ud    r2.4<0;1,0>:ud    1:w              
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r122.2<0;1,0>:d   0:w              
(W)     send.ugm (1|M0)          r120     r122    null:0  a0.0        0x22108500           {ExBSO,A@3,$2} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r122.1<0;1,0>:ud  0xF:uw             
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r122.1<0;1,0>:ud  0x17:uw             
(W)     shl (1|M0)               r120.6<1>:d   r2.4<0;1,0>:d     4:w               {$2.dst}
(W)     shl (1|M0)               r120.5<1>:d   r2.4<0;1,0>:d     5:w              
(W)     mov (1|M0)               r120.4<1>:d   15:w                              
        mov (8|M0)               r44.0<1>:ud   r12.0<0;1,0>:ud                 
        mov (8|M0)               r45.0<1>:f    r12.1<0;1,0>:f                   {Compacted}
        mov (8|M0)               r46.0<1>:f    r12.2<0;1,0>:f                   {Compacted}
        mov (8|M0)               r47.0<1>:f    r12.3<0;1,0>:f                   {Compacted}
        mov (8|M0)               r48.0<1>:f    r12.4<0;1,0>:f                   {Compacted}
        mov (8|M0)               r49.0<1>:f    r12.5<0;1,0>:f                   {Compacted}
        mov (8|M0)               r50.0<1>:f    r12.6<0;1,0>:f                   {Compacted}
        mov (8|M0)               r51.0<1>:f    r12.7<0;1,0>:f                   {Compacted}
        mov (8|M0)               r20.0<1>:ud   r12.0<0;1,0>:ud                 
        mov (8|M0)               r21.0<1>:f    r12.1<0;1,0>:f                   {Compacted}
        mov (8|M0)               r22.0<1>:f    r12.2<0;1,0>:f                   {Compacted}
        mov (8|M0)               r23.0<1>:f    r12.3<0;1,0>:f                   {Compacted}
        mov (8|M0)               r24.0<1>:f    r12.4<0;1,0>:f                   {Compacted}
        mov (8|M0)               r25.0<1>:f    r12.5<0;1,0>:f                   {Compacted}
        mov (8|M0)               r26.0<1>:f    r12.6<0;1,0>:f                   {Compacted}
        mov (8|M0)               r27.0<1>:f    r12.7<0;1,0>:f                   {Compacted}
        mov (8|M0)               r14.0<1>:f    r28.2<0;1,0>:f                   {Compacted}
        mov (8|M0)               r15.0<1>:f    r28.3<0;1,0>:f                   {Compacted}
        mov (8|M0)               r16.0<1>:f    r28.4<0;1,0>:f                   {Compacted}
        mov (8|M0)               r17.0<1>:f    r28.5<0;1,0>:f                   {Compacted}
        mov (8|M0)               r18.0<1>:f    r28.6<0;1,0>:f                   {Compacted}
        mov (8|M0)               r19.0<1>:f    r28.7<0;1,0>:f                   {Compacted}
        mov (8|M0)               r84.0<1>:ud   0x0:ud                             
        mov (8|M0)               r85.0<1>:ud   0x0:ud                             
        mov (8|M0)               r86.0<1>:ud   0x0:ud                             
        mov (8|M0)               r87.0<1>:ud   0x0:ud                             
        mov (8|M0)               r88.0<1>:ud   0x0:ud                             
        mov (8|M0)               r89.0<1>:ud   0x0:ud                             
        mov (8|M0)               r90.0<1>:ud   0x0:ud                             
        mov (8|M0)               r91.0<1>:ud   0x0:ud                             
        mov (8|M0)               r68.0<1>:ud   0x0:ud                             
        mov (8|M0)               r69.0<1>:ud   0x0:ud                             
        mov (8|M0)               r70.0<1>:ud   0x0:ud                             
        mov (8|M0)               r71.0<1>:ud   0x0:ud                             
        mov (8|M0)               r72.0<1>:ud   0x0:ud                             
        mov (8|M0)               r73.0<1>:ud   0x0:ud                             
        mov (8|M0)               r74.0<1>:ud   0x0:ud                             
        mov (8|M0)               r75.0<1>:ud   0x0:ud                             
        mov (8|M0)               r52.0<1>:ud   0x0:ud                             
        mov (8|M0)               r53.0<1>:ud   0x0:ud                             
        mov (8|M0)               r54.0<1>:ud   0x0:ud                             
        mov (8|M0)               r55.0<1>:ud   0x0:ud                             
        mov (8|M0)               r56.0<1>:ud   0x0:ud                             
        mov (8|M0)               r57.0<1>:ud   0x0:ud                             
(W)     add (1|M0)               r3.4<1>:d     r120.0<0;1,0>:d   r121.4<0;1,0>:d 
        mov (8|M0)               r58.0<1>:f    0.0:f                               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r3.4<0;1,0>:d     r3.4<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r13.0<1>:d    r3.4<0;1,0>:d     r3.2<0;1,0>:d   
(W)     mul (1|M0)               acc0.0<1>:d   r121.7<0;1,0>:d   r2.10<0;1,0>:uw 
(W)     shr (1|M0)               r3.2<1>:ud    r2.4<0;1,0>:ud    8:w              
(W)     mach (1|M0)              r120.0<1>:d   r121.7<0;1,0>:d   r2.5<0;1,0>:d   
(W)     mul (1|M0)               r120.3<1>:d   r3.2<0;1,0>:d     1152:w               {I@2}
(W)     add (1|M0)               r3.2<1>:d     r120.0<0;1,0>:d   r120.2<0;1,0>:d  {I@2}
        mov (8|M0)               r59.0<1>:f    0.0:f                               {Compacted}
(W)     shr (1|M0)               r3.2<1>:ud    r3.2<0;1,0>:ud    3:w               {I@1}
        mov (8|M0)               r76.0<1>:f    0.0:f                               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r3.2<0;1,0>:d     r120.6<0;1,0>:uw {I@1}
(W)     mach (1|M0)              r122.0<1>:d   r3.2<0;1,0>:d     r120.3<0;1,0>:d 
        mov (8|M0)               r77.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r78.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r79.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r80.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r81.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r82.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r83.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r60.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r61.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r62.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r63.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r64.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r65.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r66.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r67.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r4.0<1>:f     0.0:f                               {Compacted}
        mov (8|M0)               r5.0<1>:f     0.0:f                               {Compacted}
        mov (8|M0)               r6.0<1>:f     0.0:f                               {Compacted}
        mov (8|M0)               r7.0<1>:f     0.0:f                               {Compacted}
        mov (8|M0)               r8.0<1>:f     0.0:f                               {Compacted}
        mov (8|M0)               r9.0<1>:f     0.0:f                               {Compacted}
        mov (8|M0)               r10.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r11.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r12.0<1>:f    r28.0<0;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r121.3<1>:d   r13.0<0;1,0>:d    2:w               {Compacted}
(W)     mov (1|M0)               r120.0<1>:d   0:w                              
(W)     add (1|M0)               r120.7<1>:d   r2.7<0;1,0>:d     r122.0<0;1,0>:d  {I@3}
        mov (8|M0)               r13.0<1>:f    r28.1<0;1,0>:f                   {Compacted,I@3}
L2352:
(W)     shr (1|M0)               r3.2<1>:ud    r120.0<0;1,0>:ud  3:w               {I@2}
(W)     mov (1|M0)               a0.0<1>:ud    r3.1<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$3.dst}
(W)     mul (1|M0)               r28.1<1>:d    r3.2<0;1,0>:d     1152:w               {A@1}
(W)     and (1|M0)               r28.2<1>:d    r120.0<0;1,0>:d   7:w               {Compacted}
(W)     add3 (1|M0)              r3.6<1>:d     r2.7<0;0>:d       r122.0<0;0>:d     r28.1<0>:d       {I@2}
(W)     shl (1|M0)               r122.3<1>:d   r28.2<0;1,0>:d    7:w               {I@2}
(W)     mov (1|M0)               r28.0<1>:ud   r3.6<0;1,0>:ud                   {I@2}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r28.2<0;1,0>:ud   0x4:uw             
(W)     send.ugm (1|M0)          r97      r28     null:0  a0.0        0x2210B500           {ExBSO,A@2,$6} // wr:1+0, rd:1; load.ugm.d32x4t.a32.bss[a0.0]
(W)     add3 (1|M0)              r28.0<1>:d    r120.7<0;0>:d     r28.1<0;0>:d      16:w               {$6.src}
(W)     shl (1|M0)               r121.0<1>:d   r120.0<0;1,0>:d   9:w               {Compacted}
        sync.nop                             null                             {Compacted,$5.dst}
(W)     send.ugm (1|M0)          r93      r28     null:0  a0.0        0x2210B500           {ExBSO,A@2,$7} // wr:1+0, rd:1; load.ugm.d32x4t.a32.bss[a0.0]
(W)     add3 (1|M0)              r28.0<1>:d    r120.7<0;0>:d     r28.1<0;0>:d      32:w               {$7.src}
(W)     shl (1|M0)               r120.1<1>:d   r28.2<0;1,0>:d    3:w              
(W)     send.ugm (1|M0)          r31      r28     null:0  a0.0        0x2210C500           {ExBSO,A@2,$8} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     add3 (1|M0)              r28.0<1>:d    r120.7<0;0>:d     r28.1<0;0>:d      64:w               {$8.src}
(W)     and (1|M0)               r121.2<1>:d   r122.3<0;1,0>:d   768:w              
(W)     send.ugm (1|M0)          r30      r28     null:0  a0.0        0x2210C500           {ExBSO,A@2,$9} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     add3 (1|M0)              r28.0<1>:d    r120.7<0;0>:d     r28.1<0;0>:d      96:w               {$9.src}
(W)     shl (1|M0)               r122.3<1>:d   r120.0<0;1,0>:d   2:w               {Compacted}
(W)     send.ugm (1|M0)          r29      r28     null:0  a0.0        0x2210C500           {ExBSO,A@2,$10} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     add (1|M0)               r3.4<1>:d     r121.3<0;1,0>:d   r121.0<0;1,0>:d 
(W)     add (1|M0)               r3.7<1>:d     r120.1<0;1,0>:d   -32:w              
(W)     and (1|M0)               r3.2<1>:d     r122.3<0;1,0>:d   4:w               {I@3}
(f1.0)  goto (8|M0)                          L2912                  L2912                
L2744:
        sync.nop                             null                             {Compacted,$8.dst}
        shr (8|M0)               acc0.0<1>:ud  r31.0<1;1,0>:ud   r3.7<0;1,0>:d    {I@3}
        shr (8|M0)               acc2.0<1>:ud  r29.0<1;1,0>:ud   r3.7<0;1,0>:d    {$10.dst}
        shr (8|M0)               r28.0<1>:ud   acc0.0<1;1,0>:ud  2:w              
        and (8|M0)               r28.0<1>:d    r28.0<1;1,0>:d    48:w               {Compacted,I@1}
        bfn.0xF8 (8|M0)          r96.0<1>:ud   acc2.0<1;0>:ud    r120.4<0;0>:ud    r28.0<1>:ud      {I@1} // s0&s1|s2
        shr (8|M0)               acc0.0<1>:ud  r30.0<1;1,0>:ud   r3.7<0;1,0>:d    {$9.dst}
        shr (8|M0)               acc2.0<1>:ud  acc2.0<1;1,0>:ud  4:w              
        shr (8|M0)               r28.0<1>:ud   acc0.0<1;1,0>:ud  2:w              
        and (8|M0)               r28.0<1>:d    r28.0<1;1,0>:d    48:w               {Compacted,I@1}
        bfn.0xF8 (8|M0)          r92.0<1>:ud   acc2.0<1;0>:ud    r120.4<0;0>:ud    r28.0<1>:ud      {I@1} // s0&s1|s2
        goto (8|M0)                          L2912                  L2984                
L2912:
        join (8|M0)                          L2984                                
L2928:
        sync.nop                             null                             {Compacted,$10.src}
        shr (8|M0)               r28.0<1>:ud   r31.0<1;1,0>:ud   r120.1<0;1,0>:d  {$8.dst}
        and (8|M0)               r96.0<1>:d    r28.0<1;1,0>:d    63:w               {Compacted,I@1}
        shr (8|M0)               r28.0<1>:ud   r30.0<1;1,0>:ud   r120.1<0;1,0>:d  {$9.dst}
        and (8|M0)               r92.0<1>:d    r28.0<1;1,0>:d    63:w               {Compacted,I@1}
L2984:
        join (8|M0)                          L9952                                
L3000:
(W)     mov (1|M0)               a0.0<1>:ud    r3.1<0;1,0>:d                    {A@1}
(W)     add3 (1|M0)              r36.0<1>:d    r3.6<0;0>:d       r121.2<0;0>:d     128:w               {$4.src}
        sync.allwr                           ($9,$10)                
(W)     send.ugm (1|M0)          r28      r36     null:0  a0.0        0x2240E500           {ExBSO,A@1,$8} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     add (1|M0)               r36.0<1>:ud   r36.0<0;1,0>:ud   0x80:uw              {$8.src}
        sync.nop                             null                             {Compacted,$4.dst}
(W)     send.ugm (1|M0)          r32      r36     null:0  a0.0        0x2240E500           {ExBSO,A@1,$11} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(f0.1)  goto (8|M0)                          L6656                  L6656                
L3120:
        shr (8|M0)               r104.0<1>:ud  r28.0<1;1,0>:ud   r3.2<0;1,0>:d    {$8.dst}
        shr (8|M0)               r103.0<1>:ud  r29.0<1;1,0>:ud   r3.2<0;1,0>:d   
        and (8|M0)               r104.0<1>:d   r104.0<1;1,0>:d   252645135:d               {I@2}
        and (8|M0)               r29.0<1>:d    r103.0<1;1,0>:d   252645135:d               {I@2}
        mov (8|M0)               r28.0<4>:ub   r104.1<4;1,0>:ub                 {I@2}
        mov (8|M0)               r36.0<2>:hf   r104.0<4;1,0>:ub                 {$11.src}
        mov (8|M0)               r28.0<2>:hf   r28.0<4;1,0>:ub                  {I@1}
        mov (8|M0)               r38.0<2>:hf   r29.0<4;1,0>:ub                 
        mov (8|M0)               r36.1<2>:uw   r28.0<2;1,0>:uw                  {F@2}
        mov (8|M0)               r28.0<4>:ub   r104.2<4;1,0>:ub                
        shr (8|M0)               r102.0<1>:ud  r30.0<1;1,0>:ud   r3.2<0;1,0>:d   
        mov (8|M0)               r37.0<2>:hf   r28.0<4;1,0>:ub                  {I@2}
        mov (8|M0)               r28.0<4>:ub   r104.3<4;1,0>:ub                 {F@1}
        shr (8|M0)               r101.0<1>:ud  r31.0<1;1,0>:ud   r3.2<0;1,0>:d   
        mov (8|M0)               r28.0<2>:hf   r28.0<4;1,0>:ub                  {I@2}
        shr (8|M0)               r99.0<1>:ud   r32.0<1;1,0>:ud   r3.2<0;1,0>:d    {$11.dst}
        mov (8|M0)               r37.1<2>:uw   r28.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r28.0<4>:ub   r29.1<4;1,0>:ub                 
        and (8|M0)               r99.0<1>:d    r99.0<1;1,0>:d    252645135:d               {I@3}
        mov (8|M0)               r28.0<2>:hf   r28.0<4;1,0>:ub                  {I@2}
        mov (8|M0)               acc0.0<1>:f   r93.0<1;1,0>:hf                  {$7.dst}
        mov (8|M0)               r38.1<2>:uw   r28.0<2;1,0>:uw                  {F@2}
        mov (8|M0)               r28.0<4>:ub   r29.2<4;1,0>:ub                 
        mov (8|M0)               r92.0<1>:f    r92.0<1;1,0>:ud                  {Compacted}
        mov (8|M0)               r39.0<2>:hf   r28.0<4;1,0>:ub                  {I@1}
        mov (8|M0)               r28.0<4>:ub   r29.3<4;1,0>:ub                  {F@1}
        and (8|M0)               r29.0<1>:d    r102.0<1;1,0>:d   252645135:d              
        mov (8|M0)               r28.0<2>:hf   r28.0<4;1,0>:ub                  {I@2}
        mov (8|M0)               r40.0<2>:hf   r29.0<4;1,0>:ub                  {I@1}
        mov (8|M0)               r39.1<2>:uw   r28.0<2;1,0>:uw                  {F@2}
        mov (8|M0)               r28.0<4>:ub   r29.1<4;1,0>:ub                 
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        mov (8|M0)               r28.0<2>:hf   r28.0<4;1,0>:ub                  {I@2}
        shr (8|M0)               r95.0<1>:ud   r33.0<1;1,0>:ud   r3.2<0;1,0>:d   
        mov (8|M0)               r40.1<2>:uw   r28.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r28.0<4>:ub   r29.2<4;1,0>:ub                 
        and (8|M0)               r95.0<1>:d    r95.0<1;1,0>:d    252645135:d               {I@3}
        mov (8|M0)               r41.0<2>:hf   r28.0<4;1,0>:ub                  {I@2}
        mov (8|M0)               r28.0<4>:ub   r29.3<4;1,0>:ub                  {F@1}
        and (8|M0)               r29.0<1>:d    r101.0<1;1,0>:d   252645135:d              
        mov (8|M0)               r28.0<2>:hf   r28.0<4;1,0>:ub                  {I@2}
        mov (8|M0)               r42.0<2>:hf   r29.0<4;1,0>:ub                  {I@1}
        mov (8|M0)               r41.1<2>:uw   r28.0<2;1,0>:uw                  {F@2}
        mov (8|M0)               r28.0<4>:ub   r29.1<4;1,0>:ub                 
        mov (8|M0)               r101.0<4>:ub  r99.1<4;1,0>:ub                 
        mov (8|M0)               r28.0<2>:hf   r28.0<4;1,0>:ub                  {I@2}
        mov (8|M0)               r101.0<2>:hf  r101.0<4;1,0>:ub                 {I@1}
        mov (8|M0)               r42.1<2>:uw   r28.0<2;1,0>:uw                  {F@2}
        mov (8|M0)               r28.0<4>:ub   r29.2<4;1,0>:ub                 
        shr (8|M0)               r94.0<1>:ud   r34.0<1;1,0>:ud   r3.2<0;1,0>:d   
        mov (8|M0)               r43.0<2>:hf   r28.0<4;1,0>:ub                  {I@2}
        mov (8|M0)               r28.0<4>:ub   r29.3<4;1,0>:ub                  {F@1}
        mov (8|M0)               r30.0<2>:hf   r95.0<4;1,0>:ub                 
        mov (8|M0)               r28.0<2>:hf   r28.0<4;1,0>:ub                  {I@1}
        and (8|M0)               r94.0<1>:d    r94.0<1;1,0>:d    252645135:d              
        mov (8|M0)               r43.1<2>:uw   r28.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r28.0<2>:hf   r99.0<4;1,0>:ub                  {I@1}
        mov (8|M0)               r28.1<2>:uw   r101.0<2;1,0>:uw                 {F@1}
        mov (8|M0)               r101.0<4>:ub  r99.2<4;1,0>:ub                 
        mov (8|M0)               r99.0<4>:ub   r99.3<4;1,0>:ub                 
        mov (8|M0)               r29.0<2>:hf   r101.0<4;1,0>:ub                 {I@2}
        mul (8|M0)               r101.0<1>:f   -acc0.0<1;1,0>:f  r92.0<1;1,0>:f   {Compacted}
(W)     mov (1|M0)               r92.0<1>:ud   r3.4<0;1,0>:ud                   {F@1}
        mov (8|M0)               r99.0<2>:hf   r99.0<4;1,0>:ub                  {I@2}
        sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          r112     r92     null:0  a0.0        0x2240E500           {ExBSO,$12} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     add (1|M0)               r92.0<1>:ud   r92.0<0;1,0>:ud   0x80:uw              {$12.src}
        mov (8|M0)               r29.1<2>:uw   r99.0<2;1,0>:uw                  {F@1}
(W)     send.ugm (1|M0)          r116     r92     null:0  a0.0        0x2240E500           {ExBSO,A@2,$13} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     add3 (1|M0)              r92.0<1>:d    r121.3<0;0>:d     r121.0<0;0>:d     256:w               {$13.src}
        mov (8|M0)               r99.0<4>:ub   r95.1<4;1,0>:ub                 
(W)     send.ugm (1|M0)          r103     r92     null:0  a0.0        0x2240E500           {ExBSO,A@2,$14} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     add (1|M0)               r92.0<1>:ud   r92.0<0;1,0>:ud   0x80:uw              {$14.src}
        mov (8|M0)               r99.0<2>:hf   r99.0<4;1,0>:ub                  {I@2}
        sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          r107     r92     null:0  a0.0        0x2240E500           {ExBSO,$15} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        mov (8|M0)               r30.1<2>:uw   r99.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r99.0<4>:ub   r95.2<4;1,0>:ub                 
        mov (8|M0)               r95.0<4>:ub   r95.3<4;1,0>:ub                 
        mov (8|M0)               r31.0<2>:hf   r99.0<4;1,0>:ub                  {I@2}
        mov (8|M0)               r95.0<2>:hf   r95.0<4;1,0>:ub                  {I@1}
        mov (8|M0)               r32.0<2>:hf   r94.0<4;1,0>:ub                 
        mov (8|M0)               r31.1<2>:uw   r95.0<2;1,0>:uw                  {F@2}
        mov (8|M0)               r95.0<4>:ub   r94.1<4;1,0>:ub                 
        shr (8|M0)               r98.0<1>:ud   r35.0<1;1,0>:ud   r3.2<0;1,0>:d   
        mov (8|M0)               r95.0<2>:hf   r95.0<4;1,0>:ub                  {I@2}
(W)     mov (8|M0)               r111.0<1>:f   7.826805e-03:f                              
        mov (8|M0)               r32.1<2>:uw   r95.0<2;1,0>:uw                  {F@2}
        mov (8|M0)               r95.0<4>:ub   r94.2<4;1,0>:ub                 
        mov (8|M0)               r94.0<4>:ub   r94.3<4;1,0>:ub                 
        mov (8|M0)               r33.0<2>:hf   r95.0<4;1,0>:ub                  {I@2}
        mov (8|M0)               r94.0<2>:hf   r94.0<4;1,0>:ub                  {I@1}
        sync.nop                             null                             {Compacted,$15.src}
        mov (8|M0)               r92.0<1>:f    r111.0<0;1,0>:f                  {Compacted,F@3}
        mov (8|M0)               r33.1<2>:uw   r94.0<2;1,0>:uw                  {F@2}
        and (8|M0)               r94.0<1>:d    r98.0<1;1,0>:d    252645135:d              
        mov (8|M0)               r93.0<1>:d    r111.1<0;1,0>:d                 
        mov (8|M0)               r95.0<4>:ub   r94.1<4;1,0>:ub                  {I@2}
        mov (8|M0)               r34.0<2>:hf   r94.0<4;1,0>:ub                 
        mov (8|M0)               r95.0<2>:hf   r95.0<4;1,0>:ub                  {I@1}
        mov (8|M0)               r99.0<1>:d    r111.7<0;1,0>:d                 
        mov (8|M0)               r34.1<2>:uw   r95.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r95.0<4>:ub   r94.2<4;1,0>:ub                 
        mov (8|M0)               r94.0<4>:ub   r94.3<4;1,0>:ub                 
        mov (8|M0)               r35.0<2>:hf   r95.0<4;1,0>:ub                  {I@2}
        mov (8|M0)               r94.0<2>:hf   r94.0<4;1,0>:ub                  {I@1}
        mov (8|M0)               r95.0<1>:f    r96.0<1;1,0>:ud                  {Compacted}
        mov (8|M0)               r35.1<2>:uw   r94.0<2;1,0>:uw                  {F@2}
        mov (8|M0)               acc0.0<1>:f   r97.0<1;1,0>:hf                  {$6.dst}
        mov (8|M0)               r98.0<1>:d    r111.6<0;1,0>:d                 
        mov (8|M0)               r96.0<1>:d    r111.4<0;1,0>:d                  {F@2}
        mov (8|M0)               r97.0<1>:d    r111.5<0;1,0>:d                  {F@1}
        mul (8|M0)               r102.0<1>:f   acc0.0<1;1,0>:f   r95.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r94.0<1>:d    r111.2<0;1,0>:d                 
        mov (8|M0)               r95.0<1>:d    r111.3<0;1,0>:d                  {F@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$13.dst}
        dpas.8x8 (8|M0)          r12:f         null:f            r92:hf            r112.0:hf        {$12}
        mov (8|M0)               r92.0<1>:f    r111.0<0;1,0>:f                  {Compacted,$12.src}
        mov (8|M0)               r93.0<1>:d    r111.1<0;1,0>:d                 
        mov (8|M0)               r94.0<1>:d    r111.2<0;1,0>:d                 
        mov (8|M0)               r95.0<1>:d    r111.3<0;1,0>:d                 
        mov (8|M0)               r96.0<1>:d    r111.4<0;1,0>:d                 
        mov (8|M0)               r97.0<1>:d    r111.5<0;1,0>:d                 
        mov (8|M0)               r98.0<1>:d    r111.6<0;1,0>:d                 
        mov (8|M0)               r99.0<1>:d    r111.7<0;1,0>:d                 
        sync.nop                             null                             {Compacted,A@1}
        sync.allwr                           ($12,$14,$15)                
        dpas.8x8 (8|M0)          r12:f         r12:f             r92:hf            r103.0:hf        {Atomic}
        dpas.8x8 (8|M0)          r92:f         null:f            r36:hf            r112.0:hf        {$14}
        dpas.8x8 (8|M0)          r92:f         r92:f             r28:hf            r103.0:hf        {$14}
        mad (8|M0)               acc0.0<1>:f   r4.0<1;0>:f       r102.0<1;0>:f     r92.0<1>:f       {Compacted,$14.dst}
        mad (8|M0)               acc1.0<1>:f   r5.0<1;0>:f       r102.0<1;0>:f     r93.0<1>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   r6.0<1;0>:f       r102.0<1;0>:f     r94.0<1>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r7.0<1;0>:f       r102.0<1;0>:f     r95.0<1>:f       {Compacted}
        mad (8|M0)               r105.0<1>:f   r8.0<1;0>:f       r102.0<1;0>:f     r96.0<1>:f       {Compacted}
        mad (8|M0)               r104.0<1>:f   r9.0<1;0>:f       r102.0<1;0>:f     r97.0<1>:f       {Compacted}
        mad (8|M0)               r103.0<1>:f   r10.0<1;0>:f      r102.0<1;0>:f     r98.0<1>:f       {Compacted}
        mad (8|M0)               r92.0<1>:f    r11.0<1;0>:f      r102.0<1;0>:f     r99.0<1>:f       {Compacted}
        mad (8|M0)               r4.0<1>:f     acc0.0<1;0>:f     r101.0<1;0>:f     r12.0<1>:f      
        mad (8|M0)               r5.0<1>:f     acc1.0<1;0>:f     r101.0<1;0>:f     r13.0<1>:f      
        mad (8|M0)               r6.0<1>:f     acc2.0<1;0>:f     r101.0<1;0>:f     r14.0<1>:f      
        mad (8|M0)               r7.0<1>:f     acc3.0<1;0>:f     r101.0<1;0>:f     r15.0<1>:f      
        mad (8|M0)               r8.0<1>:f     r105.0<1;0>:f     r101.0<1;0>:f     r16.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r9.0<1>:f     r104.0<1;0>:f     r101.0<1;0>:f     r17.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r10.0<1>:f    r103.0<1;0>:f     r101.0<1;0>:f     r18.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r11.0<1>:f    r92.0<1;0>:f      r101.0<1;0>:f     r19.0<1>:f       {Compacted,F@7}
(~f0.0) goto (8|M0)                          L6656                  L6656                
L5296:
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r92.0<1>:d    r3.4<0;1,0>:d     r120.6<0;1,0>:d  {F@1}
(W)     mov (8|M0)               r111.0<1>:f   7.826805e-03:f                              
        sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          r112     r92     null:0  a0.0        0x2240E500           {ExBSO,$0} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     add (1|M0)               r92.0<1>:ud   r92.0<0;1,0>:ud   0x80:uw              {$0.src}
        mov (8|M0)               r93.0<1>:d    r111.1<0;1,0>:d                  {F@1}
(W)     send.ugm (1|M0)          r116     r92     null:0  a0.0        0x2240E500           {ExBSO,A@2,$1} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     add3 (1|M0)              r92.0<1>:d    r3.4<0;0>:d       r120.6<0;0>:d     256:w               {$1.src}
        mov (8|M0)               r94.0<1>:d    r111.2<0;1,0>:d                 
(W)     send.ugm (1|M0)          r103     r92     null:0  a0.0        0x2240E500           {ExBSO,A@2,$2} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     add (1|M0)               r92.0<1>:ud   r92.0<0;1,0>:ud   0x80:uw              {$2.src}
        mov (8|M0)               r95.0<1>:d    r111.3<0;1,0>:d                 
(W)     send.ugm (1|M0)          r107     r92     null:0  a0.0        0x2240E500           {ExBSO,A@2,$9} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        mov (8|M0)               r96.0<1>:d    r111.4<0;1,0>:d                 
        mov (8|M0)               r97.0<1>:d    r111.5<0;1,0>:d                 
        mov (8|M0)               r98.0<1>:d    r111.6<0;1,0>:d                 
        mov (8|M0)               r99.0<1>:d    r111.7<0;1,0>:d                 
        mov (8|M0)               r92.0<1>:f    r111.0<0;1,0>:f                  {Compacted,$9.src}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$1.dst}
        dpas.8x8 (8|M0)          r20:f         null:f            r92:hf            r112.0:hf        {$0}
        mov (8|M0)               r92.0<1>:f    r111.0<0;1,0>:f                  {Compacted,$0.src}
        mov (8|M0)               r93.0<1>:d    r111.1<0;1,0>:d                 
        mov (8|M0)               r94.0<1>:d    r111.2<0;1,0>:d                 
        mov (8|M0)               r95.0<1>:d    r111.3<0;1,0>:d                 
        mov (8|M0)               r96.0<1>:d    r111.4<0;1,0>:d                 
        mov (8|M0)               r97.0<1>:d    r111.5<0;1,0>:d                 
        mov (8|M0)               r98.0<1>:d    r111.6<0;1,0>:d                 
        mov (8|M0)               r99.0<1>:d    r111.7<0;1,0>:d                 
        sync.nop                             null                             {Compacted,A@1}
        sync.allwr                           ($0,$2,$9)                
        dpas.8x8 (8|M0)          r20:f         r20:f             r92:hf            r103.0:hf        {Atomic}
        dpas.8x8 (8|M0)          r92:f         null:f            r36:hf            r112.0:hf        {$2}
        dpas.8x8 (8|M0)          r92:f         r92:f             r28:hf            r103.0:hf        {$2}
        mad (8|M0)               acc0.0<1>:f   r60.0<1;0>:f      r102.0<1;0>:f     r92.0<1>:f       {Compacted,$2.dst}
        mad (8|M0)               acc1.0<1>:f   r61.0<1;0>:f      r102.0<1;0>:f     r93.0<1>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   r62.0<1;0>:f      r102.0<1;0>:f     r94.0<1>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r63.0<1;0>:f      r102.0<1;0>:f     r95.0<1>:f       {Compacted}
        mad (8|M0)               r105.0<1>:f   r64.0<1;0>:f      r102.0<1;0>:f     r96.0<1>:f       {Compacted}
        mad (8|M0)               r104.0<1>:f   r65.0<1;0>:f      r102.0<1;0>:f     r97.0<1>:f       {Compacted}
        mad (8|M0)               r103.0<1>:f   r66.0<1;0>:f      r102.0<1;0>:f     r98.0<1>:f       {Compacted}
        mad (8|M0)               r92.0<1>:f    r67.0<1;0>:f      r102.0<1;0>:f     r99.0<1>:f       {Compacted}
        mad (8|M0)               r60.0<1>:f    acc0.0<1;0>:f     r101.0<1;0>:f     r20.0<1>:f      
        mad (8|M0)               r61.0<1>:f    acc1.0<1;0>:f     r101.0<1;0>:f     r21.0<1>:f      
        mad (8|M0)               r62.0<1>:f    acc2.0<1;0>:f     r101.0<1;0>:f     r22.0<1>:f      
        mad (8|M0)               r63.0<1>:f    acc3.0<1;0>:f     r101.0<1;0>:f     r23.0<1>:f      
        mad (8|M0)               r64.0<1>:f    r105.0<1;0>:f     r101.0<1;0>:f     r24.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r65.0<1>:f    r104.0<1;0>:f     r101.0<1;0>:f     r25.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r66.0<1>:f    r103.0<1;0>:f     r101.0<1;0>:f     r26.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r67.0<1>:f    r92.0<1;0>:f      r101.0<1;0>:f     r27.0<1>:f       {Compacted,F@7}
(~f1.1) goto (8|M0)                          L6656                  L6656                
L5984:
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r92.0<1>:d    r3.4<0;1,0>:d     r120.5<0;1,0>:d  {F@1}
(W)     mov (8|M0)               r111.0<1>:f   7.826805e-03:f                              
        sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          r112     r92     null:0  a0.0        0x2240E500           {ExBSO,$12} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     add (1|M0)               r92.0<1>:ud   r92.0<0;1,0>:ud   0x80:uw              {$12.src}
        mov (8|M0)               r93.0<1>:d    r111.1<0;1,0>:d                  {F@1}
(W)     send.ugm (1|M0)          r116     r92     null:0  a0.0        0x2240E500           {ExBSO,A@2,$13} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     add3 (1|M0)              r92.0<1>:d    r3.4<0;0>:d       r120.5<0;0>:d     256:w               {$13.src}
        mov (8|M0)               r94.0<1>:d    r111.2<0;1,0>:d                 
(W)     send.ugm (1|M0)          r103     r92     null:0  a0.0        0x2240E500           {ExBSO,A@2,$14} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     add (1|M0)               r92.0<1>:ud   r92.0<0;1,0>:ud   0x80:uw              {$14.src}
        mov (8|M0)               r95.0<1>:d    r111.3<0;1,0>:d                 
(W)     send.ugm (1|M0)          r107     r92     null:0  a0.0        0x2240E500           {ExBSO,A@2,$15} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        mov (8|M0)               r96.0<1>:d    r111.4<0;1,0>:d                 
        mov (8|M0)               r97.0<1>:d    r111.5<0;1,0>:d                 
        mov (8|M0)               r98.0<1>:d    r111.6<0;1,0>:d                 
        mov (8|M0)               r99.0<1>:d    r111.7<0;1,0>:d                 
        mov (8|M0)               r92.0<1>:f    r111.0<0;1,0>:f                  {Compacted,$15.src}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$13.dst}
        dpas.8x8 (8|M0)          r44:f         null:f            r92:hf            r112.0:hf        {$12}
        mov (8|M0)               r92.0<1>:f    r111.0<0;1,0>:f                  {Compacted,$12.src}
        mov (8|M0)               r93.0<1>:d    r111.1<0;1,0>:d                 
        mov (8|M0)               r94.0<1>:d    r111.2<0;1,0>:d                 
        mov (8|M0)               r95.0<1>:d    r111.3<0;1,0>:d                 
        mov (8|M0)               r96.0<1>:d    r111.4<0;1,0>:d                 
        mov (8|M0)               r97.0<1>:d    r111.5<0;1,0>:d                 
        mov (8|M0)               r98.0<1>:d    r111.6<0;1,0>:d                 
        mov (8|M0)               r99.0<1>:d    r111.7<0;1,0>:d                 
        sync.nop                             null                             {Compacted,A@1}
        sync.allwr                           ($12,$14,$15)                
        dpas.8x8 (8|M0)          r44:f         r44:f             r92:hf            r103.0:hf        {Atomic}
        dpas.8x8 (8|M0)          r92:f         null:f            r36:hf            r112.0:hf        {$14}
        dpas.8x8 (8|M0)          r92:f         r92:f             r28:hf            r103.0:hf        {$14}
        mad (8|M0)               acc0.0<1>:f   r76.0<1;0>:f      r102.0<1;0>:f     r92.0<1>:f       {Compacted,$14.dst}
        mad (8|M0)               acc1.0<1>:f   r77.0<1;0>:f      r102.0<1;0>:f     r93.0<1>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   r78.0<1;0>:f      r102.0<1;0>:f     r94.0<1>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r79.0<1;0>:f      r102.0<1;0>:f     r95.0<1>:f       {Compacted}
        mad (8|M0)               r31.0<1>:f    r80.0<1;0>:f      r102.0<1;0>:f     r96.0<1>:f       {Compacted}
        mad (8|M0)               r30.0<1>:f    r81.0<1;0>:f      r102.0<1;0>:f     r97.0<1>:f       {Compacted}
        mad (8|M0)               r29.0<1>:f    r82.0<1;0>:f      r102.0<1;0>:f     r98.0<1>:f       {Compacted}
        mad (8|M0)               r28.0<1>:f    r83.0<1;0>:f      r102.0<1;0>:f     r99.0<1>:f       {Compacted}
        mad (8|M0)               r76.0<1>:f    acc0.0<1;0>:f     r101.0<1;0>:f     r44.0<1>:f      
        mad (8|M0)               r77.0<1>:f    acc1.0<1;0>:f     r101.0<1;0>:f     r45.0<1>:f      
        mad (8|M0)               r78.0<1>:f    acc2.0<1;0>:f     r101.0<1;0>:f     r46.0<1>:f      
        mad (8|M0)               r79.0<1>:f    acc3.0<1;0>:f     r101.0<1;0>:f     r47.0<1>:f      
        mad (8|M0)               r80.0<1>:f    r31.0<1;0>:f      r101.0<1;0>:f     r48.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r81.0<1>:f    r30.0<1;0>:f      r101.0<1;0>:f     r49.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r82.0<1>:f    r29.0<1;0>:f      r101.0<1;0>:f     r50.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r83.0<1>:f    r28.0<1;0>:f      r101.0<1;0>:f     r51.0<1>:f       {Compacted,F@7}
L6656:
        join (8|M0)                          L9952                                
L6672:
(W)     add (1|M0)               r92.4<1>:d    r3.6<0;1,0>:d     r120.3<0;1,0>:d 
(W)     mov (1|M0)               a0.0<1>:ud    r3.1<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$8.dst}
(W)     add3 (1|M0)              r28.0<1>:d    r3.6<0;0>:d       r120.3<0;0>:d     16:w               {F@1}
(W)     mov (1|M0)               r92.0<1>:ud   r92.4<0;1,0>:ud                  {I@3}
        sync.nop                             null                             {Compacted,$7.dst}
(W)     send.ugm (1|M0)          r93      r92     null:0  a0.0        0x2210B500           {ExBSO,A@1,$5} // wr:1+0, rd:1; load.ugm.d32x4t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$5.src}
(W)     send.ugm (1|M0)          r92      r28     null:0  a0.0        0x2210B500           {ExBSO,$0} // wr:1+0, rd:1; load.ugm.d32x4t.a32.bss[a0.0]
(W)     add3 (1|M0)              r28.0<1>:d    r3.6<0;0>:d       r120.3<0;0>:d     32:w               {$0.src}
(W)     send.ugm (1|M0)          r31      r28     null:0  a0.0        0x2210C500           {ExBSO,A@1,$1} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     add3 (1|M0)              r28.0<1>:d    r3.6<0;0>:d       r120.3<0;0>:d     64:w               {$1.src}
(W)     send.ugm (1|M0)          r30      r28     null:0  a0.0        0x2210C500           {ExBSO,A@1,$2} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     add3 (1|M0)              r28.0<1>:d    r3.6<0;0>:d       r120.3<0;0>:d     96:w               {$2.src}
(W)     send.ugm (1|M0)          r29      r28     null:0  a0.0        0x2210C500           {ExBSO,A@1,$7} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(f1.0)  goto (8|M0)                          L7064                  L7064                
L6904:
        shr (8|M0)               acc0.0<1>:ud  r31.0<1;1,0>:ud   r3.7<0;1,0>:d    {$1.dst}
        shr (8|M0)               acc2.0<1>:ud  r29.0<1;1,0>:ud   r3.7<0;1,0>:d    {$7.dst}
        shr (8|M0)               r28.0<1>:ud   acc0.0<1;1,0>:ud  2:w              
        and (8|M0)               r28.0<1>:d    r28.0<1;1,0>:d    48:w               {Compacted,I@1}
        bfn.0xF8 (8|M0)          r95.0<1>:ud   acc2.0<1;0>:ud    r120.4<0;0>:ud    r28.0<1>:ud      {I@1} // s0&s1|s2
        shr (8|M0)               acc0.0<1>:ud  r30.0<1;1,0>:ud   r3.7<0;1,0>:d    {$2.dst}
        shr (8|M0)               acc2.0<1>:ud  acc2.0<1;1,0>:ud  4:w              
        shr (8|M0)               r28.0<1>:ud   acc0.0<1;1,0>:ud  2:w              
        and (8|M0)               r28.0<1>:d    r28.0<1;1,0>:d    48:w               {Compacted,I@1}
        bfn.0xF8 (8|M0)          r94.0<1>:ud   acc2.0<1;0>:ud    r120.4<0;0>:ud    r28.0<1>:ud      {I@1} // s0&s1|s2
        goto (8|M0)                          L7064                  L7136                
L7064:
        join (8|M0)                          L7136                                
L7080:
        sync.nop                             null                             {Compacted,$7.src}
        shr (8|M0)               r28.0<1>:ud   r31.0<1;1,0>:ud   r120.1<0;1,0>:d  {$1.dst}
        and (8|M0)               r95.0<1>:d    r28.0<1;1,0>:d    63:w               {Compacted,I@1}
        shr (8|M0)               r28.0<1>:ud   r30.0<1;1,0>:ud   r120.1<0;1,0>:d  {$2.dst}
        and (8|M0)               r94.0<1>:d    r28.0<1;1,0>:d    63:w               {Compacted,I@1}
L7136:
        join (8|M0)                          L9952                                
L7152:
(W)     mov (1|M0)               a0.0<1>:ud    r3.1<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     add3 (1|M0)              r36.0<1>:d    r92.4<0;0>:d      r121.2<0;0>:d     128:w               {$11.src}
        sync.allwr                           ($1,$2,$7)                
(W)     send.ugm (1|M0)          r28      r36     null:0  a0.0        0x2240E500           {ExBSO,A@1,$3} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     add (1|M0)               r36.0<1>:ud   r36.0<0;1,0>:ud   0x80:uw              {$3.src}
        sync.nop                             null                             {Compacted,$11.dst}
(W)     send.ugm (1|M0)          r32      r36     null:0  a0.0        0x2240E500           {ExBSO,A@1,$4} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(f0.1)  goto (8|M0)                          L9896                  L9896                
L7280:
        shr (8|M0)               r103.0<1>:ud  r28.0<1;1,0>:ud   r3.2<0;1,0>:d    {$3.dst}
        shr (8|M0)               r102.0<1>:ud  r29.0<1;1,0>:ud   r3.2<0;1,0>:d   
        and (8|M0)               r103.0<1>:d   r103.0<1;1,0>:d   252645135:d               {I@2}
        and (8|M0)               r29.0<1>:d    r102.0<1;1,0>:d   252645135:d               {I@2}
        mov (8|M0)               r28.0<4>:ub   r103.1<4;1,0>:ub                 {I@2}
        mov (8|M0)               r36.0<2>:hf   r103.0<4;1,0>:ub                 {$4.src}
        mov (8|M0)               r28.0<2>:hf   r28.0<4;1,0>:ub                  {I@1}
        mov (8|M0)               r38.0<2>:hf   r29.0<4;1,0>:ub                 
        mov (8|M0)               r36.1<2>:uw   r28.0<2;1,0>:uw                  {F@2}
        mov (8|M0)               r28.0<4>:ub   r103.2<4;1,0>:ub                
        shr (8|M0)               r101.0<1>:ud  r30.0<1;1,0>:ud   r3.2<0;1,0>:d   
        mov (8|M0)               r37.0<2>:hf   r28.0<4;1,0>:ub                  {I@2}
        mov (8|M0)               r28.0<4>:ub   r103.3<4;1,0>:ub                 {F@1}
        shr (8|M0)               r99.0<1>:ud   r31.0<1;1,0>:ud   r3.2<0;1,0>:d   
        mov (8|M0)               r28.0<2>:hf   r28.0<4;1,0>:ub                  {I@2}
        shr (8|M0)               r98.0<1>:ud   r32.0<1;1,0>:ud   r3.2<0;1,0>:d    {$4.dst}
        mov (8|M0)               r37.1<2>:uw   r28.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r28.0<4>:ub   r29.1<4;1,0>:ub                 
        shr (8|M0)               r97.0<1>:ud   r33.0<1;1,0>:ud   r3.2<0;1,0>:d    {$6.dst}
        mov (8|M0)               r28.0<2>:hf   r28.0<4;1,0>:ub                  {I@2}
        shr (8|M0)               r96.0<1>:ud   r34.0<1;1,0>:ud   r3.2<0;1,0>:d   
        mov (8|M0)               r38.1<2>:uw   r28.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r28.0<4>:ub   r29.2<4;1,0>:ub                 
        shr (8|M0)               r104.0<1>:ud  r35.0<1;1,0>:ud   r3.2<0;1,0>:d   
        mov (8|M0)               r39.0<2>:hf   r28.0<4;1,0>:ub                  {I@2}
        mov (8|M0)               r28.0<4>:ub   r29.3<4;1,0>:ub                  {F@1}
        and (8|M0)               r29.0<1>:d    r101.0<1;1,0>:d   252645135:d              
        mov (8|M0)               r28.0<2>:hf   r28.0<4;1,0>:ub                  {I@2}
        mov (8|M0)               r40.0<2>:hf   r29.0<4;1,0>:ub                  {I@1}
        mov (8|M0)               r39.1<2>:uw   r28.0<2;1,0>:uw                  {F@2}
        mov (8|M0)               r28.0<4>:ub   r29.1<4;1,0>:ub                 
        mov (8|M0)               r95.0<1>:f    r95.0<1;1,0>:ud                  {Compacted}
        mov (8|M0)               r28.0<2>:hf   r28.0<4;1,0>:ub                  {I@1}
        mov (8|M0)               acc0.0<1>:f   r93.0<1;1,0>:hf                  {$5.dst}
        mov (8|M0)               r40.1<2>:uw   r28.0<2;1,0>:uw                  {F@2}
        mov (8|M0)               r28.0<4>:ub   r29.2<4;1,0>:ub                 
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        mov (8|M0)               r41.0<2>:hf   r28.0<4;1,0>:ub                  {I@2}
        mov (8|M0)               r28.0<4>:ub   r29.3<4;1,0>:ub                  {F@1}
        and (8|M0)               r29.0<1>:d    r99.0<1;1,0>:d    252645135:d              
        mov (8|M0)               r28.0<2>:hf   r28.0<4;1,0>:ub                  {I@2}
        and (8|M0)               r99.0<1>:d    r98.0<1;1,0>:d    252645135:d              
        mov (8|M0)               r41.1<2>:uw   r28.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r28.0<4>:ub   r29.1<4;1,0>:ub                  {I@3}
        mov (8|M0)               r42.0<2>:hf   r29.0<4;1,0>:ub                 
        mov (8|M0)               r28.0<2>:hf   r28.0<4;1,0>:ub                  {I@1}
        mov (8|M0)               r98.0<4>:ub   r99.1<4;1,0>:ub                 
        mov (8|M0)               r42.1<2>:uw   r28.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r28.0<4>:ub   r29.2<4;1,0>:ub                 
        mov (8|M0)               r98.0<2>:hf   r98.0<4;1,0>:ub                  {I@3}
        mov (8|M0)               r43.0<2>:hf   r28.0<4;1,0>:ub                  {I@1}
        mov (8|M0)               r28.0<4>:ub   r29.3<4;1,0>:ub                  {F@1}
(W)     mov (1|M0)               r103.0<1>:ud  r3.4<0;1,0>:ud                  
        mov (8|M0)               r28.0<2>:hf   r28.0<4;1,0>:ub                  {I@2}
        mul (8|M0)               r102.0<1>:f   acc0.0<1;1,0>:f   r95.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r43.1<2>:uw   r28.0<2;1,0>:uw                  {F@2}
        mov (8|M0)               r28.0<2>:hf   r99.0<4;1,0>:ub                  {I@1}
        mov (8|M0)               r28.1<2>:uw   r98.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r98.0<4>:ub   r99.2<4;1,0>:ub                 
        mov (8|M0)               acc0.0<1>:f   r92.0<1;1,0>:hf                 
        mov (8|M0)               r29.0<2>:hf   r98.0<4;1,0>:ub                  {I@1}
        mov (8|M0)               r98.0<4>:ub   r99.3<4;1,0>:ub                  {F@1}
        mov (8|M0)               r92.0<1>:f    r94.0<1;1,0>:ud                  {Compacted}
        mov (8|M0)               r98.0<2>:hf   r98.0<4;1,0>:ub                  {I@1}
        mul (8|M0)               r101.0<1>:f   -acc0.0<1;1,0>:f  r92.0<1;1,0>:f   {Compacted,F@2}
        mov (8|M0)               r29.1<2>:uw   r98.0<2;1,0>:uw                  {F@2}
        and (8|M0)               r98.0<1>:d    r97.0<1;1,0>:d    252645135:d              
        sync.nop                             null                             {Compacted,F@1}
(W)     send.ugm (1|M0)          r92      r103    null:0  a0.0        0x2240E500           {ExBSO,$8} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        mov (8|M0)               r97.0<4>:ub   r98.1<4;1,0>:ub                  {I@1}
        mov (8|M0)               r30.0<2>:hf   r98.0<4;1,0>:ub                 
        mov (8|M0)               r97.0<2>:hf   r97.0<4;1,0>:ub                  {I@1}
(W)     add (1|M0)               r103.0<1>:ud  r103.0<0;1,0>:ud  0x80:uw              {$8.src}
        mov (8|M0)               r30.1<2>:uw   r97.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r97.0<4>:ub   r98.2<4;1,0>:ub                 
(W)     add3 (1|M0)              r121.0<1>:d   r121.3<0;0>:d     r121.0<0;0>:d     256:w              
        mov (8|M0)               r31.0<2>:hf   r97.0<4;1,0>:ub                  {I@2}
        mov (8|M0)               r97.0<4>:ub   r98.3<4;1,0>:ub                  {F@1}
        mov (8|M0)               r97.0<2>:hf   r97.0<4;1,0>:ub                  {I@1}
        mov (8|M0)               r31.1<2>:uw   r97.0<2;1,0>:uw                  {F@1}
        and (8|M0)               r97.0<1>:d    r96.0<1;1,0>:d    252645135:d              
        mov (8|M0)               r96.0<4>:ub   r97.1<4;1,0>:ub                  {I@1}
        mov (8|M0)               r32.0<2>:hf   r97.0<4;1,0>:ub                 
        mov (8|M0)               r96.0<2>:hf   r96.0<4;1,0>:ub                  {I@1}
        mov (8|M0)               r32.1<2>:uw   r96.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r96.0<4>:ub   r97.2<4;1,0>:ub                 
        mov (8|M0)               r33.0<2>:hf   r96.0<4;1,0>:ub                  {I@1}
        mov (8|M0)               r96.0<4>:ub   r97.3<4;1,0>:ub                  {F@1}
        and (8|M0)               r97.0<1>:d    r104.0<1;1,0>:d   252645135:d              
        mov (8|M0)               r96.0<2>:hf   r96.0<4;1,0>:ub                  {I@2}
        mov (8|M0)               r34.0<2>:hf   r97.0<4;1,0>:ub                  {I@1}
        mov (8|M0)               r33.1<2>:uw   r96.0<2;1,0>:uw                  {F@2}
        mov (8|M0)               r96.0<4>:ub   r97.1<4;1,0>:ub                 
        mov (8|M0)               r96.0<2>:hf   r96.0<4;1,0>:ub                  {I@1}
        mov (8|M0)               r34.1<2>:uw   r96.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r96.0<4>:ub   r97.2<4;1,0>:ub                 
        mov (8|M0)               r35.0<2>:hf   r96.0<4;1,0>:ub                  {I@1}
        mov (8|M0)               r96.0<4>:ub   r97.3<4;1,0>:ub                  {F@1}
        mov (8|M0)               r96.0<2>:hf   r96.0<4;1,0>:ub                  {I@1}
        mov (8|M0)               r35.1<2>:uw   r96.0<2;1,0>:uw                  {F@1}
(W)     send.ugm (1|M0)          r96      r103    null:0  a0.0        0x2240E500           {ExBSO,A@1,$9} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$9.src}
(W)     send.ugm (1|M0)          r103     r121    null:0  a0.0        0x2240E500           {ExBSO,$12} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     add (1|M0)               r121.0<1>:ud  r121.0<0;1,0>:ud  0x80:uw              {$12.src}
(W)     send.ugm (1|M0)          r107     r121    null:0  a0.0        0x2240E500           {ExBSO,A@1,$13} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$9.dst}
        dpas.8x8 (8|M0)          r92:f         null:f            r36:hf            r92.0:hf         {$8}
        sync.allwr                           ($8,$13)                
        dpas.8x8 (8|M0)          r92:f         r92:f             r28:hf            r103.0:hf        {$12}
        mad (8|M0)               acc0.0<1>:f   r52.0<1;0>:f      r102.0<1;0>:f     r92.0<1>:f       {Compacted,$12.dst}
        mad (8|M0)               acc1.0<1>:f   r53.0<1;0>:f      r102.0<1;0>:f     r93.0<1>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   r54.0<1;0>:f      r102.0<1;0>:f     r94.0<1>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r55.0<1;0>:f      r102.0<1;0>:f     r95.0<1>:f       {Compacted}
        mad (8|M0)               r105.0<1>:f   r56.0<1;0>:f      r102.0<1;0>:f     r96.0<1>:f       {Compacted}
        mad (8|M0)               r104.0<1>:f   r57.0<1;0>:f      r102.0<1;0>:f     r97.0<1>:f       {Compacted}
        mad (8|M0)               r103.0<1>:f   r58.0<1;0>:f      r102.0<1;0>:f     r98.0<1>:f       {Compacted}
        mad (8|M0)               r92.0<1>:f    r59.0<1;0>:f      r102.0<1;0>:f     r99.0<1>:f       {Compacted}
        mad (8|M0)               r52.0<1>:f    acc0.0<1;0>:f     r101.0<1;0>:f     r12.0<1>:f      
        mad (8|M0)               r53.0<1>:f    acc1.0<1;0>:f     r101.0<1;0>:f     r13.0<1>:f      
        mad (8|M0)               r54.0<1>:f    acc2.0<1;0>:f     r101.0<1;0>:f     r14.0<1>:f      
        mad (8|M0)               r55.0<1>:f    acc3.0<1;0>:f     r101.0<1;0>:f     r15.0<1>:f      
        mad (8|M0)               r56.0<1>:f    r105.0<1;0>:f     r101.0<1;0>:f     r16.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r57.0<1>:f    r104.0<1;0>:f     r101.0<1;0>:f     r17.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r58.0<1>:f    r103.0<1;0>:f     r101.0<1;0>:f     r18.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r59.0<1>:f    r92.0<1;0>:f      r101.0<1;0>:f     r19.0<1>:f       {Compacted,F@7}
(~f0.0) goto (8|M0)                          L9896                  L9896                
L9144:
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r103.0<1>:d   r3.4<0;1,0>:d     r120.6<0;1,0>:d  {F@2}
(W)     add3 (1|M0)              r121.0<1>:d   r3.4<0;0>:d       r120.6<0;0>:d     256:w              
(W)     send.ugm (1|M0)          r92      r103    null:0  a0.0        0x2240E500           {ExBSO,A@1,$14} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     add (1|M0)               r103.0<1>:ud  r103.0<0;1,0>:ud  0x80:uw              {$14.src}
(W)     send.ugm (1|M0)          r96      r103    null:0  a0.0        0x2240E500           {ExBSO,A@1,$15} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$15.src}
(W)     send.ugm (1|M0)          r103     r121    null:0  a0.0        0x2240E500           {ExBSO,$0} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     add (1|M0)               r121.0<1>:ud  r121.0<0;1,0>:ud  0x80:uw              {$0.src}
(W)     send.ugm (1|M0)          r107     r121    null:0  a0.0        0x2240E500           {ExBSO,A@1,$1} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$15.dst}
        dpas.8x8 (8|M0)          r92:f         null:f            r36:hf            r92.0:hf         {$14}
        sync.allwr                           ($1,$14)                
        dpas.8x8 (8|M0)          r92:f         r92:f             r28:hf            r103.0:hf        {$0}
        mad (8|M0)               acc0.0<1>:f   r68.0<1;0>:f      r102.0<1;0>:f     r92.0<1>:f       {Compacted,$0.dst}
        mad (8|M0)               acc1.0<1>:f   r69.0<1;0>:f      r102.0<1;0>:f     r93.0<1>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   r70.0<1;0>:f      r102.0<1;0>:f     r94.0<1>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r71.0<1;0>:f      r102.0<1;0>:f     r95.0<1>:f       {Compacted}
        mad (8|M0)               r105.0<1>:f   r72.0<1;0>:f      r102.0<1;0>:f     r96.0<1>:f       {Compacted}
        mad (8|M0)               r104.0<1>:f   r73.0<1;0>:f      r102.0<1;0>:f     r97.0<1>:f       {Compacted}
        mad (8|M0)               r103.0<1>:f   r74.0<1;0>:f      r102.0<1;0>:f     r98.0<1>:f       {Compacted}
        mad (8|M0)               r92.0<1>:f    r75.0<1;0>:f      r102.0<1;0>:f     r99.0<1>:f       {Compacted}
        mad (8|M0)               r68.0<1>:f    acc0.0<1;0>:f     r101.0<1;0>:f     r20.0<1>:f      
        mad (8|M0)               r69.0<1>:f    acc1.0<1;0>:f     r101.0<1;0>:f     r21.0<1>:f      
        mad (8|M0)               r70.0<1>:f    acc2.0<1;0>:f     r101.0<1;0>:f     r22.0<1>:f      
        mad (8|M0)               r71.0<1>:f    acc3.0<1;0>:f     r101.0<1;0>:f     r23.0<1>:f      
        mad (8|M0)               r72.0<1>:f    r105.0<1;0>:f     r101.0<1;0>:f     r24.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r73.0<1>:f    r104.0<1;0>:f     r101.0<1;0>:f     r25.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r74.0<1>:f    r103.0<1;0>:f     r101.0<1;0>:f     r26.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r75.0<1>:f    r92.0<1;0>:f      r101.0<1;0>:f     r27.0<1>:f       {Compacted,F@7}
(~f1.1) goto (8|M0)                          L9896                  L9896                
L9528:
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r103.0<1>:d   r3.4<0;1,0>:d     r120.5<0;1,0>:d  {F@2}
(W)     add3 (1|M0)              r121.0<1>:d   r3.4<0;0>:d       r120.5<0;0>:d     256:w              
(W)     send.ugm (1|M0)          r92      r103    null:0  a0.0        0x2240E500           {ExBSO,A@1,$2} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     add (1|M0)               r103.0<1>:ud  r103.0<0;1,0>:ud  0x80:uw              {$2.src}
(W)     send.ugm (1|M0)          r96      r103    null:0  a0.0        0x2240E500           {ExBSO,A@1,$8} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$8.src}
(W)     send.ugm (1|M0)          r103     r121    null:0  a0.0        0x2240E500           {ExBSO,$9} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     add (1|M0)               r121.0<1>:ud  r121.0<0;1,0>:ud  0x80:uw              {$9.src}
(W)     send.ugm (1|M0)          r107     r121    null:0  a0.0        0x2240E500           {ExBSO,A@1,$12} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$8.dst}
        dpas.8x8 (8|M0)          r92:f         null:f            r36:hf            r92.0:hf         {$2}
        sync.allwr                           ($2,$12)                
        dpas.8x8 (8|M0)          r92:f         r92:f             r28:hf            r103.0:hf        {$9}
        mad (8|M0)               acc0.0<1>:f   r84.0<1;0>:f      r102.0<1;0>:f     r92.0<1>:f       {Compacted,$9.dst}
        mad (8|M0)               acc1.0<1>:f   r85.0<1;0>:f      r102.0<1;0>:f     r93.0<1>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   r86.0<1;0>:f      r102.0<1;0>:f     r94.0<1>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r87.0<1;0>:f      r102.0<1;0>:f     r95.0<1>:f       {Compacted}
        mad (8|M0)               r31.0<1>:f    r88.0<1;0>:f      r102.0<1;0>:f     r96.0<1>:f       {Compacted}
        mad (8|M0)               r30.0<1>:f    r89.0<1;0>:f      r102.0<1;0>:f     r97.0<1>:f       {Compacted}
        mad (8|M0)               r29.0<1>:f    r90.0<1;0>:f      r102.0<1;0>:f     r98.0<1>:f       {Compacted}
        mad (8|M0)               r28.0<1>:f    r91.0<1;0>:f      r102.0<1;0>:f     r99.0<1>:f       {Compacted}
        mad (8|M0)               r84.0<1>:f    acc0.0<1;0>:f     r101.0<1;0>:f     r44.0<1>:f      
        mad (8|M0)               r85.0<1>:f    acc1.0<1;0>:f     r101.0<1;0>:f     r45.0<1>:f      
        mad (8|M0)               r86.0<1>:f    acc2.0<1;0>:f     r101.0<1;0>:f     r46.0<1>:f      
        mad (8|M0)               r87.0<1>:f    acc3.0<1;0>:f     r101.0<1;0>:f     r47.0<1>:f      
        mad (8|M0)               r88.0<1>:f    r31.0<1;0>:f      r101.0<1;0>:f     r48.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r89.0<1>:f    r30.0<1;0>:f      r101.0<1;0>:f     r49.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r90.0<1>:f    r29.0<1;0>:f      r101.0<1;0>:f     r50.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r91.0<1>:f    r28.0<1;0>:f      r101.0<1;0>:f     r51.0<1>:f       {Compacted,F@7}
L9896:
        join (8|M0)                          L9952                                
L9912:
(W)     add (1|M0)               r120.0<1>:d   r120.0<0;1,0>:d   1:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r120.0<0;1,0>:ud  r121.6<0;1,0>:ud {I@1}
(f1.0)  goto.b (8|M0)                        L9952                  L2352                
L9952:
        join (8|M0)                          L16256                                
L9968:
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r122.2<0;1,0>:d   0:w              
(f0.1)  goto (8|M0)                          L16256                  L16256                
L10000:
(W)     mul (1|M0)               acc0.0<1>:d   r121.7<0;1,0>:d   r2.12<0;1,0>:uw  {A@7}
(W)     mach (1|M0)              r2.0<1>:d     r121.7<0;1,0>:d   r2.6<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r3.3<0;1,0>:d                    {A@1}
        add3 (8|M0)              acc0.0<1>:d   r2.0<0;0>:d       r123.0<1;0>:uw    r121.4<0>:d      {I@2}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r121.5<0;1,0>:d   r121.4<0;1,0>:d 
        shl (8|M0)               r12.0<1>:d    acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          r13      r12     null:0  a0.0        0x22100500           {ExBSO,A@1,$13} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (4|M0)               r122.4<1>:d   r13.0<1;1,0>:d                   {$13.dst}
(W)     mov (4|M0)               r120.4<1>:f   r13.4<1;1,0>:f                  
(f0.0)  goto (8|M0)                          L12024                  L12024                
L10160:
(W)     mul (1|M0)               acc0.0<1>:d   r122.4<0;1,0>:d   r2.10<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r3.0<1>:d     r122.4<0;1,0>:d   r2.5<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r121.1<0;1,0>:ud  0x1:uw             
(W)     add (1|M0)               r2.0<1>:d     r120.2<0;1,0>:d   r3.0<0;1,0>:d    {Compacted,I@3}
        mov (8|M0)               r13.0<1>:f    r4.0<1;1,0>:f                    {Compacted}
(W)     shl (1|M0)               r2.0<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r2      r13:1   a0.0        0x2200B704           {ExBSO,A@1,$14} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f1.0) goto (8|M0)                          L11088                  L11088                
L10280:
(W)     mul (1|M0)               acc0.0<1>:d   r122.5<0;1,0>:d   r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r2.0<1>:d     r122.5<0;1,0>:d   r2.5<0;1,0>:d    {$14.src}
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r121.1<0;1,0>:d   2:w              
(W)     add (1|M0)               r2.0<1>:d     r120.2<0;1,0>:d   r2.0<0;1,0>:d    {Compacted,I@3}
        mov (8|M0)               r13.0<1>:f    r5.0<1;1,0>:f                    {Compacted}
(W)     shl (1|M0)               r2.0<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r2      r13:1   a0.0        0x2200B704           {ExBSO,A@1,$15} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(f1.1)  goto (8|M0)                          L11088                  L11088                
L10400:
(W)     mul (1|M0)               acc0.0<1>:d   r122.6<0;1,0>:d   r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r2.0<1>:d     r122.6<0;1,0>:d   r2.5<0;1,0>:d    {$15.src}
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r121.1<0;1,0>:ud  0x3:uw             
(W)     add (1|M0)               r2.0<1>:d     r120.2<0;1,0>:d   r2.0<0;1,0>:d    {Compacted,I@3}
        mov (8|M0)               r13.0<1>:f    r6.0<1;1,0>:f                    {Compacted}
(W)     shl (1|M0)               r2.0<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r2      r13:1   a0.0        0x2200B704           {ExBSO,A@1,$0} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f0.1) goto (8|M0)                          L11088                  L11088                
L10520:
(W)     mul (1|M0)               acc0.0<1>:d   r122.7<0;1,0>:d   r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r2.0<1>:d     r122.7<0;1,0>:d   r2.5<0;1,0>:d    {$0.src}
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r121.1<0;1,0>:d   4:w              
(W)     add (1|M0)               r2.0<1>:d     r120.2<0;1,0>:d   r2.0<0;1,0>:d    {Compacted,I@3}
        mov (8|M0)               r13.0<1>:f    r7.0<1;1,0>:f                    {Compacted}
(W)     shl (1|M0)               r2.0<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r2      r13:1   a0.0        0x2200B704           {ExBSO,A@1,$1} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(f0.0)  goto (8|M0)                          L11088                  L11088                
L10640:
(W)     mul (1|M0)               acc0.0<1>:d   r120.4<0;1,0>:d   r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r2.0<1>:d     r120.4<0;1,0>:d   r2.5<0;1,0>:d    {$1.src}
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r121.1<0;1,0>:ud  0x5:uw             
(W)     add (1|M0)               r2.0<1>:d     r120.2<0;1,0>:d   r2.0<0;1,0>:d    {Compacted,I@3}
        mov (8|M0)               r13.0<1>:f    r8.0<1;1,0>:f                    {Compacted}
(W)     shl (1|M0)               r2.0<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r2      r13:1   a0.0        0x2200B704           {ExBSO,A@1,$2} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f1.1) goto (8|M0)                          L11088                  L11088                
L10760:
(W)     mul (1|M0)               acc0.0<1>:d   r120.5<0;1,0>:d   r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r2.0<1>:d     r120.5<0;1,0>:d   r2.5<0;1,0>:d    {$2.src}
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r121.1<0;1,0>:d   6:w              
(W)     add (1|M0)               r2.0<1>:d     r120.2<0;1,0>:d   r2.0<0;1,0>:d    {Compacted,I@3}
        mov (8|M0)               r13.0<1>:f    r9.0<1;1,0>:f                    {Compacted}
(W)     shl (1|M0)               r2.0<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r2      r13:1   a0.0        0x2200B704           {ExBSO,A@1,$8} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(f0.1)  goto (8|M0)                          L11088                  L11088                
L10880:
(W)     mul (1|M0)               acc0.0<1>:d   r120.6<0;1,0>:d   r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r2.0<1>:d     r120.6<0;1,0>:d   r2.5<0;1,0>:d    {$8.src}
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r121.1<0;1,0>:ud  0x7:uw             
(W)     add (1|M0)               r2.0<1>:d     r120.2<0;1,0>:d   r2.0<0;1,0>:d    {Compacted,I@3}
        mov (8|M0)               r13.0<1>:f    r10.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r2.0<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r2      r13:1   a0.0        0x2200B704           {ExBSO,A@1,$9} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f0.0) goto (8|M0)                          L11088                  L11088                
L11000:
(W)     mul (1|M0)               acc0.0<1>:d   r120.7<0;1,0>:d   r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r2.0<1>:d     r120.7<0;1,0>:d   r2.5<0;1,0>:d    {$9.src}
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r2.0<1>:d     r120.2<0;1,0>:d   r2.0<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r4.0<1>:f     r11.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r2.0<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r2      r4:1    a0.0        0x2200B704           {ExBSO,A@1,$12} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
L11088:
        join (8|M0)                          L12024                                
L11104:
        sync.allrd                           ($0,$1,$2,$8,$9,$12,$15)                
(W)     or (1|M0)                r2.0<1>:d     r120.2<0;1,0>:d   8:w               {Compacted,$14.src}
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     r3.0<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r4.0<1>:f     r52.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r3      r4:1    a0.0        0x2200B704           {ExBSO,A@1,$13} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f1.0) goto (8|M0)                          L12024                  L12064                
L11200:
(W)     mul (1|M0)               acc0.0<1>:d   r122.5<0;1,0>:d   r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r3.0<1>:d     r122.5<0;1,0>:d   r2.5<0;1,0>:d    {$13.src}
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r121.1<0;1,0>:d   2:w              
(W)     add (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     r3.0<0;1,0>:d    {Compacted,I@3}
        mov (8|M0)               r4.0<1>:f     r53.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r3      r4:1    a0.0        0x2200B704           {ExBSO,A@1,$6} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(f1.1)  goto (8|M0)                          L12024                  L12064                
L11320:
(W)     mul (1|M0)               acc0.0<1>:d   r122.6<0;1,0>:d   r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r3.0<1>:d     r122.6<0;1,0>:d   r2.5<0;1,0>:d    {$6.src}
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r121.1<0;1,0>:ud  0x3:uw             
(W)     add (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     r3.0<0;1,0>:d    {Compacted,I@3}
        mov (8|M0)               r4.0<1>:f     r54.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r3      r4:1    a0.0        0x2200B704           {ExBSO,A@1,$10} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f1.0) goto (8|M0)                          L12024                  L12064                
L11440:
(W)     mul (1|M0)               acc0.0<1>:d   r122.7<0;1,0>:d   r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r3.0<1>:d     r122.7<0;1,0>:d   r2.5<0;1,0>:d    {$10.src}
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r121.1<0;1,0>:d   4:w              
(W)     add (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     r3.0<0;1,0>:d    {Compacted,I@3}
        mov (8|M0)               r4.0<1>:f     r55.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r3      r4:1    a0.0        0x2200B704           {ExBSO,A@1,$11} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(f0.1)  goto (8|M0)                          L12024                  L12064                
L11560:
(W)     mul (1|M0)               acc0.0<1>:d   r120.4<0;1,0>:d   r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r3.0<1>:d     r120.4<0;1,0>:d   r2.5<0;1,0>:d    {$11.src}
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r121.1<0;1,0>:ud  0x5:uw             
(W)     add (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     r3.0<0;1,0>:d    {Compacted,I@3}
        mov (8|M0)               r4.0<1>:f     r56.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r3      r4:1    a0.0        0x2200B704           {ExBSO,A@1,$5} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f0.0) goto (8|M0)                          L12024                  L12064                
L11680:
(W)     mul (1|M0)               acc0.0<1>:d   r120.5<0;1,0>:d   r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r3.0<1>:d     r120.5<0;1,0>:d   r2.5<0;1,0>:d    {$5.src}
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r121.1<0;1,0>:d   6:w              
(W)     add (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     r3.0<0;1,0>:d    {Compacted,I@3}
        mov (8|M0)               r4.0<1>:f     r57.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r3      r4:1    a0.0        0x2200B704           {ExBSO,A@1,$7} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(f1.1)  goto (8|M0)                          L12024                  L12064                
L11800:
(W)     mul (1|M0)               acc0.0<1>:d   r120.6<0;1,0>:d   r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r3.0<1>:d     r120.6<0;1,0>:d   r2.5<0;1,0>:d    {$7.src}
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r121.1<0;1,0>:ud  0x7:uw             
(W)     add (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     r3.0<0;1,0>:d    {Compacted,I@3}
        mov (8|M0)               r4.0<1>:f     r58.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r3      r4:1    a0.0        0x2200B704           {ExBSO,A@1,$3} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f1.0) goto (8|M0)                          L12024                  L12064                
L11920:
(W)     mul (1|M0)               acc0.0<1>:d   r120.7<0;1,0>:d   r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r3.0<1>:d     r120.7<0;1,0>:d   r2.5<0;1,0>:d    {$3.src}
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     r3.0<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r4.0<1>:f     r59.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r3      r4:1    a0.0        0x2200B704           {ExBSO,A@1,$4} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
        goto (8|M0)                          L12024                  L12064                
L12024:
        join (8|M0)                          L12064                                
L12040:
        sync.allrd                           ($0,$1,$2,$8,$9,$12,$15)                
(W)     or (1|M0)                r2.0<1>:d     r120.2<0;1,0>:d   8:w               {Compacted,$14.src}
L12064:
        join (8|M0)                          L16256                                
L12080:
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r122.2<0;1,0>:d   1:w              
(f0.1)  goto (8|M0)                          L16256                  L16256                
L12112:
(W)     mov (1|M0)               a0.0<1>:ud    r3.3<0;1,0>:d                    {A@1}
        add (8|M0)               r5.0<1>:d     r12.0<1;1,0>:d    32:w               {Compacted}
        sync.allrd                           ($0,$1,$2,$8,$9,$12,$15)                
(W)     add (1|M0)               r2.1<1>:d     r121.4<0;1,0>:d   8:w               {$14.src}
        sync.allrd                           ($3,$4,$5,$6,$7,$10,$11,$13)                
        send.ugm (8|M0)          r4       r5      null:0  a0.0        0x22100500           {ExBSO,A@2,$14} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r121.5<0;1,0>:d   r2.1<0;1,0>:d    {I@1}
(W)     mov (4|M0)               r121.0<1>:f   r4.0<1;1,0>:f                    {$14.dst}
(W)     mov (4|M0)               r120.4<1>:f   r4.4<1;1,0>:f                   
(f0.0)  goto (8|M0)                          L14168                  L14168                
L12264:
(W)     mul (1|M0)               acc0.0<1>:d   r121.0<0;1,0>:d   r2.10<0;1,0>:uw  {Compacted,F@2}
(W)     add3 (1|M0)              r2.2<1>:d     r121.5<0;0>:d     -r121.4<0;0>:d    -8:w              
(W)     mach (1|M0)              r122.0<1>:d   r121.0<0;1,0>:d   r2.5<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r2.2<0;1,0>:ud    0x1:uw              {I@3}
(W)     add (1|M0)               r2.1<1>:d     r120.2<0;1,0>:d   r122.0<0;1,0>:d  {I@3}
        mov (8|M0)               r4.0<1>:f     r60.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r3      r4:1    a0.0        0x2200B704           {ExBSO,A@1,$15} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f0.1) goto (8|M0)                          L13256                  L13256                
L12392:
(W)     mul (1|M0)               acc0.0<1>:d   r121.1<0;1,0>:d   r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r3.0<1>:d     r121.1<0;1,0>:d   r2.5<0;1,0>:d    {$15.src}
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r2.2<0;1,0>:d     2:w              
(W)     add (1|M0)               r2.1<1>:d     r120.2<0;1,0>:d   r3.0<0;1,0>:d    {I@3}
        mov (8|M0)               r4.0<1>:f     r61.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r3      r4:1    a0.0        0x2200B704           {ExBSO,A@1,$0} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(f1.1)  goto (8|M0)                          L13256                  L13256                
L12520:
(W)     mul (1|M0)               acc0.0<1>:d   r121.2<0;1,0>:d   r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r3.0<1>:d     r121.2<0;1,0>:d   r2.5<0;1,0>:d    {$0.src}
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r2.2<0;1,0>:ud    0x3:uw             
(W)     add (1|M0)               r2.1<1>:d     r120.2<0;1,0>:d   r3.0<0;1,0>:d    {I@3}
        mov (8|M0)               r4.0<1>:f     r62.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r3      r4:1    a0.0        0x2200B704           {ExBSO,A@1,$1} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f1.0) goto (8|M0)                          L13256                  L13256                
L12648:
(W)     mul (1|M0)               acc0.0<1>:d   r121.3<0;1,0>:d   r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r3.0<1>:d     r121.3<0;1,0>:d   r2.5<0;1,0>:d    {$1.src}
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r2.2<0;1,0>:d     4:w              
(W)     add (1|M0)               r2.1<1>:d     r120.2<0;1,0>:d   r3.0<0;1,0>:d    {I@3}
        mov (8|M0)               r4.0<1>:f     r63.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r3      r4:1    a0.0        0x2200B704           {ExBSO,A@1,$2} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(f0.0)  goto (8|M0)                          L13256                  L13256                
L12776:
(W)     mul (1|M0)               acc0.0<1>:d   r120.4<0;1,0>:d   r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r3.0<1>:d     r120.4<0;1,0>:d   r2.5<0;1,0>:d    {$2.src}
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r2.2<0;1,0>:ud    0x5:uw             
(W)     add (1|M0)               r2.1<1>:d     r120.2<0;1,0>:d   r3.0<0;1,0>:d    {I@3}
        mov (8|M0)               r4.0<1>:f     r64.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r3      r4:1    a0.0        0x2200B704           {ExBSO,A@1,$8} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f1.1) goto (8|M0)                          L13256                  L13256                
L12904:
(W)     mul (1|M0)               acc0.0<1>:d   r120.5<0;1,0>:d   r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r3.0<1>:d     r120.5<0;1,0>:d   r2.5<0;1,0>:d    {$8.src}
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r2.2<0;1,0>:d     6:w              
(W)     add (1|M0)               r2.1<1>:d     r120.2<0;1,0>:d   r3.0<0;1,0>:d    {I@3}
        mov (8|M0)               r4.0<1>:f     r65.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r3      r4:1    a0.0        0x2200B704           {ExBSO,A@1,$9} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(f1.0)  goto (8|M0)                          L13256                  L13256                
L13032:
(W)     mul (1|M0)               acc0.0<1>:d   r120.6<0;1,0>:d   r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r3.0<1>:d     r120.6<0;1,0>:d   r2.5<0;1,0>:d    {$9.src}
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r2.2<0;1,0>:ud    0x7:uw             
(W)     add (1|M0)               r2.1<1>:d     r120.2<0;1,0>:d   r3.0<0;1,0>:d    {I@3}
        mov (8|M0)               r4.0<1>:f     r66.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r3      r4:1    a0.0        0x2200B704           {ExBSO,A@1,$12} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f0.0) goto (8|M0)                          L13256                  L13256                
L13160:
(W)     mul (1|M0)               acc0.0<1>:d   r120.7<0;1,0>:d   r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r3.0<1>:d     r120.7<0;1,0>:d   r2.5<0;1,0>:d    {$12.src}
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r2.1<1>:d     r120.2<0;1,0>:d   r3.0<0;1,0>:d    {I@2}
        mov (8|M0)               r4.0<1>:f     r67.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r3      r4:1    a0.0        0x2200B704           {ExBSO,A@1,$13} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
L13256:
        join (8|M0)                          L14168                                
L13272:
(W)     add (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     r122.0<0;1,0>:d  {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
        sync.allrd                           ($0,$1,$2,$8,$9,$12,$13)                
        mov (8|M0)               r4.0<1>:f     r68.0<1;1,0>:f                   {Compacted,$15.src}
(W)     shl (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     2:w               {Compacted,I@2}
(W)     send.ugm (1|M0)          null     r3      r4:1    a0.0        0x2200B704           {ExBSO,A@1,$14} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f0.1) goto (8|M0)                          L14168                  L14168                
L13360:
(W)     mul (1|M0)               acc0.0<1>:d   r121.1<0;1,0>:d   r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r3.0<1>:d     r121.1<0;1,0>:d   r2.5<0;1,0>:d    {$14.src}
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r2.2<0;1,0>:d     2:w              
(W)     add (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     r3.0<0;1,0>:d    {Compacted,I@3}
        mov (8|M0)               r4.0<1>:f     r69.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r3      r4:1    a0.0        0x2200B704           {ExBSO,A@1,$6} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(f1.1)  goto (8|M0)                          L14168                  L14168                
L13480:
(W)     mul (1|M0)               acc0.0<1>:d   r121.2<0;1,0>:d   r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r3.0<1>:d     r121.2<0;1,0>:d   r2.5<0;1,0>:d    {$6.src}
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r2.2<0;1,0>:ud    0x3:uw             
(W)     add (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     r3.0<0;1,0>:d    {Compacted,I@3}
        mov (8|M0)               r4.0<1>:f     r70.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r3      r4:1    a0.0        0x2200B704           {ExBSO,A@1,$10} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f1.0) goto (8|M0)                          L14168                  L14168                
L13600:
(W)     mul (1|M0)               acc0.0<1>:d   r121.3<0;1,0>:d   r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r3.0<1>:d     r121.3<0;1,0>:d   r2.5<0;1,0>:d    {$10.src}
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r2.2<0;1,0>:d     4:w              
(W)     add (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     r3.0<0;1,0>:d    {Compacted,I@3}
        mov (8|M0)               r4.0<1>:f     r71.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r3      r4:1    a0.0        0x2200B704           {ExBSO,A@1,$11} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(f0.1)  goto (8|M0)                          L14168                  L14168                
L13720:
(W)     mul (1|M0)               acc0.0<1>:d   r120.4<0;1,0>:d   r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r3.0<1>:d     r120.4<0;1,0>:d   r2.5<0;1,0>:d    {$11.src}
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r2.2<0;1,0>:ud    0x5:uw             
(W)     add (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     r3.0<0;1,0>:d    {Compacted,I@3}
        mov (8|M0)               r4.0<1>:f     r72.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r3      r4:1    a0.0        0x2200B704           {ExBSO,A@1,$5} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f0.0) goto (8|M0)                          L14168                  L14168                
L13840:
(W)     mul (1|M0)               acc0.0<1>:d   r120.5<0;1,0>:d   r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r3.0<1>:d     r120.5<0;1,0>:d   r2.5<0;1,0>:d    {$5.src}
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r2.2<0;1,0>:d     6:w              
(W)     add (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     r3.0<0;1,0>:d    {Compacted,I@3}
        mov (8|M0)               r4.0<1>:f     r73.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r3      r4:1    a0.0        0x2200B704           {ExBSO,A@1,$7} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(f1.1)  goto (8|M0)                          L14168                  L14168                
L13960:
(W)     mul (1|M0)               acc0.0<1>:d   r120.6<0;1,0>:d   r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r3.0<1>:d     r120.6<0;1,0>:d   r2.5<0;1,0>:d    {$7.src}
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r2.2<0;1,0>:ud    0x7:uw             
(W)     add (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     r3.0<0;1,0>:d    {Compacted,I@3}
        mov (8|M0)               r4.0<1>:f     r74.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r3      r4:1    a0.0        0x2200B704           {ExBSO,A@1,$3} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f1.0) goto (8|M0)                          L14168                  L14168                
L14080:
(W)     mul (1|M0)               acc0.0<1>:d   r120.7<0;1,0>:d   r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r3.0<1>:d     r120.7<0;1,0>:d   r2.5<0;1,0>:d    {$3.src}
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     r3.0<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r4.0<1>:f     r75.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r3      r4:1    a0.0        0x2200B704           {ExBSO,A@1,$4} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
L14168:
        join (8|M0)                          L16256                                
L14184:
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r122.1<0;1,0>:ud  0x17:uw             
(~f0.1) goto (8|M0)                          L16256                  L16256                
L14216:
(W)     mov (1|M0)               a0.0<1>:ud    r3.3<0;1,0>:d                    {A@1}
        add (8|M0)               r5.0<1>:d     r12.0<1;1,0>:d    64:w               {Compacted}
(W)     add (1|M0)               r2.1<1>:d     r121.4<0;1,0>:d   16:w              
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14)                
        send.ugm (8|M0)          r4       r5      null:0  a0.0        0x22100500           {ExBSO,A@2,$15} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r121.5<0;1,0>:d   r2.1<0;1,0>:d    {I@1}
(W)     mov (4|M0)               r121.0<1>:f   r4.0<1;1,0>:f                    {$15.dst}
(W)     mov (4|M0)               r120.4<1>:f   r4.4<1;1,0>:f                   
(f0.0)  goto (8|M0)                          L16256                  L16256                
L14352:
(W)     mul (1|M0)               acc0.0<1>:d   r121.0<0;1,0>:d   r2.10<0;1,0>:uw  {Compacted,F@2}
(W)     add3 (1|M0)              r2.2<1>:d     r121.5<0;0>:d     -r121.4<0;0>:d    -16:w              
(W)     mach (1|M0)              r5.0<1>:d     r121.0<0;1,0>:d   r2.5<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r2.2<0;1,0>:ud    0x1:uw              {I@3}
(W)     add (1|M0)               r2.1<1>:d     r120.2<0;1,0>:d   r5.0<0;1,0>:d    {I@3}
        mov (8|M0)               r4.0<1>:f     r76.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r3      r4:1    a0.0        0x2200B704           {ExBSO,A@1,$0} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f0.0) goto (8|M0)                          L15344                  L15344                
L14480:
(W)     mul (1|M0)               acc0.0<1>:d   r121.1<0;1,0>:d   r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r3.0<1>:d     r121.1<0;1,0>:d   r2.5<0;1,0>:d    {$0.src}
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r2.2<0;1,0>:d     2:w              
(W)     add (1|M0)               r2.1<1>:d     r120.2<0;1,0>:d   r3.0<0;1,0>:d    {I@3}
        mov (8|M0)               r4.0<1>:f     r77.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r3      r4:1    a0.0        0x2200B704           {ExBSO,A@1,$1} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(f1.1)  goto (8|M0)                          L15344                  L15344                
L14608:
(W)     mul (1|M0)               acc0.0<1>:d   r121.2<0;1,0>:d   r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r3.0<1>:d     r121.2<0;1,0>:d   r2.5<0;1,0>:d    {$1.src}
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r2.2<0;1,0>:ud    0x3:uw             
(W)     add (1|M0)               r2.1<1>:d     r120.2<0;1,0>:d   r3.0<0;1,0>:d    {I@3}
        mov (8|M0)               r4.0<1>:f     r78.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r3      r4:1    a0.0        0x2200B704           {ExBSO,A@1,$2} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f1.0) goto (8|M0)                          L15344                  L15344                
L14736:
(W)     mul (1|M0)               acc0.0<1>:d   r121.3<0;1,0>:d   r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r3.0<1>:d     r121.3<0;1,0>:d   r2.5<0;1,0>:d    {$2.src}
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r2.2<0;1,0>:d     4:w              
(W)     add (1|M0)               r2.1<1>:d     r120.2<0;1,0>:d   r3.0<0;1,0>:d    {I@3}
        mov (8|M0)               r4.0<1>:f     r79.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r3      r4:1    a0.0        0x2200B704           {ExBSO,A@1,$8} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(f0.1)  goto (8|M0)                          L15344                  L15344                
L14864:
(W)     mul (1|M0)               acc0.0<1>:d   r120.4<0;1,0>:d   r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r3.0<1>:d     r120.4<0;1,0>:d   r2.5<0;1,0>:d    {$8.src}
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r2.2<0;1,0>:ud    0x5:uw             
(W)     add (1|M0)               r2.1<1>:d     r120.2<0;1,0>:d   r3.0<0;1,0>:d    {I@3}
        mov (8|M0)               r4.0<1>:f     r80.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r3      r4:1    a0.0        0x2200B704           {ExBSO,A@1,$9} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f1.1) goto (8|M0)                          L15344                  L15344                
L14992:
(W)     mul (1|M0)               acc0.0<1>:d   r120.5<0;1,0>:d   r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r3.0<1>:d     r120.5<0;1,0>:d   r2.5<0;1,0>:d    {$9.src}
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r2.2<0;1,0>:d     6:w              
(W)     add (1|M0)               r2.1<1>:d     r120.2<0;1,0>:d   r3.0<0;1,0>:d    {I@3}
        mov (8|M0)               r4.0<1>:f     r81.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r3      r4:1    a0.0        0x2200B704           {ExBSO,A@1,$12} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(f1.0)  goto (8|M0)                          L15344                  L15344                
L15120:
(W)     mul (1|M0)               acc0.0<1>:d   r120.6<0;1,0>:d   r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r3.0<1>:d     r120.6<0;1,0>:d   r2.5<0;1,0>:d    {$12.src}
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r2.2<0;1,0>:ud    0x7:uw             
(W)     add (1|M0)               r2.1<1>:d     r120.2<0;1,0>:d   r3.0<0;1,0>:d    {I@3}
        mov (8|M0)               r4.0<1>:f     r82.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r3      r4:1    a0.0        0x2200B704           {ExBSO,A@1,$13} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f0.1) goto (8|M0)                          L15344                  L15344                
L15248:
(W)     mul (1|M0)               acc0.0<1>:d   r120.7<0;1,0>:d   r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r3.0<1>:d     r120.7<0;1,0>:d   r2.5<0;1,0>:d    {$13.src}
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r2.1<1>:d     r120.2<0;1,0>:d   r3.0<0;1,0>:d    {I@2}
        mov (8|M0)               r4.0<1>:f     r83.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r3      r4:1    a0.0        0x2200B704           {ExBSO,A@1,$14} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
L15344:
        join (8|M0)                          L16256                                
L15360:
(W)     add (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     r5.0<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
        sync.allrd                           ($1,$2,$8,$9,$12,$13,$14)                
        mov (8|M0)               r4.0<1>:f     r84.0<1;1,0>:f                   {Compacted,$0.src}
(W)     shl (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     2:w               {Compacted,I@2}
(W)     send.ugm (1|M0)          null     r3      r4:1    a0.0        0x2200B704           {ExBSO,A@1,$15} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f0.0) goto (8|M0)                          L16256                  L16256                
L15448:
(W)     mul (1|M0)               acc0.0<1>:d   r121.1<0;1,0>:d   r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r3.0<1>:d     r121.1<0;1,0>:d   r2.5<0;1,0>:d    {$15.src}
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r2.2<0;1,0>:d     2:w              
(W)     add (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     r3.0<0;1,0>:d    {Compacted,I@3}
        mov (8|M0)               r4.0<1>:f     r85.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r3      r4:1    a0.0        0x2200B704           {ExBSO,A@1,$0} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(f1.1)  goto (8|M0)                          L16256                  L16256                
L15568:
(W)     mul (1|M0)               acc0.0<1>:d   r121.2<0;1,0>:d   r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r3.0<1>:d     r121.2<0;1,0>:d   r2.5<0;1,0>:d    {$0.src}
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r2.2<0;1,0>:ud    0x3:uw             
(W)     add (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     r3.0<0;1,0>:d    {Compacted,I@3}
        mov (8|M0)               r4.0<1>:f     r86.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r3      r4:1    a0.0        0x2200B704           {ExBSO,A@1,$1} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f1.0) goto (8|M0)                          L16256                  L16256                
L15688:
(W)     mul (1|M0)               acc0.0<1>:d   r121.3<0;1,0>:d   r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r3.0<1>:d     r121.3<0;1,0>:d   r2.5<0;1,0>:d    {$1.src}
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r2.2<0;1,0>:d     4:w              
(W)     add (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     r3.0<0;1,0>:d    {Compacted,I@3}
        mov (8|M0)               r4.0<1>:f     r87.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r3      r4:1    a0.0        0x2200B704           {ExBSO,A@1,$2} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(f0.1)  goto (8|M0)                          L16256                  L16256                
L15808:
(W)     mul (1|M0)               acc0.0<1>:d   r120.4<0;1,0>:d   r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r3.0<1>:d     r120.4<0;1,0>:d   r2.5<0;1,0>:d    {$2.src}
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r2.2<0;1,0>:ud    0x5:uw             
(W)     add (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     r3.0<0;1,0>:d    {Compacted,I@3}
        mov (8|M0)               r4.0<1>:f     r88.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r3      r4:1    a0.0        0x2200B704           {ExBSO,A@1,$8} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f0.0) goto (8|M0)                          L16256                  L16256                
L15928:
(W)     mul (1|M0)               acc0.0<1>:d   r120.5<0;1,0>:d   r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r3.0<1>:d     r120.5<0;1,0>:d   r2.5<0;1,0>:d    {$8.src}
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r2.2<0;1,0>:d     6:w              
(W)     add (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     r3.0<0;1,0>:d    {Compacted,I@3}
        mov (8|M0)               r4.0<1>:f     r89.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r3      r4:1    a0.0        0x2200B704           {ExBSO,A@1,$9} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(f1.1)  goto (8|M0)                          L16256                  L16256                
L16048:
(W)     mul (1|M0)               acc0.0<1>:d   r120.6<0;1,0>:d   r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r3.0<1>:d     r120.6<0;1,0>:d   r2.5<0;1,0>:d    {$9.src}
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r2.2<0;1,0>:ud    0x7:uw             
(W)     add (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     r3.0<0;1,0>:d    {Compacted,I@3}
        mov (8|M0)               r4.0<1>:f     r90.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r3      r4:1    a0.0        0x2200B704           {ExBSO,A@1,$12} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f1.0) goto (8|M0)                          L16256                  L16256                
L16168:
(W)     mul (1|M0)               acc0.0<1>:d   r120.7<0;1,0>:d   r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r3.0<1>:d     r120.7<0;1,0>:d   r2.5<0;1,0>:d    {$12.src}
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     r3.0<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r2.0<1>:f     r91.0<1;1,0>:f                   {Compacted,I@1}
(W)     shl (1|M0)               r3.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted}
(W)     send.ugm (1|M0)          null     r3      r2:1    a0.0        0x2200B704           {ExBSO,A@1,$13} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
L16256:
        join (8|M0)                          L16272                                
L16272:
(W)     mov (8|M0)               r112.0<1>:f   r100.0<1;1,0>:f                  {Compacted}
(W)     send.gtwy (1|M0)         null     r112    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L16296:
(W)     mov (16|M0)              null<1>:ud    0x53F975F8:ud                             
(W)     mov (16|M0)              null<1>:ud    0x300B39CA:ud                             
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
