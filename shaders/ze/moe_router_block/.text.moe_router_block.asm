// moe_router_block(x, w, y, k, n): y[row] = dot(w[row], x), FP32. SIMD16; two rows per thread, 16 values
// per step, the three block-read addresses advanced each step. Baseline moe_router_block.cl.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     mov (8|M0)               r2.0<1>:ud    r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     shl (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     4:w               {Compacted,A@1}
(W)     shl (1|M0)               r3.1<1>:d     r2.8<0;1,0>:ub    1:w              
(W)     add (1|M0)               r3.2<1>:d     r3.0<0;1,0>:d     r3.1<0;1,0>:d    {I@1}
(W)     cmp (16|M0)   (lt)f1.0   null<1>:d     r3.2<0;1,0>:ud    r1.7<0;1,0>:ud   {I@1}
(~f1.0) goto (16|M0)                         L1624                  L1624                
L152:
(W)     add (1|M0)               r3.3<1>:d     r1.7<0;1,0>:d     -1:w              
(W)     or (1|M0)                r7.2<1>:d     r3.2<0;1,0>:d     1:w              
(W)     sel (1|M0)    (lt)f0.0   r3.4<1>:ud    r3.2<0;1,0>:ud    r3.3<0;1,0>:ud   {I@2}
(W)     sel (1|M0)    (lt)f0.0   r7.3<1>:ud    r7.2<0;1,0>:ud    r3.3<0;1,0>:ud   {I@2}
(W)     mul (1|M0)               acc0.0<1>:ud  r3.4<0;1,0>:ud    r1.12<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r6.0<1>:ud    r3.4<0;1,0>:ud    r1.6<0;1,0>:ud   {AccWrEn}
(W)     cmp (16|M0)   (eq)f0.1   null<1>:d     r1.6<0;1,0>:d     0:w              
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r3.7<1>:d     r6.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r3.5<1>:d     r5.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r3.6<1>:ud    r5.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r8.0<1>:ud    r3.5<0;1,0>:ud    r1.2<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (8|M0)               r4.0<1>:w     0x76543210:v                              
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r7.3<0;1,0>:ud    r1.12<0;1,0>:uw 
(W)     mach (1|M0)              r11.0<1>:ud   r7.3<0;1,0>:ud    r1.6<0;1,0>:ud   {AccWrEn}
(W)     or (1|M0)                r7.0<1>:d     r3.7<0;1,0>:d     r3.6<0;1,0>:d    {I@6}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r7.6<1>:d     r11.0<0;1,0>:d    2:w               {Compacted,I@3}
(W)     shl (1|M0)               r7.4<1>:d     r10.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r7.5<1>:ud    r10.0<0;1,0>:ud   30:w              
(W)     addc (1|M0)              r12.0<1>:ud   r7.4<0;1,0>:ud    r1.2<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r7.7<1>:d     r7.6<0;1,0>:d     r7.5<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r13.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (8|M0)               r4.8<1>:w     r4.0<1;1,0>:w     8:w              
(W)     add3 (1|M0)              r7.1<1>:ud    r9.0<0;0>:ud      r7.0<0;0>:ud      r1.3<0>:ud      
(W)     add3 (1|M0)              r8.1<1>:ud    r13.0<0;0>:ud     r7.7<0;0>:ud      r1.3<0>:ud       {I@3}
(~f0.1) goto (16|M0)                         L576                  L576                
L536:
        mov (16|M0)              r14.0<1>:ud   0x0:ud                             
        mov (16|M0)              r16.0<1>:f    0.0:f                               {Compacted}
        goto (16|M0)                         L576                  L1080                
L576:
        join (16|M0)                         L1080                                
L592:
        mov (16|M0)              r14.0<1>:f    0.0:f                               {Compacted,I@3}
        mov (16|M0)              r16.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r12.4<1>:d    r12.0<0;1,0>:d                  
