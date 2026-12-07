// moe_group(routes, counts, order, starts, tokens, used, capacity): group a batch's routes by expert, and
// place each list in the tiled activations: starts = exclusive scan of the counts rounded up to 8. One
// work-group, SIMD16, one lane per expert. Baseline moe_group.cl.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     and (1|M0)               r127.0<1>:uw  r0.4<0;1,0>:uw    0xFF:uw             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x40:ud              {I@2}
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     mad (1|M0)               r127.2<1>:ud  r127.2<0;0>:ud    r127.0<0;0>:uw    0x60:uw              {I@1}
(W)     mov (8|M0)               r4.0<1>:ud    r1.0<1;1,0>:ud                  
// Load the thread payload.
(W)     send.dc0 (8|M0)          r1       r127    null:0  0x0            0x022843FD           {A@1,$0} // wr:1h+0, rd:2; oword aligned block read x4
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x40:uw              {$0.src}
// Load the thread payload.
(W)     send.dc0 (8|M0)          r3       r127    null:0  0x0            0x021842FD           {A@1,$1} // wr:1h+0, rd:1; oword aligned block read x2
        nop                    
        nop                    
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                              {$1.src}
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
// Load the thread payload.
(W)     send.dc0 (8|M0)          r5       r127    null:0  0x0            0x022843FD           {A@1,$2} // wr:1h+0, rd:2; oword aligned block read x4
(W)     mov (8|M0)               r2.0<1>:ud    r0.0<1;1,0>:ud                   {$0.dst}
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     mov (8|M0)               r9.0<1>:w     0x76543210:v                               {A@1}
(W)     cmp (16|M0)   (eq)f1.1   null<1>:d     r5.6<0;1,0>:d     0:w               {$2.dst}
(W)     mul (1|M0)               acc0.0<1>:d   r4.3<0;1,0>:d     r2.2<0;1,0>:uw   {I@4}
(W)     add (8|M0)               r9.8<1>:w     r9.0<1;1,0>:w     8:w               {I@3}
(W)     mach (1|M0)              r3.0<1>:d     r4.3<0;1,0>:d     r2.1<0;1,0>:d    {$1.dst}
        mov (16|M0)              r10.0<1>:d    r9.0<1;1,0>:uw                   {I@2}
        add3 (16|M0)             r7.0<1>:d     r3.0<0;0>:d       r1.0<1;0>:uw      r4.0<0>:d        {I@2}
(~f1.1) goto (16|M0)                         L448                  L448                
L416:
        mov (16|M0)              r12.0<1>:d    0:w                              
        goto (16|M0)                         L448                  L1376                
L448:
        join (16|M0)                         L1376                                
L464:
(W)     mul (8|M0)               acc0.0<1>:d   r7.0<1;1,0>:d     r6.0<0;1,0>:uw   {Compacted,I@5}
        cmp (16|M0)   (gt)f0.1   null<1>:d     r5.7<0;1,0>:ud    r10.0<1;1,0>:ud 
(W)     cmp (16|M0)   (eq)f0.0   null<1>:d     r5.7<0;1,0>:d     0:w               {Compacted}
        mov (16|M0)              r12.0<1>:d    0:w                              
        mach (8|M0)              r14.0<1>:d    r7.0<1;1,0>:d     r6.0<0;1,0>:d    {Compacted}
(W)     mul (8|M8)               acc0.0<1>:d   r8.0<1;1,0>:d     r6.0<0;1,0>:uw  
(W)     mov (1|M0)               r3.1<1>:d     r4.6<0;1,0>:d                   
(W)     mov (1|M0)               r3.2<1>:d     r4.7<0;1,0>:d                   
(W)     mov (1|M0)               r3.3<1>:d     r5.2<0;1,0>:d                   
(W)     mov (1|M0)               r3.4<1>:d     r5.3<0;1,0>:d                   
(W)     mov (1|M0)               r3.5<1>:d     0:w                              
        mach (8|M8)              r15.0<1>:d    r8.0<1;1,0>:d     r6.0<0;1,0>:d    {Compacted}
