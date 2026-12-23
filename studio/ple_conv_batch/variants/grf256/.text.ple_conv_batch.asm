// Variant grf256: shipped ple_conv_batch.cl compiled with the engine flags and -cl-intel-256-GRF-per-thread (SIMD8 kept), not hand-edited.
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
        add3 (8|M0)              r7.0<1>:d     r3.0<0;0>:d       r1.0<1;0>:uw      r4.0<0>:d        {I@1}
        sync.nop                             null                             {Compacted,$2.dst}
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r7.0<1;1,0>:ud    r5.6<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L2408                  L2408                
L368:
        mul (8|M0)               acc0.0<1>:ud  r7.0<1;1,0>:ud    r5.14<0;1,0>:uw 
(W)     add (1|M0)               r3.1<1>:d     r5.7<0;1,0>:d     -1:w              
        shl (8|M0)               r17.0<1>:d    r7.0<1;1,0>:d     2:w               {Compacted}
        mach (8|M0)              r12.0<1>:ud   r7.0<1;1,0>:ud    r5.7<0;1,0>:ud   {AccWrEn,Compacted}
        shr (8|M0)               r18.0<1>:ud   r7.0<1;1,0>:ud    30:w              
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r6.1<0;1,0>:d     0:w              
(W)     shl (1|M0)               r3.2<1>:d     r3.1<0;1,0>:d     2:w               {I@5}
(W)     shr (1|M0)               r4.3<1>:ud    r3.1<0;1,0>:ud    30:w              
        mov (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        shl (8|M0)               r10.0<1>:d    r12.0<1;1,0>:d    2:w               {Compacted,I@6}
        shl (8|M0)               r9.0<1>:d     r11.0<1;1,0>:d    2:w               {Compacted,I@2}
        shr (8|M0)               r8.0<1>:ud    r11.0<1;1,0>:ud   30:w              
        addc (8|M0)              r13.0<1>:ud   r9.0<1;1,0>:ud    r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        or (8|M0)                r10.0<1>:d    r10.0<1;1,0>:d    r8.0<1;1,0>:d    {Compacted,I@2}
        add3 (8|M0)              r14.0<1>:ud   acc0.0<1;0>:ud    r10.0<1;0>:ud     r5.1<0>:ud       {I@1}
        addc (8|M0)              r15.0<1>:ud   r13.0<1;1,0>:ud   r3.2<0;1,0>:ud   {AccWrEn,Compacted}
        add3 (8|M0)              r16.0<1>:ud   acc0.0<1;0>:ud    r14.0<1;0>:ud     r4.3<0>:ud       {I@2}
        addc (8|M0)              r19.0<1>:ud   r17.0<1;1,0>:ud   r4.4<0;1,0>:ud   {AccWrEn,Compacted}
        add3 (8|M0)              r22.0<1>:ud   acc0.0<1;0>:ud    r18.0<1;0>:ud     r4.5<0>:ud      
        addc (8|M0)              r20.0<1>:ud   r17.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn,Compacted}
        add3 (8|M0)              r23.0<1>:ud   acc0.0<1;0>:ud    r18.0<1;0>:ud     r4.7<0>:ud      
        addc (8|M0)              r21.0<1>:ud   r17.0<1;1,0>:ud   r5.4<0;1,0>:ud   {AccWrEn,Compacted}
        add3 (8|M0)              r26.0<1>:ud   acc0.0<1;0>:ud    r18.0<1;0>:ud     r5.5<0>:ud      
(f1.1)  goto (8|M0)                          L2408                  L2408                
L664:
        mov (8|M0)               r27.0<2>:d    r15.0<1;1,0>:d                   {I@7}
        mov (8|M0)               r27.1<2>:d    r16.0<1;1,0>:d                   {I@7}
(W)     mul (1|M0)               acc0.0<1>:d   r3.1<0;1,0>:d     r6.0<0;1,0>:uw   {Compacted}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r5.7<0;1,0>:ud    0x1:uw             
(W)     shl (1|M0)               r3.3<1>:d     r5.6<0;1,0>:d     2:w              
(W)     shr (1|M0)               r24.1<1>:ud   r5.6<0;1,0>:ud    30:w              
        send.ugm (8|M0)          r25      r27     null:0  0x0            0x04100580           {A@5,$3} // wr:2+0, rd:1; load.ugm.d32.a64
