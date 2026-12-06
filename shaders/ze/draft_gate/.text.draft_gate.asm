// draft_gate: draft stopping (port of shaders/qwen35_draft_gate.comp; source shaders/ze/draft_gate.cl). SIMD16 logical subgroup (two native SIMD8 halves), workgroup of 128;
// one kernel for three passes selected by `mode`; 0 partial, 1 decide, 2 finish.
// Arguments (cross-thread payload, 64-bit addresses as dword pairs): screen, exact, best, partials, state, arguments, grids, step, ids; then draft, n, mode.
// Prologue: read the per-thread and cross-thread payload with block loads.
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
(W)     cmp (16|M0)   (lt)f1.0   null<1>:d     r6.4<0;1,0>:d     1:w               {A@1}
(f1.0)  goto (16|M0)                         L2560                  L2560                
// mode dispatch: compares of the pass number select partial, decide or finish.
L336:
(W)     cmp (16|M0)   (eq)f0.1   null<1>:d     r6.4<0;1,0>:d     1:w              
(~f0.1) goto (16|M0)                         L2560                  L2608                
L368:
        cmp (16|M0)   (eq)f0.0   null<1>:w     r1.0<1;1,0>:w     0:w               {$0.dst}
(~f0.0) goto (16|M0)                         L2560                  L4760                
// decide and finish run on lane 0 only; partial runs on all lanes.
L400:
(W)     cmp (16|M0)   (eq)f1.1   null<1>:d     r6.2<0;1,0>:d     1:w              
(f1.1)  goto (16|M0)                         L544                  L544                
L432:
(W)     addc (1|M0)              r2.0<1>:ud    r5.0<0;1,0>:ud    0x4:ud              {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$1.dst}
(W)     mov (1|M0)               r22.0<2>:f    r2.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r22.1<2>:ud   r3.0<0;1,0>:ud    r5.1<0;1,0>:ud   {I@1}
(W)     send.ugm (1|M0)          r7       r22     null:0  0x0            0x02108580           {A@1,$3} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     cmp (16|M0)   (eq)f1.0   null<1>:d     r7.0<0;1,0>:d     0:w               {$3.dst}
(~f1.0) goto (16|M0)                         L544                  L1408                
L528:
        goto (16|M0)                         L544                  L648                
// mode 1 decide (lane 0): if draft == 1 { count = 0; stopped = 0 }; if (stopped == 0) { total = sum of partials[0 .. tiles); p = 1 / total; probability[draft - 1] = p;
// if (best[0] >= 0 && p >= p_min) count = draft; else stopped = 1 }; then arguments[slot] = stopped == 0 ? grids[slot] : 0 for the three grid dwords of each of the 64 slots (16-byte stride).
L544:
        join (16|M0)                         L648                                
L560:
(W)     addc (1|M0)              r2.0<1>:ud    r5.0<0;1,0>:ud    0x4:ud              {AccWrEn}
(W)     mov (2|M0)               r7.0<1>:d     0:w                              
(W)     mov (2|M0)               r8.0<1>:f     r5.0<1;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$1.dst}
(W)     send.ugm (1|M0)          null     r8      r7:1    0x0            0x02009584           {A@1,$4} // wr:1+1, rd:0; store.ugm.d32x2t.a64
(W)     mov (1|M0)               r22.0<2>:f    r2.0<0;1,0>:f                    {Compacted}
(W)     add (1|M0)               r22.1<2>:ud   r3.0<0;1,0>:ud    r5.1<0;1,0>:ud   {I@1}
L648:
        join (16|M0)                         L1408                                
L664:
(W)     add (1|M0)               r2.0<1>:d     r6.3<0;1,0>:d     1023:w               {Compacted,F@1}
(W)     shr (1|M0)               r22.2<1>:ud   r2.0<0;1,0>:ud    10:w               {I@1}
(W)     cmp (16|M0)   (eq)f0.1   null<1>:d     r22.2<0;1,0>:d    0:w               {I@1}
(~f0.1) goto (16|M0)                         L744                  L744                
L720:
(W)     mov (1|M0)               r22.3<1>:f    0.0:f                               {Compacted}
        goto (16|M0)                         L744                  L960                
L744:
        join (16|M0)                         L960                                
