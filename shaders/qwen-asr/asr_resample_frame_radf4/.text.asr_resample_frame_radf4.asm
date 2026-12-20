L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     and (1|M0)               r127.0<1>:uw  r0.4<0;1,0>:uw    0xFF:uw             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x20:ud              {I@2}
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
(W)     send.dc0 (8|M0)          r5       r127    null:0  0x0            0x021842FD           {A@1,$2} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r17.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r4.3<0;1,0>:ud    r17.2<0;1,0>:uw  {A@1}
(W)     mach (1|M0)              r3.0<1>:ud    r4.3<0;1,0>:ud    r17.1<0;1,0>:ud  {AccWrEn,$1.dst}
        mov (8|M0)               r6.0<1>:d     r1.0<1;1,0>:uw                   {$0.dst}
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r9.0<1>:d     r5.4<0;1,0>:d     9:w               {Compacted,$2.dst}
        addc (8|M0)              r7.0<1>:ud    r2.0<0;1,0>:ud    r6.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     shr (1|M0)               r10.0<1>:ud   r5.4<0;1,0>:ud    23:w              
        add (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud  r3.0<0;1,0>:ud  
        addc (8|M0)              r28.0<1>:ud   r7.0<1;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn,Compacted,I@3}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r28.0<1;1,0>:ud   r9.0<0;1,0>:ud   {I@1}
        add (8|M0)               r29.0<1>:ud   acc0.0<1;1,0>:ud  r8.0<1;1,0>:ud  
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:d     r29.0<1;1,0>:d    r10.0<0;1,0>:d   {I@1}
(~f1.1) cmp (8|M0)    (lt)f1.1   null<1>:ud    r29.0<1;1,0>:ud   r10.0<0;1,0>:ud 
(~f1.1) goto (8|M0)                          L3688                  L3688                
L480:
        shl (8|M0)               r2.0<1>:d     r29.0<1;1,0>:d    23:w               {Compacted}
        shr (8|M0)               r3.0<1>:ud    r28.0<1;1,0>:ud   9:w              
        shr (8|M0)               r44.0<1>:ud   r29.0<1;1,0>:ud   9:w              
        or (8|M0)                r45.0<1>:d    r3.0<1;1,0>:d     r2.0<1;1,0>:d    {Compacted,I@2}
        and (8|M0)               r10.0<1>:d    r28.0<1;1,0>:d    511:w               {Compacted}
        mul (8|M0)               acc0.0<1>:ud  r45.0<1;1,0>:ud   r5.10<0;1,0>:uw  {I@2}
        mach (8|M0)              r7.0<1>:ud    r45.0<1;1,0>:ud   r5.5<0;1,0>:ud   {AccWrEn,Compacted}
        and (8|M0)               r52.0<1>:d    r28.0<1;1,0>:d    3:w               {Compacted}
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r5.5<0;1,0>:ud    r44.0<2;1,0>:uw 
        mach (8|M0)              r8.0<1>:d     r5.5<0;1,0>:ud    r44.0<1;1,0>:d  
        addc (8|M0)              r11.0<1>:ud   r6.0<1;1,0>:ud    r10.0<1;1,0>:ud  {AccWrEn,Compacted,I@3}
        add (8|M0)               r9.0<1>:d     r7.0<1;1,0>:d     r8.0<1;1,0>:d    {Compacted,I@2}
        add (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud  r9.0<1;1,0>:ud   {I@1}
        subb (8|M0)              r53.0<1>:ud   r11.0<1;1,0>:ud   r5.6<0;1,0>:ud   {AccWrEn,Compacted}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r53.0<1;1,0>:ud   r5.2<0;1,0>:ud   {I@1}
        add3 (8|M0)              r54.0<1>:ud   -acc0.0<1;0>:ud   r12.0<1;0>:ud     0x0:uw             
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:d     r54.0<1;1,0>:d    0:w               {I@1}
(~f1.1) goto (8|M0)                          L1128                  L1128                
L712:
        mul (8|M0)               acc0.0<1>:ud  r53.0<1;1,0>:ud   r5.6<0;1,0>:uw  
        mach (8|M0)              r3.0<1>:ud    r53.0<1;1,0>:ud   r5.3<0;1,0>:ud   {AccWrEn,Compacted}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r5.3<0;1,0>:d     2:w              
        mov (8|M0)               r2.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r5.3<0;1,0>:ud    r54.0<2;1,0>:uw 
        mach (8|M0)              r6.0<1>:d     r5.3<0;1,0>:ud    r54.0<1;1,0>:d  
        shl (8|M0)               r9.0<1>:d     r2.0<1;1,0>:d     1:w               {Compacted,I@3}
        add (8|M0)               acc0.0<1>:d   r3.0<1;1,0>:d     r6.0<1;1,0>:d    {I@2}
        shr (8|M0)               r10.0<1>:ud   r2.0<1;1,0>:ud    31:w              
        shl (8|M0)               r8.0<1>:d     acc0.0<1;1,0>:d   1:w              
        addc (8|M0)              r55.0<1>:ud   r9.0<1;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,Compacted,I@4}
        or (8|M0)                r8.0<1>:d     r8.0<1;1,0>:d     r10.0<1;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r11.0<2>:d    r55.0<1;1,0>:d                   {I@2}
        add3 (8|M0)              r56.0<1>:ud   acc0.0<1;0>:ud    r8.0<1;0>:ud      r4.7<0>:ud       {I@2}
        mov (8|M0)               r11.1<2>:d    r56.0<1;1,0>:d                   {I@1}
        send.ugm (8|M0)          r13      r11     null:0  0x0            0x04100B80           {A@1,$3} // wr:2+0, rd:1; load.ugm.d16u32.a64
        mov (8|M0)               r57.0<1>:d    r13.0<2;1,0>:w                   {$3.dst}
