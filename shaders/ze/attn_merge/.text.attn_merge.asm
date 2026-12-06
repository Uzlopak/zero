// attn_merge: joins qwen35_attn's key segments for one (query head, token) and applies the per-channel output gate
// (port of shaders/qwen35_attn_merge.comp; source shaders/ze/attn_merge.cl). Grid (heads, tokens), 128 work-items per group.
// Baseline from `ocloc compile -device arl-h -cl-intel-greater-than-4GB-buffer-required`; hand-kept from here on.
// Logical SIMD16 ((16|M0) = two 8-wide halves). Tokens: {$n} send scoreboard waits, {I@n}/{F@n}/{A@n} distance to the producing instruction.
//
// Arguments (inline payload r4, cross-thread r5, inferred from use): partials*, qg*, y*, step*, heads (r5.0), width (r5.1), segments (r5.2).
// Group id x = head (r2.1), group id y = token (r2.6). query = token*heads + head (r3.1); stride = width + 2 (r3.2);
// base = query * segments * stride. A segment is `width` values, its peak, its sum. All of this is group-uniform scalar code.
// Passes: (1) best = max of the segment peaks, (2) sum = sum of segment_sum * exp2((peak - best) * log2 e) (scalar, in segment order),
// (3) per channel i = lane, lane+128, ...: merged = sum over segments of value * exp2(...); y = merged * rcp(sum) * sigmoid(gate).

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
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$1.dst}
(W)     addc (1|M0)              r3.0<1>:ud    r4.6<0;1,0>:ud    0x4:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r8.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r8.1<2>:ud    r6.0<0;1,0>:ud    r4.7<0;1,0>:ud   {I@1}
// fetch step.tokens (step* + 4) into r7; groups with token >= tokens leave
(W)     send.ugm (1|M0)          r7       r8      null:0  0x0            0x02108580           {A@1,$3} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     cmp (16|M0)   (lt)f1.0   null<1>:d     r2.6<0;1,0>:ud    r7.0<0;1,0>:ud   {$3.dst}
(~f1.0) goto (16|M0)                         L2448                  L2448                
// query, stride and base indices (scalar); segments == 0 skips the passes
L400:
(W)     mul (1|M0)               acc0.0<1>:d   r2.6<0;1,0>:d     r5.0<0;1,0>:uw   {Compacted,$2.dst}
(W)     mach (1|M0)              r9.0<1>:d     r2.6<0;1,0>:d     r5.0<0;1,0>:d    {Compacted}
(W)     cmp (16|M0)   (eq)f0.0   null<1>:d     r5.2<0;1,0>:d     0:w               {Compacted}
(W)     add (1|M0)               r3.1<1>:d     r9.0<0;1,0>:d     r2.1<0;1,0>:d    {I@2}
(W)     add (1|M0)               r3.2<1>:d     r5.1<0;1,0>:d     2:w              
(W)     mul (1|M0)               acc0.0<1>:d   r3.1<0;1,0>:d     r5.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r10.0<1>:d    r3.1<0;1,0>:d     r5.2<0;1,0>:d   
(~f0.0) goto (16|M0)                         L544                  L544                
L504:
(W)     mov (1|M0)               r3.3<1>:ud    0xFF800000:ud                             
(W)     mov (1|M0)               r3.4<1>:f     0.0:f                               {Compacted}
        goto (16|M0)                         L544                  L1200                
L544:
        join (16|M0)                         L1200                                
