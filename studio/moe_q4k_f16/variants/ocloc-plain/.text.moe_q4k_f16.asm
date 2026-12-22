// As ocloc compiles the shipped moe_q4k_f16.cl with empty options, not hand-edited. Dispatch (2, n / 128, experts): 128 rows a work-group, where the shipped asm takes 256.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x022843FD           {A@1,$0} // wr:1h+0, rd:2; oword aligned block read x4
(W)     mov (8|M0)               r92.0<1>:ud   r0.0<1;1,0>:ud                  
        sync.nop                             null                             {Compacted,$0.dst}
(W)     and (1|M0)               r3.6<1>:ud    r92.5<0;1,0>:ud   0xFFFFFC00:ud              {I@1}
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     mov (1|M0)               r31.0<1>:d    r92.7<0;1,0>:d                   {A@1}
(W)     mov (1|M0)               a0.0<1>:ud    r3.2<0;1,0>:d                    {A@1}
(W)     mov (8|M0)               r104.0<1>:f   r31.0<1;1,0>:f                   {Compacted,I@2}
(W)     mul (1|M0)               r32.0<1>:d    r92.1<0;1,0>:d    24:w               {Compacted}
(W)     shl (1|M0)               r111.0<1>:d   r104.0<0;1,0>:d   2:w               {Compacted,F@1}
(W)     mov (8|M0)               r105.0<1>:f   r32.0<1;1,0>:f                   {Compacted,I@2}
(W)     mov (1|M0)               r122.0<1>:f   r111.0<0;1,0>:f                  {Compacted,I@1}
(W)     send.dc0 (16|M0)         null     r92     r31:2   0x0            0x020F1000           {$1} // wr:1h+2, rd:0; hword scratch block write x2
(W)     send.ugm (1|M0)          r110     r122    null:0  a0.0        0x22108500           {ExBSO,A@1,$2} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     mov (1|M0)               r60.0<1>:f    r110.0<0;1,0>:f                  {Compacted,$2.dst}
(W)     mov (8|M0)               r58.0<1>:f    r60.0<1;1,0>:f                   {Compacted,F@1}
(W)     send.dc0 (8|M0)          null     r92     r60:1   0x0            0x020F0002           {$3} // wr:1h+1, rd:0; hword scratch block write x1
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r105.0<0;1,0>:ud  r58.0<0;1,0>:ud  {F@1}
(~f0.0) goto (8|M0)                          L16024                  L16024                
L288:
(W)     shr (1|M0)               r51.0<1>:ud   r2.4<0;1,0>:ud    5:w              
(W)     mov (8|M0)               r102.0<1>:f   r32.0<1;1,0>:f                   {Compacted}
(W)     mov (8|M0)               r50.0<1>:f    r51.0<1;1,0>:f                   {Compacted,I@1}
(W)     mov (8|M0)               r103.0<1>:f   r60.0<1;1,0>:f                   {Compacted}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r50.0<0;1,0>:d    0:w               {F@2}
(W)     add (1|M0)               r29.0<1>:d    r103.0<0;1,0>:d   -r102.0<0;1,0>:d {Compacted,F@1}
(W)     add3 (1|M0)              r30.0<1>:d    r103.0<0;0>:d     -r102.0<0;0>:d    7:w              
(W)     shl (1|M0)               r109.1<1>:d   r92.6<0;1,0>:d    7:w              
(W)     shl (1|M0)               r109.0<1>:d   r92.8<0;1,0>:ub   4:w              
(W)     send.dc0 (16|M0)         null     r92     r29:2   0x0            0x020F1003           {A@3,$4} // wr:1h+2, rd:0; hword scratch block write x2
(W)     send.dc0 (8|M0)          null     r92     r51:1   0x0            0x020F0005           {$5} // wr:1h+1, rd:0; hword scratch block write x1
(W)     add (1|M0)               r3.7<1>:d     r109.1<0;1,0>:d   r109.0<0;1,0>:d  {I@1}
(~f1.1) goto (8|M0)                          L1248                  L1248                
L464:
        mov (8|M0)               r4.0<1>:d     0:w                              
        mov (8|M0)               r5.0<1>:d     0:w                              
        mov (8|M0)               r6.0<1>:d     0:w                              
        mov (8|M0)               r7.0<1>:d     0:w                              
        mov (8|M0)               r8.0<1>:d     0:w                              
        mov (8|M0)               r9.0<1>:d     0:w                              
        mov (8|M0)               r10.0<1>:d    0:w                              
        mov (8|M0)               r11.0<1>:d    0:w                              
        mov (8|M0)               r44.0<1>:d    0:w                              
        mov (8|M0)               r45.0<1>:d    0:w                              
        mov (8|M0)               r46.0<1>:d    0:w                              
        mov (8|M0)               r47.0<1>:d    0:w                              
        mov (8|M0)               r48.0<1>:d    0:w                              
        mov (8|M0)               r49.0<1>:d    0:w                              
        mov (8|M0)               r50.0<1>:d    0:w                              
        mov (8|M0)               r51.0<1>:d    0:w                               {$5.src}
        mov (8|M0)               r60.0<1>:d    0:w                               {$3.src}
        mov (8|M0)               r61.0<1>:d    0:w                              
        mov (8|M0)               r62.0<1>:d    0:w                              
        mov (8|M0)               r63.0<1>:d    0:w                              
        mov (8|M0)               r64.0<1>:d    0:w                              
        mov (8|M0)               r65.0<1>:d    0:w                              
        mov (8|M0)               r66.0<1>:d    0:w                              
        mov (8|M0)               r67.0<1>:d    0:w                              
        mov (8|M0)               r68.0<1>:d    0:w                              
        mov (8|M0)               r69.0<1>:d    0:w                              
        mov (8|M0)               r70.0<1>:d    0:w                              
        mov (8|M0)               r71.0<1>:d    0:w                              
        mov (8|M0)               r72.0<1>:d    0:w                              
        mov (8|M0)               r73.0<1>:d    0:w                              
        mov (8|M0)               r74.0<1>:d    0:w                              
        mov (8|M0)               r75.0<1>:d    0:w                              
        mov (8|M0)               r76.0<1>:d    0:w                              
        mov (8|M0)               r77.0<1>:d    0:w                              
        mov (8|M0)               r78.0<1>:d    0:w                              
        mov (8|M0)               r79.0<1>:d    0:w                              
        mov (8|M0)               r80.0<1>:d    0:w                              
        mov (8|M0)               r81.0<1>:d    0:w                              
        mov (8|M0)               r82.0<1>:d    0:w                              
        mov (8|M0)               r83.0<1>:d    0:w                              
        mov (8|M0)               r84.0<1>:d    0:w                              
        mov (8|M0)               r85.0<1>:d    0:w                              
        mov (8|M0)               r86.0<1>:d    0:w                              
        mov (8|M0)               r87.0<1>:d    0:w                              
        mov (8|M0)               r88.0<1>:d    0:w                              
        mov (8|M0)               r89.0<1>:d    0:w                              
        mov (8|M0)               r90.0<1>:d    0:w                              
        mov (8|M0)               r91.0<1>:d    0:w                              
        goto (8|M0)                          L1248                  L9280                
L1248:
        join (8|M0)                          L9280                                
L1264:
(W)     send.dc0 (16|M0)         r100     r92     null:0  0x0            0x022C1000           {$6} // wr:1h+0, rd:2; hword scratch block read x2
(W)     mov (1|M0)               a0.0<1>:ud    r3.4<0;1,0>:d                    {A@1}
(W)     send.dc0 (16|M0)         r96      r92     null:0  0x0            0x024C2001           {$7} // wr:1h+0, rd:4; hword scratch block read x4
(W)     shr (1|M0)               r125.0<1>:ud  r2.4<0;1,0>:ud    1:w              
(W)     shr (1|M0)               r107.0<1>:ud  r2.4<0;1,0>:ud    8:w              
(W)     shl (1|M0)               r14.0<1>:d    r2.4<0;1,0>:d     4:w               {Compacted}
(W)     mul (1|M0)               r28.0<1>:d    r107.0<0;1,0>:d   1152:w               {Compacted,I@2}
(W)     shl (1|M0)               r15.0<1>:d    r2.4<0;1,0>:d     5:w               {Compacted}
(W)     mov (8|M0)               r27.0<1>:ud   r28.0<1;1,0>:ud                  {I@2}
(W)     mov (8|M0)               r26.0<1>:ud   r28.0<1;1,0>:ud                 
(W)     send.dc0 (8|M0)          null     r92     r28:1   0x0            0x020F000A           {$8} // wr:1h+1, rd:0; hword scratch block write x1
        mov (8|M0)               r84.0<1>:ud   0x0:ud                             
        mov (8|M0)               r85.0<1>:ud   0x0:ud                             
        mov (8|M0)               r86.0<1>:ud   0x0:ud                             
        mov (8|M0)               r87.0<1>:ud   0x0:ud                             
        mov (8|M0)               r88.0<1>:ud   0x0:ud                             
        mov (8|M0)               r89.0<1>:ud   0x0:ud                             
        mov (8|M0)               r90.0<1>:ud   0x0:ud                             
        mov (8|M0)               r91.0<1>:ud   0x0:ud                             
        mov (8|M0)               r76.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r77.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r78.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r79.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r80.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r81.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r82.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r83.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r68.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r69.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r70.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r71.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r72.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r73.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r74.0<1>:f    0.0:f                               {Compacted}
(W)     shl (1|M0)               r102.0<1>:d   r100.0<0;1,0>:d   2:w               {Compacted,$6.dst}
        mov (8|M0)               r75.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r24.0<1>:ud   r102.0<0;1,0>:d                  {I@1}
(W)     add3 (1|M0)              r127.0<1>:d   r97.0<0;0>:d      -r96.0<0;0>:d     7:w               {$7.dst}
(W)     send.ugm (1|M0)          r108     r24     null:0  a0.0        0x22108500           {ExBSO,A@2,$9} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
        mov (8|M0)               r60.0<1>:f    0.0:f                               {Compacted,$3.src}
        mov (8|M0)               r61.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r62.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r63.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r64.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r65.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r66.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r67.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r44.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r45.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r46.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r47.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r48.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r49.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r50.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r51.0<1>:f    0.0:f                               {Compacted,$5.src}
        mov (8|M0)               r4.0<1>:f     0.0:f                               {Compacted}
        mov (8|M0)               r5.0<1>:f     0.0:f                               {Compacted}
        mov (8|M0)               r6.0<1>:f     0.0:f                               {Compacted}
        mov (8|M0)               r7.0<1>:f     0.0:f                               {Compacted}
        mov (8|M0)               r8.0<1>:f     0.0:f                               {Compacted}
        mov (8|M0)               r9.0<1>:f     0.0:f                               {Compacted}
        mov (8|M0)               r10.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r11.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r3.2<1>:d     0:w                              
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r127.0<0;1,0>:ud  0xF:uw              {I@2}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r127.0<0;1,0>:ud  0x17:uw             
(W)     add (1|M0)               r126.0<1>:d   r108.0<0;1,0>:d   r101.0<0;1,0>:d  {Compacted,$9.dst}
(W)     mul (1|M0)               acc0.0<1>:d   r126.0<0;1,0>:d   r125.0<0;1,0>:uw {Compacted,I@1}
(W)     mach (1|M0)              r93.0<1>:d    r126.0<0;1,0>:d   r125.0<0;1,0>:d  {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r100.0<0;1,0>:d   r2.10<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r106.0<1>:d   r100.0<0;1,0>:d   r2.5<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               r12.0<1>:d    r93.0<0;1,0>:d                   {I@3}
(W)     add (1|M0)               r105.0<1>:d   r106.0<0;1,0>:d   r3.7<0;1,0>:d    {Compacted,I@2}
(W)     shr (1|M0)               r100.0<1>:ud  r99.0<0;1,0>:ud   3:w              
(W)     shr (1|M0)               r110.0<1>:ud  r105.0<0;1,0>:ud  3:w               {I@2}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r100.0<0;1,0>:d   0:w               {I@2}
(W)     mul (1|M0)               acc0.0<1>:d   r110.0<0;1,0>:d   r27.0<0;1,0>:uw  {Compacted,I@2}
(W)     mach (1|M0)              r13.0<1>:d    r110.0<0;1,0>:d   r26.0<0;1,0>:d   {Compacted}
(W)     send.dc0 (16|M0)         null     r92     r12:4   0x0            0x020F2006           {A@1,$10} // wr:1h+4, rd:0; hword scratch block write x4
L2112:
(W)     send.dc0 (16|M0)         r95      r92     null:0  0x0            0x021C0007           {$7} // wr:1h+0, rd:1; hword scratch block read x1
(W)     shr (1|M0)               r104.0<1>:ud  r3.2<0;1,0>:ud    3:w              
(W)     mov (1|M0)               a0.0<1>:ud    r3.1<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$14.src}
(W)     mul (1|M0)               r126.0<1>:d   r104.0<0;1,0>:d   1152:w               {Compacted,I@2}
(W)     and (1|M0)               r99.1<1>:d    r3.2<0;1,0>:d     7:w               {$12.src}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r99.1<0;1,0>:ud   0x4:uw              {I@1}
(W)     shl (1|M0)               r127.0<1>:d   r99.1<0;1,0>:d    3:w               {Compacted}
(W)     shl (1|M0)               r103.0<1>:d   r99.1<0;1,0>:d    7:w               {Compacted}
(W)     add (1|M0)               r125.0<1>:d   r127.0<0;1,0>:d   -32:w               {Compacted,I@2}
(W)     and (1|M0)               r99.2<1>:d    r103.0<0;1,0>:d   768:w               {Compacted,I@2}
(W)     add3 (1|M0)              r124.0<1>:d   r2.7<0;0>:d       r95.0<0;0>:d      r126.0<0>:d      {$7.dst}
        sync.nop                             null                             {Compacted,$4.dst}
(W)     add (1|M0)               r28.4<1>:d    r2.7<0;1,0>:d     r95.0<0;1,0>:d   {$8.src}
        sync.nop                             null                             {Compacted,$1.src}
