// gdn_accept(x4, dt, a, state4, alpha, deltas, step, heads, key_heads): applies the first step.tokens updates of
// a deferred gdn run (flags 2) to the delta-net memory with gdn's own expressions and lane layout, so the state
// is bit-identical to running gdn on the accepted tokens without deferring: per token t, decay =
// exp(softplus(alpha[t][head] + dt[head]) * a[head]) and s = fma(k_t, delta_t[row], s * decay).
// State [value head][value row][key column]: one subgroup of 8 (the native width) owns a row, lane L the float4
// words L, L + 8, L + 16, L + 24 of its 128 columns; 16 rows per group of 128, grid (8, value heads).
// Source of truth (bootstrapped from ../gdn_accept.cl); stateless 64-bit addressing.
// Arguments (inferred from use): x4 r1.0-1 (copy r45.4-5), dt r1.2-3, a r1.4-5, state4 r1.6-7 (inline), alpha
// r2.0-1, deltas r2.2-3, step r2.4-5, heads r2.6, key_heads r2.7. Uniform: tokens r44.0, head r44.1, row r44.2,
// heads * 128 r44.3, channels / 4 r44.4, (head % key_heads) * 32 r44.5; rate = a[head] r71.0, bias = dt[head]
// r72.0; t r71.3; the alpha pointer r73.1 (low) / r44.6 (high), the delta pointer r73.0 / r44.7, their token
// strides heads * 4 (r45.6 / r71.1) and heads * 512 bytes (r45.7 / r71.2). Per lane: the key offset kat r46
// (float4 units); the state row s0..s3 in r47, r50-r52 / r53, r56-r58 / r59, r62-r64 / r65, r68-r70 in the loop.
L0:
// Prologue: the arguments (oword block read), then tokens = step[1].
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
// send: oword block read of the cross-thread arguments into r2.
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r43.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     addc (1|M0)              r3.0<1>:ud    r2.4<0;1,0>:ud    0x4:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r2.5<0;1,0>:ud   {I@1}
// send: load.ugm.d32x1t, the same for every lane: tokens = step[1] (r44.0).
(W)     send.ugm (1|M0)          r44      r6      null:0  0x0            0x02108580           {A@1,$1} // wr:1+0, rd:1; load.ugm.d32x1t.a64
// tokens == 0: nothing to apply, the thread ends before the state is read.
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r44.0<0;1,0>:d    0:w               {$1.dst}
(f1.1)  goto (8|M0)                          L3200                  L3200                
L208:
// head (r44.1), row = group * 16 + subgroup (r44.2), heads * 128 (r44.3), channels / 4 = (key_heads * 256 +
// heads * 128) / 4 (r44.4), lane ids (r45.0).
(W)     shl (1|M0)               r4.0<1>:d     r2.7<0;1,0>:d     8:w               {Compacted}
(W)     shl (1|M0)               r44.3<1>:d    r2.6<0;1,0>:d     7:w              
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r2.7<0;1,0>:d     0:w              
(W)     shl (1|M0)               r3.0<1>:d     r43.1<0;1,0>:d    4:w               {Compacted}
(W)     add (1|M0)               r5.0<1>:d     r4.0<0;1,0>:d     r44.3<0;1,0>:d   {Compacted,I@3}
(W)     mov (1|M0)               r44.1<1>:d    r43.6<0;1,0>:d                  
(W)     mov (8|M0)               r45.0<1>:w    0x76543210:v                              
(W)     add (1|M0)               r44.2<1>:d    r43.8<0;1,0>:ub   r3.0<0;1,0>:d    {I@4}
(W)     shr (1|M0)               r44.4<1>:ud   r5.0<0;1,0>:ud    2:w               {I@4}
(~f1.0) goto (8|M0)                          L376                  L376                
L344:
// key_heads == 0: the remainder term is -32 (the source divides by zero there; never used).
(W)     mov (1|M0)               r44.5<1>:d    -32:w                              
        goto (8|M0)                          L376                  L760                
L376:
        join (8|M0)                          L760                                
