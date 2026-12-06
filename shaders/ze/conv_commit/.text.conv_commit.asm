// conv_commit: applies the first step.tokens inputs of a deferred conv run to the history [channel][3]
// (port of shaders/qwen35_conv_commit.comp; source shaders/ze/conv_commit.cl). Baseline from `ocloc compile -device arl-h
// -cl-intel-greater-than-4GB-buffer-required`; hand-kept from here on. Logical SIMD16 ((16|M0) = two 8-wide halves).
// Tokens: {$n} send scoreboard waits, {I@n}/{F@n}/{A@n} distance to the producing instruction.
//
// Arguments (payload, inferred from use): x* r4.? , history*, step* , channels r5.2 (= heads * 128).
// Per lane: c = group id x * 128 + local id x (r12); past = (history[3c], history[3c+1], history[3c+2]) in r26.. loaded as one 3-word access;
// loop t < step.tokens: past = (past.y, past.z, x[t * channels + c]); finally history[3c..3c+2] = past.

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
(W)     mov (8|M0)               r2.0<1>:ud    r0.0<1;1,0>:ud                   {$0.dst}
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$1.dst}
// c = group id * 128 + local id (r12); guard: lanes with c >= channels leave the kernel
(W)     shl (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     7:w               {Compacted,A@1}
        add3 (16|M0)             r12.0<1>:d    r3.0<0;0>:d       r1.0<1;0>:uw      r4.0<0>:d        {I@1}
        sync.nop                             null                             {Compacted,$2.dst}
        cmp (16|M0)   (lt)f0.0   null<1>:d     r12.0<1;1,0>:ud   r5.2<0;1,0>:ud   {I@1}
(~f0.0) goto (16|M0)                         L1144                  L1144                
// address of history[3c] = history* + 12*c (64-bit, in r22)
L368:
        mul (16|M0)              r14.0<1>:d    r12.0<1;1,0>:d    3:w               {Compacted}
        shl (16|M0)              r16.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted,I@1}
        addc (8|M0)              r18.0<1>:ud   r16.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn,Compacted,I@1}
        shr (16|M0)              r14.0<1>:ud   r14.0<1;1,0>:ud   30:w              
        mov (8|M0)               r20.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r19.0<1>:ud   r17.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn}
        add3 (8|M0)              r22.1<2>:ud   r20.0<1;0>:ud     r14.0<1;0>:ud     r4.7<0>:ud       {I@2}
        mov (8|M8)               r21.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r32.0<1>:ud   r5.0<0;1,0>:ud    0x4:ud              {AccWrEn}
        mov (8|M0)               r22.0<2>:d    r18.0<1;1,0>:d                  
(W)     mov (1|M0)               r33.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r34.0<2>:f    r32.0<0;1,0>:f                   {Compacted,I@3}
(W)     add (1|M0)               r34.1<2>:ud   r33.0<0;1,0>:ud   r5.1<0;1,0>:ud   {I@1}
        add3 (8|M8)              r24.1<2>:ud   r21.0<1;0>:ud     r15.0<1;0>:ud     r4.7<0>:ud      
// fetch step.tokens (step* + 4) into r35
(W)     send.ugm (1|M0)          r35      r34     null:0  0x0            0x02108580           {A@1,$3} // wr:1+0, rd:1; load.ugm.d32x1t.a64
        mov (8|M8)               r24.0<2>:d    r19.0<1;1,0>:d                  
// load history[3c .. 3c+2] (three consecutive words per lane)
        send.ugm (16|M0)         r26      r22     null:0  0x0            0x08602580           {A@1,$4} // wr:4+0, rd:6; load.ugm.d32x3.a64
(W)     cmp (16|M0)   (eq)f1.0   null<1>:d     r35.0<0;1,0>:d    0:w               {$3.dst}
        mov (16|M0)              r36.0<1>:f    r28.0<1;1,0>:f                   {Compacted,$4.dst}
        mov (16|M0)              r38.0<1>:f    r30.0<1;1,0>:f                   {Compacted}
(f1.0)  goto (16|M0)                         L1048                  L1048                
// tokens == 0: skip the loop
L632:
        mov (16|M0)              r40.0<1>:f    r36.0<1;1,0>:f                   {Compacted,F@2}
        mov (16|M0)              r36.0<1>:f    r38.0<1;1,0>:f                   {Compacted,F@2}