(W)     mov (1|M0)               r3.4<1>:f     0xB5BFBE8E:f                              
(W)     mov (1|M0)               r3.5<1>:f     0xBF317200:f                              
(W)     mov (1|M0)               r3.6<1>:d     0:w                              
(W)     mach (1|M0)              r24.0<1>:d    r3.1<0;1,0>:d     r6.0<0;1,0>:d    {Compacted}
L824:
        mov (8|M0)               r29.0<2>:d    r19.0<1;1,0>:d                  
        mov (8|M0)               r31.0<2>:d    r20.0<1;1,0>:d                  
        mov (8|M0)               r33.0<2>:d    r21.0<1;1,0>:d                   {$4.src}
        mov (8|M0)               r29.1<2>:d    r22.0<1;1,0>:d                  
        mov (8|M0)               r31.1<2>:d    r23.0<1;1,0>:d                  
        mov (8|M0)               r33.1<2>:d    r26.0<1;1,0>:d                  
        send.ugm (8|M0)          r35      r29     null:0  0x0            0x04100580           {A@3,$5} // wr:2+0, rd:1; load.ugm.d32.a64
        send.ugm (8|M0)          r36      r31     null:0  0x0            0x04100580           {A@2,$6} // wr:2+0, rd:1; load.ugm.d32.a64
        send.ugm (8|M0)          r37      r33     null:0  0x0            0x04100580           {A@1,$7} // wr:2+0, rd:1; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$5.dst}
        mul (8|M0)               r38.0<1>:f    r25.0<1;1,0>:f    r35.0<1;1,0>:f   {Compacted,$3.dst}
(~f0.0) goto (8|M0)                          L1720                  L1720                
L1000:
(W)     mov (1|M0)               r3.7<1>:d     1:w                              
(W)     mov (1|M0)               r6.2<1>:d     0:w                              
(W)     mov (1|M0)               r6.3<1>:d     r3.6<0;1,0>:d                   
L1048:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r6.3<0;1,0>:ud    r24.0<0;1,0>:ud  {I@1}
(f1.0)  goto (8|M0)                          L1256                  L1256                
L1080:
(W)     add (1|M0)               r6.4<1>:d     r6.3<0;1,0>:d     -r24.0<0;1,0>:d 
(W)     mul (1|M0)               acc0.0<1>:ud  r6.4<0;1,0>:ud    r5.12<0;1,0>:uw  {I@1}
(W)     mach (1|M0)              r40.0<1>:ud   r6.4<0;1,0>:ud    r5.6<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r39.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r6.7<1>:d     r40.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shl (1|M0)               r6.5<1>:d     r39.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r6.6<1>:ud    r39.0<0;1,0>:ud   30:w              
(W)     addc (1|M0)              r41.0<1>:ud   r4.4<0;1,0>:ud    r6.5<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r24.2<1>:d    r6.7<0;1,0>:d     r6.6<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r42.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r42.2<2>:d    r41.0<0;1,0>:d                   {I@3}
(W)     add3 (1|M0)              r42.3<2>:ud   r42.0<0;0>:ud     r4.5<0;0>:ud      r24.2<0>:ud      {I@2}
        goto (8|M0)                          L1256                  L1416                
L1256:
        join (8|M0)                          L1416                                
L1272:
(W)     mul (1|M0)               acc0.0<1>:ud  r6.3<0;1,0>:ud    r5.12<0;1,0>:uw 
(W)     mach (1|M0)              r44.0<1>:ud   r6.3<0;1,0>:ud    r5.6<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r43.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r24.5<1>:d    r44.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shl (1|M0)               r24.3<1>:d    r43.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r24.4<1>:ud   r43.0<0;1,0>:ud   30:w              
(W)     addc (1|M0)              r45.0<1>:ud   r5.2<0;1,0>:ud    r24.3<0;1,0>:ud  {AccWrEn,I@2}
(W)     or (1|M0)                r24.6<1>:d    r24.5<0;1,0>:d    r24.4<0;1,0>:d   {I@2}
(W)     mov (1|M0)               r46.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r42.2<2>:d    r45.0<0;1,0>:d                   {I@3}
(W)     add3 (1|M0)              r42.3<2>:ud   r46.0<0;0>:ud     r5.3<0;0>:ud      r24.6<0>:ud      {I@2}
L1416:
        join (8|M0)                          L1720                                
