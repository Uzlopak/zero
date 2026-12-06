// gdn: gated delta rule (port of shaders/qwen35_gdn.comp; source shaders/ze/gdn.cl). State [value head][value row][key column]; one
// subgroup of 8 owns a row for all tokens, lane L holding the float4 words L, L+8, L+16, L+24 of the row's 128 columns.
// 128 work-items per group = 16 subgroups = 16 rows; grid (8, value heads). Native SIMD8: every vector instruction is (8|M0).
// Baseline from `ocloc compile -device arl-h -cl-intel-greater-than-4GB-buffer-required`; hand-kept from here on.
// Tokens: {$n} send scoreboard waits, {I@n}/{F@n}/{A@n} distance to the producing instruction.
//
// Arguments (inferred from use): x*, dt*, a*, y*, state*, alpha*, beta*, deltas*, step*, heads (N), key_heads (EXTRA), flags.
// Registers: r44..r65 state words and their addresses (the lane's s0..s3 are loaded once and written back at the end unless flags bit 1);
// per token the k words (4 x float4) and q words come from x4 with t * channels4 strides; r16..r39 hold loaded vectors in the token loop.
// Bit parity with Vulkan (see gdn.cl): dot products are one chain of 16 fused multiply-adds in word order s1, s0, s2, s3 (each .w to .x);
// the 8-lane sum is ((a0+a1)+(a2+a3)) + ((a4+a5)+(a6+a7)); delta = fma(-decay, product, value) * gate; state = fma(k, delta, s * decay);
// decay = exp2((softplus * log2 e) * rate); gate = rcp(1 + exp2(-raw * log2 e)).

// Prologue (compiler boilerplate): read the per-thread and cross-thread payload with block reads.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x022843FD           {A@1,$0} // wr:1h+0, rd:2; oword aligned block read x4
(W)     mov (8|M0)               r31.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     addc (1|M0)              r4.0<1>:ud    r3.0<0;1,0>:ud    0x4:ud              {AccWrEn,A@1}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r3.3<0;1,0>:d     0:w              
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r4.0<0;1,0>:f                    {Compacted,I@3}
(W)     add (1|M0)               r6.1<2>:ud    r5.0<0;1,0>:ud    r3.1<0;1,0>:ud   {I@1}
(W)     shl (1|M0)               r3.5<1>:d     r31.1<0;1,0>:d    4:w              
// fetch step.tokens (step* + 4) into r42
(W)     send.ugm (1|M0)          r42      r6      null:0  0x0            0x02108580           {A@1,$1} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mov (1|M0)               r40.4<2>:b    r31.8<0;1,0>:b                  
(W)     mov (1|M0)               r40.0<1>:d    r31.6<0;1,0>:d                  
(W)     mov (8|M0)               r41.0<1>:w    0x76543210:v                              
(W)     add (1|M0)               r40.2<1>:d    r40.4<0;1,0>:ub   r3.5<0;1,0>:d    {I@3}
(~f0.1) goto (8|M0)                          L320                  L320                
L288:
(W)     mov (1|M0)               r40.3<1>:d    -32:w                              
        goto (8|M0)                          L320                  L712                
L320:
        join (8|M0)                          L712                                
