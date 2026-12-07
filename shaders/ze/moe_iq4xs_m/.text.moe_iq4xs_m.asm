// moe_iq4xs_m(x, gate, up, routes, act, k, n, used, m): moe_iq4xs over m <= 2 tokens (the verify trunk). Group y
// is token t = y / used's slot y % used; an expert both tokens route to is computed for both by token 0's group
// from one read of its weights (token 1's group for it leaves). Per token the arithmetic is moe_iq4xs's in its
// order, so the results are bit-identical to it. Native SIMD8, 16 subgroups of 8: eight rows per subgroup,
// lane = row; the weights are interleaved in groups of eight rows (see moe_iq4xs). Grid (n / 128, m * used).
// Baseline ../moe_iq4xs_m.cl.
// Registers: r4.0:1 x, r4.2:3 gate, r4.4:5 up, r4.6:7 routes, r5.0:1 act, r5.2 k, r5.3 n, r5.4 used, r5.5 m;
// r61.2 = first row, r84.5 = t, r84.4 = slot, r69 = the expert, r67.4 = partner slot; r85.5 / r85.4 = the gate
// / up group block, r68.7 = block b, r69.7 = sub-block j; r72 / r76 = token t's gate / up sums, r73 / r77 = the
// partner's.
L0:
// Prologue block reads: local ids, then the arguments.
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     and (1|M0)               r127.0<1>:uw  r0.4<0;1,0>:uw    0xFF:uw             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x20:ud              {I@2}
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     mad (1|M0)               r127.2<1>:ud  r127.2<0;0>:ud    r127.0<0;0>:uw    0x60:uw              {I@1}
(W)     mov (8|M0)               r4.0<1>:ud    r1.0<1;1,0>:ud                  
// send: the per-thread payload (local ids).
(W)     send.dc0 (8|M0)          r1       r127    null:0  0x0            0x022843FD           {A@1,$0} // wr:1h+0, rd:2; oword aligned block read x4
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x40:uw              {$0.src}
// send: the kernel arguments.
(W)     send.dc0 (8|M0)          r3       r127    null:0  0x0            0x021842FD           {A@1,$1} // wr:1h+0, rd:1; oword aligned block read x2
        nop                    
        nop                    
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                              {$1.src}
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
// send: the remaining arguments.
(W)     send.dc0 (8|M0)          r5       r127    null:0  0x0            0x021842FD           {A@1,$2} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r57.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
// Work-items 0..255 of the table (two per work-item): pairs[e] = (codebook[e & 15], codebook[e >> 4]) as FP16.
        cmp (8|M0)    (lt)f0.0   null<1>:uw    r1.0<1;1,0>:uw    0x100:uw              {A@1}
(W)     mov (1|M0)               r61.0<1>:d    r57.1<0;1,0>:d                   {I@3}
(W)     mov (1|M0)               r61.1<1>:d    r57.6<0;1,0>:d                  
(~f0.0) goto (8|M0)                          L1064                  L1064                
L368:
        and (8|M0)               r2.0<1>:w     r1.0<1;1,0>:w     15:w              
(W)     mov (1|M0)               r2.4<1>:f     5.310016e-16:f                              
        cmp (8|M0)    (lt)f0.1   null<1>:uw    r2.0<1;1,0>:uw    0xC:uw              {I@1}
        cmp (8|M0)    (lt)f1.1   null<1>:uw    r2.0<1;1,0>:uw    0x8:uw             
        cmp (8|M0)    (lt)f1.0   null<1>:uw    r2.0<1;1,0>:uw    0x4:uw             
        shr (8|M0)               r6.0<1>:uw    r1.0<1;1,0>:uw    1:w              
(W)     mov (1|M0)               r5.12<1>:hf   0x18:hf                              {$2.dst}
(f0.1)  sel (8|M0)               r7.0<1>:d     r2.4<0;1,0>:d     1901675829:d               {F@2}
(f1.1)  mov (8|M0)               r7.0<1>:f     0xF6EADDCF:f                               {I@1}
        cmp (8|M0)    (lt)f0.1   null<1>:uw    r1.0<1;1,0>:uw    0xC0:uw             
(f1.0)  mov (8|M0)               r7.0<1>:f     0xBFAD9881:f                              
        cmp (8|M0)    (lt)f1.1   null<1>:uw    r1.0<1;1,0>:uw    0x80:uw              {F@2}
        cmp (8|M0)    (lt)f1.0   null<1>:uw    r1.0<1;1,0>:uw    0x40:uw              {F@1}
        shl (8|M0)               r3.0<1>:w     r1.0<1;1,0>:w     3:w               {$1.dst}
        bfn.0x78 (8|M0)          r11.0<1>:uw   r6.0<1;0>:uw      r5.12<0;0>:w      24:w               // (~s0|~s1)^~s2
(f0.1)  sel (8|M0)               r10.0<1>:d    r2.4<0;1,0>:d     1901675829:d              
        bfn.0x78 (8|M0)          r8.0<1>:uw    r3.0<1;0>:uw      r5.12<0;0>:w      24:w               {I@3} // (~s0|~s1)^~s2
(f1.1)  mov (8|M0)               r10.0<1>:f    0xF6EADDCF:f                               {I@2}
        mov (8|M0)               r64.0<1>:d    r11.0<1;1,0>:uw                 
