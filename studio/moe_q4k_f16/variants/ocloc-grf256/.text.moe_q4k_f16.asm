// As ocloc compiles the shipped moe_q4k_f16.cl with 256 GRF per thread, not hand-edited. Dispatch (2, n / 128, experts): 128 rows a work-group, where the shipped asm takes 256.
L0:
(W)     mov (8|M0)               r255.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r255.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r255.2<1>:ud  r255.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r255    null:0  0x0            0x022843FD           {A@1,$0} // wr:1h+0, rd:2; oword aligned block read x4
(W)     mov (8|M0)               r66.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     mov (1|M0)               r67.0<1>:d    r66.7<0;1,0>:d                   {A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     mov (1|M0)               a0.0<1>:ud    r3.2<0;1,0>:d                    {A@1}
(W)     mul (1|M0)               r68.0<1>:d    r66.1<0;1,0>:d    24:w               {Compacted}
(W)     shl (1|M0)               r67.1<1>:d    r67.0<0;1,0>:d    2:w               {Compacted,I@3}
(W)     mov (1|M0)               r2.0<1>:ud    r67.1<0;1,0>:d                   {I@1}
(W)     send.ugm (1|M0)          r4       r2      null:0  a0.0        0x22108500           {ExBSO,A@1,$1} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     mov (1|M0)               r67.2<1>:d    r4.0<0;1,0>:d                    {$1.dst}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r68.0<0;1,0>:ud   r67.2<0;1,0>:ud  {I@1}
(~f0.0) goto (8|M0)                          L15712                  L15712                
L232:
(W)     shr (1|M0)               r67.7<1>:ud   r2.4<0;1,0>:ud    5:w              
(W)     shl (1|M0)               r2.0<1>:d     r66.6<0;1,0>:d    7:w               {Compacted}
(W)     shl (1|M0)               r2.1<1>:d     r66.8<0;1,0>:ub   4:w              
(W)     add3 (1|M0)              r67.5<1>:d    r67.2<0;0>:d      -r68.0<0;0>:d     7:w              
(W)     mov (8|M0)               r69.0<1>:w    0x76543210:v                              
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r67.7<0;1,0>:d    0:w               {I@5}
(W)     add (1|M0)               r67.4<1>:d    r67.2<0;1,0>:d    -r68.0<0;1,0>:d 
(W)     add (1|M0)               r67.3<1>:d    r2.0<0;1,0>:d     r2.1<0;1,0>:d    {I@5}
(W)     shr (1|M0)               r67.6<1>:ud   r67.5<0;1,0>:ud   3:w               {I@5}
(~f1.1) goto (8|M0)                          L1168                  L1168                
L384:
        mov (8|M0)               r108.0<1>:d   0:w                              
        mov (8|M0)               r109.0<1>:d   0:w                              
        mov (8|M0)               r110.0<1>:d   0:w                              
        mov (8|M0)               r111.0<1>:d   0:w                              
        mov (8|M0)               r112.0<1>:d   0:w                              
        mov (8|M0)               r113.0<1>:d   0:w                              
        mov (8|M0)               r114.0<1>:d   0:w                              
        mov (8|M0)               r115.0<1>:d   0:w                              
        mov (8|M0)               r116.0<1>:d   0:w                              
        mov (8|M0)               r117.0<1>:d   0:w                              
        mov (8|M0)               r118.0<1>:d   0:w                              
        mov (8|M0)               r119.0<1>:d   0:w                              
        mov (8|M0)               r120.0<1>:d   0:w                              
        mov (8|M0)               r121.0<1>:d   0:w                              
        mov (8|M0)               r122.0<1>:d   0:w                              
        mov (8|M0)               r123.0<1>:d   0:w                              
        mov (8|M0)               r124.0<1>:d   0:w                              
        mov (8|M0)               r125.0<1>:d   0:w                              
        mov (8|M0)               r126.0<1>:d   0:w                              
        mov (8|M0)               r127.0<1>:d   0:w                              
        mov (8|M0)               r128.0<1>:d   0:w                              
        mov (8|M0)               r129.0<1>:d   0:w                              
        mov (8|M0)               r130.0<1>:d   0:w                              
        mov (8|M0)               r131.0<1>:d   0:w                              
        mov (8|M0)               r132.0<1>:d   0:w                              
        mov (8|M0)               r133.0<1>:d   0:w                              
        mov (8|M0)               r134.0<1>:d   0:w                              
        mov (8|M0)               r135.0<1>:d   0:w                              
        mov (8|M0)               r136.0<1>:d   0:w                              
        mov (8|M0)               r137.0<1>:d   0:w                              
        mov (8|M0)               r138.0<1>:d   0:w                              
        mov (8|M0)               r139.0<1>:d   0:w                              
        mov (8|M0)               r140.0<1>:d   0:w                              
        mov (8|M0)               r141.0<1>:d   0:w                              
        mov (8|M0)               r142.0<1>:d   0:w                              
        mov (8|M0)               r143.0<1>:d   0:w                              
        mov (8|M0)               r144.0<1>:d   0:w                              
        mov (8|M0)               r145.0<1>:d   0:w                              
        mov (8|M0)               r146.0<1>:d   0:w                              
        mov (8|M0)               r147.0<1>:d   0:w                              
        mov (8|M0)               r148.0<1>:d   0:w                              
        mov (8|M0)               r149.0<1>:d   0:w                              
        mov (8|M0)               r150.0<1>:d   0:w                              
        mov (8|M0)               r151.0<1>:d   0:w                              
        mov (8|M0)               r152.0<1>:d   0:w                              
        mov (8|M0)               r153.0<1>:d   0:w                              
        mov (8|M0)               r154.0<1>:d   0:w                              
        mov (8|M0)               r155.0<1>:d   0:w                              
        goto (8|M0)                          L1168                  L9160                
L1168:
        join (8|M0)                          L9160                                
L1184:
(W)     mov (1|M0)               a0.0<1>:ud    r3.4<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r2.0<1>:ud    r67.1<0;1,0>:d                  
(W)     shr (1|M0)               r3.7<1>:ud    r2.4<0;1,0>:ud    1:w              
(W)     shr (1|M0)               r5.1<1>:ud    r2.4<0;1,0>:ud    8:w              
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r67.6<0;1,0>:d    0:w              
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r67.5<0;1,0>:ud   0xF:uw             
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r67.5<0;1,0>:ud   0x17:uw             
(W)     shl (1|M0)               r68.2<1>:d    r2.4<0;1,0>:d     4:w              
(W)     send.ugm (1|M0)          r4       r2      null:0  a0.0        0x22108500           {ExBSO,A@7,$2} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     mul (1|M0)               r68.1<1>:d    r5.1<0;1,0>:d     1152:w               {Compacted,I@5}
(W)     shl (1|M0)               r68.3<1>:d    r2.4<0;1,0>:d     5:w              
(W)     mov (1|M0)               r68.4<1>:d    15:w                              
        mov (8|M0)               r148.0<1>:ud  0x0:ud                             
        mov (8|M0)               r149.0<1>:ud  0x0:ud                             
        mov (8|M0)               r150.0<1>:ud  0x0:ud                             
        mov (8|M0)               r151.0<1>:ud  0x0:ud                             
        mov (8|M0)               r152.0<1>:ud  0x0:ud                             
        mov (8|M0)               r153.0<1>:ud  0x0:ud                             
        mov (8|M0)               r154.0<1>:ud  0x0:ud                             
        mov (8|M0)               r155.0<1>:ud  0x0:ud                             
        mov (8|M0)               r140.0<1>:ud  0x0:ud                             
        mov (8|M0)               r141.0<1>:ud  0x0:ud                             
        mov (8|M0)               r142.0<1>:ud  0x0:ud                             
        mov (8|M0)               r143.0<1>:ud  0x0:ud                             
        mov (8|M0)               r144.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r145.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r146.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r147.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r132.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r133.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r134.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r135.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r136.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r137.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r138.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r139.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r124.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r125.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r126.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r127.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r128.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r129.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r130.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r131.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r116.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r117.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r118.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r119.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r120.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r121.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r122.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r123.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r108.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r109.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r110.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r111.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r112.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r113.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r114.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r115.0<1>:f   0.0:f                               {Compacted}
(W)     mov (1|M0)               r68.5<1>:d    0:w                              
(W)     add (1|M0)               r3.6<1>:d     r4.0<0;1,0>:d     r68.0<0;1,0>:d   {Compacted,$2.dst}
(W)     mul (1|M0)               acc0.0<1>:d   r3.6<0;1,0>:d     r3.14<0;1,0>:uw  {I@1}
(W)     mach (1|M0)              r5.0<1>:d     r3.6<0;1,0>:d     r3.7<0;1,0>:d   
(W)     mul (1|M0)               acc0.0<1>:d   r67.0<0;1,0>:d    r2.10<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r6.0<1>:d     r67.0<0;1,0>:d    r2.5<0;1,0>:d    {Compacted}
(W)     shl (1|M0)               r70.2<1>:d    r5.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     add (1|M0)               r7.0<1>:d     r6.0<0;1,0>:d     r67.3<0;1,0>:d   {Compacted,I@2}
(W)     shr (1|M0)               r8.0<1>:ud    r7.0<0;1,0>:ud    3:w               {I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r8.0<0;1,0>:d     r68.2<0;1,0>:uw  {Compacted,I@1}
(W)     mach (1|M0)              r70.0<1>:d    r8.0<0;1,0>:d     r68.1<0;1,0>:d   {Compacted}
(W)     add (1|M0)               r70.1<1>:d    r2.7<0;1,0>:d     r70.0<0;1,0>:d   {I@1}
L1984:
(W)     shr (1|M0)               r2.1<1>:ud    r68.5<0;1,0>:ud   3:w               {$8.src}
(W)     mov (1|M0)               a0.0<1>:ud    r3.1<0;1,0>:d                    {A@1}
(W)     and (1|M0)               r2.0<1>:d     r68.5<0;1,0>:d    7:w               {Compacted}
        sync.nop                             null                             {Compacted,$6.src}
(W)     mul (1|M0)               r4.0<1>:d     r2.1<0;1,0>:d     1152:w               {Compacted,I@3}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r2.0<0;1,0>:ud    0x4:uw              {I@2}
(W)     shl (1|M0)               r68.6<1>:d    r2.0<0;1,0>:d     3:w               {Compacted}
(W)     shl (1|M0)               r3.6<1>:d     r2.0<0;1,0>:d     7:w               {Compacted}
(W)     add3 (1|M0)              r70.3<1>:d    r2.7<0;0>:d       r70.0<0;0>:d      r4.0<0>:d        {I@4}
(W)     add3 (1|M0)              r6.0<1>:d     r70.1<0;0>:d      r4.0<0;0>:d       16:w               {$7.src}
(W)     add3 (1|M0)              r7.0<1>:d     r70.1<0;0>:d      r4.0<0;0>:d       32:w               {$11.src}
(W)     add3 (1|M0)              r8.0<1>:d     r70.1<0;0>:d      r4.0<0;0>:d       64:w               {$9.src}
(W)     add3 (1|M0)              r9.0<1>:d     r70.1<0;0>:d      r4.0<0;0>:d       96:w               {$10.src}
        sync.nop                             null                             {Compacted,$14.src}
(W)     mov (1|M0)               r5.0<1>:ud    r70.3<0;1,0>:ud                  {I@5}
(W)     send.ugm (1|M0)          r80      r6      null:0  a0.0        0x2210B500           {ExBSO,A@5,$5} // wr:1+0, rd:1; load.ugm.d32x4t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r81      r7      null:0  a0.0        0x2210C500           {ExBSO,A@4,$15} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r82      r8      null:0  a0.0        0x2210C500           {ExBSO,A@3,$0} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r83      r9      null:0  a0.0        0x2210C500           {ExBSO,A@2,$13} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r71      r5      null:0  a0.0        0x2210B500           {ExBSO,A@1,$4} // wr:1+0, rd:1; load.ugm.d32x4t.a32.bss[a0.0]
(W)     add (1|M0)               r68.7<1>:d    r68.6<0;1,0>:d    -32:w              
(W)     and (1|M0)               r69.4<1>:d    r3.6<0;1,0>:d     768:w              
(f1.0)  goto (8|M0)                          L2472                  L2472                
L2304:
        sync.nop                             null                             {Compacted,$15.dst}
        shr (8|M0)               acc0.0<1>:ud  r81.0<1;1,0>:ud   r68.7<0;1,0>:d   {I@3}
        shr (8|M0)               acc2.0<1>:ud  r82.0<1;1,0>:ud   r68.7<0;1,0>:d   {$0.dst}
        shr (8|M0)               acc4.0<1>:ud  r83.0<1;1,0>:ud   r68.7<0;1,0>:d   {$13.dst}
        shr (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud  2:w              
        shr (8|M0)               r5.0<1>:ud    acc2.0<1;1,0>:ud  2:w               {$4.src}
        and (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     48:w               {Compacted,I@2}
        and (8|M0)               r5.0<1>:d     r5.0<1;1,0>:d     48:w               {Compacted,I@2}
        bfn.0xF8 (8|M0)          r156.0<1>:ud  acc4.0<1;0>:ud    r68.4<0;0>:ud     r4.0<1>:ud       {I@2} // s0&s1|s2
        shr (8|M0)               acc0.0<1>:ud  acc4.0<1;1,0>:ud  4:w              
        bfn.0xF8 (8|M0)          r157.0<1>:ud  acc0.0<1;0>:ud    r68.4<0;0>:ud     r5.0<1>:ud       {I@3} // s0&s1|s2
        goto (8|M0)                          L2472                  L2544                
L2472:
        join (8|M0)                          L2544                                
L2488:
        shr (8|M0)               r4.0<1>:ud    r81.0<1;1,0>:ud   r68.6<0;1,0>:d   {$15.dst}
        sync.nop                             null                             {Compacted,$4.src}
        shr (8|M0)               r5.0<1>:ud    r82.0<1;1,0>:ud   r68.6<0;1,0>:d   {$0.dst}
        and (8|M0)               r156.0<1>:d   r4.0<1;1,0>:d     63:w               {Compacted,I@2}
        and (8|M0)               r157.0<1>:d   r5.0<1;1,0>:d     63:w               {Compacted,I@2}
L2544:
        join (8|M0)                          L9160                                
L2560:
(W)     add3 (1|M0)              r2.0<1>:d     r70.3<0;0>:d      r69.4<0;0>:d      128:w              
(W)     add (1|M0)               r70.4<1>:d    r70.3<0;1,0>:d    r68.1<0;1,0>:d  
(W)     mov (1|M0)               a0.0<1>:ud    r3.1<0;1,0>:d                    {A@1}
(W)     add3 (1|M0)              r6.0<1>:d     r70.3<0;0>:d      r68.1<0;0>:d      16:w               {$5.src}
(W)     add3 (1|M0)              r7.0<1>:d     r70.3<0;0>:d      r68.1<0;0>:d      32:w               {$15.src}
(W)     add3 (1|M0)              r8.0<1>:d     r70.3<0;0>:d      r68.1<0;0>:d      64:w               {$0.src}
(W)     add3 (1|M0)              r9.0<1>:d     r70.3<0;0>:d      r68.1<0;0>:d      96:w               {$13.src}
(W)     add (1|M0)               r4.0<1>:ud    r2.0<0;1,0>:ud    0x80:uw              {I@7}
        sync.nop                             null                             {Compacted,$4.src}
(W)     mov (1|M0)               r5.0<1>:ud    r70.4<0;1,0>:ud                  {I@7}
(W)     send.ugm (1|M0)          r158     r2      null:0  a0.0        0x2240E500           {ExBSO,$3} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r167     r6      null:0  a0.0        0x2210B500           {ExBSO,A@6,$7} // wr:1+0, rd:1; load.ugm.d32x4t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r168     r7      null:0  a0.0        0x2210C500           {ExBSO,A@5,$11} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r169     r8      null:0  a0.0        0x2210C500           {ExBSO,A@4,$9} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r170     r9      null:0  a0.0        0x2210C500           {ExBSO,A@3,$10} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r162     r4      null:0  a0.0        0x2240E500           {ExBSO,A@2,$12} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r166     r5      null:0  a0.0        0x2210B500           {ExBSO,A@1,$14} // wr:1+0, rd:1; load.ugm.d32x4t.a32.bss[a0.0]
(f1.0)  goto (8|M0)                          L3000                  L3000                
L2840:
        shr (8|M0)               acc0.0<1>:ud  r168.0<1;1,0>:ud  r68.7<0;1,0>:d   {$11.dst}
        shr (8|M0)               acc2.0<1>:ud  r169.0<1;1,0>:ud  r68.7<0;1,0>:d   {$9.dst}
        shr (8|M0)               acc4.0<1>:ud  r170.0<1;1,0>:ud  r68.7<0;1,0>:d   {$10.dst}
        shr (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud  2:w               {$12.src}
        shr (8|M0)               r5.0<1>:ud    acc2.0<1;1,0>:ud  2:w               {$14.src}
        and (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     48:w               {Compacted,I@2}
        and (8|M0)               r5.0<1>:d     r5.0<1;1,0>:d     48:w               {Compacted,I@2}
        bfn.0xF8 (8|M0)          r171.0<1>:ud  acc4.0<1;0>:ud    r68.4<0;0>:ud     r4.0<1>:ud       {I@2} // s0&s1|s2
        shr (8|M0)               acc0.0<1>:ud  acc4.0<1;1,0>:ud  4:w              
        bfn.0xF8 (8|M0)          r172.0<1>:ud  acc0.0<1;0>:ud    r68.4<0;0>:ud     r5.0<1>:ud       {I@3} // s0&s1|s2
        goto (8|M0)                          L3000                  L3080                
L3000:
        join (8|M0)                          L3080                                
L3016:
        sync.nop                             null                             {Compacted,$12.src}
        shr (8|M0)               r4.0<1>:ud    r168.0<1;1,0>:ud  r68.6<0;1,0>:d   {$11.dst}
        sync.nop                             null                             {Compacted,$14.src}
        shr (8|M0)               r5.0<1>:ud    r169.0<1;1,0>:ud  r68.6<0;1,0>:d   {$9.dst}
        and (8|M0)               r171.0<1>:d   r4.0<1;1,0>:d     63:w               {Compacted,I@2}
        and (8|M0)               r172.0<1>:d   r5.0<1;1,0>:d     63:w               {Compacted,I@2}
L3080:
        join (8|M0)                          L9160                                
L3096:
(W)     add3 (1|M0)              r2.0<1>:d     r70.4<0;0>:d      r69.4<0;0>:d      128:w               {$3.src}
(W)     mov (1|M0)               a0.0<1>:ud    r3.1<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$12.src}
(W)     add (1|M0)               r4.0<1>:ud    r2.0<0;1,0>:ud    0x80:uw              {I@2}
(W)     send.ugm (1|M0)          r173     r2      null:0  a0.0        0x2240E500           {ExBSO,$8} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r177     r4      null:0  a0.0        0x2240E500           {ExBSO,A@1,$6} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(f0.1)  goto (8|M0)                          L9096                  L9096                
L3200:
(W)     shl (1|M0)               r2.0<1>:d     r68.5<0;1,0>:d    2:w               {Compacted,$8.src}
        mov (8|M0)               acc0.0<1>:f   r80.0<1;1,0>:hf                  {$5.dst}
        mov (8|M0)               r7.0<1>:f     r157.0<1;1,0>:ud                 {Compacted,$11.src}
        mov (8|M0)               r4.0<1>:f     r156.0<1;1,0>:ud                 {Compacted,$6.src}
        mov (8|M0)               acc1.0<1>:f   r71.0<1;1,0>:hf                  {$4.dst}
(W)     and (1|M0)               r3.6<1>:d     r2.0<0;1,0>:d     4:w               {Compacted,I@1}
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        mul (8|M0)               r208.0<1>:f   -acc0.0<1;1,0>:f  r7.0<1;1,0>:f    {Compacted,F@3}
        mul (8|M0)               r194.0<1>:f   acc1.0<1;1,0>:f   r4.0<1;1,0>:f    {Compacted,F@3}
        sync.nop                             null                             {Compacted,$3.dst}
        sync.nop                             null                             {Compacted,$9.src}
        shr (8|M0)               r8.0<1>:ud    r158.0<1;1,0>:ud  r3.6<0;1,0>:d    {I@2}
        shr (8|M0)               r9.0<1>:ud    r159.0<1;1,0>:ud  r3.6<0;1,0>:d    {$10.src}
        shr (8|M0)               r10.0<1>:ud   r160.0<1;1,0>:ud  r3.6<0;1,0>:d   
        shr (8|M0)               r12.0<1>:ud   r162.0<1;1,0>:ud  r3.6<0;1,0>:d    {$12.dst}
        shr (8|M0)               r11.0<1>:ud   r161.0<1;1,0>:ud  r3.6<0;1,0>:d   
        and (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     252645135:d               {I@5}
        and (8|M0)               r17.0<1>:d    r9.0<1;1,0>:d     252645135:d               {I@5}
        shr (8|M0)               r13.0<1>:ud   r163.0<1;1,0>:ud  r3.6<0;1,0>:d   
        shr (8|M0)               r14.0<1>:ud   r164.0<1;1,0>:ud  r3.6<0;1,0>:d   
        shr (8|M0)               r15.0<1>:ud   r165.0<1;1,0>:ud  r3.6<0;1,0>:d   
        mov (8|M0)               r7.0<4>:ub    r8.3<4;1,0>:ub                   {A@2}
        mov (8|M0)               r4.0<4>:ub    r8.1<4;1,0>:ub                   {F@1}
        mov (8|M0)               r18.0<4>:ub   r17.1<4;1,0>:ub                  {I@6}
        mov (8|M0)               r6.0<4>:ub    r8.2<4;1,0>:ub                   {$7.src}
        mov (8|M0)               r72.0<2>:hf   r8.0<4;1,0>:ub                  
        mov (8|M0)               r16.0<2>:hf   r7.0<4;1,0>:ub                   {I@4}
        and (8|M0)               r7.0<1>:d     r10.0<1;1,0>:d    252645135:d               {F@1}
        sync.nop                             null                             {Compacted,$14.src}
        mov (8|M0)               r5.0<2>:hf    r4.0<4;1,0>:ub                   {I@4}
        mov (8|M0)               r19.0<2>:hf   r18.0<4;1,0>:ub                  {I@3}
        mov (8|M0)               r4.0<4>:ub    r17.2<4;1,0>:ub                  {F@2}
        mov (8|M0)               r73.0<2>:hf   r6.0<4;1,0>:ub                   {I@3}
        mov (8|M0)               r18.0<4>:ub   r7.3<4;1,0>:ub                   {A@2}
        mov (8|M0)               r73.1<2>:uw   r16.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r72.1<2>:uw   r5.0<2;1,0>:uw                  
        mov (8|M0)               r8.0<4>:ub    r7.1<4;1,0>:ub                  
        mov (8|M0)               r16.0<4>:ub   r7.2<4;1,0>:ub                  
        mov (8|M0)               r75.0<2>:hf   r4.0<4;1,0>:ub                   {I@6}
        mov (8|M0)               r5.0<4>:ub    r17.3<4;1,0>:ub                 
        mov (8|M0)               r76.0<2>:hf   r7.0<4;1,0>:ub                  
        mov (8|M0)               r4.0<2>:hf    r18.0<4;1,0>:ub                  {I@6}
        and (8|M0)               r7.0<1>:d     r12.0<1;1,0>:d    252645135:d               {F@2}
        mov (8|M0)               r9.0<2>:hf    r8.0<4;1,0>:ub                   {I@4}
        mov (8|M0)               r77.0<2>:hf   r16.0<4;1,0>:ub                  {I@3}
        mov (8|M0)               r6.0<2>:hf    r5.0<4;1,0>:ub                   {I@2}
        mov (8|M0)               r77.1<2>:uw   r4.0<2;1,0>:uw                   {A@2}
        and (8|M0)               r5.0<1>:d     r11.0<1;1,0>:d    252645135:d               {F@1}
        mov (8|M0)               r4.0<4>:ub    r7.1<4;1,0>:ub                   {I@3}
        mov (8|M0)               r76.1<2>:uw   r9.0<2;1,0>:uw                  
        mov (8|M0)               r75.1<2>:uw   r6.0<2;1,0>:uw                  
        mov (8|M0)               r84.0<2>:hf   r7.0<4;1,0>:ub                  
        mov (8|M0)               r78.0<2>:hf   r5.0<4;1,0>:ub                   {I@4}
        mov (8|M0)               r6.0<4>:ub    r5.1<4;1,0>:ub                  
        mov (8|M0)               r8.0<4>:ub    r5.2<4;1,0>:ub                  
        mov (8|M0)               r9.0<4>:ub    r5.3<4;1,0>:ub                  
        mov (8|M0)               r11.0<2>:hf   r4.0<4;1,0>:ub                   {I@6}
        and (8|M0)               r5.0<1>:d     r13.0<1;1,0>:d    252645135:d               {F@2}
        mov (8|M0)               r10.0<2>:hf   r6.0<4;1,0>:ub                   {I@4}
        mov (8|M0)               r6.0<4>:ub    r7.2<4;1,0>:ub                   {F@1}
        mov (8|M0)               r16.0<2>:hf   r9.0<4;1,0>:ub                   {I@3}
        mov (8|M0)               r84.1<2>:uw   r11.0<2;1,0>:uw                 
        mov (8|M0)               r9.0<4>:ub    r5.1<4;1,0>:ub                   {A@1}
        mov (8|M0)               r11.0<4>:ub   r5.3<4;1,0>:ub                  
        mov (8|M0)               r78.1<2>:uw   r10.0<2;1,0>:uw                 
        mov (8|M0)               r4.0<4>:ub    r5.2<4;1,0>:ub                  
        mov (8|M0)               r85.0<2>:hf   r6.0<4;1,0>:ub                   {I@6}
        mov (8|M0)               r10.0<4>:ub   r7.3<4;1,0>:ub                  
        mov (8|M0)               r12.0<2>:hf   r9.0<4;1,0>:ub                   {I@5}
        mov (8|M0)               r86.0<2>:hf   r5.0<4;1,0>:ub                  
        mov (8|M0)               r6.0<2>:hf    r11.0<4;1,0>:ub                  {I@4}
        and (8|M0)               r7.0<1>:d     r14.0<1;1,0>:d    252645135:d              
        and (8|M0)               r5.0<1>:d     r15.0<1;1,0>:d    252645135:d               {F@2}
        mov (8|M0)               r87.0<2>:hf   r4.0<4;1,0>:ub                   {I@4}
        mov (8|M0)               r86.1<2>:uw   r12.0<2;1,0>:uw                 
        mov (8|M0)               r87.1<2>:uw   r6.0<2;1,0>:uw                   {A@1}
        mov (8|M0)               r12.0<4>:ub   r7.3<4;1,0>:ub                   {I@4}
        mov (8|M0)               r6.0<4>:ub    r5.1<4;1,0>:ub                   {I@4}
        mov (8|M0)               r79.0<2>:hf   r8.0<4;1,0>:ub                  
        mov (8|M0)               r9.0<4>:ub    r7.2<4;1,0>:ub                  
        mov (8|M0)               r8.0<2>:hf    r10.0<4;1,0>:ub                 
        mov (8|M0)               r4.0<2>:hf    r12.0<4;1,0>:ub                  {I@3}
        mov (8|M0)               r11.0<2>:hf   r6.0<4;1,0>:ub                   {I@2}
        sync.nop                             null                             {Compacted,$8.dst}
        shr (8|M0)               r6.0<1>:ud    r173.0<1;1,0>:ud  r3.6<0;1,0>:d    {F@1}
        mov (8|M0)               r89.0<2>:hf   r9.0<4;1,0>:ub                   {I@2}
        mov (8|M0)               r85.1<2>:uw   r8.0<2;1,0>:uw                  
        mov (8|M0)               r88.0<2>:hf   r7.0<4;1,0>:ub                  
        mov (8|M0)               r8.0<4>:ub    r7.1<4;1,0>:ub                  
        mov (8|M0)               r89.1<2>:uw   r4.0<2;1,0>:uw                   {F@2}
        mov (8|M0)               r7.0<1>:f     r171.0<1;1,0>:ud                 {Compacted,I@2}
        mov (8|M0)               acc0.0<1>:f   r166.0<1;1,0>:hf                 {$14.dst}
        and (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     252645135:d              
        mov (8|M0)               r90.0<2>:hf   r5.0<4;1,0>:ub                  
        mov (8|M0)               r90.1<2>:uw   r11.0<2;1,0>:uw                  {F@1}
        shr (8|M0)               r11.0<1>:ud   r174.0<1;1,0>:ud  r3.6<0;1,0>:d   
        mul (8|M0)               r182.0<1>:f   acc0.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
        mov (8|M0)               r4.0<4>:ub    r6.1<4;1,0>:ub                   {I@3}
        mov (8|M0)               r13.0<1>:f    r172.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               acc0.0<1>:f   r167.0<1;1,0>:hf                 {$7.dst}
        mov (8|M0)               r10.0<2>:hf   r8.0<4;1,0>:ub                  
        mov (8|M0)               r74.0<2>:hf   r17.0<4;1,0>:ub                 
        mov (8|M0)               r8.0<4>:ub    r5.2<4;1,0>:ub                   {F@2}
        mov (8|M0)               r7.0<2>:hf    r4.0<4;1,0>:ub                   {I@2}
        and (8|M0)               r17.0<1>:d    r11.0<1;1,0>:d    252645135:d               {F@2}
        mov (8|M0)               r92.0<2>:hf   r6.0<4;1,0>:ub                  
        mul (8|M0)               r181.0<1>:f   -acc0.0<1;1,0>:f  r13.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r88.1<2>:uw   r10.0<2;1,0>:uw                 
        mov (8|M0)               r91.0<2>:hf   r8.0<4;1,0>:ub                   {I@3}
        mov (8|M0)               r12.0<4>:ub   r6.2<4;1,0>:ub                  
        mov (8|M0)               r92.1<2>:uw   r7.0<2;1,0>:uw                   {A@3}
        mov (8|M0)               r10.0<4>:ub   r5.3<4;1,0>:ub                  
        shr (8|M0)               r8.0<1>:ud    r175.0<1;1,0>:ud  r3.6<0;1,0>:d    {F@1}
        mov (8|M0)               r7.0<4>:ub    r17.3<4;1,0>:ub                  {I@6}
        shr (8|M0)               r5.0<1>:ud    r176.0<1;1,0>:ud  r3.6<0;1,0>:d   
        mov (8|M0)               r13.0<4>:ub   r6.3<4;1,0>:ub                  
        mov (8|M0)               r18.0<4>:ub   r17.1<4;1,0>:ub                 
        mov (8|M0)               r93.0<2>:hf   r12.0<4;1,0>:ub                  {I@7}
        and (8|M0)               r6.0<1>:d     r8.0<1;1,0>:d     252645135:d               {I@5}
        mov (8|M0)               r12.0<2>:hf   r7.0<4;1,0>:ub                   {I@5}
        and (8|M0)               r7.0<1>:d     r5.0<1;1,0>:d     252645135:d               {A@1}
        mov (8|M0)               r79.1<2>:uw   r16.0<2;1,0>:uw                 
        mov (8|M0)               r74.1<2>:uw   r19.0<2;1,0>:uw                 
        mov (8|M0)               r16.0<2>:hf   r13.0<4;1,0>:ub                  {A@2}
        mov (8|M0)               r4.0<4>:ub    r17.2<4;1,0>:ub                 
        mov (8|M0)               r19.0<2>:hf   r18.0<4;1,0>:ub                  {I@2}
        mov (8|M0)               r9.0<2>:hf    r10.0<4;1,0>:ub                 
        mov (8|M0)               r11.0<4>:ub   r6.1<4;1,0>:ub                  
        mov (8|M0)               r18.0<4>:ub   r6.3<4;1,0>:ub                   {F@2}
        mov (8|M0)               r8.0<4>:ub    r7.1<4;1,0>:ub                  
        sync.nop                             null                             {Compacted,$6.dst}
        shr (8|M0)               r10.0<1>:ud   r177.0<1;1,0>:ud  r3.6<0;1,0>:d    {F@1}
        mov (8|M0)               r93.1<2>:uw   r16.0<2;1,0>:uw                 
        mov (8|M0)               r95.0<2>:hf   r4.0<4;1,0>:ub                   {I@6}
        mov (8|M0)               r16.0<4>:ub   r6.2<4;1,0>:ub                  
        mov (8|M0)               r96.0<2>:hf   r6.0<4;1,0>:ub                  
        mov (8|M0)               r13.0<2>:hf   r11.0<4;1,0>:ub                  {I@6}
        mov (8|M0)               r95.1<2>:uw   r12.0<2;1,0>:uw                  {F@3}
        mov (8|M0)               r4.0<2>:hf    r18.0<4;1,0>:ub                  {I@6}
        mov (8|M0)               r91.1<2>:uw   r9.0<2;1,0>:uw                  
        and (8|M0)               r6.0<1>:d     r10.0<1;1,0>:d    252645135:d               {A@3}
        mov (8|M0)               r12.0<2>:hf   r8.0<4;1,0>:ub                   {I@3}
        shr (8|M0)               r9.0<1>:ud    r178.0<1;1,0>:ud  r3.6<0;1,0>:d   
        shr (8|M0)               r14.0<1>:ud   r179.0<1;1,0>:ud  r3.6<0;1,0>:d   
        mov (8|M0)               r97.0<2>:hf   r16.0<4;1,0>:ub                 
        mov (8|M0)               r98.0<2>:hf   r7.0<4;1,0>:ub                  
        mov (8|M0)               r96.1<2>:uw   r13.0<2;1,0>:uw                  {F@5}
        mov (8|M0)               r97.1<2>:uw   r4.0<2;1,0>:uw                   {A@2}
        mov (8|M0)               r11.0<4>:ub   r7.2<4;1,0>:ub                  
        mov (8|M0)               r98.1<2>:uw   r12.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r13.0<4>:ub   r7.3<4;1,0>:ub                  
        mov (8|M0)               r4.0<4>:ub    r6.1<4;1,0>:ub                   {I@7}
        mov (8|M0)               r100.0<2>:hf  r6.0<4;1,0>:ub                  
        mov (8|M0)               r8.0<4>:ub    r6.2<4;1,0>:ub                  
        mov (8|M0)               r12.0<4>:ub   r6.3<4;1,0>:ub                  
        and (8|M0)               r7.0<1>:d     r9.0<1;1,0>:d     252645135:d               {I@7}
        and (8|M0)               r6.0<1>:d     r14.0<1;1,0>:d    252645135:d               {A@1}
        mov (8|M0)               r99.0<2>:hf   r11.0<4;1,0>:ub                  {I@7}
        mov (8|M0)               r5.0<2>:hf    r4.0<4;1,0>:ub                   {I@5}
        mov (8|M0)               r11.0<2>:hf   r12.0<4;1,0>:ub                  {I@3}
        mov (8|M0)               r4.0<4>:ub    r7.2<4;1,0>:ub                   {A@2}
        mov (8|M0)               r12.0<4>:ub   r6.3<4;1,0>:ub                   {A@1}
        mov (8|M0)               r10.0<4>:ub   r7.1<4;1,0>:ub                  
        mov (8|M0)               r16.0<2>:hf   r13.0<4;1,0>:ub                 
        mov (8|M0)               r100.1<2>:uw  r5.0<2;1,0>:uw                  
        mov (8|M0)               r103.0<2>:hf  r4.0<4;1,0>:ub                   {I@4}
        mov (8|M0)               r4.0<2>:hf    r12.0<4;1,0>:ub                  {I@3}
(W)     shl (1|M0)               r12.0<1>:d    r68.5<0;1,0>:d    9:w               {Compacted,F@1}
        mov (8|M0)               r13.0<2>:hf   r10.0<4;1,0>:ub                  {I@3}
        mov (8|M0)               r10.0<4>:ub   r6.2<4;1,0>:ub                   {F@1}
        mov (8|M0)               r5.0<4>:ub    r7.3<4;1,0>:ub                  
        shr (8|M0)               r15.0<1>:ud   r180.0<1;1,0>:ud  r3.6<0;1,0>:d   
(W)     add (1|M0)               r70.5<1>:d    r70.2<0;1,0>:d    r12.0<0;1,0>:d   {I@4}
        mov (8|M0)               r101.0<2>:hf  r8.0<4;1,0>:ub                  
        mov (8|M0)               r105.0<2>:hf  r10.0<4;1,0>:ub                  {I@4}
        mov (8|M0)               r105.1<2>:uw  r4.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r94.0<2>:hf   r17.0<4;1,0>:ub                 
(W)     mov (1|M0)               r2.0<1>:ud    r70.5<0;1,0>:ud                  {I@2}
        mov (8|M0)               r102.0<2>:hf  r7.0<4;1,0>:ub                  
        mov (8|M0)               r8.0<2>:hf    r5.0<4;1,0>:ub                  
        mov (8|M0)               r99.1<2>:uw   r16.0<2;1,0>:uw                 
        mov (8|M0)               r94.1<2>:uw   r19.0<2;1,0>:uw                  {F@3}
(W)     add (1|M0)               r4.0<1>:ud    r2.0<0;1,0>:ud    0x80:uw              {I@3}
        mov (8|M0)               r102.1<2>:uw  r13.0<2;1,0>:uw                  {F@2}
        and (8|M0)               r5.0<1>:d     r15.0<1;1,0>:d    252645135:d               {F@1}
(W)     send.ugm (1|M0)          r13      r2      null:0  a0.0        0x2240E500           {ExBSO,A@1,$1} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        mov (8|M0)               r9.0<4>:ub    r6.1<4;1,0>:ub                  
(W)     send.ugm (1|M0)          r17      r4      null:0  a0.0        0x2240E500           {ExBSO,$2} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        mov (8|M0)               r101.1<2>:uw  r11.0<2;1,0>:uw                 
        mov (8|M0)               r104.0<2>:hf  r6.0<4;1,0>:ub                  
(W)     add3 (1|M0)              r6.0<1>:d     r70.2<0;0>:d      r12.0<0;0>:d      256:w               {F@1}
        mov (8|M0)               r11.0<2>:hf   r9.0<4;1,0>:ub                   {A@2}
        mov (8|M0)               r106.0<2>:hf  r5.0<4;1,0>:ub                  
        mov (8|M0)               r7.0<4>:ub    r5.1<4;1,0>:ub                  
        mov (8|M0)               r9.0<4>:ub    r5.2<4;1,0>:ub                   {F@2}
(W)     send.ugm (1|M0)          r24      r6      null:0  a0.0        0x2240E500           {ExBSO,A@3,$3} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        mov (8|M0)               r104.1<2>:uw  r11.0<2;1,0>:uw                 
        mov (8|M0)               r11.0<4>:ub   r5.3<4;1,0>:ub                  
(W)     add (1|M0)               r5.0<1>:ud    r6.0<0;1,0>:ud    0x80:uw              {F@1}
        mov (8|M0)               r103.1<2>:uw  r8.0<2;1,0>:uw                  
        mov (8|M0)               r8.0<2>:hf    r7.0<4;1,0>:ub                   {A@1}
(W)     mov (8|M0)               r7.0<1>:f     7.826805e-03:f                              
        mov (8|M0)               r10.0<2>:hf   r11.0<4;1,0>:ub                 
(W)     send.ugm (1|M0)          r28      r5      null:0  a0.0        0x2240E500           {ExBSO,$7} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        mov (8|M0)               r107.0<2>:hf  r9.0<4;1,0>:ub                  
        mov (8|M0)               r106.1<2>:uw  r8.0<2;1,0>:uw                   {F@4}
        mov (8|M0)               r32.0<1>:f    r7.0<0;1,0>:f                    {Compacted,F@3}
        mov (8|M0)               r33.0<1>:d    r7.1<0;1,0>:d                   
        mov (8|M0)               r34.0<1>:d    r7.2<0;1,0>:d                   
        mov (8|M0)               r35.0<1>:d    r7.3<0;1,0>:d                   
        mov (8|M0)               r36.0<1>:d    r7.4<0;1,0>:d                   
        mov (8|M0)               r37.0<1>:d    r7.5<0;1,0>:d                   
        mov (8|M0)               r38.0<1>:d    r7.6<0;1,0>:d                   
        mov (8|M0)               r39.0<1>:d    r7.7<0;1,0>:d                   
        mov (8|M0)               r50.0<1>:f    r7.0<0;1,0>:f                    {Compacted}
        mov (8|M0)               r51.0<1>:d    r7.1<0;1,0>:d                   
        mov (8|M0)               r52.0<1>:d    r7.2<0;1,0>:d                   
        mov (8|M0)               r53.0<1>:d    r7.3<0;1,0>:d                   
        mov (8|M0)               r54.0<1>:d    r7.4<0;1,0>:d                   
        mov (8|M0)               r55.0<1>:d    r7.5<0;1,0>:d                   
        mov (8|M0)               r56.0<1>:d    r7.6<0;1,0>:d                   
        mov (8|M0)               r57.0<1>:d    r7.7<0;1,0>:d                   
        mov (8|M0)               r107.1<2>:uw  r10.0<2;1,0>:uw                  {A@3}
        sync.nop                             null                             {Compacted,A@2}
        sync.allwr                           ($1,$2)                
        dpas.8x8 (8|M0)          r58:f         null:f            r72:hf            r13.0:hf         {Atomic}
        dpas.8x8 (8|M0)          r42:f         null:f            r32:hf            r13.0:hf         {$1}
        sync.allwr                           ($1,$3,$7)                
        dpas.8x8 (8|M0)          r34:f         null:f            r92:hf            r13.0:hf         {Atomic}
        dpas.8x8 (8|M0)          r58:f         r58:f             r84:hf            r24.0:hf         {$3}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$3.dst}
        dpas.8x8 (8|M0)          r42:f         r42:f             r50:hf            r24.0:hf         {Atomic}
        dpas.8x8 (8|M0)          r34:f         r34:f             r100:hf           r24.0:hf         {$3}
        mad (8|M0)               acc0.0<1>:f   r108.0<1;0>:f     r194.0<1;0>:f     r58.0<1>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   r109.0<1;0>:f     r194.0<1;0>:f     r59.0<1>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   r110.0<1;0>:f     r194.0<1;0>:f     r60.0<1>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r111.0<1;0>:f     r194.0<1;0>:f     r61.0<1>:f       {Compacted}
        mad (8|M0)               acc4.0<1>:f   r112.0<1;0>:f     r194.0<1;0>:f     r62.0<1>:f       {Compacted}
        mad (8|M0)               acc5.0<1>:f   r113.0<1;0>:f     r194.0<1;0>:f     r63.0<1>:f       {Compacted}
        mad (8|M0)               acc6.0<1>:f   r114.0<1;0>:f     r194.0<1;0>:f     r64.0<1>:f       {Compacted}
        mad (8|M0)               acc7.0<1>:f   r115.0<1;0>:f     r194.0<1;0>:f     r65.0<1>:f       {Compacted}
        mad (8|M0)               r108.0<1>:f   acc0.0<1;0>:f     r208.0<1;0>:f     r42.0<1>:f       {$3.dst}
        mad (8|M0)               r109.0<1>:f   acc1.0<1;0>:f     r208.0<1;0>:f     r43.0<1>:f      
        mad (8|M0)               r110.0<1>:f   acc2.0<1;0>:f     r208.0<1;0>:f     r44.0<1>:f      
        mad (8|M0)               r111.0<1>:f   acc3.0<1;0>:f     r208.0<1;0>:f     r45.0<1>:f      
        mad (8|M0)               r112.0<1>:f   acc4.0<1;0>:f     r208.0<1;0>:f     r46.0<1>:f      
        mad (8|M0)               r113.0<1>:f   acc5.0<1;0>:f     r208.0<1;0>:f     r47.0<1>:f      
        mad (8|M0)               r114.0<1>:f   acc6.0<1;0>:f     r208.0<1;0>:f     r48.0<1>:f      
        mad (8|M0)               r115.0<1>:f   acc7.0<1;0>:f     r208.0<1;0>:f     r49.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   r116.0<1;0>:f     r182.0<1;0>:f     r34.0<1>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   r117.0<1;0>:f     r182.0<1;0>:f     r35.0<1>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   r118.0<1;0>:f     r182.0<1;0>:f     r36.0<1>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r119.0<1;0>:f     r182.0<1;0>:f     r37.0<1>:f       {Compacted}
        mad (8|M0)               acc4.0<1>:f   r120.0<1;0>:f     r182.0<1;0>:f     r38.0<1>:f       {Compacted}
        mad (8|M0)               acc5.0<1>:f   r121.0<1;0>:f     r182.0<1;0>:f     r39.0<1>:f       {Compacted}
        mad (8|M0)               acc6.0<1>:f   r122.0<1;0>:f     r182.0<1;0>:f     r40.0<1>:f       {Compacted}
        mad (8|M0)               acc7.0<1>:f   r123.0<1;0>:f     r182.0<1;0>:f     r41.0<1>:f       {Compacted}
        mad (8|M0)               r116.0<1>:f   acc0.0<1;0>:f     r181.0<1;0>:f     r42.0<1>:f      
        mad (8|M0)               r117.0<1>:f   acc1.0<1;0>:f     r181.0<1;0>:f     r43.0<1>:f      
        mad (8|M0)               r118.0<1>:f   acc2.0<1;0>:f     r181.0<1;0>:f     r44.0<1>:f      
        mad (8|M0)               r119.0<1>:f   acc3.0<1;0>:f     r181.0<1;0>:f     r45.0<1>:f      
        mad (8|M0)               r120.0<1>:f   acc4.0<1;0>:f     r181.0<1;0>:f     r46.0<1>:f      
        mad (8|M0)               r121.0<1>:f   acc5.0<1;0>:f     r181.0<1;0>:f     r47.0<1>:f      
        mad (8|M0)               r122.0<1>:f   acc6.0<1;0>:f     r181.0<1;0>:f     r48.0<1>:f      
        mad (8|M0)               r123.0<1>:f   acc7.0<1;0>:f     r181.0<1;0>:f     r49.0<1>:f      
(~f0.0) goto (8|M0)                          L9096                  L9096                
L7176:
(W)     add (1|M0)               r2.0<1>:d     r70.5<0;1,0>:d    r68.2<0;1,0>:d  
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
(W)     add3 (1|M0)              r13.0<1>:d    r70.5<0;0>:d      r68.2<0;0>:d      256:w              
(W)     mov (8|M0)               r15.0<1>:d    1006648320:d                              
(W)     add (1|M0)               r12.0<1>:ud   r2.0<0;1,0>:ud    0x80:uw              {I@4}
(W)     add (1|M0)               r14.0<1>:ud   r13.0<0;1,0>:ud   0x80:uw              {I@3}
        mov (8|M0)               r24.0<1>:d    r15.0<0;1,0>:d                   {I@3}
(W)     send.ugm (1|M0)          r4       r2      null:0  a0.0        0x2240E500           {ExBSO,$2} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r8       r12     null:0  a0.0        0x2240E500           {ExBSO,A@3,$1} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r16      r13     null:0  a0.0        0x2240E500           {ExBSO,$6} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r20      r14     null:0  a0.0        0x2240E500           {ExBSO,A@2,$8} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        mov (8|M0)               r25.0<1>:d    r15.1<0;1,0>:d                  
        mov (8|M0)               r26.0<1>:d    r15.2<0;1,0>:d                  
        mov (8|M0)               r27.0<1>:d    r15.3<0;1,0>:d                  
        mov (8|M0)               r28.0<1>:d    r15.4<0;1,0>:d                  
        mov (8|M0)               r29.0<1>:d    r15.5<0;1,0>:d                  
        mov (8|M0)               r30.0<1>:d    r15.6<0;1,0>:d                  
        mov (8|M0)               r31.0<1>:d    r15.7<0;1,0>:d                  
        mov (8|M0)               r42.0<1>:d    r15.0<0;1,0>:d                   {F@7}
        mov (8|M0)               r43.0<1>:d    r15.1<0;1,0>:d                   {F@7}
        mov (8|M0)               r44.0<1>:d    r15.2<0;1,0>:d                   {F@6}
        mov (8|M0)               r45.0<1>:d    r15.3<0;1,0>:d                   {F@5}
        mov (8|M0)               r46.0<1>:d    r15.4<0;1,0>:d                   {F@4}
        mov (8|M0)               r47.0<1>:d    r15.5<0;1,0>:d                   {F@3}
        mov (8|M0)               r48.0<1>:d    r15.6<0;1,0>:d                   {F@2}
        mov (8|M0)               r49.0<1>:d    r15.7<0;1,0>:d                   {F@1}
        sync.nop                             null                             {Compacted,A@7}
        sync.allwr                           ($1,$2)                
        dpas.8x8 (8|M0)          r34:f         null:f            r24:hf            r4.0:hf          {Atomic}
        dpas.8x8 (8|M0)          r50:f         null:f            r72:hf            r4.0:hf          {$2}
        sync.nop                             null                             {Compacted,A@1}
        sync.allwr                           ($2,$6,$8)                
        dpas.8x8 (8|M0)          r34:f         r34:f             r42:hf            r16.0:hf         {Atomic}
        dpas.8x8 (8|M0)          r42:f         null:f            r92:hf            r4.0:hf          {$6}
        sync.nop                             null                             {Compacted,$6.dst}
        dpas.8x8 (8|M0)          r50:f         r50:f             r84:hf            r16.0:hf         {Atomic}
        dpas.8x8 (8|M0)          r42:f         r42:f             r100:hf           r16.0:hf         {$6}
        mad (8|M0)               acc0.0<1>:f   r124.0<1;0>:f     r194.0<1;0>:f     r50.0<1>:f       {Compacted,$6.dst}
        mad (8|M0)               acc1.0<1>:f   r125.0<1;0>:f     r194.0<1;0>:f     r51.0<1>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   r126.0<1;0>:f     r194.0<1;0>:f     r52.0<1>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r127.0<1;0>:f     r194.0<1;0>:f     r53.0<1>:f       {Compacted}
        mad (8|M0)               acc4.0<1>:f   r128.0<1;0>:f     r194.0<1;0>:f     r54.0<1>:f       {Compacted}
        mad (8|M0)               acc5.0<1>:f   r129.0<1;0>:f     r194.0<1;0>:f     r55.0<1>:f       {Compacted}
        mad (8|M0)               acc6.0<1>:f   r130.0<1;0>:f     r194.0<1;0>:f     r56.0<1>:f       {Compacted}
        mad (8|M0)               acc7.0<1>:f   r131.0<1;0>:f     r194.0<1;0>:f     r57.0<1>:f       {Compacted}
        mad (8|M0)               r124.0<1>:f   acc0.0<1;0>:f     r208.0<1;0>:f     r34.0<1>:f      
        mad (8|M0)               r125.0<1>:f   acc1.0<1;0>:f     r208.0<1;0>:f     r35.0<1>:f      
        mad (8|M0)               r126.0<1>:f   acc2.0<1;0>:f     r208.0<1;0>:f     r36.0<1>:f      
        mad (8|M0)               r127.0<1>:f   acc3.0<1;0>:f     r208.0<1;0>:f     r37.0<1>:f      
        mad (8|M0)               r128.0<1>:f   acc4.0<1;0>:f     r208.0<1;0>:f     r38.0<1>:f      
        mad (8|M0)               r129.0<1>:f   acc5.0<1;0>:f     r208.0<1;0>:f     r39.0<1>:f      
        mad (8|M0)               r130.0<1>:f   acc6.0<1;0>:f     r208.0<1;0>:f     r40.0<1>:f      
        mad (8|M0)               r131.0<1>:f   acc7.0<1;0>:f     r208.0<1;0>:f     r41.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   r132.0<1;0>:f     r182.0<1;0>:f     r42.0<1>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   r133.0<1;0>:f     r182.0<1;0>:f     r43.0<1>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   r134.0<1;0>:f     r182.0<1;0>:f     r44.0<1>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r135.0<1;0>:f     r182.0<1;0>:f     r45.0<1>:f       {Compacted}
        mad (8|M0)               acc4.0<1>:f   r136.0<1;0>:f     r182.0<1;0>:f     r46.0<1>:f       {Compacted}
        mad (8|M0)               acc5.0<1>:f   r137.0<1;0>:f     r182.0<1;0>:f     r47.0<1>:f       {Compacted}
        mad (8|M0)               acc6.0<1>:f   r138.0<1;0>:f     r182.0<1;0>:f     r48.0<1>:f       {Compacted}
        mad (8|M0)               acc7.0<1>:f   r139.0<1;0>:f     r182.0<1;0>:f     r49.0<1>:f       {Compacted}
        mad (8|M0)               r132.0<1>:f   acc0.0<1;0>:f     r181.0<1;0>:f     r34.0<1>:f      
        mad (8|M0)               r133.0<1>:f   acc1.0<1;0>:f     r181.0<1;0>:f     r35.0<1>:f      
        mad (8|M0)               r134.0<1>:f   acc2.0<1;0>:f     r181.0<1;0>:f     r36.0<1>:f      
        mad (8|M0)               r135.0<1>:f   acc3.0<1;0>:f     r181.0<1;0>:f     r37.0<1>:f      
        mad (8|M0)               r136.0<1>:f   acc4.0<1;0>:f     r181.0<1;0>:f     r38.0<1>:f      
        mad (8|M0)               r137.0<1>:f   acc5.0<1;0>:f     r181.0<1;0>:f     r39.0<1>:f      
        mad (8|M0)               r138.0<1>:f   acc6.0<1;0>:f     r181.0<1;0>:f     r40.0<1>:f      
        mad (8|M0)               r139.0<1>:f   acc7.0<1;0>:f     r181.0<1;0>:f     r41.0<1>:f      
(~f1.1) goto (8|M0)                          L9096                  L9096                
L8144:
(W)     add (1|M0)               r2.0<1>:d     r70.5<0;1,0>:d    r68.3<0;1,0>:d  
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
(W)     add3 (1|M0)              r13.0<1>:d    r70.5<0;0>:d      r68.3<0;0>:d      256:w              
(W)     mov (8|M0)               r15.0<1>:d    1006648320:d                              
(W)     add (1|M0)               r12.0<1>:ud   r2.0<0;1,0>:ud    0x80:uw              {I@4}
(W)     add (1|M0)               r14.0<1>:ud   r13.0<0;1,0>:ud   0x80:uw              {I@3}
        mov (8|M0)               r24.0<1>:d    r15.0<0;1,0>:d                   {I@3}
(W)     send.ugm (1|M0)          r4       r2      null:0  a0.0        0x2240E500           {ExBSO,$1} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r8       r12     null:0  a0.0        0x2240E500           {ExBSO,A@3,$2} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r16      r13     null:0  a0.0        0x2240E500           {ExBSO,$7} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r20      r14     null:0  a0.0        0x2240E500           {ExBSO,A@2,$14} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        mov (8|M0)               r25.0<1>:d    r15.1<0;1,0>:d                  
        mov (8|M0)               r26.0<1>:d    r15.2<0;1,0>:d                  
        mov (8|M0)               r27.0<1>:d    r15.3<0;1,0>:d                  
        mov (8|M0)               r28.0<1>:d    r15.4<0;1,0>:d                  
        mov (8|M0)               r29.0<1>:d    r15.5<0;1,0>:d                  
        mov (8|M0)               r30.0<1>:d    r15.6<0;1,0>:d                  
        mov (8|M0)               r31.0<1>:d    r15.7<0;1,0>:d                  
        mov (8|M0)               r42.0<1>:d    r15.0<0;1,0>:d                  
        mov (8|M0)               r43.0<1>:d    r15.1<0;1,0>:d                  
        mov (8|M0)               r44.0<1>:d    r15.2<0;1,0>:d                  
        mov (8|M0)               r45.0<1>:d    r15.3<0;1,0>:d                  
        mov (8|M0)               r46.0<1>:d    r15.4<0;1,0>:d                  
        mov (8|M0)               r47.0<1>:d    r15.5<0;1,0>:d                   {F@7}
        mov (8|M0)               r48.0<1>:d    r15.6<0;1,0>:d                   {F@7}
        mov (8|M0)               r49.0<1>:d    r15.7<0;1,0>:d                   {F@7}
        sync.nop                             null                             {Compacted,A@1}
        sync.allwr                           ($1,$2)                
        dpas.8x8 (8|M0)          r34:f         null:f            r24:hf            r4.0:hf          {Atomic}
        dpas.8x8 (8|M0)          r50:f         null:f            r72:hf            r4.0:hf          {$1}
        sync.nop                             null                             {Compacted,A@1}
        sync.allwr                           ($1,$7,$14)                
        dpas.8x8 (8|M0)          r34:f         r34:f             r42:hf            r16.0:hf         {Atomic}
        dpas.8x8 (8|M0)          r42:f         null:f            r92:hf            r4.0:hf          {$7}
        sync.nop                             null                             {Compacted,$7.dst}
        dpas.8x8 (8|M0)          r50:f         r50:f             r84:hf            r16.0:hf         {Atomic}
        dpas.8x8 (8|M0)          r42:f         r42:f             r100:hf           r16.0:hf         {$7}
        mad (8|M0)               acc0.0<1>:f   r140.0<1;0>:f     r194.0<1;0>:f     r50.0<1>:f       {Compacted,$7.dst}
        mad (8|M0)               acc1.0<1>:f   r141.0<1;0>:f     r194.0<1;0>:f     r51.0<1>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   r142.0<1;0>:f     r194.0<1;0>:f     r52.0<1>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r143.0<1;0>:f     r194.0<1;0>:f     r53.0<1>:f       {Compacted}
        mad (8|M0)               acc4.0<1>:f   r144.0<1;0>:f     r194.0<1;0>:f     r54.0<1>:f       {Compacted}
        mad (8|M0)               acc5.0<1>:f   r145.0<1;0>:f     r194.0<1;0>:f     r55.0<1>:f       {Compacted}
        mad (8|M0)               acc6.0<1>:f   r146.0<1;0>:f     r194.0<1;0>:f     r56.0<1>:f       {Compacted}
        mad (8|M0)               acc7.0<1>:f   r147.0<1;0>:f     r194.0<1;0>:f     r57.0<1>:f       {Compacted}
        mad (8|M0)               r140.0<1>:f   acc0.0<1;0>:f     r208.0<1;0>:f     r34.0<1>:f      
        mad (8|M0)               r141.0<1>:f   acc1.0<1;0>:f     r208.0<1;0>:f     r35.0<1>:f      
        mad (8|M0)               r142.0<1>:f   acc2.0<1;0>:f     r208.0<1;0>:f     r36.0<1>:f      
        mad (8|M0)               r143.0<1>:f   acc3.0<1;0>:f     r208.0<1;0>:f     r37.0<1>:f      
        mad (8|M0)               r144.0<1>:f   acc4.0<1;0>:f     r208.0<1;0>:f     r38.0<1>:f      
        mad (8|M0)               r145.0<1>:f   acc5.0<1;0>:f     r208.0<1;0>:f     r39.0<1>:f      
        mad (8|M0)               r146.0<1>:f   acc6.0<1;0>:f     r208.0<1;0>:f     r40.0<1>:f      
        mad (8|M0)               r147.0<1>:f   acc7.0<1;0>:f     r208.0<1;0>:f     r41.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   r148.0<1;0>:f     r182.0<1;0>:f     r42.0<1>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   r149.0<1;0>:f     r182.0<1;0>:f     r43.0<1>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   r150.0<1;0>:f     r182.0<1;0>:f     r44.0<1>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r151.0<1;0>:f     r182.0<1;0>:f     r45.0<1>:f       {Compacted}
        mad (8|M0)               acc4.0<1>:f   r152.0<1;0>:f     r182.0<1;0>:f     r46.0<1>:f       {Compacted}
        mad (8|M0)               acc5.0<1>:f   r153.0<1;0>:f     r182.0<1;0>:f     r47.0<1>:f       {Compacted}
        mad (8|M0)               acc6.0<1>:f   r154.0<1;0>:f     r182.0<1;0>:f     r48.0<1>:f       {Compacted}
        mad (8|M0)               acc7.0<1>:f   r155.0<1;0>:f     r182.0<1;0>:f     r49.0<1>:f       {Compacted}
        mad (8|M0)               r148.0<1>:f   acc0.0<1;0>:f     r181.0<1;0>:f     r34.0<1>:f      
        mad (8|M0)               r149.0<1>:f   acc1.0<1;0>:f     r181.0<1;0>:f     r35.0<1>:f      
        mad (8|M0)               r150.0<1>:f   acc2.0<1;0>:f     r181.0<1;0>:f     r36.0<1>:f      
        mad (8|M0)               r151.0<1>:f   acc3.0<1;0>:f     r181.0<1;0>:f     r37.0<1>:f      
        mad (8|M0)               r152.0<1>:f   acc4.0<1;0>:f     r181.0<1;0>:f     r38.0<1>:f      
        mad (8|M0)               r153.0<1>:f   acc5.0<1;0>:f     r181.0<1;0>:f     r39.0<1>:f      
        mad (8|M0)               r154.0<1>:f   acc6.0<1;0>:f     r181.0<1;0>:f     r40.0<1>:f      
        mad (8|M0)               r155.0<1>:f   acc7.0<1;0>:f     r181.0<1;0>:f     r41.0<1>:f      
L9096:
        join (8|M0)                          L9160                                
L9112:
(W)     add (1|M0)               r68.5<1>:d    r68.5<0;1,0>:d    1:w              
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r68.5<0;1,0>:ud   r67.7<0;1,0>:ud  {I@1}
(f1.0)  goto.b (8|M0)                        L9160                  L1984                
L9160:
        join (8|M0)                          L15712                                
L9176:
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r67.6<0;1,0>:d    0:w              
(f0.1)  goto (8|M0)                          L15712                  L15712                
L9208:
(W)     mul (1|M0)               acc0.0<1>:d   r67.0<0;1,0>:d    r2.12<0;1,0>:uw  {Compacted,A@7}
(W)     mov (1|M0)               a0.0<1>:ud    r3.3<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r67.2<0;1,0>:d    r68.0<0;1,0>:d  
        sync.nop                             null                             {Compacted,$8.src}
(W)     mach (1|M0)              r2.0<1>:d     r67.0<0;1,0>:d    r2.6<0;1,0>:d    {Compacted,$3.src}
        add3 (8|M0)              acc0.0<1>:d   r2.0<0;0>:d       r69.0<1;0>:uw     r68.0<0>:d       {I@1}
        shl (8|M0)               r183.0<1>:d   acc0.0<1;1,0>:d   2:w              
        sync.allrd                           ($4,$14)                
        send.ugm (8|M0)          r5       r183    null:0  a0.0        0x22100500           {ExBSO,A@1,$2} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$2.dst}
(W)     mov (4|M0)               r71.4<1>:d    r5.0<1;1,0>:d                    {$4.dst}
(W)     mov (4|M0)               r80.4<1>:f    r5.4<1;1,0>:f                    {$5.dst}
(f0.0)  goto (8|M0)                          L11384                  L11384                
L9384:
(W)     mul (1|M0)               acc0.0<1>:d   r71.4<0;1,0>:d    r2.10<0;1,0>:uw  {I@2}
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r67.4<0;1,0>:ud   0x1:uw             
(W)     mach (1|M0)              r184.0<1>:d   r71.4<0;1,0>:d    r2.5<0;1,0>:d   
        mov (8|M0)               r5.0<1>:f     r108.0<1;1,0>:f                  {Compacted}
(W)     add (1|M0)               r2.0<1>:d     r67.3<0;1,0>:d    r184.0<0;1,0>:d  {Compacted,I@1}
        sync.allrd                           ($6,$12)                
(W)     shl (1|M0)               r4.0<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r4      r5:1    a0.0        0x2200B704           {ExBSO,A@1,$1} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f1.0) goto (8|M0)                          L10384                  L10384                
L9520:
(W)     mul (1|M0)               acc0.0<1>:d   r71.5<0;1,0>:d    r2.10<0;1,0>:uw 
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r67.4<0;1,0>:d    2:w              
(W)     mach (1|M0)              r2.0<1>:d     r71.5<0;1,0>:d    r2.5<0;1,0>:d   
        mov (8|M0)               r5.0<1>:f     r109.0<1;1,0>:f                  {Compacted,$1.src}
(W)     add (1|M0)               r3.6<1>:d     r67.3<0;1,0>:d    r2.0<0;1,0>:d    {I@1}
(W)     shl (1|M0)               r4.0<1>:d     r3.6<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r4      r5:1    a0.0        0x2200B704           {ExBSO,A@1,$2} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(f1.1)  goto (8|M0)                          L10384                  L10384                
L9648:
(W)     mul (1|M0)               acc0.0<1>:d   r71.6<0;1,0>:d    r2.10<0;1,0>:uw 
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r67.4<0;1,0>:ud   0x3:uw             
(W)     mach (1|M0)              r2.0<1>:d     r71.6<0;1,0>:d    r2.5<0;1,0>:d   
        mov (8|M0)               r5.0<1>:f     r110.0<1;1,0>:f                  {Compacted,$2.src}
(W)     add (1|M0)               r3.6<1>:d     r67.3<0;1,0>:d    r2.0<0;1,0>:d    {I@1}
(W)     shl (1|M0)               r4.0<1>:d     r3.6<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r4      r5:1    a0.0        0x2200B704           {ExBSO,A@1,$4} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f0.1) goto (8|M0)                          L10384                  L10384                
L9776:
(W)     mul (1|M0)               acc0.0<1>:d   r71.7<0;1,0>:d    r2.10<0;1,0>:uw 
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r67.4<0;1,0>:d    4:w              
(W)     mach (1|M0)              r2.0<1>:d     r71.7<0;1,0>:d    r2.5<0;1,0>:d   
        mov (8|M0)               r5.0<1>:f     r111.0<1;1,0>:f                  {Compacted,$4.src}
(W)     add (1|M0)               r3.6<1>:d     r67.3<0;1,0>:d    r2.0<0;1,0>:d    {I@1}
(W)     shl (1|M0)               r4.0<1>:d     r3.6<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r4      r5:1    a0.0        0x2200B704           {ExBSO,A@1,$5} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(f0.0)  goto (8|M0)                          L10384                  L10384                
L9904:
(W)     mul (1|M0)               acc0.0<1>:d   r80.4<0;1,0>:d    r2.10<0;1,0>:uw 
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r67.4<0;1,0>:ud   0x5:uw             
(W)     mach (1|M0)              r2.0<1>:d     r80.4<0;1,0>:d    r2.5<0;1,0>:d   
        mov (8|M0)               r5.0<1>:f     r112.0<1;1,0>:f                  {Compacted,$5.src}
(W)     add (1|M0)               r3.6<1>:d     r67.3<0;1,0>:d    r2.0<0;1,0>:d    {I@1}
(W)     shl (1|M0)               r4.0<1>:d     r3.6<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r4      r5:1    a0.0        0x2200B704           {ExBSO,A@1,$15} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f1.1) goto (8|M0)                          L10384                  L10384                
L10032:
(W)     mul (1|M0)               acc0.0<1>:d   r80.5<0;1,0>:d    r2.10<0;1,0>:uw 
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r67.4<0;1,0>:d    6:w              
(W)     mach (1|M0)              r2.0<1>:d     r80.5<0;1,0>:d    r2.5<0;1,0>:d   
        mov (8|M0)               r5.0<1>:f     r113.0<1;1,0>:f                  {Compacted,$15.src}
(W)     add (1|M0)               r3.6<1>:d     r67.3<0;1,0>:d    r2.0<0;1,0>:d    {I@1}
(W)     shl (1|M0)               r4.0<1>:d     r3.6<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r4      r5:1    a0.0        0x2200B704           {ExBSO,A@1,$0} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(f0.1)  goto (8|M0)                          L10384                  L10384                
L10160:
(W)     mul (1|M0)               acc0.0<1>:d   r80.6<0;1,0>:d    r2.10<0;1,0>:uw 
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r67.4<0;1,0>:ud   0x7:uw             
(W)     mach (1|M0)              r2.0<1>:d     r80.6<0;1,0>:d    r2.5<0;1,0>:d   
        mov (8|M0)               r5.0<1>:f     r114.0<1;1,0>:f                  {Compacted,$0.src}
(W)     add (1|M0)               r3.6<1>:d     r67.3<0;1,0>:d    r2.0<0;1,0>:d    {I@1}
(W)     shl (1|M0)               r4.0<1>:d     r3.6<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r4      r5:1    a0.0        0x2200B704           {ExBSO,A@1,$13} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f0.0) goto (8|M0)                          L10384                  L10384                
L10288:
(W)     mul (1|M0)               acc0.0<1>:d   r80.7<0;1,0>:d    r2.10<0;1,0>:uw 
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
        mov (8|M0)               r5.0<1>:f     r115.0<1;1,0>:f                  {Compacted,$13.src}
(W)     mach (1|M0)              r2.0<1>:d     r80.7<0;1,0>:d    r2.5<0;1,0>:d   
(W)     add (1|M0)               r3.6<1>:d     r67.3<0;1,0>:d    r2.0<0;1,0>:d    {I@1}
(W)     shl (1|M0)               r4.0<1>:d     r3.6<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r4      r5:1    a0.0        0x2200B704           {ExBSO,A@1,$11} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
L10384:
        join (8|M0)                          L11384                                
L10400:
(W)     or (1|M0)                r69.5<1>:d    r67.3<0;1,0>:d    8:w              
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
        sync.allrd                           ($0,$2,$4,$5,$11,$13,$15)                
        mov (8|M0)               r5.0<1>:f     r116.0<1;1,0>:f                  {Compacted,$1.src}
(W)     add (1|M0)               r2.0<1>:d     r69.5<0;1,0>:d    r184.0<0;1,0>:d  {Compacted,I@2}
(W)     shl (1|M0)               r4.0<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r4      r5:1    a0.0        0x2200B704           {ExBSO,A@1,$9} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f1.0) goto (8|M0)                          L11384                  L11416                
L10504:
(W)     mul (1|M0)               acc0.0<1>:d   r71.5<0;1,0>:d    r2.10<0;1,0>:uw 
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r67.4<0;1,0>:d    2:w              
(W)     mach (1|M0)              r2.0<1>:d     r71.5<0;1,0>:d    r2.5<0;1,0>:d   
        mov (8|M0)               r5.0<1>:f     r117.0<1;1,0>:f                  {Compacted,$9.src}