L392:
// head % key_heads by a float reciprocal with a correction step; times 32 into r44.5.
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r4.0<1>:f     r2.7<0;1,0>:ud                   {Compacted,A@1}
(W)     mov (1|M0)               r6.0<1>:f     0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r4.2<1>:f     r4.0<0;1,0>:f                    {@2,$2}
(W)     mov (1|M0)               r4.1<1>:f     r44.1<0;1,0>:ud                  {Compacted,I@7}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     mad (1|M0)               r5.0<1>:f     r4.2<0;0>:f       r6.0<0;0>:f       r4.2<0>:f        {A@2}
(W)     mov (1|M0)               r3.0<1>:ud    r4.0<0;1,0>:f                   
(W)     mov (1|M0)               r5.2<1>:ud    r4.1<0;1,0>:f                    {F@2}
(W)     mul (1|M0)               r5.1<1>:f     r4.1<0;1,0>:f     r5.0<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r4.4<1>:d     r2.7<0;1,0>:d     -r3.0<0;1,0>:d   {I@2}
(W)     add (1|M0)               r4.5<1>:d     r44.1<0;1,0>:d    -r5.2<0;1,0>:d   {I@2}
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
(W)     add (1|M0)               r12.0<1>:d    r44.1<0;1,0>:d    -r14.0<0;1,0>:d  {Compacted,I@1}
(W)     cmp (1|M0)    (lt)f0.1   null<1>:ud    r12.0<0;1,0>:ud   r2.7<0;1,0>:ud   {I@1}
(W&~f0.1) sel (1|M0)             r13.0<1>:d    r2.7<0;1,0>:d     0:w              
(W)     add3 (1|M0)              r4.0<1>:d     r44.1<0;0>:d      -r14.0<0;0>:d     -r13.0<0>:d      {I@1}
(W)     shl (1|M0)               r44.5<1>:d    r4.0<0;1,0>:d     5:w               {Compacted,I@1}
L760:
        join (8|M0)                          L3200                                
L776:
// base4 = (head * 128 + row) * 32 + lane; the four state addresses state4 + (base4 + 8i) * 16 (r48, r54, r60,
// r66); the delta pointer deltas + (head * 128 + row) * 4 (r73.0 low).
(W)     shl (1|M0)               r3.0<1>:d     r44.1<0;1,0>:d    2:w               {Compacted}
(W)     shl (1|M0)               r3.1<1>:d     r44.1<0;1,0>:d    7:w               {Compacted}
(W)     shl (1|M0)               r3.2<1>:d     r44.1<0;1,0>:d    12:w              
(W)     shl (1|M0)               r3.3<1>:d     r44.2<0;1,0>:d    5:w              
(W)     addc (1|M0)              r4.0<1>:ud    r3.0<0;1,0>:ud    r2.0<0;1,0>:ud   {AccWrEn,I@4}
(W)     add (1|M0)               r4.1<1>:d     r3.2<0;1,0>:d     r3.3<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r6.0<1>:ud    r3.1<0;1,0>:ud    r44.2<0;1,0>:ud  {AccWrEn}
        or (8|M0)                r7.0<1>:d     r4.1<0;1,0>:d     r45.0<1;1,0>:uw  {I@3}
(W)     shl (1|M0)               r4.2<1>:d     r6.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        shl (8|M0)               r9.0<1>:d     r7.0<1;1,0>:d     4:w               {Compacted,I@3}
        add (8|M0)               r10.0<1>:d    r7.0<1;1,0>:d     8:w               {Compacted}