L760:
(W)     mov (1|M0)               r22.4<1>:d    r4.6<0;1,0>:d                   
(W)     mov (1|M0)               r22.5<1>:d    r4.7<0;1,0>:d                   
(W)     mov (1|M0)               r22.6<1>:d    0:w                              
(W)     mov (1|M0)               r22.3<1>:f    0.0:f                               {Compacted}
L816:
(W)     shl (1|M0)               r2.0<1>:d     r22.6<0;1,0>:d    2:w               {Compacted,I@1}
(W)     shr (1|M0)               r8.0<1>:ud    r22.6<0;1,0>:ud   30:w               {$4.src}
(W)     addc (1|M0)              r9.0<1>:ud    r2.0<0;1,0>:ud    r22.4<0;1,0>:ud  {AccWrEn,I@2}
(W)     add (1|M0)               r22.6<1>:d    r22.6<0;1,0>:d    1:w              
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r12.0<2>:f    r9.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r12.1<2>:ud   r10.0<0;0>:ud     r8.0<0;0>:ud      r22.5<0>:ud      {I@1}
(W)     cmp (16|M0)   (lt)f0.0   null<1>:d     r22.6<0;1,0>:ud   r22.2<0;1,0>:ud 
(W)     send.ugm (1|M0)          r13      r12     null:0  0x0            0x02108580           {A@1,$5} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     add (1|M0)               r22.3<1>:f    r22.3<0;1,0>:f    r13.0<0;1,0>:f   {Compacted,$5.dst}
(f0.0)  goto.b (16|M0)                       L960                  L816                
L960:
        join (16|M0)                         L1408                                
L976:
(W)     add (1|M0)               r2.0<1>:d     r6.2<0;1,0>:d     3:w               {Compacted}
(W)     mov (1|M0)               r22.7<1>:d    r5.0<0;1,0>:d                   
        sync.nop                             null                             {Compacted,$1.dst}
