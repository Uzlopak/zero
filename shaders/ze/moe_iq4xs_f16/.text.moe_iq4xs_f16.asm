// moe_iq4xs_f16(words, weights, counts, order, starts, y, k, n, capacity): a batch's IQ4_XS expert products on
// the matrix engine, grouped by expert. Subgroup of 8 = up to two tiles of 8 tokens x 16 output rows (two column
// tiles, lane = row), 32 values of k per step: each decoded weight tile feeds both token tiles. The activations
// come tiled (moe_tile_f16, list from entry starts[expert]): one block read per A operand. Baseline
// ../moe_iq4xs_f16.cl. SLM pairs[256]: the FP16 codebook values of two neighbouring nibbles, so one gather gives
// a ready dword of the DPAS B operand.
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
// Prologue block reads: local ids, then the arguments and work-group sizes.
(W)     send.dc0 (8|M0)          r3       r127    null:0  0x0            0x021842FD           {A@1,$1} // wr:1h+0, rd:1; oword aligned block read x2
        nop                    
        nop                    
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                              {$1.src}
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
// Prologue block reads: local ids, then the arguments and work-group sizes.
(W)     send.dc0 (8|M0)          r5       r127    null:0  0x0            0x021842FD           {A@1,$2} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r117.0<1>:ud  r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     mov (1|M0)               r119.4<1>:d   r117.7<0;1,0>:d                  {A@1}
(W)     shl (1|M0)               r118.1<1>:d   r117.1<0;1,0>:d   4:w               {Compacted}
(W)     shl (1|M0)               r118.3<1>:d   r119.4<0;1,0>:d   2:w               {I@2}
(W)     shr (1|M0)               r118.0<1>:ud  r119.4<0;1,0>:ud  30:w              
        sync.nop                             null                             {Compacted,$0.dst}
(W)     addc (1|M0)              r2.0<1>:ud    r118.3<0;1,0>:ud  r4.4<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$1.dst}
(W)     mov (1|M0)               r6.0<2>:f     r2.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r6.1<2>:ud    r3.0<0;0>:ud      r118.0<0;0>:ud    r4.5<0>:ud       {I@1}
// Load counts[expert]: a work-group whose first token is past it leaves before the table fill and its barrier (uniform across the group, so no barrier is left waiting).
(W)     send.ugm (1|M0)          r124     r6      null:0  0x0            0x02108580           {A@1,$3} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r118.1<0;1,0>:ud  r124.0<0;1,0>:ud {$3.dst}
(~f0.0) goto (8|M0)                          L16680                  L16680                
L448:
        cmp (8|M0)    (lt)f1.1   null<1>:uw    r1.0<1;1,0>:uw    0x100:uw             
// Fill pairs[e] for e = local id + 64m (m = 0..3).
(~f1.1) goto (8|M0)                          L1488                  L1488                
L480:
        and (8|M0)               r2.0<1>:w     r1.0<1;1,0>:w     15:w              
(W)     mov (1|M0)               r2.4<1>:f     5.310016e-16:f                              
        cmp (8|M0)    (lt)f0.1   null<1>:uw    r2.0<1;1,0>:uw    0xC:uw              {I@1}
        cmp (8|M0)    (lt)f1.0   null<1>:uw    r2.0<1;1,0>:uw    0x8:uw             
        shr (8|M0)               r6.0<1>:uw    r1.0<1;1,0>:uw    1:w              
(W)     mov (1|M0)               r3.8<1>:hf    0x18:hf                             
        cmp (8|M0)    (lt)f0.0   null<1>:uw    r1.0<1;1,0>:uw    0xC0:uw             
        cmp (8|M0)    (lt)f1.1   null<1>:uw    r1.0<1;1,0>:uw    0x80:uw             
(f0.1)  sel (8|M0)               r7.0<1>:d     r2.4<0;1,0>:d     1901675829:d               {F@2}
(f1.0)  mov (8|M0)               r7.0<1>:f     0xF6EADDCF:f                               {I@1}
        cmp (8|M0)    (lt)f0.1   null<1>:uw    r2.0<1;1,0>:uw    0x4:uw             
        cmp (8|M0)    (lt)f1.0   null<1>:uw    r1.0<1;1,0>:uw    0x40:uw              {F@1}
        shl (8|M0)               r3.0<1>:w     r1.0<1;1,0>:w     3:w              
        bfn.0x78 (8|M0)          r11.0<1>:uw   r6.0<1;0>:uw      r3.8<0;0>:w       24:w               // (~s0|~s1)^~s2
(f0.0)  sel (8|M0)               r10.0<1>:d    r2.4<0;1,0>:d     1901675829:d              
(f0.1)  mov (8|M0)               r7.0<1>:f     0xBFAD9881:f                              
        bfn.0x78 (8|M0)          r8.0<1>:uw    r3.0<1;0>:uw      r3.8<0;0>:w       24:w               {I@3} // (~s0|~s1)^~s2
(f1.1)  mov (8|M0)               r10.0<1>:f    0xF6EADDCF:f                               {I@2}
        mov (8|M0)               r72.0<1>:d    r11.0<1;1,0>:uw                 