// Loop over the tokens.
L624:
(f0.1)  goto (16|M0)                         L688                  L688                
L640:
(f0.0)  goto (16|M0)                         L688                  L1312                
L656:
        mov (16|M0)              r16.0<1>:d    -1:w                               {$3.dst}
        goto (16|M0)                         L688                  L912                
L688:
        join (16|M0)                         L912                                
L704:
(W)     shl (1|M0)               r3.6<1>:d     r3.5<0;1,0>:d     1:w               {I@7}
(W)     mul (1|M0)               acc0.0<1>:d   r3.6<0;1,0>:d     r5.14<0;1,0>:uw  {I@1}
(W)     mach (1|M0)              r18.0<1>:d    r3.6<0;1,0>:d     r5.7<0;1,0>:d   
        add (16|M0)              r20.0<1>:d    r18.0<0;1,0>:d    r10.0<1;1,0>:d   {Compacted,I@1}
        shl (16|M0)              r22.0<1>:d    r20.0<1;1,0>:d    2:w               {Compacted,I@1}
        addc (8|M0)              r24.0<1>:ud   r22.0<1;1,0>:ud   r3.1<0;1,0>:ud   {AccWrEn,Compacted,I@1}
        shr (16|M0)              r20.0<1>:ud   r20.0<1;1,0>:ud   30:w              
        mov (8|M0)               r26.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r25.0<1>:ud   r23.0<1;1,0>:ud   r3.1<0;1,0>:ud   {AccWrEn}
        sync.nop                             null                             {Compacted,$3.src}
        add3 (8|M0)              r28.1<2>:ud   r26.0<1;0>:ud     r20.0<1;0>:ud     r3.2<0>:ud       {I@2}
        mov (8|M8)               r27.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r28.0<2>:d    r24.0<1;1,0>:d                  
        add3 (8|M8)              r30.1<2>:ud   r27.0<1;0>:ud     r21.0<1;0>:ud     r3.2<0>:ud       {I@2}
        mov (8|M8)               r30.0<2>:d    r25.0<1;1,0>:d                  
// Load the token's route lane, for lanes below used (one message for all of them).
        send.ugm (16|M0)         r16      r28     null:0  0x0            0x08200580           {A@1,$3} // wr:4+0, rd:2; load.ugm.d32.a64
L912:
        join (16|M0)                         L1312                                
L928:
(W)     mul (1|M0)               acc0.0<1>:d   r3.5<0;1,0>:d     r5.14<0;1,0>:uw 
(W)     mov (1|M0)               r3.7<1>:d     0:w                              
(W)     mach (1|M0)              r19.0<1>:d    r3.5<0;1,0>:d     r5.7<0;1,0>:d   
// Loop over the slots: the slot's route is broadcast to every lane.
L976:
(W)     shl (1|M0)               r32.0<1>:uw   r3.14<0;1,0>:uw   0x2:uw              {Compacted,I@2}
(W)     add (1|M0)               a0.0<1>:uw    r32.0<0;1,0>:uw   0x200:uw              {A@1}
(W)     mov (1|M0)               r6.4<1>:d     r[a0.0]<0;1,0>:d                 {$3.dst}
        cmp (16|M0)   (eq)f1.0   null<1>:d     r6.4<0;1,0>:d     r7.0<1;1,0>:d    {I@1}
(~f1.0) goto (16|M0)                         L1248                  L1248                
L1048:
        add (16|M0)              r40.0<1>:d    r14.0<1;1,0>:d    r12.0<1;1,0>:d   {Compacted}
        shl (16|M0)              r33.0<1>:d    r40.0<1;1,0>:d    2:w               {Compacted,I@1}
        addc (8|M0)              r35.0<1>:ud   r33.0<1;1,0>:ud   r3.3<0;1,0>:ud   {AccWrEn,Compacted,I@1}
