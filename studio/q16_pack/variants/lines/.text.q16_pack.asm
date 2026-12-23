L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r27.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     shl (1|M0)               r2.7<1>:d     r27.1<0;1,0>:d    4:w               {A@1}
(W)     shr (1|M0)               r28.3<1>:ud   r2.1<0;1,0>:ud    5:w              
(W)     add (1|M0)               r28.1<1>:d    r27.8<0;1,0>:ub   r2.7<0;1,0>:d    {I@2}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r28.1<0;1,0>:ud   r28.3<0;1,0>:ud  {I@1}
(~f1.1) goto (8|M0)                          L11024                  L11024                
L192:
(W)     mov (1|M0)               r2.7<1>:d     r27.6<0;1,0>:d                  
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r28.6<0;1,0>:uw  {Compacted}
(W)     add (1|M0)               r28.5<1>:d    r2.0<0;1,0>:d     -1:w               {Compacted}
(W)     shl (1|M0)               r28.0<1>:d    r2.7<0;1,0>:d     3:w               {Compacted,I@3}
(W)     mach (1|M0)              r3.0<1>:d     r2.0<0;1,0>:d     r28.3<0;1,0>:d   {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.7<0;1,0>:ud    r28.6<0;1,0>:uw 
(W)     shl (1|M0)               r6.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     mach (1|M0)              r5.0<1>:ud    r2.7<0;1,0>:ud    r28.3<0;1,0>:ud  {AccWrEn}
(W)     sel (1|M0)    (lt)f0.0   r3.0<1>:ud    r28.0<0;1,0>:ud   r28.5<0;1,0>:ud 
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r2.2<0;1,0>:uw   {Compacted,I@2}
(W)     shl (1|M0)               r28.4<1>:d    r28.1<0;1,0>:d    5:w              
(W)     mach (1|M0)              r8.0<1>:d     r3.0<0;1,0>:d     r2.1<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r2.7<1>:d     r8.0<0;1,0>:d     r28.4<0;1,0>:d   {I@2}
(W)     add (1|M0)               r7.0<1>:d     r4.0<0;1,0>:d     r28.1<0;1,0>:d   {Compacted}
(W)     shl (1|M0)               r2.7<1>:d     r2.7<0;1,0>:d     2:w               {I@2}
(W)     and (1|M0)               r4.0<1>:d     r2.2<0;1,0>:d     2:w               {Compacted}
(W)     mov (1|M0)               r9.0<1>:ud    r2.7<0;1,0>:ud                   {I@2}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r4.0<0;1,0>:d     0:w               {I@2}
(W)     send.ugm (1|M0)          r10      r9      null:0  a0.0        0x2240E500           {ExBSO,A@2,$1} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     add (1|M0)               r28.2<1>:d    r2.3<0;1,0>:d     r6.0<0;1,0>:d   
(W)     shl (1|M0)               r28.3<1>:d    r7.0<0;1,0>:d     9:w               {Compacted}
(W)     mov (8|M0)               r29.0<1>:w    0x76543210:v                              
(W)     mov (1|M0)               r6.1<1>:d     r5.0<0;1,0>:d                   
(W)     add3 (1|M0)              r29.5<1>:d    r2.3<0;0>:d       r6.0<0;0>:d       r28.3<0>:d       {I@3}
(W)     add3 (1|M0)              r29.4<1>:d    r28.2<0;0>:d      r28.3<0;0>:d      256:w              
        mov (8|M0)               r32.0<1>:f    r10.0<1;1,0>:f                   {Compacted,$1.dst}
        mov (8|M0)               r34.0<1>:f    r11.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r36.0<1>:f    r12.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r37.0<1>:f    r13.0<1;1,0>:f                   {Compacted}
(f0.0)  goto (8|M0)                          L928                  L928                
L584:
(W)     mov (1|M0)               a0.0<1>:ud    r2.5<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r3.0<1>:ud    r2.7<0;1,0>:ud                  
        mul (8|M0)               r8.0<1>:f     r32.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        mul (8|M0)               r9.0<1>:f     r34.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          r4       r3      null:0  a0.0        0x2240E500           {ExBSO,$2} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        mul (8|M0)               r10.0<1>:f    r36.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        mul (8|M0)               r11.0<1>:f    r37.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        math.exp (8|M0)          r12.0<1>:f    r8.0<1;1,0>:f                    {@4,$3}
        math.exp (8|M0)          r13.0<1>:f    r9.0<1;1,0>:f                    {@3,$4}
        add (8|M0)               r12.0<1>:f    r12.0<1;1,0>:f    1.0:f               {Compacted,$3.dst}
        math.exp (8|M0)          r14.0<1>:f    r10.0<1;1,0>:f                   {@3,$5}
        add (8|M0)               r13.0<1>:f    r13.0<1;1,0>:f    1.0:f               {Compacted,$4.dst}
        math.exp (8|M0)          r15.0<1>:f    r11.0<1;1,0>:f                   {@3,$6}
        add (8|M0)               r14.0<1>:f    r14.0<1;1,0>:f    1.0:f               {Compacted,$5.dst}
        add (8|M0)               r15.0<1>:f    r15.0<1;1,0>:f    1.0:f               {Compacted,$6.dst}
        math.inv (8|M0)          r12.0<1>:f    r12.0<1;1,0>:f                   {@4,$7}
        math.inv (8|M0)          r13.0<1>:f    r13.0<1;1,0>:f                   {@3,$8}
        mul (8|M0)               acc0.0<1>:f   r32.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted,$7.dst}
        math.inv (8|M0)          r14.0<1>:f    r14.0<1;1,0>:f                   {@3,$9}
        mul (8|M0)               acc1.0<1>:f   r34.0<1;1,0>:f    r13.0<1;1,0>:f   {Compacted,$8.dst}
        math.inv (8|M0)          r15.0<1>:f    r15.0<1;1,0>:f                   {@3,$10}
        mul (8|M0)               acc2.0<1>:f   r36.0<1;1,0>:f    r14.0<1;1,0>:f   {Compacted,$9.dst}
        mul (8|M0)               acc3.0<1>:f   r37.0<1;1,0>:f    r15.0<1;1,0>:f   {Compacted,$10.dst}
        mul (8|M0)               r32.0<1>:f    acc0.0<1;1,0>:f   r4.0<1;1,0>:f    {Compacted,$2.dst}
        mul (8|M0)               r34.0<1>:f    acc1.0<1;1,0>:f   r5.0<1;1,0>:f    {Compacted}
        mul (8|M0)               r36.0<1>:f    acc2.0<1;1,0>:f   r6.0<1;1,0>:f    {Compacted}
        mul (8|M0)               r37.0<1>:f    acc3.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
L928:
        join (8|M0)                          L11024                                
L944:
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r28.0<0;1,0>:ud   r2.0<0;1,0>:ud  
(W)     mov (8|M0)               r5.0<1>:ud    0xFF800000:ud                              {F@3}
(f0.1)  sel (8|M0)               r74.0<1>:f    r32.0<1;1,0>:f    0.0:f              
(f0.1)  sel (8|M0)               r73.0<1>:f    r34.0<1;1,0>:f    0.0:f              
(f0.1)  sel (8|M0)               r71.0<1>:f    r36.0<1;1,0>:f    0.0:f               {F@4}
(f0.1)  sel (8|M0)               r69.0<1>:f    r37.0<1;1,0>:f    0.0:f               {F@4}
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   (abs)r74.0<1;1,0>:f  (abs)r73.0<1;1,0>:f {Compacted,F@3}
        sel (8|M0)    (ge)f0.0   acc1.0<1>:f   (abs)r71.0<1;1,0>:f  (abs)r69.0<1;1,0>:f {Compacted,F@2}
        sel (8|M0)    (ge)f0.0   r5.0<1>:f     acc0.0<1;1,0>:f   acc1.0<1;1,0>:f  {I@1}
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
(W)     sel (4|M0)    (ge)f0.0   r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@1}
(W)     mov (2|M0)               r8.0<1>:ud    r7.2<1;1,0>:ud                   {F@1}
(W)     sel (2|M0)    (ge)f0.0   r9.0<1>:f     r7.0<1;1,0>:f     r8.0<1;1,0>:f    {I@1}
(W)     sel (1|M0)    (ge)f0.0   r28.7<1>:f    r9.0<0;1,0>:f     r9.1<0;1,0>:f    {F@1}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:f     r28.7<0;1,0>:f    0.0:f               {F@1}
(~f1.0) goto (8|M0)                          L1232                  L1232                
L1184:
(W)     math.inv (1|M0)          r2.2<1>:f     r28.7<0;1,0>:f                   {$11}
(W)     mul (1|M0)               r28.6<1>:f    r2.2<0;1,0>:f     32767.0:f               {$11.dst}
        goto (8|M0)                          L1232                  L1256                
L1232:
        join (8|M0)                          L1256                                
L1248:
(W)     mov (1|M0)               r28.6<1>:f    0.0:f                               {Compacted}
L1256:
        join (8|M0)                          L11024                                
L1272:
        cmp (8|M0)    (eq)f0.1   null<1>:w     r29.0<1;1,0>:w    0:w              
(W)     mul (1|M0)               r2.2<1>:f     r28.7<0;1,0>:f    3.051851e-05:f              
        mul (8|M0)               acc0.0<1>:f   r74.0<1;1,0>:f    r28.6<0;1,0>:f   {Compacted,F@2}
        mul (8|M0)               r4.0<1>:f     r73.0<1;1,0>:f    r28.6<0;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   r71.0<1;1,0>:f    r28.6<0;1,0>:f   {Compacted}
        mul (8|M0)               acc3.0<1>:f   r69.0<1;1,0>:f    r28.6<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r28.6<1>:d    r28.0<0;1,0>:d    1:w               {Compacted,F@1}
