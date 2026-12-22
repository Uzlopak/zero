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
(W)     mov (8|M0)               r112.0<1>:ud  r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     shr (1|M0)               r6.5<1>:ud    r5.7<0;1,0>:ud    5:w               {A@1}
(W)     mul (1|M0)               acc0.0<1>:d   r4.3<0;1,0>:d     r112.2<0;1,0>:uw {I@3}
(W)     mach (1|M0)              r2.0<1>:d     r4.3<0;1,0>:d     r112.1<0;1,0>:d  {$0.dst}
(W)     mul (1|M0)               acc0.0<1>:d   r5.6<0;1,0>:d     r6.10<0;1,0>:uw  {I@3}
        add3 (8|M0)              r25.0<1>:d    r2.0<0;0>:d       r1.0<1;0>:uw      r4.0<0>:d        {I@2}
(W)     mach (1|M0)              r116.0<1>:d   r5.6<0;1,0>:d     r6.5<0;1,0>:d   
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r25.0<1;1,0>:ud   r116.0<0;1,0>:ud {I@1}
(~f1.1) goto (8|M0)                          L9424                  L9424                
L432:
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r5.6<0;1,0>:d     0:w              
(f1.0)  goto (8|M0)                          L824                  L824                
L464:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r4.0<1>:f     r5.6<0;1,0>:ud                   {Compacted,A@1}
(W)     mov (1|M0)               r3.1<1>:f     0xB4C00000:f                               {Compacted,$1.dst}
(W)     math.inv (1|M0)          r4.1<1>:f     r4.0<0;1,0>:f                    {@2,$3}
        mov (8|M0)               r7.0<1>:f     r25.0<1;1,0>:ud                  {Compacted}
        sync.nop                             null                             {Compacted,$3.dst}
(W)     mad (1|M0)               r5.0<1>:f     r4.1<0;0>:f       r3.1<0;0>:f       r4.1<0>:f        {F@2}
(W)     mov (1|M0)               r2.0<1>:ud    r4.0<0;1,0>:f                   
        mov (8|M0)               r9.0<1>:ud    r7.0<1;1,0>:f                    {F@2}
        mul (8|M0)               r8.0<1>:f     r7.0<1;1,0>:f     r5.0<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r3.0<1>:d     r5.6<0;1,0>:d     -r2.0<0;1,0>:d   {Compacted,I@2}
        add (8|M0)               r9.0<1>:d     r25.0<1;1,0>:d    -r9.0<1;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r10.0<1>:ud   r8.0<1;1,0>:f                    {F@1}
