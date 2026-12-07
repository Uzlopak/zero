// gdn_out_sigmoid: per head of 128 channels y = RMSNorm(o) * w * sigmoid(z); grid (value heads, tokens),
// one group of 128 per (token, head). Source of truth (bootstrapped from ../gdn_out_sigmoid.cl).
// SIMD16 on SIMD8 hardware. Stateful addressing: a0.0 holds a surface offset, addresses are 32-bit bytes.
// Surfaces: r5.6 = x, r5.7 = w, r6.0 = z, r6.1 = y, r6.2 = step. Registers: r2 = r0 copy (group ids),
// r10 = local id, r14 = byte offset of the element, r16 = x[at], r3.1 = epsilon, r6.7 = group sum.
L0:
// Prologue: block reads of local ids and arguments from the indirect payload.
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
(W)     mov (8|M0)               r2.0<1>:ud    r0.0<1;1,0>:ud                   {$0.dst}
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$2.dst}
// send: load step.tokens (step + 4); groups with token >= tokens leave.
(W)     mov (1|M0)               a0.0<1>:ud    r6.2<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r4.0<1>:ud    4:w                              
        sync.nop                             null                             {Compacted,$1.dst}
(W)     mov (1|M0)               r3.0<1>:d     r2.6<0;1,0>:d                    {I@4}
(W)     send.ugm (1|M0)          r5       r4      null:0  a0.0        0x22108500           {ExBSO,A@2,$3} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$3.dst}
(W)     cmp (16|M0)   (lt)f0.1   null<1>:d     r3.0<0;1,0>:ud    r5.0<0;1,0>:ud   {I@1}
(~f0.1) goto (16|M0)                         L1608                  L1608                
// at = (token * heads + head) * 128 + local id.
L416:
(W)     mul (1|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r5.4<0;1,0>:uw   {Compacted}
(W)     mach (1|M0)              r9.0<1>:d     r3.0<0;1,0>:d     r5.2<0;1,0>:d    {Compacted}
        mov (16|M0)              r10.0<1>:d    r1.0<1;1,0>:uw                  
(W)     add (1|M0)               r3.2<1>:d     r9.0<0;1,0>:d     r2.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r3.3<1>:d     r3.2<0;1,0>:d     7:w               {I@2}
(W)     mov (1|M0)               r7.0<1>:ud    8:w                              
        add (16|M0)              r12.0<1>:d    r3.3<0;1,0>:d     r10.0<1;1,0>:d   {Compacted,I@2}
        shl (16|M0)              r14.0<1>:d    r12.0<1;1,0>:d    2:w               {Compacted,I@1}
// send: load x[at].
        send.ugm (16|M0)         r16      r14     null:0  a0.0        0x24200500           {ExBSO,A@1,$4} // wr:2+0, rd:2; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r6.2<0;1,0>:d                    {A@1}
(W)     mov (8|M0)               r20.0<1>:w    0x76543210:v                              
(W)     add (8|M0)               r20.8<1>:w    r20.0<1;1,0>:w    8:w               {I@1}
// send: load step.epsilon (step + 8).
(W)     send.ugm (1|M0)          r8       r7      null:0  a0.0        0x22108500           {ExBSO,$5} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
        cmp (16|M0)   (eq)f1.1   null<1>:w     r20.0<1;1,0>:w    0:w               {I@1}
// Lane sum of x^2 in the order of Vulkan's subgroupAdd at 16 (matches gdn_out).
        mul (16|M0)              r18.0<1>:f    r16.0<1;1,0>:f    r16.0<1;1,0>:f   {Compacted,$4.dst}
(W)     mov (4|M0)               r43.0<1>:f    r18.0<1;1,0>:f                   {F@1}
(W)     mov (4|M0)               r8.4<1>:f     r18.4<1;1,0>:f                   {$5.dst}
(W)     mov (4|M0)               r44.0<1>:f    r19.0<1;1,0>:f                  
(W)     mov (4|M0)               r9.4<1>:f     r19.4<1;1,0>:f                  
(W)     mov (1|M0)               r3.1<1>:f     r8.0<0;1,0>:f                    {Compacted}
(~f1.1) goto (16|M0)                         L992                  L992                
// One lane per subgroup adds the 16 values as scalars.
L720:
(W)     add (1|M0)               r3.4<1>:f     r43.0<0;1,0>:f    r43.1<0;1,0>:f   {F@5}
(W)     add (1|M0)               r3.5<1>:f     r43.2<0;1,0>:f    r43.3<0;1,0>:f  
(W)     add (1|M0)               r3.7<1>:f     r8.4<0;1,0>:f     r8.5<0;1,0>:f    {F@6}
(W)     add (1|M0)               r4.1<1>:f     r8.6<0;1,0>:f     r8.7<0;1,0>:f   
(W)     add (1|M0)               r4.4<1>:f     r44.0<0;1,0>:f    r44.1<0;1,0>:f   {F@7}
(W)     add (1|M0)               r4.5<1>:f     r44.2<0;1,0>:f    r44.3<0;1,0>:f  
(W)     add (1|M0)               r4.7<1>:f     r9.4<0;1,0>:f     r9.5<0;1,0>:f    {F@7}
(W)     add (1|M0)               r5.1<1>:f     r9.6<0;1,0>:f     r9.7<0;1,0>:f   
(W)     add (1|M0)               r3.6<1>:f     r3.4<0;1,0>:f     r3.5<0;1,0>:f    {F@7}
(W)     add (1|M0)               r4.2<1>:f     r3.7<0;1,0>:f     r4.1<0;1,0>:f    {F@6}
(W)     add (1|M0)               r4.6<1>:f     r4.4<0;1,0>:f     r4.5<0;1,0>:f    {F@5}
(W)     add (1|M0)               r6.3<1>:f     r4.7<0;1,0>:f     r5.1<0;1,0>:f    {F@4}
(W)     add (1|M0)               r4.3<1>:f     r3.6<0;1,0>:f     r4.2<0;1,0>:f    {F@3}
(W)     add (1|M0)               r6.4<1>:f     r4.6<0;1,0>:f     r6.3<0;1,0>:f    {F@2}
(W)     shl (1|M0)               r22.0<1>:d    r2.8<0;1,0>:ub    2:w              
(W)     add (1|M0)               r21.0<1>:f    r4.3<0;1,0>:f     r6.4<0;1,0>:f    {F@1}
// send: SLM store partial[subgroup id].
(W)     send.slm (1|M0)          null     r22     r21:1   0x0            0x02008504           {A@1,$6} // wr:1+1, rd:0; store.slm.d32x1t.a32
L992:
        join (16|M0)                         L1608                                
L1008:
// send: SLM fence; then signal and wait on the work-group barrier.
(W)     send.slm (1|M0)          r23      r2      null:0  0x0            0x0210001F           {$7} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r24.2<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r24.10<1>:ub  r2.11<0;1,0>:ub                  {F@1}
(W)     mov (8|M0)               null<1>:ud    r23.0<1;1,0>:ud                  {$7.dst}
(W)     send.gtwy (1|M0)         null     r24     null:0  0x0            0x02000004           {A@2,$8} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
// Number of subgroups; loop adding partial[] into r6.7.
(W)     mul (1|M0)               acc0.0<1>:d   r5.4<0;1,0>:d     r5.6<0;1,0>:uw  
(W)     mach (1|M0)              r25.0<1>:d    r5.4<0;1,0>:d     r5.3<0;1,0>:d   
(W)     mul (1|M0)               acc0.0<1>:d   r25.0<0;1,0>:d    r5.10<0;1,0>:uw  {Compacted,I@1}
(W)     mach (1|M0)              r26.0<1>:d    r25.0<0;1,0>:d    r5.5<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r6.5<1>:d     r26.0<0;1,0>:d    15:w               {Compacted,I@1}
(W)     shr (1|M0)               r6.6<1>:ud    r6.5<0;1,0>:ud    4:w               {I@1}
(W)     cmp (16|M0)   (eq)f0.0   null<1>:d     r6.6<0;1,0>:d     0:w               {Compacted,I@1}
(~f0.0) goto (16|M0)                         L1216                  L1216                
L1192:
(W)     mov (1|M0)               r6.7<1>:f     0.0:f                               {Compacted}
        goto (16|M0)                         L1216                  L1360                
L1216:
        join (16|M0)                         L1360                                
L1232:
(W)     mov (1|M0)               r7.1<1>:d     0:w                              
(W)     mov (1|M0)               r7.2<1>:f     0.0:f                               {Compacted}
L1256:
(W)     shl (1|M0)               r27.0<1>:d    r7.1<0;1,0>:d     2:w               {Compacted,I@1}
(W)     add (1|M0)               r7.1<1>:d     r7.1<0;1,0>:d     1:w               {Compacted}
// send: SLM load partial[s].
(W)     send.slm (1|M0)          r28      r27     null:0  0x0            0x02108500           {A@2,$9} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     cmp (16|M0)   (lt)f1.0   null<1>:d     r7.1<0;1,0>:ud    r6.6<0;1,0>:ud   {I@1}
        sync.nop                             null                             {Compacted,$9.dst}
(W)     add (1|M0)               r7.2<1>:f     r7.2<0;1,0>:f     r28.0<0;1,0>:f   {F@1}
(W)     mov (1|M0)               r6.7<1>:f     r7.2<0;1,0>:f                    {F@1}
(f1.0)  goto.b (16|M0)                       L1360                  L1256                
L1360:
        join (16|M0)                         L1608                                
L1376:
// send: load z[at].
(W)     mov (1|M0)               a0.0<1>:ud    r6.0<0;1,0>:d                    {A@1}
        shl (16|M0)              r39.0<1>:d    r10.0<1;1,0>:d    2:w               {Compacted}
(W)     mov (1|M0)               r8.1<1>:f     0.0078125:f                               {Compacted}
        send.ugm (16|M0)         r29      r14     null:0  a0.0        0x24200500           {ExBSO,$10} // wr:2+0, rd:2; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
// scale = rsqrt(total / 128 + epsilon).
(W)     mad (1|M0)               r7.3<1>:f     r3.1<0;0>:f       r8.1<0;0>:f       r6.7<0>:f        {F@1}
(W)     math.rsqt (1|M0)         r7.4<1>:f     r7.3<0;1,0>:f                    {@1,$11}
        sync.nop                             null                             {Compacted,I@2}
// send: load w[local id].
        send.ugm (16|M0)         r41      r39     null:0  a0.0        0x24200500           {ExBSO,$12} // wr:2+0, rd:2; load.ugm.d32.a32.bss[a0.0]
        mul (16|M0)              acc0.0<1>:f   r16.0<1;1,0>:f    r7.4<0;1,0>:f    {Compacted,$11.dst}
(W)     mov (1|M0)               a0.0<1>:ud    r6.1<0;1,0>:d                    {A@1}
// sigmoid(z) = reciprocal of 1 + exp2(-z * log2 e).
        mul (16|M0)              r31.0<1>:f    r29.0<1;1,0>:f    -1.442695e+00:f               {$10.dst}
        math.exp (16|M0)         r33.0<1>:f    r31.0<1;1,0>:f                   {@1,$13}
        add (16|M0)              r33.0<1>:f    r33.0<1;1,0>:f    1.0:f               {Compacted,$13.dst}
        math.inv (16|M0)         r35.0<1>:f    r33.0<1;1,0>:f                   {@1,$14}
        mul (16|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f   r41.0<1;1,0>:f   {Compacted,$12.dst}
// y = x * scale * w * sigmoid(z).
        mul (16|M0)              r37.0<1>:f    acc0.0<1;1,0>:f   r35.0<1;1,0>:f   {Compacted,$14.dst}
// send: store y[at].
        send.ugm (16|M0)         null     r14     r37:2   a0.0        0x24000504           {ExBSO,A@1,$15} // wr:2+2, rd:0; store.ugm.d32.a32.bss[a0.0]
L1608:
        join (16|M0)                         L1624                                
L1624:
// End of thread.
(W)     mov (8|M0)               r127.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L1648:
(W)     mov (16|M0)              null<1>:ud    0x63F798DE:ud                             
(W)     mov (16|M0)              null<1>:ud    0xD82C5EB0:ud                             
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
