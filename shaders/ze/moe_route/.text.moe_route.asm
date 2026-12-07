// moe_route: top 'used' of 'experts' logits, with renormalized softmax weights; one work-item.
// Source of truth (bootstrapped from ../moe_route.cl). SIMD8 logical, stateless 64-bit addressing.
// Arguments: r1.0 = logits, r1.2 = routes (64-bit), r1.4 = experts, r1.5 = used.
// routes holds 'used' expert indices, then 'used' FP32 weights.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     mov (8|M0)               r2.0<1>:ud    r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r1.5<0;1,0>:d     0:w               {A@1}
// Nothing to do for used = 0.
(f0.0)  goto (8|M0)                          L3696                  L3696                
L112:
(W)     add (1|M0)               r3.0<1>:d     r1.4<0;1,0>:d     -1:w               {Compacted}
(W)     and (1|M0)               r3.1<1>:d     r1.4<0;1,0>:d     3:w              
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r1.4<0;1,0>:d     0:w              
(W)     and (1|M0)               r3.2<1>:d     r1.4<0;1,0>:d     -4:w              
(W)     mov (1|M0)               r3.3<1>:d     r1.0<0;1,0>:d                   
(W)     mov (1|M0)               r3.4<1>:d     r1.1<0;1,0>:d                   
(W)     mov (1|M0)               r3.5<1>:d     r1.2<0;1,0>:d                   
(W)     mov (1|M0)               r3.6<1>:d     r1.3<0;1,0>:d                   
(W)     mov (1|M0)               r3.7<1>:f     0xB5BFBE8E:f                              
(W)     mov (1|M0)               r4.0<1>:f     0xBF317200:f                              
(W)     mov (1|M0)               r4.1<1>:f     inf:f                               {Compacted}
(W)     mov (2|M0)               r10.4<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r11.4<1>:d    0:w                              
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r3.0<0;1,0>:ud    0x3:uw              {I@7}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r3.1<0;1,0>:d     0:w               {I@7}
// Loop over slots; each scans all logits for the best one after the previous choice.
L328:
(~f1.0) goto (8|M0)                          L384                  L384                
L344:
(W)     mov (1|M0)               r4.2<1>:f     -inf:f                               {Compacted}
(W)     mov (1|M0)               r6.0<1>:d     0:w                               {$1.src}
        goto (8|M0)                          L384                  L2664                
L384:
        join (8|M0)                          L2664                                
L400:
(f0.1)  goto (8|M0)                          L2064                  L2064                
L416:
(W)     mov (2|M0)               r12.4<1>:d    0:w                              
(W)     mov (1|M0)               r4.2<1>:f     -inf:f                               {Compacted}
(W)     mov (1|M0)               r4.3<1>:d     0:w                              
// Scan, unrolled four times: the sends at L456.. load logits[e], e + 1, e + 2, e + 3.
L456:
(W)     shl (1|M0)               r4.4<1>:d     r12.4<0;1,0>:d    2:w               {I@2}
(W)     shr (1|M0)               r4.5<1>:ud    r12.4<0;1,0>:ud   30:w              
(W)     addc (1|M0)              r5.0<1>:ud    r4.4<0;1,0>:ud    r3.3<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r8.0<2>:f     r5.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r8.1<2>:ud    r7.0<0;0>:ud      r4.5<0;0>:ud      r3.4<0>:ud       {I@1}
// send: load logits[e].
(W)     send.ugm (1|M0)          r9       r8      null:0  0x0            0x02108580           {A@1,$2} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     cmp (8|M0)    (lt)f1.1   null<1>:f     r9.0<0;1,0>:f     r4.1<0;1,0>:f    {$2.dst}
(W&~f1.1) cmp (8|M0)  (eq)f1.1   null<1>:d     r11.5<0;1,0>:d    0:w               {F@1}
(f1.1)  goto (8|M0)                          L696                  L696                
L600:
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r12.4<0;1,0>:ud   r11.4<0;1,0>:ud 
(W&f1.1) cmp (8|M0)   (eq)f1.1   null<1>:f     r9.0<0;1,0>:f     r4.1<0;1,0>:f    {I@1}
(W&f1.1) cmp (8|M0)   (gt)f1.1   null<1>:f     r9.0<0;1,0>:f     r4.2<0;1,0>:f   
(f1.1)  goto (8|M0)                          L696                  L776                
L664:
(W)     mov (1|M0)               r6.0<1>:d     r12.5<0;1,0>:d                   {$1.src}
        goto (8|M0)                          L696                  L816                
