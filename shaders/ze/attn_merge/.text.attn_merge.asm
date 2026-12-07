// attn_merge(partials, qg, y, step, heads, width, segments): joins up to 32 key segments of one (query head,
// token) and gates them: y = sum_s(part_s * exp(peak_s - best)) / sum_s(total_s * exp(peak_s - best)) * sigmoid(gate).
// Grid (heads, tokens), SIMD16 on SIMD8 hardware, stateless 64-bit addressing. Baseline ../attn_merge.cl.
// All 32 segments' loads are issued together (past the last segment they repeat it and are skipped);
// the folds over the segments keep their order.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     and (1|M0)               r127.0<1>:uw  r0.4<0;1,0>:uw    0xFF:uw             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x20:ud              {I@2}
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     mad (1|M0)               r127.2<1>:ud  r127.2<0;0>:ud    r127.0<0;0>:uw    0x60:uw              {I@1}
(W)     mov (8|M0)               r4.0<1>:ud    r1.0<1;1,0>:ud                  
// Prologue block reads: local ids, then the arguments and work-group sizes.
(W)     send.dc0 (8|M0)          r1       r127    null:0  0x0            0x022843FD           {A@1,$0} // wr:1h+0, rd:2; oword aligned block read x4
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x40:uw              {$0.src}
(W)     send.dc0 (8|M0)          r3       r127    null:0  0x0            0x021842FD           {A@1,$1} // wr:1h+0, rd:1; oword aligned block read x2
        nop                    
        nop                    
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                              {$1.src}
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r5       r127    null:0  0x0            0x021842FD           {A@1,$2} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r60.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$1.dst}
(W)     addc (1|M0)              r3.0<1>:ud    r4.6<0;1,0>:ud    0x4:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$0.dst}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r2.0<0;1,0>:ud    r4.7<0;1,0>:ud   {I@1}
// Load step[1], the token count; a group past it exits.
(W)     send.ugm (1|M0)          r2       r6      null:0  0x0            0x02108580           {A@1,$3} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     cmp (16|M0)   (lt)f0.1   null<1>:d     r60.6<0;1,0>:ud   r2.0<0;1,0>:ud   {$3.dst}
(~f0.1) goto (16|M0)                         L18968                  L18968                
L400:
(W)     mul (1|M0)               acc0.0<1>:d   r60.6<0;1,0>:d    r5.0<0;1,0>:uw   {Compacted,$2.dst}
(W)     mach (1|M0)              r5.0<1>:d     r60.6<0;1,0>:d    r5.0<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r2.1<1>:d     r5.1<0;1,0>:d     2:w               {Compacted}
(W)     add (1|M0)               r4.7<1>:d     r5.0<0;1,0>:d     r60.1<0;1,0>:d   {I@2}
(W)     mov (1|M0)               r4.6<1>:d     r4.0<0;1,0>:d                   
(W)     mul (1|M0)               acc0.0<1>:d   r4.7<0;1,0>:d     r5.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r2.0<1>:d     r4.7<0;1,0>:d     r5.2<0;1,0>:d   
(W)     add (1|M0)               r2.2<1>:d     r5.2<0;1,0>:d     -1:w              
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r2.2<0;1,0>:uw   {Compacted,I@2}
(W)     mach (1|M0)              r115.0<1>:d   r2.0<0;1,0>:d     r2.1<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               r4.0<1>:d     r4.1<0;1,0>:d                   
(W)     add (1|M0)               r2.3<1>:d     r115.0<0;1,0>:d   r5.1<0;1,0>:d    {I@2}
(W)     shl (1|M0)               r2.4<1>:d     r2.3<0;1,0>:d     2:w               {I@1}
(W)     shr (1|M0)               r2.3<1>:ud    r2.3<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r38.0<1>:ud   r2.4<0;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r9.6<1>:ud    r5.0<0;0>:ud      r2.3<0;0>:ud      r4.0<0>:ud       {I@1}
(W)     cmp (1|M0)    (ne)f1.0   r2.3<1>:d     r2.2<0;1,0>:d     0:w              
(W)     add3 (1|M0)              r2.3<1>:d     r2.0<0;0>:d       -r2.3<0;0>:d      0:w               {I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r2.3<0;1,0>:d     r2.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r114.0<1>:d   r2.3<0;1,0>:d     r2.1<0;1,0>:d   
(W)     add (1|M0)               r2.3<1>:d     r114.0<0;1,0>:d   r5.1<0;1,0>:d    {I@1}
(W)     shl (1|M0)               r2.4<1>:d     r2.3<0;1,0>:d     2:w               {I@1}
(W)     shr (1|M0)               r2.3<1>:ud    r2.3<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r37.0<1>:ud   r2.4<0;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r9.5<1>:ud    r5.0<0;0>:ud      r2.3<0;0>:ud      r4.0<0>:ud       {I@1}
(W)     sel (1|M0)    (lt)f0.0   r2.3<1>:ud    r2.2<0;1,0>:ud    0x2:uw             
(W)     add (1|M0)               r2.3<1>:d     r2.0<0;1,0>:d     r2.3<0;1,0>:d    {I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r2.3<0;1,0>:d     r2.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r113.0<1>:d   r2.3<0;1,0>:d     r2.1<0;1,0>:d   
(W)     add (1|M0)               r2.3<1>:d     r113.0<0;1,0>:d   r5.1<0;1,0>:d    {I@1}
(W)     shl (1|M0)               r2.4<1>:d     r2.3<0;1,0>:d     2:w               {I@1}
(W)     shr (1|M0)               r2.3<1>:ud    r2.3<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r36.0<1>:ud   r2.4<0;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r9.4<1>:ud    r5.0<0;0>:ud      r2.3<0;0>:ud      r4.0<0>:ud       {I@1}
(W)     sel (1|M0)    (lt)f0.0   r2.3<1>:ud    r2.2<0;1,0>:ud    0x3:uw             
(W)     add (1|M0)               r2.3<1>:d     r2.0<0;1,0>:d     r2.3<0;1,0>:d    {I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r2.3<0;1,0>:d     r2.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r112.0<1>:d   r2.3<0;1,0>:d     r2.1<0;1,0>:d   
(W)     add (1|M0)               r2.3<1>:d     r112.0<0;1,0>:d   r5.1<0;1,0>:d    {I@1}
(W)     shl (1|M0)               r2.4<1>:d     r2.3<0;1,0>:d     2:w               {I@1}
(W)     shr (1|M0)               r2.3<1>:ud    r2.3<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r35.0<1>:ud   r2.4<0;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r9.3<1>:ud    r5.0<0;0>:ud      r2.3<0;0>:ud      r4.0<0>:ud       {I@1}
(W)     sel (1|M0)    (lt)f0.0   r2.3<1>:ud    r2.2<0;1,0>:ud    0x4:uw             
(W)     add (1|M0)               r2.3<1>:d     r2.0<0;1,0>:d     r2.3<0;1,0>:d    {I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r2.3<0;1,0>:d     r2.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r111.0<1>:d   r2.3<0;1,0>:d     r2.1<0;1,0>:d   
(W)     add (1|M0)               r2.3<1>:d     r111.0<0;1,0>:d   r5.1<0;1,0>:d    {I@1}
(W)     shl (1|M0)               r2.4<1>:d     r2.3<0;1,0>:d     2:w               {I@1}
(W)     shr (1|M0)               r2.3<1>:ud    r2.3<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r34.0<1>:ud   r2.4<0;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r9.2<1>:ud    r5.0<0;0>:ud      r2.3<0;0>:ud      r4.0<0>:ud       {I@1}
(W)     sel (1|M0)    (lt)f0.0   r2.3<1>:ud    r2.2<0;1,0>:ud    0x5:uw             
(W)     add (1|M0)               r2.3<1>:d     r2.0<0;1,0>:d     r2.3<0;1,0>:d    {I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r2.3<0;1,0>:d     r2.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r110.0<1>:d   r2.3<0;1,0>:d     r2.1<0;1,0>:d   
(W)     add (1|M0)               r2.3<1>:d     r110.0<0;1,0>:d   r5.1<0;1,0>:d    {I@1}
(W)     shl (1|M0)               r2.4<1>:d     r2.3<0;1,0>:d     2:w               {I@1}
(W)     shr (1|M0)               r2.3<1>:ud    r2.3<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r33.0<1>:ud   r2.4<0;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r9.1<1>:ud    r5.0<0;0>:ud      r2.3<0;0>:ud      r4.0<0>:ud       {I@1}
(W)     sel (1|M0)    (lt)f0.0   r2.3<1>:ud    r2.2<0;1,0>:ud    0x6:uw             
(W)     add (1|M0)               r2.3<1>:d     r2.0<0;1,0>:d     r2.3<0;1,0>:d    {I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r2.3<0;1,0>:d     r2.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r109.0<1>:d   r2.3<0;1,0>:d     r2.1<0;1,0>:d   
(W)     add (1|M0)               r2.3<1>:d     r109.0<0;1,0>:d   r5.1<0;1,0>:d    {I@1}
(W)     shl (1|M0)               r2.4<1>:d     r2.3<0;1,0>:d     2:w               {I@1}
(W)     shr (1|M0)               r2.3<1>:ud    r2.3<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r32.0<1>:ud   r2.4<0;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r8.7<1>:ud    r5.0<0;0>:ud      r2.3<0;0>:ud      r4.0<0>:ud       {I@1}
(W)     sel (1|M0)    (lt)f0.0   r2.3<1>:ud    r2.2<0;1,0>:ud    0x7:uw             
(W)     add (1|M0)               r2.3<1>:d     r2.0<0;1,0>:d     r2.3<0;1,0>:d    {I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r2.3<0;1,0>:d     r2.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r108.0<1>:d   r2.3<0;1,0>:d     r2.1<0;1,0>:d   
(W)     add (1|M0)               r2.3<1>:d     r108.0<0;1,0>:d   r5.1<0;1,0>:d    {I@1}
(W)     shl (1|M0)               r2.4<1>:d     r2.3<0;1,0>:d     2:w               {I@1}
(W)     shr (1|M0)               r2.3<1>:ud    r2.3<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r31.0<1>:ud   r2.4<0;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r8.6<1>:ud    r5.0<0;0>:ud      r2.3<0;0>:ud      r4.0<0>:ud       {I@1}
(W)     sel (1|M0)    (lt)f0.0   r2.3<1>:ud    r2.2<0;1,0>:ud    0x8:uw             
(W)     add (1|M0)               r2.3<1>:d     r2.0<0;1,0>:d     r2.3<0;1,0>:d    {I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r2.3<0;1,0>:d     r2.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r107.0<1>:d   r2.3<0;1,0>:d     r2.1<0;1,0>:d   
(W)     add (1|M0)               r2.3<1>:d     r107.0<0;1,0>:d   r5.1<0;1,0>:d    {I@1}
(W)     shl (1|M0)               r2.4<1>:d     r2.3<0;1,0>:d     2:w               {I@1}
(W)     shr (1|M0)               r2.3<1>:ud    r2.3<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r30.0<1>:ud   r2.4<0;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r8.5<1>:ud    r5.0<0;0>:ud      r2.3<0;0>:ud      r4.0<0>:ud       {I@1}
(W)     sel (1|M0)    (lt)f0.0   r2.3<1>:ud    r2.2<0;1,0>:ud    0x9:uw             
(W)     add (1|M0)               r2.3<1>:d     r2.0<0;1,0>:d     r2.3<0;1,0>:d    {I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r2.3<0;1,0>:d     r2.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r106.0<1>:d   r2.3<0;1,0>:d     r2.1<0;1,0>:d   
(W)     add (1|M0)               r2.3<1>:d     r106.0<0;1,0>:d   r5.1<0;1,0>:d    {I@1}
(W)     shl (1|M0)               r2.4<1>:d     r2.3<0;1,0>:d     2:w               {I@1}
(W)     shr (1|M0)               r2.3<1>:ud    r2.3<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r29.0<1>:ud   r2.4<0;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r8.4<1>:ud    r5.0<0;0>:ud      r2.3<0;0>:ud      r4.0<0>:ud       {I@1}
(W)     sel (1|M0)    (lt)f0.0   r2.3<1>:ud    r2.2<0;1,0>:ud    0xA:uw             
(W)     add (1|M0)               r2.3<1>:d     r2.0<0;1,0>:d     r2.3<0;1,0>:d    {I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r2.3<0;1,0>:d     r2.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r105.0<1>:d   r2.3<0;1,0>:d     r2.1<0;1,0>:d   
(W)     add (1|M0)               r2.3<1>:d     r105.0<0;1,0>:d   r5.1<0;1,0>:d    {I@1}
(W)     shl (1|M0)               r2.4<1>:d     r2.3<0;1,0>:d     2:w               {I@1}
(W)     shr (1|M0)               r2.3<1>:ud    r2.3<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r28.0<1>:ud   r2.4<0;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r8.3<1>:ud    r5.0<0;0>:ud      r2.3<0;0>:ud      r4.0<0>:ud       {I@1}
(W)     sel (1|M0)    (lt)f0.0   r2.3<1>:ud    r2.2<0;1,0>:ud    0xB:uw             
(W)     add (1|M0)               r2.3<1>:d     r2.0<0;1,0>:d     r2.3<0;1,0>:d    {I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r2.3<0;1,0>:d     r2.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r104.0<1>:d   r2.3<0;1,0>:d     r2.1<0;1,0>:d   
(W)     add (1|M0)               r2.3<1>:d     r104.0<0;1,0>:d   r5.1<0;1,0>:d    {I@1}
(W)     shl (1|M0)               r2.4<1>:d     r2.3<0;1,0>:d     2:w               {I@1}
(W)     shr (1|M0)               r2.3<1>:ud    r2.3<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r27.0<1>:ud   r2.4<0;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r8.2<1>:ud    r5.0<0;0>:ud      r2.3<0;0>:ud      r4.0<0>:ud       {I@1}
(W)     sel (1|M0)    (lt)f0.0   r2.3<1>:ud    r2.2<0;1,0>:ud    0xC:uw             
(W)     add (1|M0)               r2.3<1>:d     r2.0<0;1,0>:d     r2.3<0;1,0>:d    {I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r2.3<0;1,0>:d     r2.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r103.0<1>:d   r2.3<0;1,0>:d     r2.1<0;1,0>:d   
(W)     add (1|M0)               r2.3<1>:d     r103.0<0;1,0>:d   r5.1<0;1,0>:d    {I@1}
(W)     shl (1|M0)               r2.4<1>:d     r2.3<0;1,0>:d     2:w               {I@1}
(W)     shr (1|M0)               r2.3<1>:ud    r2.3<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r26.0<1>:ud   r2.4<0;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r8.1<1>:ud    r5.0<0;0>:ud      r2.3<0;0>:ud      r4.0<0>:ud       {I@1}
(W)     sel (1|M0)    (lt)f0.0   r2.3<1>:ud    r2.2<0;1,0>:ud    0xD:uw             
(W)     add (1|M0)               r2.3<1>:d     r2.0<0;1,0>:d     r2.3<0;1,0>:d    {I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r2.3<0;1,0>:d     r2.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r102.0<1>:d   r2.3<0;1,0>:d     r2.1<0;1,0>:d   
(W)     add (1|M0)               r2.3<1>:d     r102.0<0;1,0>:d   r5.1<0;1,0>:d    {I@1}
(W)     shl (1|M0)               r2.4<1>:d     r2.3<0;1,0>:d     2:w               {I@1}
(W)     shr (1|M0)               r2.3<1>:ud    r2.3<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r25.0<1>:ud   r2.4<0;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r5.7<1>:ud    r5.0<0;0>:ud      r2.3<0;0>:ud      r4.0<0>:ud       {I@1}
(W)     sel (1|M0)    (lt)f0.0   r2.3<1>:ud    r2.2<0;1,0>:ud    0xE:uw             
(W)     add (1|M0)               r2.3<1>:d     r2.0<0;1,0>:d     r2.3<0;1,0>:d    {I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r2.3<0;1,0>:d     r2.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r101.0<1>:d   r2.3<0;1,0>:d     r2.1<0;1,0>:d   
(W)     add (1|M0)               r2.3<1>:d     r101.0<0;1,0>:d   r5.1<0;1,0>:d    {I@1}
(W)     shl (1|M0)               r2.4<1>:d     r2.3<0;1,0>:d     2:w               {I@1}
(W)     shr (1|M0)               r2.3<1>:ud    r2.3<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r24.0<1>:ud   r2.4<0;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r5.5<1>:ud    r9.0<0;0>:ud      r2.3<0;0>:ud      r4.0<0>:ud       {I@1}
(W)     sel (1|M0)    (lt)f0.0   r2.3<1>:ud    r2.2<0;1,0>:ud    0xF:uw             
(W)     add (1|M0)               r2.3<1>:d     r2.0<0;1,0>:d     r2.3<0;1,0>:d    {I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r2.3<0;1,0>:d     r2.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r100.0<1>:d   r2.3<0;1,0>:d     r2.1<0;1,0>:d   
(W)     add (1|M0)               r2.3<1>:d     r100.0<0;1,0>:d   r5.1<0;1,0>:d    {I@1}
(W)     shl (1|M0)               r2.4<1>:d     r2.3<0;1,0>:d     2:w               {I@1}
(W)     shr (1|M0)               r2.3<1>:ud    r2.3<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r23.0<1>:ud   r2.4<0;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r7.7<1>:ud    r9.0<0;0>:ud      r2.3<0;0>:ud      r4.0<0>:ud       {I@1}
(W)     sel (1|M0)    (lt)f0.0   r2.3<1>:ud    r2.2<0;1,0>:ud    0x10:uw             
(W)     add (1|M0)               r2.3<1>:d     r2.0<0;1,0>:d     r2.3<0;1,0>:d    {I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r2.3<0;1,0>:d     r2.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r99.0<1>:d    r2.3<0;1,0>:d     r2.1<0;1,0>:d   
(W)     add (1|M0)               r2.3<1>:d     r99.0<0;1,0>:d    r5.1<0;1,0>:d    {I@1}
(W)     shl (1|M0)               r2.4<1>:d     r2.3<0;1,0>:d     2:w               {I@1}
(W)     shr (1|M0)               r2.3<1>:ud    r2.3<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r22.0<1>:ud   r2.4<0;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r7.6<1>:ud    r9.0<0;0>:ud      r2.3<0;0>:ud      r4.0<0>:ud       {I@1}
(W)     sel (1|M0)    (lt)f0.0   r2.3<1>:ud    r2.2<0;1,0>:ud    0x11:uw             
(W)     add (1|M0)               r2.3<1>:d     r2.0<0;1,0>:d     r2.3<0;1,0>:d    {I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r2.3<0;1,0>:d     r2.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r98.0<1>:d    r2.3<0;1,0>:d     r2.1<0;1,0>:d   
(W)     add (1|M0)               r2.3<1>:d     r98.0<0;1,0>:d    r5.1<0;1,0>:d    {I@1}
(W)     shl (1|M0)               r2.4<1>:d     r2.3<0;1,0>:d     2:w               {I@1}
(W)     shr (1|M0)               r2.3<1>:ud    r2.3<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r21.0<1>:ud   r2.4<0;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r7.5<1>:ud    r9.0<0;0>:ud      r2.3<0;0>:ud      r4.0<0>:ud       {I@1}
(W)     sel (1|M0)    (lt)f0.0   r2.3<1>:ud    r2.2<0;1,0>:ud    0x12:uw             
(W)     add (1|M0)               r2.3<1>:d     r2.0<0;1,0>:d     r2.3<0;1,0>:d    {I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r2.3<0;1,0>:d     r2.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r97.0<1>:d    r2.3<0;1,0>:d     r2.1<0;1,0>:d   
(W)     add (1|M0)               r2.3<1>:d     r97.0<0;1,0>:d    r5.1<0;1,0>:d    {I@1}
(W)     shl (1|M0)               r2.4<1>:d     r2.3<0;1,0>:d     2:w               {I@1}
(W)     shr (1|M0)               r2.3<1>:ud    r2.3<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r20.0<1>:ud   r2.4<0;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r7.4<1>:ud    r9.0<0;0>:ud      r2.3<0;0>:ud      r4.0<0>:ud       {I@1}
(W)     sel (1|M0)    (lt)f0.0   r2.3<1>:ud    r2.2<0;1,0>:ud    0x13:uw             
(W)     add (1|M0)               r2.3<1>:d     r2.0<0;1,0>:d     r2.3<0;1,0>:d    {I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r2.3<0;1,0>:d     r2.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r96.0<1>:d    r2.3<0;1,0>:d     r2.1<0;1,0>:d   
(W)     add (1|M0)               r2.3<1>:d     r96.0<0;1,0>:d    r5.1<0;1,0>:d    {I@1}
(W)     shl (1|M0)               r2.4<1>:d     r2.3<0;1,0>:d     2:w               {I@1}
(W)     shr (1|M0)               r2.3<1>:ud    r2.3<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r19.0<1>:ud   r2.4<0;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r7.3<1>:ud    r9.0<0;0>:ud      r2.3<0;0>:ud      r4.0<0>:ud       {I@1}
(W)     sel (1|M0)    (lt)f0.0   r2.3<1>:ud    r2.2<0;1,0>:ud    0x14:uw             
(W)     add (1|M0)               r2.3<1>:d     r2.0<0;1,0>:d     r2.3<0;1,0>:d    {I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r2.3<0;1,0>:d     r2.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r95.0<1>:d    r2.3<0;1,0>:d     r2.1<0;1,0>:d   
(W)     add (1|M0)               r2.3<1>:d     r95.0<0;1,0>:d    r5.1<0;1,0>:d    {I@1}
(W)     shl (1|M0)               r2.4<1>:d     r2.3<0;1,0>:d     2:w               {I@1}
(W)     shr (1|M0)               r2.3<1>:ud    r2.3<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r18.0<1>:ud   r2.4<0;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r7.2<1>:ud    r9.0<0;0>:ud      r2.3<0;0>:ud      r4.0<0>:ud       {I@1}
(W)     sel (1|M0)    (lt)f0.0   r2.3<1>:ud    r2.2<0;1,0>:ud    0x15:uw             
(W)     add (1|M0)               r2.3<1>:d     r2.0<0;1,0>:d     r2.3<0;1,0>:d    {I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r2.3<0;1,0>:d     r2.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r94.0<1>:d    r2.3<0;1,0>:d     r2.1<0;1,0>:d   
(W)     add (1|M0)               r2.3<1>:d     r94.0<0;1,0>:d    r5.1<0;1,0>:d    {I@1}
(W)     shl (1|M0)               r2.4<1>:d     r2.3<0;1,0>:d     2:w               {I@1}
(W)     shr (1|M0)               r2.3<1>:ud    r2.3<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r17.0<1>:ud   r2.4<0;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r7.1<1>:ud    r9.0<0;0>:ud      r2.3<0;0>:ud      r4.0<0>:ud       {I@1}
(W)     sel (1|M0)    (lt)f0.0   r2.3<1>:ud    r2.2<0;1,0>:ud    0x16:uw             
(W)     add (1|M0)               r2.3<1>:d     r2.0<0;1,0>:d     r2.3<0;1,0>:d    {I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r2.3<0;1,0>:d     r2.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r93.0<1>:d    r2.3<0;1,0>:d     r2.1<0;1,0>:d   
(W)     add (1|M0)               r2.3<1>:d     r93.0<0;1,0>:d    r5.1<0;1,0>:d    {I@1}
(W)     shl (1|M0)               r2.4<1>:d     r2.3<0;1,0>:d     2:w               {I@1}
(W)     shr (1|M0)               r2.3<1>:ud    r2.3<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r16.0<1>:ud   r2.4<0;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r6.7<1>:ud    r9.0<0;0>:ud      r2.3<0;0>:ud      r4.0<0>:ud       {I@1}
(W)     sel (1|M0)    (lt)f0.0   r2.3<1>:ud    r2.2<0;1,0>:ud    0x17:uw             
(W)     add (1|M0)               r2.3<1>:d     r2.0<0;1,0>:d     r2.3<0;1,0>:d    {I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r2.3<0;1,0>:d     r2.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r92.0<1>:d    r2.3<0;1,0>:d     r2.1<0;1,0>:d   
(W)     add (1|M0)               r2.3<1>:d     r92.0<0;1,0>:d    r5.1<0;1,0>:d    {I@1}
(W)     shl (1|M0)               r2.4<1>:d     r2.3<0;1,0>:d     2:w               {I@1}
(W)     shr (1|M0)               r2.3<1>:ud    r2.3<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r15.0<1>:ud   r2.4<0;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r6.6<1>:ud    r9.0<0;0>:ud      r2.3<0;0>:ud      r4.0<0>:ud       {I@1}
(W)     sel (1|M0)    (lt)f0.0   r2.3<1>:ud    r2.2<0;1,0>:ud    0x18:uw             
(W)     add (1|M0)               r2.3<1>:d     r2.0<0;1,0>:d     r2.3<0;1,0>:d    {I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r2.3<0;1,0>:d     r2.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r91.0<1>:d    r2.3<0;1,0>:d     r2.1<0;1,0>:d   
(W)     add (1|M0)               r2.3<1>:d     r91.0<0;1,0>:d    r5.1<0;1,0>:d    {I@1}
(W)     shl (1|M0)               r2.4<1>:d     r2.3<0;1,0>:d     2:w               {I@1}
(W)     shr (1|M0)               r2.3<1>:ud    r2.3<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r14.0<1>:ud   r2.4<0;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r6.5<1>:ud    r9.0<0;0>:ud      r2.3<0;0>:ud      r4.0<0>:ud       {I@1}
(W)     sel (1|M0)    (lt)f0.0   r2.3<1>:ud    r2.2<0;1,0>:ud    0x19:uw             
(W)     add (1|M0)               r2.3<1>:d     r2.0<0;1,0>:d     r2.3<0;1,0>:d    {I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r2.3<0;1,0>:d     r2.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r90.0<1>:d    r2.3<0;1,0>:d     r2.1<0;1,0>:d   
(W)     add (1|M0)               r2.3<1>:d     r90.0<0;1,0>:d    r5.1<0;1,0>:d    {I@1}
(W)     shl (1|M0)               r2.4<1>:d     r2.3<0;1,0>:d     2:w               {I@1}
(W)     shr (1|M0)               r2.3<1>:ud    r2.3<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r13.0<1>:ud   r2.4<0;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r6.4<1>:ud    r9.0<0;0>:ud      r2.3<0;0>:ud      r4.0<0>:ud       {I@1}
(W)     sel (1|M0)    (lt)f0.0   r2.3<1>:ud    r2.2<0;1,0>:ud    0x1A:uw             
(W)     add (1|M0)               r2.3<1>:d     r2.0<0;1,0>:d     r2.3<0;1,0>:d    {I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r2.3<0;1,0>:d     r2.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r89.0<1>:d    r2.3<0;1,0>:d     r2.1<0;1,0>:d   
(W)     add (1|M0)               r2.3<1>:d     r89.0<0;1,0>:d    r5.1<0;1,0>:d    {I@1}
(W)     shl (1|M0)               r2.4<1>:d     r2.3<0;1,0>:d     2:w               {I@1}
(W)     shr (1|M0)               r2.3<1>:ud    r2.3<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r12.0<1>:ud   r2.4<0;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r6.3<1>:ud    r9.0<0;0>:ud      r2.3<0;0>:ud      r4.0<0>:ud       {I@1}
(W)     sel (1|M0)    (lt)f0.0   r2.3<1>:ud    r2.2<0;1,0>:ud    0x1B:uw             
(W)     add (1|M0)               r2.3<1>:d     r2.0<0;1,0>:d     r2.3<0;1,0>:d    {I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r2.3<0;1,0>:d     r2.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r88.0<1>:d    r2.3<0;1,0>:d     r2.1<0;1,0>:d   
(W)     add (1|M0)               r2.3<1>:d     r88.0<0;1,0>:d    r5.1<0;1,0>:d    {I@1}
(W)     shl (1|M0)               r2.4<1>:d     r2.3<0;1,0>:d     2:w               {I@1}
(W)     shr (1|M0)               r2.3<1>:ud    r2.3<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r11.0<1>:ud   r2.4<0;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r6.2<1>:ud    r9.0<0;0>:ud      r2.3<0;0>:ud      r4.0<0>:ud       {I@1}
(W)     sel (1|M0)    (lt)f0.0   r2.3<1>:ud    r2.2<0;1,0>:ud    0x1C:uw             
(W)     add (1|M0)               r2.3<1>:d     r2.0<0;1,0>:d     r2.3<0;1,0>:d    {I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r2.3<0;1,0>:d     r2.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r87.0<1>:d    r2.3<0;1,0>:d     r2.1<0;1,0>:d   
(W)     add (1|M0)               r2.3<1>:d     r87.0<0;1,0>:d    r5.1<0;1,0>:d    {I@1}
(W)     shl (1|M0)               r2.4<1>:d     r2.3<0;1,0>:d     2:w               {I@1}
(W)     shr (1|M0)               r2.3<1>:ud    r2.3<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r10.0<1>:ud   r2.4<0;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r5.6<1>:ud    r9.0<0;0>:ud      r2.3<0;0>:ud      r4.0<0>:ud       {I@1}
(W)     sel (1|M0)    (lt)f0.0   r2.3<1>:ud    r2.2<0;1,0>:ud    0x1D:uw             
(W)     add (1|M0)               r2.3<1>:d     r2.0<0;1,0>:d     r2.3<0;1,0>:d    {I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r2.3<0;1,0>:d     r2.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r86.0<1>:d    r2.3<0;1,0>:d     r2.1<0;1,0>:d   
(W)     add (1|M0)               r2.3<1>:d     r86.0<0;1,0>:d    r5.1<0;1,0>:d    {I@1}
(W)     shl (1|M0)               r2.4<1>:d     r2.3<0;1,0>:d     2:w               {I@1}
(W)     shr (1|M0)               r2.3<1>:ud    r2.3<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r9.0<1>:ud    r2.4<0;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r5.4<1>:ud    r3.0<0;0>:ud      r2.3<0;0>:ud      r4.0<0>:ud       {I@1}
(W)     sel (1|M0)    (lt)f0.0   r2.3<1>:ud    r2.2<0;1,0>:ud    0x1E:uw             
(W)     sel (1|M0)    (lt)f0.0   r2.2<1>:ud    r2.2<0;1,0>:ud    0x1F:uw             
(W)     add (1|M0)               r2.3<1>:d     r2.0<0;1,0>:d     r2.3<0;1,0>:d    {I@2}
(W)     add (1|M0)               r2.0<1>:d     r2.0<0;1,0>:d     r2.2<0;1,0>:d    {Compacted,I@2}
(W)     mul (1|M0)               acc0.0<1>:d   r2.3<0;1,0>:d     r2.2<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r85.0<1>:d    r2.3<0;1,0>:d     r2.1<0;1,0>:d   
(W)     add (1|M0)               r2.3<1>:d     r85.0<0;1,0>:d    r5.1<0;1,0>:d    {I@1}
(W)     shl (1|M0)               r2.4<1>:d     r2.3<0;1,0>:d     2:w               {I@1}
(W)     shr (1|M0)               r2.3<1>:ud    r2.3<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r8.0<1>:ud    r2.4<0;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r2.2<0;1,0>:uw   {Compacted}
(W)     mach (1|M0)              r84.0<1>:d    r2.0<0;1,0>:d     r2.1<0;1,0>:d    {Compacted}
(W)     add3 (1|M0)              r5.3<1>:ud    r3.0<0;0>:ud      r2.3<0;0>:ud      r4.0<0>:ud       {I@3}
(W)     add (1|M0)               r9.7<1>:d     r84.0<0;1,0>:d    r5.1<0;1,0>:d    {I@2}
(W)     shl (1|M0)               r10.1<1>:d    r9.7<0;1,0>:d     2:w               {I@1}
(W)     shr (1|M0)               r2.1<1>:ud    r9.7<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r10.1<0;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r5.0<1>:ud    r2.0<0;0>:ud      r2.1<0;0>:ud      r4.0<0>:ud       {I@1}
        mov (16|M0)              r2.0<1>:d     r1.0<1;1,0>:uw                  
        cmp (16|M0)   (gt)f0.0   null<1>:d     r5.1<0;1,0>:ud    r2.0<1;1,0>:ud   {I@1}
(~f0.0) goto (16|M0)                         L18968                  L18968                
L5360:
(W)     mov (1|M0)               r6.0<2>:f     r38.0<0;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r6.1<2>:d     r9.6<0;1,0>:d                   
(W)     cmp (16|M0)   (eq)f0.1   null<1>:d     r5.2<0;1,0>:d     0:w              
// Load one segment's peak and total (two floats, uniform).
(W)     send.ugm (1|M0)          r38      r6      null:0  0x0            0x02109580           {A@1,$4} // wr:1+0, rd:1; load.ugm.d32x2t.a64
(W)     mov (1|M0)               r6.0<2>:d     r37.0<0;1,0>:d                   {$4.src}
(W)     mov (1|M0)               r6.1<2>:d     r9.5<0;1,0>:d                   
(W)     cmp (16|M0)   (gt)f1.1   null<1>:d     r5.2<0;1,0>:ud    0x1:uw             
// Load one segment's peak and total (two floats, uniform).
(W)     send.ugm (1|M0)          r37      r6      null:0  0x0            0x02109580           {A@2,$5} // wr:1+0, rd:1; load.ugm.d32x2t.a64
(W)     mov (1|M0)               r6.0<2>:d     r36.0<0;1,0>:d                   {$5.src}
(W)     mov (1|M0)               r6.1<2>:d     r9.4<0;1,0>:d                   
(W)     mov (1|M0)               r85.6<1>:uw   f0.1<0;1,0>:uw                  
// Load one segment's peak and total (two floats, uniform).
(W)     send.ugm (1|M0)          r36      r6      null:0  0x0            0x02109580           {A@2,$6} // wr:1+0, rd:1; load.ugm.d32x2t.a64
(W)     mov (1|M0)               r6.0<2>:d     r35.0<0;1,0>:d                   {$6.src}
(W)     mov (1|M0)               r6.1<2>:d     r9.3<0;1,0>:d                   
(W)     mov (1|M0)               r85.5<1>:uw   f1.1<0;1,0>:uw                  
// Load one segment's peak and total (two floats, uniform).
(W)     send.ugm (1|M0)          r35      r6      null:0  0x0            0x02109580           {A@2,$7} // wr:1+0, rd:1; load.ugm.d32x2t.a64
(W)     mov (1|M0)               r6.0<2>:d     r34.0<0;1,0>:d                   {$7.src}
(W)     mov (1|M0)               r6.1<2>:d     r9.2<0;1,0>:d                   
(W)     cmp (16|M0)   (gt)f1.0   null<1>:d     r5.2<0;1,0>:ud    0x1D:uw             
// Load one segment's peak and total (two floats, uniform).
(W)     send.ugm (1|M0)          r34      r6      null:0  0x0            0x02109580           {A@2,$8} // wr:1+0, rd:1; load.ugm.d32x2t.a64
(W)     mov (1|M0)               r6.0<2>:d     r33.0<0;1,0>:d                   {$8.src}
(W)     mov (1|M0)               r6.1<2>:d     r9.1<0;1,0>:d                   
(W)     cmp (16|M0)   (gt)f0.0   null<1>:d     r5.2<0;1,0>:ud    0x1F:uw             
// Load one segment's peak and total (two floats, uniform).
(W)     send.ugm (1|M0)          r33      r6      null:0  0x0            0x02109580           {A@2,$9} // wr:1+0, rd:1; load.ugm.d32x2t.a64
(W)     mov (1|M0)               r6.0<2>:d     r32.0<0;1,0>:d                   {$9.src}
(W)     mov (1|M0)               r6.1<2>:d     r8.7<0;1,0>:d                   
(W)     mov (1|M0)               r83.1<1>:f    0.0:f                               {Compacted}
// Load one segment's peak and total (two floats, uniform).
(W)     send.ugm (1|M0)          r32      r6      null:0  0x0            0x02109580           {A@1,$10} // wr:1+0, rd:1; load.ugm.d32x2t.a64
(W)     mov (1|M0)               r6.0<2>:d     r31.0<0;1,0>:d                   {$10.src}
(W)     mov (1|M0)               r6.1<2>:d     r8.6<0;1,0>:d                   
// Load one segment's peak and total (two floats, uniform).
(W)     send.ugm (1|M0)          r31      r6      null:0  0x0            0x02109580           {A@1,$11} // wr:1+0, rd:1; load.ugm.d32x2t.a64
(W)     mov (1|M0)               r6.0<2>:d     r30.0<0;1,0>:d                   {$11.src}
(W)     mov (1|M0)               r6.1<2>:d     r8.5<0;1,0>:d                   
(W)     mov (1|M0)               r4.1<1>:d     r4.5<0;1,0>:d                   
// Load one segment's peak and total (two floats, uniform).
(W)     send.ugm (1|M0)          r30      r6      null:0  0x0            0x02109580           {A@2,$12} // wr:1+0, rd:1; load.ugm.d32x2t.a64
(W)     mov (1|M0)               r6.0<2>:d     r29.0<0;1,0>:d                   {$12.src}
(W)     mov (1|M0)               r6.1<2>:d     r8.4<0;1,0>:d                   
// Load one segment's peak and total (two floats, uniform).
(W)     send.ugm (1|M0)          r29      r6      null:0  0x0            0x02109580           {A@1,$13} // wr:1+0, rd:1; load.ugm.d32x2t.a64
(W)     mov (1|M0)               r6.0<2>:d     r28.0<0;1,0>:d                   {$13.src}
(W)     mov (1|M0)               r6.1<2>:d     r8.3<0;1,0>:d                   
// Load one segment's peak and total (two floats, uniform).
(W)     send.ugm (1|M0)          r28      r6      null:0  0x0            0x02109580           {A@1,$14} // wr:1+0, rd:1; load.ugm.d32x2t.a64
(W)     mov (1|M0)               r6.0<2>:d     r27.0<0;1,0>:d                   {$14.src}
(W)     mov (1|M0)               r6.1<2>:d     r8.2<0;1,0>:d                   
// Load one segment's peak and total (two floats, uniform).
(W)     send.ugm (1|M0)          r27      r6      null:0  0x0            0x02109580           {A@1,$15} // wr:1+0, rd:1; load.ugm.d32x2t.a64
(W)     mov (1|M0)               r6.0<2>:d     r26.0<0;1,0>:d                   {$15.src}
(W)     mov (1|M0)               r6.1<2>:d     r8.1<0;1,0>:d                   
(W)     sel (1|M0)    (ge)f0.0   r8.3<1>:f     r38.0<0;1,0>:f    -inf:f               {$4.dst}
// Load one segment's peak and total (two floats, uniform).
(W)     send.ugm (1|M0)          r26      r6      null:0  0x0            0x02109580           {A@1,$0} // wr:1+0, rd:1; load.ugm.d32x2t.a64
(W)     mov (1|M0)               r6.0<2>:d     r25.0<0;1,0>:d                   {$0.src}
(W)     mov (1|M0)               r6.1<2>:d     r5.7<0;1,0>:d                   
(W&~f0.1) sel (1|M0)             r8.2<1>:f     r8.3<0;1,0>:f     -inf:f               {F@1}
// Load one segment's peak and total (two floats, uniform).
(W)     send.ugm (1|M0)          r25      r6      null:0  0x0            0x02109580           {A@1,$1} // wr:1+0, rd:1; load.ugm.d32x2t.a64
(W)     mov (1|M0)               r6.0<2>:d     r24.0<0;1,0>:d                   {$1.src}
(W)     mov (1|M0)               r6.1<2>:d     r5.5<0;1,0>:d                   
        sync.nop                             null                             {Compacted,$5.dst}
(W)     sel (1|M0)    (ge)f0.0   r8.3<1>:f     r8.2<0;1,0>:f     r37.0<0;1,0>:f   {F@1}
// Load one segment's peak and total (two floats, uniform).
(W)     send.ugm (1|M0)          r24      r6      null:0  0x0            0x02109580           {A@1,$2} // wr:1+0, rd:1; load.ugm.d32x2t.a64
(W)     mov (1|M0)               r6.0<2>:d     r23.0<0;1,0>:d                   {$2.src}
(W)     mov (1|M0)               r6.1<2>:d     r7.7<0;1,0>:d                   
(W)     cmp (16|M0)   (gt)f0.1   null<1>:d     r5.2<0;1,0>:ud    0x2:uw             
// Load one segment's peak and total (two floats, uniform).
(W)     send.ugm (1|M0)          r23      r6      null:0  0x0            0x02109580           {A@2,$3} // wr:1+0, rd:1; load.ugm.d32x2t.a64
(W)     mov (1|M0)               r6.0<2>:d     r22.0<0;1,0>:d                   {$3.src}
(W)     mov (1|M0)               r6.1<2>:d     r7.6<0;1,0>:d                   
(W&f1.1) sel (1|M0)              r8.1<1>:f     r8.3<0;1,0>:f     r8.2<0;1,0>:f    {F@1}
// Load one segment's peak and total (two floats, uniform).
(W)     send.ugm (1|M0)          r22      r6      null:0  0x0            0x02109580           {A@1,$4} // wr:1+0, rd:1; load.ugm.d32x2t.a64
(W)     mov (1|M0)               r6.0<2>:d     r21.0<0;1,0>:d                   {$4.src}
(W)     mov (1|M0)               r6.1<2>:d     r7.5<0;1,0>:d                   
        sync.nop                             null                             {Compacted,$6.dst}
(W)     sel (1|M0)    (ge)f0.0   r8.2<1>:f     r8.1<0;1,0>:f     r36.0<0;1,0>:f   {F@1}
// Load one segment's peak and total (two floats, uniform).
(W)     send.ugm (1|M0)          r21      r6      null:0  0x0            0x02109580           {A@1,$5} // wr:1+0, rd:1; load.ugm.d32x2t.a64
(W)     mov (1|M0)               r6.0<2>:d     r20.0<0;1,0>:d                   {$5.src}
(W)     mov (1|M0)               r6.1<2>:d     r7.4<0;1,0>:d                   
(W)     cmp (16|M0)   (gt)f1.1   null<1>:d     r5.2<0;1,0>:ud    0x3:uw             
// Load one segment's peak and total (two floats, uniform).
(W)     send.ugm (1|M0)          r20      r6      null:0  0x0            0x02109580           {A@2,$6} // wr:1+0, rd:1; load.ugm.d32x2t.a64
(W)     mov (1|M0)               r6.0<2>:d     r19.0<0;1,0>:d                   {$6.src}
(W)     mov (1|M0)               r6.1<2>:d     r7.3<0;1,0>:d                   
(W&f0.1) sel (1|M0)              r5.7<1>:f     r8.2<0;1,0>:f     r8.1<0;1,0>:f    {F@1}
// Load one segment's peak and total (two floats, uniform).
(W)     send.ugm (1|M0)          r19      r6      null:0  0x0            0x02109580           {A@1,$7} // wr:1+0, rd:1; load.ugm.d32x2t.a64
(W)     mov (1|M0)               r6.0<2>:d     r18.0<0;1,0>:d                   {$7.src}
(W)     mov (1|M0)               r6.1<2>:d     r7.2<0;1,0>:d                   
        sync.nop                             null                             {Compacted,$7.dst}
(W)     sel (1|M0)    (ge)f0.0   r8.1<1>:f     r5.7<0;1,0>:f     r35.0<0;1,0>:f   {F@1}
// Load one segment's peak and total (two floats, uniform).
(W)     send.ugm (1|M0)          r18      r6      null:0  0x0            0x02109580           {A@1,$8} // wr:1+0, rd:1; load.ugm.d32x2t.a64
(W)     mov (1|M0)               r6.0<2>:d     r17.0<0;1,0>:d                   {$8.src}
(W)     mov (1|M0)               r6.1<2>:d     r7.1<0;1,0>:d                   
(W)     mov (1|M0)               r85.4<1>:uw   f0.1<0;1,0>:uw                  
// Load one segment's peak and total (two floats, uniform).
(W)     send.ugm (1|M0)          r17      r6      null:0  0x0            0x02109580           {A@2,$9} // wr:1+0, rd:1; load.ugm.d32x2t.a64
(W)     mov (1|M0)               r6.0<2>:d     r16.0<0;1,0>:d                   {$9.src}
(W)     mov (1|M0)               r6.1<2>:d     r6.7<0;1,0>:d                   
(W&f1.1) sel (1|M0)              r5.5<1>:f     r8.1<0;1,0>:f     r5.7<0;1,0>:f    {F@1}
// Load one segment's peak and total (two floats, uniform).
(W)     send.ugm (1|M0)          r16      r6      null:0  0x0            0x02109580           {A@1,$10} // wr:1+0, rd:1; load.ugm.d32x2t.a64
(W)     mov (1|M0)               r6.0<2>:d     r15.0<0;1,0>:d                   {$10.src}
(W)     mov (1|M0)               r6.1<2>:d     r6.6<0;1,0>:d                   
(W)     cmp (16|M0)   (gt)f0.1   null<1>:d     r5.2<0;1,0>:ud    0x4:uw             
// Load one segment's peak and total (two floats, uniform).
(W)     send.ugm (1|M0)          r15      r6      null:0  0x0            0x02109580           {A@2,$11} // wr:1+0, rd:1; load.ugm.d32x2t.a64
(W)     mov (1|M0)               r6.0<2>:d     r14.0<0;1,0>:d                   {$11.src}
(W)     mov (1|M0)               r6.1<2>:d     r6.5<0;1,0>:d                   
        sync.nop                             null                             {Compacted,$8.dst}
(W)     sel (1|M0)    (ge)f0.0   r5.7<1>:f     r5.5<0;1,0>:f     r34.0<0;1,0>:f   {F@1}
// Load one segment's peak and total (two floats, uniform).
(W)     send.ugm (1|M0)          r14      r6      null:0  0x0            0x02109580           {A@1,$12} // wr:1+0, rd:1; load.ugm.d32x2t.a64
(W)     mov (1|M0)               r6.0<2>:d     r13.0<0;1,0>:d                   {$12.src}
(W)     mov (1|M0)               r6.1<2>:d     r6.4<0;1,0>:d                   
(W)     mov (1|M0)               r85.3<1>:uw   f1.1<0;1,0>:uw                  
// Load one segment's peak and total (two floats, uniform).
(W)     send.ugm (1|M0)          r13      r6      null:0  0x0            0x02109580           {A@2,$13} // wr:1+0, rd:1; load.ugm.d32x2t.a64
(W)     mov (1|M0)               r6.0<2>:d     r12.0<0;1,0>:d                   {$13.src}
(W)     mov (1|M0)               r6.1<2>:d     r6.3<0;1,0>:d                   
(W)     cmp (16|M0)   (gt)f1.1   null<1>:d     r5.2<0;1,0>:ud    0x5:uw             
// Load one segment's peak and total (two floats, uniform).
(W)     send.ugm (1|M0)          r12      r6      null:0  0x0            0x02109580           {A@2,$14} // wr:1+0, rd:1; load.ugm.d32x2t.a64
(W)     mov (1|M0)               r6.0<2>:d     r11.0<0;1,0>:d                   {$14.src}
(W)     mov (1|M0)               r6.1<2>:d     r6.2<0;1,0>:d                   
(W)     mov (1|M0)               r85.2<1>:uw   f0.1<0;1,0>:uw                  
// Load one segment's peak and total (two floats, uniform).
(W)     send.ugm (1|M0)          r11      r6      null:0  0x0            0x02109580           {A@2,$15} // wr:1+0, rd:1; load.ugm.d32x2t.a64
(W)     mov (1|M0)               r6.0<2>:d     r10.0<0;1,0>:d                   {$15.src}
(W)     mov (1|M0)               r6.1<2>:d     r5.6<0;1,0>:d                   
(W)     mov (1|M0)               r84.15<1>:uw  f1.1<0;1,0>:uw                  
// Load one segment's peak and total (two floats, uniform).
(W)     send.ugm (1|M0)          r10      r6      null:0  0x0            0x02109580           {A@2,$0} // wr:1+0, rd:1; load.ugm.d32x2t.a64
(W)     mov (1|M0)               r6.0<2>:d     r9.0<0;1,0>:d                    {$0.src}
(W)     mov (1|M0)               r6.1<2>:d     r5.4<0;1,0>:d                   
(W)     shl (1|M0)               r7.2<1>:d     r4.7<0;1,0>:d     1:w              
// Load one segment's peak and total (two floats, uniform).
(W)     send.ugm (1|M0)          r9       r6      null:0  0x0            0x02109580           {A@2,$1} // wr:1+0, rd:1; load.ugm.d32x2t.a64
(W)     mov (1|M0)               r6.0<2>:d     r8.0<0;1,0>:d                    {$1.src}
(W)     mov (1|M0)               r6.1<2>:d     r5.3<0;1,0>:d                   
(W)     add (1|M0)               r7.2<1>:d     r7.2<0;1,0>:d     1:w               {I@3}
// Load one segment's peak and total (two floats, uniform).
(W)     send.ugm (1|M0)          r8       r6      null:0  0x0            0x02109580           {A@2,$2} // wr:1+0, rd:1; load.ugm.d32x2t.a64
(W)     mov (1|M0)               r6.1<2>:d     r5.0<0;1,0>:d                    {$2.src}
(W&f0.1) sel (1|M0)              r5.0<1>:f     r5.7<0;1,0>:f     r5.5<0;1,0>:f    {A@1}
(W)     cmp (16|M0)   (gt)f0.1   null<1>:d     r5.2<0;1,0>:ud    0x6:uw              {F@1}
(W)     sel (1|M0)    (ge)f0.0   r5.3<1>:f     r5.0<0;1,0>:f     r33.0<0;1,0>:f   {$9.dst}
(W)     mov (1|M0)               r6.0<2>:d     r7.0<0;1,0>:d                   
(W&f1.1) sel (1|M0)              r5.0<1>:f     r5.3<0;1,0>:f     r5.0<0;1,0>:f    {F@1}
(W)     cmp (16|M0)   (gt)f1.1   null<1>:d     r5.2<0;1,0>:ud    0x7:uw              {F@1}
(W)     sel (1|M0)    (ge)f0.0   r5.3<1>:f     r5.0<0;1,0>:f     r32.0<0;1,0>:f   {$10.dst}
(W)     mov (1|M0)               r84.14<1>:uw  f0.1<0;1,0>:uw                   {Compacted}
(W&f0.1) sel (1|M0)              r5.0<1>:f     r5.3<0;1,0>:f     r5.0<0;1,0>:f    {F@1}
(W)     cmp (16|M0)   (gt)f0.1   null<1>:d     r5.2<0;1,0>:ud    0x8:uw              {F@1}
(W)     sel (1|M0)    (ge)f0.0   r5.3<1>:f     r5.0<0;1,0>:f     r31.0<0;1,0>:f   {$11.dst}
(W)     mov (1|M0)               r84.13<1>:uw  f1.1<0;1,0>:uw                  
(W&f1.1) sel (1|M0)              r5.0<1>:f     r5.3<0;1,0>:f     r5.0<0;1,0>:f    {F@1}
(W)     cmp (16|M0)   (gt)f1.1   null<1>:d     r5.2<0;1,0>:ud    0x9:uw              {F@1}
(W)     sel (1|M0)    (ge)f0.0   r5.3<1>:f     r5.0<0;1,0>:f     r30.0<0;1,0>:f   {$12.dst}
(W)     mov (1|M0)               r84.12<1>:uw  f0.1<0;1,0>:uw                  
(W&f0.1) sel (1|M0)              r5.0<1>:f     r5.3<0;1,0>:f     r5.0<0;1,0>:f    {F@1}
(W)     cmp (16|M0)   (gt)f0.1   null<1>:d     r5.2<0;1,0>:ud    0xA:uw              {F@1}
(W)     sel (1|M0)    (ge)f0.0   r5.3<1>:f     r5.0<0;1,0>:f     r29.0<0;1,0>:f   {$13.dst}
(W)     mov (1|M0)               r84.11<1>:uw  f1.1<0;1,0>:uw                  
(W&f1.1) sel (1|M0)              r5.0<1>:f     r5.3<0;1,0>:f     r5.0<0;1,0>:f    {F@1}
(W)     cmp (16|M0)   (gt)f1.1   null<1>:d     r5.2<0;1,0>:ud    0xB:uw              {F@1}
(W)     sel (1|M0)    (ge)f0.0   r5.3<1>:f     r5.0<0;1,0>:f     r28.0<0;1,0>:f   {$14.dst}
(W)     mov (1|M0)               r84.10<1>:uw  f0.1<0;1,0>:uw                  
(W&f0.1) sel (1|M0)              r5.0<1>:f     r5.3<0;1,0>:f     r5.0<0;1,0>:f    {F@1}
(W)     cmp (16|M0)   (gt)f0.1   null<1>:d     r5.2<0;1,0>:ud    0xC:uw              {F@1}
(W)     sel (1|M0)    (ge)f0.0   r5.3<1>:f     r5.0<0;1,0>:f     r27.0<0;1,0>:f   {$15.dst}
(W)     mov (1|M0)               r84.9<1>:uw   f1.1<0;1,0>:uw                  
(W&f1.1) sel (1|M0)              r5.0<1>:f     r5.3<0;1,0>:f     r5.0<0;1,0>:f    {F@1}
(W)     cmp (16|M0)   (gt)f1.1   null<1>:d     r5.2<0;1,0>:ud    0xD:uw              {F@1}
(W)     sel (1|M0)    (ge)f0.0   r5.3<1>:f     r5.0<0;1,0>:f     r26.0<0;1,0>:f   {$0.dst}
(W)     mov (1|M0)               r84.8<1>:uw   f0.1<0;1,0>:uw                  
(W&f0.1) sel (1|M0)              r5.0<1>:f     r5.3<0;1,0>:f     r5.0<0;1,0>:f    {F@1}
(W)     cmp (16|M0)   (gt)f0.1   null<1>:d     r5.2<0;1,0>:ud    0xE:uw              {F@1}
(W)     sel (1|M0)    (ge)f0.0   r5.3<1>:f     r5.0<0;1,0>:f     r25.0<0;1,0>:f   {$1.dst}
(W)     mov (1|M0)               r84.7<1>:uw   f1.1<0;1,0>:uw                  
(W&f1.1) sel (1|M0)              r5.0<1>:f     r5.3<0;1,0>:f     r5.0<0;1,0>:f    {F@1}
(W)     cmp (16|M0)   (gt)f1.1   null<1>:d     r5.2<0;1,0>:ud    0xF:uw              {F@1}
(W)     sel (1|M0)    (ge)f0.0   r5.3<1>:f     r5.0<0;1,0>:f     r24.0<0;1,0>:f   {$2.dst}
(W)     mov (1|M0)               r84.6<1>:uw   f0.1<0;1,0>:uw                  
(W&f0.1) sel (1|M0)              r5.0<1>:f     r5.3<0;1,0>:f     r5.0<0;1,0>:f    {F@1}
(W)     cmp (16|M0)   (gt)f0.1   null<1>:d     r5.2<0;1,0>:ud    0x10:uw              {F@1}
(W)     sel (1|M0)    (ge)f0.0   r5.3<1>:f     r5.0<0;1,0>:f     r23.0<0;1,0>:f   {$3.dst}
(W)     mov (1|M0)               r84.5<1>:uw   f1.1<0;1,0>:uw                  
(W&f1.1) sel (1|M0)              r5.0<1>:f     r5.3<0;1,0>:f     r5.0<0;1,0>:f    {F@1}
(W)     cmp (16|M0)   (gt)f1.1   null<1>:d     r5.2<0;1,0>:ud    0x11:uw              {F@1}
(W)     sel (1|M0)    (ge)f0.0   r5.3<1>:f     r5.0<0;1,0>:f     r22.0<0;1,0>:f   {$4.dst}
(W)     mov (1|M0)               r84.4<1>:uw   f0.1<0;1,0>:uw                  
(W&f0.1) sel (1|M0)              r5.0<1>:f     r5.3<0;1,0>:f     r5.0<0;1,0>:f    {F@1}
(W)     cmp (16|M0)   (gt)f0.1   null<1>:d     r5.2<0;1,0>:ud    0x12:uw              {F@1}
(W)     sel (1|M0)    (ge)f0.0   r5.3<1>:f     r5.0<0;1,0>:f     r21.0<0;1,0>:f   {$5.dst}
// Load one segment's peak and total (two floats, uniform).
(W)     send.ugm (1|M0)          r7       r6      null:0  0x0            0x02109580           {$3} // wr:1+0, rd:1; load.ugm.d32x2t.a64
(W&f1.1) sel (1|M0)              r5.0<1>:f     r5.3<0;1,0>:f     r5.0<0;1,0>:f    {F@1}
(W)     mov (1|M0)               r84.3<1>:uw   f1.1<0;1,0>:uw                  
        sync.nop                             null                             {Compacted,$6.dst}
(W)     sel (1|M0)    (ge)f0.0   r5.3<1>:f     r5.0<0;1,0>:f     r20.0<0;1,0>:f   {F@1}
(W)     cmp (16|M0)   (gt)f1.1   null<1>:d     r5.2<0;1,0>:ud    0x13:uw             
(W&f0.1) sel (1|M0)              r5.0<1>:f     r5.3<0;1,0>:f     r5.0<0;1,0>:f    {F@1}
(W)     mov (1|M0)               r84.2<1>:uw   f0.1<0;1,0>:uw                  
(W)     sel (1|M0)    (ge)f0.0   r5.3<1>:f     r5.0<0;1,0>:f     r19.0<0;1,0>:f   {F@1}
(W)     cmp (16|M0)   (gt)f0.1   null<1>:d     r5.2<0;1,0>:ud    0x14:uw             
(W&f1.1) sel (1|M0)              r5.0<1>:f     r5.3<0;1,0>:f     r5.0<0;1,0>:f    {F@1}
(W)     mov (1|M0)               r83.15<1>:uw  f1.1<0;1,0>:uw                  
(W)     sel (1|M0)    (ge)f0.0   r5.3<1>:f     r5.0<0;1,0>:f     r18.0<0;1,0>:f   {F@1}
(W)     cmp (16|M0)   (gt)f1.1   null<1>:d     r5.2<0;1,0>:ud    0x15:uw             
(W&f0.1) sel (1|M0)              r5.0<1>:f     r5.3<0;1,0>:f     r5.0<0;1,0>:f    {F@1}
(W)     mov (1|M0)               r83.14<1>:uw  f0.1<0;1,0>:uw                   {Compacted}
        sync.nop                             null                             {Compacted,$9.dst}
(W)     sel (1|M0)    (ge)f0.0   r5.3<1>:f     r5.0<0;1,0>:f     r17.0<0;1,0>:f   {F@1}
(W)     cmp (16|M0)   (gt)f0.1   null<1>:d     r5.2<0;1,0>:ud    0x16:uw             
(W&f1.1) sel (1|M0)              r5.0<1>:f     r5.3<0;1,0>:f     r5.0<0;1,0>:f    {F@1}
(W)     mov (1|M0)               r83.13<1>:uw  f1.1<0;1,0>:uw                  
        sync.nop                             null                             {Compacted,$10.dst}
(W)     sel (1|M0)    (ge)f0.0   r5.3<1>:f     r5.0<0;1,0>:f     r16.0<0;1,0>:f   {F@1}
(W)     cmp (16|M0)   (gt)f1.1   null<1>:d     r5.2<0;1,0>:ud    0x17:uw             
(W&f0.1) sel (1|M0)              r5.0<1>:f     r5.3<0;1,0>:f     r5.0<0;1,0>:f    {F@1}
(W)     mov (1|M0)               r83.12<1>:uw  f0.1<0;1,0>:uw                  
        sync.nop                             null                             {Compacted,$11.dst}
(W)     sel (1|M0)    (ge)f0.0   r5.3<1>:f     r5.0<0;1,0>:f     r15.0<0;1,0>:f   {F@1}
(W)     cmp (16|M0)   (gt)f0.1   null<1>:d     r5.2<0;1,0>:ud    0x18:uw             
(W&f1.1) sel (1|M0)              r5.0<1>:f     r5.3<0;1,0>:f     r5.0<0;1,0>:f    {F@1}
(W)     mov (1|M0)               r83.11<1>:uw  f1.1<0;1,0>:uw                  
        sync.nop                             null                             {Compacted,$12.dst}
(W)     sel (1|M0)    (ge)f0.0   r5.3<1>:f     r5.0<0;1,0>:f     r14.0<0;1,0>:f   {F@1}
(W)     cmp (16|M0)   (gt)f1.1   null<1>:d     r5.2<0;1,0>:ud    0x19:uw             
(W&f0.1) sel (1|M0)              r5.0<1>:f     r5.3<0;1,0>:f     r5.0<0;1,0>:f    {F@1}
(W)     mov (1|M0)               r83.10<1>:uw  f0.1<0;1,0>:uw                  
        sync.nop                             null                             {Compacted,$13.dst}
(W)     sel (1|M0)    (ge)f0.0   r5.3<1>:f     r5.0<0;1,0>:f     r13.0<0;1,0>:f   {F@1}
(W)     cmp (16|M0)   (gt)f0.1   null<1>:d     r5.2<0;1,0>:ud    0x1A:uw             
(W&f1.1) sel (1|M0)              r5.0<1>:f     r5.3<0;1,0>:f     r5.0<0;1,0>:f    {F@1}
(W)     mov (1|M0)               r83.9<1>:uw   f1.1<0;1,0>:uw                  
        sync.nop                             null                             {Compacted,$14.dst}
(W)     sel (1|M0)    (ge)f0.0   r5.3<1>:f     r5.0<0;1,0>:f     r12.0<0;1,0>:f   {F@1}
(W)     cmp (16|M0)   (gt)f1.1   null<1>:d     r5.2<0;1,0>:ud    0x1B:uw             
(W&f0.1) sel (1|M0)              r5.0<1>:f     r5.3<0;1,0>:f     r5.0<0;1,0>:f    {F@1}
(W)     mov (1|M0)               r83.8<1>:uw   f0.1<0;1,0>:uw                  
        sync.nop                             null                             {Compacted,$15.dst}
(W)     sel (1|M0)    (ge)f0.0   r5.3<1>:f     r5.0<0;1,0>:f     r11.0<0;1,0>:f   {F@1}
(W)     cmp (16|M0)   (gt)f0.1   null<1>:d     r5.2<0;1,0>:ud    0x1C:uw             
(W&f1.1) sel (1|M0)              r5.0<1>:f     r5.3<0;1,0>:f     r5.0<0;1,0>:f    {F@1}
(W)     mul (1|M0)               acc0.0<1>:d   r7.2<0;1,0>:d     r5.2<0;1,0>:uw   {$3.dst}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     sel (1|M0)    (ge)f0.0   r5.3<1>:f     r5.0<0;1,0>:f     r10.0<0;1,0>:f   {F@1}
(W)     mov (1|M0)               r83.6<1>:uw   f0.1<0;1,0>:uw                  
(W&f0.1) sel (1|M0)              r5.0<1>:f     r5.3<0;1,0>:f     r5.0<0;1,0>:f    {F@1}
(W)     cmp (16|M0)   (gt)f0.1   null<1>:d     r5.2<0;1,0>:ud    0x1E:uw              {F@1}
(W)     sel (1|M0)    (ge)f0.0   r5.3<1>:f     r5.0<0;1,0>:f     r9.0<0;1,0>:f    {$1.dst}
(W)     mach (1|M0)              r117.0<1>:d   r7.2<0;1,0>:d     r5.1<0;1,0>:d   
(W&f1.0) sel (1|M0)              r5.0<1>:f     r5.3<0;1,0>:f     r5.0<0;1,0>:f    {F@1}
(W)     mov (1|M0)               r83.7<1>:uw   f1.1<0;1,0>:uw                  
        sync.nop                             null                             {Compacted,$2.dst}
(W)     sel (1|M0)    (ge)f0.0   r5.3<1>:f     r5.0<0;1,0>:f     r8.0<0;1,0>:f    {F@1}
(W)     mov (1|M0)               f1.1<1>:uw    r85.6<0;1,0>:uw                 
(W&f0.1) sel (1|M0)              r5.0<1>:f     r5.3<0;1,0>:f     r5.0<0;1,0>:f    {F@1}
(W)     mul (1|M0)               acc0.0<1>:d   r4.7<0;1,0>:d     r5.2<0;1,0>:uw  
(W)     sel (1|M0)    (ge)f0.0   r5.3<1>:f     r5.0<0;1,0>:f     r7.0<0;1,0>:f    {F@1}
(W)     mach (1|M0)              r116.0<1>:d   r4.7<0;1,0>:d     r5.1<0;1,0>:d   
(W&f0.0) sel (1|M0)              r7.2<1>:f     r5.3<0;1,0>:f     r5.0<0;1,0>:f    {A@1}
(W)     mov (1|M0)               r4.7<1>:d     r4.2<0;1,0>:d                   
(W)     add (1|M0)               r5.0<1>:f     r38.0<0;1,0>:f    -r7.2<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r7.3<1>:f     r12.0<0;1,0>:f    -r7.2<0;1,0>:f  
(W)     mul (1|M0)               r5.0<1>:f     r5.0<0;1,0>:f     1.442695e+00:f               {F@2}
(W)     mul (1|M0)               r7.5<1>:f     r7.3<0;1,0>:f     1.442695e+00:f               {F@2}
(W)     math.exp (1|M0)          r83.0<1>:f    r5.0<0;1,0>:f                    {@2,$4}
(W)     add (1|M0)               r5.0<1>:f     r37.0<0;1,0>:f    -r7.2<0;1,0>:f   {Compacted,$4.src}
(W)     math.exp (1|M0)          r5.6<1>:f     r7.5<0;1,0>:f                    {@2,$5}
        sync.nop                             null                             {Compacted,$5.dst}
(W)     mul (1|M0)               r5.3<1>:f     r5.0<0;1,0>:f     1.442695e+00:f               {F@1}
(W)     mad (1|M0)               r5.0<1>:f     r83.1<0;0>:f      r83.0<0;0>:f      r38.1<0>:f       {$4.dst}
(W)     math.exp (1|M0)          r82.7<1>:f    r5.3<0;1,0>:f                    {@2,$6}
(W&~f1.1) sel (1|M0)             r5.2<1>:f     r5.0<0;1,0>:f     0.0:f               {F@1}
(W)     add (1|M0)               r5.0<1>:f     r36.0<0;1,0>:f    -r7.2<0;1,0>:f   {Compacted}
(W)     mov (1|M0)               f1.1<1>:uw    r85.5<0;1,0>:uw                  {F@2}
        sync.nop                             null                             {Compacted,$6.src}
(W)     mul (1|M0)               r5.3<1>:f     r5.0<0;1,0>:f     1.442695e+00:f               {F@1}
(W)     mad (1|M0)               r5.0<1>:f     r5.2<0;0>:f       r82.7<0;0>:f      r37.1<0>:f       {$6.dst}
(W)     math.exp (1|M0)          r82.6<1>:f    r5.3<0;1,0>:f                    {@2,$7}
(W&f1.1) sel (1|M0)              r5.2<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r5.0<1>:f     r35.0<0;1,0>:f    -r7.2<0;1,0>:f   {Compacted}
(W)     mov (1|M0)               f1.1<1>:uw    r85.4<0;1,0>:uw                  {F@2}
        sync.nop                             null                             {Compacted,$7.src}
(W)     mul (1|M0)               r5.3<1>:f     r5.0<0;1,0>:f     1.442695e+00:f               {F@1}
(W)     mad (1|M0)               r5.0<1>:f     r5.2<0;0>:f       r82.6<0;0>:f      r36.1<0>:f       {$7.dst}
(W)     math.exp (1|M0)          r82.5<1>:f    r5.3<0;1,0>:f                    {@2,$8}
(W&f1.1) sel (1|M0)              r5.2<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r5.0<1>:f     r34.0<0;1,0>:f    -r7.2<0;1,0>:f   {Compacted}
(W)     mov (1|M0)               f1.1<1>:uw    r85.3<0;1,0>:uw                  {F@2}
        sync.nop                             null                             {Compacted,$8.src}
(W)     mul (1|M0)               r5.3<1>:f     r5.0<0;1,0>:f     1.442695e+00:f               {F@1}
(W)     mad (1|M0)               r5.0<1>:f     r5.2<0;0>:f       r82.5<0;0>:f      r35.1<0>:f       {$8.dst}
(W)     math.exp (1|M0)          r82.4<1>:f    r5.3<0;1,0>:f                    {@2,$9}
(W&f1.1) sel (1|M0)              r5.2<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r5.0<1>:f     r33.0<0;1,0>:f    -r7.2<0;1,0>:f   {Compacted}
(W)     mov (1|M0)               f1.1<1>:uw    r85.2<0;1,0>:uw                  {F@2}
        sync.nop                             null                             {Compacted,$9.src}
(W)     mul (1|M0)               r5.3<1>:f     r5.0<0;1,0>:f     1.442695e+00:f               {F@1}
(W)     mad (1|M0)               r5.0<1>:f     r5.2<0;0>:f       r82.4<0;0>:f      r34.1<0>:f       {$9.dst}
(W)     math.exp (1|M0)          r82.3<1>:f    r5.3<0;1,0>:f                    {@2,$10}
(W&f1.1) sel (1|M0)              r5.2<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r5.0<1>:f     r32.0<0;1,0>:f    -r7.2<0;1,0>:f   {Compacted}
(W)     mov (1|M0)               f1.1<1>:uw    r84.15<0;1,0>:uw                 {F@2}
        sync.nop                             null                             {Compacted,$10.src}
(W)     mul (1|M0)               r5.3<1>:f     r5.0<0;1,0>:f     1.442695e+00:f               {F@1}
(W)     mad (1|M0)               r5.0<1>:f     r5.2<0;0>:f       r82.3<0;0>:f      r33.1<0>:f       {$10.dst}
(W)     math.exp (1|M0)          r82.2<1>:f    r5.3<0;1,0>:f                    {@2,$11}
(W&f1.1) sel (1|M0)              r5.2<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r5.0<1>:f     r31.0<0;1,0>:f    -r7.2<0;1,0>:f   {Compacted}
(W)     mov (1|M0)               f1.1<1>:uw    r84.14<0;1,0>:uw                 {F@2}
        sync.nop                             null                             {Compacted,$11.src}
(W)     mul (1|M0)               r5.3<1>:f     r5.0<0;1,0>:f     1.442695e+00:f               {F@1}
(W)     mad (1|M0)               r5.0<1>:f     r5.2<0;0>:f       r82.2<0;0>:f      r32.1<0>:f       {$11.dst}
(W)     math.exp (1|M0)          r82.1<1>:f    r5.3<0;1,0>:f                    {@2,$12}
(W&f1.1) sel (1|M0)              r5.2<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r5.0<1>:f     r30.0<0;1,0>:f    -r7.2<0;1,0>:f   {Compacted}
(W)     mov (1|M0)               f1.1<1>:uw    r84.13<0;1,0>:uw                 {F@2}
        sync.nop                             null                             {Compacted,$12.src}
(W)     mul (1|M0)               r5.3<1>:f     r5.0<0;1,0>:f     1.442695e+00:f               {F@1}
(W)     mad (1|M0)               r5.0<1>:f     r5.2<0;0>:f       r82.1<0;0>:f      r31.1<0>:f       {$12.dst}
(W)     math.exp (1|M0)          r82.0<1>:f    r5.3<0;1,0>:f                    {@2,$13}
(W&f1.1) sel (1|M0)              r5.2<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r5.0<1>:f     r29.0<0;1,0>:f    -r7.2<0;1,0>:f   {Compacted}
(W)     mov (1|M0)               f1.1<1>:uw    r84.12<0;1,0>:uw                 {F@2}
        sync.nop                             null                             {Compacted,$13.src}
(W)     mul (1|M0)               r5.3<1>:f     r5.0<0;1,0>:f     1.442695e+00:f               {F@1}
(W)     mad (1|M0)               r5.0<1>:f     r5.2<0;0>:f       r82.0<0;0>:f      r30.1<0>:f       {Compacted,$13.dst}
(W)     math.exp (1|M0)          r81.7<1>:f    r5.3<0;1,0>:f                    {@2,$14}
(W&f1.1) sel (1|M0)              r5.2<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r5.0<1>:f     r28.0<0;1,0>:f    -r7.2<0;1,0>:f   {Compacted}
(W)     mov (1|M0)               f1.1<1>:uw    r84.11<0;1,0>:uw                 {F@2}
        sync.nop                             null                             {Compacted,$14.src}
(W)     mul (1|M0)               r5.3<1>:f     r5.0<0;1,0>:f     1.442695e+00:f               {F@1}
(W)     mad (1|M0)               r5.0<1>:f     r5.2<0;0>:f       r81.7<0;0>:f      r29.1<0>:f       {$14.dst}
(W)     math.exp (1|M0)          r81.6<1>:f    r5.3<0;1,0>:f                    {@2,$15}
(W&f1.1) sel (1|M0)              r5.2<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r5.0<1>:f     r27.0<0;1,0>:f    -r7.2<0;1,0>:f   {Compacted}
(W)     mov (1|M0)               f1.1<1>:uw    r84.10<0;1,0>:uw                 {F@2}
        sync.nop                             null                             {Compacted,$15.src}
(W)     mul (1|M0)               r5.3<1>:f     r5.0<0;1,0>:f     1.442695e+00:f               {F@1}
(W)     mad (1|M0)               r5.0<1>:f     r5.2<0;0>:f       r81.6<0;0>:f      r28.1<0>:f       {$15.dst}
(W)     math.exp (1|M0)          r81.5<1>:f    r5.3<0;1,0>:f                    {@2,$0}
(W&f1.1) sel (1|M0)              r5.2<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r5.0<1>:f     r26.0<0;1,0>:f    -r7.2<0;1,0>:f   {Compacted}
(W)     mov (1|M0)               f1.1<1>:uw    r84.9<0;1,0>:uw                  {F@2}
        sync.nop                             null                             {Compacted,$0.src}
(W)     mul (1|M0)               r5.3<1>:f     r5.0<0;1,0>:f     1.442695e+00:f               {F@1}
(W)     mad (1|M0)               r5.0<1>:f     r5.2<0;0>:f       r81.5<0;0>:f      r27.1<0>:f       {$0.dst}
(W)     math.exp (1|M0)          r81.4<1>:f    r5.3<0;1,0>:f                    {@2,$1}
(W&f1.1) sel (1|M0)              r5.2<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r5.0<1>:f     r25.0<0;1,0>:f    -r7.2<0;1,0>:f   {Compacted}
(W)     mov (1|M0)               f1.1<1>:uw    r84.8<0;1,0>:uw                  {F@2}
        sync.nop                             null                             {Compacted,$1.src}
(W)     mul (1|M0)               r5.3<1>:f     r5.0<0;1,0>:f     1.442695e+00:f               {F@1}
(W)     mad (1|M0)               r5.0<1>:f     r5.2<0;0>:f       r81.4<0;0>:f      r26.1<0>:f       {$1.dst}
(W)     math.exp (1|M0)          r81.3<1>:f    r5.3<0;1,0>:f                    {@2,$2}
(W&f1.1) sel (1|M0)              r5.2<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r5.0<1>:f     r24.0<0;1,0>:f    -r7.2<0;1,0>:f   {Compacted}
(W)     mov (1|M0)               f1.1<1>:uw    r84.7<0;1,0>:uw                  {F@2}
        sync.nop                             null                             {Compacted,$2.src}
(W)     mul (1|M0)               r5.3<1>:f     r5.0<0;1,0>:f     1.442695e+00:f               {F@1}
(W)     mad (1|M0)               r5.0<1>:f     r5.2<0;0>:f       r81.3<0;0>:f      r25.1<0>:f       {$2.dst}
(W)     math.exp (1|M0)          r81.2<1>:f    r5.3<0;1,0>:f                    {@2,$3}
(W&f1.1) sel (1|M0)              r5.2<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r5.0<1>:f     r23.0<0;1,0>:f    -r7.2<0;1,0>:f   {Compacted}
(W)     mov (1|M0)               f1.1<1>:uw    r84.6<0;1,0>:uw                  {F@2}
        sync.nop                             null                             {Compacted,$3.src}
(W)     mul (1|M0)               r5.3<1>:f     r5.0<0;1,0>:f     1.442695e+00:f               {F@1}
(W)     mad (1|M0)               r5.0<1>:f     r5.2<0;0>:f       r81.2<0;0>:f      r24.1<0>:f       {$3.dst}
(W)     math.exp (1|M0)          r81.1<1>:f    r5.3<0;1,0>:f                    {@2,$4}
(W&f1.1) sel (1|M0)              r5.2<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r5.0<1>:f     r22.0<0;1,0>:f    -r7.2<0;1,0>:f   {Compacted}
(W)     mov (1|M0)               f1.1<1>:uw    r84.5<0;1,0>:uw                  {F@2}
        sync.nop                             null                             {Compacted,$4.src}
(W)     mul (1|M0)               r5.3<1>:f     r5.0<0;1,0>:f     1.442695e+00:f               {F@1}
(W)     mad (1|M0)               r5.0<1>:f     r5.2<0;0>:f       r81.1<0;0>:f      r23.1<0>:f       {$4.dst}
(W)     math.exp (1|M0)          r81.0<1>:f    r5.3<0;1,0>:f                    {@2,$5}
(W&f1.1) sel (1|M0)              r5.2<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r5.0<1>:f     r21.0<0;1,0>:f    -r7.2<0;1,0>:f   {Compacted}
(W)     mov (1|M0)               f1.1<1>:uw    r84.4<0;1,0>:uw                  {F@2}
        sync.nop                             null                             {Compacted,$5.src}
(W)     mul (1|M0)               r5.3<1>:f     r5.0<0;1,0>:f     1.442695e+00:f               {F@1}
(W)     mad (1|M0)               r5.0<1>:f     r5.2<0;0>:f       r81.0<0;0>:f      r22.1<0>:f       {Compacted,$5.dst}
(W)     math.exp (1|M0)          r79.7<1>:f    r5.3<0;1,0>:f                    {@2,$6}
(W&f1.1) sel (1|M0)              r5.2<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r5.0<1>:f     r20.0<0;1,0>:f    -r7.2<0;1,0>:f   {Compacted}
(W)     mov (1|M0)               f1.1<1>:uw    r84.3<0;1,0>:uw                  {F@2}
        sync.nop                             null                             {Compacted,$6.src}
(W)     mul (1|M0)               r5.3<1>:f     r5.0<0;1,0>:f     1.442695e+00:f               {F@1}
(W)     mad (1|M0)               r5.0<1>:f     r5.2<0;0>:f       r79.7<0;0>:f      r21.1<0>:f       {$6.dst}
(W)     math.exp (1|M0)          r79.6<1>:f    r5.3<0;1,0>:f                    {@2,$7}
(W&f1.1) sel (1|M0)              r5.2<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r5.0<1>:f     r19.0<0;1,0>:f    -r7.2<0;1,0>:f   {Compacted}
(W)     mov (1|M0)               f1.1<1>:uw    r84.2<0;1,0>:uw                  {F@2}
        sync.nop                             null                             {Compacted,$7.src}
(W)     mul (1|M0)               r5.3<1>:f     r5.0<0;1,0>:f     1.442695e+00:f               {F@1}
(W)     mad (1|M0)               r5.0<1>:f     r5.2<0;0>:f       r79.6<0;0>:f      r20.1<0>:f       {$7.dst}
(W)     math.exp (1|M0)          r79.5<1>:f    r5.3<0;1,0>:f                    {@2,$8}
(W&f1.1) sel (1|M0)              r5.2<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r5.0<1>:f     r18.0<0;1,0>:f    -r7.2<0;1,0>:f   {Compacted}
(W)     mov (1|M0)               f1.1<1>:uw    r83.15<0;1,0>:uw                 {F@2}
        sync.nop                             null                             {Compacted,$8.src}
(W)     mul (1|M0)               r5.3<1>:f     r5.0<0;1,0>:f     1.442695e+00:f               {F@1}
(W)     mad (1|M0)               r5.0<1>:f     r5.2<0;0>:f       r79.5<0;0>:f      r19.1<0>:f       {$8.dst}
(W)     math.exp (1|M0)          r79.4<1>:f    r5.3<0;1,0>:f                    {@2,$9}
(W&f1.1) sel (1|M0)              r5.2<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r5.0<1>:f     r17.0<0;1,0>:f    -r7.2<0;1,0>:f   {Compacted}
(W)     mov (1|M0)               f1.1<1>:uw    r83.14<0;1,0>:uw                 {F@2}
        sync.nop                             null                             {Compacted,$9.src}
(W)     mul (1|M0)               r5.3<1>:f     r5.0<0;1,0>:f     1.442695e+00:f               {F@1}
(W)     mad (1|M0)               r5.0<1>:f     r5.2<0;0>:f       r79.4<0;0>:f      r18.1<0>:f       {$9.dst}
(W)     math.exp (1|M0)          r79.3<1>:f    r5.3<0;1,0>:f                    {@2,$10}
(W&f1.1) sel (1|M0)              r5.2<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r5.0<1>:f     r16.0<0;1,0>:f    -r7.2<0;1,0>:f   {Compacted}
(W)     mov (1|M0)               f1.1<1>:uw    r83.13<0;1,0>:uw                 {F@2}
        sync.nop                             null                             {Compacted,$10.src}
(W)     mul (1|M0)               r5.3<1>:f     r5.0<0;1,0>:f     1.442695e+00:f               {F@1}
(W)     mad (1|M0)               r5.0<1>:f     r5.2<0;0>:f       r79.3<0;0>:f      r17.1<0>:f       {$10.dst}
(W)     math.exp (1|M0)          r79.2<1>:f    r5.3<0;1,0>:f                    {@2,$11}
(W&f1.1) sel (1|M0)              r5.2<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r5.0<1>:f     r15.0<0;1,0>:f    -r7.2<0;1,0>:f   {Compacted}
(W)     mov (1|M0)               f1.1<1>:uw    r83.12<0;1,0>:uw                 {F@2}
        sync.nop                             null                             {Compacted,$11.src}
(W)     mul (1|M0)               r5.3<1>:f     r5.0<0;1,0>:f     1.442695e+00:f               {F@1}
(W)     mad (1|M0)               r5.0<1>:f     r5.2<0;0>:f       r79.2<0;0>:f      r16.1<0>:f       {$11.dst}
(W)     math.exp (1|M0)          r79.1<1>:f    r5.3<0;1,0>:f                    {@2,$12}
(W&f1.1) sel (1|M0)              r5.2<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r5.0<1>:f     r14.0<0;1,0>:f    -r7.2<0;1,0>:f   {Compacted}
(W)     mov (1|M0)               f1.1<1>:uw    r83.11<0;1,0>:uw                 {F@2}
        sync.nop                             null                             {Compacted,$12.src}
(W)     mul (1|M0)               r5.3<1>:f     r5.0<0;1,0>:f     1.442695e+00:f               {F@1}
(W)     mad (1|M0)               r5.0<1>:f     r5.2<0;0>:f       r79.1<0;0>:f      r15.1<0>:f       {$12.dst}
(W)     math.exp (1|M0)          r79.0<1>:f    r5.3<0;1,0>:f                    {@2,$13}
(W&f1.1) sel (1|M0)              r5.2<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r5.0<1>:f     r13.0<0;1,0>:f    -r7.2<0;1,0>:f   {Compacted}
(W)     mov (1|M0)               f1.1<1>:uw    r83.10<0;1,0>:uw                 {F@2}
        sync.nop                             null                             {Compacted,$13.src}
(W)     mul (1|M0)               r5.3<1>:f     r5.0<0;1,0>:f     1.442695e+00:f               {F@1}
(W)     mad (1|M0)               r5.0<1>:f     r5.2<0;0>:f       r79.0<0;0>:f      r14.1<0>:f       {Compacted,$13.dst}
(W)     math.exp (1|M0)          r5.7<1>:f     r5.3<0;1,0>:f                    {@2,$14}
        sync.nop                             null                             {Compacted,$14.dst}
(W&f1.1) sel (1|M0)              r7.4<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     mov (1|M0)               f1.1<1>:uw    r83.9<0;1,0>:uw                  {F@1}
(W)     mad (1|M0)               r7.3<1>:f     r7.4<0;0>:f       r5.7<0;0>:f       r13.1<0>:f      
(W)     mov (1|M0)               r4.2<1>:d     r4.4<0;1,0>:d                   
(W&f1.1) sel (1|M0)              r7.4<1>:f     r7.3<0;1,0>:f     r7.4<0;1,0>:f    {F@1}
(W)     add (1|M0)               r7.3<1>:f     r11.0<0;1,0>:f    -r7.2<0;1,0>:f  
(W)     mov (1|M0)               f1.1<1>:uw    r83.8<0;1,0>:uw                  {F@2}
(W)     mul (1|M0)               r7.5<1>:f     r7.3<0;1,0>:f     1.442695e+00:f               {F@1}
(W)     mad (1|M0)               r7.3<1>:f     r7.4<0;0>:f       r5.6<0;0>:f       r12.1<0>:f      
(W)     math.exp (1|M0)          r5.5<1>:f     r7.5<0;1,0>:f                    {@2,$15}
(W&f1.1) sel (1|M0)              r7.4<1>:f     r7.3<0;1,0>:f     r7.4<0;1,0>:f    {F@1}
(W)     add (1|M0)               r7.3<1>:f     r10.0<0;1,0>:f    -r7.2<0;1,0>:f  
(W)     mov (1|M0)               f1.1<1>:uw    r83.7<0;1,0>:uw                  {F@2}
        sync.nop                             null                             {Compacted,$15.src}
(W)     mul (1|M0)               r7.5<1>:f     r7.3<0;1,0>:f     1.442695e+00:f               {F@1}
(W)     mad (1|M0)               r7.3<1>:f     r7.4<0;0>:f       r5.5<0;0>:f       r11.1<0>:f       {$15.dst}
(W)     math.exp (1|M0)          r5.4<1>:f     r7.5<0;1,0>:f                    {@2,$0}
(W&f1.1) sel (1|M0)              r7.4<1>:f     r7.3<0;1,0>:f     r7.4<0;1,0>:f    {F@1}
(W)     add (1|M0)               r7.3<1>:f     r9.0<0;1,0>:f     -r7.2<0;1,0>:f  
(W)     mov (1|M0)               f1.1<1>:uw    r83.6<0;1,0>:uw                  {F@2}
(W)     mul (1|M0)               r7.3<1>:f     r7.3<0;1,0>:f     1.442695e+00:f               {F@1}
(W)     add (1|M0)               r7.5<1>:f     r8.0<0;1,0>:f     -r7.2<0;1,0>:f   {$0.src}
(W)     mad (1|M0)               r7.6<1>:f     r7.4<0;0>:f       r5.4<0;0>:f       r10.1<0>:f       {$0.dst}
(W)     math.exp (1|M0)          r5.3<1>:f     r7.3<0;1,0>:f                    {@3,$1}
        sync.nop                             null                             {Compacted,$1.src}
(W&f1.1) sel (1|M0)              r7.3<1>:f     r7.6<0;1,0>:f     r7.4<0;1,0>:f    {F@1}
(W)     mul (1|M0)               r7.4<1>:f     r7.5<0;1,0>:f     1.442695e+00:f              
        sync.nop                             null                             {Compacted,$1.dst}
(W)     mad (1|M0)               r7.5<1>:f     r7.3<0;0>:f       r5.3<0;0>:f       r9.1<0>:f        {F@2}
(W)     math.exp (1|M0)          r5.2<1>:f     r7.4<0;1,0>:f                    {@2,$2}
(W)     add (1|M0)               r7.4<1>:f     r7.0<0;1,0>:f     -r7.2<0;1,0>:f   {$2.src}
(W&f1.0) sel (1|M0)              r7.2<1>:f     r7.5<0;1,0>:f     r7.3<0;1,0>:f    {F@2}
(W)     mul (1|M0)               r7.3<1>:f     r7.4<0;1,0>:f     1.442695e+00:f               {F@2}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     mad (1|M0)               r7.4<1>:f     r7.2<0;0>:f       r5.2<0;0>:f       r8.1<0>:f        {F@2}
(W)     math.exp (1|M0)          r5.0<1>:f     r7.3<0;1,0>:f                    {@2,$3}
(W&f0.1) sel (1|M0)              r7.2<1>:f     r7.4<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
        sync.nop                             null                             {Compacted,$3.dst}
(W)     mad (1|M0)               r85.4<1>:f    r7.2<0;0>:f       r5.0<0;0>:f       r7.1<0>:f        {F@1}
(W&f0.0) sel (1|M0)              r85.4<1>:f    r85.4<0;1,0>:f    r7.2<0;1,0>:f    {F@1}
(W)     math.inv (1|M0)          r83.2<1>:f    r85.4<0;1,0>:f                   {@1,$4}
// Loop over the group's channels i (128 per trip): fold the segments' values with their scales.
L12192:
        add (16|M0)              r14.0<1>:d    r115.0<0;1,0>:d   r2.0<1;1,0>:d    {Compacted}
        shl (16|M0)              r12.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted,I@1}
        addc (8|M0)              r10.0<1>:ud   r12.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn,Compacted,I@1}
        shr (16|M0)              r14.0<1>:ud   r14.0<1;1,0>:ud   30:w              
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$5.src}
        addc (8|M8)              r11.0<1>:ud   r13.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn}
        add3 (8|M0)              r6.1<2>:ud    r16.0<1;0>:ud     r14.0<1;0>:ud     r4.0<0>:ud       {I@2}
        mov (8|M8)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r6.0<2>:d     r10.0<1;1,0>:d                  
        add3 (8|M8)              r8.1<2>:ud    r12.0<1;0>:ud     r15.0<1;0>:ud     r4.0<0>:ud       {I@2}
        add (16|M0)              r14.0<1>:d    r114.0<0;1,0>:d   r2.0<1;1,0>:d    {Compacted}
        shl (16|M0)              r12.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted,I@1}
        addc (8|M0)              r10.0<1>:ud   r12.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn,Compacted,I@1}
        mov (8|M8)               r8.0<2>:d     r11.0<1;1,0>:d                  
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r13.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn}
        shr (16|M0)              r14.0<1>:ud   r14.0<1;1,0>:ud   30:w              
        mov (8|M8)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
// Load one segment's value at channel i.
        send.ugm (16|M0)         r77      r6      null:0  0x0            0x08200580           {A@5,$6} // wr:4+0, rd:2; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$6.src}
        add3 (8|M0)              r6.1<2>:ud    r16.0<1;0>:ud     r14.0<1;0>:ud     r4.0<0>:ud       {I@2}
        add3 (8|M8)              r8.1<2>:ud    r12.0<1;0>:ud     r15.0<1;0>:ud     r4.0<0>:ud       {I@2}
        add (16|M0)              r14.0<1>:d    r113.0<0;1,0>:d   r2.0<1;1,0>:d    {Compacted}
        shl (16|M0)              r12.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted,I@1}
        mov (8|M0)               r6.0<2>:d     r10.0<1;1,0>:d                  
        addc (8|M0)              r10.0<1>:ud   r12.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M8)               r8.0<2>:d     r11.0<1;1,0>:d                  
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r13.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn}
        shr (16|M0)              r14.0<1>:ud   r14.0<1;1,0>:ud   30:w              
        mov (8|M8)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
// Load one segment's value at channel i.
        send.ugm (16|M0)         r75      r6      null:0  0x0            0x08200580           {A@5,$7} // wr:4+0, rd:2; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$7.src}
        add3 (8|M0)              r6.1<2>:ud    r16.0<1;0>:ud     r14.0<1;0>:ud     r4.0<0>:ud       {I@2}
        add3 (8|M8)              r8.1<2>:ud    r12.0<1;0>:ud     r15.0<1;0>:ud     r4.0<0>:ud       {I@2}
        add (16|M0)              r14.0<1>:d    r112.0<0;1,0>:d   r2.0<1;1,0>:d    {Compacted}
        shl (16|M0)              r12.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted,I@1}
        mov (8|M0)               r6.0<2>:d     r10.0<1;1,0>:d                  
        addc (8|M0)              r10.0<1>:ud   r12.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M8)               r8.0<2>:d     r11.0<1;1,0>:d                  
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r13.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn}
        shr (16|M0)              r14.0<1>:ud   r14.0<1;1,0>:ud   30:w              
        mov (8|M8)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
// Load one segment's value at channel i.
        send.ugm (16|M0)         r73      r6      null:0  0x0            0x08200580           {A@5,$8} // wr:4+0, rd:2; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$8.src}
        add3 (8|M0)              r6.1<2>:ud    r16.0<1;0>:ud     r14.0<1;0>:ud     r4.0<0>:ud       {I@2}
        add3 (8|M8)              r8.1<2>:ud    r12.0<1;0>:ud     r15.0<1;0>:ud     r4.0<0>:ud       {I@2}
        add (16|M0)              r14.0<1>:d    r111.0<0;1,0>:d   r2.0<1;1,0>:d    {Compacted}
        shl (16|M0)              r12.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted,I@1}
        mov (8|M0)               r6.0<2>:d     r10.0<1;1,0>:d                  
        addc (8|M0)              r10.0<1>:ud   r12.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M8)               r8.0<2>:d     r11.0<1;1,0>:d                  
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r13.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn}
        shr (16|M0)              r14.0<1>:ud   r14.0<1;1,0>:ud   30:w              
        mov (8|M8)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
// Load one segment's value at channel i.
        send.ugm (16|M0)         r71      r6      null:0  0x0            0x08200580           {A@5,$9} // wr:4+0, rd:2; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$9.src}
        add3 (8|M0)              r6.1<2>:ud    r16.0<1;0>:ud     r14.0<1;0>:ud     r4.0<0>:ud       {I@2}
        add3 (8|M8)              r8.1<2>:ud    r12.0<1;0>:ud     r15.0<1;0>:ud     r4.0<0>:ud       {I@2}
        add (16|M0)              r14.0<1>:d    r110.0<0;1,0>:d   r2.0<1;1,0>:d    {Compacted}
        shl (16|M0)              r12.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted,I@1}
        mov (8|M0)               r6.0<2>:d     r10.0<1;1,0>:d                  
        addc (8|M0)              r10.0<1>:ud   r12.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M8)               r8.0<2>:d     r11.0<1;1,0>:d                  
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r13.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn}
        shr (16|M0)              r14.0<1>:ud   r14.0<1;1,0>:ud   30:w              
        mov (8|M8)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
// Load one segment's value at channel i.
        send.ugm (16|M0)         r69      r6      null:0  0x0            0x08200580           {A@5,$10} // wr:4+0, rd:2; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$10.src}
        add3 (8|M0)              r6.1<2>:ud    r16.0<1;0>:ud     r14.0<1;0>:ud     r4.0<0>:ud       {I@2}
        add3 (8|M8)              r8.1<2>:ud    r12.0<1;0>:ud     r15.0<1;0>:ud     r4.0<0>:ud       {I@2}
        add (16|M0)              r14.0<1>:d    r109.0<0;1,0>:d   r2.0<1;1,0>:d    {Compacted}
        shl (16|M0)              r12.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted,I@1}
        mov (8|M0)               r6.0<2>:d     r10.0<1;1,0>:d                  
        addc (8|M0)              r10.0<1>:ud   r12.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M8)               r8.0<2>:d     r11.0<1;1,0>:d                  
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r13.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn}
        shr (16|M0)              r14.0<1>:ud   r14.0<1;1,0>:ud   30:w              
        mov (8|M8)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
// Load one segment's value at channel i.
        send.ugm (16|M0)         r67      r6      null:0  0x0            0x08200580           {A@5,$11} // wr:4+0, rd:2; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$11.src}
        add3 (8|M0)              r6.1<2>:ud    r16.0<1;0>:ud     r14.0<1;0>:ud     r4.0<0>:ud       {I@2}
        add3 (8|M8)              r8.1<2>:ud    r12.0<1;0>:ud     r15.0<1;0>:ud     r4.0<0>:ud       {I@2}
        add (16|M0)              r14.0<1>:d    r108.0<0;1,0>:d   r2.0<1;1,0>:d    {Compacted}
        shl (16|M0)              r12.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted,I@1}
        mov (8|M0)               r6.0<2>:d     r10.0<1;1,0>:d                  
        addc (8|M0)              r10.0<1>:ud   r12.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M8)               r8.0<2>:d     r11.0<1;1,0>:d                  
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r13.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn}
        shr (16|M0)              r14.0<1>:ud   r14.0<1;1,0>:ud   30:w              
        mov (8|M8)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
// Load one segment's value at channel i.
        send.ugm (16|M0)         r65      r6      null:0  0x0            0x08200580           {A@5,$12} // wr:4+0, rd:2; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$12.src}
        add3 (8|M0)              r6.1<2>:ud    r16.0<1;0>:ud     r14.0<1;0>:ud     r4.0<0>:ud       {I@2}
        add3 (8|M8)              r8.1<2>:ud    r12.0<1;0>:ud     r15.0<1;0>:ud     r4.0<0>:ud       {I@2}
        add (16|M0)              r14.0<1>:d    r107.0<0;1,0>:d   r2.0<1;1,0>:d    {Compacted}
        shl (16|M0)              r12.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted,I@1}
        mov (8|M0)               r6.0<2>:d     r10.0<1;1,0>:d                  
        addc (8|M0)              r10.0<1>:ud   r12.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M8)               r8.0<2>:d     r11.0<1;1,0>:d                  
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r13.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn}
        shr (16|M0)              r14.0<1>:ud   r14.0<1;1,0>:ud   30:w              
        mov (8|M8)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
// Load one segment's value at channel i.
        send.ugm (16|M0)         r63      r6      null:0  0x0            0x08200580           {A@5,$13} // wr:4+0, rd:2; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$13.src}
        add3 (8|M0)              r6.1<2>:ud    r16.0<1;0>:ud     r14.0<1;0>:ud     r4.0<0>:ud       {I@2}
        add3 (8|M8)              r8.1<2>:ud    r12.0<1;0>:ud     r15.0<1;0>:ud     r4.0<0>:ud       {I@2}
        add (16|M0)              r14.0<1>:d    r106.0<0;1,0>:d   r2.0<1;1,0>:d    {Compacted}
        shl (16|M0)              r12.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted,I@1}
        mov (8|M0)               r6.0<2>:d     r10.0<1;1,0>:d                  
        addc (8|M0)              r10.0<1>:ud   r12.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M8)               r8.0<2>:d     r11.0<1;1,0>:d                  
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r13.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn}
        shr (16|M0)              r14.0<1>:ud   r14.0<1;1,0>:ud   30:w              
        mov (8|M8)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