(f1.0)  mov (8|M0)               r10.0<1>:f    0xBFAD9881:f                              
        shl (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     r8.0<1;1,0>:uw   {A@2}
        shl (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    r72.0<1;1,0>:d   {Compacted,A@1}
        asr (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     24:w               {Compacted,I@2}
        asr (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    24:w               {Compacted,I@2}
        mov (8|M0)               r9.0<1>:f     r7.0<1;1,0>:d                    {Compacted,I@2}
        mov (8|M0)               r7.0<1>:f     r10.0<1;1,0>:d                   {Compacted,I@1}
        mov (8|M0)               r13.0<1>:hf   r9.0<1;1,0>:f                    {F@2}
        shl (8|M0)               r10.0<1>:w    r1.0<1;1,0>:w     2:w               {F@2}
        mov (8|M0)               r8.0<2>:hf    r7.0<1;1,0>:f                   
        mov (8|M0)               r12.0<1>:ud   r10.0<1;1,0>:uw                  {I@1}
        mov (8|M0)               r9.1<2>:uw    r8.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r9.0<2>:uw    r13.0<1;1,0>:uw                 
        mov (8|M0)               r2.8<1>:hf    r13.8<1;1,0>:hf                 
// Store pairs[e].
        send.slm (8|M0)          null     r12     r9:1    0x0            0x02000504           {A@1,$4} // wr:1+1, rd:0; store.slm.d32.a32
(~f0.0) goto (8|M0)                          L1488                  L1488                
L1000:
(W)     mov (1|M0)               r2.0<1>:f     5.310016e-16:f                              
        mov (8|M0)               r73.0<1>:d    r10.0<1;1,0>:uw                 
(f1.1)  sel (8|M0)               r3.0<1>:d     r2.0<0;1,0>:d     1901675829:d               {F@1}
(f1.0)  mov (8|M0)               r3.0<1>:f     0xF6EADDCF:f                               {I@1}
        add (8|M0)               r10.0<1>:d    r73.0<1;1,0>:d    256:w               {Compacted}
        shl (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     r72.0<1;1,0>:d   {Compacted,F@1}
        mov (8|M0)               r9.8<1>:hf    r13.8<1;1,0>:hf                  {$4.src}
        asr (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     24:w               {Compacted,I@1}
        mov (8|M0)               r6.0<1>:f     r3.0<1;1,0>:d                    {Compacted,I@1}
        mov (8|M0)               r7.0<2>:hf    r6.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r8.1<2>:uw    r7.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r8.0<2>:uw    r13.0<1;1,0>:uw                 
// Store pairs[e].
        send.slm (8|M0)          null     r10     r8:1    0x0            0x02000504           {A@1,$5} // wr:1+1, rd:0; store.slm.d32.a32
(~f1.1) goto (8|M0)                          L1488                  L1488                
L1192:
(W)     mov (1|M0)               r2.0<1>:f     5.310016e-16:f                              
        or (8|M0)                r9.0<1>:d     r73.0<1;1,0>:d    512:w               {Compacted}
(f1.0)  sel (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     1901675829:d               {F@1}
        mov (8|M0)               r8.8<1>:hf    r13.8<1;1,0>:hf                  {$5.src}
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   r72.0<1;1,0>:d  
        shr (8|M0)               r3.0<1>:ud    r3.0<1;1,0>:ud    24:w               {I@1}
        mov (8|M0)               r6.0<2>:hf    r3.0<1;1,0>:ud                   {I@1}
        mov (8|M0)               r7.1<2>:uw    r6.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r7.0<2>:uw    r13.0<1;1,0>:uw                 
// Store pairs[e].
        send.slm (8|M0)          null     r9      r7:1    0x0            0x02000504           {A@1,$6} // wr:1+1, rd:0; store.slm.d32.a32
(~f1.0) goto (8|M0)                          L1488                  L1488                
L1360:
(W)     mov (1|M0)               r2.0<1>:f     0x71594535:f                              
        or (8|M0)                r7.0<1>:d     r73.0<1;1,0>:d    768:w               {Compacted,$6.src}
        shl (8|M0)               r3.0<1>:d     r2.0<0;1,0>:d     r72.0<1;1,0>:d   {Compacted,F@1}
        mov (8|M0)               r8.0<2>:uw    r13.0<1;1,0>:uw                 
        shr (8|M0)               r3.0<1>:ud    r3.0<1;1,0>:ud    24:w               {I@2}
        mov (8|M0)               r6.0<2>:hf    r3.0<1;1,0>:ud                   {I@1}
        mov (8|M0)               r13.8<1>:uw   r6.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r8.1<2>:uw    r13.8<1;1,0>:uw                  {I@1}
// Store pairs[e].
        send.slm (8|M0)          null     r7      r8:1    0x0            0x02000504           {A@1,$7} // wr:1+1, rd:0; store.slm.d32.a32
L1488:
        join (8|M0)                          L16680                                
L1504:
// SLM fence, then the barrier: the table is complete.
(W)     send.slm (1|M0)          r2       r117    null:0  0x0            0x0210001F           {$8} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted}
(W)     mov (2|M0)               r3.10<1>:ub   r117.11<0;1,0>:ub                {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$8.dst}
// Signal the work-group barrier.
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$9} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     shl (1|M0)               r5.7<1>:d     r117.6<0;1,0>:d   7:w               {$2.dst}
(W)     shl (1|M0)               r6.0<1>:d     r117.8<0;1,0>:ub  4:w              
(W)     add (1|M0)               r118.2<1>:d   r5.7<0;1,0>:d     r6.0<0;1,0>:d    {I@1}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r118.2<0;1,0>:ud  r5.5<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L16680                  L16680                
L1672:
(W)     addc (1|M0)              r2.0<1>:ud    r118.3<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn}
(W)     add3 (1|M0)              r119.5<1>:d   r124.0<0;0>:d     -r118.1<0;0>:d    7:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$9.src}
(W)     mov (1|M0)               r6.0<2>:f     r2.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r6.1<2>:ud    r3.0<0;0>:ud      r118.0<0;0>:ud    r5.1<0>:ud       {I@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r119.4<0;1,0>:ud  r5.12<0;1,0>:uw 
        sync.allrd                           ($6,$7)                
// Load starts[expert]: where the list's tiles begin (the group's tile 0 is entry starts + base).
(W)     send.ugm (1|M0)          r7       r6      null:0  0x0            0x02108580           {A@1,$10} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mach (1|M0)              r9.0<1>:ud    r119.4<0;1,0>:ud  r5.6<0;1,0>:ud   {AccWrEn,$4.src}
(W)     mov (8|M0)               r125.0<1>:w   0x76543210:v                              
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$5.src}
(W)     mov (1|M0)               r118.7<1>:d   r4.0<0;1,0>:d                   
(W)     addc (1|M0)              r10.0<1>:ud   r8.0<0;1,0>:ud    r118.1<0;1,0>:ud {AccWrEn,I@2}
(W)     shr (1|M0)               r8.0<1>:ud    r5.4<0;1,0>:ud    1:w              
(W)     shl (1|M0)               r3.0<1>:d     r10.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r119.0<1>:ud  r3.0<0;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     add (1|M0)               r5.7<1>:ud    r11.0<0;1,0>:ud   r9.0<0;1,0>:ud   {Compacted,I@2}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$10.src}
(W)     shr (1|M0)               r2.0<1>:ud    r10.0<0;1,0>:ud   30:w              
(W)     shr (1|M0)               r4.6<1>:ud    r5.4<0;1,0>:ud    5:w              
(W)     shl (1|M0)               r2.1<1>:d     r5.7<0;1,0>:d     2:w               {I@4}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r4.6<0;1,0>:d     0:w               {I@2}
(W)     or (1|M0)                r3.1<1>:d     r2.1<0;1,0>:d     r2.0<0;1,0>:d    {Compacted,I@2}
(W)     mov (1|M0)               r118.6<1>:d   r4.1<0;1,0>:d                   
(W)     add3 (1|M0)              r4.4<1>:ud    r6.0<0;0>:ud      r3.1<0;0>:ud      r4.7<0>:ud       {I@2}
(W)     shr (1|M0)               r119.3<1>:ud  r119.5<0;1,0>:ud  3:w              
(W)     add (1|M0)               r118.0<1>:d   r124.0<0;1,0>:d   -r118.1<0;1,0>:d {Compacted}
(W)     mov (1|M0)               r126.0<2>:f   r119.0<0;1,0>:f                  {Compacted}
(W)     mov (1|M0)               r126.1<2>:d   r4.4<0;1,0>:d                    {I@3}
(W)     addc (1|M0)              r12.0<1>:ud   r7.0<0;1,0>:ud    r118.1<0;1,0>:ud {AccWrEn,$10.dst}
(W)     mov (1|M0)               r13.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r12.0<0;1,0>:ud   r8.0<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r10.0<1>:ud   r12.0<0;1,0>:ud   r8.0<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r8.0<0;1,0>:ud    r13.0<0;1,0>:uw  {I@4}
(W)     mach (1|M0)              r2.0<1>:d     r8.0<0;1,0>:ud    r13.0<0;1,0>:d  
(W)     mov (1|M0)               r119.2<1>:ud  r9.0<0;1,0>:ud                   {I@3}
(W)     add (1|M0)               r119.1<1>:d   r10.0<0;1,0>:d    r2.0<0;1,0>:d    {Compacted,I@2}
(~f1.1) goto (8|M0)                          L2608                  L2608                
L2208:
        mov (8|M0)               r45.0<1>:ud   0x0:ud                             
        mov (8|M0)               r46.0<1>:ud   0x0:ud                             
        mov (8|M0)               r47.0<1>:ud   0x0:ud                             
        mov (8|M0)               r48.0<1>:ud   0x0:ud                             
        mov (8|M0)               r49.0<1>:ud   0x0:ud                             
        mov (8|M0)               r50.0<1>:ud   0x0:ud                             
        mov (8|M0)               r51.0<1>:ud   0x0:ud                             
        mov (8|M0)               r52.0<1>:ud   0x0:ud                             
        mov (8|M0)               r37.0<1>:ud   0x0:ud                             
        mov (8|M0)               r38.0<1>:ud   0x0:ud                             
        mov (8|M0)               r39.0<1>:ud   0x0:ud                             
        mov (8|M0)               r40.0<1>:ud   0x0:ud                             
        mov (8|M0)               r41.0<1>:ud   0x0:ud                             
        mov (8|M0)               r42.0<1>:ud   0x0:ud                             
        mov (8|M0)               r43.0<1>:ud   0x0:ud                             
        mov (8|M0)               r44.0<1>:ud   0x0:ud                             
        mov (8|M0)               r29.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r30.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r31.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r32.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r33.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r34.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r35.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r36.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r21.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r22.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r23.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r24.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r25.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r26.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r27.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r28.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L2608                  L8208                
L2608:
        join (8|M0)                          L8208                                
L2624:
(W)     mul (1|M0)               acc0.0<1>:ud  r119.4<0;1,0>:ud  r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r7.0<1>:ud    r119.4<0;1,0>:ud  r5.5<0;1,0>:ud   {AccWrEn}
(W)     shr (1|M0)               r2.0<1>:ud    r5.4<0;1,0>:ud    8:w              
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        mov (8|M0)               r10.0<1>:d    r125.0<1;1,0>:uw                
(W)     addc (1|M0)              r8.0<1>:ud    r6.0<0;1,0>:ud    r118.2<0;1,0>:ud {AccWrEn,I@2}
(W)     mul (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     136:w               {Compacted}
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r11.0<1>:ud   r8.0<0;1,0>:ud    r10.0<1;1,0>:ud  {AccWrEn,Compacted,I@3}
(W)     add (1|M0)               r3.1<1>:ud    r9.0<0;1,0>:ud    r7.0<0;1,0>:ud   {Compacted,I@2}
(W)     or (1|M0)                r5.7<1>:d     r118.2<0;1,0>:d   8:w              
        add (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud  r3.1<0;1,0>:ud   {I@2}
        mul (8|M0)               acc0.0<1>:ud  r11.0<1;1,0>:ud   r3.0<0;1,0>:uw  
        mach (8|M0)              r14.0<1>:ud   r11.0<1;1,0>:ud   r3.0<0;1,0>:ud   {AccWrEn,Compacted}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r119.3<0;1,0>:d   0:w              
        mov (8|M0)               r13.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r3.0<0;1,0>:ud    r12.0<2;1,0>:uw  {I@5}
        mach (8|M0)              r2.0<1>:d     r3.0<0;1,0>:ud    r12.0<1;1,0>:d  
        addc (8|M0)              r6.0<1>:ud    r11.0<1;1,0>:ud   0x8:ud              {AccWrEn,Compacted}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r119.5<0;1,0>:ud  0xF:uw             
        add (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud  r12.0<1;1,0>:ud 
        mul (8|M0)               acc0.0<1>:ud  r6.0<1;1,0>:ud    r3.0<0;1,0>:uw   {I@3}
        mach (8|M0)              r9.0<1>:ud    r6.0<1;1,0>:ud    r3.0<0;1,0>:ud   {AccWrEn,Compacted}
(W)     shl (1|M0)               r118.5<1>:d   r5.4<0;1,0>:d     4:w              
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r3.0<0;1,0>:ud    r7.0<2;1,0>:uw   {I@5}
        mach (8|M0)              r10.0<1>:d    r3.0<0;1,0>:ud    r7.0<1;1,0>:d   
(W)     shr (1|M0)               r118.4<1>:ud  r5.4<0;1,0>:ud    28:w              
(W)     mov (1|M0)               r118.3<1>:d   r4.2<0;1,0>:d                   
(W)     mov (1|M0)               r4.7<1>:d     r4.3<0;1,0>:d                   
(W)     mov (1|M0)               r4.5<1>:d     15:w                              
(W)     mov (1|M0)               r4.1<1>:f     0xF0F0F0F:f                              
        mov (8|M0)               r109.0<1>:f   r62.0<0;1,0>:f                   {Compacted}
        mov (8|M0)               r110.0<1>:d   r62.1<0;1,0>:d                  
        mov (8|M0)               r111.0<1>:d   r62.2<0;1,0>:d                  
        mov (8|M0)               r112.0<1>:d   r62.3<0;1,0>:d                  
        mov (8|M0)               r113.0<1>:d   r62.4<0;1,0>:d                  
        mov (8|M0)               r114.0<1>:d   r62.5<0;1,0>:d                  
        mov (8|M0)               r115.0<1>:d   r62.6<0;1,0>:d                  
        mov (8|M0)               r116.0<1>:d   r62.7<0;1,0>:d                  
        mov (8|M0)               r101.0<1>:f   r63.0<0;1,0>:f                   {Compacted}
        mov (8|M0)               r102.0<1>:d   r63.1<0;1,0>:d                  
        mov (8|M0)               r103.0<1>:d   r63.2<0;1,0>:d                  
        mov (8|M0)               r104.0<1>:d   r63.3<0;1,0>:d                  
        mov (8|M0)               r105.0<1>:d   r63.4<0;1,0>:d                  
        mov (8|M0)               r106.0<1>:d   r63.5<0;1,0>:d                  
        mov (8|M0)               r107.0<1>:d   r63.6<0;1,0>:d                  
        mov (8|M0)               r108.0<1>:d   r63.7<0;1,0>:d                  
        mov (8|M0)               r93.0<1>:f    r65.0<0;1,0>:f                   {Compacted}
        mov (8|M0)               r94.0<1>:d    r65.1<0;1,0>:d                  
        mov (8|M0)               r95.0<1>:d    r65.2<0;1,0>:d                  
        mov (8|M0)               r96.0<1>:d    r65.3<0;1,0>:d                  
        mov (8|M0)               r97.0<1>:d    r65.4<0;1,0>:d                  
        mov (8|M0)               r98.0<1>:d    r65.5<0;1,0>:d                  
        mov (8|M0)               r99.0<1>:d    r65.6<0;1,0>:d                  
        mov (8|M0)               r100.0<1>:d   r65.7<0;1,0>:d                  
        mov (8|M0)               r85.0<1>:f    r68.0<0;1,0>:f                   {Compacted}
        mov (8|M0)               r86.0<1>:d    r68.1<0;1,0>:d                  
        mov (8|M0)               r87.0<1>:d    r68.2<0;1,0>:d                  
        mov (8|M0)               r88.0<1>:d    r68.3<0;1,0>:d                  
        mov (8|M0)               r89.0<1>:d    r68.4<0;1,0>:d                  
        mov (8|M0)               r90.0<1>:d    r68.5<0;1,0>:d                  
        mov (8|M0)               r91.0<1>:d    r68.6<0;1,0>:d                  
        mov (8|M0)               r92.0<1>:d    r68.7<0;1,0>:d                  
        mov (8|M0)               r45.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r46.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r47.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r48.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r49.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r50.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r51.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r52.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r29.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r30.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r31.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r32.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r33.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r34.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r35.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r36.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r37.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r38.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r39.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r40.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r41.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r42.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r43.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r44.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r21.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r22.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r23.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r24.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r25.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r26.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r27.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r28.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r4.0<1>:d     0:w                              
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r5.7<0;1,0>:ud    r5.5<0;1,0>:ud  
        mov (8|M0)               r123.0<1>:f   r13.0<1;1,0>:f                   {Compacted}
        add (8|M0)               r122.0<1>:d   r14.0<1;1,0>:d    r2.0<1;1,0>:d    {Compacted}
        mov (8|M0)               r121.0<1>:f   r8.0<1;1,0>:f                    {Compacted}
        add (8|M0)               r120.0<1>:d   r9.0<1;1,0>:d     r10.0<1;1,0>:d   {Compacted}
// Loop over k / 32 steps: the live token tiles' A operands (two block reads each), then per column tile its 32 weights.
L3856:
(f1.1)  goto (8|M0)                          L4656                  L4656                
L3872:
(W)     shl (1|M0)               r2.0<1>:d     r4.0<0;1,0>:d     7:w               {Compacted,I@5}
(W)     addc (1|M0)              r3.0<1>:ud    r119.2<0;1,0>:ud  r2.0<0;1,0>:ud   {AccWrEn,I@1}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r3.2<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     add (1|M0)               r3.1<1>:ud    r6.0<0;1,0>:ud    r119.1<0;1,0>:ud {I@2}
(W)     shr (1|M0)               r5.7<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r15.0<1>:ud   r3.2<0;1,0>:ud    r118.7<0;1,0>:ud {AccWrEn,I@3}
(W)     shl (1|M0)               r7.0<1>:d     r3.1<0;1,0>:d     2:w               {Compacted,I@3}
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$12.src}
(W)     or (1|M0)                r8.0<1>:d     r7.0<0;1,0>:d     r5.7<0;1,0>:d    {Compacted,A@1}
(W)     mov (1|M0)               r10.0<2>:f    r15.0<0;1,0>:f                   {Compacted}
(W)     add3 (1|M0)              r5.0<1>:ud    r9.0<0;0>:ud      r8.0<0;0>:ud      r118.6<0>:ud     {I@1}
(W)     mov (1|M0)               r10.1<2>:d    r5.0<0;1,0>:d                    {I@1}
(W)     mov (2|M0)               r2.0<1>:f     r10.0<1;1,0>:f                   {Compacted,A@1}
(W)     addc (1|M0)              r6.0<1>:ud    r2.0<0;1,0>:ud    0x80:ud              {AccWrEn,F@1}
// Block read of one A operand of a token tile (8 GRF, dword i * 8 + l = entry i's pair l): the low operand at tile + g * 128, the high 64 dwords on.
(W)     send.ugm (1|M0)          r101     r2      null:0  0x0            0x0240E580           {$14} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     add (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud  r2.1<0;1,0>:ud  
(W)     addc (1|M0)              r3.0<1>:ud    r15.0<0;1,0>:ud   0x100:ud              {AccWrEn}
        sync.allrd                           ($0,$13)                
(W)     mov (1|M0)               r12.0<1>:f    r6.0<0;1,0>:f                    {Compacted,I@3}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r3.2<2>:d     r3.0<0;1,0>:d                    {I@2}
(W)     add (1|M0)               r3.3<2>:ud    r7.0<0;1,0>:ud    r5.0<0;1,0>:ud   {Compacted,I@2}
(W)     mov (1|M0)               r12.1<1>:ud   r11.0<0;1,0>:ud                 
(W)     mov (2|M0)               r8.0<1>:ud    r3.2<1;1,0>:ud                   {I@2}
// Block read of one A operand of a token tile (8 GRF, dword i * 8 + l = entry i's pair l): the low operand at tile + g * 128, the high 64 dwords on.
(W)     send.ugm (1|M0)          r105     r12     null:0  0x0            0x0240E580           {A@1,$0} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     addc (1|M0)              r9.0<1>:ud    r8.0<0;1,0>:ud    0x80:ud              {AccWrEn,I@1}
// Block read of one A operand of a token tile (8 GRF, dword i * 8 + l = entry i's pair l): the low operand at tile + g * 128, the high 64 dwords on.
(W)     send.ugm (1|M0)          r85      r8      null:0  0x0            0x0240E580           {$1} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     add (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud  r8.1<0;1,0>:ud  
        sync.nop                             null                             {Compacted,$14.src}
(W)     mov (1|M0)               r2.0<1>:f     r9.0<0;1,0>:f                    {Compacted,I@2}
(W)     mov (1|M0)               r2.1<1>:ud    r10.0<0;1,0>:ud                  {I@1}
// Block read of one A operand of a token tile (8 GRF, dword i * 8 + l = entry i's pair l): the low operand at tile + g * 128, the high 64 dwords on.
(W)     send.ugm (1|M0)          r89      r2      null:0  0x0            0x0240E580           {A@1,$3} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(~f0.1) goto (8|M0)                          L4656                  L4656                
L4312:
(W)     addc (1|M0)              r2.0<1>:ud    r15.0<0;1,0>:ud   r118.5<0;1,0>:ud {AccWrEn,$3.src}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r2.2<2>:d     r2.0<0;1,0>:d                    {I@2}
(W)     add3 (1|M0)              r2.1<1>:ud    r3.0<0;0>:ud      r5.0<0;0>:ud      r118.4<0>:ud     {I@2}
(W)     mov (1|M0)               r2.3<2>:d     r2.1<0;1,0>:d                    {I@1}
(W)     mov (2|M0)               r6.0<1>:ud    r2.2<1;1,0>:ud                   {I@1}
(W)     addc (1|M0)              r7.0<1>:ud    r6.0<0;1,0>:ud    0x80:ud              {AccWrEn,I@1}
// Block read of one A operand of a token tile (8 GRF, dword i * 8 + l = entry i's pair l): the low operand at tile + g * 128, the high 64 dwords on.
(W)     send.ugm (1|M0)          r109     r6      null:0  0x0            0x0240E580           {$11} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     add (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud  r6.1<0;1,0>:ud   {$1.src}
(W)     addc (1|M0)              r10.0<1>:ud   r2.0<0;1,0>:ud    0x100:ud              {AccWrEn}
(W)     mov (1|M0)               r9.0<1>:f     r7.0<0;1,0>:f                    {Compacted,I@3}
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r3.0<2>:f     r10.0<0;1,0>:f                   {Compacted,I@2}
(W)     add (1|M0)               r3.1<2>:ud    r11.0<0;1,0>:ud   r2.1<0;1,0>:ud   {I@1}
(W)     mov (1|M0)               r9.1<1>:ud    r8.0<0;1,0>:ud                  
        sync.nop                             null                             {Compacted,$0.src}
(W)     mov (2|M0)               r12.0<1>:f    r3.0<1;1,0>:f                    {Compacted,A@1}
        sync.nop                             null                             {Compacted,I@1}
// Block read of one A operand of a token tile (8 GRF, dword i * 8 + l = entry i's pair l): the low operand at tile + g * 128, the high 64 dwords on.
(W)     send.ugm (1|M0)          r113     r9      null:0  0x0            0x0240E580           {$12} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     addc (1|M0)              r13.0<1>:ud   r12.0<0;1,0>:ud   0x80:ud              {AccWrEn,F@1}
// Block read of one A operand of a token tile (8 GRF, dword i * 8 + l = entry i's pair l): the low operand at tile + g * 128, the high 64 dwords on.
(W)     send.ugm (1|M0)          r93      r12     null:0  0x0            0x0240E580           {$13} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     add (1|M0)               r14.0<1>:ud   acc0.0<0;1,0>:ud  r12.1<0;1,0>:ud 
        sync.nop                             null                             {Compacted,$11.src}
(W)     mov (1|M0)               r6.0<1>:f     r13.0<0;1,0>:f                   {Compacted,I@2}
(W)     mov (1|M0)               r6.1<1>:ud    r14.0<0;1,0>:ud                  {I@1}
// Block read of one A operand of a token tile (8 GRF, dword i * 8 + l = entry i's pair l): the low operand at tile + g * 128, the high 64 dwords on.
(W)     send.ugm (1|M0)          r97      r6      null:0  0x0            0x0240E580           {A@1,$15} // wr:1+0, rd:4; load.ugm.d32x32t.a64
L4656:
        join (8|M0)                          L8208                                
L4672:
(W)     shr (1|M0)               r2.1<1>:ud    r4.0<0;1,0>:ud    3:w               {$3.src}
(W)     and (1|M0)               r2.0<1>:d     r4.0<0;1,0>:d     7:w               {Compacted}
(W)     mul (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     136:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r2.0<0;1,0>:d     4:w               {Compacted,I@2}
(W)     addc (1|M0)              r53.0<1>:ud   r118.3<0;1,0>:ud  r3.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     shl (1|M0)               r4.3<1>:d     r2.0<0;1,0>:d     2:w               {Compacted}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$15.src}
        addc (8|M0)              r55.0<1>:ud   r53.0<0;1,0>:ud   r123.0<1;1,0>:ud {AccWrEn,Compacted,I@3}
(W)     add (1|M0)               r5.1<1>:ud    r6.0<0;1,0>:ud    r4.7<0;1,0>:ud   {I@2}
(W)     shl (1|M0)               r4.2<1>:d     r2.0<0;1,0>:d     1:w               {Compacted}
        add3 (8|M0)              r54.0<1>:ud   acc0.0<1;0>:ud    r5.1<0;0>:ud      r122.0<1>:ud     {I@2}
        addc (8|M0)              r7.0<1>:ud    r55.0<1;1,0>:ud   0x8:ud              {AccWrEn,Compacted}
        sync.nop                             null                             {Compacted,$1.src}
        add (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud  r54.0<1;1,0>:ud  {I@2}
        addc (8|M0)              r70.0<1>:ud   r7.0<1;1,0>:ud    r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        add (8|M0)               r69.0<1>:ud   acc0.0<1;1,0>:ud  r8.0<1;1,0>:ud   {I@2}
// Skip a column tile past n.
(f1.1)  goto (8|M0)                          L6448                  L6448                
L4864:
        sync.nop                             null                             {Compacted,$12.src}
        mov (8|M0)               r8.0<2>:d     r70.0<1;1,0>:d                   {I@3}
        mov (8|M0)               r8.1<2>:d     r69.0<1;1,0>:d                   {I@3}
        mov (8|M0)               r2.0<2>:d     r55.0<1;1,0>:d                  
        sync.allrd                           ($0,$13)                
// Load the sub-block's 16 nibble bytes (4 dwords per lane, lane = row).
        send.ugm (8|M0)          r10      r8      null:0  0x0            0x04403580           {A@2,$4} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r2.1<2>:d     r54.0<1;1,0>:d                  
// Load the block header in one 8-byte load: d (half), the 16 high scale bits, then the 32 bits of low scale nibbles.
        send.ugm (8|M0)          r6       r2      null:0  0x0            0x04201580           {A@1,$5} // wr:2+0, rd:2; load.ugm.d32x2.a64
        and (8|M0)               r14.0<1>:d    r10.0<1;1,0>:d    252645135:d               {$4.dst}
        shr (8|M0)               r15.0<1>:ud   r10.0<1;1,0>:ud   4:w              
        shr (8|M0)               acc0.0<1>:ud  r14.0<1;1,0>:ud   4:w               {I@2}
        and (8|M0)               r16.0<1>:d    r15.0<1;1,0>:d    252645135:d               {I@2}
        shr (8|M0)               r9.0<1>:ud    r11.0<1;1,0>:ud   4:w              
        bfn.0xEA (8|M0)          r14.0<1>:ud   acc0.0<1;0>:ud    r10.0<1;0>:ud     r4.1<0>:ud       // s0|s1&s2
        shr (8|M0)               acc0.0<1>:ud  r16.0<1;1,0>:ud   4:w               {I@3}
        and (8|M0)               r8.0<1>:d     r11.0<1;1,0>:d    252645135:d              
        shl (8|M0)               r18.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted,I@3}
        bfn.0xEA (8|M0)          r17.0<1>:ud   acc0.0<1;0>:ud    r15.0<1;0>:ud     r4.1<0>:ud       // s0|s1&s2
        shr (8|M0)               r14.0<1>:ud   r14.0<1;1,0>:ud   14:w              
        and (8|M0)               r15.0<1>:d    r9.0<1;1,0>:d     252645135:d              
        shr (8|M0)               acc0.0<1>:ud  r8.0<1;1,0>:ud    4:w               {I@5}
        and (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    1020:w               {Compacted,I@3}
        shr (8|M0)               acc2.0<1>:ud  r15.0<1;1,0>:ud   4:w               {I@3}
// SLM gather pairs[two nibbles]: one dword of B (two FP16 weights).
        send.slm (8|M0)          r78      r14     null:0  0x0            0x02100500           {A@2,$6} // wr:1+0, rd:1; load.slm.d32.a32
        shl (8|M0)               r2.0<1>:d     r17.0<1;1,0>:d    2:w               {Compacted,$5.src}
        shr (8|M0)               r3.0<1>:ud    r17.0<1;1,0>:ud   14:w              
        bfn.0xEA (8|M0)          r8.0<1>:ud    acc0.0<1;0>:ud    r11.0<1;0>:ud     r4.1<0>:ud       // s0|s1&s2
        bfn.0xEA (8|M0)          r14.0<1>:ud   acc2.0<1;0>:ud    r9.0<1;0>:ud      r4.1<0>:ud       {$6.src} // s0|s1&s2
        and (8|M0)               r9.0<1>:d     r12.0<1;1,0>:d    252645135:d              
        and (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     1020:w               {Compacted,I@5}
        and (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     1020:w               {Compacted,I@5}
        shl (8|M0)               r16.0<1>:d    r8.0<1;1,0>:d     2:w               {Compacted,I@5}
        shr (8|M0)               acc0.0<1>:ud  r9.0<1;1,0>:ud    4:w               {I@4}
// SLM gather pairs[two nibbles]: one dword of B (two FP16 weights).
        send.slm (8|M0)          r69      r2      null:0  0x0            0x02100500           {A@4,$7} // wr:1+0, rd:1; load.slm.d32.a32
// SLM gather pairs[two nibbles]: one dword of B (two FP16 weights).
        send.slm (8|M0)          r70      r3      null:0  0x0            0x02100500           {A@3,$8} // wr:1+0, rd:1; load.slm.d32.a32
        and (8|M0)               r16.0<1>:d    r16.0<1;1,0>:d    1020:w               {Compacted,I@2}
        shl (8|M0)               r2.0<1>:d     r14.0<1;1,0>:d    2:w               {Compacted,$7.src}
        bfn.0xEA (8|M0)          r9.0<1>:ud    acc0.0<1;0>:ud    r12.0<1;0>:ud     r4.1<0>:ud       // s0|s1&s2
        shr (8|M0)               r3.0<1>:ud    r14.0<1;1,0>:ud   14:w               {$8.src}
        and (8|M0)               r14.0<1>:d    r13.0<1;1,0>:d    252645135:d              
// SLM gather pairs[two nibbles]: one dword of B (two FP16 weights).
        send.slm (8|M0)          r79      r16     null:0  0x0            0x02100500           {A@5,$9} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$9.src}
        shl (8|M0)               r16.0<1>:d    r9.0<1;1,0>:d     2:w               {Compacted,I@3}
        shr (8|M0)               acc0.0<1>:ud  r14.0<1;1,0>:ud   4:w               {I@2}
        shr (8|M0)               r15.0<1>:ud   r12.0<1;1,0>:ud   4:w              
        and (8|M0)               r16.0<1>:d    r16.0<1;1,0>:d    1020:w               {Compacted,I@3}
        bfn.0xEA (8|M0)          r14.0<1>:ud   acc0.0<1;0>:ud    r13.0<1;0>:ud     r4.1<0>:ud       // s0|s1&s2
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    14:w              
        and (8|M0)               r17.0<1>:d    r15.0<1;1,0>:d    252645135:d               {I@4}
// SLM gather pairs[two nibbles]: one dword of B (two FP16 weights).
        send.slm (8|M0)          r81      r16     null:0  0x0            0x02100500           {A@4,$10} // wr:1+0, rd:1; load.slm.d32.a32
        shr (8|M0)               r9.0<1>:ud    r9.0<1;1,0>:ud    14:w              
        sync.nop                             null                             {Compacted,$10.src}
        shl (8|M0)               r16.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted,I@4}
        shr (8|M0)               r14.0<1>:ud   r14.0<1;1,0>:ud   14:w              
        and (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     1020:w               {Compacted,I@5}
        shr (8|M0)               acc0.0<1>:ud  r17.0<1;1,0>:ud   4:w               {I@5}
        and (8|M0)               r18.0<1>:d    r18.0<1;1,0>:d    1020:w               {Compacted}
        and (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     1020:w               {Compacted,I@6}
        and (8|M0)               r16.0<1>:d    r16.0<1;1,0>:d    1020:w               {Compacted,I@6}
        and (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    1020:w               {Compacted,I@6}
// SLM gather pairs[two nibbles]: one dword of B (two FP16 weights).
        send.slm (8|M0)          r80      r8      null:0  0x0            0x02100500           {A@6,$4} // wr:1+0, rd:1; load.slm.d32.a32
        bfn.0xEA (8|M0)          r8.0<1>:ud    acc0.0<1;0>:ud    r15.0<1;0>:ud     r4.1<0>:ud       {$4.src} // s0|s1&s2
        shr (8|M0)               r15.0<1>:ud   r13.0<1;1,0>:ud   4:w              
// SLM gather pairs[two nibbles]: one dword of B (two FP16 weights).
        send.slm (8|M0)          r77      r18     null:0  0x0            0x02100500           {A@6,$2} // wr:1+0, rd:1; load.slm.d32.a32
// SLM gather pairs[two nibbles]: one dword of B (two FP16 weights).
        send.slm (8|M0)          r82      r9      null:0  0x0            0x02100500           {A@5,$14} // wr:1+0, rd:1; load.slm.d32.a32
// SLM gather pairs[two nibbles]: one dword of B (two FP16 weights).
        send.slm (8|M0)          r83      r16     null:0  0x0            0x02100500           {A@4,$0} // wr:1+0, rd:1; load.slm.d32.a32
// SLM gather pairs[two nibbles]: one dword of B (two FP16 weights).
        send.slm (8|M0)          r84      r14     null:0  0x0            0x02100500           {A@3,$1} // wr:1+0, rd:1; load.slm.d32.a32
        and (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     1020:w               {Compacted}
        and (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     1020:w               {Compacted}
        and (8|M0)               r17.0<1>:d    r15.0<1;1,0>:d    252645135:d               {I@3}
// SLM gather pairs[two nibbles]: one dword of B (two FP16 weights).
        send.slm (8|M0)          r71      r2      null:0  0x0            0x02100500           {A@3,$3} // wr:1+0, rd:1; load.slm.d32.a32
// SLM gather pairs[two nibbles]: one dword of B (two FP16 weights).
        send.slm (8|M0)          r72      r3      null:0  0x0            0x02100500           {A@2,$11} // wr:1+0, rd:1; load.slm.d32.a32
        shl (8|M0)               r2.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,$3.src}
        shr (8|M0)               acc0.0<1>:ud  r17.0<1;1,0>:ud   4:w               {I@2}
        shr (8|M0)               r3.0<1>:ud    r8.0<1;1,0>:ud    14:w               {$11.src}
        and (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     1020:w               {Compacted,I@3}
        bfn.0xEA (8|M0)          r9.0<1>:ud    acc0.0<1;0>:ud    r15.0<1;0>:ud     r4.1<0>:ud       {$14.src} // s0|s1&s2
        and (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     1020:w               {Compacted,I@3}
// SLM gather pairs[two nibbles]: one dword of B (two FP16 weights).
        send.slm (8|M0)          r73      r2      null:0  0x0            0x02100500           {A@3,$12} // wr:1+0, rd:1; load.slm.d32.a32
// SLM gather pairs[two nibbles]: one dword of B (two FP16 weights).
        send.slm (8|M0)          r74      r3      null:0  0x0            0x02100500           {A@1,$13} // wr:1+0, rd:1; load.slm.d32.a32
        sync.allwr                           ($0,$1,$2,$4,$9,$10,$14)                
// DPAS, token tile 0 x this column tile: the low 16 values, from zero.
        dpas.8x8 (8|M0)          r13:f         null:f            r77:hf            r101.0:hf        {$6}
        shl (8|M0)               r2.0<1>:d     r9.0<1;1,0>:d     2:w               {Compacted,$12.src}
        shr (8|M0)               r3.0<1>:ud    r9.0<1;1,0>:ud    14:w               {$13.src}
        and (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     1020:w               {Compacted,I@2}
        and (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     1020:w               {Compacted,I@2}
// SLM gather pairs[two nibbles]: one dword of B (two FP16 weights).
        send.slm (8|M0)          r75      r2      null:0  0x0            0x02100500           {A@2,$9} // wr:1+0, rd:1; load.slm.d32.a32
// SLM gather pairs[two nibbles]: one dword of B (two FP16 weights).
        send.slm (8|M0)          r76      r3      null:0  0x0            0x02100500           {A@1,$10} // wr:1+0, rd:1; load.slm.d32.a32
        shr (8|M0)               acc0.0<1>:ud  r6.0<1;1,0>:ud    16:w               {$5.dst}
        shr (8|M0)               acc2.0<1>:ud  r7.0<1;1,0>:ud    r4.3<0;1,0>:d   
        shr (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud  r4.2<0;1,0>:d   
        mov (8|M0)               r12.0<1>:uw   r6.0<2;1,0>:uw                  
        shl (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     4:w               {Compacted,I@2}
        mov (8|M0)               acc0.0<1>:f   r12.0<1;1,0>:hf                  {I@2}
        sync.allwr                           ($3,$6,$7,$9,$10,$11,$12,$13)                
// DPAS, token tile 0: the high 16 values, accumulated; then sums = fma(product, d * (scale - 32), sums).
        dpas.8x8 (8|M0)          r13:f         r13:f             r69:hf            r85.0:hf         {$8}
        and (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     48:w               {Compacted,I@1}
        bfn.0xF8 (8|M0)          r8.0<1>:ud    acc2.0<1;0>:ud    r4.5<0;0>:ud      r8.0<1>:ud       {I@1} // s0&s1|s2
        add (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     -32:w               {Compacted,I@1}
        mov (8|M0)               r11.0<1>:f    r8.0<1;1,0>:d                    {Compacted,I@1}
        mul (8|M0)               r127.0<1>:f   acc0.0<1;1,0>:f   r11.0<1;1,0>:f   {Compacted,F@1}
        sync.nop                             null                             {Compacted,$8.dst}
        mad (8|M0)               r21.0<1>:f    r21.0<1;0>:f      r127.0<1;0>:f     r13.0<1>:f       {Compacted,F@1}
        mad (8|M0)               r22.0<1>:f    r22.0<1;0>:f      r127.0<1;0>:f     r14.0<1>:f       {Compacted}
        mad (8|M0)               r23.0<1>:f    r23.0<1;0>:f      r127.0<1;0>:f     r15.0<1>:f       {Compacted}
        mad (8|M0)               r24.0<1>:f    r24.0<1;0>:f      r127.0<1;0>:f     r16.0<1>:f       {Compacted}
        mad (8|M0)               r25.0<1>:f    r25.0<1;0>:f      r127.0<1;0>:f     r17.0<1>:f       {Compacted}
        mad (8|M0)               r26.0<1>:f    r26.0<1;0>:f      r127.0<1;0>:f     r18.0<1>:f       {Compacted}
        mad (8|M0)               r27.0<1>:f    r27.0<1;0>:f      r127.0<1;0>:f     r19.0<1>:f       {Compacted}
        mad (8|M0)               r28.0<1>:f    r28.0<1;0>:f      r127.0<1;0>:f     r20.0<1>:f       {Compacted}
// Skip token tile 1 when the list has no token in it.
(~f0.1) goto (8|M0)                          L6448                  L6448                
L6312:
        sync.nop                             null                             {Compacted,F@7}
        sync.allwr                           ($11,$12)                
// DPAS, token tile 1 x this column tile: the low 16 values, from zero.
        dpas.8x8 (8|M0)          r6:f          null:f            r77:hf            r109.0:hf        {$4}
        sync.allwr                           ($13,$15)                
// DPAS, token tile 1: the high 16 values, accumulated.
        dpas.8x8 (8|M0)          r6:f          r6:f              r69:hf            r93.0:hf         {$4}
        mad (8|M0)               r37.0<1>:f    r37.0<1;0>:f      r127.0<1;0>:f     r6.0<1>:f        {Compacted,$4.dst}
        mad (8|M0)               r38.0<1>:f    r38.0<1;0>:f      r127.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               r39.0<1>:f    r39.0<1;0>:f      r127.0<1;0>:f     r8.0<1>:f        {Compacted}
        mad (8|M0)               r40.0<1>:f    r40.0<1;0>:f      r127.0<1;0>:f     r9.0<1>:f        {Compacted}
        mad (8|M0)               r41.0<1>:f    r41.0<1;0>:f      r127.0<1;0>:f     r10.0<1>:f       {Compacted}
        mad (8|M0)               r42.0<1>:f    r42.0<1;0>:f      r127.0<1;0>:f     r11.0<1>:f       {Compacted}
        mad (8|M0)               r43.0<1>:f    r43.0<1;0>:f      r127.0<1;0>:f     r12.0<1>:f       {Compacted}
        mad (8|M0)               r44.0<1>:f    r44.0<1;0>:f      r127.0<1;0>:f     r13.0<1>:f       {Compacted}
L6448:
        join (8|M0)                          L8208                                
L6464:
// Skip a column tile past n.
(~f0.0) goto (8|M0)                          L8152                  L8152                
L6480:
        addc (8|M0)              r53.0<1>:ud   r53.0<0;1,0>:ud   r121.0<1;1,0>:ud {AccWrEn,Compacted}
        add3 (8|M0)              r20.0<1>:ud   acc0.0<1;0>:ud    r5.1<0;0>:ud      r120.0<1>:ud     {F@7}
        addc (8|M0)              r2.0<1>:ud    r53.0<1;1,0>:ud   0x8:ud              {AccWrEn,Compacted,I@2}
        add (8|M0)               r3.0<1>:ud    acc0.0<1;1,0>:ud  r20.0<1;1,0>:ud  {I@2}
        addc (8|M0)              r67.0<1>:ud   r2.0<1;1,0>:ud    r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        add (8|M0)               r66.0<1>:ud   acc0.0<1;1,0>:ud  r3.0<1;1,0>:ud   {I@2}
(f1.1)  goto (8|M0)                          L8152                  L8152                
L6568:
        sync.nop                             null                             {Compacted,$12.src}
        mov (8|M0)               r8.0<2>:d     r67.0<1;1,0>:d                   {A@3}
        mov (8|M0)               r8.1<2>:d     r66.0<1;1,0>:d                   {I@3}
        mov (8|M0)               r2.0<2>:d     r53.0<1;1,0>:d                  
        sync.allrd                           ($0,$13)                
// Load the sub-block's 16 nibble bytes (4 dwords per lane, lane = row).
        send.ugm (8|M0)          r10      r8      null:0  0x0            0x04403580           {A@1,$5} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r2.1<2>:d     r20.0<1;1,0>:d                  
// Load the block header in one 8-byte load: d (half), the 16 high scale bits, then the 32 bits of low scale nibbles.
        send.ugm (8|M0)          r6       r2      null:0  0x0            0x04201580           {A@1,$6} // wr:2+0, rd:2; load.ugm.d32x2.a64
        and (8|M0)               r14.0<1>:d    r10.0<1;1,0>:d    252645135:d               {$5.dst}
        shr (8|M0)               r15.0<1>:ud   r10.0<1;1,0>:ud   4:w              
        shr (8|M0)               acc0.0<1>:ud  r14.0<1;1,0>:ud   4:w               {I@2}
        and (8|M0)               r16.0<1>:d    r15.0<1;1,0>:d    252645135:d               {I@2}
        shr (8|M0)               r9.0<1>:ud    r11.0<1;1,0>:ud   4:w              
        bfn.0xEA (8|M0)          r14.0<1>:ud   acc0.0<1;0>:ud    r10.0<1;0>:ud     r4.1<0>:ud       // s0|s1&s2
        shr (8|M0)               acc0.0<1>:ud  r16.0<1;1,0>:ud   4:w               {I@3}
        and (8|M0)               r8.0<1>:d     r11.0<1;1,0>:d    252645135:d              
        shl (8|M0)               r18.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted,I@3}
        bfn.0xEA (8|M0)          r17.0<1>:ud   acc0.0<1;0>:ud    r15.0<1;0>:ud     r4.1<0>:ud       // s0|s1&s2
        shr (8|M0)               r14.0<1>:ud   r14.0<1;1,0>:ud   14:w              
        and (8|M0)               r15.0<1>:d    r9.0<1;1,0>:d     252645135:d              
        shr (8|M0)               acc0.0<1>:ud  r8.0<1;1,0>:ud    4:w               {I@5}
        and (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    1020:w               {Compacted,I@3}
        shr (8|M0)               acc2.0<1>:ud  r15.0<1;1,0>:ud   4:w               {I@3}
// SLM gather pairs[two nibbles]: one dword of B (two FP16 weights).
        send.slm (8|M0)          r62      r14     null:0  0x0            0x02100500           {A@2,$7} // wr:1+0, rd:1; load.slm.d32.a32
        shl (8|M0)               r2.0<1>:d     r17.0<1;1,0>:d    2:w               {Compacted,$6.src}
        shr (8|M0)               r3.0<1>:ud    r17.0<1;1,0>:ud   14:w              
        bfn.0xEA (8|M0)          r8.0<1>:ud    acc0.0<1;0>:ud    r11.0<1;0>:ud     r4.1<0>:ud       // s0|s1&s2
        bfn.0xEA (8|M0)          r14.0<1>:ud   acc2.0<1;0>:ud    r9.0<1;0>:ud      r4.1<0>:ud       {$7.src} // s0|s1&s2
        and (8|M0)               r9.0<1>:d     r12.0<1;1,0>:d    252645135:d              
        and (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     1020:w               {Compacted,I@5}
        and (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     1020:w               {Compacted,I@5}
        shl (8|M0)               r16.0<1>:d    r8.0<1;1,0>:d     2:w               {Compacted,I@5}
        shr (8|M0)               acc0.0<1>:ud  r9.0<1;1,0>:ud    4:w               {I@4}
// SLM gather pairs[two nibbles]: one dword of B (two FP16 weights).
        send.slm (8|M0)          r53      r2      null:0  0x0            0x02100500           {A@4,$8} // wr:1+0, rd:1; load.slm.d32.a32
// SLM gather pairs[two nibbles]: one dword of B (two FP16 weights).
        send.slm (8|M0)          r54      r3      null:0  0x0            0x02100500           {A@3,$9} // wr:1+0, rd:1; load.slm.d32.a32
        and (8|M0)               r16.0<1>:d    r16.0<1;1,0>:d    1020:w               {Compacted,I@2}
        shl (8|M0)               r2.0<1>:d     r14.0<1;1,0>:d    2:w               {Compacted,$8.src}
        bfn.0xEA (8|M0)          r9.0<1>:ud    acc0.0<1;0>:ud    r12.0<1;0>:ud     r4.1<0>:ud       // s0|s1&s2
        shr (8|M0)               r3.0<1>:ud    r14.0<1;1,0>:ud   14:w               {$9.src}
        and (8|M0)               r14.0<1>:d    r13.0<1;1,0>:d    252645135:d              
// SLM gather pairs[two nibbles]: one dword of B (two FP16 weights).
        send.slm (8|M0)          r63      r16     null:0  0x0            0x02100500           {A@5,$10} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$10.src}
        shl (8|M0)               r16.0<1>:d    r9.0<1;1,0>:d     2:w               {Compacted,I@3}
        shr (8|M0)               acc0.0<1>:ud  r14.0<1;1,0>:ud   4:w               {I@2}
        shr (8|M0)               r15.0<1>:ud   r12.0<1;1,0>:ud   4:w              
        and (8|M0)               r16.0<1>:d    r16.0<1;1,0>:d    1020:w               {Compacted,I@3}
        bfn.0xEA (8|M0)          r14.0<1>:ud   acc0.0<1;0>:ud    r13.0<1;0>:ud     r4.1<0>:ud       // s0|s1&s2
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    14:w              
        and (8|M0)               r17.0<1>:d    r15.0<1;1,0>:d    252645135:d               {I@4}
// SLM gather pairs[two nibbles]: one dword of B (two FP16 weights).
        send.slm (8|M0)          r65      r16     null:0  0x0            0x02100500           {A@4,$4} // wr:1+0, rd:1; load.slm.d32.a32
        shr (8|M0)               r9.0<1>:ud    r9.0<1;1,0>:ud    14:w              
        sync.nop                             null                             {Compacted,$4.src}
        shl (8|M0)               r16.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted,I@4}
        shr (8|M0)               r14.0<1>:ud   r14.0<1;1,0>:ud   14:w              
        and (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     1020:w               {Compacted,I@5}
        shr (8|M0)               acc0.0<1>:ud  r17.0<1;1,0>:ud   4:w               {I@5}
        and (8|M0)               r18.0<1>:d    r18.0<1;1,0>:d    1020:w               {Compacted}
        and (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     1020:w               {Compacted,I@6}
        and (8|M0)               r16.0<1>:d    r16.0<1;1,0>:d    1020:w               {Compacted,I@6}
        and (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    1020:w               {Compacted,I@6}
// SLM gather pairs[two nibbles]: one dword of B (two FP16 weights).
        send.slm (8|M0)          r64      r8      null:0  0x0            0x02100500           {A@6,$5} // wr:1+0, rd:1; load.slm.d32.a32
        bfn.0xEA (8|M0)          r8.0<1>:ud    acc0.0<1;0>:ud    r15.0<1;0>:ud     r4.1<0>:ud       {$5.src} // s0|s1&s2
        shr (8|M0)               r15.0<1>:ud   r13.0<1;1,0>:ud   4:w              
// SLM gather pairs[two nibbles]: one dword of B (two FP16 weights).
        send.slm (8|M0)          r61      r18     null:0  0x0            0x02100500           {A@6,$2} // wr:1+0, rd:1; load.slm.d32.a32
// SLM gather pairs[two nibbles]: one dword of B (two FP16 weights).
        send.slm (8|M0)          r66      r9      null:0  0x0            0x02100500           {A@5,$14} // wr:1+0, rd:1; load.slm.d32.a32
// SLM gather pairs[two nibbles]: one dword of B (two FP16 weights).
        send.slm (8|M0)          r67      r16     null:0  0x0            0x02100500           {A@4,$0} // wr:1+0, rd:1; load.slm.d32.a32
// SLM gather pairs[two nibbles]: one dword of B (two FP16 weights).
        send.slm (8|M0)          r68      r14     null:0  0x0            0x02100500           {A@3,$1} // wr:1+0, rd:1; load.slm.d32.a32
        and (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     1020:w               {Compacted}
        and (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     1020:w               {Compacted}
        and (8|M0)               r17.0<1>:d    r15.0<1;1,0>:d    252645135:d               {I@3}
// SLM gather pairs[two nibbles]: one dword of B (two FP16 weights).
        send.slm (8|M0)          r55      r2      null:0  0x0            0x02100500           {A@3,$3} // wr:1+0, rd:1; load.slm.d32.a32
// SLM gather pairs[two nibbles]: one dword of B (two FP16 weights).
        send.slm (8|M0)          r56      r3      null:0  0x0            0x02100500           {A@2,$11} // wr:1+0, rd:1; load.slm.d32.a32
        shl (8|M0)               r2.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,$3.src}
        shr (8|M0)               acc0.0<1>:ud  r17.0<1;1,0>:ud   4:w               {I@2}
        shr (8|M0)               r3.0<1>:ud    r8.0<1;1,0>:ud    14:w               {$11.src}
        and (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     1020:w               {Compacted,I@3}
        bfn.0xEA (8|M0)          r9.0<1>:ud    acc0.0<1;0>:ud    r15.0<1;0>:ud     r4.1<0>:ud       {$14.src} // s0|s1&s2
        and (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     1020:w               {Compacted,I@3}
// SLM gather pairs[two nibbles]: one dword of B (two FP16 weights).
        send.slm (8|M0)          r57      r2      null:0  0x0            0x02100500           {A@3,$12} // wr:1+0, rd:1; load.slm.d32.a32
// SLM gather pairs[two nibbles]: one dword of B (two FP16 weights).
        send.slm (8|M0)          r58      r3      null:0  0x0            0x02100500           {A@1,$13} // wr:1+0, rd:1; load.slm.d32.a32
        sync.allwr                           ($0,$1,$2,$4,$5,$10,$14)                
// DPAS, token tile 0 x this column tile: the low 16 values, from zero.
        dpas.8x8 (8|M0)          r13:f         null:f            r61:hf            r101.0:hf        {$7}
        shl (8|M0)               r2.0<1>:d     r9.0<1;1,0>:d     2:w               {Compacted,$12.src}
        shr (8|M0)               r3.0<1>:ud    r9.0<1;1,0>:ud    14:w               {$13.src}
        and (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     1020:w               {Compacted,I@2}
        and (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     1020:w               {Compacted,I@2}
// SLM gather pairs[two nibbles]: one dword of B (two FP16 weights).
        send.slm (8|M0)          r59      r2      null:0  0x0            0x02100500           {A@2,$10} // wr:1+0, rd:1; load.slm.d32.a32
// SLM gather pairs[two nibbles]: one dword of B (two FP16 weights).
        send.slm (8|M0)          r60      r3      null:0  0x0            0x02100500           {A@1,$4} // wr:1+0, rd:1; load.slm.d32.a32
        shr (8|M0)               acc0.0<1>:ud  r6.0<1;1,0>:ud    16:w               {$6.dst}
        shr (8|M0)               acc2.0<1>:ud  r7.0<1;1,0>:ud    r4.3<0;1,0>:d   
        shr (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud  r4.2<0;1,0>:d   
        mov (8|M0)               r12.0<1>:uw   r6.0<2;1,0>:uw                  
        shl (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     4:w               {Compacted,I@2}
        mov (8|M0)               acc0.0<1>:f   r12.0<1;1,0>:hf                  {I@2}
        sync.allwr                           ($3,$4,$7,$8,$10,$11,$12,$13)                
// DPAS, token tile 0: the high 16 values, accumulated; then sums = fma(product, d * (scale - 32), sums).
        dpas.8x8 (8|M0)          r13:f         r13:f             r53:hf            r85.0:hf         {$9}
        and (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     48:w               {Compacted,I@1}
        bfn.0xF8 (8|M0)          r8.0<1>:ud    acc2.0<1;0>:ud    r4.5<0;0>:ud      r8.0<1>:ud       {I@1} // s0&s1|s2
        add (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     -32:w               {Compacted,I@1}
        mov (8|M0)               r11.0<1>:f    r8.0<1;1,0>:d                    {Compacted,I@1}
        mul (8|M0)               r2.0<1>:f     acc0.0<1;1,0>:f   r11.0<1;1,0>:f   {Compacted,F@1}
        sync.nop                             null                             {Compacted,$9.dst}
        mad (8|M0)               r29.0<1>:f    r29.0<1;0>:f      r2.0<1;0>:f       r13.0<1>:f       {Compacted,F@1}
        mad (8|M0)               r30.0<1>:f    r30.0<1;0>:f      r2.0<1;0>:f       r14.0<1>:f       {Compacted}
        mad (8|M0)               r31.0<1>:f    r31.0<1;0>:f      r2.0<1;0>:f       r15.0<1>:f       {Compacted}
        mad (8|M0)               r32.0<1>:f    r32.0<1;0>:f      r2.0<1;0>:f       r16.0<1>:f       {Compacted}
        mad (8|M0)               r33.0<1>:f    r33.0<1;0>:f      r2.0<1;0>:f       r17.0<1>:f       {Compacted}
        mad (8|M0)               r34.0<1>:f    r34.0<1;0>:f      r2.0<1;0>:f       r18.0<1>:f       {Compacted}
        mad (8|M0)               r35.0<1>:f    r35.0<1;0>:f      r2.0<1;0>:f       r19.0<1>:f       {Compacted}
        mad (8|M0)               r36.0<1>:f    r36.0<1;0>:f      r2.0<1;0>:f       r20.0<1>:f       {Compacted}
// Skip token tile 1 when the list has no token in it.
(~f0.1) goto (8|M0)                          L8152                  L8152                
L8016:
        sync.nop                             null                             {Compacted,F@7}
        sync.allwr                           ($11,$12)                
// DPAS, token tile 1 x this column tile: the low 16 values, from zero.
        dpas.8x8 (8|M0)          r6:f          null:f            r61:hf            r109.0:hf        {$5}
        sync.allwr                           ($13,$15)                
// DPAS, token tile 1: the high 16 values, accumulated.
        dpas.8x8 (8|M0)          r6:f          r6:f              r53:hf            r93.0:hf         {$5}
        mad (8|M0)               r45.0<1>:f    r45.0<1;0>:f      r2.0<1;0>:f       r6.0<1>:f        {Compacted,$5.dst}
        mad (8|M0)               r46.0<1>:f    r46.0<1;0>:f      r2.0<1;0>:f       r7.0<1>:f        {Compacted}
        mad (8|M0)               r47.0<1>:f    r47.0<1;0>:f      r2.0<1;0>:f       r8.0<1>:f        {Compacted}
        mad (8|M0)               r48.0<1>:f    r48.0<1;0>:f      r2.0<1;0>:f       r9.0<1>:f        {Compacted}
        mad (8|M0)               r49.0<1>:f    r49.0<1;0>:f      r2.0<1;0>:f       r10.0<1>:f       {Compacted}
        mad (8|M0)               r50.0<1>:f    r50.0<1;0>:f      r2.0<1;0>:f       r11.0<1>:f       {Compacted}
        mad (8|M0)               r51.0<1>:f    r51.0<1;0>:f      r2.0<1;0>:f       r12.0<1>:f       {Compacted}
        mad (8|M0)               r52.0<1>:f    r52.0<1;0>:f      r2.0<1;0>:f       r13.0<1>:f       {Compacted}
L8152:
        join (8|M0)                          L8208                                
L8168:
(W)     add (1|M0)               r4.0<1>:d     r4.0<0;1,0>:d     1:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r4.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
// Next 32 values of k.
(f1.0)  goto.b (8|M0)                        L8208                  L3856                
L8208:
        join (8|M0)                          L16680                                
L8224:
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r119.3<0;1,0>:d   0:w              
// Store each live token's row values, token tile by tile and column tile by column tile.
(f0.1)  goto (8|M0)                          L16680                  L16680                
L8256:
        mov (8|M0)               r74.0<1>:d    r125.0<1;1,0>:uw                
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r124.0<0;1,0>:d   r118.1<0;1,0>:d 
        add (8|M0)               r71.0<1>:d    r118.2<0;1,0>:d   r74.0<1;1,0>:d   {Compacted,I@2}
(~f0.1) cmp (8|M0)    (ge)f0.1   null<1>:ud    r71.0<1;1,0>:ud   r5.5<0;1,0>:ud   {I@1}
(f0.1)  goto (8|M0)                          L10312                  L10312                
L8328:
        sync.nop                             null                             {Compacted,F@7}
        sync.nop                             null                             {Compacted,$15.src}
// Load order[expert * capacity + base + 8t + i]: the token-slot id of the value.
(W)     send.ugm (1|M0)          r6       r126    null:0  0x0            0x02108580           {$6} // wr:1+0, rd:1; load.ugm.d32x1t.a64
        sync.nop                             null                             {Compacted,$3.src}
        shl (8|M0)               r2.0<1>:d     r71.0<1;1,0>:d    2:w               {Compacted,F@1}
        shr (8|M0)               r3.0<1>:ud    r71.0<1;1,0>:ud   30:w              
        addc (8|M0)              r61.0<1>:ud   r2.0<1;1,0>:ud    r5.2<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r118.0<0;1,0>:ud  0x1:uw             
        add3 (8|M0)              r60.0<1>:ud   acc0.0<1;0>:ud    r3.0<1;0>:ud      r5.3<0>:ud       {I@3}
(W)     mul (1|M0)               acc0.0<1>:ud  r6.0<0;1,0>:ud    r5.10<0;1,0>:uw  {$6.dst}
(W)     mach (1|M0)              r8.0<1>:ud    r6.0<0;1,0>:ud    r5.5<0;1,0>:ud   {AccWrEn,$1.src}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$12.src}
(W)     shl (1|M0)               r9.1<1>:d     r8.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.7<1>:d     r7.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r9.0<1>:ud    r7.0<0;1,0>:ud    30:w              
        addc (8|M0)              r11.0<1>:ud   r61.0<1;1,0>:ud   r5.7<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r10.0<1>:d    r9.1<0;1,0>:d     r9.0<0;1,0>:d    {Compacted,I@2}
        sync.nop                             null                             {Compacted,$13.src}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$0.src}
        add3 (8|M0)              r14.1<2>:ud   r12.0<1;0>:ud     r60.0<1;0>:ud     r10.0<0>:ud      {I@1}
        mov (8|M0)               r14.0<2>:d    r11.0<1;1,0>:d                  
// Store y[id * n + row] for one live token.
        send.ugm (8|M0)          null     r14     r21:1   0x0            0x04000584           {A@1,$7} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.0) goto (8|M0)                          L10312                  L10312                
L8608:
(W)     addc (1|M0)              r2.0<1>:ud    r119.0<0;1,0>:ud  0x4:ud              {AccWrEn}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r118.0<0;1,0>:d   2:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r2.0<0;1,0>:f                    {Compacted,I@3}
(W)     add (1|M0)               r6.1<2>:ud    r3.0<0;1,0>:ud    r4.4<0;1,0>:ud   {I@1}
// Load order[expert * capacity + base + 8t + i]: the token-slot id of the value.
(W)     send.ugm (1|M0)          r7       r6      null:0  0x0            0x02108580           {A@1,$8} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mul (1|M0)               acc0.0<1>:ud  r7.0<0;1,0>:ud    r5.10<0;1,0>:uw  {$8.dst}
(W)     mach (1|M0)              r9.0<1>:ud    r7.0<0;1,0>:ud    r5.5<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r10.1<1>:d    r9.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.7<1>:d     r8.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r10.0<1>:ud   r8.0<0;1,0>:ud    30:w              
        addc (8|M0)              r12.0<1>:ud   r61.0<1;1,0>:ud   r5.7<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r11.0<1>:d    r10.1<0;1,0>:d    r10.0<0;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r13.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$7.src}
        add3 (8|M0)              r14.1<2>:ud   r13.0<1;0>:ud     r60.0<1;0>:ud     r11.0<0>:ud      {I@1}
        mov (8|M0)               r14.0<2>:d    r12.0<1;1,0>:d                  
// Store y[id * n + row] for one live token.
        send.ugm (8|M0)          null     r14     r22:1   0x0            0x04000584           {A@1,$9} // wr:2+1, rd:0; store.ugm.d32.a64
(f1.1)  goto (8|M0)                          L10312                  L10312                
L8856:
(W)     addc (1|M0)              r2.0<1>:ud    r119.0<0;1,0>:ud  0x8:ud              {AccWrEn}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r118.0<0;1,0>:ud  0x3:uw             
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r2.0<0;1,0>:f                    {Compacted,I@3}
(W)     add (1|M0)               r6.1<2>:ud    r3.0<0;1,0>:ud    r4.4<0;1,0>:ud   {I@1}
// Load order[expert * capacity + base + 8t + i]: the token-slot id of the value.
(W)     send.ugm (1|M0)          r7       r6      null:0  0x0            0x02108580           {A@1,$10} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mul (1|M0)               acc0.0<1>:ud  r7.0<0;1,0>:ud    r5.10<0;1,0>:uw  {$10.dst}
(W)     mach (1|M0)              r9.0<1>:ud    r7.0<0;1,0>:ud    r5.5<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r10.1<1>:d    r9.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.7<1>:d     r8.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r10.0<1>:ud   r8.0<0;1,0>:ud    30:w              
        addc (8|M0)              r12.0<1>:ud   r61.0<1;1,0>:ud   r5.7<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r11.0<1>:d    r10.1<0;1,0>:d    r10.0<0;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r13.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$9.src}
        add3 (8|M0)              r14.1<2>:ud   r13.0<1;0>:ud     r60.0<1;0>:ud     r11.0<0>:ud      {I@1}
        mov (8|M0)               r14.0<2>:d    r12.0<1;1,0>:d                  
// Store y[id * n + row] for one live token.
        send.ugm (8|M0)          null     r14     r23:1   0x0            0x04000584           {A@1,$4} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.0) goto (8|M0)                          L10312                  L10312                
L9104:
(W)     addc (1|M0)              r2.0<1>:ud    r119.0<0;1,0>:ud  0xC:ud              {AccWrEn}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r118.0<0;1,0>:d   4:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r2.0<0;1,0>:f                    {Compacted,I@3}
(W)     add (1|M0)               r6.1<2>:ud    r3.0<0;1,0>:ud    r4.4<0;1,0>:ud   {I@1}
// Load order[expert * capacity + base + 8t + i]: the token-slot id of the value.
(W)     send.ugm (1|M0)          r7       r6      null:0  0x0            0x02108580           {A@1,$5} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mul (1|M0)               acc0.0<1>:ud  r7.0<0;1,0>:ud    r5.10<0;1,0>:uw  {$5.dst}
(W)     mach (1|M0)              r9.0<1>:ud    r7.0<0;1,0>:ud    r5.5<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r10.1<1>:d    r9.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.7<1>:d     r8.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r10.0<1>:ud   r8.0<0;1,0>:ud    30:w              
        addc (8|M0)              r12.0<1>:ud   r61.0<1;1,0>:ud   r5.7<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r11.0<1>:d    r10.1<0;1,0>:d    r10.0<0;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r13.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$4.src}
        add3 (8|M0)              r14.1<2>:ud   r13.0<1;0>:ud     r60.0<1;0>:ud     r11.0<0>:ud      {I@1}
        mov (8|M0)               r14.0<2>:d    r12.0<1;1,0>:d                  
// Store y[id * n + row] for one live token.
        send.ugm (8|M0)          null     r14     r24:1   0x0            0x04000584           {A@1,$6} // wr:2+1, rd:0; store.ugm.d32.a64
(f0.1)  goto (8|M0)                          L10312                  L10312                
L9352:
(W)     addc (1|M0)              r2.0<1>:ud    r119.0<0;1,0>:ud  0x10:ud              {AccWrEn}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r118.0<0;1,0>:ud  0x5:uw             
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r2.0<0;1,0>:f                    {Compacted,I@3}
(W)     add (1|M0)               r6.1<2>:ud    r3.0<0;1,0>:ud    r4.4<0;1,0>:ud   {I@1}
// Load order[expert * capacity + base + 8t + i]: the token-slot id of the value.
(W)     send.ugm (1|M0)          r7       r6      null:0  0x0            0x02108580           {A@1,$8} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mul (1|M0)               acc0.0<1>:ud  r7.0<0;1,0>:ud    r5.10<0;1,0>:uw  {$8.dst}
(W)     mach (1|M0)              r9.0<1>:ud    r7.0<0;1,0>:ud    r5.5<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r10.1<1>:d    r9.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.7<1>:d     r8.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r10.0<1>:ud   r8.0<0;1,0>:ud    30:w              
        addc (8|M0)              r12.0<1>:ud   r61.0<1;1,0>:ud   r5.7<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r11.0<1>:d    r10.1<0;1,0>:d    r10.0<0;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r13.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$6.src}
        add3 (8|M0)              r14.1<2>:ud   r13.0<1;0>:ud     r60.0<1;0>:ud     r11.0<0>:ud      {I@1}
        mov (8|M0)               r14.0<2>:d    r12.0<1;1,0>:d                  
// Store y[id * n + row] for one live token.
        send.ugm (8|M0)          null     r14     r25:1   0x0            0x04000584           {A@1,$10} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.0) goto (8|M0)                          L10312                  L10312                
L9600:
(W)     addc (1|M0)              r2.0<1>:ud    r119.0<0;1,0>:ud  0x14:ud              {AccWrEn}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r118.0<0;1,0>:d   6:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r2.0<0;1,0>:f                    {Compacted,I@3}
(W)     add (1|M0)               r6.1<2>:ud    r3.0<0;1,0>:ud    r4.4<0;1,0>:ud   {I@1}
// Load order[expert * capacity + base + 8t + i]: the token-slot id of the value.
(W)     send.ugm (1|M0)          r7       r6      null:0  0x0            0x02108580           {A@1,$5} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mul (1|M0)               acc0.0<1>:ud  r7.0<0;1,0>:ud    r5.10<0;1,0>:uw  {$5.dst}
(W)     mach (1|M0)              r9.0<1>:ud    r7.0<0;1,0>:ud    r5.5<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r10.1<1>:d    r9.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.7<1>:d     r8.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r10.0<1>:ud   r8.0<0;1,0>:ud    30:w              
        addc (8|M0)              r12.0<1>:ud   r61.0<1;1,0>:ud   r5.7<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r11.0<1>:d    r10.1<0;1,0>:d    r10.0<0;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r13.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$10.src}
        add3 (8|M0)              r14.1<2>:ud   r13.0<1;0>:ud     r60.0<1;0>:ud     r11.0<0>:ud      {I@1}
        mov (8|M0)               r14.0<2>:d    r12.0<1;1,0>:d                  
// Store y[id * n + row] for one live token.
        send.ugm (8|M0)          null     r14     r26:1   0x0            0x04000584           {A@1,$8} // wr:2+1, rd:0; store.ugm.d32.a64
(f1.1)  goto (8|M0)                          L10312                  L10312                
L9848:
(W)     addc (1|M0)              r2.0<1>:ud    r119.0<0;1,0>:ud  0x18:ud              {AccWrEn}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r118.0<0;1,0>:ud  0x7:uw             
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r2.0<0;1,0>:f                    {Compacted,I@3}
(W)     add (1|M0)               r6.1<2>:ud    r3.0<0;1,0>:ud    r4.4<0;1,0>:ud   {I@1}
// Load order[expert * capacity + base + 8t + i]: the token-slot id of the value.
(W)     send.ugm (1|M0)          r7       r6      null:0  0x0            0x02108580           {A@1,$5} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mul (1|M0)               acc0.0<1>:ud  r7.0<0;1,0>:ud    r5.10<0;1,0>:uw  {$5.dst}
(W)     mach (1|M0)              r9.0<1>:ud    r7.0<0;1,0>:ud    r5.5<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r10.1<1>:d    r9.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.7<1>:d     r8.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r10.0<1>:ud   r8.0<0;1,0>:ud    30:w              
        addc (8|M0)              r12.0<1>:ud   r61.0<1;1,0>:ud   r5.7<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r11.0<1>:d    r10.1<0;1,0>:d    r10.0<0;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r13.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$8.src}
        add3 (8|M0)              r14.1<2>:ud   r13.0<1;0>:ud     r60.0<1;0>:ud     r11.0<0>:ud      {I@1}
        mov (8|M0)               r14.0<2>:d    r12.0<1;1,0>:d                  
// Store y[id * n + row] for one live token.
        send.ugm (8|M0)          null     r14     r27:1   0x0            0x04000584           {A@1,$5} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.0) goto (8|M0)                          L10312                  L10312                
L10096:
(W)     addc (1|M0)              r2.0<1>:ud    r119.0<0;1,0>:ud  0x1C:ud              {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r2.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r3.0<0;1,0>:ud    r4.4<0;1,0>:ud   {I@1}
// Load order[expert * capacity + base + 8t + i]: the token-slot id of the value.
(W)     send.ugm (1|M0)          r7       r6      null:0  0x0            0x02108580           {A@1,$15} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mul (1|M0)               acc0.0<1>:ud  r7.0<0;1,0>:ud    r5.10<0;1,0>:uw  {$15.dst}
(W)     mach (1|M0)              r9.0<1>:ud    r7.0<0;1,0>:ud    r5.5<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r10.1<1>:d    r9.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.7<1>:d     r8.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r10.0<1>:ud   r8.0<0;1,0>:ud    30:w              
        addc (8|M0)              r12.0<1>:ud   r61.0<1;1,0>:ud   r5.7<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r11.0<1>:d    r10.1<0;1,0>:d    r10.0<0;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r13.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$5.src}
        add3 (8|M0)              r14.1<2>:ud   r13.0<1;0>:ud     r60.0<1;0>:ud     r11.0<0>:ud      {I@1}
        mov (8|M0)               r14.0<2>:d    r12.0<1;1,0>:d                  
// Store y[id * n + row] for one live token.
        send.ugm (8|M0)          null     r14     r28:1   0x0            0x04000584           {A@1,$2} // wr:2+1, rd:0; store.ugm.d32.a64
L10312:
        join (8|M0)                          L16680                                
L10328:
(W)     or (1|M0)                r2.0<1>:d     r118.2<0;1,0>:d   8:w               {Compacted,$3.src}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r124.0<0;1,0>:d   r118.1<0;1,0>:d 
        add (8|M0)               r64.0<1>:d    r2.0<0;1,0>:d     r74.0<1;1,0>:d   {Compacted,I@2}
(~f0.0) cmp (8|M0)    (ge)f0.0   null<1>:ud    r64.0<1;1,0>:ud   r5.5<0;1,0>:ud   {I@1}
(f0.0)  goto (8|M0)                          L12376                  L12376                
L10392:
        sync.nop                             null                             {Compacted,$15.src}
// Load order[expert * capacity + base + 8t + i]: the token-slot id of the value.
(W)     send.ugm (1|M0)          r6       r126    null:0  0x0            0x02108580           {$14} // wr:1+0, rd:1; load.ugm.d32x1t.a64
        shl (8|M0)               r2.0<1>:d     r64.0<1;1,0>:d    2:w               {Compacted}
        shr (8|M0)               r3.0<1>:ud    r64.0<1;1,0>:ud   30:w              
        addc (8|M0)              r59.0<1>:ud   r2.0<1;1,0>:ud    r5.2<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r118.0<0;1,0>:ud  0x1:uw             
        add3 (8|M0)              r58.0<1>:ud   acc0.0<1;0>:ud    r3.0<1;0>:ud      r5.3<0>:ud       {I@3}
(W)     mul (1|M0)               acc0.0<1>:ud  r6.0<0;1,0>:ud    r5.10<0;1,0>:uw  {$14.dst}
(W)     mach (1|M0)              r8.0<1>:ud    r6.0<0;1,0>:ud    r5.5<0;1,0>:ud   {AccWrEn,$1.src}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$12.src}
(W)     shl (1|M0)               r9.1<1>:d     r8.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.7<1>:d     r7.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r9.0<1>:ud    r7.0<0;1,0>:ud    30:w              
        addc (8|M0)              r11.0<1>:ud   r59.0<1;1,0>:ud   r5.7<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r10.0<1>:d    r9.1<0;1,0>:d     r9.0<0;1,0>:d    {Compacted,I@2}
        sync.nop                             null                             {Compacted,$13.src}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$0.src}
        sync.allrd                           ($2,$4,$5,$6,$7,$8,$9,$10)                
        add3 (8|M0)              r14.1<2>:ud   r12.0<1;0>:ud     r58.0<1;0>:ud     r10.0<0>:ud      {I@1}
        mov (8|M0)               r14.0<2>:d    r11.0<1;1,0>:d                  
// Store y[id * n + row] for one live token.
        send.ugm (8|M0)          null     r14     r29:1   0x0            0x04000584           {A@1,$0} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.1) goto (8|M0)                          L12376                  L12376                
L10672:
(W)     addc (1|M0)              r2.0<1>:ud    r119.0<0;1,0>:ud  0x4:ud              {AccWrEn}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r118.0<0;1,0>:d   2:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r2.0<0;1,0>:f                    {Compacted,I@3}
(W)     add (1|M0)               r6.1<2>:ud    r3.0<0;1,0>:ud    r4.4<0;1,0>:ud   {I@1}
// Load order[expert * capacity + base + 8t + i]: the token-slot id of the value.
(W)     send.ugm (1|M0)          r7       r6      null:0  0x0            0x02108580           {A@1,$1} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mul (1|M0)               acc0.0<1>:ud  r7.0<0;1,0>:ud    r5.10<0;1,0>:uw  {$1.dst}
(W)     mach (1|M0)              r9.0<1>:ud    r7.0<0;1,0>:ud    r5.5<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r10.1<1>:d    r9.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.7<1>:d     r8.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r10.0<1>:ud   r8.0<0;1,0>:ud    30:w              
        addc (8|M0)              r12.0<1>:ud   r59.0<1;1,0>:ud   r5.7<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r11.0<1>:d    r10.1<0;1,0>:d    r10.0<0;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r13.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$0.src}
        add3 (8|M0)              r14.1<2>:ud   r13.0<1;0>:ud     r58.0<1;0>:ud     r11.0<0>:ud      {I@1}
        mov (8|M0)               r14.0<2>:d    r12.0<1;1,0>:d                  
// Store y[id * n + row] for one live token.
        send.ugm (8|M0)          null     r14     r30:1   0x0            0x04000584           {A@1,$3} // wr:2+1, rd:0; store.ugm.d32.a64
(f0.0)  goto (8|M0)                          L12376                  L12376                
L10920:
(W)     addc (1|M0)              r2.0<1>:ud    r119.0<0;1,0>:ud  0x8:ud              {AccWrEn}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r118.0<0;1,0>:ud  0x3:uw             
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r2.0<0;1,0>:f                    {Compacted,I@3}
(W)     add (1|M0)               r6.1<2>:ud    r3.0<0;1,0>:ud    r4.4<0;1,0>:ud   {I@1}
// Load order[expert * capacity + base + 8t + i]: the token-slot id of the value.
(W)     send.ugm (1|M0)          r7       r6      null:0  0x0            0x02108580           {A@1,$11} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mul (1|M0)               acc0.0<1>:ud  r7.0<0;1,0>:ud    r5.10<0;1,0>:uw  {$11.dst}
(W)     mach (1|M0)              r9.0<1>:ud    r7.0<0;1,0>:ud    r5.5<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r10.1<1>:d    r9.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.7<1>:d     r8.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r10.0<1>:ud   r8.0<0;1,0>:ud    30:w              
        addc (8|M0)              r12.0<1>:ud   r59.0<1;1,0>:ud   r5.7<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r11.0<1>:d    r10.1<0;1,0>:d    r10.0<0;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r13.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$3.src}
        add3 (8|M0)              r14.1<2>:ud   r13.0<1;0>:ud     r58.0<1;0>:ud     r11.0<0>:ud      {I@1}
        mov (8|M0)               r14.0<2>:d    r12.0<1;1,0>:d                  
// Store y[id * n + row] for one live token.
        send.ugm (8|M0)          null     r14     r31:1   0x0            0x04000584           {A@1,$12} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.1) goto (8|M0)                          L12376                  L12376                
L11168:
(W)     addc (1|M0)              r2.0<1>:ud    r119.0<0;1,0>:ud  0xC:ud              {AccWrEn}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r118.0<0;1,0>:d   4:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r2.0<0;1,0>:f                    {Compacted,I@3}
(W)     add (1|M0)               r6.1<2>:ud    r3.0<0;1,0>:ud    r4.4<0;1,0>:ud   {I@1}
// Load order[expert * capacity + base + 8t + i]: the token-slot id of the value.
(W)     send.ugm (1|M0)          r7       r6      null:0  0x0            0x02108580           {A@1,$13} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mul (1|M0)               acc0.0<1>:ud  r7.0<0;1,0>:ud    r5.10<0;1,0>:uw  {$13.dst}
(W)     mach (1|M0)              r9.0<1>:ud    r7.0<0;1,0>:ud    r5.5<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r10.1<1>:d    r9.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.7<1>:d     r8.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r10.0<1>:ud   r8.0<0;1,0>:ud    30:w              
        addc (8|M0)              r12.0<1>:ud   r59.0<1;1,0>:ud   r5.7<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r11.0<1>:d    r10.1<0;1,0>:d    r10.0<0;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r13.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$12.src}
        add3 (8|M0)              r14.1<2>:ud   r13.0<1;0>:ud     r58.0<1;0>:ud     r11.0<0>:ud      {I@1}
        mov (8|M0)               r14.0<2>:d    r12.0<1;1,0>:d                  
// Store y[id * n + row] for one live token.
        send.ugm (8|M0)          null     r14     r32:1   0x0            0x04000584           {A@1,$7} // wr:2+1, rd:0; store.ugm.d32.a64
(f1.0)  goto (8|M0)                          L12376                  L12376                
L11416:
(W)     addc (1|M0)              r2.0<1>:ud    r119.0<0;1,0>:ud  0x10:ud              {AccWrEn}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r118.0<0;1,0>:ud  0x5:uw             
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r2.0<0;1,0>:f                    {Compacted,I@3}
(W)     add (1|M0)               r6.1<2>:ud    r3.0<0;1,0>:ud    r4.4<0;1,0>:ud   {I@1}
// Load order[expert * capacity + base + 8t + i]: the token-slot id of the value.
(W)     send.ugm (1|M0)          r7       r6      null:0  0x0            0x02108580           {A@1,$9} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mul (1|M0)               acc0.0<1>:ud  r7.0<0;1,0>:ud    r5.10<0;1,0>:uw  {$9.dst}
(W)     mach (1|M0)              r9.0<1>:ud    r7.0<0;1,0>:ud    r5.5<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r10.1<1>:d    r9.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.7<1>:d     r8.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r10.0<1>:ud   r8.0<0;1,0>:ud    30:w              
        addc (8|M0)              r12.0<1>:ud   r59.0<1;1,0>:ud   r5.7<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r11.0<1>:d    r10.1<0;1,0>:d    r10.0<0;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r13.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$7.src}
        add3 (8|M0)              r14.1<2>:ud   r13.0<1;0>:ud     r58.0<1;0>:ud     r11.0<0>:ud      {I@1}
        mov (8|M0)               r14.0<2>:d    r12.0<1;1,0>:d                  
// Store y[id * n + row] for one live token.
        send.ugm (8|M0)          null     r14     r33:1   0x0            0x04000584           {A@1,$4} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.1) goto (8|M0)                          L12376                  L12376                
L11664:
(W)     addc (1|M0)              r2.0<1>:ud    r119.0<0;1,0>:ud  0x14:ud              {AccWrEn}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r118.0<0;1,0>:d   6:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r2.0<0;1,0>:f                    {Compacted,I@3}
(W)     add (1|M0)               r6.1<2>:ud    r3.0<0;1,0>:ud    r4.4<0;1,0>:ud   {I@1}
// Load order[expert * capacity + base + 8t + i]: the token-slot id of the value.
(W)     send.ugm (1|M0)          r7       r6      null:0  0x0            0x02108580           {A@1,$6} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mul (1|M0)               acc0.0<1>:ud  r7.0<0;1,0>:ud    r5.10<0;1,0>:uw  {$6.dst}
(W)     mach (1|M0)              r9.0<1>:ud    r7.0<0;1,0>:ud    r5.5<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r10.1<1>:d    r9.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.7<1>:d     r8.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r10.0<1>:ud   r8.0<0;1,0>:ud    30:w              
        addc (8|M0)              r12.0<1>:ud   r59.0<1;1,0>:ud   r5.7<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r11.0<1>:d    r10.1<0;1,0>:d    r10.0<0;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r13.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$4.src}
        add3 (8|M0)              r14.1<2>:ud   r13.0<1;0>:ud     r58.0<1;0>:ud     r11.0<0>:ud      {I@1}
        mov (8|M0)               r14.0<2>:d    r12.0<1;1,0>:d                  
// Store y[id * n + row] for one live token.
        send.ugm (8|M0)          null     r14     r34:1   0x0            0x04000584           {A@1,$10} // wr:2+1, rd:0; store.ugm.d32.a64
(f0.0)  goto (8|M0)                          L12376                  L12376                
L11912:
(W)     addc (1|M0)              r2.0<1>:ud    r119.0<0;1,0>:ud  0x18:ud              {AccWrEn}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r118.0<0;1,0>:ud  0x7:uw             
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r2.0<0;1,0>:f                    {Compacted,I@3}
(W)     add (1|M0)               r6.1<2>:ud    r3.0<0;1,0>:ud    r4.4<0;1,0>:ud   {I@1}
// Load order[expert * capacity + base + 8t + i]: the token-slot id of the value.
(W)     send.ugm (1|M0)          r7       r6      null:0  0x0            0x02108580           {A@1,$8} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mul (1|M0)               acc0.0<1>:ud  r7.0<0;1,0>:ud    r5.10<0;1,0>:uw  {$8.dst}
(W)     mach (1|M0)              r9.0<1>:ud    r7.0<0;1,0>:ud    r5.5<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r10.1<1>:d    r9.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.7<1>:d     r8.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r10.0<1>:ud   r8.0<0;1,0>:ud    30:w              
        addc (8|M0)              r12.0<1>:ud   r59.0<1;1,0>:ud   r5.7<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r11.0<1>:d    r10.1<0;1,0>:d    r10.0<0;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r13.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$10.src}
        add3 (8|M0)              r14.1<2>:ud   r13.0<1;0>:ud     r58.0<1;0>:ud     r11.0<0>:ud      {I@1}
        mov (8|M0)               r14.0<2>:d    r12.0<1;1,0>:d                  
// Store y[id * n + row] for one live token.
        send.ugm (8|M0)          null     r14     r35:1   0x0            0x04000584           {A@1,$5} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.1) goto (8|M0)                          L12376                  L12376                
L12160:
(W)     addc (1|M0)              r2.0<1>:ud    r119.0<0;1,0>:ud  0x1C:ud              {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r2.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r3.0<0;1,0>:ud    r4.4<0;1,0>:ud   {I@1}
// Load order[expert * capacity + base + 8t + i]: the token-slot id of the value.
(W)     send.ugm (1|M0)          r7       r6      null:0  0x0            0x02108580           {A@1,$15} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mul (1|M0)               acc0.0<1>:ud  r7.0<0;1,0>:ud    r5.10<0;1,0>:uw  {$15.dst}
(W)     mach (1|M0)              r9.0<1>:ud    r7.0<0;1,0>:ud    r5.5<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r10.1<1>:d    r9.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.7<1>:d     r8.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r10.0<1>:ud   r8.0<0;1,0>:ud    30:w              
        addc (8|M0)              r12.0<1>:ud   r59.0<1;1,0>:ud   r5.7<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r11.0<1>:d    r10.1<0;1,0>:d    r10.0<0;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r13.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$5.src}
        add3 (8|M0)              r14.1<2>:ud   r13.0<1;0>:ud     r58.0<1;0>:ud     r11.0<0>:ud      {I@1}
        mov (8|M0)               r14.0<2>:d    r12.0<1;1,0>:d                  
// Store y[id * n + row] for one live token.
        send.ugm (8|M0)          null     r14     r36:1   0x0            0x04000584           {A@1,$2} // wr:2+1, rd:0; store.ugm.d32.a64
L12376:
        join (8|M0)                          L16680                                
L12392:
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r119.3<0;1,0>:d   1:w              
(f1.0)  goto (8|M0)                          L16680                  L16680                
L12424:
(W)     add (1|M0)               r2.0<1>:d     r118.1<0;1,0>:d   8:w               {Compacted}
(W)     add3 (1|M0)              r4.0<1>:d     r124.0<0;0>:d     -r118.1<0;0>:d    -8:w              
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r124.0<0;1,0>:d   r2.0<0;1,0>:d    {I@2}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r124.0<0;1,0>:d   r2.0<0;1,0>:d   
(~f1.0) cmp (8|M0)    (ge)f1.0   null<1>:ud    r71.0<1;1,0>:ud   r5.5<0;1,0>:ud  
(f1.0)  goto (8|M0)                          L14536                  L14536                
L12512:
        shl (8|M0)               r2.0<1>:d     r71.0<1;1,0>:d    2:w               {Compacted}
        shr (8|M0)               r3.0<1>:ud    r71.0<1;1,0>:ud   30:w              
        addc (8|M0)              r57.0<1>:ud   r2.0<1;1,0>:ud    r5.2<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r4.0<0;1,0>:ud    0x1:uw             
        add3 (8|M0)              r56.0<1>:ud   acc0.0<1;0>:ud    r3.0<1;0>:ud      r5.3<0>:ud       {I@3}
(W)     addc (1|M0)              r6.0<1>:ud    r119.0<0;1,0>:ud  0x20:ud              {AccWrEn,$15.src}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$1.src}
(W)     mov (1|M0)               r8.0<2>:f     r6.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r8.1<2>:ud    r7.0<0;1,0>:ud    r4.4<0;1,0>:ud   {I@1}
        sync.nop                             null                             {Compacted,$12.src}
// Load order[expert * capacity + base + 8t + i]: the token-slot id of the value.
(W)     send.ugm (1|M0)          r9       r8      null:0  0x0            0x02108580           {A@1,$14} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mul (1|M0)               acc0.0<1>:ud  r9.0<0;1,0>:ud    r5.10<0;1,0>:uw  {$14.dst}
(W)     mach (1|M0)              r11.0<1>:ud   r9.0<0;1,0>:ud    r5.5<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r2.0<1>:d     r11.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.7<1>:d     r10.0<0;1,0>:d    2:w               {Compacted,I@2}
        sync.nop                             null                             {Compacted,$13.src}
(W)     shr (1|M0)               r12.0<1>:ud   r10.0<0;1,0>:ud   30:w               {$0.src}
        addc (8|M0)              r13.0<1>:ud   r57.0<1;1,0>:ud   r5.7<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r3.0<1>:d     r2.0<0;1,0>:d     r12.0<0;1,0>:d   {Compacted,I@2}
        sync.allrd                           ($0,$2,$3,$4,$5,$6,$8,$9,$10)                
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$7.src}
        add3 (8|M0)              r16.1<2>:ud   r14.0<1;0>:ud     r56.0<1;0>:ud     r3.0<0>:ud       {I@1}
        mov (8|M0)               r16.0<2>:d    r13.0<1;1,0>:d                  
// Store y[id * n + row] for one live token.
        send.ugm (8|M0)          null     r16     r37:1   0x0            0x04000584           {A@1,$0} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.1) goto (8|M0)                          L14536                  L14536                
L12840:
(W)     addc (1|M0)              r2.0<1>:ud    r119.0<0;1,0>:ud  0x24:ud              {AccWrEn}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r4.0<0;1,0>:d     2:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r2.0<0;1,0>:f                    {Compacted,I@3}
(W)     add (1|M0)               r6.1<2>:ud    r3.0<0;1,0>:ud    r4.4<0;1,0>:ud   {I@1}
// Load order[expert * capacity + base + 8t + i]: the token-slot id of the value.
(W)     send.ugm (1|M0)          r7       r6      null:0  0x0            0x02108580           {A@1,$1} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mul (1|M0)               acc0.0<1>:ud  r7.0<0;1,0>:ud    r5.10<0;1,0>:uw  {$1.dst}
(W)     mach (1|M0)              r9.0<1>:ud    r7.0<0;1,0>:ud    r5.5<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r10.1<1>:d    r9.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.7<1>:d     r8.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r10.0<1>:ud   r8.0<0;1,0>:ud    30:w              
        addc (8|M0)              r12.0<1>:ud   r57.0<1;1,0>:ud   r5.7<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r11.0<1>:d    r10.1<0;1,0>:d    r10.0<0;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r13.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r14.1<2>:ud   r13.0<1;0>:ud     r56.0<1;0>:ud     r11.0<0>:ud      {I@1}
        mov (8|M0)               r14.0<2>:d    r12.0<1;1,0>:d                  
// Store y[id * n + row] for one live token.
        send.ugm (8|M0)          null     r14     r38:1   0x0            0x04000584           {A@1,$3} // wr:2+1, rd:0; store.ugm.d32.a64
(f1.1)  goto (8|M0)                          L14536                  L14536                
L13080:
(W)     addc (1|M0)              r2.0<1>:ud    r119.0<0;1,0>:ud  0x28:ud              {AccWrEn}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r4.0<0;1,0>:ud    0x3:uw             
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r2.0<0;1,0>:f                    {Compacted,I@3}
(W)     add (1|M0)               r6.1<2>:ud    r3.0<0;1,0>:ud    r4.4<0;1,0>:ud   {I@1}
// Load order[expert * capacity + base + 8t + i]: the token-slot id of the value.
(W)     send.ugm (1|M0)          r7       r6      null:0  0x0            0x02108580           {A@1,$11} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mul (1|M0)               acc0.0<1>:ud  r7.0<0;1,0>:ud    r5.10<0;1,0>:uw  {$11.dst}
(W)     mach (1|M0)              r9.0<1>:ud    r7.0<0;1,0>:ud    r5.5<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r10.1<1>:d    r9.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.7<1>:d     r8.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r10.0<1>:ud   r8.0<0;1,0>:ud    30:w              
        addc (8|M0)              r12.0<1>:ud   r57.0<1;1,0>:ud   r5.7<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r11.0<1>:d    r10.1<0;1,0>:d    r10.0<0;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r13.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$3.src}
        add3 (8|M0)              r14.1<2>:ud   r13.0<1;0>:ud     r56.0<1;0>:ud     r11.0<0>:ud      {I@1}
        mov (8|M0)               r14.0<2>:d    r12.0<1;1,0>:d                  
// Store y[id * n + row] for one live token.
        send.ugm (8|M0)          null     r14     r39:1   0x0            0x04000584           {A@1,$12} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.0) goto (8|M0)                          L14536                  L14536                
L13328:
(W)     addc (1|M0)              r2.0<1>:ud    r119.0<0;1,0>:ud  0x2C:ud              {AccWrEn}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r4.0<0;1,0>:d     4:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r2.0<0;1,0>:f                    {Compacted,I@3}
(W)     add (1|M0)               r6.1<2>:ud    r3.0<0;1,0>:ud    r4.4<0;1,0>:ud   {I@1}
// Load order[expert * capacity + base + 8t + i]: the token-slot id of the value.
(W)     send.ugm (1|M0)          r7       r6      null:0  0x0            0x02108580           {A@1,$13} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mul (1|M0)               acc0.0<1>:ud  r7.0<0;1,0>:ud    r5.10<0;1,0>:uw  {$13.dst}
(W)     mach (1|M0)              r9.0<1>:ud    r7.0<0;1,0>:ud    r5.5<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r10.1<1>:d    r9.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.7<1>:d     r8.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r10.0<1>:ud   r8.0<0;1,0>:ud    30:w              
        addc (8|M0)              r12.0<1>:ud   r57.0<1;1,0>:ud   r5.7<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r11.0<1>:d    r10.1<0;1,0>:d    r10.0<0;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r13.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$12.src}
        add3 (8|M0)              r14.1<2>:ud   r13.0<1;0>:ud     r56.0<1;0>:ud     r11.0<0>:ud      {I@1}
        mov (8|M0)               r14.0<2>:d    r12.0<1;1,0>:d                  
// Store y[id * n + row] for one live token.
        send.ugm (8|M0)          null     r14     r40:1   0x0            0x04000584           {A@1,$7} // wr:2+1, rd:0; store.ugm.d32.a64
(f0.1)  goto (8|M0)                          L14536                  L14536                
L13576:
(W)     addc (1|M0)              r2.0<1>:ud    r119.0<0;1,0>:ud  0x30:ud              {AccWrEn}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r4.0<0;1,0>:ud    0x5:uw             
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r2.0<0;1,0>:f                    {Compacted,I@3}
(W)     add (1|M0)               r6.1<2>:ud    r3.0<0;1,0>:ud    r4.4<0;1,0>:ud   {I@1}
// Load order[expert * capacity + base + 8t + i]: the token-slot id of the value.
(W)     send.ugm (1|M0)          r7       r6      null:0  0x0            0x02108580           {A@1,$9} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mul (1|M0)               acc0.0<1>:ud  r7.0<0;1,0>:ud    r5.10<0;1,0>:uw  {$9.dst}
(W)     mach (1|M0)              r9.0<1>:ud    r7.0<0;1,0>:ud    r5.5<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r10.1<1>:d    r9.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.7<1>:d     r8.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r10.0<1>:ud   r8.0<0;1,0>:ud    30:w              
        addc (8|M0)              r12.0<1>:ud   r57.0<1;1,0>:ud   r5.7<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r11.0<1>:d    r10.1<0;1,0>:d    r10.0<0;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r13.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$7.src}
        add3 (8|M0)              r14.1<2>:ud   r13.0<1;0>:ud     r56.0<1;0>:ud     r11.0<0>:ud      {I@1}
        mov (8|M0)               r14.0<2>:d    r12.0<1;1,0>:d                  
// Store y[id * n + row] for one live token.
        send.ugm (8|M0)          null     r14     r41:1   0x0            0x04000584           {A@1,$4} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.1) goto (8|M0)                          L14536                  L14536                
