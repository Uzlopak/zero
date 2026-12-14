// greedy: two-pass greedy token selection (port of shaders/inkling_greedy.comp; source shaders/common/greedy.cl). 128 work-items = 16 native SIMD8 subgroups.
// mode 0: group x scans logits[x*1024 .. +1024) and writes its best (id, score bits) to partials[x]; mode 1: one group merges `tiles` partials into
// result[0] (id, or -1 when nothing is selectable or a logit is NaN/+inf). Scores are ordered as integer keys (sign-flipped bits), ties keep the lowest id.
// Baseline from `ocloc compile -device arl-h -cl-intel-greater-than-4GB-buffer-required`; hand-kept from here on.
// Tokens: {$n} send scoreboard waits, {I@n}/{F@n}/{A@n} distance to the producing instruction.
//
// Arguments (inferred from use): logits*, partials*, result*, vocab, mode, tiles. Per work-item: scan (mode 0: logits strided by 128; mode 1: partials strided by 128)
// keeping the best (id, bits) pair; a NaN/+inf logit short-circuits the scan with the poison pair (none, +inf).
// Then a subgroup reduction (max key, min id among max keys, bits of the winner) writes one pair per subgroup to shared local memory; barrier;
// subgroup 0 merges the sixteen pairs (each lane takes two), reduces once more, and lane 0 stores the partial or the result.

// Prologue (compiler boilerplate): read the per-thread and cross-thread payload with block reads.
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
// Grid Y selects a row; Y=0 keeps the ordinary decoder's original addresses.
(W)     cmp (8|M0) (eq)f0.0 null<1>:ud r2.6<0;1,0>:ud 0:ud {A@1}
(f0.0)  goto (8|M0) LRowDone LRowDone
LRowOffsets:
        sync.nop null {$0.dst}
        sync.nop null {$1.dst}
        sync.nop null {$2.dst}
(W)     mov (1|M0) r110.0<1>:ud r2.6<0;1,0>:ud {A@1}
(W)     mul (1|M0) acc0.0<1>:ud r110.0<0;1,0>:ud r4.12<0;1,0>:uw {I@1}
(W)     mach (1|M0) r112.0<1>:ud r110.0<0;1,0>:ud r4.6<0;1,0>:ud {AccWrEn}
(W)     mov (1|M0) r111.0<1>:ud acc0.0<0;1,0>:ud {Compacted}
(W)     shl (1|M0) r113.0<1>:ud r111.0<0;1,0>:ud 2:uw {I@1}
(W)     shr (1|M0) r114.0<1>:ud r111.0<0;1,0>:ud 30:uw
(W)     shl (1|M0) r112.0<1>:ud r112.0<0;1,0>:ud 2:uw {I@3}
(W)     or (1|M0) r114.0<1>:ud r114.0<0;1,0>:ud r112.0<0;1,0>:ud {I@1}
(W)     addc (1|M0) r115.0<1>:ud r4.0<0;1,0>:ud r113.0<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r116.0<1>:ud acc0.0<0;1,0>:ud
(W)     add3 (1|M0) r4.1<1>:ud r116.0<0;0>:ud r114.0<0;0>:ud r4.1<0>:ud {I@1}
(W)     mov (1|M0) r4.0<1>:ud r115.0<0;1,0>:ud {I@3}
(W)     mul (1|M0) acc0.0<1>:ud r110.0<0;1,0>:ud r5.0<0;1,0>:uw {I@1}
(W)     mach (1|M0) r112.0<1>:ud r110.0<0;1,0>:ud r5.0<0;1,0>:ud {AccWrEn}
(W)     mov (1|M0) r111.0<1>:ud acc0.0<0;1,0>:ud {Compacted}
(W)     shl (1|M0) r113.0<1>:ud r111.0<0;1,0>:ud 3:uw {I@1}
(W)     shr (1|M0) r114.0<1>:ud r111.0<0;1,0>:ud 29:uw
(W)     shl (1|M0) r112.0<1>:ud r112.0<0;1,0>:ud 3:uw {I@3}
(W)     or (1|M0) r114.0<1>:ud r114.0<0;1,0>:ud r112.0<0;1,0>:ud {I@1}
(W)     addc (1|M0) r115.0<1>:ud r4.2<0;1,0>:ud r113.0<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r116.0<1>:ud acc0.0<0;1,0>:ud
(W)     add3 (1|M0) r4.3<1>:ud r116.0<0;0>:ud r114.0<0;0>:ud r4.3<0>:ud {I@1}
(W)     mov (1|M0) r4.2<1>:ud r115.0<0;1,0>:ud {I@3}
(W)     shl (1|M0) r113.0<1>:ud r110.0<0;1,0>:ud 6:uw {I@1}
(W)     shr (1|M0) r114.0<1>:ud r110.0<0;1,0>:ud 26:uw
(W)     addc (1|M0) r115.0<1>:ud r4.4<0;1,0>:ud r113.0<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r116.0<1>:ud acc0.0<0;1,0>:ud
(W)     add3 (1|M0) r4.5<1>:ud r116.0<0;0>:ud r114.0<0;0>:ud r4.5<0>:ud {I@1}
(W)     mov (1|M0) r4.4<1>:ud r115.0<0;1,0>:ud {I@3}
LRowDone:
        join (8|M0) LRowBody
