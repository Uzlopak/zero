L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r110.0<1>:ud  r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     mov (1|M0)               a0.0<1>:ud    r2.7<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r3.0<1>:ud    4:w                              
(W)     mov (1|M0)               r72.0<1>:d    r110.6<0;1,0>:d                  {I@4}
(W)     shl (1|M0)               r2.0<1>:d     r110.1<0;1,0>:d   4:w               {Compacted}
(W)     send.ugm (1|M0)          r4       r3      null:0  a0.0        0x22108500           {ExBSO,A@3,$1} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     shl (1|M0)               r112.1<1>:d   r72.0<0;1,0>:d    1:w               {Compacted,I@2}
(W)     add (1|M0)               r112.4<1>:d   r110.8<0;1,0>:ub  r2.0<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r112.0<1>:f   r4.0<0;1,0>:f                    {Compacted,$1.dst}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r112.1<0;1,0>:ud  r112.0<0;1,0>:ud {A@1}
(W&f0.0) cmp (8|M0)   (lt)f0.0   null<1>:ud    r112.4<0;1,0>:ud  r2.2<0;1,0>:ud   {I@2}
(~f0.0) goto (8|M0)                          L11656                  L11656                
L264:
(W)     add (1|M0)               r2.0<1>:d     r112.1<0;1,0>:d   1:w               {Compacted}
(W)     add (1|M0)               r2.1<1>:d     r112.0<0;1,0>:d   -1:w               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r112.1<0;1,0>:d   r2.4<0;1,0>:uw  
(W)     sel (1|M0)    (lt)f0.0   r3.0<1>:ud    r2.0<0;1,0>:ud    r2.1<0;1,0>:ud   {I@2}
(W)     mach (1|M0)              r4.0<1>:d     r112.1<0;1,0>:d   r2.2<0;1,0>:d   
(W)     mul (1|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r2.4<0;1,0>:uw   {Compacted,I@2}
(W)     mach (1|M0)              r5.0<1>:d     r3.0<0;1,0>:d     r2.2<0;1,0>:d    {Compacted}
        mov (8|M0)               r6.0<1>:w     0x76543210:v                              
(W)     add (1|M0)               r6.4<1>:d     r4.0<0;1,0>:d     r112.4<0;1,0>:d  {I@4}
(W)     add (1|M0)               r4.1<1>:d     r5.0<0;1,0>:d     r112.4<0;1,0>:d  {I@3}
        mov (8|M0)               r111.0<1>:d   r6.0<1;1,0>:w                    {I@3}
(W)     shl (1|M0)               r7.0<1>:d     r6.4<0;1,0>:d     5:w               {Compacted,I@3}
(W)     shl (1|M0)               r6.5<1>:d     r4.1<0;1,0>:d     5:w               {I@3}
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
        or (8|M0)                acc0.0<1>:d   r7.0<0;1,0>:d     r111.0<1;1,0>:d  {I@3}
        or (8|M0)                acc2.0<1>:d   r6.5<0;1,0>:d     r111.0<1;1,0>:d  {I@3}
        shl (8|M0)               r11.0<1>:d    acc0.0<1;1,0>:d   4:w              
        shl (8|M0)               r10.0<1>:d    acc2.0<1;1,0>:d   4:w              
        send.ugm (8|M0)          r16      r11     null:0  a0.0        0x22403500           {ExBSO,A@2,$2} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r12      r10     null:0  a0.0        0x22403500           {ExBSO,A@1,$3} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        add (8|M0)               r5.0<1>:d     acc0.0<1;1,0>:d   8:w              
        add (8|M0)               r3.0<1>:d     acc2.0<1;1,0>:d   8:w              
        shl (8|M0)               r4.0<1>:d     r5.0<1;1,0>:d     4:w               {Compacted,I@2}
        shl (8|M0)               r20.0<1>:d    r3.0<1;1,0>:d     4:w               {Compacted,I@2}
        send.ugm (8|M0)          r48      r4      null:0  a0.0        0x22403500           {ExBSO,A@2,$4} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r52      r20     null:0  a0.0        0x22403500           {ExBSO,A@1,$5} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        add (8|M0)               r7.0<1>:d     acc0.0<1;1,0>:d   16:w              
        add (8|M0)               r21.0<1>:d    acc2.0<1;1,0>:d   16:w              
        shl (8|M0)               r23.0<1>:d    r7.0<1;1,0>:d     4:w               {Compacted,I@2}
        shl (8|M0)               r22.0<1>:d    r21.0<1;1,0>:d    4:w               {Compacted,I@2}
        send.ugm (8|M0)          r56      r23     null:0  a0.0        0x22403500           {ExBSO,A@2,$6} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r60      r22     null:0  a0.0        0x22403500           {ExBSO,A@1,$7} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        add (8|M0)               acc0.0<1>:d   acc0.0<1;1,0>:d   24:w              
        add (8|M0)               acc2.0<1>:d   acc2.0<1;1,0>:d   24:w              
        shl (8|M0)               r5.0<1>:d     acc0.0<1;1,0>:d   4:w              
        shl (8|M0)               r3.0<1>:d     acc2.0<1;1,0>:d   4:w              
        send.ugm (8|M0)          r64      r5      null:0  a0.0        0x22403500           {ExBSO,A@2,$8} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r68      r3      null:0  a0.0        0x22403500           {ExBSO,A@1,$9} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(W)     mov (1|M0)               a0.2<1>:ud    r2.5<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               a0.0<1>:ud    r2.7<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r26.0<1>:ud   8:w                              
        shl (8|M0)               r8.0<1>:d     r111.0<1;1,0>:d   4:w               {Compacted}
        send.ugm (8|M0)          r31      r11     null:0  a0.2        0x22403500           {ExBSO,$10} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.2]
        send.ugm (8|M0)          r27      r10     null:0  a0.2        0x22403500           {ExBSO,$11} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.2]
(W)     send.ugm (1|M0)          r7       r26     null:0  a0.0        0x22108500           {ExBSO,A@2,$12} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r2.0<0;1,0>:ud    r112.0<0;1,0>:ud
        send.ugm (8|M0)          r92      r23     null:0  a0.2        0x22403500           {ExBSO,$13} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.2]
        send.ugm (8|M0)          r100     r5      null:0  a0.2        0x22403500           {ExBSO,$14} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.2]
        send.ugm (8|M0)          r35      r8      null:0  a0.0        0x22403500           {ExBSO,A@3,$15} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r96      r22     null:0  a0.2        0x22403500           {ExBSO,$0} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.2]
        send.ugm (8|M0)          r104     r3      null:0  a0.2        0x22403500           {ExBSO,$1} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.2]
        send.ugm (8|M0)          r88      r4      null:0  a0.2        0x22403500           {ExBSO,$2} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.2]
        send.ugm (8|M0)          r84      r20     null:0  a0.2        0x22403500           {ExBSO,$3} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.2]
(W)     shl (1|M0)               r112.4<1>:d   r112.4<0;1,0>:d   2:w              
        mul (8|M0)               r39.0<1>:f    r16.0<1;1,0>:f    r16.0<1;1,0>:f   {Compacted,$2.dst}
        mul (8|M0)               r40.0<1>:f    r17.0<1;1,0>:f    r17.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r10.0<1>:f    r18.0<1;1,0>:f    r18.0<1;1,0>:f   {Compacted,$11.src}
        mul (8|M0)               r41.0<1>:f    r19.0<1;1,0>:f    r19.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc0.0<1>:f   r12.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted,$3.dst}
        mul (8|M0)               acc1.0<1>:f   r13.0<1;1,0>:f    r13.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   r14.0<1;1,0>:f    r14.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc3.0<1>:f   r15.0<1;1,0>:f    r15.0<1;1,0>:f   {Compacted}
        add (8|M0)               r39.0<1>:f    r39.0<1;1,0>:f    r40.0<1;1,0>:f   {Compacted,F@7}
        add (8|M0)               r10.0<1>:f    r10.0<1;1,0>:f    r41.0<1;1,0>:f   {Compacted,F@6}
        add (8|M0)               r9.0<1>:f     acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        add (8|M0)               r24.0<1>:f    acc2.0<1;1,0>:f   acc3.0<1;1,0>:f 
        mul (8|M0)               r46.0<1>:f    r48.0<1;1,0>:f    r48.0<1;1,0>:f   {Compacted,$4.dst}
        mul (8|M0)               r47.0<1>:f    r49.0<1;1,0>:f    r49.0<1;1,0>:f   {Compacted}
        sync.nop                             null                             {Compacted,$12.src}
        mul (8|M0)               r26.0<1>:f    r52.0<1;1,0>:f    r52.0<1;1,0>:f   {Compacted,$5.dst}
        mul (8|M0)               r42.0<1>:f    r53.0<1;1,0>:f    r53.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   r54.0<1;1,0>:f    r54.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc3.0<1>:f   r55.0<1;1,0>:f    r55.0<1;1,0>:f   {Compacted}
        add (8|M0)               r45.0<1>:f    r39.0<1;1,0>:f    r10.0<1;1,0>:f   {Compacted,F@7}
        mul (8|M0)               acc0.0<1>:f   r50.0<1;1,0>:f    r50.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r51.0<1;1,0>:f    r51.0<1;1,0>:f   {Compacted}
        sync.nop                             null                             {Compacted,$10.src}
        add (8|M0)               r11.0<1>:f    r9.0<1;1,0>:f     r24.0<1;1,0>:f   {Compacted,F@7}
        add (8|M0)               r46.0<1>:f    r46.0<1;1,0>:f    r47.0<1;1,0>:f   {Compacted,F@7}
        add (8|M0)               r26.0<1>:f    r26.0<1;1,0>:f    r42.0<1;1,0>:f   {Compacted,F@7}
        add (8|M0)               r43.0<1>:f    acc2.0<1;1,0>:f   acc3.0<1;1,0>:f 
(W)     add (1|M0)               r2.4<1>:f     r45.0<0;1,0>:f    r45.1<0;1,0>:f   {A@3}
(W)     add (1|M0)               r2.5<1>:f     r45.2<0;1,0>:f    r45.3<0;1,0>:f  
        add (8|M0)               r21.0<1>:f    acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
(W)     add (1|M0)               r2.1<1>:f     r11.0<0;1,0>:f    r11.1<0;1,0>:f   {F@7}
(W)     add (1|M0)               r2.3<1>:f     r11.2<0;1,0>:f    r11.3<0;1,0>:f  
        mul (8|M0)               r41.0<1>:f    r56.0<1;1,0>:f    r56.0<1;1,0>:f   {Compacted,$6.dst}
        mul (8|M0)               r40.0<1>:f    r63.0<1;1,0>:f    r63.0<1;1,0>:f   {Compacted,$7.dst}
        mul (8|M0)               r10.0<1>:f    r60.0<1;1,0>:f    r60.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r39.0<1>:f    r62.0<1;1,0>:f    r62.0<1;1,0>:f   {Compacted}
(W)     add (1|M0)               r7.1<1>:f     r45.4<0;1,0>:f    r45.5<0;1,0>:f   {$12.dst}
(W)     add (1|M0)               r7.2<1>:f     r45.6<0;1,0>:f    r45.7<0;1,0>:f  
        mul (8|M0)               acc0.0<1>:f   r61.0<1;1,0>:f    r61.0<1;1,0>:f   {Compacted}
(W)     add (1|M0)               r6.5<1>:f     r11.4<0;1,0>:f    r11.5<0;1,0>:f  
(W)     add (1|M0)               r6.6<1>:f     r11.6<0;1,0>:f    r11.7<0;1,0>:f  
        mul (8|M0)               acc3.0<1>:f   r57.0<1;1,0>:f    r57.0<1;1,0>:f   {Compacted}
        add (8|M0)               r9.0<1>:f     r26.0<1;1,0>:f    r43.0<1;1,0>:f   {Compacted}
(W)     add (1|M0)               r6.7<1>:f     r2.4<0;1,0>:f     r2.5<0;1,0>:f   
        add (8|M0)               r25.0<1>:f    r46.0<1;1,0>:f    r21.0<1;1,0>:f   {Compacted}
(W)     add (1|M0)               r6.4<1>:f     r2.1<0;1,0>:f     r2.3<0;1,0>:f   
        mul (8|M0)               acc1.0<1>:f   r58.0<1;1,0>:f    r58.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   r59.0<1;1,0>:f    r59.0<1;1,0>:f   {Compacted}
        add (8|M0)               r39.0<1>:f    r39.0<1;1,0>:f    r40.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   r10.0<1;1,0>:f    acc0.0<1;1,0>:f 