L13824:
(W)     addc (1|M0)              r2.0<1>:ud    r119.0<0;1,0>:ud  0x34:ud              {AccWrEn}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r4.0<0;1,0>:d     6:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r2.0<0;1,0>:f                    {Compacted,I@3}
(W)     add (1|M0)               r6.1<2>:ud    r3.0<0;1,0>:ud    r4.4<0;1,0>:ud   {I@1}
// Load order[expert * capacity + base + 8t + i]: the token-slot id of the value.
(W)     send.ugm (1|M0)          r7       r6      null:0  0x0            0x02108580           {A@1,$6} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mul (1|M0)               acc0.0<1>:ud  r7.0<0;1,0>:ud    r5.10<0;1,0>:uw  {$6.dst}
(W)     mach (1|M0)              r9.0<1>:ud    r7.0<0;1,0>:ud    r5.5<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r10.1<1>:d    r9.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.7<1>:d     r8.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r10.0<1>:ud   r8.0<0;1,0>:ud    30:w              
        addc (8|M0)              r12.0<1>:ud   r57.0<1;1,0>:ud   r5.7<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r11.0<1>:d    r10.1<0;1,0>:d    r10.0<0;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r13.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$4.src}
        add3 (8|M0)              r14.1<2>:ud   r13.0<1;0>:ud     r56.0<1;0>:ud     r11.0<0>:ud      {I@1}
        mov (8|M0)               r14.0<2>:d    r12.0<1;1,0>:d                  