(~f1.0) goto (8|M0)                          L1056                  L1056                
L960:
        addc (8|M0)              r2.0<1>:ud    r55.0<1;1,0>:ud   0x2:ud              {AccWrEn,Compacted}
(W)     mov (1|M0)               r5.7<1>:f     0x37800000:f                               {Compacted}
        mov (8|M0)               r3.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M0)               r6.1<2>:ud    r3.0<1;1,0>:ud    r56.0<1;1,0>:ud  {Compacted,I@1}
        mov (8|M0)               r6.0<2>:d     r2.0<1;1,0>:d                   
        send.ugm (8|M0)          r8       r6      null:0  0x0            0x04100B80           {A@1,$4} // wr:2+0, rd:1; load.ugm.d16u32.a64
        add (8|M0)               r57.0<1>:d    r57.0<1;1,0>:d    r8.0<2;1,0>:w    {$4.dst}
        goto (8|M0)                          L1056                  L1080                
L1056:
        join (8|M0)                          L1080                                
L1072:
(W)     mov (1|M0)               r5.7<1>:f     0x38000000:f                               {Compacted}
L1080:
        join (8|M0)                          L1128                                
L1096:
        mov (8|M0)               r2.0<1>:f     r57.0<1;1,0>:d                   {Compacted,I@4}
        mul (8|M0)               r58.0<1>:f    r5.7<0;1,0>:f     r2.0<1;1,0>:f    {Compacted,F@1}
        goto (8|M0)                          L1128                  L1152                
L1128:
        join (8|M0)                          L1152                                
L1144:
        mov (8|M0)               r58.0<1>:f    0.0:f                               {Compacted}
L1152:
        join (8|M0)                          L3688                                
L1168:
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r53.0<1;1,0>:ud   0xFFFFFDFF:ud             
        addc (8|M0)              r59.0<1>:ud   r53.0<1;1,0>:ud   0x200:ud              {AccWrEn,Compacted}
