// Variant simd16: shipped ple_conv_batch.cl with intel_reqd_sub_group_size(16) (logical subgroup 16, the same work-group of 128), compiled by ocloc with the engine flags, not hand-edited.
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
(W)     mov (8|M0)               r25.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     shl (1|M0)               r2.0<1>:d     r25.1<0;1,0>:d    7:w               {Compacted,A@1}
        add3 (16|M0)             r30.0<1>:d    r2.0<0;0>:d       r1.0<1;0>:uw      r4.0<0>:d        {I@1}
        sync.nop                             null                             {Compacted,$2.dst}
        cmp (16|M0)   (lt)f0.0   null<1>:d     r30.0<1;1,0>:ud   r5.6<0;1,0>:ud   {I@1}
(~f0.0) goto (16|M0)                         L2888                  L2888                
L368:
        mul (8|M0)               acc0.0<1>:ud  r30.0<1;1,0>:ud   r5.14<0;1,0>:uw 
        mach (8|M0)              r2.0<1>:ud    r30.0<1;1,0>:ud   r5.7<0;1,0>:ud   {AccWrEn,Compacted}
(W)     add (1|M0)               r32.0<1>:d    r5.7<0;1,0>:d     -1:w               {Compacted}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mul (8|M8)               acc0.0<1>:ud  r31.0<1;1,0>:ud   r5.14<0;1,0>:uw 
        mach (8|M8)              r3.0<1>:ud    r31.0<1;1,0>:ud   r5.7<0;1,0>:ud   {AccWrEn,$1.dst}
(W)     shl (1|M0)               r4.3<1>:d     r32.0<0;1,0>:d    2:w               {Compacted,I@4}
        mov (8|M8)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        shl (16|M0)              r14.0<1>:d    r2.0<1;1,0>:d     2:w               {Compacted,I@3}
        shl (16|M0)              r10.0<1>:d    r8.0<1;1,0>:d     2:w               {Compacted,I@2}
        shr (16|M0)              r12.0<1>:ud   r8.0<1;1,0>:ud    30:w              
        addc (8|M0)              r34.0<1>:ud   r10.0<1;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        or (16|M0)               r14.0<1>:d    r14.0<1;1,0>:d    r12.0<1;1,0>:d   {Compacted,I@2}
        add3 (8|M0)              r36.0<1>:ud   acc0.0<1;0>:ud    r14.0<1;0>:ud     r5.1<0>:ud       {I@1}
        addc (8|M8)              r35.0<1>:ud   r11.0<1;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn}
(W)     shr (1|M0)               r16.0<1>:ud   r32.0<0;1,0>:ud   30:w              
        add3 (8|M8)              r37.0<1>:ud   acc0.0<1;0>:ud    r15.0<1;0>:ud     r5.1<0>:ud      
        addc (8|M0)              r38.0<1>:ud   r34.0<1;1,0>:ud   r4.3<0;1,0>:ud   {AccWrEn,Compacted}
        shl (16|M0)              r42.0<1>:d    r30.0<1;1,0>:d    2:w               {Compacted}
        add3 (8|M0)              r40.0<1>:ud   acc0.0<1;0>:ud    r36.0<1;0>:ud     r16.0<0>:ud      {I@4}
        addc (8|M8)              r39.0<1>:ud   r35.0<1;1,0>:ud   r4.3<0;1,0>:ud   {AccWrEn}
        shr (16|M0)              r48.0<1>:ud   r30.0<1;1,0>:ud   30:w              
        add3 (8|M8)              r41.0<1>:ud   acc0.0<1;0>:ud    r37.0<1;0>:ud     r16.0<0>:ud      {I@6}
        addc (8|M0)              r44.0<1>:ud   r42.0<1;1,0>:ud   r4.4<0;1,0>:ud   {AccWrEn,Compacted,I@5}