// Load one segment's value at channel i.
        send.ugm (16|M0)         r56      r6      null:0  0x0            0x08200580           {A@5,$14} // wr:4+0, rd:2; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$14.src}
        add3 (8|M0)              r6.1<2>:ud    r16.0<1;0>:ud     r14.0<1;0>:ud     r4.0<0>:ud       {I@2}
        add3 (8|M8)              r8.1<2>:ud    r12.0<1;0>:ud     r15.0<1;0>:ud     r4.0<0>:ud       {I@2}
        add (16|M0)              r14.0<1>:d    r105.0<0;1,0>:d   r2.0<1;1,0>:d    {Compacted}
        shl (16|M0)              r12.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted,I@1}
        mov (8|M0)               r6.0<2>:d     r10.0<1;1,0>:d                  
        addc (8|M0)              r10.0<1>:ud   r12.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M8)               r8.0<2>:d     r11.0<1;1,0>:d                  
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r13.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn}
        shr (16|M0)              r14.0<1>:ud   r14.0<1;1,0>:ud   30:w              
        mov (8|M8)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
// Load one segment's value at channel i.
        send.ugm (16|M0)         r54      r6      null:0  0x0            0x08200580           {A@5,$15} // wr:4+0, rd:2; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$15.src}
        add3 (8|M0)              r6.1<2>:ud    r16.0<1;0>:ud     r14.0<1;0>:ud     r4.0<0>:ud       {I@2}
        add3 (8|M8)              r8.1<2>:ud    r12.0<1;0>:ud     r15.0<1;0>:ud     r4.0<0>:ud       {I@2}
        add (16|M0)              r14.0<1>:d    r104.0<0;1,0>:d   r2.0<1;1,0>:d    {Compacted}
        shl (16|M0)              r12.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted,I@1}
        mov (8|M0)               r6.0<2>:d     r10.0<1;1,0>:d                  
        addc (8|M0)              r10.0<1>:ud   r12.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M8)               r8.0<2>:d     r11.0<1;1,0>:d                  
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r13.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn}
        shr (16|M0)              r14.0<1>:ud   r14.0<1;1,0>:ud   30:w              
        mov (8|M8)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
