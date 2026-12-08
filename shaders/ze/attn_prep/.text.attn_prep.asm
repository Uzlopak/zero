// attn_prep: RMSNorm + rotary over 256-wide heads (port of shaders/qwen35_attn_prep.comp; source shaders/ze/attn_prep.cl).
// Grid (heads + kv, tokens), 128 work-items per group. Groups 0..heads-1 take query heads from the interleaved [query][gate] projection;
// the next kv groups normalize keys into the cache [position][kv head][256] and append values. Baseline from
// `ocloc compile -device arl-h -cl-intel-greater-than-4GB-buffer-required`; hand-kept from here on. Logical SIMD16 ((16|M0) = two 8-wide halves).
// Tokens: {$n} send scoreboard waits, {I@n}/{F@n}/{A@n} distance to the producing instruction.
// 
// Arguments (inferred from use): qg*, q_w*, k_w*, q*, k*, v*, keys*, values*, step*, heads (N), kv (EXTRA), width (256), rope (rotary dims).
// Group id x = head slot (r54/r55 hold the group ids), group id y = token. query = head < heads; slot = query ? head : head - heads;
// source = query ? (token*heads + slot)*2*width : (token*kv + slot)*width. Everything up to the lane loops is group-uniform scalar code.
// Bit parity with Vulkan (see attn_prep.cl): square = fma(raw[lane], raw[lane], raw[lane+128]^2) (Vulkan unrolls the two trips),
// lane sum in sum16 order, scale = rsqrt(total * (1/width) + epsilon), pow(b, e) = exp2(e * log2 b), sin/cos on the angle directly.
// Prologue (compiler boilerplate): read the per-thread and cross-thread payload with block reads.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     and (1|M0)               r127.0<1>:uw  r0.4<0;1,0>:uw    0xFF:uw             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x40:ud              {I@2}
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
(W)     send.dc0 (8|M0)          r5       r127    null:0  0x0            0x022843FD           {A@1,$2} // wr:1h+0, rd:2; oword aligned block read x4
(W)     mov (8|M0)               r54.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.allwr                           ($0,$2)                
(W)     addc (1|M0)              r2.0<1>:ud    r6.0<0;1,0>:ud    0x4:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r55.0<1>:d    r54.6<0;1,0>:d                   {I@3}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$1.dst}
(W)     mov (1|M0)               r8.0<2>:f     r2.0<0;1,0>:f                    {Compacted,I@3}
(W)     add (1|M0)               r8.1<2>:ud    r3.0<0;1,0>:ud    r6.1<0;1,0>:ud   {I@1}
// fetch step.tokens (step* + 4) into r9; groups with token >= tokens leave
(W)     send.ugm (1|M0)          r9       r8      null:0  0x0            0x02108580           {A@1,$3} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     cmp (16|M0)   (lt)f1.0   null<1>:d     r55.0<0;1,0>:ud   r9.0<0;1,0>:ud   {$3.dst}
(~f1.0) goto (16|M0)                         L4080                  L4080                
L424:
(W)     mov (2|M0)               r2.0<1>:f     r6.0<1;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r55.1<1>:f    r54.1<0;1,0>:f                   {Compacted}
// fetch step.position, tokens, epsilon, rope_base (four words) into r56.0..r56.3
(W)     send.ugm (1|M0)          r56      r2      null:0  0x0            0x0210B580           {A@2,$4} // wr:1+0, rd:1; load.ugm.d32x4t.a64
(W)     cmp (16|M0)   (lt)f0.0   null<1>:d     r55.1<0;1,0>:ud   r6.2<0;1,0>:ud   {F@1}
(f0.0)  goto (16|M0)                         L568                  L568                
// key/value group (head >= heads): slot = head - heads, source = (token*kv + slot) * width
L488:
(W)     mul (1|M0)               acc0.0<1>:d   r55.0<0;1,0>:d    r6.6<0;1,0>:uw   {Compacted}
(W)     mach (1|M0)              r8.0<1>:d     r55.0<0;1,0>:d    r6.3<0;1,0>:d    {Compacted}
(W)     mov (2|M0)               r55.4<1>:f    r4.4<1;1,0>:f                   
(W)     mov (2|M0)               r55.6<1>:ud   r5.0<1;1,0>:ud                  
(W)     add3 (1|M0)              r55.2<1>:d    r8.0<0;0>:d       r55.1<0;0>:d      -r6.2<0>:d       {I@2}
        goto (16|M0)                         L568                  L648                
L568:
        join (16|M0)                         L648                                