(W)     addc (1|M0)              r73.0<1>:ud   r4.2<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn,I@4}
        add (8|M0)               r14.0<1>:d    r7.0<1;1,0>:d     16:w               {Compacted}
        shl (8|M0)               r13.0<1>:d    r10.0<1;1,0>:d    4:w               {Compacted,I@3}
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r12.0<1>:ud   r9.0<1;1,0>:ud    r1.6<0;1,0>:ud   {AccWrEn,Compacted}
        add (8|M0)               r18.0<1>:d    r7.0<1;1,0>:d     24:w               {Compacted}
        shl (8|M0)               r17.0<1>:d    r14.0<1;1,0>:d    4:w               {Compacted,I@5}
        mov (8|M0)               r15.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r16.0<1>:ud   r13.0<1;1,0>:ud   r1.6<0;1,0>:ud   {AccWrEn,Compacted,I@6}
        shl (8|M0)               r21.0<1>:d    r18.0<1;1,0>:d    4:w               {Compacted,I@4}
        mov (8|M0)               r19.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r20.0<1>:ud   r17.0<1;1,0>:ud   r1.6<0;1,0>:ud   {AccWrEn,Compacted,I@5}
        shr (8|M0)               r26.0<1>:ud   r7.0<1;1,0>:ud    28:w              
        mov (8|M0)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r23.0<1>:ud   r21.0<1;1,0>:ud   r1.6<0;1,0>:ud   {AccWrEn,Compacted,I@5}
        shr (8|M0)               r10.0<1>:ud   r10.0<1;1,0>:ud   28:w              
        shr (8|M0)               r14.0<1>:ud   r14.0<1;1,0>:ud   28:w              
        shr (8|M0)               r18.0<1>:ud   r18.0<1;1,0>:ud   28:w              
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r48.1<2>:ud   r15.0<1;0>:ud     r26.0<1;0>:ud     r1.7<0>:ud       {I@7}
        add3 (8|M0)              r54.1<2>:ud   r19.0<1;0>:ud     r10.0<1;0>:ud     r1.7<0>:ud       {I@5}
        add3 (8|M0)              r60.1<2>:ud   r22.0<1;0>:ud     r14.0<1;0>:ud     r1.7<0>:ud       {I@5}
        mov (8|M0)               r48.0<2>:d    r12.0<1;1,0>:d                  
        add3 (8|M0)              r66.1<2>:ud   r9.0<1;0>:ud      r18.0<1;0>:ud     r1.7<0>:ud       {I@5}
        mov (8|M0)               r54.0<2>:d    r16.0<1;1,0>:d                  
        mov (8|M0)               r60.0<2>:d    r20.0<1;1,0>:d                  
        mov (8|M0)               r66.0<2>:d    r23.0<1;1,0>:d                  
// send: load.ugm.d32x4: the state words s0 (r27-r30).
        send.ugm (8|M0)          r27      r48     null:0  0x0            0x04403580           {A@5,$3} // wr:2+0, rd:4; load.ugm.d32x4.a64
// send: load.ugm.d32x4: s1 (r31-r34).
        send.ugm (8|M0)          r31      r54     null:0  0x0            0x04403580           {A@3,$4} // wr:2+0, rd:4; load.ugm.d32x4.a64
// send: load.ugm.d32x4: s2 (r35-r38).
        send.ugm (8|M0)          r35      r60     null:0  0x0            0x04403580           {A@2,$5} // wr:2+0, rd:4; load.ugm.d32x4.a64
// send: load.ugm.d32x4: s3 (r39-r42).
        send.ugm (8|M0)          r39      r66     null:0  0x0            0x04403580           {A@1,$6} // wr:2+0, rd:4; load.ugm.d32x4.a64
// a + 4 * head (r14) and dt + 4 * head (r16).
(W)     addc (1|M0)              r7.0<1>:ud    r3.0<0;1,0>:ud    r1.4<0;1,0>:ud   {AccWrEn}
(W)     shr (1|M0)               r6.1<1>:ud    r44.1<0;1,0>:ud   30:w              
(W)     mov (1|M0)               r13.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r12.0<1>:ud   r3.0<0;1,0>:ud    r1.2<0;1,0>:ud   {AccWrEn}
(W)     shr (1|M0)               r4.1<1>:ud    r6.0<0;1,0>:ud    30:w              
(W)     shl (1|M0)               r4.2<1>:d     r8.0<0;1,0>:d     2:w               {Compacted}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r4.3<1>:d     r2.7<0;1,0>:d     5:w              
        or (8|M0)                acc0.0<1>:d   r44.5<0;1,0>:d    r45.0<1;1,0>:uw  {Compacted}
