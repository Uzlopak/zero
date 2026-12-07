// gdn_accept(x4, dt, a, state4, alpha, deltas, step, heads, key_heads): applies the first step.tokens updates of
// a deferred gdn run (flags 2) to the delta-net memory with gdn's own expressions and lane layout, so the state
// is bit-identical to running gdn on the accepted tokens without deferring: per token t, decay =
// exp(softplus(alpha[t][head] + dt[head]) * a[head]) and s = fma(k_t, delta_t[row], s * decay).
// State [value head][value row][key column]: one subgroup of 8 (the native width) owns a row, lane L the float4
// words L, L + 8, L + 16, L + 24 of its 128 columns; 16 rows per group of 128, grid (8, value heads).
// Source of truth (bootstrapped from ../gdn_accept.cl); stateless 64-bit addressing.
// Arguments (inferred from use): x4 r1.0-1, dt r1.2-3, a r1.4-5, state4 r1.6-7 (inline), alpha r2.0-1,
// deltas r2.2-3, step r2.4-5, heads r2.6, key_heads r2.7. Per subgroup: head r32.0, row r32.2, tokens r35,
// (head % key_heads) * 32 r32.3, channels / 4 r32.6, t r34.3; the state row s0..s3 in r64-r79 during the loop.
L0:
// Prologue: the arguments (oword block read), then tokens = step[1].
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r25.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     addc (1|M0)              r3.0<1>:ud    r2.4<0;1,0>:ud    0x4:ud              {AccWrEn,A@1}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r2.7<0;1,0>:d     0:w              
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@3}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r2.5<0;1,0>:ud   {I@1}
(W)     shl (1|M0)               r32.1<1>:d    r25.1<0;1,0>:d    4:w               {Compacted}
// load.ugm.d32x1t: tokens = step[1] (r35), the same for every lane.
(W)     send.ugm (1|M0)          r35      r6      null:0  0x0            0x02108580           {A@1,$1} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mov (1|M0)               r34.0<1>:d    r25.8<0;1,0>:ub                 
// head % key_heads by a float reciprocal with a correction step (key_heads == 0 skips it): query_at base r32.3.
(W)     mov (1|M0)               r32.0<1>:d    r25.6<0;1,0>:d                  
(W)     mov (8|M0)               r33.0<1>:w    0x76543210:v                              
(W)     add (1|M0)               r32.2<1>:d    r32.1<0;1,0>:d    r34.0<0;1,0>:d   {I@3}
(~f1.0) goto (8|M0)                          L312                  L312                
L280:
(W)     mov (1|M0)               r32.3<1>:d    -32:w                              
        goto (8|M0)                          L312                  L696                
L312:
        join (8|M0)                          L696                                
