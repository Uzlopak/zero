// moe_iq4xs_f16(words, weights, counts, order, y, k, n, used, capacity): a batch's IQ4_XS expert products on the
// matrix engine, grouped by expert. Subgroup of 8 = up to two tiles of 8 tokens x 16 output rows (two column tiles,
// lane = row), 32 values of k per step: each decoded weight tile feeds both token tiles. Baseline
// ../moe_iq4xs_f16.cl. SLM pairs[256]: the FP16 codebook values of two neighbouring nibbles, so one gather gives a
// ready dword of the DPAS B operand.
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
(W)     mov (8|M0)               r102.0<1>:ud  r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
        cmp (8|M0)    (lt)f1.0   null<1>:uw    r1.0<1;1,0>:uw    0x100:uw              {A@1}
(W)     mov (1|M0)               r111.6<1>:d   r102.1<0;1,0>:d                  {I@3}
(W)     mov (2|M0)               r111.4<1>:d   r102.6<1;1,0>:d                 
// Fill pairs[e] for e = local id + 64m (m = 0..3).
(~f1.0) goto (8|M0)                          L1376                  L1376                
L368:
        and (8|M0)               r2.0<1>:w     r1.0<1;1,0>:w     15:w              
(W)     mov (1|M0)               r2.4<1>:f     5.310016e-16:f                              
        cmp (8|M0)    (lt)f0.0   null<1>:uw    r2.0<1;1,0>:uw    0xC:uw              {I@1}
        cmp (8|M0)    (lt)f0.1   null<1>:uw    r2.0<1;1,0>:uw    0x8:uw             
        shr (8|M0)               r6.0<1>:uw    r1.0<1;1,0>:uw    1:w              
(W)     mov (1|M0)               r3.8<1>:hf    0x18:hf                              {$1.dst}
(f0.0)  sel (8|M0)               r7.0<1>:d     r2.4<0;1,0>:d     1901675829:d               {F@2}
        cmp (8|M0)    (lt)f0.0   null<1>:uw    r2.0<1;1,0>:uw    0x4:uw             
        cmp (8|M0)    (lt)f1.1   null<1>:uw    r1.0<1;1,0>:uw    0xC0:uw             
(f0.1)  mov (8|M0)               r7.0<1>:f     0xF6EADDCF:f                               {I@3}
        cmp (8|M0)    (lt)f0.1   null<1>:uw    r1.0<1;1,0>:uw    0x80:uw              {F@1}
(f0.0)  mov (8|M0)               r7.0<1>:f     0xBFAD9881:f                              
        cmp (8|M0)    (lt)f0.0   null<1>:uw    r1.0<1;1,0>:uw    0x40:uw              {F@1}
        shl (8|M0)               r3.0<1>:w     r1.0<1;1,0>:w     3:w              
        bfn.0x78 (8|M0)          r11.0<1>:uw   r6.0<1;0>:uw      r3.8<0;0>:w       24:w               // (~s0|~s1)^~s2
(f1.1)  sel (8|M0)               r10.0<1>:d    r2.4<0;1,0>:d     1901675829:d              
        bfn.0x78 (8|M0)          r8.0<1>:uw    r3.0<1;0>:uw      r3.8<0;0>:w       24:w               {I@3} // (~s0|~s1)^~s2
(f0.1)  mov (8|M0)               r10.0<1>:f    0xF6EADDCF:f                               {I@2}
        mov (8|M0)               r11.0<1>:d    r11.0<1;1,0>:uw                 
