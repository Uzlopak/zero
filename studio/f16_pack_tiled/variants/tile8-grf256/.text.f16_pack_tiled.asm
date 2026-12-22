// Variant tile8-grf256: one lane per channel pair of all eight tokens of a tile, stored as 256-byte blocks. Compiled by ocloc, not hand-edited. Writes whole tiles, so it needs m to be a multiple of 8 rows dispatched.
L0:
(W)     mov (8|M0)               r255.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r255.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     and (1|M0)               r255.0<1>:uw  r0.4<0;1,0>:uw    0xFF:uw             
(W)     add (1|M0)               r255.2<1>:ud  r255.2<0;1,0>:ud  0x20:ud              {I@2}
(W)     add (1|M0)               r255.2<1>:ud  r255.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     mad (1|M0)               r255.2<1>:ud  r255.2<0;0>:ud    r255.0<0;0>:uw    0x60:uw              {I@1}
(W)     mov (8|M0)               r4.0<1>:ud    r1.0<1;1,0>:ud                  
(W)     send.dc0 (8|M0)          r1       r255    null:0  0x0            0x022843FD           {A@1,$0} // wr:1h+0, rd:2; oword aligned block read x4
(W)     add (1|M0)               r255.2<1>:ud  r255.2<0;1,0>:ud  0x40:uw              {$0.src}
(W)     send.dc0 (8|M0)          r3       r255    null:0  0x0            0x021842FD           {A@1,$1} // wr:1h+0, rd:1; oword aligned block read x2
        nop                    
        nop                    