L328:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r4.0<1>:f     r2.7<0;1,0>:ud                   {Compacted,A@1}
(W)     mov (1|M0)               r6.0<1>:f     0xB4C00000:f                               {Compacted,$1.src}
(W)     math.inv (1|M0)          r4.2<1>:f     r4.0<0;1,0>:f                    {@2,$2}
(W)     mov (1|M0)               r4.1<1>:f     r32.0<0;1,0>:ud                  {Compacted,I@7}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     mad (1|M0)               r5.0<1>:f     r4.2<0;0>:f       r6.0<0;0>:f       r4.2<0>:f        {F@2}
(W)     mov (1|M0)               r3.0<1>:ud    r4.0<0;1,0>:f                   
(W)     mov (1|M0)               r5.2<1>:ud    r4.1<0;1,0>:f                    {F@2}
(W)     mul (1|M0)               r5.1<1>:f     r4.1<0;1,0>:f     r5.0<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r4.4<1>:d     r2.7<0;1,0>:d     -r3.0<0;1,0>:d   {I@2}
(W)     add (1|M0)               r4.5<1>:d     r32.0<0;1,0>:d    -r5.2<0;1,0>:d   {I@2}
(W)     mov (1|M0)               r7.0<1>:ud    r5.1<0;1,0>:f                    {F@1}
(W)     mov (1|M0)               r8.0<1>:f     r4.4<0;1,0>:ud                   {Compacted,I@3}
(W)     mov (1|M0)               r8.1<1>:f     r4.5<0;1,0>:ud                   {I@2}
(W)     mov (1|M0)               r7.1<1>:f     r7.0<0;1,0>:ud                   {Compacted,I@1}
(W)     mad (1|M0)               r3.0<1>:f     r4.1<0;0>:f       r7.1<0;0>:f       -r4.0<0>:f       {F@1}
(W)     mad (1|M0)               r3.1<1>:f     r8.1<0;0>:f       r7.1<0;0>:f       -r8.0<0>:f      
(W)     add (1|M0)               r9.0<1>:f     r3.0<0;1,0>:f     r3.1<0;1,0>:f    {Compacted,F@1}
(W)     mul (1|M0)               r10.0<1>:f    r5.0<0;1,0>:f     r9.0<0;1,0>:f    {Compacted,F@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r6.0<1>:ud    r10.0<0;1,0>:f                   {A@1}
(W)     add (1|M0)               r11.0<1>:d    r6.0<0;1,0>:d     r7.0<0;1,0>:d    {Compacted,I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r11.0<0;1,0>:d    r2.14<0;1,0>:uw  {Compacted,I@1}
(W)     mach (1|M0)              r14.0<1>:d    r11.0<0;1,0>:d    r2.7<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r12.0<1>:d    r32.0<0;1,0>:d    -r14.0<0;1,0>:d  {Compacted,I@1}
(W)     cmp (1|M0)    (lt)f0.1   null<1>:ud    r12.0<0;1,0>:ud   r2.7<0;1,0>:ud   {I@1}
(W&~f0.1) sel (1|M0)             r13.0<1>:d    r2.7<0;1,0>:d     0:w              
(W)     add3 (1|M0)              r4.0<1>:d     r32.0<0;0>:d      -r14.0<0;0>:d     -r13.0<0>:d      {I@1}
(W)     shl (1|M0)               r32.3<1>:d    r4.0<0;1,0>:d     5:w               {Compacted,I@1}
L696:
        join (8|M0)                          L712                                
L712:
// base4 = (head * 128 + row) * 32 + lane (r5); the four state addresses state4 + (base4 + 8i) * 16 (r38, r44,
// r50, r56).
(W)     shl (1|M0)               r3.0<1>:d     r32.0<0;1,0>:d    12:w               {Compacted}
(W)     shl (1|M0)               r3.1<1>:d     r32.2<0;1,0>:d    5:w              
        mov (8|M0)               r36.0<1>:d    r33.0<1;1,0>:uw                 
(W)     add (1|M0)               r4.0<1>:d     r3.0<0;1,0>:d     r3.1<0;1,0>:d    {Compacted,I@2}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r35.0<0;1,0>:d    0:w               {$1.dst}
        or (8|M0)                r5.0<1>:d     r4.0<0;1,0>:d     r36.0<1;1,0>:d   {Compacted,I@2}
(W)     shr (1|M0)               r22.0<1>:ud   r32.0<0;1,0>:ud   30:w              
        shl (8|M0)               r6.0<1>:d     r5.0<1;1,0>:d     4:w               {Compacted,I@2}
        add (8|M0)               r7.0<1>:d     r5.0<1;1,0>:d     8:w               {Compacted}
        add (8|M0)               r10.0<1>:d    r5.0<1;1,0>:d     16:w               {Compacted}
        addc (8|M0)              r8.0<1>:ud    r6.0<1;1,0>:ud    r1.6<0;1,0>:ud   {AccWrEn,Compacted,I@3}
        shl (8|M0)               r9.0<1>:d     r7.0<1;1,0>:d     4:w               {Compacted,I@3}
        add (8|M0)               r14.0<1>:d    r5.0<1;1,0>:d     24:w               {Compacted}
        shl (8|M0)               r13.0<1>:d    r10.0<1;1,0>:d    4:w               {Compacted,I@4}
        mov (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r12.0<1>:ud   r9.0<1;1,0>:ud    r1.6<0;1,0>:ud   {AccWrEn,Compacted,I@4}
        shl (8|M0)               r4.0<1>:d     r14.0<1;1,0>:d    4:w               {Compacted,I@4}
        mov (8|M0)               r15.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r3.0<1>:ud    r13.0<1;1,0>:ud   r1.6<0;1,0>:ud   {AccWrEn,Compacted,I@5}
        shr (8|M0)               r19.0<1>:ud   r5.0<1;1,0>:ud    28:w              
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r17.0<1>:ud   r4.0<1;1,0>:ud    r1.6<0;1,0>:ud   {AccWrEn,Compacted,I@5}
        shr (8|M0)               r7.0<1>:ud    r7.0<1;1,0>:ud    28:w              
        shr (8|M0)               r10.0<1>:ud   r10.0<1;1,0>:ud   28:w              
        shr (8|M0)               r14.0<1>:ud   r14.0<1;1,0>:ud   28:w              
        mov (8|M0)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r38.1<2>:ud   r11.0<1;0>:ud     r19.0<1;0>:ud     r1.7<0>:ud       {I@7}
        add3 (8|M0)              r44.1<2>:ud   r15.0<1;0>:ud     r7.0<1;0>:ud      r1.7<0>:ud       {I@5}
        add3 (8|M0)              r50.1<2>:ud   r16.0<1;0>:ud     r10.0<1;0>:ud     r1.7<0>:ud       {I@5}
        mov (8|M0)               r38.0<2>:d    r8.0<1;1,0>:d                   
        add3 (8|M0)              r56.1<2>:ud   r18.0<1;0>:ud     r14.0<1;0>:ud     r1.7<0>:ud       {I@5}
        mov (8|M0)               r44.0<2>:d    r12.0<1;1,0>:d                  
        mov (8|M0)               r50.0<2>:d    r3.0<1;1,0>:d                   
        mov (8|M0)               r56.0<2>:d    r17.0<1;1,0>:d                  
// load.ugm.d32x4: the state row s0..s3 (r40, r46, r52, r58).
        send.ugm (8|M0)          r40      r38     null:0  0x0            0x04403580           {A@5,$3} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r46      r44     null:0  0x0            0x04403580           {A@3,$4} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r52      r50     null:0  0x0            0x04403580           {A@2,$5} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r58      r56     null:0  0x0            0x04403580           {A@1,$6} // wr:2+0, rd:4; load.ugm.d32x4.a64
// a + 4 * head (r37, r32.4) and dt + 4 * head (r62, r32.5); tokens == 0 stores the state unchanged.
(W)     shl (1|M0)               r6.0<1>:d     r32.0<0;1,0>:d    2:w               {Compacted}
(W)     addc (1|M0)              r37.0<1>:ud   r6.0<0;1,0>:ud    r1.4<0;1,0>:ud   {AccWrEn,I@1}
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r62.0<1>:ud   r6.0<0;1,0>:ud    r1.2<0;1,0>:ud   {AccWrEn}
(W)     add3 (1|M0)              r32.4<1>:ud   r9.0<0;0>:ud      r22.0<0;0>:ud     r1.5<0>:ud       {I@2}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r32.5<1>:ud   r4.0<0;0>:ud      r22.0<0;0>:ud     r1.3<0>:ud       {I@1}
(f0.0)  goto (8|M0)                          L3096                  L3096                
L1280:
// channels / 4 = (2 * key_heads + heads) * 128 / 4 (r32.6); the key offset query_at + key_heads * 32 (r82).
(W)     shl (1|M0)               r3.0<1>:d     r2.7<0;1,0>:d     8:w               {Compacted}
(W)     shl (1|M0)               r3.1<1>:d     r2.6<0;1,0>:d     7:w              
        or (8|M0)                r63.0<1>:d    r32.3<0;1,0>:d    r36.0<1;1,0>:d   {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r37.0<0;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r6.1<2>:d     r32.4<0;1,0>:d                  
(W)     mov (1|M0)               r8.0<2>:f     r62.0<0;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r8.1<2>:d     r32.5<0;1,0>:d                   {I@6}
(W)     shl (1|M0)               r34.1<1>:d    r2.7<0;1,0>:d     5:w              
(W)     add (1|M0)               r4.0<1>:d     r3.0<0;1,0>:d     r3.1<0;1,0>:d    {Compacted,I@5}
// load.ugm.d32x1t: rate = a[head] (r80) and bias = dt[head] (r81).
(W)     send.ugm (1|M0)          r80      r6      null:0  0x0            0x02108580           {A@2,$7} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     send.ugm (1|M0)          r81      r8      null:0  0x0            0x02108580           {A@1,$8} // wr:1+0, rd:1; load.ugm.d32x1t.a64
// The state into r64-r79 for the loop; argument copies (x4 r32.7/r33.4, alpha r33.5-6, deltas r33.7/r34.2); t = 0.
        mov (8|M0)               r64.0<1>:f    r40.0<1;1,0>:f                   {Compacted,$3.dst}
        mov (8|M0)               r65.0<1>:f    r41.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r66.0<1>:f    r42.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r67.0<1>:f    r43.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r68.0<1>:f    r46.0<1;1,0>:f                   {Compacted,$4.dst}
        mov (8|M0)               r69.0<1>:f    r47.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r70.0<1>:f    r48.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r71.0<1>:f    r49.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r72.0<1>:f    r52.0<1;1,0>:f                   {Compacted,$5.dst}
        mov (8|M0)               r73.0<1>:f    r53.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r74.0<1>:f    r54.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r75.0<1>:f    r55.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r76.0<1>:f    r58.0<1;1,0>:f                   {Compacted,$6.dst}
        mov (8|M0)               r77.0<1>:f    r59.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r78.0<1>:f    r60.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r79.0<1>:f    r61.0<1;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r32.7<1>:d    r1.0<0;1,0>:d                   
(W)     mov (1|M0)               r33.4<1>:d    r1.1<0;1,0>:d                   
(W)     mov (1|M0)               r33.5<1>:d    r2.0<0;1,0>:d                   
(W)     mov (1|M0)               r33.6<1>:d    r2.1<0;1,0>:d                   
(W)     mov (1|M0)               r33.7<1>:d    r2.2<0;1,0>:d                   
(W)     mov (1|M0)               r34.2<1>:d    r2.3<0;1,0>:d                   
(W)     mov (1|M0)               r34.3<1>:d    0:w                              
        add (8|M0)               r82.0<1>:d    r63.0<1;1,0>:d    r34.1<0;1,0>:d   {Compacted,I@7}
(W)     shr (1|M0)               r32.6<1>:ud   r4.0<0;1,0>:ud    2:w               {I@7}
L1680:
// Token loop: kat = t * channels / 4 + query_at + key_heads * 32, the key words kat + 8i (x4 + kat * 16: r20,
// r26, r28, r30); alpha + (t * heads + head) * 4 (r12) and deltas + ((t * heads + head) * 128 + row) * 4.
(W)     mul (1|M0)               acc0.0<1>:d   r34.3<0;1,0>:d    r32.12<0;1,0>:uw {I@1}
(W)     mach (1|M0)              r4.0<1>:d     r34.3<0;1,0>:d    r32.6<0;1,0>:d  
        add3 (8|M0)              r5.0<1>:d     r4.0<0;0>:d       r63.0<1;0>:d      r34.1<0>:d       {I@1}
        add3 (8|M0)              r8.0<1>:d     r4.0<0;0>:d       r82.0<1;0>:d      8:w               {$8.src}
        shl (8|M0)               r3.0<1>:d     r5.0<1;1,0>:d     4:w               {Compacted,I@2}
        add3 (8|M0)              r9.0<1>:d     r4.0<0;0>:d       r82.0<1;0>:d      16:w              
        shl (8|M0)               r7.0<1>:d     r8.0<1;1,0>:d     4:w               {Compacted,I@3}
        sync.nop                             null                             {Compacted,$7.src}
        addc (8|M0)              r6.0<1>:ud    r3.0<1;1,0>:ud    r32.7<0;1,0>:ud  {AccWrEn,Compacted,I@3}
        add3 (8|M0)              r13.0<1>:d    r4.0<0;0>:d       r82.0<1;0>:d      24:w              
        shl (8|M0)               r12.0<1>:d    r9.0<1;1,0>:d     4:w               {Compacted,I@4}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r11.0<1>:ud   r7.0<1;1,0>:ud    r32.7<0;1,0>:ud  {AccWrEn,Compacted,I@5}
        shl (8|M0)               r16.0<1>:d    r13.0<1;1,0>:d    4:w               {Compacted,I@4}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r15.0<1>:ud   r12.0<1;1,0>:ud   r32.7<0;1,0>:ud  {AccWrEn,Compacted,I@5}
        shr (8|M0)               r5.0<1>:ud    r5.0<1;1,0>:ud    28:w              
        mov (8|M0)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r17.0<1>:ud   r16.0<1;1,0>:ud   r32.7<0;1,0>:ud  {AccWrEn,Compacted,I@5}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    28:w              
        mov (8|M0)               r3.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r34.3<0;1,0>:d    r2.12<0;1,0>:uw 
(W)     mach (1|M0)              r19.0<1>:d    r34.3<0;1,0>:d    r2.6<0;1,0>:d   
        shr (8|M0)               r9.0<1>:ud    r9.0<1;1,0>:ud    28:w              
(W)     add (1|M0)               r20.0<1>:d    r19.0<0;1,0>:d    r32.0<0;1,0>:d   {Compacted,I@2}
        shr (8|M0)               r13.0<1>:ud   r13.0<1;1,0>:ud   28:w              
(W)     shl (1|M0)               r7.0<1>:d     r20.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shl (1|M0)               r16.0<1>:d    r20.0<0;1,0>:d    7:w               {Compacted}
(W)     addc (1|M0)              r21.0<1>:ud   r7.0<0;1,0>:ud    r33.5<0;1,0>:ud  {AccWrEn,I@2}
(W)     shr (1|M0)               r4.0<1>:ud    r20.0<0;1,0>:ud   30:w              
(W)     add3 (1|M0)              r23.1<1>:d    r16.0<0;0>:d      r32.1<0;0>:d      r34.0<0>:d       {I@3}
(W)     mov (1|M0)               r22.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r12.0<2>:f    r21.0<0;1,0>:f                   {Compacted,I@4}
(W)     shl (1|M0)               r23.2<1>:d    r23.1<0;1,0>:d    2:w               {I@2}
(W)     add3 (1|M0)              r12.1<2>:ud   r22.0<0;0>:ud     r4.0<0;0>:ud      r33.6<0>:ud      {I@2}
(W)     addc (1|M0)              r24.0<1>:ud   r23.2<0;1,0>:ud   r33.7<0;1,0>:ud  {AccWrEn,I@2}
// load.ugm.d32x1t: alpha[t][head] (r23).
(W)     send.ugm (1|M0)          r23      r12     null:0  0x0            0x02108580           {A@1,$9} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     shr (1|M0)               r4.0<1>:ud    r23.1<0;1,0>:ud   30:w               {$9.dst}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        add3 (8|M0)              r26.1<2>:ud   r14.0<1;0>:ud     r8.0<1;0>:ud      r33.4<0>:ud     
        add3 (8|M0)              r28.1<2>:ud   r18.0<1;0>:ud     r9.0<1;0>:ud      r33.4<0>:ud     
        add3 (8|M0)              r30.1<2>:ud   r3.0<1;0>:ud      r13.0<1;0>:ud     r33.4<0>:ud     
        add3 (8|M0)              r20.1<2>:ud   r10.0<1;0>:ud     r5.0<1;0>:ud      r33.4<0>:ud     
(W)     mov (1|M0)               r12.0<2>:f    r24.0<0;1,0>:f                   {Compacted}
        mov (8|M0)               r26.0<2>:d    r11.0<1;1,0>:d                  
(W)     add3 (1|M0)              r12.1<2>:ud   r7.0<0;0>:ud      r4.0<0;0>:ud      r34.2<0>:ud      {I@6}
        mov (8|M0)               r28.0<2>:d    r15.0<1;1,0>:d                  
        mov (8|M0)               r30.0<2>:d    r17.0<1;1,0>:d                  
        mov (8|M0)               r20.0<2>:d    r6.0<1;1,0>:d                   
// load.ugm.d32x4: the key words k0..k3 (r84, r88, r92, r96); load.ugm.d32x1t: delta = deltas[t][head][row] (r83).
        send.ugm (8|M0)          r88      r26     null:0  0x0            0x04403580           {A@5,$10} // wr:2+0, rd:4; load.ugm.d32x4.a64
(W)     send.ugm (1|M0)          r83      r12     null:0  0x0            0x02108580           {A@1,$11} // wr:1+0, rd:1; load.ugm.d32x1t.a64
        send.ugm (8|M0)          r92      r28     null:0  0x0            0x04403580           {A@3,$12} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r96      r30     null:0  0x0            0x04403580           {A@2,$13} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r84      r20     null:0  0x0            0x04403580           {A@1,$14} // wr:2+0, rd:4; load.ugm.d32x4.a64
// biased = alpha + bias; softplus = biased > 20 ? biased : log2(1 + exp2(biased * log2 e)) * ln 2 (r34.4).
(W)     add (1|M0)               r34.4<1>:f    r23.0<0;1,0>:f    r81.0<0;1,0>:f   {Compacted,$8.dst}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:f     r34.4<0;1,0>:f    20.0:f               {F@1}
(f1.1)  goto (8|M0)                          L2496                  L2496                
L2424:
(W)     mul (1|M0)               r3.0<1>:f     r34.4<0;1,0>:f    1.442695e+00:f              
(W)     math.exp (1|M0)          r4.0<1>:f     r3.0<0;1,0>:f                    {@1,$15}
(W)     add (1|M0)               r5.0<1>:f     r4.0<0;1,0>:f     1.0:f               {Compacted,$15.dst}
(W)     math.log (1|M0)          r6.0<1>:f     r5.0<0;1,0>:f                    {@1,$0}
(W)     mul (1|M0)               r34.4<1>:f    r6.0<0;1,0>:f     6.931472e-01:f               {$0.dst}
L2496:
        join (8|M0)                          L2888                                
L2512:
// decay = exp2(softplus * log2 e * rate) (r5); t += 1.
(W)     mul (1|M0)               r3.0<1>:f     r34.4<0;1,0>:f    1.442695e+00:f               {F@1}
(W)     add (1|M0)               r34.3<1>:d    r34.3<0;1,0>:d    1:w               {Compacted}
        sync.nop                             null                             {Compacted,$7.dst}
(W)     mul (1|M0)               r4.0<1>:f     r3.0<0;1,0>:f     r80.0<0;1,0>:f   {Compacted,F@1}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r34.3<0;1,0>:ud   r35.0<0;1,0>:ud  {I@1}
        sync.nop                             null                             {Compacted,F@1}
(W)     math.exp (1|M0)          r5.0<1>:f     r4.0<0;1,0>:f                    {$1}
// s = fma(k, delta, s * decay) for the sixteen state registers; loop while t < tokens.
        mul (8|M0)               acc0.0<1>:f   r64.0<1;1,0>:f    r5.0<0;1,0>:f    {Compacted,$1.dst}
        mul (8|M0)               acc1.0<1>:f   r65.0<1;1,0>:f    r5.0<0;1,0>:f    {Compacted}
        mul (8|M0)               acc2.0<1>:f   r66.0<1;1,0>:f    r5.0<0;1,0>:f    {Compacted}
        mul (8|M0)               acc3.0<1>:f   r67.0<1;1,0>:f    r5.0<0;1,0>:f    {Compacted}
        mul (8|M0)               r16.0<1>:f    r68.0<1;1,0>:f    r5.0<0;1,0>:f    {Compacted}
        mul (8|M0)               r17.0<1>:f    r69.0<1;1,0>:f    r5.0<0;1,0>:f    {Compacted}
        mul (8|M0)               r20.0<1>:f    r70.0<1;1,0>:f    r5.0<0;1,0>:f    {Compacted,$14.src}
        mul (8|M0)               r4.0<1>:f     r71.0<1;1,0>:f    r5.0<0;1,0>:f    {Compacted}
        sync.nop                             null                             {Compacted,$14.dst}
        mad (8|M0)               r64.0<1>:f    acc0.0<1;0>:f     r84.0<1;0>:f      r83.0<0>:f       {Compacted,$11.dst}
        mad (8|M0)               r65.0<1>:f    acc1.0<1;0>:f     r85.0<1;0>:f      r83.0<0>:f       {Compacted}
        mad (8|M0)               r66.0<1>:f    acc2.0<1;0>:f     r86.0<1;0>:f      r83.0<0>:f       {Compacted}
        mad (8|M0)               r67.0<1>:f    acc3.0<1;0>:f     r87.0<1;0>:f      r83.0<0>:f       {Compacted}
        sync.nop                             null                             {Compacted,$10.dst}
        mad (8|M0)               r68.0<1>:f    r16.0<1;0>:f      r88.0<1;0>:f      r83.0<0>:f       {Compacted,F@7}
        mad (8|M0)               r69.0<1>:f    r17.0<1;0>:f      r89.0<1;0>:f      r83.0<0>:f       {Compacted,F@7}
        mad (8|M0)               r70.0<1>:f    r20.0<1;0>:f      r90.0<1;0>:f      r83.0<0>:f       {Compacted,F@7}
        mad (8|M0)               r71.0<1>:f    r4.0<1;0>:f       r91.0<1;0>:f      r83.0<0>:f       {Compacted,F@7}
        mul (8|M0)               acc0.0<1>:f   r72.0<1;1,0>:f    r5.0<0;1,0>:f    {Compacted}
        mul (8|M0)               acc1.0<1>:f   r73.0<1;1,0>:f    r5.0<0;1,0>:f    {Compacted}
        mul (8|M0)               acc2.0<1>:f   r74.0<1;1,0>:f    r5.0<0;1,0>:f    {Compacted}
        mul (8|M0)               acc3.0<1>:f   r75.0<1;1,0>:f    r5.0<0;1,0>:f    {Compacted}
        mul (8|M0)               r16.0<1>:f    r76.0<1;1,0>:f    r5.0<0;1,0>:f    {Compacted}
        mul (8|M0)               r17.0<1>:f    r77.0<1;1,0>:f    r5.0<0;1,0>:f    {Compacted}
        mul (8|M0)               r20.0<1>:f    r78.0<1;1,0>:f    r5.0<0;1,0>:f    {Compacted}
        mul (8|M0)               r4.0<1>:f     r79.0<1;1,0>:f    r5.0<0;1,0>:f    {Compacted}
        mad (8|M0)               r72.0<1>:f    acc0.0<1;0>:f     r92.0<1;0>:f      r83.0<0>:f       {Compacted,$12.dst}
        mad (8|M0)               r73.0<1>:f    acc1.0<1;0>:f     r93.0<1;0>:f      r83.0<0>:f       {Compacted}
        mad (8|M0)               r74.0<1>:f    acc2.0<1;0>:f     r94.0<1;0>:f      r83.0<0>:f       {Compacted}
        mad (8|M0)               r75.0<1>:f    acc3.0<1;0>:f     r95.0<1;0>:f      r83.0<0>:f       {Compacted}
        sync.nop                             null                             {Compacted,$13.dst}
        mad (8|M0)               r76.0<1>:f    r16.0<1;0>:f      r96.0<1;0>:f      r83.0<0>:f       {Compacted,F@7}
        mad (8|M0)               r77.0<1>:f    r17.0<1;0>:f      r97.0<1;0>:f      r83.0<0>:f       {Compacted,F@7}
        mad (8|M0)               r78.0<1>:f    r20.0<1;0>:f      r98.0<1;0>:f      r83.0<0>:f       {Compacted,F@7}
        mad (8|M0)               r79.0<1>:f    r4.0<1;0>:f       r99.0<1;0>:f      r83.0<0>:f       {Compacted,F@7}
(f0.0)  goto.b (8|M0)                        L2888                  L1680                
L2888:
        join (8|M0)                          L3096                                
L2904:
// The state back into the registers the stores send.
        mov (8|M0)               r58.0<1>:ud   r76.0<1;1,0>:ud                  {F@4}
        mov (8|M0)               r59.0<1>:ud   r77.0<1;1,0>:ud                  {F@3}
        mov (8|M0)               r60.0<1>:ud   r78.0<1;1,0>:ud                  {F@2}
        mov (8|M0)               r61.0<1>:ud   r79.0<1;1,0>:ud                  {F@1}
        mov (8|M0)               r52.0<1>:ud   r72.0<1;1,0>:ud                 
        mov (8|M0)               r53.0<1>:ud   r73.0<1;1,0>:ud                 
        mov (8|M0)               r54.0<1>:ud   r74.0<1;1,0>:ud                 
        mov (8|M0)               r55.0<1>:ud   r75.0<1;1,0>:ud                 
        mov (8|M0)               r46.0<1>:f    r68.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r47.0<1>:f    r69.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r48.0<1>:f    r70.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r49.0<1>:f    r71.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r40.0<1>:f    r64.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r41.0<1>:f    r65.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r42.0<1>:f    r66.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r43.0<1>:f    r67.0<1;1,0>:f                   {Compacted}
L3096:
        join (8|M0)                          L3112                                
L3112:
(W)     mov (8|M0)               r127.0<1>:f   r25.0<1;1,0>:f                   {Compacted}
// store.ugm.d32x4: the state row.
        send.ugm (8|M0)          null     r38     r40:4   0x0            0x04003584           {A@2,$3} // wr:2+4, rd:0; store.ugm.d32x4.a64
        send.ugm (8|M0)          null     r44     r46:4   0x0            0x04003584           {$4} // wr:2+4, rd:0; store.ugm.d32x4.a64
        send.ugm (8|M0)          null     r50     r52:4   0x0            0x04003584           {A@2,$5} // wr:2+4, rd:0; store.ugm.d32x4.a64
        send.ugm (8|M0)          null     r56     r58:4   0x0            0x04003584           {$6} // wr:2+4, rd:0; store.ugm.d32x4.a64
// Exit: the thread ends.
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L3200:
(W)     mov (16|M0)              null<1>:ud    0x234019EF:ud                             
(W)     mov (16|M0)              null<1>:ud    0x6C8BBCA6:ud                             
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
