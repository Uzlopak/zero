// swiglu: y[i] = SiLU(gate[i]) * up[i] for i < step.tokens * n, SIMD8, a grid-stride loop (port of shaders/qwen35_swiglu.comp).
// Baseline from `ocloc compile -device arl-h -cl-intel-greater-than-4GB-buffer-required` (shaders/ze/swiglu.cl); hand-kept from here on.
// Tokens: {$n} send scoreboard (dst/src waits), {I@n}/{F@n}/{A@n} distance to the producing integer/float/any-pipe instruction.
//
// Kernel arguments (payload byte offsets from .ze_info): 24 gate*, 32 up*, 40 y*, 48 step*, 56 n, 64 global size xyz;
// bytes 0-11 global id offset, 12-23 local size. step = { position, tokens, epsilon, rope_base }; tokens is read here at run time.
// Registers (meanings inferred from use):
//   on entry  r0 thread header (r0.0 payload base, r0.1 group id x, r0.4 thread index); r1 inline payload, bytes 0-31
//   r4        saved inline payload: r4.0 global id offset x, r4.3 local size x, r4.6/r4.7 gate* lo/hi
//   r5, r6    cross-thread payload, bytes 32-95: r5.0/5.1 up*, r5.2/5.3 y*, r5.4/5.5 step*, r5.6 n, r6.0 global size x
//   r12       this lane's element index i;  r10 = live element count = step.tokens * n;  r3.1..r3.6 = gate*, up*, y* (lo, hi each)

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

// Wait for both payload reads, then fetch step.tokens (step* + 4) and form live = tokens * n.
(W)     mov (8|M0)               r2.0<1>:ud    r0.0<1;1,0>:ud                   {$0.dst}
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.allwr                           ($1,$2)                
// r3.0/r8 = 64-bit address of step[1]: low word with carry out in acc0, high word = step* hi + carry.
(W)     addc (1|M0)              r3.0<1>:ud    r5.4<0;1,0>:ud    0x4:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r8.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r8.1<2>:ud    r7.0<0;1,0>:ud    r5.5<0;1,0>:ud   {I@1}
// load step.tokens into r9
(W)     send.ugm (1|M0)          r9       r8      null:0  0x0            0x02108580           {A@1,$3} // wr:1+0, rd:1; load.ugm.d32x1t.a64
// r10 = tokens * n (mul/mach pair, only the low 32 bits are used)
(W)     mul (1|M0)               acc0.0<1>:d   r9.0<0;1,0>:d     r5.12<0;1,0>:uw  {Compacted,$3.dst}
(W)     mach (1|M0)              r10.0<1>:d    r9.0<0;1,0>:d     r5.6<0;1,0>:d    {Compacted}

// r11 = local size x * group id x (the group's first element)
(W)     mul (1|M0)               acc0.0<1>:d   r4.3<0;1,0>:d     r2.2<0;1,0>:uw  
(W)     mach (1|M0)              r11.0<1>:d    r4.3<0;1,0>:d     r2.1<0;1,0>:d   
// i = r11 + local id x (r1.0, eight uw lanes) + global id offset x (r4.0)
        add3 (8|M0)              r12.0<1>:d    r11.0<0;0>:d      r1.0<1;0>:uw      r4.0<0>:d        {I@1}
// lanes with i >= live skip the loop; if no lane is left, jump to the exit
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r12.0<1;1,0>:ud   r10.0<0;1,0>:ud  {I@1}
(~f0.0) goto (8|M0)                          L904                  L904                
// Copy the three buffer pointers (lo, hi) next to each other: r3.1/r3.2 gate*, r3.3/r3.4 up*, r3.5/r3.6 y*.
L472:
(W)     mov (1|M0)               r3.1<1>:d     r4.6<0;1,0>:d                   
(W)     mov (1|M0)               r3.2<1>:d     r4.7<0;1,0>:d                   
(W)     mov (1|M0)               r3.3<1>:d     r5.0<0;1,0>:d                   
(W)     mov (1|M0)               r3.4<1>:d     r5.1<0;1,0>:d                   
(W)     mov (1|M0)               r3.5<1>:d     r5.2<0;1,0>:d                   
(W)     mov (1|M0)               r3.6<1>:d     r5.3<0;1,0>:d                   
// Loop body, one element per lane, stride = global size x.
// r13 = i * 4 (byte offset), r16 = i >> 30 (its high word); then the 64-bit addresses of gate[i], up[i] and y[i]
// are base + offset with carry through acc0 (r17, r20, r28 as lo/hi pairs).
L568:
        shl (8|M0)               r13.0<1>:d    r12.0<1;1,0>:d    2:w               {Compacted}
        shr (8|M0)               r16.0<1>:ud   r12.0<1;1,0>:ud   30:w              
        addc (8|M0)              r14.0<1>:ud   r13.0<1;1,0>:ud   r3.1<0;1,0>:ud   {AccWrEn,Compacted,I@2}