(W)     add (1|M0)               r3.6<1>:d     r69.5<0;1,0>:d    r2.0<0;1,0>:d    {I@1}
(W)     shl (1|M0)               r4.0<1>:d     r3.6<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r4      r5:1    a0.0        0x2200B704           {ExBSO,A@1,$10} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(f1.1)  goto (8|M0)                          L11384                  L11416                
L10632:
(W)     mul (1|M0)               acc0.0<1>:d   r71.6<0;1,0>:d    r2.10<0;1,0>:uw 
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r67.4<0;1,0>:ud   0x3:uw             
(W)     mach (1|M0)              r2.0<1>:d     r71.6<0;1,0>:d    r2.5<0;1,0>:d   
        mov (8|M0)               r5.0<1>:f     r118.0<1;1,0>:f                  {Compacted,$10.src}
(W)     add (1|M0)               r3.6<1>:d     r69.5<0;1,0>:d    r2.0<0;1,0>:d    {I@1}
(W)     shl (1|M0)               r4.0<1>:d     r3.6<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r4      r5:1    a0.0        0x2200B704           {ExBSO,A@1,$12} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f1.0) goto (8|M0)                          L11384                  L11416                
L10760:
(W)     mul (1|M0)               acc0.0<1>:d   r71.7<0;1,0>:d    r2.10<0;1,0>:uw 
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r67.4<0;1,0>:d    4:w              
(W)     mach (1|M0)              r2.0<1>:d     r71.7<0;1,0>:d    r2.5<0;1,0>:d   
        mov (8|M0)               r5.0<1>:f     r119.0<1;1,0>:f                  {Compacted,$12.src}
