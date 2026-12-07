// moe_router_block(x, w, y, k, n): y[row] = dot(w[row], x), FP32, two rows per thread. SIMD16, eight
// threads per group; baseline moe_router_block.cl.
// Registers: r1 arguments (r1.0 x, r1.2 w, r1.4 y, r1.6 k, r1.7 n); r3.2 first row, r7.1 second row;
// r4 lane ids; r7.5 x base; r3.5 first row's base, r7.3 second row's base; r7.7 i;
// r22 block of x, r24/r32 blocks of the two rows; r12/r10 their partial sums per lane.
// first = (group*8 + thread)*2; threads past n end at once.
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
(~f1.0) goto (16|M0)                         L1680                  L1680                
// Row addresses; the second row is clamped to n - 1.
L152:
(W)     add (1|M0)               r3.3<1>:d     r1.7<0;1,0>:d     -1:w              
(W)     or (1|M0)                r7.1<1>:d     r3.2<0;1,0>:d     1:w              
(W)     sel (1|M0)    (lt)f0.0   r3.4<1>:ud    r3.2<0;1,0>:ud    r3.3<0;1,0>:ud   {I@2}
(W)     sel (1|M0)    (lt)f0.0   r7.2<1>:ud    r7.1<0;1,0>:ud    r3.3<0;1,0>:ud   {I@2}
(W)     mul (1|M0)               acc0.0<1>:ud  r3.4<0;1,0>:ud    r1.12<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r6.0<1>:ud    r3.4<0;1,0>:ud    r1.6<0;1,0>:ud   {AccWrEn}
(W)     cmp (16|M0)   (eq)f0.1   null<1>:d     r1.6<0;1,0>:d     0:w              
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r7.2<0;1,0>:ud    r1.12<0;1,0>:uw  {I@5}
(W)     mach (1|M0)              r9.0<1>:ud    r7.2<0;1,0>:ud    r1.6<0;1,0>:ud   {AccWrEn}
(W)     mov (8|M0)               r4.0<1>:w     0x76543210:v                              
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r3.7<1>:d     r1.2<0;1,0>:d                   
(W)     mov (1|M0)               r7.0<1>:d     r1.3<0;1,0>:d                   
(W)     mov (1|M0)               r3.6<1>:d     r6.0<0;1,0>:d                    {I@7}
(W)     mov (1|M0)               r3.5<1>:ud    r5.0<0;1,0>:ud                   {I@7}
(W)     mov (1|M0)               r7.4<1>:d     r9.0<0;1,0>:d                    {I@7}
(W)     add (8|M0)               r4.8<1>:w     r4.0<1;1,0>:w     8:w               {I@7}
(W)     mov (1|M0)               r7.3<1>:ud    r8.0<0;1,0>:ud                   {I@7}
(~f0.1) goto (16|M0)                         L496                  L496                
L456:
        mov (16|M0)              r10.0<1>:ud   0x0:ud                             
        mov (16|M0)              r12.0<1>:f    0.0:f                               {Compacted}
        goto (16|M0)                         L496                  L1136                
L496:
        join (16|M0)                         L1136                                
// Sums = 0, i = 0.
L512:
        mov (16|M0)              r10.0<1>:f    0.0:f                               {Compacted,I@3}
        mov (16|M0)              r12.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r7.5<1>:d     r1.0<0;1,0>:d                   
