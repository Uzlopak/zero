// dense_exact: batched Q8_0 projection in FP32 (port of shaders/dense_prefill.comp, the INKLING_DENSE_PREFILL_SIMD path; source shaders/ze/dense_exact.cl). SIMD16 logical
// subgroup (two native SIMD8 halves); one subgroup per output row, eight rows per workgroup of 128, four tokens per group (grid ((n+7)/8, (m+3)/4)).
// Arguments (cross-thread payload, 64-bit addresses as dword pairs): x, q8_words, q8_scales, y, step, then k and n. step[1] is the live token count.
// Per lane: sum[0..3] one accumulator per token, panels = k / 16 walked as lane, lane + 16, ...; each panel's four words are dotted with the four tokens' activations
// (four float4 loads per token), into zero-started partial[t] as a fma chain per word (bytes 3,2,1,0), then sum[t] = fma(partial[t], scale, sum[t]).
// Prologue: read the per-thread payload with one block load; the live count is read with a scalar load.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r11.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     addc (1|M0)              r3.0<1>:ud    r2.0<0;1,0>:ud    0x4:ud              {AccWrEn,A@1}
(W)     shl (1|M0)               r2.4<1>:d     r11.1<0;1,0>:d    3:w               {I@3}
(W)     mov (1|M0)               r100.0<1>:ud  acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r2.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@3}
(W)     add (1|M0)               r2.1<2>:ud    r100.0<0;1,0>:ud  r2.1<0;1,0>:ud   {I@1}
(W)     add (1|M0)               r100.3<1>:d   r11.8<0;1,0>:ub   r2.4<0;1,0>:d   
(W)     send.ugm (1|M0)          r107     r2      null:0  0x0            0x02108580           {A@1,$1} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     shl (1|M0)               r2.4<1>:d     r11.6<0;1,0>:d    2:w               {$1.src}
        sync.nop                             null                             {Compacted,$1.dst}
(W)     cmp (16|M0)   (lt)f1.1   null<1>:d     r2.4<0;1,0>:ud    r107.0<0;1,0>:ud {I@1}
(W&f1.1) cmp (16|M0)  (lt)f1.1   null<1>:d     r100.3<0;1,0>:ud  r2.3<0;1,0>:ud  
(~f1.1) goto (16|M0)                         L6768                  L6768                
// Rows >= n and token tiles at or past the live count exit; count = min(4, live - token).
L280:
(W)     mov (8|M0)               r99.0<1>:w    0x76543210:v                              
(W)     shr (1|M0)               r100.2<1>:ud  r2.2<0;1,0>:ud    4:w              
(W)     add (8|M0)               r99.8<1>:w    r99.0<1;1,0>:w    8:w               {I@2}
(W)     add (1|M0)               r100.4<1>:d   r107.0<0;1,0>:d   -r2.4<0;1,0>:d  
        mov (16|M0)              r12.0<1>:d    r99.0<1;1,0>:uw                  {I@2}
        cmp (16|M0)   (gt)f0.0   null<1>:d     r100.2<0;1,0>:ud  r12.0<1;1,0>:ud  {I@1}
(f0.0)  goto (16|M0)                         L456                  L456                
L392:
        mov (16|M0)              r80.0<1>:ud   0x0:ud                             
        mov (16|M0)              r82.0<1>:ud   0x0:ud                             
        mov (16|M0)              r84.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r86.0<1>:f    0.0:f                               {Compacted}
        goto (16|M0)                         L456                  L4904                
L456:
        join (16|M0)                         L4904                                
