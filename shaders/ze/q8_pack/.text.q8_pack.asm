// q8_pack: one work-item packs one block of 32 floats of one token into int8 words (port of shaders/qwen35_q8_pack.comp).
// Baseline from `ocloc compile -device arl-h -cl-intel-greater-than-4GB-buffer-required` (shaders/ze/q8_pack.cl); hand-kept from here on.
// Tokens: {$n} send scoreboard (dst/src waits), {I@n}/{F@n}/{A@n} distance to the producing integer/float/any-pipe instruction.
//
// Kernel arguments (payload byte offsets from .ze_info): 24 x*, 32 up*, 40 words*, 48 step*, 56 m, 60 k, 64 flags, 68 global size xyz;
// bytes 0-11 global id offset, 12-23 local size. Output words: m*(k/32) block scales as [block][token], then m*k/4 words of 4 int8.
// flags bit 1: the input is SiLU(x) * up. Tokens >= min(m, step.tokens) are written as zeros.
// Registers (meanings inferred from use):
//   on entry  r0 thread header (r0.0 payload base, r0.1 group id x, r0.4 thread index); r1 inline payload, bytes 0-31
//   r4        saved inline payload: r4.0 global id offset x, r4.3 local size x, r4.6/r4.7 x* lo/hi
//   r5, r6    cross-thread payload: r5.0/5.1 up*, r5.2/5.3 words*, r5.4/5.5 step*, r5.6 m, r5.7 k, r6.0 flags
//   r41       unit = this lane's block index;  r6.1 = blocks = k / 32 (it replaces global size x, no longer needed)
//   r43       token = unit / blocks;  r53 = block = unit % blocks;  r6.2 = live = min(m, step.tokens)
//   r6.3/r6.4 x* lo/hi, r6.5/r6.6 up* lo/hi, r6.7 loop counter i;  r44 peak;  r51 scale;  r52 inverse

// Prologue (compiler boilerplate): read the per-thread and cross-thread payload with block reads.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     and (1|M0)               r127.0<1>:uw  r0.4<0;1,0>:uw    0xFF:uw             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x40:ud              {I@2}
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     mad (1|M0)               r127.2<1>:ud  r127.2<0;0>:ud    r127.0<0;0>:uw    0x60:uw              {I@1}
// Save the inline payload from r1 into r4 (the first block read overwrites r1).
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
// r37 = copy of the thread header (group id x lives in r37.1).
(W)     mov (8|M0)               r37.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$2.dst}

// unit = group id x * local size x + local id x + global id offset x (r41);  blocks = k >> 5 (r6.1);
// limit = m * blocks (r42). Lanes with unit >= limit leave the kernel.
(W)     shr (1|M0)               r6.1<1>:ud    r5.7<0;1,0>:ud    5:w               {A@1}
(W)     mul (1|M0)               acc0.0<1>:d   r4.3<0;1,0>:d     r37.2<0;1,0>:uw  {I@3}
(W)     mach (1|M0)              r2.0<1>:d     r4.3<0;1,0>:d     r37.1<0;1,0>:d   {$0.dst}
(W)     mul (1|M0)               acc0.0<1>:d   r5.6<0;1,0>:d     r6.2<0;1,0>:uw   {I@3}
        add3 (8|M0)              r41.0<1>:d    r2.0<0;0>:d       r1.0<1;0>:uw      r4.0<0>:d        {I@2}
(W)     mach (1|M0)              r42.0<1>:d    r5.6<0;1,0>:d     r6.1<0;1,0>:d   
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r41.0<1;1,0>:ud   r42.0<0;1,0>:ud  {I@1}
(~f0.0) goto (8|M0)                          L3664                  L3664                

// token = unit / blocks. Integer division by a run-time value: guard blocks == 0 (quotient -1), else a float
// reciprocal estimate (math.inv) refined with a correction step. (blocks is a constant in the Vulkan shader.)
L432:
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r6.1<0;1,0>:d     0:w              
(~f1.0) goto (8|M0)                          L496                  L496                
L464:
        mov (8|M0)               r43.0<1>:d    -1:w                              
        goto (8|M0)                          L496                  L816                
