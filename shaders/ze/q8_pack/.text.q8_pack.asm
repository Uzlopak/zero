// q8_pack: int8 activation pack (port of shaders/qwen35_q8_pack.comp; source shaders/ze/q8_pack.cl). Native SIMD8, stateful addressing (a0.0 {ExBSO} sends).
// One work-item packs one 32-float block of one token; consecutive work-items are consecutive tokens of one block (unit = block * m + token), so the scale
// stores words[block * m + token] and the tiled word stores are contiguous across lanes. It finds the block scale (max |x| / 127 with the Vulkan rounding),
// stores it as float bits, and stores the quantized bytes as eight dwords. All 32 inputs (after SiLU * up with flags bit 1) stay in registers r33.. for the
// peak pass and the quantization pass. Rows past step.tokens are zeros. Words: linear m*blocks + (token*blocks + block)*8 + i; with flags bit 4 tiled:
// m*blocks + ((token/8*blocks + block)*8 + i)*8 + token%8, the layout q8_xmx loads with one 32-byte read per lane. exp2 and reciprocal run on the math unit.
// Tokens: {$n} send scoreboard waits, {I@n}/{F@n}/{A@n} distance to the producing instruction.
// 
// Register map: r1..r6 thread header and arguments (r5.6 m, r5.7 k, r6.0 flags, a0.0 loaded from r6.1 x, r6.2 up, r6.3 words, r6.4 step surface states)
// r25 blocks = k / 32 (r25.1: live tokens min(m, step[1]))   r26 unit   r27 m * blocks   r28 block   r29 token   r30 token * blocks + block   r31 source = r30 * 8
// r33.. the eight float4 of the block (four registers each, reused by the compiler)   r79 peak   r80 scale   r81 inverse (127 / peak)   r127 end-of-thread payload.
// 
// Prologue (compiler boilerplate): read the per-thread header and the cross-thread arguments with block reads.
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
(W)     mov (8|M0)               r23.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$2.dst}
// blocks = k / 32 (r25); unit = global id (r26); leave when unit >= m * blocks (r27).
(W)     shr (1|M0)               r25.0<1>:ud   r5.7<0;1,0>:ud    5:w               {A@1}
(W)     mul (1|M0)               acc0.0<1>:d   r4.3<0;1,0>:d     r23.2<0;1,0>:uw  {I@3}
(W)     mach (1|M0)              r2.0<1>:d     r4.3<0;1,0>:d     r23.1<0;1,0>:d   {$0.dst}
(W)     mul (1|M0)               acc0.0<1>:d   r5.6<0;1,0>:d     r25.0<0;1,0>:uw  {Compacted,I@3}
        add3 (8|M0)              r26.0<1>:d    r2.0<0;0>:d       r1.0<1;0>:uw      r4.0<0>:d        {I@2}
(W)     mach (1|M0)              r27.0<1>:d    r5.6<0;1,0>:d     r25.0<0;1,0>:d   {Compacted}
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r26.0<1;1,0>:ud   r27.0<0;1,0>:ud  {I@1}
(~f0.1) goto (8|M0)                          L9368                  L9368                
L416:
// Runtime integer division unit / m (block, r28) and unit % m (token, r29): float reciprocal of m with a correction step; m = 0 yields -1.
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r5.6<0;1,0>:d     0:w              
(f0.0)  goto (8|M0)                          L800                  L800                
L448:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r4.0<1>:f     r5.6<0;1,0>:ud                   {Compacted,A@1}
(W)     mov (1|M0)               r3.1<1>:f     0xB4C00000:f                               {Compacted,$1.dst}
(W)     math.inv (1|M0)          r4.1<1>:f     r4.0<0;1,0>:f                    {@2,$3}
        mov (8|M0)               r7.0<1>:f     r26.0<1;1,0>:ud                  {Compacted}
        sync.nop                             null                             {Compacted,$3.dst}
(W)     mad (1|M0)               r5.0<1>:f     r4.1<0;0>:f       r3.1<0;0>:f       r4.1<0>:f        {F@2}
(W)     mov (1|M0)               r2.0<1>:ud    r4.0<0;1,0>:f                   
        mov (8|M0)               r9.0<1>:ud    r7.0<1;1,0>:f                    {F@2}
        mul (8|M0)               r8.0<1>:f     r7.0<1;1,0>:f     r5.0<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r3.0<1>:d     r5.6<0;1,0>:d     -r2.0<0;1,0>:d   {Compacted,I@2}
        add (8|M0)               r9.0<1>:d     r26.0<1;1,0>:d    -r9.0<1;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r10.0<1>:ud   r8.0<1;1,0>:f                    {F@1}
(W)     mov (1|M0)               r5.1<1>:f     r3.0<0;1,0>:ud                   {Compacted,I@3}
        mov (8|M0)               r11.0<1>:f    r9.0<1;1,0>:ud                   {Compacted,I@2}
        mov (8|M0)               r18.0<1>:f    r10.0<1;1,0>:ud                  {Compacted,I@1}
        mad (8|M0)               acc0.0<1>:f   r7.0<1;0>:f       r18.0<1;0>:f      -r4.0<0>:f       {Compacted,F@1}
        mad (8|M0)               acc1.0<1>:f   r11.0<1;0>:f      r18.0<1;0>:f      -r5.1<0>:f       {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mul (8|M0)               r14.0<1>:f    r5.0<0;1,0>:f     acc0.0<1;1,0>:f 
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
        mov (8|M0)               r15.0<1>:ud   r14.0<1;1,0>:f                   {A@1}
        add (8|M0)               r19.0<1>:d    r15.0<1;1,0>:d    r10.0<1;1,0>:d   {Compacted,I@1}
(W)     mul (8|M0)               acc0.0<1>:d   r19.0<1;1,0>:d    r5.12<0;1,0>:uw  {Compacted,I@1}
        mach (8|M0)              r19.0<1>:d    r19.0<1;1,0>:d    r5.6<0;1,0>:d    {Compacted}
        add (8|M0)               r3.0<1>:d     r26.0<1;1,0>:d    -r19.0<1;1,0>:d  {Compacted,I@1}
        cmp (8|M0)    (ge)f0.0   r24.0<1>:ud   r3.0<1;1,0>:ud    r5.6<0;1,0>:ud   {Compacted,I@1}
        add3 (8|M0)              r28.0<1>:d    r15.0<1;0>:d      r10.0<1;0>:d      -r24.0<1>:d      {I@1}
        and (8|M0)               r24.0<1>:d    r5.6<0;1,0>:d     r24.0<1;1,0>:d   {Compacted}
        add3 (8|M0)              r29.0<1>:d    r26.0<1;0>:d      -r19.0<1;0>:d     -r24.0<1>:d      {I@1}
        goto (8|M0)                          L800                  L848                
L800:
        join (8|M0)                          L848                                
L816:
        mov (8|M0)               r29.0<1>:d    -1:w                              
        mov (8|M0)               r28.0<1>:d    -1:w                              
L848:
        join (8|M0)                          L9368                                
L864:
// Live limit min(m, step[1]) (r25.1, from the step surface) and the SiLU flag (flags & 2); source = (token * blocks + block) * 8 (r31).
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r2.0<1>:ud    4:w                              
(W)     and (1|M0)               r5.0<1>:d     r6.0<0;1,0>:d     2:w               {Compacted}
(W)     mov (1|M0)               r7.0<1>:hf    0x1:hf                             
(W)     send.ugm (1|M0)          r3       r2      null:0  a0.0        0x22108500           {ExBSO,A@2,$1} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r5.0<0;1,0>:d     0:w               {I@1}
(W)     mul (8|M0)               acc0.0<1>:d   r29.0<1;1,0>:d    r25.0<0;1,0>:uw  {Compacted}
        mach (8|M0)              r4.0<1>:d     r29.0<1;1,0>:d    r25.0<0;1,0>:d   {Compacted}
(f1.1)  sel (8|M0)               r9.0<1>:uw    r7.0<0;1,0>:uw    0x0:uw              {F@1}
        add (8|M0)               r30.0<1>:d    r4.0<1;1,0>:d     r28.0<1;1,0>:d   {Compacted,I@2}
        shl (8|M0)               r31.0<1>:d    r30.0<1;1,0>:d    3:w               {Compacted,I@1}
(W)     mov (1|M0)               r25.1<1>:d    r3.0<0;1,0>:d                    {$1.dst}
        cmp (8|M0)    (le)f0.0   null<1>:ud    r25.1<0;1,0>:ud   r29.0<1;1,0>:ud  {I@1}
        cmp (8|M0)    (le)f1.1   null<1>:ud    r25.1<0;1,0>:ud   r29.0<1;1,0>:ud 
(f0.0)  sel (8|M0)               r8.0<1>:uw    r7.0<0;1,0>:uw    0x0:uw             
        or (8|M0)     (ne)f0.0   null<1>:uw    r8.0<1;1,0>:uw    r9.0<1;1,0>:uw   {I@1}
(f1.1)  goto (8|M0)                          L1520                  L1520                
L1096:
(W)     mov (1|M0)               a0.0<1>:ud    r6.1<0;1,0>:d                    {A@1}
        shl (8|M0)               r32.0<1>:d    r30.0<1;1,0>:d    7:w               {Compacted}
// x[source + 0]: 16 bytes per lane (one float4 of the block), zero if the token is not live; then peak = max(peak, |v|).
        send.ugm (8|M0)          r7       r32     null:0  a0.0        0x22403500           {ExBSO,A@1,$4} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        mov (8|M0)               r33.0<1>:f    r7.0<1;1,0>:f                    {Compacted,$4.dst}
        mov (8|M0)               r34.0<1>:f    r8.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r35.0<1>:f    r9.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r36.0<1>:f    r10.0<1;1,0>:f                   {Compacted}
(f0.0)  goto (8|M0)                          L1520                  L1584                
L1184:
(W)     mov (1|M0)               a0.0<1>:ud    r6.2<0;1,0>:d                    {A@1}
        mul (8|M0)               r2.0<1>:f     r33.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        mul (8|M0)               r4.0<1>:f     r34.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        mul (8|M0)               r8.0<1>:f     r35.0<1;1,0>:f    -1.442695e+00:f               {F@4}
// up[source + 0]: the SwiGLU multiplier (flags bit 1 only).
        send.ugm (8|M0)          r12      r32     null:0  a0.0        0x22403500           {ExBSO,$5} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        mul (8|M0)               r10.0<1>:f    r36.0<1;1,0>:f    -1.442695e+00:f               {F@4}
// SiLU: e = exp2(v * -log2 e); v = v * rcp(1 + e) * up (native exp and inv on the math unit, as Vulkan lowers them).
        math.exp (8|M0)          r3.0<1>:f     r2.0<1;1,0>:f                    {@4,$6}
        math.exp (8|M0)          r7.0<1>:f     r4.0<1;1,0>:f                    {@3,$7}
        add (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,$6.dst}
        math.exp (8|M0)          r9.0<1>:f     r8.0<1;1,0>:f                    {@3,$8}
        add (8|M0)               r7.0<1>:f     r7.0<1;1,0>:f     1.0:f               {Compacted,$7.dst}
        math.exp (8|M0)          r11.0<1>:f    r10.0<1;1,0>:f                   {@3,$9}
        add (8|M0)               r9.0<1>:f     r9.0<1;1,0>:f     1.0:f               {Compacted,$8.dst}
        add (8|M0)               r11.0<1>:f    r11.0<1;1,0>:f    1.0:f               {Compacted,$9.dst}
        math.inv (8|M0)          r3.0<1>:f     r3.0<1;1,0>:f                    {@4,$10}
        math.inv (8|M0)          r7.0<1>:f     r7.0<1;1,0>:f                    {@3,$11}
        mul (8|M0)               acc0.0<1>:f   r33.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$10.dst}
        math.inv (8|M0)          r9.0<1>:f     r9.0<1;1,0>:f                    {@3,$12}
        mul (8|M0)               acc1.0<1>:f   r34.0<1;1,0>:f    r7.0<1;1,0>:f    {Compacted,$11.dst}
        math.inv (8|M0)          r11.0<1>:f    r11.0<1;1,0>:f                   {@3,$13}
        mul (8|M0)               acc2.0<1>:f   r35.0<1;1,0>:f    r9.0<1;1,0>:f    {Compacted,$12.dst}
        mul (8|M0)               acc3.0<1>:f   r36.0<1;1,0>:f    r11.0<1;1,0>:f   {Compacted,$13.dst}
        mul (8|M0)               r33.0<1>:f    acc0.0<1;1,0>:f   r12.0<1;1,0>:f   {Compacted,$5.dst}
        mul (8|M0)               r34.0<1>:f    acc1.0<1;1,0>:f   r13.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r35.0<1>:f    acc2.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r36.0<1>:f    acc3.0<1;1,0>:f   r15.0<1;1,0>:f   {Compacted}
        goto (8|M0)                          L1520                  L1584                
