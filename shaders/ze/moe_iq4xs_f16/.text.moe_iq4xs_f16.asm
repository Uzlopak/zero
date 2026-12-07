// moe_iq4xs_f16(words, weights, counts, order, y, k, n, used, capacity): a batch's IQ4_XS expert products on the
// matrix engine, grouped by expert. Subgroup of 8 = 8 tokens x 16 output rows (two column tiles, lane = row),
// 32 values of k per step. Baseline ../moe_iq4xs_f16.cl. SLM pairs[256]: the FP16 codebook values of two
// neighbouring nibbles, so one gather gives a ready dword of the DPAS B operand.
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
(W)     mov (8|M0)               r68.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
        cmp (8|M0)    (lt)f1.0   null<1>:uw    r1.0<1;1,0>:uw    0x100:uw              {A@1}
(W)     mov (1|M0)               r69.6<1>:d    r68.1<0;1,0>:d                   {I@3}
(W)     mov (2|M0)               r69.4<1>:d    r68.6<1;1,0>:d                  
// Fill pairs[e] for e = local id + 64m (m = 0..3).
(~f1.0) goto (8|M0)                          L1376                  L1376                
L368:
        and (8|M0)               r2.0<1>:w     r1.0<1;1,0>:w     15:w              
(W)     mov (1|M0)               r2.4<1>:f     5.310016e-16:f                              
        cmp (8|M0)    (lt)f1.1   null<1>:uw    r2.0<1;1,0>:uw    0xC:uw              {I@1}
        cmp (8|M0)    (lt)f0.1   null<1>:uw    r2.0<1;1,0>:uw    0x8:uw             
        cmp (8|M0)    (lt)f0.0   null<1>:uw    r2.0<1;1,0>:uw    0x4:uw             
        shr (8|M0)               r6.0<1>:uw    r1.0<1;1,0>:uw    1:w              
(W)     mov (1|M0)               r3.8<1>:hf    0x18:hf                              {$1.dst}
        cmp (8|M0)    (lt)f1.0   null<1>:uw    r1.0<1;1,0>:uw    0xC0:uw             
(f1.1)  sel (8|M0)               r7.0<1>:d     r2.4<0;1,0>:d     1901675829:d               {F@2}
(f0.1)  mov (8|M0)               r7.0<1>:f     0xF6EADDCF:f                               {I@1}
(f0.0)  mov (8|M0)               r7.0<1>:f     0xBFAD9881:f                              
        cmp (8|M0)    (lt)f0.1   null<1>:uw    r1.0<1;1,0>:uw    0x40:uw              {F@2}
        cmp (8|M0)    (lt)f0.0   null<1>:uw    r1.0<1;1,0>:uw    0x80:uw              {F@1}
        shl (8|M0)               r3.0<1>:w     r1.0<1;1,0>:w     3:w              
        bfn.0x78 (8|M0)          r11.0<1>:uw   r6.0<1;0>:uw      r3.8<0;0>:w       24:w               // (~s0|~s1)^~s2
(f1.0)  sel (8|M0)               r10.0<1>:d    r2.4<0;1,0>:d     1901675829:d              
        bfn.0x78 (8|M0)          r8.0<1>:uw    r3.0<1;0>:uw      r3.8<0;0>:w       24:w               {I@3} // (~s0|~s1)^~s2
(f0.0)  mov (8|M0)               r10.0<1>:f    0xF6EADDCF:f                               {I@2}
        mov (8|M0)               r123.0<1>:d   r11.0<1;1,0>:uw                 