(W)     add (1|M0)               r7.4<1>:f     r6.5<0;1,0>:f     r6.6<0;1,0>:f    {F@7}
        add (8|M0)               r41.0<1>:f    r41.0<1;1,0>:f    acc3.0<1;1,0>:f 
(W)     add (1|M0)               r7.5<1>:f     r9.0<0;1,0>:f     r9.1<0;1,0>:f    {F@7}
(W)     add (1|M0)               r7.6<1>:f     r9.2<0;1,0>:f     r9.3<0;1,0>:f   
(W)     add (1|M0)               r2.1<1>:f     r6.7<0;1,0>:f     0.0:f               {F@7}
(W)     add (1|M0)               r2.3<1>:f     r7.1<0;1,0>:f     r7.2<0;1,0>:f   
(W)     add (1|M0)               r2.4<1>:f     r25.0<0;1,0>:f    r25.1<0;1,0>:f  
(W)     add (1|M0)               r2.5<1>:f     r25.2<0;1,0>:f    r25.3<0;1,0>:f  
(W)     add (1|M0)               r7.3<1>:f     r6.4<0;1,0>:f     0.0:f              
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   acc2.0<1;1,0>:f 
        mul (8|M0)               r44.0<1>:f    r70.0<1;1,0>:f    r70.0<1;1,0>:f   {Compacted,$9.dst}
        mul (8|M0)               r45.0<1>:f    r71.0<1;1,0>:f    r71.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r43.0<1>:f    r69.0<1;1,0>:f    r69.0<1;1,0>:f   {Compacted}
(W)     add (1|M0)               r21.1<1>:f    r9.4<0;1,0>:f     r9.5<0;1,0>:f   
(W)     add (1|M0)               r21.2<1>:f    r9.6<0;1,0>:f     r9.7<0;1,0>:f   
        mul (8|M0)               acc2.0<1>:f   r68.0<1;1,0>:f    r68.0<1;1,0>:f   {Compacted}
        add (8|M0)               r24.0<1>:f    acc0.0<1;1,0>:f   r39.0<1;1,0>:f   {Compacted}
(W)     add (1|M0)               r6.6<1>:f     r25.4<0;1,0>:f    r25.5<0;1,0>:f  
        mul (8|M0)               r42.0<1>:f    r64.0<1;1,0>:f    r64.0<1;1,0>:f   {Compacted,$8.dst}
(W)     add (1|M0)               r21.0<1>:f    r7.5<0;1,0>:f     r7.6<0;1,0>:f   
(W)     add (1|M0)               r6.7<1>:f     r25.6<0;1,0>:f    r25.7<0;1,0>:f  
(W)     add (1|M0)               r6.4<1>:f     r2.1<0;1,0>:f     r2.3<0;1,0>:f   
(W)     add (1|M0)               r6.5<1>:f     r2.4<0;1,0>:f     r2.5<0;1,0>:f   
(W)     add (1|M0)               r2.7<1>:f     r7.3<0;1,0>:f     r7.4<0;1,0>:f   
        add (8|M0)               r26.0<1>:f    r41.0<1;1,0>:f    acc1.0<1;1,0>:f 
        mul (8|M0)               acc1.0<1>:f   r65.0<1;1,0>:f    r65.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc0.0<1>:f   r66.0<1;1,0>:f    r66.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc3.0<1>:f   r67.0<1;1,0>:f    r67.0<1;1,0>:f   {Compacted}
        add (8|M0)               r44.0<1>:f    r44.0<1;1,0>:f    r45.0<1;1,0>:f   {Compacted}
(W)     add (1|M0)               r7.2<1>:f     r21.1<0;1,0>:f    r21.2<0;1,0>:f  
        add (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r43.0<1;1,0>:f   {Compacted}
(W)     add (1|M0)               r7.6<1>:f     r6.6<0;1,0>:f     r6.7<0;1,0>:f    {F@7}
(W)     add (1|M0)               r7.3<1>:f     r24.0<0;1,0>:f    r24.1<0;1,0>:f  
(W)     add (1|M0)               r7.4<1>:f     r24.2<0;1,0>:f    r24.3<0;1,0>:f  
(W)     add (1|M0)               r7.5<1>:f     r6.4<0;1,0>:f     r6.5<0;1,0>:f   
(W)     add (1|M0)               r7.1<1>:f     r2.7<0;1,0>:f     r21.0<0;1,0>:f  
(W)     add (1|M0)               r7.7<1>:f     r26.0<0;1,0>:f    r26.1<0;1,0>:f  
(W)     add (1|M0)               r11.0<1>:f    r26.2<0;1,0>:f    r26.3<0;1,0>:f  
        add (8|M0)               acc1.0<1>:f   r42.0<1;1,0>:f    acc1.0<1;1,0>:f 
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc3.0<1;1,0>:f 
(W)     add (1|M0)               r2.4<1>:f     r24.4<0;1,0>:f    r24.5<0;1,0>:f  
(W)     add (1|M0)               r2.5<1>:f     r24.6<0;1,0>:f    r24.7<0;1,0>:f  
(W)     add (1|M0)               r2.3<1>:f     r7.3<0;1,0>:f     r7.4<0;1,0>:f    {F@7}
(W)     add (1|M0)               r6.4<1>:f     r26.4<0;1,0>:f    r26.5<0;1,0>:f  
(W)     add (1|M0)               r6.5<1>:f     r26.6<0;1,0>:f    r26.7<0;1,0>:f  
        add (8|M0)               r21.0<1>:f    acc2.0<1;1,0>:f   r44.0<1;1,0>:f   {Compacted}
(W)     add (1|M0)               r2.7<1>:f     r7.5<0;1,0>:f     r7.6<0;1,0>:f   
(W)     add (1|M0)               r2.1<1>:f     r7.1<0;1,0>:f     r7.2<0;1,0>:f   
(W)     add (1|M0)               r25.0<1>:f    r7.7<0;1,0>:f     r11.0<0;1,0>:f   {Compacted,F@7}
        add (8|M0)               r41.0<1>:f    acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
(W)     add (1|M0)               r6.7<1>:f     r2.4<0;1,0>:f     r2.5<0;1,0>:f    {F@7}
(W)     add (1|M0)               r9.3<1>:f     r6.4<0;1,0>:f     r6.5<0;1,0>:f    {F@7}
(W)     add (1|M0)               r9.0<1>:f     r21.0<0;1,0>:f    r21.1<0;1,0>:f   {Compacted,F@7}
(W)     add (1|M0)               r9.1<1>:f     r21.2<0;1,0>:f    r21.3<0;1,0>:f  
(W)     add (1|M0)               r6.6<1>:f     r2.1<0;1,0>:f     r2.3<0;1,0>:f    {F@7}
(W)     add (1|M0)               r9.2<1>:f     r2.7<0;1,0>:f     r25.0<0;1,0>:f   {F@7}
(W)     add (1|M0)               r9.4<1>:f     r41.0<0;1,0>:f    r41.1<0;1,0>:f   {F@7}
(W)     add (1|M0)               r9.5<1>:f     r41.2<0;1,0>:f    r41.3<0;1,0>:f  
(W)     add (1|M0)               r7.3<1>:f     r21.4<0;1,0>:f    r21.5<0;1,0>:f  
(W)     add (1|M0)               r7.4<1>:f     r21.6<0;1,0>:f    r21.7<0;1,0>:f  
(W)     add (1|M0)               r7.7<1>:f     r41.4<0;1,0>:f    r41.5<0;1,0>:f  
(W)     add (1|M0)               r10.0<1>:f    r41.6<0;1,0>:f    r41.7<0;1,0>:f  
(W)     add (1|M0)               r7.2<1>:f     r9.0<0;1,0>:f     r9.1<0;1,0>:f    {F@7}
(W)     add (1|M0)               r7.1<1>:f     r6.6<0;1,0>:f     r6.7<0;1,0>:f    {F@7}
(W)     add (1|M0)               r7.5<1>:f     r9.2<0;1,0>:f     r9.3<0;1,0>:f    {F@7}
(W)     add (1|M0)               r7.6<1>:f     r9.4<0;1,0>:f     r9.5<0;1,0>:f    {F@7}
(W)     add (1|M0)               r2.3<1>:f     r7.3<0;1,0>:f     r7.4<0;1,0>:f    {F@7}
(W)     add (1|M0)               r2.5<1>:f     r7.7<0;1,0>:f     r10.0<0;1,0>:f   {F@6}
(W)     add (1|M0)               r2.1<1>:f     r7.1<0;1,0>:f     r7.2<0;1,0>:f    {F@5}
(W)     add (1|M0)               r2.4<1>:f     r7.5<0;1,0>:f     r7.6<0;1,0>:f    {F@4}
        mul (8|M0)               r39.0<1>:f    r32.0<1;1,0>:f    -1.442695e+00:f               {$10.dst}
        mul (8|M0)               r26.0<1>:f    r31.0<1;1,0>:f    -1.442695e+00:f              
        mul (8|M0)               r40.0<1>:f    r33.0<1;1,0>:f    -1.442695e+00:f              
(W)     mov (1|M0)               r2.7<1>:ud    0x3C000000:ud                             
        mul (8|M0)               r10.0<1>:f    r34.0<1;1,0>:f    -1.442695e+00:f              
(W)     add (1|M0)               r6.4<1>:f     r2.1<0;1,0>:f     r2.3<0;1,0>:f    {F@6}
(W)     add (1|M0)               r6.5<1>:f     r2.4<0;1,0>:f     r2.5<0;1,0>:f    {F@6}
        mul (8|M0)               r24.0<1>:f    r29.0<1;1,0>:f    -1.442695e+00:f               {$11.dst}
        mul (8|M0)               r11.0<1>:f    r27.0<1;1,0>:f    -1.442695e+00:f              
        mul (8|M0)               r21.0<1>:f    r28.0<1;1,0>:f    -1.442695e+00:f              
        mul (8|M0)               r9.0<1>:f     r30.0<1;1,0>:f    -1.442695e+00:f              
(W)     mad (1|M0)               r25.0<1>:f    r7.0<0;0>:f       r2.7<0;0>:f       r6.4<0>:f        {A@1}
(W)     mad (1|M0)               r25.1<1>:f    r7.0<0;0>:f       r2.7<0;0>:f       r6.5<0>:f        {F@6}
        sync.nop                             null                             {Compacted,F@6}
        math.exp (8|M0)          r29.0<1>:f    r40.0<1;1,0>:f                   {$4}
        sync.nop                             null                             {Compacted,F@5}
        math.exp (8|M0)          r27.0<1>:f    r26.0<1;1,0>:f                   {$5}
        sync.nop                             null                             {Compacted,F@4}
        math.exp (8|M0)          r28.0<1>:f    r39.0<1;1,0>:f                   {$6}
        sync.nop                             null                             {Compacted,F@3}
        math.exp (8|M0)          r30.0<1>:f    r10.0<1;1,0>:f                   {$7}
        math.exp (8|M0)          r41.0<1>:f    r11.0<1;1,0>:f                   {$8}
        math.exp (8|M0)          r42.0<1>:f    r21.0<1;1,0>:f                   {$9}
(W)     math.rsqt (1|M0)         r112.2<1>:f   r25.0<0;1,0>:f                   {@2,$10}
        add (8|M0)               r29.0<1>:f    r29.0<1;1,0>:f    1.0:f               {Compacted,$4.dst}
(W)     math.rsqt (1|M0)         r112.3<1>:f   r25.1<0;1,0>:f                   {@2,$11}
        add (8|M0)               r27.0<1>:f    r27.0<1;1,0>:f    1.0:f               {Compacted,$5.dst}
        math.exp (8|M0)          r43.0<1>:f    r24.0<1;1,0>:f                   {$12}
        add (8|M0)               r28.0<1>:f    r28.0<1;1,0>:f    1.0:f               {Compacted,$6.dst}
        add (8|M0)               r30.0<1>:f    r30.0<1;1,0>:f    1.0:f               {Compacted,$7.dst}
        math.exp (8|M0)          r44.0<1>:f    r9.0<1;1,0>:f                    {$4}
        add (8|M0)               r41.0<1>:f    r41.0<1;1,0>:f    1.0:f               {Compacted,$8.dst}
        add (8|M0)               r42.0<1>:f    r42.0<1;1,0>:f    1.0:f               {Compacted,$9.dst}
        sync.nop                             null                             {Compacted,$11.dst}
        mul (8|M0)               r7.0<1>:f     r13.0<1;1,0>:f    r112.2<0;1,0>:f  {Compacted,$10.dst}
        mul (8|M0)               r11.0<1>:f    r14.0<1;1,0>:f    r112.2<0;1,0>:f  {Compacted}
        mul (8|M0)               r21.0<1>:f    r15.0<1;1,0>:f    r112.2<0;1,0>:f  {Compacted}
        mul (8|M0)               acc3.0<1>:f   r16.0<1;1,0>:f    r112.3<0;1,0>:f  {Compacted}
        mul (8|M0)               acc2.0<1>:f   r17.0<1;1,0>:f    r112.3<0;1,0>:f  {Compacted}
        mul (8|M0)               acc1.0<1>:f   r18.0<1;1,0>:f    r112.3<0;1,0>:f  {Compacted}
        math.inv (8|M0)          r34.0<1>:f    r30.0<1;1,0>:f                   {@7,$5}
        mul (8|M0)               r9.0<1>:f     r12.0<1;1,0>:f    r112.2<0;1,0>:f  {Compacted,$4.src}
        sync.nop                             null                             {Compacted,F@7}
        math.inv (8|M0)          r13.0<1>:f    r27.0<1;1,0>:f                   {$6}
        mul (8|M0)               acc0.0<1>:f   r19.0<1;1,0>:f    r112.3<0;1,0>:f  {Compacted}
        sync.nop                             null                             {Compacted,F@7}
        math.inv (8|M0)          r14.0<1>:f    r28.0<1;1,0>:f                   {$7}
        add (8|M0)               r43.0<1>:f    r43.0<1;1,0>:f    1.0:f               {Compacted,$12.dst}
        sync.nop                             null                             {Compacted,F@7}
        math.inv (8|M0)          r15.0<1>:f    r29.0<1;1,0>:f                   {$8}
        mul (8|M0)               r31.0<1>:f    acc3.0<1;1,0>:f   r35.0<1;1,0>:f   {Compacted,$15.dst}
        math.inv (8|M0)          r10.0<1>:f    r41.0<1;1,0>:f                   {$9}
        mul (8|M0)               r32.0<1>:f    acc2.0<1;1,0>:f   r36.0<1;1,0>:f   {Compacted}
        math.inv (8|M0)          r24.0<1>:f    r42.0<1;1,0>:f                   {$10}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r37.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r38.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r7.0<1>:f     r7.0<1;1,0>:f     r36.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r9.0<1>:f     r9.0<1;1,0>:f     r35.0<1;1,0>:f   {Compacted,F@7}
        math.inv (8|M0)          r25.0<1>:f    r43.0<1;1,0>:f                   {@7,$11}
        sync.nop                             null                             {Compacted,$6.dst}
        mul (8|M0)               acc2.0<1>:f   r31.0<1;1,0>:f    r13.0<1;1,0>:f   {Compacted,F@6}
        sync.nop                             null                             {Compacted,$7.dst}
        mul (8|M0)               acc3.0<1>:f   r32.0<1;1,0>:f    r14.0<1;1,0>:f   {Compacted,F@6}
        mul (8|M0)               r18.0<1>:f    acc1.0<1;1,0>:f   r15.0<1;1,0>:f   {Compacted,$8.dst}
        mul (8|M0)               r19.0<1>:f    acc0.0<1;1,0>:f   r34.0<1;1,0>:f   {Compacted,$5.dst}
        mul (8|M0)               r11.0<1>:f    r11.0<1;1,0>:f    r37.0<1;1,0>:f   {Compacted}
        sync.nop                             null                             {Compacted,$10.dst}
        mul (8|M0)               r7.0<1>:f     r7.0<1;1,0>:f     r24.0<1;1,0>:f   {Compacted,F@7}
        sync.nop                             null                             {Compacted,$9.dst}
        mul (8|M0)               r9.0<1>:f     r9.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,F@7}
        sel (8|M0)    (ge)f0.0   acc1.0<1>:f   (abs)r18.0<1;1,0>:f  (abs)r19.0<1;1,0>:f {Compacted,F@4}
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   (abs)acc2.0<1;1,0>:f  (abs)acc3.0<1;1,0>:f
        add (8|M0)               r44.0<1>:f    r44.0<1;1,0>:f    1.0:f               {Compacted,$4.dst}
        sync.nop                             null                             {Compacted,$11.dst}
        mul (8|M0)               r11.0<1>:f    r11.0<1;1,0>:f    r25.0<1;1,0>:f   {Compacted,F@6}
