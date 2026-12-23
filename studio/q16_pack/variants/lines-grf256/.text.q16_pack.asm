L0:
(W)     mov (8|M0)               r255.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r255.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r255.2<1>:ud  r255.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r255    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r27.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     shl (1|M0)               r2.7<1>:d     r27.1<0;1,0>:d    4:w               {A@1}
(W)     shr (1|M0)               r28.0<1>:ud   r2.1<0;1,0>:ud    5:w              
(W)     add (1|M0)               r28.1<1>:d    r27.8<0;1,0>:ub   r2.7<0;1,0>:d    {I@2}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r28.1<0;1,0>:ud   r28.0<0;1,0>:ud  {I@1}
(~f1.1) goto (8|M0)                          L11088                  L11088                
L192:
(W)     mov (1|M0)               r2.7<1>:d     r27.6<0;1,0>:d                  
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r28.0<0;1,0>:uw  {Compacted}
(W)     add (1|M0)               r28.5<1>:d    r2.0<0;1,0>:d     -1:w               {Compacted}
(W)     shl (1|M0)               r28.6<1>:d    r28.1<0;1,0>:d    5:w              
(W)     mach (1|M0)              r3.0<1>:d     r2.0<0;1,0>:d     r28.0<0;1,0>:d   {Compacted}
(W)     shl (1|M0)               r28.2<1>:d    r2.7<0;1,0>:d     3:w               {I@5}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.7<0;1,0>:ud    r28.0<0;1,0>:uw 
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
(W)     mov (8|M0)               r29.0<1>:w    0x76543210:v                              
(W)     shl (1|M0)               r6.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@5}
(W)     mach (1|M0)              r5.0<1>:ud    r2.7<0;1,0>:ud    r28.0<0;1,0>:ud  {AccWrEn}
(W)     sel (1|M0)    (lt)f0.0   r3.0<1>:ud    r28.2<0;1,0>:ud   r28.5<0;1,0>:ud  {I@6}
(W)     add (1|M0)               r30.0<1>:d    r2.3<0;1,0>:d     r6.0<0;1,0>:d    {Compacted,I@3}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r2.2<0;1,0>:uw   {Compacted,I@3}
(W)     mov (1|M0)               r6.1<1>:d     r5.0<0;1,0>:d                   
(W)     mach (1|M0)              r8.0<1>:d     r3.0<0;1,0>:d     r2.1<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r7.0<1>:d     r4.0<0;1,0>:d     r28.1<0;1,0>:d   {Compacted,I@4}
(W)     and (1|M0)               r4.0<1>:d     r2.2<0;1,0>:d     2:w               {Compacted}
(W)     add (1|M0)               r2.7<1>:d     r8.0<0;1,0>:d     r28.6<0;1,0>:d   {I@3}
(W)     shl (1|M0)               r28.3<1>:d    r7.0<0;1,0>:d     9:w               {Compacted,I@3}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r4.0<0;1,0>:d     0:w               {I@3}
(W)     shl (1|M0)               r29.4<1>:d    r2.7<0;1,0>:d     2:w               {I@3}
(W)     add3 (1|M0)              r28.4<1>:d    r2.3<0;0>:d       r6.0<0;0>:d       r28.3<0>:d       {I@3}
(W)     add3 (1|M0)              r28.7<1>:d    r30.0<0;0>:d      r28.3<0;0>:d      256:w              
(W)     mov (1|M0)               r9.0<1>:ud    r29.4<0;1,0>:ud                  {I@3}
(W)     send.ugm (1|M0)          r10      r9      null:0  a0.0        0x2240E500           {ExBSO,A@1,$1} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        mov (8|M0)               r31.0<1>:f    r10.0<1;1,0>:f                   {Compacted,$1.dst}
        mov (8|M0)               r32.0<1>:f    r11.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r33.0<1>:f    r12.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r34.0<1>:f    r13.0<1;1,0>:f                   {Compacted}
(f0.0)  goto (8|M0)                          L928                  L928                
L584:
(W)     mov (1|M0)               a0.0<1>:ud    r2.5<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r3.0<1>:ud    r29.4<0;1,0>:ud                 
        mul (8|M0)               r8.0<1>:f     r31.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        mul (8|M0)               r9.0<1>:f     r32.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        mul (8|M0)               r10.0<1>:f    r33.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        mul (8|M0)               r11.0<1>:f    r34.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        math.exp (8|M0)          r12.0<1>:f    r8.0<1;1,0>:f                    {@4,$2}
        sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          r4       r3      null:0  a0.0        0x2240E500           {ExBSO,$3} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        math.exp (8|M0)          r13.0<1>:f    r9.0<1;1,0>:f                    {@3,$4}
        add (8|M0)               r12.0<1>:f    r12.0<1;1,0>:f    1.0:f               {Compacted,$2.dst}
        math.exp (8|M0)          r14.0<1>:f    r10.0<1;1,0>:f                   {@3,$5}
        add (8|M0)               r13.0<1>:f    r13.0<1;1,0>:f    1.0:f               {Compacted,$4.dst}
        math.exp (8|M0)          r15.0<1>:f    r11.0<1;1,0>:f                   {@3,$6}
        add (8|M0)               r14.0<1>:f    r14.0<1;1,0>:f    1.0:f               {Compacted,$5.dst}
        math.inv (8|M0)          r12.0<1>:f    r12.0<1;1,0>:f                   {@3,$7}
        add (8|M0)               r15.0<1>:f    r15.0<1;1,0>:f    1.0:f               {Compacted,$6.dst}
        math.inv (8|M0)          r13.0<1>:f    r13.0<1;1,0>:f                   {@3,$8}
        mul (8|M0)               acc0.0<1>:f   r31.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted,$7.dst}
        math.inv (8|M0)          r14.0<1>:f    r14.0<1;1,0>:f                   {@3,$9}
        mul (8|M0)               acc1.0<1>:f   r32.0<1;1,0>:f    r13.0<1;1,0>:f   {Compacted,$8.dst}
        math.inv (8|M0)          r15.0<1>:f    r15.0<1;1,0>:f                   {@3,$10}
        mul (8|M0)               acc2.0<1>:f   r33.0<1;1,0>:f    r14.0<1;1,0>:f   {Compacted,$9.dst}
        mul (8|M0)               acc3.0<1>:f   r34.0<1;1,0>:f    r15.0<1;1,0>:f   {Compacted,$10.dst}
        mul (8|M0)               r31.0<1>:f    acc0.0<1;1,0>:f   r4.0<1;1,0>:f    {Compacted,$3.dst}
        mul (8|M0)               r32.0<1>:f    acc1.0<1;1,0>:f   r5.0<1;1,0>:f    {Compacted}
        mul (8|M0)               r33.0<1>:f    acc2.0<1;1,0>:f   r6.0<1;1,0>:f    {Compacted}
        mul (8|M0)               r34.0<1>:f    acc3.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
L928:
        join (8|M0)                          L11088                                
L944:
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r28.2<0;1,0>:ud   r2.0<0;1,0>:ud  
(W)     mov (8|M0)               r5.0<1>:ud    0xFF800000:ud                              {F@3}
(f0.1)  sel (8|M0)               r35.0<1>:f    r31.0<1;1,0>:f    0.0:f              
(f0.1)  sel (8|M0)               r36.0<1>:f    r32.0<1;1,0>:f    0.0:f              
(f0.1)  sel (8|M0)               r37.0<1>:f    r33.0<1;1,0>:f    0.0:f               {F@4}
(f0.1)  sel (8|M0)               r38.0<1>:f    r34.0<1;1,0>:f    0.0:f               {F@4}
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   (abs)r35.0<1;1,0>:f  (abs)r36.0<1;1,0>:f {Compacted,F@3}
        sel (8|M0)    (ge)f0.0   acc1.0<1>:f   (abs)r37.0<1;1,0>:f  (abs)r38.0<1;1,0>:f {Compacted,F@2}
        sel (8|M0)    (ge)f0.0   r5.0<1>:f     acc0.0<1;1,0>:f   acc1.0<1;1,0>:f  {I@1}
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
(W)     sel (4|M0)    (ge)f0.0   r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@1}
(W)     mov (2|M0)               r8.0<1>:ud    r7.2<1;1,0>:ud                   {F@1}
(W)     sel (2|M0)    (ge)f0.0   r9.0<1>:f     r7.0<1;1,0>:f     r8.0<1;1,0>:f    {I@1}
(W)     sel (1|M0)    (ge)f0.0   r29.5<1>:f    r9.0<0;1,0>:f     r9.1<0;1,0>:f    {F@1}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:f     r29.5<0;1,0>:f    0.0:f               {F@1}
(~f1.0) goto (8|M0)                          L1232                  L1232                
L1184:
(W)     math.inv (1|M0)          r2.2<1>:f     r29.5<0;1,0>:f                   {$11}
(W)     mul (1|M0)               r29.6<1>:f    r2.2<0;1,0>:f     32767.0:f               {$11.dst}
        goto (8|M0)                          L1232                  L1256                
L1232:
        join (8|M0)                          L1256                                
L1248:
(W)     mov (1|M0)               r29.6<1>:f    0.0:f                               {Compacted}
L1256:
        join (8|M0)                          L11088                                
L1272:
        cmp (8|M0)    (eq)f0.1   null<1>:w     r29.0<1;1,0>:w    0:w              
