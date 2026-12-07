// attn_merge(partials, qg, y, step, heads, width, segments): joins up to 32 key segments of one (query head,
// token) and gates them: y = sum_s(part_s * exp(peak_s - best)) / sum_s(total_s * exp(peak_s - best)) * sigmoid(gate).
// Grid (heads, tokens), SIMD16 on SIMD8 hardware, stateless 64-bit addressing. Baseline ../attn_merge.cl.
// All 32 segments' peak and total loads are issued together (past the last segment they repeat it and are
// skipped); the folds over the segments keep their order. An empty segment (peak -inf) needs no sums: its
// values are not loaded and it adds 0 * 0 as before (attn_g8 does not write them).
// Registers: r4.0:1 partials, r4.2:3 qg, r4.4:5 y, r4.6:7 step, r5.0 heads, r5.1 width, r5.2 segments.
L0:
// Prologue block reads: local ids, then the arguments and work-group sizes.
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
(W)     mov (8|M0)               r84.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
// Load step[1], the token count; a group past it exits.
(W)     addc (1|M0)              r2.0<1>:ud    r4.6<0;1,0>:ud    0x4:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$1.dst}
(W)     mov (1|M0)               r6.0<2>:f     r2.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r3.0<0;1,0>:ud    r4.7<0;1,0>:ud   {I@1}
(W)     send.ugm (1|M0)          r7       r6      null:0  0x0            0x02108580           {A@1,$3} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     cmp (16|M0)   (lt)f0.1   null<1>:d     r84.6<0;1,0>:ud   r7.0<0;1,0>:ud   {$3.dst}
(~f0.1) goto (16|M0)                         L22704                  L22704                
// Per-segment offsets: query * segments * (width + 2) + min(s, segments - 1) * (width + 2) (+ width for the
// peak and total); work-items whose first channel lies past width skip the channel loop.
L400:
(W)     mul (1|M0)               acc0.0<1>:d   r84.6<0;1,0>:d    r5.0<0;1,0>:uw   {Compacted,$2.dst}
(W)     mach (1|M0)              r2.0<1>:d     r84.6<0;1,0>:d    r5.0<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r3.0<1>:d     r5.1<0;1,0>:d     2:w               {Compacted}
(W)     add (1|M0)               r4.7<1>:d     r2.0<0;1,0>:d     r84.1<0;1,0>:d   {I@2}
(W)     add (1|M0)               r3.1<1>:d     r5.2<0;1,0>:d     -1:w              
(W)     mul (1|M0)               acc0.0<1>:d   r4.7<0;1,0>:d     r5.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r6.0<1>:d     r4.7<0;1,0>:d     r5.2<0;1,0>:d   
(W)     cmp (1|M0)    (ne)f1.0   r6.1<1>:d     r3.1<0;1,0>:d     0:w               {I@3}
(W)     mul (1|M0)               acc0.0<1>:d   r6.0<0;1,0>:d     r3.0<0;1,0>:uw   {Compacted,I@2}
(W)     mach (1|M0)              r120.0<1>:d   r6.0<0;1,0>:d     r3.0<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               r4.6<1>:d     r4.0<0;1,0>:d                   
(W)     add (1|M0)               r3.2<1>:d     r120.0<0;1,0>:d   r5.1<0;1,0>:d    {I@2}
(W)     add3 (1|M0)              r7.0<1>:d     r6.0<0;0>:d       -r6.1<0;0>:d      0:w              
(W)     shl (1|M0)               r3.3<1>:d     r3.2<0;1,0>:d     2:w               {I@2}
(W)     mov (1|M0)               r4.0<1>:d     r4.1<0;1,0>:d                   
(W)     addc (1|M0)              r64.0<1>:ud   r3.3<0;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     shr (1|M0)               r5.3<1>:ud    r3.2<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r7.0<0;1,0>:d     r3.0<0;1,0>:uw   {Compacted}
(W)     mach (1|M0)              r119.0<1>:d   r7.0<0;1,0>:d     r3.0<0;1,0>:d    {Compacted}
(W)     sel (1|M0)    (lt)f0.0   r3.2<1>:ud    r3.1<0;1,0>:ud    0x2:uw             
(W)     add (1|M0)               r8.0<1>:d     r119.0<0;1,0>:d   r5.1<0;1,0>:d    {Compacted,I@2}
(W)     add3 (1|M0)              r46.1<1>:ud   r2.0<0;0>:ud      r5.3<0;0>:ud      r4.0<0>:ud      
(W)     shl (1|M0)               r8.1<1>:d     r8.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     add (1|M0)               r2.0<1>:d     r6.0<0;1,0>:d     r3.2<0;1,0>:d    {Compacted}
(W)     addc (1|M0)              r63.0<1>:ud   r8.1<0;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     shr (1|M0)               r9.0<1>:ud    r8.0<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r3.0<0;1,0>:uw   {Compacted,I@4}
(W)     mach (1|M0)              r118.0<1>:d   r2.0<0;1,0>:d     r3.0<0;1,0>:d    {Compacted}
(W)     sel (1|M0)    (lt)f0.0   r8.0<1>:ud    r3.1<0;1,0>:ud    0x3:uw             
(W)     add (1|M0)               r5.3<1>:d     r118.0<0;1,0>:d   r5.1<0;1,0>:d    {I@2}
(W)     add3 (1|M0)              r45.7<1>:ud   r10.0<0;0>:ud     r9.0<0;0>:ud      r4.0<0>:ud      
(W)     shl (1|M0)               r5.4<1>:d     r5.3<0;1,0>:d     2:w               {I@2}
(W)     add (1|M0)               r9.0<1>:d     r6.0<0;1,0>:d     r8.0<0;1,0>:d    {Compacted}
(W)     addc (1|M0)              r62.0<1>:ud   r5.4<0;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     shr (1|M0)               r6.1<1>:ud    r5.3<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r9.0<0;1,0>:d     r3.0<0;1,0>:uw   {Compacted,I@4}
(W)     mach (1|M0)              r117.0<1>:d   r9.0<0;1,0>:d     r3.0<0;1,0>:d    {Compacted}
(W)     sel (1|M0)    (lt)f0.0   r5.3<1>:ud    r3.1<0;1,0>:ud    0x4:uw             
(W)     add (1|M0)               r3.2<1>:d     r117.0<0;1,0>:d   r5.1<0;1,0>:d    {I@2}
(W)     add3 (1|M0)              r45.6<1>:ud   r7.0<0;0>:ud      r6.1<0;0>:ud      r4.0<0>:ud      
(W)     shl (1|M0)               r2.0<1>:d     r3.2<0;1,0>:d     2:w               {Compacted,I@2}
(W)     add (1|M0)               r6.1<1>:d     r6.0<0;1,0>:d     r5.3<0;1,0>:d   
(W)     addc (1|M0)              r61.0<1>:ud   r2.0<0;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     shr (1|M0)               r2.1<1>:ud    r3.2<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r6.1<0;1,0>:d     r3.0<0;1,0>:uw   {Compacted,I@4}
(W)     mach (1|M0)              r116.0<1>:d   r6.1<0;1,0>:d     r3.0<0;1,0>:d    {Compacted}
(W)     sel (1|M0)    (lt)f0.0   r3.2<1>:ud    r3.1<0;1,0>:ud    0x5:uw             
(W)     add (1|M0)               r7.0<1>:d     r116.0<0;1,0>:d   r5.1<0;1,0>:d    {Compacted,I@2}
(W)     add (1|M0)               r2.0<1>:d     r6.0<0;1,0>:d     r3.2<0;1,0>:d    {Compacted,I@2}
(W)     shl (1|M0)               r7.1<1>:d     r7.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r8.0<1>:ud    r7.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r60.0<1>:ud   r7.1<0;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     sel (1|M0)    (lt)f0.0   r7.0<1>:ud    r3.1<0;1,0>:ud    0x6:uw             
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r3.0<0;1,0>:uw   {Compacted}
(W)     mach (1|M0)              r115.0<1>:d   r2.0<0;1,0>:d     r3.0<0;1,0>:d    {Compacted}
(W)     add3 (1|M0)              r45.4<1>:ud   r9.0<0;0>:ud      r8.0<0;0>:ud      r4.0<0>:ud       {I@3}
(W)     add (1|M0)               r5.3<1>:d     r115.0<0;1,0>:d   r5.1<0;1,0>:d    {I@2}
(W)     add (1|M0)               r8.0<1>:d     r6.0<0;1,0>:d     r7.0<0;1,0>:d    {Compacted}
(W)     shl (1|M0)               r5.4<1>:d     r5.3<0;1,0>:d     2:w               {I@2}
(W)     add3 (1|M0)              r45.5<1>:ud   r10.0<0;0>:ud     r2.1<0;0>:ud      r4.0<0>:ud      
(W)     addc (1|M0)              r59.0<1>:ud   r5.4<0;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     shr (1|M0)               r6.1<1>:ud    r5.3<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r8.0<0;1,0>:d     r3.0<0;1,0>:uw   {Compacted}
(W)     mach (1|M0)              r114.0<1>:d   r8.0<0;1,0>:d     r3.0<0;1,0>:d    {Compacted}
(W)     sel (1|M0)    (lt)f0.0   r5.3<1>:ud    r3.1<0;1,0>:ud    0x7:uw             
(W)     add (1|M0)               r3.2<1>:d     r114.0<0;1,0>:d   r5.1<0;1,0>:d    {I@2}
(W)     add3 (1|M0)              r45.3<1>:ud   r10.0<0;0>:ud     r6.1<0;0>:ud      r4.0<0>:ud      
(W)     shl (1|M0)               r2.0<1>:d     r3.2<0;1,0>:d     2:w               {Compacted,I@2}
(W)     add (1|M0)               r6.1<1>:d     r6.0<0;1,0>:d     r5.3<0;1,0>:d   
(W)     addc (1|M0)              r58.0<1>:ud   r2.0<0;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     shr (1|M0)               r2.1<1>:ud    r3.2<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r6.1<0;1,0>:d     r3.0<0;1,0>:uw   {Compacted,I@4}
(W)     mach (1|M0)              r113.0<1>:d   r6.1<0;1,0>:d     r3.0<0;1,0>:d    {Compacted}
(W)     sel (1|M0)    (lt)f0.0   r3.2<1>:ud    r3.1<0;1,0>:ud    0x8:uw             
(W)     add (1|M0)               r7.0<1>:d     r113.0<0;1,0>:d   r5.1<0;1,0>:d    {Compacted,I@2}
(W)     add (1|M0)               r2.0<1>:d     r6.0<0;1,0>:d     r3.2<0;1,0>:d    {Compacted,I@2}
(W)     shl (1|M0)               r7.1<1>:d     r7.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r8.0<1>:ud    r7.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r57.0<1>:ud   r7.1<0;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     sel (1|M0)    (lt)f0.0   r7.0<1>:ud    r3.1<0;1,0>:ud    0x9:uw             
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r3.0<0;1,0>:uw   {Compacted}
(W)     mach (1|M0)              r112.0<1>:d   r2.0<0;1,0>:d     r3.0<0;1,0>:d    {Compacted}
(W)     add3 (1|M0)              r45.1<1>:ud   r10.0<0;0>:ud     r8.0<0;0>:ud      r4.0<0>:ud       {I@3}
(W)     add (1|M0)               r5.3<1>:d     r112.0<0;1,0>:d   r5.1<0;1,0>:d    {I@2}
(W)     add (1|M0)               r8.0<1>:d     r6.0<0;1,0>:d     r7.0<0;1,0>:d    {Compacted}
(W)     shl (1|M0)               r5.4<1>:d     r5.3<0;1,0>:d     2:w               {I@2}
(W)     add3 (1|M0)              r45.2<1>:ud   r9.0<0;0>:ud      r2.1<0;0>:ud      r4.0<0>:ud      
(W)     addc (1|M0)              r56.0<1>:ud   r5.4<0;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     shr (1|M0)               r6.1<1>:ud    r5.3<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r8.0<0;1,0>:d     r3.0<0;1,0>:uw   {Compacted}
(W)     mach (1|M0)              r111.0<1>:d   r8.0<0;1,0>:d     r3.0<0;1,0>:d    {Compacted}
(W)     sel (1|M0)    (lt)f0.0   r5.3<1>:ud    r3.1<0;1,0>:ud    0xA:uw             
(W)     add (1|M0)               r3.2<1>:d     r111.0<0;1,0>:d   r5.1<0;1,0>:d    {I@2}
(W)     add3 (1|M0)              r44.7<1>:ud   r9.0<0;0>:ud      r6.1<0;0>:ud      r4.0<0>:ud      
(W)     shl (1|M0)               r2.0<1>:d     r3.2<0;1,0>:d     2:w               {Compacted,I@2}
(W)     add (1|M0)               r6.1<1>:d     r6.0<0;1,0>:d     r5.3<0;1,0>:d   
(W)     addc (1|M0)              r55.0<1>:ud   r2.0<0;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     shr (1|M0)               r2.1<1>:ud    r3.2<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r6.1<0;1,0>:d     r3.0<0;1,0>:uw   {Compacted,I@4}
(W)     mach (1|M0)              r110.0<1>:d   r6.1<0;1,0>:d     r3.0<0;1,0>:d    {Compacted}
(W)     sel (1|M0)    (lt)f0.0   r3.2<1>:ud    r3.1<0;1,0>:ud    0xB:uw             
(W)     add (1|M0)               r7.0<1>:d     r110.0<0;1,0>:d   r5.1<0;1,0>:d    {Compacted,I@2}
(W)     add (1|M0)               r2.0<1>:d     r6.0<0;1,0>:d     r3.2<0;1,0>:d    {Compacted,I@2}
(W)     shl (1|M0)               r7.1<1>:d     r7.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r8.0<1>:ud    r7.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r54.0<1>:ud   r7.1<0;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     sel (1|M0)    (lt)f0.0   r7.0<1>:ud    r3.1<0;1,0>:ud    0xC:uw             
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r3.0<0;1,0>:uw   {Compacted}
(W)     mach (1|M0)              r109.0<1>:d   r2.0<0;1,0>:d     r3.0<0;1,0>:d    {Compacted}
(W)     add3 (1|M0)              r44.5<1>:ud   r9.0<0;0>:ud      r8.0<0;0>:ud      r4.0<0>:ud       {I@3}
(W)     add (1|M0)               r5.3<1>:d     r109.0<0;1,0>:d   r5.1<0;1,0>:d    {I@2}
(W)     add (1|M0)               r8.0<1>:d     r6.0<0;1,0>:d     r7.0<0;1,0>:d    {Compacted}
(W)     shl (1|M0)               r5.4<1>:d     r5.3<0;1,0>:d     2:w               {I@2}
(W)     add3 (1|M0)              r44.6<1>:ud   r10.0<0;0>:ud     r2.1<0;0>:ud      r4.0<0>:ud      
(W)     addc (1|M0)              r53.0<1>:ud   r5.4<0;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     shr (1|M0)               r6.1<1>:ud    r5.3<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r8.0<0;1,0>:d     r3.0<0;1,0>:uw   {Compacted}
(W)     mach (1|M0)              r108.0<1>:d   r8.0<0;1,0>:d     r3.0<0;1,0>:d    {Compacted}
(W)     sel (1|M0)    (lt)f0.0   r5.3<1>:ud    r3.1<0;1,0>:ud    0xD:uw             
(W)     add (1|M0)               r3.2<1>:d     r108.0<0;1,0>:d   r5.1<0;1,0>:d    {I@2}
(W)     add3 (1|M0)              r44.4<1>:ud   r10.0<0;0>:ud     r6.1<0;0>:ud      r4.0<0>:ud      
(W)     shl (1|M0)               r2.0<1>:d     r3.2<0;1,0>:d     2:w               {Compacted,I@2}
(W)     add (1|M0)               r6.1<1>:d     r6.0<0;1,0>:d     r5.3<0;1,0>:d   
(W)     addc (1|M0)              r52.0<1>:ud   r2.0<0;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     shr (1|M0)               r2.1<1>:ud    r3.2<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r6.1<0;1,0>:d     r3.0<0;1,0>:uw   {Compacted,I@4}
(W)     mach (1|M0)              r107.0<1>:d   r6.1<0;1,0>:d     r3.0<0;1,0>:d    {Compacted}
(W)     sel (1|M0)    (lt)f0.0   r3.2<1>:ud    r3.1<0;1,0>:ud    0xE:uw             
(W)     add (1|M0)               r7.0<1>:d     r107.0<0;1,0>:d   r5.1<0;1,0>:d    {Compacted,I@2}
(W)     add (1|M0)               r2.0<1>:d     r6.0<0;1,0>:d     r3.2<0;1,0>:d    {Compacted,I@2}
(W)     shl (1|M0)               r7.1<1>:d     r7.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r8.0<1>:ud    r7.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r51.0<1>:ud   r7.1<0;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     sel (1|M0)    (lt)f0.0   r7.0<1>:ud    r3.1<0;1,0>:ud    0xF:uw             
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r3.0<0;1,0>:uw   {Compacted}
(W)     mach (1|M0)              r106.0<1>:d   r2.0<0;1,0>:d     r3.0<0;1,0>:d    {Compacted}
(W)     add3 (1|M0)              r44.2<1>:ud   r10.0<0;0>:ud     r8.0<0;0>:ud      r4.0<0>:ud       {I@3}
(W)     add (1|M0)               r5.3<1>:d     r106.0<0;1,0>:d   r5.1<0;1,0>:d    {I@2}
(W)     add (1|M0)               r8.0<1>:d     r6.0<0;1,0>:d     r7.0<0;1,0>:d    {Compacted}
(W)     shl (1|M0)               r5.4<1>:d     r5.3<0;1,0>:d     2:w               {I@2}
(W)     add3 (1|M0)              r44.3<1>:ud   r9.0<0;0>:ud      r2.1<0;0>:ud      r4.0<0>:ud      
(W)     addc (1|M0)              r74.0<1>:ud   r5.4<0;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     shr (1|M0)               r6.1<1>:ud    r5.3<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r8.0<0;1,0>:d     r3.0<0;1,0>:uw   {Compacted}
(W)     mach (1|M0)              r105.0<1>:d   r8.0<0;1,0>:d     r3.0<0;1,0>:d    {Compacted}
(W)     sel (1|M0)    (lt)f0.0   r5.3<1>:ud    r3.1<0;1,0>:ud    0x10:uw             
(W)     add (1|M0)               r3.2<1>:d     r105.0<0;1,0>:d   r5.1<0;1,0>:d    {I@2}
(W)     add3 (1|M0)              r47.3<1>:ud   r9.0<0;0>:ud      r6.1<0;0>:ud      r4.0<0>:ud      
(W)     shl (1|M0)               r2.0<1>:d     r3.2<0;1,0>:d     2:w               {Compacted,I@2}
(W)     add (1|M0)               r6.1<1>:d     r6.0<0;1,0>:d     r5.3<0;1,0>:d   
(W)     addc (1|M0)              r73.0<1>:ud   r2.0<0;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     shr (1|M0)               r2.1<1>:ud    r3.2<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r6.1<0;1,0>:d     r3.0<0;1,0>:uw   {Compacted,I@4}
(W)     mach (1|M0)              r104.0<1>:d   r6.1<0;1,0>:d     r3.0<0;1,0>:d    {Compacted}
(W)     sel (1|M0)    (lt)f0.0   r3.2<1>:ud    r3.1<0;1,0>:ud    0x11:uw             
(W)     add (1|M0)               r7.0<1>:d     r104.0<0;1,0>:d   r5.1<0;1,0>:d    {Compacted,I@2}
(W)     add (1|M0)               r2.0<1>:d     r6.0<0;1,0>:d     r3.2<0;1,0>:d    {Compacted,I@2}
(W)     shl (1|M0)               r7.1<1>:d     r7.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r8.0<1>:ud    r7.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r72.0<1>:ud   r7.1<0;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     sel (1|M0)    (lt)f0.0   r7.0<1>:ud    r3.1<0;1,0>:ud    0x12:uw             
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r3.0<0;1,0>:uw   {Compacted}
(W)     mach (1|M0)              r103.0<1>:d   r2.0<0;1,0>:d     r3.0<0;1,0>:d    {Compacted}
(W)     add3 (1|M0)              r47.1<1>:ud   r9.0<0;0>:ud      r8.0<0;0>:ud      r4.0<0>:ud       {I@3}
(W)     add (1|M0)               r5.3<1>:d     r103.0<0;1,0>:d   r5.1<0;1,0>:d    {I@2}
(W)     add (1|M0)               r8.0<1>:d     r6.0<0;1,0>:d     r7.0<0;1,0>:d    {Compacted}
(W)     shl (1|M0)               r5.4<1>:d     r5.3<0;1,0>:d     2:w               {I@2}
(W)     add3 (1|M0)              r47.2<1>:ud   r10.0<0;0>:ud     r2.1<0;0>:ud      r4.0<0>:ud      
(W)     addc (1|M0)              r71.0<1>:ud   r5.4<0;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     shr (1|M0)               r6.1<1>:ud    r5.3<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r8.0<0;1,0>:d     r3.0<0;1,0>:uw   {Compacted}
(W)     mach (1|M0)              r102.0<1>:d   r8.0<0;1,0>:d     r3.0<0;1,0>:d    {Compacted}
(W)     sel (1|M0)    (lt)f0.0   r5.3<1>:ud    r3.1<0;1,0>:ud    0x13:uw             
(W)     add (1|M0)               r3.2<1>:d     r102.0<0;1,0>:d   r5.1<0;1,0>:d    {I@2}
(W)     add3 (1|M0)              r46.7<1>:ud   r10.0<0;0>:ud     r6.1<0;0>:ud      r4.0<0>:ud      
(W)     shl (1|M0)               r2.0<1>:d     r3.2<0;1,0>:d     2:w               {Compacted,I@2}
(W)     add (1|M0)               r6.1<1>:d     r6.0<0;1,0>:d     r5.3<0;1,0>:d   
(W)     addc (1|M0)              r70.0<1>:ud   r2.0<0;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     shr (1|M0)               r2.1<1>:ud    r3.2<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r6.1<0;1,0>:d     r3.0<0;1,0>:uw   {Compacted,I@4}
(W)     mach (1|M0)              r101.0<1>:d   r6.1<0;1,0>:d     r3.0<0;1,0>:d    {Compacted}
(W)     sel (1|M0)    (lt)f0.0   r3.2<1>:ud    r3.1<0;1,0>:ud    0x14:uw             
(W)     add (1|M0)               r7.0<1>:d     r101.0<0;1,0>:d   r5.1<0;1,0>:d    {Compacted,I@2}
(W)     add (1|M0)               r2.0<1>:d     r6.0<0;1,0>:d     r3.2<0;1,0>:d    {Compacted,I@2}
(W)     shl (1|M0)               r7.1<1>:d     r7.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r8.0<1>:ud    r7.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r69.0<1>:ud   r7.1<0;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     sel (1|M0)    (lt)f0.0   r7.0<1>:ud    r3.1<0;1,0>:ud    0x15:uw             
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r3.0<0;1,0>:uw   {Compacted}
(W)     mach (1|M0)              r100.0<1>:d   r2.0<0;1,0>:d     r3.0<0;1,0>:d    {Compacted}
(W)     add3 (1|M0)              r46.5<1>:ud   r10.0<0;0>:ud     r8.0<0;0>:ud      r4.0<0>:ud       {I@3}
(W)     add (1|M0)               r5.3<1>:d     r100.0<0;1,0>:d   r5.1<0;1,0>:d    {I@2}
(W)     add (1|M0)               r8.0<1>:d     r6.0<0;1,0>:d     r7.0<0;1,0>:d    {Compacted}
(W)     shl (1|M0)               r5.4<1>:d     r5.3<0;1,0>:d     2:w               {I@2}
(W)     add3 (1|M0)              r46.6<1>:ud   r9.0<0;0>:ud      r2.1<0;0>:ud      r4.0<0>:ud      
(W)     addc (1|M0)              r68.0<1>:ud   r5.4<0;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     shr (1|M0)               r6.1<1>:ud    r5.3<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r8.0<0;1,0>:d     r3.0<0;1,0>:uw   {Compacted}
(W)     mach (1|M0)              r99.0<1>:d    r8.0<0;1,0>:d     r3.0<0;1,0>:d    {Compacted}
(W)     sel (1|M0)    (lt)f0.0   r5.3<1>:ud    r3.1<0;1,0>:ud    0x16:uw             
(W)     add (1|M0)               r3.2<1>:d     r99.0<0;1,0>:d    r5.1<0;1,0>:d    {I@2}
(W)     add3 (1|M0)              r46.4<1>:ud   r9.0<0;0>:ud      r6.1<0;0>:ud      r4.0<0>:ud      
(W)     shl (1|M0)               r2.0<1>:d     r3.2<0;1,0>:d     2:w               {Compacted,I@2}
(W)     add (1|M0)               r6.1<1>:d     r6.0<0;1,0>:d     r5.3<0;1,0>:d   
(W)     addc (1|M0)              r67.0<1>:ud   r2.0<0;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     shr (1|M0)               r2.1<1>:ud    r3.2<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r6.1<0;1,0>:d     r3.0<0;1,0>:uw   {Compacted,I@4}
(W)     mach (1|M0)              r98.0<1>:d    r6.1<0;1,0>:d     r3.0<0;1,0>:d    {Compacted}
(W)     sel (1|M0)    (lt)f0.0   r3.2<1>:ud    r3.1<0;1,0>:ud    0x17:uw             
(W)     add (1|M0)               r7.0<1>:d     r98.0<0;1,0>:d    r5.1<0;1,0>:d    {Compacted,I@2}
(W)     add (1|M0)               r2.0<1>:d     r6.0<0;1,0>:d     r3.2<0;1,0>:d    {Compacted,I@2}
(W)     shl (1|M0)               r7.1<1>:d     r7.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r8.0<1>:ud    r7.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r66.0<1>:ud   r7.1<0;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     sel (1|M0)    (lt)f0.0   r7.0<1>:ud    r3.1<0;1,0>:ud    0x18:uw             
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r3.0<0;1,0>:uw   {Compacted}
(W)     mach (1|M0)              r97.0<1>:d    r2.0<0;1,0>:d     r3.0<0;1,0>:d    {Compacted}
(W)     add3 (1|M0)              r46.2<1>:ud   r9.0<0;0>:ud      r8.0<0;0>:ud      r4.0<0>:ud       {I@3}
(W)     add (1|M0)               r5.3<1>:d     r97.0<0;1,0>:d    r5.1<0;1,0>:d    {I@2}
(W)     add (1|M0)               r8.0<1>:d     r6.0<0;1,0>:d     r7.0<0;1,0>:d    {Compacted}
(W)     shl (1|M0)               r5.4<1>:d     r5.3<0;1,0>:d     2:w               {I@2}
(W)     add3 (1|M0)              r46.3<1>:ud   r10.0<0;0>:ud     r2.1<0;0>:ud      r4.0<0>:ud      
(W)     addc (1|M0)              r65.0<1>:ud   r5.4<0;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     shr (1|M0)               r6.1<1>:ud    r5.3<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r8.0<0;1,0>:d     r3.0<0;1,0>:uw   {Compacted}
(W)     mach (1|M0)              r96.0<1>:d    r8.0<0;1,0>:d     r3.0<0;1,0>:d    {Compacted}
(W)     sel (1|M0)    (lt)f0.0   r5.3<1>:ud    r3.1<0;1,0>:ud    0x19:uw             
(W)     add (1|M0)               r3.2<1>:d     r96.0<0;1,0>:d    r5.1<0;1,0>:d    {I@2}
(W)     add3 (1|M0)              r44.1<1>:ud   r10.0<0;0>:ud     r6.1<0;0>:ud      r4.0<0>:ud      
(W)     shl (1|M0)               r2.0<1>:d     r3.2<0;1,0>:d     2:w               {Compacted,I@2}
(W)     add (1|M0)               r6.1<1>:d     r6.0<0;1,0>:d     r5.3<0;1,0>:d   
(W)     addc (1|M0)              r50.0<1>:ud   r2.0<0;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     shr (1|M0)               r2.1<1>:ud    r3.2<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r6.1<0;1,0>:d     r3.0<0;1,0>:uw   {Compacted,I@4}
(W)     mach (1|M0)              r95.0<1>:d    r6.1<0;1,0>:d     r3.0<0;1,0>:d    {Compacted}
(W)     sel (1|M0)    (lt)f0.0   r3.2<1>:ud    r3.1<0;1,0>:ud    0x1A:uw             
(W)     add (1|M0)               r7.0<1>:d     r95.0<0;1,0>:d    r5.1<0;1,0>:d    {Compacted,I@2}
(W)     add (1|M0)               r2.0<1>:d     r6.0<0;1,0>:d     r3.2<0;1,0>:d    {Compacted,I@2}
(W)     shl (1|M0)               r7.1<1>:d     r7.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r8.0<1>:ud    r7.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r49.0<1>:ud   r7.1<0;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     sel (1|M0)    (lt)f0.0   r7.0<1>:ud    r3.1<0;1,0>:ud    0x1B:uw             
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r3.0<0;1,0>:uw   {Compacted}
(W)     mach (1|M0)              r94.0<1>:d    r2.0<0;1,0>:d     r3.0<0;1,0>:d    {Compacted}
(W)     add3 (1|M0)              r41.6<1>:ud   r10.0<0;0>:ud     r8.0<0;0>:ud      r4.0<0>:ud       {I@3}
(W)     add (1|M0)               r5.3<1>:d     r94.0<0;1,0>:d    r5.1<0;1,0>:d    {I@2}
(W)     add (1|M0)               r8.0<1>:d     r6.0<0;1,0>:d     r7.0<0;1,0>:d    {Compacted}
(W)     shl (1|M0)               r5.4<1>:d     r5.3<0;1,0>:d     2:w               {I@2}
(W)     add3 (1|M0)              r41.7<1>:ud   r9.0<0;0>:ud      r2.1<0;0>:ud      r4.0<0>:ud      
(W)     addc (1|M0)              r48.0<1>:ud   r5.4<0;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     shr (1|M0)               r6.1<1>:ud    r5.3<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r8.0<0;1,0>:d     r3.0<0;1,0>:uw   {Compacted}
(W)     mach (1|M0)              r93.0<1>:d    r8.0<0;1,0>:d     r3.0<0;1,0>:d    {Compacted}
(W)     sel (1|M0)    (lt)f0.0   r5.3<1>:ud    r3.1<0;1,0>:ud    0x1C:uw             
(W)     add (1|M0)               r3.2<1>:d     r93.0<0;1,0>:d    r5.1<0;1,0>:d    {I@2}
(W)     add3 (1|M0)              r41.5<1>:ud   r9.0<0;0>:ud      r6.1<0;0>:ud      r4.0<0>:ud      
(W)     shl (1|M0)               r2.0<1>:d     r3.2<0;1,0>:d     2:w               {Compacted,I@2}
(W)     add (1|M0)               r6.1<1>:d     r6.0<0;1,0>:d     r5.3<0;1,0>:d   
(W)     addc (1|M0)              r47.0<1>:ud   r2.0<0;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     shr (1|M0)               r2.1<1>:ud    r3.2<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r6.1<0;1,0>:d     r3.0<0;1,0>:uw   {Compacted,I@4}
(W)     mach (1|M0)              r92.0<1>:d    r6.1<0;1,0>:d     r3.0<0;1,0>:d    {Compacted}
(W)     sel (1|M0)    (lt)f0.0   r3.2<1>:ud    r3.1<0;1,0>:ud    0x1D:uw             
(W)     add (1|M0)               r7.0<1>:d     r92.0<0;1,0>:d    r5.1<0;1,0>:d    {Compacted,I@2}
(W)     add (1|M0)               r2.0<1>:d     r6.0<0;1,0>:d     r3.2<0;1,0>:d    {Compacted,I@2}
(W)     shl (1|M0)               r7.1<1>:d     r7.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r8.0<1>:ud    r7.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r46.0<1>:ud   r7.1<0;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     sel (1|M0)    (lt)f0.0   r7.0<1>:ud    r3.1<0;1,0>:ud    0x1E:uw             
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r3.0<0;1,0>:uw   {Compacted}
(W)     mach (1|M0)              r91.0<1>:d    r2.0<0;1,0>:d     r3.0<0;1,0>:d    {Compacted}
(W)     add3 (1|M0)              r41.3<1>:ud   r9.0<0;0>:ud      r8.0<0;0>:ud      r4.0<0>:ud       {I@3}
(W)     add (1|M0)               r5.3<1>:d     r91.0<0;1,0>:d    r5.1<0;1,0>:d    {I@2}
(W)     add (1|M0)               r8.0<1>:d     r6.0<0;1,0>:d     r7.0<0;1,0>:d    {Compacted}
(W)     shl (1|M0)               r5.4<1>:d     r5.3<0;1,0>:d     2:w               {I@2}
(W)     add3 (1|M0)              r41.4<1>:ud   r10.0<0;0>:ud     r2.1<0;0>:ud      r4.0<0>:ud      
(W)     addc (1|M0)              r45.0<1>:ud   r5.4<0;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     shr (1|M0)               r6.1<1>:ud    r5.3<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r8.0<0;1,0>:d     r3.0<0;1,0>:uw   {Compacted}
(W)     mach (1|M0)              r90.0<1>:d    r8.0<0;1,0>:d     r3.0<0;1,0>:d    {Compacted}
(W)     sel (1|M0)    (lt)f0.0   r5.3<1>:ud    r3.1<0;1,0>:ud    0x1F:uw             
(W)     add (1|M0)               r3.2<1>:d     r90.0<0;1,0>:d    r5.1<0;1,0>:d    {I@2}
(W)     add3 (1|M0)              r41.2<1>:ud   r10.0<0;0>:ud     r6.1<0;0>:ud      r4.0<0>:ud      
(W)     shl (1|M0)               r2.0<1>:d     r3.2<0;1,0>:d     2:w               {Compacted,I@2}
(W)     add (1|M0)               r10.0<1>:d    r6.0<0;1,0>:d     r5.3<0;1,0>:d    {Compacted}
(W)     addc (1|M0)              r44.0<1>:ud   r2.0<0;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,I@2}
        mov (16|M0)              r42.0<1>:d    r1.0<1;1,0>:uw                  
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r10.0<0;1,0>:d    r3.0<0;1,0>:uw   {Compacted,I@4}
(W)     mach (1|M0)              r89.0<1>:d    r10.0<0;1,0>:d    r3.0<0;1,0>:d    {Compacted}
        cmp (16|M0)   (gt)f0.0   null<1>:d     r5.1<0;1,0>:ud    r42.0<1;1,0>:ud  {I@4}