L496:
        join (8|M0)                          L816                                
L512:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r8.0<1>:f     r6.1<0;1,0>:ud                   {Compacted,A@1}
(W)     mov (1|M0)               r14.0<1>:f    0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r12.0<1>:f    r8.0<0;1,0>:f                    {@2,$3}
        mov (8|M0)               r11.0<1>:f    r41.0<1;1,0>:ud                  {Compacted}
        sync.nop                             null                             {Compacted,$3.dst}
(W)     mad (1|M0)               r15.0<1>:f    r12.0<0;0>:f      r14.0<0;0>:f      r12.0<0>:f       {Compacted,F@2}
(W)     mov (1|M0)               r9.0<1>:ud    r8.0<0;1,0>:f                   
        mov (8|M0)               r17.0<1>:ud   r11.0<1;1,0>:f                   {F@2}
        mul (8|M0)               r16.0<1>:f    r11.0<1;1,0>:f    r15.0<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r10.0<1>:d    r6.1<0;1,0>:d     -r9.0<0;1,0>:d   {Compacted,I@2}
        add (8|M0)               r17.0<1>:d    r41.0<1;1,0>:d    -r17.0<1;1,0>:d  {Compacted,I@2}
        mov (8|M0)               r18.0<1>:ud   r16.0<1;1,0>:f                   {F@1}
(W)     mov (1|M0)               r20.0<1>:f    r10.0<0;1,0>:ud                  {Compacted,I@3}
        mov (8|M0)               r21.0<1>:f    r17.0<1;1,0>:ud                  {Compacted,I@2}
        mov (8|M0)               r26.0<1>:f    r18.0<1;1,0>:ud                  {Compacted,I@1}
        mad (8|M0)               acc0.0<1>:f   r11.0<1;0>:f      r26.0<1;0>:f      -r8.0<0>:f       {Compacted,F@1}
        mad (8|M0)               acc1.0<1>:f   r21.0<1;0>:f      r26.0<1;0>:f      -r20.0<0>:f      {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mul (8|M0)               r30.0<1>:f    r15.0<0;1,0>:f    acc0.0<1;1,0>:f 
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
        mov (8|M0)               r31.0<1>:ud   r30.0<1;1,0>:f                   {A@1}
        add (8|M0)               r32.0<1>:d    r31.0<1;1,0>:d    r18.0<1;1,0>:d   {Compacted,I@1}
(W)     mul (8|M0)               acc0.0<1>:d   r32.0<1;1,0>:d    r6.2<0;1,0>:uw   {Compacted,I@1}
        mach (8|M0)              r32.0<1>:d    r32.0<1;1,0>:d    r6.1<0;1,0>:d    {Compacted}
        add (8|M0)               r32.0<1>:d    r41.0<1;1,0>:d    -r32.0<1;1,0>:d  {Compacted,I@1}
        cmp (8|M0)    (ge)f0.0   r33.0<1>:ud   r32.0<1;1,0>:ud   r6.1<0;1,0>:ud   {Compacted,I@1}
        add3 (8|M0)              r43.0<1>:d    r31.0<1;0>:d      r18.0<1;0>:d      -r33.0<1>:d      {I@1}
L816:
        join (8|M0)                          L3664                                

// live = min(m, step.tokens): fetch step.tokens (step* + 4) into r9, r6.2 = min(m, r9). Also test flags bit 1
// (SwiGLU fold) and prepare r6.3..r6.7 (x*, up*, i = 0) and r46 = unit * 8 (index of the block's first float4).
L832:
(W)     addc (1|M0)              r2.0<1>:ud    r5.4<0;1,0>:ud    0x4:ud              {AccWrEn}
(W)     and (1|M0)               r10.0<1>:d    r6.0<0;1,0>:d     2:w               {Compacted}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$1.dst}
(W)     mov (1|M0)               r8.0<2>:f     r2.0<0;1,0>:f                    {Compacted,I@3}
(W)     add (1|M0)               r8.1<2>:ud    r3.0<0;1,0>:ud    r5.5<0;1,0>:ud   {I@1}
// f1.1 = (flags & 2) == 0, r13 = 1 when there is no fold
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r10.0<0;1,0>:d    0:w              
(W)     send.ugm (1|M0)          r9       r8      null:0  0x0            0x02108580           {A@1,$4} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mov (1|M0)               r11.0<1>:hf   0x1:hf                             
        shl (8|M0)               r46.0<1>:d    r41.0<1;1,0>:d    3:w               {Compacted}
