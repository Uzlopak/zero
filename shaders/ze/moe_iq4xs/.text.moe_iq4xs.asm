// moe_iq4xs(x, gate, up, routes, act, k, n): act[slot][r] = silu(gate_e[r] . x) * (up_e[r] . x), e = routes[slot].
// Grid (n / 16, used); native SIMD8, one row per subgroup, stateless 64-bit addressing. Baseline ../moe_iq4xs.cl.
// SLM pairs[256] (1 KB) holds each byte's two codebook values as FP16: one 4-byte gather decodes two weights.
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
// Prologue block reads: local ids, then the arguments and work-group sizes.
(W)     send.dc0 (8|M0)          r3       r127    null:0  0x0            0x021842FD           {A@1,$1} // wr:1h+0, rd:1; oword aligned block read x2
        nop                    
        nop                    
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                              {$1.src}
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
// Prologue block reads: local ids, then the arguments and work-group sizes.
(W)     send.dc0 (8|M0)          r5       r127    null:0  0x0            0x021842FD           {A@1,$2} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r95.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
        cmp (8|M0)    (lt)f1.0   null<1>:uw    r1.0<1;1,0>:uw    0x100:uw              {A@1}
(W)     mov (1|M0)               r96.0<1>:d    r95.1<0;1,0>:d                   {I@3}
// Fill pairs[e] for e = local id and local id + 128 (codebook of the low and the high nibble, as FP16).
(~f1.0) goto (8|M0)                          L1048                  L1048                
L352:
        and (8|M0)               r2.0<1>:w     r1.0<1;1,0>:w     15:w              
(W)     mov (1|M0)               r7.0<1>:f     5.310016e-16:f                              
        cmp (8|M0)    (lt)f1.0   null<1>:uw    r2.0<1;1,0>:uw    0xC:uw              {I@1}
        cmp (8|M0)    (lt)f0.1   null<1>:uw    r2.0<1;1,0>:uw    0x8:uw             
        cmp (8|M0)    (lt)f0.0   null<1>:uw    r2.0<1;1,0>:uw    0x4:uw             
        shr (8|M0)               r6.0<1>:uw    r1.0<1;1,0>:uw    1:w              
(W)     mov (1|M0)               r9.0<1>:hf    0x18:hf                             
        cmp (8|M0)    (lt)f1.1   null<1>:uw    r1.0<1;1,0>:uw    0xC0:uw             
(f1.0)  sel (8|M0)               r8.0<1>:d     r7.0<0;1,0>:d     1901675829:d               {F@2}
(f0.1)  mov (8|M0)               r8.0<1>:f     0xF6EADDCF:f                               {I@1}
(f0.0)  mov (8|M0)               r8.0<1>:f     0xBFAD9881:f                              
        cmp (8|M0)    (lt)f0.1   null<1>:uw    r1.0<1;1,0>:uw    0x80:uw              {F@2}
        cmp (8|M0)    (lt)f0.0   null<1>:uw    r1.0<1;1,0>:uw    0x40:uw              {F@1}
        shl (8|M0)               r3.0<1>:w     r1.0<1;1,0>:w     3:w               {$1.dst}
        bfn.0x78 (8|M0)          r13.0<1>:uw   r6.0<1;0>:uw      r9.0<0;0>:w       24:w               // (~s0|~s1)^~s2
(f1.1)  sel (8|M0)               r12.0<1>:d    r7.0<0;1,0>:d     1901675829:d              
        bfn.0x78 (8|M0)          r10.0<1>:uw   r3.0<1;0>:uw      r9.0<0;0>:w       24:w               {I@3} // (~s0|~s1)^~s2
(f0.1)  mov (8|M0)               r12.0<1>:f    0xF6EADDCF:f                               {I@2}
        mov (8|M0)               r97.0<1>:d    r13.0<1;1,0>:uw                 