(W)     add (1|M0)               r7.0<1>:d     r89.0<0;1,0>:d    r5.1<0;1,0>:d    {Compacted,I@2}
(W)     shr (1|M0)               r2.1<1>:ud    r3.2<0;1,0>:ud    30:w              
(W)     shl (1|M0)               r7.1<1>:d     r7.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r8.0<1>:ud    r7.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r41.0<1>:ud   r7.1<0;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     add3 (1|M0)              r41.1<1>:ud   r9.0<0;0>:ud      r2.1<0;0>:ud      r4.0<0>:ud      
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r89.1<1>:ud   r11.0<0;0>:ud     r8.0<0;0>:ud      r4.0<0>:ud       {I@1}
(~f0.0) goto (16|M0)                         L22704                  L22704                
// The 32 segments' peaks and totals.
L4464:
(W)     mov (1|M0)               r2.0<2>:f     r64.0<0;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r2.1<2>:d     r46.1<0;1,0>:d                  
(W)     mov (1|M0)               r6.0<2>:d     r63.0<0;1,0>:d                  
// Load one segment's peak and total (two floats, uniform).
(W)     send.ugm (1|M0)          r3       r2      null:0  0x0            0x02109580           {A@1,$4} // wr:1+0, rd:1; load.ugm.d32x2t.a64
(W)     mov (1|M0)               r6.1<2>:d     r45.7<0;1,0>:d                  
(W)     mov (1|M0)               r8.0<2>:d     r62.0<0;1,0>:d                  
// Load one segment's peak and total (two floats, uniform).
(W)     send.ugm (1|M0)          r7       r6      null:0  0x0            0x02109580           {A@2,$5} // wr:1+0, rd:1; load.ugm.d32x2t.a64
(W)     mov (1|M0)               r8.1<2>:d     r45.6<0;1,0>:d                  
(W)     mov (1|M0)               r10.0<2>:d    r61.0<0;1,0>:d                  
// Load one segment's peak and total (two floats, uniform).
(W)     send.ugm (1|M0)          r9       r8      null:0  0x0            0x02109580           {A@2,$6} // wr:1+0, rd:1; load.ugm.d32x2t.a64
(W)     mov (1|M0)               r10.1<2>:d    r45.5<0;1,0>:d                  
(W)     mov (1|M0)               r12.0<2>:d    r60.0<0;1,0>:d                  
// Load one segment's peak and total (two floats, uniform).
(W)     send.ugm (1|M0)          r11      r10     null:0  0x0            0x02109580           {A@2,$7} // wr:1+0, rd:1; load.ugm.d32x2t.a64
(W)     mov (1|M0)               r12.1<2>:d    r45.4<0;1,0>:d                  
(W)     mov (1|M0)               r2.0<2>:d     r59.0<0;1,0>:d                   {$4.src}
// Load one segment's peak and total (two floats, uniform).
(W)     send.ugm (1|M0)          r13      r12     null:0  0x0            0x02109580           {A@2,$8} // wr:1+0, rd:1; load.ugm.d32x2t.a64
(W)     mov (1|M0)               r2.1<2>:d     r45.3<0;1,0>:d                  
(W)     mov (1|M0)               r6.0<2>:d     r58.0<0;1,0>:d                   {$5.src}
// Load one segment's peak and total (two floats, uniform).
(W)     send.ugm (1|M0)          r14      r2      null:0  0x0            0x02109580           {A@2,$9} // wr:1+0, rd:1; load.ugm.d32x2t.a64
(W)     mov (1|M0)               r6.1<2>:d     r45.2<0;1,0>:d                  
(W)     mov (1|M0)               r8.0<2>:d     r57.0<0;1,0>:d                   {$6.src}
// Load one segment's peak and total (two floats, uniform).
(W)     send.ugm (1|M0)          r15      r6      null:0  0x0            0x02109580           {A@2,$10} // wr:1+0, rd:1; load.ugm.d32x2t.a64
(W)     mov (1|M0)               r8.1<2>:d     r45.1<0;1,0>:d                  
(W)     mov (1|M0)               r10.0<2>:d    r56.0<0;1,0>:d                   {$7.src}
// Load one segment's peak and total (two floats, uniform).
(W)     send.ugm (1|M0)          r16      r8      null:0  0x0            0x02109580           {A@2,$11} // wr:1+0, rd:1; load.ugm.d32x2t.a64
(W)     mov (1|M0)               r10.1<2>:d    r44.7<0;1,0>:d                  
(W)     mov (1|M0)               r12.0<2>:d    r55.0<0;1,0>:d                   {$8.src}
// Load one segment's peak and total (two floats, uniform).
(W)     send.ugm (1|M0)          r17      r10     null:0  0x0            0x02109580           {A@2,$12} // wr:1+0, rd:1; load.ugm.d32x2t.a64
(W)     mov (1|M0)               r12.1<2>:d    r44.6<0;1,0>:d                  
(W)     mov (1|M0)               r2.0<2>:d     r54.0<0;1,0>:d                   {$9.src}
// Load one segment's peak and total (two floats, uniform).
(W)     send.ugm (1|M0)          r18      r12     null:0  0x0            0x02109580           {A@2,$13} // wr:1+0, rd:1; load.ugm.d32x2t.a64
(W)     mov (1|M0)               r2.1<2>:d     r44.5<0;1,0>:d                  
(W)     mov (1|M0)               r8.0<2>:d     r53.0<0;1,0>:d                   {$11.src}
        sync.nop                             null                             {Compacted,$10.src}
// Load one segment's peak and total (two floats, uniform).
(W)     send.ugm (1|M0)          r6       r2      null:0  0x0            0x02109580           {A@2,$14} // wr:1+0, rd:1; load.ugm.d32x2t.a64
(W)     mov (1|M0)               r8.1<2>:d     r44.4<0;1,0>:d                  
(W)     mov (1|M0)               r12.0<2>:d    r52.0<0;1,0>:d                   {$13.src}
        sync.nop                             null                             {Compacted,$12.src}
// Load one segment's peak and total (two floats, uniform).
(W)     send.ugm (1|M0)          r10      r8      null:0  0x0            0x02109580           {A@2,$15} // wr:1+0, rd:1; load.ugm.d32x2t.a64
(W)     mov (1|M0)               r12.1<2>:d    r44.3<0;1,0>:d                  
(W)     cmp (16|M0)   (eq)f0.1   null<1>:d     r5.2<0;1,0>:d     0:w              
        sync.nop                             null                             {Compacted,$14.src}
// Load one segment's peak and total (two floats, uniform).
(W)     send.ugm (1|M0)          r2       r12     null:0  0x0            0x02109580           {A@2,$0} // wr:1+0, rd:1; load.ugm.d32x2t.a64
(W)     mov (1|M0)               r20.0<2>:d    r51.0<0;1,0>:d                  
(W)     mov (1|M0)               r20.1<2>:d    r44.2<0;1,0>:d                  
(W)     cmp (16|M0)   (gt)f1.1   null<1>:d     r5.2<0;1,0>:ud    0x1:uw             
        sync.nop                             null                             {Compacted,$15.src}
// Load one segment's peak and total (two floats, uniform).
(W)     send.ugm (1|M0)          r8       r20     null:0  0x0            0x02109580           {A@2,$1} // wr:1+0, rd:1; load.ugm.d32x2t.a64
(W)     mov (1|M0)               r22.0<2>:d    r74.0<0;1,0>:d                  
(W)     mov (1|M0)               r22.1<2>:d    r47.3<0;1,0>:d                  
(W)     mov (1|M0)               r90.10<1>:uw  f0.1<0;1,0>:uw                  
// Load one segment's peak and total (two floats, uniform).
(W)     send.ugm (1|M0)          r19      r22     null:0  0x0            0x02109580           {A@2,$3} // wr:1+0, rd:1; load.ugm.d32x2t.a64
(W)     mov (1|M0)               r12.0<2>:d    r73.0<0;1,0>:d                   {$0.src}
(W)     mov (1|M0)               r12.1<2>:d    r47.2<0;1,0>:d                  
(W)     mov (1|M0)               r90.9<1>:uw   f1.1<0;1,0>:uw                  
// best = the largest peak of the segments below `segments`, in order, as the loads arrive.
(W)     sel (1|M0)    (ge)f0.0   r3.2<1>:f     r3.0<0;1,0>:f     -inf:f               {$4.dst}
// Load one segment's peak and total (two floats, uniform).
(W)     send.ugm (1|M0)          r21      r12     null:0  0x0            0x02109580           {A@2,$4} // wr:1+0, rd:1; load.ugm.d32x2t.a64
(W&~f0.1) sel (1|M0)             r5.3<1>:f     r3.2<0;1,0>:f     -inf:f               {F@1}
(W)     cmp (16|M0)   (gt)f0.1   null<1>:d     r5.2<0;1,0>:ud    0x2:uw              {F@1}
(W)     sel (1|M0)    (ge)f0.0   r5.4<1>:f     r5.3<0;1,0>:f     r7.0<0;1,0>:f    {$5.dst}
(W)     mov (1|M0)               r24.0<2>:d    r72.0<0;1,0>:d                  
        sync.nop                             null                             {Compacted,$14.dst}
