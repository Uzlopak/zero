L0:
(W)     mov (8|M0)               r255.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r255.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r255.2<1>:ud  r255.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r255    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r3.0<1>:ud    r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     shl (1|M0)               r2.5<1>:d     r3.1<0;1,0>:d     4:w               {A@1}
(W)     shr (1|M0)               r2.7<1>:ud    r1.7<0;1,0>:ud    5:w              
(W)     add (1|M0)               r2.6<1>:d     r3.8<0;1,0>:ub    r2.5<0;1,0>:d    {I@2}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r2.6<0;1,0>:ud    r2.7<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L3992                  L3992                
L192:
(W)     shl (1|M0)               r4.0<1>:d     r3.6<0;1,0>:d     3:w               {Compacted}
(W)     add (1|M0)               r4.1<1>:d     r1.6<0;1,0>:d     -1:w              
(W)     shl (1|M0)               r4.2<1>:d     r2.6<0;1,0>:d     7:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r4.5<1>:d     r4.0<0;1,0>:d     1:w               {Compacted,I@4}
(W)     sel (1|M0)    (lt)f0.0   r4.3<1>:ud    r4.0<0;1,0>:ud    r4.1<0;1,0>:ud   {I@4}
(W)     add (1|M0)               r5.1<1>:d     r4.0<0;1,0>:d     2:w               {Compacted}
(W)     add (1|M0)               r5.4<1>:d     r4.0<0;1,0>:d     3:w               {Compacted}
(W)     add (1|M0)               r5.7<1>:d     r4.0<0;1,0>:d     4:w               {Compacted}
(W)     sel (1|M0)    (lt)f0.0   r4.6<1>:ud    r4.5<0;1,0>:ud    r4.1<0;1,0>:ud   {I@5}
(W)     mul (1|M0)               acc0.0<1>:d   r4.3<0;1,0>:d     r1.14<0;1,0>:uw  {I@5}
(W)     sel (1|M0)    (lt)f0.0   r5.2<1>:ud    r5.1<0;1,0>:ud    r4.1<0;1,0>:ud   {I@5}
(W)     sel (1|M0)    (lt)f0.0   r5.5<1>:ud    r5.4<0;1,0>:ud    r4.1<0;1,0>:ud   {I@5}
(W)     mach (1|M0)              r5.0<1>:d     r4.3<0;1,0>:d     r1.7<0;1,0>:d   
(W)     mul (1|M0)               acc0.0<1>:d   r4.6<0;1,0>:d     r1.14<0;1,0>:uw  {I@5}
(W)     sel (1|M0)    (lt)f0.0   r10.1<1>:ud   r5.7<0;1,0>:ud    r4.1<0;1,0>:ud  
(W)     add (1|M0)               r10.3<1>:d    r4.0<0;1,0>:d     5:w               {Compacted}
(W)     mach (1|M0)              r23.0<1>:d    r4.6<0;1,0>:d     r1.7<0;1,0>:d   
(W)     shl (1|M0)               r4.4<1>:d     r5.0<0;1,0>:d     2:w               {Compacted,I@5}
(W)     mul (1|M0)               acc0.0<1>:d   r5.2<0;1,0>:d     r1.14<0;1,0>:uw 
(W)     add (1|M0)               r10.6<1>:d    r4.0<0;1,0>:d     6:w               {Compacted}
(W)     sel (1|M0)    (lt)f0.0   r10.4<1>:ud   r10.3<0;1,0>:ud   r4.1<0;1,0>:ud   {I@5}
(W)     shl (1|M0)               r4.7<1>:d     r23.0<0;1,0>:d    2:w               {Compacted,I@5}
(W)     mach (1|M0)              r41.0<1>:d    r5.2<0;1,0>:d     r1.7<0;1,0>:d   
(W)     add (1|M0)               r10.0<1>:d    r4.2<0;1,0>:d     r4.4<0;1,0>:d    {I@6}
(W)     mul (1|M0)               acc0.0<1>:d   r5.5<0;1,0>:d     r1.14<0;1,0>:uw 
(W)     sel (1|M0)    (lt)f0.0   r10.7<1>:ud   r10.6<0;1,0>:ud   r4.1<0;1,0>:ud   {I@6}
(W)     add (1|M0)               r28.0<1>:d    r4.2<0;1,0>:d     r4.7<0;1,0>:d    {I@5}
(W)     shl (1|M0)               r5.3<1>:d     r41.0<0;1,0>:d    2:w               {Compacted,I@5}
(W)     send.ugm (1|M0)          r6       r10     null:0  a0.0        0x2240E500           {ExBSO,A@3,$1} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     mach (1|M0)              r55.0<1>:d    r5.5<0;1,0>:d     r1.7<0;1,0>:d   
(W)     mul (1|M0)               acc0.0<1>:d   r10.1<0;1,0>:d    r1.14<0;1,0>:uw 
(W)     send.ugm (1|M0)          r24      r28     null:0  a0.0        0x2240E500           {ExBSO,A@4,$2} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     add (1|M0)               r46.0<1>:d    r4.2<0;1,0>:d     r5.3<0;1,0>:d    {I@3}
(W)     mach (1|M0)              r69.0<1>:d    r10.1<0;1,0>:d    r1.7<0;1,0>:d   
(W)     shl (1|M0)               r5.6<1>:d     r55.0<0;1,0>:d    2:w               {Compacted,I@4}
(W)     mul (1|M0)               acc0.0<1>:d   r10.4<0;1,0>:d    r1.14<0;1,0>:uw 
(W)     add (1|M0)               r11.5<1>:d    r4.0<0;1,0>:d     7:w               {Compacted}
(W)     send.ugm (1|M0)          r42      r46     null:0  a0.0        0x2240E500           {ExBSO,A@5,$3} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$1.src}
(W)     shl (1|M0)               r10.2<1>:d    r69.0<0;1,0>:d    2:w               {Compacted,I@4}
(W)     add (1|M0)               r60.0<1>:d    r4.2<0;1,0>:d     r5.6<0;1,0>:d    {I@4}
(W)     mach (1|M0)              r83.0<1>:d    r10.4<0;1,0>:d    r1.7<0;1,0>:d   
(W)     mul (1|M0)               acc0.0<1>:d   r10.7<0;1,0>:d    r1.14<0;1,0>:uw 
(W)     sel (1|M0)    (lt)f0.0   r11.6<1>:ud   r11.5<0;1,0>:ud   r4.1<0;1,0>:ud   {I@5}
(W)     add (1|M0)               r74.0<1>:d    r4.2<0;1,0>:d     r10.2<0;1,0>:d   {I@5}
(W)     send.ugm (1|M0)          r56      r60     null:0  a0.0        0x2240E500           {ExBSO,A@5,$4} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     shl (1|M0)               r10.5<1>:d    r83.0<0;1,0>:d    2:w               {Compacted,I@4}
(W)     mach (1|M0)              r97.0<1>:d    r10.7<0;1,0>:d    r1.7<0;1,0>:d   
(W)     mul (1|M0)               acc0.0<1>:d   r11.6<0;1,0>:d    r1.14<0;1,0>:uw  {I@4}
(W)     send.ugm (1|M0)          r70      r74     null:0  a0.0        0x2240E500           {ExBSO,A@4,$5} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     add (1|M0)               r88.0<1>:d    r4.2<0;1,0>:d     r10.5<0;1,0>:d   {I@3}
(W)     shl (1|M0)               r11.4<1>:d    r97.0<0;1,0>:d    2:w               {Compacted,I@3}
(W)     mach (1|M0)              r111.0<1>:d   r11.6<0;1,0>:d    r1.7<0;1,0>:d   
(W)     send.ugm (1|M0)          r84      r88     null:0  a0.0        0x2240E500           {ExBSO,A@3,$6} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     add (1|M0)               r102.0<1>:d   r4.2<0;1,0>:d     r11.4<0;1,0>:d   {I@2}
(W)     shl (1|M0)               r11.7<1>:d    r111.0<0;1,0>:d   2:w               {Compacted,I@2}
(W)     send.ugm (1|M0)          r98      r102    null:0  a0.0        0x2240E500           {ExBSO,A@2,$7} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     add (1|M0)               r116.0<1>:d   r4.2<0;1,0>:d     r11.7<0;1,0>:d   {I@1}
(W)     send.ugm (1|M0)          r112     r116    null:0  a0.0        0x2240E500           {ExBSO,A@1,$8} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        mov (8|M0)               r11.0<1>:hf   r6.0<1;1,0>:f                    {$1.dst}
        mov (8|M0)               r12.0<1>:hf   r7.0<1;1,0>:f                   
        mov (8|M0)               r13.0<1>:hf   r8.0<1;1,0>:f                   
        mov (8|M0)               r29.0<1>:hf   r24.0<1;1,0>:f                   {$2.dst}
        mov (8|M0)               r30.0<1>:hf   r25.0<1;1,0>:f                  
        mov (8|M0)               r14.0<1>:hf   r9.0<1;1,0>:f                   
        mov (8|M0)               r31.0<1>:hf   r26.0<1;1,0>:f                  
        mov (8|M0)               r32.0<1>:hf   r27.0<1;1,0>:f                  
        mov (8|M0)               acc0.0<1>:f   r11.0<1;1,0>:hf                  {F@7}
        mov (8|M0)               acc1.0<1>:f   r12.0<1;1,0>:hf                  {F@7}
        mov (8|M0)               acc2.0<1>:f   r29.0<1;1,0>:hf                  {F@7}
        mov (8|M0)               acc3.0<1>:f   r30.0<1;1,0>:hf                  {F@7}
        mov (8|M0)               acc4.0<1>:f   r13.0<1;1,0>:hf                 
        mov (8|M0)               acc5.0<1>:f   r14.0<1;1,0>:hf                  {F@7}
        mov (8|M0)               acc6.0<1>:f   r31.0<1;1,0>:hf                  {F@7}
        mov (8|M0)               acc7.0<1>:f   r32.0<1;1,0>:hf                  {F@7}
        mov (8|M0)               r47.0<1>:hf   r42.0<1;1,0>:f                   {$3.dst}
        add (8|M0)               r15.0<1>:f    r6.0<1;1,0>:f     -acc0.0<1;1,0>:f
        add (8|M0)               r16.0<1>:f    r7.0<1;1,0>:f     -acc1.0<1;1,0>:f
        add (8|M0)               r33.0<1>:f    r24.0<1;1,0>:f    -acc2.0<1;1,0>:f
        add (8|M0)               r34.0<1>:f    r25.0<1;1,0>:f    -acc3.0<1;1,0>:f
        mov (8|M0)               r49.0<1>:hf   r44.0<1;1,0>:f                  
        add (8|M0)               r17.0<1>:f    r8.0<1;1,0>:f     -acc4.0<1;1,0>:f
        add (8|M0)               r18.0<1>:f    r9.0<1;1,0>:f     -acc5.0<1;1,0>:f
        add (8|M0)               r35.0<1>:f    r26.0<1;1,0>:f    -acc6.0<1;1,0>:f
        add (8|M0)               r36.0<1>:f    r27.0<1;1,0>:f    -acc7.0<1;1,0>:f
        mov (8|M0)               r48.0<1>:hf   r43.0<1;1,0>:f                  
        mov (8|M0)               acc0.0<1>:f   r47.0<1;1,0>:hf                  {F@7}
        mov (8|M0)               r19.0<1>:hf   r15.0<1;1,0>:f                   {F@7}
        mov (8|M0)               r20.0<1>:hf   r16.0<1;1,0>:f                   {F@7}
        mov (8|M0)               r37.0<1>:hf   r33.0<1;1,0>:f                   {F@7}
        mov (8|M0)               r38.0<1>:hf   r34.0<1;1,0>:f                   {F@7}
        mov (8|M0)               r50.0<1>:hf   r45.0<1;1,0>:f                  
        mov (8|M0)               acc1.0<1>:f   r49.0<1;1,0>:hf                 
        mov (8|M0)               r21.0<1>:hf   r17.0<1;1,0>:f                  
        mov (8|M0)               r22.0<1>:hf   r18.0<1;1,0>:f                  
        mov (8|M0)               r39.0<1>:hf   r35.0<1;1,0>:f                  
        mov (8|M0)               r40.0<1>:hf   r36.0<1;1,0>:f                  
        mov (8|M0)               r126.0<1>:hf  r11.0<1;1,0>:hf                 
        mov (8|M0)               r126.8<1>:uw  r12.0<1;1,0>:uw                 
        mov (8|M0)               r127.0<1>:hf  r29.0<1;1,0>:hf                 
        mov (8|M0)               r127.8<1>:uw  r30.0<1;1,0>:uw                 
        mov (8|M0)               r61.0<1>:hf   r56.0<1;1,0>:f                   {$4.dst}
        mov (8|M0)               acc2.0<1>:f   r48.0<1;1,0>:hf                 
        add (8|M0)               r51.0<1>:f    r42.0<1;1,0>:f    -acc0.0<1;1,0>:f
        mov (8|M0)               r135.0<1>:hf  r19.0<1;1,0>:hf                 
        mov (8|M0)               r135.8<1>:uw  r20.0<1;1,0>:uw                 
        mov (8|M0)               r136.0<1>:hf  r37.0<1;1,0>:hf                 
        mov (8|M0)               r136.8<1>:uw  r38.0<1;1,0>:uw                 
        mov (8|M0)               r144.0<1>:hf  r13.0<1;1,0>:hf                 
        mov (8|M0)               r144.8<1>:uw  r14.0<1;1,0>:uw                 
        mov (8|M0)               r145.0<1>:hf  r31.0<1;1,0>:hf                 
        mov (8|M0)               r145.8<1>:uw  r32.0<1;1,0>:uw                 
        mov (8|M0)               r63.0<1>:hf   r58.0<1;1,0>:f                  
        mov (8|M0)               acc0.0<1>:f   r50.0<1;1,0>:hf                 
        add (8|M0)               r53.0<1>:f    r44.0<1;1,0>:f    -acc1.0<1;1,0>:f
        mov (8|M0)               r153.0<1>:hf  r21.0<1;1,0>:hf                 
        mov (8|M0)               r153.8<1>:uw  r22.0<1;1,0>:uw                 
        mov (8|M0)               r154.0<1>:hf  r39.0<1;1,0>:hf                 
        mov (8|M0)               r154.8<1>:uw  r40.0<1;1,0>:uw                 
        mov (8|M0)               r128.0<1>:hf  r47.0<1;1,0>:hf                 
        mov (8|M0)               r62.0<1>:hf   r57.0<1;1,0>:f                  
        mov (8|M0)               acc1.0<1>:f   r61.0<1;1,0>:hf                 
        add (8|M0)               r52.0<1>:f    r43.0<1;1,0>:f    -acc2.0<1;1,0>:f
        mov (8|M0)               r137.0<1>:hf  r51.0<1;1,0>:f                  
        mov (8|M0)               r146.0<1>:hf  r49.0<1;1,0>:hf                 
        mov (8|M0)               r64.0<1>:hf   r59.0<1;1,0>:f                  
        mov (8|M0)               acc2.0<1>:f   r63.0<1;1,0>:hf                 
        add (8|M0)               r54.0<1>:f    r45.0<1;1,0>:f    -acc0.0<1;1,0>:f
        mov (8|M0)               r155.0<1>:hf  r53.0<1;1,0>:f                  
        mov (8|M0)               r128.8<1>:uw  r48.0<1;1,0>:uw                 
        mov (8|M0)               r75.0<1>:hf   r70.0<1;1,0>:f                   {$5.dst}
        mov (8|M0)               acc0.0<1>:f   r62.0<1;1,0>:hf                  {F@7}
        add (8|M0)               r65.0<1>:f    r56.0<1;1,0>:f    -acc1.0<1;1,0>:f
        mov (8|M0)               r137.8<1>:hf  r52.0<1;1,0>:f                   {F@7}
        mov (8|M0)               r146.8<1>:uw  r50.0<1;1,0>:uw                 
        mov (8|M0)               r77.0<1>:hf   r72.0<1;1,0>:f                  
        mov (8|M0)               acc1.0<1>:f   r64.0<1;1,0>:hf                  {F@7}
        add (8|M0)               r67.0<1>:f    r58.0<1;1,0>:f    -acc2.0<1;1,0>:f
        mov (8|M0)               r155.8<1>:hf  r54.0<1;1,0>:f                   {F@7}
        mov (8|M0)               r129.0<1>:hf  r61.0<1;1,0>:hf                 
        mov (8|M0)               r76.0<1>:hf   r71.0<1;1,0>:f                  
        mov (8|M0)               acc2.0<1>:f   r75.0<1;1,0>:hf                  {F@7}
        add (8|M0)               r66.0<1>:f    r57.0<1;1,0>:f    -acc0.0<1;1,0>:f
        mov (8|M0)               r138.0<1>:hf  r65.0<1;1,0>:f                   {F@7}
        mov (8|M0)               r147.0<1>:hf  r63.0<1;1,0>:hf                 
        mov (8|M0)               r78.0<1>:hf   r73.0<1;1,0>:f                  
        mov (8|M0)               acc0.0<1>:f   r77.0<1;1,0>:hf                  {F@7}
        add (8|M0)               r68.0<1>:f    r59.0<1;1,0>:f    -acc1.0<1;1,0>:f
        mov (8|M0)               r156.0<1>:hf  r67.0<1;1,0>:f                   {F@7}
        mov (8|M0)               r129.8<1>:uw  r62.0<1;1,0>:uw                 
        mov (8|M0)               r89.0<1>:hf   r84.0<1;1,0>:f                   {$6.dst}
        mov (8|M0)               acc1.0<1>:f   r76.0<1;1,0>:hf                  {F@7}
        add (8|M0)               r79.0<1>:f    r70.0<1;1,0>:f    -acc2.0<1;1,0>:f
        mov (8|M0)               r138.8<1>:hf  r66.0<1;1,0>:f                   {F@7}
        mov (8|M0)               r147.8<1>:uw  r64.0<1;1,0>:uw                 
        mov (8|M0)               r91.0<1>:hf   r86.0<1;1,0>:f                  
        mov (8|M0)               acc2.0<1>:f   r78.0<1;1,0>:hf                  {F@7}
        add (8|M0)               r81.0<1>:f    r72.0<1;1,0>:f    -acc0.0<1;1,0>:f
        mov (8|M0)               r156.8<1>:hf  r68.0<1;1,0>:f                   {F@7}
        mov (8|M0)               r130.0<1>:hf  r75.0<1;1,0>:hf                 
        mov (8|M0)               r90.0<1>:hf   r85.0<1;1,0>:f                  
        mov (8|M0)               acc0.0<1>:f   r89.0<1;1,0>:hf                  {F@7}
        add (8|M0)               r80.0<1>:f    r71.0<1;1,0>:f    -acc1.0<1;1,0>:f
        mov (8|M0)               r139.0<1>:hf  r79.0<1;1,0>:f                   {F@7}
        mov (8|M0)               r148.0<1>:hf  r77.0<1;1,0>:hf                 
        mov (8|M0)               r92.0<1>:hf   r87.0<1;1,0>:f                  
        mov (8|M0)               r95.0<1>:f    r91.0<1;1,0>:hf                  {F@7}
        add (8|M0)               r82.0<1>:f    r73.0<1;1,0>:f    -acc2.0<1;1,0>:f
        mov (8|M0)               r157.0<1>:hf  r81.0<1;1,0>:f                   {F@7}
        mov (8|M0)               r130.8<1>:uw  r76.0<1;1,0>:uw                 
        mov (8|M0)               r103.0<1>:hf  r98.0<1;1,0>:f                   {$7.dst}
        mov (8|M0)               acc2.0<1>:f   r90.0<1;1,0>:hf                  {F@7}
        add (8|M0)               r93.0<1>:f    r84.0<1;1,0>:f    -acc0.0<1;1,0>:f
        mov (8|M0)               r139.8<1>:hf  r80.0<1;1,0>:f                   {F@7}