(W)     mov (8|M0)               r25.0<1>:ud   0xFF800000:ud                              {F@1}
        sel (8|M0)    (ge)f0.0   r25.0<1>:f    acc0.0<1;1,0>:f   acc1.0<1;1,0>:f  {I@1}
(f1.0)  sel (8|M0)               r27.0<1>:f    r9.0<1;1,0>:f     0.0:f              
        math.inv (8|M0)          r26.0<1>:f    r44.0<1;1,0>:f                   {$12}
(W)     mov (4|M0)               r9.0<1>:ud    r25.4<1;1,0>:ud                  {A@1}
        mul (8|M0)               acc1.0<1>:f   r21.0<1;1,0>:f    r38.0<1;1,0>:f   {Compacted}
(f1.0)  sel (8|M0)               r29.0<1>:f    r11.0<1;1,0>:f    0.0:f              
(W)     sel (4|M0)    (ge)f0.0   r11.0<1>:f    r25.0<1;1,0>:f    r9.0<1;1,0>:f    {I@1}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r26.0<1;1,0>:f   {Compacted,$12.dst}
(W)     mov (2|M0)               r2.0<1>:ud    r11.2<1;1,0>:ud                  {F@2}
(f1.0)  sel (8|M0)               r30.0<1>:f    acc1.0<1;1,0>:f   0.0:f              
(W)     sel (2|M0)    (ge)f0.0   r21.0<1>:f    r11.0<1;1,0>:f    r2.0<1;1,0>:f    {I@1}
(f1.0)  sel (8|M0)               r28.0<1>:f    r7.0<1;1,0>:f     0.0:f              
(W)     sel (1|M0)    (ge)f0.0   r112.7<1>:f   r21.0<0;1,0>:f    r21.1<0;1,0>:f   {F@2}
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   (abs)r29.0<1;1,0>:f  (abs)r30.0<1;1,0>:f {Compacted}
        sel (8|M0)    (ge)f0.0   acc1.0<1>:f   (abs)r27.0<1;1,0>:f  (abs)r28.0<1;1,0>:f {Compacted,F@3}
(W)     math.inv (1|M0)          r6.4<1>:f     r112.7<0;1,0>:f                  {@3,$15}
(W)     mov (8|M0)               r14.0<1>:ud   0xFF800000:ud                             
(W)     cmp (1|M0)    (gt)f0.1   null<1>:f     r112.7<0;1,0>:f   0.0:f              
        sel (8|M0)    (ge)f0.0   r14.0<1>:f    acc1.0<1;1,0>:f   acc0.0<1;1,0>:f  {I@1}
(W)     mul (1|M0)               r10.0<1>:f    r6.4<0;1,0>:f     32767.0:f               {$15.dst}
(W)     mov (4|M0)               r7.0<1>:ud    r14.4<1;1,0>:ud                  {F@2}
(W&f0.1) sel (1|M0)              r13.0<1>:f    r10.0<0;1,0>:f    0.0:f               {F@1}
(W)     sel (4|M0)    (ge)f0.0   r12.0<1>:f    r14.0<1;1,0>:f    r7.0<1;1,0>:f    {I@1}
        mul (8|M0)               acc0.0<1>:f   acc2.0<1;1,0>:f   r13.0<0;1,0>:f   {Compacted,F@2}
(W)     mov (2|M0)               r15.0<1>:ud   r12.2<1;1,0>:ud                  {F@2}
        mul (8|M0)               acc1.0<1>:f   acc3.0<1;1,0>:f   r13.0<0;1,0>:f   {Compacted}
(W)     sel (2|M0)    (ge)f0.0   r31.0<1>:f    r12.0<1;1,0>:f    r15.0<1;1,0>:f   {I@1}
        rnde (8|M0)              r15.0<1>:f    acc0.0<1;1,0>:f                  {Compacted}
        add (8|M0)               r17.0<1>:d    r8.0<1;1,0>:d     256:w               {Compacted}
        mov (8|M0)               r10.0<1>:d    r15.0<1;1,0>:f                   {Compacted,F@1}
        add (8|M0)               r15.0<1>:d    r8.0<1;1,0>:d     128:w               {Compacted}
        send.ugm (8|M0)          r76      r17     null:0  a0.0        0x22403500           {ExBSO,A@3,$4} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(W)     shl (1|M0)               r6.6<1>:d     r72.0<0;1,0>:d    4:w               {Compacted}
        send.ugm (8|M0)          r72      r15     null:0  a0.0        0x22403500           {ExBSO,A@1,$5} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        mul (8|M0)               acc0.0<1>:f   r19.0<1;1,0>:f    r13.0<0;1,0>:f   {Compacted}
        rnde (8|M0)              r21.0<1>:f    acc1.0<1;1,0>:f                  {Compacted}
(W)     sel (1|M0)    (ge)f0.0   r112.6<1>:f   r31.0<0;1,0>:f    r31.1<0;1,0>:f  
        rnde (8|M0)              r12.0<1>:f    acc0.0<1;1,0>:f                  {Compacted}
        shr (8|M0)               r7.0<1>:ud    r10.0<1;1,0>:ud   8:w              
        mul (8|M0)               acc0.0<1>:f   r18.0<1;1,0>:f    r13.0<0;1,0>:f   {Compacted}
        mov (8|M0)               r18.0<1>:d    r21.0<1;1,0>:f                   {Compacted,A@1}
        mov (8|M0)               r21.0<4>:b    r7.0<1;1,0>:d                    {I@2}
        sync.nop                             null                             {Compacted,I@1}
