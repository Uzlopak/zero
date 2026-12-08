// moe_q4k_m(x0, weights, routes, y, k, n, stride, used, m): moe_q4k over m <= 4 tokens (the verify trunk), the
// Q4_K expert down projections y[t][slot][r] = down_e[r] . x[t][slot], e = routes[t][slot]. Grid (n / 128,
// m * used); group y is token y / used's slot y % used. An expert several tokens route to is computed once, by
// the group of the first of them, for all of them: each 32-weight sub-block is decoded once and then taken into
// each token's sum in moe_q4k's order, so every result is bit-identical to moe_q4k on that token alone; the
// later tokens' groups for that expert leave. SIMD8, sixteen subgroups of eight rows, lane = row; interleaved
// Q4_K layout (1152 bytes per group of eight rows and 256-value block; see ../moe_q4k_m.cl).
// Source of truth (bootstrapped from ../moe_q4k_m.cl); stateless 64-bit addressing.
// Registers: arguments x0 r1.0-1, weights r1.2-3, routes r1.4-5, y r1.6-7, k r2.0, n r2.1, stride r2.2,
// used r2.3, m r2.4; first r35.4; count r7.x (scan), earlier r7.4; sums of in[0..3] r50 / r53 / r52 / r51.
L0:
// Prologue (compiler boilerplate): the arguments by an oword block read.
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
// send: oword block read of the cross-thread payload into r2 (the arguments past r1, which arrives with the thread).
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
// Slot y: t = y / used, own = y % used (by float reciprocal with the integer correction).
(W)     mov (8|M0)               r49.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r2.3<0;1,0>:d     0:w               {A@1}
(W)     shl (1|M0)               r2.5<1>:d     r49.1<0;1,0>:d    7:w               {I@3}
(W)     shl (1|M0)               r2.6<1>:d     r49.8<0;1,0>:ub   3:w              
(W)     mov (1|M0)               r13.2<1>:d    r49.6<0;1,0>:d                  
(W)     mov (8|M0)               r35.0<1>:w    0x76543210:v                              
(W)     add (1|M0)               r35.4<1>:d    r2.5<0;1,0>:d     r2.6<0;1,0>:d    {I@3}
(~f0.0) goto (8|M0)                          L256                  L256                
L224:
(W)     mov (2|M0)               r13.0<1>:d    -1:w                              
        goto (8|M0)                          L256                  L680                
L256:
        join (8|M0)                          L680                                
L272:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r4.0<1>:f     r2.3<0;1,0>:ud                   {Compacted,A@1}
(W)     mov (1|M0)               r3.3<1>:f     0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r4.1<1>:f     r4.0<0;1,0>:f                    {@2,$1}
(W)     mov (1|M0)               r3.2<1>:f     r13.2<0;1,0>:ud                  {I@7}
        sync.nop                             null                             {Compacted,$1.dst}