(f0.0)  mov (8|M0)               r12.0<1>:f    0xBFAD9881:f                              
        shl (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     r10.0<1;1,0>:uw  {I@2}
        shl (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    r97.0<1;1,0>:d   {Compacted,A@1}
        asr (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     24:w               {Compacted,I@2}
        asr (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    24:w               {Compacted,I@2}
        mov (8|M0)               r11.0<1>:f    r8.0<1;1,0>:d                    {Compacted,I@2}
        mov (8|M0)               r14.0<1>:f    r12.0<1;1,0>:d                   {Compacted,I@1}
        shl (8|M0)               r99.0<1>:w    r1.0<1;1,0>:w     2:w              
        mov (8|M0)               r98.0<1>:hf   r11.0<1;1,0>:f                   {F@2}
        mov (8|M0)               r15.0<2>:hf   r14.0<1;1,0>:f                   {F@2}
        mov (8|M0)               r18.0<1>:ud   r99.0<1;1,0>:uw                  {I@1}
        mov (8|M0)               r16.1<2>:uw   r15.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r16.0<2>:uw   r98.0<1;1,0>:uw                 
        mov (8|M0)               r17.8<1>:hf   r98.8<1;1,0>:hf                 
// Store pairs[e].
        send.slm (8|M0)          null     r18     r16:1   0x0            0x02000504           {A@1,$3} // wr:1+1, rd:0; store.slm.d32.a32
(~f0.1) goto (8|M0)                          L1048                  L1048                
L872:
(W)     mov (1|M0)               r2.0<1>:f     5.310016e-16:f                              
        or (8|M0)                r7.0<1>:w     r99.0<1;1,0>:w    512:w              
(f0.0)  sel (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     1901675829:d               {F@1}
        mov (8|M0)               r9.0<2>:uw    r98.0<1;1,0>:uw                 
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   r97.0<1;1,0>:d  
        mov (8|M0)               r8.0<1>:ud    r7.0<1;1,0>:uw                   {I@4}
        shr (8|M0)               r3.0<1>:ud    r3.0<1;1,0>:ud    24:w               {I@2}
        mov (8|M0)               r6.0<2>:hf    r3.0<1;1,0>:ud                   {I@1}
        mov (8|M0)               r98.8<1>:uw   r6.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r9.1<2>:uw    r98.8<1;1,0>:uw                  {I@1}
// Store pairs[e + 128].
        send.slm (8|M0)          null     r8      r9:1    0x0            0x02000504           {A@1,$4} // wr:1+1, rd:0; store.slm.d32.a32
L1048:
        join (8|M0)                          L1064                                
L1064:
// SLM fence, then the barrier: the table is complete.
(W)     send.slm (1|M0)          r2       r95     null:0  0x0            0x0210001F           {$5} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$1.dst}
(W)     mov (2|M0)               r3.10<1>:ub   r95.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$5.dst}
// Signal the work-group barrier.
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$6} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     shl (1|M0)               r5.4<1>:d     r96.0<0;1,0>:d    4:w               {Compacted,$2.dst}
(W)     add (1|M0)               r96.1<1>:d    r95.8<0;1,0>:ub   r5.4<0;1,0>:d    {I@1}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r96.1<0;1,0>:ud   r5.3<0;1,0>:ud   {I@1}
// A row past n stops.
(~f1.0) goto (8|M0)                          L8624                  L8624                
L1208:
(W)     mov (1|M0)               r96.2<1>:d    r95.6<0;1,0>:d                  
(W)     shr (1|M0)               r96.3<1>:ud   r5.2<0;1,0>:ud    8:w              
(W)     shl (1|M0)               r2.0<1>:d     r96.2<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r3.0<1>:ud    r96.2<0;1,0>:ud   30:w               {$6.src}
(W)     addc (1|M0)              r6.0<1>:ud    r2.0<0;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r96.3<0;1,0>:d    0:w              
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$4.src}
(W)     mov (1|M0)               r8.0<2>:f     r6.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r8.1<2>:ud    r7.0<0;0>:ud      r3.0<0;0>:ud      r4.7<0>:ud       {I@1}
(W)     mov (8|M0)               r100.0<1>:w   0x76543210:v                              
// Load routes[slot], the expert.
(W)     send.ugm (1|M0)          r9       r8      null:0  0x0            0x02108580           {A@1,$7} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mul (1|M0)               acc0.0<1>:ud  r9.0<0;1,0>:ud    r5.6<0;1,0>:uw   {$7.dst}
(W)     mach (1|M0)              r11.0<1>:ud   r9.0<0;1,0>:ud    r5.3<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r12.0<1>:ud   r10.0<0;1,0>:ud   r96.1<0;1,0>:ud  {AccWrEn,I@1}
(W)     mov (1|M0)               r13.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r12.0<0;1,0>:ud   r96.6<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r16.0<1>:ud   r12.0<0;1,0>:ud   r96.3<0;1,0>:ud  {AccWrEn,$3.src}
(W)     add (1|M0)               r14.0<1>:ud   r13.0<0;1,0>:ud   r11.0<0;1,0>:ud  {Compacted,I@3}
(W)     mov (1|M0)               r15.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r96.3<0;1,0>:ud   r14.0<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r17.0<1>:d    r96.3<0;1,0>:ud   r14.0<0;1,0>:d  
(W)     mul (1|M0)               acc0.0<1>:ud  r15.0<0;1,0>:ud   0x88:uw              {I@3}
(W)     mach (1|M0)              r20.0<1>:ud   r15.0<0;1,0>:ud   0x88:ud              {AccWrEn}
(W)     add (1|M0)               r18.0<1>:d    r16.0<0;1,0>:d    r17.0<0;1,0>:d   {Compacted,I@3}
(W)     mov (1|M0)               r19.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               r21.0<1>:d    r18.0<0;1,0>:d    0x88:uw              {I@2}
(W)     addc (1|M0)              r23.0<1>:ud   r19.0<0;1,0>:ud   r4.2<0;1,0>:ud   {AccWrEn,I@2}
(W)     add (1|M0)               r22.0<1>:d    r20.0<0;1,0>:d    r21.0<0;1,0>:d   {Compacted,I@2}
(W)     mov (1|M0)               r24.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r115.0<1>:ud  r19.0<0;1,0>:ud   r4.4<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r115.1<1>:ud  r23.0<0;1,0>:ud                  {I@4}
(W)     mov (1|M0)               r25.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r96.4<1>:ud   r24.0<0;0>:ud     r22.0<0;0>:ud     r4.3<0>:ud       {I@4}
(W)     add3 (1|M0)              r96.5<1>:ud   r25.0<0;0>:ud     r22.0<0;0>:ud     r4.5<0>:ud       {I@2}
(~f0.1) goto (8|M0)                          L1736                  L1736                
L1696:
        mov (8|M0)               r101.0<1>:ud  0x0:ud                             
        mov (8|M0)               r102.0<1>:f   0.0:f                               {Compacted}
        goto (8|M0)                          L1736                  L8104                
L1736:
        join (8|M0)                          L8104                                
L1752:
        shl (8|M0)               r6.0<1>:d     r100.0<1;1,0>:uw  4:w              
        shl (8|M0)               r2.0<1>:d     r100.0<1;1,0>:uw  5:w              
        shr (8|M0)               r9.0<1>:ud    r100.0<1;1,0>:uw  2:w              
        and (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     48:w               {Compacted,I@3}
        and (8|M0)               r3.0<1>:d     r2.0<1;1,0>:d     896:w               {Compacted,I@3}
        add (8|M0)               r10.0<1>:d    r9.0<1;1,0>:d     2:w               {Compacted,I@3}
        add (8|M0)               acc2.0<1>:d   r9.0<1;1,0>:d     4:w               {Compacted}
        add (8|M0)               r14.0<1>:d    r9.0<1;1,0>:d     6:w               {Compacted}
        addc (8|M0)              r7.0<1>:ud    r4.0<0;1,0>:ud    r6.0<1;1,0>:ud   {AccWrEn,Compacted,I@5}
        shl (8|M0)               r11.0<1>:d    r10.0<1;1,0>:d    2:w               {Compacted,I@4}
        shl (8|M0)               r13.0<1>:d    acc2.0<1;1,0>:d   2:w              
        shl (8|M0)               r15.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted,I@4}
        add (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud  r4.1<0;1,0>:ud  
        addc (8|M0)              r111.0<1>:ud  r7.0<1;1,0>:ud    r3.0<1;1,0>:ud   {AccWrEn,Compacted,I@5}
        and (8|M0)               r103.0<1>:d   r100.0<1;1,0>:uw  28:w              
(W)     mov (1|M0)               r96.6<1>:d    15:w                              
(W)     mov (1|M0)               r96.7<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r99.4<1>:d    0:w                              
        mov (8|M0)               r102.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r101.0<1>:f   0.0:f                               {Compacted}
(W)     mov (2|M0)               r100.4<1>:d   r115.0<1;1,0>:d                 
        shl (8|M0)               r104.0<1>:d   r9.0<1;1,0>:d     1:w               {Compacted}
        shl (8|M0)               r106.0<1>:d   r10.0<1;1,0>:d    1:w               {Compacted}
        shl (8|M0)               r108.0<1>:d   acc2.0<1;1,0>:d   1:w              
        shl (8|M0)               r110.0<1>:d   r14.0<1;1,0>:d    1:w               {Compacted}
        and (8|M0)               r105.0<1>:d   r11.0<1;1,0>:d    28:w               {Compacted}
        and (8|M0)               r107.0<1>:d   r13.0<1;1,0>:d    28:w               {Compacted}
        and (8|M0)               r109.0<1>:d   r15.0<1;1,0>:d    28:w               {Compacted}
        add (8|M0)               r114.0<1>:ud  acc0.0<1;1,0>:ud  r8.0<1;1,0>:ud  
// Loop over the k / 256 blocks: x once, then the gate and the up block.
L2072:
(W)     shl (1|M0)               r2.0<1>:d     r99.4<0;1,0>:d    8:w               {Compacted,I@7}
(W)     mov (1|M0)               r42.0<2>:d    r100.5<0;1,0>:d                  {I@7}
(W)     shl (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.4<1>:ud    r2.0<0;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r3.0<0;1,0>:ud    r111.0<1;1,0>:ud {AccWrEn,Compacted,I@2}
(W)     mov (1|M0)               r42.1<2>:d    r96.4<0;1,0>:d                  
        add3 (8|M0)              r7.0<1>:ud    acc0.0<1;0>:ud    r5.4<0;0>:ud      r114.0<1>:ud     {I@3}
        addc (8|M0)              r8.0<1>:ud    r6.0<1;1,0>:ud    0x40:ud              {AccWrEn,Compacted,I@3}
// Load a block's first word: d (half) and the 16 high scale bits (gate, then up).
(W)     send.ugm (1|M0)          r46      r42     null:0  0x0            0x04100580           {A@3,$8} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r10.0<1>:ud   r6.0<1;1,0>:ud    0x100:ud              {AccWrEn,Compacted}
(W)     mov (1|M0)               r44.0<2>:d    r100.4<0;1,0>:d                 
        mov (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r12.0<1>:ud   r6.0<1;1,0>:ud    0x140:ud              {AccWrEn,Compacted}
(W)     mov (1|M0)               r44.1<2>:d    r96.5<0;1,0>:d                  
        mov (8|M0)               r13.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r14.0<1>:ud   r6.0<1;1,0>:ud    0x200:ud              {AccWrEn,Compacted}
// Load a block's first word: d (half) and the 16 high scale bits (gate, then up).
(W)     send.ugm (1|M0)          r48      r44     null:0  0x0            0x04100580           {A@3,$9} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r15.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r16.0<1>:ud   r6.0<1;1,0>:ud    0x240:ud              {AccWrEn,Compacted}
        mov (8|M0)               r49.0<2>:d    r6.0<1;1,0>:d                   
        mov (8|M0)               r17.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r18.0<1>:ud   r6.0<1;1,0>:ud    0x300:ud              {AccWrEn,Compacted}
        add (8|M0)               r51.1<2>:ud   r9.0<1;1,0>:ud    r7.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r19.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r20.0<1>:ud   r6.0<1;1,0>:ud    0x340:ud              {AccWrEn,Compacted}
        mov (8|M0)               r49.1<2>:d    r7.0<1;1,0>:d                   
        mov (8|M0)               r21.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r22.0<1>:ud   r100.5<0;1,0>:ud  0x4:ud              {AccWrEn}
        mov (8|M0)               r51.0<2>:d    r8.0<1;1,0>:d                   
(W)     mov (1|M0)               r23.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r24.0<1>:ud   r100.4<0;1,0>:ud  0x4:ud              {AccWrEn}
(W)     mov (1|M0)               r54.0<2>:f    r22.0<0;1,0>:f                   {Compacted,I@4}
(W)     mov (1|M0)               r25.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r26.0<1>:ud   r100.5<0;1,0>:ud  0x8:ud              {AccWrEn}
(W)     add (1|M0)               r54.1<2>:ud   r23.0<0;1,0>:ud   r96.4<0;1,0>:ud  {I@4}
(W)     mov (1|M0)               r27.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r28.0<1>:ud   r100.4<0;1,0>:ud  0x8:ud              {AccWrEn}
(W)     mov (1|M0)               r30.0<2>:f    r26.0<0;1,0>:f                   {Compacted,I@4}
(W)     add (1|M0)               r30.1<2>:ud   r27.0<0;1,0>:ud   r96.4<0;1,0>:ud  {I@2}
(W)     mov (1|M0)               r29.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r31.0<2>:f    r28.0<0;1,0>:f                   {Compacted,I@3}
(W)     mov (2|M0)               r32.0<1>:f    r30.0<1;1,0>:f                   {Compacted,A@2}
(W)     add (1|M0)               r31.1<2>:ud   r29.0<0;1,0>:ud   r96.5<0;1,0>:ud  {I@1}
        sync.nop                             null                             {Compacted,F@1}
// Load a block's 32 nibble words at once (transposed: one message for the subgroup; gate, then up).
(W)     send.ugm (1|M0)          r34      r32     null:0  0x0            0x0240E580           {$10} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     mov (2|M0)               r33.0<1>:f    r31.0<1;1,0>:f                   {Compacted,I@1}
// Load 4 values of x (one of the lane's 8 float4).
        send.ugm (8|M0)          r58      r49     null:0  0x0            0x04403580           {$11} // wr:2+0, rd:4; load.ugm.d32x4.a64
// Load a block's 32 nibble words at once (transposed: one message for the subgroup; gate, then up).
(W)     send.ugm (1|M0)          r38      r33     null:0  0x0            0x0240E580           {A@1,$12} // wr:1+0, rd:4; load.ugm.d32x32t.a64
// Load 4 values of x (one of the lane's 8 float4).
        send.ugm (8|M0)          r62      r51     null:0  0x0            0x04403580           {$13} // wr:2+0, rd:4; load.ugm.d32x4.a64
// Load a block's 4 bytes of low scale nibbles.
(W)     send.ugm (1|M0)          r66      r54     null:0  0x0            0x02108580           {$14} // wr:1+0, rd:1; load.ugm.d32x1t.a64
        add (8|M0)               r68.1<2>:ud   r11.0<1;1,0>:ud   r7.0<1;1,0>:ud   {Compacted}
        add (8|M0)               r70.1<2>:ud   r13.0<1;1,0>:ud   r7.0<1;1,0>:ud   {Compacted}
(W)     mov (1|M0)               r56.0<2>:f    r24.0<0;1,0>:f                   {Compacted}
(W)     add (1|M0)               r56.1<2>:ud   r25.0<0;1,0>:ud   r96.5<0;1,0>:ud 
        mov (8|M0)               r68.0<2>:d    r10.0<1;1,0>:d                  
        mov (8|M0)               r70.0<2>:d    r12.0<1;1,0>:d                  
// Load a block's 4 bytes of low scale nibbles.
(W)     send.ugm (1|M0)          r67      r56     null:0  0x0            0x02108580           {A@1,$15} // wr:1+0, rd:1; load.ugm.d32x1t.a64
// Load 4 values of x (one of the lane's 8 float4).
        send.ugm (8|M0)          r74      r68     null:0  0x0            0x04403580           {A@2,$0} // wr:2+0, rd:4; load.ugm.d32x4.a64
// Load 4 values of x (one of the lane's 8 float4).
        send.ugm (8|M0)          r78      r70     null:0  0x0            0x04403580           {A@1,$1} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r84.1<2>:ud   r17.0<1;1,0>:ud   r7.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r84.0<2>:d    r16.0<1;1,0>:d                  
        add (8|M0)               r82.1<2>:ud   r15.0<1;1,0>:ud   r7.0<1;1,0>:ud   {Compacted}
// Load 4 values of x (one of the lane's 8 float4).
        send.ugm (8|M0)          r90      r84     null:0  0x0            0x04403580           {A@2,$2} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r82.0<2>:d    r14.0<1;1,0>:d                  
        add (8|M0)               r2.1<2>:ud    r19.0<1;1,0>:ud   r7.0<1;1,0>:ud   {Compacted}
// Load 4 values of x (one of the lane's 8 float4).
        send.ugm (8|M0)          r86      r82     null:0  0x0            0x04403580           {A@2,$3} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r2.0<2>:d     r18.0<1;1,0>:d                  
        add (8|M0)               r8.1<2>:ud    r21.0<1;1,0>:ud   r7.0<1;1,0>:ud   {Compacted}
// Load 4 values of x (one of the lane's 8 float4).
        send.ugm (8|M0)          r10      r2      null:0  0x0            0x04403580           {A@2,$4} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r8.0<2>:d     r20.0<1;1,0>:d                  
        sync.nop                             null                             {Compacted,$13.src}
(W)     mov (1|M0)               r51.0<1>:d    r46.1<0;1,0>:uw                  {$8.dst}
// Load 4 values of x (one of the lane's 8 float4).
        send.ugm (8|M0)          r14      r8      null:0  0x0            0x04403580           {A@2,$5} // wr:2+0, rd:4; load.ugm.d32x4.a64
(W)     mov (1|M0)               r52.0<1>:d    r48.1<0;1,0>:uw                  {$9.dst}
        shr (8|M0)               r72.0<1>:ud   r51.0<0;1,0>:ud   r104.0<1;1,0>:d  {I@2}
        sync.nop                             null                             {Compacted,$2.src}
        shr (8|M0)               r84.0<1>:ud   r52.0<0;1,0>:ud   r104.0<1;1,0>:d  {I@2}
        shl (8|M0)               r72.0<1>:d    r72.0<1;1,0>:d    4:w               {Compacted,I@2}
        shl (8|M0)               r84.0<1>:d    r84.0<1;1,0>:d    4:w               {Compacted,I@2}
        and (8|M0)               r72.0<1>:d    r72.0<1;1,0>:d    48:w               {Compacted,I@2}
        and (8|M0)               r84.0<1>:d    r84.0<1;1,0>:d    48:w               {Compacted,I@2}
(W)     mov (1|M0)               r67.1<1>:f    r48.0<0;1,0>:hf                  {$15.dst}
(W)     add (1|M0)               r99.4<1>:d    r99.4<0;1,0>:d    1:w              
(W)     addc (1|M0)              r112.0<1>:ud  r100.5<0;1,0>:ud  0x88:ud              {AccWrEn}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r99.4<0;1,0>:ud   r96.3<0;1,0>:ud  {I@2}
        shr (8|M0)               r18.0<1>:ud   r34.0<1;1,0>:ud   22:w               {$10.dst}
        shr (8|M0)               r20.0<1>:ud   r34.0<1;1,0>:ud   14:w              
        shr (8|M0)               r21.0<1>:ud   r35.0<1;1,0>:ud   22:w              
        and (8|M0)               r18.0<1>:d    r18.0<1;1,0>:d    1020:w               {Compacted,I@3}
        shr (8|M0)               r19.0<1>:ud   r38.0<1;1,0>:ud   22:w               {$12.dst}
// SLM gather pairs[byte]: the two FP16 weights of one nibble byte.
        send.slm (8|M0)          r24      r18     null:0  0x0            0x02100500           {A@2,$6} // wr:1+0, rd:1; load.slm.d32.a32
        shr (8|M0)               r26.0<1>:ud   r34.0<1;1,0>:ud   6:w              
        shr (8|M0)               r27.0<1>:ud   r35.0<1;1,0>:ud   14:w              
        shr (8|M0)               r28.0<1>:ud   r36.0<1;1,0>:ud   22:w              
        shr (8|M0)               r22.0<1>:ud   r38.0<1;1,0>:ud   14:w              
        shr (8|M0)               r23.0<1>:ud   r39.0<1;1,0>:ud   22:w              
        and (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    1020:w               {Compacted}
        and (8|M0)               r21.0<1>:d    r21.0<1;1,0>:d    1020:w               {Compacted}
        and (8|M0)               r19.0<1>:d    r19.0<1;1,0>:d    1020:w               {Compacted,I@7}
// SLM gather pairs[byte]: the two FP16 weights of one nibble byte.
        send.slm (8|M0)          r31      r20     null:0  0x0            0x02100500           {A@3,$7} // wr:1+0, rd:1; load.slm.d32.a32
// SLM gather pairs[byte]: the two FP16 weights of one nibble byte.
        send.slm (8|M0)          r32      r21     null:0  0x0            0x02100500           {A@2,$8} // wr:1+0, rd:1; load.slm.d32.a32
// SLM gather pairs[byte]: the two FP16 weights of one nibble byte.
        send.slm (8|M0)          r25      r19     null:0  0x0            0x02100500           {A@1,$9} // wr:1+0, rd:1; load.slm.d32.a32
        shl (8|M0)               r43.0<1>:d    r34.0<1;1,0>:d    2:w               {Compacted}
        shr (8|M0)               r44.0<1>:ud   r35.0<1;1,0>:ud   6:w              
        shr (8|M0)               r45.0<1>:ud   r36.0<1;1,0>:ud   14:w              
        shr (8|M0)               r29.0<1>:ud   r38.0<1;1,0>:ud   6:w              
        shr (8|M0)               r30.0<1>:ud   r39.0<1;1,0>:ud   14:w              
        and (8|M0)               r26.0<1>:d    r26.0<1;1,0>:d    1020:w               {Compacted}
        and (8|M0)               r27.0<1>:d    r27.0<1;1,0>:d    1020:w               {Compacted}
        and (8|M0)               r28.0<1>:d    r28.0<1;1,0>:d    1020:w               {Compacted}
        and (8|M0)               r22.0<1>:d    r22.0<1;1,0>:d    1020:w               {Compacted}
        and (8|M0)               r23.0<1>:d    r23.0<1;1,0>:d    1020:w               {Compacted}
// SLM gather pairs[byte]: the two FP16 weights of one nibble byte.
        send.slm (8|M0)          r53      r26     null:0  0x0            0x02100500           {A@5,$10} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$14.src}
// SLM gather pairs[byte]: the two FP16 weights of one nibble byte.
        send.slm (8|M0)          r54      r27     null:0  0x0            0x02100500           {A@4,$12} // wr:1+0, rd:1; load.slm.d32.a32
// SLM gather pairs[byte]: the two FP16 weights of one nibble byte.
        send.slm (8|M0)          r55      r28     null:0  0x0            0x02100500           {A@3,$15} // wr:1+0, rd:1; load.slm.d32.a32
// SLM gather pairs[byte]: the two FP16 weights of one nibble byte.
        send.slm (8|M0)          r33      r22     null:0  0x0            0x02100500           {A@2,$11} // wr:1+0, rd:1; load.slm.d32.a32
// SLM gather pairs[byte]: the two FP16 weights of one nibble byte.
        send.slm (8|M0)          r42      r23     null:0  0x0            0x02100500           {A@1,$13} // wr:1+0, rd:1; load.slm.d32.a32
        shr (8|M0)               r47.0<1>:ud   r37.0<1;1,0>:ud   22:w              
        shr (8|M0)               r69.0<1>:ud   r36.0<1;1,0>:ud   6:w               {$0.src}
        shl (8|M0)               r49.0<1>:d    r38.0<1;1,0>:d    2:w               {Compacted,$11.src}
        shr (8|M0)               r50.0<1>:ud   r39.0<1;1,0>:ud   6:w              
        and (8|M0)               r43.0<1>:d    r43.0<1;1,0>:d    1020:w               {Compacted}
        and (8|M0)               r44.0<1>:d    r44.0<1;1,0>:d    1020:w               {Compacted}
        and (8|M0)               r45.0<1>:d    r45.0<1;1,0>:d    1020:w               {Compacted}
        and (8|M0)               r29.0<1>:d    r29.0<1;1,0>:d    1020:w               {Compacted}
        and (8|M0)               r30.0<1>:d    r30.0<1;1,0>:d    1020:w               {Compacted}
        sync.nop                             null                             {Compacted,$4.src}
// SLM gather pairs[byte]: the two FP16 weights of one nibble byte.
        send.slm (8|M0)          r2       r43     null:0  0x0            0x02100500           {A@5,$14} // wr:1+0, rd:1; load.slm.d32.a32
// SLM gather pairs[byte]: the two FP16 weights of one nibble byte.
        send.slm (8|M0)          r3       r44     null:0  0x0            0x02100500           {A@4,$0} // wr:1+0, rd:1; load.slm.d32.a32
// SLM gather pairs[byte]: the two FP16 weights of one nibble byte.
        send.slm (8|M0)          r6       r45     null:0  0x0            0x02100500           {A@3,$1} // wr:1+0, rd:1; load.slm.d32.a32
// SLM gather pairs[byte]: the two FP16 weights of one nibble byte.
        send.slm (8|M0)          r56      r29     null:0  0x0            0x02100500           {A@2,$2} // wr:1+0, rd:1; load.slm.d32.a32
// SLM gather pairs[byte]: the two FP16 weights of one nibble byte.
        send.slm (8|M0)          r57      r30     null:0  0x0            0x02100500           {A@1,$3} // wr:1+0, rd:1; load.slm.d32.a32
        shl (8|M0)               r68.0<1>:d    r35.0<1;1,0>:d    2:w               {Compacted}
        shr (8|M0)               r70.0<1>:ud   r37.0<1;1,0>:ud   14:w               {$1.src}
        shl (8|M0)               r71.0<1>:d    r39.0<1;1,0>:d    2:w               {Compacted}
        shl (8|M0)               r18.0<1>:d    r36.0<1;1,0>:d    2:w               {Compacted,$6.src}
        and (8|M0)               r47.0<1>:d    r47.0<1;1,0>:d    1020:w               {Compacted}
        and (8|M0)               r69.0<1>:d    r69.0<1;1,0>:d    1020:w               {Compacted}
        and (8|M0)               r49.0<1>:d    r49.0<1;1,0>:d    1020:w               {Compacted}
        and (8|M0)               r50.0<1>:d    r50.0<1;1,0>:d    1020:w               {Compacted}
        mov (8|M0)               r73.0<1>:uw   r24.0<2;1,0>:uw                  {$6.dst}
        mov (8|M0)               r82.0<1>:uw   r24.1<2;1,0>:uw                  {$3.src}
// SLM gather pairs[byte]: the two FP16 weights of one nibble byte.
        send.slm (8|M0)          r7       r47     null:0  0x0            0x02100500           {A@6,$6} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$5.src}
// SLM gather pairs[byte]: the two FP16 weights of one nibble byte.
        send.slm (8|M0)          r8       r49     null:0  0x0            0x02100500           {A@4,$4} // wr:1+0, rd:1; load.slm.d32.a32
// SLM gather pairs[byte]: the two FP16 weights of one nibble byte.
        send.slm (8|M0)          r9       r50     null:0  0x0            0x02100500           {A@3,$5} // wr:1+0, rd:1; load.slm.d32.a32
// SLM gather pairs[byte]: the two FP16 weights of one nibble byte.
        send.slm (8|M0)          r50      r69     null:0  0x0            0x02100500           {$7} // wr:1+0, rd:1; load.slm.d32.a32
        shr (8|M0)               r19.0<1>:ud   r37.0<1;1,0>:ud   6:w               {$9.src}
        and (8|M0)               r68.0<1>:d    r68.0<1;1,0>:d    1020:w               {Compacted}
        and (8|M0)               r70.0<1>:d    r70.0<1;1,0>:d    1020:w               {Compacted}
        and (8|M0)               r71.0<1>:d    r71.0<1;1,0>:d    1020:w               {Compacted}
        and (8|M0)               r18.0<1>:d    r18.0<1;1,0>:d    1020:w               {Compacted}
        sync.nop                             null                             {Compacted,$8.src}
        mov (8|M0)               r21.0<1>:uw   r31.0<2;1,0>:uw                  {$7.dst}
        mov (8|M0)               r85.0<1>:uw   r25.0<2;1,0>:uw                  {$9.dst}
        mov (8|M0)               r94.0<1>:uw   r25.1<2;1,0>:uw                 
        sync.nop                             null                             {Compacted,$10.src}
        mov (8|M0)               r26.0<1>:uw   r32.1<2;1,0>:uw                  {$8.dst}
        mov (8|M0)               r23.0<1>:uw   r31.1<2;1,0>:uw                  {$13.src}
        mov (8|M0)               acc2.0<1>:f   r73.0<1;1,0>:hf                 
        mov (8|M0)               acc3.0<1>:f   r82.0<1;1,0>:hf                  {I@7}
        mov (8|M0)               r25.0<1>:uw   r32.0<2;1,0>:uw                 
// SLM gather pairs[byte]: the two FP16 weights of one nibble byte.
        send.slm (8|M0)          r49      r68     null:0  0x0            0x02100500           {A@7,$9} // wr:1+0, rd:1; load.slm.d32.a32
// SLM gather pairs[byte]: the two FP16 weights of one nibble byte.
        send.slm (8|M0)          r69      r71     null:0  0x0            0x02100500           {A@7,$8} // wr:1+0, rd:1; load.slm.d32.a32
// SLM gather pairs[byte]: the two FP16 weights of one nibble byte.
        send.slm (8|M0)          r73      r18     null:0  0x0            0x02100500           {A@2,$10} // wr:1+0, rd:1; load.slm.d32.a32
// SLM gather pairs[byte]: the two FP16 weights of one nibble byte.
        send.slm (8|M0)          r68      r70     null:0  0x0            0x02100500           {$12} // wr:1+0, rd:1; load.slm.d32.a32
        and (8|M0)               r19.0<1>:d    r19.0<1;1,0>:d    1020:w               {Compacted}
        mov (8|M0)               r83.0<1>:uw   r53.0<2;1,0>:uw                  {$10.dst}
        mov (8|M0)               r27.0<1>:uw   r54.1<2;1,0>:uw                  {$12.dst}
        shr (8|M0)               r44.0<1>:ud   r52.0<0;1,0>:ud   r106.0<1;1,0>:d  {$0.src}
        sync.nop                             null                             {Compacted,$1.src}
        mov (8|M0)               r45.0<1>:uw   r42.0<2;1,0>:uw                  {$13.dst}
        sync.nop                             null                             {Compacted,$2.src}
        mov (8|M0)               r29.0<1>:uw   r33.0<2;1,0>:uw                  {$11.dst}
        shr (8|M0)               r36.0<1>:ud   r51.0<0;1,0>:ud   r108.0<1;1,0>:d 
        shr (8|M0)               r24.0<1>:ud   r51.0<0;1,0>:ud   r106.0<1;1,0>:d 
        mov (8|M0)               r47.0<1>:uw   r42.1<2;1,0>:uw                  {$6.src}
        mov (8|M0)               r28.0<1>:f    r85.0<1;1,0>:hf                  {$15.src}
        mov (8|M0)               r26.0<1>:f    r26.0<1;1,0>:hf                 
        mul (8|M0)               r20.0<1>:f    r61.0<1;1,0>:f    acc2.0<1;1,0>:f  {$11.dst}
        mov (8|M0)               r82.0<1>:f    r21.0<1;1,0>:hf                 
        mov (8|M0)               acc2.0<1>:f   r94.0<1;1,0>:hf                 
        mul (8|M0)               r22.0<1>:f    r65.0<1;1,0>:f    acc3.0<1;1,0>:f  {$13.dst}
        sync.nop                             null                             {Compacted,$8.src}
        shr (8|M0)               r71.0<1>:ud   r66.0<0;1,0>:ud   r103.0<1;1,0>:d  {$14.dst}
        shl (8|M0)               r70.0<1>:d    r37.0<1;1,0>:d    2:w               {Compacted,$12.src}
        mov (8|M0)               r33.0<1>:uw   r33.1<2;1,0>:uw                 
        mov (8|M0)               r42.0<1>:uw   r55.1<2;1,0>:uw                  {$15.dst}
        mov (8|M0)               r21.0<1>:uw   r53.1<2;1,0>:uw                  {F@3}
        mov (8|M0)               r94.0<1>:f    r23.0<1;1,0>:hf                 
        mov (8|M0)               r37.0<1>:uw   r55.0<2;1,0>:uw                 
        mov (8|M0)               acc3.0<1>:f   r25.0<1;1,0>:hf                 
        mov (8|M0)               r25.0<1>:uw   r54.0<2;1,0>:uw                  {F@1}
// SLM gather pairs[byte]: the two FP16 weights of one nibble byte.
        send.slm (8|M0)          r85      r19     null:0  0x0            0x02100500           {$11} // wr:1+0, rd:1; load.slm.d32.a32
        shr (8|M0)               r43.0<1>:ud   r67.0<0;1,0>:ud   r103.0<1;1,0>:d  {$14.src}
        mov (8|M0)               r35.0<1>:uw   r56.1<2;1,0>:uw                  {$2.dst}
        shl (8|M0)               r44.0<1>:d    r44.0<1;1,0>:d    4:w               {Compacted}
        mov (8|M0)               r45.0<1>:f    r45.0<1;1,0>:hf                 
        shl (8|M0)               r36.0<1>:d    r36.0<1;1,0>:d    4:w               {Compacted}
        shl (8|M0)               r24.0<1>:d    r24.0<1;1,0>:d    4:w               {Compacted}
        mul (8|M0)               r28.0<1>:f    r61.0<1;1,0>:f    r28.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r26.0<1>:f    r81.0<1;1,0>:f    r26.0<1;1,0>:f   {Compacted,$1.dst}
        mul (8|M0)               r32.0<1>:f    r65.0<1;1,0>:f    acc2.0<1;1,0>:f 
        bfn.0xF8 (8|M0)          r18.0<1>:ud   r71.0<1;0>:ud     r96.6<0;0>:ud     r72.0<1>:ud      {$10.src} // s0&s1|s2
        mov (8|M0)               r34.0<1>:f    r33.0<1;1,0>:hf                  {I@7}
        mov (8|M0)               r53.0<1>:uw   r57.0<2;1,0>:uw                  {$3.dst}
        mov (8|M0)               r31.0<1>:f    r42.0<1;1,0>:hf                  {I@7}
        mov (8|M0)               r55.0<1>:uw   r56.0<2;1,0>:uw                 
        mov (8|M0)               r54.0<1>:f    r29.0<1;1,0>:hf                  {I@7}
        mul (8|M0)               r23.0<1>:f    r77.0<1;1,0>:f    acc3.0<1;1,0>:f  {$0.dst}
        mad (8|M0)               r19.0<1>:f    r20.0<1;0>:f      r82.0<1;0>:f      r60.0<1>:f       {Compacted,$11.src}
        mov (8|M0)               r72.0<1>:f    r21.0<1;1,0>:hf                  {I@3}
        mad (8|M0)               acc2.0<1>:f   r22.0<1;0>:f      r94.0<1;0>:f      r64.0<1>:f       {Compacted}
        mov (8|M0)               r57.0<1>:uw   r57.1<2;1,0>:uw                 
        mov (8|M0)               acc3.0<1>:f   r47.0<1;1,0>:hf                 
        sync.nop                             null                             {Compacted,$14.dst}
        mov (8|M0)               r29.0<1>:uw   r2.0<2;1,0>:uw                   {F@6}
        mov (8|M0)               r20.0<1>:f    r83.0<1;1,0>:hf                 
        mov (8|M0)               r82.0<1>:uw   r2.1<2;1,0>:uw                   {F@5}
        mov (8|M0)               r94.0<1>:f    r25.0<1;1,0>:hf                 
        mov (8|M0)               r22.0<1>:f    r27.0<1;1,0>:hf                 
        sync.nop                             null                             {Compacted,$0.dst}
        mov (8|M0)               r25.0<1>:uw   r3.1<2;1,0>:uw                   {F@2}
        mov (8|M0)               r27.0<1>:f    r37.0<1;1,0>:hf                 
        sync.nop                             null                             {Compacted,$1.dst}
        mov (8|M0)               r37.0<1>:uw   r6.1<2;1,0>:uw                   {F@1}
        mov (8|M0)               r30.0<1>:uw   r6.0<2;1,0>:uw                  
        and (8|M0)               r70.0<1>:d    r70.0<1;1,0>:d    1020:w               {Compacted}
        and (8|M0)               r44.0<1>:d    r44.0<1;1,0>:d    48:w               {Compacted}
        mul (8|M0)               r45.0<1>:f    r77.0<1;1,0>:f    r45.0<1;1,0>:f   {Compacted}
        and (8|M0)               r36.0<1>:d    r36.0<1;1,0>:d    48:w               {Compacted}
        and (8|M0)               r24.0<1>:d    r24.0<1;1,0>:d    48:w               {Compacted}
        mov (8|M0)               r71.0<1>:uw   r9.0<2;1,0>:uw                   {$5.dst}
        mov (8|M0)               r42.0<1>:uw   r7.0<2;1,0>:uw                   {$6.dst}
        mul (8|M0)               r31.0<1>:f    r93.0<1;1,0>:f    r31.0<1;1,0>:f   {Compacted,$2.dst}
        mad (8|M0)               r54.0<1>:f    r28.0<1;0>:f      r54.0<1;0>:f      r60.0<1>:f       {Compacted}
        shr (8|M0)               r21.0<1>:ud   r51.0<0;1,0>:ud   r110.0<1;1,0>:d 
        mad (8|M0)               r33.0<1>:f    acc2.0<1;0>:f     r72.0<1;0>:f      r63.0<1>:f      
        mov (8|M0)               r47.0<1>:uw   r7.1<2;1,0>:uw                  
        mul (8|M0)               r56.0<1>:f    r81.0<1;1,0>:f    acc3.0<1;1,0>:f 
        shr (8|M0)               r83.0<1>:ud   r66.0<0;1,0>:ud   r105.0<1;1,0>:d 
        mov (8|M0)               r2.0<1>:uw    r3.0<2;1,0>:uw                  
        mad (8|M0)               r19.0<1>:f    r19.0<1;0>:f      r20.0<1;0>:f      r59.0<1>:f       {Compacted}
        mad (8|M0)               r6.0<1>:f     r32.0<1;0>:f      r34.0<1;0>:f      r64.0<1>:f       {Compacted,I@7}
        bfn.0xF8 (8|M0)          r51.0<1>:ud   r43.0<1;0>:ud     r96.6<0;0>:ud     r84.0<1>:ud      // s0&s1|s2
        mov (8|M0)               r72.0<1>:f    r25.0<1;1,0>:hf                 
        mov (8|M0)               r7.0<1>:f     r57.0<1;1,0>:hf                  {A@4}
        mov (8|M0)               r3.0<1>:uw    r8.0<2;1,0>:uw                   {$4.dst}
        mov (8|M0)               r20.0<1>:f    r29.0<1;1,0>:hf                 
        mov (8|M0)               r32.0<1>:f    r35.0<1;1,0>:hf                 
        mov (8|M0)               r34.0<1>:uw   r8.1<2;1,0>:uw                   {F@5}
        mov (8|M0)               r84.0<1>:f    r55.0<1;1,0>:hf                  {I@3}
        mad (8|M0)               acc2.0<1>:f   r26.0<1;0>:f      r22.0<1;0>:f      r80.0<1>:f       {Compacted}
        shr (8|M0)               r35.0<1>:ud   r67.0<0;1,0>:ud   r105.0<1;1,0>:d  {F@3}
        mov (8|M0)               r8.0<1>:uw    r9.1<2;1,0>:uw                  
        mov (8|M0)               r55.0<1>:f    r53.0<1;1,0>:hf                 
        mov (8|M0)               acc3.0<1>:f   r37.0<1;1,0>:hf                 
        mov (8|M0)               r53.0<1>:f    r82.0<1;1,0>:hf                 
        mad (8|M0)               r82.0<1>:f    r23.0<1;0>:f      r94.0<1;0>:f      r76.0<1>:f       {Compacted}
        shr (8|M0)               r94.0<1>:ud   r66.0<0;1,0>:ud   r107.0<1;1,0>:d  {F@1}
        mov (8|M0)               r23.0<1>:uw   r50.1<2;1,0>:uw                  {$7.dst}
        sync.nop                             null                             {Compacted,I@3}
// SLM gather pairs[byte]: the two FP16 weights of one nibble byte.
        send.slm (8|M0)          r9       r70     null:0  0x0            0x02100500           {$13} // wr:1+0, rd:1; load.slm.d32.a32
        mov (8|M0)               r28.0<1>:uw   r49.0<2;1,0>:uw                  {$9.dst}
        shl (8|M0)               r21.0<1>:d    r21.0<1;1,0>:d    4:w               {Compacted}
        mov (8|M0)               r25.0<1>:f    r42.0<1;1,0>:hf                 
        add (8|M0)               r57.0<1>:d    r18.0<1;1,0>:d    -32:w               {Compacted}
        mov (8|M0)               r26.0<1>:uw   r68.0<2;1,0>:uw                  {$12.dst}
        mad (8|M0)               r29.0<1>:f    acc2.0<1;0>:f     r72.0<1;0>:f      r79.0<1>:f      
        mov (8|M0)               r37.0<1>:uw   r68.1<2;1,0>:uw                 
        bfn.0xF8 (8|M0)          r70.0<1>:ud   r83.0<1;0>:ud     r96.6<0;0>:ud     r24.0<1>:ud      {$13.src} // s0&s1|s2
        mad (8|M0)               r42.0<1>:f    r54.0<1;0>:f      r84.0<1;0>:f      r59.0<1>:f       {Compacted}
        mov (8|M0)               r18.0<1>:uw   r50.0<2;1,0>:uw                 
        mad (8|M0)               r72.0<1>:f    r31.0<1;0>:f      acc3.0<1;0>:f     r92.0<1>:f       {Compacted}
        mov (8|M0)               r68.0<1>:f    r34.0<1;1,0>:hf                  {A@3}
        mov (8|M0)               r83.0<1>:uw   r49.1<2;1,0>:uw                 
        mad (8|M0)               r50.0<1>:f    r6.0<1;0>:f       r32.0<1;0>:f      r63.0<1>:f       {Compacted,I@2}
        sync.nop                             null                             {Compacted,$8.dst}
        mov (8|M0)               r34.0<1>:uw   r69.0<2;1,0>:uw                  {F@2}
        mov (8|M0)               acc2.0<1>:f   r3.0<1;1,0>:hf                  
        mad (8|M0)               r6.0<1>:f     r45.0<1;0>:f      r55.0<1;0>:f      r76.0<1>:f       {Compacted}
        mov (8|M0)               r32.0<1>:f    r71.0<1;1,0>:hf                 
        mov (8|M0)               r69.0<1>:uw   r69.1<2;1,0>:uw                 
        bfn.0xF8 (8|M0)          r3.0<1>:ud    r35.0<1;0>:ud     r96.6<0;0>:ud     r44.0<1>:ud      {F@3} // s0&s1|s2
        mad (8|M0)               r71.0<1>:f    r19.0<1;0>:f      r20.0<1;0>:f      r58.0<1>:f       {Compacted}
        mad (8|M0)               r35.0<1>:f    r56.0<1;0>:f      r7.0<1;0>:f       r80.0<1>:f       {Compacted,I@1}
        bfn.0xF8 (8|M0)          r44.0<1>:ud   r94.0<1;0>:ud     r96.6<0;0>:ud     r36.0<1>:ud      // s0&s1|s2
(W)     mov (1|M0)               r20.0<1>:f    r46.0<0;1,0>:hf                 
        mov (8|M0)               r56.0<1>:f    r8.0<1;1,0>:hf                  
        mov (8|M0)               acc3.0<1>:f   r23.0<1;1,0>:hf                 
        sync.nop                             null                             {Compacted,$10.dst}
        mov (8|M0)               r46.0<1>:uw   r73.1<2;1,0>:uw                  {F@3}
        mul (8|M0)               r27.0<1>:f    r89.0<1;1,0>:f    r27.0<1;1,0>:f   {Compacted,$3.dst}
        and (8|M0)               r21.0<1>:d    r21.0<1;1,0>:d    48:w               {Compacted}
        mov (8|M0)               r24.0<1>:f    r2.0<1;1,0>:hf                  
        mad (8|M0)               r61.0<1>:f    r50.0<1;0>:f      r68.0<1;0>:f      r62.0<1>:f       {Compacted}
        mov (8|M0)               r55.0<1>:uw   r85.1<2;1,0>:uw                  {$11.dst}
        mad (8|M0)               r60.0<1>:f    r42.0<1;0>:f      acc2.0<1;0>:f     r58.0<1>:f       {Compacted}
        mad (8|M0)               r8.0<1>:f     r33.0<1;0>:f      r53.0<1;0>:f      r62.0<1>:f       {Compacted}
        mad (8|M0)               r48.0<1>:f    r72.0<1;0>:f      acc3.0<1;0>:f     r91.0<1>:f       {Compacted}
        mov (8|M0)               r2.0<1>:f     r30.0<1;1,0>:hf                 
        mad (8|M0)               r68.0<1>:f    r6.0<1;0>:f       r32.0<1;0>:f      r75.0<1>:f       {Compacted}
        mov (8|M0)               r49.0<1>:f    r46.0<1;1,0>:hf                  {I@3}
        mov (8|M0)               r53.0<1>:uw   r85.0<2;1,0>:uw                  {F@5}
        mov (8|M0)               r30.0<1>:f    r47.0<1;1,0>:hf                 
        mov (8|M0)               acc3.0<1>:f   r69.0<1;1,0>:hf                 
        shr (8|M0)               r46.0<1>:ud   r40.0<1;1,0>:ud   22:w               {F@3}
        mad (8|M0)               acc2.0<1>:f   r35.0<1;0>:f      r56.0<1;0>:f      r79.0<1>:f       {Compacted}
        shr (8|M0)               r47.0<1>:ud   r66.0<0;1,0>:ud   r109.0<1;1,0>:d  {F@3}
        mul (8|M0)               r25.0<1>:f    r13.0<1;1,0>:f    r25.0<1;1,0>:f   {Compacted,$4.dst}
        add (8|M0)               r84.0<1>:d    r51.0<1;1,0>:d    -32:w               {Compacted}
        add (8|M0)               r43.0<1>:d    r70.0<1;1,0>:d    -32:w               {Compacted}
        mov (8|M0)               r19.0<1>:f    r57.0<1;1,0>:d                   {Compacted}
        add (8|M0)               r50.0<1>:d    r44.0<1;1,0>:d    -32:w               {Compacted}
        mad (8|M0)               r45.0<1>:f    r27.0<1;0>:f      r2.0<1;0>:f       r88.0<1>:f       {Compacted}
        and (8|M0)               r46.0<1>:d    r46.0<1;1,0>:d    1020:w               {Compacted,I@5}
        mad (8|M0)               r77.0<1>:f    acc2.0<1;0>:f     acc3.0<1;0>:f     r78.0<1>:f      
        bfn.0xF8 (8|M0)          r56.0<1>:ud   r47.0<1;0>:ud     r96.6<0;0>:ud     r21.0<1>:ud      {A@5} // s0&s1|s2
        mov (8|M0)               r51.0<1>:f    r26.0<1;1,0>:hf                  {I@5}
        mov (8|M0)               acc2.0<1>:f   r18.0<1;1,0>:hf                 
        mad (8|M0)               r85.0<1>:f    r48.0<1;0>:f      r49.0<1;0>:f      r90.0<1>:f       {Compacted}
        shr (8|M0)               r47.0<1>:ud   r40.0<1;1,0>:ud   14:w              
        shr (8|M0)               r48.0<1>:ud   r41.0<1;1,0>:ud   22:w               {F@1}
        sync.nop                             null                             {Compacted,I@4}
// SLM gather pairs[byte]: the two FP16 weights of one nibble byte.
        send.slm (8|M0)          r49      r46     null:0  0x0            0x02100500           {$14} // wr:1+0, rd:1; load.slm.d32.a32
        mov (8|M0)               r54.0<1>:f    r37.0<1;1,0>:hf                 
        mul (8|M0)               acc3.0<1>:f   r17.0<1;1,0>:f    r30.0<1;1,0>:f   {Compacted,$5.dst}
        mov (8|M0)               r42.0<1>:f    r43.0<1;1,0>:d                   {Compacted}
        mov (8|M0)               r94.0<1>:f    r50.0<1;1,0>:d                   {Compacted}
        and (8|M0)               r47.0<1>:d    r47.0<1;1,0>:d    1020:w               {Compacted,I@2}
        and (8|M0)               r48.0<1>:d    r48.0<1;1,0>:d    1020:w               {Compacted,I@2}
        mad (8|M0)               r43.0<1>:f    r45.0<1;0>:f      acc2.0<1;0>:f     r87.0<1>:f       {Compacted}
        shr (8|M0)               r50.0<1>:ud   r40.0<1;1,0>:ud   6:w               {F@2}
        mad (8|M0)               r57.0<1>:f    r25.0<1;0>:f      r51.0<1;0>:f      r12.0<1>:f       {Compacted}
        shr (8|M0)               r51.0<1>:ud   r41.0<1;1,0>:ud   14:w               {F@1}
        mov (8|M0)               r72.0<1>:f    r55.0<1;1,0>:hf                 
        mov (8|M0)               r64.0<1>:f    r53.0<1;1,0>:hf                 
// SLM gather pairs[byte]: the two FP16 weights of one nibble byte.
        send.slm (8|M0)          r53      r47     null:0  0x0            0x02100500           {A@1,$15} // wr:1+0, rd:1; load.slm.d32.a32
        mad (8|M0)               r69.0<1>:f    acc3.0<1;0>:f     r54.0<1;0>:f      r16.0<1>:f      
// SLM gather pairs[byte]: the two FP16 weights of one nibble byte.
        send.slm (8|M0)          r54      r48     null:0  0x0            0x02100500           {A@1,$0} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r25.0<1>:d    r56.0<1;1,0>:d    -32:w               {Compacted}
        and (8|M0)               r50.0<1>:d    r50.0<1;1,0>:d    1020:w               {Compacted,I@3}
        shl (8|M0)               r55.0<1>:d    r40.0<1;1,0>:d    2:w               {Compacted}
        and (8|M0)               r51.0<1>:d    r51.0<1;1,0>:d    1020:w               {Compacted,I@4}
        shr (8|M0)               r56.0<1>:ud   r41.0<1;1,0>:ud   6:w              
        mov (8|M0)               r28.0<1>:f    r28.0<1;1,0>:hf                 
        mad (8|M0)               acc2.0<1>:f   r82.0<1;0>:f      r24.0<1;0>:f      r75.0<1>:f       {Compacted}
        mov (8|M0)               acc3.0<1>:f   r83.0<1;1,0>:hf                 
        mov (8|M0)               r70.0<1>:uw   r73.0<2;1,0>:uw                 
        mov (8|M0)               r66.0<1>:f    r84.0<1;1,0>:d                   {Compacted}
        sync.nop                             null                             {Compacted,I@3}
// SLM gather pairs[byte]: the two FP16 weights of one nibble byte.
        send.slm (8|M0)          r58      r51     null:0  0x0            0x02100500           {$1} // wr:1+0, rd:1; load.slm.d32.a32
        shl (8|M0)               r59.0<1>:d    r41.0<1;1,0>:d    2:w               {Compacted}
        mad (8|M0)               r2.0<1>:f     r57.0<1;0>:f      r64.0<1;0>:f      r11.0<1>:f       {Compacted}
// SLM gather pairs[byte]: the two FP16 weights of one nibble byte.
        send.slm (8|M0)          r57      r50     null:0  0x0            0x02100500           {A@1,$2} // wr:1+0, rd:1; load.slm.d32.a32
        and (8|M0)               r55.0<1>:d    r55.0<1;1,0>:d    1020:w               {Compacted}
        and (8|M0)               r56.0<1>:d    r56.0<1;1,0>:d    1020:w               {Compacted,I@4}
        add (8|M0)               r60.0<1>:f    r60.0<1;1,0>:f    r61.0<1;1,0>:f   {Compacted}
        add (8|M0)               r8.0<1>:f     r71.0<1;1,0>:f    r8.0<1;1,0>:f    {Compacted}
        mul (8|M0)               r19.0<1>:f    r20.0<0;1,0>:f    r19.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r35.0<1>:f    acc2.0<1;0>:f     r28.0<1;0>:f      r74.0<1>:f      
        mad (8|M0)               r37.0<1>:f    r29.0<1;0>:f      acc3.0<1;0>:f     r78.0<1>:f       {Compacted}
        mov (8|M0)               r84.0<1>:f    r34.0<1;1,0>:hf                 
        mov (8|M0)               r45.0<1>:f    r70.0<1;1,0>:hf                  {I@4}
        mul (8|M0)               r66.0<1>:f    r67.1<0;1,0>:f    r66.0<1;1,0>:f   {Compacted}
        add (8|M0)               r34.0<1>:d    r3.0<1;1,0>:d     -32:w               {Compacted,F@3}
        sync.nop                             null                             {Compacted,I@3}
// SLM gather pairs[byte]: the two FP16 weights of one nibble byte.
        send.slm (8|M0)          r63      r55     null:0  0x0            0x02100500           {$3} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,I@2}
// SLM gather pairs[byte]: the two FP16 weights of one nibble byte.
        send.slm (8|M0)          r64      r56     null:0  0x0            0x02100500           {$4} // wr:1+0, rd:1; load.slm.d32.a32
        and (8|M0)               r59.0<1>:d    r59.0<1;1,0>:d    1020:w               {Compacted}
        mov (8|M0)               r65.0<1>:uw   r9.0<2;1,0>:uw                   {$13.dst}
        mul (8|M0)               r42.0<1>:f    r20.0<0;1,0>:f    r42.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r62.0<1>:uw   r49.1<2;1,0>:uw                  {$14.dst}
        mov (8|M0)               r73.0<1>:uw   r9.1<2;1,0>:uw                  
        mov (8|M0)               r61.0<1>:uw   r49.0<2;1,0>:uw                 
        mad (8|M0)               acc2.0<1>:f   r96.7<0;0>:f      r19.0<1;0>:f      r8.0<1>:f        {Compacted}
        add (8|M0)               acc3.0<1>:f   r35.0<1;1,0>:f    r37.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r76.0<1>:f    r68.0<1;0>:f      r84.0<1;0>:f      r74.0<1>:f       {Compacted}
        mad (8|M0)               r26.0<1>:f    r96.7<0;0>:f      r66.0<1;0>:f      r60.0<1>:f       {Compacted,F@5}
        mov (8|M0)               r82.0<1>:f    r34.0<1;1,0>:d                   {Compacted,I@6}
        mad (8|M0)               r84.0<1>:f    r43.0<1;0>:f      r45.0<1;0>:f      r86.0<1>:f       {Compacted}
        shr (8|M0)               r60.0<1>:ud   r52.0<0;1,0>:ud   r108.0<1;1,0>:d  {F@3}
        sync.nop                             null                             {Compacted,I@6}
// SLM gather pairs[byte]: the two FP16 weights of one nibble byte.
        send.slm (8|M0)          r75      r59     null:0  0x0            0x02100500           {$5} // wr:1+0, rd:1; load.slm.d32.a32
        mul (8|M0)               r94.0<1>:f    r20.0<0;1,0>:f    r94.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r22.0<1>:f    r69.0<1;0>:f      r72.0<1;0>:f      r15.0<1>:f       {Compacted}
        mov (8|M0)               r21.0<1>:f    r65.0<1;1,0>:hf                  {I@5}
        mov (8|M0)               r24.0<1>:f    r73.0<1;1,0>:hf                  {I@3}
        mad (8|M0)               r32.0<1>:f    acc2.0<1;0>:f     acc3.0<1;0>:f     r42.0<1>:f      
        mov (8|M0)               r68.0<1>:f    r62.0<1;1,0>:hf                 
        mov (8|M0)               r74.0<1>:uw   r54.1<2;1,0>:uw                  {$0.dst}
        add (8|M0)               r76.0<1>:f    r76.0<1;1,0>:f    r77.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r66.0<1>:uw   r53.0<2;1,0>:uw                  {$15.dst}
        mul (8|M0)               r82.0<1>:f    r67.1<0;1,0>:f    r82.0<1;1,0>:f   {Compacted,F@7}
        add (8|M0)               acc3.0<1>:f   r84.0<1;1,0>:f    r85.0<1;1,0>:f   {Compacted,F@7}
        shl (8|M0)               r60.0<1>:d    r60.0<1;1,0>:d    4:w               {Compacted,I@3}
        mov (8|M0)               r69.0<1>:uw   r53.1<2;1,0>:uw                  {F@7}
        shr (8|M0)               r72.0<1>:ud   r52.0<0;1,0>:ud   r110.0<1;1,0>:d 
        mov (8|M0)               acc2.0<1>:f   r61.0<1;1,0>:hf                 
        mov (8|M0)               r73.0<1>:uw   r54.0<2;1,0>:uw                  {F@7}
        mov (8|M0)               r80.0<1>:uw   r57.0<2;1,0>:uw                  {$2.dst}
        shr (8|M0)               r78.0<1>:ud   r67.0<0;1,0>:ud   r107.0<1;1,0>:d 
        mad (8|M0)               r33.0<1>:f    r2.0<1;0>:f       r21.0<1;0>:f      r10.0<1>:f       {Compacted}
        mad (8|M0)               r36.0<1>:f    r22.0<1;0>:f      r24.0<1;0>:f      r14.0<1>:f       {Compacted}
        mov (8|M0)               r42.0<1>:f    r25.0<1;1,0>:d                   {Compacted}
        mov (8|M0)               r83.0<1>:uw   r57.1<2;1,0>:uw                 
        mul (8|M0)               r68.0<1>:f    r93.0<1;1,0>:f    r68.0<1;1,0>:f   {Compacted,F@7}
        mov (8|M0)               r79.0<1>:f    r66.0<1;1,0>:hf                  {I@7}
        mad (8|M0)               r43.0<1>:f    r26.0<1;0>:f      r82.0<1;0>:f      r76.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r44.0<1>:f    r32.0<1;0>:f      acc3.0<1;0>:f     r94.0<1>:f       {Compacted}
        and (8|M0)               r60.0<1>:d    r60.0<1;1,0>:d    48:w               {Compacted,I@7}
        shl (8|M0)               r72.0<1>:d    r72.0<1;1,0>:d    4:w               {Compacted,I@6}
        mul (8|M0)               r65.0<1>:f    r89.0<1;1,0>:f    acc2.0<1;1,0>:f 
        mov (8|M0)               r84.0<1>:f    r73.0<1;1,0>:hf                  {I@6}
        sync.nop                             null                             {Compacted,$1.dst}
        mov (8|M0)               r2.0<1>:uw    r58.1<2;1,0>:uw                  {F@7}
        mov (8|M0)               r82.0<1>:f    r69.0<1;1,0>:hf                 
        mov (8|M0)               r85.0<1>:uw   r58.0<2;1,0>:uw                 
        mov (8|M0)               r94.0<1>:f    r74.0<1;1,0>:hf                 
        mov (8|M0)               r9.0<1>:uw    r63.0<2;1,0>:uw                  {$3.dst}
        mov (8|M0)               r27.0<1>:uw   r64.1<2;1,0>:uw                  {$4.dst}
        mov (8|M0)               r8.0<1>:f     r80.0<1;1,0>:hf                  {I@7}
        mov (8|M0)               r21.0<1>:uw   r63.1<2;1,0>:uw                 
        shr (8|M0)               r22.0<1>:ud   r67.0<0;1,0>:ud   r109.0<1;1,0>:d  {F@7}
        mov (8|M0)               r24.0<1>:uw   r64.0<2;1,0>:uw                 
        add (8|M0)               r36.0<1>:f    r33.0<1;1,0>:f    r36.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r42.0<1>:f    r20.0<0;1,0>:f    r42.0<1;1,0>:f   {Compacted,F@7}
        bfn.0xF8 (8|M0)          r3.0<1>:ud    r78.0<1;0>:ud     r96.6<0;0>:ud     r60.0<1>:ud      {I@7} // s0&s1|s2
        and (8|M0)               r72.0<1>:d    r72.0<1;1,0>:d    48:w               {Compacted,I@7}
        mad (8|M0)               r6.0<1>:f     r65.0<1;0>:f      r79.0<1;0>:f      r88.0<1>:f       {Compacted,F@7}
        mul (8|M0)               r84.0<1>:f    r13.0<1;1,0>:f    r84.0<1;1,0>:f   {Compacted,F@7}
        mov (8|M0)               r26.0<1>:f    r2.0<1;1,0>:hf                   {I@7}
        mad (8|M0)               r18.0<1>:f    r68.0<1;0>:f      r82.0<1;0>:f      r92.0<1>:f       {Compacted,F@7}
        mov (8|M0)               r23.0<1>:f    r85.0<1;1,0>:hf                  {I@7}
        mul (8|M0)               r94.0<1>:f    r17.0<1;1,0>:f    r94.0<1;1,0>:f   {Compacted,F@7}
        mov (8|M0)               r20.0<1>:f    r83.0<1;1,0>:hf                 
        mov (8|M0)               r37.0<1>:uw   r75.0<2;1,0>:uw                  {$5.dst}
        mov (8|M0)               r41.0<1>:uw   r75.1<2;1,0>:uw                 
        mov (8|M0)               r29.0<1>:f    r9.0<1;1,0>:hf                   {I@7}
        mov (8|M0)               r40.0<1>:f    r27.0<1;1,0>:hf                  {I@7}
        mov (8|M0)               r32.0<1>:f    r21.0<1;1,0>:hf                  {I@7}
        mad (8|M0)               r45.0<1>:f    r44.0<1;0>:f      r42.0<1;0>:f      r36.0<1>:f       {Compacted,F@7}
        add (8|M0)               r33.0<1>:d    r3.0<1;1,0>:d     -32:w               {Compacted,I@4}
        bfn.0xF8 (8|M0)          r34.0<1>:ud   r22.0<1;0>:ud     r96.6<0;0>:ud     r72.0<1>:ud      {I@4} // s0&s1|s2
        mad (8|M0)               r28.0<1>:f    r6.0<1;0>:f       r8.0<1;0>:f       r87.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r35.0<1>:f    r84.0<1;0>:f      r23.0<1;0>:f      r12.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r38.0<1>:f    r94.0<1;0>:f      r26.0<1;0>:f      r16.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r30.0<1>:f    r18.0<1;0>:f      r20.0<1;0>:f      r91.0<1>:f       {Compacted,F@7}
        mov (8|M0)               r36.0<1>:f    r24.0<1;1,0>:hf                 
        mov (8|M0)               r52.0<1>:f    r37.0<1;1,0>:hf                  {I@4}
        mov (8|M0)               r56.0<1>:f    r41.0<1;1,0>:hf                  {I@3}
        mov (8|M0)               r50.0<1>:f    r33.0<1;1,0>:d                   {Compacted,I@2}
        add (8|M0)               r57.0<1>:d    r34.0<1;1,0>:d    -32:w               {Compacted,I@1}
        mad (8|M0)               r44.0<1>:f    r28.0<1;0>:f      r29.0<1;0>:f      r86.0<1>:f       {Compacted,F@7}
        mad (8|M0)               acc2.0<1>:f   r38.0<1;0>:f      r40.0<1;0>:f      r15.0<1>:f       {Compacted,F@7}
        mad (8|M0)               acc3.0<1>:f   r30.0<1;0>:f      r32.0<1;0>:f      r90.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r51.0<1>:f    r35.0<1;0>:f      r36.0<1;0>:f      r11.0<1>:f       {Compacted,F@7}
        mul (8|M0)               r50.0<1>:f    r67.1<0;1,0>:f    r50.0<1;1,0>:f   {Compacted,F@5}
        mov (8|M0)               r66.0<1>:f    r57.0<1;1,0>:d                   {Compacted,I@1}
        mad (8|M0)               r61.0<1>:f    acc2.0<1;0>:f     r56.0<1;0>:f      r14.0<1>:f      
        add (8|M0)               acc3.0<1>:f   r44.0<1;1,0>:f    acc3.0<1;1,0>:f  {F@7}
        mad (8|M0)               acc2.0<1>:f   r51.0<1;0>:f      r52.0<1;0>:f      r10.0<1>:f       {Compacted,F@5}
(W)     mov (1|M0)               r69.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        mul (8|M0)               r66.0<1>:f    r67.1<0;1,0>:f    r66.0<1;1,0>:f   {Compacted,F@4}
        mad (8|M0)               r68.0<1>:f    r43.0<1;0>:f      acc3.0<1;0>:f     r50.0<1>:f       {Compacted}
        add (8|M0)               r60.0<1>:f    acc2.0<1;1,0>:f   r61.0<1;1,0>:f   {Compacted,F@5}
(W)     addc (1|M0)              r113.0<1>:ud  r100.4<0;1,0>:ud  0x88:ud              {AccWrEn}
        mad (8|M0)               acc2.0<1>:f   r68.0<1;0>:f      r60.0<1;0>:f      r66.0<1>:f       {Compacted,F@1}
(W)     mov (1|M0)               r71.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        add (8|M0)               r101.0<1>:f   r101.0<1;1,0>:f   r45.0<1;1,0>:f   {Compacted}
(W)     add (1|M0)               r96.4<1>:ud   r69.0<0;1,0>:ud   r96.4<0;1,0>:ud  {I@3}
        add (8|M0)               r102.0<1>:f   r102.0<1;1,0>:f   acc2.0<1;1,0>:f 
(W)     add (1|M0)               r96.5<1>:ud   r71.0<0;1,0>:ud   r96.5<0;1,0>:ud  {I@2}
(~f1.1) goto (8|M0)                          L8104                  L8104                
L8056:
(W)     mov (1|M0)               r100.4<1>:d   r113.0<0;1,0>:d                 
(W)     mov (1|M0)               r100.5<1>:d   r112.0<0;1,0>:d                 
// Next block.
(W)     jmpi                                 L2072                                
L8104:
        join (8|M0)                          L8624                                
L8120:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                             
(W)     mov (8|M0)               r8.0<1>:ud    0x0:ud                             
        mov (8|M0)               r2.0<1>:ud    r101.0<1;1,0>:ud                 {F@2}
        mov (8|M0)               r8.0<1>:ud    r102.0<1;1,0>:ud                 {F@1}
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@2}
(W)     mov (4|M0)               r9.0<1>:ud    r8.4<1;1,0>:ud                   {I@2}
        cmp (8|M0)    (eq)f0.0   null<1>:w     r100.0<1;1,0>:w   0:w              
(W)     add (4|M0)               r6.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@3}
(W)     add (4|M0)               r10.0<1>:f    r8.0<1;1,0>:f     r9.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r7.0<1>:f     r6.0<0;1,0>:f     r6.2<0;1,0>:f    {Compacted,F@2}
(W)     add (1|M0)               r7.1<1>:f     r6.1<0;1,0>:f     r6.3<0;1,0>:f   
(W)     add (1|M0)               r11.0<1>:f    r10.0<0;1,0>:f    r10.2<0;1,0>:f   {Compacted,F@3}
(W)     add (1|M0)               r11.1<1>:f    r10.1<0;1,0>:f    r10.3<0;1,0>:f  
(W)     add (1|M0)               r99.5<1>:f    r7.0<0;1,0>:f     r7.1<0;1,0>:f    {F@3}
(W)     add (1|M0)               r99.6<1>:f    r11.0<0;1,0>:f    r11.1<0;1,0>:f   {F@2}
// Lane 0 applies SiLU to the gate sum and multiplies by the up sum.
(~f0.0) goto (8|M0)                          L8624                  L8624                
L8360:
(W)     mul (1|M0)               acc0.0<1>:ud  r96.2<0;1,0>:ud   r5.6<0;1,0>:uw  
(W)     mul (1|M0)               r2.0<1>:f     r99.5<0;1,0>:f    -1.442695e+00:f               {F@2}
(W)     mach (1|M0)              r10.0<1>:ud   r96.2<0;1,0>:ud   r5.3<0;1,0>:ud   {AccWrEn}
        sync.nop                             null                             {Compacted,F@1}
