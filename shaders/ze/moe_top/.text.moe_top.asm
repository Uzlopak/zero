// moe_top(logits, routes, experts, used): the used largest logits of a token with renormalized softmax
// weights. SIMD16; one workgroup per token (offsets by the group id). Baseline moe_top.cl.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     mov (8|M0)               r2.0<1>:ud    r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.1<0;1,0>:ud    r1.8<0;1,0>:uw   {A@1}
(W)     shl (1|M0)               r6.4<1>:d     r2.1<0;1,0>:d     1:w              
(W)     mach (1|M0)              r8.0<1>:ud    r2.1<0;1,0>:ud    r1.4<0;1,0>:ud   {AccWrEn}
(W)     shr (1|M0)               r6.5<1>:ud    r2.1<0;1,0>:ud    31:w              
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r6.4<0;1,0>:ud    r1.10<0;1,0>:uw  {I@4}
(W)     mach (1|M0)              r10.0<1>:ud   r6.4<0;1,0>:ud    r1.5<0;1,0>:ud   {AccWrEn}
(W)     mov (8|M0)               r3.0<1>:w     0x76543210:v                              
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r1.5<0;1,0>:ud    r6.10<0;1,0>:uw  {I@6}
(W)     mach (1|M0)              r11.0<1>:d    r1.5<0;1,0>:ud    r6.5<0;1,0>:d   
(W)     shl (1|M0)               r6.7<1>:d     r9.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     add (1|M0)               r6.6<1>:d     r10.0<0;1,0>:d    r11.0<0;1,0>:d   {Compacted,I@2}
(W)     cmp (16|M0)   (eq)f1.1   null<1>:d     r1.5<0;1,0>:d     0:w              
(W)     shr (1|M0)               r11.1<1>:ud   r9.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r12.0<1>:ud   r6.7<0;1,0>:ud    r1.2<0;1,0>:ud   {AccWrEn,I@4}
(W)     shl (1|M0)               r11.2<1>:d    r6.6<0;1,0>:d     2:w               {I@4}
(W)     add (8|M0)               r3.8<1>:w     r3.0<1;1,0>:w     8:w              
(W)     mov (1|M0)               r13.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     or (1|M0)                r11.3<1>:d    r11.2<0;1,0>:d    r11.1<0;1,0>:d   {I@3}
(W)     mov (1|M0)               r6.2<1>:d     r1.0<0;1,0>:d                   
(W)     mov (1|M0)               r6.3<1>:d     r1.1<0;1,0>:d                   
(W)     mov (1|M0)               r6.1<1>:d     r8.0<0;1,0>:d                   
(W)     mov (1|M0)               r6.0<1>:f     r7.0<0;1,0>:f                    {Compacted}
        mov (16|M0)              r4.0<1>:d     r3.0<1;1,0>:uw                   {I@6}
(W)     add3 (1|M0)              r11.4<1>:ud   r13.0<0;0>:ud     r11.3<0;0>:ud     r1.3<0>:ud       {I@5}
(~f1.1) goto (16|M0)                         L504                  L504                
L464:
(W)     mov (1|M0)               r11.5<1>:ud   0x0:ud                             
        mov (16|M0)              r14.0<1>:f    0.0:f                               {Compacted}
        goto (16|M0)                         L504                  L2024                
L504:
        join (16|M0)                         L2024                                
L520:
        cmp (16|M0)   (gt)f0.1   null<1>:d     r1.4<0;1,0>:ud    r4.0<1;1,0>:ud   {I@6}
        cmp (16|M0)   (eq)f0.0   null<1>:w     r3.0<1;1,0>:w     0:w              
        mov (16|M0)              r14.0<1>:ud   0x0:ud                              {F@1}