(W)     mul (1|M0)               r2.2<1>:f     r29.5<0;1,0>:f    3.051851e-05:f              
(W)     add (1|M0)               r29.7<1>:d    r28.2<0;1,0>:d    1:w              
        mul (8|M0)               acc0.0<1>:f   r35.0<1;1,0>:f    r29.6<0;1,0>:f   {Compacted,F@2}
        mul (8|M0)               acc1.0<1>:f   r36.0<1;1,0>:f    r29.6<0;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   r37.0<1;1,0>:f    r29.6<0;1,0>:f   {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        mul (8|M0)               acc3.0<1>:f   r38.0<1;1,0>:f    r29.6<0;1,0>:f   {Compacted}
(f0.1)  sel (8|M0)               r39.0<1>:f    r2.2<0;1,0>:f     0.0:f               {F@5}
(W)     sel (1|M0)    (lt)f0.0   r2.2<1>:ud    r29.7<0;1,0>:ud   r28.5<0;1,0>:ud  {A@1}
        rnde (8|M0)              r7.0<1>:f     acc0.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r9.0<1>:f     acc1.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r11.0<1>:f    acc2.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r13.0<1>:f    acc3.0<1;1,0>:f                  {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r2.2<0;1,0>:d     r2.2<0;1,0>:uw   {A@1}
        mov (8|M0)               r8.0<1>:d     r7.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r10.0<1>:d    r9.0<1;1,0>:f                    {Compacted}
(W)     mach (1|M0)              r3.0<1>:d     r2.2<0;1,0>:d     r2.1<0;1,0>:d   
        mov (8|M0)               r12.0<1>:d    r11.0<1;1,0>:f                   {Compacted,F@2}
        mov (8|M0)               r14.0<1>:d    r13.0<1;1,0>:f                   {Compacted,F@1}
        shr (8|M0)               r15.0<1>:ud   r8.0<1;1,0>:ud    8:w               {I@5}
        mov (8|M0)               r44.0<1>:b    r8.0<4;1,0>:b                   
(W)     add (1|M0)               r4.0<1>:d     r3.0<0;1,0>:d     r28.6<0;1,0>:d   {Compacted,I@5}
        shr (8|M0)               r16.0<1>:ud   r10.0<1;1,0>:ud   8:w              
        shr (8|M0)               r17.0<1>:ud   r12.0<1;1,0>:ud   8:w               {I@6}
        shr (8|M0)               r18.0<1>:ud   r14.0<1;1,0>:ud   8:w               {I@6}
        mov (8|M0)               r45.0<1>:b    r10.0<4;1,0>:b                  
(W)     shl (1|M0)               r30.1<1>:d    r4.0<0;1,0>:d     2:w               {Compacted,I@5}
        mov (8|M0)               r46.0<1>:b    r12.0<4;1,0>:b                  
        mov (8|M0)               r47.0<1>:b    r14.0<4;1,0>:b                  
        mov (8|M0)               r40.0<1>:b    r15.0<4;1,0>:b                  
        mov (8|M0)               r41.0<1>:b    r16.0<4;1,0>:b                   {I@7}
(W)     mov (1|M0)               r5.0<1>:ud    r30.1<0;1,0>:ud                  {I@5}
        mov (8|M0)               r42.0<1>:b    r17.0<4;1,0>:b                  
        mov (8|M0)               r43.0<1>:b    r18.0<4;1,0>:b                  
(W)     send.ugm (1|M0)          r6       r5      null:0  a0.0        0x2240E500           {ExBSO,A@3,$12} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        mov (8|M0)               r48.0<1>:f    r6.0<1;1,0>:f                    {Compacted,$12.dst}
        mov (8|M0)               r49.0<1>:f    r7.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r50.0<1>:f    r8.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r51.0<1>:f    r9.0<1;1,0>:f                    {Compacted}
(f0.0)  goto (8|M0)                          L2128                  L2128                
L1784:
(W)     mov (1|M0)               a0.0<1>:ud    r2.5<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r3.0<1>:ud    r30.1<0;1,0>:ud                 
        mul (8|M0)               r8.0<1>:f     r48.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        mul (8|M0)               r9.0<1>:f     r49.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        mul (8|M0)               r10.0<1>:f    r50.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        mul (8|M0)               r11.0<1>:f    r51.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        math.exp (8|M0)          r12.0<1>:f    r8.0<1;1,0>:f                    {@4,$13}
        sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          r4       r3      null:0  a0.0        0x2240E500           {ExBSO,$14} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        math.exp (8|M0)          r13.0<1>:f    r9.0<1;1,0>:f                    {@3,$15}
        add (8|M0)               r12.0<1>:f    r12.0<1;1,0>:f    1.0:f               {Compacted,$13.dst}
        math.exp (8|M0)          r14.0<1>:f    r10.0<1;1,0>:f                   {@3,$0}
        add (8|M0)               r13.0<1>:f    r13.0<1;1,0>:f    1.0:f               {Compacted,$15.dst}
        math.exp (8|M0)          r15.0<1>:f    r11.0<1;1,0>:f                   {@3,$1}
        add (8|M0)               r14.0<1>:f    r14.0<1;1,0>:f    1.0:f               {Compacted,$0.dst}
        math.inv (8|M0)          r12.0<1>:f    r12.0<1;1,0>:f                   {@3,$2}
        add (8|M0)               r15.0<1>:f    r15.0<1;1,0>:f    1.0:f               {Compacted,$1.dst}
        math.inv (8|M0)          r13.0<1>:f    r13.0<1;1,0>:f                   {@3,$3}
        mul (8|M0)               acc0.0<1>:f   r48.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted,$2.dst}
        math.inv (8|M0)          r14.0<1>:f    r14.0<1;1,0>:f                   {@3,$4}
        mul (8|M0)               acc1.0<1>:f   r49.0<1;1,0>:f    r13.0<1;1,0>:f   {Compacted,$3.dst}
        math.inv (8|M0)          r15.0<1>:f    r15.0<1;1,0>:f                   {@3,$5}
        mul (8|M0)               acc2.0<1>:f   r50.0<1;1,0>:f    r14.0<1;1,0>:f   {Compacted,$4.dst}
        mul (8|M0)               acc3.0<1>:f   r51.0<1;1,0>:f    r15.0<1;1,0>:f   {Compacted,$5.dst}
        mul (8|M0)               r48.0<1>:f    acc0.0<1;1,0>:f   r4.0<1;1,0>:f    {Compacted,$14.dst}
        mul (8|M0)               r49.0<1>:f    acc1.0<1;1,0>:f   r5.0<1;1,0>:f    {Compacted}
        mul (8|M0)               r50.0<1>:f    acc2.0<1;1,0>:f   r6.0<1;1,0>:f    {Compacted}
        mul (8|M0)               r51.0<1>:f    acc3.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
L2128:
        join (8|M0)                          L11088                                
L2144:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r29.7<0;1,0>:ud   r2.0<0;1,0>:ud  
(W)     mov (8|M0)               r5.0<1>:ud    0xFF800000:ud                              {F@3}
(f1.1)  sel (8|M0)               r52.0<1>:f    r48.0<1;1,0>:f    0.0:f              
(f1.1)  sel (8|M0)               r53.0<1>:f    r49.0<1;1,0>:f    0.0:f              
(f1.1)  sel (8|M0)               r54.0<1>:f    r50.0<1;1,0>:f    0.0:f               {F@4}
(f1.1)  sel (8|M0)               r55.0<1>:f    r51.0<1;1,0>:f    0.0:f               {F@4}
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   (abs)r52.0<1;1,0>:f  (abs)r53.0<1;1,0>:f {Compacted,F@3}
        sel (8|M0)    (ge)f0.0   acc1.0<1>:f   (abs)r54.0<1;1,0>:f  (abs)r55.0<1;1,0>:f {Compacted,F@2}
        sel (8|M0)    (ge)f0.0   r5.0<1>:f     acc0.0<1;1,0>:f   acc1.0<1;1,0>:f  {I@1}
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
(W)     sel (4|M0)    (ge)f0.0   r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@1}
(W)     mov (2|M0)               r8.0<1>:ud    r7.2<1;1,0>:ud                   {F@1}
(W)     sel (2|M0)    (ge)f0.0   r9.0<1>:f     r7.0<1;1,0>:f     r8.0<1;1,0>:f    {I@1}
(W)     sel (1|M0)    (ge)f0.0   r30.2<1>:f    r9.0<0;1,0>:f     r9.1<0;1,0>:f    {F@1}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:f     r30.2<0;1,0>:f    0.0:f               {F@1}
(~f1.1) goto (8|M0)                          L2432                  L2432                
L2384:
(W)     math.inv (1|M0)          r2.2<1>:f     r30.2<0;1,0>:f                   {$6}
(W)     mul (1|M0)               r30.3<1>:f    r2.2<0;1,0>:f     32767.0:f               {$6.dst}
        goto (8|M0)                          L2432                  L2456                
L2432:
        join (8|M0)                          L2456                                
L2448:
(W)     mov (1|M0)               r30.3<1>:f    0.0:f                               {Compacted}
L2456:
        join (8|M0)                          L11088                                
L2472:
        cmp (8|M0)    (eq)f1.0   null<1>:w     r29.0<1;1,0>:w    1:w              
