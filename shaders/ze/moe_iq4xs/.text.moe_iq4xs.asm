// moe_iq4xs(x, gate, up, routes, act, k, n): act[slot][r] = silu(gate_e[r] . x) * (up_e[r] . x), e = routes[slot].
// Grid (n / 16, used); native SIMD8, one row per subgroup, stateless 64-bit addressing. Baseline ../moe_iq4xs.cl.
// SLM pairs[256] (2 KB) holds each byte's two codebook values as floats: one gather decodes two weights.
// Lane l takes block words l + 8p: sub-block j = l / 4 + 2p, x values 32j + 4 (l % 4) .. + 3 and + 16 .. + 19.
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
(W)     mov (8|M0)               r90.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
        cmp (8|M0)    (lt)f1.0   null<1>:uw    r1.0<1;1,0>:uw    0x100:uw              {A@1}
(W)     mov (1|M0)               r91.0<1>:d    r90.1<0;1,0>:d                   {I@3}
(~f1.0) goto (8|M0)                          L912                  L912                
// Fill pairs[e] for e = local id and local id + 128 (codebook of the low and the high nibble).
L352:
        and (8|M0)               r2.0<1>:w     r1.0<1;1,0>:w     15:w              
(W)     mov (1|M0)               r2.4<1>:f     5.310016e-16:f                              
        cmp (8|M0)    (lt)f1.0   null<1>:uw    r2.0<1;1,0>:uw    0xC:uw              {I@1}
        cmp (8|M0)    (lt)f0.1   null<1>:uw    r2.0<1;1,0>:uw    0x8:uw             
        cmp (8|M0)    (lt)f0.0   null<1>:uw    r2.0<1;1,0>:uw    0x4:uw             
        shl (8|M0)               r98.0<1>:w    r1.0<1;1,0>:w     3:w              
        shr (8|M0)               r3.0<1>:uw    r1.0<1;1,0>:uw    1:w               {$1.dst}
(W)     mov (1|M0)               r5.8<1>:hf    0x18:hf                              {$2.dst}
        cmp (8|M0)    (lt)f1.1   null<1>:uw    r1.0<1;1,0>:uw    0xC0:uw             
(f1.0)  sel (8|M0)               r6.0<1>:d     r2.4<0;1,0>:d     1901675829:d               {F@2}
(f0.1)  mov (8|M0)               r6.0<1>:f     0xF6EADDCF:f                               {I@1}
(f0.0)  mov (8|M0)               r6.0<1>:f     0xBFAD9881:f                              
        cmp (8|M0)    (lt)f0.1   null<1>:uw    r1.0<1;1,0>:uw    0x80:uw              {F@2}
        cmp (8|M0)    (lt)f0.0   null<1>:uw    r1.0<1;1,0>:uw    0x40:uw              {F@1}
        bfn.0x78 (8|M0)          r7.0<1>:uw    r98.0<1;0>:uw     r5.8<0;0>:w       24:w               // (~s0|~s1)^~s2
        bfn.0x78 (8|M0)          r9.0<1>:uw    r3.0<1;0>:uw      r5.8<0;0>:w       24:w               // (~s0|~s1)^~s2