(W)     math.inv (1|M0)          r7.0<1>:f     r112.6<0;1,0>:f                  {$6}
(W)     cmp (1|M0)    (gt)f1.1   null<1>:f     r112.6<0;1,0>:f   0.0:f              
        rnde (8|M0)              r11.0<1>:f    acc0.0<1;1,0>:f                  {Compacted}
        add (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     384:w               {Compacted}
        mov (8|M0)               r26.0<1>:d    r12.0<1;1,0>:f                   {Compacted}
        sync.nop                             null                             {Compacted,$6.dst}
(W)     mul (1|M0)               r4.0<1>:f     r7.0<0;1,0>:f     32767.0:f               {$2.src}
        mov (8|M0)               r25.0<1>:d    r11.0<1;1,0>:f                   {Compacted,F@2}
        send.ugm (8|M0)          r80      r8      null:0  a0.0        0x22403500           {ExBSO,A@3,$7} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        shr (8|M0)               r9.0<1>:ud    r18.0<1;1,0>:ud   8:w              
        shr (8|M0)               r16.0<1>:ud   r26.0<1;1,0>:ud   8:w               {I@3}
        shr (8|M0)               r19.0<1>:ud   r25.0<1;1,0>:ud   8:w               {I@3}
        sync.nop                             null                             {Compacted,$7.src}
(W&f1.1) sel (1|M0)              r8.0<1>:f     r4.0<0;1,0>:f     0.0:f               {F@1}
        mov (8|M0)               r21.1<4>:b    r9.0<1;1,0>:d                    {I@3}
        mov (8|M0)               r12.0<4>:b    r16.0<1;1,0>:d                   {I@3}
        mov (8|M0)               r11.0<4>:b    r19.0<1;1,0>:d                   {I@3}
        mul (8|M0)               acc0.0<1>:f   r29.0<1;1,0>:f    r8.0<0;1,0>:f    {Compacted,F@1}
        mul (8|M0)               acc1.0<1>:f   r30.0<1;1,0>:f    r8.0<0;1,0>:f    {Compacted}
        mov (8|M0)               r14.0<4>:b    r26.0<1;1,0>:d                  
        mov (8|M0)               r13.0<4>:b    r25.0<1;1,0>:d                  
        mul (8|M0)               acc2.0<1>:f   r28.0<1;1,0>:f    r8.0<0;1,0>:f    {Compacted}
        mov (8|M0)               r16.0<4>:b    r10.0<1;1,0>:d                  
        mov (8|M0)               r21.2<4>:b    r11.0<4;1,0>:b                   {I@4}
        mul (8|M0)               acc3.0<1>:f   r27.0<1;1,0>:f    r8.0<0;1,0>:f    {Compacted}
        mov (8|M0)               r21.3<4>:b    r12.0<4;1,0>:b                  
        rnde (8|M0)              r11.0<1>:f    acc0.0<1;1,0>:f                  {Compacted,I@2}
        rnde (8|M0)              r12.0<1>:f    acc1.0<1;1,0>:f                  {Compacted,I@1}
(W)     mov (1|M0)               r2.0<1>:w     2:w                              
        mov (8|M0)               r16.1<4>:b    r18.0<1;1,0>:d                  
        sync.nop                             null                             {Compacted,$5.src}
        mov (8|M0)               r15.0<1>:d    r11.0<1;1,0>:f                   {Compacted,F@2}
        sync.nop                             null                             {Compacted,$4.src}
        mov (8|M0)               r17.0<1>:d    r12.0<1;1,0>:f                   {Compacted,F@1}
        mov (8|M0)               r16.2<4>:b    r13.0<4;1,0>:b                  
        mov (8|M0)               r16.3<4>:b    r14.0<4;1,0>:b                  
        rnde (8|M0)              r13.0<1>:f    acc3.0<1;1,0>:f                  {Compacted,I@2}
        rnde (8|M0)              r14.0<1>:f    acc2.0<1;1,0>:f                  {Compacted,I@1}
(W&f1.0) sel (1|M0)              r6.20<2>:b    r2.0<0;1,0>:w     1:w              
        shr (8|M0)               r18.0<1>:ud   r15.0<1;1,0>:ud   8:w              
        shr (8|M0)               r19.0<1>:ud   r17.0<1;1,0>:ud   8:w              
        mov (8|M0)               r7.0<1>:d     r13.0<1;1,0>:f                   {Compacted,F@2}
        mov (8|M0)               r4.0<1>:d     r14.0<1;1,0>:f                   {Compacted,F@1}
(W)     shl (1|M0)               r6.4<1>:d     r2.2<0;1,0>:d     2:w              
        mov (8|M0)               r10.0<4>:b    r15.0<1;1,0>:d                  
        mov (8|M0)               r3.0<4>:b     r17.0<1;1,0>:d                   {$1.src}
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r6.20<0;1,0>:ub   r111.0<1;1,0>:ud {I@7}
        sync.nop                             null                             {Compacted,$14.src}
        mov (8|M0)               r5.0<4>:b     r18.0<1;1,0>:d                   {I@7}
        mov (8|M0)               r9.0<4>:b     r19.0<1;1,0>:d                   {I@7}
        sync.nop                             null                             {Compacted,$3.src}
        shr (8|M0)               r20.0<1>:ud   r7.0<1;1,0>:ud    8:w               {I@7}
        shr (8|M0)               r8.0<1>:ud    r4.0<1;1,0>:ud    8:w               {I@7}
(W)     shr (1|M0)               r6.7<1>:ud    r112.1<0;1,0>:ud  3:w              
(W)     mul (1|M0)               acc0.0<1>:d   r112.0<0;1,0>:d   r6.8<0;1,0>:uw   {Compacted,I@7}
(W)     and (1|M0)               r2.1<1>:d     r6.6<0;1,0>:d     48:w              
        mov (8|M0)               r12.0<4>:b    r7.0<1;1,0>:d                   
        mov (8|M0)               r11.0<4>:b    r20.0<1;1,0>:d                   {I@6}
(W)     mach (1|M0)              r2.0<1>:d     r112.0<0;1,0>:d   r6.4<0;1,0>:d    {Compacted}
        mov (8|M0)               r12.1<4>:b    r4.0<1;1,0>:d                   
        mov (8|M0)               r11.1<4>:b    r8.0<1;1,0>:d                    {I@7}
        mov (8|M0)               r12.2<4>:b    r10.0<4;1,0>:b                  
        mov (8|M0)               r11.2<4>:b    r5.0<4;1,0>:b                   
        mov (8|M0)               r12.3<4>:b    r3.0<4;1,0>:b                   
        mov (8|M0)               r11.3<4>:b    r9.0<4;1,0>:b                   
(W)     mul (1|M0)               acc0.0<1>:d   r6.7<0;1,0>:d     r6.8<0;1,0>:uw  
        cmp (8|M0)    (eq)f0.1   null<1>:w     r6.0<1;1,0>:w     0:w              
        mov (8|M0)               r108.0<1>:d   r21.0<1;1,0>:d                  
        mov (8|M0)               r113.0<1>:d   r16.0<1;1,0>:d                  
(W)     add (1|M0)               r112.5<1>:d   r2.0<0;1,0>:d     r2.1<0;1,0>:d    {I@7}
        mov (8|M0)               r114.0<1>:d   r12.0<1;1,0>:d                   {I@7}
(W)     mach (1|M0)              r24.0<1>:d    r6.7<0;1,0>:d     r6.4<0;1,0>:d   
        mov (8|M0)               r109.0<1>:d   r11.0<1;1,0>:d                   {I@7}
(~f0.0) goto (8|M0)                          L5112                  L5112                
L5000:
(W)     mul (1|M0)               acc0.0<1>:d   r112.4<0;1,0>:d   r112.0<0;1,0>:uw {Compacted}
(W)     mach (1|M0)              r2.0<1>:d     r112.4<0;1,0>:d   r112.0<0;1,0>:d  {Compacted}
(f0.1)  sel (8|M0)               acc0.0<1>:f   r112.7<0;1,0>:f   r112.6<0;1,0>:f  {A@1}
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        add3 (8|M0)              acc2.0<1>:d   r2.0<0;0>:d       r112.1<0;0>:d     r111.0<1>:d     
        mul (8|M0)               r3.0<1>:f     acc0.0<1;1,0>:f   3.051851e-05:f              
        shl (8|M0)               r4.0<1>:d     acc2.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r4      r3:1    a0.0        0x22000504           {ExBSO,A@1,$8} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L5112:
        join (8|M0)                          L11656                                
L5128:
(W)     add (1|M0)               r2.0<1>:d     r24.0<0;1,0>:d    r112.4<0;1,0>:d  {Compacted}
        mul (8|M0)               r8.0<1>:f     r88.0<1;1,0>:f    -1.442695e+00:f               {$2.dst}
        sync.nop                             null                             {Compacted,$8.src}
(W)     shl (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     7:w               {Compacted,I@1}
        mul (8|M0)               r9.0<1>:f     r89.0<1;1,0>:f    -1.442695e+00:f              
        mul (8|M0)               r10.0<1>:f    r90.0<1;1,0>:f    -1.442695e+00:f              
        mul (8|M0)               r11.0<1>:f    r91.0<1;1,0>:f    -1.442695e+00:f              
(W)     add (1|M0)               r4.0<1>:d     r3.0<0;1,0>:d     r112.5<0;1,0>:d  {Compacted,I@1}
        math.exp (8|M0)          r12.0<1>:f    r8.0<1;1,0>:f                    {@4,$9}
(W)     shl (1|M0)               r5.0<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@1}
        math.exp (8|M0)          r3.0<1>:f     r9.0<1;1,0>:f                    {@3,$10}
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,F@1}
        math.exp (8|M0)          r13.0<1>:f    r11.0<1;1,0>:f                   {$11}
        add (8|M0)               r12.0<1>:f    r12.0<1;1,0>:f    1.0:f               {Compacted,$9.dst}
        sync.nop                             null                             {Compacted,I@2}
        math.exp (8|M0)          r4.0<1>:f     r10.0<1;1,0>:f                   {$12}
(W)     mov (1|M0)               r6.0<1>:f     r5.0<0;1,0>:f                    {Compacted}
(W)     add (1|M0)               r7.0<1>:d     r5.0<0;1,0>:d     256:w               {Compacted}
        add (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,$10.dst}
        add (8|M0)               r13.0<1>:f    r13.0<1;1,0>:f    1.0:f               {Compacted,$11.dst}
        add (8|M0)               r4.0<1>:f     r4.0<1;1,0>:f     1.0:f               {Compacted,$12.dst}
(W)     send.ugm (1|M0)          null     r6      r108:2  a0.0        0x2200C704           {ExBSO,A@4,$15} // wr:1+2, rd:0; store.ugm.d64x8t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r7      r113:2  a0.0        0x2200C704           {ExBSO,$2} // wr:1+2, rd:0; store.ugm.d64x8t.a32.bss[a0.0]
        mul (8|M0)               acc0.0<1>:f   r48.0<1;1,0>:f    r112.3<0;1,0>:f  {Compacted}
        mul (8|M0)               acc1.0<1>:f   r49.0<1;1,0>:f    r112.3<0;1,0>:f  {Compacted}
        mul (8|M0)               acc2.0<1>:f   r51.0<1;1,0>:f    r112.3<0;1,0>:f  {Compacted}
        mul (8|M0)               acc3.0<1>:f   r50.0<1;1,0>:f    r112.3<0;1,0>:f  {Compacted}
        math.inv (8|M0)          r5.0<1>:f     r12.0<1;1,0>:f                   {$6}
        math.inv (8|M0)          r14.0<1>:f    r13.0<1;1,0>:f                   {@6,$13}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r72.0<1;1,0>:f   {Compacted,$5.dst}
        sync.nop                             null                             {Compacted,$15.src}
        math.inv (8|M0)          r6.0<1>:f     r3.0<1;1,0>:f                    {$14}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r73.0<1;1,0>:f   {Compacted}
        sync.nop                             null                             {Compacted,$2.src}
        math.inv (8|M0)          r7.0<1>:f     r4.0<1;1,0>:f                    {@7,$0}
        mul (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r75.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc3.0<1>:f   acc3.0<1;1,0>:f   r74.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r12.0<1>:f    acc0.0<1;1,0>:f   r5.0<1;1,0>:f    {Compacted,$6.dst}
        mul (8|M0)               r3.0<1>:f     acc1.0<1;1,0>:f   r6.0<1;1,0>:f    {Compacted,$14.dst}
        mul (8|M0)               r13.0<1>:f    acc2.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted,$13.dst}
        mul (8|M0)               r4.0<1>:f     acc3.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,$0.dst}
        sel (8|M0)    (ge)f0.0   acc2.0<1>:f   (abs)r12.0<1;1,0>:f  (abs)r3.0<1;1,0>:f {Compacted,F@3}
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   (abs)r4.0<1;1,0>:f  (abs)r13.0<1;1,0>:f {Compacted,F@2}
(W)     mov (8|M0)               r17.0<1>:f    -inf:f                               {Compacted}
        mul (8|M0)               r5.0<1>:f     r84.0<1;1,0>:f    -1.442695e+00:f               {$3.dst}
        mul (8|M0)               r8.0<1>:f     r87.0<1;1,0>:f    -1.442695e+00:f              
        mul (8|M0)               r6.0<1>:f     r85.0<1;1,0>:f    -1.442695e+00:f              
        mul (8|M0)               r7.0<1>:f     r86.0<1;1,0>:f    -1.442695e+00:f              
        sel (8|M0)    (ge)f0.0   r17.0<1>:f    acc2.0<1;1,0>:f   acc0.0<1;1,0>:f 
        math.exp (8|M0)          r9.0<1>:f     r5.0<1;1,0>:f                    {@5,$1}
        math.exp (8|M0)          r14.0<1>:f    r8.0<1;1,0>:f                    {@4,$3}
(W)     mov (4|M0)               r2.0<1>:ud    r17.4<1;1,0>:ud                  {F@1}
        math.exp (8|M0)          r10.0<1>:f    r6.0<1;1,0>:f                    {$8}
(W)     sel (4|M0)    (ge)f0.0   r18.0<1>:f    r17.0<1;1,0>:f    r2.0<1;1,0>:f    {I@1}
        math.exp (8|M0)          r11.0<1>:f    r7.0<1;1,0>:f                    {$9}
        add (8|M0)               r9.0<1>:f     r9.0<1;1,0>:f     1.0:f               {Compacted,$1.dst}
        add (8|M0)               r14.0<1>:f    r14.0<1;1,0>:f    1.0:f               {Compacted,$3.dst}
        add (8|M0)               r10.0<1>:f    r10.0<1;1,0>:f    1.0:f               {Compacted,$8.dst}