(W)     shl (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
        sync.nop                             null                             {Compacted,F@1}
// p = 1 / total (the Vulkan lowering of the division)
(W)     math.inv (1|M0)          r24.0<1>:f    r22.3<0;1,0>:f                   {$6}
(W)     addc (1|M0)              r9.0<1>:ud    r3.0<0;1,0>:ud    r22.7<0;1,0>:ud  {AccWrEn,I@1}
(W)     mov (1|M0)               r23.0<1>:d    r5.1<0;1,0>:d                   
(W)     shr (1|M0)               r8.0<1>:ud    r2.0<0;1,0>:ud    30:w               {$4.src}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r12.0<2>:f    r9.0<0;1,0>:f                    {Compacted,I@4}
(W)     add3 (1|M0)              r12.1<2>:ud   r10.0<0;0>:ud     r8.0<0;0>:ud      r23.0<0>:ud      {I@1}
(W)     mov (2|M0)               r13.0<1>:ud   r4.4<1;1,0>:ud                  
(W)     send.ugm (1|M0)          null     r12     r24:1   0x0            0x02008584           {A@1,$6} // wr:1+1, rd:0; store.ugm.d32x1t.a64
(W)     send.ugm (1|M0)          r14      r13     null:0  0x0            0x02108580           {A@1,$7} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     cmp (16|M0)   (gt)f1.1   null<1>:d     r14.0<0;1,0>:d    -1:w               {$7.dst}
(~f1.1) goto (16|M0)                         L1288                  L1288                
L1200:
(W)     addc (1|M0)              r2.0<1>:ud    r22.7<0;1,0>:ud   0x8:ud              {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r8.0<2>:f     r2.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r8.1<2>:ud    r3.0<0;1,0>:ud    r23.0<0;1,0>:ud  {Compacted,I@1}
(W)     send.ugm (1|M0)          r9       r8      null:0  0x0            0x02108580           {A@1,$8} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     cmp (16|M0)   (ge)f1.0   null<1>:f     r24.0<0;1,0>:f    r9.0<0;1,0>:f    {$8.dst}
(f1.0)  goto (16|M0)                         L1288                  L1352                
L1288:
        join (16|M0)                         L1352                                
L1304:
(W)     mov (1|M0)               r2.0<1>:d     1:w                              
(W)     send.ugm (1|M0)          null     r22     r2:1    0x0            0x02008584           {A@1,$9} // wr:1+1, rd:0; store.ugm.d32x1t.a64
        goto (16|M0)                         L1352                  L1408                
L1352:
        join (16|M0)                         L1408                                
L1368:
(W)     mov (2|M0)               r2.0<1>:f     r5.0<1;1,0>:f                    {Compacted,$9.src}
(W)     mov (1|M0)               r3.0<1>:d     r6.2<0;1,0>:d                   
(W)     send.ugm (1|M0)          null     r2      r3:1    0x0            0x02008584           {A@1,$10} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L1408:
        join (16|M0)                         L2560                                
L1424:
(W)     mov (1|M0)               r23.1<1>:d    r5.4<0;1,0>:d                   
(W)     mov (1|M0)               r23.2<1>:d    r5.5<0;1,0>:d                   
(W)     mov (1|M0)               r23.3<1>:d    r5.2<0;1,0>:d                   
(W)     mov (1|M0)               r23.4<1>:d    r5.3<0;1,0>:d                   
(W)     mov (1|M0)               r23.5<1>:d    0:w                              
// Loop over the 64 gate slots: copy or clear the {x, y, z} launch arguments.
L1504:
        sync.allrd                           ($9,$10)                
(W)     send.ugm (1|M0)          r2       r22     null:0  0x0            0x02108580           {$12} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     shl (1|M0)               r23.6<1>:d    r23.5<0;1,0>:d    2:w               {I@1}
(W)     add (1|M0)               r23.7<1>:d    r23.6<0;1,0>:d    2:w               {I@1}
(W)     add (1|M0)               r24.1<1>:d    r23.6<0;1,0>:d    1:w               {$6.src}
(W)     cmp (16|M0)   (eq)f0.1   null<1>:d     r2.0<0;1,0>:d     0:w               {$12.dst}
(f0.1)  goto (16|M0)                         L1648                  L1648                
L1616:
(W)     mov (1|M0)               r26.0<1>:d    0:w                              
        goto (16|M0)                         L1648                  L1768                
L1648:
        join (16|M0)                         L1768                                
L1664:
(W)     shl (1|M0)               r2.0<1>:d     r23.6<0;1,0>:d    2:w               {Compacted}
(W)     shr (1|M0)               r8.0<1>:ud    r23.6<0;1,0>:ud   30:w               {$4.src}
(W)     addc (1|M0)              r9.0<1>:ud    r2.0<0;1,0>:ud    r23.1<0;1,0>:ud  {AccWrEn,I@2}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$11.src}
(W)     mov (1|M0)               r12.0<2>:f    r9.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r12.1<2>:ud   r10.0<0;0>:ud     r8.0<0;0>:ud      r23.2<0>:ud      {I@1}
(W)     send.ugm (1|M0)          r13      r12     null:0  0x0            0x02108580           {A@1,$13} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mov (1|M0)               r26.0<1>:f    r13.0<0;1,0>:f                   {Compacted,$13.dst}
L1768:
        join (16|M0)                         L2560                                
L1784:
(W)     shl (1|M0)               r2.0<1>:d     r23.6<0;1,0>:d    2:w               {Compacted}
(W)     shr (1|M0)               r8.0<1>:ud    r23.6<0;1,0>:ud   30:w               {$4.src}
(W)     addc (1|M0)              r9.0<1>:ud    r2.0<0;1,0>:ud    r23.3<0;1,0>:ud  {AccWrEn,I@2}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$11.src}
(W)     mov (1|M0)               r12.0<2>:f    r9.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r12.1<2>:ud   r10.0<0;0>:ud     r8.0<0;0>:ud      r23.4<0>:ud      {I@1}
(W)     send.ugm (1|M0)          null     r12     r26:1   0x0            0x02008584           {A@1,$14} // wr:1+1, rd:0; store.ugm.d32x1t.a64
(W)     send.ugm (1|M0)          r13      r22     null:0  0x0            0x02108580           {$15} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     cmp (16|M0)   (eq)f0.0   null<1>:d     r13.0<0;1,0>:d    0:w               {Compacted,$15.dst}
(f0.0)  goto (16|M0)                         L1952                  L1952                
L1920:
(W)     mov (1|M0)               r28.0<1>:d    0:w                              
        goto (16|M0)                         L1952                  L2072                
L1952:
        join (16|M0)                         L2072                                
