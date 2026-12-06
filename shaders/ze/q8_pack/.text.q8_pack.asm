// q8_pack: int8 activation pack (port of shaders/qwen35_q8_pack.comp; source shaders/ze/q8_pack.cl). Native SIMD8, stateful addressing (a0.0 {ExBSO} sends).
// One work-item packs one 32-float block of one token: it finds the block scale (max |x| / 127 with the Vulkan rounding), writes the scale as float bits to
// words[block*m + token] and the quantized bytes as eight dwords at words[m*blocks + token*k/4 + block*8 ..]. Rows past step.tokens are written as zeros.
// With flags bit 1 the input is SiLU(x) * up (exp2 and reciprocal on the math unit, as Vulkan lowers them).
// Tokens: {$n} send scoreboard waits, {I@n}/{F@n}/{A@n} distance to the producing instruction.
//
// Arguments (inferred from use): x*, up*, words*, step*, m, k, flags. unit -> (token, block) uses a float reciprocal of `blocks` with a correction step (runtime division).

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
(W)     mov (8|M0)               r21.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     shr (1|M0)               r31.0<1>:ud   r5.7<0;1,0>:ud    5:w               {A@1}
(W)     mul (1|M0)               acc0.0<1>:d   r4.3<0;1,0>:d     r21.2<0;1,0>:uw  {I@3}
(W)     mach (1|M0)              r2.0<1>:d     r4.3<0;1,0>:d     r21.1<0;1,0>:d   {$0.dst}
(W)     mul (1|M0)               acc0.0<1>:d   r5.6<0;1,0>:d     r31.0<0;1,0>:uw  {Compacted,I@3}
        add3 (8|M0)              r34.0<1>:d    r2.0<0;0>:d       r1.0<1;0>:uw      r4.0<0>:d        {I@2}
(W)     mach (1|M0)              r35.0<1>:d    r5.6<0;1,0>:d     r31.0<0;1,0>:d   {Compacted}
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r34.0<1;1,0>:ud   r35.0<0;1,0>:ud  {I@1}
(~f0.0) goto (8|M0)                          L3344                  L3344                
L416:
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r31.0<0;1,0>:d    0:w              
(~f1.0) goto (8|M0)                          L480                  L480                
L448:
        mov (8|M0)               r36.0<1>:d    -1:w                              
        goto (8|M0)                          L480                  L800                
L480:
        join (8|M0)                          L800                                
L496:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r4.6<1>:f     r31.0<0;1,0>:ud                  {Compacted,A@1}
(W)     mov (1|M0)               r10.0<1>:f    0xB4C00000:f                               {Compacted}
// scalar reciprocal for the runtime integer division unit / blocks
(W)     math.inv (1|M0)          r8.0<1>:f     r4.6<0;1,0>:f                    {@2,$3}
        mov (8|M0)               r7.0<1>:f     r34.0<1;1,0>:ud                  {Compacted}
        sync.nop                             null                             {Compacted,$3.dst}
(W)     mad (1|M0)               r11.0<1>:f    r8.0<0;0>:f       r10.0<0;0>:f      r8.0<0>:f        {Compacted,F@2}
(W)     mov (1|M0)               r5.0<1>:ud    r4.6<0;1,0>:f                   
        mov (8|M0)               r13.0<1>:ud   r7.0<1;1,0>:f                    {F@2}
        mul (8|M0)               r12.0<1>:f    r7.0<1;1,0>:f     r11.0<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r6.5<1>:d     r31.0<0;1,0>:d    -r5.0<0;1,0>:d   {Compacted,I@2}
        add (8|M0)               r13.0<1>:d    r34.0<1;1,0>:d    -r13.0<1;1,0>:d  {Compacted,I@2}
        mov (8|M0)               r14.0<1>:ud   r12.0<1;1,0>:f                   {F@1}
