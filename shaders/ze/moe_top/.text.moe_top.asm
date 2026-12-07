// moe_top(logits, routes, experts, used): the `used` largest logits (lower index wins a tie) and their
// weights, softmax renormalized over the chosen ones. SIMD16, one thread; baseline moe_top.cl.
// Registers: r1 arguments (r1.0 logits, r1.2 routes, r1.4 experts, r1.5 used); r3 lane ids (words);
// r4 lane id (dword); r6.4 logits base; r6.0 routes base; r7.0 weights base (routes + 4*used);
// r7.1 previous (this round's best logit); r23.4 slot; r23.5 chosen index; r38.4 largest;
// r38.5 sum of weights; r11 lane's best value (mine); r13 its index (at); r15 scan index i.
// Setup: weights base, lane ids.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     mov (8|M0)               r2.0<1>:ud    r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     mov (1|M0)               r6.0<1>:d     r1.2<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r6.2<1>:d     r1.5<0;1,0>:d     2:w              
(W)     mov (8|M0)               r3.0<1>:w     0x76543210:v                              
(W)     cmp (16|M0)   (eq)f0.0   null<1>:d     r1.5<0;1,0>:d     0:w               {Compacted}
(W)     addc (1|M0)              r7.0<1>:ud    r6.2<0;1,0>:ud    r6.0<0;1,0>:ud   {AccWrEn,I@3}
(W)     mov (1|M0)               r6.1<1>:d     r1.3<0;1,0>:d                   
(W)     shr (1|M0)               r8.0<1>:ud    r1.5<0;1,0>:ud    30:w              
(W)     add (8|M0)               r3.8<1>:w     r3.0<1;1,0>:w     8:w               {I@5}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        mov (16|M0)              r4.0<1>:d     r3.0<1;1,0>:uw                   {I@2}
(W)     add3 (1|M0)              r6.3<1>:ud    r10.0<0;0>:ud     r8.0<0;0>:ud      r6.1<0>:ud       {I@2}
(~f0.0) goto (16|M0)                         L280                  L280                
L256:
(W)     mov (1|M0)               r38.5<1>:f    0.0:f                               {Compacted}
        goto (16|M0)                         L280                  L1792                
L280:
        join (16|M0)                         L1792                                
// previous = inf, slot = 0, total = 0.
L296:
        cmp (16|M0)   (gt)f0.1   null<1>:d     r1.4<0;1,0>:ud    r4.0<1;1,0>:ud   {I@5}
        cmp (16|M0)   (eq)f0.0   null<1>:w     r3.0<1;1,0>:w     0:w              
(W)     mov (1|M0)               r6.4<1>:d     r1.0<0;1,0>:d                   
(W)     mov (1|M0)               r6.5<1>:d     r1.1<0;1,0>:d                   
(W)     mov (1|M0)               r6.6<1>:f     0xB5BFBE8E:f                              
(W)     mov (1|M0)               r6.7<1>:f     0xBF317200:f                              
(W)     mov (2|M0)               r23.4<1>:d    0:w                              
(W)     mov (1|M0)               r7.1<1>:f     inf:f                               {Compacted}
(W)     mov (2|M0)               r38.4<1>:f    0.0:f                               {Compacted}
// Round loop, once per slot: mine = -inf, at = none; lanes below `experts` scan.
L424:
(f0.1)  goto (16|M0)                         L480                  L480                
L440:
        mov (16|M0)              r11.0<1>:f    -inf:f                               {Compacted}
        mov (16|M0)              r13.0<1>:d    -1:w                              
        goto (16|M0)                         L480                  L1016                
L480:
        join (16|M0)                         L1016                                
L496:
        mov (16|M0)              r15.0<1>:f    r4.0<1;1,0>:f                    {Compacted}
        mov (16|M0)              r17.0<1>:d    -1:w                              
        mov (16|M0)              r11.0<1>:f    -inf:f                               {Compacted}
// Scan loop: i = lane, lane + 16, ... < experts.
L528:
        shl (16|M0)              r19.0<1>:d    r15.0<1;1,0>:d    2:w               {Compacted,F@2}
        addc (8|M0)              r21.0<1>:ud   r19.0<1;1,0>:ud   r6.4<0;1,0>:ud   {AccWrEn,Compacted,I@1}
        shr (16|M0)              r24.0<1>:ud   r15.0<1;1,0>:ud   30:w              
        mov (8|M0)               r30.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r22.0<1>:ud   r20.0<1;1,0>:ud   r6.4<0;1,0>:ud   {AccWrEn}
        add3 (8|M0)              r26.1<2>:ud   r30.0<1;0>:ud     r24.0<1;0>:ud     r6.5<0>:ud       {I@2}
        mov (8|M8)               r31.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r26.0<2>:d    r21.0<1;1,0>:d                  
        add3 (8|M8)              r28.1<2>:ud   r31.0<1;0>:ud     r25.0<1;0>:ud     r6.5<0>:ud       {I@2}
        mov (8|M8)               r28.0<2>:d    r22.0<1;1,0>:d                  