L696:
        join (8|M0)                          L776                                
L712:
(W)     cmp (8|M0)    (gt)f1.1   null<1>:f     r9.0<0;1,0>:f     r4.2<0;1,0>:f    {I@4}
(f1.1)  goto (8|M0)                          L776                  L776                
L744:
(W)     mov (1|M0)               r6.0<1>:d     r12.5<0;1,0>:d                   {$1.src}
        goto (8|M0)                          L776                  L816                
L776:
        join (8|M0)                          L816                                
L792:
(W)     mov (1|M0)               r4.2<1>:f     r9.0<0;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r6.0<1>:d     r12.4<0;1,0>:d                   {$1.src}
L816:
        join (8|M0)                          L1984                                
L832:
(W)     or (1|M0)                r4.6<1>:d     r12.4<0;1,0>:d    1:w              
(W)     shl (1|M0)               r4.7<1>:d     r4.6<0;1,0>:d     2:w               {I@1}
(W)     shr (1|M0)               r5.1<1>:ud    r4.6<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r10.0<1>:ud   r4.7<0;1,0>:ud    r3.3<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r12.0<2>:f    r10.0<0;1,0>:f                   {Compacted,I@2}
(W)     add3 (1|M0)              r12.1<2>:ud   r11.0<0;0>:ud     r5.1<0;0>:ud      r3.4<0>:ud       {I@1}
// send: load logits[e + 1].
(W)     send.ugm (1|M0)          r13      r12     null:0  0x0            0x02108580           {A@1,$3} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     cmp (8|M0)    (lt)f1.1   null<1>:f     r13.0<0;1,0>:f    r4.1<0;1,0>:f    {$3.dst}
(W&~f1.1) cmp (8|M0)  (eq)f1.1   null<1>:d     r11.5<0;1,0>:d    0:w               {F@1}
(f1.1)  goto (8|M0)                          L1072                  L1072                
L992:
(W)     cmp (8|M0)    (ge)f1.1   null<1>:ud    r12.4<0;1,0>:ud   r11.4<0;1,0>:ud 
(W&f1.1) cmp (8|M0)   (eq)f1.1   null<1>:f     r13.0<0;1,0>:f    r4.1<0;1,0>:f    {I@1}
(W&f1.1) cmp (8|M0)   (gt)f1.1   null<1>:f     r13.0<0;1,0>:f    r4.2<0;1,0>:f   
(~f1.1) goto (8|M0)                          L1072                  L1160                
L1056:
        goto (8|M0)                          L1072                  L1120                
L1072:
        join (8|M0)                          L1120                                
L1088:
(W)     cmp (8|M0)    (gt)f1.1   null<1>:f     r13.0<0;1,0>:f    r4.2<0;1,0>:f    {I@3}
(~f1.1) goto (8|M0)                          L1120                  L1160                
L1120:
        join (8|M0)                          L1160                                
L1136:
(W)     mov (1|M0)               r4.2<1>:f     r13.0<0;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r6.0<1>:d     r4.6<0;1,0>:d                    {$1.src}
L1160:
        join (8|M0)                          L1984                                
L1176:
(W)     or (1|M0)                r5.2<1>:d     r12.4<0;1,0>:d    2:w              
(W)     shl (1|M0)               r5.3<1>:d     r5.2<0;1,0>:d     2:w               {I@1}
(W)     shr (1|M0)               r5.4<1>:ud    r5.2<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r14.0<1>:ud   r5.3<0;1,0>:ud    r3.3<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r15.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r16.0<2>:f    r14.0<0;1,0>:f                   {Compacted,I@2}
(W)     add3 (1|M0)              r16.1<2>:ud   r15.0<0;0>:ud     r5.4<0;0>:ud      r3.4<0>:ud       {I@1}
// send: load logits[e + 2].
(W)     send.ugm (1|M0)          r17      r16     null:0  0x0            0x02108580           {A@1,$4} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     cmp (8|M0)    (lt)f1.1   null<1>:f     r17.0<0;1,0>:f    r4.1<0;1,0>:f    {$4.dst}
(W&~f1.1) cmp (8|M0)  (eq)f1.1   null<1>:d     r11.5<0;1,0>:d    0:w               {F@1}
(f1.1)  goto (8|M0)                          L1416                  L1416                
L1336:
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r5.2<0;1,0>:ud    r11.4<0;1,0>:ud 
(W&f1.1) cmp (8|M0)   (eq)f1.1   null<1>:f     r17.0<0;1,0>:f    r4.1<0;1,0>:f    {I@1}
(W&f1.1) cmp (8|M0)   (gt)f1.1   null<1>:f     r17.0<0;1,0>:f    r4.2<0;1,0>:f   
(~f1.1) goto (8|M0)                          L1416                  L1504                
L1400:
        goto (8|M0)                          L1416                  L1464                