(W)     mov (1|M0)               r16.0<1>:f    r6.5<0;1,0>:ud                   {Compacted,I@3}
        mov (8|M0)               r17.0<1>:f    r13.0<1;1,0>:ud                  {Compacted,I@2}
        mov (8|M0)               r22.0<1>:f    r14.0<1;1,0>:ud                  {Compacted,I@1}
        mad (8|M0)               acc0.0<1>:f   r7.0<1;0>:f       r22.0<1;0>:f      -r4.6<0>:f       {Compacted,F@1}
        mad (8|M0)               acc1.0<1>:f   r17.0<1;0>:f      r22.0<1;0>:f      -r16.0<0>:f      {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mul (8|M0)               r26.0<1>:f    r11.0<0;1,0>:f    acc0.0<1;1,0>:f 
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
        mov (8|M0)               r27.0<1>:ud   r26.0<1;1,0>:f                   {A@1}
        add (8|M0)               r28.0<1>:d    r27.0<1;1,0>:d    r14.0<1;1,0>:d   {Compacted,I@1}
(W)     mul (8|M0)               acc0.0<1>:d   r28.0<1;1,0>:d    r31.0<0;1,0>:uw  {Compacted,I@1}
        mach (8|M0)              r28.0<1>:d    r28.0<1;1,0>:d    r31.0<0;1,0>:d   {Compacted}
        add (8|M0)               r28.0<1>:d    r34.0<1;1,0>:d    -r28.0<1;1,0>:d  {Compacted,I@1}
        cmp (8|M0)    (ge)f0.0   r29.0<1>:ud   r28.0<1;1,0>:ud   r31.0<0;1,0>:ud  {Compacted,I@1}
        add3 (8|M0)              r36.0<1>:d    r27.0<1;0>:d      r14.0<1;0>:d      -r29.0<1>:d      {I@1}
L800:
        join (8|M0)                          L3344                                
L816:
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r2.0<1>:ud    4:w                              
(W)     and (1|M0)               r4.6<1>:d     r6.0<0;1,0>:d     2:w               {Compacted}
(W)     mov (1|M0)               r5.0<1>:hf    0x1:hf                             
// load step[1] (live token count)
(W)     send.ugm (1|M0)          r3       r2      null:0  a0.0        0x22108500           {ExBSO,A@2,$1} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r4.6<0;1,0>:d     0:w               {I@1}
        shl (8|M0)               r42.0<1>:d    r34.0<1;1,0>:d    3:w               {Compacted}
(W)     mov (1|M0)               r31.2<1>:d    0:w                              
        mov (8|M0)               r37.0<1>:f    0.0:f                               {Compacted}
(f1.1)  sel (8|M0)               r8.0<1>:uw    r5.0<0;1,0>:uw    0x0:uw              {F@2}
(W)     sel (1|M0)    (lt)f0.0   r31.1<1>:ud   r5.6<0;1,0>:ud    r3.0<0;1,0>:ud   {$1.dst}
        cmp (8|M0)    (ge)f0.0   null<1>:ud    r36.0<1;1,0>:ud   r31.1<0;1,0>:ud  {I@1}
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r36.0<1;1,0>:ud   r31.1<0;1,0>:ud 
(f0.0)  sel (8|M0)               r7.0<1>:uw    r5.0<0;1,0>:uw    0x0:uw             
        or (8|M0)     (ne)f0.0   null<1>:uw    r7.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@1}
L1032:
        cmp (8|M0)    (ge)f1.1   null<1>:ud    r36.0<1;1,0>:ud   r31.1<0;1,0>:ud 
(~f1.1) goto (8|M0)                          L1128                  L1128                
L1064:
        mov (8|M0)               r38.0<1>:ud   0x0:ud                             
        mov (8|M0)               r39.0<1>:ud   0x0:ud                             
        mov (8|M0)               r40.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r41.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L1128                  L1576                
L1128:
        join (8|M0)                          L1576                                
L1144:
        or (8|M0)                acc0.0<1>:d   r42.0<1;1,0>:d    r31.2<0;1,0>:d  
(W)     mov (1|M0)               a0.0<1>:ud    r6.1<0;1,0>:d                    {A@1}
        shl (8|M0)               r43.0<1>:d    acc0.0<1;1,0>:d   4:w              
// load four floats (a float4) of the block's inputs per lane
        send.ugm (8|M0)          r7       r43     null:0  a0.0        0x22403500           {ExBSO,A@1,$4} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        mov (8|M0)               r38.0<1>:f    r7.0<1;1,0>:f                    {Compacted,$4.dst}
        mov (8|M0)               r39.0<1>:f    r8.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r40.0<1>:f    r9.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r41.0<1>:f    r10.0<1;1,0>:f                   {Compacted}
(f0.0)  goto (8|M0)                          L1576                  L1576                
L1256:
(W)     mov (1|M0)               a0.0<1>:ud    r6.2<0;1,0>:d                    {A@1}
        mul (8|M0)               r2.0<1>:f     r38.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        mul (8|M0)               r7.0<1>:f     r39.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        mul (8|M0)               r9.0<1>:f     r40.0<1;1,0>:f    -1.442695e+00:f               {F@4}
