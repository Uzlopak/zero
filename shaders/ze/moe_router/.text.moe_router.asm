// moe_router: y[row] = dot(w[row], x) in FP32; eight rows per group of 128.
// Source of truth (bootstrapped from ../moe_router.cl). SIMD16 logical, stateless 64-bit addressing.
// Arguments: r1.0 = x, r1.2 = w, r1.4 = y (each 64-bit), r1.6 = k, r1.7 = n. r3.1 = row.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     mov (8|M0)               r2.0<1>:ud    r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     shl (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     3:w               {Compacted,A@1}
// Row = group * 8 + subgroup; rows >= n exit.
(W)     add (1|M0)               r3.1<1>:d     r2.8<0;1,0>:ub    r3.0<0;1,0>:d    {I@1}
(W)     cmp (16|M0)   (lt)f1.0   null<1>:d     r3.1<0;1,0>:ud    r1.7<0;1,0>:ud   {I@1}
(~f1.0) goto (16|M0)                         L1096                  L1096                
L136:
(W)     mov (8|M0)               r4.0<1>:w     0x76543210:v                              
(W)     add (8|M0)               r4.8<1>:w     r4.0<1;1,0>:w     8:w               {I@1}
        mov (16|M0)              r5.0<1>:d     r4.0<1;1,0>:uw                   {I@1}
        cmp (16|M0)   (gt)f0.1   null<1>:d     r1.6<0;1,0>:ud    r5.0<1;1,0>:ud   {I@1}
(f0.1)  goto (16|M0)                         L248                  L248                
L216:
        mov (16|M0)              r7.0<1>:ud    0x0:ud                             
        goto (16|M0)                         L248                  L832                
L248:
        join (16|M0)                         L832                                
L264:
(W)     mul (1|M0)               acc0.0<1>:ud  r3.1<0;1,0>:ud    r1.12<0;1,0>:uw 
(W)     mach (1|M0)              r10.0<1>:ud   r3.1<0;1,0>:ud    r1.6<0;1,0>:ud   {AccWrEn}
        mov (16|M0)              r7.0<1>:f     0.0:f                               {Compacted,I@5}
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r3.4<1>:d     r1.2<0;1,0>:d                   
(W)     mov (1|M0)               r3.5<1>:d     r1.3<0;1,0>:d                   
(W)     mov (1|M0)               r3.6<1>:d     r1.0<0;1,0>:d                   
(W)     mov (1|M0)               r3.7<1>:d     r1.1<0;1,0>:d                   
(W)     mov (1|M0)               r3.3<1>:d     r10.0<0;1,0>:d                   {I@6}
(W)     mov (1|M0)               r3.2<1>:ud    r9.0<0;1,0>:ud                   {I@6}
// Loop over i = lane, lane + 16, ... < k.
L408:
        addc (8|M0)              r11.0<1>:ud   r3.2<0;1,0>:ud    r5.0<1;1,0>:ud   {AccWrEn,Compacted,I@1}
        shl (16|M0)              r28.0<1>:d    r5.0<1;1,0>:d     2:w               {Compacted}
        add (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud  r3.3<0;1,0>:ud  
        addc (8|M8)              r12.0<1>:ud   r3.2<0;1,0>:ud    r6.0<1;1,0>:ud   {AccWrEn}
        shr (16|M0)              r40.0<1>:ud   r5.0<1;1,0>:ud    30:w              
        shl (16|M0)              r13.0<1>:d    r11.0<1;1,0>:d    2:w               {Compacted,I@2}
        add (8|M8)               r17.0<1>:ud   acc0.0<1;1,0>:ud  r3.3<0;1,0>:ud  
        addc (8|M0)              r18.0<1>:ud   r13.0<1;1,0>:ud   r3.4<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        shr (16|M0)              r11.0<1>:ud   r11.0<1;1,0>:ud   30:w              
        mov (8|M0)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r19.0<1>:ud   r14.0<1;1,0>:ud   r3.4<0;1,0>:ud   {AccWrEn}
        shl (16|M0)              r16.0<1>:d    r16.0<1;1,0>:d    2:w               {Compacted,I@5}
        mov (8|M8)               r23.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r30.0<1>:ud   r28.0<1;1,0>:ud   r3.6<0;1,0>:ud   {AccWrEn,Compacted}
        or (16|M0)               r16.0<1>:d    r16.0<1;1,0>:d    r11.0<1;1,0>:d   {Compacted,I@3}
        mov (8|M0)               r15.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r31.0<1>:ud   r29.0<1;1,0>:ud   r3.6<0;1,0>:ud   {AccWrEn}
        add3 (8|M0)              r24.1<2>:ud   r22.0<1;0>:ud     r16.0<1;0>:ud     r3.5<0>:ud       {I@3}
        mov (8|M8)               r34.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M8)              r26.1<2>:ud   r23.0<1;0>:ud     r17.0<1;0>:ud     r3.5<0>:ud      
        add3 (8|M0)              r35.1<2>:ud   r15.0<1;0>:ud     r40.0<1;0>:ud     r3.7<0>:ud       {I@5}
        mov (8|M0)               r24.0<2>:d    r18.0<1;1,0>:d                  
        mov (8|M8)               r26.0<2>:d    r19.0<1;1,0>:d                  
        add3 (8|M8)              r37.1<2>:ud   r34.0<1;0>:ud     r41.0<1;0>:ud     r3.7<0>:ud       {I@5}
        mov (8|M0)               r35.0<2>:d    r30.0<1;1,0>:d                  
        mov (8|M8)               r37.0<2>:d    r31.0<1;1,0>:d                  