(f0.1)  sel (8|M0)               r100.0<1>:f   r2.2<0;1,0>:f     0.0:f              
(W)     sel (1|M0)    (lt)f0.0   r2.2<1>:ud    r28.6<0;1,0>:ud   r28.5<0;1,0>:ud  {A@1}
        rnde (8|M0)              r7.0<1>:f     acc0.0<1;1,0>:f                  {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r2.2<0;1,0>:d     r2.2<0;1,0>:uw   {A@1}
(W)     mach (1|M0)              r3.0<1>:d     r2.2<0;1,0>:d     r2.1<0;1,0>:d   
        rnde (8|M0)              r9.0<1>:f     r4.0<1;1,0>:f                    {Compacted}
(W)     add (1|M0)               r4.0<1>:d     r3.0<0;1,0>:d     r28.4<0;1,0>:d   {Compacted,A@1}
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r2.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
        rnde (8|M0)              r11.0<1>:f    acc2.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r8.0<1>:d     r7.0<1;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r5.0<1>:ud    r2.2<0;1,0>:ud                   {I@2}
        rnde (8|M0)              r13.0<1>:f    acc3.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r10.0<1>:d    r9.0<1;1,0>:f                    {Compacted}
        shr (8|M0)               r15.0<1>:ud   r8.0<1;1,0>:ud    8:w               {I@3}
        mov (8|M0)               r50.0<1>:b    r8.0<4;1,0>:b                   
(W)     send.ugm (1|M0)          r6       r5      null:0  a0.0        0x2240E500           {ExBSO,A@1,$12} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        mov (8|M0)               r12.0<1>:d    r11.0<1;1,0>:f                   {Compacted,F@2}
        mov (8|M0)               r14.0<1>:d    r13.0<1;1,0>:f                   {Compacted,F@1}
        shr (8|M0)               r16.0<1>:ud   r10.0<1;1,0>:ud   8:w              
        shr (8|M0)               r17.0<1>:ud   r12.0<1;1,0>:ud   8:w               {I@3}
        shr (8|M0)               r18.0<1>:ud   r14.0<1;1,0>:ud   8:w               {I@3}
        mov (8|M0)               r48.0<1>:b    r10.0<4;1,0>:b                  
        mov (8|M0)               r57.0<1>:b    r15.0<4;1,0>:b                  
        mov (8|M0)               r47.0<1>:b    r12.0<4;1,0>:b                  
        mov (8|M0)               r46.0<1>:b    r14.0<4;1,0>:b                  
        mov (8|M0)               r56.0<1>:b    r16.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r54.0<1>:b    r17.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r52.0<1>:b    r18.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r41.0<1>:f    r6.0<1;1,0>:f                    {Compacted,$12.dst}
        mov (8|M0)               r43.0<1>:f    r7.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r44.0<1>:f    r8.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r45.0<1>:f    r9.0<1;1,0>:f                    {Compacted}
(f0.0)  goto (8|M0)                          L2120                  L2120                
L1776:
(W)     mov (1|M0)               a0.0<1>:ud    r2.5<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r3.0<1>:ud    r2.2<0;1,0>:ud                  
        mul (8|M0)               r8.0<1>:f     r41.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        mul (8|M0)               r9.0<1>:f     r43.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          r4       r3      null:0  a0.0        0x2240E500           {ExBSO,$13} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        mul (8|M0)               r10.0<1>:f    r44.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        mul (8|M0)               r11.0<1>:f    r45.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        math.exp (8|M0)          r12.0<1>:f    r8.0<1;1,0>:f                    {@4,$14}
        math.exp (8|M0)          r13.0<1>:f    r9.0<1;1,0>:f                    {@3,$15}
        add (8|M0)               r12.0<1>:f    r12.0<1;1,0>:f    1.0:f               {Compacted,$14.dst}
        math.exp (8|M0)          r14.0<1>:f    r10.0<1;1,0>:f                   {@3,$0}
        add (8|M0)               r13.0<1>:f    r13.0<1;1,0>:f    1.0:f               {Compacted,$15.dst}
        math.exp (8|M0)          r15.0<1>:f    r11.0<1;1,0>:f                   {@3,$1}
        add (8|M0)               r14.0<1>:f    r14.0<1;1,0>:f    1.0:f               {Compacted,$0.dst}
        add (8|M0)               r15.0<1>:f    r15.0<1;1,0>:f    1.0:f               {Compacted,$1.dst}
        math.inv (8|M0)          r12.0<1>:f    r12.0<1;1,0>:f                   {@4,$2}
        math.inv (8|M0)          r13.0<1>:f    r13.0<1;1,0>:f                   {@3,$3}
        mul (8|M0)               acc0.0<1>:f   r41.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted,$2.dst}
        math.inv (8|M0)          r14.0<1>:f    r14.0<1;1,0>:f                   {@3,$4}
        mul (8|M0)               acc1.0<1>:f   r43.0<1;1,0>:f    r13.0<1;1,0>:f   {Compacted,$3.dst}
        math.inv (8|M0)          r15.0<1>:f    r15.0<1;1,0>:f                   {@3,$5}
        mul (8|M0)               acc2.0<1>:f   r44.0<1;1,0>:f    r14.0<1;1,0>:f   {Compacted,$4.dst}
        mul (8|M0)               acc3.0<1>:f   r45.0<1;1,0>:f    r15.0<1;1,0>:f   {Compacted,$5.dst}
        mul (8|M0)               r41.0<1>:f    acc0.0<1;1,0>:f   r4.0<1;1,0>:f    {Compacted,$13.dst}
        mul (8|M0)               r43.0<1>:f    acc1.0<1;1,0>:f   r5.0<1;1,0>:f    {Compacted}
        mul (8|M0)               r44.0<1>:f    acc2.0<1;1,0>:f   r6.0<1;1,0>:f    {Compacted}
        mul (8|M0)               r45.0<1>:f    acc3.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
L2120:
        join (8|M0)                          L11024                                
L2136:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r28.6<0;1,0>:ud   r2.0<0;1,0>:ud  
(W)     mov (8|M0)               r5.0<1>:ud    0xFF800000:ud                              {F@3}
(f1.1)  sel (8|M0)               r82.0<1>:f    r41.0<1;1,0>:f    0.0:f              
(f1.1)  sel (8|M0)               r81.0<1>:f    r43.0<1;1,0>:f    0.0:f              
(f1.1)  sel (8|M0)               r80.0<1>:f    r44.0<1;1,0>:f    0.0:f               {F@4}
(f1.1)  sel (8|M0)               r78.0<1>:f    r45.0<1;1,0>:f    0.0:f               {F@4}
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   (abs)r82.0<1;1,0>:f  (abs)r81.0<1;1,0>:f {Compacted,F@3}
        sel (8|M0)    (ge)f0.0   acc1.0<1>:f   (abs)r80.0<1;1,0>:f  (abs)r78.0<1;1,0>:f {Compacted,F@2}
        sel (8|M0)    (ge)f0.0   r5.0<1>:f     acc0.0<1;1,0>:f   acc1.0<1;1,0>:f  {I@1}
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
(W)     sel (4|M0)    (ge)f0.0   r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@1}
(W)     mov (2|M0)               r8.0<1>:ud    r7.2<1;1,0>:ud                   {F@1}
(W)     sel (2|M0)    (ge)f0.0   r9.0<1>:f     r7.0<1;1,0>:f     r8.0<1;1,0>:f    {I@1}
(W)     sel (1|M0)    (ge)f0.0   r28.7<1>:f    r9.0<0;1,0>:f     r9.1<0;1,0>:f    {F@1}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:f     r28.7<0;1,0>:f    0.0:f               {F@1}
(~f1.1) goto (8|M0)                          L2424                  L2424                
L2376:
(W)     math.inv (1|M0)          r2.2<1>:f     r28.7<0;1,0>:f                   {$6}
(W)     mul (1|M0)               r28.6<1>:f    r2.2<0;1,0>:f     32767.0:f               {$6.dst}
        goto (8|M0)                          L2424                  L2448                
L2424:
        join (8|M0)                          L2448                                
L2440:
(W)     mov (1|M0)               r28.6<1>:f    0.0:f                               {Compacted}
L2448:
        join (8|M0)                          L11024                                
L2464:
        cmp (8|M0)    (eq)f1.0   null<1>:w     r29.0<1;1,0>:w    1:w              
(W)     mul (1|M0)               r2.2<1>:f     r28.7<0;1,0>:f    3.051851e-05:f              
        mul (8|M0)               acc0.0<1>:f   r82.0<1;1,0>:f    r28.6<0;1,0>:f   {Compacted,F@2}
        mul (8|M0)               r4.0<1>:f     r81.0<1;1,0>:f    r28.6<0;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   r80.0<1;1,0>:f    r28.6<0;1,0>:f   {Compacted}
        mul (8|M0)               acc3.0<1>:f   r78.0<1;1,0>:f    r28.6<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r28.6<1>:d    r28.0<0;1,0>:d    2:w               {Compacted,F@1}