(W)     mul (1|M0)               r2.2<1>:f     r30.2<0;1,0>:f    3.051851e-05:f              
(W)     add (1|M0)               r30.4<1>:d    r28.2<0;1,0>:d    2:w              
        mul (8|M0)               acc0.0<1>:f   r52.0<1;1,0>:f    r30.3<0;1,0>:f   {Compacted,F@2}
        mul (8|M0)               acc1.0<1>:f   r53.0<1;1,0>:f    r30.3<0;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   r54.0<1;1,0>:f    r30.3<0;1,0>:f   {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        mul (8|M0)               acc3.0<1>:f   r55.0<1;1,0>:f    r30.3<0;1,0>:f   {Compacted}
(f1.0)  sel (8|M0)               r56.0<1>:f    r2.2<0;1,0>:f     r39.0<1;1,0>:f   {F@5}
(W)     sel (1|M0)    (lt)f0.0   r2.2<1>:ud    r30.4<0;1,0>:ud   r28.5<0;1,0>:ud  {A@1}
        rnde (8|M0)              r7.0<1>:f     acc0.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r9.0<1>:f     acc1.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r11.0<1>:f    acc2.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r13.0<1>:f    acc3.0<1;1,0>:f                  {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r2.2<0;1,0>:d     r2.2<0;1,0>:uw   {A@1}
        mov (8|M0)               r8.0<1>:d     r7.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r10.0<1>:d    r9.0<1;1,0>:f                    {Compacted}
(W)     mach (1|M0)              r3.0<1>:d     r2.2<0;1,0>:d     r2.1<0;1,0>:d   
        mov (8|M0)               r12.0<1>:d    r11.0<1;1,0>:f                   {Compacted,F@2}
        mov (8|M0)               r14.0<1>:d    r13.0<1;1,0>:f                   {Compacted,F@1}
        shr (8|M0)               r15.0<1>:ud   r8.0<1;1,0>:ud    8:w               {I@5}
        mov (8|M0)               r61.0<1>:b    r8.0<4;1,0>:b                   
(W)     add (1|M0)               r4.0<1>:d     r3.0<0;1,0>:d     r28.6<0;1,0>:d   {Compacted,I@5}
        shr (8|M0)               r16.0<1>:ud   r10.0<1;1,0>:ud   8:w              
        shr (8|M0)               r17.0<1>:ud   r12.0<1;1,0>:ud   8:w               {I@6}
        shr (8|M0)               r18.0<1>:ud   r14.0<1;1,0>:ud   8:w               {I@6}
        mov (8|M0)               r62.0<1>:b    r10.0<4;1,0>:b                  
(W)     shl (1|M0)               r30.5<1>:d    r4.0<0;1,0>:d     2:w               {Compacted,I@5}
        mov (8|M0)               r63.0<1>:b    r12.0<4;1,0>:b                  
        mov (8|M0)               r64.0<1>:b    r14.0<4;1,0>:b                  
        mov (8|M0)               r57.0<1>:b    r15.0<4;1,0>:b                  
        mov (8|M0)               r58.0<1>:b    r16.0<4;1,0>:b                   {I@7}
(W)     mov (1|M0)               r5.0<1>:ud    r30.5<0;1,0>:ud                  {I@5}
        mov (8|M0)               r59.0<1>:b    r17.0<4;1,0>:b                  
        mov (8|M0)               r60.0<1>:b    r18.0<4;1,0>:b                  
(W)     send.ugm (1|M0)          r6       r5      null:0  a0.0        0x2240E500           {ExBSO,A@3,$7} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        mov (8|M0)               r65.0<1>:f    r6.0<1;1,0>:f                    {Compacted,$7.dst}
        mov (8|M0)               r66.0<1>:f    r7.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r67.0<1>:f    r8.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r68.0<1>:f    r9.0<1;1,0>:f                    {Compacted}
(f0.0)  goto (8|M0)                          L3328                  L3328                
L2984:
(W)     mov (1|M0)               a0.0<1>:ud    r2.5<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r3.0<1>:ud    r30.5<0;1,0>:ud                 
        mul (8|M0)               r8.0<1>:f     r65.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        mul (8|M0)               r9.0<1>:f     r66.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        mul (8|M0)               r10.0<1>:f    r67.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        mul (8|M0)               r11.0<1>:f    r68.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        math.exp (8|M0)          r12.0<1>:f    r8.0<1;1,0>:f                    {@4,$8}
        sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          r4       r3      null:0  a0.0        0x2240E500           {ExBSO,$9} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        math.exp (8|M0)          r13.0<1>:f    r9.0<1;1,0>:f                    {@3,$10}
        add (8|M0)               r12.0<1>:f    r12.0<1;1,0>:f    1.0:f               {Compacted,$8.dst}
        math.exp (8|M0)          r14.0<1>:f    r10.0<1;1,0>:f                   {@3,$11}
        add (8|M0)               r13.0<1>:f    r13.0<1;1,0>:f    1.0:f               {Compacted,$10.dst}
        math.exp (8|M0)          r15.0<1>:f    r11.0<1;1,0>:f                   {@3,$12}
        add (8|M0)               r14.0<1>:f    r14.0<1;1,0>:f    1.0:f               {Compacted,$11.dst}
        math.inv (8|M0)          r12.0<1>:f    r12.0<1;1,0>:f                   {@3,$13}
        add (8|M0)               r15.0<1>:f    r15.0<1;1,0>:f    1.0:f               {Compacted,$12.dst}
        math.inv (8|M0)          r13.0<1>:f    r13.0<1;1,0>:f                   {@3,$14}
        mul (8|M0)               acc0.0<1>:f   r65.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted,$13.dst}
        math.inv (8|M0)          r14.0<1>:f    r14.0<1;1,0>:f                   {@3,$15}
        mul (8|M0)               acc1.0<1>:f   r66.0<1;1,0>:f    r13.0<1;1,0>:f   {Compacted,$14.dst}
        math.inv (8|M0)          r15.0<1>:f    r15.0<1;1,0>:f                   {@3,$0}
        mul (8|M0)               acc2.0<1>:f   r67.0<1;1,0>:f    r14.0<1;1,0>:f   {Compacted,$15.dst}
        mul (8|M0)               acc3.0<1>:f   r68.0<1;1,0>:f    r15.0<1;1,0>:f   {Compacted,$0.dst}
        mul (8|M0)               r65.0<1>:f    acc0.0<1;1,0>:f   r4.0<1;1,0>:f    {Compacted,$9.dst}
        mul (8|M0)               r66.0<1>:f    acc1.0<1;1,0>:f   r5.0<1;1,0>:f    {Compacted}
        mul (8|M0)               r67.0<1>:f    acc2.0<1;1,0>:f   r6.0<1;1,0>:f    {Compacted}
        mul (8|M0)               r68.0<1>:f    acc3.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
L3328:
        join (8|M0)                          L11088                                
L3344:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r30.4<0;1,0>:ud   r2.0<0;1,0>:ud  
(W)     mov (8|M0)               r5.0<1>:ud    0xFF800000:ud                              {F@3}
(f1.0)  sel (8|M0)               r69.0<1>:f    r65.0<1;1,0>:f    0.0:f              
(f1.0)  sel (8|M0)               r70.0<1>:f    r66.0<1;1,0>:f    0.0:f              
(f1.0)  sel (8|M0)               r71.0<1>:f    r67.0<1;1,0>:f    0.0:f               {F@4}
(f1.0)  sel (8|M0)               r72.0<1>:f    r68.0<1;1,0>:f    0.0:f               {F@4}
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   (abs)r69.0<1;1,0>:f  (abs)r70.0<1;1,0>:f {Compacted,F@3}
        sel (8|M0)    (ge)f0.0   acc1.0<1>:f   (abs)r71.0<1;1,0>:f  (abs)r72.0<1;1,0>:f {Compacted,F@2}
        sel (8|M0)    (ge)f0.0   r5.0<1>:f     acc0.0<1;1,0>:f   acc1.0<1;1,0>:f  {I@1}
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
(W)     sel (4|M0)    (ge)f0.0   r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@1}
(W)     mov (2|M0)               r8.0<1>:ud    r7.2<1;1,0>:ud                   {F@1}
(W)     sel (2|M0)    (ge)f0.0   r9.0<1>:f     r7.0<1;1,0>:f     r8.0<1;1,0>:f    {I@1}
(W)     sel (1|M0)    (ge)f0.0   r30.6<1>:f    r9.0<0;1,0>:f     r9.1<0;1,0>:f    {F@1}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:f     r30.6<0;1,0>:f    0.0:f               {F@1}
(~f0.1) goto (8|M0)                          L3632                  L3632                
L3584:
(W)     math.inv (1|M0)          r2.2<1>:f     r30.6<0;1,0>:f                   {$1}
(W)     mul (1|M0)               r30.7<1>:f    r2.2<0;1,0>:f     32767.0:f               {$1.dst}
        goto (8|M0)                          L3632                  L3656                
L3632:
        join (8|M0)                          L3656                                
L3648:
(W)     mov (1|M0)               r30.7<1>:f    0.0:f                               {Compacted}
L3656:
        join (8|M0)                          L11088                                
L3672:
        cmp (8|M0)    (eq)f1.1   null<1>:w     r29.0<1;1,0>:w    2:w              