// Load one segment's value at channel i.
        send.ugm (16|M0)         r52      r6      null:0  0x0            0x08200580           {A@5,$0} // wr:4+0, rd:2; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$0.src}
        add3 (8|M0)              r6.1<2>:ud    r16.0<1;0>:ud     r14.0<1;0>:ud     r4.0<0>:ud       {I@2}
        add3 (8|M8)              r8.1<2>:ud    r12.0<1;0>:ud     r15.0<1;0>:ud     r4.0<0>:ud       {I@2}
        add (16|M0)              r14.0<1>:d    r103.0<0;1,0>:d   r2.0<1;1,0>:d    {Compacted}
        shl (16|M0)              r12.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted,I@1}
        mov (8|M0)               r6.0<2>:d     r10.0<1;1,0>:d                  
        addc (8|M0)              r10.0<1>:ud   r12.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M8)               r8.0<2>:d     r11.0<1;1,0>:d                  
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r13.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn}
        shr (16|M0)              r14.0<1>:ud   r14.0<1;1,0>:ud   30:w              
        mov (8|M8)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
// Load one segment's value at channel i.
        send.ugm (16|M0)         r50      r6      null:0  0x0            0x08200580           {A@5,$1} // wr:4+0, rd:2; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$1.src}
        add3 (8|M0)              r6.1<2>:ud    r16.0<1;0>:ud     r14.0<1;0>:ud     r4.0<0>:ud       {I@2}
        add3 (8|M8)              r8.1<2>:ud    r12.0<1;0>:ud     r15.0<1;0>:ud     r4.0<0>:ud       {I@2}
        add (16|M0)              r14.0<1>:d    r102.0<0;1,0>:d   r2.0<1;1,0>:d    {Compacted}
        shl (16|M0)              r12.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted,I@1}
        mov (8|M0)               r6.0<2>:d     r10.0<1;1,0>:d                  
        addc (8|M0)              r10.0<1>:ud   r12.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M8)               r8.0<2>:d     r11.0<1;1,0>:d                  
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r13.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn}
        shr (16|M0)              r14.0<1>:ud   r14.0<1;1,0>:ud   30:w              
        mov (8|M8)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