(f1.0)  sel (8|M0)               r102.0<1>:f   r2.2<0;1,0>:f     r100.0<1;1,0>:f 
(W)     sel (1|M0)    (lt)f0.0   r2.2<1>:ud    r28.6<0;1,0>:ud   r28.5<0;1,0>:ud  {A@1}
        rnde (8|M0)              r7.0<1>:f     acc0.0<1;1,0>:f                  {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r2.2<0;1,0>:d     r2.2<0;1,0>:uw   {A@1}
(W)     mach (1|M0)              r3.0<1>:d     r2.2<0;1,0>:d     r2.1<0;1,0>:d   
        rnde (8|M0)              r9.0<1>:f     r4.0<1;1,0>:f                    {Compacted}
(W)     add (1|M0)               r4.0<1>:d     r3.0<0;1,0>:d     r28.4<0;1,0>:d   {Compacted,A@1}
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r2.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
        rnde (8|M0)              r11.0<1>:f    acc2.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r8.0<1>:d     r7.0<1;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r5.0<1>:ud    r2.2<0;1,0>:ud                   {I@2}
        rnde (8|M0)              r13.0<1>:f    acc3.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r10.0<1>:d    r9.0<1;1,0>:f                    {Compacted}
        shr (8|M0)               r15.0<1>:ud   r8.0<1;1,0>:ud    8:w               {I@3}
        mov (8|M0)               r41.0<1>:b    r8.0<4;1,0>:b                   
(W)     send.ugm (1|M0)          r6       r5      null:0  a0.0        0x2240E500           {ExBSO,A@1,$7} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        mov (8|M0)               r12.0<1>:d    r11.0<1;1,0>:f                   {Compacted,F@2}
        mov (8|M0)               r14.0<1>:d    r13.0<1;1,0>:f                   {Compacted,F@1}
        shr (8|M0)               r16.0<1>:ud   r10.0<1;1,0>:ud   8:w              
        shr (8|M0)               r17.0<1>:ud   r12.0<1;1,0>:ud   8:w               {I@3}
        shr (8|M0)               r18.0<1>:ud   r14.0<1;1,0>:ud   8:w               {I@3}
        mov (8|M0)               r40.0<1>:b    r10.0<4;1,0>:b                  
        mov (8|M0)               r45.0<1>:b    r15.0<4;1,0>:b                  
        mov (8|M0)               r39.0<1>:b    r12.0<4;1,0>:b                  
        mov (8|M0)               r38.0<1>:b    r14.0<4;1,0>:b                  
        mov (8|M0)               r44.0<1>:b    r16.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r43.0<1>:b    r17.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r42.0<1>:b    r18.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r49.0<1>:f    r6.0<1;1,0>:f                    {Compacted,$7.dst}
        mov (8|M0)               r51.0<1>:f    r7.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r53.0<1>:f    r8.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r55.0<1>:f    r9.0<1;1,0>:f                    {Compacted}
(f0.0)  goto (8|M0)                          L3312                  L3312                
L2968:
(W)     mov (1|M0)               a0.0<1>:ud    r2.5<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r3.0<1>:ud    r2.2<0;1,0>:ud                  
        mul (8|M0)               r8.0<1>:f     r49.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        mul (8|M0)               r9.0<1>:f     r51.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          r4       r3      null:0  a0.0        0x2240E500           {ExBSO,$8} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        mul (8|M0)               r10.0<1>:f    r53.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        mul (8|M0)               r11.0<1>:f    r55.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        math.exp (8|M0)          r12.0<1>:f    r8.0<1;1,0>:f                    {@4,$9}
        math.exp (8|M0)          r13.0<1>:f    r9.0<1;1,0>:f                    {@3,$10}
        add (8|M0)               r12.0<1>:f    r12.0<1;1,0>:f    1.0:f               {Compacted,$9.dst}
        math.exp (8|M0)          r14.0<1>:f    r10.0<1;1,0>:f                   {@3,$11}
        add (8|M0)               r13.0<1>:f    r13.0<1;1,0>:f    1.0:f               {Compacted,$10.dst}
        math.exp (8|M0)          r15.0<1>:f    r11.0<1;1,0>:f                   {@3,$12}
        add (8|M0)               r14.0<1>:f    r14.0<1;1,0>:f    1.0:f               {Compacted,$11.dst}
        add (8|M0)               r15.0<1>:f    r15.0<1;1,0>:f    1.0:f               {Compacted,$12.dst}
        math.inv (8|M0)          r12.0<1>:f    r12.0<1;1,0>:f                   {@4,$13}
        math.inv (8|M0)          r13.0<1>:f    r13.0<1;1,0>:f                   {@3,$14}
        mul (8|M0)               acc0.0<1>:f   r49.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted,$13.dst}
        math.inv (8|M0)          r14.0<1>:f    r14.0<1;1,0>:f                   {@3,$15}
        mul (8|M0)               acc1.0<1>:f   r51.0<1;1,0>:f    r13.0<1;1,0>:f   {Compacted,$14.dst}
        math.inv (8|M0)          r15.0<1>:f    r15.0<1;1,0>:f                   {@3,$0}
        mul (8|M0)               acc2.0<1>:f   r53.0<1;1,0>:f    r14.0<1;1,0>:f   {Compacted,$15.dst}
        mul (8|M0)               acc3.0<1>:f   r55.0<1;1,0>:f    r15.0<1;1,0>:f   {Compacted,$0.dst}
        mul (8|M0)               r49.0<1>:f    acc0.0<1;1,0>:f   r4.0<1;1,0>:f    {Compacted,$8.dst}
        mul (8|M0)               r51.0<1>:f    acc1.0<1;1,0>:f   r5.0<1;1,0>:f    {Compacted}
        mul (8|M0)               r53.0<1>:f    acc2.0<1;1,0>:f   r6.0<1;1,0>:f    {Compacted}
        mul (8|M0)               r55.0<1>:f    acc3.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
L3312:
        join (8|M0)                          L11024                                
L3328:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r28.6<0;1,0>:ud   r2.0<0;1,0>:ud  
(W)     mov (8|M0)               r5.0<1>:ud    0xFF800000:ud                              {F@3}
(f1.0)  sel (8|M0)               r94.0<1>:f    r49.0<1;1,0>:f    0.0:f              
(f1.0)  sel (8|M0)               r92.0<1>:f    r51.0<1;1,0>:f    0.0:f              
(f1.0)  sel (8|M0)               r90.0<1>:f    r53.0<1;1,0>:f    0.0:f               {F@4}
(f1.0)  sel (8|M0)               r87.0<1>:f    r55.0<1;1,0>:f    0.0:f               {F@4}
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   (abs)r94.0<1;1,0>:f  (abs)r92.0<1;1,0>:f {Compacted,F@3}
        sel (8|M0)    (ge)f0.0   acc1.0<1>:f   (abs)r90.0<1;1,0>:f  (abs)r87.0<1;1,0>:f {Compacted,F@2}
        sel (8|M0)    (ge)f0.0   r5.0<1>:f     acc0.0<1;1,0>:f   acc1.0<1;1,0>:f  {I@1}
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
(W)     sel (4|M0)    (ge)f0.0   r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@1}
(W)     mov (2|M0)               r8.0<1>:ud    r7.2<1;1,0>:ud                   {F@1}
(W)     sel (2|M0)    (ge)f0.0   r9.0<1>:f     r7.0<1;1,0>:f     r8.0<1;1,0>:f    {I@1}
(W)     sel (1|M0)    (ge)f0.0   r28.7<1>:f    r9.0<0;1,0>:f     r9.1<0;1,0>:f    {F@1}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:f     r28.7<0;1,0>:f    0.0:f               {F@1}
(~f0.1) goto (8|M0)                          L3616                  L3616                
L3568:
(W)     math.inv (1|M0)          r2.2<1>:f     r28.7<0;1,0>:f                   {$1}
(W)     mul (1|M0)               r28.6<1>:f    r2.2<0;1,0>:f     32767.0:f               {$1.dst}
        goto (8|M0)                          L3616                  L3640                
L3616:
        join (8|M0)                          L3640                                
L3632:
(W)     mov (1|M0)               r28.6<1>:f    0.0:f                               {Compacted}
L3640:
        join (8|M0)                          L11024                                
L3656:
        cmp (8|M0)    (eq)f1.1   null<1>:w     r29.0<1;1,0>:w    2:w              
(W)     mul (1|M0)               r2.2<1>:f     r28.7<0;1,0>:f    3.051851e-05:f              
        mul (8|M0)               acc0.0<1>:f   r94.0<1;1,0>:f    r28.6<0;1,0>:f   {Compacted,F@2}
        mul (8|M0)               r4.0<1>:f     r92.0<1;1,0>:f    r28.6<0;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   r90.0<1;1,0>:f    r28.6<0;1,0>:f   {Compacted}
        mul (8|M0)               acc3.0<1>:f   r87.0<1;1,0>:f    r28.6<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r28.6<1>:d    r28.0<0;1,0>:d    3:w               {Compacted,F@1}
(f1.1)  sel (8|M0)               r103.0<1>:f   r2.2<0;1,0>:f     r102.0<1;1,0>:f 
(W)     sel (1|M0)    (lt)f0.0   r2.2<1>:ud    r28.6<0;1,0>:ud   r28.5<0;1,0>:ud  {A@1}
        rnde (8|M0)              r7.0<1>:f     acc0.0<1;1,0>:f                  {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r2.2<0;1,0>:d     r2.2<0;1,0>:uw   {A@1}
(W)     mach (1|M0)              r3.0<1>:d     r2.2<0;1,0>:d     r2.1<0;1,0>:d   
        rnde (8|M0)              r9.0<1>:f     r4.0<1;1,0>:f                    {Compacted}
(W)     add (1|M0)               r4.0<1>:d     r3.0<0;1,0>:d     r28.4<0;1,0>:d   {Compacted,A@1}
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r2.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
        rnde (8|M0)              r11.0<1>:f    acc2.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r8.0<1>:d     r7.0<1;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r5.0<1>:ud    r2.2<0;1,0>:ud                   {I@2}
        rnde (8|M0)              r13.0<1>:f    acc3.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r10.0<1>:d    r9.0<1;1,0>:f                    {Compacted}
        shr (8|M0)               r15.0<1>:ud   r8.0<1;1,0>:ud    8:w               {I@3}
        mov (8|M0)               r33.0<1>:b    r8.0<4;1,0>:b                   
(W)     send.ugm (1|M0)          r6       r5      null:0  a0.0        0x2240E500           {ExBSO,A@1,$2} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        mov (8|M0)               r12.0<1>:d    r11.0<1;1,0>:f                   {Compacted,F@2}
        mov (8|M0)               r14.0<1>:d    r13.0<1;1,0>:f                   {Compacted,F@1}
        shr (8|M0)               r16.0<1>:ud   r10.0<1;1,0>:ud   8:w              
        shr (8|M0)               r17.0<1>:ud   r12.0<1;1,0>:ud   8:w               {I@3}
        shr (8|M0)               r18.0<1>:ud   r14.0<1;1,0>:ud   8:w               {I@3}
        mov (8|M0)               r32.0<1>:b    r10.0<4;1,0>:b                  
        mov (8|M0)               r37.0<1>:b    r15.0<4;1,0>:b                  
        mov (8|M0)               r31.0<1>:b    r12.0<4;1,0>:b                  
        mov (8|M0)               r30.0<1>:b    r14.0<4;1,0>:b                  
        mov (8|M0)               r36.0<1>:b    r16.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r35.0<1>:b    r17.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r34.0<1>:b    r18.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r58.0<1>:f    r6.0<1;1,0>:f                    {Compacted,$2.dst}
        mov (8|M0)               r59.0<1>:f    r7.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r60.0<1>:f    r8.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r61.0<1>:f    r9.0<1;1,0>:f                    {Compacted}
(f0.0)  goto (8|M0)                          L4504                  L4504                
L4160:
(W)     mov (1|M0)               a0.0<1>:ud    r2.5<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r3.0<1>:ud    r2.2<0;1,0>:ud                  
        mul (8|M0)               r8.0<1>:f     r58.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        mul (8|M0)               r9.0<1>:f     r59.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          r4       r3      null:0  a0.0        0x2240E500           {ExBSO,$3} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        mul (8|M0)               r10.0<1>:f    r60.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        mul (8|M0)               r11.0<1>:f    r61.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        math.exp (8|M0)          r12.0<1>:f    r8.0<1;1,0>:f                    {@4,$4}
        math.exp (8|M0)          r13.0<1>:f    r9.0<1;1,0>:f                    {@3,$5}
        add (8|M0)               r12.0<1>:f    r12.0<1;1,0>:f    1.0:f               {Compacted,$4.dst}
        math.exp (8|M0)          r14.0<1>:f    r10.0<1;1,0>:f                   {@3,$6}
        add (8|M0)               r13.0<1>:f    r13.0<1;1,0>:f    1.0:f               {Compacted,$5.dst}
        math.exp (8|M0)          r15.0<1>:f    r11.0<1;1,0>:f                   {@3,$7}
        add (8|M0)               r14.0<1>:f    r14.0<1;1,0>:f    1.0:f               {Compacted,$6.dst}
        add (8|M0)               r15.0<1>:f    r15.0<1;1,0>:f    1.0:f               {Compacted,$7.dst}
        math.inv (8|M0)          r12.0<1>:f    r12.0<1;1,0>:f                   {@4,$8}
        math.inv (8|M0)          r13.0<1>:f    r13.0<1;1,0>:f                   {@3,$9}
        mul (8|M0)               acc0.0<1>:f   r58.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted,$8.dst}
        math.inv (8|M0)          r14.0<1>:f    r14.0<1;1,0>:f                   {@3,$10}
        mul (8|M0)               acc1.0<1>:f   r59.0<1;1,0>:f    r13.0<1;1,0>:f   {Compacted,$9.dst}
        math.inv (8|M0)          r15.0<1>:f    r15.0<1;1,0>:f                   {@3,$11}
        mul (8|M0)               acc2.0<1>:f   r60.0<1;1,0>:f    r14.0<1;1,0>:f   {Compacted,$10.dst}
        mul (8|M0)               acc3.0<1>:f   r61.0<1;1,0>:f    r15.0<1;1,0>:f   {Compacted,$11.dst}
        mul (8|M0)               r58.0<1>:f    acc0.0<1;1,0>:f   r4.0<1;1,0>:f    {Compacted,$3.dst}
        mul (8|M0)               r59.0<1>:f    acc1.0<1;1,0>:f   r5.0<1;1,0>:f    {Compacted}
        mul (8|M0)               r60.0<1>:f    acc2.0<1;1,0>:f   r6.0<1;1,0>:f    {Compacted}
        mul (8|M0)               r61.0<1>:f    acc3.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