(W)     mul (1|M0)               r2.2<1>:f     r30.6<0;1,0>:f    3.051851e-05:f              
(W)     add (1|M0)               r40.2<1>:d    r28.2<0;1,0>:d    3:w              
        mul (8|M0)               acc0.0<1>:f   r69.0<1;1,0>:f    r30.7<0;1,0>:f   {Compacted,F@2}
        mul (8|M0)               acc1.0<1>:f   r70.0<1;1,0>:f    r30.7<0;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   r71.0<1;1,0>:f    r30.7<0;1,0>:f   {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        mul (8|M0)               acc3.0<1>:f   r72.0<1;1,0>:f    r30.7<0;1,0>:f   {Compacted}
(f1.1)  sel (8|M0)               r73.0<1>:f    r2.2<0;1,0>:f     r56.0<1;1,0>:f   {F@5}
(W)     sel (1|M0)    (lt)f0.0   r2.2<1>:ud    r40.2<0;1,0>:ud   r28.5<0;1,0>:ud  {A@1}
        rnde (8|M0)              r7.0<1>:f     acc0.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r9.0<1>:f     acc1.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r11.0<1>:f    acc2.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r13.0<1>:f    acc3.0<1;1,0>:f                  {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r2.2<0;1,0>:d     r2.2<0;1,0>:uw   {A@1}
        mov (8|M0)               r8.0<1>:d     r7.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r10.0<1>:d    r9.0<1;1,0>:f                    {Compacted}
(W)     mach (1|M0)              r3.0<1>:d     r2.2<0;1,0>:d     r2.1<0;1,0>:d   
        mov (8|M0)               r12.0<1>:d    r11.0<1;1,0>:f                   {Compacted,F@2}
        mov (8|M0)               r14.0<1>:d    r13.0<1;1,0>:f                   {Compacted,F@1}
        shr (8|M0)               r15.0<1>:ud   r8.0<1;1,0>:ud    8:w               {I@5}
        mov (8|M0)               r78.0<1>:b    r8.0<4;1,0>:b                   
(W)     add (1|M0)               r4.0<1>:d     r3.0<0;1,0>:d     r28.6<0;1,0>:d   {Compacted,I@5}
        shr (8|M0)               r16.0<1>:ud   r10.0<1;1,0>:ud   8:w              
        shr (8|M0)               r17.0<1>:ud   r12.0<1;1,0>:ud   8:w               {I@6}
        shr (8|M0)               r18.0<1>:ud   r14.0<1;1,0>:ud   8:w               {I@6}
        mov (8|M0)               r79.0<1>:b    r10.0<4;1,0>:b                  
(W)     shl (1|M0)               r40.3<1>:d    r4.0<0;1,0>:d     2:w               {Compacted,I@5}
        mov (8|M0)               r80.0<1>:b    r12.0<4;1,0>:b                  
        mov (8|M0)               r81.0<1>:b    r14.0<4;1,0>:b                  
        mov (8|M0)               r74.0<1>:b    r15.0<4;1,0>:b                  
        mov (8|M0)               r75.0<1>:b    r16.0<4;1,0>:b                   {I@7}
(W)     mov (1|M0)               r5.0<1>:ud    r40.3<0;1,0>:ud                  {I@5}
        mov (8|M0)               r76.0<1>:b    r17.0<4;1,0>:b                  
        mov (8|M0)               r77.0<1>:b    r18.0<4;1,0>:b                  
(W)     send.ugm (1|M0)          r6       r5      null:0  a0.0        0x2240E500           {ExBSO,A@3,$2} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        mov (8|M0)               r82.0<1>:f    r6.0<1;1,0>:f                    {Compacted,$2.dst}
        mov (8|M0)               r83.0<1>:f    r7.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r84.0<1>:f    r8.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r85.0<1>:f    r9.0<1;1,0>:f                    {Compacted}
(f0.0)  goto (8|M0)                          L4528                  L4528                
L4184:
(W)     mov (1|M0)               a0.0<1>:ud    r2.5<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r3.0<1>:ud    r40.3<0;1,0>:ud                 
        mul (8|M0)               r8.0<1>:f     r82.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        mul (8|M0)               r9.0<1>:f     r83.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        mul (8|M0)               r10.0<1>:f    r84.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        mul (8|M0)               r11.0<1>:f    r85.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        math.exp (8|M0)          r12.0<1>:f    r8.0<1;1,0>:f                    {@4,$3}
        sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          r4       r3      null:0  a0.0        0x2240E500           {ExBSO,$4} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        math.exp (8|M0)          r13.0<1>:f    r9.0<1;1,0>:f                    {@3,$5}
        add (8|M0)               r12.0<1>:f    r12.0<1;1,0>:f    1.0:f               {Compacted,$3.dst}
        math.exp (8|M0)          r14.0<1>:f    r10.0<1;1,0>:f                   {@3,$6}
        add (8|M0)               r13.0<1>:f    r13.0<1;1,0>:f    1.0:f               {Compacted,$5.dst}
        math.exp (8|M0)          r15.0<1>:f    r11.0<1;1,0>:f                   {@3,$7}
        add (8|M0)               r14.0<1>:f    r14.0<1;1,0>:f    1.0:f               {Compacted,$6.dst}
        math.inv (8|M0)          r12.0<1>:f    r12.0<1;1,0>:f                   {@3,$8}
        add (8|M0)               r15.0<1>:f    r15.0<1;1,0>:f    1.0:f               {Compacted,$7.dst}
        math.inv (8|M0)          r13.0<1>:f    r13.0<1;1,0>:f                   {@3,$9}
        mul (8|M0)               acc0.0<1>:f   r82.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted,$8.dst}
        math.inv (8|M0)          r14.0<1>:f    r14.0<1;1,0>:f                   {@3,$10}
        mul (8|M0)               acc1.0<1>:f   r83.0<1;1,0>:f    r13.0<1;1,0>:f   {Compacted,$9.dst}
        math.inv (8|M0)          r15.0<1>:f    r15.0<1;1,0>:f                   {@3,$11}
        mul (8|M0)               acc2.0<1>:f   r84.0<1;1,0>:f    r14.0<1;1,0>:f   {Compacted,$10.dst}
        mul (8|M0)               acc3.0<1>:f   r85.0<1;1,0>:f    r15.0<1;1,0>:f   {Compacted,$11.dst}
        mul (8|M0)               r82.0<1>:f    acc0.0<1;1,0>:f   r4.0<1;1,0>:f    {Compacted,$4.dst}
        mul (8|M0)               r83.0<1>:f    acc1.0<1;1,0>:f   r5.0<1;1,0>:f    {Compacted}
        mul (8|M0)               r84.0<1>:f    acc2.0<1;1,0>:f   r6.0<1;1,0>:f    {Compacted}
        mul (8|M0)               r85.0<1>:f    acc3.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
L4528:
        join (8|M0)                          L11088                                
L4544:
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r40.2<0;1,0>:ud   r2.0<0;1,0>:ud  
(W)     mov (8|M0)               r5.0<1>:ud    0xFF800000:ud                              {F@3}
(f0.1)  sel (8|M0)               r86.0<1>:f    r82.0<1;1,0>:f    0.0:f              
(f0.1)  sel (8|M0)               r87.0<1>:f    r83.0<1;1,0>:f    0.0:f              
(f0.1)  sel (8|M0)               r88.0<1>:f    r84.0<1;1,0>:f    0.0:f               {F@4}
(f0.1)  sel (8|M0)               r89.0<1>:f    r85.0<1;1,0>:f    0.0:f               {F@4}
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   (abs)r86.0<1;1,0>:f  (abs)r87.0<1;1,0>:f {Compacted,F@3}
        sel (8|M0)    (ge)f0.0   acc1.0<1>:f   (abs)r88.0<1;1,0>:f  (abs)r89.0<1;1,0>:f {Compacted,F@2}
        sel (8|M0)    (ge)f0.0   r5.0<1>:f     acc0.0<1;1,0>:f   acc1.0<1;1,0>:f  {I@1}
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
(W)     sel (4|M0)    (ge)f0.0   r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@1}
(W)     mov (2|M0)               r8.0<1>:ud    r7.2<1;1,0>:ud                   {F@1}
(W)     sel (2|M0)    (ge)f0.0   r9.0<1>:f     r7.0<1;1,0>:f     r8.0<1;1,0>:f    {I@1}
(W)     sel (1|M0)    (ge)f0.0   r40.4<1>:f    r9.0<0;1,0>:f     r9.1<0;1,0>:f    {F@1}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:f     r40.4<0;1,0>:f    0.0:f               {F@1}
(~f1.0) goto (8|M0)                          L4832                  L4832                
L4784:
(W)     math.inv (1|M0)          r2.2<1>:f     r40.4<0;1,0>:f                   {$12}
(W)     mul (1|M0)               r40.5<1>:f    r2.2<0;1,0>:f     32767.0:f               {$12.dst}
        goto (8|M0)                          L4832                  L4856                
L4832:
        join (8|M0)                          L4856                                
L4848:
(W)     mov (1|M0)               r40.5<1>:f    0.0:f                               {Compacted}
L4856:
        join (8|M0)                          L11088                                
L4872:
        mul (8|M0)               acc0.0<1>:f   r86.0<1;1,0>:f    r40.5<0;1,0>:f   {Compacted,F@1}
        mul (8|M0)               acc1.0<1>:f   r87.0<1;1,0>:f    r40.5<0;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   r88.0<1;1,0>:f    r40.5<0;1,0>:f   {Compacted}
        mul (8|M0)               acc3.0<1>:f   r89.0<1;1,0>:f    r40.5<0;1,0>:f   {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        rnde (8|M0)              r7.0<1>:f     acc0.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r9.0<1>:f     acc1.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r11.0<1>:f    acc2.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r13.0<1>:f    acc3.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r19.0<1>:b    r40.0<1;1,0>:b                  
        mov (8|M0)               r8.0<1>:d     r7.0<1;1,0>:f                    {Compacted,F@4}
        mov (8|M0)               r10.0<1>:d    r9.0<1;1,0>:f                    {Compacted,F@3}
        mov (8|M0)               r12.0<1>:d    r11.0<1;1,0>:f                   {Compacted,F@2}
        mov (8|M0)               r14.0<1>:d    r13.0<1;1,0>:f                   {Compacted,F@1}
        mov (8|M0)               r19.8<1>:b    r41.0<1;1,0>:b                  
        shr (8|M0)               r15.0<1>:ud   r8.0<1;1,0>:ud    8:w               {I@5}
        shr (8|M0)               r16.0<1>:ud   r10.0<1;1,0>:ud   8:w               {I@5}
        shr (8|M0)               r17.0<1>:ud   r12.0<1;1,0>:ud   8:w               {I@5}
        shr (8|M0)               r18.0<1>:ud   r14.0<1;1,0>:ud   8:w               {I@5}
        mov (8|M0)               r19.16<1>:b   r42.0<1;1,0>:b                  
        mov (8|M0)               r19.24<1>:b   r43.0<1;1,0>:b                  
        mov (8|M0)               r20.0<1>:b    r57.0<1;1,0>:b                  
        mov (8|M0)               r20.8<1>:b    r58.0<1;1,0>:b                  
        mov (8|M0)               r20.16<1>:b   r59.0<1;1,0>:b                  
        mov (8|M0)               r20.24<1>:b   r60.0<1;1,0>:b                  
        mov (8|M0)               r21.0<1>:b    r74.0<1;1,0>:b                  
        mov (8|M0)               r21.8<1>:b    r75.0<1;1,0>:b                  
        mov (8|M0)               r21.16<1>:b   r76.0<1;1,0>:b                  
        mov (8|M0)               r21.24<1>:b   r77.0<1;1,0>:b                  
(W)     mov (1|M0)               r3.0<1>:ud    r28.4<0;1,0>:ud                 
        mov (8|M0)               r22.0<1>:b    r15.0<4;1,0>:b                  
        mov (8|M0)               r22.8<1>:b    r16.0<4;1,0>:b                  
        mov (8|M0)               r22.16<1>:b   r17.0<4;1,0>:b                  
        mov (8|M0)               r22.24<1>:b   r18.0<4;1,0>:b                  
        mov (8|M0)               r23.0<1>:b    r44.0<1;1,0>:b                  
        mov (8|M0)               r23.8<1>:b    r45.0<1;1,0>:b                  
        mov (8|M0)               r23.16<1>:b   r46.0<1;1,0>:b                  
        mov (8|M0)               r23.24<1>:b   r47.0<1;1,0>:b                  
(W)     send.ugm (1|M0)          null     r3      r19:4   a0.0        0x2200D704           {ExBSO,A@5,$13} // wr:1+4, rd:0; store.ugm.d64x16t.a32.bss[a0.0]
        mov (8|M0)               r24.0<1>:b    r61.0<1;1,0>:b                  
        mov (8|M0)               r24.8<1>:b    r62.0<1;1,0>:b                  
        mov (8|M0)               r24.16<1>:b   r63.0<1;1,0>:b                  
        mov (8|M0)               r24.24<1>:b   r64.0<1;1,0>:b                  
        mov (8|M0)               r25.0<1>:b    r78.0<1;1,0>:b                  
        mov (8|M0)               r25.8<1>:b    r79.0<1;1,0>:b                  
        mov (8|M0)               r25.16<1>:b   r80.0<1;1,0>:b                  
        mov (8|M0)               r25.24<1>:b   r81.0<1;1,0>:b                  
        mov (8|M0)               r26.0<1>:b    r8.0<4;1,0>:b                   
        mov (8|M0)               r26.8<1>:b    r10.0<4;1,0>:b                  
        mov (8|M0)               r26.16<1>:b   r12.0<4;1,0>:b                  
        mov (8|M0)               r26.24<1>:b   r14.0<4;1,0>:b                  
(W)     mov (1|M0)               r3.0<1>:ud    r28.7<0;1,0>:ud                  {$13.src}
        cmp (8|M0)    (eq)f0.1   null<1>:w     r29.0<1;1,0>:w    3:w              
(W)     mul (1|M0)               r2.2<1>:f     r40.4<0;1,0>:f    3.051851e-05:f              
(W)     add (1|M0)               r40.6<1>:d    r28.2<0;1,0>:d    4:w              
(W)     send.ugm (1|M0)          null     r3      r23:4   a0.0        0x2200D704           {ExBSO,A@3,$14} // wr:1+4, rd:0; store.ugm.d64x16t.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
(f0.1)  sel (8|M0)               r90.0<1>:f    r2.2<0;1,0>:f     r73.0<1;1,0>:f   {F@1}
(W)     sel (1|M0)    (lt)f0.0   r2.2<1>:ud    r40.6<0;1,0>:ud   r28.5<0;1,0>:ud  {A@1}
(W)     mul (1|M0)               acc0.0<1>:d   r2.2<0;1,0>:d     r2.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:d     r2.2<0;1,0>:d     r2.1<0;1,0>:d   
(W)     add (1|M0)               r5.0<1>:d     r4.0<0;1,0>:d     r28.6<0;1,0>:d   {Compacted,I@1}
(W)     shl (1|M0)               r40.7<1>:d    r5.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     mov (1|M0)               r6.0<1>:ud    r40.7<0;1,0>:ud                  {I@1}
(W)     send.ugm (1|M0)          r7       r6      null:0  a0.0        0x2240E500           {ExBSO,A@1,$15} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        mov (8|M0)               r91.0<1>:f    r7.0<1;1,0>:f                    {Compacted,$15.dst}
        mov (8|M0)               r92.0<1>:f    r8.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r93.0<1>:f    r9.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r94.0<1>:f    r10.0<1;1,0>:f                   {Compacted}
(f0.0)  goto (8|M0)                          L6192                  L6192                
L5848:
(W)     mov (1|M0)               a0.0<1>:ud    r2.5<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r3.0<1>:ud    r40.7<0;1,0>:ud                  {$14.src}
        mul (8|M0)               r8.0<1>:f     r91.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        mul (8|M0)               r9.0<1>:f     r92.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        mul (8|M0)               r10.0<1>:f    r93.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        mul (8|M0)               r11.0<1>:f    r94.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        math.exp (8|M0)          r12.0<1>:f    r8.0<1;1,0>:f                    {@4,$0}
        sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          r4       r3      null:0  a0.0        0x2240E500           {ExBSO,$1} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        math.exp (8|M0)          r13.0<1>:f    r9.0<1;1,0>:f                    {@3,$2}
        add (8|M0)               r12.0<1>:f    r12.0<1;1,0>:f    1.0:f               {Compacted,$0.dst}
        math.exp (8|M0)          r14.0<1>:f    r10.0<1;1,0>:f                   {@3,$3}
        add (8|M0)               r13.0<1>:f    r13.0<1;1,0>:f    1.0:f               {Compacted,$2.dst}
        math.exp (8|M0)          r15.0<1>:f    r11.0<1;1,0>:f                   {@3,$4}
        add (8|M0)               r14.0<1>:f    r14.0<1;1,0>:f    1.0:f               {Compacted,$3.dst}
        math.inv (8|M0)          r12.0<1>:f    r12.0<1;1,0>:f                   {@3,$5}
        add (8|M0)               r15.0<1>:f    r15.0<1;1,0>:f    1.0:f               {Compacted,$4.dst}
        math.inv (8|M0)          r13.0<1>:f    r13.0<1;1,0>:f                   {@3,$6}
        mul (8|M0)               acc0.0<1>:f   r91.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted,$5.dst}
        math.inv (8|M0)          r14.0<1>:f    r14.0<1;1,0>:f                   {@3,$7}
        mul (8|M0)               acc1.0<1>:f   r92.0<1;1,0>:f    r13.0<1;1,0>:f   {Compacted,$6.dst}
        math.inv (8|M0)          r15.0<1>:f    r15.0<1;1,0>:f                   {@3,$8}
        mul (8|M0)               acc2.0<1>:f   r93.0<1;1,0>:f    r14.0<1;1,0>:f   {Compacted,$7.dst}
        mul (8|M0)               acc3.0<1>:f   r94.0<1;1,0>:f    r15.0<1;1,0>:f   {Compacted,$8.dst}
        mul (8|M0)               r91.0<1>:f    acc0.0<1;1,0>:f   r4.0<1;1,0>:f    {Compacted,$1.dst}
        mul (8|M0)               r92.0<1>:f    acc1.0<1;1,0>:f   r5.0<1;1,0>:f    {Compacted}
        mul (8|M0)               r93.0<1>:f    acc2.0<1;1,0>:f   r6.0<1;1,0>:f    {Compacted}
        mul (8|M0)               r94.0<1>:f    acc3.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