L560:
(W)     mov (1|M0)               r3.5<1>:d     r4.0<0;1,0>:d                   
(W)     mov (1|M0)               r3.6<1>:d     r4.1<0;1,0>:d                   
(W)     mov (1|M0)               r3.7<1>:d     0:w                              
(W)     mov (1|M0)               r3.3<1>:f     -inf:f                               {Compacted,I@6}
// Pass 1: best = max(best, peak[s]) for s = 0..segments-1, starting from -inf (sel ge); loads partials[base + s*stride + width]
L616:
(W)     add (1|M0)               r5.3<1>:d     r10.0<0;1,0>:d    r3.7<0;1,0>:d    {I@1}
(W)     add (1|M0)               r3.7<1>:d     r3.7<0;1,0>:d     1:w              
(W)     mul (1|M0)               acc0.0<1>:d   r5.3<0;1,0>:d     r3.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r11.0<1>:d    r5.3<0;1,0>:d     r3.2<0;1,0>:d   
(W)     cmp (16|M0)   (lt)f0.1   null<1>:d     r3.7<0;1,0>:ud    r5.2<0;1,0>:ud   {I@3}
(W)     add (1|M0)               r5.4<1>:d     r11.0<0;1,0>:d    r5.1<0;1,0>:d    {I@2}
(W)     shl (1|M0)               r5.5<1>:d     r5.4<0;1,0>:d     2:w               {I@1}
(W)     shr (1|M0)               r5.6<1>:ud    r5.4<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r12.0<1>:ud   r5.5<0;1,0>:ud    r3.5<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r14.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r16.0<2>:f    r12.0<0;1,0>:f                   {Compacted,I@2}
(W)     add3 (1|M0)              r16.1<2>:ud   r14.0<0;0>:ud     r5.6<0;0>:ud      r3.6<0>:ud       {I@1}
// load peak of segment s
(W)     send.ugm (1|M0)          r13      r16     null:0  0x0            0x02108580           {A@1,$4} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     sel (1|M0)    (ge)f0.0   r3.3<1>:f     r3.3<0;1,0>:f     r13.0<0;1,0>:f   {$4.dst}
(f0.1)  goto.b (16|M0)                       L840                  L616                
L840:
        join (16|M0)                         L1200                                
L856:
(W)     addc (1|M0)              r15.0<1>:ud   r3.5<0;1,0>:ud    0xFFFFFFFC:ud              {AccWrEn}
(W)     mov (1|M0)               r45.0<1>:f    -qnan(0x3FFFFF):f                              
(W)     mov (1|M0)               r18.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.1<1>:d     0:w                              
(W)     mov (1|M0)               r3.4<1>:f     0.0:f                               {Compacted}
(W)     add3 (1|M0)              r5.7<1>:ud    r18.0<0;0>:ud     r3.6<0;0>:ud      r45.0<0>:ud      {A@2}
// Pass 2: sum += sum[s] * exp2((peak[s] - best) * log2 e) (math.exp = native exp2), one fused multiply-add per segment
L936:
(W)     add (1|M0)               r6.2<1>:d     r10.0<0;1,0>:d    r6.1<0;1,0>:d    {I@2}
(W)     add (1|M0)               r6.1<1>:d     r6.1<0;1,0>:d     1:w               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r6.2<0;1,0>:d     r3.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r17.0<1>:d    r6.2<0;1,0>:d     r3.2<0;1,0>:d   
(W)     cmp (16|M0)   (lt)f1.1   null<1>:d     r6.1<0;1,0>:ud    r5.2<0;1,0>:ud   {I@3}
(W)     add3 (1|M0)              r6.3<1>:d     r17.0<0;0>:d      r5.1<0;0>:d       1:w               {I@2}
(W)     shl (1|M0)               r6.4<1>:d     r6.3<0;1,0>:d     2:w               {I@1}
(W)     shr (1|M0)               r8.2<1>:ud    r6.3<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r19.0<1>:ud   r6.4<0;1,0>:ud    r15.0<0;1,0>:ud  {AccWrEn,I@2}
(W)     mov (1|M0)               r22.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r20.0<2>:f    r19.0<0;1,0>:f                   {Compacted,I@2}
(W)     add3 (1|M0)              r20.1<2>:ud   r22.0<0;0>:ud     r8.2<0;0>:ud      r5.7<0>:ud       {I@1}
// load peak[s] and sum[s] (two words)
(W)     send.ugm (1|M0)          r21      r20     null:0  0x0            0x02109580           {A@1,$5} // wr:1+0, rd:1; load.ugm.d32x2t.a64
(W)     add (1|M0)               r6.5<1>:f     r21.0<0;1,0>:f    -r3.3<0;1,0>:f   {$5.dst}
(W)     mul (1|M0)               r6.6<1>:f     r6.5<0;1,0>:f     1.442695e+00:f               {F@1}
(W)     math.exp (1|M0)          r6.7<1>:f     r6.6<0;1,0>:f                    {@1,$6}
(W)     mad (1|M0)               r3.4<1>:f     r3.4<0;0>:f       r6.7<0;0>:f       r21.1<0>:f       {$6.dst}
(f1.1)  goto.b (16|M0)                       L1200                  L936                
// Pass 3 setup: channel i = local id; lanes with i >= width are done; 1/sum by math.inv (r7.3); gate index base query*2*width + width
L1200:
        join (16|M0)                         L2448                                