(W)     mov (1|M0)               r2.0<1>:hf    0x1:hf                             
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r59.0<1;1,0>:ud   r5.2<0;1,0>:ud   {I@1}
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:d     r54.0<1;1,0>:d    -1:w              
        add (8|M0)               r60.0<1>:ud   acc0.0<1;1,0>:ud  r54.0<1;1,0>:ud 
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:d     r60.0<1;1,0>:d    0:w               {I@1}
(~f1.0) cmp (8|M0)    (gt)f1.0   null<1>:d     r54.0<1;1,0>:d    -1:w              
(f1.1)  sel (8|M0)               r4.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw              {F@1}
(f1.0)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        and (8|M0)    (ne)f0.1   null<1>:uw    r3.0<1;1,0>:uw    r4.0<1;1,0>:uw   {I@1}
(~f0.1) goto (8|M0)                          L1768                  L1768                
L1352:
        mul (8|M0)               acc0.0<1>:ud  r59.0<1;1,0>:ud   r5.6<0;1,0>:uw  
        mach (8|M0)              r3.0<1>:ud    r59.0<1;1,0>:ud   r5.3<0;1,0>:ud   {AccWrEn,Compacted}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r5.3<0;1,0>:d     2:w              
        mov (8|M0)               r2.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r5.3<0;1,0>:ud    r60.0<2;1,0>:uw 
        mach (8|M0)              r6.0<1>:d     r5.3<0;1,0>:ud    r60.0<1;1,0>:d  
        shl (8|M0)               r9.0<1>:d     r2.0<1;1,0>:d     1:w               {Compacted,I@3}
        add (8|M0)               acc0.0<1>:d   r3.0<1;1,0>:d     r6.0<1;1,0>:d    {I@2}
        shr (8|M0)               r10.0<1>:ud   r2.0<1;1,0>:ud    31:w              
        shl (8|M0)               r8.0<1>:d     acc0.0<1;1,0>:d   1:w              
        addc (8|M0)              r61.0<1>:ud   r9.0<1;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,Compacted,I@4}
        or (8|M0)                r8.0<1>:d     r8.0<1;1,0>:d     r10.0<1;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r11.0<2>:d    r61.0<1;1,0>:d                   {I@2}
        add3 (8|M0)              r62.0<1>:ud   acc0.0<1;0>:ud    r8.0<1;0>:ud      r4.7<0>:ud       {I@2}
        mov (8|M0)               r11.1<2>:d    r62.0<1;1,0>:d                   {I@1}
        send.ugm (8|M0)          r13      r11     null:0  0x0            0x04100B80           {A@1,$5} // wr:2+0, rd:1; load.ugm.d16u32.a64
        mov (8|M0)               r63.0<1>:d    r13.0<2;1,0>:w                   {$5.dst}
(~f0.0) goto (8|M0)                          L1696                  L1696                
L1600:
        addc (8|M0)              r2.0<1>:ud    r61.0<1;1,0>:ud   0x2:ud              {AccWrEn,Compacted}
(W)     mov (1|M0)               r64.0<1>:f    0x37800000:f                               {Compacted}
        mov (8|M0)               r3.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M0)               r6.1<2>:ud    r3.0<1;1,0>:ud    r62.0<1;1,0>:ud  {Compacted,I@1}
        mov (8|M0)               r6.0<2>:d     r2.0<1;1,0>:d                   
        send.ugm (8|M0)          r8       r6      null:0  0x0            0x04100B80           {A@1,$6} // wr:2+0, rd:1; load.ugm.d16u32.a64
        add (8|M0)               r63.0<1>:d    r63.0<1;1,0>:d    r8.0<2;1,0>:w    {$6.dst}
        goto (8|M0)                          L1696                  L1720                
L1696:
        join (8|M0)                          L1720                                
L1712:
(W)     mov (1|M0)               r64.0<1>:f    0x38000000:f                               {Compacted}
L1720:
        join (8|M0)                          L1768                                
L1736:
        mov (8|M0)               r2.0<1>:f     r63.0<1;1,0>:d                   {Compacted,I@4}
        mul (8|M0)               r65.0<1>:f    r64.0<0;1,0>:f    r2.0<1;1,0>:f    {Compacted,F@1}
        goto (8|M0)                          L1768                  L1792                