(W)     mov (2|M0)               r19.0<1>:ud   r18.2<1;1,0>:ud                  {F@4}
        add (8|M0)               r11.0<1>:f    r11.0<1;1,0>:f    1.0:f               {Compacted,$9.dst}
        mul (8|M0)               acc0.0<1>:f   r52.0<1;1,0>:f    r112.2<0;1,0>:f  {Compacted}
        mul (8|M0)               acc2.0<1>:f   r55.0<1;1,0>:f    r112.2<0;1,0>:f  {Compacted}
        mul (8|M0)               acc1.0<1>:f   r53.0<1;1,0>:f    r112.2<0;1,0>:f  {Compacted}
        mul (8|M0)               acc3.0<1>:f   r54.0<1;1,0>:f    r112.2<0;1,0>:f  {Compacted}
        math.inv (8|M0)          r15.0<1>:f    r9.0<1;1,0>:f                    {@7,$10}
(W)     sel (2|M0)    (ge)f0.0   r20.0<1>:f    r18.0<1;1,0>:f    r19.0<1;1,0>:f   {I@1}
        math.inv (8|M0)          r16.0<1>:f    r10.0<1;1,0>:f                   {@7,$11}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r72.0<1;1,0>:f   {Compacted}
        math.inv (8|M0)          r17.0<1>:f    r11.0<1;1,0>:f                   {@7,$12}
        mul (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r75.0<1;1,0>:f   {Compacted}
        sync.nop                             null                             {Compacted,F@3}
        math.inv (8|M0)          r18.0<1>:f    r14.0<1;1,0>:f                   {$5}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r73.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc3.0<1>:f   acc3.0<1;1,0>:f   r74.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r15.0<1;1,0>:f   {Compacted,$10.dst}
        mul (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r18.0<1;1,0>:f   {Compacted,$5.dst}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r16.0<1;1,0>:f   {Compacted,$11.dst}
        mul (8|M0)               acc3.0<1>:f   acc3.0<1;1,0>:f   r17.0<1;1,0>:f   {Compacted,$12.dst}
(f1.0)  sel (8|M0)               r9.0<1>:f     acc0.0<1;1,0>:f   0.0:f              
(f1.0)  sel (8|M0)               r14.0<1>:f    acc2.0<1;1,0>:f   0.0:f              
(f1.0)  sel (8|M0)               r10.0<1>:f    acc1.0<1;1,0>:f   0.0:f              
(f1.0)  sel (8|M0)               acc3.0<1>:f   acc3.0<1;1,0>:f   0.0:f              
(W)     sel (1|M0)    (ge)f0.0   r24.2<1>:f    r20.0<0;1,0>:f    r20.1<0;1,0>:f  
        sel (8|M0)    (ge)f0.0   acc1.0<1>:f   (abs)r9.0<1;1,0>:f  (abs)r10.0<1;1,0>:f {Compacted,F@3}
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   (abs)acc3.0<1;1,0>:f  (abs)r14.0<1;1,0>:f {Compacted}
(W)     mov (8|M0)               r21.0<1>:f    -inf:f                               {Compacted}
(W)     math.inv (1|M0)          r5.0<1>:f     r24.2<0;1,0>:f                   {@4,$15}
        sel (8|M0)    (ge)f0.0   r21.0<1>:f    acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
(W)     cmp (1|M0)    (gt)f1.1   null<1>:f     r24.2<0;1,0>:f    0.0:f              
(W)     mov (4|M0)               r2.0<1>:ud    r21.4<1;1,0>:ud                  {F@2}
(W)     mul (1|M0)               r6.0<1>:f     r5.0<0;1,0>:f     32767.0:f               {$15.dst}
(W)     sel (4|M0)    (ge)f0.0   r15.0<1>:f    r21.0<1;1,0>:f    r2.0<1;1,0>:f    {I@1}
(W&f1.1) sel (1|M0)              r7.0<1>:f     r6.0<0;1,0>:f     0.0:f               {F@2}
(W)     mov (2|M0)               r16.0<1>:ud   r15.2<1;1,0>:ud                  {F@2}
        mul (8|M0)               acc0.0<1>:f   r12.0<1;1,0>:f    r7.0<0;1,0>:f    {Compacted,F@1}
        mul (8|M0)               acc1.0<1>:f   r3.0<1;1,0>:f     r7.0<0;1,0>:f    {Compacted}
(W)     sel (2|M0)    (ge)f0.0   r17.0<1>:f    r15.0<1;1,0>:f    r16.0<1;1,0>:f   {I@1}
        mul (8|M0)               r19.0<1>:f    r4.0<1;1,0>:f     r7.0<0;1,0>:f    {Compacted}
        mul (8|M0)               acc2.0<1>:f   r13.0<1;1,0>:f    r7.0<0;1,0>:f    {Compacted}
        rnde (8|M0)              r21.0<1>:f    acc0.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r15.0<1>:f    acc1.0<1;1,0>:f                  {Compacted}
(W)     sel (1|M0)    (ge)f0.0   r24.1<1>:f    r17.0<0;1,0>:f    r17.1<0;1,0>:f   {F@5}
        rnde (8|M0)              r23.0<1>:f    acc2.0<1;1,0>:f                  {Compacted,$13.src}
        sync.nop                             null                             {Compacted,$0.src}
        mov (8|M0)               r22.0<1>:d    r21.0<1;1,0>:f                   {Compacted,F@4}
        mov (8|M0)               r16.0<1>:d    r15.0<1;1,0>:f                   {Compacted,F@3}
        rnde (8|M0)              r17.0<1>:f    r19.0<1;1,0>:f                   {Compacted}
(W)     math.inv (1|M0)          r2.0<1>:f     r24.1<0;1,0>:f                   {@3,$2}
(W)     cmp (1|M0)    (gt)f1.1   null<1>:f     r24.1<0;1,0>:f    0.0:f              
        mov (8|M0)               r6.0<1>:d     r23.0<1;1,0>:f                   {Compacted,F@3}
        shr (8|M0)               r12.0<1>:ud   r22.0<1;1,0>:ud   8:w               {I@3}
        shr (8|M0)               r3.0<1>:ud    r16.0<1;1,0>:ud   8:w               {I@3}
        mov (8|M0)               r5.0<1>:d     r17.0<1;1,0>:f                   {Compacted,F@2}
        shr (8|M0)               r7.0<1>:ud    r6.0<1;1,0>:ud    8:w               {I@4}
        mov (8|M0)               r8.0<4>:b     r12.0<1;1,0>:d                   {I@4}
        shr (8|M0)               r4.0<1>:ud    r5.0<1;1,0>:ud    8:w               {I@3}
        mov (8|M0)               r8.1<4>:b     r3.0<1;1,0>:d                   
        sync.nop                             null                             {Compacted,$2.dst}
(W)     mul (1|M0)               r3.0<1>:f     r2.0<0;1,0>:f     32767.0:f               {I@1}
        mov (8|M0)               r19.0<4>:b    r6.0<1;1,0>:d                   
        mov (8|M0)               r18.0<4>:b    r5.0<1;1,0>:d                   
        mov (8|M0)               r15.0<4>:b    r7.0<1;1,0>:d                   
        mov (8|M0)               r13.0<4>:b    r4.0<1;1,0>:d                   
(W&f1.1) sel (1|M0)              r4.0<1>:f     r3.0<0;1,0>:f     0.0:f               {A@1}
        mov (8|M0)               r17.0<4>:b    r22.0<1;1,0>:d                  
        mov (8|M0)               r8.2<4>:b     r13.0<4;1,0>:b                  
        mov (8|M0)               r17.1<4>:b    r16.0<1;1,0>:d                  
        mul (8|M0)               acc0.0<1>:f   acc3.0<1;1,0>:f   r4.0<0;1,0>:f    {Compacted,F@1}
        mul (8|M0)               acc1.0<1>:f   r14.0<1;1,0>:f    r4.0<0;1,0>:f    {Compacted}
        mov (8|M0)               r8.3<4>:b     r15.0<4;1,0>:b                  
        mov (8|M0)               r17.2<4>:b    r18.0<4;1,0>:b                  
        mov (8|M0)               r17.3<4>:b    r19.0<4;1,0>:b                  
        mul (8|M0)               acc2.0<1>:f   r9.0<1;1,0>:f     r4.0<0;1,0>:f    {Compacted}
        mov (8|M0)               r125.0<1>:f   r8.0<1;1,0>:f                    {Compacted,I@3}
        rnde (8|M0)              r19.0<1>:f    acc1.0<1;1,0>:f                  {Compacted,I@1}
        mov (8|M0)               r123.0<1>:f   r17.0<1;1,0>:f                   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r10.0<1;1,0>:f    r4.0<0;1,0>:f    {Compacted}
        rnde (8|M0)              r17.0<1>:f    acc0.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r13.0<1>:f    acc2.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r3.0<1>:d     r19.0<1;1,0>:f                   {Compacted,F@5}
        rnde (8|M0)              r15.0<1>:f    acc1.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r18.0<1>:d    r17.0<1;1,0>:f                   {Compacted,F@3}
        mov (8|M0)               r6.0<1>:d     r13.0<1;1,0>:f                   {Compacted,F@2}
        shr (8|M0)               r4.0<1>:ud    r3.0<1;1,0>:ud    8:w               {I@3}
        mov (8|M0)               r16.0<1>:d    r15.0<1;1,0>:f                   {Compacted,F@1}
        shr (8|M0)               r11.0<1>:ud   r18.0<1;1,0>:ud   8:w               {I@4}
        mov (8|M0)               r14.0<4>:b    r3.0<1;1,0>:d                   
        mov (8|M0)               r13.0<4>:b    r18.0<1;1,0>:d                  
        shr (8|M0)               r9.0<1>:ud    r6.0<1;1,0>:ud    8:w               {I@6}
        mov (8|M0)               r12.0<4>:b    r4.0<1;1,0>:d                    {I@6}
        shr (8|M0)               r10.0<1>:ud   r16.0<1;1,0>:ud   8:w               {I@6}
        mov (8|M0)               r8.0<4>:b     r11.0<1;1,0>:d                   {I@6}
        mov (8|M0)               r5.0<4>:b     r6.0<1;1,0>:d                   
        mov (8|M0)               r7.0<4>:b     r9.0<1;1,0>:d                    {I@5}
        mov (8|M0)               r5.1<4>:b     r16.0<1;1,0>:d                  
        mov (8|M0)               r7.1<4>:b     r10.0<1;1,0>:d                   {I@5}
        mov (8|M0)               r5.2<4>:b     r13.0<4;1,0>:b                  
        mov (8|M0)               r7.2<4>:b     r8.0<4;1,0>:b                    {I@6}
        mov (8|M0)               r5.3<4>:b     r14.0<4;1,0>:b                  
        mov (8|M0)               r7.3<4>:b     r12.0<4;1,0>:b                  
(W)     add (1|M0)               r24.3<1>:d    r112.4<0;1,0>:d   1:w              
        mov (8|M0)               r124.0<1>:f   r5.0<1;1,0>:f                    {Compacted,A@3}
        mov (8|M0)               r126.0<1>:f   r7.0<1;1,0>:f                    {Compacted,I@2}
(~f0.0) goto (8|M0)                          L7248                  L7248                
L7136:
(W)     mul (1|M0)               acc0.0<1>:d   r24.3<0;1,0>:d    r112.0<0;1,0>:uw {Compacted,I@2}
(W)     mach (1|M0)              r2.0<1>:d     r24.3<0;1,0>:d    r112.0<0;1,0>:d  {Compacted}
(f0.1)  sel (8|M0)               acc0.0<1>:f   r24.2<0;1,0>:f    r24.1<0;1,0>:f   {A@1}
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        add3 (8|M0)              acc2.0<1>:d   r2.0<0;0>:d       r112.1<0;0>:d     r111.0<1>:d     
        mul (8|M0)               r3.0<1>:f     acc0.0<1;1,0>:f   3.051851e-05:f              
        shl (8|M0)               r4.0<1>:d     acc2.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r4      r3:1    a0.0        0x22000504           {ExBSO,A@1,$3} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L7248:
        join (8|M0)                          L11656                                
L7264:
(W)     add3 (1|M0)              r2.0<1>:d     r24.0<0;0>:d      r112.4<0;0>:d     1:w              
        mul (8|M0)               r8.0<1>:f     r92.0<1;1,0>:f    -1.442695e+00:f               {$13.dst}
        sync.nop                             null                             {Compacted,$3.src}
(W)     shl (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     7:w               {Compacted,I@1}
        mul (8|M0)               r9.0<1>:f     r93.0<1;1,0>:f    -1.442695e+00:f              
        mul (8|M0)               r10.0<1>:f    r94.0<1;1,0>:f    -1.442695e+00:f              
        mul (8|M0)               r11.0<1>:f    r95.0<1;1,0>:f    -1.442695e+00:f              
(W)     add (1|M0)               r4.0<1>:d     r3.0<0;1,0>:d     r112.5<0;1,0>:d  {Compacted,I@1}
        math.exp (8|M0)          r12.0<1>:f    r8.0<1;1,0>:f                    {@4,$5}
(W)     shl (1|M0)               r5.0<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@1}
        math.exp (8|M0)          r3.0<1>:f     r9.0<1;1,0>:f                    {@3,$6}
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,F@1}
        math.exp (8|M0)          r13.0<1>:f    r11.0<1;1,0>:f                   {$8}
        add (8|M0)               r12.0<1>:f    r12.0<1;1,0>:f    1.0:f               {Compacted,$5.dst}
        sync.nop                             null                             {Compacted,I@2}
        math.exp (8|M0)          r4.0<1>:f     r10.0<1;1,0>:f                   {$9}
(W)     mov (1|M0)               r6.0<1>:f     r5.0<0;1,0>:f                    {Compacted}
(W)     add (1|M0)               r7.0<1>:d     r5.0<0;1,0>:d     256:w               {Compacted}
        add (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,$6.dst}
        add (8|M0)               r13.0<1>:f    r13.0<1;1,0>:f    1.0:f               {Compacted,$8.dst}
        add (8|M0)               r4.0<1>:f     r4.0<1;1,0>:f     1.0:f               {Compacted,$9.dst}
(W)     send.ugm (1|M0)          null     r6      r125:2  a0.0        0x2200C704           {ExBSO,A@4,$10} // wr:1+2, rd:0; store.ugm.d64x8t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r7      r123:2  a0.0        0x2200C704           {ExBSO,$11} // wr:1+2, rd:0; store.ugm.d64x8t.a32.bss[a0.0]
        mul (8|M0)               acc0.0<1>:f   r56.0<1;1,0>:f    r112.3<0;1,0>:f  {Compacted}
        mul (8|M0)               acc1.0<1>:f   r57.0<1;1,0>:f    r112.3<0;1,0>:f  {Compacted}
        mul (8|M0)               acc2.0<1>:f   r59.0<1;1,0>:f    r112.3<0;1,0>:f  {Compacted}
        mul (8|M0)               acc3.0<1>:f   r58.0<1;1,0>:f    r112.3<0;1,0>:f  {Compacted}
        math.inv (8|M0)          r5.0<1>:f     r12.0<1;1,0>:f                   {$12}
        math.inv (8|M0)          r14.0<1>:f    r13.0<1;1,0>:f                   {@6,$13}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r76.0<1;1,0>:f   {Compacted,$4.dst}
        sync.nop                             null                             {Compacted,$10.src}
        math.inv (8|M0)          r6.0<1>:f     r3.0<1;1,0>:f                    {$15}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r77.0<1;1,0>:f   {Compacted}
        sync.nop                             null                             {Compacted,$11.src}
        math.inv (8|M0)          r7.0<1>:f     r4.0<1;1,0>:f                    {@7,$2}
        mul (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r79.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc3.0<1>:f   acc3.0<1;1,0>:f   r78.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r12.0<1>:f    acc0.0<1;1,0>:f   r5.0<1;1,0>:f    {Compacted,$12.dst}
        mul (8|M0)               r3.0<1>:f     acc1.0<1;1,0>:f   r6.0<1;1,0>:f    {Compacted,$15.dst}
        mul (8|M0)               r13.0<1>:f    acc2.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted,$13.dst}
        mul (8|M0)               r4.0<1>:f     acc3.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,$2.dst}
        sel (8|M0)    (ge)f0.0   acc2.0<1>:f   (abs)r12.0<1;1,0>:f  (abs)r3.0<1;1,0>:f {Compacted,F@3}
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   (abs)r4.0<1;1,0>:f  (abs)r13.0<1;1,0>:f {Compacted,F@2}
(W)     mov (8|M0)               r17.0<1>:f    -inf:f                               {Compacted}
        mul (8|M0)               r5.0<1>:f     r96.0<1;1,0>:f    -1.442695e+00:f               {$0.dst}
        mul (8|M0)               r8.0<1>:f     r99.0<1;1,0>:f    -1.442695e+00:f              
        mul (8|M0)               r6.0<1>:f     r97.0<1;1,0>:f    -1.442695e+00:f              
        mul (8|M0)               r7.0<1>:f     r98.0<1;1,0>:f    -1.442695e+00:f              
        sel (8|M0)    (ge)f0.0   r17.0<1>:f    acc2.0<1;1,0>:f   acc0.0<1;1,0>:f 
        math.exp (8|M0)          r9.0<1>:f     r5.0<1;1,0>:f                    {@5,$4}
        math.exp (8|M0)          r14.0<1>:f    r8.0<1;1,0>:f                    {@4,$7}