// Store y[id * n + row] for one live token.
        send.ugm (8|M0)          null     r14     r42:1   0x0            0x04000584           {A@1,$10} // wr:2+1, rd:0; store.ugm.d32.a64
(f1.0)  goto (8|M0)                          L14536                  L14536                
L14072:
(W)     addc (1|M0)              r2.0<1>:ud    r119.0<0;1,0>:ud  0x38:ud              {AccWrEn}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r4.0<0;1,0>:ud    0x7:uw             
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r2.0<0;1,0>:f                    {Compacted,I@3}
(W)     add (1|M0)               r6.1<2>:ud    r3.0<0;1,0>:ud    r4.4<0;1,0>:ud   {I@1}
// Load order[expert * capacity + base + 8t + i]: the token-slot id of the value.
(W)     send.ugm (1|M0)          r7       r6      null:0  0x0            0x02108580           {A@1,$8} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mul (1|M0)               acc0.0<1>:ud  r7.0<0;1,0>:ud    r5.10<0;1,0>:uw  {$8.dst}
(W)     mach (1|M0)              r9.0<1>:ud    r7.0<0;1,0>:ud    r5.5<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r10.1<1>:d    r9.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.7<1>:d     r8.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r10.0<1>:ud   r8.0<0;1,0>:ud    30:w              
        addc (8|M0)              r12.0<1>:ud   r57.0<1;1,0>:ud   r5.7<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r11.0<1>:d    r10.1<0;1,0>:d    r10.0<0;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r13.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$10.src}
        add3 (8|M0)              r14.1<2>:ud   r13.0<1;0>:ud     r56.0<1;0>:ud     r11.0<0>:ud      {I@1}
        mov (8|M0)               r14.0<2>:d    r12.0<1;1,0>:d                  