(W&f1.1) sel (1|M0)              r6.2<1>:f     r5.4<0;1,0>:f     r5.3<0;1,0>:f    {F@1}
(W)     cmp (16|M0)   (gt)f1.1   null<1>:d     r5.2<0;1,0>:ud    0x3:uw              {F@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     sel (1|M0)    (ge)f0.0   r2.2<1>:f     r6.2<0;1,0>:f     r9.0<0;1,0>:f    {$6.dst}
(W)     mov (1|M0)               r24.1<2>:d    r47.1<0;1,0>:d                  
(W&f0.1) sel (1|M0)              r3.2<1>:f     r2.2<0;1,0>:f     r6.2<0;1,0>:f    {F@1}
// Load one segment's peak and total (two floats, uniform).
(W)     send.ugm (1|M0)          r23      r24     null:0  0x0            0x02109580           {A@1,$5} // wr:1+0, rd:1; load.ugm.d32x2t.a64
        sync.nop                             null                             {Compacted,$7.dst}
(W)     sel (1|M0)    (ge)f0.0   r3.3<1>:f     r3.2<0;1,0>:f     r11.0<0;1,0>:f   {F@1}
(W)     mov (1|M0)               r90.8<1>:uw   f0.1<0;1,0>:uw                  
(W&f1.1) sel (1|M0)              r5.3<1>:f     r3.3<0;1,0>:f     r3.2<0;1,0>:f    {F@1}
(W)     cmp (16|M0)   (gt)f0.1   null<1>:d     r5.2<0;1,0>:ud    0x4:uw             
(W)     mov (1|M0)               r20.0<2>:d    r71.0<0;1,0>:d                   {$1.src}
(W)     mov (1|M0)               r20.1<2>:d    r46.7<0;1,0>:d                  
        sync.nop                             null                             {Compacted,$8.dst}
(W)     sel (1|M0)    (ge)f0.0   r5.4<1>:f     r5.3<0;1,0>:f     r13.0<0;1,0>:f   {F@1}
(W)     shl (1|M0)               r2.2<1>:d     r4.7<0;1,0>:d     1:w              
// Load one segment's peak and total (two floats, uniform).
(W)     send.ugm (1|M0)          r25      r20     null:0  0x0            0x02109580           {A@2,$6} // wr:1+0, rd:1; load.ugm.d32x2t.a64
(W)     mov (1|M0)               r90.7<1>:uw   f1.1<0;1,0>:uw                  
(W&f0.1) sel (1|M0)              r6.2<1>:f     r5.4<0;1,0>:f     r5.3<0;1,0>:f    {F@1}
(W)     cmp (16|M0)   (gt)f1.1   null<1>:d     r5.2<0;1,0>:ud    0x5:uw             
(W)     add (1|M0)               r3.2<1>:d     r2.2<0;1,0>:d     1:w               {I@3}
(W)     mov (1|M0)               r26.0<2>:d    r70.0<0;1,0>:d                  
(W)     mov (1|M0)               r26.1<2>:d    r46.6<0;1,0>:d                  
        sync.nop                             null                             {Compacted,$9.dst}
(W)     sel (1|M0)    (ge)f0.0   r2.2<1>:f     r6.2<0;1,0>:f     r14.0<0;1,0>:f   {A@1}
(W)     mul (1|M0)               acc0.0<1>:d   r3.2<0;1,0>:d     r5.2<0;1,0>:uw  
        sync.nop                             null                             {Compacted,$3.src}
// Load one segment's peak and total (two floats, uniform).
(W)     send.ugm (1|M0)          r22      r26     null:0  0x0            0x02109580           {A@2,$7} // wr:1+0, rd:1; load.ugm.d32x2t.a64
(W)     mov (1|M0)               r88.10<1>:uw  f0.1<0;1,0>:uw                  
(W)     mach (1|M0)              r122.0<1>:d   r3.2<0;1,0>:d     r5.1<0;1,0>:d   
(W)     cmp (16|M0)   (gt)f0.1   null<1>:d     r5.2<0;1,0>:ud    0x6:uw             
(W&f1.1) sel (1|M0)              r3.2<1>:f     r2.2<0;1,0>:f     r6.2<0;1,0>:f    {A@1}
(W)     mov (1|M0)               r28.0<2>:d    r69.0<0;1,0>:d                  
(W)     mov (1|M0)               r28.1<2>:d    r46.5<0;1,0>:d                  
        sync.nop                             null                             {Compacted,$10.dst}
(W)     sel (1|M0)    (ge)f0.0   r3.3<1>:f     r3.2<0;1,0>:f     r15.0<0;1,0>:f   {F@1}
// Load one segment's peak and total (two floats, uniform).
(W)     send.ugm (1|M0)          r27      r28     null:0  0x0            0x02109580           {A@1,$8} // wr:1+0, rd:1; load.ugm.d32x2t.a64
(W)     mov (1|M0)               r88.11<1>:uw  f1.1<0;1,0>:uw                  
(W&f0.1) sel (1|M0)              r7.2<1>:f     r3.3<0;1,0>:f     r3.2<0;1,0>:f    {F@1}
(W)     cmp (16|M0)   (gt)f1.1   null<1>:d     r5.2<0;1,0>:ud    0x7:uw             
(W)     mov (1|M0)               r12.0<2>:d    r68.0<0;1,0>:d                   {$4.src}
(W)     mov (1|M0)               r12.1<2>:d    r46.4<0;1,0>:d                  
        sync.nop                             null                             {Compacted,$11.dst}
(W)     sel (1|M0)    (ge)f0.0   r7.3<1>:f     r7.2<0;1,0>:f     r16.0<0;1,0>:f   {F@1}
// Load one segment's peak and total (two floats, uniform).
(W)     send.ugm (1|M0)          r29      r12     null:0  0x0            0x02109580           {A@1,$9} // wr:1+0, rd:1; load.ugm.d32x2t.a64
(W)     mov (1|M0)               r88.12<1>:uw  f0.1<0;1,0>:uw                  
(W&f1.1) sel (1|M0)              r5.3<1>:f     r7.3<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     cmp (16|M0)   (gt)f0.1   null<1>:d     r5.2<0;1,0>:ud    0x8:uw             
(W)     mov (1|M0)               r24.0<2>:d    r67.0<0;1,0>:d                   {$5.src}
(W)     mov (1|M0)               r24.1<2>:d    r46.3<0;1,0>:d                  
        sync.nop                             null                             {Compacted,$12.dst}
(W)     sel (1|M0)    (ge)f0.0   r5.4<1>:f     r5.3<0;1,0>:f     r17.0<0;1,0>:f   {F@1}
// Load one segment's peak and total (two floats, uniform).
(W)     send.ugm (1|M0)          r30      r24     null:0  0x0            0x02109580           {A@1,$10} // wr:1+0, rd:1; load.ugm.d32x2t.a64
(W)     mov (1|M0)               r88.13<1>:uw  f1.1<0;1,0>:uw                  
(W&f0.1) sel (1|M0)              r2.2<1>:f     r5.4<0;1,0>:f     r5.3<0;1,0>:f    {F@1}
(W)     cmp (16|M0)   (gt)f1.1   null<1>:d     r5.2<0;1,0>:ud    0x9:uw             
(W)     mov (1|M0)               r20.0<2>:d    r66.0<0;1,0>:d                   {$6.src}
(W)     mov (1|M0)               r20.1<2>:d    r46.2<0;1,0>:d                  
        sync.nop                             null                             {Compacted,$13.dst}
(W)     sel (1|M0)    (ge)f0.0   r2.3<1>:f     r2.2<0;1,0>:f     r18.0<0;1,0>:f   {F@1}
// Load one segment's peak and total (two floats, uniform).
(W)     send.ugm (1|M0)          r31      r20     null:0  0x0            0x02109580           {A@1,$11} // wr:1+0, rd:1; load.ugm.d32x2t.a64
(W)     mov (1|M0)               r88.14<1>:uw  f0.1<0;1,0>:uw                   {Compacted}
(W&f1.1) sel (1|M0)              r3.2<1>:f     r2.3<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(W)     cmp (16|M0)   (gt)f0.1   null<1>:d     r5.2<0;1,0>:ud    0xA:uw             
(W)     mov (1|M0)               r26.0<2>:d    r65.0<0;1,0>:d                   {$7.src}
(W)     mov (1|M0)               r26.1<2>:d    r44.1<0;1,0>:d                  
(W)     sel (1|M0)    (ge)f0.0   r3.3<1>:f     r3.2<0;1,0>:f     r6.0<0;1,0>:f    {F@1}
// Load one segment's peak and total (two floats, uniform).
(W)     send.ugm (1|M0)          r32      r26     null:0  0x0            0x02109580           {A@1,$12} // wr:1+0, rd:1; load.ugm.d32x2t.a64
(W)     mov (1|M0)               r88.15<1>:uw  f1.1<0;1,0>:uw                  
(W&f0.1) sel (1|M0)              r6.2<1>:f     r3.3<0;1,0>:f     r3.2<0;1,0>:f    {F@1}
(W)     cmp (16|M0)   (gt)f1.1   null<1>:d     r5.2<0;1,0>:ud    0xB:uw             
(W)     mov (1|M0)               r28.0<2>:d    r50.0<0;1,0>:d                   {$8.src}
(W)     mov (1|M0)               r28.1<2>:d    r41.7<0;1,0>:d                  
(W)     mov (1|M0)               r24.0<2>:d    r48.0<0;1,0>:d                   {$10.src}
(W)     mov (1|M0)               r24.1<2>:d    r41.5<0;1,0>:d                  
        sync.nop                             null                             {Compacted,$15.dst}
(W)     sel (1|M0)    (ge)f0.0   r6.3<1>:f     r6.2<0;1,0>:f     r10.0<0;1,0>:f   {F@1}
// Load one segment's peak and total (two floats, uniform).
(W)     send.ugm (1|M0)          r33      r28     null:0  0x0            0x02109580           {A@3,$13} // wr:1+0, rd:1; load.ugm.d32x2t.a64
// Load one segment's peak and total (two floats, uniform).
(W)     send.ugm (1|M0)          r35      r24     null:0  0x0            0x02109580           {A@1,$14} // wr:1+0, rd:1; load.ugm.d32x2t.a64
(W&f1.1) sel (1|M0)              r5.3<1>:f     r6.3<0;1,0>:f     r6.2<0;1,0>:f    {F@1}
(W)     mov (1|M0)               r24.1<2>:d    r89.1<0;1,0>:d                   {$14.src}
(W)     mov (1|M0)               r89.2<1>:uw   f0.1<0;1,0>:uw                  
(W)     cmp (16|M0)   (gt)f0.1   null<1>:d     r5.2<0;1,0>:ud    0xC:uw             
(W)     mov (1|M0)               r12.0<2>:d    r49.0<0;1,0>:d                   {$9.src}
(W)     mov (1|M0)               r12.1<2>:d    r41.6<0;1,0>:d                  
(W)     sel (1|M0)    (ge)f0.0   r5.4<1>:f     r5.3<0;1,0>:f     r2.0<0;1,0>:f    {F@1}
// Load one segment's peak and total (two floats, uniform).
(W)     send.ugm (1|M0)          r34      r12     null:0  0x0            0x02109580           {A@1,$15} // wr:1+0, rd:1; load.ugm.d32x2t.a64
(W)     mov (1|M0)               r89.3<1>:uw   f1.1<0;1,0>:uw                  
(W&f0.1) sel (1|M0)              r2.2<1>:f     r5.4<0;1,0>:f     r5.3<0;1,0>:f    {F@1}
(W)     cmp (16|M0)   (gt)f1.1   null<1>:d     r5.2<0;1,0>:ud    0xD:uw             
        sync.nop                             null                             {Compacted,$1.dst}
(W)     sel (1|M0)    (ge)f0.0   r2.3<1>:f     r2.2<0;1,0>:f     r8.0<0;1,0>:f    {F@1}
(W)     mov (1|M0)               r89.4<1>:uw   f0.1<0;1,0>:uw                  
(W&f1.1) sel (1|M0)              r3.2<1>:f     r2.3<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(W)     cmp (16|M0)   (gt)f0.1   null<1>:d     r5.2<0;1,0>:ud    0xE:uw             
(W)     mov (1|M0)               r20.0<2>:d    r47.0<0;1,0>:d                   {$11.src}
(W)     mov (1|M0)               r20.1<2>:d    r41.4<0;1,0>:d                  
        sync.nop                             null                             {Compacted,$3.dst}
(W)     sel (1|M0)    (ge)f0.0   r3.3<1>:f     r3.2<0;1,0>:f     r19.0<0;1,0>:f   {F@1}
// Load one segment's peak and total (two floats, uniform).
(W)     send.ugm (1|M0)          r36      r20     null:0  0x0            0x02109580           {A@1,$0} // wr:1+0, rd:1; load.ugm.d32x2t.a64
(W)     mov (1|M0)               r89.5<1>:uw   f1.1<0;1,0>:uw                  
(W&f0.1) sel (1|M0)              r6.2<1>:f     r3.3<0;1,0>:f     r3.2<0;1,0>:f    {F@1}
(W)     cmp (16|M0)   (gt)f1.1   null<1>:d     r5.2<0;1,0>:ud    0xF:uw             
(W)     mov (1|M0)               r26.0<2>:d    r46.0<0;1,0>:d                   {$12.src}
(W)     mov (1|M0)               r26.1<2>:d    r41.3<0;1,0>:d                  
        sync.nop                             null                             {Compacted,$4.dst}
(W)     sel (1|M0)    (ge)f0.0   r6.3<1>:f     r6.2<0;1,0>:f     r21.0<0;1,0>:f   {F@1}
// Load one segment's peak and total (two floats, uniform).
(W)     send.ugm (1|M0)          r37      r26     null:0  0x0            0x02109580           {A@1,$1} // wr:1+0, rd:1; load.ugm.d32x2t.a64
(W)     mov (1|M0)               r89.6<1>:uw   f0.1<0;1,0>:uw                  
(W&f1.1) sel (1|M0)              r5.3<1>:f     r6.3<0;1,0>:f     r6.2<0;1,0>:f    {F@1}
(W)     cmp (16|M0)   (gt)f0.1   null<1>:d     r5.2<0;1,0>:ud    0x10:uw             
(W)     mov (1|M0)               r28.0<2>:d    r45.0<0;1,0>:d                   {$13.src}
(W)     mov (1|M0)               r28.1<2>:d    r41.2<0;1,0>:d                  
        sync.nop                             null                             {Compacted,$5.dst}
(W)     sel (1|M0)    (ge)f0.0   r5.4<1>:f     r5.3<0;1,0>:f     r23.0<0;1,0>:f   {F@1}
// Load one segment's peak and total (two floats, uniform).
(W)     send.ugm (1|M0)          r38      r28     null:0  0x0            0x02109580           {A@1,$3} // wr:1+0, rd:1; load.ugm.d32x2t.a64
(W)     mov (1|M0)               r89.7<1>:uw   f1.1<0;1,0>:uw                  
(W&f0.1) sel (1|M0)              r2.2<1>:f     r5.4<0;1,0>:f     r5.3<0;1,0>:f    {F@1}
(W)     cmp (16|M0)   (gt)f1.1   null<1>:d     r5.2<0;1,0>:ud    0x11:uw             
(W)     mov (1|M0)               r12.0<2>:d    r44.0<0;1,0>:d                   {$15.src}
(W)     mov (1|M0)               r12.1<2>:d    r41.1<0;1,0>:d                  
        sync.nop                             null                             {Compacted,$6.dst}
(W)     sel (1|M0)    (ge)f0.0   r2.3<1>:f     r2.2<0;1,0>:f     r25.0<0;1,0>:f   {F@1}
// Load one segment's peak and total (two floats, uniform).
(W)     send.ugm (1|M0)          r39      r12     null:0  0x0            0x02109580           {A@1,$4} // wr:1+0, rd:1; load.ugm.d32x2t.a64
(W)     mov (1|M0)               r89.8<1>:uw   f0.1<0;1,0>:uw                  
(W&f1.1) sel (1|M0)              r3.2<1>:f     r2.3<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(W)     cmp (16|M0)   (gt)f0.1   null<1>:d     r5.2<0;1,0>:ud    0x12:uw             
(W)     mov (1|M0)               r24.0<2>:d    r41.0<0;1,0>:d                  
        sync.nop                             null                             {Compacted,$7.dst}
(W)     sel (1|M0)    (ge)f0.0   r3.3<1>:f     r3.2<0;1,0>:f     r22.0<0;1,0>:f   {F@1}
        sync.nop                             null                             {Compacted,I@1}
// Load one segment's peak and total (two floats, uniform).
(W)     send.ugm (1|M0)          r40      r24     null:0  0x0            0x02109580           {$5} // wr:1+0, rd:1; load.ugm.d32x2t.a64
(W)     mov (1|M0)               r89.9<1>:uw   f1.1<0;1,0>:uw                  
(W&f0.1) sel (1|M0)              r6.2<1>:f     r3.3<0;1,0>:f     r3.2<0;1,0>:f    {F@1}
(W)     cmp (16|M0)   (gt)f1.1   null<1>:d     r5.2<0;1,0>:ud    0x13:uw             
        sync.nop                             null                             {Compacted,$8.dst}
(W)     sel (1|M0)    (ge)f0.0   r6.3<1>:f     r6.2<0;1,0>:f     r27.0<0;1,0>:f   {F@1}
(W)     mov (1|M0)               r89.10<1>:uw  f0.1<0;1,0>:uw                  
(W&f1.1) sel (1|M0)              r5.3<1>:f     r6.3<0;1,0>:f     r6.2<0;1,0>:f    {F@1}
(W)     cmp (16|M0)   (gt)f0.1   null<1>:d     r5.2<0;1,0>:ud    0x14:uw             
        sync.nop                             null                             {Compacted,$9.dst}
(W)     sel (1|M0)    (ge)f0.0   r5.4<1>:f     r5.3<0;1,0>:f     r29.0<0;1,0>:f   {F@1}
(W)     mov (1|M0)               r89.11<1>:uw  f1.1<0;1,0>:uw                  
(W&f0.1) sel (1|M0)              r2.2<1>:f     r5.4<0;1,0>:f     r5.3<0;1,0>:f    {F@1}
(W)     cmp (16|M0)   (gt)f1.1   null<1>:d     r5.2<0;1,0>:ud    0x15:uw             
        sync.nop                             null                             {Compacted,$10.dst}
(W)     sel (1|M0)    (ge)f0.0   r2.3<1>:f     r2.2<0;1,0>:f     r30.0<0;1,0>:f   {F@1}
(W)     mov (1|M0)               r89.12<1>:uw  f0.1<0;1,0>:uw                  
(W&f1.1) sel (1|M0)              r3.2<1>:f     r2.3<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(W)     cmp (16|M0)   (gt)f0.1   null<1>:d     r5.2<0;1,0>:ud    0x16:uw             
        sync.nop                             null                             {Compacted,$11.dst}
(W)     sel (1|M0)    (ge)f0.0   r3.3<1>:f     r3.2<0;1,0>:f     r31.0<0;1,0>:f   {F@1}
(W)     mov (1|M0)               r89.13<1>:uw  f1.1<0;1,0>:uw                  
(W&f0.1) sel (1|M0)              r6.2<1>:f     r3.3<0;1,0>:f     r3.2<0;1,0>:f    {F@1}
(W)     cmp (16|M0)   (gt)f1.1   null<1>:d     r5.2<0;1,0>:ud    0x17:uw             
        sync.nop                             null                             {Compacted,$12.dst}
(W)     sel (1|M0)    (ge)f0.0   r6.3<1>:f     r6.2<0;1,0>:f     r32.0<0;1,0>:f   {F@1}
(W)     mov (1|M0)               r89.14<1>:uw  f0.1<0;1,0>:uw                   {Compacted}
(W&f1.1) sel (1|M0)              r5.3<1>:f     r6.3<0;1,0>:f     r6.2<0;1,0>:f    {F@1}
(W)     cmp (16|M0)   (gt)f0.1   null<1>:d     r5.2<0;1,0>:ud    0x18:uw             
        sync.nop                             null                             {Compacted,$13.dst}
(W)     sel (1|M0)    (ge)f0.0   r5.4<1>:f     r5.3<0;1,0>:f     r33.0<0;1,0>:f   {F@1}
(W)     mov (1|M0)               r89.15<1>:uw  f1.1<0;1,0>:uw                  
(W&f0.1) sel (1|M0)              r2.2<1>:f     r5.4<0;1,0>:f     r5.3<0;1,0>:f    {F@1}
(W)     cmp (16|M0)   (gt)f1.1   null<1>:d     r5.2<0;1,0>:ud    0x19:uw             
        sync.nop                             null                             {Compacted,$15.dst}
(W)     sel (1|M0)    (ge)f0.0   r2.3<1>:f     r2.2<0;1,0>:f     r34.0<0;1,0>:f   {F@1}
(W)     mov (1|M0)               r90.2<1>:uw   f0.1<0;1,0>:uw                  
(W&f1.1) sel (1|M0)              r3.2<1>:f     r2.3<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(W)     cmp (16|M0)   (gt)f0.1   null<1>:d     r5.2<0;1,0>:ud    0x1A:uw             
        sync.nop                             null                             {Compacted,$14.dst}
(W)     sel (1|M0)    (ge)f0.0   r3.3<1>:f     r3.2<0;1,0>:f     r35.0<0;1,0>:f   {F@1}
(W)     mov (1|M0)               r90.3<1>:uw   f1.1<0;1,0>:uw                  
(W&f0.1) sel (1|M0)              r6.2<1>:f     r3.3<0;1,0>:f     r3.2<0;1,0>:f    {F@1}
(W)     cmp (16|M0)   (gt)f1.1   null<1>:d     r5.2<0;1,0>:ud    0x1B:uw             
        sync.nop                             null                             {Compacted,$0.dst}
(W)     sel (1|M0)    (ge)f0.0   r6.3<1>:f     r6.2<0;1,0>:f     r36.0<0;1,0>:f   {F@1}
(W)     mov (1|M0)               r90.4<1>:uw   f0.1<0;1,0>:uw                  
(W&f1.1) sel (1|M0)              r5.3<1>:f     r6.3<0;1,0>:f     r6.2<0;1,0>:f    {F@1}
(W)     cmp (16|M0)   (gt)f0.1   null<1>:d     r5.2<0;1,0>:ud    0x1C:uw             
        sync.nop                             null                             {Compacted,$1.dst}
(W)     sel (1|M0)    (ge)f0.0   r5.4<1>:f     r5.3<0;1,0>:f     r37.0<0;1,0>:f   {F@1}
(W)     cmp (16|M0)   (gt)f1.0   null<1>:d     r5.2<0;1,0>:ud    0x1D:uw             
(W&f0.1) sel (1|M0)              r2.2<1>:f     r5.4<0;1,0>:f     r5.3<0;1,0>:f    {F@1}
(W)     mov (1|M0)               r90.6<1>:uw   f0.1<0;1,0>:uw                  
        sync.nop                             null                             {Compacted,$3.dst}
(W)     sel (1|M0)    (ge)f0.0   r2.3<1>:f     r2.2<0;1,0>:f     r38.0<0;1,0>:f   {F@1}
(W)     cmp (16|M0)   (gt)f0.1   null<1>:d     r5.2<0;1,0>:ud    0x1E:uw             
(W&f1.0) sel (1|M0)              r7.2<1>:f     r2.3<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(W)     cmp (16|M0)   (gt)f0.0   null<1>:d     r5.2<0;1,0>:ud    0x1F:uw             
        sync.nop                             null                             {Compacted,$4.dst}
(W)     sel (1|M0)    (ge)f0.0   r3.2<1>:f     r7.2<0;1,0>:f     r39.0<0;1,0>:f   {F@1}
(W)     mov (1|M0)               r88.4<1>:f    0.0:f                               {Compacted}
(W&f0.1) sel (1|M0)              r8.2<1>:f     r3.2<0;1,0>:f     r7.2<0;1,0>:f    {F@2}
(W)     mov (1|M0)               r90.5<1>:uw   f1.1<0;1,0>:uw                  
        sync.nop                             null                             {Compacted,$5.dst}
(W)     sel (1|M0)    (ge)f0.0   r8.3<1>:f     r8.2<0;1,0>:f     r40.0<0;1,0>:f   {F@1}
(W)     mov (1|M0)               f1.1<1>:uw    r90.10<0;1,0>:uw                
(W&f0.0) sel (1|M0)              r6.2<1>:f     r8.3<0;1,0>:f     r8.2<0;1,0>:f    {F@1}
(W)     mul (1|M0)               acc0.0<1>:d   r4.7<0;1,0>:d     r5.2<0;1,0>:uw  
(W)     add (1|M0)               r6.3<1>:f     r3.0<0;1,0>:f     -r6.2<0;1,0>:f   {F@1}
(W)     add (1|M0)               r5.3<1>:f     r7.0<0;1,0>:f     -r6.2<0;1,0>:f  
(W)     mul (1|M0)               r9.2<1>:f     r6.3<0;1,0>:f     1.442695e+00:f               {F@2}
(W)     mul (1|M0)               r10.2<1>:f    r5.3<0;1,0>:f     1.442695e+00:f               {F@2}
// scale_s = exp2((peak_s - best) * log2 e); sum = total_0 * scale_0 + total_1 * scale_1 + ... in order.
(W)     math.exp (1|M0)          r88.3<1>:f    r9.2<0;1,0>:f                    {@2,$6}
(W)     add (1|M0)               r3.2<1>:f     r9.0<0;1,0>:f     -r6.2<0;1,0>:f  
(W)     math.exp (1|M0)          r88.2<1>:f    r10.2<0;1,0>:f                   {@2,$7}
        sync.nop                             null                             {Compacted,$7.dst}
(W)     mad (1|M0)               r2.2<1>:f     r88.4<0;0>:f      r88.3<0;0>:f      r3.1<0>:f        {$6.dst}
(W)     mul (1|M0)               r7.2<1>:f     r3.2<0;1,0>:f     1.442695e+00:f               {F@2}
(W&~f1.1) sel (1|M0)             r10.3<1>:f    r2.2<0;1,0>:f     0.0:f               {F@2}
(W)     mov (1|M0)               f1.1<1>:uw    r90.9<0;1,0>:uw                  {F@1}
(W)     add (1|M0)               r6.4<1>:f     r11.0<0;1,0>:f    -r6.2<0;1,0>:f  
(W)     math.exp (1|M0)          r88.1<1>:f    r7.2<0;1,0>:f                    {$8}
(W)     mad (1|M0)               r7.3<1>:f     r10.3<0;0>:f      r88.2<0;0>:f      r7.1<0>:f        {$8.dst}
(W)     mul (1|M0)               r5.3<1>:f     r6.4<0;1,0>:f     1.442695e+00:f               {F@2}
(W&f1.1) sel (1|M0)              r6.3<1>:f     r7.3<0;1,0>:f     r10.3<0;1,0>:f   {F@2}
(W)     mov (1|M0)               f1.1<1>:uw    r90.8<0;1,0>:uw                  {F@1}
(W)     add (1|M0)               r2.3<1>:f     r13.0<0;1,0>:f    -r6.2<0;1,0>:f  
(W)     math.exp (1|M0)          r88.0<1>:f    r5.3<0;1,0>:f                    {$9}
(W)     mad (1|M0)               r5.4<1>:f     r6.3<0;0>:f       r88.1<0;0>:f      r9.1<0>:f        {$9.dst}
(W)     mul (1|M0)               r3.2<1>:f     r2.3<0;1,0>:f     1.442695e+00:f               {F@2}
(W&f1.1) sel (1|M0)              r2.2<1>:f     r5.4<0;1,0>:f     r6.3<0;1,0>:f    {F@2}
(W)     mov (1|M0)               f1.1<1>:uw    r90.7<0;1,0>:uw                  {F@1}
(W)     add (1|M0)               r7.2<1>:f     r14.0<0;1,0>:f    -r6.2<0;1,0>:f  
(W)     math.exp (1|M0)          r87.7<1>:f    r3.2<0;1,0>:f                    {$10}
(W)     mad (1|M0)               r3.3<1>:f     r2.2<0;0>:f       r88.0<0;0>:f      r11.1<0>:f      
(W)     mul (1|M0)               r8.3<1>:f     r7.2<0;1,0>:f     1.442695e+00:f               {F@2}
(W&f1.1) sel (1|M0)              r8.2<1>:f     r3.3<0;1,0>:f     r2.2<0;1,0>:f    {F@2}
(W)     mov (1|M0)               f1.1<1>:uw    r88.10<0;1,0>:uw                 {F@1}
(W)     add (1|M0)               r5.3<1>:f     r15.0<0;1,0>:f    -r6.2<0;1,0>:f  
(W)     math.exp (1|M0)          r87.6<1>:f    r8.3<0;1,0>:f                    {$11}
        sync.nop                             null                             {Compacted,$11.dst}
(W)     mad (1|M0)               r8.4<1>:f     r8.2<0;0>:f       r87.7<0;0>:f      r13.1<0>:f       {$10.dst}
(W)     mul (1|M0)               r6.4<1>:f     r5.3<0;1,0>:f     1.442695e+00:f               {F@2}
(W&f1.1) sel (1|M0)              r6.3<1>:f     r8.4<0;1,0>:f     r8.2<0;1,0>:f    {F@2}
(W)     mov (1|M0)               f1.1<1>:uw    r88.11<0;1,0>:uw                 {F@1}
(W)     add (1|M0)               r2.3<1>:f     r16.0<0;1,0>:f    -r6.2<0;1,0>:f  
(W)     math.exp (1|M0)          r87.5<1>:f    r6.4<0;1,0>:f                    {$12}
(W)     mad (1|M0)               r6.5<1>:f     r6.3<0;0>:f       r87.6<0;0>:f      r14.1<0>:f       {$12.dst}
(W)     mul (1|M0)               r3.2<1>:f     r2.3<0;1,0>:f     1.442695e+00:f               {F@2}
(W&f1.1) sel (1|M0)              r2.2<1>:f     r6.5<0;1,0>:f     r6.3<0;1,0>:f    {F@2}
(W)     mov (1|M0)               f1.1<1>:uw    r88.12<0;1,0>:uw                 {F@1}
(W)     add (1|M0)               r7.3<1>:f     r17.0<0;1,0>:f    -r6.2<0;1,0>:f  
(W)     math.exp (1|M0)          r87.4<1>:f    r3.2<0;1,0>:f                    {$13}
(W)     mad (1|M0)               r3.3<1>:f     r2.2<0;0>:f       r87.5<0;0>:f      r15.1<0>:f       {$13.dst}
(W)     mul (1|M0)               r5.3<1>:f     r7.3<0;1,0>:f     1.442695e+00:f               {F@2}
(W&f1.1) sel (1|M0)              r7.2<1>:f     r3.3<0;1,0>:f     r2.2<0;1,0>:f    {F@2}
(W)     mov (1|M0)               f1.1<1>:uw    r88.13<0;1,0>:uw                 {F@1}
(W)     add (1|M0)               r6.3<1>:f     r18.0<0;1,0>:f    -r6.2<0;1,0>:f  
(W)     math.exp (1|M0)          r87.3<1>:f    r5.3<0;1,0>:f                    {$14}
(W)     mad (1|M0)               r5.4<1>:f     r7.2<0;0>:f       r87.4<0;0>:f      r16.1<0>:f       {$14.dst}
(W)     mul (1|M0)               r8.3<1>:f     r6.3<0;1,0>:f     1.442695e+00:f               {F@2}
(W&f1.1) sel (1|M0)              r8.2<1>:f     r5.4<0;1,0>:f     r7.2<0;1,0>:f    {F@2}
(W)     mov (1|M0)               f1.1<1>:uw    r88.14<0;1,0>:uw                 {F@1}
(W)     add (1|M0)               r2.3<1>:f     r6.0<0;1,0>:f     -r6.2<0;1,0>:f  
(W)     math.exp (1|M0)          r87.2<1>:f    r8.3<0;1,0>:f                    {$15}
(W)     mad (1|M0)               r8.4<1>:f     r8.2<0;0>:f       r87.3<0;0>:f      r17.1<0>:f       {$15.dst}
(W)     mul (1|M0)               r3.2<1>:f     r2.3<0;1,0>:f     1.442695e+00:f               {F@2}
(W&f1.1) sel (1|M0)              r2.2<1>:f     r8.4<0;1,0>:f     r8.2<0;1,0>:f    {F@2}
(W)     mov (1|M0)               f1.1<1>:uw    r88.15<0;1,0>:uw                 {F@1}
(W)     add (1|M0)               r5.3<1>:f     r10.0<0;1,0>:f    -r6.2<0;1,0>:f  
(W)     math.exp (1|M0)          r87.1<1>:f    r3.2<0;1,0>:f                    {$0}
(W)     mad (1|M0)               r3.3<1>:f     r2.2<0;0>:f       r87.2<0;0>:f      r18.1<0>:f       {$0.dst}
(W)     mul (1|M0)               r6.3<1>:f     r5.3<0;1,0>:f     1.442695e+00:f               {F@2}
(W&f1.1) sel (1|M0)              r7.2<1>:f     r3.3<0;1,0>:f     r2.2<0;1,0>:f    {F@2}
(W)     mov (1|M0)               f1.1<1>:uw    r89.2<0;1,0>:uw                  {F@1}
(W)     add (1|M0)               r8.2<1>:f     r2.0<0;1,0>:f     -r6.2<0;1,0>:f  
(W)     math.exp (1|M0)          r87.0<1>:f    r6.3<0;1,0>:f                    {$1}
(W)     mad (1|M0)               r6.4<1>:f     r7.2<0;0>:f       r87.1<0;0>:f      r6.1<0>:f        {$1.dst}
(W)     mul (1|M0)               r9.3<1>:f     r8.2<0;1,0>:f     1.442695e+00:f               {F@2}
(W&f1.1) sel (1|M0)              r9.2<1>:f     r6.4<0;1,0>:f     r7.2<0;1,0>:f    {F@2}
(W)     mov (1|M0)               f1.1<1>:uw    r89.3<0;1,0>:uw                  {F@1}
(W)     add (1|M0)               r2.3<1>:f     r8.0<0;1,0>:f     -r6.2<0;1,0>:f  
(W)     math.exp (1|M0)          r86.7<1>:f    r9.3<0;1,0>:f                    {$3}
(W)     mad (1|M0)               r9.4<1>:f     r9.2<0;0>:f       r87.0<0;0>:f      r10.1<0>:f      
(W)     mul (1|M0)               r3.2<1>:f     r2.3<0;1,0>:f     1.442695e+00:f               {F@2}
(W&f1.1) sel (1|M0)              r2.2<1>:f     r9.4<0;1,0>:f     r9.2<0;1,0>:f    {F@2}
(W)     mov (1|M0)               f1.1<1>:uw    r89.4<0;1,0>:uw                  {F@1}
(W)     add (1|M0)               r5.4<1>:f     r19.0<0;1,0>:f    -r6.2<0;1,0>:f  
(W)     math.exp (1|M0)          r86.6<1>:f    r3.2<0;1,0>:f                    {$4}
        sync.nop                             null                             {Compacted,$4.dst}
(W)     mad (1|M0)               r3.3<1>:f     r2.2<0;0>:f       r86.7<0;0>:f      r2.1<0>:f        {$3.dst}
(W)     mul (1|M0)               r6.3<1>:f     r5.4<0;1,0>:f     1.442695e+00:f               {F@2}
(W&f1.1) sel (1|M0)              r5.3<1>:f     r3.3<0;1,0>:f     r2.2<0;1,0>:f    {F@2}
(W)     mov (1|M0)               f1.1<1>:uw    r89.5<0;1,0>:uw                  {F@1}
(W)     add (1|M0)               r7.3<1>:f     r21.0<0;1,0>:f    -r6.2<0;1,0>:f  
(W)     math.exp (1|M0)          r86.5<1>:f    r6.3<0;1,0>:f                    {$5}
(W)     mad (1|M0)               r6.4<1>:f     r5.3<0;0>:f       r86.6<0;0>:f      r8.1<0>:f        {$5.dst}
(W)     mul (1|M0)               r8.2<1>:f     r7.3<0;1,0>:f     1.442695e+00:f               {F@2}
(W&f1.1) sel (1|M0)              r7.2<1>:f     r6.4<0;1,0>:f     r5.3<0;1,0>:f    {F@2}
(W)     mov (1|M0)               f1.1<1>:uw    r89.6<0;1,0>:uw                  {F@1}
(W)     add (1|M0)               r2.3<1>:f     r23.0<0;1,0>:f    -r6.2<0;1,0>:f  
(W)     math.exp (1|M0)          r86.4<1>:f    r8.2<0;1,0>:f                    {$6}
(W)     mad (1|M0)               r8.3<1>:f     r7.2<0;0>:f       r86.5<0;0>:f      r19.1<0>:f       {$6.dst}
(W)     mul (1|M0)               r3.2<1>:f     r2.3<0;1,0>:f     1.442695e+00:f               {F@2}
(W&f1.1) sel (1|M0)              r2.2<1>:f     r8.3<0;1,0>:f     r7.2<0;1,0>:f    {F@2}
(W)     mov (1|M0)               f1.1<1>:uw    r89.7<0;1,0>:uw                  {F@1}
(W)     add (1|M0)               r5.4<1>:f     r25.0<0;1,0>:f    -r6.2<0;1,0>:f  
(W)     math.exp (1|M0)          r86.3<1>:f    r3.2<0;1,0>:f                    {$7}
(W)     mad (1|M0)               r3.3<1>:f     r2.2<0;0>:f       r86.4<0;0>:f      r21.1<0>:f       {$7.dst}
(W)     mul (1|M0)               r6.3<1>:f     r5.4<0;1,0>:f     1.442695e+00:f               {F@2}
(W&f1.1) sel (1|M0)              r5.3<1>:f     r3.3<0;1,0>:f     r2.2<0;1,0>:f    {F@2}
(W)     mov (1|M0)               f1.1<1>:uw    r89.8<0;1,0>:uw                  {F@1}
(W)     add (1|M0)               r7.3<1>:f     r22.0<0;1,0>:f    -r6.2<0;1,0>:f  
(W)     math.exp (1|M0)          r86.2<1>:f    r6.3<0;1,0>:f                    {$8}
(W)     mad (1|M0)               r6.4<1>:f     r5.3<0;0>:f       r86.3<0;0>:f      r23.1<0>:f       {$8.dst}
(W)     mul (1|M0)               r8.2<1>:f     r7.3<0;1,0>:f     1.442695e+00:f               {F@2}
(W&f1.1) sel (1|M0)              r7.2<1>:f     r6.4<0;1,0>:f     r5.3<0;1,0>:f    {F@2}
(W)     mov (1|M0)               f1.1<1>:uw    r89.9<0;1,0>:uw                  {F@1}
(W)     add (1|M0)               r2.3<1>:f     r27.0<0;1,0>:f    -r6.2<0;1,0>:f  
(W)     math.exp (1|M0)          r86.1<1>:f    r8.2<0;1,0>:f                    {$9}
(W)     mad (1|M0)               r8.3<1>:f     r7.2<0;0>:f       r86.2<0;0>:f      r25.1<0>:f       {$9.dst}
(W)     mul (1|M0)               r3.2<1>:f     r2.3<0;1,0>:f     1.442695e+00:f               {F@2}
(W&f1.1) sel (1|M0)              r2.2<1>:f     r8.3<0;1,0>:f     r7.2<0;1,0>:f    {F@2}
(W)     mov (1|M0)               f1.1<1>:uw    r89.10<0;1,0>:uw                 {F@1}
(W)     add (1|M0)               r5.4<1>:f     r29.0<0;1,0>:f    -r6.2<0;1,0>:f  
(W)     math.exp (1|M0)          r86.0<1>:f    r3.2<0;1,0>:f                    {$10}
(W)     mad (1|M0)               r3.3<1>:f     r2.2<0;0>:f       r86.1<0;0>:f      r22.1<0>:f       {$10.dst}
(W)     mul (1|M0)               r6.3<1>:f     r5.4<0;1,0>:f     1.442695e+00:f               {F@2}
(W&f1.1) sel (1|M0)              r5.3<1>:f     r3.3<0;1,0>:f     r2.2<0;1,0>:f    {F@2}
(W)     mov (1|M0)               f1.1<1>:uw    r89.11<0;1,0>:uw                 {F@1}
(W)     add (1|M0)               r7.3<1>:f     r30.0<0;1,0>:f    -r6.2<0;1,0>:f  
(W)     math.exp (1|M0)          r85.7<1>:f    r6.3<0;1,0>:f                    {$11}
(W)     mad (1|M0)               r6.4<1>:f     r5.3<0;0>:f       r86.0<0;0>:f      r27.1<0>:f      
(W)     mul (1|M0)               r8.2<1>:f     r7.3<0;1,0>:f     1.442695e+00:f               {F@2}
(W&f1.1) sel (1|M0)              r7.2<1>:f     r6.4<0;1,0>:f     r5.3<0;1,0>:f    {F@2}
(W)     mov (1|M0)               f1.1<1>:uw    r89.12<0;1,0>:uw                 {F@1}
(W)     add (1|M0)               r2.3<1>:f     r31.0<0;1,0>:f    -r6.2<0;1,0>:f  
(W)     math.exp (1|M0)          r85.6<1>:f    r8.2<0;1,0>:f                    {$12}
        sync.nop                             null                             {Compacted,$12.dst}
(W)     mad (1|M0)               r8.3<1>:f     r7.2<0;0>:f       r85.7<0;0>:f      r29.1<0>:f       {$11.dst}
(W)     mul (1|M0)               r3.2<1>:f     r2.3<0;1,0>:f     1.442695e+00:f               {F@2}
(W&f1.1) sel (1|M0)              r2.2<1>:f     r8.3<0;1,0>:f     r7.2<0;1,0>:f    {F@2}
(W)     mov (1|M0)               f1.1<1>:uw    r89.13<0;1,0>:uw                 {F@1}
(W)     add (1|M0)               r5.4<1>:f     r32.0<0;1,0>:f    -r6.2<0;1,0>:f  
(W)     math.exp (1|M0)          r85.5<1>:f    r3.2<0;1,0>:f                    {$13}
(W)     mad (1|M0)               r3.3<1>:f     r2.2<0;0>:f       r85.6<0;0>:f      r30.1<0>:f       {$13.dst}
(W)     mul (1|M0)               r6.3<1>:f     r5.4<0;1,0>:f     1.442695e+00:f               {F@2}
(W&f1.1) sel (1|M0)              r5.3<1>:f     r3.3<0;1,0>:f     r2.2<0;1,0>:f    {F@2}
(W)     mov (1|M0)               f1.1<1>:uw    r89.14<0;1,0>:uw                 {F@1}
(W)     add (1|M0)               r7.3<1>:f     r33.0<0;1,0>:f    -r6.2<0;1,0>:f  
(W)     math.exp (1|M0)          r85.4<1>:f    r6.3<0;1,0>:f                    {$14}
(W)     mad (1|M0)               r6.4<1>:f     r5.3<0;0>:f       r85.5<0;0>:f      r31.1<0>:f       {$14.dst}
(W)     mul (1|M0)               r8.2<1>:f     r7.3<0;1,0>:f     1.442695e+00:f               {F@2}
(W&f1.1) sel (1|M0)              r7.2<1>:f     r6.4<0;1,0>:f     r5.3<0;1,0>:f    {F@2}
(W)     mov (1|M0)               f1.1<1>:uw    r89.15<0;1,0>:uw                 {F@1}
(W)     add (1|M0)               r2.3<1>:f     r34.0<0;1,0>:f    -r6.2<0;1,0>:f  
(W)     math.exp (1|M0)          r85.3<1>:f    r8.2<0;1,0>:f                    {$15}
(W)     mad (1|M0)               r8.3<1>:f     r7.2<0;0>:f       r85.4<0;0>:f      r32.1<0>:f       {$15.dst}
(W)     mul (1|M0)               r3.2<1>:f     r2.3<0;1,0>:f     1.442695e+00:f               {F@2}
(W&f1.1) sel (1|M0)              r2.2<1>:f     r8.3<0;1,0>:f     r7.2<0;1,0>:f    {F@2}
(W)     mov (1|M0)               f1.1<1>:uw    r90.2<0;1,0>:uw                  {F@1}
(W)     add (1|M0)               r5.4<1>:f     r35.0<0;1,0>:f    -r6.2<0;1,0>:f  
(W)     math.exp (1|M0)          r85.2<1>:f    r3.2<0;1,0>:f                    {$0}
(W)     mad (1|M0)               r3.3<1>:f     r2.2<0;0>:f       r85.3<0;0>:f      r33.1<0>:f       {$0.dst}
(W)     mul (1|M0)               r6.3<1>:f     r5.4<0;1,0>:f     1.442695e+00:f               {F@2}
(W&f1.1) sel (1|M0)              r5.3<1>:f     r3.3<0;1,0>:f     r2.2<0;1,0>:f    {F@2}
(W)     mov (1|M0)               f1.1<1>:uw    r90.3<0;1,0>:uw                  {F@1}
(W)     add (1|M0)               r7.3<1>:f     r36.0<0;1,0>:f    -r6.2<0;1,0>:f  
(W)     math.exp (1|M0)          r85.1<1>:f    r6.3<0;1,0>:f                    {$1}
(W)     mad (1|M0)               r6.4<1>:f     r5.3<0;0>:f       r85.2<0;0>:f      r34.1<0>:f       {$1.dst}
(W)     mul (1|M0)               r8.2<1>:f     r7.3<0;1,0>:f     1.442695e+00:f               {F@2}
(W&f1.1) sel (1|M0)              r7.2<1>:f     r6.4<0;1,0>:f     r5.3<0;1,0>:f    {F@2}
(W)     mov (1|M0)               f1.1<1>:uw    r90.4<0;1,0>:uw                  {F@1}
(W)     add (1|M0)               r2.3<1>:f     r37.0<0;1,0>:f    -r6.2<0;1,0>:f  
(W)     math.exp (1|M0)          r85.0<1>:f    r8.2<0;1,0>:f                    {$3}
(W)     mad (1|M0)               r8.3<1>:f     r7.2<0;0>:f       r85.1<0;0>:f      r35.1<0>:f       {$3.dst}
(W)     mul (1|M0)               r3.2<1>:f     r2.3<0;1,0>:f     1.442695e+00:f               {F@2}
(W&f1.1) sel (1|M0)              r2.2<1>:f     r8.3<0;1,0>:f     r7.2<0;1,0>:f    {F@2}
(W)     mov (1|M0)               f1.1<1>:uw    r90.5<0;1,0>:uw                  {F@1}
(W)     mach (1|M0)              r121.0<1>:d   r4.7<0;1,0>:d     r5.1<0;1,0>:d   
(W)     mad (1|M0)               r3.3<1>:f     r2.2<0;0>:f       r85.0<0;0>:f      r36.1<0>:f      
        sync.nop                             null                             {Compacted,I@1}
(W)     math.exp (1|M0)          r4.7<1>:f     r3.2<0;1,0>:f                    {$4}
(W&f1.1) sel (1|M0)              r5.3<1>:f     r3.3<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(W)     mov (1|M0)               f1.1<1>:uw    r90.6<0;1,0>:uw                  {F@1}
(W)     mad (1|M0)               r6.4<1>:f     r5.3<0;0>:f       r4.7<0;0>:f       r37.1<0>:f       {$4.dst}
(W)     add (1|M0)               r5.4<1>:f     r38.0<0;1,0>:f    -r6.2<0;1,0>:f  
(W)     mov (1|M0)               r4.1<1>:d     r4.2<0;1,0>:d                   
(W&f1.1) sel (1|M0)              r7.3<1>:f     r6.4<0;1,0>:f     r5.3<0;1,0>:f    {F@2}
// Which segments are empty (peak == -inf): flags kept for the channel loop.
(W)     cmp (16|M0)   (eq)f1.1   null<1>:f     r3.0<0;1,0>:f     -inf:f               {I@2}
(W)     mul (1|M0)               r6.3<1>:f     r5.4<0;1,0>:f     1.442695e+00:f               {F@3}
(W)     add (1|M0)               r7.2<1>:f     r39.0<0;1,0>:f    -r6.2<0;1,0>:f  
(W)     mov (1|M0)               r91.2<1>:uw   f1.1<0;1,0>:uw                  
(W)     cmp (16|M0)   (eq)f1.1   null<1>:f     r7.0<0;1,0>:f     -inf:f               {I@1}
(W)     mov (1|M0)               r4.2<1>:d     r4.4<0;1,0>:d                   
(W)     mov (1|M0)               r4.4<1>:d     r4.5<0;1,0>:d                   
(W)     mov (1|M0)               r91.3<1>:uw   f1.1<0;1,0>:uw                  
(W)     cmp (16|M0)   (eq)f1.1   null<1>:f     r9.0<0;1,0>:f     -inf:f               {I@1}
        sync.nop                             null                             {Compacted,F@4}
(W)     math.exp (1|M0)          r4.5<1>:f     r6.3<0;1,0>:f                    {$5}
(W)     mov (1|M0)               r91.4<1>:uw   f1.1<0;1,0>:uw                  
(W)     cmp (16|M0)   (eq)f1.1   null<1>:f     r11.0<0;1,0>:f    -inf:f               {I@1}
(W)     mul (1|M0)               r8.2<1>:f     r7.2<0;1,0>:f     1.442695e+00:f               {F@4}
(W)     add (1|M0)               r2.2<1>:f     r40.0<0;1,0>:f    -r6.2<0;1,0>:f  
(W)     mov (1|M0)               r91.5<1>:uw   f1.1<0;1,0>:uw                  
(W)     cmp (16|M0)   (eq)f1.1   null<1>:f     r13.0<0;1,0>:f    -inf:f               {I@1}
(W)     mad (1|M0)               r8.3<1>:f     r7.3<0;0>:f       r4.5<0;0>:f       r38.1<0>:f       {$5.dst}
(W)     math.exp (1|M0)          r5.2<1>:f     r8.2<0;1,0>:f                    {@4,$6}
(W)     mov (1|M0)               r91.6<1>:uw   f1.1<0;1,0>:uw                  
(W)     cmp (16|M0)   (eq)f1.1   null<1>:f     r14.0<0;1,0>:f    -inf:f               {I@1}
(W)     mul (1|M0)               r3.2<1>:f     r2.2<0;1,0>:f     1.442695e+00:f               {F@4}
(W&f1.0) sel (1|M0)              r2.3<1>:f     r8.3<0;1,0>:f     r7.3<0;1,0>:f    {F@3}
(W)     mov (1|M0)               r91.7<1>:uw   f1.1<0;1,0>:uw                  
(W)     cmp (16|M0)   (eq)f1.1   null<1>:f     r15.0<0;1,0>:f    -inf:f               {I@1}
(W)     math.exp (1|M0)          r5.0<1>:f     r3.2<0;1,0>:f                    {@3,$7}
(W)     mov (1|M0)               r91.8<1>:uw   f1.1<0;1,0>:uw                  
(W)     cmp (16|M0)   (eq)f1.1   null<1>:f     r16.0<0;1,0>:f    -inf:f               {I@1}
        sync.allwr                           ($6,$7)                
(W)     mad (1|M0)               r3.3<1>:f     r2.3<0;0>:f       r5.2<0;0>:f       r39.1<0>:f       {F@3}
(W)     mov (1|M0)               r91.9<1>:uw   f1.1<0;1,0>:uw                  
(W)     cmp (16|M0)   (eq)f1.1   null<1>:f     r17.0<0;1,0>:f    -inf:f               {I@1}
(W&f0.1) sel (1|M0)              r9.2<1>:f     r3.3<0;1,0>:f     r2.3<0;1,0>:f    {F@2}
(W)     mov (1|M0)               r91.10<1>:uw  f1.1<0;1,0>:uw                  
(W)     cmp (16|M0)   (eq)f1.1   null<1>:f     r18.0<0;1,0>:f    -inf:f               {I@1}
(W)     mad (1|M0)               r9.3<1>:f     r9.2<0;0>:f       r5.0<0;0>:f       r40.1<0>:f       {F@2}
(W)     mov (1|M0)               r91.11<1>:uw  f1.1<0;1,0>:uw                  
(W)     cmp (16|M0)   (eq)f1.1   null<1>:f     r6.0<0;1,0>:f     -inf:f               {I@1}
(W&f0.0) sel (1|M0)              r10.2<1>:f    r9.3<0;1,0>:f     r9.2<0;1,0>:f    {F@2}
(W)     mov (1|M0)               r91.12<1>:uw  f1.1<0;1,0>:uw                  
(W)     cmp (16|M0)   (eq)f1.1   null<1>:f     r10.0<0;1,0>:f    -inf:f               {I@1}
(W)     math.inv (1|M0)          r5.3<1>:f     r10.2<0;1,0>:f                   {@2,$8}
(W)     mov (1|M0)               r91.13<1>:uw  f1.1<0;1,0>:uw                  
(W)     cmp (16|M0)   (eq)f1.1   null<1>:f     r2.0<0;1,0>:f     -inf:f               {I@1}
(W)     mov (1|M0)               r91.14<1>:uw  f1.1<0;1,0>:uw                   {Compacted}
(W)     cmp (16|M0)   (eq)f1.1   null<1>:f     r8.0<0;1,0>:f     -inf:f               {I@1}
(W)     mov (1|M0)               r91.15<1>:uw  f1.1<0;1,0>:uw                  
(W)     cmp (16|M0)   (eq)f1.1   null<1>:f     r19.0<0;1,0>:f    -inf:f               {I@1}
(W)     mov (1|M0)               r92.2<1>:uw   f1.1<0;1,0>:uw                  
(W)     cmp (16|M0)   (eq)f1.1   null<1>:f     r21.0<0;1,0>:f    -inf:f               {I@1}
(W)     mov (1|M0)               r92.3<1>:uw   f1.1<0;1,0>:uw                  
(W)     cmp (16|M0)   (eq)f1.1   null<1>:f     r23.0<0;1,0>:f    -inf:f               {I@1}
(W)     mov (1|M0)               r92.4<1>:uw   f1.1<0;1,0>:uw                  
(W)     cmp (16|M0)   (eq)f1.1   null<1>:f     r25.0<0;1,0>:f    -inf:f               {I@1}
(W)     mov (1|M0)               r92.5<1>:uw   f1.1<0;1,0>:uw                  
(W)     cmp (16|M0)   (eq)f1.1   null<1>:f     r22.0<0;1,0>:f    -inf:f               {I@1}
(W)     mov (1|M0)               r92.6<1>:uw   f1.1<0;1,0>:uw                  
(W)     cmp (16|M0)   (eq)f1.1   null<1>:f     r27.0<0;1,0>:f    -inf:f               {I@1}
(W)     mov (1|M0)               r5.15<1>:uw   f1.1<0;1,0>:uw                  
(W)     cmp (16|M0)   (eq)f1.1   null<1>:f     r29.0<0;1,0>:f    -inf:f               {I@1}
(W)     mov (1|M0)               r90.11<1>:uw  f1.1<0;1,0>:uw                  
(W)     cmp (16|M0)   (eq)f1.1   null<1>:f     r30.0<0;1,0>:f    -inf:f               {I@1}
(W)     mov (1|M0)               r90.12<1>:uw  f1.1<0;1,0>:uw                  
(W)     cmp (16|M0)   (eq)f1.1   null<1>:f     r31.0<0;1,0>:f    -inf:f               {I@1}
(W)     mov (1|M0)               r90.13<1>:uw  f1.1<0;1,0>:uw                  
(W)     cmp (16|M0)   (eq)f1.1   null<1>:f     r32.0<0;1,0>:f    -inf:f               {I@1}
(W)     mov (1|M0)               r90.14<1>:uw  f1.1<0;1,0>:uw                   {Compacted}
(W)     cmp (16|M0)   (eq)f1.1   null<1>:f     r33.0<0;1,0>:f    -inf:f               {I@1}
(W)     mov (1|M0)               r90.15<1>:uw  f1.1<0;1,0>:uw                  
(W)     cmp (16|M0)   (eq)f1.1   null<1>:f     r34.0<0;1,0>:f    -inf:f               {I@1}
(W)     mov (1|M0)               r5.14<1>:uw   f1.1<0;1,0>:uw                   {Compacted}
(W)     cmp (16|M0)   (eq)f1.1   null<1>:f     r35.0<0;1,0>:f    -inf:f               {I@1}
(W)     mov (1|M0)               r5.13<1>:uw   f1.1<0;1,0>:uw                  
(W)     cmp (16|M0)   (eq)f1.1   null<1>:f     r36.0<0;1,0>:f    -inf:f               {I@1}
(W)     mov (1|M0)               r5.12<1>:uw   f1.1<0;1,0>:uw                  
(W)     cmp (16|M0)   (eq)f1.1   null<1>:f     r37.0<0;1,0>:f    -inf:f               {I@1}
(W)     mov (1|M0)               r5.11<1>:uw   f1.1<0;1,0>:uw                  
(W)     cmp (16|M0)   (eq)f1.1   null<1>:f     r38.0<0;1,0>:f    -inf:f               {I@1}
(W)     mov (1|M0)               r5.10<1>:uw   f1.1<0;1,0>:uw                  
(W)     cmp (16|M0)   (eq)f1.1   null<1>:f     r39.0<0;1,0>:f    -inf:f               {I@1}
(W)     mov (1|M0)               r5.9<1>:uw    f1.1<0;1,0>:uw                  
(W)     cmp (16|M0)   (eq)f1.1   null<1>:f     r40.0<0;1,0>:f    -inf:f               {I@1}
(W)     mov (1|M0)               r5.8<1>:uw    f1.1<0;1,0>:uw                  
// Loop over the group's channels i (128 per trip): per segment, 0 for an empty one, else its value at i.
L12512:
(W)     mov (1|M0)               f1.1<1>:uw    r91.2<0;1,0>:uw                  {F@1}
(~f1.1) goto (16|M0)                         L12576                  L12576                
L12544:
        mov (16|M0)              r74.0<1>:ud   0x0:ud                             
        goto (16|M0)                         L12576                  L12744                
L12576:
        join (16|M0)                         L12744                                
L12592:
        add (16|M0)              r2.0<1>:d     r120.0<0;1,0>:d   r42.0<1;1,0>:d   {Compacted}
        shl (16|M0)              r6.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@1}
        addc (8|M0)              r8.0<1>:ud    r6.0<1;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,Compacted,I@1}
        shr (16|M0)              r2.0<1>:ud    r2.0<1;1,0>:ud    30:w              
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$8.src}
        addc (8|M8)              r9.0<1>:ud    r7.0<1;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn}
        add3 (8|M0)              r11.1<2>:ud   r10.0<1;0>:ud     r2.0<1;0>:ud      r4.0<0>:ud       {I@2}
        mov (8|M8)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$9.src}
        mov (8|M0)               r11.0<2>:d    r8.0<1;1,0>:d                   
        add3 (8|M8)              r13.1<2>:ud   r16.0<1;0>:ud     r3.0<1;0>:ud      r4.0<0>:ud       {I@2}
        mov (8|M8)               r13.0<2>:d    r9.0<1;1,0>:d                   