LRowBody:
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r4.7<0;1,0>:d     0:w               {A@1}
        sync.nop                             null                             {Compacted,$1.dst}
(W)     mov (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d                    {I@3}
        mov (8|M0)               r6.0<1>:d     r1.0<1;1,0>:uw                  
(W)     mov (8|M0)               r7.0<1>:w     0x76543210:v                              
(f0.1)  goto (8|M0)                          L904                  L904                
L376:
        sync.nop                             null                             {Compacted,$2.dst}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r5.0<0;1,0>:ud    r6.0<1;1,0>:ud   {I@3}
(f1.0)  goto (8|M0)                          L472                  L472                
L416:
        mov (8|M0)               r8.0<1>:f     -inf:f                               {Compacted}
        mov (8|M0)               r9.0<1>:d     -1:w                              
        mov (8|M0)               r10.0<1>:d    8388608:d                              
        goto (8|M0)                          L472                  L1784                
L472:
        join (8|M0)                          L904                                
L488:
(W)     mov (1|M0)               r3.1<1>:d     r4.2<0;1,0>:d                   
(W)     mov (1|M0)               r3.2<1>:d     r4.3<0;1,0>:d                   
        mov (8|M0)               r11.0<1>:f    0x800000:f                               {Compacted}
        mov (8|M0)               r8.0<1>:f     -inf:f                               {Compacted}
        mov (8|M0)               r9.0<1>:d     -1:w                              
// mode 0 scan loop head: id = first + local_index + 128 * j; load the logit bits
L552:
        shl (8|M0)               r12.0<1>:d    r6.0<1;1,0>:d     3:w               {Compacted}
        shr (8|M0)               r13.0<1>:ud   r6.0<1;1,0>:ud    29:w              
        addc (8|M0)              r14.0<1>:ud   r12.0<1;1,0>:ud   r3.1<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r15.1<2>:ud   r18.0<1;0>:ud     r13.0<1;0>:ud     r3.2<0>:ud       {I@1}
        mov (8|M0)               r15.0<2>:d    r14.0<1;1,0>:d                  
// load logits[id]
        send.ugm (8|M0)          r19      r15     null:0  0x0            0x04201580           {A@1,$3} // wr:2+0, rd:2; load.ugm.d32x2.a64
        cmp (8|M0)    (lt)f0.0   null<1>:d     r20.0<1;1,0>:d    0:w               {Compacted,$3.dst}
        or (8|M0)                r17.0<1>:d    r20.0<1;1,0>:d    -2147483648:d              
(f0.0)  sel (8|M0)               r21.0<1>:d    -r20.0<1;1,0>:d   r17.0<1;1,0>:d   {I@1}
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r21.0<1;1,0>:ud   r11.0<1;1,0>:ud  {A@1}
(f1.1)  goto (8|M0)                          L760                  L760                
L712:
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r19.0<1;1,0>:ud   r9.0<1;1,0>:ud  
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:d     r21.0<1;1,0>:d    r11.0<1;1,0>:d  
(~f1.0) goto (8|M0)                          L760                  L816                
L760:
        join (8|M0)                          L816                                
L776:
        mov (8|M0)               r9.0<1>:f     r19.0<1;1,0>:f                   {Compacted,I@4}
        mov (8|M0)               r8.0<1>:d     r20.0<1;1,0>:d                   {F@2}
        mov (8|M0)               r11.0<1>:d    r21.0<1;1,0>:d                  
L816:
        join (8|M0)                          L872                                
L832:
        add (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     128:w               {Compacted}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r6.0<1;1,0>:ud    r5.0<0;1,0>:ud   {I@1}
(f1.0)  goto.b (8|M0)                        L872                  L552                
L872:
        join (8|M0)                          L904                                
L888:
        goto (8|M0)                          L904                  L1720                
L904:
        join (8|M0)                          L1720                                
L920:
(W)     shl (1|M0)               r3.3<1>:d     r3.0<0;1,0>:d     10:w               {Compacted}
(W)     add (1|M0)               r3.4<1>:d     r3.3<0;1,0>:d     1024:w               {I@1}
        add (8|M0)               r9.0<1>:d     r3.3<0;1,0>:d     r6.0<1;1,0>:d    {Compacted,F@1}
(W)     sel (1|M0)    (lt)f0.0   r3.5<1>:ud    r3.4<0;1,0>:ud    r4.6<0;1,0>:ud   {I@2}
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r9.0<1;1,0>:ud    r3.5<0;1,0>:ud   {I@1}
(f0.0)  goto (8|M0)                          L1056                  L1056                
L1000:
        mov (8|M0)               r8.0<1>:f     -inf:f                               {Compacted}
        mov (8|M0)               r9.0<1>:d     -1:w                              
        mov (8|M0)               r10.0<1>:d    8388608:d                              
        goto (8|M0)                          L1056                  L1784                
L1056:
        join (8|M0)                          L1720                                
L1072:
(W)     mov (1|M0)               r3.6<1>:d     r4.0<0;1,0>:d                   
(W)     mov (1|M0)               r3.7<1>:d     r4.1<0;1,0>:d                   
        mov (8|M0)               r22.0<1>:f    r9.0<1;1,0>:f                    {Compacted,I@6}
        mov (8|M0)               r23.0<1>:f    0x800000:f                               {Compacted}
        mov (8|M0)               r8.0<1>:f     -inf:f                               {Compacted}
        mov (8|M0)               r24.0<1>:d    -1:w                              
// mode 1 scan loop head: consider partials[i], i += 128
L1144:
        shl (8|M0)               r25.0<1>:d    r22.0<1;1,0>:d    2:w               {Compacted,F@3}
        shr (8|M0)               r28.0<1>:ud   r22.0<1;1,0>:ud   30:w              
        addc (8|M0)              r26.0<1>:ud   r25.0<1;1,0>:ud   r3.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               r34.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r29.1<2>:ud   r34.0<1;0>:ud     r28.0<1;0>:ud     r3.7<0>:ud       {I@1}
        mov (8|M0)               r29.0<2>:d    r26.0<1;1,0>:d                  
// load partials[i] (id, bits)
        send.ugm (8|M0)          r27      r29     null:0  0x0            0x04100580           {A@1,$4} // wr:2+0, rd:1; load.ugm.d32.a64
        and (8|M0)               r31.0<1>:d    r27.0<1;1,0>:d    2139095040:d               {$4.dst}
        cmp (8|M0)    (eq)f1.1   null<1>:d     r31.0<1;1,0>:d    2139095040:d               {I@1}
(f1.1)  goto (8|M0)                          L1528                  L1528                
L1280:
        cmp (8|M0)    (lt)f1.0   null<1>:d     r27.0<1;1,0>:d    0:w              
        or (8|M0)                r32.0<1>:d    r27.0<1;1,0>:d    -2147483648:d              
(f1.0)  sel (8|M0)               r33.0<1>:d    -r27.0<1;1,0>:d   r32.0<1;1,0>:d   {I@1}
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r33.0<1;1,0>:ud   r23.0<1;1,0>:ud  {A@1}
(f0.0)  goto (8|M0)                          L1448                  L1448                
L1360:
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r22.0<1;1,0>:ud   r24.0<1;1,0>:ud 
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:d     r33.0<1;1,0>:d    r23.0<1;1,0>:d  
(f0.0)  goto (8|M0)                          L1448                  L1448                
L1408:
        mov (8|M0)               r9.0<1>:f     r24.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r35.0<1>:d    -1:w                              
        goto (8|M0)                          L1448                  L1608                
L1448:
        join (8|M0)                          L1528                                
L1464:
        mov (8|M0)               r9.0<1>:f     r22.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r8.0<1>:f     r27.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r23.0<1>:d    r33.0<1;1,0>:d                  
        mov (8|M0)               r35.0<1>:d    -1:w                              
        goto (8|M0)                          L1528                  L1608                
L1528:
        join (8|M0)                          L1608                                
L1544:
        cmp (8|M0)    (eq)f1.1   null<1>:d     r27.0<1;1,0>:d    -8388608:d              
        cmp (8|M0)    (eq)f1.0   r35.0<1>:d    r27.0<1;1,0>:d    -8388608:d              
(f1.1)  sel (8|M0)               r9.0<1>:d     r24.0<1;1,0>:d    -1:w               {F@2}
(~f1.1) mov (8|M0)               r8.0<1>:f     inf:f                              
L1608:
        join (8|M0)                          L1720                                
L1624:
        add (8|M0)               r36.0<1>:d    r22.0<1;1,0>:d    128:w               {Compacted}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r36.0<1;1,0>:ud   r3.5<0;1,0>:ud   {A@1}
(f1.1)  cmp (8|M0)    (ne)f1.1   null<1>:d     r35.0<1;1,0>:d    0:w              
(~f1.1) goto (8|M0)                          L1720                  L1720                
L1680:
        mov (8|M0)               r22.0<1>:f    r36.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r24.0<1>:d    r9.0<1;1,0>:d                   
(W)     jmpi                                 L1144                                
L1720:
        join (8|M0)                          L1784                                
L1736:
        cmp (8|M0)    (lt)f1.1   null<1>:d     r8.0<1;1,0>:d     0:w              
        or (8|M0)                r37.0<1>:d    r8.0<1;1,0>:d     -2147483648:d              
(f1.1)  sel (8|M0)               r10.0<1>:d    -r8.0<1;1,0>:d    r37.0<1;1,0>:d   {I@1}
L1784:
        join (8|M0)                          L1800                                
L1800:
(W)     mov (8|M0)               r38.0<1>:ud   0x0:uw                             
        mov (8|M0)               r38.0<1>:f    r10.0<1;1,0>:f                   {Compacted,A@1}
(W)     mov (8|M0)               r39.0<1>:f    -qnan(0x3FFFFF):f                              
        sync.nop                             null                             {Compacted,$2.dst}
(W)     sel (4|M0)    (ge)f0.0   r5.2<1>:ud    r38.0<1;1,0>:ud   r38.4<1;1,0>:ud  {F@2}
(W)     mov (8|M0)               r41.0<1>:ud   0x0:uw                             
(W)     sel (2|M0)    (ge)f0.0   r5.6<1>:ud    r5.2<1;1,0>:ud    r5.4<1;1,0>:ud   {I@2}
(W)     mov (1|M0)               r42.0<2>:b    r2.8<0;1,0>:b                   
(W)     sel (1|M0)    (ge)f0.0   r5.1<1>:d     r5.6<0;1,0>:ud    r5.7<0;1,0>:ud   {I@2}
        cmp (8|M0)    (eq)f0.0   null<1>:d     r10.0<1;1,0>:d    r5.1<0;1,0>:d    {I@1}
(f0.0)  sel (8|M0)               r39.0<1>:d    r9.0<1;1,0>:d     -1:w               {F@1}
(W)     sel (4|M0)    (lt)f0.0   r7.4<1>:ud    r39.0<1;1,0>:ud   r39.4<1;1,0>:ud  {I@1}
(W)     sel (2|M0)    (lt)f0.0   r40.0<1>:ud   r7.4<1;1,0>:ud    r7.6<1;1,0>:ud   {I@1}
(W)     sel (1|M0)    (lt)f0.0   r64.4<1>:d    r40.0<0;1,0>:ud   r40.1<0;1,0>:ud  {I@1}
        cmp (8|M0)    (eq)f0.0   null<1>:d     r9.0<1;1,0>:d     r64.4<0;1,0>:d   {I@1}
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:d     r10.0<1;1,0>:d    r5.1<0;1,0>:d   
(f0.0)  sel (8|M0)               r41.0<1>:d    r8.0<1;1,0>:d     0:w              
        cmp (8|M0)    (eq)f0.0   null<1>:w     r7.0<1;1,0>:w     0:w              
(W)     sel (4|M0)    (ge)f0.0   r40.2<1>:ud   r41.0<1;1,0>:ud   r41.4<1;1,0>:ud  {I@2}
(W)     sel (2|M0)    (ge)f0.0   r40.6<1>:ud   r40.2<1;1,0>:ud   r40.4<1;1,0>:ud  {I@1}
(W)     sel (1|M0)    (ge)f0.0   r64.5<1>:d    r40.6<0;1,0>:ud   r40.7<0;1,0>:ud  {I@1}
(~f0.0) goto (8|M0)                          L2200                  L2200                
L2136:
(W)     mov (2|M0)               r42.1<1>:d    r64.4<1;1,0>:d                   {I@2}
(W)     shl (1|M0)               r43.0<1>:d    r42.0<0;1,0>:ub   3:w              
(W)     mov (2|M0)               r44.0<1>:d    r42.1<1;1,0>:d                   {I@2}
// lane 0 of each subgroup stores its best pair to shared local memory
(W)     send.slm (1|M0)          null     r43     r44:1   0x0            0x02009504           {A@1,$5} // wr:1+1, rd:0; store.slm.d32x2t.a32
L2200:
        join (8|M0)                          L2216                                
L2216:
(W)     send.slm (1|M0)          r45      r2      null:0  0x0            0x0210001F           {$6} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r46.2<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r46.10<1>:ub  r2.11<0;1,0>:ub                  {F@1}
(W)     mov (8|M0)               null<1>:ud    r45.0<1;1,0>:ud                  {$6.dst}
(W)     send.gtwy (1|M0)         null     r46     null:0  0x0            0x02000004           {A@2,$7} // wr:1+0, rd:0; signal barrier
// Barrier: all sixteen subgroup pairs are visible; only subgroup 0 continues.
(W)     sync.bar                             null                            
(W)     cmp (8|M0)    (eq)f1.0   null<1>:w     r42.0<0;1,0>:b    0:w              
(~f1.0) goto (8|M0)                          L3528                  L3528                
L2336:
        cmp (8|M0)    (lt)f1.1   null<1>:uw    r7.0<1;1,0>:uw    0x10:uw             
(f1.1)  goto (8|M0)                          L2424                  L2424                
L2368:
        mov (8|M0)               r47.0<1>:f    -inf:f                               {Compacted}
        mov (8|M0)               r48.0<1>:d    -1:w                              
        mov (8|M0)               r49.0<1>:d    8388608:d                              
        goto (8|M0)                          L2424                  L2992                
L2424:
        join (8|M0)                          L2992                                
L2440:
        shl (8|M0)               r50.0<1>:w    r7.0<1;1,0>:w     3:w              
        mov (8|M0)               r51.0<1>:ud   r50.0<1;1,0>:uw                  {I@1}
// subgroup 0: lane s loads pair s (and s + 8) for the final merge
        send.slm (8|M0)          r52      r51     null:0  0x0            0x02201500           {A@1,$8} // wr:1+0, rd:2; load.slm.d32x2.a32
        sync.nop                             null                             {Compacted,$8.dst}
        mov (8|M0)    (lt)f1.1   r47.0<1>:d    r53.0<1;1,0>:d                   {F@1}
        mov (8|M0)               r48.0<1>:f    r52.0<1;1,0>:f                   {Compacted}
        or (8|M0)                r54.0<1>:d    r47.0<1;1,0>:d    -2147483648:d               {I@1}
(f1.1)  sel (8|M0)               r55.0<1>:d    -r47.0<1;1,0>:d   r54.0<1;1,0>:d   {I@1}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r55.0<1;1,0>:ud   0x800000:ud              {I@1}
(f1.0)  goto (8|M0)                          L2664                  L2664                
L2584:
        cmp (8|M0)    (ne)f1.1   null<1>:d     r48.0<1;1,0>:d    -1:w               {F@1}
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:d     r55.0<1;1,0>:d    8388608:d              
(~f1.1) mov (8|M0)               r48.0<1>:d    -1:w                              
(~f1.1) mov (8|M0)               r47.0<1>:f    -inf:f                              
(~f1.1) mov (8|M0)               r55.0<1>:f    0x800000:f                               {I@2}
L2664:
        join (8|M0)                          L2992                                
L2680:
        cmp (8|M0)    (lt)f1.1   null<1>:uw    r7.0<1;1,0>:uw    0x8:uw              {F@1}
(~f1.1) goto (8|M0)                          L2928                  L2928                
L2712:
        or (8|M0)                r56.0<1>:w    r50.0<1;1,0>:w    64:w              
        mov (8|M0)               r57.0<1>:ud   r56.0<1;1,0>:uw                  {I@1}
        send.slm (8|M0)          r58      r57     null:0  0x0            0x02201500           {A@1,$9} // wr:1+0, rd:2; load.slm.d32x2.a32
        cmp (8|M0)    (lt)f1.0   null<1>:d     r59.0<1;1,0>:d    0:w               {$9.dst}
        or (8|M0)                r60.0<1>:d    r59.0<1;1,0>:d    -2147483648:d              
(f1.0)  sel (8|M0)               r61.0<1>:d    -r59.0<1;1,0>:d   r60.0<1;1,0>:d   {I@1}
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r61.0<1;1,0>:ud   r55.0<1;1,0>:ud  {I@1}
(f1.1)  goto (8|M0)                          L2888                  L2888                
L2840:
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r58.0<1;1,0>:ud   r48.0<1;1,0>:ud 
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:d     r61.0<1;1,0>:d    r55.0<1;1,0>:d  
(~f1.0) goto (8|M0)                          L2888                  L2928                
L2888:
        join (8|M0)                          L2928                                
L2904:
        mov (8|M0)               r48.0<1>:f    r58.0<1;1,0>:f                   {Compacted,I@4}
        mov (8|M0)               r47.0<1>:d    r59.0<1;1,0>:d                  
L2928:
        join (8|M0)                          L2992                                
L2944:
        cmp (8|M0)    (lt)f1.0   null<1>:d     r47.0<1;1,0>:d    0:w               {I@2}
        or (8|M0)                r62.0<1>:d    r47.0<1;1,0>:d    -2147483648:d              
(f1.0)  sel (8|M0)               r49.0<1>:d    -r47.0<1;1,0>:d   r62.0<1;1,0>:d   {I@1}
L2992:
        join (8|M0)                          L3528                                
L3008:
(W)     mov (8|M0)               r63.0<1>:ud   0x0:uw                             
        mov (8|M0)               r63.0<1>:f    r49.0<1;1,0>:f                   {Compacted,A@1}
(W)     mov (8|M0)               r65.0<1>:f    -qnan(0x3FFFFF):f                              
(W)     sel (4|M0)    (ge)f0.0   r42.4<1>:ud   r63.0<1;1,0>:ud   r63.4<1;1,0>:ud  {F@2}
(W)     mov (8|M0)               r66.0<1>:ud   0x0:uw                             
        sync.nop                             null                             {Compacted,$5.src}
(W)     sel (2|M0)    (ge)f0.0   r43.1<1>:ud   r42.4<1;1,0>:ud   r42.6<1;1,0>:ud  {I@2}
(W)     sel (1|M0)    (ge)f0.0   r42.3<1>:d    r43.1<0;1,0>:ud   r43.2<0;1,0>:ud  {I@1}
        cmp (8|M0)    (eq)f1.0   null<1>:d     r49.0<1;1,0>:d    r42.3<0;1,0>:d   {I@1}
(f1.0)  sel (8|M0)               r65.0<1>:d    r48.0<1;1,0>:d    -1:w               {F@1}
(W)     sel (4|M0)    (lt)f0.0   r43.3<1>:ud   r65.0<1;1,0>:ud   r65.4<1;1,0>:ud  {I@1}
(W)     sel (2|M0)    (lt)f0.0   r44.2<1>:ud   r43.3<1;1,0>:ud   r43.5<1;1,0>:ud  {I@1}
(W)     sel (1|M0)    (lt)f0.0   r64.0<1>:d    r44.2<0;1,0>:ud   r44.3<0;1,0>:ud  {I@1}
        cmp (8|M0)    (eq)f1.1   null<1>:d     r48.0<1;1,0>:d    r64.0<0;1,0>:d   {I@1}
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:d     r49.0<1;1,0>:d    r42.3<0;1,0>:d  
(f1.1)  sel (8|M0)               r66.0<1>:d    r47.0<1;1,0>:d    0:w              
(W)     sel (4|M0)    (ge)f0.0   r44.4<1>:ud   r66.0<1;1,0>:ud   r66.4<1;1,0>:ud  {I@1}
(W)     sel (2|M0)    (ge)f0.0   r50.4<1>:ud   r44.4<1;1,0>:ud   r44.6<1;1,0>:ud  {I@1}
(W)     sel (1|M0)    (ge)f0.0   r43.7<1>:d    r50.4<0;1,0>:ud   r50.5<0;1,0>:ud  {I@1}
(~f0.0) goto (8|M0)                          L3528                  L3528                
L3312:
(f0.1)  goto (8|M0)                          L3376                  L3376                
L3328:
(W)     mov (2|M0)               r67.0<1>:ud   r4.4<1;1,0>:ud                  
// mode 1: result[0] = best id or -1
(W)     send.ugm (1|M0)          null     r67     r64:1   0x0            0x02008584           {A@1,$10} // wr:1+1, rd:0; store.ugm.d32x1t.a64
        goto (8|M0)                          L3376                  L3528                
L3376:
        join (8|M0)                          L3528                                
L3392:
(W)     shl (1|M0)               r56.4<1>:d    r3.0<0;1,0>:d     3:w               {Compacted}
(W)     mov (1|M0)               r50.6<1>:d    r64.0<0;1,0>:d                  
(W)     addc (1|M0)              r68.0<1>:ud   r56.4<0;1,0>:ud   r4.2<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r50.7<1>:f    r43.7<0;1,0>:f                  
(W)     shr (1|M0)               r56.5<1>:ud   r3.0<0;1,0>:ud    29:w              
(W)     mov (1|M0)               r70.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r72.0<2>:f    r68.0<0;1,0>:f                   {Compacted,I@3}
(W)     mov (2|M0)               r69.0<1>:d    r50.6<1;1,0>:d                   {F@2}
(W)     add3 (1|M0)              r72.1<2>:ud   r70.0<0;0>:ud     r56.5<0;0>:ud     r4.3<0>:ud       {I@2}
// mode 0: partials[tile] = best pair
(W)     send.ugm (1|M0)          null     r72     r69:1   0x0            0x02009584           {A@1,$11} // wr:1+1, rd:0; store.ugm.d32x2t.a64
L3528:
        join (8|M0)                          L3544                                
L3544:
(W)     mov (8|M0)               r127.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
// Exit: the thread ends.
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
// Trailer after the thread ends: compiler marker words and illegal-instruction padding.
L3568:
(W)     mov (16|M0)              null<1>:ud    0x2DD47F2B:ud                             
(W)     mov (16|M0)              null<1>:ud    0xA514EC06:ud                             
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