// query group: source = (token*heads + slot) * 2 * width
L584:
(W)     mul (1|M0)               acc0.0<1>:d   r55.0<0;1,0>:d    r6.4<0;1,0>:uw   {Compacted}
(W)     mach (1|M0)              r2.0<1>:d     r55.0<0;1,0>:d    r6.2<0;1,0>:d    {Compacted,$4.src}
(W)     mov (2|M0)               r55.4<1>:ud   r4.2<1;1,0>:ud                   {F@1}
(W)     add (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     r55.1<0;1,0>:d   {Compacted,I@2}
(W)     mov (2|M0)               r55.6<1>:ud   r4.0<1;1,0>:ud                  
(W)     shl (1|M0)               r55.2<1>:d    r3.0<0;1,0>:d     1:w               {Compacted,I@2}
L648:
        join (16|M0)                         L4080                                
// Pass 1: each lane squares raw[lane] and raw[lane + 128]: acc0 = b*b, square = fma(a, a, acc0) (mul, then mac); then the lane sum
L664:
(W)     mul (1|M0)               acc0.0<1>:d   r55.2<0;1,0>:d    r6.8<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r57.0<1>:d    r55.2<0;1,0>:d    r6.4<0;1,0>:d   
        mov (16|M0)              r8.0<1>:d     r1.0<1;1,0>:uw                  
        sync.nop                             null                             {Compacted,$4.src}
(W)     shl (1|M0)               r2.0<1>:d     r57.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r12.0<1>:ud   r57.0<0;1,0>:ud   30:w              
(W)     addc (1|M0)              r58.0<1>:ud   r2.0<0;1,0>:ud    r55.6<0;1,0>:ud  {AccWrEn,I@2}
        shl (16|M0)              r10.0<1>:d    r8.0<1;1,0>:d     2:w               {Compacted}
(W)     mov (1|M0)               r14.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        shr (16|M0)              r8.0<1>:ud    r8.0<1;1,0>:ud    30:w              
        addc (8|M0)              r15.0<1>:ud   r58.0<0;1,0>:ud   r10.0<1;1,0>:ud  {AccWrEn,Compacted,I@3}
(W)     add3 (1|M0)              r55.3<1>:ud   r14.0<0;0>:ud     r12.0<0;0>:ud     r55.7<0>:ud      {I@3}
        mov (8|M0)               r32.0<2>:d    r15.0<1;1,0>:d                   {I@2}
        add3 (8|M0)              r17.0<1>:ud   acc0.0<1;0>:ud    r55.3<0;0>:ud     r8.0<1>:ud       {I@2}
        addc (8|M8)              r16.0<1>:ud   r58.0<0;1,0>:ud   r11.0<1;1,0>:ud  {AccWrEn}
        mov (8|M0)               r32.1<2>:d    r17.0<1;1,0>:d                   {I@2}
        add3 (8|M8)              r18.0<1>:ud   acc0.0<1;0>:ud    r55.3<0;0>:ud     r9.0<1>:ud      
        addc (8|M0)              r19.0<1>:ud   r15.0<1;1,0>:ud   0x200:ud              {AccWrEn,Compacted}
        mov (8|M8)               r34.0<2>:d    r16.0<1;1,0>:d                   {I@4}
        mov (8|M0)               r21.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r20.0<1>:ud   r16.0<1;1,0>:ud   0x200:ud              {AccWrEn}
        add (8|M0)               r23.1<2>:ud   r21.0<1;1,0>:ud   r17.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r23.0<2>:d    r19.0<1;1,0>:d                  
        add (8|M8)               r25.1<2>:ud   r22.0<1;1,0>:ud   r18.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r25.0<2>:d    r20.0<1;1,0>:d                  
        mov (8|M8)               r34.1<2>:d    r18.0<1;1,0>:d                  
        send.ugm (16|M0)         r30      r23     null:0  0x0            0x08200580           {A@2,$5} // wr:4+0, rd:2; load.ugm.d32.a64
        send.ugm (16|M0)         r36      r32     null:0  0x0            0x08200580           {A@1,$6} // wr:4+0, rd:2; load.ugm.d32.a64
(W)     mov (8|M0)               r38.0<1>:w    0x76543210:v                              
(W)     add (8|M0)               r38.8<1>:w    r38.0<1;1,0>:w    8:w               {I@1}
        cmp (16|M0)   (eq)f1.1   null<1>:w     r38.0<1;1,0>:w    0:w               {I@1}
        mul (16|M0)              acc0.0<1>:f   r30.0<1;1,0>:f    r30.0<1;1,0>:f   {Compacted,$5.dst}
        mad (16|M0)              r39.0<1>:f    acc0.0<1;0>:f     r36.0<1;0>:f      r36.0<1>:f       {$6.dst}
(W)     mov (4|M0)               r67.0<1>:f    r39.0<1;1,0>:f                   {F@1}
(W)     mov (4|M0)               r61.4<1>:f    r39.4<1;1,0>:f                  
(W)     mov (4|M0)               r68.0<1>:f    r40.0<1;1,0>:f                  
(W)     mov (4|M0)               r62.4<1>:f    r40.4<1;1,0>:f                  
(~f1.1) goto (16|M0)                         L1400                  L1400                
L1200:
(W)     add (1|M0)               r2.0<1>:f     r67.0<0;1,0>:f    r67.1<0;1,0>:f   {Compacted,F@4}
(W)     add (1|M0)               r3.0<1>:f     r67.2<0;1,0>:f    r67.3<0;1,0>:f  
(W)     add (1|M0)               r7.0<1>:f     r61.4<0;1,0>:f    r61.5<0;1,0>:f   {F@5}
(W)     add (1|M0)               r8.0<1>:f     r61.6<0;1,0>:f    r61.7<0;1,0>:f  
(W)     add (1|M0)               r11.0<1>:f    r68.0<0;1,0>:f    r68.1<0;1,0>:f   {Compacted,F@6}
(W)     add (1|M0)               r12.0<1>:f    r68.2<0;1,0>:f    r68.3<0;1,0>:f  
(W)     add (1|M0)               r14.0<1>:f    r62.4<0;1,0>:f    r62.5<0;1,0>:f   {F@7}
(W)     add (1|M0)               r15.0<1>:f    r62.6<0;1,0>:f    r62.7<0;1,0>:f  
(W)     add (1|M0)               r6.6<1>:f     r2.0<0;1,0>:f     r3.0<0;1,0>:f    {Compacted,F@7}
(W)     add (1|M0)               r9.0<1>:f     r7.0<0;1,0>:f     r8.0<0;1,0>:f    {Compacted,F@6}
(W)     add (1|M0)               r13.0<1>:f    r11.0<0;1,0>:f    r12.0<0;1,0>:f   {Compacted,F@5}
(W)     add (1|M0)               r16.0<1>:f    r14.0<0;1,0>:f    r15.0<0;1,0>:f   {Compacted,F@4}
(W)     add (1|M0)               r10.0<1>:f    r6.6<0;1,0>:f     r9.0<0;1,0>:f    {Compacted,F@3}
(W)     add (1|M0)               r17.0<1>:f    r13.0<0;1,0>:f    r16.0<0;1,0>:f   {Compacted,F@2}
(W)     shl (1|M0)               r19.0<1>:d    r54.8<0;1,0>:ub   2:w              
(W)     add (1|M0)               r18.0<1>:f    r10.0<0;1,0>:f    r17.0<0;1,0>:f   {Compacted,F@1}
// store partial[subgroup id] = subgroup sum
(W)     send.slm (1|M0)          null     r19     r18:1   0x0            0x02008504           {A@1,$7} // wr:1+1, rd:0; store.slm.d32x1t.a32
// Subgroup sum done (sum16 order, lane 0 as scalars above); lane 0 of each subgroup stored its sum to SLM partial[sgid].
L1400:
        join (16|M0)                         L4080                                
// Workgroup barrier: SLM fence, signal, wait.
L1416:
(W)     send.slm (1|M0)          r2       r54     null:0  0x0            0x0210001F           {$8} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted}
(W)     mov (2|M0)               r3.10<1>:ub   r54.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$8.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$9} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
// Lanes with local id >= width leave.
        mov (16|M0)              r59.0<1>:d    r1.0<1;1,0>:uw                  
        cmp (16|M0)   (gt)f0.1   null<1>:d     r6.4<0;1,0>:ud    r59.0<1;1,0>:ud  {I@1}
