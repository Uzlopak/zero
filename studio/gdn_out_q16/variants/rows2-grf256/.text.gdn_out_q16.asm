L0:
(W)     mov (8|M0)               r255.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r255.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r255.2<1>:ud  r255.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r255    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r147.0<1>:ud  r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     mov (1|M0)               a0.0<1>:ud    r2.7<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r3.0<1>:ud    4:w                              
(W)     mov (1|M0)               r154.0<1>:d   r147.6<0;1,0>:d                  {I@4}
(W)     shl (1|M0)               r2.0<1>:d     r147.1<0;1,0>:d   4:w               {Compacted}
(W)     shl (1|M0)               r154.1<1>:d   r154.0<0;1,0>:d   1:w               {Compacted,I@2}
(W)     send.ugm (1|M0)          r4       r3      null:0  a0.0        0x22108500           {ExBSO,$1} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     add (1|M0)               r154.2<1>:d   r147.8<0;1,0>:ub  r2.0<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r154.3<1>:d   r4.0<0;1,0>:d                    {$1.dst}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r154.1<0;1,0>:ud  r154.3<0;1,0>:ud {I@1}
(W&f0.0) cmp (8|M0)   (lt)f0.0   null<1>:ud    r154.2<0;1,0>:ud  r2.2<0;1,0>:ud  
(~f0.0) goto (8|M0)                          L11392                  L11392                
L272:
(W)     add (1|M0)               r2.0<1>:d     r154.1<0;1,0>:d   1:w               {Compacted}
(W)     add (1|M0)               r3.0<1>:d     r154.3<0;1,0>:d   -1:w               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r154.1<0;1,0>:d   r2.4<0;1,0>:uw  
        mov (8|M0)               r7.0<1>:w     0x76543210:v                              
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
(W)     mach (1|M0)              r5.0<1>:d     r154.1<0;1,0>:d   r2.2<0;1,0>:d   
(W)     sel (1|M0)    (lt)f0.0   r4.0<1>:ud    r2.0<0;1,0>:ud    r3.0<0;1,0>:ud   {I@5}
(W)     mov (1|M0)               a0.2<1>:ud    r2.5<0;1,0>:d                    {A@1}
        mov (8|M0)               r174.0<1>:d   r7.0<1;1,0>:w                    {I@5}
(W)     mov (1|M0)               r30.0<1>:ud   8:w                              
(W)     add (1|M0)               r9.0<1>:d     r5.0<0;1,0>:d     r154.2<0;1,0>:d  {Compacted,I@5}
(W)     mul (1|M0)               acc0.0<1>:d   r4.0<0;1,0>:d     r2.4<0;1,0>:uw   {Compacted,I@5}
(W)     mov (1|M0)               r148.0<1>:ud  0x3C000000:ud                             
        shl (8|M0)               r40.0<1>:d    r174.0<1;1,0>:d   4:w               {Compacted,I@5}
(W)     mach (1|M0)              r6.0<1>:d     r4.0<0;1,0>:d     r2.2<0;1,0>:d    {Compacted}
(W)     shl (1|M0)               r11.0<1>:d    r9.0<0;1,0>:d     5:w               {Compacted,I@5}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r2.0<0;1,0>:ud    r154.3<0;1,0>:ud
(W)     shl (1|M0)               r154.6<1>:d   r154.2<0;1,0>:d   2:w              
(W)     add (1|M0)               r8.0<1>:d     r6.0<0;1,0>:d     r154.2<0;1,0>:d  {Compacted,I@4}
        or (8|M0)                acc0.0<1>:d   r11.0<0;1,0>:d    r174.0<1;1,0>:d  {I@4}
(W)     shl (1|M0)               r10.0<1>:d    r8.0<0;1,0>:d     5:w               {Compacted,I@2}
        shl (8|M0)               r15.0<1>:d    acc0.0<1;1,0>:d   4:w              
        add (8|M0)               acc2.0<1>:d   acc0.0<1;1,0>:d   8:w              
        add (8|M0)               acc4.0<1>:d   acc0.0<1;1,0>:d   16:w              
        add (8|M0)               acc0.0<1>:d   acc0.0<1;1,0>:d   24:w              
        or (8|M0)                acc6.0<1>:d   r10.0<0;1,0>:d    r174.0<1;1,0>:d  {I@5}
        send.ugm (8|M0)          r21      r15     null:0  a0.0        0x22403500           {ExBSO,A@5,$2} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        shl (8|M0)               r187.0<1>:d   acc2.0<1;1,0>:d   4:w              
        shl (8|M0)               r192.0<1>:d   acc4.0<1;1,0>:d   4:w              
        shl (8|M0)               r197.0<1>:d   acc0.0<1;1,0>:d   4:w              
        shl (8|M0)               r14.0<1>:d    acc6.0<1;1,0>:d   4:w              
        add (8|M0)               acc0.0<1>:d   acc6.0<1;1,0>:d   8:w              
        add (8|M0)               acc2.0<1>:d   acc6.0<1;1,0>:d   16:w              
        send.ugm (8|M0)          r188     r187    null:0  a0.0        0x22403500           {ExBSO,A@6,$3} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        add (8|M0)               acc4.0<1>:d   acc6.0<1;1,0>:d   24:w              
        send.ugm (8|M0)          r16      r14     null:0  a0.0        0x22403500           {ExBSO,A@4,$4} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        shl (8|M0)               r202.0<1>:d   acc0.0<1;1,0>:d   4:w              
        shl (8|M0)               r207.0<1>:d   acc2.0<1;1,0>:d   4:w              
        send.ugm (8|M0)          r193     r192    null:0  a0.0        0x22403500           {ExBSO,$5} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        shl (8|M0)               r212.0<1>:d   acc4.0<1;1,0>:d   4:w              
        send.ugm (8|M0)          r198     r197    null:0  a0.0        0x22403500           {ExBSO,$6} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r203     r202    null:0  a0.0        0x22403500           {ExBSO,A@3,$7} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r208     r207    null:0  a0.0        0x22403500           {ExBSO,A@2,$8} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r31      r14     null:0  a0.2        0x22403500           {ExBSO,$9} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.2]
        send.ugm (8|M0)          r213     r212    null:0  a0.0        0x22403500           {ExBSO,A@1,$10} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.7<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r36      r15     null:0  a0.2        0x22403500           {ExBSO,$11} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.2]
