// swiglu: y = SiLU(gate) * up for the live step.tokens * n values, four per work-item (n a multiple of 4), SIMD8, a
// grid-stride loop over float4 indices (port of shaders/qwen35_swiglu.comp). Per value the same expression as the
// scalar version, so results are bit-identical to Vulkan. Grid (tokens * n / 4 + 127) / 128 groups of 128.
// Baseline from `ocloc compile -device arl-h -cl-intel-greater-than-4GB-buffer-required` (shaders/common/swiglu.cl).
// Tokens: {$n} send scoreboard (dst/src waits), {I@n}/{F@n}/{A@n} distance to the producing integer/float/any pipe.
// 
// Kernel arguments (payload byte offsets from .ze_info): 24 gate*, 32 up*, 40 y*, 48 step*, 56 n, 64 global size xyz;
// bytes 0-11 global id offset, 12-23 local size. step = { position, tokens, epsilon, rope_base }.
// Registers (meanings inferred from use):
//   on entry  r0 thread header (r0.1 group id x, r0.4 thread index); r1 inline payload, bytes 0-31
//   r4        saved inline payload: r4.0 global id offset x, r4.3 local size x, r4.6/r4.7 gate* lo/hi
//   r5, r6    cross-thread payload: r5.0/5.1 up*, r5.2/5.3 y*, r5.4/5.5 step*, r5.6 n, r6.0 global size x
//   r16       this lane's float4 index i;  r3.1 = live / 4;  r3.2..r3.7 = gate*, up*, y* (lo, hi each)
// Prologue (compiler boilerplate): save the inline payload in r4, read the payload with block reads.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     and (1|M0)               r127.0<1>:uw  r0.4<0;1,0>:uw    0xFF:uw             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x40:ud              {I@2}
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     mad (1|M0)               r127.2<1>:ud  r127.2<0;0>:ud    r127.0<0;0>:uw    0x60:uw              {I@1}
(W)     mov (8|M0)               r4.0<1>:ud    r1.0<1;1,0>:ud                  
// send: per-thread payload (local ids) into r1.
(W)     send.dc0 (8|M0)          r1       r127    null:0  0x0            0x022843FD           {A@1,$0} // wr:1h+0, rd:2; oword aligned block read x4
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x40:uw              {$0.src}
// send: cross-thread payload, bytes 0-31, into r3.
(W)     send.dc0 (8|M0)          r3       r127    null:0  0x0            0x021842FD           {A@1,$1} // wr:1h+0, rd:1; oword aligned block read x2
        nop                    
        nop                    
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                              {$1.src}
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
// send: cross-thread payload, bytes 32-95, into r5 and r6.
(W)     send.dc0 (8|M0)          r5       r127    null:0  0x0            0x022843FD           {A@1,$2} // wr:1h+0, rd:2; oword aligned block read x4
(W)     mov (8|M0)               r2.0<1>:ud    r0.0<1;1,0>:ud                   {$0.dst}
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.allwr                           ($1,$2)                
// r3.0/r12 = 64-bit address of step[1]: low word with carry out in acc0, high word = step* hi + carry.
(W)     addc (1|M0)              r3.0<1>:ud    r5.4<0;1,0>:ud    0x4:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r12.0<2>:f    r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r12.1<2>:ud   r11.0<0;1,0>:ud   r5.5<0;1,0>:ud   {I@1}
// send: load step.tokens into r13.
(W)     send.ugm (1|M0)          r13      r12     null:0  0x0            0x02108580           {A@1,$3} // wr:1+0, rd:1; load.ugm.d32x1t.a64
// r14 = tokens * n (mul/mach pair, low 32 bits used); r15 = local size x * group id x.
(W)     mul (1|M0)               acc0.0<1>:d   r13.0<0;1,0>:d    r5.12<0;1,0>:uw  {Compacted,$3.dst}
(W)     mach (1|M0)              r14.0<1>:d    r13.0<0;1,0>:d    r5.6<0;1,0>:d    {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r4.3<0;1,0>:d     r2.2<0;1,0>:uw  
(W)     mach (1|M0)              r15.0<1>:d    r4.3<0;1,0>:d     r2.1<0;1,0>:d   
// r3.1 = live / 4, the float4 count; i = group start + local id + global id offset.
(W)     shr (1|M0)               r3.1<1>:ud    r14.0<0;1,0>:ud   2:w               {I@3}
        add3 (8|M0)              r16.0<1>:d    r15.0<0;0>:d      r1.0<1;0>:uw      r4.0<0>:d        {I@2}
// Lanes with i >= live / 4 skip the loop; if no lane is left, jump to the exit.
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r16.0<1;1,0>:ud   r3.1<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L1136                  L1136                
L488:
// Copy the three buffer pointers next to each other: r3.2/r3.3 gate*, r3.4/r3.5 up*, r3.6/r3.7 y*.
(W)     mov (1|M0)               r3.2<1>:d     r4.6<0;1,0>:d                   
(W)     mov (1|M0)               r3.3<1>:d     r4.7<0;1,0>:d                   
(W)     mov (1|M0)               r3.4<1>:d     r5.0<0;1,0>:d                   
(W)     mov (1|M0)               r3.5<1>:d     r5.1<0;1,0>:d                   
(W)     mov (1|M0)               r3.6<1>:d     r5.2<0;1,0>:d                   
(W)     mov (1|M0)               r3.7<1>:d     r5.3<0;1,0>:d                   
// Loop body, one float4 per lane, stride = global size x.
L584:
// r17 = i * 16 (byte offset), r20 = i >> 28 (its high word); the 64-bit addresses of gate[i], up[i] and y[i] are
// base + offset with the carry through acc0. i += global size x for the next iteration.
        shl (8|M0)               r17.0<1>:d    r16.0<1;1,0>:d    4:w               {Compacted}
        shr (8|M0)               r20.0<1>:ud   r16.0<1;1,0>:ud   28:w              
        addc (8|M0)              r18.0<1>:ud   r17.0<1;1,0>:ud   r3.2<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        add (8|M0)               r16.0<1>:d    r16.0<1;1,0>:d    r6.0<0;1,0>:d    {Compacted}
        mov (8|M0)               r26.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r39.0<1>:ud   r17.0<1;1,0>:ud   r3.4<0;1,0>:ud   {AccWrEn,Compacted}
        add3 (8|M0)              r21.1<2>:ud   r26.0<1;0>:ud     r20.0<1;0>:ud     r3.3<0>:ud       {I@2}
        mov (8|M0)               r21.0<2>:d    r18.0<1;1,0>:d                  
        mov (8|M0)               r42.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
// send: load gate[i], four dwords per lane (16 bytes contiguous), into r27..r30 (one register per component).
        send.ugm (8|M0)          r27      r21     null:0  0x0            0x04403580           {A@2,$5} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add3 (8|M0)              r40.1<2>:ud   r42.0<1;0>:ud     r20.0<1;0>:ud     r3.5<0>:ud       {I@1}
        mov (8|M0)               r40.0<2>:d    r39.0<1;1,0>:d                  
        addc (8|M0)              r47.0<1>:ud   r17.0<1;1,0>:ud   r3.6<0;1,0>:ud   {AccWrEn,Compacted}
// send: load up[i] into r43..r46.
        send.ugm (8|M0)          r43      r40     null:0  0x0            0x04403580           {A@2,$6} // wr:2+0, rd:4; load.ugm.d32x4.a64
// f0.1 = (next i < live / 4), evaluated early to overlap with the math.
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r16.0<1;1,0>:ud   r3.1<0;1,0>:ud  
        mov (8|M0)               r50.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$4.src}
        add3 (8|M0)              r48.1<2>:ud   r50.0<1;0>:ud     r20.0<1;0>:ud     r3.7<0>:ud       {I@1}
        mov (8|M0)               r48.0<2>:d    r47.0<1;1,0>:d                  