(~f0.1) goto (16|M0)                         L4080                  L4080                
// Pass 2 setup (scalars), interleaved: partial[0..7] in one SLM block load (r3.0..7), total = 0 + partial[0] + ... +
// partial[7] in order (r13); 1/width by math.inv (r15), scale = rsqrt(total * (1/width) + epsilon) (mad + math.rsqt,
// r56.5); half_dims = rope / 2 (r56.4), log2(rope_base) by math.log (r57.1), 1/rope by math.inv (r56.6), at = position
// + token as float (r56.7).
L1552:
(W)     mov (1|M0)               r2.0<1>:ud    0x0:uw                             
(W)     add (1|M0)               r17.0<1>:d    r56.0<0;1,0>:d    r55.0<0;1,0>:d   {Compacted,$4.dst}
        sync.nop                             null                             {Compacted,$9.src}
(W)     send.slm (1|M0)          r3       r2      null:0  0x0            0x0210C500           {A@2,$10} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     mul (1|M0)               acc0.0<1>:d   r17.0<0;1,0>:d    r6.6<0;1,0>:uw   {Compacted,I@1}
(W)     mov (1|M0)               r14.0<1>:f    r6.4<0;1,0>:ud                   {Compacted}
(W)     mach (1|M0)              r20.0<1>:d    r17.0<0;1,0>:d    r6.3<0;1,0>:d    {Compacted}
        sync.nop                             null                             {Compacted,F@1}