(W)     cmp (16|M0)   (eq)f1.1   null<1>:d     r6.1<0;1,0>:d     0:w              
        add3 (8|M0)              r46.0<1>:ud   acc0.0<1;0>:ud    r48.0<1;0>:ud     r4.5<0>:ud       {I@4}
        addc (8|M8)              r45.0<1>:ud   r43.0<1;1,0>:ud   r4.4<0;1,0>:ud   {AccWrEn}
        add3 (8|M8)              r47.0<1>:ud   acc0.0<1;0>:ud    r49.0<1;0>:ud     r4.5<0>:ud      
        addc (8|M0)              r50.0<1>:ud   r42.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn,Compacted}
        add3 (8|M0)              r52.0<1>:ud   acc0.0<1;0>:ud    r48.0<1;0>:ud     r4.7<0>:ud      
        addc (8|M8)              r51.0<1>:ud   r43.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn}
        add3 (8|M8)              r53.0<1>:ud   acc0.0<1;0>:ud    r49.0<1;0>:ud     r4.7<0>:ud      
        addc (8|M0)              r54.0<1>:ud   r42.0<1;1,0>:ud   r5.4<0;1,0>:ud   {AccWrEn,Compacted}
        add3 (8|M0)              r56.0<1>:ud   acc0.0<1;0>:ud    r48.0<1;0>:ud     r5.5<0>:ud      
        addc (8|M8)              r55.0<1>:ud   r43.0<1;1,0>:ud   r5.4<0;1,0>:ud   {AccWrEn}
        add3 (8|M8)              r57.0<1>:ud   acc0.0<1;0>:ud    r49.0<1;0>:ud     r5.5<0>:ud      
(f1.1)  goto (16|M0)                         L2888                  L2888                
L848:
        mov (8|M0)               r7.0<2>:d     r38.0<1;1,0>:d                  
        mov (8|M8)               r9.0<2>:d     r39.0<1;1,0>:d                  
        mov (8|M0)               r7.1<2>:d     r40.0<1;1,0>:d                  
        mov (8|M8)               r9.1<2>:d     r41.0<1;1,0>:d                  
(W)     mul (1|M0)               acc0.0<1>:d   r32.0<0;1,0>:d    r6.0<0;1,0>:uw   {Compacted}
        send.ugm (16|M0)         r58      r7      null:0  0x0            0x08200580           {A@2,$3} // wr:4+0, rd:2; load.ugm.d32.a64
(W)     cmp (16|M0)   (gt)f0.0   null<1>:d     r5.7<0;1,0>:ud    0x1:uw             
(W)     shl (1|M0)               r32.1<1>:d    r5.6<0;1,0>:d     2:w              
(W)     shr (1|M0)               r32.2<1>:ud   r5.6<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r32.3<1>:f    0xB5BFBE8E:f                              
(W)     mov (1|M0)               r62.0<1>:f    0xBF317200:f                              
(W)     mov (1|M0)               r32.4<1>:d    0:w                              
(W)     mach (1|M0)              r33.0<1>:d    r32.0<0;1,0>:d    r6.0<0;1,0>:d    {Compacted}
L1040:
        mov (8|M0)               r7.0<2>:d     r44.0<1;1,0>:d                   {$3.src}
        mov (8|M8)               r9.0<2>:d     r45.0<1;1,0>:d                  
        mov (8|M0)               r11.0<2>:d    r50.0<1;1,0>:d                  
        mov (8|M8)               r13.0<2>:d    r51.0<1;1,0>:d                  
        mov (8|M0)               r63.0<2>:d    r54.0<1;1,0>:d                   {$4.src}
        mov (8|M8)               r65.0<2>:d    r55.0<1;1,0>:d                  
        mov (8|M0)               r7.1<2>:d     r46.0<1;1,0>:d                  
        mov (8|M8)               r9.1<2>:d     r47.0<1;1,0>:d                  
        mov (8|M0)               r11.1<2>:d    r52.0<1;1,0>:d                  
        mov (8|M8)               r13.1<2>:d    r53.0<1;1,0>:d                  
        mov (8|M0)               r63.1<2>:d    r56.0<1;1,0>:d                  
        mov (8|M8)               r65.1<2>:d    r57.0<1;1,0>:d                  
        send.ugm (16|M0)         r2       r7      null:0  0x0            0x08200580           {A@5,$5} // wr:4+0, rd:2; load.ugm.d32.a64
        send.ugm (16|M0)         r60      r11     null:0  0x0            0x08200580           {A@3,$6} // wr:4+0, rd:2; load.ugm.d32.a64
        send.ugm (16|M0)         r68      r63     null:0  0x0            0x08200580           {A@1,$7} // wr:4+0, rd:2; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$5.dst}
        mul (16|M0)              r70.0<1>:f    r58.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted,$3.dst}