L4504:
        join (8|M0)                          L11024                                
L4520:
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r28.6<0;1,0>:ud   r2.0<0;1,0>:ud  
(W)     mov (8|M0)               r5.0<1>:ud    0xFF800000:ud                              {F@3}
(f0.1)  sel (8|M0)               r98.0<1>:f    r58.0<1;1,0>:f    0.0:f              
(f0.1)  sel (8|M0)               r97.0<1>:f    r59.0<1;1,0>:f    0.0:f              
(f0.1)  sel (8|M0)               r96.0<1>:f    r60.0<1;1,0>:f    0.0:f               {F@4}
(f0.1)  sel (8|M0)               r95.0<1>:f    r61.0<1;1,0>:f    0.0:f               {F@4}
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   (abs)r98.0<1;1,0>:f  (abs)r97.0<1;1,0>:f {Compacted,F@3}
        sel (8|M0)    (ge)f0.0   acc1.0<1>:f   (abs)r96.0<1;1,0>:f  (abs)r95.0<1;1,0>:f {Compacted,F@2}
        sel (8|M0)    (ge)f0.0   r5.0<1>:f     acc0.0<1;1,0>:f   acc1.0<1;1,0>:f  {I@1}
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
(W)     sel (4|M0)    (ge)f0.0   r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@1}
(W)     mov (2|M0)               r8.0<1>:ud    r7.2<1;1,0>:ud                   {F@1}
(W)     sel (2|M0)    (ge)f0.0   r9.0<1>:f     r7.0<1;1,0>:f     r8.0<1;1,0>:f    {I@1}
(W)     sel (1|M0)    (ge)f0.0   r28.7<1>:f    r9.0<0;1,0>:f     r9.1<0;1,0>:f    {F@1}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:f     r28.7<0;1,0>:f    0.0:f               {F@1}
(~f1.0) goto (8|M0)                          L4808                  L4808                
L4760:
(W)     math.inv (1|M0)          r2.2<1>:f     r28.7<0;1,0>:f                   {$12}
(W)     mul (1|M0)               r28.6<1>:f    r2.2<0;1,0>:f     32767.0:f               {$12.dst}
        goto (8|M0)                          L4808                  L4832                
L4808:
        join (8|M0)                          L4832                                
L4824:
(W)     mov (1|M0)               r28.6<1>:f    0.0:f                               {Compacted}
L4832:
        join (8|M0)                          L11024                                
L4848:
        mul (8|M0)               acc0.0<1>:f   r98.0<1;1,0>:f    r28.6<0;1,0>:f   {Compacted,F@1}
        mul (8|M0)               acc1.0<1>:f   r97.0<1;1,0>:f    r28.6<0;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   r96.0<1;1,0>:f    r28.6<0;1,0>:f   {Compacted}
        mul (8|M0)               acc3.0<1>:f   r95.0<1;1,0>:f    r28.6<0;1,0>:f   {Compacted}
        rnde (8|M0)              r7.0<1>:f     acc0.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r9.0<1>:f     acc1.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r11.0<1>:f    acc2.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r13.0<1>:f    acc3.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r8.0<1>:d     r7.0<1;1,0>:f                    {Compacted,F@4}
        mov (8|M0)               r10.0<1>:d    r9.0<1;1,0>:f                    {Compacted,F@3}
        mov (8|M0)               r12.0<1>:d    r11.0<1;1,0>:f                   {Compacted,F@2}
        mov (8|M0)               r14.0<1>:d    r13.0<1;1,0>:f                   {Compacted,F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        shr (8|M0)               r15.0<1>:ud   r8.0<1;1,0>:ud    8:w               {I@5}
        shr (8|M0)               r16.0<1>:ud   r10.0<1;1,0>:ud   8:w               {I@5}
        shr (8|M0)               r17.0<1>:ud   r12.0<1;1,0>:ud   8:w               {I@5}
        shr (8|M0)               r18.0<1>:ud   r14.0<1;1,0>:ud   8:w               {I@5}
        mov (8|M0)               r19.0<1>:b    r57.0<1;1,0>:b                  
        mov (8|M0)               r19.8<1>:b    r56.0<1;1,0>:b                  
        mov (8|M0)               r19.16<1>:b   r54.0<1;1,0>:b                  
        mov (8|M0)               r19.24<1>:b   r52.0<1;1,0>:b                  
        mov (8|M0)               r20.0<1>:b    r45.0<1;1,0>:b                  
        mov (8|M0)               r20.8<1>:b    r44.0<1;1,0>:b                  
        mov (8|M0)               r20.16<1>:b   r43.0<1;1,0>:b                  
        mov (8|M0)               r20.24<1>:b   r42.0<1;1,0>:b                  
        mov (8|M0)               r21.0<1>:b    r37.0<1;1,0>:b                  
        mov (8|M0)               r21.8<1>:b    r36.0<1;1,0>:b                  
        mov (8|M0)               r21.16<1>:b   r35.0<1;1,0>:b                  
        mov (8|M0)               r21.24<1>:b   r34.0<1;1,0>:b                  
(W)     mov (1|M0)               r3.0<1>:ud    r29.5<0;1,0>:ud                 
        mov (8|M0)               r22.0<1>:b    r15.0<4;1,0>:b                  
        mov (8|M0)               r22.8<1>:b    r16.0<4;1,0>:b                  
        mov (8|M0)               r22.16<1>:b   r17.0<4;1,0>:b                  
        mov (8|M0)               r22.24<1>:b   r18.0<4;1,0>:b                  
        mov (8|M0)               r23.0<1>:b    r50.0<1;1,0>:b                  
(W)     send.ugm (1|M0)          null     r3      r19:4   a0.0        0x2200D704           {ExBSO,A@2,$13} // wr:1+4, rd:0; store.ugm.d64x16t.a32.bss[a0.0]
        mov (8|M0)               r23.8<1>:b    r48.0<1;1,0>:b                  
        mov (8|M0)               r23.16<1>:b   r47.0<1;1,0>:b                  
        mov (8|M0)               r23.24<1>:b   r46.0<1;1,0>:b                  
        mov (8|M0)               r24.0<1>:b    r41.0<1;1,0>:b                  
        mov (8|M0)               r24.8<1>:b    r40.0<1;1,0>:b                  
        mov (8|M0)               r24.16<1>:b   r39.0<1;1,0>:b                  
        mov (8|M0)               r24.24<1>:b   r38.0<1;1,0>:b                  
        mov (8|M0)               r25.0<1>:b    r33.0<1;1,0>:b                  
        mov (8|M0)               r25.8<1>:b    r32.0<1;1,0>:b                  
        mov (8|M0)               r25.16<1>:b   r31.0<1;1,0>:b                  
        mov (8|M0)               r25.24<1>:b   r30.0<1;1,0>:b                  
        mov (8|M0)               r26.0<1>:b    r8.0<4;1,0>:b                   
        mov (8|M0)               r26.8<1>:b    r10.0<4;1,0>:b                  
        mov (8|M0)               r26.16<1>:b   r12.0<4;1,0>:b                  
        mov (8|M0)               r26.24<1>:b   r14.0<4;1,0>:b                  
(W)     mov (1|M0)               r3.0<1>:ud    r29.4<0;1,0>:ud                  {$13.src}
        cmp (8|M0)    (eq)f0.1   null<1>:w     r29.0<1;1,0>:w    3:w              
(W)     send.ugm (1|M0)          null     r3      r23:4   a0.0        0x2200D704           {ExBSO,A@2,$14} // wr:1+4, rd:0; store.ugm.d64x16t.a32.bss[a0.0]
(W)     mul (1|M0)               r2.2<1>:f     r28.7<0;1,0>:f    3.051851e-05:f              
(W)     add (1|M0)               r28.6<1>:d    r28.0<0;1,0>:d    4:w               {Compacted}
(f0.1)  sel (8|M0)               r105.0<1>:f   r2.2<0;1,0>:f     r103.0<1;1,0>:f  {F@1}
(W)     sel (1|M0)    (lt)f0.0   r2.2<1>:ud    r28.6<0;1,0>:ud   r28.5<0;1,0>:ud  {A@1}
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
(W)     mul (1|M0)               acc0.0<1>:d   r2.2<0;1,0>:d     r2.2<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:d     r2.2<0;1,0>:d     r2.1<0;1,0>:d   
(W)     add (1|M0)               r5.0<1>:d     r4.0<0;1,0>:d     r28.4<0;1,0>:d   {Compacted,I@1}
(W)     shl (1|M0)               r2.2<1>:d     r5.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     mov (1|M0)               r6.0<1>:ud    r2.2<0;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          r7       r6      null:0  a0.0        0x2240E500           {ExBSO,A@1,$15} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        mov (8|M0)               r30.0<1>:f    r7.0<1;1,0>:f                    {Compacted,$15.dst}
        mov (8|M0)               r31.0<1>:f    r8.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r33.0<1>:f    r9.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r35.0<1>:f    r10.0<1;1,0>:f                   {Compacted}
(f0.0)  goto (8|M0)                          L6160                  L6160                
L5816:
(W)     mov (1|M0)               a0.0<1>:ud    r2.5<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r3.0<1>:ud    r2.2<0;1,0>:ud                   {$14.src}
        mul (8|M0)               r8.0<1>:f     r30.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        mul (8|M0)               r9.0<1>:f     r31.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          r4       r3      null:0  a0.0        0x2240E500           {ExBSO,$0} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        mul (8|M0)               r10.0<1>:f    r33.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        mul (8|M0)               r11.0<1>:f    r35.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        math.exp (8|M0)          r12.0<1>:f    r8.0<1;1,0>:f                    {@4,$1}
        math.exp (8|M0)          r13.0<1>:f    r9.0<1;1,0>:f                    {@3,$2}
        add (8|M0)               r12.0<1>:f    r12.0<1;1,0>:f    1.0:f               {Compacted,$1.dst}
        math.exp (8|M0)          r14.0<1>:f    r10.0<1;1,0>:f                   {@3,$3}
        add (8|M0)               r13.0<1>:f    r13.0<1;1,0>:f    1.0:f               {Compacted,$2.dst}
        math.exp (8|M0)          r15.0<1>:f    r11.0<1;1,0>:f                   {@3,$4}
        add (8|M0)               r14.0<1>:f    r14.0<1;1,0>:f    1.0:f               {Compacted,$3.dst}
        add (8|M0)               r15.0<1>:f    r15.0<1;1,0>:f    1.0:f               {Compacted,$4.dst}
        math.inv (8|M0)          r12.0<1>:f    r12.0<1;1,0>:f                   {@4,$5}
        math.inv (8|M0)          r13.0<1>:f    r13.0<1;1,0>:f                   {@3,$6}
        mul (8|M0)               acc0.0<1>:f   r30.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted,$5.dst}
        math.inv (8|M0)          r14.0<1>:f    r14.0<1;1,0>:f                   {@3,$7}
        mul (8|M0)               acc1.0<1>:f   r31.0<1;1,0>:f    r13.0<1;1,0>:f   {Compacted,$6.dst}
        math.inv (8|M0)          r15.0<1>:f    r15.0<1;1,0>:f                   {@3,$8}
        mul (8|M0)               acc2.0<1>:f   r33.0<1;1,0>:f    r14.0<1;1,0>:f   {Compacted,$7.dst}
        mul (8|M0)               acc3.0<1>:f   r35.0<1;1,0>:f    r15.0<1;1,0>:f   {Compacted,$8.dst}
        mul (8|M0)               r30.0<1>:f    acc0.0<1;1,0>:f   r4.0<1;1,0>:f    {Compacted,$0.dst}
        mul (8|M0)               r31.0<1>:f    acc1.0<1;1,0>:f   r5.0<1;1,0>:f    {Compacted}
        mul (8|M0)               r33.0<1>:f    acc2.0<1;1,0>:f   r6.0<1;1,0>:f    {Compacted}
        mul (8|M0)               r35.0<1>:f    acc3.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