L1768:
        join (8|M0)                          L1792                                
L1784:
        mov (8|M0)               r65.0<1>:f    0.0:f                               {Compacted}
L1792:
        join (8|M0)                          L3688                                
L1808:
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r53.0<1;1,0>:ud   0xFFFFFBFF:ud             
        addc (8|M0)              r66.0<1>:ud   r53.0<1;1,0>:ud   0x400:ud              {AccWrEn,Compacted}
(W)     mov (1|M0)               r2.0<1>:hf    0x1:hf                             
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r66.0<1;1,0>:ud   r5.2<0;1,0>:ud   {I@1}
(f0.1)  cmp (8|M0)    (eq)f0.1   null<1>:d     r54.0<1;1,0>:d    -1:w              
        add (8|M0)               r67.0<1>:ud   acc0.0<1;1,0>:ud  r54.0<1;1,0>:ud 
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:d     r67.0<1;1,0>:d    0:w               {I@1}
(~f0.1) cmp (8|M0)    (gt)f0.1   null<1>:d     r54.0<1;1,0>:d    -1:w              
(f1.0)  sel (8|M0)               r4.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw              {F@1}
(f0.1)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        and (8|M0)    (ne)f1.1   null<1>:uw    r3.0<1;1,0>:uw    r4.0<1;1,0>:uw   {I@1}
(~f1.1) goto (8|M0)                          L2408                  L2408                
L1992:
        mul (8|M0)               acc0.0<1>:ud  r66.0<1;1,0>:ud   r5.6<0;1,0>:uw  
        mach (8|M0)              r3.0<1>:ud    r66.0<1;1,0>:ud   r5.3<0;1,0>:ud   {AccWrEn,Compacted}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r5.3<0;1,0>:d     2:w              
        mov (8|M0)               r2.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r5.3<0;1,0>:ud    r67.0<2;1,0>:uw 
        mach (8|M0)              r6.0<1>:d     r5.3<0;1,0>:ud    r67.0<1;1,0>:d  
        shl (8|M0)               r9.0<1>:d     r2.0<1;1,0>:d     1:w               {Compacted,I@3}
        add (8|M0)               acc0.0<1>:d   r3.0<1;1,0>:d     r6.0<1;1,0>:d    {I@2}
        shr (8|M0)               r10.0<1>:ud   r2.0<1;1,0>:ud    31:w              
        shl (8|M0)               r8.0<1>:d     acc0.0<1;1,0>:d   1:w              
        addc (8|M0)              r68.0<1>:ud   r9.0<1;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,Compacted,I@4}
        or (8|M0)                r8.0<1>:d     r8.0<1;1,0>:d     r10.0<1;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r11.0<2>:d    r68.0<1;1,0>:d                   {I@2}
        add3 (8|M0)              r69.0<1>:ud   acc0.0<1;0>:ud    r8.0<1;0>:ud      r4.7<0>:ud       {I@2}
        mov (8|M0)               r11.1<2>:d    r69.0<1;1,0>:d                   {I@1}
        send.ugm (8|M0)          r13      r11     null:0  0x0            0x04100B80           {A@1,$7} // wr:2+0, rd:1; load.ugm.d16u32.a64
        mov (8|M0)               r70.0<1>:d    r13.0<2;1,0>:w                   {$7.dst}
(~f1.0) goto (8|M0)                          L2336                  L2336                
L2240:
        addc (8|M0)              r2.0<1>:ud    r68.0<1;1,0>:ud   0x2:ud              {AccWrEn,Compacted}
(W)     mov (1|M0)               r64.1<1>:f    0x37800000:f                               {Compacted}
        mov (8|M0)               r3.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M0)               r6.1<2>:ud    r3.0<1;1,0>:ud    r69.0<1;1,0>:ud  {Compacted,I@1}
        mov (8|M0)               r6.0<2>:d     r2.0<1;1,0>:d                   
        send.ugm (8|M0)          r8       r6      null:0  0x0            0x04100B80           {A@1,$8} // wr:2+0, rd:1; load.ugm.d16u32.a64
        add (8|M0)               r70.0<1>:d    r70.0<1;1,0>:d    r8.0<2;1,0>:w    {$8.dst}
        goto (8|M0)                          L2336                  L2360                