(W)     mov (8|M0)               r29.0<1>:ud   0xFF800000:ud                             
(W)     mov (8|M0)               r26.0<1>:ud   0xFF800000:ud                             
(W)     send.ugm (1|M0)          r35      r30     null:0  a0.0        0x22108500           {ExBSO,$12} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r41      r40     null:0  a0.0        0x22403500           {ExBSO,$13} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        mul (8|M0)               acc0.0<1>:f   r21.0<1;1,0>:f    r21.0<1;1,0>:f   {Compacted,$2.dst}
        mul (8|M0)               acc1.0<1>:f   r22.0<1;1,0>:f    r22.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   r23.0<1;1,0>:f    r23.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc3.0<1>:f   r24.0<1;1,0>:f    r24.0<1;1,0>:f   {Compacted}
        add (8|M0)               r49.0<1>:f    acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mul (8|M0)               r59.0<1>:f    r188.0<1;1,0>:f   r188.0<1;1,0>:f  {Compacted,$3.dst}
        add (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   acc3.0<1;1,0>:f 
        mul (8|M0)               acc3.0<1>:f   r16.0<1;1,0>:f    r16.0<1;1,0>:f   {Compacted,$4.dst}
        mul (8|M0)               acc4.0<1>:f   r17.0<1;1,0>:f    r17.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc5.0<1>:f   r18.0<1;1,0>:f    r18.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc6.0<1>:f   r19.0<1;1,0>:f    r19.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r60.0<1>:f    r189.0<1;1,0>:f   r189.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r61.0<1>:f    r190.0<1;1,0>:f   r190.0<1;1,0>:f  {Compacted}
        add (8|M0)               acc3.0<1>:f   acc3.0<1;1,0>:f   acc4.0<1;1,0>:f 
        mul (8|M0)               acc4.0<1>:f   r203.0<1;1,0>:f   r203.0<1;1,0>:f  {Compacted,$7.dst}
        add (8|M0)               acc5.0<1>:f   acc5.0<1;1,0>:f   acc6.0<1;1,0>:f 
        mul (8|M0)               acc6.0<1>:f   r204.0<1;1,0>:f   r204.0<1;1,0>:f  {Compacted}
        mul (8|M0)               acc7.0<1>:f   r205.0<1;1,0>:f   r205.0<1;1,0>:f  {Compacted}
        mul (8|M0)               acc1.0<1>:f   r206.0<1;1,0>:f   r206.0<1;1,0>:f  {Compacted}
        mul (8|M0)               acc0.0<1>:f   r191.0<1;1,0>:f   r191.0<1;1,0>:f  {Compacted}
        add (8|M0)               r53.0<1>:f    acc3.0<1;1,0>:f   acc5.0<1;1,0>:f 
        add (8|M0)               r58.0<1>:f    r49.0<1;1,0>:f    acc2.0<1;1,0>:f 
        add (8|M0)               acc2.0<1>:f   acc4.0<1;1,0>:f   acc6.0<1;1,0>:f 
        add (8|M0)               acc1.0<1>:f   acc7.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mul (8|M0)               r71.0<1>:f    r208.0<1;1,0>:f   r208.0<1;1,0>:f  {Compacted,$8.dst}
(W)     add (1|M0)               r63.0<1>:f    r53.0<0;1,0>:f    r53.1<0;1,0>:f   {Compacted,F@5}
(W)     add (1|M0)               r64.0<1>:f    r53.2<0;1,0>:f    r53.3<0;1,0>:f  
        mul (8|M0)               acc4.0<1>:f   r209.0<1;1,0>:f   r209.0<1;1,0>:f  {Compacted}
        mul (8|M0)               acc5.0<1>:f   r210.0<1;1,0>:f   r210.0<1;1,0>:f  {Compacted}
        mul (8|M0)               acc6.0<1>:f   r211.0<1;1,0>:f   r211.0<1;1,0>:f  {Compacted}
        add (8|M0)               acc7.0<1>:f   r59.0<1;1,0>:f    r60.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   r61.0<1;1,0>:f    acc0.0<1;1,0>:f 
(W)     add (1|M0)               r68.0<1>:f    r53.4<0;1,0>:f    r53.5<0;1,0>:f  
(W)     add (1|M0)               r69.0<1>:f    r53.6<0;1,0>:f    r53.7<0;1,0>:f  
(W)     add (1|M0)               r65.0<1>:f    r58.0<0;1,0>:f    r58.1<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r66.0<1>:f    r58.2<0;1,0>:f    r58.3<0;1,0>:f  
        add (8|M0)               r70.0<1>:f    acc2.0<1;1,0>:f   acc1.0<1;1,0>:f 
(W)     add (1|M0)               r67.0<1>:f    r63.0<0;1,0>:f    r64.0<0;1,0>:f   {Compacted,F@7}
        mul (8|M0)               r79.0<1>:f    r193.0<1;1,0>:f   r193.0<1;1,0>:f  {Compacted,$5.dst}
        mul (8|M0)               acc2.0<1>:f   r194.0<1;1,0>:f   r194.0<1;1,0>:f  {Compacted}
        mul (8|M0)               acc3.0<1>:f   r195.0<1;1,0>:f   r195.0<1;1,0>:f  {Compacted}
        mul (8|M0)               acc1.0<1>:f   r196.0<1;1,0>:f   r196.0<1;1,0>:f  {Compacted}
(W)     add (1|M0)               r76.0<1>:f    r58.4<0;1,0>:f    r58.5<0;1,0>:f  
(W)     add (1|M0)               r77.0<1>:f    r58.6<0;1,0>:f    r58.7<0;1,0>:f  
        add (8|M0)               acc4.0<1>:f   r71.0<1;1,0>:f    acc4.0<1;1,0>:f 
        add (8|M0)               acc5.0<1>:f   acc5.0<1;1,0>:f   acc6.0<1;1,0>:f 
        add (8|M0)               r78.0<1>:f    acc7.0<1;1,0>:f   acc0.0<1;1,0>:f 
(W)     add (1|M0)               r84.0<1>:f    r68.0<0;1,0>:f    r69.0<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r75.0<1>:f    r65.0<0;1,0>:f    r66.0<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r85.0<1>:f    r70.0<0;1,0>:f    r70.1<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r86.0<1>:f    r70.2<0;1,0>:f    r70.3<0;1,0>:f  
(W)     add (1|M0)               r83.0<1>:f    r67.0<0;1,0>:f    0.0:f               {Compacted}
        mul (8|M0)               r96.0<1>:f    r213.0<1;1,0>:f   r213.0<1;1,0>:f  {Compacted,$10.dst}
        mul (8|M0)               r97.0<1>:f    r214.0<1;1,0>:f   r214.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r98.0<1>:f    r215.0<1;1,0>:f   r215.0<1;1,0>:f  {Compacted}
        mul (8|M0)               acc0.0<1>:f   r216.0<1;1,0>:f   r216.0<1;1,0>:f  {Compacted}
(W)     add (1|M0)               r93.0<1>:f    r70.4<0;1,0>:f    r70.5<0;1,0>:f  
(W)     add (1|M0)               r94.0<1>:f    r70.6<0;1,0>:f    r70.7<0;1,0>:f  
        add (8|M0)               acc2.0<1>:f   r79.0<1;1,0>:f    acc2.0<1;1,0>:f 
        add (8|M0)               acc1.0<1>:f   acc3.0<1;1,0>:f   acc1.0<1;1,0>:f 
(W)     add (1|M0)               r88.0<1>:f    r76.0<0;1,0>:f    r77.0<0;1,0>:f   {Compacted}
        add (8|M0)               r95.0<1>:f    acc4.0<1;1,0>:f   acc5.0<1;1,0>:f 
(W)     add (1|M0)               r89.0<1>:f    r78.0<0;1,0>:f    r78.1<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r90.0<1>:f    r78.2<0;1,0>:f    r78.3<0;1,0>:f  
(W)     add (1|M0)               r87.0<1>:f    r75.0<0;1,0>:f    0.0:f               {Compacted}
(W)     add (1|M0)               r92.0<1>:f    r85.0<0;1,0>:f    r86.0<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r91.0<1>:f    r83.0<0;1,0>:f    r84.0<0;1,0>:f   {Compacted}
        mul (8|M0)               acc3.0<1>:f   r198.0<1;1,0>:f   r198.0<1;1,0>:f  {Compacted,$6.dst}
        mul (8|M0)               acc4.0<1>:f   r199.0<1;1,0>:f   r199.0<1;1,0>:f  {Compacted}
        mul (8|M0)               acc5.0<1>:f   r200.0<1;1,0>:f   r200.0<1;1,0>:f  {Compacted}
        mul (8|M0)               acc6.0<1>:f   r201.0<1;1,0>:f   r201.0<1;1,0>:f  {Compacted}
(W)     add (1|M0)               r102.0<1>:f   r78.4<0;1,0>:f    r78.5<0;1,0>:f  
(W)     add (1|M0)               r103.0<1>:f   r78.6<0;1,0>:f    r78.7<0;1,0>:f  
        add (8|M0)               acc7.0<1>:f   r96.0<1;1,0>:f    r97.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   r98.0<1;1,0>:f    acc0.0<1;1,0>:f 
(W)     add (1|M0)               r110.0<1>:f   r93.0<0;1,0>:f    r94.0<0;1,0>:f   {Compacted}
        add (8|M0)               r104.0<1>:f   acc2.0<1;1,0>:f   acc1.0<1;1,0>:f 
(W)     add (1|M0)               r111.0<1>:f   r95.0<0;1,0>:f    r95.1<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r112.0<1>:f   r95.2<0;1,0>:f    r95.3<0;1,0>:f  
(W)     add (1|M0)               r101.0<1>:f   r89.0<0;1,0>:f    r90.0<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r100.0<1>:f   r87.0<0;1,0>:f    r88.0<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r109.0<1>:f   r91.0<0;1,0>:f    r92.0<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r119.0<1>:f   r95.4<0;1,0>:f    r95.5<0;1,0>:f  
(W)     add (1|M0)               r120.0<1>:f   r95.6<0;1,0>:f    r95.7<0;1,0>:f  
        add (8|M0)               acc1.0<1>:f   acc3.0<1;1,0>:f   acc4.0<1;1,0>:f 
        add (8|M0)               acc2.0<1>:f   acc5.0<1;1,0>:f   acc6.0<1;1,0>:f 
(W)     add (1|M0)               r114.0<1>:f   r102.0<0;1,0>:f   r103.0<0;1,0>:f  {Compacted}
        add (8|M0)               r121.0<1>:f   acc7.0<1;1,0>:f   acc0.0<1;1,0>:f 
(W)     add (1|M0)               r115.0<1>:f   r104.0<0;1,0>:f   r104.1<0;1,0>:f  {Compacted}
(W)     add (1|M0)               r116.0<1>:f   r104.2<0;1,0>:f   r104.3<0;1,0>:f 
(W)     add (1|M0)               r118.0<1>:f   r111.0<0;1,0>:f   r112.0<0;1,0>:f  {Compacted}
(W)     add (1|M0)               r113.0<1>:f   r100.0<0;1,0>:f   r101.0<0;1,0>:f  {Compacted,F@7}
(W)     add (1|M0)               r117.0<1>:f   r109.0<0;1,0>:f   r110.0<0;1,0>:f  {Compacted,F@7}
(W)     add (1|M0)               r124.0<1>:f   r104.4<0;1,0>:f   r104.5<0;1,0>:f 
(W)     add (1|M0)               r125.0<1>:f   r104.6<0;1,0>:f   r104.7<0;1,0>:f 
(W)     add (1|M0)               r128.0<1>:f   r119.0<0;1,0>:f   r120.0<0;1,0>:f  {Compacted}
        add (8|M0)               r126.0<1>:f   acc1.0<1;1,0>:f   acc2.0<1;1,0>:f 
(W)     add (1|M0)               r129.0<1>:f   r121.0<0;1,0>:f   r121.1<0;1,0>:f  {Compacted,F@7}
(W)     add (1|M0)               r130.0<1>:f   r121.2<0;1,0>:f   r121.3<0;1,0>:f 
(W)     add (1|M0)               r123.0<1>:f   r115.0<0;1,0>:f   r116.0<0;1,0>:f  {Compacted,F@7}
(W)     add (1|M0)               r122.0<1>:f   r113.0<0;1,0>:f   r114.0<0;1,0>:f  {Compacted,F@7}
(W)     add (1|M0)               r127.0<1>:f   r117.0<0;1,0>:f   r118.0<0;1,0>:f  {Compacted,F@7}
(W)     add (1|M0)               r137.0<1>:f   r121.4<0;1,0>:f   r121.5<0;1,0>:f 
(W)     add (1|M0)               r138.0<1>:f   r121.6<0;1,0>:f   r121.7<0;1,0>:f 
(W)     add (1|M0)               r132.0<1>:f   r124.0<0;1,0>:f   r125.0<0;1,0>:f  {Compacted,F@7}
(W)     add (1|M0)               r133.0<1>:f   r126.0<0;1,0>:f   r126.1<0;1,0>:f  {Compacted,F@7}
(W)     add (1|M0)               r134.0<1>:f   r126.2<0;1,0>:f   r126.3<0;1,0>:f 
(W)     add (1|M0)               r136.0<1>:f   r129.0<0;1,0>:f   r130.0<0;1,0>:f  {Compacted,F@7}
(W)     add (1|M0)               r131.0<1>:f   r122.0<0;1,0>:f   r123.0<0;1,0>:f  {Compacted,F@7}
(W)     add (1|M0)               r135.0<1>:f   r127.0<0;1,0>:f   r128.0<0;1,0>:f  {Compacted,F@7}
(W)     add (1|M0)               r141.0<1>:f   r126.4<0;1,0>:f   r126.5<0;1,0>:f 
(W)     add (1|M0)               r142.0<1>:f   r126.6<0;1,0>:f   r126.7<0;1,0>:f 
(W)     add (1|M0)               r144.0<1>:f   r137.0<0;1,0>:f   r138.0<0;1,0>:f  {Compacted,F@7}
(W)     add (1|M0)               r140.0<1>:f   r133.0<0;1,0>:f   r134.0<0;1,0>:f  {Compacted,F@7}
(W)     add (1|M0)               r139.0<1>:f   r131.0<0;1,0>:f   r132.0<0;1,0>:f  {Compacted,F@6}
(W)     add (1|M0)               r143.0<1>:f   r135.0<0;1,0>:f   r136.0<0;1,0>:f  {Compacted,F@6}
(W)     add (1|M0)               r146.0<1>:f   r141.0<0;1,0>:f   r142.0<0;1,0>:f  {Compacted,F@5}
        mul (8|M0)               r150.0<1>:f   r31.0<1;1,0>:f    -1.442695e+00:f               {$9.dst}
        mul (8|M0)               r151.0<1>:f   r32.0<1;1,0>:f    -1.442695e+00:f              
(W)     add (1|M0)               r145.0<1>:f   r139.0<0;1,0>:f   r140.0<0;1,0>:f  {Compacted,F@5}
(W)     add (1|M0)               r149.0<1>:f   r143.0<0;1,0>:f   r144.0<0;1,0>:f  {Compacted,F@5}
        mul (8|M0)               r152.0<1>:f   r33.0<1;1,0>:f    -1.442695e+00:f              
        mul (8|M0)               r153.0<1>:f   r34.0<1;1,0>:f    -1.442695e+00:f              
        mul (8|M0)               r157.0<1>:f   r36.0<1;1,0>:f    -1.442695e+00:f               {$11.dst}
(W)     add (1|M0)               r155.0<1>:f   r145.0<0;1,0>:f   r146.0<0;1,0>:f  {Compacted,F@5}
        sync.nop                             null                             {Compacted,$12.dst}
(W)     mad (1|M0)               r156.0<1>:f   r35.0<0;0>:f      r148.0<0;0>:f     r149.0<0>:f      {Compacted,F@5}
        mul (8|M0)               r158.0<1>:f   r37.0<1;1,0>:f    -1.442695e+00:f              
        mul (8|M0)               r159.0<1>:f   r38.0<1;1,0>:f    -1.442695e+00:f              
        mul (8|M0)               r160.0<1>:f   r39.0<1;1,0>:f    -1.442695e+00:f              
        math.exp (8|M0)          r161.0<1>:f   r150.0<1;1,0>:f                  {$14}
        math.exp (8|M0)          r162.0<1>:f   r151.0<1;1,0>:f                  {$15}
(W)     mad (1|M0)               r165.0<1>:f   r35.0<0;0>:f      r148.0<0;0>:f     r155.0<0>:f      {Compacted,F@5}
        math.exp (8|M0)          r163.0<1>:f   r152.0<1;1,0>:f                  {$0}
        math.exp (8|M0)          r164.0<1>:f   r153.0<1;1,0>:f                  {$1}
(W)     math.rsqt (1|M0)         r154.5<1>:f   r156.0<0;1,0>:f                  {@5,$2}
        math.exp (8|M0)          r166.0<1>:f   r157.0<1;1,0>:f                  {$3}
        math.exp (8|M0)          r167.0<1>:f   r158.0<1;1,0>:f                  {@4,$4}
        add (8|M0)               r161.0<1>:f   r161.0<1;1,0>:f   1.0:f               {Compacted,$14.dst}
        math.exp (8|M0)          r168.0<1>:f   r159.0<1;1,0>:f                  {@4,$5}
        add (8|M0)               r162.0<1>:f   r162.0<1;1,0>:f   1.0:f               {Compacted,$15.dst}
        math.exp (8|M0)          r169.0<1>:f   r160.0<1;1,0>:f                  {@4,$6}
        add (8|M0)               r163.0<1>:f   r163.0<1;1,0>:f   1.0:f               {Compacted,$0.dst}
(W)     math.rsqt (1|M0)         r154.4<1>:f   r165.0<0;1,0>:f                  {@4,$7}
        add (8|M0)               r164.0<1>:f   r164.0<1;1,0>:f   1.0:f               {Compacted,$1.dst}
        add (8|M0)               r90.0<1>:d    r40.0<1;1,0>:d    128:w               {Compacted}
        add (8|M0)               r91.0<1>:d    r40.0<1;1,0>:d    256:w               {Compacted}
        add (8|M0)               r40.0<1>:d    r40.0<1;1,0>:d    384:w               {Compacted,$13.src}
        sync.nop                             null                             {Compacted,$7.dst}
        mul (8|M0)               acc0.0<1>:f   r16.0<1;1,0>:f    r154.5<0;1,0>:f  {Compacted,$2.dst}
        mul (8|M0)               acc1.0<1>:f   r17.0<1;1,0>:f    r154.5<0;1,0>:f  {Compacted}
        mul (8|M0)               acc2.0<1>:f   r18.0<1;1,0>:f    r154.5<0;1,0>:f  {Compacted}
        mul (8|M0)               acc3.0<1>:f   r19.0<1;1,0>:f    r154.5<0;1,0>:f  {Compacted}
        add (8|M0)               r166.0<1>:f   r166.0<1;1,0>:f   1.0:f               {Compacted,$3.dst}
        add (8|M0)               r167.0<1>:f   r167.0<1;1,0>:f   1.0:f               {Compacted,$4.dst}
        math.inv (8|M0)          r3.0<1>:f     r161.0<1;1,0>:f                  {@7,$8}
        add (8|M0)               r168.0<1>:f   r168.0<1;1,0>:f   1.0:f               {Compacted,$5.dst}
        math.inv (8|M0)          r4.0<1>:f     r162.0<1;1,0>:f                  {@7,$9}
        add (8|M0)               r169.0<1>:f   r169.0<1;1,0>:f   1.0:f               {Compacted,$6.dst}
        math.inv (8|M0)          r5.0<1>:f     r163.0<1;1,0>:f                  {@7,$10}
        sync.nop                             null                             {Compacted,I@3}
        send.ugm (8|M0)          r175     r90     null:0  a0.0        0x22403500           {ExBSO,$11} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        math.inv (8|M0)          r6.0<1>:f     r164.0<1;1,0>:f                  {@7,$12}
        sync.nop                             null                             {Compacted,I@2}
        send.ugm (8|M0)          r179     r91     null:0  a0.0        0x22403500           {ExBSO,$14} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,I@1}
        send.ugm (8|M0)          r183     r40     null:0  a0.0        0x22403500           {ExBSO,$15} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        mul (8|M0)               acc4.0<1>:f   r21.0<1;1,0>:f    r154.4<0;1,0>:f  {Compacted}
        mul (8|M0)               acc5.0<1>:f   r22.0<1;1,0>:f    r154.4<0;1,0>:f  {Compacted}
        mul (8|M0)               acc6.0<1>:f   r23.0<1;1,0>:f    r154.4<0;1,0>:f  {Compacted}
        mul (8|M0)               acc7.0<1>:f   r24.0<1;1,0>:f    r154.4<0;1,0>:f  {Compacted}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r41.0<1;1,0>:f   {Compacted,$13.dst}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r42.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r43.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc3.0<1>:f   acc3.0<1;1,0>:f   r44.0<1;1,0>:f   {Compacted}
        math.inv (8|M0)          r12.0<1>:f    r166.0<1;1,0>:f                  {$0}
        math.inv (8|M0)          r13.0<1>:f    r167.0<1;1,0>:f                  {@7,$1}
        mul (8|M0)               acc4.0<1>:f   acc4.0<1;1,0>:f   r41.0<1;1,0>:f   {Compacted}
        math.inv (8|M0)          r14.0<1>:f    r168.0<1;1,0>:f                  {@7,$2}
        mul (8|M0)               acc5.0<1>:f   acc5.0<1;1,0>:f   r42.0<1;1,0>:f   {Compacted}
        math.inv (8|M0)          r15.0<1>:f    r169.0<1;1,0>:f                  {@7,$3}
        mul (8|M0)               acc6.0<1>:f   acc6.0<1;1,0>:f   r43.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc7.0<1>:f   acc7.0<1;1,0>:f   r44.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,$8.dst}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r4.0<1;1,0>:f    {Compacted,$9.dst}
        mul (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r5.0<1;1,0>:f    {Compacted,$10.dst}
        mul (8|M0)               acc3.0<1>:f   acc3.0<1;1,0>:f   r6.0<1;1,0>:f    {Compacted,$12.dst}
        mul (8|M0)               r16.0<1>:f    acc4.0<1;1,0>:f   r12.0<1;1,0>:f   {Compacted,$0.dst}
        mul (8|M0)               r17.0<1>:f    acc5.0<1;1,0>:f   r13.0<1;1,0>:f   {Compacted,$1.dst}
        mul (8|M0)               acc6.0<1>:f   acc6.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted,$2.dst}
        mul (8|M0)               acc7.0<1>:f   acc7.0<1;1,0>:f   r15.0<1;1,0>:f   {Compacted,$3.dst}
