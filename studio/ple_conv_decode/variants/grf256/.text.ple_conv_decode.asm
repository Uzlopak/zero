// Variant grf256: shipped ple_conv_decode.cl compiled with the engine flags and -cl-intel-256-GRF-per-thread (SIMD8 kept), not hand-edited.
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
        add (8|M0)               r10.0<1>:d    r3.0<0;1,0>:d     r1.0<1;1,0>:uw  
        sync.nop                             null                             {Compacted,$2.dst}
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r7.0<1;1,0>:ud    r5.6<0;1,0>:ud   {I@2}
(~f0.1) goto (8|M0)                          L2376                  L2376                
L384:
(W)     add (1|M0)               r3.1<1>:d     r5.7<0;1,0>:d     -1:w              
        shl (8|M0)               r9.0<1>:d     r7.0<1;1,0>:d     2:w               {Compacted}
        add3 (8|M0)              r16.0<1>:d    r10.0<1;0>:d      r4.0<0;0>:d       1:w               {I@5}
(W)     mov (1|M0)               r3.2<1>:d     r5.0<0;1,0>:d                   
        shr (8|M0)               r11.0<1>:ud   r7.0<1;1,0>:ud    30:w              
(W)     mul (1|M0)               acc0.0<1>:d   r3.1<0;1,0>:d     r6.0<0;1,0>:uw   {Compacted,I@5}
(W)     mov (1|M0)               r3.3<1>:d     r5.1<0;1,0>:d                   
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r5.7<0;1,0>:ud    0x1:uw             
(W)     mach (1|M0)              r8.0<1>:d     r3.1<0;1,0>:d     r6.0<0;1,0>:d    {Compacted}
        addc (8|M0)              r12.0<1>:ud   r9.0<1;1,0>:ud    r4.4<0;1,0>:ud   {AccWrEn,Compacted,I@7}
        mov (8|M0)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r16.0<1;1,0>:d    r5.14<0;1,0>:uw  {Compacted,I@7}
        mach (8|M0)              r16.0<1>:d    r16.0<1;1,0>:d    r5.7<0;1,0>:d    {Compacted}
        add3 (8|M0)              r13.1<2>:ud   r18.0<1;0>:ud     r11.0<1;0>:ud     r4.5<0>:ud       {I@3}
        mov (8|M0)               r13.0<2>:d    r12.0<1;1,0>:d                  
        add (8|M0)               r16.0<1>:d    r16.0<1;1,0>:d    -1:w               {Compacted,I@3}
        send.ugm (8|M0)          r15      r13     null:0  0x0            0x04100580           {A@2,$3} // wr:2+0, rd:1; load.ugm.d32.a64
        shl (8|M0)               r17.0<1>:d    r16.0<1;1,0>:d    2:w               {Compacted,I@1}
        shr (8|M0)               r16.0<1>:ud   r16.0<1;1,0>:ud   30:w              
        addc (8|M0)              r19.0<1>:ud   r17.0<1;1,0>:ud   r3.2<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r20.1<2>:ud   r22.0<1;0>:ud     r16.0<1;0>:ud     r3.3<0>:ud       {I@1}
        mov (8|M0)               r20.0<2>:d    r19.0<1;1,0>:d                  
        send.ugm (8|M0)          r23      r20     null:0  0x0            0x04100580           {A@1,$4} // wr:2+0, rd:1; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$4.dst}
        mul (8|M0)               r24.0<1>:f    r23.0<1;1,0>:f    r15.0<1;1,0>:f   {Compacted,$3.dst}