(W)     mov (1|M0)               r11.6<1>:f    0xB5BFBE8E:f                              
(W)     mov (1|M0)               r11.7<1>:f    0xBF317200:f                              
(W)     mov (2|M0)               r50.4<1>:d    0:w                              
(W)     mov (1|M0)               r11.5<1>:f    0.0:f                               {Compacted,I@7}
(W)     mov (1|M0)               r12.1<1>:f    inf:f                               {Compacted}
(W)     mov (1|M0)               r12.2<1>:f    0.0:f                               {Compacted}
// Loop over the used slots.
L640:
(f0.1)  goto (16|M0)                         L696                  L696                
L656:
        mov (16|M0)              r16.0<1>:f    -inf:f                               {Compacted}
        mov (16|M0)              r18.0<1>:d    -1:w                              
        goto (16|M0)                         L696                  L1304                
L696:
        join (16|M0)                         L1304                                
L712:
        mov (16|M0)              r20.0<1>:f    r4.0<1;1,0>:f                    {Compacted}
        mov (16|M0)              r22.0<1>:d    -1:w                              
        mov (16|M0)              r16.0<1>:f    -inf:f                               {Compacted}
// Loop over the lane's logits (lane, lane + 16, ...).
L744:
        addc (8|M0)              r24.0<1>:ud   r6.0<0;1,0>:ud    r20.0<1;1,0>:ud  {AccWrEn,Compacted,F@2}
        add (8|M0)               r28.0<1>:ud   acc0.0<1;1,0>:ud  r6.1<0;1,0>:ud  
        addc (8|M8)              r25.0<1>:ud   r6.0<0;1,0>:ud    r21.0<1;1,0>:ud  {AccWrEn}
        shl (16|M0)              r26.0<1>:d    r24.0<1;1,0>:d    2:w               {Compacted,I@1}
        add (8|M8)               r29.0<1>:ud   acc0.0<1;1,0>:ud  r6.1<0;1,0>:ud  
        addc (8|M0)              r30.0<1>:ud   r26.0<1;1,0>:ud   r6.2<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        shr (16|M0)              r24.0<1>:ud   r24.0<1;1,0>:ud   30:w              
        shl (16|M0)              r28.0<1>:d    r28.0<1;1,0>:d    2:w               {Compacted,I@3}
        mov (8|M0)               r34.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r31.0<1>:ud   r27.0<1;1,0>:ud   r6.2<0;1,0>:ud   {AccWrEn}
        or (16|M0)               r28.0<1>:d    r28.0<1;1,0>:d    r24.0<1;1,0>:d   {Compacted,I@3}
        mov (8|M8)               r35.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r36.1<2>:ud   r34.0<1;0>:ud     r28.0<1;0>:ud     r6.3<0>:ud       {I@2}
        add3 (8|M8)              r38.1<2>:ud   r35.0<1;0>:ud     r29.0<1;0>:ud     r6.3<0>:ud       {I@2}
        mov (8|M0)               r36.0<2>:d    r30.0<1;1,0>:d                  
        mov (8|M8)               r38.0<2>:d    r31.0<1;1,0>:d                  
// Load one logit per lane.
        send.ugm (16|M0)         r32      r36     null:0  0x0            0x08200580           {A@1,$1} // wr:4+0, rd:2; load.ugm.d32.a64
        cmp (16|M0)   (lt)f1.1   null<1>:f     r32.0<1;1,0>:f    r12.1<0;1,0>:f   {$1.dst}
(~f1.1) cmp (16|M0)   (eq)f1.1   null<1>:d     r50.4<0;1,0>:d    0:w               {F@1}
(f1.1)  goto (16|M0)                         L1096                  L1096                
L1008:
        cmp (16|M0)   (gt)f1.0   null<1>:d     r20.0<1;1,0>:ud   r50.5<0;1,0>:ud 
(f1.0)  cmp (16|M0)   (eq)f1.0   null<1>:f     r32.0<1;1,0>:f    r12.1<0;1,0>:f   {I@1}
(f1.0)  cmp (16|M0)   (gt)f1.0   null<1>:f     r32.0<1;1,0>:f    r16.0<1;1,0>:f  
(f1.0)  goto (16|M0)                         L1096                  L1168                
L1072:
        mov (16|M0)              r18.0<1>:f    r22.0<1;1,0>:f                   {Compacted}
        goto (16|M0)                         L1096                  L1208                
L1096:
        join (16|M0)                         L1168                                
