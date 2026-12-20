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
(W)     mov (8|M0)               r2.0<1>:ud    r0.0<1;1,0>:ud                   {$0.dst}
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     mul (1|M0)               acc0.0<1>:d   r5.6<0;1,0>:d     r5.14<0;1,0>:uw  {A@1}
        sync.nop                             null                             {Compacted,$1.dst}
(W)     shl (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     7:w               {Compacted,I@3}
(W)     mach (1|M0)              r7.0<1>:d     r5.6<0;1,0>:d     r5.7<0;1,0>:d   
        add3 (8|M0)              r8.0<1>:d     r3.0<0;0>:d       r1.0<1;0>:uw      r4.0<0>:d        {I@2}
(W)     mul (1|M0)               r3.1<1>:d     r7.0<0;1,0>:d     3:w               {Compacted,I@2}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r8.0<1;1,0>:ud    r3.1<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L2328                  L2328                
L408:
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r5.6<0;1,0>:d     0:w              
(W)     mul (8|M0)               acc0.0<1>:ud  r8.0<1;1,0>:ud    0xAAAB:uw             
        mach (8|M0)              r9.0<1>:ud    r8.0<1;1,0>:ud    0xAAAAAAAB:ud              {AccWrEn}
        shr (8|M0)               r10.0<1>:ud   r9.0<1;1,0>:ud    1:w               {I@1}
(~f1.0) goto (8|M0)                          L520                  L520                
L488:
        mov (8|M0)               r11.0<1>:d    -1:w                              
        goto (8|M0)                          L520                  L896                
L520:
        join (8|M0)                          L896                                
L536:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r4.3<1>:f     r5.6<0;1,0>:ud                   {A@1}
(W)     mov (1|M0)               r7.4<1>:f     0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r13.0<1>:f    r4.3<0;1,0>:f                    {@2,$3}
        mov (8|M0)               r12.0<1>:f    r10.0<1;1,0>:ud                  {Compacted,I@6}
        sync.nop                             null                             {Compacted,$3.dst}
(W)     mad (1|M0)               r3.4<1>:f     r13.0<0;0>:f      r7.4<0;0>:f       r13.0<0>:f       {F@2}
(W)     mov (1|M0)               r3.2<1>:ud    r4.3<0;1,0>:f                   
        mov (8|M0)               r15.0<1>:ud   r12.0<1;1,0>:f                   {F@2}
        mul (8|M0)               r14.0<1>:f    r12.0<1;1,0>:f    r3.4<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r3.3<1>:d     r5.6<0;1,0>:d     -r3.2<0;1,0>:d   {I@2}
        add (8|M0)               r15.0<1>:d    r10.0<1;1,0>:d    -r15.0<1;1,0>:d  {Compacted,I@2}
        mov (8|M0)               r16.0<1>:ud   r14.0<1;1,0>:f                   {F@1}
(W)     mov (1|M0)               r13.1<1>:f    r3.3<0;1,0>:ud                   {I@3}
        mov (8|M0)               r17.0<1>:f    r15.0<1;1,0>:ud                  {Compacted,I@2}
        mov (8|M0)               r22.0<1>:f    r16.0<1;1,0>:ud                  {Compacted,I@1}
        mad (8|M0)               acc0.0<1>:f   r12.0<1;0>:f      r22.0<1;0>:f      -r4.3<0>:f       {Compacted,F@1}
        mad (8|M0)               acc1.0<1>:f   r17.0<1;0>:f      r22.0<1;0>:f      -r13.1<0>:f      {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mul (8|M0)               r21.0<1>:f    r3.4<0;1,0>:f     acc0.0<1;1,0>:f 
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
        mov (8|M0)               r23.0<1>:ud   r21.0<1;1,0>:f                   {A@1}
        add (8|M0)               r23.0<1>:d    r23.0<1;1,0>:d    r16.0<1;1,0>:d   {Compacted,I@1}
(W)     mul (8|M0)               acc0.0<1>:d   r23.0<1;1,0>:d    r5.12<0;1,0>:uw  {Compacted,I@1}
        mach (8|M0)              r23.0<1>:d    r23.0<1;1,0>:d    r5.6<0;1,0>:d    {Compacted}
        add (8|M0)               r24.0<1>:d    r10.0<1;1,0>:d    -r23.0<1;1,0>:d  {Compacted,I@1}
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r24.0<1;1,0>:ud   r5.6<0;1,0>:ud   {I@1}
(~f0.1) sel (8|M0)               r28.0<1>:d    r5.6<0;1,0>:d     0:w              
        add3 (8|M0)              r11.0<1>:d    r10.0<1;0>:d      -r23.0<1;0>:d     -r28.0<1>:d      {I@1}
L896:
        join (8|M0)                          L2328                                
L912:
(~f1.0) goto (8|M0)                          L960                  L960                
L928:
        mov (8|M0)               r25.0<1>:d    -1:w                              
        goto (8|M0)                          L960                  L1336                
L960:
        join (8|M0)                          L1336                                
L976:
(W)     mul (1|M0)               r3.5<1>:d     r5.6<0;1,0>:d     3:w              
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r13.2<1>:f    r3.5<0;1,0>:ud                   {A@1}
(W)     mov (1|M0)               r7.5<1>:f     0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r13.3<1>:f    r13.2<0;1,0>:f                   {@2,$4}
        mov (8|M0)               r26.0<1>:f    r8.0<1;1,0>:ud                   {Compacted}
        sync.nop                             null                             {Compacted,$4.dst}
(W)     mad (1|M0)               r6.4<1>:f     r13.3<0;0>:f      r7.5<0;0>:f       r13.3<0>:f       {F@2}
(W)     mov (1|M0)               r3.6<1>:ud    r13.2<0;1,0>:f                  
        mov (8|M0)               r29.0<1>:ud   r26.0<1;1,0>:f                   {F@2}
        mul (8|M0)               r27.0<1>:f    r26.0<1;1,0>:f    r6.4<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r3.7<1>:d     r3.5<0;1,0>:d     -r3.6<0;1,0>:d   {I@2}
        add (8|M0)               r29.0<1>:d    r8.0<1;1,0>:d     -r29.0<1;1,0>:d  {Compacted,I@2}
        mov (8|M0)               r30.0<1>:ud   r27.0<1;1,0>:f                   {F@1}
(W)     mov (1|M0)               r13.4<1>:f    r3.7<0;1,0>:ud                   {I@3}
        mov (8|M0)               r31.0<1>:f    r29.0<1;1,0>:ud                  {Compacted,I@2}
        mov (8|M0)               r38.0<1>:f    r30.0<1;1,0>:ud                  {Compacted,I@1}
        mad (8|M0)               acc0.0<1>:f   r26.0<1;0>:f      r38.0<1;0>:f      -r13.2<0>:f      {Compacted,F@1}
        mad (8|M0)               acc1.0<1>:f   r31.0<1;0>:f      r38.0<1;0>:f      -r13.4<0>:f      {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mul (8|M0)               r35.0<1>:f    r6.4<0;1,0>:f     acc0.0<1;1,0>:f 
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
        mov (8|M0)               r36.0<1>:ud   r35.0<1;1,0>:f                   {A@1}
        add (8|M0)               r37.0<1>:d    r36.0<1;1,0>:d    r30.0<1;1,0>:d   {Compacted,I@1}
(W)     mul (8|M0)               acc0.0<1>:d   r37.0<1;1,0>:d    r3.10<0;1,0>:uw  {Compacted,I@1}
        mach (8|M0)              r37.0<1>:d    r37.0<1;1,0>:d    r3.5<0;1,0>:d    {Compacted}
        add (8|M0)               r37.0<1>:d    r8.0<1;1,0>:d     -r37.0<1;1,0>:d  {Compacted,I@1}
        cmp (8|M0)    (ge)f1.1   r40.0<1>:ud   r37.0<1;1,0>:ud   r3.5<0;1,0>:ud   {I@1}
        add3 (8|M0)              r25.0<1>:d    r36.0<1;0>:d      r30.0<1;0>:d      -r40.0<1>:d      {I@1}
L1336:
        join (8|M0)                          L2328                                
L1352:
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r6.3<0;1,0>:d     0:w              
(W)     mov (1|M0)               r6.6<1>:d     r5.2<0;1,0>:d                   
(W)     mov (1|M0)               r6.7<1>:d     r5.3<0;1,0>:d                   
(f0.1)  sel (8|M0)               r39.0<1>:d    r11.0<1;1,0>:d    r25.0<1;1,0>:d   {I@5}
(W&f0.1) sel (1|M0)              r6.5<1>:d     r5.4<0;1,0>:d     r5.5<0;1,0>:d   
        shl (8|M0)               r42.0<1>:d    r39.0<1;1,0>:d    1:w               {Compacted,I@2}
        shl (8|M0)               r41.0<1>:d    r42.0<1;1,0>:d    2:w               {Compacted,I@1}
        shr (8|M0)               r42.0<1>:ud   r42.0<1;1,0>:ud   30:w              
        addc (8|M0)              r43.0<1>:ud   r41.0<1;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               r44.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r45.1<2>:ud   r44.0<1;0>:ud     r42.0<1;0>:ud     r5.1<0>:ud       {I@1}
        mov (8|M0)               r45.0<2>:d    r43.0<1;1,0>:d                  
        send.ugm (8|M0)          r47      r45     null:0  0x0            0x04201580           {A@1,$5} // wr:2+0, rd:2; load.ugm.d32x2.a64
        sel (8|M0)    (ge)f0.0   r49.0<1>:d    r47.0<1;1,0>:d    0:w               {Compacted,$5.dst}
        sel (8|M0)    (ge)f0.0   r53.0<1>:d    r48.0<1;1,0>:d    0:w               {Compacted}
        sel (8|M0)    (lt)f0.0   r50.0<1>:d    r49.0<1;1,0>:d    r6.5<0;1,0>:d    {Compacted,I@2}
        add (8|M0)               r51.0<1>:d    r6.5<0;1,0>:d     -r50.0<1;1,0>:d  {Compacted,I@1}
        sel (8|M0)    (lt)f0.0   r52.0<1>:ud   r6.2<0;1,0>:ud    r51.0<1;1,0>:ud  {Compacted,I@1}
        sel (8|M0)    (lt)f0.0   r54.0<1>:d    r53.0<1;1,0>:d    r52.0<1;1,0>:d   {Compacted,I@1}
        cmp (8|M0)    (gt)f0.0   null<1>:d     r54.0<1;1,0>:d    0:w               {I@1}
(f0.0)  goto (8|M0)                          L1640                  L1640                
L1608:
        mov (8|M0)               r55.0<1>:d    0:w                              
        goto (8|M0)                          L1640                  L2232                
L1640:
        join (8|M0)                          L2232                                
L1656:
(W)     mul (8|M0)               acc0.0<1>:d   r39.0<1;1,0>:d    r6.4<0;1,0>:uw   {Compacted}
        mach (8|M0)              r56.0<1>:d    r39.0<1;1,0>:d    r6.2<0;1,0>:d    {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r11.0<1;1,0>:d    r6.2<0;1,0>:uw   {Compacted}
        mach (8|M0)              r57.0<1>:d    r11.0<1;1,0>:d    r6.1<0;1,0>:d    {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r25.0<1;1,0>:d    r6.0<0;1,0>:uw   {Compacted}
        mul (8|M0)               r58.0<1>:d    r10.0<1;1,0>:d    -3:w               {Compacted}
(W)     mov (1|M0)               r7.1<1>:d     r4.4<0;1,0>:d                   
(W)     mov (1|M0)               r7.2<1>:d     r4.5<0;1,0>:d                   
(W)     mov (1|M0)               r7.3<1>:d     0:w                              
        mov (8|M0)               r60.0<1>:f    2.938736e-39:f                               {Compacted}
        mach (8|M0)              r59.0<1>:d    r25.0<1;1,0>:d    r6.0<0;1,0>:d    {Compacted}
L1768:
(f0.1)  goto (8|M0)                          L1832                  L1832                
L1784:
        add (8|M0)               r61.0<1>:d    r50.0<1;1,0>:d    r7.3<0;1,0>:d    {Compacted,I@3}
(W)     mul (8|M0)               acc0.0<1>:d   r61.0<1;1,0>:d    r6.0<0;1,0>:uw   {Compacted,I@1}
        mach (8|M0)              r61.0<1>:d    r61.0<1;1,0>:d    r6.0<0;1,0>:d    {Compacted}
        add (8|M0)               r62.0<1>:d    r61.0<1;1,0>:d    r57.0<1;1,0>:d   {Compacted,I@1}
        goto (8|M0)                          L1832                  L1880                
L1832:
        join (8|M0)                          L1880                                
L1848:
        add (8|M0)               r63.0<1>:d    r50.0<1;1,0>:d    r7.3<0;1,0>:d    {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r63.0<1;1,0>:d    r6.2<0;1,0>:uw   {Compacted,I@1}
        mach (8|M0)              r63.0<1>:d    r63.0<1;1,0>:d    r6.1<0;1,0>:d    {Compacted}
        add (8|M0)               r62.0<1>:d    r59.0<1;1,0>:d    r63.0<1;1,0>:d   {Compacted,I@1}
L1880:
        join (8|M0)                          L2184                                
L1896:
        add3 (8|M0)              r64.0<1>:d    r62.0<1;0>:d      r58.0<1;0>:d      r8.0<1>:d        {I@2}
        addc (8|M0)              r65.0<1>:ud   r7.1<0;1,0>:ud    r64.0<1;1,0>:ud  {AccWrEn,Compacted,I@1}
        mov (8|M0)               r66.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r70.0<1>:ud   r56.0<1;1,0>:ud   r7.3<0;1,0>:ud   {AccWrEn,Compacted}
        add (8|M0)               r67.1<2>:ud   r66.0<1;1,0>:ud   r7.2<0;1,0>:ud   {I@2}
        shl (8|M0)               r71.0<1>:d    r70.0<1;1,0>:d    2:w               {Compacted,I@2}
        shl (8|M0)               r72.0<1>:d    acc0.0<1;1,0>:d   2:w              
        shr (8|M0)               r70.0<1>:ud   r70.0<1;1,0>:ud   30:w              
        addc (8|M0)              r73.0<1>:ud   r71.0<1;1,0>:ud   r6.6<0;1,0>:ud   {AccWrEn,Compacted,I@3}
        mov (8|M0)               r67.0<2>:d    r65.0<1;1,0>:d                  
        or (8|M0)                r72.0<1>:d    r72.0<1;1,0>:d    r70.0<1;1,0>:d   {Compacted,I@3}
        mov (8|M0)               r78.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        send.ugm (8|M0)          r69      r67     null:0  0x0            0x04100980           {A@3,$6} // wr:2+0, rd:1; load.ugm.d8u32.a64
        add3 (8|M0)              r74.1<2>:ud   r78.0<1;0>:ud     r72.0<1;0>:ud     r6.7<0>:ud       {I@1}
        mov (8|M0)               r74.0<2>:d    r73.0<1;1,0>:d                  
(W)     add (1|M0)               r7.3<1>:d     r7.3<0;1,0>:d     1:w               {Compacted}
        send.ugm (8|M0)          r76      r74     null:0  0x0            0x04100580           {A@2,$7} // wr:2+0, rd:1; load.ugm.d32.a64
        cmp (8|M0)    (lt)f1.1   null<1>:d     r7.3<0;1,0>:d     r54.0<1;1,0>:d   {I@1}
        mov (8|M0)               r85.0<1>:uw   r69.0<4;1,0>:ub                  {$6.dst}
        sync.nop                             null                             {Compacted,$7.dst}
        mul (8|M0)               acc0.0<1>:d   r76.0<1;1,0>:d    r85.0<1;1,0>:uw  {Compacted,I@1}
        add (8|M0)               r60.0<1>:d    r60.0<1;1,0>:d    acc0.0<1;1,0>:d  {F@1}
(f1.1)  goto.b (8|M0)                        L2184                  L1768                
L2184:
        join (8|M0)                          L2232                                
L2200:
        asr (8|M0)               r77.0<1>:d    r60.0<1;1,0>:d    22:w               {Compacted,I@3}
        sel (8|M0)    (ge)f0.0   r79.0<1>:d    r77.0<1;1,0>:d    0:w               {Compacted,I@1}
        sel (8|M0)    (lt)f0.0   r55.0<1>:ud   r79.0<1;1,0>:ud   0xFF:uw              {I@1}
L2232:
        join (8|M0)                          L2328                                
L2248:
        addc (8|M0)              r80.0<1>:ud   r4.6<0;1,0>:ud    r8.0<1;1,0>:ud   {AccWrEn,Compacted}
        mov (8|M0)               r84.0<1>:ud   r55.0<4;1,0>:ub                  {I@3}
        mov (8|M0)               r81.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M0)               r82.1<2>:ud   r81.0<1;1,0>:ud   r4.7<0;1,0>:ud   {I@1}
        mov (8|M0)               r82.0<2>:d    r80.0<1;1,0>:d                  
        send.ugm (8|M0)          null     r82     r84:1   0x0            0x04000984           {A@1,$8} // wr:2+1, rd:0; store.ugm.d8u32.a64
L2328:
        join (8|M0)                          L2344                                
L2344:
(W)     mov (8|M0)               r127.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L2368:
(W)     mov (16|M0)              null<1>:ud    0x903F10A:ud                             
(W)     mov (16|M0)              null<1>:ud    0x26F9DE13:ud                             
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