L1968:
(W)     shl (1|M0)               r2.0<1>:d     r24.1<0;1,0>:d    2:w               {Compacted}
(W)     shr (1|M0)               r8.0<1>:ud    r24.1<0;1,0>:ud   30:w              
(W)     addc (1|M0)              r9.0<1>:ud    r2.0<0;1,0>:ud    r23.1<0;1,0>:ud  {AccWrEn,I@2}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$14.src}
(W)     mov (1|M0)               r12.0<2>:f    r9.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r12.1<2>:ud   r10.0<0;0>:ud     r8.0<0;0>:ud      r23.2<0>:ud      {I@1}
(W)     send.ugm (1|M0)          r13      r12     null:0  0x0            0x02108580           {A@1,$2} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mov (1|M0)               r28.0<1>:f    r13.0<0;1,0>:f                   {Compacted,$2.dst}
L2072:
        join (16|M0)                         L2560                                
L2088:
(W)     shl (1|M0)               r2.0<1>:d     r24.1<0;1,0>:d    2:w               {Compacted}
(W)     shr (1|M0)               r8.0<1>:ud    r24.1<0;1,0>:ud   30:w              
(W)     addc (1|M0)              r9.0<1>:ud    r2.0<0;1,0>:ud    r23.3<0;1,0>:ud  {AccWrEn,I@2}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$14.src}
(W)     mov (1|M0)               r12.0<2>:f    r9.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r12.1<2>:ud   r10.0<0;0>:ud     r8.0<0;0>:ud      r23.4<0>:ud      {I@1}
(W)     send.ugm (1|M0)          null     r12     r28:1   0x0            0x02008584           {A@1,$3} // wr:1+1, rd:0; store.ugm.d32x1t.a64
(W)     send.ugm (1|M0)          r13      r22     null:0  0x0            0x02108580           {$5} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     cmp (16|M0)   (eq)f1.1   null<1>:d     r13.0<0;1,0>:d    0:w               {$5.dst}
(f1.1)  goto (16|M0)                         L2264                  L2264                
L2232:
(W)     mov (1|M0)               r30.0<1>:d    0:w                              
        goto (16|M0)                         L2264                  L2384                
L2264:
        join (16|M0)                         L2384                                
L2280:
(W)     shl (1|M0)               r2.0<1>:d     r23.7<0;1,0>:d    2:w               {Compacted}
(W)     shr (1|M0)               r8.0<1>:ud    r23.7<0;1,0>:ud   30:w              
(W)     addc (1|M0)              r9.0<1>:ud    r2.0<0;1,0>:ud    r23.1<0;1,0>:ud  {AccWrEn,I@2}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$3.src}
(W)     mov (1|M0)               r12.0<2>:f    r9.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r12.1<2>:ud   r10.0<0;0>:ud     r8.0<0;0>:ud      r23.2<0>:ud      {I@1}
(W)     send.ugm (1|M0)          r13      r12     null:0  0x0            0x02108580           {A@1,$7} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mov (1|M0)               r30.0<1>:f    r13.0<0;1,0>:f                   {Compacted,$7.dst}
L2384:
        join (16|M0)                         L2560                                
L2400:
(W)     shl (1|M0)               r2.0<1>:d     r23.7<0;1,0>:d    2:w               {Compacted}
(W)     shr (1|M0)               r8.0<1>:ud    r23.7<0;1,0>:ud   30:w              
(W)     addc (1|M0)              r9.0<1>:ud    r2.0<0;1,0>:ud    r23.3<0;1,0>:ud  {AccWrEn,I@2}
(W)     cmp (16|M0)   (lt)f1.0   null<1>:d     r23.5<0;1,0>:ud   0x3F:uw             
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$3.src}
(W)     mov (1|M0)               r12.0<2>:f    r9.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r12.1<2>:ud   r10.0<0;0>:ud     r8.0<0;0>:ud      r23.4<0>:ud      {I@1}
(W)     send.ugm (1|M0)          null     r12     r30:1   0x0            0x02008584           {A@1,$11} // wr:1+1, rd:0; store.ugm.d32x1t.a64
(~f1.0) goto (16|M0)                         L2560                  L4760                
L2528:
(W)     add (1|M0)               r23.5<1>:d    r23.5<0;1,0>:d    1:w              
(W)     jmpi                                 L1504                                
L2560:
        join (16|M0)                         L2608                                
L2576:
(W)     cmp (16|M0)   (eq)f0.1   null<1>:d     r6.4<0;1,0>:d     0:w              
(f0.1)  goto (16|M0)                         L2608                  L2912                
L2608:
        join (16|M0)                         L2912                                