(W)     add (1|M0)               r3.6<1>:d     r69.5<0;1,0>:d    r2.0<0;1,0>:d    {I@1}
(W)     shl (1|M0)               r4.0<1>:d     r3.6<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r4      r5:1    a0.0        0x2200B704           {ExBSO,A@1,$3} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(f0.1)  goto (8|M0)                          L11384                  L11416                
L10888:
(W)     mul (1|M0)               acc0.0<1>:d   r80.4<0;1,0>:d    r2.10<0;1,0>:uw 
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r67.4<0;1,0>:ud   0x5:uw             
(W)     mach (1|M0)              r2.0<1>:d     r80.4<0;1,0>:d    r2.5<0;1,0>:d   
        mov (8|M0)               r5.0<1>:f     r120.0<1;1,0>:f                  {Compacted,$3.src}
(W)     add (1|M0)               r3.6<1>:d     r69.5<0;1,0>:d    r2.0<0;1,0>:d    {I@1}
(W)     shl (1|M0)               r4.0<1>:d     r3.6<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r4      r5:1    a0.0        0x2200B704           {ExBSO,A@1,$8} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f0.0) goto (8|M0)                          L11384                  L11416                
L11016:
(W)     mul (1|M0)               acc0.0<1>:d   r80.5<0;1,0>:d    r2.10<0;1,0>:uw 
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r67.4<0;1,0>:d    6:w              
(W)     mach (1|M0)              r2.0<1>:d     r80.5<0;1,0>:d    r2.5<0;1,0>:d   
        mov (8|M0)               r5.0<1>:f     r121.0<1;1,0>:f                  {Compacted,$8.src}