// Load one segment's value at channel i (skipped for an empty segment).
        send.ugm (16|M0)         r74      r11     null:0  0x0            0x08200580           {A@1,$10} // wr:4+0, rd:2; load.ugm.d32.a64
L12744:
        join (16|M0)                         L22704                                
L12760:
(W)     mov (1|M0)               f1.1<1>:uw    r91.3<0;1,0>:uw                 
(~f1.1) goto (16|M0)                         L12824                  L12824                
L12792:
        mov (16|M0)              r72.0<1>:ud   0x0:ud                             
        goto (16|M0)                         L12824                  L13000                
L12824:
        join (16|M0)                         L13000                                
L12840:
        add (16|M0)              r2.0<1>:d     r119.0<0;1,0>:d   r42.0<1;1,0>:d   {Compacted}
        shl (16|M0)              r6.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@1}
        addc (8|M0)              r8.0<1>:ud    r6.0<1;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,Compacted,I@1}
        shr (16|M0)              r2.0<1>:ud    r2.0<1;1,0>:ud    30:w              
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$8.src}
        addc (8|M8)              r9.0<1>:ud    r7.0<1;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn}
        sync.nop                             null                             {Compacted,$10.src}
        add3 (8|M0)              r11.1<2>:ud   r10.0<1;0>:ud     r2.0<1;0>:ud      r4.0<0>:ud       {I@2}
        mov (8|M8)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$9.src}
        mov (8|M0)               r11.0<2>:d    r8.0<1;1,0>:d                   
        add3 (8|M8)              r13.1<2>:ud   r16.0<1;0>:ud     r3.0<1;0>:ud      r4.0<0>:ud       {I@2}
        mov (8|M8)               r13.0<2>:d    r9.0<1;1,0>:d                   