(W)     math.inv (1|M0)          r15.0<1>:f    r14.0<0;1,0>:f                   {$11}
(W)     add (1|M0)               r6.6<1>:f     r3.0<0;1,0>:f     0.0:f               {Compacted,$10.dst}
(W)     add3 (1|M0)              r21.0<1>:d    r20.0<0;0>:d      r55.1<0;0>:d      -r6.2<0>:d       {I@1}
(W)     add (1|M0)               r7.0<1>:f     r6.6<0;1,0>:f     r3.1<0;1,0>:f    {F@1}
(W)     mul (1|M0)               acc0.0<1>:d   r21.0<0;1,0>:d    r6.8<0;1,0>:uw   {Compacted,I@1}
(W)     add (1|M0)               r8.0<1>:f     r7.0<0;1,0>:f     r3.2<0;1,0>:f    {Compacted,F@1}
(W)     mach (1|M0)              r61.0<1>:d    r21.0<0;1,0>:d    r6.4<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r9.0<1>:f     r8.0<0;1,0>:f     r3.3<0;1,0>:f    {Compacted,F@1}
(W)     mul (1|M0)               acc0.0<1>:d   r55.0<0;1,0>:d    r6.4<0;1,0>:uw   {Compacted}
(W)     add (1|M0)               r10.0<1>:f    r9.0<0;1,0>:f     r3.4<0;1,0>:f    {Compacted,F@1}
(W)     mov (1|M0)               r18.0<1>:f    r6.5<0;1,0>:ud                   {Compacted,$7.src}
(W)     add (1|M0)               r11.0<1>:f    r10.0<0;1,0>:f    r3.5<0;1,0>:f    {Compacted,F@2}
(W)     mach (1|M0)              r22.0<1>:d    r55.0<0;1,0>:d    r6.2<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r12.0<1>:f    r11.0<0;1,0>:f    r3.6<0;1,0>:f    {Compacted,F@1}
(W)     shr (1|M0)               r56.4<1>:ud   r6.5<0;1,0>:ud    1:w              
(W)     add (1|M0)               r13.0<1>:f    r12.0<0;1,0>:f    r3.7<0;1,0>:f    {Compacted,F@1}
(W)     math.log (1|M0)          r57.1<1>:f    r56.3<0;1,0>:f                   {$12}
        sync.nop                             null                             {Compacted,$11.dst}
(W)     mad (1|M0)               r16.0<1>:f    r56.2<0;0>:f      r15.0<0;0>:f      r13.0<0>:f       {Compacted,F@1}
(W)     math.inv (1|M0)          r56.6<1>:f    r18.0<0;1,0>:f                   {$13}
(W)     add (1|M0)               r23.0<1>:d    r22.0<0;1,0>:d    r55.1<0;1,0>:d   {Compacted,I@2}
        sync.nop                             null                             {Compacted,F@1}
(W)     math.rsqt (1|M0)         r56.5<1>:f    r16.0<0;1,0>:f                   {$14}
        sync.allwr                           ($13,$14)                
