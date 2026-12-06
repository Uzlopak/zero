// norm: RMSNorm, one 128-work-item group per token (port of shaders/qwen35_norm.comp; source shaders/ze/norm.cl).
// Baseline from `ocloc compile -device arl-h -cl-intel-greater-than-4GB-buffer-required`; hand-kept from here on.
// Runs at logical SIMD16 (a (16|M0) instruction is two 8-wide halves) so the lane layout equals Vulkan's subgroup-16 shader.
// Tokens: {$n} send scoreboard waits, {I@n}/{F@n}/{A@n} distance to the producing integer/float/any-pipe instruction.
//
// Registers (meanings inferred from use):
//   r4.0/r4.1 delta* lo/hi, r4.2/r4.3 w*, r4.4/r4.5 y*, r4.6/r4.7 h*   (inline payload, saved from r1 by the prologue)
//   r5.2 width, r5.3 flags;  r30.0 group id = token index;  r30.1/r30.2 step* lo/hi;  r31.0 = step.tokens, r32.0 = step.epsilon
//   r43 target row start = group * width;  r31.4 scale;  r31.3 total of the eight subgroup sums
//   per lane: lane id, row base index, running square sum, loop index i (see the pass loops)
// Bit parity with Vulkan: the lane sum is built in sum16()'s order (see norm.cl), and total/width + epsilon is one mad with 1/width.

// Prologue (compiler boilerplate): read the per-thread and cross-thread payload with block reads.
L0:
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
(W)     mov (8|M0)               r27.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     mov (1|M0)               r30.1<1>:d    r5.0<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r30.2<1>:d    r5.1<0;1,0>:d                   
        sync.nop                             null                             {Compacted,$0.dst}
(W)     addc (1|M0)              r2.0<1>:ud    r30.1<0;1,0>:ud   0x4:ud              {AccWrEn,I@2}
(W)     mov (1|M0)               r30.0<1>:d    r27.1<0;1,0>:d                  
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$1.dst}
(W)     mov (1|M0)               r6.0<2>:f     r2.0<0;1,0>:f                    {Compacted,I@3}
(W)     add (1|M0)               r6.1<2>:ud    r3.0<0;1,0>:ud    r30.2<0;1,0>:ud  {I@1}
// Fetch step.tokens (step* + 4) into r31; leave the whole group when group id >= tokens (uniform per group).
(W)     send.ugm (1|M0)          r31      r6      null:0  0x0            0x02108580           {A@1,$3} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     cmp (16|M0)   (lt)f0.0   null<1>:d     r30.0<0;1,0>:ud   r31.0<0;1,0>:ud  {$3.dst}
(~f0.0) goto (16|M0)                         L2672                  L2672                
L456:
(W)     addc (1|M0)              r2.0<1>:ud    r30.1<0;1,0>:ud   0x8:ud              {AccWrEn}
(W)     and (1|M0)               r7.0<1>:d     r5.3<0;1,0>:d     4:w               {Compacted}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r2.0<0;1,0>:f                    {Compacted,I@3}
(W)     add (1|M0)               r6.1<2>:ud    r3.0<0;1,0>:ud    r30.2<0;1,0>:ud  {I@1}
(W)     cmp (1|M0)    (eq)f1.0   r10.0<1>:d    r7.0<0;1,0>:d     0:w              
// Fetch step.epsilon (step* + 8) into r32. flags bit 2 picks the row: base = (last ? tokens-1 : group) * width.
(W)     send.ugm (1|M0)          r32      r6      null:0  0x0            0x02108580           {A@1,$4} // wr:1+0, rd:1; load.ugm.d32x1t.a64
        mov (16|M0)              r61.0<1>:d    r1.0<1;1,0>:uw                  
(W)     add (1|M0)               r8.0<1>:d     r31.0<0;1,0>:d    -1:w               {Compacted}
        cmp (16|M0)   (gt)f0.0   null<1>:d     r5.2<0;1,0>:ud    r61.0<1;1,0>:ud  {I@2}