// Load one segment's value at channel i (skipped for an empty segment).
        send.ugm (16|M0)         r72      r11     null:0  0x0            0x08200580           {A@1,$11} // wr:4+0, rd:2; load.ugm.d32.a64
L13000:
        join (16|M0)                         L22704                                
L13016:
(W)     mov (1|M0)               f1.1<1>:uw    r91.4<0;1,0>:uw                 
(~f1.1) goto (16|M0)                         L13080                  L13080                
L13048:
        mov (16|M0)              r70.0<1>:ud   0x0:ud                             
        goto (16|M0)                         L13080                  L13264                
L13080:
        join (16|M0)                         L13264                                
L13096:
        add (16|M0)              r2.0<1>:d     r118.0<0;1,0>:d   r42.0<1;1,0>:d   {Compacted}
        shl (16|M0)              r6.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@1}
        addc (8|M0)              r8.0<1>:ud    r6.0<1;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,Compacted,I@1}
        shr (16|M0)              r2.0<1>:ud    r2.0<1;1,0>:ud    30:w              
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$8.src}
        addc (8|M8)              r9.0<1>:ud    r7.0<1;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn}
        sync.allrd                           ($10,$11)                
        add3 (8|M0)              r11.1<2>:ud   r10.0<1;0>:ud     r2.0<1;0>:ud      r4.0<0>:ud       {I@2}
        mov (8|M8)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$9.src}
        mov (8|M0)               r11.0<2>:d    r8.0<1;1,0>:d                   
        add3 (8|M8)              r13.1<2>:ud   r16.0<1;0>:ud     r3.0<1;0>:ud      r4.0<0>:ud       {I@2}
        mov (8|M8)               r13.0<2>:d    r9.0<1;1,0>:d                   
// Load one segment's value at channel i (skipped for an empty segment).
        send.ugm (16|M0)         r70      r11     null:0  0x0            0x08200580           {A@1,$12} // wr:4+0, rd:2; load.ugm.d32.a64
L13264:
        join (16|M0)                         L22704                                
L13280:
(W)     mov (1|M0)               f1.1<1>:uw    r91.5<0;1,0>:uw                 
(~f1.1) goto (16|M0)                         L13344                  L13344                
L13312:
        mov (16|M0)              r68.0<1>:ud   0x0:ud                             
        goto (16|M0)                         L13344                  L13528                
L13344:
        join (16|M0)                         L13528                                