L6160:
        join (8|M0)                          L11024                                
L6176:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r28.6<0;1,0>:ud   r2.0<0;1,0>:ud  
(W)     mov (8|M0)               r5.0<1>:ud    0xFF800000:ud                              {F@3}
(f1.1)  sel (8|M0)               r72.0<1>:f    r30.0<1;1,0>:f    0.0:f              
(f1.1)  sel (8|M0)               r70.0<1>:f    r31.0<1;1,0>:f    0.0:f              
(f1.1)  sel (8|M0)               r68.0<1>:f    r33.0<1;1,0>:f    0.0:f               {F@4}
(f1.1)  sel (8|M0)               r67.0<1>:f    r35.0<1;1,0>:f    0.0:f               {F@4}
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   (abs)r72.0<1;1,0>:f  (abs)r70.0<1;1,0>:f {Compacted,F@3}
        sel (8|M0)    (ge)f0.0   acc1.0<1>:f   (abs)r68.0<1;1,0>:f  (abs)r67.0<1;1,0>:f {Compacted,F@2}
        sel (8|M0)    (ge)f0.0   r5.0<1>:f     acc0.0<1;1,0>:f   acc1.0<1;1,0>:f  {I@1}
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
(W)     sel (4|M0)    (ge)f0.0   r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@1}
(W)     mov (2|M0)               r8.0<1>:ud    r7.2<1;1,0>:ud                   {F@1}
(W)     sel (2|M0)    (ge)f0.0   r9.0<1>:f     r7.0<1;1,0>:f     r8.0<1;1,0>:f    {I@1}
(W)     sel (1|M0)    (ge)f0.0   r28.7<1>:f    r9.0<0;1,0>:f     r9.1<0;1,0>:f    {F@1}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:f     r28.7<0;1,0>:f    0.0:f               {F@1}
(~f1.1) goto (8|M0)                          L6464                  L6464                
L6416:
(W)     math.inv (1|M0)          r2.2<1>:f     r28.7<0;1,0>:f                   {$9}
(W)     mul (1|M0)               r28.6<1>:f    r2.2<0;1,0>:f     32767.0:f               {$9.dst}
        goto (8|M0)                          L6464                  L6488                
L6464:
        join (8|M0)                          L6488                                
L6480:
(W)     mov (1|M0)               r28.6<1>:f    0.0:f                               {Compacted}
L6488:
        join (8|M0)                          L11024                                
L6504:
        cmp (8|M0)    (eq)f1.0   null<1>:w     r29.0<1;1,0>:w    4:w              
(W)     mul (1|M0)               r2.2<1>:f     r28.7<0;1,0>:f    3.051851e-05:f              
        mul (8|M0)               acc0.0<1>:f   r72.0<1;1,0>:f    r28.6<0;1,0>:f   {Compacted,F@2}
        mul (8|M0)               r4.0<1>:f     r70.0<1;1,0>:f    r28.6<0;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   r68.0<1;1,0>:f    r28.6<0;1,0>:f   {Compacted}
        mul (8|M0)               acc3.0<1>:f   r67.0<1;1,0>:f    r28.6<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r28.6<1>:d    r28.0<0;1,0>:d    5:w               {Compacted,F@1}