L2336:
        join (8|M0)                          L2360                                
L2352:
(W)     mov (1|M0)               r64.1<1>:f    0x38000000:f                               {Compacted}
L2360:
        join (8|M0)                          L2408                                
L2376:
        mov (8|M0)               r2.0<1>:f     r70.0<1;1,0>:d                   {Compacted,I@4}
        mul (8|M0)               r71.0<1>:f    r64.1<0;1,0>:f    r2.0<1;1,0>:f    {Compacted,F@1}
        goto (8|M0)                          L2408                  L2432                
L2408:
        join (8|M0)                          L2432                                
L2424:
        mov (8|M0)               r71.0<1>:f    0.0:f                               {Compacted}
L2432:
        join (8|M0)                          L3688                                
L2448:
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r53.0<1;1,0>:ud   0xFFFFF9FF:ud             
        addc (8|M0)              r72.0<1>:ud   r53.0<1;1,0>:ud   0x600:ud              {AccWrEn,Compacted}
(W)     mov (1|M0)               r2.0<1>:hf    0x1:hf                             
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r72.0<1;1,0>:ud   r5.2<0;1,0>:ud   {I@1}
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:d     r54.0<1;1,0>:d    -1:w              
        add (8|M0)               r73.0<1>:ud   acc0.0<1;1,0>:ud  r54.0<1;1,0>:ud 
(f0.1)  cmp (8|M0)    (eq)f0.1   null<1>:d     r73.0<1;1,0>:d    0:w               {I@1}
(~f0.0) cmp (8|M0)    (gt)f0.0   null<1>:d     r54.0<1;1,0>:d    -1:w              
(f0.1)  sel (8|M0)               r4.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw              {F@1}
(f0.0)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        and (8|M0)    (ne)f0.1   null<1>:uw    r3.0<1;1,0>:uw    r4.0<1;1,0>:uw   {I@1}
(~f0.1) goto (8|M0)                          L3048                  L3048                
L2632:
        mul (8|M0)               acc0.0<1>:ud  r72.0<1;1,0>:ud   r5.6<0;1,0>:uw  
        mach (8|M0)              r3.0<1>:ud    r72.0<1;1,0>:ud   r5.3<0;1,0>:ud   {AccWrEn,Compacted}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r5.3<0;1,0>:d     2:w              
        mov (8|M0)               r2.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r5.3<0;1,0>:ud    r73.0<2;1,0>:uw 
        mach (8|M0)              r6.0<1>:d     r5.3<0;1,0>:ud    r73.0<1;1,0>:d  
        shl (8|M0)               r9.0<1>:d     r2.0<1;1,0>:d     1:w               {Compacted,I@3}
        add (8|M0)               acc0.0<1>:d   r3.0<1;1,0>:d     r6.0<1;1,0>:d    {I@2}
        shr (8|M0)               r10.0<1>:ud   r2.0<1;1,0>:ud    31:w              
        shl (8|M0)               r8.0<1>:d     acc0.0<1;1,0>:d   1:w              
        addc (8|M0)              r74.0<1>:ud   r9.0<1;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,Compacted,I@4}
        or (8|M0)                r8.0<1>:d     r8.0<1;1,0>:d     r10.0<1;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r11.0<2>:d    r74.0<1;1,0>:d                   {I@2}
        add3 (8|M0)              r75.0<1>:ud   acc0.0<1;0>:ud    r8.0<1;0>:ud      r4.7<0>:ud       {I@2}
        mov (8|M0)               r11.1<2>:d    r75.0<1;1,0>:d                   {I@1}
        send.ugm (8|M0)          r13      r11     null:0  0x0            0x04100B80           {A@1,$9} // wr:2+0, rd:1; load.ugm.d16u32.a64
        mov (8|M0)               r76.0<1>:d    r13.0<2;1,0>:w                   {$9.dst}