L6192:
        join (8|M0)                          L11088                                
L6208:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r40.6<0;1,0>:ud   r2.0<0;1,0>:ud  
(W)     mov (8|M0)               r5.0<1>:ud    0xFF800000:ud                              {F@3}
(f1.1)  sel (8|M0)               r95.0<1>:f    r91.0<1;1,0>:f    0.0:f              
(f1.1)  sel (8|M0)               r96.0<1>:f    r92.0<1;1,0>:f    0.0:f              
(f1.1)  sel (8|M0)               r97.0<1>:f    r93.0<1;1,0>:f    0.0:f               {F@4}
(f1.1)  sel (8|M0)               r98.0<1>:f    r94.0<1;1,0>:f    0.0:f               {F@4}
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   (abs)r95.0<1;1,0>:f  (abs)r96.0<1;1,0>:f {Compacted,F@3}
        sel (8|M0)    (ge)f0.0   acc1.0<1>:f   (abs)r97.0<1;1,0>:f  (abs)r98.0<1;1,0>:f {Compacted,F@2}
        sel (8|M0)    (ge)f0.0   r5.0<1>:f     acc0.0<1;1,0>:f   acc1.0<1;1,0>:f  {I@1}
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
(W)     sel (4|M0)    (ge)f0.0   r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@1}
(W)     mov (2|M0)               r8.0<1>:ud    r7.2<1;1,0>:ud                   {F@1}
(W)     sel (2|M0)    (ge)f0.0   r9.0<1>:f     r7.0<1;1,0>:f     r8.0<1;1,0>:f    {I@1}
(W)     sel (1|M0)    (ge)f0.0   r41.2<1>:f    r9.0<0;1,0>:f     r9.1<0;1,0>:f    {F@1}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:f     r41.2<0;1,0>:f    0.0:f               {F@1}
(~f1.1) goto (8|M0)                          L6496                  L6496                
L6448:
(W)     math.inv (1|M0)          r2.2<1>:f     r41.2<0;1,0>:f                   {$9}
(W)     mul (1|M0)               r41.3<1>:f    r2.2<0;1,0>:f     32767.0:f               {$9.dst}
        goto (8|M0)                          L6496                  L6520                
L6496:
        join (8|M0)                          L6520                                
L6512:
(W)     mov (1|M0)               r41.3<1>:f    0.0:f                               {Compacted}
L6520:
        join (8|M0)                          L11088                                
L6536:
        cmp (8|M0)    (eq)f1.0   null<1>:w     r29.0<1;1,0>:w    4:w              