(W)     mov (1|M0)               r5.1<1>:f     r3.0<0;1,0>:ud                   {Compacted,I@3}
        mov (8|M0)               r11.0<1>:f    r9.0<1;1,0>:ud                   {Compacted,I@2}
        mov (8|M0)               r18.0<1>:f    r10.0<1;1,0>:ud                  {Compacted,I@1}
        mad (8|M0)               acc0.0<1>:f   r7.0<1;0>:f       r18.0<1;0>:f      -r4.0<0>:f       {Compacted,F@1}
        mad (8|M0)               acc1.0<1>:f   r11.0<1;0>:f      r18.0<1;0>:f      -r5.1<0>:f       {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mul (8|M0)               r14.0<1>:f    r5.0<0;1,0>:f     acc0.0<1;1,0>:f 
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
        mov (8|M0)               r15.0<1>:ud   r14.0<1;1,0>:f                   {A@1}
        add (8|M0)               r19.0<1>:d    r15.0<1;1,0>:d    r10.0<1;1,0>:d   {Compacted,I@1}
(W)     mul (8|M0)               acc0.0<1>:d   r19.0<1;1,0>:d    r5.12<0;1,0>:uw  {Compacted,I@1}
        mach (8|M0)              r19.0<1>:d    r19.0<1;1,0>:d    r5.6<0;1,0>:d    {Compacted}
        add (8|M0)               r3.0<1>:d     r25.0<1;1,0>:d    -r19.0<1;1,0>:d  {Compacted,I@1}
        cmp (8|M0)    (ge)f1.0   r24.0<1>:ud   r3.0<1;1,0>:ud    r5.6<0;1,0>:ud   {I@1}
        add3 (8|M0)              r115.0<1>:d   r15.0<1;0>:d      r10.0<1;0>:d      -r24.0<1>:d      {I@1}
        and (8|M0)               r24.0<1>:d    r5.6<0;1,0>:d     r24.0<1;1,0>:d   {Compacted}
        add3 (8|M0)              r114.0<1>:d   r25.0<1;0>:d      -r19.0<1;0>:d     -r24.0<1>:d      {I@1}
        goto (8|M0)                          L824                  L872                
L824:
        join (8|M0)                          L872                                
L840:
        mov (8|M0)               r114.0<1>:d   -1:w                              
        mov (8|M0)               r115.0<1>:d   -1:w                              
L872:
        join (8|M0)                          L9424                                
L888:
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r2.0<1>:ud    4:w                              
(W)     mul (8|M0)               acc0.0<1>:d   r114.0<1;1,0>:d   r6.10<0;1,0>:uw  {Compacted,I@5}
        mach (8|M0)              r4.0<1>:d     r114.0<1;1,0>:d   r6.5<0;1,0>:d    {Compacted}
(W)     send.ugm (1|M0)          r3       r2      null:0  a0.0        0x22108500           {ExBSO,A@3,$1} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     and (1|M0)               r2.0<1>:d     r6.0<0;1,0>:d     2:w               {Compacted,$1.src}
        add (8|M0)               acc0.0<1>:d   r4.0<1;1,0>:d     r115.0<1;1,0>:d  {I@2}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r2.0<0;1,0>:d     0:w               {I@2}
        shl (8|M0)               r113.0<1>:d   acc0.0<1;1,0>:d   3:w              
(W)     sel (1|M0)    (lt)f0.0   r3.1<1>:ud    r5.6<0;1,0>:ud    r3.0<0;1,0>:ud   {$1.dst}
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r3.0<0;1,0>:ud    r114.0<1;1,0>:ud
(W)     add (1|M0)               r5.0<1>:d     r3.1<0;1,0>:d     -1:w               {Compacted,I@2}
        sel (8|M0)    (lt)f0.0   r7.0<1>:ud    r114.0<1;1,0>:ud  r5.0<0;1,0>:ud   {Compacted,I@1}
(W)     mul (8|M0)               acc0.0<1>:d   r7.0<1;1,0>:d     r6.10<0;1,0>:uw  {Compacted,I@1}
        mach (8|M0)              r7.0<1>:d     r7.0<1;1,0>:d     r6.5<0;1,0>:d    {Compacted}
        add (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     r115.0<1;1,0>:d  {Compacted,I@1}
        shl (8|M0)               r75.0<1>:d    r7.0<1;1,0>:d     7:w               {Compacted,I@1}
(f0.1)  goto (8|M0)                          L4384                  L4384                
L1104:
(W)     mov (1|M0)               a0.0<1>:ud    r6.1<0;1,0>:d                    {A@1}
        add (8|M0)               r2.0<1>:d     r75.0<1;1,0>:d    16:w               {Compacted,I@3}
        add (8|M0)               r3.0<1>:d     r75.0<1;1,0>:d    32:w               {Compacted}
        add (8|M0)               r4.0<1>:d     r75.0<1;1,0>:d    48:w               {Compacted}
        add (8|M0)               r7.0<1>:d     r75.0<1;1,0>:d    64:w               {Compacted}
        send.ugm (8|M0)          r11      r75     null:0  a0.0        0x22403500           {ExBSO,$4} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r15      r2      null:0  a0.0        0x22403500           {ExBSO,A@4,$5} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        add (8|M0)               r8.0<1>:d     r75.0<1;1,0>:d    80:w               {Compacted}
        add (8|M0)               r9.0<1>:d     r75.0<1;1,0>:d    96:w               {Compacted}
        add (8|M0)               r10.0<1>:d    r75.0<1;1,0>:d    112:w               {Compacted}
        send.ugm (8|M0)          r19      r3      null:0  a0.0        0x22403500           {ExBSO,A@6,$6} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r23      r4      null:0  a0.0        0x22403500           {ExBSO,A@5,$7} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r27      r7      null:0  a0.0        0x22403500           {ExBSO,A@4,$8} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r31      r8      null:0  a0.0        0x22403500           {ExBSO,A@3,$9} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r35      r9      null:0  a0.0        0x22403500           {ExBSO,A@2,$10} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r39      r10     null:0  a0.0        0x22403500           {ExBSO,A@1,$11} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r6.2<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r43      r75     null:0  a0.0        0x22403500           {ExBSO,$12} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r47      r2      null:0  a0.0        0x22403500           {ExBSO,$13} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r51      r3      null:0  a0.0        0x22403500           {ExBSO,$14} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r55      r4      null:0  a0.0        0x22403500           {ExBSO,$15} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r59      r7      null:0  a0.0        0x22403500           {ExBSO,$0} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r63      r8      null:0  a0.0        0x22403500           {ExBSO,$1} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r67      r9      null:0  a0.0        0x22403500           {ExBSO,$2} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r71      r10     null:0  a0.0        0x22403500           {ExBSO,$3} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$12.src}
        mul (8|M0)               r75.0<1>:f    r11.0<1;1,0>:f    -1.442695e+00:f               {$4.dst}
        mul (8|M0)               r76.0<1>:f    r12.0<1;1,0>:f    -1.442695e+00:f              
        mul (8|M0)               r77.0<1>:f    r13.0<1;1,0>:f    -1.442695e+00:f              
        mul (8|M0)               r78.0<1>:f    r14.0<1;1,0>:f    -1.442695e+00:f              
        mul (8|M0)               r79.0<1>:f    r15.0<1;1,0>:f    -1.442695e+00:f               {$5.dst}
        mul (8|M0)               r80.0<1>:f    r16.0<1;1,0>:f    -1.442695e+00:f              
        mul (8|M0)               r2.0<1>:f     r17.0<1;1,0>:f    -1.442695e+00:f               {$13.src}
        mul (8|M0)               r3.0<1>:f     r18.0<1;1,0>:f    -1.442695e+00:f               {$14.src}
        sync.nop                             null                             {Compacted,$15.src}
        mul (8|M0)               r4.0<1>:f     r19.0<1;1,0>:f    -1.442695e+00:f               {$6.dst}
        mul (8|M0)               r7.0<1>:f     r20.0<1;1,0>:f    -1.442695e+00:f               {$0.src}
        mul (8|M0)               r8.0<1>:f     r21.0<1;1,0>:f    -1.442695e+00:f               {$1.src}
        mul (8|M0)               r9.0<1>:f     r22.0<1;1,0>:f    -1.442695e+00:f               {$2.src}
        sync.nop                             null                             {Compacted,$3.src}
        mul (8|M0)               r10.0<1>:f    r23.0<1;1,0>:f    -1.442695e+00:f               {$7.dst}
        mul (8|M0)               r81.0<1>:f    r24.0<1;1,0>:f    -1.442695e+00:f              
        mul (8|M0)               r82.0<1>:f    r25.0<1;1,0>:f    -1.442695e+00:f              
        mul (8|M0)               r83.0<1>:f    r26.0<1;1,0>:f    -1.442695e+00:f              
        mul (8|M0)               r84.0<1>:f    r27.0<1;1,0>:f    -1.442695e+00:f               {$8.dst}
        mul (8|M0)               r85.0<1>:f    r28.0<1;1,0>:f    -1.442695e+00:f              
        mul (8|M0)               r86.0<1>:f    r29.0<1;1,0>:f    -1.442695e+00:f              
        mul (8|M0)               r87.0<1>:f    r30.0<1;1,0>:f    -1.442695e+00:f              
        math.exp (8|M0)          r100.0<1>:f   r75.0<1;1,0>:f                   {$4}
        math.exp (8|M0)          r101.0<1>:f   r76.0<1;1,0>:f                   {$5}
        math.exp (8|M0)          r102.0<1>:f   r77.0<1;1,0>:f                   {$6}
        math.exp (8|M0)          r103.0<1>:f   r78.0<1;1,0>:f                   {$7}
        mul (8|M0)               r88.0<1>:f    r31.0<1;1,0>:f    -1.442695e+00:f               {$9.dst}
        math.exp (8|M0)          r104.0<1>:f   r79.0<1;1,0>:f                   {$8}
        mul (8|M0)               r89.0<1>:f    r32.0<1;1,0>:f    -1.442695e+00:f              
        math.exp (8|M0)          r105.0<1>:f   r80.0<1;1,0>:f                   {$9}
        mul (8|M0)               r90.0<1>:f    r33.0<1;1,0>:f    -1.442695e+00:f              
        mul (8|M0)               r91.0<1>:f    r34.0<1;1,0>:f    -1.442695e+00:f              
        math.exp (8|M0)          r106.0<1>:f   r2.0<1;1,0>:f                    {$4}
        mul (8|M0)               r92.0<1>:f    r35.0<1;1,0>:f    -1.442695e+00:f               {$10.dst}
        mul (8|M0)               r93.0<1>:f    r36.0<1;1,0>:f    -1.442695e+00:f              
        mul (8|M0)               r94.0<1>:f    r37.0<1;1,0>:f    -1.442695e+00:f              
        mul (8|M0)               r95.0<1>:f    r38.0<1;1,0>:f    -1.442695e+00:f              
        math.exp (8|M0)          r107.0<1>:f   r3.0<1;1,0>:f                    {$10}
        mul (8|M0)               r96.0<1>:f    r39.0<1;1,0>:f    -1.442695e+00:f               {$11.dst}
        mul (8|M0)               r97.0<1>:f    r40.0<1;1,0>:f    -1.442695e+00:f              
        mul (8|M0)               r98.0<1>:f    r41.0<1;1,0>:f    -1.442695e+00:f              
        mul (8|M0)               r99.0<1>:f    r42.0<1;1,0>:f    -1.442695e+00:f              
        math.exp (8|M0)          r108.0<1>:f   r4.0<1;1,0>:f                    {$11}
        math.exp (8|M0)          r109.0<1>:f   r7.0<1;1,0>:f                    {$5}
        math.exp (8|M0)          r110.0<1>:f   r8.0<1;1,0>:f                    {$6}
        math.exp (8|M0)          r111.0<1>:f   r9.0<1;1,0>:f                    {$12}
        math.exp (8|M0)          r75.0<1>:f    r10.0<1;1,0>:f                   {$13}
        math.exp (8|M0)          r76.0<1>:f    r81.0<1;1,0>:f                   {$14}
        math.exp (8|M0)          r77.0<1>:f    r82.0<1;1,0>:f                   {$15}
        math.exp (8|M0)          r78.0<1>:f    r83.0<1;1,0>:f                   {$0}
        math.exp (8|M0)          r79.0<1>:f    r84.0<1;1,0>:f                   {$1}
        math.exp (8|M0)          r80.0<1>:f    r85.0<1;1,0>:f                   {$2}
        math.exp (8|M0)          r2.0<1>:f     r86.0<1;1,0>:f                   {$3}
        math.exp (8|M0)          r3.0<1>:f     r87.0<1;1,0>:f                   {$7}
        math.exp (8|M0)          r4.0<1>:f     r88.0<1;1,0>:f                   {$8}
        math.exp (8|M0)          r7.0<1>:f     r89.0<1;1,0>:f                   {@7,$9}
        math.exp (8|M0)          r8.0<1>:f     r90.0<1;1,0>:f                   {@7,$4}
        math.exp (8|M0)          r9.0<1>:f     r91.0<1;1,0>:f                   {@7,$10}
        math.exp (8|M0)          r10.0<1>:f    r92.0<1;1,0>:f                   {@7,$11}
        math.exp (8|M0)          r81.0<1>:f    r93.0<1;1,0>:f                   {@7,$5}
        math.exp (8|M0)          r82.0<1>:f    r94.0<1;1,0>:f                   {@6,$6}
        math.exp (8|M0)          r83.0<1>:f    r95.0<1;1,0>:f                   {@5,$12}
        math.exp (8|M0)          r84.0<1>:f    r96.0<1;1,0>:f                   {@4,$13}
        math.exp (8|M0)          r85.0<1>:f    r97.0<1;1,0>:f                   {@3,$14}
        add (8|M0)               r100.0<1>:f   r100.0<1;1,0>:f   1.0:f               {Compacted,$4.dst}
        math.exp (8|M0)          r86.0<1>:f    r98.0<1;1,0>:f                   {@3,$0}
        add (8|M0)               r101.0<1>:f   r101.0<1;1,0>:f   1.0:f               {Compacted,$5.dst}
        math.exp (8|M0)          r87.0<1>:f    r99.0<1;1,0>:f                   {@3,$15}
        add (8|M0)               r102.0<1>:f   r102.0<1;1,0>:f   1.0:f               {Compacted,$6.dst}
        add (8|M0)               r103.0<1>:f   r103.0<1;1,0>:f   1.0:f               {Compacted,$7.dst}
        add (8|M0)               r104.0<1>:f   r104.0<1;1,0>:f   1.0:f               {Compacted,$8.dst}
        add (8|M0)               r105.0<1>:f   r105.0<1;1,0>:f   1.0:f               {Compacted,$9.dst}
        add (8|M0)               r106.0<1>:f   r106.0<1;1,0>:f   1.0:f               {Compacted,$4.dst}
        add (8|M0)               r107.0<1>:f   r107.0<1;1,0>:f   1.0:f               {Compacted,$10.dst}
        add (8|M0)               r108.0<1>:f   r108.0<1;1,0>:f   1.0:f               {Compacted,$11.dst}
        add (8|M0)               r109.0<1>:f   r109.0<1;1,0>:f   1.0:f               {Compacted,$5.dst}
        add (8|M0)               r110.0<1>:f   r110.0<1;1,0>:f   1.0:f               {Compacted,$6.dst}
        add (8|M0)               r111.0<1>:f   r111.0<1;1,0>:f   1.0:f               {Compacted,$12.dst}
        add (8|M0)               r75.0<1>:f    r75.0<1;1,0>:f    1.0:f               {Compacted,$13.dst}
        add (8|M0)               r76.0<1>:f    r76.0<1;1,0>:f    1.0:f               {Compacted,$14.dst}
        add (8|M0)               r77.0<1>:f    r77.0<1;1,0>:f    1.0:f               {Compacted,$15.dst}
        add (8|M0)               r78.0<1>:f    r78.0<1;1,0>:f    1.0:f               {Compacted,$0.dst}
        add (8|M0)               r79.0<1>:f    r79.0<1;1,0>:f    1.0:f               {Compacted,$1.dst}
        add (8|M0)               r80.0<1>:f    r80.0<1;1,0>:f    1.0:f               {Compacted,$2.dst}
        add (8|M0)               r2.0<1>:f     r2.0<1;1,0>:f     1.0:f               {Compacted,$3.dst}
        add (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,$7.dst}
        add (8|M0)               r4.0<1>:f     r4.0<1;1,0>:f     1.0:f               {Compacted,$8.dst}
        add (8|M0)               r7.0<1>:f     r7.0<1;1,0>:f     1.0:f               {Compacted,$9.dst}
        add (8|M0)               r8.0<1>:f     r8.0<1;1,0>:f     1.0:f               {Compacted,$4.dst}
        add (8|M0)               r9.0<1>:f     r9.0<1;1,0>:f     1.0:f               {Compacted,$10.dst}
        add (8|M0)               r10.0<1>:f    r10.0<1;1,0>:f    1.0:f               {Compacted,$11.dst}
        add (8|M0)               r81.0<1>:f    r81.0<1;1,0>:f    1.0:f               {Compacted,$5.dst}
        add (8|M0)               r82.0<1>:f    r82.0<1;1,0>:f    1.0:f               {Compacted,$6.dst}
        add (8|M0)               r83.0<1>:f    r83.0<1;1,0>:f    1.0:f               {Compacted,$12.dst}
        add (8|M0)               r84.0<1>:f    r84.0<1;1,0>:f    1.0:f               {Compacted,$13.dst}
        add (8|M0)               r85.0<1>:f    r85.0<1;1,0>:f    1.0:f               {Compacted,$14.dst}
        add (8|M0)               r86.0<1>:f    r86.0<1;1,0>:f    1.0:f               {Compacted,$0.dst}
        add (8|M0)               r87.0<1>:f    r87.0<1;1,0>:f    1.0:f               {Compacted,$15.dst}
        math.inv (8|M0)          r100.0<1>:f   r100.0<1;1,0>:f                  {$7}
        math.inv (8|M0)          r101.0<1>:f   r101.0<1;1,0>:f                  {$8}
        math.inv (8|M0)          r102.0<1>:f   r102.0<1;1,0>:f                  {$9}
        math.inv (8|M0)          r103.0<1>:f   r103.0<1;1,0>:f                  {$10}
        math.inv (8|M0)          r104.0<1>:f   r104.0<1;1,0>:f                  {$11}
        math.inv (8|M0)          r105.0<1>:f   r105.0<1;1,0>:f                  {$4}
        math.inv (8|M0)          r106.0<1>:f   r106.0<1;1,0>:f                  {$5}
        math.inv (8|M0)          r107.0<1>:f   r107.0<1;1,0>:f                  {$6}
        math.inv (8|M0)          r108.0<1>:f   r108.0<1;1,0>:f                  {$1}
        math.inv (8|M0)          r109.0<1>:f   r109.0<1;1,0>:f                  {$2}
        math.inv (8|M0)          r110.0<1>:f   r110.0<1;1,0>:f                  {$3}
        math.inv (8|M0)          r111.0<1>:f   r111.0<1;1,0>:f                  {$12}
        math.inv (8|M0)          r75.0<1>:f    r75.0<1;1,0>:f                   {$13}
        math.inv (8|M0)          r76.0<1>:f    r76.0<1;1,0>:f                   {$14}
        math.inv (8|M0)          r77.0<1>:f    r77.0<1;1,0>:f                   {$0}
        math.inv (8|M0)          r78.0<1>:f    r78.0<1;1,0>:f                   {$15}
        math.inv (8|M0)          r79.0<1>:f    r79.0<1;1,0>:f                   {$7}
        math.inv (8|M0)          r80.0<1>:f    r80.0<1;1,0>:f                   {$8}
        math.inv (8|M0)          r2.0<1>:f     r2.0<1;1,0>:f                    {$9}
        math.inv (8|M0)          r3.0<1>:f     r3.0<1;1,0>:f                    {$10}
        math.inv (8|M0)          r4.0<1>:f     r4.0<1;1,0>:f                    {$11}
        math.inv (8|M0)          r7.0<1>:f     r7.0<1;1,0>:f                    {@7,$4}
        sync.nop                             null                             {Compacted,F@7}
        math.inv (8|M0)          r8.0<1>:f     r8.0<1;1,0>:f                    {$5}
        sync.nop                             null                             {Compacted,F@7}
        math.inv (8|M0)          r9.0<1>:f     r9.0<1;1,0>:f                    {$6}
        sync.nop                             null                             {Compacted,F@7}
        math.inv (8|M0)          r10.0<1>:f    r10.0<1;1,0>:f                   {$1}
        sync.nop                             null                             {Compacted,F@7}
        math.inv (8|M0)          r81.0<1>:f    r81.0<1;1,0>:f                   {$2}
        sync.nop                             null                             {Compacted,F@6}
        math.inv (8|M0)          r82.0<1>:f    r82.0<1;1,0>:f                   {$3}
        sync.nop                             null                             {Compacted,F@5}
        math.inv (8|M0)          r83.0<1>:f    r83.0<1;1,0>:f                   {$12}
        sync.nop                             null                             {Compacted,F@4}
        math.inv (8|M0)          r84.0<1>:f    r84.0<1;1,0>:f                   {$13}
        sync.nop                             null                             {Compacted,F@3}
        math.inv (8|M0)          r85.0<1>:f    r85.0<1;1,0>:f                   {$14}
        mul (8|M0)               r100.0<1>:f   r11.0<1;1,0>:f    r100.0<1;1,0>:f  {Compacted,$7.dst}
        sync.nop                             null                             {Compacted,F@3}
        math.inv (8|M0)          r86.0<1>:f    r86.0<1;1,0>:f                   {$15}
        mul (8|M0)               r101.0<1>:f   r12.0<1;1,0>:f    r101.0<1;1,0>:f  {Compacted,$8.dst}
        sync.nop                             null                             {Compacted,F@3}
        math.inv (8|M0)          r87.0<1>:f    r87.0<1;1,0>:f                   {$0}
        mul (8|M0)               acc2.0<1>:f   r13.0<1;1,0>:f    r102.0<1;1,0>:f  {Compacted,$9.dst}
        mul (8|M0)               acc3.0<1>:f   r14.0<1;1,0>:f    r103.0<1;1,0>:f  {Compacted,$10.dst}
        mul (8|M0)               acc0.0<1>:f   r15.0<1;1,0>:f    r104.0<1;1,0>:f  {Compacted,$11.dst}
        mul (8|M0)               acc1.0<1>:f   r16.0<1;1,0>:f    r105.0<1;1,0>:f  {Compacted,$4.dst}
        mul (8|M0)               r106.0<1>:f   r17.0<1;1,0>:f    r106.0<1;1,0>:f  {Compacted,$5.dst}
        mul (8|M0)               r107.0<1>:f   r18.0<1;1,0>:f    r107.0<1;1,0>:f  {Compacted,$6.dst}
        mul (8|M0)               r108.0<1>:f   r19.0<1;1,0>:f    r108.0<1;1,0>:f  {Compacted,$1.dst}
        mul (8|M0)               r109.0<1>:f   r20.0<1;1,0>:f    r109.0<1;1,0>:f  {Compacted,$2.dst}
        mul (8|M0)               r110.0<1>:f   r21.0<1;1,0>:f    r110.0<1;1,0>:f  {Compacted,$3.dst}
        mul (8|M0)               r111.0<1>:f   r22.0<1;1,0>:f    r111.0<1;1,0>:f  {Compacted,$12.dst}
        mul (8|M0)               r75.0<1>:f    r23.0<1;1,0>:f    r75.0<1;1,0>:f   {Compacted,$13.dst}
        mul (8|M0)               r76.0<1>:f    r24.0<1;1,0>:f    r76.0<1;1,0>:f   {Compacted,$14.dst}
        mul (8|M0)               r77.0<1>:f    r25.0<1;1,0>:f    r77.0<1;1,0>:f   {Compacted,$0.dst}
        mul (8|M0)               r78.0<1>:f    r26.0<1;1,0>:f    r78.0<1;1,0>:f   {Compacted,$15.dst}
        mul (8|M0)               r79.0<1>:f    r27.0<1;1,0>:f    r79.0<1;1,0>:f   {Compacted,$7.dst}
        mul (8|M0)               r80.0<1>:f    r28.0<1;1,0>:f    r80.0<1;1,0>:f   {Compacted,$8.dst}
        mul (8|M0)               r2.0<1>:f     r29.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted,$9.dst}
        mul (8|M0)               r3.0<1>:f     r30.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$10.dst}
        mul (8|M0)               r4.0<1>:f     r31.0<1;1,0>:f    r4.0<1;1,0>:f    {Compacted,$11.dst}
        mul (8|M0)               r7.0<1>:f     r32.0<1;1,0>:f    r7.0<1;1,0>:f    {Compacted,$4.dst}
        mul (8|M0)               r8.0<1>:f     r33.0<1;1,0>:f    r8.0<1;1,0>:f    {Compacted,$5.dst}
        mul (8|M0)               r9.0<1>:f     r34.0<1;1,0>:f    r9.0<1;1,0>:f    {Compacted,$6.dst}
        mul (8|M0)               r10.0<1>:f    r35.0<1;1,0>:f    r10.0<1;1,0>:f   {Compacted,$1.dst}
        mul (8|M0)               r81.0<1>:f    r36.0<1;1,0>:f    r81.0<1;1,0>:f   {Compacted,$2.dst}
        mul (8|M0)               r82.0<1>:f    r37.0<1;1,0>:f    r82.0<1;1,0>:f   {Compacted,$3.dst}
        mul (8|M0)               r83.0<1>:f    r38.0<1;1,0>:f    r83.0<1;1,0>:f   {Compacted,$12.dst}
        mul (8|M0)               r84.0<1>:f    r39.0<1;1,0>:f    r84.0<1;1,0>:f   {Compacted,$13.dst}
        mul (8|M0)               r85.0<1>:f    r40.0<1;1,0>:f    r85.0<1;1,0>:f   {Compacted,$14.dst}
        mul (8|M0)               r86.0<1>:f    r41.0<1;1,0>:f    r86.0<1;1,0>:f   {Compacted,$15.dst}
        mul (8|M0)               r87.0<1>:f    r42.0<1;1,0>:f    r87.0<1;1,0>:f   {Compacted,$0.dst}
        mul (8|M0)               r100.0<1>:f   r100.0<1;1,0>:f   r43.0<1;1,0>:f   {Compacted,$12.dst}
        mul (8|M0)               r101.0<1>:f   r101.0<1;1,0>:f   r44.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r45.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc3.0<1>:f   acc3.0<1;1,0>:f   r46.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r47.0<1;1,0>:f   {Compacted,$13.dst}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r48.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r106.0<1>:f   r106.0<1;1,0>:f   r49.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r107.0<1>:f   r107.0<1;1,0>:f   r50.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r108.0<1>:f   r108.0<1;1,0>:f   r51.0<1;1,0>:f   {Compacted,$14.dst}
        mul (8|M0)               r109.0<1>:f   r109.0<1;1,0>:f   r52.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r110.0<1>:f   r110.0<1;1,0>:f   r53.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r111.0<1>:f   r111.0<1;1,0>:f   r54.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r75.0<1>:f    r75.0<1;1,0>:f    r55.0<1;1,0>:f   {Compacted,$15.dst}
        mul (8|M0)               r76.0<1>:f    r76.0<1;1,0>:f    r56.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r77.0<1>:f    r77.0<1;1,0>:f    r57.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r78.0<1>:f    r78.0<1;1,0>:f    r58.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r79.0<1>:f    r79.0<1;1,0>:f    r59.0<1;1,0>:f   {Compacted,$0.dst}
        mul (8|M0)               r80.0<1>:f    r80.0<1;1,0>:f    r60.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r2.0<1>:f     r2.0<1;1,0>:f     r61.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     r62.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r4.0<1>:f     r4.0<1;1,0>:f     r63.0<1;1,0>:f   {Compacted,$1.dst}
        mul (8|M0)               r7.0<1>:f     r7.0<1;1,0>:f     r64.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r8.0<1>:f     r8.0<1;1,0>:f     r65.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r9.0<1>:f     r9.0<1;1,0>:f     r66.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r10.0<1>:f    r10.0<1;1,0>:f    r67.0<1;1,0>:f   {Compacted,$2.dst}
        mul (8|M0)               r81.0<1>:f    r81.0<1;1,0>:f    r68.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r82.0<1>:f    r82.0<1;1,0>:f    r69.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r83.0<1>:f    r83.0<1;1,0>:f    r70.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r84.0<1>:f    r84.0<1;1,0>:f    r71.0<1;1,0>:f   {Compacted,$3.dst}
        mul (8|M0)               r85.0<1>:f    r85.0<1;1,0>:f    r72.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r86.0<1>:f    r86.0<1;1,0>:f    r73.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r87.0<1>:f    r87.0<1;1,0>:f    r74.0<1;1,0>:f   {Compacted}