(~f0.0) goto (8|M0)                          L2976                  L2976                
L2880:
        addc (8|M0)              r2.0<1>:ud    r74.0<1;1,0>:ud   0x2:ud              {AccWrEn,Compacted}
(W)     mov (1|M0)               r64.2<1>:f    0x37800000:f                               {Compacted}
        mov (8|M0)               r3.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M0)               r6.1<2>:ud    r3.0<1;1,0>:ud    r75.0<1;1,0>:ud  {Compacted,I@1}
        mov (8|M0)               r6.0<2>:d     r2.0<1;1,0>:d                   
        send.ugm (8|M0)          r8       r6      null:0  0x0            0x04100B80           {A@1,$10} // wr:2+0, rd:1; load.ugm.d16u32.a64
        add (8|M0)               r76.0<1>:d    r76.0<1;1,0>:d    r8.0<2;1,0>:w    {$10.dst}
        goto (8|M0)                          L2976                  L3000                
L2976:
        join (8|M0)                          L3000                                
L2992:
(W)     mov (1|M0)               r64.2<1>:f    0x38000000:f                               {Compacted}
L3000:
        join (8|M0)                          L3048                                
L3016:
        mov (8|M0)               r2.0<1>:f     r76.0<1;1,0>:d                   {Compacted,I@4}
        mul (8|M0)               r77.0<1>:f    r64.2<0;1,0>:f    r2.0<1;1,0>:f    {Compacted,F@1}
        goto (8|M0)                          L3048                  L3072                
L3048:
        join (8|M0)                          L3072                                
L3064:
        mov (8|M0)               r77.0<1>:f    0.0:f                               {Compacted}
L3072:
        join (8|M0)                          L3688                                
