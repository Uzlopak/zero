L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     and (1|M0)               r127.0<1>:uw  r0.4<0;1,0>:uw    0xFF:uw             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x40:ud              {I@2}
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
(W)     send.dc0 (8|M0)          r5       r127    null:0  0x0            0x022843FD           {A@1,$2} // wr:1h+0, rd:2; oword aligned block read x4
(W)     mov (8|M0)               r114.0<1>:ud  r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     cmp (16|M0)   (eq)f0.0   null<1>:d     r5.4<0;1,0>:d     0:w               {Compacted,A@1}
(W)     mov (1|M0)               r59.1<1>:f    r114.1<0;1,0>:f                  {Compacted,I@3}
(W)     mov (8|M0)               r58.0<1>:w    0x76543210:v                              
(W)     mul (1|M0)               acc0.0<1>:d   r59.1<0;1,0>:d    r5.4<0;1,0>:uw   {F@1}
(W)     mach (1|M0)              r59.0<1>:d    r59.1<0;1,0>:d    r5.2<0;1,0>:d   
(W)     add (8|M0)               r58.8<1>:w    r58.0<1;1,0>:w    8:w               {I@3}
(W)     mov (1|M0)               r59.6<1>:w    r58.0<0;1,0>:w                  
(~f0.0) goto (16|M0)                         L448                  L448                
L416:
(W)     mov (1|M0)               r59.2<1>:d    -1:w                              
        goto (16|M0)                         L448                  L832                
L448:
        join (16|M0)                         L832                                
L464:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r4.0<1>:f     r5.4<0;1,0>:ud                   {Compacted,A@1}
(W)     mov (1|M0)               r3.3<1>:f     0xB4C00000:f                               {Compacted,$1.dst}
(W)     math.inv (1|M0)          r4.1<1>:f     r4.0<0;1,0>:f                    {@2,$3}
(W)     mov (1|M0)               r3.2<1>:f     r59.1<0;1,0>:ud                 
        sync.nop                             null                             {Compacted,$3.dst}