// Load logits[i], one dword per lane.
        send.ugm (16|M0)         r32      r26     null:0  0x0            0x08200580           {A@1,$2} // wr:4+0, rd:2; load.ugm.d32.a64
// Candidate if it follows the previous choice in (value descending, index ascending) order and beats mine.
        cmp (16|M0)   (lt)f1.1   null<1>:f     r32.0<1;1,0>:f    r7.1<0;1,0>:f    {$2.dst}
(~f1.1) cmp (16|M0)   (eq)f1.1   null<1>:d     r23.4<0;1,0>:d    0:w               {F@1}
(f1.1)  goto (16|M0)                         L808                  L808                
L720:
        cmp (16|M0)   (gt)f1.0   null<1>:d     r15.0<1;1,0>:ud   r23.5<0;1,0>:ud 
(f1.0)  cmp (16|M0)   (eq)f1.0   null<1>:f     r32.0<1;1,0>:f    r7.1<0;1,0>:f    {I@1}
(f1.0)  cmp (16|M0)   (gt)f1.0   null<1>:f     r32.0<1;1,0>:f    r11.0<1;1,0>:f  
(f1.0)  goto (16|M0)                         L808                  L880                
L784:
        mov (16|M0)              r13.0<1>:f    r17.0<1;1,0>:f                   {Compacted}
        goto (16|M0)                         L808                  L920                
L808:
        join (16|M0)                         L880                                
L824:
        cmp (16|M0)   (gt)f1.1   null<1>:f     r32.0<1;1,0>:f    r11.0<1;1,0>:f  
(f1.1)  goto (16|M0)                         L880                  L880                
L856:
        mov (16|M0)              r13.0<1>:f    r17.0<1;1,0>:f                   {Compacted}
        goto (16|M0)                         L880                  L920                
L880:
        join (16|M0)                         L920                                
L896:
        mov (16|M0)              r11.0<1>:f    r32.0<1;1,0>:f                   {Compacted}
        mov (16|M0)              r13.0<1>:d    r15.0<1;1,0>:d                   {F@2}
L920:
        join (16|M0)                         L1016                                
// Advance i by the subgroup size.
L936:
        add (16|M0)              r34.0<1>:d    r15.0<1;1,0>:d    16:w               {Compacted}
        cmp (16|M0)   (lt)f1.0   null<1>:d     r34.0<1;1,0>:ud   r1.4<0;1,0>:ud   {I@1}
(~f1.0) goto (16|M0)                         L1016                  L1016                
L976:
        mov (16|M0)              r15.0<1>:f    r34.0<1;1,0>:f                   {Compacted}
        mov (16|M0)              r17.0<1>:d    r13.0<1;1,0>:d                  
(W)     jmpi                                 L528                                
L1016:
        join (16|M0)                         L1792                                
// Reduce max of mine over the lanes (previous), then reduce min of the index among lanes holding it.
L1032:
(W)     mov (16|M0)              r36.0<1>:ud   0xFF800000:ud                             
        mov (16|M0)              r36.0<1>:ud   r11.0<1;1,0>:ud                  {F@2}
(W)     sel (8|M0)    (ge)f0.0   r9.0<1>:f     r36.0<1;1,0>:f    r37.0<1;1,0>:f   {I@1}
(W)     cmp (1|M0)    (eq)f1.1   null<1>:d     r23.4<0;1,0>:d    0:w              
(W)     mov (4|M0)               r71.0<1>:ud   r9.4<1;1,0>:ud                   {F@1}
(W)     mov (16|M0)              r39.0<1>:ud   0xFFFFFFFF:ud                             
(W)     sel (4|M0)    (ge)f0.0   r23.0<1>:f    r9.0<1;1,0>:f     r71.0<1;1,0>:f   {I@2}
(W)     mov (2|M0)               r73.0<1>:ud   r23.2<1;1,0>:ud                  {F@1}
(W)     sel (2|M0)    (ge)f0.0   r38.0<1>:f    r23.0<1;1,0>:f    r73.0<1;1,0>:f   {I@1}
(W)     sel (1|M0)    (ge)f0.0   r7.1<1>:f     r38.0<0;1,0>:f    r38.1<0;1,0>:f   {F@1}
(W&f1.1) mov (1|M0)              r38.4<1>:f    r7.1<0;1,0>:f                    {F@1}
// exp(previous - largest), added to the total.
        cmp (16|M0)   (eq)f1.0   null<1>:f     r11.0<1;1,0>:f    r7.1<0;1,0>:f   