(W)     mov (4|M0)               r2.0<1>:ud    r17.4<1;1,0>:ud                  {F@1}
        math.exp (8|M0)          r10.0<1>:f    r6.0<1;1,0>:f                    {$3}
(W)     sel (4|M0)    (ge)f0.0   r18.0<1>:f    r17.0<1;1,0>:f    r2.0<1;1,0>:f    {I@1}
        math.exp (8|M0)          r11.0<1>:f    r7.0<1;1,0>:f                    {$5}
        add (8|M0)               r9.0<1>:f     r9.0<1;1,0>:f     1.0:f               {Compacted,$4.dst}
        add (8|M0)               r14.0<1>:f    r14.0<1;1,0>:f    1.0:f               {Compacted,$7.dst}
        add (8|M0)               r10.0<1>:f    r10.0<1;1,0>:f    1.0:f               {Compacted,$3.dst}
(W)     mov (2|M0)               r19.0<1>:ud   r18.2<1;1,0>:ud                  {F@4}
        add (8|M0)               r11.0<1>:f    r11.0<1;1,0>:f    1.0:f               {Compacted,$5.dst}
        mul (8|M0)               acc0.0<1>:f   r60.0<1;1,0>:f    r112.2<0;1,0>:f  {Compacted}
        mul (8|M0)               acc2.0<1>:f   r63.0<1;1,0>:f    r112.2<0;1,0>:f  {Compacted}
        mul (8|M0)               acc1.0<1>:f   r61.0<1;1,0>:f    r112.2<0;1,0>:f  {Compacted}
        mul (8|M0)               acc3.0<1>:f   r62.0<1;1,0>:f    r112.2<0;1,0>:f  {Compacted}
        math.inv (8|M0)          r15.0<1>:f    r9.0<1;1,0>:f                    {@7,$6}