L13360:
        add (16|M0)              r2.0<1>:d     r117.0<0;1,0>:d   r42.0<1;1,0>:d   {Compacted}
        shl (16|M0)              r6.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@1}
        addc (8|M0)              r8.0<1>:ud    r6.0<1;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,Compacted,I@1}
        shr (16|M0)              r2.0<1>:ud    r2.0<1;1,0>:ud    30:w              
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$8.src}
        addc (8|M8)              r9.0<1>:ud    r7.0<1;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn}
        sync.allrd                           ($10,$11,$12)                
        add3 (8|M0)              r11.1<2>:ud   r10.0<1;0>:ud     r2.0<1;0>:ud      r4.0<0>:ud       {I@2}
        mov (8|M8)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$9.src}
        mov (8|M0)               r11.0<2>:d    r8.0<1;1,0>:d                   
        add3 (8|M8)              r13.1<2>:ud   r16.0<1;0>:ud     r3.0<1;0>:ud      r4.0<0>:ud       {I@2}
        mov (8|M8)               r13.0<2>:d    r9.0<1;1,0>:d                   
// Load one segment's value at channel i (skipped for an empty segment).
        send.ugm (16|M0)         r68      r11     null:0  0x0            0x08200580           {A@1,$13} // wr:4+0, rd:2; load.ugm.d32.a64
L13528:
        join (16|M0)                         L22704                                
L13544:
(W)     mov (1|M0)               f1.1<1>:uw    r91.6<0;1,0>:uw                 
(~f1.1) goto (16|M0)                         L13608                  L13608                
L13576:
        mov (16|M0)              r66.0<1>:ud   0x0:ud                             
        goto (16|M0)                         L13608                  L13792                
L13608:
        join (16|M0)                         L13792                                
L13624:
        add (16|M0)              r2.0<1>:d     r116.0<0;1,0>:d   r42.0<1;1,0>:d   {Compacted}
        shl (16|M0)              r6.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@1}
        addc (8|M0)              r8.0<1>:ud    r6.0<1;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,Compacted,I@1}
        shr (16|M0)              r2.0<1>:ud    r2.0<1;1,0>:ud    30:w              
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$8.src}
        addc (8|M8)              r9.0<1>:ud    r7.0<1;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn}
        sync.allrd                           ($10,$11,$12,$13)                
        add3 (8|M0)              r11.1<2>:ud   r10.0<1;0>:ud     r2.0<1;0>:ud      r4.0<0>:ud       {I@2}
        mov (8|M8)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$9.src}
        mov (8|M0)               r11.0<2>:d    r8.0<1;1,0>:d                   
        add3 (8|M8)              r13.1<2>:ud   r16.0<1;0>:ud     r3.0<1;0>:ud      r4.0<0>:ud       {I@2}
        mov (8|M8)               r13.0<2>:d    r9.0<1;1,0>:d                   
// Load one segment's value at channel i (skipped for an empty segment).
        send.ugm (16|M0)         r66      r11     null:0  0x0            0x08200580           {A@1,$14} // wr:4+0, rd:2; load.ugm.d32.a64
L13792:
        join (16|M0)                         L22704                                
L13808:
(W)     mov (1|M0)               f1.1<1>:uw    r91.7<0;1,0>:uw                 
(~f1.1) goto (16|M0)                         L13872                  L13872                
L13840:
        mov (16|M0)              r64.0<1>:ud   0x0:ud                             
        goto (16|M0)                         L13872                  L14056                
L13872:
        join (16|M0)                         L14056                                
L13888:
        add (16|M0)              r2.0<1>:d     r115.0<0;1,0>:d   r42.0<1;1,0>:d   {Compacted}
        shl (16|M0)              r6.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@1}
        addc (8|M0)              r8.0<1>:ud    r6.0<1;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,Compacted,I@1}
        shr (16|M0)              r2.0<1>:ud    r2.0<1;1,0>:ud    30:w              
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$8.src}
        addc (8|M8)              r9.0<1>:ud    r7.0<1;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn}
        sync.allrd                           ($10,$11,$12,$13,$14)                
        add3 (8|M0)              r11.1<2>:ud   r10.0<1;0>:ud     r2.0<1;0>:ud      r4.0<0>:ud       {I@2}
        mov (8|M8)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$9.src}
        mov (8|M0)               r11.0<2>:d    r8.0<1;1,0>:d                   
        add3 (8|M8)              r13.1<2>:ud   r16.0<1;0>:ud     r3.0<1;0>:ud      r4.0<0>:ud       {I@2}
        mov (8|M8)               r13.0<2>:d    r9.0<1;1,0>:d                   
// Load one segment's value at channel i (skipped for an empty segment).
        send.ugm (16|M0)         r64      r11     null:0  0x0            0x08200580           {A@1,$15} // wr:4+0, rd:2; load.ugm.d32.a64
L14056:
        join (16|M0)                         L22704                                
L14072:
(W)     mov (1|M0)               f1.1<1>:uw    r91.8<0;1,0>:uw                 
(~f1.1) goto (16|M0)                         L14136                  L14136                
L14104:
        mov (16|M0)              r82.0<1>:ud   0x0:ud                             
        goto (16|M0)                         L14136                  L14320                
L14136:
        join (16|M0)                         L14320                                
L14152:
        add (16|M0)              r2.0<1>:d     r114.0<0;1,0>:d   r42.0<1;1,0>:d   {Compacted}
        shl (16|M0)              r6.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@1}
        addc (8|M0)              r8.0<1>:ud    r6.0<1;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,Compacted,I@1}
        shr (16|M0)              r2.0<1>:ud    r2.0<1;1,0>:ud    30:w              
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$8.src}
        addc (8|M8)              r9.0<1>:ud    r7.0<1;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn}
        sync.allrd                           ($10,$11,$12,$13,$14,$15)                
        add3 (8|M0)              r11.1<2>:ud   r10.0<1;0>:ud     r2.0<1;0>:ud      r4.0<0>:ud       {I@2}
        mov (8|M8)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$9.src}
        mov (8|M0)               r11.0<2>:d    r8.0<1;1,0>:d                   
        add3 (8|M8)              r13.1<2>:ud   r16.0<1;0>:ud     r3.0<1;0>:ud      r4.0<0>:ud       {I@2}
        mov (8|M8)               r13.0<2>:d    r9.0<1;1,0>:d                   
// Load one segment's value at channel i (skipped for an empty segment).
        send.ugm (16|M0)         r82      r11     null:0  0x0            0x08200580           {A@1,$0} // wr:4+0, rd:2; load.ugm.d32.a64
L14320:
        join (16|M0)                         L22704                                
L14336:
(W)     mov (1|M0)               f1.1<1>:uw    r91.9<0;1,0>:uw                 
(~f1.1) goto (16|M0)                         L14400                  L14400                
L14368:
        mov (16|M0)              r80.0<1>:ud   0x0:ud                             
        goto (16|M0)                         L14400                  L14584                
L14400:
        join (16|M0)                         L14584                                
L14416:
        add (16|M0)              r2.0<1>:d     r113.0<0;1,0>:d   r42.0<1;1,0>:d   {Compacted}
        shl (16|M0)              r6.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@1}
        addc (8|M0)              r8.0<1>:ud    r6.0<1;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,Compacted,I@1}
        shr (16|M0)              r2.0<1>:ud    r2.0<1;1,0>:ud    30:w              
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$8.src}
        addc (8|M8)              r9.0<1>:ud    r7.0<1;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn}
        sync.allrd                           ($0,$10,$11,$12,$13,$14,$15)                
        add3 (8|M0)              r11.1<2>:ud   r10.0<1;0>:ud     r2.0<1;0>:ud      r4.0<0>:ud       {I@2}
        mov (8|M8)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$9.src}
        mov (8|M0)               r11.0<2>:d    r8.0<1;1,0>:d                   
        add3 (8|M8)              r13.1<2>:ud   r16.0<1;0>:ud     r3.0<1;0>:ud      r4.0<0>:ud       {I@2}
        mov (8|M8)               r13.0<2>:d    r9.0<1;1,0>:d                   
// Load one segment's value at channel i (skipped for an empty segment).
        send.ugm (16|M0)         r80      r11     null:0  0x0            0x08200580           {A@1,$1} // wr:4+0, rd:2; load.ugm.d32.a64
L14584:
        join (16|M0)                         L22704                                
L14600:
(W)     mov (1|M0)               f1.1<1>:uw    r91.10<0;1,0>:uw                
(~f1.1) goto (16|M0)                         L14664                  L14664                
L14632:
        mov (16|M0)              r78.0<1>:ud   0x0:ud                             
        goto (16|M0)                         L14664                  L14848                
L14664:
        join (16|M0)                         L14848                                
L14680:
        add (16|M0)              r2.0<1>:d     r112.0<0;1,0>:d   r42.0<1;1,0>:d   {Compacted}
        shl (16|M0)              r6.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@1}
        addc (8|M0)              r8.0<1>:ud    r6.0<1;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,Compacted,I@1}
        shr (16|M0)              r2.0<1>:ud    r2.0<1;1,0>:ud    30:w              
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$8.src}
        addc (8|M8)              r9.0<1>:ud    r7.0<1;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn}
        sync.allrd                           ($0,$1,$10,$11,$12,$13,$14,$15)                
        add3 (8|M0)              r11.1<2>:ud   r10.0<1;0>:ud     r2.0<1;0>:ud      r4.0<0>:ud       {I@2}
        mov (8|M8)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$9.src}
        mov (8|M0)               r11.0<2>:d    r8.0<1;1,0>:d                   
        add3 (8|M8)              r13.1<2>:ud   r16.0<1;0>:ud     r3.0<1;0>:ud      r4.0<0>:ud       {I@2}
        mov (8|M8)               r13.0<2>:d    r9.0<1;1,0>:d                   
// Load one segment's value at channel i (skipped for an empty segment).
        send.ugm (16|M0)         r78      r11     null:0  0x0            0x08200580           {A@1,$3} // wr:4+0, rd:2; load.ugm.d32.a64
L14848:
        join (16|M0)                         L22704                                
L14864:
(W)     mov (1|M0)               f1.1<1>:uw    r91.11<0;1,0>:uw                
(~f1.1) goto (16|M0)                         L14928                  L14928                
L14896:
        mov (16|M0)              r76.0<1>:ud   0x0:ud                             
        goto (16|M0)                         L14928                  L15112                
L14928:
        join (16|M0)                         L15112                                
L14944:
        add (16|M0)              r2.0<1>:d     r111.0<0;1,0>:d   r42.0<1;1,0>:d   {Compacted}
        shl (16|M0)              r6.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@1}
        addc (8|M0)              r8.0<1>:ud    r6.0<1;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,Compacted,I@1}
        shr (16|M0)              r2.0<1>:ud    r2.0<1;1,0>:ud    30:w              
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$8.src}
        addc (8|M8)              r9.0<1>:ud    r7.0<1;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn}
        sync.allrd                           ($0,$1,$3,$10,$11,$12,$13,$14,$15)                
        add3 (8|M0)              r11.1<2>:ud   r10.0<1;0>:ud     r2.0<1;0>:ud      r4.0<0>:ud       {I@2}
        mov (8|M8)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$9.src}
        mov (8|M0)               r11.0<2>:d    r8.0<1;1,0>:d                   
        add3 (8|M8)              r13.1<2>:ud   r16.0<1;0>:ud     r3.0<1;0>:ud      r4.0<0>:ud       {I@2}
        mov (8|M8)               r13.0<2>:d    r9.0<1;1,0>:d                   
// Load one segment's value at channel i (skipped for an empty segment).
        send.ugm (16|M0)         r76      r11     null:0  0x0            0x08200580           {A@1,$4} // wr:4+0, rd:2; load.ugm.d32.a64
L15112:
        join (16|M0)                         L22704                                
L15128:
(W)     mov (1|M0)               f1.1<1>:uw    r91.12<0;1,0>:uw                
(~f1.1) goto (16|M0)                         L15192                  L15192                
L15160:
        mov (16|M0)              r62.0<1>:ud   0x0:ud                             
        goto (16|M0)                         L15192                  L15376                
L15192:
        join (16|M0)                         L15376                                
L15208:
        add (16|M0)              r2.0<1>:d     r110.0<0;1,0>:d   r42.0<1;1,0>:d   {Compacted}
        shl (16|M0)              r6.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@1}
        addc (8|M0)              r8.0<1>:ud    r6.0<1;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,Compacted,I@1}
        shr (16|M0)              r2.0<1>:ud    r2.0<1;1,0>:ud    30:w              
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$8.src}
        addc (8|M8)              r9.0<1>:ud    r7.0<1;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn}
        sync.allrd                           ($0,$1,$3,$4,$10,$11,$12,$13,$14,$15)                
        add3 (8|M0)              r11.1<2>:ud   r10.0<1;0>:ud     r2.0<1;0>:ud      r4.0<0>:ud       {I@2}
        mov (8|M8)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$9.src}
        mov (8|M0)               r11.0<2>:d    r8.0<1;1,0>:d                   
        add3 (8|M8)              r13.1<2>:ud   r16.0<1;0>:ud     r3.0<1;0>:ud      r4.0<0>:ud       {I@2}
        mov (8|M8)               r13.0<2>:d    r9.0<1;1,0>:d                   
// Load one segment's value at channel i (skipped for an empty segment).
        send.ugm (16|M0)         r62      r11     null:0  0x0            0x08200580           {A@1,$5} // wr:4+0, rd:2; load.ugm.d32.a64
L15376:
        join (16|M0)                         L22704                                
L15392:
(W)     mov (1|M0)               f1.1<1>:uw    r91.13<0;1,0>:uw                
(~f1.1) goto (16|M0)                         L15456                  L15456                
L15424:
        mov (16|M0)              r60.0<1>:ud   0x0:ud                             
        goto (16|M0)                         L15456                  L15640                
L15456:
        join (16|M0)                         L15640                                
L15472:
        add (16|M0)              r2.0<1>:d     r109.0<0;1,0>:d   r42.0<1;1,0>:d   {Compacted}
        shl (16|M0)              r6.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@1}
        addc (8|M0)              r8.0<1>:ud    r6.0<1;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,Compacted,I@1}
        shr (16|M0)              r2.0<1>:ud    r2.0<1;1,0>:ud    30:w              
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$8.src}
        addc (8|M8)              r9.0<1>:ud    r7.0<1;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn}
        sync.allrd                           ($0,$1,$3,$4,$5,$10,$11,$12,$13,$14,$15)                
        add3 (8|M0)              r11.1<2>:ud   r10.0<1;0>:ud     r2.0<1;0>:ud      r4.0<0>:ud       {I@2}
        mov (8|M8)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$9.src}
        mov (8|M0)               r11.0<2>:d    r8.0<1;1,0>:d                   
        add3 (8|M8)              r13.1<2>:ud   r16.0<1;0>:ud     r3.0<1;0>:ud      r4.0<0>:ud       {I@2}
        mov (8|M8)               r13.0<2>:d    r9.0<1;1,0>:d                   
// Load one segment's value at channel i (skipped for an empty segment).
        send.ugm (16|M0)         r60      r11     null:0  0x0            0x08200580           {A@1,$6} // wr:4+0, rd:2; load.ugm.d32.a64
L15640:
        join (16|M0)                         L22704                                
L15656:
(W)     mov (1|M0)               f1.1<1>:uw    r91.14<0;1,0>:uw                
(~f1.1) goto (16|M0)                         L15720                  L15720                
L15688:
        mov (16|M0)              r58.0<1>:ud   0x0:ud                             
        goto (16|M0)                         L15720                  L15904                
L15720:
        join (16|M0)                         L15904                                
L15736:
        add (16|M0)              r2.0<1>:d     r108.0<0;1,0>:d   r42.0<1;1,0>:d   {Compacted}
        shl (16|M0)              r6.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@1}
        addc (8|M0)              r8.0<1>:ud    r6.0<1;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,Compacted,I@1}
        shr (16|M0)              r2.0<1>:ud    r2.0<1;1,0>:ud    30:w              
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$8.src}
        addc (8|M8)              r9.0<1>:ud    r7.0<1;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn}
        sync.allrd                           ($0,$1,$3,$4,$5,$6,$10,$11,$12,$13,$14,$15)                
        add3 (8|M0)              r11.1<2>:ud   r10.0<1;0>:ud     r2.0<1;0>:ud      r4.0<0>:ud       {I@2}
        mov (8|M8)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$9.src}
        mov (8|M0)               r11.0<2>:d    r8.0<1;1,0>:d                   
        add3 (8|M8)              r13.1<2>:ud   r16.0<1;0>:ud     r3.0<1;0>:ud      r4.0<0>:ud       {I@2}
        mov (8|M8)               r13.0<2>:d    r9.0<1;1,0>:d                   
// Load one segment's value at channel i (skipped for an empty segment).
        send.ugm (16|M0)         r58      r11     null:0  0x0            0x08200580           {A@1,$7} // wr:4+0, rd:2; load.ugm.d32.a64
L15904:
        join (16|M0)                         L22704                                
L15920:
(W)     mov (1|M0)               f1.1<1>:uw    r91.15<0;1,0>:uw                
(~f1.1) goto (16|M0)                         L15984                  L15984                
L15952:
        mov (16|M0)              r56.0<1>:ud   0x0:ud                             
        goto (16|M0)                         L15984                  L16168                
L15984:
        join (16|M0)                         L16168                                
L16000:
        add (16|M0)              r2.0<1>:d     r107.0<0;1,0>:d   r42.0<1;1,0>:d   {Compacted}
        shl (16|M0)              r6.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@1}
        addc (8|M0)              r8.0<1>:ud    r6.0<1;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,Compacted,I@1}
        shr (16|M0)              r2.0<1>:ud    r2.0<1;1,0>:ud    30:w              
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$8.src}
        addc (8|M8)              r9.0<1>:ud    r7.0<1;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn}
        sync.allrd                           ($0,$1,$3,$4,$5,$6,$7,$10,$11,$12,$13,$14,$15)                
        add3 (8|M0)              r11.1<2>:ud   r10.0<1;0>:ud     r2.0<1;0>:ud      r4.0<0>:ud       {I@2}
        mov (8|M8)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$9.src}
        mov (8|M0)               r11.0<2>:d    r8.0<1;1,0>:d                   
        add3 (8|M8)              r13.1<2>:ud   r16.0<1;0>:ud     r3.0<1;0>:ud      r4.0<0>:ud       {I@2}
        mov (8|M8)               r13.0<2>:d    r9.0<1;1,0>:d                   
// Load one segment's value at channel i (skipped for an empty segment).
        send.ugm (16|M0)         r56      r11     null:0  0x0            0x08200580           {A@1,$2} // wr:4+0, rd:2; load.ugm.d32.a64
L16168:
        join (16|M0)                         L22704                                
L16184:
(W)     mov (1|M0)               f1.1<1>:uw    r92.2<0;1,0>:uw                 
(~f1.1) goto (16|M0)                         L16248                  L16248                
L16216:
        mov (16|M0)              r54.0<1>:ud   0x0:ud                             
        goto (16|M0)                         L16248                  L16432                
L16248:
        join (16|M0)                         L16432                                
L16264:
        add (16|M0)              r2.0<1>:d     r106.0<0;1,0>:d   r42.0<1;1,0>:d   {Compacted}
        shl (16|M0)              r6.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@1}
        addc (8|M0)              r8.0<1>:ud    r6.0<1;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,Compacted,I@1}
        shr (16|M0)              r2.0<1>:ud    r2.0<1;1,0>:ud    30:w              
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$8.src}
        addc (8|M8)              r9.0<1>:ud    r7.0<1;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$10,$11,$12,$13,$14,$15)                
        add3 (8|M0)              r11.1<2>:ud   r10.0<1;0>:ud     r2.0<1;0>:ud      r4.0<0>:ud       {I@2}
        mov (8|M8)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$9.src}
        mov (8|M0)               r11.0<2>:d    r8.0<1;1,0>:d                   
        add3 (8|M8)              r13.1<2>:ud   r16.0<1;0>:ud     r3.0<1;0>:ud      r4.0<0>:ud       {I@2}
        mov (8|M8)               r13.0<2>:d    r9.0<1;1,0>:d                   
// Load one segment's value at channel i (skipped for an empty segment).
        send.ugm (16|M0)         r54      r11     null:0  0x0            0x08200580           {A@1,$8} // wr:4+0, rd:2; load.ugm.d32.a64
L16432:
        join (16|M0)                         L22704                                
L16448:
(W)     mov (1|M0)               f1.1<1>:uw    r92.3<0;1,0>:uw                 
(~f1.1) goto (16|M0)                         L16512                  L16512                
L16480:
        mov (16|M0)              r52.0<1>:ud   0x0:ud                             
        goto (16|M0)                         L16512                  L16696                
L16512:
        join (16|M0)                         L16696                                
L16528:
        add (16|M0)              r2.0<1>:d     r105.0<0;1,0>:d   r42.0<1;1,0>:d   {Compacted}
        shl (16|M0)              r6.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@1}
        addc (8|M0)              r8.0<1>:ud    r6.0<1;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,Compacted,I@1}
        shr (16|M0)              r2.0<1>:ud    r2.0<1;1,0>:ud    30:w              
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$8.src}
        addc (8|M8)              r9.0<1>:ud    r7.0<1;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$10,$11,$12,$13,$14,$15)                
        add3 (8|M0)              r11.1<2>:ud   r10.0<1;0>:ud     r2.0<1;0>:ud      r4.0<0>:ud       {I@2}
        mov (8|M8)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$9.src}
        mov (8|M0)               r11.0<2>:d    r8.0<1;1,0>:d                   
        add3 (8|M8)              r13.1<2>:ud   r16.0<1;0>:ud     r3.0<1;0>:ud      r4.0<0>:ud       {I@2}
        mov (8|M8)               r13.0<2>:d    r9.0<1;1,0>:d                   