L1432:
        addc (8|M0)              r47.0<1>:ud   r17.0<1;1,0>:ud   r42.2<0;1,0>:ud  {AccWrEn,Compacted,I@3}
(W)     shl (1|M0)               r24.7<1>:d    r6.2<0;1,0>:d     2:w              
(W)     shr (1|M0)               r41.1<1>:ud   r6.2<0;1,0>:ud    30:w              
(W)     add (1|M0)               r41.2<1>:d    r3.7<0;1,0>:d     1:w              
        mov (8|M0)               r52.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r51.0<1>:ud   r13.0<1;1,0>:ud   r24.7<0;1,0>:ud  {AccWrEn,Compacted,I@4}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r41.2<0;1,0>:ud   r5.7<0;1,0>:ud   {I@3}
        add3 (8|M0)              r48.1<2>:ud   r52.0<1;0>:ud     r18.0<1;0>:ud     r42.3<0>:ud      {I@3}
        mov (8|M0)               r54.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r48.0<2>:d    r47.0<1;1,0>:d                  
        add3 (8|M0)              r55.1<2>:ud   r54.0<1;0>:ud     r14.0<1;0>:ud     r41.1<0>:ud      {I@2}
        mov (8|M0)               r55.0<2>:d    r51.0<1;1,0>:d                  
        send.ugm (8|M0)          r50      r48     null:0  0x0            0x04100580           {A@3,$8} // wr:2+0, rd:1; load.ugm.d32.a64
        send.ugm (8|M0)          r53      r55     null:0  0x0            0x04100580           {A@1,$9} // wr:2+0, rd:1; load.ugm.d32.a64
        sync.allwr                           ($8,$9)                
        mad (8|M0)               r38.0<1>:f    r38.0<1;0>:f      r50.0<1;0>:f      r53.0<1>:f       {Compacted,F@1}
(~f0.1) goto (8|M0)                          L1720                  L1720                
L1664:
(W)     mov (1|M0)               r6.2<1>:d     r3.7<0;1,0>:d                   
(W)     add (1|M0)               r6.3<1>:d     r6.3<0;1,0>:d     r6.0<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               r3.7<1>:d     r41.2<0;1,0>:d                  
(W)     jmpi                                 L1048                                
L1720:
        join (8|M0)                          L2408                                
L1736:
        mul (8|M0)               acc0.0<1>:f   r38.0<1;1,0>:f    -1.442695e+00:f               {F@1}
        cmp (8|M0)    (gt)f0.1   null<1>:f     r38.0<1;1,0>:f    105.0:f               {I@6}
        cmp (8|M0)    (lt)f1.1   null<1>:f     r38.0<1;1,0>:f    -105.0:f              
(W)     mov (1|M0)               r41.7<1>:f    0x4F800000:f                               {Compacted}
(W)     mov (1|M0)               r42.2<1>:hf   0x1:hf                             
        rndz (8|M0)              r60.0<1>:f    acc0.0<1;1,0>:f                  {Compacted}
        addc (8|M0)              r67.0<1>:ud   r19.0<1;1,0>:ud   r3.3<0;1,0>:ud   {AccWrEn,Compacted,A@1}