(f0.0)  sel (8|M0)               r15.0<1>:f    r100.0<1;1,0>:f   0.0:f              
(f0.0)  sel (8|M0)               r16.0<1>:f    r101.0<1;1,0>:f   0.0:f              
(f0.0)  sel (8|M0)               r17.0<1>:f    acc2.0<1;1,0>:f   0.0:f              
(f0.0)  sel (8|M0)               r18.0<1>:f    acc3.0<1;1,0>:f   0.0:f              
(f0.0)  sel (8|M0)               r11.0<1>:f    acc0.0<1;1,0>:f   0.0:f              
(f0.0)  sel (8|M0)               r12.0<1>:f    acc1.0<1;1,0>:f   0.0:f              
(f0.0)  sel (8|M0)               r13.0<1>:f    r106.0<1;1,0>:f   0.0:f              
(f0.0)  sel (8|M0)               r14.0<1>:f    r107.0<1;1,0>:f   0.0:f              
(f0.0)  sel (8|M0)               r19.0<1>:f    r108.0<1;1,0>:f   0.0:f              
(f0.0)  sel (8|M0)               r20.0<1>:f    r109.0<1;1,0>:f   0.0:f              
(f0.0)  sel (8|M0)               r21.0<1>:f    r110.0<1;1,0>:f   0.0:f              
(f0.0)  sel (8|M0)               r22.0<1>:f    r111.0<1;1,0>:f   0.0:f              
(f0.0)  sel (8|M0)               r23.0<1>:f    r75.0<1;1,0>:f    0.0:f              
(f0.0)  sel (8|M0)               r24.0<1>:f    r76.0<1;1,0>:f    0.0:f              
(f0.0)  sel (8|M0)               r25.0<1>:f    r77.0<1;1,0>:f    0.0:f              
(f0.0)  sel (8|M0)               r26.0<1>:f    r78.0<1;1,0>:f    0.0:f              
(f0.0)  sel (8|M0)               r27.0<1>:f    r79.0<1;1,0>:f    0.0:f              
(f0.0)  sel (8|M0)               r28.0<1>:f    r80.0<1;1,0>:f    0.0:f              
(f0.0)  sel (8|M0)               r29.0<1>:f    r2.0<1;1,0>:f     0.0:f              
(f0.0)  sel (8|M0)               r30.0<1>:f    r3.0<1;1,0>:f     0.0:f              
(f0.0)  sel (8|M0)               r31.0<1>:f    r4.0<1;1,0>:f     0.0:f              
(f0.0)  sel (8|M0)               r32.0<1>:f    r7.0<1;1,0>:f     0.0:f              
(f0.0)  sel (8|M0)               r33.0<1>:f    r8.0<1;1,0>:f     0.0:f              
(f0.0)  sel (8|M0)               r34.0<1>:f    r9.0<1;1,0>:f     0.0:f              
(f0.0)  sel (8|M0)               r35.0<1>:f    r10.0<1;1,0>:f    0.0:f              
(f0.0)  sel (8|M0)               r36.0<1>:f    r81.0<1;1,0>:f    0.0:f              
(f0.0)  sel (8|M0)               r37.0<1>:f    r82.0<1;1,0>:f    0.0:f              
(f0.0)  sel (8|M0)               r38.0<1>:f    r83.0<1;1,0>:f    0.0:f              
(f0.0)  sel (8|M0)               r46.0<1>:f    r84.0<1;1,0>:f    0.0:f              
(f0.0)  sel (8|M0)               r45.0<1>:f    r85.0<1;1,0>:f    0.0:f              
(f0.0)  sel (8|M0)               r44.0<1>:f    r86.0<1;1,0>:f    0.0:f              
(f0.0)  sel (8|M0)               r43.0<1>:f    r87.0<1;1,0>:f    0.0:f              
        goto (8|M0)                          L4384                  L5104                