(W)     mov (1|M0)               r123.0<1>:f   r124.0<0;1,0>:f                  {Compacted,I@2}
        sync.nop                             null                             {Compacted,$12.dst}
(W)     add3 (1|M0)              r102.0<1>:d   r28.4<0;0>:d      r126.0<0;0>:d     16:w               {I@1}
(W)     add3 (1|M0)              r101.0<1>:d   r28.4<0;0>:d      r126.0<0;0>:d     32:w               {$9.src}
(W)     add3 (1|M0)              r100.0<1>:d   r28.4<0;0>:d      r126.0<0;0>:d     64:w               {$11.src}
(W)     add3 (1|M0)              r99.0<1>:d    r28.4<0;0>:d      r126.0<0;0>:d     96:w              
        sync.nop                             null                             {Compacted,F@1}
(W)     send.ugm (1|M0)          r29      r123    null:0  a0.0        0x2210B500           {ExBSO,$1} // wr:1+0, rd:1; load.ugm.d32x4t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r28      r102    null:0  a0.0        0x2210B500           {ExBSO,A@1,$4} // wr:1+0, rd:1; load.ugm.d32x4t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r41      r101    null:0  a0.0        0x2210C500           {ExBSO,$9} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r40      r100    null:0  a0.0        0x2210C500           {ExBSO,$11} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$4.src}
(W)     send.ugm (1|M0)          r102     r99     null:0  a0.0        0x2210C500           {ExBSO,$12} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(f1.0)  goto (8|M0)                          L2656                  L2656                
L2480:
        shr (8|M0)               acc0.0<1>:ud  r41.0<1;1,0>:ud   r125.0<0;1,0>:d  {$9.dst}
        shr (8|M0)               acc2.0<1>:ud  r40.0<1;1,0>:ud   r125.0<0;1,0>:d  {$11.dst}
        shr (8|M0)               r114.0<1>:ud  acc0.0<1;1,0>:ud  2:w              
        shr (8|M0)               acc0.0<1>:ud  r102.0<1;1,0>:ud  r125.0<0;1,0>:d  {$12.dst}
(W)     mov (1|M0)               r124.1<1>:d   15:w                              
        shr (8|M0)               r115.0<1>:ud  acc2.0<1;1,0>:ud  2:w              
        and (8|M0)               r114.0<1>:d   r114.0<1;1,0>:d   48:w               {Compacted,I@4}
        and (8|M0)               r115.0<1>:d   r115.0<1;1,0>:d   48:w               {Compacted,I@2}
        bfn.0xF8 (8|M0)          r53.0<1>:ud   acc0.0<1;0>:ud    r124.1<0;0>:ud    r114.0<1>:ud     {I@2} // s0&s1|s2
        shr (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud  4:w              
        bfn.0xF8 (8|M0)          r52.0<1>:ud   acc0.0<1;0>:ud    r124.1<0;0>:ud    r115.0<1>:ud     {I@3} // s0&s1|s2
        goto (8|M0)                          L2656                  L2720                
L2656:
        join (8|M0)                          L2720                                
L2672:
        shr (8|M0)               r98.0<1>:ud   r41.0<1;1,0>:ud   r127.0<0;1,0>:d  {$9.dst}
        shr (8|M0)               r97.0<1>:ud   r40.0<1;1,0>:ud   r127.0<0;1,0>:d  {$11.dst}
        and (8|M0)               r53.0<1>:d    r98.0<1;1,0>:d    63:w               {Compacted,I@2}
        and (8|M0)               r52.0<1>:d    r97.0<1;1,0>:d    63:w               {Compacted,I@2}
L2720:
        join (8|M0)                          L9280                                
L2736:
(W)     send.dc0 (16|M0)         r20      r92     null:0  0x0            0x021C000A           {$7} // wr:1h+0, rd:1; hword scratch block read x1
(W)     add3 (1|M0)              r126.0<1>:d   r124.0<0;0>:d     r99.2<0;0>:d      128:w              
(W)     mov (1|M0)               a0.0<1>:ud    r3.1<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$15.src}
(W)     add (1|M0)               r96.0<1>:ud   r126.0<0;1,0>:ud  0x80:uw              {I@2}
        sync.nop                             null                             {Compacted,$10.src}
(W)     send.ugm (1|M0)          r12      r126    null:0  a0.0        0x2240E500           {ExBSO,$14} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r16      r96     null:0  a0.0        0x2240E500           {ExBSO,A@1,$15} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     mov (8|M0)               r21.0<1>:f    r20.0<1;1,0>:f                   {Compacted,$7.dst}
(W)     add (1|M0)               r38.4<1>:d    r124.0<0;1,0>:d   r20.0<0;1,0>:d   {Compacted}
(W)     add3 (1|M0)              r94.0<1>:d    r124.0<0;0>:d     r20.0<0;0>:d      16:w               {$0.src}
(W)     add3 (1|M0)              r93.0<1>:d    r124.0<0;0>:d     r20.0<0;0>:d      32:w               {$2.src}
(W)     add3 (1|M0)              r59.0<1>:d    r124.0<0;0>:d     r20.0<0;0>:d      64:w               {$6.src}
        sync.nop                             null                             {Compacted,$13.src}
(W)     add3 (1|M0)              r58.0<1>:d    r124.0<0;0>:d     r21.0<0;0>:d      96:w               {F@1}
(W)     mov (1|M0)               r95.0<1>:ud   r38.4<0;1,0>:ud                  {I@5}
(W)     send.ugm (1|M0)          r37      r94     null:0  a0.0        0x2210B500           {ExBSO,A@5,$0} // wr:1+0, rd:1; load.ugm.d32x4t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r43      r93     null:0  a0.0        0x2210C500           {ExBSO,A@4,$2} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r42      r59     null:0  a0.0        0x2210C500           {ExBSO,A@3,$6} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r105     r58     null:0  a0.0        0x2210C500           {ExBSO,A@2,$13} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r38      r95     null:0  a0.0        0x2210B500           {ExBSO,A@1,$8} // wr:1+0, rd:1; load.ugm.d32x4t.a32.bss[a0.0]
(f1.0)  goto (8|M0)                          L3232                  L3232                
L3048:
        shr (8|M0)               acc0.0<1>:ud  r43.0<1;1,0>:ud   r125.0<0;1,0>:d  {$2.dst}
        shr (8|M0)               acc2.0<1>:ud  r42.0<1;1,0>:ud   r125.0<0;1,0>:d  {$6.dst}
        shr (8|M0)               r117.0<1>:ud  acc0.0<1;1,0>:ud  2:w              
        shr (8|M0)               acc0.0<1>:ud  r105.0<1;1,0>:ud  r125.0<0;1,0>:d  {$13.dst}
(W)     mov (1|M0)               r127.1<1>:d   15:w                              
        shr (8|M0)               r116.0<1>:ud  acc2.0<1;1,0>:ud  2:w              
        and (8|M0)               r117.0<1>:d   r117.0<1;1,0>:d   48:w               {Compacted,I@4}
        and (8|M0)               r116.0<1>:d   r116.0<1;1,0>:d   48:w               {Compacted,I@2}
        sync.nop                             null                             {Compacted,$11.dst}
        bfn.0xF8 (8|M0)          r40.0<1>:ud   acc0.0<1;0>:ud    r127.1<0;0>:ud    r117.0<1>:ud     {I@2} // s0&s1|s2
        shr (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud  4:w              
        bfn.0xF8 (8|M0)          r39.0<1>:ud   acc0.0<1;0>:ud    r127.1<0;0>:ud    r116.0<1>:ud     {I@3} // s0&s1|s2
        goto (8|M0)                          L3232                  L3304                
L3232:
        join (8|M0)                          L3304                                
L3248:
        shr (8|M0)               r57.0<1>:ud   r43.0<1;1,0>:ud   r127.0<0;1,0>:d  {$2.dst}
        shr (8|M0)               r56.0<1>:ud   r42.0<1;1,0>:ud   r127.0<0;1,0>:d  {$6.dst}
        sync.nop                             null                             {Compacted,$11.dst}
        and (8|M0)               r40.0<1>:d    r57.0<1;1,0>:d    63:w               {Compacted,I@2}
        and (8|M0)               r39.0<1>:d    r56.0<1;1,0>:d    63:w               {Compacted,I@2}
L3304:
        join (8|M0)                          L9280                                
L3320:
(W)     add3 (1|M0)              r30.0<1>:d    r38.4<0;0>:d      r99.2<0;0>:d      128:w               {$8.dst}
(W)     mov (1|M0)               a0.0<1>:ud    r3.1<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$3.src}
(W)     add (1|M0)               r55.0<1>:ud   r30.0<0;1,0>:ud   0x80:uw              {I@2}
(W)     send.ugm (1|M0)          r20      r30     null:0  a0.0        0x2240E500           {ExBSO,$7} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r24      r55     null:0  a0.0        0x2240E500           {ExBSO,A@1,$3} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(f0.1)  goto (8|M0)                          L9192                  L9192                
L3424:
(W)     shl (1|M0)               r54.0<1>:d    r3.2<0;1,0>:d     2:w               {Compacted}
        mov (8|M0)               acc0.0<1>:f   r28.0<1;1,0>:hf                  {$4.dst}