(f1.1)  sel (8|M0)               r13.0<1>:uw   r11.0<0;1,0>:uw   0x0:uw              {F@1}
(W)     mov (1|M0)               r6.3<1>:d     r4.6<0;1,0>:d                   
(W)     mov (1|M0)               r6.4<1>:d     r4.7<0;1,0>:d                   
(W)     mov (1|M0)               r6.5<1>:d     r5.0<0;1,0>:d                   
(W)     mov (1|M0)               r6.6<1>:d     r5.1<0;1,0>:d                   
(W)     mov (1|M0)               r6.7<1>:d     0:w                              
        mov (8|M0)               r44.0<1>:f    0.0:f                               {Compacted}
// r6.2 = live = min(m, step.tokens)
(W)     sel (1|M0)    (lt)f0.0   r6.2<1>:ud    r5.6<0;1,0>:ud    r9.0<0;1,0>:ud   {$4.dst}
// f0.0 / f0.1 = (token >= live): this lane's block lies in a padding row
        cmp (8|M0)    (ge)f0.0   null<1>:ud    r43.0<1;1,0>:ud   r6.2<0;1,0>:ud   {I@1}
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r43.0<1;1,0>:ud   r6.2<0;1,0>:ud  
(f0.0)  sel (8|M0)               r12.0<1>:uw   r11.0<0;1,0>:uw   0x0:uw             
// f0.0 = padding row or no fold: skip the SiLU fold for this lane
        or (8|M0)     (ne)f0.0   null<1>:uw    r12.0<1;1,0>:uw   r13.0<1;1,0>:uw  {I@1}

// Peak loop: i = 0..7, one float4 of the block per iteration; max of |value| into r44.
L1128:
// padding rows read nothing: their values are zero
        cmp (8|M0)    (ge)f1.1   null<1>:ud    r43.0<1;1,0>:ud   r6.2<0;1,0>:ud  
(~f1.1) goto (8|M0)                          L1224                  L1224                
L1160:
        mov (8|M0)               r45.0<1>:ud   0x0:ud                             
        mov (8|M0)               r47.0<1>:ud   0x0:ud                             
        mov (8|M0)               r48.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r49.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L1224                  L1736                
L1224:
        join (8|M0)                          L1736                                
L1240:
// load x[unit * 8 + i] (float4, 64-bit address r9 = x* + 16 * index)
        or (8|M0)                r2.0<1>:d     r46.0<1;1,0>:d    r6.7<0;1,0>:d    {Compacted}
        shl (8|M0)               r50.0<1>:d    r2.0<1;1,0>:d     4:w               {Compacted,I@1}
        shr (8|M0)               r56.0<1>:ud   r2.0<1;1,0>:ud    28:w              
        addc (8|M0)              r3.0<1>:ud    r50.0<1;1,0>:ud   r6.3<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r9.1<2>:ud    r8.0<1;0>:ud      r56.0<1;0>:ud     r6.4<0>:ud       {I@1}
        mov (8|M0)               r9.0<2>:d     r3.0<1;1,0>:d                   
        send.ugm (8|M0)          r11      r9      null:0  0x0            0x04403580           {A@1,$5} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r45.0<1>:f    r11.0<1;1,0>:f                   {Compacted,$5.dst}
        mov (8|M0)               r47.0<1>:f    r12.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r48.0<1>:f    r13.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r49.0<1>:f    r14.0<1;1,0>:f                   {Compacted}