(W)     add (1|M0)               r6.5<1>:d     r19.0<0;1,0>:d    r3.7<0;1,0>:d   
        mov (8|M0)               r38.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r36.0<1>:ud   r34.0<1;1,0>:ud   r3.3<0;1,0>:ud   {AccWrEn}
        shr (16|M0)              r40.0<1>:ud   r40.0<1;1,0>:ud   30:w              
        mov (8|M8)               r46.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$4.src}
        mov (16|M0)              r47.0<1>:d    r6.5<0;1,0>:d                    {I@5}
        add3 (8|M0)              r42.1<2>:ud   r38.0<1;0>:ud     r40.0<1;0>:ud     r3.4<0>:ud       {I@3}
        add3 (8|M8)              r44.1<2>:ud   r46.0<1;0>:ud     r41.0<1;0>:ud     r3.4<0>:ud       {I@3}
        mov (8|M0)               r42.0<2>:d    r35.0<1;1,0>:d                  
        mov (8|M8)               r44.0<2>:d    r36.0<1;1,0>:d                  
        add (16|M0)              r12.0<1>:d    r12.0<1;1,0>:d    1:w               {Compacted}
// A matching lane appends token * used + slot to its expert's list.
        send.ugm (16|M0)         null     r42     r47:2   0x0            0x08000584           {A@2,$4} // wr:4+2, rd:0; store.ugm.d32.a64
L1248:
        join (16|M0)                         L1312                                
L1264:
(W)     add (1|M0)               r3.7<1>:d     r3.7<0;1,0>:d     1:w              
(W)     cmp (16|M0)   (lt)f1.1   null<1>:d     r3.7<0;1,0>:ud    r5.7<0;1,0>:ud   {I@1}
// Next slot.
(f1.1)  goto.b (16|M0)                       L1312                  L976                
L1312:
        join (16|M0)                         L1376                                
L1328:
(W)     add (1|M0)               r3.5<1>:d     r3.5<0;1,0>:d     1:w              
(W)     cmp (16|M0)   (lt)f1.0   null<1>:d     r3.5<0;1,0>:ud    r5.6<0;1,0>:ud   {I@1}
// Next token.
(f1.0)  goto.b (16|M0)                       L1376                  L624                
L1376:
        join (16|M0)                         L1392                                
L1392:
        shl (16|M0)              r49.0<1>:d    r7.0<1;1,0>:d     2:w               {Compacted}
// The count rounded up to whole tiles of 8: (count + 7) & ~7.
        add (16|M0)              r60.0<1>:d    r12.0<1;1,0>:d    7:w               {Compacted}
        addc (8|M0)              r53.0<1>:ud   r49.0<1;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        and (16|M0)              r62.0<1>:d    r60.0<1;1,0>:d    -8:w               {Compacted,I@2}
(W)     mov (16|M0)              r66.0<1>:d    0:w                              
        mov (8|M0)               r39.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (16|M0)              r66.0<1>:f    r62.0<1;1,0>:f                   {Compacted,A@2}
        addc (8|M8)              r54.0<1>:ud   r50.0<1;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r68.0<1>:d    0:w                              
(W)     mov (8|M0)               r68.1<1>:d    r66.0<1;1,0>:d                   {F@1}
(W)     mov (4|M0)               r69.1<1>:d    r67.0<1;1,0>:d                  
(W)     mov (2|M0)               r69.5<1>:d    r67.4<1;1,0>:d                  
(W)     mov (1|M0)               r69.7<1>:d    r67.6<0;1,0>:d                  
        mov (8|M8)               r55.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r6.2<0;1,0>:d     r6.2<0;1,0>:uw  