(W)     add (1|M0)               r3.6<1>:d     r3.6<0;1,0>:d     1:w              
        mad (8|M0)               acc2.0<1>:f   -r38.0<1;0>:f     r60.0<1;0>:f      r3.5<0>:f        {Compacted}
        math.exp (8|M0)          r61.0<1>:f    r60.0<1;1,0>:f                   {$10}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r60.0<1;0>:f      r3.4<0>:f        {Compacted}
        add3 (8|M0)              r22.0<1>:ud   acc0.0<1;0>:ud    r22.0<1;0>:ud     r24.1<0>:ud     
        addc (8|M0)              r68.0<1>:ud   r20.0<1;1,0>:ud   r3.3<0;1,0>:ud   {AccWrEn,Compacted}
        mul (8|M0)               r59.0<1>:f    acc2.0<1;1,0>:f   1.442695e+00:f              
        add3 (8|M0)              r23.0<1>:ud   acc0.0<1;0>:ud    r23.0<1;0>:ud     r24.1<0>:ud     
        addc (8|M0)              r69.0<1>:ud   r21.0<1;1,0>:ud   r3.3<0;1,0>:ud   {AccWrEn,Compacted}
        sync.nop                             null                             {Compacted,F@1}
        math.exp (8|M0)          r62.0<1>:f    r59.0<1;1,0>:f                   {$11}
        add3 (8|M0)              r26.0<1>:ud   acc0.0<1;0>:ud    r26.0<1;0>:ud     r24.1<0>:ud     
        sync.allwr                           ($10,$11)                
        mul (8|M0)               acc0.0<1>:f   r61.0<1;1,0>:f    r62.0<1;1,0>:f   {Compacted,A@1}
        add (8|M0)               r61.0<1>:f    acc0.0<1;1,0>:f   1.0:f               {Compacted}
(f0.1)  mov (8|M0)               r61.0<1>:f    1.0:f                              
(~f1.1) sel (8|M0)               r63.0<1>:f    r61.0<1;1,0>:f    inf:f               {F@1}
        and (8|M0)    (eq)f0.1   r64.0<1>:d    r63.0<1;1,0>:d    2139095040:d               {F@1}
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r64.0<1;1,0>:ud   0x64000000:ud              {I@1}
(f0.1)  sel (8|M0)               r65.0<1>:f    r41.7<0;1,0>:f    1.0:f              
        cmp (8|M0)    (eq)f1.1   null<1>:d     r64.0<1;1,0>:d    0:w              
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r3.6<0;1,0>:ud    r6.1<0;1,0>:ud   {F@1}
(f1.0)  mov (8|M0)               r65.0<1>:f    0x2F800000:f                              
        and (8|M0)    (eq)f1.0   null<1>:d     r63.0<1;1,0>:d    8388607:d               {F@1}
(f1.1)  sel (8|M0)               r41.6<1>:uw   r42.2<0;1,0>:uw   0x0:uw             
        mul (8|M0)               r66.0<1>:f    r63.0<1;1,0>:f    r65.0<1;1,0>:f   {Compacted}
(f1.0)  sel (8|M0)               r45.2<1>:uw   r42.2<0;1,0>:uw   0x0:uw             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r66.0<1>:f    r66.0<1;1,0>:f                   {$12}
        or (8|M0)     (ne)f1.1   null<1>:uw    r41.6<1;1,0>:uw   r45.2<1;1,0>:uw  {I@1}
        mul (8|M0)               acc0.0<1>:f   r66.0<1;1,0>:f    r38.0<1;1,0>:f   {Compacted,$12.dst}
(W)     not (1|M0)               f1.0<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
        mul (8|M0)               r66.0<1>:f    acc0.0<1;1,0>:f   r65.0<1;1,0>:f   {Compacted}
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:f     r38.0<1;1,0>:f    r63.0<1;1,0>:f   {I@1}
(f1.0)  mov (8|M0)               r66.0<1>:f    1.0:f                              
        sync.nop                             null                             {Compacted,$6.dst}
        add (8|M0)               acc0.0<1>:f   r36.0<1;1,0>:f    r66.0<1;1,0>:f   {Compacted,F@1}
        add (8|M0)               r66.0<1>:f    r37.0<1;1,0>:f    acc0.0<1;1,0>:f  {$7.dst}
        send.ugm (8|M0)          null     r33     r66:1   0x0            0x04000584           {A@1,$4} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.1) goto (8|M0)                          L2408                  L2408                
L2352:
        mov (8|M0)               r21.0<1>:f    r69.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r20.0<1>:d    r68.0<1;1,0>:d                  
        mov (8|M0)               r19.0<1>:d    r67.0<1;1,0>:d                  
(W)     jmpi                                 L824                                
L2408:
        join (8|M0)                          L2424                                
L2424:
(W)     mov (8|M0)               r255.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
(W)     send.gtwy (1|M0)         null     r255    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L2448:
(W)     mov (16|M0)              null<1>:ud    0xEC3A31F1:ud                             
(W)     mov (16|M0)              null<1>:ud    0x73A9CDC3:ud                             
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