// mode 2 finish (lane 0): kept = count >= n_min ? count : 0; step[1] = ids[1] = kept + 1 (the pending token and the kept drafts).
L2624:
        cmp (16|M0)   (eq)f0.0   null<1>:w     r1.0<1;1,0>:w     0:w               {$0.dst}
(~f0.0) goto (16|M0)                         L2912                  L4760                
L2656:
        sync.nop                             null                             {Compacted,$10.src}
(W)     mov (2|M0)               r2.0<1>:f     r5.0<1;1,0>:f                    {Compacted,$9.src}
(W)     addc (1|M0)              r9.0<1>:ud    r5.6<0;1,0>:ud    0x4:ud              {AccWrEn}
        sync.nop                             null                             {Compacted,F@1}
        sync.nop                             null                             {Compacted,$1.dst}
(W)     send.ugm (1|M0)          r3       r2      null:0  0x0            0x0210B580           {$8} // wr:1+0, rd:1; load.ugm.d32x4t.a64
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r13.0<1>:ud   r6.0<0;1,0>:ud    0x4:ud              {AccWrEn}
        sync.allrd                           ($3,$6,$11,$14)                
(W)     mov (1|M0)               r12.0<2>:f    r9.0<0;1,0>:f                    {Compacted,I@3}
(W)     mov (1|M0)               r14.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r12.1<2>:ud   r10.0<0;1,0>:ud   r5.7<0;1,0>:ud   {I@3}
(W)     mov (1|M0)               r16.0<2>:f    r13.0<0;1,0>:f                   {Compacted,I@3}
(W)     add (1|M0)               r16.1<2>:ud   r14.0<0;1,0>:ud   r6.1<0;1,0>:ud   {I@2}
(W)     cmp (1|M0)    (lt)f1.1   null<1>:ud    r3.0<0;1,0>:ud    r3.3<0;1,0>:ud   {$8.dst}
(W)     add (1|M0)               r7.0<1>:d     r3.0<0;1,0>:d     1:w               {Compacted,$4.src}
(W&~f1.1) sel (1|M0)             r8.0<1>:d     r7.0<0;1,0>:d     1:w               {I@1}
(W)     send.ugm (1|M0)          null     r12     r8:1    0x0            0x02008584           {A@1,$12} // wr:1+1, rd:0; store.ugm.d32x1t.a64
        sync.nop                             null                             {Compacted,F@1}
(W)     send.ugm (1|M0)          null     r16     r8:1    0x0            0x02008584           {$13} // wr:1+1, rd:0; store.ugm.d32x1t.a64
        goto (16|M0)                         L2912                  L4760                
L2912:
        join (16|M0)                         L4760                                
// mode 0 partial: tile = group id, first = tile * 1024; peak = best < 0 ? 0 : exact[best]; each lane walks rows first + lane, +128, ... below min(first + 1024, n)
// summing exp(value - peak) with value = exact[row], or screen[row] where the exact logit is -inf.
L2928:
        sync.allrd                           ($9,$10)                
(W)     mov (2|M0)               r2.0<1>:ud    r4.4<1;1,0>:ud                   {$0.dst}
(W)     mov (1|M0)               r24.2<1>:d    r21.1<0;1,0>:d                   {$6.src}
(W)     send.ugm (1|M0)          r25      r2      null:0  0x0            0x02108580           {A@2,$15} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     shl (1|M0)               r24.3<1>:d    r24.2<0;1,0>:d    10:w               {I@1}
(W)     cmp (16|M0)   (lt)f1.0   null<1>:d     r25.0<0;1,0>:d    0:w               {$15.dst}
(~f1.0) goto (16|M0)                         L3064                  L3064                
L3040:
(W)     mov (1|M0)               r27.0<1>:f    0.0:f                               {Compacted}
        goto (16|M0)                         L3064                  L3200                
L3064:
        join (16|M0)                         L3200                                
L3080:
(W)     shl (1|M0)               r2.0<1>:d     r25.0<0;1,0>:d    2:w               {Compacted}
        sync.allrd                           ($12,$13)                
(W)     shr (1|M0)               r8.0<1>:ud    r25.0<0;1,0>:ud   30:w               {$4.src}
(W)     addc (1|M0)              r9.0<1>:ud    r2.0<0;1,0>:ud    r4.2<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.allrd                           ($3,$11,$14)                
(W)     mov (1|M0)               r12.0<2>:f    r9.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r12.1<2>:ud   r10.0<0;0>:ud     r8.0<0;0>:ud      r4.3<0>:ud       {I@1}
(W)     send.ugm (1|M0)          r27      r12     null:0  0x0            0x02108580           {A@1,$0} // wr:1+0, rd:1; load.ugm.d32x1t.a64
L3200:
        join (16|M0)                         L4760                                
