L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r42.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     mov (1|M0)               a0.0<1>:ud    r2.7<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r3.0<1>:ud    4:w                              
(W)     mov (1|M0)               r43.0<1>:d    r42.6<0;1,0>:d                   {I@4}
(W)     shl (1|M0)               r2.0<1>:d     r42.1<0;1,0>:d    4:w               {Compacted}
(W)     send.ugm (1|M0)          r4       r3      null:0  a0.0        0x22108500           {ExBSO,A@3,$1} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     shl (1|M0)               r43.1<1>:d    r43.0<0;1,0>:d    1:w               {Compacted,I@2}
(W)     add (1|M0)               r43.2<1>:d    r42.8<0;1,0>:ub   r2.0<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r43.3<1>:d    r4.0<0;1,0>:d                    {$1.dst}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r43.1<0;1,0>:ud   r43.3<0;1,0>:ud  {I@1}
(W&f0.0) cmp (8|M0)   (lt)f0.0   null<1>:ud    r43.2<0;1,0>:ud   r2.2<0;1,0>:ud  
(~f0.0) goto (8|M0)                          L11968                  L11968                
L272:
(W)     add (1|M0)               r2.0<1>:d     r43.1<0;1,0>:d    1:w               {Compacted}
(W)     add (1|M0)               r2.1<1>:d     r43.3<0;1,0>:d    -1:w              
(W)     mul (1|M0)               acc0.0<1>:d   r43.1<0;1,0>:d    r2.4<0;1,0>:uw  
(W)     sel (1|M0)    (lt)f0.0   r3.0<1>:ud    r2.0<0;1,0>:ud    r2.1<0;1,0>:ud   {I@2}
(W)     mach (1|M0)              r4.0<1>:d     r43.1<0;1,0>:d    r2.2<0;1,0>:d   
(W)     mul (1|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r2.4<0;1,0>:uw   {Compacted,I@2}
(W)     mach (1|M0)              r5.0<1>:d     r3.0<0;1,0>:d     r2.2<0;1,0>:d    {Compacted}
        mov (8|M0)               r6.0<1>:w     0x76543210:v                              
(W)     add (1|M0)               r6.4<1>:d     r4.0<0;1,0>:d     r43.2<0;1,0>:d   {I@4}
(W)     add (1|M0)               r4.1<1>:d     r5.0<0;1,0>:d     r43.2<0;1,0>:d   {I@3}
        mov (8|M0)               r48.0<1>:d    r6.0<1;1,0>:w                    {I@3}
(W)     shl (1|M0)               r7.0<1>:d     r6.4<0;1,0>:d     5:w               {Compacted,I@3}
(W)     shl (1|M0)               r6.5<1>:d     r4.1<0;1,0>:d     5:w               {I@3}
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
        or (8|M0)                acc0.0<1>:d   r7.0<0;1,0>:d     r48.0<1;1,0>:d   {I@3}
        or (8|M0)                acc2.0<1>:d   r6.5<0;1,0>:d     r48.0<1;1,0>:d   {I@3}
        shl (8|M0)               r11.0<1>:d    acc0.0<1;1,0>:d   4:w              
        shl (8|M0)               r10.0<1>:d    acc2.0<1;1,0>:d   4:w              
        send.ugm (8|M0)          r16      r11     null:0  a0.0        0x22403500           {ExBSO,A@2,$2} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r12      r10     null:0  a0.0        0x22403500           {ExBSO,A@1,$3} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        add (8|M0)               r5.0<1>:d     acc0.0<1;1,0>:d   8:w              
        add (8|M0)               r3.0<1>:d     acc2.0<1;1,0>:d   8:w              
        shl (8|M0)               r57.0<1>:d    r5.0<1;1,0>:d     4:w               {Compacted,I@2}
        shl (8|M0)               r72.0<1>:d    r3.0<1;1,0>:d     4:w               {Compacted,I@2}
        send.ugm (8|M0)          r58      r57     null:0  a0.0        0x22403500           {ExBSO,A@2,$4} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r73      r72     null:0  a0.0        0x22403500           {ExBSO,A@1,$5} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        add (8|M0)               r7.0<1>:d     acc0.0<1;1,0>:d   16:w              
        add (8|M0)               r4.0<1>:d     acc2.0<1;1,0>:d   16:w              
        shl (8|M0)               r62.0<1>:d    r7.0<1;1,0>:d     4:w               {Compacted,I@2}
        shl (8|M0)               r77.0<1>:d    r4.0<1;1,0>:d     4:w               {Compacted,I@2}
        send.ugm (8|M0)          r63      r62     null:0  a0.0        0x22403500           {ExBSO,A@2,$6} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r78      r77     null:0  a0.0        0x22403500           {ExBSO,A@1,$7} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        add (8|M0)               acc0.0<1>:d   acc0.0<1;1,0>:d   24:w              
        add (8|M0)               acc2.0<1>:d   acc2.0<1;1,0>:d   24:w              
        shl (8|M0)               r67.0<1>:d    acc0.0<1;1,0>:d   4:w              
        shl (8|M0)               r82.0<1>:d    acc2.0<1;1,0>:d   4:w              
        send.ugm (8|M0)          r68      r67     null:0  a0.0        0x22403500           {ExBSO,A@2,$8} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r83      r82     null:0  a0.0        0x22403500           {ExBSO,A@1,$9} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(W)     mov (1|M0)               a0.2<1>:ud    r2.5<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               a0.0<1>:ud    r2.7<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r3.0<1>:ud    8:w                              
        shl (8|M0)               r5.0<1>:d     r48.0<1;1,0>:d    4:w               {Compacted}
        send.ugm (8|M0)          r22      r10     null:0  a0.2        0x22403500           {ExBSO,$10} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.2]
        send.ugm (8|M0)          r26      r11     null:0  a0.2        0x22403500           {ExBSO,$11} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.2]
(W)     send.ugm (1|M0)          r4       r3      null:0  a0.0        0x22108500           {ExBSO,A@2,$12} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r2.0<0;1,0>:ud    r43.3<0;1,0>:ud 
(W)     shl (1|M0)               r43.6<1>:d    r43.2<0;1,0>:d    2:w              
        send.ugm (8|M0)          r30      r5      null:0  a0.0        0x22403500           {ExBSO,A@4,$13} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        mul (8|M0)               r21.0<1>:f    r16.0<1;1,0>:f    r16.0<1;1,0>:f   {Compacted,$2.dst}
        mul (8|M0)               r34.0<1>:f    r17.0<1;1,0>:f    r17.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r10.0<1>:f    r18.0<1;1,0>:f    r18.0<1;1,0>:f   {Compacted,$10.src}
        mul (8|M0)               r35.0<1>:f    r19.0<1;1,0>:f    r19.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc0.0<1>:f   r12.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted,$3.dst}
        mul (8|M0)               acc1.0<1>:f   r13.0<1;1,0>:f    r13.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   r14.0<1;1,0>:f    r14.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc3.0<1>:f   r15.0<1;1,0>:f    r15.0<1;1,0>:f   {Compacted}
        add (8|M0)               r21.0<1>:f    r21.0<1;1,0>:f    r34.0<1;1,0>:f   {Compacted,F@7}
        add (8|M0)               r10.0<1>:f    r10.0<1;1,0>:f    r35.0<1;1,0>:f   {Compacted,F@6}
        add (8|M0)               r7.0<1>:f     acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        add (8|M0)               r9.0<1>:f     acc2.0<1;1,0>:f   acc3.0<1;1,0>:f 
        mul (8|M0)               r40.0<1>:f    r58.0<1;1,0>:f    r58.0<1;1,0>:f   {Compacted,$4.dst}
// The second of a pair of sums goes to another bank than the first (r49, r52, r53 here; r116-r120 below).
        mul (8|M0)               r49.0<1>:f    r59.0<1;1,0>:f    r59.0<1;1,0>:f   {Compacted}
        sync.nop                             null                             {Compacted,$11.src}
        mul (8|M0)               r11.0<1>:f    r73.0<1;1,0>:f    r73.0<1;1,0>:f   {Compacted,$5.dst}
        mul (8|M0)               r36.0<1>:f    r74.0<1;1,0>:f    r74.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   r75.0<1;1,0>:f    r75.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc3.0<1>:f   r76.0<1;1,0>:f    r76.0<1;1,0>:f   {Compacted}
        add (8|M0)               r39.0<1>:f    r21.0<1;1,0>:f    r10.0<1;1,0>:f   {Compacted,F@7}
        mul (8|M0)               acc0.0<1>:f   r60.0<1;1,0>:f    r60.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r61.0<1;1,0>:f    r61.0<1;1,0>:f   {Compacted}
        sync.nop                             null                             {Compacted,$12.src}
        add (8|M0)               r3.0<1>:f     r7.0<1;1,0>:f     r9.0<1;1,0>:f    {Compacted,F@7}
        add (8|M0)               r40.0<1>:f    r40.0<1;1,0>:f    r49.0<1;1,0>:f   {Compacted,F@7}
        add (8|M0)               r11.0<1>:f    r11.0<1;1,0>:f    r36.0<1;1,0>:f   {Compacted,F@7}
        add (8|M0)               r37.0<1>:f    acc2.0<1;1,0>:f   acc3.0<1;1,0>:f 
(W)     add (1|M0)               r2.4<1>:f     r39.0<0;1,0>:f    r39.1<0;1,0>:f   {A@3}
(W)     add (1|M0)               r2.7<1>:f     r39.2<0;1,0>:f    r39.3<0;1,0>:f  
        add (8|M0)               r52.0<1>:f    acc0.0<1;1,0>:f   acc1.0<1;1,0>:f
(W)     add (1|M0)               r2.1<1>:f     r3.0<0;1,0>:f     r3.1<0;1,0>:f    {F@7}
(W)     add (1|M0)               r2.3<1>:f     r3.2<0;1,0>:f     r3.3<0;1,0>:f   
        mul (8|M0)               r35.0<1>:f    r63.0<1;1,0>:f    r63.0<1;1,0>:f   {Compacted,$6.dst}
        mul (8|M0)               r34.0<1>:f    r81.0<1;1,0>:f    r81.0<1;1,0>:f   {Compacted,$7.dst}
        mul (8|M0)               r10.0<1>:f    r79.0<1;1,0>:f    r79.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r21.0<1>:f    r80.0<1;1,0>:f    r80.0<1;1,0>:f   {Compacted}
(W)     add (1|M0)               r4.5<1>:f     r39.4<0;1,0>:f    r39.5<0;1,0>:f   {$12.dst}
(W)     add (1|M0)               r4.6<1>:f     r39.6<0;1,0>:f    r39.7<0;1,0>:f  
        mul (8|M0)               acc0.0<1>:f   r78.0<1;1,0>:f    r78.0<1;1,0>:f   {Compacted}
(W)     add (1|M0)               r4.2<1>:f     r3.4<0;1,0>:f     r3.5<0;1,0>:f   
(W)     add (1|M0)               r4.3<1>:f     r3.6<0;1,0>:f     r3.7<0;1,0>:f   
        mul (8|M0)               acc3.0<1>:f   r64.0<1;1,0>:f    r64.0<1;1,0>:f   {Compacted}
        add (8|M0)               r7.0<1>:f     r11.0<1;1,0>:f    r37.0<1;1,0>:f   {Compacted}
(W)     add (1|M0)               r4.4<1>:f     r2.4<0;1,0>:f     r2.7<0;1,0>:f   
        add (8|M0)               r20.0<1>:f    r40.0<1;1,0>:f    r52.0<1;1,0>:f   {Compacted}
(W)     add (1|M0)               r4.1<1>:f     r2.1<0;1,0>:f     r2.3<0;1,0>:f   
        mul (8|M0)               acc1.0<1>:f   r65.0<1;1,0>:f    r65.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   r66.0<1;1,0>:f    r66.0<1;1,0>:f   {Compacted}
        add (8|M0)               r21.0<1>:f    r21.0<1;1,0>:f    r34.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted}
(W)     add (1|M0)               r6.5<1>:f     r4.2<0;1,0>:f     r4.3<0;1,0>:f    {F@7}
        add (8|M0)               r35.0<1>:f    r35.0<1;1,0>:f    acc3.0<1;1,0>:f 
(W)     add (1|M0)               r6.6<1>:f     r7.0<0;1,0>:f     r7.1<0;1,0>:f    {F@7}
(W)     add (1|M0)               r6.7<1>:f     r7.2<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r2.1<1>:f     r4.4<0;1,0>:f     0.0:f               {F@7}
(W)     add (1|M0)               r2.3<1>:f     r4.5<0;1,0>:f     r4.6<0;1,0>:f   
(W)     add (1|M0)               r2.4<1>:f     r20.0<0;1,0>:f    r20.1<0;1,0>:f  
(W)     add (1|M0)               r2.7<1>:f     r20.2<0;1,0>:f    r20.3<0;1,0>:f  
(W)     add (1|M0)               r6.4<1>:f     r4.1<0;1,0>:f     0.0:f              
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   acc2.0<1;1,0>:f 
        mul (8|M0)               r38.0<1>:f    r85.0<1;1,0>:f    r85.0<1;1,0>:f   {Compacted,$9.dst}
        mul (8|M0)               r53.0<1>:f    r86.0<1;1,0>:f    r86.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r37.0<1>:f    r84.0<1;1,0>:f    r84.0<1;1,0>:f   {Compacted}