L4384:
        join (8|M0)                          L5104                                
L4400:
(~f0.0) goto (8|M0)                          L4632                  L4632                
L4416:
(W)     mov (1|M0)               a0.0<1>:ud    r6.1<0;1,0>:d                    {A@1}
        add (8|M0)               r2.0<1>:d     r75.0<1;1,0>:d    16:w               {Compacted}
        add (8|M0)               r3.0<1>:d     r75.0<1;1,0>:d    32:w               {Compacted}
        add (8|M0)               r4.0<1>:d     r75.0<1;1,0>:d    48:w               {Compacted}
        add (8|M0)               r7.0<1>:d     r75.0<1;1,0>:d    64:w               {Compacted,F@7}
        add (8|M0)               r8.0<1>:d     r75.0<1;1,0>:d    80:w               {Compacted,F@7}
        add (8|M0)               r9.0<1>:d     r75.0<1;1,0>:d    96:w               {Compacted,F@7}
        add (8|M0)               r10.0<1>:d    r75.0<1;1,0>:d    112:w               {Compacted,F@7}
        send.ugm (8|M0)          r15      r75     null:0  a0.0        0x22403500           {ExBSO,$7} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r11      r2      null:0  a0.0        0x22403500           {ExBSO,A@7,$8} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r19      r3      null:0  a0.0        0x22403500           {ExBSO,A@6,$9} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r23      r4      null:0  a0.0        0x22403500           {ExBSO,A@5,$10} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r27      r7      null:0  a0.0        0x22403500           {ExBSO,A@4,$11} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r31      r8      null:0  a0.0        0x22403500           {ExBSO,A@3,$12} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r35      r9      null:0  a0.0        0x22403500           {ExBSO,A@2,$13} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r39      r10     null:0  a0.0        0x22403500           {ExBSO,A@1,$14} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        goto (8|M0)                          L4632                  L5032                
L4632:
        join (8|M0)                          L5032                                
L4648:
        mov (8|M0)               r35.0<1>:ud   0x0:ud                              {$13.dst}
        mov (8|M0)               r36.0<1>:ud   0x0:ud                             
        mov (8|M0)               r37.0<1>:ud   0x0:ud                             
        mov (8|M0)               r38.0<1>:ud   0x0:ud                             
        mov (8|M0)               r27.0<1>:ud   0x0:ud                              {$11.dst}
        mov (8|M0)               r28.0<1>:ud   0x0:ud                             
        mov (8|M0)               r29.0<1>:ud   0x0:ud                             
        mov (8|M0)               r30.0<1>:ud   0x0:ud                             
        mov (8|M0)               r19.0<1>:ud   0x0:ud                              {$9.dst}
        mov (8|M0)               r20.0<1>:ud   0x0:ud                             
        mov (8|M0)               r21.0<1>:ud   0x0:ud                             
        mov (8|M0)               r22.0<1>:ud   0x0:ud                             
        mov (8|M0)               r15.0<1>:ud   0x0:ud                              {$7.dst}
        mov (8|M0)               r16.0<1>:ud   0x0:ud                             
        mov (8|M0)               r17.0<1>:ud   0x0:ud                             
        mov (8|M0)               r18.0<1>:ud   0x0:ud                             
        mov (8|M0)               r11.0<1>:f    0.0:f                               {Compacted,$8.dst}
        mov (8|M0)               r12.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r13.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r14.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r23.0<1>:f    0.0:f                               {Compacted,$10.dst}
        mov (8|M0)               r24.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r25.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r26.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r31.0<1>:f    0.0:f                               {Compacted,$12.dst}
        mov (8|M0)               r32.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r33.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r34.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r39.0<1>:f    0.0:f                               {Compacted,$14.dst}
        mov (8|M0)               r40.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r41.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r42.0<1>:f    0.0:f                               {Compacted}