L3216:
(W)     add (1|M0)               r2.0<1>:d     r24.3<0;1,0>:d    1024:w               {Compacted}
        add (16|M0)              r31.0<1>:d    r24.3<0;1,0>:d    r1.0<1;1,0>:uw  
(W)     sel (1|M0)    (lt)f0.0   r24.4<1>:ud   r2.0<0;1,0>:ud    r6.3<0;1,0>:ud   {I@2}
        cmp (16|M0)   (lt)f0.1   null<1>:d     r31.0<1;1,0>:ud   r24.4<0;1,0>:ud  {I@1}
(f0.1)  goto (16|M0)                         L3320                  L3320                
L3288:
        mov (16|M0)              r33.0<1>:ud   0x0:ud                             
        goto (16|M0)                         L3320                  L3848                
L3320:
        join (16|M0)                         L3848                                
L3336:
        mov (16|M0)              r33.0<1>:f    0.0:f                               {Compacted,I@3}
(W)     mov (1|M0)               r24.5<1>:d    r4.2<0;1,0>:d                   
(W)     mov (1|M0)               r26.1<1>:d    r4.3<0;1,0>:d                    {$14.src}
(W)     mov (1|M0)               r24.6<1>:d    r4.0<0;1,0>:d                   
(W)     mov (1|M0)               r26.2<1>:d    r4.1<0;1,0>:d                   
L3408:
        shl (16|M0)              r35.0<1>:d    r31.0<1;1,0>:d    2:w               {Compacted}
        addc (8|M0)              r2.0<1>:ud    r35.0<1;1,0>:ud   r24.5<0;1,0>:ud  {AccWrEn,Compacted,I@1}
        shr (16|M0)              r37.0<1>:ud   r31.0<1;1,0>:ud   30:w              
        sync.allrd                           ($12,$13)                
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,$4.src}
        addc (8|M8)              r3.0<1>:ud    r36.0<1;1,0>:ud   r24.5<0;1,0>:ud  {AccWrEn,$1.dst}
        add3 (8|M0)              r9.1<2>:ud    r8.0<1;0>:ud      r37.0<1;0>:ud     r26.1<0>:ud      {I@2}
        mov (8|M8)               r13.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r9.0<2>:d     r2.0<1;1,0>:d                   
        sync.allrd                           ($0,$3,$11)                
        add3 (8|M8)              r11.1<2>:ud   r13.0<1;0>:ud     r38.0<1;0>:ud     r26.1<0>:ud      {I@2}
        mov (8|M8)               r11.0<2>:d    r3.0<1;1,0>:d                   
        send.ugm (16|M0)         r39      r9      null:0  0x0            0x08200580           {A@1,$2} // wr:4+0, rd:2; load.ugm.d32.a64
        cmp (16|M0)   (eq)f0.0   null<1>:f     r39.0<1;1,0>:f    -inf:f               {Compacted,$2.dst}
(~f0.0) goto (16|M0)                         L3728                  L3728                
L3608:
        addc (8|M0)              r2.0<1>:ud    r35.0<1;1,0>:ud   r24.6<0;1,0>:ud  {AccWrEn,Compacted}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r3.0<1>:ud    r36.0<1;1,0>:ud   r24.6<0;1,0>:ud  {AccWrEn}
        add3 (8|M0)              r9.1<2>:ud    r8.0<1;0>:ud      r37.0<1;0>:ud     r26.2<0>:ud      {I@2}
        mov (8|M8)               r13.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r9.0<2>:d     r2.0<1;1,0>:d                   
        add3 (8|M8)              r11.1<2>:ud   r13.0<1;0>:ud     r38.0<1;0>:ud     r26.2<0>:ud      {I@2}
        mov (8|M8)               r11.0<2>:d    r3.0<1;1,0>:d                   
        send.ugm (16|M0)         r39      r9      null:0  0x0            0x08200580           {A@1,$5} // wr:4+0, rd:2; load.ugm.d32.a64
L3728:
        join (16|M0)                         L3848                                