(W)     mul (1|M0)               acc0.0<1>:d   r3.6<0;1,0>:d     r1.14<0;1,0>:uw  {F@2}
        mov (8|M0)               r148.8<1>:uw  r78.0<1;1,0>:uw                 
        mov (8|M0)               r105.0<1>:hf  r100.0<1;1,0>:f                 
        mov (8|M0)               acc3.0<1>:f   r92.0<1;1,0>:hf                 
        add (8|M0)               r95.0<1>:f    r86.0<1;1,0>:f    -r95.0<1;1,0>:f  {Compacted}
        mov (8|M0)               r157.8<1>:hf  r82.0<1;1,0>:f                  
(W)     mach (1|M0)              r125.0<1>:d   r3.6<0;1,0>:d     r1.7<0;1,0>:d   
        mov (8|M0)               r131.0<1>:hf  r89.0<1;1,0>:hf                 
        mov (8|M0)               r104.0<1>:hf  r99.0<1;1,0>:f                  
        mov (8|M0)               acc0.0<1>:f   r103.0<1;1,0>:hf                 {A@1}
        add (8|M0)               r94.0<1>:f    r85.0<1;1,0>:f    -acc2.0<1;1,0>:f
        mov (8|M0)               r140.0<1>:hf  r93.0<1;1,0>:f                  
        mov (8|M0)               r149.0<1>:hf  r91.0<1;1,0>:hf                 
        mov (8|M0)               r106.0<1>:hf  r101.0<1;1,0>:f                 
        mov (8|M0)               acc1.0<1>:f   r105.0<1;1,0>:hf                 {F@7}
        add (8|M0)               r96.0<1>:f    r87.0<1;1,0>:f    -acc3.0<1;1,0>:f
        mov (8|M0)               r158.0<1>:hf  r95.0<1;1,0>:f                   {F@7}