(W)     add (1|M0)               r3.6<1>:d     r69.5<0;1,0>:d    r2.0<0;1,0>:d    {I@1}
(W)     shl (1|M0)               r4.0<1>:d     r3.6<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r4      r5:1    a0.0        0x2200B704           {ExBSO,A@1,$6} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(f1.1)  goto (8|M0)                          L11384                  L11416                
L11144:
(W)     mul (1|M0)               acc0.0<1>:d   r80.6<0;1,0>:d    r2.10<0;1,0>:uw 
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r67.4<0;1,0>:ud   0x7:uw             
(W)     mach (1|M0)              r2.0<1>:d     r80.6<0;1,0>:d    r2.5<0;1,0>:d   
        mov (8|M0)               r5.0<1>:f     r122.0<1;1,0>:f                  {Compacted,$6.src}
(W)     add (1|M0)               r3.6<1>:d     r69.5<0;1,0>:d    r2.0<0;1,0>:d    {I@1}
(W)     shl (1|M0)               r4.0<1>:d     r3.6<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r4      r5:1    a0.0        0x2200B704           {ExBSO,A@1,$14} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f1.0) goto (8|M0)                          L11384                  L11416                
L11272:
(W)     mul (1|M0)               acc0.0<1>:d   r80.7<0;1,0>:d    r2.10<0;1,0>:uw 
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
        mov (8|M0)               r5.0<1>:f     r123.0<1;1,0>:f                  {Compacted,$14.src}