// no fold: use x as is
(f0.0)  goto (8|M0)                          L1736                  L1736                
// SiLU fold: load up[unit*8+i], v = (v * rcp(1 + exp2(v * -log2 e))) * up. math.exp is the native exp2, math.inv the native reciprocal.
L1384:
        addc (8|M0)              r17.0<1>:ud   r50.0<1;1,0>:ud   r6.5<0;1,0>:ud   {AccWrEn,Compacted}
        mul (8|M0)               r2.0<1>:f     r45.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        mov (8|M0)               r20.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mul (8|M0)               r7.0<1>:f     r47.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        add3 (8|M0)              r21.1<2>:ud   r20.0<1;0>:ud     r56.0<1;0>:ud     r6.6<0>:ud       {I@1}
        mov (8|M0)               r21.0<2>:d    r17.0<1;1,0>:d                  
        mul (8|M0)               r9.0<1>:f     r48.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        send.ugm (8|M0)          r23      r21     null:0  0x0            0x04403580           {A@1,$6} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mul (8|M0)               r11.0<1>:f    r49.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        math.exp (8|M0)          r3.0<1>:f     r2.0<1;1,0>:f                    {@4,$7}
        math.exp (8|M0)          r8.0<1>:f     r7.0<1;1,0>:f                    {@3,$8}
        add (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,$7.dst}
        math.exp (8|M0)          r10.0<1>:f    r9.0<1;1,0>:f                    {@3,$9}
        add (8|M0)               r8.0<1>:f     r8.0<1;1,0>:f     1.0:f               {Compacted,$8.dst}
        math.exp (8|M0)          r12.0<1>:f    r11.0<1;1,0>:f                   {@3,$10}
        add (8|M0)               r10.0<1>:f    r10.0<1;1,0>:f    1.0:f               {Compacted,$9.dst}
        add (8|M0)               r12.0<1>:f    r12.0<1;1,0>:f    1.0:f               {Compacted,$10.dst}
        math.inv (8|M0)          r3.0<1>:f     r3.0<1;1,0>:f                    {@4,$11}
        math.inv (8|M0)          r8.0<1>:f     r8.0<1;1,0>:f                    {@3,$12}
        mul (8|M0)               acc0.0<1>:f   r45.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$11.dst}
        math.inv (8|M0)          r10.0<1>:f    r10.0<1;1,0>:f                   {@3,$13}
        mul (8|M0)               acc1.0<1>:f   r47.0<1;1,0>:f    r8.0<1;1,0>:f    {Compacted,$12.dst}
        math.inv (8|M0)          r12.0<1>:f    r12.0<1;1,0>:f                   {@3,$14}
        mul (8|M0)               acc2.0<1>:f   r48.0<1;1,0>:f    r10.0<1;1,0>:f   {Compacted,$13.dst}
        mul (8|M0)               acc3.0<1>:f   r49.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted,$14.dst}
        mul (8|M0)               r45.0<1>:f    acc0.0<1;1,0>:f   r23.0<1;1,0>:f   {Compacted,$6.dst}
        mul (8|M0)               r47.0<1>:f    acc1.0<1;1,0>:f   r24.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r48.0<1>:f    acc2.0<1;1,0>:f   r25.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r49.0<1>:f    acc3.0<1;1,0>:f   r26.0<1;1,0>:f   {Compacted}
// (end of the fold)
L1736:
        join (8|M0)                          L1864                                
// peak = max(peak, |x|, |y|, |z|, |w|) via two select-max steps; then the loop counter test below.
L1752:
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   (abs)r45.0<1;1,0>:f  (abs)r47.0<1;1,0>:f {Compacted,F@3}
        sel (8|M0)    (ge)f0.0   acc1.0<1>:f   (abs)r48.0<1;1,0>:f  (abs)r49.0<1;1,0>:f {Compacted,F@2}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r6.7<0;1,0>:ud    0x7:uw             
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        sel (8|M0)    (ge)f0.0   r44.0<1>:f    r44.0<1;1,0>:f    acc0.0<1;1,0>:f 
// next iteration while i < 7
(~f1.1) goto (8|M0)                          L1864                  L1864                
L1832:
(W)     add (1|M0)               r6.7<1>:d     r6.7<0;1,0>:d     1:w              
(W)     jmpi                                 L1128                                
L1864:
        join (8|M0)                          L3664                                