(W)     shl (1|M0)               r12.5<1>:d    r2.6<0;1,0>:d     8:w              
(W)     shl (1|M0)               r12.4<1>:d    r125.0<0;1,0>:d   3:w               {Compacted}
        mov (8|M0)               r131.8<1>:uw  r90.0<1;1,0>:uw                 
        mov (8|M0)               r117.0<1>:hf  r112.0<1;1,0>:f                  {$8.dst}
        mov (8|M0)               acc2.0<1>:f   r104.0<1;1,0>:hf                 {F@7}
        add (8|M0)               r107.0<1>:f   r98.0<1;1,0>:f    -acc0.0<1;1,0>:f
        mov (8|M0)               r140.8<1>:hf  r94.0<1;1,0>:f                   {F@7}
        mov (8|M0)               r149.8<1>:uw  r92.0<1;1,0>:uw                 
        mov (8|M0)               r119.0<1>:hf  r114.0<1;1,0>:f                 
        mov (8|M0)               acc0.0<1>:f   r106.0<1;1,0>:hf                 {F@7}
        add (8|M0)               r109.0<1>:f   r100.0<1;1,0>:f   -acc1.0<1;1,0>:f
        mov (8|M0)               r158.8<1>:hf  r96.0<1;1,0>:f                   {F@7}