L3744:
        sync.nop                             null                             {Compacted,$5.dst}
        add (16|M0)              acc0.0<1>:f   r39.0<1;1,0>:f    -r27.0<0;1,0>:f  {Compacted,$0.dst}
        mul (16|M0)              r2.0<1>:f     acc0.0<1;1,0>:f   1.442695e+00:f              
        add (16|M0)              r31.0<1>:d    r31.0<1;1,0>:d    128:w               {Compacted}
        sync.nop                             null                             {Compacted,F@1}
// exp(x) as exp2(x * log2 e) (math.exp is the base-2 exponential), sixteen rows at a time
        math.exp (16|M0)         r7.0<1>:f     r2.0<1;1,0>:f                    {$6}
        cmp (16|M0)   (lt)f1.1   null<1>:d     r31.0<1;1,0>:ud   r24.4<0;1,0>:ud  {I@1}
        add (16|M0)              r33.0<1>:f    r33.0<1;1,0>:f    r7.0<1;1,0>:f    {Compacted,$6.dst}
(f1.1)  goto.b (16|M0)                       L3848                  L3408                
L3848:
        join (16|M0)                         L4760                                
L3864:
(W)     mov (8|M0)               r2.0<1>:w     0x76543210:v                              
(W)     mov (4|M0)               r29.0<1>:f    r33.0<1;1,0>:f                   {F@1}
(W)     add (8|M0)               r2.8<1>:w     r2.0<1;1,0>:w     8:w               {I@1}
(W)     mov (4|M0)               r25.4<1>:f    r33.4<1;1,0>:f                  
        cmp (16|M0)   (eq)f1.0   null<1>:w     r2.0<1;1,0>:w     0:w               {I@1}
(W)     mov (4|M0)               r41.0<1>:f    r34.0<1;1,0>:f                  
(W)     mov (4|M0)               r26.4<1>:ud   r34.4<1;1,0>:ud                  {$14.src}
(~f1.0) goto (16|M0)                         L4224                  L4224                
L3992:
(W)     add (1|M0)               r2.0<1>:f     r29.0<0;1,0>:f    r29.1<0;1,0>:f   {Compacted,A@3}
(W)     add (1|M0)               r3.0<1>:f     r29.2<0;1,0>:f    r29.3<0;1,0>:f   {$1.dst}
        sync.allrd                           ($4,$12,$13)                
(W)     add (1|M0)               r8.0<1>:f     r25.4<0;1,0>:f    r25.5<0;1,0>:f   {F@4}
(W)     add (1|M0)               r9.0<1>:f     r25.6<0;1,0>:f    r25.7<0;1,0>:f   {$5.src}
        sync.allrd                           ($0,$3,$11)                
(W)     add (1|M0)               r12.0<1>:f    r41.0<0;1,0>:f    r41.1<0;1,0>:f   {Compacted,F@5}
(W)     add (1|M0)               r13.0<1>:f    r41.2<0;1,0>:f    r41.3<0;1,0>:f  
(W)     add (1|M0)               r15.0<1>:f    r26.4<0;1,0>:f    r26.5<0;1,0>:f   {I@2}
(W)     add (1|M0)               r16.0<1>:f    r26.6<0;1,0>:f    r26.7<0;1,0>:f  
(W)     add (1|M0)               r7.0<1>:f     r2.0<0;1,0>:f     r3.0<0;1,0>:f    {Compacted,F@7}
(W)     add (1|M0)               r10.0<1>:f    r8.0<0;1,0>:f     r9.0<0;1,0>:f    {Compacted,F@6}
(W)     add (1|M0)               r14.0<1>:f    r12.0<0;1,0>:f    r13.0<0;1,0>:f   {Compacted,F@5}
(W)     add (1|M0)               r17.0<1>:f    r15.0<0;1,0>:f    r16.0<0;1,0>:f   {Compacted,F@4}
(W)     add (1|M0)               r11.0<1>:f    r7.0<0;1,0>:f     r10.0<0;1,0>:f   {Compacted,F@3}
(W)     add (1|M0)               r18.0<1>:f    r14.0<0;1,0>:f    r17.0<0;1,0>:f   {Compacted,F@2}
(W)     shl (1|M0)               r20.0<1>:d    r21.8<0;1,0>:ub   2:w              
(W)     add (1|M0)               r19.0<1>:f    r11.0<0;1,0>:f    r18.0<0;1,0>:f   {Compacted,F@1}
(W)     send.slm (1|M0)          null     r20     r19:1   0x0            0x02008504           {A@1,$7} // wr:1+1, rd:0; store.slm.d32x1t.a32
L4224:
        join (16|M0)                         L4760                                