// SiLU(g) = g * rcp(1 + exp(-g)) per component, with exp(x) = exp2(x * log2 e) as the Vulkan compiler lowers it:
// g * -log2 e;  math.exp is the native exp2;  +1;  math.inv is the native reciprocal.
        mul (8|M0)               r19.0<1>:f    r27.0<1;1,0>:f    -1.442695e+00:f               {$5.dst}
        mul (8|M0)               r23.0<1>:f    r28.0<1;1,0>:f    -1.442695e+00:f              
        mul (8|M0)               r24.0<1>:f    r29.0<1;1,0>:f    -1.442695e+00:f              
        mul (8|M0)               r25.0<1>:f    r30.0<1;1,0>:f    -1.442695e+00:f              
        math.exp (8|M0)          r31.0<1>:f    r19.0<1;1,0>:f                   {@4,$7}
        math.exp (8|M0)          r32.0<1>:f    r23.0<1;1,0>:f                   {@3,$8}
        add (8|M0)               r31.0<1>:f    r31.0<1;1,0>:f    1.0:f               {Compacted,$7.dst}
        math.exp (8|M0)          r33.0<1>:f    r24.0<1;1,0>:f                   {@3,$9}
        add (8|M0)               r32.0<1>:f    r32.0<1;1,0>:f    1.0:f               {Compacted,$8.dst}
        math.exp (8|M0)          r34.0<1>:f    r25.0<1;1,0>:f                   {@3,$10}
        add (8|M0)               r33.0<1>:f    r33.0<1;1,0>:f    1.0:f               {Compacted,$9.dst}
        add (8|M0)               r34.0<1>:f    r34.0<1;1,0>:f    1.0:f               {Compacted,$10.dst}
        math.inv (8|M0)          r31.0<1>:f    r31.0<1;1,0>:f                   {@4,$11}
        math.inv (8|M0)          r32.0<1>:f    r32.0<1;1,0>:f                   {@3,$12}