L472:
(W)     shr (1|M0)               r2.0<1>:ud    r2.2<0;1,0>:ud    2:w              
(W)     mul (1|M0)               acc0.0<1>:d   r100.3<0;1,0>:d   r100.4<0;1,0>:uw
(W)     add (1|M0)               r2.1<1>:d     r2.4<0;1,0>:d     1:w              
(W)     mach (1|M0)              r106.0<1>:d   r100.3<0;1,0>:d   r100.2<0;1,0>:d 
(W)     mul (1|M0)               acc0.0<1>:d   r2.4<0;1,0>:d     r2.0<0;1,0>:uw   {Compacted,I@4}
(W)     mach (1|M0)              r105.0<1>:d   r2.4<0;1,0>:d     r2.0<0;1,0>:d    {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r2.1<0;1,0>:d     r2.0<0;1,0>:uw   {Compacted,I@4}
(W)     mach (1|M0)              r104.0<1>:d   r2.1<0;1,0>:d     r2.0<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r2.1<1>:d     r2.4<0;1,0>:d     2:w              
        mov (16|M0)              r86.0<1>:f    0.0:f                               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r2.1<0;1,0>:d     r2.0<0;1,0>:uw   {Compacted,I@1}
(W)     mach (1|M0)              r101.0<1>:d   r2.1<0;1,0>:d     r2.0<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r2.1<1>:d     r2.4<0;1,0>:d     3:w              
        mov (16|M0)              r84.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r82.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r80.0<1>:f    0.0:f                               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r2.1<0;1,0>:d     r2.0<0;1,0>:uw   {Compacted,I@1}
(W)     mov (1|M0)               r100.1<1>:d   r1.4<0;1,0>:d                   
(W)     mov (1|M0)               r2.7<1>:d     r1.5<0;1,0>:d                   
(W)     mov (1|M0)               r2.6<1>:d     r1.2<0;1,0>:d                   
(W)     mov (1|M0)               r2.5<1>:d     r1.3<0;1,0>:d                   
(W)     mov (1|M0)               r2.2<1>:f     0.0:f                               {Compacted}
(W)     mach (1|M0)              r100.0<1>:d   r2.1<0;1,0>:d     r2.0<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               r2.1<1>:d     r1.0<0;1,0>:d                   
(W)     mov (1|M0)               r2.0<1>:d     r1.1<0;1,0>:d                   
// Panel loop body: the loads below fetch the panel's four weight words, the four tokens' activation float4s (8-register block loads) and the FP16 scale pair;
// the mad instructions are the unrolled word chains of the four tokens.
L768:
        add (16|M0)              r64.0<1>:d    r106.0<0;1,0>:d   r12.0<1;1,0>:d   {Compacted}
        and (16|M0)              r4.0<1>:d     r64.0<1;1,0>:d    -4:w               {Compacted,I@1}
        addc (8|M0)              r58.0<1>:ud   r100.1<0;1,0>:ud  r4.0<1;1,0>:ud   {AccWrEn,Compacted,I@1}
        shl (16|M0)              r62.0<1>:d    r12.0<1;1,0>:d    2:w               {Compacted}
        shl (16|M0)              r8.0<1>:d     r64.0<1;1,0>:d    4:w               {Compacted}
        mov (8|M0)               r60.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r59.0<1>:ud   r100.1<0;1,0>:ud  r5.0<1;1,0>:ud   {AccWrEn}
        add (16|M0)              r28.0<1>:d    r105.0<0;1,0>:d   r62.0<1;1,0>:d   {Compacted,I@4}
        mov (8|M8)               r61.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r4.0<1>:ud    r8.0<1;1,0>:ud    r2.6<0;1,0>:ud   {AccWrEn,Compacted,I@5}
        shl (16|M0)              r16.0<1>:d    r28.0<1;1,0>:d    4:w               {Compacted,I@3}
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r5.0<1>:ud    r9.0<1;1,0>:ud    r2.6<0;1,0>:ud   {AccWrEn}
        add (16|M0)              r24.0<1>:d    r104.0<0;1,0>:d   r62.0<1;1,0>:d   {Compacted}
        mov (8|M8)               r30.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r26.0<1>:ud   r16.0<1;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn,Compacted,I@5}
        shl (16|M0)              r14.0<1>:d    r24.0<1;1,0>:d    4:w               {Compacted,I@3}
        mov (8|M0)               r48.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r27.0<1>:ud   r17.0<1;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn}
        add (16|M0)              r42.0<1>:d    r101.0<0;1,0>:d   r62.0<1;1,0>:d   {Compacted}
        mov (8|M8)               r39.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r22.0<1>:ud   r14.0<1;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn,Compacted,I@5}
        shl (16|M0)              r8.0<1>:d     r42.0<1;1,0>:d    4:w               {Compacted,I@3}
        mov (8|M0)               r46.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r23.0<1>:ud   r15.0<1;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn}
        add (16|M0)              r40.0<1>:d    r100.0<0;1,0>:d   r62.0<1;1,0>:d   {Compacted}
        mov (8|M8)               r47.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r36.0<1>:ud   r8.0<1;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn,Compacted,I@5}
        shl (16|M0)              r14.0<1>:d    r40.0<1;1,0>:d    4:w               {Compacted,I@3}
        mov (8|M0)               r44.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r37.0<1>:ud   r9.0<1;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
        add3 (16|M0)             r20.0<1>:d    r105.0<0;0>:d     r62.0<1;0>:d      1:w              
        mov (8|M8)               r50.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r34.0<1>:ud   r14.0<1;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn,Compacted,I@5}
        shl (16|M0)              r8.0<1>:d     r20.0<1;1,0>:d    4:w               {Compacted,I@3}
        mov (8|M0)               r38.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r35.0<1>:ud   r15.0<1;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn}
        shr (16|M0)              r28.0<1>:ud   r28.0<1;1,0>:ud   28:w              
        mov (8|M8)               r51.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r18.0<1>:ud   r8.0<1;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn,Compacted,I@5}
        shr (16|M0)              r24.0<1>:ud   r24.0<1;1,0>:ud   28:w              
        mov (8|M0)               r66.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r19.0<1>:ud   r9.0<1;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
        shr (16|M0)              r8.0<1>:ud    r64.0<1;1,0>:ud   28:w              
        add3 (8|M0)              r14.1<2>:ud   r6.0<1;0>:ud      r8.0<1;0>:ud      r2.5<0>:ud       {I@1}
        add3 (8|M8)              r16.1<2>:ud   r30.0<1;0>:ud     r9.0<1;0>:ud      r2.5<0>:ud      
        mov (8|M0)               r14.0<2>:d    r4.0<1;1,0>:d                   
        mov (8|M8)               r16.0<2>:d    r5.0<1;1,0>:d                   
        shr (16|M0)              r42.0<1>:ud   r42.0<1;1,0>:ud   28:w              
        send.ugm (16|M0)         r3       r14     null:0  0x0            0x08803580           {A@2,$2} // wr:4+0, rd:8; load.ugm.d32x4.a64
        shr (16|M0)              r40.0<1>:ud   r40.0<1;1,0>:ud   28:w              
        add3 (8|M8)              r32.1<2>:ud   r39.0<1;0>:ud     r29.0<1;0>:ud     r2.0<0>:ud      
        add3 (8|M0)              r30.1<2>:ud   r48.0<1;0>:ud     r28.0<1;0>:ud     r2.0<0>:ud      
        mov (8|M8)               r32.0<2>:d    r27.0<1;1,0>:d                  
        mov (8|M0)               r30.0<2>:d    r26.0<1;1,0>:d                  
        sync.nop                             null                             {Compacted,$2.src}
        add3 (8|M0)              r14.1<2>:ud   r38.0<1;0>:ud     r40.0<1;0>:ud     r2.0<0>:ud       {I@5}
        add3 (8|M8)              r16.1<2>:ud   r51.0<1;0>:ud     r41.0<1;0>:ud     r2.0<0>:ud      
        add3 (8|M8)              r28.1<2>:ud   r47.0<1;0>:ud     r25.0<1;0>:ud     r2.0<0>:ud      
        add3 (8|M0)              r26.1<2>:ud   r46.0<1;0>:ud     r24.0<1;0>:ud     r2.0<0>:ud      
        mov (8|M0)               r14.0<2>:d    r34.0<1;1,0>:d                  
        mov (8|M8)               r16.0<2>:d    r35.0<1;1,0>:d                  
        mov (8|M8)               r28.0<2>:d    r23.0<1;1,0>:d                  
        mov (8|M0)               r26.0<2>:d    r22.0<1;1,0>:d                  
        add3 (8|M8)              r24.1<2>:ud   r50.0<1;0>:ud     r43.0<1;0>:ud     r2.0<0>:ud      
        send.ugm (16|M0)         r46      r30     null:0  0x0            0x08803580           {A@1,$3} // wr:4+0, rd:8; load.ugm.d32x4.a64
        add3 (8|M0)              r22.1<2>:ud   r44.0<1;0>:ud     r42.0<1;0>:ud     r2.0<0>:ud      
        mov (8|M8)               r24.0<2>:d    r37.0<1;1,0>:d                  
        mov (8|M0)               r22.0<2>:d    r36.0<1;1,0>:d                  
        send.ugm (16|M0)         r38      r26     null:0  0x0            0x08803580           {A@3,$4} // wr:4+0, rd:8; load.ugm.d32x4.a64
        send.ugm (16|M0)         r30      r22     null:0  0x0            0x08803580           {A@1,$5} // wr:4+0, rd:8; load.ugm.d32x4.a64
        send.ugm (16|M0)         r22      r14     null:0  0x0            0x08803580           {$6} // wr:4+0, rd:8; load.ugm.d32x4.a64
        shr (16|M0)              r20.0<1>:ud   r20.0<1;1,0>:ud   28:w              
        mov (8|M8)               r67.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r54.1<2>:ud   r66.0<1;0>:ud     r20.0<1;0>:ud     r2.0<0>:ud       {I@2}
        add3 (8|M8)              r56.1<2>:ud   r67.0<1;0>:ud     r21.0<1;0>:ud     r2.0<0>:ud       {I@2}
        mov (8|M0)               r54.0<2>:d    r18.0<1;1,0>:d                  
        mov (8|M8)               r56.0<2>:d    r19.0<1;1,0>:d                  
        add3 (16|M0)             r78.0<1>:d    r105.0<0;0>:d     r62.0<1;0>:d      2:w              
        send.ugm (16|M0)         r14      r54     null:0  0x0            0x08803580           {A@2,$7} // wr:4+0, rd:8; load.ugm.d32x4.a64
        add (8|M0)               r54.1<2>:ud   r60.0<1;1,0>:ud   r2.7<0;1,0>:ud   {$7.src}
        add (8|M8)               r56.1<2>:ud   r61.0<1;1,0>:ud   r2.7<0;1,0>:ud  
        mov (8|M0)               r54.0<2>:d    r58.0<1;1,0>:d                  
        mov (8|M8)               r56.0<2>:d    r59.0<1;1,0>:d                  
        and (16|M0)   (eq)f1.0   null<1>:d     r64.0<1;1,0>:d    2:w              
        send.ugm (16|M0)         r88      r54     null:0  0x0            0x08200580           {A@2,$8} // wr:4+0, rd:2; load.ugm.d32.a64
        add (16|M0)              r12.0<1>:d    r12.0<1;1,0>:d    16:w               {Compacted}
        cmp (16|M0)   (lt)f0.1   null<1>:d     r12.0<1;1,0>:ud   r100.2<0;1,0>:ud {I@1}
        sync.nop                             null                             {Compacted,$8.src}
        shl (16|M0)              r54.0<1>:d    r3.0<1;1,0>:d     8:w               {Compacted,$2.dst}
        asr (16|M0)              r58.0<1>:d    r3.0<1;1,0>:d     24:w               {Compacted}
        shl (16|M0)              r56.0<1>:d    r3.0<1;1,0>:d     16:w               {Compacted}
        asr (16|M0)              r54.0<1>:d    r54.0<1;1,0>:d    24:w               {Compacted,I@3}
        mov (16|M0)              r68.0<1>:f    r58.0<1;1,0>:d                   {Compacted,I@3}
        asr (16|M0)              r56.0<1>:d    r56.0<1;1,0>:d    24:w               {Compacted,I@2}
        mov (16|M0)              r60.0<1>:f    r54.0<1;1,0>:d                   {Compacted,I@2}
        mov (16|M0)              r58.0<1>:f    r56.0<1;1,0>:d                   {Compacted,I@1}
        sync.nop                             null                             {Compacted,$3.dst}
        mad (16|M0)              r54.0<1>:f    r2.2<0;0>:f       r52.0<1;0>:f      r68.0<1>:f       {Compacted,F@3}
        mov (16|M0)              r72.0<1>:f    r5.0<4;1,0>:b                   
        mad (16|M0)              acc2.0<1>:f   r2.2<0;0>:f       r44.0<1;0>:f      r68.0<1>:f       {Compacted,$4.dst}
        mad (16|M0)              acc0.0<1>:f   r2.2<0;0>:f       r36.0<1;0>:f      r68.0<1>:f       {Compacted,$5.dst}
        mad (16|M0)              r36.0<1>:f    r2.2<0;0>:f       r28.0<1;0>:f      r68.0<1>:f       {Compacted,$6.dst}
        mad (16|M0)              r28.0<1>:f    r54.0<1;0>:f      r50.0<1;0>:f      r60.0<1>:f       {Compacted,F@5}
        mad (16|M0)              r54.0<1>:f    acc2.0<1;0>:f     r42.0<1;0>:f      r60.0<1>:f      
        mad (16|M0)              r50.0<1>:f    acc0.0<1;0>:f     r34.0<1;0>:f      r60.0<1>:f      
        mov (16|M0)              r42.0<1>:f    r3.0<4;1,0>:b                   
        mad (16|M0)              acc2.0<1>:f   r36.0<1;0>:f      r26.0<1;0>:f      r60.0<1>:f       {Compacted,F@5}
        asr (16|M0)              r44.0<1>:d    r5.0<1;1,0>:d     24:w               {Compacted}
        shl (16|M0)              r26.0<1>:d    r5.0<1;1,0>:d     8:w               {Compacted,F@1}
        mad (16|M0)              acc0.0<1>:f   r28.0<1;0>:f      r48.0<1;0>:f      r58.0<1>:f       {Compacted}
        mov (16|M0)              r76.0<1>:f    r44.0<1;1,0>:d                   {Compacted,I@2}
        asr (16|M0)              r26.0<1>:d    r26.0<1;1,0>:d    24:w               {Compacted,I@1}
        mad (16|M0)              r28.0<1>:f    r54.0<1;0>:f      r40.0<1;0>:f      r58.0<1>:f       {Compacted}
        mad (16|M0)              r40.0<1>:f    r50.0<1;0>:f      r32.0<1;0>:f      r58.0<1>:f       {Compacted}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r24.0<1;0>:f      r58.0<1>:f      
        shl (16|M0)              r24.0<1>:d    r5.0<1;1,0>:d     16:w               {Compacted,F@1}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r46.0<1;0>:f      r42.0<1>:f      
        mov (16|M0)              r70.0<1>:f    r26.0<1;1,0>:d                   {Compacted,I@2}
        mad (16|M0)              r90.0<1>:f    acc2.0<1;0>:f     r22.0<1;0>:f      r42.0<1>:f      
        asr (16|M0)              r24.0<1>:d    r24.0<1;1,0>:d    24:w               {Compacted,I@1}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r20.0<1;0>:f      r76.0<1>:f       {$7.dst}
        mov (16|M0)              r74.0<1>:f    r24.0<1;1,0>:d                   {Compacted,I@1}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r18.0<1;0>:f      r70.0<1>:f       {F@4}
        add3 (16|M0)             r20.0<1>:d    r104.0<0;0>:d     r62.0<1;0>:d      1:w               {F@3}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r16.0<1;0>:f      r74.0<1>:f       {F@2}
        mad (16|M0)              r92.0<1>:f    acc0.0<1;0>:f     r14.0<1;0>:f      r72.0<1>:f      
        shl (16|M0)              r14.0<1>:d    r20.0<1;1,0>:d    4:w               {Compacted,A@1}
        add3 (16|M0)             r16.0<1>:d    r101.0<0;0>:d     r62.0<1;0>:d      1:w              
        addc (8|M0)              r18.0<1>:ud   r14.0<1;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        shl (16|M0)              r24.0<1>:d    r16.0<1;1,0>:d    4:w               {Compacted,I@2}
        mov (8|M0)               r46.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r19.0<1>:ud   r15.0<1;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn}
        mad (16|M0)              acc2.0<1>:f   r28.0<1;0>:f      r38.0<1;0>:f      r42.0<1>:f       {Compacted}
        mad (16|M0)              r94.0<1>:f    r40.0<1;0>:f      r30.0<1;0>:f      r42.0<1>:f       {Compacted}
        add3 (16|M0)             r40.0<1>:d    r100.0<0;0>:d     r62.0<1;0>:d      1:w               {F@1}
        mov (8|M8)               r43.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r14.0<1>:ud   r24.0<1;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn,Compacted,I@5}
        shl (16|M0)              r22.0<1>:d    r40.0<1;1,0>:d    4:w               {Compacted,I@3}
        mov (8|M0)               r42.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r15.0<1>:ud   r25.0<1;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn}
        shl (16|M0)              r24.0<1>:d    r78.0<1;1,0>:d    4:w               {Compacted}
        mov (8|M8)               r54.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r38.0<1>:ud   r22.0<1;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn,Compacted,I@5}
        add3 (16|M0)             r28.0<1>:d    r104.0<0;0>:d     r62.0<1;0>:d      2:w              
        mov (8|M0)               r44.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r39.0<1>:ud   r23.0<1;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn}
        shl (16|M0)              r22.0<1>:d    r28.0<1;1,0>:d    4:w               {Compacted,I@3}
        mov (8|M8)               r47.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r30.0<1>:ud   r24.0<1;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn,Compacted}
        shr (16|M0)              r20.0<1>:ud   r20.0<1;1,0>:ud   28:w              
        mov (8|M0)               r36.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r31.0<1>:ud   r25.0<1;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn}
        add3 (16|M0)             r24.0<1>:d    r101.0<0;0>:d     r62.0<1;0>:d      2:w              
        mov (8|M8)               r103.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r26.0<1>:ud   r22.0<1;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn,Compacted,I@7}
        shl (16|M0)              r32.0<1>:d    r24.0<1;1,0>:d    4:w               {Compacted,I@3}
        mov (8|M0)               r66.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r27.0<1>:ud   r23.0<1;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn}
        shr (16|M0)              r16.0<1>:ud   r16.0<1;1,0>:ud   28:w              
        mov (8|M8)               r67.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r22.0<1>:ud   r32.0<1;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn,Compacted,I@5}
        shr (16|M0)              r40.0<1>:ud   r40.0<1;1,0>:ud   28:w              
        add3 (8|M8)              r34.1<2>:ud   r43.0<1;0>:ud     r21.0<1;0>:ud     r2.0<0>:ud      
        mov (8|M0)               r98.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M8)               r34.0<2>:d    r19.0<1;1,0>:d                  
        addc (8|M8)              r23.0<1>:ud   r33.0<1;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn}
        add3 (8|M0)              r32.1<2>:ud   r46.0<1;0>:ud     r20.0<1;0>:ud     r2.0<0>:ud      
        mov (8|M0)               r32.0<2>:d    r18.0<1;1,0>:d                  
        add3 (8|M8)              r20.1<2>:ud   r54.0<1;0>:ud     r17.0<1;0>:ud     r2.0<0>:ud       {I@7}
        add3 (8|M0)              r18.1<2>:ud   r42.0<1;0>:ud     r16.0<1;0>:ud     r2.0<0>:ud      
        mov (8|M8)               r20.0<2>:d    r15.0<1;1,0>:d                  
        mov (8|M0)               r18.0<2>:d    r14.0<1;1,0>:d                  
        send.ugm (16|M0)         r54      r32     null:0  0x0            0x08803580           {A@4,$9} // wr:4+0, rd:8; load.ugm.d32x4.a64
        add3 (8|M8)              r16.1<2>:ud   r47.0<1;0>:ud     r41.0<1;0>:ud     r2.0<0>:ud      
        send.ugm (16|M0)         r46      r18     null:0  0x0            0x08803580           {A@1,$10} // wr:4+0, rd:8; load.ugm.d32x4.a64
        add3 (8|M0)              r14.1<2>:ud   r44.0<1;0>:ud     r40.0<1;0>:ud     r2.0<0>:ud      
        mov (8|M8)               r16.0<2>:d    r39.0<1;1,0>:d                  
        mov (8|M0)               r14.0<2>:d    r38.0<1;1,0>:d                  
        shr (16|M0)              r78.0<1>:ud   r78.0<1;1,0>:ud   28:w              
        send.ugm (16|M0)         r38      r14     null:0  0x0            0x08803580           {A@2,$11} // wr:4+0, rd:8; load.ugm.d32x4.a64
        shr (16|M0)              r28.0<1>:ud   r28.0<1;1,0>:ud   28:w              
        shr (16|M0)              r24.0<1>:ud   r24.0<1;1,0>:ud   28:w              
        mov (8|M8)               r102.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$10.src}
        add3 (8|M0)              r18.1<2>:ud   r36.0<1;0>:ud     r78.0<1;0>:ud     r2.0<0>:ud       {I@4}
        add3 (8|M8)              r20.1<2>:ud   r103.0<1;0>:ud    r79.0<1;0>:ud     r2.0<0>:ud      
        sync.nop                             null                             {Compacted,$11.src}
        add3 (8|M0)              r14.1<2>:ud   r66.0<1;0>:ud     r28.0<1;0>:ud     r2.0<0>:ud       {I@5}
        add3 (8|M8)              r16.1<2>:ud   r67.0<1;0>:ud     r29.0<1;0>:ud     r2.0<0>:ud      
        mov (8|M0)               r18.0<2>:d    r30.0<1;1,0>:d                  
        add3 (8|M8)              r68.1<2>:ud   r102.0<1;0>:ud    r25.0<1;0>:ud     r2.0<0>:ud       {I@6}
        mov (8|M8)               r20.0<2>:d    r31.0<1;1,0>:d                  
        mov (8|M0)               r14.0<2>:d    r26.0<1;1,0>:d                  
        mov (8|M8)               r16.0<2>:d    r27.0<1;1,0>:d                  
        add3 (8|M0)              r66.1<2>:ud   r98.0<1;0>:ud     r24.0<1;0>:ud     r2.0<0>:ud      
        mov (8|M8)               r68.0<2>:d    r23.0<1;1,0>:d                  
        mov (8|M0)               r66.0<2>:d    r22.0<1;1,0>:d                  
        send.ugm (16|M0)         r30      r18     null:0  0x0            0x08803580           {A@6,$12} // wr:4+0, rd:8; load.ugm.d32x4.a64
        send.ugm (16|M0)         r22      r14     null:0  0x0            0x08803580           {A@1,$13} // wr:4+0, rd:8; load.ugm.d32x4.a64
        send.ugm (16|M0)         r14      r66     null:0  0x0            0x08803580           {$14} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mad (16|M0)              acc0.0<1>:f   acc2.0<1;0>:f     r60.0<1;0>:f      r76.0<1>:f       {$9.dst}
        mad (16|M0)              r68.0<1>:f    acc0.0<1;0>:f     r58.0<1;0>:f      r70.0<1>:f       {$14.src}
        mad (16|M0)              acc2.0<1>:f   r94.0<1;0>:f      r52.0<1;0>:f      r76.0<1>:f       {Compacted,$10.dst}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r50.0<1;0>:f      r70.0<1>:f      
        asr (16|M0)              r66.0<1>:d    r7.0<1;1,0>:d     24:w               {Compacted}
        mad (16|M0)              acc0.0<1>:f   r90.0<1;0>:f      r44.0<1;0>:f      r76.0<1>:f       {Compacted,$11.dst}
        mad (16|M0)              r50.0<1>:f    acc0.0<1;0>:f     r42.0<1;0>:f      r70.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   r68.0<1;0>:f      r56.0<1;0>:f      r74.0<1>:f       {Compacted,F@5}
        shl (16|M0)              r42.0<1>:d    r7.0<1;1,0>:d     8:w               {Compacted,F@2}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r48.0<1;0>:f      r74.0<1>:f      
        mov (16|M0)              r60.0<1>:f    r66.0<1;1,0>:d                   {Compacted,I@2}
        mad (16|M0)              r52.0<1>:f    acc0.0<1;0>:f     r54.0<1;0>:f      r72.0<1>:f      
        asr (16|M0)              r42.0<1>:d    r42.0<1;1,0>:d    24:w               {Compacted,I@1}
        mad (16|M0)              r48.0<1>:f    r50.0<1;0>:f      r40.0<1;0>:f      r74.0<1>:f       {Compacted}
        mad (16|M0)              r44.0<1>:f    acc2.0<1;0>:f     r46.0<1;0>:f      r72.0<1>:f      
        shl (16|M0)              r40.0<1>:d    r7.0<1;1,0>:d     16:w               {Compacted,F@2}
        mov (16|M0)              r54.0<1>:f    r42.0<1;1,0>:d                   {Compacted,I@2}
        asr (16|M0)              r40.0<1>:d    r40.0<1;1,0>:d    24:w               {Compacted,I@1}
        mad (16|M0)              acc0.0<1>:f   r92.0<1;0>:f      r36.0<1;0>:f      r60.0<1>:f       {Compacted,$12.dst}
        mad (16|M0)              acc2.0<1>:f   r52.0<1;0>:f      r28.0<1;0>:f      r60.0<1>:f       {Compacted,$13.dst}
        sync.nop                             null                             {Compacted,$14.dst}
        mad (16|M0)              r28.0<1>:f    r44.0<1;0>:f      r20.0<1;0>:f      r60.0<1>:f       {Compacted,F@4}
        mad (16|M0)              r76.0<1>:f    r48.0<1;0>:f      r38.0<1;0>:f      r72.0<1>:f       {Compacted}
        mov (16|M0)              r58.0<1>:f    r40.0<1;1,0>:d                   {Compacted,I@1}
        mad (16|M0)              r38.0<1>:f    acc0.0<1;0>:f     r34.0<1;0>:f      r54.0<1>:f       {F@6}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r26.0<1;0>:f      r54.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   r28.0<1;0>:f      r18.0<1;0>:f      r54.0<1>:f       {Compacted,F@5}
        mov (16|M0)              r56.0<1>:f    r7.0<4;1,0>:b                   
        add3 (16|M0)             r46.0<1>:d    r100.0<0;0>:d     r62.0<1;0>:d      2:w              
        mad (16|M0)              r18.0<1>:f    acc2.0<1;0>:f     r24.0<1;0>:f      r58.0<1>:f       {F@5}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r16.0<1;0>:f      r58.0<1>:f      
        mad (16|M0)              acc2.0<1>:f   r38.0<1;0>:f      r32.0<1;0>:f      r58.0<1>:f       {Compacted,F@6}
        mad (16|M0)              r70.0<1>:f    acc0.0<1;0>:f     r14.0<1;0>:f      r56.0<1>:f       {F@4}
        shl (16|M0)              r14.0<1>:d    r46.0<1;1,0>:d    4:w               {Compacted,A@1}
        mad (16|M0)              r74.0<1>:f    acc2.0<1;0>:f     r30.0<1;0>:f      r56.0<1>:f      
        add3 (16|M0)             r20.0<1>:d    r105.0<0;0>:d     r62.0<1;0>:d      3:w              
        addc (8|M0)              r30.0<1>:ud   r14.0<1;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn,Compacted,A@1}
        shl (16|M0)              r16.0<1>:d    r20.0<1;1,0>:d    4:w               {Compacted,I@2}
        mov (8|M0)               r36.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r31.0<1>:ud   r15.0<1;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn}
        add3 (16|M0)             r40.0<1>:d    r104.0<0;0>:d     r62.0<1;0>:d      3:w              
        mad (16|M0)              r72.0<1>:f    r18.0<1;0>:f      r22.0<1;0>:f      r56.0<1>:f       {Compacted}
        mov (8|M8)               r38.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r18.0<1>:ud   r16.0<1;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn,Compacted,A@1}
        shl (16|M0)              r14.0<1>:d    r40.0<1;1,0>:d    4:w               {Compacted,I@3}
        mov (8|M0)               r42.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r19.0<1>:ud   r17.0<1;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn}
        add3 (16|M0)             r28.0<1>:d    r101.0<0;0>:d     r62.0<1;0>:d      3:w              
        mov (8|M8)               r66.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r34.0<1>:ud   r14.0<1;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn,Compacted,I@5}
        shl (16|M0)              r24.0<1>:d    r28.0<1;1,0>:d    4:w               {Compacted,I@3}
        mov (8|M0)               r44.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r35.0<1>:ud   r15.0<1;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn}
        add3 (16|M0)             r26.0<1>:d    r100.0<0;0>:d     r62.0<1;0>:d      3:w              
        shr (16|M0)              r46.0<1>:ud   r46.0<1;1,0>:ud   28:w              
        mov (8|M8)               r62.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r32.0<1>:ud   r24.0<1;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn,Compacted,I@6}
        shl (16|M0)              r22.0<1>:d    r26.0<1;1,0>:d    4:w               {Compacted,I@4}
        add3 (8|M0)              r14.1<2>:ud   r36.0<1;0>:ud     r46.0<1;0>:ud     r2.0<0>:ud       {I@4}
        add3 (8|M8)              r16.1<2>:ud   r38.0<1;0>:ud     r47.0<1;0>:ud     r2.0<0>:ud      
        mov (8|M0)               r14.0<2>:d    r30.0<1;1,0>:d                  
        mov (8|M8)               r16.0<2>:d    r31.0<1;1,0>:d                  
        mov (8|M0)               r38.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r33.0<1>:ud   r25.0<1;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn}
        send.ugm (16|M0)         r46      r14     null:0  0x0            0x08803580           {A@3,$15} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mov (8|M8)               r39.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r30.0<1>:ud   r22.0<1;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn,Compacted}
        shr (16|M0)              r20.0<1>:ud   r20.0<1;1,0>:ud   28:w              
        mov (8|M0)               r36.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r31.0<1>:ud   r23.0<1;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn}
        shr (16|M0)              r40.0<1>:ud   r40.0<1;1,0>:ud   28:w              
        shr (16|M0)              r28.0<1>:ud   r28.0<1;1,0>:ud   28:w              
        shr (16|M0)              r26.0<1>:ud   r26.0<1;1,0>:ud   28:w              
        mov (8|M8)               r43.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M8)              r24.1<2>:ud   r66.0<1;0>:ud     r21.0<1;0>:ud     r2.0<0>:ud       {I@7}
        add3 (8|M0)              r22.1<2>:ud   r42.0<1;0>:ud     r20.0<1;0>:ud     r2.0<0>:ud      
        sync.nop                             null                             {Compacted,$15.src}
        add3 (8|M0)              r14.1<2>:ud   r38.0<1;0>:ud     r28.0<1;0>:ud     r2.0<0>:ud       {I@5}
        add3 (8|M8)              r16.1<2>:ud   r39.0<1;0>:ud     r29.0<1;0>:ud     r2.0<0>:ud      
        mov (8|M8)               r24.0<2>:d    r19.0<1;1,0>:d                  
        add3 (8|M0)              r66.1<2>:ud   r36.0<1;0>:ud     r26.0<1;0>:ud     r2.0<0>:ud       {I@7}
        add3 (8|M8)              r68.1<2>:ud   r43.0<1;0>:ud     r27.0<1;0>:ud     r2.0<0>:ud       {I@7}
        mov (8|M0)               r22.0<2>:d    r18.0<1;1,0>:d                  
        add3 (8|M8)              r20.1<2>:ud   r62.0<1;0>:ud     r41.0<1;0>:ud     r2.0<0>:ud      
        mov (8|M0)               r14.0<2>:d    r32.0<1;1,0>:d                  
        mov (8|M8)               r16.0<2>:d    r33.0<1;1,0>:d                  
        mov (8|M0)               r66.0<2>:d    r30.0<1;1,0>:d                  
        mov (8|M8)               r68.0<2>:d    r31.0<1;1,0>:d                  
        add3 (8|M0)              r18.1<2>:ud   r44.0<1;0>:ud     r40.0<1;0>:ud     r2.0<0>:ud      
        mov (8|M8)               r20.0<2>:d    r35.0<1;1,0>:d                  
        mov (8|M0)               r18.0<2>:d    r34.0<1;1,0>:d                  
        send.ugm (16|M0)         r38      r22     null:0  0x0            0x08803580           {A@3,$0} // wr:4+0, rd:8; load.ugm.d32x4.a64
        send.ugm (16|M0)         r30      r18     null:0  0x0            0x08803580           {A@1,$1} // wr:4+0, rd:8; load.ugm.d32x4.a64
        send.ugm (16|M0)         r22      r14     null:0  0x0            0x08803580           {$2} // wr:4+0, rd:8; load.ugm.d32x4.a64
        send.ugm (16|M0)         r14      r66     null:0  0x0            0x08803580           {$3} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mad (16|M0)              acc0.0<1>:f   r76.0<1;0>:f      r52.0<1;0>:f      r60.0<1>:f       {Compacted,$15.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r50.0<1;0>:f      r54.0<1>:f      
        asr (16|M0)              r52.0<1>:d    r9.0<1;1,0>:d     24:w               {Compacted,F@2}
        shl (16|M0)              r50.0<1>:d    r9.0<1;1,0>:d     8:w               {Compacted,F@1}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r48.0<1;0>:f      r58.0<1>:f      
        asr (16|M0)              r50.0<1>:d    r50.0<1;1,0>:d    24:w               {Compacted,I@1}
        shl (16|M0)              r48.0<1>:d    r9.0<1;1,0>:d     16:w               {Compacted,F@1}
        mad (16|M0)              r58.0<1>:f    acc0.0<1;0>:f     r46.0<1;0>:f      r56.0<1>:f      
        mov (16|M0)              r46.0<1>:f    r52.0<1;1,0>:d                   {Compacted}
        asr (16|M0)              r48.0<1>:d    r48.0<1;1,0>:d    24:w               {Compacted,I@1}
        mov (16|M0)              r52.0<1>:f    r50.0<1;1,0>:d                   {Compacted}
        mov (16|M0)              r56.0<1>:f    r48.0<1;1,0>:d                   {Compacted,I@1}
        sync.nop                             null                             {Compacted,$0.dst}
        mad (16|M0)              acc2.0<1>:f   r74.0<1;0>:f      r44.0<1;0>:f      r46.0<1>:f       {Compacted,F@3}
        mad (16|M0)              acc0.0<1>:f   r72.0<1;0>:f      r36.0<1;0>:f      r46.0<1>:f       {Compacted,$1.dst}
        mad (16|M0)              r36.0<1>:f    r70.0<1;0>:f      r28.0<1;0>:f      r46.0<1>:f       {Compacted,$2.dst}
        mad (16|M0)              r28.0<1>:f    r58.0<1;0>:f      r20.0<1;0>:f      r46.0<1>:f       {Compacted,$3.dst}
        mad (16|M0)              r20.0<1>:f    acc2.0<1;0>:f     r42.0<1;0>:f      r52.0<1>:f       {F@6}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r34.0<1;0>:f      r52.0<1>:f      
        mad (16|M0)              acc2.0<1>:f   r36.0<1;0>:f      r26.0<1;0>:f      r52.0<1>:f       {Compacted,F@4}
        mad (16|M0)              r26.0<1>:f    r28.0<1;0>:f      r18.0<1;0>:f      r52.0<1>:f       {Compacted,F@4}
        sync.nop                             null                             {Compacted,$8.dst}
        mov (16|M0)              r29.0<1>:uw   r88.0<2;1,0>:uw                  {F@1}
        mov (16|M0)              r28.0<1>:uw   r88.1<2;1,0>:uw                 
        mad (16|M0)              r4.0<1>:f     acc0.0<1;0>:f     r32.0<1;0>:f      r56.0<1>:f      
        mad (16|M0)              r6.0<1>:f     acc2.0<1;0>:f     r24.0<1;0>:f      r56.0<1>:f      
        mov (16|M0)              r18.0<1>:f    r9.0<4;1,0>:b                   
(f1.0)  sel (16|M0)              r3.0<1>:hf    r29.0<1;1,0>:hf   r28.0<1;1,0>:hf  {A@1}
        mad (16|M0)              acc0.0<1>:f   r26.0<1;0>:f      r16.0<1;0>:f      r56.0<1>:f       {Compacted}
        mad (16|M0)              acc2.0<1>:f   r20.0<1;0>:f      r40.0<1;0>:f      r56.0<1>:f       {Compacted}
        mad (16|M0)              r16.0<1>:f    acc2.0<1;0>:f     r38.0<1;0>:f      r18.0<1>:f       {F@4}
        mad (16|M0)              r20.0<1>:f    r6.0<1;0>:f       r22.0<1;0>:f      r18.0<1>:f       {Compacted}
        mad (16|M0)              acc2.0<1>:f   r4.0<1;0>:f       r30.0<1;0>:f      r18.0<1>:f       {Compacted}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r14.0<1;0>:f      r18.0<1>:f      
        mov (8|M0)               r4.0<1>:f     r3.0<1;1,0>:hf                   {F@7}
        mov (8|M8)               r5.0<1>:f     r3.8<1;1,0>:hf                  
        mad (16|M0)              r80.0<1>:f    r80.0<1;0>:f      r16.0<1;0>:f      r4.0<1>:f        {Compacted,F@1}
        mad (16|M0)              r82.0<1>:f    r82.0<1;0>:f      acc2.0<1;0>:f     r4.0<1>:f        {Compacted}
        mad (16|M0)              r84.0<1>:f    r84.0<1;0>:f      r20.0<1;0>:f      r4.0<1>:f        {Compacted}
        mad (16|M0)              r86.0<1>:f    r86.0<1;0>:f      acc0.0<1;0>:f     r4.0<1>:f        {Compacted}
(f0.1)  goto.b (16|M0)                       L4904                  L768                
// Reduction and store, token 0..3: sum[t] across the 16 lanes in the Vulkan subgroup-16 order ((a0+a1)+(a2+a3)) + ((a4+a5)+(a6+a7)) plus ((a8+a9)+(a10+a11)) + ((a12+a13)+(a14+a15));
// lane 0 stores y[(token + t) * n + row] when t < count.
L4904:
        join (16|M0)                         L6768                                
L4920:
(W)     cmp (16|M0)   (ne)f1.0   null<1>:d     r107.0<0;1,0>:d   r2.4<0;1,0>:d   
(W)     mov (4|M0)               r3.0<1>:f     r80.0<1;1,0>:f                   {F@4}
(W)     mov (4|M0)               r3.4<1>:f     r80.4<1;1,0>:f                  
(f1.0)  cmp (16|M0)   (eq)f1.0   null<1>:w     r99.0<1;1,0>:w    0:w              
(W)     mov (4|M0)               r4.0<1>:f     r81.0<1;1,0>:f                  
(W)     mov (4|M0)               r4.4<1>:ud    r81.4<1;1,0>:ud                  {F@4}
(~f1.0) goto (16|M0)                         L5376                  L5376                
L5032:
(W)     add (1|M0)               r2.1<1>:f     r3.0<0;1,0>:f     r3.1<0;1,0>:f    {F@3}
(W)     add (1|M0)               r2.0<1>:f     r3.2<0;1,0>:f     r3.3<0;1,0>:f   
(W)     mul (1|M0)               acc0.0<1>:d   r2.4<0;1,0>:d     r2.6<0;1,0>:uw  
(W)     add (1|M0)               r2.2<1>:f     r2.1<0;1,0>:f     r2.0<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.1<1>:f     r3.4<0;1,0>:f     r3.5<0;1,0>:f   
(W)     add (1|M0)               r2.0<1>:f     r3.6<0;1,0>:f     r3.7<0;1,0>:f   
(W)     add (1|M0)               r2.0<1>:f     r2.1<0;1,0>:f     r2.0<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r2.1<1>:f     r4.0<0;1,0>:f     r4.1<0;1,0>:f   
(W)     add (1|M0)               r2.5<1>:f     r2.2<0;1,0>:f     r2.0<0;1,0>:f    {F@2}
(W)     add (1|M0)               r2.0<1>:f     r4.2<0;1,0>:f     r4.3<0;1,0>:f   
(W)     add (1|M0)               r2.2<1>:f     r2.1<0;1,0>:f     r2.0<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.1<1>:f     r4.4<0;1,0>:f     r4.5<0;1,0>:f    {I@3}
(W)     add (1|M0)               r2.0<1>:f     r4.6<0;1,0>:f     r4.7<0;1,0>:f   
(W)     add (1|M0)               r2.0<1>:f     r2.1<0;1,0>:f     r2.0<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r2.0<1>:f     r2.2<0;1,0>:f     r2.0<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r4.0<1>:f     r2.5<0;1,0>:f     r2.0<0;1,0>:f    {Compacted,F@1}
(W)     mach (1|M0)              r2.0<1>:d     r2.4<0;1,0>:d     r2.3<0;1,0>:d    {F@1}
(W)     add (1|M0)               r2.0<1>:d     r2.0<0;1,0>:d     r100.3<0;1,0>:d  {Compacted,I@1}
(W)     shl (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     shr (1|M0)               r2.2<1>:ud    r2.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r100.0<1>:ud  r2.1<0;1,0>:ud    r1.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r2.1<2>:ud    r2.0<0;0>:ud      r2.2<0;0>:ud      r1.7<0>:ud       {I@1}
(W)     mov (1|M0)               r2.0<2>:d     r100.0<0;1,0>:d                 
(W)     send.ugm (1|M0)          null     r2      r4:1    0x0            0x02008584           {A@1,$4} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L5376:
        join (16|M0)                         L6768                                
L5392:
(W)     cmp (16|M0)   (gt)f0.1   null<1>:d     r100.4<0;1,0>:ud  0x1:uw             
(W)     mov (4|M0)               r3.0<1>:f     r82.0<1;1,0>:f                  
(W)     mov (4|M0)               r3.4<1>:f     r82.4<1;1,0>:f                  
(f0.1)  cmp (16|M0)   (eq)f0.1   null<1>:w     r99.0<1;1,0>:w    0:w              
(W)     mov (4|M0)               r4.0<1>:f     r83.0<1;1,0>:f                   {$4.src}
(W)     mov (4|M0)               r4.4<1>:ud    r83.4<1;1,0>:ud                 
(~f0.1) goto (16|M0)                         L5840                  L5840                
L5504:
(W)     add (1|M0)               r2.1<1>:f     r3.0<0;1,0>:f     r3.1<0;1,0>:f    {F@3}
(W)     add (1|M0)               r2.0<1>:f     r3.2<0;1,0>:f     r3.3<0;1,0>:f   
(W)     add (1|M0)               r2.2<1>:f     r2.1<0;1,0>:f     r2.0<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.1<1>:f     r3.4<0;1,0>:f     r3.5<0;1,0>:f   
(W)     add (1|M0)               r2.0<1>:f     r3.6<0;1,0>:f     r3.7<0;1,0>:f   
(W)     add (1|M0)               r2.0<1>:f     r2.1<0;1,0>:f     r2.0<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r2.1<1>:f     r4.0<0;1,0>:f     r4.1<0;1,0>:f   
(W)     add (1|M0)               r2.5<1>:f     r2.2<0;1,0>:f     r2.0<0;1,0>:f    {F@2}
(W)     add (1|M0)               r2.0<1>:f     r4.2<0;1,0>:f     r4.3<0;1,0>:f   
(W)     add (1|M0)               r2.2<1>:f     r2.1<0;1,0>:f     r2.0<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.1<1>:f     r4.4<0;1,0>:f     r4.5<0;1,0>:f    {I@2}
(W)     add (1|M0)               r2.0<1>:f     r4.6<0;1,0>:f     r4.7<0;1,0>:f   
(W)     add (1|M0)               r2.0<1>:f     r2.1<0;1,0>:f     r2.0<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r2.0<1>:f     r2.2<0;1,0>:f     r2.0<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r4.0<1>:f     r2.5<0;1,0>:f     r2.0<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r2.0<1>:d     r2.4<0;1,0>:d     1:w               {Compacted,F@1}
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r2.6<0;1,0>:uw   {Compacted,I@1}
(W)     mach (1|M0)              r2.0<1>:d     r2.0<0;1,0>:d     r2.3<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r2.0<1>:d     r2.0<0;1,0>:d     r100.3<0;1,0>:d  {Compacted,I@1}
(W)     shl (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     shr (1|M0)               r2.2<1>:ud    r2.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r100.0<1>:ud  r2.1<0;1,0>:ud    r1.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r2.1<2>:ud    r2.0<0;0>:ud      r2.2<0;0>:ud      r1.7<0>:ud       {I@1}
(W)     mov (1|M0)               r2.0<2>:d     r100.0<0;1,0>:d                 
(W)     send.ugm (1|M0)          null     r2      r4:1    0x0            0x02008584           {A@1,$5} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L5840:
        join (16|M0)                         L6768                                
L5856:
(W)     cmp (16|M0)   (gt)f0.0   null<1>:d     r100.4<0;1,0>:ud  0x2:uw             
(W)     mov (4|M0)               r3.0<1>:f     r84.0<1;1,0>:f                  
(W)     mov (4|M0)               r3.4<1>:f     r84.4<1;1,0>:f                  
(f0.0)  cmp (16|M0)   (eq)f0.0   null<1>:w     r99.0<1;1,0>:w    0:w              
(W)     mov (4|M0)               r4.0<1>:f     r85.0<1;1,0>:f                   {$5.src}
(W)     mov (4|M0)               r4.4<1>:ud    r85.4<1;1,0>:ud                 
(~f0.0) goto (16|M0)                         L6304                  L6304                
L5968:
(W)     add (1|M0)               r2.1<1>:f     r3.0<0;1,0>:f     r3.1<0;1,0>:f    {F@3}
(W)     add (1|M0)               r2.0<1>:f     r3.2<0;1,0>:f     r3.3<0;1,0>:f   
(W)     add (1|M0)               r2.2<1>:f     r2.1<0;1,0>:f     r2.0<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.1<1>:f     r3.4<0;1,0>:f     r3.5<0;1,0>:f   
(W)     add (1|M0)               r2.0<1>:f     r3.6<0;1,0>:f     r3.7<0;1,0>:f   
(W)     add (1|M0)               r2.0<1>:f     r2.1<0;1,0>:f     r2.0<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r2.1<1>:f     r4.0<0;1,0>:f     r4.1<0;1,0>:f   
(W)     add (1|M0)               r2.5<1>:f     r2.2<0;1,0>:f     r2.0<0;1,0>:f    {F@2}
(W)     add (1|M0)               r2.0<1>:f     r4.2<0;1,0>:f     r4.3<0;1,0>:f   
(W)     add (1|M0)               r2.2<1>:f     r2.1<0;1,0>:f     r2.0<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.1<1>:f     r4.4<0;1,0>:f     r4.5<0;1,0>:f    {I@2}
(W)     add (1|M0)               r2.0<1>:f     r4.6<0;1,0>:f     r4.7<0;1,0>:f   
(W)     add (1|M0)               r2.0<1>:f     r2.1<0;1,0>:f     r2.0<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r2.0<1>:f     r2.2<0;1,0>:f     r2.0<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r4.0<1>:f     r2.5<0;1,0>:f     r2.0<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r2.0<1>:d     r2.4<0;1,0>:d     2:w               {Compacted,F@1}
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r2.6<0;1,0>:uw   {Compacted,I@1}
(W)     mach (1|M0)              r2.0<1>:d     r2.0<0;1,0>:d     r2.3<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r2.0<1>:d     r2.0<0;1,0>:d     r100.3<0;1,0>:d  {Compacted,I@1}
(W)     shl (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     shr (1|M0)               r2.2<1>:ud    r2.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r100.0<1>:ud  r2.1<0;1,0>:ud    r1.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r2.1<2>:ud    r2.0<0;0>:ud      r2.2<0;0>:ud      r1.7<0>:ud       {I@1}
(W)     mov (1|M0)               r2.0<2>:d     r100.0<0;1,0>:d                 
(W)     send.ugm (1|M0)          null     r2      r4:1    0x0            0x02008584           {A@1,$6} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L6304:
        join (16|M0)                         L6768                                
L6320:
(W)     cmp (16|M0)   (gt)f1.1   null<1>:d     r100.4<0;1,0>:ud  0x3:uw             
(W)     mov (4|M0)               r3.0<1>:f     r86.0<1;1,0>:f                  
(W)     mov (4|M0)               r3.4<1>:f     r86.4<1;1,0>:f                  
(f1.1)  cmp (16|M0)   (eq)f1.1   null<1>:w     r99.0<1;1,0>:w    0:w              
(W)     mov (4|M0)               r4.0<1>:f     r87.0<1;1,0>:f                   {$6.src}
(W)     mov (4|M0)               r4.4<1>:ud    r87.4<1;1,0>:ud                 
(~f1.1) goto (16|M0)                         L6768                  L6768                
L6432:
(W)     add (1|M0)               r2.1<1>:f     r3.0<0;1,0>:f     r3.1<0;1,0>:f    {F@3}
(W)     add (1|M0)               r2.0<1>:f     r3.2<0;1,0>:f     r3.3<0;1,0>:f   
(W)     add (1|M0)               r2.2<1>:f     r2.1<0;1,0>:f     r2.0<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.1<1>:f     r3.4<0;1,0>:f     r3.5<0;1,0>:f   
(W)     add (1|M0)               r2.0<1>:f     r3.6<0;1,0>:f     r3.7<0;1,0>:f   
(W)     add (1|M0)               r2.0<1>:f     r2.1<0;1,0>:f     r2.0<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r2.1<1>:f     r4.0<0;1,0>:f     r4.1<0;1,0>:f   
(W)     add (1|M0)               r2.5<1>:f     r2.2<0;1,0>:f     r2.0<0;1,0>:f    {F@2}
(W)     add (1|M0)               r2.0<1>:f     r4.2<0;1,0>:f     r4.3<0;1,0>:f   
(W)     add (1|M0)               r2.2<1>:f     r2.1<0;1,0>:f     r2.0<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.1<1>:f     r4.4<0;1,0>:f     r4.5<0;1,0>:f    {I@2}
(W)     add (1|M0)               r2.0<1>:f     r4.6<0;1,0>:f     r4.7<0;1,0>:f   
(W)     add (1|M0)               r2.0<1>:f     r2.1<0;1,0>:f     r2.0<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r2.0<1>:f     r2.2<0;1,0>:f     r2.0<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r4.0<1>:f     r2.5<0;1,0>:f     r2.0<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r2.0<1>:d     r2.4<0;1,0>:d     3:w               {Compacted,F@1}
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r2.6<0;1,0>:uw   {Compacted,I@1}
(W)     mach (1|M0)              r100.0<1>:d   r2.0<0;1,0>:d     r2.3<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r2.0<1>:d     r100.0<0;1,0>:d   r100.3<0;1,0>:d  {Compacted,I@1}
(W)     shl (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     shr (1|M0)               r2.2<1>:ud    r2.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r3.0<1>:ud    r2.1<0;1,0>:ud    r1.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r2.1<2>:ud    r2.0<0;0>:ud      r2.2<0;0>:ud      r1.7<0>:ud       {I@1}
(W)     mov (1|M0)               r2.0<2>:d     r3.0<0;1,0>:d                   
(W)     send.ugm (1|M0)          null     r2      r4:1    0x0            0x02008584           {A@1,$7} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L6768:
        join (16|M0)                         L6784                                
L6784:
(W)     mov (8|M0)               r112.0<1>:f   r11.0<1;1,0>:f                   {Compacted}
// Exit: end of thread.
(W)     send.gtwy (1|M0)         null     r112    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L6808:
(W)     mov (16|M0)              null<1>:ud    0x16D8FA58:ud                             
(W)     mov (16|M0)              null<1>:ud    0xA5796D7F:ud                             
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