(W)     bfn.0xD8 (1|M0)          r11.0<1>:ud   r10.0<0;0>:ud     r30.0<0;0>:ud     r8.0<0>:ud       {I@2} // s0&s1|~s0&s2
(W)     mul (1|M0)               acc0.0<1>:d   r11.0<0;1,0>:d    r5.4<0;1,0>:uw   {Compacted,I@1}
(W)     mach (1|M0)              r33.0<1>:d    r11.0<0;1,0>:d    r5.2<0;1,0>:d    {Compacted}
(f0.0)  goto (16|M0)                         L664                  L664                
L632:
        mov (16|M0)              r66.0<1>:ud   0x0:ud                             
        goto (16|M0)                         L664                  L1208                
L664:
        join (16|M0)                         L1208                                
// Pass 1: square = sum over i = lane, lane+128, ... of v*v with v = h[base+i] (+ delta[base+i] written back to h when flags bit 0).
L680:
(W)     and (1|M0)               r2.0<1>:d     r5.3<0;1,0>:d     1:w               {Compacted}
        mov (16|M0)              r63.0<1>:f    r61.0<1;1,0>:f                   {Compacted}
        mov (16|M0)              r66.0<1>:f    0.0:f                               {Compacted,I@4}
(W)     cmp (16|M0)   (eq)f0.1   null<1>:d     r2.0<0;1,0>:d     0:w               {I@1}
(W)     mov (1|M0)               r30.3<1>:d    r4.6<0;1,0>:d                   
(W)     mov (1|M0)               r30.4<1>:d    r4.7<0;1,0>:d                   
(W)     mov (1|M0)               r30.5<1>:d    r4.0<0;1,0>:d                   
(W)     mov (1|M0)               r30.6<1>:d    r4.1<0;1,0>:d                   
L784:
        add (16|M0)              r2.0<1>:d     r33.0<0;1,0>:d    r63.0<1;1,0>:d   {Compacted,F@2}
        shl (16|M0)              r68.0<1>:d    r2.0<1;1,0>:d     2:w               {Compacted,I@1}
        sync.nop                             null                             {Compacted,$4.src}
        addc (8|M0)              r6.0<1>:ud    r68.0<1;1,0>:ud   r30.3<0;1,0>:ud  {AccWrEn,Compacted,I@1}
        shr (16|M0)              r70.0<1>:ud   r2.0<1;1,0>:ud    30:w              
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r7.0<1>:ud    r69.0<1;1,0>:ud   r30.3<0;1,0>:ud  {AccWrEn}
        sync.nop                             null                             {Compacted,$5.src}
        add3 (8|M0)              r72.1<2>:ud   r8.0<1;0>:ud      r70.0<1;0>:ud     r30.4<0>:ud      {I@2}
        mov (8|M8)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r72.0<2>:d    r6.0<1;1,0>:d                   
        add3 (8|M8)              r74.1<2>:ud   r9.0<1;0>:ud      r71.0<1;0>:ud     r30.4<0>:ud      {I@2}
        mov (8|M8)               r74.0<2>:d    r7.0<1;1,0>:d                   
// load h[base + i] (64-bit addresses r72 = h* + 4*(base+i), 16 lanes)
        send.ugm (16|M0)         r76      r72     null:0  0x0            0x08200580           {A@1,$6} // wr:4+0, rd:2; load.ugm.d32.a64