(W)     mov (8|M0)               r255.0<1>:ud  0x0:ud                              {$1.src}
(W)     and (1|M0)               r255.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r255.2<1>:ud  r255.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r5       r255    null:0  0x0            0x021842FD           {A@1,$2} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r2.0<1>:ud    r0.0<1;1,0>:ud                   {$0.dst}
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.allwr                           ($1,$2)                
(W)     shr (1|M0)               r3.0<1>:ud    r5.3<0;1,0>:ud    1:w               {A@1}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r3.0<0;1,0>:d     0:w               {I@1}
(f0.1)  goto (8|M0)                          L752                  L752                
L360:
(W)     shl (1|M0)               r3.1<1>:d     r2.1<0;1,0>:d     7:w               {Compacted}
        add3 (8|M0)              r6.0<1>:d     r3.1<0;0>:d       r1.0<1;0>:uw      r4.0<0>:d        {I@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r3.2<1>:f     r3.0<0;1,0>:ud                   {Compacted,A@1}
(W)     mov (1|M0)               r28.4<1>:f    0xB4C00000:f                               {Compacted}
        mov (8|M0)               r7.0<1>:f     r6.0<1;1,0>:ud                   {Compacted,I@2}
(W)     math.inv (1|M0)          r3.5<1>:f     r3.2<0;1,0>:f                    {@3,$3}
(W)     mov (1|M0)               r3.3<1>:ud    r3.2<0;1,0>:f                    {$3.dst}
        mov (8|M0)               r9.0<1>:ud    r7.0<1;1,0>:f                    {F@1}
(W)     mad (1|M0)               r3.6<1>:f     r3.5<0;0>:f       r28.4<0;0>:f      r3.5<0>:f       
(W)     add (1|M0)               r3.4<1>:d     r3.0<0;1,0>:d     -r3.3<0;1,0>:d   {I@2}
        add (8|M0)               r9.0<1>:d     r6.0<1;1,0>:d     -r9.0<1;1,0>:d   {Compacted,I@2}
        mul (8|M0)               r8.0<1>:f     r7.0<1;1,0>:f     r3.6<0;1,0>:f    {Compacted,F@1}
(W)     mov (1|M0)               r3.7<1>:f     r3.4<0;1,0>:ud                   {I@2}
        mov (8|M0)               r11.0<1>:f    r9.0<1;1,0>:ud                   {Compacted,I@1}
        mov (8|M0)               r10.0<1>:ud   r8.0<1;1,0>:f                    {F@3}
        mov (8|M0)               r16.0<1>:f    r10.0<1;1,0>:ud                  {Compacted,I@1}
        mad (8|M0)               acc0.0<1>:f   r7.0<1;0>:f       r16.0<1;0>:f      -r3.2<0>:f       {Compacted,F@1}
        mad (8|M0)               acc1.0<1>:f   r11.0<1;0>:f      r16.0<1;0>:f      -r3.7<0>:f       {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mul (8|M0)               r15.0<1>:f    r3.6<0;1,0>:f     acc0.0<1;1,0>:f 
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
        mov (8|M0)               r17.0<1>:ud   r15.0<1;1,0>:f                   {A@1}
        add (8|M0)               r18.0<1>:d    r17.0<1;1,0>:d    r10.0<1;1,0>:d   {Compacted,I@1}
(W)     mul (8|M0)               acc0.0<1>:d   r18.0<1;1,0>:d    r3.0<0;1,0>:uw   {Compacted,I@1}
        mach (8|M0)              r18.0<1>:d    r18.0<1;1,0>:d    r3.0<0;1,0>:d    {Compacted}
        add (8|M0)               r19.0<1>:d    r6.0<1;1,0>:d     -r18.0<1;1,0>:d  {Compacted,I@1}
        cmp (8|M0)    (ge)f1.0   r20.0<1>:ud   r19.0<1;1,0>:ud   r3.0<0;1,0>:ud   {I@1}
        add3 (8|M0)              r21.0<1>:d    r17.0<1;0>:d      r10.0<1;0>:d      -r20.0<1>:d      {I@1}
        and (8|M0)               r20.0<1>:d    r3.0<0;1,0>:d     r20.0<1;1,0>:d   {Compacted}
        add3 (8|M0)              r22.0<1>:d    r6.0<1;0>:d       -r18.0<1;0>:d     -r20.0<1>:d      {I@1}
        goto (8|M0)                          L752                  L800                
L752:
        join (8|M0)                          L800                                
L768:
        mov (8|M0)               r22.0<1>:d    -1:w                              
        mov (8|M0)               r21.0<1>:d    -1:w                              
L800:
        join (8|M0)                          L816                                
L816:
(W)     add (1|M0)               r4.5<1>:d     r5.2<0;1,0>:d     7:w              
(W)     mov (1|M0)               r4.3<1>:d     r21.0<0;1,0>:d                   {I@3}
(W)     mov (1|M0)               r4.4<1>:d     r22.0<0;1,0>:d                  
(W)     shr (1|M0)               r4.6<1>:ud    r4.5<0;1,0>:ud    3:w               {I@3}
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r21.0<1;1,0>:ud   r4.6<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L3144                  L3144                
L912:
        shl (8|M0)               r23.0<1>:d    r21.0<1;1,0>:d    3:w               {Compacted}
(W)     add (1|M0)               r4.7<1>:d     r5.2<0;1,0>:d     -1:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r5.0<1>:d     r5.3<0;1,0>:d     2:w               {Compacted}
(W)     shl (1|M0)               r5.1<1>:d     r4.4<0;1,0>:d     3:w              
        add (8|M0)               r49.0<1>:d    r23.0<1;1,0>:d    1:w               {Compacted,I@5}
        sel (8|M0)    (lt)f0.0   r24.0<1>:ud   r23.0<1;1,0>:ud   r4.7<0;1,0>:ud   {Compacted,I@5}
        add (8|M0)               r59.0<1>:d    r23.0<1;1,0>:d    2:w               {Compacted}
        add (8|M0)               r69.0<1>:d    r23.0<1;1,0>:d    3:w               {Compacted}
        add (8|M0)               r79.0<1>:d    r23.0<1;1,0>:d    4:w               {Compacted}
        sel (8|M0)    (lt)f0.0   r50.0<1>:ud   r49.0<1;1,0>:ud   r4.7<0;1,0>:ud   {Compacted,I@5}
(W)     mul (8|M0)               acc0.0<1>:d   r24.0<1;1,0>:d    r3.0<0;1,0>:uw   {Compacted,I@5}
        sel (8|M0)    (lt)f0.0   r60.0<1>:ud   r59.0<1;1,0>:ud   r4.7<0;1,0>:ud   {Compacted,I@5}
        sel (8|M0)    (lt)f0.0   r70.0<1>:ud   r69.0<1;1,0>:ud   r4.7<0;1,0>:ud   {Compacted,I@5}
        mach (8|M0)              r24.0<1>:d    r24.0<1;1,0>:d    r3.0<0;1,0>:d    {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r50.0<1;1,0>:d    r3.0<0;1,0>:uw   {Compacted,I@5}
        add (8|M0)               r89.0<1>:d    r23.0<1;1,0>:d    5:w               {Compacted}
        sel (8|M0)    (lt)f0.0   r80.0<1>:ud   r79.0<1;1,0>:ud   r4.7<0;1,0>:ud   {Compacted}
        mach (8|M0)              r50.0<1>:d    r50.0<1;1,0>:d    r3.0<0;1,0>:d    {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r60.0<1;1,0>:d    r3.0<0;1,0>:uw   {Compacted,I@7}
        add (8|M0)               r99.0<1>:d    r23.0<1;1,0>:d    6:w               {Compacted}
        sel (8|M0)    (lt)f0.0   r90.0<1>:ud   r89.0<1;1,0>:ud   r4.7<0;1,0>:ud   {Compacted,I@5}
        mach (8|M0)              r60.0<1>:d    r60.0<1;1,0>:d    r3.0<0;1,0>:d    {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r70.0<1;1,0>:d    r3.0<0;1,0>:uw   {Compacted}
        add (8|M0)               r109.0<1>:d   r23.0<1;1,0>:d    7:w               {Compacted}
        sel (8|M0)    (lt)f0.0   r100.0<1>:ud  r99.0<1;1,0>:ud   r4.7<0;1,0>:ud   {Compacted,I@5}
        mach (8|M0)              r70.0<1>:d    r70.0<1;1,0>:d    r3.0<0;1,0>:d    {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r80.0<1;1,0>:d    r3.0<0;1,0>:uw   {Compacted}
        add (8|M0)               r24.0<1>:d    r24.0<1;1,0>:d    r22.0<1;1,0>:d   {Compacted}
        sel (8|M0)    (lt)f0.0   r110.0<1>:ud  r109.0<1;1,0>:ud  r4.7<0;1,0>:ud   {Compacted,I@5}
        mach (8|M0)              r80.0<1>:d    r80.0<1;1,0>:d    r3.0<0;1,0>:d    {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r90.0<1;1,0>:d    r3.0<0;1,0>:uw   {Compacted}
        add (8|M0)               r50.0<1>:d    r50.0<1;1,0>:d    r22.0<1;1,0>:d   {Compacted}
        add (8|M0)               r60.0<1>:d    r60.0<1;1,0>:d    r22.0<1;1,0>:d   {Compacted}
        mach (8|M0)              r90.0<1>:d    r90.0<1;1,0>:d    r3.0<0;1,0>:d    {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r100.0<1;1,0>:d   r3.0<0;1,0>:uw   {Compacted,I@7}
        add (8|M0)               r70.0<1>:d    r70.0<1;1,0>:d    r22.0<1;1,0>:d   {Compacted,I@7}
        add (8|M0)               r80.0<1>:d    r80.0<1;1,0>:d    r22.0<1;1,0>:d   {Compacted,I@7}
        mach (8|M0)              r100.0<1>:d   r100.0<1;1,0>:d   r3.0<0;1,0>:d    {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r110.0<1;1,0>:d   r3.0<0;1,0>:uw   {Compacted}
        add (8|M0)               r90.0<1>:d    r90.0<1;1,0>:d    r22.0<1;1,0>:d   {Compacted,I@6}
        shl (8|M0)               r24.0<1>:d    r24.0<1;1,0>:d    3:w               {Compacted}
        mach (8|M0)              r110.0<1>:d   r110.0<1;1,0>:d   r3.0<0;1,0>:d    {Compacted}
        add (8|M0)               r100.0<1>:d   r100.0<1;1,0>:d   r22.0<1;1,0>:d   {Compacted,I@5}
        shl (8|M0)               r50.0<1>:d    r50.0<1;1,0>:d    3:w               {Compacted}
        shl (8|M0)               r60.0<1>:d    r60.0<1;1,0>:d    3:w               {Compacted}
        shl (8|M0)               r70.0<1>:d    r70.0<1;1,0>:d    3:w               {Compacted}
        add (8|M0)               r110.0<1>:d   r110.0<1;1,0>:d   r22.0<1;1,0>:d   {Compacted,I@5}
        shl (8|M0)               r80.0<1>:d    r80.0<1;1,0>:d    3:w               {Compacted}
        shl (8|M0)               r90.0<1>:d    r90.0<1;1,0>:d    3:w               {Compacted}
        shl (8|M0)               r100.0<1>:d   r100.0<1;1,0>:d   3:w               {Compacted,I@7}
        send.ugm (8|M0)          r25      r24     null:0  a0.0        0x22201500           {ExBSO,$4} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        shl (8|M0)               r110.0<1>:d   r110.0<1;1,0>:d   3:w               {Compacted,I@4}
        send.ugm (8|M0)          r51      r50     null:0  a0.0        0x22201500           {ExBSO,$5} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        send.ugm (8|M0)          r61      r60     null:0  a0.0        0x22201500           {ExBSO,$6} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        send.ugm (8|M0)          r71      r70     null:0  a0.0        0x22201500           {ExBSO,$7} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        send.ugm (8|M0)          r81      r80     null:0  a0.0        0x22201500           {ExBSO,A@4,$8} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        send.ugm (8|M0)          r91      r90     null:0  a0.0        0x22201500           {ExBSO,A@3,$9} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        send.ugm (8|M0)          r101     r100    null:0  a0.0        0x22201500           {ExBSO,A@2,$10} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        send.ugm (8|M0)          r111     r110    null:0  a0.0        0x22201500           {ExBSO,A@1,$11} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
(W)     mul (1|M0)               acc0.0<1>:d   r4.3<0;1,0>:d     r5.0<0;1,0>:uw   {Compacted}
(W)     and (1|M0)               r5.7<1>:d     r5.1<0;1,0>:d     -128:w              
(W)     and (1|M0)               r27.4<1>:d    r5.1<0;1,0>:d     64:w              
(W)     mach (1|M0)              r119.0<1>:d   r4.3<0;1,0>:d     r5.0<0;1,0>:d    {Compacted}
(W)     and (1|M0)               r27.6<1>:d    r4.4<0;1,0>:d     7:w              
(W)     mov (8|M0)               r120.0<1>:w   0x76543210:v                              
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
(W)     add3 (1|M0)              r27.5<1>:d    r119.0<0;0>:d     r5.7<0;0>:d       r27.4<0>:d       {I@4}
(W)     add3 (1|M0)              r27.7<1>:d    r27.5<0;0>:d      r27.6<0;0>:d      -r120.0<0>:uw    {I@1}
(W)     shl (1|M0)               r121.0<1>:d   r27.7<0;1,0>:d    2:w               {Compacted,I@1}
(W)     mov (1|M0)               r122.0<1>:f   r121.0<0;1,0>:f                  {Compacted,I@1}
        mov (8|M0)               r28.0<1>:hf   r26.0<1;1,0>:f                   {$4.dst}
        mov (8|M0)               r27.0<1>:hf   r25.0<1;1,0>:f                  
        mov (8|M0)               r54.0<1>:hf   r52.0<1;1,0>:f                   {$5.dst}
        mov (8|M0)               r64.0<1>:hf   r62.0<1;1,0>:f                   {$6.dst}
        mov (8|M0)               r74.0<1>:hf   r72.0<1;1,0>:f                   {$7.dst}
        mov (8|M0)               r84.0<1>:hf   r82.0<1;1,0>:f                   {$8.dst}
        mov (8|M0)               r94.0<1>:hf   r92.0<1;1,0>:f                   {$9.dst}
        mov (8|M0)               r104.0<1>:hf  r102.0<1;1,0>:f                  {$10.dst}
        mov (8|M0)               r114.0<1>:hf  r112.0<1;1,0>:f                  {$11.dst}
        mov (8|M0)               r53.0<1>:hf   r51.0<1;1,0>:f                  
        mov (8|M0)               r63.0<1>:hf   r61.0<1;1,0>:f                  
        mov (8|M0)               r73.0<1>:hf   r71.0<1;1,0>:f                  
        mov (8|M0)               r83.0<1>:hf   r81.0<1;1,0>:f                  
        mov (8|M0)               r93.0<1>:hf   r91.0<1;1,0>:f                  
        mov (8|M0)               r103.0<1>:hf  r101.0<1;1,0>:f                 
        mov (8|M0)               r113.0<1>:hf  r111.0<1;1,0>:f                 
        mov (8|M0)               acc0.0<1>:f   r28.0<1;1,0>:hf                 
        mov (8|M0)               acc1.0<1>:f   r54.0<1;1,0>:hf                 
        mov (8|M0)               acc2.0<1>:f   r64.0<1;1,0>:hf                 
        mov (8|M0)               acc3.0<1>:f   r74.0<1;1,0>:hf                 
        mov (8|M0)               acc4.0<1>:f   r84.0<1;1,0>:hf                 
        mov (8|M0)               acc5.0<1>:f   r94.0<1;1,0>:hf                 
        mov (8|M0)               acc6.0<1>:f   r104.0<1;1,0>:hf                
        mov (8|M0)               acc7.0<1>:f   r114.0<1;1,0>:hf                
        mov (8|M0)               r29.0<1>:f    r27.0<1;1,0>:hf                 
        mov (8|M0)               r55.0<1>:f    r53.0<1;1,0>:hf                 
        mov (8|M0)               r65.0<1>:f    r63.0<1;1,0>:hf                 
        mov (8|M0)               r75.0<1>:f    r73.0<1;1,0>:hf                 
        mov (8|M0)               r85.0<1>:f    r83.0<1;1,0>:hf                 
        mov (8|M0)               r95.0<1>:f    r93.0<1;1,0>:hf                 
        mov (8|M0)               r105.0<1>:f   r103.0<1;1,0>:hf                
        mov (8|M0)               r115.0<1>:f   r113.0<1;1,0>:hf                
        mov (8|M0)               r31.0<2>:uw   r27.0<1;1,0>:uw                 
        mov (8|M0)               r57.0<2>:uw   r53.0<1;1,0>:uw                 
        mov (8|M0)               r67.0<2>:uw   r63.0<1;1,0>:uw                 
        mov (8|M0)               r77.0<2>:uw   r73.0<1;1,0>:uw                 
        mov (8|M0)               r87.0<2>:uw   r83.0<1;1,0>:uw                 
        mov (8|M0)               r97.0<2>:uw   r93.0<1;1,0>:uw                 
        mov (8|M0)               r107.0<2>:uw  r103.0<1;1,0>:uw                
        mov (8|M0)               r117.0<2>:uw  r113.0<1;1,0>:uw                
        add (8|M0)               r30.0<1>:f    r26.0<1;1,0>:f    -acc0.0<1;1,0>:f
        add (8|M0)               r56.0<1>:f    r52.0<1;1,0>:f    -acc1.0<1;1,0>:f
        add (8|M0)               r66.0<1>:f    r62.0<1;1,0>:f    -acc2.0<1;1,0>:f
        add (8|M0)               r76.0<1>:f    r72.0<1;1,0>:f    -acc3.0<1;1,0>:f
        add (8|M0)               r86.0<1>:f    r82.0<1;1,0>:f    -acc4.0<1;1,0>:f
        add (8|M0)               r96.0<1>:f    r92.0<1;1,0>:f    -acc5.0<1;1,0>:f
        add (8|M0)               r106.0<1>:f   r102.0<1;1,0>:f   -acc6.0<1;1,0>:f
        add (8|M0)               r116.0<1>:f   r112.0<1;1,0>:f   -acc7.0<1;1,0>:f
        mov (8|M0)               r31.1<2>:uw   r28.0<1;1,0>:uw                 
        mov (8|M0)               r57.1<2>:uw   r54.0<1;1,0>:uw                 
        mov (8|M0)               r67.1<2>:uw   r64.0<1;1,0>:uw                 
        mov (8|M0)               r77.1<2>:uw   r74.0<1;1,0>:uw                 
        mov (8|M0)               r87.1<2>:uw   r84.0<1;1,0>:uw                 
        mov (8|M0)               r97.1<2>:uw   r94.0<1;1,0>:uw                 
        mov (8|M0)               r107.1<2>:uw  r104.0<1;1,0>:uw                
        mov (8|M0)               r117.1<2>:uw  r114.0<1;1,0>:uw                
        add (8|M0)               r29.0<1>:f    r25.0<1;1,0>:f    -r29.0<1;1,0>:f  {Compacted}
        add (8|M0)               r55.0<1>:f    r51.0<1;1,0>:f    -r55.0<1;1,0>:f  {Compacted}
        add (8|M0)               r65.0<1>:f    r61.0<1;1,0>:f    -r65.0<1;1,0>:f  {Compacted}
        add (8|M0)               r75.0<1>:f    r71.0<1;1,0>:f    -r75.0<1;1,0>:f  {Compacted}
        add (8|M0)               r85.0<1>:f    r81.0<1;1,0>:f    -r85.0<1;1,0>:f  {Compacted}
        add (8|M0)               r95.0<1>:f    r91.0<1;1,0>:f    -r95.0<1;1,0>:f  {Compacted}
        add (8|M0)               r105.0<1>:f   r101.0<1;1,0>:f   -r105.0<1;1,0>:f {Compacted}
        add (8|M0)               r115.0<1>:f   r111.0<1;1,0>:f   -r115.0<1;1,0>:f {Compacted}
        mov (8|M0)               r123.0<2>:hf  r30.0<1;1,0>:f                  
        mov (8|M0)               r124.0<2>:hf  r56.0<1;1,0>:f                  
        mov (8|M0)               r125.0<2>:hf  r66.0<1;1,0>:f                  
        mov (8|M0)               r126.0<2>:hf  r76.0<1;1,0>:f                  
        mov (8|M0)               r127.0<2>:hf  r86.0<1;1,0>:f                  
        mov (8|M0)               r128.0<2>:hf  r96.0<1;1,0>:f                  
        mov (8|M0)               r129.0<2>:hf  r106.0<1;1,0>:f                 
        mov (8|M0)               r130.0<2>:hf  r116.0<1;1,0>:f                 
        mov (8|M0)               r32.0<1>:f    r31.0<1;1,0>:f                   {Compacted,I@7}
        mov (8|M0)               r33.0<1>:f    r57.0<1;1,0>:f                   {Compacted,I@7}
        mov (8|M0)               r34.0<1>:f    r67.0<1;1,0>:f                   {Compacted,I@6}
        mov (8|M0)               r35.0<1>:f    r77.0<1;1,0>:f                   {Compacted,I@5}
        mov (8|M0)               r36.0<1>:f    r87.0<1;1,0>:f                   {Compacted,I@4}
        mov (8|M0)               r37.0<1>:f    r97.0<1;1,0>:f                   {Compacted,I@3}
        mov (8|M0)               r38.0<1>:f    r107.0<1;1,0>:f                  {Compacted,I@2}
        mov (8|M0)               r39.0<1>:f    r117.0<1;1,0>:f                  {Compacted,I@1}
        mov (8|M0)               r40.0<2>:hf   r29.0<1;1,0>:f                  
        mov (8|M0)               r58.0<2>:hf   r55.0<1;1,0>:f                  
        mov (8|M0)               r68.0<2>:hf   r65.0<1;1,0>:f                  
        mov (8|M0)               r78.0<2>:hf   r75.0<1;1,0>:f                  
        mov (8|M0)               r88.0<2>:hf   r85.0<1;1,0>:f                  
        mov (8|M0)               r98.0<2>:hf   r95.0<1;1,0>:f                  
        mov (8|M0)               r108.0<2>:hf  r105.0<1;1,0>:f                 
        mov (8|M0)               r118.0<2>:hf  r115.0<1;1,0>:f                 
        mov (8|M0)               r40.1<2>:uw   r123.0<2;1,0>:uw                 {F@7}
        mov (8|M0)               r58.1<2>:uw   r124.0<2;1,0>:uw                 {F@7}
        mov (8|M0)               r68.1<2>:uw   r125.0<2;1,0>:uw                 {F@6}
        mov (8|M0)               r78.1<2>:uw   r126.0<2;1,0>:uw                 {F@5}
        mov (8|M0)               r88.1<2>:uw   r127.0<2;1,0>:uw                 {F@4}
        mov (8|M0)               r98.1<2>:uw   r128.0<2;1,0>:uw                 {F@3}
        mov (8|M0)               r108.1<2>:uw  r129.0<2;1,0>:uw                 {F@2}
        mov (8|M0)               r118.1<2>:uw  r130.0<2;1,0>:uw                 {F@1}
(W)     send.ugm (1|M0)          null     r121    r32:8   a0.0        0x2200E704           {ExBSO,$12} // wr:1+8, rd:0; store.ugm.d64x32t.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        mov (8|M0)               r41.0<1>:f    r40.0<1;1,0>:f                   {Compacted,I@7}
        mov (8|M0)               r42.0<1>:f    r58.0<1;1,0>:f                   {Compacted,I@7}
        mov (8|M0)               r43.0<1>:f    r68.0<1;1,0>:f                   {Compacted,I@7}
        mov (8|M0)               r44.0<1>:f    r78.0<1;1,0>:f                   {Compacted,I@6}
        mov (8|M0)               r45.0<1>:f    r88.0<1;1,0>:f                   {Compacted,I@5}
        mov (8|M0)               r46.0<1>:f    r98.0<1;1,0>:f                   {Compacted,I@4}
        mov (8|M0)               r47.0<1>:f    r108.0<1;1,0>:f                  {Compacted,I@3}
        mov (8|M0)               r48.0<1>:f    r118.0<1;1,0>:f                  {Compacted,I@2}
(W)     send.ugm (1|M0)          null     r122    r41:8   a0.0        0x2200E704           {ExBSO,A@1,$13} // wr:1+8, rd:0; store.ugm.d64x32t.a32.bss[a0.0]
L3144:
        join (8|M0)                          L3160                                
L3160:
(W)     mov (8|M0)               r255.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
(W)     send.gtwy (1|M0)         null     r255    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L3184:
(W)     mov (16|M0)              null<1>:ud    0x1BD3AD11:ud                             
(W)     mov (16|M0)              null<1>:ud    0xAFFA4CD2:ud                             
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