(f0.1)  mov (8|M0)               r10.0<1>:f    0xBFAD9881:f                              
        shl (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     r8.0<1;1,0>:uw   {I@2}
        shl (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    r123.0<1;1,0>:d  {Compacted,A@1}
        asr (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     24:w               {Compacted,I@2}
        asr (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    24:w               {Compacted,I@2}
        mov (8|M0)               r9.0<1>:f     r7.0<1;1,0>:d                    {Compacted,I@2}
        mov (8|M0)               r7.0<1>:f     r10.0<1;1,0>:d                   {Compacted,I@1}
        shl (8|M0)               r69.0<1>:w    r1.0<1;1,0>:w     2:w              
        mov (8|M0)               r108.0<1>:hf  r9.0<1;1,0>:f                    {F@2}
        mov (8|M0)               r8.0<2>:hf    r7.0<1;1,0>:f                    {F@2}
        mov (8|M0)               r12.0<1>:ud   r69.0<1;1,0>:uw                  {I@1}
        mov (8|M0)               r9.1<2>:uw    r8.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r9.0<2>:uw    r108.0<1;1,0>:uw                
        mov (8|M0)               r2.8<1>:hf    r108.8<1;1,0>:hf                
// Store pairs[e].
        send.slm (8|M0)          null     r12     r9:1    0x0            0x02000504           {A@1,$3} // wr:1+1, rd:0; store.slm.d32.a32
(~f1.0) goto (8|M0)                          L1376                  L1376                
L888:
(W)     mov (1|M0)               r2.0<1>:f     5.310016e-16:f                              
        mov (8|M0)               r124.0<1>:d   r69.0<1;1,0>:uw                 
(f0.0)  sel (8|M0)               r3.0<1>:d     r2.0<0;1,0>:d     1901675829:d               {F@1}
(f0.1)  mov (8|M0)               r3.0<1>:f     0xF6EADDCF:f                               {I@1}
        add (8|M0)               r10.0<1>:d    r124.0<1;1,0>:d   256:w               {Compacted}
        shl (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     r123.0<1;1,0>:d  {Compacted,F@1}
        mov (8|M0)               r9.8<1>:hf    r108.8<1;1,0>:hf                 {$3.src}
        asr (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     24:w               {Compacted,I@1}
        mov (8|M0)               r6.0<1>:f     r3.0<1;1,0>:d                    {Compacted,I@1}
        mov (8|M0)               r7.0<2>:hf    r6.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r8.1<2>:uw    r7.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r8.0<2>:uw    r108.0<1;1,0>:uw                
// Store pairs[e].
        send.slm (8|M0)          null     r10     r8:1    0x0            0x02000504           {A@1,$4} // wr:1+1, rd:0; store.slm.d32.a32
(~f0.0) goto (8|M0)                          L1376                  L1376                
L1080:
(W)     mov (1|M0)               r2.0<1>:f     5.310016e-16:f                              
        or (8|M0)                r9.0<1>:d     r124.0<1;1,0>:d   512:w               {Compacted}
(f0.1)  sel (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     1901675829:d               {F@1}
        mov (8|M0)               r8.8<1>:hf    r108.8<1;1,0>:hf                 {$4.src}
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   r123.0<1;1,0>:d 
        shr (8|M0)               r3.0<1>:ud    r3.0<1;1,0>:ud    24:w               {I@1}
        mov (8|M0)               r6.0<2>:hf    r3.0<1;1,0>:ud                   {I@1}
        mov (8|M0)               r7.1<2>:uw    r6.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r7.0<2>:uw    r108.0<1;1,0>:uw                
// Store pairs[e].
        send.slm (8|M0)          null     r9      r7:1    0x0            0x02000504           {A@1,$5} // wr:1+1, rd:0; store.slm.d32.a32
(~f0.1) goto (8|M0)                          L1376                  L1376                
L1248:
(W)     mov (1|M0)               r2.0<1>:f     0x71594535:f                              
        or (8|M0)                r7.0<1>:d     r124.0<1;1,0>:d   768:w               {Compacted,$5.src}
        shl (8|M0)               r3.0<1>:d     r2.0<0;1,0>:d     r123.0<1;1,0>:d  {Compacted,F@1}
        mov (8|M0)               r8.0<2>:uw    r108.0<1;1,0>:uw                
        shr (8|M0)               r3.0<1>:ud    r3.0<1;1,0>:ud    24:w               {I@2}
        mov (8|M0)               r6.0<2>:hf    r3.0<1;1,0>:ud                   {I@1}
        mov (8|M0)               r108.8<1>:uw  r6.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r8.1<2>:uw    r108.8<1;1,0>:uw                 {I@1}
// Store pairs[e].
        send.slm (8|M0)          null     r7      r8:1    0x0            0x02000504           {A@1,$6} // wr:1+1, rd:0; store.slm.d32.a32
L1376:
        join (8|M0)                          L1392                                
L1392:
// SLM fence, then the barrier: the table is complete.
(W)     send.slm (1|M0)          r2       r68     null:0  0x0            0x0210001F           {$7} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$1.dst}
(W)     mov (2|M0)               r3.10<1>:ub   r68.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$7.dst}
// Signal the work-group barrier.
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$8} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     shl (1|M0)               r6.0<1>:d     r69.5<0;1,0>:d    2:w               {Compacted}
(W)     shr (1|M0)               r6.1<1>:ud    r69.5<0;1,0>:ud   30:w              
        sync.allrd                           ($5,$6)                
(W)     addc (1|M0)              r7.0<1>:ud    r6.0<0;1,0>:ud    r4.4<0;1,0>:ud   {AccWrEn,I@2}
(W)     shl (1|M0)               r5.6<1>:d     r69.4<0;1,0>:d    7:w               {$2.dst}
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$4.src}
(W)     mov (1|M0)               r8.0<2>:f     r7.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r8.1<2>:ud    r2.0<0;0>:ud      r6.1<0;0>:ud      r4.5<0>:ud       {I@1}
(W)     shl (1|M0)               r5.7<1>:d     r68.8<0;1,0>:ub   4:w              
// Load counts[expert]; a token tile past it or a column tile past n stops.
(W)     send.ugm (1|M0)          r78      r8      null:0  0x0            0x02108580           {A@1,$9} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     add (1|M0)               r69.0<1>:d    r5.6<0;1,0>:d     r5.7<0;1,0>:d    {I@1}
(W)     shl (1|M0)               r69.1<1>:d    r69.6<0;1,0>:d    3:w              
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r69.0<0;1,0>:ud   r5.3<0;1,0>:ud   {I@2}
        sync.nop                             null                             {Compacted,$9.dst}
(W&f0.0) cmp (8|M0)   (lt)f0.0   null<1>:ud    r69.1<0;1,0>:ud   r78.0<0;1,0>:ud  {I@2}
(~f0.0) goto (8|M0)                          L15688                  L15688                
L1712:
(W)     mul (1|M0)               acc0.0<1>:ud  r69.5<0;1,0>:ud   r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r7.0<1>:ud    r69.5<0;1,0>:ud   r5.5<0;1,0>:ud   {AccWrEn}
(W)     mov (8|M0)               r77.0<1>:w    0x76543210:v                              
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r69.2<1>:d    r78.0<0;1,0>:d    -r69.1<0;1,0>:d 
        sync.nop                             null                             {Compacted,$8.src}
(W)     addc (1|M0)              r3.0<1>:ud    r6.0<0;1,0>:ud    r69.1<0;1,0>:ud  {AccWrEn,I@2}
        mov (8|M0)               r127.0<1>:d   r77.0<1;1,0>:uw                 
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r3.2<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     add (1|M0)               r3.1<1>:ud    r8.0<0;1,0>:ud    r7.0<0;1,0>:ud   {Compacted,I@2}
(W)     shr (1|M0)               r5.6<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r14.0<1>:ud   r3.2<0;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,I@3}
(W)     shl (1|M0)               r5.7<1>:d     r3.1<0;1,0>:d     2:w               {I@3}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$3.src}
(W)     or (1|M0)                r9.0<1>:d     r5.7<0;1,0>:d     r5.6<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r12.0<2>:f    r14.0<0;1,0>:f                   {Compacted}
(W)     add3 (1|M0)              r4.5<1>:ud    r10.0<0;0>:ud     r9.0<0;0>:ud      r4.7<0>:ud       {I@1}
(W)     sel (1|M0)    (lt)f0.0   r2.0<1>:ud    r69.2<0;1,0>:ud   0x8:uw             
(W)     mov (1|M0)               r12.1<2>:d    r4.5<0;1,0>:d                    {I@2}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r5.4<0;1,0>:d     0:w              
// Load order[expert * capacity + base + i]: token-slot id i of the tile.
(W)     send.ugm (1|M0)          r76      r12     null:0  0x0            0x02108580           {A@1,$10} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     add (1|M0)               r14.1<1>:d    r2.0<0;1,0>:d     -1:w               {Compacted}
        shl (8|M0)               r2.0<1>:d     r127.0<1;1,0>:d   2:w               {Compacted}
        shr (8|M0)               r6.0<1>:ud    r127.0<1;1,0>:ud  30:w              
        addc (8|M0)              r114.0<1>:ud  r2.0<1;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     shr (1|M0)               r4.4<1>:ud    r5.2<0;1,0>:ud    1:w              
        add3 (8|M0)              r113.0<1>:ud  acc0.0<1;0>:ud    r6.0<1;0>:ud      r4.1<0>:ud       {I@3}
(~f0.1) goto (8|M0)                          L2136                  L2136                
L2104:
(W)     mov (1|M0)               r4.0<1>:d     -1:w                              
        goto (8|M0)                          L2136                  L2512                
L2136:
        join (8|M0)                          L2512                                
L2152:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r2.0<1>:f     r5.4<0;1,0>:ud                   {Compacted,A@1}
(W)     mov (1|M0)               r3.4<1>:f     0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r3.3<1>:f     r2.0<0;1,0>:f                    {@2,$11}
(W)     mov (1|M0)               r3.2<1>:f     r76.0<0;1,0>:ud                  {Compacted,$10.dst}
        sync.nop                             null                             {Compacted,$11.dst}
(W)     mad (1|M0)               r5.6<1>:f     r3.3<0;0>:f       r3.4<0;0>:f       r3.3<0>:f        {F@2}
(W)     mov (1|M0)               r2.1<1>:ud    r2.0<0;1,0>:f                   
(W)     mov (1|M0)               r6.0<1>:ud    r3.2<0;1,0>:f                    {F@2}
(W)     mul (1|M0)               r5.7<1>:f     r3.2<0;1,0>:f     r5.6<0;1,0>:f    {F@1}
(W)     add (1|M0)               r3.0<1>:d     r5.4<0;1,0>:d     -r2.1<0;1,0>:d   {I@2}
(W)     add (1|M0)               r3.1<1>:d     r76.0<0;1,0>:d    -r6.0<0;1,0>:d   {Compacted,I@2}
(W)     mov (1|M0)               r7.0<1>:ud    r5.7<0;1,0>:f                    {F@1}
(W)     mov (1|M0)               r7.4<1>:f     r3.0<0;1,0>:ud                   {Compacted,I@3}
(W)     mov (1|M0)               r7.5<1>:f     r3.1<0;1,0>:ud                   {I@2}
(W)     mov (1|M0)               r7.1<1>:f     r7.0<0;1,0>:ud                   {Compacted,I@1}
(W)     mad (1|M0)               r7.2<1>:f     r3.2<0;0>:f       r7.1<0;0>:f       -r2.0<0>:f       {F@1}
(W)     mad (1|M0)               r8.0<1>:f     r7.5<0;0>:f       r7.1<0;0>:f       -r7.4<0>:f      
(W)     add (1|M0)               r9.0<1>:f     r7.2<0;1,0>:f     r8.0<0;1,0>:f    {Compacted,F@1}
(W)     mul (1|M0)               r10.0<1>:f    r5.6<0;1,0>:f     r9.0<0;1,0>:f    {Compacted,F@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r11.0<1>:ud   r10.0<0;1,0>:f                   {A@1}
(W)     add (1|M0)               r11.1<1>:d    r11.0<0;1,0>:d    r7.0<0;1,0>:d    {Compacted,I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r11.1<0;1,0>:d    r5.8<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r6.0<1>:d     r11.1<0;1,0>:d    r5.4<0;1,0>:d   
(W)     add (1|M0)               r12.0<1>:d    r76.0<0;1,0>:d    -r6.0<0;1,0>:d   {Compacted,I@1}
(W)     cmp (1|M0)    (ge)f1.0   r13.0<1>:ud   r12.0<0;1,0>:ud   r5.4<0;1,0>:ud   {I@1}
(W)     add3 (1|M0)              r4.0<1>:d     r11.0<0;0>:d      r7.0<0;0>:d       -r13.0<0>:d      {I@1}
L2512:
        join (8|M0)                          L15688                                
L2528:
(W)     mul (1|M0)               acc0.0<1>:ud  r4.0<0;1,0>:ud    r4.8<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r3.0<1>:ud    r4.0<0;1,0>:ud    r4.4<0;1,0>:ud   {AccWrEn}
(W)     cmp (1|M0)    (eq)f0.0   null<1>:d     r14.1<0;1,0>:d    0:w               {Compacted}
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r8.0<1>:hf    0.0:hf                             
(W)     shl (1|M0)               r6.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r5.6<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.7<1>:ud    r2.0<0;1,0>:ud    30:w              
(W&f0.0) sel (1|M0)              r9.0<1>:d     r8.0<0;1,0>:w     4:w               {F@1}
        addc (8|M0)              r107.0<1>:ud  r114.0<1;1,0>:ud  r5.6<0;1,0>:ud   {AccWrEn,Compacted,I@3}
(W)     or (1|M0)                r7.0<1>:d     r6.0<0;1,0>:d     r5.7<0;1,0>:d    {Compacted,I@3}
        add3 (8|M0)              r85.0<1>:ud   acc0.0<1;0>:ud    r113.0<1;0>:ud    r7.0<0>:ud       {I@1}
(W)     addc (1|M0)              r10.0<1>:ud   r14.0<0;1,0>:ud   r9.0<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$10.src}
(W)     mov (1|M0)               r12.0<2>:f    r10.0<0;1,0>:f                   {Compacted,I@2}
(W)     add (1|M0)               r12.1<2>:ud   r11.0<0;1,0>:ud   r4.5<0;1,0>:ud   {I@1}
// Load order[expert * capacity + base + i]: token-slot id i of the tile.
(W)     send.ugm (1|M0)          r75      r12     null:0  0x0            0x02108580           {A@1,$12} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(~f0.1) goto (8|M0)                          L2792                  L2792                
L2760:
(W)     mov (1|M0)               r4.0<1>:d     -1:w                              
        goto (8|M0)                          L2792                  L3168                
L2792:
        join (8|M0)                          L3168                                
L2808:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r2.0<1>:f     r5.4<0;1,0>:ud                   {Compacted,A@1}
(W)     mov (1|M0)               r3.4<1>:f     0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r3.3<1>:f     r2.0<0;1,0>:f                    {@2,$13}
(W)     mov (1|M0)               r3.2<1>:f     r75.0<0;1,0>:ud                  {Compacted,$12.dst}
        sync.nop                             null                             {Compacted,$13.dst}
(W)     mad (1|M0)               r5.6<1>:f     r3.3<0;0>:f       r3.4<0;0>:f       r3.3<0>:f        {F@2}
(W)     mov (1|M0)               r2.1<1>:ud    r2.0<0;1,0>:f                   
(W)     mov (1|M0)               r6.0<1>:ud    r3.2<0;1,0>:f                    {F@2}
(W)     mul (1|M0)               r5.7<1>:f     r3.2<0;1,0>:f     r5.6<0;1,0>:f    {F@1}
(W)     add (1|M0)               r3.0<1>:d     r5.4<0;1,0>:d     -r2.1<0;1,0>:d   {I@2}
(W)     add (1|M0)               r3.1<1>:d     r75.0<0;1,0>:d    -r6.0<0;1,0>:d   {Compacted,I@2}
(W)     mov (1|M0)               r7.0<1>:ud    r5.7<0;1,0>:f                    {F@1}
(W)     mov (1|M0)               r7.4<1>:f     r3.0<0;1,0>:ud                   {Compacted,I@3}
(W)     mov (1|M0)               r7.5<1>:f     r3.1<0;1,0>:ud                   {I@2}
(W)     mov (1|M0)               r7.1<1>:f     r7.0<0;1,0>:ud                   {Compacted,I@1}
(W)     mad (1|M0)               r7.2<1>:f     r3.2<0;0>:f       r7.1<0;0>:f       -r2.0<0>:f       {F@1}
(W)     mad (1|M0)               r8.0<1>:f     r7.5<0;0>:f       r7.1<0;0>:f       -r7.4<0>:f      
(W)     add (1|M0)               r9.0<1>:f     r7.2<0;1,0>:f     r8.0<0;1,0>:f    {Compacted,F@1}
(W)     mul (1|M0)               r10.0<1>:f    r5.6<0;1,0>:f     r9.0<0;1,0>:f    {Compacted,F@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r11.0<1>:ud   r10.0<0;1,0>:f                   {A@1}
(W)     add (1|M0)               r11.1<1>:d    r11.0<0;1,0>:d    r7.0<0;1,0>:d    {Compacted,I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r11.1<0;1,0>:d    r5.8<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r6.0<1>:d     r11.1<0;1,0>:d    r5.4<0;1,0>:d   
(W)     add (1|M0)               r12.0<1>:d    r75.0<0;1,0>:d    -r6.0<0;1,0>:d   {Compacted,I@1}
(W)     cmp (1|M0)    (ge)f0.0   r13.0<1>:ud   r12.0<0;1,0>:ud   r5.4<0;1,0>:ud   {I@1}
(W)     add3 (1|M0)              r4.0<1>:d     r11.0<0;0>:d      r7.0<0;0>:d       -r13.0<0>:d      {I@1}
L3168:
        join (8|M0)                          L15688                                
L3184:
(W)     mul (1|M0)               acc0.0<1>:ud  r4.0<0;1,0>:ud    r4.8<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r3.0<1>:ud    r4.0<0;1,0>:ud    r4.4<0;1,0>:ud   {AccWrEn}
(W)     sel (1|M0)    (lt)f0.0   r8.0<1>:ud    r14.1<0;1,0>:ud   0x2:uw             
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r6.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r5.6<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.7<1>:ud    r2.0<0;1,0>:ud    30:w              
(W)     shl (1|M0)               r9.0<1>:d     r8.0<0;1,0>:d     2:w               {Compacted}
        addc (8|M0)              r106.0<1>:ud  r114.0<1;1,0>:ud  r5.6<0;1,0>:ud   {AccWrEn,Compacted,I@3}
(W)     or (1|M0)                r7.0<1>:d     r6.0<0;1,0>:d     r5.7<0;1,0>:d    {Compacted,I@3}
        add3 (8|M0)              r84.0<1>:ud   acc0.0<1;0>:ud    r113.0<1;0>:ud    r7.0<0>:ud       {I@1}
(W)     addc (1|M0)              r10.0<1>:ud   r14.0<0;1,0>:ud   r9.0<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$12.src}
(W)     mov (1|M0)               r12.0<2>:f    r10.0<0;1,0>:f                   {Compacted,I@2}
(W)     add (1|M0)               r12.1<2>:ud   r11.0<0;1,0>:ud   r4.5<0;1,0>:ud   {I@1}
// Load order[expert * capacity + base + i]: token-slot id i of the tile.
(W)     send.ugm (1|M0)          r74      r12     null:0  0x0            0x02108580           {A@1,$14} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(~f0.1) goto (8|M0)                          L3432                  L3432                
L3400:
(W)     mov (1|M0)               r4.0<1>:d     -1:w                              
        goto (8|M0)                          L3432                  L3808                
L3432:
        join (8|M0)                          L3808                                
L3448:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r2.0<1>:f     r5.4<0;1,0>:ud                   {Compacted,A@1}
(W)     mov (1|M0)               r3.4<1>:f     0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r3.3<1>:f     r2.0<0;1,0>:f                    {@2,$15}
(W)     mov (1|M0)               r3.2<1>:f     r74.0<0;1,0>:ud                  {Compacted,$14.dst}
        sync.nop                             null                             {Compacted,$15.dst}
(W)     mad (1|M0)               r5.6<1>:f     r3.3<0;0>:f       r3.4<0;0>:f       r3.3<0>:f        {F@2}
(W)     mov (1|M0)               r2.1<1>:ud    r2.0<0;1,0>:f                   
(W)     mov (1|M0)               r6.0<1>:ud    r3.2<0;1,0>:f                    {F@2}
(W)     mul (1|M0)               r5.7<1>:f     r3.2<0;1,0>:f     r5.6<0;1,0>:f    {F@1}
(W)     add (1|M0)               r3.0<1>:d     r5.4<0;1,0>:d     -r2.1<0;1,0>:d   {I@2}
(W)     add (1|M0)               r3.1<1>:d     r74.0<0;1,0>:d    -r6.0<0;1,0>:d   {Compacted,I@2}
(W)     mov (1|M0)               r7.0<1>:ud    r5.7<0;1,0>:f                    {F@1}
(W)     mov (1|M0)               r7.4<1>:f     r3.0<0;1,0>:ud                   {Compacted,I@3}
(W)     mov (1|M0)               r7.5<1>:f     r3.1<0;1,0>:ud                   {I@2}
(W)     mov (1|M0)               r7.1<1>:f     r7.0<0;1,0>:ud                   {Compacted,I@1}
(W)     mad (1|M0)               r7.2<1>:f     r3.2<0;0>:f       r7.1<0;0>:f       -r2.0<0>:f       {F@1}
(W)     mad (1|M0)               r8.0<1>:f     r7.5<0;0>:f       r7.1<0;0>:f       -r7.4<0>:f      
(W)     add (1|M0)               r9.0<1>:f     r7.2<0;1,0>:f     r8.0<0;1,0>:f    {Compacted,F@1}
(W)     mul (1|M0)               r10.0<1>:f    r5.6<0;1,0>:f     r9.0<0;1,0>:f    {Compacted,F@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r11.0<1>:ud   r10.0<0;1,0>:f                   {A@1}
(W)     add (1|M0)               r11.1<1>:d    r11.0<0;1,0>:d    r7.0<0;1,0>:d    {Compacted,I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r11.1<0;1,0>:d    r5.8<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r6.0<1>:d     r11.1<0;1,0>:d    r5.4<0;1,0>:d   
(W)     add (1|M0)               r12.0<1>:d    r74.0<0;1,0>:d    -r6.0<0;1,0>:d   {Compacted,I@1}
(W)     cmp (1|M0)    (ge)f1.1   r13.0<1>:ud   r12.0<0;1,0>:ud   r5.4<0;1,0>:ud   {I@1}
(W)     add3 (1|M0)              r4.0<1>:d     r11.0<0;0>:d      r7.0<0;0>:d       -r13.0<0>:d      {I@1}
L3808:
        join (8|M0)                          L15688                                
L3824:
(W)     mul (1|M0)               acc0.0<1>:ud  r4.0<0;1,0>:ud    r4.8<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r3.0<1>:ud    r4.0<0;1,0>:ud    r4.4<0;1,0>:ud   {AccWrEn}
(W)     sel (1|M0)    (lt)f0.0   r8.0<1>:ud    r14.1<0;1,0>:ud   0x3:uw             
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r6.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r5.6<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.7<1>:ud    r2.0<0;1,0>:ud    30:w              
(W)     shl (1|M0)               r9.0<1>:d     r8.0<0;1,0>:d     2:w               {Compacted}
        addc (8|M0)              r105.0<1>:ud  r114.0<1;1,0>:ud  r5.6<0;1,0>:ud   {AccWrEn,Compacted,I@3}
(W)     or (1|M0)                r7.0<1>:d     r6.0<0;1,0>:d     r5.7<0;1,0>:d    {Compacted,I@3}
        add3 (8|M0)              r83.0<1>:ud   acc0.0<1;0>:ud    r113.0<1;0>:ud    r7.0<0>:ud       {I@1}
(W)     addc (1|M0)              r10.0<1>:ud   r14.0<0;1,0>:ud   r9.0<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$14.src}
(W)     mov (1|M0)               r12.0<2>:f    r10.0<0;1,0>:f                   {Compacted,I@2}
(W)     add (1|M0)               r12.1<2>:ud   r11.0<0;1,0>:ud   r4.5<0;1,0>:ud   {I@1}
// Load order[expert * capacity + base + i]: token-slot id i of the tile.
(W)     send.ugm (1|M0)          r73      r12     null:0  0x0            0x02108580           {A@1,$0} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(~f0.1) goto (8|M0)                          L4072                  L4072                
L4040:
(W)     mov (1|M0)               r4.0<1>:d     -1:w                              
        goto (8|M0)                          L4072                  L4448                
L4072:
        join (8|M0)                          L4448                                
L4088:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r2.0<1>:f     r5.4<0;1,0>:ud                   {Compacted,A@1}
(W)     mov (1|M0)               r3.4<1>:f     0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r3.3<1>:f     r2.0<0;1,0>:f                    {@2,$1}
(W)     mov (1|M0)               r3.2<1>:f     r73.0<0;1,0>:ud                  {Compacted,$0.dst}
        sync.nop                             null                             {Compacted,$1.dst}
(W)     mad (1|M0)               r5.6<1>:f     r3.3<0;0>:f       r3.4<0;0>:f       r3.3<0>:f        {F@2}
(W)     mov (1|M0)               r2.1<1>:ud    r2.0<0;1,0>:f                   
(W)     mov (1|M0)               r6.0<1>:ud    r3.2<0;1,0>:f                    {F@2}
(W)     mul (1|M0)               r5.7<1>:f     r3.2<0;1,0>:f     r5.6<0;1,0>:f    {F@1}
(W)     add (1|M0)               r3.0<1>:d     r5.4<0;1,0>:d     -r2.1<0;1,0>:d   {I@2}
(W)     add (1|M0)               r3.1<1>:d     r73.0<0;1,0>:d    -r6.0<0;1,0>:d   {Compacted,I@2}
(W)     mov (1|M0)               r7.0<1>:ud    r5.7<0;1,0>:f                    {F@1}
(W)     mov (1|M0)               r7.4<1>:f     r3.0<0;1,0>:ud                   {Compacted,I@3}
(W)     mov (1|M0)               r7.5<1>:f     r3.1<0;1,0>:ud                   {I@2}
(W)     mov (1|M0)               r7.1<1>:f     r7.0<0;1,0>:ud                   {Compacted,I@1}
(W)     mad (1|M0)               r7.2<1>:f     r3.2<0;0>:f       r7.1<0;0>:f       -r2.0<0>:f       {F@1}
(W)     mad (1|M0)               r8.0<1>:f     r7.5<0;0>:f       r7.1<0;0>:f       -r7.4<0>:f      
(W)     add (1|M0)               r9.0<1>:f     r7.2<0;1,0>:f     r8.0<0;1,0>:f    {Compacted,F@1}
(W)     mul (1|M0)               r10.0<1>:f    r5.6<0;1,0>:f     r9.0<0;1,0>:f    {Compacted,F@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r11.0<1>:ud   r10.0<0;1,0>:f                   {A@1}
(W)     add (1|M0)               r11.1<1>:d    r11.0<0;1,0>:d    r7.0<0;1,0>:d    {Compacted,I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r11.1<0;1,0>:d    r5.8<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r6.0<1>:d     r11.1<0;1,0>:d    r5.4<0;1,0>:d   
(W)     add (1|M0)               r12.0<1>:d    r73.0<0;1,0>:d    -r6.0<0;1,0>:d   {Compacted,I@1}
(W)     cmp (1|M0)    (ge)f1.0   r13.0<1>:ud   r12.0<0;1,0>:ud   r5.4<0;1,0>:ud   {I@1}
(W)     add3 (1|M0)              r4.0<1>:d     r11.0<0;0>:d      r7.0<0;0>:d       -r13.0<0>:d      {I@1}
L4448:
        join (8|M0)                          L15688                                
L4464:
(W)     mul (1|M0)               acc0.0<1>:ud  r4.0<0;1,0>:ud    r4.8<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r3.0<1>:ud    r4.0<0;1,0>:ud    r4.4<0;1,0>:ud   {AccWrEn}
(W)     sel (1|M0)    (lt)f0.0   r8.0<1>:ud    r14.1<0;1,0>:ud   0x4:uw             
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r6.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r5.6<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.7<1>:ud    r2.0<0;1,0>:ud    30:w              
(W)     shl (1|M0)               r9.0<1>:d     r8.0<0;1,0>:d     2:w               {Compacted}
        addc (8|M0)              r103.0<1>:ud  r114.0<1;1,0>:ud  r5.6<0;1,0>:ud   {AccWrEn,Compacted,I@3}
(W)     or (1|M0)                r7.0<1>:d     r6.0<0;1,0>:d     r5.7<0;1,0>:d    {Compacted,I@3}
        add3 (8|M0)              r82.0<1>:ud   acc0.0<1;0>:ud    r113.0<1;0>:ud    r7.0<0>:ud       {I@1}
(W)     addc (1|M0)              r10.0<1>:ud   r14.0<0;1,0>:ud   r9.0<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$0.src}
(W)     mov (1|M0)               r12.0<2>:f    r10.0<0;1,0>:f                   {Compacted,I@2}
(W)     add (1|M0)               r12.1<2>:ud   r11.0<0;1,0>:ud   r4.5<0;1,0>:ud   {I@1}
// Load order[expert * capacity + base + i]: token-slot id i of the tile.
(W)     send.ugm (1|M0)          r72      r12     null:0  0x0            0x02108580           {A@1,$2} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(~f0.1) goto (8|M0)                          L4712                  L4712                
L4680:
(W)     mov (1|M0)               r4.0<1>:d     -1:w                              
        goto (8|M0)                          L4712                  L5088                
L4712:
        join (8|M0)                          L5088                                
L4728:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r2.0<1>:f     r5.4<0;1,0>:ud                   {Compacted,A@1}
(W)     mov (1|M0)               r3.4<1>:f     0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r3.3<1>:f     r2.0<0;1,0>:f                    {@2,$3}
(W)     mov (1|M0)               r3.2<1>:f     r72.0<0;1,0>:ud                  {Compacted,$2.dst}
        sync.nop                             null                             {Compacted,$3.dst}
(W)     mad (1|M0)               r5.6<1>:f     r3.3<0;0>:f       r3.4<0;0>:f       r3.3<0>:f        {F@2}
(W)     mov (1|M0)               r2.1<1>:ud    r2.0<0;1,0>:f                   
(W)     mov (1|M0)               r6.0<1>:ud    r3.2<0;1,0>:f                    {F@2}
(W)     mul (1|M0)               r5.7<1>:f     r3.2<0;1,0>:f     r5.6<0;1,0>:f    {F@1}
(W)     add (1|M0)               r3.0<1>:d     r5.4<0;1,0>:d     -r2.1<0;1,0>:d   {I@2}
(W)     add (1|M0)               r3.1<1>:d     r72.0<0;1,0>:d    -r6.0<0;1,0>:d   {Compacted,I@2}
(W)     mov (1|M0)               r7.0<1>:ud    r5.7<0;1,0>:f                    {F@1}
(W)     mov (1|M0)               r7.4<1>:f     r3.0<0;1,0>:ud                   {Compacted,I@3}
(W)     mov (1|M0)               r7.5<1>:f     r3.1<0;1,0>:ud                   {I@2}
(W)     mov (1|M0)               r7.1<1>:f     r7.0<0;1,0>:ud                   {Compacted,I@1}
(W)     mad (1|M0)               r7.2<1>:f     r3.2<0;0>:f       r7.1<0;0>:f       -r2.0<0>:f       {F@1}
(W)     mad (1|M0)               r8.0<1>:f     r7.5<0;0>:f       r7.1<0;0>:f       -r7.4<0>:f      
(W)     add (1|M0)               r9.0<1>:f     r7.2<0;1,0>:f     r8.0<0;1,0>:f    {Compacted,F@1}
(W)     mul (1|M0)               r10.0<1>:f    r5.6<0;1,0>:f     r9.0<0;1,0>:f    {Compacted,F@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r11.0<1>:ud   r10.0<0;1,0>:f                   {A@1}
(W)     add (1|M0)               r11.1<1>:d    r11.0<0;1,0>:d    r7.0<0;1,0>:d    {Compacted,I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r11.1<0;1,0>:d    r5.8<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r6.0<1>:d     r11.1<0;1,0>:d    r5.4<0;1,0>:d   
(W)     add (1|M0)               r12.0<1>:d    r72.0<0;1,0>:d    -r6.0<0;1,0>:d   {Compacted,I@1}
(W)     cmp (1|M0)    (ge)f0.0   r13.0<1>:ud   r12.0<0;1,0>:ud   r5.4<0;1,0>:ud   {I@1}
(W)     add3 (1|M0)              r4.0<1>:d     r11.0<0;0>:d      r7.0<0;0>:d       -r13.0<0>:d      {I@1}
L5088:
        join (8|M0)                          L15688                                
L5104:
(W)     mul (1|M0)               acc0.0<1>:ud  r4.0<0;1,0>:ud    r4.8<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r3.0<1>:ud    r4.0<0;1,0>:ud    r4.4<0;1,0>:ud   {AccWrEn}
(W)     sel (1|M0)    (lt)f0.0   r8.0<1>:ud    r14.1<0;1,0>:ud   0x5:uw             
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r6.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r5.6<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.7<1>:ud    r2.0<0;1,0>:ud    30:w              
(W)     shl (1|M0)               r9.0<1>:d     r8.0<0;1,0>:d     2:w               {Compacted}
        addc (8|M0)              r100.0<1>:ud  r114.0<1;1,0>:ud  r5.6<0;1,0>:ud   {AccWrEn,Compacted,I@3}
(W)     or (1|M0)                r7.0<1>:d     r6.0<0;1,0>:d     r5.7<0;1,0>:d    {Compacted,I@3}
        add3 (8|M0)              r81.0<1>:ud   acc0.0<1;0>:ud    r113.0<1;0>:ud    r7.0<0>:ud       {I@1}
(W)     addc (1|M0)              r10.0<1>:ud   r14.0<0;1,0>:ud   r9.0<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$2.src}
(W)     mov (1|M0)               r12.0<2>:f    r10.0<0;1,0>:f                   {Compacted,I@2}
(W)     add (1|M0)               r12.1<2>:ud   r11.0<0;1,0>:ud   r4.5<0;1,0>:ud   {I@1}
// Load order[expert * capacity + base + i]: token-slot id i of the tile.
(W)     send.ugm (1|M0)          r71      r12     null:0  0x0            0x02108580           {A@1,$4} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(~f0.1) goto (8|M0)                          L5352                  L5352                
L5320:
(W)     mov (1|M0)               r4.0<1>:d     -1:w                              
        goto (8|M0)                          L5352                  L5728                
L5352:
        join (8|M0)                          L5728                                
L5368:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r2.0<1>:f     r5.4<0;1,0>:ud                   {Compacted,A@1}
(W)     mov (1|M0)               r3.4<1>:f     0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r3.3<1>:f     r2.0<0;1,0>:f                    {@2,$5}
(W)     mov (1|M0)               r3.2<1>:f     r71.0<0;1,0>:ud                  {Compacted,$4.dst}
        sync.nop                             null                             {Compacted,$5.dst}
(W)     mad (1|M0)               r5.6<1>:f     r3.3<0;0>:f       r3.4<0;0>:f       r3.3<0>:f        {F@2}
(W)     mov (1|M0)               r2.1<1>:ud    r2.0<0;1,0>:f                   
(W)     mov (1|M0)               r6.0<1>:ud    r3.2<0;1,0>:f                    {F@2}
(W)     mul (1|M0)               r5.7<1>:f     r3.2<0;1,0>:f     r5.6<0;1,0>:f    {F@1}
(W)     add (1|M0)               r3.0<1>:d     r5.4<0;1,0>:d     -r2.1<0;1,0>:d   {I@2}
(W)     add (1|M0)               r3.1<1>:d     r71.0<0;1,0>:d    -r6.0<0;1,0>:d   {Compacted,I@2}
(W)     mov (1|M0)               r7.0<1>:ud    r5.7<0;1,0>:f                    {F@1}
(W)     mov (1|M0)               r7.4<1>:f     r3.0<0;1,0>:ud                   {Compacted,I@3}
(W)     mov (1|M0)               r7.5<1>:f     r3.1<0;1,0>:ud                   {I@2}
(W)     mov (1|M0)               r7.1<1>:f     r7.0<0;1,0>:ud                   {Compacted,I@1}
(W)     mad (1|M0)               r7.2<1>:f     r3.2<0;0>:f       r7.1<0;0>:f       -r2.0<0>:f       {F@1}
(W)     mad (1|M0)               r8.0<1>:f     r7.5<0;0>:f       r7.1<0;0>:f       -r7.4<0>:f      
(W)     add (1|M0)               r9.0<1>:f     r7.2<0;1,0>:f     r8.0<0;1,0>:f    {Compacted,F@1}
(W)     mul (1|M0)               r10.0<1>:f    r5.6<0;1,0>:f     r9.0<0;1,0>:f    {Compacted,F@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r11.0<1>:ud   r10.0<0;1,0>:f                   {A@1}
(W)     add (1|M0)               r11.1<1>:d    r11.0<0;1,0>:d    r7.0<0;1,0>:d    {Compacted,I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r11.1<0;1,0>:d    r5.8<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r6.0<1>:d     r11.1<0;1,0>:d    r5.4<0;1,0>:d   
(W)     add (1|M0)               r12.0<1>:d    r71.0<0;1,0>:d    -r6.0<0;1,0>:d   {Compacted,I@1}
(W)     cmp (1|M0)    (ge)f1.1   r13.0<1>:ud   r12.0<0;1,0>:ud   r5.4<0;1,0>:ud   {I@1}
(W)     add3 (1|M0)              r4.0<1>:d     r11.0<0;0>:d      r7.0<0;0>:d       -r13.0<0>:d      {I@1}
L5728:
        join (8|M0)                          L15688                                
L5744:
(W)     mul (1|M0)               acc0.0<1>:ud  r4.0<0;1,0>:ud    r4.8<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r3.0<1>:ud    r4.0<0;1,0>:ud    r4.4<0;1,0>:ud   {AccWrEn}
(W)     sel (1|M0)    (lt)f0.0   r8.0<1>:ud    r14.1<0;1,0>:ud   0x6:uw             
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r6.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r5.6<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.7<1>:ud    r2.0<0;1,0>:ud    30:w              
(W)     shl (1|M0)               r9.0<1>:d     r8.0<0;1,0>:d     2:w               {Compacted}
        addc (8|M0)              r97.0<1>:ud   r114.0<1;1,0>:ud  r5.6<0;1,0>:ud   {AccWrEn,Compacted,I@3}
(W)     or (1|M0)                r7.0<1>:d     r6.0<0;1,0>:d     r5.7<0;1,0>:d    {Compacted,I@3}
        add3 (8|M0)              r80.0<1>:ud   acc0.0<1;0>:ud    r113.0<1;0>:ud    r7.0<0>:ud       {I@1}
(W)     addc (1|M0)              r10.0<1>:ud   r14.0<0;1,0>:ud   r9.0<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$4.src}
(W)     mov (1|M0)               r12.0<2>:f    r10.0<0;1,0>:f                   {Compacted,I@2}
(W)     add (1|M0)               r12.1<2>:ud   r11.0<0;1,0>:ud   r4.5<0;1,0>:ud   {I@1}
// Load order[expert * capacity + base + i]: token-slot id i of the tile.
(W)     send.ugm (1|M0)          r70      r12     null:0  0x0            0x02108580           {A@1,$6} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(~f0.1) goto (8|M0)                          L5992                  L5992                
L5960:
(W)     mov (1|M0)               r4.0<1>:d     -1:w                              
        goto (8|M0)                          L5992                  L6368                
L5992:
        join (8|M0)                          L6368                                
L6008:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r2.0<1>:f     r5.4<0;1,0>:ud                   {Compacted,A@1}
(W)     mov (1|M0)               r3.4<1>:f     0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r3.3<1>:f     r2.0<0;1,0>:f                    {@2,$7}
(W)     mov (1|M0)               r3.2<1>:f     r70.0<0;1,0>:ud                  {Compacted,$6.dst}
        sync.nop                             null                             {Compacted,$7.dst}
(W)     mad (1|M0)               r5.6<1>:f     r3.3<0;0>:f       r3.4<0;0>:f       r3.3<0>:f        {F@2}
(W)     mov (1|M0)               r2.1<1>:ud    r2.0<0;1,0>:f                   
(W)     mov (1|M0)               r6.0<1>:ud    r3.2<0;1,0>:f                    {F@2}
(W)     mul (1|M0)               r5.7<1>:f     r3.2<0;1,0>:f     r5.6<0;1,0>:f    {F@1}
(W)     add (1|M0)               r3.0<1>:d     r5.4<0;1,0>:d     -r2.1<0;1,0>:d   {I@2}
(W)     add (1|M0)               r3.1<1>:d     r70.0<0;1,0>:d    -r6.0<0;1,0>:d   {Compacted,I@2}
(W)     mov (1|M0)               r7.0<1>:ud    r5.7<0;1,0>:f                    {F@1}
(W)     mov (1|M0)               r7.4<1>:f     r3.0<0;1,0>:ud                   {Compacted,I@3}
(W)     mov (1|M0)               r7.5<1>:f     r3.1<0;1,0>:ud                   {I@2}
(W)     mov (1|M0)               r7.1<1>:f     r7.0<0;1,0>:ud                   {Compacted,I@1}
(W)     mad (1|M0)               r7.2<1>:f     r3.2<0;0>:f       r7.1<0;0>:f       -r2.0<0>:f       {F@1}
(W)     mad (1|M0)               r8.0<1>:f     r7.5<0;0>:f       r7.1<0;0>:f       -r7.4<0>:f      
(W)     add (1|M0)               r9.0<1>:f     r7.2<0;1,0>:f     r8.0<0;1,0>:f    {Compacted,F@1}
(W)     mul (1|M0)               r10.0<1>:f    r5.6<0;1,0>:f     r9.0<0;1,0>:f    {Compacted,F@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r11.0<1>:ud   r10.0<0;1,0>:f                   {A@1}
(W)     add (1|M0)               r11.1<1>:d    r11.0<0;1,0>:d    r7.0<0;1,0>:d    {Compacted,I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r11.1<0;1,0>:d    r5.8<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r6.0<1>:d     r11.1<0;1,0>:d    r5.4<0;1,0>:d   
(W)     add (1|M0)               r12.0<1>:d    r70.0<0;1,0>:d    -r6.0<0;1,0>:d   {Compacted,I@1}
(W)     cmp (1|M0)    (ge)f1.0   r13.0<1>:ud   r12.0<0;1,0>:ud   r5.4<0;1,0>:ud   {I@1}
(W)     add3 (1|M0)              r4.0<1>:d     r11.0<0;0>:d      r7.0<0;0>:d       -r13.0<0>:d      {I@1}
L6368:
        join (8|M0)                          L15688                                
L6384:
(W)     mul (1|M0)               acc0.0<1>:ud  r4.0<0;1,0>:ud    r4.8<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r3.0<1>:ud    r4.0<0;1,0>:ud    r4.4<0;1,0>:ud   {AccWrEn}
(W)     sel (1|M0)    (lt)f0.0   r8.0<1>:ud    r14.1<0;1,0>:ud   0x7:uw             
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r6.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r5.6<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.7<1>:ud    r2.0<0;1,0>:ud    30:w              
(W)     shl (1|M0)               r9.0<1>:d     r8.0<0;1,0>:d     2:w               {Compacted}
        addc (8|M0)              r94.0<1>:ud   r114.0<1;1,0>:ud  r5.6<0;1,0>:ud   {AccWrEn,Compacted,I@3}
(W)     or (1|M0)                r7.0<1>:d     r6.0<0;1,0>:d     r5.7<0;1,0>:d    {Compacted,I@3}
        add3 (8|M0)              r79.0<1>:ud   acc0.0<1;0>:ud    r113.0<1;0>:ud    r7.0<0>:ud       {I@1}
(W)     addc (1|M0)              r10.0<1>:ud   r14.0<0;1,0>:ud   r9.0<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$6.src}
(W)     mov (1|M0)               r12.0<2>:f    r10.0<0;1,0>:f                   {Compacted,I@2}
(W)     add (1|M0)               r12.1<2>:ud   r11.0<0;1,0>:ud   r4.5<0;1,0>:ud   {I@1}
// Load order[expert * capacity + base + i]: token-slot id i of the tile.
(W)     send.ugm (1|M0)          r4       r12     null:0  0x0            0x02108580           {A@1,$8} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(~f0.1) goto (8|M0)                          L6632                  L6632                
L6600:
(W)     mov (1|M0)               r4.1<1>:d     -1:w                               {$8.dst}
        goto (8|M0)                          L6632                  L7008                
L6632:
        join (8|M0)                          L7008                                
L6648:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r2.0<1>:f     r5.4<0;1,0>:ud                   {Compacted,A@1}
(W)     mov (1|M0)               r3.4<1>:f     0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r3.3<1>:f     r2.0<0;1,0>:f                    {@2,$9}
(W)     mov (1|M0)               r3.2<1>:f     r4.0<0;1,0>:ud                   {Compacted,$8.dst}
        sync.nop                             null                             {Compacted,$9.dst}
(W)     mad (1|M0)               r5.6<1>:f     r3.3<0;0>:f       r3.4<0;0>:f       r3.3<0>:f        {F@2}
(W)     mov (1|M0)               r2.1<1>:ud    r2.0<0;1,0>:f                   
(W)     mov (1|M0)               r6.0<1>:ud    r3.2<0;1,0>:f                    {F@2}
(W)     mul (1|M0)               r5.7<1>:f     r3.2<0;1,0>:f     r5.6<0;1,0>:f    {F@1}
(W)     add (1|M0)               r3.0<1>:d     r5.4<0;1,0>:d     -r2.1<0;1,0>:d   {I@2}
(W)     add (1|M0)               r3.1<1>:d     r4.0<0;1,0>:d     -r6.0<0;1,0>:d   {Compacted,I@2}
(W)     mov (1|M0)               r7.0<1>:ud    r5.7<0;1,0>:f                    {F@1}
(W)     mov (1|M0)               r7.4<1>:f     r3.0<0;1,0>:ud                   {Compacted,I@3}
(W)     mov (1|M0)               r7.5<1>:f     r3.1<0;1,0>:ud                   {I@2}
(W)     mov (1|M0)               r7.1<1>:f     r7.0<0;1,0>:ud                   {Compacted,I@1}
(W)     mad (1|M0)               r7.2<1>:f     r3.2<0;0>:f       r7.1<0;0>:f       -r2.0<0>:f       {F@1}
(W)     mad (1|M0)               r8.0<1>:f     r7.5<0;0>:f       r7.1<0;0>:f       -r7.4<0>:f      
(W)     add (1|M0)               r9.0<1>:f     r7.2<0;1,0>:f     r8.0<0;1,0>:f    {Compacted,F@1}
(W)     mul (1|M0)               r10.0<1>:f    r5.6<0;1,0>:f     r9.0<0;1,0>:f    {Compacted,F@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r11.0<1>:ud   r10.0<0;1,0>:f                   {A@1}
(W)     add (1|M0)               r11.1<1>:d    r11.0<0;1,0>:d    r7.0<0;1,0>:d    {Compacted,I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r11.1<0;1,0>:d    r5.8<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r6.0<1>:d     r11.1<0;1,0>:d    r5.4<0;1,0>:d   
(W)     add (1|M0)               r12.0<1>:d    r4.0<0;1,0>:d     -r6.0<0;1,0>:d   {Compacted,I@1}
(W)     cmp (1|M0)    (ge)f0.1   r13.0<1>:ud   r12.0<0;1,0>:ud   r5.4<0;1,0>:ud   {I@1}
(W)     add3 (1|M0)              r4.1<1>:d     r11.0<0;0>:d      r7.0<0;0>:d       -r13.0<0>:d      {I@1}
L7008:
        join (8|M0)                          L15688                                
L7024:
(W)     mul (1|M0)               acc0.0<1>:ud  r4.1<0;1,0>:ud    r4.8<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r3.0<1>:ud    r4.1<0;1,0>:ud    r4.4<0;1,0>:ud   {AccWrEn}
(W)     shr (1|M0)               r4.1<1>:ud    r5.2<0;1,0>:ud    5:w               {$8.dst}
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r6.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r4.1<0;1,0>:d     0:w               {I@3}
(W)     shl (1|M0)               r5.6<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shr (1|M0)               r5.7<1>:ud    r2.0<0;1,0>:ud    30:w              
        addc (8|M0)              r96.0<1>:ud   r114.0<1;1,0>:ud  r5.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r7.0<1>:d     r6.0<0;1,0>:d     r5.7<0;1,0>:d    {Compacted,I@2}
        add3 (8|M0)              r95.0<1>:ud   acc0.0<1;0>:ud    r113.0<1;0>:ud    r7.0<0>:ud       {I@1}
(~f1.1) goto (8|M0)                          L7384                  L7384                
L7176:
        mov (8|M0)               r44.0<1>:ud   0x0:ud                             
        mov (8|M0)               r45.0<1>:ud   0x0:ud                             
        mov (8|M0)               r46.0<1>:ud   0x0:ud                             
        mov (8|M0)               r47.0<1>:ud   0x0:ud                             
        mov (8|M0)               r48.0<1>:ud   0x0:ud                             
        mov (8|M0)               r49.0<1>:ud   0x0:ud                             
        mov (8|M0)               r50.0<1>:ud   0x0:ud                             
        mov (8|M0)               r51.0<1>:ud   0x0:ud                             
        mov (8|M0)               r93.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r92.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r91.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r90.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r89.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r88.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r87.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r86.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L7384                  L12472                
L7384:
        join (8|M0)                          L12472                                
L7400:
(W)     mul (1|M0)               acc0.0<1>:ud  r69.5<0;1,0>:ud   r5.6<0;1,0>:uw  
(W)     mach (1|M0)              r7.0<1>:ud    r69.5<0;1,0>:ud   r5.3<0;1,0>:ud   {AccWrEn}
(W)     shr (1|M0)               r2.0<1>:ud    r5.2<0;1,0>:ud    8:w              
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     136:w               {Compacted,I@2}
(W)     addc (1|M0)              r8.0<1>:ud    r6.0<0;1,0>:ud    r69.0<0;1,0>:ud  {AccWrEn,I@2}
(W)     or (1|M0)                r5.6<1>:d     r69.0<0;1,0>:d    8:w               {Compacted}
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r10.0<1>:ud   r8.0<0;1,0>:ud    r127.0<1;1,0>:ud {AccWrEn,Compacted,I@3}
(W)     add (1|M0)               r3.1<1>:ud    r9.0<0;1,0>:ud    r7.0<0;1,0>:ud   {Compacted,I@2}
(W)     mov (1|M0)               r4.4<1>:d     r4.2<0;1,0>:d                   
        add (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud  r3.1<0;1,0>:ud   {I@2}
        mul (8|M0)               acc0.0<1>:ud  r10.0<1;1,0>:ud   r3.0<0;1,0>:uw  
        mach (8|M0)              r13.0<1>:ud   r10.0<1;1,0>:ud   r3.0<0;1,0>:ud   {AccWrEn,Compacted}
(W)     mov (1|M0)               r5.5<1>:d     r4.3<0;1,0>:d                   
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$8.src}
(W)     mul (8|M0)               acc0.0<1>:d   r3.0<0;1,0>:ud    r11.0<2;1,0>:uw  {I@5}
        mach (8|M0)              r2.0<1>:d     r3.0<0;1,0>:ud    r11.0<1;1,0>:d  
        addc (8|M0)              r6.0<1>:ud    r10.0<1;1,0>:ud   0x8:ud              {AccWrEn,Compacted}
(W)     mov (1|M0)               r5.4<1>:d     15:w                              
        add (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud  r11.0<1;1,0>:ud 
        mul (8|M0)               acc0.0<1>:ud  r6.0<1;1,0>:ud    r3.0<0;1,0>:uw   {I@3}
        mach (8|M0)              r9.0<1>:ud    r6.0<1;1,0>:ud    r3.0<0;1,0>:ud   {AccWrEn,Compacted}
        mov (8|M0)               r44.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r3.0<0;1,0>:ud    r7.0<2;1,0>:uw   {I@4}
        mach (8|M0)              r14.0<1>:d    r3.0<0;1,0>:ud    r7.0<1;1,0>:d   
        mov (8|M0)               r45.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r46.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r47.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r48.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r49.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r50.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r51.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r93.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r92.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r91.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r90.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r89.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r88.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r87.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r86.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r4.7<1>:d     0:w                              
(W)     mov (1|M0)               r5.2<1>:f     0xF0F0F0F:f                              
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r5.6<0;1,0>:ud    r5.3<0;1,0>:ud  
        mov (8|M0)               r99.0<1>:f    r12.0<1;1,0>:f                   {Compacted}
        add (8|M0)               r98.0<1>:d    r13.0<1;1,0>:d    r2.0<1;1,0>:d    {Compacted}
        mov (8|M0)               r102.0<1>:f   r8.0<1;1,0>:f                    {Compacted,I@6}
        add (8|M0)               r101.0<1>:d   r9.0<1;1,0>:d     r14.0<1;1,0>:d   {Compacted,I@4}
// Loop over k / 32 steps: 8 tokens' 32 FP16 activations (A), then per column tile its block's 32 weights.
L7936:
        addc (8|M0)              r20.0<1>:ud   r107.0<1;1,0>:ud  0x20:ud              {AccWrEn,Compacted}
        mov (8|M0)               r2.0<2>:d     r107.0<1;1,0>:d                 
        mov (8|M0)               r21.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r24.0<1>:ud   r106.0<1;1,0>:ud  0x20:ud              {AccWrEn,Compacted}
        mov (8|M0)               r2.1<2>:d     r85.0<1;1,0>:d                  
        mov (8|M0)               r25.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r122.0<1>:ud  r107.0<1;1,0>:ud  0x40:ud              {AccWrEn,Compacted}
        add (8|M0)               r22.1<2>:ud   r21.0<1;1,0>:ud   r85.0<1;1,0>:ud  {Compacted,I@5}
        add (8|M0)               r85.0<1>:ud   acc0.0<1;1,0>:ud  r85.0<1;1,0>:ud 
        addc (8|M0)              r121.0<1>:ud  r106.0<1;1,0>:ud  0x40:ud              {AccWrEn,Compacted}
// Load one activation dword (two FP16 values) of one of the 8 tokens.
        send.ugm (8|M0)          r60      r2      null:0  0x0            0x04100580           {A@6,$11} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r6.0<2>:d     r106.0<1;1,0>:d                 
        add (8|M0)               r26.1<2>:ud   r25.0<1;1,0>:ud   r84.0<1;1,0>:ud  {Compacted,I@6}
        mov (8|M0)               r6.1<2>:d     r84.0<1;1,0>:d                  
        add (8|M0)               r84.0<1>:ud   acc0.0<1;1,0>:ud  r84.0<1;1,0>:ud 
        addc (8|M0)              r2.0<1>:ud    r105.0<1;1,0>:ud  0x20:ud              {AccWrEn,Compacted,$11.src}
        mov (8|M0)               r22.0<2>:d    r20.0<1;1,0>:d                  
        mov (8|M0)               r3.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r20.0<1>:ud   r103.0<1;1,0>:ud  0x20:ud              {AccWrEn,Compacted}
// Load one activation dword (two FP16 values) of one of the 8 tokens.
        send.ugm (8|M0)          r61      r6      null:0  0x0            0x04100580           {A@6,$13} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r21.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r120.0<1>:ud  r105.0<1;1,0>:ud  0x40:ud              {AccWrEn,Compacted}
        mov (8|M0)               r8.0<2>:d     r105.0<1;1,0>:d                  {F@1}
        sync.nop                             null                             {Compacted,$13.src}
        add (8|M0)               r6.1<2>:ud    r3.0<1;1,0>:ud    r83.0<1;1,0>:ud  {Compacted,I@5}
        mov (8|M0)               r8.1<2>:d     r83.0<1;1,0>:d                  
        add (8|M0)               r83.0<1>:ud   acc0.0<1;1,0>:ud  r83.0<1;1,0>:ud 
        addc (8|M0)              r119.0<1>:ud  r103.0<1;1,0>:ud  0x40:ud              {AccWrEn,Compacted}
// Load one activation dword (two FP16 values) of one of the 8 tokens.
        send.ugm (8|M0)          r52      r22     null:0  0x0            0x04100580           {$15} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r10.0<2>:d    r103.0<1;1,0>:d                 
        mov (8|M0)               r6.0<2>:d     r2.0<1;1,0>:d                   
        sync.nop                             null                             {Compacted,$15.src}
        add (8|M0)               r22.1<2>:ud   r21.0<1;1,0>:ud   r82.0<1;1,0>:ud  {Compacted,I@7}
        mov (8|M0)               r10.1<2>:d    r82.0<1;1,0>:d                  
        add (8|M0)               r82.0<1>:ud   acc0.0<1;1,0>:ud  r82.0<1;1,0>:ud 
        addc (8|M0)              r2.0<1>:ud    r100.0<1;1,0>:ud  0x20:ud              {AccWrEn,Compacted}
// Load one activation dword (two FP16 values) of one of the 8 tokens.
        send.ugm (8|M0)          r62      r8      null:0  0x0            0x04100580           {A@7,$1} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r3.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r8.0<1>:ud    r97.0<1;1,0>:ud   0x20:ud              {AccWrEn,Compacted,$1.src}
// Load one activation dword (two FP16 values) of one of the 8 tokens.
        send.ugm (8|M0)          r54      r6      null:0  0x0            0x04100580           {A@7,$3} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r118.0<1>:ud  r100.0<1;1,0>:ud  0x40:ud              {AccWrEn,Compacted}
        mov (8|M0)               r12.0<2>:d    r100.0<1;1,0>:d                 
        sync.nop                             null                             {Compacted,$3.src}
        add (8|M0)               r6.1<2>:ud    r3.0<1;1,0>:ud    r81.0<1;1,0>:ud  {Compacted,I@5}
        mov (8|M0)               r12.1<2>:d    r81.0<1;1,0>:d                  
        add (8|M0)               r81.0<1>:ud   acc0.0<1;1,0>:ud  r81.0<1;1,0>:ud 
        addc (8|M0)              r117.0<1>:ud  r97.0<1;1,0>:ud   0x40:ud              {AccWrEn,Compacted}
// Load one activation dword (two FP16 values) of one of the 8 tokens.
        send.ugm (8|M0)          r63      r10     null:0  0x0            0x04100580           {$5} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r14.0<2>:d    r97.0<1;1,0>:d                  
        mov (8|M0)               r6.0<2>:d     r2.0<1;1,0>:d                   
        sync.nop                             null                             {Compacted,$5.src}
        add (8|M0)               r10.1<2>:ud   r9.0<1;1,0>:ud    r80.0<1;1,0>:ud  {Compacted,I@7}
        mov (8|M0)               r14.1<2>:d    r80.0<1;1,0>:d                  
        add (8|M0)               r80.0<1>:ud   acc0.0<1;1,0>:ud  r80.0<1;1,0>:ud 
        addc (8|M0)              r2.0<1>:ud    r94.0<1;1,0>:ud   0x20:ud              {AccWrEn,Compacted}
        mov (8|M0)               r10.0<2>:d    r8.0<1;1,0>:d                   
        mov (8|M0)               r3.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r8.0<1>:ud    r96.0<1;1,0>:ud   0x20:ud              {AccWrEn,Compacted}
// Load one activation dword (two FP16 values) of one of the 8 tokens.
        send.ugm (8|M0)          r56      r6      null:0  0x0            0x04100580           {A@7,$7} // wr:2+0, rd:1; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$7.src}
        add (8|M0)               r6.1<2>:ud    r3.0<1;1,0>:ud    r79.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r6.0<2>:d     r2.0<1;1,0>:d                   
        addc (8|M0)              r116.0<1>:ud  r94.0<1;1,0>:ud   0x40:ud              {AccWrEn,Compacted}
(W)     shr (1|M0)               r2.0<1>:ud    r4.7<0;1,0>:ud    3:w              
        mov (8|M0)               r16.0<2>:d    r94.0<1;1,0>:d                  
        mov (8|M0)               r16.1<2>:d    r79.0<1;1,0>:d                  
(W)     mul (1|M0)               r3.1<1>:d     r2.0<0;1,0>:d     136:w               {Compacted,I@3}
        add (8|M0)               r79.0<1>:ud   acc0.0<1;1,0>:ud  r79.0<1;1,0>:ud 
        addc (8|M0)              r115.0<1>:ud  r96.0<1;1,0>:ud   0x40:ud              {AccWrEn,Compacted}
// Load one activation dword (two FP16 values) of one of the 8 tokens.
        send.ugm (8|M0)          r57      r10     null:0  0x0            0x04100580           {$9} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r18.0<2>:d    r96.0<1;1,0>:d                  
        add (8|M0)               r10.1<2>:ud   r9.0<1;1,0>:ud    r95.0<1;1,0>:ud  {Compacted,$9.src}
        mov (8|M0)               r18.1<2>:d    r95.0<1;1,0>:d                  
        add (8|M0)               r95.0<1>:ud   acc0.0<1;1,0>:ud  r95.0<1;1,0>:ud 
(W)     addc (1|M0)              r104.0<1>:ud  r4.4<0;1,0>:ud    r3.1<0;1,0>:ud   {AccWrEn,I@7}
// Load one activation dword (two FP16 values) of one of the 8 tokens.
        send.ugm (8|M0)          r58      r6      null:0  0x0            0x04100580           {$10} // wr:2+0, rd:1; load.ugm.d32.a64
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$10.src}
        addc (8|M0)              r7.0<1>:ud    r104.0<0;1,0>:ud  r99.0<1;1,0>:ud  {AccWrEn,Compacted,I@2}
(W)     add (1|M0)               r4.6<1>:ud    r6.0<0;1,0>:ud    r5.5<0;1,0>:ud   {I@2}
        mov (8|M0)               r10.0<2>:d    r8.0<1;1,0>:d                   
        add3 (8|M0)              r8.0<1>:ud    acc0.0<1;0>:ud    r4.6<0;0>:ud      r98.0<1>:ud      {I@2}
        addc (8|M0)              r2.0<1>:ud    r7.0<1;1,0>:ud    0x2:ud              {AccWrEn,Compacted}
// Load one activation dword (two FP16 values) of one of the 8 tokens.
        send.ugm (8|M0)          r64      r12     null:0  0x0            0x04100580           {$12} // wr:2+0, rd:1; load.ugm.d32.a64
(W)     and (1|M0)               r3.0<1>:d     r4.7<0;1,0>:d     7:w               {Compacted}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$12.src}
        addc (8|M0)              r13.0<1>:ud   r7.0<1;1,0>:ud    0x4:ud              {AccWrEn,Compacted}
// Load one activation dword (two FP16 values) of one of the 8 tokens.
        send.ugm (8|M0)          r67      r18     null:0  0x0            0x04100580           {$14} // wr:2+0, rd:1; load.ugm.d32.a64
// Load one activation dword (two FP16 values) of one of the 8 tokens.
        send.ugm (8|M0)          r59      r10     null:0  0x0            0x04100580           {A@6,$0} // wr:2+0, rd:1; load.ugm.d32.a64
(W)     shl (1|M0)               r4.5<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r4.3<1>:d     r3.0<0;1,0>:d     1:w               {Compacted}
(W)     shl (1|M0)               r4.2<1>:d     r3.0<0;1,0>:d     4:w               {Compacted}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                    {$0.src}
        mov (8|M0)               r3.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r10.1<2>:d    r8.0<1;1,0>:d                   
        addc (8|M0)              r19.0<1>:ud   r7.0<1;1,0>:ud    0x8:ud              {AccWrEn,Compacted,$14.src}
// Load d (half) of the tile's block.
        send.ugm (8|M0)          r9       r10     null:0  0x0            0x04100B80           {A@2,$2} // wr:2+0, rd:1; load.ugm.d16u32.a64
        mov (8|M0)               r22.0<2>:d    r20.0<1;1,0>:d                  
        add (8|M0)               r20.0<1>:ud   acc0.0<1;1,0>:ud  r8.0<1;1,0>:ud  
        sync.nop                             null                             {Compacted,$2.src}
        addc (8|M0)              r10.0<1>:ud   r19.0<1;1,0>:ud   r4.2<0;1,0>:ud   {AccWrEn,Compacted,I@3}
// Load one activation dword (two FP16 values) of one of the 8 tokens.
        send.ugm (8|M0)          r55      r22     null:0  0x0            0x04100580           {A@3,$4} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r26.0<2>:d    r24.0<1;1,0>:d                  
        sync.nop                             null                             {Compacted,$4.src}
        add (8|M0)               r22.1<2>:ud   r11.0<1;1,0>:ud   r20.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M0)               r22.0<2>:d    r10.0<1;1,0>:d                  
// Load one activation dword (two FP16 values) of one of the 8 tokens.
        send.ugm (8|M0)          r53      r26     null:0  0x0            0x04100580           {A@3,$6} // wr:2+0, rd:1; load.ugm.d32.a64
// Load the sub-block's 16 nibble bytes (4 dwords per lane).
        send.ugm (8|M0)          r24      r22     null:0  0x0            0x04403580           {A@1,$8} // wr:2+0, rd:4; load.ugm.d32x4.a64
// Load one activation dword (two FP16 values) of one of the 8 tokens.
        send.ugm (8|M0)          r65      r14     null:0  0x0            0x04100580           {$11} // wr:2+0, rd:1; load.ugm.d32.a64
// Load one activation dword (two FP16 values) of one of the 8 tokens.
        send.ugm (8|M0)          r66      r16     null:0  0x0            0x04100580           {$13} // wr:2+0, rd:1; load.ugm.d32.a64
        add (8|M0)               r14.1<2>:ud   r12.0<1;1,0>:ud   r8.0<1;1,0>:ud   {Compacted,$11.src}
        mov (8|M0)               r14.0<2>:d    r2.0<1;1,0>:d                   
        add (8|M0)               r16.1<2>:ud   r3.0<1;1,0>:ud    r8.0<1;1,0>:ud   {Compacted,$13.src}
// Load the 16 high scale bits.
        send.ugm (8|M0)          r6       r14     null:0  0x0            0x04100B80           {A@2,$15} // wr:2+0, rd:1; load.ugm.d16u32.a64
        mov (8|M0)               r16.0<2>:d    r13.0<1;1,0>:d                  
// Load the 4 bytes of low scale nibbles.
        send.ugm (8|M0)          r18      r16     null:0  0x0            0x04100580           {A@1,$1} // wr:2+0, rd:1; load.ugm.d32.a64
        shr (8|M0)               r12.0<1>:ud   r24.0<1;1,0>:ud   4:w               {$8.dst}
        and (8|M0)               r2.0<1>:d     r24.0<1;1,0>:d    252645135:d              
        sync.nop                             null                             {Compacted,$15.src}
        and (8|M0)               r14.0<1>:d    r12.0<1;1,0>:d    252645135:d               {I@2}
        shr (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    4:w               {I@2}
        shr (8|M0)               acc2.0<1>:ud  r14.0<1;1,0>:ud   4:w               {I@2}
        bfn.0xEA (8|M0)          r2.0<1>:ud    acc0.0<1;0>:ud    r24.0<1;0>:ud     r5.2<0>:ud       // s0|s1&s2
        bfn.0xEA (8|M0)          r3.0<1>:ud    acc2.0<1;0>:ud    r12.0<1;0>:ud     r5.2<0>:ud       // s0|s1&s2
        shr (8|M0)               r12.0<1>:ud   r25.0<1;1,0>:ud   4:w              
        shl (8|M0)               r7.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@3}
        shr (8|M0)               r2.0<1>:ud    r2.0<1;1,0>:ud    14:w              
        and (8|M0)               r13.0<1>:d    r12.0<1;1,0>:d    252645135:d               {I@3}
        and (8|M0)               r11.0<1>:d    r25.0<1;1,0>:d    252645135:d              
        shl (8|M0)               r8.0<1>:d     r3.0<1;1,0>:d     2:w               {Compacted}
        shr (8|M0)               r10.0<1>:ud   r3.0<1;1,0>:ud    14:w              
        and (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     1020:w               {Compacted,I@5}
        shr (8|M0)               acc0.0<1>:ud  r13.0<1;1,0>:ud   4:w               {I@5}
// SLM gather pairs[two nibbles]: one dword of B (two FP16 weights).
        send.slm (8|M0)          r29      r2      null:0  0x0            0x02100500           {A@2,$3} // wr:1+0, rd:1; load.slm.d32.a32
        shr (8|M0)               acc2.0<1>:ud  r11.0<1;1,0>:ud   4:w              
        and (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     1020:w               {Compacted}
        and (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    1020:w               {Compacted}
        bfn.0xEA (8|M0)          r2.0<1>:ud    acc0.0<1;0>:ud    r12.0<1;0>:ud     r5.2<0>:ud       {$3.src} // s0|s1&s2
// SLM gather pairs[two nibbles]: one dword of B (two FP16 weights).
        send.slm (8|M0)          r36      r8      null:0  0x0            0x02100500           {A@3,$5} // wr:1+0, rd:1; load.slm.d32.a32
// SLM gather pairs[two nibbles]: one dword of B (two FP16 weights).
        send.slm (8|M0)          r37      r10     null:0  0x0            0x02100500           {A@2,$7} // wr:1+0, rd:1; load.slm.d32.a32
        and (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     1020:w               {Compacted}
        bfn.0xEA (8|M0)          r11.0<1>:ud   acc2.0<1;0>:ud    r25.0<1;0>:ud     r5.2<0>:ud       // s0|s1&s2
        sync.nop                             null                             {Compacted,$5.src}
        shr (8|M0)               r8.0<1>:ud    r2.0<1;1,0>:ud    14:w               {I@3}
        and (8|M0)               r10.0<1>:d    r26.0<1;1,0>:d    252645135:d               {$7.src}
// SLM gather pairs[two nibbles]: one dword of B (two FP16 weights).
        send.slm (8|M0)          r28      r7      null:0  0x0            0x02100500           {A@4,$9} // wr:1+0, rd:1; load.slm.d32.a32
        and (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     1020:w               {Compacted,I@2}
        shl (8|M0)               r7.0<1>:d     r11.0<1;1,0>:d    2:w               {Compacted,$9.src}
        shr (8|M0)               acc0.0<1>:ud  r10.0<1;1,0>:ud   4:w               {I@3}
        shr (8|M0)               r11.0<1>:ud   r11.0<1;1,0>:ud   14:w              
// SLM gather pairs[two nibbles]: one dword of B (two FP16 weights).
        send.slm (8|M0)          r39      r8      null:0  0x0            0x02100500           {A@4,$10} // wr:1+0, rd:1; load.slm.d32.a32
        bfn.0xEA (8|M0)          r10.0<1>:ud   acc0.0<1;0>:ud    r26.0<1;0>:ud     r5.2<0>:ud       // s0|s1&s2
        and (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    1020:w               {Compacted,I@2}
        and (8|M0)               r8.0<1>:d     r27.0<1;1,0>:d    252645135:d               {$10.src}
// SLM gather pairs[two nibbles]: one dword of B (two FP16 weights).
        send.slm (8|M0)          r31      r11     null:0  0x0            0x02100500           {A@2,$12} // wr:1+0, rd:1; load.slm.d32.a32
        shl (8|M0)               r11.0<1>:d    r10.0<1;1,0>:d    2:w               {Compacted,$12.src}
        shr (8|M0)               acc0.0<1>:ud  r8.0<1;1,0>:ud    4:w               {I@2}
        shr (8|M0)               r12.0<1>:ud   r26.0<1;1,0>:ud   4:w              
        and (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    1020:w               {Compacted,I@3}
        bfn.0xEA (8|M0)          r8.0<1>:ud    acc0.0<1;0>:ud    r27.0<1;0>:ud     r5.2<0>:ud       // s0|s1&s2
        and (8|M0)               r13.0<1>:d    r12.0<1;1,0>:d    252645135:d               {I@3}
// SLM gather pairs[two nibbles]: one dword of B (two FP16 weights).
        send.slm (8|M0)          r32      r11     null:0  0x0            0x02100500           {A@3,$14} // wr:1+0, rd:1; load.slm.d32.a32
        shr (8|M0)               r10.0<1>:ud   r10.0<1;1,0>:ud   14:w              
        sync.nop                             null                             {Compacted,$14.src}
        shl (8|M0)               r11.0<1>:d    r8.0<1;1,0>:d     2:w               {Compacted,I@3}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    14:w              
        and (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     1020:w               {Compacted}
        shr (8|M0)               acc0.0<1>:ud  r13.0<1;1,0>:ud   4:w               {I@5}
        and (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    1020:w               {Compacted,I@5}
        and (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    1020:w               {Compacted,I@5}
        and (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     1020:w               {Compacted,I@5}
// SLM gather pairs[two nibbles]: one dword of B (two FP16 weights).
        send.slm (8|M0)          r30      r7      null:0  0x0            0x02100500           {A@5,$0} // wr:1+0, rd:1; load.slm.d32.a32
        shl (8|M0)               r3.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted}
        bfn.0xEA (8|M0)          r7.0<1>:ud    acc0.0<1;0>:ud    r12.0<1;0>:ud     r5.2<0>:ud       {$0.src} // s0|s1&s2
        shr (8|M0)               r12.0<1>:ud   r27.0<1;1,0>:ud   4:w              
// SLM gather pairs[two nibbles]: one dword of B (two FP16 weights).
        send.slm (8|M0)          r33      r10     null:0  0x0            0x02100500           {A@6,$2} // wr:1+0, rd:1; load.slm.d32.a32
// SLM gather pairs[two nibbles]: one dword of B (two FP16 weights).
        send.slm (8|M0)          r34      r11     null:0  0x0            0x02100500           {A@5,$4} // wr:1+0, rd:1; load.slm.d32.a32
// SLM gather pairs[two nibbles]: one dword of B (two FP16 weights).
        send.slm (8|M0)          r35      r8      null:0  0x0            0x02100500           {A@4,$6} // wr:1+0, rd:1; load.slm.d32.a32
        and (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     1020:w               {Compacted,I@3}
        and (8|M0)               r13.0<1>:d    r12.0<1;1,0>:d    252645135:d               {I@2}
// SLM gather pairs[two nibbles]: one dword of B (two FP16 weights).
        send.slm (8|M0)          r38      r3      null:0  0x0            0x02100500           {A@2,$8} // wr:1+0, rd:1; load.slm.d32.a32
        shl (8|M0)               r2.0<1>:d     r7.0<1;1,0>:d     2:w               {Compacted}
        shr (8|M0)               r3.0<1>:ud    r7.0<1;1,0>:ud    14:w               {$8.src}
        shr (8|M0)               acc0.0<1>:ud  r13.0<1;1,0>:ud   4:w               {I@3}
        and (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     1020:w               {Compacted,I@3}
        and (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     1020:w               {Compacted,I@3}
        bfn.0xEA (8|M0)          r10.0<1>:ud   acc0.0<1;0>:ud    r12.0<1;0>:ud     r5.2<0>:ud       {$2.src} // s0|s1&s2
// SLM gather pairs[two nibbles]: one dword of B (two FP16 weights).
        send.slm (8|M0)          r40      r2      null:0  0x0            0x02100500           {A@3,$11} // wr:1+0, rd:1; load.slm.d32.a32
// SLM gather pairs[two nibbles]: one dword of B (two FP16 weights).
        send.slm (8|M0)          r41      r3      null:0  0x0            0x02100500           {A@2,$13} // wr:1+0, rd:1; load.slm.d32.a32
        sync.allwr                           ($0,$1,$2,$4,$5,$6,$9,$11,$12,$13,$14)                
// DPAS: 8 tokens x 8 rows over the low 16 values of the sub-block.
        dpas.8x8 (8|M0)          r19:f         null:f            r28:hf            r60.0:hf         {$3}
        shl (8|M0)               r2.0<1>:d     r10.0<1;1,0>:d    2:w               {Compacted,I@1}
        shr (8|M0)               r3.0<1>:ud    r10.0<1;1,0>:ud   14:w              
        and (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     1020:w               {Compacted,I@2}
        and (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     1020:w               {Compacted,I@2}
// SLM gather pairs[two nibbles]: one dword of B (two FP16 weights).
        send.slm (8|M0)          r42      r2      null:0  0x0            0x02100500           {A@2,$15} // wr:1+0, rd:1; load.slm.d32.a32
// SLM gather pairs[two nibbles]: one dword of B (two FP16 weights).
        send.slm (8|M0)          r43      r3      null:0  0x0            0x02100500           {A@1,$1} // wr:1+0, rd:1; load.slm.d32.a32
        mov (8|M0)               r12.0<1>:d    r6.0<2;1,0>:uw                   {$15.dst}
        shr (8|M0)               acc0.0<1>:ud  r18.0<1;1,0>:ud   r4.5<0;1,0>:d    {$1.dst}
        shr (8|M0)               r12.0<1>:ud   r12.0<1;1,0>:ud   r4.3<0;1,0>:d    {I@2}
        mov (8|M0)               r11.0<1>:uw   r9.0<2;1,0>:uw                  
        shl (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    4:w               {Compacted,I@2}
        mov (8|M0)               acc2.0<1>:f   r11.0<1;1,0>:hf                  {I@2}
        sync.allwr                           ($1,$3,$8,$10,$15)                
// DPAS: the high 16 values, accumulated.
        dpas.8x8 (8|M0)          r19:f         r19:f             r36:hf            r52.0:hf         {$7}
        and (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    48:w               {Compacted,I@1}
        bfn.0xF8 (8|M0)          r12.0<1>:ud   acc0.0<1;0>:ud    r5.4<0;0>:ud      r12.0<1>:ud      {I@1} // s0&s1|s2
        add (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    -32:w               {Compacted,I@1}
        mov (8|M0)               r8.0<1>:f     r12.0<1;1,0>:d                   {Compacted,I@1}
        mul (8|M0)               acc0.0<1>:f   acc2.0<1;1,0>:f   r8.0<1;1,0>:f    {Compacted,F@1}
        mad (8|M0)               r93.0<1>:f    r93.0<1;0>:f      acc0.0<1;0>:f     r19.0<1>:f       {Compacted,$7.dst}
        mad (8|M0)               r92.0<1>:f    r92.0<1;0>:f      acc0.0<1;0>:f     r20.0<1>:f       {Compacted}
        mad (8|M0)               r91.0<1>:f    r91.0<1;0>:f      acc0.0<1;0>:f     r21.0<1>:f       {Compacted}
        mad (8|M0)               r90.0<1>:f    r90.0<1;0>:f      acc0.0<1;0>:f     r22.0<1>:f       {Compacted}
        mad (8|M0)               r89.0<1>:f    r89.0<1;0>:f      acc0.0<1;0>:f     r23.0<1>:f       {Compacted}
        mad (8|M0)               r88.0<1>:f    r88.0<1;0>:f      acc0.0<1;0>:f     r24.0<1>:f       {Compacted}
        mad (8|M0)               r87.0<1>:f    r87.0<1;0>:f      acc0.0<1;0>:f     r25.0<1>:f       {Compacted}
        mad (8|M0)               r86.0<1>:f    r86.0<1;0>:f      acc0.0<1;0>:f     r26.0<1>:f       {Compacted}
// Skip column tile 1 when it is past n.
(~f1.1) goto (8|M0)                          L12296                  L12296                
L10704:
        addc (8|M0)              r2.0<1>:ud    r104.0<0;1,0>:ud  r102.0<1;1,0>:ud {AccWrEn,Compacted,A@1}
        add3 (8|M0)              r3.0<1>:ud    acc0.0<1;0>:ud    r4.6<0;0>:ud      r101.0<1>:ud    
        addc (8|M0)              r9.0<1>:ud    r2.0<1;1,0>:ud    0x2:ud              {AccWrEn,Compacted,I@2}
        mov (8|M0)               r6.0<2>:d     r2.0<1;1,0>:d                   
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r14.0<1>:ud   r2.0<1;1,0>:ud    0x4:ud              {AccWrEn,Compacted}
        mov (8|M0)               r6.1<2>:d     r3.0<1;1,0>:d                    {I@5}
        mov (8|M0)               r15.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r19.0<1>:ud   r2.0<1;1,0>:ud    0x8:ud              {AccWrEn,Compacted}
// Load d (half) of the tile's block.
        send.ugm (8|M0)          r8       r6      null:0  0x0            0x04100B80           {A@3,$5} // wr:2+0, rd:1; load.ugm.d16u32.a64
        add (8|M0)               r20.0<1>:ud   acc0.0<1;1,0>:ud  r3.0<1;1,0>:ud  
        sync.nop                             null                             {Compacted,$5.src}
        addc (8|M0)              r6.0<1>:ud    r19.0<1;1,0>:ud   r4.2<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        add (8|M0)               r12.1<2>:ud   r10.0<1;1,0>:ud   r3.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r12.0<2>:d    r9.0<1;1,0>:d                   
        add (8|M0)               r22.1<2>:ud   r7.0<1;1,0>:ud    r20.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M0)               r22.0<2>:d    r6.0<1;1,0>:d                   
// Load the 16 high scale bits.
        send.ugm (8|M0)          r11      r12     null:0  0x0            0x04100B80           {A@3,$7} // wr:2+0, rd:1; load.ugm.d16u32.a64
// Load the sub-block's 16 nibble bytes (4 dwords per lane).
        send.ugm (8|M0)          r24      r22     null:0  0x0            0x04403580           {A@1,$9} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r16.1<2>:ud   r15.0<1;1,0>:ud   r3.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r16.0<2>:d    r14.0<1;1,0>:d                  
// Load the 4 bytes of low scale nibbles.
        send.ugm (8|M0)          r18      r16     null:0  0x0            0x04100580           {A@1,$11} // wr:2+0, rd:1; load.ugm.d32.a64
        shr (8|M0)               r10.0<1>:ud   r24.0<1;1,0>:ud   4:w               {$9.dst}
        and (8|M0)               r9.0<1>:d     r24.0<1;1,0>:d    252645135:d              
        sync.nop                             null                             {Compacted,$7.src}
        and (8|M0)               r12.0<1>:d    r10.0<1;1,0>:d    252645135:d               {I@2}
        shr (8|M0)               acc0.0<1>:ud  r9.0<1;1,0>:ud    4:w               {I@2}
        shr (8|M0)               acc2.0<1>:ud  r12.0<1;1,0>:ud   4:w               {I@2}
        bfn.0xEA (8|M0)          r9.0<1>:ud    acc0.0<1;0>:ud    r24.0<1;0>:ud     r5.2<0>:ud       // s0|s1&s2
        bfn.0xEA (8|M0)          r2.0<1>:ud    acc2.0<1;0>:ud    r10.0<1;0>:ud     r5.2<0>:ud       // s0|s1&s2
        shr (8|M0)               r12.0<1>:ud   r25.0<1;1,0>:ud   4:w              
        shl (8|M0)               r3.0<1>:d     r9.0<1;1,0>:d     2:w               {Compacted,I@3}
        and (8|M0)               r13.0<1>:d    r12.0<1;1,0>:d    252645135:d               {I@2}
        and (8|M0)               r10.0<1>:d    r25.0<1;1,0>:d    252645135:d              
        shl (8|M0)               r6.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted}
        shr (8|M0)               r7.0<1>:ud    r2.0<1;1,0>:ud    14:w              
        and (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     1020:w               {Compacted,I@5}
        shr (8|M0)               acc0.0<1>:ud  r13.0<1;1,0>:ud   4:w               {I@5}
// SLM gather pairs[two nibbles]: one dword of B (two FP16 weights).
        send.slm (8|M0)          r28      r3      null:0  0x0            0x02100500           {A@2,$13} // wr:1+0, rd:1; load.slm.d32.a32
        shr (8|M0)               r9.0<1>:ud    r9.0<1;1,0>:ud    14:w              
        shr (8|M0)               acc2.0<1>:ud  r10.0<1;1,0>:ud   4:w              
        and (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     1020:w               {Compacted}
        and (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     1020:w               {Compacted}
        bfn.0xEA (8|M0)          r3.0<1>:ud    acc0.0<1;0>:ud    r12.0<1;0>:ud     r5.2<0>:ud       {$13.src} // s0|s1&s2
// SLM gather pairs[two nibbles]: one dword of B (two FP16 weights).
        send.slm (8|M0)          r36      r6      null:0  0x0            0x02100500           {A@3,$15} // wr:1+0, rd:1; load.slm.d32.a32
// SLM gather pairs[two nibbles]: one dword of B (two FP16 weights).
        send.slm (8|M0)          r37      r7      null:0  0x0            0x02100500           {A@2,$1} // wr:1+0, rd:1; load.slm.d32.a32
        and (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     1020:w               {Compacted}
        bfn.0xEA (8|M0)          r10.0<1>:ud   acc2.0<1;0>:ud    r25.0<1;0>:ud     r5.2<0>:ud       // s0|s1&s2
        sync.nop                             null                             {Compacted,$15.src}
        shr (8|M0)               r6.0<1>:ud    r3.0<1;1,0>:ud    14:w               {I@3}
        and (8|M0)               r7.0<1>:d     r26.0<1;1,0>:d    252645135:d               {$1.src}
// SLM gather pairs[two nibbles]: one dword of B (two FP16 weights).
        send.slm (8|M0)          r29      r9      null:0  0x0            0x02100500           {A@4,$3} // wr:1+0, rd:1; load.slm.d32.a32
        and (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     1020:w               {Compacted,I@2}
        shl (8|M0)               r9.0<1>:d     r10.0<1;1,0>:d    2:w               {Compacted,$3.src}
        shr (8|M0)               acc0.0<1>:ud  r7.0<1;1,0>:ud    4:w               {I@3}
        shr (8|M0)               r10.0<1>:ud   r10.0<1;1,0>:ud   14:w              
// SLM gather pairs[two nibbles]: one dword of B (two FP16 weights).
        send.slm (8|M0)          r39      r6      null:0  0x0            0x02100500           {A@4,$9} // wr:1+0, rd:1; load.slm.d32.a32
        bfn.0xEA (8|M0)          r7.0<1>:ud    acc0.0<1;0>:ud    r26.0<1;0>:ud     r5.2<0>:ud       // s0|s1&s2
        and (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    1020:w               {Compacted,I@2}
        and (8|M0)               r6.0<1>:d     r27.0<1;1,0>:d    252645135:d               {$9.src}
// SLM gather pairs[two nibbles]: one dword of B (two FP16 weights).
        send.slm (8|M0)          r31      r10     null:0  0x0            0x02100500           {A@2,$10} // wr:1+0, rd:1; load.slm.d32.a32
        shl (8|M0)               r10.0<1>:d    r7.0<1;1,0>:d     2:w               {Compacted,$10.src}
        shr (8|M0)               acc0.0<1>:ud  r6.0<1;1,0>:ud    4:w               {I@2}
        shr (8|M0)               r12.0<1>:ud   r26.0<1;1,0>:ud   4:w              
        and (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    1020:w               {Compacted,I@3}
        bfn.0xEA (8|M0)          r6.0<1>:ud    acc0.0<1;0>:ud    r27.0<1;0>:ud     r5.2<0>:ud       // s0|s1&s2
        and (8|M0)               r13.0<1>:d    r12.0<1;1,0>:d    252645135:d               {I@3}
// SLM gather pairs[two nibbles]: one dword of B (two FP16 weights).
        send.slm (8|M0)          r32      r10     null:0  0x0            0x02100500           {A@3,$12} // wr:1+0, rd:1; load.slm.d32.a32
        shr (8|M0)               r7.0<1>:ud    r7.0<1;1,0>:ud    14:w              
        sync.nop                             null                             {Compacted,$12.src}
        shl (8|M0)               r10.0<1>:d    r6.0<1;1,0>:d     2:w               {Compacted,I@3}
        shr (8|M0)               r6.0<1>:ud    r6.0<1;1,0>:ud    14:w              
        and (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     1020:w               {Compacted}
        shr (8|M0)               acc0.0<1>:ud  r13.0<1;1,0>:ud   4:w               {I@5}
        and (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     1020:w               {Compacted,I@5}
        and (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    1020:w               {Compacted,I@5}
        and (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     1020:w               {Compacted,I@5}
// SLM gather pairs[two nibbles]: one dword of B (two FP16 weights).
        send.slm (8|M0)          r30      r9      null:0  0x0            0x02100500           {A@5,$14} // wr:1+0, rd:1; load.slm.d32.a32
        shl (8|M0)               r2.0<1>:d     r3.0<1;1,0>:d     2:w               {Compacted}
        bfn.0xEA (8|M0)          r9.0<1>:ud    acc0.0<1;0>:ud    r12.0<1;0>:ud     r5.2<0>:ud       {$14.src} // s0|s1&s2
        shr (8|M0)               r12.0<1>:ud   r27.0<1;1,0>:ud   4:w              
// SLM gather pairs[two nibbles]: one dword of B (two FP16 weights).
        send.slm (8|M0)          r33      r7      null:0  0x0            0x02100500           {A@6,$0} // wr:1+0, rd:1; load.slm.d32.a32
// SLM gather pairs[two nibbles]: one dword of B (two FP16 weights).
        send.slm (8|M0)          r34      r10     null:0  0x0            0x02100500           {A@5,$2} // wr:1+0, rd:1; load.slm.d32.a32
// SLM gather pairs[two nibbles]: one dword of B (two FP16 weights).
        send.slm (8|M0)          r35      r6      null:0  0x0            0x02100500           {A@4,$4} // wr:1+0, rd:1; load.slm.d32.a32
        and (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     1020:w               {Compacted,I@3}
        and (8|M0)               r13.0<1>:d    r12.0<1;1,0>:d    252645135:d               {I@2}
// SLM gather pairs[two nibbles]: one dword of B (two FP16 weights).
        send.slm (8|M0)          r38      r2      null:0  0x0            0x02100500           {A@2,$6} // wr:1+0, rd:1; load.slm.d32.a32
        shr (8|M0)               r3.0<1>:ud    r9.0<1;1,0>:ud    14:w              
        shl (8|M0)               r2.0<1>:d     r9.0<1;1,0>:d     2:w               {Compacted,$6.src}
        shr (8|M0)               acc0.0<1>:ud  r13.0<1;1,0>:ud   4:w               {I@3}
        and (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     1020:w               {Compacted,I@3}
        and (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     1020:w               {Compacted,I@3}
        bfn.0xEA (8|M0)          r7.0<1>:ud    acc0.0<1;0>:ud    r12.0<1;0>:ud     r5.2<0>:ud       {$0.src} // s0|s1&s2
// SLM gather pairs[two nibbles]: one dword of B (two FP16 weights).
        send.slm (8|M0)          r41      r3      null:0  0x0            0x02100500           {A@3,$8} // wr:1+0, rd:1; load.slm.d32.a32
// SLM gather pairs[two nibbles]: one dword of B (two FP16 weights).
        send.slm (8|M0)          r40      r2      null:0  0x0            0x02100500           {A@2,$5} // wr:1+0, rd:1; load.slm.d32.a32
        sync.allwr                           ($0,$2,$3,$4,$10,$12,$14)                
// DPAS: 8 tokens x 8 rows over the low 16 values of the sub-block.
        dpas.8x8 (8|M0)          r19:f         null:f            r28:hf            r60.0:hf         {$13}
        sync.nop                             null                             {Compacted,$8.src}
        shr (8|M0)               r3.0<1>:ud    r7.0<1;1,0>:ud    14:w               {I@1}
        shl (8|M0)               r2.0<1>:d     r7.0<1;1,0>:d     2:w               {Compacted,$5.src}
        and (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     1020:w               {Compacted,I@2}
        and (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     1020:w               {Compacted,I@2}
// SLM gather pairs[two nibbles]: one dword of B (two FP16 weights).
        send.slm (8|M0)          r43      r3      null:0  0x0            0x02100500           {A@2,$3} // wr:1+0, rd:1; load.slm.d32.a32
// SLM gather pairs[two nibbles]: one dword of B (two FP16 weights).
        send.slm (8|M0)          r42      r2      null:0  0x0            0x02100500           {A@1,$7} // wr:1+0, rd:1; load.slm.d32.a32
        mov (8|M0)               r12.0<1>:d    r11.0<2;1,0>:uw                  {$7.dst}
        shr (8|M0)               acc0.0<1>:ud  r18.0<1;1,0>:ud   r4.5<0;1,0>:d    {$11.dst}
        shr (8|M0)               r12.0<1>:ud   r12.0<1;1,0>:ud   r4.3<0;1,0>:d    {I@2}
        mov (8|M0)               r10.0<1>:uw   r8.0<2;1,0>:uw                   {$5.dst}
        shl (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    4:w               {Compacted,I@2}
        mov (8|M0)               acc2.0<1>:f   r10.0<1;1,0>:hf                  {I@2}
        sync.allwr                           ($3,$5,$6,$7,$8,$9,$13,$15)                
// DPAS: the high 16 values, accumulated.
        dpas.8x8 (8|M0)          r19:f         r19:f             r36:hf            r52.0:hf         {$1}
        and (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    48:w               {Compacted,I@1}
        bfn.0xF8 (8|M0)          r12.0<1>:ud   acc0.0<1;0>:ud    r5.4<0;0>:ud      r12.0<1>:ud      {I@1} // s0&s1|s2
        add (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    -32:w               {Compacted,I@1}
        mov (8|M0)               r6.0<1>:f     r12.0<1;1,0>:d                   {Compacted,I@1}
        mul (8|M0)               acc0.0<1>:f   acc2.0<1;1,0>:f   r6.0<1;1,0>:f    {Compacted,F@1}
        mad (8|M0)               r44.0<1>:f    r44.0<1;0>:f      acc0.0<1;0>:f     r19.0<1>:f       {Compacted,$1.dst}
        mad (8|M0)               r45.0<1>:f    r45.0<1;0>:f      acc0.0<1;0>:f     r20.0<1>:f       {Compacted}
        mad (8|M0)               r46.0<1>:f    r46.0<1;0>:f      acc0.0<1;0>:f     r21.0<1>:f       {Compacted}
        mad (8|M0)               r47.0<1>:f    r47.0<1;0>:f      acc0.0<1;0>:f     r22.0<1>:f       {Compacted}
        mad (8|M0)               r48.0<1>:f    r48.0<1;0>:f      acc0.0<1;0>:f     r23.0<1>:f       {Compacted}
        mad (8|M0)               r49.0<1>:f    r49.0<1;0>:f      acc0.0<1;0>:f     r24.0<1>:f       {Compacted}
        mad (8|M0)               r50.0<1>:f    r50.0<1;0>:f      acc0.0<1;0>:f     r25.0<1>:f       {Compacted}
        mad (8|M0)               r51.0<1>:f    r51.0<1;0>:f      acc0.0<1;0>:f     r26.0<1>:f       {Compacted}
L12296:
        join (8|M0)                          L12472                                
L12312:
(W)     add (1|M0)               r4.7<1>:d     r4.7<0;1,0>:d     1:w              
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r4.7<0;1,0>:ud    r4.1<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L12472                  L12472                
L12360:
        mov (8|M0)               r96.0<1>:f    r115.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r94.0<1>:f    r116.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r97.0<1>:f    r117.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r100.0<1>:f   r118.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r103.0<1>:d   r119.0<1;1,0>:d                 
        mov (8|M0)               r105.0<1>:d   r120.0<1;1,0>:d                 
        mov (8|M0)               r106.0<1>:d   r121.0<1;1,0>:d                 
        mov (8|M0)               r107.0<1>:d   r122.0<1;1,0>:d                 
// Next 32 values of k.
(W)     jmpi                                 L7936                                
L12472:
        join (8|M0)                          L15688                                
L12488:
        mov (8|M0)               r14.0<1>:d    r77.0<1;1,0>:uw                 
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r78.0<0;1,0>:d    r69.1<0;1,0>:d  
        add (8|M0)               r126.0<1>:d   r69.0<0;1,0>:d    r14.0<1;1,0>:d   {Compacted,I@2}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r78.0<0;1,0>:d    r69.1<0;1,0>:d  
(~f1.1) cmp (8|M0)    (ge)f1.1   null<1>:ud    r126.0<1;1,0>:ud  r5.3<0;1,0>:ud   {I@2}
(f1.1)  goto (8|M0)                          L14056                  L14056                
L12576:
        shl (8|M0)               r2.0<1>:d     r126.0<1;1,0>:d   2:w               {Compacted}
        shr (8|M0)               r3.0<1>:ud    r126.0<1;1,0>:ud  30:w              
        addc (8|M0)              r112.0<1>:ud  r2.0<1;1,0>:ud    r5.0<0;1,0>:ud   {AccWrEn,Compacted,A@2}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r69.2<0;1,0>:ud   0x1:uw             
        add3 (8|M0)              r111.0<1>:ud  acc0.0<1;0>:ud    r3.0<1;0>:ud      r5.1<0>:ud       {I@3}
(W)     mul (1|M0)               acc0.0<1>:ud  r5.3<0;1,0>:ud    r76.0<0;1,0>:uw  {$10.dst}
(W)     mach (1|M0)              r7.0<1>:ud    r5.3<0;1,0>:ud    r76.0<0;1,0>:ud  {AccWrEn}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r8.0<1>:d     r7.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.6<1>:d     r6.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.7<1>:ud    r6.0<0;1,0>:ud    30:w              
        addc (8|M0)              r10.0<1>:ud   r112.0<1;1,0>:ud  r5.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r9.0<1>:d     r8.0<0;1,0>:d     r5.7<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$8.src}
        add3 (8|M0)              r12.1<2>:ud   r11.0<1;0>:ud     r111.0<1;0>:ud    r9.0<0>:ud       {I@1}
        mov (8|M0)               r12.0<2>:d    r10.0<1;1,0>:d                  
// Store y[id * n + row] for one live token of the tile.
        send.ugm (8|M0)          null     r12     r93:1   0x0            0x04000584           {A@1,$11} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.1) goto (8|M0)                          L14056                  L14056                
L12808:
(W)     mul (1|M0)               acc0.0<1>:ud  r5.3<0;1,0>:ud    r75.0<0;1,0>:uw  {$12.dst}
(W)     mach (1|M0)              r3.0<1>:ud    r5.3<0;1,0>:ud    r75.0<0;1,0>:ud  {AccWrEn}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r69.2<0;1,0>:d    2:w              
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r6.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r5.6<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.7<1>:ud    r2.0<0;1,0>:ud    30:w              
        addc (8|M0)              r8.0<1>:ud    r112.0<1;1,0>:ud  r5.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r7.0<1>:d     r6.0<0;1,0>:d     r5.7<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r10.1<2>:ud   r9.0<1;0>:ud      r111.0<1;0>:ud    r7.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r8.0<1;1,0>:d                   
// Store y[id * n + row] for one live token of the tile.
        send.ugm (8|M0)          null     r10     r92:1   0x0            0x04000584           {A@1,$13} // wr:2+1, rd:0; store.ugm.d32.a64
(f1.1)  goto (8|M0)                          L14056                  L14056                
L12984:
(W)     mul (1|M0)               acc0.0<1>:ud  r5.3<0;1,0>:ud    r74.0<0;1,0>:uw  {$14.dst}
(W)     mach (1|M0)              r3.0<1>:ud    r5.3<0;1,0>:ud    r74.0<0;1,0>:ud  {AccWrEn}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r69.2<0;1,0>:ud   0x3:uw             
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r6.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r5.6<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.7<1>:ud    r2.0<0;1,0>:ud    30:w              
        addc (8|M0)              r8.0<1>:ud    r112.0<1;1,0>:ud  r5.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r7.0<1>:d     r6.0<0;1,0>:d     r5.7<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$13.src}
        add3 (8|M0)              r10.1<2>:ud   r9.0<1;0>:ud      r111.0<1;0>:ud    r7.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r8.0<1;1,0>:d                   
// Store y[id * n + row] for one live token of the tile.
        send.ugm (8|M0)          null     r10     r91:1   0x0            0x04000584           {A@1,$15} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.0) goto (8|M0)                          L14056                  L14056                
L13168:
(W)     mul (1|M0)               acc0.0<1>:ud  r5.3<0;1,0>:ud    r73.0<0;1,0>:uw  {$0.dst}
(W)     mach (1|M0)              r3.0<1>:ud    r5.3<0;1,0>:ud    r73.0<0;1,0>:ud  {AccWrEn}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r69.2<0;1,0>:d    4:w              
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r6.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r5.6<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.7<1>:ud    r2.0<0;1,0>:ud    30:w              
        addc (8|M0)              r8.0<1>:ud    r112.0<1;1,0>:ud  r5.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r7.0<1>:d     r6.0<0;1,0>:d     r5.7<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$15.src}
        add3 (8|M0)              r10.1<2>:ud   r9.0<1;0>:ud      r111.0<1;0>:ud    r7.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r8.0<1;1,0>:d                   
// Store y[id * n + row] for one live token of the tile.
        send.ugm (8|M0)          null     r10     r90:1   0x0            0x04000584           {A@1,$1} // wr:2+1, rd:0; store.ugm.d32.a64
(f0.1)  goto (8|M0)                          L14056                  L14056                
L13352:
(W)     mul (1|M0)               acc0.0<1>:ud  r5.3<0;1,0>:ud    r72.0<0;1,0>:uw  {$2.dst}
(W)     mach (1|M0)              r3.0<1>:ud    r5.3<0;1,0>:ud    r72.0<0;1,0>:ud  {AccWrEn}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r69.2<0;1,0>:ud   0x5:uw             
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r6.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r5.6<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.7<1>:ud    r2.0<0;1,0>:ud    30:w              
        addc (8|M0)              r8.0<1>:ud    r112.0<1;1,0>:ud  r5.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r7.0<1>:d     r6.0<0;1,0>:d     r5.7<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$1.src}
        add3 (8|M0)              r10.1<2>:ud   r9.0<1;0>:ud      r111.0<1;0>:ud    r7.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r8.0<1;1,0>:d                   
// Store y[id * n + row] for one live token of the tile.
        send.ugm (8|M0)          null     r10     r89:1   0x0            0x04000584           {A@1,$3} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.1) goto (8|M0)                          L14056                  L14056                
L13536:
(W)     mul (1|M0)               acc0.0<1>:ud  r5.3<0;1,0>:ud    r71.0<0;1,0>:uw  {$4.dst}
(W)     mach (1|M0)              r3.0<1>:ud    r5.3<0;1,0>:ud    r71.0<0;1,0>:ud  {AccWrEn}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r69.2<0;1,0>:d    6:w              
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r6.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r5.6<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.7<1>:ud    r2.0<0;1,0>:ud    30:w              
        addc (8|M0)              r8.0<1>:ud    r112.0<1;1,0>:ud  r5.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r7.0<1>:d     r6.0<0;1,0>:d     r5.7<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$3.src}
        add3 (8|M0)              r10.1<2>:ud   r9.0<1;0>:ud      r111.0<1;0>:ud    r7.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r8.0<1;1,0>:d                   
// Store y[id * n + row] for one live token of the tile.
        send.ugm (8|M0)          null     r10     r88:1   0x0            0x04000584           {A@1,$5} // wr:2+1, rd:0; store.ugm.d32.a64
(f1.0)  goto (8|M0)                          L14056                  L14056                
L13720:
(W)     mul (1|M0)               acc0.0<1>:ud  r5.3<0;1,0>:ud    r70.0<0;1,0>:uw  {$6.dst}
(W)     mach (1|M0)              r3.0<1>:ud    r5.3<0;1,0>:ud    r70.0<0;1,0>:ud  {AccWrEn}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r69.2<0;1,0>:ud   0x7:uw             
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r6.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r5.6<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.7<1>:ud    r2.0<0;1,0>:ud    30:w              
        addc (8|M0)              r8.0<1>:ud    r112.0<1;1,0>:ud  r5.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r7.0<1>:d     r6.0<0;1,0>:d     r5.7<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$5.src}
        add3 (8|M0)              r10.1<2>:ud   r9.0<1;0>:ud      r111.0<1;0>:ud    r7.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r8.0<1;1,0>:d                   
// Store y[id * n + row] for one live token of the tile.
        send.ugm (8|M0)          null     r10     r87:1   0x0            0x04000584           {A@1,$7} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.1) goto (8|M0)                          L14056                  L14056                
L13904:
(W)     mul (1|M0)               acc0.0<1>:ud  r5.3<0;1,0>:ud    r4.0<0;1,0>:uw  
(W)     mach (1|M0)              r3.0<1>:ud    r5.3<0;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r6.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.6<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.7<1>:ud    r2.0<0;1,0>:ud    30:w              
        addc (8|M0)              r8.0<1>:ud    r112.0<1;1,0>:ud  r5.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r7.0<1>:d     r6.0<0;1,0>:d     r5.7<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$7.src}
        add3 (8|M0)              r10.1<2>:ud   r9.0<1;0>:ud      r111.0<1;0>:ud    r7.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r8.0<1;1,0>:d                   
// Store y[id * n + row] for one live token of the tile.
        send.ugm (8|M0)          null     r10     r86:1   0x0            0x04000584           {A@1,$9} // wr:2+1, rd:0; store.ugm.d32.a64
L14056:
        join (8|M0)                          L15688                                
L14072:
(W)     or (1|M0)                r2.0<1>:d     r69.0<0;1,0>:d    8:w               {Compacted}
(W)     mov (1|M0)               r3.0<1>:hf    0x1:hf                             
        add (8|M0)               r125.0<1>:d   r2.0<0;1,0>:d     r14.0<1;1,0>:d   {Compacted,I@1}
(f0.0)  sel (8|M0)               r7.0<1>:uw    r3.0<0;1,0>:uw    0x0:uw              {F@1}
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r125.0<1;1,0>:ud  r5.3<0;1,0>:ud   {I@2}
(f1.0)  sel (8|M0)               r6.0<1>:uw    r3.0<0;1,0>:uw    0x0:uw             
        or (8|M0)     (ne)f1.0   null<1>:uw    r6.0<1;1,0>:uw    r7.0<1;1,0>:uw   {I@1}
(f1.0)  goto (8|M0)                          L15688                  L15688                
L14184:
        shl (8|M0)               r2.0<1>:d     r125.0<1;1,0>:d   2:w               {Compacted}
        shr (8|M0)               r3.0<1>:ud    r125.0<1;1,0>:ud  30:w              
        addc (8|M0)              r110.0<1>:ud  r2.0<1;1,0>:ud    r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r69.2<0;1,0>:ud   0x1:uw             
        add3 (8|M0)              r109.0<1>:ud  acc0.0<1;0>:ud    r3.0<1;0>:ud      r5.1<0>:ud       {I@3}
(W)     mul (1|M0)               acc0.0<1>:ud  r5.3<0;1,0>:ud    r76.0<0;1,0>:uw  {$10.dst}
(W)     mach (1|M0)              r7.0<1>:ud    r5.3<0;1,0>:ud    r76.0<0;1,0>:ud  {AccWrEn}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r8.0<1>:d     r7.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.6<1>:d     r6.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.7<1>:ud    r6.0<0;1,0>:ud    30:w              
        sync.allrd                           ($1,$3,$5,$7,$9,$13,$15)                
        addc (8|M0)              r10.0<1>:ud   r110.0<1;1,0>:ud  r5.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r9.0<1>:d     r8.0<0;1,0>:d     r5.7<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.allrd                           ($8,$11)                
        add3 (8|M0)              r12.1<2>:ud   r11.0<1;0>:ud     r109.0<1;0>:ud    r9.0<0>:ud       {I@1}
        mov (8|M0)               r12.0<2>:d    r10.0<1;1,0>:d                  
// Store y[id * n + row] for one live token of the tile.
        send.ugm (8|M0)          null     r12     r44:1   0x0            0x04000584           {A@1,$10} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.0) goto (8|M0)                          L15688                  L15688                
L14440:
(W)     mul (1|M0)               acc0.0<1>:ud  r5.3<0;1,0>:ud    r75.0<0;1,0>:uw  {$12.dst}
(W)     mach (1|M0)              r3.0<1>:ud    r5.3<0;1,0>:ud    r75.0<0;1,0>:ud  {AccWrEn}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r69.2<0;1,0>:d    2:w              
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r6.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r5.6<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.7<1>:ud    r2.0<0;1,0>:ud    30:w              
        addc (8|M0)              r8.0<1>:ud    r110.0<1;1,0>:ud  r5.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r7.0<1>:d     r6.0<0;1,0>:d     r5.7<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r10.1<2>:ud   r9.0<1;0>:ud      r109.0<1;0>:ud    r7.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r8.0<1;1,0>:d                   
// Store y[id * n + row] for one live token of the tile.
        send.ugm (8|M0)          null     r10     r45:1   0x0            0x04000584           {A@1,$13} // wr:2+1, rd:0; store.ugm.d32.a64
(f1.1)  goto (8|M0)                          L15688                  L15688                
L14616:
(W)     mul (1|M0)               acc0.0<1>:ud  r5.3<0;1,0>:ud    r74.0<0;1,0>:uw  {$14.dst}
(W)     mach (1|M0)              r3.0<1>:ud    r5.3<0;1,0>:ud    r74.0<0;1,0>:ud  {AccWrEn}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r69.2<0;1,0>:ud   0x3:uw             
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r6.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r5.6<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.7<1>:ud    r2.0<0;1,0>:ud    30:w              
        addc (8|M0)              r8.0<1>:ud    r110.0<1;1,0>:ud  r5.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r7.0<1>:d     r6.0<0;1,0>:d     r5.7<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$13.src}
        add3 (8|M0)              r10.1<2>:ud   r9.0<1;0>:ud      r109.0<1;0>:ud    r7.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r8.0<1;1,0>:d                   
// Store y[id * n + row] for one live token of the tile.
        send.ugm (8|M0)          null     r10     r46:1   0x0            0x04000584           {A@1,$15} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.0) goto (8|M0)                          L15688                  L15688                
L14800:
(W)     mul (1|M0)               acc0.0<1>:ud  r5.3<0;1,0>:ud    r73.0<0;1,0>:uw  {$0.dst}
(W)     mach (1|M0)              r3.0<1>:ud    r5.3<0;1,0>:ud    r73.0<0;1,0>:ud  {AccWrEn}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r69.2<0;1,0>:d    4:w              
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r6.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r5.6<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.7<1>:ud    r2.0<0;1,0>:ud    30:w              
        addc (8|M0)              r8.0<1>:ud    r110.0<1;1,0>:ud  r5.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r7.0<1>:d     r6.0<0;1,0>:d     r5.7<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$15.src}
        add3 (8|M0)              r10.1<2>:ud   r9.0<1;0>:ud      r109.0<1;0>:ud    r7.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r8.0<1;1,0>:d                   
// Store y[id * n + row] for one live token of the tile.
        send.ugm (8|M0)          null     r10     r47:1   0x0            0x04000584           {A@1,$1} // wr:2+1, rd:0; store.ugm.d32.a64
(f0.1)  goto (8|M0)                          L15688                  L15688                
L14984:
(W)     mul (1|M0)               acc0.0<1>:ud  r5.3<0;1,0>:ud    r72.0<0;1,0>:uw  {$2.dst}
(W)     mach (1|M0)              r3.0<1>:ud    r5.3<0;1,0>:ud    r72.0<0;1,0>:ud  {AccWrEn}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r69.2<0;1,0>:ud   0x5:uw             
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r6.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r5.6<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.7<1>:ud    r2.0<0;1,0>:ud    30:w              
        addc (8|M0)              r8.0<1>:ud    r110.0<1;1,0>:ud  r5.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r7.0<1>:d     r6.0<0;1,0>:d     r5.7<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$1.src}
        add3 (8|M0)              r10.1<2>:ud   r9.0<1;0>:ud      r109.0<1;0>:ud    r7.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r8.0<1;1,0>:d                   
// Store y[id * n + row] for one live token of the tile.
        send.ugm (8|M0)          null     r10     r48:1   0x0            0x04000584           {A@1,$3} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.0) goto (8|M0)                          L15688                  L15688                
L15168:
(W)     mul (1|M0)               acc0.0<1>:ud  r5.3<0;1,0>:ud    r71.0<0;1,0>:uw  {$4.dst}
(W)     mach (1|M0)              r3.0<1>:ud    r5.3<0;1,0>:ud    r71.0<0;1,0>:ud  {AccWrEn}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r69.2<0;1,0>:d    6:w              
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r6.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r5.6<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.7<1>:ud    r2.0<0;1,0>:ud    30:w              
        addc (8|M0)              r8.0<1>:ud    r110.0<1;1,0>:ud  r5.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r7.0<1>:d     r6.0<0;1,0>:d     r5.7<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$3.src}
        add3 (8|M0)              r10.1<2>:ud   r9.0<1;0>:ud      r109.0<1;0>:ud    r7.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r8.0<1;1,0>:d                   
// Store y[id * n + row] for one live token of the tile.
        send.ugm (8|M0)          null     r10     r49:1   0x0            0x04000584           {A@1,$5} // wr:2+1, rd:0; store.ugm.d32.a64
(f1.1)  goto (8|M0)                          L15688                  L15688                
L15352:
(W)     mul (1|M0)               acc0.0<1>:ud  r5.3<0;1,0>:ud    r70.0<0;1,0>:uw  {$6.dst}
(W)     mach (1|M0)              r3.0<1>:ud    r5.3<0;1,0>:ud    r70.0<0;1,0>:ud  {AccWrEn}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r69.2<0;1,0>:ud   0x7:uw             
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r6.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r5.6<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.7<1>:ud    r2.0<0;1,0>:ud    30:w              
        addc (8|M0)              r8.0<1>:ud    r110.0<1;1,0>:ud  r5.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r7.0<1>:d     r6.0<0;1,0>:d     r5.7<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$5.src}
        add3 (8|M0)              r10.1<2>:ud   r9.0<1;0>:ud      r109.0<1;0>:ud    r7.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r8.0<1;1,0>:d                   
// Store y[id * n + row] for one live token of the tile.
        send.ugm (8|M0)          null     r10     r50:1   0x0            0x04000584           {A@1,$7} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.0) goto (8|M0)                          L15688                  L15688                
L15536:
(W)     mul (1|M0)               acc0.0<1>:ud  r5.3<0;1,0>:ud    r4.0<0;1,0>:uw  
(W)     mach (1|M0)              r3.0<1>:ud    r5.3<0;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r6.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.6<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.7<1>:ud    r2.0<0;1,0>:ud    30:w              
        addc (8|M0)              r8.0<1>:ud    r110.0<1;1,0>:ud  r5.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r7.0<1>:d     r6.0<0;1,0>:d     r5.7<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$7.src}
        add3 (8|M0)              r10.1<2>:ud   r9.0<1;0>:ud      r109.0<1;0>:ud    r7.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r8.0<1;1,0>:d                   
// Store y[id * n + row] for one live token of the tile.
        send.ugm (8|M0)          null     r10     r51:1   0x0            0x04000584           {A@1,$8} // wr:2+1, rd:0; store.ugm.d32.a64
L15688:
        join (8|M0)                          L15704                                
L15704:
(W)     mov (8|M0)               r127.0<1>:f   r68.0<1;1,0>:f                   {Compacted}
// End of thread.
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L15728:
(W)     mov (16|M0)              null<1>:ud    0x6FB25352:ud                             
(W)     mov (16|M0)              null<1>:ud    0x3ECBFFD4:ud                             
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
