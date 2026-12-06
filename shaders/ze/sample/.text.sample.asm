// sample: temperature and top-p token sampling (port of shaders/inkling_sample.comp; source shaders/ze/sample.cl). Native SIMD8, 128 work-items = 16 subgroups,
// one kernel for six passes selected by the `mode` argument (r5.3); the compiler lays the passes out as a chain of mode compares and branches.
// mode 0 init: peak = logits[argmax], reset lo/shift/below/cutoff. mode 1 histogram: each lane keeps a private 64-bin row in shared local memory (bins[lane*64 + bin] += mass),
// barrier, then lanes 0..63 sum their bin over the 128 rows into partial[group*64 + bin]. mode 2 narrow: sum bin totals over the chunks, barrier, lane 0 finds the bin
// where the cumulative mass reaches top_p * total and narrows lo/shift by 6 bits. mode 3 mass: per chunk, the mass of ids below the boundary and the count of ties at it,
// reduced across subgroups in the Vulkan order (subgroup 8 sum, then pairs), written to partial[2*group], partial[2*group+1]. mode 4 choose: lane 0 turns the draw into
// (chunk, tie quota, residual). mode 5 pick: the chosen chunk's 4096 distances go to shared memory, barrier, lane 0 walks them in id order subtracting masses from the residual.
// distance_bits: d = (peak - logit) * inverse_fraction * 2^exponent via frexp/ldexp on integer fields (the large run of integer shifts and masks); mass = exp2(-d * log2 e)
// on the math unit (math.exp). The long unrolled run of scalar math.exp (1|M0) blocks is the mode 5 walk. No contraction: the arithmetic matches Vulkan bit for bit.
// Tokens: {$n} send scoreboard waits, {I@n}/{F@n}/{A@n} distance to the producing instruction.
//
// Arguments (inferred from use): logits*, state*, partial*, params*, result*, vocab, mode.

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
(W)     mov (8|M0)               r19.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     mov (2|M0)               r2.0<1>:ud    r4.6<1;1,0>:ud                   {A@1}
(W)     mov (1|M0)               r4.7<1>:d     r4.2<0;1,0>:d                   
(W)     mov (1|M0)               r4.6<1>:d     r4.3<0;1,0>:d                   
        sync.nop                             null                             {Compacted,$1.dst}
(W)     addc (1|M0)              r3.0<1>:ud    r4.7<0;1,0>:ud    0x4:ud              {AccWrEn,I@2}
(W)     send.ugm (1|M0)          r16      r2      null:0  0x0            0x0210B580           {$3} // wr:1+0, rd:1; load.ugm.d32x4t.a64
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r20.0<2>:f    r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r20.1<2>:ud   r6.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
// test the pass number (mode, r5.3)
(W)     cmp (8|M0)    (lt)f1.1   null<1>:d     r5.3<0;1,0>:d     3:w               {$2.dst}
(W)     send.ugm (1|M0)          r15      r20     null:0  0x0            0x02108580           {A@1,$4} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     add (1|M0)               r3.1<1>:d     r5.2<0;1,0>:d     4095:w              
(W)     mov (1|M0)               r20.3<1>:d    r19.1<0;1,0>:d                   {$4.src}
        mov (8|M0)               r22.0<1>:d    r1.0<1;1,0>:uw                  
(W)     mov (1|M0)               r20.6<1>:f    qnan(0x3FFFFF):f                              
(W)     mov (1|M0)               r20.5<1>:f    0x7FFFFF:f                              
(W)     mov (1|M0)               r20.4<1>:f    0.5:f                               {Compacted}
(W)     shr (1|M0)               r20.2<1>:ud   r3.1<0;1,0>:ud    12:w               {I@3}
        sync.nop                             null                             {Compacted,$4.dst}
(W)     mov (1|M0)               r15.1<1>:f    r16.3<0;1,0>:f                   {$3.dst}
(W)     mov (2|M0)               r21.0<1>:f    r16.0<1;1,0>:f                   {Compacted}
(f1.1)  goto (8|M0)                          L24624                  L24624                
L608:
// test the pass number (mode, r5.3)
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r5.3<0;1,0>:d     3:w              
(f0.0)  goto (8|M0)                          L21136                  L21136                
L640:
// test the pass number (mode, r5.3)
(W)     cmp (8|M0)    (lt)f1.1   null<1>:d     r5.3<0;1,0>:d     5:w              
(f1.1)  goto (8|M0)                          L18864                  L18864                
L672:
// test the pass number (mode, r5.3)
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r5.3<0;1,0>:d     5:w              
(~f1.0) goto (8|M0)                          L18864                  L30672                
L704:
(W)     mov (2|M0)               r2.0<1>:ud    r4.2<1;1,0>:ud                  
(W)     send.ugm (1|M0)          r3       r2      null:0  0x0            0x02108580           {A@1,$5} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     cmp (8|M0)    (lt)f0.1   null<1>:d     r3.0<0;1,0>:d     0:w               {$5.dst}
(f0.1)  goto (8|M0)                          L18752                  L18752                
L768:
(W)     addc (1|M0)              r2.0<1>:ud    r4.7<0;1,0>:ud    0x18:ud              {AccWrEn}
        cmp (8|M0)    (lt)f0.0   null<1>:uw    r1.0<1;1,0>:uw    0x1000:uw             
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r2.0<0;1,0>:f                    {Compacted,I@3}
(W)     add (1|M0)               r6.1<2>:ud    r3.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(W)     send.ugm (1|M0)          r7       r6      null:0  0x0            0x02108580           {A@1,$6} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     shl (1|M0)               r5.4<1>:d     r7.0<0;1,0>:d     12:w               {Compacted,$6.dst}
(~f0.0) goto (8|M0)                          L2664                  L2664                
L872:
(W)     cmp (8|M0)    (gt)f1.0   null<1>:f     r15.0<0;1,0>:f    0.0:f              
(W)     mul (1|M0)               r15.2<1>:f    r15.0<0;1,0>:f    0.5:f               {Compacted}
(W)     add (1|M0)               r5.7<1>:d     r15.1<0;1,0>:d    1:w              
(W)     mov (1|M0)               r5.6<1>:d     r4.0<0;1,0>:d                   
(W)     mov (1|M0)               r5.5<1>:d     r4.1<0;1,0>:d                   
L944:
        or (8|M0)                r44.0<1>:d    r5.4<0;1,0>:d     r22.0<1;1,0>:d   {Compacted,I@5}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r44.0<1;1,0>:ud   r5.2<0;1,0>:ud   {I@1}
(f1.1)  goto (8|M0)                          L1016                  L1016                
L984:
        mov (8|M0)               r28.0<1>:d    2139095040:d                               {$7.src}
        goto (8|M0)                          L1016                  L2552                
L1016:
        join (8|M0)                          L2552                                
L1032:
        shl (8|M0)               r2.0<1>:d     r44.0<1;1,0>:d    2:w               {Compacted,$7.src}
        shr (8|M0)               r8.0<1>:ud    r44.0<1;1,0>:ud   30:w              
        addc (8|M0)              r3.0<1>:ud    r2.0<1;1,0>:ud    r5.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r10.1<2>:ud   r6.0<1;0>:ud      r8.0<1;0>:ud      r5.5<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r3.0<1;1,0>:d                   
        send.ugm (8|M0)          r30      r10     null:0  0x0            0x04100580           {A@1,$8} // wr:2+0, rd:1; load.ugm.d32.a64
        cmp (8|M0)    (eq)f0.1   null<1>:f     (abs)r30.0<1;1,0>:f  inf:f            {$8.dst}
(~f0.1) goto (8|M0)                          L1184                  L1184                
L1152:
        mov (8|M0)               r28.0<1>:d    2139095040:d                              
        goto (8|M0)                          L1184                  L2552                
L1184:
        join (8|M0)                          L2552                                
L1200:
        cmp (8|M0)    (eq)f0.0   null<1>:f     r30.0<1;1,0>:f    r15.0<0;1,0>:f   {Compacted}
(~f0.0) goto (8|M0)                          L1256                  L1256                
L1224:
        mov (8|M0)               r28.0<1>:d    0:w                              
        goto (8|M0)                          L1256                  L2552                
L1256:
        join (8|M0)                          L2552                                
L1272:
        cmp (8|M0)    (lt)f0.1   null<1>:f     r30.0<1;1,0>:f    0.0:f               {I@7}
(W)     mov (1|M0)               r2.0<1>:hf    0x1:hf                             
(f1.0)  sel (8|M0)               r6.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw              {F@1}
(f0.1)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        and (8|M0)    (ne)f0.1   null<1>:uw    r3.0<1;1,0>:uw    r6.0<1;1,0>:uw   {I@1}
(~f0.1) goto (8|M0)                          L1408                  L1408                
L1368:
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   r15.0<0;1,0>:f    -r30.0<1;1,0>:f  {Compacted}
        cmp (8|M0)    (ge)f1.1   null<1>:f     acc0.0<1;1,0>:f   1.7e+38:f              
(f1.1)  goto (8|M0)                          L1408                  L1464                
L1408:
        join (8|M0)                          L1464                                
L1424:
        add (8|M0)               r24.0<1>:f    r15.0<0;1,0>:f    -r30.0<1;1,0>:f  {Compacted}
        mov (8|M0)               r50.0<1>:d    r15.1<0;1,0>:d                  
        goto (8|M0)                          L1464                  L1520                
L1464:
        join (8|M0)                          L1520                                
L1480:
        mul (8|M0)               acc0.0<1>:f   r30.0<1;1,0>:f    0.5:f               {Compacted}
        mov (8|M0)               r50.0<1>:d    r5.7<0;1,0>:d                   
        add (8|M0)               r24.0<1>:f    r15.2<0;1,0>:f    -acc0.0<1;1,0>:f
L1520:
        join (8|M0)                          L2552                                
L1536:
        mov (8|M0)               r2.0<1>:f     (abs)r24.0<1;1,0>:f              {Compacted,F@1}
        cmp (8|M0)    (eq)f0.0   null<1>:f     (abs)r24.0<1;1,0>:f  inf:f            {Compacted}
        add (8|M0)               r3.0<1>:d     r2.0<1;1,0>:d     -2139095041:d               {F@2}
(~f0.0) cmp (8|M0)    (lt)f0.0   null<1>:ud    r3.0<1;1,0>:ud    0x80FFFFFF:ud              {A@1}
(f0.0)  goto (8|M0)                          L1736                  L1736                
L1600:
        bfn.0xF8 (8|M0)          r2.0<1>:ud    r24.0<1;0>:ud     r20.5<0;0>:ud     r20.4<0>:ud      // s0&s1|s2
        shr (8|M0)               r3.0<1>:ud    r24.0<1;1,0>:ud   23:w              
        cmp (8|M0)    (ne)f0.1   null<1>:f     r2.0<1;1,0>:f     1.0:f               {I@2}
        and (8|M0)               r34.0<1>:d    r24.0<1;1,0>:d    -2147483648:d              
        and (8|M0)               acc0.0<1>:d   r3.0<1;1,0>:d     255:w               {Compacted,I@2}
(f0.1)  sel (8|M0)               r8.0<1>:f     r2.0<1;1,0>:f     0.5:f              
        add (8|M0)               r45.0<1>:d    acc0.0<1;1,0>:d   -126:w              
        bfn.0xF8 (8|M0)          r34.0<1>:ud   r8.0<1;0>:ud      r20.6<0;0>:ud     r34.0<1>:ud      {A@1} // s0&s1|s2
        goto (8|M0)                          L1736                  L2072                
L1736:
        join (8|M0)                          L2072                                
L1752:
        cmp (8|M0)    (ne)f1.1   null<1>:f     (abs)r24.0<1;1,0>:f  inf:f           
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     (abs)r24.0<1;1,0>:f  (abs)r24.0<1;1,0>:f
(f1.1)  cmp (8|M0)    (ne)f1.1   null<1>:f     r24.0<1;1,0>:f    0.0:f              
(f1.1)  goto (8|M0)                          L1864                  L1864                
L1816:
        sel (8|M0)    (ne)f0.0   r34.0<1>:f    r24.0<1;1,0>:f    0.0:f               {I@4}
        mov (8|M0)               r45.0<1>:d    0:w                              
        goto (8|M0)                          L1864                  L2072                
L1864:
        join (8|M0)                          L2072                                
L1880:
        and (8|M0)               r2.0<1>:d     r24.0<1;1,0>:d    8388607:d              
        shr (8|M0)               r14.0<1>:ud   r24.0<1;1,0>:ud   23:w              
        lzd (8|M0)               r8.0<1>:ud    r2.0<1;1,0>:ud                   {I@2}
        and (8|M0)               r12.0<1>:d    r24.0<1;1,0>:d    -2147483648:d              
        add (8|M0)               acc0.0<1>:d   r8.0<1;1,0>:d     24:w               {Compacted,I@2}
        and (8|M0)               acc2.0<1>:d   r14.0<1;1,0>:d    255:w               {Compacted}
        and (8|M0)               acc0.0<1>:d   acc0.0<1;1,0>:d   31:w              
        add3 (8|M0)              r45.0<1>:d    acc2.0<1;0>:d     -r8.0<1;0>:d      -117:w              
        shl (8|M0)               r9.0<1>:d     r24.0<1;1,0>:d    acc0.0<1;1,0>:d 
        bfn.0xF8 (8|M0)          r3.0<1>:ud    r9.0<1;0>:ud      r20.5<0;0>:ud     r20.4<0>:ud      {I@1} // s0&s1|s2
        cmp (8|M0)    (ne)f0.0   null<1>:f     r3.0<1;1,0>:f     1.0:f               {I@1}
(f0.0)  sel (8|M0)               r6.0<1>:f     r3.0<1;1,0>:f     0.5:f              
        bfn.0xF8 (8|M0)          r34.0<1>:ud   r6.0<1;0>:ud      r20.6<0;0>:ud     r12.0<1>:ud      {F@1} // s0&s1|s2
L2072:
        join (8|M0)                          L2552                                
L2088:
        add (8|M0)               r41.0<1>:d    r45.0<1;1,0>:d    r50.0<1;1,0>:d   {Compacted}
        cmp (8|M0)    (gt)f1.1   null<1>:d     r41.0<1;1,0>:d    10:w               {I@1}
(~f1.1) goto (8|M0)                          L2160                  L2160                
L2128:
        mov (8|M0)               r28.0<1>:d    2139095040:d                              
        goto (8|M0)                          L2160                  L2552                
L2160:
        join (8|M0)                          L2552                                
L2176:
        cmp (8|M0)    (lt)f0.1   null<1>:d     r41.0<1;1,0>:d    -149:w              
(~f0.1) goto (8|M0)                          L2240                  L2240                
L2208:
        mov (8|M0)               r28.0<1>:d    0:w                              
        goto (8|M0)                          L2240                  L2552                
L2240:
        join (8|M0)                          L2552                                
L2256:
        cmp (8|M0)    (lt)f0.1   null<1>:d     r41.0<1;1,0>:d    -124:w              
(W)     mov (1|M0)               r3.2<1>:hf    7.390976e-06:hf                             
(W)     mov (1|M0)               r3.0<1>:f     0x1800000:f                               {Compacted}
        mul (8|M0)               acc0.0<1>:f   r34.0<1;1,0>:f    r21.0<0;1,0>:f   {Compacted}
(f0.1)  sel (8|M0)               r7.0<2>:b     r3.2<0;1,0>:w     0:w               {F@3}
(f0.1)  sel (8|M0)               acc1.0<1>:f   r3.0<0;1,0>:f     1.0:f               {F@2}
        add (8|M0)               r8.0<1>:d     r7.0<2;1,0>:ub    r41.0<1;1,0>:d   {I@1}
        cmp (8|M0)    (lt)f0.0   null<1>:d     r8.0<1;1,0>:d     -124:w               {Compacted,I@1}
        cmp (8|M0)    (gt)f1.1   null<1>:d     r8.0<1;1,0>:d     127:w              
(f0.0)  sel (8|M0)               r11.0<2>:b    r3.2<0;1,0>:w     0:w              
(f0.0)  sel (8|M0)               acc2.0<1>:f   r3.0<0;1,0>:f     1.0:f              
(~f1.1) sel (8|M0)               r12.0<1>:d    r11.0<2;1,0>:ub   -127:w               {I@1}
(~f1.1) sel (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   0x7F000000:f              
        add (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    r8.0<1;1,0>:d    {Compacted,I@1}
        shl (8|M0)               r13.0<1>:d    r12.0<1;1,0>:d    23:w               {Compacted,I@1}
        cmp (8|M0)    (lt)f0.0   null<1>:d     r12.0<1;1,0>:d    -124:w               {Compacted,F@2}
        cmp (8|M0)    (gt)f1.1   null<1>:d     r12.0<1;1,0>:d    127:w               {F@1}
        add (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    1065353216:d               {I@3}
(~f0.0) sel (8|M0)               r14.0<1>:f    r13.0<1;1,0>:f    0x1800000:f               {I@1}
(f1.1)  mov (8|M0)               r14.0<1>:f    0x7F000000:f                              
        mul (8|M0)               r14.0<1>:f    acc0.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted,F@1}
        mul (8|M0)               r14.0<1>:f    acc1.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted,F@1}
        mul (8|M0)               r28.0<1>:f    acc2.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted,F@1}
L2552:
        join (8|M0)                          L2664                                
L2568:
        shl (8|M0)               r2.0<1>:d     r22.0<1;1,0>:d    2:w               {Compacted,$7.src}
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r22.0<1;1,0>:ud   0xF80:uw             
        add (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     0x8180:uw              {I@2}
        send.slm (8|M0)          null     r2      r28:1   0x0            0x02000504           {A@1,$7} // wr:1+1, rd:0; store.slm.d32.a32
(~f0.1) goto (8|M0)                          L2664                  L2664                
L2640:
        add (8|M0)               r22.0<1>:d    r22.0<1;1,0>:d    128:w               {Compacted}
(W)     jmpi                                 L944                                
L2664:
        join (8|M0)                          L18752                                
L2680:
        sync.nop                             null                             {Compacted,$7.src}
(W)     send.slm (1|M0)          r2       r19     null:0  0x0            0x0210001F           {$9} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted}
(W)     mov (2|M0)               r3.10<1>:ub   r19.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$9.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$10} // wr:1+0, rd:0; signal barrier
// Workgroup barrier of one of the passes (histogram bins, narrow totals, mass partials or the pick distances are visible to all subgroups)
(W)     sync.bar                             null                            
        cmp (8|M0)    (eq)f0.0   null<1>:w     r1.0<1;1,0>:w     0:w              
(~f0.0) goto (8|M0)                          L18752                  L30672                
L2808:
(W)     cmp (8|M0)    (ge)f1.1   null<1>:f     r21.1<0;1,0>:f    1.0:f              
(~f1.1) goto (8|M0)                          L2872                  L2872                
L2840:
(W)     mov (1|M0)               r10.0<1>:d    2139095040:d                              
        goto (8|M0)                          L2872                  L2952                
L2872:
        join (8|M0)                          L2952                                
L2888:
(W)     addc (1|M0)              r2.0<1>:ud    r4.7<0;1,0>:ud    0x8:ud              {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$10.src}
(W)     mov (1|M0)               r6.0<2>:f     r2.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r3.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(W)     send.ugm (1|M0)          r10      r6      null:0  0x0            0x02108580           {A@1,$11} // wr:1+0, rd:1; load.ugm.d32x1t.a64
L2952:
        join (8|M0)                          L18752                                
L2968:
(W)     addc (1|M0)              r2.0<1>:ud    r4.7<0;1,0>:ud    0x1C:ud              {AccWrEn}
(W)     mov (2|M0)               r8.0<1>:ud    r4.2<1;1,0>:ud                  
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$10.src}
        sync.nop                             null                             {Compacted,$11.src}