(f0.1)  goto (16|M0)                         L1120                  L1120                
L968:
        addc (8|M0)              r2.0<1>:ud    r68.0<1;1,0>:ud   r30.5<0;1,0>:ud  {AccWrEn,Compacted}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r3.0<1>:ud    r69.0<1;1,0>:ud   r30.5<0;1,0>:ud  {AccWrEn}
        add3 (8|M0)              r9.1<2>:ud    r8.0<1;0>:ud      r70.0<1;0>:ud     r30.6<0>:ud      {I@2}
        mov (8|M8)               r13.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r9.0<2>:d     r2.0<1;1,0>:d                   
        add3 (8|M8)              r11.1<2>:ud   r13.0<1;0>:ud     r71.0<1;0>:ud     r30.6<0>:ud      {I@2}
        mov (8|M8)               r11.0<2>:d    r3.0<1;1,0>:d                   
// load delta[base + i]; v = h + delta; store v back to h[base + i]
        send.ugm (16|M0)         r14      r9      null:0  0x0            0x08200580           {A@1,$7} // wr:4+0, rd:2; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$7.dst}
        add (16|M0)              r76.0<1>:f    r76.0<1;1,0>:f    r14.0<1;1,0>:f   {Compacted,$6.dst}
        send.ugm (16|M0)         null     r72     r76:2   0x0            0x08000584           {A@1,$5} // wr:4+2, rd:0; store.ugm.d32.a64
L1120:
        join (16|M0)                         L1208                                
L1136:
        add (16|M0)              r78.0<1>:d    r63.0<1;1,0>:d    128:w               {Compacted}
        cmp (16|M0)   (lt)f1.1   null<1>:d     r78.0<1;1,0>:ud   r5.2<0;1,0>:ud   {I@1}
// square += v * v (fused multiply-add); i += 128; loop while i < width
        mad (16|M0)              r66.0<1>:f    r66.0<1;0>:f      r76.0<1;0>:f      r76.0<1>:f       {Compacted,$6.dst}
(~f1.1) goto (16|M0)                         L1208                  L1208                
L1184:
        mov (16|M0)              r63.0<1>:f    r78.0<1;1,0>:f                   {Compacted}
(W)     jmpi                                 L784                                
L1208:
        join (16|M0)                         L2672                                
// Lane sum in Vulkan's order. The shuffles became plain register moves: lane 0 reads each lane's square as scalars
// and adds them as ((a0+a1)+(a2+a3)) + ((a4+a5)+(a6+a7)) + (((a8+a9)+(a10+a11)) + ((a12+a13)+(a14+a15))). Only lane 0 uses the result.
L1224:
(W)     mov (8|M0)               r2.0<1>:w     0x76543210:v                              
(W)     mov (4|M0)               r53.0<1>:f    r66.0<1;1,0>:f                   {F@2}
(W)     add (8|M0)               r2.8<1>:w     r2.0<1;1,0>:w     8:w               {I@1}
(W)     mov (4|M0)               r32.4<1>:f    r66.4<1;1,0>:f                   {$4.dst}
        cmp (16|M0)   (eq)f1.0   null<1>:w     r2.0<1;1,0>:w     0:w               {I@1}