// Load one segment's value at channel i.
        send.ugm (16|M0)         r48      r6      null:0  0x0            0x08200580           {A@5,$2} // wr:4+0, rd:2; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$2.src}
        add3 (8|M0)              r6.1<2>:ud    r16.0<1;0>:ud     r14.0<1;0>:ud     r4.0<0>:ud       {I@2}
        add3 (8|M8)              r8.1<2>:ud    r12.0<1;0>:ud     r15.0<1;0>:ud     r4.0<0>:ud       {I@2}
        add (16|M0)              r14.0<1>:d    r101.0<0;1,0>:d   r2.0<1;1,0>:d    {Compacted}
        shl (16|M0)              r12.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted,I@1}
        mov (8|M0)               r6.0<2>:d     r10.0<1;1,0>:d                  
        addc (8|M0)              r10.0<1>:ud   r12.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M8)               r8.0<2>:d     r11.0<1;1,0>:d                  
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r13.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn}
        shr (16|M0)              r14.0<1>:ud   r14.0<1;1,0>:ud   30:w              
        mov (8|M8)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
// Load one segment's value at channel i.
        send.ugm (16|M0)         r46      r6      null:0  0x0            0x08200580           {A@5,$3} // wr:4+0, rd:2; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$3.src}
        add3 (8|M0)              r6.1<2>:ud    r16.0<1;0>:ud     r14.0<1;0>:ud     r4.0<0>:ud       {I@2}
        add3 (8|M8)              r8.1<2>:ud    r12.0<1;0>:ud     r15.0<1;0>:ud     r4.0<0>:ud       {I@2}
        add (16|M0)              r14.0<1>:d    r100.0<0;1,0>:d   r2.0<1;1,0>:d    {Compacted}
        shl (16|M0)              r12.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted,I@1}
        mov (8|M0)               r6.0<2>:d     r10.0<1;1,0>:d                  
        addc (8|M0)              r10.0<1>:ud   r12.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M8)               r8.0<2>:d     r11.0<1;1,0>:d                  
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r13.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn}
        shr (16|M0)              r14.0<1>:ud   r14.0<1;1,0>:ud   30:w              
        mov (8|M8)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