// row = group x * 16 + subgroup id; query/value offsets; head % key_heads by float reciprocal (math.inv) and correction
L336:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r4.0<1>:f     r3.3<0;1,0>:ud                   {Compacted,A@1}
(W)     mov (1|M0)               r6.0<1>:f     0xB4C00000:f                               {Compacted,$1.src}
(W)     math.inv (1|M0)          r4.2<1>:f     r4.0<0;1,0>:f                    {@2,$2}
(W)     mov (1|M0)               r4.1<1>:f     r40.0<0;1,0>:ud                  {Compacted,I@7}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     mad (1|M0)               r5.0<1>:f     r4.2<0;0>:f       r6.0<0;0>:f       r4.2<0>:f        {F@2}
(W)     mov (1|M0)               r3.5<1>:ud    r4.0<0;1,0>:f                   
(W)     mov (1|M0)               r5.2<1>:ud    r4.1<0;1,0>:f                    {F@2}
(W)     mul (1|M0)               r5.1<1>:f     r4.1<0;1,0>:f     r5.0<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r4.4<1>:d     r3.3<0;1,0>:d     -r3.5<0;1,0>:d   {I@2}
(W)     add (1|M0)               r4.5<1>:d     r40.0<0;1,0>:d    -r5.2<0;1,0>:d   {I@2}
(W)     mov (1|M0)               r7.0<1>:ud    r5.1<0;1,0>:f                    {F@1}
(W)     mov (1|M0)               r8.0<1>:f     r4.4<0;1,0>:ud                   {Compacted,I@3}
(W)     mov (1|M0)               r8.1<1>:f     r4.5<0;1,0>:ud                   {I@2}
(W)     mov (1|M0)               r7.1<1>:f     r7.0<0;1,0>:ud                   {Compacted,I@1}
(W)     mad (1|M0)               r3.5<1>:f     r4.1<0;0>:f       r7.1<0;0>:f       -r4.0<0>:f       {F@1}
(W)     mad (1|M0)               r3.6<1>:f     r8.1<0;0>:f       r7.1<0;0>:f       -r8.0<0>:f      
(W)     add (1|M0)               r9.0<1>:f     r3.5<0;1,0>:f     r3.6<0;1,0>:f    {F@1}
(W)     mul (1|M0)               r10.0<1>:f    r5.0<0;1,0>:f     r9.0<0;1,0>:f    {Compacted,F@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r6.0<1>:ud    r10.0<0;1,0>:f                   {A@1}
(W)     add (1|M0)               r11.0<1>:d    r6.0<0;1,0>:d     r7.0<0;1,0>:d    {Compacted,I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r11.0<0;1,0>:d    r3.6<0;1,0>:uw   {Compacted,I@1}
(W)     mach (1|M0)              r14.0<1>:d    r11.0<0;1,0>:d    r3.3<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r12.0<1>:d    r40.0<0;1,0>:d    -r14.0<0;1,0>:d  {Compacted,I@1}
(W)     cmp (1|M0)    (lt)f0.0   null<1>:ud    r12.0<0;1,0>:ud   r3.3<0;1,0>:ud   {I@1}
(W&~f0.0) sel (1|M0)             r13.0<1>:d    r3.3<0;1,0>:d     0:w              
(W)     add3 (1|M0)              r4.0<1>:d     r40.0<0;0>:d      -r14.0<0;0>:d     -r13.0<0>:d      {I@1}
(W)     shl (1|M0)               r40.3<1>:d    r4.0<0;1,0>:d     5:w               {Compacted,I@1}
L712:
        join (8|M0)                          L728                                
// Load the lane's state words s0..s3 (four 16-byte loads at base4, +8, +16, +24 words) into r46.., r52.., r58.., r64..
L728:
(W)     shl (1|M0)               r3.5<1>:d     r40.0<0;1,0>:d    12:w               {Compacted}
(W)     shl (1|M0)               r3.6<1>:d     r40.2<0;1,0>:d    5:w              
        mov (8|M0)               r43.0<1>:d    r41.0<1;1,0>:uw                 
(W)     add (1|M0)               r4.0<1>:d     r3.5<0;1,0>:d     r3.6<0;1,0>:d    {I@2}
(W)     shl (1|M0)               r3.5<1>:d     r40.0<0;1,0>:d    2:w               {Compacted}
        or (8|M0)                r5.0<1>:d     r4.0<0;1,0>:d     r43.0<1;1,0>:d   {Compacted,I@2}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r42.0<0;1,0>:d    0:w               {$1.dst}
        shl (8|M0)               r6.0<1>:d     r5.0<1;1,0>:d     4:w               {Compacted,I@2}
        add (8|M0)               r7.0<1>:d     r5.0<1;1,0>:d     8:w               {Compacted}
        add (8|M0)               r10.0<1>:d    r5.0<1;1,0>:d     16:w               {Compacted}
        addc (8|M0)              r8.0<1>:ud    r6.0<1;1,0>:ud    r2.0<0;1,0>:ud   {AccWrEn,Compacted,I@3}
        shl (8|M0)               r9.0<1>:d     r7.0<1;1,0>:d     4:w               {Compacted,I@3}
        add (8|M0)               r14.0<1>:d    r5.0<1;1,0>:d     24:w               {Compacted}
        shl (8|M0)               r13.0<1>:d    r10.0<1;1,0>:d    4:w               {Compacted,I@4}
        mov (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r12.0<1>:ud   r9.0<1;1,0>:ud    r2.0<0;1,0>:ud   {AccWrEn,Compacted,I@4}
        shl (8|M0)               r4.0<1>:d     r14.0<1;1,0>:d    4:w               {Compacted,I@4}
        mov (8|M0)               r15.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r16.0<1>:ud   r13.0<1;1,0>:ud   r2.0<0;1,0>:ud   {AccWrEn,Compacted,I@5}
        shr (8|M0)               r19.0<1>:ud   r5.0<1;1,0>:ud    28:w              
        mov (8|M0)               r17.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r18.0<1>:ud   r4.0<1;1,0>:ud    r2.0<0;1,0>:ud   {AccWrEn,Compacted,I@5}
        shr (8|M0)               r7.0<1>:ud    r7.0<1;1,0>:ud    28:w              
        shr (8|M0)               r10.0<1>:ud   r10.0<1;1,0>:ud   28:w              
        shr (8|M0)               r14.0<1>:ud   r14.0<1;1,0>:ud   28:w              
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r44.1<2>:ud   r11.0<1;0>:ud     r19.0<1;0>:ud     r2.1<0>:ud       {I@7}
        add3 (8|M0)              r50.1<2>:ud   r15.0<1;0>:ud     r7.0<1;0>:ud      r2.1<0>:ud       {I@5}
        add3 (8|M0)              r56.1<2>:ud   r17.0<1;0>:ud     r10.0<1;0>:ud     r2.1<0>:ud       {I@5}
        mov (8|M0)               r44.0<2>:d    r8.0<1;1,0>:d                   
        add3 (8|M0)              r62.1<2>:ud   r6.0<1;0>:ud      r14.0<1;0>:ud     r2.1<0>:ud       {I@5}
        mov (8|M0)               r50.0<2>:d    r12.0<1;1,0>:d                  
        mov (8|M0)               r56.0<2>:d    r16.0<1;1,0>:d                  
        mov (8|M0)               r62.0<2>:d    r18.0<1;1,0>:d                  
        send.ugm (8|M0)          r46      r44     null:0  0x0            0x04403580           {A@5,$3} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r52      r50     null:0  0x0            0x04403580           {A@3,$4} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r58      r56     null:0  0x0            0x04403580           {A@2,$5} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r64      r62     null:0  0x0            0x04403580           {A@1,$6} // wr:2+0, rd:4; load.ugm.d32x4.a64
(W)     addc (1|M0)              r68.0<1>:ud   r3.5<0;1,0>:ud    r1.4<0;1,0>:ud   {AccWrEn}
(W)     shr (1|M0)               r22.0<1>:ud   r40.0<0;1,0>:ud   30:w              
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r69.0<1>:ud   r3.5<0;1,0>:ud    r1.2<0;1,0>:ud   {AccWrEn}
(W)     and (1|M0)               r40.6<1>:d    r3.4<0;1,0>:d     2:w              
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r40.4<1>:ud   r9.0<0;0>:ud      r22.0<0;0>:ud     r1.5<0>:ud       {I@4}
(W)     add3 (1|M0)              r40.5<1>:ud   r4.0<0;0>:ud      r22.0<0;0>:ud     r1.3<0>:ud       {I@2}
(f0.0)  goto (8|M0)                          L5096                  L5096                
// scale constant 1/sqrt(128); rate = a[head], bias = dt[head]; flags bit 1 selects the deferred mode; tokens == 0 skips the loop
L1320:
(W)     and (1|M0)    (eq)f0.0   r3.28<2>:b    r40.4<0;1,0>:b    3:w              
(W)     shl (1|M0)               r3.5<1>:d     r3.3<0;1,0>:d     8:w              
(W)     shl (1|M0)               r3.6<1>:d     r3.2<0;1,0>:d     7:w              
(W)     shl (1|M0)               r4.0<1>:d     r40.0<0;1,0>:d    7:w               {Compacted}
(W)     mov (1|M0)               r40.3<1>:uw   f0.0<0;1,0>:uw                  
(W)     cmp (1|M0)    (eq)f0.1   null<1>:w     r3.28<0;1,0>:ub   1:w               {I@5}
        cmp (8|M0)    (eq)f0.0   null<1>:w     r41.0<1;1,0>:w    0:w              
(W)     mov (1|M0)               r6.0<2>:f     r68.0<0;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r6.1<2>:d     r40.4<0;1,0>:d                  
(W)     mov (1|M0)               r8.0<2>:f     r69.0<0;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r8.1<2>:d     r40.5<0;1,0>:d                  
(W)     add (1|M0)               r4.1<1>:d     r3.5<0;1,0>:d     r3.6<0;1,0>:d    {I@7}
(W)     add3 (1|M0)              r5.0<1>:d     r3.5<0;0>:d       r4.0<0;0>:d       r40.2<0>:d       {I@7}
(W)     send.ugm (1|M0)          r76      r6      null:0  0x0            0x02108580           {A@2,$7} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     send.ugm (1|M0)          r77      r8      null:0  0x0            0x02108580           {A@1,$8} // wr:1+0, rd:1; load.ugm.d32x1t.a64
        or (8|M0)                r72.0<1>:d    r40.3<0;1,0>:d    r43.0<1;1,0>:d   {Compacted}
        mov (8|M0)               r70.0<1>:f    r46.0<1;1,0>:f                   {Compacted,$3.dst}
        mov (8|M0)               r71.0<1>:f    r47.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r74.0<1>:f    r48.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r75.0<1>:f    r49.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r78.0<1>:f    r52.0<1;1,0>:f                   {Compacted,$4.dst}
        mov (8|M0)               r86.0<1>:f    r53.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r82.0<1>:f    r54.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r73.0<1>:f    r55.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r79.0<1>:f    r58.0<1;1,0>:f                   {Compacted,$5.dst}
        mov (8|M0)               r83.0<1>:f    r59.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r87.0<1>:f    r60.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r90.0<1>:f    r61.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r91.0<1>:f    r64.0<1;1,0>:f                   {Compacted,$6.dst}
        mov (8|M0)               r94.0<1>:f    r65.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r102.0<1>:f   r66.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r103.0<1>:f   r67.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r41.4<1>:d    r3.3<0;1,0>:d     5:w              
(W)     mov (1|M0)               r41.6<1>:d    r1.0<0;1,0>:d                   
(W)     mov (1|M0)               r41.7<1>:d    r1.1<0;1,0>:d                   
(W)     mov (1|M0)               r42.1<1>:d    r2.2<0;1,0>:d                   
(W)     mov (1|M0)               r42.2<1>:d    r2.3<0;1,0>:d                   
(W)     mov (1|M0)               r42.3<1>:d    r2.4<0;1,0>:d                   
(W)     mov (1|M0)               r42.4<1>:d    r2.5<0;1,0>:d                   
(W)     mov (1|M0)               r42.5<1>:d    r2.6<0;1,0>:d                   
(W)     mov (1|M0)               r42.6<1>:d    r2.7<0;1,0>:d                   
(W)     mov (1|M0)               r42.7<1>:d    r1.6<0;1,0>:d                   
(W)     mov (1|M0)               r68.1<1>:d    r1.7<0;1,0>:d                   
(W)     mov (1|M0)               r68.2<1>:d    0:w                              
(W)     cmp (1|M0)    (eq)f1.0   null<1>:w     r3.28<0;1,0>:ub   2:w              
(W)     mov (1|M0)               r68.12<1>:uw  f0.1<0;1,0>:uw                  
(f0.0)  cmp (8|M0)    (ne)f0.0   null<1>:d     r40.6<0;1,0>:d    0:w              
(W)     shr (1|M0)               r40.7<1>:ud   r4.1<0;1,0>:ud    2:w              
(W)     shr (1|M0)               r41.5<1>:ud   r5.0<0;1,0>:ud    2:w              
// Token loop. Per token: k0..k3 (x4 at kat + 0/8/16/24), the value word for this row, alpha, beta.
L1944:
(W)     mul (1|M0)               acc0.0<1>:d   r68.2<0;1,0>:d    r40.14<0;1,0>:uw {I@2}
(W)     mach (1|M0)              r95.0<1>:d    r68.2<0;1,0>:d    r40.7<0;1,0>:d  
(W)     mov (1|M0)               f1.1<1>:uw    r68.12<0;1,0>:uw                
        add (8|M0)               r98.0<1>:d    r95.0<0;1,0>:d    r72.0<1;1,0>:d   {Compacted,I@2}
(W)     add (1|M0)               r3.5<1>:d     r95.0<0;1,0>:d    r41.5<0;1,0>:d  
        add (8|M0)               r4.0<1>:d     r98.0<1;1,0>:d    r41.4<0;1,0>:d   {Compacted,I@2}
        sync.nop                             null                             {Compacted,$9.src}
        add3 (8|M0)              r8.0<1>:d     r98.0<1;0>:d      r41.4<0;0>:d      8:w               {$8.src}
        shl (8|M0)               r5.0<1>:d     r4.0<1;1,0>:d     4:w               {Compacted,I@2}
        add3 (8|M0)              r9.0<1>:d     r98.0<1;0>:d      r41.4<0;0>:d      16:w              
        shl (8|M0)               r7.0<1>:d     r8.0<1;1,0>:d     4:w               {Compacted,I@3}
        sync.nop                             null                             {Compacted,$7.src}
        addc (8|M0)              r6.0<1>:ud    r5.0<1;1,0>:ud    r41.6<0;1,0>:ud  {AccWrEn,Compacted,I@3}
        add3 (8|M0)              r13.0<1>:d    r98.0<1;0>:d      r41.4<0;0>:d      24:w              
        shl (8|M0)               r12.0<1>:d    r9.0<1;1,0>:d     4:w               {Compacted,I@4}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r11.0<1>:ud   r7.0<1;1,0>:ud    r41.6<0;1,0>:ud  {AccWrEn,Compacted,I@5}
        shl (8|M0)               r16.0<1>:d    r13.0<1;1,0>:d    4:w               {Compacted,I@4}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r15.0<1>:ud   r12.0<1;1,0>:ud   r41.6<0;1,0>:ud  {AccWrEn,Compacted,I@5}
(W)     shl (1|M0)               r3.6<1>:d     r3.5<0;1,0>:d     4:w              
        mov (8|M0)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r5.0<1>:ud    r16.0<1;1,0>:ud   r41.6<0;1,0>:ud  {AccWrEn,Compacted,I@5}
(W)     shr (1|M0)               r12.2<1>:ud   r3.5<0;1,0>:ud    28:w              
        mov (8|M0)               r19.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r17.0<1>:ud   r3.6<0;1,0>:ud    r41.6<0;1,0>:ud  {AccWrEn,I@5}
        shr (8|M0)               r4.0<1>:ud    r4.0<1;1,0>:ud    28:w              
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r68.2<0;1,0>:d    r3.4<0;1,0>:uw  
(W)     mach (1|M0)              r20.0<1>:d    r68.2<0;1,0>:d    r3.2<0;1,0>:d   
(W)     mov (1|M0)               r24.0<2>:f    r17.0<0;1,0>:f                   {Compacted,I@5}
(W)     add (1|M0)               r68.4<1>:d    r20.0<0;1,0>:d    r40.0<0;1,0>:d   {Compacted,I@1}
(W)     add3 (1|M0)              r24.1<2>:ud   r7.0<0;0>:ud      r12.2<0;0>:ud     r41.7<0>:ud     
(W)     shl (1|M0)               r7.1<1>:d     r68.4<0;1,0>:d    2:w               {I@2}
(W)     shr (1|M0)               r12.1<1>:ud   r68.4<0;1,0>:ud   30:w              
(W)     addc (1|M0)              r12.0<1>:ud   r7.1<0;1,0>:ud    r42.1<0;1,0>:ud  {AccWrEn,I@2}
        sync.nop                             null                             {Compacted,F@1}
(W)     send.ugm (1|M0)          r23      r24     null:0  0x0            0x0210B580           {$10} // wr:1+0, rd:1; load.ugm.d32x4t.a64
(W)     mov (1|M0)               r22.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r16.0<2>:f    r12.0<0;1,0>:f                   {Compacted,I@2}
(W)     add3 (1|M0)              r16.1<2>:ud   r22.0<0;0>:ud     r12.1<0;0>:ud     r42.2<0>:ud      {I@1}
(W)     addc (1|M0)              r20.0<1>:ud   r7.1<0;1,0>:ud    r42.3<0;1,0>:ud  {AccWrEn}
(W)     send.ugm (1|M0)          r21      r16     null:0  0x0            0x02108580           {A@1,$11} // wr:1+0, rd:1; load.ugm.d32x1t.a64
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    28:w              
        shr (8|M0)               r9.0<1>:ud    r9.0<1;1,0>:ud    28:w              
        shr (8|M0)               r13.0<1>:ud   r13.0<1;1,0>:ud   28:w              
(W)     mov (1|M0)               r22.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        add3 (8|M0)              r26.1<2>:ud   r10.0<1;0>:ud     r4.0<1;0>:ud      r41.7<0>:ud     
(W)     mov (1|M0)               r30.0<2>:f    r20.0<0;1,0>:f                   {Compacted,I@6}
        sync.nop                             null                             {Compacted,$11.src}
        add3 (8|M0)              r16.1<2>:ud   r14.0<1;0>:ud     r8.0<1;0>:ud      r41.7<0>:ud      {I@5}
        sync.nop                             null                             {Compacted,$10.src}
        add3 (8|M0)              r24.1<2>:ud   r18.0<1;0>:ud     r9.0<1;0>:ud      r41.7<0>:ud      {I@5}
        add3 (8|M0)              r28.1<2>:ud   r19.0<1;0>:ud     r13.0<1;0>:ud     r41.7<0>:ud      {I@5}
        mov (8|M0)               r26.0<2>:d    r6.0<1;1,0>:d                   
(W)     add3 (1|M0)              r30.1<2>:ud   r22.0<0;0>:ud     r12.1<0;0>:ud     r42.4<0>:ud      {I@6}
        mov (8|M0)               r16.0<2>:d    r11.0<1;1,0>:d                  
        mov (8|M0)               r24.0<2>:d    r15.0<1;1,0>:d                  
        mov (8|M0)               r28.0<2>:d    r5.0<1;1,0>:d                   
// loads of the four k vectors and the values vector for this token
        send.ugm (8|M0)          r120     r26     null:0  0x0            0x04403580           {A@5,$12} // wr:2+0, rd:4; load.ugm.d32x4.a64
(W)     send.ugm (1|M0)          r80      r30     null:0  0x0            0x02108580           {A@1,$13} // wr:1+0, rd:1; load.ugm.d32x1t.a64
        send.ugm (8|M0)          r112     r16     null:0  0x0            0x04403580           {A@3,$14} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r104     r24     null:0  0x0            0x04403580           {A@2,$15} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r108     r28     null:0  0x0            0x04403580           {A@1,$0} // wr:2+0, rd:4; load.ugm.d32x4.a64
(W&f1.0) sel (1|M0)              r3.5<1>:f     r23.2<0;1,0>:f    r23.3<0;1,0>:f   {$10.dst}
(W&f1.1) sel (1|M0)              r7.0<1>:f     r23.1<0;1,0>:f    r3.5<0;1,0>:f    {F@1}
(W)     mov (1|M0)               f1.1<1>:uw    r40.3<0;1,0>:uw                  {F@1}
        sync.nop                             null                             {Compacted,$11.dst}
(W)     add (1|M0)               r68.5<1>:f    r21.0<0;1,0>:f    r77.0<0;1,0>:f   {Compacted,$8.dst}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:f     r68.5<0;1,0>:f    20.0:f               {F@1}
(W&f1.1) sel (1|M0)              r68.3<1>:f    r23.0<0;1,0>:f    r7.0<0;1,0>:f   
(f0.1)  goto (8|M0)                          L2944                  L2944                
// biased <= 20: softplus = log2(1 + exp2(biased * log2 e)) * ln 2
L2872:
(W)     mul (1|M0)               r3.5<1>:f     r68.5<0;1,0>:f    1.442695e+00:f              
(W)     math.exp (1|M0)          r4.0<1>:f     r3.5<0;1,0>:f                    {@1,$1}
(W)     add (1|M0)               r5.0<1>:f     r4.0<0;1,0>:f     1.0:f               {Compacted,$1.dst}
(W)     math.log (1|M0)          r6.0<1>:f     r5.0<0;1,0>:f                    {@1,$2}
(W)     mul (1|M0)               r68.5<1>:f    r6.0<0;1,0>:f     6.931472e-01:f               {$2.dst}
// decay = exp2((softplus * log2 e) * rate); gate = rcp(1 + exp2(raw * -log2 e)) (math.exp = native exp2, math.inv = reciprocal)
L2944:
        join (8|M0)                          L4888                                
L2960:
        mul (8|M0)               acc0.0<1>:f   r73.0<1;1,0>:f    r115.0<1;1,0>:f  {Compacted,$14.dst}
(W)     mul (1|M0)               r3.5<1>:f     r68.5<0;1,0>:f    1.442695e+00:f               {F@2}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r114.0<1;0>:f     r82.0<1>:f      
        sync.nop                             null                             {Compacted,$7.dst}
(W)     mul (1|M0)               r7.0<1>:f     r3.5<0;1,0>:f     r76.0<0;1,0>:f   {Compacted,F@2}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r113.0<1;0>:f     r86.0<1>:f      
(W)     math.exp (1|M0)          r95.1<1>:f    r7.0<0;1,0>:f                    {@2,$8}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r112.0<1;0>:f     r78.0<1>:f      
(W)     mul (1|M0)               r8.0<1>:f     r80.0<0;1,0>:f    -1.442695e+00:f               {$13.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r123.0<1;0>:f     r75.0<1>:f       {$12.dst}
(W)     math.exp (1|M0)          r9.0<1>:f     r8.0<0;1,0>:f                    {@2,$10}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r122.0<1;0>:f     r74.0<1>:f      
(W)     add (1|M0)               r10.0<1>:f    r9.0<0;1,0>:f     1.0:f               {Compacted,$10.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r121.0<1;0>:f     r71.0<1>:f      
(W)     math.inv (1|M0)          r11.0<1>:f    r10.0<0;1,0>:f                   {@2,$11}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r120.0<1;0>:f     r70.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r107.0<1;0>:f     r90.0<1>:f       {$15.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r106.0<1;0>:f     r87.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r105.0<1;0>:f     r83.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r104.0<1;0>:f     r79.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r111.0<1;0>:f     r103.0<1>:f      {$0.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r110.0<1;0>:f     r102.0<1>:f     
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r109.0<1;0>:f     r94.0<1>:f      
        mad (8|M0)               r6.0<1>:f     acc0.0<1;0>:f     r108.0<1;0>:f     r91.0<1>:f      
(W)     add (1|M0)               r11.1<1>:f    r6.0<0;1,0>:f     r6.1<0;1,0>:f    {F@1}
(W)     add (1|M0)               r11.2<1>:f    r6.2<0;1,0>:f     r6.3<0;1,0>:f   
(W)     add (1|M0)               r4.0<1>:f     r6.4<0;1,0>:f     r6.5<0;1,0>:f   
(W)     add (1|M0)               r4.1<1>:f     r6.6<0;1,0>:f     r6.7<0;1,0>:f   
        sync.nop                             null                             {Compacted,$11.dst}
(W)     add (1|M0)               r12.0<1>:f    r11.1<0;1,0>:f    r11.2<0;1,0>:f   {F@3}
(W)     add (1|M0)               r5.0<1>:f     r4.0<0;1,0>:f     r4.1<0;1,0>:f    {Compacted,F@2}
(W)     add (1|M0)               r13.0<1>:f    r12.0<0;1,0>:f    r5.0<0;1,0>:f    {Compacted,F@1}
        sync.nop                             null                             {Compacted,$8.dst}
(W)     mad (1|M0)               r3.5<1>:f     r68.3<0;0>:f      r13.0<0;0>:f      -r95.1<0>:f      {F@1}
(W)     mul (1|M0)               r84.0<1>:f    r3.5<0;1,0>:f     r11.0<0;1,0>:f   {Compacted,F@1}
(~f0.0) goto (8|M0)                          L3584                  L3584                
// deferred and lane 0: deltas[(t*heads + head)*128 + row] = delta
L3464:
(W)     shl (1|M0)               r3.5<1>:d     r68.4<0;1,0>:d    7:w               {F@1}
(W)     add (1|M0)               r4.0<1>:d     r3.5<0;1,0>:d     r40.2<0;1,0>:d   {I@1}
(W)     shl (1|M0)               r4.1<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     shr (1|M0)               r5.0<1>:ud    r4.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r6.0<1>:ud    r4.1<0;1,0>:ud    r42.5<0;1,0>:ud  {AccWrEn,I@2}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r8.0<2>:f     r6.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r8.1<2>:ud    r7.0<0;0>:ud      r5.0<0;0>:ud      r42.6<0>:ud      {I@1}
(W)     send.ugm (1|M0)          null     r8      r84:1   0x0            0x02008584           {A@1,$1} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L3584:
        join (8|M0)                          L4888                                
// product = lane sum of the 16-fma chain of s . k, delta = fma(-decay, product, value) * gate; s = fma(k, delta, s * decay) for all 16 floats;
// then q (x4 at +0/8/16/24) loads and the second chain / lane sum give answer
L3600:
        shl (8|M0)               r4.0<1>:d     r98.0<1;1,0>:d    4:w               {Compacted}
        add3 (8|M0)              r5.0<1>:d     r95.0<0;0>:d      r72.0<1;0>:d      8:w              
        addc (8|M0)              r6.0<1>:ud    r4.0<1;1,0>:ud    r41.6<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        shl (8|M0)               r7.0<1>:d     r5.0<1;1,0>:d     4:w               {Compacted,I@2}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$1.src}
        addc (8|M0)              r8.0<1>:ud    r7.0<1;1,0>:ud    r41.6<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        shr (8|M0)               r5.0<1>:ud    r5.0<1;1,0>:ud    28:w              
        mov (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        shr (8|M0)               r20.0<1>:ud   r98.0<1;1,0>:ud   28:w              
        add3 (8|M0)              r12.1<2>:ud   r11.0<1;0>:ud     r5.0<1;0>:ud      r41.7<0>:ud      {I@2}
        mov (8|M0)               r12.0<2>:d    r8.0<1;1,0>:d                   
        add3 (8|M0)              r4.0<1>:d     r95.0<0;0>:d      r72.0<1;0>:d      16:w              
        send.ugm (8|M0)          r16      r12     null:0  0x0            0x04403580           {A@2,$2} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add3 (8|M0)              r14.1<2>:ud   r10.0<1;0>:ud     r20.0<1;0>:ud     r41.7<0>:ud     
        mov (8|M0)               r14.0<2>:d    r6.0<1;1,0>:d                   
        shl (8|M0)               r9.0<1>:d     r4.0<1;1,0>:d     4:w               {Compacted,I@3}
        send.ugm (8|M0)          r24      r14     null:0  0x0            0x04403580           {A@2,$7} // wr:2+0, rd:4; load.ugm.d32x4.a64
        addc (8|M0)              r7.0<1>:ud    r9.0<1;1,0>:ud    r41.6<0;1,0>:ud  {AccWrEn,Compacted,I@1}
        shr (8|M0)               r4.0<1>:ud    r4.0<1;1,0>:ud    28:w              
        mov (8|M0)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r5.0<1>:d     r95.0<0;0>:d      r72.0<1;0>:d      24:w              
        add3 (8|M0)              r28.1<2>:ud   r22.0<1;0>:ud     r4.0<1;0>:ud      r41.7<0>:ud      {I@2}
        mov (8|M0)               r28.0<2>:d    r7.0<1;1,0>:d                   
        shl (8|M0)               r8.0<1>:d     r5.0<1;1,0>:d     4:w               {Compacted,I@3}
        send.ugm (8|M0)          r32      r28     null:0  0x0            0x04403580           {A@2,$8} // wr:2+0, rd:4; load.ugm.d32x4.a64
        addc (8|M0)              r10.0<1>:ud   r8.0<1;1,0>:ud    r41.6<0;1,0>:ud  {AccWrEn,Compacted,I@1}
        shr (8|M0)               r5.0<1>:ud    r5.0<1;1,0>:ud    28:w              
        mov (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mul (8|M0)               acc0.0<1>:f   r73.0<1;1,0>:f    r95.1<0;1,0>:f   {Compacted,A@1}
        add3 (8|M0)              r12.1<2>:ud   r11.0<1;0>:ud     r5.0<1;0>:ud      r41.7<0>:ud      {$2.src}
        mov (8|M0)               r12.0<2>:d    r10.0<1;1,0>:d                  
        mul (8|M0)               acc1.0<1>:f   r82.0<1;1,0>:f    r95.1<0;1,0>:f   {Compacted}
        send.ugm (8|M0)          r36      r12     null:0  0x0            0x04403580           {A@1,$10} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mad (8|M0)               r73.0<1>:f    acc0.0<1;0>:f     r115.0<1;0>:f     r84.0<0>:f       {Compacted}
        mul (8|M0)               acc0.0<1>:f   r86.0<1;1,0>:f    r95.1<0;1,0>:f   {Compacted}
        mad (8|M0)               r82.0<1>:f    acc1.0<1;0>:f     r114.0<1;0>:f     r84.0<0>:f       {Compacted}
        mul (8|M0)               acc1.0<1>:f   r78.0<1;1,0>:f    r95.1<0;1,0>:f   {Compacted}
        mad (8|M0)               r86.0<1>:f    acc0.0<1;0>:f     r113.0<1;0>:f     r84.0<0>:f       {Compacted}
        mul (8|M0)               acc0.0<1>:f   r75.0<1;1,0>:f    r95.1<0;1,0>:f   {Compacted}
        mad (8|M0)               r78.0<1>:f    acc1.0<1;0>:f     r112.0<1;0>:f     r84.0<0>:f       {Compacted}
        mul (8|M0)               acc1.0<1>:f   r74.0<1;1,0>:f    r95.1<0;1,0>:f   {Compacted}
        mad (8|M0)               r75.0<1>:f    acc0.0<1;0>:f     r123.0<1;0>:f     r84.0<0>:f       {Compacted}
        mul (8|M0)               acc0.0<1>:f   r71.0<1;1,0>:f    r95.1<0;1,0>:f   {Compacted}
        mad (8|M0)               r74.0<1>:f    acc1.0<1;0>:f     r122.0<1;0>:f     r84.0<0>:f       {Compacted}
        mul (8|M0)               acc1.0<1>:f   r70.0<1;1,0>:f    r95.1<0;1,0>:f   {Compacted}
        mad (8|M0)               r71.0<1>:f    acc0.0<1;0>:f     r121.0<1;0>:f     r84.0<0>:f       {Compacted}
        mul (8|M0)               acc0.0<1>:f   r90.0<1;1,0>:f    r95.1<0;1,0>:f   {Compacted}
        mad (8|M0)               r70.0<1>:f    acc1.0<1;0>:f     r120.0<1;0>:f     r84.0<0>:f       {Compacted}
        mul (8|M0)               acc1.0<1>:f   r87.0<1;1,0>:f    r95.1<0;1,0>:f   {Compacted}
        mad (8|M0)               r90.0<1>:f    acc0.0<1;0>:f     r107.0<1;0>:f     r84.0<0>:f       {Compacted}
        mad (8|M0)               r87.0<1>:f    acc1.0<1;0>:f     r106.0<1;0>:f     r84.0<0>:f       {Compacted}
        mul (8|M0)               acc0.0<1>:f   r103.0<1;1,0>:f   r95.1<0;1,0>:f   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r94.0<1;1,0>:f    r95.1<0;1,0>:f   {Compacted}
        mad (8|M0)               r103.0<1>:f   acc0.0<1;0>:f     r111.0<1;0>:f     r84.0<0>:f       {Compacted}
        mad (8|M0)               r94.0<1>:f    acc1.0<1;0>:f     r109.0<1;0>:f     r84.0<0>:f       {Compacted}
        cmp (8|M0)    (eq)f1.1   null<1>:w     r41.0<1;1,0>:w    0:w              
        mul (8|M0)               acc0.0<1>:f   r73.0<1;1,0>:f    r19.0<1;1,0>:f   {Compacted,$2.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r18.0<1;0>:f      r82.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r17.0<1;0>:f      r86.0<1>:f      
        mul (8|M0)               acc1.0<1>:f   r83.0<1;1,0>:f    r95.1<0;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r16.0<1;0>:f      r78.0<1>:f      
        mad (8|M0)               r83.0<1>:f    acc1.0<1;0>:f     r105.0<1;0>:f     r84.0<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r27.0<1;0>:f      r75.0<1>:f       {$7.dst}
        mul (8|M0)               acc1.0<1>:f   r79.0<1;1,0>:f    r95.1<0;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r26.0<1;0>:f      r74.0<1>:f      
        mad (8|M0)               r79.0<1>:f    acc1.0<1;0>:f     r104.0<1;0>:f     r84.0<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r25.0<1;0>:f      r71.0<1>:f      
        mul (8|M0)               acc1.0<1>:f   r102.0<1;1,0>:f   r95.1<0;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r24.0<1;0>:f      r70.0<1>:f      
        mad (8|M0)               r102.0<1>:f   acc1.0<1;0>:f     r110.0<1;0>:f     r84.0<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r35.0<1;0>:f      r90.0<1>:f       {$8.dst}
        mul (8|M0)               acc1.0<1>:f   r91.0<1;1,0>:f    r95.1<0;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r34.0<1;0>:f      r87.0<1>:f      
        mad (8|M0)               r91.0<1>:f    acc1.0<1;0>:f     r108.0<1;0>:f     r84.0<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r33.0<1;0>:f      r83.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r32.0<1;0>:f      r79.0<1>:f       {F@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r39.0<1;0>:f      r103.0<1>:f      {$10.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r38.0<1;0>:f      r102.0<1>:f      {F@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r37.0<1;0>:f      r94.0<1>:f      
        mad (8|M0)               r5.0<1>:f     acc0.0<1;0>:f     r36.0<1;0>:f      r91.0<1>:f       {F@6}
(W)     mov (4|M0)               r81.0<1>:ud   r5.0<1;1,0>:ud                   {F@1}
(W)     mov (4|M0)               r69.4<1>:ud   r5.4<1;1,0>:ud                  
(~f1.1) goto (8|M0)                          L4824                  L4824                
// lane 0: y[(t*heads + head)*128 + row] = answer * 1/sqrt(128)
L4576:
(W)     shl (1|M0)               r7.0<1>:d     r68.4<0;1,0>:d    7:w               {Compacted}
(W)     add (1|M0)               r3.5<1>:f     r81.0<0;1,0>:f    r81.1<0;1,0>:f   {I@4}
(W)     add (1|M0)               r8.1<1>:d     r7.0<0;1,0>:d     r40.2<0;1,0>:d   {I@1}
(W)     add (1|M0)               r3.6<1>:f     r81.2<0;1,0>:f    r81.3<0;1,0>:f  
(W)     add (1|M0)               r4.1<1>:f     r69.4<0;1,0>:f    r69.5<0;1,0>:f  
(W)     add (1|M0)               r4.2<1>:f     r69.6<0;1,0>:f    r69.7<0;1,0>:f  
(W)     shl (1|M0)               r8.2<1>:d     r8.1<0;1,0>:d     2:w               {I@1}
(W)     add (1|M0)               r4.0<1>:f     r3.5<0;1,0>:f     r3.6<0;1,0>:f    {F@3}
(W)     add (1|M0)               r5.0<1>:f     r4.1<0;1,0>:f     r4.2<0;1,0>:f    {F@2}
(W)     addc (1|M0)              r10.0<1>:ud   r8.2<0;1,0>:ud    r42.7<0;1,0>:ud  {AccWrEn,I@1}
(W)     shr (1|M0)               r9.0<1>:ud    r8.1<0;1,0>:ud    30:w              
(W)     add (1|M0)               r6.0<1>:f     r4.0<0;1,0>:f     r5.0<0;1,0>:f    {Compacted,F@1}
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r12.0<2>:d    r10.0<0;1,0>:d                   {I@3}
(W)     mul (1|M0)               r8.0<1>:f     r6.0<0;1,0>:f     0x3DB504F3:f               {F@1}
(W)     add3 (1|M0)              r12.1<2>:ud   r11.0<0;0>:ud     r9.0<0;0>:ud      r68.1<0>:ud      {I@2}
(W)     send.ugm (1|M0)          null     r12     r8:1    0x0            0x02008584           {A@1,$9} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L4824:
        join (8|M0)                          L4888                                
// next token
L4840:
(W)     add (1|M0)               r68.2<1>:d    r68.2<0;1,0>:d    1:w              
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r68.2<0;1,0>:ud   r42.0<0;1,0>:ud  {I@1}
(f1.1)  goto.b (8|M0)                        L4888                  L1944                
L4888:
        join (8|M0)                          L5096                                
L4904:
        mov (8|M0)               r64.0<1>:ud   r91.0<1;1,0>:ud                 
        mov (8|M0)               r65.0<1>:ud   r94.0<1;1,0>:ud                 
        mov (8|M0)               r66.0<1>:ud   r102.0<1;1,0>:ud                
        mov (8|M0)               r67.0<1>:ud   r103.0<1;1,0>:ud                
        mov (8|M0)               r58.0<1>:ud   r79.0<1;1,0>:ud                 
        mov (8|M0)               r59.0<1>:ud   r83.0<1;1,0>:ud                 
        mov (8|M0)               r60.0<1>:ud   r87.0<1;1,0>:ud                 
        mov (8|M0)               r61.0<1>:ud   r90.0<1;1,0>:ud                 
        mov (8|M0)               r52.0<1>:f    r78.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r53.0<1>:f    r86.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r54.0<1>:f    r82.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r55.0<1>:f    r73.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r46.0<1>:f    r70.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r47.0<1>:f    r71.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r48.0<1>:f    r74.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r49.0<1>:f    r75.0<1;1,0>:f                   {Compacted}
L5096:
        join (8|M0)                          L5112                                
// Not deferred: store the four state words back (state4[base4 + 0/8/16/24])
L5112:
(W)     cmp (8|M0)    (ne)f0.1   null<1>:d     r40.6<0;1,0>:d    0:w              
(f0.1)  goto (8|M0)                          L5240                  L5240                
L5144:
        sync.nop                             null                             {Compacted,$3.dst}
        send.ugm (8|M0)          null     r44     r46:4   0x0            0x04003584           {A@1,$11} // wr:2+4, rd:0; store.ugm.d32x4.a64
        sync.nop                             null                             {Compacted,$4.dst}
        send.ugm (8|M0)          null     r50     r52:4   0x0            0x04003584           {$2} // wr:2+4, rd:0; store.ugm.d32x4.a64
        sync.nop                             null                             {Compacted,$5.dst}
        send.ugm (8|M0)          null     r56     r58:4   0x0            0x04003584           {A@4,$3} // wr:2+4, rd:0; store.ugm.d32x4.a64
        sync.nop                             null                             {Compacted,$6.dst}
        send.ugm (8|M0)          null     r62     r64:4   0x0            0x04003584           {$4} // wr:2+4, rd:0; store.ugm.d32x4.a64
L5240:
        join (8|M0)                          L5256                                
// Exit: the thread ends.
L5256:
(W)     mov (8|M0)               r127.0<1>:f   r31.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
// Trailer after the thread ends: compiler marker words and illegal-instruction padding.
L5280:
(W)     mov (16|M0)              null<1>:ud    0x56D75229:ud                             
(W)     mov (16|M0)              null<1>:ud    0x109D5917:ud                             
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