(W)     add (1|M0)               r8.2<1>:f     r7.4<0;1,0>:f     r7.5<0;1,0>:f   
(W)     add (1|M0)               r8.3<1>:f     r7.6<0;1,0>:f     r7.7<0;1,0>:f   
        mul (8|M0)               acc2.0<1>:f   r83.0<1;1,0>:f    r83.0<1;1,0>:f   {Compacted}
        add (8|M0)               r10.0<1>:f    acc0.0<1;1,0>:f   r21.0<1;1,0>:f   {Compacted}
(W)     add (1|M0)               r4.3<1>:f     r20.4<0;1,0>:f    r20.5<0;1,0>:f  
        mul (8|M0)               r36.0<1>:f    r68.0<1;1,0>:f    r68.0<1;1,0>:f   {Compacted,$8.dst}
(W)     add (1|M0)               r8.1<1>:f     r6.6<0;1,0>:f     r6.7<0;1,0>:f   
(W)     add (1|M0)               r4.4<1>:f     r20.6<0;1,0>:f    r20.7<0;1,0>:f  
(W)     add (1|M0)               r4.1<1>:f     r2.1<0;1,0>:f     r2.3<0;1,0>:f   
(W)     add (1|M0)               r4.2<1>:f     r2.4<0;1,0>:f     r2.7<0;1,0>:f   
(W)     add (1|M0)               r8.0<1>:f     r6.4<0;1,0>:f     r6.5<0;1,0>:f   
        add (8|M0)               r11.0<1>:f    r35.0<1;1,0>:f    acc1.0<1;1,0>:f 
        mul (8|M0)               acc1.0<1>:f   r69.0<1;1,0>:f    r69.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc0.0<1>:f   r70.0<1;1,0>:f    r70.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc3.0<1>:f   r71.0<1;1,0>:f    r71.0<1;1,0>:f   {Compacted}
        add (8|M0)               r38.0<1>:f    r38.0<1;1,0>:f    r53.0<1;1,0>:f   {Compacted}