(W)     mach (1|M0)              r2.0<1>:d     r80.7<0;1,0>:d    r2.5<0;1,0>:d   
(W)     add (1|M0)               r3.6<1>:d     r69.5<0;1,0>:d    r2.0<0;1,0>:d    {I@1}
(W)     shl (1|M0)               r4.0<1>:d     r3.6<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r4      r5:1    a0.0        0x2200B704           {ExBSO,A@1,$7} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
        goto (8|M0)                          L11384                  L11416                
L11384:
        join (8|M0)                          L11416                                
L11400:
(W)     or (1|M0)                r69.5<1>:d    r67.3<0;1,0>:d    8:w              
L11416:
        join (8|M0)                          L15712                                
L11432:
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r67.6<0;1,0>:d    1:w              
(f0.1)  goto (8|M0)                          L15712                  L15712                
L11464:
(W)     mov (1|M0)               a0.0<1>:ud    r3.3<0;1,0>:d                    {A@1}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$13,$14,$15)                
        add (8|M0)               r4.0<1>:d     r183.0<1;1,0>:d   32:w               {Compacted,$12.src}
(W)     add (1|M0)               r2.0<1>:d     r68.0<0;1,0>:d    8:w               {Compacted}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r67.2<0;1,0>:d    r2.0<0;1,0>:d    {I@1}
        send.ugm (8|M0)          r5       r4      null:0  a0.0        0x22100500           {ExBSO,$1} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$1.dst}
