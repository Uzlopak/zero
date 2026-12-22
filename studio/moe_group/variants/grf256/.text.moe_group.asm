// grf256: the shipped kernel compiled with -cl-intel-256-GRF-per-thread (SIMD8, 256 GRF); compiler output, not hand-edited.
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
        sync.nop                             null                             {Compacted,$2.dst}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r5.3<0;1,0>:d     0:w               {A@1}
(~f1.1) goto (8|M0)                          L368                  L368                
L336:
(W)     mov (1|M0)               r3.0<1>:d     8:w                               {$1.dst}
        goto (8|M0)                          L368                  L824                
L368:
        join (8|M0)                          L824                                
L384:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r5.6<1>:f     r5.3<0;1,0>:ud                   {A@1}
(W)     mov (1|M0)               r19.5<1>:f    0xB4C00000:f                               {Compacted}
(W)     mov (1|M0)               r3.2<1>:f     0x800:uw                              {$1.dst}
(W)     math.inv (1|M0)          r5.7<1>:f     r5.6<0;1,0>:f                    {@3,$3}
(W)     mov (1|M0)               r3.1<1>:ud    r5.6<0;1,0>:f                    {$3.dst}
(W)     mov (1|M0)               r3.5<1>:ud    r3.2<0;1,0>:f                    {F@1}
(W)     mad (1|M0)               r3.3<1>:f     r5.7<0;0>:f       r19.5<0;0>:f      r5.7<0>:f       
(W)     add (1|M0)               r23.4<1>:d    r5.3<0;1,0>:d     -r3.1<0;1,0>:d   {I@2}
(W)     add (1|M0)               r23.5<1>:d    -r3.5<0;1,0>:d    2048:w               {I@2}
(W)     mul (1|M0)               r3.4<1>:f     r3.2<0;1,0>:f     r3.3<0;1,0>:f    {F@1}
(W)     mov (1|M0)               r92.4<1>:f    r23.4<0;1,0>:ud                  {I@2}
(W)     mov (1|M0)               r92.5<1>:f    r23.5<0;1,0>:ud                  {I@1}
(W)     mov (1|M0)               r3.6<1>:ud    r3.4<0;1,0>:f                    {F@3}
(W)     mov (1|M0)               r3.7<1>:f     r3.6<0;1,0>:ud                   {I@1}
(W)     mad (1|M0)               r6.0<1>:f     r3.2<0;0>:f       r3.7<0;0>:f       -r5.6<0>:f       {F@1}
(W)     mad (1|M0)               r6.1<1>:f     r92.5<0;0>:f      r3.7<0;0>:f       -r92.4<0>:f     
(W)     add (1|M0)               r6.2<1>:f     r6.0<0;1,0>:f     r6.1<0;1,0>:f    {F@1}
(W)     mul (1|M0)               r6.3<1>:f     r3.3<0;1,0>:f     r6.2<0;1,0>:f    {F@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r6.4<1>:ud    r6.3<0;1,0>:f                    {A@1}
(W)     add (1|M0)               r6.5<1>:d     r6.4<0;1,0>:d     r3.6<0;1,0>:d    {I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r6.5<0;1,0>:d     r5.6<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r7.0<1>:d     r6.5<0;1,0>:d     r5.3<0;1,0>:d   
(W)     add (1|M0)               r6.6<1>:d     -r7.0<0;1,0>:d    2048:w               {I@1}
(W)     cmp (1|M0)    (ge)f1.0   r8.0<1>:ud    r6.6<0;1,0>:ud    r5.3<0;1,0>:ud   {I@1}
(W)     add3 (1|M0)              r6.7<1>:d     r6.4<0;0>:d       r3.6<0;0>:d       -r8.0<0>:d       {I@1}
(W)     sel (1|M0)    (lt)f0.0   r3.0<1>:ud    r6.7<0;1,0>:ud    0x8:uw              {I@1}
L824:
        join (8|M0)                          L840                                
L840:
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r5.1<0;1,0>:ud    0x1:uw             
(f1.1)  goto (8|M0)                          L904                  L904                
L872:
(W)     mov (1|M0)               r7.1<1>:d     0:w                              
        goto (8|M0)                          L904                  L1352                
L904:
        join (8|M0)                          L1352                                
L920:
(W)     mov (1|M0)               f1.0<1>:uw    0x0:uw                             
(f1.0)  goto (8|M0)                          L1352                  L1352                
L952:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r8.1<1>:f     r5.1<0;1,0>:ud                   {Compacted,A@1}
(W)     mov (1|M0)               r19.6<1>:f    0xB4C00000:f                               {Compacted}
(W)     mov (1|M0)               r7.3<1>:f     0xFFFFFFFF:ud                             
(W)     math.inv (1|M0)          r8.2<1>:f     r8.1<0;1,0>:f                    {@3,$4}
(W)     mov (1|M0)               r7.2<1>:ud    r8.1<0;1,0>:f                    {$4.dst}
(W)     mov (1|M0)               r7.6<1>:ud    r7.3<0;1,0>:f                    {F@1}
(W)     mad (1|M0)               r7.4<1>:f     r8.2<0;0>:f       r19.6<0;0>:f      r8.2<0>:f       
(W)     add (1|M0)               r30.4<1>:d    r5.1<0;1,0>:d     -r7.2<0;1,0>:d   {I@2}
(W)     not (1|M0)               r30.5<1>:d    r7.6<0;1,0>:d                    {I@2}
(W)     mul (1|M0)               r7.5<1>:f     r7.3<0;1,0>:f     r7.4<0;1,0>:f    {F@1}
(W)     mov (1|M0)               r105.0<1>:f   r30.4<0;1,0>:ud                  {Compacted,I@2}
(W)     mov (1|M0)               r105.1<1>:f   r30.5<0;1,0>:ud                  {I@1}
(W)     mov (1|M0)               r7.7<1>:ud    r7.5<0;1,0>:f                    {F@3}
(W)     mov (1|M0)               r10.0<1>:f    r7.7<0;1,0>:ud                   {Compacted,I@1}
(W)     mad (1|M0)               r8.3<1>:f     r7.3<0;0>:f       r10.0<0;0>:f      -r8.1<0>:f       {F@1}
(W)     mad (1|M0)               r8.4<1>:f     r105.1<0;0>:f     r10.0<0;0>:f      -r105.0<0>:f    
(W)     add (1|M0)               r8.5<1>:f     r8.3<0;1,0>:f     r8.4<0;1,0>:f    {F@1}
(W)     mul (1|M0)               r8.6<1>:f     r7.4<0;1,0>:f     r8.5<0;1,0>:f    {F@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r8.7<1>:ud    r8.6<0;1,0>:f                    {A@1}
(W)     add (1|M0)               r10.1<1>:d    r8.7<0;1,0>:d     r7.7<0;1,0>:d    {I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r10.1<0;1,0>:d    r5.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r9.0<1>:d     r10.1<0;1,0>:d    r5.1<0;1,0>:d   
(W)     not (1|M0)               r9.1<1>:d     r9.0<0;1,0>:d                    {I@1}
(W)     cmp (1|M0)    (le)f0.0   r9.2<1>:ud    r5.1<0;1,0>:ud    r9.1<0;1,0>:ud   {I@1}
(W)     add3 (1|M0)              r7.1<1>:d     r10.1<0;0>:d      -r9.2<0;0>:d      1:w               {I@1}
L1352:
        join (8|M0)                          L1368                                
L1368:
        mov (8|M0)               r11.0<1>:d    r1.0<1;1,0>:uw                  
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r5.0<0;1,0>:d     0:w              
(W)     mul (8|M0)               acc0.0<1>:d   r5.2<0;1,0>:d     r11.0<2;1,0>:uw  {Compacted,I@2}
        mach (8|M0)              r14.0<1>:d    r5.2<0;1,0>:d     r11.0<1;1,0>:d   {Compacted}
        shl (8|M0)               r12.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted,I@1}
        shr (8|M0)               r14.0<1>:ud   r14.0<1;1,0>:ud   30:w              
        addc (8|M0)              r13.0<1>:ud   r12.0<1;1,0>:ud   r4.4<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        add3 (8|M0)              r16.0<1>:ud   acc0.0<1;0>:ud    r14.0<1;0>:ud     r4.5<0>:ud       {I@2}
(~f0.1) goto (8|M0)                          L1520                  L1520                
L1480:
        mov (8|M0)               r15.0<1>:f    r13.0<1;1,0>:f                   {Compacted,I@3}
        mov (8|M0)               r22.0<1>:d    r16.0<1;1,0>:d                   {I@2}
        goto (8|M0)                          L1520                  L3792                
L1520:
        join (8|M0)                          L3792                                
L1536:
(W)     mul (1|M0)               acc0.0<1>:d   r5.3<0;1,0>:d     r3.0<0;1,0>:uw   {Compacted}
        mov (8|M0)               r17.0<2>:d    r13.0<1;1,0>:d                  
(W)     shl (1|M0)               r9.3<1>:d     r3.0<0;1,0>:d     5:w               {Compacted}
(W)     mach (1|M0)              r19.0<1>:d    r5.3<0;1,0>:d     r3.0<0;1,0>:d    {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r11.0<2;1,0>:uw  {Compacted}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r5.3<0;1,0>:ud    0x800:uw             
(W)     mov (1|M0)               r9.4<1>:d     r4.0<0;1,0>:d                   
        mach (8|M0)              r20.0<1>:d    r3.0<0;1,0>:d     r11.0<1;1,0>:d   {Compacted}
(W)     mov (1|M0)               r9.5<1>:d     r4.1<0;1,0>:d                   
(W)     mov (1|M0)               r9.6<1>:d     0:w                              
        mov (8|M0)               r17.1<2>:d    r16.0<1;1,0>:d                  
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r19.0<0;1,0>:ud   r11.0<1;1,0>:ud  {I@7}
        shl (8|M0)               r21.0<1>:d    r20.0<1;1,0>:d    4:w               {Compacted,I@5}
L1696:
(W)     add (1|M0)               r9.7<1>:d     r5.0<0;1,0>:d     -r9.6<0;1,0>:d   {I@4}
(W)     sel (1|M0)    (lt)f0.0   r10.2<1>:ud   r9.3<0;1,0>:ud    r9.7<0;1,0>:ud   {I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r10.2<0;1,0>:d    r5.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r23.0<1>:d    r10.2<0;1,0>:d    r5.1<0;1,0>:d   
(~f1.0) goto (8|M0)                          L2168                  L2168                
L1776:
        mov (8|M0)               r24.0<1>:d    r11.0<1;1,0>:d                  
L1792:
        add (8|M0)               r27.0<1>:d    r24.0<1;1,0>:d    r5.3<0;1,0>:d    {Compacted,I@1}
        shl (8|M0)               r25.0<1>:d    r24.0<1;1,0>:d    2:w               {Compacted,$9.src}
        mov (8|M0)               r26.0<1>:d    0:w                              
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r27.0<1;1,0>:ud   r19.0<0;1,0>:ud  {I@3}
        add (8|M0)               r25.0<1>:d    r25.0<1;1,0>:d    268435456:d               {I@3}
        send.slm (8|M0)          null     r25     r26:1   0x0            0x02000504           {A@1,$9} // wr:1+1, rd:0; store.slm.d32.a32
(~f0.0) goto (8|M0)                          L1920                  L1920                
L1888:
        mov (8|M0)               r24.0<1>:d    r27.0<1;1,0>:d                  
(W)     jmpi                                 L1792                                
L1920:
        join (8|M0)                          L2168                                
L1936:
(W)     mov (1|M0)               f0.0<2>:uw    0xFFFFFFFF:ud                             
(~f0.0) goto (8|M0)                          L2168                  L2168                
L1968:
        mov (8|M0)               r28.0<1>:d    r11.0<1;1,0>:d                  
L1984:
        add (8|M0)               r35.0<1>:d    r28.0<1;1,0>:d    r5.3<0;1,0>:d    {Compacted,I@1}
        shl (8|M0)               r29.0<1>:d    r28.0<1;1,0>:d    4:w               {Compacted,$11.src}
(W)     mov (4|M0)               r30.0<1>:d    0:w                              
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r35.0<1;1,0>:ud   r19.0<0;1,0>:ud  {I@3}
        add (8|M0)               r29.0<1>:d    r29.0<1;1,0>:d    268443648:d               {I@3}
        mov (8|M0)               r31.0<1>:f    r30.0<0;1,0>:f                   {Compacted,I@3}
        mov (8|M0)               r32.0<1>:d    r30.1<0;1,0>:d                  
        mov (8|M0)               r33.0<1>:d    r30.2<0;1,0>:d                  
        mov (8|M0)               r34.0<1>:d    r30.3<0;1,0>:d                  
        send.slm (8|M0)          null     r29     r31:4   0x0            0x02003504           {A@1,$11} // wr:1+4, rd:0; store.slm.d32x4.a32
(~f0.0) goto (8|M0)                          L2168                  L2168                
L2136:
        mov (8|M0)               r28.0<1>:d    r35.0<1;1,0>:d                  
(W)     jmpi                                 L1984                                
L2168:
        join (8|M0)                          L3744                                
L2184:
(W)     send.slm (1|M0)          r36      r2      null:0  0x0            0x0210001F           {$12} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r37.2<1>:f    0.0:f                               {Compacted,$6.src}
(W)     mov (2|M0)               r37.10<1>:ub  r2.11<0;1,0>:ub                  {F@1}
(W)     mov (8|M0)               null<1>:ud    r36.0<1;1,0>:ud                  {$12.dst}
(W)     send.gtwy (1|M0)         null     r37     null:0  0x0            0x02000004           {A@2,$6} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r23.0<0;1,0>:ud   r11.0<1;1,0>:ud 
(~f0.0) goto (8|M0)                          L2904                  L2904                
L2304:
        mov (8|M0)               r38.0<1>:d    r11.0<1;1,0>:d                  
L2320:
(W)     mul (8|M0)               acc0.0<1>:ud  r7.1<0;1,0>:ud    r38.0<2;1,0>:uw  {I@1}
        mach (8|M0)              r39.0<1>:d    r7.1<0;1,0>:ud    r38.0<1;1,0>:ud  {AccWrEn}
(f1.1)  sel (8|M0)               r40.0<1>:d    r39.0<1;1,0>:d    r38.0<1;1,0>:d   {I@1}
        add (8|M0)               r44.0<1>:d    r9.6<0;1,0>:d     r40.0<1;1,0>:d   {Compacted,I@1}
(W)     mul (8|M0)               acc0.0<1>:d   r40.0<1;1,0>:d    r5.2<0;1,0>:uw   {Compacted}
        mach (8|M0)              r42.0<1>:d    r40.0<1;1,0>:d    r5.1<0;1,0>:d    {Compacted}
        shl (8|M0)               r44.0<1>:d    r44.0<1;1,0>:d    1:w               {Compacted,I@3}
        add (8|M0)               r41.0<1>:d    r38.0<1;1,0>:d    -r42.0<1;1,0>:d  {Compacted,I@2}
(W)     mul (8|M0)               acc0.0<1>:d   r44.0<1;1,0>:d    r5.2<0;1,0>:uw   {Compacted,I@2}
        mach (8|M0)              r44.0<1>:d    r44.0<1;1,0>:d    r5.1<0;1,0>:d    {Compacted}
        add3 (8|M0)              r44.0<1>:d    r44.0<1;0>:d      r38.0<1;0>:d      -r42.0<1>:d      {I@1}
        shl (8|M0)               r43.0<1>:d    r44.0<1;1,0>:d    2:w               {Compacted,I@1}
        shr (8|M0)               r44.0<1>:ud   r44.0<1;1,0>:ud   30:w              
        addc (8|M0)              r45.0<1>:ud   r43.0<1;1,0>:ud   r9.4<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               r50.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r46.1<2>:ud   r50.0<1;0>:ud     r44.0<1;0>:ud     r9.5<0>:ud       {I@1}
        mov (8|M0)               r46.0<2>:d    r45.0<1;1,0>:d                  
        send.ugm (8|M0)          r48      r46     null:0  0x0            0x04100580           {A@1,$13} // wr:2+0, rd:1; load.ugm.d32.a64
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r48.0<1;1,0>:ud   r5.3<0;1,0>:ud   {$13.dst}
(~f0.0) goto (8|M0)                          L2816                  L2816                
L2560:
(W)     mul (8|M0)               acc0.0<1>:d   r48.0<1;1,0>:d    r3.0<0;1,0>:uw   {Compacted}
        shr (8|M0)               r51.0<1>:ud   r40.0<1;1,0>:ud   5:w               {$7.src}
        shr (8|M0)               r54.0<1>:ud   r40.0<1;1,0>:ud   1:w              
        mach (8|M0)              r49.0<1>:d    r48.0<1;1,0>:d    r3.0<0;1,0>:d    {Compacted}
        shl (8|M0)               r55.0<1>:d    r40.0<1;1,0>:d    2:w               {Compacted,$8.src}
        and (8|M0)               acc0.0<1>:d   r40.0<1;1,0>:d    31:w               {Compacted}
(W)     mov (1|M0)               r10.11<1>:hf  0x1:hf                             
(W)     mov (1|M0)               r108.0<1>:f   2.52682e-29:f                              
        add (8|M0)               acc2.0<1>:d   r49.0<1;1,0>:d    r51.0<1;1,0>:d   {I@3}
        and (8|M0)               acc4.0<1>:d   r54.0<1;1,0>:d    2147483644:d              
        shl (8|M0)               r49.0<1>:d    r49.0<1;1,0>:d    4:w               {Compacted}
        and (8|M0)               acc6.0<1>:d   r55.0<1;1,0>:d    28:w               {Compacted,I@5}
        shl (8|M0)               r52.0<1>:d    r10.11<0;1,0>:w   acc0.0<1;1,0>:d  {F@2}
        shl (8|M0)               r51.0<1>:d    acc2.0<1;1,0>:d   2:w              
        add3 (8|M0)              r53.0<1>:d    r49.0<1;0>:d      acc4.0<1;0>:d     r108.0<0>:d      {A@1}
        shl (8|M0)               r55.0<1>:d    r41.0<1;1,0>:d    acc6.0<1;1,0>:d 
        add (8|M0)               r51.0<1>:d    r51.0<1;1,0>:d    268435456:d               {I@3}
        send.slm (8|M0)          null     r51     r52:1   0x0            0x02000519           {A@1,$7} // wr:1+1, rd:0; atomic_or.slm.d32.a32
        send.slm (8|M0)          null     r53     r55:1   0x0            0x02000519           {$8} // wr:1+1, rd:0; atomic_or.slm.d32.a32
L2816:
        join (8|M0)                          L2904                                
L2832:
        add (8|M0)               r56.0<1>:d    r38.0<1;1,0>:d    r5.3<0;1,0>:d    {Compacted}
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r56.0<1;1,0>:ud   r23.0<0;1,0>:ud  {I@1}
(~f0.0) goto (8|M0)                          L2904                  L2904                
L2872:
        mov (8|M0)               r38.0<1>:d    r56.0<1;1,0>:d                  
(W)     jmpi                                 L2320                                
L2904:
        join (8|M0)                          L3744                                
L2920:
(W)     send.slm (1|M0)          r57      r2      null:0  0x0            0x0210001F           {$14} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r58.2<1>:f    0.0:f                               {Compacted,$10.src}
(W)     mov (2|M0)               r58.10<1>:ub  r2.11<0;1,0>:ub                  {F@1}
(W)     mov (8|M0)               null<1>:ud    r57.0<1;1,0>:ud                  {$14.dst}
(W)     send.gtwy (1|M0)         null     r58     null:0  0x0            0x02000004           {A@2,$10} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(f0.1)  goto (8|M0)                          L3592                  L3592                
L3024:
(W)     mov (1|M0)               r10.3<1>:d    0:w                              
L3040:
        add (8|M0)               acc0.0<1>:d   r20.0<1;1,0>:d    r10.3<0;1,0>:d   {I@1}
        shl (8|M0)               r59.0<1>:d    acc0.0<1;1,0>:d   2:w              
        add (8|M0)               r59.0<1>:d    r59.0<1;1,0>:d    268435456:d               {I@1}
        send.slm (8|M0)          r60      r59     null:0  0x0            0x02100500           {A@1,$15} // wr:1+0, rd:1; load.slm.d32.a32
        cmp (8|M0)    (eq)f0.0   null<1>:d     r60.0<1;1,0>:d    0:w               {Compacted,$15.dst}
(f0.0)  goto (8|M0)                          L3536                  L3536                
L3128:
(W)     shl (1|M0)               r10.4<1>:d    r10.3<0;1,0>:d    5:w              
L3144:
        bfrev (8|M0)             r61.0<1>:d    r60.0<1;1,0>:d                  
(W)     mov (1|M0)               r109.0<1>:f   2.52682e-29:f                              
        add (8|M0)               acc0.0<1>:d   r60.0<1;1,0>:d    -1:w               {Compacted}
        lzd (8|M0)               r64.0<1>:ud   r61.0<1;1,0>:ud                  {I@2}
        and (8|M0)    (eq)f0.0   r60.0<1>:d    r60.0<1;1,0>:d    acc0.0<1;1,0>:d 
        add (8|M0)               r62.0<1>:d    r10.4<0;1,0>:d    r64.0<1;1,0>:d   {Compacted,I@2}
        add3 (8|M0)              r63.0<1>:d    r9.6<0;0>:d       r10.4<0;0>:d      r64.0<1>:d      
        shl (8|M0)               r64.0<1>:d    r64.0<1;1,0>:d    2:w               {Compacted}
        shr (8|M0)               r62.0<1>:ud   r62.0<1;1,0>:ud   1:w               {I@3}
(W)     mul (8|M0)               acc0.0<1>:d   r63.0<1;1,0>:d    r5.2<0;1,0>:uw   {Compacted,I@3}
        and (8|M0)               acc2.0<1>:d   r64.0<1;1,0>:d    28:w               {Compacted,I@3}
        mach (8|M0)              r63.0<1>:d    r63.0<1;1,0>:d    r5.1<0;1,0>:d    {Compacted}
        and (8|M0)               r62.0<1>:d    r62.0<1;1,0>:d    2147483644:d               {I@4}
        addc (8|M0)              r66.0<1>:ud   r17.0<2;1,0>:ud   0x4:ud              {AccWrEn,Compacted}
        add3 (8|M0)              r62.0<1>:d    r62.0<1;0>:d      r21.0<1;0>:d      r109.0<0>:d      {A@1}
        mov (8|M0)               r67.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        send.slm (8|M0)          r65      r62     null:0  0x0            0x02100500           {A@2,$0} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r68.1<2>:ud   r67.0<1;1,0>:ud   r17.1<2;1,0>:ud  {I@1}
        mov (8|M0)               r68.0<2>:d    r66.0<1;1,0>:d                  
        shr (8|M0)               r65.0<1>:ud   r65.0<1;1,0>:ud   acc2.0<1;1,0>:d  {$0.dst}
        and (8|M0)               acc0.0<1>:d   r65.0<1;1,0>:d    15:w               {Compacted,I@1}
        add (8|M0)               r63.0<1>:d    r63.0<1;1,0>:d    acc0.0<1;1,0>:d 
        send.ugm (8|M0)          null     r17     r63:1   0x0            0x04000584           {A@1,$1} // wr:2+1, rd:0; store.ugm.d32.a64
        mov (8|M0)               r17.0<2>:ud   r68.0<2;1,0>:ud                  {$1.src}
        mov (8|M0)               r17.1<2>:ud   r68.1<2;1,0>:ud                 
(f0.0)  goto (8|M0)                          L3536                  L3536                
L3488:
        mov (8|M0)               r17.0<2>:ud   r68.0<2;1,0>:ud                 
        mov (8|M0)               r17.1<2>:ud   r68.1<2;1,0>:ud                 
(W)     jmpi                                 L3144                                
L3536:
        join (8|M0)                          L3592                                
L3552:
(W)     add (1|M0)               r10.3<1>:d    r10.3<0;1,0>:d    1:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r10.3<0;1,0>:ud   r3.0<0;1,0>:ud   {I@1}
(f0.0)  goto.b (8|M0)                        L3592                  L3040                
L3592:
        join (8|M0)                          L3744                                
L3608:
(W)     send.slm (1|M0)          r71      r2      null:0  0x0            0x0210001F           {$2} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r72.2<1>:f    0.0:f                               {Compacted,$5.src}
(W)     mov (2|M0)               r72.10<1>:ub  r2.11<0;1,0>:ub                  {F@1}
(W)     mov (8|M0)               null<1>:ud    r71.0<1;1,0>:ud                  {$2.dst}
(W)     send.gtwy (1|M0)         null     r72     null:0  0x0            0x02000004           {A@2,$5} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     add (1|M0)               r9.6<1>:d     r9.6<0;1,0>:d     r9.3<0;1,0>:d   
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r9.6<0;1,0>:ud    r5.0<0;1,0>:ud   {I@1}
(f0.0)  goto.b (8|M0)                        L3744                  L1696                
L3744:
        join (8|M0)                          L3792                                
L3760:
        mov (8|M0)               r15.0<1>:d    r17.0<2;1,0>:d                  
        mov (8|M0)               r22.0<1>:d    r17.1<2;1,0>:d                  
L3792:
        join (8|M0)                          L3808                                
L3808:
        subb (8|M0)              r73.0<1>:ud   r15.0<1;1,0>:ud   r13.0<1;1,0>:ud  {AccWrEn,Compacted,I@3}
        add3 (8|M0)              r74.0<1>:ud   -acc0.0<1;0>:ud   r22.0<1;0>:ud     -r16.0<1>:ud     {I@3}
        cmp (8|M0)    (lt)f0.0   null<1>:d     r74.0<1;1,0>:d    0:w               {Compacted,I@1}
(f0.0)  goto (8|M0)                          L3904                  L3904                
L3856:
        shl (8|M0)               r75.0<1>:d    r74.0<1;1,0>:d    30:w               {Compacted}
        shr (8|M0)               r76.0<1>:ud   r73.0<1;1,0>:ud   2:w              
        or (8|M0)                r77.0<1>:d    r76.0<1;1,0>:d    r75.0<1;1,0>:d   {Compacted,I@1}
        goto (8|M0)                          L3904                  L3976                
L3904:
        join (8|M0)                          L3976                                
L3920:
        addc (8|M0)              r78.0<1>:ud   r73.0<1;1,0>:ud   0x3:ud              {AccWrEn,Compacted}
        add (8|M0)               r79.0<1>:ud   acc0.0<1;1,0>:ud  r74.0<1;1,0>:ud 
        shr (8|M0)               r78.0<1>:ud   r78.0<1;1,0>:ud   2:w               {I@2}
        shl (8|M0)               r79.0<1>:d    r79.0<1;1,0>:d    30:w               {Compacted,I@2}
        or (8|M0)                r77.0<1>:d    r78.0<1;1,0>:d    r79.0<1;1,0>:d   {Compacted,I@1}
L3976:
        join (8|M0)                          L3992                                
L3992:
        shl (8|M0)               r80.0<1>:d    r11.0<1;1,0>:d    2:w               {Compacted}
        add (8|M0)               r85.0<1>:d    r77.0<1;1,0>:d    7:w               {Compacted,I@3}
(W)     mov (8|M0)               r88.0<1>:d    0:w                              
(W)     mov (1|M0)               r89.0<1>:d    0:w                              
(W)     mov (1|M0)               r10.20<2>:b   r2.8<0;1,0>:b                   
        addc (8|M0)              r81.0<1>:ud   r4.2<0;1,0>:ud    r80.0<1;1,0>:ud  {AccWrEn,Compacted,I@5}
        and (8|M0)               r86.0<1>:d    r85.0<1;1,0>:d    -8:w               {Compacted,I@5}
(W)     mov (8|M0)               r90.0<1>:w    0x76543210:v                              
(W)     mov (1|M0)               r10.6<1>:d    r10.20<0;1,0>:ub                 {I@4}
        mov (8|M0)               r82.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r88.0<1>:f    r86.0<1;1,0>:f                   {Compacted,I@4}
(W)     mul (1|M0)               acc0.0<1>:d   r5.4<0;1,0>:d     r5.6<0;1,0>:uw  
(W)     mach (1|M0)              r91.0<1>:d    r5.4<0;1,0>:d     r5.3<0;1,0>:d   
(W)     mov (4|M0)               r89.1<1>:d    r88.0<1;1,0>:d                   {F@1}
(W)     mov (2|M0)               r89.5<1>:d    r88.4<1;1,0>:d                  
(W)     mov (1|M0)               r89.7<1>:d    r88.6<0;1,0>:d                  
        add (8|M0)               r83.1<2>:ud   r82.0<1;1,0>:ud   r4.3<0;1,0>:ud   {I@6}
(W)     mul (1|M0)               acc0.0<1>:d   r91.0<0;1,0>:d    r5.10<0;1,0>:uw  {Compacted,I@5}
        mov (8|M0)               r83.0<2>:d    r81.0<1;1,0>:d                  
(W)     add (4|M0)               r89.1<2>:d    r89.0<2;1,0>:d    r89.1<2;1,0>:d   {I@4}
(W)     mach (1|M0)              r92.0<1>:d    r91.0<0;1,0>:d    r5.5<0;1,0>:d    {Compacted}
        send.ugm (8|M0)          null     r83     r77:1   0x0            0x04000584           {A@3,$3} // wr:2+1, rd:0; store.ugm.d32.a64
(W)     add (2|M0)               r89.2<4>:d    r89.2<4;1,0>:d    r89.1<4;1,0>:d   {I@2}
(W)     and (1|M0)               r91.5<1>:d    r92.0<0;1,0>:d    7:w               {Compacted,I@2}
(W)     add (2|M0)               r89.3<4>:d    r89.3<4;1,0>:d    r89.1<4;1,0>:d   {I@2}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r91.5<0;1,0>:d    0:w               {I@2}
(W)     add (4|M0)               r89.4<1>:d    r89.3<0;1,0>:d    r89.4<1;1,0>:d   {I@2}
        mov (8|M0)               r87.0<1>:f    r89.0<1;1,0>:f                   {Compacted,I@1}
(~f1.1) goto (8|M0)                          L4408                  L4408                
L4376:
(W)     mov (1|M0)               r10.7<1>:d    7:w                              
        goto (8|M0)                          L4408                  L4496                
L4408:
        join (8|M0)                          L4496                                
L4424:
(W)     add (1|M0)               r19.1<1>:d    r92.0<0;1,0>:d    7:w               {Compacted}
(W)     shr (1|M0)               r91.4<1>:ud   r19.1<0;1,0>:ud   3:w               {I@1}
(W)     add (2|M0)               r90.4<1>:d    r91.4<1;1,0>:d    -1:w               {I@1}
(W)     cmp (1|M0)    (gt)f1.0   null<1>:ud    r90.4<0;1,0>:ud   r10.6<0;1,0>:ud  {I@1}
(W&~f1.0) sel (1|M0)             r10.7<1>:d    r90.5<0;1,0>:d    7:w              
L4496:
        join (8|M0)                          L4512                                
L4512:
        cmp (8|M0)    (eq)f0.1   null<1>:d     r10.7<0;1,0>:d    r90.0<1;1,0>:uw  {I@2}
(~f0.1) goto (8|M0)                          L4608                  L4608                
L4544:
(W)     shl (1|M0)               r19.2<1>:d    r10.6<0;1,0>:d    2:w              
        add (8|M0)               r93.0<1>:d    r87.0<1;1,0>:d    r86.0<1;1,0>:d   {Compacted,F@1}
(W)     or (1|M0)                r94.0<1>:d    r19.2<0;1,0>:d    0xA000:uw              {I@2}
        mov (8|M0)               r95.0<1>:f    r94.0<0;1,0>:f                   {Compacted,I@1}
        send.slm (8|M0)          null     r95     r93:1   0x0            0x02000504           {A@1,$4} // wr:1+1, rd:0; store.slm.d32.a32
L4608:
        join (8|M0)                          L4624                                
L4624:
(W)     send.slm (1|M0)          r96      r2      null:0  0x0            0x0210001F           {$12} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r97.2<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r97.10<1>:ub  r2.11<0;1,0>:ub                  {F@1}
(W)     mov (8|M0)               null<1>:ud    r96.0<1;1,0>:ud                  {$12.dst}
(W)     send.gtwy (1|M0)         null     r97     null:0  0x0            0x02000004           {A@2,$13} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     cmp (8|M0)    (eq)f0.0   null<1>:w     r10.20<0;1,0>:b   0:w              
(~f0.0) goto (8|M0)                          L4776                  L4776                
L4744:
(W)     mov (1|M0)               r19.3<1>:d    0:w                              
        goto (8|M0)                          L4776                  L4936                
L4776:
        join (8|M0)                          L4936                                
L4792:
(W)     mov (2|M0)               r94.4<1>:d    0:w                              
L4808:
(W)     shl (1|M0)               r19.4<1>:d    r94.4<0;1,0>:d    2:w               {I@1}
(W)     add (1|M0)               r94.4<1>:d    r94.4<0;1,0>:d    1:w              
(W)     add (1|M0)               r98.0<1>:d    r19.4<0;1,0>:d    0xA000:uw              {I@2}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r94.4<0;1,0>:ud   r10.6<0;1,0>:ud  {I@2}
(W)     send.slm (1|M0)          r99      r98     null:0  0x0            0x02108500           {A@2,$14} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     add (1|M0)               r94.5<1>:d    r94.5<0;1,0>:d    r99.0<0;1,0>:d   {$14.dst}
(W)     mov (1|M0)               r19.3<1>:d    r94.5<0;1,0>:d                   {I@1}
(f0.1)  goto.b (8|M0)                        L4936                  L4808                
L4936:
        join (8|M0)                          L4952                                
L4952:
        addc (8|M0)              r101.0<1>:ud  r4.6<0;1,0>:ud    r80.0<1;1,0>:ud  {AccWrEn,Compacted}
        add (8|M0)               r100.0<1>:d   r19.3<0;1,0>:d    r87.0<1;1,0>:d   {Compacted,I@4}
(W)     mov (8|M0)               r255.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r102.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M0)               r103.1<2>:ud  r102.0<1;1,0>:ud  r4.7<0;1,0>:ud   {I@1}
        mov (8|M0)               r103.0<2>:d   r101.0<1;1,0>:d                 
        send.ugm (8|M0)          null     r103    r100:1  0x0            0x04000584           {A@1,$15} // wr:2+1, rd:0; store.ugm.d32.a64
        sync.nop                             null                             {Compacted,F@1}
(W)     send.gtwy (1|M0)         null     r255    null:0  0x0            0x02000010           {EOT} // wr:1+0, rd:0; end of thread
L5056:
(W)     mov (16|M0)              null<1>:ud    0xC0697833:ud                             
(W)     mov (16|M0)              null<1>:ud    0x9F134C5A:ud                             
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