(~f0.0) goto (16|M0)                         L2144                  L2144                
L1312:
(W)     mov (1|M0)               r32.5<1>:d    1:w                              
(W)     mov (1|M0)               r32.6<1>:d    0:w                              
(W)     mov (1|M0)               r32.7<1>:d    r32.4<0;1,0>:d                  
L1360:
(W)     cmp (16|M0)   (lt)f1.0   null<1>:d     r32.7<0;1,0>:ud   r33.0<0;1,0>:ud  {I@1}
(f1.0)  goto (16|M0)                         L1560                  L1560                
L1392:
(W)     add (1|M0)               r2.0<1>:d     r32.7<0;1,0>:d    -r33.0<0;1,0>:d  {Compacted,F@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.0<0;1,0>:ud    r5.12<0;1,0>:uw  {I@1}
(W)     mach (1|M0)              r8.0<1>:ud    r2.0<0;1,0>:ud    r5.6<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r3.2<1>:d     r8.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r3.0<1>:d     r7.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r3.1<1>:ud    r7.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r9.0<1>:ud    r4.4<0;1,0>:ud    r3.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r4.3<1>:d     r3.2<0;1,0>:d     r3.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r62.2<2>:d    r9.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r62.3<2>:ud   r10.0<0;0>:ud     r4.5<0;0>:ud      r4.3<0>:ud       {I@2}
        goto (16|M0)                         L1560                  L1720                
L1560:
        join (16|M0)                         L1720                                
L1576:
(W)     mul (1|M0)               acc0.0<1>:ud  r32.7<0;1,0>:ud   r5.12<0;1,0>:uw 
(W)     mach (1|M0)              r3.0<1>:ud    r32.7<0;1,0>:ud   r5.6<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r6.3<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r4.3<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r6.2<1>:ud    r2.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r5.2<0;1,0>:ud    r4.3<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r8.0<1>:d     r6.3<0;1,0>:d     r6.2<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r62.2<2>:d    r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r62.3<2>:ud   r9.0<0;0>:ud      r5.3<0;0>:ud      r8.0<0>:ud       {I@2}
L1720:
        join (16|M0)                         L2144                                
L1736:
        addc (8|M0)              r2.0<1>:ud    r42.0<1;1,0>:ud   r62.2<0;1,0>:ud  {AccWrEn,Compacted,I@3}
(W)     shl (1|M0)               r4.3<1>:d     r32.6<0;1,0>:d    2:w              
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r3.0<1>:ud    r43.0<1;1,0>:ud   r62.2<0;1,0>:ud  {AccWrEn}
(W)     shr (1|M0)               r9.0<1>:ud    r32.6<0;1,0>:ud   30:w              
        mov (8|M8)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$6.src}
        addc (8|M0)              r12.0<1>:ud   r34.0<1;1,0>:ud   r4.3<0;1,0>:ud   {AccWrEn,Compacted,I@5}
        add3 (8|M0)              r17.1<2>:ud   r8.0<1;0>:ud      r48.0<1;0>:ud     r62.3<0>:ud      {I@5}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r13.0<1>:ud   r35.0<1;1,0>:ud   r4.3<0;1,0>:ud   {AccWrEn}
        add3 (8|M8)              r19.1<2>:ud   r10.0<1;0>:ud     r49.0<1;0>:ud     r62.3<0>:ud      {I@5}
        mov (8|M8)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r17.0<2>:d    r2.0<1;1,0>:d                   
        add3 (8|M0)              r21.1<2>:ud   r14.0<1;0>:ud     r36.0<1;0>:ud     r9.0<0>:ud       {I@5}
        mov (8|M8)               r19.0<2>:d    r3.0<1;1,0>:d                   
        add3 (8|M8)              r23.1<2>:ud   r16.0<1;0>:ud     r37.0<1;0>:ud     r9.0<0>:ud       {I@4}
        mov (8|M0)               r21.0<2>:d    r12.0<1;1,0>:d                  
        mov (8|M8)               r23.0<2>:d    r13.0<1;1,0>:d                  
        send.ugm (16|M0)         r26      r17     null:0  0x0            0x08200580           {A@4,$8} // wr:4+0, rd:2; load.ugm.d32.a64
        send.ugm (16|M0)         r28      r21     null:0  0x0            0x08200580           {A@1,$9} // wr:4+0, rd:2; load.ugm.d32.a64
