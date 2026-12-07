// moe_iq4xs_m(x, gate, up, routes, act, k, n, used, m): moe_iq4xs over m <= 2 tokens in one dispatch (the
// verify trunk). act[t][slot][r] = silu(gate_e[r] . x[t]) * (up_e[r] . x[t]), e = routes[t][slot]. Grid
// (n / 16, m * used); group y is token y / used's slot y % used. An expert both tokens route to is computed for
// both by token 0's group, from one read of its weights (one SLM gather decodes the weights for both tokens),
// and token 1's group for it leaves. Per token the arithmetic is moe_iq4xs's in its order, so every result is
// bit-identical to moe_iq4xs on that token alone. Native SIMD8, one row per subgroup, stateless 64-bit
// addressing. Baseline ../moe_iq4xs_m.cl.
// SLM pairs[256] (1 KB) holds each byte's two codebook values as FP16: one 4-byte gather decodes two weights.
// Lane l takes block words l + 8p: sub-block j = l / 4 + 2p, x values 32j + 4 (l % 4) .. + 3 and + 16 .. + 19.
// Registers: arguments in r4-r5 (x r4.0-1, gate r4.2-3, up r4.4-5, routes r4.6-7, act r5.0-1, k r5.2, n r5.3,
// used r5.4, m r5.5); flag f1.0: both tokens (token 0's slot whose expert token 1 also routes to).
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
(W)     mov (8|M0)               r108.0<1>:ud  r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
// Fill pairs[e] for e = local id and local id + 128 (codebook of the low and the high nibble, as FP16);
// store.slm.d32 of each.
        cmp (8|M0)    (lt)f0.0   null<1>:uw    r1.0<1;1,0>:uw    0x100:uw              {A@1}
(W)     mov (1|M0)               r123.0<1>:d   r108.1<0;1,0>:d                  {I@3}
(W)     mov (1|M0)               r123.3<1>:d   r108.6<0;1,0>:d                 
(~f0.0) goto (8|M0)                          L1072                  L1072                
L368:
        and (8|M0)               r2.0<1>:w     r1.0<1;1,0>:w     15:w              
(W)     mov (1|M0)               r2.4<1>:f     5.310016e-16:f                              
        cmp (8|M0)    (lt)f0.1   null<1>:uw    r2.0<1;1,0>:uw    0xC:uw              {I@1}
        cmp (8|M0)    (lt)f1.1   null<1>:uw    r2.0<1;1,0>:uw    0x8:uw             
        cmp (8|M0)    (lt)f1.0   null<1>:uw    r2.0<1;1,0>:uw    0x4:uw             
        shr (8|M0)               r6.0<1>:uw    r1.0<1;1,0>:uw    1:w              
(W)     mov (1|M0)               r3.8<1>:hf    0x18:hf                              {$1.dst}
(f0.1)  sel (8|M0)               r7.0<1>:d     r2.4<0;1,0>:d     1901675829:d               {F@2}
(f1.1)  mov (8|M0)               r7.0<1>:f     0xF6EADDCF:f                               {I@1}
        cmp (8|M0)    (lt)f0.1   null<1>:uw    r1.0<1;1,0>:uw    0xC0:uw             
(f1.0)  mov (8|M0)               r7.0<1>:f     0xBFAD9881:f                              
        cmp (8|M0)    (lt)f1.1   null<1>:uw    r1.0<1;1,0>:uw    0x80:uw              {F@2}
        cmp (8|M0)    (lt)f1.0   null<1>:uw    r1.0<1;1,0>:uw    0x40:uw              {F@1}
        shl (8|M0)               r3.0<1>:w     r1.0<1;1,0>:w     3:w              
        bfn.0x78 (8|M0)          r11.0<1>:uw   r6.0<1;0>:uw      r3.8<0;0>:w       24:w               // (~s0|~s1)^~s2
(f0.1)  sel (8|M0)               r10.0<1>:d    r2.4<0;1,0>:d     1901675829:d              
        bfn.0x78 (8|M0)          r8.0<1>:uw    r3.0<1;0>:uw      r3.8<0;0>:w       24:w               {I@3} // (~s0|~s1)^~s2
(f1.1)  mov (8|M0)               r10.0<1>:f    0xF6EADDCF:f                               {I@2}
        mov (8|M0)               r64.0<1>:d    r11.0<1;1,0>:uw                 