(f1.0)  mov (8|M0)               r10.0<1>:f    0xBFAD9881:f                              
        shl (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     r8.0<1;1,0>:uw   {I@2}
        shl (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    r64.0<1;1,0>:d   {Compacted,A@1}
        asr (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     24:w               {Compacted,I@2}
        asr (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    24:w               {Compacted,I@2}
        mov (8|M0)               r9.0<1>:f     r7.0<1;1,0>:d                    {Compacted,I@2}
        mov (8|M0)               r3.0<1>:f     r10.0<1;1,0>:d                   {Compacted,I@1}
        shl (8|M0)               r67.0<1>:w    r1.0<1;1,0>:w     2:w              
        mov (8|M0)               r65.0<1>:hf   r9.0<1;1,0>:f                    {F@2}
        mov (8|M0)               r7.0<2>:hf    r3.0<1;1,0>:f                    {F@2}
        mov (8|M0)               r12.0<1>:ud   r67.0<1;1,0>:uw                  {I@1}
        mov (8|M0)               r2.1<2>:uw    r7.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r2.0<2>:uw    r65.0<1;1,0>:uw                 
        mov (8|M0)               r8.8<1>:hf    r65.8<1;1,0>:hf                 
// send: store pairs[e] to SLM.
        send.slm (8|M0)          null     r12     r2:1    0x0            0x02000504           {A@1,$3} // wr:1+1, rd:0; store.slm.d32.a32
(~f1.1) goto (8|M0)                          L1064                  L1064                
L888:
(W)     mov (1|M0)               r2.0<1>:f     5.310016e-16:f                               {$3.src}
        or (8|M0)                r7.0<1>:w     r67.0<1;1,0>:w    512:w              
(f1.0)  sel (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     1901675829:d               {F@1}
        mov (8|M0)               r9.0<2>:uw    r65.0<1;1,0>:uw                 
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   r64.0<1;1,0>:d  
        mov (8|M0)               r8.0<1>:ud    r7.0<1;1,0>:uw                   {I@4}
        shr (8|M0)               r3.0<1>:ud    r3.0<1;1,0>:ud    24:w               {I@2}
        mov (8|M0)               r6.0<2>:hf    r3.0<1;1,0>:ud                   {I@1}
        mov (8|M0)               r65.8<1>:uw   r6.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r9.1<2>:uw    r65.8<1;1,0>:uw                  {I@1}
// send: store pairs[e + 128] to SLM.
        send.slm (8|M0)          null     r8      r9:1    0x0            0x02000504           {A@1,$4} // wr:1+1, rd:0; store.slm.d32.a32
L1064:
        join (8|M0)                          L1080                                
L1080:
        sync.nop                             null                             {Compacted,$3.src}
// SLM fence and work-group barrier: the table is complete.
(W)     send.slm (1|M0)          r2       r57     null:0  0x0            0x0210001F           {$5} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$1.dst}
(W)     mov (2|M0)               r3.10<1>:ub   r57.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$5.dst}
// send: signal the work-group barrier; sync.bar waits for it.
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$6} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
// first = 128 * group + 8 * subgroup; t = slot / used and own = slot % used (float reciprocal division).
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r5.4<0;1,0>:d     0:w               {$2.dst}
(W)     shl (1|M0)               r5.6<1>:d     r61.0<0;1,0>:d    7:w               {Compacted}
(W)     shl (1|M0)               r5.7<1>:d     r57.8<0;1,0>:ub   3:w              
(W)     mov (8|M0)               r68.0<1>:w    0x76543210:v                              
(W)     add (1|M0)               r61.2<1>:d    r5.6<0;1,0>:d     r5.7<0;1,0>:d    {I@2}
(~f0.0) goto (8|M0)                          L1296                  L1296                
L1264:
(W)     mov (2|M0)               r84.4<1>:d    -1:w                              
        goto (8|M0)                          L1296                  L1720                
L1296:
        join (8|M0)                          L1720                                
L1312:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r5.6<1>:f     r5.4<0;1,0>:ud                   {A@1}
(W)     mov (1|M0)               r3.3<1>:f     0xB4C00000:f                               {Compacted,$6.src}
(W)     math.inv (1|M0)          r5.7<1>:f     r5.6<0;1,0>:f                    {@2,$7}
(W)     mov (1|M0)               r3.2<1>:f     r61.1<0;1,0>:ud                 
        sync.nop                             null                             {Compacted,$7.dst}
(W)     mad (1|M0)               r6.0<1>:f     r5.7<0;0>:f       r3.3<0;0>:f       r5.7<0>:f        {F@2}
(W)     mov (1|M0)               r2.0<1>:ud    r5.6<0;1,0>:f                   
(W)     mov (1|M0)               r6.2<1>:ud    r3.2<0;1,0>:f                    {F@2}
(W)     mul (1|M0)               r6.1<1>:f     r3.2<0;1,0>:f     r6.0<0;1,0>:f    {F@1}
(W)     add (1|M0)               r3.0<1>:d     r5.4<0;1,0>:d     -r2.0<0;1,0>:d   {Compacted,I@2}
(W)     add (1|M0)               r3.1<1>:d     r61.1<0;1,0>:d    -r6.2<0;1,0>:d   {I@2}
(W)     mov (1|M0)               r7.0<1>:ud    r6.1<0;1,0>:f                    {F@1}
        sync.nop                             null                             {Compacted,$4.src}
(W)     mov (1|M0)               r8.0<1>:f     r3.0<0;1,0>:ud                   {Compacted,I@3}
(W)     mov (1|M0)               r8.1<1>:f     r3.1<0;1,0>:ud                   {Compacted,I@2}
(W)     mov (1|M0)               r7.1<1>:f     r7.0<0;1,0>:ud                   {Compacted,I@1}
(W)     mad (1|M0)               r2.0<1>:f     r3.2<0;0>:f       r7.1<0;0>:f       -r5.6<0>:f       {F@1}
(W)     mad (1|M0)               r2.1<1>:f     r8.1<0;0>:f       r7.1<0;0>:f       -r8.0<0>:f      
(W)     add (1|M0)               r9.0<1>:f     r2.0<0;1,0>:f     r2.1<0;1,0>:f    {Compacted,F@1}
(W)     mul (1|M0)               r10.0<1>:f    r6.0<0;1,0>:f     r9.0<0;1,0>:f    {Compacted,F@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r11.0<1>:ud   r10.0<0;1,0>:f                   {A@1}
(W)     add (1|M0)               r11.1<1>:d    r11.0<0;1,0>:d    r7.0<0;1,0>:d    {Compacted,I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r11.1<0;1,0>:d    r5.8<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r14.0<1>:d    r11.1<0;1,0>:d    r5.4<0;1,0>:d   
(W)     add (1|M0)               r12.0<1>:d    r61.1<0;1,0>:d    -r14.0<0;1,0>:d  {Compacted,I@1}
(W)     cmp (1|M0)    (ge)f1.0   r13.0<1>:ud   r12.0<0;1,0>:ud   r5.4<0;1,0>:ud   {I@1}
(W)     and (1|M0)               r5.6<1>:d     r5.4<0;1,0>:d     r13.0<0;1,0>:d   {I@1}
(W)     add3 (1|M0)              r84.5<1>:d    r11.0<0;0>:d      r7.0<0;0>:d       -r13.0<0>:d     
(W)     add3 (1|M0)              r84.4<1>:d    r61.1<0;0>:d      -r14.0<0;0>:d     -r5.6<0>:d       {I@2}
L1720:
        join (8|M0)                          L1736                                
L1736:
(W)     shl (1|M0)               r61.3<1>:d    r84.5<0;1,0>:d    1:w               {I@3}
(W)     mov (1|M0)               r61.4<1>:d    r4.6<0;1,0>:d                   
(W)     mul (1|M0)               acc0.0<1>:d   r61.3<0;1,0>:d    r5.8<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r2.0<1>:d     r61.3<0;1,0>:d    r5.4<0;1,0>:d   
(W)     mov (1|M0)               r61.5<1>:d    r4.7<0;1,0>:d                   
        sync.nop                             null                             {Compacted,$6.src}
(W)     add (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     r84.4<0;1,0>:d   {Compacted,I@2}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r5.5<0;1,0>:ud    0x1:uw             
(W)     shl (1|M0)               r3.1<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.6<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r6.0<1>:ud    r3.1<0;1,0>:ud    r61.4<0;1,0>:ud  {AccWrEn,I@2}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$4.src}
(W)     mov (1|M0)               r8.0<2>:f     r6.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r8.1<2>:ud    r7.0<0;0>:ud      r5.6<0;0>:ud      r61.5<0>:ud      {I@1}
// send: load routes[t][own], the expert.
(W)     send.ugm (1|M0)          r69      r8      null:0  0x0            0x02108580           {A@1,$8} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(f0.0)  goto (8|M0)                          L1992                  L1992                
L1960:
(W)     mov (1|M0)               r67.4<1>:d    r5.4<0;1,0>:d                   
        goto (8|M0)                          L1992                  L2256                
L1992:
        join (8|M0)                          L2256                                
// Search the other token's slots for the same expert (m > 1): partner.
L2008:
(W)     add (1|M0)               r2.0<1>:d     -r61.3<0;1,0>:d   2:w               {Compacted}
(W)     mov (1|M0)               r61.6<1>:d    0:w                              
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.8<0;1,0>:uw   {Compacted,I@2}
(W)     mov (1|M0)               r67.4<1>:f    r5.4<0;1,0>:f                   
(W)     mach (1|M0)              r71.0<1>:d    r2.0<0;1,0>:d     r5.4<0;1,0>:d    {Compacted}
L2064:
(W)     add (1|M0)               r2.0<1>:d     r71.0<0;1,0>:d    r61.6<0;1,0>:d   {Compacted,I@1}
(W)     shl (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     shr (1|M0)               r5.6<1>:ud    r2.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r3.0<1>:ud    r2.1<0;1,0>:ud    r61.4<0;1,0>:ud  {AccWrEn,I@2}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$8.src}
(W)     mov (1|M0)               r8.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r8.1<2>:ud    r6.0<0;0>:ud      r5.6<0;0>:ud      r61.5<0>:ud      {I@1}
// send: load routes[1 - t][i].
(W)     send.ugm (1|M0)          r7       r8      null:0  0x0            0x02108580           {A@1,$9} // wr:1+0, rd:1; load.ugm.d32x1t.a64
        sync.nop                             null                             {Compacted,$9.dst}
(W)     cmp (1|M0)    (eq)f0.1   r9.0<1>:d     r7.0<0;1,0>:d     r69.0<0;1,0>:d   {$8.dst}
(W)     bfn.0xD8 (1|M0)          r67.4<1>:ud   r9.0<0;0>:ud      r61.6<0;0>:ud     r67.4<0>:ud      {I@1} // s0&s1|~s0&s2
(W)     add (1|M0)               r61.6<1>:d    r61.6<0;1,0>:d    1:w              
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r61.6<0;1,0>:ud   r5.4<0;1,0>:ud   {I@1}
(f1.1)  goto.b (8|M0)                        L2256                  L2064                
L2256:
        join (8|M0)                          L2272                                
// A subgroup past n leaves, and so does token 1's group of a shared expert.
L2272:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r61.2<0;1,0>:ud   r5.3<0;1,0>:ud  
(~f1.0) goto (8|M0)                          L11448                  L11448                
L2304:
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r67.4<0;1,0>:ud   r5.4<0;1,0>:ud  
(W&f0.0) cmp (8|M0)   (eq)f0.0   null<1>:d     r84.5<0;1,0>:d    1:w              
(f0.0)  goto (8|M0)                          L11448                  L11448                
// Group block (expert * n + first) / 8, times 1088 bytes, in gate and up; both = t == 0 with a partner.
L2352:
(W)     mul (1|M0)               acc0.0<1>:ud  r69.0<0;1,0>:ud   r5.6<0;1,0>:uw   {$8.dst}
(W)     mach (1|M0)              r3.0<1>:ud    r69.0<0;1,0>:ud   r5.3<0;1,0>:ud   {AccWrEn}
(W)     shr (1|M0)               r61.7<1>:ud   r5.2<0;1,0>:ud    8:w              
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r67.4<0;1,0>:ud   r5.4<0;1,0>:ud  
(W)     addc (1|M0)              r6.0<1>:ud    r2.0<0;1,0>:ud    r61.2<0;1,0>:ud  {AccWrEn,I@2}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r61.7<0;1,0>:d    0:w              
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shr (1|M0)               r8.0<1>:ud    r6.0<0;1,0>:ud    3:w               {I@3}
(W)     add (1|M0)               r5.6<1>:ud    r7.0<0;1,0>:ud    r3.0<0;1,0>:ud   {Compacted,I@2}
(W)     mov (1|M0)               r68.5<1>:d    r4.0<0;1,0>:d                   
(W)     shl (1|M0)               r6.1<1>:d     r5.6<0;1,0>:d     29:w               {I@2}
(W)     shr (1|M0)               r5.7<1>:ud    r5.6<0;1,0>:ud    3:w              
(W)     or (1|M0)                r9.0<1>:d     r8.0<0;1,0>:d     r6.1<0;1,0>:d    {Compacted,I@2}
(W)     mov (1|M0)               r68.6<1>:d    r4.1<0;1,0>:d                   
(W)     mul (1|M0)               acc0.0<1>:ud  r9.0<0;1,0>:ud    r61.14<0;1,0>:uw {I@2}
(W)     mach (1|M0)              r11.0<1>:ud   r9.0<0;1,0>:ud    r61.7<0;1,0>:ud  {AccWrEn}
(W&f1.0) cmp (8|M0)   (gt)f1.0   null<1>:ud    r5.4<0;1,0>:ud    r61.1<0;1,0>:ud 
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r61.7<0;1,0>:ud   r5.14<0;1,0>:uw 
(W)     mach (1|M0)              r12.0<1>:d    r61.7<0;1,0>:ud   r5.7<0;1,0>:d   
(W)     mul (1|M0)               acc0.0<1>:ud  r10.0<0;1,0>:ud   0x440:uw              {I@3}
(W)     mach (1|M0)              r3.0<1>:ud    r10.0<0;1,0>:ud   0x440:ud              {AccWrEn}
(W)     add (1|M0)               r13.0<1>:d    r11.0<0;1,0>:d    r12.0<0;1,0>:d   {Compacted,I@3}
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               r7.0<1>:d     r13.0<0;1,0>:d    0x440:uw              {I@2}
(W)     addc (1|M0)              r6.0<1>:ud    r2.0<0;1,0>:ud    r4.2<0;1,0>:ud   {AccWrEn,I@2}
(W)     add (1|M0)               r14.0<1>:d    r3.0<0;1,0>:d     r7.0<0;1,0>:d    {Compacted,I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r96.0<1>:ud   r2.0<0;1,0>:ud    r4.4<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r96.1<1>:ud   r6.0<0;1,0>:ud                   {I@4}
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r84.5<0;1,0>:ud   r5.4<0;1,0>:uw  
(W)     mach (1|M0)              r11.0<1>:ud   r84.5<0;1,0>:ud   r5.2<0;1,0>:ud   {AccWrEn}
(W)     add3 (1|M0)              r67.5<1>:ud   r8.0<0;0>:ud      r14.0<0;0>:ud     r4.3<0>:ud       {I@6}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r67.6<1>:ud   r9.0<0;0>:ud      r14.0<0;0>:ud     r4.5<0>:ud       {I@5}
(W)     mov (1|M0)               r68.4<1>:d    r11.0<0;1,0>:d                   {I@4}
(W)     mov (1|M0)               r67.7<1>:ud   r10.0<0;1,0>:ud                  {I@3}
(~f0.1) goto (8|M0)                          L2968                  L2968                
L2904:
        mov (8|M0)               r72.0<1>:ud   0x0:ud                             
        mov (8|M0)               r73.0<1>:ud   0x0:ud                             
        mov (8|M0)               r76.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r77.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L2968                  L10616                
L2968:
        join (8|M0)                          L10616                                
L2984:
(W)     mov (1|M0)               r68.7<1>:d    0:w                              
        mov (8|M0)               r77.0<1>:ud   0x0:ud                              {F@1}
        mov (8|M0)               r76.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r73.0<1>:f    0.0:f                               {Compacted,I@5}
        mov (8|M0)               r72.0<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r85.4<1>:d    r96.0<1;1,0>:d                  
// Loop over the blocks b.
L3056:
(W)     addc (1|M0)              r2.0<1>:ud    r85.5<0;1,0>:ud   0x10:ud              {AccWrEn,I@1}
(W)     mov (1|M0)               r2.2<2>:d     r85.5<0;1,0>:d                  
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r6.0<1>:ud    r85.5<0;1,0>:ud   0x20:ud              {AccWrEn}
(W)     mov (1|M0)               r2.3<2>:d     r67.5<0;1,0>:d                  
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r8.0<1>:ud    r85.4<0;1,0>:ud   0x10:ud              {AccWrEn}
(W)     mov (1|M0)               r2.4<2>:f     r85.4<0;1,0>:f                  
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r2.5<2>:d     r67.6<0;1,0>:d                  
(W)     mov (1|M0)               r2.6<2>:d     r2.0<0;1,0>:d                    {I@7}
(W)     add (1|M0)               r2.7<2>:ud    r3.0<0;1,0>:ud    r67.5<0;1,0>:ud  {I@7}
(W)     mov (1|M0)               r5.6<2>:d     r8.0<0;1,0>:d                    {I@5}
(W)     add (1|M0)               r5.7<2>:ud    r9.0<0;1,0>:ud    r67.6<0;1,0>:ud  {I@5}
(W)     mov (2|M0)               r10.0<1>:ud   r2.2<1;1,0>:ud                   {$11.src}
        sync.nop                             null                             {Compacted,$10.src}
(W)     mov (2|M0)               r12.0<1>:ud   r2.4<1;1,0>:ud                   {A@1}
(W)     mov (2|M0)               r11.0<1>:ud   r2.6<1;1,0>:ud                   {I@5}
(W)     mov (2|M0)               r13.0<1>:ud   r5.6<1;1,0>:ud                   {I@4}
// send: load the gate block's d[8] (16 bytes, uniform; lane l's half is element l).
(W)     send.ugm (1|M0)          r14      r10     null:0  0x0            0x0210B580           {A@4,$12} // wr:1+0, rd:1; load.ugm.d32x4t.a64
// send: load the up block's d[8].
(W)     send.ugm (1|M0)          r16      r12     null:0  0x0            0x0210B580           {A@3,$13} // wr:1+0, rd:1; load.ugm.d32x4t.a64
// send: load the gate block's high scale bits[8].
(W)     send.ugm (1|M0)          r15      r11     null:0  0x0            0x0210B580           {A@2,$14} // wr:1+0, rd:1; load.ugm.d32x4t.a64
// send: load the up block's high scale bits[8].
(W)     send.ugm (1|M0)          r17      r13     null:0  0x0            0x0210B580           {A@1,$15} // wr:1+0, rd:1; load.ugm.d32x4t.a64
(W)     shl (1|M0)               r3.1<1>:d     r68.7<0;1,0>:d    8:w              
(W)     addc (1|M0)              r3.0<1>:ud    r85.4<0;1,0>:ud   0x20:ud              {AccWrEn}
(W)     add (1|M0)               r2.3<2>:ud    r7.0<0;1,0>:ud    r67.5<0;1,0>:ud 
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r84.0<1>:ud   r67.7<0;1,0>:ud   r3.1<0;1,0>:ud   {AccWrEn,I@4}
(W)     mov (1|M0)               r2.2<2>:d     r6.0<0;1,0>:d                   
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r85.0<1>:ud   r5.2<0;1,0>:ud    r3.1<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r2.4<2>:d     r3.0<0;1,0>:d                    {I@7}
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r86.0<1>:ud   r85.5<0;1,0>:ud   0x40:ud              {AccWrEn}
(W)     add (1|M0)               r2.5<2>:ud    r9.0<0;1,0>:ud    r67.6<0;1,0>:ud  {I@7}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted,$12.src}
(W)     addc (1|M0)              r87.0<1>:ud   r85.4<0;1,0>:ud   0x40:ud              {AccWrEn}
        sync.nop                             null                             {Compacted,$14.src}
(W)     mov (2|M0)               r11.0<1>:ud   r2.2<1;1,0>:ud                   {I@7}
        sync.nop                             null                             {Compacted,$13.src}
(W)     mov (2|M0)               r12.0<1>:ud   r2.4<1;1,0>:ud                   {I@4}
(W)     mov (1|M0)               r13.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted,$15.src}
// send: load the gate block's low scale nibbles[8] (32 bytes, uniform: lane l's word is element l).
(W)     send.ugm (1|M0)          r80      r11     null:0  0x0            0x0210C580           {A@3,$0} // wr:1+0, rd:1; load.ugm.d32x8t.a64
// send: load the up block's low scale nibbles[8].
(W)     send.ugm (1|M0)          r83      r12     null:0  0x0            0x0210C580           {A@2,$10} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     mov (1|M0)               r69.5<1>:d    15:w                              
(W)     mov (1|M0)               r69.6<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r69.7<1>:d    0:w                              
(W)     add (1|M0)               r69.1<1>:ud   r8.0<0;1,0>:ud    r68.4<0;1,0>:ud 
(W)     mov (1|M0)               r69.2<1>:ud   r2.0<0;1,0>:ud                  
(W)     add (1|M0)               r69.3<1>:ud   r10.0<0;1,0>:ud   r67.5<0;1,0>:ud 
(W)     add (1|M0)               r69.4<1>:ud   r13.0<0;1,0>:ud   r67.6<0;1,0>:ud  {I@6}
        mov (8|M0)               r78.0<1>:f    r14.0<1;1,0>:hf                  {$12.dst}
        mov (8|M0)               r81.0<1>:f    r16.0<1;1,0>:hf                  {$13.dst}
        mov (8|M0)               r79.0<1>:d    r15.0<1;1,0>:uw                  {$14.dst}
        mov (8|M0)               r82.0<1>:d    r17.0<1;1,0>:uw                  {$15.dst}
// Loop over the sub-blocks j: token t's 32 values of x, the partner's with both (else zeros).
L3840:
(W)     shl (1|M0)               r2.0<1>:d     r69.7<0;1,0>:d    5:w               {Compacted,I@7}
(W)     addc (1|M0)              r3.0<1>:ud    r84.0<0;1,0>:ud   r2.0<0;1,0>:ud   {AccWrEn,I@1}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r2.2<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     add (1|M0)               r2.1<1>:ud    r6.0<0;1,0>:ud    r69.1<0;1,0>:ud  {I@2}
(W)     shr (1|M0)               r2.3<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r88.0<1>:ud   r2.2<0;1,0>:ud    r68.5<0;1,0>:ud  {AccWrEn,I@3}
(W)     shl (1|M0)               r5.6<1>:d     r2.1<0;1,0>:d     2:w               {I@3}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     or (1|M0)                r8.0<1>:d     r5.6<0;1,0>:d     r2.3<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r10.0<2>:f    r88.0<0;1,0>:f                   {Compacted}
(W)     add3 (1|M0)              r71.1<1>:ud   r7.0<0;0>:ud      r8.0<0;0>:ud      r68.6<0>:ud      {I@1}
(W)     addc (1|M0)              r9.0<1>:ud    r85.0<0;1,0>:ud   r2.0<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r10.1<2>:f    r71.1<0;1,0>:f                   {Compacted,I@2}
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted,$0.src}
// send: load part of token t's 32 values of x (uniform).
(W)     send.ugm (1|M0)          r90      r10     null:0  0x0            0x0210B580           {A@1,$11} // wr:1+0, rd:1; load.ugm.d32x4t.a64
(W)     shl (1|M0)               r6.1<1>:d     r9.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     add (1|M0)               r6.0<1>:ud    r11.0<0;1,0>:ud   r69.2<0;1,0>:ud  {Compacted,I@2}
(W)     shr (1|M0)               r3.0<1>:ud    r9.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r89.0<1>:ud   r6.1<0;1,0>:ud    r68.5<0;1,0>:ud  {AccWrEn,I@3}
(W)     shl (1|M0)               r3.1<1>:d     r6.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     mov (1|M0)               r14.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     or (1|M0)                r5.6<1>:d     r3.1<0;1,0>:d     r3.0<0;1,0>:d    {I@2}
(W)     add3 (1|M0)              r71.2<1>:ud   r14.0<0;0>:ud     r5.6<0;0>:ud      r68.6<0>:ud      {I@1}
// With both: the partner token's 32 values.
(f1.0)  goto (8|M0)                          L4296                  L4296                
L4152:
(W)     mov (4|M0)               r91.0<1>:ud   0x0:ud                             
(W)     mov (4|M0)               r91.4<1>:ud   0x0:ud                             
(W)     mov (4|M0)               r92.0<1>:ud   0x0:ud                             
(W)     mov (4|M0)               r92.4<1>:ud   0x0:ud                             
(W)     mov (4|M0)               r104.0<1>:f   0.0:f                              
(W)     mov (4|M0)               r104.4<1>:f   0.0:f                              
(W)     mov (4|M0)               r118.0<1>:f   0.0:f                              
(W)     mov (4|M0)               r118.4<1>:f   0.0:f                              
        goto (8|M0)                          L4296                  L4592                
L4296:
        join (8|M0)                          L4592                                
L4312:
(W)     addc (1|M0)              r2.0<1>:ud    r89.0<0;1,0>:ud   0x20:ud              {AccWrEn}
(W)     mov (1|M0)               r10.0<2>:f    r89.0<0;1,0>:f                   {Compacted,$11.src}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r6.0<1>:ud    r89.0<0;1,0>:ud   0x40:ud              {AccWrEn}
(W)     mov (1|M0)               r10.1<2>:d    r71.2<0;1,0>:d                   {I@7}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r8.0<1>:ud    r89.0<0;1,0>:ud   0x60:ud              {AccWrEn}
        sync.nop                             null                             {Compacted,$10.src}
(W)     mov (1|M0)               r12.0<2>:f    r2.0<0;1,0>:f                    {Compacted,I@6}
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r12.1<2>:ud   r3.0<0;1,0>:ud    r71.2<0;1,0>:ud  {I@6}
(W)     mov (1|M0)               r14.0<2>:f    r6.0<0;1,0>:f                    {Compacted,I@6}
(W)     add (1|M0)               r14.1<2>:ud   r7.0<0;1,0>:ud    r71.2<0;1,0>:ud  {I@4}
(W)     mov (1|M0)               r16.0<2>:f    r8.0<0;1,0>:f                    {Compacted,I@4}
(W)     add (1|M0)               r16.1<2>:ud   r9.0<0;1,0>:ud    r71.2<0;1,0>:ud  {I@3}
        sync.nop                             null                             {Compacted,F@4}
// send: load part of the partner token's 32 values of x (uniform).
(W)     send.ugm (1|M0)          r11      r10     null:0  0x0            0x0210C580           {$1} // wr:1+0, rd:1; load.ugm.d32x8t.a64
// send: load part of the partner token's 32 values of x (uniform).
(W)     send.ugm (1|M0)          r13      r12     null:0  0x0            0x0210C580           {A@3,$2} // wr:1+0, rd:1; load.ugm.d32x8t.a64
// send: load part of the partner token's 32 values of x (uniform).
(W)     send.ugm (1|M0)          r15      r14     null:0  0x0            0x0210C580           {A@2,$3} // wr:1+0, rd:1; load.ugm.d32x8t.a64
// send: load part of the partner token's 32 values of x (uniform).
(W)     send.ugm (1|M0)          r17      r16     null:0  0x0            0x0210C580           {A@1,$4} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     mov (8|M0)               r118.0<1>:f   r11.0<1;1,0>:f                   {Compacted,$1.dst}
(W)     mov (8|M0)               r104.0<1>:f   r13.0<1;1,0>:f                   {Compacted,$2.dst}
(W)     mov (8|M0)               r92.0<1>:f    r15.0<1;1,0>:f                   {Compacted,$3.dst}
(W)     mov (8|M0)               r91.0<1>:f    r17.0<1;1,0>:f                   {Compacted,$4.dst}
L4592:
        join (8|M0)                          L10424                                
// Decode: each nibble byte (values t and t + 16 of the sub-block) indexes pairs; each token's sums take value t
// times its x[t], then value t + 16 times its x[t + 16], byte by byte in order, as moe_iq4xs does.
L4608:
(W)     addc (1|M0)              r2.0<1>:ud    r88.0<0;1,0>:ud   0x50:ud              {AccWrEn}
(W)     shl (1|M0)               r2.1<1>:d     r69.7<0;1,0>:d    7:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r6.0<1>:ud    r88.0<0;1,0>:ud   0x30:ud              {AccWrEn}
(W)     shl (1|M0)               r5.6<1>:d     r69.7<0;1,0>:d    1:w              
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r8.0<1>:ud    r88.0<0;1,0>:ud   0x10:ud              {AccWrEn}
(W)     mov (1|M0)               r28.0<2>:d    r6.0<0;1,0>:d                    {I@4}
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r10.0<1>:ud   r88.0<0;1,0>:ud   0x70:ud              {AccWrEn,$11.src}
(W)     add (1|M0)               r28.1<2>:ud   r7.0<0;1,0>:ud    r71.1<0;1,0>:ud  {I@5}
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted,F@4}
(W)     addc (1|M0)              r12.0<1>:ud   r86.0<0;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn,$10.src}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r69.7<0;1,0>:ud   0x7:uw             
(W)     mov (1|M0)               r13.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted,F@3}
(W)     mov (1|M0)               r3.2<2>:d     r12.0<0;1,0>:d                   {I@3}
(W)     add (1|M0)               r3.3<2>:ud    r13.0<0;1,0>:ud   r69.3<0;1,0>:ud  {I@2}
(W)     addc (1|M0)              r14.0<1>:ud   r87.0<0;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn}
(W)     mov (2|M0)               r16.0<1>:ud   r3.2<1;1,0>:ud                   {I@2}
(W)     mov (1|M0)               r15.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted,F@2}
// send: load gate nibble words 4j..4j+3 of the eight rows (128 bytes, uniform: word 4j+w of row l is element l).
(W)     send.ugm (1|M0)          r18      r16     null:0  0x0            0x0240E580           {A@2,$5} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     mov (1|M0)               r3.4<2>:d     r14.0<0;1,0>:d                  
(W)     add (1|M0)               r3.5<2>:ud    r15.0<0;1,0>:ud   r69.4<0;1,0>:ud  {I@2}
        sync.nop                             null                             {Compacted,$5.src}