(W)     mov (1|M0)               r14.0<2>:f    r7.0<0;1,0>:f                    {Compacted,I@7}
(W)     add3 (1|M0)              r14.1<2>:ud   r13.0<0;0>:ud     r6.1<0;0>:ud      r1.5<0>:ud       {I@7}
(W)     mov (1|M0)               r16.0<2>:f    r12.0<0;1,0>:f                   {Compacted,I@7}
(W)     or (1|M0)                r7.1<1>:d     r4.2<0;1,0>:d     r4.1<0;1,0>:d    {I@5}
(W)     add3 (1|M0)              r16.1<2>:ud   r10.0<0;0>:ud     r6.1<0;0>:ud      r1.3<0>:ud       {I@5}
// send: load.ugm.d32x1t: rate = a[head] (r71).
(W)     send.ugm (1|M0)          r71      r14     null:0  0x0            0x02108580           {A@2,$7} // wr:1+0, rd:1; load.ugm.d32x1t.a64
// send: load.ugm.d32x1t: bias = dt[head] (r72).
(W)     send.ugm (1|M0)          r72      r16     null:0  0x0            0x02108580           {A@1,$8} // wr:1+0, rd:1; load.ugm.d32x1t.a64
// x4 copy (r45.4-5), the token strides, t = 0, the alpha pointer alpha + 4 * head (r73.1 / r44.6), the delta
// pointer's high half (r44.7), kat = (head % key_heads) * 32 + lane + key_heads * 32 (r46).
(W)     mov (1|M0)               r45.4<1>:d    r1.0<0;1,0>:d                   
(W)     mov (1|M0)               r45.5<1>:d    r1.1<0;1,0>:d                   
(W)     shl (1|M0)               r45.6<1>:d    r2.6<0;1,0>:d     2:w              
(W)     shr (1|M0)               r71.1<1>:ud   r2.6<0;1,0>:ud    30:w               {$7.dst}
(W)     shl (1|M0)               r45.7<1>:d    r44.3<0;1,0>:d    2:w              
(W)     shr (1|M0)               r71.2<1>:ud   r44.3<0;1,0>:ud   30:w              
(W)     mov (1|M0)               r71.3<1>:d    0:w                              
(W)     mov (1|M0)               r73.1<1>:ud   r4.0<0;1,0>:ud                  
(W)     add3 (1|M0)              r44.6<1>:ud   r5.0<0;0>:ud      r6.1<0;0>:ud      r2.1<0>:ud      
        add (8|M0)               r46.0<1>:d    acc0.0<1;1,0>:d   r4.3<0;1,0>:d   
(W)     add3 (1|M0)              r44.7<1>:ud   r11.0<0;0>:ud     r7.1<0;0>:ud      r2.3<0>:ud      
// The state words into the loop's registers.
        mov (8|M0)               r47.0<1>:f    r27.0<1;1,0>:f                   {Compacted,$3.dst}
        mov (8|M0)               r50.0<1>:f    r28.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r51.0<1>:f    r29.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r52.0<1>:f    r30.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r53.0<1>:f    r31.0<1;1,0>:f                   {Compacted,$4.dst}
        mov (8|M0)               r56.0<1>:f    r32.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r57.0<1>:f    r33.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r58.0<1>:f    r34.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r59.0<1>:f    r35.0<1;1,0>:f                   {Compacted,$5.dst}
        mov (8|M0)               r62.0<1>:f    r36.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r63.0<1>:f    r37.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r64.0<1>:f    r38.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r65.0<1>:f    r39.0<1;1,0>:f                   {Compacted,$6.dst}
        mov (8|M0)               r68.0<1>:f    r40.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r69.0<1>:f    r41.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r70.0<1>:f    r42.0<1;1,0>:f                   {Compacted}