L5032:
        join (8|M0)                          L5104                                
L5048:
        sync.nop                             null                             {Compacted,$14.dst}
        mov (8|M0)               r46.0<1>:ud   r39.0<1;1,0>:ud                  {F@4}
        mov (8|M0)               r45.0<1>:ud   r40.0<1;1,0>:ud                  {F@3}
        mov (8|M0)               r44.0<1>:f    r41.0<1;1,0>:f                   {Compacted,F@2}
        mov (8|M0)               r43.0<1>:f    r42.0<1;1,0>:f                   {Compacted,F@2}
L5104:
        join (8|M0)                          L9424                                
L5120:
        sync.nop                             null                             {Compacted,$7.dst}
        mov (8|M0)               r55.0<1>:ud   r15.0<1;1,0>:ud                  {I@7}
        mov (8|M0)               r57.0<1>:ud   r16.0<1;1,0>:ud                  {I@7}
        mov (8|M0)               r56.0<1>:ud   r17.0<1;1,0>:ud                  {I@7}
        mov (8|M0)               r15.0<1>:ud   r18.0<1;1,0>:ud                  {I@7}
        mov (8|M0)               r60.0<1>:ud   r11.0<1;1,0>:ud                  {$8.dst}
        mov (8|M0)               r59.0<1>:ud   r12.0<1;1,0>:ud                 
        mov (8|M0)               r58.0<1>:ud   r13.0<1;1,0>:ud                 
        mov (8|M0)               r54.0<1>:ud   r14.0<1;1,0>:ud                 
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   (abs)r55.0<1;1,0>:f  (abs)r57.0<1;1,0>:f {Compacted,A@7}
        sel (8|M0)    (ge)f0.0   acc3.0<1>:f   (abs)r56.0<1;1,0>:f  (abs)r15.0<1;1,0>:f {Compacted,A@5}
        mov (8|M0)               r53.0<1>:ud   r19.0<1;1,0>:ud                  {$9.dst}
        mov (8|M0)               r52.0<1>:ud   r20.0<1;1,0>:ud                 
        mov (8|M0)               r51.0<1>:ud   r21.0<1;1,0>:ud                 
        mov (8|M0)               r50.0<1>:ud   r22.0<1;1,0>:ud                 
        sel (8|M0)    (ge)f0.0   acc2.0<1>:f   (abs)r60.0<1;1,0>:f  (abs)r59.0<1;1,0>:f {Compacted,A@7}
        sel (8|M0)    (ge)f0.0   acc1.0<1>:f   (abs)r58.0<1;1,0>:f  (abs)r54.0<1;1,0>:f {Compacted,A@5}
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   acc0.0<1;1,0>:f   acc3.0<1;1,0>:f 
        mov (8|M0)               r49.0<1>:ud   r23.0<1;1,0>:ud                  {$10.dst}
        mov (8|M0)               r48.0<1>:ud   r24.0<1;1,0>:ud                 
        mov (8|M0)               r47.0<1>:ud   r25.0<1;1,0>:ud                 
        mov (8|M0)               r20.0<1>:ud   r26.0<1;1,0>:ud                 
        sel (8|M0)    (ge)f0.0   acc1.0<1>:f   acc2.0<1;1,0>:f   acc1.0<1;1,0>:f 
        sel (8|M0)    (ge)f0.0   acc2.0<1>:f   (abs)r53.0<1;1,0>:f  (abs)r52.0<1;1,0>:f {Compacted,A@7}
        sel (8|M0)    (ge)f0.0   acc3.0<1>:f   (abs)r51.0<1;1,0>:f  (abs)r50.0<1;1,0>:f {Compacted,A@5}
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   acc0.0<1;1,0>:f   0.0:f               {Compacted}
        sync.allwr                           ($11,$14)                
        mov (8|M0)               r42.0<1>:ud   r27.0<1;1,0>:ud                  {F@7}
        mov (8|M0)               r41.0<1>:ud   r28.0<1;1,0>:ud                 
        mov (8|M0)               r40.0<1>:ud   r29.0<1;1,0>:ud                 
        mov (8|M0)               r39.0<1>:f    r30.0<1;1,0>:f                   {Compacted}
        sync.nop                             null                             {Compacted,$12.src}
        sel (8|M0)    (ge)f0.0   r8.0<1>:f     (abs)r47.0<1;1,0>:f  (abs)r20.0<1;1,0>:f {Compacted,A@4}
        sel (8|M0)    (ge)f0.0   r4.0<1>:f     acc2.0<1;1,0>:f   acc3.0<1;1,0>:f 
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        sel (8|M0)    (ge)f0.0   acc1.0<1>:f   (abs)r49.0<1;1,0>:f  (abs)r48.0<1;1,0>:f {Compacted}
        mov (8|M0)               r21.0<1>:f    r34.0<1;1,0>:f                   {Compacted,$12.dst}
        mov (8|M0)               r28.0<1>:f    r33.0<1;1,0>:f                   {Compacted,I@2}
        mov (8|M0)               r29.0<1>:f    r32.0<1;1,0>:f                   {Compacted,I@1}
        mov (8|M0)               r30.0<1>:f    r31.0<1;1,0>:f                   {Compacted}
        sel (8|M0)    (ge)f0.0   acc3.0<1>:f   (abs)r42.0<1;1,0>:f  (abs)r41.0<1;1,0>:f {Compacted}
        sel (8|M0)    (ge)f0.0   acc2.0<1>:f   (abs)r40.0<1;1,0>:f  (abs)r39.0<1;1,0>:f {Compacted,F@7}
        sel (8|M0)    (ge)f0.0   r12.0<1>:f    acc0.0<1;1,0>:f   r4.0<1;1,0>:f    {Compacted,F@7}
        sel (8|M0)    (ge)f0.0   acc1.0<1>:f   acc1.0<1;1,0>:f   r8.0<1;1,0>:f    {Compacted}
        mov (8|M0)               r24.0<1>:f    r38.0<1;1,0>:f                   {Compacted,$13.dst}
        mov (8|M0)               r25.0<1>:f    r37.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r26.0<1>:f    r36.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r27.0<1>:f    r35.0<1;1,0>:f                   {Compacted}
        sel (8|M0)    (ge)f0.0   r4.0<1>:f     acc3.0<1;1,0>:f   acc2.0<1;1,0>:f 
        sel (8|M0)    (ge)f0.0   acc3.0<1>:f   (abs)r30.0<1;1,0>:f  (abs)r29.0<1;1,0>:f {Compacted,F@7}
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   (abs)r28.0<1;1,0>:f  (abs)r21.0<1;1,0>:f {Compacted}
        sel (8|M0)    (ge)f0.0   acc1.0<1>:f   r12.0<1;1,0>:f    acc1.0<1;1,0>:f  {F@7}
        sel (8|M0)    (ge)f0.0   r2.0<1>:f     (abs)r27.0<1;1,0>:f  (abs)r26.0<1;1,0>:f {Compacted,F@5}
        sel (8|M0)    (ge)f0.0   r3.0<1>:f     (abs)r25.0<1;1,0>:f  (abs)r24.0<1;1,0>:f {Compacted}
        sel (8|M0)    (ge)f0.0   r9.0<1>:f     acc3.0<1;1,0>:f   acc0.0<1;1,0>:f 
        sel (8|M0)    (ge)f0.0   acc1.0<1>:f   acc1.0<1;1,0>:f   r4.0<1;1,0>:f    {Compacted,F@7}
        sel (8|M0)    (ge)f0.0   acc3.0<1>:f   (abs)r46.0<1;1,0>:f  (abs)r45.0<1;1,0>:f {Compacted}
        sel (8|M0)    (ge)f0.0   acc2.0<1>:f   (abs)r44.0<1;1,0>:f  (abs)r43.0<1;1,0>:f {Compacted}
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   r2.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,F@5}
        sel (8|M0)    (ge)f0.0   acc1.0<1>:f   acc1.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted,F@5}
        sel (8|M0)    (ge)f0.0   acc2.0<1>:f   acc3.0<1;1,0>:f   acc2.0<1;1,0>:f 
        sel (8|M0)    (ge)f0.0   r10.0<1>:f    acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
(W)     mul (8|M0)               acc0.0<1>:d   r115.0<1;1,0>:d   r5.12<0;1,0>:uw  {Compacted,A@1}
        sel (8|M0)    (ge)f0.0   r2.0<1>:f     r10.0<1;1,0>:f    acc2.0<1;1,0>:f 
(W)     mov (1|M0)               a0.0<1>:ud    r6.3<0;1,0>:d                    {A@1}
        cmp (8|M0)    (gt)f0.0   null<1>:f     r2.0<1;1,0>:f     0.0:f               {F@1}
        mul (8|M0)               r3.0<1>:f     r2.0<1;1,0>:f     7.874016e-03:f              
(W)     mov (1|M0)               r4.0<1>:d     7:w                              
        sync.nop                             null                             {Compacted,F@1}
(f0.0)  math.inv (8|M0)          r2.0<1>:f     r2.0<1;1,0>:f                    {$15}
(f0.0)  mul (8|M0)               r23.0<1>:f    r2.0<1;1,0>:f     127.0:f               {$15.dst}
        mach (8|M0)              r2.0<1>:d     r115.0<1;1,0>:d   r5.6<0;1,0>:d    {Compacted,F@1}