L1520:
        join (8|M0)                          L1584                                
L1536:
        mov (8|M0)               r33.0<1>:ud   0x0:ud                              {F@4}
        mov (8|M0)               r34.0<1>:ud   0x0:ud                              {F@3}
        mov (8|M0)               r35.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r36.0<1>:f    0.0:f                               {Compacted}
L1584:
        join (8|M0)                          L9368                                
L1600:
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   (abs)r33.0<1;1,0>:f  (abs)r34.0<1;1,0>:f {Compacted,A@2}
        sel (8|M0)    (ge)f0.0   acc1.0<1>:f   (abs)r35.0<1;1,0>:f  (abs)r36.0<1;1,0>:f {Compacted,F@2}
        cmp (8|M0)    (le)f1.0   null<1>:ud    r25.1<0;1,0>:ud   r29.0<1;1,0>:ud 
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        sel (8|M0)    (ge)f0.0   r37.0<1>:f    acc0.0<1;1,0>:f   0.0:f               {Compacted}
(f1.0)  goto (8|M0)                          L2112                  L2112                
L1672:
        add (8|M0)               acc0.0<1>:d   r31.0<1;1,0>:d    1:w               {Compacted,A@1}
(W)     mov (1|M0)               a0.0<1>:ud    r6.1<0;1,0>:d                    {A@1}
        shl (8|M0)               r38.0<1>:d    acc0.0<1;1,0>:d   4:w              
// x[source + 1]: 16 bytes per lane (one float4 of the block), zero if the token is not live; then peak = max(peak, |v|).
        send.ugm (8|M0)          r7       r38     null:0  a0.0        0x22403500           {ExBSO,A@1,$14} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        mov (8|M0)               r39.0<1>:f    r7.0<1;1,0>:f                    {Compacted,$14.dst}
        mov (8|M0)               r40.0<1>:f    r8.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r41.0<1>:f    r9.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r42.0<1>:f    r10.0<1;1,0>:f                   {Compacted}
(f0.0)  goto (8|M0)                          L2112                  L2176                
L1776:
(W)     mov (1|M0)               a0.0<1>:ud    r6.2<0;1,0>:d                    {A@1}
        mul (8|M0)               r2.0<1>:f     r39.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        mul (8|M0)               r4.0<1>:f     r40.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        mul (8|M0)               r8.0<1>:f     r41.0<1;1,0>:f    -1.442695e+00:f               {F@4}
// up[source + 1]: the SwiGLU multiplier (flags bit 1 only).
        send.ugm (8|M0)          r12      r38     null:0  a0.0        0x22403500           {ExBSO,$15} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        mul (8|M0)               r10.0<1>:f    r42.0<1;1,0>:f    -1.442695e+00:f               {F@4}
// SiLU: e = exp2(v * -log2 e); v = v * rcp(1 + e) * up (native exp and inv on the math unit, as Vulkan lowers them).
        math.exp (8|M0)          r3.0<1>:f     r2.0<1;1,0>:f                    {@4,$0}
        math.exp (8|M0)          r7.0<1>:f     r4.0<1;1,0>:f                    {@3,$1}
        add (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,$0.dst}
        math.exp (8|M0)          r9.0<1>:f     r8.0<1;1,0>:f                    {@3,$2}
        add (8|M0)               r7.0<1>:f     r7.0<1;1,0>:f     1.0:f               {Compacted,$1.dst}
        math.exp (8|M0)          r11.0<1>:f    r10.0<1;1,0>:f                   {@3,$3}
        add (8|M0)               r9.0<1>:f     r9.0<1;1,0>:f     1.0:f               {Compacted,$2.dst}
        add (8|M0)               r11.0<1>:f    r11.0<1;1,0>:f    1.0:f               {Compacted,$3.dst}
        math.inv (8|M0)          r3.0<1>:f     r3.0<1;1,0>:f                    {@4,$4}
        math.inv (8|M0)          r7.0<1>:f     r7.0<1;1,0>:f                    {@3,$5}
        mul (8|M0)               acc0.0<1>:f   r39.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$4.dst}
        math.inv (8|M0)          r9.0<1>:f     r9.0<1;1,0>:f                    {@3,$6}
        mul (8|M0)               acc1.0<1>:f   r40.0<1;1,0>:f    r7.0<1;1,0>:f    {Compacted,$5.dst}
        math.inv (8|M0)          r11.0<1>:f    r11.0<1;1,0>:f                   {@3,$7}
        mul (8|M0)               acc2.0<1>:f   r41.0<1;1,0>:f    r9.0<1;1,0>:f    {Compacted,$6.dst}
        mul (8|M0)               acc3.0<1>:f   r42.0<1;1,0>:f    r11.0<1;1,0>:f   {Compacted,$7.dst}
        mul (8|M0)               r39.0<1>:f    acc0.0<1;1,0>:f   r12.0<1;1,0>:f   {Compacted,$15.dst}
        mul (8|M0)               r40.0<1>:f    acc1.0<1;1,0>:f   r13.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r41.0<1>:f    acc2.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r42.0<1>:f    acc3.0<1;1,0>:f   r15.0<1;1,0>:f   {Compacted}
        goto (8|M0)                          L2112                  L2176                
L2112:
        join (8|M0)                          L2176                                
L2128:
        mov (8|M0)               r39.0<1>:ud   0x0:ud                              {F@4}
        mov (8|M0)               r40.0<1>:ud   0x0:ud                              {F@3}
        mov (8|M0)               r41.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r42.0<1>:f    0.0:f                               {Compacted}
L2176:
        join (8|M0)                          L9368                                
L2192:
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   (abs)r39.0<1;1,0>:f  (abs)r40.0<1;1,0>:f {Compacted,A@2}
        sel (8|M0)    (ge)f0.0   acc1.0<1>:f   (abs)r41.0<1;1,0>:f  (abs)r42.0<1;1,0>:f {Compacted,F@2}
        cmp (8|M0)    (le)f0.1   null<1>:ud    r25.1<0;1,0>:ud   r29.0<1;1,0>:ud 
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        sel (8|M0)    (ge)f0.0   r43.0<1>:f    r37.0<1;1,0>:f    acc0.0<1;1,0>:f 
(f0.1)  goto (8|M0)                          L2712                  L2712                
L2272:
        add (8|M0)               acc0.0<1>:d   r31.0<1;1,0>:d    2:w               {Compacted,A@1}
(W)     mov (1|M0)               a0.0<1>:ud    r6.1<0;1,0>:d                    {A@1}
        shl (8|M0)               r44.0<1>:d    acc0.0<1;1,0>:d   4:w              
// x[source + 2]: 16 bytes per lane (one float4 of the block), zero if the token is not live; then peak = max(peak, |v|).
        send.ugm (8|M0)          r7       r44     null:0  a0.0        0x22403500           {ExBSO,A@1,$8} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        mov (8|M0)               r45.0<1>:f    r7.0<1;1,0>:f                    {Compacted,$8.dst}
        mov (8|M0)               r46.0<1>:f    r8.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r47.0<1>:f    r9.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r48.0<1>:f    r10.0<1;1,0>:f                   {Compacted}
(f0.0)  goto (8|M0)                          L2712                  L2776                
L2376:
(W)     mov (1|M0)               a0.0<1>:ud    r6.2<0;1,0>:d                    {A@1}
        mul (8|M0)               r2.0<1>:f     r45.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        mul (8|M0)               r4.0<1>:f     r46.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        mul (8|M0)               r8.0<1>:f     r47.0<1;1,0>:f    -1.442695e+00:f               {F@4}