// Store y[id * n + row] for one live token.
        send.ugm (8|M0)          null     r14     r43:1   0x0            0x04000584           {A@1,$5} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.1) goto (8|M0)                          L14536                  L14536                
L14320:
(W)     addc (1|M0)              r2.0<1>:ud    r119.0<0;1,0>:ud  0x3C:ud              {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r2.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r3.0<0;1,0>:ud    r4.4<0;1,0>:ud   {I@1}
// Load order[expert * capacity + base + 8t + i]: the token-slot id of the value.
(W)     send.ugm (1|M0)          r7       r6      null:0  0x0            0x02108580           {A@1,$15} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mul (1|M0)               acc0.0<1>:ud  r7.0<0;1,0>:ud    r5.10<0;1,0>:uw  {$15.dst}
(W)     mach (1|M0)              r9.0<1>:ud    r7.0<0;1,0>:ud    r5.5<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r10.1<1>:d    r9.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.7<1>:d     r8.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r10.0<1>:ud   r8.0<0;1,0>:ud    30:w              
        addc (8|M0)              r12.0<1>:ud   r57.0<1;1,0>:ud   r5.7<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r11.0<1>:d    r10.1<0;1,0>:d    r10.0<0;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r13.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$5.src}
        add3 (8|M0)              r14.1<2>:ud   r13.0<1;0>:ud     r56.0<1;0>:ud     r11.0<0>:ud      {I@1}
        mov (8|M0)               r14.0<2>:d    r12.0<1;1,0>:d                  