(W)     and (1|M0)               r36.0<1>:d    r54.0<0;1,0>:d    4:w               {Compacted,I@1}
        mov (8|M0)               r52.0<1>:f    r52.0<1;1,0>:ud                  {Compacted}
        sync.nop                             null                             {Compacted,$14.dst}
        shr (8|M0)               r28.0<1>:ud   r15.0<1;1,0>:ud   r36.0<0;1,0>:d   {A@1}
        shr (8|M0)               r119.0<1>:ud  r14.0<1;1,0>:ud   r36.0<0;1,0>:d  
        sync.nop                             null                             {Compacted,$6.dst}
        shr (8|M0)               r42.0<1>:ud   r17.0<1;1,0>:ud   r36.0<0;1,0>:d   {$15.dst}
        and (8|M0)               r120.0<1>:d   r28.0<1;1,0>:d    252645135:d               {I@3}
        shr (8|M0)               r117.0<1>:ud  r13.0<1;1,0>:ud   r36.0<0;1,0>:d  
        shr (8|M0)               r41.0<1>:ud   r18.0<1;1,0>:ud   r36.0<0;1,0>:d   {$9.dst}
        and (8|M0)               r121.0<1>:d   r119.0<1;1,0>:d   252645135:d               {I@5}
        and (8|M0)               r127.0<1>:d   r42.0<1;1,0>:d    252645135:d               {I@5}
        mov (8|M0)               r97.0<4>:ub   r120.3<4;1,0>:ub                 {I@5}
        shr (8|M0)               r112.0<1>:ud  r12.0<1;1,0>:ud   r36.0<0;1,0>:d  
        shr (8|M0)               r123.0<1>:ud  r16.0<1;1,0>:ud   r36.0<0;1,0>:d   {$1.src}
        mov (8|M0)               r99.0<4>:ub   r120.1<4;1,0>:ub                 {$12.src}
        mov (8|M0)               r98.0<4>:ub   r120.2<4;1,0>:ub                
        and (8|M0)               r122.0<1>:d   r117.0<1;1,0>:d   252645135:d               {I@7}
        and (8|M0)               r125.0<1>:d   r41.0<1;1,0>:d    252645135:d               {I@7}
        sync.nop                             null                             {Compacted,$12.dst}
        mov (8|M0)               r102.0<4>:ub  r121.1<4;1,0>:ub                 {I@7}
        sync.nop                             null                             {Compacted,$2.src}
        mov (8|M0)               r93.0<4>:ub   r127.1<4;1,0>:ub                 {I@7}
        shr (8|M0)               r12.0<1>:ud   r19.0<1;1,0>:ud   r36.0<0;1,0>:d  
        mov (8|M0)               r19.0<2>:hf   r97.0<4;1,0>:ub                  {A@1}
        and (8|M0)               r112.0<1>:d   r112.0<1;1,0>:d   252645135:d              
        and (8|M0)               r14.0<1>:d    r123.0<1;1,0>:d   252645135:d              
        mov (8|M0)               r28.0<2>:hf   r99.0<4;1,0>:ub                 
        mov (8|M0)               r59.0<2>:hf   r98.0<4;1,0>:ub                 
        mov (8|M0)               r107.0<4>:ub  r122.1<4;1,0>:ub                
        mov (8|M0)               r30.0<2>:hf   r102.0<4;1,0>:ub                 {$7.src}
        mov (8|M0)               r16.0<2>:hf   r93.0<4;1,0>:ub                 
        and (8|M0)               r123.0<1>:d   r12.0<1;1,0>:d    252645135:d              
        mov (8|M0)               r59.1<2>:uw   r19.0<2;1,0>:uw                  {A@3}
        mov (8|M0)               r19.0<4>:ub   r125.1<4;1,0>:ub                
        mov (8|M0)               r58.0<2>:hf   r120.0<4;1,0>:ub                 {$13.src}
        mov (8|M0)               r56.0<2>:hf   r121.0<4;1,0>:ub                
        mov (8|M0)               r105.0<4>:ub  r122.3<4;1,0>:ub                 {$13.dst}
        mov (8|M0)               r110.0<4>:ub  r112.1<4;1,0>:ub                 {I@7}
        mov (8|M0)               r96.0<4>:ub   r14.1<4;1,0>:ub                  {I@7}
        mov (8|M0)               r95.0<4>:ub   r14.2<4;1,0>:ub                 
        mov (8|M0)               r94.0<4>:ub   r14.3<4;1,0>:ub                  {$0.src}
        mov (8|M0)               r32.0<2>:hf   r107.0<4;1,0>:ub                 {I@7}
        mov (8|M0)               r58.1<2>:uw   r28.0<2;1,0>:uw                  {F@3}
        mov (8|M0)               r56.1<2>:uw   r30.0<2;1,0>:uw                  {F@2}
        mov (8|M0)               r28.0<2>:hf   r14.0<4;1,0>:ub                  {I@2}
        mov (8|M0)               r30.0<2>:hf   r127.0<4;1,0>:ub                 {I@1}
        mov (8|M0)               r14.0<2>:hf   r19.0<4;1,0>:ub                 
        mov (8|M0)               r30.1<2>:uw   r16.0<2;1,0>:uw                  {F@2}
        mov (8|M0)               r16.0<4>:ub   r123.1<4;1,0>:ub                
        mul (8|M0)               r103.0<1>:f   -acc0.0<1;1,0>:f  r52.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r43.0<4>:ub   r127.2<4;1,0>:ub                 {$2.dst}
        mov (8|M0)               r54.0<2>:hf   r122.0<4;1,0>:ub                
        mov (8|M0)               r31.0<2>:hf   r105.0<4;1,0>:ub                
        mov (8|M0)               r34.0<2>:hf   r110.0<4;1,0>:ub                
        mov (8|M0)               r106.0<4>:ub  r122.2<4;1,0>:ub                
        mov (8|M0)               r12.0<2>:hf   r16.0<4;1,0>:ub                  {I@3}
        mov (8|M0)               r54.1<2>:uw   r32.0<2;1,0>:uw                  {F@4}
        mov (8|M0)               r32.0<2>:hf   r125.0<4;1,0>:ub                 {I@1}
        mov (8|M0)               r32.1<2>:uw   r14.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r14.0<4>:ub   r123.3<4;1,0>:ub                
        mov (8|M0)               acc0.0<1>:f   r37.0<1;1,0>:hf                  {$0.dst}
        shr (8|M0)               r113.0<1>:ud  r20.0<1;1,0>:ud   r36.0<0;1,0>:d   {$7.dst}
        shr (8|M0)               r118.0<1>:ud  r21.0<1;1,0>:ud   r36.0<0;1,0>:d  
        shr (8|M0)               r119.0<1>:ud  r23.0<1;1,0>:ud   r36.0<0;1,0>:d  
        mov (8|M0)               r42.0<4>:ub   r127.3<4;1,0>:ub                
        mov (8|M0)               r108.0<4>:ub  r112.3<4;1,0>:ub                
        mov (8|M0)               r18.0<2>:hf   r96.0<4;1,0>:ub                 
        mov (8|M0)               r52.0<2>:hf   r112.0<4;1,0>:ub                
        mov (8|M0)               r55.0<2>:hf   r106.0<4;1,0>:ub                 {$3.src}
        sync.nop                             null                             {Compacted,$3.dst}
        shr (8|M0)               r37.0<1>:ud   r26.0<1;1,0>:ud   r36.0<0;1,0>:d   {F@4}
        mov (8|M0)               r127.0<2>:hf  r14.0<4;1,0>:ub                  {A@3}
        mov (8|M0)               r52.1<2>:uw   r34.0<2;1,0>:uw                  {F@3}
        mov (8|M0)               r55.1<2>:uw   r31.0<2;1,0>:uw                  {F@2}
        shr (8|M0)               r14.0<1>:ud   r22.0<1;1,0>:ud   r36.0<0;1,0>:d   {F@1}
        mov (8|M0)               r34.0<2>:hf   r123.0<4;1,0>:ub                 {I@3}
        mov (8|M0)               r31.0<2>:hf   r43.0<4;1,0>:ub                  {I@2}
        mov (8|M0)               r34.1<2>:uw   r12.0<2;1,0>:uw                  {F@2}
        mov (8|M0)               acc1.0<1>:f   r38.0<1;1,0>:hf                 
        shr (8|M0)               r12.0<1>:ud   r24.0<1;1,0>:ud   r36.0<0;1,0>:d  
        shr (8|M0)               r38.0<1>:ud   r25.0<1;1,0>:ud   r36.0<0;1,0>:d   {F@1}
        shr (8|M0)               r36.0<1>:ud   r27.0<1;1,0>:ud   r36.0<0;1,0>:d  
        mov (8|M0)               r114.0<1>:f   r53.0<1;1,0>:ud                  {Compacted}
        mov (8|M0)               r109.0<4>:ub  r112.2<4;1,0>:ub                
        mov (8|M0)               r33.0<2>:hf   r108.0<4;1,0>:ub                
        mov (8|M0)               r28.1<2>:uw   r18.0<2;1,0>:uw                 
        mov (8|M0)               acc2.0<1>:f   r29.0<1;1,0>:hf                  {$1.dst}
        and (8|M0)               r36.0<1>:d    r36.0<1;1,0>:d    252645135:d               {I@3}
        mov (8|M0)               r18.0<4>:ub   r125.2<4;1,0>:ub                
        mul (8|M0)               r104.0<1>:f   acc2.0<1;1,0>:f   r114.0<1;1,0>:f  {Compacted,F@3}
        mov (8|M0)               r107.0<4>:ub  r36.1<4;1,0>:ub                  {I@2}
        mov (8|M0)               r106.0<4>:ub  r36.2<4;1,0>:ub                 
        mov (8|M0)               r105.0<4>:ub  r36.3<4;1,0>:ub                 
        mov (8|M0)               r53.0<2>:hf   r109.0<4;1,0>:ub                
        mov (8|M0)               r53.1<2>:uw   r33.0<2;1,0>:uw                  {A@1}
        mov (8|M0)               r33.0<2>:hf   r18.0<4;1,0>:ub                  {A@1}
        mov (8|M0)               r18.0<2>:hf   r36.0<4;1,0>:ub                 
(W)     send.dc0 (16|M0)         r36      r92     null:0  0x0            0x021C0006           {A@1,$5} // wr:1h+0, rd:1; hword scratch block read x1
        mov (8|M0)               r100.0<4>:ub  r121.3<4;1,0>:ub                 {$11.src}
        mov (8|M0)               r101.0<4>:ub  r121.2<4;1,0>:ub                
        mov (8|M0)               r17.0<2>:hf   r94.0<4;1,0>:ub                 
        mov (8|M0)               r29.0<2>:hf   r100.0<4;1,0>:ub                 {I@2}
        mov (8|M0)               r57.0<2>:hf   r101.0<4;1,0>:ub                 {I@1}
        mov (8|M0)               r57.1<2>:uw   r29.0<2;1,0>:uw                  {A@1}
        mov (8|M0)               r29.0<2>:hf   r95.0<4;1,0>:ub                  {I@1}
        mov (8|M0)               r29.1<2>:uw   r17.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r17.0<4>:ub   r125.3<4;1,0>:ub                
        and (8|M0)               r113.0<1>:d   r113.0<1;1,0>:d   252645135:d              
        mov (8|M0)               r13.0<2>:hf   r17.0<4;1,0>:ub                  {I@2}
        mov (8|M0)               r15.0<2>:hf   r42.0<4;1,0>:ub                 
        mov (8|M0)               r33.1<2>:uw   r13.0<2;1,0>:uw                  {F@2}
        mov (8|M0)               r13.0<4>:ub   r113.1<4;1,0>:ub                 {I@2}
        mov (8|M0)               r20.0<2>:hf   r113.0<4;1,0>:ub                
        mov (8|M0)               r126.0<2>:hf  r13.0<4;1,0>:ub                  {I@1}
        mov (8|M0)               r31.1<2>:uw   r15.0<2;1,0>:uw                  {F@3}
        mov (8|M0)               r15.0<4>:ub   r123.2<4;1,0>:ub                
        mov (8|M0)               r20.1<2>:uw   r126.0<2;1,0>:uw                 {F@1}
        mov (8|M0)               r126.0<4>:ub  r113.3<4;1,0>:ub                
        and (8|M0)               r13.0<1>:d    r118.0<1;1,0>:d   252645135:d              
        mov (8|M0)               r35.0<2>:hf   r15.0<4;1,0>:ub                  {I@4}
        mov (8|M0)               r125.0<2>:hf  r126.0<4;1,0>:ub                 {I@2}
        mov (8|M0)               r35.1<2>:uw   r127.0<2;1,0>:uw                 {F@2}
        mov (8|M0)               r127.0<4>:ub  r113.2<4;1,0>:ub                
(W)     shl (1|M0)               r95.0<1>:d    r3.2<0;1,0>:d     9:w               {Compacted}
        mov (8|M0)               r21.0<2>:hf   r127.0<4;1,0>:ub                 {I@2}
        mov (8|M0)               r21.1<2>:uw   r125.0<2;1,0>:uw                 {A@1}
        mov (8|M0)               r125.0<4>:ub  r13.1<4;1,0>:ub                 
        mov (8|M0)               r22.0<2>:hf   r13.0<4;1,0>:ub                 
        mov (8|M0)               r124.0<2>:hf  r125.0<4;1,0>:ub                 {I@1}
        mov (8|M0)               r116.0<1>:f   r40.0<1;1,0>:ud                  {Compacted}
        mov (8|M0)               r22.1<2>:uw   r124.0<2;1,0>:uw                 {F@2}
        mov (8|M0)               r124.0<4>:ub  r13.2<4;1,0>:ub                 
(W)     shl (1|M0)               r94.0<1>:d    r36.0<0;1,0>:d    2:w               {Compacted,$5.dst}
        and (8|M0)               r37.0<1>:d    r37.0<1;1,0>:d    252645135:d              
        and (8|M0)               r38.0<1>:d    r38.0<1;1,0>:d    252645135:d              
        mov (8|M0)               r42.0<1>:f    r39.0<1;1,0>:ud                  {Compacted}
        and (8|M0)               r126.0<1>:d   r14.0<1;1,0>:d    252645135:d              
        mov (8|M0)               r23.0<2>:hf   r124.0<4;1,0>:ub                 {I@5}