L1112:
        cmp (16|M0)   (gt)f1.0   null<1>:f     r32.0<1;1,0>:f    r16.0<1;1,0>:f   {I@3}
(f1.0)  goto (16|M0)                         L1168                  L1168                
L1144:
        mov (16|M0)              r18.0<1>:f    r22.0<1;1,0>:f                   {Compacted}
        goto (16|M0)                         L1168                  L1208                
L1168:
        join (16|M0)                         L1208                                
L1184:
        mov (16|M0)              r16.0<1>:f    r32.0<1;1,0>:f                   {Compacted}
        mov (16|M0)              r18.0<1>:d    r20.0<1;1,0>:d                   {F@2}
L1208:
        join (16|M0)                         L1304                                
L1224:
        add (16|M0)              r40.0<1>:d    r20.0<1;1,0>:d    16:w               {Compacted}
        cmp (16|M0)   (lt)f1.1   null<1>:d     r40.0<1;1,0>:ud   r1.4<0;1,0>:ud   {I@1}
(~f1.1) goto (16|M0)                         L1304                  L1304                
L1264:
        mov (16|M0)              r20.0<1>:f    r40.0<1;1,0>:f                   {Compacted}
        mov (16|M0)              r22.0<1>:d    r18.0<1;1,0>:d                  
// Next logit.
(W)     jmpi                                 L744                                
// Reduce to the round's best logit and its lowest index; add its exp to the total; lane = slot keeps it.
L1304:
        join (16|M0)                         L2024                                
L1320:
(W)     mov (16|M0)              r42.0<1>:ud   0xFF800000:ud                             
        mov (16|M0)              r42.0<1>:ud   r16.0<1;1,0>:ud                  {F@2}
(W)     sel (8|M0)    (ge)f0.0   r44.0<1>:f    r42.0<1;1,0>:f    r43.0<1;1,0>:f   {I@1}
(W)     mov (16|M0)              r47.0<1>:ud   0xFFFFFFFF:ud                             
(W)     mov (4|M0)               r78.0<1>:ud   r44.4<1;1,0>:ud                  {F@1}
(W)     sel (4|M0)    (ge)f0.0   r45.0<1>:f    r44.0<1;1,0>:f    r78.0<1;1,0>:f   {I@1}
(W)     mov (2|M0)               r79.0<1>:ud   r45.2<1;1,0>:ud                  {F@1}
(W)     sel (2|M0)    (ge)f0.0   r46.0<1>:f    r45.0<1;1,0>:f    r79.0<1;1,0>:f   {I@1}
(W)     sel (1|M0)    (ge)f0.0   r12.1<1>:f    r46.0<0;1,0>:f    r46.1<0;1,0>:f   {F@1}
        cmp (16|M0)   (eq)f1.0   null<1>:f     r16.0<1;1,0>:f    r12.1<0;1,0>:f   {F@1}
(f1.0)  sel (16|M0)              r47.0<1>:d    r18.0<1;1,0>:d    -1:w               {Compacted}
(W)     cmp (1|M0)    (eq)f1.0   null<1>:d     r50.4<0;1,0>:d    0:w               {F@1}
(W)     sel (8|M0)    (lt)f0.0   r49.0<1>:ud   r47.0<1;1,0>:ud   r48.0<1;1,0>:ud  {I@2}
(W)     sel (4|M0)    (lt)f0.0   r12.3<1>:ud   r49.0<1;1,0>:ud   r49.4<1;1,0>:ud  {I@1}
(W&f1.0) mov (1|M0)              r12.2<1>:f    r12.1<0;1,0>:f                  
(W)     sel (2|M0)    (lt)f0.0   r13.1<1>:ud   r12.3<1;1,0>:ud   r12.5<1;1,0>:ud  {I@1}
(W)     add (1|M0)               r46.2<1>:f    r12.1<0;1,0>:f    -r12.2<0;1,0>:f  {F@1}
(W)     sel (1|M0)    (lt)f0.0   r50.5<1>:d    r13.1<0;1,0>:ud   r13.2<0;1,0>:ud  {I@1}
(W)     mul (1|M0)               r12.7<1>:f    r46.2<0;1,0>:f    1.442695e+00:f               {F@1}
(W)     cmp (1|M0)    (lt)f1.1   null<1>:f     r46.2<0;1,0>:f    -105.0:f              
(W)     rndz (1|M0)              r77.0<1>:f    r12.7<0;1,0>:f                   {Compacted,F@2}
(W)     cmp (1|M0)    (gt)f1.0   null<1>:f     r46.2<0;1,0>:f    105.0:f              
(W)     mad (1|M0)               r46.3<1>:f    r46.2<0;0>:f      r11.7<0;0>:f      r77.0<0>:f       {F@2}
(W)     math.exp (1|M0)          r76.0<1>:f    r77.0<0;1,0>:f                   {$2}
(W)     mad (1|M0)               r13.3<1>:f    r46.3<0;0>:f      r11.6<0;0>:f      r77.0<0>:f       {F@1}
(W)     mul (1|M0)               r77.1<1>:f    r13.3<0;1,0>:f    1.442695e+00:f               {F@1}
(W)     math.exp (1|M0)          r76.1<1>:f    r77.1<0;1,0>:f                   {@1,$3}
        sync.nop                             null                             {Compacted,$3.dst}