(~f1.0) goto (8|M0)                          L1136                  L1136                
L712:
(W)     mul (8|M0)               acc0.0<1>:d   r7.0<1;1,0>:d     r5.14<0;1,0>:uw  {Compacted}
(W)     mov (1|M0)               r3.4<1>:d     r5.2<0;1,0>:d                   
(W)     mov (1|M0)               r3.5<1>:d     r5.3<0;1,0>:d                   
        mach (8|M0)              r25.0<1>:d    r7.0<1;1,0>:d     r5.7<0;1,0>:d    {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r6.0<0;1,0>:d     r5.12<0;1,0>:uw  {Compacted}
(W)     mov (1|M0)               r3.6<1>:d     1:w                              
(W)     mov (1|M0)               r3.7<1>:d     0:w                              
(W)     mach (1|M0)              r26.0<1>:d    r6.0<0;1,0>:d     r5.6<0;1,0>:d    {Compacted}
L808:
        add (8|M0)               r28.0<1>:d    r25.0<1;1,0>:d    r3.7<0;1,0>:d    {Compacted,I@2}
(W)     add (1|M0)               r4.3<1>:d     r3.6<0;1,0>:d     1:w              
        shl (8|M0)               r27.0<1>:d    r28.0<1;1,0>:d    2:w               {Compacted,I@2}
        shr (8|M0)               r28.0<1>:ud   r28.0<1;1,0>:ud   30:w              
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r4.3<0;1,0>:ud    r5.7<0;1,0>:ud   {I@3}
        addc (8|M0)              r29.0<1>:ud   r27.0<1;1,0>:ud   r3.2<0;1,0>:ud   {AccWrEn,Compacted,I@3}
        mov (8|M0)               r34.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r3.7<0;1,0>:d     r26.0<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r33.0<1>:d    r3.7<0;1,0>:d     r26.0<0;1,0>:d   {Compacted}
        add3 (8|M0)              r30.1<2>:ud   r34.0<1;0>:ud     r28.0<1;0>:ud     r3.3<0>:ud       {I@3}
        mov (8|M0)               r30.0<2>:d    r29.0<1;1,0>:d                  
        add (8|M0)               r40.0<1>:d    r33.0<0;1,0>:d    r7.0<1;1,0>:d    {Compacted,I@3}
        send.ugm (8|M0)          r32      r30     null:0  0x0            0x04100580           {A@2,$5} // wr:2+0, rd:1; load.ugm.d32.a64
        shl (8|M0)               r35.0<1>:d    r40.0<1;1,0>:d    2:w               {Compacted,I@1}
        shr (8|M0)               r40.0<1>:ud   r40.0<1;1,0>:ud   30:w              
        addc (8|M0)              r36.0<1>:ud   r35.0<1;1,0>:ud   r3.4<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               r38.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r41.1<2>:ud   r38.0<1;0>:ud     r40.0<1;0>:ud     r3.5<0>:ud       {I@1}
        mov (8|M0)               r41.0<2>:d    r36.0<1;1,0>:d                  
        send.ugm (8|M0)          r39      r41     null:0  0x0            0x04100580           {A@1,$6} // wr:2+0, rd:1; load.ugm.d32.a64
        sync.allwr                           ($5,$6)                
        mad (8|M0)               r24.0<1>:f    r24.0<1;0>:f      r39.0<1;0>:f      r32.0<1>:f       {Compacted,F@1}
(~f1.0) goto (8|M0)                          L1136                  L1136                
L1088:
(W)     mov (1|M0)               r3.7<1>:d     r3.6<0;1,0>:d                   
(W)     mov (1|M0)               r3.6<1>:d     r4.3<0;1,0>:d                   
(W)     jmpi                                 L808                                
L1136:
        join (8|M0)                          L2376                                
L1152:
        addc (8|M0)              r37.0<1>:ud   r9.0<1;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,Compacted}
        mul (8|M0)               acc2.0<1>:f   r24.0<1;1,0>:f    -1.442695e+00:f               {F@1}
(W)     mov (1|M0)               r8.1<1>:f     0xBF317200:f                              
(W)     mov (1|M0)               r8.2<1>:f     0xB5BFBE8E:f                              
        cmp (8|M0)    (gt)f0.0   null<1>:f     r24.0<1;1,0>:f    105.0:f              
        mov (8|M0)               r50.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r46.0<1>:ud   r9.0<1;1,0>:ud    r5.4<0;1,0>:ud   {AccWrEn,Compacted}
        rndz (8|M0)              r54.0<1>:f    acc2.0<1;1,0>:f                  {Compacted}
        cmp (8|M0)    (lt)f1.1   null<1>:f     r24.0<1;1,0>:f    -105.0:f              