L1824:
// Token loop: the key words x4 + (kat + 8i) * 16 (r20, r22, r16, r24).
        shl (8|M0)               r5.0<1>:d     r46.0<1;1,0>:d    4:w               {Compacted,I@2}
        add (8|M0)               r8.0<1>:d     r46.0<1;1,0>:d    8:w               {Compacted}
        add (8|M0)               r9.0<1>:d     r46.0<1;1,0>:d    16:w               {Compacted}
        addc (8|M0)              r6.0<1>:ud    r5.0<1;1,0>:ud    r45.4<0;1,0>:ud  {AccWrEn,Compacted,I@3}
        shl (8|M0)               r7.0<1>:d     r8.0<1;1,0>:d     4:w               {Compacted,I@3}
        add (8|M0)               r13.0<1>:d    r46.0<1;1,0>:d    24:w               {Compacted}
        shl (8|M0)               r12.0<1>:d    r9.0<1;1,0>:d     4:w               {Compacted,I@4}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r11.0<1>:ud   r7.0<1;1,0>:ud    r45.4<0;1,0>:ud  {AccWrEn,Compacted,I@4}
(W)     mov (1|M0)               r4.0<2>:d     r73.1<0;1,0>:d                  
(W)     mov (1|M0)               r4.1<2>:d     r44.6<0;1,0>:d                  
        sync.nop                             null                             {Compacted,$8.src}
        shl (8|M0)               r16.0<1>:d    r13.0<1;1,0>:d    4:w               {Compacted,I@6}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r15.0<1>:ud   r12.0<1;1,0>:ud   r45.4<0;1,0>:ud  {AccWrEn,Compacted,I@7}
// send: load.ugm.d32x1t: alpha[t][head] (r3).
(W)     send.ugm (1|M0)          r3       r4      null:0  0x0            0x02108580           {A@4,$9} // wr:1+0, rd:1; load.ugm.d32x1t.a64
        mov (8|M0)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$9.src}
        addc (8|M0)              r4.0<1>:ud    r16.0<1;1,0>:ud   r45.4<0;1,0>:ud  {AccWrEn,Compacted,I@4}
        shr (8|M0)               r5.0<1>:ud    r46.0<1;1,0>:ud   28:w              
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    28:w              
        shr (8|M0)               r9.0<1>:ud    r9.0<1;1,0>:ud    28:w              
        shr (8|M0)               r13.0<1>:ud   r13.0<1;1,0>:ud   28:w              
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r20.1<2>:ud   r10.0<1;0>:ud     r5.0<1;0>:ud      r45.5<0>:ud      {I@5}
        add3 (8|M0)              r22.1<2>:ud   r14.0<1;0>:ud     r8.0<1;0>:ud      r45.5<0>:ud      {I@5}
        add3 (8|M0)              r16.1<2>:ud   r18.0<1;0>:ud     r9.0<1;0>:ud      r45.5<0>:ud      {I@5}
        mov (8|M0)               r20.0<2>:d    r6.0<1;1,0>:d                   
        add3 (8|M0)              r24.1<2>:ud   r7.0<1;0>:ud      r13.0<1;0>:ud     r45.5<0>:ud      {I@5}
        mov (8|M0)               r22.0<2>:d    r11.0<1;1,0>:d                  
        mov (8|M0)               r16.0<2>:d    r15.0<1;1,0>:d                  
        mov (8|M0)               r24.0<2>:d    r4.0<1;1,0>:d                   
// send: load.ugm.d32x4: k0 (r80).
        send.ugm (8|M0)          r80      r20     null:0  0x0            0x04403580           {A@5,$10} // wr:2+0, rd:4; load.ugm.d32x4.a64
// send: load.ugm.d32x4: k1 (r88).
        send.ugm (8|M0)          r88      r22     null:0  0x0            0x04403580           {A@3,$11} // wr:2+0, rd:4; load.ugm.d32x4.a64
// send: load.ugm.d32x4: k2 (r84).
        send.ugm (8|M0)          r84      r16     null:0  0x0            0x04403580           {A@2,$12} // wr:2+0, rd:4; load.ugm.d32x4.a64
// send: load.ugm.d32x4: k3 (r92).
        send.ugm (8|M0)          r92      r24     null:0  0x0            0x04403580           {A@1,$13} // wr:2+0, rd:4; load.ugm.d32x4.a64