(W)     add (1|M0)               r3.4<1>:d     r94.0<0;1,0>:d    r95.0<0;1,0>:d   {Compacted,I@4}
        and (8|M0)               r39.0<1>:d    r12.0<1;1,0>:d    252645135:d               {F@2}
        and (8|M0)               r124.0<1>:d   r119.0<1;1,0>:d   252645135:d               {F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        mul (8|M0)               r102.0<1>:f   acc1.0<1;1,0>:f   r116.0<1;1,0>:f  {Compacted}
        mov (8|M0)               r110.0<4>:ub  r37.1<4;1,0>:ub                  {I@7}
        mov (8|M0)               r113.0<4>:ub  r38.1<4;1,0>:ub                  {I@7}
        mov (8|M0)               r111.0<4>:ub  r38.3<4;1,0>:ub                 
        mul (8|M0)               r101.0<1>:f   -acc0.0<1;1,0>:f  r42.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r121.0<4>:ub  r126.2<4;1,0>:ub                 {I@7}
        mov (8|M0)               r120.0<4>:ub  r126.3<4;1,0>:ub                
(W)     mov (1|M0)               r93.0<1>:ud   r3.4<0;1,0>:ud                   {I@7}
        mov (8|M0)               r114.0<4>:ub  r39.3<4;1,0>:ub                  {I@7}
        mov (8|M0)               r119.0<4>:ub  r124.1<4;1,0>:ub                 {I@7}
        mov (8|M0)               r118.0<4>:ub  r124.2<4;1,0>:ub                
        mov (8|M0)               r117.0<4>:ub  r124.3<4;1,0>:ub                
        mov (8|M0)               r116.0<4>:ub  r39.1<4;1,0>:ub                  {F@2}
        mov (8|M0)               r115.0<4>:ub  r39.2<4;1,0>:ub                 
        mov (8|M0)               r123.0<4>:ub  r13.3<4;1,0>:ub                 
        mov (8|M0)               r112.0<4>:ub  r38.2<4;1,0>:ub                 
        mov (8|M0)               r25.0<2>:hf   r121.0<4;1,0>:ub                 {I@7}
(W)     add (1|M0)               r41.0<1>:ud   r93.0<0;1,0>:ud   0x80:uw              {I@7}
        mov (8|M0)               r27.0<2>:hf   r118.0<4;1,0>:ub                 {I@7}
        mov (8|M0)               r13.0<2>:hf   r115.0<4;1,0>:ub                 {A@3}
        mov (8|M0)               r121.0<2>:hf  r120.0<4;1,0>:ub                
        mov (8|M0)               r118.0<2>:hf  r116.0<4;1,0>:ub                
        mov (8|M0)               r115.0<2>:hf  r111.0<4;1,0>:ub                
        mov (8|M0)               r120.0<2>:hf  r119.0<4;1,0>:ub                
        mov (8|M0)               r116.0<2>:hf  r113.0<4;1,0>:ub                
        mov (8|M0)               r119.0<2>:hf  r117.0<4;1,0>:ub                
        mov (8|M0)               r117.0<2>:hf  r114.0<4;1,0>:ub                
        mov (8|M0)               r114.0<2>:hf  r110.0<4;1,0>:ub                
        mov (8|M0)               r16.0<2>:hf   r37.0<4;1,0>:ub                 
        mov (8|M0)               r14.0<2>:hf   r38.0<4;1,0>:ub                 
        mov (8|M0)               r12.0<2>:hf   r39.0<4;1,0>:ub                 
        mov (8|M0)               r26.0<2>:hf   r124.0<4;1,0>:ub                
        mov (8|M0)               r15.0<2>:hf   r112.0<4;1,0>:ub                 {I@2}
        mov (8|M0)               r25.1<2>:uw   r121.0<2;1,0>:uw                
        mov (8|M0)               r27.1<2>:uw   r119.0<2;1,0>:uw                 {F@7}
        mov (8|M0)               r13.1<2>:uw   r117.0<2;1,0>:uw                 {F@7}
        mov (8|M0)               r16.1<2>:uw   r114.0<2;1,0>:uw                 {A@5}
        mov (8|M0)               r14.1<2>:uw   r116.0<2;1,0>:uw                 {F@4}
        mov (8|M0)               r12.1<2>:uw   r118.0<2;1,0>:uw                 {F@3}
        mov (8|M0)               r26.1<2>:uw   r120.0<2;1,0>:uw                 {F@2}
(W)     send.ugm (1|M0)          r118     r41     null:0  a0.0        0x2240E500           {ExBSO,A@1,$10} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        mov (8|M0)               r15.1<2>:uw   r115.0<2;1,0>:uw                 {F@1}
(W)     send.ugm (1|M0)          r114     r93     null:0  a0.0        0x2240E500           {ExBSO,A@1,$12} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     add3 (1|M0)              r98.0<1>:d    r94.0<0;0>:d      r95.0<0;0>:d      256:w              
        mov (8|M0)               r109.0<4>:ub  r37.2<4;1,0>:ub                 
        mov (8|M0)               r108.0<4>:ub  r37.3<4;1,0>:ub                 
        mov (8|M0)               r111.0<2>:hf  r105.0<4;1,0>:ub                
        mov (8|M0)               r112.0<2>:hf  r107.0<4;1,0>:ub                
        sync.nop                             null                             {Compacted,$11.dst}
(W)     add (1|M0)               r40.0<1>:ud   r98.0<0;1,0>:ud   0x80:uw              {I@3}
        mov (8|M0)               r19.0<2>:hf   r106.0<4;1,0>:ub                
        mov (8|M0)               r17.0<2>:hf   r109.0<4;1,0>:ub                 {I@3}
        mov (8|M0)               r113.0<2>:hf  r108.0<4;1,0>:ub                 {I@2}
(W)     send.ugm (1|M0)          r105     r98     null:0  a0.0        0x2240E500           {ExBSO,A@1,$14} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        mov (8|M0)               r18.1<2>:uw   r112.0<2;1,0>:uw                
        mov (8|M0)               r19.1<2>:uw   r111.0<2;1,0>:uw                
(W)     send.ugm (1|M0)          r109     r40     null:0  a0.0        0x2240E500           {ExBSO,A@1,$15} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        mov (8|M0)               r17.1<2>:uw   r113.0<2;1,0>:uw                
(W)     mov (8|M0)               r113.0<1>:f   7.826805e-03:f                               {I@1}
        mov (8|M0)               r122.0<4>:ub  r126.1<4;1,0>:ub                
        sync.nop                             null                             {Compacted,$12.src}
        mov (8|M0)               r93.0<1>:f    r113.0<0;1,0>:f                  {Compacted,F@1}
        mov (8|M0)               r94.0<1>:d    r113.1<0;1,0>:d                 
        mov (8|M0)               r95.0<1>:d    r113.2<0;1,0>:d                 
        mov (8|M0)               r96.0<1>:d    r113.3<0;1,0>:d                 
        mov (8|M0)               r97.0<1>:d    r113.4<0;1,0>:d                 
        mov (8|M0)               r98.0<1>:d    r113.5<0;1,0>:d                  {$14.src}
        mov (8|M0)               r99.0<1>:d    r113.6<0;1,0>:d                 
        mov (8|M0)               r100.0<1>:d   r113.7<0;1,0>:d                 
        mov (8|M0)               r123.0<2>:hf  r123.0<4;1,0>:ub                
        mov (8|M0)               r122.0<2>:hf  r122.0<4;1,0>:ub                 {I@7}
        mov (8|M0)               r24.0<2>:hf   r126.0<4;1,0>:ub                
        mov (8|M0)               r23.1<2>:uw   r123.0<2;1,0>:uw                 {F@3}
        mov (8|M0)               r24.1<2>:uw   r122.0<2;1,0>:uw                 {A@1}
        sync.nop                             null                             {Compacted,A@3}
        sync.nop                             null                             {Compacted,$12.dst}
        sync.nop                             null                             {Compacted,$15.src}
        dpas.8x8 (8|M0)          r36:f         null:f            r93:hf            r114.0:hf        {$10}
        mov (8|M0)               r93.0<1>:f    r113.0<0;1,0>:f                  {Compacted,$10.src}
        mov (8|M0)               r94.0<1>:d    r113.1<0;1,0>:d                 
        mov (8|M0)               r95.0<1>:d    r113.2<0;1,0>:d                 
        mov (8|M0)               r96.0<1>:d    r113.3<0;1,0>:d                 
        mov (8|M0)               r97.0<1>:d    r113.4<0;1,0>:d                 
        mov (8|M0)               r98.0<1>:d    r113.5<0;1,0>:d                 
        mov (8|M0)               r99.0<1>:d    r113.6<0;1,0>:d                 
        mov (8|M0)               r100.0<1>:d   r113.7<0;1,0>:d                 
        sync.nop                             null                             {Compacted,A@1}
        sync.allwr                           ($10,$14,$15)                
        dpas.8x8 (8|M0)          r36:f         r36:f             r93:hf            r105.0:hf        {Atomic}
        dpas.8x8 (8|M0)          r93:f         null:f            r52:hf            r114.0:hf        {$14}
        dpas.8x8 (8|M0)          r93:f         r93:f             r28:hf            r105.0:hf        {$14}
        mad (8|M0)               acc0.0<1>:f   r4.0<1;0>:f       r104.0<1;0>:f     r93.0<1>:f       {Compacted,$14.dst}
        mad (8|M0)               acc1.0<1>:f   r5.0<1;0>:f       r104.0<1;0>:f     r94.0<1>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   r6.0<1;0>:f       r104.0<1;0>:f     r95.0<1>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r7.0<1;0>:f       r104.0<1;0>:f     r96.0<1>:f       {Compacted}
        mad (8|M0)               r123.0<1>:f   r8.0<1;0>:f       r104.0<1;0>:f     r97.0<1>:f       {Compacted}
        mad (8|M0)               r122.0<1>:f   r9.0<1;0>:f       r104.0<1;0>:f     r98.0<1>:f       {Compacted}
        mad (8|M0)               r113.0<1>:f   r10.0<1;0>:f      r104.0<1;0>:f     r99.0<1>:f       {Compacted}
        mad (8|M0)               r93.0<1>:f    r11.0<1;0>:f      r104.0<1;0>:f     r100.0<1>:f      {Compacted}
        mad (8|M0)               r4.0<1>:f     acc0.0<1;0>:f     r103.0<1;0>:f     r36.0<1>:f      
        mad (8|M0)               r5.0<1>:f     acc1.0<1;0>:f     r103.0<1;0>:f     r37.0<1>:f      
        mad (8|M0)               r6.0<1>:f     acc2.0<1;0>:f     r103.0<1;0>:f     r38.0<1>:f      
        mad (8|M0)               r7.0<1>:f     acc3.0<1;0>:f     r103.0<1;0>:f     r39.0<1>:f      
        mad (8|M0)               r8.0<1>:f     r123.0<1;0>:f     r103.0<1;0>:f     r40.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r9.0<1>:f     r122.0<1;0>:f     r103.0<1;0>:f     r41.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r10.0<1>:f    r113.0<1;0>:f     r103.0<1;0>:f     r42.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r11.0<1>:f    r93.0<1;0>:f      r103.0<1;0>:f     r43.0<1>:f       {Compacted,F@7}
        sync.nop                             null                             {Compacted,F@1}
        dpas.8x8 (8|M0)          r93:f         null:f            r20:hf            r114.0:hf        {$3}
        dpas.8x8 (8|M0)          r93:f         r93:f             r12:hf            r105.0:hf        {$3}
        mad (8|M0)               acc0.0<1>:f   r44.0<1;0>:f      r102.0<1;0>:f     r93.0<1>:f       {Compacted,$3.dst}
        mad (8|M0)               acc1.0<1>:f   r45.0<1;0>:f      r102.0<1;0>:f     r94.0<1>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   r46.0<1;0>:f      r102.0<1;0>:f     r95.0<1>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r47.0<1;0>:f      r102.0<1;0>:f     r96.0<1>:f       {Compacted}
        mad (8|M0)               r114.0<1>:f   r48.0<1;0>:f      r102.0<1;0>:f     r97.0<1>:f       {Compacted}
        mad (8|M0)               r113.0<1>:f   r49.0<1;0>:f      r102.0<1;0>:f     r98.0<1>:f       {Compacted}
        mad (8|M0)               r112.0<1>:f   r50.0<1;0>:f      r102.0<1;0>:f     r99.0<1>:f       {Compacted}
        mad (8|M0)               r124.0<1>:f   r51.0<1;0>:f      r102.0<1;0>:f     r100.0<1>:f      {Compacted}
        mad (8|M0)               r44.0<1>:f    acc0.0<1;0>:f     r101.0<1;0>:f     r36.0<1>:f      
        mad (8|M0)               r45.0<1>:f    acc1.0<1;0>:f     r101.0<1;0>:f     r37.0<1>:f      
        mad (8|M0)               r46.0<1>:f    acc2.0<1;0>:f     r101.0<1;0>:f     r38.0<1>:f      
        mad (8|M0)               r47.0<1>:f    acc3.0<1;0>:f     r101.0<1;0>:f     r39.0<1>:f      
        mad (8|M0)               r48.0<1>:f    r114.0<1;0>:f     r101.0<1;0>:f     r40.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r49.0<1>:f    r113.0<1;0>:f     r101.0<1;0>:f     r41.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r50.0<1>:f    r112.0<1;0>:f     r101.0<1;0>:f     r42.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r51.0<1>:f    r124.0<1;0>:f     r101.0<1;0>:f     r43.0<1>:f       {Compacted,F@7}
(~f0.0) goto (8|M0)                          L9192                  L9192                
L7368:
(W)     send.dc0 (16|M0)         r94      r92     null:0  0x0            0x021C0008           {$7} // wr:1h+0, rd:1; hword scratch block read x1
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
(W)     mov (8|M0)               r113.0<1>:d   1006648320:d                               {F@3}
        mov (8|M0)               r93.0<1>:d    r113.0<0;1,0>:d                  {I@1}
        mov (8|M0)               r95.0<1>:d    r113.2<0;1,0>:d                 
        mov (8|M0)               r96.0<1>:d    r113.3<0;1,0>:d                 
        mov (8|M0)               r98.0<1>:d    r113.5<0;1,0>:d                 
        mov (8|M0)               r99.0<1>:d    r113.6<0;1,0>:d                 
        mov (8|M0)               r100.0<1>:d   r113.7<0;1,0>:d                 
(W)     add (1|M0)               r41.0<1>:d    r3.4<0;1,0>:d     r94.0<0;1,0>:d   {Compacted,$7.dst}
(W)     add3 (1|M0)              r97.0<1>:d    r3.4<0;0>:d       r94.0<0;0>:d      256:w              
(W)     add (1|M0)               r39.0<1>:ud   r41.0<0;1,0>:ud   0x80:uw              {I@2}
(W)     send.ugm (1|M0)          r114     r41     null:0  a0.0        0x2240E500           {ExBSO,$8} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r118     r39     null:0  a0.0        0x2240E500           {ExBSO,A@1,$13} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     add (1|M0)               r38.0<1>:ud   r97.0<0;1,0>:ud   0x80:uw             
(W)     send.ugm (1|M0)          r105     r97     null:0  a0.0        0x2240E500           {ExBSO,$5} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r109     r38     null:0  a0.0        0x2240E500           {ExBSO,A@1,$6} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        mov (8|M0)               r94.0<1>:d    r113.1<0;1,0>:d                 
        mov (8|M0)               r97.0<1>:d    r113.4<0;1,0>:d                  {$5.src}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$13.dst}
        sync.nop                             null                             {Compacted,$6.src}
        dpas.8x8 (8|M0)          r36:f         null:f            r93:hf            r114.0:hf        {$8}
        mov (8|M0)               r93.0<1>:d    r113.0<0;1,0>:d                  {$8.src}
        mov (8|M0)               r94.0<1>:d    r113.1<0;1,0>:d                 
        mov (8|M0)               r95.0<1>:d    r113.2<0;1,0>:d                 
        mov (8|M0)               r96.0<1>:d    r113.3<0;1,0>:d                 
        mov (8|M0)               r97.0<1>:d    r113.4<0;1,0>:d                 
        mov (8|M0)               r98.0<1>:d    r113.5<0;1,0>:d                 
        mov (8|M0)               r99.0<1>:d    r113.6<0;1,0>:d                 
        mov (8|M0)               r100.0<1>:d   r113.7<0;1,0>:d                 
        sync.nop                             null                             {Compacted,A@1}
        sync.allwr                           ($5,$6,$8)                
        dpas.8x8 (8|M0)          r36:f         r36:f             r93:hf            r105.0:hf        {Atomic}
        dpas.8x8 (8|M0)          r93:f         null:f            r52:hf            r114.0:hf        {$5}
        dpas.8x8 (8|M0)          r93:f         r93:f             r28:hf            r105.0:hf        {$5}
        mad (8|M0)               acc0.0<1>:f   r60.0<1;0>:f      r104.0<1;0>:f     r93.0<1>:f       {Compacted,$5.dst}
        mad (8|M0)               acc1.0<1>:f   r61.0<1;0>:f      r104.0<1;0>:f     r94.0<1>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   r62.0<1;0>:f      r104.0<1;0>:f     r95.0<1>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r63.0<1;0>:f      r104.0<1;0>:f     r96.0<1>:f       {Compacted}
        mad (8|M0)               r123.0<1>:f   r64.0<1;0>:f      r104.0<1;0>:f     r97.0<1>:f       {Compacted}
        mad (8|M0)               r122.0<1>:f   r65.0<1;0>:f      r104.0<1;0>:f     r98.0<1>:f       {Compacted}
        mad (8|M0)               r113.0<1>:f   r66.0<1;0>:f      r104.0<1;0>:f     r99.0<1>:f       {Compacted}
        mad (8|M0)               r93.0<1>:f    r67.0<1;0>:f      r104.0<1;0>:f     r100.0<1>:f      {Compacted}
        mad (8|M0)               r60.0<1>:f    acc0.0<1;0>:f     r103.0<1;0>:f     r36.0<1>:f      
        mad (8|M0)               r61.0<1>:f    acc1.0<1;0>:f     r103.0<1;0>:f     r37.0<1>:f      
        mad (8|M0)               r62.0<1>:f    acc2.0<1;0>:f     r103.0<1;0>:f     r38.0<1>:f      
        mad (8|M0)               r63.0<1>:f    acc3.0<1;0>:f     r103.0<1;0>:f     r39.0<1>:f      
        mad (8|M0)               r64.0<1>:f    r123.0<1;0>:f     r103.0<1;0>:f     r40.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r65.0<1>:f    r122.0<1;0>:f     r103.0<1;0>:f     r41.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r66.0<1>:f    r113.0<1;0>:f     r103.0<1;0>:f     r42.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r67.0<1>:f    r93.0<1;0>:f      r103.0<1;0>:f     r43.0<1>:f       {Compacted,F@7}
        sync.nop                             null                             {Compacted,F@1}
        dpas.8x8 (8|M0)          r93:f         null:f            r20:hf            r114.0:hf        {$2}
        dpas.8x8 (8|M0)          r93:f         r93:f             r12:hf            r105.0:hf        {$2}
        mad (8|M0)               acc0.0<1>:f   r68.0<1;0>:f      r102.0<1;0>:f     r93.0<1>:f       {Compacted,$2.dst}
        mad (8|M0)               acc1.0<1>:f   r69.0<1;0>:f      r102.0<1;0>:f     r94.0<1>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   r70.0<1;0>:f      r102.0<1;0>:f     r95.0<1>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r71.0<1;0>:f      r102.0<1;0>:f     r96.0<1>:f       {Compacted}
        mad (8|M0)               r107.0<1>:f   r72.0<1;0>:f      r102.0<1;0>:f     r97.0<1>:f       {Compacted}
        mad (8|M0)               r106.0<1>:f   r73.0<1;0>:f      r102.0<1;0>:f     r98.0<1>:f       {Compacted}
        mad (8|M0)               r105.0<1>:f   r74.0<1;0>:f      r102.0<1;0>:f     r99.0<1>:f       {Compacted}
        mad (8|M0)               r123.0<1>:f   r75.0<1;0>:f      r102.0<1;0>:f     r100.0<1>:f      {Compacted}
        mad (8|M0)               r68.0<1>:f    acc0.0<1;0>:f     r101.0<1;0>:f     r36.0<1>:f      
        mad (8|M0)               r69.0<1>:f    acc1.0<1;0>:f     r101.0<1;0>:f     r37.0<1>:f      
        mad (8|M0)               r70.0<1>:f    acc2.0<1;0>:f     r101.0<1;0>:f     r38.0<1>:f      
        mad (8|M0)               r71.0<1>:f    acc3.0<1;0>:f     r101.0<1;0>:f     r39.0<1>:f      
        mad (8|M0)               r72.0<1>:f    r107.0<1;0>:f     r101.0<1;0>:f     r40.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r73.0<1>:f    r106.0<1;0>:f     r101.0<1;0>:f     r41.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r74.0<1>:f    r105.0<1;0>:f     r101.0<1;0>:f     r42.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r75.0<1>:f    r123.0<1;0>:f     r101.0<1;0>:f     r43.0<1>:f       {Compacted,F@7}