// Store y[id * n + row] for one live token.
        send.ugm (8|M0)          null     r14     r44:1   0x0            0x04000584           {A@1,$2} // wr:2+1, rd:0; store.ugm.d32.a64
L14536:
        join (8|M0)                          L16680                                
L14552:
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r64.0<1;1,0>:ud   r5.5<0;1,0>:ud  
(W)     mov (1|M0)               r2.0<1>:hf    0x1:hf                             
        sync.nop                             null                             {Compacted,$15.src}
(f0.0)  sel (8|M0)               r6.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw              {F@1}
(f0.1)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        or (8|M0)     (ne)f0.1   null<1>:uw    r3.0<1;1,0>:uw    r6.0<1;1,0>:uw   {I@1}
(f0.1)  goto (8|M0)                          L16680                  L16680                
L14656:
        shl (8|M0)               r2.0<1>:d     r64.0<1;1,0>:d    2:w               {Compacted}
        shr (8|M0)               r3.0<1>:ud    r64.0<1;1,0>:ud   30:w              
        addc (8|M0)              r19.0<1>:ud   r2.0<1;1,0>:ud    r5.2<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r4.0<0;1,0>:ud    0x1:uw             
        add3 (8|M0)              r18.0<1>:ud   acc0.0<1;0>:ud    r3.0<1;0>:ud      r5.3<0>:ud       {I@3}