// Load one segment's value at channel i (skipped for an empty segment).
        send.ugm (16|M0)         r52      r11     null:0  0x0            0x08200580           {A@1,$9} // wr:4+0, rd:2; load.ugm.d32.a64
L16696:
        join (16|M0)                         L22704                                
L16712:
(W)     mov (1|M0)               f1.1<1>:uw    r92.4<0;1,0>:uw                 
(~f1.1) goto (16|M0)                         L16776                  L16776                
L16744:
        mov (16|M0)              r50.0<1>:ud   0x0:ud                             
        goto (16|M0)                         L16776                  L16960                
L16776:
        join (16|M0)                         L16960                                
L16792:
        add (16|M0)              r2.0<1>:d     r104.0<0;1,0>:d   r42.0<1;1,0>:d   {Compacted}
        shl (16|M0)              r6.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@1}
        addc (8|M0)              r8.0<1>:ud    r6.0<1;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,Compacted,I@1}
        shr (16|M0)              r2.0<1>:ud    r2.0<1;1,0>:ud    30:w              
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$8.src}
        addc (8|M8)              r9.0<1>:ud    r7.0<1;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$9,$10,$11,$12,$13,$14,$15)                
        add3 (8|M0)              r11.1<2>:ud   r10.0<1;0>:ud     r2.0<1;0>:ud      r4.0<0>:ud       {I@2}
        mov (8|M8)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r11.0<2>:d    r8.0<1;1,0>:d                   
        add3 (8|M8)              r13.1<2>:ud   r16.0<1;0>:ud     r3.0<1;0>:ud      r4.0<0>:ud       {I@2}
        mov (8|M8)               r13.0<2>:d    r9.0<1;1,0>:d                   
// Load one segment's value at channel i (skipped for an empty segment).
        send.ugm (16|M0)         r50      r11     null:0  0x0            0x08200580           {A@1,$10} // wr:4+0, rd:2; load.ugm.d32.a64
L16960:
        join (16|M0)                         L22704                                
L16976:
(W)     mov (1|M0)               f1.1<1>:uw    r92.5<0;1,0>:uw                 
(~f1.1) goto (16|M0)                         L17040                  L17040                
L17008:
        mov (16|M0)              r48.0<1>:ud   0x0:ud                             
        goto (16|M0)                         L17040                  L17224                
L17040:
        join (16|M0)                         L17224                                
L17056:
        add (16|M0)              r2.0<1>:d     r103.0<0;1,0>:d   r42.0<1;1,0>:d   {Compacted}
        shl (16|M0)              r6.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@1}
        addc (8|M0)              r8.0<1>:ud    r6.0<1;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,Compacted,I@1}
        shr (16|M0)              r2.0<1>:ud    r2.0<1;1,0>:ud    30:w              
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$8.src}
        addc (8|M8)              r9.0<1>:ud    r7.0<1;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$9,$10,$11,$12,$13,$14,$15)                
        add3 (8|M0)              r11.1<2>:ud   r10.0<1;0>:ud     r2.0<1;0>:ud      r4.0<0>:ud       {I@2}
        mov (8|M8)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r11.0<2>:d    r8.0<1;1,0>:d                   
        add3 (8|M8)              r13.1<2>:ud   r16.0<1;0>:ud     r3.0<1;0>:ud      r4.0<0>:ud       {I@2}
        mov (8|M8)               r13.0<2>:d    r9.0<1;1,0>:d                   
// Load one segment's value at channel i (skipped for an empty segment).
        send.ugm (16|M0)         r48      r11     null:0  0x0            0x08200580           {A@1,$11} // wr:4+0, rd:2; load.ugm.d32.a64
L17224:
        join (16|M0)                         L22704                                
L17240:
(W)     mov (1|M0)               f1.1<1>:uw    r92.6<0;1,0>:uw                 
(~f1.1) goto (16|M0)                         L17304                  L17304                
L17272:
        mov (16|M0)              r46.0<1>:ud   0x0:ud                             
        goto (16|M0)                         L17304                  L17488                
L17304:
        join (16|M0)                         L17488                                
L17320:
        add (16|M0)              r2.0<1>:d     r102.0<0;1,0>:d   r42.0<1;1,0>:d   {Compacted}
        shl (16|M0)              r6.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@1}
        addc (8|M0)              r8.0<1>:ud    r6.0<1;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,Compacted,I@1}
        shr (16|M0)              r2.0<1>:ud    r2.0<1;1,0>:ud    30:w              
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$8.src}
        addc (8|M8)              r9.0<1>:ud    r7.0<1;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$9,$10,$11,$12,$13,$14,$15)                
        add3 (8|M0)              r11.1<2>:ud   r10.0<1;0>:ud     r2.0<1;0>:ud      r4.0<0>:ud       {I@2}
        mov (8|M8)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r11.0<2>:d    r8.0<1;1,0>:d                   
        add3 (8|M8)              r13.1<2>:ud   r16.0<1;0>:ud     r3.0<1;0>:ud      r4.0<0>:ud       {I@2}
        mov (8|M8)               r13.0<2>:d    r9.0<1;1,0>:d                   
// Load one segment's value at channel i (skipped for an empty segment).
        send.ugm (16|M0)         r46      r11     null:0  0x0            0x08200580           {A@1,$12} // wr:4+0, rd:2; load.ugm.d32.a64
L17488:
        join (16|M0)                         L22704                                
L17504:
(W)     mov (1|M0)               f1.1<1>:uw    r5.15<0;1,0>:uw                  {$8.dst}
(~f1.1) goto (16|M0)                         L17568                  L17568                
L17536:
        mov (16|M0)              r44.0<1>:ud   0x0:ud                             
        goto (16|M0)                         L17568                  L17752                
L17568:
        join (16|M0)                         L17752                                
L17584:
        add (16|M0)              r2.0<1>:d     r101.0<0;1,0>:d   r42.0<1;1,0>:d   {Compacted}
        shl (16|M0)              r6.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@1}
        addc (8|M0)              r8.0<1>:ud    r6.0<1;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,Compacted,I@1}
        shr (16|M0)              r2.0<1>:ud    r2.0<1;1,0>:ud    30:w              
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r9.0<1>:ud    r7.0<1;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn}
        sync.allrd                           null                            
        add3 (8|M0)              r11.1<2>:ud   r10.0<1;0>:ud     r2.0<1;0>:ud      r4.0<0>:ud       {I@2}
        mov (8|M8)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r11.0<2>:d    r8.0<1;1,0>:d                   
        add3 (8|M8)              r13.1<2>:ud   r16.0<1;0>:ud     r3.0<1;0>:ud      r4.0<0>:ud       {I@2}
        mov (8|M8)               r13.0<2>:d    r9.0<1;1,0>:d                   
// Load one segment's value at channel i (skipped for an empty segment).
        send.ugm (16|M0)         r44      r11     null:0  0x0            0x08200580           {A@1,$13} // wr:4+0, rd:2; load.ugm.d32.a64
L17752:
        join (16|M0)                         L22704                                
L17768:
(W)     mov (1|M0)               f1.1<1>:uw    r90.11<0;1,0>:uw                
(~f1.1) goto (16|M0)                         L17832                  L17832                
L17800:
        mov (16|M0)              r40.0<1>:ud   0x0:ud                             
        goto (16|M0)                         L17832                  L18016                
L17832:
        join (16|M0)                         L18016                                
L17848:
        add (16|M0)              r2.0<1>:d     r100.0<0;1,0>:d   r42.0<1;1,0>:d   {Compacted}
        shl (16|M0)              r6.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@1}
        addc (8|M0)              r8.0<1>:ud    r6.0<1;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,Compacted,I@1}
        shr (16|M0)              r2.0<1>:ud    r2.0<1;1,0>:ud    30:w              
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r9.0<1>:ud    r7.0<1;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn}
        sync.allrd                           null                            
        add3 (8|M0)              r11.1<2>:ud   r10.0<1;0>:ud     r2.0<1;0>:ud      r4.0<0>:ud       {I@2}
        mov (8|M8)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r11.0<2>:d    r8.0<1;1,0>:d                   
        add3 (8|M8)              r13.1<2>:ud   r16.0<1;0>:ud     r3.0<1;0>:ud      r4.0<0>:ud       {I@2}
        mov (8|M8)               r13.0<2>:d    r9.0<1;1,0>:d                   
// Load one segment's value at channel i (skipped for an empty segment).
        send.ugm (16|M0)         r40      r11     null:0  0x0            0x08200580           {A@1,$14} // wr:4+0, rd:2; load.ugm.d32.a64
L18016:
        join (16|M0)                         L22704                                
L18032:
(W)     mov (1|M0)               f1.1<1>:uw    r90.12<0;1,0>:uw                
(~f1.1) goto (16|M0)                         L18096                  L18096                
L18064:
        mov (16|M0)              r38.0<1>:ud   0x0:ud                             
        goto (16|M0)                         L18096                  L18280                
L18096:
        join (16|M0)                         L18280                                
L18112:
        add (16|M0)              r2.0<1>:d     r99.0<0;1,0>:d    r42.0<1;1,0>:d   {Compacted}
        shl (16|M0)              r6.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@1}
        addc (8|M0)              r8.0<1>:ud    r6.0<1;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,Compacted,I@1}
        shr (16|M0)              r2.0<1>:ud    r2.0<1;1,0>:ud    30:w              
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r9.0<1>:ud    r7.0<1;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn}
        sync.allrd                           null                            
        add3 (8|M0)              r11.1<2>:ud   r10.0<1;0>:ud     r2.0<1;0>:ud      r4.0<0>:ud       {I@2}
        mov (8|M8)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r11.0<2>:d    r8.0<1;1,0>:d                   
        add3 (8|M8)              r13.1<2>:ud   r16.0<1;0>:ud     r3.0<1;0>:ud      r4.0<0>:ud       {I@2}
        mov (8|M8)               r13.0<2>:d    r9.0<1;1,0>:d                   
// Load one segment's value at channel i (skipped for an empty segment).
        send.ugm (16|M0)         r38      r11     null:0  0x0            0x08200580           {A@1,$15} // wr:4+0, rd:2; load.ugm.d32.a64
L18280:
        join (16|M0)                         L22704                                
L18296:
(W)     mov (1|M0)               f1.1<1>:uw    r90.13<0;1,0>:uw                
(~f1.1) goto (16|M0)                         L18360                  L18360                
L18328:
        mov (16|M0)              r36.0<1>:ud   0x0:ud                             
        goto (16|M0)                         L18360                  L18544                
L18360:
        join (16|M0)                         L18544                                
L18376:
        add (16|M0)              r2.0<1>:d     r98.0<0;1,0>:d    r42.0<1;1,0>:d   {Compacted}
        shl (16|M0)              r6.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@1}
        addc (8|M0)              r8.0<1>:ud    r6.0<1;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,Compacted,I@1}
        shr (16|M0)              r2.0<1>:ud    r2.0<1;1,0>:ud    30:w              
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r9.0<1>:ud    r7.0<1;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn}
        sync.allrd                           null                            
        add3 (8|M0)              r11.1<2>:ud   r10.0<1;0>:ud     r2.0<1;0>:ud      r4.0<0>:ud       {I@2}
        mov (8|M8)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r11.0<2>:d    r8.0<1;1,0>:d                   
        add3 (8|M8)              r13.1<2>:ud   r16.0<1;0>:ud     r3.0<1;0>:ud      r4.0<0>:ud       {I@2}
        mov (8|M8)               r13.0<2>:d    r9.0<1;1,0>:d                   
// Load one segment's value at channel i (skipped for an empty segment).
        send.ugm (16|M0)         r36      r11     null:0  0x0            0x08200580           {A@1,$0} // wr:4+0, rd:2; load.ugm.d32.a64
L18544:
        join (16|M0)                         L22704                                
L18560:
(W)     mov (1|M0)               f1.1<1>:uw    r90.14<0;1,0>:uw                
(~f1.1) goto (16|M0)                         L18624                  L18624                
L18592:
        mov (16|M0)              r34.0<1>:ud   0x0:ud                             
        goto (16|M0)                         L18624                  L18808                
L18624:
        join (16|M0)                         L18808                                
L18640:
        add (16|M0)              r2.0<1>:d     r97.0<0;1,0>:d    r42.0<1;1,0>:d   {Compacted}
        shl (16|M0)              r6.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@1}
        addc (8|M0)              r8.0<1>:ud    r6.0<1;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,Compacted,I@1}
        shr (16|M0)              r2.0<1>:ud    r2.0<1;1,0>:ud    30:w              
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r9.0<1>:ud    r7.0<1;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn}
        sync.allrd                           null                            
        add3 (8|M0)              r11.1<2>:ud   r10.0<1;0>:ud     r2.0<1;0>:ud      r4.0<0>:ud       {I@2}
        mov (8|M8)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r11.0<2>:d    r8.0<1;1,0>:d                   
        add3 (8|M8)              r13.1<2>:ud   r16.0<1;0>:ud     r3.0<1;0>:ud      r4.0<0>:ud       {I@2}
        mov (8|M8)               r13.0<2>:d    r9.0<1;1,0>:d                   
// Load one segment's value at channel i (skipped for an empty segment).
        send.ugm (16|M0)         r34      r11     null:0  0x0            0x08200580           {A@1,$1} // wr:4+0, rd:2; load.ugm.d32.a64
L18808:
        join (16|M0)                         L22704                                
L18824:
(W)     mov (1|M0)               f1.1<1>:uw    r90.15<0;1,0>:uw                
(~f1.1) goto (16|M0)                         L18888                  L18888                
L18856:
        mov (16|M0)              r32.0<1>:ud   0x0:ud                              {$9.src}
        goto (16|M0)                         L18888                  L19072                
L18888:
        join (16|M0)                         L19072                                
L18904:
        add (16|M0)              r2.0<1>:d     r96.0<0;1,0>:d    r42.0<1;1,0>:d   {Compacted}
        shl (16|M0)              r6.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@1}
        addc (8|M0)              r8.0<1>:ud    r6.0<1;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,Compacted,I@1}
        shr (16|M0)              r2.0<1>:ud    r2.0<1;1,0>:ud    30:w              
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r9.0<1>:ud    r7.0<1;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn}
        sync.allrd                           null                            
        add3 (8|M0)              r11.1<2>:ud   r10.0<1;0>:ud     r2.0<1;0>:ud      r4.0<0>:ud       {I@2}
        mov (8|M8)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r11.0<2>:d    r8.0<1;1,0>:d                   
        add3 (8|M8)              r13.1<2>:ud   r16.0<1;0>:ud     r3.0<1;0>:ud      r4.0<0>:ud       {I@2}
        mov (8|M8)               r13.0<2>:d    r9.0<1;1,0>:d                   
// Load one segment's value at channel i (skipped for an empty segment).
        send.ugm (16|M0)         r32      r11     null:0  0x0            0x08200580           {A@1,$3} // wr:4+0, rd:2; load.ugm.d32.a64
L19072:
        join (16|M0)                         L22704                                
L19088:
(W)     mov (1|M0)               f1.1<1>:uw    r5.14<0;1,0>:uw                 
(~f1.1) goto (16|M0)                         L19152                  L19152                
L19120:
        mov (16|M0)              r30.0<1>:ud   0x0:ud                              {$9.src}
        goto (16|M0)                         L19152                  L19336                
L19152:
        join (16|M0)                         L19336                                
L19168:
        add (16|M0)              r2.0<1>:d     r95.0<0;1,0>:d    r42.0<1;1,0>:d   {Compacted}
        shl (16|M0)              r6.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@1}
        addc (8|M0)              r8.0<1>:ud    r6.0<1;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,Compacted,I@1}
        shr (16|M0)              r2.0<1>:ud    r2.0<1;1,0>:ud    30:w              
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r9.0<1>:ud    r7.0<1;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn}
        sync.allrd                           null                            
        add3 (8|M0)              r11.1<2>:ud   r10.0<1;0>:ud     r2.0<1;0>:ud      r4.0<0>:ud       {I@2}
        mov (8|M8)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r11.0<2>:d    r8.0<1;1,0>:d                   
        add3 (8|M8)              r13.1<2>:ud   r16.0<1;0>:ud     r3.0<1;0>:ud      r4.0<0>:ud       {I@2}
        mov (8|M8)               r13.0<2>:d    r9.0<1;1,0>:d                   
// Load one segment's value at channel i (skipped for an empty segment).
        send.ugm (16|M0)         r30      r11     null:0  0x0            0x08200580           {A@1,$4} // wr:4+0, rd:2; load.ugm.d32.a64
L19336:
        join (16|M0)                         L22704                                
L19352:
(W)     mov (1|M0)               f1.1<1>:uw    r5.13<0;1,0>:uw                 
(~f1.1) goto (16|M0)                         L19416                  L19416                
L19384:
        mov (16|M0)              r28.0<1>:ud   0x0:ud                             
        goto (16|M0)                         L19416                  L19600                
L19416:
        join (16|M0)                         L19600                                
L19432:
        add (16|M0)              r2.0<1>:d     r94.0<0;1,0>:d    r42.0<1;1,0>:d   {Compacted}
        shl (16|M0)              r6.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@1}
        addc (8|M0)              r8.0<1>:ud    r6.0<1;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,Compacted,I@1}
        shr (16|M0)              r2.0<1>:ud    r2.0<1;1,0>:ud    30:w              
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r9.0<1>:ud    r7.0<1;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn}
        sync.allrd                           null                            
        add3 (8|M0)              r11.1<2>:ud   r10.0<1;0>:ud     r2.0<1;0>:ud      r4.0<0>:ud       {I@2}
        mov (8|M8)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r11.0<2>:d    r8.0<1;1,0>:d                   
        add3 (8|M8)              r13.1<2>:ud   r16.0<1;0>:ud     r3.0<1;0>:ud      r4.0<0>:ud       {I@2}
        mov (8|M8)               r13.0<2>:d    r9.0<1;1,0>:d                   
// Load one segment's value at channel i (skipped for an empty segment).
        send.ugm (16|M0)         r28      r11     null:0  0x0            0x08200580           {A@1,$5} // wr:4+0, rd:2; load.ugm.d32.a64
L19600:
        join (16|M0)                         L22704                                
L19616:
(W)     mov (1|M0)               f1.1<1>:uw    r5.12<0;1,0>:uw                 
(~f1.1) goto (16|M0)                         L19680                  L19680                
L19648:
        mov (16|M0)              r26.0<1>:ud   0x0:ud                             
        goto (16|M0)                         L19680                  L19864                
L19680:
        join (16|M0)                         L19864                                
L19696:
        add (16|M0)              r2.0<1>:d     r93.0<0;1,0>:d    r42.0<1;1,0>:d   {Compacted}
        shl (16|M0)              r6.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@1}
        addc (8|M0)              r8.0<1>:ud    r6.0<1;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,Compacted,I@1}
        shr (16|M0)              r2.0<1>:ud    r2.0<1;1,0>:ud    30:w              
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r9.0<1>:ud    r7.0<1;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn}
        sync.allrd                           null                            
        add3 (8|M0)              r11.1<2>:ud   r10.0<1;0>:ud     r2.0<1;0>:ud      r4.0<0>:ud       {I@2}
        mov (8|M8)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r11.0<2>:d    r8.0<1;1,0>:d                   
        add3 (8|M8)              r13.1<2>:ud   r16.0<1;0>:ud     r3.0<1;0>:ud      r4.0<0>:ud       {I@2}
        mov (8|M8)               r13.0<2>:d    r9.0<1;1,0>:d                   
// Load one segment's value at channel i (skipped for an empty segment).
        send.ugm (16|M0)         r26      r11     null:0  0x0            0x08200580           {A@1,$6} // wr:4+0, rd:2; load.ugm.d32.a64
L19864:
        join (16|M0)                         L22704                                
L19880:
(W)     mov (1|M0)               f1.1<1>:uw    r5.11<0;1,0>:uw                 
(~f1.1) goto (16|M0)                         L19944                  L19944                
L19912:
        mov (16|M0)              r24.0<1>:ud   0x0:ud                             
        goto (16|M0)                         L19944                  L20128                
L19944:
        join (16|M0)                         L20128                                
L19960:
        add (16|M0)              r2.0<1>:d     r92.0<0;1,0>:d    r42.0<1;1,0>:d   {Compacted}
        shl (16|M0)              r6.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@1}
        addc (8|M0)              r8.0<1>:ud    r6.0<1;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,Compacted,I@1}
        shr (16|M0)              r2.0<1>:ud    r2.0<1;1,0>:ud    30:w              
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r9.0<1>:ud    r7.0<1;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn}
        sync.allrd                           null                            
        add3 (8|M0)              r11.1<2>:ud   r10.0<1;0>:ud     r2.0<1;0>:ud      r4.0<0>:ud       {I@2}
        mov (8|M8)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r11.0<2>:d    r8.0<1;1,0>:d                   
        add3 (8|M8)              r13.1<2>:ud   r16.0<1;0>:ud     r3.0<1;0>:ud      r4.0<0>:ud       {I@2}
        mov (8|M8)               r13.0<2>:d    r9.0<1;1,0>:d                   
// Load one segment's value at channel i (skipped for an empty segment).
        send.ugm (16|M0)         r24      r11     null:0  0x0            0x08200580           {A@1,$7} // wr:4+0, rd:2; load.ugm.d32.a64