L1416:
        join (8|M0)                          L1464                                
L1432:
(W)     cmp (8|M0)    (gt)f1.1   null<1>:f     r17.0<0;1,0>:f    r4.2<0;1,0>:f    {I@3}
(~f1.1) goto (8|M0)                          L1464                  L1504                
L1464:
        join (8|M0)                          L1504                                
L1480:
(W)     mov (1|M0)               r4.2<1>:f     r17.0<0;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r6.0<1>:d     r5.2<0;1,0>:d                    {$1.src}
L1504:
        join (8|M0)                          L1984                                
L1520:
(W)     or (1|M0)                r5.5<1>:d     r12.4<0;1,0>:d    3:w              
(W)     shl (1|M0)               r5.6<1>:d     r5.5<0;1,0>:d     2:w               {I@1}
(W)     shr (1|M0)               r5.7<1>:ud    r5.5<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r18.0<1>:ud   r5.6<0;1,0>:ud    r3.3<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r19.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r20.0<2>:f    r18.0<0;1,0>:f                   {Compacted,I@2}
(W)     add3 (1|M0)              r20.1<2>:ud   r19.0<0;0>:ud     r5.7<0;0>:ud      r3.4<0>:ud       {I@1}
// send: load logits[e + 3].
(W)     send.ugm (1|M0)          r21      r20     null:0  0x0            0x02108580           {A@1,$5} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     cmp (8|M0)    (lt)f1.1   null<1>:f     r21.0<0;1,0>:f    r4.1<0;1,0>:f    {$5.dst}
(W&~f1.1) cmp (8|M0)  (eq)f1.1   null<1>:d     r11.5<0;1,0>:d    0:w               {F@1}
(f1.1)  goto (8|M0)                          L1760                  L1760                
L1680:
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r5.5<0;1,0>:ud    r11.4<0;1,0>:ud 
(W&f1.1) cmp (8|M0)   (eq)f1.1   null<1>:f     r21.0<0;1,0>:f    r4.1<0;1,0>:f    {I@1}
(W&f1.1) cmp (8|M0)   (gt)f1.1   null<1>:f     r21.0<0;1,0>:f    r4.2<0;1,0>:f   
(~f1.1) goto (8|M0)                          L1760                  L1848                
L1744:
        goto (8|M0)                          L1760                  L1808                
L1760:
        join (8|M0)                          L1808                                
L1776:
(W)     cmp (8|M0)    (gt)f1.1   null<1>:f     r21.0<0;1,0>:f    r4.2<0;1,0>:f    {I@3}
(~f1.1) goto (8|M0)                          L1808                  L1848                
L1808:
        join (8|M0)                          L1848                                
L1824:
(W)     mov (1|M0)               r4.2<1>:f     r21.0<0;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r6.0<1>:d     r5.5<0;1,0>:d                    {$1.src}
L1848:
        join (8|M0)                          L1984                                
L1864:
(W)     add (1|M0)               r4.3<1>:d     r4.3<0;1,0>:d     4:w               {Compacted}
(W)     add (1|M0)               r6.1<1>:d     r12.4<0;1,0>:d    4:w               {$1.src}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r4.3<0;1,0>:d     r3.2<0;1,0>:d    {A@2}
(W)     mov (1|M0)               r6.2<1>:d     r6.1<0;1,0>:d                    {I@2}
(f1.1)  goto (8|M0)                          L1984                  L1984                
L1936:
(W)     mov (1|M0)               r12.4<1>:d    r6.1<0;1,0>:d                   
(W)     mov (1|M0)               r12.5<1>:d    r6.0<0;1,0>:d                   
(W)     jmpi                                 L456                                
L1984:
        join (8|M0)                          L2064                                