(f0.0)  mov (8|M0)               r10.0<1>:f    0xBFAD9881:f                              
        shl (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     r8.0<1;1,0>:uw   {I@2}
        shl (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    r11.0<1;1,0>:d   {Compacted,A@1}
        asr (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     24:w               {Compacted,I@2}
        asr (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    24:w               {Compacted,I@2}
        mov (8|M0)               r9.0<1>:f     r7.0<1;1,0>:d                    {Compacted,I@2}
        mov (8|M0)               r7.0<1>:f     r10.0<1;1,0>:d                   {Compacted,I@1}
        shl (8|M0)               r111.0<1>:w   r1.0<1;1,0>:w     2:w              
        mov (8|M0)               r13.0<1>:hf   r9.0<1;1,0>:f                    {F@2}
        mov (8|M0)               r8.0<2>:hf    r7.0<1;1,0>:f                    {F@2}
        mov (8|M0)               r12.0<1>:ud   r111.0<1;1,0>:uw                 {I@1}
        mov (8|M0)               r9.1<2>:uw    r8.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r9.0<2>:uw    r13.0<1;1,0>:uw                 
        mov (8|M0)               r2.8<1>:hf    r13.8<1;1,0>:hf                 
// Store pairs[e].
        send.slm (8|M0)          null     r12     r9:1    0x0            0x02000504           {A@1,$3} // wr:1+1, rd:0; store.slm.d32.a32
(~f1.1) goto (8|M0)                          L1376                  L1376                
L888:
(W)     mov (1|M0)               r2.0<1>:f     5.310016e-16:f                              
        mov (8|M0)               r12.0<1>:d    r111.0<1;1,0>:uw                 {$3.src}
(f0.1)  sel (8|M0)               r3.0<1>:d     r2.0<0;1,0>:d     1901675829:d               {F@1}
(f0.0)  mov (8|M0)               r3.0<1>:f     0xF6EADDCF:f                               {I@1}
        add (8|M0)               r10.0<1>:d    r12.0<1;1,0>:d    256:w               {Compacted}
        shl (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     r11.0<1;1,0>:d   {Compacted,F@1}
        mov (8|M0)               r9.8<1>:hf    r13.8<1;1,0>:hf                 
        asr (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     24:w               {Compacted,I@1}
        mov (8|M0)               r6.0<1>:f     r3.0<1;1,0>:d                    {Compacted,I@1}
        mov (8|M0)               r7.0<2>:hf    r6.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r8.1<2>:uw    r7.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r8.0<2>:uw    r13.0<1;1,0>:uw                 
// Store pairs[e].
        send.slm (8|M0)          null     r10     r8:1    0x0            0x02000504           {A@1,$4} // wr:1+1, rd:0; store.slm.d32.a32
(~f0.1) goto (8|M0)                          L1376                  L1376                
L1080:
(W)     mov (1|M0)               r2.0<1>:f     5.310016e-16:f                              
        or (8|M0)                r9.0<1>:d     r12.0<1;1,0>:d    512:w               {Compacted}
(f0.0)  sel (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     1901675829:d               {F@1}
        mov (8|M0)               r8.8<1>:hf    r13.8<1;1,0>:hf                  {$4.src}
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   r11.0<1;1,0>:d  
        shr (8|M0)               r3.0<1>:ud    r3.0<1;1,0>:ud    24:w               {I@1}
        mov (8|M0)               r6.0<2>:hf    r3.0<1;1,0>:ud                   {I@1}
        mov (8|M0)               r7.1<2>:uw    r6.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r7.0<2>:uw    r13.0<1;1,0>:uw                 
// Store pairs[e].
        send.slm (8|M0)          null     r9      r7:1    0x0            0x02000504           {A@1,$5} // wr:1+1, rd:0; store.slm.d32.a32
(~f0.0) goto (8|M0)                          L1376                  L1376                
L1248:
(W)     mov (1|M0)               r2.0<1>:f     0x71594535:f                              
        or (8|M0)                r7.0<1>:d     r12.0<1;1,0>:d    768:w               {Compacted,$5.src}
        shl (8|M0)               r3.0<1>:d     r2.0<0;1,0>:d     r11.0<1;1,0>:d   {Compacted,F@1}
        mov (8|M0)               r8.0<2>:uw    r13.0<1;1,0>:uw                 
        shr (8|M0)               r3.0<1>:ud    r3.0<1;1,0>:ud    24:w               {I@2}
        mov (8|M0)               r6.0<2>:hf    r3.0<1;1,0>:ud                   {I@1}
        mov (8|M0)               r13.8<1>:uw   r6.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r8.1<2>:uw    r13.8<1;1,0>:uw                  {I@1}
// Store pairs[e].
        send.slm (8|M0)          null     r7      r8:1    0x0            0x02000504           {A@1,$6} // wr:1+1, rd:0; store.slm.d32.a32
L1376:
        join (8|M0)                          L1392                                
L1392:
// SLM fence, then the barrier: the table is complete.
(W)     send.slm (1|M0)          r2       r102    null:0  0x0            0x0210001F           {$7} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$1.dst}
(W)     mov (2|M0)               r3.10<1>:ub   r102.11<0;1,0>:ub                {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$7.dst}
// Signal the work-group barrier.
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$8} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     shl (1|M0)               r6.0<1>:d     r111.5<0;1,0>:d   2:w               {Compacted}
(W)     shr (1|M0)               r6.1<1>:ud    r111.5<0;1,0>:ud  30:w              
        sync.allrd                           ($5,$6)                
(W)     addc (1|M0)              r7.0<1>:ud    r6.0<0;1,0>:ud    r4.4<0;1,0>:ud   {AccWrEn,I@2}
(W)     shl (1|M0)               r5.6<1>:d     r111.4<0;1,0>:d   7:w               {$2.dst}
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$4.src}
(W)     mov (1|M0)               r8.0<2>:f     r7.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r8.1<2>:ud    r2.0<0;0>:ud      r6.1<0;0>:ud      r4.5<0>:ud       {I@1}
(W)     shl (1|M0)               r5.7<1>:d     r102.8<0;1,0>:ub  4:w              
// Load counts[expert]; a group whose first token is past it, or whose rows are past n, stops.
(W)     send.ugm (1|M0)          r111     r8      null:0  0x0            0x02108580           {A@1,$9} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     add (1|M0)               r103.3<1>:d   r5.6<0;1,0>:d     r5.7<0;1,0>:d    {I@1}
(W)     shl (1|M0)               r103.1<1>:d   r111.6<0;1,0>:d   4:w               {$9.dst}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r103.3<0;1,0>:ud  r5.3<0;1,0>:ud   {I@2}
(W&f1.1) cmp (8|M0)   (lt)f1.1   null<1>:ud    r103.1<0;1,0>:ud  r111.0<0;1,0>:ud {I@2}
(~f1.1) goto (8|M0)                          L20544                  L20544                
L1704:
(W)     mul (1|M0)               acc0.0<1>:ud  r111.5<0;1,0>:ud  r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r3.0<1>:ud    r111.5<0;1,0>:ud  r5.5<0;1,0>:ud   {AccWrEn,$8.src}
(W)     mov (8|M0)               r21.0<1>:w    0x76543210:v                              
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     not (1|M0)               r11.0<1>:d    r103.1<0;1,0>:d                 
(W)     addc (1|M0)              r6.0<1>:ud    r2.0<0;1,0>:ud    r103.1<0;1,0>:ud {AccWrEn,I@2}
        mov (8|M0)               r104.0<1>:d   r21.0<1;1,0>:uw                 
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r4.5<1>:d     r111.0<0;1,0>:d   r11.0<0;1,0>:d   {Compacted,I@4}
(W)     shl (1|M0)               r5.7<1>:d     r6.0<0;1,0>:d     2:w               {Compacted,I@4}
(W)     add (1|M0)               r5.6<1>:ud    r7.0<0;1,0>:ud    r3.0<0;1,0>:ud   {Compacted,I@3}
(W)     shr (1|M0)               r8.0<1>:ud    r6.0<0;1,0>:ud    30:w              
        sel (8|M0)    (lt)f0.0   r2.0<1>:ud    r104.0<1;1,0>:ud  r4.5<0;1,0>:ud   {Compacted,I@4}
(W)     addc (1|M0)              r103.0<1>:ud  r5.7<0;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,I@4}
(W)     shl (1|M0)               r8.1<1>:d     r5.6<0;1,0>:d     2:w               {I@4}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r5.4<0;1,0>:d     0:w              
        shl (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@4}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$3.src}
(W)     or (1|M0)                r9.0<1>:d     r8.1<0;1,0>:d     r8.0<0;1,0>:d    {Compacted,I@4}
        addc (8|M0)              r8.0<1>:ud    r103.0<0;1,0>:ud  r2.0<1;1,0>:ud   {AccWrEn,Compacted,I@3}
(W)     add3 (1|M0)              r4.4<1>:ud    r10.0<0;0>:ud     r9.0<0;0>:ud      r4.7<0>:ud       {I@2}
(W)     mov (1|M0)               r112.0<2>:f   r103.0<0;1,0>:f                  {Compacted}
(W)     mov (1|M0)               r112.1<2>:d   r4.4<0;1,0>:d                    {I@1}
        add (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud  r4.4<0;1,0>:ud  
// Lane i: the word offset of list entry 8t + i's activations (entries past the list repeat its last).
(~f1.0) goto (8|M0)                          L2056                  L2056                
L2024:
        mov (8|M0)               r20.0<1>:d    -1:w                              
        goto (8|M0)                          L2056                  L2456                
L2056:
        join (8|M0)                          L2456                                
L2072:
        mov (8|M0)               r2.0<2>:d     r8.0<1;1,0>:d                   
        mov (8|M0)               r2.1<2>:d     r6.0<1;1,0>:d                    {I@6}
// Load order[expert * capacity + base + min(8t + lane, count - base - 1)]: a token-slot id per lane.
        send.ugm (8|M0)          r6       r2      null:0  0x0            0x04100580           {A@1,$10} // wr:2+0, rd:1; load.ugm.d32.a64
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r5.6<1>:f     r5.4<0;1,0>:ud                   {A@1}
(W)     mov (1|M0)               r7.2<1>:f     0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r7.1<1>:f     r5.6<0;1,0>:f                    {@2,$11}
        mov (8|M0)               r8.0<1>:f     r6.0<1;1,0>:ud                   {Compacted,$10.dst}
        sync.nop                             null                             {Compacted,$11.dst}
(W)     mad (1|M0)               r9.0<1>:f     r7.1<0;0>:f       r7.2<0;0>:f       r7.1<0>:f        {F@2}
(W)     mov (1|M0)               r5.7<1>:ud    r5.6<0;1,0>:f                   
        mov (8|M0)               r11.0<1>:ud   r8.0<1;1,0>:f                    {F@2}
        mul (8|M0)               r10.0<1>:f    r8.0<1;1,0>:f     r9.0<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r7.0<1>:d     r5.4<0;1,0>:d     -r5.7<0;1,0>:d   {I@2}
        add (8|M0)               r11.0<1>:d    r6.0<1;1,0>:d     -r11.0<1;1,0>:d  {Compacted,I@2}
        mov (8|M0)               r12.0<1>:ud   r10.0<1;1,0>:f                   {F@1}
(W)     mov (1|M0)               r2.0<1>:f     r7.0<0;1,0>:ud                   {Compacted,I@3}
        mov (8|M0)               r3.0<1>:f     r11.0<1;1,0>:ud                  {Compacted,I@2}
        mov (8|M0)               r13.0<1>:f    r12.0<1;1,0>:ud                  {Compacted,I@1}
        mad (8|M0)               acc0.0<1>:f   r8.0<1;0>:f       r13.0<1;0>:f      -r5.6<0>:f       {Compacted,F@1}
        mad (8|M0)               acc1.0<1>:f   r3.0<1;0>:f       r13.0<1;0>:f      -r2.0<0>:f       {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mul (8|M0)               r17.0<1>:f    r9.0<0;1,0>:f     acc0.0<1;1,0>:f 
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
        mov (8|M0)               r18.0<1>:ud   r17.0<1;1,0>:f                   {A@1}
        add (8|M0)               r19.0<1>:d    r18.0<1;1,0>:d    r12.0<1;1,0>:d   {Compacted,I@1}
(W)     mul (8|M0)               acc0.0<1>:d   r19.0<1;1,0>:d    r5.8<0;1,0>:uw   {Compacted,I@1}
        mach (8|M0)              r19.0<1>:d    r19.0<1;1,0>:d    r5.4<0;1,0>:d    {Compacted}
        add (8|M0)               r19.0<1>:d    r6.0<1;1,0>:d     -r19.0<1;1,0>:d  {Compacted,I@1}
        cmp (8|M0)    (ge)f1.1   r7.0<1>:ud    r19.0<1;1,0>:ud   r5.4<0;1,0>:ud   {I@1}
        add3 (8|M0)              r20.0<1>:d    r18.0<1;0>:d      r12.0<1;0>:d      -r7.0<1>:d       {I@1}
L2456:
        join (8|M0)                          L20544                                
L2472:
        add (8|M0)               r2.0<1>:d     r104.0<1;1,0>:d   8:w               {Compacted}
        sel (8|M0)    (lt)f0.0   r3.0<1>:ud    r2.0<1;1,0>:ud    r4.5<0;1,0>:ud   {Compacted,I@1}
        shl (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     2:w               {Compacted,I@1}
        addc (8|M0)              r8.0<1>:ud    r103.0<0;1,0>:ud  r3.0<1;1,0>:ud   {AccWrEn,Compacted,I@1}
        add (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud  r4.4<0;1,0>:ud  
(~f1.0) goto (8|M0)                          L2568                  L2568                
L2536:
        mov (8|M0)               r10.0<1>:d    -1:w                              
        goto (8|M0)                          L2568                  L2968                
L2568:
        join (8|M0)                          L2968                                
L2584:
        mov (8|M0)               r2.0<2>:d     r8.0<1;1,0>:d                    {I@6}
        mov (8|M0)               r2.1<2>:d     r6.0<1;1,0>:d                    {I@6}
// Load order[expert * capacity + base + min(8t + lane, count - base - 1)]: a token-slot id per lane.
        send.ugm (8|M0)          r6       r2      null:0  0x0            0x04100580           {A@1,$12} // wr:2+0, rd:1; load.ugm.d32.a64
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r5.6<1>:f     r5.4<0;1,0>:ud                   {A@1}
(W)     mov (1|M0)               r7.2<1>:f     0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r7.1<1>:f     r5.6<0;1,0>:f                    {@2,$13}
        mov (8|M0)               r8.0<1>:f     r6.0<1;1,0>:ud                   {Compacted,$12.dst}
        sync.nop                             null                             {Compacted,$13.dst}
(W)     mad (1|M0)               r9.0<1>:f     r7.1<0;0>:f       r7.2<0;0>:f       r7.1<0>:f        {F@2}
(W)     mov (1|M0)               r5.7<1>:ud    r5.6<0;1,0>:f                   
        mov (8|M0)               r11.0<1>:ud   r8.0<1;1,0>:f                    {F@2}
        mul (8|M0)               r10.0<1>:f    r8.0<1;1,0>:f     r9.0<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r7.0<1>:d     r5.4<0;1,0>:d     -r5.7<0;1,0>:d   {I@2}
        add (8|M0)               r11.0<1>:d    r6.0<1;1,0>:d     -r11.0<1;1,0>:d  {Compacted,I@2}
        mov (8|M0)               r12.0<1>:ud   r10.0<1;1,0>:f                   {F@1}
(W)     mov (1|M0)               r2.0<1>:f     r7.0<0;1,0>:ud                   {Compacted,I@3}
        mov (8|M0)               r3.0<1>:f     r11.0<1;1,0>:ud                  {Compacted,I@2}
        mov (8|M0)               r13.0<1>:f    r12.0<1;1,0>:ud                  {Compacted,I@1}
        mad (8|M0)               acc0.0<1>:f   r8.0<1;0>:f       r13.0<1;0>:f      -r5.6<0>:f       {Compacted,F@1}
        mad (8|M0)               acc1.0<1>:f   r3.0<1;0>:f       r13.0<1;0>:f      -r2.0<0>:f       {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mul (8|M0)               r17.0<1>:f    r9.0<0;1,0>:f     acc0.0<1;1,0>:f 
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
        mov (8|M0)               r18.0<1>:ud   r17.0<1;1,0>:f                   {A@1}
        add (8|M0)               r19.0<1>:d    r18.0<1;1,0>:d    r12.0<1;1,0>:d   {Compacted,I@1}
(W)     mul (8|M0)               acc0.0<1>:d   r19.0<1;1,0>:d    r5.8<0;1,0>:uw   {Compacted,I@1}
        mach (8|M0)              r19.0<1>:d    r19.0<1;1,0>:d    r5.4<0;1,0>:d    {Compacted}
        add (8|M0)               r19.0<1>:d    r6.0<1;1,0>:d     -r19.0<1;1,0>:d  {Compacted,I@1}
        cmp (8|M0)    (ge)f0.1   r7.0<1>:ud    r19.0<1;1,0>:ud   r5.4<0;1,0>:ud   {I@1}
        add3 (8|M0)              r10.0<1>:d    r18.0<1;0>:d      r12.0<1;0>:d      -r7.0<1>:d       {I@1}
L2968:
        join (8|M0)                          L20544                                
L2984:
(W)     shr (1|M0)               r103.2<1>:ud  r5.2<0;1,0>:ud    5:w              
(W)     add3 (1|M0)              r4.5<1>:d     r111.0<0;0>:d     -r103.1<0;0>:d    7:w              
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r103.2<0;1,0>:d   0:w               {I@2}
(W)     add (1|M0)               r4.6<1>:d     r111.0<0;1,0>:d   -r103.1<0;1,0>:d
(W)     shr (1|M0)               r103.4<1>:ud  r4.5<0;1,0>:ud    3:w               {I@3}
(~f1.1) goto (8|M0)                          L3480                  L3480                
L3080:
        mov (8|M0)               r46.0<1>:ud   0x0:ud                             
        mov (8|M0)               r47.0<1>:ud   0x0:ud                             
        mov (8|M0)               r48.0<1>:ud   0x0:ud                             
        mov (8|M0)               r49.0<1>:ud   0x0:ud                             
        mov (8|M0)               r50.0<1>:ud   0x0:ud                             
        mov (8|M0)               r51.0<1>:ud   0x0:ud                             
        mov (8|M0)               r52.0<1>:ud   0x0:ud                             
        mov (8|M0)               r53.0<1>:ud   0x0:ud                             
        mov (8|M0)               r38.0<1>:ud   0x0:ud                             
        mov (8|M0)               r39.0<1>:ud   0x0:ud                             
        mov (8|M0)               r40.0<1>:ud   0x0:ud                             
        mov (8|M0)               r41.0<1>:ud   0x0:ud                             
        mov (8|M0)               r42.0<1>:ud   0x0:ud                             
        mov (8|M0)               r43.0<1>:ud   0x0:ud                             
        mov (8|M0)               r44.0<1>:ud   0x0:ud                             
        mov (8|M0)               r45.0<1>:ud   0x0:ud                             
        mov (8|M0)               r30.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r31.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r32.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r33.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r34.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r35.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r36.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r37.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r22.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r23.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r24.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r25.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r26.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r27.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r28.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r29.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L3480                  L12184                
L3480:
        join (8|M0)                          L12184                                
L3496:
(W)     shr (1|M0)               r2.0<1>:ud    r5.2<0;1,0>:ud    1:w              
(W)     shr (1|M0)               r3.0<1>:ud    r5.2<0;1,0>:ud    8:w              
(W)     mul (8|M0)               acc0.0<1>:d   r20.0<1;1,0>:d    r2.0<0;1,0>:uw   {Compacted,I@2}
        mach (8|M0)              r106.0<1>:d   r20.0<1;1,0>:d    r2.0<0;1,0>:d    {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r10.0<1;1,0>:d    r2.0<0;1,0>:uw   {Compacted}
        mach (8|M0)              r105.0<1>:d   r10.0<1;1,0>:d    r2.0<0;1,0>:d    {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r111.5<0;1,0>:ud  r5.6<0;1,0>:uw  
(W)     mach (1|M0)              r7.0<1>:ud    r111.5<0;1,0>:ud  r5.3<0;1,0>:ud   {AccWrEn}
        mov (8|M0)               r10.0<1>:d    r21.0<1;1,0>:uw                 
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               r5.6<1>:d     r3.0<0;1,0>:d     136:w               {Compacted,I@7}
(W)     addc (1|M0)              r8.0<1>:ud    r6.0<0;1,0>:ud    r103.3<0;1,0>:ud {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r103.3<0;1,0>:d   8:w               {Compacted}
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r11.0<1>:ud   r8.0<0;1,0>:ud    r10.0<1;1,0>:ud  {AccWrEn,Compacted,I@3}
(W)     add (1|M0)               r5.7<1>:ud    r9.0<0;1,0>:ud    r7.0<0;1,0>:ud   {Compacted,I@2}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r103.4<0;1,0>:d   0:w              
        add (8|M0)               r2.0<1>:ud    acc0.0<1;1,0>:ud  r5.7<0;1,0>:ud   {I@2}
        mul (8|M0)               acc0.0<1>:ud  r11.0<1;1,0>:ud   r5.12<0;1,0>:uw 
        mach (8|M0)              r13.0<1>:ud   r11.0<1;1,0>:ud   r5.6<0;1,0>:ud   {AccWrEn,Compacted}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r4.5<0;1,0>:ud    0xF:uw             
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r5.6<0;1,0>:ud    r2.0<2;1,0>:uw   {I@5}
        mach (8|M0)              r3.0<1>:d     r5.6<0;1,0>:ud    r2.0<1;1,0>:d   
        addc (8|M0)              r7.0<1>:ud    r11.0<1;1,0>:ud   0x8:ud              {AccWrEn,Compacted}
        mov (8|M0)               r78.0<1>:f    r15.0<0;1,0>:f                   {Compacted}
        add (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud  r2.0<1;1,0>:ud  
        mul (8|M0)               acc0.0<1>:ud  r7.0<1;1,0>:ud    r5.12<0;1,0>:uw  {I@2}
        mach (8|M0)              r10.0<1>:ud   r7.0<1;1,0>:ud    r5.6<0;1,0>:ud   {AccWrEn,Compacted}
        mov (8|M0)               r79.0<1>:d    r15.1<0;1,0>:d                  
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r5.6<0;1,0>:ud    r8.0<2;1,0>:uw   {I@5}
        mach (8|M0)              r14.0<1>:d    r5.6<0;1,0>:ud    r8.0<1;1,0>:d   
        mov (8|M0)               r80.0<1>:d    r15.2<0;1,0>:d                  
        mov (8|M0)               r81.0<1>:d    r15.3<0;1,0>:d                  
        mov (8|M0)               r82.0<1>:d    r15.4<0;1,0>:d                  
        mov (8|M0)               r83.0<1>:d    r15.5<0;1,0>:d                  
        mov (8|M0)               r84.0<1>:d    r15.6<0;1,0>:d                  
        mov (8|M0)               r85.0<1>:d    r15.7<0;1,0>:d                  
        mov (8|M0)               r70.0<1>:f    r15.0<0;1,0>:f                   {Compacted}
        mov (8|M0)               r71.0<1>:d    r15.1<0;1,0>:d                  
        mov (8|M0)               r72.0<1>:d    r15.2<0;1,0>:d                  
        mov (8|M0)               r73.0<1>:d    r15.3<0;1,0>:d                  
        mov (8|M0)               r74.0<1>:d    r15.4<0;1,0>:d                  
        mov (8|M0)               r75.0<1>:d    r15.5<0;1,0>:d                  
        mov (8|M0)               r76.0<1>:d    r15.6<0;1,0>:d                  
        mov (8|M0)               r77.0<1>:d    r15.7<0;1,0>:d                  
        mov (8|M0)               r62.0<1>:f    r15.0<0;1,0>:f                   {Compacted}
        mov (8|M0)               r63.0<1>:d    r15.1<0;1,0>:d                  
        mov (8|M0)               r64.0<1>:d    r15.2<0;1,0>:d                  
        mov (8|M0)               r65.0<1>:d    r15.3<0;1,0>:d                  
        mov (8|M0)               r66.0<1>:d    r15.4<0;1,0>:d                  
        mov (8|M0)               r67.0<1>:d    r15.5<0;1,0>:d                  
        mov (8|M0)               r68.0<1>:d    r15.6<0;1,0>:d                  
        mov (8|M0)               r69.0<1>:d    r15.7<0;1,0>:d                  
        mov (8|M0)               r54.0<1>:f    r15.0<0;1,0>:f                   {Compacted}
        mov (8|M0)               r55.0<1>:d    r15.1<0;1,0>:d                  
        mov (8|M0)               r56.0<1>:d    r15.2<0;1,0>:d                  
        mov (8|M0)               r57.0<1>:d    r15.3<0;1,0>:d                  
        mov (8|M0)               r58.0<1>:d    r15.4<0;1,0>:d                  
        mov (8|M0)               r59.0<1>:d    r15.5<0;1,0>:d                  
        mov (8|M0)               r60.0<1>:d    r15.6<0;1,0>:d                  
        mov (8|M0)               r61.0<1>:d    r15.7<0;1,0>:d                  
        mov (8|M0)               r46.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r47.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r48.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r49.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r50.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r51.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r52.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r53.0<1>:f    0.0:f                               {Compacted}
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
        mov (8|M0)               r45.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r22.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r23.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r24.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r25.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r26.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r27.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r28.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r29.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r5.2<1>:d     15:w                              
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r6.0<0;1,0>:ud    r5.3<0;1,0>:ud  
(W)     mov (1|M0)               r5.7<1>:d     r4.2<0;1,0>:d                   
(W)     mov (1|M0)               r4.5<1>:d     r4.0<0;1,0>:d                   
        mov (8|M0)               r110.0<1>:f   r12.0<1;1,0>:f                   {Compacted}
        add (8|M0)               r109.0<1>:d   r13.0<1;1,0>:d    r3.0<1;1,0>:d    {Compacted}
        mov (8|M0)               r108.0<1>:f   r9.0<1;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r5.6<1>:d     r4.3<0;1,0>:d                   
        add (8|M0)               r107.0<1>:d   r10.0<1;1,0>:d    r14.0<1;1,0>:d   {Compacted}
(W)     mov (1|M0)               r4.2<1>:f     0xF0F0F0F:f                               {I@5}
(W)     mov (1|M0)               r4.0<1>:d     r4.1<0;1,0>:d                   
(W)     mov (1|M0)               r4.1<1>:d     0:w                              
// Loop over k / 32 steps: the live token tiles' activations (A), then per column tile its 32 weights.
L4768:
(f0.0)  goto (8|M0)                          L8416                  L8416                
L4784:
(W)     shl (1|M0)               r2.0<1>:d     r4.1<0;1,0>:d     4:w               {Compacted,I@2}
        add (8|M0)               r20.0<1>:d    r2.0<0;1,0>:d     r104.0<1;1,0>:d  {Compacted,I@1}
        add (8|M0)               r3.0<1>:d     r106.0<0;1,0>:d   r20.0<1;1,0>:d   {Compacted,I@1}
        add3 (8|M0)              r12.0<1>:d    r106.0<0;0>:d     r20.0<1;0>:d      8:w               {F@3}
        shl (8|M0)               r6.0<1>:d     r3.0<1;1,0>:d     2:w               {Compacted,I@2}
        add (8|M0)               r15.0<1>:d    r106.1<0;1,0>:d   r20.0<1;1,0>:d   {Compacted}
        shl (8|M0)               r13.0<1>:d    r12.0<1;1,0>:d    2:w               {Compacted,I@3}
        addc (8|M0)              r7.0<1>:ud    r6.0<1;1,0>:ud    r4.5<0;1,0>:ud   {AccWrEn,Compacted,I@3}
        shr (8|M0)               r3.0<1>:ud    r3.0<1;1,0>:ud    30:w              
        shl (8|M0)               r18.0<1>:d    r15.0<1;1,0>:d    2:w               {Compacted,I@4}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r2.0<1>:ud    r13.0<1;1,0>:ud   r4.5<0;1,0>:ud   {AccWrEn,Compacted,I@5}
        shr (8|M0)               r12.0<1>:ud   r12.0<1;1,0>:ud   30:w              
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r3.0<1;0>:ud      r4.0<0>:ud       {I@3}
        add3 (8|M0)              r13.0<1>:d    r106.1<0;0>:d     r20.0<1;0>:d      8:w              
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
        addc (8|M0)              r3.0<1>:ud    r18.0<1;1,0>:ud   r4.5<0;1,0>:ud   {AccWrEn,Compacted}
// Load one activation dword (two FP16 values) of a token of tile 0; its offset is broadcast from its lane.
        send.ugm (8|M0)          r9       r10     null:0  0x0            0x04100580           {A@2,$14} // wr:2+0, rd:1; load.ugm.d32.a64
        shr (8|M0)               r15.0<1>:ud   r15.0<1;1,0>:ud   30:w              
        shl (8|M0)               r19.0<1>:d    r13.0<1;1,0>:d    2:w               {Compacted}
        add3 (8|M0)              r16.1<2>:ud   r14.0<1;0>:ud     r12.0<1;0>:ud     r4.0<0>:ud      
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r16.0<2>:d    r2.0<1;1,0>:d                   
        sync.nop                             null                             {Compacted,$14.src}
        add3 (8|M0)              r10.1<2>:ud   r7.0<1;0>:ud      r15.0<1;0>:ud     r4.0<0>:ud       {I@2}
// Load one activation dword (two FP16 values) of a token of tile 0; its offset is broadcast from its lane.
        send.ugm (8|M0)          r6       r16     null:0  0x0            0x04100580           {A@2,$15} // wr:2+0, rd:1; load.ugm.d32.a64
        addc (8|M0)              r2.0<1>:ud    r19.0<1;1,0>:ud   r4.5<0;1,0>:ud   {AccWrEn,Compacted}
        mov (8|M0)               r10.0<2>:d    r3.0<1;1,0>:d                   
        shr (8|M0)               r13.0<1>:ud   r13.0<1;1,0>:ud   30:w              
// Load one activation dword (two FP16 values) of a token of tile 0; its offset is broadcast from its lane.
        send.ugm (8|M0)          r8       r10     null:0  0x0            0x04100580           {A@2,$0} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M0)               r3.0<1>:d     r106.2<0;1,0>:d   r20.0<1;1,0>:d   {Compacted}
        sync.nop                             null                             {Compacted,$15.src}
        add3 (8|M0)              r16.1<2>:ud   r12.0<1;0>:ud     r13.0<1;0>:ud     r4.0<0>:ud       {I@2}
        mov (8|M0)               r16.0<2>:d    r2.0<1;1,0>:d                   
        shl (8|M0)               r7.0<1>:d     r3.0<1;1,0>:d     2:w               {Compacted,I@3}
// Load one activation dword (two FP16 values) of a token of tile 0; its offset is broadcast from its lane.
        send.ugm (8|M0)          r14      r16     null:0  0x0            0x04100580           {A@2,$1} // wr:2+0, rd:1; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$0.src}
        addc (8|M0)              r10.0<1>:ud   r7.0<1;1,0>:ud    r4.5<0;1,0>:ud   {AccWrEn,Compacted,I@1}
        add (8|M0)               r13.0<1>:d    r106.3<0;1,0>:d   r20.0<1;1,0>:d   {Compacted}
        shr (8|M0)               r3.0<1>:ud    r3.0<1;1,0>:ud    30:w              
        mov (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$1.src}
        shl (8|M0)               r16.0<1>:d    r13.0<1;1,0>:d    2:w               {Compacted,I@3}
        add3 (8|M0)              r18.1<2>:ud   r11.0<1;0>:ud     r3.0<1;0>:ud      r4.0<0>:ud       {I@2}
        add3 (8|M0)              r11.0<1>:d    r106.3<0;0>:d     r20.0<1;0>:d      8:w              
        mov (8|M0)               r18.0<2>:d    r10.0<1;1,0>:d                  
        shl (8|M0)               r17.0<1>:d    r11.0<1;1,0>:d    2:w               {Compacted,I@2}
// Load one activation dword (two FP16 values) of a token of tile 0; its offset is broadcast from its lane.
        send.ugm (8|M0)          r2       r18     null:0  0x0            0x04100580           {A@2,$2} // wr:2+0, rd:1; load.ugm.d32.a64
        shr (8|M0)               r13.0<1>:ud   r13.0<1;1,0>:ud   30:w              
        shr (8|M0)               r11.0<1>:ud   r11.0<1;1,0>:ud   30:w              
        mov (8|M0)               r70.0<1>:f    r9.0<1;1,0>:f                    {Compacted,$14.dst}
        add3 (8|M0)              r9.0<1>:d     r106.2<0;0>:d     r20.0<1;0>:d      8:w               {F@1}
        mov (8|M0)               r54.0<1>:f    r6.0<1;1,0>:f                    {Compacted,$15.dst}
        shl (8|M0)               r6.0<1>:d     r9.0<1;1,0>:d     2:w               {Compacted,A@1}
        shr (8|M0)               r9.0<1>:ud    r9.0<1;1,0>:ud    30:w              
        mov (8|M0)               r71.0<1>:f    r8.0<1;1,0>:f                    {Compacted,$0.dst}
        addc (8|M0)              r8.0<1>:ud    r6.0<1;1,0>:ud    r4.5<0;1,0>:ud   {AccWrEn,Compacted,A@1}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r3.0<1>:ud    r16.0<1;1,0>:ud   r4.5<0;1,0>:ud   {AccWrEn,Compacted}
        mov (8|M0)               r55.0<1>:f    r14.0<1;1,0>:f                   {Compacted,$1.dst}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r14.1<2>:ud   r12.0<1;0>:ud     r9.0<1;0>:ud      r4.0<0>:ud       {A@1}
        mov (8|M0)               r14.0<2>:d    r8.0<1;1,0>:d                   
        addc (8|M0)              r8.0<1>:ud    r17.0<1;1,0>:ud   r4.5<0;1,0>:ud   {AccWrEn,Compacted}
// Load one activation dword (two FP16 values) of a token of tile 0; its offset is broadcast from its lane.
        send.ugm (8|M0)          r7       r14     null:0  0x0            0x04100580           {A@2,$3} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r18.1<2>:ud   r10.0<1;0>:ud     r13.0<1;0>:ud     r4.0<0>:ud       {$2.src}
        mov (8|M0)               r18.0<2>:d    r3.0<1;1,0>:d                   
        sync.nop                             null                             {Compacted,$3.src}
        add3 (8|M0)              r14.1<2>:ud   r9.0<1;0>:ud      r11.0<1;0>:ud     r4.0<0>:ud       {I@3}
        mov (8|M0)               r14.0<2>:d    r8.0<1;1,0>:d                   
// Load one activation dword (two FP16 values) of a token of tile 0; its offset is broadcast from its lane.
        send.ugm (8|M0)          r6       r18     null:0  0x0            0x04100580           {A@3,$4} // wr:2+0, rd:1; load.ugm.d32.a64
// Load one activation dword (two FP16 values) of a token of tile 0; its offset is broadcast from its lane.
        send.ugm (8|M0)          r12      r14     null:0  0x0            0x04100580           {A@1,$5} // wr:2+0, rd:1; load.ugm.d32.a64
        add (8|M0)               r3.0<1>:d     r106.4<0;1,0>:d   r20.0<1;1,0>:d   {Compacted}
        mov (8|M0)               r72.0<1>:f    r2.0<1;1,0>:f                    {Compacted,$2.dst}
        shl (8|M0)               r10.0<1>:d    r3.0<1;1,0>:d     2:w               {Compacted,I@1}
        add3 (8|M0)              r2.0<1>:d     r106.4<0;0>:d     r20.0<1;0>:d      8:w               {F@1}
        addc (8|M0)              r13.0<1>:ud   r10.0<1;1,0>:ud   r4.5<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        shr (8|M0)               r3.0<1>:ud    r3.0<1;1,0>:ud    30:w              
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M0)               r11.0<1>:d    r106.5<0;1,0>:d   r20.0<1;1,0>:d   {Compacted}
        sync.nop                             null                             {Compacted,$4.src}
        add3 (8|M0)              r18.1<2>:ud   r16.0<1;0>:ud     r3.0<1;0>:ud      r4.0<0>:ud       {I@2}
        mov (8|M0)               r18.0<2>:d    r13.0<1;1,0>:d                  
// Load one activation dword (two FP16 values) of a token of tile 0; its offset is broadcast from its lane.
        send.ugm (8|M0)          r8       r18     null:0  0x0            0x04100580           {A@1,$6} // wr:2+0, rd:1; load.ugm.d32.a64
        add3 (8|M0)              r18.0<1>:d    r106.5<0;0>:d     r20.0<1;0>:d      8:w               {$6.src}
        shl (8|M0)               r19.0<1>:d    r18.0<1;1,0>:d    2:w               {Compacted,I@1}
        shr (8|M0)               r18.0<1>:ud   r18.0<1;1,0>:ud   30:w              
        mov (8|M0)               r56.0<1>:f    r7.0<1;1,0>:f                    {Compacted,$3.dst}
        shl (8|M0)               r7.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,F@1}
        shr (8|M0)               r2.0<1>:ud    r2.0<1;1,0>:ud    30:w              
        mov (8|M0)               r73.0<1>:f    r6.0<1;1,0>:f                    {Compacted,$4.dst}
        mov (8|M0)               r57.0<1>:f    r12.0<1;1,0>:f                   {Compacted,$5.dst}
        addc (8|M0)              r6.0<1>:ud    r7.0<1;1,0>:ud    r4.5<0;1,0>:ud   {AccWrEn,Compacted,A@2}
        shl (8|M0)               r12.0<1>:d    r11.0<1;1,0>:d    2:w               {Compacted,F@1}
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r3.0<1>:ud    r12.0<1;1,0>:ud   r4.5<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        shr (8|M0)               r11.0<1>:ud   r11.0<1;1,0>:ud   30:w              
        add3 (8|M0)              r14.1<2>:ud   r9.0<1;0>:ud      r2.0<1;0>:ud      r4.0<0>:ud       {I@3}
        mov (8|M0)               r13.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r2.0<1>:ud    r19.0<1;1,0>:ud   r4.5<0;1,0>:ud   {AccWrEn,Compacted}
        mov (8|M0)               r14.0<2>:d    r6.0<1;1,0>:d                   
        add3 (8|M0)              r16.1<2>:ud   r13.0<1;0>:ud     r11.0<1;0>:ud     r4.0<0>:ud       {I@3}
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r16.0<2>:d    r3.0<1;1,0>:d                   
// Load one activation dword (two FP16 values) of a token of tile 0; its offset is broadcast from its lane.
        send.ugm (8|M0)          r10      r14     null:0  0x0            0x04100580           {A@4,$7} // wr:2+0, rd:1; load.ugm.d32.a64
// Load one activation dword (two FP16 values) of a token of tile 0; its offset is broadcast from its lane.
        send.ugm (8|M0)          r7       r16     null:0  0x0            0x04100580           {A@1,$8} // wr:2+0, rd:1; load.ugm.d32.a64
        add3 (8|M0)              r14.1<2>:ud   r6.0<1;0>:ud      r18.0<1;0>:ud     r4.0<0>:ud       {$7.src}
        mov (8|M0)               r14.0<2>:d    r2.0<1;1,0>:d                   
        add (8|M0)               r3.0<1>:d     r106.6<0;1,0>:d   r20.0<1;1,0>:d   {Compacted}
// Load one activation dword (two FP16 values) of a token of tile 0; its offset is broadcast from its lane.
        send.ugm (8|M0)          r9       r14     null:0  0x0            0x04100580           {A@2,$9} // wr:2+0, rd:1; load.ugm.d32.a64
        shl (8|M0)               r11.0<1>:d    r3.0<1;1,0>:d     2:w               {Compacted,I@1}
        add3 (8|M0)              r6.0<1>:d     r106.6<0;0>:d     r20.0<1;0>:d      8:w              
        addc (8|M0)              r12.0<1>:ud   r11.0<1;1,0>:ud   r4.5<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               r74.0<1>:f    r8.0<1;1,0>:f                    {Compacted,$6.dst}
        shr (8|M0)               r3.0<1>:ud    r3.0<1;1,0>:ud    30:w              
        add (8|M0)               r11.0<1>:d    r106.7<0;1,0>:d   r20.0<1;1,0>:d   {Compacted}
        mov (8|M0)               r13.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        shl (8|M0)               r8.0<1>:d     r6.0<1;1,0>:d     2:w               {Compacted,A@1}
        shl (8|M0)               r18.0<1>:d    r11.0<1;1,0>:d    2:w               {Compacted,I@3}
        sync.nop                             null                             {Compacted,$8.src}
        add3 (8|M0)              r16.1<2>:ud   r13.0<1;0>:ud     r3.0<1;0>:ud      r4.0<0>:ud       {I@3}
        add3 (8|M0)              r13.0<1>:d    r106.7<0;0>:d     r20.0<1;0>:d      8:w              
        shr (8|M0)               r6.0<1>:ud    r6.0<1;1,0>:ud    30:w              
        shl (8|M0)               r19.0<1>:d    r13.0<1;1,0>:d    2:w               {Compacted,I@2}
        mov (8|M0)               r16.0<2>:d    r12.0<1;1,0>:d                  
        shr (8|M0)               r11.0<1>:ud   r11.0<1;1,0>:ud   30:w              
        shr (8|M0)               r13.0<1>:ud   r13.0<1;1,0>:ud   30:w              
// Load one activation dword (two FP16 values) of a token of tile 0; its offset is broadcast from its lane.
        send.ugm (8|M0)          r2       r16     null:0  0x0            0x04100580           {A@3,$10} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r58.0<1>:f    r10.0<1;1,0>:f                   {Compacted,$7.dst}
        mov (8|M0)               r75.0<1>:f    r7.0<1;1,0>:f                    {Compacted,$8.dst}
        addc (8|M0)              r7.0<1>:ud    r8.0<1;1,0>:ud    r4.5<0;1,0>:ud   {AccWrEn,Compacted,F@1}
        mov (8|M0)               r59.0<1>:f    r9.0<1;1,0>:f                    {Compacted,$9.dst}
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,F@1}
        addc (8|M0)              r3.0<1>:ud    r18.0<1;1,0>:ud   r4.5<0;1,0>:ud   {AccWrEn,Compacted}
        add3 (8|M0)              r14.1<2>:ud   r9.0<1;0>:ud      r6.0<1;0>:ud      r4.0<0>:ud       {I@2}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r6.0<1>:ud    r19.0<1;1,0>:ud   r4.5<0;1,0>:ud   {AccWrEn,Compacted}
        mov (8|M0)               r14.0<2>:d    r7.0<1;1,0>:d                   
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
// Load one activation dword (two FP16 values) of a token of tile 0; its offset is broadcast from its lane.
        send.ugm (8|M0)          r10      r14     null:0  0x0            0x04100580           {A@2,$11} // wr:2+0, rd:1; load.ugm.d32.a64
        add3 (8|M0)              r16.1<2>:ud   r12.0<1;0>:ud     r11.0<1;0>:ud     r4.0<0>:ud       {$10.src}
        sync.nop                             null                             {Compacted,$11.src}
        add3 (8|M0)              r14.1<2>:ud   r7.0<1;0>:ud      r13.0<1;0>:ud     r4.0<0>:ud       {I@2}
        mov (8|M0)               r16.0<2>:d    r3.0<1;1,0>:d                   
        mov (8|M0)               r14.0<2>:d    r6.0<1;1,0>:d                   
// Load one activation dword (two FP16 values) of a token of tile 0; its offset is broadcast from its lane.
        send.ugm (8|M0)          r8       r16     null:0  0x0            0x04100580           {A@2,$12} // wr:2+0, rd:1; load.ugm.d32.a64
// Load one activation dword (two FP16 values) of a token of tile 0; its offset is broadcast from its lane.
        send.ugm (8|M0)          r9       r14     null:0  0x0            0x04100580           {A@1,$13} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r76.0<1>:f    r2.0<1;1,0>:f                    {Compacted,$10.dst}
        mov (8|M0)               r60.0<1>:f    r10.0<1;1,0>:f                   {Compacted,$11.dst}
        mov (8|M0)               r77.0<1>:f    r8.0<1;1,0>:f                    {Compacted,$12.dst}
        mov (8|M0)               r61.0<1>:f    r9.0<1;1,0>:f                    {Compacted,$13.dst}
// Skip token tile 1 when the list has no token in it.
(~f1.1) goto (8|M0)                          L8416                  L8416                
L6608:
        add (8|M0)               r2.0<1>:d     r105.0<0;1,0>:d   r20.0<1;1,0>:d   {Compacted,F@4}
        add3 (8|M0)              r11.0<1>:d    r105.0<0;0>:d     r20.0<1;0>:d      8:w              
        shl (8|M0)               r3.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@2}
        add (8|M0)               r15.0<1>:d    r105.1<0;1,0>:d   r20.0<1;1,0>:d   {Compacted}
        shl (8|M0)               r12.0<1>:d    r11.0<1;1,0>:d    2:w               {Compacted,I@3}
        addc (8|M0)              r6.0<1>:ud    r3.0<1;1,0>:ud    r4.5<0;1,0>:ud   {AccWrEn,Compacted,I@3}
        shr (8|M0)               r2.0<1>:ud    r2.0<1;1,0>:ud    30:w              
        shl (8|M0)               r18.0<1>:d    r15.0<1;1,0>:d    2:w               {Compacted,I@4}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r13.0<1>:ud   r12.0<1;1,0>:ud   r4.5<0;1,0>:ud   {AccWrEn,Compacted,I@5}
        shr (8|M0)               r11.0<1>:ud   r11.0<1;1,0>:ud   30:w              
        add3 (8|M0)              r8.1<2>:ud    r7.0<1;0>:ud      r2.0<1;0>:ud      r4.0<0>:ud       {A@1}
        add3 (8|M0)              r12.0<1>:d    r105.1<0;0>:d     r20.0<1;0>:d      8:w              
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r8.0<2>:d     r6.0<1;1,0>:d                   
        addc (8|M0)              r2.0<1>:ud    r18.0<1;1,0>:ud   r4.5<0;1,0>:ud   {AccWrEn,Compacted}
// Load one activation dword (two FP16 values) of a token of tile 1.
        send.ugm (8|M0)          r10      r8      null:0  0x0            0x04100580           {A@2,$14} // wr:2+0, rd:1; load.ugm.d32.a64
        shr (8|M0)               r15.0<1>:ud   r15.0<1;1,0>:ud   30:w              
        shl (8|M0)               r19.0<1>:d    r12.0<1;1,0>:d    2:w               {Compacted}
        add3 (8|M0)              r16.1<2>:ud   r14.0<1;0>:ud     r11.0<1;0>:ud     r4.0<0>:ud      
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r16.0<2>:d    r13.0<1;1,0>:d                  
        addc (8|M0)              r11.0<1>:ud   r19.0<1;1,0>:ud   r4.5<0;1,0>:ud   {AccWrEn,Compacted,I@4}
// Load one activation dword (two FP16 values) of a token of tile 1.
        send.ugm (8|M0)          r3       r16     null:0  0x0            0x04100580           {A@2,$15} // wr:2+0, rd:1; load.ugm.d32.a64
        add3 (8|M0)              r8.1<2>:ud    r6.0<1;0>:ud      r15.0<1;0>:ud     r4.0<0>:ud       {$14.src}
        mov (8|M0)               r8.0<2>:d     r2.0<1;1,0>:d                   
        shr (8|M0)               r12.0<1>:ud   r12.0<1;1,0>:ud   30:w              
// Load one activation dword (two FP16 values) of a token of tile 1.
        send.ugm (8|M0)          r7       r8      null:0  0x0            0x04100580           {A@2,$0} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r13.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M0)               r2.0<1>:d     r105.2<0;1,0>:d   r20.0<1;1,0>:d   {Compacted}
        sync.nop                             null                             {Compacted,$15.src}
        add3 (8|M0)              r16.1<2>:ud   r13.0<1;0>:ud     r12.0<1;0>:ud     r4.0<0>:ud       {I@2}
        mov (8|M0)               r16.0<2>:d    r11.0<1;1,0>:d                  
        shl (8|M0)               r6.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@3}
// Load one activation dword (two FP16 values) of a token of tile 1.
        send.ugm (8|M0)          r14      r16     null:0  0x0            0x04100580           {A@2,$1} // wr:2+0, rd:1; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$0.src}
        addc (8|M0)              r8.0<1>:ud    r6.0<1;1,0>:ud    r4.5<0;1,0>:ud   {AccWrEn,Compacted,I@1}
        add (8|M0)               r13.0<1>:d    r105.3<0;1,0>:d   r20.0<1;1,0>:d   {Compacted}
        shr (8|M0)               r2.0<1>:ud    r2.0<1;1,0>:ud    30:w              
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$1.src}
        shl (8|M0)               r16.0<1>:d    r13.0<1;1,0>:d    2:w               {Compacted,I@3}
        add3 (8|M0)              r18.1<2>:ud   r9.0<1;0>:ud      r2.0<1;0>:ud      r4.0<0>:ud       {I@2}
        add3 (8|M0)              r9.0<1>:d     r105.3<0;0>:d     r20.0<1;0>:d      8:w              
        mov (8|M0)               r18.0<2>:d    r8.0<1;1,0>:d                   
        shl (8|M0)               r17.0<1>:d    r9.0<1;1,0>:d     2:w               {Compacted,I@2}
        shr (8|M0)               r13.0<1>:ud   r13.0<1;1,0>:ud   30:w              
        shr (8|M0)               r9.0<1>:ud    r9.0<1;1,0>:ud    30:w              
// Load one activation dword (two FP16 values) of a token of tile 1.
        send.ugm (8|M0)          r11      r18     null:0  0x0            0x04100580           {A@4,$2} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r78.0<1>:f    r10.0<1;1,0>:f                   {Compacted,$14.dst}
        add3 (8|M0)              r10.0<1>:d    r105.2<0;0>:d     r20.0<1;0>:d      8:w               {F@1}
        mov (8|M0)               r62.0<1>:f    r3.0<1;1,0>:f                    {Compacted,$15.dst}
        shl (8|M0)               r3.0<1>:d     r10.0<1;1,0>:d    2:w               {Compacted,A@1}
        shr (8|M0)               r10.0<1>:ud   r10.0<1;1,0>:ud   30:w              
        mov (8|M0)               r79.0<1>:f    r7.0<1;1,0>:f                    {Compacted,$0.dst}
        addc (8|M0)              r7.0<1>:ud    r3.0<1;1,0>:ud    r4.5<0;1,0>:ud   {AccWrEn,Compacted,A@1}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r2.0<1>:ud    r16.0<1;1,0>:ud   r4.5<0;1,0>:ud   {AccWrEn,Compacted}
        mov (8|M0)               r63.0<1>:f    r14.0<1;1,0>:f                   {Compacted,$1.dst}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r14.1<2>:ud   r12.0<1;0>:ud     r10.0<1;0>:ud     r4.0<0>:ud       {A@1}
        mov (8|M0)               r14.0<2>:d    r7.0<1;1,0>:d                   
        addc (8|M0)              r7.0<1>:ud    r17.0<1;1,0>:ud   r4.5<0;1,0>:ud   {AccWrEn,Compacted}
// Load one activation dword (two FP16 values) of a token of tile 1.
        send.ugm (8|M0)          r6       r14     null:0  0x0            0x04100580           {A@2,$3} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r18.1<2>:ud   r8.0<1;0>:ud      r13.0<1;0>:ud     r4.0<0>:ud       {$2.src}
        mov (8|M0)               r18.0<2>:d    r2.0<1;1,0>:d                   
        sync.nop                             null                             {Compacted,$3.src}
        add3 (8|M0)              r14.1<2>:ud   r10.0<1;0>:ud     r9.0<1;0>:ud      r4.0<0>:ud       {I@3}
        mov (8|M0)               r14.0<2>:d    r7.0<1;1,0>:d                   
// Load one activation dword (two FP16 values) of a token of tile 1.
        send.ugm (8|M0)          r3       r18     null:0  0x0            0x04100580           {A@3,$4} // wr:2+0, rd:1; load.ugm.d32.a64
// Load one activation dword (two FP16 values) of a token of tile 1.
        send.ugm (8|M0)          r12      r14     null:0  0x0            0x04100580           {A@1,$5} // wr:2+0, rd:1; load.ugm.d32.a64
        add (8|M0)               r2.0<1>:d     r105.4<0;1,0>:d   r20.0<1;1,0>:d   {Compacted}
        add3 (8|M0)              r9.0<1>:d     r105.4<0;0>:d     r20.0<1;0>:d      8:w              
        shl (8|M0)               r8.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@2}
        mov (8|M0)               r80.0<1>:f    r11.0<1;1,0>:f                   {Compacted,$2.dst}
        addc (8|M0)              r13.0<1>:ud   r8.0<1;1,0>:ud    r4.5<0;1,0>:ud   {AccWrEn,Compacted,I@1}
        add (8|M0)               r11.0<1>:d    r105.5<0;1,0>:d   r20.0<1;1,0>:d   {Compacted,F@1}
        shr (8|M0)               r2.0<1>:ud    r2.0<1;1,0>:ud    30:w              
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$4.src}
        add3 (8|M0)              r18.1<2>:ud   r16.0<1;0>:ud     r2.0<1;0>:ud      r4.0<0>:ud       {I@1}
        mov (8|M0)               r18.0<2>:d    r13.0<1;1,0>:d                  
// Load one activation dword (two FP16 values) of a token of tile 1.
        send.ugm (8|M0)          r7       r18     null:0  0x0            0x04100580           {A@1,$6} // wr:2+0, rd:1; load.ugm.d32.a64
        add3 (8|M0)              r18.0<1>:d    r105.5<0;0>:d     r20.0<1;0>:d      8:w               {$6.src}
        shl (8|M0)               r19.0<1>:d    r18.0<1;1,0>:d    2:w               {Compacted,I@1}
        shr (8|M0)               r18.0<1>:ud   r18.0<1;1,0>:ud   30:w              
        mov (8|M0)               r64.0<1>:f    r6.0<1;1,0>:f                    {Compacted,$3.dst}
        shl (8|M0)               r6.0<1>:d     r9.0<1;1,0>:d     2:w               {Compacted,F@1}
        shr (8|M0)               r9.0<1>:ud    r9.0<1;1,0>:ud    30:w              
        mov (8|M0)               r81.0<1>:f    r3.0<1;1,0>:f                    {Compacted,$4.dst}
        mov (8|M0)               r65.0<1>:f    r12.0<1;1,0>:f                   {Compacted,$5.dst}
        addc (8|M0)              r3.0<1>:ud    r6.0<1;1,0>:ud    r4.5<0;1,0>:ud   {AccWrEn,Compacted,A@2}
        shl (8|M0)               r12.0<1>:d    r11.0<1;1,0>:d    2:w               {Compacted,F@1}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r2.0<1>:ud    r12.0<1;1,0>:ud   r4.5<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        shr (8|M0)               r11.0<1>:ud   r11.0<1;1,0>:ud   30:w              
        add3 (8|M0)              r14.1<2>:ud   r10.0<1;0>:ud     r9.0<1;0>:ud      r4.0<0>:ud       {I@3}
        mov (8|M0)               r13.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r14.0<2>:d    r3.0<1;1,0>:d                   
        add3 (8|M0)              r16.1<2>:ud   r13.0<1;0>:ud     r11.0<1;0>:ud     r4.0<0>:ud       {I@2}
// Load one activation dword (two FP16 values) of a token of tile 1.
        send.ugm (8|M0)          r8       r14     null:0  0x0            0x04100580           {A@2,$7} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r16.0<2>:d    r2.0<1;1,0>:d                   
        addc (8|M0)              r3.0<1>:ud    r19.0<1;1,0>:ud   r4.5<0;1,0>:ud   {AccWrEn,Compacted}
// Load one activation dword (two FP16 values) of a token of tile 1.
        send.ugm (8|M0)          r6       r16     null:0  0x0            0x04100580           {A@2,$8} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M0)               r2.0<1>:d     r105.6<0;1,0>:d   r20.0<1;1,0>:d   {Compacted}
        sync.nop                             null                             {Compacted,$7.src}
        add3 (8|M0)              r14.1<2>:ud   r9.0<1;0>:ud      r18.0<1;0>:ud     r4.0<0>:ud       {I@2}
        mov (8|M0)               r14.0<2>:d    r3.0<1;1,0>:d                   
        shl (8|M0)               r11.0<1>:d    r2.0<1;1,0>:d     2:w               {Compacted,I@3}