// acc0..acc3 = g * rcp(1 + exp(-g)) = SiLU(g); then r7..r10 = SiLU(g) * up.
        mul (8|M0)               acc0.0<1>:f   r27.0<1;1,0>:f    r31.0<1;1,0>:f   {Compacted,$11.dst}
        math.inv (8|M0)          r33.0<1>:f    r33.0<1;1,0>:f                   {@3,$13}
        mul (8|M0)               acc1.0<1>:f   r28.0<1;1,0>:f    r32.0<1;1,0>:f   {Compacted,$12.dst}
        math.inv (8|M0)          r34.0<1>:f    r34.0<1;1,0>:f                   {@3,$14}
        mul (8|M0)               acc2.0<1>:f   r29.0<1;1,0>:f    r33.0<1;1,0>:f   {Compacted,$13.dst}
        mul (8|M0)               acc3.0<1>:f   r30.0<1;1,0>:f    r34.0<1;1,0>:f   {Compacted,$14.dst}
        mul (8|M0)               r7.0<1>:f     acc0.0<1;1,0>:f   r43.0<1;1,0>:f   {Compacted,$6.dst}
        mul (8|M0)               r8.0<1>:f     acc1.0<1;1,0>:f   r44.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r9.0<1>:f     acc2.0<1;1,0>:f   r45.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r10.0<1>:f    acc3.0<1;1,0>:f   r46.0<1;1,0>:f   {Compacted}
// send: store y[i], four dwords per lane from r7..r10.
        send.ugm (8|M0)          null     r48     r7:4    0x0            0x04003584           {A@1,$4} // wr:2+4, rd:0; store.ugm.d32x4.a64
// Back to the loop for lanes with more float4s.
(f0.1)  goto.b (8|M0)                        L1136                  L584                
// Exit: lanes rejoin and the thread ends.
L1136:
        join (8|M0)                          L1152                                
L1152:
(W)     mov (8|M0)               r127.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
// send: end of thread.
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
// Trailer after the thread ends: compiler marker words and illegal-instruction padding.
L1176:
(W)     mov (16|M0)              null<1>:ud    0x48E36401:ud                             
(W)     mov (16|M0)              null<1>:ud    0xC0AA619C:ud                             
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