(W)     add (1|M0)               r33.1<1>:d    r32.5<0;1,0>:d    1:w              
(W)     cmp (16|M0)   (lt)f0.1   null<1>:d     r33.1<0;1,0>:ud   r5.7<0;1,0>:ud   {I@1}
        sync.nop                             null                             {Compacted,$9.dst}
        mad (16|M0)              r70.0<1>:f    r70.0<1;0>:f      r26.0<1;0>:f      r28.0<1>:f       {Compacted,$8.dst}
(~f0.1) goto (16|M0)                         L2144                  L2144                
L2080:
(W)     add (1|M0)               r32.7<1>:d    r32.7<0;1,0>:d    r6.0<0;1,0>:d   
(W)     mov (1|M0)               r32.6<1>:d    r32.5<0;1,0>:d                  
(W)     mov (1|M0)               r32.5<1>:d    r33.1<0;1,0>:d                  
(W)     jmpi                                 L1360                                
L2144:
        join (16|M0)                         L2888                                
L2160:
        mul (16|M0)              acc0.0<1>:f   r70.0<1;1,0>:f    -1.442695e+00:f               {F@1}
        rndz (16|M0)             r8.0<1>:f     acc0.0<1;1,0>:f                  {Compacted}
        mad (16|M0)              acc0.0<1>:f   -r70.0<1;0>:f     r8.0<1;0>:f       r62.0<0>:f       {Compacted,F@1}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r8.0<1;0>:f       r32.3<0>:f       {Compacted}
        mul (16|M0)              r10.0<1>:f    acc0.0<1;1,0>:f   1.442695e+00:f               {$6.src}
        math.exp (16|M0)         r14.0<1>:f    r8.0<1;1,0>:f                    {$10}
        cmp (16|M0)   (gt)f0.1   null<1>:f     r70.0<1;1,0>:f    105.0:f               {A@6}
        math.exp (16|M0)         r16.0<1>:f    r10.0<1;1,0>:f                   {@2,$11}
        cmp (16|M0)   (lt)f1.1   null<1>:f     r70.0<1;1,0>:f    -105.0:f              
        sync.nop                             null                             {Compacted,$11.dst}
        mul (16|M0)              acc0.0<1>:f   r14.0<1;1,0>:f    r16.0<1;1,0>:f   {Compacted,$10.dst}
        add (16|M0)              r14.0<1>:f    acc0.0<1;1,0>:f   1.0:f               {Compacted}
(f0.1)  mov (16|M0)              r14.0<1>:f    1.0:f                               {Compacted}
(~f1.1) sel (16|M0)              r18.0<1>:f    r14.0<1;1,0>:f    inf:f               {F@1}
        and (16|M0)   (eq)f0.1   r2.0<1>:d     r18.0<1;1,0>:d    2139095040:d               {F@1}
(W)     mov (1|M0)               r4.3<1>:f     0x4F800000:f                               {Compacted}
(W)     mov (1|M0)               r6.4<1>:hf    0x1:hf                             
        cmp (16|M0)   (ge)f1.0   null<1>:d     r2.0<1;1,0>:ud    0x64000000:ud              {I@1}
(f0.1)  sel (16|M0)              r12.0<1>:f    r4.3<0;1,0>:f     1.0:f               {Compacted,F@2}
        cmp (16|M0)   (eq)f1.1   null<1>:d     r2.0<1;1,0>:d     0:w              
(f1.0)  mov (16|M0)              r12.0<1>:f    0x2F800000:f                               {Compacted}
        and (16|M0)   (eq)f1.0   null<1>:d     r18.0<1;1,0>:d    8388607:d               {F@1}
(f1.1)  sel (16|M0)              acc0.0<1>:uw  r6.4<0;1,0>:uw    0x0:uw             
(f1.0)  sel (16|M0)              acc2.0<1>:uw  r6.4<0;1,0>:uw    0x0:uw             
        or (16|M0)    (ne)f1.1   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
        mul (16|M0)              r8.0<1>:f     r18.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted}
        math.inv (16|M0)         r8.0<1>:f     r8.0<1;1,0>:f                    {@1,$12}