// load four floats (a float4) of the block's inputs per lane
        send.ugm (8|M0)          r13      r43     null:0  a0.0        0x22403500           {ExBSO,$5} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        mul (8|M0)               r11.0<1>:f    r41.0<1;1,0>:f    -1.442695e+00:f               {F@4}
// SiLU term: exp2(-x * log2 e) (native exp unit)
        math.exp (8|M0)          r3.0<1>:f     r2.0<1;1,0>:f                    {@4,$6}
// SiLU term: exp2(-x * log2 e) (native exp unit)
        math.exp (8|M0)          r8.0<1>:f     r7.0<1;1,0>:f                    {@3,$7}
        add (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,$6.dst}
// SiLU term: exp2(-x * log2 e) (native exp unit)
        math.exp (8|M0)          r10.0<1>:f    r9.0<1;1,0>:f                    {@3,$8}
        add (8|M0)               r8.0<1>:f     r8.0<1;1,0>:f     1.0:f               {Compacted,$7.dst}
// SiLU term: exp2(-x * log2 e) (native exp unit)
        math.exp (8|M0)          r12.0<1>:f    r11.0<1;1,0>:f                   {@3,$9}
        add (8|M0)               r10.0<1>:f    r10.0<1;1,0>:f    1.0:f               {Compacted,$8.dst}
        add (8|M0)               r12.0<1>:f    r12.0<1;1,0>:f    1.0:f               {Compacted,$9.dst}
// SiLU term: reciprocal (1 / (1 + e))
        math.inv (8|M0)          r3.0<1>:f     r3.0<1;1,0>:f                    {@4,$10}
// SiLU term: reciprocal (1 / (1 + e))
        math.inv (8|M0)          r8.0<1>:f     r8.0<1;1,0>:f                    {@3,$11}
        mul (8|M0)               acc0.0<1>:f   r38.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$10.dst}
// SiLU term: reciprocal (1 / (1 + e))
        math.inv (8|M0)          r10.0<1>:f    r10.0<1;1,0>:f                   {@3,$12}
        mul (8|M0)               acc1.0<1>:f   r39.0<1;1,0>:f    r8.0<1;1,0>:f    {Compacted,$11.dst}
// SiLU term: reciprocal (1 / (1 + e))
        math.inv (8|M0)          r12.0<1>:f    r12.0<1;1,0>:f                   {@3,$13}
        mul (8|M0)               acc2.0<1>:f   r40.0<1;1,0>:f    r10.0<1;1,0>:f   {Compacted,$12.dst}
        mul (8|M0)               acc3.0<1>:f   r41.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted,$13.dst}
        mul (8|M0)               r38.0<1>:f    acc0.0<1;1,0>:f   r13.0<1;1,0>:f   {Compacted,$5.dst}
        mul (8|M0)               r39.0<1>:f    acc1.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r40.0<1>:f    acc2.0<1;1,0>:f   r15.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r41.0<1>:f    acc3.0<1;1,0>:f   r16.0<1;1,0>:f   {Compacted}
L1576:
        join (8|M0)                          L1704                                
L1592:
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   (abs)r38.0<1;1,0>:f  (abs)r39.0<1;1,0>:f {Compacted,F@3}
        sel (8|M0)    (ge)f0.0   acc1.0<1>:f   (abs)r40.0<1;1,0>:f  (abs)r41.0<1;1,0>:f {Compacted,F@2}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r31.2<0;1,0>:ud   0x7:uw             
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        sel (8|M0)    (ge)f0.0   r37.0<1>:f    r37.0<1;1,0>:f    acc0.0<1;1,0>:f 
(~f1.1) goto (8|M0)                          L1704                  L1704                
L1672:
(W)     add (1|M0)               r31.2<1>:d    r31.2<0;1,0>:d    1:w              
(W)     jmpi                                 L1032                                
L1704:
        join (8|M0)                          L3344                                
L1720:
        cmp (8|M0)    (gt)f1.1   null<1>:f     r37.0<1;1,0>:f    0.0:f               {A@1}
        mul (8|M0)               r44.0<1>:f    r37.0<1;1,0>:f    7.874016e-03:f              
