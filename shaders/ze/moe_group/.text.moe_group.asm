// moe_group(routes, counts, order, tokens, used, capacity): per expert, the tokens of a batch that chose
// it. SIMD16, one lane per expert; baseline moe_group.cl.
// Registers: r6 lane's expert; r8 its count; r10 expert * capacity; r12.5 token t; r3.5 slot s;
// r33 t * 2 * used; r13 the route entry (uniform).
// Setup: payload and arguments, expert = global id.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     and (1|M0)               r127.0<1>:uw  r0.4<0;1,0>:uw    0xFF:uw             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x20:ud              {I@2}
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
(W)     send.dc0 (8|M0)          r5       r127    null:0  0x0            0x021842FD           {A@1,$2} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r2.0<1>:ud    r0.0<1;1,0>:ud                   {$0.dst}
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     cmp (16|M0)   (eq)f1.1   null<1>:d     r5.2<0;1,0>:d     0:w               {A@1}
        sync.nop                             null                             {Compacted,$1.dst}
(W)     shl (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     4:w               {Compacted,I@3}
        add3 (16|M0)             r6.0<1>:d     r3.0<0;0>:d       r1.0<1;0>:uw      r4.0<0>:d        {I@1}
(~f1.1) goto (16|M0)                         L400                  L400                
// No tokens: count = 0.
L368:
        mov (16|M0)              r8.0<1>:d     0:w                              
        goto (16|M0)                         L400                  L1120                
L400:
        join (16|M0)                         L1120                                
// count = 0, base of the expert's list, t = 0.
L416:
(W)     mul (8|M0)               acc0.0<1>:d   r6.0<1;1,0>:d     r5.8<0;1,0>:uw   {Compacted,I@5}
(W)     cmp (16|M0)   (eq)f1.1   null<1>:d     r5.3<0;1,0>:d     0:w              
        mov (16|M0)              r8.0<1>:d     0:w                              
        mach (8|M0)              r10.0<1>:d    r6.0<1;1,0>:d     r5.4<0;1,0>:d    {Compacted}
(W)     mul (8|M8)               acc0.0<1>:d   r7.0<1;1,0>:d     r5.8<0;1,0>:uw  
(W)     mov (1|M0)               r3.1<1>:d     r4.4<0;1,0>:d                   
(W)     mov (1|M0)               r3.2<1>:d     r4.5<0;1,0>:d                   
(W)     mov (1|M0)               r3.3<1>:d     r5.0<0;1,0>:d                   
(W)     mov (1|M0)               r3.4<1>:d     r5.1<0;1,0>:d                   
(W)     mov (1|M0)               r12.5<1>:d    0:w                              
        mach (8|M8)              r11.0<1>:d    r7.0<1;1,0>:d     r5.4<0;1,0>:d    {Compacted}
// Token loop.
L568:
(f1.1)  goto (16|M0)                         L1056                  L1056                
// Base index of token t's record.
L584:
(W)     shl (1|M0)               r12.4<1>:d    r12.5<0;1,0>:d    1:w               {I@3}
(W)     mov (1|M0)               r3.5<1>:d     0:w                              
(W)     mul (2|M0)               acc0.0<1>:d   r12.4<1;1,0>:d    r5.6<0;1,0>:uw   {I@2}
(W)     mach (2|M0)              r33.0<1>:d    r12.4<1;1,0>:d    r5.3<0;1,0>:d   
// Slot loop over the token's `used` expert indices.
L648:
(W)     add (1|M0)               r3.6<1>:d     r33.0<0;1,0>:d    r3.5<0;1,0>:d    {I@1}
(W)     shl (1|M0)               r3.7<1>:d     r3.6<0;1,0>:d     2:w               {I@1}
(W)     shr (1|M0)               r4.3<1>:ud    r3.6<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r12.0<1>:ud   r3.7<0;1,0>:ud    r3.1<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r14.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r16.0<2>:f    r12.0<0;1,0>:f                   {Compacted,I@2}
(W)     add3 (1|M0)              r16.1<2>:ud   r14.0<0;0>:ud     r4.3<0;0>:ud      r3.2<0>:ud       {I@1}
// Load routes[t * 2 * used + s], one dword shared by the lanes.
(W)     send.ugm (1|M0)          r13      r16     null:0  0x0            0x02108580           {A@1,$4} // wr:1+0, rd:1; load.ugm.d32x1t.a64
        cmp (16|M0)   (eq)f1.0   null<1>:d     r13.0<0;1,0>:d    r6.0<1;1,0>:d    {$4.dst}
(~f1.0) goto (16|M0)                         L992                  L992                
// The lane whose expert it is appends t * used + s to its list.
L792:
        add (16|M0)              r20.0<1>:d    r10.0<1;1,0>:d    r8.0<1;1,0>:d    {Compacted}
        shl (16|M0)              r17.0<1>:d    r20.0<1;1,0>:d    2:w               {Compacted,I@1}
        addc (8|M0)              r22.0<1>:ud   r17.0<1;1,0>:ud   r3.3<0;1,0>:ud   {AccWrEn,Compacted,I@1}
(W)     add (1|M0)               r5.5<1>:d     r33.1<0;1,0>:d    r3.5<0;1,0>:d   
        mov (8|M0)               r15.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r23.0<1>:ud   r18.0<1;1,0>:ud   r3.3<0;1,0>:ud   {AccWrEn}
        shr (16|M0)              r20.0<1>:ud   r20.0<1;1,0>:ud   30:w              
        mov (8|M8)               r26.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$3.src}
        mov (16|M0)              r24.0<1>:d    r5.5<0;1,0>:d                    {I@5}
        add3 (8|M0)              r27.1<2>:ud   r15.0<1;0>:ud     r20.0<1;0>:ud     r3.4<0>:ud       {I@3}
        add3 (8|M8)              r29.1<2>:ud   r26.0<1;0>:ud     r21.0<1;0>:ud     r3.4<0>:ud       {I@3}
        mov (8|M0)               r27.0<2>:d    r22.0<1;1,0>:d                  
        mov (8|M8)               r29.0<2>:d    r23.0<1;1,0>:d                  
        add (16|M0)              r8.0<1>:d     r8.0<1;1,0>:d     1:w               {Compacted}