(f1.0)  mov (8|M0)               r10.0<1>:f    0xBFAD9881:f                              
        shl (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     r8.0<1;1,0>:uw   {I@2}
        shl (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    r64.0<1;1,0>:d   {Compacted,A@1}
        asr (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     24:w               {Compacted,I@2}
        asr (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    24:w               {Compacted,I@2}
        mov (8|M0)               r9.0<1>:f     r7.0<1;1,0>:d                    {Compacted,I@2}
        mov (8|M0)               r8.0<1>:f     r10.0<1;1,0>:d                   {Compacted,I@1}
        mov (8|M0)               r16.0<1>:hf   r9.0<1;1,0>:f                    {F@2}
        mov (8|M0)               r7.0<2>:hf    r8.0<1;1,0>:f                    {F@2}
        shl (8|M0)               r8.0<1>:w     r1.0<1;1,0>:w     2:w               {F@1}
        mov (8|M0)               r2.1<2>:uw    r7.0<2;1,0>:uw                  
        mov (8|M0)               r2.0<2>:uw    r16.0<1;1,0>:uw                 
        mov (8|M0)               r13.0<1>:ud   r8.0<1;1,0>:uw                   {I@3}
        mov (8|M0)               r12.8<1>:hf   r16.8<1;1,0>:hf                 
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          null     r13     r2:1    0x0            0x02000504           {$3} // wr:1+1, rd:0; store.slm.d32.a32
(~f1.1) goto (8|M0)                          L1072                  L1072                
L896:
(W)     mov (1|M0)               r2.0<1>:f     5.310016e-16:f                               {$3.src}
        or (8|M0)                r7.0<1>:w     r8.0<1;1,0>:w     512:w              
(f1.0)  sel (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     1901675829:d               {F@1}
        mov (8|M0)               r9.0<2>:uw    r16.0<1;1,0>:uw                 
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   r64.0<1;1,0>:d  
        mov (8|M0)               r8.0<1>:ud    r7.0<1;1,0>:uw                   {I@4}
        shr (8|M0)               r3.0<1>:ud    r3.0<1;1,0>:ud    24:w               {I@2}
        mov (8|M0)               r6.0<2>:hf    r3.0<1;1,0>:ud                   {I@1}
        mov (8|M0)               r16.8<1>:uw   r6.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r9.1<2>:uw    r16.8<1;1,0>:uw                  {I@1}
        send.slm (8|M0)          null     r8      r9:1    0x0            0x02000504           {A@1,$4} // wr:1+1, rd:0; store.slm.d32.a32
L1072:
        join (8|M0)                          L1088                                
// SLM fence, then the barrier: the table is complete.
L1088:
        sync.nop                             null                             {Compacted,$3.src}
(W)     send.slm (1|M0)          r2       r108    null:0  0x0            0x0210001F           {$5} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$1.dst}
(W)     mov (2|M0)               r3.10<1>:ub   r108.11<0;1,0>:ub                {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$5.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$6} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
// t = slot / used, own = slot % used (through the reciprocal of used, corrected).
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r5.4<0;1,0>:d     0:w               {$2.dst}
(W)     shl (1|M0)               r5.6<1>:d     r123.0<0;1,0>:d   4:w               {Compacted}
(W)     mov (8|M0)               r125.0<1>:w   0x76543210:v                              
(W)     add (1|M0)               r123.6<1>:d   r108.8<0;1,0>:ub  r5.6<0;1,0>:d    {I@2}
(~f0.0) goto (8|M0)                          L1288                  L1288                
L1256:
(W)     mov (2|M0)               r123.0<1>:d   -1:w                              
        goto (8|M0)                          L1288                  L1712                
L1288:
        join (8|M0)                          L1712                                
L1304:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r2.0<1>:f     r5.4<0;1,0>:ud                   {Compacted,A@1}
(W)     mov (1|M0)               r3.4<1>:f     0xB4C00000:f                               {Compacted,$6.src}
(W)     math.inv (1|M0)          r3.3<1>:f     r2.0<0;1,0>:f                    {@2,$7}
(W)     mov (1|M0)               r3.2<1>:f     r123.3<0;1,0>:ud                
        sync.nop                             null                             {Compacted,$7.dst}
(W)     mad (1|M0)               r5.6<1>:f     r3.3<0;0>:f       r3.4<0;0>:f       r3.3<0>:f        {A@2}
(W)     mov (1|M0)               r2.1<1>:ud    r2.0<0;1,0>:f                   
(W)     mov (1|M0)               r6.0<1>:ud    r3.2<0;1,0>:f                    {F@2}
(W)     mul (1|M0)               r5.7<1>:f     r3.2<0;1,0>:f     r5.6<0;1,0>:f    {F@1}
(W)     add (1|M0)               r3.0<1>:d     r5.4<0;1,0>:d     -r2.1<0;1,0>:d   {I@2}
(W)     add (1|M0)               r3.1<1>:d     r123.3<0;1,0>:d   -r6.0<0;1,0>:d   {I@2}
(W)     mov (1|M0)               r7.0<1>:ud    r5.7<0;1,0>:f                    {F@1}
(W)     mov (1|M0)               r7.4<1>:f     r3.0<0;1,0>:ud                   {Compacted,I@3}
(W)     mov (1|M0)               r7.5<1>:f     r3.1<0;1,0>:ud                   {I@2}
(W)     mov (1|M0)               r7.1<1>:f     r7.0<0;1,0>:ud                   {Compacted,I@1}
(W)     mad (1|M0)               r7.2<1>:f     r3.2<0;0>:f       r7.1<0;0>:f       -r2.0<0>:f       {F@1}
(W)     mad (1|M0)               r8.0<1>:f     r7.5<0;0>:f       r7.1<0;0>:f       -r7.4<0>:f       {$4.src}
(W)     add (1|M0)               r9.0<1>:f     r7.2<0;1,0>:f     r8.0<0;1,0>:f    {Compacted,F@1}
(W)     mul (1|M0)               r10.0<1>:f    r5.6<0;1,0>:f     r9.0<0;1,0>:f    {Compacted,F@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r11.0<1>:ud   r10.0<0;1,0>:f                   {A@1}
(W)     add (1|M0)               r11.1<1>:d    r11.0<0;1,0>:d    r7.0<0;1,0>:d    {Compacted,I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r11.1<0;1,0>:d    r5.8<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r6.0<1>:d     r11.1<0;1,0>:d    r5.4<0;1,0>:d   
(W)     add (1|M0)               r6.1<1>:d     r123.3<0;1,0>:d   -r6.0<0;1,0>:d   {I@1}
(W)     cmp (1|M0)    (ge)f1.0   r12.0<1>:ud   r6.1<0;1,0>:ud    r5.4<0;1,0>:ud   {I@1}
(W)     and (1|M0)               r2.0<1>:d     r5.4<0;1,0>:d     r12.0<0;1,0>:d   {Compacted,I@1}
(W)     add3 (1|M0)              r123.1<1>:d   r11.0<0;0>:d      r7.0<0;0>:d       -r12.0<0>:d     
(W)     add3 (1|M0)              r123.0<1>:d   r123.3<0;0>:d     -r6.0<0;0>:d      -r2.0<0>:d       {I@2}
L1712:
        join (8|M0)                          L1728                                
// load.ugm.d32x1t: the expert, routes[t * 2 * used + own]; m == 1 has no partner.
L1728:
(W)     shl (1|M0)               r12.2<1>:d    r123.1<0;1,0>:d   1:w               {I@3}
(W)     mov (1|M0)               r12.1<1>:d    r4.6<0;1,0>:d                   
(W)     mul (1|M0)               acc0.0<1>:d   r12.2<0;1,0>:d    r5.8<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r2.0<1>:d     r12.2<0;1,0>:d    r5.4<0;1,0>:d   
        sync.nop                             null                             {Compacted,$6.src}
(W)     add (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     r123.0<0;1,0>:d  {Compacted,I@1}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r5.5<0;1,0>:ud    0x1:uw             
(W)     shl (1|M0)               r3.1<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.6<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r6.0<1>:ud    r3.1<0;1,0>:ud    r12.1<0;1,0>:ud  {AccWrEn,I@2}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$4.src}
(W)     mov (1|M0)               r8.0<2>:f     r6.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r8.1<2>:ud    r7.0<0;0>:ud      r5.6<0;0>:ud      r4.7<0>:ud       {I@1}
(W)     send.ugm (1|M0)          r12      r8      null:0  0x0            0x02108580           {A@1,$8} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(f0.0)  goto (8|M0)                          L1968                  L1968                
L1936:
(W)     mov (1|M0)               r123.2<1>:d   r5.4<0;1,0>:d                   
        goto (8|M0)                          L1968                  L2208                
L1968:
        join (8|M0)                          L2208                                
// Partner search: for i < used, load.ugm.d32x1t of the other token's routes[i]; partner = i where it equals
// the expert (used when none).
L1984:
(W)     add (1|M0)               r2.0<1>:d     -r12.2<0;1,0>:d   2:w               {Compacted,$8.dst}
(W)     mov (1|M0)               r4.6<1>:d     0:w                              
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.8<0;1,0>:uw   {Compacted,I@2}
(W)     mov (1|M0)               r123.2<1>:d   r5.4<0;1,0>:d                   
(W)     mach (1|M0)              r10.0<1>:d    r2.0<0;1,0>:d     r5.4<0;1,0>:d    {Compacted}
L2040:
(W)     add (1|M0)               r2.0<1>:d     r10.0<0;1,0>:d    r4.6<0;1,0>:d    {Compacted,I@1}
(W)     shl (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     shr (1|M0)               r3.0<1>:ud    r2.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r6.0<1>:ud    r2.1<0;1,0>:ud    r12.1<0;1,0>:ud  {AccWrEn,I@2}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r8.0<2>:f     r6.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r8.1<2>:ud    r7.0<0;0>:ud      r3.0<0;0>:ud      r4.7<0>:ud       {I@1}
(W)     send.ugm (1|M0)          r9       r8      null:0  0x0            0x02108580           {A@1,$9} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     cmp (1|M0)    (eq)f0.0   r5.6<1>:d     r9.0<0;1,0>:d     r12.0<0;1,0>:d   {Compacted,$9.dst}
(W)     bfn.0xD8 (1|M0)          r123.2<1>:ud  r5.6<0;0>:ud      r4.6<0;0>:ud      r123.2<0>:ud     {I@1} // s0&s1|~s0&s2
(W)     add (1|M0)               r4.6<1>:d     r4.6<0;1,0>:d     1:w              
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r4.6<0;1,0>:ud    r5.4<0;1,0>:ud   {I@1}
(f1.1)  goto.b (8|M0)                        L2208                  L2040                
L2208:
        join (8|M0)                          L2224                                
// A row past n leaves; so does token 1's group for an expert token 0 also routes to.
L2224:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r123.6<0;1,0>:ud  r5.3<0;1,0>:ud  
(~f1.0) goto (8|M0)                          L13632                  L13632                
L2256:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r123.2<0;1,0>:ud  r5.4<0;1,0>:ud  
(W&f1.1) cmp (8|M0)   (eq)f1.1   null<1>:d     r123.1<0;1,0>:d   1:w              
(f1.1)  goto (8|M0)                          L13632                  L13632                
// both = token 0 with a partner; blocks = k / 256 (none: zero sums).
L2304:
(W)     mul (1|M0)               acc0.0<1>:ud  r12.0<0;1,0>:ud   r5.6<0;1,0>:uw   {$8.dst}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r123.2<0;1,0>:ud  r5.4<0;1,0>:ud  
(W)     mach (1|M0)              r3.0<1>:ud    r12.0<0;1,0>:ud   r5.3<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r123.5<1>:d   r4.0<0;1,0>:d                   
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W&f1.0) cmp (8|M0)   (gt)f1.0   null<1>:ud    r5.4<0;1,0>:ud    r123.3<0;1,0>:ud
(W)     shr (1|M0)               r123.3<1>:ud  r5.2<0;1,0>:ud    8:w              
(W)     addc (1|M0)              r6.0<1>:ud    r2.0<0;1,0>:ud    r123.6<0;1,0>:ud {AccWrEn,I@3}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r123.3<0;1,0>:d   0:w               {I@2}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r6.0<0;1,0>:ud    r123.6<0;1,0>:uw {I@3}
(W)     mach (1|M0)              r9.0<1>:ud    r6.0<0;1,0>:ud    r123.3<0;1,0>:ud {AccWrEn}
(W)     add (1|M0)               r5.6<1>:ud    r7.0<0;1,0>:ud    r3.0<0;1,0>:ud   {Compacted,I@3}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r123.3<0;1,0>:ud  r5.12<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r10.0<1>:d    r123.3<0;1,0>:ud  r5.6<0;1,0>:d   
(W)     mul (1|M0)               acc0.0<1>:ud  r8.0<0;1,0>:ud    0x88:uw              {I@3}
(W)     mach (1|M0)              r13.0<1>:ud   r8.0<0;1,0>:ud    0x88:ud              {AccWrEn}
(W)     add (1|M0)               r11.0<1>:d    r9.0<0;1,0>:d     r10.0<0;1,0>:d   {Compacted,I@3}
(W)     mov (1|M0)               r12.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               r14.0<1>:d    r11.0<0;1,0>:d    0x88:uw              {I@2}
(W)     addc (1|M0)              r2.0<1>:ud    r12.0<0;1,0>:ud   r4.2<0;1,0>:ud   {AccWrEn,I@2}
(W)     add (1|M0)               r15.0<1>:d    r13.0<0;1,0>:d    r14.0<0;1,0>:d   {Compacted,I@2}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r11.0<1>:ud   r12.0<0;1,0>:ud   r4.4<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r11.1<1>:ud   r2.0<0;1,0>:ud                   {I@4}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r123.1<0;1,0>:ud  r5.4<0;1,0>:uw  
(W)     mach (1|M0)              r8.0<1>:ud    r123.1<0;1,0>:ud  r5.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r123.4<1>:d   r4.1<0;1,0>:d                   
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r2.1<1>:d     r8.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r5.6<1>:d     r7.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.0<1>:ud    r7.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r124.0<1>:ud  r5.6<0;1,0>:ud    r123.5<0;1,0>:ud {AccWrEn,I@2}
(W)     add3 (1|M0)              r4.6<1>:ud    r3.0<0;0>:ud      r15.0<0;0>:ud     r4.3<0>:ud      
(W)     or (1|M0)                r3.0<1>:d     r2.1<0;1,0>:d     r2.0<0;1,0>:d    {Compacted,I@3}
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r4.2<1>:ud    r6.0<0;0>:ud      r15.0<0;0>:ud     r4.5<0>:ud      
(W)     add3 (1|M0)              r4.7<1>:ud    r9.0<0;0>:ud      r3.0<0;0>:ud      r123.4<0>:ud     {I@2}
(~f0.1) goto (8|M0)                          L2912                  L2912                
L2848:
        mov (8|M0)               r112.0<1>:ud  0x0:ud                             
        mov (8|M0)               r111.0<1>:ud  0x0:ud                             
        mov (8|M0)               r110.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r109.0<1>:f   0.0:f                               {Compacted}
        goto (8|M0)                          L2912                  L12360                
L2912:
        join (8|M0)                          L12360                                
// Loop set-up: the row's gate and up blocks (expert * n + row) * blocks * 136, the tokens' x addresses.
L2928:
        shl (8|M0)               r2.0<1>:d     r125.0<1;1,0>:uw  2:w              
        shr (8|M0)               r3.0<1>:ud    r125.0<1;1,0>:uw  2:w              
        and (8|M0)               r121.0<1>:d   r2.0<1;1,0>:d     12:w               {Compacted,I@2}
        add (8|M0)               acc0.0<1>:d   r3.0<1;1,0>:d     2:w               {Compacted,I@2}
        add (8|M0)               acc2.0<1>:d   r3.0<1;1,0>:d     4:w               {Compacted}
        add (8|M0)               r2.0<1>:d     r3.0<1;1,0>:d     6:w               {Compacted}
        shl (8|M0)               r7.0<1>:d     acc0.0<1;1,0>:d   2:w              
        shl (8|M0)               r9.0<1>:d     acc2.0<1;1,0>:d   2:w              
        shl (8|M0)               r10.0<1>:d    r2.0<1;1,0>:d     2:w               {Compacted,I@3}
        shl (8|M0)               r122.0<1>:d   r125.0<1;1,0>:uw  3:w              
        and (8|M0)               r120.0<1>:d   r125.0<1;1,0>:uw  28:w              
(W)     mov (1|M0)               r4.5<1>:f     0.0:f                               {Compacted}
(W)     mov (1|M0)               r4.3<1>:d     15:w                              
(W)     mov (1|M0)               r5.7<1>:d     224:w                              
(W)     mov (1|M0)               r4.4<1>:d     0:w                              
        mov (8|M0)               r109.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r110.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r111.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r112.0<1>:f   0.0:f                               {Compacted}
(W)     mov (2|M0)               r4.0<1>:f     r11.0<1;1,0>:f                   {Compacted}
        shl (8|M0)               r119.0<1>:d   r3.0<1;1,0>:d     1:w               {Compacted}
        shl (8|M0)               r117.0<1>:d   acc0.0<1;1,0>:d   1:w              
        shl (8|M0)               r115.0<1>:d   acc2.0<1;1,0>:d   1:w              
        shl (8|M0)               r113.0<1>:d   r2.0<1;1,0>:d     1:w               {Compacted}
        and (8|M0)               r118.0<1>:d   r7.0<1;1,0>:d     28:w               {Compacted}
        and (8|M0)               r116.0<1>:d   r9.0<1;1,0>:d     28:w               {Compacted}
        and (8|M0)               r114.0<1>:d   r10.0<1;1,0>:d    28:w               {Compacted}
// Loop over the k / 256 blocks. load.ugm.d32x4 (two of token a's eight): x values of the lane.
L3232:
(W)     shl (1|M0)               r2.0<1>:d     r4.4<0;1,0>:d     8:w               {Compacted,I@7}
(W)     mov (1|M0)               r76.0<2>:d    r4.1<0;1,0>:d                    {F@1}
        bfn.0xF8 (8|M0)          r68.0<1>:ud   r122.0<1;0>:ud    r5.7<0;0>:ud      r2.0<0>:ud       {I@2} // s0&s1|s2
(W)     mov (1|M0)               r76.1<2>:d    r4.6<0;1,0>:d                   
        or (8|M0)                r19.0<1>:d    r68.0<1;1,0>:d    r121.0<1;1,0>:d  {Compacted,I@2}
(W)     mov (1|M0)               r78.0<2>:f    r4.0<0;1,0>:f                    {Compacted}
        shl (8|M0)               r3.0<1>:d     r19.0<1;1,0>:d    2:w               {Compacted,I@1}
        shr (8|M0)               r6.0<1>:ud    r19.0<1;1,0>:ud   30:w              
        addc (8|M0)              r7.0<1>:ud    r124.0<0;1,0>:ud  r3.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     mov (1|M0)               r78.1<2>:d    r4.2<0;1,0>:d                   
        add3 (8|M0)              r8.0<1>:ud    acc0.0<1;0>:ud    r4.7<0;0>:ud      r6.0<1>:ud       {I@3}
        addc (8|M0)              r9.0<1>:ud    r7.0<1;1,0>:ud    0x40:ud              {AccWrEn,Compacted,I@3}
        mov (8|M0)               r12.0<2>:d    r7.0<1;1,0>:d                   
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r12.1<2>:d    r8.0<1;1,0>:d                    {I@4}
        add (8|M0)               r14.1<2>:ud   r10.0<1;1,0>:ud   r8.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r14.0<2>:d    r9.0<1;1,0>:d                   
        send.ugm (8|M0)          r84      r12     null:0  0x0            0x04403580           {A@3,$12} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r96      r14     null:0  0x0            0x04403580           {A@1,$13} // wr:2+0, rd:4; load.ugm.d32x4.a64
// Without both, token b's x is zero; with both, load.ugm.d32x4 (eight) of token b's (x + k) values of the lane.
(f1.0)  goto (8|M0)                          L3888                  L3888                
L3488:
        mov (8|M0)               r64.0<1>:ud   0x0:ud                             
        mov (8|M0)               r65.0<1>:ud   0x0:ud                             
        mov (8|M0)               r66.0<1>:ud   0x0:ud                             
        mov (8|M0)               r67.0<1>:ud   0x0:ud                             
        mov (8|M0)               r44.0<1>:ud   0x0:ud                              {$10.dst}
        mov (8|M0)               r45.0<1>:ud   0x0:ud                             
        mov (8|M0)               r46.0<1>:ud   0x0:ud                             
        mov (8|M0)               r47.0<1>:ud   0x0:ud                             
        mov (8|M0)               r60.0<1>:ud   0x0:ud                             
        mov (8|M0)               r61.0<1>:ud   0x0:ud                             
        mov (8|M0)               r62.0<1>:ud   0x0:ud                             
        mov (8|M0)               r63.0<1>:ud   0x0:ud                             
        mov (8|M0)               r36.0<1>:ud   0x0:ud                             
        mov (8|M0)               r37.0<1>:ud   0x0:ud                             
        mov (8|M0)               r38.0<1>:ud   0x0:ud                             
        mov (8|M0)               r39.0<1>:ud   0x0:ud                             
        mov (8|M0)               r40.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r41.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r42.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r43.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r56.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r57.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r58.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r59.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r48.0<1>:f    0.0:f                               {Compacted,$11.dst}
        mov (8|M0)               r49.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r50.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r51.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r52.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r53.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r54.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r55.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L3888                  L4424                
L3888:
        join (8|M0)                          L4424                                
L3904:
        addc (8|M0)              r2.0<1>:ud    r5.2<0;1,0>:ud    r19.0<1;1,0>:ud  {AccWrEn,Compacted}
        shl (8|M0)               r3.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@1}
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   2:w              
        shr (8|M0)               r2.0<1>:ud    r2.0<1;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r3.0<1;1,0>:ud    r123.5<0;1,0>:ud {AccWrEn,Compacted,I@3}
        or (8|M0)                r6.0<1>:d     r6.0<1;1,0>:d     r2.0<1;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r20.0<2>:d    r7.0<1;1,0>:d                    {I@2}
        add3 (8|M0)              r8.0<1>:ud    acc0.0<1;0>:ud    r6.0<1;0>:ud      r123.4<0>:ud     {I@2}
        addc (8|M0)              r9.0<1>:ud    r7.0<1;1,0>:ud    0x40:ud              {AccWrEn,Compacted}
        mov (8|M0)               r20.1<2>:d    r8.0<1;1,0>:d                    {I@2}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r11.0<1>:ud   r7.0<1;1,0>:ud    0x100:ud              {AccWrEn,Compacted}
        add (8|M0)               r22.1<2>:ud   r10.0<1;1,0>:ud   r8.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$12.src}
        addc (8|M0)              r13.0<1>:ud   r7.0<1;1,0>:ud    0x140:ud              {AccWrEn,Compacted}
        mov (8|M0)               r22.0<2>:d    r9.0<1;1,0>:d                   
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$13.src}
        addc (8|M0)              r15.0<1>:ud   r7.0<1;1,0>:ud    0x200:ud              {AccWrEn,Compacted}
        add (8|M0)               r24.1<2>:ud   r12.0<1;1,0>:ud   r8.0<1;1,0>:ud   {Compacted,I@5}
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r17.0<1>:ud   r7.0<1;1,0>:ud    0x240:ud              {AccWrEn,Compacted}
        add (8|M0)               r26.1<2>:ud   r14.0<1;1,0>:ud   r8.0<1;1,0>:ud   {Compacted,I@5}
        mov (8|M0)               r2.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r3.0<1>:ud    r7.0<1;1,0>:ud    0x300:ud              {AccWrEn,Compacted}
        mov (8|M0)               r24.0<2>:d    r11.0<1;1,0>:d                  
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r18.0<1>:ud   r7.0<1;1,0>:ud    0x340:ud              {AccWrEn,Compacted}
        add (8|M0)               r28.1<2>:ud   r16.0<1;1,0>:ud   r8.0<1;1,0>:ud   {Compacted,I@7}
        mov (8|M0)               r19.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r26.0<2>:d    r13.0<1;1,0>:d                  
        add (8|M0)               r30.1<2>:ud   r2.0<1;1,0>:ud    r8.0<1;1,0>:ud   {Compacted,I@7}
        add (8|M0)               r32.1<2>:ud   r6.0<1;1,0>:ud    r8.0<1;1,0>:ud   {Compacted,I@6}
        mov (8|M0)               r28.0<2>:d    r15.0<1;1,0>:d                  
        add (8|M0)               r34.1<2>:ud   r19.0<1;1,0>:ud   r8.0<1;1,0>:ud   {Compacted,I@5}
        mov (8|M0)               r30.0<2>:d    r17.0<1;1,0>:d                  
        mov (8|M0)               r32.0<2>:d    r3.0<1;1,0>:d                   
        mov (8|M0)               r34.0<2>:d    r18.0<1;1,0>:d                  
        send.ugm (8|M0)          r36      r20     null:0  0x0            0x04403580           {$14} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r60      r22     null:0  0x0            0x04403580           {$15} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r40      r24     null:0  0x0            0x04403580           {$0} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r56      r26     null:0  0x0            0x04403580           {A@7,$1} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r44      r28     null:0  0x0            0x04403580           {A@5,$10} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r64      r30     null:0  0x0            0x04403580           {A@3,$2} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r48      r32     null:0  0x0            0x04403580           {A@2,$11} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r52      r34     null:0  0x0            0x04403580           {A@1,$3} // wr:2+0, rd:4; load.ugm.d32x4.a64
L4424:
        join (8|M0)                          L12360                                
// Gate block: load.ugm.d32 its first word (d and the 16 high scale bits), load.ugm.d32x32t its 32 nibble words
// at once (transposed: one message for the subgroup), load.ugm.d32x1t its 4 bytes of low scale nibbles;
// load.ugm.d32x4 (six) the rest of token a's x.
L4440:
        add (8|M0)               acc0.0<1>:d   r68.0<1;1,0>:d    128:w               {Compacted}
        add (8|M0)               acc2.0<1>:d   r68.0<1;1,0>:d    64:w               {Compacted}
        or (8|M0)                r2.0<1>:d     acc0.0<1;1,0>:d   r121.0<1;1,0>:d 
        or (8|M0)                r6.0<1>:d     acc2.0<1;1,0>:d   r121.0<1;1,0>:d 
        shl (8|M0)               r9.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@2}
        shr (8|M0)               r2.0<1>:ud    r2.0<1;1,0>:ud    30:w              
        addc (8|M0)              r10.0<1>:ud   r124.0<0;1,0>:ud  r9.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        add (8|M0)               acc2.0<1>:d   r68.0<1;1,0>:d    192:w               {Compacted}
        shl (8|M0)               r3.0<1>:d     r6.0<1;1,0>:d     2:w               {Compacted}
        add3 (8|M0)              r11.0<1>:ud   acc0.0<1;0>:ud    r4.7<0;0>:ud      r2.0<1>:ud       {I@4}
        sync.nop                             null                             {Compacted,$13.src}
        addc (8|M0)              r14.0<1>:ud   r10.0<1;1,0>:ud   0x40:ud              {AccWrEn,Compacted,I@4}
        or (8|M0)                r8.0<1>:d     acc2.0<1;1,0>:d   r121.0<1;1,0>:d 
        mov (8|M0)               r15.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        shr (8|M0)               r7.0<1>:ud    r6.0<1;1,0>:ud    30:w              
        addc (8|M0)              r9.0<1>:ud    r124.0<0;1,0>:ud  r3.0<1;1,0>:ud   {AccWrEn,Compacted,I@6}
        mov (8|M0)               r12.0<2>:d    r10.0<1;1,0>:d                   {$12.src}
        add (8|M0)               r16.1<2>:ud   r15.0<1;1,0>:ud   r11.0<1;1,0>:ud  {Compacted,I@4}
        mov (8|M0)               r12.1<2>:d    r11.0<1;1,0>:d                  
        add3 (8|M0)              r2.0<1>:ud    acc0.0<1;0>:ud    r4.7<0;0>:ud      r7.0<1>:ud       {I@5}
        shl (8|M0)               r11.0<1>:d    r8.0<1;1,0>:d     2:w               {Compacted}
        addc (8|M0)              r10.0<1>:ud   r9.0<1;1,0>:ud    0x40:ud              {AccWrEn,Compacted,I@6}
        shr (8|M0)               r6.0<1>:ud    r8.0<1;1,0>:ud    30:w              
        mov (8|M0)               r20.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$14.src}
        addc (8|M0)              r3.0<1>:ud    r124.0<0;1,0>:ud  r11.0<1;1,0>:ud  {AccWrEn,Compacted,I@4}
        mov (8|M0)               r18.0<2>:d    r9.0<1;1,0>:d                   
        add3 (8|M0)              r7.0<1>:ud    acc0.0<1;0>:ud    r4.7<0;0>:ud      r6.0<1>:ud       {I@4}
        addc (8|M0)              r9.0<1>:ud    r3.0<1;1,0>:ud    0x40:ud              {AccWrEn,Compacted,I@3}
        mov (8|M0)               r16.0<2>:d    r14.0<1;1,0>:d                  
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r8.0<1>:ud    r4.1<0;1,0>:ud    0x4:ud              {AccWrEn}
        add (8|M0)               r22.1<2>:ud   r20.0<1;1,0>:ud   r2.0<1;1,0>:ud   {Compacted,$15.src}
        mov (8|M0)               r22.0<2>:d    r10.0<1;1,0>:d                  
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r11.0<1>:ud   r4.1<0;1,0>:ud    0x8:ud              {AccWrEn}
        send.ugm (8|M0)          r88      r12     null:0  0x0            0x04403580           {$4} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r12.0<2>:d    r3.0<1;1,0>:d                    {$4.src}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        mov (8|M0)               r18.1<2>:d    r2.0<1;1,0>:d                   
(W)     send.ugm (1|M0)          r2       r76     null:0  0x0            0x04100580           {A@1,$5} // wr:2+0, rd:1; load.ugm.d32.a64
(W)     add (1|M0)               r2.3<2>:ud    r3.0<0;1,0>:ud    r4.6<0;1,0>:ud   {$5.dst}
(W)     mov (1|M0)               r2.2<2>:d     r11.0<0;1,0>:d                  
        send.ugm (8|M0)          r92      r16     null:0  0x0            0x04403580           {$6} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r12.1<2>:d    r7.0<1;1,0>:d                   
        add (8|M0)               r16.1<2>:ud   r14.0<1;1,0>:ud   r7.0<1;1,0>:ud   {Compacted,$6.src}
(W)     mov (2|M0)               r7.0<1>:ud    r2.2<1;1,0>:ud                   {I@3}
(W)     mov (1|M0)               r6.0<2>:f     r8.0<0;1,0>:f                    {Compacted}
        sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          r80      r7      null:0  0x0            0x0240E580           {$7} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     add (1|M0)               r6.1<2>:ud    r10.0<0;1,0>:ud   r4.6<0;1,0>:ud  
        send.ugm (8|M0)          r72      r18     null:0  0x0            0x04403580           {$8} // wr:2+0, rd:4; load.ugm.d32x4.a64
        sync.nop                             null                             {Compacted,$8.src}
(W)     send.ugm (1|M0)          r19      r6      null:0  0x0            0x02108580           {A@1,$9} // wr:1+0, rd:1; load.ugm.d32x1t.a64
        mov (8|M0)               r16.0<2>:d    r9.0<1;1,0>:d                   
        send.ugm (8|M0)          r68      r22     null:0  0x0            0x04403580           {$5} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r100     r16     null:0  0x0            0x04403580           {A@1,$12} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r104     r12     null:0  0x0            0x04403580           {$13} // wr:2+0, rd:4; load.ugm.d32x4.a64
        sync.nop                             null                             {Compacted,$2.src}
// Per p = 0..3 (the lane's word l + 8p): load.slm.d32 (four) gathers pairs[byte], two FP16 weights per byte;
// the scale (6 bits, minus 32) times d; token a's two dots and fma into its block sum; with both, token b's
// from the same weights.
        mov (8|M0)               r31.0<1>:f    r59.0<1;1,0>:f                   {Compacted,$1.dst}
        sync.nop                             null                             {Compacted,$3.src}
        mov (8|M0)               r35.0<1>:f    r60.0<1;1,0>:f                   {Compacted,$15.dst}
        mov (8|M0)               r24.0<1>:f    r58.0<1;1,0>:f                   {Compacted,$0.src}
        mov (8|M0)               r25.0<1>:f    r57.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r21.0<1>:f    r52.0<1;1,0>:f                   {Compacted,$3.dst}
        mov (8|M0)               r52.0<1>:f    r64.0<1;1,0>:f                   {Compacted,$2.dst}
        mov (8|M0)               r127.0<1>:f   r53.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r126.0<1>:f   r54.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r27.0<1>:f    r55.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r26.0<1>:f    r56.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r30.0<1>:f    r63.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r29.0<1>:f    r62.0<1;1,0>:f                   {Compacted,$10.src}
        mov (8|M0)               r28.0<1>:f    r61.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r34.0<1>:f    r67.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r33.0<1>:f    r66.0<1;1,0>:f                   {Compacted,$11.src}
        mov (8|M0)               r32.0<1>:f    r65.0<1;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r5.6<1>:d     r2.1<0;1,0>:uw                  
(W)     mov (1|M0)               r5.5<1>:f     r2.0<0;1,0>:hf                  
        sync.nop                             null                             {Compacted,$13.src}
        shr (8|M0)               r12.0<1>:ud   r5.6<0;1,0>:ud    r119.0<1;1,0>:d  {I@1}
        shl (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    4:w               {Compacted,I@1}
        and (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    48:w               {Compacted,I@1}
        shr (8|M0)               r14.0<1>:ud   r80.0<1;1,0>:ud   22:w               {$7.dst}
        shr (8|M0)               r7.0<1>:ud    r80.0<1;1,0>:ud   14:w              
        and (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    1020:w               {Compacted,I@2}
        shr (8|M0)               acc0.0<1>:ud  r19.0<0;1,0>:ud   r120.0<1;1,0>:d  {$9.dst}
        shr (8|M0)               r10.0<1>:ud   r80.0<1;1,0>:ud   6:w              
        and (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     1020:w               {Compacted,I@4}
        bfn.0xF8 (8|M0)          r8.0<1>:ud    acc0.0<1;0>:ud    r4.3<0;0>:ud      r12.0<1>:ud      // s0&s1|s2
        send.slm (8|M0)          r9       r14     null:0  0x0            0x02100500           {A@5,$7} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r13      r7      null:0  0x0            0x02100500           {A@2,$9} // wr:1+0, rd:1; load.slm.d32.a32
        shl (8|M0)               r6.0<1>:d     r80.0<1;1,0>:d    2:w               {Compacted}
        and (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    1020:w               {Compacted}
        and (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     1020:w               {Compacted,I@2}
        send.slm (8|M0)          r11      r10     null:0  0x0            0x02100500           {A@2,$14} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r12.0<1>:d    r8.0<1;1,0>:d     -32:w               {Compacted}
        send.slm (8|M0)          r3       r6      null:0  0x0            0x02100500           {A@2,$15} // wr:1+0, rd:1; load.slm.d32.a32
        mov (8|M0)               r14.0<1>:uw   r9.1<2;1,0>:uw                   {$7.dst}
        mov (8|M0)               r15.0<1>:f    r12.0<1;1,0>:d                   {Compacted,I@2}
        mov (8|M0)               r6.0<1>:uw    r9.0<2;1,0>:uw                   {$15.src}
        sync.nop                             null                             {Compacted,$9.dst}
        mov (8|M0)               r16.0<1>:uw   r13.0<2;1,0>:uw                  {$12.src}
        mov (8|M0)               r18.0<1>:f    r14.0<1;1,0>:hf                  {I@3}
        mul (8|M0)               r60.0<1>:f    r5.5<0;1,0>:f     r15.0<1;1,0>:f   {Compacted,F@2}
        mov (8|M0)               r59.0<1>:f    r6.0<1;1,0>:hf                   {I@2}
        mov (8|M0)               r15.0<1>:uw   r13.1<2;1,0>:uw                  {F@2}
        mov (8|M0)               r17.0<1>:uw   r11.0<2;1,0>:uw                  {$14.dst}
        mov (8|M0)               r58.0<1>:f    r16.0<1;1,0>:hf                  {I@3}
        mul (8|M0)               acc0.0<1>:f   r99.0<1;1,0>:f    r18.0<1;1,0>:f   {Compacted,$13.dst}
        sync.nop                             null                             {Compacted,$12.dst}
        mul (8|M0)               acc1.0<1>:f   r87.0<1;1,0>:f    r59.0<1;1,0>:f   {Compacted,F@3}
        mov (8|M0)               r14.0<1>:f    r15.0<1;1,0>:hf                  {I@2}
        mov (8|M0)               r16.0<1>:uw   r11.1<2;1,0>:uw                  {F@4}
        mov (8|M0)               r12.0<1>:uw   r3.0<2;1,0>:uw                   {$15.dst}
        mov (8|M0)               r57.0<1>:f    r17.0<1;1,0>:hf                  {I@3}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r86.0<1;0>:f      r58.0<1>:f      
        mov (8|M0)               r13.0<1>:f    r16.0<1;1,0>:hf                  {I@2}
        mov (8|M0)               r17.0<1>:uw   r3.1<2;1,0>:uw                   {F@3}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r98.0<1;0>:f      r14.0<1>:f      
        mov (8|M0)               r64.0<1>:f    r12.0<1;1,0>:hf                  {I@2}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r85.0<1;0>:f      r57.0<1>:f      
        mov (8|M0)               r11.0<1>:f    r17.0<1;1,0>:hf                  {I@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r97.0<1;0>:f      r13.0<1>:f       {F@5}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r84.0<1;0>:f      r64.0<1>:f       {F@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r96.0<1;0>:f      r11.0<1>:f       {F@3}
        add (8|M0)               acc0.0<1>:f   acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               r66.0<1>:f    r4.5<0;0>:f       acc0.0<1;0>:f     r60.0<1>:f       {Compacted}
(f1.0)  goto (8|M0)                          L6032                  L6032                
L6008:
        mov (8|M0)               r53.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L6032                  L6184                
L6032:
        join (8|M0)                          L6184                                
L6048:
        mul (8|M0)               acc0.0<1>:f   r39.0<1;1,0>:f    r59.0<1;1,0>:f   {Compacted,$14.dst}
        mul (8|M0)               acc1.0<1>:f   r30.0<1;1,0>:f    r18.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r38.0<1;0>:f      r58.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r29.0<1;0>:f      r14.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r37.0<1;0>:f      r57.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r28.0<1;0>:f      r13.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r36.0<1;0>:f      r64.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r35.0<1;0>:f      r11.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               r53.0<1>:f    r4.5<0;0>:f       acc0.0<1;0>:f     r60.0<1>:f       {Compacted}
L6184:
        join (8|M0)                          L12360                                
L6200:
        shr (8|M0)               r3.0<1>:ud    r5.6<0;1,0>:ud    r117.0<1;1,0>:d 
        shr (8|M0)               r13.0<1>:ud   r81.0<1;1,0>:ud   22:w               {F@5}
        shl (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     4:w               {Compacted,I@2}
        shr (8|M0)               acc0.0<1>:ud  r19.0<0;1,0>:ud   r118.0<1;1,0>:d  {A@1}
        shr (8|M0)               r11.0<1>:ud   r81.0<1;1,0>:ud   14:w              
        and (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    1020:w               {Compacted,I@4}
        and (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     48:w               {Compacted,I@4}
        shr (8|M0)               r9.0<1>:ud    r81.0<1;1,0>:ud   6:w              
        and (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    1020:w               {Compacted,I@4}
        bfn.0xF8 (8|M0)          r6.0<1>:ud    acc0.0<1;0>:ud    r4.3<0;0>:ud      r3.0<1>:ud       {I@3} // s0&s1|s2
        send.slm (8|M0)          r2       r13     null:0  0x0            0x02100500           {$7} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r12      r11     null:0  0x0            0x02100500           {A@2,$9} // wr:1+0, rd:1; load.slm.d32.a32
        and (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     1020:w               {Compacted}
        shl (8|M0)               r7.0<1>:d     r81.0<1;1,0>:d    2:w               {Compacted}
        send.slm (8|M0)          r10      r9      null:0  0x0            0x02100500           {A@2,$0} // wr:1+0, rd:1; load.slm.d32.a32
        and (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     1020:w               {Compacted,I@1}
        add (8|M0)               r3.0<1>:d     r6.0<1;1,0>:d     -32:w               {Compacted}
        send.slm (8|M0)          r8       r7      null:0  0x0            0x02100500           {A@2,$1} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$1.src}
        mov (8|M0)               r7.0<1>:uw    r2.0<2;1,0>:uw                   {$7.dst}
        mov (8|M0)               r13.0<1>:uw   r2.1<2;1,0>:uw                  
        mov (8|M0)               r14.0<1>:f    r3.0<1;1,0>:d                    {Compacted,I@3}
        sync.nop                             null                             {Compacted,$0.src}
        mov (8|M0)               r9.0<1>:uw    r12.0<2;1,0>:uw                  {$9.dst}
        mov (8|M0)               r64.0<1>:f    r7.0<1;1,0>:hf                   {I@3}
        mov (8|M0)               r11.0<1>:uw   r10.0<2;1,0>:uw                  {$0.dst}
        mov (8|M0)               r76.0<1>:f    r13.0<1;1,0>:hf                  {I@3}
        mul (8|M0)               r65.0<1>:f    r5.5<0;1,0>:f     r14.0<1;1,0>:f   {Compacted,F@3}
        mov (8|M0)               r63.0<1>:f    r9.0<1;1,0>:hf                   {I@2}
        sync.nop                             null                             {Compacted,$8.dst}
        mul (8|M0)               acc0.0<1>:f   r75.0<1;1,0>:f    r64.0<1;1,0>:f   {Compacted,F@4}
        mov (8|M0)               r14.0<1>:uw   r12.1<2;1,0>:uw                  {F@3}
        mov (8|M0)               r62.0<1>:f    r11.0<1;1,0>:hf                  {I@2}
        mul (8|M0)               acc1.0<1>:f   r71.0<1;1,0>:f    r76.0<1;1,0>:f   {Compacted,$5.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r74.0<1;0>:f      r63.0<1>:f       {F@4}
        mov (8|M0)               r79.0<1>:f    r14.0<1;1,0>:hf                  {I@1}
        mov (8|M0)               r15.0<1>:uw   r10.1<2;1,0>:uw                 
        mov (8|M0)               r6.0<1>:uw    r8.0<2;1,0>:uw                   {$1.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r73.0<1;0>:f      r62.0<1>:f       {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r70.0<1;0>:f      r79.0<1>:f       {F@2}
        mov (8|M0)               r15.0<1>:f    r15.0<1;1,0>:hf                  {I@2}
        mov (8|M0)               r16.0<1>:uw   r8.1<2;1,0>:uw                  
        mov (8|M0)               r61.0<1>:f    r6.0<1;1,0>:hf                   {I@2}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r69.0<1;0>:f      r15.0<1>:f       {F@2}
        mov (8|M0)               r14.0<1>:f    r16.0<1;1,0>:hf                  {I@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r72.0<1;0>:f      r61.0<1>:f       {F@3}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r68.0<1;0>:f      r14.0<1>:f       {F@2}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               r60.0<1>:f    r66.0<1;0>:f      acc0.0<1;0>:f     r65.0<1>:f       {Compacted}
(~f1.0) goto (8|M0)                          L7008                  L7008                
L6872:
        mul (8|M0)               acc0.0<1>:f   r43.0<1;1,0>:f    r64.0<1;1,0>:f   {Compacted,$0.dst}
        mul (8|M0)               acc1.0<1>:f   r31.0<1;1,0>:f    r76.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r42.0<1;0>:f      r63.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r24.0<1;0>:f      r79.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r41.0<1;0>:f      r62.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r25.0<1;0>:f      r15.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r40.0<1;0>:f      r61.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r26.0<1;0>:f      r14.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               r53.0<1>:f    r53.0<1;0>:f      acc0.0<1;0>:f     r65.0<1>:f       {Compacted}
L7008:
        join (8|M0)                          L12360                                
L7024:
        shr (8|M0)               r3.0<1>:ud    r5.6<0;1,0>:ud    r115.0<1;1,0>:d 
        shr (8|M0)               r13.0<1>:ud   r82.0<1;1,0>:ud   22:w              
        shl (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     4:w               {Compacted,I@2}
        shr (8|M0)               acc0.0<1>:ud  r19.0<0;1,0>:ud   r116.0<1;1,0>:d  {A@1}
        shr (8|M0)               r11.0<1>:ud   r82.0<1;1,0>:ud   14:w              
        and (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    1020:w               {Compacted,I@4}
        and (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     48:w               {Compacted,I@4}
        shr (8|M0)               r9.0<1>:ud    r82.0<1;1,0>:ud   6:w              
        and (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    1020:w               {Compacted,I@4}
        bfn.0xF8 (8|M0)          r6.0<1>:ud    acc0.0<1;0>:ud    r4.3<0;0>:ud      r3.0<1>:ud       {I@3} // s0&s1|s2
        send.slm (8|M0)          r2       r13     null:0  0x0            0x02100500           {$7} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r12      r11     null:0  0x0            0x02100500           {A@2,$8} // wr:1+0, rd:1; load.slm.d32.a32
        and (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     1020:w               {Compacted}
        shl (8|M0)               r7.0<1>:d     r82.0<1;1,0>:d    2:w               {Compacted}
        send.slm (8|M0)          r10      r9      null:0  0x0            0x02100500           {A@2,$9} // wr:1+0, rd:1; load.slm.d32.a32
        and (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     1020:w               {Compacted,I@1}
        add (8|M0)               r3.0<1>:d     r6.0<1;1,0>:d     -32:w               {Compacted}
        send.slm (8|M0)          r8       r7      null:0  0x0            0x02100500           {A@2,$10} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$10.src}
        mov (8|M0)               r7.0<1>:uw    r2.0<2;1,0>:uw                   {$7.dst}
        mov (8|M0)               r13.0<1>:uw   r2.1<2;1,0>:uw                  
        mov (8|M0)               r14.0<1>:f    r3.0<1;1,0>:d                    {Compacted,I@3}
        sync.nop                             null                             {Compacted,$9.src}
        mov (8|M0)               r9.0<1>:uw    r12.0<2;1,0>:uw                  {$8.dst}
        mov (8|M0)               r58.0<1>:f    r7.0<1;1,0>:hf                   {I@3}
        mov (8|M0)               r11.0<1>:uw   r10.0<2;1,0>:uw                  {$9.dst}
        mov (8|M0)               r67.0<1>:f    r13.0<1;1,0>:hf                  {I@3}
        mul (8|M0)               r59.0<1>:f    r5.5<0;1,0>:f     r14.0<1;1,0>:f   {Compacted,F@3}
        mov (8|M0)               r57.0<1>:f    r9.0<1;1,0>:hf                   {I@2}
        sync.nop                             null                             {Compacted,$4.dst}
        mul (8|M0)               acc0.0<1>:f   r91.0<1;1,0>:f    r58.0<1;1,0>:f   {Compacted,F@4}
        mov (8|M0)               r14.0<1>:uw   r12.1<2;1,0>:uw                  {F@3}
        mov (8|M0)               r56.0<1>:f    r11.0<1;1,0>:hf                  {I@2}
        mul (8|M0)               acc1.0<1>:f   r95.0<1;1,0>:f    r67.0<1;1,0>:f   {Compacted,$6.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r90.0<1;0>:f      r57.0<1>:f       {F@4}
        mov (8|M0)               r77.0<1>:f    r14.0<1;1,0>:hf                  {I@1}
        mov (8|M0)               r15.0<1>:uw   r10.1<2;1,0>:uw                 
        mov (8|M0)               r6.0<1>:uw    r8.0<2;1,0>:uw                   {$10.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r89.0<1;0>:f      r56.0<1>:f       {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r94.0<1;0>:f      r77.0<1>:f       {F@2}
        mov (8|M0)               r13.0<1>:f    r15.0<1;1,0>:hf                  {I@2}
        mov (8|M0)               r16.0<1>:uw   r8.1<2;1,0>:uw                  
        mov (8|M0)               r55.0<1>:f    r6.0<1;1,0>:hf                   {I@2}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r93.0<1;0>:f      r13.0<1>:f       {F@2}
        mov (8|M0)               r12.0<1>:f    r16.0<1;1,0>:hf                  {I@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r88.0<1;0>:f      r55.0<1>:f       {F@3}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r92.0<1;0>:f      r12.0<1>:f       {F@2}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               r54.0<1>:f    r60.0<1;0>:f      acc0.0<1;0>:f     r59.0<1>:f       {Compacted}
(~f1.0) goto (8|M0)                          L7832                  L7832                
L7696:
        mul (8|M0)               acc0.0<1>:f   r47.0<1;1,0>:f    r58.0<1;1,0>:f   {Compacted,$10.dst}
        mul (8|M0)               acc1.0<1>:f   r34.0<1;1,0>:f    r67.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r46.0<1;0>:f      r57.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r33.0<1;0>:f      r77.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r45.0<1;0>:f      r56.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r32.0<1;0>:f      r13.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r44.0<1;0>:f      r55.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r52.0<1;0>:f      r12.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               r53.0<1>:f    r53.0<1;0>:f      acc0.0<1;0>:f     r59.0<1>:f       {Compacted}
L7832:
        join (8|M0)                          L12360                                
L7848:
        shr (8|M0)               r2.0<1>:ud    r83.0<1;1,0>:ud   22:w              
        shr (8|M0)               r3.0<1>:ud    r83.0<1;1,0>:ud   14:w              
        and (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     1020:w               {Compacted,I@2}
        shr (8|M0)               r7.0<1>:ud    r83.0<1;1,0>:ud   6:w              
        send.slm (8|M0)          r6       r2      null:0  0x0            0x02100500           {A@2,$7} // wr:1+0, rd:1; load.slm.d32.a32
        and (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     1020:w               {Compacted}
        shl (8|M0)               r9.0<1>:d     r83.0<1;1,0>:d    2:w               {Compacted}
        send.slm (8|M0)          r8       r3      null:0  0x0            0x02100500           {A@2,$8} // wr:1+0, rd:1; load.slm.d32.a32
        and (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     1020:w               {Compacted}
        and (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     1020:w               {Compacted,I@2}
        send.slm (8|M0)          r10      r7      null:0  0x0            0x02100500           {A@2,$9} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r14      r9      null:0  0x0            0x02100500           {A@1,$4} // wr:1+0, rd:1; load.slm.d32.a32
        shr (8|M0)               r11.0<1>:ud   r5.6<0;1,0>:ud    r113.0<1;1,0>:d 
        sync.nop                             null                             {Compacted,$7.dst}
        mov (8|M0)               r12.0<1>:uw   r6.0<2;1,0>:uw                   {F@3}
        mov (8|M0)               r13.0<1>:uw   r6.1<2;1,0>:uw                  
        shl (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    4:w               {Compacted,I@3}
        mov (8|M0)               r2.0<1>:uw    r8.0<2;1,0>:uw                   {$8.dst}
        mov (8|M0)               r3.0<1>:uw    r8.1<2;1,0>:uw                  
        mov (8|M0)               r63.0<1>:f    r12.0<1;1,0>:hf                  {I@5}
        mov (8|M0)               r62.0<1>:f    r13.0<1;1,0>:hf                  {I@4}
        shr (8|M0)               acc0.0<1>:ud  r19.0<0;1,0>:ud   r114.0<1;1,0>:d  {A@3}
        and (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    48:w               {Compacted,I@4}
        mov (8|M0)               r16.0<1>:uw   r10.0<2;1,0>:uw                  {$9.dst}
        mov (8|M0)               r9.0<1>:uw    r10.1<2;1,0>:uw                  {$4.src}
        mov (8|M0)               r83.0<1>:f    r2.0<1;1,0>:hf                   {I@6}
        mov (8|M0)               r82.0<1>:f    r3.0<1;1,0>:hf                   {I@5}
        sync.nop                             null                             {Compacted,$13.dst}
        mul (8|M0)               acc2.0<1>:f   r107.0<1;1,0>:f   r63.0<1;1,0>:f   {Compacted,F@4}
        sync.nop                             null                             {Compacted,$12.dst}
        mul (8|M0)               acc3.0<1>:f   r103.0<1;1,0>:f   r62.0<1;1,0>:f   {Compacted,F@4}
        mov (8|M0)               r8.0<1>:uw    r14.0<2;1,0>:uw                  {$4.dst}
        mov (8|M0)               r18.0<1>:uw   r14.1<2;1,0>:uw                 
        bfn.0xF8 (8|M0)          r12.0<1>:ud   acc0.0<1;0>:ud    r4.3<0;0>:ud      r11.0<1>:ud      {I@5} // s0&s1|s2
        mov (8|M0)               r16.0<1>:f    r16.0<1;1,0>:hf                  {I@5}
        mad (8|M0)               acc0.0<1>:f   acc2.0<1;0>:f     r106.0<1;0>:f     r83.0<1>:f       {A@1}
        mad (8|M0)               acc1.0<1>:f   acc3.0<1;0>:f     r102.0<1;0>:f     r82.0<1>:f       {F@5}
        mov (8|M0)               r15.0<1>:f    r9.0<1;1,0>:hf                  
        mov (8|M0)               r76.0<1>:f    r8.0<1;1,0>:hf                  
        mov (8|M0)               r67.0<1>:f    r18.0<1;1,0>:hf                 
        add (8|M0)               r2.0<1>:d     r12.0<1;1,0>:d    -32:w               {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r105.0<1;0>:f     r16.0<1>:f       {F@6}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r101.0<1;0>:f     r15.0<1>:f       {F@4}
        mov (8|M0)               r10.0<1>:f    r2.0<1;1,0>:d                    {Compacted,I@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r104.0<1;0>:f     r76.0<1>:f       {F@5}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r100.0<1;0>:f     r67.0<1>:f       {F@5}
        mul (8|M0)               r64.0<1>:f    r5.5<0;1,0>:f     r10.0<1;1,0>:f   {Compacted,F@3}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               r20.0<1>:f    r54.0<1;0>:f      acc0.0<1;0>:f     r64.0<1>:f       {Compacted,F@2}
(~f1.0) goto (8|M0)                          L8656                  L8656                
L8520:
        mul (8|M0)               acc0.0<1>:f   r51.0<1;1,0>:f    r63.0<1;1,0>:f   {Compacted,$11.dst}
        mul (8|M0)               acc1.0<1>:f   r27.0<1;1,0>:f    r62.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r50.0<1;0>:f      r83.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r126.0<1;0>:f     r82.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r49.0<1;0>:f      r16.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r127.0<1;0>:f     r15.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r48.0<1;0>:f      r76.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r21.0<1;0>:f      r67.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               r53.0<1>:f    r53.0<1;0>:f      acc0.0<1;0>:f     r64.0<1>:f       {Compacted}
L8656:
        join (8|M0)                          L12360                                
// Up block: load.ugm.d32 its first word, load.ugm.d32x1t its low scale nibbles, load.ugm.d32x32t its nibble
// words; then the same four steps p, for both tokens' up sums.
L8672:
(W)     addc (1|M0)              r3.0<1>:ud    r4.0<0;1,0>:ud    0x4:ud              {AccWrEn,A@1}
(W)     send.ugm (1|M0)          r2       r78     null:0  0x0            0x04100580           {$6} // wr:2+0, rd:1; load.ugm.d32.a64
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r7.0<1>:ud    r4.0<0;1,0>:ud    0x8:ud              {AccWrEn}
(W)     mov (1|M0)               r8.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@3}
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$6.dst}
(W)     mov (1|M0)               r2.2<2>:d     r7.0<0;1,0>:d                    {I@2}
(W)     add (1|M0)               r2.3<2>:ud    r9.0<0;1,0>:ud    r4.2<0;1,0>:ud   {I@2}
(W)     add (1|M0)               r8.1<2>:ud    r6.0<0;1,0>:ud    r4.2<0;1,0>:ud  
(W)     mov (2|M0)               r10.0<1>:ud   r2.2<1;1,0>:ud                   {I@2}
(W)     send.ugm (1|M0)          r22      r8      null:0  0x0            0x02108580           {A@1,$7} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     send.ugm (1|M0)          r76      r10     null:0  0x0            0x0240E580           {A@1,$8} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     mov (1|M0)               r124.1<1>:d   r2.1<0;1,0>:uw                  
(W)     mov (1|M0)               r123.7<1>:f   r2.0<0;1,0>:hf                  
        shr (8|M0)               r12.0<1>:ud   r124.1<0;1,0>:ud  r119.0<1;1,0>:d  {I@1}
        shl (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    4:w               {Compacted,I@1}
        and (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    48:w               {Compacted,I@1}
        shr (8|M0)               acc0.0<1>:ud  r22.0<0;1,0>:ud   r120.0<1;1,0>:d  {$7.dst}
        shl (8|M0)               r6.0<1>:d     r76.0<1;1,0>:d    2:w               {Compacted,$8.dst}
        shr (8|M0)               r14.0<1>:ud   r76.0<1;1,0>:ud   22:w              
        shr (8|M0)               r10.0<1>:ud   r76.0<1;1,0>:ud   14:w              
        and (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     1020:w               {Compacted,I@3}
        and (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    1020:w               {Compacted,I@3}
        send.slm (8|M0)          r8       r6      null:0  0x0            0x02100500           {A@2,$9} // wr:1+0, rd:1; load.slm.d32.a32
        shr (8|M0)               r7.0<1>:ud    r76.0<1;1,0>:ud   6:w              
        bfn.0xF8 (8|M0)          r3.0<1>:ud    acc0.0<1;0>:ud    r4.3<0;0>:ud      r12.0<1>:ud      // s0&s1|s2
        send.slm (8|M0)          r11      r14     null:0  0x0            0x02100500           {A@3,$4} // wr:1+0, rd:1; load.slm.d32.a32
        and (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    1020:w               {Compacted}
        and (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     1020:w               {Compacted,I@3}
        send.slm (8|M0)          r13      r10     null:0  0x0            0x02100500           {A@2,$6} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r9       r7      null:0  0x0            0x02100500           {A@1,$7} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r12.0<1>:d    r3.0<1;1,0>:d     -32:w               {Compacted}
        mov (8|M0)               r15.0<1>:f    r12.0<1;1,0>:d                   {Compacted,I@1}
        sync.nop                             null                             {Compacted,$4.dst}
        mov (8|M0)               r6.0<1>:uw    r11.0<2;1,0>:uw                  {$9.src}
        mov (8|M0)               r14.0<1>:uw   r11.1<2;1,0>:uw                 
        sync.nop                             null                             {Compacted,$9.dst}
        mov (8|M0)               r12.0<1>:uw   r8.0<2;1,0>:uw                   {F@1}
        mul (8|M0)               r56.0<1>:f    r123.7<0;1,0>:f   r15.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r55.0<1>:f    r6.0<1;1,0>:hf                   {I@3}
        mov (8|M0)               r16.0<1>:uw   r13.0<2;1,0>:uw                  {$6.dst}
        mov (8|M0)               r61.0<1>:f    r12.0<1;1,0>:hf                  {I@2}
        mov (8|M0)               r15.0<1>:uw   r13.1<2;1,0>:uw                  {F@3}
        mov (8|M0)               r12.0<1>:f    r14.0<1;1,0>:hf                 
        mov (8|M0)               r17.0<1>:uw   r9.0<2;1,0>:uw                   {$7.dst}
        mul (8|M0)               acc0.0<1>:f   r87.0<1;1,0>:f    r55.0<1;1,0>:f   {Compacted,F@3}
        mov (8|M0)               r54.0<1>:f    r16.0<1;1,0>:hf                  {I@3}
        mov (8|M0)               r80.0<1>:f    r15.0<1;1,0>:hf                  {I@2}
        mul (8|M0)               acc1.0<1>:f   r99.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted,F@4}
        mov (8|M0)               r16.0<1>:uw   r9.1<2;1,0>:uw                   {F@3}
        mov (8|M0)               r23.0<1>:f    r17.0<1;1,0>:hf                  {I@2}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r86.0<1;0>:f      r54.0<1>:f      
        mov (8|M0)               r66.0<1>:f    r16.0<1;1,0>:hf                  {I@1}
        mov (8|M0)               r17.0<1>:uw   r8.1<2;1,0>:uw                   {F@3}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r98.0<1;0>:f      r80.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r85.0<1;0>:f      r23.0<1>:f      
        mov (8|M0)               r65.0<1>:f    r17.0<1;1,0>:hf                  {I@1}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r97.0<1;0>:f      r66.0<1>:f       {F@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r84.0<1;0>:f      r61.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r96.0<1;0>:f      r65.0<1>:f       {F@3}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               r81.0<1>:f    r4.5<0;0>:f       acc0.0<1;0>:f     r56.0<1>:f       {Compacted}
(f1.0)  goto (8|M0)                          L9568                  L9568                
L9544:
        mov (8|M0)               r80.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L9568                  L9720                
L9568:
        join (8|M0)                          L9720                                
L9584:
        mul (8|M0)               acc0.0<1>:f   r39.0<1;1,0>:f    r55.0<1;1,0>:f   {Compacted,$14.dst}
        mul (8|M0)               acc1.0<1>:f   r30.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r38.0<1;0>:f      r54.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r29.0<1;0>:f      r80.0<1>:f       {F@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r37.0<1;0>:f      r23.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r28.0<1;0>:f      r66.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r36.0<1;0>:f      r61.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r35.0<1;0>:f      r65.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               r80.0<1>:f    r4.5<0;0>:f       acc0.0<1;0>:f     r56.0<1>:f       {Compacted}
L9720:
        join (8|M0)                          L12360                                
L9736:
        shr (8|M0)               r2.0<1>:ud    r77.0<1;1,0>:ud   22:w              
        shr (8|M0)               r3.0<1>:ud    r77.0<1;1,0>:ud   14:w              
        and (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     1020:w               {Compacted,I@2}
        shr (8|M0)               r7.0<1>:ud    r77.0<1;1,0>:ud   6:w              
        send.slm (8|M0)          r6       r2      null:0  0x0            0x02100500           {A@2,$8} // wr:1+0, rd:1; load.slm.d32.a32
        and (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     1020:w               {Compacted}
        shl (8|M0)               r9.0<1>:d     r77.0<1;1,0>:d    2:w               {Compacted}
        send.slm (8|M0)          r8       r3      null:0  0x0            0x02100500           {A@2,$9} // wr:1+0, rd:1; load.slm.d32.a32
        and (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     1020:w               {Compacted}
        and (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     1020:w               {Compacted,I@2}
        send.slm (8|M0)          r10      r7      null:0  0x0            0x02100500           {A@2,$4} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r14      r9      null:0  0x0            0x02100500           {A@1,$6} // wr:1+0, rd:1; load.slm.d32.a32
        shr (8|M0)               r11.0<1>:ud   r124.1<0;1,0>:ud  r117.0<1;1,0>:d 
        sync.nop                             null                             {Compacted,$8.dst}
        mov (8|M0)               r12.0<1>:uw   r6.0<2;1,0>:uw                   {F@7}
        mov (8|M0)               r13.0<1>:uw   r6.1<2;1,0>:uw                  
        shl (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    4:w               {Compacted,I@3}
        mov (8|M0)               r2.0<1>:uw    r8.0<2;1,0>:uw                   {$9.dst}
        mov (8|M0)               r3.0<1>:uw    r8.1<2;1,0>:uw                  
        mov (8|M0)               r62.0<1>:f    r12.0<1;1,0>:hf                  {I@5}
        mov (8|M0)               r60.0<1>:f    r13.0<1;1,0>:hf                  {I@4}
        shr (8|M0)               acc0.0<1>:ud  r22.0<0;1,0>:ud   r118.0<1;1,0>:d  {A@3}
        and (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    48:w               {Compacted,I@4}
        mov (8|M0)               r16.0<1>:uw   r10.0<2;1,0>:uw                  {$4.dst}
        mov (8|M0)               r9.0<1>:uw    r10.1<2;1,0>:uw                  {$6.src}
        mov (8|M0)               r61.0<1>:f    r2.0<1;1,0>:hf                   {I@6}
        mov (8|M0)               r59.0<1>:f    r3.0<1;1,0>:hf                   {I@5}
        mul (8|M0)               acc2.0<1>:f   r75.0<1;1,0>:f    r62.0<1;1,0>:f   {Compacted,F@4}
        mul (8|M0)               acc3.0<1>:f   r71.0<1;1,0>:f    r60.0<1;1,0>:f   {Compacted,F@4}
        mov (8|M0)               r8.0<1>:uw    r14.0<2;1,0>:uw                  {$6.dst}
        mov (8|M0)               r18.0<1>:uw   r14.1<2;1,0>:uw                 
        bfn.0xF8 (8|M0)          r12.0<1>:ud   acc0.0<1;0>:ud    r4.3<0;0>:ud      r11.0<1>:ud      {I@5} // s0&s1|s2
        mov (8|M0)               r58.0<1>:f    r16.0<1;1,0>:hf                  {I@5}
        mov (8|M0)               r57.0<1>:f    r9.0<1;1,0>:hf                   {I@4}
        mad (8|M0)               acc0.0<1>:f   acc2.0<1;0>:f     r74.0<1;0>:f      r61.0<1>:f       {A@1}
        mad (8|M0)               acc1.0<1>:f   acc3.0<1;0>:f     r70.0<1;0>:f      r59.0<1>:f       {F@6}
        mov (8|M0)               r56.0<1>:f    r8.0<1;1,0>:hf                  
        mov (8|M0)               r55.0<1>:f    r18.0<1;1,0>:hf                 
        add (8|M0)               r2.0<1>:d     r12.0<1;1,0>:d    -32:w               {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r73.0<1;0>:f      r58.0<1>:f       {F@6}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r69.0<1;0>:f      r57.0<1>:f       {F@6}
        mov (8|M0)               r10.0<1>:f    r2.0<1;1,0>:d                    {Compacted,I@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r72.0<1;0>:f      r56.0<1>:f       {F@5}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r68.0<1;0>:f      r55.0<1>:f       {F@5}
        mul (8|M0)               r54.0<1>:f    r123.7<0;1,0>:f   r10.0<1;1,0>:f   {Compacted,F@3}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               r63.0<1>:f    r81.0<1;0>:f      acc0.0<1;0>:f     r54.0<1>:f       {Compacted,F@2}
(~f1.0) goto (8|M0)                          L10528                  L10528                
L10392:
        mul (8|M0)               acc0.0<1>:f   r43.0<1;1,0>:f    r62.0<1;1,0>:f   {Compacted,$0.dst}
        mul (8|M0)               acc1.0<1>:f   r31.0<1;1,0>:f    r60.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r42.0<1;0>:f      r61.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r24.0<1;0>:f      r59.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r41.0<1;0>:f      r58.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r25.0<1;0>:f      r57.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r40.0<1;0>:f      r56.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r26.0<1;0>:f      r55.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               r80.0<1>:f    r80.0<1;0>:f      acc0.0<1;0>:f     r54.0<1>:f       {Compacted}
L10528:
        join (8|M0)                          L12360                                
L10544:
        shr (8|M0)               r2.0<1>:ud    r78.0<1;1,0>:ud   22:w              
        shr (8|M0)               r3.0<1>:ud    r78.0<1;1,0>:ud   14:w              
        and (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     1020:w               {Compacted,I@2}
        shr (8|M0)               r7.0<1>:ud    r78.0<1;1,0>:ud   6:w              
        send.slm (8|M0)          r6       r2      null:0  0x0            0x02100500           {A@2,$7} // wr:1+0, rd:1; load.slm.d32.a32
        and (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     1020:w               {Compacted}
        shl (8|M0)               r9.0<1>:d     r78.0<1;1,0>:d    2:w               {Compacted}
        send.slm (8|M0)          r8       r3      null:0  0x0            0x02100500           {A@2,$8} // wr:1+0, rd:1; load.slm.d32.a32
        and (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     1020:w               {Compacted}
        and (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     1020:w               {Compacted,I@2}
        send.slm (8|M0)          r10      r7      null:0  0x0            0x02100500           {A@2,$9} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r14      r9      null:0  0x0            0x02100500           {A@1,$4} // wr:1+0, rd:1; load.slm.d32.a32
        shr (8|M0)               r11.0<1>:ud   r124.1<0;1,0>:ud  r115.0<1;1,0>:d 
        mov (8|M0)               r12.0<1>:uw   r6.0<2;1,0>:uw                   {$7.dst}
        mov (8|M0)               r13.0<1>:uw   r6.1<2;1,0>:uw                  
        shl (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    4:w               {Compacted,I@3}
        mov (8|M0)               r2.0<1>:uw    r8.0<2;1,0>:uw                   {$8.dst}
        mov (8|M0)               r3.0<1>:uw    r8.1<2;1,0>:uw                  
        sync.nop                             null                             {Compacted,$0.dst}
        mov (8|M0)               r43.0<1>:f    r12.0<1;1,0>:hf                  {I@5}
        mov (8|M0)               r41.0<1>:f    r13.0<1;1,0>:hf                  {I@4}
        shr (8|M0)               acc0.0<1>:ud  r22.0<0;1,0>:ud   r116.0<1;1,0>:d  {A@3}
        and (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    48:w               {Compacted,I@4}
        mov (8|M0)               r16.0<1>:uw   r10.0<2;1,0>:uw                  {$9.dst}
        mov (8|M0)               r9.0<1>:uw    r10.1<2;1,0>:uw                  {$4.src}
        mov (8|M0)               r42.0<1>:f    r2.0<1;1,0>:hf                   {I@6}
        mov (8|M0)               r40.0<1>:f    r3.0<1;1,0>:hf                   {I@5}
        mul (8|M0)               acc2.0<1>:f   r91.0<1;1,0>:f    r43.0<1;1,0>:f   {Compacted,F@4}
        mul (8|M0)               acc3.0<1>:f   r95.0<1;1,0>:f    r41.0<1;1,0>:f   {Compacted,F@4}
        mov (8|M0)               r8.0<1>:uw    r14.0<2;1,0>:uw                  {$4.dst}
        mov (8|M0)               r18.0<1>:uw   r14.1<2;1,0>:uw                 
        bfn.0xF8 (8|M0)          r12.0<1>:ud   acc0.0<1;0>:ud    r4.3<0;0>:ud      r11.0<1>:ud      {I@5} // s0&s1|s2
        sync.nop                             null                             {Compacted,$14.dst}
        mov (8|M0)               r39.0<1>:f    r16.0<1;1,0>:hf                  {I@5}
        mov (8|M0)               r38.0<1>:f    r9.0<1;1,0>:hf                   {I@4}
        mad (8|M0)               acc0.0<1>:f   acc2.0<1;0>:f     r90.0<1;0>:f      r42.0<1>:f       {A@1}
        mad (8|M0)               acc1.0<1>:f   acc3.0<1;0>:f     r94.0<1;0>:f      r40.0<1>:f       {F@6}
        mov (8|M0)               r37.0<1>:f    r8.0<1;1,0>:hf                  
        mov (8|M0)               r36.0<1>:f    r18.0<1;1,0>:hf                 
        add (8|M0)               r2.0<1>:d     r12.0<1;1,0>:d    -32:w               {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r89.0<1;0>:f      r39.0<1>:f       {F@6}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r93.0<1;0>:f      r38.0<1>:f       {F@6}
        mov (8|M0)               r10.0<1>:f    r2.0<1;1,0>:d                    {Compacted,I@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r88.0<1;0>:f      r37.0<1>:f       {F@5}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r92.0<1;0>:f      r36.0<1>:f       {F@5}
        mul (8|M0)               r35.0<1>:f    r123.7<0;1,0>:f   r10.0<1;1,0>:f   {Compacted,F@3}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               r54.0<1>:f    r63.0<1;0>:f      acc0.0<1;0>:f     r35.0<1>:f       {Compacted,F@2}
(~f1.0) goto (8|M0)                          L11344                  L11344                
L11208:
        mul (8|M0)               acc0.0<1>:f   r47.0<1;1,0>:f    r43.0<1;1,0>:f   {Compacted,$10.dst}
        mul (8|M0)               acc1.0<1>:f   r34.0<1;1,0>:f    r41.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r46.0<1;0>:f      r42.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r33.0<1;0>:f      r40.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r45.0<1;0>:f      r39.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r32.0<1;0>:f      r38.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r44.0<1;0>:f      r37.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r52.0<1;0>:f      r36.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               r80.0<1>:f    r80.0<1;0>:f      acc0.0<1;0>:f     r35.0<1>:f       {Compacted}
L11344:
        join (8|M0)                          L12360                                
L11360:
        shr (8|M0)               r2.0<1>:ud    r79.0<1;1,0>:ud   22:w              
        shr (8|M0)               r3.0<1>:ud    r79.0<1;1,0>:ud   14:w              
        and (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     1020:w               {Compacted,I@2}
        shr (8|M0)               r7.0<1>:ud    r79.0<1;1,0>:ud   6:w              
        send.slm (8|M0)          r6       r2      null:0  0x0            0x02100500           {A@2,$6} // wr:1+0, rd:1; load.slm.d32.a32
        and (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     1020:w               {Compacted}
        shl (8|M0)               r9.0<1>:d     r79.0<1;1,0>:d    2:w               {Compacted}
        send.slm (8|M0)          r8       r3      null:0  0x0            0x02100500           {A@2,$7} // wr:1+0, rd:1; load.slm.d32.a32
        and (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     1020:w               {Compacted}
        and (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     1020:w               {Compacted,I@2}
        send.slm (8|M0)          r10      r7      null:0  0x0            0x02100500           {A@2,$8} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r14      r9      null:0  0x0            0x02100500           {A@1,$9} // wr:1+0, rd:1; load.slm.d32.a32
        shr (8|M0)               r11.0<1>:ud   r124.1<0;1,0>:ud  r113.0<1;1,0>:d 
        mov (8|M0)               r12.0<1>:uw   r6.0<2;1,0>:uw                   {$6.dst}
        mov (8|M0)               r13.0<1>:uw   r6.1<2;1,0>:uw                  
        shl (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    4:w               {Compacted,I@3}
        mov (8|M0)               r2.0<1>:uw    r8.0<2;1,0>:uw                   {$7.dst}
        mov (8|M0)               r3.0<1>:uw    r8.1<2;1,0>:uw                  
        mov (8|M0)               r31.0<1>:f    r12.0<1;1,0>:hf                  {I@5}
        mov (8|M0)               r30.0<1>:f    r13.0<1;1,0>:hf                  {I@4}
        shr (8|M0)               acc0.0<1>:ud  r22.0<0;1,0>:ud   r114.0<1;1,0>:d  {A@3}
        and (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    48:w               {Compacted,I@4}
        mov (8|M0)               r16.0<1>:uw   r10.0<2;1,0>:uw                  {$8.dst}
        mov (8|M0)               r9.0<1>:uw    r10.1<2;1,0>:uw                  {$9.src}
        mov (8|M0)               r29.0<1>:f    r2.0<1;1,0>:hf                   {I@6}
        mov (8|M0)               r28.0<1>:f    r3.0<1;1,0>:hf                   {I@5}
        mul (8|M0)               acc2.0<1>:f   r107.0<1;1,0>:f   r31.0<1;1,0>:f   {Compacted,F@4}
        mul (8|M0)               acc3.0<1>:f   r103.0<1;1,0>:f   r30.0<1;1,0>:f   {Compacted,F@4}
        mov (8|M0)               r8.0<1>:uw    r14.0<2;1,0>:uw                  {$9.dst}
        mov (8|M0)               r18.0<1>:uw   r14.1<2;1,0>:uw                 
        bfn.0xF8 (8|M0)          r12.0<1>:ud   acc0.0<1;0>:ud    r4.3<0;0>:ud      r11.0<1>:ud      {I@5} // s0&s1|s2
        mov (8|M0)               r26.0<1>:f    r16.0<1;1,0>:hf                  {I@5}
        mov (8|M0)               r25.0<1>:f    r9.0<1;1,0>:hf                   {I@4}
        mad (8|M0)               acc0.0<1>:f   acc2.0<1;0>:f     r106.0<1;0>:f     r29.0<1>:f       {A@1}
        mad (8|M0)               acc1.0<1>:f   acc3.0<1;0>:f     r102.0<1;0>:f     r28.0<1>:f       {F@6}
        mov (8|M0)               r24.0<1>:f    r8.0<1;1,0>:hf                  
        mov (8|M0)               r23.0<1>:f    r18.0<1;1,0>:hf                 
        add (8|M0)               r2.0<1>:d     r12.0<1;1,0>:d    -32:w               {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r105.0<1;0>:f     r26.0<1>:f       {F@6}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r101.0<1;0>:f     r25.0<1>:f       {F@6}
        mov (8|M0)               r10.0<1>:f    r2.0<1;1,0>:d                    {Compacted,I@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r104.0<1;0>:f     r24.0<1>:f       {F@5}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r100.0<1;0>:f     r23.0<1>:f       {F@5}
        mul (8|M0)               r22.0<1>:f    r123.7<0;1,0>:f   r10.0<1;1,0>:f   {Compacted,F@3}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               r15.0<1>:f    r54.0<1;0>:f      acc0.0<1;0>:f     r22.0<1>:f       {Compacted,F@2}
(~f1.0) goto (8|M0)                          L12144                  L12144                
L12008:
        mul (8|M0)               acc0.0<1>:f   r51.0<1;1,0>:f    r31.0<1;1,0>:f   {Compacted,$11.dst}
        mul (8|M0)               acc1.0<1>:f   r27.0<1;1,0>:f    r30.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r50.0<1;0>:f      r29.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r126.0<1;0>:f     r28.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r49.0<1;0>:f      r26.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r127.0<1;0>:f     r25.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r48.0<1;0>:f      r24.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r21.0<1;0>:f      r23.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               r80.0<1>:f    r80.0<1;0>:f      acc0.0<1;0>:f     r22.0<1>:f       {Compacted}
L12144:
        join (8|M0)                          L12360                                
// The block sums added to the running sums; next block.
L12160:
(W)     addc (1|M0)              r6.0<1>:ud    r4.1<0;1,0>:ud    0x88:ud              {AccWrEn,A@1}
(W)     add (1|M0)               r4.4<1>:d     r4.4<0;1,0>:d     1:w              
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r4.4<0;1,0>:ud    r123.3<0;1,0>:ud {I@2}
(W)     add (1|M0)               r4.6<1>:ud    r2.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@2}
(W)     addc (1|M0)              r2.0<1>:ud    r4.0<0;1,0>:ud    0x88:ud              {AccWrEn}
        add (8|M0)               r112.0<1>:f   r112.0<1;1,0>:f   r20.0<1;1,0>:f   {Compacted}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        add (8|M0)               r111.0<1>:f   r111.0<1;1,0>:f   r53.0<1;1,0>:f   {Compacted}
        add (8|M0)               r110.0<1>:f   r110.0<1;1,0>:f   r15.0<1;1,0>:f   {Compacted}
        add (8|M0)               r109.0<1>:f   r109.0<1;1,0>:f   r80.0<1;1,0>:f   {Compacted}
(W)     add (1|M0)               r4.2<1>:ud    r3.0<0;1,0>:ud    r4.2<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L12360                  L12360                
L12320:
(W)     mov (1|M0)               r4.0<1>:f     r2.0<0;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r4.1<1>:d     r6.0<0;1,0>:d                   
(W)     jmpi                                 L3232                                
L12360:
        join (8|M0)                          L13632                                
// Token a: sub_group_reduce_add of the gate and up sums; lane 0 applies SiLU (g * rcp(1 + exp2(-g log2 e)))
// and multiplies by the up sum; store.ugm.d32x1t act[(t * used + own) * n + row].
L12376:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {F@1}
(W)     mov (8|M0)               r7.0<1>:ud    0x0:ud                             
        mov (8|M0)               r2.0<1>:ud    r112.0<1;1,0>:ud                
        mov (8|M0)               r7.0<1>:ud    r110.0<1;1,0>:ud                
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@2}
(W)     mov (4|M0)               r8.0<1>:ud    r7.4<1;1,0>:ud                   {I@2}
        cmp (8|M0)    (eq)f0.1   null<1>:w     r125.0<1;1,0>:w   0:w              
(W)     add (4|M0)               r6.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@3}
(W)     add (4|M0)               r9.0<1>:f     r7.0<1;1,0>:f     r8.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r5.6<1>:f     r6.0<0;1,0>:f     r6.2<0;1,0>:f    {F@2}
(W)     add (1|M0)               r5.7<1>:f     r6.1<0;1,0>:f     r6.3<0;1,0>:f   
(W)     add (1|M0)               r9.4<1>:f     r9.0<0;1,0>:f     r9.2<0;1,0>:f    {F@3}
(W)     add (1|M0)               r9.5<1>:f     r9.1<0;1,0>:f     r9.3<0;1,0>:f   
(W)     add (1|M0)               r123.3<1>:f   r5.6<0;1,0>:f     r5.7<0;1,0>:f    {F@3}
(W)     add (1|M0)               r123.4<1>:f   r9.4<0;1,0>:f     r9.5<0;1,0>:f    {F@2}
(~f0.1) goto (8|M0)                          L13008                  L13008                
L12632:
(W)     mul (1|M0)               r2.0<1>:f     r123.3<0;1,0>:f   -1.442695e+00:f               {F@2}
(W)     mul (1|M0)               acc0.0<1>:ud  r123.1<0;1,0>:ud  r5.8<0;1,0>:uw  
(W)     mach (1|M0)              r10.0<1>:ud   r123.1<0;1,0>:ud  r5.4<0;1,0>:ud   {AccWrEn}
        sync.nop                             null                             {Compacted,F@1}
(W)     math.exp (1|M0)          r3.0<1>:f     r2.0<0;1,0>:f                    {$4}
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r5.6<1>:f     r3.0<0;1,0>:f     1.0:f               {Compacted,$4.dst}
(W)     addc (1|M0)              r11.0<1>:ud   r9.0<0;1,0>:ud    r123.0<0;1,0>:ud {AccWrEn,I@1}
        sync.nop                             null                             {Compacted,F@1}
(W)     math.inv (1|M0)          r6.0<1>:f     r5.6<0;1,0>:f                    {$6}
(W)     mov (1|M0)               r12.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted,$12.src}
(W)     mul (1|M0)               acc0.0<1>:ud  r11.0<0;1,0>:ud   r5.6<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r14.0<1>:ud   r11.0<0;1,0>:ud   r5.3<0;1,0>:ud   {AccWrEn,$13.src}
(W)     add (1|M0)               r8.1<1>:ud    r12.0<0;1,0>:ud   r10.0<0;1,0>:ud  {Compacted,I@3}
(W)     mov (1|M0)               r13.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r5.3<0;1,0>:ud    r8.2<0;1,0>:uw   {I@2}
(W)     mul (1|M0)               r7.0<1>:f     r123.3<0;1,0>:f   r6.0<0;1,0>:f    {Compacted,$6.dst}
(W)     mach (1|M0)              r2.0<1>:d     r5.3<0;1,0>:ud    r8.1<0;1,0>:d   
(W)     addc (1|M0)              r6.0<1>:ud    r13.0<0;1,0>:ud   r123.6<0;1,0>:ud {AccWrEn,A@1}
(W)     mul (1|M0)               r8.0<1>:f     r7.0<0;1,0>:f     r123.4<0;1,0>:f  {Compacted}
(W)     add (1|M0)               r3.0<1>:d     r14.0<0;1,0>:d    r2.0<0;1,0>:d    {Compacted,I@2}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,F@1}
(W)     shl (1|M0)               r5.7<1>:d     r6.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     add (1|M0)               r5.6<1>:ud    r7.0<0;1,0>:ud    r3.0<0;1,0>:ud   {Compacted,I@2}
(W)     shr (1|M0)               r15.0<1>:ud   r6.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r11.0<1>:ud   r5.7<0;1,0>:ud    r5.0<0;1,0>:ud   {AccWrEn,I@3}
(W)     shl (1|M0)               r9.0<1>:d     r5.6<0;1,0>:d     2:w               {Compacted,I@3}
(W)     mov (1|M0)               r12.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     or (1|M0)                r10.0<1>:d    r9.0<0;1,0>:d     r15.0<0;1,0>:d   {Compacted,I@2}
(W)     mov (1|M0)               r16.0<2>:f    r11.0<0;1,0>:f                   {Compacted}
(W)     add3 (1|M0)              r16.1<2>:ud   r12.0<0;0>:ud     r10.0<0;0>:ud     r5.1<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r16     r8:1    0x0            0x02008584           {A@1,$7} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L13008:
        join (8|M0)                          L13632                                
// Token b (with both): the same, stored to act[(used + partner) * n + row].
L13024:
(~f1.0) goto (8|M0)                          L13632                  L13632                
L13040:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                             
(W)     mov (8|M0)               r7.0<1>:ud    0x0:ud                             
        mov (8|M0)               r2.0<1>:ud    r111.0<1;1,0>:ud                
        mov (8|M0)               r7.0<1>:ud    r109.0<1;1,0>:ud                
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@2}
        sync.nop                             null                             {Compacted,$7.src}
(W)     mov (4|M0)               r8.0<1>:ud    r7.4<1;1,0>:ud                   {I@2}
(W)     add (4|M0)               r6.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@2}
(W)     add (4|M0)               r9.0<1>:f     r7.0<1;1,0>:f     r8.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r5.6<1>:f     r6.0<0;1,0>:f     r6.2<0;1,0>:f    {F@2}
(W)     add (1|M0)               r5.7<1>:f     r6.1<0;1,0>:f     r6.3<0;1,0>:f   
(W)     add (1|M0)               r9.4<1>:f     r9.0<0;1,0>:f     r9.2<0;1,0>:f    {F@3}
(W)     add (1|M0)               r9.5<1>:f     r9.1<0;1,0>:f     r9.3<0;1,0>:f   
(W)     add (1|M0)               r123.0<1>:f   r5.6<0;1,0>:f     r5.7<0;1,0>:f    {F@3}
(W)     add (1|M0)               r123.1<1>:f   r9.4<0;1,0>:f     r9.5<0;1,0>:f    {F@2}
(~f0.1) goto (8|M0)                          L13632                  L13632                
L13288:
(W)     mul (1|M0)               r2.0<1>:f     r123.0<0;1,0>:f   -1.442695e+00:f               {F@2}
(W)     addc (1|M0)              r9.0<1>:ud    r5.4<0;1,0>:ud    r123.2<0;1,0>:ud {AccWrEn}
        sync.nop                             null                             {Compacted,F@1}
(W)     math.exp (1|M0)          r3.0<1>:f     r2.0<0;1,0>:f                    {$8}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r9.0<0;1,0>:ud    r5.6<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r12.0<1>:ud   r9.0<0;1,0>:ud    r5.3<0;1,0>:ud   {AccWrEn,$12.src}
(W)     add (1|M0)               r5.6<1>:f     r3.0<0;1,0>:f     1.0:f               {Compacted,$8.dst}
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r5.3<0;1,0>:ud    r10.0<0;1,0>:uw  {I@4}
        sync.nop                             null                             {Compacted,F@1}
(W)     math.inv (1|M0)          r6.0<1>:f     r5.6<0;1,0>:f                    {$9}
(W)     mach (1|M0)              r13.0<1>:d    r5.3<0;1,0>:ud    r10.0<0;1,0>:d  
(W)     addc (1|M0)              r3.0<1>:ud    r11.0<0;1,0>:ud   r123.6<0;1,0>:ud {AccWrEn,I@3}
(W)     add (1|M0)               r2.0<1>:d     r12.0<0;1,0>:d    r13.0<0;1,0>:d   {Compacted,I@2}
(W)     mov (1|M0)               r14.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted,$13.src}
(W)     mul (1|M0)               r7.0<1>:f     r123.0<0;1,0>:f   r6.0<0;1,0>:f    {Compacted,$9.dst}
(W)     shl (1|M0)               r3.2<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     add (1|M0)               r3.1<1>:ud    r14.0<0;1,0>:ud   r2.0<0;1,0>:ud   {Compacted,I@2}
(W)     shr (1|M0)               r5.6<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     mul (1|M0)               r8.0<1>:f     r7.0<0;1,0>:f     r123.1<0;1,0>:f  {Compacted,F@1}
(W)     shl (1|M0)               r5.7<1>:d     r3.1<0;1,0>:d     2:w               {I@2}
(W)     addc (1|M0)              r7.0<1>:ud    r3.2<0;1,0>:ud    r5.0<0;1,0>:ud   {AccWrEn,F@1}
(W)     or (1|M0)                r6.0<1>:d     r5.7<0;1,0>:d     r5.6<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r16.0<2>:f    r7.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r16.1<2>:ud   r9.0<0;0>:ud      r6.0<0;0>:ud      r5.1<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r16     r8:1    0x0            0x02008584           {A@1,$4} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L13632:
        join (8|M0)                          L13648                                
// End of thread.
L13648:
(W)     mov (8|M0)               r127.0<1>:f   r108.0<1;1,0>:f                  {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L13672:
(W)     mov (16|M0)              null<1>:ud    0xF517F22C:ud                             
(W)     mov (16|M0)              null<1>:ud    0x94E797F3:ud                             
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