(W)     addc (1|M0)              r6.0<1>:ud    r119.0<0;1,0>:ud  0x20:ud              {AccWrEn}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$1.src}
(W)     mov (1|M0)               r8.0<2>:f     r6.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r8.1<2>:ud    r7.0<0;1,0>:ud    r4.4<0;1,0>:ud   {I@1}
        sync.nop                             null                             {Compacted,$12.src}
// Load order[expert * capacity + base + 8t + i]: the token-slot id of the value.
(W)     send.ugm (1|M0)          r9       r8      null:0  0x0            0x02108580           {A@1,$14} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mul (1|M0)               acc0.0<1>:ud  r9.0<0;1,0>:ud    r5.10<0;1,0>:uw  {$14.dst}
(W)     mach (1|M0)              r11.0<1>:ud   r9.0<0;1,0>:ud    r5.5<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r2.0<1>:d     r11.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.7<1>:d     r10.0<0;1,0>:d    2:w               {Compacted,I@2}
        sync.nop                             null                             {Compacted,$13.src}
(W)     shr (1|M0)               r12.0<1>:ud   r10.0<0;1,0>:ud   30:w               {$0.src}
        addc (8|M0)              r13.0<1>:ud   r19.0<1;1,0>:ud   r5.7<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r3.0<1>:d     r2.0<0;1,0>:d     r12.0<0;1,0>:d   {Compacted,I@2}
        sync.allrd                           ($0,$2,$3,$4,$5,$6,$8,$9,$10)                
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$7.src}
        add3 (8|M0)              r16.1<2>:ud   r14.0<1;0>:ud     r18.0<1;0>:ud     r3.0<0>:ud       {I@1}
        mov (8|M0)               r16.0<2>:d    r13.0<1;1,0>:d                  