(W)     mov (1|M0)               r7.6<1>:d     r1.1<0;1,0>:d                   
(W)     mov (1|M0)               r7.7<1>:d     0:w                              
// Loop over k in blocks of 16 floats, one per lane.
L576:
(W)     shl (1|M0)               r14.0<1>:d    r7.7<0;1,0>:d     2:w               {Compacted,I@1}
(W)     shr (1|M0)               r16.0<1>:ud   r7.7<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r15.0<1>:ud   r14.0<0;1,0>:ud   r7.5<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r18.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r19.0<1>:ud   r3.5<0;1,0>:ud    r7.7<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r14.2<2>:d    r15.0<0;1,0>:d                   {I@3}
(W)     shl (1|M0)               r14.4<1>:d    r19.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     mov (1|M0)               r20.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r21.0<1>:ud   r14.4<0;1,0>:ud   r3.7<0;1,0>:ud   {AccWrEn,I@2}
(W)     add (1|M0)               r14.1<1>:ud   r20.0<0;1,0>:ud   r3.6<0;1,0>:ud   {I@2}
(W)     mov (1|M0)               r26.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r28.0<1>:ud   r7.3<0;1,0>:ud    r7.7<0;1,0>:ud   {AccWrEn}
(W)     shr (1|M0)               r14.5<1>:ud   r19.0<0;1,0>:ud   30:w              
(W)     mov (1|M0)               r29.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r15.1<1>:d    r28.0<0;1,0>:d    2:w               {Compacted,I@3}
(W)     add (1|M0)               r14.7<1>:ud   r29.0<0;1,0>:ud   r7.4<0;1,0>:ud   {I@2}
(W)     shl (1|M0)               r14.6<1>:d    r14.1<0;1,0>:d    2:w              
(W)     shr (1|M0)               r15.4<1>:ud   r28.0<0;1,0>:ud   30:w              
(W)     addc (1|M0)              r30.0<1>:ud   r15.1<0;1,0>:ud   r3.7<0;1,0>:ud   {AccWrEn,I@4}
(W)     shl (1|M0)               r15.5<1>:d    r14.7<0;1,0>:d    2:w               {I@4}
(W)     or (1|M0)                r16.1<1>:d    r14.6<0;1,0>:d    r14.5<0;1,0>:d   {I@4}
(W)     mov (1|M0)               r31.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     or (1|M0)                r16.2<1>:d    r15.5<0;1,0>:d    r15.4<0;1,0>:d   {I@3}
(W)     add3 (1|M0)              r14.3<2>:ud   r18.0<0;0>:ud     r16.0<0;0>:ud     r7.6<0>:ud      
(W)     mov (1|M0)               r15.2<2>:d    r21.0<0;1,0>:d                  
(W)     mov (1|M0)               r15.6<2>:d    r30.0<0;1,0>:d                  
(W)     add3 (1|M0)              r15.3<2>:ud   r26.0<0;0>:ud     r16.1<0;0>:ud     r7.0<0>:ud       {I@6}
(W)     add3 (1|M0)              r15.7<2>:ud   r31.0<0;0>:ud     r16.2<0;0>:ud     r7.0<0>:ud       {I@5}
(W)     mov (2|M0)               r17.0<1>:ud   r14.2<1;1,0>:ud                  {I@5}
(W)     mov (2|M0)               r27.0<1>:ud   r15.2<1;1,0>:ud                  {I@3}
(W)     mov (2|M0)               r34.0<1>:ud   r15.6<1;1,0>:ud                  {I@3}
// Block load of 16 floats of x (64 bytes).
(W)     send.ugm (1|M0)          r22      r17     null:0  0x0            0x0220D580           {A@3,$0} // wr:1+0, rd:2; load.ugm.d32x16t.a64
// Block load of the first row's 16 weights.
(W)     send.ugm (1|M0)          r24      r27     null:0  0x0            0x0220D580           {A@2,$1} // wr:1+0, rd:2; load.ugm.d32x16t.a64
// Block load of the second row's 16 weights.
(W)     send.ugm (1|M0)          r32      r34     null:0  0x0            0x0220D580           {A@1,$2} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     add (1|M0)               r7.7<1>:d     r7.7<0;1,0>:d     16:w              
(W)     cmp (16|M0)   (lt)f1.1   null<1>:d     r7.7<0;1,0>:ud    r1.6<0;1,0>:ud   {I@1}
// Wait for x and the first row; the second row's load is covered by the mad's dependency.
        sync.allwr                           ($0,$1)                
        mad (16|M0)              r12.0<1>:f    r12.0<1;0>:f      r22.0<1;0>:f      r24.0<1>:f       {Compacted,F@1}
        mad (16|M0)              r10.0<1>:f    r10.0<1;0>:f      r22.0<1;0>:f      r32.0<1>:f       {Compacted,$2.dst}
(f1.1)  goto.b (16|M0)                       L1136                  L576                
// Reduce the first row's sum over the lanes; lane 0 stores it.
L1136:
        join (16|M0)                         L1680                                
L1152:
(W)     mov (16|M0)              r37.0<1>:ud   0x0:ud                             
        mov (16|M0)              r37.0<1>:ud   r12.0<1;1,0>:ud                  {F@2}