(W)     mov (1|M0)               r8.14<1>:hf   0x1:hf                             
        add3 (8|M0)              r43.1<2>:ud   r50.0<1;0>:ud     r11.0<1;0>:ud     r4.7<0>:ud       {I@2}
        mov (8|M0)               r51.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r43.0<2>:d    r37.0<1;1,0>:d                  
        mad (8|M0)               acc0.0<1>:f   -r24.0<1;0>:f     r54.0<1;0>:f      r8.1<0>:f        {Compacted,A@2}
        math.exp (8|M0)          r55.0<1>:f    r54.0<1;1,0>:f                   {$7}
        add3 (8|M0)              r47.1<2>:ud   r51.0<1;0>:ud     r11.0<1;0>:ud     r5.5<0>:ud      
        send.ugm (8|M0)          r45      r43     null:0  0x0            0x04100580           {A@2,$8} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r47.0<2>:d    r46.0<1;1,0>:d                  
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r54.0<1;0>:f      r8.2<0>:f        {Compacted}
(W)     mov (1|M0)               r6.7<1>:f     0x4F800000:f                               {Compacted}
        send.ugm (8|M0)          r49      r47     null:0  0x0            0x04100580           {A@1,$9} // wr:2+0, rd:1; load.ugm.d32.a64
        mul (8|M0)               r53.0<1>:f    acc0.0<1;1,0>:f   1.442695e+00:f              
        math.exp (8|M0)          r57.0<1>:f    r53.0<1;1,0>:f                   {@1,$10}
        sync.nop                             null                             {Compacted,$10.dst}
        mul (8|M0)               acc0.0<1>:f   r55.0<1;1,0>:f    r57.0<1;1,0>:f   {Compacted,$7.dst}
        add (8|M0)               r55.0<1>:f    acc0.0<1;1,0>:f   1.0:f               {Compacted}
(f0.0)  mov (8|M0)               r55.0<1>:f    1.0:f                              
(~f1.1) sel (8|M0)               r58.0<1>:f    r55.0<1;1,0>:f    inf:f               {F@1}
        and (8|M0)    (eq)f1.1   r59.0<1>:d    r58.0<1;1,0>:d    2139095040:d               {F@1}
        and (8|M0)    (eq)f0.1   null<1>:d     r58.0<1;1,0>:d    8388607:d              
        cmp (8|M0)    (eq)f0.0   null<1>:d     r59.0<1;1,0>:d    0:w               {Compacted,I@2}
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r59.0<1;1,0>:ud   0x64000000:ud             
(f0.1)  sel (8|M0)               r26.2<1>:uw   r8.14<0;1,0>:uw   0x0:uw             
(f1.1)  sel (8|M0)               r60.0<1>:f    r6.7<0;1,0>:f     1.0:f              
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r8.0<0;1,0>:ud    0x1:uw             
(f0.0)  sel (8|M0)               r8.6<1>:uw    r8.14<0;1,0>:uw   0x0:uw             
(f1.0)  mov (8|M0)               r60.0<1>:f    0x2F800000:f                              
        or (8|M0)     (ne)f0.0   null<1>:uw    r8.6<1;1,0>:uw    r26.2<1;1,0>:uw  {I@1}
        mul (8|M0)               r61.0<1>:f    r58.0<1;1,0>:f    r60.0<1;1,0>:f   {Compacted,F@1}
        math.inv (8|M0)          r61.0<1>:f    r61.0<1;1,0>:f                   {@1,$11}
(W)     not (1|M0)               f1.1<1>:uw    f0.0<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc0.0<1>:f   r61.0<1;1,0>:f    r24.0<1;1,0>:f   {Compacted,$11.dst}
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     r24.0<1;1,0>:f    r58.0<1;1,0>:f   {I@1}
        mul (8|M0)               r61.0<1>:f    acc0.0<1;1,0>:f   r60.0<1;1,0>:f   {Compacted}
(f1.1)  mov (8|M0)               r61.0<1>:f    1.0:f                              
        sync.nop                             null                             {Compacted,$8.dst}
        add (8|M0)               acc0.0<1>:f   r45.0<1;1,0>:f    r61.0<1;1,0>:f   {Compacted,F@1}
        add (8|M0)               r61.0<1>:f    r49.0<1;1,0>:f    acc0.0<1;1,0>:f  {$9.dst}
        send.ugm (8|M0)          null     r47     r61:1   0x0            0x04000584           {A@1,$12} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.1) goto (8|M0)                          L2240                  L2240                