(W)     add (1|M0)               r4.6<1>:f     r8.2<0;1,0>:f     r8.3<0;1,0>:f   
        add (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r37.0<1;1,0>:f   {Compacted}
(W)     add (1|M0)               r4.7<1>:f     r10.0<0;1,0>:f    r10.1<0;1,0>:f  
(W)     add (1|M0)               r2.3<1>:f     r4.3<0;1,0>:f     r4.4<0;1,0>:f   
(W)     add (1|M0)               r6.4<1>:f     r10.2<0;1,0>:f    r10.3<0;1,0>:f  
(W)     add (1|M0)               r2.1<1>:f     r4.1<0;1,0>:f     r4.2<0;1,0>:f   
(W)     add (1|M0)               r4.5<1>:f     r8.0<0;1,0>:f     r8.1<0;1,0>:f   
(W)     add (1|M0)               r2.4<1>:f     r11.0<0;1,0>:f    r11.1<0;1,0>:f  
(W)     add (1|M0)               r2.7<1>:f     r11.2<0;1,0>:f    r11.3<0;1,0>:f  
        add (8|M0)               acc1.0<1>:f   r36.0<1;1,0>:f    acc1.0<1;1,0>:f 
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc3.0<1;1,0>:f 
(W)     add (1|M0)               r3.2<1>:f     r10.4<0;1,0>:f    r10.5<0;1,0>:f  
(W)     add (1|M0)               r3.3<1>:f     r10.6<0;1,0>:f    r10.7<0;1,0>:f  
(W)     add (1|M0)               r3.6<1>:f     r11.4<0;1,0>:f    r11.5<0;1,0>:f  
(W)     add (1|M0)               r3.7<1>:f     r11.6<0;1,0>:f    r11.7<0;1,0>:f  
(W)     add (1|M0)               r3.1<1>:f     r4.7<0;1,0>:f     r6.4<0;1,0>:f    {F@7}
        add (8|M0)               r8.0<1>:f     acc2.0<1;1,0>:f   r38.0<1;1,0>:f   {Compacted}
(W)     add (1|M0)               r3.4<1>:f     r2.1<0;1,0>:f     r2.3<0;1,0>:f   
(W)     add (1|M0)               r3.0<1>:f     r4.5<0;1,0>:f     r4.6<0;1,0>:f   
(W)     add (1|M0)               r3.5<1>:f     r2.4<0;1,0>:f     r2.7<0;1,0>:f    {F@7}
        add (8|M0)               r20.0<1>:f    acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
(W)     add (1|M0)               r7.1<1>:f     r3.2<0;1,0>:f     r3.3<0;1,0>:f    {F@7}
(W)     add (1|M0)               r4.3<1>:f     r3.6<0;1,0>:f     r3.7<0;1,0>:f    {F@7}
(W)     add (1|M0)               r7.2<1>:f     r8.0<0;1,0>:f     r8.1<0;1,0>:f    {F@7}
(W)     add (1|M0)               r4.1<1>:f     r8.2<0;1,0>:f     r8.3<0;1,0>:f   
(W)     add (1|M0)               r7.0<1>:f     r3.0<0;1,0>:f     r3.1<0;1,0>:f    {Compacted,F@7}
(W)     add (1|M0)               r4.2<1>:f     r3.4<0;1,0>:f     r3.5<0;1,0>:f    {F@7}
(W)     add (1|M0)               r4.4<1>:f     r20.0<0;1,0>:f    r20.1<0;1,0>:f   {F@7}
(W)     add (1|M0)               r4.5<1>:f     r20.2<0;1,0>:f    r20.3<0;1,0>:f  
(W)     add (1|M0)               r2.4<1>:f     r8.4<0;1,0>:f     r8.5<0;1,0>:f   
(W)     add (1|M0)               r2.7<1>:f     r8.6<0;1,0>:f     r8.7<0;1,0>:f   
(W)     add (1|M0)               r6.6<1>:f     r20.4<0;1,0>:f    r20.5<0;1,0>:f  
(W)     add (1|M0)               r6.7<1>:f     r20.6<0;1,0>:f    r20.7<0;1,0>:f  
(W)     add (1|M0)               r2.3<1>:f     r7.2<0;1,0>:f     r4.1<0;1,0>:f    {F@7}
(W)     add (1|M0)               r2.1<1>:f     r7.0<0;1,0>:f     r7.1<0;1,0>:f    {F@7}
(W)     add (1|M0)               r6.4<1>:f     r4.2<0;1,0>:f     r4.3<0;1,0>:f    {F@7}
(W)     add (1|M0)               r6.5<1>:f     r4.4<0;1,0>:f     r4.5<0;1,0>:f    {F@7}
(W)     add (1|M0)               r3.0<1>:f     r2.4<0;1,0>:f     r2.7<0;1,0>:f    {F@7}
(W)     add (1|M0)               r3.2<1>:f     r6.6<0;1,0>:f     r6.7<0;1,0>:f    {F@6}
(W)     add (1|M0)               r9.0<1>:f     r2.1<0;1,0>:f     r2.3<0;1,0>:f    {F@5}
(W)     add (1|M0)               r3.1<1>:f     r6.4<0;1,0>:f     r6.5<0;1,0>:f    {F@4}
        mul (8|M0)               r8.0<1>:f     r23.0<1;1,0>:f    -1.442695e+00:f               {$10.dst}
        mul (8|M0)               r35.0<1>:f    r28.0<1;1,0>:f    -1.442695e+00:f               {$11.dst}
        mul (8|M0)               r34.0<1>:f    r27.0<1;1,0>:f    -1.442695e+00:f              
        mul (8|M0)               r36.0<1>:f    r29.0<1;1,0>:f    -1.442695e+00:f              
(W)     mov (1|M0)               r3.3<1>:ud    0x3C000000:ud                             
        mul (8|M0)               r20.0<1>:f    r26.0<1;1,0>:f    -1.442695e+00:f              
(W)     add (1|M0)               r10.0<1>:f    r9.0<0;1,0>:f     r3.0<0;1,0>:f    {Compacted,F@7}
(W)     add (1|M0)               r4.1<1>:f     r3.1<0;1,0>:f     r3.2<0;1,0>:f    {F@7}
        sync.nop                             null                             {Compacted,A@2}
        math.exp (8|M0)          r9.0<1>:f     r8.0<1;1,0>:f                    {$14}
        mul (8|M0)               r21.0<1>:f    r25.0<1;1,0>:f    -1.442695e+00:f              
        mul (8|M0)               r11.0<1>:f    r24.0<1;1,0>:f    -1.442695e+00:f              
        mul (8|M0)               r7.0<1>:f     r22.0<1;1,0>:f    -1.442695e+00:f              
        math.exp (8|M0)          r23.0<1>:f    r35.0<1;1,0>:f                   {$15}
(W)     mad (1|M0)               r4.2<1>:f     r4.0<0;0>:f       r3.3<0;0>:f       r10.0<0>:f       {I@1}
(W)     mad (1|M0)               r2.1<1>:f     r4.0<0;0>:f       r3.3<0;0>:f       r4.1<0>:f        {F@5}
        sync.nop                             null                             {Compacted,F@4}
        math.exp (8|M0)          r24.0<1>:f    r36.0<1;1,0>:f                   {$0}
        sync.nop                             null                             {Compacted,F@3}
        math.exp (8|M0)          r22.0<1>:f    r20.0<1;1,0>:f                   {$1}
        sync.nop                             null                             {Compacted,F@2}
        math.exp (8|M0)          r10.0<1>:f    r34.0<1;1,0>:f                   {$2}
        math.exp (8|M0)          r39.0<1>:f    r21.0<1;1,0>:f                   {$3}
        math.exp (8|M0)          r38.0<1>:f    r11.0<1;1,0>:f                   {$4}
        math.exp (8|M0)          r37.0<1>:f    r7.0<1;1,0>:f                    {$5}
        add (8|M0)               r9.0<1>:f     r9.0<1;1,0>:f     1.0:f               {Compacted,$14.dst}
(W)     math.rsqt (1|M0)         r43.5<1>:f    r4.2<0;1,0>:f                    {$6}
        add (8|M0)               r23.0<1>:f    r23.0<1;1,0>:f    1.0:f               {Compacted,$15.dst}
(W)     math.rsqt (1|M0)         r43.4<1>:f    r2.1<0;1,0>:f                    {@3,$7}
        add (8|M0)               r24.0<1>:f    r24.0<1;1,0>:f    1.0:f               {Compacted,$0.dst}
        add (8|M0)               r22.0<1>:f    r22.0<1;1,0>:f    1.0:f               {Compacted,$1.dst}
        add (8|M0)               r10.0<1>:f    r10.0<1;1,0>:f    1.0:f               {Compacted,$2.dst}
        math.inv (8|M0)          r20.0<1>:f    r9.0<1;1,0>:f                    {@5,$8}
        add (8|M0)               r39.0<1>:f    r39.0<1;1,0>:f    1.0:f               {Compacted,$3.dst}
        add (8|M0)               r38.0<1>:f    r38.0<1;1,0>:f    1.0:f               {Compacted,$4.dst}
        add (8|M0)               r37.0<1>:f    r37.0<1;1,0>:f    1.0:f               {Compacted,$5.dst}
        sync.nop                             null                             {Compacted,$7.dst}
        mul (8|M0)               r7.0<1>:f     r12.0<1;1,0>:f    r43.5<0;1,0>:f   {Compacted,$6.dst}
        mul (8|M0)               r3.0<1>:f     r13.0<1;1,0>:f    r43.5<0;1,0>:f   {Compacted}
        mul (8|M0)               r4.0<1>:f     r14.0<1;1,0>:f    r43.5<0;1,0>:f   {Compacted}
        mul (8|M0)               r8.0<1>:f     r15.0<1;1,0>:f    r43.5<0;1,0>:f   {Compacted}
        mul (8|M0)               acc0.0<1>:f   r16.0<1;1,0>:f    r43.4<0;1,0>:f   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r17.0<1;1,0>:f    r43.4<0;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   r18.0<1;1,0>:f    r43.4<0;1,0>:f   {Compacted}
        math.inv (8|M0)          r9.0<1>:f     r10.0<1;1,0>:f                   {@7,$9}
        mul (8|M0)               acc3.0<1>:f   r19.0<1;1,0>:f    r43.4<0;1,0>:f   {Compacted}
        sync.nop                             null                             {Compacted,F@7}
        math.inv (8|M0)          r13.0<1>:f    r22.0<1;1,0>:f                   {$10}
        sync.nop                             null                             {Compacted,F@6}
        math.inv (8|M0)          r14.0<1>:f    r23.0<1;1,0>:f                   {$11}
        sync.nop                             null                             {Compacted,F@5}
        math.inv (8|M0)          r15.0<1>:f    r24.0<1;1,0>:f                   {$12}
        math.inv (8|M0)          r25.0<1>:f    r39.0<1;1,0>:f                   {$14}
        mul (8|M0)               r26.0<1>:f    acc0.0<1;1,0>:f   r30.0<1;1,0>:f   {Compacted,$13.dst}
        math.inv (8|M0)          r21.0<1>:f    r38.0<1;1,0>:f                   {$15}
        mul (8|M0)               r27.0<1>:f    acc1.0<1;1,0>:f   r31.0<1;1,0>:f   {Compacted}
        math.inv (8|M0)          r11.0<1>:f    r37.0<1;1,0>:f                   {$0}
        mul (8|M0)               r28.0<1>:f    acc2.0<1;1,0>:f   r32.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r12.0<1>:f    acc3.0<1;1,0>:f   r33.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r7.0<1>:f     r7.0<1;1,0>:f     r30.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     r31.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r4.0<1>:f     r4.0<1;1,0>:f     r32.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r8.0<1>:f     r8.0<1;1,0>:f     r33.0<1;1,0>:f   {Compacted}
        sync.nop                             null                             {Compacted,$10.dst}
        sync.nop                             null                             {Compacted,$9.src}
        mul (8|M0)               r10.0<1>:f    r26.0<1;1,0>:f    r13.0<1;1,0>:f   {Compacted,F@7}
        sync.nop                             null                             {Compacted,$9.dst}
        mul (8|M0)               r16.0<1>:f    r27.0<1;1,0>:f    r9.0<1;1,0>:f    {Compacted,F@7}
        sync.nop                             null                             {Compacted,$11.dst}
        mul (8|M0)               r17.0<1>:f    r28.0<1;1,0>:f    r14.0<1;1,0>:f   {Compacted,F@7}
        sync.nop                             null                             {Compacted,$12.dst}
        mul (8|M0)               r18.0<1>:f    r12.0<1;1,0>:f    r15.0<1;1,0>:f   {Compacted,F@7}
        sync.nop                             null                             {Compacted,$0.dst}
        mul (8|M0)               acc2.0<1>:f   r7.0<1;1,0>:f     r11.0<1;1,0>:f   {Compacted,F@7}
        sync.nop                             null                             {Compacted,$8.dst}
        mul (8|M0)               acc3.0<1>:f   r3.0<1;1,0>:f     r20.0<1;1,0>:f   {Compacted,F@7}
        sync.nop                             null                             {Compacted,$15.dst}
        mul (8|M0)               acc0.0<1>:f   r4.0<1;1,0>:f     r21.0<1;1,0>:f   {Compacted,F@7}
        sync.nop                             null                             {Compacted,$14.dst}
        mul (8|M0)               acc1.0<1>:f   r8.0<1;1,0>:f     r25.0<1;1,0>:f   {Compacted,F@7}
        sel (8|M0)    (ge)f0.0   r11.0<1>:f    (abs)r10.0<1;1,0>:f  (abs)r16.0<1;1,0>:f {Compacted,F@7}
        sel (8|M0)    (ge)f0.0   r20.0<1>:f    (abs)r17.0<1;1,0>:f  (abs)r18.0<1;1,0>:f {Compacted,F@6}
(f1.0)  sel (8|M0)               r19.0<1>:f    acc2.0<1;1,0>:f   0.0:f              
(f1.0)  sel (8|M0)               r22.0<1>:f    acc3.0<1;1,0>:f   0.0:f              
(W)     mov (8|M0)               r21.0<1>:ud   0xFF800000:ud                              {F@6}
(f1.0)  sel (8|M0)               acc2.0<1>:f   acc0.0<1;1,0>:f   0.0:f              
(f1.0)  sel (8|M0)               acc3.0<1>:f   acc1.0<1;1,0>:f   0.0:f              
        sel (8|M0)    (ge)f0.0   r21.0<1>:f    r11.0<1;1,0>:f    r20.0<1;1,0>:f   {Compacted,A@1}
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   (abs)r19.0<1;1,0>:f  (abs)r22.0<1;1,0>:f {Compacted,F@4}
        sel (8|M0)    (ge)f0.0   acc1.0<1>:f   (abs)acc2.0<1;1,0>:f  (abs)acc3.0<1;1,0>:f
(W)     mov (4|M0)               r7.0<1>:ud    r21.4<1;1,0>:ud                  {F@3}
(W)     mov (8|M0)               r9.0<1>:ud    0xFF800000:ud                             
        sel (8|M0)    (ge)f0.0   r9.0<1>:f     acc0.0<1;1,0>:f   acc1.0<1;1,0>:f  {I@1}
(W)     sel (4|M0)    (ge)f0.0   r4.0<1>:f     r21.0<1;1,0>:f    r7.0<1;1,0>:f   
(W)     mov (4|M0)               r3.0<1>:ud    r9.4<1;1,0>:ud                   {F@2}
(W)     mov (2|M0)               r2.0<1>:ud    r4.2<1;1,0>:ud                   {F@1}
(W)     sel (4|M0)    (ge)f0.0   r8.0<1>:f     r9.0<1;1,0>:f     r3.0<1;1,0>:f    {I@2}
(W)     sel (2|M0)    (ge)f0.0   r14.0<1>:f    r4.0<1;1,0>:f     r2.0<1;1,0>:f    {I@1}
(W)     mov (2|M0)               r12.0<1>:ud   r8.2<1;1,0>:ud                   {F@2}
(W)     sel (1|M0)    (ge)f0.0   r87.1<1>:f    r14.0<0;1,0>:f    r14.1<0;1,0>:f   {F@1}
(W)     sel (2|M0)    (ge)f0.0   r15.0<1>:f    r8.0<1;1,0>:f     r12.0<1;1,0>:f   {I@1}
(W)     math.inv (1|M0)          r6.4<1>:f     r87.1<0;1,0>:f                   {@2,$1}
(W)     cmp (1|M0)    (gt)f1.1   null<1>:f     r87.1<0;1,0>:f    0.0:f              
(W)     sel (1|M0)    (ge)f0.0   r87.2<1>:f    r15.0<0;1,0>:f    r15.1<0;1,0>:f   {F@2}
(W)     mul (1|M0)               r7.0<1>:f     r6.4<0;1,0>:f     32767.0:f               {$1.dst}
(W)     math.inv (1|M0)          r6.5<1>:f     r87.2<0;1,0>:f                   {@2,$2}
(W)     cmp (1|M0)    (gt)f0.1   null<1>:f     r87.2<0;1,0>:f    0.0:f              
(W&f1.1) sel (1|M0)              r3.1<1>:f     r7.0<0;1,0>:f     0.0:f               {F@2}
(W)     mul (1|M0)               r3.0<1>:f     r6.5<0;1,0>:f     32767.0:f               {$2.dst}
        mul (8|M0)               acc0.0<1>:f   r17.0<1;1,0>:f    r3.1<0;1,0>:f    {Compacted,F@2}
        mul (8|M0)               acc1.0<1>:f   r18.0<1;1,0>:f    r3.1<0;1,0>:f    {Compacted}
(W&f0.1) sel (1|M0)              r9.0<1>:f     r3.0<0;1,0>:f     0.0:f               {F@3}
        rnde (8|M0)              r15.0<1>:f    acc0.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r20.0<1>:f    acc1.0<1;1,0>:f                  {Compacted}
        mul (8|M0)               acc0.0<1>:f   r10.0<1;1,0>:f    r3.1<0;1,0>:f    {Compacted}
        mul (8|M0)               acc1.0<1>:f   r16.0<1;1,0>:f    r3.1<0;1,0>:f    {Compacted}
        mul (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r9.0<0;1,0>:f    {Compacted,F@5}
        mul (8|M0)               acc3.0<1>:f   acc3.0<1;1,0>:f   r9.0<0;1,0>:f    {Compacted}
        mov (8|M0)               r23.0<1>:d    r15.0<1;1,0>:f                   {Compacted,F@6}
        mov (8|M0)               r24.0<1>:d    r20.0<1;1,0>:f                   {Compacted,F@5}
        rnde (8|M0)              r17.0<1>:f    acc0.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r18.0<1>:f    acc1.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r26.0<1>:f    acc3.0<1;1,0>:f                  {Compacted}
        shr (8|M0)               r13.0<1>:ud   r24.0<1;1,0>:ud   8:w               {I@1}
        shr (8|M0)               r12.0<1>:ud   r23.0<1;1,0>:ud   8:w              
        rnde (8|M0)              r7.0<1>:f     acc2.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r20.0<4>:b    r13.0<1;1,0>:d                   {I@2}
        mov (8|M0)               r11.0<1>:d    r18.0<1;1,0>:f                   {Compacted,F@3}
        add (8|M0)               r13.0<1>:d    r5.0<1;1,0>:d     256:w               {Compacted}
        mov (8|M0)               r18.0<4>:b    r12.0<1;1,0>:d                   {I@4}
        add (8|M0)               r12.0<1>:d    r5.0<1;1,0>:d     128:w               {Compacted}
        add (8|M0)               r5.0<1>:d     r5.0<1;1,0>:d     384:w               {Compacted}
        send.ugm (8|M0)          r49      r13     null:0  a0.0        0x22403500           {ExBSO,A@4,$3} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r44      r12     null:0  a0.0        0x22403500           {ExBSO,A@2,$4} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r53      r5      null:0  a0.0        0x22403500           {ExBSO,A@1,$5} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        mul (8|M0)               acc0.0<1>:f   r19.0<1;1,0>:f    r9.0<0;1,0>:f    {Compacted}
        mul (8|M0)               acc1.0<1>:f   r22.0<1;1,0>:f    r9.0<0;1,0>:f    {Compacted}
(W)     mov (1|M0)               r2.0<1>:w     2:w                              
        mov (8|M0)               r8.0<1>:d     r26.0<1;1,0>:f                   {Compacted,F@4}
        mov (8|M0)               r4.0<1>:d     r7.0<1;1,0>:f                    {Compacted,F@3}
        rnde (8|M0)              r10.0<1>:f    acc0.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r3.0<1>:f     acc1.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r9.0<1>:d     r17.0<1;1,0>:f                   {Compacted,F@3}
(W&f1.0) sel (1|M0)              r6.20<2>:b    r2.0<0;1,0>:w     1:w               {I@4}
        shr (8|M0)               r19.0<1>:ud   r8.0<1;1,0>:ud    8:w               {I@4}
        shr (8|M0)               r16.0<1>:ud   r4.0<1;1,0>:ud    8:w               {I@4}
        mov (8|M0)               r14.0<1>:d    r10.0<1;1,0>:f                   {Compacted,F@2}
        mov (8|M0)               r15.0<1>:d    r3.0<1;1,0>:f                    {Compacted,F@1}
(W)     shl (1|M0)               r6.4<1>:d     r2.2<0;1,0>:d     2:w              
(W)     shl (1|M0)               r6.6<1>:d     r43.0<0;1,0>:d    4:w               {Compacted}
        mov (8|M0)               r28.0<4>:b    r8.0<1;1,0>:d                   
        mov (8|M0)               r21.0<4>:b    r23.0<1;1,0>:d                  
        mov (8|M0)               r27.0<4>:b    r4.0<1;1,0>:d                   
        shr (8|M0)               r17.0<1>:ud   r11.0<1;1,0>:ud   8:w              
        shr (8|M0)               r7.0<1>:ud    r9.0<1;1,0>:ud    8:w              
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r6.20<0;1,0>:ub   r48.0<1;1,0>:ud 
        mov (8|M0)               r26.0<4>:b    r19.0<1;1,0>:d                  
        mov (8|M0)               r10.0<4>:b    r24.0<1;1,0>:d                  
        mov (8|M0)               r25.0<4>:b    r16.0<1;1,0>:d                  
        shr (8|M0)               r3.0<1>:ud    r14.0<1;1,0>:ud   8:w              
        shr (8|M0)               r22.0<1>:ud   r15.0<1;1,0>:ud   8:w              
(W)     shr (1|M0)               r2.0<1>:ud    r43.1<0;1,0>:ud   3:w              
(W)     mul (1|M0)               acc0.0<1>:d   r43.3<0;1,0>:d    r6.8<0;1,0>:uw  
(W)     and (1|M0)               r2.1<1>:d     r6.6<0;1,0>:d     48:w              
        mov (8|M0)               r4.0<4>:b     r9.0<1;1,0>:d                   
        mov (8|M0)               r16.0<4>:b    r7.0<1;1,0>:d                    {I@7}
        mov (8|M0)               r8.0<4>:b     r3.0<1;1,0>:d                    {I@7}
(W)     mach (1|M0)              r23.0<1>:d    r43.3<0;1,0>:d    r6.4<0;1,0>:d   
        mov (8|M0)               r4.1<4>:b     r11.0<1;1,0>:d                  
        mov (8|M0)               r16.1<4>:b    r17.0<1;1,0>:d                  
        mov (8|M0)               r7.0<4>:b     r14.0<1;1,0>:d                  
        mov (8|M0)               r8.1<4>:b     r22.0<1;1,0>:d                   {I@7}
        mov (8|M0)               r4.2<4>:b     r21.0<4;1,0>:b                  
        mov (8|M0)               r16.2<4>:b    r18.0<4;1,0>:b                  
        mov (8|M0)               r7.1<4>:b     r15.0<1;1,0>:d                  
        mov (8|M0)               r8.2<4>:b     r25.0<4;1,0>:b                  
        mov (8|M0)               r4.3<4>:b     r10.0<4;1,0>:b                  
        mov (8|M0)               r16.3<4>:b    r20.0<4;1,0>:b                  
        mov (8|M0)               r7.2<4>:b     r27.0<4;1,0>:b                  
        mov (8|M0)               r8.3<4>:b     r26.0<4;1,0>:b                  
        mov (8|M0)               r7.3<4>:b     r28.0<4;1,0>:b                  
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r6.8<0;1,0>:uw   {Compacted}
        cmp (8|M0)    (eq)f0.1   null<1>:w     r6.0<1;1,0>:w     0:w              
(W)     add (1|M0)               r43.7<1>:d    r23.0<0;1,0>:d    r2.1<0;1,0>:d   
        mov (8|M0)               r90.0<1>:d    r4.0<1;1,0>:d                    {I@7}
        mov (8|M0)               r88.0<1>:d    r16.0<1;1,0>:d                   {I@7}
        mov (8|M0)               r89.0<1>:d    r8.0<1;1,0>:d                    {I@7}
(W)     mach (1|M0)              r87.0<1>:d    r2.0<0;1,0>:d     r6.4<0;1,0>:d    {Compacted}
        mov (8|M0)               r91.0<1>:d    r7.0<1;1,0>:d                    {I@7}
(~f0.0) goto (8|M0)                          L5008                  L5008                
L4880:
(W)     mul (1|M0)               acc0.0<1>:d   r43.6<0;1,0>:d    r43.6<0;1,0>:uw 
(W)     mach (1|M0)              r2.0<1>:d     r43.6<0;1,0>:d    r43.3<0;1,0>:d  
(f0.1)  sel (8|M0)               acc0.0<1>:f   r87.1<0;1,0>:f    r87.2<0;1,0>:f   {A@1}
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        add3 (8|M0)              acc2.0<1>:d   r2.0<0;0>:d       r43.1<0;0>:d      r48.0<1>:d      
        mul (8|M0)               r3.0<1>:f     acc0.0<1;1,0>:f   3.051851e-05:f              
        shl (8|M0)               r4.0<1>:d     acc2.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r4      r3:1    a0.0        0x22000504           {ExBSO,A@1,$6} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L5008:
        join (8|M0)                          L11968                                
L5024:
(W)     add (1|M0)               r2.0<1>:d     r87.0<0;1,0>:d    r43.6<0;1,0>:d   {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$6.src}
(W)     shl (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     7:w               {Compacted,I@2}
(W)     add (1|M0)               r87.5<1>:d    r43.6<0;1,0>:d    1:w              
(W)     add (1|M0)               r4.0<1>:d     r3.0<0;1,0>:d     r43.7<0;1,0>:d   {Compacted,I@2}
        sync.nop                             null                             {Compacted,$5.src}
(W)     shl (1|M0)               r5.0<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     mov (1|M0)               r6.0<1>:f     r5.0<0;1,0>:f                    {Compacted,I@1}
(W)     add (1|M0)               r7.0<1>:d     r5.0<0;1,0>:d     256:w               {Compacted}
        sync.nop                             null                             {Compacted,F@1}
(W)     send.ugm (1|M0)          null     r6      r88:2   a0.0        0x2200C704           {ExBSO,$7} // wr:1+2, rd:0; store.ugm.d64x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r7      r90:2   a0.0        0x2200C704           {ExBSO,A@1,$8} // wr:1+2, rd:0; store.ugm.d64x8t.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.5<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r8       r72     null:0  a0.0        0x22403500           {ExBSO,$9} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r12      r57     null:0  a0.0        0x22403500           {ExBSO,$10} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        mul (8|M0)               r16.0<1>:f    r8.0<1;1,0>:f     -1.442695e+00:f               {$9.dst}
        mul (8|M0)               r17.0<1>:f    r9.0<1;1,0>:f     -1.442695e+00:f              
        mul (8|M0)               r18.0<1>:f    r12.0<1;1,0>:f    -1.442695e+00:f               {$10.dst}
        mul (8|M0)               r5.0<1>:f     r13.0<1;1,0>:f    -1.442695e+00:f              
        mul (8|M0)               r19.0<1>:f    r14.0<1;1,0>:f    -1.442695e+00:f              
        mul (8|M0)               r20.0<1>:f    r15.0<1;1,0>:f    -1.442695e+00:f              
        sync.nop                             null                             {Compacted,$7.src}
        math.exp (8|M0)          r6.0<1>:f     r16.0<1;1,0>:f                   {@6,$11}
        mul (8|M0)               r3.0<1>:f     r10.0<1;1,0>:f    -1.442695e+00:f              
        sync.nop                             null                             {Compacted,$8.src}
        math.exp (8|M0)          r7.0<1>:f     r17.0<1;1,0>:f                   {@6,$12}
        mul (8|M0)               r4.0<1>:f     r11.0<1;1,0>:f    -1.442695e+00:f              
        math.exp (8|M0)          r23.0<1>:f    r18.0<1;1,0>:f                   {@6,$13}
        math.exp (8|M0)          r24.0<1>:f    r5.0<1;1,0>:f                    {@5,$14}
        math.exp (8|M0)          r25.0<1>:f    r19.0<1;1,0>:f                   {@4,$15}
        math.exp (8|M0)          r8.0<1>:f     r20.0<1;1,0>:f                   {@3,$0}
        add (8|M0)               r6.0<1>:f     r6.0<1;1,0>:f     1.0:f               {Compacted,$11.dst}
        math.exp (8|M0)          r21.0<1>:f    r3.0<1;1,0>:f                    {@3,$1}
        add (8|M0)               r7.0<1>:f     r7.0<1;1,0>:f     1.0:f               {Compacted,$12.dst}
        math.exp (8|M0)          r22.0<1>:f    r4.0<1;1,0>:f                    {@3,$2}
        add (8|M0)               r23.0<1>:f    r23.0<1;1,0>:f    1.0:f               {Compacted,$13.dst}
        add (8|M0)               r24.0<1>:f    r24.0<1;1,0>:f    1.0:f               {Compacted,$14.dst}
        add (8|M0)               r25.0<1>:f    r25.0<1;1,0>:f    1.0:f               {Compacted,$15.dst}
        add (8|M0)               r8.0<1>:f     r8.0<1;1,0>:f     1.0:f               {Compacted,$0.dst}
        math.inv (8|M0)          r5.0<1>:f     r6.0<1;1,0>:f                    {@6,$3}
        mul (8|M0)               r14.0<1>:f    r58.0<1;1,0>:f    r43.4<0;1,0>:f   {Compacted}
        math.inv (8|M0)          r11.0<1>:f    r7.0<1;1,0>:f                    {@6,$4}
        mul (8|M0)               r15.0<1>:f    r59.0<1;1,0>:f    r43.4<0;1,0>:f   {Compacted}
        mul (8|M0)               r16.0<1>:f    r60.0<1;1,0>:f    r43.4<0;1,0>:f   {Compacted}
        mul (8|M0)               r17.0<1>:f    r61.0<1;1,0>:f    r43.4<0;1,0>:f   {Compacted}
        add (8|M0)               r21.0<1>:f    r21.0<1;1,0>:f    1.0:f               {Compacted,$1.dst}
        add (8|M0)               r22.0<1>:f    r22.0<1;1,0>:f    1.0:f               {Compacted,$2.dst}
        math.inv (8|M0)          r18.0<1>:f    r25.0<1;1,0>:f                   {@7,$5}
        math.inv (8|M0)          r19.0<1>:f    r8.0<1;1,0>:f                    {@7,$6}
        mul (8|M0)               r9.0<1>:f     r73.0<1;1,0>:f    r43.5<0;1,0>:f   {Compacted}
        math.inv (8|M0)          r6.0<1>:f     r23.0<1;1,0>:f                   {$9}
(W)     mov (1|M0)               r116.0<1>:f   r43.5<0;1,0>:f
        mul (8|M0)               r10.0<1>:f    r74.0<1;1,0>:f    r116.0<0;1,0>:f  {Compacted,F@1}
        math.inv (8|M0)          r7.0<1>:f     r24.0<1;1,0>:f                   {$10}
        mul (8|M0)               r3.0<1>:f     r75.0<1;1,0>:f    r116.0<0;1,0>:f  {Compacted}
        mul (8|M0)               r4.0<1>:f     r76.0<1;1,0>:f    r43.5<0;1,0>:f   {Compacted}
        sync.nop                             null                             {Compacted,$4.dst}
        mul (8|M0)               r14.0<1>:f    r14.0<1;1,0>:f    r44.0<1;1,0>:f   {Compacted,F@7}
        mul (8|M0)               r15.0<1>:f    r15.0<1;1,0>:f    r45.0<1;1,0>:f   {Compacted,F@7}
        mul (8|M0)               r16.0<1>:f    r16.0<1;1,0>:f    r46.0<1;1,0>:f   {Compacted,F@7}
        mul (8|M0)               r17.0<1>:f    r17.0<1;1,0>:f    r47.0<1;1,0>:f   {Compacted,F@7}
        math.inv (8|M0)          r12.0<1>:f    r21.0<1;1,0>:f                   {@7,$7}
        mul (8|M0)               r9.0<1>:f     r9.0<1;1,0>:f     r44.0<1;1,0>:f   {Compacted,F@7}
        math.inv (8|M0)          r13.0<1>:f    r22.0<1;1,0>:f                   {$8}
        mul (8|M0)               r118.0<1>:f   r10.0<1;1,0>:f    r45.0<1;1,0>:f   {Compacted,F@7}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     r46.0<1;1,0>:f   {Compacted,F@7}
        mul (8|M0)               r4.0<1>:f     r4.0<1;1,0>:f     r47.0<1;1,0>:f   {Compacted,F@7}
        sync.nop                             null                             {Compacted,$9.dst}
        mul (8|M0)               r20.0<1>:f    r14.0<1;1,0>:f    r6.0<1;1,0>:f    {Compacted,F@7}
        sync.nop                             null                             {Compacted,$6.dst}
        mul (8|M0)               r8.0<1>:f     r17.0<1;1,0>:f    r19.0<1;1,0>:f   {Compacted,F@6}
        sync.nop                             null                             {Compacted,$7.src}
        mul (8|M0)               r120.0<1>:f   r15.0<1;1,0>:f    r7.0<1;1,0>:f    {Compacted,$10.dst}
        sync.nop                             null                             {Compacted,$8.src}
        mul (8|M0)               r22.0<1>:f    r16.0<1;1,0>:f    r18.0<1;1,0>:f   {Compacted,$5.dst}
        sync.nop                             null                             {Compacted,$3.dst}
        mul (8|M0)               acc1.0<1>:f   r9.0<1;1,0>:f     r5.0<1;1,0>:f    {Compacted,F@7}
        mul (8|M0)               acc0.0<1>:f   r118.0<1;1,0>:f   r11.0<1;1,0>:f   {Compacted,F@7}
        sync.nop                             null                             {Compacted,$7.dst}
        mul (8|M0)               acc3.0<1>:f   r3.0<1;1,0>:f     r12.0<1;1,0>:f   {Compacted,F@7}
        sync.nop                             null                             {Compacted,$8.dst}
        mul (8|M0)               acc2.0<1>:f   r4.0<1;1,0>:f     r13.0<1;1,0>:f   {Compacted,F@7}
        sel (8|M0)    (ge)f0.0   r5.0<1>:f     (abs)r20.0<1;1,0>:f  (abs)r120.0<1;1,0>:f {Compacted,F@6}
        sel (8|M0)    (ge)f0.0   r11.0<1>:f    (abs)r22.0<1;1,0>:f  (abs)r8.0<1;1,0>:f {Compacted,F@6}
(f1.0)  sel (8|M0)               r23.0<1>:f    acc1.0<1;1,0>:f   0.0:f              
(f1.0)  sel (8|M0)               r24.0<1>:f    acc0.0<1;1,0>:f   0.0:f              
(W)     mov (8|M0)               r12.0<1>:f    -inf:f                               {Compacted}
(f1.0)  sel (8|M0)               acc3.0<1>:f   acc3.0<1;1,0>:f   0.0:f              
(f1.0)  sel (8|M0)               acc1.0<1>:f   acc2.0<1;1,0>:f   0.0:f              
        sel (8|M0)    (ge)f0.0   r12.0<1>:f    r5.0<1;1,0>:f     r11.0<1;1,0>:f   {Compacted,F@6}
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   (abs)r23.0<1;1,0>:f  (abs)r24.0<1;1,0>:f {Compacted,F@5}
        sel (8|M0)    (ge)f0.0   acc2.0<1>:f   (abs)acc3.0<1;1,0>:f  (abs)acc1.0<1;1,0>:f
(W)     mov (4|M0)               r2.0<1>:ud    r12.4<1;1,0>:ud                  {F@3}
(W)     mov (8|M0)               r7.0<1>:f     -inf:f                               {Compacted}
        sel (8|M0)    (ge)f0.0   r7.0<1>:f     acc0.0<1;1,0>:f   acc2.0<1;1,0>:f 
(W)     sel (4|M0)    (ge)f0.0   r3.0<1>:f     r12.0<1;1,0>:f    r2.0<1;1,0>:f    {I@1}
(W)     mov (4|M0)               r9.0<1>:ud    r7.4<1;1,0>:ud                   {F@2}
(W)     mov (2|M0)               r10.0<1>:ud   r3.2<1;1,0>:ud                   {F@1}
(W)     sel (4|M0)    (ge)f0.0   r4.0<1>:f     r7.0<1;1,0>:f     r9.0<1;1,0>:f    {I@2}
(W)     sel (2|M0)    (ge)f0.0   r15.0<1>:f    r3.0<1;1,0>:f     r10.0<1;1,0>:f   {I@1}
(W)     mov (2|M0)               r14.0<1>:ud   r4.2<1;1,0>:ud                   {F@2}
(W)     sel (1|M0)    (ge)f0.0   r87.3<1>:f    r15.0<0;1,0>:f    r15.1<0;1,0>:f   {F@1}
(W)     sel (2|M0)    (ge)f0.0   r16.0<1>:f    r4.0<1;1,0>:f     r14.0<1;1,0>:f   {I@1}
(W)     cmp (1|M0)    (gt)f1.1   null<1>:f     r87.3<0;1,0>:f    0.0:f               {F@2}
(W)     sel (1|M0)    (ge)f0.0   r87.4<1>:f    r16.0<0;1,0>:f    r16.1<0;1,0>:f   {F@2}
(W)     math.inv (1|M0)          r5.0<1>:f     r87.3<0;1,0>:f                   {$11}
(W)     mov (1|M0)               r5.4<1>:uw    f1.1<0;1,0>:uw                  
(W)     cmp (1|M0)    (gt)f1.1   null<1>:f     r87.4<0;1,0>:f    0.0:f               {A@1}
(W)     math.inv (1|M0)          r5.1<1>:f     r87.4<0;1,0>:f                   {$12}
(W)     mov (1|M0)               r2.0<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
        sync.allwr                           ($11,$12)                
(W)     mov (1|M0)               f1.1<1>:uw    r5.4<0;1,0>:uw                   {F@1}
(W)     mul (1|M0)               r2.1<1>:f     r5.0<0;1,0>:f     32767.0:f              
(W)     mul (1|M0)               r2.2<1>:f     r5.1<0;1,0>:f     32767.0:f              
(W&f1.1) sel (1|M0)              r3.0<1>:f     r2.1<0;1,0>:f     0.0:f               {F@2}
(W)     mov (1|M0)               f1.1<1>:uw    r2.0<0;1,0>:uw                   {A@1}
        mul (8|M0)               acc0.0<1>:f   r22.0<1;1,0>:f    r3.0<0;1,0>:f    {Compacted}
        mul (8|M0)               acc2.0<1>:f   r8.0<1;1,0>:f     r3.0<0;1,0>:f    {Compacted}
        mul (8|M0)               r10.0<1>:f    r20.0<1;1,0>:f    r3.0<0;1,0>:f    {Compacted}
(W&f1.1) sel (1|M0)              r3.1<1>:f     r2.2<0;1,0>:f     0.0:f              
        mul (8|M0)               r11.0<1>:f    r120.0<1;1,0>:f   r3.0<0;1,0>:f    {Compacted}
        mul (8|M0)               acc3.0<1>:f   acc3.0<1;1,0>:f   r3.1<0;1,0>:f    {Compacted,F@2}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r3.1<0;1,0>:f    {Compacted}
        rnde (8|M0)              r12.0<1>:f    acc0.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r13.0<1>:f    acc2.0<1;1,0>:f                  {Compacted}
        mul (8|M0)               acc0.0<1>:f   r23.0<1;1,0>:f    r3.1<0;1,0>:f    {Compacted}
        mul (8|M0)               acc2.0<1>:f   r24.0<1;1,0>:f    r3.1<0;1,0>:f    {Compacted}
        rnde (8|M0)              r15.0<1>:f    acc3.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r16.0<1>:f    acc1.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r17.0<1>:f    r10.0<1;1,0>:f                   {Compacted}
        rnde (8|M0)              r8.0<1>:f     r11.0<1;1,0>:f                   {Compacted,F@7}
        mov (8|M0)               r18.0<1>:d    r12.0<1;1,0>:f                   {Compacted,F@7}
        mov (8|M0)               r19.0<1>:d    r13.0<1;1,0>:f                   {Compacted,F@7}
        rnde (8|M0)              r20.0<1>:f    acc0.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r21.0<1>:f    acc2.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r4.0<1>:d     r15.0<1;1,0>:f                   {Compacted,F@6}
        mov (8|M0)               r6.0<1>:d     r16.0<1;1,0>:f                   {Compacted,F@5}
        mov (8|M0)               r22.0<1>:d    r17.0<1;1,0>:f                   {Compacted,F@4}
        mov (8|M0)               r3.0<1>:d     r8.0<1;1,0>:f                    {Compacted,F@3}
        shr (8|M0)               r7.0<1>:ud    r18.0<1;1,0>:ud   8:w               {I@6}
        shr (8|M0)               r9.0<1>:ud    r19.0<1;1,0>:ud   8:w               {I@6}
        mov (8|M0)               r10.0<1>:d    r20.0<1;1,0>:f                   {Compacted,F@2}
        mov (8|M0)               r11.0<1>:d    r21.0<1;1,0>:f                   {Compacted,F@1}
        shr (8|M0)               r12.0<1>:ud   r4.0<1;1,0>:ud    8:w               {I@7}
        shr (8|M0)               r13.0<1>:ud   r6.0<1;1,0>:ud    8:w               {I@7}
        mov (8|M0)               r25.0<4>:b    r4.0<1;1,0>:d                   
        mov (8|M0)               r17.0<4>:b    r18.0<1;1,0>:d                  
        mov (8|M0)               r26.0<4>:b    r6.0<1;1,0>:d                   
        shr (8|M0)               r5.0<1>:ud    r22.0<1;1,0>:ud   8:w               {I@7}
        mov (8|M0)               r8.0<4>:b     r19.0<1;1,0>:d                  
        shr (8|M0)               r14.0<1>:ud   r3.0<1;1,0>:ud    8:w              
        mov (8|M0)               r15.0<4>:b    r7.0<1;1,0>:d                   
        mov (8|M0)               r16.0<4>:b    r9.0<1;1,0>:d                   
        shr (8|M0)               r23.0<1>:ud   r10.0<1;1,0>:ud   8:w              
        shr (8|M0)               r24.0<1>:ud   r11.0<1;1,0>:ud   8:w              
        mov (8|M0)               r20.0<4>:b    r12.0<1;1,0>:d                  
        mov (8|M0)               r21.0<4>:b    r13.0<1;1,0>:d                  
        mov (8|M0)               r4.0<4>:b     r10.0<1;1,0>:d                  
        mov (8|M0)               r27.0<4>:b    r5.0<1;1,0>:d                    {I@7}
        mov (8|M0)               r7.0<4>:b     r22.0<1;1,0>:d                  
        mov (8|M0)               r9.0<4>:b     r23.0<1;1,0>:d                   {I@7}
        mov (8|M0)               r4.1<4>:b     r11.0<1;1,0>:d                  
        mov (8|M0)               r27.1<4>:b    r14.0<1;1,0>:d                  
        mov (8|M0)               r7.1<4>:b     r3.0<1;1,0>:d                   
        mov (8|M0)               r9.1<4>:b     r24.0<1;1,0>:d                   {I@7}
        mov (8|M0)               r4.2<4>:b     r25.0<4;1,0>:b                  
        mov (8|M0)               r27.2<4>:b    r15.0<4;1,0>:b                  
        mov (8|M0)               r7.2<4>:b     r17.0<4;1,0>:b                  
        mov (8|M0)               r9.2<4>:b     r20.0<4;1,0>:b                  
        mov (8|M0)               r4.3<4>:b     r26.0<4;1,0>:b                  
        mov (8|M0)               r27.3<4>:b    r16.0<4;1,0>:b                  
        mov (8|M0)               r7.3<4>:b     r8.0<4;1,0>:b                   
        mov (8|M0)               r9.3<4>:b     r21.0<4;1,0>:b                  
        mov (8|M0)               r95.0<1>:f    r4.0<1;1,0>:f                    {Compacted,A@4}
        mov (8|M0)               r92.0<1>:f    r27.0<1;1,0>:f                   {Compacted,I@3}
        mov (8|M0)               r94.0<1>:f    r7.0<1;1,0>:f                    {Compacted,I@2}
        mov (8|M0)               r93.0<1>:f    r9.0<1;1,0>:f                    {Compacted,I@1}
(~f0.0) goto (8|M0)                          L7312                  L7312                
L7184:
(W)     mul (1|M0)               acc0.0<1>:d   r87.5<0;1,0>:d    r43.6<0;1,0>:uw 
(W)     mach (1|M0)              r2.0<1>:d     r87.5<0;1,0>:d    r43.3<0;1,0>:d  
(f0.1)  sel (8|M0)               acc0.0<1>:f   r87.3<0;1,0>:f    r87.4<0;1,0>:f   {A@1}
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        add3 (8|M0)              acc2.0<1>:d   r2.0<0;0>:d       r43.1<0;0>:d      r48.0<1>:d      
        mul (8|M0)               r3.0<1>:f     acc0.0<1;1,0>:f   3.051851e-05:f              
        shl (8|M0)               r4.0<1>:d     acc2.0<1;1,0>:d   2:w               {F@6}
        send.ugm (8|M0)          null     r4      r3:1    a0.0        0x22000504           {ExBSO,A@1,$13} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L7312:
        join (8|M0)                          L11968                                
L7328:
(W)     add3 (1|M0)              r2.0<1>:d     r87.0<0;0>:d      r43.6<0;0>:d      1:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$13.src}
(W)     shl (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     7:w               {Compacted,I@2}
(W)     add (1|M0)               r100.0<1>:d   r43.6<0;1,0>:d    2:w               {Compacted}
(W)     add (1|M0)               r4.0<1>:d     r3.0<0;1,0>:d     r43.7<0;1,0>:d   {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     mov (1|M0)               r6.0<1>:f     r5.0<0;1,0>:f                    {Compacted,I@1}
(W)     add (1|M0)               r7.0<1>:d     r5.0<0;1,0>:d     256:w               {Compacted}
        sync.nop                             null                             {Compacted,F@1}
(W)     send.ugm (1|M0)          null     r6      r92:2   a0.0        0x2200C704           {ExBSO,$14} // wr:1+2, rd:0; store.ugm.d64x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r7      r94:2   a0.0        0x2200C704           {ExBSO,A@1,$15} // wr:1+2, rd:0; store.ugm.d64x8t.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.5<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r8       r77     null:0  a0.0        0x22403500           {ExBSO,$0} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r12      r62     null:0  a0.0        0x22403500           {ExBSO,$1} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        mul (8|M0)               r16.0<1>:f    r8.0<1;1,0>:f     -1.442695e+00:f               {$0.dst}
        mul (8|M0)               r17.0<1>:f    r9.0<1;1,0>:f     -1.442695e+00:f              
        mul (8|M0)               r18.0<1>:f    r12.0<1;1,0>:f    -1.442695e+00:f               {$1.dst}
        mul (8|M0)               r5.0<1>:f     r13.0<1;1,0>:f    -1.442695e+00:f              
        mul (8|M0)               r19.0<1>:f    r14.0<1;1,0>:f    -1.442695e+00:f              
        mul (8|M0)               r20.0<1>:f    r15.0<1;1,0>:f    -1.442695e+00:f              
        sync.nop                             null                             {Compacted,$14.src}
        math.exp (8|M0)          r6.0<1>:f     r16.0<1;1,0>:f                   {@6,$2}
        mul (8|M0)               r3.0<1>:f     r10.0<1;1,0>:f    -1.442695e+00:f              
        sync.nop                             null                             {Compacted,$15.src}
        math.exp (8|M0)          r7.0<1>:f     r17.0<1;1,0>:f                   {@6,$4}
        mul (8|M0)               r4.0<1>:f     r11.0<1;1,0>:f    -1.442695e+00:f              
        math.exp (8|M0)          r23.0<1>:f    r18.0<1;1,0>:f                   {@6,$6}
        math.exp (8|M0)          r24.0<1>:f    r5.0<1;1,0>:f                    {@5,$7}
        math.exp (8|M0)          r25.0<1>:f    r19.0<1;1,0>:f                   {@4,$8}
        math.exp (8|M0)          r8.0<1>:f     r20.0<1;1,0>:f                   {@3,$9}
        add (8|M0)               r6.0<1>:f     r6.0<1;1,0>:f     1.0:f               {Compacted,$2.dst}
        math.exp (8|M0)          r21.0<1>:f    r3.0<1;1,0>:f                    {@3,$10}
        add (8|M0)               r7.0<1>:f     r7.0<1;1,0>:f     1.0:f               {Compacted,$4.dst}
        math.exp (8|M0)          r22.0<1>:f    r4.0<1;1,0>:f                    {@3,$11}
        add (8|M0)               r23.0<1>:f    r23.0<1;1,0>:f    1.0:f               {Compacted,$6.dst}
        add (8|M0)               r24.0<1>:f    r24.0<1;1,0>:f    1.0:f               {Compacted,$7.dst}
        add (8|M0)               r25.0<1>:f    r25.0<1;1,0>:f    1.0:f               {Compacted,$8.dst}
        add (8|M0)               r8.0<1>:f     r8.0<1;1,0>:f     1.0:f               {Compacted,$9.dst}
        math.inv (8|M0)          r5.0<1>:f     r6.0<1;1,0>:f                    {@6,$12}
        mul (8|M0)               r14.0<1>:f    r63.0<1;1,0>:f    r43.4<0;1,0>:f   {Compacted}
        math.inv (8|M0)          r11.0<1>:f    r7.0<1;1,0>:f                    {@6,$3}
        mul (8|M0)               r15.0<1>:f    r64.0<1;1,0>:f    r43.4<0;1,0>:f   {Compacted}
        mul (8|M0)               r16.0<1>:f    r65.0<1;1,0>:f    r43.4<0;1,0>:f   {Compacted}
        mul (8|M0)               r17.0<1>:f    r66.0<1;1,0>:f    r43.4<0;1,0>:f   {Compacted}
        add (8|M0)               r21.0<1>:f    r21.0<1;1,0>:f    1.0:f               {Compacted,$10.dst}
        add (8|M0)               r22.0<1>:f    r22.0<1;1,0>:f    1.0:f               {Compacted,$11.dst}
        math.inv (8|M0)          r18.0<1>:f    r25.0<1;1,0>:f                   {@7,$5}
        math.inv (8|M0)          r19.0<1>:f    r8.0<1;1,0>:f                    {@7,$13}
        mul (8|M0)               r9.0<1>:f     r78.0<1;1,0>:f    r43.5<0;1,0>:f   {Compacted}
        math.inv (8|M0)          r6.0<1>:f     r23.0<1;1,0>:f                   {$0}
        mul (8|M0)               r10.0<1>:f    r79.0<1;1,0>:f    r43.5<0;1,0>:f   {Compacted}
        math.inv (8|M0)          r7.0<1>:f     r24.0<1;1,0>:f                   {$1}
        mul (8|M0)               r3.0<1>:f     r80.0<1;1,0>:f    r43.5<0;1,0>:f   {Compacted}
        mul (8|M0)               r4.0<1>:f     r81.0<1;1,0>:f    r43.5<0;1,0>:f   {Compacted}
        sync.nop                             null                             {Compacted,$3.dst}
        mul (8|M0)               r14.0<1>:f    r14.0<1;1,0>:f    r49.0<1;1,0>:f   {Compacted,F@7}
        mul (8|M0)               r15.0<1>:f    r15.0<1;1,0>:f    r50.0<1;1,0>:f   {Compacted,F@7}
        mul (8|M0)               r16.0<1>:f    r16.0<1;1,0>:f    r51.0<1;1,0>:f   {Compacted,F@7}
        mul (8|M0)               r17.0<1>:f    r17.0<1;1,0>:f    r52.0<1;1,0>:f   {Compacted,F@7}
        math.inv (8|M0)          r12.0<1>:f    r21.0<1;1,0>:f                   {@7,$14}
        mul (8|M0)               r9.0<1>:f     r9.0<1;1,0>:f     r49.0<1;1,0>:f   {Compacted,F@7}
        math.inv (8|M0)          r13.0<1>:f    r22.0<1;1,0>:f                   {$15}
        mul (8|M0)               r118.0<1>:f   r10.0<1;1,0>:f    r50.0<1;1,0>:f   {Compacted,F@7}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     r51.0<1;1,0>:f   {Compacted,F@7}
        mul (8|M0)               r4.0<1>:f     r4.0<1;1,0>:f     r52.0<1;1,0>:f   {Compacted,F@7}
        sync.nop                             null                             {Compacted,$0.dst}
        mul (8|M0)               r20.0<1>:f    r14.0<1;1,0>:f    r6.0<1;1,0>:f    {Compacted,F@7}
        sync.nop                             null                             {Compacted,$13.dst}
        mul (8|M0)               r8.0<1>:f     r17.0<1;1,0>:f    r19.0<1;1,0>:f   {Compacted,F@6}
        sync.nop                             null                             {Compacted,$14.src}
        mul (8|M0)               r120.0<1>:f   r15.0<1;1,0>:f    r7.0<1;1,0>:f    {Compacted,$1.dst}
        sync.nop                             null                             {Compacted,$15.src}
        mul (8|M0)               r22.0<1>:f    r16.0<1;1,0>:f    r18.0<1;1,0>:f   {Compacted,$5.dst}
        sync.nop                             null                             {Compacted,$12.dst}
        mul (8|M0)               acc1.0<1>:f   r9.0<1;1,0>:f     r5.0<1;1,0>:f    {Compacted,F@7}
        mul (8|M0)               acc0.0<1>:f   r118.0<1;1,0>:f   r11.0<1;1,0>:f   {Compacted,F@7}
        sync.nop                             null                             {Compacted,$14.dst}
        mul (8|M0)               acc3.0<1>:f   r3.0<1;1,0>:f     r12.0<1;1,0>:f   {Compacted,F@7}
        sync.nop                             null                             {Compacted,$15.dst}
        mul (8|M0)               acc2.0<1>:f   r4.0<1;1,0>:f     r13.0<1;1,0>:f   {Compacted,F@7}
        sel (8|M0)    (ge)f0.0   r5.0<1>:f     (abs)r20.0<1;1,0>:f  (abs)r120.0<1;1,0>:f {Compacted,F@6}
        sel (8|M0)    (ge)f0.0   r11.0<1>:f    (abs)r22.0<1;1,0>:f  (abs)r8.0<1;1,0>:f {Compacted,F@6}
(f1.0)  sel (8|M0)               r23.0<1>:f    acc1.0<1;1,0>:f   0.0:f              
(f1.0)  sel (8|M0)               r24.0<1>:f    acc0.0<1;1,0>:f   0.0:f              
(W)     mov (8|M0)               r12.0<1>:f    -inf:f                               {Compacted}
(f1.0)  sel (8|M0)               acc3.0<1>:f   acc3.0<1;1,0>:f   0.0:f              
(f1.0)  sel (8|M0)               acc1.0<1>:f   acc2.0<1;1,0>:f   0.0:f              
        sel (8|M0)    (ge)f0.0   r12.0<1>:f    r5.0<1;1,0>:f     r11.0<1;1,0>:f   {Compacted,F@6}
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   (abs)r23.0<1;1,0>:f  (abs)r24.0<1;1,0>:f {Compacted,F@5}
        sel (8|M0)    (ge)f0.0   acc2.0<1>:f   (abs)acc3.0<1;1,0>:f  (abs)acc1.0<1;1,0>:f
(W)     mov (4|M0)               r2.0<1>:ud    r12.4<1;1,0>:ud                  {F@3}
(W)     mov (8|M0)               r7.0<1>:f     -inf:f                               {Compacted}
        sel (8|M0)    (ge)f0.0   r7.0<1>:f     acc0.0<1;1,0>:f   acc2.0<1;1,0>:f 
(W)     sel (4|M0)    (ge)f0.0   r3.0<1>:f     r12.0<1;1,0>:f    r2.0<1;1,0>:f    {I@1}
(W)     mov (4|M0)               r9.0<1>:ud    r7.4<1;1,0>:ud                   {F@2}
(W)     mov (2|M0)               r10.0<1>:ud   r3.2<1;1,0>:ud                   {F@1}
(W)     sel (4|M0)    (ge)f0.0   r4.0<1>:f     r7.0<1;1,0>:f     r9.0<1;1,0>:f    {I@2}
(W)     sel (2|M0)    (ge)f0.0   r15.0<1>:f    r3.0<1;1,0>:f     r10.0<1;1,0>:f   {I@1}
(W)     mov (2|M0)               r14.0<1>:ud   r4.2<1;1,0>:ud                   {F@2}
(W)     sel (1|M0)    (ge)f0.0   r87.6<1>:f    r15.0<0;1,0>:f    r15.1<0;1,0>:f   {F@1}
(W)     sel (2|M0)    (ge)f0.0   r16.0<1>:f    r4.0<1;1,0>:f     r14.0<1;1,0>:f   {I@1}
(W)     cmp (1|M0)    (gt)f1.1   null<1>:f     r87.6<0;1,0>:f    0.0:f               {F@2}
(W)     sel (1|M0)    (ge)f0.0   r87.7<1>:f    r16.0<0;1,0>:f    r16.1<0;1,0>:f   {F@2}
(W)     math.inv (1|M0)          r5.0<1>:f     r87.6<0;1,0>:f                   {$2}
(W)     mov (1|M0)               r5.4<1>:uw    f1.1<0;1,0>:uw                  
(W)     cmp (1|M0)    (gt)f1.1   null<1>:f     r87.7<0;1,0>:f    0.0:f               {A@1}
(W)     math.inv (1|M0)          r5.1<1>:f     r87.7<0;1,0>:f                   {$3}
(W)     mov (1|M0)               r2.0<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
        sync.allwr                           ($2,$3)                
(W)     mov (1|M0)               f1.1<1>:uw    r5.4<0;1,0>:uw                   {F@1}
(W)     mul (1|M0)               r2.1<1>:f     r5.0<0;1,0>:f     32767.0:f              
(W)     mul (1|M0)               r2.2<1>:f     r5.1<0;1,0>:f     32767.0:f              
(W&f1.1) sel (1|M0)              r3.0<1>:f     r2.1<0;1,0>:f     0.0:f               {F@2}
(W)     mov (1|M0)               f1.1<1>:uw    r2.0<0;1,0>:uw                   {A@1}
        mul (8|M0)               acc0.0<1>:f   r22.0<1;1,0>:f    r3.0<0;1,0>:f    {Compacted}
        mul (8|M0)               acc2.0<1>:f   r8.0<1;1,0>:f     r3.0<0;1,0>:f    {Compacted}
        mul (8|M0)               r10.0<1>:f    r20.0<1;1,0>:f    r3.0<0;1,0>:f    {Compacted}
(W&f1.1) sel (1|M0)              r3.1<1>:f     r2.2<0;1,0>:f     0.0:f              
        mul (8|M0)               r11.0<1>:f    r120.0<1;1,0>:f   r3.0<0;1,0>:f    {Compacted}
        mul (8|M0)               acc3.0<1>:f   acc3.0<1;1,0>:f   r3.1<0;1,0>:f    {Compacted,F@2}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r3.1<0;1,0>:f    {Compacted}
        rnde (8|M0)              r12.0<1>:f    acc0.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r13.0<1>:f    acc2.0<1;1,0>:f                  {Compacted}
        mul (8|M0)               acc0.0<1>:f   r23.0<1;1,0>:f    r3.1<0;1,0>:f    {Compacted}
        mul (8|M0)               acc2.0<1>:f   r24.0<1;1,0>:f    r3.1<0;1,0>:f    {Compacted}
        rnde (8|M0)              r15.0<1>:f    acc3.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r16.0<1>:f    acc1.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r17.0<1>:f    r10.0<1;1,0>:f                   {Compacted}
        rnde (8|M0)              r8.0<1>:f     r11.0<1;1,0>:f                   {Compacted,F@7}
        mov (8|M0)               r18.0<1>:d    r12.0<1;1,0>:f                   {Compacted,F@7}
        mov (8|M0)               r19.0<1>:d    r13.0<1;1,0>:f                   {Compacted,F@7}
        rnde (8|M0)              r20.0<1>:f    acc0.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r21.0<1>:f    acc2.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r4.0<1>:d     r15.0<1;1,0>:f                   {Compacted,F@6}
        mov (8|M0)               r6.0<1>:d     r16.0<1;1,0>:f                   {Compacted,F@5}
        mov (8|M0)               r22.0<1>:d    r17.0<1;1,0>:f                   {Compacted,F@4}
        mov (8|M0)               r3.0<1>:d     r8.0<1;1,0>:f                    {Compacted,F@3}
        shr (8|M0)               r7.0<1>:ud    r18.0<1;1,0>:ud   8:w               {I@6}
        shr (8|M0)               r9.0<1>:ud    r19.0<1;1,0>:ud   8:w               {I@6}
        mov (8|M0)               r10.0<1>:d    r20.0<1;1,0>:f                   {Compacted,F@2}
        mov (8|M0)               r11.0<1>:d    r21.0<1;1,0>:f                   {Compacted,F@1}
        shr (8|M0)               r12.0<1>:ud   r4.0<1;1,0>:ud    8:w               {I@7}
        shr (8|M0)               r13.0<1>:ud   r6.0<1;1,0>:ud    8:w               {I@7}
        mov (8|M0)               r25.0<4>:b    r4.0<1;1,0>:d                   
        mov (8|M0)               r17.0<4>:b    r18.0<1;1,0>:d                  
        mov (8|M0)               r26.0<4>:b    r6.0<1;1,0>:d                   
        shr (8|M0)               r5.0<1>:ud    r22.0<1;1,0>:ud   8:w               {I@7}
        mov (8|M0)               r8.0<4>:b     r19.0<1;1,0>:d                  
        shr (8|M0)               r14.0<1>:ud   r3.0<1;1,0>:ud    8:w              
        mov (8|M0)               r15.0<4>:b    r7.0<1;1,0>:d                   
        mov (8|M0)               r16.0<4>:b    r9.0<1;1,0>:d                   
        shr (8|M0)               r23.0<1>:ud   r10.0<1;1,0>:ud   8:w              
        shr (8|M0)               r24.0<1>:ud   r11.0<1;1,0>:ud   8:w              
        mov (8|M0)               r20.0<4>:b    r12.0<1;1,0>:d                  
        mov (8|M0)               r21.0<4>:b    r13.0<1;1,0>:d                  
        mov (8|M0)               r4.0<4>:b     r10.0<1;1,0>:d                  
        mov (8|M0)               r27.0<4>:b    r5.0<1;1,0>:d                    {I@7}
        mov (8|M0)               r7.0<4>:b     r22.0<1;1,0>:d                  
        mov (8|M0)               r9.0<4>:b     r23.0<1;1,0>:d                   {I@7}
        mov (8|M0)               r4.1<4>:b     r11.0<1;1,0>:d                  
        mov (8|M0)               r27.1<4>:b    r14.0<1;1,0>:d                  
        mov (8|M0)               r7.1<4>:b     r3.0<1;1,0>:d                   
        mov (8|M0)               r9.1<4>:b     r24.0<1;1,0>:d                   {I@7}
        mov (8|M0)               r4.2<4>:b     r25.0<4;1,0>:b                  
        mov (8|M0)               r27.2<4>:b    r15.0<4;1,0>:b                  
        mov (8|M0)               r7.2<4>:b     r17.0<4;1,0>:b                  
        mov (8|M0)               r9.2<4>:b     r20.0<4;1,0>:b                  
        mov (8|M0)               r4.3<4>:b     r26.0<4;1,0>:b                  
        mov (8|M0)               r27.3<4>:b    r16.0<4;1,0>:b                  
        mov (8|M0)               r7.3<4>:b     r8.0<4;1,0>:b                   
        mov (8|M0)               r9.3<4>:b     r21.0<4;1,0>:b                  
        mov (8|M0)               r99.0<1>:f    r4.0<1;1,0>:f                    {Compacted,A@4}
        mov (8|M0)               r96.0<1>:f    r27.0<1;1,0>:f                   {Compacted,I@3}
        mov (8|M0)               r98.0<1>:f    r7.0<1;1,0>:f                    {Compacted,I@2}
        mov (8|M0)               r97.0<1>:f    r9.0<1;1,0>:f                    {Compacted,I@1}
(~f0.0) goto (8|M0)                          L9592                  L9592                
L9480:
(W)     mul (1|M0)               acc0.0<1>:d   r100.0<0;1,0>:d   r43.6<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r2.0<1>:d     r100.0<0;1,0>:d   r43.3<0;1,0>:d   {Compacted}
(f0.1)  sel (8|M0)               acc0.0<1>:f   r87.6<0;1,0>:f    r87.7<0;1,0>:f   {A@1}
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        add3 (8|M0)              acc2.0<1>:d   r2.0<0;0>:d       r43.1<0;0>:d      r48.0<1>:d      
        mul (8|M0)               r3.0<1>:f     acc0.0<1;1,0>:f   3.051851e-05:f              
        shl (8|M0)               r4.0<1>:d     acc2.0<1;1,0>:d   2:w               {F@6}
        send.ugm (8|M0)          null     r4      r3:1    a0.0        0x22000504           {ExBSO,A@1,$4} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L9592:
        join (8|M0)                          L11968                                
L9608:
(W)     add3 (1|M0)              r2.0<1>:d     r87.0<0;0>:d      r43.6<0;0>:d      2:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$4.src}
(W)     shl (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     7:w               {Compacted,I@2}
(W)     add (1|M0)               r100.3<1>:d   r43.6<0;1,0>:d    3:w              
(W)     add (1|M0)               r4.0<1>:d     r3.0<0;1,0>:d     r43.7<0;1,0>:d   {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     mov (1|M0)               r6.0<1>:f     r5.0<0;1,0>:f                    {Compacted,I@1}
(W)     add (1|M0)               r7.0<1>:d     r5.0<0;1,0>:d     256:w               {Compacted}
        sync.nop                             null                             {Compacted,F@1}
(W)     send.ugm (1|M0)          null     r6      r96:2   a0.0        0x2200C704           {ExBSO,$6} // wr:1+2, rd:0; store.ugm.d64x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r7      r98:2   a0.0        0x2200C704           {ExBSO,A@1,$7} // wr:1+2, rd:0; store.ugm.d64x8t.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.5<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r8       r82     null:0  a0.0        0x22403500           {ExBSO,$8} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r12      r67     null:0  a0.0        0x22403500           {ExBSO,$9} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        mul (8|M0)               r16.0<1>:f    r8.0<1;1,0>:f     -1.442695e+00:f               {$8.dst}
        mul (8|M0)               r17.0<1>:f    r9.0<1;1,0>:f     -1.442695e+00:f              
        mul (8|M0)               r3.0<1>:f     r10.0<1;1,0>:f    -1.442695e+00:f              
        mul (8|M0)               r4.0<1>:f     r11.0<1;1,0>:f    -1.442695e+00:f              
        mul (8|M0)               r18.0<1>:f    r12.0<1;1,0>:f    -1.442695e+00:f               {$9.dst}
        mul (8|M0)               r5.0<1>:f     r13.0<1;1,0>:f    -1.442695e+00:f              
        mul (8|M0)               r19.0<1>:f    r14.0<1;1,0>:f    -1.442695e+00:f              
        mul (8|M0)               r20.0<1>:f    r15.0<1;1,0>:f    -1.442695e+00:f              
        sync.nop                             null                             {Compacted,$6.src}
        math.exp (8|M0)          r6.0<1>:f     r16.0<1;1,0>:f                   {@7,$10}
        sync.nop                             null                             {Compacted,$7.src}
        math.exp (8|M0)          r7.0<1>:f     r17.0<1;1,0>:f                   {@7,$11}
        math.exp (8|M0)          r21.0<1>:f    r3.0<1;1,0>:f                    {@6,$12}
        math.exp (8|M0)          r22.0<1>:f    r4.0<1;1,0>:f                    {@5,$13}
        math.exp (8|M0)          r23.0<1>:f    r18.0<1;1,0>:f                   {@4,$14}
        math.exp (8|M0)          r24.0<1>:f    r5.0<1;1,0>:f                    {@3,$15}
        add (8|M0)               r6.0<1>:f     r6.0<1;1,0>:f     1.0:f               {Compacted,$10.dst}
        math.exp (8|M0)          r25.0<1>:f    r19.0<1;1,0>:f                   {@3,$0}
        add (8|M0)               r7.0<1>:f     r7.0<1;1,0>:f     1.0:f               {Compacted,$11.dst}
        math.exp (8|M0)          r8.0<1>:f     r20.0<1;1,0>:f                   {@3,$1}
        add (8|M0)               r21.0<1>:f    r21.0<1;1,0>:f    1.0:f               {Compacted,$12.dst}
        add (8|M0)               r22.0<1>:f    r22.0<1;1,0>:f    1.0:f               {Compacted,$13.dst}
        mul (8|M0)               r9.0<1>:f     r83.0<1;1,0>:f    r43.5<0;1,0>:f   {Compacted}
        mul (8|M0)               r10.0<1>:f    r84.0<1;1,0>:f    r43.5<0;1,0>:f   {Compacted}
        mul (8|M0)               r3.0<1>:f     r85.0<1;1,0>:f    r43.5<0;1,0>:f   {Compacted}
        mul (8|M0)               r4.0<1>:f     r86.0<1;1,0>:f    r43.5<0;1,0>:f   {Compacted}
        add (8|M0)               r23.0<1>:f    r23.0<1;1,0>:f    1.0:f               {Compacted,$14.dst}
        add (8|M0)               r24.0<1>:f    r24.0<1;1,0>:f    1.0:f               {Compacted,$15.dst}
        math.inv (8|M0)          r5.0<1>:f     r6.0<1;1,0>:f                    {@7,$2}
        add (8|M0)               r25.0<1>:f    r25.0<1;1,0>:f    1.0:f               {Compacted,$0.dst}
        math.inv (8|M0)          r11.0<1>:f    r7.0<1;1,0>:f                    {@7,$3}
        add (8|M0)               r8.0<1>:f     r8.0<1;1,0>:f     1.0:f               {Compacted,$1.dst}
        math.inv (8|M0)          r12.0<1>:f    r21.0<1;1,0>:f                   {@7,$5}
        mul (8|M0)               acc0.0<1>:f   r68.0<1;1,0>:f    r43.4<0;1,0>:f   {Compacted}
        math.inv (8|M0)          r13.0<1>:f    r22.0<1;1,0>:f                   {@7,$4}
        mul (8|M0)               acc1.0<1>:f   r69.0<1;1,0>:f    r43.4<0;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   r70.0<1;1,0>:f    r43.4<0;1,0>:f   {Compacted}
        mul (8|M0)               acc3.0<1>:f   r71.0<1;1,0>:f    r43.4<0;1,0>:f   {Compacted}
        mul (8|M0)               r9.0<1>:f     r9.0<1;1,0>:f     r53.0<1;1,0>:f   {Compacted,$5.dst}
        mul (8|M0)               r118.0<1>:f   r10.0<1;1,0>:f    r54.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     r55.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r4.0<1>:f     r4.0<1;1,0>:f     r56.0<1;1,0>:f   {Compacted}
        math.inv (8|M0)          r6.0<1>:f     r23.0<1;1,0>:f                   {$8}
        math.inv (8|M0)          r18.0<1>:f    r25.0<1;1,0>:f                   {@7,$9}
        mul (8|M0)               r14.0<1>:f    acc0.0<1;1,0>:f   r53.0<1;1,0>:f   {Compacted}
        math.inv (8|M0)          r7.0<1>:f     r24.0<1;1,0>:f                   {$6}
        mul (8|M0)               r15.0<1>:f    acc1.0<1;1,0>:f   r54.0<1;1,0>:f   {Compacted}
        math.inv (8|M0)          r19.0<1>:f    r8.0<1;1,0>:f                    {@7,$7}
        mul (8|M0)               r16.0<1>:f    acc2.0<1;1,0>:f   r55.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r17.0<1>:f    acc3.0<1;1,0>:f   r56.0<1;1,0>:f   {Compacted}
        sync.nop                             null                             {Compacted,$2.dst}
        mul (8|M0)               r9.0<1>:f     r9.0<1;1,0>:f     r5.0<1;1,0>:f    {Compacted,F@7}
        sync.nop                             null                             {Compacted,$3.dst}
        mul (8|M0)               r10.0<1>:f    r118.0<1;1,0>:f   r11.0<1;1,0>:f   {Compacted,F@7}
        sync.nop                             null                             {Compacted,$5.dst}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     r12.0<1;1,0>:f   {Compacted,F@7}
        sync.nop                             null                             {Compacted,$4.dst}
        mul (8|M0)               r4.0<1>:f     r4.0<1;1,0>:f     r13.0<1;1,0>:f   {Compacted,F@7}
        sync.nop                             null                             {Compacted,$8.dst}
        mul (8|M0)               r20.0<1>:f    r14.0<1;1,0>:f    r6.0<1;1,0>:f    {Compacted,F@7}
        sync.nop                             null                             {Compacted,$6.dst}
        mul (8|M0)               r120.0<1>:f   r15.0<1;1,0>:f    r7.0<1;1,0>:f    {Compacted,F@7}
        sync.nop                             null                             {Compacted,$9.dst}
        mul (8|M0)               acc0.0<1>:f   r16.0<1;1,0>:f    r18.0<1;1,0>:f   {Compacted,F@7}
        sync.nop                             null                             {Compacted,$7.dst}
        mul (8|M0)               acc1.0<1>:f   r17.0<1;1,0>:f    r19.0<1;1,0>:f   {Compacted,F@7}
(f1.0)  sel (8|M0)               r23.0<1>:f    r9.0<1;1,0>:f     0.0:f               {F@7}
(f1.0)  sel (8|M0)               r24.0<1>:f    r10.0<1;1,0>:f    0.0:f               {F@7}
(f1.0)  sel (8|M0)               acc2.0<1>:f   r3.0<1;1,0>:f     0.0:f               {F@7}
(f1.0)  sel (8|M0)               acc3.0<1>:f   r4.0<1;1,0>:f     0.0:f               {F@7}
        sel (8|M0)    (ge)f0.0   r5.0<1>:f     (abs)r20.0<1;1,0>:f  (abs)r120.0<1;1,0>:f {Compacted,F@7}
        sel (8|M0)    (ge)f0.0   r11.0<1>:f    (abs)acc0.0<1;1,0>:f  (abs)acc1.0<1;1,0>:f
        sel (8|M0)    (ge)f0.0   r13.0<1>:f    (abs)r23.0<1;1,0>:f  (abs)r24.0<1;1,0>:f {Compacted,F@5}
        sel (8|M0)    (ge)f0.0   r6.0<1>:f     (abs)acc2.0<1;1,0>:f  (abs)acc3.0<1;1,0>:f
(W)     mov (8|M0)               r12.0<1>:f    -inf:f                               {Compacted}
(W)     mov (8|M0)               r7.0<1>:f     -inf:f                               {Compacted}
        sel (8|M0)    (ge)f0.0   r12.0<1>:f    r5.0<1;1,0>:f     r11.0<1;1,0>:f   {Compacted,F@5}
        sel (8|M0)    (ge)f0.0   r7.0<1>:f     r13.0<1;1,0>:f    r6.0<1;1,0>:f    {Compacted,F@4}
(W)     mov (4|M0)               r2.0<1>:ud    r12.4<1;1,0>:ud                  {F@2}
(W)     mov (4|M0)               r9.0<1>:ud    r7.4<1;1,0>:ud                   {F@1}
(W)     sel (4|M0)    (ge)f0.0   r3.0<1>:f     r12.0<1;1,0>:f    r2.0<1;1,0>:f    {I@2}
(W)     sel (4|M0)    (ge)f0.0   r4.0<1>:f     r7.0<1;1,0>:f     r9.0<1;1,0>:f    {I@1}
(W)     mov (2|M0)               r10.0<1>:ud   r3.2<1;1,0>:ud                   {F@2}
(W)     mov (2|M0)               r14.0<1>:ud   r4.2<1;1,0>:ud                   {F@1}
(W)     sel (2|M0)    (ge)f0.0   r15.0<1>:f    r3.0<1;1,0>:f     r10.0<1;1,0>:f   {I@2}
(W)     sel (2|M0)    (ge)f0.0   r16.0<1>:f    r4.0<1;1,0>:f     r14.0<1;1,0>:f   {I@1}
(W)     sel (1|M0)    (ge)f0.0   r100.1<1>:f   r15.0<0;1,0>:f    r15.1<0;1,0>:f   {F@2}
(W)     sel (1|M0)    (ge)f0.0   r100.2<1>:f   r16.0<0;1,0>:f    r16.1<0;1,0>:f   {F@2}
(W)     math.inv (1|M0)          r5.0<1>:f     r100.1<0;1,0>:f                  {@2,$10}
(W)     cmp (1|M0)    (gt)f1.1   null<1>:f     r100.1<0;1,0>:f   0.0:f              
(W)     math.inv (1|M0)          r5.1<1>:f     r100.2<0;1,0>:f                  {@2,$11}
(W)     cmp (1|M0)    (gt)f1.0   null<1>:f     r100.2<0;1,0>:f   0.0:f              
        sync.nop                             null                             {Compacted,$11.dst}
(W)     mul (1|M0)               r2.0<1>:f     r5.0<0;1,0>:f     32767.0:f               {$10.dst}
(W)     mul (1|M0)               r2.1<1>:f     r5.1<0;1,0>:f     32767.0:f              
(W&f1.1) sel (1|M0)              r6.0<1>:f     r2.0<0;1,0>:f     0.0:f               {F@2}
(W&f1.0) sel (1|M0)              r6.1<1>:f     r2.1<0;1,0>:f     0.0:f               {F@2}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r6.0<0;1,0>:f    {Compacted,F@2}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r6.0<0;1,0>:f    {Compacted}
        mul (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r6.1<0;1,0>:f    {Compacted,F@3}
        mul (8|M0)               acc3.0<1>:f   acc3.0<1;1,0>:f   r6.1<0;1,0>:f    {Compacted}
        mul (8|M0)               r10.0<1>:f    r20.0<1;1,0>:f    r6.0<0;1,0>:f    {Compacted}
        mul (8|M0)               r11.0<1>:f    r120.0<1;1,0>:f   r6.0<0;1,0>:f    {Compacted}
        mul (8|M0)               r14.0<1>:f    r23.0<1;1,0>:f    r6.1<0;1,0>:f    {Compacted}
        mul (8|M0)               r5.0<1>:f     r24.0<1;1,0>:f    r6.1<0;1,0>:f    {Compacted}
        rnde (8|M0)              r12.0<1>:f    acc0.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r13.0<1>:f    acc1.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r15.0<1>:f    acc2.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r16.0<1>:f    acc3.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r17.0<1>:f    r10.0<1;1,0>:f                   {Compacted,F@7}
        rnde (8|M0)              r8.0<1>:f     r11.0<1;1,0>:f                   {Compacted,F@7}
        rnde (8|M0)              r20.0<1>:f    r14.0<1;1,0>:f                   {Compacted,F@7}
        rnde (8|M0)              r21.0<1>:f    r5.0<1;1,0>:f                    {Compacted,F@7}
        mov (8|M0)               r18.0<1>:d    r12.0<1;1,0>:f                   {Compacted,F@7}
        mov (8|M0)               r19.0<1>:d    r13.0<1;1,0>:f                   {Compacted,F@7}
        mov (8|M0)               r3.0<1>:d     r15.0<1;1,0>:f                   {Compacted,F@6}
        mov (8|M0)               r4.0<1>:d     r16.0<1;1,0>:f                   {Compacted,F@5}
        mov (8|M0)               r22.0<1>:d    r17.0<1;1,0>:f                   {Compacted,F@4}
        mov (8|M0)               r6.0<1>:d     r8.0<1;1,0>:f                    {Compacted,F@3}
        mov (8|M0)               r10.0<1>:d    r20.0<1;1,0>:f                   {Compacted,F@2}
        mov (8|M0)               r11.0<1>:d    r21.0<1;1,0>:f                   {Compacted,F@1}
        shr (8|M0)               r7.0<1>:ud    r18.0<1;1,0>:ud   8:w               {I@7}
        shr (8|M0)               r9.0<1>:ud    r19.0<1;1,0>:ud   8:w               {I@7}
        shr (8|M0)               r12.0<1>:ud   r3.0<1;1,0>:ud    8:w               {I@7}
        shr (8|M0)               r13.0<1>:ud   r4.0<1;1,0>:ud    8:w               {I@7}
        mov (8|M0)               r25.0<4>:b    r3.0<1;1,0>:d                   
        mov (8|M0)               r17.0<4>:b    r18.0<1;1,0>:d                  
        mov (8|M0)               r26.0<4>:b    r4.0<1;1,0>:d                   
        shr (8|M0)               r14.0<1>:ud   r22.0<1;1,0>:ud   8:w               {I@7}
        mov (8|M0)               r8.0<4>:b     r19.0<1;1,0>:d                  
        shr (8|M0)               r5.0<1>:ud    r6.0<1;1,0>:ud    8:w              
        shr (8|M0)               r23.0<1>:ud   r10.0<1;1,0>:ud   8:w              
        shr (8|M0)               r24.0<1>:ud   r11.0<1;1,0>:ud   8:w              
        mov (8|M0)               r15.0<4>:b    r7.0<1;1,0>:d                   
        mov (8|M0)               r16.0<4>:b    r9.0<1;1,0>:d                   
        mov (8|M0)               r20.0<4>:b    r12.0<1;1,0>:d                  
        mov (8|M0)               r21.0<4>:b    r13.0<1;1,0>:d                  
        mov (8|M0)               r3.0<4>:b     r10.0<1;1,0>:d                  
        mov (8|M0)               r27.0<4>:b    r14.0<1;1,0>:d                   {I@7}
        mov (8|M0)               r7.0<4>:b     r22.0<1;1,0>:d                  
        mov (8|M0)               r9.0<4>:b     r23.0<1;1,0>:d                   {I@7}
        mov (8|M0)               r3.1<4>:b     r11.0<1;1,0>:d                  
        mov (8|M0)               r27.1<4>:b    r5.0<1;1,0>:d                   
        mov (8|M0)               r7.1<4>:b     r6.0<1;1,0>:d                   
        mov (8|M0)               r9.1<4>:b     r24.0<1;1,0>:d                  
        mov (8|M0)               r3.2<4>:b     r25.0<4;1,0>:b                  
        mov (8|M0)               r27.2<4>:b    r15.0<4;1,0>:b                  
        mov (8|M0)               r7.2<4>:b     r17.0<4;1,0>:b                  
        mov (8|M0)               r9.2<4>:b     r20.0<4;1,0>:b                  
        mov (8|M0)               r3.3<4>:b     r26.0<4;1,0>:b                  
        mov (8|M0)               r27.3<4>:b    r16.0<4;1,0>:b                  
        mov (8|M0)               r7.3<4>:b     r8.0<4;1,0>:b                   
        mov (8|M0)               r9.3<4>:b     r21.0<4;1,0>:b                  
        mov (8|M0)               r104.0<1>:f   r3.0<1;1,0>:f                    {Compacted,A@4}
        mov (8|M0)               r101.0<1>:f   r27.0<1;1,0>:f                   {Compacted,I@3}
        mov (8|M0)               r103.0<1>:f   r7.0<1;1,0>:f                    {Compacted,I@2}
        mov (8|M0)               r102.0<1>:f   r9.0<1;1,0>:f                    {Compacted,I@1}
(~f0.0) goto (8|M0)                          L11832                  L11832                
L11704:
(W)     mul (1|M0)               acc0.0<1>:d   r100.3<0;1,0>:d   r43.6<0;1,0>:uw 
(W)     mach (1|M0)              r2.0<1>:d     r100.3<0;1,0>:d   r43.3<0;1,0>:d  
(f0.1)  sel (8|M0)               acc0.0<1>:f   r100.1<0;1,0>:f   r100.2<0;1,0>:f  {A@1}
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        add3 (8|M0)              acc2.0<1>:d   r2.0<0;0>:d       r43.1<0;0>:d      r48.0<1>:d      
        mul (8|M0)               r3.0<1>:f     acc0.0<1;1,0>:f   3.051851e-05:f              
        shl (8|M0)               r4.0<1>:d     acc2.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r4      r3:1    a0.0        0x22000504           {ExBSO,A@1,$12} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L11832:
        join (8|M0)                          L11968                                
L11848:
(W)     add3 (1|M0)              r2.0<1>:d     r87.0<0;0>:d      r43.6<0;0>:d      3:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$12.src}
(W)     shl (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     7:w               {Compacted,I@2}
(W)     add (1|M0)               r4.0<1>:d     r3.0<0;1,0>:d     r43.7<0;1,0>:d   {Compacted,I@1}
(W)     shl (1|M0)               r5.0<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     mov (1|M0)               r6.0<1>:f     r5.0<0;1,0>:f                    {Compacted,I@1}
(W)     add (1|M0)               r7.0<1>:d     r5.0<0;1,0>:d     256:w               {Compacted}
        sync.nop                             null                             {Compacted,F@1}
(W)     send.ugm (1|M0)          null     r6      r101:2  a0.0        0x2200C704           {ExBSO,$13} // wr:1+2, rd:0; store.ugm.d64x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r7      r103:2  a0.0        0x2200C704           {ExBSO,A@1,$14} // wr:1+2, rd:0; store.ugm.d64x8t.a32.bss[a0.0]
L11968:
        join (8|M0)                          L11984                                
L11984:
(W)     mov (8|M0)               r127.0<1>:f   r42.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L12008:
(W)     mov (16|M0)              null<1>:ud    0x58EF98E2:ud                             
(W)     mov (16|M0)              null<1>:ud    0x93EE9328:ud                             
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