// Store order[expert * capacity + count], one dword per matching lane.
        send.ugm (16|M0)         null     r27     r24:2   0x0            0x08000584           {A@2,$3} // wr:4+2, rd:0; store.ugm.d32.a64
L992:
        join (16|M0)                         L1056                                
L1008:
// Next slot.
(W)     add (1|M0)               r3.5<1>:d     r3.5<0;1,0>:d     1:w              
(W)     cmp (16|M0)   (lt)f0.1   null<1>:d     r3.5<0;1,0>:ud    r5.3<0;1,0>:ud   {I@1}
(f0.1)  goto.b (16|M0)                       L1056                  L648                
L1056:
        join (16|M0)                         L1120                                
L1072:
// Next token.
(W)     add (1|M0)               r12.5<1>:d    r12.5<0;1,0>:d    1:w              
(W)     cmp (16|M0)   (lt)f0.0   null<1>:d     r12.5<0;1,0>:ud   r5.2<0;1,0>:ud   {I@1}
(f0.0)  goto.b (16|M0)                       L1120                  L568                
L1120:
        join (16|M0)                         L1136                                
// Store counts[expert], one dword per lane.
L1136:
        shl (16|M0)              r31.0<1>:d    r6.0<1;1,0>:d     2:w               {Compacted}
        addc (8|M0)              r36.0<1>:ud   r31.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn,Compacted,I@1}
        shr (16|M0)              r34.0<1>:ud   r6.0<1;1,0>:ud    30:w              
        mov (8|M0)               r19.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r37.0<1>:ud   r32.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn}
        add3 (8|M0)              r39.1<2>:ud   r19.0<1;0>:ud     r34.0<1;0>:ud     r4.7<0>:ud       {I@2}
        mov (8|M8)               r38.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r39.0<2>:d    r36.0<1;1,0>:d                  
        add3 (8|M8)              r41.1<2>:ud   r38.0<1;0>:ud     r35.0<1;0>:ud     r4.7<0>:ud       {I@2}
        mov (8|M8)               r41.0<2>:d    r37.0<1;1,0>:d                  
(W)     mov (8|M0)               r127.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
// Store of the count.
        send.ugm (16|M0)         null     r39     r8:2    0x0            0x08000584           {A@1,$5} // wr:4+2, rd:0; store.ugm.d32.a64
// End of thread.
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L1304:
(W)     mov (16|M0)              null<1>:ud    0xCBE5D0AC:ud                             
(W)     mov (16|M0)              null<1>:ud    0x9E6EEE12:ud                             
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