(W)     mad (1|M0)               r5.0<1>:f     r4.1<0;0>:f       r3.3<0;0>:f       r4.1<0>:f        {F@2}
(W)     mov (1|M0)               r2.5<1>:ud    r4.0<0;1,0>:f                   
(W)     mov (1|M0)               r5.2<1>:ud    r3.2<0;1,0>:f                    {F@2}
(W)     mul (1|M0)               r5.1<1>:f     r3.2<0;1,0>:f     r5.0<0;1,0>:f    {F@1}
(W)     add (1|M0)               r3.0<1>:d     r2.3<0;1,0>:d     -r2.5<0;1,0>:d   {I@2}
(W)     add (1|M0)               r3.1<1>:d     r13.2<0;1,0>:d    -r5.2<0;1,0>:d   {I@2}
(W)     mov (1|M0)               r6.0<1>:ud    r5.1<0;1,0>:f                    {F@1}
(W)     mov (1|M0)               r8.0<1>:f     r3.0<0;1,0>:ud                   {Compacted,I@3}
(W)     mov (1|M0)               r8.1<1>:f     r3.1<0;1,0>:ud                   {Compacted,I@2}
(W)     mov (1|M0)               r6.1<1>:f     r6.0<0;1,0>:ud                   {Compacted,I@1}
(W)     mad (1|M0)               r2.5<1>:f     r3.2<0;0>:f       r6.1<0;0>:f       -r4.0<0>:f       {F@1}
(W)     mad (1|M0)               r2.6<1>:f     r8.1<0;0>:f       r6.1<0;0>:f       -r8.0<0>:f      
(W)     add (1|M0)               r7.0<1>:f     r2.5<0;1,0>:f     r2.6<0;1,0>:f    {F@1}
(W)     mul (1|M0)               r9.0<1>:f     r5.0<0;1,0>:f     r7.0<0;1,0>:f    {Compacted,F@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r10.0<1>:ud   r9.0<0;1,0>:f                    {A@1}
(W)     add (1|M0)               r10.1<1>:d    r10.0<0;1,0>:d    r6.0<0;1,0>:d    {Compacted,I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r10.1<0;1,0>:d    r2.6<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r11.0<1>:d    r10.1<0;1,0>:d    r2.3<0;1,0>:d   
(W)     add (1|M0)               r11.1<1>:d    r13.2<0;1,0>:d    -r11.0<0;1,0>:d  {I@1}
(W)     cmp (1|M0)    (ge)f0.1   r12.0<1>:ud   r11.1<0;1,0>:ud   r2.3<0;1,0>:ud   {I@1}
(W)     and (1|M0)               r4.0<1>:d     r2.3<0;1,0>:d     r12.0<0;1,0>:d   {Compacted,I@1}
(W)     add3 (1|M0)              r13.1<1>:d    r10.0<0;0>:d      r6.0<0;0>:d       -r12.0<0>:d     
(W)     add3 (1|M0)              r13.0<1>:d    r13.2<0;0>:d      -r11.0<0;0>:d     -r4.0<0>:d       {I@2}
L680:
        join (8|M0)                          L696                                
// expert = routes[t * 2 * used + own]; in[0] = slot, count = 1.
L696:
(W)     shl (1|M0)               r2.5<1>:d     r13.1<0;1,0>:d    1:w               {I@3}
(W)     mov (1|M0)               r9.3<1>:d     r1.4<0;1,0>:d                   
(W)     mul (1|M0)               acc0.0<1>:d   r2.5<0;1,0>:d     r2.6<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r3.0<1>:d     r2.5<0;1,0>:d     r2.3<0;1,0>:d   
(W)     mov (1|M0)               r9.2<1>:d     r1.5<0;1,0>:d                   
(W)     add (1|M0)               r4.0<1>:d     r3.0<0;1,0>:d     r13.0<0;1,0>:d   {Compacted,I@2}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r2.4<0;1,0>:d     0:w              
(W)     shl (1|M0)               r4.1<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.0<1>:ud    r4.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r6.0<1>:ud    r4.1<0;1,0>:ud    r9.3<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (2|M0)               r36.1<1>:d    0:w                              
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r8.0<2>:f     r6.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r8.1<2>:ud    r7.0<0;0>:ud      r5.0<0;0>:ud      r9.2<0>:ud       {I@1}
(W)     mov (1|M0)               r36.3<1>:d    0:w                              
// send: load.ugm.d32x1t: the expert id.
(W)     send.ugm (1|M0)          r9       r8      null:0  0x0            0x02108580           {A@1,$2} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mov (1|M0)               r36.0<1>:d    r13.2<0;1,0>:d                  
// m == 0: no scan.
(~f1.1) goto (8|M0)                          L1000                  L1000                
L952:
(W)     mov (1|M0)               r7.2<1>:d     -1:w                              
(W)     mov (1|M0)               r35.5<1>:d    1:w                              
        goto (8|M0)                          L1000                  L1896                
// Scan: for u < m, i < used, the other tokens' routes: an earlier token routing to the expert sets earlier;
// a later one appends in[count] = u * used + i, count++.
L1000:
        join (8|M0)                          L1896                                
L1016:
(W)     mov (1|M0)               r9.1<1>:d     0:w                               {$2.dst}
(W)     mov (1|M0)               r35.5<1>:d    1:w                              
(W)     mov (1|M0)               r7.4<2>:b     0:w                              
L1064:
(W)     shl (1|M0)               r2.5<1>:d     r9.1<0;1,0>:d     1:w               {I@3}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r9.1<0;1,0>:d     r13.1<0;1,0>:d  
(W)     mul (1|M0)               acc0.0<1>:d   r2.5<0;1,0>:d     r2.6<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r10.0<1>:d    r2.5<0;1,0>:d     r2.3<0;1,0>:d   
(W)     mul (1|M0)               acc0.0<1>:d   r9.1<0;1,0>:d     r2.6<0;1,0>:uw  
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r9.1<0;1,0>:ud    r13.1<0;1,0>:ud 
(W)     mov (1|M0)               r35.6<1>:d    0:w                              
(W)     mach (1|M0)              r7.0<1>:d     r9.1<0;1,0>:d     r2.3<0;1,0>:d   
L1192:
(~f0.0) goto (8|M0)                          L1256                  L1256                
L1208:
(W)     mov (4|M0)               r36.4<1>:d    r36.0<1;1,0>:d                  
(W)     mov (1|M0)               r35.7<1>:d    r35.5<0;1,0>:d                  
        goto (8|M0)                          L1256                  L1632                
L1256:
        join (8|M0)                          L1632                                
L1272:
(W)     add (1|M0)               r2.5<1>:d     r10.0<0;1,0>:d    r35.6<0;1,0>:d   {I@7}
(W)     mov (1|M0)               r5.0<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
(W)     shl (1|M0)               r2.6<1>:d     r2.5<0;1,0>:d     2:w               {I@2}
(W)     shr (1|M0)               r4.0<1>:ud    r2.5<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r3.0<1>:ud    r2.6<0;1,0>:ud    r9.3<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r8.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r8.1<2>:ud    r6.0<0;0>:ud      r4.0<0;0>:ud      r9.2<0>:ud       {I@1}
// send: load.ugm.d32x1t: routes[u * 2 * used + i].
(W)     send.ugm (1|M0)          r3       r8      null:0  0x0            0x02108580           {A@1,$3} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     cmp (8|M0)    (ne)f0.1   null<1>:d     r3.0<0;1,0>:d     r9.0<0;1,0>:d    {$3.dst}
(W)     or (1|M0)                f0.1<1>:uw    f0.1<0;1,0>:uw    r5.0<0;1,0>:uw  
(f0.1)  goto (8|M0)                          L1552                  L1552                
L1440:
(W)     add (1|M0)               r2.5<1>:d     r7.0<0;1,0>:d     r35.6<0;1,0>:d  
(W)     mul (1|M0)               r2.12<1>:uw   r35.10<0;1,0>:uw  0x4:uw             
(W)     add (1|M0)               r35.7<1>:d    r35.5<0;1,0>:d    1:w              
(W)     add (1|M0)               a0.0<1>:uw    r2.12<0;1,0>:uw   0x480:uw              {A@1}
(W)     mov (1|M0)               r[a0.0]<1>:d  r2.5<0;1,0>:d                   
(W)     mov (4|M0)               r36.4<1>:d    r36.0<1;1,0>:d                   {I@1}
        goto (8|M0)                          L1552                  L1632                
L1552:
        join (8|M0)                          L1632                                
L1568:
(W)     cmp (1|M0)    (ne)f1.0   null<1>:d     r3.0<0;1,0>:d     r9.0<0;1,0>:d   
(W)     mov (4|M0)               r36.4<1>:d    r36.0<1;1,0>:d                  
(W)     mov (1|M0)               r35.7<1>:d    r35.5<0;1,0>:d                  
(W&~f1.0) mov (1|M0)             r7.4<2>:b     1:w                              
L1632:
        join (8|M0)                          L1776                                
L1648:
(W)     add (1|M0)               r35.6<1>:d    r35.6<0;1,0>:d    1:w              
(W)     mov (4|M0)               r36.0<1>:d    r36.4<1;1,0>:d                   {I@5}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r35.6<0;1,0>:ud   r2.3<0;1,0>:ud   {I@2}
(W)     mov (1|M0)               r35.5<1>:d    r35.7<0;1,0>:d                  
(~f1.0) goto (8|M0)                          L1776                  L1776                
L1728:
(W)     mov (4|M0)               r36.0<1>:d    r36.4<1;1,0>:d                  
(W)     mov (1|M0)               r35.5<1>:d    r35.7<0;1,0>:d                  
(W)     jmpi                                 L1192                                
L1776:
        join (8|M0)                          L1832                                
L1792:
(W)     add (1|M0)               r9.1<1>:d     r9.1<0;1,0>:d     1:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r9.1<0;1,0>:ud    r2.4<0;1,0>:ud   {I@1}
(f0.1)  goto.b (8|M0)                        L1832                  L1064                
// Leave unless first < n and no earlier token routes to the expert.
L1832:
        join (8|M0)                          L1896                                
L1848:
(W)     cmp (8|M0)    (eq)f0.0   null<1>:w     r7.4<0;1,0>:b     0:w              
(W)     mov (1|M0)               r2.10<1>:hf   -qnan(0x1FF):hf                             
(W&f0.0) sel (1|M0)              r7.2<1>:d     r2.10<0;1,0>:w    0:w               {F@1}
L1896:
        join (8|M0)                          L1912                                
L1912:
(W)     cmp (8|M0)    (ne)f1.1   null<1>:d     r7.2<0;1,0>:d     0:w               {I@2}
(W&f1.1) cmp (8|M0)   (lt)f1.1   null<1>:ud    r35.4<0;1,0>:ud   r2.1<0;1,0>:ud  
(~f1.1) goto (8|M0)                          L14304                  L14304                
// The group's weights: block = weights + (expert * n + first) / 8 * (k / 256) * 1152; the count > 1 / 2 / 3
// flags; the sums = 0.
L1960:
(W)     mul (1|M0)               acc0.0<1>:ud  r9.0<0;1,0>:ud    r2.2<0;1,0>:uw   {$2.dst}
(W)     mach (1|M0)              r4.0<1>:ud    r9.0<0;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
(W)     shr (1|M0)               r35.6<1>:ud   r2.0<0;1,0>:ud    8:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r35.6<0;1,0>:d    0:w               {I@2}
(W)     addc (1|M0)              r5.0<1>:ud    r3.0<0;1,0>:ud    r35.4<0;1,0>:ud  {AccWrEn,I@2}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shr (1|M0)               r7.0<1>:ud    r5.0<0;1,0>:ud    3:w               {I@2}
(W)     add (1|M0)               r2.5<1>:ud    r6.0<0;1,0>:ud    r4.0<0;1,0>:ud   {Compacted,I@2}
(W)     shl (1|M0)               r5.1<1>:d     r2.5<0;1,0>:d     29:w               {I@1}
(W)     shr (1|M0)               r2.6<1>:ud    r2.5<0;1,0>:ud    3:w              
(W)     or (1|M0)                r8.0<1>:d     r7.0<0;1,0>:d     r5.1<0;1,0>:d    {Compacted,I@2}
(W)     mul (1|M0)               acc0.0<1>:ud  r8.0<0;1,0>:ud    r35.12<0;1,0>:uw {I@1}
(W)     mach (1|M0)              r10.0<1>:ud   r8.0<0;1,0>:ud    r35.6<0;1,0>:ud  {AccWrEn}
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r35.6<0;1,0>:ud   r2.12<0;1,0>:uw 
(W)     mach (1|M0)              r11.0<1>:d    r35.6<0;1,0>:ud   r2.6<0;1,0>:d   
(W)     mul (1|M0)               acc0.0<1>:ud  r9.0<0;1,0>:ud    0x480:uw              {I@3}
(W)     mach (1|M0)              r4.0<1>:ud    r9.0<0;1,0>:ud    0x480:ud              {AccWrEn}
(W)     add (1|M0)               r12.0<1>:d    r10.0<0;1,0>:d    r11.0<0;1,0>:d   {Compacted,I@3}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               r6.0<1>:d     r12.0<0;1,0>:d    0x480:uw              {I@2}
(W)     addc (1|M0)              r38.0<1>:ud   r3.0<0;1,0>:ud    r1.2<0;1,0>:ud   {AccWrEn,I@2}
(W)     add (1|M0)               r14.0<1>:d    r4.0<0;1,0>:d     r6.0<0;1,0>:d    {Compacted,I@2}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r36.5<1>:ud   r5.0<0;0>:ud      r14.0<0;0>:ud     r1.3<0>:ud       {I@1}
(~f0.0) goto (8|M0)                          L2384                  L2384                
L2320:
        mov (8|M0)               r53.0<1>:ud   0x0:ud                             
        mov (8|M0)               r52.0<1>:ud   0x0:ud                             
        mov (8|M0)               r51.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r50.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L2384                  L13376                
L2384:
        join (8|M0)                          L13376                                
L2400:
(W)     mov (1|M0)               r2.5<1>:d     r36.0<0;1,0>:d                  
(W)     mov (1|M0)               r6.0<1>:d     r36.1<0;1,0>:d                  
(W)     mul (1|M0)               acc0.0<1>:ud  r2.5<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.5<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r10.0<1>:d    r36.2<0;1,0>:d                  
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r6.0<0;1,0>:ud    r2.4<0;1,0>:uw   {I@5}
(W)     mach (1|M0)              r8.0<1>:ud    r6.0<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     shl (1|M0)               r5.1<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@5}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r10.0<0;1,0>:ud   r2.4<0;1,0>:uw   {I@6}
(W)     mov (1|M0)               r6.0<1>:d     r36.3<0;1,0>:d                  
(W)     mach (1|M0)              r4.0<1>:ud    r10.0<0;1,0>:ud   r2.2<0;1,0>:ud   {AccWrEn}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r35.5<0;1,0>:d    0:w              
(W)     shl (1|M0)               r37.3<1>:d    r3.0<0;1,0>:d     2:w               {Compacted,I@7}
(W)     shr (1|M0)               r5.0<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r6.0<0;1,0>:ud    r2.4<0;1,0>:uw   {I@6}
(W)     shl (1|M0)               r2.5<1>:d     r8.0<0;1,0>:d     2:w               {Compacted}
(W)     mach (1|M0)              r8.0<1>:ud    r6.0<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     shl (1|M0)               r37.1<1>:d    r7.0<0;1,0>:d     2:w               {Compacted}
(W)     shr (1|M0)               r9.0<1>:ud    r7.0<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r35.15<1>:uw  f0.0<0;1,0>:uw                  
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r35.5<0;1,0>:ud   0x1:uw             
(W)     or (1|M0)                r37.2<1>:d    r5.1<0;1,0>:d     r5.0<0;1,0>:d    {I@7}
(W)     shl (1|M0)               r2.6<1>:d     r8.0<0;1,0>:d     2:w               {Compacted,I@7}
(W)     or (1|M0)                r37.0<1>:d    r2.5<0;1,0>:d     r9.0<0;1,0>:d    {Compacted,I@6}
(W)     shr (1|M0)               r5.0<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     shl (1|M0)               r5.1<1>:d     r4.0<0;1,0>:d     2:w               {Compacted}
(W)     shr (1|M0)               r2.5<1>:ud    r7.0<0;1,0>:ud    30:w               {I@7}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r35.5<0;1,0>:ud   0x2:uw             
(W)     mov (1|M0)               r36.4<1>:d    r1.0<0;1,0>:d                   
(W)     mov (1|M0)               r37.4<1>:d    r1.1<0;1,0>:d                   
        mov (8|M0)               r51.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r52.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r53.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r50.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r38.3<1>:d    0:w                              
(W)     mov (1|M0)               r38.2<1>:d    r38.0<0;1,0>:d                  
(W)     shl (1|M0)               r36.7<1>:d    r3.0<0;1,0>:d     2:w               {Compacted}
(W)     shl (1|M0)               r38.5<1>:d    r7.0<0;1,0>:d     2:w               {Compacted}
(W)     mov (1|M0)               r35.14<1>:uw  f0.0<0;1,0>:uw                   {Compacted}
(W)     or (1|M0)                r36.6<1>:d    r5.1<0;1,0>:d     r5.0<0;1,0>:d    {I@7}
(W)     or (1|M0)                r38.4<1>:d    r2.6<0;1,0>:d     r2.5<0;1,0>:d    {I@7}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r35.5<0;1,0>:ud   0x3:uw             
// Block loop (b < k / 256): the per-block fields, the same for every lane.
L2992:
(W)     addc (1|M0)              r3.0<1>:ud    r38.2<0;1,0>:ud   0x10:ud              {AccWrEn,I@7}
(W)     mov (1|M0)               r2.6<2>:d     r38.2<0;1,0>:d                  
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r2.7<2>:d     r36.5<0;1,0>:d                  
(W)     mov (1|M0)               r3.2<2>:d     r3.0<0;1,0>:d                    {I@4}
(W)     add (1|M0)               r3.3<2>:ud    r4.0<0;1,0>:ud    r36.5<0;1,0>:ud  {I@3}
        sync.nop                             null                             {Compacted,$6.src}
(W)     mov (2|M0)               r5.0<1>:ud    r2.6<1;1,0>:ud                   {I@3}
(W)     mov (2|M0)               r6.0<1>:ud    r3.2<1;1,0>:ud                   {I@2}
// send: load.ugm.d32x4t: d[8] (f16) at block.
(W)     send.ugm (1|M0)          r7       r5      null:0  0x0            0x0210B580           {A@2,$8} // wr:1+0, rd:1; load.ugm.d32x4t.a64
        sync.nop                             null                             {Compacted,$7.src}
// send: load.ugm.d32x4t: dmin[8] (f16) at block + 16.
(W)     send.ugm (1|M0)          r8       r6      null:0  0x0            0x0210B580           {A@1,$9} // wr:1+0, rd:1; load.ugm.d32x4t.a64
(W)     addc (1|M0)              r9.0<1>:ud    r38.2<0;1,0>:ud   0x20:ud              {AccWrEn}
(W)     shl (1|M0)               r7.4<1>:d     r38.3<0;1,0>:d    8:w               {$8.dst}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r11.0<1>:ud   r38.2<0;1,0>:ud   0x40:ud              {AccWrEn}
(W)     shl (1|M0)               r2.5<1>:d     r7.4<0;1,0>:d     2:w               {I@3}
(W)     mov (1|M0)               r12.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r13.0<1>:ud   r38.2<0;1,0>:ud   0x60:ud              {AccWrEn}
(W)     mov (1|M0)               r2.6<2>:d     r9.0<0;1,0>:d                   
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r39.0<1>:ud   r38.2<0;1,0>:ud   0x80:ud              {AccWrEn}
(W)     add (1|M0)               r2.7<2>:ud    r10.0<0;1,0>:ud   r36.5<0;1,0>:ud  {I@7}
(W)     mov (1|M0)               r3.0<2>:f     r11.0<0;1,0>:f                   {Compacted,I@7}
(W)     add (1|M0)               r3.1<2>:ud    r12.0<0;1,0>:ud   r36.5<0;1,0>:ud  {I@6}
(W)     mov (1|M0)               r3.2<2>:d     r13.0<0;1,0>:d                   {I@6}
(W)     add (1|M0)               r3.3<2>:ud    r4.0<0;1,0>:ud    r36.5<0;1,0>:ud  {I@5}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r38.0<1>:ud   r2.5<0;1,0>:ud    r36.4<0;1,0>:ud  {AccWrEn}
(W)     shr (1|M0)               r5.1<1>:ud    r7.4<0;1,0>:ud    30:w              
        sync.nop                             null                             {Compacted,$9.src}
(W)     mov (2|M0)               r6.0<1>:ud    r2.6<1;1,0>:ud                   {I@7}
        sync.nop                             null                             {Compacted,$4.src}
(W)     mov (2|M0)               r14.0<1>:f    r3.0<1;1,0>:f                    {Compacted,A@1}
        sync.nop                             null                             {Compacted,$5.src}
(W)     mov (2|M0)               r15.0<1>:ud   r3.2<1;1,0>:ud                   {I@5}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
// send: load.ugm.d32x8t: scale word 0 of each row at block + 32.
(W)     send.ugm (1|M0)          r56      r6      null:0  0x0            0x0210C580           {A@3,$10} // wr:1+0, rd:1; load.ugm.d32x8t.a64
        sync.nop                             null                             {Compacted,F@1}
// send: load.ugm.d32x8t: scale word 1 of each row at block + 64.
(W)     send.ugm (1|M0)          r55      r14     null:0  0x0            0x0210C580           {$4} // wr:1+0, rd:1; load.ugm.d32x8t.a64
// send: load.ugm.d32x8t: scale word 2 of each row at block + 96.
(W)     send.ugm (1|M0)          r54      r15     null:0  0x0            0x0210C580           {A@2,$5} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     mov (1|M0)               r37.6<1>:d    15:w                              
(W)     mov (1|M0)               r37.5<1>:d    0:w                              
(W)     add (1|M0)               r38.1<1>:ud   r5.0<0;1,0>:ud    r36.5<0;1,0>:ud 
(W)     add3 (1|M0)              r37.7<1>:ud   r10.0<0;0>:ud     r5.1<0;0>:ud      r37.4<0>:ud      {I@4}
        mov (8|M0)               r58.0<1>:f    r7.0<1;1,0>:hf                  
        mov (8|M0)               r57.0<1>:f    r8.0<1;1,0>:hf                   {$9.dst}
// Pair loop (pair < 4): sub-blocks j = 2 pair (low nibbles) and 2 pair + 1 (high nibbles).
L3632:
(W)     shl (1|M0)               r2.5<1>:d     r37.5<0;1,0>:d    8:w               {I@3}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r37.5<0;1,0>:ud   0x2:uw             
(W)     addc (1|M0)              r3.0<1>:ud    r39.0<0;1,0>:ud   r2.5<0;1,0>:ud   {AccWrEn,I@2}
(W)     shl (1|M0)               r38.7<1>:d    r37.5<0;1,0>:d    1:w              
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r3.2<2>:d     r3.0<0;1,0>:d                    {I@3}
(W)     add (1|M0)               r3.3<2>:ud    r4.0<0;1,0>:ud    r38.1<0;1,0>:ud  {I@2}
(W)     shl (1|M0)               r38.6<1>:d    r37.5<0;1,0>:d    4:w              
        sync.nop                             null                             {Compacted,$6.src}
(W)     mov (2|M0)               r5.0<1>:ud    r3.2<1;1,0>:ud                   {I@2}
        sync.nop                             null                             {Compacted,$10.src}
(W)     addc (1|M0)              r6.0<1>:ud    r5.0<0;1,0>:ud    0x80:ud              {AccWrEn,I@1}
// send: load.ugm.d32x32t: nibble words 0-3 of the lane's row at block + 128 + 256 pair.
(W)     send.ugm (1|M0)          r41      r5      null:0  0x0            0x0240E580           {$6} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     add (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud  r5.1<0;1,0>:ud   {F@2}
        sync.nop                             null                             {Compacted,$7.src}
(W)     mov (1|M0)               r8.0<1>:f     r6.0<0;1,0>:f                    {Compacted,I@2}
(W)     mov (1|M0)               r8.1<1>:ud    r7.0<0;1,0>:ud                   {A@1}
// send: load.ugm.d32x32t: nibble words 4-7.
(W)     send.ugm (1|M0)          r45      r8      null:0  0x0            0x0240E580           {A@1,$7} // wr:1+0, rd:4; load.ugm.d32x32t.a64
// Sub-block j = 2 pair: its 6-bit scale and minimum (j < 4: byte j of words 0 and 1; else from word 2 and the
// top bits of words 0 and 1); step = d * scale, floor = dmin * minimum.
(f1.0)  goto (8|M0)                          L4080                  L4080                
L3896:
(W)     add (1|M0)               r2.5<1>:d     r38.6<0;1,0>:d    -32:w              
        sync.nop                             null                             {Compacted,$10.dst}
        shr (8|M0)               acc0.0<1>:ud  r56.0<1;1,0>:ud   r2.5<0;1,0>:d    {I@1}
        shr (8|M0)               acc2.0<1>:ud  r55.0<1;1,0>:ud   r2.5<0;1,0>:d    {$4.dst}
        shr (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud  2:w              
        shr (8|M0)               acc0.0<1>:ud  r54.0<1;1,0>:ud   r2.5<0;1,0>:d    {$5.dst}
        shr (8|M0)               r5.0<1>:ud    acc2.0<1;1,0>:ud  2:w               {$6.src}
        and (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     48:w               {Compacted,I@3}
        and (8|M0)               r5.0<1>:d     r5.0<1;1,0>:d     48:w               {Compacted,I@2}
        bfn.0xF8 (8|M0)          r96.0<1>:ud   acc0.0<1;0>:ud    r37.6<0;0>:ud     r4.0<1>:ud       {I@2} // s0&s1|s2
        shr (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud  4:w              
        bfn.0xF8 (8|M0)          r95.0<1>:ud   acc0.0<1;0>:ud    r37.6<0;0>:ud     r5.0<1>:ud       {I@3} // s0&s1|s2
        goto (8|M0)                          L4080                  L4144                
L4080:
        join (8|M0)                          L4144                                
L4096:
        shr (8|M0)               r3.0<1>:ud    r56.0<1;1,0>:ud   r38.6<0;1,0>:d   {$10.dst}
        shr (8|M0)               r4.0<1>:ud    r55.0<1;1,0>:ud   r38.6<0;1,0>:d   {$4.dst}
        and (8|M0)               r96.0<1>:d    r3.0<1;1,0>:d     63:w               {Compacted,I@2}
        and (8|M0)               r95.0<1>:d    r4.0<1;1,0>:d     63:w               {Compacted,I@2}
L4144:
        join (8|M0)                          L13248                                
L4160:
(W)     mov (1|M0)               f1.1<1>:uw    r35.15<0;1,0>:uw                
(f1.1)  goto (8|M0)                          L8472                  L8472                
// Token c = 0: the 32 weights decoded once (nibbles * step - floor) and dotted with in[0]'s x (x0 + in[0] *
// stride + 256 b + 32 j, the same for every lane), four floats per dot, in moe_q4k's order.
L4192:
(W)     shl (1|M0)               r2.5<1>:d     r37.5<0;1,0>:d    6:w              
        sync.nop                             null                             {Compacted,$6.dst}
        shr (8|M0)               r15.0<1>:ud   r42.0<1;1,0>:ud   8:w               {$5.src}
(W)     shl (1|M0)               r2.6<1>:d     r2.5<0;1,0>:d     2:w               {I@2}
(W)     shr (1|M0)               r4.0<1>:ud    r2.5<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r59.0<1>:ud   r38.0<0;1,0>:ud   r2.6<0;1,0>:ud   {AccWrEn,I@2}
        and (8|M0)               r15.0<1>:d    r15.0<1;1,0>:d    15:w               {Compacted}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r5.0<1>:ud    r59.0<0;1,0>:ud   r37.3<0;1,0>:ud  {AccWrEn,I@3}
(W)     add3 (1|M0)              r38.6<1>:ud   r3.0<0;0>:ud      r37.7<0;0>:ud     r4.0<0>:ud       {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$7.src}
(W)     mov (1|M0)               r6.0<2>:d     r5.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r5.1<1>:ud    r8.0<0;0>:ud      r38.6<0;0>:ud     r37.2<0>:ud      {I@2}
(W)     addc (1|M0)              r7.0<1>:ud    r5.0<0;1,0>:ud    0x20:ud              {AccWrEn}
(W)     mov (1|M0)               r6.1<2>:d     r5.1<0;1,0>:d                    {I@2}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
// send: load.ugm.d32x8t: eight x values of the sub-block, the same for every lane.
(W)     send.ugm (1|M0)          r9       r6      null:0  0x0            0x0210C580           {A@2,$11} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     mov (1|M0)               r12.0<2>:d    r7.0<0;1,0>:d                   
(W)     addc (1|M0)              r11.0<1>:ud   r5.0<0;1,0>:ud    0x40:ud              {AccWrEn}
(W)     add (1|M0)               r12.1<2>:ud   r10.0<0;1,0>:ud   r5.1<0;1,0>:ud   {I@3}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
// send: load.ugm.d32x8t: eight x values of the sub-block, the same for every lane.
(W)     send.ugm (1|M0)          r13      r12     null:0  0x0            0x0210C580           {A@2,$12} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     mov (1|M0)               r4.0<2>:d     r11.0<0;1,0>:d                  
(W)     addc (1|M0)              r8.0<1>:ud    r5.0<0;1,0>:ud    0x60:ud              {AccWrEn}
(W)     add (1|M0)               r4.1<2>:ud    r3.0<0;1,0>:ud    r5.1<0;1,0>:ud   {I@3}
(W)     mov (1|M0)               r14.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted,$4.src}
// send: load.ugm.d32x8t: eight x values of the sub-block, the same for every lane.
(W)     send.ugm (1|M0)          r16      r4      null:0  0x0            0x0210C580           {A@2,$13} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     mov (1|M0)               r18.0<2>:d    r8.0<0;1,0>:d                   
(W)     add (1|M0)               r18.1<2>:ud   r14.0<0;1,0>:ud   r5.1<0;1,0>:ud   {I@2}
        shr (8|M0)               r6.0<1>:ud    r41.0<1;1,0>:ud   24:w               {$11.src}
// send: load.ugm.d32x8t: eight x values of the sub-block, the same for every lane.
(W)     send.ugm (1|M0)          r17      r18     null:0  0x0            0x0210C580           {A@2,$14} // wr:1+0, rd:1; load.ugm.d32x8t.a64
        mov (8|M0)               r7.0<1>:f     r96.0<1;1,0>:ud                  {Compacted}
        mov (8|M0)               r10.0<1>:f    r95.0<1;1,0>:ud                  {Compacted}
        shr (8|M0)               r12.0<1>:ud   r41.0<1;1,0>:ud   16:w               {$12.src}
        shr (8|M0)               r3.0<1>:ud    r42.0<1;1,0>:ud   24:w              
        and (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     15:w               {Compacted,I@3}
        shr (8|M0)               r4.0<1>:ud    r41.0<1;1,0>:ud   8:w               {$13.src}
        shr (8|M0)               r8.0<1>:ud    r42.0<1;1,0>:ud   16:w              
        shr (8|M0)               r14.0<1>:ud   r43.0<1;1,0>:ud   24:w              
        mul (8|M0)               acc0.0<1>:f   r58.0<1;1,0>:f    r7.0<1;1,0>:f    {Compacted,F@2}
        mul (8|M0)               acc1.0<1>:f   r57.0<1;1,0>:f    -r10.0<1;1,0>:f  {Compacted,F@2}
        and (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    15:w               {Compacted,I@6}
        and (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     15:w               {Compacted,I@6}
        mov (8|M0)               r5.0<1>:f     r6.0<1;1,0>:ud                   {Compacted,I@6}
        and (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     15:w               {Compacted,I@5}
        and (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     15:w               {Compacted,I@5}
        shr (8|M0)               r7.0<1>:ud    r43.0<1;1,0>:ud   16:w               {F@3}
        and (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    15:w               {Compacted,I@6}
        mov (8|M0)               r20.0<1>:f    r12.0<1;1,0>:ud                  {Compacted,I@6}
        mov (8|M0)               r21.0<1>:f    r3.0<1;1,0>:ud                   {Compacted,I@5}
        shr (8|M0)               r6.0<1>:ud    r44.0<1;1,0>:ud   24:w               {F@3}
        mad (8|M0)               r82.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r5.0<1>:f       
        and (8|M0)               r10.0<1>:d    r41.0<1;1,0>:d    15:w               {Compacted}
        mov (8|M0)               r24.0<1>:f    r4.0<1;1,0>:ud                   {Compacted,I@6}
        mov (8|M0)               r25.0<1>:f    r8.0<1;1,0>:ud                   {Compacted,I@5}
        and (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     15:w               {Compacted,I@4}
        mov (8|M0)               r28.0<1>:f    r14.0<1;1,0>:ud                  {Compacted,I@4}
        sync.nop                             null                             {Compacted,$7.dst}
        shr (8|M0)               r12.0<1>:ud   r45.0<1;1,0>:ud   24:w               {F@6}
        mad (8|M0)               r84.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r20.0<1>:f      
        shr (8|M0)               r3.0<1>:ud    r44.0<1;1,0>:ud   16:w               {F@6}
        mad (8|M0)               r73.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r21.0<1>:f      
        shr (8|M0)               r5.0<1>:ud    r43.0<1;1,0>:ud   8:w               {F@6}
        and (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     15:w               {Compacted,I@6}
        mov (8|M0)               r29.0<1>:f    r15.0<1;1,0>:ud                  {Compacted}
        mov (8|M0)               r4.0<1>:f     r10.0<1;1,0>:ud                  {Compacted,I@6}
        mad (8|M0)               r85.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r24.0<1>:f       {F@7}
        mul (8|M0)               acc2.0<1>:f   r82.0<1;1,0>:f    r9.3<0;1,0>:f    {Compacted,$11.dst}
        shr (8|M0)               r8.0<1>:ud    r44.0<1;1,0>:ud   8:w               {F@7}
        mad (8|M0)               r76.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r25.0<1>:f      
        shr (8|M0)               r14.0<1>:ud   r45.0<1;1,0>:ud   16:w               {F@7}
        mad (8|M0)               r114.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r28.0<1>:f      
        and (8|M0)               r20.0<1>:d    r42.0<1;1,0>:d    15:w               {Compacted,F@7}
        and (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    15:w               {Compacted,I@7}
        mov (8|M0)               r21.0<1>:f    r7.0<1;1,0>:ud                   {Compacted}
        and (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     15:w               {Compacted,I@7}
        and (8|M0)               r5.0<1>:d     r5.0<1;1,0>:d     15:w               {Compacted,I@7}
        mov (8|M0)               r32.0<1>:f    r6.0<1;1,0>:ud                   {Compacted,I@7}
        shr (8|M0)               r10.0<1>:ud   r46.0<1;1,0>:ud   24:w               {F@7}
        mul (8|M0)               acc3.0<1>:f   r73.0<1;1,0>:f    r9.7<0;1,0>:f    {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r84.0<1;0>:f      r9.2<0>:f        {Compacted}
        mad (8|M0)               r80.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r29.0<1>:f      
        mad (8|M0)               r92.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r4.0<1>:f       
        and (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     15:w               {Compacted,I@7}
        and (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    15:w               {Compacted,I@7}
        sync.nop                             null                             {Compacted,$12.dst}
        mul (8|M0)               r27.0<1>:f    r114.0<1;1,0>:f   r13.3<0;1,0>:f   {Compacted,F@7}
        mov (8|M0)               r24.0<1>:f    r20.0<1;1,0>:ud                  {Compacted,I@7}
        and (8|M0)               r7.0<1>:d     r43.0<1;1,0>:d    15:w               {Compacted,F@7}
        mov (8|M0)               r33.0<1>:f    r12.0<1;1,0>:ud                  {Compacted,I@7}
        mad (8|M0)               r64.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r21.0<1>:f      
        mov (8|M0)               r28.0<1>:f    r3.0<1;1,0>:ud                   {Compacted,I@6}
        mov (8|M0)               r25.0<1>:f    r5.0<1;1,0>:ud                   {Compacted,I@5}
        shr (8|M0)               r6.0<1>:ud    r45.0<1;1,0>:ud   8:w               {F@7}
        mad (8|M0)               r107.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r32.0<1>:f      
        and (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    15:w               {Compacted,I@5}
        shr (8|M0)               r18.0<1>:ud   r47.0<1;1,0>:ud   24:w               {$14.src}
        mad (8|M0)               r26.0<1>:f    acc3.0<1;0>:f     r76.0<1;0>:f      r9.6<0>:f        {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r85.0<1;0>:f      r9.1<0>:f        {Compacted}
        shr (8|M0)               r4.0<1>:ud    r46.0<1;1,0>:ud   16:w               {F@7}
        mov (8|M0)               r20.0<1>:f    r8.0<1;1,0>:ud                   {Compacted,I@7}
        mad (8|M0)               r81.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r24.0<1>:f       {F@7}
        shr (8|M0)               r12.0<1>:ud   r46.0<1;1,0>:ud   8:w               {F@7}
        mov (8|M0)               r21.0<1>:f    r14.0<1;1,0>:ud                  {Compacted,I@7}
        mad (8|M0)               r105.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r33.0<1>:f      
        and (8|M0)               r3.0<1>:d     r44.0<1;1,0>:d    15:w               {Compacted,F@7}
        mad (8|M0)               r34.0<1>:f    r27.0<1;0>:f      r64.0<1;0>:f      r13.2<0>:f       {Compacted}
        mov (8|M0)               r5.0<1>:f     r7.0<1;1,0>:ud                   {Compacted,I@7}
        mad (8|M0)               r112.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r28.0<1>:f      
        mad (8|M0)               r68.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r25.0<1>:f       {F@7}
        and (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     15:w               {Compacted,I@6}
        mul (8|M0)               acc3.0<1>:f   r107.0<1;1,0>:f   r13.7<0;1,0>:f   {Compacted,F@7}
        mov (8|M0)               r29.0<1>:f    r10.0<1;1,0>:ud                  {Compacted,I@6}
        and (8|M0)               r18.0<1>:d    r18.0<1;1,0>:d    15:w               {Compacted,I@5}
        shr (8|M0)               r15.0<1>:ud   r47.0<1;1,0>:ud   16:w              
        mad (8|M0)               r30.0<1>:f    r26.0<1;0>:f      r80.0<1;0>:f      r9.5<0>:f        {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r92.0<1;0>:f      r9.0<0>:f        {Compacted}
        and (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     15:w               {Compacted,I@6}
        shr (8|M0)               r7.0<1>:ud    r48.0<1;1,0>:ud   24:w               {F@7}
        and (8|M0)               r8.0<1>:d     r45.0<1;1,0>:d    15:w               {Compacted}
        mad (8|M0)               r113.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r20.0<1>:f      
        and (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    15:w               {Compacted,I@7}
        mad (8|M0)               r106.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r21.0<1>:f      
        mov (8|M0)               r24.0<1>:f    r3.0<1;1,0>:ud                   {Compacted,I@7}
        mad (8|M0)               r72.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r5.0<1>:f       
        mov (8|M0)               r25.0<1>:f    r6.0<1;1,0>:ud                   {Compacted,I@7}
        shr (8|M0)               r10.0<1>:ud   r47.0<1;1,0>:ud   8:w               {F@7}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r112.0<1;0>:f     r13.6<0>:f       {Compacted}
        mad (8|M0)               r103.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r29.0<1>:f      
        mov (8|M0)               r32.0<1>:f    r18.0<1;1,0>:ud                  {Compacted,I@7}
        and (8|M0)               r15.0<1>:d    r15.0<1;1,0>:d    15:w               {Compacted,I@6}
        mul (8|M0)               r23.0<1>:f    r105.0<1;1,0>:f   r16.3<0;1,0>:f   {Compacted,$13.dst}
        add (8|M0)               r22.0<1>:f    r50.0<1;1,0>:f    acc2.0<1;1,0>:f 
        mov (8|M0)               r28.0<1>:f    r4.0<1;1,0>:ud                   {Compacted,I@6}
        and (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     15:w               {Compacted,I@5}
        mad (8|M0)               acc2.0<1>:f   r30.0<1;0>:f      r81.0<1;0>:f      r9.4<0>:f        {Compacted}
        shr (8|M0)               r5.0<1>:ud    r48.0<1;1,0>:ud   16:w               {F@7}
        mad (8|M0)               r6.0<1>:f     r34.0<1;0>:f      r68.0<1;0>:f      r13.1<0>:f       {Compacted}
        and (8|M0)               r20.0<1>:d    r46.0<1;1,0>:d    15:w               {Compacted}
        mov (8|M0)               r21.0<1>:f    r12.0<1;1,0>:ud                  {Compacted,I@6}
        mad (8|M0)               r102.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r24.0<1>:f      
        mad (8|M0)               r100.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r25.0<1>:f       {F@7}
        and (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    15:w               {Compacted,I@5}
        mad (8|M0)               r26.0<1>:f    acc3.0<1;0>:f     r113.0<1;0>:f     r13.5<0>:f       {Compacted}
        mul (8|M0)               r27.0<1>:f    r103.0<1;1,0>:f   r16.7<0;1,0>:f   {Compacted,F@7}
        mad (8|M0)               r93.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r32.0<1>:f       {F@7}
        mov (8|M0)               r29.0<1>:f    r15.0<1;1,0>:ud                  {Compacted,I@5}
        mov (8|M0)               r4.0<1>:f     r8.0<1;1,0>:ud                   {Compacted}
        mad (8|M0)               r99.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r28.0<1>:f       {F@7}
        shr (8|M0)               r9.0<1>:ud    r48.0<1;1,0>:ud   8:w               {F@7}
        mov (8|M0)               r33.0<1>:f    r7.0<1;1,0>:ud                   {Compacted,I@5}
        mad (8|M0)               r30.0<1>:f    r23.0<1;0>:f      r106.0<1;0>:f     r16.2<0>:f       {Compacted}
        add (8|M0)               r18.0<1>:f    r22.0<1;1,0>:f    acc2.0<1;1,0>:f 
        and (8|M0)               r5.0<1>:d     r5.0<1;1,0>:d     15:w               {Compacted,I@4}
        mad (8|M0)               r8.0<1>:f     r6.0<1;0>:f       r72.0<1;0>:f      r13.0<0>:f       {Compacted}
        and (8|M0)               r12.0<1>:d    r47.0<1;1,0>:d    15:w               {Compacted}
        mov (8|M0)               r24.0<1>:f    r20.0<1;1,0>:ud                  {Compacted,I@5}
        mad (8|M0)               r94.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r21.0<1>:f      
        mov (8|M0)               r25.0<1>:f    r10.0<1;1,0>:ud                  {Compacted,I@4}
        sync.nop                             null                             {Compacted,$14.dst}
        mul (8|M0)               r14.0<1>:f    r93.0<1;1,0>:f    r17.3<0;1,0>:f   {Compacted,F@7}
        mad (8|M0)               r40.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r29.0<1>:f       {F@7}
        mad (8|M0)               r95.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r4.0<1>:f        {F@7}
        and (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     15:w               {Compacted,I@3}
        mad (8|M0)               r7.0<1>:f     r27.0<1;0>:f      r99.0<1;0>:f      r16.6<0>:f       {Compacted,F@7}
        mad (8|M0)               r117.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r33.0<1>:f       {F@7}
        mad (8|M0)               r3.0<1>:f     r26.0<1;0>:f      r102.0<1;0>:f     r13.4<0>:f       {Compacted}
        mov (8|M0)               r28.0<1>:f    r5.0<1;1,0>:ud                   {Compacted,I@3}
        mad (8|M0)               r6.0<1>:f     r30.0<1;0>:f      r100.0<1;0>:f     r16.1<0>:f       {Compacted}
        add (8|M0)               r8.0<1>:f     r18.0<1;1,0>:f    r8.0<1;1,0>:f    {Compacted}
        mad (8|M0)               r104.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r24.0<1>:f      
        and (8|M0)               r10.0<1>:d    r48.0<1;1,0>:d    15:w               {Compacted,F@7}
        mad (8|M0)               r101.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r25.0<1>:f      
        mov (8|M0)               r4.0<1>:f     r12.0<1;1,0>:ud                  {Compacted,I@3}
        mad (8|M0)               r23.0<1>:f    r14.0<1;0>:f      r40.0<1;0>:f      r17.2<0>:f       {Compacted,F@7}
        mov (8|M0)               r20.0<1>:f    r9.0<1;1,0>:ud                   {Compacted,I@2}
        mul (8|M0)               r22.0<1>:f    r117.0<1;1,0>:f   r17.7<0;1,0>:f   {Compacted,F@7}
        mad (8|M0)               r97.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r28.0<1>:f       {F@7}
        mad (8|M0)               r15.0<1>:f    r6.0<1;0>:f       r95.0<1;0>:f      r16.0<0>:f       {Compacted,F@7}
        mad (8|M0)               r18.0<1>:f    r7.0<1;0>:f       r94.0<1;0>:f      r16.5<0>:f       {Compacted}
        add (8|M0)               r5.0<1>:f     r8.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,F@7}
        mov (8|M0)               r21.0<1>:f    r10.0<1;1,0>:ud                  {Compacted,I@1}
        mad (8|M0)               r98.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r4.0<1>:f        {F@7}
        mad (8|M0)               r26.0<1>:f    r23.0<1;0>:f      r101.0<1;0>:f     r17.1<0>:f       {Compacted,F@7}
        mad (8|M0)               r96.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r20.0<1>:f       {F@7}
        mad (8|M0)               r27.0<1>:f    r22.0<1;0>:f      r97.0<1;0>:f      r17.6<0>:f       {Compacted,F@7}
        mad (8|M0)               acc3.0<1>:f   r18.0<1;0>:f      r104.0<1;0>:f     r16.4<0>:f       {Compacted,F@7}
        add (8|M0)               acc2.0<1>:f   r5.0<1;1,0>:f     r15.0<1;1,0>:f   {Compacted,F@7}
(W)     mov (1|M0)               f1.1<1>:uw    r35.14<0;1,0>:uw                
        mad (8|M0)               r86.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r21.0<1>:f       {F@7}
        mad (8|M0)               acc0.0<1>:f   r26.0<1;0>:f      r98.0<1;0>:f      r17.0<0>:f       {Compacted,F@6}
        mad (8|M0)               acc1.0<1>:f   r27.0<1;0>:f      r96.0<1;0>:f      r17.5<0>:f       {Compacted,F@5}
        add (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   acc3.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r86.0<1;0>:f      r17.4<0>:f       {Compacted,F@4}
        add (8|M0)               acc0.0<1>:f   acc2.0<1;1,0>:f   acc0.0<1;1,0>:f 
        add (8|M0)               r50.0<1>:f    acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
(~f1.1) goto (8|M0)                          L8472                  L8472                
// Token c = 1 (count > 1): the same weights with in[1]'s x.
L6448:
(W)     addc (1|M0)              r3.0<1>:ud    r59.0<0;1,0>:ud   r37.1<0;1,0>:ud  {AccWrEn,A@1}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:d     r3.0<0;1,0>:d                    {I@2}
(W)     add3 (1|M0)              r2.5<1>:ud    r4.0<0;0>:ud      r38.6<0;0>:ud     r37.0<0>:ud      {I@2}
(W)     addc (1|M0)              r5.0<1>:ud    r3.0<0;1,0>:ud    0x20:ud              {AccWrEn}
(W)     mov (1|M0)               r6.1<2>:d     r2.5<0;1,0>:d                    {I@2}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
// send: load.ugm.d32x8t: eight x values of the sub-block, the same for every lane.
(W)     send.ugm (1|M0)          r8       r6      null:0  0x0            0x0210C580           {A@2,$15} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     mov (1|M0)               r10.0<2>:d    r5.0<0;1,0>:d                   
(W)     addc (1|M0)              r9.0<1>:ud    r3.0<0;1,0>:ud    0x40:ud              {AccWrEn}
(W)     add (1|M0)               r10.1<2>:ud   r7.0<0;1,0>:ud    r2.5<0;1,0>:ud   {I@3}
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
// send: load.ugm.d32x8t: eight x values of the sub-block, the same for every lane.
(W)     send.ugm (1|M0)          r12      r10     null:0  0x0            0x0210C580           {A@2,$0} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     mov (1|M0)               r14.0<2>:d    r9.0<0;1,0>:d                   
(W)     addc (1|M0)              r4.0<1>:ud    r3.0<0;1,0>:ud    0x60:ud              {AccWrEn}
(W)     add (1|M0)               r14.1<2>:ud   r11.0<0;1,0>:ud   r2.5<0;1,0>:ud   {I@3}
(W)     mov (1|M0)               r15.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
// send: load.ugm.d32x8t: eight x values of the sub-block, the same for every lane.
(W)     send.ugm (1|M0)          r13      r14     null:0  0x0            0x0210C580           {A@2,$1} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     mov (1|M0)               r16.0<2>:d    r4.0<0;1,0>:d                   
(W)     add (1|M0)               r16.1<2>:ud   r15.0<0;1,0>:ud   r2.5<0;1,0>:ud   {I@2}
// send: load.ugm.d32x8t: eight x values of the sub-block, the same for every lane.
(W)     send.ugm (1|M0)          r17      r16     null:0  0x0            0x0210C580           {A@1,$2} // wr:1+0, rd:1; load.ugm.d32x8t.a64
        mul (8|M0)               acc0.0<1>:f   r82.0<1;1,0>:f    r8.3<0;1,0>:f    {Compacted,$15.dst}
        mul (8|M0)               acc1.0<1>:f   r73.0<1;1,0>:f    r8.7<0;1,0>:f    {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r84.0<1;0>:f      r8.2<0>:f        {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r76.0<1;0>:f      r8.6<0>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r85.0<1;0>:f      r8.1<0>:f        {Compacted}
        mul (8|M0)               acc2.0<1>:f   r114.0<1;1,0>:f   r12.3<0;1,0>:f   {Compacted,$0.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r80.0<1;0>:f      r8.5<0>:f        {Compacted}
        mul (8|M0)               acc3.0<1>:f   r107.0<1;1,0>:f   r12.7<0;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r92.0<1;0>:f      r8.0<0>:f        {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r64.0<1;0>:f      r12.2<0>:f       {Compacted}
        mad (8|M0)               r4.0<1>:f     acc1.0<1;0>:f     r81.0<1;0>:f      r8.4<0>:f        {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r112.0<1;0>:f     r12.6<0>:f       {Compacted}
        add (8|M0)               acc0.0<1>:f   r53.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mul (8|M0)               acc1.0<1>:f   r105.0<1;1,0>:f   r13.3<0;1,0>:f   {Compacted,$1.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r68.0<1;0>:f      r12.1<0>:f       {Compacted}
        mul (8|M0)               r10.0<1>:f    r103.0<1;1,0>:f   r13.7<0;1,0>:f   {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r113.0<1;0>:f     r12.5<0>:f       {Compacted}
        add (8|M0)               r5.0<1>:f     acc0.0<1;1,0>:f   r4.0<1;1,0>:f    {Compacted,F@7}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r106.0<1;0>:f     r13.2<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r72.0<1;0>:f      r12.0<0>:f       {Compacted}
        mul (8|M0)               acc0.0<1>:f   r93.0<1;1,0>:f    r17.3<0;1,0>:f   {Compacted,$2.dst}
        mad (8|M0)               r22.0<1>:f    r10.0<1;0>:f      r99.0<1;0>:f      r13.6<0>:f       {Compacted,F@6}
        mad (8|M0)               r9.0<1>:f     acc3.0<1;0>:f     r102.0<1;0>:f     r12.4<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r100.0<1;0>:f     r13.1<0>:f       {Compacted}
        add (8|M0)               acc2.0<1>:f   r5.0<1;1,0>:f     acc2.0<1;1,0>:f  {F@7}
        mul (8|M0)               acc3.0<1>:f   r117.0<1;1,0>:f   r17.7<0;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r40.0<1;0>:f      r17.2<0>:f       {Compacted}
        mad (8|M0)               r3.0<1>:f     r22.0<1;0>:f      r94.0<1;0>:f      r13.5<0>:f       {Compacted,F@6}
        mad (8|M0)               r14.0<1>:f    acc1.0<1;0>:f     r95.0<1;0>:f      r13.0<0>:f       {Compacted}
        add (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted,F@7}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r97.0<1;0>:f      r17.6<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r101.0<1;0>:f     r17.1<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   r3.0<1;0>:f       r104.0<1;0>:f     r13.4<0>:f       {Compacted,F@5}
        add (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted,F@5}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r96.0<1;0>:f      r17.5<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r98.0<1;0>:f      r17.0<0>:f       {Compacted}
        add (8|M0)               acc1.0<1>:f   acc2.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     r86.0<1;0>:f      r17.4<0>:f       {Compacted}
        add (8|M0)               acc0.0<1>:f   acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        add (8|M0)               r53.0<1>:f    acc0.0<1;1,0>:f   acc2.0<1;1,0>:f 
(~f0.1) goto (8|M0)                          L8472                  L8472                
// Token c = 2 (count > 2): the same weights with in[2]'s x.
L7128:
(W)     addc (1|M0)              r3.0<1>:ud    r59.0<0;1,0>:ud   r36.7<0;1,0>:ud  {AccWrEn,A@1}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:d     r3.0<0;1,0>:d                    {I@2}
(W)     add3 (1|M0)              r2.5<1>:ud    r4.0<0;0>:ud      r38.6<0;0>:ud     r36.6<0>:ud      {I@2}
(W)     addc (1|M0)              r5.0<1>:ud    r3.0<0;1,0>:ud    0x20:ud              {AccWrEn}
(W)     mov (1|M0)               r6.1<2>:d     r2.5<0;1,0>:d                    {I@2}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
// send: load.ugm.d32x8t: eight x values of the sub-block, the same for every lane.
(W)     send.ugm (1|M0)          r8       r6      null:0  0x0            0x0210C580           {A@2,$3} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     mov (1|M0)               r10.0<2>:d    r5.0<0;1,0>:d                   
(W)     addc (1|M0)              r9.0<1>:ud    r3.0<0;1,0>:ud    0x40:ud              {AccWrEn}
(W)     add (1|M0)               r10.1<2>:ud   r7.0<0;1,0>:ud    r2.5<0;1,0>:ud   {I@3}
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
// send: load.ugm.d32x8t: eight x values of the sub-block, the same for every lane.
(W)     send.ugm (1|M0)          r12      r10     null:0  0x0            0x0210C580           {A@2,$8} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     mov (1|M0)               r14.0<2>:d    r9.0<0;1,0>:d                   
(W)     addc (1|M0)              r4.0<1>:ud    r3.0<0;1,0>:ud    0x60:ud              {AccWrEn}
(W)     add (1|M0)               r14.1<2>:ud   r11.0<0;1,0>:ud   r2.5<0;1,0>:ud   {I@3}
(W)     mov (1|M0)               r15.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
// send: load.ugm.d32x8t: eight x values of the sub-block, the same for every lane.
(W)     send.ugm (1|M0)          r13      r14     null:0  0x0            0x0210C580           {A@2,$9} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     mov (1|M0)               r16.0<2>:d    r4.0<0;1,0>:d                   
(W)     add (1|M0)               r16.1<2>:ud   r15.0<0;1,0>:ud   r2.5<0;1,0>:ud   {I@2}
// send: load.ugm.d32x8t: eight x values of the sub-block, the same for every lane.
(W)     send.ugm (1|M0)          r17      r16     null:0  0x0            0x0210C580           {A@1,$10} // wr:1+0, rd:1; load.ugm.d32x8t.a64
        mul (8|M0)               acc0.0<1>:f   r82.0<1;1,0>:f    r8.3<0;1,0>:f    {Compacted,$3.dst}
        mul (8|M0)               acc1.0<1>:f   r73.0<1;1,0>:f    r8.7<0;1,0>:f    {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r84.0<1;0>:f      r8.2<0>:f        {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r76.0<1;0>:f      r8.6<0>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r85.0<1;0>:f      r8.1<0>:f        {Compacted}
        mul (8|M0)               acc2.0<1>:f   r114.0<1;1,0>:f   r12.3<0;1,0>:f   {Compacted,$8.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r80.0<1;0>:f      r8.5<0>:f        {Compacted}
        mul (8|M0)               acc3.0<1>:f   r107.0<1;1,0>:f   r12.7<0;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r92.0<1;0>:f      r8.0<0>:f        {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r64.0<1;0>:f      r12.2<0>:f       {Compacted}
        mad (8|M0)               r4.0<1>:f     acc1.0<1;0>:f     r81.0<1;0>:f      r8.4<0>:f        {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r112.0<1;0>:f     r12.6<0>:f       {Compacted}
        add (8|M0)               acc0.0<1>:f   r52.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mul (8|M0)               acc1.0<1>:f   r105.0<1;1,0>:f   r13.3<0;1,0>:f   {Compacted,$9.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r68.0<1;0>:f      r12.1<0>:f       {Compacted}
        mul (8|M0)               r10.0<1>:f    r103.0<1;1,0>:f   r13.7<0;1,0>:f   {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r113.0<1;0>:f     r12.5<0>:f       {Compacted}
        add (8|M0)               r5.0<1>:f     acc0.0<1;1,0>:f   r4.0<1;1,0>:f    {Compacted,F@7}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r106.0<1;0>:f     r13.2<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r72.0<1;0>:f      r12.0<0>:f       {Compacted}
        mul (8|M0)               acc0.0<1>:f   r93.0<1;1,0>:f    r17.3<0;1,0>:f   {Compacted,$10.dst}
        mad (8|M0)               r22.0<1>:f    r10.0<1;0>:f      r99.0<1;0>:f      r13.6<0>:f       {Compacted,F@6}
        mad (8|M0)               r9.0<1>:f     acc3.0<1;0>:f     r102.0<1;0>:f     r12.4<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r100.0<1;0>:f     r13.1<0>:f       {Compacted}
        add (8|M0)               acc2.0<1>:f   r5.0<1;1,0>:f     acc2.0<1;1,0>:f  {F@7}
        mul (8|M0)               acc3.0<1>:f   r117.0<1;1,0>:f   r17.7<0;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r40.0<1;0>:f      r17.2<0>:f       {Compacted}
        mad (8|M0)               r3.0<1>:f     r22.0<1;0>:f      r94.0<1;0>:f      r13.5<0>:f       {Compacted,F@6}
        mad (8|M0)               r14.0<1>:f    acc1.0<1;0>:f     r95.0<1;0>:f      r13.0<0>:f       {Compacted}
        add (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted,F@7}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r97.0<1;0>:f      r17.6<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r101.0<1;0>:f     r17.1<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   r3.0<1;0>:f       r104.0<1;0>:f     r13.4<0>:f       {Compacted,F@5}
        add (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted,F@5}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r96.0<1;0>:f      r17.5<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r98.0<1;0>:f      r17.0<0>:f       {Compacted}
        add (8|M0)               acc1.0<1>:f   acc2.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     r86.0<1;0>:f      r17.4<0>:f       {Compacted}
        add (8|M0)               acc0.0<1>:f   acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        add (8|M0)               r52.0<1>:f    acc0.0<1;1,0>:f   acc2.0<1;1,0>:f 
(~f0.0) goto (8|M0)                          L8472                  L8472                
// Token c = 3 (count > 3): the same weights with in[3]'s x.
L7808:
(W)     addc (1|M0)              r3.0<1>:ud    r59.0<0;1,0>:ud   r38.5<0;1,0>:ud  {AccWrEn,A@1}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:d     r3.0<0;1,0>:d                    {I@2}
(W)     add3 (1|M0)              r2.5<1>:ud    r4.0<0;0>:ud      r38.6<0;0>:ud     r38.4<0>:ud      {I@2}
(W)     addc (1|M0)              r5.0<1>:ud    r3.0<0;1,0>:ud    0x20:ud              {AccWrEn}
(W)     mov (1|M0)               r6.1<2>:d     r2.5<0;1,0>:d                    {I@2}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
// send: load.ugm.d32x8t: eight x values of the sub-block, the same for every lane.
(W)     send.ugm (1|M0)          r8       r6      null:0  0x0            0x0210C580           {A@2,$11} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     mov (1|M0)               r10.0<2>:d    r5.0<0;1,0>:d                   
(W)     addc (1|M0)              r9.0<1>:ud    r3.0<0;1,0>:ud    0x40:ud              {AccWrEn}
(W)     add (1|M0)               r10.1<2>:ud   r7.0<0;1,0>:ud    r2.5<0;1,0>:ud   {I@3}
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
// send: load.ugm.d32x8t: eight x values of the sub-block, the same for every lane.
(W)     send.ugm (1|M0)          r12      r10     null:0  0x0            0x0210C580           {A@2,$12} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     mov (1|M0)               r14.0<2>:d    r9.0<0;1,0>:d                   
(W)     addc (1|M0)              r4.0<1>:ud    r3.0<0;1,0>:ud    0x60:ud              {AccWrEn}
(W)     add (1|M0)               r14.1<2>:ud   r11.0<0;1,0>:ud   r2.5<0;1,0>:ud   {I@3}
(W)     mov (1|M0)               r15.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
// send: load.ugm.d32x8t: eight x values of the sub-block, the same for every lane.
(W)     send.ugm (1|M0)          r13      r14     null:0  0x0            0x0210C580           {A@2,$13} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     mov (1|M0)               r16.0<2>:d    r4.0<0;1,0>:d                   
(W)     add (1|M0)               r16.1<2>:ud   r15.0<0;1,0>:ud   r2.5<0;1,0>:ud   {I@2}
// send: load.ugm.d32x8t: eight x values of the sub-block, the same for every lane.
(W)     send.ugm (1|M0)          r17      r16     null:0  0x0            0x0210C580           {A@1,$14} // wr:1+0, rd:1; load.ugm.d32x8t.a64
        mul (8|M0)               acc0.0<1>:f   r82.0<1;1,0>:f    r8.3<0;1,0>:f    {Compacted,$11.dst}
        mul (8|M0)               acc1.0<1>:f   r73.0<1;1,0>:f    r8.7<0;1,0>:f    {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r84.0<1;0>:f      r8.2<0>:f        {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r76.0<1;0>:f      r8.6<0>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r85.0<1;0>:f      r8.1<0>:f        {Compacted}
        mul (8|M0)               acc2.0<1>:f   r114.0<1;1,0>:f   r12.3<0;1,0>:f   {Compacted,$12.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r80.0<1;0>:f      r8.5<0>:f        {Compacted}
        mul (8|M0)               acc3.0<1>:f   r107.0<1;1,0>:f   r12.7<0;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r92.0<1;0>:f      r8.0<0>:f        {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r64.0<1;0>:f      r12.2<0>:f       {Compacted}
        mad (8|M0)               r4.0<1>:f     acc1.0<1;0>:f     r81.0<1;0>:f      r8.4<0>:f        {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r112.0<1;0>:f     r12.6<0>:f       {Compacted}
        add (8|M0)               acc0.0<1>:f   r51.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mul (8|M0)               acc1.0<1>:f   r105.0<1;1,0>:f   r13.3<0;1,0>:f   {Compacted,$13.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r68.0<1;0>:f      r12.1<0>:f       {Compacted}
        mul (8|M0)               r10.0<1>:f    r103.0<1;1,0>:f   r13.7<0;1,0>:f   {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r113.0<1;0>:f     r12.5<0>:f       {Compacted}
        add (8|M0)               r5.0<1>:f     acc0.0<1;1,0>:f   r4.0<1;1,0>:f    {Compacted,F@7}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r106.0<1;0>:f     r13.2<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r72.0<1;0>:f      r12.0<0>:f       {Compacted}
        mul (8|M0)               acc0.0<1>:f   r93.0<1;1,0>:f    r17.3<0;1,0>:f   {Compacted,$14.dst}
        mad (8|M0)               r22.0<1>:f    r10.0<1;0>:f      r99.0<1;0>:f      r13.6<0>:f       {Compacted,F@6}
        mad (8|M0)               r9.0<1>:f     acc3.0<1;0>:f     r102.0<1;0>:f     r12.4<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r100.0<1;0>:f     r13.1<0>:f       {Compacted}
        add (8|M0)               acc2.0<1>:f   r5.0<1;1,0>:f     acc2.0<1;1,0>:f  {F@7}
        mul (8|M0)               acc3.0<1>:f   r117.0<1;1,0>:f   r17.7<0;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r40.0<1;0>:f      r17.2<0>:f       {Compacted}
        mad (8|M0)               r3.0<1>:f     r22.0<1;0>:f      r94.0<1;0>:f      r13.5<0>:f       {Compacted,F@6}
        mad (8|M0)               r14.0<1>:f    acc1.0<1;0>:f     r95.0<1;0>:f      r13.0<0>:f       {Compacted}
        add (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted,F@7}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r97.0<1;0>:f      r17.6<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r101.0<1;0>:f     r17.1<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   r3.0<1;0>:f       r104.0<1;0>:f     r13.4<0>:f       {Compacted,F@5}
        add (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted,F@5}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r96.0<1;0>:f      r17.5<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r98.0<1;0>:f      r17.0<0>:f       {Compacted}
        add (8|M0)               acc1.0<1>:f   acc2.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     r86.0<1;0>:f      r17.4<0>:f       {Compacted}
        add (8|M0)               acc0.0<1>:f   acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        add (8|M0)               r51.0<1>:f    acc0.0<1;1,0>:f   acc2.0<1;1,0>:f 
// Sub-block j = 2 pair + 1 (high nibbles): its scale and minimum as above.
L8472:
        join (8|M0)                          L13248                                
L8488:
(W)     add (1|M0)               r38.7<1>:d    r38.7<0;1,0>:d    1:w              
(W)     shl (1|M0)               r38.6<1>:d    r38.7<0;1,0>:d    3:w               {I@1}
(f1.0)  goto (8|M0)                          L8712                  L8712                
L8536:
(W)     add (1|M0)               r2.5<1>:d     r38.6<0;1,0>:d    -32:w               {I@2}
        shr (8|M0)               acc0.0<1>:ud  r56.0<1;1,0>:ud   r2.5<0;1,0>:d    {A@1}
        shr (8|M0)               acc2.0<1>:ud  r55.0<1;1,0>:ud   r2.5<0;1,0>:d   
        shr (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud  2:w              
        shr (8|M0)               acc0.0<1>:ud  r54.0<1;1,0>:ud   r2.5<0;1,0>:d    {$5.dst}
        shr (8|M0)               r5.0<1>:ud    acc2.0<1;1,0>:ud  2:w               {$6.src}
        and (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     48:w               {Compacted,I@3}
        and (8|M0)               r5.0<1>:d     r5.0<1;1,0>:d     48:w               {Compacted,I@2}
        bfn.0xF8 (8|M0)          r94.0<1>:ud   acc0.0<1;0>:ud    r37.6<0;0>:ud     r4.0<1>:ud       {I@2} // s0&s1|s2
        shr (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud  4:w              
        bfn.0xF8 (8|M0)          r93.0<1>:ud   acc0.0<1;0>:ud    r37.6<0;0>:ud     r5.0<1>:ud       {I@3} // s0&s1|s2
        goto (8|M0)                          L8712                  L8776                
L8712:
        join (8|M0)                          L8776                                
L8728:
        shr (8|M0)               r3.0<1>:ud    r56.0<1;1,0>:ud   r38.6<0;1,0>:d  
        shr (8|M0)               r4.0<1>:ud    r55.0<1;1,0>:ud   r38.6<0;1,0>:d  
        and (8|M0)               r94.0<1>:d    r3.0<1;1,0>:d     63:w               {Compacted,I@2}
        and (8|M0)               r93.0<1>:d    r4.0<1;1,0>:d     63:w               {Compacted,I@2}
L8776:
        join (8|M0)                          L13248                                
L8792:
(W)     mov (1|M0)               f1.0<1>:uw    r35.15<0;1,0>:uw                
(f1.0)  goto (8|M0)                          L13168                  L13168                
// Token c = 0 for sub-block j + 1.
L8824:
(W)     shl (1|M0)               r2.5<1>:d     r38.7<0;1,0>:d    5:w              
        sync.nop                             null                             {Compacted,$6.dst}
        shr (8|M0)               r15.0<1>:ud   r41.0<1;1,0>:ud   12:w               {$5.src}
(W)     shl (1|M0)               r2.6<1>:d     r2.5<0;1,0>:d     2:w               {I@2}
(W)     shr (1|M0)               r4.0<1>:ud    r2.5<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r72.0<1>:ud   r38.0<0;1,0>:ud   r2.6<0;1,0>:ud   {AccWrEn,I@2}
        and (8|M0)               r15.0<1>:d    r15.0<1;1,0>:d    15:w               {Compacted}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r5.0<1>:ud    r72.0<0;1,0>:ud   r37.3<0;1,0>:ud  {AccWrEn,I@3}
(W)     add3 (1|M0)              r38.6<1>:ud   r3.0<0;0>:ud      r37.7<0;0>:ud     r4.0<0>:ud       {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$7.src}
(W)     mov (1|M0)               r6.0<2>:d     r5.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r5.1<1>:ud    r8.0<0;0>:ud      r38.6<0;0>:ud     r37.2<0>:ud      {I@2}
(W)     addc (1|M0)              r7.0<1>:ud    r5.0<0;1,0>:ud    0x20:ud              {AccWrEn}
(W)     mov (1|M0)               r6.1<2>:d     r5.1<0;1,0>:d                    {I@2}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
// send: load.ugm.d32x8t: eight x values of the sub-block, the same for every lane.
(W)     send.ugm (1|M0)          r9       r6      null:0  0x0            0x0210C580           {A@2,$15} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     mov (1|M0)               r12.0<2>:d    r7.0<0;1,0>:d                   
(W)     addc (1|M0)              r11.0<1>:ud   r5.0<0;1,0>:ud    0x40:ud              {AccWrEn}
(W)     add (1|M0)               r12.1<2>:ud   r10.0<0;1,0>:ud   r5.1<0;1,0>:ud   {I@3}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
// send: load.ugm.d32x8t: eight x values of the sub-block, the same for every lane.
(W)     send.ugm (1|M0)          r13      r12     null:0  0x0            0x0210C580           {A@2,$0} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     mov (1|M0)               r4.0<2>:d     r11.0<0;1,0>:d                  
(W)     addc (1|M0)              r8.0<1>:ud    r5.0<0;1,0>:ud    0x60:ud              {AccWrEn}
(W)     add (1|M0)               r4.1<2>:ud    r3.0<0;1,0>:ud    r5.1<0;1,0>:ud   {I@3}
(W)     mov (1|M0)               r14.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted,$4.src}
// send: load.ugm.d32x8t: eight x values of the sub-block, the same for every lane.
(W)     send.ugm (1|M0)          r16      r4      null:0  0x0            0x0210C580           {A@2,$1} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     mov (1|M0)               r18.0<2>:d    r8.0<0;1,0>:d                   
(W)     add (1|M0)               r18.1<2>:ud   r14.0<0;1,0>:ud   r5.1<0;1,0>:ud   {I@2}
        mov (8|M0)               r6.0<1>:f     r94.0<1;1,0>:ud                  {Compacted,$15.src}
// send: load.ugm.d32x8t: eight x values of the sub-block, the same for every lane.
(W)     send.ugm (1|M0)          r17      r18     null:0  0x0            0x0210C580           {A@1,$2} // wr:1+0, rd:1; load.ugm.d32x8t.a64
        mov (8|M0)               r7.0<1>:f     r93.0<1;1,0>:ud                  {Compacted}
        shr (8|M0)               r10.0<1>:ud   r41.0<1;1,0>:ud   20:w              
        shr (8|M0)               r12.0<1>:ud   r41.0<1;1,0>:ud   28:w               {$0.src}
        shr (8|M0)               r4.0<1>:ud    r42.0<1;1,0>:ud   20:w               {$1.src}
        shr (8|M0)               r5.0<1>:ud    r42.0<1;1,0>:ud   28:w              
        mul (8|M0)               acc0.0<1>:f   r58.0<1;1,0>:f    r6.0<1;1,0>:f    {Compacted,F@2}
        mul (8|M0)               acc1.0<1>:f   r57.0<1;1,0>:f    -r7.0<1;1,0>:f   {Compacted,F@2}
        and (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    15:w               {Compacted,I@4}
        mov (8|M0)               r20.0<1>:f    r12.0<1;1,0>:ud                  {Compacted,I@4}
        shr (8|M0)               r8.0<1>:ud    r41.0<1;1,0>:ud   4:w              
        shr (8|M0)               r14.0<1>:ud   r42.0<1;1,0>:ud   12:w              
        and (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     15:w               {Compacted,I@5}
        mov (8|M0)               r24.0<1>:f    r5.0<1;1,0>:ud                   {Compacted,I@5}
        shr (8|M0)               r6.0<1>:ud    r43.0<1;1,0>:ud   20:w               {F@4}
        shr (8|M0)               r7.0<1>:ud    r43.0<1;1,0>:ud   28:w               {F@3}
        mov (8|M0)               r21.0<1>:f    r10.0<1;1,0>:ud                  {Compacted,I@6}
        mad (8|M0)               r89.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r20.0<1>:f       {F@3}
        shr (8|M0)               r19.0<1>:ud   r44.0<1;1,0>:ud   28:w              
        shr (8|M0)               r18.0<1>:ud   r42.0<1;1,0>:ud   4:w               {$2.src}
        mov (8|M0)               r12.0<1>:f    r15.0<1;1,0>:ud                  {Compacted}
        and (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     15:w               {Compacted,I@7}
        and (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    15:w               {Compacted,I@7}
        mov (8|M0)               r25.0<1>:f    r4.0<1;1,0>:ud                   {Compacted,I@7}
        shr (8|M0)               r5.0<1>:ud    r44.0<1;1,0>:ud   20:w               {F@5}
        mad (8|M0)               r71.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r24.0<1>:f      
        and (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     15:w               {Compacted,I@7}
        shr (8|M0)               r10.0<1>:ud   r43.0<1;1,0>:ud   12:w               {F@5}
        mad (8|M0)               r90.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r21.0<1>:f      
        mov (8|M0)               r20.0<1>:f    r7.0<1;1,0>:ud                   {Compacted,I@7}
        mov (8|M0)               r29.0<1>:f    r19.0<1;1,0>:ud                  {Compacted,I@7}
        and (8|M0)               r18.0<1>:d    r18.0<1;1,0>:d    15:w               {Compacted,I@6}
        mad (8|M0)               r91.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r12.0<1>:f       {F@6}
        mov (8|M0)               r28.0<1>:f    r8.0<1;1,0>:ud                   {Compacted,I@6}
        shr (8|M0)               r4.0<1>:ud    r43.0<1;1,0>:ud   4:w               {F@7}
        mad (8|M0)               r86.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r25.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r89.0<1;1,0>:f    r9.3<0;1,0>:f    {Compacted,$15.dst}
        and (8|M0)               r5.0<1>:d     r5.0<1;1,0>:d     15:w               {Compacted,I@5}
        mov (8|M0)               r24.0<1>:f    r6.0<1;1,0>:ud                   {Compacted,I@5}
        mov (8|M0)               r21.0<1>:f    r14.0<1;1,0>:ud                  {Compacted}
        and (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    15:w               {Compacted,I@4}
        shr (8|M0)               r7.0<1>:ud    r44.0<1;1,0>:ud   12:w               {F@7}
        mad (8|M0)               r67.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r20.0<1>:f      
        sync.nop                             null                             {Compacted,$7.dst}
        shr (8|M0)               r12.0<1>:ud   r45.0<1;1,0>:ud   28:w               {F@7}
        shr (8|M0)               r8.0<1>:ud    r45.0<1;1,0>:ud   20:w               {F@6}
        mul (8|M0)               r15.0<1>:f    r71.0<1;1,0>:f    r9.7<0;1,0>:f    {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r90.0<1;0>:f      r9.2<0>:f        {Compacted}
        shr (8|M0)               r19.0<1>:ud   r45.0<1;1,0>:ud   12:w              
        mad (8|M0)               r65.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r29.0<1>:f      
        mad (8|M0)               r92.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r28.0<1>:f      
        mov (8|M0)               r25.0<1>:f    r18.0<1;1,0>:ud                  {Compacted,I@7}
        and (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     15:w               {Compacted,I@7}
        shr (8|M0)               r6.0<1>:ud    r44.0<1;1,0>:ud   4:w               {F@7}
        mov (8|M0)               r40.0<1>:f    r5.0<1;1,0>:ud                   {Compacted,I@7}
        mad (8|M0)               r68.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r24.0<1>:f      
        mad (8|M0)               r87.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r21.0<1>:f       {F@7}
        mov (8|M0)               r20.0<1>:f    r10.0<1;1,0>:ud                  {Compacted,I@7}
        and (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     15:w               {Compacted,I@6}
        sync.nop                             null                             {Compacted,$0.dst}
        mul (8|M0)               acc3.0<1>:f   r67.0<1;1,0>:f    r13.3<0;1,0>:f   {Compacted,F@7}
        and (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     15:w               {Compacted,I@5}
        mad (8|M0)               r22.0<1>:f    acc2.0<1;0>:f     r91.0<1;0>:f      r9.1<0>:f        {Compacted}
        mov (8|M0)               r28.0<1>:f    r12.0<1;1,0>:ud                  {Compacted}
        shr (8|M0)               r18.0<1>:ud   r46.0<1;1,0>:ud   20:w               {F@7}
        shr (8|M0)               r21.0<1>:ud   r46.0<1;1,0>:ud   28:w               {F@5}
        mad (8|M0)               r10.0<1>:f    r15.0<1;0>:f      r86.0<1;0>:f      r9.6<0>:f        {Compacted}
        and (8|M0)               r19.0<1>:d    r19.0<1;1,0>:d    15:w               {Compacted,I@7}
        mul (8|M0)               r26.0<1>:f    r65.0<1;1,0>:f    r13.7<0;1,0>:f   {Compacted}
        mad (8|M0)               r88.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r25.0<1>:f      
        and (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     15:w               {Compacted,I@6}
        shr (8|M0)               r5.0<1>:ud    r45.0<1;1,0>:ud   4:w              
        mov (8|M0)               r24.0<1>:f    r4.0<1;1,0>:ud                   {Compacted}
        mad (8|M0)               r66.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r40.0<1>:f      
        mad (8|M0)               r69.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r20.0<1>:f       {F@7}
        mov (8|M0)               r29.0<1>:f    r7.0<1;1,0>:ud                   {Compacted,I@7}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r68.0<1;0>:f      r13.2<0>:f       {Compacted}
        shr (8|M0)               r14.0<1>:ud   r46.0<1;1,0>:ud   12:w              
        mov (8|M0)               r12.0<1>:f    r8.0<1;1,0>:ud                   {Compacted,I@7}
        mad (8|M0)               r64.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r28.0<1>:f       {F@7}
        and (8|M0)               r18.0<1>:d    r18.0<1;1,0>:d    15:w               {Compacted,I@6}
        shr (8|M0)               r15.0<1>:ud   r47.0<1;1,0>:ud   28:w               {F@7}
        mov (8|M0)               r25.0<1>:f    r21.0<1;1,0>:ud                  {Compacted,I@7}
        shr (8|M0)               r4.0<1>:ud    r47.0<1;1,0>:ud   20:w               {F@7}
        mad (8|M0)               acc2.0<1>:f   r22.0<1;0>:f      r92.0<1;0>:f      r9.0<0>:f        {Compacted}
        mad (8|M0)               r7.0<1>:f     r10.0<1;0>:f      r87.0<1;0>:f      r9.5<0>:f        {Compacted}
        and (8|M0)               r5.0<1>:d     r5.0<1;1,0>:d     15:w               {Compacted,I@5}
        mad (8|M0)               r70.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r24.0<1>:f      
        mad (8|M0)               r30.0<1>:f    r26.0<1;0>:f      r66.0<1;0>:f      r13.6<0>:f       {Compacted,F@7}
        mad (8|M0)               r33.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r29.0<1>:f       {F@7}
        mad (8|M0)               r23.0<1>:f    acc3.0<1;0>:f     r69.0<1;0>:f      r13.1<0>:f       {Compacted}
        mov (8|M0)               r8.0<1>:f     r6.0<1;1,0>:ud                   {Compacted}
        and (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    15:w               {Compacted,I@5}
        mov (8|M0)               r28.0<1>:f    r19.0<1;1,0>:ud                  {Compacted}
        mad (8|M0)               r119.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r12.0<1>:f       {F@7}
        sync.nop                             null                             {Compacted,$1.dst}
        mul (8|M0)               acc3.0<1>:f   r64.0<1;1,0>:f    r16.3<0;1,0>:f   {Compacted,F@7}
        mov (8|M0)               r40.0<1>:f    r18.0<1;1,0>:ud                  {Compacted,I@5}
        shr (8|M0)               r21.0<1>:ud   r46.0<1;1,0>:ud   4:w              
        mad (8|M0)               r118.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r25.0<1>:f      
        and (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     15:w               {Compacted,I@4}
        shr (8|M0)               r22.0<1>:ud   r48.0<1;1,0>:ud   28:w              
        shr (8|M0)               r10.0<1>:ud   r47.0<1;1,0>:ud   12:w               {F@7}
        add (8|M0)               r20.0<1>:f    r50.0<1;1,0>:f    acc2.0<1;1,0>:f 
        mov (8|M0)               r24.0<1>:f    r15.0<1;1,0>:ud                  {Compacted}
        shr (8|M0)               r6.0<1>:ud    r48.0<1;1,0>:ud   20:w               {F@7}
        mad (8|M0)               acc2.0<1>:f   r7.0<1;0>:f       r88.0<1;0>:f      r9.4<0>:f        {Compacted}
        mad (8|M0)               r26.0<1>:f    r30.0<1;0>:f      r33.0<1;0>:f      r13.5<0>:f       {Compacted}
        mad (8|M0)               r34.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r8.0<1>:f       
        mov (8|M0)               r12.0<1>:f    r5.0<1;1,0>:ud                   {Compacted,I@7}
        mad (8|M0)               r32.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r28.0<1>:f       {F@7}
        mad (8|M0)               r18.0<1>:f    r23.0<1;0>:f      r70.0<1;0>:f      r13.0<0>:f       {Compacted}
        mad (8|M0)               r27.0<1>:f    acc3.0<1;0>:f     r119.0<1;0>:f     r16.2<0>:f       {Compacted}
        mad (8|M0)               r116.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r40.0<1>:f       {F@7}
        and (8|M0)               r21.0<1>:d    r21.0<1;1,0>:d    15:w               {Compacted,I@5}
        mov (8|M0)               r25.0<1>:f    r14.0<1;1,0>:ud                  {Compacted}
        and (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    15:w               {Compacted,I@3}
        shr (8|M0)               r15.0<1>:ud   r47.0<1;1,0>:ud   4:w               {F@7}
        mad (8|M0)               r106.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r24.0<1>:f      
        mov (8|M0)               r9.0<1>:f     r4.0<1;1,0>:ud                   {Compacted}
        shr (8|M0)               r7.0<1>:ud    r48.0<1;1,0>:ud   12:w               {F@7}
        and (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     15:w               {Compacted,I@5}
        mov (8|M0)               r8.0<1>:f     r22.0<1;1,0>:ud                  {Compacted}
        add (8|M0)               r5.0<1>:f     r20.0<1;1,0>:f    acc2.0<1;1,0>:f 
        mul (8|M0)               r14.0<1>:f    r118.0<1;1,0>:f   r16.7<0;1,0>:f   {Compacted}
        mad (8|M0)               r105.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r12.0<1>:f       {F@7}
        mov (8|M0)               r28.0<1>:f    r21.0<1;1,0>:ud                  {Compacted,I@5}
        mad (8|M0)               r100.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r25.0<1>:f       {F@7}
        and (8|M0)               r15.0<1>:d    r15.0<1;1,0>:d    15:w               {Compacted,I@3}
        mov (8|M0)               r24.0<1>:f    r10.0<1;1,0>:ud                  {Compacted}
        shr (8|M0)               r4.0<1>:ud    r48.0<1;1,0>:ud   4:w               {F@7}
        mul (8|M0)               r30.0<1>:f    r106.0<1;1,0>:f   r17.3<0;1,0>:f   {Compacted,$2.dst}
        mad (8|M0)               r99.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r9.0<1>:f       
        and (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     15:w               {Compacted,I@4}
        mad (8|M0)               r22.0<1>:f    r27.0<1;0>:f      r32.0<1;0>:f      r16.1<0>:f       {Compacted}
        mov (8|M0)               r20.0<1>:f    r6.0<1;1,0>:ud                   {Compacted,I@4}
        mad (8|M0)               r85.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r8.0<1>:f        {F@7}
        mad (8|M0)               r19.0<1>:f    r26.0<1;0>:f      r34.0<1;0>:f      r13.4<0>:f       {Compacted}
        add (8|M0)               r18.0<1>:f    r5.0<1;1,0>:f     r18.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r23.0<1>:f    r14.0<1;0>:f      r116.0<1;0>:f     r16.6<0>:f       {Compacted}
        mad (8|M0)               r84.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r28.0<1>:f       {F@7}
        mov (8|M0)               r12.0<1>:f    r15.0<1;1,0>:ud                  {Compacted,I@3}
        mad (8|M0)               r63.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r24.0<1>:f       {F@7}
        and (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     15:w               {Compacted,I@2}
        mov (8|M0)               r9.0<1>:f     r7.0<1;1,0>:ud                   {Compacted,I@2}
        mad (8|M0)               r62.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r20.0<1>:f       {F@7}
        mul (8|M0)               r26.0<1>:f    r85.0<1;1,0>:f    r17.7<0;1,0>:f   {Compacted,F@7}
        mad (8|M0)               r5.0<1>:f     r22.0<1;0>:f      r105.0<1;0>:f     r16.0<0>:f       {Compacted}
        add (8|M0)               r6.0<1>:f     r18.0<1;1,0>:f    r19.0<1;1,0>:f   {Compacted,F@7}
        mad (8|M0)               acc2.0<1>:f   r30.0<1;0>:f      r99.0<1;0>:f      r17.2<0>:f       {Compacted}
        mad (8|M0)               r10.0<1>:f    r23.0<1;0>:f      r100.0<1;0>:f     r16.5<0>:f       {Compacted,F@7}
        mad (8|M0)               r61.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r12.0<1>:f       {F@7}
        mov (8|M0)               r8.0<1>:f     r4.0<1;1,0>:ud                   {Compacted,I@1}
        mad (8|M0)               r59.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r9.0<1>:f        {F@7}
        mad (8|M0)               r15.0<1>:f    r26.0<1;0>:f      r62.0<1;0>:f      r17.6<0>:f       {Compacted,F@7}
        add (8|M0)               r5.0<1>:f     r6.0<1;1,0>:f     r5.0<1;1,0>:f    {Compacted,F@7}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r63.0<1;0>:f      r17.1<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r10.0<1;0>:f      r84.0<1;0>:f      r16.4<0>:f       {Compacted,F@7}
(W)     mov (1|M0)               f1.0<1>:uw    r35.14<0;1,0>:uw                
        mad (8|M0)               r60.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r8.0<1>:f        {F@6}
        mad (8|M0)               acc0.0<1>:f   r15.0<1;0>:f      r59.0<1;0>:f      r17.5<0>:f       {Compacted,F@5}
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r61.0<1;0>:f      r17.0<0>:f       {Compacted}
        add (8|M0)               acc2.0<1>:f   r5.0<1;1,0>:f     acc3.0<1;1,0>:f  {F@6}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r60.0<1;0>:f      r17.4<0>:f       {Compacted,F@4}
        add (8|M0)               acc1.0<1>:f   acc2.0<1;1,0>:f   acc1.0<1;1,0>:f 
        add (8|M0)               r50.0<1>:f    acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
(~f1.0) goto (8|M0)                          L13168                  L13168                
// Token c = 1 (count > 1): the same weights with in[1]'s x.
L11144:
(W)     addc (1|M0)              r3.0<1>:ud    r72.0<0;1,0>:ud   r37.1<0;1,0>:ud  {AccWrEn,A@1}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:d     r3.0<0;1,0>:d                    {I@2}
(W)     add3 (1|M0)              r2.5<1>:ud    r4.0<0;0>:ud      r38.6<0;0>:ud     r37.0<0>:ud      {I@2}
(W)     addc (1|M0)              r5.0<1>:ud    r3.0<0;1,0>:ud    0x20:ud              {AccWrEn}
(W)     mov (1|M0)               r6.1<2>:d     r2.5<0;1,0>:d                    {I@2}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
// send: load.ugm.d32x8t: eight x values of the sub-block, the same for every lane.
(W)     send.ugm (1|M0)          r8       r6      null:0  0x0            0x0210C580           {A@2,$3} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     mov (1|M0)               r10.0<2>:d    r5.0<0;1,0>:d                   
(W)     addc (1|M0)              r9.0<1>:ud    r3.0<0;1,0>:ud    0x40:ud              {AccWrEn}
(W)     add (1|M0)               r10.1<2>:ud   r7.0<0;1,0>:ud    r2.5<0;1,0>:ud   {I@3}
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
// send: load.ugm.d32x8t: eight x values of the sub-block, the same for every lane.
(W)     send.ugm (1|M0)          r12      r10     null:0  0x0            0x0210C580           {A@2,$8} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     mov (1|M0)               r14.0<2>:d    r9.0<0;1,0>:d                   
(W)     addc (1|M0)              r4.0<1>:ud    r3.0<0;1,0>:ud    0x60:ud              {AccWrEn}
(W)     add (1|M0)               r14.1<2>:ud   r11.0<0;1,0>:ud   r2.5<0;1,0>:ud   {I@3}
(W)     mov (1|M0)               r15.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
// send: load.ugm.d32x8t: eight x values of the sub-block, the same for every lane.
(W)     send.ugm (1|M0)          r13      r14     null:0  0x0            0x0210C580           {A@2,$9} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     mov (1|M0)               r16.0<2>:d    r4.0<0;1,0>:d                   
(W)     add (1|M0)               r16.1<2>:ud   r15.0<0;1,0>:ud   r2.5<0;1,0>:ud   {I@2}
// send: load.ugm.d32x8t: eight x values of the sub-block, the same for every lane.
(W)     send.ugm (1|M0)          r17      r16     null:0  0x0            0x0210C580           {A@1,$10} // wr:1+0, rd:1; load.ugm.d32x8t.a64
        mul (8|M0)               acc0.0<1>:f   r89.0<1;1,0>:f    r8.3<0;1,0>:f    {Compacted,$3.dst}
        mul (8|M0)               acc1.0<1>:f   r71.0<1;1,0>:f    r8.7<0;1,0>:f    {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r90.0<1;0>:f      r8.2<0>:f        {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r86.0<1;0>:f      r8.6<0>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r91.0<1;0>:f      r8.1<0>:f        {Compacted}
        mul (8|M0)               acc2.0<1>:f   r67.0<1;1,0>:f    r12.3<0;1,0>:f   {Compacted,$8.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r87.0<1;0>:f      r8.5<0>:f        {Compacted}
        mul (8|M0)               acc3.0<1>:f   r65.0<1;1,0>:f    r12.7<0;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r92.0<1;0>:f      r8.0<0>:f        {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r68.0<1;0>:f      r12.2<0>:f       {Compacted}
        mad (8|M0)               r4.0<1>:f     acc1.0<1;0>:f     r88.0<1;0>:f      r8.4<0>:f        {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r66.0<1;0>:f      r12.6<0>:f       {Compacted}
        add (8|M0)               acc0.0<1>:f   r53.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mul (8|M0)               acc1.0<1>:f   r64.0<1;1,0>:f    r13.3<0;1,0>:f   {Compacted,$9.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r69.0<1;0>:f      r12.1<0>:f       {Compacted}
        mul (8|M0)               r10.0<1>:f    r118.0<1;1,0>:f   r13.7<0;1,0>:f   {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r33.0<1;0>:f      r12.5<0>:f       {Compacted}
        add (8|M0)               r5.0<1>:f     acc0.0<1;1,0>:f   r4.0<1;1,0>:f    {Compacted,F@7}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r119.0<1;0>:f     r13.2<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r70.0<1;0>:f      r12.0<0>:f       {Compacted}
        mul (8|M0)               acc0.0<1>:f   r106.0<1;1,0>:f   r17.3<0;1,0>:f   {Compacted,$10.dst}
        mad (8|M0)               r22.0<1>:f    r10.0<1;0>:f      r116.0<1;0>:f     r13.6<0>:f       {Compacted,F@6}
        mad (8|M0)               r9.0<1>:f     acc3.0<1;0>:f     r34.0<1;0>:f      r12.4<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r32.0<1;0>:f      r13.1<0>:f       {Compacted}
        add (8|M0)               acc2.0<1>:f   r5.0<1;1,0>:f     acc2.0<1;1,0>:f  {F@7}
        mul (8|M0)               acc3.0<1>:f   r85.0<1;1,0>:f    r17.7<0;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r99.0<1;0>:f      r17.2<0>:f       {Compacted}
        mad (8|M0)               r3.0<1>:f     r22.0<1;0>:f      r100.0<1;0>:f     r13.5<0>:f       {Compacted,F@6}
        mad (8|M0)               r14.0<1>:f    acc1.0<1;0>:f     r105.0<1;0>:f     r13.0<0>:f       {Compacted}
        add (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted,F@7}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r62.0<1;0>:f      r17.6<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r63.0<1;0>:f      r17.1<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   r3.0<1;0>:f       r84.0<1;0>:f      r13.4<0>:f       {Compacted,F@5}
        add (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted,F@5}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r59.0<1;0>:f      r17.5<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r61.0<1;0>:f      r17.0<0>:f       {Compacted}
        add (8|M0)               acc1.0<1>:f   acc2.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     r60.0<1;0>:f      r17.4<0>:f       {Compacted}
        add (8|M0)               acc0.0<1>:f   acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        add (8|M0)               r53.0<1>:f    acc0.0<1;1,0>:f   acc2.0<1;1,0>:f 
(~f0.1) goto (8|M0)                          L13168                  L13168                
// Token c = 2 (count > 2): the same weights with in[2]'s x.
L11824:
(W)     addc (1|M0)              r3.0<1>:ud    r72.0<0;1,0>:ud   r36.7<0;1,0>:ud  {AccWrEn,A@1}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:d     r3.0<0;1,0>:d                    {I@2}
(W)     add3 (1|M0)              r2.5<1>:ud    r4.0<0;0>:ud      r38.6<0;0>:ud     r36.6<0>:ud      {I@2}
(W)     addc (1|M0)              r5.0<1>:ud    r3.0<0;1,0>:ud    0x20:ud              {AccWrEn}
(W)     mov (1|M0)               r6.1<2>:d     r2.5<0;1,0>:d                    {I@2}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
// send: load.ugm.d32x8t: eight x values of the sub-block, the same for every lane.
(W)     send.ugm (1|M0)          r8       r6      null:0  0x0            0x0210C580           {A@2,$11} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     mov (1|M0)               r10.0<2>:d    r5.0<0;1,0>:d                   
(W)     addc (1|M0)              r9.0<1>:ud    r3.0<0;1,0>:ud    0x40:ud              {AccWrEn}
(W)     add (1|M0)               r10.1<2>:ud   r7.0<0;1,0>:ud    r2.5<0;1,0>:ud   {I@3}
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
// send: load.ugm.d32x8t: eight x values of the sub-block, the same for every lane.
(W)     send.ugm (1|M0)          r12      r10     null:0  0x0            0x0210C580           {A@2,$12} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     mov (1|M0)               r14.0<2>:d    r9.0<0;1,0>:d                   
(W)     addc (1|M0)              r4.0<1>:ud    r3.0<0;1,0>:ud    0x60:ud              {AccWrEn}
(W)     add (1|M0)               r14.1<2>:ud   r11.0<0;1,0>:ud   r2.5<0;1,0>:ud   {I@3}
(W)     mov (1|M0)               r15.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
// send: load.ugm.d32x8t: eight x values of the sub-block, the same for every lane.
(W)     send.ugm (1|M0)          r13      r14     null:0  0x0            0x0210C580           {A@2,$13} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     mov (1|M0)               r16.0<2>:d    r4.0<0;1,0>:d                   
(W)     add (1|M0)               r16.1<2>:ud   r15.0<0;1,0>:ud   r2.5<0;1,0>:ud   {I@2}
// send: load.ugm.d32x8t: eight x values of the sub-block, the same for every lane.
(W)     send.ugm (1|M0)          r17      r16     null:0  0x0            0x0210C580           {A@1,$14} // wr:1+0, rd:1; load.ugm.d32x8t.a64
        mul (8|M0)               acc0.0<1>:f   r89.0<1;1,0>:f    r8.3<0;1,0>:f    {Compacted,$11.dst}
        mul (8|M0)               acc1.0<1>:f   r71.0<1;1,0>:f    r8.7<0;1,0>:f    {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r90.0<1;0>:f      r8.2<0>:f        {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r86.0<1;0>:f      r8.6<0>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r91.0<1;0>:f      r8.1<0>:f        {Compacted}
        mul (8|M0)               acc2.0<1>:f   r67.0<1;1,0>:f    r12.3<0;1,0>:f   {Compacted,$12.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r87.0<1;0>:f      r8.5<0>:f        {Compacted}
        mul (8|M0)               acc3.0<1>:f   r65.0<1;1,0>:f    r12.7<0;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r92.0<1;0>:f      r8.0<0>:f        {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r68.0<1;0>:f      r12.2<0>:f       {Compacted}
        mad (8|M0)               r4.0<1>:f     acc1.0<1;0>:f     r88.0<1;0>:f      r8.4<0>:f        {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r66.0<1;0>:f      r12.6<0>:f       {Compacted}
        add (8|M0)               acc0.0<1>:f   r52.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mul (8|M0)               acc1.0<1>:f   r64.0<1;1,0>:f    r13.3<0;1,0>:f   {Compacted,$13.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r69.0<1;0>:f      r12.1<0>:f       {Compacted}
        mul (8|M0)               r10.0<1>:f    r118.0<1;1,0>:f   r13.7<0;1,0>:f   {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r33.0<1;0>:f      r12.5<0>:f       {Compacted}
        add (8|M0)               r5.0<1>:f     acc0.0<1;1,0>:f   r4.0<1;1,0>:f    {Compacted,F@7}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r119.0<1;0>:f     r13.2<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r70.0<1;0>:f      r12.0<0>:f       {Compacted}
        mul (8|M0)               acc0.0<1>:f   r106.0<1;1,0>:f   r17.3<0;1,0>:f   {Compacted,$14.dst}
        mad (8|M0)               r22.0<1>:f    r10.0<1;0>:f      r116.0<1;0>:f     r13.6<0>:f       {Compacted,F@6}
        mad (8|M0)               r9.0<1>:f     acc3.0<1;0>:f     r34.0<1;0>:f      r12.4<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r32.0<1;0>:f      r13.1<0>:f       {Compacted}
        add (8|M0)               acc2.0<1>:f   r5.0<1;1,0>:f     acc2.0<1;1,0>:f  {F@7}
        mul (8|M0)               acc3.0<1>:f   r85.0<1;1,0>:f    r17.7<0;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r99.0<1;0>:f      r17.2<0>:f       {Compacted}
        mad (8|M0)               r3.0<1>:f     r22.0<1;0>:f      r100.0<1;0>:f     r13.5<0>:f       {Compacted,F@6}
        mad (8|M0)               r14.0<1>:f    acc1.0<1;0>:f     r105.0<1;0>:f     r13.0<0>:f       {Compacted}
        add (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted,F@7}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r62.0<1;0>:f      r17.6<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r63.0<1;0>:f      r17.1<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   r3.0<1;0>:f       r84.0<1;0>:f      r13.4<0>:f       {Compacted,F@5}
        add (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted,F@5}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r59.0<1;0>:f      r17.5<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r61.0<1;0>:f      r17.0<0>:f       {Compacted}
        add (8|M0)               acc1.0<1>:f   acc2.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     r60.0<1;0>:f      r17.4<0>:f       {Compacted}
        add (8|M0)               acc0.0<1>:f   acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        add (8|M0)               r52.0<1>:f    acc0.0<1;1,0>:f   acc2.0<1;1,0>:f 
(~f0.0) goto (8|M0)                          L13168                  L13168                
// Token c = 3 (count > 3): the same weights with in[3]'s x.
L12504:
(W)     addc (1|M0)              r3.0<1>:ud    r72.0<0;1,0>:ud   r38.5<0;1,0>:ud  {AccWrEn,A@1}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:d     r3.0<0;1,0>:d                    {I@2}
(W)     add3 (1|M0)              r2.5<1>:ud    r4.0<0;0>:ud      r38.6<0;0>:ud     r38.4<0>:ud      {I@2}
(W)     addc (1|M0)              r5.0<1>:ud    r3.0<0;1,0>:ud    0x20:ud              {AccWrEn}
(W)     mov (1|M0)               r6.1<2>:d     r2.5<0;1,0>:d                    {I@2}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
// send: load.ugm.d32x8t: eight x values of the sub-block, the same for every lane.
(W)     send.ugm (1|M0)          r8       r6      null:0  0x0            0x0210C580           {A@2,$15} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     mov (1|M0)               r10.0<2>:d    r5.0<0;1,0>:d                   
(W)     addc (1|M0)              r9.0<1>:ud    r3.0<0;1,0>:ud    0x40:ud              {AccWrEn}
(W)     add (1|M0)               r10.1<2>:ud   r7.0<0;1,0>:ud    r2.5<0;1,0>:ud   {I@3}
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
// send: load.ugm.d32x8t: eight x values of the sub-block, the same for every lane.
(W)     send.ugm (1|M0)          r12      r10     null:0  0x0            0x0210C580           {A@2,$0} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     mov (1|M0)               r14.0<2>:d    r9.0<0;1,0>:d                   
(W)     addc (1|M0)              r4.0<1>:ud    r3.0<0;1,0>:ud    0x60:ud              {AccWrEn}
(W)     add (1|M0)               r14.1<2>:ud   r11.0<0;1,0>:ud   r2.5<0;1,0>:ud   {I@3}
(W)     mov (1|M0)               r15.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
// send: load.ugm.d32x8t: eight x values of the sub-block, the same for every lane.
(W)     send.ugm (1|M0)          r13      r14     null:0  0x0            0x0210C580           {A@2,$1} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     mov (1|M0)               r16.0<2>:d    r4.0<0;1,0>:d                   
(W)     add (1|M0)               r16.1<2>:ud   r15.0<0;1,0>:ud   r2.5<0;1,0>:ud   {I@2}
// send: load.ugm.d32x8t: eight x values of the sub-block, the same for every lane.
(W)     send.ugm (1|M0)          r17      r16     null:0  0x0            0x0210C580           {A@1,$2} // wr:1+0, rd:1; load.ugm.d32x8t.a64
        mul (8|M0)               acc0.0<1>:f   r89.0<1;1,0>:f    r8.3<0;1,0>:f    {Compacted,$15.dst}
        mul (8|M0)               acc1.0<1>:f   r71.0<1;1,0>:f    r8.7<0;1,0>:f    {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r90.0<1;0>:f      r8.2<0>:f        {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r86.0<1;0>:f      r8.6<0>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r91.0<1;0>:f      r8.1<0>:f        {Compacted}
        mul (8|M0)               acc2.0<1>:f   r67.0<1;1,0>:f    r12.3<0;1,0>:f   {Compacted,$0.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r87.0<1;0>:f      r8.5<0>:f        {Compacted}
        mul (8|M0)               acc3.0<1>:f   r65.0<1;1,0>:f    r12.7<0;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r92.0<1;0>:f      r8.0<0>:f        {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r68.0<1;0>:f      r12.2<0>:f       {Compacted}
        mad (8|M0)               r4.0<1>:f     acc1.0<1;0>:f     r88.0<1;0>:f      r8.4<0>:f        {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r66.0<1;0>:f      r12.6<0>:f       {Compacted}
        add (8|M0)               acc0.0<1>:f   r51.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mul (8|M0)               acc1.0<1>:f   r64.0<1;1,0>:f    r13.3<0;1,0>:f   {Compacted,$1.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r69.0<1;0>:f      r12.1<0>:f       {Compacted}
        mul (8|M0)               r10.0<1>:f    r118.0<1;1,0>:f   r13.7<0;1,0>:f   {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r33.0<1;0>:f      r12.5<0>:f       {Compacted}
        add (8|M0)               r5.0<1>:f     acc0.0<1;1,0>:f   r4.0<1;1,0>:f    {Compacted,F@7}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r119.0<1;0>:f     r13.2<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r70.0<1;0>:f      r12.0<0>:f       {Compacted}
        mul (8|M0)               acc0.0<1>:f   r106.0<1;1,0>:f   r17.3<0;1,0>:f   {Compacted,$2.dst}
        mad (8|M0)               r22.0<1>:f    r10.0<1;0>:f      r116.0<1;0>:f     r13.6<0>:f       {Compacted,F@6}
        mad (8|M0)               r9.0<1>:f     acc3.0<1;0>:f     r34.0<1;0>:f      r12.4<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r32.0<1;0>:f      r13.1<0>:f       {Compacted}
        add (8|M0)               acc2.0<1>:f   r5.0<1;1,0>:f     acc2.0<1;1,0>:f  {F@7}
        mul (8|M0)               acc3.0<1>:f   r85.0<1;1,0>:f    r17.7<0;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r99.0<1;0>:f      r17.2<0>:f       {Compacted}
        mad (8|M0)               r3.0<1>:f     r22.0<1;0>:f      r100.0<1;0>:f     r13.5<0>:f       {Compacted,F@6}
        mad (8|M0)               r14.0<1>:f    acc1.0<1;0>:f     r105.0<1;0>:f     r13.0<0>:f       {Compacted}
        add (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted,F@7}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r62.0<1;0>:f      r17.6<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r63.0<1;0>:f      r17.1<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   r3.0<1;0>:f       r84.0<1;0>:f      r13.4<0>:f       {Compacted,F@5}
        add (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted,F@5}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r59.0<1;0>:f      r17.5<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r61.0<1;0>:f      r17.0<0>:f       {Compacted}
        add (8|M0)               acc1.0<1>:f   acc2.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     r60.0<1;0>:f      r17.4<0>:f       {Compacted}
        add (8|M0)               acc0.0<1>:f   acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        add (8|M0)               r51.0<1>:f    acc0.0<1;1,0>:f   acc2.0<1;1,0>:f 
L13168:
        join (8|M0)                          L13248                                
// pair++ while pair < 3.
L13184:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r37.5<0;1,0>:ud   0x3:uw             
(~f1.1) goto (8|M0)                          L13248                  L13248                
L13216:
(W)     add (1|M0)               r37.5<1>:d    r37.5<0;1,0>:d    1:w              
(W)     jmpi                                 L3632                                
L13248:
        join (8|M0)                          L13376                                
// Next block: block += 1152; b++ while b < k / 256.
L13264:
(W)     add (1|M0)               r38.3<1>:d    r38.3<0;1,0>:d    1:w               {Compacted}
(W)     addc (1|M0)              r2.0<1>:ud    r38.2<0;1,0>:ud   0x480:ud              {AccWrEn,A@1}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r38.3<0;1,0>:ud   r35.6<0;1,0>:ud  {I@2}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r36.5<1>:ud   r3.0<0;1,0>:ud    r36.5<0;1,0>:ud  {I@1}
(~f1.0) goto (8|M0)                          L13376                  L13376                
L13344:
(W)     mov (1|M0)               r38.2<1>:d    r2.0<0;1,0>:d                   
(W)     jmpi                                 L2992                                
L13376:
        join (8|M0)                          L14304                                
// Epilogue: for c < count, y[in[c] * n + first + lane] = sum[c].
L13392:
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r35.5<0;1,0>:d    0:w              
(f0.0)  goto (8|M0)                          L14304                  L14304                
L13424:
        mov (8|M0)               r3.0<1>:d     r35.0<1;1,0>:uw                 
(W)     mov (1|M0)               r2.5<1>:d     r36.0<0;1,0>:d                  
        addc (8|M0)              r4.0<1>:ud    r35.4<0;1,0>:ud   r3.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r35.5<0;1,0>:d    1:w              
        sync.nop                             null                             {Compacted,$6.src}
        shl (8|M0)               r5.0<1>:d     r4.0<1;1,0>:d     2:w               {Compacted,I@2}
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   2:w              
        shr (8|M0)               r4.0<1>:ud    r4.0<1;1,0>:ud    30:w              
        addc (8|M0)              r98.0<1>:ud   r5.0<1;1,0>:ud    r1.6<0;1,0>:ud   {AccWrEn,Compacted,I@3}
        or (8|M0)                r6.0<1>:d     r6.0<1;1,0>:d     r4.0<1;1,0>:d    {Compacted,I@2}
        add3 (8|M0)              r97.0<1>:ud   acc0.0<1;0>:ud    r6.0<1;0>:ud      r1.7<0>:ud       {I@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.5<0;1,0>:ud    r2.2<0;1,0>:uw  
(W)     mach (1|M0)              r8.0<1>:ud    r2.5<0;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn,$7.src}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r3.1<1>:d     r8.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r9.0<1>:d     r7.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r3.0<1>:ud    r7.0<0;1,0>:ud    30:w              
        addc (8|M0)              r10.0<1>:ud   r98.0<1;1,0>:ud   r9.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r9.1<1>:d     r3.1<0;1,0>:d     r3.0<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r4.1<2>:ud    r11.0<1;0>:ud     r97.0<1;0>:ud     r9.1<0>:ud       {I@1}
        mov (8|M0)               r4.0<2>:d     r10.0<1;1,0>:d                  
// send: store.ugm.d32: y row in[0].
        send.ugm (8|M0)          null     r4      r50:1   0x0            0x04000584           {A@1,$3} // wr:2+1, rd:0; store.ugm.d32.a64
(f1.1)  goto (8|M0)                          L14304                  L14304                
L13720:
(W)     mov (1|M0)               r2.5<1>:d     r36.1<0;1,0>:d                  
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r35.5<0;1,0>:ud   0x2:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.5<0;1,0>:ud    r2.2<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.5<0;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn,$3.src}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r98.0<1;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r8.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r10.1<2>:ud   r7.0<1;0>:ud      r97.0<1;0>:ud     r8.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r6.0<1;1,0>:d                   
// send: store.ugm.d32: y row in[1].
        send.ugm (8|M0)          null     r10     r53:1   0x0            0x04000584           {A@1,$8} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.0) goto (8|M0)                          L14304                  L14304                
L13920:
(W)     mov (1|M0)               r2.5<1>:d     r36.2<0;1,0>:d                  
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r35.5<0;1,0>:d    3:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.5<0;1,0>:ud    r2.2<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.5<0;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r98.0<1;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r8.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$8.src}
        add3 (8|M0)              r10.1<2>:ud   r7.0<1;0>:ud      r97.0<1;0>:ud     r8.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r6.0<1;1,0>:d                   
// send: store.ugm.d32: y row in[2].
        send.ugm (8|M0)          null     r10     r52:1   0x0            0x04000584           {A@1,$9} // wr:2+1, rd:0; store.ugm.d32.a64
(f0.1)  goto (8|M0)                          L14304                  L14304                
L14128:
(W)     mov (1|M0)               r2.5<1>:d     r36.3<0;1,0>:d                  
(W)     mul (1|M0)               acc0.0<1>:ud  r2.5<0;1,0>:ud    r2.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.5<0;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r98.0<1;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r8.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$9.src}
        add3 (8|M0)              r10.1<2>:ud   r7.0<1;0>:ud      r97.0<1;0>:ud     r8.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r6.0<1;1,0>:d                   
// send: store.ugm.d32: y row in[3].
        send.ugm (8|M0)          null     r10     r51:1   0x0            0x04000584           {A@1,$10} // wr:2+1, rd:0; store.ugm.d32.a64
L14304:
        join (8|M0)                          L14320                                
// Exit: the thread ends.
L14320:
(W)     mov (8|M0)               r127.0<1>:f   r49.0<1;1,0>:f                   {Compacted}
// send: end of thread.
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L14344:
(W)     mov (16|M0)              null<1>:ud    0x3610435F:ud                             
(W)     mov (16|M0)              null<1>:ud    0x8AC1413:ud                             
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
        illegal                