// Load one activation dword (two FP16 values) of a token of tile 1.
        send.ugm (8|M0)          r10      r14     null:0  0x0            0x04100580           {A@2,$9} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r82.0<1>:f    r7.0<1;1,0>:f                    {Compacted,$6.dst}
        addc (8|M0)              r12.0<1>:ud   r11.0<1;1,0>:ud   r4.5<0;1,0>:ud   {AccWrEn,Compacted,I@1}
        add3 (8|M0)              r7.0<1>:d     r105.6<0;0>:d     r20.0<1;0>:d      8:w               {F@1}
        shr (8|M0)               r2.0<1>:ud    r2.0<1;1,0>:ud    30:w              
        add (8|M0)               r11.0<1>:d    r105.7<0;1,0>:d   r20.0<1;1,0>:d   {Compacted}
        mov (8|M0)               r13.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        shl (8|M0)               r18.0<1>:d    r11.0<1;1,0>:d    2:w               {Compacted,I@2}
        sync.nop                             null                             {Compacted,$8.src}
        add3 (8|M0)              r16.1<2>:ud   r13.0<1;0>:ud     r2.0<1;0>:ud      r4.0<0>:ud       {I@2}
        add3 (8|M0)              r13.0<1>:d    r105.7<0;0>:d     r20.0<1;0>:d      8:w              
        mov (8|M0)               r16.0<2>:d    r12.0<1;1,0>:d                  
        shl (8|M0)               r19.0<1>:d    r13.0<1;1,0>:d    2:w               {Compacted,I@2}
        shr (8|M0)               r11.0<1>:ud   r11.0<1;1,0>:ud   30:w              
        shr (8|M0)               r13.0<1>:ud   r13.0<1;1,0>:ud   30:w              