// Store y[id * n + row] for one live token.
        send.ugm (8|M0)          null     r16     r45:1   0x0            0x04000584           {A@1,$7} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.1) goto (8|M0)                          L16680                  L16680                
L14984:
(W)     addc (1|M0)              r2.0<1>:ud    r119.0<0;1,0>:ud  0x24:ud              {AccWrEn}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r4.0<0;1,0>:d     2:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r2.0<0;1,0>:f                    {Compacted,I@3}
(W)     add (1|M0)               r6.1<2>:ud    r3.0<0;1,0>:ud    r4.4<0;1,0>:ud   {I@1}
// Load order[expert * capacity + base + 8t + i]: the token-slot id of the value.
(W)     send.ugm (1|M0)          r7       r6      null:0  0x0            0x02108580           {A@1,$8} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mul (1|M0)               acc0.0<1>:ud  r7.0<0;1,0>:ud    r5.10<0;1,0>:uw  {$8.dst}
(W)     mach (1|M0)              r9.0<1>:ud    r7.0<0;1,0>:ud    r5.5<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r10.1<1>:d    r9.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.7<1>:d     r8.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r10.0<1>:ud   r8.0<0;1,0>:ud    30:w              
        addc (8|M0)              r12.0<1>:ud   r19.0<1;1,0>:ud   r5.7<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r11.0<1>:d    r10.1<0;1,0>:d    r10.0<0;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r13.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r14.1<2>:ud   r13.0<1;0>:ud     r18.0<1;0>:ud     r11.0<0>:ud      {I@1}
        mov (8|M0)               r14.0<2>:d    r12.0<1;1,0>:d                  
// Store y[id * n + row] for one live token.
        send.ugm (8|M0)          null     r14     r46:1   0x0            0x04000584           {A@1,$9} // wr:2+1, rd:0; store.ugm.d32.a64
(f1.0)  goto (8|M0)                          L16680                  L16680                
L15224:
(W)     addc (1|M0)              r2.0<1>:ud    r119.0<0;1,0>:ud  0x28:ud              {AccWrEn}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r4.0<0;1,0>:ud    0x3:uw             
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r2.0<0;1,0>:f                    {Compacted,I@3}
(W)     add (1|M0)               r6.1<2>:ud    r3.0<0;1,0>:ud    r4.4<0;1,0>:ud   {I@1}
// Load order[expert * capacity + base + 8t + i]: the token-slot id of the value.
(W)     send.ugm (1|M0)          r7       r6      null:0  0x0            0x02108580           {A@1,$10} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mul (1|M0)               acc0.0<1>:ud  r7.0<0;1,0>:ud    r5.10<0;1,0>:uw  {$10.dst}
(W)     mach (1|M0)              r9.0<1>:ud    r7.0<0;1,0>:ud    r5.5<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r10.1<1>:d    r9.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.7<1>:d     r8.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r10.0<1>:ud   r8.0<0;1,0>:ud    30:w              
        addc (8|M0)              r12.0<1>:ud   r19.0<1;1,0>:ud   r5.7<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r11.0<1>:d    r10.1<0;1,0>:d    r10.0<0;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r13.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$9.src}
        add3 (8|M0)              r14.1<2>:ud   r13.0<1;0>:ud     r18.0<1;0>:ud     r11.0<0>:ud      {I@1}
        mov (8|M0)               r14.0<2>:d    r12.0<1;1,0>:d                  
// Store y[id * n + row] for one live token.
        send.ugm (8|M0)          null     r14     r47:1   0x0            0x04000584           {A@1,$4} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.1) goto (8|M0)                          L16680                  L16680                
L15472:
(W)     addc (1|M0)              r2.0<1>:ud    r119.0<0;1,0>:ud  0x2C:ud              {AccWrEn}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r4.0<0;1,0>:d     4:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r2.0<0;1,0>:f                    {Compacted,I@3}
(W)     add (1|M0)               r6.1<2>:ud    r3.0<0;1,0>:ud    r4.4<0;1,0>:ud   {I@1}
// Load order[expert * capacity + base + 8t + i]: the token-slot id of the value.
(W)     send.ugm (1|M0)          r7       r6      null:0  0x0            0x02108580           {A@1,$5} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mul (1|M0)               acc0.0<1>:ud  r7.0<0;1,0>:ud    r5.10<0;1,0>:uw  {$5.dst}
(W)     mach (1|M0)              r9.0<1>:ud    r7.0<0;1,0>:ud    r5.5<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r10.1<1>:d    r9.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.7<1>:d     r8.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r10.0<1>:ud   r8.0<0;1,0>:ud    30:w              
        addc (8|M0)              r12.0<1>:ud   r19.0<1;1,0>:ud   r5.7<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r11.0<1>:d    r10.1<0;1,0>:d    r10.0<0;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r13.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$4.src}
        add3 (8|M0)              r14.1<2>:ud   r13.0<1;0>:ud     r18.0<1;0>:ud     r11.0<0>:ud      {I@1}
        mov (8|M0)               r14.0<2>:d    r12.0<1;1,0>:d                  
// Store y[id * n + row] for one live token.
        send.ugm (8|M0)          null     r14     r48:1   0x0            0x04000584           {A@1,$6} // wr:2+1, rd:0; store.ugm.d32.a64
(f0.0)  goto (8|M0)                          L16680                  L16680                
L15720:
(W)     addc (1|M0)              r2.0<1>:ud    r119.0<0;1,0>:ud  0x30:ud              {AccWrEn}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r4.0<0;1,0>:ud    0x5:uw             
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r2.0<0;1,0>:f                    {Compacted,I@3}
(W)     add (1|M0)               r6.1<2>:ud    r3.0<0;1,0>:ud    r4.4<0;1,0>:ud   {I@1}
// Load order[expert * capacity + base + 8t + i]: the token-slot id of the value.
(W)     send.ugm (1|M0)          r7       r6      null:0  0x0            0x02108580           {A@1,$8} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mul (1|M0)               acc0.0<1>:ud  r7.0<0;1,0>:ud    r5.10<0;1,0>:uw  {$8.dst}
(W)     mach (1|M0)              r9.0<1>:ud    r7.0<0;1,0>:ud    r5.5<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r10.1<1>:d    r9.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.7<1>:d     r8.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r10.0<1>:ud   r8.0<0;1,0>:ud    30:w              
        addc (8|M0)              r12.0<1>:ud   r19.0<1;1,0>:ud   r5.7<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r11.0<1>:d    r10.1<0;1,0>:d    r10.0<0;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r13.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$6.src}
        add3 (8|M0)              r14.1<2>:ud   r13.0<1;0>:ud     r18.0<1;0>:ud     r11.0<0>:ud      {I@1}
        mov (8|M0)               r14.0<2>:d    r12.0<1;1,0>:d                  
// Store y[id * n + row] for one live token.
        send.ugm (8|M0)          null     r14     r49:1   0x0            0x04000584           {A@1,$10} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.1) goto (8|M0)                          L16680                  L16680                
L15968:
(W)     addc (1|M0)              r2.0<1>:ud    r119.0<0;1,0>:ud  0x34:ud              {AccWrEn}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r4.0<0;1,0>:d     6:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r2.0<0;1,0>:f                    {Compacted,I@3}
(W)     add (1|M0)               r6.1<2>:ud    r3.0<0;1,0>:ud    r4.4<0;1,0>:ud   {I@1}
// Load order[expert * capacity + base + 8t + i]: the token-slot id of the value.
(W)     send.ugm (1|M0)          r7       r6      null:0  0x0            0x02108580           {A@1,$5} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mul (1|M0)               acc0.0<1>:ud  r7.0<0;1,0>:ud    r5.10<0;1,0>:uw  {$5.dst}
(W)     mach (1|M0)              r9.0<1>:ud    r7.0<0;1,0>:ud    r5.5<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r10.1<1>:d    r9.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.7<1>:d     r8.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r10.0<1>:ud   r8.0<0;1,0>:ud    30:w              
        addc (8|M0)              r12.0<1>:ud   r19.0<1;1,0>:ud   r5.7<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r11.0<1>:d    r10.1<0;1,0>:d    r10.0<0;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r13.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$10.src}
        add3 (8|M0)              r14.1<2>:ud   r13.0<1;0>:ud     r18.0<1;0>:ud     r11.0<0>:ud      {I@1}
        mov (8|M0)               r14.0<2>:d    r12.0<1;1,0>:d                  
// Store y[id * n + row] for one live token.
        send.ugm (8|M0)          null     r14     r50:1   0x0            0x04000584           {A@1,$9} // wr:2+1, rd:0; store.ugm.d32.a64
(f1.0)  goto (8|M0)                          L16680                  L16680                
L16216:
(W)     addc (1|M0)              r2.0<1>:ud    r119.0<0;1,0>:ud  0x38:ud              {AccWrEn}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r4.0<0;1,0>:ud    0x7:uw             
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r2.0<0;1,0>:f                    {Compacted,I@3}
(W)     add (1|M0)               r6.1<2>:ud    r3.0<0;1,0>:ud    r4.4<0;1,0>:ud   {I@1}
// Load order[expert * capacity + base + 8t + i]: the token-slot id of the value.
(W)     send.ugm (1|M0)          r7       r6      null:0  0x0            0x02108580           {A@1,$4} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mul (1|M0)               acc0.0<1>:ud  r7.0<0;1,0>:ud    r5.10<0;1,0>:uw  {$4.dst}
(W)     mach (1|M0)              r9.0<1>:ud    r7.0<0;1,0>:ud    r5.5<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r10.1<1>:d    r9.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.7<1>:d     r8.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r10.0<1>:ud   r8.0<0;1,0>:ud    30:w              
        addc (8|M0)              r12.0<1>:ud   r19.0<1;1,0>:ud   r5.7<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r11.0<1>:d    r10.1<0;1,0>:d    r10.0<0;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r13.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$9.src}
        add3 (8|M0)              r14.1<2>:ud   r13.0<1;0>:ud     r18.0<1;0>:ud     r11.0<0>:ud      {I@1}
        mov (8|M0)               r14.0<2>:d    r12.0<1;1,0>:d                  
// Store y[id * n + row] for one live token.
        send.ugm (8|M0)          null     r14     r51:1   0x0            0x04000584           {A@1,$8} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.1) goto (8|M0)                          L16680                  L16680                
L16464:
(W)     addc (1|M0)              r2.0<1>:ud    r119.0<0;1,0>:ud  0x3C:ud              {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r2.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r3.0<0;1,0>:ud    r4.4<0;1,0>:ud   {I@1}
// Load order[expert * capacity + base + 8t + i]: the token-slot id of the value.
(W)     send.ugm (1|M0)          r7       r6      null:0  0x0            0x02108580           {A@1,$5} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mul (1|M0)               acc0.0<1>:ud  r7.0<0;1,0>:ud    r5.10<0;1,0>:uw  {$5.dst}
(W)     mach (1|M0)              r9.0<1>:ud    r7.0<0;1,0>:ud    r5.5<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r10.1<1>:d    r9.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.7<1>:d     r8.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r10.0<1>:ud   r8.0<0;1,0>:ud    30:w              
        addc (8|M0)              r12.0<1>:ud   r19.0<1;1,0>:ud   r5.7<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r11.0<1>:d    r10.1<0;1,0>:d    r10.0<0;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r13.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$8.src}
        add3 (8|M0)              r14.1<2>:ud   r13.0<1;0>:ud     r18.0<1;0>:ud     r11.0<0>:ud      {I@1}
        mov (8|M0)               r14.0<2>:d    r12.0<1;1,0>:d                  
// Store y[id * n + row] for one live token.
        send.ugm (8|M0)          null     r14     r52:1   0x0            0x04000584           {A@1,$6} // wr:2+1, rd:0; store.ugm.d32.a64
L16680:
        join (8|M0)                          L16696                                
L16696:
(W)     mov (8|M0)               r127.0<1>:f   r117.0<1;1,0>:f                  {Compacted,$2.src}
// End of thread.
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L16720:
(W)     mov (16|M0)              null<1>:ud    0x74CE7792:ud                             
(W)     mov (16|M0)              null<1>:ud    0xE9649A5F:ud                             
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