L1216:
        mov (16|M0)              r23.0<1>:d    r1.0<1;1,0>:uw                  
        cmp (16|M0)   (gt)f1.0   null<1>:d     r5.1<0;1,0>:ud    r23.0<1;1,0>:ud  {I@1}
(~f1.0) goto (16|M0)                         L2448                  L2448                
L1264:
(W)     shl (1|M0)               r7.1<1>:d     r3.1<0;1,0>:d     1:w               {Compacted}
        sync.nop                             null                             {Compacted,F@1}
(W)     math.inv (1|M0)          r7.3<1>:f     r3.4<0;1,0>:f                    {$7}
        sync.nop                             null                             {Compacted,$7.dst}
(W)     add (1|M0)               r7.2<1>:d     r7.1<0;1,0>:d     1:w               {I@1}
(W)     mov (1|M0)               r7.4<1>:d     r4.0<0;1,0>:d                   
(W)     mul (1|M0)               acc0.0<1>:d   r7.2<0;1,0>:d     r5.2<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r25.0<1>:d    r7.2<0;1,0>:d     r5.1<0;1,0>:d   
(W)     mul (1|M0)               acc0.0<1>:d   r3.1<0;1,0>:d     r5.2<0;1,0>:uw  
(W)     mov (1|M0)               r7.5<1>:d     r4.1<0;1,0>:d                   
(W)     mov (1|M0)               r7.6<1>:d     r4.2<0;1,0>:d                   
(W)     mov (1|M0)               r7.7<1>:d     r4.3<0;1,0>:d                   
(W)     mov (1|M0)               r8.3<1>:d     r4.4<0;1,0>:d                   
(W)     mov (1|M0)               r8.4<1>:d     r4.5<0;1,0>:d                   
(W)     mach (1|M0)              r26.0<1>:d    r3.1<0;1,0>:d     r5.1<0;1,0>:d   
// Pass 3 loop over i = lane, lane+128, ...: merged = 0 (r27); per segment merged += partials[base + s*stride + i] * exp2((peak[s]-best) * log2 e)
L1480:
(f0.0)  goto (16|M0)                         L1976                  L1976                
L1496:
        mov (16|M0)              r27.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r8.5<1>:d     0:w                              
// segment loop for this channel
L1520:
(W)     add (1|M0)               r8.6<1>:d     r10.0<0;1,0>:d    r8.5<0;1,0>:d    {I@1}
(W)     add (1|M0)               r8.5<1>:d     r8.5<0;1,0>:d     1:w              
(W)     mul (1|M0)               acc0.0<1>:d   r8.6<0;1,0>:d     r3.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r29.0<1>:d    r8.6<0;1,0>:d     r3.2<0;1,0>:d   
(W)     cmp (16|M0)   (lt)f1.1   null<1>:d     r8.5<0;1,0>:ud    r5.2<0;1,0>:ud   {I@3}
        add (16|M0)              r32.0<1>:d    r29.0<0;1,0>:d    r23.0<1;1,0>:d   {Compacted,I@2}
        shl (16|M0)              r30.0<1>:d    r32.0<1;1,0>:d    2:w               {Compacted,I@1}
