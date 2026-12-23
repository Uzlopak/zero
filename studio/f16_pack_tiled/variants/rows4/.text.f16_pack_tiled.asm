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
(W)     mov (8|M0)               r77.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     shl (1|M0)               r2.0<1>:d     r77.1<0;1,0>:d    7:w               {Compacted,A@1}
        mov (8|M0)               r6.0<1>:d     r1.0<1;1,0>:uw                  
(W)     shr (1|M0)               r105.0<1>:ud  r5.3<0;1,0>:ud    5:w               {$2.dst}
(W)     shr (1|M0)               r3.0<1>:ud    r77.1<0;1,0>:ud   25:w               {$1.dst}
        addc (8|M0)              r7.0<1>:ud    r2.0<0;1,0>:ud    r6.0<1;1,0>:ud   {AccWrEn,Compacted,I@3}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r105.0<0;1,0>:d   0:w               {I@3}
        add (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud  r3.0<0;1,0>:ud   {I@3}
        addc (8|M0)              r79.0<1>:ud   r7.0<1;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn,Compacted,I@3}
        add (8|M0)               r104.0<1>:ud  acc0.0<1;1,0>:ud  r8.0<1;1,0>:ud   {I@2}
(f0.1)  goto (8|M0)                          L824                  L824                
L440:
        shl (8|M0)               r2.0<1>:d     r104.0<1;1,0>:d   29:w               {Compacted,I@2}
        shr (8|M0)               r3.0<1>:ud    r79.0<1;1,0>:ud   3:w              
        or (8|M0)                r4.0<1>:d     r3.0<1;1,0>:d     r2.0<1;1,0>:d    {Compacted,I@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r5.0<1>:f     r105.0<0;1,0>:ud                 {Compacted,A@1}
(W)     mov (1|M0)               r11.0<1>:f    0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r9.0<1>:f     r5.0<0;1,0>:f                    {@2,$3}
        mov (8|M0)               r8.0<1>:f     r4.0<1;1,0>:ud                   {Compacted,I@2}
        sync.nop                             null                             {Compacted,$3.dst}
(W)     mad (1|M0)               r12.0<1>:f    r9.0<0;0>:f       r11.0<0;0>:f      r9.0<0>:f        {Compacted,F@2}
(W)     mov (1|M0)               r6.0<1>:ud    r5.0<0;1,0>:f                   
        mov (8|M0)               r14.0<1>:ud   r8.0<1;1,0>:f                    {F@2}
        mul (8|M0)               r13.0<1>:f    r8.0<1;1,0>:f     r12.0<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r7.0<1>:d     r105.0<0;1,0>:d   -r6.0<0;1,0>:d   {Compacted,I@2}
        add (8|M0)               r14.0<1>:d    r4.0<1;1,0>:d     -r14.0<1;1,0>:d  {Compacted,I@2}
        mov (8|M0)               r15.0<1>:ud   r13.0<1;1,0>:f                   {F@1}
(W)     mov (1|M0)               r16.0<1>:f    r7.0<0;1,0>:ud                   {Compacted,I@3}
        mov (8|M0)               r17.0<1>:f    r14.0<1;1,0>:ud                  {Compacted,I@2}
        mov (8|M0)               r21.0<1>:f    r15.0<1;1,0>:ud                  {Compacted,I@1}
        mad (8|M0)               acc0.0<1>:f   r8.0<1;0>:f       r21.0<1;0>:f      -r5.0<0>:f       {Compacted,F@1}
        mad (8|M0)               acc1.0<1>:f   r17.0<1;0>:f      r21.0<1;0>:f      -r16.0<0>:f      {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mul (8|M0)               r25.0<1>:f    r12.0<0;1,0>:f    acc0.0<1;1,0>:f 
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
        mov (8|M0)               r26.0<1>:ud   r25.0<1;1,0>:f                   {A@1}
        add (8|M0)               r27.0<1>:d    r26.0<1;1,0>:d    r15.0<1;1,0>:d   {Compacted,I@1}
(W)     mul (8|M0)               acc0.0<1>:d   r27.0<1;1,0>:d    r105.0<0;1,0>:uw {Compacted,I@1}
        mach (8|M0)              r27.0<1>:d    r27.0<1;1,0>:d    r105.0<0;1,0>:d  {Compacted}
        add (8|M0)               r28.0<1>:d    r4.0<1;1,0>:d     -r27.0<1;1,0>:d  {Compacted,I@1}
        cmp (8|M0)    (ge)f1.0   r32.0<1>:ud   r28.0<1;1,0>:ud   r105.0<0;1,0>:ud {I@1}
        add3 (8|M0)              r106.0<1>:d   r26.0<1;0>:d      r15.0<1;0>:d      -r32.0<1>:d      {I@1}
        and (8|M0)               r32.0<1>:d    r105.0<0;1,0>:d   r32.0<1;1,0>:d   {Compacted}
        add3 (8|M0)              r107.0<1>:d   r4.0<1;0>:d       -r27.0<1;0>:d     -r32.0<1>:d      {I@1}
        goto (8|M0)                          L824                  L872                
L824:
        join (8|M0)                          L872                                
L840:
        mov (8|M0)               r107.0<1>:d   -1:w                              
        mov (8|M0)               r106.0<1>:d   -1:w                              
L872:
        join (8|M0)                          L888                                
L888:
(W)     add (1|M0)               r2.0<1>:d     r5.2<0;1,0>:d     7:w               {Compacted}
        shl (8|M0)               r108.0<1>:d   r106.0<1;1,0>:d   2:w               {Compacted,I@3}
(W)     and (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     -8:w               {Compacted,I@2}
(W)     mov (1|M0)               r105.1<1>:d   r106.0<0;1,0>:d                 
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r108.0<1;1,0>:ud  r3.0<0;1,0>:ud   {I@2}
(W)     mov (1|M0)               r105.3<1>:d   r107.0<0;1,0>:d                 
(W)     mov (1|M0)               r105.2<1>:d   r108.0<0;1,0>:d                 
(~f0.0) goto (8|M0)                          L2808                  L2808                
L992:
(W)     add (1|M0)               r2.0<1>:d     r5.2<0;1,0>:d     -1:w               {Compacted}
        add (8|M0)               r3.0<1>:d     r108.0<1;1,0>:d   1:w               {Compacted}
        sel (8|M0)    (lt)f0.0   r4.0<1>:ud    r108.0<1;1,0>:ud  r2.0<0;1,0>:ud   {Compacted,I@2}
        sel (8|M0)    (lt)f0.0   r6.0<1>:ud    r3.0<1;1,0>:ud    r2.0<0;1,0>:ud   {Compacted,I@2}
(W)     mul (1|M0)               acc0.0<1>:d   r4.0<0;1,0>:d     r5.6<0;1,0>:uw   {Compacted,I@2}
        add (8|M0)               r8.0<1>:d     r108.0<1;1,0>:d   2:w               {Compacted}
(W)     mach (1|M0)              r7.0<1>:d     r4.0<0;1,0>:d     r5.3<0;1,0>:d    {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r6.0<0;1,0>:d     r5.6<0;1,0>:uw   {Compacted,I@4}
(W)     mach (1|M0)              r9.0<1>:d     r6.0<0;1,0>:d     r5.3<0;1,0>:d    {Compacted}
        sel (8|M0)    (lt)f0.0   r10.0<1>:ud   r8.0<1;1,0>:ud    r2.0<0;1,0>:ud   {Compacted,I@4}
(W)     shl (1|M0)               r11.0<1>:d    r105.3<0;1,0>:d   7:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r12.0<1>:d    r7.0<0;1,0>:d     2:w               {Compacted,I@6}
(W)     shl (1|M0)               r13.0<1>:d    r9.0<0;1,0>:d     2:w               {Compacted,I@5}
        add (8|M0)               r14.0<1>:d    r108.0<1;1,0>:d   3:w               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r10.0<0;1,0>:d    r5.6<0;1,0>:uw   {Compacted,I@6}
(W)     add (1|M0)               r15.0<1>:d    r11.0<0;1,0>:d    r12.0<0;1,0>:d   {Compacted,I@4}
(W)     add (1|M0)               r16.0<1>:d    r11.0<0;1,0>:d    r13.0<0;1,0>:d   {Compacted,I@4}
(W)     mach (1|M0)              r17.0<1>:d    r10.0<0;1,0>:d    r5.3<0;1,0>:d    {Compacted}
        sel (8|M0)    (lt)f0.0   r18.0<1>:ud   r14.0<1;1,0>:ud   r2.0<0;1,0>:ud   {Compacted,I@5}
(W)     send.ugm (1|M0)          r19      r15     null:0  a0.0        0x2240E500           {ExBSO,A@4,$4} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r23      r16     null:0  a0.0        0x2240E500           {ExBSO,A@3,$5} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     shl (1|M0)               r27.0<1>:d    r17.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     mul (1|M0)               acc0.0<1>:d   r18.0<0;1,0>:d    r5.6<0;1,0>:uw   {Compacted,I@2}
(W)     add (1|M0)               r28.0<1>:d    r11.0<0;1,0>:d    r27.0<0;1,0>:d   {Compacted,I@2}
(W)     mach (1|M0)              r29.0<1>:d    r18.0<0;1,0>:d    r5.3<0;1,0>:d    {Compacted}
(W)     send.ugm (1|M0)          r30      r28     null:0  a0.0        0x2240E500           {ExBSO,A@2,$6} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     shl (1|M0)               r34.0<1>:d    r29.0<0;1,0>:d    2:w               {Compacted,I@1}
(W)     shr (1|M0)               r58.0<1>:ud   r105.2<0;1,0>:ud  3:w              
(W)     add (1|M0)               r35.0<1>:d    r11.0<0;1,0>:d    r34.0<0;1,0>:d   {Compacted,I@2}
(W)     shl (1|M0)               r59.0<1>:d    r5.3<0;1,0>:d     2:w               {Compacted}
(W)     send.ugm (1|M0)          r36      r35     null:0  a0.0        0x2240E500           {ExBSO,A@2,$7} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     shl (1|M0)               r68.0<1>:d    r105.1<0;1,0>:d   5:w               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r58.0<0;1,0>:d    r59.0<0;1,0>:uw  {Compacted,I@2}
(W)     mach (1|M0)              r78.0<1>:d    r58.0<0;1,0>:d    r59.0<0;1,0>:d   {Compacted}
(W)     and (1|M0)               r80.0<1>:d    r68.0<0;1,0>:d    32:w               {Compacted,I@3}
(W)     add3 (1|M0)              r97.0<1>:d    r78.0<0;0>:d      r11.0<0;0>:d      r80.0<0>:d       {I@1}
(W)     shl (1|M0)               r100.0<1>:d   r97.0<0;1,0>:d    2:w               {Compacted,I@1}
(W)     mov (1|M0)               a0.2<1>:ud    r5.5<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        mov (8|M0)               r40.0<1>:hf   r21.0<1;1,0>:f                   {$4.dst}
        mov (8|M0)               r41.0<1>:hf   r22.0<1;1,0>:f                  
        mov (8|M0)               r42.0<1>:hf   r25.0<1;1,0>:f                   {$5.dst}
        mov (8|M0)               r43.0<1>:hf   r26.0<1;1,0>:f                  
        mov (8|M0)               r44.0<1>:hf   r19.0<1;1,0>:f                  
        mov (8|M0)               r45.0<1>:hf   r20.0<1;1,0>:f                  
        mov (8|M0)               r48.0<1>:hf   r23.0<1;1,0>:f                  
        mov (8|M0)               r49.0<1>:hf   r24.0<1;1,0>:f                  
        mov (8|M0)               acc0.0<1>:f   r40.0<1;1,0>:hf                  {F@7}
        mov (8|M0)               acc1.0<1>:f   r41.0<1;1,0>:hf                  {F@7}
        mov (8|M0)               acc2.0<1>:f   r42.0<1;1,0>:hf                  {F@7}
        mov (8|M0)               acc3.0<1>:f   r43.0<1;1,0>:hf                  {F@7}
        mov (8|M0)               r52.0<1>:f    r44.0<1;1,0>:hf                  {F@7}
        mov (8|M0)               r56.0<1>:hf   r30.0<1;1,0>:f                   {$6.dst}
        mov (8|M0)               r57.0<1>:hf   r32.0<1;1,0>:f                  
        mov (8|M0)               r53.0<1>:f    r45.0<1;1,0>:hf                  {F@7}
        mov (8|M0)               r54.0<1>:f    r48.0<1;1,0>:hf                  {F@7}
        mov (8|M0)               r55.0<1>:f    r49.0<1;1,0>:hf                  {F@7}
        add (8|M0)               r46.0<1>:f    r21.0<1;1,0>:f    -acc0.0<1;1,0>:f
        add (8|M0)               r47.0<1>:f    r22.0<1;1,0>:f    -acc1.0<1;1,0>:f
        add (8|M0)               r50.0<1>:f    r25.0<1;1,0>:f    -acc2.0<1;1,0>:f
        add (8|M0)               r51.0<1>:f    r26.0<1;1,0>:f    -acc3.0<1;1,0>:f
        mov (8|M0)               r64.0<1>:hf   r31.0<1;1,0>:f                  
        mov (8|M0)               r65.0<1>:hf   r33.0<1;1,0>:f                  
        add (8|M0)               r52.0<1>:f    r19.0<1;1,0>:f    -r52.0<1;1,0>:f  {Compacted}
        mov (8|M0)               acc0.0<1>:f   r56.0<1;1,0>:hf                 
        mov (8|M0)               acc1.0<1>:f   r57.0<1;1,0>:hf                 
        add (8|M0)               r53.0<1>:f    r20.0<1;1,0>:f    -r53.0<1;1,0>:f  {Compacted}
        add (8|M0)               r54.0<1>:f    r23.0<1;1,0>:f    -r54.0<1;1,0>:f  {Compacted}
        add (8|M0)               r55.0<1>:f    r24.0<1;1,0>:f    -r55.0<1;1,0>:f  {Compacted}
        mov (8|M0)               r60.0<1>:hf   r46.0<1;1,0>:f                  
        mov (8|M0)               r61.0<1>:hf   r47.0<1;1,0>:f                  
        mov (8|M0)               r62.0<1>:hf   r50.0<1;1,0>:f                  
        mov (8|M0)               r63.0<1>:hf   r51.0<1;1,0>:f                  
        mov (8|M0)               r85.0<1>:hf   r40.0<1;1,0>:hf                 
        mov (8|M0)               r85.8<1>:uw   r41.0<1;1,0>:uw                 
        mov (8|M0)               r86.0<1>:hf   r42.0<1;1,0>:hf                 
        mov (8|M0)               r86.8<1>:uw   r43.0<1;1,0>:uw                 
        mov (8|M0)               r81.0<1>:hf   r44.0<1;1,0>:hf                 
        mov (8|M0)               r81.8<1>:uw   r45.0<1;1,0>:uw                 
        mov (8|M0)               r82.0<1>:hf   r48.0<1;1,0>:hf                 
        mov (8|M0)               r82.8<1>:uw   r49.0<1;1,0>:uw                 
        mov (8|M0)               r75.0<1>:hf   r36.0<1;1,0>:f                   {$7.dst}
        mov (8|M0)               r76.0<1>:hf   r38.0<1;1,0>:f                  
        mov (8|M0)               acc2.0<1>:f   r64.0<1;1,0>:hf                 
        mov (8|M0)               acc3.0<1>:f   r65.0<1;1,0>:hf                 
        mov (8|M0)               r69.0<1>:hf   r52.0<1;1,0>:f                  
        add (8|M0)               r66.0<1>:f    r30.0<1;1,0>:f    -acc0.0<1;1,0>:f
        add (8|M0)               r67.0<1>:f    r32.0<1;1,0>:f    -acc1.0<1;1,0>:f
        mov (8|M0)               r69.8<1>:hf   r53.0<1;1,0>:f                  
        mov (8|M0)               r70.0<1>:hf   r54.0<1;1,0>:f                  
        mov (8|M0)               r70.8<1>:hf   r55.0<1;1,0>:f                  
        mov (8|M0)               r89.0<1>:hf   r60.0<1;1,0>:hf                 
        mov (8|M0)               r89.8<1>:uw   r61.0<1;1,0>:uw                 
        mov (8|M0)               r90.0<1>:hf   r62.0<1;1,0>:hf                 
        mov (8|M0)               r90.8<1>:uw   r63.0<1;1,0>:uw                 
        mov (8|M0)               r93.0<1>:hf   r37.0<1;1,0>:f                  
        mov (8|M0)               r94.0<1>:hf   r39.0<1;1,0>:f                  
        mov (8|M0)               r83.0<1>:hf   r56.0<1;1,0>:hf                 
        mov (8|M0)               r87.0<1>:hf   r57.0<1;1,0>:hf                 
        mov (8|M0)               acc0.0<1>:f   r75.0<1;1,0>:hf                 
        mov (8|M0)               acc1.0<1>:f   r76.0<1;1,0>:hf                 
        add (8|M0)               r73.0<1>:f    r31.0<1;1,0>:f    -acc2.0<1;1,0>:f
        add (8|M0)               r74.0<1>:f    r33.0<1;1,0>:f    -acc3.0<1;1,0>:f
        mov (8|M0)               r71.0<1>:hf   r66.0<1;1,0>:f                  
        mov (8|M0)               r91.0<1>:hf   r67.0<1;1,0>:f                  
        mov (8|M0)               r83.8<1>:uw   r64.0<1;1,0>:uw                 
        mov (8|M0)               r87.8<1>:uw   r65.0<1;1,0>:uw                 
        mov (8|M0)               acc2.0<1>:f   r93.0<1;1,0>:hf                  {F@7}
        mov (8|M0)               acc3.0<1>:f   r94.0<1;1,0>:hf                  {F@7}
        add (8|M0)               r95.0<1>:f    r36.0<1;1,0>:f    -acc0.0<1;1,0>:f
        add (8|M0)               r96.0<1>:f    r38.0<1;1,0>:f    -acc1.0<1;1,0>:f
        mov (8|M0)               r71.8<1>:hf   r73.0<1;1,0>:f                   {F@7}
        mov (8|M0)               r91.8<1>:hf   r74.0<1;1,0>:f                   {F@7}
(W)     add (1|M0)               r101.0<1>:d   r100.0<0;1,0>:d   256:w               {Compacted,I@7}
        mov (8|M0)               r84.0<1>:hf   r75.0<1;1,0>:hf                 
        add (8|M0)               r98.0<1>:f    r37.0<1;1,0>:f    -acc2.0<1;1,0>:f
        add (8|M0)               r99.0<1>:f    r39.0<1;1,0>:f    -acc3.0<1;1,0>:f
        mov (8|M0)               r72.0<1>:hf   r95.0<1;1,0>:f                   {F@7}
        mov (8|M0)               r88.0<1>:hf   r76.0<1;1,0>:hf                 
        mov (8|M0)               r92.0<1>:hf   r96.0<1;1,0>:f                   {F@7}
(W)     mov (1|M0)               r102.0<1>:ud  r100.0<0;1,0>:ud                
(W)     mov (1|M0)               r103.0<1>:ud  r101.0<0;1,0>:ud                 {I@2}
        mov (8|M0)               r84.8<1>:uw   r93.0<1;1,0>:uw                 
        mov (8|M0)               r72.8<1>:hf   r98.0<1;1,0>:f                   {F@5}
        mov (8|M0)               r88.8<1>:uw   r94.0<1;1,0>:uw                 
        mov (8|M0)               r92.8<1>:hf   r99.0<1;1,0>:f                   {F@5}
(W)     send.ugm (1|M0)          null     r102    r81:4   a0.2        0x2200D704           {ExBSO,A@2,$8} // wr:1+4, rd:0; store.ugm.d64x16t.a32.bss[a0.2]
(W)     send.ugm (1|M0)          null     r102    r69:4   a0.0        0x2200D704           {ExBSO,A@2,$9} // wr:1+4, rd:0; store.ugm.d64x16t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r103    r85:4   a0.2        0x2200D704           {ExBSO,$10} // wr:1+4, rd:0; store.ugm.d64x16t.a32.bss[a0.2]
(W)     send.ugm (1|M0)          null     r103    r89:4   a0.0        0x2200D704           {ExBSO,A@1,$11} // wr:1+4, rd:0; store.ugm.d64x16t.a32.bss[a0.0]
L2808:
        join (8|M0)                          L2824                                
L2824:
(W)     mov (8|M0)               r127.0<1>:f   r77.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L2848:
(W)     mov (16|M0)              null<1>:ud    0x3B5D0561:ud                             
(W)     mov (16|M0)              null<1>:ud    0xD8EC1354:ud                             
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