(~f0.0) mov (8|M0)               r23.0<1>:f    0.0:f                              
        add (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     r114.0<1;1,0>:d  {I@1}
        mul (8|M0)               acc2.0<1>:f   r57.0<1;1,0>:f    r23.0<1;1,0>:f   {Compacted,F@1}
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w              
        mul (8|M0)               r9.0<1>:f     r56.0<1;1,0>:f    r23.0<1;1,0>:f   {Compacted}
        sync.nop                             null                             {Compacted,I@1}
        send.ugm (8|M0)          null     r2      r3:1    a0.0        0x22000504           {ExBSO,$0} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        shr (8|M0)               r3.0<1>:ud    r114.0<1;1,0>:ud  3:w               {$0.src}
        rnde (8|M0)              r2.0<1>:f     acc2.0<1;1,0>:f                  {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r3.0<1;1,0>:d     r6.10<0;1,0>:uw  {Compacted,I@1}
        mach (8|M0)              r3.0<1>:d     r3.0<1;1,0>:d     r6.5<0;1,0>:d    {Compacted}
        mul (8|M0)               acc0.0<1>:f   r55.0<1;1,0>:f    r23.0<1;1,0>:f   {Compacted,A@1}
        add (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     r115.0<1;1,0>:d  {Compacted}
        mul (8|M0)               acc1.0<1>:f   r15.0<1;1,0>:f    r23.0<1;1,0>:f   {Compacted}
        rnde (8|M0)              acc2.0<1>:f   r9.0<1;1,0>:f                    {F@4}
        sel (8|M0)    (ge)f0.0   acc3.0<1>:f   r2.0<1;1,0>:f     -127.0:f               {F@4}
        shl (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     6:w               {Compacted,I@1}
        rnde (8|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f                 
        rnde (8|M0)              acc1.0<1>:f   acc1.0<1;1,0>:f                 
        bfn.0xEA (8|M0)          r7.0<1>:ud    r3.0<1;0>:ud      r114.0<1;0>:ud    r4.0<0>:ud       {I@1} // s0|s1&s2
(W)     and (1|M0)               r10.0<1>:d    r6.0<0;1,0>:d     4:w               {Compacted}
        sel (8|M0)    (lt)f0.0   r3.0<1>:f     acc3.0<1;1,0>:f   127.0:f               {I@2}
        sel (8|M0)    (ge)f0.0   acc2.0<1>:f   acc2.0<1;1,0>:f   -127.0:f              
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   acc0.0<1;1,0>:f   -127.0:f              
        sel (8|M0)    (ge)f0.0   acc1.0<1>:f   acc1.0<1;1,0>:f   -127.0:f              
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r10.0<0;1,0>:d    0:w               {I@1}
        mov (8|M0)               r8.0<1>:d     r3.0<1;1,0>:f                    {Compacted,F@4}
        sel (8|M0)    (lt)f0.0   r17.0<1>:f    acc2.0<1;1,0>:f   127.0:f              
        sel (8|M0)    (lt)f0.0   r15.0<1>:f    acc0.0<1;1,0>:f   127.0:f              
        sel (8|M0)    (lt)f0.0   r19.0<1>:f    acc1.0<1;1,0>:f   127.0:f              
        shl (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     8:w               {Compacted,I@1}
        mov (8|M0)               r22.0<1>:d    r17.0<1;1,0>:f                   {Compacted,F@3}
(W)     mov (1|M0)               r11.0<1>:d    255:w                              
        mul (8|M0)               acc0.0<1>:f   r59.0<1;1,0>:f    r23.0<1;1,0>:f   {Compacted}
(f0.1)  sel (8|M0)               acc2.0<1>:d   r113.0<1;1,0>:d   r7.0<1;1,0>:d   
        mov (8|M0)               r5.0<1>:d     r15.0<1;1,0>:f                   {Compacted,F@3}
        mov (8|M0)               r9.0<1>:d     r19.0<1;1,0>:f                   {Compacted,F@2}
        and (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     0xFF00:uw              {I@6}
        shl (8|M0)               r22.0<1>:d    r22.0<1;1,0>:d    16:w               {Compacted,I@6}
        mul (8|M0)               r6.0<1>:f     r58.0<1;1,0>:f    r23.0<1;1,0>:f   {Compacted}
        rnde (8|M0)              r12.0<1>:f    acc0.0<1;1,0>:f                  {Compacted}
        add (8|M0)               r2.0<1>:d     r116.0<0;1,0>:d   acc2.0<1;1,0>:d 
        shl (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     24:w               {Compacted,I@4}
        bfn.0xF8 (8|M0)          r8.0<1>:ud    r5.0<1;0>:ud      r11.0<0;0>:ud     r8.0<1>:ud       {I@4} // s0&s1|s2
        and (8|M0)               r22.0<1>:d    r22.0<1;1,0>:d    16711680:d               {I@4}
        mul (8|M0)               acc1.0<1>:f   r54.0<1;1,0>:f    r23.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc0.0<1>:f   r60.0<1;1,0>:f    r23.0<1;1,0>:f   {Compacted}
        rnde (8|M0)              r13.0<1>:f    r6.0<1;1,0>:f                    {Compacted,F@4}
        sel (8|M0)    (ge)f0.0   acc2.0<1>:f   r12.0<1;1,0>:f    -127.0:f               {A@4}
        shl (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted}
        bfn.0xFE (8|M0)          r9.0<1>:ud    r8.0<1;0>:ud      r22.0<1;0>:ud     r9.0<1>:ud       {I@2} // s0|s1|s2
        rnde (8|M0)              acc1.0<1>:f   acc1.0<1;1,0>:f                 
        send.ugm (8|M0)          null     r2      r9:1    a0.0        0x22000504           {ExBSO,A@1,$1} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        rnde (8|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f                 
        sel (8|M0)    (lt)f0.0   r17.0<1>:f    acc2.0<1;1,0>:f   127.0:f              
        sel (8|M0)    (ge)f0.0   acc2.0<1>:f   r13.0<1;1,0>:f    -127.0:f               {F@5}
        sel (8|M0)    (ge)f0.0   acc1.0<1>:f   acc1.0<1;1,0>:f   -127.0:f              
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   acc0.0<1;1,0>:f   -127.0:f              
        mov (8|M0)               r4.0<1>:d     r17.0<1;1,0>:f                   {Compacted,F@4}
        sel (8|M0)    (lt)f0.0   r9.0<1>:f     acc2.0<1;1,0>:f   127.0:f               {$1.src}
        sel (8|M0)    (lt)f0.0   r19.0<1>:f    acc1.0<1;1,0>:f   127.0:f              
        or (8|M0)                acc2.0<1>:d   r7.0<1;1,0>:d     8:w               {Compacted,A@2}
        sel (8|M0)    (lt)f0.0   r15.0<1>:f    acc0.0<1;1,0>:f   127.0:f              
        shl (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     8:w               {Compacted,I@2}
        mov (8|M0)               r22.0<1>:d    r9.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r6.0<1>:d     r19.0<1;1,0>:f                   {Compacted,F@2}
        add (8|M0)               r8.0<1>:d     r113.0<1;1,0>:d   1:w               {Compacted}
        mov (8|M0)               r3.0<1>:d     r15.0<1;1,0>:f                   {Compacted,F@1}
        and (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     0xFF00:uw              {I@5}
        shl (8|M0)               r22.0<1>:d    r22.0<1;1,0>:d    16:w               {Compacted,I@5}
(~f0.1) mov (8|M0)               r8.0<1>:d     acc2.0<1;1,0>:d                 
        mul (8|M0)               acc0.0<1>:f   r52.0<1;1,0>:f    r23.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r9.0<1>:f     r51.0<1;1,0>:f    r23.0<1;1,0>:f   {Compacted}
        shl (8|M0)               r12.0<1>:d    r6.0<1;1,0>:d     24:w               {Compacted,I@6}
        bfn.0xF8 (8|M0)          acc2.0<1>:ud  r3.0<1;0>:ud      r11.0<0;0>:ud     r4.0<1>:ud       {I@4} // s0&s1|s2
        and (8|M0)               r22.0<1>:d    r22.0<1;1,0>:d    16711680:d               {I@4}
        add (8|M0)               r8.0<1>:d     r116.0<0;1,0>:d   r8.0<1;1,0>:d    {Compacted,I@4}
        rnde (8|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f                 
        mul (8|M0)               acc1.0<1>:f   r50.0<1;1,0>:f    r23.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r2.0<1>:f     r53.0<1;1,0>:f    r23.0<1;1,0>:f   {Compacted}
        rnde (8|M0)              r14.0<1>:f    r9.0<1;1,0>:f                    {Compacted,F@4}
        bfn.0xFE (8|M0)          r12.0<1>:ud   acc2.0<1;0>:ud    r22.0<1;0>:ud     r12.0<1>:ud      {I@2} // s0|s1|s2
        shl (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@2}
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   acc0.0<1;1,0>:f   -127.0:f              
        sync.nop                             null                             {Compacted,I@1}
        send.ugm (8|M0)          null     r8      r12:1   a0.0        0x22000504           {ExBSO,$2} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        rnde (8|M0)              acc1.0<1>:f   acc1.0<1;1,0>:f                 
        rnde (8|M0)              acc2.0<1>:f   r2.0<1;1,0>:f                    {F@4}
        sel (8|M0)    (lt)f0.0   r17.0<1>:f    acc0.0<1;1,0>:f   127.0:f              
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   r14.0<1;1,0>:f    -127.0:f               {F@5}
        sel (8|M0)    (ge)f0.0   acc1.0<1>:f   acc1.0<1;1,0>:f   -127.0:f              
        sel (8|M0)    (ge)f0.0   acc2.0<1>:f   acc2.0<1;1,0>:f   -127.0:f              
        mov (8|M0)               r5.0<1>:d     r17.0<1;1,0>:f                   {Compacted,F@4}
        sel (8|M0)    (lt)f0.0   r12.0<1>:f    acc0.0<1;1,0>:f   127.0:f               {$2.src}
        sel (8|M0)    (lt)f0.0   r19.0<1>:f    acc1.0<1;1,0>:f   127.0:f              
        or (8|M0)                acc0.0<1>:d   r7.0<1;1,0>:d     16:w               {Compacted,A@1}
        sel (8|M0)    (lt)f0.0   r15.0<1>:f    acc2.0<1;1,0>:f   127.0:f              
        shl (8|M0)               r5.0<1>:d     r5.0<1;1,0>:d     8:w               {Compacted,I@2}
        mov (8|M0)               r22.0<1>:d    r12.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r9.0<1>:d     r19.0<1;1,0>:f                   {Compacted}
        add (8|M0)               r4.0<1>:d     r113.0<1;1,0>:d   2:w               {Compacted}
        mov (8|M0)               r2.0<1>:d     r15.0<1;1,0>:f                   {Compacted,F@1}
        and (8|M0)               r5.0<1>:d     r5.0<1;1,0>:d     0xFF00:uw              {I@5}
        shl (8|M0)               r22.0<1>:d    r22.0<1;1,0>:d    16:w               {Compacted,I@5}
(~f0.1) mov (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d                 
        mul (8|M0)               acc0.0<1>:f   r48.0<1;1,0>:f    r23.0<1;1,0>:f   {Compacted,I@1}
        mul (8|M0)               r10.0<1>:f    r47.0<1;1,0>:f    r23.0<1;1,0>:f   {Compacted}
        shl (8|M0)               r8.0<1>:d     r9.0<1;1,0>:d     24:w               {Compacted}
        bfn.0xF8 (8|M0)          acc2.0<1>:ud  r2.0<1;0>:ud      r11.0<0;0>:ud     r5.0<1>:ud       // s0&s1|s2
        and (8|M0)               r22.0<1>:d    r22.0<1;1,0>:d    16711680:d              
        add (8|M0)               r4.0<1>:d     r116.0<0;1,0>:d   r4.0<1;1,0>:d    {Compacted}
        rnde (8|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f                 
        mul (8|M0)               acc1.0<1>:f   r49.0<1;1,0>:f    r23.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r12.0<1>:f    r20.0<1;1,0>:f    r23.0<1;1,0>:f   {Compacted}
        rnde (8|M0)              r14.0<1>:f    r10.0<1;1,0>:f                   {Compacted,F@4}
        bfn.0xFE (8|M0)          r8.0<1>:ud    acc2.0<1;0>:ud    r22.0<1;0>:ud     r8.0<1>:ud       {I@2} // s0|s1|s2
        shl (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     2:w               {Compacted,I@2}
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   acc0.0<1;1,0>:f   -127.0:f              
        sync.nop                             null                             {Compacted,I@1}
        send.ugm (8|M0)          null     r4      r8:1    a0.0        0x22000504           {ExBSO,$3} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        rnde (8|M0)              acc1.0<1>:f   acc1.0<1;1,0>:f                 
        rnde (8|M0)              acc2.0<1>:f   r12.0<1;1,0>:f                   {F@4}
        sel (8|M0)    (lt)f0.0   r17.0<1>:f    acc0.0<1;1,0>:f   127.0:f              
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   r14.0<1;1,0>:f    -127.0:f               {F@5}
        sel (8|M0)    (ge)f0.0   acc1.0<1>:f   acc1.0<1;1,0>:f   -127.0:f              
        sel (8|M0)    (ge)f0.0   acc2.0<1>:f   acc2.0<1;1,0>:f   -127.0:f              
        mov (8|M0)               r20.0<1>:d    r17.0<1;1,0>:f                   {Compacted,F@4}
        sel (8|M0)    (lt)f0.0   r8.0<1>:f     acc0.0<1;1,0>:f   127.0:f               {$3.src}
        or (8|M0)                r2.0<1>:d     r7.0<1;1,0>:d     24:w               {Compacted}
        sel (8|M0)    (lt)f0.0   r15.0<1>:f    acc1.0<1;1,0>:f   127.0:f              
        sel (8|M0)    (lt)f0.0   r19.0<1>:f    acc2.0<1;1,0>:f   127.0:f              
        shl (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    8:w               {Compacted,I@2}
        mov (8|M0)               r3.0<1>:d     r8.0<1;1,0>:f                    {Compacted,F@3}
        add (8|M0)               r5.0<1>:d     r113.0<1;1,0>:d   3:w               {Compacted}
        mov (8|M0)               r6.0<1>:d     r15.0<1;1,0>:f                   {Compacted,F@2}
        mov (8|M0)               r10.0<1>:d    r19.0<1;1,0>:f                   {Compacted,F@1}
        and (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    0xFF00:uw              {I@5}
(~f0.1) mov (8|M0)               r5.0<1>:d     r2.0<1;1,0>:d                   
        shl (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     16:w               {Compacted,I@6}
        mul (8|M0)               acc0.0<1>:f   r41.0<1;1,0>:f    r23.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r8.0<1>:f     r40.0<1;1,0>:f    r23.0<1;1,0>:f   {Compacted}
        shl (8|M0)               r9.0<1>:d     r10.0<1;1,0>:d    24:w               {Compacted,I@4}
        bfn.0xF8 (8|M0)          r20.0<1>:ud   r6.0<1;0>:ud      r11.0<0;0>:ud     r20.0<1>:ud      {I@4} // s0&s1|s2
        add (8|M0)               r5.0<1>:d     r116.0<0;1,0>:d   r5.0<1;1,0>:d    {Compacted,I@4}
        and (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     16711680:d               {I@4}
        rnde (8|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f                 
        mul (8|M0)               acc1.0<1>:f   r39.0<1;1,0>:f    r23.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   r42.0<1;1,0>:f    r23.0<1;1,0>:f   {Compacted}
        rnde (8|M0)              acc3.0<1>:f   r8.0<1;1,0>:f                    {F@4}
        shl (8|M0)               r5.0<1>:d     r5.0<1;1,0>:d     2:w               {Compacted,I@2}
        bfn.0xFE (8|M0)          r9.0<1>:ud    r20.0<1;0>:ud     r3.0<1;0>:ud      r9.0<1>:ud       {I@2} // s0|s1|s2
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   acc0.0<1;1,0>:f   -127.0:f              
        send.ugm (8|M0)          null     r5      r9:1    a0.0        0x22000504           {ExBSO,A@1,$4} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        rnde (8|M0)              acc1.0<1>:f   acc1.0<1;1,0>:f                 
        rnde (8|M0)              acc2.0<1>:f   acc2.0<1;1,0>:f                 
        sel (8|M0)    (lt)f0.0   r17.0<1>:f    acc0.0<1;1,0>:f   127.0:f              
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   acc3.0<1;1,0>:f   -127.0:f              
        sel (8|M0)    (ge)f0.0   acc1.0<1>:f   acc1.0<1;1,0>:f   -127.0:f              
        sel (8|M0)    (ge)f0.0   acc2.0<1>:f   acc2.0<1;1,0>:f   -127.0:f              
        mov (8|M0)               r20.0<1>:d    r17.0<1;1,0>:f                   {Compacted,F@4}
        sel (8|M0)    (lt)f0.0   r9.0<1>:f     acc0.0<1;1,0>:f   127.0:f               {$4.src}
        sel (8|M0)    (lt)f0.0   r19.0<1>:f    acc1.0<1;1,0>:f   127.0:f              
        or (8|M0)                acc0.0<1>:d   r7.0<1;1,0>:d     32:w               {Compacted,A@1}
        sel (8|M0)    (lt)f0.0   r15.0<1>:f    acc2.0<1;1,0>:f   127.0:f              
        shl (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    8:w               {Compacted,I@2}
        mov (8|M0)               r2.0<1>:d     r9.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r8.0<1>:d     r19.0<1;1,0>:f                   {Compacted}
        add (8|M0)               r3.0<1>:d     r113.0<1;1,0>:d   4:w               {Compacted}
        mov (8|M0)               r4.0<1>:d     r15.0<1;1,0>:f                   {Compacted,F@1}
        and (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    0xFF00:uw              {I@5}
        shl (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     16:w               {Compacted,I@5}
(~f0.1) mov (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d                 
        mul (8|M0)               acc0.0<1>:f   r29.0<1;1,0>:f    r23.0<1;1,0>:f   {Compacted,I@1}
        mul (8|M0)               r10.0<1>:f    r28.0<1;1,0>:f    r23.0<1;1,0>:f   {Compacted}
        shl (8|M0)               r5.0<1>:d     r8.0<1;1,0>:d     24:w               {Compacted}
        bfn.0xF8 (8|M0)          acc2.0<1>:ud  r4.0<1;0>:ud      r11.0<0;0>:ud     r20.0<1>:ud      // s0&s1|s2
        and (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     16711680:d              
        add (8|M0)               r3.0<1>:d     r116.0<0;1,0>:d   r3.0<1;1,0>:d    {Compacted}
        rnde (8|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f                 
        mul (8|M0)               acc1.0<1>:f   r21.0<1;1,0>:f    r23.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r9.0<1>:f     r30.0<1;1,0>:f    r23.0<1;1,0>:f   {Compacted}
        rnde (8|M0)              r14.0<1>:f    r10.0<1;1,0>:f                   {Compacted,F@4}
        bfn.0xFE (8|M0)          r5.0<1>:ud    acc2.0<1;0>:ud    r2.0<1;0>:ud      r5.0<1>:ud       {I@2} // s0|s1|s2
        shl (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     2:w               {Compacted,I@2}
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   acc0.0<1;1,0>:f   -127.0:f              
        sync.nop                             null                             {Compacted,I@1}
        send.ugm (8|M0)          null     r3      r5:1    a0.0        0x22000504           {ExBSO,$5} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        rnde (8|M0)              acc1.0<1>:f   acc1.0<1;1,0>:f                 
        rnde (8|M0)              acc2.0<1>:f   r9.0<1;1,0>:f                    {F@4}
        sel (8|M0)    (lt)f0.0   r17.0<1>:f    acc0.0<1;1,0>:f   127.0:f              
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   r14.0<1;1,0>:f    -127.0:f               {F@5}
        sel (8|M0)    (ge)f0.0   acc1.0<1>:f   acc1.0<1;1,0>:f   -127.0:f              
        sel (8|M0)    (ge)f0.0   acc2.0<1>:f   acc2.0<1;1,0>:f   -127.0:f              
        mov (8|M0)               r21.0<1>:d    r17.0<1;1,0>:f                   {Compacted,F@4}
        sel (8|M0)    (lt)f0.0   r5.0<1>:f     acc0.0<1;1,0>:f   127.0:f               {$5.src}
        sel (8|M0)    (lt)f0.0   r19.0<1>:f    acc1.0<1;1,0>:f   127.0:f              
        or (8|M0)                acc0.0<1>:d   r7.0<1;1,0>:d     40:w               {Compacted,A@1}
        sel (8|M0)    (lt)f0.0   r15.0<1>:f    acc2.0<1;1,0>:f   127.0:f              
        shl (8|M0)               r21.0<1>:d    r21.0<1;1,0>:d    8:w               {Compacted,I@2}
        mov (8|M0)               r6.0<1>:d     r5.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r9.0<1>:d     r19.0<1;1,0>:f                   {Compacted}
        add (8|M0)               r2.0<1>:d     r113.0<1;1,0>:d   5:w               {Compacted}
        mov (8|M0)               r20.0<1>:d    r15.0<1;1,0>:f                   {Compacted,F@1}
        and (8|M0)               r21.0<1>:d    r21.0<1;1,0>:d    0xFF00:uw              {I@5}
        shl (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     16:w               {Compacted,I@5}
(~f0.1) mov (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d                 
        mul (8|M0)               acc0.0<1>:f   r26.0<1;1,0>:f    r23.0<1;1,0>:f   {Compacted,I@1}
        mul (8|M0)               r5.0<1>:f     r25.0<1;1,0>:f    r23.0<1;1,0>:f   {Compacted}
        shl (8|M0)               r8.0<1>:d     r9.0<1;1,0>:d     24:w               {Compacted}
        bfn.0xF8 (8|M0)          acc2.0<1>:ud  r20.0<1;0>:ud     r11.0<0;0>:ud     r21.0<1>:ud      // s0&s1|s2
        and (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     16711680:d              
        add (8|M0)               r2.0<1>:d     r116.0<0;1,0>:d   r2.0<1;1,0>:d    {Compacted}
        rnde (8|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f                 
        mul (8|M0)               acc1.0<1>:f   r24.0<1;1,0>:f    r23.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r3.0<1>:f     r27.0<1;1,0>:f    r23.0<1;1,0>:f   {Compacted}
        rnde (8|M0)              r14.0<1>:f    r5.0<1;1,0>:f                    {Compacted,F@4}
        bfn.0xFE (8|M0)          r8.0<1>:ud    acc2.0<1;0>:ud    r6.0<1;0>:ud      r8.0<1>:ud       {I@2} // s0|s1|s2
        shl (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@2}
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   acc0.0<1;1,0>:f   -127.0:f              
        sync.nop                             null                             {Compacted,I@1}
        send.ugm (8|M0)          null     r2      r8:1    a0.0        0x22000504           {ExBSO,$6} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        rnde (8|M0)              acc1.0<1>:f   acc1.0<1;1,0>:f                 
        rnde (8|M0)              acc2.0<1>:f   r3.0<1;1,0>:f                    {F@4}
        sel (8|M0)    (lt)f0.0   r17.0<1>:f    acc0.0<1;1,0>:f   127.0:f              
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   r14.0<1;1,0>:f    -127.0:f               {F@5}
        sel (8|M0)    (ge)f0.0   acc1.0<1>:f   acc1.0<1;1,0>:f   -127.0:f              
        sel (8|M0)    (ge)f0.0   acc2.0<1>:f   acc2.0<1;1,0>:f   -127.0:f              
        mov (8|M0)               r4.0<1>:d     r17.0<1;1,0>:f                   {Compacted,F@4}
        sel (8|M0)    (lt)f0.0   r8.0<1>:f     acc0.0<1;1,0>:f   127.0:f               {$6.src}
        or (8|M0)                r10.0<1>:d    r7.0<1;1,0>:d     48:w               {Compacted}
        sel (8|M0)    (lt)f0.0   r19.0<1>:f    acc1.0<1;1,0>:f   127.0:f              
        sel (8|M0)    (lt)f0.0   r15.0<1>:f    acc2.0<1;1,0>:f   127.0:f              
        shl (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     8:w               {Compacted,I@2}
        mov (8|M0)               r22.0<1>:d    r8.0<1;1,0>:f                    {Compacted,F@3}
        mov (8|M0)               r5.0<1>:d     r19.0<1;1,0>:f                   {Compacted,F@2}
        add (8|M0)               r6.0<1>:d     r113.0<1;1,0>:d   6:w               {Compacted}
        mov (8|M0)               r3.0<1>:d     r15.0<1;1,0>:f                   {Compacted,F@1}
        and (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     0xFF00:uw              {I@5}
        mul (8|M0)               acc0.0<1>:f   r45.0<1;1,0>:f    r23.0<1;1,0>:f   {Compacted}
        shl (8|M0)               r22.0<1>:d    r22.0<1;1,0>:d    16:w               {Compacted,I@5}
(~f0.1) mov (8|M0)               r6.0<1>:d     r10.0<1;1,0>:d                  
        shl (8|M0)               r9.0<1>:d     r5.0<1;1,0>:d     24:w               {Compacted,I@6}
        bfn.0xF8 (8|M0)          r4.0<1>:ud    r3.0<1;0>:ud      r11.0<0;0>:ud     r4.0<1>:ud       {I@4} // s0&s1|s2
        rnde (8|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f                 
        and (8|M0)               r22.0<1>:d    r22.0<1;1,0>:d    16711680:d               {I@4}
        mul (8|M0)               acc1.0<1>:f   r44.0<1;1,0>:f    r23.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc2.0<1>:d   r116.0<0;1,0>:d   r6.0<1;1,0>:d    {I@4}
        mul (8|M0)               r12.0<1>:f    r43.0<1;1,0>:f    r23.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r2.0<1>:f     r46.0<1;1,0>:f    r23.0<1;1,0>:f   {Compacted}
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   acc0.0<1;1,0>:f   -127.0:f              
        bfn.0xFE (8|M0)          r9.0<1>:ud    r4.0<1;0>:ud      r22.0<1;0>:ud     r9.0<1>:ud       {I@2} // s0|s1|s2
        rnde (8|M0)              acc1.0<1>:f   acc1.0<1;1,0>:f                 
        shl (8|M0)               r6.0<1>:d     acc2.0<1;1,0>:d   2:w              
        rnde (8|M0)              acc2.0<1>:f   r12.0<1;1,0>:f                   {A@1}
        send.ugm (8|M0)          null     r6      r9:1    a0.0        0x22000504           {ExBSO,$7} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        rnde (8|M0)              acc3.0<1>:f   r2.0<1;1,0>:f                    {F@4}
        sel (8|M0)    (lt)f0.0   r17.0<1>:f    acc0.0<1;1,0>:f   127.0:f              
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   acc1.0<1;1,0>:f   -127.0:f              
        sel (8|M0)    (ge)f0.0   acc1.0<1>:f   acc2.0<1;1,0>:f   -127.0:f              
        sel (8|M0)    (ge)f0.0   acc2.0<1>:f   acc3.0<1;1,0>:f   -127.0:f              
        mov (8|M0)               r20.0<1>:d    r17.0<1;1,0>:f                   {Compacted,F@4}
        sel (8|M0)    (lt)f0.0   r9.0<1>:f     acc0.0<1;1,0>:f   127.0:f               {$7.src}
        sel (8|M0)    (lt)f0.0   r19.0<1>:f    acc1.0<1;1,0>:f   127.0:f              
        or (8|M0)                acc0.0<1>:d   r7.0<1;1,0>:d     56:w               {Compacted,A@1}
        sel (8|M0)    (lt)f0.0   r15.0<1>:f    acc2.0<1;1,0>:f   127.0:f              
        shl (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    8:w               {Compacted,I@2}
        mov (8|M0)               r10.0<1>:d    r9.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r8.0<1>:d     r19.0<1;1,0>:f                   {Compacted}
        add (8|M0)               r4.0<1>:d     r113.0<1;1,0>:d   7:w               {Compacted}
        mov (8|M0)               r2.0<1>:d     r15.0<1;1,0>:f                   {Compacted,F@1}
        and (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    0xFF00:uw              {I@5}
        shl (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    16:w               {Compacted,I@5}
(~f0.1) mov (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d                 
        shl (8|M0)               r5.0<1>:d     r8.0<1;1,0>:d     24:w               {Compacted,I@6}
        bfn.0xF8 (8|M0)          acc0.0<1>:ud  r2.0<1;0>:ud      r11.0<0;0>:ud     r20.0<1>:ud      {I@4} // s0&s1|s2
        and (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    16711680:d               {I@4}
        add (8|M0)               acc2.0<1>:d   r116.0<0;1,0>:d   r4.0<1;1,0>:d    {I@4}
        bfn.0xFE (8|M0)          r5.0<1>:ud    acc0.0<1;0>:ud    r10.0<1;0>:ud     r5.0<1>:ud       {I@2} // s0|s1|s2
        shl (8|M0)               r4.0<1>:d     acc2.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r4      r5:1    a0.0        0x22000504           {ExBSO,A@1,$8} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L9424:
        join (8|M0)                          L9440                                
L9440:
(W)     mov (8|M0)               r127.0<1>:f   r112.0<1;1,0>:f                  {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L9464:
(W)     mov (16|M0)              null<1>:ud    0x984E5D1:ud                             
(W)     mov (16|M0)              null<1>:ud    0x8129475A:ud                             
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