(W)     add (8|M0)               r35.0<1>:f    r37.0<1;1,0>:f    r38.0<1;1,0>:f   {Compacted,I@1}
        cmp (16|M0)   (eq)f0.0   null<1>:w     r4.0<1;1,0>:w     0:w              
(W)     mov (4|M0)               r49.0<1>:ud   r35.4<1;1,0>:ud                  {F@1}
(W)     add (4|M0)               r39.0<1>:f    r35.0<1;1,0>:f    r49.0<1;1,0>:f   {I@1}
(W)     add (1|M0)               r16.3<1>:f    r39.0<0;1,0>:f    r39.2<0;1,0>:f   {F@1}
(W)     add (1|M0)               r16.4<1>:f    r39.1<0;1,0>:f    r39.3<0;1,0>:f  
(W)     add (1|M0)               r36.0<1>:f    r16.3<0;1,0>:f    r16.4<0;1,0>:f   {F@1}
(~f0.0) goto (16|M0)                         L1400                  L1400                
L1304:
(W)     shl (1|M0)               r16.5<1>:d    r3.2<0;1,0>:d     2:w              
(W)     shr (1|M0)               r16.6<1>:ud   r3.2<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r40.0<1>:ud   r16.5<0;1,0>:ud   r1.4<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r42.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r44.0<2>:f    r40.0<0;1,0>:f                   {Compacted,I@2}
(W)     add3 (1|M0)              r44.1<2>:ud   r42.0<0;0>:ud     r16.6<0;0>:ud     r1.5<0>:ud       {I@1}
// Store y[first], one dword.
(W)     send.ugm (1|M0)          null     r44     r36:1   0x0            0x02008584           {A@1,$3} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L1400:
        join (16|M0)                         L1680                                
// The second row, stored only if it is below n.
L1416:
(W)     mov (16|M0)              r47.0<1>:ud   0x0:ud                             
        mov (16|M0)              r47.0<1>:ud   r10.0<1;1,0>:ud                 
(W)     cmp (16|M0)   (lt)f0.0   null<1>:d     r7.1<0;1,0>:ud    r1.7<0;1,0>:ud  
(W)     add (8|M0)               r41.0<1>:f    r47.0<1;1,0>:f    r48.0<1;1,0>:f   {Compacted,I@2}
(W)     mov (4|M0)               r51.0<1>:ud   r41.4<1;1,0>:ud                  {F@1}
(f0.0)  cmp (16|M0)   (eq)f0.0   null<1>:w     r4.0<1;1,0>:w     0:w              
(W)     add (4|M0)               r43.0<1>:f    r41.0<1;1,0>:f    r51.0<1;1,0>:f   {I@2}
(W)     add (1|M0)               r17.2<1>:f    r43.0<0;1,0>:f    r43.2<0;1,0>:f   {F@1}
(W)     add (1|M0)               r17.3<1>:f    r43.1<0;1,0>:f    r43.3<0;1,0>:f  
(W)     add (1|M0)               r46.0<1>:f    r17.2<0;1,0>:f    r17.3<0;1,0>:f   {F@1}
(~f0.0) goto (16|M0)                         L1680                  L1680                
L1584:
(W)     shl (1|M0)               r16.7<1>:d    r7.1<0;1,0>:d     2:w              
(W)     shr (1|M0)               r17.4<1>:ud   r7.1<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r45.0<1>:ud   r16.7<0;1,0>:ud   r1.4<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r50.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r52.0<2>:f    r45.0<0;1,0>:f                   {Compacted,I@2}
(W)     add3 (1|M0)              r52.1<2>:ud   r50.0<0;0>:ud     r17.4<0;0>:ud     r1.5<0>:ud       {I@1}
// Store y[first + 1], one dword.
(W)     send.ugm (1|M0)          null     r52     r46:1   0x0            0x02008584           {A@1,$4} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L1680:
        join (16|M0)                         L1696                                
// End of thread.
L1696:
(W)     mov (8|M0)               r127.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L1720:
(W)     mov (16|M0)              null<1>:ud    0xB1E626E8:ud                             
(W)     mov (16|M0)              null<1>:ud    0x6AD56104:ud                             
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