// After the loop: scale = peak * (1/127) (r51); inverse = peak > 0 ? 127 * rcp(peak) : 0 (r52).
L1880:
        cmp (8|M0)    (gt)f1.1   null<1>:f     r44.0<1;1,0>:f    0.0:f               {A@1}
        mul (8|M0)               r51.0<1>:f    r44.0<1;1,0>:f    7.874016e-03:f              
(f1.1)  math.inv (8|M0)          r2.0<1>:f     r44.0<1;1,0>:f                   {$15}
(~f1.1) mov (8|M0)               r52.0<1>:f    0.0:f                              
(f1.1)  mul (8|M0)               r52.0<1>:f    r2.0<1;1,0>:f     127.0:f               {$15.dst}
// blocks == 0 (f1.0 from the first division guard): the remainder becomes -1 and the division below is skipped
(~f1.0) goto (8|M0)                          L2008                  L2008                
L1976:
        mov (8|M0)               r53.0<1>:d    -1:w                              
        goto (8|M0)                          L2008                  L2352                
L2008:
        join (8|M0)                          L2352                                

// block = unit % blocks, again by float reciprocal: r31 = unit / blocks, r53 = unit - r31 * blocks, corrected once if it came out >= blocks.
L2024:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r8.0<1>:f     r6.1<0;1,0>:ud                   {Compacted,A@1}
(W)     mov (1|M0)               r14.0<1>:f    0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r12.0<1>:f    r8.0<0;1,0>:f                    {@2,$0}
        mov (8|M0)               r11.0<1>:f    r41.0<1;1,0>:ud                  {Compacted}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     mad (1|M0)               r15.0<1>:f    r12.0<0;0>:f      r14.0<0;0>:f      r12.0<0>:f       {Compacted,F@2}
(W)     mov (1|M0)               r9.0<1>:ud    r8.0<0;1,0>:f                   
        mov (8|M0)               r17.0<1>:ud   r11.0<1;1,0>:f                   {F@2}
        mul (8|M0)               r16.0<1>:f    r11.0<1;1,0>:f    r15.0<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r10.0<1>:d    r6.1<0;1,0>:d     -r9.0<0;1,0>:d   {Compacted,I@2}
        add (8|M0)               r17.0<1>:d    r41.0<1;1,0>:d    -r17.0<1;1,0>:d  {Compacted,I@2}
        mov (8|M0)               r18.0<1>:ud   r16.0<1;1,0>:f                   {F@1}