// SiLU term: reciprocal (1 / (1 + e))
(f1.1)  math.inv (8|M0)          r2.0<1>:f     r37.0<1;1,0>:f                   {$14}
(~f1.1) mov (8|M0)               r45.0<1>:f    0.0:f                              
(f1.1)  mul (8|M0)               r45.0<1>:f    r2.0<1;1,0>:f     127.0:f               {$14.dst}
(~f1.0) goto (8|M0)                          L1848                  L1848                
L1816:
        mov (8|M0)               r46.0<1>:d    -1:w                              
        goto (8|M0)                          L1848                  L2192                
L1848:
        join (8|M0)                          L2192                                
L1864:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r4.6<1>:f     r31.0<0;1,0>:ud                  {Compacted,A@1}
(W)     mov (1|M0)               r10.0<1>:f    0xB4C00000:f                               {Compacted}
// scalar reciprocal for the runtime integer division unit / blocks
(W)     math.inv (1|M0)          r8.0<1>:f     r4.6<0;1,0>:f                    {@2,$15}
        mov (8|M0)               r7.0<1>:f     r34.0<1;1,0>:ud                  {Compacted}
        sync.nop                             null                             {Compacted,$15.dst}
(W)     mad (1|M0)               r11.0<1>:f    r8.0<0;0>:f       r10.0<0;0>:f      r8.0<0>:f        {Compacted,F@2}
(W)     mov (1|M0)               r5.0<1>:ud    r4.6<0;1,0>:f                   
        mov (8|M0)               r13.0<1>:ud   r7.0<1;1,0>:f                    {F@2}
        mul (8|M0)               r12.0<1>:f    r7.0<1;1,0>:f     r11.0<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r6.5<1>:d     r31.0<0;1,0>:d    -r5.0<0;1,0>:d   {Compacted,I@2}
        add (8|M0)               r13.0<1>:d    r34.0<1;1,0>:d    -r13.0<1;1,0>:d  {Compacted,I@2}
        mov (8|M0)               r14.0<1>:ud   r12.0<1;1,0>:f                   {F@1}
(W)     mov (1|M0)               r16.0<1>:f    r6.5<0;1,0>:ud                   {Compacted,I@3}
        mov (8|M0)               r17.0<1>:f    r13.0<1;1,0>:ud                  {Compacted,I@2}
        mov (8|M0)               r22.0<1>:f    r14.0<1;1,0>:ud                  {Compacted,I@1}
        mad (8|M0)               acc0.0<1>:f   r7.0<1;0>:f       r22.0<1;0>:f      -r4.6<0>:f       {Compacted,F@1}
        mad (8|M0)               acc1.0<1>:f   r17.0<1;0>:f      r22.0<1;0>:f      -r16.0<0>:f      {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mul (8|M0)               r26.0<1>:f    r11.0<0;1,0>:f    acc0.0<1;1,0>:f 
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
        mov (8|M0)               r27.0<1>:ud   r26.0<1;1,0>:f                   {A@1}
        add (8|M0)               r27.0<1>:d    r27.0<1;1,0>:d    r14.0<1;1,0>:d   {Compacted,I@1}
(W)     mul (8|M0)               acc0.0<1>:d   r27.0<1;1,0>:d    r31.0<0;1,0>:uw  {Compacted,I@1}
        mach (8|M0)              r27.0<1>:d    r27.0<1;1,0>:d    r31.0<0;1,0>:d   {Compacted}
        add (8|M0)               r28.0<1>:d    r34.0<1;1,0>:d    -r27.0<1;1,0>:d  {Compacted,I@1}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r28.0<1;1,0>:ud   r31.0<0;1,0>:ud  {I@1}
(~f1.0) sel (8|M0)               r32.0<1>:d    r31.0<0;1,0>:d    0:w              
        add3 (8|M0)              r46.0<1>:d    r34.0<1;0>:d      -r27.0<1;0>:d     -r32.0<1>:d      {I@1}
L2192:
        join (8|M0)                          L3344                                
L2208:
(W)     mul (8|M0)               acc0.0<1>:d   r46.0<1;1,0>:d    r5.12<0;1,0>:uw  {Compacted,I@2}
        mach (8|M0)              r2.0<1>:d     r46.0<1;1,0>:d    r5.6<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.3<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     r36.0<1;1,0>:d   {I@2}
(W)     mov (1|M0)               r31.3<1>:d    255:w                              
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w              
(W)     mov (1|M0)               r48.0<1>:d    0:w                              
// store packed words / the block scale
        send.ugm (8|M0)          null     r2      r44:1   a0.0        0x22000504           {ExBSO,A@2,$0} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L2320:
(~f0.1) goto (8|M0)                          L2400                  L2400                
L2336:
        mov (8|M0)               r47.0<1>:ud   0x0:ud                             
        mov (8|M0)               r49.0<1>:ud   0x0:ud                             
        mov (8|M0)               r50.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r51.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L2400                  L2856                
L2400:
        join (8|M0)                          L2856                                
L2416:
        or (8|M0)                acc0.0<1>:d   r42.0<1;1,0>:d    r48.0<0;1,0>:d   {I@6}
(W)     mov (1|M0)               a0.0<1>:ud    r6.1<0;1,0>:d                    {A@1}
        shl (8|M0)               r52.0<1>:d    acc0.0<1;1,0>:d   4:w              
// load four floats (a float4) of the block's inputs per lane
        send.ugm (8|M0)          r7       r52     null:0  a0.0        0x22403500           {ExBSO,A@1,$2} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        mov (8|M0)               r47.0<1>:f    r7.0<1;1,0>:f                    {Compacted,$2.dst}
        mov (8|M0)               r49.0<1>:f    r8.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r50.0<1>:f    r9.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r51.0<1>:f    r10.0<1;1,0>:f                   {Compacted}
(f0.0)  goto (8|M0)                          L2856                  L2856                
L2528:
(W)     mov (1|M0)               a0.0<1>:ud    r6.2<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$0.src}
        mul (8|M0)               r2.0<1>:f     r47.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        mul (8|M0)               r7.0<1>:f     r49.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        mul (8|M0)               r9.0<1>:f     r50.0<1;1,0>:f    -1.442695e+00:f               {F@4}
