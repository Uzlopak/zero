// grf256: the shipped q16_pack compiled with -cl-intel-256-GRF-per-thread (256 registers per thread). Not hand-edited.
L0:
(W)     mov (8|M0)               r255.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r255.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     and (1|M0)               r255.0<1>:uw  r0.4<0;1,0>:uw    0xFF:uw             
(W)     add (1|M0)               r255.2<1>:ud  r255.2<0;1,0>:ud  0x40:ud              {I@2}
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
(W)     send.dc0 (8|M0)          r5       r255    null:0  0x0            0x022843FD           {A@1,$2} // wr:1h+0, rd:2; oword aligned block read x4
(W)     mov (8|M0)               r2.0<1>:ud    r0.0<1;1,0>:ud                   {$0.dst}
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$1.dst}
(W)     shl (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     7:w               {Compacted,A@1}
        mov (8|M0)               r7.0<1>:d     r1.0<1;1,0>:uw                  
(W)     shr (1|M0)               r3.1<1>:ud    r2.1<0;1,0>:ud    25:w              
(W)     shr (1|M0)               r3.2<1>:ud    r5.5<0;1,0>:ud    5:w               {$2.dst}
(W)     mov (8|M0)               r5.0<1>:w     0x76543210:v                              
        addc (8|M0)              r8.0<1>:ud    r3.0<0;1,0>:ud    r7.0<1;1,0>:ud   {AccWrEn,Compacted,I@4}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r3.2<0;1,0>:d     0:w               {I@3}
        add (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud  r3.1<0;1,0>:ud  
        addc (8|M0)              r10.0<1>:ud   r8.0<1;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn,Compacted,I@3}
        add (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud  r9.0<1;1,0>:ud   {I@2}
        shr (8|M0)               r10.0<1>:ud   r10.0<1;1,0>:ud   3:w               {I@2}
        shl (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    29:w               {Compacted,I@2}
        or (8|M0)                r12.0<1>:d    r10.0<1;1,0>:d    r11.0<1;1,0>:d   {Compacted,I@1}
(f0.0)  goto (8|M0)                          L864                  L864                
L488:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r4.3<1>:f     r3.2<0;1,0>:ud                   {A@1}
(W)     mov (1|M0)               r54.7<1>:f    0xB4C00000:f                               {Compacted}
        mov (8|M0)               r13.0<1>:f    r12.0<1;1,0>:ud                  {Compacted,I@3}
(W)     math.inv (1|M0)          r4.4<1>:f     r4.3<0;1,0>:f                    {@3,$3}
(W)     mov (1|M0)               r3.3<1>:ud    r4.3<0;1,0>:f                    {$3.dst}
        mov (8|M0)               r15.0<1>:ud   r13.0<1;1,0>:f                   {F@1}
(W)     mad (1|M0)               r3.5<1>:f     r4.4<0;0>:f       r54.7<0;0>:f      r4.4<0>:f       
(W)     add (1|M0)               r3.4<1>:d     r3.2<0;1,0>:d     -r3.3<0;1,0>:d   {I@2}
        add (8|M0)               r15.0<1>:d    r12.0<1;1,0>:d    -r15.0<1;1,0>:d  {Compacted,I@2}
        mul (8|M0)               r14.0<1>:f    r13.0<1;1,0>:f    r3.5<0;1,0>:f    {Compacted,F@1}
(W)     mov (1|M0)               r4.5<1>:f     r3.4<0;1,0>:ud                   {I@2}
        mov (8|M0)               r16.0<1>:f    r15.0<1;1,0>:ud                  {Compacted,I@1}
        mov (8|M0)               r18.0<1>:ud   r14.0<1;1,0>:f                   {F@3}
        mov (8|M0)               r22.0<1>:f    r18.0<1;1,0>:ud                  {Compacted,I@1}
        mad (8|M0)               acc0.0<1>:f   r13.0<1;0>:f      r22.0<1;0>:f      -r4.3<0>:f       {Compacted,F@1}
        mad (8|M0)               acc1.0<1>:f   r16.0<1;0>:f      r22.0<1;0>:f      -r4.5<0>:f       {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mul (8|M0)               r21.0<1>:f    r3.5<0;1,0>:f     acc0.0<1;1,0>:f 
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
        mov (8|M0)               r23.0<1>:ud   r21.0<1;1,0>:f                   {A@1}
        add (8|M0)               r26.0<1>:d    r23.0<1;1,0>:d    r18.0<1;1,0>:d   {Compacted,I@1}
(W)     mul (8|M0)               acc0.0<1>:d   r26.0<1;1,0>:d    r3.4<0;1,0>:uw   {Compacted,I@1}
        mach (8|M0)              r26.0<1>:d    r26.0<1;1,0>:d    r3.2<0;1,0>:d    {Compacted}
        add (8|M0)               r24.0<1>:d    r12.0<1;1,0>:d    -r26.0<1;1,0>:d  {Compacted,I@1}
        cmp (8|M0)    (ge)f0.1   r28.0<1>:ud   r24.0<1;1,0>:ud   r3.2<0;1,0>:ud   {I@1}
        add3 (8|M0)              r25.0<1>:d    r23.0<1;0>:d      r18.0<1;0>:d      -r28.0<1>:d      {I@1}
        and (8|M0)               r28.0<1>:d    r3.2<0;1,0>:d     r28.0<1;1,0>:d   {Compacted}
        add3 (8|M0)              r27.0<1>:d    r12.0<1;0>:d      -r26.0<1;0>:d     -r28.0<1>:d      {I@1}
        goto (8|M0)                          L864                  L912                
L864:
        join (8|M0)                          L912                                
L880:
        mov (8|M0)               r27.0<1>:d    -1:w                              
        mov (8|M0)               r25.0<1>:d    -1:w                              
L912:
        join (8|M0)                          L928                                
L928:
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r25.0<1;1,0>:ud   r5.4<0;1,0>:ud   {I@2}
(W)     mov (1|M0)               r3.6<1>:d     r25.0<0;1,0>:d                  
(W)     mov (1|M0)               r3.7<1>:d     r27.0<0;1,0>:d                  
(~f1.1) goto (8|M0)                          L2464                  L2464                
L992:
        shl (8|M0)               r29.0<1>:d    r12.0<1;1,0>:d    3:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
(W)     and (1|M0)               r4.6<1>:d     r5.6<0;1,0>:d     2:w              
        add (8|M0)               acc0.0<1>:d   r29.0<1;1,0>:d    r5.0<1;1,0>:uw   {Compacted,I@3}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r4.6<0;1,0>:d     0:w               {I@2}
        shl (8|M0)               r30.0<1>:d    acc0.0<1;1,0>:d   4:w              
        send.ugm (8|M0)          r31      r30     null:0  a0.0        0x22403500           {ExBSO,A@1,$4} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        mov (8|M0)               r35.0<1>:f    r31.0<1;1,0>:f                   {Compacted,$4.dst}
        mov (8|M0)               r36.0<1>:f    r32.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r37.0<1>:f    r33.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r38.0<1>:f    r34.0<1;1,0>:f                   {Compacted}
(f1.0)  goto (8|M0)                          L1456                  L1456                
L1136:
(W)     mov (1|M0)               a0.0<1>:ud    r6.0<0;1,0>:d                    {A@1}
        mul (8|M0)               r39.0<1>:f    r35.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        mul (8|M0)               r40.0<1>:f    r36.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        mul (8|M0)               r41.0<1>:f    r37.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        mul (8|M0)               r42.0<1>:f    r38.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        math.exp (8|M0)          r43.0<1>:f    r39.0<1;1,0>:f                   {@4,$5}
        send.ugm (8|M0)          r47      r30     null:0  a0.0        0x22403500           {ExBSO,$6} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        math.exp (8|M0)          r44.0<1>:f    r40.0<1;1,0>:f                   {@3,$7}
        add (8|M0)               r43.0<1>:f    r43.0<1;1,0>:f    1.0:f               {Compacted,$5.dst}
        math.exp (8|M0)          r45.0<1>:f    r41.0<1;1,0>:f                   {@3,$8}
        add (8|M0)               r44.0<1>:f    r44.0<1;1,0>:f    1.0:f               {Compacted,$7.dst}
        math.exp (8|M0)          r46.0<1>:f    r42.0<1;1,0>:f                   {@3,$9}
        add (8|M0)               r45.0<1>:f    r45.0<1;1,0>:f    1.0:f               {Compacted,$8.dst}
        math.inv (8|M0)          r43.0<1>:f    r43.0<1;1,0>:f                   {@3,$10}
        add (8|M0)               r46.0<1>:f    r46.0<1;1,0>:f    1.0:f               {Compacted,$9.dst}
        math.inv (8|M0)          r44.0<1>:f    r44.0<1;1,0>:f                   {@3,$11}
        mul (8|M0)               acc0.0<1>:f   r35.0<1;1,0>:f    r43.0<1;1,0>:f   {Compacted,$10.dst}
        math.inv (8|M0)          r45.0<1>:f    r45.0<1;1,0>:f                   {@3,$12}
        mul (8|M0)               acc1.0<1>:f   r36.0<1;1,0>:f    r44.0<1;1,0>:f   {Compacted,$11.dst}
        math.inv (8|M0)          r46.0<1>:f    r46.0<1;1,0>:f                   {@3,$13}
        mul (8|M0)               acc2.0<1>:f   r37.0<1;1,0>:f    r45.0<1;1,0>:f   {Compacted,$12.dst}
        mul (8|M0)               acc3.0<1>:f   r38.0<1;1,0>:f    r46.0<1;1,0>:f   {Compacted,$13.dst}
        mul (8|M0)               r35.0<1>:f    acc0.0<1;1,0>:f   r47.0<1;1,0>:f   {Compacted,$6.dst}
        mul (8|M0)               r36.0<1>:f    acc1.0<1;1,0>:f   r48.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r37.0<1>:f    acc2.0<1;1,0>:f   r49.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r38.0<1>:f    acc3.0<1;1,0>:f   r50.0<1;1,0>:f   {Compacted}
L1456:
        join (8|M0)                          L2464                                
L1472:
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   (abs)r35.0<1;1,0>:f  (abs)r36.0<1;1,0>:f {Compacted,F@3}
        sel (8|M0)    (ge)f0.0   acc1.0<1>:f   (abs)r37.0<1;1,0>:f  (abs)r38.0<1;1,0>:f {Compacted,F@2}
(W)     mov (8|M0)               r53.0<1>:ud   0xFF800000:ud                             
        sel (8|M0)    (ge)f0.0   r53.0<1>:f    acc0.0<1;1,0>:f   acc1.0<1;1,0>:f  {I@1}
(W)     mov (4|M0)               r81.0<1>:ud   r53.4<1;1,0>:ud                  {F@1}
(W)     sel (4|M0)    (ge)f0.0   r54.0<1>:f    r53.0<1;1,0>:f    r81.0<1;1,0>:f   {I@1}
(W)     mov (2|M0)               r82.0<1>:ud   r54.2<1;1,0>:ud                  {F@1}
(W)     sel (2|M0)    (ge)f0.0   r55.0<1>:f    r54.0<1;1,0>:f    r82.0<1;1,0>:f   {I@1}
(W)     sel (1|M0)    (ge)f0.0   r4.7<1>:f     r55.0<0;1,0>:f    r55.1<0;1,0>:f   {F@1}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:f     r4.7<0;1,0>:f     0.0:f               {F@1}
(~f0.1) goto (8|M0)                          L1680                  L1680                
L1632:
(W)     math.inv (1|M0)          r6.2<1>:f     r4.7<0;1,0>:f                    {$14}
(W)     mul (1|M0)               r6.3<1>:f     r6.2<0;1,0>:f     32767.0:f               {$14.dst}
        goto (8|M0)                          L1680                  L1704                
L1680:
        join (8|M0)                          L1704                                
L1696:
(W)     mov (1|M0)               r6.3<1>:f     0.0:f                               {Compacted}
L1704:
        join (8|M0)                          L2464                                
L1720:
        cmp (8|M0)    (eq)f0.0   null<1>:w     r5.0<1;1,0>:w     0:w              
(~f0.0) goto (8|M0)                          L1856                  L1856                
L1752:
(W)     mul (8|M0)               acc0.0<1>:d   r27.0<1;1,0>:d    r5.8<0;1,0>:uw   {Compacted}
(W)     mul (1|M0)               r6.4<1>:f     r4.7<0;1,0>:f     3.051851e-05:f              
(W)     mov (1|M0)               a0.0<1>:ud    r6.1<0;1,0>:d                    {A@1}
        mach (8|M0)              r56.0<1>:d    r27.0<1;1,0>:d    r5.4<0;1,0>:d    {Compacted}
        mov (8|M0)               r57.0<1>:f    r6.4<0;1,0>:f                    {Compacted,F@1}
        add (8|M0)               acc0.0<1>:d   r56.0<1;1,0>:d    r25.0<1;1,0>:d   {I@1}
        shl (8|M0)               r56.0<1>:d    acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r56     r57:1   a0.0        0x22000504           {ExBSO,A@1,$15} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L1856:
        join (8|M0)                          L2464                                
L1872:
(W)     shr (1|M0)               r6.5<1>:ud    r3.6<0;1,0>:ud    3:w              
(W)     mul (1|M0)               acc0.0<1>:d   r5.4<0;1,0>:d     r3.4<0;1,0>:uw  
        mul (8|M0)               acc2.0<1>:f   r37.0<1;1,0>:f    r6.3<0;1,0>:f    {Compacted}
        mul (8|M0)               acc3.0<1>:f   r38.0<1;1,0>:f    r6.3<0;1,0>:f    {Compacted}
(W)     mach (1|M0)              r70.0<1>:d    r5.4<0;1,0>:d     r3.2<0;1,0>:d   
(W)     mul (1|M0)               acc0.0<1>:d   r6.5<0;1,0>:d     r3.4<0;1,0>:uw   {I@3}
        mul (8|M0)               acc4.0<1>:f   r35.0<1;1,0>:f    r6.3<0;1,0>:f    {Compacted}
        mul (8|M0)               acc5.0<1>:f   r36.0<1;1,0>:f    r6.3<0;1,0>:f    {Compacted}
(W)     mach (1|M0)              r71.0<1>:d    r6.5<0;1,0>:d     r3.2<0;1,0>:d   
        rnde (8|M0)              r66.0<1>:f    acc2.0<1;1,0>:f                  {Compacted}
(W)     shl (1|M0)               r54.4<1>:d    r3.6<0;1,0>:d     3:w              
        rnde (8|M0)              r68.0<1>:f    acc3.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r62.0<1>:f    acc4.0<1;1,0>:f                  {Compacted}
(W)     add (1|M0)               r6.6<1>:d     r71.0<0;1,0>:d    r3.7<0;1,0>:d    {I@2}
        rnde (8|M0)              r64.0<1>:f    acc5.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r67.0<1>:d    r66.0<1;1,0>:f                   {Compacted,F@4}
(W)     and (1|M0)               r72.0<1>:d    r54.4<0;1,0>:d    56:w               {Compacted,I@3}
        mov (8|M0)               r69.0<1>:d    r68.0<1;1,0>:f                   {Compacted,F@3}
(W)     shl (1|M0)               r6.7<1>:d     r6.6<0;1,0>:d     7:w               {I@4}
        mov (8|M0)               r63.0<1>:d    r62.0<1;1,0>:f                   {Compacted,F@2}
        mov (8|M0)               r65.0<1>:d    r64.0<1;1,0>:f                   {Compacted,F@1}
        shr (8|M0)               r75.0<1>:ud   r67.0<1;1,0>:ud   8:w               {I@6}
        shr (8|M0)               r76.0<1>:ud   r69.0<1;1,0>:ud   8:w               {I@5}
(W)     add3 (1|M0)              r54.5<1>:d    r70.0<0;0>:d      r6.7<0;0>:d       r72.0<0>:d       {I@5}
        shr (8|M0)               r73.0<1>:ud   r63.0<1;1,0>:ud   8:w               {I@5}
        shr (8|M0)               r74.0<1>:ud   r65.0<1;1,0>:ud   8:w               {I@5}
        mov (8|M0)               r83.0<4>:b    r75.0<1;1,0>:d                   {I@5}
        mov (8|M0)               r85.0<4>:b    r67.0<1;1,0>:d                  
        mov (8|M0)               r84.0<4>:b    r76.0<1;1,0>:d                   {I@6}
(W)     shl (1|M0)               r54.6<1>:d    r54.5<0;1,0>:d    2:w               {I@6}
        mov (8|M0)               r86.0<4>:b    r69.0<1;1,0>:d                  
(W)     mov (1|M0)               a0.0<1>:ud    r6.1<0;1,0>:d                    {A@1}
        mov (8|M0)               r77.0<4>:b    r73.0<1;1,0>:d                   {I@7}
        mov (8|M0)               r79.0<4>:b    r63.0<1;1,0>:d                  
        mov (8|M0)               r77.1<4>:b    r74.0<1;1,0>:d                   {I@7}
        mov (8|M0)               r79.1<4>:b    r65.0<1;1,0>:d                  
        mov (8|M0)               r77.2<4>:b    r83.0<4;1,0>:b                   {I@7}
(W)     mov (1|M0)               r78.0<1>:ud   r54.6<0;1,0>:ud                  {I@7}
        mov (8|M0)               r79.2<4>:b    r85.0<4;1,0>:b                  
        mov (8|M0)               r77.3<4>:b    r84.0<4;1,0>:b                  
(W)     add (1|M0)               r80.0<1>:d    r54.6<0;1,0>:d    256:w               {Compacted}
        mov (8|M0)               r79.3<4>:b    r86.0<4;1,0>:b                   {I@7}
(W)     send.ugm (1|M0)          null     r78     r77:1   a0.0        0x2200B704           {ExBSO,A@3,$0} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r80     r79:1   a0.0        0x2200B704           {ExBSO,A@1,$1} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
L2464:
        join (8|M0)                          L2480                                
L2480:
(W)     mov (8|M0)               r255.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
(W)     send.gtwy (1|M0)         null     r255    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L2504:
(W)     mov (16|M0)              null<1>:ud    0xDFC8AAB3:ud                             
(W)     mov (16|M0)              null<1>:ud    0x55EA6B7F:ud                             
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