(W)     add (1|M0)               r12.6<1>:d    r12.4<0;1,0>:d    r12.5<0;1,0>:d   {I@3}
        mov (8|M0)               r132.0<1>:hf  r103.0<1;1,0>:hf                
        mov (8|M0)               r118.0<1>:hf  r113.0<1;1,0>:f                 
        mov (8|M0)               acc1.0<1>:f   r117.0<1;1,0>:hf                 {F@7}
        add (8|M0)               r108.0<1>:f   r99.0<1;1,0>:f    -acc2.0<1;1,0>:f
        mov (8|M0)               r141.0<1>:hf  r107.0<1;1,0>:f                  {F@7}
        mov (8|M0)               r150.0<1>:hf  r105.0<1;1,0>:hf                
        mov (8|M0)               r120.0<1>:hf  r115.0<1;1,0>:f                 
        mov (8|M0)               acc2.0<1>:f   r119.0<1;1,0>:hf                 {F@7}
        add (8|M0)               r110.0<1>:f   r101.0<1;1,0>:f   -acc0.0<1;1,0>:f
        mov (8|M0)               r159.0<1>:hf  r109.0<1;1,0>:f                  {F@7}
(W)     shl (1|M0)               r12.7<1>:d    r12.6<0;1,0>:d    1:w               {I@1}
        mov (8|M0)               r132.8<1>:uw  r104.0<1;1,0>:uw                
        mov (8|M0)               acc0.0<1>:f   r118.0<1;1,0>:hf                 {F@7}
        add (8|M0)               r121.0<1>:f   r112.0<1;1,0>:f   -acc1.0<1;1,0>:f
        mov (8|M0)               r141.8<1>:hf  r108.0<1;1,0>:f                  {F@7}
        mov (8|M0)               r150.8<1>:uw  r106.0<1;1,0>:uw                
        mov (8|M0)               acc1.0<1>:f   r120.0<1;1,0>:hf                 {F@7}
        add (8|M0)               r123.0<1>:f   r114.0<1;1,0>:f   -acc2.0<1;1,0>:f
        mov (8|M0)               r159.8<1>:hf  r110.0<1;1,0>:f                  {F@7}
