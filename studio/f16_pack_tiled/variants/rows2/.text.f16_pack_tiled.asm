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
(W)     mov (8|M0)               r2.0<1>:ud    r0.0<1;1,0>:ud                   {$0.dst}
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$1.dst}
(W)     shl (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     7:w               {Compacted,A@1}
        mov (8|M0)               r6.0<1>:d     r1.0<1;1,0>:uw                  
(W)     shr (1|M0)               r3.2<1>:ud    r5.3<0;1,0>:ud    5:w               {$2.dst}
(W)     shr (1|M0)               r3.1<1>:ud    r2.1<0;1,0>:ud    25:w              
        addc (8|M0)              r7.0<1>:ud    r3.0<0;1,0>:ud    r6.0<1;1,0>:ud   {AccWrEn,Compacted,I@3}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r3.2<0;1,0>:d     0:w               {I@3}
        add (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud  r3.1<0;1,0>:ud   {I@3}
        addc (8|M0)              r9.0<1>:ud    r7.0<1;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn,Compacted,I@3}
        add (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud  r8.0<1;1,0>:ud   {I@2}
(f0.1)  goto (8|M0)                          L856                  L856                
L440:
        shl (8|M0)               r11.0<1>:d    r10.0<1;1,0>:d    29:w               {Compacted,I@2}
        shr (8|M0)               r12.0<1>:ud   r9.0<1;1,0>:ud    3:w              
        or (8|M0)                r13.0<1>:d    r12.0<1;1,0>:d    r11.0<1;1,0>:d   {Compacted,I@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r4.3<1>:f     r3.2<0;1,0>:ud                   {A@1}
(W)     mov (1|M0)               r38.1<1>:f    0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r4.4<1>:f     r4.3<0;1,0>:f                    {@2,$3}
        mov (8|M0)               r14.0<1>:f    r13.0<1;1,0>:ud                  {Compacted,I@2}
        sync.nop                             null                             {Compacted,$3.dst}
(W)     mad (1|M0)               r3.5<1>:f     r4.4<0;0>:f       r38.1<0;0>:f      r4.4<0>:f        {F@2}
(W)     mov (1|M0)               r3.3<1>:ud    r4.3<0;1,0>:f                   
        mov (8|M0)               r16.0<1>:ud   r14.0<1;1,0>:f                   {F@2}
        mul (8|M0)               r15.0<1>:f    r14.0<1;1,0>:f    r3.5<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r3.4<1>:d     r3.2<0;1,0>:d     -r3.3<0;1,0>:d   {I@2}
        add (8|M0)               r16.0<1>:d    r13.0<1;1,0>:d    -r16.0<1;1,0>:d  {Compacted,I@2}
        mov (8|M0)               r18.0<1>:ud   r15.0<1;1,0>:f                   {F@1}
(W)     mov (1|M0)               r4.5<1>:f     r3.4<0;1,0>:ud                   {I@3}
        mov (8|M0)               r17.0<1>:f    r16.0<1;1,0>:ud                  {Compacted,I@2}
        mov (8|M0)               r22.0<1>:f    r18.0<1;1,0>:ud                  {Compacted,I@1}
        mad (8|M0)               acc0.0<1>:f   r14.0<1;0>:f      r22.0<1;0>:f      -r4.3<0>:f       {Compacted,F@1}
        mad (8|M0)               acc1.0<1>:f   r17.0<1;0>:f      r22.0<1;0>:f      -r4.5<0>:f       {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mul (8|M0)               r23.0<1>:f    r3.5<0;1,0>:f     acc0.0<1;1,0>:f 
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
        mov (8|M0)               r24.0<1>:ud   r23.0<1;1,0>:f                   {A@1}
        add (8|M0)               r26.0<1>:d    r24.0<1;1,0>:d    r18.0<1;1,0>:d   {Compacted,I@1}
(W)     mul (8|M0)               acc0.0<1>:d   r26.0<1;1,0>:d    r3.4<0;1,0>:uw   {Compacted,I@1}
        mach (8|M0)              r26.0<1>:d    r26.0<1;1,0>:d    r3.2<0;1,0>:d    {Compacted}
        add (8|M0)               r25.0<1>:d    r13.0<1;1,0>:d    -r26.0<1;1,0>:d  {Compacted,I@1}
        cmp (8|M0)    (ge)f1.0   r28.0<1>:ud   r25.0<1;1,0>:ud   r3.2<0;1,0>:ud   {I@1}
        add3 (8|M0)              r27.0<1>:d    r24.0<1;0>:d      r18.0<1;0>:d      -r28.0<1>:d      {I@1}
        and (8|M0)               r28.0<1>:d    r3.2<0;1,0>:d     r28.0<1;1,0>:d   {Compacted}
        add3 (8|M0)              r29.0<1>:d    r13.0<1;0>:d      -r26.0<1;0>:d     -r28.0<1>:d      {I@1}
        goto (8|M0)                          L856                  L904                
L856:
        join (8|M0)                          L904                                
L872:
        mov (8|M0)               r29.0<1>:d    -1:w                              
        mov (8|M0)               r27.0<1>:d    -1:w                              
L904:
        join (8|M0)                          L920                                
L920:
(W)     add (1|M0)               r4.7<1>:d     r5.2<0;1,0>:d     7:w              
        shl (8|M0)               r30.0<1>:d    r27.0<1;1,0>:d    1:w               {Compacted,I@3}
(W)     and (1|M0)               r5.0<1>:d     r4.7<0;1,0>:d     -8:w               {Compacted,I@2}
(W)     mov (1|M0)               r3.6<1>:d     r27.0<0;1,0>:d                  
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r30.0<1;1,0>:ud   r5.0<0;1,0>:ud   {I@2}
(W)     mov (1|M0)               r4.6<1>:d     r29.0<0;1,0>:d                  
(W)     mov (1|M0)               r3.7<1>:d     r30.0<0;1,0>:d                  
(~f0.0) goto (8|M0)                          L2072                  L2072                
L1032:
(W)     add (1|M0)               r5.1<1>:d     r5.2<0;1,0>:d     -1:w              
        add (8|M0)               r47.0<1>:d    r30.0<1;1,0>:d    1:w               {Compacted}
        sel (8|M0)    (lt)f0.0   r32.0<1>:ud   r30.0<1;1,0>:ud   r5.1<0;1,0>:ud   {Compacted,I@2}
        sel (8|M0)    (lt)f0.0   r48.0<1>:ud   r47.0<1;1,0>:ud   r5.1<0;1,0>:ud   {Compacted,I@2}
(W)     mul (1|M0)               acc0.0<1>:d   r32.0<0;1,0>:d    r5.6<0;1,0>:uw   {Compacted,I@2}
(W)     mach (1|M0)              r33.0<1>:d    r32.0<0;1,0>:d    r5.3<0;1,0>:d    {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r48.0<0;1,0>:d    r5.6<0;1,0>:uw   {Compacted,I@3}
(W)     mach (1|M0)              r49.0<1>:d    r48.0<0;1,0>:d    r5.3<0;1,0>:d    {Compacted}
(W)     shl (1|M0)               r31.0<1>:d    r4.6<0;1,0>:d     7:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r5.7<1>:d     r33.0<0;1,0>:d    2:w               {Compacted,I@5}
(W)     shl (1|M0)               r31.1<1>:d    r49.0<0;1,0>:d    2:w               {Compacted,I@4}
(W)     add (1|M0)               r38.0<1>:d    r31.0<0;1,0>:d    r5.7<0;1,0>:d    {Compacted,I@2}
(W)     add (1|M0)               r54.0<1>:d    r31.0<0;1,0>:d    r31.1<0;1,0>:d   {Compacted,I@2}
(W)     send.ugm (1|M0)          r34      r38     null:0  a0.0        0x2240E500           {ExBSO,A@2,$4} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r50      r54     null:0  a0.0        0x2240E500           {ExBSO,A@1,$5} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     shr (1|M0)               r31.2<1>:ud   r3.7<0;1,0>:ud    3:w              
(W)     shl (1|M0)               r31.3<1>:d    r5.3<0;1,0>:d     2:w               {Compacted}
(W)     shl (1|M0)               r31.4<1>:d    r3.6<0;1,0>:d     4:w              
(W)     mul (1|M0)               acc0.0<1>:d   r31.2<0;1,0>:d    r31.6<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r63.0<1>:d    r31.2<0;1,0>:d    r31.3<0;1,0>:d  
(W)     and (1|M0)               r33.1<1>:d    r31.4<0;1,0>:d    48:w               {I@3}
(W)     mov (1|M0)               a0.2<1>:ud    r5.5<0;1,0>:d                    {A@1}
(W)     add3 (1|M0)              r31.5<1>:d    r63.0<0;0>:d      r31.0<0;0>:d      r33.1<0>:d       {I@2}
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r31.6<1>:d    r31.5<0;1,0>:d    2:w               {I@2}
(W)     add (1|M0)               r31.7<1>:d    r31.6<0;1,0>:d    256:w               {I@1}
(W)     mov (1|M0)               r66.0<1>:ud   r31.6<0;1,0>:ud                 
(W)     mov (1|M0)               r71.0<1>:ud   r31.7<0;1,0>:ud                  {I@2}
        mov (8|M0)               r39.0<1>:hf   r34.0<1;1,0>:f                   {$4.dst}
        mov (8|M0)               r40.0<1>:hf   r35.0<1;1,0>:f                  
        mov (8|M0)               r41.0<1>:hf   r36.0<1;1,0>:f                  
        mov (8|M0)               r42.0<1>:hf   r37.0<1;1,0>:f                  
        mov (8|M0)               r55.0<1>:hf   r50.0<1;1,0>:f                   {$5.dst}
        mov (8|M0)               r56.0<1>:hf   r51.0<1;1,0>:f                  
        mov (8|M0)               r57.0<1>:hf   r52.0<1;1,0>:f                  
        mov (8|M0)               r58.0<1>:hf   r53.0<1;1,0>:f                  
        mov (8|M0)               acc0.0<1>:f   r39.0<1;1,0>:hf                  {F@7}
        mov (8|M0)               acc1.0<1>:f   r40.0<1;1,0>:hf                  {F@7}
        mov (8|M0)               acc2.0<1>:f   r41.0<1;1,0>:hf                  {F@7}
        mov (8|M0)               acc3.0<1>:f   r42.0<1;1,0>:hf                  {F@7}
        mov (8|M0)               r59.0<1>:f    r55.0<1;1,0>:hf                  {F@7}
        mov (8|M0)               r60.0<1>:f    r56.0<1;1,0>:hf                  {F@7}
        mov (8|M0)               r61.0<1>:f    r57.0<1;1,0>:hf                  {F@7}
        mov (8|M0)               r62.0<1>:f    r58.0<1;1,0>:hf                  {F@7}
        add (8|M0)               r43.0<1>:f    r34.0<1;1,0>:f    -acc0.0<1;1,0>:f
        add (8|M0)               r44.0<1>:f    r35.0<1;1,0>:f    -acc1.0<1;1,0>:f
        add (8|M0)               r45.0<1>:f    r36.0<1;1,0>:f    -acc2.0<1;1,0>:f
        add (8|M0)               r46.0<1>:f    r37.0<1;1,0>:f    -acc3.0<1;1,0>:f
        add (8|M0)               r59.0<1>:f    r50.0<1;1,0>:f    -r59.0<1;1,0>:f  {Compacted,F@7}
        add (8|M0)               r60.0<1>:f    r51.0<1;1,0>:f    -r60.0<1;1,0>:f  {Compacted,F@7}
        add (8|M0)               r61.0<1>:f    r52.0<1;1,0>:f    -r61.0<1;1,0>:f  {Compacted,F@7}
        add (8|M0)               r62.0<1>:f    r53.0<1;1,0>:f    -r62.0<1;1,0>:f  {Compacted,F@7}
        mov (8|M0)               r64.0<1>:hf   r39.0<1;1,0>:hf                 
        mov (8|M0)               r64.8<1>:uw   r40.0<1;1,0>:uw                 
        mov (8|M0)               r69.0<1>:hf   r41.0<1;1,0>:hf                 
        mov (8|M0)               r69.8<1>:uw   r42.0<1;1,0>:uw                 
        mov (8|M0)               r65.0<1>:hf   r55.0<1;1,0>:hf                 
        mov (8|M0)               r65.8<1>:uw   r56.0<1;1,0>:uw                 
        mov (8|M0)               r70.0<1>:hf   r57.0<1;1,0>:hf                 
        mov (8|M0)               r70.8<1>:uw   r58.0<1;1,0>:uw                 
        mov (8|M0)               r67.0<1>:hf   r43.0<1;1,0>:f                  
        mov (8|M0)               r67.8<1>:hf   r44.0<1;1,0>:f                  
        mov (8|M0)               r72.0<1>:hf   r45.0<1;1,0>:f                  
        mov (8|M0)               r72.8<1>:hf   r46.0<1;1,0>:f                  
        mov (8|M0)               r68.0<1>:hf   r59.0<1;1,0>:f                  
        mov (8|M0)               r68.8<1>:hf   r60.0<1;1,0>:f                  
        mov (8|M0)               r73.0<1>:hf   r61.0<1;1,0>:f                  
        mov (8|M0)               r73.8<1>:hf   r62.0<1;1,0>:f                  
(W)     send.ugm (1|M0)          null     r66     r64:2   a0.2        0x2200C704           {ExBSO,A@2,$6} // wr:1+2, rd:0; store.ugm.d64x8t.a32.bss[a0.2]
(W)     send.ugm (1|M0)          null     r66     r67:2   a0.0        0x2200C704           {ExBSO,A@3,$7} // wr:1+2, rd:0; store.ugm.d64x8t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r71     r69:2   a0.2        0x2200C704           {ExBSO,$8} // wr:1+2, rd:0; store.ugm.d64x8t.a32.bss[a0.2]
(W)     send.ugm (1|M0)          null     r71     r72:2   a0.0        0x2200C704           {ExBSO,A@1,$9} // wr:1+2, rd:0; store.ugm.d64x8t.a32.bss[a0.0]
L2072:
        join (8|M0)                          L2088                                
L2088:
(W)     mov (8|M0)               r127.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L2112:
(W)     mov (16|M0)              null<1>:ud    0x46C58099:ud                             
(W)     mov (16|M0)              null<1>:ud    0xDD58B987:ud                             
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