(W)     mov (4|M0)               r65.0<1>:f    r67.0<1;1,0>:f                  
(W)     mov (4|M0)               r33.4<1>:ud   r67.4<1;1,0>:ud                 
(~f1.0) goto (16|M0)                         L1552                  L1552                
L1352:
(W)     add (1|M0)               r2.0<1>:f     r53.0<0;1,0>:f    r53.1<0;1,0>:f   {Compacted,A@3}
(W)     add (1|M0)               r3.0<1>:f     r53.2<0;1,0>:f    r53.3<0;1,0>:f  
(W)     add (1|M0)               r6.0<1>:f     r32.4<0;1,0>:f    r32.5<0;1,0>:f   {F@4}
(W)     add (1|M0)               r7.0<1>:f     r32.6<0;1,0>:f    r32.7<0;1,0>:f  
(W)     add (1|M0)               r10.0<1>:f    r65.0<0;1,0>:f    r65.1<0;1,0>:f   {Compacted,F@5}
(W)     add (1|M0)               r11.0<1>:f    r65.2<0;1,0>:f    r65.3<0;1,0>:f  
(W)     add (1|M0)               r13.0<1>:f    r33.4<0;1,0>:f    r33.5<0;1,0>:f   {I@2}
(W)     add (1|M0)               r14.0<1>:f    r33.6<0;1,0>:f    r33.7<0;1,0>:f  
(W)     add (1|M0)               r5.7<1>:f     r2.0<0;1,0>:f     r3.0<0;1,0>:f    {Compacted,F@7}
(W)     add (1|M0)               r8.0<1>:f     r6.0<0;1,0>:f     r7.0<0;1,0>:f    {Compacted,F@6}
(W)     add (1|M0)               r12.0<1>:f    r10.0<0;1,0>:f    r11.0<0;1,0>:f   {Compacted,F@5}
(W)     add (1|M0)               r15.0<1>:f    r13.0<0;1,0>:f    r14.0<0;1,0>:f   {Compacted,F@4}
(W)     add (1|M0)               r9.0<1>:f     r5.7<0;1,0>:f     r8.0<0;1,0>:f    {Compacted,F@3}
(W)     add (1|M0)               r16.0<1>:f    r12.0<0;1,0>:f    r15.0<0;1,0>:f   {Compacted,F@2}
(W)     shl (1|M0)               r18.0<1>:d    r27.8<0;1,0>:ub   2:w              
(W)     add (1|M0)               r17.0<1>:f    r9.0<0;1,0>:f     r16.0<0;1,0>:f   {Compacted,F@1}
// Lane 0 of each subgroup stores its sum to SLM word subgroup id (partial[sgid]).
(W)     send.slm (1|M0)          null     r18     r17:1   0x0            0x02008504           {A@1,$8} // wr:1+1, rd:0; store.slm.d32x1t.a32
L1552:
        join (16|M0)                         L2672                                
L1568:
// Workgroup barrier: SLM fence, then signal the barrier and wait.
(W)     send.slm (1|M0)          r2       r27     null:0  0x0            0x0210001F           {$9} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted}
(W)     mov (2|M0)               r3.10<1>:ub   r27.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$9.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$10} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     mul (1|M0)               acc0.0<1>:d   r5.5<0;1,0>:d     r5.8<0;1,0>:uw  
(W)     mach (1|M0)              r6.0<1>:d     r5.5<0;1,0>:d     r5.4<0;1,0>:d   
(W)     mul (1|M0)               acc0.0<1>:d   r6.0<0;1,0>:d     r5.12<0;1,0>:uw  {Compacted,I@1}
(W)     mach (1|M0)              r7.0<1>:d     r6.0<0;1,0>:d     r5.6<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r8.0<1>:d     r7.0<0;1,0>:d     15:w               {Compacted,I@1}
(W)     shr (1|M0)               r30.7<1>:ud   r8.0<0;1,0>:ud    4:w               {I@1}
(W)     cmp (16|M0)   (eq)f0.1   null<1>:d     r30.7<0;1,0>:d    0:w               {I@1}
(~f0.1) goto (16|M0)                         L1784                  L1784                
L1760:
(W)     mov (1|M0)               r31.1<1>:f    0.0:f                               {Compacted}
        goto (16|M0)                         L1784                  L1936                
L1784:
        join (16|M0)                         L1936                                
L1800:
(W)     mov (1|M0)               r31.2<1>:d    0:w                              
(W)     mov (1|M0)               r31.3<1>:f    0.0:f                               {Compacted}
// total = partial[0] + partial[1] + ... in order (r31.3 accumulates), sequential like the Vulkan loop.
L1824:
(W)     shl (1|M0)               r2.0<1>:d     r31.2<0;1,0>:d    2:w               {Compacted,I@1}
(W)     add (1|M0)               r31.2<1>:d    r31.2<0;1,0>:d    1:w              
        sync.nop                             null                             {Compacted,$10.src}
