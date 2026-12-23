L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r118.0<1>:ud  r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     shl (1|M0)               r2.5<1>:d     r118.1<0;1,0>:d   4:w               {A@1}
(W)     shr (1|M0)               r3.0<1>:ud    r1.7<0;1,0>:ud    5:w              
(W)     add (1|M0)               r119.0<1>:d   r118.8<0;1,0>:ub  r2.5<0;1,0>:d    {I@2}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r119.0<0;1,0>:ud  r3.0<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L3720                  L3720                
L192:
(W)     shl (1|M0)               r2.5<1>:d     r118.6<0;1,0>:d   3:w              
(W)     add (1|M0)               r3.0<1>:d     r1.6<0;1,0>:d     -1:w               {Compacted}
(W)     add (1|M0)               r4.0<1>:d     r2.5<0;1,0>:d     1:w               {Compacted,I@2}
(W)     sel (1|M0)    (lt)f0.0   r5.0<1>:ud    r2.5<0;1,0>:ud    r3.0<0;1,0>:ud   {I@2}
(W)     sel (1|M0)    (lt)f0.0   r6.0<1>:ud    r4.0<0;1,0>:ud    r3.0<0;1,0>:ud   {I@2}
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r1.14<0;1,0>:uw  {Compacted,I@2}
(W)     add (1|M0)               r8.0<1>:d     r2.5<0;1,0>:d     2:w               {Compacted}
(W)     mach (1|M0)              r7.0<1>:d     r5.0<0;1,0>:d     r1.7<0;1,0>:d    {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r6.0<0;1,0>:d     r1.14<0;1,0>:uw  {Compacted,I@4}
(W)     mach (1|M0)              r9.0<1>:d     r6.0<0;1,0>:d     r1.7<0;1,0>:d    {Compacted}
(W)     sel (1|M0)    (lt)f0.0   r10.0<1>:ud   r8.0<0;1,0>:ud    r3.0<0;1,0>:ud   {I@4}
(W)     shl (1|M0)               r11.0<1>:d    r119.0<0;1,0>:d   7:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r12.0<1>:d    r7.0<0;1,0>:d     2:w               {Compacted,I@6}
(W)     shl (1|M0)               r13.0<1>:d    r9.0<0;1,0>:d     2:w               {Compacted,I@5}
(W)     add (1|M0)               r14.0<1>:d    r2.5<0;1,0>:d     3:w               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r10.0<0;1,0>:d    r1.14<0;1,0>:uw  {Compacted,I@6}
(W)     add (1|M0)               r15.0<1>:d    r11.0<0;1,0>:d    r12.0<0;1,0>:d   {Compacted,I@4}
(W)     add (1|M0)               r16.0<1>:d    r11.0<0;1,0>:d    r13.0<0;1,0>:d   {Compacted,I@4}
(W)     mach (1|M0)              r17.0<1>:d    r10.0<0;1,0>:d    r1.7<0;1,0>:d    {Compacted}
(W)     sel (1|M0)    (lt)f0.0   r18.0<1>:ud   r14.0<0;1,0>:ud   r3.0<0;1,0>:ud   {I@5}
(W)     send.ugm (1|M0)          r19      r15     null:0  a0.0        0x2240E500           {ExBSO,A@4,$1} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r23      r16     null:0  a0.0        0x2240E500           {ExBSO,A@3,$2} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     shl (1|M0)               r27.0<1>:d    r17.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     add (1|M0)               r28.0<1>:d    r2.5<0;1,0>:d     4:w               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r18.0<0;1,0>:d    r1.14<0;1,0>:uw  {Compacted,I@3}
(W)     add (1|M0)               r29.0<1>:d    r11.0<0;1,0>:d    r27.0<0;1,0>:d   {Compacted,I@3}
(W)     mach (1|M0)              r30.0<1>:d    r18.0<0;1,0>:d    r1.7<0;1,0>:d    {Compacted}
(W)     sel (1|M0)    (lt)f0.0   r31.0<1>:ud   r28.0<0;1,0>:ud   r3.0<0;1,0>:ud   {I@4}
(W)     send.ugm (1|M0)          r32      r29     null:0  a0.0        0x2240E500           {ExBSO,A@3,$3} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     shl (1|M0)               r36.0<1>:d    r30.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     add (1|M0)               r37.0<1>:d    r2.5<0;1,0>:d     5:w               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r31.0<0;1,0>:d    r1.14<0;1,0>:uw  {Compacted,I@3}
(W)     add (1|M0)               r38.0<1>:d    r11.0<0;1,0>:d    r36.0<0;1,0>:d   {Compacted,I@3}
(W)     mach (1|M0)              r39.0<1>:d    r31.0<0;1,0>:d    r1.7<0;1,0>:d    {Compacted}
(W)     sel (1|M0)    (lt)f0.0   r40.0<1>:ud   r37.0<0;1,0>:ud   r3.0<0;1,0>:ud   {I@4}
(W)     send.ugm (1|M0)          r41      r38     null:0  a0.0        0x2240E500           {ExBSO,A@3,$4} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     shl (1|M0)               r45.0<1>:d    r39.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     add (1|M0)               r46.0<1>:d    r2.5<0;1,0>:d     6:w               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r40.0<0;1,0>:d    r1.14<0;1,0>:uw  {Compacted,I@3}
(W)     add (1|M0)               r47.0<1>:d    r11.0<0;1,0>:d    r45.0<0;1,0>:d   {Compacted,I@3}
(W)     mach (1|M0)              r48.0<1>:d    r40.0<0;1,0>:d    r1.7<0;1,0>:d    {Compacted}
(W)     sel (1|M0)    (lt)f0.0   r49.0<1>:ud   r46.0<0;1,0>:ud   r3.0<0;1,0>:ud   {I@4}
(W)     send.ugm (1|M0)          r50      r47     null:0  a0.0        0x2240E500           {ExBSO,A@3,$5} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     shl (1|M0)               r54.0<1>:d    r48.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     add (1|M0)               r55.0<1>:d    r2.5<0;1,0>:d     7:w               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r49.0<0;1,0>:d    r1.14<0;1,0>:uw  {Compacted,I@3}
(W)     add (1|M0)               r56.0<1>:d    r11.0<0;1,0>:d    r54.0<0;1,0>:d   {Compacted,I@3}
(W)     mach (1|M0)              r57.0<1>:d    r49.0<0;1,0>:d    r1.7<0;1,0>:d    {Compacted}
(W)     sel (1|M0)    (lt)f0.0   r58.0<1>:ud   r55.0<0;1,0>:ud   r3.0<0;1,0>:ud   {I@4}
(W)     send.ugm (1|M0)          r59      r56     null:0  a0.0        0x2240E500           {ExBSO,A@3,$6} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     shl (1|M0)               r63.0<1>:d    r57.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     mul (1|M0)               acc0.0<1>:d   r58.0<0;1,0>:d    r1.14<0;1,0>:uw  {Compacted,I@2}
(W)     add (1|M0)               r64.0<1>:d    r11.0<0;1,0>:d    r63.0<0;1,0>:d   {Compacted,I@2}
(W)     mach (1|M0)              r65.0<1>:d    r58.0<0;1,0>:d    r1.7<0;1,0>:d    {Compacted}
(W)     send.ugm (1|M0)          r66      r64     null:0  a0.0        0x2240E500           {ExBSO,A@2,$7} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     shl (1|M0)               r70.0<1>:d    r65.0<0;1,0>:d    2:w               {Compacted,I@1}
(W)     add (1|M0)               r71.0<1>:d    r11.0<0;1,0>:d    r70.0<0;1,0>:d   {Compacted,I@1}
(W)     send.ugm (1|M0)          r72      r71     null:0  a0.0        0x2240E500           {ExBSO,A@1,$8} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        mov (8|M0)               r76.0<1>:hf   r19.0<1;1,0>:f                   {$1.dst}
        mov (8|M0)               r77.0<1>:hf   r20.0<1;1,0>:f                  
        mov (8|M0)               r78.0<1>:hf   r21.0<1;1,0>:f                  
        mov (8|M0)               r79.0<1>:hf   r22.0<1;1,0>:f                  
        mov (8|M0)               r80.0<1>:hf   r23.0<1;1,0>:f                   {$2.dst}
        mov (8|M0)               r81.0<1>:hf   r24.0<1;1,0>:f                  
        mov (8|M0)               r82.0<1>:hf   r25.0<1;1,0>:f                  
        mov (8|M0)               r83.0<1>:hf   r26.0<1;1,0>:f                  
        mov (8|M0)               acc0.0<1>:f   r76.0<1;1,0>:hf                  {F@7}
        mov (8|M0)               acc1.0<1>:f   r77.0<1;1,0>:hf                  {F@7}
        mov (8|M0)               acc2.0<1>:f   r78.0<1;1,0>:hf                  {F@7}
        mov (8|M0)               acc3.0<1>:f   r79.0<1;1,0>:hf                  {F@7}
        mov (8|M0)               r88.0<1>:f    r80.0<1;1,0>:hf                  {F@7}
        mov (8|M0)               r89.0<1>:f    r81.0<1;1,0>:hf                  {F@7}
        mov (8|M0)               r90.0<1>:f    r82.0<1;1,0>:hf                  {F@7}
        mov (8|M0)               r91.0<1>:f    r83.0<1;1,0>:hf                  {F@7}
        mov (8|M0)               r92.0<1>:hf   r32.0<1;1,0>:f                   {$3.dst}
        mov (8|M0)               r93.0<1>:hf   r34.0<1;1,0>:f                  
        add (8|M0)               r84.0<1>:f    r19.0<1;1,0>:f    -acc0.0<1;1,0>:f
        add (8|M0)               r85.0<1>:f    r20.0<1;1,0>:f    -acc1.0<1;1,0>:f
        add (8|M0)               r86.0<1>:f    r21.0<1;1,0>:f    -acc2.0<1;1,0>:f
        add (8|M0)               r87.0<1>:f    r22.0<1;1,0>:f    -acc3.0<1;1,0>:f
        add (8|M0)               r88.0<1>:f    r23.0<1;1,0>:f    -r88.0<1;1,0>:f  {Compacted,F@7}
        add (8|M0)               r89.0<1>:f    r24.0<1;1,0>:f    -r89.0<1;1,0>:f  {Compacted,F@7}
        add (8|M0)               r90.0<1>:f    r25.0<1;1,0>:f    -r90.0<1;1,0>:f  {Compacted,F@7}
        add (8|M0)               r91.0<1>:f    r26.0<1;1,0>:f    -r91.0<1;1,0>:f  {Compacted,F@7}
        mov (8|M0)               r102.0<1>:hf  r33.0<1;1,0>:f                  
        mov (8|M0)               r103.0<1>:hf  r35.0<1;1,0>:f                  
        mov (8|M0)               acc0.0<1>:f   r92.0<1;1,0>:hf                 
        mov (8|M0)               acc1.0<1>:f   r93.0<1;1,0>:hf                 
        mov (8|M0)               r94.0<1>:hf   r84.0<1;1,0>:f                  
        mov (8|M0)               r95.0<1>:hf   r85.0<1;1,0>:f                  
        mov (8|M0)               r96.0<1>:hf   r86.0<1;1,0>:f                  
        mov (8|M0)               r97.0<1>:hf   r87.0<1;1,0>:f                  
        mov (8|M0)               r98.0<1>:hf   r88.0<1;1,0>:f                  
        mov (8|M0)               r99.0<1>:hf   r89.0<1;1,0>:f                  
        mov (8|M0)               r100.0<1>:hf  r90.0<1;1,0>:f                  
        mov (8|M0)               r101.0<1>:hf  r91.0<1;1,0>:f                  
        mov (8|M0)               r110.0<1>:hf  r76.0<1;1,0>:hf                 
        mov (8|M0)               r110.8<1>:uw  r77.0<1;1,0>:uw                 
        mov (8|M0)               r11.0<1>:hf   r78.0<1;1,0>:hf                 
        mov (8|M0)               r11.8<1>:uw   r79.0<1;1,0>:uw                 
        mov (8|M0)               r111.0<1>:hf  r80.0<1;1,0>:hf                 
        mov (8|M0)               r111.8<1>:uw  r81.0<1;1,0>:uw                 
        mov (8|M0)               r12.0<1>:hf   r82.0<1;1,0>:hf                 
        mov (8|M0)               r12.8<1>:uw   r83.0<1;1,0>:uw                 
        mov (8|M0)               r108.0<1>:hf  r41.0<1;1,0>:f                   {$4.dst}
        mov (8|M0)               r109.0<1>:hf  r43.0<1;1,0>:f                  
        mov (8|M0)               acc2.0<1>:f   r102.0<1;1,0>:hf                
        mov (8|M0)               acc3.0<1>:f   r103.0<1;1,0>:hf                
        add (8|M0)               r104.0<1>:f   r32.0<1;1,0>:f    -acc0.0<1;1,0>:f
        add (8|M0)               r105.0<1>:f   r34.0<1;1,0>:f    -acc1.0<1;1,0>:f
        mov (8|M0)               r3.0<1>:hf    r94.0<1;1,0>:hf                 
        mov (8|M0)               r3.8<1>:uw    r95.0<1;1,0>:uw                 
        mov (8|M0)               r19.0<1>:hf   r96.0<1;1,0>:hf                 
        mov (8|M0)               r19.8<1>:uw   r97.0<1;1,0>:uw                 
        mov (8|M0)               r4.0<1>:hf    r98.0<1;1,0>:hf                 
        mov (8|M0)               r4.8<1>:uw    r99.0<1;1,0>:uw                 
        mov (8|M0)               r20.0<1>:hf   r100.0<1;1,0>:hf                
        mov (8|M0)               r20.8<1>:uw   r101.0<1;1,0>:uw                
        mov (8|M0)               r27.0<1>:hf   r42.0<1;1,0>:f                  
        mov (8|M0)               r28.0<1>:hf   r44.0<1;1,0>:f                  
        mov (8|M0)               r112.0<1>:hf  r92.0<1;1,0>:hf                 
        mov (8|M0)               acc0.0<1>:f   r108.0<1;1,0>:hf                
        mov (8|M0)               acc1.0<1>:f   r109.0<1;1,0>:hf                
        add (8|M0)               r106.0<1>:f   r33.0<1;1,0>:f    -acc2.0<1;1,0>:f
        add (8|M0)               r107.0<1>:f   r35.0<1;1,0>:f    -acc3.0<1;1,0>:f
        mov (8|M0)               r5.0<1>:hf    r104.0<1;1,0>:f                 
        mov (8|M0)               r13.0<1>:hf   r93.0<1;1,0>:hf                 
        mov (8|M0)               r21.0<1>:hf   r105.0<1;1,0>:f                 
        mov (8|M0)               r34.0<1>:hf   r52.0<1;1,0>:f                   {$5.dst}
        mov (8|M0)               acc2.0<1>:f   r27.0<1;1,0>:hf                  {F@7}
        mov (8|M0)               acc3.0<1>:f   r28.0<1;1,0>:hf                  {F@7}
        add (8|M0)               r29.0<1>:f    r41.0<1;1,0>:f    -acc0.0<1;1,0>:f
        add (8|M0)               r30.0<1>:f    r43.0<1;1,0>:f    -acc1.0<1;1,0>:f
        mov (8|M0)               r33.0<1>:hf   r50.0<1;1,0>:f                  
        mov (8|M0)               r112.8<1>:uw  r102.0<1;1,0>:uw                
        mov (8|M0)               r5.8<1>:hf    r106.0<1;1,0>:f                  {F@7}
        mov (8|M0)               r13.8<1>:uw   r103.0<1;1,0>:uw                
        mov (8|M0)               r21.8<1>:hf   r107.0<1;1,0>:f                  {F@7}
        mov (8|M0)               r36.0<1>:hf   r53.0<1;1,0>:f                  
        mov (8|M0)               r35.0<1>:hf   r51.0<1;1,0>:f                  
        mov (8|M0)               acc0.0<1>:f   r34.0<1;1,0>:hf                  {F@7}
        add (8|M0)               r31.0<1>:f    r42.0<1;1,0>:f    -acc2.0<1;1,0>:f
        add (8|M0)               r32.0<1>:f    r44.0<1;1,0>:f    -acc3.0<1;1,0>:f
        mov (8|M0)               acc1.0<1>:f   r33.0<1;1,0>:hf                  {F@7}
        mov (8|M0)               r113.0<1>:hf  r108.0<1;1,0>:hf                
        mov (8|M0)               r6.0<1>:hf    r29.0<1;1,0>:f                  
        mov (8|M0)               r14.0<1>:hf   r109.0<1;1,0>:hf                
        mov (8|M0)               r22.0<1>:hf   r30.0<1;1,0>:f                  
        mov (8|M0)               r41.0<1>:hf   r59.0<1;1,0>:f                   {$6.dst}
        mov (8|M0)               acc2.0<1>:f   r36.0<1;1,0>:hf                  {F@7}
        mov (8|M0)               acc3.0<1>:f   r35.0<1;1,0>:hf                  {F@7}
        add (8|M0)               r38.0<1>:f    r52.0<1;1,0>:f    -acc0.0<1;1,0>:f
        mov (8|M0)               r42.0<1>:hf   r61.0<1;1,0>:f                  
        add (8|M0)               r37.0<1>:f    r50.0<1;1,0>:f    -acc1.0<1;1,0>:f
        mov (8|M0)               r113.8<1>:uw  r27.0<1;1,0>:uw                 
        mov (8|M0)               r6.8<1>:hf    r31.0<1;1,0>:f                  
        mov (8|M0)               r14.8<1>:uw   r28.0<1;1,0>:uw                 
        mov (8|M0)               r22.8<1>:hf   r32.0<1;1,0>:f                  
        mov (8|M0)               r43.0<1>:hf   r60.0<1;1,0>:f                  
        mov (8|M0)               r44.0<1>:hf   r62.0<1;1,0>:f                  
        mov (8|M0)               acc0.0<1>:f   r41.0<1;1,0>:hf                  {F@7}
        add (8|M0)               r40.0<1>:f    r53.0<1;1,0>:f    -acc2.0<1;1,0>:f
        add (8|M0)               r39.0<1>:f    r51.0<1;1,0>:f    -acc3.0<1;1,0>:f
        mov (8|M0)               acc1.0<1>:f   r42.0<1;1,0>:hf                  {F@7}
        mov (8|M0)               r114.0<1>:hf  r33.0<1;1,0>:hf                 
        mov (8|M0)               r7.0<1>:hf    r37.0<1;1,0>:f                   {F@7}
        mov (8|M0)               r15.0<1>:hf   r34.0<1;1,0>:hf                 
        mov (8|M0)               r23.0<1>:hf   r38.0<1;1,0>:f                  
        mov (8|M0)               r49.0<1>:hf   r66.0<1;1,0>:f                   {$7.dst}
        mov (8|M0)               r50.0<1>:hf   r68.0<1;1,0>:f                  
        mov (8|M0)               acc2.0<1>:f   r43.0<1;1,0>:hf                 
        mov (8|M0)               acc3.0<1>:f   r44.0<1;1,0>:hf                 
        add (8|M0)               r45.0<1>:f    r59.0<1;1,0>:f    -acc0.0<1;1,0>:f
        add (8|M0)               r46.0<1>:f    r61.0<1;1,0>:f    -acc1.0<1;1,0>:f
        mov (8|M0)               r114.8<1>:uw  r35.0<1;1,0>:uw                 
        mov (8|M0)               r7.8<1>:hf    r39.0<1;1,0>:f                  
        mov (8|M0)               r15.8<1>:uw   r36.0<1;1,0>:uw                 
        mov (8|M0)               r23.8<1>:hf   r40.0<1;1,0>:f                  
(W)     mul (1|M0)               acc0.0<1>:d   r118.6<0;1,0>:d   r1.14<0;1,0>:uw  {A@3}
        mov (8|M0)               r52.0<1>:hf   r69.0<1;1,0>:f                  
        mov (8|M0)               r51.0<1>:hf   r67.0<1;1,0>:f                  
        mov (8|M0)               r53.0<1>:f    r49.0<1;1,0>:hf                 
        mov (8|M0)               r54.0<1>:f    r50.0<1;1,0>:hf                 
        add (8|M0)               r47.0<1>:f    r60.0<1;1,0>:f    -acc2.0<1;1,0>:f
        add (8|M0)               r48.0<1>:f    r62.0<1;1,0>:f    -acc3.0<1;1,0>:f
(W)     mach (1|M0)              r55.0<1>:d    r118.6<0;1,0>:d   r1.7<0;1,0>:d   
        mov (8|M0)               r115.0<1>:hf  r41.0<1;1,0>:hf                 
        mov (8|M0)               r8.0<1>:hf    r45.0<1;1,0>:f                  
        mov (8|M0)               r16.0<1>:hf   r42.0<1;1,0>:hf                 
        mov (8|M0)               r24.0<1>:hf   r46.0<1;1,0>:f                  
        mov (8|M0)               r58.0<1>:hf   r72.0<1;1,0>:f                   {$8.dst}
        mov (8|M0)               r59.0<1>:hf   r74.0<1;1,0>:f                  
(W)     shl (1|M0)               r61.0<1>:d    r119.0<0;1,0>:d   8:w               {Compacted}
        mov (8|M0)               acc0.0<1>:f   r52.0<1;1,0>:hf                  {A@2}
        mov (8|M0)               acc1.0<1>:f   r51.0<1;1,0>:hf                 
        add (8|M0)               r53.0<1>:f    r66.0<1;1,0>:f    -r53.0<1;1,0>:f  {Compacted}
        add (8|M0)               r54.0<1>:f    r68.0<1;1,0>:f    -r54.0<1;1,0>:f  {Compacted}
(W)     shl (1|M0)               r60.0<1>:d    r55.0<0;1,0>:d    3:w               {Compacted}
        mov (8|M0)               r115.8<1>:uw  r43.0<1;1,0>:uw                 
        mov (8|M0)               r8.8<1>:hf    r47.0<1;1,0>:f                  
        mov (8|M0)               r16.8<1>:uw   r44.0<1;1,0>:uw                 
        mov (8|M0)               r24.8<1>:hf   r48.0<1;1,0>:f                  
        mov (8|M0)               r63.0<1>:hf   r75.0<1;1,0>:f                  
        mov (8|M0)               r62.0<1>:hf   r73.0<1;1,0>:f                  
        mov (8|M0)               acc2.0<1>:f   r58.0<1;1,0>:hf                  {F@7}
        mov (8|M0)               acc3.0<1>:f   r59.0<1;1,0>:hf                  {F@7}
        add (8|M0)               r57.0<1>:f    r69.0<1;1,0>:f    -acc0.0<1;1,0>:f
        add (8|M0)               r56.0<1>:f    r67.0<1;1,0>:f    -acc1.0<1;1,0>:f
(W)     add (1|M0)               r66.0<1>:d    r60.0<0;1,0>:d    r61.0<0;1,0>:d   {Compacted,A@3}
        mov (8|M0)               r116.0<1>:hf  r49.0<1;1,0>:hf                 
        mov (8|M0)               r9.0<1>:hf    r53.0<1;1,0>:f                  
        mov (8|M0)               r17.0<1>:hf   r50.0<1;1,0>:hf                 
        mov (8|M0)               r25.0<1>:hf   r54.0<1;1,0>:f                  
        mov (8|M0)               acc0.0<1>:f   r63.0<1;1,0>:hf                  {F@7}
        add (8|M0)               r64.0<1>:f    r72.0<1;1,0>:f    -acc2.0<1;1,0>:f
        add (8|M0)               r65.0<1>:f    r74.0<1;1,0>:f    -acc3.0<1;1,0>:f
        mov (8|M0)               acc1.0<1>:f   r62.0<1;1,0>:hf                 
(W)     shl (1|M0)               r70.0<1>:d    r66.0<0;1,0>:d    1:w               {Compacted,I@1}
        mov (8|M0)               r116.8<1>:uw  r51.0<1;1,0>:uw                 
        mov (8|M0)               r9.8<1>:hf    r56.0<1;1,0>:f                   {F@7}
        mov (8|M0)               r17.8<1>:uw   r52.0<1;1,0>:uw                 
        mov (8|M0)               r25.8<1>:hf   r57.0<1;1,0>:f                  
(W)     mov (1|M0)               a0.2<1>:ud    r2.3<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        add (8|M0)               r68.0<1>:f    r75.0<1;1,0>:f    -acc0.0<1;1,0>:f
        add (8|M0)               r67.0<1>:f    r73.0<1;1,0>:f    -acc1.0<1;1,0>:f
(W)     add (2|M0)               r71.0<1>:d    r2.0<1;1,0>:d     r70.0<0;1,0>:d   {Compacted,I@5}
(W)     add3 (1|M0)              r72.0<1>:d    r2.0<0;0>:d       r70.0<0;0>:d      256:w               {F@7}
(W)     add3 (1|M0)              r73.0<1>:d    r2.1<0;0>:d       r70.0<0;0>:d      256:w               {F@1}
        mov (8|M0)               r117.0<1>:hf  r58.0<1;1,0>:hf                 
        mov (8|M0)               r10.0<1>:hf   r64.0<1;1,0>:f                  
        mov (8|M0)               r18.0<1>:hf   r59.0<1;1,0>:hf                 
        mov (8|M0)               r26.0<1>:hf   r65.0<1;1,0>:f                  
(W)     mov (1|M0)               r74.0<1>:ud   r71.0<0;1,0>:ud                  {I@3}
(W)     mov (1|M0)               r75.0<1>:ud   r71.1<0;1,0>:ud                 
(W)     mov (1|M0)               r76.0<1>:ud   r72.0<0;1,0>:ud                  {I@4}
(W)     mov (1|M0)               r77.0<1>:ud   r73.0<0;1,0>:ud                  {I@4}
        mov (8|M0)               r117.8<1>:uw  r62.0<1;1,0>:uw                 
        mov (8|M0)               r10.8<1>:hf   r67.0<1;1,0>:f                  
        mov (8|M0)               r18.8<1>:uw   r63.0<1;1,0>:uw                 
        mov (8|M0)               r26.8<1>:hf   r68.0<1;1,0>:f                  
(W)     send.ugm (1|M0)          null     r74     r110:8  a0.2        0x2200E704           {ExBSO,A@2,$9} // wr:1+8, rd:0; store.ugm.d64x32t.a32.bss[a0.2]
(W)     send.ugm (1|M0)          null     r75     r3:8    a0.0        0x2200E704           {ExBSO,A@2,$10} // wr:1+8, rd:0; store.ugm.d64x32t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r76     r11:8   a0.2        0x2200E704           {ExBSO,$11} // wr:1+8, rd:0; store.ugm.d64x32t.a32.bss[a0.2]
(W)     send.ugm (1|M0)          null     r77     r19:8   a0.0        0x2200E704           {ExBSO,A@1,$12} // wr:1+8, rd:0; store.ugm.d64x32t.a32.bss[a0.0]
L3720:
        join (8|M0)                          L3736                                
L3736:
(W)     mov (8|M0)               r127.0<1>:f   r118.0<1;1,0>:f                  {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L3760:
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
        illegal                