(W)     mov (1|M0)               r20.0<1>:f    r10.0<0;1,0>:ud                  {Compacted,I@3}
        mov (8|M0)               r21.0<1>:f    r17.0<1;1,0>:ud                  {Compacted,I@2}
        mov (8|M0)               r26.0<1>:f    r18.0<1;1,0>:ud                  {Compacted,I@1}
        mad (8|M0)               acc0.0<1>:f   r11.0<1;0>:f      r26.0<1;0>:f      -r8.0<0>:f       {Compacted,F@1}
        mad (8|M0)               acc1.0<1>:f   r21.0<1;0>:f      r26.0<1;0>:f      -r20.0<0>:f      {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mul (8|M0)               r30.0<1>:f    r15.0<0;1,0>:f    acc0.0<1;1,0>:f 
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
        mov (8|M0)               r31.0<1>:ud   r30.0<1;1,0>:f                   {A@1}
        add (8|M0)               r31.0<1>:d    r31.0<1;1,0>:d    r18.0<1;1,0>:d   {Compacted,I@1}
(W)     mul (8|M0)               acc0.0<1>:d   r31.0<1;1,0>:d    r6.2<0;1,0>:uw   {Compacted,I@1}
        mach (8|M0)              r31.0<1>:d    r31.0<1;1,0>:d    r6.1<0;1,0>:d    {Compacted}
        add (8|M0)               r32.0<1>:d    r41.0<1;1,0>:d    -r31.0<1;1,0>:d  {Compacted,I@1}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r32.0<1;1,0>:ud   r6.1<0;1,0>:ud   {I@1}
(~f1.0) sel (8|M0)               r36.0<1>:d    r6.1<0;1,0>:d     0:w              
        add3 (8|M0)              r53.0<1>:d    r41.0<1;0>:d      -r31.0<1;0>:d     -r36.0<1>:d      {I@1}
// (end of the block index)
L2352:
        join (8|M0)                          L3664                                

// Scale store: words[block * m + token] = scale. r8 = block * m + token, address = words* + 4 * r8 (lo/hi in r15).
L2368:
(W)     mul (8|M0)               acc0.0<1>:d   r53.0<1;1,0>:d    r5.12<0;1,0>:uw  {Compacted,I@2}
        mach (8|M0)              r8.0<1>:d     r53.0<1;1,0>:d    r5.6<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               r42.1<1>:d    r5.2<0;1,0>:d                   
        add (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     r43.0<1;1,0>:d   {Compacted,I@2}
(W)     mov (1|M0)               r42.2<1>:d    r5.3<0;1,0>:d                   
        shl (8|M0)               r9.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@2}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    30:w              
        addc (8|M0)              r10.0<1>:ud   r9.0<1;1,0>:ud    r42.1<0;1,0>:ud  {AccWrEn,Compacted,I@2}
(W)     mov (1|M0)               r42.3<1>:d    255:w                              
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r57.0<1>:d    0:w                              
        add3 (8|M0)              r15.1<2>:ud   r14.0<1;0>:ud     r8.0<1;0>:ud      r42.2<0>:ud      {I@2}
        mov (8|M0)               r15.0<2>:d    r10.0<1;1,0>:d                  
// store the scale word (float bits) to words[block * m + token]
        send.ugm (8|M0)          null     r15     r51:1   0x0            0x04000584           {A@1,$1} // wr:2+1, rd:0; store.ugm.d32.a64

// Quantize loop: i = 0..7 again (counter r57), reloading the float4 (and folding SiLU the same way); f0.1 = padding row, which uses zeros.
L2544:
(~f0.1) goto (8|M0)                          L2624                  L2624                
L2560:
        mov (8|M0)               r54.0<1>:ud   0x0:ud                             
        mov (8|M0)               r55.0<1>:ud   0x0:ud                             
        mov (8|M0)               r58.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r59.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L2624                  L3136                
L2624:
        join (8|M0)                          L3136                                
// reload x[unit * 8 + i]
L2640:
        or (8|M0)                r2.0<1>:d     r46.0<1;1,0>:d    r57.0<0;1,0>:d   {Compacted}
        shl (8|M0)               r60.0<1>:d    r2.0<1;1,0>:d     4:w               {Compacted,I@1}
        shr (8|M0)               r61.0<1>:ud   r2.0<1;1,0>:ud    28:w              
        addc (8|M0)              r3.0<1>:ud    r60.0<1;1,0>:ud   r6.3<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r9.1<2>:ud    r8.0<1;0>:ud      r61.0<1;0>:ud     r6.4<0>:ud       {I@1}
        mov (8|M0)               r9.0<2>:d     r3.0<1;1,0>:d                   
        send.ugm (8|M0)          r11      r9      null:0  0x0            0x04403580           {A@1,$3} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r54.0<1>:f    r11.0<1;1,0>:f                   {Compacted,$3.dst}
        mov (8|M0)               r55.0<1>:f    r12.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r58.0<1>:f    r13.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r59.0<1>:f    r14.0<1;1,0>:f                   {Compacted}
// (SiLU fold skipped for padding rows and when flags bit 1 is clear)
(f0.0)  goto (8|M0)                          L3136                  L3136                
L2784:
        addc (8|M0)              r17.0<1>:ud   r60.0<1;1,0>:ud   r6.5<0;1,0>:ud   {AccWrEn,Compacted}
        mul (8|M0)               r2.0<1>:f     r54.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        mov (8|M0)               r20.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mul (8|M0)               r7.0<1>:f     r55.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        add3 (8|M0)              r21.1<2>:ud   r20.0<1;0>:ud     r61.0<1;0>:ud     r6.6<0>:ud       {I@1}
        mov (8|M0)               r21.0<2>:d    r17.0<1;1,0>:d                  
        mul (8|M0)               r9.0<1>:f     r58.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        send.ugm (8|M0)          r23      r21     null:0  0x0            0x04403580           {A@1,$4} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mul (8|M0)               r11.0<1>:f    r59.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        math.exp (8|M0)          r3.0<1>:f     r2.0<1;1,0>:f                    {@4,$5}
        math.exp (8|M0)          r8.0<1>:f     r7.0<1;1,0>:f                    {@3,$6}
        add (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,$5.dst}
        math.exp (8|M0)          r10.0<1>:f    r9.0<1;1,0>:f                    {@3,$7}
        add (8|M0)               r8.0<1>:f     r8.0<1;1,0>:f     1.0:f               {Compacted,$6.dst}
        math.exp (8|M0)          r12.0<1>:f    r11.0<1;1,0>:f                   {@3,$8}
        add (8|M0)               r10.0<1>:f    r10.0<1;1,0>:f    1.0:f               {Compacted,$7.dst}
        add (8|M0)               r12.0<1>:f    r12.0<1;1,0>:f    1.0:f               {Compacted,$8.dst}
        math.inv (8|M0)          r3.0<1>:f     r3.0<1;1,0>:f                    {@4,$9}
        math.inv (8|M0)          r8.0<1>:f     r8.0<1;1,0>:f                    {@3,$10}
        mul (8|M0)               acc0.0<1>:f   r54.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$9.dst}
        math.inv (8|M0)          r10.0<1>:f    r10.0<1;1,0>:f                   {@3,$11}
        mul (8|M0)               acc1.0<1>:f   r55.0<1;1,0>:f    r8.0<1;1,0>:f    {Compacted,$10.dst}
        math.inv (8|M0)          r12.0<1>:f    r12.0<1;1,0>:f                   {@3,$12}
        mul (8|M0)               acc2.0<1>:f   r58.0<1;1,0>:f    r10.0<1;1,0>:f   {Compacted,$11.dst}
        mul (8|M0)               acc3.0<1>:f   r59.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted,$12.dst}
        mul (8|M0)               r54.0<1>:f    acc0.0<1;1,0>:f   r23.0<1;1,0>:f   {Compacted,$4.dst}
        mul (8|M0)               r55.0<1>:f    acc1.0<1;1,0>:f   r24.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r58.0<1>:f    acc2.0<1;1,0>:f   r25.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r59.0<1>:f    acc3.0<1;1,0>:f   r26.0<1;1,0>:f   {Compacted}