(W)     mov (4|M0)               r166.4<1>:d   r5.0<1;1,0>:d                    {$14.dst}
(W)     mov (4|M0)               r167.4<1>:f   r5.4<1;1,0>:f                    {$7.dst}
(f0.0)  goto (8|M0)                          L13568                  L13568                
L11600:
(W)     mul (1|M0)               acc0.0<1>:d   r166.4<0;1,0>:d   r2.10<0;1,0>:uw  {I@2}
(W)     add3 (1|M0)              r69.6<1>:d    r67.2<0;0>:d      -r68.0<0;0>:d     -8:w              
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     mach (1|M0)              r185.0<1>:d   r166.4<0;1,0>:d   r2.5<0;1,0>:d   
        mov (8|M0)               r5.0<1>:f     r124.0<1;1,0>:f                  {Compacted}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r69.6<0;1,0>:ud   0x1:uw              {I@3}
(W)     add (1|M0)               r2.0<1>:d     r67.3<0;1,0>:d    r185.0<0;1,0>:d  {Compacted,I@2}
(W)     shl (1|M0)               r4.0<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r4      r5:1    a0.0        0x2200B704           {ExBSO,A@1,$2} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f0.1) goto (8|M0)                          L12600                  L12600                
L11736:
(W)     mul (1|M0)               acc0.0<1>:d   r166.5<0;1,0>:d   r2.10<0;1,0>:uw 
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r69.6<0;1,0>:d    2:w              
(W)     mach (1|M0)              r2.0<1>:d     r166.5<0;1,0>:d   r2.5<0;1,0>:d   
        mov (8|M0)               r5.0<1>:f     r125.0<1;1,0>:f                  {Compacted,$2.src}