(f1.0)  sel (8|M0)               r99.0<1>:f    r2.2<0;1,0>:f     r105.0<1;1,0>:f 
(W)     sel (1|M0)    (lt)f0.0   r2.2<1>:ud    r28.6<0;1,0>:ud   r28.5<0;1,0>:ud  {A@1}
        rnde (8|M0)              r7.0<1>:f     acc0.0<1;1,0>:f                  {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r2.2<0;1,0>:d     r2.2<0;1,0>:uw   {A@1}
(W)     mach (1|M0)              r3.0<1>:d     r2.2<0;1,0>:d     r2.1<0;1,0>:d    {$14.src}
        rnde (8|M0)              r9.0<1>:f     r4.0<1;1,0>:f                    {Compacted}
(W)     add (1|M0)               r4.0<1>:d     r3.0<0;1,0>:d     r28.4<0;1,0>:d   {Compacted,A@1}
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r2.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
        rnde (8|M0)              r11.0<1>:f    acc2.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r8.0<1>:d     r7.0<1;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r5.0<1>:ud    r2.2<0;1,0>:ud                   {I@2}
        rnde (8|M0)              r13.0<1>:f    acc3.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r10.0<1>:d    r9.0<1;1,0>:f                    {Compacted}
        shr (8|M0)               r15.0<1>:ud   r8.0<1;1,0>:ud    8:w               {I@3}
        mov (8|M0)               r55.0<1>:b    r8.0<4;1,0>:b                   
(W)     send.ugm (1|M0)          r6       r5      null:0  a0.0        0x2240E500           {ExBSO,A@1,$10} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        mov (8|M0)               r12.0<1>:d    r11.0<1;1,0>:f                   {Compacted,F@2}
        mov (8|M0)               r14.0<1>:d    r13.0<1;1,0>:f                   {Compacted,F@1}
        shr (8|M0)               r16.0<1>:ud   r10.0<1;1,0>:ud   8:w              
        shr (8|M0)               r17.0<1>:ud   r12.0<1;1,0>:ud   8:w               {I@3}
        shr (8|M0)               r18.0<1>:ud   r14.0<1;1,0>:ud   8:w               {I@3}
        mov (8|M0)               r53.0<1>:b    r10.0<4;1,0>:b                  
        mov (8|M0)               r61.0<1>:b    r15.0<4;1,0>:b                  
        mov (8|M0)               r51.0<1>:b    r12.0<4;1,0>:b                  
        mov (8|M0)               r49.0<1>:b    r14.0<4;1,0>:b                  
        mov (8|M0)               r60.0<1>:b    r16.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r59.0<1>:b    r17.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r58.0<1>:b    r18.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r38.0<1>:f    r6.0<1;1,0>:f                    {Compacted,$10.dst}
        mov (8|M0)               r39.0<1>:f    r7.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r40.0<1>:f    r8.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r42.0<1>:f    r9.0<1;1,0>:f                    {Compacted}
(f0.0)  goto (8|M0)                          L7352                  L7352                
L7008:
(W)     mov (1|M0)               a0.0<1>:ud    r2.5<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r3.0<1>:ud    r2.2<0;1,0>:ud                  
        mul (8|M0)               r8.0<1>:f     r38.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        mul (8|M0)               r9.0<1>:f     r39.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          r4       r3      null:0  a0.0        0x2240E500           {ExBSO,$11} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        mul (8|M0)               r10.0<1>:f    r40.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        mul (8|M0)               r11.0<1>:f    r42.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        math.exp (8|M0)          r12.0<1>:f    r8.0<1;1,0>:f                    {@4,$12}
        math.exp (8|M0)          r13.0<1>:f    r9.0<1;1,0>:f                    {@3,$13}
        add (8|M0)               r12.0<1>:f    r12.0<1;1,0>:f    1.0:f               {Compacted,$12.dst}
        math.exp (8|M0)          r14.0<1>:f    r10.0<1;1,0>:f                   {@3,$14}
        add (8|M0)               r13.0<1>:f    r13.0<1;1,0>:f    1.0:f               {Compacted,$13.dst}
        math.exp (8|M0)          r15.0<1>:f    r11.0<1;1,0>:f                   {@3,$15}
        add (8|M0)               r14.0<1>:f    r14.0<1;1,0>:f    1.0:f               {Compacted,$14.dst}
        add (8|M0)               r15.0<1>:f    r15.0<1;1,0>:f    1.0:f               {Compacted,$15.dst}
        math.inv (8|M0)          r12.0<1>:f    r12.0<1;1,0>:f                   {@4,$0}
        math.inv (8|M0)          r13.0<1>:f    r13.0<1;1,0>:f                   {@3,$1}
        mul (8|M0)               acc0.0<1>:f   r38.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted,$0.dst}
        math.inv (8|M0)          r14.0<1>:f    r14.0<1;1,0>:f                   {@3,$2}
        mul (8|M0)               acc1.0<1>:f   r39.0<1;1,0>:f    r13.0<1;1,0>:f   {Compacted,$1.dst}
        math.inv (8|M0)          r15.0<1>:f    r15.0<1;1,0>:f                   {@3,$3}
        mul (8|M0)               acc2.0<1>:f   r40.0<1;1,0>:f    r14.0<1;1,0>:f   {Compacted,$2.dst}
        mul (8|M0)               acc3.0<1>:f   r42.0<1;1,0>:f    r15.0<1;1,0>:f   {Compacted,$3.dst}
        mul (8|M0)               r38.0<1>:f    acc0.0<1;1,0>:f   r4.0<1;1,0>:f    {Compacted,$11.dst}
        mul (8|M0)               r39.0<1>:f    acc1.0<1;1,0>:f   r5.0<1;1,0>:f    {Compacted}
        mul (8|M0)               r40.0<1>:f    acc2.0<1;1,0>:f   r6.0<1;1,0>:f    {Compacted}
        mul (8|M0)               r42.0<1>:f    acc3.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
L7352:
        join (8|M0)                          L11024                                
L7368:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r28.6<0;1,0>:ud   r2.0<0;1,0>:ud  
(W)     mov (8|M0)               r5.0<1>:ud    0xFF800000:ud                              {F@3}
(f1.0)  sel (8|M0)               r79.0<1>:f    r38.0<1;1,0>:f    0.0:f              
(f1.0)  sel (8|M0)               r77.0<1>:f    r39.0<1;1,0>:f    0.0:f              
(f1.0)  sel (8|M0)               r76.0<1>:f    r40.0<1;1,0>:f    0.0:f               {F@4}
(f1.0)  sel (8|M0)               r75.0<1>:f    r42.0<1;1,0>:f    0.0:f               {F@4}
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   (abs)r79.0<1;1,0>:f  (abs)r77.0<1;1,0>:f {Compacted,F@3}
        sel (8|M0)    (ge)f0.0   acc1.0<1>:f   (abs)r76.0<1;1,0>:f  (abs)r75.0<1;1,0>:f {Compacted,F@2}
        sel (8|M0)    (ge)f0.0   r5.0<1>:f     acc0.0<1;1,0>:f   acc1.0<1;1,0>:f  {I@1}
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
(W)     sel (4|M0)    (ge)f0.0   r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@1}
(W)     mov (2|M0)               r8.0<1>:ud    r7.2<1;1,0>:ud                   {F@1}
(W)     sel (2|M0)    (ge)f0.0   r9.0<1>:f     r7.0<1;1,0>:f     r8.0<1;1,0>:f    {I@1}
(W)     sel (1|M0)    (ge)f0.0   r28.7<1>:f    r9.0<0;1,0>:f     r9.1<0;1,0>:f    {F@1}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:f     r28.7<0;1,0>:f    0.0:f               {F@1}
(~f0.1) goto (8|M0)                          L7656                  L7656                
L7608:
(W)     math.inv (1|M0)          r2.2<1>:f     r28.7<0;1,0>:f                   {$4}
(W)     mul (1|M0)               r28.6<1>:f    r2.2<0;1,0>:f     32767.0:f               {$4.dst}
        goto (8|M0)                          L7656                  L7680                
L7656:
        join (8|M0)                          L7680                                
L7672:
(W)     mov (1|M0)               r28.6<1>:f    0.0:f                               {Compacted}
L7680:
        join (8|M0)                          L11024                                
L7696:
        cmp (8|M0)    (eq)f1.1   null<1>:w     r29.0<1;1,0>:w    5:w              
(W)     mul (1|M0)               r2.2<1>:f     r28.7<0;1,0>:f    3.051851e-05:f              
        mul (8|M0)               acc0.0<1>:f   r79.0<1;1,0>:f    r28.6<0;1,0>:f   {Compacted,F@2}
        mul (8|M0)               r4.0<1>:f     r77.0<1;1,0>:f    r28.6<0;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   r76.0<1;1,0>:f    r28.6<0;1,0>:f   {Compacted}
        mul (8|M0)               acc3.0<1>:f   r75.0<1;1,0>:f    r28.6<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r28.6<1>:d    r28.0<0;1,0>:d    6:w               {Compacted,F@1}
(f1.1)  sel (8|M0)               r101.0<1>:f   r2.2<0;1,0>:f     r99.0<1;1,0>:f  
(W)     sel (1|M0)    (lt)f0.0   r2.2<1>:ud    r28.6<0;1,0>:ud   r28.5<0;1,0>:ud  {A@1}
        rnde (8|M0)              r7.0<1>:f     acc0.0<1;1,0>:f                  {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r2.2<0;1,0>:d     r2.2<0;1,0>:uw   {A@1}
(W)     mach (1|M0)              r3.0<1>:d     r2.2<0;1,0>:d     r2.1<0;1,0>:d   
        rnde (8|M0)              r9.0<1>:f     r4.0<1;1,0>:f                    {Compacted}
(W)     add (1|M0)               r4.0<1>:d     r3.0<0;1,0>:d     r28.4<0;1,0>:d   {Compacted,A@1}
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r2.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
        rnde (8|M0)              r11.0<1>:f    acc2.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r8.0<1>:d     r7.0<1;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r5.0<1>:ud    r2.2<0;1,0>:ud                   {I@2}
        rnde (8|M0)              r13.0<1>:f    acc3.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r10.0<1>:d    r9.0<1;1,0>:f                    {Compacted}
        shr (8|M0)               r15.0<1>:ud   r8.0<1;1,0>:ud    8:w               {I@3}
        mov (8|M0)               r41.0<1>:b    r8.0<4;1,0>:b                   
(W)     send.ugm (1|M0)          r6       r5      null:0  a0.0        0x2240E500           {ExBSO,A@1,$5} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        mov (8|M0)               r12.0<1>:d    r11.0<1;1,0>:f                   {Compacted,F@2}
        mov (8|M0)               r14.0<1>:d    r13.0<1;1,0>:f                   {Compacted,F@1}
        shr (8|M0)               r16.0<1>:ud   r10.0<1;1,0>:ud   8:w              
        shr (8|M0)               r17.0<1>:ud   r12.0<1;1,0>:ud   8:w               {I@3}
        shr (8|M0)               r18.0<1>:ud   r14.0<1;1,0>:ud   8:w               {I@3}
        mov (8|M0)               r40.0<1>:b    r10.0<4;1,0>:b                  
        mov (8|M0)               r45.0<1>:b    r15.0<4;1,0>:b                  
        mov (8|M0)               r39.0<1>:b    r12.0<4;1,0>:b                  
        mov (8|M0)               r38.0<1>:b    r14.0<4;1,0>:b                  
        mov (8|M0)               r44.0<1>:b    r16.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r43.0<1>:b    r17.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r42.0<1>:b    r18.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r46.0<1>:f    r6.0<1;1,0>:f                    {Compacted,$5.dst}
        mov (8|M0)               r47.0<1>:f    r7.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r48.0<1>:f    r8.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r50.0<1>:f    r9.0<1;1,0>:f                    {Compacted}
(f0.0)  goto (8|M0)                          L8544                  L8544                
L8200:
(W)     mov (1|M0)               a0.0<1>:ud    r2.5<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r3.0<1>:ud    r2.2<0;1,0>:ud                  
        mul (8|M0)               r8.0<1>:f     r46.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        mul (8|M0)               r9.0<1>:f     r47.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          r4       r3      null:0  a0.0        0x2240E500           {ExBSO,$6} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        mul (8|M0)               r10.0<1>:f    r48.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        mul (8|M0)               r11.0<1>:f    r50.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        math.exp (8|M0)          r12.0<1>:f    r8.0<1;1,0>:f                    {@4,$7}
        math.exp (8|M0)          r13.0<1>:f    r9.0<1;1,0>:f                    {@3,$8}
        add (8|M0)               r12.0<1>:f    r12.0<1;1,0>:f    1.0:f               {Compacted,$7.dst}
        math.exp (8|M0)          r14.0<1>:f    r10.0<1;1,0>:f                   {@3,$9}
        add (8|M0)               r13.0<1>:f    r13.0<1;1,0>:f    1.0:f               {Compacted,$8.dst}
        math.exp (8|M0)          r15.0<1>:f    r11.0<1;1,0>:f                   {@3,$10}
        add (8|M0)               r14.0<1>:f    r14.0<1;1,0>:f    1.0:f               {Compacted,$9.dst}
        add (8|M0)               r15.0<1>:f    r15.0<1;1,0>:f    1.0:f               {Compacted,$10.dst}
        math.inv (8|M0)          r12.0<1>:f    r12.0<1;1,0>:f                   {@4,$11}
        math.inv (8|M0)          r13.0<1>:f    r13.0<1;1,0>:f                   {@3,$12}
        mul (8|M0)               acc0.0<1>:f   r46.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted,$11.dst}
        math.inv (8|M0)          r14.0<1>:f    r14.0<1;1,0>:f                   {@3,$13}
        mul (8|M0)               acc1.0<1>:f   r47.0<1;1,0>:f    r13.0<1;1,0>:f   {Compacted,$12.dst}
        math.inv (8|M0)          r15.0<1>:f    r15.0<1;1,0>:f                   {@3,$14}
        mul (8|M0)               acc2.0<1>:f   r48.0<1;1,0>:f    r14.0<1;1,0>:f   {Compacted,$13.dst}
        mul (8|M0)               acc3.0<1>:f   r50.0<1;1,0>:f    r15.0<1;1,0>:f   {Compacted,$14.dst}
        mul (8|M0)               r46.0<1>:f    acc0.0<1;1,0>:f   r4.0<1;1,0>:f    {Compacted,$6.dst}
        mul (8|M0)               r47.0<1>:f    acc1.0<1;1,0>:f   r5.0<1;1,0>:f    {Compacted}
        mul (8|M0)               r48.0<1>:f    acc2.0<1;1,0>:f   r6.0<1;1,0>:f    {Compacted}
        mul (8|M0)               r50.0<1>:f    acc3.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