(W)     cmp (16|M0)   (eq)f0.1   null<1>:d     r56.4<0;1,0>:d    0:w               {I@2}
(W)     mul (1|M0)               acc0.0<1>:d   r23.0<0;1,0>:d    r6.8<0;1,0>:uw   {Compacted,I@2}
(W)     mov (1|M0)               r57.2<1>:d    r55.4<0;1,0>:d                  
(W)     mov (1|M0)               r57.3<1>:d    r55.5<0;1,0>:d                  
(W)     mov (1|M0)               r57.4<1>:f    r5.4<0;1,0>:f                   
(W)     mov (1|M0)               r57.5<1>:f    r5.5<0;1,0>:f                   
(W)     mov (1|M0)               r57.6<1>:d    r5.2<0;1,0>:d                   
(W)     mov (1|M0)               r57.7<1>:d    r5.3<0;1,0>:d                   
(W)     mov (1|M0)               r58.1<1>:d    r5.6<0;1,0>:d                   
(W)     mov (1|M0)               r58.2<1>:d    r5.7<0;1,0>:d                   
(W)     mov (1|M0)               r58.3<1>:d    r4.6<0;1,0>:d                   
(W)     mov (1|M0)               r58.4<1>:d    r4.7<0;1,0>:d                   
(W)     mov (1|M0)               r56.7<1>:f    r17.0<0;1,0>:ud                  {Compacted}
(W)     mach (1|M0)              r62.0<1>:d    r23.0<0;1,0>:d    r6.4<0;1,0>:d    {Compacted}
// Pass 2 loop over i = lane, lane+128: result = raw[i] * scale * weight[i]; for i < rope the rotary mix follows; then the stores
L2088:
        shl (16|M0)              r2.0<1>:d     r59.0<1;1,0>:d    2:w               {Compacted}
        addc (8|M0)              r7.0<1>:ud    r58.0<0;1,0>:ud   r2.0<1;1,0>:ud   {AccWrEn,Compacted,I@1}
        shr (16|M0)              r12.0<1>:ud   r59.0<1;1,0>:ud   30:w              
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r8.0<1>:ud    r58.0<0;1,0>:ud   r3.0<1;1,0>:ud   {AccWrEn}
        sync.nop                             null                             {Compacted,$1.src}
        add3 (8|M0)              r17.0<1>:ud   r10.0<1;0>:ud     r55.3<0;0>:ud     r12.0<1>:ud      {A@1}
        mov (8|M8)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r15.0<1>:ud   r2.0<1;1,0>:ud    r57.2<0;1,0>:ud  {AccWrEn,Compacted,$12.dst}
        add3 (8|M8)              r18.0<1>:ud   r14.0<1;0>:ud     r55.3<0;0>:ud     r13.0<1>:ud      {I@2}
        mov (8|M0)               r19.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$15.src}
        addc (8|M8)              r16.0<1>:ud   r3.0<1;1,0>:ud    r57.2<0;1,0>:ud  {AccWrEn}
        mov (8|M0)               r20.1<2>:ud   r17.0<1;1,0>:ud                 
        mov (8|M8)               r22.1<2>:ud   r18.0<1;1,0>:ud                  {I@4}
        mov (8|M0)               r20.0<2>:d    r7.0<1;1,0>:d                   
        mov (8|M8)               r26.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M8)               r22.0<2>:d    r8.0<1;1,0>:d                   
        add3 (8|M0)              r29.1<2>:ud   r19.0<1;0>:ud     r12.0<1;0>:ud     r57.3<0>:ud      {I@7}
        send.ugm (16|M0)         r27      r20     null:0  0x0            0x08200580           {A@2,$2} // wr:4+0, rd:2; load.ugm.d32.a64
        add3 (8|M8)              r31.1<2>:ud   r26.0<1;0>:ud     r13.0<1;0>:ud     r57.3<0>:ud     
        mov (8|M0)               r29.0<2>:d    r15.0<1;1,0>:d                  
        mov (8|M8)               r31.0<2>:d    r16.0<1;1,0>:d                  
        cmp (16|M0)   (lt)f1.0   null<1>:d     r59.0<1;1,0>:ud   r6.5<0;1,0>:ud  
        send.ugm (16|M0)         r33      r29     null:0  0x0            0x08200580           {A@2,$3} // wr:4+0, rd:2; load.ugm.d32.a64
        mul (16|M0)              acc0.0<1>:f   r27.0<1;1,0>:f    r56.5<0;1,0>:f   {Compacted,$2.dst}
        mul (16|M0)              r63.0<1>:f    acc0.0<1;1,0>:f   r33.0<1;1,0>:f   {Compacted,$3.dst}
(~f1.0) goto (16|M0)                         L3368                  L3368                
L2440:
(~f0.1) goto (16|M0)                         L2488                  L2488                
L2456:
        mov (16|M0)              r65.0<1>:ud   0xD0000000:ud                             
        goto (16|M0)                         L2488                  L2888                
L2488:
        join (16|M0)                         L2888                                
// i % half_dims and the partner index other = i < half_dims ? i + half_dims : i - half_dims (integer division by a runtime value)
L2504:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r8.0<1>:f     r56.4<0;1,0>:ud                  {Compacted,A@1}
(W)     mov (1|M0)               r14.0<1>:f    0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r13.0<1>:f    r8.0<0;1,0>:f                    {@2,$4}
        mov (16|M0)              r11.0<1>:f    r59.0<1;1,0>:ud                  {Compacted}
        sync.nop                             null                             {Compacted,$4.dst}
(W)     mad (1|M0)               r15.0<1>:f    r13.0<0;0>:f      r14.0<0;0>:f      r13.0<0>:f       {Compacted,F@2}
(W)     mov (1|M0)               r9.0<1>:ud    r8.0<0;1,0>:f                   
        mov (16|M0)              r18.0<1>:ud   r11.0<1;1,0>:f                   {F@2}
        mul (16|M0)              r16.0<1>:f    r11.0<1;1,0>:f    r15.0<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r10.0<1>:d    r56.4<0;1,0>:d    -r9.0<0;1,0>:d   {Compacted,I@2}
        add (16|M0)              r18.0<1>:d    r59.0<1;1,0>:d    -r18.0<1;1,0>:d  {Compacted,I@2}
        mov (16|M0)              r20.0<1>:ud   r16.0<1;1,0>:f                   {F@1}