(W)     sel (2|M0)    (ge)f0.0   r20.0<1>:f    r18.0<1;1,0>:f    r19.0<1;1,0>:f   {I@1}
        math.inv (8|M0)          r16.0<1>:f    r10.0<1;1,0>:f                   {@7,$8}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r76.0<1;1,0>:f   {Compacted}
        math.inv (8|M0)          r17.0<1>:f    r11.0<1;1,0>:f                   {@7,$9}
        mul (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r79.0<1;1,0>:f   {Compacted}
        sync.nop                             null                             {Compacted,F@3}
        math.inv (8|M0)          r18.0<1>:f    r14.0<1;1,0>:f                   {$14}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r77.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc3.0<1>:f   acc3.0<1;1,0>:f   r78.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r15.0<1;1,0>:f   {Compacted,$6.dst}
        mul (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r18.0<1;1,0>:f   {Compacted,$14.dst}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r16.0<1;1,0>:f   {Compacted,$8.dst}
        mul (8|M0)               acc3.0<1>:f   acc3.0<1;1,0>:f   r17.0<1;1,0>:f   {Compacted,$9.dst}
(f1.0)  sel (8|M0)               r9.0<1>:f     acc0.0<1;1,0>:f   0.0:f              
(f1.0)  sel (8|M0)               r14.0<1>:f    acc2.0<1;1,0>:f   0.0:f              
(f1.0)  sel (8|M0)               r10.0<1>:f    acc1.0<1;1,0>:f   0.0:f              
(f1.0)  sel (8|M0)               acc3.0<1>:f   acc3.0<1;1,0>:f   0.0:f              
(W)     sel (1|M0)    (ge)f0.0   r24.2<1>:f    r20.0<0;1,0>:f    r20.1<0;1,0>:f  
        sel (8|M0)    (ge)f0.0   acc1.0<1>:f   (abs)r9.0<1;1,0>:f  (abs)r10.0<1;1,0>:f {Compacted,F@3}
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   (abs)acc3.0<1;1,0>:f  (abs)r14.0<1;1,0>:f {Compacted}
(W)     mov (8|M0)               r21.0<1>:f    -inf:f                               {Compacted}
(W)     math.inv (1|M0)          r5.0<1>:f     r24.2<0;1,0>:f                   {@4,$10}
        sel (8|M0)    (ge)f0.0   r21.0<1>:f    acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
(W)     cmp (1|M0)    (gt)f1.1   null<1>:f     r24.2<0;1,0>:f    0.0:f              
(W)     mov (4|M0)               r2.0<1>:ud    r21.4<1;1,0>:ud                  {F@2}
(W)     mul (1|M0)               r6.0<1>:f     r5.0<0;1,0>:f     32767.0:f               {$10.dst}
(W)     sel (4|M0)    (ge)f0.0   r15.0<1>:f    r21.0<1;1,0>:f    r2.0<1;1,0>:f    {I@1}
(W&f1.1) sel (1|M0)              r7.0<1>:f     r6.0<0;1,0>:f     0.0:f               {F@2}
(W)     mov (2|M0)               r16.0<1>:ud   r15.2<1;1,0>:ud                  {F@2}
        mul (8|M0)               acc0.0<1>:f   r12.0<1;1,0>:f    r7.0<0;1,0>:f    {Compacted,F@1}
        mul (8|M0)               acc1.0<1>:f   r3.0<1;1,0>:f     r7.0<0;1,0>:f    {Compacted}
(W)     sel (2|M0)    (ge)f0.0   r17.0<1>:f    r15.0<1;1,0>:f    r16.0<1;1,0>:f   {I@1}
        mul (8|M0)               r19.0<1>:f    r4.0<1;1,0>:f     r7.0<0;1,0>:f    {Compacted}
        mul (8|M0)               acc2.0<1>:f   r13.0<1;1,0>:f    r7.0<0;1,0>:f    {Compacted}
        rnde (8|M0)              r21.0<1>:f    acc0.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r15.0<1>:f    acc1.0<1;1,0>:f                  {Compacted}
(W)     sel (1|M0)    (ge)f0.0   r24.1<1>:f    r17.0<0;1,0>:f    r17.1<0;1,0>:f   {F@5}
        rnde (8|M0)              r23.0<1>:f    acc2.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r22.0<1>:d    r21.0<1;1,0>:f                   {Compacted,F@4}
        mov (8|M0)               r16.0<1>:d    r15.0<1;1,0>:f                   {Compacted,F@3}
        rnde (8|M0)              r17.0<1>:f    r19.0<1;1,0>:f                   {Compacted}
(W)     math.inv (1|M0)          r2.0<1>:f     r24.1<0;1,0>:f                   {@3,$11}
(W)     cmp (1|M0)    (gt)f1.1   null<1>:f     r24.1<0;1,0>:f    0.0:f              
        mov (8|M0)               r6.0<1>:d     r23.0<1;1,0>:f                   {Compacted,F@3}
        shr (8|M0)               r12.0<1>:ud   r22.0<1;1,0>:ud   8:w               {I@3}
        shr (8|M0)               r3.0<1>:ud    r16.0<1;1,0>:ud   8:w               {I@3}
        mov (8|M0)               r5.0<1>:d     r17.0<1;1,0>:f                   {Compacted,F@2}
        shr (8|M0)               r7.0<1>:ud    r6.0<1;1,0>:ud    8:w               {I@4}
        mov (8|M0)               r8.0<4>:b     r12.0<1;1,0>:d                   {I@4}
        shr (8|M0)               r4.0<1>:ud    r5.0<1;1,0>:ud    8:w               {I@3}
        mov (8|M0)               r8.1<4>:b     r3.0<1;1,0>:d                   
        sync.nop                             null                             {Compacted,$11.dst}
(W)     mul (1|M0)               r3.0<1>:f     r2.0<0;1,0>:f     32767.0:f               {I@1}
        mov (8|M0)               r19.0<4>:b    r6.0<1;1,0>:d                   
        mov (8|M0)               r18.0<4>:b    r5.0<1;1,0>:d                   
        mov (8|M0)               r15.0<4>:b    r7.0<1;1,0>:d                   
        mov (8|M0)               r13.0<4>:b    r4.0<1;1,0>:d                   
(W&f1.1) sel (1|M0)              r4.0<1>:f     r3.0<0;1,0>:f     0.0:f               {A@1}
        mov (8|M0)               r17.0<4>:b    r22.0<1;1,0>:d                  
        mov (8|M0)               r8.2<4>:b     r13.0<4;1,0>:b                  
        mov (8|M0)               r17.1<4>:b    r16.0<1;1,0>:d                  
        mul (8|M0)               acc0.0<1>:f   acc3.0<1;1,0>:f   r4.0<0;1,0>:f    {Compacted,F@1}
        mul (8|M0)               acc1.0<1>:f   r14.0<1;1,0>:f    r4.0<0;1,0>:f    {Compacted}
        mov (8|M0)               r8.3<4>:b     r15.0<4;1,0>:b                  
        mov (8|M0)               r17.2<4>:b    r18.0<4;1,0>:b                  
        mov (8|M0)               r17.3<4>:b    r19.0<4;1,0>:b                  
        mul (8|M0)               acc2.0<1>:f   r9.0<1;1,0>:f     r4.0<0;1,0>:f    {Compacted}
        mov (8|M0)               r121.0<1>:f   r8.0<1;1,0>:f                    {Compacted,I@3}
        rnde (8|M0)              r19.0<1>:f    acc1.0<1;1,0>:f                  {Compacted,I@1}
        mov (8|M0)               r119.0<1>:f   r17.0<1;1,0>:f                   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r10.0<1;1,0>:f    r4.0<0;1,0>:f    {Compacted}
        rnde (8|M0)              r17.0<1>:f    acc0.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r13.0<1>:f    acc2.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r3.0<1>:d     r19.0<1;1,0>:f                   {Compacted,F@5}
        rnde (8|M0)              r15.0<1>:f    acc1.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r18.0<1>:d    r17.0<1;1,0>:f                   {Compacted,F@3}
        mov (8|M0)               r6.0<1>:d     r13.0<1;1,0>:f                   {Compacted,F@2}
        shr (8|M0)               r4.0<1>:ud    r3.0<1;1,0>:ud    8:w               {I@3}
        mov (8|M0)               r16.0<1>:d    r15.0<1;1,0>:f                   {Compacted,F@1}
        shr (8|M0)               r11.0<1>:ud   r18.0<1;1,0>:ud   8:w               {I@4}
        mov (8|M0)               r14.0<4>:b    r3.0<1;1,0>:d                   
        mov (8|M0)               r13.0<4>:b    r18.0<1;1,0>:d                  
        shr (8|M0)               r9.0<1>:ud    r6.0<1;1,0>:ud    8:w               {I@6}
        mov (8|M0)               r12.0<4>:b    r4.0<1;1,0>:d                    {I@6}
        shr (8|M0)               r10.0<1>:ud   r16.0<1;1,0>:ud   8:w               {I@6}
        mov (8|M0)               r8.0<4>:b     r11.0<1;1,0>:d                   {I@6}
        mov (8|M0)               r5.0<4>:b     r6.0<1;1,0>:d                   
        mov (8|M0)               r7.0<4>:b     r9.0<1;1,0>:d                    {I@5}
        mov (8|M0)               r5.1<4>:b     r16.0<1;1,0>:d                  
        mov (8|M0)               r7.1<4>:b     r10.0<1;1,0>:d                   {I@5}
        mov (8|M0)               r5.2<4>:b     r13.0<4;1,0>:b                  
        mov (8|M0)               r7.2<4>:b     r8.0<4;1,0>:b                    {I@6}
        mov (8|M0)               r5.3<4>:b     r14.0<4;1,0>:b                  
        mov (8|M0)               r7.3<4>:b     r12.0<4;1,0>:b                  
(W)     add (1|M0)               r24.3<1>:d    r112.4<0;1,0>:d   2:w              
        mov (8|M0)               r120.0<1>:f   r5.0<1;1,0>:f                    {Compacted,A@3}
        mov (8|M0)               r122.0<1>:f   r7.0<1;1,0>:f                    {Compacted,I@2}
(~f0.0) goto (8|M0)                          L9384                  L9384                
L9272:
(W)     mul (1|M0)               acc0.0<1>:d   r24.3<0;1,0>:d    r112.0<0;1,0>:uw {Compacted,I@2}
(W)     mach (1|M0)              r2.0<1>:d     r24.3<0;1,0>:d    r112.0<0;1,0>:d  {Compacted}
(f0.1)  sel (8|M0)               acc0.0<1>:f   r24.2<0;1,0>:f    r24.1<0;1,0>:f   {A@1}
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        add3 (8|M0)              acc2.0<1>:d   r2.0<0;0>:d       r112.1<0;0>:d     r111.0<1>:d     
        mul (8|M0)               r3.0<1>:f     acc0.0<1;1,0>:f   3.051851e-05:f              
        shl (8|M0)               r4.0<1>:d     acc2.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r4      r3:1    a0.0        0x22000504           {ExBSO,A@1,$12} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L9384:
        join (8|M0)                          L11656                                
L9400:
(W)     add3 (1|M0)              r2.0<1>:d     r24.0<0;0>:d      r112.4<0;0>:d     2:w              
        mul (8|M0)               r8.0<1>:f     r100.0<1;1,0>:f   -1.442695e+00:f               {$14.dst}
        sync.nop                             null                             {Compacted,$12.src}
(W)     shl (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     7:w               {Compacted,I@1}
        mul (8|M0)               r9.0<1>:f     r101.0<1;1,0>:f   -1.442695e+00:f              
        mul (8|M0)               r10.0<1>:f    r102.0<1;1,0>:f   -1.442695e+00:f              
        mul (8|M0)               r11.0<1>:f    r103.0<1;1,0>:f   -1.442695e+00:f              
(W)     add (1|M0)               r4.0<1>:d     r3.0<0;1,0>:d     r112.5<0;1,0>:d  {Compacted,I@1}
        math.exp (8|M0)          r12.0<1>:f    r8.0<1;1,0>:f                    {@4,$13}
(W)     shl (1|M0)               r5.0<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@1}
        math.exp (8|M0)          r3.0<1>:f     r9.0<1;1,0>:f                    {@3,$14}
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,F@1}
        math.exp (8|M0)          r13.0<1>:f    r11.0<1;1,0>:f                   {$15}
        add (8|M0)               r12.0<1>:f    r12.0<1;1,0>:f    1.0:f               {Compacted,$13.dst}
        sync.nop                             null                             {Compacted,I@2}
        math.exp (8|M0)          r4.0<1>:f     r10.0<1;1,0>:f                   {$0}
(W)     mov (1|M0)               r6.0<1>:f     r5.0<0;1,0>:f                    {Compacted}
(W)     add (1|M0)               r7.0<1>:d     r5.0<0;1,0>:d     256:w               {Compacted}
        add (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,$14.dst}
        add (8|M0)               r13.0<1>:f    r13.0<1;1,0>:f    1.0:f               {Compacted,$15.dst}
        add (8|M0)               r4.0<1>:f     r4.0<1;1,0>:f     1.0:f               {Compacted,$0.dst}
(W)     send.ugm (1|M0)          null     r6      r121:2  a0.0        0x2200C704           {ExBSO,A@4,$2} // wr:1+2, rd:0; store.ugm.d64x8t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r7      r119:2  a0.0        0x2200C704           {ExBSO,$3} // wr:1+2, rd:0; store.ugm.d64x8t.a32.bss[a0.0]
        mul (8|M0)               acc0.0<1>:f   r64.0<1;1,0>:f    r112.3<0;1,0>:f  {Compacted}
        mul (8|M0)               acc1.0<1>:f   r65.0<1;1,0>:f    r112.3<0;1,0>:f  {Compacted}
        mul (8|M0)               acc2.0<1>:f   r67.0<1;1,0>:f    r112.3<0;1,0>:f  {Compacted}
        mul (8|M0)               acc3.0<1>:f   r66.0<1;1,0>:f    r112.3<0;1,0>:f  {Compacted}
        math.inv (8|M0)          r5.0<1>:f     r12.0<1;1,0>:f                   {$4}
        math.inv (8|M0)          r14.0<1>:f    r13.0<1;1,0>:f                   {@6,$5}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r80.0<1;1,0>:f   {Compacted,$7.dst}
        sync.nop                             null                             {Compacted,$2.src}
        math.inv (8|M0)          r6.0<1>:f     r3.0<1;1,0>:f                    {$6}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r81.0<1;1,0>:f   {Compacted}
        sync.nop                             null                             {Compacted,$3.src}
        math.inv (8|M0)          r7.0<1>:f     r4.0<1;1,0>:f                    {@7,$8}
        mul (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r83.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc3.0<1>:f   acc3.0<1;1,0>:f   r82.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r12.0<1>:f    acc0.0<1;1,0>:f   r5.0<1;1,0>:f    {Compacted,$4.dst}
        mul (8|M0)               r3.0<1>:f     acc1.0<1;1,0>:f   r6.0<1;1,0>:f    {Compacted,$6.dst}
        mul (8|M0)               r13.0<1>:f    acc2.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted,$5.dst}
        mul (8|M0)               r4.0<1>:f     acc3.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,$8.dst}
        sel (8|M0)    (ge)f0.0   acc2.0<1>:f   (abs)r12.0<1;1,0>:f  (abs)r3.0<1;1,0>:f {Compacted,F@3}
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   (abs)r4.0<1;1,0>:f  (abs)r13.0<1;1,0>:f {Compacted,F@2}
(W)     mov (8|M0)               r17.0<1>:f    -inf:f                               {Compacted}
        mul (8|M0)               r5.0<1>:f     r104.0<1;1,0>:f   -1.442695e+00:f               {$1.dst}
        mul (8|M0)               r8.0<1>:f     r107.0<1;1,0>:f   -1.442695e+00:f              
        mul (8|M0)               r6.0<1>:f     r105.0<1;1,0>:f   -1.442695e+00:f              
        mul (8|M0)               r7.0<1>:f     r106.0<1;1,0>:f   -1.442695e+00:f              
        sel (8|M0)    (ge)f0.0   r17.0<1>:f    acc2.0<1;1,0>:f   acc0.0<1;1,0>:f 
        math.exp (8|M0)          r9.0<1>:f     r5.0<1;1,0>:f                    {@5,$9}
        math.exp (8|M0)          r14.0<1>:f    r8.0<1;1,0>:f                    {@4,$10}
(W)     mov (4|M0)               r2.0<1>:ud    r17.4<1;1,0>:ud                  {F@1}
        math.exp (8|M0)          r10.0<1>:f    r6.0<1;1,0>:f                    {$11}
(W)     sel (4|M0)    (ge)f0.0   r18.0<1>:f    r17.0<1;1,0>:f    r2.0<1;1,0>:f    {I@1}
        math.exp (8|M0)          r11.0<1>:f    r7.0<1;1,0>:f                    {$12}
        add (8|M0)               r9.0<1>:f     r9.0<1;1,0>:f     1.0:f               {Compacted,$9.dst}
        add (8|M0)               r14.0<1>:f    r14.0<1;1,0>:f    1.0:f               {Compacted,$10.dst}
        add (8|M0)               r10.0<1>:f    r10.0<1;1,0>:f    1.0:f               {Compacted,$11.dst}
(W)     mov (2|M0)               r19.0<1>:ud   r18.2<1;1,0>:ud                  {F@4}
        add (8|M0)               r11.0<1>:f    r11.0<1;1,0>:f    1.0:f               {Compacted,$12.dst}
        mul (8|M0)               acc0.0<1>:f   r68.0<1;1,0>:f    r112.2<0;1,0>:f  {Compacted}
        mul (8|M0)               acc2.0<1>:f   r71.0<1;1,0>:f    r112.2<0;1,0>:f  {Compacted}
        mul (8|M0)               acc1.0<1>:f   r69.0<1;1,0>:f    r112.2<0;1,0>:f  {Compacted}
        mul (8|M0)               acc3.0<1>:f   r70.0<1;1,0>:f    r112.2<0;1,0>:f  {Compacted}
        math.inv (8|M0)          r15.0<1>:f    r9.0<1;1,0>:f                    {@7,$13}