(W)     mul (1|M0)               r13.4<1>:f    r76.0<0;1,0>:f    r76.1<0;1,0>:f   {$2.dst}
(W&~f1.1) sel (1|M0)             r13.5<1>:f    r13.4<0;1,0>:f    0.0:f               {F@1}
        cmp (16|M0)   (eq)f1.1   null<1>:d     r50.4<0;1,0>:d    r4.0<1;1,0>:d    {F@1}
(W&~f1.0) sel (1|M0)             r13.6<1>:f    r13.5<0;1,0>:f    inf:f              
(W)     add (1|M0)               r11.5<1>:f    r11.5<0;1,0>:f    r13.6<0;1,0>:f   {F@1}
(f1.1)  mov (16|M0)              r14.0<1>:f    r13.6<0;1,0>:f                   {Compacted}
(~f0.0) goto (16|M0)                         L1960                  L1960                
L1848:
(W)     shl (1|M0)               r13.7<1>:d    r50.4<0;1,0>:d    2:w              
(W)     shr (1|M0)               r45.4<1>:ud   r50.4<0;1,0>:ud   30:w              
(W)     addc (1|M0)              r50.0<1>:ud   r12.0<0;1,0>:ud   r13.7<0;1,0>:ud  {AccWrEn,I@2}
(W)     mov (1|M0)               r53.0<1>:d    r50.5<0;1,0>:d                   {$0.src}
(W)     mov (1|M0)               r51.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r52.0<2>:f    r50.0<0;1,0>:f                   {Compacted,I@3}
(W)     add3 (1|M0)              r52.1<2>:ud   r51.0<0;0>:ud     r11.4<0;0>:ud     r45.4<0>:ud      {I@1}
// Lane 0 stores the chosen index.
(W)     send.ugm (1|M0)          null     r52     r53:1   0x0            0x02008584           {A@1,$0} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L1960:
        join (16|M0)                         L2024                                
L1976:
(W)     add (1|M0)               r50.4<1>:d    r50.4<0;1,0>:d    1:w              
(W)     cmp (16|M0)   (lt)f1.0   null<1>:d     r50.4<0;1,0>:ud   r1.5<0;1,0>:ud   {I@1}
// Next slot.
(f1.0)  goto.b (16|M0)                       L2024                  L640                
L2024:
        join (16|M0)                         L2040                                
L2040:
        cmp (16|M0)   (gt)f1.1   null<1>:d     r1.5<0;1,0>:ud    r4.0<1;1,0>:ud  