// biased = alpha + bias; softplus = biased > 20 ? biased : log2(1 + exp2(biased * log2 e)) * ln 2 (r71.4).
(W)     mov (1|M0)               r74.0<2>:f    r73.0<0;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r74.1<2>:d    r44.7<0;1,0>:d                  
        sync.nop                             null                             {Compacted,$9.dst}
(W)     add (1|M0)               r71.4<1>:f    r3.0<0;1,0>:f     r72.0<0;1,0>:f   {Compacted,$8.dst}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:f     r71.4<0;1,0>:f    20.0:f               {F@1}
(f0.0)  goto (8|M0)                          L2408                  L2408                
L2336:
(W)     mul (1|M0)               r3.0<1>:f     r71.4<0;1,0>:f    1.442695e+00:f              
(W)     math.exp (1|M0)          r4.0<1>:f     r3.0<0;1,0>:f                    {@1,$14}
(W)     add (1|M0)               r5.0<1>:f     r4.0<0;1,0>:f     1.0:f               {Compacted,$14.dst}
(W)     math.log (1|M0)          r6.0<1>:f     r5.0<0;1,0>:f                    {@1,$15}
// log1p(e) = log(1 + e) * e / ((1 + e) - 1): the digits lost in 1 + e cancel. e itself where 1 + e is 1.
(W)     add (1|M0)               r3.0<1>:f     r5.0<0;1,0>:f     -1.0:f               {$15.dst}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:f     r3.0<0;1,0>:f     0.0:f                {F@1}
(W)     mul (1|M0)               r6.0<1>:f     r6.0<0;1,0>:f     r4.0<0;1,0>:f        {F@1}
(W)     math.inv (1|M0)          r3.0<1>:f     r3.0<0;1,0>:f                        {@1,$15}
(W)     mul (1|M0)               r5.0<1>:f     r6.0<0;1,0>:f     r3.0<0;1,0>:f        {$15.dst}
(W&f1.0) mov (1|M0)              r5.0<1>:f     r4.0<0;1,0>:f                          {F@1}
(W)     mul (1|M0)               r71.4<1>:f    r5.0<0;1,0>:f     6.931472e-01:f       {F@1}
L2408:
        join (8|M0)                          L2944                                
L2424:
        sync.nop                             null                             {Compacted,I@3}
// send: load.ugm.d32x1t: delta = deltas[t][head][row] (r8).
(W)     send.ugm (1|M0)          r8       r74     null:0  0x0            0x02108580           {$0} // wr:1+0, rd:1; load.ugm.d32x1t.a64
// decay = exp2(softplus * log2 e * rate) (r5); t += 1; the alpha and delta pointers step by a token (r75.1,
// r75.0, r44.6, r44.7); s = fma(k, delta, s * decay) for the sixteen state registers.
(W)     mul (1|M0)               r3.0<1>:f     r71.4<0;1,0>:f    1.442695e+00:f               {F@1}
(W)     add (1|M0)               r71.3<1>:d    r71.3<0;1,0>:d    1:w               {Compacted}
(W)     mul (1|M0)               r4.0<1>:f     r3.0<0;1,0>:f     r71.0<0;1,0>:f   {Compacted,F@1}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r71.3<0;1,0>:ud   r44.0<0;1,0>:ud  {I@1}
        sync.nop                             null                             {Compacted,F@1}