// Load one segment's value at channel i.
        send.ugm (16|M0)         r44      r6      null:0  0x0            0x08200580           {A@5,$4} // wr:4+0, rd:2; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$4.src}
        add3 (8|M0)              r6.1<2>:ud    r16.0<1;0>:ud     r14.0<1;0>:ud     r4.0<0>:ud       {I@2}
        add3 (8|M8)              r8.1<2>:ud    r12.0<1;0>:ud     r15.0<1;0>:ud     r4.0<0>:ud       {I@2}
        add (16|M0)              r14.0<1>:d    r99.0<0;1,0>:d    r2.0<1;1,0>:d    {Compacted}
        shl (16|M0)              r12.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted,I@1}
        mov (8|M0)               r6.0<2>:d     r10.0<1;1,0>:d                  
        addc (8|M0)              r10.0<1>:ud   r12.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M8)               r8.0<2>:d     r11.0<1;1,0>:d                  
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r13.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn}
        shr (16|M0)              r14.0<1>:ud   r14.0<1;1,0>:ud   30:w              
        mov (8|M8)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
// Load one segment's value at channel i.
        send.ugm (16|M0)         r42      r6      null:0  0x0            0x08200580           {A@5,$5} // wr:4+0, rd:2; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$5.src}
        add3 (8|M0)              r6.1<2>:ud    r16.0<1;0>:ud     r14.0<1;0>:ud     r4.0<0>:ud       {I@2}
        add3 (8|M8)              r8.1<2>:ud    r12.0<1;0>:ud     r15.0<1;0>:ud     r4.0<0>:ud       {I@2}
        add (16|M0)              r14.0<1>:d    r98.0<0;1,0>:d    r2.0<1;1,0>:d    {Compacted}
        shl (16|M0)              r12.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted,I@1}
        mov (8|M0)               r6.0<2>:d     r10.0<1;1,0>:d                  
        addc (8|M0)              r10.0<1>:ud   r12.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M8)               r8.0<2>:d     r11.0<1;1,0>:d                  
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r13.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn}
        shr (16|M0)              r14.0<1>:ud   r14.0<1;1,0>:ud   30:w              
        mov (8|M8)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