L2000:
(f0.0)  goto (8|M0)                          L2064                  L2664                
L2016:
(W)     mov (1|M0)               r6.3<1>:d     r6.0<0;1,0>:d                    {$1.src}
(W)     mov (1|M0)               r6.0<1>:d     r6.2<0;1,0>:d                    {I@7}
        goto (8|M0)                          L2064                  L2120                
L2064:
        join (8|M0)                          L2120                                
L2080:
(W)     mov (1|M0)               r6.0<1>:d     0:w                               {$1.src}
(W)     mov (1|M0)               r6.3<1>:d     0:w                              
(W)     mov (1|M0)               r4.2<1>:f     -inf:f                               {Compacted}
L2120:
        join (8|M0)                          L2664                                
// Remainder scan for experts not divisible by four.
L2136:
        sync.nop                             null                             {Compacted,$1.src}
(W)     mov (1|M0)               r6.4<1>:d     r6.0<0;1,0>:d                    {I@3}
(W)     mov (1|M0)               r6.5<1>:d     r6.3<0;1,0>:d                    {I@3}
(W)     mov (1|M0)               r6.6<1>:d     0:w                              
L2192:
(W)     shl (1|M0)               r6.7<1>:d     r6.4<0;1,0>:d     2:w               {I@3}
(W)     shr (1|M0)               r8.2<1>:ud    r6.4<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r22.0<1>:ud   r6.7<0;1,0>:ud    r3.3<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r23.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r24.0<2>:f    r22.0<0;1,0>:f                   {Compacted,I@2}
(W)     add3 (1|M0)              r24.1<2>:ud   r23.0<0;0>:ud     r8.2<0;0>:ud      r3.4<0>:ud       {I@1}
// send: load logits[e].
(W)     send.ugm (1|M0)          r25      r24     null:0  0x0            0x02108580           {A@1,$6} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     cmp (8|M0)    (lt)f1.1   null<1>:f     r25.0<0;1,0>:f    r4.1<0;1,0>:f    {$6.dst}
(W&~f1.1) cmp (8|M0)  (eq)f1.1   null<1>:d     r11.5<0;1,0>:d    0:w               {F@1}
(f1.1)  goto (8|M0)                          L2432                  L2432                
L2336:
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r6.4<0;1,0>:ud    r11.4<0;1,0>:ud 
(W&f1.1) cmp (8|M0)   (eq)f1.1   null<1>:f     r25.0<0;1,0>:f    r4.1<0;1,0>:f    {I@1}
(W&f1.1) cmp (8|M0)   (gt)f1.1   null<1>:f     r25.0<0;1,0>:f    r4.2<0;1,0>:f   
(f1.1)  goto (8|M0)                          L2432                  L2512                
L2400:
(W)     mov (1|M0)               r6.0<1>:d     r6.5<0;1,0>:d                   
        goto (8|M0)                          L2432                  L2552                
L2432:
        join (8|M0)                          L2512                                
L2448:
(W)     cmp (8|M0)    (gt)f1.1   null<1>:f     r25.0<0;1,0>:f    r4.2<0;1,0>:f    {I@4}
(f1.1)  goto (8|M0)                          L2512                  L2512                
L2480:
(W)     mov (1|M0)               r6.0<1>:d     r6.5<0;1,0>:d                   
        goto (8|M0)                          L2512                  L2552                
L2512:
        join (8|M0)                          L2552                                
L2528:
(W)     mov (1|M0)               r4.2<1>:f     r25.0<0;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r6.0<1>:d     r6.4<0;1,0>:d                   
L2552:
        join (8|M0)                          L2664                                
L2568:
(W)     add (1|M0)               r6.6<1>:d     r6.6<0;1,0>:d     1:w              
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r6.6<0;1,0>:d     r3.1<0;1,0>:d    {A@1}
(f1.1)  goto (8|M0)                          L2664                  L2664                
L2616:
(W)     add (1|M0)               r6.4<1>:d     r6.4<0;1,0>:d     1:w              
(W)     mov (1|M0)               r6.5<1>:d     r6.0<0;1,0>:d                   
(W)     jmpi                                 L2192                                
L2664:
        join (8|M0)                          L3256                                