(f1.1)  sel (8|M0)               r8.0<1>:d     r2.4<0;1,0>:d     1901675829:d              
        shl (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     r7.0<1;1,0>:uw   {I@3}
(f0.1)  mov (8|M0)               r8.0<1>:f     0xF6EADDCF:f                               {I@2}
        mov (8|M0)               r93.0<1>:d    r9.0<1;1,0>:uw                  
(f0.0)  mov (8|M0)               r8.0<1>:f     0xBFAD9881:f                              
        asr (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     24:w               {Compacted,I@2}
        shl (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     r93.0<1;1,0>:d   {Compacted,A@1}
        mov (8|M0)               r102.0<1>:f   r6.0<1;1,0>:d                    {Compacted,I@2}
        asr (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     24:w               {Compacted,I@1}
        mov (8|M0)               r11.0<1>:f    r103.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r2.0<1>:ud    r98.0<1;1,0>:uw                 
        mov (8|M0)               r10.0<1>:f    r102.0<1;1,0>:f                  {Compacted,F@2}
        mov (8|M0)               r11.0<1>:f    r8.0<1;1,0>:d                    {Compacted,I@2}
// Store pairs[e].
        send.slm (8|M0)          null     r2      r10:2   0x0            0x02001504           {A@1,$3} // wr:1+2, rd:0; store.slm.d32x2.a32
(~f0.1) goto (8|M0)                          L912                  L912                
L792:
(W)     mov (1|M0)               r2.0<1>:f     5.310016e-16:f                               {$3.src}
        or (8|M0)                r6.0<1>:w     r98.0<1;1,0>:w    1024:w              
(f0.0)  sel (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     1901675829:d               {F@1}
        mov (8|M0)               r7.0<1>:ud    r6.0<1;1,0>:uw                   {I@2}
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   r93.0<1;1,0>:d  
        shr (8|M0)               r3.0<1>:ud    r3.0<1;1,0>:ud    24:w               {I@1}
        mov (8|M0)               r103.0<1>:f   r3.0<1;1,0>:ud                   {Compacted,I@1}
// Store pairs[e + 128].
        send.slm (8|M0)          null     r7      r102:2  0x0            0x02001504           {A@1,$4} // wr:1+2, rd:0; store.slm.d32x2.a32
L912:
        join (8|M0)                          L928                                
L928:
        sync.nop                             null                             {Compacted,$3.src}
// SLM fence, then the barrier: the table is complete.
(W)     send.slm (1|M0)          r2       r90     null:0  0x0            0x0210001F           {$5} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$1.dst}
(W)     mov (2|M0)               r3.10<1>:ub   r90.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$5.dst}
// Signal the work-group barrier.
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$6} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     shl (1|M0)               r5.4<1>:d     r91.0<0;1,0>:d    4:w               {Compacted,$2.dst}
(W)     add (1|M0)               r91.1<1>:d    r90.8<0;1,0>:ub   r5.4<0;1,0>:d    {I@1}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r91.1<0;1,0>:ud   r5.3<0;1,0>:ud   {I@1}
// A subgroup past the last row stops here.
(~f1.0) goto (8|M0)                          L6600                  L6600                
L1080:
(W)     mov (1|M0)               r91.2<1>:d    r90.6<0;1,0>:d                  
(W)     shr (1|M0)               r91.3<1>:ud   r5.2<0;1,0>:ud    8:w              
(W)     shl (1|M0)               r2.0<1>:d     r91.2<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.1<1>:ud    r91.2<0;1,0>:ud   30:w              
        sync.nop                             null                             {Compacted,$6.src}
(W)     addc (1|M0)              r3.0<1>:ud    r2.0<0;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r91.3<0;1,0>:d    0:w              
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r8.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r8.1<2>:ud    r6.0<0;0>:ud      r2.1<0;0>:ud      r4.7<0>:ud       {I@1}
(W)     mov (8|M0)               r99.0<1>:w    0x76543210:v                              
        sync.nop                             null                             {Compacted,$4.src}
// Load routes[slot], the expert.
(W)     send.ugm (1|M0)          r7       r8      null:0  0x0            0x02108580           {A@1,$7} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mul (1|M0)               acc0.0<1>:ud  r7.0<0;1,0>:ud    r5.6<0;1,0>:uw   {$7.dst}
(W)     mach (1|M0)              r10.0<1>:ud   r7.0<0;1,0>:ud    r5.3<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r11.0<1>:ud   r9.0<0;1,0>:ud    r91.1<0;1,0>:ud  {AccWrEn,I@1}
(W)     mov (1|M0)               r12.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r11.0<0;1,0>:ud   r91.6<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r14.0<1>:ud   r11.0<0;1,0>:ud   r91.3<0;1,0>:ud  {AccWrEn}
(W)     add (1|M0)               r5.4<1>:ud    r12.0<0;1,0>:ud   r10.0<0;1,0>:ud  {Compacted,I@3}
(W)     mov (1|M0)               r13.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r91.3<0;1,0>:ud   r5.8<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r2.0<1>:d     r91.3<0;1,0>:ud   r5.4<0;1,0>:d   
(W)     mul (1|M0)               acc0.0<1>:ud  r13.0<0;1,0>:ud   0x88:uw              {I@3}
(W)     mach (1|M0)              r7.0<1>:ud    r13.0<0;1,0>:ud   0x88:ud              {AccWrEn}
(W)     add (1|M0)               r3.0<1>:d     r14.0<0;1,0>:d    r2.0<0;1,0>:d    {Compacted,I@3}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               r8.0<1>:d     r3.0<0;1,0>:d     0x88:uw              {I@2}
(W)     addc (1|M0)              r9.0<1>:ud    r6.0<0;1,0>:ud    r4.2<0;1,0>:ud   {AccWrEn,I@2}
(W)     add (1|M0)               r15.0<1>:d    r7.0<0;1,0>:d     r8.0<0;1,0>:d    {Compacted,I@2}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r126.0<1>:ud  r6.0<0;1,0>:ud    r4.4<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r126.1<1>:ud  r9.0<0;1,0>:ud                   {I@4}
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r91.4<1>:ud   r10.0<0;0>:ud     r15.0<0;0>:ud     r4.3<0>:ud       {I@4}
(W)     add3 (1|M0)              r91.5<1>:ud   r11.0<0;0>:ud     r15.0<0;0>:ud     r4.5<0>:ud       {I@2}
(~f0.1) goto (8|M0)                          L1616                  L1616                
L1576:
        mov (8|M0)               r110.0<1>:ud  0x0:ud                             
        mov (8|M0)               r111.0<1>:f   0.0:f                               {Compacted}
        goto (8|M0)                          L1616                  L6064                
L1616:
        join (8|M0)                          L6064                                
L1632:
        shl (8|M0)               r6.0<1>:d     r99.0<1;1,0>:uw   4:w              
        shl (8|M0)               r2.0<1>:d     r99.0<1;1,0>:uw   5:w              
        shr (8|M0)               r9.0<1>:ud    r99.0<1;1,0>:uw   2:w              
        and (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     48:w               {Compacted,I@3}
        and (8|M0)               r3.0<1>:d     r2.0<1;1,0>:d     896:w               {Compacted,I@3}
        add (8|M0)               r10.0<1>:d    r9.0<1;1,0>:d     2:w               {Compacted,I@3}
        addc (8|M0)              r7.0<1>:ud    r4.0<0;1,0>:ud    r6.0<1;1,0>:ud   {AccWrEn,Compacted,I@3}
        add (8|M0)               acc2.0<1>:d   r9.0<1;1,0>:d     4:w               {Compacted}
        add (8|M0)               r6.0<1>:d     r9.0<1;1,0>:d     6:w               {Compacted}
        shl (8|M0)               r11.0<1>:d    r10.0<1;1,0>:d    2:w               {Compacted,I@4}
        add (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud  r4.1<0;1,0>:ud  
        shl (8|M0)               r12.0<1>:d    acc2.0<1;1,0>:d   2:w              
        shl (8|M0)               r13.0<1>:d    r6.0<1;1,0>:d     2:w               {Compacted,I@4}
        addc (8|M0)              r122.0<1>:ud  r7.0<1;1,0>:ud    r3.0<1;1,0>:ud   {AccWrEn,Compacted}
        and (8|M0)               r114.0<1>:d   r99.0<1;1,0>:uw   28:w              
(W)     mov (1|M0)               r91.6<1>:d    15:w                              
(W)     mov (1|M0)               r91.7<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r98.4<1>:d    0:w                              
        mov (8|M0)               r111.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r110.0<1>:f   0.0:f                               {Compacted}
(W)     mov (2|M0)               r99.4<1>:d    r126.0<1;1,0>:d                 
        shl (8|M0)               r115.0<1>:d   r9.0<1;1,0>:d     1:w               {Compacted}
        shl (8|M0)               r117.0<1>:d   r10.0<1;1,0>:d    1:w               {Compacted}
        shl (8|M0)               r119.0<1>:d   acc2.0<1;1,0>:d   1:w              
        shl (8|M0)               r121.0<1>:d   r6.0<1;1,0>:d     1:w               {Compacted}
        and (8|M0)               r116.0<1>:d   r11.0<1;1,0>:d    28:w               {Compacted}
        and (8|M0)               r118.0<1>:d   r12.0<1;1,0>:d    28:w               {Compacted}
        and (8|M0)               r120.0<1>:d   r13.0<1;1,0>:d    28:w               {Compacted}
        add (8|M0)               r123.0<1>:ud  acc0.0<1;1,0>:ud  r8.0<1;1,0>:ud  
// Loop over the k / 256 blocks: x once, then the gate and the up block.
L1952:
(W)     shl (1|M0)               r2.0<1>:d     r98.4<0;1,0>:d    8:w               {Compacted,I@7}
(W)     mov (1|M0)               r38.0<2>:d    r99.5<0;1,0>:d                   {I@7}
(W)     shl (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.4<1>:ud    r2.0<0;1,0>:ud    30:w              
        addc (8|M0)              r3.0<1>:ud    r2.1<0;1,0>:ud    r122.0<1;1,0>:ud {AccWrEn,Compacted,I@2}
(W)     mov (1|M0)               r38.1<2>:d    r91.4<0;1,0>:d                  
        add3 (8|M0)              r6.0<1>:ud    acc0.0<1;0>:ud    r5.4<0;0>:ud      r123.0<1>:ud     {I@3}
        addc (8|M0)              r7.0<1>:ud    r3.0<1;1,0>:ud    0x40:ud              {AccWrEn,Compacted,I@3}
(W)     mov (1|M0)               r40.0<2>:d    r99.4<0;1,0>:d                  
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r9.0<1>:ud    r3.0<1;1,0>:ud    0x100:ud              {AccWrEn,Compacted}
(W)     mov (1|M0)               r40.1<2>:d    r91.5<0;1,0>:d                  
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r11.0<1>:ud   r3.0<1;1,0>:ud    0x140:ud              {AccWrEn,Compacted}
// Load the block's first word: d (half) and the 16 high scale bits.
(W)     send.ugm (1|M0)          r42      r38     null:0  0x0            0x04100580           {A@7,$8} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r13.0<1>:ud   r3.0<1;1,0>:ud    0x200:ud              {AccWrEn,Compacted}
        mov (8|M0)               r44.0<2>:d    r3.0<1;1,0>:d                   
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r15.0<1>:ud   r3.0<1;1,0>:ud    0x240:ud              {AccWrEn,Compacted}
        mov (8|M0)               r44.1<2>:d    r6.0<1;1,0>:d                   
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r2.0<1>:ud    r3.0<1;1,0>:ud    0x300:ud              {AccWrEn,Compacted}
// Load 4 values of x (one of the lane's 8 float4).
        send.ugm (8|M0)          r50      r44     null:0  0x0            0x04403580           {A@3,$9} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r17.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r18.0<1>:ud   r3.0<1;1,0>:ud    0x340:ud              {AccWrEn,Compacted}
        add (8|M0)               r38.1<2>:ud   r10.0<1;1,0>:ud   r6.0<1;1,0>:ud   {Compacted,$8.src}
        mov (8|M0)               r19.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r20.0<1>:ud   r99.5<0;1,0>:ud   0x4:ud              {AccWrEn}
        mov (8|M0)               r38.0<2>:d    r9.0<1;1,0>:d                   
(W)     mov (1|M0)               r21.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r22.0<1>:ud   r99.4<0;1,0>:ud   0x4:ud              {AccWrEn}
(W)     mov (1|M0)               r46.0<2>:f    r20.0<0;1,0>:f                   {Compacted,I@4}
(W)     mov (1|M0)               r23.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r24.0<1>:ud   r99.5<0;1,0>:ud   0x8:ud              {AccWrEn}
(W)     add (1|M0)               r46.1<2>:ud   r21.0<0;1,0>:ud   r91.4<0;1,0>:ud  {I@4}
(W)     mov (1|M0)               r25.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r26.0<1>:ud   r99.4<0;1,0>:ud   0x8:ud              {AccWrEn}
(W)     mov (1|M0)               r5.4<2>:d     r24.0<0;1,0>:d                   {I@4}
(W)     add (1|M0)               r5.5<2>:ud    r25.0<0;1,0>:ud   r91.4<0;1,0>:ud  {I@3}
(W)     mov (1|M0)               r27.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r5.6<2>:d     r26.0<0;1,0>:d                   {I@4}
(W)     mov (2|M0)               r28.0<1>:ud   r5.4<1;1,0>:ud                   {I@3}
(W)     add (1|M0)               r5.7<2>:ud    r27.0<0;1,0>:ud   r91.5<0;1,0>:ud  {I@3}
// Load the block's 32 nibble words at once (transposed: one message for the subgroup).
(W)     send.ugm (1|M0)          r30      r28     null:0  0x0            0x0240E580           {A@2,$10} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     mov (2|M0)               r29.0<1>:ud   r5.6<1;1,0>:ud                   {I@1}
// Load the block's first word: d (half) and the 16 high scale bits.
(W)     send.ugm (1|M0)          r24      r40     null:0  0x0            0x04100580           {$11} // wr:2+0, rd:1; load.ugm.d32.a64
// Load the block's 32 nibble words at once (transposed: one message for the subgroup).
(W)     send.ugm (1|M0)          r34      r29     null:0  0x0            0x0240E580           {A@1,$12} // wr:1+0, rd:4; load.ugm.d32x32t.a64
        add (8|M0)               r26.1<2>:ud   r8.0<1;1,0>:ud    r6.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r26.0<2>:d    r7.0<1;1,0>:d                   
(W)     add (1|M0)               r28.1<2>:ud   r23.0<0;1,0>:ud   r91.5<0;1,0>:ud  {$10.src}
// Load 4 values of x (one of the lane's 8 float4).
        send.ugm (8|M0)          r62      r26     null:0  0x0            0x04403580           {A@2,$13} // wr:2+0, rd:4; load.ugm.d32x4.a64
(W)     mov (1|M0)               r28.0<2>:f    r22.0<0;1,0>:f                   {Compacted}
        add (8|M0)               r40.1<2>:ud   r12.0<1;1,0>:ud   r6.0<1;1,0>:ud   {Compacted,$11.src}
        mov (8|M0)               r40.0<2>:d    r11.0<1;1,0>:d                  
        sync.nop                             null                             {Compacted,F@2}
// Load the 4 bytes of low scale nibbles.
(W)     send.ugm (1|M0)          r25      r46     null:0  0x0            0x02108580           {$14} // wr:1+0, rd:1; load.ugm.d32x1t.a64
// Load 4 values of x (one of the lane's 8 float4).
        send.ugm (8|M0)          r74      r38     null:0  0x0            0x04403580           {$15} // wr:2+0, rd:4; load.ugm.d32x4.a64
        sync.nop                             null                             {Compacted,$12.src}
// Load the 4 bytes of low scale nibbles.
(W)     send.ugm (1|M0)          r29      r28     null:0  0x0            0x02108580           {A@1,$0} // wr:1+0, rd:1; load.ugm.d32x1t.a64
// Load 4 values of x (one of the lane's 8 float4).
        send.ugm (8|M0)          r78      r40     null:0  0x0            0x04403580           {A@1,$1} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r20.1<2>:ud   r14.0<1;1,0>:ud   r6.0<1;1,0>:ud   {Compacted}
        add (8|M0)               r22.1<2>:ud   r16.0<1;1,0>:ud   r6.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r20.0<2>:d    r13.0<1;1,0>:d                  
        mov (8|M0)               r22.0<2>:d    r15.0<1;1,0>:d                  
// Load 4 values of x (one of the lane's 8 float4).
        send.ugm (8|M0)          r54      r20     null:0  0x0            0x04403580           {A@2,$2} // wr:2+0, rd:4; load.ugm.d32x4.a64
// Load 4 values of x (one of the lane's 8 float4).
        send.ugm (8|M0)          r58      r22     null:0  0x0            0x04403580           {A@1,$3} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r8.1<2>:ud    r19.0<1;1,0>:ud   r6.0<1;1,0>:ud   {Compacted}
        add (8|M0)               r26.1<2>:ud   r17.0<1;1,0>:ud   r6.0<1;1,0>:ud   {Compacted,$13.src}
        mov (8|M0)               r8.0<2>:d     r18.0<1;1,0>:d                  
        mov (8|M0)               r26.0<2>:d    r2.0<1;1,0>:d                   
        sync.nop                             null                             {Compacted,$14.src}
// Load 4 values of x (one of the lane's 8 float4).
        send.ugm (8|M0)          r46      r8      null:0  0x0            0x04403580           {A@2,$4} // wr:2+0, rd:4; load.ugm.d32x4.a64
// Load 4 values of x (one of the lane's 8 float4).
        send.ugm (8|M0)          r106     r26     null:0  0x0            0x04403580           {A@1,$5} // wr:2+0, rd:4; load.ugm.d32x4.a64
(W)     mov (1|M0)               r5.4<1>:d     r42.1<0;1,0>:uw                  {$8.dst}
(W)     mov (1|M0)               r2.1<1>:f     r42.0<0;1,0>:hf                 
        sync.nop                             null                             {Compacted,$2.src}
        shr (8|M0)               r20.0<1>:ud   r5.4<0;1,0>:ud    r115.0<1;1,0>:d  {I@1}
        shr (8|M0)               r40.0<1>:ud   r5.4<0;1,0>:ud    r117.0<1;1,0>:d  {$1.src}
        shl (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    4:w               {Compacted,I@2}
        shl (8|M0)               r40.0<1>:d    r40.0<1;1,0>:d    4:w               {Compacted,I@2}
        and (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    48:w               {Compacted,I@2}
        shr (8|M0)               r92.0<1>:ud   r5.4<0;1,0>:ud    r121.0<1;1,0>:d 
        and (8|M0)               r40.0<1>:d    r40.0<1;1,0>:d    48:w               {Compacted,I@3}
        shl (8|M0)               r92.0<1>:d    r92.0<1;1,0>:d    4:w               {Compacted,I@2}
(W)     add (1|M0)               r98.4<1>:d    r98.4<0;1,0>:d    1:w              
        and (8|M0)               r92.0<1>:d    r92.0<1;1,0>:d    48:w               {Compacted,I@2}
(W)     addc (1|M0)              r124.0<1>:ud  r99.5<0;1,0>:ud   0x88:ud              {AccWrEn}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r98.4<0;1,0>:ud   r91.3<0;1,0>:ud  {I@3}
        shr (8|M0)               r3.0<1>:ud    r30.0<1;1,0>:ud   21:w               {$10.dst}
        shr (8|M0)               r10.0<1>:ud   r30.0<1;1,0>:ud   13:w              
        shr (8|M0)               r11.0<1>:ud   r31.0<1;1,0>:ud   21:w              
        and (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     2040:w               {Compacted,I@3}
        shr (8|M0)               r7.0<1>:ud    r34.0<1;1,0>:ud   21:w               {$12.dst}
// SLM gather pairs[byte]: the two weights of one nibble byte.
        send.slm (8|M0)          r13      r3      null:0  0x0            0x02201500           {A@2,$6} // wr:1+0, rd:2; load.slm.d32x2.a32
        shr (8|M0)               r6.0<1>:ud    r30.0<1;1,0>:ud   5:w              
        shr (8|M0)               r8.0<1>:ud    r31.0<1;1,0>:ud   13:w               {$4.src}
        and (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    2040:w               {Compacted}
        and (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    2040:w               {Compacted}
        and (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     2040:w               {Compacted,I@5}
        shr (8|M0)               r9.0<1>:ud    r32.0<1;1,0>:ud   21:w              
        shr (8|M0)               r12.0<1>:ud   r34.0<1;1,0>:ud   13:w              
        sync.nop                             null                             {Compacted,$3.src}
// SLM gather pairs[byte]: the two weights of one nibble byte.
        send.slm (8|M0)          r22      r10     null:0  0x0            0x02201500           {A@5,$7} // wr:1+0, rd:2; load.slm.d32x2.a32
// SLM gather pairs[byte]: the two weights of one nibble byte.
        send.slm (8|M0)          r18      r11     null:0  0x0            0x02201500           {A@4,$8} // wr:1+0, rd:2; load.slm.d32x2.a32
// SLM gather pairs[byte]: the two weights of one nibble byte.
        send.slm (8|M0)          r15      r7      null:0  0x0            0x02201500           {A@3,$10} // wr:1+0, rd:2; load.slm.d32x2.a32
        and (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     2040:w               {Compacted}
        and (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     2040:w               {Compacted}
        shr (8|M0)               r7.0<1>:ud    r31.0<1;1,0>:ud   5:w               {$10.src}
        shr (8|M0)               r28.0<1>:ud   r32.0<1;1,0>:ud   13:w               {$0.src}
        shr (8|M0)               r38.0<1>:ud   r33.0<1;1,0>:ud   21:w               {$15.src}
(W)     mov (1|M0)               r2.0<1>:d     r24.1<0;1,0>:uw                  {$11.dst}
        shr (8|M0)               r17.0<1>:ud   r34.0<1;1,0>:ud   5:w              
        shl (8|M0)               r3.0<1>:d     r30.0<1;1,0>:d    3:w               {Compacted,$6.src}
        and (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     2040:w               {Compacted,I@7}
        and (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    2040:w               {Compacted,I@7}
        sync.nop                             null                             {Compacted,$9.src}
// SLM gather pairs[byte]: the two weights of one nibble byte.
        send.slm (8|M0)          r44      r6      null:0  0x0            0x02201500           {A@7,$12} // wr:1+0, rd:2; load.slm.d32x2.a32
// SLM gather pairs[byte]: the two weights of one nibble byte.
        send.slm (8|M0)          r66      r8      null:0  0x0            0x02201500           {A@7,$11} // wr:1+0, rd:2; load.slm.d32x2.a32
        and (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     2040:w               {Compacted,I@7}
// SLM gather pairs[byte]: the two weights of one nibble byte.
        send.slm (8|M0)          r10      r9      null:0  0x0            0x02201500           {A@3,$9} // wr:1+0, rd:2; load.slm.d32x2.a32
        sync.nop                             null                             {Compacted,$5.src}
// SLM gather pairs[byte]: the two weights of one nibble byte.
        send.slm (8|M0)          r26      r12     null:0  0x0            0x02201500           {A@2,$13} // wr:1+0, rd:2; load.slm.d32x2.a32
        shl (8|M0)               r41.0<1>:d    r31.0<1;1,0>:d    3:w               {Compacted}
        shr (8|M0)               r43.0<1>:ud   r32.0<1;1,0>:ud   5:w              
        shr (8|M0)               r70.0<1>:ud   r33.0<1;1,0>:ud   13:w              
        shl (8|M0)               r39.0<1>:d    r34.0<1;1,0>:d    3:w               {Compacted}
        and (8|M0)               r28.0<1>:d    r28.0<1;1,0>:d    2040:w               {Compacted}
        and (8|M0)               r38.0<1>:d    r38.0<1;1,0>:d    2040:w               {Compacted}
        shr (8|M0)               r21.0<1>:ud   r2.0<0;1,0>:ud    r115.0<1;1,0>:d 
        and (8|M0)               r17.0<1>:d    r17.0<1;1,0>:d    2040:w               {Compacted}
        and (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     2040:w               {Compacted}
// SLM gather pairs[byte]: the two weights of one nibble byte.
        send.slm (8|M0)          r88      r7      null:0  0x0            0x02201500           {A@7,$14} // wr:1+0, rd:2; load.slm.d32x2.a32
// SLM gather pairs[byte]: the two weights of one nibble byte.
        send.slm (8|M0)          r94      r28     null:0  0x0            0x02201500           {A@5,$15} // wr:1+0, rd:2; load.slm.d32x2.a32
// SLM gather pairs[byte]: the two weights of one nibble byte.
        send.slm (8|M0)          r86      r38     null:0  0x0            0x02201500           {A@4,$0} // wr:1+0, rd:2; load.slm.d32x2.a32
// SLM gather pairs[byte]: the two weights of one nibble byte.
        send.slm (8|M0)          r68      r17     null:0  0x0            0x02201500           {A@2,$1} // wr:1+0, rd:2; load.slm.d32x2.a32
// SLM gather pairs[byte]: the two weights of one nibble byte.
        send.slm (8|M0)          r84      r3      null:0  0x0            0x02201500           {A@1,$2} // wr:1+0, rd:2; load.slm.d32x2.a32
        sync.nop                             null                             {Compacted,$6.dst}
        mul (8|M0)               acc2.0<1>:f   r13.0<1;1,0>:f    r53.0<1;1,0>:f   {Compacted,$9.dst}
        sync.nop                             null                             {Compacted,$11.src}
        mul (8|M0)               r8.0<1>:f     r14.0<1;1,0>:f    r65.0<1;1,0>:f   {Compacted,$13.dst}
        and (8|M0)               r41.0<1>:d    r41.0<1;1,0>:d    2040:w               {Compacted}
        and (8|M0)               r43.0<1>:d    r43.0<1;1,0>:d    2040:w               {Compacted}
        and (8|M0)               r70.0<1>:d    r70.0<1;1,0>:d    2040:w               {Compacted}
        and (8|M0)               r39.0<1>:d    r39.0<1;1,0>:d    2040:w               {Compacted}
        shl (8|M0)               r21.0<1>:d    r21.0<1;1,0>:d    4:w               {Compacted}
        shl (8|M0)               r13.0<1>:d    r32.0<1;1,0>:d    3:w               {Compacted,F@2}
        shr (8|M0)               r14.0<1>:ud   r33.0<1;1,0>:ud   5:w               {F@1}
        shr (8|M0)               r71.0<1>:ud   r25.0<0;1,0>:ud   r114.0<1;1,0>:d  {$14.dst}
        shr (8|M0)               r9.0<1>:ud    r5.4<0;1,0>:ud    r119.0<1;1,0>:d  {$9.src}
        shr (8|M0)               r12.0<1>:ud   r2.0<0;1,0>:ud    r117.0<1;1,0>:d  {$13.src}
// SLM gather pairs[byte]: the two weights of one nibble byte.
        send.slm (8|M0)          r96      r41     null:0  0x0            0x02201500           {A@7,$6} // wr:1+0, rd:2; load.slm.d32x2.a32
// SLM gather pairs[byte]: the two weights of one nibble byte.
        send.slm (8|M0)          r104     r43     null:0  0x0            0x02201500           {A@7,$3} // wr:1+0, rd:2; load.slm.d32x2.a32
// SLM gather pairs[byte]: the two weights of one nibble byte.
        send.slm (8|M0)          r100     r39     null:0  0x0            0x02201500           {A@7,$4} // wr:1+0, rd:2; load.slm.d32x2.a32
        shr (8|M0)               r82.0<1>:ud   r29.0<0;1,0>:ud   r114.0<1;1,0>:d  {$0.dst}
        sync.nop                             null                             {Compacted,$8.dst}
        sync.nop                             null                             {Compacted,$14.src}
        mul (8|M0)               r7.0<1>:f     r19.0<1;1,0>:f    r81.0<1;1,0>:f   {Compacted,$1.dst}
        mul (8|M0)               r28.0<1>:f    r18.0<1;1,0>:f    r77.0<1;1,0>:f   {Compacted,$15.dst}
        sync.nop                             null                             {Compacted,$1.src}
        mul (8|M0)               r17.0<1>:f    r16.0<1;1,0>:f    r65.0<1;1,0>:f   {Compacted,$10.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r52.0<1;0>:f      r22.0<1>:f       {$7.dst}
        and (8|M0)               r21.0<1>:d    r21.0<1;1,0>:d    48:w               {Compacted,I@7}
        and (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    2040:w               {Compacted,I@7}
        and (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    2040:w               {Compacted,I@7}
        mad (8|M0)               acc3.0<1>:f   r8.0<1;0>:f       r64.0<1;0>:f      r23.0<1>:f       {Compacted}
// SLM gather pairs[byte]: the two weights of one nibble byte.
        send.slm (8|M0)          r22      r70     null:0  0x0            0x02201500           {A@1,$8} // wr:1+0, rd:2; load.slm.d32x2.a32
        shl (8|M0)               r6.0<1>:d     r33.0<1;1,0>:d    3:w               {Compacted,$12.src}
        mul (8|M0)               r72.0<1>:f    r15.0<1;1,0>:f    r53.0<1;1,0>:f   {Compacted}
        shr (8|M0)               r3.0<1>:ud    r25.0<0;1,0>:ud   r116.0<1;1,0>:d  {$2.src}
        shl (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     4:w               {Compacted,I@7}
        shl (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    4:w               {Compacted,I@7}
        bfn.0xF8 (8|M0)          r15.0<1>:ud   r71.0<1;0>:ud     r91.6<0;0>:ud     r20.0<1>:ud      {F@1} // s0&s1|s2
// SLM gather pairs[byte]: the two weights of one nibble byte.
        send.slm (8|M0)          r112     r14     null:0  0x0            0x02201500           {A@6,$10} // wr:1+0, rd:2; load.slm.d32x2.a32
        bfn.0xF8 (8|M0)          r38.0<1>:ud   r82.0<1;0>:ud     r91.6<0;0>:ud     r21.0<1>:ud      {$0.src} // s0&s1|s2
        mad (8|M0)               r8.0<1>:f     acc2.0<1;0>:f     r51.0<1;0>:f      r44.0<1>:f       {$12.dst}
        mad (8|M0)               r18.0<1>:f    acc3.0<1;0>:f     r63.0<1;0>:f      r45.0<1>:f      
// SLM gather pairs[byte]: the two weights of one nibble byte.
        send.slm (8|M0)          r44      r13     null:0  0x0            0x02201500           {A@1,$7} // wr:1+0, rd:2; load.slm.d32x2.a32
        and (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     2040:w               {Compacted,I@6}
        mad (8|M0)               acc3.0<1>:f   r28.0<1;0>:f      r76.0<1;0>:f      r66.0<1>:f       {Compacted,$11.dst}
        mad (8|M0)               acc2.0<1>:f   r7.0<1;0>:f       r80.0<1;0>:f      r67.0<1>:f       {Compacted}
        sync.nop                             null                             {Compacted,$9.dst}
        sync.nop                             null                             {Compacted,$6.src}
        mul (8|M0)               r41.0<1>:f    r11.0<1;1,0>:f    r61.0<1;1,0>:f   {Compacted,$3.dst}
        mad (8|M0)               r83.0<1>:f    r17.0<1;0>:f      r64.0<1;0>:f      r27.0<1>:f       {Compacted,$13.dst}
        mad (8|M0)               r39.0<1>:f    r72.0<1;0>:f      r52.0<1;0>:f      r26.0<1>:f       {Compacted,$4.src}
        and (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     48:w               {Compacted,I@5}
        shr (8|M0)               r71.0<1>:ud   r29.0<0;1,0>:ud   r116.0<1;1,0>:d 
        and (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    48:w               {Compacted,I@6}
        add (8|M0)               r19.0<1>:d    r15.0<1;1,0>:d    -32:w               {Compacted,I@6}
        bfn.0xF8 (8|M0)          r17.0<1>:ud   r3.0<1;0>:ud      r91.6<0;0>:ud     r40.0<1>:ud      {F@2} // s0&s1|s2
        mul (8|M0)               r27.0<1>:f    r10.0<1;1,0>:f    r57.0<1;1,0>:f   {Compacted,$2.dst}
        shr (8|M0)               r26.0<1>:ud   r25.0<0;1,0>:ud   r118.0<1;1,0>:d  {F@2}
        mad (8|M0)               r28.0<1>:f    acc3.0<1;0>:f     r75.0<1;0>:f      r88.0<1>:f       {$14.dst}
        mad (8|M0)               r10.0<1>:f    acc2.0<1;0>:f     r79.0<1;0>:f      r89.0<1>:f      
        sync.nop                             null                             {Compacted,I@7}
// SLM gather pairs[byte]: the two weights of one nibble byte.
        send.slm (8|M0)          r20      r6      null:0  0x0            0x02201500           {$12} // wr:1+0, rd:2; load.slm.d32x2.a32
        add (8|M0)               r16.0<1>:d    r38.0<1;1,0>:d    -32:w               {Compacted}
        mad (8|M0)               r33.0<1>:f    r8.0<1;0>:f       r50.0<1;0>:f      r84.0<1>:f       {Compacted,$2.dst}
        sync.nop                             null                             {Compacted,$0.dst}
        sync.nop                             null                             {Compacted,$7.src}
        mul (8|M0)               r13.0<1>:f    r86.0<1;1,0>:f    r109.0<1;1,0>:f  {Compacted,$5.dst}
        mad (8|M0)               acc2.0<1>:f   r83.0<1;0>:f      r63.0<1;0>:f      r69.0<1>:f       {Compacted,$1.dst}
        mad (8|M0)               acc3.0<1>:f   r39.0<1;0>:f      r51.0<1;0>:f      r68.0<1>:f       {Compacted}
        bfn.0xF8 (8|M0)          r15.0<1>:ud   r71.0<1;0>:ud     r91.6<0;0>:ud     r12.0<1>:ud      {I@5} // s0&s1|s2
        mad (8|M0)               r3.0<1>:f     r18.0<1;0>:f      r62.0<1;0>:f      r85.0<1>:f       {Compacted,I@4}
        mov (8|M0)               r7.0<1>:f     r19.0<1;1,0>:d                   {Compacted}
        add (8|M0)               r11.0<1>:d    r17.0<1;1,0>:d    -32:w               {Compacted}
        bfn.0xF8 (8|M0)          r31.0<1>:ud   r26.0<1;0>:ud     r91.6<0;0>:ud     r9.0<1>:ud       {I@4} // s0&s1|s2
        sync.nop                             null                             {Compacted,$15.dst}
        mad (8|M0)               r38.0<1>:f    r41.0<1;0>:f      r60.0<1;0>:f      r95.0<1>:f       {Compacted,I@4}
        mul (8|M0)               r8.0<1>:f     r87.0<1;1,0>:f    r49.0<1;1,0>:f   {Compacted,$4.dst}
        shr (8|M0)               r39.0<1>:ud   r25.0<0;1,0>:ud   r120.0<1;1,0>:d  {F@5}
        mad (8|M0)               r12.0<1>:f    r27.0<1;0>:f      r56.0<1;0>:f      r94.0<1>:f       {Compacted,I@4}
(W)     mov (1|M0)               r2.2<1>:f     r24.0<0;1,0>:hf                 
        sync.nop                             null                             {Compacted,$10.src}
        mad (8|M0)               r14.0<1>:f    acc2.0<1;0>:f     r62.0<1;0>:f      r101.0<1>:f      {$4.dst}
        mad (8|M0)               r40.0<1>:f    acc3.0<1;0>:f     r50.0<1;0>:f      r100.0<1>:f     
        mov (8|M0)               r18.0<1>:f    r16.0<1;1,0>:d                   {Compacted}
        add (8|M0)               r33.0<1>:f    r33.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,F@7}
        mul (8|M0)               r7.0<1>:f     r2.1<0;1,0>:f     r7.0<1;1,0>:f    {Compacted,F@7}
        sync.nop                             null                             {Compacted,$6.dst}
        mad (8|M0)               r17.0<1>:f    r28.0<1;0>:f      r74.0<1;0>:f      r96.0<1>:f       {Compacted,I@3}
        mad (8|M0)               acc2.0<1>:f   r10.0<1;0>:f      r78.0<1;0>:f      r97.0<1>:f       {Compacted}
        mov (8|M0)               r26.0<1>:f    r11.0<1;1,0>:d                   {Compacted,I@2}
        mad (8|M0)               acc3.0<1>:f   r38.0<1;0>:f      r59.0<1;0>:f      r105.0<1>:f      {Compacted,$3.dst}
        add (8|M0)               r27.0<1>:d    r31.0<1;1,0>:d    -32:w               {Compacted,F@7}
        mad (8|M0)               r25.0<1>:f    r12.0<1;0>:f      r55.0<1;0>:f      r104.0<1>:f      {Compacted,I@2}
        mad (8|M0)               r24.0<1>:f    r8.0<1;0>:f       r48.0<1;0>:f      r23.0<1>:f       {Compacted,$8.dst}
        bfn.0xF8 (8|M0)          r30.0<1>:ud   r39.0<1;0>:ud     r91.6<0;0>:ud     r92.0<1>:ud      // s0&s1|s2
        mad (8|M0)               r16.0<1>:f    r13.0<1;0>:f      r108.0<1;0>:f     r22.0<1>:f       {Compacted}
        add (8|M0)               r40.0<1>:f    r40.0<1;1,0>:f    r14.0<1;1,0>:f   {Compacted,F@7}
        mul (8|M0)               r18.0<1>:f    r2.2<0;1,0>:f     r18.0<1;1,0>:f   {Compacted,F@7}
        mad (8|M0)               r3.0<1>:f     r91.7<0;0>:f      r7.0<1;0>:f       r33.0<1>:f       {Compacted,F@7}
        add (8|M0)               r17.0<1>:f    r17.0<1;1,0>:f    acc2.0<1;1,0>:f  {F@7}
        mul (8|M0)               r26.0<1>:f    r2.1<0;1,0>:f     r26.0<1;1,0>:f   {Compacted,F@7}
        sync.nop                             null                             {Compacted,$12.src}
        mad (8|M0)               r6.0<1>:f     acc3.0<1;0>:f     r58.0<1;0>:f      r45.0<1>:f       {$7.dst}
        mov (8|M0)               r10.0<1>:f    r27.0<1;1,0>:d                   {Compacted,I@2}
        mad (8|M0)               acc3.0<1>:f   r25.0<1;0>:f      r54.0<1;0>:f      r44.0<1>:f       {Compacted,F@7}
        sync.nop                             null                             {Compacted,$10.dst}
        mad (8|M0)               acc2.0<1>:f   r24.0<1;0>:f      r47.0<1;0>:f      r113.0<1>:f      {Compacted,F@7}
        add (8|M0)               r11.0<1>:d    r30.0<1;1,0>:d    -32:w               {Compacted,I@1}
        shr (8|M0)               r22.0<1>:ud   r35.0<1;1,0>:ud   21:w               {F@7}
        mad (8|M0)               r12.0<1>:f    r16.0<1;0>:f      r107.0<1;0>:f     r112.0<1>:f      {Compacted}
        mad (8|M0)               r8.0<1>:f     r91.7<0;0>:f      r18.0<1;0>:f      r40.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r13.0<1>:f    r3.0<1;0>:f       r26.0<1;0>:f      r17.0<1>:f       {Compacted,F@7}
        mul (8|M0)               r10.0<1>:f    r2.1<0;1,0>:f     r10.0<1;1,0>:f   {Compacted,F@6}
        add (8|M0)               acc3.0<1>:f   acc3.0<1;1,0>:f   r6.0<1;1,0>:f    {Compacted}
        mad (8|M0)               r7.0<1>:f     acc2.0<1;0>:f     r46.0<1;0>:f      r21.0<1>:f       {$12.dst}
        mov (8|M0)               r14.0<1>:f    r11.0<1;1,0>:d                   {Compacted,I@2}
        and (8|M0)               r22.0<1>:d    r22.0<1;1,0>:d    2040:w               {Compacted,I@1}
        mad (8|M0)               acc2.0<1>:f   r12.0<1;0>:f      r106.0<1;0>:f     r20.0<1>:f       {Compacted,F@7}
        shr (8|M0)               r18.0<1>:ud   r35.0<1;1,0>:ud   13:w               {F@7}
        shr (8|M0)               r3.0<1>:ud    r36.0<1;1,0>:ud   21:w               {F@6}
// SLM gather pairs[byte]: the two weights of one nibble byte.
        send.slm (8|M0)          r23      r22     null:0  0x0            0x02201500           {A@3,$13} // wr:1+0, rd:2; load.slm.d32x2.a32
        shr (8|M0)               r6.0<1>:ud    r35.0<1;1,0>:ud   5:w               {F@4}
        mad (8|M0)               acc3.0<1>:f   r13.0<1;0>:f      acc3.0<1;0>:f     r10.0<1>:f       {Compacted}
        shr (8|M0)               r11.0<1>:ud   r36.0<1;1,0>:ud   13:w               {F@3}
        mul (8|M0)               r14.0<1>:f    r2.1<0;1,0>:f     r14.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
        and (8|M0)               r18.0<1>:d    r18.0<1;1,0>:d    2040:w               {Compacted,I@4}
        and (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     2040:w               {Compacted,I@4}
        shr (8|M0)               r7.0<1>:ud    r37.0<1;1,0>:ud   21:w               {F@1}
// SLM gather pairs[byte]: the two weights of one nibble byte.
        send.slm (8|M0)          r26      r18     null:0  0x0            0x02201500           {A@3,$14} // wr:1+0, rd:2; load.slm.d32x2.a32
        shl (8|M0)               r12.0<1>:d    r35.0<1;1,0>:d    3:w               {Compacted}
        and (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     2040:w               {Compacted}
        shr (8|M0)               r13.0<1>:ud   r36.0<1;1,0>:ud   5:w              
        and (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    2040:w               {Compacted}
        mad (8|M0)               r16.0<1>:f    acc3.0<1;0>:f     acc2.0<1;0>:f     r14.0<1>:f      
// SLM gather pairs[byte]: the two weights of one nibble byte.
        send.slm (8|M0)          r9       r3      null:0  0x0            0x02201500           {A@6,$15} // wr:1+0, rd:2; load.slm.d32x2.a32
        and (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     2040:w               {Compacted,I@5}
        shr (8|M0)               r14.0<1>:ud   r37.0<1;1,0>:ud   13:w               {F@1}
// SLM gather pairs[byte]: the two weights of one nibble byte.
        send.slm (8|M0)          r20      r6      null:0  0x0            0x02201500           {A@5,$0} // wr:1+0, rd:2; load.slm.d32x2.a32
// SLM gather pairs[byte]: the two weights of one nibble byte.
        send.slm (8|M0)          r30      r11     null:0  0x0            0x02201500           {A@3,$1} // wr:1+0, rd:2; load.slm.d32x2.a32
// SLM gather pairs[byte]: the two weights of one nibble byte.
        send.slm (8|M0)          r32      r7      null:0  0x0            0x02201500           {A@2,$2} // wr:1+0, rd:2; load.slm.d32x2.a32
        shl (8|M0)               r18.0<1>:d    r36.0<1;1,0>:d    3:w               {Compacted,$14.src}
        and (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    2040:w               {Compacted}
        and (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    2040:w               {Compacted}
        shr (8|M0)               r3.0<1>:ud    r37.0<1;1,0>:ud   5:w               {$15.src}
        and (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    2040:w               {Compacted,I@5}
        shr (8|M0)               r17.0<1>:ud   r2.0<0;1,0>:ud    r119.0<1;1,0>:d 
// SLM gather pairs[byte]: the two weights of one nibble byte.
        send.slm (8|M0)          r52      r12     null:0  0x0            0x02201500           {A@5,$3} // wr:1+0, rd:2; load.slm.d32x2.a32
// SLM gather pairs[byte]: the two weights of one nibble byte.
        send.slm (8|M0)          r40      r13     null:0  0x0            0x02201500           {A@4,$4} // wr:1+0, rd:2; load.slm.d32x2.a32
// SLM gather pairs[byte]: the two weights of one nibble byte.
        send.slm (8|M0)          r38      r14     null:0  0x0            0x02201500           {A@2,$5} // wr:1+0, rd:2; load.slm.d32x2.a32
        shl (8|M0)               r6.0<1>:d     r37.0<1;1,0>:d    3:w               {Compacted,$0.src}
        and (8|M0)               r18.0<1>:d    r18.0<1;1,0>:d    2040:w               {Compacted}
        and (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     2040:w               {Compacted}
        shr (8|M0)               r25.0<1>:ud   r2.0<0;1,0>:ud    r121.0<1;1,0>:d 
        mul (8|M0)               acc3.0<1>:f   r24.0<1;1,0>:f    r81.0<1;1,0>:f   {Compacted,$13.dst}
        mul (8|M0)               acc2.0<1>:f   r23.0<1;1,0>:f    r77.0<1;1,0>:f   {Compacted}
        shl (8|M0)               r17.0<1>:d    r17.0<1;1,0>:d    4:w               {Compacted,I@5}
// SLM gather pairs[byte]: the two weights of one nibble byte.
        send.slm (8|M0)          r44      r18     null:0  0x0            0x02201500           {A@4,$6} // wr:1+0, rd:2; load.slm.d32x2.a32
// SLM gather pairs[byte]: the two weights of one nibble byte.
        send.slm (8|M0)          r64      r3      null:0  0x0            0x02201500           {A@3,$7} // wr:1+0, rd:2; load.slm.d32x2.a32
        and (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     2040:w               {Compacted}
        shr (8|M0)               r11.0<1>:ud   r29.0<0;1,0>:ud   r118.0<1;1,0>:d  {$1.src}
        mul (8|M0)               r42.0<1>:f    r10.0<1;1,0>:f    r61.0<1;1,0>:f   {Compacted,$15.dst}
        mul (8|M0)               r24.0<1>:f    r9.0<1;1,0>:f     r57.0<1;1,0>:f   {Compacted}
        shl (8|M0)               r25.0<1>:d    r25.0<1;1,0>:d    4:w               {Compacted,I@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r80.0<1;0>:f      r27.0<1>:f       {$14.dst}
        mad (8|M0)               r28.0<1>:f    acc2.0<1;0>:f     r76.0<1;0>:f      r26.0<1>:f      
        and (8|M0)               r17.0<1>:d    r17.0<1;1,0>:d    48:w               {Compacted,I@4}
        sync.nop                             null                             {Compacted,I@4}
// SLM gather pairs[byte]: the two weights of one nibble byte.
        send.slm (8|M0)          r36      r6      null:0  0x0            0x02201500           {$8} // wr:1+0, rd:2; load.slm.d32x2.a32
        add (8|M0)               r13.0<1>:d    r15.0<1;1,0>:d    -32:w               {Compacted,$4.src}
        mul (8|M0)               r9.0<1>:f     r33.0<1;1,0>:f    r49.0<1;1,0>:f   {Compacted,$2.dst}
        shr (8|M0)               r22.0<1>:ud   r29.0<0;1,0>:ud   r120.0<1;1,0>:d 
        and (8|M0)               r25.0<1>:d    r25.0<1;1,0>:d    48:w               {Compacted,I@4}
        mul (8|M0)               r27.0<1>:f    r32.0<1;1,0>:f    r109.0<1;1,0>:f  {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r79.0<1;0>:f      r21.0<1>:f       {$0.dst}
        sync.nop                             null                             {Compacted,$1.dst}
        mad (8|M0)               acc2.0<1>:f   r24.0<1;0>:f      r56.0<1;0>:f      r30.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r19.0<1>:f    r42.0<1;0>:f      r60.0<1;0>:f      r31.0<1>:f       {Compacted}
        sync.nop                             null                             {Compacted,$3.src}
        mad (8|M0)               r12.0<1>:f    r28.0<1;0>:f      r75.0<1;0>:f      r20.0<1>:f       {Compacted,F@6}
        sync.nop                             null                             {Compacted,$5.src}
        bfn.0xF8 (8|M0)          r14.0<1>:ud   r11.0<1;0>:ud     r91.6<0;0>:ud     r17.0<1>:ud      {I@4} // s0&s1|s2
        sync.nop                             null                             {Compacted,$6.src}
        mov (8|M0)               r18.0<1>:f    r13.0<1;1,0>:d                   {Compacted,I@4}
        bfn.0xF8 (8|M0)          r15.0<1>:ud   r22.0<1;0>:ud     r91.6<0;0>:ud     r25.0<1>:ud      {I@2} // s0&s1|s2
        sync.nop                             null                             {Compacted,$7.src}
        mad (8|M0)               r3.0<1>:f     acc3.0<1;0>:f     r78.0<1;0>:f      r53.0<1>:f       {$3.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r55.0<1;0>:f      r40.0<1>:f       {$4.dst}
        mad (8|M0)               acc3.0<1>:f   r19.0<1;0>:f      r59.0<1;0>:f      r41.0<1>:f       {Compacted,F@5}
        mad (8|M0)               r20.0<1>:f    r9.0<1;0>:f       r48.0<1;0>:f      r39.0<1>:f       {Compacted,$5.dst}
        mad (8|M0)               r72.0<1>:f    r12.0<1;0>:f      r74.0<1;0>:f      r52.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r17.0<1>:f    r27.0<1;0>:f      r108.0<1;0>:f     r38.0<1>:f       {Compacted,I@2}
        add (8|M0)               r11.0<1>:d    r14.0<1;1,0>:d    -32:w               {Compacted}
        mul (8|M0)               r18.0<1>:f    r2.2<0;1,0>:f     r18.0<1;1,0>:f   {Compacted,F@7}
        add (8|M0)               r13.0<1>:d    r15.0<1;1,0>:d    -32:w               {Compacted,I@2}
        mad (8|M0)               r24.0<1>:f    acc2.0<1;0>:f     r54.0<1;0>:f      r44.0<1>:f       {$6.dst}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r58.0<1;0>:f      r45.0<1>:f      
        sync.nop                             null                             {Compacted,$7.dst}
        mad (8|M0)               acc2.0<1>:f   r20.0<1;0>:f      r47.0<1;0>:f      r65.0<1>:f       {Compacted,F@6}
        add (8|M0)               r72.0<1>:f    r72.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,F@6}
        mad (8|M0)               r12.0<1>:f    r17.0<1;0>:f      r107.0<1;0>:f     r64.0<1>:f       {Compacted,F@6}
        mov (8|M0)               r34.0<1>:f    r11.0<1;1,0>:d                   {Compacted,I@2}
        mov (8|M0)               r19.0<1>:f    r13.0<1;1,0>:d                   {Compacted,I@1}
        add (8|M0)               r24.0<1>:f    r24.0<1;1,0>:f    acc3.0<1;1,0>:f  {F@7}
        mad (8|M0)               r3.0<1>:f     acc2.0<1;0>:f     r46.0<1;0>:f      r37.0<1>:f       {$8.dst}
        mad (8|M0)               r14.0<1>:f    r8.0<1;0>:f       r72.0<1;0>:f      r18.0<1>:f       {Compacted,F@6}
        mad (8|M0)               acc2.0<1>:f   r12.0<1;0>:f      r106.0<1;0>:f     r36.0<1>:f       {Compacted,F@6}
        mul (8|M0)               acc3.0<1>:f   r2.2<0;1,0>:f     r34.0<1;1,0>:f   {Compacted,F@6}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        mul (8|M0)               r19.0<1>:f    r2.2<0;1,0>:f     r19.0<1;1,0>:f   {Compacted,F@6}
        add (8|M0)               r9.0<1>:f     acc2.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,F@5}
        mad (8|M0)               r7.0<1>:f     r14.0<1;0>:f      acc3.0<1;0>:f     r24.0<1>:f       {Compacted,F@5}
(W)     addc (1|M0)              r125.0<1>:ud  r99.4<0;1,0>:ud   0x88:ud              {AccWrEn}
        mad (8|M0)               acc2.0<1>:f   r7.0<1;0>:f       r9.0<1;0>:f       r19.0<1>:f       {Compacted,F@1}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        add (8|M0)               r110.0<1>:f   r110.0<1;1,0>:f   r16.0<1;1,0>:f   {Compacted}
(W)     add (1|M0)               r91.4<1>:ud   r10.0<0;1,0>:ud   r91.4<0;1,0>:ud  {I@3}
        add (8|M0)               r111.0<1>:f   r111.0<1;1,0>:f   acc2.0<1;1,0>:f 
(W)     add (1|M0)               r91.5<1>:ud   r8.0<0;1,0>:ud    r91.5<0;1,0>:ud  {I@2}
(~f1.1) goto (8|M0)                          L6064                  L6064                
L6016:
(W)     mov (1|M0)               r99.4<1>:d    r125.0<0;1,0>:d                 
(W)     mov (1|M0)               r99.5<1>:d    r124.0<0;1,0>:d                 
// Next block.
(W)     jmpi                                 L1952                                
L6064:
        join (8|M0)                          L6600                                
L6080:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                             
(W)     mov (8|M0)               r7.0<1>:ud    0x0:ud                              {F@3}
        mov (8|M0)               r2.0<1>:ud    r110.0<1;1,0>:ud                 {F@2}
        mov (8|M0)               r7.0<1>:ud    r111.0<1;1,0>:ud                 {F@1}
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@2}
(W)     mov (4|M0)               r8.0<1>:ud    r7.4<1;1,0>:ud                   {I@2}
        cmp (8|M0)    (eq)f0.0   null<1>:w     r99.0<1;1,0>:w    0:w              
(W)     add (4|M0)               r6.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@3}
(W)     add (4|M0)               r9.0<1>:f     r7.0<1;1,0>:f     r8.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r5.4<1>:f     r6.0<0;1,0>:f     r6.2<0;1,0>:f    {F@2}
(W)     add (1|M0)               r5.5<1>:f     r6.1<0;1,0>:f     r6.3<0;1,0>:f   
(W)     add (1|M0)               r9.4<1>:f     r9.0<0;1,0>:f     r9.2<0;1,0>:f    {F@3}
(W)     add (1|M0)               r9.5<1>:f     r9.1<0;1,0>:f     r9.3<0;1,0>:f   
(W)     add (1|M0)               r98.5<1>:f    r5.4<0;1,0>:f     r5.5<0;1,0>:f    {F@3}
(W)     add (1|M0)               r98.6<1>:f    r9.4<0;1,0>:f     r9.5<0;1,0>:f    {F@2}
// Lane 0 applies SiLU to the gate sum and multiplies by the up sum.
(~f0.0) goto (8|M0)                          L6600                  L6600                
L6336:
(W)     mul (1|M0)               r2.0<1>:f     r98.5<0;1,0>:f    -1.442695e+00:f               {F@2}
(W)     mul (1|M0)               acc0.0<1>:ud  r91.2<0;1,0>:ud   r5.6<0;1,0>:uw  
        sync.nop                             null                             {Compacted,F@1}
(W)     math.exp (1|M0)          r3.0<1>:f     r2.0<0;1,0>:f                    {$9}
(W)     mach (1|M0)              r10.0<1>:ud   r91.2<0;1,0>:ud   r5.3<0;1,0>:ud   {AccWrEn}
(W)     add (1|M0)               r5.4<1>:f     r3.0<0;1,0>:f     1.0:f               {Compacted,$9.dst}
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,F@1}
(W)     math.inv (1|M0)          r6.0<1>:f     r5.4<0;1,0>:f                    {$10}
(W)     addc (1|M0)              r11.0<1>:ud   r9.0<0;1,0>:ud    r91.1<0;1,0>:ud  {AccWrEn,I@1}
(W)     mul (1|M0)               r7.0<1>:f     r98.5<0;1,0>:f    r6.0<0;1,0>:f    {Compacted,$10.dst}
(W)     mov (1|M0)               r12.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r8.2<1>:d     r11.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     add (1|M0)               r8.1<1>:ud    r12.0<0;1,0>:ud   r10.0<0;1,0>:ud  {Compacted,I@2}
(W)     shr (1|M0)               r2.0<1>:ud    r11.0<0;1,0>:ud   30:w              
(W)     addc (1|M0)              r6.0<1>:ud    r8.2<0;1,0>:ud    r5.0<0;1,0>:ud   {AccWrEn,A@1}
(W)     shl (1|M0)               r2.1<1>:d     r8.1<0;1,0>:d     2:w               {Compacted,I@3}
(W)     mul (1|M0)               r8.0<1>:f     r7.0<0;1,0>:f     r98.6<0;1,0>:f   {Compacted}
(W)     or (1|M0)                r3.0<1>:d     r2.1<0;1,0>:d     r2.0<0;1,0>:d    {Compacted,I@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,F@1}
(W)     mov (1|M0)               r14.0<2>:f    r6.0<0;1,0>:f                    {Compacted}
(W)     add3 (1|M0)              r14.1<2>:ud   r7.0<0;0>:ud      r3.0<0;0>:ud      r5.1<0>:ud       {I@1}
// Store act[slot * n + row].
(W)     send.ugm (1|M0)          null     r14     r8:1    0x0            0x02008584           {A@1,$11} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L6600:
        join (8|M0)                          L6616                                
L6616:
(W)     mov (8|M0)               r127.0<1>:f   r90.0<1;1,0>:f                   {Compacted}
// End of thread.
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L6640:
(W)     mov (16|M0)              null<1>:ud    0xEC4C8BA6:ud                             
(W)     mov (16|M0)              null<1>:ud    0xDE7B0C9:ud                             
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