// up[source + 2]: the SwiGLU multiplier (flags bit 1 only).
        send.ugm (8|M0)          r12      r44     null:0  a0.0        0x22403500           {ExBSO,$9} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        mul (8|M0)               r10.0<1>:f    r48.0<1;1,0>:f    -1.442695e+00:f               {F@4}
// SiLU: e = exp2(v * -log2 e); v = v * rcp(1 + e) * up (native exp and inv on the math unit, as Vulkan lowers them).
        math.exp (8|M0)          r3.0<1>:f     r2.0<1;1,0>:f                    {@4,$10}
        math.exp (8|M0)          r7.0<1>:f     r4.0<1;1,0>:f                    {@3,$11}
        add (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,$10.dst}
        math.exp (8|M0)          r9.0<1>:f     r8.0<1;1,0>:f                    {@3,$12}
        add (8|M0)               r7.0<1>:f     r7.0<1;1,0>:f     1.0:f               {Compacted,$11.dst}
        math.exp (8|M0)          r11.0<1>:f    r10.0<1;1,0>:f                   {@3,$13}
        add (8|M0)               r9.0<1>:f     r9.0<1;1,0>:f     1.0:f               {Compacted,$12.dst}
        add (8|M0)               r11.0<1>:f    r11.0<1;1,0>:f    1.0:f               {Compacted,$13.dst}
        math.inv (8|M0)          r3.0<1>:f     r3.0<1;1,0>:f                    {@4,$14}
        math.inv (8|M0)          r7.0<1>:f     r7.0<1;1,0>:f                    {@3,$15}
        mul (8|M0)               acc0.0<1>:f   r45.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$14.dst}
        math.inv (8|M0)          r9.0<1>:f     r9.0<1;1,0>:f                    {@3,$0}
        mul (8|M0)               acc1.0<1>:f   r46.0<1;1,0>:f    r7.0<1;1,0>:f    {Compacted,$15.dst}
        math.inv (8|M0)          r11.0<1>:f    r11.0<1;1,0>:f                   {@3,$1}
        mul (8|M0)               acc2.0<1>:f   r47.0<1;1,0>:f    r9.0<1;1,0>:f    {Compacted,$0.dst}
        mul (8|M0)               acc3.0<1>:f   r48.0<1;1,0>:f    r11.0<1;1,0>:f   {Compacted,$1.dst}
        mul (8|M0)               r45.0<1>:f    acc0.0<1;1,0>:f   r12.0<1;1,0>:f   {Compacted,$9.dst}
        mul (8|M0)               r46.0<1>:f    acc1.0<1;1,0>:f   r13.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r47.0<1>:f    acc2.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r48.0<1>:f    acc3.0<1;1,0>:f   r15.0<1;1,0>:f   {Compacted}
        goto (8|M0)                          L2712                  L2776                
L2712:
        join (8|M0)                          L2776                                
L2728:
        mov (8|M0)               r45.0<1>:ud   0x0:ud                              {F@4}
        mov (8|M0)               r46.0<1>:ud   0x0:ud                              {F@3}
        mov (8|M0)               r47.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r48.0<1>:f    0.0:f                               {Compacted}
L2776:
        join (8|M0)                          L9368                                
L2792:
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   (abs)r45.0<1;1,0>:f  (abs)r46.0<1;1,0>:f {Compacted,A@2}
        sel (8|M0)    (ge)f0.0   acc1.0<1>:f   (abs)r47.0<1;1,0>:f  (abs)r48.0<1;1,0>:f {Compacted,F@2}
        cmp (8|M0)    (le)f1.1   null<1>:ud    r25.1<0;1,0>:ud   r29.0<1;1,0>:ud 
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        sel (8|M0)    (ge)f0.0   r49.0<1>:f    r43.0<1;1,0>:f    acc0.0<1;1,0>:f 
(f1.1)  goto (8|M0)                          L3312                  L3312                
L2872:
        add (8|M0)               acc0.0<1>:d   r31.0<1;1,0>:d    3:w               {Compacted,A@1}
(W)     mov (1|M0)               a0.0<1>:ud    r6.1<0;1,0>:d                    {A@1}
        shl (8|M0)               r50.0<1>:d    acc0.0<1;1,0>:d   4:w              
// x[source + 3]: 16 bytes per lane (one float4 of the block), zero if the token is not live; then peak = max(peak, |v|).
        send.ugm (8|M0)          r7       r50     null:0  a0.0        0x22403500           {ExBSO,A@1,$2} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        mov (8|M0)               r51.0<1>:f    r7.0<1;1,0>:f                    {Compacted,$2.dst}
        mov (8|M0)               r52.0<1>:f    r8.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r53.0<1>:f    r9.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r54.0<1>:f    r10.0<1;1,0>:f                   {Compacted}
(f0.0)  goto (8|M0)                          L3312                  L3376                
L2976:
(W)     mov (1|M0)               a0.0<1>:ud    r6.2<0;1,0>:d                    {A@1}
        mul (8|M0)               r2.0<1>:f     r51.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        mul (8|M0)               r4.0<1>:f     r52.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        mul (8|M0)               r8.0<1>:f     r53.0<1;1,0>:f    -1.442695e+00:f               {F@4}
// up[source + 3]: the SwiGLU multiplier (flags bit 1 only).
        send.ugm (8|M0)          r12      r50     null:0  a0.0        0x22403500           {ExBSO,$3} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        mul (8|M0)               r10.0<1>:f    r54.0<1;1,0>:f    -1.442695e+00:f               {F@4}
// SiLU: e = exp2(v * -log2 e); v = v * rcp(1 + e) * up (native exp and inv on the math unit, as Vulkan lowers them).
        math.exp (8|M0)          r3.0<1>:f     r2.0<1;1,0>:f                    {@4,$4}
        math.exp (8|M0)          r7.0<1>:f     r4.0<1;1,0>:f                    {@3,$5}
        add (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,$4.dst}
        math.exp (8|M0)          r9.0<1>:f     r8.0<1;1,0>:f                    {@3,$6}
        add (8|M0)               r7.0<1>:f     r7.0<1;1,0>:f     1.0:f               {Compacted,$5.dst}
        math.exp (8|M0)          r11.0<1>:f    r10.0<1;1,0>:f                   {@3,$7}
        add (8|M0)               r9.0<1>:f     r9.0<1;1,0>:f     1.0:f               {Compacted,$6.dst}
        add (8|M0)               r11.0<1>:f    r11.0<1;1,0>:f    1.0:f               {Compacted,$7.dst}
        math.inv (8|M0)          r3.0<1>:f     r3.0<1;1,0>:f                    {@4,$8}
        math.inv (8|M0)          r7.0<1>:f     r7.0<1;1,0>:f                    {@3,$9}
        mul (8|M0)               acc0.0<1>:f   r51.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$8.dst}
        math.inv (8|M0)          r9.0<1>:f     r9.0<1;1,0>:f                    {@3,$10}
        mul (8|M0)               acc1.0<1>:f   r52.0<1;1,0>:f    r7.0<1;1,0>:f    {Compacted,$9.dst}
        math.inv (8|M0)          r11.0<1>:f    r11.0<1;1,0>:f                   {@3,$11}
        mul (8|M0)               acc2.0<1>:f   r53.0<1;1,0>:f    r9.0<1;1,0>:f    {Compacted,$10.dst}
        mul (8|M0)               acc3.0<1>:f   r54.0<1;1,0>:f    r11.0<1;1,0>:f   {Compacted,$11.dst}
        mul (8|M0)               r51.0<1>:f    acc0.0<1;1,0>:f   r12.0<1;1,0>:f   {Compacted,$3.dst}
        mul (8|M0)               r52.0<1>:f    acc1.0<1;1,0>:f   r13.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r53.0<1>:f    acc2.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r54.0<1>:f    acc3.0<1;1,0>:f   r15.0<1;1,0>:f   {Compacted}
        goto (8|M0)                          L3312                  L3376                
L3312:
        join (8|M0)                          L3376                                
L3328:
        mov (8|M0)               r51.0<1>:ud   0x0:ud                              {F@4}
        mov (8|M0)               r52.0<1>:ud   0x0:ud                              {F@3}
        mov (8|M0)               r53.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r54.0<1>:f    0.0:f                               {Compacted}
L3376:
        join (8|M0)                          L9368                                
L3392:
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   (abs)r51.0<1;1,0>:f  (abs)r52.0<1;1,0>:f {Compacted,A@2}
        sel (8|M0)    (ge)f0.0   acc1.0<1>:f   (abs)r53.0<1;1,0>:f  (abs)r54.0<1;1,0>:f {Compacted,F@2}
        cmp (8|M0)    (le)f1.0   null<1>:ud    r25.1<0;1,0>:ud   r29.0<1;1,0>:ud 
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        sel (8|M0)    (ge)f0.0   r55.0<1>:f    r49.0<1;1,0>:f    acc0.0<1;1,0>:f 
(f1.0)  goto (8|M0)                          L3912                  L3912                
L3472:
        add (8|M0)               acc0.0<1>:d   r31.0<1;1,0>:d    4:w               {Compacted,A@1}
(W)     mov (1|M0)               a0.0<1>:ud    r6.1<0;1,0>:d                    {A@1}
        shl (8|M0)               r56.0<1>:d    acc0.0<1;1,0>:d   4:w              
// x[source + 4]: 16 bytes per lane (one float4 of the block), zero if the token is not live; then peak = max(peak, |v|).
        send.ugm (8|M0)          r7       r56     null:0  a0.0        0x22403500           {ExBSO,A@1,$12} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        mov (8|M0)               r57.0<1>:f    r7.0<1;1,0>:f                    {Compacted,$12.dst}
        mov (8|M0)               r58.0<1>:f    r8.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r59.0<1>:f    r9.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r60.0<1>:f    r10.0<1;1,0>:f                   {Compacted}
(f0.0)  goto (8|M0)                          L3912                  L3976                
L3576:
(W)     mov (1|M0)               a0.0<1>:ud    r6.2<0;1,0>:d                    {A@1}
        mul (8|M0)               r2.0<1>:f     r57.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        mul (8|M0)               r4.0<1>:f     r58.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        mul (8|M0)               r8.0<1>:f     r59.0<1;1,0>:f    -1.442695e+00:f               {F@4}