L20128:
        join (16|M0)                         L22704                                
L20144:
(W)     mov (1|M0)               f1.1<1>:uw    r5.10<0;1,0>:uw                 
(~f1.1) goto (16|M0)                         L20208                  L20208                
L20176:
        mov (16|M0)              r22.0<1>:ud   0x0:ud                             
        goto (16|M0)                         L20208                  L20392                
L20208:
        join (16|M0)                         L20392                                
L20224:
        add (16|M0)              r2.0<1>:d     r91.0<0;1,0>:d    r42.0<1;1,0>:d   {Compacted}
        shl (16|M0)              r6.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@1}
        addc (8|M0)              r8.0<1>:ud    r6.0<1;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,Compacted,I@1}
        shr (16|M0)              r2.0<1>:ud    r2.0<1;1,0>:ud    30:w              
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r9.0<1>:ud    r7.0<1;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn}
        sync.allrd                           null                            
        add3 (8|M0)              r11.1<2>:ud   r10.0<1;0>:ud     r2.0<1;0>:ud      r4.0<0>:ud       {I@2}
        mov (8|M8)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r11.0<2>:d    r8.0<1;1,0>:d                   
        add3 (8|M8)              r13.1<2>:ud   r16.0<1;0>:ud     r3.0<1;0>:ud      r4.0<0>:ud       {I@2}
        mov (8|M8)               r13.0<2>:d    r9.0<1;1,0>:d                   
// Load one segment's value at channel i (skipped for an empty segment).
        send.ugm (16|M0)         r22      r11     null:0  0x0            0x08200580           {A@1,$2} // wr:4+0, rd:2; load.ugm.d32.a64
L20392:
        join (16|M0)                         L22704                                
L20408:
(W)     mov (1|M0)               f1.1<1>:uw    r5.9<0;1,0>:uw                  
(~f1.1) goto (16|M0)                         L20472                  L20472                
L20440:
        mov (16|M0)              r20.0<1>:ud   0x0:ud                             
        goto (16|M0)                         L20472                  L20656                
L20472:
        join (16|M0)                         L20656                                
L20488:
        add (16|M0)              r2.0<1>:d     r90.0<0;1,0>:d    r42.0<1;1,0>:d   {Compacted}
        shl (16|M0)              r6.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@1}
        addc (8|M0)              r8.0<1>:ud    r6.0<1;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,Compacted,I@1}
        shr (16|M0)              r2.0<1>:ud    r2.0<1;1,0>:ud    30:w              
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r9.0<1>:ud    r7.0<1;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn}
        sync.allrd                           null                            
        add3 (8|M0)              r11.1<2>:ud   r10.0<1;0>:ud     r2.0<1;0>:ud      r4.0<0>:ud       {I@2}
        mov (8|M8)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r11.0<2>:d    r8.0<1;1,0>:d                   
        add3 (8|M8)              r13.1<2>:ud   r16.0<1;0>:ud     r3.0<1;0>:ud      r4.0<0>:ud       {I@2}
        mov (8|M8)               r13.0<2>:d    r9.0<1;1,0>:d                   
// Load one segment's value at channel i (skipped for an empty segment).
        send.ugm (16|M0)         r20      r11     null:0  0x0            0x08200580           {A@1,$8} // wr:4+0, rd:2; load.ugm.d32.a64
L20656:
        join (16|M0)                         L22704                                
L20672:
(W)     mov (1|M0)               f1.1<1>:uw    r5.8<0;1,0>:uw                  
(~f1.1) goto (16|M0)                         L20736                  L20736                
L20704:
        mov (16|M0)              r18.0<1>:ud   0x0:ud                             
        goto (16|M0)                         L20736                  L20920                
L20736:
        join (16|M0)                         L20920                                
L20752:
        add (16|M0)              r2.0<1>:d     r89.0<0;1,0>:d    r42.0<1;1,0>:d   {Compacted}
        shl (16|M0)              r6.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@1}
        addc (8|M0)              r8.0<1>:ud    r6.0<1;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,Compacted,I@1}
        shr (16|M0)              r2.0<1>:ud    r2.0<1;1,0>:ud    30:w              
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r9.0<1>:ud    r7.0<1;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn}
        sync.allrd                           null                            
        add3 (8|M0)              r11.1<2>:ud   r10.0<1;0>:ud     r2.0<1;0>:ud      r4.0<0>:ud       {I@2}
        mov (8|M8)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r11.0<2>:d    r8.0<1;1,0>:d                   
        add3 (8|M8)              r13.1<2>:ud   r16.0<1;0>:ud     r3.0<1;0>:ud      r4.0<0>:ud       {I@2}
        mov (8|M8)               r13.0<2>:d    r9.0<1;1,0>:d                   
// Load one segment's value at channel i (skipped for an empty segment).
        send.ugm (16|M0)         r18      r11     null:0  0x0            0x08200580           {A@1,$10} // wr:4+0, rd:2; load.ugm.d32.a64
L20920:
        join (16|M0)                         L22704                                
// merged = part_0 * scale_0 + part_1 * scale_1 + ... over the segments below `segments`, in order.
L20936:
(W)     mov (1|M0)               f1.1<1>:uw    r90.10<0;1,0>:uw                
        mad (16|M0)              r2.0<1>:f     r88.4<0;0>:f      r74.0<1;0>:f      r88.3<0>:f       {$10.dst}
(f1.1)  mov (16|M0)              r2.0<1>:ud    0x0:ud                              {F@1}
(W)     mov (1|M0)               f1.1<1>:uw    r90.9<0;1,0>:uw                 
        sync.nop                             null                             {Compacted,$11.dst}
        mad (16|M0)              r6.0<1>:f     r2.0<1;0>:f       r72.0<1;0>:f      r88.2<0>:f       {Compacted,I@2}
(~f1.1) mov (16|M0)              r6.0<1>:ud    r2.0<1;1,0>:ud                   {F@1}
(W)     mov (1|M0)               f1.1<1>:uw    r90.8<0;1,0>:uw                 
        sync.nop                             null                             {Compacted,$12.dst}
        mad (16|M0)              r8.0<1>:f     r6.0<1;0>:f       r70.0<1;0>:f      r88.1<0>:f       {Compacted,I@2}
(~f1.1) mov (16|M0)              r8.0<1>:ud    r6.0<1;1,0>:ud                   {F@1}
(W)     mov (1|M0)               f1.1<1>:uw    r90.7<0;1,0>:uw                 
        sync.nop                             null                             {Compacted,$13.dst}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$14,$15)                
        mad (16|M0)              r10.0<1>:f    r8.0<1;0>:f       r68.0<1;0>:f      r88.0<0>:f       {Compacted,I@2}
(~f1.1) mov (16|M0)              r10.0<1>:ud   r8.0<1;1,0>:ud                   {F@1}
(W)     mov (1|M0)               f1.1<1>:uw    r88.10<0;1,0>:uw                
        sync.nop                             null                             {Compacted,$14.dst}
        mad (16|M0)              r12.0<1>:f    r10.0<1;0>:f      r66.0<1;0>:f      r87.7<0>:f       {Compacted,I@2}
(~f1.1) mov (16|M0)              r12.0<1>:ud   r10.0<1;1,0>:ud                  {F@1}
(W)     mov (1|M0)               f1.1<1>:uw    r88.11<0;1,0>:uw                
        sync.nop                             null                             {Compacted,$15.dst}
        mad (16|M0)              r14.0<1>:f    r12.0<1;0>:f      r64.0<1;0>:f      r87.6<0>:f       {Compacted,I@2}
(~f1.1) mov (16|M0)              r14.0<1>:ud   r12.0<1;1,0>:ud                  {F@1}
(W)     mov (1|M0)               f1.1<1>:uw    r88.12<0;1,0>:uw                
        sync.nop                             null                             {Compacted,$0.dst}
        mad (16|M0)              r2.0<1>:f     r14.0<1;0>:f      r82.0<1;0>:f      r87.5<0>:f       {Compacted,I@2}
(~f1.1) mov (16|M0)              r2.0<1>:ud    r14.0<1;1,0>:ud                  {F@1}
(W)     mov (1|M0)               f1.1<1>:uw    r88.13<0;1,0>:uw                
        sync.nop                             null                             {Compacted,$1.dst}
        mad (16|M0)              r6.0<1>:f     r2.0<1;0>:f       r80.0<1;0>:f      r87.4<0>:f       {Compacted,I@2}
(~f1.1) mov (16|M0)              r6.0<1>:ud    r2.0<1;1,0>:ud                   {F@1}
(W)     mov (1|M0)               f1.1<1>:uw    r88.14<0;1,0>:uw                
        sync.nop                             null                             {Compacted,$3.dst}
        mad (16|M0)              r8.0<1>:f     r6.0<1;0>:f       r78.0<1;0>:f      r87.3<0>:f       {Compacted,I@2}
(~f1.1) mov (16|M0)              r8.0<1>:ud    r6.0<1;1,0>:ud                   {F@1}
(W)     mov (1|M0)               f1.1<1>:uw    r88.15<0;1,0>:uw                
        sync.nop                             null                             {Compacted,$4.dst}
        mad (16|M0)              r10.0<1>:f    r8.0<1;0>:f       r76.0<1;0>:f      r87.2<0>:f       {Compacted,I@2}
(~f1.1) mov (16|M0)              r10.0<1>:ud   r8.0<1;1,0>:ud                   {F@1}
(W)     mov (1|M0)               f1.1<1>:uw    r89.2<0;1,0>:uw                 
        sync.nop                             null                             {Compacted,$5.dst}
        mad (16|M0)              r12.0<1>:f    r10.0<1;0>:f      r62.0<1;0>:f      r87.1<0>:f       {Compacted,I@2}
(~f1.1) mov (16|M0)              r12.0<1>:ud   r10.0<1;1,0>:ud                  {F@1}
(W)     mov (1|M0)               f1.1<1>:uw    r89.3<0;1,0>:uw                 
        sync.nop                             null                             {Compacted,$6.dst}
        mad (16|M0)              r14.0<1>:f    r12.0<1;0>:f      r60.0<1;0>:f      r87.0<0>:f       {Compacted,I@2}
(~f1.1) mov (16|M0)              r14.0<1>:ud   r12.0<1;1,0>:ud                  {F@1}
(W)     mov (1|M0)               f1.1<1>:uw    r89.4<0;1,0>:uw                 
        sync.nop                             null                             {Compacted,$7.dst}
        mad (16|M0)              r2.0<1>:f     r14.0<1;0>:f      r58.0<1;0>:f      r86.7<0>:f       {Compacted,I@2}
(~f1.1) mov (16|M0)              r2.0<1>:f     r14.0<1;1,0>:f                  
(W)     mov (1|M0)               f1.1<1>:uw    r89.5<0;1,0>:uw                  {F@1}
        mad (16|M0)              r6.0<1>:f     r2.0<1;0>:f       r56.0<1;0>:f      r86.6<0>:f       {Compacted,$2.dst}
(~f1.1) mov (16|M0)              r6.0<1>:f     r2.0<1;1,0>:f                   
(W)     mov (1|M0)               f1.1<1>:uw    r89.6<0;1,0>:uw                  {F@1}
        mad (16|M0)              r8.0<1>:f     r6.0<1;0>:f       r54.0<1;0>:f      r86.5<0>:f       {Compacted,$8.dst}
(~f1.1) mov (16|M0)              r8.0<1>:f     r6.0<1;1,0>:f                   
(W)     mov (1|M0)               f1.1<1>:uw    r89.7<0;1,0>:uw                  {F@1}
        mad (16|M0)              r10.0<1>:f    r8.0<1;0>:f       r52.0<1;0>:f      r86.4<0>:f       {Compacted,$9.dst}
(~f1.1) mov (16|M0)              r10.0<1>:f    r8.0<1;1,0>:f                   
(W)     mov (1|M0)               f1.1<1>:uw    r89.8<0;1,0>:uw                  {F@1}
        mad (16|M0)              r12.0<1>:f    r10.0<1;0>:f      r50.0<1;0>:f      r86.3<0>:f       {Compacted}
(~f1.1) mov (16|M0)              r12.0<1>:f    r10.0<1;1,0>:f                  
(W)     mov (1|M0)               f1.1<1>:uw    r89.9<0;1,0>:uw                  {F@1}
        mad (16|M0)              r14.0<1>:f    r12.0<1;0>:f      r48.0<1;0>:f      r86.2<0>:f       {Compacted}
(~f1.1) mov (16|M0)              r14.0<1>:f    r12.0<1;1,0>:f                  
(W)     mov (1|M0)               f1.1<1>:uw    r89.10<0;1,0>:uw                 {F@1}
        mad (16|M0)              r2.0<1>:f     r14.0<1;0>:f      r46.0<1;0>:f      r86.1<0>:f       {Compacted}
(~f1.1) mov (16|M0)              r2.0<1>:f     r14.0<1;1,0>:f                  
(W)     mov (1|M0)               f1.1<1>:uw    r89.11<0;1,0>:uw                 {F@1}
        mad (16|M0)              r6.0<1>:f     r2.0<1;0>:f       r44.0<1;0>:f      r86.0<0>:f       {Compacted}
(~f1.1) mov (16|M0)              r6.0<1>:f     r2.0<1;1,0>:f                   
(W)     mov (1|M0)               f1.1<1>:uw    r89.12<0;1,0>:uw                 {F@1}
        mad (16|M0)              r8.0<1>:f     r6.0<1;0>:f       r40.0<1;0>:f      r85.7<0>:f       {Compacted}
(~f1.1) mov (16|M0)              r8.0<1>:f     r6.0<1;1,0>:f                   
(W)     mov (1|M0)               f1.1<1>:uw    r89.13<0;1,0>:uw                 {F@1}
        mad (16|M0)              r10.0<1>:f    r8.0<1;0>:f       r38.0<1;0>:f      r85.6<0>:f       {Compacted}
(~f1.1) mov (16|M0)              r10.0<1>:f    r8.0<1;1,0>:f                   
(W)     mov (1|M0)               f1.1<1>:uw    r89.14<0;1,0>:uw                 {F@1}
        mad (16|M0)              r12.0<1>:f    r10.0<1;0>:f      r36.0<1;0>:f      r85.5<0>:f       {Compacted}
(~f1.1) mov (16|M0)              r12.0<1>:f    r10.0<1;1,0>:f                  
(W)     mov (1|M0)               f1.1<1>:uw    r89.15<0;1,0>:uw                 {F@1}
        mad (16|M0)              r14.0<1>:f    r12.0<1;0>:f      r34.0<1;0>:f      r85.4<0>:f       {Compacted}
(~f1.1) mov (16|M0)              r14.0<1>:f    r12.0<1;1,0>:f                  
(W)     mov (1|M0)               f1.1<1>:uw    r90.2<0;1,0>:uw                  {F@1}
        mad (16|M0)              r2.0<1>:f     r14.0<1;0>:f      r32.0<1;0>:f      r85.3<0>:f       {Compacted}
(~f1.1) mov (16|M0)              r2.0<1>:f     r14.0<1;1,0>:f                  
(W)     mov (1|M0)               f1.1<1>:uw    r90.3<0;1,0>:uw                  {F@1}
        mad (16|M0)              r6.0<1>:f     r2.0<1;0>:f       r30.0<1;0>:f      r85.2<0>:f       {Compacted}
(~f1.1) mov (16|M0)              r6.0<1>:f     r2.0<1;1,0>:f                   
(W)     mov (1|M0)               f1.1<1>:uw    r90.4<0;1,0>:uw                  {F@1}
        mad (16|M0)              r8.0<1>:f     r6.0<1;0>:f       r28.0<1;0>:f      r85.1<0>:f       {Compacted}
(~f1.1) mov (16|M0)              r8.0<1>:f     r6.0<1;1,0>:f                   
(W)     mov (1|M0)               f1.1<1>:uw    r90.5<0;1,0>:uw                  {F@1}
        mad (16|M0)              r10.0<1>:f    r8.0<1;0>:f       r26.0<1;0>:f      r85.0<0>:f       {Compacted}
(~f1.1) mov (16|M0)              r10.0<1>:f    r8.0<1;1,0>:f                   
(W)     mov (1|M0)               f1.1<1>:uw    r90.6<0;1,0>:uw                  {F@1}
        mad (16|M0)              r12.0<1>:f    r10.0<1;0>:f      r24.0<1;0>:f      r4.7<0>:f        {Compacted}
(~f1.1) mov (16|M0)              r12.0<1>:f    r10.0<1;1,0>:f                  
        mad (16|M0)              r14.0<1>:f    r12.0<1;0>:f      r22.0<1;0>:f      r4.5<0>:f        {Compacted,F@1}
(~f1.0) mov (16|M0)              r14.0<1>:f    r12.0<1;1,0>:f                  
        mad (16|M0)              r2.0<1>:f     r14.0<1;0>:f      r20.0<1;0>:f      r5.2<0>:f        {Compacted,F@1}
(~f0.1) mov (16|M0)              r2.0<1>:f     r14.0<1;1,0>:f                  
        sync.nop                             null                             {Compacted,$10.dst}
        mad (16|M0)              r16.0<1>:f    r2.0<1;0>:f       r18.0<1;0>:f      r5.0<0>:f        {Compacted,F@1}
        add (16|M0)              r18.0<1>:d    r122.0<0;1,0>:d   r42.0<1;1,0>:d   {Compacted,F@1}
        shl (16|M0)              r20.0<1>:d    r18.0<1;1,0>:d    2:w               {Compacted,I@1}
        addc (8|M0)              r8.0<1>:ud    r20.0<1;1,0>:ud   r4.1<0;1,0>:ud   {AccWrEn,Compacted,I@1}
        shr (16|M0)              r18.0<1>:ud   r18.0<1;1,0>:ud   30:w              
        mov (8|M0)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r9.0<1>:ud    r21.0<1;1,0>:ud   r4.1<0;1,0>:ud   {AccWrEn}
        add3 (8|M0)              r23.1<2>:ud   r22.0<1;0>:ud     r18.0<1;0>:ud     r4.3<0>:ud       {I@2}
        mov (8|M8)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r23.0<2>:d    r8.0<1;1,0>:d                   
        add3 (8|M8)              r25.1<2>:ud   r10.0<1;0>:ud     r19.0<1;0>:ud     r4.3<0>:ud       {I@2}
        mov (8|M8)               r25.0<2>:d    r9.0<1;1,0>:d                   
(f0.0)  sel (16|M0)              r6.0<1>:f     r16.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted}
// Load the gate qg[query][width + i].
        send.ugm (16|M0)         r2       r23     null:0  0x0            0x08200580           {A@1,$11} // wr:4+0, rd:2; load.ugm.d32.a64
        add (16|M0)              r20.0<1>:d    r121.0<0;1,0>:d   r42.0<1;1,0>:d   {Compacted}
        shl (16|M0)              r28.0<1>:d    r20.0<1;1,0>:d    2:w               {Compacted,I@1}
        addc (8|M0)              r10.0<1>:ud   r28.0<1;1,0>:ud   r4.2<0;1,0>:ud   {AccWrEn,Compacted,I@1}
        add (16|M0)              r42.0<1>:d    r42.0<1;1,0>:d    128:w               {Compacted}
        mov (8|M0)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r29.0<1;1,0>:ud   r4.2<0;1,0>:ud   {AccWrEn}
// y = merged * rcp(sum) * rcp(1 + exp2(-g * log2 e)).
        mul (16|M0)              acc2.0<1>:f   r6.0<1;1,0>:f     r5.3<0;1,0>:f    {Compacted}
        shr (16|M0)              r20.0<1>:ud   r20.0<1;1,0>:ud   30:w              
        cmp (16|M0)   (lt)f1.1   null<1>:d     r42.0<1;1,0>:ud   r5.1<0;1,0>:ud   {I@4}
        mov (8|M8)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,F@1}
        add3 (8|M0)              r30.1<2>:ud   r18.0<1;0>:ud     r20.0<1;0>:ud     r4.4<0>:ud       {I@3}
        add3 (8|M8)              r32.1<2>:ud   r6.0<1;0>:ud      r21.0<1;0>:ud     r4.4<0>:ud       {I@2}
        mov (8|M0)               r30.0<2>:d    r10.0<1;1,0>:d                  
        mov (8|M8)               r32.0<2>:d    r11.0<1;1,0>:d                  
        mul (16|M0)              r2.0<1>:f     r2.0<1;1,0>:f     -1.442695e+00:f               {$11.dst}
        math.exp (16|M0)         r14.0<1>:f    r2.0<1;1,0>:f                    {@1,$12}
        add (16|M0)              r14.0<1>:f    r14.0<1;1,0>:f    1.0:f               {Compacted,$12.dst}
        math.inv (16|M0)         r14.0<1>:f    r14.0<1;1,0>:f                   {@1,$13}
        mul (16|M0)              r16.0<1>:f    acc2.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted,$13.dst}
// Store y[query][i].
        send.ugm (16|M0)         null     r30     r16:2   0x0            0x08000584           {A@1,$9} // wr:4+2, rd:0; store.ugm.d32.a64
// Next 128 channels.
(f1.1)  goto.b (16|M0)                       L22704                  L12512                
L22704:
        join (16|M0)                         L22720                                
L22720:
(W)     mov (8|M0)               r127.0<1>:f   r84.0<1;1,0>:f                   {Compacted,$2.src}
// End of thread.
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L22744:
(W)     mov (16|M0)              null<1>:ud    0x7BE6E0FD:ud                             
(W)     mov (16|M0)              null<1>:ud    0x57CD3E5A:ud                             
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