// Load one activation dword (two FP16 values) of a token of tile 1.
        send.ugm (8|M0)          r3       r16     null:0  0x0            0x04100580           {A@4,$10} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r66.0<1>:f    r8.0<1;1,0>:f                    {Compacted,$7.dst}
        shl (8|M0)               r8.0<1>:d     r7.0<1;1,0>:d     2:w               {Compacted,F@1}
        shr (8|M0)               r7.0<1>:ud    r7.0<1;1,0>:ud    30:w              
        mov (8|M0)               r83.0<1>:f    r6.0<1;1,0>:f                    {Compacted,$8.dst}
        addc (8|M0)              r6.0<1>:ud    r8.0<1;1,0>:ud    r4.5<0;1,0>:ud   {AccWrEn,Compacted,A@1}
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r2.0<1>:ud    r18.0<1;1,0>:ud   r4.5<0;1,0>:ud   {AccWrEn,Compacted}
        sync.nop                             null                             {Compacted,$9.src}
        add3 (8|M0)              r14.1<2>:ud   r9.0<1;0>:ud      r7.0<1;0>:ud      r4.0<0>:ud       {I@2}
        mov (8|M0)               r14.0<2>:d    r6.0<1;1,0>:d                   
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r6.0<1>:ud    r19.0<1;1,0>:ud   r4.5<0;1,0>:ud   {AccWrEn,Compacted}
        mov (8|M0)               r67.0<1>:f    r10.0<1;1,0>:f                   {Compacted,$9.dst}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
// Load one activation dword (two FP16 values) of a token of tile 1.
        send.ugm (8|M0)          r10      r14     null:0  0x0            0x04100580           {A@1,$11} // wr:2+0, rd:1; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$10.src}
        add3 (8|M0)              r16.1<2>:ud   r12.0<1;0>:ud     r11.0<1;0>:ud     r4.0<0>:ud       {I@3}
        sync.nop                             null                             {Compacted,$11.src}
        add3 (8|M0)              r14.1<2>:ud   r7.0<1;0>:ud      r13.0<1;0>:ud     r4.0<0>:ud       {I@2}
        mov (8|M0)               r16.0<2>:d    r2.0<1;1,0>:d                   
        mov (8|M0)               r14.0<2>:d    r6.0<1;1,0>:d                   
// Load one activation dword (two FP16 values) of a token of tile 1.
        send.ugm (8|M0)          r8       r16     null:0  0x0            0x04100580           {A@2,$12} // wr:2+0, rd:1; load.ugm.d32.a64
// Load one activation dword (two FP16 values) of a token of tile 1.
        send.ugm (8|M0)          r9       r14     null:0  0x0            0x04100580           {A@1,$13} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r84.0<1>:f    r3.0<1;1,0>:f                    {Compacted,$10.dst}
        mov (8|M0)               r68.0<1>:f    r10.0<1;1,0>:f                   {Compacted,$11.dst}
        mov (8|M0)               r85.0<1>:f    r8.0<1;1,0>:f                    {Compacted,$12.dst}
        mov (8|M0)               r69.0<1>:f    r9.0<1;1,0>:f                    {Compacted,$13.dst}
L8416:
        join (8|M0)                          L12184                                