(W)     add (1|M0)               r8.7<1>:d     r29.0<0;1,0>:d    r5.1<0;1,0>:d   
        addc (8|M0)              r34.0<1>:ud   r30.0<1;1,0>:ud   r7.4<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     shl (1|M0)               r9.1<1>:d     r8.7<0;1,0>:d     2:w               {I@2}
        mov (8|M0)               r38.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r35.0<1>:ud   r31.0<1;1,0>:ud   r7.4<0;1,0>:ud   {AccWrEn}
(W)     shr (1|M0)               r9.2<1>:ud    r8.7<0;1,0>:ud    30:w              
        mov (8|M8)               r39.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r36.0<1>:ud   r9.1<0;1,0>:ud    r7.4<0;1,0>:ud   {AccWrEn,I@5}
        shr (16|M0)              r32.0<1>:ud   r32.0<1;1,0>:ud   30:w              
(W)     mov (1|M0)               r50.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r44.0<2>:f    r36.0<0;1,0>:f                   {Compacted,I@3}
(W)     add3 (1|M0)              r44.1<2>:ud   r50.0<0;0>:ud     r9.2<0;0>:ud      r7.5<0>:ud       {I@1}
        add3 (8|M0)              r40.1<2>:ud   r38.0<1;0>:ud     r32.0<1;0>:ud     r7.5<0>:ud      
// load peak[s]
(W)     send.ugm (1|M0)          r37      r44     null:0  0x0            0x02108580           {A@1,$9} // wr:1+0, rd:1; load.ugm.d32x1t.a64
        add3 (8|M8)              r42.1<2>:ud   r39.0<1;0>:ud     r33.0<1;0>:ud     r7.5<0>:ud      
        mov (8|M0)               r40.0<2>:d    r34.0<1;1,0>:d                  
        mov (8|M8)               r42.0<2>:d    r35.0<1;1,0>:d                  
// load partials[base + s*stride + i] for 16 lanes
        send.ugm (16|M0)         r46      r40     null:0  0x0            0x08200580           {A@1,$10} // wr:4+0, rd:2; load.ugm.d32.a64
(W)     add (1|M0)               r9.3<1>:f     r37.0<0;1,0>:f    -r3.3<0;1,0>:f   {$9.dst}
(W)     mul (1|M0)               r9.4<1>:f     r9.3<0;1,0>:f     1.442695e+00:f               {F@1}
(W)     math.exp (1|M0)          r9.5<1>:f     r9.4<0;1,0>:f                    {@1,$11}
        sync.nop                             null                             {Compacted,$11.dst}
        mad (16|M0)              r27.0<1>:f    r27.0<1;0>:f      r46.0<1;0>:f      r9.5<0>:f        {Compacted,$10.dst}
(f1.1)  goto.b (16|M0)                       L1944                  L1520                
L1944:
        join (16|M0)                         L1976                                
L1960:
        goto (16|M0)                         L1976                  L2008                
L1976:
        join (16|M0)                         L2008                                
L1992:
        mov (16|M0)              r27.0<1>:ud   0x0:ud                              {F@1}
L2008:
        join (16|M0)                         L2448                                