// load four floats (a float4) of the block's inputs per lane
        send.ugm (8|M0)          r13      r52     null:0  a0.0        0x22403500           {ExBSO,$3} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        mul (8|M0)               r11.0<1>:f    r51.0<1;1,0>:f    -1.442695e+00:f               {F@4}
// SiLU term: exp2(-x * log2 e) (native exp unit)
        math.exp (8|M0)          r3.0<1>:f     r2.0<1;1,0>:f                    {@4,$4}
// SiLU term: exp2(-x * log2 e) (native exp unit)
        math.exp (8|M0)          r8.0<1>:f     r7.0<1;1,0>:f                    {@3,$5}
        add (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,$4.dst}
// SiLU term: exp2(-x * log2 e) (native exp unit)
        math.exp (8|M0)          r10.0<1>:f    r9.0<1;1,0>:f                    {@3,$6}
        add (8|M0)               r8.0<1>:f     r8.0<1;1,0>:f     1.0:f               {Compacted,$5.dst}
// SiLU term: exp2(-x * log2 e) (native exp unit)
        math.exp (8|M0)          r12.0<1>:f    r11.0<1;1,0>:f                   {@3,$7}
        add (8|M0)               r10.0<1>:f    r10.0<1;1,0>:f    1.0:f               {Compacted,$6.dst}
        add (8|M0)               r12.0<1>:f    r12.0<1;1,0>:f    1.0:f               {Compacted,$7.dst}
// SiLU term: reciprocal (1 / (1 + e))
        math.inv (8|M0)          r3.0<1>:f     r3.0<1;1,0>:f                    {@4,$8}
// SiLU term: reciprocal (1 / (1 + e))
        math.inv (8|M0)          r8.0<1>:f     r8.0<1;1,0>:f                    {@3,$9}
        mul (8|M0)               acc0.0<1>:f   r47.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$8.dst}
// SiLU term: reciprocal (1 / (1 + e))
        math.inv (8|M0)          r10.0<1>:f    r10.0<1;1,0>:f                   {@3,$10}
        mul (8|M0)               acc1.0<1>:f   r49.0<1;1,0>:f    r8.0<1;1,0>:f    {Compacted,$9.dst}
// SiLU term: reciprocal (1 / (1 + e))
        math.inv (8|M0)          r12.0<1>:f    r12.0<1;1,0>:f                   {@3,$11}
        mul (8|M0)               acc2.0<1>:f   r50.0<1;1,0>:f    r10.0<1;1,0>:f   {Compacted,$10.dst}
        mul (8|M0)               acc3.0<1>:f   r51.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted,$11.dst}
        mul (8|M0)               r47.0<1>:f    acc0.0<1;1,0>:f   r13.0<1;1,0>:f   {Compacted,$3.dst}
        mul (8|M0)               r49.0<1>:f    acc1.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r50.0<1>:f    acc2.0<1;1,0>:f   r15.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r51.0<1>:f    acc3.0<1;1,0>:f   r16.0<1;1,0>:f   {Compacted}