(W)     mad (1|M0)               r5.0<1>:f     r4.1<0;0>:f       r3.3<0;0>:f       r4.1<0>:f        {F@2}
(W)     mov (1|M0)               r2.0<1>:ud    r4.0<0;1,0>:f                    {$0.dst}
(W)     mov (1|M0)               r6.5<1>:ud    r3.2<0;1,0>:f                    {F@2}
(W)     mul (1|M0)               r5.1<1>:f     r3.2<0;1,0>:f     r5.0<0;1,0>:f    {F@1}
(W)     add (1|M0)               r3.0<1>:d     r5.4<0;1,0>:d     -r2.0<0;1,0>:d   {Compacted,I@2}
(W)     add (1|M0)               r3.1<1>:d     r59.1<0;1,0>:d    -r6.5<0;1,0>:d   {I@2}
(W)     mov (1|M0)               r7.0<1>:ud    r5.1<0;1,0>:f                    {F@1}
(W)     mov (1|M0)               r8.0<1>:f     r3.0<0;1,0>:ud                   {Compacted,I@3}
(W)     mov (1|M0)               r8.1<1>:f     r3.1<0;1,0>:ud                   {Compacted,I@2}
(W)     mov (1|M0)               r7.1<1>:f     r7.0<0;1,0>:ud                   {Compacted,I@1}
(W)     mad (1|M0)               r2.0<1>:f     r3.2<0;0>:f       r7.1<0;0>:f       -r4.0<0>:f       {F@1}
(W)     mad (1|M0)               r2.1<1>:f     r8.1<0;0>:f       r7.1<0;0>:f       -r8.0<0>:f      
(W)     add (1|M0)               r9.0<1>:f     r2.0<0;1,0>:f     r2.1<0;1,0>:f    {Compacted,F@1}
(W)     mul (1|M0)               r10.0<1>:f    r5.0<0;1,0>:f     r9.0<0;1,0>:f    {Compacted,F@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r11.0<1>:ud   r10.0<0;1,0>:f                   {A@1}
(W)     add (1|M0)               r12.0<1>:d    r11.0<0;1,0>:d    r7.0<0;1,0>:d    {Compacted,I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r12.0<0;1,0>:d    r5.8<0;1,0>:uw   {Compacted,I@1}
(W)     mach (1|M0)              r14.0<1>:d    r12.0<0;1,0>:d    r5.4<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r6.5<1>:d     r59.1<0;1,0>:d    -r14.0<0;1,0>:d  {I@1}
(W)     cmp (1|M0)    (lt)f1.1   null<1>:ud    r6.5<0;1,0>:ud    r5.4<0;1,0>:ud   {I@1}
(W&~f1.1) sel (1|M0)             r13.0<1>:d    r5.4<0;1,0>:d     0:w              
(W)     add3 (1|M0)              r59.2<1>:d    r59.1<0;0>:d      -r14.0<0;0>:d     -r13.0<0>:d      {I@1}
L832:
        join (16|M0)                         L848                                
L848:
        mov (16|M0)              r122.0<1>:d   r1.0<1;1,0>:uw                   {$0.dst}
        add (16|M0)              r8.0<1>:d     r122.0<1;1,0>:d   1920:w               {Compacted,I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r59.2<0;1,0>:d    r5.4<0;1,0>:uw  
        cmp (16|M0)   (lt)f1.0   null<1>:d     r8.0<1;1,0>:ud    r5.2<0;1,0>:ud   {I@2}
(W)     mach (1|M0)              r2.0<1>:d     r59.2<0;1,0>:d    r5.2<0;1,0>:d   
(W)     shl (1|M0)               r77.3<1>:d    r59.0<0;1,0>:d    2:w               {Compacted}
(W)     shl (1|M0)               r77.4<1>:d    r2.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     add (1|M0)               r77.0<1>:d    r5.6<0;1,0>:d     r77.3<0;1,0>:d   {I@2}
(W)     add (1|M0)               r77.1<1>:d    r5.7<0;1,0>:d     r77.4<0;1,0>:d   {I@2}
(f1.0)  goto (16|M0)                         L1024                  L1024                
L984:
        mov (16|M0)              r90.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r88.0<1>:d    r122.0<1;1,0>:d                 
        goto (16|M0)                         L1024                  L1984                
L1024:
        join (16|M0)                         L1984                                
L1040:
        mov (16|M0)              r92.0<1>:d    r122.0<1;1,0>:d                 
        mov (16|M0)              r90.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r6.5<1>:d     -r59.6<0;1,0>:uw                
L1080:
(W)     add3 (1|M0)              r2.0<1>:d     r59.0<0;0>:d      r6.5<0;0>:d       r92.0<0>:d       {I@1}
(W)     mov (1|M0)               a0.0<1>:ud    r6.0<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r4.0<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
        sync.nop                             null                             {Compacted,$1.dst}
(W)     add (1|M0)               r3.0<1>:d     r4.0<0;1,0>:d     r5.6<0;1,0>:d    {Compacted,I@1}
(W)     add3 (1|M0)              r5.0<1>:d     r4.0<0;0>:d       r5.6<0;0>:d       512:w              
(W)     send.ugm (1|M0)          r8       r3      null:0  a0.0        0x2220D500           {ExBSO,A@2,$4} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r12      r5      null:0  a0.0        0x2220D500           {ExBSO,A@1,$5} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
(W)     add3 (1|M0)              r7.0<1>:d     r4.0<0;0>:d       r5.6<0;0>:d       1024:w              
(W)     add3 (1|M0)              r10.0<1>:d    r4.0<0;0>:d       r5.6<0;0>:d       1536:w              
(W)     send.ugm (1|M0)          r16      r7      null:0  a0.0        0x2220D500           {ExBSO,A@2,$6} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r20      r10     null:0  a0.0        0x2220D500           {ExBSO,A@1,$7} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
(W)     add3 (1|M0)              r11.0<1>:d    r4.0<0;0>:d       r5.6<0;0>:d       2048:w              
(W)     add3 (1|M0)              r2.0<1>:d     r4.0<0;0>:d       r5.6<0;0>:d       2560:w              
(W)     send.ugm (1|M0)          r24      r11     null:0  a0.0        0x2220D500           {ExBSO,A@2,$8} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r28      r2      null:0  a0.0        0x2220D500           {ExBSO,A@1,$9} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
(W)     add3 (1|M0)              r14.0<1>:d    r4.0<0;0>:d       r5.6<0;0>:d       3072:w              
(W)     add3 (1|M0)              r3.0<1>:d     r4.0<0;0>:d       r5.6<0;0>:d       3584:w               {$4.src}
(W)     send.ugm (1|M0)          r32      r14     null:0  a0.0        0x2220D500           {ExBSO,A@2,$10} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r36      r3      null:0  a0.0        0x2220D500           {ExBSO,A@1,$11} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
(W)     add3 (1|M0)              r5.0<1>:d     r4.0<0;0>:d       r5.6<0;0>:d       4096:w               {$5.src}
(W)     add3 (1|M0)              r7.0<1>:d     r4.0<0;0>:d       r5.6<0;0>:d       4608:w               {$6.src}
(W)     send.ugm (1|M0)          r40      r5      null:0  a0.0        0x2220D500           {ExBSO,A@2,$12} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r44      r7      null:0  a0.0        0x2220D500           {ExBSO,A@1,$13} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
(W)     add3 (1|M0)              r10.0<1>:d    r4.0<0;0>:d       r5.6<0;0>:d       5120:w               {$7.src}
(W)     add3 (1|M0)              r11.0<1>:d    r4.0<0;0>:d       r5.6<0;0>:d       5632:w               {$8.src}
(W)     send.ugm (1|M0)          r48      r10     null:0  a0.0        0x2220D500           {ExBSO,A@2,$14} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r52      r11     null:0  a0.0        0x2220D500           {ExBSO,A@1,$15} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
(W)     add3 (1|M0)              r2.0<1>:d     r4.0<0;0>:d       r5.6<0;0>:d       6144:w               {$9.src}
(W)     add3 (1|M0)              r14.0<1>:d    r4.0<0;0>:d       r5.6<0;0>:d       6656:w               {$10.src}
(W)     send.ugm (1|M0)          r56      r2      null:0  a0.0        0x2220D500           {ExBSO,A@2,$0} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r60      r14     null:0  a0.0        0x2220D500           {ExBSO,A@1,$2} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
(W)     add3 (1|M0)              r3.0<1>:d     r4.0<0;0>:d       r5.6<0;0>:d       7168:w               {$11.src}
(W)     add3 (1|M0)              r5.0<1>:d     r4.0<0;0>:d       r5.6<0;0>:d       7680:w               {$12.src}
(W)     send.ugm (1|M0)          r64      r3      null:0  a0.0        0x2220D500           {ExBSO,A@2,$3} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r68      r5      null:0  a0.0        0x2220D500           {ExBSO,A@1,$1} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$4.dst}
        mad (16|M0)              acc0.0<1>:f   r90.0<1;0>:f      r8.0<1;0>:f       r8.0<1>:f        {Compacted,F@1}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r12.0<1;0>:f      r12.0<1>:f       {$5.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r16.0<1;0>:f      r16.0<1>:f       {$6.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r20.0<1;0>:f      r20.0<1>:f       {$7.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r24.0<1;0>:f      r24.0<1>:f       {$8.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r28.0<1;0>:f      r28.0<1>:f       {$9.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r32.0<1;0>:f      r32.0<1>:f       {$10.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r36.0<1;0>:f      r36.0<1>:f       {$11.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r40.0<1;0>:f      r40.0<1>:f       {$12.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r44.0<1;0>:f      r44.0<1>:f       {$13.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r48.0<1;0>:f      r48.0<1>:f       {$14.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r52.0<1;0>:f      r52.0<1>:f       {$15.dst}
        add (16|M0)              r8.0<1>:d     r92.0<1;1,0>:d    3968:w              
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r56.0<1;0>:f      r56.0<1>:f       {$0.dst}
        cmp (16|M0)   (lt)f1.0   null<1>:d     r8.0<1;1,0>:ud    r5.2<0;1,0>:ud   {I@1}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r60.0<1;0>:f      r60.0<1>:f       {$2.dst}
        add (16|M0)              r46.0<1>:d    r92.0<1;1,0>:d    2048:w              
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r64.0<1;0>:f      r64.0<1>:f       {$3.dst}
        mov (16|M0)              r88.0<1>:f    r46.0<1;1,0>:f                   {Compacted,I@1}
        mad (16|M0)              r90.0<1>:f    acc0.0<1;0>:f     r68.0<1;0>:f      r68.0<1>:f       {$1.dst}
(~f1.0) goto (16|M0)                         L1984                  L1984                
L1960:
        mov (16|M0)              r92.0<1>:f    r46.0<1;1,0>:f                   {Compacted}
(W)     jmpi                                 L1080                                
L1984:
        join (16|M0)                         L2000                                
L2000:
        cmp (16|M0)   (lt)f0.1   null<1>:d     r88.0<1;1,0>:ud   r5.2<0;1,0>:ud   {F@3}
(~f0.1) goto (16|M0)                         L2144                  L2144                
L2032:
        add (16|M0)              r2.0<1>:d     r59.0<0;1,0>:d    r88.0<1;1,0>:d   {Compacted,$1.dst}
(W)     mov (1|M0)               a0.0<1>:ud    r6.0<0;1,0>:d                    {A@1}
        shl (16|M0)              r2.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@2}
        add (16|M0)              r2.0<1>:d     r2.0<1;1,0>:d     r5.6<0;1,0>:d    {Compacted,I@1}
        send.ugm (16|M0)         r8       r2      null:0  a0.0        0x24200500           {ExBSO,A@1,$4} // wr:2+0, rd:2; load.ugm.d32.a32.bss[a0.0]
        add (16|M0)              r88.0<1>:d    r88.0<1;1,0>:d    128:w               {Compacted}
        cmp (16|M0)   (lt)f0.0   null<1>:d     r88.0<1;1,0>:ud   r5.2<0;1,0>:ud   {I@1}
        sync.nop                             null                             {Compacted,$4.dst}
        mad (16|M0)              r90.0<1>:f    r90.0<1;0>:f      r8.0<1;0>:f       r8.0<1>:f        {Compacted,F@2}
(f0.0)  goto.b (16|M0)                       L2144                  L2032                
L2144:
        join (16|M0)                         L2160                                
L2160:
(W)     mov (16|M0)              r2.0<1>:ud    0x0:ud                              {$1.dst}
        mov (16|M0)              r2.0<1>:ud    r90.0<1;1,0>:ud                  {F@1}
(W)     add (8|M0)               r4.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,I@1}
        cmp (16|M0)   (eq)f1.1   null<1>:w     r58.0<1;1,0>:w    0:w              
(W)     mov (4|M0)               r7.0<1>:ud    r4.4<1;1,0>:ud                   {F@1}
(W)     add (4|M0)               r8.0<1>:f     r4.0<1;1,0>:f     r7.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r5.0<1>:f     r8.0<0;1,0>:f     r8.2<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r5.1<1>:f     r8.1<0;1,0>:f     r8.3<0;1,0>:f   
(W)     add (1|M0)               r3.0<1>:f     r5.0<0;1,0>:f     r5.1<0;1,0>:f    {Compacted,F@1}
(~f1.1) goto (16|M0)                         L2328                  L2328                
L2296:
(W)     shl (1|M0)               r2.0<1>:d     r114.8<0;1,0>:ub  2:w              
(W)     send.slm (1|M0)          null     r2      r3:1    0x0            0x02008504           {A@1,$5} // wr:1+1, rd:0; store.slm.d32x1t.a32
L2328:
        join (16|M0)                         L2344                                
L2344:
        sync.nop                             null                             {Compacted,$5.src}
(W)     send.slm (1|M0)          r2       r114    null:0  0x0            0x0210001F           {$6} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:ud    0x0:ud                             
(W)     mov (2|M0)               r3.10<1>:ub   r114.11<0;1,0>:ub               
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$6.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$7} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     mov (1|M0)               r4.0<1>:ud    0x0:uw                             
(W)     mov (1|M0)               r5.1<1>:f     r5.2<0;1,0>:ud                  
        sync.nop                             null                             {Compacted,I@1}
(W)     send.slm (1|M0)          r7       r4      null:0  0x0            0x0210C500           {$8} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     and (1|M0)    (eq)f0.1   r6.6<1>:d     r5.1<0;1,0>:d     2139095040:d               {F@1}
(W)     mov (1|M0)               r2.0<1>:ud    0x4F800000:ud                             
(W)     and (1|M0)    (eq)f1.1   null<1>:d     r5.1<0;1,0>:d     8388607:d              
        cmp (16|M0)   (eq)f0.0   null<1>:w     r1.0<1;1,0>:w     0:w              
(W)     cmp (1|M0)    (ge)f1.0   null<1>:ud    r6.6<0;1,0>:ud    0x64000000:ud              {I@4}
(W)     add (1|M0)               r5.0<1>:f     r7.0<0;1,0>:f     0.0:f               {Compacted,$8.dst}
(W&f0.1) sel (1|M0)              r9.0<1>:f     r2.0<0;1,0>:f     1.0:f               {I@4}
(W)     add (1|M0)               r6.5<1>:f     r5.0<0;1,0>:f     r7.1<0;1,0>:f    {F@2}
(W&~f1.1) cmp (1|M0)  (eq)f1.1   null<1>:d     r6.6<0;1,0>:d     0:w              
(W)     add (1|M0)               r8.0<1>:f     r6.5<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W&~f1.0) sel (1|M0)             r3.1<1>:f     r9.0<0;1,0>:f     0x2F800000:f               {$7.src}
(W)     add (1|M0)               r2.1<1>:f     r8.0<0;1,0>:f     r7.3<0;1,0>:f    {F@2}
(W)     mul (1|M0)               r4.1<1>:f     r5.1<0;1,0>:f     r3.1<0;1,0>:f    {F@2}
(W)     add (1|M0)               r3.0<1>:f     r2.1<0;1,0>:f     r7.4<0;1,0>:f    {F@2}
(W)     not (1|M0)               f1.0<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
(W)     add (1|M0)               r4.0<1>:f     r3.0<0;1,0>:f     r7.5<0;1,0>:f    {Compacted,F@1}
(W)     math.inv (1|M0)          r10.0<1>:f    r4.1<0;1,0>:f                    {$9}
(W)     add (1|M0)               r5.0<1>:f     r4.0<0;1,0>:f     r7.6<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r10.1<1>:f    r5.0<0;1,0>:f     r7.7<0;1,0>:f    {F@1}
        sync.nop                             null                             {Compacted,$9.dst}
(W)     mul (1|M0)               r8.0<1>:f     r10.0<0;1,0>:f    r10.1<0;1,0>:f   {Compacted,F@1}
(W&f1.0) cmp (1|M0)   (eq)f1.0   null<1>:f     r10.1<0;1,0>:f    r5.1<0;1,0>:f    {I@1}
(W)     mul (1|M0)               r11.0<1>:f    r8.0<0;1,0>:f     r3.1<0;1,0>:f    {Compacted,F@2}
(W&~f1.0) sel (1|M0)             r2.0<1>:f     r11.0<0;1,0>:f    1.0:f               {F@1}
(W)     add (1|M0)               r9.0<1>:f     r2.0<0;1,0>:f     r5.3<0;1,0>:f    {Compacted,F@1}
(W)     math.rsqt (1|M0)         r6.5<1>:f     r9.0<0;1,0>:f                    {@1,$10}
(~f0.0) goto (16|M0)                         L2936                  L2936                
L2872:
        sync.nop                             null                             {Compacted,$10.dst}
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r2.0<1>:ud    r59.1<0;1,0>:d    2:w              
(W)     mov (1|M0)               r3.0<1>:f     r6.5<0;1,0>:f                    {Compacted}
(W)     send.ugm (1|M0)          null     r2      r3:1    a0.0        0x22008504           {ExBSO,A@1,$11} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L2936:
        join (16|M0)                         L2952                                
L2952:
(W)     shr (1|M0)               r77.2<1>:ud   r5.2<0;1,0>:ud    1:w              
        add (16|M0)              r2.0<1>:d     r122.0<1;1,0>:d   896:w               {Compacted,$11.src}
        cmp (16|M0)   (lt)f1.0   null<1>:d     r2.0<1;1,0>:ud    r77.2<0;1,0>:ud  {I@1}
(W)     shr (1|M0)               r6.6<1>:ud    r59.0<0;1,0>:ud   1:w              
(f1.0)  goto (16|M0)                         L3048                  L3048                
L3024:
        mov (16|M0)              r88.0<1>:f    r122.0<1;1,0>:f                  {Compacted}
        goto (16|M0)                         L3048                  L8320                
L3048:
        join (16|M0)                         L8320                                
L3064:
(W)     and (1|M0)               r2.0<1>:d     r5.5<0;1,0>:d     2:w               {Compacted}
        mov (16|M0)              r88.0<1>:f    r122.0<1;1,0>:f                  {Compacted}
(W)     cmp (16|M0)   (eq)f0.1   null<1>:d     r2.0<0;1,0>:d     0:w               {I@1}
(W)     mov (1|M0)               r90.5<1>:d    -r59.6<0;1,0>:uw                
(W)     add (1|M0)               r90.4<1>:d    r6.6<0;1,0>:d     128:w               {$10.dst}
(W)     add (1|M0)               r90.3<1>:d    r6.6<0;1,0>:d     256:w              
(W)     add (1|M0)               r90.2<1>:d    r6.6<0;1,0>:d     384:w              
(W)     add (1|M0)               r90.1<1>:d    r6.6<0;1,0>:d     512:w              
(W)     add (1|M0)               r90.0<1>:d    r6.6<0;1,0>:d     640:w               {Compacted}
(W)     add (1|M0)               r77.7<1>:d    r6.6<0;1,0>:d     768:w              
(W)     add (1|M0)               r77.6<1>:d    r6.6<0;1,0>:d     896:w              
(W)     mov (1|M0)               r77.5<1>:d    r59.6<0;1,0>:uw                 
L3232:
(W)     add (1|M0)               r2.0<1>:d     r88.0<0;1,0>:d    r90.5<0;1,0>:d   {Compacted,A@1}
(W)     mov (1|M0)               a0.2<1>:ud    r6.0<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$12.src}
(W)     shl (1|M0)               r4.0<1>:d     r2.0<0;1,0>:d     3:w               {Compacted,I@2}
(W)     mov (1|M0)               a0.0<1>:ud    r6.1<0;1,0>:d                    {A@1}
(W)     add3 (1|M0)              r3.0<1>:d     r4.0<0;0>:d       r5.6<0;0>:d       r77.3<0>:d       {I@2}
(W)     add3 (1|M0)              r5.0<1>:d     r4.0<0;0>:d       r5.7<0;0>:d       r77.4<0>:d      
(W)     send.ugm (1|M0)          r7       r3      null:0  a0.2        0x2240D700           {ExBSO,A@2,$13} // wr:1+0, rd:4; load.ugm.d64x16t.a32.bss[a0.2]
(W)     send.ugm (1|M0)          r11      r5      null:0  a0.0        0x2240D700           {ExBSO,A@1,$14} // wr:1+0, rd:4; load.ugm.d64x16t.a32.bss[a0.0]
(W)     add3 (1|M0)              r15.0<1>:d    r4.0<0;0>:d       r77.0<0;0>:d      1024:w              
(W)     add3 (1|M0)              r16.0<1>:d    r4.0<0;0>:d       r77.0<0;0>:d      2048:w              
(W)     add3 (1|M0)              r17.0<1>:d    r4.0<0;0>:d       r77.0<0;0>:d      3072:w              
(W)     add3 (1|M0)              r18.0<1>:d    r4.0<0;0>:d       r77.0<0;0>:d      4096:w              
(W)     add3 (1|M0)              r19.0<1>:d    r4.0<0;0>:d       r77.0<0;0>:d      5120:w              
(W)     add3 (1|M0)              r2.0<1>:d     r4.0<0;0>:d       r77.0<0;0>:d      6144:w              
(W)     add3 (1|M0)              r20.0<1>:d    r4.0<0;0>:d       r77.0<0;0>:d      7168:w              
(W)     send.ugm (1|M0)          r21      r15     null:0  a0.2        0x2240D700           {ExBSO,A@7,$15} // wr:1+0, rd:4; load.ugm.d64x16t.a32.bss[a0.2]
(W)     send.ugm (1|M0)          r25      r16     null:0  a0.2        0x2240D700           {ExBSO,A@6,$0} // wr:1+0, rd:4; load.ugm.d64x16t.a32.bss[a0.2]
(W)     send.ugm (1|M0)          r29      r17     null:0  a0.2        0x2240D700           {ExBSO,A@5,$1} // wr:1+0, rd:4; load.ugm.d64x16t.a32.bss[a0.2]
(W)     send.ugm (1|M0)          r33      r18     null:0  a0.2        0x2240D700           {ExBSO,A@4,$2} // wr:1+0, rd:4; load.ugm.d64x16t.a32.bss[a0.2]
(W)     send.ugm (1|M0)          r37      r19     null:0  a0.2        0x2240D700           {ExBSO,A@3,$3} // wr:1+0, rd:4; load.ugm.d64x16t.a32.bss[a0.2]
(W)     send.ugm (1|M0)          r41      r2      null:0  a0.2        0x2240D700           {ExBSO,A@2,$4} // wr:1+0, rd:4; load.ugm.d64x16t.a32.bss[a0.2]
(W)     send.ugm (1|M0)          r45      r20     null:0  a0.2        0x2240D700           {ExBSO,A@1,$5} // wr:1+0, rd:4; load.ugm.d64x16t.a32.bss[a0.2]
(W)     add3 (1|M0)              r49.0<1>:d    r4.0<0;0>:d       r77.1<0;0>:d      3072:w              
(W)     add3 (1|M0)              r50.0<1>:d    r4.0<0;0>:d       r77.1<0;0>:d      4096:w              
(W)     add3 (1|M0)              r51.0<1>:d    r4.0<0;0>:d       r77.1<0;0>:d      5120:w              
(W)     add3 (1|M0)              r52.0<1>:d    r4.0<0;0>:d       r77.1<0;0>:d      6144:w              
(W)     add3 (1|M0)              r3.0<1>:d     r4.0<0;0>:d       r77.1<0;0>:d      1024:w               {$13.src}
(W)     add3 (1|M0)              r5.0<1>:d     r4.0<0;0>:d       r77.1<0;0>:d      2048:w               {$14.src}
(W)     add3 (1|M0)              r15.0<1>:d    r4.0<0;0>:d       r77.1<0;0>:d      7168:w               {$15.src}
(W)     send.ugm (1|M0)          r61      r49     null:0  a0.0        0x2240D700           {ExBSO,A@7,$6} // wr:1+0, rd:4; load.ugm.d64x16t.a32.bss[a0.0]
        sync.allrd                           ($0,$1,$2,$3)                
(W)     send.ugm (1|M0)          r16      r50     null:0  a0.0        0x2240D700           {ExBSO,A@6,$7} // wr:1+0, rd:4; load.ugm.d64x16t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r65      r51     null:0  a0.0        0x2240D700           {ExBSO,A@5,$8} // wr:1+0, rd:4; load.ugm.d64x16t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r69      r52     null:0  a0.0        0x2240D700           {ExBSO,A@4,$9} // wr:1+0, rd:4; load.ugm.d64x16t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r53      r3      null:0  a0.0        0x2240D700           {ExBSO,A@3,$11} // wr:1+0, rd:4; load.ugm.d64x16t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r57      r5      null:0  a0.0        0x2240D700           {ExBSO,A@2,$10} // wr:1+0, rd:4; load.ugm.d64x16t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r73      r15     null:0  a0.0        0x2240D700           {ExBSO,A@1,$12} // wr:1+0, rd:4; load.ugm.d64x16t.a32.bss[a0.0]
(W)     add (1|M0)               r6.4<1>:d     r88.0<0;1,0>:d    -r77.5<0;1,0>:d 
(W)     mov (1|M0)               a0.0<1>:ud    r6.2<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r4.0<1>:d     r6.6<0;1,0>:d     r6.4<0;1,0>:d    {I@2}
(W)     shl (1|M0)               r6.7<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     mov (1|M0)               r4.0<1>:ud    r6.7<0;1,0>:ud                   {I@1}
        mov (8|M0)               r78.0<1>:d    r7.0<2;1,0>:d                    {$13.dst}
        mov (8|M8)               r79.0<1>:d    r9.0<2;1,0>:d                   
        mov (8|M0)               r80.0<1>:d    r7.1<2;1,0>:d                   
        mov (8|M8)               r81.0<1>:d    r9.1<2;1,0>:d                   
        sync.nop                             null                             {Compacted,$4.src}
        mov (8|M0)               r2.0<1>:d     r11.0<2;1,0>:d                   {$14.dst}
        mov (8|M8)               r3.0<1>:d     r13.0<2;1,0>:d                   {$11.src}
        mov (8|M0)               r86.0<1>:d    r11.1<2;1,0>:d                  
        mov (8|M8)               r87.0<1>:d    r13.1<2;1,0>:d                  
        mul (16|M0)              acc0.0<1>:f   r6.5<0;1,0>:f     r78.0<1;1,0>:f   {Compacted,A@7}
        mul (16|M0)              acc2.0<1>:f   r6.5<0;1,0>:f     r80.0<1;1,0>:f   {Compacted,A@5}
        mul (16|M0)              r120.0<1>:f   acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,A@3}
        mul (16|M0)              r118.0<1>:f   acc2.0<1;1,0>:f   r86.0<1;1,0>:f   {Compacted,A@1}
        sync.nop                             null                             {Compacted,$7.src}
        mov (8|M0)               r50.0<1>:d    r21.0<2;1,0>:d                   {$15.dst}
        mov (8|M8)               r51.0<1>:d    r23.0<2;1,0>:d                   {$8.src}
        mov (8|M0)               r8.0<1>:d     r21.1<2;1,0>:d                  
        mov (8|M8)               r9.0<1>:d     r23.1<2;1,0>:d                  
        sync.nop                             null                             {Compacted,$0.dst}
        mov (8|M0)               r78.0<1>:d    r25.0<2;1,0>:d                   {F@4}
        mov (8|M8)               r79.0<1>:d    r27.0<2;1,0>:d                  
        mov (8|M0)               r10.0<1>:d    r29.0<2;1,0>:d                   {$1.dst}
        mov (8|M8)               r11.0<1>:d    r31.0<2;1,0>:d                  
        mov (8|M0)               r80.0<1>:d    r25.1<2;1,0>:d                   {F@3}
        mov (8|M8)               r81.0<1>:d    r27.1<2;1,0>:d                  
        mov (8|M0)               r12.0<1>:d    r33.0<2;1,0>:d                   {$2.dst}
        mov (8|M8)               r13.0<1>:d    r35.0<2;1,0>:d                  
        mov (8|M0)               r14.0<1>:d    r33.1<2;1,0>:d                  
        mov (8|M8)               r15.0<1>:d    r35.1<2;1,0>:d                   {$12.src}
        sync.nop                             null                             {Compacted,$5.src}
        mov (8|M0)               r20.0<1>:d    r37.0<2;1,0>:d                   {$3.dst}
        mov (8|M0)               r2.0<1>:d     r29.1<2;1,0>:d                   {F@2}
        mov (8|M8)               r3.0<1>:d     r31.1<2;1,0>:d                  
        mov (8|M0)               r127.0<1>:hf  r120.0<1;1,0>:f                 
        mov (8|M8)               r127.8<1>:hf  r121.0<1;1,0>:f                 
        mov (8|M0)               r126.0<1>:hf  r118.0<1;1,0>:f                  {F@3}
        mov (8|M8)               r126.8<1>:hf  r119.0<1;1,0>:f                 
        mov (8|M8)               r21.0<1>:d    r39.0<2;1,0>:d                  
        mov (8|M0)               r22.0<1>:d    r37.1<2;1,0>:d                  
        mov (8|M8)               r23.0<1>:d    r39.1<2;1,0>:d                  
        mov (8|M0)               r24.0<1>:d    r41.0<2;1,0>:d                   {$4.dst}
        mov (8|M8)               r25.0<1>:d    r43.0<2;1,0>:d                  
        mov (8|M0)               r26.0<1>:d    r41.1<2;1,0>:d                  
        mov (8|M8)               r27.0<1>:d    r43.1<2;1,0>:d                  
        mov (8|M0)               r28.0<1>:d    r45.0<2;1,0>:d                   {$5.dst}
        mov (8|M8)               r29.0<1>:d    r47.0<2;1,0>:d                  
        mov (8|M0)               r30.0<1>:d    r45.1<2;1,0>:d                  
        mov (8|M8)               r31.0<1>:d    r47.1<2;1,0>:d                  
        mov (8|M0)               r52.0<1>:d    r69.1<2;1,0>:d                   {$9.dst}
        mul (16|M0)              r82.0<1>:f    r6.5<0;1,0>:f     r12.0<1;1,0>:f   {Compacted}
        mul (16|M0)              r34.0<1>:f    r6.5<0;1,0>:f     r8.0<1;1,0>:f    {Compacted}
        mul (16|M0)              r32.0<1>:f    r6.5<0;1,0>:f     r50.0<1;1,0>:f   {Compacted}
        mul (16|M0)              r36.0<1>:f    r6.5<0;1,0>:f     r78.0<1;1,0>:f   {Compacted,I@7}
        mul (16|M0)              r38.0<1>:f    r6.5<0;1,0>:f     r80.0<1;1,0>:f   {Compacted,I@7}
        mul (16|M0)              r40.0<1>:f    r6.5<0;1,0>:f     r10.0<1;1,0>:f   {Compacted,A@7}
        mul (16|M0)              r84.0<1>:f    r6.5<0;1,0>:f     r24.0<1;1,0>:f   {Compacted}
        mul (16|M0)              r42.0<1>:f    r6.5<0;1,0>:f     r2.0<1;1,0>:f    {Compacted,I@6}
        mul (16|M0)              r86.0<1>:f    r6.5<0;1,0>:f     r26.0<1;1,0>:f   {Compacted}
        mul (16|M0)              acc0.0<1>:f   r6.5<0;1,0>:f     r14.0<1;1,0>:f   {Compacted}
        mul (16|M0)              acc2.0<1>:f   r6.5<0;1,0>:f     r20.0<1;1,0>:f   {Compacted}
        sync.nop                             null                             {Compacted,$6.src}
        mul (16|M0)              r48.0<1>:f    r6.5<0;1,0>:f     r22.0<1;1,0>:f   {Compacted,A@2}
        mov (8|M0)               r12.0<1>:d    r57.1<2;1,0>:d                   {$10.dst}
        mov (8|M8)               r13.0<1>:d    r59.1<2;1,0>:d                  
        mul (16|M0)              r8.0<1>:f     r6.5<0;1,0>:f     r30.0<1;1,0>:f   {Compacted}
        mul (16|M0)              r50.0<1>:f    r6.5<0;1,0>:f     r28.0<1;1,0>:f   {Compacted}
        sync.nop                             null                             {Compacted,$11.dst}
        mov (8|M0)               r78.0<1>:d    r53.0<2;1,0>:d                   {F@7}
        mov (8|M8)               r79.0<1>:d    r55.0<2;1,0>:d                  
        mov (8|M0)               r10.0<1>:d    r53.1<2;1,0>:d                   {F@7}
        mov (8|M8)               r11.0<1>:d    r55.1<2;1,0>:d                  
        sync.nop                             null                             {Compacted,$7.dst}
        mov (8|M0)               r24.0<1>:d    r16.1<2;1,0>:d                   {F@7}
        mov (8|M8)               r25.0<1>:d    r18.1<2;1,0>:d                  
        mov (8|M0)               r2.0<1>:d     r57.0<2;1,0>:d                   {F@7}
        mov (8|M8)               r3.0<1>:d     r59.0<2;1,0>:d                  
        sync.nop                             null                             {Compacted,$8.dst}
        mov (8|M0)               r26.0<1>:d    r65.0<2;1,0>:d                   {F@6}
        mov (8|M8)               r27.0<1>:d    r67.0<2;1,0>:d                  
        sync.nop                             null                             {Compacted,$6.dst}
        mov (8|M0)               r14.0<1>:d    r61.0<2;1,0>:d                   {F@5}
        mov (8|M8)               r15.0<1>:d    r63.0<2;1,0>:d                  
        mov (8|M0)               r20.0<1>:d    r61.1<2;1,0>:d                   {F@4}
        mov (8|M8)               r21.0<1>:d    r63.1<2;1,0>:d                  
        mov (8|M0)               r22.0<1>:d    r16.0<2;1,0>:d                   {F@3}
        mov (8|M8)               r23.0<1>:d    r18.0<2;1,0>:d                  
        mov (8|M0)               r30.0<1>:d    r69.0<2;1,0>:d                   {F@2}
        mov (8|M8)               r31.0<1>:d    r71.0<2;1,0>:d                  
        mov (8|M0)               r28.0<1>:d    r65.1<2;1,0>:d                   {F@1}
        mov (8|M8)               r29.0<1>:d    r67.1<2;1,0>:d                  
        mov (8|M8)               r53.0<1>:d    r71.1<2;1,0>:d                  
        mov (8|M0)               r54.0<1>:d    r73.0<2;1,0>:d                   {$12.dst}
        mov (8|M8)               r55.0<1>:d    r75.0<2;1,0>:d                  
        mov (8|M0)               r56.0<1>:d    r73.1<2;1,0>:d                  
        mov (8|M8)               r57.0<1>:d    r75.1<2;1,0>:d                  
        mov (16|M0)              r16.0<2>:uw   r127.0<1;1,0>:uw                
        mov (16|M0)              r16.1<2>:uw   r126.0<1;1,0>:uw                
(W)     send.ugm (1|M0)          null     r4      r16:2   a0.0        0x2200C704           {ExBSO,A@1,$13} // wr:1+2, rd:0; store.ugm.d64x8t.a32.bss[a0.0]
        mul (16|M0)              r104.0<1>:f   r38.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted}
        mul (16|M0)              r112.0<1>:f   r32.0<1;1,0>:f    r78.0<1;1,0>:f   {Compacted}
        mul (16|M0)              r106.0<1>:f   r34.0<1;1,0>:f    r10.0<1;1,0>:f   {Compacted}
        mul (16|M0)              r94.0<1>:f    acc0.0<1;1,0>:f   r24.0<1;1,0>:f   {Compacted}
        mul (16|M0)              r110.0<1>:f   r36.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted}
        mul (16|M0)              r100.0<1>:f   acc2.0<1;1,0>:f   r26.0<1;1,0>:f   {Compacted}
        mul (16|M0)              r102.0<1>:f   r40.0<1;1,0>:f    r14.0<1;1,0>:f   {Compacted}
        mul (16|M0)              r98.0<1>:f    r42.0<1;1,0>:f    r20.0<1;1,0>:f   {Compacted}
        mul (16|M0)              r96.0<1>:f    r82.0<1;1,0>:f    r22.0<1;1,0>:f   {Compacted}
        mul (16|M0)              r116.0<1>:f   r84.0<1;1,0>:f    r30.0<1;1,0>:f   {Compacted}
        mul (16|M0)              r108.0<1>:f   r48.0<1;1,0>:f    r28.0<1;1,0>:f   {Compacted}
        mul (16|M0)              r124.0<1>:f   r86.0<1;1,0>:f    r52.0<1;1,0>:f   {Compacted}
        mul (16|M0)              r18.0<1>:f    r8.0<1;1,0>:f     r56.0<1;1,0>:f   {Compacted}
        mul (16|M0)              r14.0<1>:f    r50.0<1;1,0>:f    r54.0<1;1,0>:f   {Compacted}
(f0.1)  goto (16|M0)                         L5544                  L5544                
L5368:
        mov (8|M0)               r8.0<1>:f     r126.0<1;1,0>:hf                
        mov (8|M8)               r9.0<1>:f     r126.8<1;1,0>:hf                
        mov (8|M0)               r2.0<1>:f     r127.0<1;1,0>:hf                
        mov (8|M8)               r3.0<1>:f     r127.8<1;1,0>:hf                
        add (16|M0)              acc0.0<1>:f   r118.0<1;1,0>:f   -r8.0<1;1,0>:f   {Compacted,F@3}
(W)     mov (1|M0)               a0.0<1>:ud    r6.3<0;1,0>:d                    {A@1}
        add (16|M0)              acc2.0<1>:f   r120.0<1;1,0>:f   -r2.0<1;1,0>:f   {Compacted,F@2}
        mov (16|M0)              r12.0<2>:hf   acc0.0<1;1,0>:f                 
(W)     mov (1|M0)               r4.0<1>:ud    r6.7<0;1,0>:ud                   {$13.src}
        mov (16|M0)              r10.0<2>:hf   acc2.0<1;1,0>:f                 
        mov (16|M0)              r10.1<2>:uw   r12.0<2;1,0>:uw                  {A@1}
(W)     send.ugm (1|M0)          null     r4      r10:2   a0.0        0x2200C704           {ExBSO,A@1,$14} // wr:1+2, rd:0; store.ugm.d64x8t.a32.bss[a0.0]
L5544:
        join (16|M0)                         L8320                                
L5560:
        sync.nop                             null                             {Compacted,$14.src}
(W)     add (1|M0)               r4.0<1>:d     r6.4<0;1,0>:d     r90.4<0;1,0>:d   {$13.src}
        mov (8|M0)               r40.0<1>:hf   r112.0<1;1,0>:f                 
        mov (8|M8)               r40.8<1>:hf   r113.0<1;1,0>:f                 
        mov (8|M0)               r41.0<1>:hf   r106.0<1;1,0>:f                 
        mov (8|M8)               r41.8<1>:hf   r107.0<1;1,0>:f                 
(W)     mov (1|M0)               a0.0<1>:ud    r6.2<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r6.7<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
        mov (16|M0)              r2.0<2>:uw    r40.0<1;1,0>:uw                  {A@3}
(W)     mov (1|M0)               r5.0<1>:ud    r6.7<0;1,0>:ud                   {I@2}
        mov (16|M0)              r2.1<2>:uw    r41.0<1;1,0>:uw                  {A@1}
(W)     send.ugm (1|M0)          null     r5      r2:2    a0.0        0x2200C704           {ExBSO,A@1,$15} // wr:1+2, rd:0; store.ugm.d64x8t.a32.bss[a0.0]
(f0.1)  goto (16|M0)                         L5928                  L5928                
L5752:
        mov (8|M0)               r8.0<1>:f     r41.0<1;1,0>:hf                 
        mov (8|M8)               r9.0<1>:f     r41.8<1;1,0>:hf                 
        mov (8|M0)               r2.0<1>:f     r40.0<1;1,0>:hf                  {$15.src}
        mov (8|M8)               r3.0<1>:f     r40.8<1;1,0>:hf                 
        add (16|M0)              acc0.0<1>:f   r106.0<1;1,0>:f   -r8.0<1;1,0>:f   {Compacted,F@3}
(W)     mov (1|M0)               a0.0<1>:ud    r6.3<0;1,0>:d                    {A@1}
        add (16|M0)              acc2.0<1>:f   r112.0<1;1,0>:f   -r2.0<1;1,0>:f   {Compacted,F@2}
        mov (16|M0)              r12.0<2>:hf   acc0.0<1;1,0>:f                 
(W)     mov (1|M0)               r4.0<1>:ud    r6.7<0;1,0>:ud                  
        mov (16|M0)              r10.0<2>:hf   acc2.0<1;1,0>:f                 
        mov (16|M0)              r10.1<2>:uw   r12.0<2;1,0>:uw                  {A@1}
(W)     send.ugm (1|M0)          null     r4      r10:2   a0.0        0x2200C704           {ExBSO,A@1,$0} // wr:1+2, rd:0; store.ugm.d64x8t.a32.bss[a0.0]
L5928:
        join (16|M0)                         L8320                                
L5944:
(W)     add (1|M0)               r4.0<1>:d     r6.4<0;1,0>:d     r90.3<0;1,0>:d   {$0.src}
        mov (8|M0)               r38.0<1>:hf   r110.0<1;1,0>:f                 
        mov (8|M8)               r38.8<1>:hf   r111.0<1;1,0>:f                 
        mov (8|M0)               r39.0<1>:hf   r104.0<1;1,0>:f                 
        mov (8|M8)               r39.8<1>:hf   r105.0<1;1,0>:f                 
(W)     mov (1|M0)               a0.0<1>:ud    r6.2<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r6.7<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
        sync.nop                             null                             {Compacted,$15.src}
        mov (16|M0)              r2.0<2>:uw    r38.0<1;1,0>:uw                  {A@3}
(W)     mov (1|M0)               r5.0<1>:ud    r6.7<0;1,0>:ud                   {I@2}
        mov (16|M0)              r2.1<2>:uw    r39.0<1;1,0>:uw                  {A@1}
(W)     send.ugm (1|M0)          null     r5      r2:2    a0.0        0x2200C704           {ExBSO,A@1,$1} // wr:1+2, rd:0; store.ugm.d64x8t.a32.bss[a0.0]
(f0.1)  goto (16|M0)                         L6312                  L6312                
L6136:
        mov (8|M0)               r8.0<1>:f     r39.0<1;1,0>:hf                 
        mov (8|M8)               r9.0<1>:f     r39.8<1;1,0>:hf                 
        mov (8|M0)               r2.0<1>:f     r38.0<1;1,0>:hf                  {$1.src}
        mov (8|M8)               r3.0<1>:f     r38.8<1;1,0>:hf                 
        add (16|M0)              acc0.0<1>:f   r104.0<1;1,0>:f   -r8.0<1;1,0>:f   {Compacted,F@3}
(W)     mov (1|M0)               a0.0<1>:ud    r6.3<0;1,0>:d                    {A@1}
        add (16|M0)              acc2.0<1>:f   r110.0<1;1,0>:f   -r2.0<1;1,0>:f   {Compacted,F@2}
        mov (16|M0)              r12.0<2>:hf   acc0.0<1;1,0>:f                 
(W)     mov (1|M0)               r4.0<1>:ud    r6.7<0;1,0>:ud                  
        mov (16|M0)              r10.0<2>:hf   acc2.0<1;1,0>:f                 
        mov (16|M0)              r10.1<2>:uw   r12.0<2;1,0>:uw                  {A@1}
(W)     send.ugm (1|M0)          null     r4      r10:2   a0.0        0x2200C704           {ExBSO,A@1,$2} // wr:1+2, rd:0; store.ugm.d64x8t.a32.bss[a0.0]
L6312:
        join (16|M0)                         L8320                                
L6328:
(W)     add (1|M0)               r4.0<1>:d     r6.4<0;1,0>:d     r90.2<0;1,0>:d   {$2.src}
        mov (8|M0)               r36.0<1>:hf   r102.0<1;1,0>:f                 
        mov (8|M8)               r36.8<1>:hf   r103.0<1;1,0>:f                 
        mov (8|M0)               r37.0<1>:hf   r98.0<1;1,0>:f                  
        mov (8|M8)               r37.8<1>:hf   r99.0<1;1,0>:f                  
(W)     mov (1|M0)               a0.0<1>:ud    r6.2<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r6.7<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
        sync.nop                             null                             {Compacted,$1.src}
        mov (16|M0)              r2.0<2>:uw    r36.0<1;1,0>:uw                  {A@3}
(W)     mov (1|M0)               r5.0<1>:ud    r6.7<0;1,0>:ud                   {I@2}
        mov (16|M0)              r2.1<2>:uw    r37.0<1;1,0>:uw                  {A@1}
(W)     send.ugm (1|M0)          null     r5      r2:2    a0.0        0x2200C704           {ExBSO,A@1,$3} // wr:1+2, rd:0; store.ugm.d64x8t.a32.bss[a0.0]
(f0.1)  goto (16|M0)                         L6696                  L6696                
L6520:
        mov (8|M0)               r8.0<1>:f     r37.0<1;1,0>:hf                 
        mov (8|M8)               r9.0<1>:f     r37.8<1;1,0>:hf                 
        mov (8|M0)               r2.0<1>:f     r36.0<1;1,0>:hf                  {$3.src}
        mov (8|M8)               r3.0<1>:f     r36.8<1;1,0>:hf                 
        add (16|M0)              acc0.0<1>:f   r98.0<1;1,0>:f    -r8.0<1;1,0>:f   {Compacted,F@3}
(W)     mov (1|M0)               a0.0<1>:ud    r6.3<0;1,0>:d                    {A@1}
        add (16|M0)              acc2.0<1>:f   r102.0<1;1,0>:f   -r2.0<1;1,0>:f   {Compacted,F@2}
        mov (16|M0)              r12.0<2>:hf   acc0.0<1;1,0>:f                 
(W)     mov (1|M0)               r4.0<1>:ud    r6.7<0;1,0>:ud                  
        mov (16|M0)              r10.0<2>:hf   acc2.0<1;1,0>:f                 
        mov (16|M0)              r10.1<2>:uw   r12.0<2;1,0>:uw                  {A@1}
(W)     send.ugm (1|M0)          null     r4      r10:2   a0.0        0x2200C704           {ExBSO,A@1,$4} // wr:1+2, rd:0; store.ugm.d64x8t.a32.bss[a0.0]
L6696:
        join (16|M0)                         L8320                                
L6712:
(W)     add (1|M0)               r4.0<1>:d     r6.4<0;1,0>:d     r90.1<0;1,0>:d   {$4.src}
        mov (8|M0)               r34.0<1>:hf   r96.0<1;1,0>:f                  
        mov (8|M8)               r34.8<1>:hf   r97.0<1;1,0>:f                  
        mov (8|M0)               r35.0<1>:hf   r94.0<1;1,0>:f                  
        mov (8|M8)               r35.8<1>:hf   r95.0<1;1,0>:f                  
(W)     mov (1|M0)               a0.0<1>:ud    r6.2<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r6.7<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
        sync.nop                             null                             {Compacted,$3.src}
        mov (16|M0)              r2.0<2>:uw    r34.0<1;1,0>:uw                  {A@3}
(W)     mov (1|M0)               r5.0<1>:ud    r6.7<0;1,0>:ud                   {I@2}
        mov (16|M0)              r2.1<2>:uw    r35.0<1;1,0>:uw                  {A@1}
(W)     send.ugm (1|M0)          null     r5      r2:2    a0.0        0x2200C704           {ExBSO,A@1,$5} // wr:1+2, rd:0; store.ugm.d64x8t.a32.bss[a0.0]
(f0.1)  goto (16|M0)                         L7080                  L7080                
L6904:
        mov (8|M0)               r8.0<1>:f     r35.0<1;1,0>:hf                 
        mov (8|M8)               r9.0<1>:f     r35.8<1;1,0>:hf                 
        mov (8|M0)               r2.0<1>:f     r34.0<1;1,0>:hf                  {$5.src}
        mov (8|M8)               r3.0<1>:f     r34.8<1;1,0>:hf                 
        add (16|M0)              acc0.0<1>:f   r94.0<1;1,0>:f    -r8.0<1;1,0>:f   {Compacted,F@3}
(W)     mov (1|M0)               a0.0<1>:ud    r6.3<0;1,0>:d                    {A@1}
        add (16|M0)              acc2.0<1>:f   r96.0<1;1,0>:f    -r2.0<1;1,0>:f   {Compacted,F@2}
        mov (16|M0)              r12.0<2>:hf   acc0.0<1;1,0>:f                 
(W)     mov (1|M0)               r4.0<1>:ud    r6.7<0;1,0>:ud                  
        mov (16|M0)              r10.0<2>:hf   acc2.0<1;1,0>:f                 
        mov (16|M0)              r10.1<2>:uw   r12.0<2;1,0>:uw                  {A@1}
(W)     send.ugm (1|M0)          null     r4      r10:2   a0.0        0x2200C704           {ExBSO,A@1,$6} // wr:1+2, rd:0; store.ugm.d64x8t.a32.bss[a0.0]
L7080:
        join (16|M0)                         L8320                                
L7096:
(W)     add (1|M0)               r4.0<1>:d     r6.4<0;1,0>:d     r90.0<0;1,0>:d   {Compacted,$6.src}
        mov (8|M0)               r32.0<1>:hf   r100.0<1;1,0>:f                 
        mov (8|M8)               r32.8<1>:hf   r101.0<1;1,0>:f                 
        mov (8|M0)               r33.0<1>:hf   r108.0<1;1,0>:f                 
        mov (8|M8)               r33.8<1>:hf   r109.0<1;1,0>:f                 
(W)     mov (1|M0)               a0.0<1>:ud    r6.2<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r6.7<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
        sync.nop                             null                             {Compacted,$5.src}
        mov (16|M0)              r2.0<2>:uw    r32.0<1;1,0>:uw                  {A@3}
(W)     mov (1|M0)               r5.0<1>:ud    r6.7<0;1,0>:ud                   {I@2}
        mov (16|M0)              r2.1<2>:uw    r33.0<1;1,0>:uw                  {A@1}
(W)     send.ugm (1|M0)          null     r5      r2:2    a0.0        0x2200C704           {ExBSO,A@1,$7} // wr:1+2, rd:0; store.ugm.d64x8t.a32.bss[a0.0]
(f0.1)  goto (16|M0)                         L7456                  L7456                
L7280:
        mov (8|M0)               r8.0<1>:f     r33.0<1;1,0>:hf                 
        mov (8|M8)               r9.0<1>:f     r33.8<1;1,0>:hf                 
        mov (8|M0)               r2.0<1>:f     r32.0<1;1,0>:hf                  {$7.src}
        mov (8|M8)               r3.0<1>:f     r32.8<1;1,0>:hf                 
        add (16|M0)              acc0.0<1>:f   r108.0<1;1,0>:f   -r8.0<1;1,0>:f   {Compacted,F@3}
(W)     mov (1|M0)               a0.0<1>:ud    r6.3<0;1,0>:d                    {A@1}
        add (16|M0)              acc2.0<1>:f   r100.0<1;1,0>:f   -r2.0<1;1,0>:f   {Compacted,F@2}
        mov (16|M0)              r12.0<2>:hf   acc0.0<1;1,0>:f                 
(W)     mov (1|M0)               r4.0<1>:ud    r6.7<0;1,0>:ud                  
        mov (16|M0)              r10.0<2>:hf   acc2.0<1;1,0>:f                 
        mov (16|M0)              r10.1<2>:uw   r12.0<2;1,0>:uw                  {A@1}
(W)     send.ugm (1|M0)          null     r4      r10:2   a0.0        0x2200C704           {ExBSO,A@1,$8} // wr:1+2, rd:0; store.ugm.d64x8t.a32.bss[a0.0]
L7456:
        join (16|M0)                         L8320                                
L7472:
(W)     add (1|M0)               r4.0<1>:d     r6.4<0;1,0>:d     r77.7<0;1,0>:d   {$8.src}
        mov (8|M0)               r30.0<1>:hf   r116.0<1;1,0>:f                 
        mov (8|M8)               r30.8<1>:hf   r117.0<1;1,0>:f                 
        mov (8|M0)               r31.0<1>:hf   r124.0<1;1,0>:f                 
        mov (8|M8)               r31.8<1>:hf   r125.0<1;1,0>:f                 
(W)     mov (1|M0)               a0.0<1>:ud    r6.2<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r6.7<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
        sync.nop                             null                             {Compacted,$7.src}
        mov (16|M0)              r2.0<2>:uw    r30.0<1;1,0>:uw                  {A@3}
(W)     mov (1|M0)               r5.0<1>:ud    r6.7<0;1,0>:ud                   {I@2}
        mov (16|M0)              r2.1<2>:uw    r31.0<1;1,0>:uw                  {A@1}
(W)     send.ugm (1|M0)          null     r5      r2:2    a0.0        0x2200C704           {ExBSO,A@1,$9} // wr:1+2, rd:0; store.ugm.d64x8t.a32.bss[a0.0]
(f0.1)  goto (16|M0)                         L7840                  L7840                
L7664:
        mov (8|M0)               r8.0<1>:f     r31.0<1;1,0>:hf                 
        mov (8|M8)               r9.0<1>:f     r31.8<1;1,0>:hf                 
        mov (8|M0)               r2.0<1>:f     r30.0<1;1,0>:hf                  {$9.src}
        mov (8|M8)               r3.0<1>:f     r30.8<1;1,0>:hf                 
        add (16|M0)              acc0.0<1>:f   r124.0<1;1,0>:f   -r8.0<1;1,0>:f   {Compacted,F@3}
(W)     mov (1|M0)               a0.0<1>:ud    r6.3<0;1,0>:d                    {A@1}
        add (16|M0)              acc2.0<1>:f   r116.0<1;1,0>:f   -r2.0<1;1,0>:f   {Compacted,F@2}
        mov (16|M0)              r12.0<2>:hf   acc0.0<1;1,0>:f                 
(W)     mov (1|M0)               r4.0<1>:ud    r6.7<0;1,0>:ud                  
        mov (16|M0)              r10.0<2>:hf   acc2.0<1;1,0>:f                 
        mov (16|M0)              r10.1<2>:uw   r12.0<2;1,0>:uw                  {A@1}
(W)     send.ugm (1|M0)          null     r4      r10:2   a0.0        0x2200C704           {ExBSO,A@1,$11} // wr:1+2, rd:0; store.ugm.d64x8t.a32.bss[a0.0]
L7840:
        join (16|M0)                         L8320                                
L7856:
(W)     add (1|M0)               r4.0<1>:d     r6.4<0;1,0>:d     r77.6<0;1,0>:d   {$11.src}
        mov (8|M0)               r28.0<1>:hf   r14.0<1;1,0>:f                  
        mov (8|M8)               r28.8<1>:hf   r15.0<1;1,0>:f                  
        mov (8|M0)               r29.0<1>:hf   r18.0<1;1,0>:f                  
        mov (8|M8)               r29.8<1>:hf   r19.0<1;1,0>:f                  
(W)     mov (1|M0)               a0.0<1>:ud    r6.2<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r6.4<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
        sync.nop                             null                             {Compacted,$9.src}
        mov (16|M0)              r2.0<2>:uw    r28.0<1;1,0>:uw                  {A@3}
(W)     mov (1|M0)               r5.0<1>:ud    r6.4<0;1,0>:ud                   {I@2}
        mov (16|M0)              r2.1<2>:uw    r29.0<1;1,0>:uw                  {A@1}
(W)     send.ugm (1|M0)          null     r5      r2:2    a0.0        0x2200C704           {ExBSO,A@1,$14} // wr:1+2, rd:0; store.ugm.d64x8t.a32.bss[a0.0]
(f0.1)  goto (16|M0)                         L8224                  L8224                
L8048:
        mov (8|M0)               r8.0<1>:f     r29.0<1;1,0>:hf                 
        mov (8|M8)               r9.0<1>:f     r29.8<1;1,0>:hf                 
        mov (8|M0)               r2.0<1>:f     r28.0<1;1,0>:hf                  {$14.src}
        mov (8|M8)               r3.0<1>:f     r28.8<1;1,0>:hf                 
        add (16|M0)              acc0.0<1>:f   r18.0<1;1,0>:f    -r8.0<1;1,0>:f   {Compacted,F@3}
(W)     mov (1|M0)               a0.0<1>:ud    r6.3<0;1,0>:d                    {A@1}
        add (16|M0)              acc2.0<1>:f   r14.0<1;1,0>:f    -r2.0<1;1,0>:f   {Compacted,F@2}
        mov (16|M0)              r12.0<2>:hf   acc0.0<1;1,0>:f                 
(W)     mov (1|M0)               r4.0<1>:ud    r6.4<0;1,0>:ud                  
        mov (16|M0)              r10.0<2>:hf   acc2.0<1;1,0>:f                 
        mov (16|M0)              r10.1<2>:uw   r12.0<2;1,0>:uw                  {A@1}
(W)     send.ugm (1|M0)          null     r4      r10:2   a0.0        0x2200C704           {ExBSO,A@1,$12} // wr:1+2, rd:0; store.ugm.d64x8t.a32.bss[a0.0]
L8224:
        join (16|M0)                         L8320                                
L8240:
        add (16|M0)              r2.0<1>:d     r88.0<1;1,0>:d    1920:w               {Compacted,$14.src}
        cmp (16|M0)   (lt)f1.1   null<1>:d     r2.0<1;1,0>:ud    r77.2<0;1,0>:ud  {I@1}
        add (16|M0)              r44.0<1>:d    r88.0<1;1,0>:d    1024:w               {Compacted}
        mov (16|M0)              r88.0<1>:f    r44.0<1;1,0>:f                   {Compacted,I@1}
(~f1.1) goto (16|M0)                         L8320                  L8320                
L8296:
        mov (16|M0)              r88.0<1>:f    r44.0<1;1,0>:f                   {Compacted}
(W)     jmpi                                 L3232                                
L8320:
        join (16|M0)                         L8336                                
L8336:
        cmp (16|M0)   (lt)f0.1   null<1>:d     r88.0<1;1,0>:ud   r77.2<0;1,0>:ud  {F@1}
(~f0.1) goto (16|M0)                         L8960                  L8960                
L8368:
        sync.allrd                           ($1,$3,$5,$7,$9,$14)                
(W)     and (1|M0)               r2.0<1>:d     r5.5<0;1,0>:d     2:w               {Compacted,$15.src}
(W)     cmp (16|M0)   (eq)f0.1   null<1>:d     r2.0<0;1,0>:d     0:w               {I@1}
L8408:
        shl (16|M0)              r2.0<1>:d     r88.0<1;1,0>:d    3:w               {Compacted,$1.src}
        sync.nop                             null                             {Compacted,$10.dst}
(W)     mov (1|M0)               a0.0<1>:ud    r6.0<0;1,0>:d                    {A@1}
        add3 (16|M0)             r8.0<1>:d     r5.6<0;0>:d       r77.3<0;0>:d      r2.0<1>:d        {I@2}
        add3 (16|M0)             r14.0<1>:d    r5.7<0;0>:d       r77.4<0;0>:d      r2.0<1>:d       
        sync.allrd                           ($0,$2,$4,$6,$8,$11,$12,$14)                
        send.ugm (16|M0)         r10      r8      null:0  a0.0        0x24401500           {ExBSO,A@2,$3} // wr:2+0, rd:4; load.ugm.d32x2.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r6.1<0;1,0>:d                    {A@1}
        add (16|M0)              r24.0<1>:d    r6.6<0;1,0>:d     r88.0<1;1,0>:d   {Compacted}
        sync.nop                             null                             {Compacted,$15.src}
        shl (16|M0)              r42.0<1>:d    r24.0<1;1,0>:d    2:w               {Compacted,I@1}
        sync.nop                             null                             {Compacted,$13.src}
        send.ugm (16|M0)         r16      r14     null:0  a0.0        0x24401500           {ExBSO,$4} // wr:2+0, rd:4; load.ugm.d32x2.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r6.2<0;1,0>:d                    {A@1}
        mul (16|M0)              acc0.0<1>:f   r10.0<1;1,0>:f    r6.5<0;1,0>:f    {Compacted,$3.dst}
        mul (16|M0)              acc2.0<1>:f   r12.0<1;1,0>:f    r6.5<0;1,0>:f    {Compacted}
        mul (16|M0)              r26.0<1>:f    acc0.0<1;1,0>:f   r16.0<1;1,0>:f   {Compacted,$4.dst}
        mul (16|M0)              r22.0<1>:f    acc2.0<1;1,0>:f   r18.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r20.0<1>:hf   r26.0<1;1,0>:f                   {F@2}
        mov (8|M8)               r20.8<1>:hf   r27.0<1;1,0>:f                  
        mov (8|M0)               r21.0<1>:hf   r22.0<1;1,0>:f                   {F@3}
        mov (8|M8)               r21.8<1>:hf   r23.0<1;1,0>:f                  
        mov (16|M0)              r2.0<2>:uw    r20.0<1;1,0>:uw                  {A@3}
        mov (16|M0)              r2.1<2>:uw    r21.0<1;1,0>:uw                  {A@1}
        send.ugm (16|M0)         null     r42     r2:2    a0.0        0x24000504           {ExBSO,A@1,$1} // wr:2+2, rd:0; store.ugm.d32.a32.bss[a0.0]
(f0.1)  goto (16|M0)                         L8904                  L8904                
L8744:
        mov (8|M0)               r8.0<1>:f     r21.0<1;1,0>:hf                 
        mov (8|M8)               r9.0<1>:f     r21.8<1;1,0>:hf                 
        mov (8|M0)               r2.0<1>:f     r20.0<1;1,0>:hf                  {$1.src}
        mov (8|M8)               r3.0<1>:f     r20.8<1;1,0>:hf                 
        add (16|M0)              acc0.0<1>:f   r22.0<1;1,0>:f    -r8.0<1;1,0>:f   {Compacted,F@3}
(W)     mov (1|M0)               a0.0<1>:ud    r6.3<0;1,0>:d                    {A@1}
        add (16|M0)              acc2.0<1>:f   r26.0<1;1,0>:f    -r2.0<1;1,0>:f   {Compacted,F@2}
        mov (16|M0)              r12.0<2>:hf   acc0.0<1;1,0>:f                 
        mov (16|M0)              r10.0<2>:hf   acc2.0<1;1,0>:f                 
        mov (16|M0)              r10.1<2>:uw   r12.0<2;1,0>:uw                  {A@1}
        send.ugm (16|M0)         null     r42     r10:2   a0.0        0x24000504           {ExBSO,A@1,$15} // wr:2+2, rd:0; store.ugm.d32.a32.bss[a0.0]
L8904:
        join (16|M0)                         L8960                                
L8920:
        add (16|M0)              r88.0<1>:d    r88.0<1;1,0>:d    128:w               {Compacted}
        cmp (16|M0)   (lt)f0.0   null<1>:d     r88.0<1;1,0>:ud   r77.2<0;1,0>:ud  {I@1}
(f0.0)  goto.b (16|M0)                       L8960                  L8408                
L8960:
        join (16|M0)                         L8976                                
L8976:
(W)     mov (8|M0)               r127.0<1>:f   r114.0<1;1,0>:f                  {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L9000:
(W)     mov (16|M0)              null<1>:ud    0x886578AB:ud                             
(W)     mov (16|M0)              null<1>:ud    0x6C5FF937:ud                             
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