(W)     add (1|M0)               r3.6<1>:d     r67.3<0;1,0>:d    r2.0<0;1,0>:d    {I@1}
(W)     shl (1|M0)               r4.0<1>:d     r3.6<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r4      r5:1    a0.0        0x2200B704           {ExBSO,A@1,$4} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(f1.1)  goto (8|M0)                          L12600                  L12600                
L11864:
(W)     mul (1|M0)               acc0.0<1>:d   r166.6<0;1,0>:d   r2.10<0;1,0>:uw 
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r69.6<0;1,0>:ud   0x3:uw             
(W)     mach (1|M0)              r2.0<1>:d     r166.6<0;1,0>:d   r2.5<0;1,0>:d   
        mov (8|M0)               r5.0<1>:f     r126.0<1;1,0>:f                  {Compacted,$4.src}
(W)     add (1|M0)               r3.6<1>:d     r67.3<0;1,0>:d    r2.0<0;1,0>:d    {I@1}
(W)     shl (1|M0)               r4.0<1>:d     r3.6<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r4      r5:1    a0.0        0x2200B704           {ExBSO,A@1,$5} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f1.0) goto (8|M0)                          L12600                  L12600                
L11992:
(W)     mul (1|M0)               acc0.0<1>:d   r166.7<0;1,0>:d   r2.10<0;1,0>:uw 
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r69.6<0;1,0>:d    4:w              
(W)     mach (1|M0)              r2.0<1>:d     r166.7<0;1,0>:d   r2.5<0;1,0>:d   
        mov (8|M0)               r5.0<1>:f     r127.0<1;1,0>:f                  {Compacted,$5.src}
(W)     add (1|M0)               r3.6<1>:d     r67.3<0;1,0>:d    r2.0<0;1,0>:d    {I@1}
(W)     shl (1|M0)               r4.0<1>:d     r3.6<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r4      r5:1    a0.0        0x2200B704           {ExBSO,A@1,$14} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(f0.0)  goto (8|M0)                          L12600                  L12600                
L12120:
(W)     mul (1|M0)               acc0.0<1>:d   r167.4<0;1,0>:d   r2.10<0;1,0>:uw 
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r69.6<0;1,0>:ud   0x5:uw             
(W)     mach (1|M0)              r2.0<1>:d     r167.4<0;1,0>:d   r2.5<0;1,0>:d   
        mov (8|M0)               r5.0<1>:f     r128.0<1;1,0>:f                  {Compacted,$14.src}
(W)     add (1|M0)               r3.6<1>:d     r67.3<0;1,0>:d    r2.0<0;1,0>:d    {I@1}
(W)     shl (1|M0)               r4.0<1>:d     r3.6<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r4      r5:1    a0.0        0x2200B704           {ExBSO,A@1,$1} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f1.1) goto (8|M0)                          L12600                  L12600                
L12248:
(W)     mul (1|M0)               acc0.0<1>:d   r167.5<0;1,0>:d   r2.10<0;1,0>:uw 
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r69.6<0;1,0>:d    6:w              
(W)     mach (1|M0)              r2.0<1>:d     r167.5<0;1,0>:d   r2.5<0;1,0>:d   
        mov (8|M0)               r5.0<1>:f     r129.0<1;1,0>:f                  {Compacted,$1.src}
(W)     add (1|M0)               r3.6<1>:d     r67.3<0;1,0>:d    r2.0<0;1,0>:d    {I@1}
(W)     shl (1|M0)               r4.0<1>:d     r3.6<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r4      r5:1    a0.0        0x2200B704           {ExBSO,A@1,$7} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(f1.0)  goto (8|M0)                          L12600                  L12600                
L12376:
(W)     mul (1|M0)               acc0.0<1>:d   r167.6<0;1,0>:d   r2.10<0;1,0>:uw 
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r69.6<0;1,0>:ud   0x7:uw             
(W)     mach (1|M0)              r2.0<1>:d     r167.6<0;1,0>:d   r2.5<0;1,0>:d   
        mov (8|M0)               r5.0<1>:f     r130.0<1;1,0>:f                  {Compacted,$7.src}
(W)     add (1|M0)               r3.6<1>:d     r67.3<0;1,0>:d    r2.0<0;1,0>:d    {I@1}
(W)     shl (1|M0)               r4.0<1>:d     r3.6<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r4      r5:1    a0.0        0x2200B704           {ExBSO,A@1,$15} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f0.0) goto (8|M0)                          L12600                  L12600                
L12504:
(W)     mul (1|M0)               acc0.0<1>:d   r167.7<0;1,0>:d   r2.10<0;1,0>:uw 
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
        mov (8|M0)               r5.0<1>:f     r131.0<1;1,0>:f                  {Compacted,$15.src}
(W)     mach (1|M0)              r2.0<1>:d     r167.7<0;1,0>:d   r2.5<0;1,0>:d   
(W)     add (1|M0)               r3.6<1>:d     r67.3<0;1,0>:d    r2.0<0;1,0>:d    {I@1}
(W)     shl (1|M0)               r4.0<1>:d     r3.6<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r4      r5:1    a0.0        0x2200B704           {ExBSO,A@1,$0} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
L12600:
        join (8|M0)                          L13568                                
L12616:
(W)     add (1|M0)               r2.0<1>:d     r69.5<0;1,0>:d    r185.0<0;1,0>:d  {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
        sync.allrd                           ($0,$1,$4,$5,$7,$14,$15)                
        mov (8|M0)               r5.0<1>:f     r132.0<1;1,0>:f                  {Compacted,$2.src}
(W)     shl (1|M0)               r4.0<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     send.ugm (1|M0)          null     r4      r5:1    a0.0        0x2200B704           {ExBSO,A@1,$13} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f0.1) goto (8|M0)                          L13568                  L13568                
L12704:
(W)     mul (1|M0)               acc0.0<1>:d   r166.5<0;1,0>:d   r2.10<0;1,0>:uw 
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r69.6<0;1,0>:d    2:w              
(W)     mach (1|M0)              r2.0<1>:d     r166.5<0;1,0>:d   r2.5<0;1,0>:d   
        mov (8|M0)               r5.0<1>:f     r133.0<1;1,0>:f                  {Compacted,$13.src}
(W)     add (1|M0)               r3.6<1>:d     r69.5<0;1,0>:d    r2.0<0;1,0>:d    {I@1}
(W)     shl (1|M0)               r4.0<1>:d     r3.6<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r4      r5:1    a0.0        0x2200B704           {ExBSO,A@1,$11} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(f1.1)  goto (8|M0)                          L13568                  L13568                
L12832:
(W)     mul (1|M0)               acc0.0<1>:d   r166.6<0;1,0>:d   r2.10<0;1,0>:uw 
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r69.6<0;1,0>:ud   0x3:uw             
(W)     mach (1|M0)              r2.0<1>:d     r166.6<0;1,0>:d   r2.5<0;1,0>:d   
        mov (8|M0)               r5.0<1>:f     r134.0<1;1,0>:f                  {Compacted,$11.src}
(W)     add (1|M0)               r3.6<1>:d     r69.5<0;1,0>:d    r2.0<0;1,0>:d    {I@1}
(W)     shl (1|M0)               r4.0<1>:d     r3.6<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r4      r5:1    a0.0        0x2200B704           {ExBSO,A@1,$9} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f1.0) goto (8|M0)                          L13568                  L13568                
L12960:
(W)     mul (1|M0)               acc0.0<1>:d   r166.7<0;1,0>:d   r2.10<0;1,0>:uw 
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r69.6<0;1,0>:d    4:w              
(W)     mach (1|M0)              r2.0<1>:d     r166.7<0;1,0>:d   r2.5<0;1,0>:d   
        mov (8|M0)               r5.0<1>:f     r135.0<1;1,0>:f                  {Compacted,$9.src}
(W)     add (1|M0)               r3.6<1>:d     r69.5<0;1,0>:d    r2.0<0;1,0>:d    {I@1}
(W)     shl (1|M0)               r4.0<1>:d     r3.6<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r4      r5:1    a0.0        0x2200B704           {ExBSO,A@1,$10} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(f0.1)  goto (8|M0)                          L13568                  L13568                
L13088:
(W)     mul (1|M0)               acc0.0<1>:d   r167.4<0;1,0>:d   r2.10<0;1,0>:uw 
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r69.6<0;1,0>:ud   0x5:uw             
(W)     mach (1|M0)              r2.0<1>:d     r167.4<0;1,0>:d   r2.5<0;1,0>:d   
        mov (8|M0)               r5.0<1>:f     r136.0<1;1,0>:f                  {Compacted,$10.src}
(W)     add (1|M0)               r3.6<1>:d     r69.5<0;1,0>:d    r2.0<0;1,0>:d    {I@1}
(W)     shl (1|M0)               r4.0<1>:d     r3.6<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r4      r5:1    a0.0        0x2200B704           {ExBSO,A@1,$12} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f0.0) goto (8|M0)                          L13568                  L13568                
L13216:
(W)     mul (1|M0)               acc0.0<1>:d   r167.5<0;1,0>:d   r2.10<0;1,0>:uw 
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r69.6<0;1,0>:d    6:w              
(W)     mach (1|M0)              r2.0<1>:d     r167.5<0;1,0>:d   r2.5<0;1,0>:d   
        mov (8|M0)               r5.0<1>:f     r137.0<1;1,0>:f                  {Compacted,$12.src}
(W)     add (1|M0)               r3.6<1>:d     r69.5<0;1,0>:d    r2.0<0;1,0>:d    {I@1}
(W)     shl (1|M0)               r4.0<1>:d     r3.6<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r4      r5:1    a0.0        0x2200B704           {ExBSO,A@1,$3} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(f1.1)  goto (8|M0)                          L13568                  L13568                
L13344:
(W)     mul (1|M0)               acc0.0<1>:d   r167.6<0;1,0>:d   r2.10<0;1,0>:uw 
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r69.6<0;1,0>:ud   0x7:uw             
(W)     mach (1|M0)              r2.0<1>:d     r167.6<0;1,0>:d   r2.5<0;1,0>:d   
        mov (8|M0)               r5.0<1>:f     r138.0<1;1,0>:f                  {Compacted,$3.src}
(W)     add (1|M0)               r3.6<1>:d     r69.5<0;1,0>:d    r2.0<0;1,0>:d    {I@1}
(W)     shl (1|M0)               r4.0<1>:d     r3.6<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r4      r5:1    a0.0        0x2200B704           {ExBSO,A@1,$8} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f1.0) goto (8|M0)                          L13568                  L13568                
L13472:
(W)     mul (1|M0)               acc0.0<1>:d   r167.7<0;1,0>:d   r2.10<0;1,0>:uw 
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
        mov (8|M0)               r5.0<1>:f     r139.0<1;1,0>:f                  {Compacted,$8.src}
(W)     mach (1|M0)              r2.0<1>:d     r167.7<0;1,0>:d   r2.5<0;1,0>:d   
(W)     add (1|M0)               r3.6<1>:d     r69.5<0;1,0>:d    r2.0<0;1,0>:d    {I@1}
(W)     shl (1|M0)               r4.0<1>:d     r3.6<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r4      r5:1    a0.0        0x2200B704           {ExBSO,A@1,$6} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
L13568:
        join (8|M0)                          L15712                                