(W)     mov (1|M0)               r12.5<1>:d    r8.0<0;1,0>:d                   
(W)     mov (1|M0)               r8.2<1>:d     0:w                              
// Loop over the k / 16 blocks.
L656:
(W)     mov (1|M0)               r8.4<2>:d     r12.5<0;1,0>:d                   {I@2}
(W)     mov (1|M0)               r8.5<2>:d     r7.1<0;1,0>:d                   
(W)     mov (1|M0)               r8.6<2>:d     r12.4<0;1,0>:d                  
(W)     mov (1|M0)               r8.7<2>:d     r8.1<0;1,0>:d                   
(W)     mov (2|M0)               r18.0<1>:f    r1.0<1;1,0>:f                    {Compacted}
(W)     mov (2|M0)               r19.0<1>:ud   r8.4<1;1,0>:ud                   {I@3}
(W)     mov (2|M0)               r21.0<1>:ud   r8.6<1;1,0>:ud                   {I@2}
        sync.nop                             null                             {Compacted,F@1}
// Block read: 16 floats (x or a row).
(W)     send.ugm (1|M0)          r22      r18     null:0  0x0            0x0220D580           {$0} // wr:1+0, rd:2; load.ugm.d32x16t.a64
// Block read: 16 floats of a row or x.
(W)     send.ugm (1|M0)          r24      r19     null:0  0x0            0x0220D580           {A@2,$1} // wr:1+0, rd:2; load.ugm.d32x16t.a64
// Block read: 16 floats of a row or x.
(W)     send.ugm (1|M0)          r28      r21     null:0  0x0            0x0220D580           {A@1,$2} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     addc (1|M0)              r47.0<1>:ud   r12.5<0;1,0>:ud   0x40:ud              {AccWrEn}
(W)     add (1|M0)               r8.2<1>:d     r8.2<0;1,0>:d     16:w              
(W)     mov (1|M0)               r20.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r45.0<1>:ud   r12.4<0;1,0>:ud   0x40:ud              {AccWrEn}
(W)     cmp (16|M0)   (lt)f1.1   null<1>:d     r8.2<0;1,0>:ud    r1.6<0;1,0>:ud   {I@3}
(W)     mov (1|M0)               r26.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r27.0<1>:ud   r1.0<0;1,0>:ud    0x40:ud              {AccWrEn}
(W)     mov (1|M0)               r45.1<1>:ud   r47.0<0;1,0>:ud                 
(W)     mov (1|M0)               r30.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r7.1<1>:ud    r20.0<0;1,0>:ud   r7.1<0;1,0>:ud   {I@7}
(W)     add (1|M0)               r8.1<1>:ud    r26.0<0;1,0>:ud   r8.1<0;1,0>:ud   {I@5}
(W)     add (1|M0)               r8.3<1>:ud    r30.0<0;1,0>:ud   r1.1<0;1,0>:ud   {I@3}
        sync.nop                             null                             {Compacted,$1.dst}
        mad (16|M0)              r16.0<1>:f    r16.0<1;0>:f      r22.0<1;0>:f      r24.0<1>:f       {Compacted,$0.dst}
        mad (16|M0)              r14.0<1>:f    r14.0<1;0>:f      r22.0<1;0>:f      r28.0<1>:f       {Compacted,$2.dst}
(~f1.1) goto (16|M0)                         L1080                  L1080                
L1024:
(W)     mov (1|M0)               r1.0<2>:f     r27.0<0;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r1.1<2>:d     r8.3<0;1,0>:d                    {I@2}
(W)     mov (2|M0)               r12.4<1>:d    r45.0<1;1,0>:d                  
// Next block.
(W)     jmpi                                 L656                                
L1080:
        join (16|M0)                         L1624                                
L1096:
(W)     mov (16|M0)              r33.0<1>:ud   0x0:ud                             
        mov (16|M0)              r33.0<1>:ud   r16.0<1;1,0>:ud                  {F@3}
(W)     add (8|M0)               r31.0<1>:f    r33.0<1;1,0>:f    r34.0<1;1,0>:f   {Compacted,I@1}
        cmp (16|M0)   (eq)f0.0   null<1>:w     r4.0<1;1,0>:w     0:w              