// send: load part of token t's 32 values of x (uniform).
(W)     send.ugm (1|M0)          r16      r28     null:0  0x0            0x0210C580           {$6} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     mov (2|M0)               r17.0<1>:ud   r3.4<1;1,0>:ud                   {A@1}
// send: load up nibble words 4j..4j+3 of the eight rows.
(W)     send.ugm (1|M0)          r22      r17     null:0  0x0            0x0240E580           {A@1,$7} // wr:1+0, rd:4; load.ugm.d32x32t.a64
        shl (8|M0)               r26.0<1>:d    r18.0<1;1,0>:d    2:w               {Compacted,$5.dst}
        shr (8|M0)               r15.0<1>:ud   r18.0<1;1,0>:ud   6:w              
        and (8|M0)               r26.0<1>:d    r26.0<1;1,0>:d    1020:w               {Compacted,I@2}
        and (8|M0)               r15.0<1>:d    r15.0<1;1,0>:d    1020:w               {Compacted,I@2}
// send: SLM gather pairs[] of one nibble byte of the gate or the up row.
        send.slm (8|M0)          r13      r26     null:0  0x0            0x02100500           {A@2,$8} // wr:1+0, rd:1; load.slm.d32.a32
// send: SLM gather pairs[] of one nibble byte of the gate or the up row.
        send.slm (8|M0)          r30      r15     null:0  0x0            0x02100500           {A@1,$9} // wr:1+0, rd:1; load.slm.d32.a32
        shl (8|M0)               r27.0<1>:d    r22.0<1;1,0>:d    2:w               {Compacted,$7.dst}
        shr (8|M0)               r14.0<1>:ud   r22.0<1;1,0>:ud   6:w              
        and (8|M0)               r27.0<1>:d    r27.0<1;1,0>:d    1020:w               {Compacted,I@2}
        and (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    1020:w               {Compacted,I@2}
// send: SLM gather pairs[] of one nibble byte of the gate or the up row.
        send.slm (8|M0)          r12      r27     null:0  0x0            0x02100500           {A@2,$12} // wr:1+0, rd:1; load.slm.d32.a32
// send: SLM gather pairs[] of one nibble byte of the gate or the up row.
        send.slm (8|M0)          r31      r14     null:0  0x0            0x02100500           {A@1,$13} // wr:1+0, rd:1; load.slm.d32.a32
        mov (8|M0)               r17.0<1>:uw   r13.0<2;1,0>:uw                  {$8.dst}
        shr (8|M0)               r6.0<1>:ud    r18.0<1;1,0>:ud   14:w              
        mov (8|M0)               r26.0<1>:uw   r13.1<2;1,0>:uw                 
        mov (8|M0)               r32.0<1>:f    r17.0<1;1,0>:hf                  {I@3}
        and (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     1020:w               {Compacted,I@2}
        mov (8|M0)               r34.0<1>:f    r26.0<1;1,0>:hf                  {I@2}
        mad (8|M0)               acc2.0<1>:f   r69.6<0;0>:f      r32.0<1;0>:f      r118.0<0>:f      {Compacted,F@2}
        sync.nop                             null                             {Compacted,I@1}
// send: SLM gather pairs[] of one nibble byte of the gate or the up row.
        send.slm (8|M0)          r17      r6      null:0  0x0            0x02100500           {$14} // wr:1+0, rd:1; load.slm.d32.a32
        mov (8|M0)               r7.0<1>:uw    r12.1<2;1,0>:uw                  {$12.dst}
        sync.nop                             null                             {Compacted,$13.dst}
        mov (8|M0)               r26.0<1>:uw   r31.1<2;1,0>:uw                  {F@2}
        mad (8|M0)               r14.0<1>:f    acc2.0<1;0>:f     r34.0<1;0>:f      r92.0<0>:f       {Compacted}
(W)     add (1|M0)               r6.1<2>:ud    r9.0<0;1,0>:ud    r71.1<0;1,0>:ud  {$14.src}
(W)     mov (1|M0)               r6.0<2>:d     r8.0<0;1,0>:d                   
        shr (8|M0)               r36.0<1>:ud   r18.0<1;1,0>:ud   22:w              
// send: load part of token t's 32 values of x (uniform).
(W)     send.ugm (1|M0)          r41      r6      null:0  0x0            0x0210C580           {A@2,$15} // wr:1+0, rd:1; load.ugm.d32x8t.a64
        shr (8|M0)               r27.0<1>:ud   r22.0<1;1,0>:ud   14:w              
        mov (8|M0)               r35.0<1>:f    r7.0<1;1,0>:hf                  
        mov (8|M0)               r42.0<1>:f    r26.0<1;1,0>:hf                 
        and (8|M0)               r36.0<1>:d    r36.0<1;1,0>:d    1020:w               {Compacted,I@2}
        sync.nop                             null                             {Compacted,$9.dst}
        mov (8|M0)               r7.0<1>:uw    r30.1<2;1,0>:uw                  {F@2}
(W)     add (1|M0)               r26.1<2>:ud   r3.0<0;1,0>:ud    r71.1<0;1,0>:ud  {F@1}
(W)     mov (1|M0)               r26.0<2>:d    r2.0<0;1,0>:d                   
        mov (8|M0)               r29.0<1>:uw   r12.0<2;1,0>:uw                 
        and (8|M0)               r27.0<1>:d    r27.0<1;1,0>:d    1020:w               {Compacted,I@6}
        mov (8|M0)               r39.0<1>:f    r7.0<1;1,0>:hf                   {I@5}
// send: SLM gather pairs[] of one nibble byte of the gate or the up row.
        send.slm (8|M0)          r7       r36     null:0  0x0            0x02100500           {A@1,$1} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$1.src}
// send: load part of token t's 32 values of x (uniform).
(W)     send.ugm (1|M0)          r36      r26     null:0  0x0            0x0210C580           {A@3,$2} // wr:1+0, rd:1; load.ugm.d32x8t.a64
        mov (8|M0)               r13.0<1>:uw   r30.0<2;1,0>:uw                 
        mov (8|M0)               acc1.0<1>:f   r29.0<1;1,0>:hf                  {I@3}
// send: SLM gather pairs[] of one nibble byte of the gate or the up row.
        send.slm (8|M0)          r29      r27     null:0  0x0            0x02100500           {A@1,$3} // wr:1+0, rd:1; load.slm.d32.a32
(~f1.0) mov (8|M0)               r14.0<1>:ud   0x0:ud                             
        mov (8|M0)               r37.0<1>:f    r13.0<1;1,0>:hf                  {I@2}
        mad (8|M0)               acc0.0<1>:f   r69.6<0;0>:f      acc1.0<1;0>:f     r118.0<0>:f      {Compacted}
        shr (8|M0)               r38.0<1>:ud   r22.0<1;1,0>:ud   22:w              
        mov (8|M0)               r12.0<1>:uw   r31.0<2;1,0>:uw                 
        mad (8|M0)               r15.0<1>:f    acc0.0<1;0>:f     r35.0<1;0>:f      r92.0<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r14.0<1;0>:f      r37.0<1;0>:f      r118.1<0>:f      {Compacted,A@3}
        shl (8|M0)               r31.0<1>:d    r23.0<1;1,0>:d    2:w               {Compacted}
        and (8|M0)               r38.0<1>:d    r38.0<1;1,0>:d    1020:w               {Compacted,I@3}
(~f1.0) mov (8|M0)               r15.0<1>:ud   0x0:ud                              {F@2}
        mov (8|M0)               acc3.0<1>:f   r12.0<1;1,0>:hf                  {I@4}
        mad (8|M0)               r27.0<1>:f    acc0.0<1;0>:f     r39.0<1;0>:f      r92.1<0>:f       {Compacted,$3.src}
        sync.nop                             null                             {Compacted,$14.dst}
        mov (8|M0)               r12.0<1>:uw   r17.0<2;1,0>:uw                  {F@2}
        shl (8|M0)               r28.0<1>:d    r19.0<1;1,0>:d    2:w               {Compacted,$6.src}
        and (8|M0)               r31.0<1>:d    r31.0<1;1,0>:d    1020:w               {Compacted,I@5}
// send: SLM gather pairs[] of one nibble byte of the gate or the up row.
        send.slm (8|M0)          r14      r38     null:0  0x0            0x02100500           {A@5,$4} // wr:1+0, rd:1; load.slm.d32.a32
        mov (8|M0)               r13.0<1>:uw   r29.0<2;1,0>:uw                  {$3.dst}
        mad (8|M0)               acc0.0<1>:f   r15.0<1;0>:f      acc3.0<1;0>:f     r118.1<0>:f      {Compacted,I@5}
(~f1.0) mov (8|M0)               r27.0<1>:ud   0x0:ud                              {F@2}
        mov (8|M0)               r9.0<1>:f     r12.0<1;1,0>:hf                  {I@5}
        and (8|M0)               r28.0<1>:d    r28.0<1;1,0>:d    1020:w               {Compacted,I@4}
        mov (8|M0)               r8.0<1>:uw    r17.1<2;1,0>:uw                 
// send: SLM gather pairs[] of one nibble byte of the gate or the up row.
        send.slm (8|M0)          r17      r31     null:0  0x0            0x02100500           {A@1,$5} // wr:1+0, rd:1; load.slm.d32.a32
        mov (8|M0)               r45.0<1>:f    r13.0<1;1,0>:hf                 
// send: SLM gather pairs[] of one nibble byte of the gate or the up row.
        send.slm (8|M0)          r13      r28     null:0  0x0            0x02100500           {A@1,$7} // wr:1+0, rd:1; load.slm.d32.a32
        mad (8|M0)               r30.0<1>:f    acc0.0<1;0>:f     r42.0<1;0>:f      r92.1<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r27.0<1;0>:f      r9.0<1;0>:f       r118.2<0>:f      {Compacted}
        shr (8|M0)               r27.0<1>:ud   r19.0<1;1,0>:ud   6:w               {F@1}
        sync.nop                             null                             {Compacted,$1.dst}
        mov (8|M0)               r6.0<1>:uw    r7.0<2;1,0>:uw                   {$15.src}
        mov (8|M0)               r15.0<1>:uw   r29.1<2;1,0>:uw                 
        mov (8|M0)               r38.0<1>:f    r8.0<1;1,0>:hf                   {$4.src}
(~f1.0) mov (8|M0)               r30.0<1>:ud   0x0:ud                             
        and (8|M0)               r27.0<1>:d    r27.0<1;1,0>:d    1020:w               {Compacted,I@4}
        mov (8|M0)               r2.0<1>:f     r15.0<1;1,0>:hf                  {I@3}
        mov (8|M0)               r8.0<1>:f     r6.0<1;1,0>:hf                  
        mad (8|M0)               r3.0<1>:f     acc0.0<1;0>:f     r38.0<1;0>:f      r92.2<0>:f       {Compacted,F@3}
        mad (8|M0)               acc0.0<1>:f   r30.0<1;0>:f      r45.0<1;0>:f      r118.2<0>:f      {Compacted,I@2}
        mov (8|M0)               r15.0<1>:uw   r7.1<2;1,0>:uw                   {F@4}
(~f1.0) mov (8|M0)               r3.0<1>:ud    0x0:ud                              {F@2}
        sync.nop                             null                             {Compacted,I@3}
// send: SLM gather pairs[] of one nibble byte of the gate or the up row.
        send.slm (8|M0)          r31      r27     null:0  0x0            0x02100500           {$8} // wr:1+0, rd:1; load.slm.d32.a32
        shr (8|M0)               r47.0<1>:ud   r19.0<1;1,0>:ud   14:w              
        mov (8|M0)               r12.0<1>:uw   r14.0<2;1,0>:uw                  {$4.dst}
        mad (8|M0)               r43.0<1>:f    acc0.0<1;0>:f     r2.0<1;0>:f       r92.2<0>:f       {Compacted}
        mov (8|M0)               r46.0<1>:f    r15.0<1;1,0>:hf                  {I@4}
        mad (8|M0)               acc0.0<1>:f   r3.0<1;0>:f       r8.0<1;0>:f       r118.3<0>:f      {Compacted,I@3}
        mov (8|M0)               r26.0<1>:uw   r14.1<2;1,0>:uw                  {$2.src}
        shr (8|M0)               r30.0<1>:ud   r23.0<1;1,0>:ud   6:w               {F@4}
        and (8|M0)               r47.0<1>:d    r47.0<1;1,0>:d    1020:w               {Compacted,I@4}
        mov (8|M0)               r14.0<1>:uw   r17.0<2;1,0>:uw                  {$5.dst}
        mov (8|M0)               r7.0<1>:uw    r13.0<2;1,0>:uw                  {$7.dst}
(~f1.0) mov (8|M0)               r43.0<1>:ud   0x0:ud                              {F@3}
        mov (8|M0)               r29.0<1>:f    r12.0<1;1,0>:hf                  {I@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r46.0<1;0>:f      r92.3<0>:f       {Compacted,F@3}
        mov (8|M0)               r54.0<1>:f    r26.0<1;1,0>:hf                  {I@6}
        and (8|M0)               r30.0<1>:d    r30.0<1;1,0>:d    1020:w               {Compacted,I@5}
        mov (8|M0)               r26.0<1>:f    r14.0<1;1,0>:hf                  {I@4}
// send: SLM gather pairs[] of one nibble byte of the gate or the up row.
        send.slm (8|M0)          r14      r47     null:0  0x0            0x02100500           {A@1,$9} // wr:1+0, rd:1; load.slm.d32.a32
        mov (8|M0)               r15.0<1>:uw   r13.1<2;1,0>:uw                 
        mov (8|M0)               r3.0<1>:f     r7.0<1;1,0>:hf                   {I@4}
        mad (8|M0)               acc2.0<1>:f   r43.0<1;0>:f      r29.0<1;0>:f      r118.3<0>:f      {Compacted,I@3}
(f1.0)  sel (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   0.0:f              
        sync.nop                             null                             {Compacted,I@2}
// send: SLM gather pairs[] of one nibble byte of the gate or the up row.
        send.slm (8|M0)          r44      r30     null:0  0x0            0x02100500           {$12} // wr:1+0, rd:1; load.slm.d32.a32
        shr (8|M0)               r48.0<1>:ud   r23.0<1;1,0>:ud   14:w              
        mov (8|M0)               r50.0<1>:f    r15.0<1;1,0>:hf                  {I@2}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r54.0<1;0>:f      r92.3<0>:f       {Compacted}
        mov (8|M0)               r6.0<1>:uw    r31.0<2;1,0>:uw                  {$8.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r3.0<1;0>:f       r118.4<0>:f      {Compacted,F@5}
        and (8|M0)               r48.0<1>:d    r48.0<1;1,0>:d    1020:w               {Compacted,I@2}
        mov (8|M0)               r15.0<1>:uw   r31.1<2;1,0>:uw                  {F@3}
        mov (8|M0)               r27.0<1>:f    r6.0<1;1,0>:hf                   {I@3}
        mad (8|M0)               r13.0<1>:f    acc0.0<1;0>:f     r50.0<1;0>:f      r92.4<0>:f       {Compacted}
(~f1.0) mov (8|M0)               r13.0<1>:ud   0x0:ud                              {F@1}
        mov (8|M0)               r43.0<1>:uw   r17.1<2;1,0>:uw                 
// send: SLM gather pairs[] of one nibble byte of the gate or the up row.
        send.slm (8|M0)          r17      r48     null:0  0x0            0x02100500           {A@1,$13} // wr:1+0, rd:1; load.slm.d32.a32
(f1.0)  sel (8|M0)               acc0.0<1>:f   acc2.0<1;1,0>:f   0.0:f              
        shr (8|M0)               r49.0<1>:ud   r23.0<1;1,0>:ud   22:w              
        mov (8|M0)               r55.0<1>:f    r15.0<1;1,0>:hf                 
        mov (8|M0)               r6.0<1>:uw    r14.0<2;1,0>:uw                  {$9.dst}
        mad (8|M0)               acc2.0<1>:f   r13.0<1;0>:f      r27.0<1;0>:f      r118.5<0>:f      {Compacted}
        mad (8|M0)               acc1.0<1>:f   r69.6<0;0>:f      acc1.0<1;0>:f     r90.0<0>:f       {Compacted,$11.dst}
        shr (8|M0)               r28.0<1>:ud   r19.0<1;1,0>:ud   22:w              
        mov (8|M0)               r7.0<1>:uw    r44.0<2;1,0>:uw                  {$12.dst}
        mov (8|M0)               r51.0<1>:f    r43.0<1;1,0>:hf                 
        mad (8|M0)               r56.0<1>:f    acc0.0<1;0>:f     r26.0<1;0>:f      r118.4<0>:f      {Compacted}
        and (8|M0)               r49.0<1>:d    r49.0<1;1,0>:d    1020:w               {Compacted,I@4}
        mad (8|M0)               acc0.0<1>:f   r69.6<0;0>:f      r32.0<1;0>:f      r90.0<0>:f       {Compacted}
        mov (8|M0)               r59.0<1>:f    r6.0<1;1,0>:hf                   {I@4}
        sync.nop                             null                             {Compacted,$13.src}
        mad (8|M0)               r48.0<1>:f    acc2.0<1;0>:f     r55.0<1;0>:f      r92.5<0>:f       {Compacted,F@7}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r35.0<1;0>:f      r16.4<0>:f       {Compacted,$6.dst}
(~f1.0) mov (8|M0)               r48.0<1>:ud   0x0:ud                              {F@2}
        and (8|M0)               r28.0<1>:d    r28.0<1;1,0>:d    1020:w               {Compacted,I@4}
        mov (8|M0)               r30.0<1>:f    r7.0<1;1,0>:hf                   {I@4}
        mov (8|M0)               r43.0<1>:uw   r44.1<2;1,0>:uw                 
// send: SLM gather pairs[] of one nibble byte of the gate or the up row.
        send.slm (8|M0)          r44      r49     null:0  0x0            0x02100500           {A@1,$14} // wr:1+0, rd:1; load.slm.d32.a32
        mad (8|M0)               r12.0<1>:f    r56.0<1;0>:f      r51.0<1;0>:f      r92.4<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r34.0<1;0>:f      r16.4<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     acc3.0<1;0>:f     r90.1<0>:f      
        mad (8|M0)               r49.0<1>:f    r48.0<1;0>:f      r59.0<1;0>:f      r118.6<0>:f      {Compacted,$14.src}
(~f1.0) mov (8|M0)               r12.0<1>:ud   0x0:ud                              {F@4}
(W)     add (1|M0)               r48.1<2>:ud   r11.0<0;1,0>:ud   r71.1<0;1,0>:ud  {F@1}
(W)     mov (1|M0)               r48.0<2>:d    r10.0<0;1,0>:d                  
// send: SLM gather pairs[] of one nibble byte of the gate or the up row.
        send.slm (8|M0)          r31      r28     null:0  0x0            0x02100500           {$1} // wr:1+0, rd:1; load.slm.d32.a32
        mad (8|M0)               acc3.0<1>:f   r12.0<1;0>:f      r30.0<1;0>:f      r118.5<0>:f      {Compacted,I@3}
        mov (8|M0)               r12.0<1>:uw   r14.1<2;1,0>:uw                  {F@1}
        mad (8|M0)               r14.0<1>:f    acc0.0<1;0>:f     r37.0<1;0>:f      r90.1<0>:f       {Compacted,I@1}
        mad (8|M0)               r62.0<1>:f    acc1.0<1;0>:f     r42.0<1;0>:f      r16.5<0>:f       {Compacted}
// send: load part of token t's 32 values of x (uniform).
(W)     send.ugm (1|M0)          r32      r48     null:0  0x0            0x0210B580           {$3} // wr:1+0, rd:1; load.ugm.d32x4t.a64
        mov (8|M0)               r7.0<1>:uw    r17.0<2;1,0>:uw                  {$13.dst}
        mov (8|M0)               r58.0<1>:f    r43.0<1;1,0>:hf                 
        shl (8|M0)               r56.0<1>:d    r24.0<1;1,0>:d    2:w               {Compacted}
        mov (8|M0)               r47.0<1>:f    r7.0<1;1,0>:hf                   {I@2}
        mov (8|M0)               r43.0<1>:uw   r17.1<2;1,0>:uw                  {F@2}
        mad (8|M0)               r53.0<1>:f    acc3.0<1;0>:f     r58.0<1;0>:f      r92.5<0>:f       {Compacted}
        and (8|M0)               r56.0<1>:d    r56.0<1;1,0>:d    1020:w               {Compacted,I@2}
(~f1.0) mov (8|M0)               r53.0<1>:ud   0x0:ud                              {F@1}
        shl (8|M0)               r52.0<1>:d    r20.0<1;1,0>:d    2:w               {Compacted}
// send: SLM gather pairs[] of one nibble byte of the gate or the up row.
        send.slm (8|M0)          r13      r56     null:0  0x0            0x02100500           {A@3,$4} // wr:1+0, rd:1; load.slm.d32.a32
        mov (8|M0)               r74.0<1>:f    r43.0<1;1,0>:hf                 
        mad (8|M0)               acc2.0<1>:f   r53.0<1;0>:f      r47.0<1;0>:f      r118.6<0>:f      {Compacted,I@2}
        and (8|M0)               r52.0<1>:d    r52.0<1;1,0>:d    1020:w               {Compacted,I@1}
        mov (8|M0)               r63.0<1>:f    r12.0<1;1,0>:hf                 
        mad (8|M0)               acc3.0<1>:f   r14.0<1;0>:f      r39.0<1;0>:f      r16.5<0>:f       {Compacted}
        mov (8|M0)               r6.0<1>:uw    r31.0<2;1,0>:uw                  {$1.dst}
        mov (8|M0)               r7.0<1>:uw    r44.0<2;1,0>:uw                  {$14.dst}
// send: SLM gather pairs[] of one nibble byte of the gate or the up row.
        send.slm (8|M0)          r12      r52     null:0  0x0            0x02100500           {A@2,$5} // wr:1+0, rd:1; load.slm.d32.a32
        shr (8|M0)               r40.0<1>:ud   r24.0<1;1,0>:ud   6:w              
        mad (8|M0)               r33.0<1>:f    acc2.0<1;0>:f     r74.0<1;0>:f      r92.6<0>:f       {Compacted}
        shr (8|M0)               r28.0<1>:ud   r20.0<1;1,0>:ud   6:w              
        mov (8|M0)               r37.0<1>:uw   r44.1<2;1,0>:uw                 
        mov (8|M0)               r35.0<1>:uw   r31.1<2;1,0>:uw                 
        mad (8|M0)               r17.0<1>:f    r49.0<1;0>:f      r63.0<1;0>:f      r92.6<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     r9.0<1;0>:f       r90.2<0>:f       {Compacted}
        mov (8|M0)               r34.0<1>:f    r6.0<1;1,0>:hf                   {I@6}
        mov (8|M0)               r70.0<1>:f    r7.0<1;1,0>:hf                   {I@5}
(~f1.0) mov (8|M0)               r33.0<1>:ud   0x0:ud                              {F@5}
(~f1.0) mov (8|M0)               r17.0<1>:ud   0x0:ud                              {F@4}
        mad (8|M0)               acc3.0<1>:f   r62.0<1;0>:f      r45.0<1;0>:f      r90.2<0>:f       {Compacted}
        and (8|M0)               r40.0<1>:d    r40.0<1;1,0>:d    1020:w               {Compacted,I@6}
        and (8|M0)               r28.0<1>:d    r28.0<1;1,0>:d    1020:w               {Compacted,I@6}
        mov (8|M0)               r31.0<1>:f    r37.0<1;1,0>:hf                  {A@5}
        mov (8|M0)               r43.0<1>:f    r35.0<1;1,0>:hf                 
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r38.0<1;0>:f      r16.6<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   r33.0<1;0>:f      r70.0<1;0>:f      r118.7<0>:f      {Compacted,A@4}
        mad (8|M0)               acc0.0<1>:f   r17.0<1;0>:f      r34.0<1;0>:f      r118.7<0>:f      {Compacted,I@3}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r2.0<1;0>:f       r16.6<0>:f       {Compacted}
// send: SLM gather pairs[] of one nibble byte of the gate or the up row.
        send.slm (8|M0)          r35      r40     null:0  0x0            0x02100500           {A@2,$6} // wr:1+0, rd:1; load.slm.d32.a32
// send: SLM gather pairs[] of one nibble byte of the gate or the up row.
        send.slm (8|M0)          r17      r28     null:0  0x0            0x02100500           {A@1,$7} // wr:1+0, rd:1; load.slm.d32.a32
        mov (8|M0)               r15.0<1>:uw   r13.0<2;1,0>:uw                  {$4.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r8.0<1;0>:f       r90.3<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r31.0<1;0>:f      r92.7<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r43.0<1;0>:f      r92.7<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r29.0<1;0>:f      r90.3<0>:f       {Compacted}
        shr (8|M0)               r42.0<1>:ud   r24.0<1;1,0>:ud   14:w              
        mov (8|M0)               r10.0<1>:uw   r12.0<2;1,0>:uw                  {$5.dst}
        mov (8|M0)               r2.0<1>:uw    r13.1<2;1,0>:uw                  {F@5}
        shr (8|M0)               r6.0<1>:ud    r20.0<1;1,0>:ud   14:w              
        mov (8|M0)               r38.0<1>:f    r15.0<1;1,0>:hf                  {I@5}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r46.0<1;0>:f      r16.7<0>:f       {Compacted}
(f1.0)  sel (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   0.0:f              
(f1.0)  sel (8|M0)               r37.0<1>:f    acc0.0<1;1,0>:f   0.0:f              
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r54.0<1;0>:f      r16.7<0>:f       {Compacted}
        mov (8|M0)               r39.0<1>:uw   r12.1<2;1,0>:uw                 
        and (8|M0)               r42.0<1>:d    r42.0<1;1,0>:d    1020:w               {Compacted,I@5}
        mov (8|M0)               r62.0<1>:f    r10.0<1;1,0>:hf                  {I@5}
        and (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     1020:w               {Compacted,I@3}
        mad (8|M0)               r8.0<1>:f     acc2.0<1;0>:f     r3.0<1;0>:f       r41.0<0>:f       {Compacted,$15.dst}
        mad (8|M0)               r12.0<1>:f    acc1.0<1;0>:f     r38.0<1;0>:f      r104.0<0>:f      {Compacted,A@3}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r26.0<1;0>:f      r41.0<0>:f       {Compacted}
        mov (8|M0)               r10.0<1>:f    r2.0<1;1,0>:hf                  
        sync.nop                             null                             {Compacted,I@2}
// send: SLM gather pairs[] of one nibble byte of the gate or the up row.
        send.slm (8|M0)          r14      r42     null:0  0x0            0x02100500           {$8} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,I@1}
// send: SLM gather pairs[] of one nibble byte of the gate or the up row.
        send.slm (8|M0)          r33      r6      null:0  0x0            0x02100500           {$9} // wr:1+0, rd:1; load.slm.d32.a32
        mov (8|M0)               r11.0<1>:uw   r17.0<2;1,0>:uw                  {$7.dst}
        mov (8|M0)               r15.0<1>:uw   r35.0<2;1,0>:uw                  {$6.dst}
        mov (8|M0)               r75.0<1>:f    r39.0<1;1,0>:hf                 
        mad (8|M0)               acc0.0<1>:f   r37.0<1;0>:f      r62.0<1;0>:f      r104.0<0>:f      {Compacted,F@6}
        shr (8|M0)               r26.0<1>:ud   r24.0<1;1,0>:ud   22:w               {F@4}
        mad (8|M0)               acc2.0<1>:f   r8.0<1;0>:f       r50.0<1;0>:f      r36.0<0>:f       {Compacted,$2.dst}
        mad (8|M0)               r3.0<1>:f     acc3.0<1;0>:f     r51.0<1;0>:f      r36.0<0>:f       {Compacted}
        mad (8|M0)               r29.0<1>:f    r12.0<1;0>:f      r10.0<1;0>:f      r91.0<0>:f       {Compacted,F@5}
        shr (8|M0)               r12.0<1>:ud   r20.0<1;1,0>:ud   22:w               {F@1}
        mov (8|M0)               r7.0<1>:uw    r35.1<2;1,0>:uw                 
        mov (8|M0)               r46.0<1>:f    r11.0<1;1,0>:hf                  {I@5}
        mov (8|M0)               r54.0<1>:f    r15.0<1;1,0>:hf                  {I@4}
        mov (8|M0)               r37.0<1>:uw   r17.1<2;1,0>:uw                 
        mad (8|M0)               r9.0<1>:f     acc0.0<1;0>:f     r75.0<1;0>:f      r91.0<0>:f       {Compacted}
        and (8|M0)               r26.0<1>:d    r26.0<1;1,0>:d    1020:w               {Compacted,I@4}
(~f1.0) mov (8|M0)               r29.0<1>:ud   0x0:ud                             
        mad (8|M0)               acc0.0<1>:f   r3.0<1;0>:f       r30.0<1;0>:f      r41.1<0>:f       {Compacted}
        and (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    1020:w               {Compacted,I@5}
(~f1.0) mov (8|M0)               r9.0<1>:f     0.0:f                              
        mad (8|M0)               acc3.0<1>:f   acc2.0<1;0>:f     r27.0<1;0>:f      r41.1<0>:f       {Compacted}
// send: SLM gather pairs[] of one nibble byte of the gate or the up row.
        send.slm (8|M0)          r3       r26     null:0  0x0            0x02100500           {A@3,$12} // wr:1+0, rd:1; load.slm.d32.a32
        mov (8|M0)               r11.0<1>:f    r7.0<1;1,0>:hf                  
        mov (8|M0)               r66.0<1>:f    r37.0<1;1,0>:hf                 
        mad (8|M0)               acc1.0<1>:f   r29.0<1;0>:f      r54.0<1;0>:f      r104.1<0>:f      {Compacted,I@2}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r58.0<1;0>:f      r36.1<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   r9.0<1;0>:f       r46.0<1;0>:f      r104.1<0>:f      {Compacted,F@6}
// send: SLM gather pairs[] of one nibble byte of the gate or the up row.
        send.slm (8|M0)          r9       r12     null:0  0x0            0x02100500           {A@1,$13} // wr:1+0, rd:1; load.slm.d32.a32
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r55.0<1;0>:f      r36.1<0>:f       {Compacted}
        mad (8|M0)               r44.0<1>:f    acc1.0<1;0>:f     r11.0<1;0>:f      r91.1<0>:f       {Compacted}
        mad (8|M0)               r40.0<1>:f    acc2.0<1;0>:f     r66.0<1;0>:f      r91.1<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r47.0<1;0>:f      r41.2<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc3.0<1;0>:f     r59.0<1;0>:f      r41.2<0>:f       {Compacted}
        shl (8|M0)               r17.0<1>:d    r25.0<1;1,0>:d    2:w               {Compacted}
        shl (8|M0)               r8.0<1>:d     r21.0<1;1,0>:d    2:w               {Compacted}
        mov (8|M0)               r15.0<1>:uw   r33.0<2;1,0>:uw                  {$9.dst}
        mov (8|M0)               r2.0<1>:uw    r14.0<2;1,0>:uw                  {$8.dst}
        mov (8|M0)               r29.0<1>:uw   r33.1<2;1,0>:uw                 
        mad (8|M0)               r13.0<1>:f    acc0.0<1;0>:f     r74.0<1;0>:f      r36.2<0>:f       {Compacted}
        mad (8|M0)               r37.0<1>:f    acc1.0<1;0>:f     r63.0<1;0>:f      r36.2<0>:f       {Compacted}
        and (8|M0)               r17.0<1>:d    r17.0<1;1,0>:d    1020:w               {Compacted,I@5}
        and (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     1020:w               {Compacted,I@5}
        mov (8|M0)               r6.0<1>:uw    r14.1<2;1,0>:uw                 
(~f1.0) mov (8|M0)               r44.0<1>:f    0.0:f                              
(~f1.0) mov (8|M0)               r40.0<1>:f    0.0:f                              
        mov (8|M0)               r27.0<1>:f    r15.0<1;1,0>:hf                  {I@6}
        mov (8|M0)               r30.0<1>:f    r2.0<1;1,0>:hf                   {I@5}
        sync.nop                             null                             {Compacted,I@3}
// send: SLM gather pairs[] of one nibble byte of the gate or the up row.
        send.slm (8|M0)          r28      r17     null:0  0x0            0x02100500           {$14} // wr:1+0, rd:1; load.slm.d32.a32
        mov (8|M0)               r42.0<1>:f    r29.0<1;1,0>:hf                 
// send: SLM gather pairs[] of one nibble byte of the gate or the up row.
        send.slm (8|M0)          r29      r8      null:0  0x0            0x02100500           {A@1,$15} // wr:1+0, rd:1; load.slm.d32.a32
        mad (8|M0)               acc1.0<1>:f   r13.0<1;0>:f      r70.0<1;0>:f      r41.3<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r37.0<1;0>:f      r34.0<1;0>:f      r41.3<0>:f       {Compacted}
        mov (8|M0)               r7.0<1>:uw    r3.0<2;1,0>:uw                   {$12.dst}
        mov (8|M0)               r14.0<1>:uw   r9.0<2;1,0>:uw                   {$13.dst}
        mov (8|M0)               r15.0<1>:f    r6.0<1;1,0>:hf                   {I@3}
        mad (8|M0)               acc2.0<1>:f   r40.0<1;0>:f      r27.0<1;0>:f      r104.2<0>:f      {Compacted}
        mad (8|M0)               acc3.0<1>:f   r44.0<1;0>:f      r30.0<1;0>:f      r104.2<0>:f      {Compacted}
        mad (8|M0)               r34.0<1>:f    acc1.0<1;0>:f     r31.0<1;0>:f      r36.3<0>:f       {Compacted}
        mad (8|M0)               r6.0<1>:f     acc0.0<1;0>:f     r43.0<1;0>:f      r36.3<0>:f       {Compacted}
        mov (8|M0)               r39.0<1>:uw   r9.1<2;1,0>:uw                  
        mov (8|M0)               r55.0<1>:f    r7.0<1;1,0>:hf                   {I@3}
        mov (8|M0)               r35.0<1>:f    r14.0<1;1,0>:hf                  {I@2}
        mad (8|M0)               r45.0<1>:f    acc2.0<1;0>:f     r42.0<1;0>:f      r91.2<0>:f       {Compacted}
        sync.nop                             null                             {Compacted,$3.src}
        mad (8|M0)               r48.0<1>:f    acc3.0<1;0>:f     r15.0<1;0>:f      r91.2<0>:f       {Compacted,F@7}
(~f1.0) mov (8|M0)               r45.0<1>:f    0.0:f                              
        mov (8|M0)               r12.0<1>:uw   r3.1<2;1,0>:uw                  
(~f1.0) mov (8|M0)               r48.0<1>:f    0.0:f                              
        mad (8|M0)               r2.0<1>:f     r34.0<1;0>:f      r38.0<1;0>:f      r41.4<0>:f       {Compacted,F@7}
        mad (8|M0)               r37.0<1>:f    r6.0<1;0>:f       r62.0<1;0>:f      r41.4<0>:f       {Compacted,F@7}
        shr (8|M0)               r33.0<1>:ud   r25.0<1;1,0>:ud   6:w              
        shr (8|M0)               r13.0<1>:ud   r21.0<1;1,0>:ud   6:w              
        mov (8|M0)               r47.0<1>:f    r39.0<1;1,0>:hf                  {I@4}
        mad (8|M0)               acc1.0<1>:f   r45.0<1;0>:f      r35.0<1;0>:f      r104.3<0>:f      {Compacted,F@5}
        mov (8|M0)               r14.0<1>:f    r12.0<1;1,0>:hf                  {I@3}
        mad (8|M0)               acc0.0<1>:f   r48.0<1;0>:f      r55.0<1;0>:f      r104.3<0>:f      {Compacted,F@6}
        mad (8|M0)               acc2.0<1>:f   r2.0<1;0>:f       r10.0<1;0>:f      r36.4<0>:f       {Compacted,F@6}
        mad (8|M0)               acc3.0<1>:f   r37.0<1;0>:f      r75.0<1;0>:f      r36.4<0>:f       {Compacted,F@6}
        and (8|M0)               r33.0<1>:d    r33.0<1;1,0>:d    1020:w               {Compacted,I@2}
        sync.nop                             null                             {Compacted,$15.dst}
        mov (8|M0)               r17.0<1>:uw   r29.0<2;1,0>:uw                  {$14.src}
        mov (8|M0)               r31.0<1>:uw   r28.0<2;1,0>:uw                  {$14.dst}
        and (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    1020:w               {Compacted,I@4}
        mad (8|M0)               r3.0<1>:f     acc1.0<1;0>:f     r47.0<1;0>:f      r91.3<0>:f       {Compacted,F@6}
        mad (8|M0)               r6.0<1>:f     acc0.0<1;0>:f     r14.0<1;0>:f      r91.3<0>:f       {Compacted,F@5}
// send: SLM gather pairs[] of one nibble byte of the gate or the up row.
        send.slm (8|M0)          r34      r33     null:0  0x0            0x02100500           {A@4,$1} // wr:1+0, rd:1; load.slm.d32.a32
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r54.0<1;0>:f      r41.5<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r46.0<1;0>:f      r41.5<0>:f       {Compacted}
        sync.nop                             null                             {Compacted,I@1}
// send: SLM gather pairs[] of one nibble byte of the gate or the up row.
        send.slm (8|M0)          r39      r13     null:0  0x0            0x02100500           {$2} // wr:1+0, rd:1; load.slm.d32.a32
        mov (8|M0)               r43.0<1>:uw   r29.1<2;1,0>:uw                 
        mov (8|M0)               r2.0<1>:uw    r28.1<2;1,0>:uw                  {F@6}
        shr (8|M0)               r10.0<1>:ud   r25.0<1;1,0>:ud   14:w              
        mov (8|M0)               r38.0<1>:f    r17.0<1;1,0>:hf                 
        mov (8|M0)               acc0.0<1>:f   r31.0<1;1,0>:hf                 
(f1.0)  sel (8|M0)               acc1.0<1>:f   r3.0<1;1,0>:f     0.0:f               {F@6}
        shr (8|M0)               r9.0<1>:ud    r21.0<1;1,0>:ud   14:w              
(f1.0)  sel (8|M0)               r8.0<1>:f     r6.0<1;1,0>:f     0.0:f               {F@6}
        mad (8|M0)               r44.0<1>:f    acc3.0<1;0>:f     r66.0<1;0>:f      r36.5<0>:f       {Compacted}
        mad (8|M0)               r3.0<1>:f     acc2.0<1;0>:f     r11.0<1;0>:f      r36.5<0>:f       {Compacted}
        mov (8|M0)               r50.0<1>:f    r43.0<1;1,0>:hf                  {I@4}
        mov (8|M0)               r7.0<1>:f     r2.0<1;1,0>:hf                   {I@3}
        and (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    1020:w               {Compacted,I@2}
        mad (8|M0)               acc3.0<1>:f   acc1.0<1;0>:f     r38.0<1;0>:f      r104.4<0>:f      {Compacted,F@7}
        and (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     1020:w               {Compacted,I@2}
        mad (8|M0)               acc2.0<1>:f   r8.0<1;0>:f       acc0.0<1;0>:f     r104.4<0>:f      {Compacted,F@6}
        mad (8|M0)               acc1.0<1>:f   r44.0<1;0>:f      r27.0<1;0>:f      r41.6<0>:f       {Compacted,F@6}
        mad (8|M0)               r29.0<1>:f    r3.0<1;0>:f       r30.0<1;0>:f      r41.6<0>:f       {Compacted,F@6}
        sync.nop                             null                             {Compacted,I@2}
// send: SLM gather pairs[] of one nibble byte of the gate or the up row.
        send.slm (8|M0)          r11      r10     null:0  0x0            0x02100500           {$4} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,I@1}
// send: SLM gather pairs[] of one nibble byte of the gate or the up row.
        send.slm (8|M0)          r33      r9      null:0  0x0            0x02100500           {$5} // wr:1+0, rd:1; load.slm.d32.a32
        mad (8|M0)               r28.0<1>:f    acc3.0<1;0>:f     r50.0<1;0>:f      r91.4<0>:f       {Compacted,F@6}
        mad (8|M0)               r12.0<1>:f    acc2.0<1;0>:f     r7.0<1;0>:f       r91.4<0>:f       {Compacted,F@6}
        shr (8|M0)               r13.0<1>:ud   r21.0<1;1,0>:ud   22:w               {$2.src}
        shr (8|M0)               r17.0<1>:ud   r25.0<1;1,0>:ud   22:w              
        mad (8|M0)               acc2.0<1>:f   acc1.0<1;0>:f     r42.0<1;0>:f      r36.6<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r29.0<1;0>:f      r15.0<1;0>:f      r36.6<0>:f       {Compacted,F@4}
        mov (8|M0)               r3.0<1>:uw    r34.1<2;1,0>:uw                  {$1.dst}
        and (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    1020:w               {Compacted,I@3}
        and (8|M0)               r17.0<1>:d    r17.0<1;1,0>:d    1020:w               {Compacted,I@3}
        mov (8|M0)               r31.0<1>:uw   r34.0<2;1,0>:uw                 
        mov (8|M0)               r26.0<1>:uw   r39.0<2;1,0>:uw                  {$2.dst}
        mad (8|M0)               r30.0<1>:f    acc2.0<1;0>:f     r35.0<1;0>:f      r41.7<0>:f       {Compacted}
        mad (8|M0)               r6.0<1>:f     acc3.0<1;0>:f     r55.0<1;0>:f      r41.7<0>:f       {Compacted}
// send: SLM gather pairs[] of one nibble byte of the gate or the up row.
        send.slm (8|M0)          r19      r13     null:0  0x0            0x02100500           {A@4,$6} // wr:1+0, rd:1; load.slm.d32.a32
        mov (8|M0)               r10.0<1>:f    r3.0<1;1,0>:hf                   {$4.src}
// send: SLM gather pairs[] of one nibble byte of the gate or the up row.
        send.slm (8|M0)          r3       r17     null:0  0x0            0x02100500           {A@1,$7} // wr:1+0, rd:1; load.slm.d32.a32
        mov (8|M0)               r8.0<1>:uw    r39.1<2;1,0>:uw                 
(~f1.0) mov (8|M0)               r28.0<1>:f    0.0:f                              
(~f1.0) mov (8|M0)               r12.0<1>:f    0.0:f                              
        mov (8|M0)               acc3.0<1>:f   r31.0<1;1,0>:hf                  {I@3}
        mov (8|M0)               acc1.0<1>:f   r26.0<1;1,0>:hf                  {I@2}
        mad (8|M0)               r9.0<1>:f     r30.0<1;0>:f      r47.0<1;0>:f      r36.7<0>:f       {Compacted,$5.src}
        mad (8|M0)               r18.0<1>:f    r6.0<1;0>:f       r14.0<1;0>:f      r36.7<0>:f       {Compacted}
        shr (8|M0)               r24.0<1>:ud   r79.0<1;1,0>:ud   r5.6<0;1,0>:d   
        shr (8|M0)               r25.0<1>:ud   r82.0<1;1,0>:ud   r5.6<0;1,0>:d   
        mov (8|M0)               r15.0<1>:uw   r33.0<2;1,0>:uw                  {$5.dst}
        mov (8|M0)               r43.0<1>:f    r8.0<1;1,0>:hf                   {I@4}
        mad (8|M0)               acc2.0<1>:f   r12.0<1;0>:f      acc3.0<1;0>:f     r104.5<0>:f      {Compacted,F@6}
        mad (8|M0)               r48.0<1>:f    r28.0<1;0>:f      acc1.0<1;0>:f     r104.5<0>:f      {Compacted}
        mad (8|M0)               r23.0<1>:f    r18.0<1;0>:f      acc0.0<1;0>:f     r16.0<0>:f       {Compacted,F@4}
        sync.nop                             null                             {Compacted,$4.dst}
        mov (8|M0)               r8.0<1>:uw    r11.0<2;1,0>:uw                  {F@4}
        mad (8|M0)               r12.0<1>:f    r9.0<1;0>:f       r38.0<1;0>:f      r16.0<0>:f       {Compacted}
        mov (8|M0)               r21.0<1>:uw   r33.1<2;1,0>:uw                 
(W)     shl (1|M0)               r17.0<1>:d    r69.7<0;1,0>:d    2:w               {Compacted,$7.src}
        mov (8|M0)               r14.0<1>:uw   r11.1<2;1,0>:uw                 
        shl (8|M0)               r24.0<1>:d    r24.0<1;1,0>:d    4:w               {Compacted,I@7}
        shl (8|M0)               r25.0<1>:d    r25.0<1;1,0>:d    4:w               {Compacted,I@7}
        mov (8|M0)               r22.0<1>:f    r15.0<1;1,0>:hf                  {I@7}
        mad (8|M0)               r20.0<1>:f    acc2.0<1;0>:f     r10.0<1;0>:f      r91.5<0>:f       {Compacted}
        mad (8|M0)               r29.0<1>:f    r48.0<1;0>:f      r43.0<1;0>:f      r91.5<0>:f       {Compacted,F@5}
        sync.nop                             null                             {Compacted,$3.dst}
        sync.nop                             null                             {Compacted,$6.src}
        mad (8|M0)               r13.0<1>:f    r23.0<1;0>:f      r7.0<1;0>:f       r32.0<0>:f       {Compacted,F@5}
        mov (8|M0)               r6.0<1>:f     r8.0<1;1,0>:hf                   {I@6}
        mad (8|M0)               acc2.0<1>:f   r12.0<1;0>:f      r50.0<1;0>:f      r32.0<0>:f       {Compacted,F@6}
(~f1.0) mov (8|M0)               r20.0<1>:f    0.0:f                              
(~f1.0) mov (8|M0)               r29.0<1>:f    0.0:f                              
        mov (8|M0)               r30.0<1>:f    r21.0<1;1,0>:hf                  {I@5}
        mov (8|M0)               r11.0<1>:uw   r19.0<2;1,0>:uw                  {$6.dst}
        and (8|M0)               r24.0<1>:d    r24.0<1;1,0>:d    48:w               {Compacted,I@3}
        mov (8|M0)               r15.0<1>:f    r14.0<1;1,0>:hf                 
        and (8|M0)               r25.0<1>:d    r25.0<1;1,0>:d    48:w               {Compacted,I@3}
        sync.nop                             null                             {Compacted,$0.dst}
        shr (8|M0)               r7.0<1>:ud    r80.0<1;1,0>:ud   r17.0<0;1,0>:d   {F@7}
        mad (8|M0)               r12.0<1>:f    r13.0<1;0>:f      acc3.0<1;0>:f     r16.1<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     acc1.0<1;0>:f     r16.1<0>:f      
        mad (8|M0)               r28.0<1>:f    r20.0<1;0>:f      r6.0<1;0>:f       r104.6<0>:f      {Compacted,F@6}
        mad (8|M0)               acc2.0<1>:f   r29.0<1;0>:f      r22.0<1;0>:f      r104.6<0>:f      {Compacted,F@6}
        sync.nop                             null                             {Compacted,$10.dst}
        shr (8|M0)               r14.0<1>:ud   r83.0<1;1,0>:ud   r17.0<0;1,0>:d   {F@5}
        sync.nop                             null                             {Compacted,$7.dst}
        mov (8|M0)               r29.0<1>:uw   r3.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r13.0<1>:uw   r3.1<2;1,0>:uw                  
        bfn.0xF8 (8|M0)          r24.0<1>:ud   r7.0<1;0>:ud      r69.5<0;0>:ud     r24.0<1>:ud      {I@4} // s0&s1|s2
        mov (8|M0)               acc3.0<1>:f   r11.0<1;1,0>:hf                 
        mad (8|M0)               r31.0<1>:f    acc1.0<1;0>:f     r43.0<1;0>:f      r32.1<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r12.0<1;0>:f      r10.0<1;0>:f      r32.1<0>:f       {Compacted}
        mad (8|M0)               r21.0<1>:f    r28.0<1;0>:f      r15.0<1;0>:f      r91.6<0>:f       {Compacted}
        mad (8|M0)               r8.0<1>:f     acc2.0<1;0>:f     r30.0<1;0>:f      r91.6<0>:f       {Compacted}
        bfn.0xF8 (8|M0)          r25.0<1>:ud   r14.0<1;0>:ud     r69.5<0;0>:ud     r25.0<1>:ud      {I@4} // s0&s1|s2
        mov (8|M0)               acc1.0<1>:f   r29.0<1;1,0>:hf                  {I@4}
(~f1.0) mov (8|M0)               r21.0<1>:f    0.0:f                              
(~f1.0) mov (8|M0)               r8.0<1>:f     0.0:f                              
        mov (8|M0)               r9.0<1>:uw    r19.1<2;1,0>:uw                 
        mov (8|M0)               acc2.0<1>:f   r13.0<1;1,0>:hf                  {I@4}
        add (8|M0)               r24.0<1>:d    r24.0<1;1,0>:d    -32:w               {Compacted,I@3}
        mad (8|M0)               r17.0<1>:f    r31.0<1;0>:f      r22.0<1;0>:f      r16.2<0>:f       {Compacted,F@7}
        mad (8|M0)               r27.0<1>:f    acc0.0<1;0>:f     r6.0<1;0>:f       r16.2<0>:f       {Compacted}
        add (8|M0)               r25.0<1>:d    r25.0<1;1,0>:d    -32:w               {Compacted,I@3}
        mad (8|M0)               r33.0<1>:f    r21.0<1;0>:f      acc1.0<1;0>:f     r104.7<0>:f      {Compacted,F@5}
        mad (8|M0)               r28.0<1>:f    r8.0<1;0>:f       acc3.0<1;0>:f     r104.7<0>:f      {Compacted,F@5}
        mov (8|M0)               acc0.0<1>:f   r9.0<1;1,0>:hf                   {I@3}
        mov (8|M0)               r14.0<1>:f    r24.0<1;1,0>:d                   {Compacted,I@2}
        mad (8|M0)               r10.0<1>:f    r17.0<1;0>:f      r30.0<1;0>:f      r32.2<0>:f       {Compacted,F@6}
        mad (8|M0)               r7.0<1>:f     r27.0<1;0>:f      r15.0<1;0>:f      r32.2<0>:f       {Compacted,F@6}
        mov (8|M0)               r18.0<1>:f    r25.0<1;1,0>:d                   {Compacted,I@1}
        mad (8|M0)               r12.0<1>:f    r33.0<1;0>:f      acc2.0<1;0>:f     r91.7<0>:f       {Compacted,F@7}
        mad (8|M0)               r3.0<1>:f     r28.0<1;0>:f      acc0.0<1;0>:f     r91.7<0>:f       {Compacted,F@7}
        mul (8|M0)               r19.0<1>:f    r78.0<1;1,0>:f    r14.0<1;1,0>:f   {Compacted,F@6}
        mad (8|M0)               r8.0<1>:f     r10.0<1;0>:f      acc3.0<1;0>:f     r16.3<0>:f       {Compacted,F@6}
        mad (8|M0)               r6.0<1>:f     r7.0<1;0>:f       acc1.0<1;0>:f     r16.3<0>:f       {Compacted,F@6}
        mul (8|M0)               r18.0<1>:f    r81.0<1;1,0>:f    r18.0<1;1,0>:f   {Compacted,F@6}
(f1.0)  sel (8|M0)               acc3.0<1>:f   r12.0<1;1,0>:f    0.0:f               {F@6}
(f1.0)  sel (8|M0)               acc1.0<1>:f   r3.0<1;1,0>:f     0.0:f               {F@6}
        mad (8|M0)               acc0.0<1>:f   r8.0<1;0>:f       acc0.0<1;0>:f     r32.3<0>:f       {Compacted,F@5}
        mad (8|M0)               acc2.0<1>:f   r6.0<1;0>:f       acc2.0<1;0>:f     r32.3<0>:f       {Compacted,F@5}
        mad (8|M0)               acc3.0<1>:f   r77.0<1;0>:f      acc3.0<1;0>:f     r18.0<1>:f       {Compacted,F@5}
        mad (8|M0)               acc1.0<1>:f   r73.0<1;0>:f      acc1.0<1;0>:f     r19.0<1>:f       {Compacted}
        mad (8|M0)               r72.0<1>:f    r72.0<1;0>:f      acc0.0<1;0>:f     r19.0<1>:f       {Compacted}
        mad (8|M0)               r76.0<1>:f    r76.0<1;0>:f      acc2.0<1;0>:f     r18.0<1>:f       {Compacted}
(f1.0)  mov (8|M0)               r77.0<1>:f    acc3.0<1;1,0>:f                 
(f1.0)  mov (8|M0)               r73.0<1>:f    acc1.0<1;1,0>:f                 
// Next sub-block.
(~f1.1) goto (8|M0)                          L10424                  L10424                
L10392:
(W)     add (1|M0)               r69.7<1>:d    r69.7<0;1,0>:d    1:w              
(W)     jmpi                                 L3840                                
L10424:
        join (8|M0)                          L10616                                
// Next block: advance both group blocks by 1088 bytes.
L10440:
(W)     add (1|M0)               r68.7<1>:d    r68.7<0;1,0>:d    1:w              
(W)     addc (1|M0)              r93.0<1>:ud   r85.5<0;1,0>:ud   0x440:ud              {AccWrEn,A@1}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r68.7<0;1,0>:ud   r61.7<0;1,0>:ud  {I@2}
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r94.0<1>:ud   r85.4<0;1,0>:ud   0x440:ud              {AccWrEn}
(W)     add (1|M0)               r67.5<1>:ud   r2.0<0;1,0>:ud    r67.5<0;1,0>:ud  {I@2}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r67.6<1>:ud   r3.0<0;1,0>:ud    r67.6<0;1,0>:ud  {I@1}
(~f0.0) goto (8|M0)                          L10616                  L10616                
L10568:
(W)     mov (1|M0)               r85.4<1>:d    r94.0<0;1,0>:d                  
(W)     mov (1|M0)               r85.5<1>:d    r93.0<0;1,0>:d                  
(W)     jmpi                                 L3056                                
L10616:
        join (8|M0)                          L11448                                
// act[t][own][first + lane] = g * rcp(1 + exp2(-g * log2 e)) * u, token t's sums.
L10632:
        mul (8|M0)               r2.0<1>:f     r72.0<1;1,0>:f    -1.442695e+00:f              
(W)     mul (1|M0)               acc0.0<1>:ud  r84.5<0;1,0>:ud   r5.8<0;1,0>:uw  
(W)     mach (1|M0)              r8.0<1>:ud    r84.5<0;1,0>:ud   r5.4<0;1,0>:ud   {AccWrEn}
        sync.nop                             null                             {Compacted,A@1}
        math.exp (8|M0)          r3.0<1>:f     r2.0<1;1,0>:f                    {$8}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        add (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,$8.dst}
(W)     addc (1|M0)              r9.0<1>:ud    r7.0<0;1,0>:ud    r84.4<0;1,0>:ud  {AccWrEn,I@1}
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r3.0<1>:f     r3.0<1;1,0>:f                    {$9}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted,$11.src}
(W)     mul (1|M0)               acc0.0<1>:ud  r9.0<0;1,0>:ud    r5.6<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r12.0<1>:ud   r9.0<0;1,0>:ud    r5.3<0;1,0>:ud   {AccWrEn,$10.src}
(W)     add (1|M0)               r5.6<1>:ud    r10.0<0;1,0>:ud   r8.0<0;1,0>:ud   {Compacted,I@3}
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r5.3<0;1,0>:ud    r5.12<0;1,0>:uw  {I@2}
        mul (8|M0)               acc2.0<1>:f   r72.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$9.dst}
(W)     mach (1|M0)              r2.0<1>:d     r5.3<0;1,0>:ud    r5.6<0;1,0>:d   
(W)     addc (1|M0)              r13.0<1>:ud   r11.0<0;1,0>:ud   r61.2<0;1,0>:ud  {AccWrEn,I@3}
        mov (8|M0)               r95.0<1>:d    r68.0<1;1,0>:uw                 
        mul (8|M0)               r6.0<1>:f     acc2.0<1;1,0>:f   r76.0<1;1,0>:f   {Compacted}
(W)     mov (1|M0)               r14.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r3.0<1>:d     r12.0<0;1,0>:d    r2.0<0;1,0>:d    {Compacted,A@2}
        addc (8|M0)              r7.0<1>:ud    r13.0<0;1,0>:ud   r95.0<1;1,0>:ud  {AccWrEn,Compacted,I@3}
(W)     add (1|M0)               r13.1<1>:ud   r14.0<0;1,0>:ud   r3.0<0;1,0>:ud   {Compacted,I@2}
(W)     mov (1|M0)               r71.3<1>:d    r5.0<0;1,0>:d                   
        shl (8|M0)               r9.0<1>:d     r7.0<1;1,0>:d     2:w               {Compacted,I@3}
        add (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud  r13.1<0;1,0>:ud  {I@3}
        shr (8|M0)               r7.0<1>:ud    r7.0<1;1,0>:ud    30:w              
        addc (8|M0)              r2.0<1>:ud    r9.0<1;1,0>:ud    r71.3<0;1,0>:ud  {AccWrEn,Compacted,I@3}
        shl (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@3}
(W)     mov (1|M0)               r71.4<1>:d    r5.1<0;1,0>:d                   
        mov (8|M0)               r15.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        or (8|M0)                r8.0<1>:d     r8.0<1;1,0>:d     r7.0<1;1,0>:d    {Compacted,I@3}
        add3 (8|M0)              r10.1<2>:ud   r15.0<1;0>:ud     r8.0<1;0>:ud      r71.4<0>:ud      {I@1}
        mov (8|M0)               r10.0<2>:d    r2.0<1;1,0>:d                   
// send: store act[t][own][first + lane].
        send.ugm (8|M0)          null     r10     r6:1    0x0            0x04000584           {A@1,$12} // wr:2+1, rd:0; store.ugm.d32.a64
// With both: act[1][partner][first + lane] from the partner's sums.
(~f1.0) goto (8|M0)                          L11448                  L11448                
L11096:
        mul (8|M0)               r2.0<1>:f     r73.0<1;1,0>:f    -1.442695e+00:f              
(W)     addc (1|M0)              r7.0<1>:ud    r5.4<0;1,0>:ud    r67.4<0;1,0>:ud  {AccWrEn}
        sync.nop                             null                             {Compacted,F@1}
        math.exp (8|M0)          r3.0<1>:f     r2.0<1;1,0>:f                    {$13}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r7.0<0;1,0>:ud    r5.6<0;1,0>:uw   {I@2}
        add (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,$13.dst}
(W)     mach (1|M0)              r10.0<1>:ud   r7.0<0;1,0>:ud    r5.3<0;1,0>:ud   {AccWrEn,$12.src}
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r3.0<1>:f     r3.0<1;1,0>:f                    {$14}
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r5.3<0;1,0>:ud    r8.0<0;1,0>:uw   {I@4}
(W)     mach (1|M0)              r11.0<1>:d    r5.3<0;1,0>:ud    r8.0<0;1,0>:d   
(W)     addc (1|M0)              r12.0<1>:ud   r9.0<0;1,0>:ud    r61.2<0;1,0>:ud  {AccWrEn,I@3}
        mul (8|M0)               acc2.0<1>:f   r73.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$14.dst}
(W)     add (1|M0)               r2.0<1>:d     r10.0<0;1,0>:d    r11.0<0;1,0>:d   {Compacted,I@2}
(W)     mov (1|M0)               r13.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        mul (8|M0)               r6.0<1>:f     acc2.0<1;1,0>:f   r77.0<1;1,0>:f   {Compacted}
(W)     add (1|M0)               r5.6<1>:ud    r13.0<0;1,0>:ud   r2.0<0;1,0>:ud   {Compacted,I@1}
        addc (8|M0)              r3.0<1>:ud    r12.0<0;1,0>:ud   r95.0<1;1,0>:ud  {AccWrEn,Compacted,F@2}
        add (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud  r5.6<0;1,0>:ud   {I@2}
        shl (8|M0)               r14.0<1>:d    r3.0<1;1,0>:d     2:w               {Compacted,I@2}
        shr (8|M0)               r3.0<1>:ud    r3.0<1;1,0>:ud    30:w              
        shl (8|M0)               r16.0<1>:d    r16.0<1;1,0>:d    2:w               {Compacted,I@3}
        addc (8|M0)              r7.0<1>:ud    r14.0<1;1,0>:ud   r71.3<0;1,0>:ud  {AccWrEn,Compacted,I@3}
        or (8|M0)                r16.0<1>:d    r16.0<1;1,0>:d    r3.0<1;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r18.1<2>:ud   r22.0<1;0>:ud     r16.0<1;0>:ud     r71.4<0>:ud      {I@1}
        mov (8|M0)               r18.0<2>:d    r7.0<1;1,0>:d                   
// send: store act[1][partner][first + lane].
        send.ugm (8|M0)          null     r18     r6:1    0x0            0x04000584           {A@1,$15} // wr:2+1, rd:0; store.ugm.d32.a64
L11448:
        join (8|M0)                          L11464                                
L11464:
(W)     mov (8|M0)               r127.0<1>:f   r57.0<1;1,0>:f                   {Compacted}
// End of thread.
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L11488:
(W)     mov (16|M0)              null<1>:ud    0x2634A009:ud                             
(W)     mov (16|M0)              null<1>:ud    0x6CC5ECE8:ud                             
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