(W)     send.slm (1|M0)          r3       r2      null:0  0x0            0x02108500           {A@2,$11} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     cmp (16|M0)   (lt)f1.0   null<1>:d     r31.2<0;1,0>:ud   r30.7<0;1,0>:ud  {I@1}
        sync.nop                             null                             {Compacted,$11.dst}
(W)     add (1|M0)               r31.3<1>:f    r31.3<0;1,0>:f    r3.0<0;1,0>:f    {Compacted,F@1}
(W)     mov (1|M0)               r31.1<1>:f    r31.3<0;1,0>:f                   {F@1}
(f1.0)  goto.b (16|M0)                       L1936                  L1824                
L1936:
        join (16|M0)                         L2672                                
L1952:
(~f0.0) goto (16|M0)                         L2672                  L2672                
L1968:
(W)     mov (1|M0)               r2.0<1>:f     r5.2<0;1,0>:ud                   {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r30.0<0;1,0>:d    r5.4<0;1,0>:uw   {Compacted}
        sync.nop                             null                             {Compacted,F@1}
// scale = rsqrt(total * (1/width) + epsilon): 1/width by math.inv, total*(1/width)+epsilon as one mad, then math.rsqt.
(W)     math.inv (1|M0)          r5.7<1>:f     r2.0<0;1,0>:f                    {$12}
(W)     mad (1|M0)               r6.0<1>:f     r32.0<0;0>:f      r5.7<0;0>:f       r31.1<0>:f       {$12.dst}
(W)     mov (1|M0)               r31.5<1>:d    r4.6<0;1,0>:d                   
        sync.nop                             null                             {Compacted,F@1}
(W)     math.rsqt (1|M0)         r31.4<1>:f    r6.0<0;1,0>:f                    {$13}
(W)     mov (1|M0)               r31.6<1>:d    r4.7<0;1,0>:d                   
(W)     mov (1|M0)               r31.7<1>:d    r4.2<0;1,0>:d                   
(W)     mov (1|M0)               r32.1<1>:d    r4.3<0;1,0>:d                   
(W)     mov (1|M0)               r32.2<1>:d    r4.4<0;1,0>:d                   
(W)     mov (1|M0)               r32.3<1>:d    r4.5<0;1,0>:d                   
(W)     mach (1|M0)              r43.0<1>:d    r30.0<0;1,0>:d    r5.2<0;1,0>:d    {Compacted}
// Pass 2: y[target + i] = h[base + i] * scale * w[i], i = lane, lane+128, ... (two loads, two multiplies in this order, one store).
L2152:
        add (16|M0)              r8.0<1>:d     r33.0<0;1,0>:d    r61.0<1;1,0>:d   {Compacted}
        shl (16|M0)              r10.0<1>:d    r8.0<1;1,0>:d     2:w               {Compacted,I@1}
        sync.nop                             null                             {Compacted,$13.dst}
        addc (8|M0)              r12.0<1>:ud   r10.0<1;1,0>:ud   r31.5<0;1,0>:ud  {AccWrEn,Compacted,I@1}
        shl (16|M0)              r14.0<1>:d    r61.0<1;1,0>:d    2:w               {Compacted}
        mov (8|M0)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$8.src}
        addc (8|M8)              r13.0<1>:ud   r11.0<1;1,0>:ud   r31.5<0;1,0>:ud  {AccWrEn}
        shr (16|M0)              r8.0<1>:ud    r8.0<1;1,0>:ud    30:w              
        mov (8|M8)               r19.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r20.0<1>:ud   r14.0<1;1,0>:ud   r31.7<0;1,0>:ud  {AccWrEn,Compacted,I@5}
        shr (16|M0)              r28.0<1>:ud   r61.0<1;1,0>:ud   30:w              
        mov (8|M0)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r21.0<1>:ud   r15.0<1;1,0>:ud   r31.7<0;1,0>:ud  {AccWrEn}
        add3 (8|M0)              r23.1<2>:ud   r18.0<1;0>:ud     r8.0<1;0>:ud      r31.6<0>:ud      {I@6}
        add3 (8|M8)              r25.1<2>:ud   r19.0<1;0>:ud     r9.0<1;0>:ud      r31.6<0>:ud      {I@6}
        mov (8|M0)               r23.0<2>:d    r12.0<1;1,0>:d                  
        mov (8|M8)               r34.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M8)               r25.0<2>:d    r13.0<1;1,0>:d                  
        add3 (8|M0)              r37.1<2>:ud   r22.0<1;0>:ud     r28.0<1;0>:ud     r32.1<0>:ud      {I@7}