// up[source + 4]: the SwiGLU multiplier (flags bit 1 only).
        send.ugm (8|M0)          r12      r56     null:0  a0.0        0x22403500           {ExBSO,$13} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        mul (8|M0)               r10.0<1>:f    r60.0<1;1,0>:f    -1.442695e+00:f               {F@4}
// SiLU: e = exp2(v * -log2 e); v = v * rcp(1 + e) * up (native exp and inv on the math unit, as Vulkan lowers them).
        math.exp (8|M0)          r3.0<1>:f     r2.0<1;1,0>:f                    {@4,$14}
        math.exp (8|M0)          r7.0<1>:f     r4.0<1;1,0>:f                    {@3,$15}
        add (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,$14.dst}
        math.exp (8|M0)          r9.0<1>:f     r8.0<1;1,0>:f                    {@3,$0}
        add (8|M0)               r7.0<1>:f     r7.0<1;1,0>:f     1.0:f               {Compacted,$15.dst}
        math.exp (8|M0)          r11.0<1>:f    r10.0<1;1,0>:f                   {@3,$1}
        add (8|M0)               r9.0<1>:f     r9.0<1;1,0>:f     1.0:f               {Compacted,$0.dst}
        add (8|M0)               r11.0<1>:f    r11.0<1;1,0>:f    1.0:f               {Compacted,$1.dst}
        math.inv (8|M0)          r3.0<1>:f     r3.0<1;1,0>:f                    {@4,$2}
        math.inv (8|M0)          r7.0<1>:f     r7.0<1;1,0>:f                    {@3,$3}
        mul (8|M0)               acc0.0<1>:f   r57.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$2.dst}
        math.inv (8|M0)          r9.0<1>:f     r9.0<1;1,0>:f                    {@3,$4}
        mul (8|M0)               acc1.0<1>:f   r58.0<1;1,0>:f    r7.0<1;1,0>:f    {Compacted,$3.dst}
        math.inv (8|M0)          r11.0<1>:f    r11.0<1;1,0>:f                   {@3,$5}
        mul (8|M0)               acc2.0<1>:f   r59.0<1;1,0>:f    r9.0<1;1,0>:f    {Compacted,$4.dst}
        mul (8|M0)               acc3.0<1>:f   r60.0<1;1,0>:f    r11.0<1;1,0>:f   {Compacted,$5.dst}
        mul (8|M0)               r57.0<1>:f    acc0.0<1;1,0>:f   r12.0<1;1,0>:f   {Compacted,$13.dst}
        mul (8|M0)               r58.0<1>:f    acc1.0<1;1,0>:f   r13.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r59.0<1>:f    acc2.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r60.0<1>:f    acc3.0<1;1,0>:f   r15.0<1;1,0>:f   {Compacted}
        goto (8|M0)                          L3912                  L3976                
L3912:
        join (8|M0)                          L3976                                
L3928:
        mov (8|M0)               r57.0<1>:ud   0x0:ud                              {F@4}
        mov (8|M0)               r58.0<1>:ud   0x0:ud                              {F@3}
        mov (8|M0)               r59.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r60.0<1>:f    0.0:f                               {Compacted}
L3976:
        join (8|M0)                          L9368                                
L3992:
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   (abs)r57.0<1;1,0>:f  (abs)r58.0<1;1,0>:f {Compacted,A@2}
        sel (8|M0)    (ge)f0.0   acc1.0<1>:f   (abs)r59.0<1;1,0>:f  (abs)r60.0<1;1,0>:f {Compacted,F@2}
        cmp (8|M0)    (le)f0.1   null<1>:ud    r25.1<0;1,0>:ud   r29.0<1;1,0>:ud 
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        sel (8|M0)    (ge)f0.0   r61.0<1>:f    r55.0<1;1,0>:f    acc0.0<1;1,0>:f 
(f0.1)  goto (8|M0)                          L4512                  L4512                
L4072:
        add (8|M0)               acc0.0<1>:d   r31.0<1;1,0>:d    5:w               {Compacted,A@1}
(W)     mov (1|M0)               a0.0<1>:ud    r6.1<0;1,0>:d                    {A@1}
        shl (8|M0)               r62.0<1>:d    acc0.0<1;1,0>:d   4:w              
// x[source + 5]: 16 bytes per lane (one float4 of the block), zero if the token is not live; then peak = max(peak, |v|).
        send.ugm (8|M0)          r7       r62     null:0  a0.0        0x22403500           {ExBSO,A@1,$6} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        mov (8|M0)               r63.0<1>:f    r7.0<1;1,0>:f                    {Compacted,$6.dst}
        mov (8|M0)               r64.0<1>:f    r8.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r65.0<1>:f    r9.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r66.0<1>:f    r10.0<1;1,0>:f                   {Compacted}
(f0.0)  goto (8|M0)                          L4512                  L4576                
L4176:
(W)     mov (1|M0)               a0.0<1>:ud    r6.2<0;1,0>:d                    {A@1}
        mul (8|M0)               r2.0<1>:f     r63.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        mul (8|M0)               r4.0<1>:f     r64.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        mul (8|M0)               r8.0<1>:f     r65.0<1;1,0>:f    -1.442695e+00:f               {F@4}
// up[source + 5]: the SwiGLU multiplier (flags bit 1 only).
        send.ugm (8|M0)          r12      r62     null:0  a0.0        0x22403500           {ExBSO,$7} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        mul (8|M0)               r10.0<1>:f    r66.0<1;1,0>:f    -1.442695e+00:f               {F@4}
// SiLU: e = exp2(v * -log2 e); v = v * rcp(1 + e) * up (native exp and inv on the math unit, as Vulkan lowers them).
        math.exp (8|M0)          r3.0<1>:f     r2.0<1;1,0>:f                    {@4,$8}
        math.exp (8|M0)          r7.0<1>:f     r4.0<1;1,0>:f                    {@3,$9}
        add (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,$8.dst}
        math.exp (8|M0)          r9.0<1>:f     r8.0<1;1,0>:f                    {@3,$10}
        add (8|M0)               r7.0<1>:f     r7.0<1;1,0>:f     1.0:f               {Compacted,$9.dst}
        math.exp (8|M0)          r11.0<1>:f    r10.0<1;1,0>:f                   {@3,$11}
        add (8|M0)               r9.0<1>:f     r9.0<1;1,0>:f     1.0:f               {Compacted,$10.dst}
        add (8|M0)               r11.0<1>:f    r11.0<1;1,0>:f    1.0:f               {Compacted,$11.dst}
        math.inv (8|M0)          r3.0<1>:f     r3.0<1;1,0>:f                    {@4,$12}
        math.inv (8|M0)          r7.0<1>:f     r7.0<1;1,0>:f                    {@3,$13}
        mul (8|M0)               acc0.0<1>:f   r63.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$12.dst}
        math.inv (8|M0)          r9.0<1>:f     r9.0<1;1,0>:f                    {@3,$14}
        mul (8|M0)               acc1.0<1>:f   r64.0<1;1,0>:f    r7.0<1;1,0>:f    {Compacted,$13.dst}
        math.inv (8|M0)          r11.0<1>:f    r11.0<1;1,0>:f                   {@3,$15}
        mul (8|M0)               acc2.0<1>:f   r65.0<1;1,0>:f    r9.0<1;1,0>:f    {Compacted,$14.dst}
        mul (8|M0)               acc3.0<1>:f   r66.0<1;1,0>:f    r11.0<1;1,0>:f   {Compacted,$15.dst}
        mul (8|M0)               r63.0<1>:f    acc0.0<1;1,0>:f   r12.0<1;1,0>:f   {Compacted,$7.dst}
        mul (8|M0)               r64.0<1>:f    acc1.0<1;1,0>:f   r13.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r65.0<1>:f    acc2.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r66.0<1>:f    acc3.0<1;1,0>:f   r15.0<1;1,0>:f   {Compacted}
        goto (8|M0)                          L4512                  L4576                
L4512:
        join (8|M0)                          L4576                                
L4528:
        mov (8|M0)               r63.0<1>:ud   0x0:ud                              {F@4}
        mov (8|M0)               r64.0<1>:ud   0x0:ud                              {F@3}
        mov (8|M0)               r65.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r66.0<1>:f    0.0:f                               {Compacted}
L4576:
        join (8|M0)                          L9368                                
L4592:
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   (abs)r63.0<1;1,0>:f  (abs)r64.0<1;1,0>:f {Compacted,A@2}
        sel (8|M0)    (ge)f0.0   acc1.0<1>:f   (abs)r65.0<1;1,0>:f  (abs)r66.0<1;1,0>:f {Compacted,F@2}
        cmp (8|M0)    (le)f1.1   null<1>:ud    r25.1<0;1,0>:ud   r29.0<1;1,0>:ud 
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        sel (8|M0)    (ge)f0.0   r67.0<1>:f    r61.0<1;1,0>:f    acc0.0<1;1,0>:f 
(f1.1)  goto (8|M0)                          L5112                  L5112                
L4672:
        add (8|M0)               acc0.0<1>:d   r31.0<1;1,0>:d    6:w               {Compacted,A@1}
(W)     mov (1|M0)               a0.0<1>:ud    r6.1<0;1,0>:d                    {A@1}
        shl (8|M0)               r68.0<1>:d    acc0.0<1;1,0>:d   4:w              
// x[source + 6]: 16 bytes per lane (one float4 of the block), zero if the token is not live; then peak = max(peak, |v|).
        send.ugm (8|M0)          r7       r68     null:0  a0.0        0x22403500           {ExBSO,A@1,$0} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        mov (8|M0)               r69.0<1>:f    r7.0<1;1,0>:f                    {Compacted,$0.dst}
        mov (8|M0)               r70.0<1>:f    r8.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r71.0<1>:f    r9.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r72.0<1>:f    r10.0<1;1,0>:f                   {Compacted}
(f0.0)  goto (8|M0)                          L5112                  L5176                
L4776:
(W)     mov (1|M0)               a0.0<1>:ud    r6.2<0;1,0>:d                    {A@1}
        mul (8|M0)               r2.0<1>:f     r69.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        mul (8|M0)               r4.0<1>:f     r70.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        mul (8|M0)               r8.0<1>:f     r71.0<1;1,0>:f    -1.442695e+00:f               {F@4}