// weight = exp(best - largest), accumulate the total.
L2680:
(W)     cmp (1|M0)    (eq)f1.1   null<1>:d     r11.5<0;1,0>:d    0:w              
(W)     shl (1|M0)               r7.7<1>:d     r11.5<0;1,0>:d    2:w              
(W)     add (1|M0)               r8.4<1>:d     r1.5<0;1,0>:d     r11.5<0;1,0>:d  
(W)     addc (1|M0)              r27.0<1>:ud   r7.7<0;1,0>:ud    r3.5<0;1,0>:ud   {AccWrEn,I@2}
(W&f1.1) mov (1|M0)              r10.4<1>:f    r4.2<0;1,0>:f                    {F@1}
(W)     shl (1|M0)               r8.5<1>:d     r8.4<0;1,0>:d     2:w               {I@2}
(W)     add (1|M0)               r7.1<1>:f     r4.2<0;1,0>:f     -r10.4<0;1,0>:f  {F@1}
(W)     shr (1|M0)               r8.3<1>:ud    r11.5<0;1,0>:ud   30:w              
(W)     mul (1|M0)               r7.2<1>:f     r7.1<0;1,0>:f     1.442695e+00:f               {F@1}
(W)     cmp (1|M0)    (lt)f1.1   null<1>:f     r7.1<0;1,0>:f     -105.0:f              
(W)     rndz (1|M0)              r40.0<1>:f    r7.2<0;1,0>:f                    {Compacted,F@2}
(W)     mov (1|M0)               r30.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mad (1|M0)               r7.3<1>:f     r7.1<0;0>:f       r4.0<0;0>:f       r40.0<0>:f       {F@1}
(W)     math.exp (1|M0)          r37.0<1>:f    r40.0<0;1,0>:f                   {$7}
(W)     mad (1|M0)               r7.4<1>:f     r7.3<0;0>:f       r3.7<0;0>:f       r40.0<0>:f       {F@1}
(W)     add (1|M0)               r11.5<1>:d    r11.5<0;1,0>:d    1:w              
(W)     mul (1|M0)               r40.1<1>:f    r7.4<0;1,0>:f     1.442695e+00:f               {F@1}
(W)     addc (1|M0)              r29.0<1>:ud   r8.5<0;1,0>:ud    r3.5<0;1,0>:ud   {AccWrEn,I@4}
        sync.nop                             null                             {Compacted,F@1}
(W)     math.exp (1|M0)          r37.1<1>:f    r40.1<0;1,0>:f                   {$8}
        sync.nop                             null                             {Compacted,$8.dst}
(W)     mul (1|M0)               r7.5<1>:f     r37.0<0;1,0>:f    r37.1<0;1,0>:f   {$7.dst}
(W)     shr (1|M0)               r8.6<1>:ud    r8.4<0;1,0>:ud    30:w              
(W&~f1.1) sel (1|M0)             r7.6<1>:f     r7.5<0;1,0>:f     0.0:f               {F@1}
(W)     cmp (1|M0)    (gt)f1.1   null<1>:f     r7.1<0;1,0>:f     105.0:f              
(W)     mov (1|M0)               r31.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r28.0<2>:f    r27.0<0;1,0>:f                   {Compacted,$1.src}
(W)     add3 (1|M0)              r28.1<2>:ud   r30.0<0;0>:ud     r8.3<0;0>:ud      r3.6<0>:ud       {I@5}
        sync.nop                             null                             {Compacted,$0.src}
(W&~f1.1) sel (1|M0)             r26.0<1>:f    r7.6<0;1,0>:f     inf:f               {F@3}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r11.5<0;1,0>:ud   r1.5<0;1,0>:ud   {A@1}
(W)     mov (1|M0)               r32.0<2>:f    r29.0<0;1,0>:f                   {Compacted,I@5}
(W)     add3 (1|M0)              r32.1<2>:ud   r31.0<0;0>:ud     r8.6<0;0>:ud      r3.6<0>:ud       {I@3}
// send: store routes[slot] and the weight.
(W)     send.ugm (1|M0)          null     r28     r6:1    0x0            0x02008584           {A@3,$1} // wr:1+1, rd:0; store.ugm.d32x1t.a64
(W)     send.ugm (1|M0)          null     r32     r26:1   0x0            0x02008584           {A@1,$0} // wr:1+1, rd:0; store.ugm.d32x1t.a64
(W)     add (1|M0)               r10.5<1>:f    r10.5<0;1,0>:f    r26.0<0;1,0>:f  
(~f1.1) goto (8|M0)                          L3256                  L3256                
L3208:
(W)     mov (1|M0)               r4.1<1>:f     r4.2<0;1,0>:f                   
(W)     mov (1|M0)               r11.4<1>:d    r6.0<0;1,0>:d                   
(W)     jmpi                                 L328                                
L3256:
        join (8|M0)                          L3696                                