(~f1.1) goto (8|M0)                          L9192                  L9192                
L8280:
(W)     send.dc0 (16|M0)         r93      r92     null:0  0x0            0x021C0009           {$12} // wr:1h+0, rd:1; hword scratch block read x1
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
(W)     mov (8|M0)               r113.0<1>:d   1006648320:d                              
        mov (8|M0)               r94.0<1>:d    r113.1<0;1,0>:d                  {I@1}
        mov (8|M0)               r95.0<1>:d    r113.2<0;1,0>:d                 
        mov (8|M0)               r97.0<1>:d    r113.4<0;1,0>:d                 
        mov (8|M0)               r98.0<1>:d    r113.5<0;1,0>:d                 
        mov (8|M0)               r99.0<1>:d    r113.6<0;1,0>:d                 
        mov (8|M0)               r100.0<1>:d   r113.7<0;1,0>:d                 
        sync.nop                             null                             {Compacted,$12.dst}
(W)     add (1|M0)               r40.0<1>:d    r3.4<0;1,0>:d     r93.0<0;1,0>:d   {Compacted,F@4}
(W)     add3 (1|M0)              r96.0<1>:d    r3.4<0;0>:d       r93.0<0;0>:d      256:w              
(W)     add (1|M0)               r37.0<1>:ud   r40.0<0;1,0>:ud   0x80:uw              {I@2}
(W)     send.ugm (1|M0)          r114     r40     null:0  a0.0        0x2240E500           {ExBSO,$15} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r118     r37     null:0  a0.0        0x2240E500           {ExBSO,A@1,$10} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     add (1|M0)               r36.0<1>:ud   r96.0<0;1,0>:ud   0x80:uw             
        sync.nop                             null                             {Compacted,F@2}
(W)     send.ugm (1|M0)          r105     r96     null:0  a0.0        0x2240E500           {ExBSO,$14} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r109     r36     null:0  a0.0        0x2240E500           {ExBSO,A@1,$0} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        mov (8|M0)               r93.0<1>:d    r113.0<0;1,0>:d                 
        mov (8|M0)               r96.0<1>:d    r113.3<0;1,0>:d                  {$14.src}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$10.dst}
        sync.nop                             null                             {Compacted,$0.src}
        dpas.8x8 (8|M0)          r36:f         null:f            r93:hf            r114.0:hf        {$15}
        mov (8|M0)               r93.0<1>:d    r113.0<0;1,0>:d                  {$15.src}
        mov (8|M0)               r94.0<1>:d    r113.1<0;1,0>:d                 
        mov (8|M0)               r95.0<1>:d    r113.2<0;1,0>:d                 
        mov (8|M0)               r96.0<1>:d    r113.3<0;1,0>:d                 
        mov (8|M0)               r97.0<1>:d    r113.4<0;1,0>:d                 
        mov (8|M0)               r98.0<1>:d    r113.5<0;1,0>:d                 
        mov (8|M0)               r99.0<1>:d    r113.6<0;1,0>:d                 
        mov (8|M0)               r100.0<1>:d   r113.7<0;1,0>:d                 
        sync.nop                             null                             {Compacted,A@1}
        sync.allwr                           ($0,$14,$15)                
        dpas.8x8 (8|M0)          r36:f         r36:f             r93:hf            r105.0:hf        {Atomic}
        dpas.8x8 (8|M0)          r93:f         null:f            r52:hf            r114.0:hf        {$14}
        dpas.8x8 (8|M0)          r93:f         r93:f             r28:hf            r105.0:hf        {$14}
        mad (8|M0)               acc0.0<1>:f   r76.0<1;0>:f      r104.0<1;0>:f     r93.0<1>:f       {Compacted,$14.dst}
        mad (8|M0)               acc1.0<1>:f   r77.0<1;0>:f      r104.0<1;0>:f     r94.0<1>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   r78.0<1;0>:f      r104.0<1;0>:f     r95.0<1>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r79.0<1;0>:f      r104.0<1;0>:f     r96.0<1>:f       {Compacted}
        mad (8|M0)               r31.0<1>:f    r80.0<1;0>:f      r104.0<1;0>:f     r97.0<1>:f       {Compacted}
        mad (8|M0)               r30.0<1>:f    r81.0<1;0>:f      r104.0<1;0>:f     r98.0<1>:f       {Compacted}
        mad (8|M0)               r29.0<1>:f    r82.0<1;0>:f      r104.0<1;0>:f     r99.0<1>:f       {Compacted}
        mad (8|M0)               r122.0<1>:f   r83.0<1;0>:f      r104.0<1;0>:f     r100.0<1>:f      {Compacted}
        mad (8|M0)               r76.0<1>:f    acc0.0<1;0>:f     r103.0<1;0>:f     r36.0<1>:f      
        mad (8|M0)               r77.0<1>:f    acc1.0<1;0>:f     r103.0<1;0>:f     r37.0<1>:f      
        mad (8|M0)               r78.0<1>:f    acc2.0<1;0>:f     r103.0<1;0>:f     r38.0<1>:f      
        mad (8|M0)               r79.0<1>:f    acc3.0<1;0>:f     r103.0<1;0>:f     r39.0<1>:f      
        mad (8|M0)               r80.0<1>:f    r31.0<1;0>:f      r103.0<1;0>:f     r40.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r81.0<1>:f    r30.0<1;0>:f      r103.0<1;0>:f     r41.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r82.0<1>:f    r29.0<1;0>:f      r103.0<1;0>:f     r42.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r83.0<1>:f    r122.0<1;0>:f     r103.0<1;0>:f     r43.0<1>:f       {Compacted,F@7}
        sync.nop                             null                             {Compacted,F@2}
        dpas.8x8 (8|M0)          r28:f         null:f            r20:hf            r114.0:hf        {$3}
        dpas.8x8 (8|M0)          r28:f         r28:f             r12:hf            r105.0:hf        {$3}
        mad (8|M0)               acc0.0<1>:f   r84.0<1;0>:f      r102.0<1;0>:f     r28.0<1>:f       {Compacted,$3.dst}
        mad (8|M0)               acc1.0<1>:f   r85.0<1;0>:f      r102.0<1;0>:f     r29.0<1>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   r86.0<1;0>:f      r102.0<1;0>:f     r30.0<1>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r87.0<1;0>:f      r102.0<1;0>:f     r31.0<1>:f       {Compacted}
        mad (8|M0)               r109.0<1>:f   r88.0<1;0>:f      r102.0<1;0>:f     r32.0<1>:f       {Compacted}
        mad (8|M0)               r108.0<1>:f   r89.0<1;0>:f      r102.0<1;0>:f     r33.0<1>:f       {Compacted}
        mad (8|M0)               r107.0<1>:f   r90.0<1;0>:f      r102.0<1;0>:f     r34.0<1>:f       {Compacted}
        mad (8|M0)               r104.0<1>:f   r91.0<1;0>:f      r102.0<1;0>:f     r35.0<1>:f       {Compacted}
        mad (8|M0)               r84.0<1>:f    acc0.0<1;0>:f     r101.0<1;0>:f     r36.0<1>:f      
        mad (8|M0)               r85.0<1>:f    acc1.0<1;0>:f     r101.0<1;0>:f     r37.0<1>:f      
        mad (8|M0)               r86.0<1>:f    acc2.0<1;0>:f     r101.0<1;0>:f     r38.0<1>:f      
        mad (8|M0)               r87.0<1>:f    acc3.0<1;0>:f     r101.0<1;0>:f     r39.0<1>:f      
        mad (8|M0)               r88.0<1>:f    r109.0<1;0>:f     r101.0<1;0>:f     r40.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r89.0<1>:f    r108.0<1;0>:f     r101.0<1;0>:f     r41.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r90.0<1>:f    r107.0<1;0>:f     r101.0<1;0>:f     r42.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r91.0<1>:f    r104.0<1;0>:f     r101.0<1;0>:f     r43.0<1>:f       {Compacted,F@7}
L9192:
        join (8|M0)                          L9280                                
L9208:
(W)     send.dc0 (16|M0)         r22      r92     null:0  0x0            0x021C0005           {$7} // wr:1h+0, rd:1; hword scratch block read x1
(W)     add (1|M0)               r3.2<1>:d     r3.2<0;1,0>:d     1:w              
        sync.nop                             null                             {Compacted,$7.dst}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r3.2<0;1,0>:ud    r22.0<0;1,0>:ud  {I@1}
(f1.0)  goto.b (8|M0)                        L9280                  L2112                
L9280:
        join (8|M0)                          L16024                                
L9296:
        sync.nop                             null                             {Compacted,$7.dst}
(W)     send.dc0 (16|M0)         r21      r92     null:0  0x0            0x021C0004           {$1} // wr:1h+0, rd:1; hword scratch block read x1
(W)     shr (1|M0)               r97.0<1>:ud   r21.0<0;1,0>:ud   3:w               {$1.dst}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r97.0<0;1,0>:d    0:w               {I@1}
(f0.1)  goto (8|M0)                          L16024                  L16024                
L9368:
        sync.nop                             null                             {Compacted,$3.src}
(W)     send.dc0 (16|M0)         r52      r92     null:0  0x0            0x024C2000           {$4} // wr:1h+0, rd:4; hword scratch block read x4
(W)     mov (8|M0)               r96.0<1>:w    0x76543210:v                               {$15.src}
(W)     mov (1|M0)               a0.0<1>:ud    r3.3<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$4.dst}
(W)     mul (1|M0)               acc0.0<1>:d   r52.0<0;1,0>:d    r2.12<0;1,0>:uw  {Compacted,A@7}
(W)     mach (1|M0)              r23.0<1>:d    r52.0<0;1,0>:d    r2.6<0;1,0>:d    {Compacted}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r54.0<0;1,0>:d    r53.0<0;1,0>:d  
        add3 (8|M0)              acc0.0<1>:d   r23.0<0;0>:d      r96.0<1;0>:uw     r53.0<0>:d       {I@2}
        sync.nop                             null                             {Compacted,$14.dst}
        shl (8|M0)               r12.0<1>:d    acc0.0<1;1,0>:d   2:w               {$10.src}
        sync.nop                             null                             {Compacted,$11.src}
        send.ugm (8|M0)          r100     r12     null:0  a0.0        0x22100500           {ExBSO,A@1,$10} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (4|M0)               r103.0<1>:f   r100.0<1;1,0>:f                  {$10.dst}
(W)     mov (4|M0)               r13.0<1>:d    r100.4<1;1,0>:d                 
(f0.0)  goto (8|M0)                          L11568                  L11568                
L9576:
(W)     mul (1|M0)               acc0.0<1>:d   r103.0<0;1,0>:d   r2.10<0;1,0>:uw  {Compacted,F@1}
(W)     mov (8|M0)               r15.0<1>:f    r55.0<1;1,0>:f                   {Compacted}
(W)     mach (1|M0)              r16.0<1>:d    r103.0<0;1,0>:d   r2.5<0;1,0>:d    {Compacted,$15.dst}
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r15.0<0;1,0>:ud   0x1:uw              {F@1}
(W)     add (1|M0)               r34.0<1>:d    r3.7<0;1,0>:d     r16.0<0;1,0>:d   {Compacted,I@3}
        mov (8|M0)               r122.0<1>:f   r4.0<1;1,0>:f                    {Compacted}