(W)     mach (1|M0)              r37.0<1>:d    r6.2<0;1,0>:d     r6.1<0;1,0>:d   
// Exclusive scan of the rounded counts within the subgroup: log-step adds across the lanes.
(W)     add (8|M0)               r68.1<2>:d    r68.0<2;1,0>:d    r68.1<2;1,0>:d   {I@4}
(W)     mul (1|M0)               acc0.0<1>:d   r37.0<0;1,0>:d    r6.6<0;1,0>:uw   {Compacted,I@2}
(W)     add (4|M0)               r68.2<4>:d    r68.2<4;1,0>:d    r68.1<4;1,0>:d   {I@2}
(W)     mach (1|M0)              r70.0<1>:d    r37.0<0;1,0>:d    r6.3<0;1,0>:d    {Compacted}
(W)     add (4|M0)               r68.3<4>:d    r68.3<4;1,0>:d    r68.1<4;1,0>:d   {I@2}
(W)     and (1|M0)               r19.5<1>:d    r70.0<0;1,0>:d    15:w               {Compacted,I@2}
        shr (16|M0)              r51.0<1>:ud   r7.0<1;1,0>:ud    30:w              
(W)     add (4|M0)               r68.4<1>:d    r68.3<0;1,0>:d    r68.4<1;1,0>:d   {I@3}
(W)     add (4|M0)               r69.4<1>:d    r69.3<0;1,0>:d    r69.4<1;1,0>:d  
(W)     cmp (16|M0)   (eq)f0.1   null<1>:d     r19.5<0;1,0>:d    0:w               {I@4}
(W)     mov (1|M0)               r6.24<2>:b    r2.8<0;1,0>:b                   
        add3 (8|M0)              r56.1<2>:ud   r39.0<1;0>:ud     r51.0<1;0>:ud     r5.1<0>:ud       {I@5}
        add3 (8|M8)              r58.1<2>:ud   r55.0<1;0>:ud     r52.0<1;0>:ud     r5.1<0>:ud      
(W)     add (8|M0)               r69.0<1>:d    r68.7<0;1,0>:d    r69.0<1;1,0>:d   {Compacted,I@5}
        mov (8|M0)               r56.0<2>:d    r53.0<1;1,0>:d                  
        mov (8|M8)               r58.0<2>:d    r54.0<1;1,0>:d                  
(W)     mov (1|M0)               r6.7<1>:d     r6.24<0;1,0>:ub                  {I@6}
// Store counts[expert].
        send.ugm (16|M0)         null     r56     r12:2   0x0            0x08000584           {A@2,$5} // wr:4+2, rd:0; store.ugm.d32.a64
        mov (16|M0)              r64.0<1>:f    r68.0<1;1,0>:f                   {Compacted}
(~f0.1) goto (16|M0)                         L1904                  L1904                
L1872:
(W)     mov (1|M0)               r18.1<1>:d    15:w                              
        goto (16|M0)                         L1904                  L1992                
L1904:
        join (16|M0)                         L1992                                
L1920:
// The subgroup's last lane (its size - 1).
(W)     add (1|M0)               r18.2<1>:d    r70.0<0;1,0>:d    15:w               {Compacted}
(W)     shr (1|M0)               r19.4<1>:ud   r18.2<0;1,0>:ud   4:w               {I@1}
(W)     add (2|M0)               r18.4<1>:d    r19.4<1;1,0>:d    -1:w               {I@1}
(W)     cmp (1|M0)    (gt)f0.0   null<1>:ud    r18.4<0;1,0>:ud   r6.7<0;1,0>:ud   {I@1}
(W&~f0.0) sel (1|M0)             r18.1<1>:d    r18.5<0;1,0>:d    15:w              
L1992:
        join (16|M0)                         L2008                                
L2008:
// The last lane holds the subgroup's total: within + rounded.
        cmp (16|M0)   (eq)f1.1   null<1>:d     r18.1<0;1,0>:d    r10.0<1;1,0>:d   {I@2}
(~f1.1) goto (16|M0)                         L2080                  L2080                
L2040:
(W)     shl (1|M0)               r73.0<1>:d    r6.7<0;1,0>:d     2:w               {Compacted}
        add (16|M0)              r71.0<1>:d    r64.0<1;1,0>:d    r62.0<1;1,0>:d   {Compacted,F@1}
        mov (16|M0)              r74.0<1>:f    r73.0<0;1,0>:f                   {Compacted,I@2}