// send: load w[row][i], then x[i]; fused multiply-add into the lane sum.
        send.ugm (16|M0)         r20      r24     null:0  0x0            0x08200580           {A@4,$0} // wr:4+0, rd:2; load.ugm.d32.a64
        send.ugm (16|M0)         r46      r35     null:0  0x0            0x08200580           {A@1,$1} // wr:4+0, rd:2; load.ugm.d32.a64
        add (16|M0)              r5.0<1>:d     r5.0<1;1,0>:d     16:w               {Compacted}
        cmp (16|M0)   (lt)f1.1   null<1>:d     r5.0<1;1,0>:ud    r1.6<0;1,0>:ud   {I@1}
        sync.allwr                           ($0,$1)                
        mad (16|M0)              r7.0<1>:f     r7.0<1;0>:f       r46.0<1;0>:f      r20.0<1>:f       {Compacted,F@1}
(f1.1)  goto.b (16|M0)                       L832                  L408                
L832:
        join (16|M0)                         L1096                                
// Reduce the lanes.
L848:
(W)     mov (16|M0)              r42.0<1>:ud   0x0:ud                             
        mov (16|M0)              r42.0<1>:ud   r7.0<1;1,0>:ud                   {F@1}
(W)     add (8|M0)               r33.0<1>:f    r42.0<1;1,0>:f    r43.0<1;1,0>:f   {Compacted,I@1}
        cmp (16|M0)   (eq)f0.0   null<1>:w     r4.0<1;1,0>:w     0:w              
(W)     mov (4|M0)               r49.0<1>:ud   r33.4<1;1,0>:ud                  {F@1}
(W)     add (4|M0)               r39.0<1>:f    r33.0<1;1,0>:f    r49.0<1;1,0>:f   {I@1}
(W)     add (1|M0)               r32.1<1>:f    r39.0<0;1,0>:f    r39.2<0;1,0>:f   {F@1}
(W)     add (1|M0)               r32.2<1>:f    r39.1<0;1,0>:f    r39.3<0;1,0>:f  
(W)     add (1|M0)               r32.0<1>:f    r32.1<0;1,0>:f    r32.2<0;1,0>:f   {F@1}
(~f0.0) goto (16|M0)                         L1096                  L1096                
L1000:
(W)     shl (1|M0)               r32.3<1>:d    r3.1<0;1,0>:d     2:w              
(W)     shr (1|M0)               r39.4<1>:ud   r3.1<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r44.0<1>:ud   r32.3<0;1,0>:ud   r1.4<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r45.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r48.0<2>:f    r44.0<0;1,0>:f                   {Compacted,I@2}
(W)     add3 (1|M0)              r48.1<2>:ud   r45.0<0;0>:ud     r39.4<0;0>:ud     r1.5<0>:ud       {I@1}
// send: lane 0 stores y[row].
(W)     send.ugm (1|M0)          null     r48     r32:1   0x0            0x02008584           {A@1,$2} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L1096:
        join (16|M0)                         L1112                                
L1112:
(W)     mov (8|M0)               r127.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
// End of thread.
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L1136:
(W)     mov (16|M0)              null<1>:ud    0x44FEA1AE:ud                             
(W)     mov (16|M0)              null<1>:ud    0xB1DCF7DD:ud                             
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