(W)     shl (1|M0)               r22.0<1>:d    r34.0<0;1,0>:d    2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r22     r122:1  a0.0        0x2200B704           {ExBSO,A@1,$14} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f1.0) goto (8|M0)                          L10576                  L10576                
L9688:
(W)     mul (1|M0)               acc0.0<1>:d   r103.1<0;1,0>:d   r2.10<0;1,0>:uw 
(W)     mov (8|M0)               r14.0<1>:f    r15.0<1;1,0>:f                   {Compacted}
(W)     mach (1|M0)              r33.0<1>:d    r103.1<0;1,0>:d   r2.5<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r14.0<0;1,0>:d    2:w               {F@1}
        sync.nop                             null                             {Compacted,$1.src}
(W)     add (1|M0)               r32.0<1>:d    r3.7<0;1,0>:d     r33.0<0;1,0>:d   {Compacted,I@3}
        mov (8|M0)               r121.0<1>:f   r5.0<1;1,0>:f                    {Compacted}
(W)     shl (1|M0)               r21.0<1>:d    r32.0<0;1,0>:d    2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r21     r121:1  a0.0        0x2200B704           {ExBSO,A@1,$10} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(f1.1)  goto (8|M0)                          L10576                  L10576                
L9824:
(W)     mul (1|M0)               acc0.0<1>:d   r103.2<0;1,0>:d   r2.10<0;1,0>:uw 
(W)     mov (8|M0)               r127.0<1>:f   r14.0<1;1,0>:f                   {Compacted}
(W)     mach (1|M0)              r31.0<1>:d    r103.2<0;1,0>:d   r2.5<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r127.0<0;1,0>:ud  0x3:uw              {F@1}
        sync.allrd                           ($4,$7)                
(W)     add (1|M0)               r30.0<1>:d    r3.7<0;1,0>:d     r31.0<0;1,0>:d   {Compacted,I@3}
        mov (8|M0)               r120.0<1>:f   r6.0<1;1,0>:f                    {Compacted}
(W)     shl (1|M0)               r20.0<1>:d    r30.0<0;1,0>:d    2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r20     r120:1  a0.0        0x2200B704           {ExBSO,A@1,$9} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f0.1) goto (8|M0)                          L10576                  L10576                
L9968:
(W)     mul (1|M0)               acc0.0<1>:d   r103.3<0;1,0>:d   r2.10<0;1,0>:uw 
(W)     mov (8|M0)               r126.0<1>:f   r14.0<1;1,0>:f                   {Compacted}
(W)     mach (1|M0)              r29.0<1>:d    r103.3<0;1,0>:d   r2.5<0;1,0>:d    {$1.dst}
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r126.0<0;1,0>:d   4:w               {F@1}
        sync.nop                             null                             {Compacted,$4.dst}
(W)     add (1|M0)               r28.0<1>:d    r3.7<0;1,0>:d     r29.0<0;1,0>:d   {Compacted,I@3}
        mov (8|M0)               r119.0<1>:f   r7.0<1;1,0>:f                    {Compacted}
(W)     shl (1|M0)               r19.0<1>:d    r28.0<0;1,0>:d    2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r19     r119:1  a0.0        0x2200B704           {ExBSO,A@1,$11} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(f0.0)  goto (8|M0)                          L10576                  L10576                
L10104:
(W)     mul (1|M0)               acc0.0<1>:d   r13.0<0;1,0>:d    r2.10<0;1,0>:uw  {Compacted}
(W)     mov (8|M0)               r125.0<1>:f   r14.0<1;1,0>:f                   {Compacted}
(W)     mach (1|M0)              r27.0<1>:d    r13.0<0;1,0>:d    r2.5<0;1,0>:d    {Compacted,$3.dst}
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r125.0<0;1,0>:ud  0x5:uw              {F@1}
(W)     add (1|M0)               r26.0<1>:d    r3.7<0;1,0>:d     r27.0<0;1,0>:d   {Compacted,I@3}
        mov (8|M0)               r118.0<1>:f   r8.0<1;1,0>:f                    {Compacted}
(W)     shl (1|M0)               r18.0<1>:d    r26.0<0;1,0>:d    2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r18     r118:1  a0.0        0x2200B704           {ExBSO,A@1,$13} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f1.1) goto (8|M0)                          L10576                  L10576                
L10216:
(W)     mul (1|M0)               acc0.0<1>:d   r13.1<0;1,0>:d    r2.10<0;1,0>:uw 
(W)     mov (8|M0)               r124.0<1>:f   r14.0<1;1,0>:f                   {Compacted}
(W)     mach (1|M0)              r25.0<1>:d    r13.1<0;1,0>:d    r2.5<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r124.0<0;1,0>:d   6:w               {F@1}
(W)     add (1|M0)               r24.0<1>:d    r3.7<0;1,0>:d     r25.0<0;1,0>:d   {Compacted,I@3}
        mov (8|M0)               r117.0<1>:f   r9.0<1;1,0>:f                    {Compacted}
(W)     shl (1|M0)               r17.0<1>:d    r24.0<0;1,0>:d    2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r17     r117:1  a0.0        0x2200B704           {ExBSO,A@1,$6} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(f0.1)  goto (8|M0)                          L10576                  L10576                
L10344:
(W)     mul (1|M0)               acc0.0<1>:d   r13.2<0;1,0>:d    r2.10<0;1,0>:uw 
(W)     mov (8|M0)               r123.0<1>:f   r14.0<1;1,0>:f                   {Compacted}
(W)     mach (1|M0)              r23.0<1>:d    r13.2<0;1,0>:d    r2.5<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r123.0<0;1,0>:ud  0x7:uw              {F@1}
        sync.nop                             null                             {Compacted,$14.src}
(W)     add (1|M0)               r22.0<1>:d    r3.7<0;1,0>:d     r23.0<0;1,0>:d   {Compacted,I@3}
        mov (8|M0)               r116.0<1>:f   r10.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r15.0<1>:d    r22.0<0;1,0>:d    2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r15     r116:1  a0.0        0x2200B704           {ExBSO,A@1,$8} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f0.0) goto (8|M0)                          L10576                  L10576                
L10480:
(W)     mul (1|M0)               acc0.0<1>:d   r13.3<0;1,0>:d    r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r21.0<1>:d    r13.3<0;1,0>:d    r2.5<0;1,0>:d    {$10.src}
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$9.src}
(W)     add (1|M0)               r20.0<1>:d    r3.7<0;1,0>:d     r21.0<0;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r115.0<1>:f   r11.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r14.0<1>:d    r20.0<0;1,0>:d    2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r14     r115:1  a0.0        0x2200B704           {ExBSO,A@1,$5} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
L10576:
        join (8|M0)                          L11568                                
L10592:
(W)     or (1|M0)                r2.0<1>:d     r3.7<0;1,0>:d     8:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$11.src}
(W)     add (1|M0)               r19.0<1>:d    r2.0<0;1,0>:d     r16.0<0;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r114.0<1>:f   r44.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r9.0<1>:d     r19.0<0;1,0>:d    2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r9      r114:1  a0.0        0x2200B704           {ExBSO,A@1,$2} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f1.0) goto (8|M0)                          L11568                  L11592                
L10680:
        sync.nop                             null                             {Compacted,$14.src}
(W)     send.dc0 (16|M0)         r122     r92     null:0  0x0            0x021C0003           {$12} // wr:1h+0, rd:1; hword scratch block read x1
(W)     mul (1|M0)               acc0.0<1>:d   r103.1<0;1,0>:d   r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r18.0<1>:d    r103.1<0;1,0>:d   r2.5<0;1,0>:d    {$13.src}
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$6.src}
(W)     add (1|M0)               r17.0<1>:d    r2.0<0;1,0>:d     r18.0<0;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r113.0<1>:f   r45.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r8.0<1>:d     r17.0<0;1,0>:d    2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r8      r113:1  a0.0        0x2200B704           {ExBSO,A@1,$0} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r122.0<0;1,0>:d   2:w               {$12.dst}
(f1.1)  goto (8|M0)                          L11568                  L11592                
L10832:
(W)     mul (1|M0)               acc0.0<1>:d   r103.2<0;1,0>:d   r2.10<0;1,0>:uw 
(W)     mov (8|M0)               r121.0<1>:f   r122.0<1;1,0>:f                  {Compacted,$10.src}
(W)     mach (1|M0)              r16.0<1>:d    r103.2<0;1,0>:d   r2.5<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r121.0<0;1,0>:ud  0x3:uw              {F@1}
        sync.nop                             null                             {Compacted,$8.src}
(W)     add (1|M0)               r15.0<1>:d    r2.0<0;1,0>:d     r16.0<0;1,0>:d   {Compacted,I@3}
        mov (8|M0)               r112.0<1>:f   r46.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r7.0<1>:d     r15.0<0;1,0>:d    2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r7      r112:1  a0.0        0x2200B704           {ExBSO,A@1,$15} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f1.0) goto (8|M0)                          L11568                  L11592                
L10968:
(W)     mul (1|M0)               acc0.0<1>:d   r103.3<0;1,0>:d   r2.10<0;1,0>:uw 
(W)     mov (8|M0)               r120.0<1>:f   r121.0<1;1,0>:f                  {Compacted,$9.src}
(W)     mach (1|M0)              r14.0<1>:d    r103.3<0;1,0>:d   r2.5<0;1,0>:d    {$5.src}
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r120.0<0;1,0>:d   4:w               {F@1}
(W)     add (1|M0)               r13.4<1>:d    r2.0<0;1,0>:d     r14.0<0;1,0>:d   {Compacted,I@3}
        mov (8|M0)               r111.0<1>:f   r47.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r6.0<1>:d     r13.4<0;1,0>:d    2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r6      r111:1  a0.0        0x2200B704           {ExBSO,A@1,$3} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(f0.1)  goto (8|M0)                          L11568                  L11592                
L11096:
(W)     mul (1|M0)               acc0.0<1>:d   r13.0<0;1,0>:d    r2.10<0;1,0>:uw  {Compacted}
(W)     mov (8|M0)               r119.0<1>:f   r120.0<1;1,0>:f                  {Compacted}
(W)     mach (1|M0)              r4.0<1>:d     r13.0<0;1,0>:d    r2.5<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r119.0<0;1,0>:ud  0x5:uw              {F@1}
(W)     add (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     r4.0<0;1,0>:d    {Compacted,I@3}
        mov (8|M0)               r110.0<1>:f   r48.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r5.0<1>:d     r2.1<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r5      r110:1  a0.0        0x2200B704           {ExBSO,A@1,$7} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f0.0) goto (8|M0)                          L11568                  L11592                
L11208:
(W)     mul (1|M0)               acc0.0<1>:d   r13.1<0;1,0>:d    r2.10<0;1,0>:uw 
(W)     mov (8|M0)               r118.0<1>:f   r119.0<1;1,0>:f                  {Compacted}
(W)     mach (1|M0)              r127.0<1>:d   r13.1<0;1,0>:d    r2.5<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r118.0<0;1,0>:d   6:w               {F@1}
(W)     add (1|M0)               r126.0<1>:d   r2.0<0;1,0>:d     r127.0<0;1,0>:d  {Compacted,I@3}
        mov (8|M0)               r109.0<1>:f   r49.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r4.0<1>:d     r126.0<0;1,0>:d   2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r4      r109:1  a0.0        0x2200B704           {ExBSO,A@1,$1} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(f1.1)  goto (8|M0)                          L11568                  L11592                
L11336:
(W)     mul (1|M0)               acc0.0<1>:d   r13.2<0;1,0>:d    r2.10<0;1,0>:uw 
(W)     mov (8|M0)               r117.0<1>:f   r118.0<1;1,0>:f                  {Compacted}
(W)     mach (1|M0)              r125.0<1>:d   r13.2<0;1,0>:d    r2.5<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r117.0<0;1,0>:ud  0x7:uw              {F@1}
(W)     add (1|M0)               r124.0<1>:d   r2.0<0;1,0>:d     r125.0<0;1,0>:d  {Compacted,I@3}
        mov (8|M0)               r108.0<1>:f   r50.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r127.0<1>:d   r124.0<0;1,0>:d   2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r127    r108:1  a0.0        0x2200B704           {ExBSO,A@1,$4} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f1.0) goto (8|M0)                          L11568                  L11592                
L11464:
(W)     mul (1|M0)               acc0.0<1>:d   r13.3<0;1,0>:d    r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r123.0<1>:d   r13.3<0;1,0>:d    r2.5<0;1,0>:d    {$1.src}
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r122.0<1>:d   r2.0<0;1,0>:d     r123.0<0;1,0>:d  {Compacted,I@2}
        mov (8|M0)               r43.0<1>:f    r51.0<1;1,0>:f                   {Compacted,$2.dst}
(W)     shl (1|M0)               r126.0<1>:d   r122.0<0;1,0>:d   2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r126    r43:1   a0.0        0x2200B704           {ExBSO,A@1,$14} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
        goto (8|M0)                          L11568                  L11592                
L11568:
        join (8|M0)                          L11592                                
L11584:
(W)     or (1|M0)                r2.0<1>:d     r3.7<0;1,0>:d     8:w               {Compacted}
L11592:
        join (8|M0)                          L16024                                
L11608:
        sync.nop                             null                             {Compacted,$8.src}
(W)     send.dc0 (16|M0)         r116     r92     null:0  0x0            0x021C0004           {$10} // wr:1h+0, rd:1; hword scratch block read x1
(W)     shr (1|M0)               r95.0<1>:ud   r116.0<0;1,0>:ud  3:w               {$10.dst}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r95.0<0;1,0>:d    1:w               {I@1}
(f0.1)  goto (8|M0)                          L16024                  L16024                
L11680:
(W)     mov (1|M0)               a0.0<1>:ud    r3.3<0;1,0>:d                    {A@1}
        add (8|M0)               r42.0<1>:d    r12.0<1;1,0>:d    32:w               {Compacted,$6.dst}
        sync.nop                             null                             {Compacted,$1.src}
        send.ugm (8|M0)          r31      r42     null:0  a0.0        0x22100500           {ExBSO,A@1,$9} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$9.dst}