(W)     not (1|M0)               f1.0<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
        addc (8|M0)              r72.0<1>:ud   r44.0<1;1,0>:ud   r32.1<0;1,0>:ud  {AccWrEn,Compacted}
        sync.nop                             null                             {Compacted,$12.dst}
        mul (16|M0)              acc2.0<1>:f   r8.0<1;1,0>:f     r70.0<1;1,0>:f   {Compacted,A@3}
        add3 (8|M0)              r46.0<1>:ud   acc0.0<1;0>:ud    r46.0<1;0>:ud     r32.2<0>:ud     
(f1.0)  cmp (16|M0)   (eq)f1.0   null<1>:f     r70.0<1;1,0>:f    r18.0<1;1,0>:f   {I@3}
        addc (8|M8)              r73.0<1>:ud   r45.0<1;1,0>:ud   r32.1<0;1,0>:ud  {AccWrEn}
        mul (16|M0)              acc2.0<1>:f   acc2.0<1;1,0>:f   r12.0<1;1,0>:f   {Compacted}
        add3 (8|M8)              r47.0<1>:ud   acc0.0<1;0>:ud    r47.0<1;0>:ud     r32.2<0>:ud     
        addc (8|M0)              r74.0<1>:ud   r50.0<1;1,0>:ud   r32.1<0;1,0>:ud  {AccWrEn,Compacted}
(W)     add (1|M0)               r32.4<1>:d    r32.4<0;1,0>:d    1:w              
(~f1.0) sel (16|M0)              acc2.0<1>:f   acc2.0<1;1,0>:f   1.0:f              
        add3 (8|M0)              r52.0<1>:ud   acc0.0<1;0>:ud    r52.0<1;0>:ud     r32.2<0>:ud     
        addc (8|M8)              r75.0<1>:ud   r51.0<1;1,0>:ud   r32.1<0;1,0>:ud  {AccWrEn}
(W)     cmp (16|M0)   (lt)f0.1   null<1>:d     r32.4<0;1,0>:ud   r6.1<0;1,0>:ud   {I@3}
        add (16|M0)              acc2.0<1>:f   r60.0<1;1,0>:f    acc2.0<1;1,0>:f  {$6.dst}
        add3 (8|M8)              r53.0<1>:ud   acc0.0<1;0>:ud    r53.0<1;0>:ud     r32.2<0>:ud     
        addc (8|M0)              r76.0<1>:ud   r54.0<1;1,0>:ud   r32.1<0;1,0>:ud  {AccWrEn,Compacted}
        add (16|M0)              r16.0<1>:f    r68.0<1;1,0>:f    acc2.0<1;1,0>:f  {$7.dst}
        add3 (8|M0)              r56.0<1>:ud   acc0.0<1;0>:ud    r56.0<1;0>:ud     r32.2<0>:ud     
        addc (8|M8)              r77.0<1>:ud   r55.0<1;1,0>:ud   r32.1<0;1,0>:ud  {AccWrEn}
        sync.nop                             null                             {Compacted,F@1}
        send.ugm (16|M0)         null     r63     r16:2   0x0            0x08000584           {$4} // wr:4+2, rd:0; store.ugm.d32.a64
        add3 (8|M8)              r57.0<1>:ud   acc0.0<1;0>:ud    r57.0<1;0>:ud     r32.2<0>:ud     
(~f0.1) goto (16|M0)                         L2888                  L2888                
L2840:
        mov (16|M0)              r54.0<1>:f    r76.0<1;1,0>:f                   {Compacted,A@3}
        mov (16|M0)              r50.0<1>:f    r74.0<1;1,0>:f                   {Compacted}
        mov (16|M0)              r44.0<1>:d    r72.0<1;1,0>:d                  
(W)     jmpi                                 L1040                                
L2888:
        join (16|M0)                         L2904                                
L2904:
(W)     mov (8|M0)               r127.0<1>:f   r25.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L2928:
(W)     mov (16|M0)              null<1>:ud    0x3FB29468:ud                             
(W)     mov (16|M0)              null<1>:ud    0x3B3F6EEE:ud                             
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