// up[source + 6]: the SwiGLU multiplier (flags bit 1 only).
        send.ugm (8|M0)          r12      r68     null:0  a0.0        0x22403500           {ExBSO,$1} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        mul (8|M0)               r10.0<1>:f    r72.0<1;1,0>:f    -1.442695e+00:f               {F@4}
// SiLU: e = exp2(v * -log2 e); v = v * rcp(1 + e) * up (native exp and inv on the math unit, as Vulkan lowers them).
        math.exp (8|M0)          r3.0<1>:f     r2.0<1;1,0>:f                    {@4,$2}
        math.exp (8|M0)          r7.0<1>:f     r4.0<1;1,0>:f                    {@3,$3}
        add (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,$2.dst}
        math.exp (8|M0)          r9.0<1>:f     r8.0<1;1,0>:f                    {@3,$4}
        add (8|M0)               r7.0<1>:f     r7.0<1;1,0>:f     1.0:f               {Compacted,$3.dst}
        math.exp (8|M0)          r11.0<1>:f    r10.0<1;1,0>:f                   {@3,$5}
        add (8|M0)               r9.0<1>:f     r9.0<1;1,0>:f     1.0:f               {Compacted,$4.dst}
        add (8|M0)               r11.0<1>:f    r11.0<1;1,0>:f    1.0:f               {Compacted,$5.dst}
        math.inv (8|M0)          r3.0<1>:f     r3.0<1;1,0>:f                    {@4,$6}
        math.inv (8|M0)          r7.0<1>:f     r7.0<1;1,0>:f                    {@3,$7}
        mul (8|M0)               acc0.0<1>:f   r69.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$6.dst}
        math.inv (8|M0)          r9.0<1>:f     r9.0<1;1,0>:f                    {@3,$8}
        mul (8|M0)               acc1.0<1>:f   r70.0<1;1,0>:f    r7.0<1;1,0>:f    {Compacted,$7.dst}
        math.inv (8|M0)          r11.0<1>:f    r11.0<1;1,0>:f                   {@3,$9}
        mul (8|M0)               acc2.0<1>:f   r71.0<1;1,0>:f    r9.0<1;1,0>:f    {Compacted,$8.dst}
        mul (8|M0)               acc3.0<1>:f   r72.0<1;1,0>:f    r11.0<1;1,0>:f   {Compacted,$9.dst}
        mul (8|M0)               r69.0<1>:f    acc0.0<1;1,0>:f   r12.0<1;1,0>:f   {Compacted,$1.dst}
        mul (8|M0)               r70.0<1>:f    acc1.0<1;1,0>:f   r13.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r71.0<1>:f    acc2.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r72.0<1>:f    acc3.0<1;1,0>:f   r15.0<1;1,0>:f   {Compacted}
        goto (8|M0)                          L5112                  L5176                
L5112:
        join (8|M0)                          L5176                                
L5128:
        mov (8|M0)               r69.0<1>:ud   0x0:ud                              {F@4}
        mov (8|M0)               r70.0<1>:ud   0x0:ud                              {F@3}
        mov (8|M0)               r71.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r72.0<1>:f    0.0:f                               {Compacted}
L5176:
        join (8|M0)                          L9368                                
L5192:
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   (abs)r69.0<1;1,0>:f  (abs)r70.0<1;1,0>:f {Compacted,A@2}
        sel (8|M0)    (ge)f0.0   acc1.0<1>:f   (abs)r71.0<1;1,0>:f  (abs)r72.0<1;1,0>:f {Compacted,F@2}
        cmp (8|M0)    (le)f1.0   null<1>:ud    r25.1<0;1,0>:ud   r29.0<1;1,0>:ud 
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        sel (8|M0)    (ge)f0.0   r73.0<1>:f    r67.0<1;1,0>:f    acc0.0<1;1,0>:f 
(f1.0)  goto (8|M0)                          L5712                  L5712                
L5272:
        add (8|M0)               acc0.0<1>:d   r31.0<1;1,0>:d    7:w               {Compacted,A@1}
(W)     mov (1|M0)               a0.0<1>:ud    r6.1<0;1,0>:d                    {A@1}
        shl (8|M0)               r74.0<1>:d    acc0.0<1;1,0>:d   4:w              
// x[source + 7]: 16 bytes per lane (one float4 of the block), zero if the token is not live; then peak = max(peak, |v|).
        send.ugm (8|M0)          r7       r74     null:0  a0.0        0x22403500           {ExBSO,A@1,$10} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        mov (8|M0)               r75.0<1>:f    r7.0<1;1,0>:f                    {Compacted,$10.dst}
        mov (8|M0)               r76.0<1>:f    r8.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r77.0<1>:f    r9.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r78.0<1>:f    r10.0<1;1,0>:f                   {Compacted}
(f0.0)  goto (8|M0)                          L5712                  L5776                
L5376:
(W)     mov (1|M0)               a0.0<1>:ud    r6.2<0;1,0>:d                    {A@1}
        mul (8|M0)               r2.0<1>:f     r75.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        mul (8|M0)               r4.0<1>:f     r76.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        mul (8|M0)               r8.0<1>:f     r77.0<1;1,0>:f    -1.442695e+00:f               {F@4}
// up[source + 7]: the SwiGLU multiplier (flags bit 1 only).
        send.ugm (8|M0)          r12      r74     null:0  a0.0        0x22403500           {ExBSO,$11} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        mul (8|M0)               r10.0<1>:f    r78.0<1;1,0>:f    -1.442695e+00:f               {F@4}
// SiLU: e = exp2(v * -log2 e); v = v * rcp(1 + e) * up (native exp and inv on the math unit, as Vulkan lowers them).
        math.exp (8|M0)          r3.0<1>:f     r2.0<1;1,0>:f                    {@4,$12}
        math.exp (8|M0)          r7.0<1>:f     r4.0<1;1,0>:f                    {@3,$13}
        add (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,$12.dst}
        math.exp (8|M0)          r9.0<1>:f     r8.0<1;1,0>:f                    {@3,$14}
        add (8|M0)               r7.0<1>:f     r7.0<1;1,0>:f     1.0:f               {Compacted,$13.dst}
        math.exp (8|M0)          r11.0<1>:f    r10.0<1;1,0>:f                   {@3,$15}
        add (8|M0)               r9.0<1>:f     r9.0<1;1,0>:f     1.0:f               {Compacted,$14.dst}
        add (8|M0)               r11.0<1>:f    r11.0<1;1,0>:f    1.0:f               {Compacted,$15.dst}
        math.inv (8|M0)          r3.0<1>:f     r3.0<1;1,0>:f                    {@4,$0}
        math.inv (8|M0)          r7.0<1>:f     r7.0<1;1,0>:f                    {@3,$1}
        mul (8|M0)               acc0.0<1>:f   r75.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$0.dst}
        math.inv (8|M0)          r9.0<1>:f     r9.0<1;1,0>:f                    {@3,$2}
        mul (8|M0)               acc1.0<1>:f   r76.0<1;1,0>:f    r7.0<1;1,0>:f    {Compacted,$1.dst}
        math.inv (8|M0)          r11.0<1>:f    r11.0<1;1,0>:f                   {@3,$3}
        mul (8|M0)               acc2.0<1>:f   r77.0<1;1,0>:f    r9.0<1;1,0>:f    {Compacted,$2.dst}
        mul (8|M0)               acc3.0<1>:f   r78.0<1;1,0>:f    r11.0<1;1,0>:f   {Compacted,$3.dst}
        mul (8|M0)               r75.0<1>:f    acc0.0<1;1,0>:f   r12.0<1;1,0>:f   {Compacted,$11.dst}
        mul (8|M0)               r76.0<1>:f    acc1.0<1;1,0>:f   r13.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r77.0<1>:f    acc2.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r78.0<1>:f    acc3.0<1;1,0>:f   r15.0<1;1,0>:f   {Compacted}
        goto (8|M0)                          L5712                  L5776                
L5712:
        join (8|M0)                          L5776                                
L5728:
        mov (8|M0)               r75.0<1>:ud   0x0:ud                              {F@4}
        mov (8|M0)               r76.0<1>:ud   0x0:ud                              {F@3}
        mov (8|M0)               r77.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r78.0<1>:f    0.0:f                               {Compacted}
L5776:
        join (8|M0)                          L9368                                
L5792:
        sel (8|M0)    (ge)f0.0   r2.0<1>:f     (abs)r75.0<1;1,0>:f  (abs)r76.0<1;1,0>:f {Compacted,A@2}
        sel (8|M0)    (ge)f0.0   r3.0<1>:f     (abs)r77.0<1;1,0>:f  (abs)r78.0<1;1,0>:f {Compacted,F@2}
(W)     mul (8|M0)               acc0.0<1>:d   r28.0<1;1,0>:d    r5.12<0;1,0>:uw  {Compacted}
        sel (8|M0)    (ge)f0.0   acc2.0<1>:f   r2.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,F@1}
        shr (8|M0)               r3.0<1>:ud    r29.0<1;1,0>:ud   3:w               {F@1}
        sel (8|M0)    (ge)f0.0   r79.0<1>:f    r73.0<1;1,0>:f    acc2.0<1;1,0>:f 
(W)     mov (1|M0)               a0.0<1>:ud    r6.3<0;1,0>:d                    {A@1}
// peak (r79) is the max |v| of the eight words; scale = peak * (1/127) (r80); inverse = peak > 0 ? 127 * rcp(peak) : 0 (r81); then store the scale and quantize.
        cmp (8|M0)    (gt)f0.1   null<1>:f     r79.0<1;1,0>:f    0.0:f               {F@1}
        mul (8|M0)               r80.0<1>:f    r79.0<1;1,0>:f    7.874016e-03:f              
(W)     mov (1|M0)               r4.0<1>:d     7:w                              
(f0.1)  math.inv (8|M0)          r2.0<1>:f     r79.0<1;1,0>:f                   {$4}
(f0.1)  mul (8|M0)               r81.0<1>:f    r2.0<1;1,0>:f     127.0:f               {$4.dst}
        mach (8|M0)              r2.0<1>:d     r28.0<1;1,0>:d    r5.6<0;1,0>:d    {Compacted,F@1}