(W)     add (1|M0)               r10.1<1>:f    r7.1<0;1,0>:f     -r38.4<0;1,0>:f  {F@2}
(W)     mul (1|M0)               r8.1<1>:f     r10.1<0;1,0>:f    1.442695e+00:f               {F@1}
(f1.0)  sel (16|M0)              r39.0<1>:d    r13.0<1;1,0>:d    -1:w               {Compacted}
(W)     rndz (1|M0)              r72.0<1>:f    r8.1<0;1,0>:f                    {Compacted,F@1}
(W)     cmp (1|M0)    (lt)f1.0   null<1>:f     r10.1<0;1,0>:f    -105.0:f               {I@1}
(W)     mad (1|M0)               r10.2<1>:f    r10.1<0;0>:f      r6.7<0;0>:f       r72.0<0>:f       {F@2}
(W)     math.exp (1|M0)          r49.0<1>:f    r72.0<0;1,0>:f                   {$3}
(W)     mad (1|M0)               r8.2<1>:f     r10.2<0;0>:f      r6.6<0;0>:f       r72.0<0>:f       {F@1}
(W)     cmp (1|M0)    (gt)f1.1   null<1>:f     r10.1<0;1,0>:f    105.0:f              
(W)     mul (1|M0)               r72.1<1>:f    r8.2<0;1,0>:f     1.442695e+00:f               {F@2}
(W)     sel (8|M0)    (lt)f0.0   r41.0<1>:ud   r39.0<1;1,0>:ud   r40.0<1;1,0>:ud 
        sync.nop                             null                             {Compacted,F@1}
(W)     math.exp (1|M0)          r49.1<1>:f    r72.1<0;1,0>:f                   {$4}
        sync.nop                             null                             {Compacted,$4.dst}
(W)     mul (1|M0)               r8.3<1>:f     r49.0<0;1,0>:f    r49.1<0;1,0>:f   {$3.dst}
(W)     sel (4|M0)    (lt)f0.0   r7.2<1>:ud    r41.0<1;1,0>:ud   r41.4<1;1,0>:ud  {I@1}
(W&~f1.0) sel (1|M0)             r8.4<1>:f     r8.3<0;1,0>:f     0.0:f               {F@1}
(W)     sel (2|M0)    (lt)f0.0   r7.6<1>:ud    r7.2<1;1,0>:ud    r7.4<1;1,0>:ud   {I@1}
        sync.nop                             null                             {Compacted,$1.src}
(W&~f1.1) sel (1|M0)             r42.0<1>:f    r8.4<0;1,0>:f     inf:f               {F@1}
(W)     sel (1|M0)    (lt)f0.0   r23.5<1>:d    r7.6<0;1,0>:ud    r7.7<0;1,0>:ud   {I@1}
(W)     add (1|M0)               r38.5<1>:f    r38.5<0;1,0>:f    r42.0<0;1,0>:f   {F@1}
(~f0.0) goto (16|M0)                         L1728                  L1728                
// Lane 0 stores the choice.
L1552:
(W)     shl (1|M0)               r8.5<1>:d     r23.4<0;1,0>:d    2:w              
(W)     shr (1|M0)               r8.6<1>:ud    r23.4<0;1,0>:ud   30:w              
(W)     addc (1|M0)              r43.0<1>:ud   r8.5<0;1,0>:ud    r6.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r45.0<1>:d    r23.5<0;1,0>:d                   {$0.src}
(W)     mov (1|M0)               r46.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r47.0<1>:ud   r7.0<0;1,0>:ud    r8.5<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r44.0<2>:f    r43.0<0;1,0>:f                   {Compacted,I@4}
(W)     mov (1|M0)               r50.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r44.1<2>:ud   r46.0<0;0>:ud     r8.6<0;0>:ud      r6.1<0>:ud       {I@3}
(W)     mov (1|M0)               r48.0<2>:f    r47.0<0;1,0>:f                   {Compacted,I@3}
(W)     add3 (1|M0)              r48.1<2>:ud   r50.0<0;0>:ud     r6.3<0;0>:ud      r8.6<0>:ud       {I@2}
// Store routes[slot], one dword.
(W)     send.ugm (1|M0)          null     r44     r45:1   0x0            0x02008584           {A@2,$0} // wr:1+1, rd:0; store.ugm.d32x1t.a64
// Store the unnormalized weight[slot], one dword.
(W)     send.ugm (1|M0)          null     r48     r42:1   0x0            0x02008584           {A@1,$1} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L1728:
        join (16|M0)                         L1792                                