// (end of the fold)
L3136:
        join (8|M0)                          L3664                                
// q = clamp(rnde(v * inverse), -127, 127): rnde rounds to nearest even, sel (ge) -127 and sel (lt) 127 clamp, mov to :d converts;
// shifts and masks move each int into its byte and two bfn instructions OR the four bytes into one word.
L3152:
        mul (8|M0)               acc0.0<1>:f   r55.0<1;1,0>:f    r52.0<1;1,0>:f   {Compacted,F@3}
        mul (8|M0)               acc1.0<1>:f   r58.0<1;1,0>:f    r52.0<1;1,0>:f   {Compacted,F@3}
        rnde (8|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f                 
        mul (8|M0)               acc2.0<1>:f   r54.0<1;1,0>:f    r52.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc3.0<1>:f   r59.0<1;1,0>:f    r52.0<1;1,0>:f   {Compacted,F@5}
        rnde (8|M0)              acc1.0<1>:f   acc1.0<1;1,0>:f                 
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   acc0.0<1;1,0>:f   -127.0:f              
        rnde (8|M0)              acc2.0<1>:f   acc2.0<1;1,0>:f                 
        rnde (8|M0)              acc3.0<1>:f   acc3.0<1;1,0>:f                 
        sel (8|M0)    (ge)f0.0   acc1.0<1>:f   acc1.0<1;1,0>:f   -127.0:f              
        sel (8|M0)    (lt)f0.0   r16.0<1>:f    acc0.0<1;1,0>:f   127.0:f               {$1.src}
        add3 (8|M0)              r33.0<1>:d    r42.0<0;0>:d      r46.0<1;0>:d      r57.0<0>:d      
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   acc2.0<1;1,0>:f   -127.0:f              
        sel (8|M0)    (ge)f0.0   acc2.0<1>:f   acc3.0<1;1,0>:f   -127.0:f              
        sel (8|M0)    (lt)f0.0   r18.0<1>:f    acc1.0<1;1,0>:f   127.0:f              
        mov (8|M0)               r24.0<1>:d    r16.0<1;1,0>:f                   {Compacted,F@4}
        shl (8|M0)               r34.0<1>:d    r33.0<1;1,0>:d    2:w               {Compacted,I@2}
        sel (8|M0)    (lt)f0.0   r14.0<1>:f    acc0.0<1;1,0>:f   127.0:f              
        sel (8|M0)    (lt)f0.0   r20.0<1>:f    acc2.0<1;1,0>:f   127.0:f              
        mov (8|M0)               r30.0<1>:d    r18.0<1;1,0>:f                   {Compacted,F@3}
        shl (8|M0)               r24.0<1>:d    r24.0<1;1,0>:d    8:w               {Compacted,I@3}
        addc (8|M0)              r35.0<1>:ud   r34.0<1;1,0>:ud   r42.1<0;1,0>:ud  {AccWrEn,Compacted,A@2}
        mov (8|M0)               r22.0<1>:d    r14.0<1;1,0>:f                   {Compacted}
        sync.nop                             null                             {Compacted,$2.src}
        mov (8|M0)               r32.0<1>:d    r20.0<1;1,0>:f                   {Compacted,F@1}
        shl (8|M0)               r30.0<1>:d    r30.0<1;1,0>:d    16:w               {Compacted,I@5}
        and (8|M0)               r24.0<1>:d    r24.0<1;1,0>:d    0xFF00:uw              {I@5}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r57.0<0;1,0>:ud   0x7:uw             
        shr (8|M0)               r33.0<1>:ud   r33.0<1;1,0>:ud   30:w              
        mov (8|M0)               r38.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        shl (8|M0)               r32.0<1>:d    r32.0<1;1,0>:d    24:w               {Compacted,I@6}
        and (8|M0)               r30.0<1>:d    r30.0<1;1,0>:d    16711680:d               {I@6}
        bfn.0xF8 (8|M0)          acc0.0<1>:ud  r22.0<1;0>:ud     r42.3<0;0>:ud     r24.0<1>:ud      {I@6} // s0&s1|s2
        add3 (8|M0)              r39.1<2>:ud   r38.0<1;0>:ud     r33.0<1;0>:ud     r42.2<0>:ud      {I@4}
        bfn.0xFE (8|M0)          r32.0<1>:ud   acc0.0<1;0>:ud    r30.0<1;0>:ud     r32.0<1>:ud      {I@3} // s0|s1|s2
        mov (8|M0)               r39.0<2>:d    r35.0<1;1,0>:d                  
// store words[m * blocks + unit * 8 + i] (the packed word)
        send.ugm (8|M0)          null     r39     r32:1   0x0            0x04000584           {A@1,$2} // wr:2+1, rd:0; store.ugm.d32.a64
// next iteration while i < 7
(~f1.1) goto (8|M0)                          L3664                  L3664                
L3640:
(W)     add (1|M0)               r57.0<1>:d    r57.0<0;1,0>:d    1:w               {Compacted}
(W)     jmpi                                 L2544                                
L3664:
        join (8|M0)                          L3680                                
// Exit: lanes rejoin and the thread ends.
L3680:
(W)     mov (8|M0)               r127.0<1>:f   r37.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
// Trailer after the thread ends: compiler marker words and illegal-instruction padding.
L3704:
(W)     mov (16|M0)              null<1>:ud    0x45D6EEDE:ud                             
(W)     mov (16|M0)              null<1>:ud    0xC4084845:ud                             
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