(~f0.1) mov (8|M0)               r81.0<1>:f    0.0:f                              
        add (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     r29.0<1;1,0>:d   {Compacted,I@1}
(W)     mul (8|M0)               acc0.0<1>:d   r3.0<1;1,0>:d     r25.0<0;1,0>:uw  {Compacted}
        mul (8|M0)               acc2.0<1>:f   r34.0<1;1,0>:f    r81.0<1;1,0>:f   {Compacted,F@1}
        shl (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@2}
        mach (8|M0)              r3.0<1>:d     r3.0<1;1,0>:d     r25.0<0;1,0>:d   {Compacted}
// Store the block scale: words[block * m + token] (float bits).
        send.ugm (8|M0)          null     r2      r80:1   a0.0        0x22000504           {ExBSO,A@2,$5} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        mul (8|M0)               acc0.0<1>:f   r35.0<1;1,0>:f    r81.0<1;1,0>:f   {Compacted,I@1}
        add (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     r28.0<1;1,0>:d   {Compacted}
        rnde (8|M0)              acc1.0<1>:f   acc2.0<1;1,0>:f                 
        mul (8|M0)               acc2.0<1>:f   r33.0<1;1,0>:f    r81.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc3.0<1>:f   r36.0<1;1,0>:f    r81.0<1;1,0>:f   {Compacted}
        rnde (8|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f                 
        shl (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     6:w               {Compacted,I@1}
        sel (8|M0)    (ge)f0.0   acc1.0<1>:f   acc1.0<1;1,0>:f   -127.0:f              
        rnde (8|M0)              acc2.0<1>:f   acc2.0<1;1,0>:f                 
        rnde (8|M0)              acc3.0<1>:f   acc3.0<1;1,0>:f                 
        bfn.0xEA (8|M0)          r7.0<1>:ud    r3.0<1;0>:ud      r29.0<1;0>:ud     r4.0<0>:ud       {I@1} // s0|s1&s2
(W)     and (1|M0)               r10.0<1>:d    r6.0<0;1,0>:d     4:w               {Compacted}
        sel (8|M0)    (lt)f0.0   r3.0<1>:f     acc1.0<1;1,0>:f   127.0:f               {I@2}
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   acc0.0<1;1,0>:f   -127.0:f              
        sel (8|M0)    (ge)f0.0   acc1.0<1>:f   acc2.0<1;1,0>:f   -127.0:f              
        sel (8|M0)    (ge)f0.0   acc2.0<1>:f   acc3.0<1;1,0>:f   -127.0:f              
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r10.0<0;1,0>:d    0:w               {I@1}
        mov (8|M0)               r8.0<1>:d     r3.0<1;1,0>:f                    {Compacted,F@4}
        sel (8|M0)    (lt)f0.0   r17.0<1>:f    acc0.0<1;1,0>:f   127.0:f              
        sel (8|M0)    (lt)f0.0   r15.0<1>:f    acc1.0<1;1,0>:f   127.0:f              
        sel (8|M0)    (lt)f0.0   r19.0<1>:f    acc2.0<1;1,0>:f   127.0:f              
        shl (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     8:w               {Compacted,I@1}
        mov (8|M0)               r22.0<1>:d    r17.0<1;1,0>:f                   {Compacted,F@3}
(W)     mov (1|M0)               r11.0<1>:d    255:w                              
        mul (8|M0)               acc0.0<1>:f   r40.0<1;1,0>:f    r81.0<1;1,0>:f   {Compacted}
(f1.0)  sel (8|M0)               acc2.0<1>:d   r31.0<1;1,0>:d    r7.0<1;1,0>:d    {F@2}
        mov (8|M0)               r5.0<1>:d     r15.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r9.0<1>:d     r19.0<1;1,0>:f                   {Compacted}
        and (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     0xFF00:uw              {I@6}
        shl (8|M0)               r22.0<1>:d    r22.0<1;1,0>:d    16:w               {Compacted,I@6}
        mul (8|M0)               r6.0<1>:f     r41.0<1;1,0>:f    r81.0<1;1,0>:f   {Compacted}
        rnde (8|M0)              r12.0<1>:f    acc0.0<1;1,0>:f                  {Compacted}
        add (8|M0)               r2.0<1>:d     r27.0<0;1,0>:d    acc2.0<1;1,0>:d  {$5.src}
        shl (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     24:w               {Compacted,I@4}
        bfn.0xF8 (8|M0)          r8.0<1>:ud    r5.0<1;0>:ud      r11.0<0;0>:ud     r8.0<1>:ud       {I@4} // s0&s1|s2
        and (8|M0)               r22.0<1>:d    r22.0<1;1,0>:d    16711680:d               {I@4}
        mul (8|M0)               acc1.0<1>:f   r42.0<1;1,0>:f    r81.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc0.0<1>:f   r39.0<1;1,0>:f    r81.0<1;1,0>:f   {Compacted}
        rnde (8|M0)              r13.0<1>:f    r6.0<1;1,0>:f                    {Compacted,F@4}
        sel (8|M0)    (ge)f0.0   acc2.0<1>:f   r12.0<1;1,0>:f    -127.0:f               {A@4}
        shl (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted}
        bfn.0xFE (8|M0)          r9.0<1>:ud    r8.0<1;0>:ud      r22.0<1;0>:ud     r9.0<1>:ud       {I@2} // s0|s1|s2
        rnde (8|M0)              acc1.0<1>:f   acc1.0<1;1,0>:f                 
// Store packed word 0: bytes clamp(rint(v * inverse), -127, 127) of its four floats, little endian, at the linear or tiled index.
        send.ugm (8|M0)          null     r2      r9:1    a0.0        0x22000504           {ExBSO,A@1,$6} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        rnde (8|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f                 
        sel (8|M0)    (lt)f0.0   r17.0<1>:f    acc2.0<1;1,0>:f   127.0:f              
        sel (8|M0)    (ge)f0.0   acc2.0<1>:f   r13.0<1;1,0>:f    -127.0:f               {F@5}
        sel (8|M0)    (ge)f0.0   acc1.0<1>:f   acc1.0<1;1,0>:f   -127.0:f              
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   acc0.0<1;1,0>:f   -127.0:f              
        mov (8|M0)               r4.0<1>:d     r17.0<1;1,0>:f                   {Compacted,F@4}
        sel (8|M0)    (lt)f0.0   r9.0<1>:f     acc2.0<1;1,0>:f   127.0:f               {$6.src}
        sel (8|M0)    (lt)f0.0   r19.0<1>:f    acc1.0<1;1,0>:f   127.0:f              
        or (8|M0)                acc2.0<1>:d   r7.0<1;1,0>:d     8:w               {Compacted,A@2}
        sel (8|M0)    (lt)f0.0   r15.0<1>:f    acc0.0<1;1,0>:f   127.0:f              
        shl (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     8:w               {Compacted,I@2}
        mov (8|M0)               r22.0<1>:d    r9.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r6.0<1>:d     r19.0<1;1,0>:f                   {Compacted,F@2}
        add (8|M0)               r8.0<1>:d     r31.0<1;1,0>:d    1:w               {Compacted}
        mov (8|M0)               r3.0<1>:d     r15.0<1;1,0>:f                   {Compacted,F@1}
        and (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     0xFF00:uw              {I@5}
        shl (8|M0)               r22.0<1>:d    r22.0<1;1,0>:d    16:w               {Compacted,I@5}
(~f1.0) mov (8|M0)               r8.0<1>:d     acc2.0<1;1,0>:d                 
        mul (8|M0)               acc0.0<1>:f   r46.0<1;1,0>:f    r81.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r9.0<1>:f     r47.0<1;1,0>:f    r81.0<1;1,0>:f   {Compacted}
        shl (8|M0)               r12.0<1>:d    r6.0<1;1,0>:d     24:w               {Compacted,I@6}
        bfn.0xF8 (8|M0)          acc2.0<1>:ud  r3.0<1;0>:ud      r11.0<0;0>:ud     r4.0<1>:ud       {I@4} // s0&s1|s2
        and (8|M0)               r22.0<1>:d    r22.0<1;1,0>:d    16711680:d               {I@4}
        add (8|M0)               r8.0<1>:d     r27.0<0;1,0>:d    r8.0<1;1,0>:d    {Compacted,I@4}
        rnde (8|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f                 
        mul (8|M0)               acc1.0<1>:f   r48.0<1;1,0>:f    r81.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r2.0<1>:f     r45.0<1;1,0>:f    r81.0<1;1,0>:f   {Compacted}
        rnde (8|M0)              r14.0<1>:f    r9.0<1;1,0>:f                    {Compacted,F@4}
        bfn.0xFE (8|M0)          r12.0<1>:ud   acc2.0<1;0>:ud    r22.0<1;0>:ud     r12.0<1>:ud      {I@2} // s0|s1|s2
        shl (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@2}
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   acc0.0<1;1,0>:f   -127.0:f              
        sync.nop                             null                             {Compacted,I@1}
// Store packed word 1: bytes clamp(rint(v * inverse), -127, 127) of its four floats, little endian, at the linear or tiled index.
        send.ugm (8|M0)          null     r8      r12:1   a0.0        0x22000504           {ExBSO,$7} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        rnde (8|M0)              acc1.0<1>:f   acc1.0<1;1,0>:f                 
        rnde (8|M0)              acc2.0<1>:f   r2.0<1;1,0>:f                    {F@4}
        sel (8|M0)    (lt)f0.0   r17.0<1>:f    acc0.0<1;1,0>:f   127.0:f              
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   r14.0<1;1,0>:f    -127.0:f               {F@5}
        sel (8|M0)    (ge)f0.0   acc1.0<1>:f   acc1.0<1;1,0>:f   -127.0:f              
        sel (8|M0)    (ge)f0.0   acc2.0<1>:f   acc2.0<1;1,0>:f   -127.0:f              
        mov (8|M0)               r5.0<1>:d     r17.0<1;1,0>:f                   {Compacted,F@4}
        sel (8|M0)    (lt)f0.0   r12.0<1>:f    acc0.0<1;1,0>:f   127.0:f               {$7.src}
        sel (8|M0)    (lt)f0.0   r19.0<1>:f    acc1.0<1;1,0>:f   127.0:f              
        or (8|M0)                acc0.0<1>:d   r7.0<1;1,0>:d     16:w               {Compacted,A@1}
        sel (8|M0)    (lt)f0.0   r15.0<1>:f    acc2.0<1;1,0>:f   127.0:f              
        shl (8|M0)               r5.0<1>:d     r5.0<1;1,0>:d     8:w               {Compacted,I@2}
        mov (8|M0)               r22.0<1>:d    r12.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r9.0<1>:d     r19.0<1;1,0>:f                   {Compacted}
        add (8|M0)               r4.0<1>:d     r31.0<1;1,0>:d    2:w               {Compacted}
        mov (8|M0)               r2.0<1>:d     r15.0<1;1,0>:f                   {Compacted,F@1}
        and (8|M0)               r5.0<1>:d     r5.0<1;1,0>:d     0xFF00:uw              {I@5}
        shl (8|M0)               r22.0<1>:d    r22.0<1;1,0>:d    16:w               {Compacted,I@5}
(~f1.0) mov (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d                 
        mul (8|M0)               acc0.0<1>:f   r52.0<1;1,0>:f    r81.0<1;1,0>:f   {Compacted,I@1}
        mul (8|M0)               r10.0<1>:f    r53.0<1;1,0>:f    r81.0<1;1,0>:f   {Compacted}
        shl (8|M0)               r8.0<1>:d     r9.0<1;1,0>:d     24:w               {Compacted}
        bfn.0xF8 (8|M0)          acc2.0<1>:ud  r2.0<1;0>:ud      r11.0<0;0>:ud     r5.0<1>:ud       // s0&s1|s2
        and (8|M0)               r22.0<1>:d    r22.0<1;1,0>:d    16711680:d              
        add (8|M0)               r4.0<1>:d     r27.0<0;1,0>:d    r4.0<1;1,0>:d    {Compacted}
        rnde (8|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f                 
        mul (8|M0)               acc1.0<1>:f   r51.0<1;1,0>:f    r81.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r12.0<1>:f    r54.0<1;1,0>:f    r81.0<1;1,0>:f   {Compacted}
        rnde (8|M0)              r14.0<1>:f    r10.0<1;1,0>:f                   {Compacted,F@4}
        bfn.0xFE (8|M0)          r8.0<1>:ud    acc2.0<1;0>:ud    r22.0<1;0>:ud     r8.0<1>:ud       {I@2} // s0|s1|s2
        shl (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     2:w               {Compacted,I@2}
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   acc0.0<1;1,0>:f   -127.0:f              
        sync.nop                             null                             {Compacted,I@1}
// Store packed word 2: bytes clamp(rint(v * inverse), -127, 127) of its four floats, little endian, at the linear or tiled index.
        send.ugm (8|M0)          null     r4      r8:1    a0.0        0x22000504           {ExBSO,$8} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        rnde (8|M0)              acc1.0<1>:f   acc1.0<1;1,0>:f                 
        rnde (8|M0)              acc2.0<1>:f   r12.0<1;1,0>:f                   {F@4}
        sel (8|M0)    (lt)f0.0   r17.0<1>:f    acc0.0<1;1,0>:f   127.0:f              
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   r14.0<1;1,0>:f    -127.0:f               {F@5}
        sel (8|M0)    (ge)f0.0   acc1.0<1>:f   acc1.0<1;1,0>:f   -127.0:f              
        sel (8|M0)    (ge)f0.0   acc2.0<1>:f   acc2.0<1;1,0>:f   -127.0:f              
        mov (8|M0)               r20.0<1>:d    r17.0<1;1,0>:f                   {Compacted,F@4}
        sel (8|M0)    (lt)f0.0   r8.0<1>:f     acc0.0<1;1,0>:f   127.0:f               {$8.src}
        or (8|M0)                r2.0<1>:d     r7.0<1;1,0>:d     24:w               {Compacted}
        sel (8|M0)    (lt)f0.0   r15.0<1>:f    acc1.0<1;1,0>:f   127.0:f              
        sel (8|M0)    (lt)f0.0   r19.0<1>:f    acc2.0<1;1,0>:f   127.0:f              
        shl (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    8:w               {Compacted,I@2}
        mov (8|M0)               r3.0<1>:d     r8.0<1;1,0>:f                    {Compacted,F@3}
        add (8|M0)               r5.0<1>:d     r31.0<1;1,0>:d    3:w               {Compacted}
        mov (8|M0)               r6.0<1>:d     r15.0<1;1,0>:f                   {Compacted,F@2}
        mov (8|M0)               r10.0<1>:d    r19.0<1;1,0>:f                   {Compacted,F@1}
        and (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    0xFF00:uw              {I@5}
(~f1.0) mov (8|M0)               r5.0<1>:f     r2.0<1;1,0>:f                    {I@4}
        shl (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     16:w               {Compacted}
        mul (8|M0)               acc0.0<1>:f   r58.0<1;1,0>:f    r81.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r8.0<1>:f     r59.0<1;1,0>:f    r81.0<1;1,0>:f   {Compacted}
        shl (8|M0)               r9.0<1>:d     r10.0<1;1,0>:d    24:w               {Compacted,I@3}
        bfn.0xF8 (8|M0)          r20.0<1>:ud   r6.0<1;0>:ud      r11.0<0;0>:ud     r20.0<1>:ud      {I@3} // s0&s1|s2
        add (8|M0)               r5.0<1>:d     r27.0<0;1,0>:d    r5.0<1;1,0>:d    {Compacted,F@3}
        and (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     16711680:d               {I@4}
        rnde (8|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f                 
        mul (8|M0)               acc1.0<1>:f   r60.0<1;1,0>:f    r81.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   r57.0<1;1,0>:f    r81.0<1;1,0>:f   {Compacted}
        rnde (8|M0)              acc3.0<1>:f   r8.0<1;1,0>:f                    {F@4}
        shl (8|M0)               r5.0<1>:d     r5.0<1;1,0>:d     2:w               {Compacted,I@2}
        bfn.0xFE (8|M0)          r9.0<1>:ud    r20.0<1;0>:ud     r3.0<1;0>:ud      r9.0<1>:ud       {I@2} // s0|s1|s2
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   acc0.0<1;1,0>:f   -127.0:f              
// Store packed word 3: bytes clamp(rint(v * inverse), -127, 127) of its four floats, little endian, at the linear or tiled index.
        send.ugm (8|M0)          null     r5      r9:1    a0.0        0x22000504           {ExBSO,A@1,$9} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        rnde (8|M0)              acc1.0<1>:f   acc1.0<1;1,0>:f                 
        rnde (8|M0)              acc2.0<1>:f   acc2.0<1;1,0>:f                 
        sel (8|M0)    (lt)f0.0   r17.0<1>:f    acc0.0<1;1,0>:f   127.0:f              
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   acc3.0<1;1,0>:f   -127.0:f              
        sel (8|M0)    (ge)f0.0   acc1.0<1>:f   acc1.0<1;1,0>:f   -127.0:f              
        sel (8|M0)    (ge)f0.0   acc2.0<1>:f   acc2.0<1;1,0>:f   -127.0:f              
        mov (8|M0)               r20.0<1>:d    r17.0<1;1,0>:f                   {Compacted,F@4}
        sel (8|M0)    (lt)f0.0   r9.0<1>:f     acc0.0<1;1,0>:f   127.0:f               {$9.src}
        sel (8|M0)    (lt)f0.0   r19.0<1>:f    acc1.0<1;1,0>:f   127.0:f              
        or (8|M0)                acc0.0<1>:d   r7.0<1;1,0>:d     32:w               {Compacted,A@1}
        sel (8|M0)    (lt)f0.0   r15.0<1>:f    acc2.0<1;1,0>:f   127.0:f              
        shl (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    8:w               {Compacted,I@2}
        mov (8|M0)               r2.0<1>:d     r9.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r8.0<1>:d     r19.0<1;1,0>:f                   {Compacted}
        add (8|M0)               r3.0<1>:d     r31.0<1;1,0>:d    4:w               {Compacted}
        mov (8|M0)               r4.0<1>:d     r15.0<1;1,0>:f                   {Compacted,F@1}
        and (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    0xFF00:uw              {I@5}
        shl (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     16:w               {Compacted,I@5}
(~f1.0) mov (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d                 
        mul (8|M0)               acc0.0<1>:f   r64.0<1;1,0>:f    r81.0<1;1,0>:f   {Compacted,I@1}
        mul (8|M0)               r10.0<1>:f    r65.0<1;1,0>:f    r81.0<1;1,0>:f   {Compacted}
        shl (8|M0)               r5.0<1>:d     r8.0<1;1,0>:d     24:w               {Compacted}
        bfn.0xF8 (8|M0)          acc2.0<1>:ud  r4.0<1;0>:ud      r11.0<0;0>:ud     r20.0<1>:ud      // s0&s1|s2
        and (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     16711680:d              
        add (8|M0)               r3.0<1>:d     r27.0<0;1,0>:d    r3.0<1;1,0>:d    {Compacted}
        rnde (8|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f                 
        mul (8|M0)               acc1.0<1>:f   r66.0<1;1,0>:f    r81.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r9.0<1>:f     r63.0<1;1,0>:f    r81.0<1;1,0>:f   {Compacted}
        rnde (8|M0)              r14.0<1>:f    r10.0<1;1,0>:f                   {Compacted,F@4}
        bfn.0xFE (8|M0)          r5.0<1>:ud    acc2.0<1;0>:ud    r2.0<1;0>:ud      r5.0<1>:ud       {I@2} // s0|s1|s2
        shl (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     2:w               {Compacted,I@2}
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   acc0.0<1;1,0>:f   -127.0:f              
        sync.nop                             null                             {Compacted,I@1}
// Store packed word 4: bytes clamp(rint(v * inverse), -127, 127) of its four floats, little endian, at the linear or tiled index.
        send.ugm (8|M0)          null     r3      r5:1    a0.0        0x22000504           {ExBSO,$10} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        rnde (8|M0)              acc1.0<1>:f   acc1.0<1;1,0>:f                 
        rnde (8|M0)              acc2.0<1>:f   r9.0<1;1,0>:f                    {F@4}
        sel (8|M0)    (lt)f0.0   r17.0<1>:f    acc0.0<1;1,0>:f   127.0:f              
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   r14.0<1;1,0>:f    -127.0:f               {F@5}
        sel (8|M0)    (ge)f0.0   acc1.0<1>:f   acc1.0<1;1,0>:f   -127.0:f              
        sel (8|M0)    (ge)f0.0   acc2.0<1>:f   acc2.0<1;1,0>:f   -127.0:f              
        mov (8|M0)               r21.0<1>:d    r17.0<1;1,0>:f                   {Compacted,F@4}
        sel (8|M0)    (lt)f0.0   r5.0<1>:f     acc0.0<1;1,0>:f   127.0:f               {$10.src}
        sel (8|M0)    (lt)f0.0   r19.0<1>:f    acc1.0<1;1,0>:f   127.0:f              
        or (8|M0)                acc0.0<1>:d   r7.0<1;1,0>:d     40:w               {Compacted,A@1}
        sel (8|M0)    (lt)f0.0   r15.0<1>:f    acc2.0<1;1,0>:f   127.0:f              
        shl (8|M0)               r21.0<1>:d    r21.0<1;1,0>:d    8:w               {Compacted,I@2}
        mov (8|M0)               r6.0<1>:d     r5.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r9.0<1>:d     r19.0<1;1,0>:f                   {Compacted}
        add (8|M0)               r2.0<1>:d     r31.0<1;1,0>:d    5:w               {Compacted}
        mov (8|M0)               r20.0<1>:d    r15.0<1;1,0>:f                   {Compacted,F@1}
        and (8|M0)               r21.0<1>:d    r21.0<1;1,0>:d    0xFF00:uw              {I@5}
        shl (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     16:w               {Compacted,I@5}
(~f1.0) mov (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d                 
        mul (8|M0)               acc0.0<1>:f   r70.0<1;1,0>:f    r81.0<1;1,0>:f   {Compacted,I@1}
        mul (8|M0)               r5.0<1>:f     r71.0<1;1,0>:f    r81.0<1;1,0>:f   {Compacted}
        shl (8|M0)               r8.0<1>:d     r9.0<1;1,0>:d     24:w               {Compacted}
        bfn.0xF8 (8|M0)          acc2.0<1>:ud  r20.0<1;0>:ud     r11.0<0;0>:ud     r21.0<1>:ud      // s0&s1|s2
        and (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     16711680:d              
        add (8|M0)               r2.0<1>:d     r27.0<0;1,0>:d    r2.0<1;1,0>:d    {Compacted}
        rnde (8|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f                 
        mul (8|M0)               acc1.0<1>:f   r72.0<1;1,0>:f    r81.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r3.0<1>:f     r69.0<1;1,0>:f    r81.0<1;1,0>:f   {Compacted}
        rnde (8|M0)              r14.0<1>:f    r5.0<1;1,0>:f                    {Compacted,F@4}
        bfn.0xFE (8|M0)          r8.0<1>:ud    acc2.0<1;0>:ud    r6.0<1;0>:ud      r8.0<1>:ud       {I@2} // s0|s1|s2
        shl (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@2}
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   acc0.0<1;1,0>:f   -127.0:f              
        sync.nop                             null                             {Compacted,I@1}
// Store packed word 5: bytes clamp(rint(v * inverse), -127, 127) of its four floats, little endian, at the linear or tiled index.
        send.ugm (8|M0)          null     r2      r8:1    a0.0        0x22000504           {ExBSO,$11} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        rnde (8|M0)              acc1.0<1>:f   acc1.0<1;1,0>:f                 
        rnde (8|M0)              acc2.0<1>:f   r3.0<1;1,0>:f                    {F@4}
        sel (8|M0)    (lt)f0.0   r17.0<1>:f    acc0.0<1;1,0>:f   127.0:f              
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   r14.0<1;1,0>:f    -127.0:f               {F@5}
        sel (8|M0)    (ge)f0.0   acc1.0<1>:f   acc1.0<1;1,0>:f   -127.0:f              
        sel (8|M0)    (ge)f0.0   acc2.0<1>:f   acc2.0<1;1,0>:f   -127.0:f              
        mov (8|M0)               r4.0<1>:d     r17.0<1;1,0>:f                   {Compacted,F@4}
        sel (8|M0)    (lt)f0.0   r8.0<1>:f     acc0.0<1;1,0>:f   127.0:f               {$11.src}
        or (8|M0)                r10.0<1>:d    r7.0<1;1,0>:d     48:w               {Compacted}
        sel (8|M0)    (lt)f0.0   r19.0<1>:f    acc1.0<1;1,0>:f   127.0:f              
        sel (8|M0)    (lt)f0.0   r15.0<1>:f    acc2.0<1;1,0>:f   127.0:f              
        shl (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     8:w               {Compacted,I@2}
        mov (8|M0)               r22.0<1>:d    r8.0<1;1,0>:f                    {Compacted,F@3}
        mov (8|M0)               r5.0<1>:d     r19.0<1;1,0>:f                   {Compacted,F@2}
        add (8|M0)               r6.0<1>:d     r31.0<1;1,0>:d    6:w               {Compacted}
        mov (8|M0)               r3.0<1>:d     r15.0<1;1,0>:f                   {Compacted,F@1}
        and (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     0xFF00:uw              {I@5}
        mul (8|M0)               acc0.0<1>:f   r76.0<1;1,0>:f    r81.0<1;1,0>:f   {Compacted}
        shl (8|M0)               r22.0<1>:d    r22.0<1;1,0>:d    16:w               {Compacted,I@5}
(~f1.0) mov (8|M0)               r6.0<1>:f     r10.0<1;1,0>:f                   {I@4}
        shl (8|M0)               r9.0<1>:d     r5.0<1;1,0>:d     24:w               {Compacted}
        bfn.0xF8 (8|M0)          r4.0<1>:ud    r3.0<1;0>:ud      r11.0<0;0>:ud     r4.0<1>:ud       {I@3} // s0&s1|s2
        rnde (8|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f                 
        and (8|M0)               r22.0<1>:d    r22.0<1;1,0>:d    16711680:d               {I@3}
        mul (8|M0)               acc1.0<1>:f   r77.0<1;1,0>:f    r81.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc2.0<1>:d   r27.0<0;1,0>:d    r6.0<1;1,0>:d    {F@3}
        mul (8|M0)               r12.0<1>:f    r78.0<1;1,0>:f    r81.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r2.0<1>:f     r75.0<1;1,0>:f    r81.0<1;1,0>:f   {Compacted}
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   acc0.0<1;1,0>:f   -127.0:f              
        bfn.0xFE (8|M0)          r9.0<1>:ud    r4.0<1;0>:ud      r22.0<1;0>:ud     r9.0<1>:ud       {I@2} // s0|s1|s2
        rnde (8|M0)              acc1.0<1>:f   acc1.0<1;1,0>:f                 
        shl (8|M0)               r6.0<1>:d     acc2.0<1;1,0>:d   2:w              
        rnde (8|M0)              acc2.0<1>:f   r12.0<1;1,0>:f                   {A@1}
// Store packed word 6: bytes clamp(rint(v * inverse), -127, 127) of its four floats, little endian, at the linear or tiled index.
        send.ugm (8|M0)          null     r6      r9:1    a0.0        0x22000504           {ExBSO,$12} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        rnde (8|M0)              acc3.0<1>:f   r2.0<1;1,0>:f                    {F@4}
        sel (8|M0)    (lt)f0.0   r17.0<1>:f    acc0.0<1;1,0>:f   127.0:f              
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   acc1.0<1;1,0>:f   -127.0:f              
        sel (8|M0)    (ge)f0.0   acc1.0<1>:f   acc2.0<1;1,0>:f   -127.0:f              
        sel (8|M0)    (ge)f0.0   acc2.0<1>:f   acc3.0<1;1,0>:f   -127.0:f              
        mov (8|M0)               r20.0<1>:d    r17.0<1;1,0>:f                   {Compacted,F@4}
        sel (8|M0)    (lt)f0.0   r9.0<1>:f     acc0.0<1;1,0>:f   127.0:f               {$12.src}
        sel (8|M0)    (lt)f0.0   r19.0<1>:f    acc1.0<1;1,0>:f   127.0:f              
        or (8|M0)                acc0.0<1>:d   r7.0<1;1,0>:d     56:w               {Compacted,A@1}
        sel (8|M0)    (lt)f0.0   r15.0<1>:f    acc2.0<1;1,0>:f   127.0:f              
        shl (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    8:w               {Compacted,I@2}
        mov (8|M0)               r10.0<1>:d    r9.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r8.0<1>:d     r19.0<1;1,0>:f                   {Compacted}
        add (8|M0)               r4.0<1>:d     r31.0<1;1,0>:d    7:w               {Compacted}
        mov (8|M0)               r2.0<1>:d     r15.0<1;1,0>:f                   {Compacted,F@1}
        and (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    0xFF00:uw              {I@5}
        shl (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    16:w               {Compacted,I@5}
(~f1.0) mov (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d                 
        shl (8|M0)               r5.0<1>:d     r8.0<1;1,0>:d     24:w               {Compacted,I@6}
        bfn.0xF8 (8|M0)          acc0.0<1>:ud  r2.0<1;0>:ud      r11.0<0;0>:ud     r20.0<1>:ud      {I@4} // s0&s1|s2
        and (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    16711680:d               {I@4}
        add (8|M0)               acc2.0<1>:d   r27.0<0;1,0>:d    r4.0<1;1,0>:d    {I@4}
        bfn.0xFE (8|M0)          r5.0<1>:ud    acc0.0<1;0>:ud    r10.0<1;0>:ud     r5.0<1>:ud       {I@2} // s0|s1|s2
        shl (8|M0)               r4.0<1>:d     acc2.0<1;1,0>:d   2:w              
// Store packed word 7: bytes clamp(rint(v * inverse), -127, 127) of its four floats, little endian, at the linear or tiled index.
        send.ugm (8|M0)          null     r4      r5:1    a0.0        0x22000504           {ExBSO,A@1,$13} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
// Exit: lanes rejoin and the thread ends.
L9368:
        join (8|M0)                          L9384                                
L9384:
(W)     mov (8|M0)               r127.0<1>:f   r23.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
// Trailer after the thread ends: compiler marker words and illegal-instruction padding.
L9408:
(W)     mov (16|M0)              null<1>:ud    0x9BCDFE77:ud                             
(W)     mov (16|M0)              null<1>:ud    0x40C04EF8:ud                             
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