// Next slot.
L1744:
(W)     add (1|M0)               r23.4<1>:d    r23.4<0;1,0>:d    1:w              
(W)     cmp (16|M0)   (lt)f1.0   null<1>:d     r23.4<0;1,0>:ud   r1.5<0;1,0>:ud   {I@1}
(f1.0)  goto.b (16|M0)                       L1792                  L424                
L1792:
        join (16|M0)                         L1808                                
// Lanes below `used` normalize: 1/total, with scaling for the reciprocal.
L1808:
        cmp (16|M0)   (gt)f1.1   null<1>:d     r1.5<0;1,0>:ud    r4.0<1;1,0>:ud  
(~f1.1) goto (16|M0)                         L2264                  L2264                
L1840:
        mov (16|M0)              r52.0<1>:d    r3.0<1;1,0>:uw                  
        shl (16|M0)              r54.0<1>:d    r52.0<1;1,0>:d    2:w               {Compacted,I@1}
        addc (8|M0)              r56.0<1>:ud   r7.0<0;1,0>:ud    r54.0<1;1,0>:ud  {AccWrEn,Compacted,I@1}
        shr (16|M0)              r52.0<1>:ud   r52.0<1;1,0>:ud   30:w              
        mov (8|M0)               r51.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r57.0<1>:ud   r7.0<0;1,0>:ud    r55.0<1;1,0>:ud  {AccWrEn}
        add3 (8|M0)              r74.0<1>:ud   r51.0<1;0>:ud     r6.3<0;0>:ud      r52.0<1>:ud      {I@2}
        mov (8|M8)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        mov (8|M0)               r59.1<2>:ud   r74.0<1;1,0>:ud                  {I@2}
        add3 (8|M8)              r75.0<1>:ud   acc0.0<1;0>:ud    r6.3<0;0>:ud      r53.0<1>:ud     
        mov (8|M0)               r59.0<2>:d    r56.0<1;1,0>:d                  
        mov (8|M8)               r61.1<2>:ud   r75.0<1;1,0>:ud                  {I@2}
        mov (8|M8)               r61.0<2>:d    r57.0<1;1,0>:d                  
(W)     and (1|M0)    (eq)f0.1   r8.7<1>:d     r38.5<0;1,0>:d    2139095040:d              
// Load weights[lane], one dword per lane.
        send.ugm (16|M0)         r63      r59     null:0  0x0            0x08200580           {A@2,$5} // wr:4+0, rd:2; load.ugm.d32.a64
(W)     and (1|M0)               r10.7<1>:d    r38.5<0;1,0>:d    8388607:d              
(W)     mov (1|M0)               r23.6<1>:f    0x4F800000:f                               {Compacted}
(W)     cmp (1|M0)    (ge)f1.0   null<1>:ud    r8.7<0;1,0>:ud    0x64000000:ud              {I@2}
(W)     cmp (16|M0)   (eq)f0.0   null<1>:d     r10.7<0;1,0>:d    0:w               {Compacted,I@2}
(W&f0.1) sel (1|M0)              r10.3<1>:f    r23.6<0;1,0>:f    1.0:f               {F@1}
(W&~f1.0) sel (1|M0)             r10.4<1>:f    r10.3<0;1,0>:f    0x2F800000:f               {F@1}
(W&~f0.0) cmp (16|M0) (eq)f0.0   null<1>:d     r8.7<0;1,0>:d     0:w              
(W)     mul (1|M0)               r10.5<1>:f    r38.5<0;1,0>:f    r10.4<0;1,0>:f   {F@1}
(W)     math.inv (1|M0)          r10.6<1>:f    r10.5<0;1,0>:f                   {@1,$6}
(W)     not (1|M0)               f1.1<1>:uw    f0.0<0;1,0>:uw                   {Compacted}
        sync.nop                             null                             {Compacted,$6.dst}
        mul (16|M0)              acc0.0<1>:f   r10.6<0;1,0>:f    r63.0<1;1,0>:f   {Compacted,$5.dst}
(f1.1)  cmp (16|M0)   (eq)f1.1   null<1>:f     r63.0<1;1,0>:f    r38.5<0;1,0>:f   {I@1}
        mul (16|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f   r10.4<0;1,0>:f   {Compacted}
(~f1.1) sel (16|M0)              r69.0<1>:f    acc0.0<1;1,0>:f   1.0:f              
// Store weights[lane] / total, one dword per lane.
        send.ugm (16|M0)         null     r59     r69:2   0x0            0x08000584           {A@1,$7} // wr:4+2, rd:0; store.ugm.d32.a64
L2264:
        join (16|M0)                         L2280                                
// End of thread.
L2280:
(W)     mov (8|M0)               r127.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L2304:
(W)     mov (16|M0)              null<1>:ud    0x3F5C8A74:ud                             
(W)     mov (16|M0)              null<1>:ud    0x76179A8B:ud                             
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