(~f1.1) goto (16|M0)                         L2496                  L2496                
L2072:
(W)     and (1|M0)    (eq)f0.1   r45.5<1>:d    r11.5<0;1,0>:d    2139095040:d              
(W)     and (1|M0)               r46.6<1>:d    r11.5<0;1,0>:d    8388607:d              
(W)     mov (1|M0)               r46.7<1>:f    0x4F800000:f                               {Compacted}
(W)     cmp (16|M0)   (eq)f0.0   null<1>:d     r46.6<0;1,0>:d    0:w               {Compacted,I@1}
(W)     cmp (1|M0)    (ge)f1.0   null<1>:ud    r45.5<0;1,0>:ud   0x64000000:ud             
        mov (16|M0)              r60.0<1>:d    r3.0<1;1,0>:uw                  
(W&f0.1) sel (1|M0)              r45.6<1>:f    r46.7<0;1,0>:f    1.0:f               {F@1}
(W&~f0.0) cmp (16|M0) (eq)f0.0   null<1>:d     r45.5<0;1,0>:d    0:w              
        addc (8|M0)              r62.0<1>:ud   r1.5<0;1,0>:ud    r60.0<1;1,0>:ud  {AccWrEn,Compacted,I@2}
(W&~f1.0) sel (1|M0)             r45.7<1>:f    r45.6<0;1,0>:f    0x2F800000:f               {F@1}
        mov (8|M0)               r64.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               r46.4<1>:f    r11.5<0;1,0>:f    r45.7<0;1,0>:f   {F@1}
        addc (8|M8)              r63.0<1>:ud   r1.5<0;1,0>:ud    r61.0<1;1,0>:ud  {AccWrEn}
(W)     not (1|M0)               f1.1<1>:uw    f0.0<0;1,0>:uw                   {Compacted}
        sync.nop                             null                             {Compacted,F@1}
(W)     math.inv (1|M0)          r46.5<1>:f    r46.4<0;1,0>:f                   {$4}
        shl (16|M0)              r66.0<1>:d    r62.0<1;1,0>:d    2:w               {Compacted,I@2}
        mov (8|M8)               r65.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r68.0<1>:ud   r66.0<1;1,0>:ud   r12.0<0;1,0>:ud  {AccWrEn,Compacted,I@2}
(f1.1)  cmp (16|M0)   (eq)f1.1   null<1>:f     r14.0<1;1,0>:f    r11.5<0;1,0>:f  
        mul (16|M0)              acc2.0<1>:f   r46.5<0;1,0>:f    r14.0<1;1,0>:f   {Compacted,$4.dst}
        shr (16|M0)              r62.0<1>:ud   r62.0<1;1,0>:ud   30:w              
        shl (16|M0)              r64.0<1>:d    r64.0<1;1,0>:d    2:w               {Compacted,I@3}
        mov (8|M0)               r70.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r69.0<1>:ud   r67.0<1;1,0>:ud   r12.0<0;1,0>:ud  {AccWrEn}
        mul (16|M0)              acc2.0<1>:f   acc2.0<1;1,0>:f   r45.7<0;1,0>:f   {Compacted}
        or (16|M0)               r64.0<1>:d    r64.0<1;1,0>:d    r62.0<1;1,0>:d   {Compacted,I@3}
        mov (8|M8)               r71.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(~f1.1) sel (16|M0)              r58.0<1>:f    acc2.0<1;1,0>:f   1.0:f              
        add3 (8|M0)              r72.1<2>:ud   r70.0<1;0>:ud     r64.0<1;0>:ud     r11.4<0>:ud      {I@2}
        add3 (8|M8)              r74.1<2>:ud   r71.0<1;0>:ud     r65.0<1;0>:ud     r11.4<0>:ud      {I@2}
        mov (8|M0)               r72.0<2>:d    r68.0<1;1,0>:d                  
        mov (8|M8)               r74.0<2>:d    r69.0<1;1,0>:d                  
// Lanes below used store their weight divided by the total.
        send.ugm (16|M0)         null     r72     r58:2   0x0            0x08000584           {A@1,$5} // wr:4+2, rd:0; store.ugm.d32.a64
L2496:
        join (16|M0)                         L2512                                
L2512:
(W)     mov (8|M0)               r127.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
// End of thread.
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L2536:
(W)     mov (16|M0)              null<1>:ud    0xDCE08195:ud                             
(W)     mov (16|M0)              null<1>:ud    0x877EC64D:ud                             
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