(W)     mov (1|M0)               r24.0<1>:f    r10.0<0;1,0>:ud                  {Compacted,I@3}
        mov (16|M0)              r25.0<1>:f    r18.0<1;1,0>:ud                  {Compacted,I@2}
        mov (16|M0)              r30.0<1>:f    r20.0<1;1,0>:ud                  {Compacted,I@1}
        mad (16|M0)              acc0.0<1>:f   r11.0<1;0>:f      r30.0<1;0>:f      -r8.0<0>:f       {Compacted,F@1}
        mad (16|M0)              acc2.0<1>:f   r25.0<1;0>:f      r30.0<1;0>:f      -r24.0<0>:f      {Compacted}
        add (16|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f   acc2.0<1;1,0>:f 
        mul (16|M0)              r38.0<1>:f    r15.0<0;1,0>:f    acc0.0<1;1,0>:f 
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.src}
        mov (16|M0)              r42.0<1>:ud   r38.0<1;1,0>:f                   {A@1}
        add (16|M0)              r42.0<1>:d    r42.0<1;1,0>:d    r20.0<1;1,0>:d   {Compacted,I@1}
(W)     mul (8|M0)               acc0.0<1>:d   r42.0<1;1,0>:d    r56.8<0;1,0>:uw  {Compacted,I@1}
        mach (8|M0)              r42.0<1>:d    r42.0<1;1,0>:d    r56.4<0;1,0>:d   {Compacted}
(W)     mul (8|M8)               acc0.0<1>:d   r43.0<1;1,0>:d    r56.8<0;1,0>:uw 
        mach (8|M8)              r43.0<1>:d    r43.0<1;1,0>:d    r56.4<0;1,0>:d   {Compacted}
        add (16|M0)              r44.0<1>:d    r59.0<1;1,0>:d    -r42.0<1;1,0>:d  {Compacted,I@1}
        cmp (16|M0)   (lt)f1.1   null<1>:d     r44.0<1;1,0>:ud   r56.4<0;1,0>:ud  {I@1}
(~f1.1) sel (16|M0)              r48.0<1>:d    r56.4<0;1,0>:d    0:w              
        add3 (16|M0)             r48.0<1>:d    r59.0<1;0>:d      -r42.0<1;0>:d     -r48.0<1>:d      {I@1}
        mov (16|M0)              r50.0<1>:f    r48.0<1;1,0>:ud                  {Compacted,I@1}
        mul (16|M0)              r65.0<1>:f    r50.0<1;1,0>:f    -2.0:f               {Compacted,F@1}
L2888:
        join (16|M0)                         L3368                                
// angle = at * exp2(((-2 * pair) * (1/rope)) * log2(rope_base)); partner = raw[other] * scale * weight[other]
L2904:
        cmp (16|M0)   (lt)f1.1   null<1>:d     r59.0<1;1,0>:ud   r56.4<0;1,0>:ud 
        mul (16|M0)              r39.0<1>:f    r65.0<1;1,0>:f    r56.6<0;1,0>:f   {Compacted,F@1}
