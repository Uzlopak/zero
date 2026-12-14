// ple_gate: per token and stream, gated = value * sigmoid(signed sqrt of key.query / sqrt(width)).
// Source of truth (bootstrapped from ../ple_gate.cl). SIMD16 logical, stateless 64-bit addressing.
// Arguments: key, query, value, gated from r4; r5.0 = width, r5.1 = streams (before reuse).
// r2.1 = stream, r2.6 = token, r6 = local id, r8 = lane dot.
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
        mov (16|M0)              r6.0<1>:d     r1.0<1;1,0>:uw                   {A@1}
        sync.nop                             null                             {Compacted,$2.dst}
        cmp (16|M0)   (gt)f0.0   null<1>:d     r5.0<0;1,0>:ud    r6.0<1;1,0>:ud   {I@1}
// Rebase value by token*width and the key/query/output element index by
// token*streams*width. The existing logical-SIMD16 arithmetic stays unchanged.
(W)     mov (1|M0)               r100.0<1>:d   r2.6<0;1,0>:d {A@1}
(W)     mul (1|M0)               acc0.0<1>:d   r100.0<0;1,0>:d   r5.2<0;1,0>:uw {Compacted,I@1}
(W)     mach (1|M0)              r101.0<1>:d   r100.0<0;1,0>:d   r5.1<0;1,0>:d {Compacted,$1.dst}
(W)     add (1|M0)               r102.0<1>:d   r101.0<0;1,0>:d   r2.1<0;1,0>:d {I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r102.0<0;1,0>:d   r5.0<0;1,0>:uw {Compacted,I@1}
(W)     mach (1|M0)              r3.0<1>:d     r102.0<0;1,0>:d   r5.0<0;1,0>:d {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r100.0<0;1,0>:ud  r5.0<0;1,0>:uw
(W)     mach (1|M0)              r104.0<1>:ud  r100.0<0;1,0>:ud  r5.0<0;1,0>:ud {AccWrEn}
(W)     mov (1|M0)               r103.0<1>:ud  acc0.0<0;1,0>:ud
(W)     shl (1|M0)               r105.0<1>:ud  r103.0<0;1,0>:ud  2:w {I@1}
(W)     shr (1|M0)               r106.0<1>:ud  r103.0<0;1,0>:ud  30:w
(W)     shl (1|M0)               r104.0<1>:ud  r104.0<0;1,0>:ud  2:w {I@3}
(W)     or (1|M0)                r106.0<1>:ud  r106.0<0;1,0>:ud  r104.0<0;1,0>:ud {I@1}
(W)     addc (1|M0)              r105.0<1>:ud  r4.4<0;1,0>:ud    r105.0<0;1,0>:ud {AccWrEn}
(W)     mov (1|M0)               r107.0<1>:ud  acc0.0<0;1,0>:ud
(W)     add3 (1|M0)              r4.5<1>:ud    r107.0<0;0>:ud    r106.0<0;0>:ud   r4.5<0>:ud {I@1}
(W)     mov (1|M0)               r4.4<1>:ud    r105.0<0;1,0>:ud {I@3}
(f0.0)  goto (16|M0)                         L392                  L392                
L360:
        mov (16|M0)              r8.0<1>:ud    0x0:ud                             
        goto (16|M0)                         L392                  L848                
L392:
        join (16|M0)                         L848                                
L408:
        mov (16|M0)              r10.0<1>:f    r6.0<1;1,0>:f                    {Compacted}
        mov (16|M0)              r8.0<1>:f     0.0:f                               {Compacted,I@3}
(W)     mov (1|M0)               r3.1<1>:d     r4.0<0;1,0>:d                   
(W)     mov (1|M0)               r3.2<1>:d     r4.1<0;1,0>:d                   
(W)     mov (1|M0)               r3.3<1>:d     r4.2<0;1,0>:d                   
(W)     mov (1|M0)               r3.4<1>:d     r4.3<0;1,0>:d                   
L488:
        add (16|M0)              r12.0<1>:d    r3.0<0;1,0>:d     r10.0<1;1,0>:d   {Compacted,F@2}
        shl (16|M0)              r14.0<1>:d    r12.0<1;1,0>:d    2:w               {Compacted,I@1}
        addc (8|M0)              r18.0<1>:ud   r14.0<1;1,0>:ud   r3.1<0;1,0>:ud   {AccWrEn,Compacted,I@1}
        shr (16|M0)              r16.0<1>:ud   r12.0<1;1,0>:ud   30:w              
        mov (8|M0)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r19.0<1>:ud   r15.0<1;1,0>:ud   r3.1<0;1,0>:ud   {AccWrEn}
        add3 (8|M0)              r24.1<2>:ud   r22.0<1;0>:ud     r16.0<1;0>:ud     r3.2<0>:ud       {I@2}
        mov (8|M8)               r23.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r28.0<1>:ud   r14.0<1;1,0>:ud   r3.3<0;1,0>:ud   {AccWrEn,Compacted}
        mov (8|M0)               r24.0<2>:d    r18.0<1;1,0>:d                  
        mov (8|M0)               r30.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r29.0<1>:ud   r15.0<1;1,0>:ud   r3.3<0;1,0>:ud   {AccWrEn}
        add3 (8|M8)              r26.1<2>:ud   r23.0<1;0>:ud     r17.0<1;0>:ud     r3.2<0>:ud       {I@5}
        mov (8|M8)               r31.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r32.1<2>:ud   r30.0<1;0>:ud     r16.0<1;0>:ud     r3.4<0>:ud       {I@4}
        mov (8|M8)               r26.0<2>:d    r19.0<1;1,0>:d                  
        add3 (8|M8)              r34.1<2>:ud   r31.0<1;0>:ud     r17.0<1;0>:ud     r3.4<0>:ud       {I@3}
        mov (8|M0)               r32.0<2>:d    r28.0<1;1,0>:d                  
        mov (8|M8)               r34.0<2>:d    r29.0<1;1,0>:d                  
// send: load key[s][i] and query[s][i]; accumulate. Loop over i += 128.
        send.ugm (16|M0)         r20      r24     null:0  0x0            0x08200580           {A@4,$3} // wr:4+0, rd:2; load.ugm.d32.a64
        send.ugm (16|M0)         r38      r32     null:0  0x0            0x08200580           {A@1,$4} // wr:4+0, rd:2; load.ugm.d32.a64
        add (16|M0)              r36.0<1>:d    r10.0<1;1,0>:d    128:w               {Compacted}
        cmp (16|M0)   (lt)f1.1   null<1>:d     r36.0<1;1,0>:ud   r5.0<0;1,0>:ud   {I@1}
        sync.allwr                           ($3,$4)                
        mad (16|M0)              r8.0<1>:f     r8.0<1;0>:f       r38.0<1;0>:f      r20.0<1>:f       {Compacted,F@1}
(~f1.1) goto (16|M0)                         L848                  L848                
L824:
        mov (16|M0)              r10.0<1>:f    r36.0<1;1,0>:f                   {Compacted}
(W)     jmpi                                 L488                                
L848:
        join (16|M0)                         L864                                
L864:
// Subgroup sum of the lane dots (sub_group_reduce_add) into r40.0; lane 0 publishes it to SLM partial[subgroup].
(W)     mov (16|M0)              r41.0<1>:ud   0x0:ud                             
        mov (16|M0)              r41.0<1>:f    r8.0<1;1,0>:f                    {Compacted,A@1}
(W)     mov (8|M0)               r45.0<1>:w    0x76543210:v                              
(W)     add (8|M0)               r43.0<1>:f    r41.0<1;1,0>:f    r42.0<1;1,0>:f   {Compacted,F@1}
(W)     add (8|M0)               r45.8<1>:w    r45.0<1;1,0>:w    8:w               {I@1}
(W)     mov (4|M0)               r82.0<1>:ud   r43.4<1;1,0>:ud                  {F@1}
        cmp (16|M0)   (eq)f1.0   null<1>:w     r45.0<1;1,0>:w    0:w               {I@2}
(W)     add (4|M0)               r44.0<1>:f    r43.0<1;1,0>:f    r82.0<1;1,0>:f   {I@2}
(W)     add (1|M0)               r3.5<1>:f     r44.0<0;1,0>:f    r44.2<0;1,0>:f   {F@1}
(W)     add (1|M0)               r3.6<1>:f     r44.1<0;1,0>:f    r44.3<0;1,0>:f  
(W)     add (1|M0)               r40.0<1>:f    r3.5<0;1,0>:f     r3.6<0;1,0>:f    {F@1}
(~f1.0) goto (16|M0)                         L1072                  L1072                
L1040:
(W)     shl (1|M0)               r46.0<1>:d    r2.8<0;1,0>:ub    2:w              
// send: SLM store.
(W)     send.slm (1|M0)          null     r46     r40:1   0x0            0x02008504           {A@1,$5} // wr:1+1, rd:0; store.slm.d32x1t.a32
L1072:
        join (16|M0)                         L1088                                
L1088:
// send: SLM fence, then the work-group barrier.
(W)     send.slm (1|M0)          r47      r2      null:0  0x0            0x0210001F           {$6} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r48.2<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r48.10<1>:ub  r2.11<0;1,0>:ub                  {F@1}
(W)     mov (8|M0)               null<1>:ud    r47.0<1;1,0>:ud                  {$6.dst}
(W)     send.gtwy (1|M0)         null     r48     null:0  0x0            0x02000004           {A@2,$7} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(~f0.0) goto (16|M0)                         L2376                  L2376                
L1192:
(W)     mov (1|M0)               r40.1<1>:f    r5.0<0;1,0>:ud                   {Compacted,$5.src}
(W)     mov (1|M0)               r50.0<1>:ud   0x0:uw                             
        sync.nop                             null                             {Compacted,F@1}
// sqrt(width) (math.sqt) for t = total / sqrt(width), started while the SLM load below is in flight.
(W)     math.sqt (1|M0)          r40.2<1>:f    r40.1<0;1,0>:f                   {$8}
// send: SLM load of partial[0..7] in one block (r49.0..7); they are added in order into r5.7, from 0 like the
// source loop. Then t, its signed square root with a floor of 1e-6 (r46.3), and the sigmoid (r50.6).
(W)     send.slm (1|M0)          r49      r50     null:0  0x0            0x0210C500           {A@1,$9} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     and (1|M0)    (eq)f0.1   r40.3<1>:d    r40.2<0;1,0>:d    2139095040:d               {$8.dst}
(W)     mov (1|M0)               r51.3<1>:ud   0x4F800000:ud                             
(W)     mov (1|M0)               r46.6<1>:ud   0xBF317200:ud                             
(W)     mov (1|M0)               r50.1<1>:ud   0xB5BFBE8E:ud                              {$9.src}
(W&f0.1) sel (1|M0)              r40.4<1>:f    r51.3<0;1,0>:f    1.0:f               {I@3}
(W)     cmp (1|M0)    (ge)f0.1   null<1>:ud    r40.3<0;1,0>:ud   0x64000000:ud              {F@1}
(W)     add (1|M0)               r3.7<1>:f     r49.0<0;1,0>:f    0.0:f               {Compacted,$9.dst}
(W)     mov (1|M0)               r50.7<1>:d    r4.4<0;1,0>:d                   
(W)     add (1|M0)               r5.1<1>:f     r3.7<0;1,0>:f     r49.1<0;1,0>:f   {F@1}
(W&~f0.1) sel (1|M0)             r40.5<1>:f    r40.4<0;1,0>:f    0x2F800000:f              
(W)     add (1|M0)               r5.2<1>:f     r5.1<0;1,0>:f     r49.2<0;1,0>:f   {F@2}
(W)     and (1|M0)    (eq)f0.1   null<1>:d     r40.2<0;1,0>:d    8388607:d               {F@2}
(W)     add (1|M0)               r5.3<1>:f     r5.2<0;1,0>:f     r49.3<0;1,0>:f   {F@1}
(W)     mul (1|M0)               r40.6<1>:f    r40.2<0;1,0>:f    r40.5<0;1,0>:f  
(W)     add (1|M0)               r5.4<1>:f     r5.3<0;1,0>:f     r49.4<0;1,0>:f   {F@2}
(W&~f0.1) cmp (1|M0)  (eq)f0.1   null<1>:d     r40.3<0;1,0>:d    0:w              
(W)     add (1|M0)               r5.5<1>:f     r5.4<0;1,0>:f     r49.5<0;1,0>:f   {F@1}
(W)     math.inv (1|M0)          r40.7<1>:f    r40.6<0;1,0>:f                   {$10}
(W)     add (1|M0)               r5.6<1>:f     r5.5<0;1,0>:f     r49.6<0;1,0>:f   {F@1}
(W)     not (1|M0)               f0.0<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
(W)     add (1|M0)               r5.7<1>:f     r5.6<0;1,0>:f     r49.7<0;1,0>:f   {F@1}
(W)     mov (1|M0)               r51.0<1>:d    r4.5<0;1,0>:d                   
        sync.nop                             null                             {Compacted,$10.dst}
(W)     mul (1|M0)               r44.4<1>:f    r40.7<0;1,0>:f    r5.7<0;1,0>:f    {F@1}
(W&f0.0) cmp (1|M0)   (eq)f0.0   null<1>:f     r5.7<0;1,0>:f     r40.2<0;1,0>:f   {I@2}
(W)     mul (1|M0)               r44.5<1>:f    r44.4<0;1,0>:f    r40.5<0;1,0>:f   {F@2}
(W)     mov (1|M0)               r51.1<1>:d    r4.6<0;1,0>:d                   
(W)     mov (1|M0)               r51.2<1>:d    r4.7<0;1,0>:d                   
(W&~f0.0) sel (1|M0)             r44.6<1>:f    r44.5<0;1,0>:f    1.0:f               {F@1}
(W)     sel (1|M0)    (ge)f0.0   r44.7<1>:f    (abs)r44.6<0;1,0>:f  1e-06:f            {F@1}
(W)     cmp (1|M0)    (lt)f0.0   null<1>:f     r44.6<0;1,0>:f    0.0:f              
(W)     math.sqt (1|M0)          r46.1<1>:f    r44.7<0;1,0>:f                   {@2,$11}
(W)     cmp (1|M0)    (gt)f1.1   null<1>:f     r44.6<0;1,0>:f    0.0:f              
(W&f0.0) sel (1|M0)              r46.2<1>:f    -r46.1<0;1,0>:f   0.0:f               {$11.dst}
(W&f1.1) sel (1|M0)              r46.3<1>:f    r46.1<0;1,0>:f    r46.2<0;1,0>:f   {F@1}
(W)     mul (1|M0)               r46.4<1>:f    r46.3<0;1,0>:f    -1.442695e+00:f               {F@1}
(W)     cmp (1|M0)    (gt)f1.0   null<1>:f     r46.3<0;1,0>:f    105.0:f              
(W)     rndz (1|M0)              r81.0<1>:f    r46.4<0;1,0>:f                   {Compacted,F@2}
(W)     cmp (1|M0)    (lt)f0.1   null<1>:f     r46.3<0;1,0>:f    -105.0:f              
(W)     mad (1|M0)               r46.5<1>:f    -r46.3<0;0>:f     r46.6<0;0>:f      r81.0<0>:f       {F@2}
(W)     math.exp (1|M0)          r80.0<1>:f    r81.0<0;1,0>:f                   {$12}
(W)     mad (1|M0)               r46.7<1>:f    r46.5<0;0>:f      r50.1<0;0>:f      r81.0<0>:f       {F@1}
(W)     mul (1|M0)               r81.1<1>:f    r46.7<0;1,0>:f    1.442695e+00:f               {F@1}
(W)     math.exp (1|M0)          r80.1<1>:f    r81.1<0;1,0>:f                   {@1,$13}
        sync.nop                             null                             {Compacted,$13.dst}
(W)     mul (1|M0)               r50.2<1>:f    r80.0<0;1,0>:f    r80.1<0;1,0>:f   {$12.dst}
(W)     add (1|M0)               r50.3<1>:f    r50.2<0;1,0>:f    1.0:f               {F@1}
(W)     math.inv (1|M0)          r50.4<1>:f    r50.3<0;1,0>:f                   {@1,$14}
(W&~f1.0) sel (1|M0)             r50.5<1>:f    r50.4<0;1,0>:f    1.0:f               {$14.dst}
(W&~f0.1) sel (1|M0)             r50.6<1>:f    r50.5<0;1,0>:f    0.0:f               {F@1}
L2016:
        shl (16|M0)              r52.0<1>:d    r6.0<1;1,0>:d     2:w               {Compacted}
        addc (8|M0)              r54.0<1>:ud   r52.0<1;1,0>:ud   r50.7<0;1,0>:ud  {AccWrEn,Compacted,I@1}
        shr (16|M0)              r56.0<1>:ud   r6.0<1;1,0>:ud    30:w              
        mov (8|M0)               r62.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r55.0<1>:ud   r53.0<1;1,0>:ud   r50.7<0;1,0>:ud  {AccWrEn}
        add3 (8|M0)              r58.1<2>:ud   r62.0<1;0>:ud     r56.0<1;0>:ud     r51.0<0>:ud      {I@2}
        mov (8|M8)               r63.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r58.0<2>:d    r54.0<1;1,0>:d                  
        add3 (8|M8)              r60.1<2>:ud   r63.0<1;0>:ud     r57.0<1;0>:ud     r51.0<0>:ud      {I@2}
        mov (8|M8)               r60.0<2>:d    r55.0<1;1,0>:d                  
        add (16|M0)              r68.0<1>:d    r3.0<0;1,0>:d     r6.0<1;1,0>:d    {Compacted}
// send: load value[i].
        send.ugm (16|M0)         r64      r58     null:0  0x0            0x08200580           {A@2,$0} // wr:4+0, rd:2; load.ugm.d32.a64
        shl (16|M0)              r70.0<1>:d    r68.0<1;1,0>:d    2:w               {Compacted,I@1}
        addc (8|M0)              r72.0<1>:ud   r70.0<1;1,0>:ud   r51.1<0;1,0>:ud  {AccWrEn,Compacted,I@1}
        add (16|M0)              r6.0<1>:d     r6.0<1;1,0>:d     128:w               {Compacted}
        mov (8|M0)               r74.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r73.0<1>:ud   r71.0<1;1,0>:ud   r51.1<0;1,0>:ud  {AccWrEn}
        shr (16|M0)              r68.0<1>:ud   r68.0<1;1,0>:ud   30:w              
        cmp (16|M0)   (lt)f0.0   null<1>:d     r6.0<1;1,0>:ud    r5.0<0;1,0>:ud   {I@4}
        mov (8|M8)               r75.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$15.src}
        add3 (8|M0)              r76.1<2>:ud   r74.0<1;0>:ud     r68.0<1;0>:ud     r51.2<0>:ud      {I@3}
        add3 (8|M8)              r78.1<2>:ud   r75.0<1;0>:ud     r69.0<1;0>:ud     r51.2<0>:ud      {I@2}
        mov (8|M0)               r76.0<2>:d    r72.0<1;1,0>:d                  
        mov (8|M8)               r78.0<2>:d    r73.0<1;1,0>:d                  
        sync.nop                             null                             {Compacted,$0.dst}
        mul (16|M0)              r66.0<1>:f    r64.0<1;1,0>:f    r50.6<0;1,0>:f   {Compacted,F@1}
// send: store gated[s][i]. Loop over i += 128.
        send.ugm (16|M0)         null     r76     r66:2   0x0            0x08000584           {A@1,$15} // wr:4+2, rd:0; store.ugm.d32.a64
(f0.0)  goto.b (16|M0)                       L2376                  L2016                
L2376:
        join (16|M0)                         L2392                                
L2392:
(W)     mov (8|M0)               r127.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
// End of thread.
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L2416:
(W)     mov (16|M0)              null<1>:ud    0xCA3F55FF:ud                             
(W)     mov (16|M0)              null<1>:ud    0x1D0FF31E:ud                             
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