(W)     math.exp (1|M0)          r5.0<1>:f     r4.0<0;1,0>:f                    {$1}
(W)     addc (1|M0)              r4.0<1>:ud    r73.1<0;1,0>:ud   r45.6<0;1,0>:ud  {AccWrEn,$1.src}
        mul (8|M0)               acc2.0<1>:f   r47.0<1;1,0>:f    r5.0<0;1,0>:f    {Compacted,$1.dst}
        mul (8|M0)               acc3.0<1>:f   r50.0<1;1,0>:f    r5.0<0;1,0>:f    {Compacted}
        mul (8|M0)               r10.0<1>:f    r51.0<1;1,0>:f    r5.0<0;1,0>:f    {Compacted}
        mul (8|M0)               r11.0<1>:f    r52.0<1;1,0>:f    r5.0<0;1,0>:f    {Compacted}
        mul (8|M0)               r14.0<1>:f    r53.0<1;1,0>:f    r5.0<0;1,0>:f    {Compacted}
        mul (8|M0)               r3.0<1>:f     r56.0<1;1,0>:f    r5.0<0;1,0>:f    {Compacted}
        mul (8|M0)               r15.0<1>:f    r57.0<1;1,0>:f    r5.0<0;1,0>:f    {Compacted}
        mul (8|M0)               r18.0<1>:f    r58.0<1;1,0>:f    r5.0<0;1,0>:f    {Compacted}
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r75.0<1>:ud   r73.0<0;1,0>:ud   r45.7<0;1,0>:ud  {AccWrEn}
(W)     mov (1|M0)               r75.1<1>:ud   r4.0<0;1,0>:ud                   {I@3}
(W)     mov (1|M0)               r12.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r44.6<1>:ud   r9.0<0;0>:ud      r44.6<0;0>:ud     r71.1<0>:ud      {I@4}
(W)     add3 (1|M0)              r44.7<1>:ud   r12.0<0;0>:ud     r44.7<0;0>:ud     r71.2<0>:ud      {I@2}
        sync.nop                             null                             {Compacted,$0.dst}
        mad (8|M0)               r47.0<1>:f    acc2.0<1;0>:f     r80.0<1;0>:f      r8.0<0>:f        {Compacted,$10.dst}
        mad (8|M0)               r50.0<1>:f    acc3.0<1;0>:f     r81.0<1;0>:f      r8.0<0>:f        {Compacted}
        mad (8|M0)               r51.0<1>:f    r10.0<1;0>:f      r82.0<1;0>:f      r8.0<0>:f        {Compacted,F@7}
        mad (8|M0)               r52.0<1>:f    r11.0<1;0>:f      r83.0<1;0>:f      r8.0<0>:f        {Compacted,F@7}
        sync.nop                             null                             {Compacted,$11.dst}
        mad (8|M0)               r53.0<1>:f    r14.0<1;0>:f      r88.0<1;0>:f      r8.0<0>:f        {Compacted,F@7}
        mad (8|M0)               r56.0<1>:f    r3.0<1;0>:f       r89.0<1;0>:f      r8.0<0>:f        {Compacted,F@7}
        mad (8|M0)               r57.0<1>:f    r15.0<1;0>:f      r90.0<1;0>:f      r8.0<0>:f        {Compacted,F@7}
        mad (8|M0)               r58.0<1>:f    r18.0<1;0>:f      r91.0<1;0>:f      r8.0<0>:f        {Compacted,F@7}
        mul (8|M0)               acc0.0<1>:f   r59.0<1;1,0>:f    r5.0<0;1,0>:f    {Compacted}
        mul (8|M0)               acc1.0<1>:f   r62.0<1;1,0>:f    r5.0<0;1,0>:f    {Compacted}
        mul (8|M0)               acc2.0<1>:f   r63.0<1;1,0>:f    r5.0<0;1,0>:f    {Compacted}
        mul (8|M0)               acc3.0<1>:f   r64.0<1;1,0>:f    r5.0<0;1,0>:f    {Compacted}
        mul (8|M0)               r14.0<1>:f    r65.0<1;1,0>:f    r5.0<0;1,0>:f    {Compacted}
        mul (8|M0)               r3.0<1>:f     r68.0<1;1,0>:f    r5.0<0;1,0>:f    {Compacted}
        mul (8|M0)               r15.0<1>:f    r69.0<1;1,0>:f    r5.0<0;1,0>:f    {Compacted}
        mul (8|M0)               r18.0<1>:f    r70.0<1;1,0>:f    r5.0<0;1,0>:f    {Compacted}
        mad (8|M0)               r59.0<1>:f    acc0.0<1;0>:f     r84.0<1;0>:f      r8.0<0>:f        {Compacted,$12.dst}
        mad (8|M0)               r62.0<1>:f    acc1.0<1;0>:f     r85.0<1;0>:f      r8.0<0>:f        {Compacted}
        mad (8|M0)               r63.0<1>:f    acc2.0<1;0>:f     r86.0<1;0>:f      r8.0<0>:f        {Compacted}
        mad (8|M0)               r64.0<1>:f    acc3.0<1;0>:f     r87.0<1;0>:f      r8.0<0>:f        {Compacted}
        sync.nop                             null                             {Compacted,$13.dst}
        mad (8|M0)               r65.0<1>:f    r14.0<1;0>:f      r92.0<1;0>:f      r8.0<0>:f        {Compacted,F@7}
        mad (8|M0)               r68.0<1>:f    r3.0<1;0>:f       r93.0<1;0>:f      r8.0<0>:f        {Compacted,F@7}
        mad (8|M0)               r69.0<1>:f    r15.0<1;0>:f      r94.0<1;0>:f      r8.0<0>:f        {Compacted,F@7}
        mad (8|M0)               r70.0<1>:f    r18.0<1;0>:f      r95.0<1;0>:f      r8.0<0>:f        {Compacted,F@7}