(W)     sel (2|M0)    (ge)f0.0   r20.0<1>:f    r18.0<1;1,0>:f    r19.0<1;1,0>:f   {I@1}
        math.inv (8|M0)          r16.0<1>:f    r10.0<1;1,0>:f                   {@7,$14}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r80.0<1;1,0>:f   {Compacted}
        math.inv (8|M0)          r17.0<1>:f    r11.0<1;1,0>:f                   {@7,$15}
        mul (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r83.0<1;1,0>:f   {Compacted}
        sync.nop                             null                             {Compacted,F@3}
        math.inv (8|M0)          r18.0<1>:f    r14.0<1;1,0>:f                   {$0}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r81.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc3.0<1>:f   acc3.0<1;1,0>:f   r82.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r15.0<1;1,0>:f   {Compacted,$13.dst}
        mul (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r18.0<1;1,0>:f   {Compacted,$0.dst}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r16.0<1;1,0>:f   {Compacted,$14.dst}
        mul (8|M0)               acc3.0<1>:f   acc3.0<1;1,0>:f   r17.0<1;1,0>:f   {Compacted,$15.dst}
(f1.0)  sel (8|M0)               r9.0<1>:f     acc0.0<1;1,0>:f   0.0:f              
(f1.0)  sel (8|M0)               r14.0<1>:f    acc2.0<1;1,0>:f   0.0:f              
(f1.0)  sel (8|M0)               r10.0<1>:f    acc1.0<1;1,0>:f   0.0:f              
(f1.0)  sel (8|M0)               acc3.0<1>:f   acc3.0<1;1,0>:f   0.0:f              
(W)     sel (1|M0)    (ge)f0.0   r112.3<1>:f   r20.0<0;1,0>:f    r20.1<0;1,0>:f  
        sel (8|M0)    (ge)f0.0   acc1.0<1>:f   (abs)r9.0<1;1,0>:f  (abs)r10.0<1;1,0>:f {Compacted,F@3}
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   (abs)acc3.0<1;1,0>:f  (abs)r14.0<1;1,0>:f {Compacted}
(W)     mov (8|M0)               r21.0<1>:f    -inf:f                               {Compacted}
(W)     math.inv (1|M0)          r5.0<1>:f     r112.3<0;1,0>:f                  {@4,$7}
        sel (8|M0)    (ge)f0.0   r21.0<1>:f    acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
(W)     cmp (1|M0)    (gt)f1.0   null<1>:f     r112.3<0;1,0>:f   0.0:f              
(W)     mov (4|M0)               r2.0<1>:ud    r21.4<1;1,0>:ud                  {F@2}
(W)     mul (1|M0)               r6.0<1>:f     r5.0<0;1,0>:f     32767.0:f               {$7.dst}
(W)     sel (4|M0)    (ge)f0.0   r15.0<1>:f    r21.0<1;1,0>:f    r2.0<1;1,0>:f    {I@1}
(W&f1.0) sel (1|M0)              r7.0<1>:f     r6.0<0;1,0>:f     0.0:f               {F@2}
(W)     mov (2|M0)               r16.0<1>:ud   r15.2<1;1,0>:ud                  {F@2}
        mul (8|M0)               acc0.0<1>:f   r12.0<1;1,0>:f    r7.0<0;1,0>:f    {Compacted,F@1}
        mul (8|M0)               acc1.0<1>:f   r3.0<1;1,0>:f     r7.0<0;1,0>:f    {Compacted}
(W)     sel (2|M0)    (ge)f0.0   r17.0<1>:f    r15.0<1;1,0>:f    r16.0<1;1,0>:f   {I@1}
        mul (8|M0)               r19.0<1>:f    r4.0<1;1,0>:f     r7.0<0;1,0>:f    {Compacted}
        mul (8|M0)               acc2.0<1>:f   r13.0<1;1,0>:f    r7.0<0;1,0>:f    {Compacted}
        rnde (8|M0)              r21.0<1>:f    acc0.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r15.0<1>:f    acc1.0<1;1,0>:f                  {Compacted}
(W)     sel (1|M0)    (ge)f0.0   r112.2<1>:f   r17.0<0;1,0>:f    r17.1<0;1,0>:f   {F@5}
        rnde (8|M0)              r23.0<1>:f    acc2.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r22.0<1>:d    r21.0<1;1,0>:f                   {Compacted,F@4}
        mov (8|M0)               r16.0<1>:d    r15.0<1;1,0>:f                   {Compacted,F@3}
        rnde (8|M0)              r17.0<1>:f    r19.0<1;1,0>:f                   {Compacted}
(W)     math.inv (1|M0)          r2.0<1>:f     r112.2<0;1,0>:f                  {@3,$8}
(W)     cmp (1|M0)    (gt)f1.1   null<1>:f     r112.2<0;1,0>:f   0.0:f              
        mov (8|M0)               r6.0<1>:d     r23.0<1;1,0>:f                   {Compacted,F@3}
        shr (8|M0)               r12.0<1>:ud   r22.0<1;1,0>:ud   8:w               {I@3}
        shr (8|M0)               r3.0<1>:ud    r16.0<1;1,0>:ud   8:w               {I@3}
        mov (8|M0)               r5.0<1>:d     r17.0<1;1,0>:f                   {Compacted,F@2}
        shr (8|M0)               r7.0<1>:ud    r6.0<1;1,0>:ud    8:w               {I@4}
        mov (8|M0)               r8.0<4>:b     r12.0<1;1,0>:d                   {I@4}
        shr (8|M0)               r4.0<1>:ud    r5.0<1;1,0>:ud    8:w               {I@3}
        mov (8|M0)               r8.1<4>:b     r3.0<1;1,0>:d                   
        sync.nop                             null                             {Compacted,$8.dst}
(W)     mul (1|M0)               r3.0<1>:f     r2.0<0;1,0>:f     32767.0:f               {I@1}
        mov (8|M0)               r19.0<4>:b    r6.0<1;1,0>:d                   
        mov (8|M0)               r18.0<4>:b    r5.0<1;1,0>:d                   
        mov (8|M0)               r15.0<4>:b    r7.0<1;1,0>:d                   
        mov (8|M0)               r13.0<4>:b    r4.0<1;1,0>:d                   
(W&f1.1) sel (1|M0)              r4.0<1>:f     r3.0<0;1,0>:f     0.0:f               {A@1}
        mov (8|M0)               r17.0<4>:b    r22.0<1;1,0>:d                  
        mov (8|M0)               r8.2<4>:b     r13.0<4;1,0>:b                  
        mov (8|M0)               r17.1<4>:b    r16.0<1;1,0>:d                  
        mul (8|M0)               acc0.0<1>:f   acc3.0<1;1,0>:f   r4.0<0;1,0>:f    {Compacted,F@1}
        mul (8|M0)               acc1.0<1>:f   r14.0<1;1,0>:f    r4.0<0;1,0>:f    {Compacted}
        mov (8|M0)               r8.3<4>:b     r15.0<4;1,0>:b                  
        mov (8|M0)               r17.2<4>:b    r18.0<4;1,0>:b                  
        mov (8|M0)               r17.3<4>:b    r19.0<4;1,0>:b                  
        mul (8|M0)               acc2.0<1>:f   r9.0<1;1,0>:f     r4.0<0;1,0>:f    {Compacted}
        mov (8|M0)               r117.0<1>:f   r8.0<1;1,0>:f                    {Compacted,I@3}
        rnde (8|M0)              r19.0<1>:f    acc1.0<1;1,0>:f                  {Compacted,I@1}
        mov (8|M0)               r115.0<1>:f   r17.0<1;1,0>:f                   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r10.0<1;1,0>:f    r4.0<0;1,0>:f    {Compacted}
        rnde (8|M0)              r17.0<1>:f    acc0.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r13.0<1>:f    acc2.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r3.0<1>:d     r19.0<1;1,0>:f                   {Compacted,F@5}
        rnde (8|M0)              r15.0<1>:f    acc1.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r18.0<1>:d    r17.0<1;1,0>:f                   {Compacted,F@3}
        mov (8|M0)               r6.0<1>:d     r13.0<1;1,0>:f                   {Compacted,F@2}
        shr (8|M0)               r4.0<1>:ud    r3.0<1;1,0>:ud    8:w               {I@3}
        mov (8|M0)               r16.0<1>:d    r15.0<1;1,0>:f                   {Compacted,F@1}
        shr (8|M0)               r11.0<1>:ud   r18.0<1;1,0>:ud   8:w               {I@4}
        mov (8|M0)               r14.0<4>:b    r3.0<1;1,0>:d                   
        mov (8|M0)               r13.0<4>:b    r18.0<1;1,0>:d                  
        shr (8|M0)               r9.0<1>:ud    r6.0<1;1,0>:ud    8:w               {I@6}
        mov (8|M0)               r12.0<4>:b    r4.0<1;1,0>:d                    {I@6}
        shr (8|M0)               r10.0<1>:ud   r16.0<1;1,0>:ud   8:w               {I@6}
        mov (8|M0)               r8.0<4>:b     r11.0<1;1,0>:d                   {I@6}
        mov (8|M0)               r5.0<4>:b     r6.0<1;1,0>:d                   
        mov (8|M0)               r7.0<4>:b     r9.0<1;1,0>:d                    {I@5}
        mov (8|M0)               r5.1<4>:b     r16.0<1;1,0>:d                  
        mov (8|M0)               r7.1<4>:b     r10.0<1;1,0>:d                   {I@5}
        mov (8|M0)               r5.2<4>:b     r13.0<4;1,0>:b                  
        mov (8|M0)               r7.2<4>:b     r8.0<4;1,0>:b                    {I@6}
        mov (8|M0)               r5.3<4>:b     r14.0<4;1,0>:b                  
        mov (8|M0)               r7.3<4>:b     r12.0<4;1,0>:b                  
(W)     add (1|M0)               r24.1<1>:d    r112.4<0;1,0>:d   3:w              
        mov (8|M0)               r116.0<1>:f   r5.0<1;1,0>:f                    {Compacted,A@3}
        mov (8|M0)               r118.0<1>:f   r7.0<1;1,0>:f                    {Compacted,I@2}
(~f0.0) goto (8|M0)                          L11520                  L11520                
L11408:
(W)     mul (1|M0)               acc0.0<1>:d   r24.1<0;1,0>:d    r112.0<0;1,0>:uw {Compacted,I@2}
(W)     mach (1|M0)              r2.0<1>:d     r24.1<0;1,0>:d    r112.0<0;1,0>:d  {Compacted}
(f0.1)  sel (8|M0)               acc0.0<1>:f   r112.3<0;1,0>:f   r112.2<0;1,0>:f  {A@1}
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        add3 (8|M0)              acc2.0<1>:d   r2.0<0;0>:d       r112.1<0;0>:d     r111.0<1>:d     
        mul (8|M0)               r3.0<1>:f     acc0.0<1;1,0>:f   3.051851e-05:f              
        shl (8|M0)               r4.0<1>:d     acc2.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r4      r3:1    a0.0        0x22000504           {ExBSO,A@1,$9} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L11520:
        join (8|M0)                          L11656                                
L11536:
(W)     add3 (1|M0)              r2.0<1>:d     r24.0<0;0>:d      r112.4<0;0>:d     3:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$9.src}
(W)     shl (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     7:w               {Compacted,I@2}
(W)     add (1|M0)               r4.0<1>:d     r3.0<0;1,0>:d     r112.5<0;1,0>:d  {Compacted,I@1}
(W)     shl (1|M0)               r5.0<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     mov (1|M0)               r6.0<1>:f     r5.0<0;1,0>:f                    {Compacted,I@1}
(W)     add (1|M0)               r7.0<1>:d     r5.0<0;1,0>:d     256:w               {Compacted}
        sync.nop                             null                             {Compacted,F@1}
(W)     send.ugm (1|M0)          null     r6      r117:2  a0.0        0x2200C704           {ExBSO,$10} // wr:1+2, rd:0; store.ugm.d64x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r7      r115:2  a0.0        0x2200C704           {ExBSO,A@1,$11} // wr:1+2, rd:0; store.ugm.d64x8t.a32.bss[a0.0]
L11656:
        join (8|M0)                          L11672                                
L11672:
(W)     mov (8|M0)               r127.0<1>:f   r110.0<1;1,0>:f                  {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L11696:
(W)     mov (16|M0)              null<1>:ud    0x22D8BB90:ud                             
(W)     mov (16|M0)              null<1>:ud    0x41B8721E:ud                             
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