// Load one segment's value at channel i.
        send.ugm (16|M0)         r40      r6      null:0  0x0            0x08200580           {A@5,$6} // wr:4+0, rd:2; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$6.src}
        add3 (8|M0)              r6.1<2>:ud    r16.0<1;0>:ud     r14.0<1;0>:ud     r4.0<0>:ud       {I@2}
        add3 (8|M8)              r8.1<2>:ud    r12.0<1;0>:ud     r15.0<1;0>:ud     r4.0<0>:ud       {I@2}
        add (16|M0)              r14.0<1>:d    r97.0<0;1,0>:d    r2.0<1;1,0>:d    {Compacted}
        shl (16|M0)              r12.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted,I@1}
        mov (8|M0)               r6.0<2>:d     r10.0<1;1,0>:d                  
        addc (8|M0)              r10.0<1>:ud   r12.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M8)               r8.0<2>:d     r11.0<1;1,0>:d                  
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r13.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn}
        shr (16|M0)              r14.0<1>:ud   r14.0<1;1,0>:ud   30:w              
        mov (8|M8)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
// Load one segment's value at channel i.
        send.ugm (16|M0)         r38      r6      null:0  0x0            0x08200580           {A@5,$7} // wr:4+0, rd:2; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$7.src}
        add3 (8|M0)              r6.1<2>:ud    r16.0<1;0>:ud     r14.0<1;0>:ud     r4.0<0>:ud       {I@2}
        add3 (8|M8)              r8.1<2>:ud    r12.0<1;0>:ud     r15.0<1;0>:ud     r4.0<0>:ud       {I@2}
        add (16|M0)              r14.0<1>:d    r96.0<0;1,0>:d    r2.0<1;1,0>:d    {Compacted}
        shl (16|M0)              r12.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted,I@1}
        mov (8|M0)               r6.0<2>:d     r10.0<1;1,0>:d                  
        addc (8|M0)              r10.0<1>:ud   r12.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M8)               r8.0<2>:d     r11.0<1;1,0>:d                  
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r13.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn}
        shr (16|M0)              r14.0<1>:ud   r14.0<1;1,0>:ud   30:w              
        mov (8|M8)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