// SLM store totals[subgroup] = the subgroup's total.
        send.slm (16|M0)         null     r74     r71:2   0x0            0x04000504           {A@1,$6} // wr:2+2, rd:0; store.slm.d32.a32
L2080:
        join (16|M0)                         L2096                                
L2096:
// SLM fence, then the barrier: every total is written before any is read.
(W)     send.slm (1|M0)          r76      r2      null:0  0x0            0x0210001F           {$7} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r77.2<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r77.10<1>:ub  r2.11<0;1,0>:ub                  {F@1}
(W)     mov (8|M0)               null<1>:ud    r76.0<1;1,0>:ud                  {$7.dst}
// Signal the work-group barrier.
(W)     send.gtwy (1|M0)         null     r77     null:0  0x0            0x02000004           {A@2,$8} // wr:1+0, rd:0; signal barrier
// Wait at the barrier.
(W)     sync.bar                             null                            
(W)     cmp (16|M0)   (eq)f1.0   null<1>:w     r6.24<0;1,0>:b    0:w              
(~f1.0) goto (16|M0)                         L2248                  L2248                
L2216:
(W)     mov (1|M0)               r18.3<1>:d    0:w                              
        goto (16|M0)                         L2248                  L2384                
L2248:
        join (16|M0)                         L2384                                
L2264:
(W)     mov (2|M0)               r32.4<1>:d    0:w                              
// Loop over the subgroups before this one, summing their totals.
L2280:
(W)     shl (1|M0)               r78.0<1>:d    r32.4<0;1,0>:d    2:w               {Compacted,I@1}
(W)     add (1|M0)               r32.4<1>:d    r32.4<0;1,0>:d    1:w              
// SLM load totals[s] (one dword).
(W)     send.slm (1|M0)          r79      r78     null:0  0x0            0x02108500           {A@2,$9} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     cmp (16|M0)   (lt)f0.0   null<1>:d     r32.4<0;1,0>:ud   r6.7<0;1,0>:ud   {I@1}
(W)     add (1|M0)               r32.5<1>:d    r32.5<0;1,0>:d    r79.0<0;1,0>:d   {$9.dst}
(W)     mov (1|M0)               r18.3<1>:d    r32.5<0;1,0>:d                   {I@1}
// Next subgroup.
(f0.0)  goto.b (16|M0)                       L2384                  L2280                
L2384:
        join (16|M0)                         L2400                                
L2400:
        addc (8|M0)              r82.0<1>:ud   r49.0<1;1,0>:ud   r5.4<0;1,0>:ud   {AccWrEn,Compacted}
// starts[expert] = the totals before + the scan within the subgroup.
        add (16|M0)              r80.0<1>:d    r18.3<0;1,0>:d    r64.0<1;1,0>:d   {Compacted,I@4}
        mov (8|M0)               r90.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r83.0<1>:ud   r50.0<1;1,0>:ud   r5.4<0;1,0>:ud   {AccWrEn}
        add3 (8|M0)              r91.1<2>:ud   r90.0<1;0>:ud     r51.0<1;0>:ud     r5.5<0>:ud       {I@2}
        mov (8|M8)               r86.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r91.0<2>:d    r82.0<1;1,0>:d                  
        add3 (8|M8)              r93.1<2>:ud   r86.0<1;0>:ud     r52.0<1;0>:ud     r5.5<0>:ud       {I@2}
        mov (8|M8)               r93.0<2>:d    r83.0<1;1,0>:d                  
(W)     mov (8|M0)               r127.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
// Store starts[expert].
        send.ugm (16|M0)         null     r91     r80:2   0x0            0x08000584           {A@1,$10} // wr:4+2, rd:0; store.ugm.d32.a64
// End of thread.
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L2552:
(W)     mov (16|M0)              null<1>:ud    0x8E055A84:ud                             
(W)     mov (16|M0)              null<1>:ud    0xF3525E54:ud                             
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