(W)     send.dc0 (16|M0)         r41      r92     null:0  0x0            0x022C1001           {$11} // wr:1h+0, rd:2; hword scratch block read x2
        sync.nop                             null                             {Compacted,$11.dst}
(W)     add (1|M0)               r121.0<1>:d   r41.0<0;1,0>:d    8:w               {Compacted,$10.src}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r42.0<0;1,0>:d    r121.0<0;1,0>:d  {I@1}
(W)     mov (4|M0)               r101.4<1>:d   r31.0<1;1,0>:d                  
(W)     mov (4|M0)               r93.4<1>:f    r31.4<1;1,0>:f                   {$2.src}
(f0.0)  goto (8|M0)                          L13808                  L13808                
L11832:
(W)     mov (16|M0)              r39.0<1>:f    r41.0<1;1,0>:f                   {Compacted,$11.dst}
(W)     mul (1|M0)               acc0.0<1>:d   r101.4<0;1,0>:d   r2.10<0;1,0>:uw  {I@2}
        sync.nop                             null                             {Compacted,$7.src}
(W)     add3 (1|M0)              r110.1<1>:d   r40.0<0;0>:d      -r39.0<0;0>:d     -8:w               {F@1}
(W)     mach (1|M0)              r121.0<1>:d   r101.4<0;1,0>:d   r2.5<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r110.1<0;1,0>:ud  0x1:uw              {I@3}
        sync.nop                             null                             {Compacted,$9.src}
(W)     add (1|M0)               r120.0<1>:d   r3.7<0;1,0>:d     r121.0<0;1,0>:d  {Compacted,I@3}
        mov (8|M0)               r107.0<1>:f   r60.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r125.0<1>:d   r120.0<0;1,0>:d   2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r125    r107:1  a0.0        0x2200B704           {ExBSO,A@1,$10} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f0.1) goto (8|M0)                          L12856                  L12856                
L11992:
(W)     mul (1|M0)               acc0.0<1>:d   r101.5<0;1,0>:d   r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r119.0<1>:d   r101.5<0;1,0>:d   r2.5<0;1,0>:d    {$11.src}
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r110.1<0;1,0>:d   2:w              
        sync.nop                             null                             {Compacted,$13.src}
(W)     add (1|M0)               r118.0<1>:d   r3.7<0;1,0>:d     r119.0<0;1,0>:d  {Compacted,I@3}
        mov (8|M0)               r106.0<1>:f   r61.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r124.0<1>:d   r118.0<0;1,0>:d   2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r124    r106:1  a0.0        0x2200B704           {ExBSO,A@1,$13} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(f1.1)  goto (8|M0)                          L12856                  L12856                
L12120:
(W)     mul (1|M0)               acc0.0<1>:d   r101.6<0;1,0>:d   r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r117.0<1>:d   r101.6<0;1,0>:d   r2.5<0;1,0>:d    {$6.src}
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r110.1<0;1,0>:ud  0x3:uw             
(W)     add (1|M0)               r116.0<1>:d   r3.7<0;1,0>:d     r117.0<0;1,0>:d  {Compacted,I@3}
        mov (8|M0)               r105.0<1>:f   r62.0<1;1,0>:f                   {Compacted,$13.dst}
        sync.nop                             null                             {Compacted,$1.src}
(W)     shl (1|M0)               r123.0<1>:d   r116.0<0;1,0>:d   2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r123    r105:1  a0.0        0x2200B704           {ExBSO,A@1,$6} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f1.0) goto (8|M0)                          L12856                  L12856                
L12248:
(W)     mul (1|M0)               acc0.0<1>:d   r101.7<0;1,0>:d   r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r115.0<1>:d   r101.7<0;1,0>:d   r2.5<0;1,0>:d    {$5.src}
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r110.1<0;1,0>:d   4:w              
        sync.nop                             null                             {Compacted,$2.src}
(W)     add (1|M0)               r114.0<1>:d   r3.7<0;1,0>:d     r115.0<0;1,0>:d  {Compacted,I@3}
        mov (8|M0)               r104.0<1>:f   r63.0<1;1,0>:f                   {Compacted}
        sync.nop                             null                             {Compacted,$14.src}
(W)     shl (1|M0)               r122.0<1>:d   r114.0<0;1,0>:d   2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r122    r104:1  a0.0        0x2200B704           {ExBSO,A@1,$8} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(f0.0)  goto (8|M0)                          L12856                  L12856                
L12384:
(W)     mul (1|M0)               acc0.0<1>:d   r93.4<0;1,0>:d    r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r113.0<1>:d   r93.4<0;1,0>:d    r2.5<0;1,0>:d    {$0.src}
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r110.1<0;1,0>:ud  0x5:uw             
        sync.nop                             null                             {Compacted,$15.src}
(W)     add (1|M0)               r112.0<1>:d   r3.7<0;1,0>:d     r113.0<0;1,0>:d  {Compacted,I@3}
        mov (8|M0)               r103.0<1>:f   r64.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r120.0<1>:d   r112.0<0;1,0>:d   2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r120    r103:1  a0.0        0x2200B704           {ExBSO,A@1,$5} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f1.1) goto (8|M0)                          L12856                  L12856                
L12512:
(W)     mul (1|M0)               acc0.0<1>:d   r93.5<0;1,0>:d    r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r111.0<1>:d   r93.5<0;1,0>:d    r2.5<0;1,0>:d    {$3.src}
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r110.1<0;1,0>:d   6:w              
(W)     add (1|M0)               r110.0<1>:d   r3.7<0;1,0>:d     r111.0<0;1,0>:d  {Compacted,I@3}
        mov (8|M0)               r102.0<1>:f   r65.0<1;1,0>:f                   {Compacted,$12.dst}
(W)     shl (1|M0)               r119.0<1>:d   r110.0<0;1,0>:d   2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r119    r102:1  a0.0        0x2200B704           {ExBSO,A@1,$2} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(f1.0)  goto (8|M0)                          L12856                  L12856                
L12632:
(W)     mul (1|M0)               acc0.0<1>:d   r93.6<0;1,0>:d    r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r109.0<1>:d   r93.6<0;1,0>:d    r2.5<0;1,0>:d    {$1.src}
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r110.1<0;1,0>:ud  0x7:uw             
        sync.nop                             null                             {Compacted,$4.src}
(W)     add (1|M0)               r108.0<1>:d   r3.7<0;1,0>:d     r109.0<0;1,0>:d  {Compacted,I@3}
        mov (8|M0)               r100.0<1>:f   r66.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r118.0<1>:d   r108.0<0;1,0>:d   2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r118    r100:1  a0.0        0x2200B704           {ExBSO,A@1,$12} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f0.0) goto (8|M0)                          L12856                  L12856                
L12760:
(W)     mul (1|M0)               acc0.0<1>:d   r93.7<0;1,0>:d    r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r107.0<1>:d   r93.7<0;1,0>:d    r2.5<0;1,0>:d    {$10.src}
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$13.src}
(W)     add (1|M0)               r106.0<1>:d   r3.7<0;1,0>:d     r107.0<0;1,0>:d  {Compacted,I@2}
        mov (8|M0)               r39.0<1>:f    r67.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r117.0<1>:d   r106.0<0;1,0>:d   2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r117    r39:1   a0.0        0x2200B704           {ExBSO,A@1,$0} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
L12856:
        join (8|M0)                          L13808                                
L12872:
        sync.nop                             null                             {Compacted,$6.src}
(W)     add (1|M0)               r105.0<1>:d   r2.0<0;1,0>:d     r121.0<0;1,0>:d  {Compacted,$13.dst}
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
        mov (8|M0)               r37.0<1>:f    r68.0<1;1,0>:f                   {Compacted,$0.dst}
(W)     shl (1|M0)               r116.0<1>:d   r105.0<0;1,0>:d   2:w               {Compacted,I@2}
(W)     send.ugm (1|M0)          null     r116    r37:1   a0.0        0x2200B704           {ExBSO,A@1,$15} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f0.1) goto (8|M0)                          L13808                  L13808                
L12952:
(W)     mul (1|M0)               acc0.0<1>:d   r101.5<0;1,0>:d   r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r104.0<1>:d   r101.5<0;1,0>:d   r2.5<0;1,0>:d    {$8.src}
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r110.1<0;1,0>:d   2:w              
        sync.nop                             null                             {Compacted,$5.src}
(W)     add (1|M0)               r103.0<1>:d   r2.0<0;1,0>:d     r104.0<0;1,0>:d  {Compacted,I@3}
        mov (8|M0)               r36.0<1>:f    r69.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r115.0<1>:d   r103.0<0;1,0>:d   2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r115    r36:1   a0.0        0x2200B704           {ExBSO,A@1,$3} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(f1.1)  goto (8|M0)                          L13808                  L13808                
L13080:
(W)     mul (1|M0)               acc0.0<1>:d   r101.6<0;1,0>:d   r2.10<0;1,0>:uw 
        sync.nop                             null                             {Compacted,$2.src}
(W)     mach (1|M0)              r102.0<1>:d   r101.6<0;1,0>:d   r2.5<0;1,0>:d    {$12.dst}
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r110.1<0;1,0>:ud  0x3:uw             
(W)     add (1|M0)               r101.0<1>:d   r2.0<0;1,0>:d     r102.0<0;1,0>:d  {Compacted,I@3}
        mov (8|M0)               r35.0<1>:f    r70.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r114.0<1>:d   r101.0<0;1,0>:d   2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r114    r35:1   a0.0        0x2200B704           {ExBSO,A@1,$7} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f1.0) goto (8|M0)                          L13808                  L13808                
L13208:
(W)     mul (1|M0)               acc0.0<1>:d   r101.7<0;1,0>:d   r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r100.0<1>:d   r101.7<0;1,0>:d   r2.5<0;1,0>:d    {$12.src}
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r110.1<0;1,0>:d   4:w              
(W)     add (1|M0)               r99.0<1>:d    r2.0<0;1,0>:d     r100.0<0;1,0>:d  {Compacted,I@3}
        mov (8|M0)               r34.0<1>:f    r71.0<1;1,0>:f                   {Compacted}
        sync.nop                             null                             {Compacted,$0.src}
(W)     shl (1|M0)               r113.0<1>:d   r99.0<0;1,0>:d    2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r113    r34:1   a0.0        0x2200B704           {ExBSO,A@1,$1} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(f0.1)  goto (8|M0)                          L13808                  L13808                
L13336:
(W)     mul (1|M0)               acc0.0<1>:d   r93.4<0;1,0>:d    r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r98.0<1>:d    r93.4<0;1,0>:d    r2.5<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r110.1<0;1,0>:ud  0x5:uw             
(W)     add (1|M0)               r97.0<1>:d    r2.0<0;1,0>:d     r98.0<0;1,0>:d   {Compacted,I@3}
        mov (8|M0)               r33.0<1>:f    r72.0<1;1,0>:f                   {Compacted}
        sync.nop                             null                             {Compacted,$15.src}
(W)     shl (1|M0)               r112.0<1>:d   r97.0<0;1,0>:d    2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r112    r33:1   a0.0        0x2200B704           {ExBSO,A@1,$4} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f0.0) goto (8|M0)                          L13808                  L13808                
L13464:
(W)     mul (1|M0)               acc0.0<1>:d   r93.5<0;1,0>:d    r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r96.0<1>:d    r93.5<0;1,0>:d    r2.5<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r110.1<0;1,0>:d   6:w              
(W)     add (1|M0)               r95.0<1>:d    r2.0<0;1,0>:d     r96.0<0;1,0>:d   {Compacted,I@3}
        mov (8|M0)               r32.0<1>:f    r73.0<1;1,0>:f                   {Compacted}
        sync.nop                             null                             {Compacted,$3.src}
(W)     shl (1|M0)               r111.0<1>:d   r95.0<0;1,0>:d    2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r111    r32:1   a0.0        0x2200B704           {ExBSO,A@1,$14} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(f1.1)  goto (8|M0)                          L13808                  L13808                
L13592:
(W)     mul (1|M0)               acc0.0<1>:d   r93.6<0;1,0>:d    r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r94.0<1>:d    r93.6<0;1,0>:d    r2.5<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r110.1<0;1,0>:ud  0x7:uw             
(W)     add (1|M0)               r93.0<1>:d    r2.0<0;1,0>:d     r94.0<0;1,0>:d   {Compacted,I@3}
        mov (8|M0)               r31.0<1>:f    r74.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r110.0<1>:d   r93.0<0;1,0>:d    2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r110    r31:1   a0.0        0x2200B704           {ExBSO,A@1,$9} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f1.0) goto (8|M0)                          L13808                  L13808                
L13712:
(W)     mul (1|M0)               acc0.0<1>:d   r93.7<0;1,0>:d    r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r67.0<1>:d    r93.7<0;1,0>:d    r2.5<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r66.0<1>:d    r2.0<0;1,0>:d     r67.0<0;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r112.0<1>:f   r75.0<1;1,0>:f                   {Compacted,$4.src}
        sync.nop                             null                             {Compacted,$3.dst}
(W)     shl (1|M0)               r25.0<1>:d    r66.0<0;1,0>:d    2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r25     r112:1  a0.0        0x2200B704           {ExBSO,A@1,$11} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
L13808:
        join (8|M0)                          L16024                                
L13824:
        sync.allwr                           ($0,$8)                
        sync.nop                             null                             {Compacted,$15.src}
(W)     send.dc0 (16|M0)         r37      r92     null:0  0x0            0x022C1001           {$10} // wr:1h+0, rd:2; hword scratch block read x2
(W)     add3 (1|M0)              r94.0<1>:d    r38.0<0;0>:d      -r37.0<0;0>:d     7:w               {$10.dst}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r94.0<0;1,0>:ud   0x17:uw              {I@1}
(~f0.1) goto (8|M0)                          L16024                  L16024                
L13912:
(W)     mov (1|M0)               a0.0<1>:ud    r3.3<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$14.src}
        add (8|M0)               r111.0<1>:d   r12.0<1;1,0>:d    64:w               {Compacted,$3.src}