// Loop while t < tokens: kat += channels / 4, the stepped pointers.
(~f0.0) goto (8|M0)                          L2944                  L2944                
L2912:
        add (8|M0)               r46.0<1>:d    r46.0<1;1,0>:d    r44.4<0;1,0>:d   {Compacted}
(W)     mov (2|M0)               r73.0<1>:f    r75.0<1;1,0>:f                   {Compacted}
(W)     jmpi                                 L1824                                
L2944:
        join (8|M0)                          L3200                                
L2960:
// The state back into the registers the stores send.
        mov (8|M0)               r3.0<1>:ud    r65.0<1;1,0>:ud                  {A@4}
        mov (8|M0)               r4.0<1>:ud    r68.0<1;1,0>:ud                 
        mov (8|M0)               r5.0<1>:ud    r69.0<1;1,0>:ud                  {F@3}
        mov (8|M0)               r6.0<1>:ud    r70.0<1;1,0>:ud                  {F@2}
        mov (8|M0)               r7.0<1>:ud    r59.0<1;1,0>:ud                 
        mov (8|M0)               r8.0<1>:ud    r62.0<1;1,0>:ud                 
        mov (8|M0)               r9.0<1>:f     r63.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r10.0<1>:f    r64.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r11.0<1>:f    r53.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r12.0<1>:f    r56.0<1;1,0>:f                   {Compacted,I@7}
        mov (8|M0)               r13.0<1>:f    r57.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r14.0<1>:f    r58.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r15.0<1>:f    r47.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r16.0<1>:f    r50.0<1;1,0>:f                   {Compacted,$12.src}
        mov (8|M0)               r17.0<1>:f    r51.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r18.0<1>:f    r52.0<1;1,0>:f                   {Compacted}
// send: store.ugm.d32x4: s0.
        send.ugm (8|M0)          null     r48     r15:4   0x0            0x04003584           {A@1,$2} // wr:2+4, rd:0; store.ugm.d32x4.a64
// send: store.ugm.d32x4: s1.
        send.ugm (8|M0)          null     r54     r11:4   0x0            0x04003584           {$3} // wr:2+4, rd:0; store.ugm.d32x4.a64
// send: store.ugm.d32x4: s2.
        send.ugm (8|M0)          null     r60     r7:4    0x0            0x04003584           {A@1,$4} // wr:2+4, rd:0; store.ugm.d32x4.a64
// send: store.ugm.d32x4: s3.
        send.ugm (8|M0)          null     r66     r3:4    0x0            0x04003584           {$5} // wr:2+4, rd:0; store.ugm.d32x4.a64
L3200:
        join (8|M0)                          L3216                                
L3216:
// Exit: the thread ends.
(W)     mov (8|M0)               r127.0<1>:f   r43.0<1;1,0>:f                   {Compacted}
// send: end of thread.
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L3240:
(W)     mov (16|M0)              null<1>:ud    0xA0DA8FE2:ud                             
(W)     mov (16|M0)              null<1>:ud    0xC4966FE5:ud                             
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