(f1.0)  sel (8|M0)               r20.0<1>:f    acc0.0<1;1,0>:f   0.0:f              
(f1.0)  sel (8|M0)               r21.0<1>:f    acc1.0<1;1,0>:f   0.0:f              
(f1.0)  sel (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   0.0:f              
(f1.0)  sel (8|M0)               acc3.0<1>:f   acc3.0<1;1,0>:f   0.0:f              
        sel (8|M0)    (ge)f0.0   r24.0<1>:f    (abs)r16.0<1;1,0>:f  (abs)r17.0<1;1,0>:f {Compacted,F@7}
        sel (8|M0)    (ge)f0.0   acc5.0<1>:f   (abs)acc6.0<1;1,0>:f  (abs)acc7.0<1;1,0>:f
        sel (8|M0)    (ge)f0.0   r27.0<1>:f    (abs)r20.0<1;1,0>:f  (abs)r21.0<1;1,0>:f {Compacted,F@5}
(W)     mov (1|M0)               r65.0<1>:w    2:w                              
        sel (8|M0)    (ge)f0.0   acc4.0<1>:f   (abs)acc2.0<1;1,0>:f  (abs)acc3.0<1;1,0>:f
(W)     shl (1|M0)               r74.0<1>:d    r2.2<0;1,0>:d     2:w               {Compacted}
        sel (8|M0)    (ge)f0.0   r26.0<1>:f    r24.0<1;1,0>:f    acc5.0<1;1,0>:f  {F@4}
(W)     shl (1|M0)               r76.0<1>:d    r154.0<0;1,0>:d   4:w               {Compacted}
(W&f1.0) sel (1|M0)              r75.0<2>:b    r65.0<0;1,0>:w    1:w               {I@3}
        sel (8|M0)    (ge)f0.0   r29.0<1>:f    r27.0<1;1,0>:f    acc4.0<1;1,0>:f  {F@3}
(W)     shr (1|M0)               r89.0<1>:ud   r154.1<0;1,0>:ud  3:w              
(W)     mov (4|M0)               r30.0<1>:ud   r26.4<1;1,0>:ud                  {F@2}
(W)     mul (1|M0)               acc0.0<1>:d   r154.3<0;1,0>:d   r74.0<0;1,0>:uw  {Compacted,I@5}
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r75.0<0;1,0>:ub   r174.0<1;1,0>:ud {I@4}
(W)     mov (4|M0)               r31.0<1>:ud   r29.4<1;1,0>:ud                  {F@1}
(W)     and (1|M0)               r93.0<1>:d    r76.0<0;1,0>:d    48:w               {Compacted}
(W)     sel (4|M0)    (ge)f0.0   r32.0<1>:f    r26.0<1;1,0>:f    r30.0<1;1,0>:f   {I@5}
(W)     mach (1|M0)              r92.0<1>:d    r154.3<0;1,0>:d   r74.0<0;1,0>:d   {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r89.0<0;1,0>:d    r74.0<0;1,0>:uw  {Compacted}
(W)     sel (4|M0)    (ge)f0.0   r33.0<1>:f    r29.0<1;1,0>:f    r31.0<1;1,0>:f   {I@4}
(W)     mov (2|M0)               r34.0<1>:ud   r32.2<1;1,0>:ud                  {F@2}
(W)     mach (1|M0)              r217.0<1>:d   r89.0<0;1,0>:d    r74.0<0;1,0>:d   {Compacted}
(W)     add (1|M0)               r154.7<1>:d   r92.0<0;1,0>:d    r93.0<0;1,0>:d   {Compacted,I@4}
(W)     mov (2|M0)               r35.0<1>:ud   r33.2<1;1,0>:ud                  {F@1}
(W)     sel (2|M0)    (ge)f0.0   r36.0<1>:f    r32.0<1;1,0>:f    r34.0<1;1,0>:f   {I@4}
(W)     sel (2|M0)    (ge)f0.0   r37.0<1>:f    r33.0<1;1,0>:f    r35.0<1;1,0>:f   {I@1}
(W)     sel (1|M0)    (ge)f0.0   r217.1<1>:f   r36.0<0;1,0>:f    r36.1<0;1,0>:f   {F@2}
(W)     sel (1|M0)    (ge)f0.0   r217.2<1>:f   r37.0<0;1,0>:f    r37.1<0;1,0>:f   {F@2}
(W)     math.inv (1|M0)          r38.0<1>:f    r217.1<0;1,0>:f                  {@2,$4}
(W)     cmp (1|M0)    (gt)f1.1   null<1>:f     r217.1<0;1,0>:f   0.0:f              
(W)     math.inv (1|M0)          r39.0<1>:f    r217.2<0;1,0>:f                  {@2,$5}
(W)     cmp (1|M0)    (gt)f0.1   null<1>:f     r217.2<0;1,0>:f   0.0:f              
(W)     mul (1|M0)               r41.0<1>:f    r38.0<0;1,0>:f    32767.0:f               {$4.dst}
(W)     mul (1|M0)               r42.0<1>:f    r39.0<0;1,0>:f    32767.0:f               {$5.dst}
(W&f1.1) sel (1|M0)              r43.0<1>:f    r41.0<0;1,0>:f    0.0:f               {F@2}
(W&f0.1) sel (1|M0)              r44.0<1>:f    r42.0<0;1,0>:f    0.0:f               {F@2}
        cmp (8|M0)    (eq)f0.1   null<1>:w     r7.0<1;1,0>:w     0:w               {F@1}
        mul (8|M0)               acc0.0<1>:f   acc6.0<1;1,0>:f   r43.0<0;1,0>:f   {Compacted}
        mul (8|M0)               acc1.0<1>:f   acc7.0<1;1,0>:f   r43.0<0;1,0>:f   {Compacted}
        mul (8|M0)               acc4.0<1>:f   r16.0<1;1,0>:f    r43.0<0;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r44.0<0;1,0>:f   {Compacted}
        mul (8|M0)               acc3.0<1>:f   acc3.0<1;1,0>:f   r44.0<0;1,0>:f   {Compacted}
        mul (8|M0)               acc5.0<1>:f   r20.0<1;1,0>:f    r44.0<0;1,0>:f   {Compacted}
        mul (8|M0)               acc6.0<1>:f   r17.0<1;1,0>:f    r43.0<0;1,0>:f   {Compacted}
        mul (8|M0)               acc7.0<1>:f   r21.0<1;1,0>:f    r44.0<0;1,0>:f   {Compacted}
        rnde (8|M0)              r51.0<1>:f    acc0.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r55.0<1>:f    acc2.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r52.0<1>:f    acc1.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r56.0<1>:f    acc3.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r57.0<1>:f    acc4.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r61.0<1>:f    acc5.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r58.0<1>:f    acc6.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r62.0<1>:f    acc7.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r59.0<1>:d    r51.0<1;1,0>:f                   {Compacted,F@7}
        mov (8|M0)               r63.0<1>:d    r55.0<1;1,0>:f                   {Compacted,F@7}
        mov (8|M0)               r60.0<1>:d    r52.0<1;1,0>:f                   {Compacted,F@6}
        mov (8|M0)               r64.0<1>:d    r56.0<1;1,0>:f                   {Compacted,F@5}
        mov (8|M0)               r66.0<1>:d    r57.0<1;1,0>:f                   {Compacted,F@4}
        mov (8|M0)               r70.0<1>:d    r61.0<1;1,0>:f                   {Compacted,F@3}
        mov (8|M0)               r67.0<1>:d    r58.0<1;1,0>:f                   {Compacted,F@2}
        mov (8|M0)               r71.0<1>:d    r62.0<1;1,0>:f                   {Compacted,F@1}
        shr (8|M0)               r68.0<1>:ud   r59.0<1;1,0>:ud   8:w               {I@7}
        shr (8|M0)               r72.0<1>:ud   r63.0<1;1,0>:ud   8:w               {I@7}
        shr (8|M0)               r69.0<1>:ud   r60.0<1;1,0>:ud   8:w               {I@7}
        shr (8|M0)               r73.0<1>:ud   r64.0<1;1,0>:ud   8:w               {I@7}
        shr (8|M0)               r77.0<1>:ud   r66.0<1;1,0>:ud   8:w               {I@7}
        shr (8|M0)               r83.0<1>:ud   r70.0<1;1,0>:ud   8:w               {I@7}
        shr (8|M0)               r78.0<1>:ud   r67.0<1;1,0>:ud   8:w               {I@7}
        shr (8|M0)               r84.0<1>:ud   r71.0<1;1,0>:ud   8:w               {I@7}
        mov (8|M0)               r81.0<4>:b    r59.0<1;1,0>:d                  
        mov (8|M0)               r87.0<4>:b    r63.0<1;1,0>:d                  
        mov (8|M0)               r79.0<4>:b    r68.0<1;1,0>:d                   {I@7}
        mov (8|M0)               r85.0<4>:b    r72.0<1;1,0>:d                   {I@7}
        mov (8|M0)               r82.0<4>:b    r60.0<1;1,0>:d                  
        mov (8|M0)               r88.0<4>:b    r64.0<1;1,0>:d                  
        mov (8|M0)               r80.0<4>:b    r69.0<1;1,0>:d                  
        mov (8|M0)               r86.0<4>:b    r73.0<1;1,0>:d                  
        mov (8|M0)               r95.0<4>:b    r66.0<1;1,0>:d                  
        mov (8|M0)               r97.0<4>:b    r70.0<1;1,0>:d                  
        mov (8|M0)               r94.0<4>:b    r77.0<1;1,0>:d                  
        mov (8|M0)               r96.0<4>:b    r83.0<1;1,0>:d                  
        mov (8|M0)               r95.1<4>:b    r67.0<1;1,0>:d                  
        mov (8|M0)               r97.1<4>:b    r71.0<1;1,0>:d                  
        mov (8|M0)               r94.1<4>:b    r78.0<1;1,0>:d                  
        mov (8|M0)               r96.1<4>:b    r84.0<1;1,0>:d                  
        mov (8|M0)               r95.2<4>:b    r81.0<4;1,0>:b                  
        mov (8|M0)               r97.2<4>:b    r87.0<4;1,0>:b                  
        mov (8|M0)               r94.2<4>:b    r79.0<4;1,0>:b                  
        mov (8|M0)               r96.2<4>:b    r85.0<4;1,0>:b                  
        mov (8|M0)               r95.3<4>:b    r82.0<4;1,0>:b                  
        mov (8|M0)               r97.3<4>:b    r88.0<4;1,0>:b                  
        mov (8|M0)               r94.3<4>:b    r80.0<4;1,0>:b                  
        mov (8|M0)               r96.3<4>:b    r86.0<4;1,0>:b                  
        mov (8|M0)               r220.0<1>:d   r95.0<1;1,0>:d                   {I@4}
        mov (8|M0)               r221.0<1>:d   r97.0<1;1,0>:d                   {I@4}
        mov (8|M0)               r218.0<1>:d   r94.0<1;1,0>:d                   {I@4}
        mov (8|M0)               r219.0<1>:d   r96.0<1;1,0>:d                   {I@4}
(~f0.0) goto (8|M0)                          L4648                  L4648                
L4520:
(W)     mul (1|M0)               acc0.0<1>:d   r154.6<0;1,0>:d   r154.6<0;1,0>:uw
(f0.1)  sel (8|M0)               acc2.0<1>:f   r217.1<0;1,0>:f   r217.2<0;1,0>:f 
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
(W)     mach (1|M0)              r4.0<1>:d     r154.6<0;1,0>:d   r154.3<0;1,0>:d 
        mul (8|M0)               r3.0<1>:f     acc2.0<1;1,0>:f   3.051851e-05:f              
        add3 (8|M0)              acc0.0<1>:d   r4.0<0;0>:d       r154.1<0;0>:d     r174.0<1>:d      {I@1}
        shl (8|M0)               r5.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r5      r3:1    a0.0        0x22000504           {ExBSO,A@1,$6} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L4648:
        join (8|M0)                          L11392                                
L4664:
(W)     add (1|M0)               r2.0<1>:d     r217.0<0;1,0>:d   r154.6<0;1,0>:d  {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        mul (8|M0)               acc0.0<1>:f   r188.0<1;1,0>:f   r154.4<0;1,0>:f  {Compacted}
        mul (8|M0)               acc1.0<1>:f   r189.0<1;1,0>:f   r154.4<0;1,0>:f  {Compacted}
        mul (8|M0)               acc2.0<1>:f   r190.0<1;1,0>:f   r154.4<0;1,0>:f  {Compacted}
        sync.nop                             null                             {Compacted,$6.src}
(W)     shl (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     7:w               {Compacted,I@2}
        mul (8|M0)               acc3.0<1>:f   r191.0<1;1,0>:f   r154.4<0;1,0>:f  {Compacted}
        mul (8|M0)               acc4.0<1>:f   r203.0<1;1,0>:f   r154.5<0;1,0>:f  {Compacted}
        mul (8|M0)               acc5.0<1>:f   r204.0<1;1,0>:f   r154.5<0;1,0>:f  {Compacted}
        mul (8|M0)               acc6.0<1>:f   r205.0<1;1,0>:f   r154.5<0;1,0>:f  {Compacted}
(W)     add (1|M0)               r4.0<1>:d     r3.0<0;1,0>:d     r154.7<0;1,0>:d  {Compacted,I@1}
        mul (8|M0)               acc7.0<1>:f   r206.0<1;1,0>:f   r154.5<0;1,0>:f  {Compacted}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r175.0<1;1,0>:f  {Compacted,$11.dst}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r176.0<1;1,0>:f  {Compacted}
        mul (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r177.0<1;1,0>:f  {Compacted}
(W)     shl (1|M0)               r5.0<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@1}
        mul (8|M0)               acc3.0<1>:f   acc3.0<1;1,0>:f   r178.0<1;1,0>:f  {Compacted}
        mul (8|M0)               acc4.0<1>:f   acc4.0<1;1,0>:f   r175.0<1;1,0>:f  {Compacted}
        mul (8|M0)               acc5.0<1>:f   acc5.0<1;1,0>:f   r176.0<1;1,0>:f  {Compacted}
        mul (8|M0)               acc6.0<1>:f   acc6.0<1;1,0>:f   r177.0<1;1,0>:f  {Compacted}
(W)     mov (1|M0)               r6.0<1>:f     r5.0<0;1,0>:f                    {Compacted,I@1}
(W)     add (1|M0)               r7.0<1>:d     r5.0<0;1,0>:d     256:w               {Compacted}
        mul (8|M0)               acc7.0<1>:f   acc7.0<1;1,0>:f   r178.0<1;1,0>:f  {Compacted}
(W)     mov (8|M0)               r58.0<1>:f    -inf:f                               {Compacted}
(W)     mov (8|M0)               r61.0<1>:f    -inf:f                               {Compacted}
(W)     send.ugm (1|M0)          null     r6      r218:2  a0.0        0x2200C704           {ExBSO,A@4,$7} // wr:1+2, rd:0; store.ugm.d64x8t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r7      r220:2  a0.0        0x2200C704           {ExBSO,$8} // wr:1+2, rd:0; store.ugm.d64x8t.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.5<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r217.5<1>:d   r154.6<0;1,0>:d   1:w              
        send.ugm (8|M0)          r12      r187    null:0  a0.0        0x22403500           {ExBSO,$9} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r8       r202    null:0  a0.0        0x22403500           {ExBSO,$10} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        mul (8|M0)               r20.0<1>:f    r12.0<1;1,0>:f    -1.442695e+00:f               {$9.dst}
        mul (8|M0)               r21.0<1>:f    r13.0<1;1,0>:f    -1.442695e+00:f              
        mul (8|M0)               r22.0<1>:f    r14.0<1;1,0>:f    -1.442695e+00:f              
        mul (8|M0)               r23.0<1>:f    r15.0<1;1,0>:f    -1.442695e+00:f              
        mul (8|M0)               r16.0<1>:f    r8.0<1;1,0>:f     -1.442695e+00:f               {$10.dst}
        mul (8|M0)               r17.0<1>:f    r9.0<1;1,0>:f     -1.442695e+00:f              
        mul (8|M0)               r18.0<1>:f    r10.0<1;1,0>:f    -1.442695e+00:f              
        mul (8|M0)               r19.0<1>:f    r11.0<1;1,0>:f    -1.442695e+00:f              
        math.exp (8|M0)          r28.0<1>:f    r20.0<1;1,0>:f                   {@7,$12}
        math.exp (8|M0)          r29.0<1>:f    r21.0<1;1,0>:f                   {@7,$13}
        math.exp (8|M0)          r30.0<1>:f    r22.0<1;1,0>:f                   {@6,$0}
        math.exp (8|M0)          r31.0<1>:f    r23.0<1;1,0>:f                   {@5,$1}
        math.exp (8|M0)          r24.0<1>:f    r16.0<1;1,0>:f                   {@4,$2}
        math.exp (8|M0)          r25.0<1>:f    r17.0<1;1,0>:f                   {@3,$3}
        add (8|M0)               r28.0<1>:f    r28.0<1;1,0>:f    1.0:f               {Compacted,$12.dst}
        math.exp (8|M0)          r26.0<1>:f    r18.0<1;1,0>:f                   {@3,$4}
        add (8|M0)               r29.0<1>:f    r29.0<1;1,0>:f    1.0:f               {Compacted,$13.dst}
        math.exp (8|M0)          r27.0<1>:f    r19.0<1;1,0>:f                   {@3,$5}
        add (8|M0)               r30.0<1>:f    r30.0<1;1,0>:f    1.0:f               {Compacted,$0.dst}
        add (8|M0)               r31.0<1>:f    r31.0<1;1,0>:f    1.0:f               {Compacted,$1.dst}
        add (8|M0)               r24.0<1>:f    r24.0<1;1,0>:f    1.0:f               {Compacted,$2.dst}
        add (8|M0)               r25.0<1>:f    r25.0<1;1,0>:f    1.0:f               {Compacted,$3.dst}
        add (8|M0)               r26.0<1>:f    r26.0<1;1,0>:f    1.0:f               {Compacted,$4.dst}
        add (8|M0)               r27.0<1>:f    r27.0<1;1,0>:f    1.0:f               {Compacted,$5.dst}
        math.inv (8|M0)          r44.0<1>:f    r28.0<1;1,0>:f                   {@7,$6}
        math.inv (8|M0)          r45.0<1>:f    r29.0<1;1,0>:f                   {@7,$9}
        math.inv (8|M0)          r46.0<1>:f    r30.0<1;1,0>:f                   {@6,$10}
        math.inv (8|M0)          r47.0<1>:f    r31.0<1;1,0>:f                   {@5,$11}
        math.inv (8|M0)          r36.0<1>:f    r24.0<1;1,0>:f                   {@4,$12}
        math.inv (8|M0)          r37.0<1>:f    r25.0<1;1,0>:f                   {@3,$13}
        mul (8|M0)               r48.0<1>:f    acc0.0<1;1,0>:f   r44.0<1;1,0>:f   {Compacted,$6.dst}
        math.inv (8|M0)          r38.0<1>:f    r26.0<1;1,0>:f                   {@3,$0}
        mul (8|M0)               r49.0<1>:f    acc1.0<1;1,0>:f   r45.0<1;1,0>:f   {Compacted,$9.dst}
        math.inv (8|M0)          r39.0<1>:f    r27.0<1;1,0>:f                   {@3,$1}
        mul (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r46.0<1;1,0>:f   {Compacted,$10.dst}
        mul (8|M0)               acc3.0<1>:f   acc3.0<1;1,0>:f   r47.0<1;1,0>:f   {Compacted,$11.dst}
        mul (8|M0)               r32.0<1>:f    acc4.0<1;1,0>:f   r36.0<1;1,0>:f   {Compacted,$12.dst}
        mul (8|M0)               r33.0<1>:f    acc5.0<1;1,0>:f   r37.0<1;1,0>:f   {Compacted,$13.dst}
        mul (8|M0)               r34.0<1>:f    acc6.0<1;1,0>:f   r38.0<1;1,0>:f   {Compacted,$0.dst}
        mul (8|M0)               r35.0<1>:f    acc7.0<1;1,0>:f   r39.0<1;1,0>:f   {Compacted,$1.dst}
        sel (8|M0)    (ge)f0.0   acc1.0<1>:f   (abs)r48.0<1;1,0>:f  (abs)r49.0<1;1,0>:f {Compacted,F@7}
        sel (8|M0)    (ge)f0.0   acc4.0<1>:f   (abs)acc2.0<1;1,0>:f  (abs)acc3.0<1;1,0>:f
(f1.0)  sel (8|M0)               acc5.0<1>:f   r32.0<1;1,0>:f    0.0:f               {F@6}
(f1.0)  sel (8|M0)               acc6.0<1>:f   r33.0<1;1,0>:f    0.0:f               {F@6}
(f1.0)  sel (8|M0)               acc7.0<1>:f   r34.0<1;1,0>:f    0.0:f               {F@6}
(f1.0)  sel (8|M0)               acc0.0<1>:f   r35.0<1;1,0>:f    0.0:f               {F@6}
        sel (8|M0)    (ge)f0.0   r58.0<1>:f    acc1.0<1;1,0>:f   acc4.0<1;1,0>:f 
        sel (8|M0)    (ge)f0.0   acc4.0<1>:f   (abs)acc5.0<1;1,0>:f  (abs)acc6.0<1;1,0>:f
        sel (8|M0)    (ge)f0.0   acc1.0<1>:f   (abs)acc7.0<1;1,0>:f  (abs)acc0.0<1;1,0>:f
(W)     mov (4|M0)               r62.0<1>:ud   r58.4<1;1,0>:ud                  {F@3}
        sel (8|M0)    (ge)f0.0   r61.0<1>:f    acc4.0<1;1,0>:f   acc1.0<1;1,0>:f 
(W)     sel (4|M0)    (ge)f0.0   r64.0<1>:f    r58.0<1;1,0>:f    r62.0<1;1,0>:f   {I@1}
(W)     mov (4|M0)               r63.0<1>:ud   r61.4<1;1,0>:ud                  {F@2}
(W)     mov (2|M0)               r66.0<1>:ud   r64.2<1;1,0>:ud                  {F@1}
(W)     sel (4|M0)    (ge)f0.0   r65.0<1>:f    r61.0<1;1,0>:f    r63.0<1;1,0>:f   {I@2}
(W)     sel (2|M0)    (ge)f0.0   r68.0<1>:f    r64.0<1;1,0>:f    r66.0<1;1,0>:f   {I@1}
(W)     mov (2|M0)               r67.0<1>:ud   r65.2<1;1,0>:ud                  {F@2}
(W)     sel (1|M0)    (ge)f0.0   r217.3<1>:f   r68.0<0;1,0>:f    r68.1<0;1,0>:f   {F@1}
(W)     sel (2|M0)    (ge)f0.0   r69.0<1>:f    r65.0<1;1,0>:f    r67.0<1;1,0>:f   {I@1}
(W)     cmp (1|M0)    (gt)f1.1   null<1>:f     r217.3<0;1,0>:f   0.0:f               {F@2}
(W)     math.inv (1|M0)          r70.0<1>:f    r217.3<0;1,0>:f                  {$2}
(W)     sel (1|M0)    (ge)f0.0   r217.4<1>:f   r69.0<0;1,0>:f    r69.1<0;1,0>:f   {F@2}
(W)     mov (1|M0)               r72.0<1>:uw   f1.1<0;1,0>:uw                   {Compacted}
(W)     mul (1|M0)               r74.0<1>:f    r70.0<0;1,0>:f    32767.0:f               {$2.dst}
(W)     cmp (1|M0)    (gt)f1.1   null<1>:f     r217.4<0;1,0>:f   0.0:f               {A@1}
(W)     math.inv (1|M0)          r71.0<1>:f    r217.4<0;1,0>:f                  {$3}
(W)     mov (1|M0)               r73.0<1>:uw   f1.1<0;1,0>:uw                   {Compacted}
(W)     mov (1|M0)               f1.1<1>:uw    r72.0<0;1,0>:uw                  {F@1}
(W)     mul (1|M0)               r75.0<1>:f    r71.0<0;1,0>:f    32767.0:f               {$3.dst}
(W&f1.1) sel (1|M0)              r76.0<1>:f    r74.0<0;1,0>:f    0.0:f              
(W)     mov (1|M0)               f1.1<1>:uw    r73.0<0;1,0>:uw                  {A@1}
        mul (8|M0)               acc1.0<1>:f   acc2.0<1;1,0>:f   r76.0<0;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   acc3.0<1;1,0>:f   r76.0<0;1,0>:f   {Compacted}
        mul (8|M0)               acc3.0<1>:f   r48.0<1;1,0>:f    r76.0<0;1,0>:f   {Compacted}
        mul (8|M0)               acc4.0<1>:f   r49.0<1;1,0>:f    r76.0<0;1,0>:f   {Compacted}
(W&f1.1) sel (1|M0)              r77.0<1>:f    r75.0<0;1,0>:f    0.0:f              
        rnde (8|M0)              r84.0<1>:f    acc1.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r85.0<1>:f    acc2.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r90.0<1>:f    acc3.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r91.0<1>:f    acc4.0<1;1,0>:f                  {Compacted,$14.src}
        mul (8|M0)               acc1.0<1>:f   acc7.0<1;1,0>:f   r77.0<0;1,0>:f   {Compacted,F@5}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r77.0<0;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   acc5.0<1;1,0>:f   r77.0<0;1,0>:f   {Compacted}
        mul (8|M0)               acc3.0<1>:f   acc6.0<1;1,0>:f   r77.0<0;1,0>:f   {Compacted}
        mov (8|M0)               r92.0<1>:d    r84.0<1;1,0>:f                   {Compacted,F@7}
        rnde (8|M0)              r88.0<1>:f    acc1.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r89.0<1>:f    acc0.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r94.0<1>:f    acc2.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r95.0<1>:f    acc3.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r93.0<1>:d    r85.0<1;1,0>:f                   {Compacted,F@7}
        mov (8|M0)               r96.0<1>:d    r88.0<1;1,0>:f                   {Compacted,F@4}
        mov (8|M0)               r97.0<1>:d    r89.0<1;1,0>:f                   {Compacted,F@3}
        mov (8|M0)               r98.0<1>:d    r90.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r102.0<1>:d   r94.0<1;1,0>:f                   {Compacted,F@2}
        mov (8|M0)               r99.0<1>:d    r91.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r103.0<1>:d   r95.0<1;1,0>:f                   {Compacted,F@1}
        shr (8|M0)               r100.0<1>:ud  r92.0<1;1,0>:ud   8:w               {I@7}
        shr (8|M0)               r104.0<1>:ud  r96.0<1;1,0>:ud   8:w               {I@7}
        shr (8|M0)               r101.0<1>:ud  r93.0<1;1,0>:ud   8:w              
        shr (8|M0)               r105.0<1>:ud  r97.0<1;1,0>:ud   8:w               {I@7}
        shr (8|M0)               r106.0<1>:ud  r98.0<1;1,0>:ud   8:w               {I@7}
        shr (8|M0)               r112.0<1>:ud  r102.0<1;1,0>:ud  8:w               {I@7}
        shr (8|M0)               r107.0<1>:ud  r99.0<1;1,0>:ud   8:w               {I@7}
        shr (8|M0)               r113.0<1>:ud  r103.0<1;1,0>:ud  8:w               {I@7}
        mov (8|M0)               r110.0<4>:b   r92.0<1;1,0>:d                  
        mov (8|M0)               r116.0<4>:b   r96.0<1;1,0>:d                  
        mov (8|M0)               r108.0<4>:b   r100.0<1;1,0>:d                  {I@7}
        mov (8|M0)               r114.0<4>:b   r104.0<1;1,0>:d                  {I@7}
        mov (8|M0)               r111.0<4>:b   r93.0<1;1,0>:d                  
        mov (8|M0)               r117.0<4>:b   r97.0<1;1,0>:d                  
        mov (8|M0)               r109.0<4>:b   r101.0<1;1,0>:d                 
        mov (8|M0)               r115.0<4>:b   r105.0<1;1,0>:d                 
        mov (8|M0)               r119.0<4>:b   r98.0<1;1,0>:d                  
        mov (8|M0)               r121.0<4>:b   r102.0<1;1,0>:d                 
        mov (8|M0)               r118.0<4>:b   r106.0<1;1,0>:d                 
        mov (8|M0)               r120.0<4>:b   r112.0<1;1,0>:d                 
        mov (8|M0)               r119.1<4>:b   r99.0<1;1,0>:d                  
        mov (8|M0)               r121.1<4>:b   r103.0<1;1,0>:d                 
        mov (8|M0)               r118.1<4>:b   r107.0<1;1,0>:d                 
        mov (8|M0)               r120.1<4>:b   r113.0<1;1,0>:d                 
        mov (8|M0)               r119.2<4>:b   r110.0<4;1,0>:b                 
        mov (8|M0)               r121.2<4>:b   r116.0<4;1,0>:b                 
        mov (8|M0)               r118.2<4>:b   r108.0<4;1,0>:b                 
        mov (8|M0)               r120.2<4>:b   r114.0<4;1,0>:b                 
        mov (8|M0)               r119.3<4>:b   r111.0<4;1,0>:b                 
        mov (8|M0)               r121.3<4>:b   r117.0<4;1,0>:b                 
        mov (8|M0)               r118.3<4>:b   r109.0<4;1,0>:b                 
        mov (8|M0)               r120.3<4>:b   r115.0<4;1,0>:b                 
        mov (8|M0)               r224.0<1>:f   r119.0<1;1,0>:f                  {Compacted,A@4}
        mov (8|M0)               r225.0<1>:f   r121.0<1;1,0>:f                  {Compacted,I@3}
        mov (8|M0)               r222.0<1>:f   r118.0<1;1,0>:f                  {Compacted,I@2}
        mov (8|M0)               r223.0<1>:f   r120.0<1;1,0>:f                  {Compacted,I@1}
(~f0.0) goto (8|M0)                          L6864                  L6864                
L6736:
(W)     mul (1|M0)               acc0.0<1>:d   r217.5<0;1,0>:d   r154.6<0;1,0>:uw
(f0.1)  sel (8|M0)               acc2.0<1>:f   r217.3<0;1,0>:f   r217.4<0;1,0>:f 
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
(W)     mach (1|M0)              r4.0<1>:d     r217.5<0;1,0>:d   r154.3<0;1,0>:d 
        mul (8|M0)               r3.0<1>:f     acc2.0<1;1,0>:f   3.051851e-05:f              
        add3 (8|M0)              acc0.0<1>:d   r4.0<0;0>:d       r154.1<0;0>:d     r174.0<1>:d      {I@1}
        shl (8|M0)               r5.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r5      r3:1    a0.0        0x22000504           {ExBSO,A@1,$4} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L6864:
        join (8|M0)                          L11392                                
L6880:
(W)     add3 (1|M0)              r2.0<1>:d     r217.0<0;0>:d     r154.6<0;0>:d     1:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        mul (8|M0)               acc0.0<1>:f   r193.0<1;1,0>:f   r154.4<0;1,0>:f  {Compacted}
        mul (8|M0)               acc1.0<1>:f   r194.0<1;1,0>:f   r154.4<0;1,0>:f  {Compacted}
        mul (8|M0)               acc2.0<1>:f   r195.0<1;1,0>:f   r154.4<0;1,0>:f  {Compacted}
        sync.nop                             null                             {Compacted,$4.src}
(W)     shl (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     7:w               {Compacted,I@2}
        mul (8|M0)               acc3.0<1>:f   r196.0<1;1,0>:f   r154.4<0;1,0>:f  {Compacted}
        mul (8|M0)               acc4.0<1>:f   r208.0<1;1,0>:f   r154.5<0;1,0>:f  {Compacted}
        mul (8|M0)               acc5.0<1>:f   r209.0<1;1,0>:f   r154.5<0;1,0>:f  {Compacted}
        mul (8|M0)               acc6.0<1>:f   r210.0<1;1,0>:f   r154.5<0;1,0>:f  {Compacted}
(W)     add (1|M0)               r4.0<1>:d     r3.0<0;1,0>:d     r154.7<0;1,0>:d  {Compacted,I@1}
        mul (8|M0)               acc7.0<1>:f   r211.0<1;1,0>:f   r154.5<0;1,0>:f  {Compacted}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r179.0<1;1,0>:f  {Compacted,$14.dst}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r180.0<1;1,0>:f  {Compacted}
        mul (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r181.0<1;1,0>:f  {Compacted}
(W)     shl (1|M0)               r5.0<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@1}
        mul (8|M0)               acc3.0<1>:f   acc3.0<1;1,0>:f   r182.0<1;1,0>:f  {Compacted}
        mul (8|M0)               acc4.0<1>:f   acc4.0<1;1,0>:f   r179.0<1;1,0>:f  {Compacted}
        mul (8|M0)               acc5.0<1>:f   acc5.0<1;1,0>:f   r180.0<1;1,0>:f  {Compacted}
        mul (8|M0)               acc6.0<1>:f   acc6.0<1;1,0>:f   r181.0<1;1,0>:f  {Compacted}
        sync.nop                             null                             {Compacted,$7.src}
(W)     mov (1|M0)               r6.0<1>:f     r5.0<0;1,0>:f                    {Compacted,I@1}
(W)     add (1|M0)               r7.0<1>:d     r5.0<0;1,0>:d     256:w               {Compacted,$8.src}
        mul (8|M0)               acc7.0<1>:f   acc7.0<1;1,0>:f   r182.0<1;1,0>:f  {Compacted}
(W)     mov (8|M0)               r58.0<1>:f    -inf:f                               {Compacted}
(W)     mov (8|M0)               r61.0<1>:f    -inf:f                               {Compacted}
(W)     send.ugm (1|M0)          null     r6      r222:2  a0.0        0x2200C704           {ExBSO,A@4,$5} // wr:1+2, rd:0; store.ugm.d64x8t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r7      r224:2  a0.0        0x2200C704           {ExBSO,$6} // wr:1+2, rd:0; store.ugm.d64x8t.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.5<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r230.0<1>:d   r154.6<0;1,0>:d   2:w               {Compacted}
        send.ugm (8|M0)          r12      r192    null:0  a0.0        0x22403500           {ExBSO,$9} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r8       r207    null:0  a0.0        0x22403500           {ExBSO,$10} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        mul (8|M0)               r20.0<1>:f    r12.0<1;1,0>:f    -1.442695e+00:f               {$9.dst}
        mul (8|M0)               r21.0<1>:f    r13.0<1;1,0>:f    -1.442695e+00:f              
        mul (8|M0)               r22.0<1>:f    r14.0<1;1,0>:f    -1.442695e+00:f              
        mul (8|M0)               r23.0<1>:f    r15.0<1;1,0>:f    -1.442695e+00:f              
        mul (8|M0)               r16.0<1>:f    r8.0<1;1,0>:f     -1.442695e+00:f               {$10.dst}
        mul (8|M0)               r17.0<1>:f    r9.0<1;1,0>:f     -1.442695e+00:f              
        mul (8|M0)               r18.0<1>:f    r10.0<1;1,0>:f    -1.442695e+00:f              
        mul (8|M0)               r19.0<1>:f    r11.0<1;1,0>:f    -1.442695e+00:f              
        math.exp (8|M0)          r28.0<1>:f    r20.0<1;1,0>:f                   {@7,$11}
        math.exp (8|M0)          r29.0<1>:f    r21.0<1;1,0>:f                   {@7,$12}
        math.exp (8|M0)          r30.0<1>:f    r22.0<1;1,0>:f                   {@6,$13}
        math.exp (8|M0)          r31.0<1>:f    r23.0<1;1,0>:f                   {@5,$0}
        math.exp (8|M0)          r24.0<1>:f    r16.0<1;1,0>:f                   {@4,$1}
        math.exp (8|M0)          r25.0<1>:f    r17.0<1;1,0>:f                   {@3,$2}
        add (8|M0)               r28.0<1>:f    r28.0<1;1,0>:f    1.0:f               {Compacted,$11.dst}
        math.exp (8|M0)          r26.0<1>:f    r18.0<1;1,0>:f                   {@3,$3}
        add (8|M0)               r29.0<1>:f    r29.0<1;1,0>:f    1.0:f               {Compacted,$12.dst}
        math.exp (8|M0)          r27.0<1>:f    r19.0<1;1,0>:f                   {@3,$4}
        add (8|M0)               r30.0<1>:f    r30.0<1;1,0>:f    1.0:f               {Compacted,$13.dst}
        add (8|M0)               r31.0<1>:f    r31.0<1;1,0>:f    1.0:f               {Compacted,$0.dst}
        add (8|M0)               r24.0<1>:f    r24.0<1;1,0>:f    1.0:f               {Compacted,$1.dst}
        add (8|M0)               r25.0<1>:f    r25.0<1;1,0>:f    1.0:f               {Compacted,$2.dst}
        add (8|M0)               r26.0<1>:f    r26.0<1;1,0>:f    1.0:f               {Compacted,$3.dst}
        add (8|M0)               r27.0<1>:f    r27.0<1;1,0>:f    1.0:f               {Compacted,$4.dst}
        math.inv (8|M0)          r44.0<1>:f    r28.0<1;1,0>:f                   {@7,$7}
        math.inv (8|M0)          r45.0<1>:f    r29.0<1;1,0>:f                   {@7,$8}
        math.inv (8|M0)          r46.0<1>:f    r30.0<1;1,0>:f                   {@6,$9}
        math.inv (8|M0)          r47.0<1>:f    r31.0<1;1,0>:f                   {@5,$10}
        math.inv (8|M0)          r36.0<1>:f    r24.0<1;1,0>:f                   {@4,$11}
        math.inv (8|M0)          r37.0<1>:f    r25.0<1;1,0>:f                   {@3,$12}
        mul (8|M0)               r48.0<1>:f    acc0.0<1;1,0>:f   r44.0<1;1,0>:f   {Compacted,$7.dst}
        math.inv (8|M0)          r38.0<1>:f    r26.0<1;1,0>:f                   {@3,$13}
        mul (8|M0)               r49.0<1>:f    acc1.0<1;1,0>:f   r45.0<1;1,0>:f   {Compacted,$8.dst}
        math.inv (8|M0)          r39.0<1>:f    r27.0<1;1,0>:f                   {@3,$14}
        mul (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r46.0<1;1,0>:f   {Compacted,$9.dst}
        mul (8|M0)               acc3.0<1>:f   acc3.0<1;1,0>:f   r47.0<1;1,0>:f   {Compacted,$10.dst}
        mul (8|M0)               r32.0<1>:f    acc4.0<1;1,0>:f   r36.0<1;1,0>:f   {Compacted,$11.dst}
        mul (8|M0)               r33.0<1>:f    acc5.0<1;1,0>:f   r37.0<1;1,0>:f   {Compacted,$12.dst}
        mul (8|M0)               r34.0<1>:f    acc6.0<1;1,0>:f   r38.0<1;1,0>:f   {Compacted,$13.dst}
        mul (8|M0)               r35.0<1>:f    acc7.0<1;1,0>:f   r39.0<1;1,0>:f   {Compacted,$14.dst}
        sel (8|M0)    (ge)f0.0   acc1.0<1>:f   (abs)r48.0<1;1,0>:f  (abs)r49.0<1;1,0>:f {Compacted,F@7}
        sel (8|M0)    (ge)f0.0   acc4.0<1>:f   (abs)acc2.0<1;1,0>:f  (abs)acc3.0<1;1,0>:f
(f1.0)  sel (8|M0)               acc5.0<1>:f   r32.0<1;1,0>:f    0.0:f               {F@6}
(f1.0)  sel (8|M0)               acc6.0<1>:f   r33.0<1;1,0>:f    0.0:f               {F@6}
(f1.0)  sel (8|M0)               acc7.0<1>:f   r34.0<1;1,0>:f    0.0:f               {F@6}
(f1.0)  sel (8|M0)               acc0.0<1>:f   r35.0<1;1,0>:f    0.0:f               {F@6}
        sel (8|M0)    (ge)f0.0   r58.0<1>:f    acc1.0<1;1,0>:f   acc4.0<1;1,0>:f 
        sel (8|M0)    (ge)f0.0   acc4.0<1>:f   (abs)acc5.0<1;1,0>:f  (abs)acc6.0<1;1,0>:f
        sel (8|M0)    (ge)f0.0   acc1.0<1>:f   (abs)acc7.0<1;1,0>:f  (abs)acc0.0<1;1,0>:f
(W)     mov (4|M0)               r62.0<1>:ud   r58.4<1;1,0>:ud                  {F@3}
        sel (8|M0)    (ge)f0.0   r61.0<1>:f    acc4.0<1;1,0>:f   acc1.0<1;1,0>:f 
(W)     sel (4|M0)    (ge)f0.0   r64.0<1>:f    r58.0<1;1,0>:f    r62.0<1;1,0>:f   {I@1}
(W)     mov (4|M0)               r63.0<1>:ud   r61.4<1;1,0>:ud                  {F@2}
(W)     mov (2|M0)               r66.0<1>:ud   r64.2<1;1,0>:ud                  {F@1}
(W)     sel (4|M0)    (ge)f0.0   r65.0<1>:f    r61.0<1;1,0>:f    r63.0<1;1,0>:f   {I@2}
(W)     sel (2|M0)    (ge)f0.0   r68.0<1>:f    r64.0<1;1,0>:f    r66.0<1;1,0>:f   {I@1}
(W)     mov (2|M0)               r67.0<1>:ud   r65.2<1;1,0>:ud                  {F@2}
(W)     sel (1|M0)    (ge)f0.0   r217.6<1>:f   r68.0<0;1,0>:f    r68.1<0;1,0>:f   {F@1}
(W)     sel (2|M0)    (ge)f0.0   r69.0<1>:f    r65.0<1;1,0>:f    r67.0<1;1,0>:f   {I@1}
(W)     cmp (1|M0)    (gt)f1.1   null<1>:f     r217.6<0;1,0>:f   0.0:f               {F@2}
(W)     math.inv (1|M0)          r70.0<1>:f    r217.6<0;1,0>:f                  {$0}
(W)     sel (1|M0)    (ge)f0.0   r217.7<1>:f   r69.0<0;1,0>:f    r69.1<0;1,0>:f   {F@2}
(W)     mov (1|M0)               r72.0<1>:uw   f1.1<0;1,0>:uw                   {Compacted}
(W)     mul (1|M0)               r74.0<1>:f    r70.0<0;1,0>:f    32767.0:f               {$0.dst}
(W)     cmp (1|M0)    (gt)f1.1   null<1>:f     r217.7<0;1,0>:f   0.0:f               {A@1}
(W)     math.inv (1|M0)          r71.0<1>:f    r217.7<0;1,0>:f                  {$1}
(W)     mov (1|M0)               r73.0<1>:uw   f1.1<0;1,0>:uw                   {Compacted}
(W)     mov (1|M0)               f1.1<1>:uw    r72.0<0;1,0>:uw                  {F@1}
(W)     mul (1|M0)               r75.0<1>:f    r71.0<0;1,0>:f    32767.0:f               {$1.dst}
(W&f1.1) sel (1|M0)              r76.0<1>:f    r74.0<0;1,0>:f    0.0:f              
(W)     mov (1|M0)               f1.1<1>:uw    r73.0<0;1,0>:uw                  {A@1}
        mul (8|M0)               acc1.0<1>:f   acc2.0<1;1,0>:f   r76.0<0;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   acc3.0<1;1,0>:f   r76.0<0;1,0>:f   {Compacted}
        mul (8|M0)               acc3.0<1>:f   r48.0<1;1,0>:f    r76.0<0;1,0>:f   {Compacted}
        mul (8|M0)               acc4.0<1>:f   r49.0<1;1,0>:f    r76.0<0;1,0>:f   {Compacted}
(W&f1.1) sel (1|M0)              r77.0<1>:f    r75.0<0;1,0>:f    0.0:f              
        rnde (8|M0)              r84.0<1>:f    acc1.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r85.0<1>:f    acc2.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r90.0<1>:f    acc3.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r91.0<1>:f    acc4.0<1;1,0>:f                  {Compacted}
        mul (8|M0)               acc1.0<1>:f   acc7.0<1;1,0>:f   r77.0<0;1,0>:f   {Compacted,F@5}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r77.0<0;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   acc5.0<1;1,0>:f   r77.0<0;1,0>:f   {Compacted}
        mul (8|M0)               acc3.0<1>:f   acc6.0<1;1,0>:f   r77.0<0;1,0>:f   {Compacted}
        mov (8|M0)               r92.0<1>:d    r84.0<1;1,0>:f                   {Compacted,F@7}
        rnde (8|M0)              r88.0<1>:f    acc1.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r89.0<1>:f    acc0.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r94.0<1>:f    acc2.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r95.0<1>:f    acc3.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r93.0<1>:d    r85.0<1;1,0>:f                   {Compacted,F@7}
        mov (8|M0)               r96.0<1>:d    r88.0<1;1,0>:f                   {Compacted,F@4}
        mov (8|M0)               r97.0<1>:d    r89.0<1;1,0>:f                   {Compacted,F@3}
        mov (8|M0)               r98.0<1>:d    r90.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r102.0<1>:d   r94.0<1;1,0>:f                   {Compacted,F@2}
        mov (8|M0)               r99.0<1>:d    r91.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r103.0<1>:d   r95.0<1;1,0>:f                   {Compacted,F@1}
        shr (8|M0)               r100.0<1>:ud  r92.0<1;1,0>:ud   8:w               {I@7}
        shr (8|M0)               r104.0<1>:ud  r96.0<1;1,0>:ud   8:w               {I@7}
        shr (8|M0)               r101.0<1>:ud  r93.0<1;1,0>:ud   8:w              
        shr (8|M0)               r105.0<1>:ud  r97.0<1;1,0>:ud   8:w               {I@7}
        shr (8|M0)               r106.0<1>:ud  r98.0<1;1,0>:ud   8:w               {I@7}
        shr (8|M0)               r112.0<1>:ud  r102.0<1;1,0>:ud  8:w               {I@7}
        shr (8|M0)               r107.0<1>:ud  r99.0<1;1,0>:ud   8:w               {I@7}
        shr (8|M0)               r113.0<1>:ud  r103.0<1;1,0>:ud  8:w               {I@7}
        mov (8|M0)               r110.0<4>:b   r92.0<1;1,0>:d                  
        mov (8|M0)               r116.0<4>:b   r96.0<1;1,0>:d                  
        mov (8|M0)               r108.0<4>:b   r100.0<1;1,0>:d                  {I@7}
        mov (8|M0)               r114.0<4>:b   r104.0<1;1,0>:d                  {I@7}
        mov (8|M0)               r111.0<4>:b   r93.0<1;1,0>:d                  
        mov (8|M0)               r117.0<4>:b   r97.0<1;1,0>:d                  
        mov (8|M0)               r109.0<4>:b   r101.0<1;1,0>:d                 
        mov (8|M0)               r115.0<4>:b   r105.0<1;1,0>:d                 
        mov (8|M0)               r119.0<4>:b   r98.0<1;1,0>:d                  
        mov (8|M0)               r121.0<4>:b   r102.0<1;1,0>:d                 
        mov (8|M0)               r118.0<4>:b   r106.0<1;1,0>:d                 
        mov (8|M0)               r120.0<4>:b   r112.0<1;1,0>:d                 
        mov (8|M0)               r119.1<4>:b   r99.0<1;1,0>:d                  
        mov (8|M0)               r121.1<4>:b   r103.0<1;1,0>:d                 
        mov (8|M0)               r118.1<4>:b   r107.0<1;1,0>:d                 
        mov (8|M0)               r120.1<4>:b   r113.0<1;1,0>:d                 
        mov (8|M0)               r119.2<4>:b   r110.0<4;1,0>:b                 
        mov (8|M0)               r121.2<4>:b   r116.0<4;1,0>:b                 
        mov (8|M0)               r118.2<4>:b   r108.0<4;1,0>:b                 
        mov (8|M0)               r120.2<4>:b   r114.0<4;1,0>:b                 
        mov (8|M0)               r119.3<4>:b   r111.0<4;1,0>:b                 
        mov (8|M0)               r121.3<4>:b   r117.0<4;1,0>:b                 
        mov (8|M0)               r118.3<4>:b   r109.0<4;1,0>:b                 
        mov (8|M0)               r120.3<4>:b   r115.0<4;1,0>:b                 
        mov (8|M0)               r228.0<1>:f   r119.0<1;1,0>:f                  {Compacted,A@4}
        mov (8|M0)               r229.0<1>:f   r121.0<1;1,0>:f                  {Compacted,I@3}
        mov (8|M0)               r226.0<1>:f   r118.0<1;1,0>:f                  {Compacted,I@2}
        mov (8|M0)               r227.0<1>:f   r120.0<1;1,0>:f                  {Compacted,I@1}
(~f0.0) goto (8|M0)                          L9072                  L9072                
L8960:
(W)     mul (1|M0)               acc0.0<1>:d   r230.0<0;1,0>:d   r154.6<0;1,0>:uw {Compacted}
(f0.1)  sel (8|M0)               acc2.0<1>:f   r217.6<0;1,0>:f   r217.7<0;1,0>:f 
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
(W)     mach (1|M0)              r4.0<1>:d     r230.0<0;1,0>:d   r154.3<0;1,0>:d  {Compacted}
        mul (8|M0)               r3.0<1>:f     acc2.0<1;1,0>:f   3.051851e-05:f              
        add3 (8|M0)              acc0.0<1>:d   r4.0<0;0>:d       r154.1<0;0>:d     r174.0<1>:d      {I@1}
        shl (8|M0)               r5.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r5      r3:1    a0.0        0x22000504           {ExBSO,A@1,$2} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L9072:
        join (8|M0)                          L11392                                
L9088:
(W)     add3 (1|M0)              r2.0<1>:d     r217.0<0;0>:d     r154.6<0;0>:d     2:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        mul (8|M0)               acc0.0<1>:f   r213.0<1;1,0>:f   r154.5<0;1,0>:f  {Compacted}
        mul (8|M0)               acc1.0<1>:f   r214.0<1;1,0>:f   r154.5<0;1,0>:f  {Compacted}
        mul (8|M0)               acc2.0<1>:f   r215.0<1;1,0>:f   r154.5<0;1,0>:f  {Compacted}
        sync.nop                             null                             {Compacted,$2.src}
(W)     shl (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     7:w               {Compacted,I@2}
        mul (8|M0)               acc3.0<1>:f   r216.0<1;1,0>:f   r154.5<0;1,0>:f  {Compacted}
        mul (8|M0)               acc4.0<1>:f   r198.0<1;1,0>:f   r154.4<0;1,0>:f  {Compacted}
        mul (8|M0)               acc5.0<1>:f   r199.0<1;1,0>:f   r154.4<0;1,0>:f  {Compacted}
        mul (8|M0)               acc6.0<1>:f   r200.0<1;1,0>:f   r154.4<0;1,0>:f  {Compacted}
(W)     add (1|M0)               r4.0<1>:d     r3.0<0;1,0>:d     r154.7<0;1,0>:d  {Compacted,I@1}
        mul (8|M0)               acc7.0<1>:f   r201.0<1;1,0>:f   r154.4<0;1,0>:f  {Compacted}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r183.0<1;1,0>:f  {Compacted,$15.dst}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r184.0<1;1,0>:f  {Compacted}
        mul (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r185.0<1;1,0>:f  {Compacted}
(W)     shl (1|M0)               r5.0<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@1}
        mul (8|M0)               acc3.0<1>:f   acc3.0<1;1,0>:f   r186.0<1;1,0>:f  {Compacted}
        mul (8|M0)               acc4.0<1>:f   acc4.0<1;1,0>:f   r183.0<1;1,0>:f  {Compacted}
        mul (8|M0)               acc5.0<1>:f   acc5.0<1;1,0>:f   r184.0<1;1,0>:f  {Compacted}
        mul (8|M0)               acc6.0<1>:f   acc6.0<1;1,0>:f   r185.0<1;1,0>:f  {Compacted}
        sync.nop                             null                             {Compacted,$5.src}
(W)     mov (1|M0)               r6.0<1>:f     r5.0<0;1,0>:f                    {Compacted,I@1}
(W)     add (1|M0)               r7.0<1>:d     r5.0<0;1,0>:d     256:w               {Compacted,$6.src}
        mul (8|M0)               acc7.0<1>:f   acc7.0<1;1,0>:f   r186.0<1;1,0>:f  {Compacted}
(W)     mov (8|M0)               r58.0<1>:f    -inf:f                               {Compacted}
(W)     mov (8|M0)               r61.0<1>:f    -inf:f                               {Compacted}
(W)     send.ugm (1|M0)          null     r6      r226:2  a0.0        0x2200C704           {ExBSO,A@4,$3} // wr:1+2, rd:0; store.ugm.d64x8t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r7      r228:2  a0.0        0x2200C704           {ExBSO,$4} // wr:1+2, rd:0; store.ugm.d64x8t.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.5<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r230.3<1>:d   r154.6<0;1,0>:d   3:w              
        send.ugm (8|M0)          r8       r212    null:0  a0.0        0x22403500           {ExBSO,$7} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r12      r197    null:0  a0.0        0x22403500           {ExBSO,$8} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        mul (8|M0)               r16.0<1>:f    r8.0<1;1,0>:f     -1.442695e+00:f               {$7.dst}
        mul (8|M0)               r17.0<1>:f    r9.0<1;1,0>:f     -1.442695e+00:f              
        mul (8|M0)               r18.0<1>:f    r10.0<1;1,0>:f    -1.442695e+00:f              
        mul (8|M0)               r19.0<1>:f    r11.0<1;1,0>:f    -1.442695e+00:f              
        mul (8|M0)               r20.0<1>:f    r12.0<1;1,0>:f    -1.442695e+00:f               {$8.dst}
        mul (8|M0)               r21.0<1>:f    r13.0<1;1,0>:f    -1.442695e+00:f              
        mul (8|M0)               r22.0<1>:f    r14.0<1;1,0>:f    -1.442695e+00:f              
        mul (8|M0)               r23.0<1>:f    r15.0<1;1,0>:f    -1.442695e+00:f              
        math.exp (8|M0)          r24.0<1>:f    r16.0<1;1,0>:f                   {@7,$9}
        math.exp (8|M0)          r25.0<1>:f    r17.0<1;1,0>:f                   {@7,$10}
        math.exp (8|M0)          r26.0<1>:f    r18.0<1;1,0>:f                   {@6,$11}
        math.exp (8|M0)          r27.0<1>:f    r19.0<1;1,0>:f                   {@5,$12}
        math.exp (8|M0)          r28.0<1>:f    r20.0<1;1,0>:f                   {@4,$13}
        math.exp (8|M0)          r29.0<1>:f    r21.0<1;1,0>:f                   {@3,$14}
        add (8|M0)               r24.0<1>:f    r24.0<1;1,0>:f    1.0:f               {Compacted,$9.dst}
        math.exp (8|M0)          r30.0<1>:f    r22.0<1;1,0>:f                   {@3,$0}
        add (8|M0)               r25.0<1>:f    r25.0<1;1,0>:f    1.0:f               {Compacted,$10.dst}
        math.exp (8|M0)          r31.0<1>:f    r23.0<1;1,0>:f                   {@3,$1}
        add (8|M0)               r26.0<1>:f    r26.0<1;1,0>:f    1.0:f               {Compacted,$11.dst}
        add (8|M0)               r27.0<1>:f    r27.0<1;1,0>:f    1.0:f               {Compacted,$12.dst}
        add (8|M0)               r28.0<1>:f    r28.0<1;1,0>:f    1.0:f               {Compacted,$13.dst}
        add (8|M0)               r29.0<1>:f    r29.0<1;1,0>:f    1.0:f               {Compacted,$14.dst}
        math.inv (8|M0)          r36.0<1>:f    r24.0<1;1,0>:f                   {@6,$2}
        add (8|M0)               r30.0<1>:f    r30.0<1;1,0>:f    1.0:f               {Compacted,$0.dst}
        math.inv (8|M0)          r37.0<1>:f    r25.0<1;1,0>:f                   {@6,$5}
        add (8|M0)               r31.0<1>:f    r31.0<1;1,0>:f    1.0:f               {Compacted,$1.dst}
        math.inv (8|M0)          r38.0<1>:f    r26.0<1;1,0>:f                   {@6,$6}
        math.inv (8|M0)          r39.0<1>:f    r27.0<1;1,0>:f                   {@5,$7}
        math.inv (8|M0)          r44.0<1>:f    r28.0<1;1,0>:f                   {@4,$8}
        math.inv (8|M0)          r45.0<1>:f    r29.0<1;1,0>:f                   {@3,$9}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r36.0<1;1,0>:f   {Compacted,$2.dst}
        math.inv (8|M0)          r46.0<1>:f    r30.0<1;1,0>:f                   {@3,$10}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r37.0<1;1,0>:f   {Compacted,$5.dst}
        math.inv (8|M0)          r47.0<1>:f    r31.0<1;1,0>:f                   {@3,$11}
        mul (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r38.0<1;1,0>:f   {Compacted,$6.dst}
        mul (8|M0)               acc3.0<1>:f   acc3.0<1;1,0>:f   r39.0<1;1,0>:f   {Compacted,$7.dst}
        mul (8|M0)               r48.0<1>:f    acc4.0<1;1,0>:f   r44.0<1;1,0>:f   {Compacted,$8.dst}
        mul (8|M0)               r49.0<1>:f    acc5.0<1;1,0>:f   r45.0<1;1,0>:f   {Compacted,$9.dst}
(f1.0)  sel (8|M0)               r52.0<1>:f    acc0.0<1;1,0>:f   0.0:f              
        mul (8|M0)               acc6.0<1>:f   acc6.0<1;1,0>:f   r46.0<1;1,0>:f   {Compacted,$10.dst}
(f1.0)  sel (8|M0)               r53.0<1>:f    acc1.0<1;1,0>:f   0.0:f              
        mul (8|M0)               acc7.0<1>:f   acc7.0<1;1,0>:f   r47.0<1;1,0>:f   {Compacted,$11.dst}
(f1.0)  sel (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   0.0:f              
(f1.0)  sel (8|M0)               acc3.0<1>:f   acc3.0<1;1,0>:f   0.0:f              
        sel (8|M0)    (ge)f0.0   acc5.0<1>:f   (abs)r48.0<1;1,0>:f  (abs)r49.0<1;1,0>:f {Compacted,F@7}
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   (abs)r52.0<1;1,0>:f  (abs)r53.0<1;1,0>:f {Compacted,F@5}
        sel (8|M0)    (ge)f0.0   acc1.0<1>:f   (abs)acc6.0<1;1,0>:f  (abs)acc7.0<1;1,0>:f
        sel (8|M0)    (ge)f0.0   acc4.0<1>:f   (abs)acc2.0<1;1,0>:f  (abs)acc3.0<1;1,0>:f
        sel (8|M0)    (ge)f0.0   r58.0<1>:f    acc5.0<1;1,0>:f   acc1.0<1;1,0>:f 
        sel (8|M0)    (ge)f0.0   r61.0<1>:f    acc0.0<1;1,0>:f   acc4.0<1;1,0>:f 
(W)     mov (4|M0)               r62.0<1>:ud   r58.4<1;1,0>:ud                  {F@2}
(W)     mov (4|M0)               r63.0<1>:ud   r61.4<1;1,0>:ud                  {F@1}
(W)     sel (4|M0)    (ge)f0.0   r64.0<1>:f    r58.0<1;1,0>:f    r62.0<1;1,0>:f   {I@2}
(W)     sel (4|M0)    (ge)f0.0   r65.0<1>:f    r61.0<1;1,0>:f    r63.0<1;1,0>:f   {I@1}
(W)     mov (2|M0)               r66.0<1>:ud   r64.2<1;1,0>:ud                  {F@2}
(W)     mov (2|M0)               r67.0<1>:ud   r65.2<1;1,0>:ud                  {F@1}
(W)     sel (2|M0)    (ge)f0.0   r68.0<1>:f    r64.0<1;1,0>:f    r66.0<1;1,0>:f   {I@2}
(W)     sel (2|M0)    (ge)f0.0   r69.0<1>:f    r65.0<1;1,0>:f    r67.0<1;1,0>:f   {I@1}
(W)     sel (1|M0)    (ge)f0.0   r230.1<1>:f   r68.0<0;1,0>:f    r68.1<0;1,0>:f   {F@2}
(W)     sel (1|M0)    (ge)f0.0   r230.2<1>:f   r69.0<0;1,0>:f    r69.1<0;1,0>:f   {F@2}
(W)     math.inv (1|M0)          r70.0<1>:f    r230.1<0;1,0>:f                  {@2,$12}
(W)     cmp (1|M0)    (gt)f1.1   null<1>:f     r230.1<0;1,0>:f   0.0:f              
(W)     math.inv (1|M0)          r71.0<1>:f    r230.2<0;1,0>:f                  {@2,$13}
(W)     cmp (1|M0)    (gt)f1.0   null<1>:f     r230.2<0;1,0>:f   0.0:f              
(W)     mul (1|M0)               r72.0<1>:f    r70.0<0;1,0>:f    32767.0:f               {$12.dst}
(W)     mul (1|M0)               r73.0<1>:f    r71.0<0;1,0>:f    32767.0:f               {$13.dst}
(W&f1.1) sel (1|M0)              r74.0<1>:f    r72.0<0;1,0>:f    0.0:f               {F@2}
(W&f1.0) sel (1|M0)              r75.0<1>:f    r73.0<0;1,0>:f    0.0:f               {F@2}
        mul (8|M0)               acc0.0<1>:f   acc6.0<1;1,0>:f   r74.0<0;1,0>:f   {Compacted,F@2}
        mul (8|M0)               acc1.0<1>:f   acc7.0<1;1,0>:f   r74.0<0;1,0>:f   {Compacted}
        mul (8|M0)               acc4.0<1>:f   r48.0<1;1,0>:f    r74.0<0;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r75.0<0;1,0>:f   {Compacted,F@4}
        mul (8|M0)               acc3.0<1>:f   acc3.0<1;1,0>:f   r75.0<0;1,0>:f   {Compacted}
        mul (8|M0)               acc5.0<1>:f   r52.0<1;1,0>:f    r75.0<0;1,0>:f   {Compacted}
        mul (8|M0)               acc6.0<1>:f   r49.0<1;1,0>:f    r74.0<0;1,0>:f   {Compacted}
        mul (8|M0)               acc7.0<1>:f   r53.0<1;1,0>:f    r75.0<0;1,0>:f   {Compacted}
        rnde (8|M0)              r82.0<1>:f    acc0.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r86.0<1>:f    acc2.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r83.0<1>:f    acc1.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r87.0<1>:f    acc3.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r88.0<1>:f    acc4.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r92.0<1>:f    acc5.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r89.0<1>:f    acc6.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r93.0<1>:f    acc7.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r90.0<1>:d    r82.0<1;1,0>:f                   {Compacted,F@7}
        mov (8|M0)               r94.0<1>:d    r86.0<1;1,0>:f                   {Compacted,F@7}
        mov (8|M0)               r91.0<1>:d    r83.0<1;1,0>:f                   {Compacted,F@6}
        mov (8|M0)               r95.0<1>:d    r87.0<1;1,0>:f                   {Compacted,F@5}
        mov (8|M0)               r96.0<1>:d    r88.0<1;1,0>:f                   {Compacted,F@4}
        mov (8|M0)               r100.0<1>:d   r92.0<1;1,0>:f                   {Compacted,F@3}
        mov (8|M0)               r97.0<1>:d    r89.0<1;1,0>:f                   {Compacted,F@2}
        mov (8|M0)               r101.0<1>:d   r93.0<1;1,0>:f                   {Compacted,F@1}
        shr (8|M0)               r98.0<1>:ud   r90.0<1;1,0>:ud   8:w               {I@7}
        shr (8|M0)               r102.0<1>:ud  r94.0<1;1,0>:ud   8:w               {I@7}
        shr (8|M0)               r99.0<1>:ud   r91.0<1;1,0>:ud   8:w               {I@7}
        shr (8|M0)               r103.0<1>:ud  r95.0<1;1,0>:ud   8:w               {I@7}
        shr (8|M0)               r104.0<1>:ud  r96.0<1;1,0>:ud   8:w               {I@7}
        shr (8|M0)               r110.0<1>:ud  r100.0<1;1,0>:ud  8:w               {I@7}
        shr (8|M0)               r105.0<1>:ud  r97.0<1;1,0>:ud   8:w               {I@7}
        shr (8|M0)               r111.0<1>:ud  r101.0<1;1,0>:ud  8:w               {I@7}
        mov (8|M0)               r108.0<4>:b   r90.0<1;1,0>:d                  
        mov (8|M0)               r114.0<4>:b   r94.0<1;1,0>:d                  
        mov (8|M0)               r106.0<4>:b   r98.0<1;1,0>:d                   {I@7}
        mov (8|M0)               r112.0<4>:b   r102.0<1;1,0>:d                  {I@7}
        mov (8|M0)               r109.0<4>:b   r91.0<1;1,0>:d                  
        mov (8|M0)               r115.0<4>:b   r95.0<1;1,0>:d                  
        mov (8|M0)               r107.0<4>:b   r99.0<1;1,0>:d                  
        mov (8|M0)               r113.0<4>:b   r103.0<1;1,0>:d                 
        mov (8|M0)               r117.0<4>:b   r96.0<1;1,0>:d                  
        mov (8|M0)               r119.0<4>:b   r100.0<1;1,0>:d                 
        mov (8|M0)               r116.0<4>:b   r104.0<1;1,0>:d                 
        mov (8|M0)               r118.0<4>:b   r110.0<1;1,0>:d                 
        mov (8|M0)               r117.1<4>:b   r97.0<1;1,0>:d                  
        mov (8|M0)               r119.1<4>:b   r101.0<1;1,0>:d                 
        mov (8|M0)               r116.1<4>:b   r105.0<1;1,0>:d                 
        mov (8|M0)               r118.1<4>:b   r111.0<1;1,0>:d                 
        mov (8|M0)               r117.2<4>:b   r108.0<4;1,0>:b                 
        mov (8|M0)               r119.2<4>:b   r114.0<4;1,0>:b                 
        mov (8|M0)               r116.2<4>:b   r106.0<4;1,0>:b                 
        mov (8|M0)               r118.2<4>:b   r112.0<4;1,0>:b                 
        mov (8|M0)               r117.3<4>:b   r109.0<4;1,0>:b                 
        mov (8|M0)               r119.3<4>:b   r115.0<4;1,0>:b                 
        mov (8|M0)               r116.3<4>:b   r107.0<4;1,0>:b                 
        mov (8|M0)               r118.3<4>:b   r113.0<4;1,0>:b                 
        mov (8|M0)               r233.0<1>:f   r117.0<1;1,0>:f                  {Compacted,A@4}
        mov (8|M0)               r234.0<1>:f   r119.0<1;1,0>:f                  {Compacted,I@3}
        mov (8|M0)               r231.0<1>:f   r116.0<1;1,0>:f                  {Compacted,I@2}
        mov (8|M0)               r232.0<1>:f   r118.0<1;1,0>:f                  {Compacted,I@1}
(~f0.0) goto (8|M0)                          L11248                  L11248                
L11120:
(W)     mul (1|M0)               acc0.0<1>:d   r230.3<0;1,0>:d   r154.6<0;1,0>:uw
(f0.1)  sel (8|M0)               acc2.0<1>:f   r230.1<0;1,0>:f   r230.2<0;1,0>:f 
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
(W)     mach (1|M0)              r4.0<1>:d     r230.3<0;1,0>:d   r154.3<0;1,0>:d 
        mul (8|M0)               r3.0<1>:f     acc2.0<1;1,0>:f   3.051851e-05:f              
        add3 (8|M0)              acc0.0<1>:d   r4.0<0;0>:d       r154.1<0;0>:d     r174.0<1>:d      {I@1}
        shl (8|M0)               r5.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r5      r3:1    a0.0        0x22000504           {ExBSO,A@1,$14} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L11248:
        join (8|M0)                          L11392                                
L11264:
(W)     add3 (1|M0)              r2.0<1>:d     r217.0<0;0>:d     r154.6<0;0>:d     3:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$14.src}
(W)     shl (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     7:w               {Compacted,I@2}
(W)     add (1|M0)               r4.0<1>:d     r3.0<0;1,0>:d     r154.7<0;1,0>:d  {Compacted,I@1}
(W)     shl (1|M0)               r5.0<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@1}
        sync.nop                             null                             {Compacted,$3.src}
(W)     mov (1|M0)               r6.0<1>:f     r5.0<0;1,0>:f                    {Compacted,I@1}
(W)     add (1|M0)               r7.0<1>:d     r5.0<0;1,0>:d     256:w               {Compacted,$4.src}
        sync.nop                             null                             {Compacted,F@1}
(W)     send.ugm (1|M0)          null     r6      r231:2  a0.0        0x2200C704           {ExBSO,$15} // wr:1+2, rd:0; store.ugm.d64x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r7      r233:2  a0.0        0x2200C704           {ExBSO,A@1,$0} // wr:1+2, rd:0; store.ugm.d64x8t.a32.bss[a0.0]
L11392:
        join (8|M0)                          L11408                                
L11408:
(W)     mov (8|M0)               r255.0<1>:f   r147.0<1;1,0>:f                  {Compacted}
(W)     send.gtwy (1|M0)         null     r255    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L11432:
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