L8432:
(W)     shr (1|M0)               r2.1<1>:ud    r4.1<0;1,0>:ud    3:w              
(W)     and (1|M0)               r2.0<1>:d     r4.1<0;1,0>:d     7:w               {Compacted}
(W)     mul (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     136:w               {Compacted,A@2}
(W)     shl (1|M0)               r5.4<1>:d     r2.0<0;1,0>:d     4:w               {Compacted,I@2}
(W)     addc (1|M0)              r113.0<1>:ud  r5.7<0;1,0>:ud    r3.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     shl (1|M0)               r4.7<1>:d     r2.0<0;1,0>:d     2:w               {Compacted}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r8.0<1>:ud    r113.0<0;1,0>:ud  r110.0<1;1,0>:ud {AccWrEn,Compacted,A@2}
(W)     add (1|M0)               r5.5<1>:ud    r6.0<0;1,0>:ud    r5.6<0;1,0>:ud   {I@2}
(W)     shl (1|M0)               r4.3<1>:d     r2.0<0;1,0>:d     1:w               {Compacted}
        add3 (8|M0)              r6.0<1>:ud    acc0.0<1;0>:ud    r5.5<0;0>:ud      r109.0<1>:ud     {I@2}
        addc (8|M0)              r11.0<1>:ud   r8.0<1;1,0>:ud    0x2:ud              {AccWrEn,Compacted}
        add (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud  r6.0<1;1,0>:ud   {I@2}
        addc (8|M0)              r13.0<1>:ud   r8.0<1;1,0>:ud    0x4:ud              {AccWrEn,Compacted}
        add (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud  r6.0<1;1,0>:ud  
        addc (8|M0)              r3.0<1>:ud    r8.0<1;1,0>:ud    0x8:ud              {AccWrEn,Compacted}
        add (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud  r6.0<1;1,0>:ud  
        addc (8|M0)              r17.0<1>:ud   r3.0<1;1,0>:ud    r5.4<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        add (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud  r7.0<1;1,0>:ud   {I@2}
// Skip a column tile past n.
(f0.0)  goto (8|M0)                          L10312                  L10312                
L8664:
        mov (8|M0)               r14.0<2>:d    r17.0<1;1,0>:d                   {I@3}
        mov (8|M0)               r14.1<2>:d    r16.0<1;1,0>:d                   {I@3}
        mov (8|M0)               r2.0<2>:d     r8.0<1;1,0>:d                   
// Load the sub-block's 16 nibble bytes (4 dwords per lane).
        send.ugm (8|M0)          r16      r14     null:0  0x0            0x04403580           {A@2,$14} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r8.0<2>:d     r11.0<1;1,0>:d                   {F@1}
        mov (8|M0)               r8.1<2>:d     r10.0<1;1,0>:d                  
        mov (8|M0)               r10.0<2>:d    r13.0<1;1,0>:d                  
// Load d (half) of the tile's block.
        send.ugm (8|M0)          r7       r8      null:0  0x0            0x04100B80           {A@2,$15} // wr:2+0, rd:1; load.ugm.d16u32.a64
        mov (8|M0)               r10.1<2>:d    r12.0<1;1,0>:d                  
        mov (8|M0)               r2.1<2>:d     r6.0<1;1,0>:d                   
// Load the 4 bytes of low scale nibbles.
        send.ugm (8|M0)          r12      r10     null:0  0x0            0x04100580           {A@2,$0} // wr:2+0, rd:1; load.ugm.d32.a64
// Load the 16 high scale bits.
        send.ugm (8|M0)          r6       r2      null:0  0x0            0x04100B80           {A@1,$1} // wr:2+0, rd:1; load.ugm.d16u32.a64
        and (8|M0)               r13.0<1>:d    r16.0<1;1,0>:d    252645135:d               {$14.dst}
        shr (8|M0)               r20.0<1>:ud   r16.0<1;1,0>:ud   4:w              
        shr (8|M0)               acc0.0<1>:ud  r13.0<1;1,0>:ud   4:w               {I@2}
        and (8|M0)               r21.0<1>:d    r20.0<1;1,0>:d    252645135:d               {I@2}
        shr (8|M0)               r11.0<1>:ud   r17.0<1;1,0>:ud   4:w               {$0.src}
        bfn.0xEA (8|M0)          r13.0<1>:ud   acc0.0<1;0>:ud    r16.0<1;0>:ud     r4.2<0>:ud       // s0|s1&s2
        shr (8|M0)               acc0.0<1>:ud  r21.0<1;1,0>:ud   4:w               {I@3}
        and (8|M0)               r14.0<1>:d    r11.0<1;1,0>:d    252645135:d               {I@3}
        sync.nop                             null                             {Compacted,$1.src}
        shl (8|M0)               r3.0<1>:d     r13.0<1;1,0>:d    2:w               {Compacted,I@3}
        bfn.0xEA (8|M0)          r2.0<1>:ud    acc0.0<1;0>:ud    r20.0<1;0>:ud     r4.2<0>:ud       // s0|s1&s2
        and (8|M0)               r10.0<1>:d    r17.0<1;1,0>:d    252645135:d              
        shr (8|M0)               acc0.0<1>:ud  r14.0<1;1,0>:ud   4:w               {I@4}
        and (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     1020:w               {Compacted,I@4}
        sync.nop                             null                             {Compacted,$15.src}
        shl (8|M0)               r8.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@4}
        shr (8|M0)               r9.0<1>:ud    r2.0<1;1,0>:ud    14:w              
// SLM gather pairs[two nibbles]: one dword of B (two FP16 weights).
        send.slm (8|M0)          r114     r3      null:0  0x0            0x02100500           {A@3,$2} // wr:1+0, rd:1; load.slm.d32.a32
        shr (8|M0)               r13.0<1>:ud   r13.0<1;1,0>:ud   14:w              
        shr (8|M0)               acc2.0<1>:ud  r10.0<1;1,0>:ud   4:w              
        and (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     1020:w               {Compacted,I@4}
        and (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     1020:w               {Compacted,I@4}
        bfn.0xEA (8|M0)          r3.0<1>:ud    acc0.0<1;0>:ud    r11.0<1;0>:ud     r4.2<0>:ud       {$2.src} // s0|s1&s2
// SLM gather pairs[two nibbles]: one dword of B (two FP16 weights).
        send.slm (8|M0)          r94      r8      null:0  0x0            0x02100500           {A@3,$3} // wr:1+0, rd:1; load.slm.d32.a32
// SLM gather pairs[two nibbles]: one dword of B (two FP16 weights).
        send.slm (8|M0)          r95      r9      null:0  0x0            0x02100500           {A@2,$4} // wr:1+0, rd:1; load.slm.d32.a32
        and (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    1020:w               {Compacted}
        bfn.0xEA (8|M0)          r10.0<1>:ud   acc2.0<1;0>:ud    r17.0<1;0>:ud     r4.2<0>:ud       // s0|s1&s2
        sync.nop                             null                             {Compacted,$3.src}
        shr (8|M0)               r8.0<1>:ud    r3.0<1;1,0>:ud    14:w               {I@3}
        and (8|M0)               r9.0<1>:d     r18.0<1;1,0>:d    252645135:d               {$4.src}
// SLM gather pairs[two nibbles]: one dword of B (two FP16 weights).
        send.slm (8|M0)          r115     r13     null:0  0x0            0x02100500           {A@4,$5} // wr:1+0, rd:1; load.slm.d32.a32
        and (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     1020:w               {Compacted,I@2}
        shl (8|M0)               r13.0<1>:d    r10.0<1;1,0>:d    2:w               {Compacted,$5.src}
        shr (8|M0)               acc0.0<1>:ud  r9.0<1;1,0>:ud    4:w               {I@3}
// SLM gather pairs[two nibbles]: one dword of B (two FP16 weights).
        send.slm (8|M0)          r97      r8      null:0  0x0            0x02100500           {A@3,$6} // wr:1+0, rd:1; load.slm.d32.a32
        and (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    1020:w               {Compacted,I@2}
        bfn.0xEA (8|M0)          r9.0<1>:ud    acc0.0<1;0>:ud    r18.0<1;0>:ud     r4.2<0>:ud       // s0|s1&s2
        and (8|M0)               r8.0<1>:d     r19.0<1;1,0>:d    252645135:d               {$6.src}
// SLM gather pairs[two nibbles]: one dword of B (two FP16 weights).
        send.slm (8|M0)          r116     r13     null:0  0x0            0x02100500           {A@3,$7} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$7.src}
        shl (8|M0)               r13.0<1>:d    r9.0<1;1,0>:d     2:w               {Compacted,I@2}
        shr (8|M0)               acc0.0<1>:ud  r8.0<1;1,0>:ud    4:w               {I@2}
        shr (8|M0)               r11.0<1>:ud   r18.0<1;1,0>:ud   4:w              
        and (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    1020:w               {Compacted,I@3}
        bfn.0xEA (8|M0)          r8.0<1>:ud    acc0.0<1;0>:ud    r19.0<1;0>:ud     r4.2<0>:ud       // s0|s1&s2
        shr (8|M0)               r10.0<1>:ud   r10.0<1;1,0>:ud   14:w              
        and (8|M0)               r14.0<1>:d    r11.0<1;1,0>:d    252645135:d               {I@4}
// SLM gather pairs[two nibbles]: one dword of B (two FP16 weights).
        send.slm (8|M0)          r118     r13     null:0  0x0            0x02100500           {A@4,$8} // wr:1+0, rd:1; load.slm.d32.a32
        shr (8|M0)               r9.0<1>:ud    r9.0<1;1,0>:ud    14:w              
        sync.nop                             null                             {Compacted,$8.src}
        shl (8|M0)               r13.0<1>:d    r8.0<1;1,0>:d     2:w               {Compacted,I@4}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    14:w              
        and (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    1020:w               {Compacted,I@5}
        shr (8|M0)               acc0.0<1>:ud  r14.0<1;1,0>:ud   4:w               {I@5}
        and (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     1020:w               {Compacted,I@5}
        and (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    1020:w               {Compacted,I@5}
        and (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     1020:w               {Compacted,I@5}
// SLM gather pairs[two nibbles]: one dword of B (two FP16 weights).
        send.slm (8|M0)          r117     r10     null:0  0x0            0x02100500           {A@5,$9} // wr:1+0, rd:1; load.slm.d32.a32
        shl (8|M0)               r2.0<1>:d     r3.0<1;1,0>:d     2:w               {Compacted}
        bfn.0xEA (8|M0)          r10.0<1>:ud   acc0.0<1;0>:ud    r11.0<1;0>:ud     r4.2<0>:ud       {$9.src} // s0|s1&s2
        shr (8|M0)               r11.0<1>:ud   r19.0<1;1,0>:ud   4:w              
// SLM gather pairs[two nibbles]: one dword of B (two FP16 weights).
        send.slm (8|M0)          r119     r9      null:0  0x0            0x02100500           {A@6,$10} // wr:1+0, rd:1; load.slm.d32.a32
// SLM gather pairs[two nibbles]: one dword of B (two FP16 weights).
        send.slm (8|M0)          r120     r13     null:0  0x0            0x02100500           {A@5,$11} // wr:1+0, rd:1; load.slm.d32.a32
// SLM gather pairs[two nibbles]: one dword of B (two FP16 weights).
        send.slm (8|M0)          r121     r8      null:0  0x0            0x02100500           {A@4,$12} // wr:1+0, rd:1; load.slm.d32.a32
        and (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     1020:w               {Compacted,I@3}
        and (8|M0)               r14.0<1>:d    r11.0<1;1,0>:d    252645135:d               {I@2}
// SLM gather pairs[two nibbles]: one dword of B (two FP16 weights).
        send.slm (8|M0)          r96      r2      null:0  0x0            0x02100500           {A@2,$13} // wr:1+0, rd:1; load.slm.d32.a32
        shr (8|M0)               r3.0<1>:ud    r10.0<1;1,0>:ud   14:w              
        shl (8|M0)               r2.0<1>:d     r10.0<1;1,0>:d    2:w               {Compacted,$13.src}
        shr (8|M0)               acc0.0<1>:ud  r14.0<1;1,0>:ud   4:w               {I@3}
        and (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     1020:w               {Compacted,I@3}
        and (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     1020:w               {Compacted,I@3}
        bfn.0xEA (8|M0)          r9.0<1>:ud    acc0.0<1;0>:ud    r11.0<1;0>:ud     r4.2<0>:ud       {$10.src} // s0|s1&s2
// SLM gather pairs[two nibbles]: one dword of B (two FP16 weights).
        send.slm (8|M0)          r99      r3      null:0  0x0            0x02100500           {A@3,$14} // wr:1+0, rd:1; load.slm.d32.a32
// SLM gather pairs[two nibbles]: one dword of B (two FP16 weights).
        send.slm (8|M0)          r98      r2      null:0  0x0            0x02100500           {A@2,$15} // wr:1+0, rd:1; load.slm.d32.a32
        sync.allwr                           ($5,$7,$8,$9,$10,$11,$12)                
// DPAS, token tile 0: 8 tokens x 8 rows over the low 16 values of the sub-block.
        dpas.8x8 (8|M0)          r14:f         null:f            r114:hf           r70.0:hf         {$2}
        sync.nop                             null                             {Compacted,$14.src}
        shr (8|M0)               r3.0<1>:ud    r9.0<1;1,0>:ud    14:w               {I@1}
        shl (8|M0)               r2.0<1>:d     r9.0<1;1,0>:d     2:w               {Compacted,$15.src}
        and (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     1020:w               {Compacted,I@2}
        and (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     1020:w               {Compacted,I@2}
// SLM gather pairs[two nibbles]: one dword of B (two FP16 weights).
        send.slm (8|M0)          r101     r3      null:0  0x0            0x02100500           {A@2,$5} // wr:1+0, rd:1; load.slm.d32.a32
// SLM gather pairs[two nibbles]: one dword of B (two FP16 weights).
        send.slm (8|M0)          r100     r2      null:0  0x0            0x02100500           {A@1,$7} // wr:1+0, rd:1; load.slm.d32.a32
        mov (8|M0)               r11.0<1>:d    r7.0<2;1,0>:uw                   {$15.dst}
        shr (8|M0)               acc0.0<1>:ud  r12.0<1;1,0>:ud   r4.7<0;1,0>:d    {$0.dst}
        shr (8|M0)               r11.0<1>:ud   r11.0<1;1,0>:ud   r4.3<0;1,0>:d    {I@2}
        mov (8|M0)               r13.0<1>:uw   r6.0<2;1,0>:uw                   {$1.dst}
        shl (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    4:w               {Compacted,I@2}
        mov (8|M0)               acc2.0<1>:f   r13.0<1;1,0>:hf                  {I@2}
        sync.allwr                           ($2,$3,$5,$6,$7,$13,$14,$15)                
// DPAS, token tile 0: the high 16 values, accumulated; then sums = fma(product, d * (scale - 32), sums).
        dpas.8x8 (8|M0)          r14:f         r14:f             r94:hf            r54.0:hf         {$4}
        and (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    48:w               {Compacted,I@1}
        bfn.0xF8 (8|M0)          r11.0<1>:ud   acc0.0<1;0>:ud    r5.2<0;0>:ud      r11.0<1>:ud      {I@1} // s0&s1|s2
        add (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    -32:w               {Compacted,I@1}
        mov (8|M0)               r8.0<1>:f     r11.0<1;1,0>:d                   {Compacted,I@1}
        mul (8|M0)               r2.0<1>:f     acc2.0<1;1,0>:f   r8.0<1;1,0>:f    {Compacted,F@1}
        sync.nop                             null                             {Compacted,$4.dst}
        mad (8|M0)               r22.0<1>:f    r22.0<1;0>:f      r2.0<1;0>:f       r14.0<1>:f       {Compacted,F@1}
        mad (8|M0)               r23.0<1>:f    r23.0<1;0>:f      r2.0<1;0>:f       r15.0<1>:f       {Compacted}
        mad (8|M0)               r24.0<1>:f    r24.0<1;0>:f      r2.0<1;0>:f       r16.0<1>:f       {Compacted}
        mad (8|M0)               r25.0<1>:f    r25.0<1;0>:f      r2.0<1;0>:f       r17.0<1>:f       {Compacted}
        mad (8|M0)               r26.0<1>:f    r26.0<1;0>:f      r2.0<1;0>:f       r18.0<1>:f       {Compacted}
        mad (8|M0)               r27.0<1>:f    r27.0<1;0>:f      r2.0<1;0>:f       r19.0<1>:f       {Compacted}
        mad (8|M0)               r28.0<1>:f    r28.0<1;0>:f      r2.0<1;0>:f       r20.0<1>:f       {Compacted}
        mad (8|M0)               r29.0<1>:f    r29.0<1;0>:f      r2.0<1;0>:f       r21.0<1>:f       {Compacted}
// Skip token tile 1 when the list has no token in it.
(~f1.1) goto (8|M0)                          L10312                  L10312                
L10216:
// DPAS, token tile 1: the low 16 values.
        dpas.8x8 (8|M0)          r6:f          null:f            r114:hf           r78.0:hf         {$8}
// DPAS, token tile 1: the high 16 values, accumulated.
        dpas.8x8 (8|M0)          r6:f          r6:f              r94:hf            r62.0:hf         {$8}
        mad (8|M0)               r38.0<1>:f    r38.0<1;0>:f      r2.0<1;0>:f       r6.0<1>:f        {Compacted,$8.dst}
        mad (8|M0)               r39.0<1>:f    r39.0<1;0>:f      r2.0<1;0>:f       r7.0<1>:f        {Compacted}
        mad (8|M0)               r40.0<1>:f    r40.0<1;0>:f      r2.0<1;0>:f       r8.0<1>:f        {Compacted}
        mad (8|M0)               r41.0<1>:f    r41.0<1;0>:f      r2.0<1;0>:f       r9.0<1>:f        {Compacted}
        mad (8|M0)               r42.0<1>:f    r42.0<1;0>:f      r2.0<1;0>:f       r10.0<1>:f       {Compacted}
        mad (8|M0)               r43.0<1>:f    r43.0<1;0>:f      r2.0<1;0>:f       r11.0<1>:f       {Compacted}
        mad (8|M0)               r44.0<1>:f    r44.0<1;0>:f      r2.0<1;0>:f       r12.0<1>:f       {Compacted}
        mad (8|M0)               r45.0<1>:f    r45.0<1;0>:f      r2.0<1;0>:f       r13.0<1>:f       {Compacted}
L10312:
        join (8|M0)                          L12184                                
L10328:
// Skip a column tile past n.
(~f0.1) goto (8|M0)                          L12128                  L12128                
L10344:
        addc (8|M0)              r7.0<1>:ud    r113.0<0;1,0>:ud  r108.0<1;1,0>:ud {AccWrEn,Compacted,F@7}
        add3 (8|M0)              r6.0<1>:ud    acc0.0<1;0>:ud    r5.5<0;0>:ud      r107.0<1>:ud    
        addc (8|M0)              r11.0<1>:ud   r7.0<1;1,0>:ud    0x2:ud              {AccWrEn,Compacted,A@2}
        add (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud  r6.0<1;1,0>:ud   {I@2}
        addc (8|M0)              r13.0<1>:ud   r7.0<1;1,0>:ud    0x4:ud              {AccWrEn,Compacted,F@1}
        add (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud  r6.0<1;1,0>:ud  
        addc (8|M0)              r2.0<1>:ud    r7.0<1;1,0>:ud    0x8:ud              {AccWrEn,Compacted}
        add (8|M0)               r3.0<1>:ud    acc0.0<1;1,0>:ud  r6.0<1;1,0>:ud  
        addc (8|M0)              r17.0<1>:ud   r2.0<1;1,0>:ud    r5.4<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        add (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud  r3.0<1;1,0>:ud   {I@2}
(f0.0)  goto (8|M0)                          L12128                  L12128                
L10480:
        mov (8|M0)               r14.0<2>:d    r17.0<1;1,0>:d                   {I@3}
        mov (8|M0)               r14.1<2>:d    r16.0<1;1,0>:d                   {I@3}
        mov (8|M0)               r8.0<2>:d     r11.0<1;1,0>:d                  
// Load the sub-block's 16 nibble bytes (4 dwords per lane).
        send.ugm (8|M0)          r16      r14     null:0  0x0            0x04403580           {A@2,$9} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r8.1<2>:d     r10.0<1;1,0>:d                  
        mov (8|M0)               r2.0<2>:d     r7.0<1;1,0>:d                   
// Load d (half) of the tile's block.
        send.ugm (8|M0)          r7       r8      null:0  0x0            0x04100B80           {A@1,$10} // wr:2+0, rd:1; load.ugm.d16u32.a64
        mov (8|M0)               r10.0<2>:d    r13.0<1;1,0>:d                  
        mov (8|M0)               r10.1<2>:d    r12.0<1;1,0>:d                  
        mov (8|M0)               r2.1<2>:d     r6.0<1;1,0>:d                   
// Load the 4 bytes of low scale nibbles.
        send.ugm (8|M0)          r12      r10     null:0  0x0            0x04100580           {A@2,$11} // wr:2+0, rd:1; load.ugm.d32.a64
// Load the 16 high scale bits.
        send.ugm (8|M0)          r6       r2      null:0  0x0            0x04100B80           {A@1,$12} // wr:2+0, rd:1; load.ugm.d16u32.a64
        and (8|M0)               r13.0<1>:d    r16.0<1;1,0>:d    252645135:d               {$9.dst}
        shr (8|M0)               r20.0<1>:ud   r16.0<1;1,0>:ud   4:w              
        shr (8|M0)               acc0.0<1>:ud  r13.0<1;1,0>:ud   4:w               {I@2}
        and (8|M0)               r21.0<1>:d    r20.0<1;1,0>:d    252645135:d               {I@2}
        shr (8|M0)               r11.0<1>:ud   r17.0<1;1,0>:ud   4:w               {$11.src}
        bfn.0xEA (8|M0)          r13.0<1>:ud   acc0.0<1;0>:ud    r16.0<1;0>:ud     r4.2<0>:ud       // s0|s1&s2
        shr (8|M0)               acc0.0<1>:ud  r21.0<1;1,0>:ud   4:w               {I@3}
        and (8|M0)               r14.0<1>:d    r11.0<1;1,0>:d    252645135:d               {I@3}
        sync.nop                             null                             {Compacted,$12.src}
        shl (8|M0)               r3.0<1>:d     r13.0<1;1,0>:d    2:w               {Compacted,I@3}
        bfn.0xEA (8|M0)          r2.0<1>:ud    acc0.0<1;0>:ud    r20.0<1;0>:ud     r4.2<0>:ud       // s0|s1&s2
        and (8|M0)               r10.0<1>:d    r17.0<1;1,0>:d    252645135:d              
        shr (8|M0)               acc0.0<1>:ud  r14.0<1;1,0>:ud   4:w               {I@4}
        and (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     1020:w               {Compacted,I@4}
        sync.nop                             null                             {Compacted,$10.src}
        shl (8|M0)               r8.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@4}
        shr (8|M0)               r9.0<1>:ud    r2.0<1;1,0>:ud    14:w              
// SLM gather pairs[two nibbles]: one dword of B (two FP16 weights).
        send.slm (8|M0)          r113     r3      null:0  0x0            0x02100500           {A@3,$13} // wr:1+0, rd:1; load.slm.d32.a32
        shr (8|M0)               r13.0<1>:ud   r13.0<1;1,0>:ud   14:w              
        shr (8|M0)               acc2.0<1>:ud  r10.0<1;1,0>:ud   4:w              
        and (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     1020:w               {Compacted,I@4}
        and (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     1020:w               {Compacted,I@4}
        bfn.0xEA (8|M0)          r3.0<1>:ud    acc0.0<1;0>:ud    r11.0<1;0>:ud     r4.2<0>:ud       {$13.src} // s0|s1&s2
// SLM gather pairs[two nibbles]: one dword of B (two FP16 weights).
        send.slm (8|M0)          r94      r8      null:0  0x0            0x02100500           {A@3,$14} // wr:1+0, rd:1; load.slm.d32.a32
// SLM gather pairs[two nibbles]: one dword of B (two FP16 weights).
        send.slm (8|M0)          r95      r9      null:0  0x0            0x02100500           {A@2,$15} // wr:1+0, rd:1; load.slm.d32.a32
        and (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    1020:w               {Compacted}
        bfn.0xEA (8|M0)          r10.0<1>:ud   acc2.0<1;0>:ud    r17.0<1;0>:ud     r4.2<0>:ud       // s0|s1&s2
        sync.nop                             null                             {Compacted,$14.src}
        shr (8|M0)               r8.0<1>:ud    r3.0<1;1,0>:ud    14:w               {I@3}
        and (8|M0)               r9.0<1>:d     r18.0<1;1,0>:d    252645135:d               {$15.src}
// SLM gather pairs[two nibbles]: one dword of B (two FP16 weights).
        send.slm (8|M0)          r114     r13     null:0  0x0            0x02100500           {A@4,$0} // wr:1+0, rd:1; load.slm.d32.a32
        and (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     1020:w               {Compacted,I@2}
        shl (8|M0)               r13.0<1>:d    r10.0<1;1,0>:d    2:w               {Compacted,$0.src}
        shr (8|M0)               acc0.0<1>:ud  r9.0<1;1,0>:ud    4:w               {I@3}
// SLM gather pairs[two nibbles]: one dword of B (two FP16 weights).
        send.slm (8|M0)          r97      r8      null:0  0x0            0x02100500           {A@3,$1} // wr:1+0, rd:1; load.slm.d32.a32
        and (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    1020:w               {Compacted,I@2}
        bfn.0xEA (8|M0)          r9.0<1>:ud    acc0.0<1;0>:ud    r18.0<1;0>:ud     r4.2<0>:ud       // s0|s1&s2
        and (8|M0)               r8.0<1>:d     r19.0<1;1,0>:d    252645135:d               {$1.src}
// SLM gather pairs[two nibbles]: one dword of B (two FP16 weights).
        send.slm (8|M0)          r115     r13     null:0  0x0            0x02100500           {A@3,$2} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$2.src}
        shl (8|M0)               r13.0<1>:d    r9.0<1;1,0>:d     2:w               {Compacted,I@2}
        shr (8|M0)               acc0.0<1>:ud  r8.0<1;1,0>:ud    4:w               {I@2}
        shr (8|M0)               r11.0<1>:ud   r18.0<1;1,0>:ud   4:w              
        and (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    1020:w               {Compacted,I@3}
        bfn.0xEA (8|M0)          r8.0<1>:ud    acc0.0<1;0>:ud    r19.0<1;0>:ud     r4.2<0>:ud       // s0|s1&s2
        shr (8|M0)               r10.0<1>:ud   r10.0<1;1,0>:ud   14:w              
        and (8|M0)               r14.0<1>:d    r11.0<1;1,0>:d    252645135:d               {I@4}
// SLM gather pairs[two nibbles]: one dword of B (two FP16 weights).
        send.slm (8|M0)          r117     r13     null:0  0x0            0x02100500           {A@4,$3} // wr:1+0, rd:1; load.slm.d32.a32
        shr (8|M0)               r9.0<1>:ud    r9.0<1;1,0>:ud    14:w              
        sync.nop                             null                             {Compacted,$3.src}
        shl (8|M0)               r13.0<1>:d    r8.0<1;1,0>:d     2:w               {Compacted,I@4}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    14:w              
        and (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    1020:w               {Compacted,I@5}
        shr (8|M0)               acc0.0<1>:ud  r14.0<1;1,0>:ud   4:w               {I@5}
        and (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     1020:w               {Compacted,I@5}
        and (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    1020:w               {Compacted,I@5}
        and (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     1020:w               {Compacted,I@5}
// SLM gather pairs[two nibbles]: one dword of B (two FP16 weights).
        send.slm (8|M0)          r116     r10     null:0  0x0            0x02100500           {A@5,$4} // wr:1+0, rd:1; load.slm.d32.a32
        shl (8|M0)               r2.0<1>:d     r3.0<1;1,0>:d     2:w               {Compacted}
        bfn.0xEA (8|M0)          r10.0<1>:ud   acc0.0<1;0>:ud    r11.0<1;0>:ud     r4.2<0>:ud       {$4.src} // s0|s1&s2
        shr (8|M0)               r11.0<1>:ud   r19.0<1;1,0>:ud   4:w              
// SLM gather pairs[two nibbles]: one dword of B (two FP16 weights).
        send.slm (8|M0)          r118     r9      null:0  0x0            0x02100500           {A@6,$5} // wr:1+0, rd:1; load.slm.d32.a32
// SLM gather pairs[two nibbles]: one dword of B (two FP16 weights).
        send.slm (8|M0)          r119     r13     null:0  0x0            0x02100500           {A@5,$6} // wr:1+0, rd:1; load.slm.d32.a32
// SLM gather pairs[two nibbles]: one dword of B (two FP16 weights).
        send.slm (8|M0)          r120     r8      null:0  0x0            0x02100500           {A@4,$7} // wr:1+0, rd:1; load.slm.d32.a32
        and (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     1020:w               {Compacted,I@3}
        and (8|M0)               r14.0<1>:d    r11.0<1;1,0>:d    252645135:d               {I@2}
// SLM gather pairs[two nibbles]: one dword of B (two FP16 weights).
        send.slm (8|M0)          r96      r2      null:0  0x0            0x02100500           {A@2,$8} // wr:1+0, rd:1; load.slm.d32.a32
        shr (8|M0)               r3.0<1>:ud    r10.0<1;1,0>:ud   14:w              
        shl (8|M0)               r2.0<1>:d     r10.0<1;1,0>:d    2:w               {Compacted,$8.src}
        shr (8|M0)               acc0.0<1>:ud  r14.0<1;1,0>:ud   4:w               {I@3}
        and (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     1020:w               {Compacted,I@3}
        and (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     1020:w               {Compacted,I@3}
        bfn.0xEA (8|M0)          r9.0<1>:ud    acc0.0<1;0>:ud    r11.0<1;0>:ud     r4.2<0>:ud       {$5.src} // s0|s1&s2
// SLM gather pairs[two nibbles]: one dword of B (two FP16 weights).
        send.slm (8|M0)          r99      r3      null:0  0x0            0x02100500           {A@3,$9} // wr:1+0, rd:1; load.slm.d32.a32
// SLM gather pairs[two nibbles]: one dword of B (two FP16 weights).
        send.slm (8|M0)          r98      r2      null:0  0x0            0x02100500           {A@2,$10} // wr:1+0, rd:1; load.slm.d32.a32
        sync.allwr                           ($0,$2,$3,$4,$5,$6,$7)                
// DPAS, token tile 0: 8 tokens x 8 rows over the low 16 values of the sub-block.
        dpas.8x8 (8|M0)          r14:f         null:f            r113:hf           r70.0:hf         {$13}
        sync.nop                             null                             {Compacted,$9.src}
        shr (8|M0)               r3.0<1>:ud    r9.0<1;1,0>:ud    14:w               {I@1}
        shl (8|M0)               r2.0<1>:d     r9.0<1;1,0>:d     2:w               {Compacted,$10.src}
        and (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     1020:w               {Compacted,I@2}
        and (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     1020:w               {Compacted,I@2}
// SLM gather pairs[two nibbles]: one dword of B (two FP16 weights).
        send.slm (8|M0)          r101     r3      null:0  0x0            0x02100500           {A@2,$0} // wr:1+0, rd:1; load.slm.d32.a32
// SLM gather pairs[two nibbles]: one dword of B (two FP16 weights).
        send.slm (8|M0)          r100     r2      null:0  0x0            0x02100500           {A@1,$2} // wr:1+0, rd:1; load.slm.d32.a32
        mov (8|M0)               r11.0<1>:d    r7.0<2;1,0>:uw                   {$10.dst}
        shr (8|M0)               acc0.0<1>:ud  r12.0<1;1,0>:ud   r4.7<0;1,0>:d    {$11.dst}
        shr (8|M0)               r11.0<1>:ud   r11.0<1;1,0>:ud   r4.3<0;1,0>:d    {I@2}
        mov (8|M0)               r13.0<1>:uw   r6.0<2;1,0>:uw                   {$12.dst}
        shl (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    4:w               {Compacted,I@2}
        mov (8|M0)               acc2.0<1>:f   r13.0<1;1,0>:hf                  {I@2}
        sync.allwr                           ($0,$1,$2,$8,$9,$10,$13,$14)                
// DPAS, token tile 0: the high 16 values, accumulated; then sums = fma(product, d * (scale - 32), sums).
        dpas.8x8 (8|M0)          r14:f         r14:f             r94:hf            r54.0:hf         {$15}
        and (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    48:w               {Compacted,I@1}
        bfn.0xF8 (8|M0)          r11.0<1>:ud   acc0.0<1;0>:ud    r5.2<0;0>:ud      r11.0<1>:ud      {I@1} // s0&s1|s2
        add (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    -32:w               {Compacted,I@1}
        mov (8|M0)               r8.0<1>:f     r11.0<1;1,0>:d                   {Compacted,I@1}
        mul (8|M0)               r2.0<1>:f     acc2.0<1;1,0>:f   r8.0<1;1,0>:f    {Compacted,F@1}
        sync.nop                             null                             {Compacted,$15.dst}
        mad (8|M0)               r30.0<1>:f    r30.0<1;0>:f      r2.0<1;0>:f       r14.0<1>:f       {Compacted,F@1}
        mad (8|M0)               r31.0<1>:f    r31.0<1;0>:f      r2.0<1;0>:f       r15.0<1>:f       {Compacted}
        mad (8|M0)               r32.0<1>:f    r32.0<1;0>:f      r2.0<1;0>:f       r16.0<1>:f       {Compacted}
        mad (8|M0)               r33.0<1>:f    r33.0<1;0>:f      r2.0<1;0>:f       r17.0<1>:f       {Compacted}
        mad (8|M0)               r34.0<1>:f    r34.0<1;0>:f      r2.0<1;0>:f       r18.0<1>:f       {Compacted}
        mad (8|M0)               r35.0<1>:f    r35.0<1;0>:f      r2.0<1;0>:f       r19.0<1>:f       {Compacted}
        mad (8|M0)               r36.0<1>:f    r36.0<1;0>:f      r2.0<1;0>:f       r20.0<1>:f       {Compacted}
        mad (8|M0)               r37.0<1>:f    r37.0<1;0>:f      r2.0<1;0>:f       r21.0<1>:f       {Compacted}
// Skip token tile 1 when the list has no token in it.
(~f1.1) goto (8|M0)                          L12128                  L12128                
L12032:
// DPAS, token tile 1: the low 16 values.
        dpas.8x8 (8|M0)          r6:f          null:f            r113:hf           r78.0:hf         {$3}
// DPAS, token tile 1: the high 16 values, accumulated.
        dpas.8x8 (8|M0)          r6:f          r6:f              r94:hf            r62.0:hf         {$3}
        mad (8|M0)               r46.0<1>:f    r46.0<1;0>:f      r2.0<1;0>:f       r6.0<1>:f        {Compacted,$3.dst}
        mad (8|M0)               r47.0<1>:f    r47.0<1;0>:f      r2.0<1;0>:f       r7.0<1>:f        {Compacted}
        mad (8|M0)               r48.0<1>:f    r48.0<1;0>:f      r2.0<1;0>:f       r8.0<1>:f        {Compacted}
        mad (8|M0)               r49.0<1>:f    r49.0<1;0>:f      r2.0<1;0>:f       r9.0<1>:f        {Compacted}
        mad (8|M0)               r50.0<1>:f    r50.0<1;0>:f      r2.0<1;0>:f       r10.0<1>:f       {Compacted}
        mad (8|M0)               r51.0<1>:f    r51.0<1;0>:f      r2.0<1;0>:f       r11.0<1>:f       {Compacted}
        mad (8|M0)               r52.0<1>:f    r52.0<1;0>:f      r2.0<1;0>:f       r12.0<1>:f       {Compacted}
        mad (8|M0)               r53.0<1>:f    r53.0<1;0>:f      r2.0<1;0>:f       r13.0<1>:f       {Compacted}
L12128:
        join (8|M0)                          L12184                                
L12144:
(W)     add (1|M0)               r4.1<1>:d     r4.1<0;1,0>:d     1:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r4.1<0;1,0>:ud    r103.2<0;1,0>:ud {I@1}
// Next 32 values of k.
(f1.0)  goto.b (8|M0)                        L12184                  L4768                
L12184:
        join (8|M0)                          L20544                                
L12200:
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r103.4<0;1,0>:d   0:w              
// Store each live token's row values, token tile by tile and column tile by column tile.
(f0.1)  goto (8|M0)                          L20544                  L20544                
L12232:
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r111.0<0;1,0>:d   r103.1<0;1,0>:d 
        add (8|M0)               r19.0<1>:d    r103.3<0;1,0>:d   r104.0<1;1,0>:d  {Compacted,F@7}
(~f1.0) cmp (8|M0)    (ge)f1.0   null<1>:ud    r19.0<1;1,0>:ud   r5.3<0;1,0>:ud   {I@1}
(f1.0)  goto (8|M0)                          L14240                  L14240                
L12288:
        sync.nop                             null                             {Compacted,F@7}
// Load order[expert * capacity + base + 8t + i]: the token-slot id of the value.
(W)     send.ugm (1|M0)          r6       r112    null:0  0x0            0x02108580           {$4} // wr:1+0, rd:1; load.ugm.d32x1t.a64
        shl (8|M0)               r2.0<1>:d     r19.0<1;1,0>:d    2:w               {Compacted,F@1}
        shr (8|M0)               r3.0<1>:ud    r19.0<1;1,0>:ud   30:w              
        addc (8|M0)              r17.0<1>:ud   r2.0<1;1,0>:ud    r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r4.6<0;1,0>:ud    0x1:uw             
        add3 (8|M0)              r16.0<1>:ud   acc0.0<1;0>:ud    r3.0<1;0>:ud      r5.1<0>:ud       {I@3}
(W)     mul (1|M0)               acc0.0<1>:ud  r6.0<0;1,0>:ud    r5.6<0;1,0>:uw   {$4.dst}
(W)     mach (1|M0)              r8.0<1>:ud    r6.0<0;1,0>:ud    r5.3<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r9.0<1>:d     r8.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.6<1>:d     r7.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.7<1>:ud    r7.0<0;1,0>:ud    30:w              
        addc (8|M0)              r11.0<1>:ud   r17.0<1;1,0>:ud   r5.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r10.0<1>:d    r9.0<0;1,0>:d     r5.7<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r14.1<2>:ud   r12.0<1;0>:ud     r16.0<1;0>:ud     r10.0<0>:ud      {I@1}
        mov (8|M0)               r14.0<2>:d    r11.0<1;1,0>:d                  
// Store y[id * n + row] for one live token.
        send.ugm (8|M0)          null     r14     r22:1   0x0            0x04000584           {A@1,$5} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.0) goto (8|M0)                          L14240                  L14240                
L12536:
(W)     addc (1|M0)              r2.0<1>:ud    r103.0<0;1,0>:ud  0x4:ud              {AccWrEn}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r4.6<0;1,0>:d     2:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r2.0<0;1,0>:f                    {Compacted,I@3}
(W)     add (1|M0)               r6.1<2>:ud    r3.0<0;1,0>:ud    r4.4<0;1,0>:ud   {I@1}
// Load order[expert * capacity + base + 8t + i]: the token-slot id of the value.
(W)     send.ugm (1|M0)          r7       r6      null:0  0x0            0x02108580           {A@1,$6} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mul (1|M0)               acc0.0<1>:ud  r7.0<0;1,0>:ud    r5.6<0;1,0>:uw   {$6.dst}
(W)     mach (1|M0)              r9.0<1>:ud    r7.0<0;1,0>:ud    r5.3<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r10.0<1>:d    r9.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.6<1>:d     r8.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.7<1>:ud    r8.0<0;1,0>:ud    30:w              
        addc (8|M0)              r12.0<1>:ud   r17.0<1;1,0>:ud   r5.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r11.0<1>:d    r10.0<0;1,0>:d    r5.7<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r13.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$5.src}
        add3 (8|M0)              r14.1<2>:ud   r13.0<1;0>:ud     r16.0<1;0>:ud     r11.0<0>:ud      {I@1}
        mov (8|M0)               r14.0<2>:d    r12.0<1;1,0>:d                  
// Store y[id * n + row] for one live token.
        send.ugm (8|M0)          null     r14     r23:1   0x0            0x04000584           {A@1,$7} // wr:2+1, rd:0; store.ugm.d32.a64
(f1.1)  goto (8|M0)                          L14240                  L14240                
L12784:
(W)     addc (1|M0)              r2.0<1>:ud    r103.0<0;1,0>:ud  0x8:ud              {AccWrEn}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r4.6<0;1,0>:ud    0x3:uw             
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r2.0<0;1,0>:f                    {Compacted,I@3}
(W)     add (1|M0)               r6.1<2>:ud    r3.0<0;1,0>:ud    r4.4<0;1,0>:ud   {I@1}
// Load order[expert * capacity + base + 8t + i]: the token-slot id of the value.
(W)     send.ugm (1|M0)          r7       r6      null:0  0x0            0x02108580           {A@1,$8} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mul (1|M0)               acc0.0<1>:ud  r7.0<0;1,0>:ud    r5.6<0;1,0>:uw   {$8.dst}
(W)     mach (1|M0)              r9.0<1>:ud    r7.0<0;1,0>:ud    r5.3<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r10.0<1>:d    r9.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.6<1>:d     r8.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.7<1>:ud    r8.0<0;1,0>:ud    30:w              
        addc (8|M0)              r12.0<1>:ud   r17.0<1;1,0>:ud   r5.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r11.0<1>:d    r10.0<0;1,0>:d    r5.7<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r13.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$7.src}
        add3 (8|M0)              r14.1<2>:ud   r13.0<1;0>:ud     r16.0<1;0>:ud     r11.0<0>:ud      {I@1}
        mov (8|M0)               r14.0<2>:d    r12.0<1;1,0>:d                  
// Store y[id * n + row] for one live token.
        send.ugm (8|M0)          null     r14     r24:1   0x0            0x04000584           {A@1,$9} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.0) goto (8|M0)                          L14240                  L14240                
L13032:
(W)     addc (1|M0)              r2.0<1>:ud    r103.0<0;1,0>:ud  0xC:ud              {AccWrEn}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r4.6<0;1,0>:d     4:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r2.0<0;1,0>:f                    {Compacted,I@3}
(W)     add (1|M0)               r6.1<2>:ud    r3.0<0;1,0>:ud    r4.4<0;1,0>:ud   {I@1}
// Load order[expert * capacity + base + 8t + i]: the token-slot id of the value.
(W)     send.ugm (1|M0)          r7       r6      null:0  0x0            0x02108580           {A@1,$10} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mul (1|M0)               acc0.0<1>:ud  r7.0<0;1,0>:ud    r5.6<0;1,0>:uw   {$10.dst}
(W)     mach (1|M0)              r9.0<1>:ud    r7.0<0;1,0>:ud    r5.3<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r10.0<1>:d    r9.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.6<1>:d     r8.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.7<1>:ud    r8.0<0;1,0>:ud    30:w              
        addc (8|M0)              r12.0<1>:ud   r17.0<1;1,0>:ud   r5.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r11.0<1>:d    r10.0<0;1,0>:d    r5.7<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r13.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$9.src}
        add3 (8|M0)              r14.1<2>:ud   r13.0<1;0>:ud     r16.0<1;0>:ud     r11.0<0>:ud      {I@1}
        mov (8|M0)               r14.0<2>:d    r12.0<1;1,0>:d                  
// Store y[id * n + row] for one live token.
        send.ugm (8|M0)          null     r14     r25:1   0x0            0x04000584           {A@1,$11} // wr:2+1, rd:0; store.ugm.d32.a64
(f0.1)  goto (8|M0)                          L14240                  L14240                
L13280:
(W)     addc (1|M0)              r2.0<1>:ud    r103.0<0;1,0>:ud  0x10:ud              {AccWrEn}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r4.6<0;1,0>:ud    0x5:uw             
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r2.0<0;1,0>:f                    {Compacted,I@3}
(W)     add (1|M0)               r6.1<2>:ud    r3.0<0;1,0>:ud    r4.4<0;1,0>:ud   {I@1}
// Load order[expert * capacity + base + 8t + i]: the token-slot id of the value.
(W)     send.ugm (1|M0)          r7       r6      null:0  0x0            0x02108580           {A@1,$12} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mul (1|M0)               acc0.0<1>:ud  r7.0<0;1,0>:ud    r5.6<0;1,0>:uw   {$12.dst}
(W)     mach (1|M0)              r9.0<1>:ud    r7.0<0;1,0>:ud    r5.3<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r10.0<1>:d    r9.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.6<1>:d     r8.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.7<1>:ud    r8.0<0;1,0>:ud    30:w              
        addc (8|M0)              r12.0<1>:ud   r17.0<1;1,0>:ud   r5.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r11.0<1>:d    r10.0<0;1,0>:d    r5.7<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r13.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$11.src}
        add3 (8|M0)              r14.1<2>:ud   r13.0<1;0>:ud     r16.0<1;0>:ud     r11.0<0>:ud      {I@1}
        mov (8|M0)               r14.0<2>:d    r12.0<1;1,0>:d                  
// Store y[id * n + row] for one live token.
        send.ugm (8|M0)          null     r14     r26:1   0x0            0x04000584           {A@1,$13} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.0) goto (8|M0)                          L14240                  L14240                
L13528:
(W)     addc (1|M0)              r2.0<1>:ud    r103.0<0;1,0>:ud  0x14:ud              {AccWrEn}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r4.6<0;1,0>:d     6:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r2.0<0;1,0>:f                    {Compacted,I@3}
(W)     add (1|M0)               r6.1<2>:ud    r3.0<0;1,0>:ud    r4.4<0;1,0>:ud   {I@1}
// Load order[expert * capacity + base + 8t + i]: the token-slot id of the value.
(W)     send.ugm (1|M0)          r7       r6      null:0  0x0            0x02108580           {A@1,$14} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mul (1|M0)               acc0.0<1>:ud  r7.0<0;1,0>:ud    r5.6<0;1,0>:uw   {$14.dst}
(W)     mach (1|M0)              r9.0<1>:ud    r7.0<0;1,0>:ud    r5.3<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r10.0<1>:d    r9.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.6<1>:d     r8.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.7<1>:ud    r8.0<0;1,0>:ud    30:w              
        addc (8|M0)              r12.0<1>:ud   r17.0<1;1,0>:ud   r5.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r11.0<1>:d    r10.0<0;1,0>:d    r5.7<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r13.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$13.src}
        add3 (8|M0)              r14.1<2>:ud   r13.0<1;0>:ud     r16.0<1;0>:ud     r11.0<0>:ud      {I@1}
        mov (8|M0)               r14.0<2>:d    r12.0<1;1,0>:d                  
// Store y[id * n + row] for one live token.
        send.ugm (8|M0)          null     r14     r27:1   0x0            0x04000584           {A@1,$15} // wr:2+1, rd:0; store.ugm.d32.a64
(f1.1)  goto (8|M0)                          L14240                  L14240                
L13776:
(W)     addc (1|M0)              r2.0<1>:ud    r103.0<0;1,0>:ud  0x18:ud              {AccWrEn}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r4.6<0;1,0>:ud    0x7:uw             
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r2.0<0;1,0>:f                    {Compacted,I@3}
(W)     add (1|M0)               r6.1<2>:ud    r3.0<0;1,0>:ud    r4.4<0;1,0>:ud   {I@1}
// Load order[expert * capacity + base + 8t + i]: the token-slot id of the value.
(W)     send.ugm (1|M0)          r7       r6      null:0  0x0            0x02108580           {A@1,$0} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mul (1|M0)               acc0.0<1>:ud  r7.0<0;1,0>:ud    r5.6<0;1,0>:uw   {$0.dst}
(W)     mach (1|M0)              r9.0<1>:ud    r7.0<0;1,0>:ud    r5.3<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r10.0<1>:d    r9.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.6<1>:d     r8.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.7<1>:ud    r8.0<0;1,0>:ud    30:w              
        addc (8|M0)              r12.0<1>:ud   r17.0<1;1,0>:ud   r5.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r11.0<1>:d    r10.0<0;1,0>:d    r5.7<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r13.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$15.src}
        add3 (8|M0)              r14.1<2>:ud   r13.0<1;0>:ud     r16.0<1;0>:ud     r11.0<0>:ud      {I@1}
        mov (8|M0)               r14.0<2>:d    r12.0<1;1,0>:d                  
// Store y[id * n + row] for one live token.
        send.ugm (8|M0)          null     r14     r28:1   0x0            0x04000584           {A@1,$1} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.0) goto (8|M0)                          L14240                  L14240                
L14024:
(W)     addc (1|M0)              r2.0<1>:ud    r103.0<0;1,0>:ud  0x1C:ud              {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r2.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r3.0<0;1,0>:ud    r4.4<0;1,0>:ud   {I@1}
// Load order[expert * capacity + base + 8t + i]: the token-slot id of the value.
(W)     send.ugm (1|M0)          r7       r6      null:0  0x0            0x02108580           {A@1,$2} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mul (1|M0)               acc0.0<1>:ud  r7.0<0;1,0>:ud    r5.6<0;1,0>:uw   {$2.dst}
(W)     mach (1|M0)              r9.0<1>:ud    r7.0<0;1,0>:ud    r5.3<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r10.0<1>:d    r9.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.6<1>:d     r8.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.7<1>:ud    r8.0<0;1,0>:ud    30:w              
        addc (8|M0)              r12.0<1>:ud   r17.0<1;1,0>:ud   r5.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r11.0<1>:d    r10.0<0;1,0>:d    r5.7<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r13.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$1.src}
        add3 (8|M0)              r14.1<2>:ud   r13.0<1;0>:ud     r16.0<1;0>:ud     r11.0<0>:ud      {I@1}
        mov (8|M0)               r14.0<2>:d    r12.0<1;1,0>:d                  
// Store y[id * n + row] for one live token.
        send.ugm (8|M0)          null     r14     r29:1   0x0            0x04000584           {A@1,$3} // wr:2+1, rd:0; store.ugm.d32.a64
L14240:
        join (8|M0)                          L20544                                
L14256:
(W)     or (1|M0)                r2.0<1>:d     r103.3<0;1,0>:d   8:w               {Compacted}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r111.0<0;1,0>:d   r103.1<0;1,0>:d 
        add (8|M0)               r18.0<1>:d    r2.0<0;1,0>:d     r104.0<1;1,0>:d  {Compacted,I@2}
(~f0.1) cmp (8|M0)    (ge)f0.1   null<1>:ud    r18.0<1;1,0>:ud   r5.3<0;1,0>:ud   {I@1}
(f0.1)  goto (8|M0)                          L16280                  L16280                
L14320:
// Load order[expert * capacity + base + 8t + i]: the token-slot id of the value.
(W)     send.ugm (1|M0)          r6       r112    null:0  0x0            0x02108580           {$4} // wr:1+0, rd:1; load.ugm.d32x1t.a64
        shl (8|M0)               r2.0<1>:d     r18.0<1;1,0>:d    2:w               {Compacted}
        shr (8|M0)               r3.0<1>:ud    r18.0<1;1,0>:ud   30:w              
        addc (8|M0)              r17.0<1>:ud   r2.0<1;1,0>:ud    r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r4.6<0;1,0>:ud    0x1:uw             
        add3 (8|M0)              r16.0<1>:ud   acc0.0<1;0>:ud    r3.0<1;0>:ud      r5.1<0>:ud       {I@3}
(W)     mul (1|M0)               acc0.0<1>:ud  r6.0<0;1,0>:ud    r5.6<0;1,0>:uw   {$4.dst}
(W)     mach (1|M0)              r8.0<1>:ud    r6.0<0;1,0>:ud    r5.3<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r9.0<1>:d     r8.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.6<1>:d     r7.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.7<1>:ud    r7.0<0;1,0>:ud    30:w              
        addc (8|M0)              r11.0<1>:ud   r17.0<1;1,0>:ud   r5.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r10.0<1>:d    r9.0<0;1,0>:d     r5.7<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.allrd                           ($1,$3,$5,$7,$9,$11,$13,$15)                
        add3 (8|M0)              r14.1<2>:ud   r12.0<1;0>:ud     r16.0<1;0>:ud     r10.0<0>:ud      {I@1}
        mov (8|M0)               r14.0<2>:d    r11.0<1;1,0>:d                  
// Store y[id * n + row] for one live token.
        send.ugm (8|M0)          null     r14     r30:1   0x0            0x04000584           {A@1,$6} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.1) goto (8|M0)                          L16280                  L16280                
L14576:
(W)     addc (1|M0)              r2.0<1>:ud    r103.0<0;1,0>:ud  0x4:ud              {AccWrEn}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r4.6<0;1,0>:d     2:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r2.0<0;1,0>:f                    {Compacted,I@3}
(W)     add (1|M0)               r6.1<2>:ud    r3.0<0;1,0>:ud    r4.4<0;1,0>:ud   {I@1}
// Load order[expert * capacity + base + 8t + i]: the token-slot id of the value.
(W)     send.ugm (1|M0)          r7       r6      null:0  0x0            0x02108580           {A@1,$8} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mul (1|M0)               acc0.0<1>:ud  r7.0<0;1,0>:ud    r5.6<0;1,0>:uw   {$8.dst}
(W)     mach (1|M0)              r9.0<1>:ud    r7.0<0;1,0>:ud    r5.3<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r10.0<1>:d    r9.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.6<1>:d     r8.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.7<1>:ud    r8.0<0;1,0>:ud    30:w              
        addc (8|M0)              r12.0<1>:ud   r17.0<1;1,0>:ud   r5.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r11.0<1>:d    r10.0<0;1,0>:d    r5.7<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r13.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$6.src}
        add3 (8|M0)              r14.1<2>:ud   r13.0<1;0>:ud     r16.0<1;0>:ud     r11.0<0>:ud      {I@1}
        mov (8|M0)               r14.0<2>:d    r12.0<1;1,0>:d                  
// Store y[id * n + row] for one live token.
        send.ugm (8|M0)          null     r14     r31:1   0x0            0x04000584           {A@1,$10} // wr:2+1, rd:0; store.ugm.d32.a64
(f0.0)  goto (8|M0)                          L16280                  L16280                
L14824:
(W)     addc (1|M0)              r2.0<1>:ud    r103.0<0;1,0>:ud  0x8:ud              {AccWrEn}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r4.6<0;1,0>:ud    0x3:uw             
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r2.0<0;1,0>:f                    {Compacted,I@3}
(W)     add (1|M0)               r6.1<2>:ud    r3.0<0;1,0>:ud    r4.4<0;1,0>:ud   {I@1}
// Load order[expert * capacity + base + 8t + i]: the token-slot id of the value.
(W)     send.ugm (1|M0)          r7       r6      null:0  0x0            0x02108580           {A@1,$12} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mul (1|M0)               acc0.0<1>:ud  r7.0<0;1,0>:ud    r5.6<0;1,0>:uw   {$12.dst}
(W)     mach (1|M0)              r9.0<1>:ud    r7.0<0;1,0>:ud    r5.3<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r10.0<1>:d    r9.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.6<1>:d     r8.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.7<1>:ud    r8.0<0;1,0>:ud    30:w              
        addc (8|M0)              r12.0<1>:ud   r17.0<1;1,0>:ud   r5.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r11.0<1>:d    r10.0<0;1,0>:d    r5.7<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r13.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$10.src}
        add3 (8|M0)              r14.1<2>:ud   r13.0<1;0>:ud     r16.0<1;0>:ud     r11.0<0>:ud      {I@1}
        mov (8|M0)               r14.0<2>:d    r12.0<1;1,0>:d                  
// Store y[id * n + row] for one live token.
        send.ugm (8|M0)          null     r14     r32:1   0x0            0x04000584           {A@1,$14} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.1) goto (8|M0)                          L16280                  L16280                
L15072:
(W)     addc (1|M0)              r2.0<1>:ud    r103.0<0;1,0>:ud  0xC:ud              {AccWrEn}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r4.6<0;1,0>:d     4:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r2.0<0;1,0>:f                    {Compacted,I@3}
(W)     add (1|M0)               r6.1<2>:ud    r3.0<0;1,0>:ud    r4.4<0;1,0>:ud   {I@1}
// Load order[expert * capacity + base + 8t + i]: the token-slot id of the value.
(W)     send.ugm (1|M0)          r7       r6      null:0  0x0            0x02108580           {A@1,$0} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mul (1|M0)               acc0.0<1>:ud  r7.0<0;1,0>:ud    r5.6<0;1,0>:uw   {$0.dst}
(W)     mach (1|M0)              r9.0<1>:ud    r7.0<0;1,0>:ud    r5.3<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r10.0<1>:d    r9.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.6<1>:d     r8.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.7<1>:ud    r8.0<0;1,0>:ud    30:w              
        addc (8|M0)              r12.0<1>:ud   r17.0<1;1,0>:ud   r5.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r11.0<1>:d    r10.0<0;1,0>:d    r5.7<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r13.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$14.src}
        add3 (8|M0)              r14.1<2>:ud   r13.0<1;0>:ud     r16.0<1;0>:ud     r11.0<0>:ud      {I@1}
        mov (8|M0)               r14.0<2>:d    r12.0<1;1,0>:d                  
// Store y[id * n + row] for one live token.
        send.ugm (8|M0)          null     r14     r33:1   0x0            0x04000584           {A@1,$2} // wr:2+1, rd:0; store.ugm.d32.a64
(f1.0)  goto (8|M0)                          L16280                  L16280                
L15320:
(W)     addc (1|M0)              r2.0<1>:ud    r103.0<0;1,0>:ud  0x10:ud              {AccWrEn}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r4.6<0;1,0>:ud    0x5:uw             
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r2.0<0;1,0>:f                    {Compacted,I@3}
(W)     add (1|M0)               r6.1<2>:ud    r3.0<0;1,0>:ud    r4.4<0;1,0>:ud   {I@1}
// Load order[expert * capacity + base + 8t + i]: the token-slot id of the value.
(W)     send.ugm (1|M0)          r7       r6      null:0  0x0            0x02108580           {A@1,$4} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mul (1|M0)               acc0.0<1>:ud  r7.0<0;1,0>:ud    r5.6<0;1,0>:uw   {$4.dst}
(W)     mach (1|M0)              r9.0<1>:ud    r7.0<0;1,0>:ud    r5.3<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r10.0<1>:d    r9.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.6<1>:d     r8.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.7<1>:ud    r8.0<0;1,0>:ud    30:w              
        addc (8|M0)              r12.0<1>:ud   r17.0<1;1,0>:ud   r5.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r11.0<1>:d    r10.0<0;1,0>:d    r5.7<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r13.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$2.src}
        add3 (8|M0)              r14.1<2>:ud   r13.0<1;0>:ud     r16.0<1;0>:ud     r11.0<0>:ud      {I@1}
        mov (8|M0)               r14.0<2>:d    r12.0<1;1,0>:d                  
// Store y[id * n + row] for one live token.
        send.ugm (8|M0)          null     r14     r34:1   0x0            0x04000584           {A@1,$8} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.1) goto (8|M0)                          L16280                  L16280                
L15568:
(W)     addc (1|M0)              r2.0<1>:ud    r103.0<0;1,0>:ud  0x14:ud              {AccWrEn}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r4.6<0;1,0>:d     6:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r2.0<0;1,0>:f                    {Compacted,I@3}
(W)     add (1|M0)               r6.1<2>:ud    r3.0<0;1,0>:ud    r4.4<0;1,0>:ud   {I@1}
// Load order[expert * capacity + base + 8t + i]: the token-slot id of the value.
(W)     send.ugm (1|M0)          r7       r6      null:0  0x0            0x02108580           {A@1,$12} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mul (1|M0)               acc0.0<1>:ud  r7.0<0;1,0>:ud    r5.6<0;1,0>:uw   {$12.dst}
(W)     mach (1|M0)              r9.0<1>:ud    r7.0<0;1,0>:ud    r5.3<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r10.0<1>:d    r9.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.6<1>:d     r8.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.7<1>:ud    r8.0<0;1,0>:ud    30:w              
        addc (8|M0)              r12.0<1>:ud   r17.0<1;1,0>:ud   r5.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r11.0<1>:d    r10.0<0;1,0>:d    r5.7<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r13.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$8.src}
        add3 (8|M0)              r14.1<2>:ud   r13.0<1;0>:ud     r16.0<1;0>:ud     r11.0<0>:ud      {I@1}
        mov (8|M0)               r14.0<2>:d    r12.0<1;1,0>:d                  
// Store y[id * n + row] for one live token.
        send.ugm (8|M0)          null     r14     r35:1   0x0            0x04000584           {A@1,$0} // wr:2+1, rd:0; store.ugm.d32.a64
(f0.0)  goto (8|M0)                          L16280                  L16280                
L15816:
(W)     addc (1|M0)              r2.0<1>:ud    r103.0<0;1,0>:ud  0x18:ud              {AccWrEn}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r4.6<0;1,0>:ud    0x7:uw             
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r2.0<0;1,0>:f                    {Compacted,I@3}
(W)     add (1|M0)               r6.1<2>:ud    r3.0<0;1,0>:ud    r4.4<0;1,0>:ud   {I@1}
// Load order[expert * capacity + base + 8t + i]: the token-slot id of the value.
(W)     send.ugm (1|M0)          r7       r6      null:0  0x0            0x02108580           {A@1,$4} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mul (1|M0)               acc0.0<1>:ud  r7.0<0;1,0>:ud    r5.6<0;1,0>:uw   {$4.dst}
(W)     mach (1|M0)              r9.0<1>:ud    r7.0<0;1,0>:ud    r5.3<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r10.0<1>:d    r9.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.6<1>:d     r8.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.7<1>:ud    r8.0<0;1,0>:ud    30:w              
        addc (8|M0)              r12.0<1>:ud   r17.0<1;1,0>:ud   r5.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r11.0<1>:d    r10.0<0;1,0>:d    r5.7<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r13.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$0.src}
        add3 (8|M0)              r14.1<2>:ud   r13.0<1;0>:ud     r16.0<1;0>:ud     r11.0<0>:ud      {I@1}
        mov (8|M0)               r14.0<2>:d    r12.0<1;1,0>:d                  
// Store y[id * n + row] for one live token.
        send.ugm (8|M0)          null     r14     r36:1   0x0            0x04000584           {A@1,$12} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.1) goto (8|M0)                          L16280                  L16280                
L16064:
(W)     addc (1|M0)              r2.0<1>:ud    r103.0<0;1,0>:ud  0x1C:ud              {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r2.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r3.0<0;1,0>:ud    r4.4<0;1,0>:ud   {I@1}
// Load order[expert * capacity + base + 8t + i]: the token-slot id of the value.
(W)     send.ugm (1|M0)          r7       r6      null:0  0x0            0x02108580           {A@1,$4} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mul (1|M0)               acc0.0<1>:ud  r7.0<0;1,0>:ud    r5.6<0;1,0>:uw   {$4.dst}
(W)     mach (1|M0)              r9.0<1>:ud    r7.0<0;1,0>:ud    r5.3<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r10.0<1>:d    r9.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.6<1>:d     r8.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.7<1>:ud    r8.0<0;1,0>:ud    30:w              
        addc (8|M0)              r12.0<1>:ud   r17.0<1;1,0>:ud   r5.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r11.0<1>:d    r10.0<0;1,0>:d    r5.7<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r13.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$12.src}
        add3 (8|M0)              r14.1<2>:ud   r13.0<1;0>:ud     r16.0<1;0>:ud     r11.0<0>:ud      {I@1}
        mov (8|M0)               r14.0<2>:d    r12.0<1;1,0>:d                  
// Store y[id * n + row] for one live token.
        send.ugm (8|M0)          null     r14     r37:1   0x0            0x04000584           {A@1,$4} // wr:2+1, rd:0; store.ugm.d32.a64
L16280:
        join (8|M0)                          L20544                                
L16296:
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r103.4<0;1,0>:d   1:w              
(f1.0)  goto (8|M0)                          L20544                  L20544                
L16328:
(W)     add (1|M0)               r2.0<1>:d     r103.1<0;1,0>:d   8:w               {Compacted}
(W)     add3 (1|M0)              r4.0<1>:d     r111.0<0;0>:d     -r103.1<0;0>:d    -8:w              
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r111.0<0;1,0>:d   r2.0<0;1,0>:d    {I@2}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r111.0<0;1,0>:d   r2.0<0;1,0>:d   
(~f1.1) cmp (8|M0)    (ge)f1.1   null<1>:ud    r19.0<1;1,0>:ud   r5.3<0;1,0>:ud  
(f1.1)  goto (8|M0)                          L18424                  L18424                
L16416:
        shl (8|M0)               r2.0<1>:d     r19.0<1;1,0>:d    2:w               {Compacted}
        shr (8|M0)               r3.0<1>:ud    r19.0<1;1,0>:ud   30:w              
        addc (8|M0)              r17.0<1>:ud   r2.0<1;1,0>:ud    r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r4.0<0;1,0>:ud    0x1:uw             
        add3 (8|M0)              r16.0<1>:ud   acc0.0<1;0>:ud    r3.0<1;0>:ud      r5.1<0>:ud       {I@3}
(W)     addc (1|M0)              r6.0<1>:ud    r103.0<0;1,0>:ud  0x20:ud              {AccWrEn}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r8.0<2>:f     r6.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r8.1<2>:ud    r7.0<0;1,0>:ud    r4.4<0;1,0>:ud   {I@1}
// Load order[expert * capacity + base + 8t + i]: the token-slot id of the value.
(W)     send.ugm (1|M0)          r9       r8      null:0  0x0            0x02108580           {A@1,$5} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mul (1|M0)               acc0.0<1>:ud  r9.0<0;1,0>:ud    r5.6<0;1,0>:uw   {$5.dst}
(W)     mach (1|M0)              r11.0<1>:ud   r9.0<0;1,0>:ud    r5.3<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r2.0<1>:d     r11.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.6<1>:d     r10.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.7<1>:ud    r10.0<0;1,0>:ud   30:w              
        addc (8|M0)              r12.0<1>:ud   r17.0<1;1,0>:ud   r5.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r3.0<1>:d     r2.0<0;1,0>:d     r5.7<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r13.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.allrd                           null                            
        add3 (8|M0)              r14.1<2>:ud   r13.0<1;0>:ud     r16.0<1;0>:ud     r3.0<0>:ud       {I@1}
        mov (8|M0)               r14.0<2>:d    r12.0<1;1,0>:d                  
// Store y[id * n + row] for one live token.
        send.ugm (8|M0)          null     r14     r38:1   0x0            0x04000584           {A@1,$7} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.1) goto (8|M0)                          L18424                  L18424                
L16720:
(W)     addc (1|M0)              r2.0<1>:ud    r103.0<0;1,0>:ud  0x24:ud              {AccWrEn}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r4.0<0;1,0>:d     2:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r2.0<0;1,0>:f                    {Compacted,I@3}
(W)     add (1|M0)               r6.1<2>:ud    r3.0<0;1,0>:ud    r4.4<0;1,0>:ud   {I@1}
// Load order[expert * capacity + base + 8t + i]: the token-slot id of the value.
(W)     send.ugm (1|M0)          r7       r6      null:0  0x0            0x02108580           {A@1,$9} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mul (1|M0)               acc0.0<1>:ud  r7.0<0;1,0>:ud    r5.6<0;1,0>:uw   {$9.dst}
(W)     mach (1|M0)              r9.0<1>:ud    r7.0<0;1,0>:ud    r5.3<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r10.0<1>:d    r9.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.6<1>:d     r8.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.7<1>:ud    r8.0<0;1,0>:ud    30:w              
        addc (8|M0)              r12.0<1>:ud   r17.0<1;1,0>:ud   r5.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r11.0<1>:d    r10.0<0;1,0>:d    r5.7<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r13.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$7.src}
        add3 (8|M0)              r14.1<2>:ud   r13.0<1;0>:ud     r16.0<1;0>:ud     r11.0<0>:ud      {I@1}
        mov (8|M0)               r14.0<2>:d    r12.0<1;1,0>:d                  
// Store y[id * n + row] for one live token.
        send.ugm (8|M0)          null     r14     r39:1   0x0            0x04000584           {A@1,$11} // wr:2+1, rd:0; store.ugm.d32.a64
(f1.1)  goto (8|M0)                          L18424                  L18424                
L16968:
(W)     addc (1|M0)              r2.0<1>:ud    r103.0<0;1,0>:ud  0x28:ud              {AccWrEn}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r4.0<0;1,0>:ud    0x3:uw             
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r2.0<0;1,0>:f                    {Compacted,I@3}
(W)     add (1|M0)               r6.1<2>:ud    r3.0<0;1,0>:ud    r4.4<0;1,0>:ud   {I@1}
// Load order[expert * capacity + base + 8t + i]: the token-slot id of the value.
(W)     send.ugm (1|M0)          r7       r6      null:0  0x0            0x02108580           {A@1,$13} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mul (1|M0)               acc0.0<1>:ud  r7.0<0;1,0>:ud    r5.6<0;1,0>:uw   {$13.dst}
(W)     mach (1|M0)              r9.0<1>:ud    r7.0<0;1,0>:ud    r5.3<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r10.0<1>:d    r9.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.6<1>:d     r8.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.7<1>:ud    r8.0<0;1,0>:ud    30:w              
        addc (8|M0)              r12.0<1>:ud   r17.0<1;1,0>:ud   r5.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r11.0<1>:d    r10.0<0;1,0>:d    r5.7<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r13.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$11.src}
        add3 (8|M0)              r14.1<2>:ud   r13.0<1;0>:ud     r16.0<1;0>:ud     r11.0<0>:ud      {I@1}
        mov (8|M0)               r14.0<2>:d    r12.0<1;1,0>:d                  
// Store y[id * n + row] for one live token.
        send.ugm (8|M0)          null     r14     r40:1   0x0            0x04000584           {A@1,$15} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.0) goto (8|M0)                          L18424                  L18424                
L17216:
(W)     addc (1|M0)              r2.0<1>:ud    r103.0<0;1,0>:ud  0x2C:ud              {AccWrEn}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r4.0<0;1,0>:d     4:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r2.0<0;1,0>:f                    {Compacted,I@3}
(W)     add (1|M0)               r6.1<2>:ud    r3.0<0;1,0>:ud    r4.4<0;1,0>:ud   {I@1}
// Load order[expert * capacity + base + 8t + i]: the token-slot id of the value.
(W)     send.ugm (1|M0)          r7       r6      null:0  0x0            0x02108580           {A@1,$1} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mul (1|M0)               acc0.0<1>:ud  r7.0<0;1,0>:ud    r5.6<0;1,0>:uw   {$1.dst}
(W)     mach (1|M0)              r9.0<1>:ud    r7.0<0;1,0>:ud    r5.3<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r10.0<1>:d    r9.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.6<1>:d     r8.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.7<1>:ud    r8.0<0;1,0>:ud    30:w              
        addc (8|M0)              r12.0<1>:ud   r17.0<1;1,0>:ud   r5.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r11.0<1>:d    r10.0<0;1,0>:d    r5.7<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r13.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$15.src}
        add3 (8|M0)              r14.1<2>:ud   r13.0<1;0>:ud     r16.0<1;0>:ud     r11.0<0>:ud      {I@1}
        mov (8|M0)               r14.0<2>:d    r12.0<1;1,0>:d                  
// Store y[id * n + row] for one live token.
        send.ugm (8|M0)          null     r14     r41:1   0x0            0x04000584           {A@1,$3} // wr:2+1, rd:0; store.ugm.d32.a64
(f0.1)  goto (8|M0)                          L18424                  L18424                
L17464:
(W)     addc (1|M0)              r2.0<1>:ud    r103.0<0;1,0>:ud  0x30:ud              {AccWrEn}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r4.0<0;1,0>:ud    0x5:uw             
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r2.0<0;1,0>:f                    {Compacted,I@3}
(W)     add (1|M0)               r6.1<2>:ud    r3.0<0;1,0>:ud    r4.4<0;1,0>:ud   {I@1}
// Load order[expert * capacity + base + 8t + i]: the token-slot id of the value.
(W)     send.ugm (1|M0)          r7       r6      null:0  0x0            0x02108580           {A@1,$6} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mul (1|M0)               acc0.0<1>:ud  r7.0<0;1,0>:ud    r5.6<0;1,0>:uw   {$6.dst}
(W)     mach (1|M0)              r9.0<1>:ud    r7.0<0;1,0>:ud    r5.3<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r10.0<1>:d    r9.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.6<1>:d     r8.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.7<1>:ud    r8.0<0;1,0>:ud    30:w              
        addc (8|M0)              r12.0<1>:ud   r17.0<1;1,0>:ud   r5.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r11.0<1>:d    r10.0<0;1,0>:d    r5.7<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r13.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$3.src}
        add3 (8|M0)              r14.1<2>:ud   r13.0<1;0>:ud     r16.0<1;0>:ud     r11.0<0>:ud      {I@1}
        mov (8|M0)               r14.0<2>:d    r12.0<1;1,0>:d                  
// Store y[id * n + row] for one live token.
        send.ugm (8|M0)          null     r14     r42:1   0x0            0x04000584           {A@1,$10} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.1) goto (8|M0)                          L18424                  L18424                
L17712:
(W)     addc (1|M0)              r2.0<1>:ud    r103.0<0;1,0>:ud  0x34:ud              {AccWrEn}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r4.0<0;1,0>:d     6:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r2.0<0;1,0>:f                    {Compacted,I@3}
(W)     add (1|M0)               r6.1<2>:ud    r3.0<0;1,0>:ud    r4.4<0;1,0>:ud   {I@1}
// Load order[expert * capacity + base + 8t + i]: the token-slot id of the value.
(W)     send.ugm (1|M0)          r7       r6      null:0  0x0            0x02108580           {A@1,$14} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mul (1|M0)               acc0.0<1>:ud  r7.0<0;1,0>:ud    r5.6<0;1,0>:uw   {$14.dst}
(W)     mach (1|M0)              r9.0<1>:ud    r7.0<0;1,0>:ud    r5.3<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r10.0<1>:d    r9.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.6<1>:d     r8.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.7<1>:ud    r8.0<0;1,0>:ud    30:w              
        addc (8|M0)              r12.0<1>:ud   r17.0<1;1,0>:ud   r5.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r11.0<1>:d    r10.0<0;1,0>:d    r5.7<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r13.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$10.src}
        add3 (8|M0)              r14.1<2>:ud   r13.0<1;0>:ud     r16.0<1;0>:ud     r11.0<0>:ud      {I@1}
        mov (8|M0)               r14.0<2>:d    r12.0<1;1,0>:d                  
// Store y[id * n + row] for one live token.
        send.ugm (8|M0)          null     r14     r43:1   0x0            0x04000584           {A@1,$2} // wr:2+1, rd:0; store.ugm.d32.a64
(f1.0)  goto (8|M0)                          L18424                  L18424                
L17960:
(W)     addc (1|M0)              r2.0<1>:ud    r103.0<0;1,0>:ud  0x38:ud              {AccWrEn}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r4.0<0;1,0>:ud    0x7:uw             
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r2.0<0;1,0>:f                    {Compacted,I@3}
(W)     add (1|M0)               r6.1<2>:ud    r3.0<0;1,0>:ud    r4.4<0;1,0>:ud   {I@1}
// Load order[expert * capacity + base + 8t + i]: the token-slot id of the value.
(W)     send.ugm (1|M0)          r7       r6      null:0  0x0            0x02108580           {A@1,$8} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mul (1|M0)               acc0.0<1>:ud  r7.0<0;1,0>:ud    r5.6<0;1,0>:uw   {$8.dst}
(W)     mach (1|M0)              r9.0<1>:ud    r7.0<0;1,0>:ud    r5.3<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r10.0<1>:d    r9.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.6<1>:d     r8.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.7<1>:ud    r8.0<0;1,0>:ud    30:w              
        addc (8|M0)              r12.0<1>:ud   r17.0<1;1,0>:ud   r5.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r11.0<1>:d    r10.0<0;1,0>:d    r5.7<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r13.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$2.src}
        add3 (8|M0)              r14.1<2>:ud   r13.0<1;0>:ud     r16.0<1;0>:ud     r11.0<0>:ud      {I@1}
        mov (8|M0)               r14.0<2>:d    r12.0<1;1,0>:d                  
// Store y[id * n + row] for one live token.
        send.ugm (8|M0)          null     r14     r44:1   0x0            0x04000584           {A@1,$0} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.1) goto (8|M0)                          L18424                  L18424                
L18208:
(W)     addc (1|M0)              r2.0<1>:ud    r103.0<0;1,0>:ud  0x3C:ud              {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r2.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r3.0<0;1,0>:ud    r4.4<0;1,0>:ud   {I@1}
// Load order[expert * capacity + base + 8t + i]: the token-slot id of the value.
(W)     send.ugm (1|M0)          r7       r6      null:0  0x0            0x02108580           {A@1,$12} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mul (1|M0)               acc0.0<1>:ud  r7.0<0;1,0>:ud    r5.6<0;1,0>:uw   {$12.dst}
(W)     mach (1|M0)              r9.0<1>:ud    r7.0<0;1,0>:ud    r5.3<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r10.0<1>:d    r9.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.6<1>:d     r8.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.7<1>:ud    r8.0<0;1,0>:ud    30:w              
        addc (8|M0)              r12.0<1>:ud   r17.0<1;1,0>:ud   r5.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r11.0<1>:d    r10.0<0;1,0>:d    r5.7<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r13.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$0.src}
        add3 (8|M0)              r14.1<2>:ud   r13.0<1;0>:ud     r16.0<1;0>:ud     r11.0<0>:ud      {I@1}
        mov (8|M0)               r14.0<2>:d    r12.0<1;1,0>:d                  
// Store y[id * n + row] for one live token.
        send.ugm (8|M0)          null     r14     r45:1   0x0            0x04000584           {A@1,$4} // wr:2+1, rd:0; store.ugm.d32.a64
L18424:
        join (8|M0)                          L20544                                
L18440:
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r18.0<1;1,0>:ud   r5.3<0;1,0>:ud  
(W)     mov (1|M0)               r2.0<1>:hf    0x1:hf                             
(f0.0)  sel (8|M0)               r6.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw              {F@1}
(f1.0)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        or (8|M0)     (ne)f1.0   null<1>:uw    r3.0<1;1,0>:uw    r6.0<1;1,0>:uw   {I@1}
(f1.0)  goto (8|M0)                          L20544                  L20544                
L18536:
        shl (8|M0)               r2.0<1>:d     r18.0<1;1,0>:d    2:w               {Compacted}
        shr (8|M0)               r3.0<1>:ud    r18.0<1;1,0>:ud   30:w              
        addc (8|M0)              r17.0<1>:ud   r2.0<1;1,0>:ud    r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r4.0<0;1,0>:ud    0x1:uw             
        add3 (8|M0)              r16.0<1>:ud   acc0.0<1;0>:ud    r3.0<1;0>:ud      r5.1<0>:ud       {I@3}
(W)     addc (1|M0)              r6.0<1>:ud    r103.0<0;1,0>:ud  0x20:ud              {AccWrEn}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r8.0<2>:f     r6.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r8.1<2>:ud    r7.0<0;1,0>:ud    r4.4<0;1,0>:ud   {I@1}
// Load order[expert * capacity + base + 8t + i]: the token-slot id of the value.
(W)     send.ugm (1|M0)          r9       r8      null:0  0x0            0x02108580           {A@1,$5} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mul (1|M0)               acc0.0<1>:ud  r9.0<0;1,0>:ud    r5.6<0;1,0>:uw   {$5.dst}
(W)     mach (1|M0)              r11.0<1>:ud   r9.0<0;1,0>:ud    r5.3<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r2.0<1>:d     r11.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.6<1>:d     r10.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.7<1>:ud    r10.0<0;1,0>:ud   30:w              
        addc (8|M0)              r12.0<1>:ud   r17.0<1;1,0>:ud   r5.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r3.0<1>:d     r2.0<0;1,0>:d     r5.7<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r13.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.allrd                           null                            
        add3 (8|M0)              r14.1<2>:ud   r13.0<1;0>:ud     r16.0<1;0>:ud     r3.0<0>:ud       {I@1}
        mov (8|M0)               r14.0<2>:d    r12.0<1;1,0>:d                  
// Store y[id * n + row] for one live token.
        send.ugm (8|M0)          null     r14     r46:1   0x0            0x04000584           {A@1,$7} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.1) goto (8|M0)                          L20544                  L20544                
L18840:
(W)     addc (1|M0)              r2.0<1>:ud    r103.0<0;1,0>:ud  0x24:ud              {AccWrEn}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r4.0<0;1,0>:d     2:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r2.0<0;1,0>:f                    {Compacted,I@3}
(W)     add (1|M0)               r6.1<2>:ud    r3.0<0;1,0>:ud    r4.4<0;1,0>:ud   {I@1}
// Load order[expert * capacity + base + 8t + i]: the token-slot id of the value.
(W)     send.ugm (1|M0)          r7       r6      null:0  0x0            0x02108580           {A@1,$8} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mul (1|M0)               acc0.0<1>:ud  r7.0<0;1,0>:ud    r5.6<0;1,0>:uw   {$8.dst}
(W)     mach (1|M0)              r9.0<1>:ud    r7.0<0;1,0>:ud    r5.3<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r10.0<1>:d    r9.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.6<1>:d     r8.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.7<1>:ud    r8.0<0;1,0>:ud    30:w              
        addc (8|M0)              r12.0<1>:ud   r17.0<1;1,0>:ud   r5.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r11.0<1>:d    r10.0<0;1,0>:d    r5.7<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r13.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$7.src}
        add3 (8|M0)              r14.1<2>:ud   r13.0<1;0>:ud     r16.0<1;0>:ud     r11.0<0>:ud      {I@1}
        mov (8|M0)               r14.0<2>:d    r12.0<1;1,0>:d                  
// Store y[id * n + row] for one live token.
        send.ugm (8|M0)          null     r14     r47:1   0x0            0x04000584           {A@1,$9} // wr:2+1, rd:0; store.ugm.d32.a64
(f1.0)  goto (8|M0)                          L20544                  L20544                
L19088:
(W)     addc (1|M0)              r2.0<1>:ud    r103.0<0;1,0>:ud  0x28:ud              {AccWrEn}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r4.0<0;1,0>:ud    0x3:uw             
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r2.0<0;1,0>:f                    {Compacted,I@3}
(W)     add (1|M0)               r6.1<2>:ud    r3.0<0;1,0>:ud    r4.4<0;1,0>:ud   {I@1}
// Load order[expert * capacity + base + 8t + i]: the token-slot id of the value.
(W)     send.ugm (1|M0)          r7       r6      null:0  0x0            0x02108580           {A@1,$10} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mul (1|M0)               acc0.0<1>:ud  r7.0<0;1,0>:ud    r5.6<0;1,0>:uw   {$10.dst}
(W)     mach (1|M0)              r9.0<1>:ud    r7.0<0;1,0>:ud    r5.3<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r10.0<1>:d    r9.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.6<1>:d     r8.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.7<1>:ud    r8.0<0;1,0>:ud    30:w              
        addc (8|M0)              r12.0<1>:ud   r17.0<1;1,0>:ud   r5.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r11.0<1>:d    r10.0<0;1,0>:d    r5.7<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r13.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$9.src}
        add3 (8|M0)              r14.1<2>:ud   r13.0<1;0>:ud     r16.0<1;0>:ud     r11.0<0>:ud      {I@1}
        mov (8|M0)               r14.0<2>:d    r12.0<1;1,0>:d                  
// Store y[id * n + row] for one live token.
        send.ugm (8|M0)          null     r14     r48:1   0x0            0x04000584           {A@1,$11} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.1) goto (8|M0)                          L20544                  L20544                
L19336:
(W)     addc (1|M0)              r2.0<1>:ud    r103.0<0;1,0>:ud  0x2C:ud              {AccWrEn}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r4.0<0;1,0>:d     4:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r2.0<0;1,0>:f                    {Compacted,I@3}
(W)     add (1|M0)               r6.1<2>:ud    r3.0<0;1,0>:ud    r4.4<0;1,0>:ud   {I@1}
// Load order[expert * capacity + base + 8t + i]: the token-slot id of the value.
(W)     send.ugm (1|M0)          r7       r6      null:0  0x0            0x02108580           {A@1,$12} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mul (1|M0)               acc0.0<1>:ud  r7.0<0;1,0>:ud    r5.6<0;1,0>:uw   {$12.dst}
(W)     mach (1|M0)              r9.0<1>:ud    r7.0<0;1,0>:ud    r5.3<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r10.0<1>:d    r9.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.6<1>:d     r8.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.7<1>:ud    r8.0<0;1,0>:ud    30:w              
        addc (8|M0)              r12.0<1>:ud   r17.0<1;1,0>:ud   r5.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r11.0<1>:d    r10.0<0;1,0>:d    r5.7<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r13.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$11.src}
        add3 (8|M0)              r14.1<2>:ud   r13.0<1;0>:ud     r16.0<1;0>:ud     r11.0<0>:ud      {I@1}
        mov (8|M0)               r14.0<2>:d    r12.0<1;1,0>:d                  
// Store y[id * n + row] for one live token.
        send.ugm (8|M0)          null     r14     r49:1   0x0            0x04000584           {A@1,$13} // wr:2+1, rd:0; store.ugm.d32.a64
(f0.0)  goto (8|M0)                          L20544                  L20544                
L19584:
(W)     addc (1|M0)              r2.0<1>:ud    r103.0<0;1,0>:ud  0x30:ud              {AccWrEn}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r4.0<0;1,0>:ud    0x5:uw             
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r2.0<0;1,0>:f                    {Compacted,I@3}
(W)     add (1|M0)               r6.1<2>:ud    r3.0<0;1,0>:ud    r4.4<0;1,0>:ud   {I@1}
// Load order[expert * capacity + base + 8t + i]: the token-slot id of the value.
(W)     send.ugm (1|M0)          r7       r6      null:0  0x0            0x02108580           {A@1,$14} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mul (1|M0)               acc0.0<1>:ud  r7.0<0;1,0>:ud    r5.6<0;1,0>:uw   {$14.dst}
(W)     mach (1|M0)              r9.0<1>:ud    r7.0<0;1,0>:ud    r5.3<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r10.0<1>:d    r9.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.6<1>:d     r8.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.7<1>:ud    r8.0<0;1,0>:ud    30:w              
        addc (8|M0)              r12.0<1>:ud   r17.0<1;1,0>:ud   r5.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r11.0<1>:d    r10.0<0;1,0>:d    r5.7<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r13.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$13.src}
        add3 (8|M0)              r14.1<2>:ud   r13.0<1;0>:ud     r16.0<1;0>:ud     r11.0<0>:ud      {I@1}
        mov (8|M0)               r14.0<2>:d    r12.0<1;1,0>:d                  
// Store y[id * n + row] for one live token.
        send.ugm (8|M0)          null     r14     r50:1   0x0            0x04000584           {A@1,$15} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.1) goto (8|M0)                          L20544                  L20544                
L19832:
(W)     addc (1|M0)              r2.0<1>:ud    r103.0<0;1,0>:ud  0x34:ud              {AccWrEn}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r4.0<0;1,0>:d     6:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r2.0<0;1,0>:f                    {Compacted,I@3}
(W)     add (1|M0)               r6.1<2>:ud    r3.0<0;1,0>:ud    r4.4<0;1,0>:ud   {I@1}
// Load order[expert * capacity + base + 8t + i]: the token-slot id of the value.
(W)     send.ugm (1|M0)          r7       r6      null:0  0x0            0x02108580           {A@1,$0} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mul (1|M0)               acc0.0<1>:ud  r7.0<0;1,0>:ud    r5.6<0;1,0>:uw   {$0.dst}
(W)     mach (1|M0)              r9.0<1>:ud    r7.0<0;1,0>:ud    r5.3<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r10.0<1>:d    r9.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.6<1>:d     r8.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.7<1>:ud    r8.0<0;1,0>:ud    30:w              
        addc (8|M0)              r12.0<1>:ud   r17.0<1;1,0>:ud   r5.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r11.0<1>:d    r10.0<0;1,0>:d    r5.7<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r13.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$15.src}
        add3 (8|M0)              r14.1<2>:ud   r13.0<1;0>:ud     r16.0<1;0>:ud     r11.0<0>:ud      {I@1}
        mov (8|M0)               r14.0<2>:d    r12.0<1;1,0>:d                  
// Store y[id * n + row] for one live token.
        send.ugm (8|M0)          null     r14     r51:1   0x0            0x04000584           {A@1,$1} // wr:2+1, rd:0; store.ugm.d32.a64
(f1.0)  goto (8|M0)                          L20544                  L20544                
L20080:
(W)     addc (1|M0)              r2.0<1>:ud    r103.0<0;1,0>:ud  0x38:ud              {AccWrEn}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r4.0<0;1,0>:ud    0x7:uw             
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r2.0<0;1,0>:f                    {Compacted,I@3}
(W)     add (1|M0)               r6.1<2>:ud    r3.0<0;1,0>:ud    r4.4<0;1,0>:ud   {I@1}
// Load order[expert * capacity + base + 8t + i]: the token-slot id of the value.
(W)     send.ugm (1|M0)          r7       r6      null:0  0x0            0x02108580           {A@1,$2} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mul (1|M0)               acc0.0<1>:ud  r7.0<0;1,0>:ud    r5.6<0;1,0>:uw   {$2.dst}
(W)     mach (1|M0)              r9.0<1>:ud    r7.0<0;1,0>:ud    r5.3<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r10.0<1>:d    r9.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.6<1>:d     r8.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.7<1>:ud    r8.0<0;1,0>:ud    30:w              
        addc (8|M0)              r12.0<1>:ud   r17.0<1;1,0>:ud   r5.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r11.0<1>:d    r10.0<0;1,0>:d    r5.7<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r13.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$1.src}
        add3 (8|M0)              r14.1<2>:ud   r13.0<1;0>:ud     r16.0<1;0>:ud     r11.0<0>:ud      {I@1}
        mov (8|M0)               r14.0<2>:d    r12.0<1;1,0>:d                  
// Store y[id * n + row] for one live token.
        send.ugm (8|M0)          null     r14     r52:1   0x0            0x04000584           {A@1,$3} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.1) goto (8|M0)                          L20544                  L20544                
L20328:
(W)     addc (1|M0)              r2.0<1>:ud    r103.0<0;1,0>:ud  0x3C:ud              {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r2.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r3.0<0;1,0>:ud    r4.4<0;1,0>:ud   {I@1}
// Load order[expert * capacity + base + 8t + i]: the token-slot id of the value.
(W)     send.ugm (1|M0)          r7       r6      null:0  0x0            0x02108580           {A@1,$4} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mul (1|M0)               acc0.0<1>:ud  r7.0<0;1,0>:ud    r5.6<0;1,0>:uw   {$4.dst}
(W)     mach (1|M0)              r9.0<1>:ud    r7.0<0;1,0>:ud    r5.3<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r10.0<1>:d    r9.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.6<1>:d     r8.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.7<1>:ud    r8.0<0;1,0>:ud    30:w              
        addc (8|M0)              r12.0<1>:ud   r17.0<1;1,0>:ud   r5.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r11.0<1>:d    r10.0<0;1,0>:d    r5.7<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r13.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$3.src}
        add3 (8|M0)              r14.1<2>:ud   r13.0<1;0>:ud     r16.0<1;0>:ud     r11.0<0>:ud      {I@1}
        mov (8|M0)               r14.0<2>:d    r12.0<1;1,0>:d                  
// Store y[id * n + row] for one live token.
        send.ugm (8|M0)          null     r14     r53:1   0x0            0x04000584           {A@1,$5} // wr:2+1, rd:0; store.ugm.d32.a64
L20544:
        join (8|M0)                          L20560                                
L20560:
(W)     mov (8|M0)               r127.0<1>:f   r102.0<1;1,0>:f                  {Compacted}
// End of thread.
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L20584:
(W)     mov (16|M0)              null<1>:ud    0xB93783E9:ud                             
(W)     mov (16|M0)              null<1>:ud    0x1E5214BA:ud                             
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