(f1.1)  sel (16|M0)              r2.0<1>:d     r56.4<0;1,0>:d    -r56.4<0;1,0>:d 
        add (16|M0)              r7.0<1>:d     r59.0<1;1,0>:d    r2.0<1;1,0>:d    {Compacted,I@1}
        shl (16|M0)              r9.0<1>:d     r7.0<1;1,0>:d     2:w               {Compacted,I@1}
        addc (8|M0)              r11.0<1>:ud   r58.0<0;1,0>:ud   r9.0<1;1,0>:ud   {AccWrEn,Compacted,I@1}
        shr (16|M0)              r16.0<1>:ud   r7.0<1;1,0>:ud    30:w              
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r12.0<1>:ud   r58.0<0;1,0>:ud   r10.0<1;1,0>:ud  {AccWrEn}
        add3 (8|M0)              r21.0<1>:ud   r14.0<1;0>:ud     r55.3<0;0>:ud     r16.0<1>:ud      {I@2}
        mov (8|M8)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r19.0<1>:ud   r9.0<1;1,0>:ud    r57.2<0;1,0>:ud  {AccWrEn,Compacted}
        add3 (8|M8)              r22.0<1>:ud   r18.0<1;0>:ud     r55.3<0;0>:ud     r17.0<1>:ud      {I@2}
        mov (8|M0)               r23.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r20.0<1>:ud   r10.0<1;1,0>:ud   r57.2<0;1,0>:ud  {AccWrEn}
        mov (8|M0)               r24.1<2>:ud   r21.0<1;1,0>:ud                 
        mov (8|M8)               r26.1<2>:ud   r22.0<1;1,0>:ud                  {I@4}
        mov (8|M0)               r24.0<2>:d    r11.0<1;1,0>:d                  
        mov (8|M8)               r30.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M8)               r26.0<2>:d    r12.0<1;1,0>:d                  
        add3 (8|M0)              r33.1<2>:ud   r23.0<1;0>:ud     r16.0<1;0>:ud     r57.3<0>:ud      {I@7}
        send.ugm (16|M0)         r31      r24     null:0  0x0            0x08200580           {A@2,$5} // wr:4+0, rd:2; load.ugm.d32.a64
        add3 (8|M8)              r35.1<2>:ud   r30.0<1;0>:ud     r17.0<1;0>:ud     r57.3<0>:ud      {$0.src}
        mov (8|M0)               r33.0<2>:d    r19.0<1;1,0>:d                  
        mov (8|M8)               r35.0<2>:d    r20.0<1;1,0>:d                  
        mul (16|M0)              r39.0<1>:f    r39.0<1;1,0>:f    r57.1<0;1,0>:f   {Compacted,F@1}
        send.ugm (16|M0)         r37      r33     null:0  0x0            0x08200580           {A@1,$6} // wr:4+0, rd:2; load.ugm.d32.a64
// exp2 of (-2*pair/rope) * log2(rope_base)
        math.exp (16|M0)         r41.0<1>:f    r39.0<1;1,0>:f                   {@1,$7}
        mul (16|M0)              r43.0<1>:f    r41.0<1;1,0>:f    r56.7<0;1,0>:f   {Compacted,$7.dst}
// sin(angle) and cos(angle) on the angle in radians (hardware math functions)
        math.sin (16|M0)         r48.0<1>:f    r43.0<1;1,0>:f                   {@1,$8}
        math.cos (16|M0)         r52.0<1>:f    r43.0<1;1,0>:f                   {$9}
        mul (16|M0)              acc0.0<1>:f   r31.0<1;1,0>:f    r56.5<0;1,0>:f   {Compacted,$5.dst}
        mul (16|M0)              r46.0<1>:f    acc0.0<1;1,0>:f   r37.0<1;1,0>:f   {Compacted,$6.dst}
(f1.1)  mov (16|M0)              r46.0<1>:f    -r46.0<1;1,0>:f                  {Compacted,F@1}
        sync.nop                             null                             {Compacted,$8.dst}
        mul (16|M0)              acc0.0<1>:f   r46.0<1;1,0>:f    r48.0<1;1,0>:f   {Compacted,F@1}
        mad (16|M0)              r63.0<1>:f    acc0.0<1;0>:f     r52.0<1;0>:f      r63.0<1>:f       {$9.dst}
// i >= rope: no rotation
L3368:
        join (16|M0)                         L4080                                