L1808:
(W)     mov (1|M0)               r6.1<1>:d     r5.2<0;1,0>:d                   
(W)     mov (1|M0)               r6.2<1>:d     r5.3<0;1,0>:d                   
(W)     mov (1|M0)               r6.3<1>:d     1:w                              
(W)     mov (1|M0)               r6.4<1>:d     0:w                              
L1872:
(W)     mul (1|M0)               acc0.0<1>:d   r6.3<0;1,0>:d     r5.12<0;1,0>:uw  {I@2}
(W)     add (1|M0)               r6.5<1>:d     r6.3<0;1,0>:d     1:w              
(W)     mach (1|M0)              r62.0<1>:d    r6.3<0;1,0>:d     r5.6<0;1,0>:d   
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r6.5<0;1,0>:ud    r8.0<0;1,0>:ud   {I@2}
        add (8|M0)               r64.0<1>:d    r62.0<0;1,0>:d    r7.0<1;1,0>:d    {Compacted,I@2}
        shl (8|M0)               r63.0<1>:d    r64.0<1;1,0>:d    2:w               {Compacted,I@1}
        shr (8|M0)               r64.0<1>:ud   r64.0<1;1,0>:ud   30:w              
        addc (8|M0)              r65.0<1>:ud   r63.0<1;1,0>:ud   r6.1<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               r70.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r6.4<0;1,0>:d     r5.12<0;1,0>:uw 
(W)     mach (1|M0)              r69.0<1>:d    r6.4<0;1,0>:d     r5.6<0;1,0>:d   
        add3 (8|M0)              r66.1<2>:ud   r70.0<1;0>:ud     r64.0<1;0>:ud     r6.2<0>:ud       {I@3}
        mov (8|M0)               r66.0<2>:d    r65.0<1;1,0>:d                  
        add (8|M0)               r72.0<1>:d    r69.0<0;1,0>:d    r7.0<1;1,0>:d    {Compacted,I@3}
        send.ugm (8|M0)          r68      r66     null:0  0x0            0x04100580           {A@2,$14} // wr:2+0, rd:1; load.ugm.d32.a64
        shl (8|M0)               r71.0<1>:d    r72.0<1;1,0>:d    2:w               {Compacted,I@1}
        shr (8|M0)               r72.0<1>:ud   r72.0<1;1,0>:ud   30:w              
        addc (8|M0)              r73.0<1>:ud   r71.0<1;1,0>:ud   r6.1<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               r78.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$13.src}
        add3 (8|M0)              r74.1<2>:ud   r78.0<1;0>:ud     r72.0<1;0>:ud     r6.2<0>:ud       {I@1}
        mov (8|M0)               r74.0<2>:d    r73.0<1;1,0>:d                  
        sync.nop                             null                             {Compacted,$14.dst}
        send.ugm (8|M0)          null     r74     r68:1   0x0            0x04000584           {A@1,$13} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.0) goto (8|M0)                          L2240                  L2240                
L2192:
(W)     mov (1|M0)               r6.4<1>:d     r6.3<0;1,0>:d                   
(W)     mov (1|M0)               r6.3<1>:d     r6.5<0;1,0>:d                   
(W)     jmpi                                 L1872                                
L2240:
        join (8|M0)                          L2376                                
L2256:
(W)     add (1|M0)               r6.6<1>:d     r8.0<0;1,0>:d     -1:w               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r6.6<0;1,0>:d     r5.12<0;1,0>:uw  {Compacted,I@1}
(W)     mach (1|M0)              r76.0<1>:d    r6.6<0;1,0>:d     r5.6<0;1,0>:d    {Compacted}
        add (8|M0)               r77.0<1>:d    r76.0<0;1,0>:d    r7.0<1;1,0>:d    {Compacted,I@1}
        shl (8|M0)               r79.0<1>:d    r77.0<1;1,0>:d    2:w               {Compacted,I@1}
        shr (8|M0)               r77.0<1>:ud   r77.0<1;1,0>:ud   30:w              
        addc (8|M0)              r80.0<1>:ud   r79.0<1;1,0>:ud   r5.2<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               r82.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r83.1<2>:ud   r82.0<1;0>:ud     r77.0<1;0>:ud     r5.3<0>:ud       {I@1}
        mov (8|M0)               r83.0<2>:d    r80.0<1;1,0>:d                  
        send.ugm (8|M0)          null     r83     r15:1   0x0            0x04000584           {A@1,$15} // wr:2+1, rd:0; store.ugm.d32.a64
L2376:
        join (8|M0)                          L2392                                
L2392:
(W)     mov (8|M0)               r255.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
(W)     send.gtwy (1|M0)         null     r255    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L2416:
(W)     mov (16|M0)              null<1>:ud    0x18E379DA:ud                             
(W)     mov (16|M0)              null<1>:ud    0xEB83838:ud                             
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