(W)     add (2|M0)               r14.4<1>:d    r2.0<1;1,0>:d     r12.7<0;1,0>:d   {I@3}
        mov (8|M0)               r133.0<1>:hf  r117.0<1;1,0>:hf                
        add (8|M0)               r122.0<1>:f   r113.0<1;1,0>:f   -acc0.0<1;1,0>:f
        mov (8|M0)               r142.0<1>:hf  r121.0<1;1,0>:f                  {F@7}
(W)     mov (1|M0)               a0.2<1>:ud    r2.3<0;1,0>:d                    {A@1}
(W)     add3 (1|M0)              r13.4<1>:d    r2.0<0;0>:d       r12.7<0;0>:d      256:w              
        mov (8|M0)               r151.0<1>:hf  r119.0<1;1,0>:hf                
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
(W)     add3 (1|M0)              r13.5<1>:d    r2.1<0;0>:d       r12.7<0;0>:d      256:w              
        add (8|M0)               r124.0<1>:f   r115.0<1;1,0>:f   -acc1.0<1;1,0>:f
        mov (8|M0)               r160.0<1>:hf  r123.0<1;1,0>:f                  {F@7}
(W)     mov (1|M0)               r134.0<1>:ud  r14.4<0;1,0>:ud                  {I@5}
        mov (8|M0)               r133.8<1>:uw  r118.0<1;1,0>:uw                