// Gate: g = qg[query*2*width + width + i]; sigmoid(g) = rcp(1 + exp2(g * -log2 e)); y[query*width + i] = (merged * rcp(sum)) * sigmoid
L2024:
        add (16|M0)              r48.0<1>:d    r25.0<0;1,0>:d    r23.0<1;1,0>:d   {Compacted}
        shl (16|M0)              r51.0<1>:d    r48.0<1;1,0>:d    2:w               {Compacted,I@1}
        addc (8|M0)              r53.0<1>:ud   r51.0<1;1,0>:ud   r7.6<0;1,0>:ud   {AccWrEn,Compacted,I@1}
        shr (16|M0)              r48.0<1>:ud   r48.0<1;1,0>:ud   30:w              
        mov (8|M0)               r55.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r54.0<1>:ud   r52.0<1;1,0>:ud   r7.6<0;1,0>:ud   {AccWrEn}
        add3 (8|M0)              r59.1<2>:ud   r55.0<1;0>:ud     r48.0<1;0>:ud     r7.7<0>:ud       {I@2}
        mov (8|M8)               r58.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r59.0<2>:d    r53.0<1;1,0>:d                  
        add3 (8|M8)              r61.1<2>:ud   r58.0<1;0>:ud     r49.0<1;0>:ud     r7.7<0>:ud       {I@2}
        mov (8|M8)               r61.0<2>:d    r54.0<1;1,0>:d                  
        add (16|M0)              r76.0<1>:d    r26.0<0;1,0>:d    r23.0<1;1,0>:d   {Compacted}
// load the gate value g
        send.ugm (16|M0)         r56      r59     null:0  0x0            0x08200580           {A@2,$12} // wr:4+0, rd:2; load.ugm.d32.a64
        shl (16|M0)              r69.0<1>:d    r76.0<1;1,0>:d    2:w               {Compacted,I@1}
        addc (8|M0)              r71.0<1>:ud   r69.0<1;1,0>:ud   r8.3<0;1,0>:ud   {AccWrEn,Compacted,I@1}
        add (16|M0)              r23.0<1>:d    r23.0<1;1,0>:d    128:w               {Compacted}
        mov (8|M0)               r74.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r72.0<1>:ud   r70.0<1;1,0>:ud   r8.3<0;1,0>:ud   {AccWrEn}
// merged * (1/sum)
        mul (16|M0)              acc2.0<1>:f   r27.0<1;1,0>:f    r7.3<0;1,0>:f    {Compacted}
        shr (16|M0)              r76.0<1>:ud   r76.0<1;1,0>:ud   30:w              
        cmp (16|M0)   (lt)f0.1   null<1>:d     r23.0<1;1,0>:ud   r5.1<0;1,0>:ud   {I@4}
        mov (8|M8)               r82.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$8.src}
        add3 (8|M0)              r78.1<2>:ud   r74.0<1;0>:ud     r76.0<1;0>:ud     r8.4<0>:ud       {I@3}
        add3 (8|M8)              r80.1<2>:ud   r82.0<1;0>:ud     r77.0<1;0>:ud     r8.4<0>:ud       {I@2}
        mov (8|M0)               r78.0<2>:d    r71.0<1;1,0>:d                  
        mov (8|M8)               r80.0<2>:d    r72.0<1;1,0>:d                  
        mul (16|M0)              r56.0<1>:f    r56.0<1;1,0>:f    -1.442695e+00:f               {$12.dst}
        math.exp (16|M0)         r65.0<1>:f    r56.0<1;1,0>:f                   {@1,$13}
        add (16|M0)              r65.0<1>:f    r65.0<1;1,0>:f    1.0:f               {Compacted,$13.dst}
        math.inv (16|M0)         r65.0<1>:f    r65.0<1;1,0>:f                   {@1,$14}
        mul (16|M0)              r67.0<1>:f    acc2.0<1;1,0>:f   r65.0<1;1,0>:f   {Compacted,$14.dst}
// store y[query * width + i]; next channel while i < width
        send.ugm (16|M0)         null     r78     r67:2   0x0            0x08000584           {A@1,$8} // wr:4+2, rd:0; store.ugm.d32.a64
(f0.1)  goto.b (16|M0)                       L2448                  L1480                
// Exit: lanes rejoin and the thread ends.
L2448:
        join (16|M0)                         L2464                                
L2464:
(W)     mov (8|M0)               r127.0<1>:f   r2.0<1;1,0>:f                    {Compacted,$2.src}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
// Trailer after the thread ends: compiler marker words and illegal-instruction padding.
L2488:
(W)     mov (16|M0)              null<1>:ud    0x73C6D22B:ud                             
(W)     mov (16|M0)              null<1>:ud    0x79EA7F35:ud                             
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