L8544:
        join (8|M0)                          L11024                                
L8560:
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r28.6<0;1,0>:ud   r2.0<0;1,0>:ud  
(W)     mov (8|M0)               r5.0<1>:ud    0xFF800000:ud                              {F@3}
(f0.1)  sel (8|M0)               r89.0<1>:f    r46.0<1;1,0>:f    0.0:f              
(f0.1)  sel (8|M0)               r86.0<1>:f    r47.0<1;1,0>:f    0.0:f              
(f0.1)  sel (8|M0)               r84.0<1>:f    r48.0<1;1,0>:f    0.0:f               {F@4}
(f0.1)  sel (8|M0)               r83.0<1>:f    r50.0<1;1,0>:f    0.0:f               {F@4}
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   (abs)r89.0<1;1,0>:f  (abs)r86.0<1;1,0>:f {Compacted,F@3}
        sel (8|M0)    (ge)f0.0   acc1.0<1>:f   (abs)r84.0<1;1,0>:f  (abs)r83.0<1;1,0>:f {Compacted,F@2}
        sel (8|M0)    (ge)f0.0   r5.0<1>:f     acc0.0<1;1,0>:f   acc1.0<1;1,0>:f  {I@1}
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
(W)     sel (4|M0)    (ge)f0.0   r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@1}
(W)     mov (2|M0)               r8.0<1>:ud    r7.2<1;1,0>:ud                   {F@1}
(W)     sel (2|M0)    (ge)f0.0   r9.0<1>:f     r7.0<1;1,0>:f     r8.0<1;1,0>:f    {I@1}
(W)     sel (1|M0)    (ge)f0.0   r28.7<1>:f    r9.0<0;1,0>:f     r9.1<0;1,0>:f    {F@1}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:f     r28.7<0;1,0>:f    0.0:f               {F@1}
(~f1.0) goto (8|M0)                          L8848                  L8848                
L8800:
(W)     math.inv (1|M0)          r2.2<1>:f     r28.7<0;1,0>:f                   {$15}
(W)     mul (1|M0)               r28.6<1>:f    r2.2<0;1,0>:f     32767.0:f               {$15.dst}
        goto (8|M0)                          L8848                  L8872                
L8848:
        join (8|M0)                          L8872                                
L8864:
(W)     mov (1|M0)               r28.6<1>:f    0.0:f                               {Compacted}
L8872:
        join (8|M0)                          L11024                                
L8888:
        cmp (8|M0)    (eq)f0.1   null<1>:w     r29.0<1;1,0>:w    6:w              
(W)     mul (1|M0)               r2.2<1>:f     r28.7<0;1,0>:f    3.051851e-05:f              
        mul (8|M0)               acc0.0<1>:f   r89.0<1;1,0>:f    r28.6<0;1,0>:f   {Compacted,F@2}
        mul (8|M0)               r4.0<1>:f     r86.0<1;1,0>:f    r28.6<0;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   r84.0<1;1,0>:f    r28.6<0;1,0>:f   {Compacted}
        mul (8|M0)               acc3.0<1>:f   r83.0<1;1,0>:f    r28.6<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r28.6<1>:d    r28.0<0;1,0>:d    7:w               {Compacted,F@1}
(f0.1)  sel (8|M0)               r104.0<1>:f   r2.2<0;1,0>:f     r101.0<1;1,0>:f 
(W)     sel (1|M0)    (lt)f0.0   r2.2<1>:ud    r28.6<0;1,0>:ud   r28.5<0;1,0>:ud  {A@1}
        rnde (8|M0)              r7.0<1>:f     acc0.0<1;1,0>:f                  {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r2.2<0;1,0>:d     r2.2<0;1,0>:uw   {A@1}
(W)     mach (1|M0)              r3.0<1>:d     r2.2<0;1,0>:d     r2.1<0;1,0>:d   
        rnde (8|M0)              r9.0<1>:f     r4.0<1;1,0>:f                    {Compacted}
(W)     add (1|M0)               r4.0<1>:d     r3.0<0;1,0>:d     r28.4<0;1,0>:d   {Compacted,A@1}
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r2.1<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
        rnde (8|M0)              r11.0<1>:f    acc2.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r8.0<1>:d     r7.0<1;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r5.0<1>:ud    r2.1<0;1,0>:ud                   {I@2}
        rnde (8|M0)              r13.0<1>:f    acc3.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r10.0<1>:d    r9.0<1;1,0>:f                    {Compacted}
        shr (8|M0)               r15.0<1>:ud   r8.0<1;1,0>:ud    8:w               {I@3}
        mov (8|M0)               r33.0<1>:b    r8.0<4;1,0>:b                   
(W)     send.ugm (1|M0)          r6       r5      null:0  a0.0        0x2240E500           {ExBSO,A@1,$0} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        mov (8|M0)               r12.0<1>:d    r11.0<1;1,0>:f                   {Compacted,F@2}
        mov (8|M0)               r14.0<1>:d    r13.0<1;1,0>:f                   {Compacted,F@1}
        shr (8|M0)               r16.0<1>:ud   r10.0<1;1,0>:ud   8:w              
        shr (8|M0)               r17.0<1>:ud   r12.0<1;1,0>:ud   8:w               {I@3}
        shr (8|M0)               r18.0<1>:ud   r14.0<1;1,0>:ud   8:w               {I@3}
        mov (8|M0)               r32.0<1>:b    r10.0<4;1,0>:b                  
        mov (8|M0)               r37.0<1>:b    r15.0<4;1,0>:b                  
        mov (8|M0)               r31.0<1>:b    r12.0<4;1,0>:b                  
        mov (8|M0)               r30.0<1>:b    r14.0<4;1,0>:b                  
        mov (8|M0)               r36.0<1>:b    r16.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r35.0<1>:b    r17.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r34.0<1>:b    r18.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r52.0<1>:f    r6.0<1;1,0>:f                    {Compacted,$0.dst}
        mov (8|M0)               r54.0<1>:f    r7.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r56.0<1>:f    r8.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r57.0<1>:f    r9.0<1;1,0>:f                    {Compacted}
(f0.0)  goto (8|M0)                          L9736                  L9736                
L9392:
(W)     mov (1|M0)               a0.0<1>:ud    r2.5<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r3.0<1>:ud    r2.1<0;1,0>:ud                  
        mul (8|M0)               r8.0<1>:f     r52.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        mul (8|M0)               r9.0<1>:f     r54.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          r4       r3      null:0  a0.0        0x2240E500           {ExBSO,$1} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        mul (8|M0)               r10.0<1>:f    r56.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        mul (8|M0)               r11.0<1>:f    r57.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        math.exp (8|M0)          r12.0<1>:f    r8.0<1;1,0>:f                    {@4,$2}
        math.exp (8|M0)          r13.0<1>:f    r9.0<1;1,0>:f                    {@3,$3}
        add (8|M0)               r12.0<1>:f    r12.0<1;1,0>:f    1.0:f               {Compacted,$2.dst}
        math.exp (8|M0)          r14.0<1>:f    r10.0<1;1,0>:f                   {@3,$4}
        add (8|M0)               r13.0<1>:f    r13.0<1;1,0>:f    1.0:f               {Compacted,$3.dst}
        math.exp (8|M0)          r15.0<1>:f    r11.0<1;1,0>:f                   {@3,$5}
        add (8|M0)               r14.0<1>:f    r14.0<1;1,0>:f    1.0:f               {Compacted,$4.dst}
        add (8|M0)               r15.0<1>:f    r15.0<1;1,0>:f    1.0:f               {Compacted,$5.dst}
        math.inv (8|M0)          r12.0<1>:f    r12.0<1;1,0>:f                   {@4,$6}
        math.inv (8|M0)          r13.0<1>:f    r13.0<1;1,0>:f                   {@3,$7}
        mul (8|M0)               acc0.0<1>:f   r52.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted,$6.dst}
        math.inv (8|M0)          r14.0<1>:f    r14.0<1;1,0>:f                   {@3,$8}
        mul (8|M0)               acc1.0<1>:f   r54.0<1;1,0>:f    r13.0<1;1,0>:f   {Compacted,$7.dst}
        math.inv (8|M0)          r15.0<1>:f    r15.0<1;1,0>:f                   {@3,$9}
        mul (8|M0)               acc2.0<1>:f   r56.0<1;1,0>:f    r14.0<1;1,0>:f   {Compacted,$8.dst}
        mul (8|M0)               acc3.0<1>:f   r57.0<1;1,0>:f    r15.0<1;1,0>:f   {Compacted,$9.dst}
        mul (8|M0)               r52.0<1>:f    acc0.0<1;1,0>:f   r4.0<1;1,0>:f    {Compacted,$1.dst}
        mul (8|M0)               r54.0<1>:f    acc1.0<1;1,0>:f   r5.0<1;1,0>:f    {Compacted}
        mul (8|M0)               r56.0<1>:f    acc2.0<1;1,0>:f   r6.0<1;1,0>:f    {Compacted}
        mul (8|M0)               r57.0<1>:f    acc3.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