L2856:
        join (8|M0)                          L3344                                
L2872:
        mul (8|M0)               acc0.0<1>:f   r49.0<1;1,0>:f    r45.0<1;1,0>:f   {Compacted,F@3}
        mul (8|M0)               acc1.0<1>:f   r50.0<1;1,0>:f    r45.0<1;1,0>:f   {Compacted,F@3}
        rnde (8|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f                 
        mul (8|M0)               acc2.0<1>:f   r47.0<1;1,0>:f    r45.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc3.0<1>:f   r51.0<1;1,0>:f    r45.0<1;1,0>:f   {Compacted,F@5}
        rnde (8|M0)              acc1.0<1>:f   acc1.0<1;1,0>:f                 
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   acc0.0<1;1,0>:f   -127.0:f              
        rnde (8|M0)              acc2.0<1>:f   acc2.0<1;1,0>:f                 
        rnde (8|M0)              acc3.0<1>:f   acc3.0<1;1,0>:f                 
        sel (8|M0)    (ge)f0.0   acc1.0<1>:f   acc1.0<1;1,0>:f   -127.0:f              
        sel (8|M0)    (lt)f0.0   r16.0<1>:f    acc0.0<1;1,0>:f   127.0:f              
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   acc2.0<1;1,0>:f   -127.0:f              
        sel (8|M0)    (ge)f0.0   acc2.0<1>:f   acc3.0<1;1,0>:f   -127.0:f              
        sel (8|M0)    (lt)f0.0   r18.0<1>:f    acc1.0<1;1,0>:f   127.0:f              
        mov (8|M0)               r24.0<1>:d    r16.0<1;1,0>:f                   {Compacted,F@4}
        sel (8|M0)    (lt)f0.0   r14.0<1>:f    acc0.0<1;1,0>:f   127.0:f              
        sel (8|M0)    (lt)f0.0   r20.0<1>:f    acc2.0<1;1,0>:f   127.0:f              
        mov (8|M0)               r30.0<1>:d    r18.0<1;1,0>:f                   {Compacted,F@3}
        shl (8|M0)               r24.0<1>:d    r24.0<1;1,0>:d    8:w               {Compacted,I@2}
        mov (8|M0)               r22.0<1>:d    r14.0<1;1,0>:f                   {Compacted,F@2}
        sync.nop                             null                             {Compacted,$1.src}
        mov (8|M0)               r32.0<1>:d    r20.0<1;1,0>:f                   {Compacted,F@1}
        shl (8|M0)               r30.0<1>:d    r30.0<1;1,0>:d    16:w               {Compacted,I@4}
        and (8|M0)               r24.0<1>:d    r24.0<1;1,0>:d    0xFF00:uw              {I@4}
        add3 (8|M0)              acc0.0<1>:d   r35.0<0;0>:d      r42.0<1;0>:d      r48.0<0>:d      
(W)     mov (1|M0)               a0.0<1>:ud    r6.3<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r48.0<0;1,0>:ud   0x7:uw             
        shl (8|M0)               r32.0<1>:d    r32.0<1;1,0>:d    24:w               {Compacted,I@6}
        and (8|M0)               r30.0<1>:d    r30.0<1;1,0>:d    16711680:d               {I@6}
        bfn.0xF8 (8|M0)          acc2.0<1>:ud  r22.0<1;0>:ud     r31.3<0;0>:ud     r24.0<1>:ud      {I@6} // s0&s1|s2
        shl (8|M0)               r33.0<1>:d    acc0.0<1;1,0>:d   2:w              
        bfn.0xFE (8|M0)          r32.0<1>:ud   acc2.0<1;0>:ud    r30.0<1;0>:ud     r32.0<1>:ud      {I@3} // s0|s1|s2
// store packed words / the block scale
        send.ugm (8|M0)          null     r33     r32:1   a0.0        0x22000504           {ExBSO,A@1,$1} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
(~f1.1) goto (8|M0)                          L3344                  L3344                
L3320:
(W)     add (1|M0)               r48.0<1>:d    r48.0<0;1,0>:d    1:w               {Compacted}
(W)     jmpi                                 L2320                                
L3344:
        join (8|M0)                          L3360                                
L3360:
(W)     mov (8|M0)               r127.0<1>:f   r21.0<1;1,0>:f                   {Compacted}
// Exit: the thread ends.
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
// Trailer after the thread ends: compiler marker words and illegal-instruction padding.
L3384:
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