(W)     mov (1|M0)               r143.0<1>:ud  r14.5<0;1,0>:ud                 
        mov (8|M0)               r142.8<1>:hf  r122.0<1;1,0>:f                  {F@5}
(W)     mov (1|M0)               r152.0<1>:ud  r13.4<0;1,0>:ud                  {I@6}
        mov (8|M0)               r151.8<1>:uw  r120.0<1;1,0>:uw                
(W)     mov (1|M0)               r161.0<1>:ud  r13.5<0;1,0>:ud                  {I@6}
        mov (8|M0)               r160.8<1>:hf  r124.0<1;1,0>:f                  {F@3}
(W)     send.ugm (1|M0)          null     r134    r126:8  a0.2        0x2200E704           {ExBSO,A@5,$9} // wr:1+8, rd:0; store.ugm.d64x32t.a32.bss[a0.2]
(W)     send.ugm (1|M0)          null     r143    r135:8  a0.0        0x2200E704           {ExBSO,A@2,$10} // wr:1+8, rd:0; store.ugm.d64x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r152    r144:8  a0.2        0x2200E704           {ExBSO,A@2,$11} // wr:1+8, rd:0; store.ugm.d64x32t.a32.bss[a0.2]
(W)     send.ugm (1|M0)          null     r161    r153:8  a0.0        0x2200E704           {ExBSO,A@1,$12} // wr:1+8, rd:0; store.ugm.d64x32t.a32.bss[a0.0]
L3992:
        join (8|M0)                          L4008                                
L4008:
(W)     mov (8|M0)               r255.0<1>:f   r3.0<1;1,0>:f                    {Compacted}
(W)     send.gtwy (1|M0)         null     r255    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L4032:
(W)     mov (16|M0)              null<1>:ud    0xCD590E8B:ud                             
(W)     mov (16|M0)              null<1>:ud    0x9ECAAC85:ud                             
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