(W)     mul (1|M0)               r2.2<1>:f     r41.2<0;1,0>:f    3.051851e-05:f              
(W)     add (1|M0)               r41.4<1>:d    r28.2<0;1,0>:d    5:w              
        mul (8|M0)               acc0.0<1>:f   r95.0<1;1,0>:f    r41.3<0;1,0>:f   {Compacted,F@2}
        mul (8|M0)               acc1.0<1>:f   r96.0<1;1,0>:f    r41.3<0;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   r97.0<1;1,0>:f    r41.3<0;1,0>:f   {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        mul (8|M0)               acc3.0<1>:f   r98.0<1;1,0>:f    r41.3<0;1,0>:f   {Compacted}
(f1.0)  sel (8|M0)               r99.0<1>:f    r2.2<0;1,0>:f     r90.0<1;1,0>:f   {F@5}
(W)     sel (1|M0)    (lt)f0.0   r2.2<1>:ud    r41.4<0;1,0>:ud   r28.5<0;1,0>:ud  {A@1}
        rnde (8|M0)              r7.0<1>:f     acc0.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r9.0<1>:f     acc1.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r11.0<1>:f    acc2.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r13.0<1>:f    acc3.0<1;1,0>:f                  {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r2.2<0;1,0>:d     r2.2<0;1,0>:uw   {A@1}
        mov (8|M0)               r8.0<1>:d     r7.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r10.0<1>:d    r9.0<1;1,0>:f                    {Compacted}
(W)     mach (1|M0)              r3.0<1>:d     r2.2<0;1,0>:d     r2.1<0;1,0>:d    {$14.src}
        mov (8|M0)               r12.0<1>:d    r11.0<1;1,0>:f                   {Compacted,F@2}
        mov (8|M0)               r14.0<1>:d    r13.0<1;1,0>:f                   {Compacted,F@1}
        shr (8|M0)               r15.0<1>:ud   r8.0<1;1,0>:ud    8:w               {I@5}
        mov (8|M0)               r104.0<1>:b   r8.0<4;1,0>:b                   
(W)     add (1|M0)               r4.0<1>:d     r3.0<0;1,0>:d     r28.6<0;1,0>:d   {Compacted,I@5}
        shr (8|M0)               r16.0<1>:ud   r10.0<1;1,0>:ud   8:w              
        shr (8|M0)               r17.0<1>:ud   r12.0<1;1,0>:ud   8:w               {I@6}
        shr (8|M0)               r18.0<1>:ud   r14.0<1;1,0>:ud   8:w               {I@6}
        mov (8|M0)               r105.0<1>:b   r10.0<4;1,0>:b                  
(W)     shl (1|M0)               r41.5<1>:d    r4.0<0;1,0>:d     2:w               {Compacted,I@5}
        mov (8|M0)               r106.0<1>:b   r12.0<4;1,0>:b                  
        mov (8|M0)               r107.0<1>:b   r14.0<4;1,0>:b                  
        mov (8|M0)               r100.0<1>:b   r15.0<4;1,0>:b                  
        mov (8|M0)               r101.0<1>:b   r16.0<4;1,0>:b                   {I@7}
(W)     mov (1|M0)               r5.0<1>:ud    r41.5<0;1,0>:ud                  {I@5}
        mov (8|M0)               r102.0<1>:b   r17.0<4;1,0>:b                  
        mov (8|M0)               r103.0<1>:b   r18.0<4;1,0>:b                  
(W)     send.ugm (1|M0)          r6       r5      null:0  a0.0        0x2240E500           {ExBSO,A@3,$10} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        mov (8|M0)               r108.0<1>:f   r6.0<1;1,0>:f                    {Compacted,$10.dst}
        mov (8|M0)               r109.0<1>:f   r7.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r110.0<1>:f   r8.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r111.0<1>:f   r9.0<1;1,0>:f                    {Compacted}
(f0.0)  goto (8|M0)                          L7392                  L7392                
L7048:
(W)     mov (1|M0)               a0.0<1>:ud    r2.5<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r3.0<1>:ud    r41.5<0;1,0>:ud                 
        mul (8|M0)               r8.0<1>:f     r108.0<1;1,0>:f   -1.442695e+00:f               {F@4}
        mul (8|M0)               r9.0<1>:f     r109.0<1;1,0>:f   -1.442695e+00:f               {F@4}
        mul (8|M0)               r10.0<1>:f    r110.0<1;1,0>:f   -1.442695e+00:f               {F@4}
        mul (8|M0)               r11.0<1>:f    r111.0<1;1,0>:f   -1.442695e+00:f               {F@4}
        math.exp (8|M0)          r12.0<1>:f    r8.0<1;1,0>:f                    {@4,$11}
        sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          r4       r3      null:0  a0.0        0x2240E500           {ExBSO,$12} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        math.exp (8|M0)          r13.0<1>:f    r9.0<1;1,0>:f                    {@3,$13}
        add (8|M0)               r12.0<1>:f    r12.0<1;1,0>:f    1.0:f               {Compacted,$11.dst}
        math.exp (8|M0)          r14.0<1>:f    r10.0<1;1,0>:f                   {@3,$14}
        add (8|M0)               r13.0<1>:f    r13.0<1;1,0>:f    1.0:f               {Compacted,$13.dst}
        math.exp (8|M0)          r15.0<1>:f    r11.0<1;1,0>:f                   {@3,$15}
        add (8|M0)               r14.0<1>:f    r14.0<1;1,0>:f    1.0:f               {Compacted,$14.dst}
        math.inv (8|M0)          r12.0<1>:f    r12.0<1;1,0>:f                   {@3,$0}
        add (8|M0)               r15.0<1>:f    r15.0<1;1,0>:f    1.0:f               {Compacted,$15.dst}
        math.inv (8|M0)          r13.0<1>:f    r13.0<1;1,0>:f                   {@3,$1}
        mul (8|M0)               acc0.0<1>:f   r108.0<1;1,0>:f   r12.0<1;1,0>:f   {Compacted,$0.dst}
        math.inv (8|M0)          r14.0<1>:f    r14.0<1;1,0>:f                   {@3,$2}
        mul (8|M0)               acc1.0<1>:f   r109.0<1;1,0>:f   r13.0<1;1,0>:f   {Compacted,$1.dst}
        math.inv (8|M0)          r15.0<1>:f    r15.0<1;1,0>:f                   {@3,$3}
        mul (8|M0)               acc2.0<1>:f   r110.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted,$2.dst}
        mul (8|M0)               acc3.0<1>:f   r111.0<1;1,0>:f   r15.0<1;1,0>:f   {Compacted,$3.dst}
        mul (8|M0)               r108.0<1>:f   acc0.0<1;1,0>:f   r4.0<1;1,0>:f    {Compacted,$12.dst}
        mul (8|M0)               r109.0<1>:f   acc1.0<1;1,0>:f   r5.0<1;1,0>:f    {Compacted}
        mul (8|M0)               r110.0<1>:f   acc2.0<1;1,0>:f   r6.0<1;1,0>:f    {Compacted}
        mul (8|M0)               r111.0<1>:f   acc3.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
L7392:
        join (8|M0)                          L11088                                
L7408:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r41.4<0;1,0>:ud   r2.0<0;1,0>:ud  
(W)     mov (8|M0)               r5.0<1>:ud    0xFF800000:ud                              {F@3}
(f1.0)  sel (8|M0)               r112.0<1>:f   r108.0<1;1,0>:f   0.0:f              
(f1.0)  sel (8|M0)               r113.0<1>:f   r109.0<1;1,0>:f   0.0:f              
(f1.0)  sel (8|M0)               r114.0<1>:f   r110.0<1;1,0>:f   0.0:f               {F@4}
(f1.0)  sel (8|M0)               r115.0<1>:f   r111.0<1;1,0>:f   0.0:f               {F@4}
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   (abs)r112.0<1;1,0>:f  (abs)r113.0<1;1,0>:f {Compacted,F@3}
        sel (8|M0)    (ge)f0.0   acc1.0<1>:f   (abs)r114.0<1;1,0>:f  (abs)r115.0<1;1,0>:f {Compacted,F@2}
        sel (8|M0)    (ge)f0.0   r5.0<1>:f     acc0.0<1;1,0>:f   acc1.0<1;1,0>:f  {I@1}
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
(W)     sel (4|M0)    (ge)f0.0   r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@1}
(W)     mov (2|M0)               r8.0<1>:ud    r7.2<1;1,0>:ud                   {F@1}
(W)     sel (2|M0)    (ge)f0.0   r9.0<1>:f     r7.0<1;1,0>:f     r8.0<1;1,0>:f    {I@1}
(W)     sel (1|M0)    (ge)f0.0   r41.6<1>:f    r9.0<0;1,0>:f     r9.1<0;1,0>:f    {F@1}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:f     r41.6<0;1,0>:f    0.0:f               {F@1}
(~f0.1) goto (8|M0)                          L7696                  L7696                
L7648:
(W)     math.inv (1|M0)          r2.2<1>:f     r41.6<0;1,0>:f                   {$4}
(W)     mul (1|M0)               r41.7<1>:f    r2.2<0;1,0>:f     32767.0:f               {$4.dst}
        goto (8|M0)                          L7696                  L7720                
L7696:
        join (8|M0)                          L7720                                
L7712:
(W)     mov (1|M0)               r41.7<1>:f    0.0:f                               {Compacted}
L7720:
        join (8|M0)                          L11088                                
L7736:
        cmp (8|M0)    (eq)f1.1   null<1>:w     r29.0<1;1,0>:w    5:w              
(W)     mul (1|M0)               r2.2<1>:f     r41.6<0;1,0>:f    3.051851e-05:f              
(W)     add (1|M0)               r42.2<1>:d    r28.2<0;1,0>:d    6:w              
        mul (8|M0)               acc0.0<1>:f   r112.0<1;1,0>:f   r41.7<0;1,0>:f   {Compacted,F@2}
        mul (8|M0)               acc1.0<1>:f   r113.0<1;1,0>:f   r41.7<0;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   r114.0<1;1,0>:f   r41.7<0;1,0>:f   {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        mul (8|M0)               acc3.0<1>:f   r115.0<1;1,0>:f   r41.7<0;1,0>:f   {Compacted}
(f1.1)  sel (8|M0)               r116.0<1>:f   r2.2<0;1,0>:f     r99.0<1;1,0>:f   {F@5}
(W)     sel (1|M0)    (lt)f0.0   r2.2<1>:ud    r42.2<0;1,0>:ud   r28.5<0;1,0>:ud  {A@1}
        rnde (8|M0)              r7.0<1>:f     acc0.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r9.0<1>:f     acc1.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r11.0<1>:f    acc2.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r13.0<1>:f    acc3.0<1;1,0>:f                  {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r2.2<0;1,0>:d     r2.2<0;1,0>:uw   {A@1}
        mov (8|M0)               r8.0<1>:d     r7.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r10.0<1>:d    r9.0<1;1,0>:f                    {Compacted}
(W)     mach (1|M0)              r3.0<1>:d     r2.2<0;1,0>:d     r2.1<0;1,0>:d   
        mov (8|M0)               r12.0<1>:d    r11.0<1;1,0>:f                   {Compacted,F@2}
        mov (8|M0)               r14.0<1>:d    r13.0<1;1,0>:f                   {Compacted,F@1}
        shr (8|M0)               r15.0<1>:ud   r8.0<1;1,0>:ud    8:w               {I@5}
        mov (8|M0)               r121.0<1>:b   r8.0<4;1,0>:b                   
(W)     add (1|M0)               r4.0<1>:d     r3.0<0;1,0>:d     r28.6<0;1,0>:d   {Compacted,I@5}
        shr (8|M0)               r16.0<1>:ud   r10.0<1;1,0>:ud   8:w              
        shr (8|M0)               r17.0<1>:ud   r12.0<1;1,0>:ud   8:w               {I@6}
        shr (8|M0)               r18.0<1>:ud   r14.0<1;1,0>:ud   8:w               {I@6}
        mov (8|M0)               r122.0<1>:b   r10.0<4;1,0>:b                  
(W)     shl (1|M0)               r42.3<1>:d    r4.0<0;1,0>:d     2:w               {Compacted,I@5}
        mov (8|M0)               r123.0<1>:b   r12.0<4;1,0>:b                  
        mov (8|M0)               r124.0<1>:b   r14.0<4;1,0>:b                  
        mov (8|M0)               r117.0<1>:b   r15.0<4;1,0>:b                  
        mov (8|M0)               r118.0<1>:b   r16.0<4;1,0>:b                   {I@7}
(W)     mov (1|M0)               r5.0<1>:ud    r42.3<0;1,0>:ud                  {I@5}
        mov (8|M0)               r119.0<1>:b   r17.0<4;1,0>:b                  
        mov (8|M0)               r120.0<1>:b   r18.0<4;1,0>:b                  
(W)     send.ugm (1|M0)          r6       r5      null:0  a0.0        0x2240E500           {ExBSO,A@3,$5} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        mov (8|M0)               r125.0<1>:f   r6.0<1;1,0>:f                    {Compacted,$5.dst}
        mov (8|M0)               r126.0<1>:f   r7.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r127.0<1>:f   r8.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r128.0<1>:f   r9.0<1;1,0>:f                    {Compacted}
(f0.0)  goto (8|M0)                          L8592                  L8592                
L8248:
(W)     mov (1|M0)               a0.0<1>:ud    r2.5<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r3.0<1>:ud    r42.3<0;1,0>:ud                 
        mul (8|M0)               r8.0<1>:f     r125.0<1;1,0>:f   -1.442695e+00:f               {F@4}
        mul (8|M0)               r9.0<1>:f     r126.0<1;1,0>:f   -1.442695e+00:f               {F@4}
        mul (8|M0)               r10.0<1>:f    r127.0<1;1,0>:f   -1.442695e+00:f               {F@4}
        mul (8|M0)               r11.0<1>:f    r128.0<1;1,0>:f   -1.442695e+00:f               {F@4}
        math.exp (8|M0)          r12.0<1>:f    r8.0<1;1,0>:f                    {@4,$6}
        sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          r4       r3      null:0  a0.0        0x2240E500           {ExBSO,$7} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        math.exp (8|M0)          r13.0<1>:f    r9.0<1;1,0>:f                    {@3,$8}
        add (8|M0)               r12.0<1>:f    r12.0<1;1,0>:f    1.0:f               {Compacted,$6.dst}
        math.exp (8|M0)          r14.0<1>:f    r10.0<1;1,0>:f                   {@3,$9}
        add (8|M0)               r13.0<1>:f    r13.0<1;1,0>:f    1.0:f               {Compacted,$8.dst}
        math.exp (8|M0)          r15.0<1>:f    r11.0<1;1,0>:f                   {@3,$10}
        add (8|M0)               r14.0<1>:f    r14.0<1;1,0>:f    1.0:f               {Compacted,$9.dst}
        math.inv (8|M0)          r12.0<1>:f    r12.0<1;1,0>:f                   {@3,$11}
        add (8|M0)               r15.0<1>:f    r15.0<1;1,0>:f    1.0:f               {Compacted,$10.dst}
        math.inv (8|M0)          r13.0<1>:f    r13.0<1;1,0>:f                   {@3,$12}
        mul (8|M0)               acc0.0<1>:f   r125.0<1;1,0>:f   r12.0<1;1,0>:f   {Compacted,$11.dst}
        math.inv (8|M0)          r14.0<1>:f    r14.0<1;1,0>:f                   {@3,$13}
        mul (8|M0)               acc1.0<1>:f   r126.0<1;1,0>:f   r13.0<1;1,0>:f   {Compacted,$12.dst}
        math.inv (8|M0)          r15.0<1>:f    r15.0<1;1,0>:f                   {@3,$14}
        mul (8|M0)               acc2.0<1>:f   r127.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted,$13.dst}
        mul (8|M0)               acc3.0<1>:f   r128.0<1;1,0>:f   r15.0<1;1,0>:f   {Compacted,$14.dst}
        mul (8|M0)               r125.0<1>:f   acc0.0<1;1,0>:f   r4.0<1;1,0>:f    {Compacted,$7.dst}
        mul (8|M0)               r126.0<1>:f   acc1.0<1;1,0>:f   r5.0<1;1,0>:f    {Compacted}
        mul (8|M0)               r127.0<1>:f   acc2.0<1;1,0>:f   r6.0<1;1,0>:f    {Compacted}
        mul (8|M0)               r128.0<1>:f   acc3.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
L8592:
        join (8|M0)                          L11088                                
L8608:
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r42.2<0;1,0>:ud   r2.0<0;1,0>:ud  
(W)     mov (8|M0)               r5.0<1>:ud    0xFF800000:ud                              {F@3}
(f0.1)  sel (8|M0)               r129.0<1>:f   r125.0<1;1,0>:f   0.0:f              
(f0.1)  sel (8|M0)               r130.0<1>:f   r126.0<1;1,0>:f   0.0:f              
(f0.1)  sel (8|M0)               r131.0<1>:f   r127.0<1;1,0>:f   0.0:f               {F@4}
(f0.1)  sel (8|M0)               r132.0<1>:f   r128.0<1;1,0>:f   0.0:f               {F@4}
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   (abs)r129.0<1;1,0>:f  (abs)r130.0<1;1,0>:f {Compacted,F@3}
        sel (8|M0)    (ge)f0.0   acc1.0<1>:f   (abs)r131.0<1;1,0>:f  (abs)r132.0<1;1,0>:f {Compacted,F@2}
        sel (8|M0)    (ge)f0.0   r5.0<1>:f     acc0.0<1;1,0>:f   acc1.0<1;1,0>:f  {I@1}
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
(W)     sel (4|M0)    (ge)f0.0   r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@1}
(W)     mov (2|M0)               r8.0<1>:ud    r7.2<1;1,0>:ud                   {F@1}
(W)     sel (2|M0)    (ge)f0.0   r9.0<1>:f     r7.0<1;1,0>:f     r8.0<1;1,0>:f    {I@1}
(W)     sel (1|M0)    (ge)f0.0   r42.4<1>:f    r9.0<0;1,0>:f     r9.1<0;1,0>:f    {F@1}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:f     r42.4<0;1,0>:f    0.0:f               {F@1}
(~f1.0) goto (8|M0)                          L8896                  L8896                
L8848:
(W)     math.inv (1|M0)          r2.2<1>:f     r42.4<0;1,0>:f                   {$15}
(W)     mul (1|M0)               r42.5<1>:f    r2.2<0;1,0>:f     32767.0:f               {$15.dst}
        goto (8|M0)                          L8896                  L8920                