// store: queries to q[(token*heads + slot)*width + i]; keys to keys[dst] and values[dst] = v[source + i] with dst = (at*kv + slot)*width + i
L3384:
(f0.0)  goto (16|M0)                         L3856                  L3856                
L3400:
        add (16|M0)              r2.0<1>:d     r61.0<0;1,0>:d    r59.0<1;1,0>:d   {Compacted}
        shl (16|M0)              r7.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@1}
        addc (8|M0)              r14.0<1>:ud   r7.0<1;1,0>:ud    r57.4<0;1,0>:ud  {AccWrEn,Compacted,A@1}
        shr (16|M0)              r12.0<1>:ud   r2.0<1;1,0>:ud    30:w              
        mov (8|M0)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r15.0<1>:ud   r8.0<1;1,0>:ud    r57.4<0;1,0>:ud  {AccWrEn}
        add3 (8|M0)              r19.1<2>:ud   r18.0<1;0>:ud     r12.0<1;0>:ud     r57.5<0>:ud      {I@2}
        mov (8|M8)               r23.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r19.0<2>:d    r14.0<1;1,0>:d                  
        add3 (8|M8)              r21.1<2>:ud   r23.0<1;0>:ud     r13.0<1;0>:ud     r57.5<0>:ud      {I@2}
        mov (8|M8)               r21.0<2>:d    r15.0<1;1,0>:d                  
        add (16|M0)              r24.0<1>:d    r57.0<0;1,0>:d    r59.0<1;1,0>:d   {Compacted}
        send.ugm (16|M0)         null     r19     r63:2   0x0            0x08000584           {A@2,$15} // wr:4+2, rd:0; store.ugm.d32.a64
        shl (16|M0)              r26.0<1>:d    r24.0<1;1,0>:d    2:w               {Compacted,I@1}
        addc (8|M0)              r28.0<1>:ud   r26.0<1;1,0>:ud   r57.6<0;1,0>:ud  {AccWrEn,Compacted,I@1}
        shr (16|M0)              r24.0<1>:ud   r24.0<1;1,0>:ud   30:w              
        mov (8|M0)               r30.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r29.0<1>:ud   r27.0<1;1,0>:ud   r57.6<0;1,0>:ud  {AccWrEn}
        add3 (8|M0)              r31.1<2>:ud   r30.0<1;0>:ud     r24.0<1;0>:ud     r57.7<0>:ud      {I@2}
        mov (8|M8)               r35.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r31.0<2>:d    r28.0<1;1,0>:d                  
        add3 (8|M8)              r33.1<2>:ud   r35.0<1;0>:ud     r25.0<1;0>:ud     r57.7<0>:ud      {I@2}
        mov (8|M8)               r33.0<2>:d    r29.0<1;1,0>:d                  
        addc (8|M0)              r38.0<1>:ud   r7.0<1;1,0>:ud    r58.1<0;1,0>:ud  {AccWrEn,Compacted}
        mov (8|M0)               r42.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r39.0<1>:ud   r8.0<1;1,0>:ud    r58.1<0;1,0>:ud  {AccWrEn}
        sync.nop                             null                             {Compacted,$0.src}
        add3 (8|M0)              r43.1<2>:ud   r42.0<1;0>:ud     r12.0<1;0>:ud     r58.2<0>:ud      {I@2}
        mov (8|M8)               r50.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r43.0<2>:d    r38.0<1;1,0>:d                  
        add3 (8|M8)              r45.1<2>:ud   r50.0<1;0>:ud     r13.0<1;0>:ud     r58.2<0>:ud      {I@2}
        mov (8|M8)               r45.0<2>:d    r39.0<1;1,0>:d                  
        send.ugm (16|M0)         r36      r31     null:0  0x0            0x08200580           {$10} // wr:4+0, rd:2; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$10.dst}
        send.ugm (16|M0)         null     r43     r36:2   0x0            0x08000584           {A@1,$0} // wr:4+2, rd:0; store.ugm.d32.a64
        goto (16|M0)                         L3856                  L4024                
L3856:
        join (16|M0)                         L4024                                
L3872:
        add (16|M0)              r8.0<1>:d     r62.0<0;1,0>:d    r59.0<1;1,0>:d   {Compacted}
        shl (16|M0)              r10.0<1>:d    r8.0<1;1,0>:d     2:w               {Compacted,I@1}
        addc (8|M0)              r12.0<1>:ud   r10.0<1;1,0>:ud   r58.3<0;1,0>:ud  {AccWrEn,Compacted,I@1}
        shr (16|M0)              r8.0<1>:ud    r8.0<1;1,0>:ud    30:w              
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r13.0<1>:ud   r11.0<1;1,0>:ud   r58.3<0;1,0>:ud  {AccWrEn}
        add3 (8|M0)              r15.1<2>:ud   r14.0<1;0>:ud     r8.0<1;0>:ud      r58.4<0>:ud      {I@2}
        mov (8|M8)               r19.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$15.src}
        mov (8|M0)               r15.0<2>:d    r12.0<1;1,0>:d                  
        add3 (8|M8)              r17.1<2>:ud   r19.0<1;0>:ud     r9.0<1;0>:ud      r58.4<0>:ud      {I@2}
        mov (8|M8)               r17.0<2>:d    r13.0<1;1,0>:d                  
        send.ugm (16|M0)         null     r15     r63:2   0x0            0x08000584           {A@1,$1} // wr:4+2, rd:0; store.ugm.d32.a64
// next i (loop back to L2088 while i < width)
L4024:
        join (16|M0)                         L4080                                
L4040:
        add (16|M0)              r59.0<1>:d    r59.0<1;1,0>:d    128:w               {Compacted}
        cmp (16|M0)   (lt)f1.0   null<1>:d     r59.0<1;1,0>:ud   r6.4<0;1,0>:ud   {I@1}
(f1.0)  goto.b (16|M0)                       L4080                  L2088                
// Exit: lanes rejoin and the thread ends.
L4080:
        join (16|M0)                         L4096                                
L4096:
(W)     mov (8|M0)               r127.0<1>:f   r54.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
// Trailer after the thread ends: compiler marker words and illegal-instruction padding.
L4120:
(W)     mov (16|M0)              null<1>:ud    0x4E958525:ud                             
(W)     mov (16|M0)              null<1>:ud    0xDE0B1FD2:ud                             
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