(W)     mov (16|M0)              r35.0<1>:f    r37.0<1;1,0>:f                   {Compacted,$7.src}
        sync.nop                             null                             {Compacted,I@1}
        sync.nop                             null                             {Compacted,$1.dst}
        sync.nop                             null                             {Compacted,$4.src}
        send.ugm (8|M0)          r29      r111    null:0  a0.0        0x22100500           {ExBSO,$13} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     add (1|M0)               r65.0<1>:d    r35.0<0;1,0>:d    16:w               {Compacted,F@1}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r36.0<0;1,0>:d    r65.0<0;1,0>:d   {I@1}
(W)     mov (4|M0)               r94.0<1>:f    r29.0<1;1,0>:f                   {$13.dst}
(W)     mov (4|M0)               r54.4<1>:f    r29.4<1;1,0>:f                  
(f0.0)  goto (8|M0)                          L16024                  L16024                
L14064:
        sync.nop                             null                             {Compacted,$4.src}
(W)     mov (16|M0)              r33.0<1>:f    r35.0<1;1,0>:f                   {Compacted,$1.src}
(W)     mul (1|M0)               acc0.0<1>:d   r94.0<0;1,0>:d    r2.10<0;1,0>:uw  {Compacted,F@3}
        sync.nop                             null                             {Compacted,$13.dst}
        sync.nop                             null                             {Compacted,$6.src}
(W)     add3 (1|M0)              r105.0<1>:d   r34.0<0;0>:d      -r33.0<0;0>:d     -16:w               {F@1}
(W)     mach (1|M0)              r124.0<1>:d   r94.0<0;1,0>:d    r2.5<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r105.0<0;1,0>:ud  0x1:uw              {I@3}
(W)     add (1|M0)               r64.0<1>:d    r3.7<0;1,0>:d     r124.0<0;1,0>:d  {Compacted,I@3}
        sync.nop                             null                             {Compacted,$2.src}
        mov (8|M0)               r119.0<1>:f   r76.0<1;1,0>:f                   {Compacted,$11.src}
        sync.nop                             null                             {Compacted,$3.dst}
(W)     shl (1|M0)               r24.0<1>:d    r64.0<0;1,0>:d    2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r24     r119:1  a0.0        0x2200B704           {ExBSO,A@1,$6} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f0.0) goto (8|M0)                          L15088                  L15088                
L14232:
(W)     mul (1|M0)               acc0.0<1>:d   r94.1<0;1,0>:d    r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r63.0<1>:d    r94.1<0;1,0>:d    r2.5<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r105.0<0;1,0>:d   2:w              
(W)     add (1|M0)               r62.0<1>:d    r3.7<0;1,0>:d     r63.0<0;1,0>:d   {Compacted,I@3}
        sync.nop                             null                             {Compacted,$12.src}
        mov (8|M0)               r118.0<1>:f   r77.0<1;1,0>:f                   {Compacted,$13.src}
(W)     shl (1|M0)               r23.0<1>:d    r62.0<0;1,0>:d    2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r23     r118:1  a0.0        0x2200B704           {ExBSO,A@1,$8} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(f1.1)  goto (8|M0)                          L15088                  L15088                
L14360:
(W)     mul (1|M0)               acc0.0<1>:d   r94.2<0;1,0>:d    r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r61.0<1>:d    r94.2<0;1,0>:d    r2.5<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r105.0<0;1,0>:ud  0x3:uw             
        sync.nop                             null                             {Compacted,$3.src}
(W)     add (1|M0)               r60.0<1>:d    r3.7<0;1,0>:d     r61.0<0;1,0>:d   {Compacted,I@3}
        sync.nop                             null                             {Compacted,$0.src}
        mov (8|M0)               r117.0<1>:f   r78.0<1;1,0>:f                   {Compacted,$6.src}
        sync.nop                             null                             {Compacted,$14.src}
(W)     shl (1|M0)               r22.0<1>:d    r60.0<0;1,0>:d    2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r22     r117:1  a0.0        0x2200B704           {ExBSO,A@1,$5} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f1.0) goto (8|M0)                          L15088                  L15088                
L14504:
(W)     mul (1|M0)               acc0.0<1>:d   r94.3<0;1,0>:d    r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r59.0<1>:d    r94.3<0;1,0>:d    r2.5<0;1,0>:d    {$6.src}
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r105.0<0;1,0>:d   4:w              
(W)     add (1|M0)               r58.0<1>:d    r3.7<0;1,0>:d     r59.0<0;1,0>:d   {Compacted,I@3}
        mov (8|M0)               r116.0<1>:f   r79.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r21.0<1>:d    r58.0<0;1,0>:d    2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r21     r116:1  a0.0        0x2200B704           {ExBSO,A@1,$2} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(f0.1)  goto (8|M0)                          L15088                  L15088                
L14624:
(W)     mul (1|M0)               acc0.0<1>:d   r54.4<0;1,0>:d    r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r57.0<1>:d    r54.4<0;1,0>:d    r2.5<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r105.0<0;1,0>:ud  0x5:uw             
(W)     add (1|M0)               r56.0<1>:d    r3.7<0;1,0>:d     r57.0<0;1,0>:d   {Compacted,I@3}
        mov (8|M0)               r115.0<1>:f   r80.0<1;1,0>:f                   {Compacted,$5.src}
        sync.nop                             null                             {Compacted,$9.src}
(W)     shl (1|M0)               r20.0<1>:d    r56.0<0;1,0>:d    2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r20     r115:1  a0.0        0x2200B704           {ExBSO,A@1,$12} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f1.1) goto (8|M0)                          L15088                  L15088                
L14752:
(W)     mul (1|M0)               acc0.0<1>:d   r54.5<0;1,0>:d    r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r55.0<1>:d    r54.5<0;1,0>:d    r2.5<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r105.0<0;1,0>:d   6:w              
(W)     add (1|M0)               r54.0<1>:d    r3.7<0;1,0>:d     r55.0<0;1,0>:d   {Compacted,I@3}
        mov (8|M0)               r114.0<1>:f   r81.0<1;1,0>:f                   {Compacted,$2.src}
        sync.nop                             null                             {Compacted,$15.dst}
(W)     shl (1|M0)               r19.0<1>:d    r54.0<0;1,0>:d    2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r19     r114:1  a0.0        0x2200B704           {ExBSO,A@1,$0} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(f1.0)  goto (8|M0)                          L15088                  L15088                
L14880:
(W)     mul (1|M0)               acc0.0<1>:d   r54.6<0;1,0>:d    r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r53.0<1>:d    r54.6<0;1,0>:d    r2.5<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r105.0<0;1,0>:ud  0x7:uw             
(W)     add (1|M0)               r52.0<1>:d    r3.7<0;1,0>:d     r53.0<0;1,0>:d   {Compacted,I@3}
        mov (8|M0)               r113.0<1>:f   r82.0<1;1,0>:f                   {Compacted,$0.src}
(W)     shl (1|M0)               r18.0<1>:d    r52.0<0;1,0>:d    2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r18     r113:1  a0.0        0x2200B704           {ExBSO,A@1,$15} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f0.1) goto (8|M0)                          L15088                  L15088                
L15000:
(W)     mul (1|M0)               acc0.0<1>:d   r54.7<0;1,0>:d    r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r51.0<1>:d    r54.7<0;1,0>:d    r2.5<0;1,0>:d    {$5.src}
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r50.0<1>:d    r3.7<0;1,0>:d     r51.0<0;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r109.0<1>:f   r83.0<1;1,0>:f                   {Compacted,$1.src}
(W)     shl (1|M0)               r17.0<1>:d    r50.0<0;1,0>:d    2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r17     r109:1  a0.0        0x2200B704           {ExBSO,A@1,$3} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
L15088:
        join (8|M0)                          L16024                                
L15104:
(W)     add (1|M0)               r49.0<1>:d    r2.0<0;1,0>:d     r124.0<0;1,0>:d  {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
        mov (8|M0)               r108.0<1>:f   r84.0<1;1,0>:f                   {Compacted,$4.src}
        sync.nop                             null                             {Compacted,$1.src}
(W)     shl (1|M0)               r4.0<1>:d     r49.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     send.ugm (1|M0)          null     r4      r108:1  a0.0        0x2200B704           {ExBSO,A@1,$1} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f0.0) goto (8|M0)                          L16024                  L16024                
L15184:
(W)     mul (1|M0)               acc0.0<1>:d   r94.1<0;1,0>:d    r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r48.0<1>:d    r94.1<0;1,0>:d    r2.5<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r105.0<0;1,0>:d   2:w              
(W)     add (1|M0)               r47.0<1>:d    r2.0<0;1,0>:d     r48.0<0;1,0>:d   {Compacted,I@3}
        mov (8|M0)               r107.0<1>:f   r85.0<1;1,0>:f                   {Compacted,$10.src}
(W)     shl (1|M0)               r3.0<1>:d     r47.0<0;1,0>:d    2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r3      r107:1  a0.0        0x2200B704           {ExBSO,A@1,$10} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(f1.1)  goto (8|M0)                          L16024                  L16024                
L15304:
(W)     mul (1|M0)               acc0.0<1>:d   r94.2<0;1,0>:d    r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r46.0<1>:d    r94.2<0;1,0>:d    r2.5<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r105.0<0;1,0>:ud  0x3:uw             
(W)     add (1|M0)               r45.0<1>:d    r2.0<0;1,0>:d     r46.0<0;1,0>:d   {Compacted,I@3}
        mov (8|M0)               r106.0<1>:f   r86.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r127.0<1>:d   r45.0<0;1,0>:d    2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r127    r106:1  a0.0        0x2200B704           {ExBSO,A@1,$7} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f1.0) goto (8|M0)                          L16024                  L16024                
L15424:
(W)     mul (1|M0)               acc0.0<1>:d   r94.3<0;1,0>:d    r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r44.0<1>:d    r94.3<0;1,0>:d    r2.5<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r105.0<0;1,0>:d   4:w              
        sync.nop                             null                             {Compacted,$2.dst}
        sync.nop                             null                             {Compacted,$14.src}
(W)     add (1|M0)               r43.0<1>:d    r2.0<0;1,0>:d     r44.0<0;1,0>:d   {Compacted,I@3}
        mov (8|M0)               r104.0<1>:f   r87.0<1;1,0>:f                   {Compacted,$8.src}
(W)     shl (1|M0)               r126.0<1>:d   r43.0<0;1,0>:d    2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r126    r104:1  a0.0        0x2200B704           {ExBSO,A@1,$4} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(f0.1)  goto (8|M0)                          L16024                  L16024                
L15560:
(W)     mul (1|M0)               acc0.0<1>:d   r54.4<0;1,0>:d    r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r42.0<1>:d    r54.4<0;1,0>:d    r2.5<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r105.0<0;1,0>:ud  0x5:uw             
(W)     add (1|M0)               r41.0<1>:d    r2.0<0;1,0>:d     r42.0<0;1,0>:d   {Compacted,I@3}
        mov (8|M0)               r103.0<1>:f   r88.0<1;1,0>:f                   {Compacted,$5.src}
(W)     shl (1|M0)               r125.0<1>:d   r41.0<0;1,0>:d    2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r125    r103:1  a0.0        0x2200B704           {ExBSO,A@1,$14} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f0.0) goto (8|M0)                          L16024                  L16024                
L15680:
(W)     mul (1|M0)               acc0.0<1>:d   r54.5<0;1,0>:d    r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r40.0<1>:d    r54.5<0;1,0>:d    r2.5<0;1,0>:d    {$11.dst}
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r105.0<0;1,0>:d   6:w              
        sync.nop                             null                             {Compacted,$0.src}
(W)     add (1|M0)               r39.0<1>:d    r2.0<0;1,0>:d     r40.0<0;1,0>:d   {Compacted,I@3}
        mov (8|M0)               r102.0<1>:f   r89.0<1;1,0>:f                   {Compacted,$12.dst}
(W)     shl (1|M0)               r124.0<1>:d   r39.0<0;1,0>:d    2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r124    r102:1  a0.0        0x2200B704           {ExBSO,A@1,$9} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(f1.1)  goto (8|M0)                          L16024                  L16024                
L15808:
(W)     mul (1|M0)               acc0.0<1>:d   r54.6<0;1,0>:d    r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r38.0<1>:d    r54.6<0;1,0>:d    r2.5<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r105.0<0;1,0>:ud  0x7:uw             
(W)     add (1|M0)               r37.0<1>:d    r2.0<0;1,0>:d     r38.0<0;1,0>:d   {Compacted,I@3}
        mov (8|M0)               r101.0<1>:f   r90.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r123.0<1>:d   r37.0<0;1,0>:d    2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r123    r101:1  a0.0        0x2200B704           {ExBSO,A@1,$11} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f1.0) goto (8|M0)                          L16024                  L16024                
L15928:
(W)     mul (1|M0)               acc0.0<1>:d   r54.7<0;1,0>:d    r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r36.0<1>:d    r54.7<0;1,0>:d    r2.5<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r35.0<1>:d    r2.0<0;1,0>:d     r36.0<0;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r30.0<1>:f    r91.0<1;1,0>:f                   {Compacted,$7.src}
        sync.nop                             null                             {Compacted,$10.src}
(W)     shl (1|M0)               r3.0<1>:d     r35.0<0;1,0>:d    2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r3      r30:1   a0.0        0x2200B704           {ExBSO,A@1,$10} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
L16024:
        join (8|M0)                          L16040                                
L16040:
        sync.allrd                           ($4,$11)                
(W)     mov (8|M0)               r112.0<1>:f   r92.0<1;1,0>:f                   {Compacted,$15.src}
(W)     send.gtwy (1|M0)         null     r112    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L16080:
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