// Load one segment's value at channel i.
        send.ugm (16|M0)         r36      r6      null:0  0x0            0x08200580           {A@5,$8} // wr:4+0, rd:2; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$8.src}
        add3 (8|M0)              r6.1<2>:ud    r16.0<1;0>:ud     r14.0<1;0>:ud     r4.0<0>:ud       {I@2}
        add3 (8|M8)              r8.1<2>:ud    r12.0<1;0>:ud     r15.0<1;0>:ud     r4.0<0>:ud       {I@2}
        add (16|M0)              r14.0<1>:d    r95.0<0;1,0>:d    r2.0<1;1,0>:d    {Compacted}
        shl (16|M0)              r12.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted,I@1}
        mov (8|M0)               r6.0<2>:d     r10.0<1;1,0>:d                  
        addc (8|M0)              r10.0<1>:ud   r12.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M8)               r8.0<2>:d     r11.0<1;1,0>:d                  
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r13.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn}
        shr (16|M0)              r14.0<1>:ud   r14.0<1;1,0>:ud   30:w              
        mov (8|M8)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
// Load one segment's value at channel i.
        send.ugm (16|M0)         r34      r6      null:0  0x0            0x08200580           {A@5,$9} // wr:4+0, rd:2; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$9.src}
        add3 (8|M0)              r6.1<2>:ud    r16.0<1;0>:ud     r14.0<1;0>:ud     r4.0<0>:ud       {I@2}
        add3 (8|M8)              r8.1<2>:ud    r12.0<1;0>:ud     r15.0<1;0>:ud     r4.0<0>:ud       {I@2}
        add (16|M0)              r14.0<1>:d    r94.0<0;1,0>:d    r2.0<1;1,0>:d    {Compacted}
        shl (16|M0)              r12.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted,I@1}
        mov (8|M0)               r6.0<2>:d     r10.0<1;1,0>:d                  
        addc (8|M0)              r10.0<1>:ud   r12.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M8)               r8.0<2>:d     r11.0<1;1,0>:d                  
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r13.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn}
        shr (16|M0)              r14.0<1>:ud   r14.0<1;1,0>:ud   30:w              
        mov (8|M8)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
// Load one segment's value at channel i.
        send.ugm (16|M0)         r32      r6      null:0  0x0            0x08200580           {A@5,$10} // wr:4+0, rd:2; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$10.src}
        add3 (8|M0)              r6.1<2>:ud    r16.0<1;0>:ud     r14.0<1;0>:ud     r4.0<0>:ud       {I@2}
        add3 (8|M8)              r8.1<2>:ud    r12.0<1;0>:ud     r15.0<1;0>:ud     r4.0<0>:ud       {I@2}
        add (16|M0)              r14.0<1>:d    r93.0<0;1,0>:d    r2.0<1;1,0>:d    {Compacted}
        shl (16|M0)              r12.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted,I@1}
        mov (8|M0)               r6.0<2>:d     r10.0<1;1,0>:d                  
        addc (8|M0)              r10.0<1>:ud   r12.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M8)               r8.0<2>:d     r11.0<1;1,0>:d                  
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r13.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn}
        shr (16|M0)              r14.0<1>:ud   r14.0<1;1,0>:ud   30:w              
        mov (8|M8)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
// Load one segment's value at channel i.
        send.ugm (16|M0)         r30      r6      null:0  0x0            0x08200580           {A@5,$11} // wr:4+0, rd:2; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$11.src}
        add3 (8|M0)              r6.1<2>:ud    r16.0<1;0>:ud     r14.0<1;0>:ud     r4.0<0>:ud       {I@2}
        add3 (8|M8)              r8.1<2>:ud    r12.0<1;0>:ud     r15.0<1;0>:ud     r4.0<0>:ud       {I@2}
        add (16|M0)              r14.0<1>:d    r92.0<0;1,0>:d    r2.0<1;1,0>:d    {Compacted}
        shl (16|M0)              r12.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted,I@1}
        mov (8|M0)               r6.0<2>:d     r10.0<1;1,0>:d                  
        addc (8|M0)              r10.0<1>:ud   r12.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M8)               r8.0<2>:d     r11.0<1;1,0>:d                  
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r13.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn}
        shr (16|M0)              r14.0<1>:ud   r14.0<1;1,0>:ud   30:w              
        mov (8|M8)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
// Load one segment's value at channel i.
        send.ugm (16|M0)         r28      r6      null:0  0x0            0x08200580           {A@5,$12} // wr:4+0, rd:2; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$12.src}
        add3 (8|M0)              r6.1<2>:ud    r16.0<1;0>:ud     r14.0<1;0>:ud     r4.0<0>:ud       {I@2}
        add3 (8|M8)              r8.1<2>:ud    r12.0<1;0>:ud     r15.0<1;0>:ud     r4.0<0>:ud       {I@2}
        add (16|M0)              r14.0<1>:d    r91.0<0;1,0>:d    r2.0<1;1,0>:d    {Compacted}
        shl (16|M0)              r12.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted,I@1}
        mov (8|M0)               r6.0<2>:d     r10.0<1;1,0>:d                  
        addc (8|M0)              r10.0<1>:ud   r12.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M8)               r8.0<2>:d     r11.0<1;1,0>:d                  
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r13.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn}
        shr (16|M0)              r14.0<1>:ud   r14.0<1;1,0>:ud   30:w              
        mov (8|M8)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
// Load one segment's value at channel i.
        send.ugm (16|M0)         r26      r6      null:0  0x0            0x08200580           {A@5,$13} // wr:4+0, rd:2; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$13.src}
        add3 (8|M0)              r6.1<2>:ud    r16.0<1;0>:ud     r14.0<1;0>:ud     r4.0<0>:ud       {I@2}
        add3 (8|M8)              r8.1<2>:ud    r12.0<1;0>:ud     r15.0<1;0>:ud     r4.0<0>:ud       {I@2}
        add (16|M0)              r14.0<1>:d    r90.0<0;1,0>:d    r2.0<1;1,0>:d    {Compacted}
        shl (16|M0)              r12.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted,I@1}
        mov (8|M0)               r6.0<2>:d     r10.0<1;1,0>:d                  
        addc (8|M0)              r10.0<1>:ud   r12.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M8)               r8.0<2>:d     r11.0<1;1,0>:d                  
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r13.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn}
        shr (16|M0)              r14.0<1>:ud   r14.0<1;1,0>:ud   30:w              
        mov (8|M8)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
// Load one segment's value at channel i.
        send.ugm (16|M0)         r24      r6      null:0  0x0            0x08200580           {A@5,$14} // wr:4+0, rd:2; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$14.src}
        add3 (8|M0)              r6.1<2>:ud    r16.0<1;0>:ud     r14.0<1;0>:ud     r4.0<0>:ud       {I@2}
        add3 (8|M8)              r8.1<2>:ud    r12.0<1;0>:ud     r15.0<1;0>:ud     r4.0<0>:ud       {I@2}
        add (16|M0)              r14.0<1>:d    r89.0<0;1,0>:d    r2.0<1;1,0>:d    {Compacted}
        shl (16|M0)              r12.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted,I@1}
        mov (8|M0)               r6.0<2>:d     r10.0<1;1,0>:d                  
        addc (8|M0)              r10.0<1>:ud   r12.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M8)               r8.0<2>:d     r11.0<1;1,0>:d                  
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r13.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn}
        shr (16|M0)              r14.0<1>:ud   r14.0<1;1,0>:ud   30:w              
        mov (8|M8)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
// Load one segment's value at channel i.
        send.ugm (16|M0)         r22      r6      null:0  0x0            0x08200580           {A@5,$15} // wr:4+0, rd:2; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$15.src}
        add3 (8|M0)              r6.1<2>:ud    r16.0<1;0>:ud     r14.0<1;0>:ud     r4.0<0>:ud       {I@2}
        add3 (8|M8)              r8.1<2>:ud    r12.0<1;0>:ud     r15.0<1;0>:ud     r4.0<0>:ud       {I@2}
        add (16|M0)              r14.0<1>:d    r88.0<0;1,0>:d    r2.0<1;1,0>:d    {Compacted}
        shl (16|M0)              r12.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted,I@1}
        mov (8|M0)               r6.0<2>:d     r10.0<1;1,0>:d                  
        addc (8|M0)              r10.0<1>:ud   r12.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M8)               r8.0<2>:d     r11.0<1;1,0>:d                  
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r13.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn}
        shr (16|M0)              r14.0<1>:ud   r14.0<1;1,0>:ud   30:w              
        mov (8|M8)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
// Load one segment's value at channel i.
        send.ugm (16|M0)         r20      r6      null:0  0x0            0x08200580           {A@5,$0} // wr:4+0, rd:2; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$0.src}
        add3 (8|M0)              r6.1<2>:ud    r16.0<1;0>:ud     r14.0<1;0>:ud     r4.0<0>:ud       {I@2}
        add3 (8|M8)              r8.1<2>:ud    r12.0<1;0>:ud     r15.0<1;0>:ud     r4.0<0>:ud       {I@2}
        add (16|M0)              r14.0<1>:d    r87.0<0;1,0>:d    r2.0<1;1,0>:d    {Compacted}
        shl (16|M0)              r12.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted,I@1}
        mov (8|M0)               r6.0<2>:d     r10.0<1;1,0>:d                  
        addc (8|M0)              r10.0<1>:ud   r12.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M8)               r8.0<2>:d     r11.0<1;1,0>:d                  
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r13.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn}
        shr (16|M0)              r14.0<1>:ud   r14.0<1;1,0>:ud   30:w              
        mov (8|M8)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
// Load one segment's value at channel i.
        send.ugm (16|M0)         r18      r6      null:0  0x0            0x08200580           {A@5,$1} // wr:4+0, rd:2; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$1.src}
        add3 (8|M0)              r6.1<2>:ud    r16.0<1;0>:ud     r14.0<1;0>:ud     r4.0<0>:ud       {I@2}
        add3 (8|M8)              r8.1<2>:ud    r12.0<1;0>:ud     r15.0<1;0>:ud     r4.0<0>:ud       {I@2}
        add (16|M0)              r14.0<1>:d    r86.0<0;1,0>:d    r2.0<1;1,0>:d    {Compacted}
        shl (16|M0)              r12.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted,I@1}
        mov (8|M0)               r6.0<2>:d     r10.0<1;1,0>:d                  
        addc (8|M0)              r10.0<1>:ud   r12.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M8)               r8.0<2>:d     r11.0<1;1,0>:d                  
        mov (8|M0)               r58.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r13.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn}
        shr (16|M0)              r14.0<1>:ud   r14.0<1;1,0>:ud   30:w              
        mov (8|M8)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
// Load one segment's value at channel i.
        send.ugm (16|M0)         r16      r6      null:0  0x0            0x08200580           {A@5,$2} // wr:4+0, rd:2; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$2.src}
        add3 (8|M0)              r6.1<2>:ud    r58.0<1;0>:ud     r14.0<1;0>:ud     r4.0<0>:ud       {I@2}
        add3 (8|M8)              r8.1<2>:ud    r12.0<1;0>:ud     r15.0<1;0>:ud     r4.0<0>:ud       {I@2}
        add (16|M0)              r14.0<1>:d    r85.0<0;1,0>:d    r2.0<1;1,0>:d    {Compacted}
        shl (16|M0)              r12.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted,I@1}
        mov (8|M0)               r6.0<2>:d     r10.0<1;1,0>:d                  
        addc (8|M0)              r10.0<1>:ud   r12.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M8)               r8.0<2>:d     r11.0<1;1,0>:d                  
        mov (8|M0)               r62.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r13.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn}
        shr (16|M0)              r14.0<1>:ud   r14.0<1;1,0>:ud   30:w              
        mov (8|M8)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