// load h[base + i]
        send.ugm (16|M0)         r35      r23     null:0  0x0            0x08200580           {A@2,$15} // wr:4+0, rd:2; load.ugm.d32.a64
        add3 (8|M8)              r39.1<2>:ud   r34.0<1;0>:ud     r29.0<1;0>:ud     r32.1<0>:ud     
        mov (8|M0)               r37.0<2>:d    r20.0<1;1,0>:d                  
        mov (8|M8)               r39.0<2>:d    r21.0<1;1,0>:d                  
        add (16|M0)              r44.0<1>:d    r43.0<0;1,0>:d    r61.0<1;1,0>:d   {Compacted}
// load w[i]
        send.ugm (16|M0)         r41      r37     null:0  0x0            0x08200580           {A@2,$0} // wr:4+0, rd:2; load.ugm.d32.a64
        shl (16|M0)              r46.0<1>:d    r44.0<1;1,0>:d    2:w               {Compacted,I@1}
        addc (8|M0)              r48.0<1>:ud   r46.0<1;1,0>:ud   r32.2<0;1,0>:ud  {AccWrEn,Compacted,I@1}
        add (16|M0)              r61.0<1>:d    r61.0<1;1,0>:d    128:w               {Compacted}
        mov (8|M0)               r50.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r49.0<1>:ud   r47.0<1;1,0>:ud   r32.2<0;1,0>:ud  {AccWrEn}
        shr (16|M0)              r44.0<1>:ud   r44.0<1;1,0>:ud   30:w              
        cmp (16|M0)   (lt)f0.1   null<1>:d     r61.0<1;1,0>:ud   r5.2<0;1,0>:ud   {I@4}
        mov (8|M8)               r54.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$14.src}
        add3 (8|M0)              r57.1<2>:ud   r50.0<1;0>:ud     r44.0<1;0>:ud     r32.3<0>:ud      {I@3}
        add3 (8|M8)              r59.1<2>:ud   r54.0<1;0>:ud     r45.0<1;0>:ud     r32.3<0>:ud      {I@2}
        mov (8|M0)               r57.0<2>:d    r48.0<1;1,0>:d                  
        mov (8|M8)               r59.0<2>:d    r49.0<1;1,0>:d                  
        mul (16|M0)              acc0.0<1>:f   r35.0<1;1,0>:f    r31.4<0;1,0>:f   {Compacted,$15.dst}
        mul (16|M0)              r55.0<1>:f    acc0.0<1;1,0>:f   r41.0<1;1,0>:f   {Compacted,$0.dst}
// store y[target + i]; loop while i < width
        send.ugm (16|M0)         null     r57     r55:2   0x0            0x08000584           {A@1,$14} // wr:4+2, rd:0; store.ugm.d32.a64
(f0.1)  goto.b (16|M0)                       L2672                  L2152                
// Exit: lanes rejoin and the thread ends.
L2672:
        join (16|M0)                         L2688                                
L2688:
(W)     mov (8|M0)               r127.0<1>:f   r27.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
// Trailer after the thread ends: compiler marker words and illegal-instruction padding.
L2712:
(W)     mov (16|M0)              null<1>:ud    0x46ED67C0:ud                             
(W)     mov (16|M0)              null<1>:ud    0xDC5FA884:ud                             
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