L9736:
        join (8|M0)                          L11024                                
L9752:
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r28.6<0;1,0>:ud   r2.0<0;1,0>:ud  
(W)     mov (8|M0)               r5.0<1>:ud    0xFF800000:ud                              {F@3}
(f0.0)  sel (8|M0)               r93.0<1>:f    r52.0<1;1,0>:f    0.0:f              
(f0.0)  sel (8|M0)               r91.0<1>:f    r54.0<1;1,0>:f    0.0:f              
(f0.0)  sel (8|M0)               r88.0<1>:f    r56.0<1;1,0>:f    0.0:f               {F@4}
(f0.0)  sel (8|M0)               r85.0<1>:f    r57.0<1;1,0>:f    0.0:f               {F@4}
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   (abs)r93.0<1;1,0>:f  (abs)r91.0<1;1,0>:f {Compacted,F@3}
        sel (8|M0)    (ge)f0.0   acc1.0<1>:f   (abs)r88.0<1;1,0>:f  (abs)r85.0<1;1,0>:f {Compacted,F@2}
        sel (8|M0)    (ge)f0.0   r5.0<1>:f     acc0.0<1;1,0>:f   acc1.0<1;1,0>:f  {I@1}
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
(W)     sel (4|M0)    (ge)f0.0   r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@1}
(W)     mov (2|M0)               r8.0<1>:ud    r7.2<1;1,0>:ud                   {F@1}
(W)     sel (2|M0)    (ge)f0.0   r9.0<1>:f     r7.0<1;1,0>:f     r8.0<1;1,0>:f    {I@1}
(W)     sel (1|M0)    (ge)f0.0   r28.4<1>:f    r9.0<0;1,0>:f     r9.1<0;1,0>:f    {F@1}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:f     r28.4<0;1,0>:f    0.0:f               {F@1}
(~f1.1) goto (8|M0)                          L10040                  L10040                
L9992:
(W)     math.inv (1|M0)          r2.1<1>:f     r28.4<0;1,0>:f                   {$10}
(W)     mul (1|M0)               r2.1<1>:f     r2.1<0;1,0>:f     32767.0:f               {$10.dst}
        goto (8|M0)                          L10040                  L10064                
L10040:
        join (8|M0)                          L10064                                
L10056:
(W)     mov (1|M0)               r2.1<1>:f     0.0:f                               {Compacted}
L10064:
        join (8|M0)                          L11024                                
L10080:
        mul (8|M0)               acc0.0<1>:f   r93.0<1;1,0>:f    r2.1<0;1,0>:f    {Compacted,F@1}
        mul (8|M0)               acc1.0<1>:f   r91.0<1;1,0>:f    r2.1<0;1,0>:f    {Compacted}
        mul (8|M0)               acc2.0<1>:f   r88.0<1;1,0>:f    r2.1<0;1,0>:f    {Compacted}
        mul (8|M0)               acc3.0<1>:f   r85.0<1;1,0>:f    r2.1<0;1,0>:f    {Compacted}
        rnde (8|M0)              r7.0<1>:f     acc0.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r9.0<1>:f     acc1.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r11.0<1>:f    acc2.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r13.0<1>:f    acc3.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r8.0<1>:d     r7.0<1;1,0>:f                    {Compacted,F@4}
        mov (8|M0)               r10.0<1>:d    r9.0<1;1,0>:f                    {Compacted,F@3}
        mov (8|M0)               r12.0<1>:d    r11.0<1;1,0>:f                   {Compacted,F@2}
        mov (8|M0)               r14.0<1>:d    r13.0<1;1,0>:f                   {Compacted,F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        shr (8|M0)               r15.0<1>:ud   r8.0<1;1,0>:ud    8:w               {I@5}
        shr (8|M0)               r16.0<1>:ud   r10.0<1;1,0>:ud   8:w               {I@5}
        shr (8|M0)               r17.0<1>:ud   r12.0<1;1,0>:ud   8:w               {I@5}
        shr (8|M0)               r18.0<1>:ud   r14.0<1;1,0>:ud   8:w               {I@5}
        mov (8|M0)               r19.0<1>:b    r61.0<1;1,0>:b                  
        mov (8|M0)               r19.8<1>:b    r60.0<1;1,0>:b                  
        mov (8|M0)               r19.16<1>:b   r59.0<1;1,0>:b                  
        mov (8|M0)               r19.24<1>:b   r58.0<1;1,0>:b                  
        mov (8|M0)               r20.0<1>:b    r45.0<1;1,0>:b                  
        mov (8|M0)               r20.8<1>:b    r44.0<1;1,0>:b                  
        mov (8|M0)               r20.16<1>:b   r43.0<1;1,0>:b                  
        mov (8|M0)               r20.24<1>:b   r42.0<1;1,0>:b                  
        mov (8|M0)               r21.0<1>:b    r37.0<1;1,0>:b                  
        mov (8|M0)               r21.8<1>:b    r36.0<1;1,0>:b                  
        mov (8|M0)               r21.16<1>:b   r35.0<1;1,0>:b                  
        mov (8|M0)               r21.24<1>:b   r34.0<1;1,0>:b                  
        mov (8|M0)               r66.0<1>:d    r29.0<1;1,0>:uw                 
(W)     add3 (1|M0)              r3.0<1>:d     r28.2<0;0>:d      r28.3<0;0>:d      128:w              
        mov (8|M0)               r22.0<1>:b    r15.0<4;1,0>:b                  
        mov (8|M0)               r22.8<1>:b    r16.0<4;1,0>:b                  
        mov (8|M0)               r22.16<1>:b   r17.0<4;1,0>:b                  
        mov (8|M0)               r22.24<1>:b   r18.0<4;1,0>:b                  
        mov (8|M0)               r23.0<1>:b    r55.0<1;1,0>:b                  
(W)     send.ugm (1|M0)          null     r3      r19:4   a0.0        0x2200D704           {ExBSO,A@2,$11} // wr:1+4, rd:0; store.ugm.d64x16t.a32.bss[a0.0]
        add (8|M0)               r3.0<1>:d     r28.0<0;1,0>:d    r66.0<1;1,0>:d   {Compacted,$11.src}
        mov (8|M0)               r23.8<1>:b    r53.0<1;1,0>:b                  
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r3.0<1;1,0>:ud    r2.0<0;1,0>:ud   {I@2}
        mov (8|M0)               r23.16<1>:b   r51.0<1;1,0>:b                  
        mov (8|M0)               r23.24<1>:b   r49.0<1;1,0>:b                  
        mov (8|M0)               r24.0<1>:b    r41.0<1;1,0>:b                  
        mov (8|M0)               r24.8<1>:b    r40.0<1;1,0>:b                  
        mov (8|M0)               r24.16<1>:b   r39.0<1;1,0>:b                  
        mov (8|M0)               r24.24<1>:b   r38.0<1;1,0>:b                  
        mov (8|M0)               r25.0<1>:b    r33.0<1;1,0>:b                  
        mov (8|M0)               r25.8<1>:b    r32.0<1;1,0>:b                  
        mov (8|M0)               r25.16<1>:b   r31.0<1;1,0>:b                  
        mov (8|M0)               r25.24<1>:b   r30.0<1;1,0>:b                  
(W)     add3 (1|M0)              r4.0<1>:d     r28.2<0;0>:d      r28.3<0;0>:d      384:w              
        mov (8|M0)               r26.0<1>:b    r8.0<4;1,0>:b                   
        mov (8|M0)               r26.8<1>:b    r10.0<4;1,0>:b                  
        mov (8|M0)               r26.16<1>:b   r12.0<4;1,0>:b                  
        mov (8|M0)               r26.24<1>:b   r14.0<4;1,0>:b                  
(W)     send.ugm (1|M0)          null     r4      r23:4   a0.0        0x2200D704           {ExBSO,A@1,$12} // wr:1+4, rd:0; store.ugm.d64x16t.a32.bss[a0.0]
(~f1.0) goto (8|M0)                          L11024                  L11024                
L10888:
(W)     mul (1|M0)               acc0.0<1>:d   r28.1<0;1,0>:d    r2.0<0;1,0>:uw   {Compacted}
(W)     mach (1|M0)              r4.0<1>:d     r28.1<0;1,0>:d    r2.0<0;1,0>:d    {Compacted,$12.src}
        cmp (8|M0)    (eq)f0.1   null<1>:w     r29.0<1;1,0>:w    7:w              
        add3 (8|M0)              acc0.0<1>:d   r4.0<0;0>:d       r28.0<0;0>:d      r66.0<1>:d       {I@2}
(W)     mul (1|M0)               r2.1<1>:f     r28.4<0;1,0>:f    3.051851e-05:f              
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        shl (8|M0)               r5.0<1>:d     acc0.0<1;1,0>:d   2:w              
(f0.1)  sel (8|M0)               r3.0<1>:f     r2.1<0;1,0>:f     r104.0<1;1,0>:f  {F@1}
        add (8|M0)               r5.0<1>:d     r2.3<0;1,0>:d     r5.0<1;1,0>:d    {Compacted,I@1}
        send.ugm (8|M0)          null     r5      r3:1    a0.0        0x22000504           {ExBSO,A@1,$13} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L11024:
        join (8|M0)                          L11040                                
L11040:
(W)     mov (8|M0)               r127.0<1>:f   r27.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L11064:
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