(W)     math.exp (1|M0)          r3.0<1>:f     r2.0<0;1,0>:f                    {$6}
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r5.4<1>:f     r3.0<0;1,0>:f     1.0:f               {Compacted,$6.dst}
(W)     addc (1|M0)              r11.0<1>:ud   r9.0<0;1,0>:ud    r96.1<0;1,0>:ud  {AccWrEn,I@1}
        sync.nop                             null                             {Compacted,F@1}
(W)     math.inv (1|M0)          r6.0<1>:f     r5.4<0;1,0>:f                    {$7}
(W)     mov (1|M0)               r12.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r14.0<1>:d    r11.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     add (1|M0)               r13.0<1>:ud   r12.0<0;1,0>:ud   r10.0<0;1,0>:ud  {Compacted,I@2}
(W)     shr (1|M0)               r15.0<1>:ud   r11.0<0;1,0>:ud   30:w              
(W)     addc (1|M0)              r19.0<1>:ud   r14.0<0;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,I@3}
(W)     shl (1|M0)               r16.0<1>:d    r13.0<0;1,0>:d    2:w               {Compacted,I@3}
(W)     mul (1|M0)               r7.0<1>:f     r99.5<0;1,0>:f    r6.0<0;1,0>:f    {Compacted,$7.dst}
(W)     mov (1|M0)               r20.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     or (1|M0)                r18.0<1>:d    r16.0<0;1,0>:d    r15.0<0;1,0>:d   {Compacted,I@2}
(W)     mov (1|M0)               r22.0<2>:f    r19.0<0;1,0>:f                   {Compacted}
(W)     mul (1|M0)               r8.0<1>:f     r7.0<0;1,0>:f     r99.6<0;1,0>:f   {Compacted,F@2}
(W)     add3 (1|M0)              r22.1<2>:ud   r20.0<0;0>:ud     r18.0<0;0>:ud     r5.1<0>:ud       {I@1}
// Store act[slot * n + row].
(W)     send.ugm (1|M0)          null     r22     r8:1    0x0            0x02008584           {A@1,$8} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L8624:
        join (8|M0)                          L8640                                
L8640:
(W)     mov (8|M0)               r127.0<1>:f   r95.0<1;1,0>:f                   {Compacted}
// End of thread.
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L8664:
(W)     mov (16|M0)              null<1>:ud    0x5561AAF3:ud                             
(W)     mov (16|M0)              null<1>:ud    0x8816E697:ud                             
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