L8896:
        join (8|M0)                          L8920                                
L8912:
(W)     mov (1|M0)               r42.5<1>:f    0.0:f                               {Compacted}
L8920:
        join (8|M0)                          L11088                                
L8936:
        cmp (8|M0)    (eq)f0.1   null<1>:w     r29.0<1;1,0>:w    6:w              
(W)     mul (1|M0)               r2.2<1>:f     r42.4<0;1,0>:f    3.051851e-05:f              
(W)     add (1|M0)               r42.6<1>:d    r28.2<0;1,0>:d    7:w              
        mul (8|M0)               acc0.0<1>:f   r129.0<1;1,0>:f   r42.5<0;1,0>:f   {Compacted,F@2}
        mul (8|M0)               acc1.0<1>:f   r130.0<1;1,0>:f   r42.5<0;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   r131.0<1;1,0>:f   r42.5<0;1,0>:f   {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        mul (8|M0)               acc3.0<1>:f   r132.0<1;1,0>:f   r42.5<0;1,0>:f   {Compacted}
(f0.1)  sel (8|M0)               r133.0<1>:f   r2.2<0;1,0>:f     r116.0<1;1,0>:f  {F@5}
(W)     sel (1|M0)    (lt)f0.0   r2.2<1>:ud    r42.6<0;1,0>:ud   r28.5<0;1,0>:ud  {A@1}
        rnde (8|M0)              r7.0<1>:f     acc0.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r9.0<1>:f     acc1.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r11.0<1>:f    acc2.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r13.0<1>:f    acc3.0<1;1,0>:f                  {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r2.2<0;1,0>:d     r2.2<0;1,0>:uw   {A@1}
        mov (8|M0)               r8.0<1>:d     r7.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r10.0<1>:d    r9.0<1;1,0>:f                    {Compacted}
(W)     mach (1|M0)              r3.0<1>:d     r2.2<0;1,0>:d     r2.1<0;1,0>:d   
        mov (8|M0)               r12.0<1>:d    r11.0<1;1,0>:f                   {Compacted,F@2}
        mov (8|M0)               r14.0<1>:d    r13.0<1;1,0>:f                   {Compacted,F@1}
        shr (8|M0)               r15.0<1>:ud   r8.0<1;1,0>:ud    8:w               {I@5}
        mov (8|M0)               r138.0<1>:b   r8.0<4;1,0>:b                   
(W)     add (1|M0)               r4.0<1>:d     r3.0<0;1,0>:d     r28.6<0;1,0>:d   {Compacted,I@5}
        shr (8|M0)               r16.0<1>:ud   r10.0<1;1,0>:ud   8:w              
        shr (8|M0)               r17.0<1>:ud   r12.0<1;1,0>:ud   8:w               {I@6}
        shr (8|M0)               r18.0<1>:ud   r14.0<1;1,0>:ud   8:w               {I@6}
        mov (8|M0)               r139.0<1>:b   r10.0<4;1,0>:b                  
(W)     shl (1|M0)               r42.7<1>:d    r4.0<0;1,0>:d     2:w               {Compacted,I@5}
        mov (8|M0)               r140.0<1>:b   r12.0<4;1,0>:b                  
        mov (8|M0)               r141.0<1>:b   r14.0<4;1,0>:b                  
        mov (8|M0)               r134.0<1>:b   r15.0<4;1,0>:b                  
        mov (8|M0)               r135.0<1>:b   r16.0<4;1,0>:b                   {I@7}
(W)     mov (1|M0)               r5.0<1>:ud    r42.7<0;1,0>:ud                  {I@5}
        mov (8|M0)               r136.0<1>:b   r17.0<4;1,0>:b                  
        mov (8|M0)               r137.0<1>:b   r18.0<4;1,0>:b                  
(W)     send.ugm (1|M0)          r6       r5      null:0  a0.0        0x2240E500           {ExBSO,A@3,$0} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        mov (8|M0)               r142.0<1>:f   r6.0<1;1,0>:f                    {Compacted,$0.dst}
        mov (8|M0)               r143.0<1>:f   r7.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r144.0<1>:f   r8.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r145.0<1>:f   r9.0<1;1,0>:f                    {Compacted}
(f0.0)  goto (8|M0)                          L9792                  L9792                
L9448:
(W)     mov (1|M0)               a0.0<1>:ud    r2.5<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r3.0<1>:ud    r42.7<0;1,0>:ud                 
        mul (8|M0)               r8.0<1>:f     r142.0<1;1,0>:f   -1.442695e+00:f               {F@4}
        mul (8|M0)               r9.0<1>:f     r143.0<1;1,0>:f   -1.442695e+00:f               {F@4}
        mul (8|M0)               r10.0<1>:f    r144.0<1;1,0>:f   -1.442695e+00:f               {F@4}
        mul (8|M0)               r11.0<1>:f    r145.0<1;1,0>:f   -1.442695e+00:f               {F@4}
        math.exp (8|M0)          r12.0<1>:f    r8.0<1;1,0>:f                    {@4,$1}
        sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          r4       r3      null:0  a0.0        0x2240E500           {ExBSO,$2} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        math.exp (8|M0)          r13.0<1>:f    r9.0<1;1,0>:f                    {@3,$3}
        add (8|M0)               r12.0<1>:f    r12.0<1;1,0>:f    1.0:f               {Compacted,$1.dst}
        math.exp (8|M0)          r14.0<1>:f    r10.0<1;1,0>:f                   {@3,$4}
        add (8|M0)               r13.0<1>:f    r13.0<1;1,0>:f    1.0:f               {Compacted,$3.dst}
        math.exp (8|M0)          r15.0<1>:f    r11.0<1;1,0>:f                   {@3,$5}
        add (8|M0)               r14.0<1>:f    r14.0<1;1,0>:f    1.0:f               {Compacted,$4.dst}
        math.inv (8|M0)          r12.0<1>:f    r12.0<1;1,0>:f                   {@3,$6}
        add (8|M0)               r15.0<1>:f    r15.0<1;1,0>:f    1.0:f               {Compacted,$5.dst}
        math.inv (8|M0)          r13.0<1>:f    r13.0<1;1,0>:f                   {@3,$7}
        mul (8|M0)               acc0.0<1>:f   r142.0<1;1,0>:f   r12.0<1;1,0>:f   {Compacted,$6.dst}
        math.inv (8|M0)          r14.0<1>:f    r14.0<1;1,0>:f                   {@3,$8}
        mul (8|M0)               acc1.0<1>:f   r143.0<1;1,0>:f   r13.0<1;1,0>:f   {Compacted,$7.dst}
        math.inv (8|M0)          r15.0<1>:f    r15.0<1;1,0>:f                   {@3,$9}
        mul (8|M0)               acc2.0<1>:f   r144.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted,$8.dst}
        mul (8|M0)               acc3.0<1>:f   r145.0<1;1,0>:f   r15.0<1;1,0>:f   {Compacted,$9.dst}
        mul (8|M0)               r142.0<1>:f   acc0.0<1;1,0>:f   r4.0<1;1,0>:f    {Compacted,$2.dst}
        mul (8|M0)               r143.0<1>:f   acc1.0<1;1,0>:f   r5.0<1;1,0>:f    {Compacted}
        mul (8|M0)               r144.0<1>:f   acc2.0<1;1,0>:f   r6.0<1;1,0>:f    {Compacted}
        mul (8|M0)               r145.0<1>:f   acc3.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
L9792:
        join (8|M0)                          L11088                                
L9808:
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r42.6<0;1,0>:ud   r2.0<0;1,0>:ud  
(W)     mov (8|M0)               r5.0<1>:ud    0xFF800000:ud                              {F@3}
(f0.0)  sel (8|M0)               r146.0<1>:f   r142.0<1;1,0>:f   0.0:f              
(f0.0)  sel (8|M0)               r147.0<1>:f   r143.0<1;1,0>:f   0.0:f              
(f0.0)  sel (8|M0)               r148.0<1>:f   r144.0<1;1,0>:f   0.0:f               {F@4}
(f0.0)  sel (8|M0)               r149.0<1>:f   r145.0<1;1,0>:f   0.0:f               {F@4}
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   (abs)r146.0<1;1,0>:f  (abs)r147.0<1;1,0>:f {Compacted,F@3}
        sel (8|M0)    (ge)f0.0   acc1.0<1>:f   (abs)r148.0<1;1,0>:f  (abs)r149.0<1;1,0>:f {Compacted,F@2}
        sel (8|M0)    (ge)f0.0   r5.0<1>:f     acc0.0<1;1,0>:f   acc1.0<1;1,0>:f  {I@1}
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
(W)     sel (4|M0)    (ge)f0.0   r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@1}
(W)     mov (2|M0)               r8.0<1>:ud    r7.2<1;1,0>:ud                   {F@1}
(W)     sel (2|M0)    (ge)f0.0   r9.0<1>:f     r7.0<1;1,0>:f     r8.0<1;1,0>:f    {I@1}
(W)     sel (1|M0)    (ge)f0.0   r43.2<1>:f    r9.0<0;1,0>:f     r9.1<0;1,0>:f    {F@1}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:f     r43.2<0;1,0>:f    0.0:f               {F@1}
(~f1.1) goto (8|M0)                          L10096                  L10096                
L10048:
(W)     math.inv (1|M0)          r2.1<1>:f     r43.2<0;1,0>:f                   {$10}
(W)     mul (1|M0)               r43.3<1>:f    r2.1<0;1,0>:f     32767.0:f               {$10.dst}
        goto (8|M0)                          L10096                  L10120                