// i += global size x (next element of this lane)
        add (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    r6.0<0;1,0>:d    {Compacted}
        mov (8|M0)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r19.0<1>:ud   r13.0<1;1,0>:ud   r3.3<0;1,0>:ud   {AccWrEn,Compacted}
        add3 (8|M0)              r17.1<2>:ud   r22.0<1;0>:ud     r16.0<1;0>:ud     r3.2<0>:ud       {I@2}
        mov (8|M0)               r17.0<2>:d    r14.0<1;1,0>:d                  
        mov (8|M0)               r23.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
// load gate[i] into r15 (64-bit flat address r17)
        send.ugm (8|M0)          r15      r17     null:0  0x0            0x04100580           {A@2,$5} // wr:2+0, rd:1; load.ugm.d32.a64
        add3 (8|M0)              r20.1<2>:ud   r23.0<1;0>:ud     r16.0<1;0>:ud     r3.4<0>:ud       {I@1}
        mov (8|M0)               r20.0<2>:d    r19.0<1;1,0>:d                  
        addc (8|M0)              r27.0<1>:ud   r13.0<1;1,0>:ud   r3.5<0;1,0>:ud   {AccWrEn,Compacted}
// load up[i] into r24
        send.ugm (8|M0)          r24      r20     null:0  0x0            0x04100580           {A@2,$6} // wr:2+0, rd:1; load.ugm.d32.a64
// f0.1 = (i < live) for the next iteration, evaluated early to overlap with the math
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r12.0<1;1,0>:ud   r10.0<0;1,0>:ud 
        mov (8|M0)               r30.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$4.src}
        add3 (8|M0)              r28.1<2>:ud   r30.0<1;0>:ud     r16.0<1;0>:ud     r3.6<0>:ud       {I@1}
        mov (8|M0)               r28.0<2>:d    r27.0<1;1,0>:d                  
// SiLU(g) = g * rcp(1 + exp(-g)), with exp(x) = exp2(x * log2 e) as the Vulkan compiler lowers it:
// r25 = g * -log2 e;  math.exp is the native exp2;  +1;  math.inv is the native reciprocal.
        mul (8|M0)               r25.0<1>:f    r15.0<1;1,0>:f    -1.442695e+00:f               {$5.dst}
        math.exp (8|M0)          r26.0<1>:f    r25.0<1;1,0>:f                   {@1,$7}
        add (8|M0)               r26.0<1>:f    r26.0<1;1,0>:f    1.0:f               {Compacted,$7.dst}
        math.inv (8|M0)          r26.0<1>:f    r26.0<1;1,0>:f                   {@1,$8}
// acc0 = g * rcp(1 + exp(-g)) = SiLU(g)
        mul (8|M0)               acc0.0<1>:f   r15.0<1;1,0>:f    r26.0<1;1,0>:f   {Compacted,$8.dst}
// r15 = SiLU(g) * up[i]
        mul (8|M0)               r15.0<1>:f    acc0.0<1;1,0>:f   r24.0<1;1,0>:f   {Compacted,$6.dst}
// store y[i]
        send.ugm (8|M0)          null     r28     r15:1   0x0            0x04000584           {A@1,$4} // wr:2+1, rd:0; store.ugm.d32.a64
// back to the loop for lanes with more elements
(f0.1)  goto.b (8|M0)                        L904                  L568                
// Exit: lanes rejoin and the thread ends.
L904:
        join (8|M0)                          L920                                
L920:
(W)     mov (8|M0)               r127.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
// Trailer after the thread ends: compiler marker words and illegal-instruction padding.
L944:
(W)     mov (16|M0)              null<1>:ud    0x6E96FD8:ud                             
(W)     mov (16|M0)              null<1>:ud    0x24DC401E:ud                             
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