L3272:
(W)     mov (1|M0)               r8.7<1>:d     0:w                              
// Divide every weight by the total.
L3288:
(W)     add (1|M0)               r9.1<1>:d     r1.5<0;1,0>:d     r8.7<0;1,0>:d    {I@1}
(W)     and (1|M0)    (eq)f1.0   r9.4<1>:d     r10.5<0;1,0>:d    2139095040:d               {F@2}
(W)     shl (1|M0)               r9.2<1>:d     r9.1<0;1,0>:d     2:w               {I@2}
(W)     shr (1|M0)               r9.3<1>:ud    r9.1<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r33.0<1>:ud   r9.2<0;1,0>:ud    r3.5<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r10.6<1>:f    0x4F800000:f                               {Compacted}
(W)     mov (1|M0)               r34.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$9.src}
(W)     mov (1|M0)               r36.0<2>:f    r33.0<0;1,0>:f                   {Compacted,I@2}
(W)     add3 (1|M0)              r36.1<2>:ud   r34.0<0;0>:ud     r9.3<0;0>:ud      r3.6<0>:ud       {I@1}
(W)     and (1|M0)    (eq)f0.1   null<1>:d     r10.5<0;1,0>:d    8388607:d              
// send: load a weight.
(W)     send.ugm (1|M0)          r35      r36     null:0  0x0            0x02108580           {A@1,$10} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     cmp (1|M0)    (ge)f0.0   null<1>:ud    r9.4<0;1,0>:ud    0x64000000:ud             
(W&f1.0) sel (1|M0)              r9.5<1>:f     r10.6<0;1,0>:f    1.0:f              
(W&~f0.1) cmp (1|M0)  (eq)f0.1   null<1>:d     r9.4<0;1,0>:d     0:w              
(W)     add (1|M0)               r8.7<1>:d     r8.7<0;1,0>:d     1:w              
(W&~f0.0) sel (1|M0)             r9.6<1>:f     r9.5<0;1,0>:f     0x2F800000:f               {F@1}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r8.7<0;1,0>:ud    r1.5<0;1,0>:ud   {I@1}
(W)     mul (1|M0)               r9.7<1>:f     r10.5<0;1,0>:f    r9.6<0;1,0>:f    {F@1}
(W)     not (1|M0)               f0.0<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
        sync.nop                             null                             {Compacted,F@1}
(W)     math.inv (1|M0)          r10.1<1>:f    r9.7<0;1,0>:f                    {$11}
        sync.nop                             null                             {Compacted,$11.dst}
(W)     mul (1|M0)               r10.2<1>:f    r10.1<0;1,0>:f    r35.0<0;1,0>:f   {$10.dst}
(W&f0.0) cmp (1|M0)   (eq)f0.0   null<1>:f     r35.0<0;1,0>:f    r10.5<0;1,0>:f   {I@1}
(W)     mul (1|M0)               r10.3<1>:f    r10.2<0;1,0>:f    r9.6<0;1,0>:f    {F@2}
(W&~f0.0) sel (1|M0)             r38.0<1>:f    r10.3<0;1,0>:f    1.0:f               {F@1}
// send: store it normalized.
(W)     send.ugm (1|M0)          null     r36     r38:1   0x0            0x02008584           {A@1,$9} // wr:1+1, rd:0; store.ugm.d32x1t.a64
(f1.1)  goto.b (8|M0)                        L3696                  L3288                
L3696:
        join (8|M0)                          L3712                                
L3712:
(W)     mov (8|M0)               r127.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
// End of thread.
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L3736:
(W)     mov (16|M0)              null<1>:ud    0xF7BB43BE:ud                             
(W)     mov (16|M0)              null<1>:ud    0x492359D2:ud                             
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