L4240:
(W)     send.slm (1|M0)          r2       r21     null:0  0x0            0x0210001F           {$8} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$1.dst}
(W)     mov (2|M0)               r3.10<1>:ub   r21.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$8.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$9} // wr:1+0, rd:0; signal barrier
// Workgroup barrier: the subgroup sums in shared local memory are visible to lane 0, which adds the eight sums in order and stores partials[tile].
(W)     sync.bar                             null                            
        cmp (16|M0)   (eq)f0.1   null<1>:w     r1.0<1;1,0>:w     0:w              
(~f0.1) goto (16|M0)                         L4760                  L4760                
L4360:
(W)     mul (1|M0)               acc0.0<1>:d   r6.6<0;1,0>:d     r6.10<0;1,0>:uw 
(W)     mach (1|M0)              r2.0<1>:d     r6.6<0;1,0>:d     r6.5<0;1,0>:d   
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r6.14<0;1,0>:uw  {Compacted,I@1}
(W)     mach (1|M0)              r3.0<1>:d     r2.0<0;1,0>:d     r6.7<0;1,0>:d    {Compacted,$9.src}
        sync.nop                             null                             {Compacted,$4.src}
(W)     add (1|M0)               r7.0<1>:d     r3.0<0;1,0>:d     15:w               {Compacted,I@1}
(W)     shr (1|M0)               r24.7<1>:ud   r7.0<0;1,0>:ud    4:w               {I@1}
(W)     cmp (16|M0)   (eq)f0.0   null<1>:d     r24.7<0;1,0>:d    0:w               {Compacted,I@1}
(~f0.0) goto (16|M0)                         L4488                  L4488                
L4464:
(W)     mov (1|M0)               r42.0<1>:f    0.0:f                               {Compacted}
        goto (16|M0)                         L4488                  L4624                
L4488:
        join (16|M0)                         L4624                                
L4504:
(W)     mov (1|M0)               r25.1<1>:d    0:w                              
(W)     mov (1|M0)               r25.2<1>:f    0.0:f                               {Compacted}
L4528:
(W)     shl (1|M0)               r2.0<1>:d     r25.1<0;1,0>:d    2:w               {Compacted,I@1}
(W)     add (1|M0)               r25.1<1>:d    r25.1<0;1,0>:d    1:w               {Compacted}
(W)     send.slm (1|M0)          r3       r2      null:0  0x0            0x02108500           {A@2,$10} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     cmp (16|M0)   (lt)f1.1   null<1>:d     r25.1<0;1,0>:ud   r24.7<0;1,0>:ud  {I@1}
        sync.nop                             null                             {Compacted,$10.dst}
(W)     add (1|M0)               r25.2<1>:f    r25.2<0;1,0>:f    r3.0<0;1,0>:f    {F@1}
(W)     mov (1|M0)               r42.0<1>:f    r25.2<0;1,0>:f                   {Compacted,F@1}
(f1.1)  goto.b (16|M0)                       L4624                  L4528                
L4624:
        join (16|M0)                         L4760                                
L4640:
(W)     shl (1|M0)               r2.0<1>:d     r24.2<0;1,0>:d    2:w               {Compacted}
        sync.nop                             null                             {Compacted,$13.src}
(W)     shr (1|M0)               r8.0<1>:ud    r24.2<0;1,0>:ud   30:w               {$12.src}
        sync.nop                             null                             {Compacted,$5.src}
(W)     addc (1|M0)              r9.0<1>:ud    r2.0<0;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.allrd                           ($0,$3,$11)                
(W)     mov (1|M0)               r12.0<2>:f    r9.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r12.1<2>:ud   r10.0<0;0>:ud     r8.0<0;0>:ud      r4.7<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r12     r42:1   0x0            0x02008584           {A@1,$14} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L4760:
        join (16|M0)                         L4776                                
L4776:
(W)     mov (8|M0)               r127.0<1>:f   r21.0<1;1,0>:f                   {Compacted}
// Exit: end of thread.
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L4800:
(W)     mov (16|M0)              null<1>:ud    0xB4974DEB:ud                             
(W)     mov (16|M0)              null<1>:ud    0x131F3FD7:ud                             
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