(W)     mov (1|M0)               r3.1<1>:d     r4.4<0;1,0>:d                   
(W)     mov (1|M0)               r3.2<1>:d     r4.5<0;1,0>:d                   
(W)     mov (1|M0)               r3.3<1>:d     0:w                              
// Token loop: x[t * channels + c] for t = 0..tokens-1; past shifts by one word each iteration
L696:
(W)     mul (1|M0)               acc0.0<1>:d   r3.3<0;1,0>:d     r5.4<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r42.0<1>:d    r3.3<0;1,0>:d     r5.2<0;1,0>:d   
(W)     add (1|M0)               r3.3<1>:d     r3.3<0;1,0>:d     1:w               {Compacted}
        add (16|M0)              r44.0<1>:d    r42.0<0;1,0>:d    r12.0<1;1,0>:d   {Compacted,I@2}
        shl (16|M0)              r46.0<1>:d    r44.0<1;1,0>:d    2:w               {Compacted,I@1}
        addc (8|M0)              r48.0<1>:ud   r46.0<1;1,0>:ud   r3.1<0;1,0>:ud   {AccWrEn,Compacted,I@1}
        shr (16|M0)              r44.0<1>:ud   r44.0<1;1,0>:ud   30:w              
        mov (8|M0)               r50.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r49.0<1>:ud   r47.0<1;1,0>:ud   r3.1<0;1,0>:ud   {AccWrEn}
        add3 (8|M0)              r52.1<2>:ud   r50.0<1;0>:ud     r44.0<1;0>:ud     r3.2<0>:ud       {I@2}
        mov (8|M8)               r51.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r52.0<2>:d    r48.0<1;1,0>:d                  
        add3 (8|M8)              r54.1<2>:ud   r51.0<1;0>:ud     r45.0<1;0>:ud     r3.2<0>:ud       {I@2}
        mov (8|M8)               r54.0<2>:d    r49.0<1;1,0>:d                  
(W)     cmp (16|M0)   (lt)f0.1   null<1>:d     r3.3<0;1,0>:ud    r35.0<0;1,0>:ud 
// load x[t * channels + c]
        send.ugm (16|M0)         r56      r52     null:0  0x0            0x08200580           {A@2,$5} // wr:4+0, rd:2; load.ugm.d32.a64
        mov (16|M0)              r58.0<1>:f    r40.0<1;1,0>:f                   {Compacted,F@2}
        mov (16|M0)              r60.0<1>:f    r56.0<1;1,0>:f                   {Compacted,$5.dst}
(~f0.1) goto (16|M0)                         L976                  L976                
L936:
        mov (16|M0)              r40.0<1>:ud   r36.0<1;1,0>:ud                  {A@2}
        mov (16|M0)              r36.0<1>:f    r56.0<1;1,0>:f                   {Compacted,I@1}
(W)     jmpi                                 L696                                
// loop exit / rejoin; the register shuffle that follows keeps `past` in its three registers
L976:
        join (16|M0)                         L1048                                
L992:
        mov (16|M0)              r8.0<1>:ud    r36.0<1;1,0>:ud                  {F@1}
        mov (16|M0)              r10.0<1>:ud   r60.0<1;1,0>:ud                 
        mov (16|M0)              r36.0<1>:f    r58.0<1;1,0>:f                   {Compacted,I@2}
        goto (16|M0)                         L1048                  L1104                
L1048:
        join (16|M0)                         L1104                                
L1064:
        mov (16|M0)              r8.0<1>:ud    r36.0<1;1,0>:ud                  {F@1}
        mov (16|M0)              r10.0<1>:ud   r38.0<1;1,0>:ud                 
        mov (16|M0)              r36.0<1>:f    r26.0<1;1,0>:f                   {Compacted,I@2}
L1104:
        join (16|M0)                         L1144                                
// store history[3c .. 3c+2] = past
L1120:
        mov (16|M0)              r6.0<1>:f     r36.0<1;1,0>:f                   {Compacted,F@1}
// store three words per lane
        send.ugm (16|M0)         null     r22     r6:6    0x0            0x08002584           {A@1,$6} // wr:4+6, rd:0; store.ugm.d32x3.a64
L1144:
        join (16|M0)                         L1160                                
// Exit: the thread ends.
L1160:
(W)     mov (8|M0)               r127.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
// Trailer after the thread ends: compiler marker words and illegal-instruction padding.
L1184:
(W)     mov (16|M0)              null<1>:ud    0xFB416438:ud                             
(W)     mov (16|M0)              null<1>:ud    0x4B35EEE9:ud                             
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