(W)     mov (1|M0)               r6.0<2>:f     r2.0<0;1,0>:f                    {Compacted,I@3}
(W)     add (1|M0)               r6.1<2>:ud    r3.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(W)     send.ugm (1|M0)          r9       r8      null:0  0x0            0x02108580           {$12} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     send.ugm (1|M0)          r7       r6      null:0  0x0            0x02109580           {A@1,$13} // wr:1+0, rd:1; load.ugm.d32x2t.a64
(W)     mov (1|M0)               r16.7<1>:d    1:w                              
(W)     mov (1|M0)               r16.6<1>:d    2:w                              
(W)     mov (1|M0)               r16.5<1>:d    3:w                              
(W)     mov (1|M0)               r16.4<1>:d    4:w                              
(W)     mov (1|M0)               r15.7<1>:d    5:w                              
(W)     mov (1|M0)               r15.6<1>:d    6:w                              
(W)     mov (1|M0)               r15.5<1>:d    7:w                              
(W)     mov (1|M0)               r15.4<1>:d    8:w                              
(W)     mov (1|M0)               r15.3<1>:d    9:w                              
(W)     mov (1|M0)               r15.2<1>:d    10:w                              
(W)     mov (1|M0)               r10.7<1>:d    11:w                               {$11.dst}
(W)     mov (1|M0)               r10.6<1>:d    12:w                              
(W)     mov (1|M0)               r10.5<1>:d    13:w                              
(W)     mov (1|M0)               r10.4<1>:d    14:w                              
(W)     mov (1|M0)               r10.3<1>:d    15:w                              
(W)     mov (1|M0)               r10.2<1>:d    16:w                              
(W)     mov (1|M0)               r10.1<1>:d    17:w                              
(W)     mov (1|M0)               r9.7<1>:d     18:w                               {$12.dst}
(W)     mov (1|M0)               r9.6<1>:d     19:w                              
(W)     mov (1|M0)               r9.5<1>:d     20:w                              
(W)     mov (1|M0)               r9.4<1>:d     21:w                              
(W)     mov (1|M0)               r9.3<1>:d     22:w                              
(W)     mov (1|M0)               r9.2<1>:d     23:w                              
(W)     mov (1|M0)               r9.1<1>:d     24:w                              
(W)     mov (1|M0)               r8.7<1>:d     25:w                              
(W)     mov (1|M0)               r8.6<1>:d     26:w                              
(W)     mov (1|M0)               r8.3<1>:d     27:w                              
(W)     mov (1|M0)               r8.2<1>:d     28:w                              
(W)     mov (1|M0)               r5.7<1>:d     30:w                              
(W)     mov (1|M0)               r5.6<1>:d     31:w                              
(W)     mov (1|M0)               r5.5<1>:d     0:w                              
(W)     mov (1|M0)               r8.1<1>:d     29:w                              
(W)     mov (2|M0)               r8.4<1>:d     r7.0<1;1,0>:d                    {$13.dst}
L3600:
(W)     shl (1|M0)               r2.0<1>:d     r5.5<0;1,0>:d     2:w               {Compacted,I@3}
(W)     add (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     0x8180:uw              {I@1}
(W)     send.slm (1|M0)          r6       r3      null:0  0x0            0x02108500           {A@1,$14} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r6.0<0;1,0>:ud    0x7F800000:ud              {$14.dst}
(W&f0.0) cmp (8|M0)   (eq)f0.0   null<1>:d     r6.0<0;1,0>:d     r10.0<0;1,0>:d  
(W&f0.0) cmp (8|M0)   (ne)f0.0   null<1>:d     r8.4<0;1,0>:d     0:w              
(f0.0)  goto (8|M0)                          L3768                  L3768                
L3704:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r6.0<0;1,0>:ud    r10.0<0;1,0>:ud 
(f1.0)  goto (8|M0)                          L3768                  L3800                
L3736:
(W)     mov (1|M0)               r20.7<1>:f    r8.5<0;1,0>:f                   
        goto (8|M0)                          L3768                  L4040                
L3768:
        join (8|M0)                          L3800                                
L3784:
(W)     add (1|M0)               r8.4<1>:d     r8.4<0;1,0>:d     -1:w              
L3800:
        join (8|M0)                          L4040                                
L3816:
(W)     mul (1|M0)               r2.0<1>:f     r6.0<0;1,0>:f     -1.442695e+00:f              
// scalar mass: exp2(-d * log2 e) (lane 0's walk in pick/choose/narrow)
(W)     math.exp (1|M0)          r21.2<1>:f    r2.0<0;1,0>:f                    {@1,$15}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:f     r21.2<0;1,0>:f    0.0:f               {$15.dst}
(f0.1)  goto (8|M0)                          L3912                  L3912                
L3880:
(W)     mov (1|M0)               r20.7<1>:f    r8.5<0;1,0>:f                   
        goto (8|M0)                          L3912                  L4040                
L3912:
        join (8|M0)                          L4040                                
L3928:
(W)     cmp (8|M0)    (lt)f0.0   null<1>:f     r8.5<0;1,0>:f     r21.2<0;1,0>:f   {A@7}
(W)     or (1|M0)                r9.0<1>:d     r5.4<0;1,0>:d     r5.5<0;1,0>:d   
(~f0.0) goto (8|M0)                          L4008                  L4008                
L3976:
(W)     mov (1|M0)               r8.0<1>:d     r9.0<0;1,0>:d                    {I@2}
        goto (8|M0)                          L4008                  L18696                
L4008:
        join (8|M0)                          L4040                                
L4024:
(W)     add (1|M0)               r20.7<1>:f    r8.5<0;1,0>:f     -r21.2<0;1,0>:f 
L4040:
        join (8|M0)                          L18696                                
L4056:
(W)     or (1|M0)                r2.0<1>:d     r5.5<0;1,0>:d     1:w               {Compacted}
(W)     shl (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     add (1|M0)               r6.0<1>:d     r3.0<0;1,0>:d     0x8180:uw              {I@1}
(W)     send.slm (1|M0)          r3       r6      null:0  0x0            0x02108500           {A@1,$0} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r3.0<0;1,0>:ud    0x7F800000:ud              {$0.dst}
(W&f1.1) cmp (8|M0)   (eq)f1.1   null<1>:d     r3.0<0;1,0>:d     r10.0<0;1,0>:d  
(W&f1.1) cmp (8|M0)   (ne)f1.1   null<1>:d     r8.4<0;1,0>:d     0:w              
(f1.1)  goto (8|M0)                          L4232                  L4232                
L4168:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r3.0<0;1,0>:ud    r10.0<0;1,0>:ud 
(f1.1)  goto (8|M0)                          L4232                  L4264                
L4200:
(W)     mov (1|M0)               r21.2<1>:f    r20.7<0;1,0>:f                   {F@1}
        goto (8|M0)                          L4232                  L4504                
L4232:
        join (8|M0)                          L4264                                
L4248:
(W)     add (1|M0)               r8.4<1>:d     r8.4<0;1,0>:d     -1:w              
L4264:
        join (8|M0)                          L4504                                
L4280:
(W)     mul (1|M0)               r2.0<1>:f     r3.0<0;1,0>:f     -1.442695e+00:f              
// scalar mass: exp2(-d * log2 e) (lane 0's walk in pick/choose/narrow)
(W)     math.exp (1|M0)          r21.3<1>:f    r2.0<0;1,0>:f                    {@1,$1}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:f     r21.3<0;1,0>:f    0.0:f               {$1.dst}
(f1.0)  goto (8|M0)                          L4376                  L4376                
L4344:
(W)     mov (1|M0)               r21.2<1>:f    r20.7<0;1,0>:f                  
        goto (8|M0)                          L4376                  L4504                
L4376:
        join (8|M0)                          L4504                                
L4392:
(W)     cmp (8|M0)    (lt)f0.1   null<1>:f     r20.7<0;1,0>:f    r21.3<0;1,0>:f  
(W)     bfn.0xFE (1|M0)          r9.0<1>:ud    r5.5<0;0>:ud      r16.7<0;0>:ud     r5.4<0>:ud       // s0|s1|s2
(~f0.1) goto (8|M0)                          L4472                  L4472                
L4440:
(W)     mov (1|M0)               r8.0<1>:d     r9.0<0;1,0>:d                    {I@2}
        goto (8|M0)                          L4472                  L18696                
L4472:
        join (8|M0)                          L4504                                
L4488:
(W)     add (1|M0)               r21.2<1>:f    r20.7<0;1,0>:f    -r21.3<0;1,0>:f 
L4504:
        join (8|M0)                          L18696                                
L4520:
(W)     or (1|M0)                r2.0<1>:d     r5.5<0;1,0>:d     2:w               {Compacted}
(W)     shl (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     add (1|M0)               r6.0<1>:d     r3.0<0;1,0>:d     0x8180:uw              {I@1}
(W)     send.slm (1|M0)          r3       r6      null:0  0x0            0x02108500           {A@1,$2} // wr:1+0, rd:1; load.slm.d32x1t.a32
        sync.nop                             null                             {Compacted,$2.dst}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r3.0<0;1,0>:ud    0x7F800000:ud              {F@4}
(W&f1.0) cmp (8|M0)   (eq)f1.0   null<1>:d     r3.0<0;1,0>:d     r10.0<0;1,0>:d  
(W&f1.0) cmp (8|M0)   (ne)f1.0   null<1>:d     r8.4<0;1,0>:d     0:w              
(f1.0)  goto (8|M0)                          L4704                  L4704                
L4640:
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r3.0<0;1,0>:ud    r10.0<0;1,0>:ud 
(f0.0)  goto (8|M0)                          L4704                  L4736                
L4672:
(W)     mov (1|M0)               r20.7<1>:f    r21.2<0;1,0>:f                   {F@1}
        goto (8|M0)                          L4704                  L4976                
L4704:
        join (8|M0)                          L4736                                
L4720:
(W)     add (1|M0)               r8.4<1>:d     r8.4<0;1,0>:d     -1:w              
L4736:
        join (8|M0)                          L4976                                
L4752:
(W)     mul (1|M0)               r2.0<1>:f     r3.0<0;1,0>:f     -1.442695e+00:f              
// scalar mass: exp2(-d * log2 e) (lane 0's walk in pick/choose/narrow)
(W)     math.exp (1|M0)          r21.3<1>:f    r2.0<0;1,0>:f                    {@1,$3}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:f     r21.3<0;1,0>:f    0.0:f               {$3.dst}
(f1.1)  goto (8|M0)                          L4848                  L4848                
L4816:
(W)     mov (1|M0)               r20.7<1>:f    r21.2<0;1,0>:f                  
        goto (8|M0)                          L4848                  L4976                
L4848:
        join (8|M0)                          L4976                                
L4864:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:f     r21.2<0;1,0>:f    r21.3<0;1,0>:f   {A@7}
(W)     bfn.0xFE (1|M0)          r9.0<1>:ud    r5.5<0;0>:ud      r16.6<0;0>:ud     r5.4<0>:ud       // s0|s1|s2
(~f1.0) goto (8|M0)                          L4944                  L4944                
L4912:
(W)     mov (1|M0)               r8.0<1>:d     r9.0<0;1,0>:d                    {I@2}
        goto (8|M0)                          L4944                  L18696                
L4944:
        join (8|M0)                          L4976                                
L4960:
(W)     add (1|M0)               r20.7<1>:f    r21.2<0;1,0>:f    -r21.3<0;1,0>:f 
L4976:
        join (8|M0)                          L18696                                
L4992:
(W)     or (1|M0)                r2.0<1>:d     r5.5<0;1,0>:d     3:w               {Compacted}
(W)     shl (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     add (1|M0)               r6.0<1>:d     r3.0<0;1,0>:d     0x8180:uw              {I@1}
(W)     send.slm (1|M0)          r3       r6      null:0  0x0            0x02108500           {A@1,$4} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r3.0<0;1,0>:ud    0x7F800000:ud              {$4.dst}
(W&f0.1) cmp (8|M0)   (eq)f0.1   null<1>:d     r3.0<0;1,0>:d     r10.0<0;1,0>:d  
(W&f0.1) cmp (8|M0)   (ne)f0.1   null<1>:d     r8.4<0;1,0>:d     0:w              
(f0.1)  goto (8|M0)                          L5168                  L5168                
L5104:
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r3.0<0;1,0>:ud    r10.0<0;1,0>:ud 
(f0.1)  goto (8|M0)                          L5168                  L5200                
L5136:
(W)     mov (1|M0)               r21.2<1>:f    r20.7<0;1,0>:f                   {F@1}
        goto (8|M0)                          L5168                  L5440                
L5168:
        join (8|M0)                          L5200                                
L5184:
(W)     add (1|M0)               r8.4<1>:d     r8.4<0;1,0>:d     -1:w              
L5200:
        join (8|M0)                          L5440                                
L5216:
(W)     mul (1|M0)               r2.0<1>:f     r3.0<0;1,0>:f     -1.442695e+00:f              
// scalar mass: exp2(-d * log2 e) (lane 0's walk in pick/choose/narrow)
(W)     math.exp (1|M0)          r21.3<1>:f    r2.0<0;1,0>:f                    {@1,$5}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:f     r21.3<0;1,0>:f    0.0:f               {$5.dst}
(f0.0)  goto (8|M0)                          L5312                  L5312                
L5280:
(W)     mov (1|M0)               r21.2<1>:f    r20.7<0;1,0>:f                  
        goto (8|M0)                          L5312                  L5440                
L5312:
        join (8|M0)                          L5440                                
L5328:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:f     r20.7<0;1,0>:f    r21.3<0;1,0>:f  
(W)     bfn.0xFE (1|M0)          r9.0<1>:ud    r5.5<0;0>:ud      r16.5<0;0>:ud     r5.4<0>:ud       // s0|s1|s2
(~f1.1) goto (8|M0)                          L5408                  L5408                
L5376:
(W)     mov (1|M0)               r8.0<1>:d     r9.0<0;1,0>:d                    {I@2}
        goto (8|M0)                          L5408                  L18696                
L5408:
        join (8|M0)                          L5440                                
L5424:
(W)     add (1|M0)               r21.2<1>:f    r20.7<0;1,0>:f    -r21.3<0;1,0>:f 
L5440:
        join (8|M0)                          L18696                                
L5456:
(W)     or (1|M0)                r2.0<1>:d     r5.5<0;1,0>:d     4:w               {Compacted}
(W)     shl (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     add (1|M0)               r6.0<1>:d     r3.0<0;1,0>:d     0x8180:uw              {I@1}
(W)     send.slm (1|M0)          r3       r6      null:0  0x0            0x02108500           {A@1,$6} // wr:1+0, rd:1; load.slm.d32x1t.a32
        sync.nop                             null                             {Compacted,$6.dst}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r3.0<0;1,0>:ud    0x7F800000:ud              {F@4}
(W&f0.0) cmp (8|M0)   (eq)f0.0   null<1>:d     r3.0<0;1,0>:d     r10.0<0;1,0>:d  
(W&f0.0) cmp (8|M0)   (ne)f0.0   null<1>:d     r8.4<0;1,0>:d     0:w              
(f0.0)  goto (8|M0)                          L5640                  L5640                
L5576:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r3.0<0;1,0>:ud    r10.0<0;1,0>:ud 
(f1.0)  goto (8|M0)                          L5640                  L5672                
L5608:
(W)     mov (1|M0)               r20.7<1>:f    r21.2<0;1,0>:f                   {F@1}
        goto (8|M0)                          L5640                  L5912                
L5640:
        join (8|M0)                          L5672                                
L5656:
(W)     add (1|M0)               r8.4<1>:d     r8.4<0;1,0>:d     -1:w              
L5672:
        join (8|M0)                          L5912                                
L5688:
(W)     mul (1|M0)               r2.0<1>:f     r3.0<0;1,0>:f     -1.442695e+00:f              
// scalar mass: exp2(-d * log2 e) (lane 0's walk in pick/choose/narrow)
(W)     math.exp (1|M0)          r21.3<1>:f    r2.0<0;1,0>:f                    {@1,$8}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:f     r21.3<0;1,0>:f    0.0:f               {$8.dst}
(f0.1)  goto (8|M0)                          L5784                  L5784                
L5752:
(W)     mov (1|M0)               r20.7<1>:f    r21.2<0;1,0>:f                  
        goto (8|M0)                          L5784                  L5912                
L5784:
        join (8|M0)                          L5912                                
L5800:
(W)     cmp (8|M0)    (lt)f0.0   null<1>:f     r21.2<0;1,0>:f    r21.3<0;1,0>:f   {A@7}
(W)     bfn.0xFE (1|M0)          r9.0<1>:ud    r5.5<0;0>:ud      r16.4<0;0>:ud     r5.4<0>:ud       // s0|s1|s2
(~f0.0) goto (8|M0)                          L5880                  L5880                
L5848:
(W)     mov (1|M0)               r8.0<1>:d     r9.0<0;1,0>:d                    {I@2}
        goto (8|M0)                          L5880                  L18696                
L5880:
        join (8|M0)                          L5912                                
L5896:
(W)     add (1|M0)               r20.7<1>:f    r21.2<0;1,0>:f    -r21.3<0;1,0>:f 
L5912:
        join (8|M0)                          L18696                                
L5928:
(W)     or (1|M0)                r2.0<1>:d     r5.5<0;1,0>:d     5:w               {Compacted}
(W)     shl (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     add (1|M0)               r6.0<1>:d     r3.0<0;1,0>:d     0x8180:uw              {I@1}
(W)     send.slm (1|M0)          r3       r6      null:0  0x0            0x02108500           {A@1,$9} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r3.0<0;1,0>:ud    0x7F800000:ud              {$9.dst}
(W&f1.1) cmp (8|M0)   (eq)f1.1   null<1>:d     r3.0<0;1,0>:d     r10.0<0;1,0>:d  
(W&f1.1) cmp (8|M0)   (ne)f1.1   null<1>:d     r8.4<0;1,0>:d     0:w              
(f1.1)  goto (8|M0)                          L6104                  L6104                
L6040:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r3.0<0;1,0>:ud    r10.0<0;1,0>:ud 
(f1.1)  goto (8|M0)                          L6104                  L6136                
L6072:
(W)     mov (1|M0)               r21.2<1>:f    r20.7<0;1,0>:f                   {F@1}
        goto (8|M0)                          L6104                  L6376                
L6104:
        join (8|M0)                          L6136                                
L6120:
(W)     add (1|M0)               r8.4<1>:d     r8.4<0;1,0>:d     -1:w              
L6136:
        join (8|M0)                          L6376                                
L6152:
(W)     mul (1|M0)               r2.0<1>:f     r3.0<0;1,0>:f     -1.442695e+00:f              
// scalar mass: exp2(-d * log2 e) (lane 0's walk in pick/choose/narrow)
(W)     math.exp (1|M0)          r21.3<1>:f    r2.0<0;1,0>:f                    {@1,$12}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:f     r21.3<0;1,0>:f    0.0:f               {$12.dst}
(f1.0)  goto (8|M0)                          L6248                  L6248                
L6216:
(W)     mov (1|M0)               r21.2<1>:f    r20.7<0;1,0>:f                  
        goto (8|M0)                          L6248                  L6376                
L6248:
        join (8|M0)                          L6376                                
L6264:
(W)     cmp (8|M0)    (lt)f0.1   null<1>:f     r20.7<0;1,0>:f    r21.3<0;1,0>:f  
(W)     bfn.0xFE (1|M0)          r9.0<1>:ud    r5.5<0;0>:ud      r15.7<0;0>:ud     r5.4<0>:ud       // s0|s1|s2
(~f0.1) goto (8|M0)                          L6344                  L6344                
L6312:
(W)     mov (1|M0)               r8.0<1>:d     r9.0<0;1,0>:d                    {I@2}
        goto (8|M0)                          L6344                  L18696                
L6344:
        join (8|M0)                          L6376                                
L6360:
(W)     add (1|M0)               r21.2<1>:f    r20.7<0;1,0>:f    -r21.3<0;1,0>:f 
L6376:
        join (8|M0)                          L18696                                
L6392:
(W)     or (1|M0)                r2.0<1>:d     r5.5<0;1,0>:d     6:w               {Compacted}
(W)     shl (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     add (1|M0)               r6.0<1>:d     r3.0<0;1,0>:d     0x8180:uw              {I@1}
(W)     send.slm (1|M0)          r3       r6      null:0  0x0            0x02108500           {A@1,$13} // wr:1+0, rd:1; load.slm.d32x1t.a32
        sync.nop                             null                             {Compacted,$13.dst}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r3.0<0;1,0>:ud    0x7F800000:ud              {F@4}
(W&f1.0) cmp (8|M0)   (eq)f1.0   null<1>:d     r3.0<0;1,0>:d     r10.0<0;1,0>:d  
(W&f1.0) cmp (8|M0)   (ne)f1.0   null<1>:d     r8.4<0;1,0>:d     0:w              
(f1.0)  goto (8|M0)                          L6576                  L6576                
L6512:
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r3.0<0;1,0>:ud    r10.0<0;1,0>:ud 
(f0.0)  goto (8|M0)                          L6576                  L6608                
L6544:
(W)     mov (1|M0)               r20.7<1>:f    r21.2<0;1,0>:f                   {F@1}
        goto (8|M0)                          L6576                  L6848                
L6576:
        join (8|M0)                          L6608                                
L6592:
(W)     add (1|M0)               r8.4<1>:d     r8.4<0;1,0>:d     -1:w              
L6608:
        join (8|M0)                          L6848                                
L6624:
(W)     mul (1|M0)               r2.0<1>:f     r3.0<0;1,0>:f     -1.442695e+00:f              
// scalar mass: exp2(-d * log2 e) (lane 0's walk in pick/choose/narrow)
(W)     math.exp (1|M0)          r21.3<1>:f    r2.0<0;1,0>:f                    {@1,$14}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:f     r21.3<0;1,0>:f    0.0:f               {$14.dst}
(f1.1)  goto (8|M0)                          L6720                  L6720                
L6688:
(W)     mov (1|M0)               r20.7<1>:f    r21.2<0;1,0>:f                  
        goto (8|M0)                          L6720                  L6848                
L6720:
        join (8|M0)                          L6848                                
L6736:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:f     r21.2<0;1,0>:f    r21.3<0;1,0>:f   {A@7}
(W)     bfn.0xFE (1|M0)          r9.0<1>:ud    r5.5<0;0>:ud      r15.6<0;0>:ud     r5.4<0>:ud       // s0|s1|s2
(~f1.0) goto (8|M0)                          L6816                  L6816                
L6784:
(W)     mov (1|M0)               r8.0<1>:d     r9.0<0;1,0>:d                    {I@2}
        goto (8|M0)                          L6816                  L18696                
L6816:
        join (8|M0)                          L6848                                
L6832:
(W)     add (1|M0)               r20.7<1>:f    r21.2<0;1,0>:f    -r21.3<0;1,0>:f 
L6848:
        join (8|M0)                          L18696                                
L6864:
(W)     or (1|M0)                r2.0<1>:d     r5.5<0;1,0>:d     7:w               {Compacted}
(W)     shl (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     add (1|M0)               r6.0<1>:d     r3.0<0;1,0>:d     0x8180:uw              {I@1}
(W)     send.slm (1|M0)          r3       r6      null:0  0x0            0x02108500           {A@1,$15} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r3.0<0;1,0>:ud    0x7F800000:ud              {$15.dst}
(W&f0.1) cmp (8|M0)   (eq)f0.1   null<1>:d     r3.0<0;1,0>:d     r10.0<0;1,0>:d  
(W&f0.1) cmp (8|M0)   (ne)f0.1   null<1>:d     r8.4<0;1,0>:d     0:w              
(f0.1)  goto (8|M0)                          L7040                  L7040                
L6976:
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r3.0<0;1,0>:ud    r10.0<0;1,0>:ud 
(f0.1)  goto (8|M0)                          L7040                  L7072                
L7008:
(W)     mov (1|M0)               r21.2<1>:f    r20.7<0;1,0>:f                   {F@1}
        goto (8|M0)                          L7040                  L7312                
L7040:
        join (8|M0)                          L7072                                
L7056:
(W)     add (1|M0)               r8.4<1>:d     r8.4<0;1,0>:d     -1:w              
L7072:
        join (8|M0)                          L7312                                
L7088:
(W)     mul (1|M0)               r2.0<1>:f     r3.0<0;1,0>:f     -1.442695e+00:f              
// scalar mass: exp2(-d * log2 e) (lane 0's walk in pick/choose/narrow)
(W)     math.exp (1|M0)          r21.3<1>:f    r2.0<0;1,0>:f                    {@1,$0}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:f     r21.3<0;1,0>:f    0.0:f               {$0.dst}
(f0.0)  goto (8|M0)                          L7184                  L7184                
L7152:
(W)     mov (1|M0)               r21.2<1>:f    r20.7<0;1,0>:f                  
        goto (8|M0)                          L7184                  L7312                
L7184:
        join (8|M0)                          L7312                                
L7200:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:f     r20.7<0;1,0>:f    r21.3<0;1,0>:f  
(W)     bfn.0xFE (1|M0)          r9.0<1>:ud    r5.5<0;0>:ud      r15.5<0;0>:ud     r5.4<0>:ud       // s0|s1|s2
(~f1.1) goto (8|M0)                          L7280                  L7280                
L7248:
(W)     mov (1|M0)               r8.0<1>:d     r9.0<0;1,0>:d                    {I@2}
        goto (8|M0)                          L7280                  L18696                
L7280:
        join (8|M0)                          L7312                                
L7296:
(W)     add (1|M0)               r21.2<1>:f    r20.7<0;1,0>:f    -r21.3<0;1,0>:f 
L7312:
        join (8|M0)                          L18696                                
L7328:
(W)     or (1|M0)                r2.0<1>:d     r5.5<0;1,0>:d     8:w               {Compacted}
(W)     shl (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     add (1|M0)               r6.0<1>:d     r3.0<0;1,0>:d     0x8180:uw              {I@1}
(W)     send.slm (1|M0)          r3       r6      null:0  0x0            0x02108500           {A@1,$1} // wr:1+0, rd:1; load.slm.d32x1t.a32
        sync.nop                             null                             {Compacted,$1.dst}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r3.0<0;1,0>:ud    0x7F800000:ud              {F@4}
(W&f0.0) cmp (8|M0)   (eq)f0.0   null<1>:d     r3.0<0;1,0>:d     r10.0<0;1,0>:d  
(W&f0.0) cmp (8|M0)   (ne)f0.0   null<1>:d     r8.4<0;1,0>:d     0:w              
(f0.0)  goto (8|M0)                          L7512                  L7512                
L7448:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r3.0<0;1,0>:ud    r10.0<0;1,0>:ud 
(f1.0)  goto (8|M0)                          L7512                  L7544                
L7480:
(W)     mov (1|M0)               r20.7<1>:f    r21.2<0;1,0>:f                   {F@1}
        goto (8|M0)                          L7512                  L7784                
L7512:
        join (8|M0)                          L7544                                
L7528:
(W)     add (1|M0)               r8.4<1>:d     r8.4<0;1,0>:d     -1:w              
L7544:
        join (8|M0)                          L7784                                
L7560:
(W)     mul (1|M0)               r2.0<1>:f     r3.0<0;1,0>:f     -1.442695e+00:f              
// scalar mass: exp2(-d * log2 e) (lane 0's walk in pick/choose/narrow)
(W)     math.exp (1|M0)          r21.3<1>:f    r2.0<0;1,0>:f                    {@1,$2}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:f     r21.3<0;1,0>:f    0.0:f               {$2.dst}
(f0.1)  goto (8|M0)                          L7656                  L7656                
L7624:
(W)     mov (1|M0)               r20.7<1>:f    r21.2<0;1,0>:f                  
        goto (8|M0)                          L7656                  L7784                
L7656:
        join (8|M0)                          L7784                                
L7672:
(W)     cmp (8|M0)    (lt)f0.0   null<1>:f     r21.2<0;1,0>:f    r21.3<0;1,0>:f   {A@7}
(W)     bfn.0xFE (1|M0)          r9.0<1>:ud    r5.5<0;0>:ud      r15.4<0;0>:ud     r5.4<0>:ud       // s0|s1|s2
(~f0.0) goto (8|M0)                          L7752                  L7752                
L7720:
(W)     mov (1|M0)               r8.0<1>:d     r9.0<0;1,0>:d                    {I@2}
        goto (8|M0)                          L7752                  L18696                
L7752:
        join (8|M0)                          L7784                                
L7768:
(W)     add (1|M0)               r20.7<1>:f    r21.2<0;1,0>:f    -r21.3<0;1,0>:f 
L7784:
        join (8|M0)                          L18696                                
L7800:
(W)     or (1|M0)                r2.0<1>:d     r5.5<0;1,0>:d     9:w               {Compacted}
(W)     shl (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     add (1|M0)               r6.0<1>:d     r3.0<0;1,0>:d     0x8180:uw              {I@1}
(W)     send.slm (1|M0)          r3       r6      null:0  0x0            0x02108500           {A@1,$3} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r3.0<0;1,0>:ud    0x7F800000:ud              {$3.dst}
(W&f1.1) cmp (8|M0)   (eq)f1.1   null<1>:d     r3.0<0;1,0>:d     r10.0<0;1,0>:d  
(W&f1.1) cmp (8|M0)   (ne)f1.1   null<1>:d     r8.4<0;1,0>:d     0:w              
(f1.1)  goto (8|M0)                          L7976                  L7976                
L7912:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r3.0<0;1,0>:ud    r10.0<0;1,0>:ud 
(f1.1)  goto (8|M0)                          L7976                  L8008                
L7944:
(W)     mov (1|M0)               r21.2<1>:f    r20.7<0;1,0>:f                   {F@1}
        goto (8|M0)                          L7976                  L8248                
L7976:
        join (8|M0)                          L8008                                
L7992:
(W)     add (1|M0)               r8.4<1>:d     r8.4<0;1,0>:d     -1:w              
L8008:
        join (8|M0)                          L8248                                
L8024:
(W)     mul (1|M0)               r2.0<1>:f     r3.0<0;1,0>:f     -1.442695e+00:f              
// scalar mass: exp2(-d * log2 e) (lane 0's walk in pick/choose/narrow)
(W)     math.exp (1|M0)          r21.3<1>:f    r2.0<0;1,0>:f                    {@1,$4}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:f     r21.3<0;1,0>:f    0.0:f               {$4.dst}
(f1.0)  goto (8|M0)                          L8120                  L8120                
L8088:
(W)     mov (1|M0)               r21.2<1>:f    r20.7<0;1,0>:f                  
        goto (8|M0)                          L8120                  L8248                
L8120:
        join (8|M0)                          L8248                                
L8136:
(W)     cmp (8|M0)    (lt)f0.1   null<1>:f     r20.7<0;1,0>:f    r21.3<0;1,0>:f  
(W)     bfn.0xFE (1|M0)          r9.0<1>:ud    r5.5<0;0>:ud      r15.3<0;0>:ud     r5.4<0>:ud       // s0|s1|s2
(~f0.1) goto (8|M0)                          L8216                  L8216                
L8184:
(W)     mov (1|M0)               r8.0<1>:d     r9.0<0;1,0>:d                    {I@2}
        goto (8|M0)                          L8216                  L18696                
L8216:
        join (8|M0)                          L8248                                
L8232:
(W)     add (1|M0)               r21.2<1>:f    r20.7<0;1,0>:f    -r21.3<0;1,0>:f 
L8248:
        join (8|M0)                          L18696                                
L8264:
(W)     or (1|M0)                r2.0<1>:d     r5.5<0;1,0>:d     10:w               {Compacted}
(W)     shl (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     add (1|M0)               r6.0<1>:d     r3.0<0;1,0>:d     0x8180:uw              {I@1}
(W)     send.slm (1|M0)          r3       r6      null:0  0x0            0x02108500           {A@1,$5} // wr:1+0, rd:1; load.slm.d32x1t.a32
        sync.nop                             null                             {Compacted,$5.dst}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r3.0<0;1,0>:ud    0x7F800000:ud              {F@4}
(W&f1.0) cmp (8|M0)   (eq)f1.0   null<1>:d     r3.0<0;1,0>:d     r10.0<0;1,0>:d  
(W&f1.0) cmp (8|M0)   (ne)f1.0   null<1>:d     r8.4<0;1,0>:d     0:w              
(f1.0)  goto (8|M0)                          L8448                  L8448                
L8384:
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r3.0<0;1,0>:ud    r10.0<0;1,0>:ud 
(f0.0)  goto (8|M0)                          L8448                  L8480                
L8416:
(W)     mov (1|M0)               r20.7<1>:f    r21.2<0;1,0>:f                   {F@1}
        goto (8|M0)                          L8448                  L8720                
L8448:
        join (8|M0)                          L8480                                
L8464:
(W)     add (1|M0)               r8.4<1>:d     r8.4<0;1,0>:d     -1:w              
L8480:
        join (8|M0)                          L8720                                
L8496:
(W)     mul (1|M0)               r2.0<1>:f     r3.0<0;1,0>:f     -1.442695e+00:f              
// scalar mass: exp2(-d * log2 e) (lane 0's walk in pick/choose/narrow)
(W)     math.exp (1|M0)          r21.3<1>:f    r2.0<0;1,0>:f                    {@1,$6}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:f     r21.3<0;1,0>:f    0.0:f               {$6.dst}
(f1.1)  goto (8|M0)                          L8592                  L8592                
L8560:
(W)     mov (1|M0)               r20.7<1>:f    r21.2<0;1,0>:f                  
        goto (8|M0)                          L8592                  L8720                
L8592:
        join (8|M0)                          L8720                                
L8608:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:f     r21.2<0;1,0>:f    r21.3<0;1,0>:f   {A@7}
(W)     bfn.0xFE (1|M0)          r9.0<1>:ud    r5.5<0;0>:ud      r15.2<0;0>:ud     r5.4<0>:ud       // s0|s1|s2
(~f1.0) goto (8|M0)                          L8688                  L8688                
L8656:
(W)     mov (1|M0)               r8.0<1>:d     r9.0<0;1,0>:d                    {I@2}
        goto (8|M0)                          L8688                  L18696                
L8688:
        join (8|M0)                          L8720                                
L8704:
(W)     add (1|M0)               r20.7<1>:f    r21.2<0;1,0>:f    -r21.3<0;1,0>:f 
L8720:
        join (8|M0)                          L18696                                
L8736:
(W)     or (1|M0)                r2.0<1>:d     r5.5<0;1,0>:d     11:w               {Compacted}
(W)     shl (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     add (1|M0)               r6.0<1>:d     r3.0<0;1,0>:d     0x8180:uw              {I@1}
(W)     send.slm (1|M0)          r3       r6      null:0  0x0            0x02108500           {A@1,$8} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r3.0<0;1,0>:ud    0x7F800000:ud              {$8.dst}
(W&f0.1) cmp (8|M0)   (eq)f0.1   null<1>:d     r3.0<0;1,0>:d     r10.0<0;1,0>:d  
(W&f0.1) cmp (8|M0)   (ne)f0.1   null<1>:d     r8.4<0;1,0>:d     0:w              
(f0.1)  goto (8|M0)                          L8912                  L8912                
L8848:
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r3.0<0;1,0>:ud    r10.0<0;1,0>:ud 
(f0.1)  goto (8|M0)                          L8912                  L8944                
L8880:
(W)     mov (1|M0)               r21.2<1>:f    r20.7<0;1,0>:f                   {F@1}
        goto (8|M0)                          L8912                  L9184                
L8912:
        join (8|M0)                          L8944                                
L8928:
(W)     add (1|M0)               r8.4<1>:d     r8.4<0;1,0>:d     -1:w              
L8944:
        join (8|M0)                          L9184                                
L8960:
(W)     mul (1|M0)               r2.0<1>:f     r3.0<0;1,0>:f     -1.442695e+00:f              
// scalar mass: exp2(-d * log2 e) (lane 0's walk in pick/choose/narrow)
(W)     math.exp (1|M0)          r21.3<1>:f    r2.0<0;1,0>:f                    {@1,$9}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:f     r21.3<0;1,0>:f    0.0:f               {$9.dst}
(f0.0)  goto (8|M0)                          L9056                  L9056                
L9024:
(W)     mov (1|M0)               r21.2<1>:f    r20.7<0;1,0>:f                  
        goto (8|M0)                          L9056                  L9184                
L9056:
        join (8|M0)                          L9184                                
L9072:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:f     r20.7<0;1,0>:f    r21.3<0;1,0>:f  
(W)     bfn.0xFE (1|M0)          r9.0<1>:ud    r5.5<0;0>:ud      r10.7<0;0>:ud     r5.4<0>:ud       // s0|s1|s2
(~f1.1) goto (8|M0)                          L9152                  L9152                
L9120:
(W)     mov (1|M0)               r8.0<1>:d     r9.0<0;1,0>:d                    {I@2}
        goto (8|M0)                          L9152                  L18696                
L9152:
        join (8|M0)                          L9184                                
L9168:
(W)     add (1|M0)               r21.2<1>:f    r20.7<0;1,0>:f    -r21.3<0;1,0>:f 
L9184:
        join (8|M0)                          L18696                                
L9200:
(W)     or (1|M0)                r2.0<1>:d     r5.5<0;1,0>:d     12:w               {Compacted}
(W)     shl (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     add (1|M0)               r6.0<1>:d     r3.0<0;1,0>:d     0x8180:uw              {I@1}
(W)     send.slm (1|M0)          r3       r6      null:0  0x0            0x02108500           {A@1,$12} // wr:1+0, rd:1; load.slm.d32x1t.a32
        sync.nop                             null                             {Compacted,$12.dst}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r3.0<0;1,0>:ud    0x7F800000:ud              {F@4}
(W&f0.0) cmp (8|M0)   (eq)f0.0   null<1>:d     r3.0<0;1,0>:d     r10.0<0;1,0>:d  
(W&f0.0) cmp (8|M0)   (ne)f0.0   null<1>:d     r8.4<0;1,0>:d     0:w              
(f0.0)  goto (8|M0)                          L9384                  L9384                
L9320:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r3.0<0;1,0>:ud    r10.0<0;1,0>:ud 
(f1.0)  goto (8|M0)                          L9384                  L9416                
L9352:
(W)     mov (1|M0)               r20.7<1>:f    r21.2<0;1,0>:f                   {F@1}
        goto (8|M0)                          L9384                  L9656                
L9384:
        join (8|M0)                          L9416                                
L9400:
(W)     add (1|M0)               r8.4<1>:d     r8.4<0;1,0>:d     -1:w              
L9416:
        join (8|M0)                          L9656                                
L9432:
(W)     mul (1|M0)               r2.0<1>:f     r3.0<0;1,0>:f     -1.442695e+00:f              
// scalar mass: exp2(-d * log2 e) (lane 0's walk in pick/choose/narrow)
(W)     math.exp (1|M0)          r21.3<1>:f    r2.0<0;1,0>:f                    {@1,$13}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:f     r21.3<0;1,0>:f    0.0:f               {$13.dst}
(f0.1)  goto (8|M0)                          L9528                  L9528                
L9496:
(W)     mov (1|M0)               r20.7<1>:f    r21.2<0;1,0>:f                  
        goto (8|M0)                          L9528                  L9656                
L9528:
        join (8|M0)                          L9656                                
L9544:
(W)     cmp (8|M0)    (lt)f0.0   null<1>:f     r21.2<0;1,0>:f    r21.3<0;1,0>:f   {A@7}
(W)     bfn.0xFE (1|M0)          r9.0<1>:ud    r5.5<0;0>:ud      r10.6<0;0>:ud     r5.4<0>:ud       // s0|s1|s2
(~f0.0) goto (8|M0)                          L9624                  L9624                
L9592:
(W)     mov (1|M0)               r8.0<1>:d     r9.0<0;1,0>:d                    {I@2}
        goto (8|M0)                          L9624                  L18696                
L9624:
        join (8|M0)                          L9656                                
L9640:
(W)     add (1|M0)               r20.7<1>:f    r21.2<0;1,0>:f    -r21.3<0;1,0>:f 
L9656:
        join (8|M0)                          L18696                                
L9672:
(W)     or (1|M0)                r2.0<1>:d     r5.5<0;1,0>:d     13:w               {Compacted}
(W)     shl (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     add (1|M0)               r6.0<1>:d     r3.0<0;1,0>:d     0x8180:uw              {I@1}
(W)     send.slm (1|M0)          r3       r6      null:0  0x0            0x02108500           {A@1,$14} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r3.0<0;1,0>:ud    0x7F800000:ud              {$14.dst}
(W&f1.1) cmp (8|M0)   (eq)f1.1   null<1>:d     r3.0<0;1,0>:d     r10.0<0;1,0>:d  
(W&f1.1) cmp (8|M0)   (ne)f1.1   null<1>:d     r8.4<0;1,0>:d     0:w              
(f1.1)  goto (8|M0)                          L9848                  L9848                
L9784:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r3.0<0;1,0>:ud    r10.0<0;1,0>:ud 
(f1.1)  goto (8|M0)                          L9848                  L9880                
L9816:
(W)     mov (1|M0)               r21.2<1>:f    r20.7<0;1,0>:f                   {F@1}
        goto (8|M0)                          L9848                  L10120                
L9848:
        join (8|M0)                          L9880                                
L9864:
(W)     add (1|M0)               r8.4<1>:d     r8.4<0;1,0>:d     -1:w              
L9880:
        join (8|M0)                          L10120                                
L9896:
(W)     mul (1|M0)               r2.0<1>:f     r3.0<0;1,0>:f     -1.442695e+00:f              
// scalar mass: exp2(-d * log2 e) (lane 0's walk in pick/choose/narrow)
(W)     math.exp (1|M0)          r21.3<1>:f    r2.0<0;1,0>:f                    {@1,$15}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:f     r21.3<0;1,0>:f    0.0:f               {$15.dst}
(f1.0)  goto (8|M0)                          L9992                  L9992                
L9960:
(W)     mov (1|M0)               r21.2<1>:f    r20.7<0;1,0>:f                  
        goto (8|M0)                          L9992                  L10120                
L9992:
        join (8|M0)                          L10120                                
L10008:
(W)     cmp (8|M0)    (lt)f0.1   null<1>:f     r20.7<0;1,0>:f    r21.3<0;1,0>:f  
(W)     bfn.0xFE (1|M0)          r9.0<1>:ud    r5.5<0;0>:ud      r10.5<0;0>:ud     r5.4<0>:ud       // s0|s1|s2
(~f0.1) goto (8|M0)                          L10088                  L10088                
L10056:
(W)     mov (1|M0)               r8.0<1>:d     r9.0<0;1,0>:d                    {I@2}
        goto (8|M0)                          L10088                  L18696                
L10088:
        join (8|M0)                          L10120                                
L10104:
(W)     add (1|M0)               r21.2<1>:f    r20.7<0;1,0>:f    -r21.3<0;1,0>:f 
L10120:
        join (8|M0)                          L18696                                
L10136:
(W)     or (1|M0)                r2.0<1>:d     r5.5<0;1,0>:d     14:w               {Compacted}
(W)     shl (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     add (1|M0)               r6.0<1>:d     r3.0<0;1,0>:d     0x8180:uw              {I@1}
(W)     send.slm (1|M0)          r3       r6      null:0  0x0            0x02108500           {A@1,$0} // wr:1+0, rd:1; load.slm.d32x1t.a32
        sync.nop                             null                             {Compacted,$0.dst}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r3.0<0;1,0>:ud    0x7F800000:ud              {F@4}
(W&f1.0) cmp (8|M0)   (eq)f1.0   null<1>:d     r3.0<0;1,0>:d     r10.0<0;1,0>:d  
(W&f1.0) cmp (8|M0)   (ne)f1.0   null<1>:d     r8.4<0;1,0>:d     0:w              
(f1.0)  goto (8|M0)                          L10320                  L10320                
L10256:
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r3.0<0;1,0>:ud    r10.0<0;1,0>:ud 
(f0.0)  goto (8|M0)                          L10320                  L10352                
L10288:
(W)     mov (1|M0)               r20.7<1>:f    r21.2<0;1,0>:f                   {F@1}
        goto (8|M0)                          L10320                  L10592                
L10320:
        join (8|M0)                          L10352                                
L10336:
(W)     add (1|M0)               r8.4<1>:d     r8.4<0;1,0>:d     -1:w              
L10352:
        join (8|M0)                          L10592                                
L10368:
(W)     mul (1|M0)               r2.0<1>:f     r3.0<0;1,0>:f     -1.442695e+00:f              
// scalar mass: exp2(-d * log2 e) (lane 0's walk in pick/choose/narrow)
(W)     math.exp (1|M0)          r21.3<1>:f    r2.0<0;1,0>:f                    {@1,$1}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:f     r21.3<0;1,0>:f    0.0:f               {$1.dst}
(f1.1)  goto (8|M0)                          L10464                  L10464                
L10432:
(W)     mov (1|M0)               r20.7<1>:f    r21.2<0;1,0>:f                  
        goto (8|M0)                          L10464                  L10592                
L10464:
        join (8|M0)                          L10592                                
L10480:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:f     r21.2<0;1,0>:f    r21.3<0;1,0>:f   {A@7}
(W)     bfn.0xFE (1|M0)          r9.0<1>:ud    r5.5<0;0>:ud      r10.4<0;0>:ud     r5.4<0>:ud       // s0|s1|s2
(~f1.0) goto (8|M0)                          L10560                  L10560                
L10528:
(W)     mov (1|M0)               r8.0<1>:d     r9.0<0;1,0>:d                    {I@2}
        goto (8|M0)                          L10560                  L18696                
L10560:
        join (8|M0)                          L10592                                
L10576:
(W)     add (1|M0)               r20.7<1>:f    r21.2<0;1,0>:f    -r21.3<0;1,0>:f 
L10592:
        join (8|M0)                          L18696                                
L10608:
(W)     or (1|M0)                r2.0<1>:d     r5.5<0;1,0>:d     15:w               {Compacted}
(W)     shl (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     add (1|M0)               r6.0<1>:d     r3.0<0;1,0>:d     0x8180:uw              {I@1}
(W)     send.slm (1|M0)          r3       r6      null:0  0x0            0x02108500           {A@1,$2} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r3.0<0;1,0>:ud    0x7F800000:ud              {$2.dst}
(W&f0.1) cmp (8|M0)   (eq)f0.1   null<1>:d     r3.0<0;1,0>:d     r10.0<0;1,0>:d  
(W&f0.1) cmp (8|M0)   (ne)f0.1   null<1>:d     r8.4<0;1,0>:d     0:w              
(f0.1)  goto (8|M0)                          L10784                  L10784                
L10720:
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r3.0<0;1,0>:ud    r10.0<0;1,0>:ud 
(f0.1)  goto (8|M0)                          L10784                  L10816                
L10752:
(W)     mov (1|M0)               r21.2<1>:f    r20.7<0;1,0>:f                   {F@1}
        goto (8|M0)                          L10784                  L11056                
L10784:
        join (8|M0)                          L10816                                
L10800:
(W)     add (1|M0)               r8.4<1>:d     r8.4<0;1,0>:d     -1:w              
L10816:
        join (8|M0)                          L11056                                
L10832:
(W)     mul (1|M0)               r2.0<1>:f     r3.0<0;1,0>:f     -1.442695e+00:f              
// scalar mass: exp2(-d * log2 e) (lane 0's walk in pick/choose/narrow)
(W)     math.exp (1|M0)          r21.3<1>:f    r2.0<0;1,0>:f                    {@1,$3}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:f     r21.3<0;1,0>:f    0.0:f               {$3.dst}
(f0.0)  goto (8|M0)                          L10928                  L10928                
L10896:
(W)     mov (1|M0)               r21.2<1>:f    r20.7<0;1,0>:f                  
        goto (8|M0)                          L10928                  L11056                
L10928:
        join (8|M0)                          L11056                                
L10944:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:f     r20.7<0;1,0>:f    r21.3<0;1,0>:f  
(W)     bfn.0xFE (1|M0)          r9.0<1>:ud    r5.5<0;0>:ud      r10.3<0;0>:ud     r5.4<0>:ud       // s0|s1|s2
(~f1.1) goto (8|M0)                          L11024                  L11024                
L10992:
(W)     mov (1|M0)               r8.0<1>:d     r9.0<0;1,0>:d                    {I@2}
        goto (8|M0)                          L11024                  L18696                
L11024:
        join (8|M0)                          L11056                                
L11040:
(W)     add (1|M0)               r21.2<1>:f    r20.7<0;1,0>:f    -r21.3<0;1,0>:f 
L11056:
        join (8|M0)                          L18696                                
L11072:
(W)     or (1|M0)                r2.0<1>:d     r5.5<0;1,0>:d     16:w               {Compacted}
(W)     shl (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     add (1|M0)               r6.0<1>:d     r3.0<0;1,0>:d     0x8180:uw              {I@1}
(W)     send.slm (1|M0)          r3       r6      null:0  0x0            0x02108500           {A@1,$4} // wr:1+0, rd:1; load.slm.d32x1t.a32
        sync.nop                             null                             {Compacted,$4.dst}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r3.0<0;1,0>:ud    0x7F800000:ud              {F@4}
(W&f0.0) cmp (8|M0)   (eq)f0.0   null<1>:d     r3.0<0;1,0>:d     r10.0<0;1,0>:d  
(W&f0.0) cmp (8|M0)   (ne)f0.0   null<1>:d     r8.4<0;1,0>:d     0:w              
(f0.0)  goto (8|M0)                          L11256                  L11256                
L11192:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r3.0<0;1,0>:ud    r10.0<0;1,0>:ud 
(f1.0)  goto (8|M0)                          L11256                  L11288                
L11224:
(W)     mov (1|M0)               r20.7<1>:f    r21.2<0;1,0>:f                   {F@1}
        goto (8|M0)                          L11256                  L11528                
L11256:
        join (8|M0)                          L11288                                
L11272:
(W)     add (1|M0)               r8.4<1>:d     r8.4<0;1,0>:d     -1:w              
L11288:
        join (8|M0)                          L11528                                
L11304:
(W)     mul (1|M0)               r2.0<1>:f     r3.0<0;1,0>:f     -1.442695e+00:f              
// scalar mass: exp2(-d * log2 e) (lane 0's walk in pick/choose/narrow)
(W)     math.exp (1|M0)          r21.3<1>:f    r2.0<0;1,0>:f                    {@1,$5}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:f     r21.3<0;1,0>:f    0.0:f               {$5.dst}
(f0.1)  goto (8|M0)                          L11400                  L11400                
L11368:
(W)     mov (1|M0)               r20.7<1>:f    r21.2<0;1,0>:f                  
        goto (8|M0)                          L11400                  L11528                
L11400:
        join (8|M0)                          L11528                                
L11416:
(W)     cmp (8|M0)    (lt)f0.0   null<1>:f     r21.2<0;1,0>:f    r21.3<0;1,0>:f   {A@7}
(W)     bfn.0xFE (1|M0)          r9.0<1>:ud    r5.5<0;0>:ud      r10.2<0;0>:ud     r5.4<0>:ud       // s0|s1|s2
(~f0.0) goto (8|M0)                          L11496                  L11496                
L11464:
(W)     mov (1|M0)               r8.0<1>:d     r9.0<0;1,0>:d                    {I@2}
        goto (8|M0)                          L11496                  L18696                
L11496:
        join (8|M0)                          L11528                                
L11512:
(W)     add (1|M0)               r20.7<1>:f    r21.2<0;1,0>:f    -r21.3<0;1,0>:f 
L11528:
        join (8|M0)                          L18696                                
L11544:
(W)     or (1|M0)                r2.0<1>:d     r5.5<0;1,0>:d     17:w               {Compacted}
(W)     shl (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     add (1|M0)               r6.0<1>:d     r3.0<0;1,0>:d     0x8180:uw              {I@1}
(W)     send.slm (1|M0)          r3       r6      null:0  0x0            0x02108500           {A@1,$6} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r3.0<0;1,0>:ud    0x7F800000:ud              {$6.dst}
(W&f1.1) cmp (8|M0)   (eq)f1.1   null<1>:d     r3.0<0;1,0>:d     r10.0<0;1,0>:d  
(W&f1.1) cmp (8|M0)   (ne)f1.1   null<1>:d     r8.4<0;1,0>:d     0:w              
(f1.1)  goto (8|M0)                          L11720                  L11720                
L11656:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r3.0<0;1,0>:ud    r10.0<0;1,0>:ud 
(f1.1)  goto (8|M0)                          L11720                  L11752                
L11688:
(W)     mov (1|M0)               r21.2<1>:f    r20.7<0;1,0>:f                   {F@1}
        goto (8|M0)                          L11720                  L11992                
L11720:
        join (8|M0)                          L11752                                
L11736:
(W)     add (1|M0)               r8.4<1>:d     r8.4<0;1,0>:d     -1:w              
L11752:
        join (8|M0)                          L11992                                
L11768:
(W)     mul (1|M0)               r2.0<1>:f     r3.0<0;1,0>:f     -1.442695e+00:f              
// scalar mass: exp2(-d * log2 e) (lane 0's walk in pick/choose/narrow)
(W)     math.exp (1|M0)          r21.3<1>:f    r2.0<0;1,0>:f                    {@1,$8}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:f     r21.3<0;1,0>:f    0.0:f               {$8.dst}
(f1.0)  goto (8|M0)                          L11864                  L11864                
L11832:
(W)     mov (1|M0)               r21.2<1>:f    r20.7<0;1,0>:f                  
        goto (8|M0)                          L11864                  L11992                
L11864:
        join (8|M0)                          L11992                                
L11880:
(W)     cmp (8|M0)    (lt)f0.1   null<1>:f     r20.7<0;1,0>:f    r21.3<0;1,0>:f  
(W)     bfn.0xFE (1|M0)          r9.0<1>:ud    r5.5<0;0>:ud      r10.1<0;0>:ud     r5.4<0>:ud       // s0|s1|s2
(~f0.1) goto (8|M0)                          L11960                  L11960                
L11928:
(W)     mov (1|M0)               r8.0<1>:d     r9.0<0;1,0>:d                    {I@2}
        goto (8|M0)                          L11960                  L18696                
L11960:
        join (8|M0)                          L11992                                
L11976:
(W)     add (1|M0)               r21.2<1>:f    r20.7<0;1,0>:f    -r21.3<0;1,0>:f 
L11992:
        join (8|M0)                          L18696                                
L12008:
(W)     or (1|M0)                r2.0<1>:d     r5.5<0;1,0>:d     18:w               {Compacted}
(W)     shl (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     add (1|M0)               r6.0<1>:d     r3.0<0;1,0>:d     0x8180:uw              {I@1}
(W)     send.slm (1|M0)          r3       r6      null:0  0x0            0x02108500           {A@1,$9} // wr:1+0, rd:1; load.slm.d32x1t.a32
        sync.nop                             null                             {Compacted,$9.dst}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r3.0<0;1,0>:ud    0x7F800000:ud              {F@4}
(W&f1.0) cmp (8|M0)   (eq)f1.0   null<1>:d     r3.0<0;1,0>:d     r10.0<0;1,0>:d  
(W&f1.0) cmp (8|M0)   (ne)f1.0   null<1>:d     r8.4<0;1,0>:d     0:w              
(f1.0)  goto (8|M0)                          L12192                  L12192                
L12128:
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r3.0<0;1,0>:ud    r10.0<0;1,0>:ud 
(f0.0)  goto (8|M0)                          L12192                  L12224                
L12160:
(W)     mov (1|M0)               r20.7<1>:f    r21.2<0;1,0>:f                   {F@1}
        goto (8|M0)                          L12192                  L12464                
L12192:
        join (8|M0)                          L12224                                
L12208:
(W)     add (1|M0)               r8.4<1>:d     r8.4<0;1,0>:d     -1:w              
L12224:
        join (8|M0)                          L12464                                
L12240:
(W)     mul (1|M0)               r2.0<1>:f     r3.0<0;1,0>:f     -1.442695e+00:f              
// scalar mass: exp2(-d * log2 e) (lane 0's walk in pick/choose/narrow)
(W)     math.exp (1|M0)          r21.3<1>:f    r2.0<0;1,0>:f                    {@1,$12}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:f     r21.3<0;1,0>:f    0.0:f               {$12.dst}
(f1.1)  goto (8|M0)                          L12336                  L12336                
L12304:
(W)     mov (1|M0)               r20.7<1>:f    r21.2<0;1,0>:f                  
        goto (8|M0)                          L12336                  L12464                
L12336:
        join (8|M0)                          L12464                                
L12352:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:f     r21.2<0;1,0>:f    r21.3<0;1,0>:f   {A@7}
(W)     bfn.0xFE (1|M0)          r9.0<1>:ud    r5.5<0;0>:ud      r9.7<0;0>:ud      r5.4<0>:ud       // s0|s1|s2
(~f1.0) goto (8|M0)                          L12432                  L12432                
L12400:
(W)     mov (1|M0)               r8.0<1>:d     r9.0<0;1,0>:d                    {I@2}
        goto (8|M0)                          L12432                  L18696                
L12432:
        join (8|M0)                          L12464                                
L12448:
(W)     add (1|M0)               r20.7<1>:f    r21.2<0;1,0>:f    -r21.3<0;1,0>:f 
L12464:
        join (8|M0)                          L18696                                
L12480:
(W)     or (1|M0)                r2.0<1>:d     r5.5<0;1,0>:d     19:w               {Compacted}
(W)     shl (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     add (1|M0)               r6.0<1>:d     r3.0<0;1,0>:d     0x8180:uw              {I@1}
(W)     send.slm (1|M0)          r3       r6      null:0  0x0            0x02108500           {A@1,$13} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r3.0<0;1,0>:ud    0x7F800000:ud              {$13.dst}
(W&f0.1) cmp (8|M0)   (eq)f0.1   null<1>:d     r3.0<0;1,0>:d     r10.0<0;1,0>:d  
(W&f0.1) cmp (8|M0)   (ne)f0.1   null<1>:d     r8.4<0;1,0>:d     0:w              
(f0.1)  goto (8|M0)                          L12656                  L12656                
L12592:
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r3.0<0;1,0>:ud    r10.0<0;1,0>:ud 
(f0.1)  goto (8|M0)                          L12656                  L12688                
L12624:
(W)     mov (1|M0)               r21.2<1>:f    r20.7<0;1,0>:f                   {F@1}
        goto (8|M0)                          L12656                  L12928                
L12656:
        join (8|M0)                          L12688                                
L12672:
(W)     add (1|M0)               r8.4<1>:d     r8.4<0;1,0>:d     -1:w              
L12688:
        join (8|M0)                          L12928                                
L12704:
(W)     mul (1|M0)               r2.0<1>:f     r3.0<0;1,0>:f     -1.442695e+00:f              
// scalar mass: exp2(-d * log2 e) (lane 0's walk in pick/choose/narrow)
(W)     math.exp (1|M0)          r21.3<1>:f    r2.0<0;1,0>:f                    {@1,$14}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:f     r21.3<0;1,0>:f    0.0:f               {$14.dst}
(f0.0)  goto (8|M0)                          L12800                  L12800                
L12768:
(W)     mov (1|M0)               r21.2<1>:f    r20.7<0;1,0>:f                  
        goto (8|M0)                          L12800                  L12928                
L12800:
        join (8|M0)                          L12928                                
L12816:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:f     r20.7<0;1,0>:f    r21.3<0;1,0>:f  
(W)     bfn.0xFE (1|M0)          r9.0<1>:ud    r5.5<0;0>:ud      r9.6<0;0>:ud      r5.4<0>:ud       // s0|s1|s2
(~f1.1) goto (8|M0)                          L12896                  L12896                
L12864:
(W)     mov (1|M0)               r8.0<1>:d     r9.0<0;1,0>:d                    {I@2}
        goto (8|M0)                          L12896                  L18696                
L12896:
        join (8|M0)                          L12928                                
L12912:
(W)     add (1|M0)               r21.2<1>:f    r20.7<0;1,0>:f    -r21.3<0;1,0>:f 
L12928:
        join (8|M0)                          L18696                                
L12944:
(W)     or (1|M0)                r2.0<1>:d     r5.5<0;1,0>:d     20:w               {Compacted}
(W)     shl (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     add (1|M0)               r6.0<1>:d     r3.0<0;1,0>:d     0x8180:uw              {I@1}
(W)     send.slm (1|M0)          r3       r6      null:0  0x0            0x02108500           {A@1,$15} // wr:1+0, rd:1; load.slm.d32x1t.a32
        sync.nop                             null                             {Compacted,$15.dst}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r3.0<0;1,0>:ud    0x7F800000:ud              {F@4}
(W&f0.0) cmp (8|M0)   (eq)f0.0   null<1>:d     r3.0<0;1,0>:d     r10.0<0;1,0>:d  
(W&f0.0) cmp (8|M0)   (ne)f0.0   null<1>:d     r8.4<0;1,0>:d     0:w              
(f0.0)  goto (8|M0)                          L13128                  L13128                
L13064:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r3.0<0;1,0>:ud    r10.0<0;1,0>:ud 
(f1.0)  goto (8|M0)                          L13128                  L13160                
L13096:
(W)     mov (1|M0)               r20.7<1>:f    r21.2<0;1,0>:f                   {F@1}
        goto (8|M0)                          L13128                  L13400                
L13128:
        join (8|M0)                          L13160                                
L13144:
(W)     add (1|M0)               r8.4<1>:d     r8.4<0;1,0>:d     -1:w              
L13160:
        join (8|M0)                          L13400                                
L13176:
(W)     mul (1|M0)               r2.0<1>:f     r3.0<0;1,0>:f     -1.442695e+00:f              
// scalar mass: exp2(-d * log2 e) (lane 0's walk in pick/choose/narrow)
(W)     math.exp (1|M0)          r21.3<1>:f    r2.0<0;1,0>:f                    {@1,$0}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:f     r21.3<0;1,0>:f    0.0:f               {$0.dst}
(f0.1)  goto (8|M0)                          L13272                  L13272                
L13240:
(W)     mov (1|M0)               r20.7<1>:f    r21.2<0;1,0>:f                  
        goto (8|M0)                          L13272                  L13400                
L13272:
        join (8|M0)                          L13400                                
L13288:
(W)     cmp (8|M0)    (lt)f0.0   null<1>:f     r21.2<0;1,0>:f    r21.3<0;1,0>:f   {A@7}
(W)     bfn.0xFE (1|M0)          r9.0<1>:ud    r5.5<0;0>:ud      r9.5<0;0>:ud      r5.4<0>:ud       // s0|s1|s2
(~f0.0) goto (8|M0)                          L13368                  L13368                
L13336:
(W)     mov (1|M0)               r8.0<1>:d     r9.0<0;1,0>:d                    {I@2}
        goto (8|M0)                          L13368                  L18696                
L13368:
        join (8|M0)                          L13400                                
L13384:
(W)     add (1|M0)               r20.7<1>:f    r21.2<0;1,0>:f    -r21.3<0;1,0>:f 
L13400:
        join (8|M0)                          L18696                                
L13416:
(W)     or (1|M0)                r2.0<1>:d     r5.5<0;1,0>:d     21:w               {Compacted}
(W)     shl (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     add (1|M0)               r6.0<1>:d     r3.0<0;1,0>:d     0x8180:uw              {I@1}
(W)     send.slm (1|M0)          r3       r6      null:0  0x0            0x02108500           {A@1,$1} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r3.0<0;1,0>:ud    0x7F800000:ud              {$1.dst}
(W&f1.1) cmp (8|M0)   (eq)f1.1   null<1>:d     r3.0<0;1,0>:d     r10.0<0;1,0>:d  
(W&f1.1) cmp (8|M0)   (ne)f1.1   null<1>:d     r8.4<0;1,0>:d     0:w              
(f1.1)  goto (8|M0)                          L13592                  L13592                
L13528:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r3.0<0;1,0>:ud    r10.0<0;1,0>:ud 
(f1.1)  goto (8|M0)                          L13592                  L13624                
L13560:
(W)     mov (1|M0)               r21.2<1>:f    r20.7<0;1,0>:f                   {F@1}
        goto (8|M0)                          L13592                  L13864                
L13592:
        join (8|M0)                          L13624                                
L13608:
(W)     add (1|M0)               r8.4<1>:d     r8.4<0;1,0>:d     -1:w              
L13624:
        join (8|M0)                          L13864                                
L13640:
(W)     mul (1|M0)               r2.0<1>:f     r3.0<0;1,0>:f     -1.442695e+00:f              
// scalar mass: exp2(-d * log2 e) (lane 0's walk in pick/choose/narrow)
(W)     math.exp (1|M0)          r21.3<1>:f    r2.0<0;1,0>:f                    {@1,$2}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:f     r21.3<0;1,0>:f    0.0:f               {$2.dst}
(f1.0)  goto (8|M0)                          L13736                  L13736                
L13704:
(W)     mov (1|M0)               r21.2<1>:f    r20.7<0;1,0>:f                  
        goto (8|M0)                          L13736                  L13864                
L13736:
        join (8|M0)                          L13864                                
L13752:
(W)     cmp (8|M0)    (lt)f0.1   null<1>:f     r20.7<0;1,0>:f    r21.3<0;1,0>:f  
(W)     bfn.0xFE (1|M0)          r9.0<1>:ud    r5.5<0;0>:ud      r9.4<0;0>:ud      r5.4<0>:ud       // s0|s1|s2
(~f0.1) goto (8|M0)                          L13832                  L13832                
L13800:
(W)     mov (1|M0)               r8.0<1>:d     r9.0<0;1,0>:d                    {I@2}
        goto (8|M0)                          L13832                  L18696                
L13832:
        join (8|M0)                          L13864                                
L13848:
(W)     add (1|M0)               r21.2<1>:f    r20.7<0;1,0>:f    -r21.3<0;1,0>:f 
L13864:
        join (8|M0)                          L18696                                
L13880:
(W)     or (1|M0)                r2.0<1>:d     r5.5<0;1,0>:d     22:w               {Compacted}
(W)     shl (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     add (1|M0)               r6.0<1>:d     r3.0<0;1,0>:d     0x8180:uw              {I@1}
(W)     send.slm (1|M0)          r3       r6      null:0  0x0            0x02108500           {A@1,$3} // wr:1+0, rd:1; load.slm.d32x1t.a32
        sync.nop                             null                             {Compacted,$3.dst}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r3.0<0;1,0>:ud    0x7F800000:ud              {F@4}
(W&f1.0) cmp (8|M0)   (eq)f1.0   null<1>:d     r3.0<0;1,0>:d     r10.0<0;1,0>:d  
(W&f1.0) cmp (8|M0)   (ne)f1.0   null<1>:d     r8.4<0;1,0>:d     0:w              
(f1.0)  goto (8|M0)                          L14064                  L14064                
L14000:
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r3.0<0;1,0>:ud    r10.0<0;1,0>:ud 
(f0.0)  goto (8|M0)                          L14064                  L14096                
L14032:
(W)     mov (1|M0)               r20.7<1>:f    r21.2<0;1,0>:f                   {F@1}
        goto (8|M0)                          L14064                  L14336                
L14064:
        join (8|M0)                          L14096                                
L14080:
(W)     add (1|M0)               r8.4<1>:d     r8.4<0;1,0>:d     -1:w              
L14096:
        join (8|M0)                          L14336                                
L14112:
(W)     mul (1|M0)               r2.0<1>:f     r3.0<0;1,0>:f     -1.442695e+00:f              
// scalar mass: exp2(-d * log2 e) (lane 0's walk in pick/choose/narrow)
(W)     math.exp (1|M0)          r21.3<1>:f    r2.0<0;1,0>:f                    {@1,$4}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:f     r21.3<0;1,0>:f    0.0:f               {$4.dst}
(f1.1)  goto (8|M0)                          L14208                  L14208                
L14176:
(W)     mov (1|M0)               r20.7<1>:f    r21.2<0;1,0>:f                  
        goto (8|M0)                          L14208                  L14336                
L14208:
        join (8|M0)                          L14336                                
L14224:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:f     r21.2<0;1,0>:f    r21.3<0;1,0>:f   {A@7}
(W)     bfn.0xFE (1|M0)          r9.0<1>:ud    r5.5<0;0>:ud      r9.3<0;0>:ud      r5.4<0>:ud       // s0|s1|s2
(~f1.0) goto (8|M0)                          L14304                  L14304                
L14272:
(W)     mov (1|M0)               r8.0<1>:d     r9.0<0;1,0>:d                    {I@2}
        goto (8|M0)                          L14304                  L18696                
L14304:
        join (8|M0)                          L14336                                
L14320:
(W)     add (1|M0)               r20.7<1>:f    r21.2<0;1,0>:f    -r21.3<0;1,0>:f 
L14336:
        join (8|M0)                          L18696                                
L14352:
(W)     or (1|M0)                r2.0<1>:d     r5.5<0;1,0>:d     23:w               {Compacted}
(W)     shl (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     add (1|M0)               r6.0<1>:d     r3.0<0;1,0>:d     0x8180:uw              {I@1}
(W)     send.slm (1|M0)          r3       r6      null:0  0x0            0x02108500           {A@1,$5} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r3.0<0;1,0>:ud    0x7F800000:ud              {$5.dst}
(W&f0.1) cmp (8|M0)   (eq)f0.1   null<1>:d     r3.0<0;1,0>:d     r10.0<0;1,0>:d  
(W&f0.1) cmp (8|M0)   (ne)f0.1   null<1>:d     r8.4<0;1,0>:d     0:w              
(f0.1)  goto (8|M0)                          L14528                  L14528                
L14464:
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r3.0<0;1,0>:ud    r10.0<0;1,0>:ud 
(f0.1)  goto (8|M0)                          L14528                  L14560                
L14496:
(W)     mov (1|M0)               r21.2<1>:f    r20.7<0;1,0>:f                   {F@1}
        goto (8|M0)                          L14528                  L14800                
L14528:
        join (8|M0)                          L14560                                
L14544:
(W)     add (1|M0)               r8.4<1>:d     r8.4<0;1,0>:d     -1:w              
L14560:
        join (8|M0)                          L14800                                
L14576:
(W)     mul (1|M0)               r2.0<1>:f     r3.0<0;1,0>:f     -1.442695e+00:f              
// scalar mass: exp2(-d * log2 e) (lane 0's walk in pick/choose/narrow)
(W)     math.exp (1|M0)          r21.3<1>:f    r2.0<0;1,0>:f                    {@1,$6}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:f     r21.3<0;1,0>:f    0.0:f               {$6.dst}
(f0.0)  goto (8|M0)                          L14672                  L14672                
L14640:
(W)     mov (1|M0)               r21.2<1>:f    r20.7<0;1,0>:f                  
        goto (8|M0)                          L14672                  L14800                
L14672:
        join (8|M0)                          L14800                                
L14688:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:f     r20.7<0;1,0>:f    r21.3<0;1,0>:f  
(W)     bfn.0xFE (1|M0)          r9.0<1>:ud    r5.5<0;0>:ud      r9.2<0;0>:ud      r5.4<0>:ud       // s0|s1|s2
(~f1.1) goto (8|M0)                          L14768                  L14768                
L14736:
(W)     mov (1|M0)               r8.0<1>:d     r9.0<0;1,0>:d                    {I@2}
        goto (8|M0)                          L14768                  L18696                
L14768:
        join (8|M0)                          L14800                                
L14784:
(W)     add (1|M0)               r21.2<1>:f    r20.7<0;1,0>:f    -r21.3<0;1,0>:f 
L14800:
        join (8|M0)                          L18696                                
L14816:
(W)     or (1|M0)                r2.0<1>:d     r5.5<0;1,0>:d     24:w               {Compacted}
(W)     shl (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     add (1|M0)               r6.0<1>:d     r3.0<0;1,0>:d     0x8180:uw              {I@1}
(W)     send.slm (1|M0)          r3       r6      null:0  0x0            0x02108500           {A@1,$8} // wr:1+0, rd:1; load.slm.d32x1t.a32
        sync.nop                             null                             {Compacted,$8.dst}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r3.0<0;1,0>:ud    0x7F800000:ud              {F@4}
(W&f0.0) cmp (8|M0)   (eq)f0.0   null<1>:d     r3.0<0;1,0>:d     r10.0<0;1,0>:d  
(W&f0.0) cmp (8|M0)   (ne)f0.0   null<1>:d     r8.4<0;1,0>:d     0:w              
(f0.0)  goto (8|M0)                          L15000                  L15000                
L14936:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r3.0<0;1,0>:ud    r10.0<0;1,0>:ud 
(f1.0)  goto (8|M0)                          L15000                  L15032                
L14968:
(W)     mov (1|M0)               r20.7<1>:f    r21.2<0;1,0>:f                   {F@1}
        goto (8|M0)                          L15000                  L15272                
L15000:
        join (8|M0)                          L15032                                
L15016:
(W)     add (1|M0)               r8.4<1>:d     r8.4<0;1,0>:d     -1:w              
L15032:
        join (8|M0)                          L15272                                
L15048:
(W)     mul (1|M0)               r2.0<1>:f     r3.0<0;1,0>:f     -1.442695e+00:f              
// scalar mass: exp2(-d * log2 e) (lane 0's walk in pick/choose/narrow)
(W)     math.exp (1|M0)          r21.3<1>:f    r2.0<0;1,0>:f                    {@1,$9}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:f     r21.3<0;1,0>:f    0.0:f               {$9.dst}
(f0.1)  goto (8|M0)                          L15144                  L15144                
L15112:
(W)     mov (1|M0)               r20.7<1>:f    r21.2<0;1,0>:f                  
        goto (8|M0)                          L15144                  L15272                
L15144:
        join (8|M0)                          L15272                                
L15160:
(W)     cmp (8|M0)    (lt)f0.0   null<1>:f     r21.2<0;1,0>:f    r21.3<0;1,0>:f   {A@7}
(W)     bfn.0xFE (1|M0)          r9.0<1>:ud    r5.5<0;0>:ud      r9.1<0;0>:ud      r5.4<0>:ud       // s0|s1|s2
(~f0.0) goto (8|M0)                          L15240                  L15240                
L15208:
(W)     mov (1|M0)               r8.0<1>:d     r9.0<0;1,0>:d                    {I@2}
        goto (8|M0)                          L15240                  L18696                
L15240:
        join (8|M0)                          L15272                                
L15256:
(W)     add (1|M0)               r20.7<1>:f    r21.2<0;1,0>:f    -r21.3<0;1,0>:f 
L15272:
        join (8|M0)                          L18696                                
L15288:
(W)     or (1|M0)                r2.0<1>:d     r5.5<0;1,0>:d     25:w               {Compacted}
(W)     shl (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     add (1|M0)               r6.0<1>:d     r3.0<0;1,0>:d     0x8180:uw              {I@1}
(W)     send.slm (1|M0)          r3       r6      null:0  0x0            0x02108500           {A@1,$12} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r3.0<0;1,0>:ud    0x7F800000:ud              {$12.dst}
(W&f1.1) cmp (8|M0)   (eq)f1.1   null<1>:d     r3.0<0;1,0>:d     r10.0<0;1,0>:d  
(W&f1.1) cmp (8|M0)   (ne)f1.1   null<1>:d     r8.4<0;1,0>:d     0:w              
(f1.1)  goto (8|M0)                          L15464                  L15464                
L15400:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r3.0<0;1,0>:ud    r10.0<0;1,0>:ud 
(f1.1)  goto (8|M0)                          L15464                  L15496                
L15432:
(W)     mov (1|M0)               r21.2<1>:f    r20.7<0;1,0>:f                   {F@1}
        goto (8|M0)                          L15464                  L15736                
L15464:
        join (8|M0)                          L15496                                
L15480:
(W)     add (1|M0)               r8.4<1>:d     r8.4<0;1,0>:d     -1:w              
L15496:
        join (8|M0)                          L15736                                
L15512:
(W)     mul (1|M0)               r2.0<1>:f     r3.0<0;1,0>:f     -1.442695e+00:f              
// scalar mass: exp2(-d * log2 e) (lane 0's walk in pick/choose/narrow)
(W)     math.exp (1|M0)          r21.3<1>:f    r2.0<0;1,0>:f                    {@1,$13}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:f     r21.3<0;1,0>:f    0.0:f               {$13.dst}
(f1.0)  goto (8|M0)                          L15608                  L15608                
L15576:
(W)     mov (1|M0)               r21.2<1>:f    r20.7<0;1,0>:f                  
        goto (8|M0)                          L15608                  L15736                
L15608:
        join (8|M0)                          L15736                                
L15624:
(W)     cmp (8|M0)    (lt)f0.1   null<1>:f     r20.7<0;1,0>:f    r21.3<0;1,0>:f  
(W)     bfn.0xFE (1|M0)          r9.0<1>:ud    r5.5<0;0>:ud      r8.7<0;0>:ud      r5.4<0>:ud       // s0|s1|s2
(~f0.1) goto (8|M0)                          L15704                  L15704                
L15672:
(W)     mov (1|M0)               r8.0<1>:d     r9.0<0;1,0>:d                    {I@2}
        goto (8|M0)                          L15704                  L18696                
L15704:
        join (8|M0)                          L15736                                
L15720:
(W)     add (1|M0)               r21.2<1>:f    r20.7<0;1,0>:f    -r21.3<0;1,0>:f 
L15736:
        join (8|M0)                          L18696                                
L15752:
(W)     or (1|M0)                r2.0<1>:d     r5.5<0;1,0>:d     26:w               {Compacted}
(W)     shl (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     add (1|M0)               r6.0<1>:d     r3.0<0;1,0>:d     0x8180:uw              {I@1}
(W)     send.slm (1|M0)          r3       r6      null:0  0x0            0x02108500           {A@1,$14} // wr:1+0, rd:1; load.slm.d32x1t.a32
        sync.nop                             null                             {Compacted,$14.dst}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r3.0<0;1,0>:ud    0x7F800000:ud              {F@4}
(W&f1.0) cmp (8|M0)   (eq)f1.0   null<1>:d     r3.0<0;1,0>:d     r10.0<0;1,0>:d  
(W&f1.0) cmp (8|M0)   (ne)f1.0   null<1>:d     r8.4<0;1,0>:d     0:w              
(f1.0)  goto (8|M0)                          L15936                  L15936                
L15872:
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r3.0<0;1,0>:ud    r10.0<0;1,0>:ud 
(f0.0)  goto (8|M0)                          L15936                  L15968                
L15904:
(W)     mov (1|M0)               r20.7<1>:f    r21.2<0;1,0>:f                   {F@1}
        goto (8|M0)                          L15936                  L16208                
L15936:
        join (8|M0)                          L15968                                
L15952:
(W)     add (1|M0)               r8.4<1>:d     r8.4<0;1,0>:d     -1:w              
L15968:
        join (8|M0)                          L16208                                
L15984:
(W)     mul (1|M0)               r2.0<1>:f     r3.0<0;1,0>:f     -1.442695e+00:f              
// scalar mass: exp2(-d * log2 e) (lane 0's walk in pick/choose/narrow)
(W)     math.exp (1|M0)          r21.3<1>:f    r2.0<0;1,0>:f                    {@1,$15}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:f     r21.3<0;1,0>:f    0.0:f               {$15.dst}
(f1.1)  goto (8|M0)                          L16080                  L16080                
L16048:
(W)     mov (1|M0)               r20.7<1>:f    r21.2<0;1,0>:f                  
        goto (8|M0)                          L16080                  L16208                
L16080:
        join (8|M0)                          L16208                                
L16096:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:f     r21.2<0;1,0>:f    r21.3<0;1,0>:f   {A@7}
(W)     bfn.0xFE (1|M0)          r9.0<1>:ud    r5.5<0;0>:ud      r8.6<0;0>:ud      r5.4<0>:ud       // s0|s1|s2
(~f1.0) goto (8|M0)                          L16176                  L16176                
L16144:
(W)     mov (1|M0)               r8.0<1>:d     r9.0<0;1,0>:d                    {I@2}
        goto (8|M0)                          L16176                  L18696                
L16176:
        join (8|M0)                          L16208                                
L16192:
(W)     add (1|M0)               r20.7<1>:f    r21.2<0;1,0>:f    -r21.3<0;1,0>:f 
L16208:
        join (8|M0)                          L18696                                
L16224:
(W)     or (1|M0)                r2.0<1>:d     r5.5<0;1,0>:d     27:w               {Compacted}
(W)     shl (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     add (1|M0)               r6.0<1>:d     r3.0<0;1,0>:d     0x8180:uw              {I@1}
(W)     send.slm (1|M0)          r3       r6      null:0  0x0            0x02108500           {A@1,$0} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r3.0<0;1,0>:ud    0x7F800000:ud              {$0.dst}
(W&f0.1) cmp (8|M0)   (eq)f0.1   null<1>:d     r3.0<0;1,0>:d     r10.0<0;1,0>:d  
(W&f0.1) cmp (8|M0)   (ne)f0.1   null<1>:d     r8.4<0;1,0>:d     0:w              
(f0.1)  goto (8|M0)                          L16400                  L16400                
L16336:
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r3.0<0;1,0>:ud    r10.0<0;1,0>:ud 
(f0.1)  goto (8|M0)                          L16400                  L16432                
L16368:
(W)     mov (1|M0)               r21.2<1>:f    r20.7<0;1,0>:f                   {F@1}
        goto (8|M0)                          L16400                  L16672                
L16400:
        join (8|M0)                          L16432                                
L16416:
(W)     add (1|M0)               r8.4<1>:d     r8.4<0;1,0>:d     -1:w              
L16432:
        join (8|M0)                          L16672                                
L16448:
(W)     mul (1|M0)               r2.0<1>:f     r3.0<0;1,0>:f     -1.442695e+00:f              
// scalar mass: exp2(-d * log2 e) (lane 0's walk in pick/choose/narrow)
(W)     math.exp (1|M0)          r21.3<1>:f    r2.0<0;1,0>:f                    {@1,$1}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:f     r21.3<0;1,0>:f    0.0:f               {$1.dst}
(f0.0)  goto (8|M0)                          L16544                  L16544                
L16512:
(W)     mov (1|M0)               r21.2<1>:f    r20.7<0;1,0>:f                  
        goto (8|M0)                          L16544                  L16672                
L16544:
        join (8|M0)                          L16672                                
L16560:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:f     r20.7<0;1,0>:f    r21.3<0;1,0>:f  
(W)     bfn.0xFE (1|M0)          r9.0<1>:ud    r5.5<0;0>:ud      r8.3<0;0>:ud      r5.4<0>:ud       // s0|s1|s2
(~f1.1) goto (8|M0)                          L16640                  L16640                
L16608:
(W)     mov (1|M0)               r8.0<1>:d     r9.0<0;1,0>:d                    {I@2}
        goto (8|M0)                          L16640                  L18696                
L16640:
        join (8|M0)                          L16672                                
L16656:
(W)     add (1|M0)               r21.2<1>:f    r20.7<0;1,0>:f    -r21.3<0;1,0>:f 
L16672:
        join (8|M0)                          L18696                                
L16688:
(W)     or (1|M0)                r2.0<1>:d     r5.5<0;1,0>:d     28:w               {Compacted}
(W)     shl (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     add (1|M0)               r6.0<1>:d     r3.0<0;1,0>:d     0x8180:uw              {I@1}
(W)     send.slm (1|M0)          r3       r6      null:0  0x0            0x02108500           {A@1,$2} // wr:1+0, rd:1; load.slm.d32x1t.a32
        sync.nop                             null                             {Compacted,$2.dst}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r3.0<0;1,0>:ud    0x7F800000:ud              {F@4}
(W&f0.0) cmp (8|M0)   (eq)f0.0   null<1>:d     r3.0<0;1,0>:d     r10.0<0;1,0>:d  
(W&f0.0) cmp (8|M0)   (ne)f0.0   null<1>:d     r8.4<0;1,0>:d     0:w              
(f0.0)  goto (8|M0)                          L16872                  L16872                
L16808:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r3.0<0;1,0>:ud    r10.0<0;1,0>:ud 
(f1.0)  goto (8|M0)                          L16872                  L16904                
L16840:
(W)     mov (1|M0)               r20.7<1>:f    r21.2<0;1,0>:f                   {F@1}
        goto (8|M0)                          L16872                  L17144                
L16872:
        join (8|M0)                          L16904                                
L16888:
(W)     add (1|M0)               r8.4<1>:d     r8.4<0;1,0>:d     -1:w              
L16904:
        join (8|M0)                          L17144                                
L16920:
(W)     mul (1|M0)               r2.0<1>:f     r3.0<0;1,0>:f     -1.442695e+00:f              
// scalar mass: exp2(-d * log2 e) (lane 0's walk in pick/choose/narrow)
(W)     math.exp (1|M0)          r21.3<1>:f    r2.0<0;1,0>:f                    {@1,$3}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:f     r21.3<0;1,0>:f    0.0:f               {$3.dst}
(f0.1)  goto (8|M0)                          L17016                  L17016                
L16984:
(W)     mov (1|M0)               r20.7<1>:f    r21.2<0;1,0>:f                  
        goto (8|M0)                          L17016                  L17144                
L17016:
        join (8|M0)                          L17144                                
L17032:
(W)     cmp (8|M0)    (lt)f0.0   null<1>:f     r21.2<0;1,0>:f    r21.3<0;1,0>:f   {A@7}
(W)     bfn.0xFE (1|M0)          r9.0<1>:ud    r5.5<0;0>:ud      r8.2<0;0>:ud      r5.4<0>:ud       // s0|s1|s2
(~f0.0) goto (8|M0)                          L17112                  L17112                
L17080:
(W)     mov (1|M0)               r8.0<1>:d     r9.0<0;1,0>:d                    {I@2}
        goto (8|M0)                          L17112                  L18696                
L17112:
        join (8|M0)                          L17144                                
L17128:
(W)     add (1|M0)               r20.7<1>:f    r21.2<0;1,0>:f    -r21.3<0;1,0>:f 
L17144:
        join (8|M0)                          L18696                                
L17160:
(W)     or (1|M0)                r2.0<1>:d     r5.5<0;1,0>:d     29:w               {Compacted}
(W)     shl (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     add (1|M0)               r6.0<1>:d     r3.0<0;1,0>:d     0x8180:uw              {I@1}
(W)     send.slm (1|M0)          r3       r6      null:0  0x0            0x02108500           {A@1,$4} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r3.0<0;1,0>:ud    0x7F800000:ud              {$4.dst}
(W&f1.1) cmp (8|M0)   (eq)f1.1   null<1>:d     r3.0<0;1,0>:d     r10.0<0;1,0>:d  
(W&f1.1) cmp (8|M0)   (ne)f1.1   null<1>:d     r8.4<0;1,0>:d     0:w              
(f1.1)  goto (8|M0)                          L17336                  L17336                
L17272:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r3.0<0;1,0>:ud    r10.0<0;1,0>:ud 
(f1.1)  goto (8|M0)                          L17336                  L17368                
L17304:
(W)     mov (1|M0)               r21.2<1>:f    r20.7<0;1,0>:f                   {F@1}
        goto (8|M0)                          L17336                  L17608                
L17336:
        join (8|M0)                          L17368                                
L17352:
(W)     add (1|M0)               r8.4<1>:d     r8.4<0;1,0>:d     -1:w              
L17368:
        join (8|M0)                          L17608                                
L17384:
(W)     mul (1|M0)               r2.0<1>:f     r3.0<0;1,0>:f     -1.442695e+00:f              
// scalar mass: exp2(-d * log2 e) (lane 0's walk in pick/choose/narrow)
(W)     math.exp (1|M0)          r21.3<1>:f    r2.0<0;1,0>:f                    {@1,$5}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:f     r21.3<0;1,0>:f    0.0:f               {$5.dst}
(f1.0)  goto (8|M0)                          L17480                  L17480                
L17448:
(W)     mov (1|M0)               r21.2<1>:f    r20.7<0;1,0>:f                  
        goto (8|M0)                          L17480                  L17608                
L17480:
        join (8|M0)                          L17608                                
L17496:
(W)     cmp (8|M0)    (lt)f0.1   null<1>:f     r20.7<0;1,0>:f    r21.3<0;1,0>:f  
(W)     bfn.0xFE (1|M0)          r9.0<1>:ud    r5.5<0;0>:ud      r8.1<0;0>:ud      r5.4<0>:ud       // s0|s1|s2
(~f0.1) goto (8|M0)                          L17576                  L17576                
L17544:
(W)     mov (1|M0)               r8.0<1>:d     r9.0<0;1,0>:d                    {I@2}
        goto (8|M0)                          L17576                  L18696                
L17576:
        join (8|M0)                          L17608                                
L17592:
(W)     add (1|M0)               r21.2<1>:f    r20.7<0;1,0>:f    -r21.3<0;1,0>:f 
L17608:
        join (8|M0)                          L18696                                
L17624:
(W)     or (1|M0)                r2.0<1>:d     r5.5<0;1,0>:d     30:w               {Compacted}
(W)     shl (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     add (1|M0)               r6.0<1>:d     r3.0<0;1,0>:d     0x8180:uw              {I@1}
(W)     send.slm (1|M0)          r3       r6      null:0  0x0            0x02108500           {A@1,$6} // wr:1+0, rd:1; load.slm.d32x1t.a32
        sync.nop                             null                             {Compacted,$6.dst}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r3.0<0;1,0>:ud    0x7F800000:ud              {F@4}
(W&f1.0) cmp (8|M0)   (eq)f1.0   null<1>:d     r3.0<0;1,0>:d     r10.0<0;1,0>:d  
(W&f1.0) cmp (8|M0)   (ne)f1.0   null<1>:d     r8.4<0;1,0>:d     0:w              
(f1.0)  goto (8|M0)                          L17808                  L17808                
L17744:
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r3.0<0;1,0>:ud    r10.0<0;1,0>:ud 
(f0.0)  goto (8|M0)                          L17808                  L17840                
L17776:
(W)     mov (1|M0)               r20.7<1>:f    r21.2<0;1,0>:f                   {F@1}
        goto (8|M0)                          L17808                  L18080                
L17808:
        join (8|M0)                          L17840                                
L17824:
(W)     add (1|M0)               r8.4<1>:d     r8.4<0;1,0>:d     -1:w              
L17840:
        join (8|M0)                          L18080                                
L17856:
(W)     mul (1|M0)               r2.0<1>:f     r3.0<0;1,0>:f     -1.442695e+00:f              
// scalar mass: exp2(-d * log2 e) (lane 0's walk in pick/choose/narrow)
(W)     math.exp (1|M0)          r21.3<1>:f    r2.0<0;1,0>:f                    {@1,$8}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:f     r21.3<0;1,0>:f    0.0:f               {$8.dst}
(f1.1)  goto (8|M0)                          L17952                  L17952                
L17920:
(W)     mov (1|M0)               r20.7<1>:f    r21.2<0;1,0>:f                  
        goto (8|M0)                          L17952                  L18080                
L17952:
        join (8|M0)                          L18080                                
L17968:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:f     r21.2<0;1,0>:f    r21.3<0;1,0>:f   {A@7}
(W)     bfn.0xFE (1|M0)          r9.0<1>:ud    r5.5<0;0>:ud      r5.7<0;0>:ud      r5.4<0>:ud       // s0|s1|s2
(~f1.0) goto (8|M0)                          L18048                  L18048                
L18016:
(W)     mov (1|M0)               r8.0<1>:d     r9.0<0;1,0>:d                    {I@2}
        goto (8|M0)                          L18048                  L18696                
L18048:
        join (8|M0)                          L18080                                
L18064:
(W)     add (1|M0)               r20.7<1>:f    r21.2<0;1,0>:f    -r21.3<0;1,0>:f 
L18080:
        join (8|M0)                          L18696                                
L18096:
(W)     or (1|M0)                r6.2<1>:d     r5.5<0;1,0>:d     31:w              
(W)     shl (1|M0)               r2.0<1>:d     r6.2<0;1,0>:d     2:w               {Compacted,I@1}
(W)     add (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     0x8180:uw              {I@1}
(W)     send.slm (1|M0)          r6       r3      null:0  0x0            0x02108500           {A@1,$9} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r6.0<0;1,0>:ud    0x7F800000:ud              {$9.dst}
(W&f0.1) cmp (8|M0)   (eq)f0.1   null<1>:d     r6.0<0;1,0>:d     r10.0<0;1,0>:d  
(W&f0.1) cmp (8|M0)   (ne)f0.1   null<1>:d     r8.4<0;1,0>:d     0:w              
(f0.1)  goto (8|M0)                          L18280                  L18280                
L18216:
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r6.0<0;1,0>:ud    r10.0<0;1,0>:ud 
(f0.1)  goto (8|M0)                          L18280                  L18312                
L18248:
(W)     mov (1|M0)               r6.1<1>:f     r20.7<0;1,0>:f                   {F@1}
        goto (8|M0)                          L18280                  L18552                
L18280:
        join (8|M0)                          L18312                                
L18296:
(W)     add (1|M0)               r8.4<1>:d     r8.4<0;1,0>:d     -1:w              
L18312:
        join (8|M0)                          L18552                                
L18328:
(W)     mul (1|M0)               r2.0<1>:f     r6.0<0;1,0>:f     -1.442695e+00:f              
// scalar mass: exp2(-d * log2 e) (lane 0's walk in pick/choose/narrow)
(W)     math.exp (1|M0)          r21.2<1>:f    r2.0<0;1,0>:f                    {@1,$12}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:f     r21.2<0;1,0>:f    0.0:f               {$12.dst}
(f0.0)  goto (8|M0)                          L18424                  L18424                
L18392:
(W)     mov (1|M0)               r6.1<1>:f     r20.7<0;1,0>:f                  
        goto (8|M0)                          L18424                  L18552                
L18424:
        join (8|M0)                          L18552                                
L18440:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:f     r20.7<0;1,0>:f    r21.2<0;1,0>:f  
(W)     bfn.0xFE (1|M0)          r9.0<1>:ud    r5.5<0;0>:ud      r5.6<0;0>:ud      r5.4<0>:ud       // s0|s1|s2
(~f1.1) goto (8|M0)                          L18520                  L18520                
L18488:
(W)     mov (1|M0)               r8.0<1>:d     r9.0<0;1,0>:d                    {I@2}
        goto (8|M0)                          L18520                  L18696                
L18520:
        join (8|M0)                          L18552                                
L18536:
(W)     add (1|M0)               r6.1<1>:f     r20.7<0;1,0>:f    -r21.2<0;1,0>:f 
L18552:
        join (8|M0)                          L18696                                
L18568:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r6.2<0;1,0>:ud    0xFFF:uw             
(f1.0)  goto (8|M0)                          L18632                  L18632                
L18600:
(W)     mov (1|M0)               r8.0<1>:d     r9.0<0;1,0>:d                   
        goto (8|M0)                          L18632                  L18696                
L18632:
        join (8|M0)                          L18696                                
L18648:
(W)     add (1|M0)               r5.5<1>:d     r5.5<0;1,0>:d     32:w              
(W)     mov (1|M0)               r8.5<1>:f     r6.1<0;1,0>:f                    {F@1}
(W)     jmpi                                 L3600                                
L18696:
        join (8|M0)                          L18752                                
L18712:
(W)     mov (2|M0)               r2.0<1>:f     r5.0<1;1,0>:f                    {Compacted}
(W)     send.ugm (1|M0)          null     r2      r8:1    0x0            0x02008584           {A@1,$13} // wr:1+1, rd:0; store.ugm.d32x1t.a64
        goto (8|M0)                          L18752                  L30672                
L18752:
        join (8|M0)                          L18864                                
L18768:
        cmp (8|M0)    (eq)f0.1   null<1>:w     r1.0<1;1,0>:w     0:w              
(~f0.1) goto (8|M0)                          L18864                  L30672                
L18800:
        sync.nop                             null                             {Compacted,$13.src}
(W)     mov (2|M0)               r2.0<1>:f     r5.0<1;1,0>:f                    {Compacted,$7.src}
(W)     mov (1|M0)               r3.0<1>:d     -1:w                               {$10.src}
(W)     send.ugm (1|M0)          null     r2      r3:1    0x0            0x02008584           {A@1,$14} // wr:1+1, rd:0; store.ugm.d32x1t.a64
        goto (8|M0)                          L18864                  L30672                
L18864:
        join (8|M0)                          L21136                                
L18880:
        cmp (8|M0)    (eq)f0.0   null<1>:w     r1.0<1;1,0>:w     0:w              
(~f0.0) goto (8|M0)                          L21136                  L30672                
L18912:
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r20.2<0;1,0>:d    0:w              
(W)     mov (1|M0)               r21.6<1>:f    r16.2<0;1,0>:f                  
(f1.1)  goto (8|M0)                          L20896                  L20896                
L18960:
(W)     mov (1|M0)               r21.3<1>:d    r4.4<0;1,0>:d                   
(W)     mov (1|M0)               r21.2<1>:d    r4.5<0;1,0>:d                   
(W)     addc (1|M0)              r9.0<1>:ud    r21.3<0;1,0>:ud   0x4:ud              {AccWrEn,I@2}
(W)     mov (2|M0)               r15.4<1>:d    0:w                              
        sync.allrd                           ($13,$14)                
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$7.src}
(W)     add (1|M0)               r15.2<1>:ud   r2.0<0;1,0>:ud    r21.2<0;1,0>:ud  {I@1}
L19064:
(W)     shl (1|M0)               r2.0<1>:d     r15.4<0;1,0>:d    1:w               {Compacted}
(W)     add (1|M0)               r15.4<1>:d    r15.4<0;1,0>:d    1:w              
(W)     shl (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.4<1>:ud    r2.0<0;1,0>:ud    30:w              
        sync.nop                             null                             {Compacted,$10.src}
(W)     addc (1|M0)              r3.0<1>:ud    r2.1<0;1,0>:ud    r9.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r15.4<0;1,0>:ud   r20.2<0;1,0>:ud 
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$11.src}
(W)     mov (1|M0)               r8.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r8.1<2>:ud    r6.0<0;0>:ud      r5.4<0;0>:ud      r15.2<0>:ud      {I@1}
(W)     send.ugm (1|M0)          r7       r8      null:0  0x0            0x02108580           {A@1,$15} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     add (1|M0)               r15.5<1>:d    r15.5<0;1,0>:d    r7.0<0;1,0>:d    {$15.dst}
(f1.0)  goto.b (8|M0)                        L19232                  L19064                
L19232:
        join (8|M0)                          L20896                                
L19248:
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r15.5<0;1,0>:d    0:w               {I@3}
(~f0.1) goto (8|M0)                          L19320                  L19320                
L19280:
(W)     mov (1|M0)               r15.7<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r15.6<1>:d    0:w                              
        goto (8|M0)                          L19320                  L19720                
L19320:
        join (8|M0)                          L19720                                
L19336:
(W)     addc (1|M0)              r2.0<1>:ud    r4.7<0;1,0>:ud    0x8:ud              {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r2.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r3.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(W)     send.ugm (1|M0)          r7       r6      null:0  0x0            0x02108580           {A@1,$0} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mul (1|M0)               r5.4<1>:f     r7.0<0;1,0>:f     -1.442695e+00:f               {$0.dst}
// scalar mass: exp2(-d * log2 e) (lane 0's walk in pick/choose/narrow)
(W)     math.exp (1|M0)          r15.7<1>:f    r5.4<0;1,0>:f                    {@1,$1}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:f     r15.7<0;1,0>:f    0.0:f               {$1.dst}
(f0.0)  goto (8|M0)                          L19496                  L19496                
L19464:
(W)     mov (1|M0)               r15.6<1>:d    0:w                              
        goto (8|M0)                          L19496                  L19720                
L19496:
        join (8|M0)                          L19720                                
L19512:
(W)     addc (1|M0)              r2.0<1>:ud    r4.7<0;1,0>:ud    0x10:ud              {AccWrEn}
// reciprocal: the Vulkan lowering of a division (tie mass in choose)
(W)     math.inv (1|M0)          r5.5<1>:f     r15.7<0;1,0>:f                   {$2}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:d     r2.0<0;1,0>:d                    {I@2}
(W)     add (1|M0)               r6.1<2>:ud    r3.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@2}
(W)     mov (1|M0)               r9.1<1>:f     r15.5<0;1,0>:ud                 
(W)     send.ugm (1|M0)          r7       r6      null:0  0x0            0x02109580           {A@1,$3} // wr:1+0, rd:1; load.ugm.d32x2t.a64
(W)     add (1|M0)               r5.4<1>:f     r7.1<0;1,0>:f     -r7.0<0;1,0>:f   {$3.dst}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     mul (1|M0)               r8.0<1>:f     r5.4<0;1,0>:f     r5.5<0;1,0>:f    {F@1}
(W)     rndu (1|M0)              r9.0<1>:f     r8.0<0;1,0>:f                    {Compacted,F@1}
        sync.nop                             null                             {Compacted,$11.dst}
(W)     sel (1|M0)    (ge)f0.0   r10.0<1>:f    r9.0<0;1,0>:f     1.0:f               {F@1}
(W)     sel (1|M0)    (lt)f0.0   r11.0<1>:f    r10.0<0;1,0>:f    r9.1<0;1,0>:f    {F@1}
(W)     mov (1|M0)               r15.6<1>:ud   r11.0<0;1,0>:f                   {F@1}
L19720:
        join (8|M0)                          L20896                                
L19736:
(W)     mov (1|M0)               r15.2<1>:d    0:w                              
(W)     mov (1|M0)               r15.3<1>:d    r15.6<0;1,0>:d                   {I@3}
(W)     mov (1|M0)               r20.7<1>:f    0.0:f                               {Compacted}
L19776:
(W)     shl (1|M0)               r2.0<1>:d     r15.2<0;1,0>:d    1:w               {Compacted,I@2}
(W)     add (1|M0)               r15.2<1>:d    r15.2<0;1,0>:d    1:w              
(W)     shl (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.4<1>:ud    r2.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r3.0<1>:ud    r2.1<0;1,0>:ud    r21.3<0;1,0>:ud  {AccWrEn,I@2}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r15.2<0;1,0>:ud   r20.2<0;1,0>:ud 
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r8.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r8.1<2>:ud    r6.0<0;0>:ud      r5.4<0;0>:ud      r21.2<0>:ud      {I@1}
(W)     send.ugm (1|M0)          r7       r8      null:0  0x0            0x02109580           {A@1,$4} // wr:1+0, rd:1; load.ugm.d32x2t.a64
(W)     sel (1|M0)    (lt)f0.0   r5.0<1>:ud    r7.1<0;1,0>:ud    r15.3<0;1,0>:ud  {$4.dst}
(W)     mov (1|M0)               r9.0<1>:f     r5.0<0;1,0>:ud                   {Compacted,I@1}
        sync.nop                             null                             {Compacted,$11.dst}
(W)     mad (1|M0)               r10.0<1>:f    r7.0<0;0>:f       r15.7<0;0>:f      r9.0<0>:f        {Compacted,F@1}
(W)     add (1|M0)               r20.7<1>:f    r20.7<0;1,0>:f    r10.0<0;1,0>:f   {F@1}
(~f1.1) goto (8|M0)                          L20000                  L20000                
L19976:
(W)     add (1|M0)               r15.3<1>:d    r15.3<0;1,0>:d    -r5.0<0;1,0>:d   {Compacted}
(W)     jmpi                                 L19776                                
L20000:
        join (8|M0)                          L20896                                
L20016:
(W)     mul (1|M0)               r10.2<1>:f    r21.6<0;1,0>:f    r20.7<0;1,0>:f   {F@1}
(W)     mov (1|M0)               r15.3<1>:d    0:w                              
(W)     mov (1|M0)               r21.5<1>:d    r15.6<0;1,0>:d                  
(W)     mov (1|M0)               r21.4<1>:d    0:w                              
(W)     mov (2|M0)               r15.4<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r15.2<1>:d    r15.6<0;1,0>:d                  
L20104:
(W)     shl (1|M0)               r2.0<1>:d     r15.3<0;1,0>:d    1:w               {Compacted,I@4}
(W)     shl (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     shr (1|M0)               r5.4<1>:ud    r2.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r3.0<1>:ud    r2.1<0;1,0>:ud    r21.3<0;1,0>:ud  {AccWrEn,I@2}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r8.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r8.1<2>:ud    r6.0<0;0>:ud      r5.4<0;0>:ud      r21.2<0>:ud      {I@1}
(W)     send.ugm (1|M0)          r7       r8      null:0  0x0            0x02109580           {A@1,$5} // wr:1+0, rd:1; load.ugm.d32x2t.a64
(W)     sel (1|M0)    (lt)f0.0   r5.7<1>:ud    r7.1<0;1,0>:ud    r15.2<0;1,0>:ud  {$5.dst}
(W)     mov (1|M0)               r9.0<1>:f     r5.7<0;1,0>:ud                   {Compacted,I@1}
(W)     mad (1|M0)               r5.5<1>:f     r7.0<0;0>:f       r15.7<0;0>:f      r9.0<0>:f        {F@1}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:f     r5.5<0;1,0>:f     0.0:f               {F@1}
(f1.0)  goto (8|M0)                          L20336                  L20336                
L20272:
(W)     mov (1|M0)               r5.6<1>:f     r15.5<0;1,0>:f                  
(W)     mov (1|M0)               r5.4<1>:f     r15.4<0;1,0>:f                  
(W)     mov (2|M0)               r5.0<1>:d     r21.4<1;1,0>:d                  
        goto (8|M0)                          L20336                  L20512                
L20336:
        join (8|M0)                          L20512                                
L20352:
(W)     add (1|M0)               r5.5<1>:f     r15.5<0;1,0>:f    r5.5<0;1,0>:f   
(W)     mov (1|M0)               r10.4<1>:d    r15.3<0;1,0>:d                  
(W)     cmp (8|M0)    (lt)f1.0   null<1>:f     r10.2<0;1,0>:f    r5.5<0;1,0>:f    {A@1}
(W)     mov (1|M0)               r10.7<1>:f    r15.5<0;1,0>:f                  
(W)     mov (1|M0)               r10.6<1>:d    r15.2<0;1,0>:d                  
(f1.0)  goto (8|M0)                          L20512                  L20800                
L20448:
(W)     mov (1|M0)               r5.6<1>:f     r5.5<0;1,0>:f                   
(W)     mov (1|M0)               r5.4<1>:f     r15.5<0;1,0>:f                  
(W)     mov (1|M0)               r5.0<1>:d     r15.3<0;1,0>:d                  
(W)     mov (1|M0)               r5.1<1>:d     r15.2<0;1,0>:d                  
L20512:
        join (8|M0)                          L20744                                
L20528:
(W)     add (1|M0)               r5.5<1>:d     r15.3<0;1,0>:d    1:w               {F@2}
(W)     mov (1|M0)               r10.3<1>:f    r5.4<0;1,0>:f                    {F@1}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r5.5<0;1,0>:ud    r20.2<0;1,0>:ud  {I@1}
(W)     mov (1|M0)               r10.0<1>:f    r5.0<0;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r10.1<1>:d    r5.1<0;1,0>:d                   
(~f0.1) goto (8|M0)                          L20744                  L20744                
L20616:
(W)     add (1|M0)               r15.6<1>:d    r15.2<0;1,0>:d    -r5.7<0;1,0>:d  
(W)     mov (1|M0)               r15.3<1>:d    r5.5<0;1,0>:d                   
(W)     mov (1|M0)               r21.5<1>:d    r5.1<0;1,0>:d                   
(W)     mov (1|M0)               r21.4<1>:d    r5.0<0;1,0>:d                   
(W)     mov (1|M0)               r15.4<1>:f    r5.4<0;1,0>:f                   
(W)     mov (1|M0)               r15.5<1>:f    r5.6<0;1,0>:f                   
(W)     mov (1|M0)               r15.2<1>:d    r15.6<0;1,0>:d                   {I@4}
(W)     jmpi                                 L20104                                
L20744:
        join (8|M0)                          L20800                                
L20760:
(W)     mov (1|M0)               r5.0<1>:f     r10.3<0;1,0>:f                   {Compacted,A@4}
(W)     mov (2|M0)               r10.4<1>:d    r10.0<1;1,0>:d                   {F@4}
        goto (8|M0)                          L20800                  L20840                
L20800:
        join (8|M0)                          L20840                                
L20816:
(W)     mov (1|M0)               r5.0<1>:f     r10.7<0;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r10.5<1>:d    r10.6<0;1,0>:d                  
L20840:
        join (8|M0)                          L20896                                
L20856:
(W)     mov (1|M0)               r5.1<1>:f     r5.0<0;1,0>:f                    {Compacted,F@1}
(W)     mov (1|M0)               r5.0<1>:d     r10.5<0;1,0>:d                   {A@1}
        goto (8|M0)                          L20896                  L20968                
L20896:
        join (8|M0)                          L20968                                
L20912:
(W)     mul (1|M0)               r10.2<1>:f    r21.6<0;1,0>:f    0.0:f               {$11.dst}
(W)     mov (1|M0)               r5.1<1>:f     0.0:f                               {Compacted}
(W)     mov (1|M0)               r10.4<1>:d    0:w                              
(W)     mov (1|M0)               r5.0<1>:d     0:w                              
L20968:
        join (8|M0)                          L21136                                
L20984:
        sync.allrd                           ($13,$14)                
(W)     addc (1|M0)              r2.0<1>:ud    r4.7<0;1,0>:ud    0x18:ud              {AccWrEn,$7.src}
(W)     add (1|M0)               r7.2<1>:f     r10.2<0;1,0>:f    -r5.1<0;1,0>:f   {F@1}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$10.src}
(W)     mov (1|M0)               r7.0<1>:d     r10.4<0;1,0>:d                   {I@5}
(W)     mov (1|M0)               r7.1<1>:d     r5.0<0;1,0>:d                    {I@5}
        sync.nop                             null                             {Compacted,$11.src}
(W)     mov (1|M0)               r6.0<2>:f     r2.0<0;1,0>:f                    {Compacted,I@4}
(W)     add (1|M0)               r6.1<2>:ud    r3.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@3}
(W)     send.ugm (1|M0)          null     r6      r7:1    0x0            0x0200A584           {A@1,$6} // wr:1+1, rd:0; store.ugm.d32x3t.a64
        goto (8|M0)                          L21136                  L30672                
L21136:
        join (8|M0)                          L24624                                
L21152:
(W)     shl (1|M0)               r5.4<1>:d     r20.3<0;1,0>:d    12:w              
(W)     cmp (8|M0)    (ge)f0.1   null<1>:f     r21.1<0;1,0>:f    1.0:f              
        sync.allrd                           ($7,$13,$14)                
(W)     add (1|M0)               r2.0<1>:d     r5.4<0;1,0>:d     4096:w               {I@1}
(W)     sel (1|M0)    (lt)f0.0   r5.1<1>:ud    r2.0<0;1,0>:ud    r5.2<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L21280                  L21280                
L21248:
(W)     mov (1|M0)               r5.0<1>:d     2139095040:d                              
        goto (8|M0)                          L21280                  L21376                
L21280:
        join (8|M0)                          L21376                                
L21296:
(W)     addc (1|M0)              r2.0<1>:ud    r4.7<0;1,0>:ud    0x8:ud              {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$10.src}
        sync.allrd                           ($6,$11)                
(W)     mov (1|M0)               r6.0<2>:f     r2.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r3.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(W)     send.ugm (1|M0)          r5       r6      null:0  0x0            0x02108580           {A@1,$8} // wr:1+0, rd:1; load.ugm.d32x1t.a64
L21376:
        join (8|M0)                          L24624                                
L21392:
        add (8|M0)               r39.0<1>:d    r5.4<0;1,0>:d     r22.0<1;1,0>:d   {Compacted,$8.dst}
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r39.0<1;1,0>:ud   r5.1<0;1,0>:ud   {I@1}
(f0.0)  goto (8|M0)                          L21472                  L21472                
L21432:
        mov (8|M0)               r53.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r55.0<1>:d    0:w                              
        goto (8|M0)                          L21472                  L23408                
L21472:
        join (8|M0)                          L23408                                
L21488:
(W)     cmp (8|M0)    (gt)f0.1   null<1>:f     r15.0<0;1,0>:f    0.0:f              
(W)     mul (1|M0)               r5.7<1>:f     r15.0<0;1,0>:f    0.5:f               {Compacted}
(W)     add (1|M0)               r5.6<1>:d     r15.1<0;1,0>:d    1:w              
(W)     mov (1|M0)               r5.5<1>:d     r4.0<0;1,0>:d                   
(W)     mov (1|M0)               r5.4<1>:d     r4.1<0;1,0>:d                   
        mov (8|M0)               r55.0<1>:d    0:w                              
        mov (8|M0)               r53.0<1>:f    0.0:f                               {Compacted}
L21584:
        shl (8|M0)               r2.0<1>:d     r39.0<1;1,0>:d    2:w               {Compacted}
        shr (8|M0)               r8.0<1>:ud    r39.0<1;1,0>:ud   30:w              
        sync.nop                             null                             {Compacted,$10.src}
        addc (8|M0)              r3.0<1>:ud    r2.0<1;1,0>:ud    r5.5<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        sync.nop                             null                             {Compacted,$6.src}
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,$11.src}
        sync.nop                             null                             {Compacted,$11.dst}
        add3 (8|M0)              r10.1<2>:ud   r6.0<1;0>:ud      r8.0<1;0>:ud      r5.4<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r3.0<1;1,0>:d                   
        send.ugm (8|M0)          r32      r10     null:0  0x0            0x04100580           {A@1,$9} // wr:2+0, rd:1; load.ugm.d32.a64
        cmp (8|M0)    (eq)f1.1   null<1>:f     (abs)r32.0<1;1,0>:f  inf:f            {$9.dst}
(~f1.1) goto (8|M0)                          L21760                  L21760                
L21728:
        mov (8|M0)               r27.0<1>:d    2139095040:d                              
        goto (8|M0)                          L21760                  L23152                
L21760:
        join (8|M0)                          L23152                                
L21776:
        cmp (8|M0)    (eq)f1.0   null<1>:f     r32.0<1;1,0>:f    r15.0<0;1,0>:f  
(~f1.0) goto (8|M0)                          L21840                  L21840                
L21808:
        mov (8|M0)               r27.0<1>:d    0:w                              
        goto (8|M0)                          L21840                  L23152                
L21840:
        join (8|M0)                          L23152                                
L21856:
        cmp (8|M0)    (lt)f1.1   null<1>:f     r32.0<1;1,0>:f    0.0:f               {I@7}
(W)     mov (1|M0)               r2.0<1>:hf    0x1:hf                             
(f0.1)  sel (8|M0)               r6.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw              {F@1}
(f1.1)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        and (8|M0)    (ne)f1.1   null<1>:uw    r3.0<1;1,0>:uw    r6.0<1;1,0>:uw   {I@1}
(~f1.1) goto (8|M0)                          L21992                  L21992                
L21952:
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   r15.0<0;1,0>:f    -r32.0<1;1,0>:f  {Compacted}
        cmp (8|M0)    (ge)f0.0   null<1>:f     acc0.0<1;1,0>:f   1.7e+38:f              
(f0.0)  goto (8|M0)                          L21992                  L22048                
L21992:
        join (8|M0)                          L22048                                
L22008:
        add (8|M0)               r26.0<1>:f    r15.0<0;1,0>:f    -r32.0<1;1,0>:f  {Compacted}
        mov (8|M0)               r52.0<1>:d    r15.1<0;1,0>:d                  
        goto (8|M0)                          L22048                  L22104                
L22048:
        join (8|M0)                          L22104                                
L22064:
        mul (8|M0)               acc0.0<1>:f   r32.0<1;1,0>:f    0.5:f               {Compacted}
        mov (8|M0)               r52.0<1>:d    r5.6<0;1,0>:d                   
        add (8|M0)               r26.0<1>:f    r5.7<0;1,0>:f     -acc0.0<1;1,0>:f
L22104:
        join (8|M0)                          L23152                                
L22120:
        mov (8|M0)               r2.0<1>:f     (abs)r26.0<1;1,0>:f              {Compacted,F@1}
        cmp (8|M0)    (eq)f1.0   null<1>:f     (abs)r26.0<1;1,0>:f  inf:f           
        add (8|M0)               r3.0<1>:d     r2.0<1;1,0>:d     -2139095041:d               {F@2}
(~f1.0) cmp (8|M0)    (lt)f1.0   null<1>:ud    r3.0<1;1,0>:ud    0x80FFFFFF:ud              {A@1}
(f1.0)  goto (8|M0)                          L22328                  L22328                
L22192:
        bfn.0xF8 (8|M0)          r2.0<1>:ud    r26.0<1;0>:ud     r20.5<0;0>:ud     r20.4<0>:ud      // s0&s1|s2
        shr (8|M0)               r3.0<1>:ud    r26.0<1;1,0>:ud   23:w              
        cmp (8|M0)    (ne)f1.1   null<1>:f     r2.0<1;1,0>:f     1.0:f               {I@2}
        and (8|M0)               r38.0<1>:d    r26.0<1;1,0>:d    -2147483648:d              
        and (8|M0)               acc0.0<1>:d   r3.0<1;1,0>:d     255:w               {Compacted,I@2}
(f1.1)  sel (8|M0)               r8.0<1>:f     r2.0<1;1,0>:f     0.5:f              
        add (8|M0)               r47.0<1>:d    acc0.0<1;1,0>:d   -126:w              
        bfn.0xF8 (8|M0)          r38.0<1>:ud   r8.0<1;0>:ud      r20.6<0;0>:ud     r38.0<1>:ud      {A@1} // s0&s1|s2
        goto (8|M0)                          L22328                  L22664                
L22328:
        join (8|M0)                          L22664                                
L22344:
        cmp (8|M0)    (ne)f1.0   null<1>:f     (abs)r26.0<1;1,0>:f  inf:f           
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:f     (abs)r26.0<1;1,0>:f  (abs)r26.0<1;1,0>:f
(f1.0)  cmp (8|M0)    (ne)f1.0   null<1>:f     r26.0<1;1,0>:f    0.0:f              
(f1.0)  goto (8|M0)                          L22456                  L22456                
L22408:
        sel (8|M0)    (ne)f0.0   r38.0<1>:f    r26.0<1;1,0>:f    0.0:f               {I@4}
        mov (8|M0)               r47.0<1>:d    0:w                              
        goto (8|M0)                          L22456                  L22664                
L22456:
        join (8|M0)                          L22664                                
L22472:
        and (8|M0)               r2.0<1>:d     r26.0<1;1,0>:d    8388607:d              
        shr (8|M0)               r14.0<1>:ud   r26.0<1;1,0>:ud   23:w              
        lzd (8|M0)               r8.0<1>:ud    r2.0<1;1,0>:ud                   {I@2}
        and (8|M0)               r12.0<1>:d    r26.0<1;1,0>:d    -2147483648:d              
        add (8|M0)               acc0.0<1>:d   r8.0<1;1,0>:d     24:w               {Compacted,I@2}
        and (8|M0)               acc2.0<1>:d   r14.0<1;1,0>:d    255:w               {Compacted}
        and (8|M0)               acc0.0<1>:d   acc0.0<1;1,0>:d   31:w              
        add3 (8|M0)              r47.0<1>:d    acc2.0<1;0>:d     -r8.0<1;0>:d      -117:w              
        shl (8|M0)               r9.0<1>:d     r26.0<1;1,0>:d    acc0.0<1;1,0>:d 
        bfn.0xF8 (8|M0)          r3.0<1>:ud    r9.0<1;0>:ud      r20.5<0;0>:ud     r20.4<0>:ud      {I@1} // s0&s1|s2
        cmp (8|M0)    (ne)f1.0   null<1>:f     r3.0<1;1,0>:f     1.0:f               {I@1}
(f1.0)  sel (8|M0)               r6.0<1>:f     r3.0<1;1,0>:f     0.5:f              
        bfn.0xF8 (8|M0)          r38.0<1>:ud   r6.0<1;0>:ud      r20.6<0;0>:ud     r12.0<1>:ud      {F@1} // s0&s1|s2
L22664:
        join (8|M0)                          L23152                                
L22680:
        add (8|M0)               r43.0<1>:d    r47.0<1;1,0>:d    r52.0<1;1,0>:d   {Compacted}
        cmp (8|M0)    (gt)f0.0   null<1>:d     r43.0<1;1,0>:d    10:w               {I@1}
(~f0.0) goto (8|M0)                          L22752                  L22752                
L22720:
        mov (8|M0)               r27.0<1>:d    2139095040:d                              
        goto (8|M0)                          L22752                  L23152                
L22752:
        join (8|M0)                          L23152                                
L22768:
        cmp (8|M0)    (lt)f1.1   null<1>:d     r43.0<1;1,0>:d    -149:w              
(~f1.1) goto (8|M0)                          L22832                  L22832                
L22800:
        mov (8|M0)               r27.0<1>:d    0:w                              
        goto (8|M0)                          L22832                  L23152                
L22832:
        join (8|M0)                          L23152                                
L22848:
        cmp (8|M0)    (lt)f0.0   null<1>:d     r43.0<1;1,0>:d    -124:w               {Compacted}
(W)     mov (1|M0)               r3.2<1>:hf    7.390976e-06:hf                             
(W)     mov (1|M0)               r3.0<1>:f     0x1800000:f                               {Compacted}
        mul (8|M0)               acc0.0<1>:f   r38.0<1;1,0>:f    r21.0<0;1,0>:f   {Compacted}
(f0.0)  sel (8|M0)               r7.0<2>:b     r3.2<0;1,0>:w     0:w               {F@3}
(f0.0)  sel (8|M0)               acc1.0<1>:f   r3.0<0;1,0>:f     1.0:f               {F@2}
        add (8|M0)               r8.0<1>:d     r7.0<2;1,0>:ub    r43.0<1;1,0>:d   {I@1}
        cmp (8|M0)    (lt)f1.0   null<1>:d     r8.0<1;1,0>:d     -124:w               {I@1}
        cmp (8|M0)    (gt)f0.0   null<1>:d     r8.0<1;1,0>:d     127:w               {F@1}
(f1.0)  sel (8|M0)               r11.0<2>:b    r3.2<0;1,0>:w     0:w              
(f1.0)  sel (8|M0)               acc2.0<1>:f   r3.0<0;1,0>:f     1.0:f              
(~f0.0) sel (8|M0)               r12.0<1>:d    r11.0<2;1,0>:ub   -127:w               {I@1}
(~f0.0) sel (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   0x7F000000:f              
        add (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    r8.0<1;1,0>:d    {Compacted,I@1}
        shl (8|M0)               r13.0<1>:d    r12.0<1;1,0>:d    23:w               {Compacted,I@1}
        cmp (8|M0)    (lt)f1.0   null<1>:d     r12.0<1;1,0>:d    -124:w               {F@2}
        cmp (8|M0)    (gt)f0.0   null<1>:d     r12.0<1;1,0>:d    127:w               {F@1}
        add (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    1065353216:d               {I@3}
(~f1.0) sel (8|M0)               r14.0<1>:f    r13.0<1;1,0>:f    0x1800000:f               {I@1}
(f0.0)  mov (8|M0)               r14.0<1>:f    0x7F000000:f                              
        mul (8|M0)               r14.0<1>:f    acc0.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted,F@1}
        mul (8|M0)               r14.0<1>:f    acc1.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted,F@1}
        mul (8|M0)               r27.0<1>:f    acc2.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted,F@1}
L23152:
        join (8|M0)                          L23408                                
L23168:
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r27.0<1;1,0>:ud   r5.0<0;1,0>:ud   {F@1}
(f1.1)  goto (8|M0)                          L23296                  L23296                
L23200:
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r27.0<1;1,0>:ud   0x7F800000:ud             
(W)     mov (1|M0)               r2.0<1>:hf    0x1:hf                             
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:d     r27.0<1;1,0>:d    r5.0<0;1,0>:d   
(f0.0)  sel (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:w     0:w               {F@1}
        add (8|M0)               r55.0<1>:d    r55.0<1;1,0>:d    acc0.0<1;1,0>:d 
        goto (8|M0)                          L23296                  L23352                
L23296:
        join (8|M0)                          L23352                                
L23312:
        mul (8|M0)               r2.0<1>:f     r27.0<1;1,0>:f    -1.442695e+00:f               {I@4}
// mass of eight ids at once: exp2(-d * log2 e)
        math.exp (8|M0)          r3.0<1>:f     r2.0<1;1,0>:f                    {@1,$12}
        add (8|M0)               r53.0<1>:f    r53.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$12.dst}
L23352:
        join (8|M0)                          L23408                                
L23368:
        add (8|M0)               r39.0<1>:d    r39.0<1;1,0>:d    128:w               {Compacted}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r39.0<1;1,0>:ud   r5.1<0;1,0>:ud   {I@1}
(f1.0)  goto.b (8|M0)                        L23408                  L21584                
L23408:
        join (8|M0)                          L24624                                
L23424:
(W)     mov (8|M0)               r2.0<1>:d     0:w                              
        sync.nop                             null                             {Compacted,$6.src}
        mov (8|M0)               r6.0<1>:w     0x76543210:v                               {$11.src}
        mov (8|M0)               r2.0<1>:f     r55.0<1;1,0>:f                   {Compacted,I@2}
        cmp (8|M0)    (eq)f0.0   null<1>:w     r6.0<1;1,0>:w     0:w               {I@1}
        sync.nop                             null                             {Compacted,$10.src}
(W)     add (4|M0)               r3.0<1>:d     r2.0<1;1,0>:d     r2.4<1;1,0>:d    {F@1}
(W)     mov (4|M0)               r9.0<1>:f     r53.0<1;1,0>:f                  
(W)     add (2|M0)               r5.4<1>:d     r3.0<1;1,0>:d     r3.2<1;1,0>:d    {I@1}
(W)     mov (4|M0)               r15.4<1>:f    r53.4<1;1,0>:f                  
        sync.nop                             null                             {Compacted,$11.dst}
(W)     add (1|M0)               r10.0<1>:d    r5.4<0;1,0>:d     r5.5<0;1,0>:d    {I@1}
(~f0.0) goto (8|M0)                          L23776                  L23776                
L23600:
(W)     add (1|M0)               r2.0<1>:f     r9.0<0;1,0>:f     r9.1<0;1,0>:f    {Compacted,F@2}
(W)     add (1|M0)               r2.1<1>:f     r9.2<0;1,0>:f     r9.3<0;1,0>:f   
(W)     add (1|M0)               r3.1<1>:f     r15.4<0;1,0>:f    r15.5<0;1,0>:f   {F@3}
(W)     add (1|M0)               r3.2<1>:f     r15.6<0;1,0>:f    r15.7<0;1,0>:f  
(W)     shl (1|M0)               r6.1<1>:d     r19.8<0;1,0>:ub   2:w              
(W)     add (1|M0)               r3.0<1>:f     r2.0<0;1,0>:f     r2.1<0;1,0>:f    {Compacted,F@3}
(W)     add (1|M0)               r5.4<1>:f     r3.1<0;1,0>:f     r3.2<0;1,0>:f    {A@2}
(W)     add (1|M0)               r7.0<1>:d     r6.1<0;1,0>:d     0x8100:uw              {I@1}
(W)     add (1|M0)               r8.0<1>:d     r6.1<0;1,0>:d     0x8140:uw             
(W)     add (1|M0)               r6.0<1>:f     r3.0<0;1,0>:f     r5.4<0;1,0>:f    {Compacted,F@1}
(W)     send.slm (1|M0)          null     r7      r6:1    0x0            0x02008504           {A@1,$15} // wr:1+1, rd:0; store.slm.d32x1t.a32
        sync.nop                             null                             {Compacted,I@1}
(W)     send.slm (1|M0)          null     r8      r10:1   0x0            0x02008504           {$0} // wr:1+1, rd:0; store.slm.d32x1t.a32
L23776:
        join (8|M0)                          L24624                                
L23792:
(W)     send.slm (1|M0)          r2       r19     null:0  0x0            0x0210001F           {$1} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted}
(W)     mov (2|M0)               r3.10<1>:ub   r19.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$1.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$2} // wr:1+0, rd:0; signal barrier
// Workgroup barrier of one of the passes (histogram bins, narrow totals, mass partials or the pick distances are visible to all subgroups)
(W)     sync.bar                             null                            
        cmp (8|M0)    (eq)f1.1   null<1>:w     r1.0<1;1,0>:w     0:w              
(~f1.1) goto (8|M0)                          L24624                  L30672                
L23912:
(W)     mov (1|M0)               r2.0<1>:ud    0x8100:uw                             
(W)     mov (1|M0)               r6.0<1>:ud    0x8140:uw                              {$15.src}
        sync.nop                             null                             {Compacted,$2.src}
(W)     send.slm (1|M0)          r3       r2      null:0  0x0            0x0210C500           {A@2,$3} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     mov (1|M0)               r7.0<1>:ud    0x8120:uw                             
        sync.nop                             null                             {Compacted,$0.src}
(W)     send.slm (1|M0)          r10      r6      null:0  0x0            0x0210C500           {A@2,$4} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     send.slm (1|M0)          r8       r7      null:0  0x0            0x0210C500           {A@1,$5} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     mov (1|M0)               r11.0<1>:ud   0x8160:uw                             
(W)     shl (1|M0)               r5.5<1>:d     r20.3<0;1,0>:d    1:w              
        sync.nop                             null                             {Compacted,$3.src}
(W)     send.slm (1|M0)          r2       r11     null:0  0x0            0x0210C500           {A@2,$9} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     add (1|M0)               r5.4<1>:f     r3.0<0;1,0>:f     r3.1<0;1,0>:f    {$3.dst}
(W)     add (1|M0)               r6.2<1>:f     r3.2<0;1,0>:f     r3.3<0;1,0>:f    {$4.src}
(W)     add (1|M0)               r6.1<1>:f     r5.4<0;1,0>:f     0.0:f               {F@2}
(W)     add (1|M0)               r9.1<1>:f     r3.4<0;1,0>:f     r3.5<0;1,0>:f   
(W)     add (1|M0)               r9.0<1>:f     r6.1<0;1,0>:f     r6.2<0;1,0>:f    {F@2}
(W)     add (1|M0)               r11.2<1>:f    r3.6<0;1,0>:f     r3.7<0;1,0>:f    {$9.src}
(W)     add (1|M0)               r11.1<1>:f    r9.0<0;1,0>:f     r9.1<0;1,0>:f    {F@2}
(W)     add (1|M0)               r12.0<1>:d    r10.2<0;1,0>:d    r10.3<0;1,0>:d   {$4.dst}
(W)     add (1|M0)               r5.4<1>:f     r8.0<0;1,0>:f     r8.1<0;1,0>:f    {$5.dst}
(W)     add (1|M0)               r12.1<1>:f    r11.1<0;1,0>:f    r11.2<0;1,0>:f   {F@2}
(W)     add (1|M0)               r14.0<1>:d    r10.4<0;1,0>:d    r10.5<0;1,0>:d  
(W)     add (1|M0)               r5.7<1>:d     r10.6<0;1,0>:d    r10.7<0;1,0>:d  
(W)     add (1|M0)               r6.1<1>:f     r8.2<0;1,0>:f     r8.3<0;1,0>:f   
(W)     shl (1|M0)               r6.2<1>:d     r5.5<0;1,0>:d     2:w               {I@4}
(W)     add3 (1|M0)              r5.6<1>:d     r10.0<0;0>:d      r10.1<0;0>:d      r12.0<0>:d       {I@4}
(W)     add (1|M0)               r6.0<1>:f     r12.1<0;1,0>:f    r5.4<0;1,0>:f    {F@2}
(W)     add (1|M0)               r3.3<1>:f     r8.4<0;1,0>:f     r8.5<0;1,0>:f   
(W)     add (1|M0)               r3.1<1>:d     r2.0<0;1,0>:d     r2.1<0;1,0>:d    {$9.dst}
(W)     add (1|M0)               r9.0<1>:d     r2.2<0;1,0>:d     r2.3<0;1,0>:d   
(W)     addc (1|M0)              r7.0<1>:ud    r6.2<0;1,0>:ud    r4.4<0;1,0>:ud   {AccWrEn,I@4}
(W)     add3 (1|M0)              r3.0<1>:d     r5.6<0;0>:d       r14.0<0;0>:d      r5.7<0>:d        {I@4}
(W)     add (1|M0)               r3.2<1>:f     r6.0<0;1,0>:f     r6.1<0;1,0>:f    {F@2}
(W)     add (1|M0)               r7.4<1>:f     r8.6<0;1,0>:f     r8.7<0;1,0>:f   
(W)     add (1|M0)               r7.3<1>:d     r2.4<0;1,0>:d     r2.5<0;1,0>:d   
(W)     add (1|M0)               r12.0<1>:d    r2.6<0;1,0>:d     r2.7<0;1,0>:d   
(W)     shr (1|M0)               r12.1<1>:ud   r5.5<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r7.1<1>:d     r3.0<0;0>:d       r3.1<0;0>:d       r9.0<0>:d        {I@5}
(W)     add (1|M0)               r7.2<1>:f     r3.2<0;1,0>:f     r3.3<0;1,0>:f    {F@2}
(W)     mov (1|M0)               r14.0<2>:f    r7.0<0;1,0>:f                    {Compacted}
(W)     add3 (1|M0)              r14.1<2>:ud   r10.0<0;0>:ud     r12.1<0;0>:ud     r4.5<0>:ud       {I@2}
(W)     add3 (1|M0)              r11.1<1>:d    r7.1<0;0>:d       r7.3<0;0>:d       r12.0<0>:d       {I@2}
(W)     add (1|M0)               r11.0<1>:f    r7.2<0;1,0>:f     r7.4<0;1,0>:f    {F@2}
(W)     send.ugm (1|M0)          null     r14     r11:1   0x0            0x02009584           {A@1,$12} // wr:1+1, rd:0; store.ugm.d32x2t.a64
        goto (8|M0)                          L24624                  L30672                
L24624:
        join (8|M0)                          L30672                                
L24640:
// test the pass number (mode, r5.3)
(W)     cmp (8|M0)    (lt)f1.0   null<1>:d     r5.3<0;1,0>:d     1:w              
(f1.0)  goto (8|M0)                          L30136                  L30136                
L24672:
// test the pass number (mode, r5.3)
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r5.3<0;1,0>:d     2:w              
(f0.1)  goto (8|M0)                          L27344                  L27344                
L24704:
        shl (8|M0)               r56.0<1>:d    r22.0<1;1,0>:d    6:w               {Compacted}
(W)     mov (1|M0)               r5.0<1>:d     0:w                               {$8.dst}
L24728:
        or (8|M0)                acc0.0<1>:d   r56.0<1;1,0>:d    r5.0<0;1,0>:d    {I@1}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r5.0<0;1,0>:ud    0x3F:uw             
        sync.allrd                           ($1,$2,$14)                
        mov (8|M0)               r3.0<1>:f     0.0:f                               {Compacted,$10.src}
        sync.nop                             null                             {Compacted,$13.src}
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$7.src}
        send.slm (8|M0)          null     r2      r3:1    0x0            0x02000504           {A@1,$1} // wr:1+1, rd:0; store.slm.d32.a32
(~f0.0) goto (8|M0)                          L24864                  L24864                
L24840:
(W)     add (1|M0)               r5.0<1>:d     r5.0<0;1,0>:d     1:w               {Compacted}
(W)     jmpi                                 L24728                                
L24864:
        join (8|M0)                          L27344                                
L24880:
(W)     shl (1|M0)               r2.0<1>:d     r20.3<0;1,0>:d    12:w               {Compacted,$1.src}
        sync.allrd                           ($6,$8,$15)                
(W)     addc (1|M0)              r6.0<1>:ud    r4.7<0;1,0>:ud    0x8:ud              {AccWrEn,$11.src}
(W)     add (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     4096:w               {I@2}
        add (8|M0)               r40.0<1>:d    r2.0<0;1,0>:d     r22.0<1;1,0>:d   {Compacted}
(W)     sel (1|M0)    (lt)f0.0   r5.2<1>:ud    r2.1<0;1,0>:ud    r5.2<0;1,0>:ud   {I@2}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r40.0<1;1,0>:ud   r5.2<0;1,0>:ud   {I@2}
(W)     add (1|M0)               r5.0<1>:ud    r3.0<0;1,0>:ud    r4.6<0;1,0>:ud   {Compacted,I@2}
(~f1.1) goto (8|M0)                          L26904                  L26904                
L25008:
(W)     mov (1|M0)               r2.0<2>:f     r6.0<0;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r2.1<2>:d     r5.0<0;1,0>:d                    {I@2}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:f     r15.0<0;1,0>:f    0.0:f              
(W)     send.ugm (1|M0)          r5       r2      null:0  0x0            0x02109580           {A@1,$3} // wr:1+0, rd:1; load.ugm.d32x2t.a64
(W)     mul (1|M0)               r15.2<1>:f    r15.0<0;1,0>:f    0.5:f               {Compacted}
(W)     add (1|M0)               r5.7<1>:d     r15.1<0;1,0>:d    1:w               {$3.dst}
(W)     mov (1|M0)               r5.5<1>:d     r4.0<0;1,0>:d                   
(W)     mov (1|M0)               r5.4<1>:d     r4.1<0;1,0>:d                   
(W)     and (1|M0)               r5.6<1>:d     r5.1<0;1,0>:d     31:w              
L25136:
        shl (8|M0)               r2.0<1>:d     r40.0<1;1,0>:d    2:w               {Compacted}
        shr (8|M0)               r8.0<1>:ud    r40.0<1;1,0>:ud   30:w               {$0.src}
        addc (8|M0)              r3.0<1>:ud    r2.0<1;1,0>:ud    r5.5<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,$4.src}
        sync.nop                             null                             {Compacted,$11.dst}
        sync.nop                             null                             {Compacted,$12.src}
        add3 (8|M0)              r10.1<2>:ud   r6.0<1;0>:ud      r8.0<1;0>:ud      r5.4<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r3.0<1;1,0>:d                   
        send.ugm (8|M0)          r31      r10     null:0  0x0            0x04100580           {A@1,$5} // wr:2+0, rd:1; load.ugm.d32.a64
        cmp (8|M0)    (eq)f1.0   null<1>:f     (abs)r31.0<1;1,0>:f  inf:f            {$5.dst}
(f1.0)  goto (8|M0)                          L26848                  L26848                
L25272:
        cmp (8|M0)    (eq)f0.1   null<1>:f     r31.0<1;1,0>:f    r15.0<0;1,0>:f  
(~f0.1) goto (8|M0)                          L25336                  L25336                
L25304:
        mov (8|M0)               r29.0<1>:d    0:w                              
        goto (8|M0)                          L25336                  L26608                
L25336:
        join (8|M0)                          L26608                                
L25352:
        cmp (8|M0)    (lt)f1.1   null<1>:f     r31.0<1;1,0>:f    0.0:f              
(W)     mov (1|M0)               r2.0<1>:hf    0x1:hf                             
(f0.0)  sel (8|M0)               r6.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw              {F@1}
(f1.1)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        and (8|M0)    (ne)f1.1   null<1>:uw    r3.0<1;1,0>:uw    r6.0<1;1,0>:uw   {I@1}
(~f1.1) goto (8|M0)                          L25488                  L25488                
L25448:
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   r15.0<0;1,0>:f    -r31.0<1;1,0>:f  {Compacted}
        cmp (8|M0)    (ge)f1.1   null<1>:f     acc0.0<1;1,0>:f   1.7e+38:f               {A@1}
(f1.1)  goto (8|M0)                          L25488                  L25544                
L25488:
        join (8|M0)                          L25544                                
L25504:
        add (8|M0)               r25.0<1>:f    r15.0<0;1,0>:f    -r31.0<1;1,0>:f  {Compacted}
        mov (8|M0)               r51.0<1>:d    r15.1<0;1,0>:d                  
        goto (8|M0)                          L25544                  L25600                
L25544:
        join (8|M0)                          L25600                                
L25560:
        mul (8|M0)               acc0.0<1>:f   r31.0<1;1,0>:f    0.5:f               {Compacted}
        mov (8|M0)               r51.0<1>:d    r5.7<0;1,0>:d                   
        add (8|M0)               r25.0<1>:f    r15.2<0;1,0>:f    -acc0.0<1;1,0>:f
L25600:
        join (8|M0)                          L26608                                
L25616:
        mov (8|M0)               r2.0<1>:f     (abs)r25.0<1;1,0>:f              {Compacted,F@1}
        cmp (8|M0)    (eq)f1.0   null<1>:f     (abs)r25.0<1;1,0>:f  inf:f           
        add (8|M0)               r3.0<1>:d     r2.0<1;1,0>:d     -2139095041:d               {F@2}
(~f1.0) cmp (8|M0)    (lt)f1.0   null<1>:ud    r3.0<1;1,0>:ud    0x80FFFFFF:ud              {A@1}
(f1.0)  goto (8|M0)                          L25824                  L25824                
L25688:
        bfn.0xF8 (8|M0)          r2.0<1>:ud    r25.0<1;0>:ud     r20.5<0;0>:ud     r20.4<0>:ud      // s0&s1|s2
        shr (8|M0)               r3.0<1>:ud    r25.0<1;1,0>:ud   23:w              
        cmp (8|M0)    (ne)f1.0   null<1>:f     r2.0<1;1,0>:f     1.0:f               {I@2}
        and (8|M0)               r35.0<1>:d    r25.0<1;1,0>:d    -2147483648:d              
        and (8|M0)               acc0.0<1>:d   r3.0<1;1,0>:d     255:w               {Compacted,I@2}
(f1.0)  sel (8|M0)               r8.0<1>:f     r2.0<1;1,0>:f     0.5:f              
        add (8|M0)               r46.0<1>:d    acc0.0<1;1,0>:d   -126:w              
        bfn.0xF8 (8|M0)          r35.0<1>:ud   r8.0<1;0>:ud      r20.6<0;0>:ud     r35.0<1>:ud      {A@1} // s0&s1|s2
        goto (8|M0)                          L25824                  L26160                
L25824:
        join (8|M0)                          L26160                                
L25840:
        cmp (8|M0)    (ne)f0.1   null<1>:f     (abs)r25.0<1;1,0>:f  inf:f           
(f0.1)  cmp (8|M0)    (eq)f0.1   null<1>:f     (abs)r25.0<1;1,0>:f  (abs)r25.0<1;1,0>:f
(f0.1)  cmp (8|M0)    (ne)f0.1   null<1>:f     r25.0<1;1,0>:f    0.0:f              
(f0.1)  goto (8|M0)                          L25952                  L25952                
L25904:
        sel (8|M0)    (ne)f0.0   r35.0<1>:f    r25.0<1;1,0>:f    0.0:f               {I@4}
        mov (8|M0)               r46.0<1>:d    0:w                              
        goto (8|M0)                          L25952                  L26160                
L25952:
        join (8|M0)                          L26160                                
L25968:
        and (8|M0)               r2.0<1>:d     r25.0<1;1,0>:d    8388607:d              
        shr (8|M0)               r14.0<1>:ud   r25.0<1;1,0>:ud   23:w              
        lzd (8|M0)               r8.0<1>:ud    r2.0<1;1,0>:ud                   {I@2}
        and (8|M0)               r12.0<1>:d    r25.0<1;1,0>:d    -2147483648:d              
        add (8|M0)               acc0.0<1>:d   r8.0<1;1,0>:d     24:w               {Compacted,I@2}
        and (8|M0)               acc2.0<1>:d   r14.0<1;1,0>:d    255:w               {Compacted}
        and (8|M0)               acc0.0<1>:d   acc0.0<1;1,0>:d   31:w              
        add3 (8|M0)              r46.0<1>:d    acc2.0<1;0>:d     -r8.0<1;0>:d      -117:w              
        shl (8|M0)               r9.0<1>:d     r25.0<1;1,0>:d    acc0.0<1;1,0>:d 
        bfn.0xF8 (8|M0)          r3.0<1>:ud    r9.0<1;0>:ud      r20.5<0;0>:ud     r20.4<0>:ud      {I@1} // s0&s1|s2
        cmp (8|M0)    (ne)f0.1   null<1>:f     r3.0<1;1,0>:f     1.0:f               {I@1}
(f0.1)  sel (8|M0)               r6.0<1>:f     r3.0<1;1,0>:f     0.5:f              
        bfn.0xF8 (8|M0)          r35.0<1>:ud   r6.0<1;0>:ud      r20.6<0;0>:ud     r12.0<1>:ud      {F@1} // s0&s1|s2
L26160:
        join (8|M0)                          L26608                                
L26176:
        add (8|M0)               r42.0<1>:d    r46.0<1;1,0>:d    r51.0<1;1,0>:d   {Compacted}
        cmp (8|M0)    (gt)f1.1   null<1>:d     r42.0<1;1,0>:d    10:w               {I@1}
(f1.1)  goto (8|M0)                          L26608                  L26848                
L26216:
        cmp (8|M0)    (lt)f1.0   null<1>:d     r42.0<1;1,0>:d    -149:w              
(~f1.0) goto (8|M0)                          L26280                  L26280                
L26248:
        mov (8|M0)               r29.0<1>:d    0:w                              
        goto (8|M0)                          L26280                  L26608                
L26280:
        join (8|M0)                          L26608                                
L26296:
        cmp (8|M0)    (lt)f1.1   null<1>:d     r42.0<1;1,0>:d    -124:w              
(W)     mov (1|M0)               r3.2<1>:hf    7.390976e-06:hf                             
(W)     mov (1|M0)               r3.0<1>:f     0x1800000:f                               {Compacted}
        mul (8|M0)               acc0.0<1>:f   r35.0<1;1,0>:f    r21.0<0;1,0>:f   {Compacted}
(f1.1)  sel (8|M0)               r7.0<2>:b     r3.2<0;1,0>:w     0:w               {F@3}
(f1.1)  sel (8|M0)               acc1.0<1>:f   r3.0<0;1,0>:f     1.0:f               {F@2}
        add (8|M0)               r8.0<1>:d     r7.0<2;1,0>:ub    r42.0<1;1,0>:d   {I@1}
        cmp (8|M0)    (lt)f1.1   null<1>:d     r8.0<1;1,0>:d     -124:w               {A@1}
        cmp (8|M0)    (gt)f1.0   null<1>:d     r8.0<1;1,0>:d     127:w              
(f1.1)  sel (8|M0)               r11.0<2>:b    r3.2<0;1,0>:w     0:w              
(f1.1)  sel (8|M0)               acc2.0<1>:f   r3.0<0;1,0>:f     1.0:f              
(~f1.0) sel (8|M0)               r12.0<1>:d    r11.0<2;1,0>:ub   -127:w               {I@1}
(~f1.0) sel (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   0x7F000000:f              
        add (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    r8.0<1;1,0>:d    {Compacted,I@1}
        shl (8|M0)               r13.0<1>:d    r12.0<1;1,0>:d    23:w               {Compacted,I@1}
        cmp (8|M0)    (lt)f0.1   null<1>:d     r12.0<1;1,0>:d    -124:w              
        cmp (8|M0)    (gt)f1.1   null<1>:d     r12.0<1;1,0>:d    127:w               {F@2}
        add (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    1065353216:d               {I@3}
(~f0.1) sel (8|M0)               r14.0<1>:f    r13.0<1;1,0>:f    0x1800000:f               {I@1}
(f1.1)  mov (8|M0)               r14.0<1>:f    0x7F000000:f                              
        mul (8|M0)               r14.0<1>:f    acc0.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted,F@1}
        mul (8|M0)               r14.0<1>:f    acc1.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted,F@1}
        mul (8|M0)               r29.0<1>:f    acc2.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted,F@1}
L26608:
        join (8|M0)                          L26848                                
L26624:
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r29.0<1;1,0>:ud   r5.0<0;1,0>:ud   {F@1}
(~f0.1) cmp (8|M0)    (gt)f0.1   null<1>:ud    r29.0<1;1,0>:ud   0x7F7FFFFF:ud             
(f0.1)  goto (8|M0)                          L26848                  L26848                
L26672:
        add (8|M0)               r2.0<1>:d     r29.0<1;1,0>:d    -r5.0<0;1,0>:d   {Compacted}
        shr (8|M0)               r48.0<1>:ud   r2.0<1;1,0>:ud    r5.6<0;1,0>:d    {I@1}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r48.0<1;1,0>:ud   0x40:uw              {I@1}
(~f1.0) goto (8|M0)                          L26848                  L26848                
L26728:
        or (8|M0)                acc0.0<1>:d   r56.0<1;1,0>:d    r48.0<1;1,0>:d  
        mul (8|M0)               r2.0<1>:f     r29.0<1;1,0>:f    -1.442695e+00:f              
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   2:w              
        sync.nop                             null                             {Compacted,F@1}
// mass of eight ids at once: exp2(-d * log2 e)
        math.exp (8|M0)          r3.0<1>:f     r2.0<1;1,0>:f                    {$9}
        send.slm (8|M0)          r7       r6      null:0  0x0            0x02100500           {A@1,$3} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$3.dst}
        add (8|M0)               r7.0<1>:f     r7.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,$9.dst}
        send.slm (8|M0)          null     r6      r7:1    0x0            0x02000504           {A@1,$4} // wr:1+1, rd:0; store.slm.d32.a32
L26848:
        join (8|M0)                          L26904                                
L26864:
        add (8|M0)               r40.0<1>:d    r40.0<1;1,0>:d    128:w               {Compacted}
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r40.0<1;1,0>:ud   r5.2<0;1,0>:ud   {I@1}
(f0.1)  goto.b (8|M0)                        L26904                  L25136                
L26904:
        join (8|M0)                          L27344                                
L26920:
(W)     send.slm (1|M0)          r2       r19     null:0  0x0            0x0210001F           {$5} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted}
(W)     mov (2|M0)               r3.10<1>:ub   r19.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$5.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$9} // wr:1+0, rd:0; signal barrier
// Workgroup barrier of one of the passes (histogram bins, narrow totals, mass partials or the pick distances are visible to all subgroups)
(W)     sync.bar                             null                            
        cmp (8|M0)    (lt)f1.1   null<1>:uw    r1.0<1;1,0>:uw    0x40:uw             
(~f1.1) goto (8|M0)                          L27344                  L30672                
L27040:
        shl (8|M0)               r57.0<1>:d    r22.0<1;1,0>:d    2:w               {Compacted}
        mov (8|M0)               r54.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r5.0<1>:d     0:w                              
L27072:
(W)     shl (1|M0)               r2.0<1>:d     r5.0<0;1,0>:d     8:w               {Compacted,I@1}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r5.0<0;1,0>:ud    0x7F:uw             
        sync.nop                             null                             {Compacted,$9.src}
        or (8|M0)                r3.0<1>:d     r2.0<0;1,0>:d     r57.0<1;1,0>:d   {Compacted,I@2}
        send.slm (8|M0)          r6       r3      null:0  0x0            0x02100500           {A@1,$3} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$3.dst}
        add (8|M0)               r54.0<1>:f    r54.0<1;1,0>:f    r6.0<1;1,0>:f    {Compacted,F@1}
(~f1.0) goto (8|M0)                          L27184                  L27184                
L27160:
(W)     add (1|M0)               r5.0<1>:d     r5.0<0;1,0>:d     1:w               {Compacted}
(W)     jmpi                                 L27072                                
L27184:
        join (8|M0)                          L27344                                
L27200:
(W)     shl (1|M0)               r2.0<1>:d     r20.3<0;1,0>:d    6:w               {Compacted}
        sync.nop                             null                             {Compacted,$0.src}
        or (8|M0)                r8.0<1>:d     r2.0<0;1,0>:d     r22.0<1;1,0>:d   {Compacted,I@1}
        shl (8|M0)               r3.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@1}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    30:w              
        sync.nop                             null                             {Compacted,$4.src}
        addc (8|M0)              r6.0<1>:ud    r3.0<1;1,0>:ud    r4.4<0;1,0>:ud   {AccWrEn,Compacted,A@1}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$12.src}
        sync.nop                             null                             {Compacted,$11.dst}
        add3 (8|M0)              r10.1<2>:ud   r14.0<1;0>:ud     r8.0<1;0>:ud      r4.5<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r6.0<1;1,0>:d                   
        send.ugm (8|M0)          null     r10     r54:1   0x0            0x04000584           {A@1,$5} // wr:2+1, rd:0; store.ugm.d32.a64
        goto (8|M0)                          L27344                  L30672                
L27344:
        join (8|M0)                          L30136                                
L27360:
        cmp (8|M0)    (lt)f0.1   null<1>:uw    r1.0<1;1,0>:uw    0x40:uw             
(~f0.1) goto (8|M0)                          L27864                  L27864                
L27392:
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r20.2<0;1,0>:d    0:w              
(~f0.0) goto (8|M0)                          L27448                  L27448                
L27424:
        mov (8|M0)               r49.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L27448                  L27752                
L27448:
        join (8|M0)                          L27752                                
L27464:
(W)     mov (1|M0)               r5.2<1>:d     r4.4<0;1,0>:d                    {$8.dst}
(W)     mov (1|M0)               r5.1<1>:d     r4.5<0;1,0>:d                   
        mov (8|M0)               r49.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r5.0<1>:d     0:w                              
L27520:
        sync.allrd                           ($1,$7,$13,$14)                
(W)     shl (1|M0)               r2.0<1>:d     r5.0<0;1,0>:d     6:w               {Compacted,I@1}
(W)     add (1|M0)               r5.0<1>:d     r5.0<0;1,0>:d     1:w               {Compacted}
        sync.nop                             null                             {Compacted,$0.src}
        or (8|M0)                r8.0<1>:d     r2.0<0;1,0>:d     r22.0<1;1,0>:d   {Compacted,I@2}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r5.0<0;1,0>:ud    r20.2<0;1,0>:ud  {I@2}
        sync.allrd                           ($2,$9,$10)                
        shl (8|M0)               r3.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@2}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    30:w              
        sync.allrd                           ($4,$6,$8,$11,$15)                
        addc (8|M0)              r6.0<1>:ud    r3.0<1;1,0>:ud    r5.2<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$12.src}
        sync.nop                             null                             {Compacted,$11.dst}
        sync.nop                             null                             {Compacted,$5.src}
        add3 (8|M0)              r10.1<2>:ud   r14.0<1;0>:ud     r8.0<1;0>:ud      r5.1<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r6.0<1;1,0>:d                   
        send.ugm (8|M0)          r7       r10     null:0  0x0            0x04100580           {A@1,$3} // wr:2+0, rd:1; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$3.dst}
        add (8|M0)               r49.0<1>:f    r49.0<1;1,0>:f    r7.0<1;1,0>:f    {Compacted,F@1}
(f1.1)  goto.b (8|M0)                        L27752                  L27520                
L27752:
        join (8|M0)                          L27864                                
L27768:
        sync.allrd                           ($1,$13,$14)                
        shl (8|M0)               r2.0<1>:w     r1.0<1;1,0>:w     2:w               {$7.src}
        or (8|M0)                r2.0<1>:w     r2.0<1;1,0>:w     -32768:w               {I@1}
        sync.allrd                           ($2,$9,$10)                
        mov (8|M0)               r3.0<1>:ud    r2.0<1;1,0>:uw                   {I@1}
        send.slm (8|M0)          null     r3      r49:1   0x0            0x02000504           {A@1,$3} // wr:1+1, rd:0; store.slm.d32.a32
L27864:
        join (8|M0)                          L30136                                
L27880:
        sync.allrd                           ($1,$13,$14)                
(W)     send.slm (1|M0)          r2       r19     null:0  0x0            0x0210001F           {$7} // wr:1+0, rd:1; fence.slm.none.group
        sync.allrd                           ($2,$3,$9)                
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$10.src}
(W)     mov (2|M0)               r3.10<1>:ub   r19.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$7.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$10} // wr:1+0, rd:0; signal barrier
// Workgroup barrier of one of the passes (histogram bins, narrow totals, mass partials or the pick distances are visible to all subgroups)
(W)     sync.bar                             null                            
        cmp (8|M0)    (eq)f1.0   null<1>:w     r1.0<1;1,0>:w     0:w              
(~f1.0) goto (8|M0)                          L30136                  L30672                
L28032:
(W)     addc (1|M0)              r2.0<1>:ud    r4.7<0;1,0>:ud    0xC:ud              {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$10.src}
        sync.allrd                           ($4,$6,$8,$11,$15)                
(W)     mov (1|M0)               r6.0<2>:f     r2.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r3.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(W)     send.ugm (1|M0)          r22      r6      null:0  0x0            0x02108580           {A@1,$11} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r22.0<0;1,0>:d    25:w               {$11.dst}
(~f0.1) goto (8|M0)                          L29280                  L29280                
L28144:
(W)     mov (1|M0)               r2.0<1>:ud    0x8000:uw                             
        sync.allrd                           ($0,$5)                
(W)     mov (1|M0)               r10.0<1>:ud   0x8020:uw                              {$11.dst}
(W)     send.slm (1|M0)          r3       r2      null:0  0x0            0x0210C500           {A@2,$1} // wr:1+0, rd:1; load.slm.d32x8t.a32
        sync.nop                             null                             {Compacted,$12.src}
(W)     send.slm (1|M0)          r11      r10     null:0  0x0            0x0210C500           {A@1,$13} // wr:1+0, rd:1; load.slm.d32x8t.a32
        sync.nop                             null                             {Compacted,$1.dst}
(W)     add (1|M0)               r5.4<1>:f     r3.0<0;1,0>:f     0.0:f               {Compacted,$8.dst}
(W)     add (1|M0)               r6.0<1>:f     r5.4<0;1,0>:f     r3.1<0;1,0>:f    {F@1}
(W)     add (1|M0)               r7.0<1>:f     r6.0<0;1,0>:f     r3.2<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r8.0<1>:f     r7.0<0;1,0>:f     r3.3<0;1,0>:f    {Compacted,F@1}
(W)     mov (1|M0)               r7.0<1>:ud    0x8040:uw                              {F@1}
(W)     add (1|M0)               r9.0<1>:f     r8.0<0;1,0>:f     r3.4<0;1,0>:f    {Compacted}
(W)     send.slm (1|M0)          r8       r7      null:0  0x0            0x0210C500           {A@1,$14} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     add (1|M0)               r10.1<1>:f    r9.0<0;1,0>:f     r3.5<0;1,0>:f    {$13.src}
(W)     add (1|M0)               r12.0<1>:f    r10.1<0;1,0>:f    r3.6<0;1,0>:f    {F@1}
(W)     add (1|M0)               r13.0<1>:f    r12.0<0;1,0>:f    r3.7<0;1,0>:f    {Compacted,F@1}
        sync.nop                             null                             {Compacted,$13.dst}
(W)     add (1|M0)               r14.0<1>:f    r13.0<0;1,0>:f    r11.0<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r15.0<1>:f    r14.0<0;1,0>:f    r11.1<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r2.0<1>:f     r15.0<0;1,0>:f    r11.2<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r5.4<1>:f     r2.0<0;1,0>:f     r11.3<0;1,0>:f   {F@1}
(W)     mov (1|M0)               r2.0<1>:ud    0x8060:uw                              {F@1}
(W)     add (1|M0)               r6.0<1>:f     r5.4<0;1,0>:f     r11.4<0;1,0>:f  
        sync.nop                             null                             {Compacted,I@1}
(W)     send.slm (1|M0)          r15      r2      null:0  0x0            0x0210C500           {$4} // wr:1+0, rd:1; load.slm.d32x8t.a32
        sync.nop                             null                             {Compacted,$14.src}
(W)     add (1|M0)               r7.1<1>:f     r6.0<0;1,0>:f     r11.5<0;1,0>:f   {F@1}
(W)     add (1|M0)               r9.0<1>:f     r7.1<0;1,0>:f     r11.6<0;1,0>:f   {F@1}
(W)     add (1|M0)               r16.0<1>:f    r9.0<0;1,0>:f     r11.7<0;1,0>:f   {Compacted,F@1}
        sync.nop                             null                             {Compacted,$14.dst}
(W)     add (1|M0)               r10.0<1>:f    r16.0<0;1,0>:f    r8.0<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r3.0<1>:f     r10.0<0;1,0>:f    r8.1<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r12.0<1>:f    r3.0<0;1,0>:f     r8.2<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r13.0<1>:f    r12.0<0;1,0>:f    r8.3<0;1,0>:f    {Compacted,F@1}
(W)     mov (1|M0)               r12.0<1>:ud   0x8080:uw                              {F@1}
(W)     add (1|M0)               r14.0<1>:f    r13.0<0;1,0>:f    r8.4<0;1,0>:f    {Compacted}
(W)     send.slm (1|M0)          r13      r12     null:0  0x0            0x0210C500           {A@1,$6} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     add (1|M0)               r2.1<1>:f     r14.0<0;1,0>:f    r8.5<0;1,0>:f    {$4.src}
(W)     add (1|M0)               r5.4<1>:f     r2.1<0;1,0>:f     r8.6<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.0<1>:f     r5.4<0;1,0>:f     r8.7<0;1,0>:f    {F@1}
        sync.nop                             null                             {Compacted,$4.dst}
(W)     add (1|M0)               r7.0<1>:f     r6.0<0;1,0>:f     r15.0<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r9.0<1>:f     r7.0<0;1,0>:f     r15.1<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r11.0<1>:f    r9.0<0;1,0>:f     r15.2<0;1,0>:f   {Compacted,F@1}
(W)     mov (1|M0)               r9.0<1>:ud    0x80A0:uw                              {F@1}
(W)     add (1|M0)               r10.0<1>:f    r11.0<0;1,0>:f    r15.3<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r3.0<1>:f     r10.0<0;1,0>:f    r15.4<0;1,0>:f   {Compacted,F@1}
(W)     send.slm (1|M0)          r10      r9      null:0  0x0            0x0210C500           {A@1,$8} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     add (1|M0)               r12.1<1>:f    r3.0<0;1,0>:f     r15.5<0;1,0>:f   {$6.src}
(W)     add (1|M0)               r14.0<1>:f    r12.1<0;1,0>:f    r15.6<0;1,0>:f   {F@1}
(W)     add (1|M0)               r16.0<1>:f    r14.0<0;1,0>:f    r15.7<0;1,0>:f   {Compacted,F@1}
        sync.nop                             null                             {Compacted,$6.dst}
(W)     add (1|M0)               r2.0<1>:f     r16.0<0;1,0>:f    r13.0<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r5.4<1>:f     r2.0<0;1,0>:f     r13.1<0;1,0>:f   {F@1}
(W)     add (1|M0)               r6.0<1>:f     r5.4<0;1,0>:f     r13.2<0;1,0>:f   {F@1}
(W)     add (1|M0)               r7.0<1>:f     r6.0<0;1,0>:f     r13.3<0;1,0>:f   {Compacted,F@1}
(W)     mov (1|M0)               r6.0<1>:ud    0x80C0:uw                              {F@1}
(W)     add (1|M0)               r8.0<1>:f     r7.0<0;1,0>:f     r13.4<0;1,0>:f   {Compacted}
(W)     send.slm (1|M0)          r7       r6      null:0  0x0            0x0210C500           {A@1,$15} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     add (1|M0)               r9.1<1>:f     r8.0<0;1,0>:f     r13.5<0;1,0>:f   {$8.src}
(W)     add (1|M0)               r3.0<1>:f     r9.1<0;1,0>:f     r13.6<0;1,0>:f   {F@1}
(W)     add (1|M0)               r11.0<1>:f    r3.0<0;1,0>:f     r13.7<0;1,0>:f   {Compacted,F@1}
        sync.nop                             null                             {Compacted,$8.dst}
(W)     add (1|M0)               r12.0<1>:f    r11.0<0;1,0>:f    r10.0<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r14.0<1>:f    r12.0<0;1,0>:f    r10.1<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r15.0<1>:f    r14.0<0;1,0>:f    r10.2<0;1,0>:f   {Compacted,F@1}
(W)     mov (1|M0)               r14.0<1>:ud   0x80E0:uw                              {F@1}
(W)     add (1|M0)               r2.0<1>:f     r15.0<0;1,0>:f    r10.3<0;1,0>:f   {Compacted}
(W)     send.slm (1|M0)          r15      r14     null:0  0x0            0x0210C500           {A@1,$0} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     add (1|M0)               r5.4<1>:f     r2.0<0;1,0>:f     r10.4<0;1,0>:f  
        sync.nop                             null                             {Compacted,$15.src}
(W)     add (1|M0)               r6.1<1>:f     r5.4<0;1,0>:f     r10.5<0;1,0>:f   {F@1}
(W)     add (1|M0)               r8.0<1>:f     r6.1<0;1,0>:f     r10.6<0;1,0>:f   {F@1}
(W)     add (1|M0)               r16.0<1>:f    r8.0<0;1,0>:f     r10.7<0;1,0>:f   {Compacted,F@1}
        sync.nop                             null                             {Compacted,$15.dst}
(W)     add (1|M0)               r9.0<1>:f     r16.0<0;1,0>:f    r7.0<0;1,0>:f    {Compacted,F@1}
(W)     addc (1|M0)              r16.0<1>:ud   r4.7<0;1,0>:ud    0x14:ud              {AccWrEn,F@1}
(W)     add (1|M0)               r3.0<1>:f     r9.0<0;1,0>:f     r7.1<0;1,0>:f    {Compacted}
(W)     mov (1|M0)               r18.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r11.0<1>:f    r3.0<0;1,0>:f     r7.2<0;1,0>:f    {Compacted,F@1}
        sync.nop                             null                             {Compacted,$0.src}
(W)     mov (1|M0)               r14.0<2>:d    r16.0<0;1,0>:d                   {I@2}
(W)     add (1|M0)               r12.0<1>:f    r11.0<0;1,0>:f    r7.3<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r14.1<2>:ud   r18.0<0;1,0>:ud   r4.6<0;1,0>:ud   {I@2}
(W)     add (1|M0)               r13.0<1>:f    r12.0<0;1,0>:f    r7.4<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r2.0<1>:f     r13.0<0;1,0>:f    r7.5<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r5.4<1>:f     r2.0<0;1,0>:f     r7.6<0;1,0>:f    {F@1}
(W)     add (1|M0)               r17.0<1>:f    r5.4<0;1,0>:f     r7.7<0;1,0>:f    {F@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     add (1|M0)               r6.0<1>:f     r17.0<0;1,0>:f    r15.0<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r8.0<1>:f     r6.0<0;1,0>:f     r15.1<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r10.0<1>:f    r8.0<0;1,0>:f     r15.2<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r9.0<1>:f     r10.0<0;1,0>:f    r15.3<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r3.0<1>:f     r9.0<0;1,0>:f     r15.4<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r11.0<1>:f    r3.0<0;1,0>:f     r15.5<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r12.0<1>:f    r11.0<0;1,0>:f    r15.6<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r13.0<1>:f    r12.0<0;1,0>:f    r15.7<0;1,0>:f   {Compacted,F@1}
(W)     mul (1|M0)               r2.0<1>:f     r21.1<0;1,0>:f    r13.0<0;1,0>:f   {Compacted,F@1}
(W)     send.ugm (1|M0)          null     r14     r2:1    0x0            0x02008584           {A@1,$2} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L29280:
        join (8|M0)                          L30136                                
L29296:
(W)     addc (1|M0)              r2.0<1>:ud    r4.7<0;1,0>:ud    0x10:ud              {AccWrEn,$2.src}
(W)     mov (2|M0)               r5.0<1>:d     0:w                               {$8.dst}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r2.0<0;1,0>:f                    {Compacted,I@3}
(W)     add (1|M0)               r6.1<2>:ud    r3.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(W)     addc (1|M0)              r7.0<1>:ud    r4.7<0;1,0>:ud    0x14:ud              {AccWrEn}
        sync.nop                             null                             {Compacted,$5.src}
(W)     send.ugm (1|M0)          r11      r6      null:0  0x0            0x02108580           {A@1,$12} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$0.src}
(W)     mov (1|M0)               r20.3<1>:d    0:w                              
        sync.nop                             null                             {Compacted,$11.dst}
(W)     mov (1|M0)               r10.0<2>:f    r7.0<0;1,0>:f                    {Compacted,I@3}
(W)     add (1|M0)               r10.1<2>:ud   r8.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@2}
(W)     mov (1|M0)               r7.1<1>:f     r11.0<0;1,0>:f                   {Compacted,$12.dst}
(W)     mov (1|M0)               r7.0<1>:f     r7.1<0;1,0>:f                    {Compacted,F@1}
L29472:
(W)     shl (1|M0)               r2.0<1>:d     r5.0<0;1,0>:d     2:w               {Compacted}
(W)     add (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     0x8000:uw              {I@1}
(W)     send.slm (1|M0)          r8       r3      null:0  0x0            0x02108500           {A@1,$9} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     cmp (8|M0)    (gt)f0.0   null<1>:f     r8.0<0;1,0>:f     0.0:f               {$9.dst}
(f0.0)  goto (8|M0)                          L29600                  L29600                
L29544:
(W)     mov (2|M0)               r6.0<1>:f     r7.0<1;1,0>:f                    {Compacted,F@2}
(W)     mov (1|M0)               r5.2<1>:d     r5.1<0;1,0>:d                   
(W)     mov (1|M0)               r20.2<1>:d    -1:w                              
        goto (8|M0)                          L29600                  L29744                
L29600:
        join (8|M0)                          L29744                                
L29616:
(W)     send.ugm (1|M0)          r3       r10     null:0  0x0            0x02108580           {$5} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     add (1|M0)               r2.0<1>:f     r7.1<0;1,0>:f     r8.0<0;1,0>:f    {Compacted}
(W)     mov (1|M0)               r2.2<1>:hf    -qnan(0x1FF):hf                             
(W)     mov (1|M0)               r6.0<1>:f     r7.1<0;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r5.2<1>:d     r5.0<0;1,0>:d                   
(W)     mov (1|M0)               r6.1<1>:f     r2.0<0;1,0>:f                    {Compacted,F@3}
(W)     cmp (8|M0)    (ge)f1.1   null<1>:f     r2.0<0;1,0>:f     r3.0<0;1,0>:f    {$5.dst}
(W)     not (1|M0)               f1.0<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
(W&~f1.0) mov (1|M0)             r20.3<1>:d    r5.0<0;1,0>:d                   
(W&f1.0) sel (1|M0)              r20.2<1>:d    r2.2<0;1,0>:w     0:w               {F@4}
L29744:
        join (8|M0)                          L29888                                
L29760:
(W)     cmp (8|M0)    (ne)f0.0   null<1>:d     r20.2<0;1,0>:d    0:w               {I@2}
(W)     mov (1|M0)               r11.0<1>:f    r6.0<0;1,0>:f                    {Compacted,F@3}
(W)     mov (1|M0)               r11.1<1>:d    r5.2<0;1,0>:d                   
(W&f0.0) cmp (8|M0)   (lt)f0.0   null<1>:ud    r5.0<0;1,0>:ud    0x3F:uw             
(~f0.0) goto (8|M0)                          L29888                  L29888                
L29832:
(W)     add (1|M0)               r5.0<1>:d     r5.0<0;1,0>:d     1:w               {Compacted}
(W)     mov (1|M0)               r5.1<1>:d     r5.2<0;1,0>:d                   
(W)     mov (1|M0)               r7.1<1>:f     r6.1<0;1,0>:f                    {Compacted,F@3}
(W)     mov (1|M0)               r7.0<1>:f     r6.0<0;1,0>:f                    {Compacted}
(W)     jmpi                                 L29472                                
L29888:
        join (8|M0)                          L30136                                
L29904:
(W)     addc (1|M0)              r6.0<1>:ud    r4.7<0;1,0>:ud    0x8:ud              {AccWrEn,F@1}
(W)     cmp (1|M0)    (ne)f0.0   r5.4<1>:d     r20.2<0;1,0>:d    0:w              
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r8.0<2>:f     r6.0<0;1,0>:f                    {Compacted,I@3}
(W)     add (1|M0)               r8.1<2>:ud    r7.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(W)     add (1|M0)               r8.5<1>:d     r22.0<0;1,0>:d    -6:w               {Compacted}
(W)     send.ugm (1|M0)          r9       r8      null:0  0x0            0x02108580           {A@1,$9} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     and (1|M0)               r2.1<1>:d     r22.0<0;1,0>:d    31:w               {Compacted}
(W)     bfn.0xD8 (1|M0)          r2.0<1>:ud    r5.4<0;0>:ud      r11.1<0;0>:ud     r20.3<0>:ud      // s0&s1|~s0&s2
(W)     cmp (1|M0)    (gt)f1.0   null<1>:ud    r8.5<0;1,0>:ud    r22.0<0;1,0>:ud 
(W)     shl (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     r2.1<0;1,0>:d    {Compacted,I@2}
(W)     mov (1|M0)               r10.2<1>:d    r11.0<0;1,0>:d                  
(W&~f1.0) sel (1|M0)             r8.3<1>:d     r8.5<0;1,0>:d     0:w               {$9.src}
        sync.nop                             null                             {Compacted,$9.dst}
(W)     add (1|M0)               r8.2<1>:d     r9.0<0;1,0>:d     r3.0<0;1,0>:d    {Compacted,I@3}
(W)     mov (2|M0)               r10.0<1>:d    r8.2<1;1,0>:d                    {I@1}
(W)     send.ugm (1|M0)          null     r8      r10:1   0x0            0x0200A584           {A@1,$3} // wr:1+1, rd:0; store.ugm.d32x3t.a64
        goto (8|M0)                          L30136                  L30672                
L30136:
        join (8|M0)                          L30672                                
L30152:
// test the pass number (mode, r5.3)
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r5.3<0;1,0>:d     0:w              
(~f0.1) goto (8|M0)                          L30672                  L30672                
L30184:
        cmp (8|M0)    (eq)f0.0   null<1>:w     r1.0<1;1,0>:w     0:w              
(~f0.0) goto (8|M0)                          L30672                  L30672                
L30216:
        sync.allrd                           ($1,$2,$13,$14)                
(W)     mov (2|M0)               r2.0<1>:ud    r4.2<1;1,0>:ud                   {$7.src}
        sync.allrd                           ($4,$6,$15)                
(W)     send.ugm (1|M0)          r7       r2      null:0  0x0            0x02108580           {A@1,$7} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     cmp (8|M0)    (lt)f1.1   null<1>:d     r7.0<0;1,0>:d     0:w               {$7.dst}
(~f1.1) goto (8|M0)                          L30344                  L30344                
L30312:
(W)     mov (1|M0)               r9.0<1>:d     0:w                              
        goto (8|M0)                          L30344                  L30472                
L30344:
        join (8|M0)                          L30472                                
L30360:
(W)     shl (1|M0)               r2.0<1>:d     r7.0<0;1,0>:d     2:w               {Compacted}
(W)     shr (1|M0)               r5.4<1>:ud    r7.0<0;1,0>:ud    30:w               {$8.dst}
        sync.allrd                           ($2,$3,$9,$10)                
(W)     addc (1|M0)              r3.0<1>:ud    r2.0<0;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$11.src}
        sync.nop                             null                             {Compacted,$0.src}
(W)     mov (1|M0)               r8.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r8.1<2>:ud    r6.0<0;0>:ud      r5.4<0;0>:ud      r4.1<0>:ud       {I@1}
(W)     send.ugm (1|M0)          r9       r8      null:0  0x0            0x02108580           {A@1,$13} // wr:1+0, rd:1; load.ugm.d32x1t.a64
L30472:
        join (8|M0)                          L30672                                
L30488:
        sync.allrd                           ($2,$3,$9)                
(W)     addc (1|M0)              r3.0<1>:ud    r4.7<0;1,0>:ud    0x14:ud              {AccWrEn,$10.src}
(W)     mov (1|M0)               r2.1<1>:d     0:w                              
        sync.nop                             null                             {Compacted,$8.src}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$11.src}
(W)     mov (1|M0)               r2.2<1>:d     25:w                              
(W)     mov (1|M0)               r2.3<1>:d     0:w                              
(W)     mov (1|M0)               r2.0<1>:f     r9.0<0;1,0>:f                    {Compacted,$13.dst}
(W)     mov (1|M0)               r7.0<1>:d     0:w                              
        sync.nop                             null                             {Compacted,$0.src}
(W)     mov (1|M0)               r8.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@6}
(W)     add (1|M0)               r8.1<2>:ud    r6.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@4}
(W)     send.ugm (1|M0)          null     r20     r2:1    0x0            0x0200B584           {A@2,$14} // wr:1+1, rd:0; store.ugm.d32x4t.a64
(W)     send.ugm (1|M0)          null     r8      r7:1    0x0            0x02008584           {A@1,$15} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L30672:
        join (8|M0)                          L30688                                
L30688:
(W)     mov (8|M0)               r127.0<1>:f   r19.0<1;1,0>:f                   {Compacted}
// Exit: the thread ends.
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
// Trailer after the thread ends: compiler marker words and illegal-instruction padding.
L30712:
(W)     mov (16|M0)              null<1>:ud    0x7F37FA77:ud                             
(W)     mov (16|M0)              null<1>:ud    0x93AC95DB:ud                             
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