(W)     mov (4|M0)               r49.0<1>:ud   r31.4<1;1,0>:ud                  {F@1}
(W)     add (4|M0)               r35.0<1>:f    r31.0<1;1,0>:f    r49.0<1;1,0>:f   {I@1}
(W)     add (1|M0)               r9.1<1>:f     r35.0<0;1,0>:f    r35.2<0;1,0>:f   {F@1}
(W)     add (1|M0)               r9.2<1>:f     r35.1<0;1,0>:f    r35.3<0;1,0>:f  
(W)     add (1|M0)               r32.0<1>:f    r9.1<0;1,0>:f     r9.2<0;1,0>:f    {F@1}
(~f0.0) goto (16|M0)                         L1344                  L1344                
L1248:
(W)     shl (1|M0)               r9.3<1>:d     r3.2<0;1,0>:d     2:w              
(W)     shr (1|M0)               r9.4<1>:ud    r3.2<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r36.0<1>:ud   r9.3<0;1,0>:ud    r1.4<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r38.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r40.0<2>:f    r36.0<0;1,0>:f                   {Compacted,I@2}
(W)     add3 (1|M0)              r40.1<2>:ud   r38.0<0;0>:ud     r9.4<0;0>:ud      r1.5<0>:ud       {I@1}
// Lane 0 stores a row's sum.
(W)     send.ugm (1|M0)          null     r40     r32:1   0x0            0x02008584           {A@1,$3} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L1344:
        join (16|M0)                         L1624                                
L1360:
(W)     mov (16|M0)              r43.0<1>:ud   0x0:ud                             
        mov (16|M0)              r43.0<1>:ud   r14.0<1;1,0>:ud                 
(W)     cmp (16|M0)   (lt)f0.0   null<1>:d     r7.2<0;1,0>:ud    r1.7<0;1,0>:ud  
(W)     add (8|M0)               r37.0<1>:f    r43.0<1;1,0>:f    r44.0<1;1,0>:f   {Compacted,I@2}
(W)     mov (4|M0)               r50.0<1>:ud   r37.4<1;1,0>:ud                  {F@1}
(f0.0)  cmp (16|M0)   (eq)f0.0   null<1>:w     r4.0<1;1,0>:w     0:w              
(W)     add (4|M0)               r39.0<1>:f    r37.0<1;1,0>:f    r50.0<1;1,0>:f   {I@2}
(W)     add (1|M0)               r9.5<1>:f     r39.0<0;1,0>:f    r39.2<0;1,0>:f   {F@1}
(W)     add (1|M0)               r9.6<1>:f     r39.1<0;1,0>:f    r39.3<0;1,0>:f  
(W)     add (1|M0)               r42.0<1>:f    r9.5<0;1,0>:f     r9.6<0;1,0>:f    {F@1}
(~f0.0) goto (16|M0)                         L1624                  L1624                
L1528:
(W)     shl (1|M0)               r9.7<1>:d     r7.2<0;1,0>:d     2:w              
(W)     shr (1|M0)               r12.1<1>:ud   r7.2<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r41.0<1>:ud   r9.7<0;1,0>:ud    r1.4<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r46.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r48.0<2>:f    r41.0<0;1,0>:f                   {Compacted,I@2}
(W)     add3 (1|M0)              r48.1<2>:ud   r46.0<0;0>:ud     r12.1<0;0>:ud     r1.5<0>:ud       {I@1}
// Lane 0 stores a row's sum.
(W)     send.ugm (1|M0)          null     r48     r42:1   0x0            0x02008584           {A@1,$4} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L1624:
        join (16|M0)                         L1640                                
L1640:
(W)     mov (8|M0)               r127.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
// End of thread.
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L1664:
(W)     mov (16|M0)              null<1>:ud    0x7370DED8:ud                             
(W)     mov (16|M0)              null<1>:ud    0x2A391A56:ud                             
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