L3088:
        shl (8|M0)               r6.0<1>:d     r45.0<1;1,0>:d    13:w               {Compacted}
        shr (8|M0)               r7.0<1>:ud    r45.0<1;1,0>:ud   19:w              
        shl (8|M0)               r10.0<1>:d    r44.0<1;1,0>:d    13:w               {Compacted}
        shl (8|M0)               r13.0<1>:d    r28.0<1;1,0>:d    4:w               {Compacted}
        addc (8|M0)              r11.0<1>:ud   r6.0<1;1,0>:ud    r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@4}
        or (8|M0)                r10.0<1>:d    r10.0<1;1,0>:d    r7.0<1;1,0>:d    {Compacted,I@3}
        and (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    8128:w               {I@3}
        add3 (8|M0)              r12.0<1>:ud   acc0.0<1;0>:ud    r10.0<1;0>:ud     r5.1<0>:ud       {I@2}
        addc (8|M0)              r14.0<1>:ud   r11.0<1;1,0>:ud   r13.0<1;1,0>:ud  {AccWrEn,Compacted,I@2}
        shl (8|M0)               r19.0<1>:d    r52.0<1;1,0>:d    2:w               {Compacted}
        add (8|M0)               r15.0<1>:ud   acc0.0<1;1,0>:ud  r12.0<1;1,0>:ud  {I@3}
        addc (8|M0)              r16.0<1>:ud   r14.0<1;1,0>:ud   0x10:ud              {AccWrEn,Compacted,I@3}
        shr (8|M0)               r20.0<1>:ud   r52.0<1;1,0>:ud   30:w              
        add (8|M0)               r18.0<1>:ud   acc0.0<1;1,0>:ud  r15.0<1;1,0>:ud  {I@3}
        addc (8|M0)              r21.0<1>:ud   r16.0<1;1,0>:ud   r19.0<1;1,0>:ud  {AccWrEn,Compacted,I@3}
        add (8|M0)               acc2.0<1>:f   r65.0<1;1,0>:f    r77.0<1;1,0>:f   {Compacted,F@1}
        mov (8|M0)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r27.0<1>:ud   r14.0<1;1,0>:ud   0x20:ud              {AccWrEn,Compacted}
        add (8|M0)               acc3.0<1>:f   r58.0<1;1,0>:f    r71.0<1;1,0>:f   {Compacted}
        add (8|M0)               r30.0<1>:ud   acc0.0<1;1,0>:ud  r15.0<1;1,0>:ud 
        addc (8|M0)              r31.0<1>:ud   r27.0<1;1,0>:ud   r19.0<1;1,0>:ud  {AccWrEn,Compacted,I@2}
        add3 (8|M0)              r23.0<1>:ud   r22.0<1;0>:ud     r18.0<1;0>:ud     r20.0<1>:ud     
        mov (8|M0)               r32.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r37.0<1>:ud   r14.0<1;1,0>:ud   r19.0<1;1,0>:ud  {AccWrEn,Compacted}
        add3 (8|M0)              r33.0<1>:ud   r32.0<1;0>:ud     r30.0<1;0>:ud     r20.0<1>:ud      {I@2}
        mov (8|M0)               r38.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r43.0<1>:ud   r14.0<1;1,0>:ud   0x30:ud              {AccWrEn,Compacted}
        add3 (8|M0)              r39.0<1>:ud   r38.0<1;0>:ud     r15.0<1;0>:ud     r20.0<1>:ud      {I@2}
        add (8|M0)               r46.0<1>:ud   acc0.0<1;1,0>:ud  r15.0<1;1,0>:ud 
        addc (8|M0)              r47.0<1>:ud   r43.0<1;1,0>:ud   r19.0<1;1,0>:ud  {AccWrEn,Compacted,I@3}
        add (8|M0)               r4.0<1>:f     r58.0<1;1,0>:f    -r71.0<1;1,0>:f  {Compacted}
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        add (8|M0)               r26.0<1>:f    r77.0<1;1,0>:f    -r65.0<1;1,0>:f  {Compacted}
        add3 (8|M0)              r49.0<1>:ud   acc0.0<1;0>:ud    r46.0<1;0>:ud     r20.0<1>:ud      {I@3}
        add (8|M0)               r36.0<1>:f    acc2.0<1;1,0>:f   acc3.0<1;1,0>:f 
        add (8|M0)               r42.0<1>:f    acc3.0<1;1,0>:f   -acc2.0<1;1,0>:f
        mov (8|M0)               r24.1<2>:ud   r23.0<1;1,0>:ud                 
        mov (8|M0)               r34.1<2>:ud   r33.0<1;1,0>:ud                 
        mov (8|M0)               r40.1<2>:ud   r39.0<1;1,0>:ud                 
        mov (8|M0)               r50.1<2>:ud   r49.0<1;1,0>:ud                  {I@4}
        mov (8|M0)               r24.0<2>:d    r21.0<1;1,0>:d                  
        mov (8|M0)               r34.0<2>:d    r31.0<1;1,0>:d                  
        mov (8|M0)               r40.0<2>:d    r37.0<1;1,0>:d                  
        mov (8|M0)               r50.0<2>:d    r47.0<1;1,0>:d                  
        send.ugm (8|M0)          null     r24     r4:1    0x0            0x04000584           {A@4,$11} // wr:2+1, rd:0; store.ugm.d32.a64
        send.ugm (8|M0)          null     r34     r26:1   0x0            0x04000584           {A@3,$12} // wr:2+1, rd:0; store.ugm.d32.a64
        send.ugm (8|M0)          null     r40     r36:1   0x0            0x04000584           {A@2,$13} // wr:2+1, rd:0; store.ugm.d32.a64
        send.ugm (8|M0)          null     r50     r42:1   0x0            0x04000584           {A@1,$14} // wr:2+1, rd:0; store.ugm.d32.a64
L3688:
        join (8|M0)                          L3704                                
L3704:
(W)     mov (8|M0)               r127.0<1>:f   r17.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L3728:
(W)     mov (16|M0)              null<1>:ud    0x11D45E3:ud                             
(W)     mov (16|M0)              null<1>:ud    0xA6EA46CC:ud                             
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