L13584:
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r67.5<0;1,0>:ud   0x17:uw             
(~f0.1) goto (8|M0)                          L15712                  L15712                
L13616:
(W)     mov (1|M0)               a0.0<1>:ud    r3.3<0;1,0>:d                    {A@1}
        sync.allrd                           ($0,$1,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        add (8|M0)               r4.0<1>:d     r183.0<1;1,0>:d   64:w               {Compacted,$2.src}
(W)     add (1|M0)               r2.0<1>:d     r68.0<0;1,0>:d    16:w               {Compacted}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r67.2<0;1,0>:d    r2.0<0;1,0>:d    {I@1}
        send.ugm (8|M0)          r5       r4      null:0  a0.0        0x22100500           {ExBSO,$2} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (4|M0)               r184.4<1>:d   r5.0<1;1,0>:d                    {$2.dst}
(W)     mov (4|M0)               r185.4<1>:f   r5.4<1;1,0>:f                   
(f0.0)  goto (8|M0)                          L15712                  L15712                
L13744:
(W)     mul (1|M0)               acc0.0<1>:d   r184.4<0;1,0>:d   r2.10<0;1,0>:uw  {I@2}
(W)     add3 (1|M0)              r69.7<1>:d    r67.2<0;0>:d      -r68.0<0;0>:d     -16:w              
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     mach (1|M0)              r186.0<1>:d   r184.4<0;1,0>:d   r2.5<0;1,0>:d   
        mov (8|M0)               r5.0<1>:f     r140.0<1;1,0>:f                  {Compacted}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r69.7<0;1,0>:ud   0x1:uw              {I@3}
(W)     add (1|M0)               r2.0<1>:d     r67.3<0;1,0>:d    r186.0<0;1,0>:d  {Compacted,I@2}
(W)     shl (1|M0)               r4.0<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r4      r5:1    a0.0        0x2200B704           {ExBSO,A@1,$4} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f0.0) goto (8|M0)                          L14744                  L14744                
L13880:
(W)     mul (1|M0)               acc0.0<1>:d   r184.5<0;1,0>:d   r2.10<0;1,0>:uw 
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r69.7<0;1,0>:d    2:w              
(W)     mach (1|M0)              r2.0<1>:d     r184.5<0;1,0>:d   r2.5<0;1,0>:d   
        mov (8|M0)               r5.0<1>:f     r141.0<1;1,0>:f                  {Compacted,$4.src}
(W)     add (1|M0)               r3.6<1>:d     r67.3<0;1,0>:d    r2.0<0;1,0>:d    {I@1}
(W)     shl (1|M0)               r4.0<1>:d     r3.6<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r4      r5:1    a0.0        0x2200B704           {ExBSO,A@1,$7} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(f1.1)  goto (8|M0)                          L14744                  L14744                
L14008:
(W)     mul (1|M0)               acc0.0<1>:d   r184.6<0;1,0>:d   r2.10<0;1,0>:uw 
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r69.7<0;1,0>:ud   0x3:uw             
(W)     mach (1|M0)              r2.0<1>:d     r184.6<0;1,0>:d   r2.5<0;1,0>:d   
        mov (8|M0)               r5.0<1>:f     r142.0<1;1,0>:f                  {Compacted,$7.src}
(W)     add (1|M0)               r3.6<1>:d     r67.3<0;1,0>:d    r2.0<0;1,0>:d    {I@1}
(W)     shl (1|M0)               r4.0<1>:d     r3.6<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r4      r5:1    a0.0        0x2200B704           {ExBSO,A@1,$14} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f1.0) goto (8|M0)                          L14744                  L14744                
L14136:
(W)     mul (1|M0)               acc0.0<1>:d   r184.7<0;1,0>:d   r2.10<0;1,0>:uw 
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r69.7<0;1,0>:d    4:w              
(W)     mach (1|M0)              r2.0<1>:d     r184.7<0;1,0>:d   r2.5<0;1,0>:d   
        mov (8|M0)               r5.0<1>:f     r143.0<1;1,0>:f                  {Compacted,$14.src}
(W)     add (1|M0)               r3.6<1>:d     r67.3<0;1,0>:d    r2.0<0;1,0>:d    {I@1}
(W)     shl (1|M0)               r4.0<1>:d     r3.6<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r4      r5:1    a0.0        0x2200B704           {ExBSO,A@1,$1} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(f0.1)  goto (8|M0)                          L14744                  L14744                
L14264:
(W)     mul (1|M0)               acc0.0<1>:d   r185.4<0;1,0>:d   r2.10<0;1,0>:uw 
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r69.7<0;1,0>:ud   0x5:uw             
(W)     mach (1|M0)              r2.0<1>:d     r185.4<0;1,0>:d   r2.5<0;1,0>:d   
        mov (8|M0)               r5.0<1>:f     r144.0<1;1,0>:f                  {Compacted,$1.src}
(W)     add (1|M0)               r3.6<1>:d     r67.3<0;1,0>:d    r2.0<0;1,0>:d    {I@1}
(W)     shl (1|M0)               r4.0<1>:d     r3.6<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r4      r5:1    a0.0        0x2200B704           {ExBSO,A@1,$2} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f1.1) goto (8|M0)                          L14744                  L14744                
L14392:
(W)     mul (1|M0)               acc0.0<1>:d   r185.5<0;1,0>:d   r2.10<0;1,0>:uw 
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r69.7<0;1,0>:d    6:w              
(W)     mach (1|M0)              r2.0<1>:d     r185.5<0;1,0>:d   r2.5<0;1,0>:d   
        mov (8|M0)               r5.0<1>:f     r145.0<1;1,0>:f                  {Compacted,$2.src}
(W)     add (1|M0)               r3.6<1>:d     r67.3<0;1,0>:d    r2.0<0;1,0>:d    {I@1}
(W)     shl (1|M0)               r4.0<1>:d     r3.6<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r4      r5:1    a0.0        0x2200B704           {ExBSO,A@1,$5} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(f1.0)  goto (8|M0)                          L14744                  L14744                
L14520:
(W)     mul (1|M0)               acc0.0<1>:d   r185.6<0;1,0>:d   r2.10<0;1,0>:uw 
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r69.7<0;1,0>:ud   0x7:uw             
(W)     mach (1|M0)              r2.0<1>:d     r185.6<0;1,0>:d   r2.5<0;1,0>:d   
        mov (8|M0)               r5.0<1>:f     r146.0<1;1,0>:f                  {Compacted,$5.src}
(W)     add (1|M0)               r3.6<1>:d     r67.3<0;1,0>:d    r2.0<0;1,0>:d    {I@1}
(W)     shl (1|M0)               r4.0<1>:d     r3.6<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r4      r5:1    a0.0        0x2200B704           {ExBSO,A@1,$15} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f0.1) goto (8|M0)                          L14744                  L14744                
L14648:
(W)     mul (1|M0)               acc0.0<1>:d   r185.7<0;1,0>:d   r2.10<0;1,0>:uw 
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
        mov (8|M0)               r5.0<1>:f     r147.0<1;1,0>:f                  {Compacted,$15.src}
(W)     mach (1|M0)              r2.0<1>:d     r185.7<0;1,0>:d   r2.5<0;1,0>:d   
(W)     add (1|M0)               r3.6<1>:d     r67.3<0;1,0>:d    r2.0<0;1,0>:d    {I@1}
(W)     shl (1|M0)               r4.0<1>:d     r3.6<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r4      r5:1    a0.0        0x2200B704           {ExBSO,A@1,$0} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
L14744:
        join (8|M0)                          L15712                                
L14760:
(W)     add (1|M0)               r2.0<1>:d     r69.5<0;1,0>:d    r186.0<0;1,0>:d  {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
        sync.allrd                           ($0,$1,$2,$5,$7,$14,$15)                
        mov (8|M0)               r5.0<1>:f     r148.0<1;1,0>:f                  {Compacted,$4.src}
(W)     shl (1|M0)               r4.0<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     send.ugm (1|M0)          null     r4      r5:1    a0.0        0x2200B704           {ExBSO,A@1,$4} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f0.0) goto (8|M0)                          L15712                  L15712                
L14848:
(W)     mul (1|M0)               acc0.0<1>:d   r184.5<0;1,0>:d   r2.10<0;1,0>:uw 
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r69.7<0;1,0>:d    2:w              
(W)     mach (1|M0)              r2.0<1>:d     r184.5<0;1,0>:d   r2.5<0;1,0>:d   
        mov (8|M0)               r5.0<1>:f     r149.0<1;1,0>:f                  {Compacted,$4.src}
(W)     add (1|M0)               r3.6<1>:d     r69.5<0;1,0>:d    r2.0<0;1,0>:d    {I@1}
(W)     shl (1|M0)               r4.0<1>:d     r3.6<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r4      r5:1    a0.0        0x2200B704           {ExBSO,A@1,$7} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(f1.1)  goto (8|M0)                          L15712                  L15712                
L14976:
(W)     mul (1|M0)               acc0.0<1>:d   r184.6<0;1,0>:d   r2.10<0;1,0>:uw 
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r69.7<0;1,0>:ud   0x3:uw             
(W)     mach (1|M0)              r2.0<1>:d     r184.6<0;1,0>:d   r2.5<0;1,0>:d   
        mov (8|M0)               r5.0<1>:f     r150.0<1;1,0>:f                  {Compacted,$7.src}
(W)     add (1|M0)               r3.6<1>:d     r69.5<0;1,0>:d    r2.0<0;1,0>:d    {I@1}
(W)     shl (1|M0)               r4.0<1>:d     r3.6<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r4      r5:1    a0.0        0x2200B704           {ExBSO,A@1,$14} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f1.0) goto (8|M0)                          L15712                  L15712                
L15104:
(W)     mul (1|M0)               acc0.0<1>:d   r184.7<0;1,0>:d   r2.10<0;1,0>:uw 
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r69.7<0;1,0>:d    4:w              
(W)     mach (1|M0)              r2.0<1>:d     r184.7<0;1,0>:d   r2.5<0;1,0>:d   
        mov (8|M0)               r5.0<1>:f     r151.0<1;1,0>:f                  {Compacted,$14.src}
(W)     add (1|M0)               r3.6<1>:d     r69.5<0;1,0>:d    r2.0<0;1,0>:d    {I@1}
(W)     shl (1|M0)               r4.0<1>:d     r3.6<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r4      r5:1    a0.0        0x2200B704           {ExBSO,A@1,$1} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(f0.1)  goto (8|M0)                          L15712                  L15712                
L15232:
(W)     mul (1|M0)               acc0.0<1>:d   r185.4<0;1,0>:d   r2.10<0;1,0>:uw 
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r69.7<0;1,0>:ud   0x5:uw             
(W)     mach (1|M0)              r2.0<1>:d     r185.4<0;1,0>:d   r2.5<0;1,0>:d   
        mov (8|M0)               r5.0<1>:f     r152.0<1;1,0>:f                  {Compacted,$1.src}
(W)     add (1|M0)               r3.6<1>:d     r69.5<0;1,0>:d    r2.0<0;1,0>:d    {I@1}
(W)     shl (1|M0)               r4.0<1>:d     r3.6<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r4      r5:1    a0.0        0x2200B704           {ExBSO,A@1,$2} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f0.0) goto (8|M0)                          L15712                  L15712                
L15360:
(W)     mul (1|M0)               acc0.0<1>:d   r185.5<0;1,0>:d   r2.10<0;1,0>:uw 
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r69.7<0;1,0>:d    6:w              
(W)     mach (1|M0)              r2.0<1>:d     r185.5<0;1,0>:d   r2.5<0;1,0>:d   
        mov (8|M0)               r5.0<1>:f     r153.0<1;1,0>:f                  {Compacted,$2.src}
(W)     add (1|M0)               r3.6<1>:d     r69.5<0;1,0>:d    r2.0<0;1,0>:d    {I@1}
(W)     shl (1|M0)               r4.0<1>:d     r3.6<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r4      r5:1    a0.0        0x2200B704           {ExBSO,A@1,$13} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(f1.1)  goto (8|M0)                          L15712                  L15712                
L15488:
(W)     mul (1|M0)               acc0.0<1>:d   r185.6<0;1,0>:d   r2.10<0;1,0>:uw 
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r69.7<0;1,0>:ud   0x7:uw             
(W)     mach (1|M0)              r2.0<1>:d     r185.6<0;1,0>:d   r2.5<0;1,0>:d   
        mov (8|M0)               r5.0<1>:f     r154.0<1;1,0>:f                  {Compacted,$13.src}
(W)     add (1|M0)               r3.6<1>:d     r69.5<0;1,0>:d    r2.0<0;1,0>:d    {I@1}
(W)     shl (1|M0)               r4.0<1>:d     r3.6<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r4      r5:1    a0.0        0x2200B704           {ExBSO,A@1,$4} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f1.0) goto (8|M0)                          L15712                  L15712                
L15616:
(W)     mul (1|M0)               acc0.0<1>:d   r185.7<0;1,0>:d   r2.10<0;1,0>:uw 
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
        mov (8|M0)               r5.0<1>:f     r155.0<1;1,0>:f                  {Compacted,$4.src}
(W)     mach (1|M0)              r2.0<1>:d     r185.7<0;1,0>:d   r2.5<0;1,0>:d   
(W)     add (1|M0)               r3.6<1>:d     r69.5<0;1,0>:d    r2.0<0;1,0>:d    {I@1}
(W)     shl (1|M0)               r4.0<1>:d     r3.6<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r4      r5:1    a0.0        0x2200B704           {ExBSO,A@1,$7} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
L15712:
        join (8|M0)                          L15728                                
L15728:
(W)     mov (8|M0)               r255.0<1>:f   r66.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r255    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L15752:
(W)     mov (16|M0)              null<1>:ud    0xA85B2394:ud                             
(W)     mov (16|M0)              null<1>:ud    0x8D4C4E3D:ud                             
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