L10096:
        join (8|M0)                          L10120                                
L10112:
(W)     mov (1|M0)               r43.3<1>:f    0.0:f                               {Compacted}
L10120:
        join (8|M0)                          L11088                                
L10136:
        mul (8|M0)               acc0.0<1>:f   r146.0<1;1,0>:f   r43.3<0;1,0>:f   {Compacted,F@1}
        mul (8|M0)               acc1.0<1>:f   r147.0<1;1,0>:f   r43.3<0;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   r148.0<1;1,0>:f   r43.3<0;1,0>:f   {Compacted}
        mul (8|M0)               acc3.0<1>:f   r149.0<1;1,0>:f   r43.3<0;1,0>:f   {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        rnde (8|M0)              r7.0<1>:f     acc0.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r9.0<1>:f     acc1.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r11.0<1>:f    acc2.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r13.0<1>:f    acc3.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r19.0<1>:b    r100.0<1;1,0>:b                 
        mov (8|M0)               r8.0<1>:d     r7.0<1;1,0>:f                    {Compacted,F@4}
        mov (8|M0)               r10.0<1>:d    r9.0<1;1,0>:f                    {Compacted,F@3}
        mov (8|M0)               r12.0<1>:d    r11.0<1;1,0>:f                   {Compacted,F@2}
        mov (8|M0)               r14.0<1>:d    r13.0<1;1,0>:f                   {Compacted,F@1}
        mov (8|M0)               r19.8<1>:b    r101.0<1;1,0>:b                 
        shr (8|M0)               r15.0<1>:ud   r8.0<1;1,0>:ud    8:w               {I@5}
        shr (8|M0)               r16.0<1>:ud   r10.0<1;1,0>:ud   8:w               {I@5}
        shr (8|M0)               r17.0<1>:ud   r12.0<1;1,0>:ud   8:w               {I@5}
        shr (8|M0)               r18.0<1>:ud   r14.0<1;1,0>:ud   8:w               {I@5}
        mov (8|M0)               r19.16<1>:b   r102.0<1;1,0>:b                 
        mov (8|M0)               r19.24<1>:b   r103.0<1;1,0>:b                 
        mov (8|M0)               r20.0<1>:b    r117.0<1;1,0>:b                 
        mov (8|M0)               r20.8<1>:b    r118.0<1;1,0>:b                 
        mov (8|M0)               r20.16<1>:b   r119.0<1;1,0>:b                 
        mov (8|M0)               r20.24<1>:b   r120.0<1;1,0>:b                 
        mov (8|M0)               r21.0<1>:b    r134.0<1;1,0>:b                 
        mov (8|M0)               r21.8<1>:b    r135.0<1;1,0>:b                 
        mov (8|M0)               r21.16<1>:b   r136.0<1;1,0>:b                 
        mov (8|M0)               r21.24<1>:b   r137.0<1;1,0>:b                 
(W)     add3 (1|M0)              r3.0<1>:d     r30.0<0;0>:d      r28.3<0;0>:d      128:w              
        mov (8|M0)               r22.0<1>:b    r15.0<4;1,0>:b                  
        mov (8|M0)               r22.8<1>:b    r16.0<4;1,0>:b                  
        mov (8|M0)               r22.16<1>:b   r17.0<4;1,0>:b                  
        mov (8|M0)               r22.24<1>:b   r18.0<4;1,0>:b                  
        mov (8|M0)               r150.0<1>:d   r29.0<1;1,0>:uw                 
        mov (8|M0)               r23.0<1>:b    r104.0<1;1,0>:b                 
        mov (8|M0)               r23.8<1>:b    r105.0<1;1,0>:b                 
        mov (8|M0)               r23.16<1>:b   r106.0<1;1,0>:b                 
(W)     send.ugm (1|M0)          null     r3      r19:4   a0.0        0x2200D704           {ExBSO,A@5,$11} // wr:1+4, rd:0; store.ugm.d64x16t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$11.src}
        add (8|M0)               r3.0<1>:d     r28.2<0;1,0>:d    r150.0<1;1,0>:d  {Compacted,I@4}
        mov (8|M0)               r23.24<1>:b   r107.0<1;1,0>:b                 
        mov (8|M0)               r24.0<1>:b    r121.0<1;1,0>:b                 
        mov (8|M0)               r24.8<1>:b    r122.0<1;1,0>:b                 
        mov (8|M0)               r24.16<1>:b   r123.0<1;1,0>:b                 
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r3.0<1;1,0>:ud    r2.0<0;1,0>:ud   {I@5}
        mov (8|M0)               r24.24<1>:b   r124.0<1;1,0>:b                 
        mov (8|M0)               r25.0<1>:b    r138.0<1;1,0>:b                 
        mov (8|M0)               r25.8<1>:b    r139.0<1;1,0>:b                 
        mov (8|M0)               r25.16<1>:b   r140.0<1;1,0>:b                 
        mov (8|M0)               r25.24<1>:b   r141.0<1;1,0>:b                 
(W)     add3 (1|M0)              r4.0<1>:d     r30.0<0;0>:d      r28.3<0;0>:d      384:w              
        mov (8|M0)               r26.0<1>:b    r8.0<4;1,0>:b                   
        mov (8|M0)               r26.8<1>:b    r10.0<4;1,0>:b                  
        mov (8|M0)               r26.16<1>:b   r12.0<4;1,0>:b                  
        mov (8|M0)               r26.24<1>:b   r14.0<4;1,0>:b                  
(W)     send.ugm (1|M0)          null     r4      r23:4   a0.0        0x2200D704           {ExBSO,A@1,$12} // wr:1+4, rd:0; store.ugm.d64x16t.a32.bss[a0.0]
(~f1.0) goto (8|M0)                          L11088                  L11088                
L10952:
(W)     mul (1|M0)               acc0.0<1>:d   r28.1<0;1,0>:d    r2.0<0;1,0>:uw   {Compacted}
        cmp (8|M0)    (eq)f0.1   null<1>:w     r29.0<1;1,0>:w    7:w              
(W)     mul (1|M0)               r2.1<1>:f     r43.2<0;1,0>:f    3.051851e-05:f              
(W)     mach (1|M0)              r4.0<1>:d     r28.1<0;1,0>:d    r2.0<0;1,0>:d    {Compacted,$12.src}
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        add3 (8|M0)              acc0.0<1>:d   r4.0<0;0>:d       r28.2<0;0>:d      r150.0<1>:d      {I@2}
(f0.1)  sel (8|M0)               r3.0<1>:f     r2.1<0;1,0>:f     r133.0<1;1,0>:f  {F@1}
        shl (8|M0)               r5.0<1>:d     acc0.0<1;1,0>:d   2:w              
        add (8|M0)               r5.0<1>:d     r2.3<0;1,0>:d     r5.0<1;1,0>:d    {Compacted,I@1}
        send.ugm (8|M0)          null     r5      r3:1    a0.0        0x22000504           {ExBSO,A@1,$13} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L11088:
        join (8|M0)                          L11104                                
L11104:
(W)     mov (8|M0)               r255.0<1>:f   r27.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r255    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L11128:
(W)     mov (16|M0)              null<1>:ud    0x5297BABB:ud                             
(W)     mov (16|M0)              null<1>:ud    0x63D67887:ud                             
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