// Load one segment's value at channel i.
        send.ugm (16|M0)         r58      r6      null:0  0x0            0x08200580           {A@5,$3} // wr:4+0, rd:2; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$3.src}
        add3 (8|M0)              r6.1<2>:ud    r62.0<1;0>:ud     r14.0<1;0>:ud     r4.0<0>:ud       {I@2}
        add3 (8|M8)              r8.1<2>:ud    r12.0<1;0>:ud     r15.0<1;0>:ud     r4.0<0>:ud       {I@2}
        add (16|M0)              r14.0<1>:d    r84.0<0;1,0>:d    r2.0<1;1,0>:d    {Compacted}
        shl (16|M0)              r12.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted,I@1}
        mov (8|M0)               r6.0<2>:d     r10.0<1;1,0>:d                  
        addc (8|M0)              r10.0<1>:ud   r12.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M8)               r8.0<2>:d     r11.0<1;1,0>:d                  
        mov (8|M0)               r80.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r13.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               f1.1<1>:uw    r85.6<0;1,0>:uw                 
        shr (16|M0)              r14.0<1>:ud   r14.0<1;1,0>:ud   30:w              
        mov (8|M8)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
// Load one segment's value at channel i.
        send.ugm (16|M0)         r61      r6      null:0  0x0            0x08200580           {A@6,$4} // wr:4+0, rd:2; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$4.src}
        add3 (8|M0)              r6.1<2>:ud    r80.0<1;0>:ud     r14.0<1;0>:ud     r4.0<0>:ud       {I@2}
        add3 (8|M8)              r8.1<2>:ud    r12.0<1;0>:ud     r15.0<1;0>:ud     r4.0<0>:ud       {I@2}
        mov (8|M0)               r6.0<2>:d     r10.0<1;1,0>:d                  
        mov (8|M8)               r8.0<2>:d     r11.0<1;1,0>:d                  
        add (16|M0)              r14.0<1>:d    r117.0<0;1,0>:d   r2.0<1;1,0>:d    {Compacted}
// Load one segment's value at channel i.
        send.ugm (16|M0)         r10      r6      null:0  0x0            0x08200580           {A@2,$6} // wr:4+0, rd:2; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$6.dst}
        mad (16|M0)              r6.0<1>:f     r83.1<0;0>:f      r77.0<1;0>:f      r83.0<0>:f       {Compacted,$4.dst}
(f1.1)  mov (16|M0)              r6.0<1>:f     0.0:f                               {Compacted}
(W)     mov (1|M0)               f1.1<1>:uw    r85.5<0;1,0>:uw                  {F@1}
        mad (16|M0)              r8.0<1>:f     r6.0<1;0>:f       r75.0<1;0>:f      r82.7<0>:f       {Compacted,$7.dst}
        shl (16|M0)              r12.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted,I@2}
(~f1.1) mov (16|M0)              r8.0<1>:f     r6.0<1;1,0>:f                   
(W)     mov (1|M0)               f1.1<1>:uw    r85.4<0;1,0>:uw                  {F@1}
        mad (16|M0)              r6.0<1>:f     r8.0<1;0>:f       r73.0<1;0>:f      r82.6<0>:f       {Compacted,$8.dst}
        shr (16|M0)              r14.0<1>:ud   r14.0<1;1,0>:ud   30:w              
(~f1.1) mov (16|M0)              r6.0<1>:f     r8.0<1;1,0>:f                   
(W)     mov (1|M0)               f1.1<1>:uw    r85.3<0;1,0>:uw                  {F@1}
        mad (16|M0)              r8.0<1>:f     r6.0<1;0>:f       r71.0<1;0>:f      r82.5<0>:f       {Compacted,$9.dst}
(~f1.1) mov (16|M0)              r8.0<1>:f     r6.0<1;1,0>:f                   
(W)     mov (1|M0)               f1.1<1>:uw    r85.2<0;1,0>:uw                  {F@1}
        mad (16|M0)              r6.0<1>:f     r8.0<1;0>:f       r69.0<1;0>:f      r82.4<0>:f       {Compacted,$10.dst}
(~f1.1) mov (16|M0)              r6.0<1>:f     r8.0<1;1,0>:f                   
(W)     mov (1|M0)               f1.1<1>:uw    r84.15<0;1,0>:uw                 {F@1}
        mad (16|M0)              r8.0<1>:f     r6.0<1;0>:f       r67.0<1;0>:f      r82.3<0>:f       {Compacted,$11.dst}
(~f1.1) mov (16|M0)              r8.0<1>:f     r6.0<1;1,0>:f                   
(W)     mov (1|M0)               f1.1<1>:uw    r84.14<0;1,0>:uw                 {F@1}
        mad (16|M0)              r6.0<1>:f     r8.0<1;0>:f       r65.0<1;0>:f      r82.2<0>:f       {Compacted,$12.dst}
(~f1.1) mov (16|M0)              r6.0<1>:f     r8.0<1;1,0>:f                   
(W)     mov (1|M0)               f1.1<1>:uw    r84.13<0;1,0>:uw                 {F@1}
        mad (16|M0)              r8.0<1>:f     r6.0<1;0>:f       r63.0<1;0>:f      r82.1<0>:f       {Compacted,$13.dst}
(~f1.1) mov (16|M0)              r8.0<1>:f     r6.0<1;1,0>:f                   
(W)     mov (1|M0)               f1.1<1>:uw    r84.12<0;1,0>:uw                 {F@1}
        mad (16|M0)              r6.0<1>:f     r8.0<1;0>:f       r56.0<1;0>:f      r82.0<0>:f       {Compacted,$14.dst}
(~f1.1) mov (16|M0)              r6.0<1>:f     r8.0<1;1,0>:f                   
(W)     mov (1|M0)               f1.1<1>:uw    r84.11<0;1,0>:uw                 {F@1}
        mad (16|M0)              r8.0<1>:f     r6.0<1;0>:f       r54.0<1;0>:f      r81.7<0>:f       {Compacted,$15.dst}
(~f1.1) mov (16|M0)              r8.0<1>:f     r6.0<1;1,0>:f                   
(W)     mov (1|M0)               f1.1<1>:uw    r84.10<0;1,0>:uw                 {F@1}
        mad (16|M0)              r6.0<1>:f     r8.0<1;0>:f       r52.0<1;0>:f      r81.6<0>:f       {Compacted,$0.dst}
(~f1.1) mov (16|M0)              r6.0<1>:f     r8.0<1;1,0>:f                   
(W)     mov (1|M0)               f1.1<1>:uw    r84.9<0;1,0>:uw                  {F@1}
        mad (16|M0)              r8.0<1>:f     r6.0<1;0>:f       r50.0<1;0>:f      r81.5<0>:f       {Compacted,$1.dst}
(~f1.1) mov (16|M0)              r8.0<1>:f     r6.0<1;1,0>:f                   
(W)     mov (1|M0)               f1.1<1>:uw    r84.8<0;1,0>:uw                  {F@1}
        mad (16|M0)              r6.0<1>:f     r8.0<1;0>:f       r48.0<1;0>:f      r81.4<0>:f       {Compacted,$2.dst}
(~f1.1) mov (16|M0)              r6.0<1>:f     r8.0<1;1,0>:f                   
(W)     mov (1|M0)               f1.1<1>:uw    r84.7<0;1,0>:uw                  {F@1}
        mad (16|M0)              r8.0<1>:f     r6.0<1;0>:f       r46.0<1;0>:f      r81.3<0>:f       {Compacted,$3.dst}
(~f1.1) mov (16|M0)              r8.0<1>:f     r6.0<1;1,0>:f                   
(W)     mov (1|M0)               f1.1<1>:uw    r84.6<0;1,0>:uw                  {F@1}
        mad (16|M0)              r6.0<1>:f     r8.0<1;0>:f       r44.0<1;0>:f      r81.2<0>:f       {Compacted,$4.dst}
(~f1.1) mov (16|M0)              r6.0<1>:f     r8.0<1;1,0>:f                   
(W)     mov (1|M0)               f1.1<1>:uw    r84.5<0;1,0>:uw                  {F@1}
        mad (16|M0)              r8.0<1>:f     r6.0<1;0>:f       r42.0<1;0>:f      r81.1<0>:f       {Compacted,$5.dst}
(~f1.1) mov (16|M0)              r8.0<1>:f     r6.0<1;1,0>:f                   
(W)     mov (1|M0)               f1.1<1>:uw    r84.4<0;1,0>:uw                  {F@1}
        mad (16|M0)              r6.0<1>:f     r8.0<1;0>:f       r40.0<1;0>:f      r81.0<0>:f       {Compacted}
(~f1.1) mov (16|M0)              r6.0<1>:f     r8.0<1;1,0>:f                   
(W)     mov (1|M0)               f1.1<1>:uw    r84.3<0;1,0>:uw                  {F@1}
        mad (16|M0)              r8.0<1>:f     r6.0<1;0>:f       r38.0<1;0>:f      r79.7<0>:f       {Compacted,$7.dst}
(~f1.1) mov (16|M0)              r8.0<1>:f     r6.0<1;1,0>:f                   
(W)     mov (1|M0)               f1.1<1>:uw    r84.2<0;1,0>:uw                  {F@1}
        mad (16|M0)              r6.0<1>:f     r8.0<1;0>:f       r36.0<1;0>:f      r79.6<0>:f       {Compacted,$8.dst}
(~f1.1) mov (16|M0)              r6.0<1>:f     r8.0<1;1,0>:f                   
(W)     mov (1|M0)               f1.1<1>:uw    r83.15<0;1,0>:uw                 {F@1}
        mad (16|M0)              r8.0<1>:f     r6.0<1;0>:f       r34.0<1;0>:f      r79.5<0>:f       {Compacted,$9.dst}
(~f1.1) mov (16|M0)              r8.0<1>:f     r6.0<1;1,0>:f                   
(W)     mov (1|M0)               f1.1<1>:uw    r83.14<0;1,0>:uw                 {F@1}
        mad (16|M0)              r6.0<1>:f     r8.0<1;0>:f       r32.0<1;0>:f      r79.4<0>:f       {Compacted,$10.dst}
(~f1.1) mov (16|M0)              r6.0<1>:f     r8.0<1;1,0>:f                   
(W)     mov (1|M0)               f1.1<1>:uw    r83.13<0;1,0>:uw                 {F@1}
        mad (16|M0)              r8.0<1>:f     r6.0<1;0>:f       r30.0<1;0>:f      r79.3<0>:f       {Compacted,$11.dst}
(~f1.1) mov (16|M0)              r8.0<1>:f     r6.0<1;1,0>:f                   
(W)     mov (1|M0)               f1.1<1>:uw    r83.12<0;1,0>:uw                 {F@1}
        mad (16|M0)              r6.0<1>:f     r8.0<1;0>:f       r28.0<1;0>:f      r79.2<0>:f       {Compacted,$12.dst}
(~f1.1) mov (16|M0)              r6.0<1>:f     r8.0<1;1,0>:f                   
(W)     mov (1|M0)               f1.1<1>:uw    r83.11<0;1,0>:uw                 {F@1}
        mad (16|M0)              r8.0<1>:f     r6.0<1;0>:f       r26.0<1;0>:f      r79.1<0>:f       {Compacted,$13.dst}
(~f1.1) mov (16|M0)              r8.0<1>:f     r6.0<1;1,0>:f                   
(W)     mov (1|M0)               f1.1<1>:uw    r83.10<0;1,0>:uw                 {F@1}
        mad (16|M0)              r6.0<1>:f     r8.0<1;0>:f       r24.0<1;0>:f      r79.0<0>:f       {Compacted,$14.dst}
(~f1.1) mov (16|M0)              r6.0<1>:f     r8.0<1;1,0>:f                   
(W)     mov (1|M0)               f1.1<1>:uw    r83.9<0;1,0>:uw                  {F@1}
        mad (16|M0)              r8.0<1>:f     r6.0<1;0>:f       r22.0<1;0>:f      r5.7<0>:f        {Compacted,$15.dst}
(~f1.1) mov (16|M0)              r8.0<1>:f     r6.0<1;1,0>:f                   
(W)     mov (1|M0)               f1.1<1>:uw    r83.8<0;1,0>:uw                  {F@1}
        mad (16|M0)              r6.0<1>:f     r8.0<1;0>:f       r20.0<1;0>:f      r5.6<0>:f        {Compacted,$0.dst}
(~f1.1) mov (16|M0)              r6.0<1>:f     r8.0<1;1,0>:f                   
(W)     mov (1|M0)               f1.1<1>:uw    r83.7<0;1,0>:uw                  {F@1}
        mad (16|M0)              r8.0<1>:f     r6.0<1;0>:f       r18.0<1;0>:f      r5.5<0>:f        {Compacted,$1.dst}
(~f1.1) mov (16|M0)              r8.0<1>:f     r6.0<1;1,0>:f                   
(W)     mov (1|M0)               f1.1<1>:uw    r83.6<0;1,0>:uw                  {F@1}
        mad (16|M0)              r6.0<1>:f     r8.0<1;0>:f       r16.0<1;0>:f      r5.4<0>:f        {Compacted,$2.dst}
(~f1.1) mov (16|M0)              r6.0<1>:f     r8.0<1;1,0>:f                   
        sync.nop                             null                             {Compacted,$3.dst}
        mad (16|M0)              r8.0<1>:f     r6.0<1;0>:f       r58.0<1;0>:f      r5.3<0>:f        {Compacted,F@1}
(~f1.0) mov (16|M0)              r8.0<1>:f     r6.0<1;1,0>:f                   
        sync.nop                             null                             {Compacted,$4.dst}
        mad (16|M0)              r6.0<1>:f     r8.0<1;0>:f       r61.0<1;0>:f      r5.2<0>:f        {Compacted,F@1}
(~f0.1) mov (16|M0)              r6.0<1>:f     r8.0<1;1,0>:f                   
        mad (16|M0)              r8.0<1>:f     r6.0<1;0>:f       r10.0<1;0>:f      r5.0<0>:f        {Compacted,F@1}
        addc (8|M0)              r10.0<1>:ud   r12.0<1;1,0>:ud   r4.7<0;1,0>:ud   {AccWrEn,Compacted,F@1}
(f0.0)  sel (16|M0)              acc2.0<1>:f   r8.0<1;1,0>:f     r6.0<1;1,0>:f    {Compacted}
        mov (8|M0)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r13.0<1;1,0>:ud   r4.7<0;1,0>:ud   {AccWrEn}
        add3 (8|M0)              r6.1<2>:ud    r18.0<1;0>:ud     r14.0<1;0>:ud     r4.3<0>:ud       {A@1}
        mov (8|M8)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r6.0<2>:d     r10.0<1;1,0>:d                  
        add3 (8|M8)              r8.1<2>:ud    r12.0<1;0>:ud     r15.0<1;0>:ud     r4.3<0>:ud       {I@2}
        mov (8|M8)               r8.0<2>:d     r11.0<1;1,0>:d                  
        add (16|M0)              r14.0<1>:d    r116.0<0;1,0>:d   r2.0<1;1,0>:d    {Compacted}
// Load the gate qg[query][width + i].
        send.ugm (16|M0)         r10      r6      null:0  0x0            0x08200580           {A@2,$7} // wr:4+0, rd:2; load.ugm.d32.a64
        shl (16|M0)              r12.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted,I@1}
        add (16|M0)              r2.0<1>:d     r2.0<1;1,0>:d     128:w               {Compacted}
        mul (16|M0)              r6.0<1>:f     acc2.0<1;1,0>:f   r83.2<0;1,0>:f   {Compacted,$7.src}
        shr (16|M0)              r14.0<1>:ud   r14.0<1;1,0>:ud   30:w              
        cmp (16|M0)   (lt)f1.1   null<1>:d     r2.0<1;1,0>:ud    r5.1<0;1,0>:ud   {I@2}
        mul (16|M0)              r10.0<1>:f    r10.0<1;1,0>:f    -1.442695e+00:f               {$7.dst}
        math.exp (16|M0)         r8.0<1>:f     r10.0<1;1,0>:f                   {@1,$8}
        add (16|M0)              r8.0<1>:f     r8.0<1;1,0>:f     1.0:f               {Compacted,$8.dst}
        addc (8|M0)              r10.0<1>:ud   r12.0<1;1,0>:ud   r4.2<0;1,0>:ud   {AccWrEn,Compacted}
        sync.nop                             null                             {Compacted,F@1}
        math.inv (16|M0)         r8.0<1>:f     r8.0<1;1,0>:f                    {$9}
        mov (8|M0)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r13.0<1;1,0>:ud   r4.2<0;1,0>:ud   {AccWrEn}
        mul (16|M0)              r16.0<1>:f    r6.0<1;1,0>:f     r8.0<1;1,0>:f    {Compacted,$9.dst}
        mov (8|M8)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r6.1<2>:ud    r18.0<1;0>:ud     r14.0<1;0>:ud     r4.1<0>:ud       {A@1}
        add3 (8|M8)              r8.1<2>:ud    r12.0<1;0>:ud     r15.0<1;0>:ud     r4.1<0>:ud       {I@2}
        mov (8|M0)               r6.0<2>:d     r10.0<1;1,0>:d                  
        mov (8|M8)               r8.0<2>:d     r11.0<1;1,0>:d                  
// Store y[query][i].
        send.ugm (16|M0)         null     r6      r16:2   0x0            0x08000584           {A@1,$5} // wr:4+2, rd:0; store.ugm.d32.a64
(f1.1)  goto.b (16|M0)                       L18968                  L12192                
L18968:
        join (16|M0)                         L18984                                
L18984:
(W)     mov (8|M0)               r112.0<1>:f   r60.0<1;1,0>:f                   {Compacted}
// End of thread.
(W)     send.gtwy (1|M0)         null     r112    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L19008:
(W)     mov (16|M0)              null<1>:ud    0x4B38B950:ud                             
(W)     mov (16|M0)              null<1>:ud    0xA67DB0B1:ud                             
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
