// A32 SIMD8 block reads: packed word 8*c+l holds original channel 4*l+c.
// Each scalar d32x32t message fills four GRFs with the unchanged dot operands.
// Scalar output stores run once per native thread; their lane predicate is uniform.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r73.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     shl (1|M0)               r2.5<1>:d     r73.1<0;1,0>:d    4:w               {A@1}
(W)     add (1|M0)               r74.1<1>:d    r73.8<0;1,0>:ub   r2.5<0;1,0>:d    {I@1}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r74.1<0;1,0>:ud   r2.1<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L13432                  L13432                
L176:
(W)     shr (1|M0)               r74.0<1>:ud   r2.0<0;1,0>:ud    8:w              
(W)     mov (8|M0)               r75.0<1>:w    0x76543210:v                              
(W)     mul (1|M0)               acc0.0<1>:ud  r74.1<0;1,0>:ud   r74.0<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r74.1<0;1,0>:ud   r74.0<0;1,0>:ud  {AccWrEn}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r74.0<0;1,0>:d    0:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               r2.5<1>:d     r4.0<0;1,0>:d     0xB0:uw              {I@3}
(W)     mul (1|M0)               acc0.0<1>:ud  r3.0<0;1,0>:ud    0xB0:uw              {I@2}
(W)     mach (1|M0)              r6.0<1>:ud    r3.0<0;1,0>:ud    0xB0:ud              {AccWrEn}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r7.0<1>:d     r6.0<0;1,0>:d     r2.5<0;1,0>:d    {Compacted,I@2}
(W)     addc (1|M0)              r5.0<1>:ud    r5.0<0;1,0>:ud    r1.2<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r75.5<1>:ud   r8.0<0;0>:ud      r7.0<0;0>:ud      r1.3<0>:ud       {I@1}
(~f0.0) goto (8|M0)                          L496                  L496                
L384:
        mov (8|M0)               r85.0<1>:ud   0x0:ud                             
        mov (8|M0)               r84.0<1>:ud   0x0:ud                             
        mov (8|M0)               r83.0<1>:ud   0x0:ud                             
        mov (8|M0)               r82.0<1>:ud   0x0:ud                             
        mov (8|M0)               r81.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r80.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r79.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r78.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L496                  L11112                
L496:
        join (8|M0)                          L11112                                
L512:
        shl (8|M0)               r3.0<1>:w     r75.0<1;1,0>:w    2:w              
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r2.3<0;1,0>:ud    0x1:uw             
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r2.3<0;1,0>:ud    0x2:uw             
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r2.3<0;1,0>:ud    0x3:uw             
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r2.3<0;1,0>:ud    0x4:uw             
        add (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r3.0<1;1,0>:uw   {Compacted,I@5}
(W)     shl (1|M0)               r75.4<1>:d    r2.0<0;1,0>:d     3:w               {Compacted}
(W)     mul (1|M0)               r74.7<1>:ud   r2.0<0;1,0>:ud    0xC:uw             
(W)     shl (1|M0)               r74.6<1>:d    r2.0<0;1,0>:d     4:w               {Compacted}
(W)     mul (1|M0)               r74.5<1>:ud   r2.0<0;1,0>:ud    0x14:uw             
(W)     mul (1|M0)               r74.4<1>:ud   r2.0<0;1,0>:ud    0x18:uw             
(W)     mul (1|M0)               r95.4<1>:ud   r2.0<0;1,0>:ud    0x1C:uw             
(W)     mov (1|M0)               r95.3<1>:d    16:w                              
(W)     mov (1|M0)               r95.2<1>:d    48:w                              
(W)     mov (1|M0)               r95.1<1>:d    15:w                              
        mov (8|M0)               r85.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r84.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r83.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r82.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r81.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r80.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r79.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r78.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r95.0<1>:d    0:w                              
(W)     mov (1|M0)               r75.7<1>:d    r5.0<0;1,0>:d                   
        shl (8|M0)               r77.0<1>:d    r3.0<1;1,0>:uw    2:w              
(W)     mov (1|M0)               r74.4<1>:uw   f1.1<0;1,0>:uw                  
(W)     mov (1|M0)               r74.5<1>:uw   f1.0<0;1,0>:uw                  
(W)     mov (1|M0)               r74.6<1>:uw   f0.1<0;1,0>:uw                  
        shl (8|M0)               r76.0<1>:d    acc0.0<1;1,0>:d   2:w              
(W)     mov (1|M0)               r74.7<1>:uw   f0.0<0;1,0>:uw                  
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r2.3<0;1,0>:ud    0x5:uw             
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r2.3<0;1,0>:ud    0x6:uw             
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r2.3<0;1,0>:ud    0x7:uw             
L968:
(W)     addc (1|M0)              r3.0<1>:ud    r75.7<0;1,0>:ud   0x30:ud              {AccWrEn,I@7}
(W)     mov (1|M0)               r12.0<2>:d    r75.7<0;1,0>:d                  
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r5.0<1>:ud    r75.7<0;1,0>:ud   0x10:ud              {AccWrEn}
(W)     mov (1|M0)               r2.6<2>:d     r3.0<0;1,0>:d                    {I@4}
(W)     add (1|M0)               r2.7<2>:ud    r4.0<0;1,0>:ud    r75.5<0;1,0>:ud  {I@3}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r5.2<2>:d     r5.0<0;1,0>:d                    {I@4}
(W)     mov (2|M0)               r7.0<1>:ud    r2.6<1;1,0>:ud                   {I@3}
(W)     add (1|M0)               r5.3<2>:ud    r6.0<0;1,0>:ud    r75.5<0;1,0>:ud  {I@3}
(W)     send.ugm (1|M0)          r8       r7      null:0  0x0            0x0240E580           {A@2,$1} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     mov (1|M0)               r12.1<2>:d    r75.5<0;1,0>:d                  
(W)     mov (2|M0)               r13.0<1>:ud   r5.2<1;1,0>:ud                   {I@2}
(W)     send.ugm (1|M0)          r14      r12     null:0  0x0            0x0210B580           {A@2,$2} // wr:1+0, rd:1; load.ugm.d32x4t.a64
(W)     send.ugm (1|M0)          r15      r13     null:0  0x0            0x0210C580           {A@1,$3} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     shl (1|M0)               r75.6<1>:d    r95.0<0;1,0>:d    10:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        add (8|M0)               r94.0<1>:d    r77.0<1;1,0>:d    r75.6<0;1,0>:d   {Compacted,I@2}
        add3 (8|M0)              r3.0<1>:d     r77.0<1;0>:d      r75.6<0;0>:d      128:w              
        add3 (8|M0)              r4.0<1>:d     r77.0<1;0>:d      r75.6<0;0>:d      256:w              
(W)     send.ugm (1|M0)          r16      r94     null:0  a0.0        0x2240E500           {ExBSO,A@3,$4} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r20      r3      null:0  a0.0        0x2240E500           {ExBSO,A@2,$5} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r24      r4      null:0  a0.0        0x2240E500           {ExBSO,A@1,$6} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        add3 (8|M0)              r6.0<1>:d     r77.0<1;0>:d      r75.6<0;0>:d      384:w              
        add3 (8|M0)              r5.0<1>:d     r77.0<1;0>:d      r75.6<0;0>:d      512:w              
(W)     send.ugm (1|M0)          r28      r6      null:0  a0.0        0x2240E500           {ExBSO,A@2,$7} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r32      r5      null:0  a0.0        0x2240E500           {ExBSO,A@1,$8} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        add3 (8|M0)              r7.0<1>:d     r77.0<1;0>:d      r75.6<0;0>:d      640:w               {$1.src}
        add3 (8|M0)              r12.0<1>:d    r77.0<1;0>:d      r75.6<0;0>:d      768:w               {$2.src}
(W)     send.ugm (1|M0)          r36      r7      null:0  a0.0        0x2240E500           {ExBSO,A@2,$9} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r40      r12     null:0  a0.0        0x2240E500           {ExBSO,A@1,$10} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        add3 (8|M0)              r13.0<1>:d    r77.0<1;0>:d      r75.6<0;0>:d      896:w               {$3.src}
(W)     mov (1|M0)               f1.1<1>:uw    r74.4<0;1,0>:uw                 
(W)     send.ugm (1|M0)          r44      r13     null:0  a0.0        0x2240E500           {ExBSO,A@2,$11} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$5.src}
        shr (8|M0)               r3.0<1>:ud    r8.0<1;1,0>:ud    4:w               {$1.dst}
        and (8|M0)               r48.0<1>:d    r8.0<1;1,0>:d     252645135:d              
        sync.nop                             null                             {Compacted,$8.src}
        and (8|M0)               r5.0<1>:d     r3.0<1;1,0>:d     252645135:d               {I@2}
        sync.nop                             null                             {Compacted,$6.src}
(W)     and (2|M0)               r4.0<1>:d     r14.1<1;1,0>:d    63:w               {Compacted,$2.dst}
        sync.nop                             null                             {Compacted,$7.src}
        mov (8|M0)               r6.0<1>:ud    r48.3<4;1,0>:ub                  {I@3}
(W)     shr (1|M0)               r2.5<1>:ud    r14.1<0;1,0>:ud   8:w              
(W)     shr (1|M0)               r2.6<1>:ud    r14.2<0;1,0>:ud   8:w              
        shr (8|M0)               acc0.0<1>:ud  r15.0<1;1,0>:ud   20:w               {$3.dst}
        mov (8|M0)               r50.0<1>:ud   r48.2<4;1,0>:ub                 
(W)     mov (1|M0)               r4.2<1>:f     r14.0<0;1,0>:hf                 
(W)     mov (1|M0)               r12.1<1>:f    r14.1<0;1,0>:hf                  {$10.src}
        shr (8|M0)               r3.0<1>:ud    r9.0<1;1,0>:ud    4:w              
(W)     shr (1|M0)               r12.4<1>:ud   r14.1<0;1,0>:ud   16:w              
(W)     shr (1|M0)               r12.5<1>:ud   r14.2<0;1,0>:ud   16:w              
        shr (8|M0)               acc2.0<1>:ud  r15.0<1;1,0>:ud   12:w              
        shr (8|M0)               r13.0<1>:ud   r15.0<1;1,0>:ud   21:w               {$11.src}
        mov (8|M0)               r51.0<1>:ud   r5.3<4;1,0>:ub                  
(W)     mov (1|M0)               r2.7<1>:f     r4.0<0;1,0>:ud                   {Compacted}
(W)     mov (1|M0)               r12.0<1>:f    r4.1<0;1,0>:ud                   {Compacted}
(W)     and (1|M0)               r12.2<1>:d    r2.5<0;1,0>:d     63:w               {I@7}
(W)     and (1|M0)               r12.3<1>:d    r2.6<0;1,0>:d     63:w               {I@7}
        bfn.0xF8 (8|M0)          r6.0<1>:ud    acc0.0<1;0>:ud    r95.3<0;0>:ud     r6.0<1>:ud       // s0&s1|s2
        and (8|M0)               r49.0<1>:d    r9.0<1;1,0>:d     252645135:d              
        mov (8|M0)               r53.0<1>:ud   r48.1<4;1,0>:ub                 
(W)     shr (1|M0)               r4.7<1>:ud    r14.1<0;1,0>:ud   24:w              
        shr (8|M0)               acc0.0<1>:ud  r15.0<1;1,0>:ud   4:w              
        shr (8|M0)               r55.0<1>:ud   r15.0<1;1,0>:ud   13:w              
        mov (8|M0)               r56.0<1>:ud   r5.2<4;1,0>:ub                  
        shr (8|M0)               r57.0<1>:ud   r15.0<1;1,0>:ud   22:w              
(W)     and (1|M0)               r4.5<1>:d     r12.4<0;1,0>:d    63:w              
(W)     and (1|M0)               r4.6<1>:d     r12.5<0;1,0>:d    63:w              
        bfn.0xF8 (8|M0)          r50.0<1>:ud   acc2.0<1;0>:ud    r95.3<0;0>:ud     r50.0<1>:ud      // s0&s1|s2
        bfn.0xF8 (8|M0)          r51.0<1>:ud   r13.0<1;0>:ud     r95.3<0;0>:ud     r51.0<1>:ud      // s0&s1|s2
(W)     mul (1|M0)               r4.0<1>:f     r4.2<0;1,0>:f     r2.7<0;1,0>:f    {F@2}
(W)     mul (1|M0)               r4.1<1>:f     r12.1<0;1,0>:f    -r12.0<0;1,0>:f  {Compacted,F@2}
(W)     shr (1|M0)               r2.5<1>:ud    r14.2<0;1,0>:ud   24:w              
(W)     mov (1|M0)               r4.3<1>:f     r12.2<0;1,0>:ud                 
(W)     shr (1|M0)               r2.6<1>:ud    r14.1<0;1,0>:ud   2:w              
(W)     mov (1|M0)               r4.4<1>:f     r12.3<0;1,0>:ud                 
        mov (8|M0)               r54.0<1>:f    r6.0<1;1,0>:ud                   {Compacted}
        mov (8|M0)               r7.0<1>:ud    r49.3<4;1,0>:ub                  {$9.src}
(W)     shr (1|M0)               r2.7<1>:ud    r14.2<0;1,0>:ud   2:w               {F@5}
        and (8|M0)               r6.0<1>:d     r3.0<1;1,0>:d     252645135:d               {F@1}
        mov (8|M0)               r58.0<1>:ud   r48.0<4;1,0>:ub                 
        shr (8|M0)               r60.0<1>:ud   r15.0<1;1,0>:ud   5:w              
        mov (8|M0)               r61.0<1>:ud   r5.1<4;1,0>:ub                  
        shr (8|M0)               acc2.0<1>:ud  r15.0<1;1,0>:ud   14:w              
        mov (8|M0)               r64.0<1>:ud   r49.2<4;1,0>:ub                 
        bfn.0xF8 (8|M0)          r53.0<1>:ud   acc0.0<1;0>:ud    r95.3<0;0>:ud     r53.0<1>:ud      // s0&s1|s2
        bfn.0xF8 (8|M0)          r56.0<1>:ud   r55.0<1;0>:ud     r95.3<0;0>:ud     r56.0<1>:ud      // s0&s1|s2
        shl (8|M0)               r13.0<1>:d    r15.0<1;1,0>:d    4:w               {Compacted}
        mov (8|M0)               r59.0<1>:f    r50.0<1;1,0>:ud                  {Compacted}
        mov (8|M0)               r62.0<1>:f    r51.0<1;1,0>:ud                  {Compacted}
(W)     shr (1|M0)               r12.2<1>:ud   r14.1<0;1,0>:ud   10:w              
(W)     shr (1|M0)               r12.3<1>:ud   r14.2<0;1,0>:ud   10:w              
        mad (8|M0)               r90.0<1>:f    r4.1<0;0>:f       r54.0<1;0>:f      r4.0<0>:f        {Compacted}
        bfn.0xF8 (8|M0)          r7.0<1>:ud    r57.0<1;0>:ud     r95.3<0;0>:ud     r7.0<1>:ud       // s0&s1|s2
(W)     mul (1|M0)               r3.0<1>:f     r4.2<0;1,0>:f     r4.3<0;1,0>:f   
(W)     mul (1|M0)               r3.1<1>:f     r12.1<0;1,0>:f    -r4.4<0;1,0>:f  
(W)     mov (1|M0)               r3.2<1>:f     r4.5<0;1,0>:ud                  
(W)     mov (1|M0)               r3.3<1>:f     r4.6<0;1,0>:ud                  
(W)     and (1|M0)               r3.4<1>:d     r4.7<0;1,0>:d     63:w              
(W)     and (1|M0)               r3.5<1>:d     r2.5<0;1,0>:d     63:w              
(W)     and (1|M0)               r3.6<1>:d     r2.6<0;1,0>:d     48:w              
(W)     shr (1|M0)               r3.7<1>:ud    r14.3<0;1,0>:ud   4:w              
(W)     and (1|M0)               r12.0<1>:d    r2.7<0;1,0>:d     48:w               {Compacted}
        shr (8|M0)               acc0.0<1>:ud  r15.0<1;1,0>:ud   23:w              
        and (8|M0)               r52.0<1>:d    r10.0<1;1,0>:d    252645135:d              
        mov (8|M0)               r50.0<1>:ud   r6.3<4;1,0>:ub                   {F@7}
        shr (8|M0)               r51.0<1>:ud   r10.0<1;1,0>:ud   4:w               {F@6}
        mov (8|M0)               r65.0<1>:ud   r5.0<4;1,0>:ub                  
        shr (8|M0)               r67.0<1>:ud   r15.0<1;1,0>:ud   6:w              
        mov (8|M0)               r68.0<1>:ud   r49.1<4;1,0>:ub                 
        bfn.0xF8 (8|M0)          r61.0<1>:ud   r60.0<1;0>:ud     r95.3<0;0>:ud     r61.0<1>:ud      // s0&s1|s2
        bfn.0xF8 (8|M0)          r64.0<1>:ud   acc2.0<1;0>:ud    r95.3<0;0>:ud     r64.0<1>:ud      // s0&s1|s2
        mov (8|M0)               r66.0<1>:f    r56.0<1;1,0>:ud                  {Compacted}
        bfn.0xF8 (8|M0)          r58.0<1>:ud   r13.0<1;0>:ud     r95.3<0;0>:ud     r58.0<1>:ud      // s0&s1|s2
        mad (8|M0)               r91.0<1>:f    r4.1<0;0>:f       r59.0<1;0>:f      r4.0<0>:f        {Compacted}
        mov (8|M0)               r54.0<1>:f    r53.0<1;1,0>:ud                  {Compacted}
        sync.nop                             null                             {Compacted,$4.dst}
        mul (8|M0)               r55.0<1>:f    r90.0<1;1,0>:f    r19.0<1;1,0>:f   {Compacted,F@7}
        shl (8|M0)               r57.0<1>:d    r15.0<1;1,0>:d    3:w               {Compacted}
        mad (8|M0)               r87.0<1>:f    r3.1<0;0>:f       r62.0<1;0>:f      r3.0<0>:f        {Compacted,F@7}
(W)     shr (1|M0)               r4.6<1>:ud    r14.3<0;1,0>:ud   8:w               {F@6}
(W)     and (1|M0)               r4.7<1>:d     r12.2<0;1,0>:d    48:w              
(W)     mul (1|M0)               r2.5<1>:f     r4.2<0;1,0>:f     r3.2<0;1,0>:f   
(W)     mul (1|M0)               r2.6<1>:f     r12.1<0;1,0>:f    -r3.3<0;1,0>:f  
(W)     mov (1|M0)               r4.3<1>:f     r3.5<0;1,0>:ud                  
(W)     bfn.0xF8 (1|M0)          r4.4<1>:ud    r14.3<0;0>:ud     r95.1<0;0>:ud     r3.6<0>:ud       // s0&s1|s2
(W)     mov (1|M0)               r2.7<1>:f     r3.4<0;1,0>:ud                  
(W)     bfn.0xF8 (1|M0)          r4.5<1>:ud    r3.7<0;0>:ud      r95.1<0;0>:ud     r12.0<0>:ud      // s0&s1|s2
        bfn.0xF8 (8|M0)          r50.0<1>:ud   acc0.0<1;0>:ud    r95.3<0;0>:ud     r50.0<1>:ud      // s0&s1|s2
        shr (8|M0)               acc0.0<1>:ud  r15.0<1;1,0>:ud   24:w              
        and (8|M0)               r60.0<1>:d    r51.0<1;1,0>:d    252645135:d              
        mov (8|M0)               r56.0<1>:ud   r52.3<4;1,0>:ub                  {F@7}
        mov (8|M0)               r13.0<1>:f    r7.0<1;1,0>:ud                   {Compacted,I@7}
        mov (8|M0)               r59.0<1>:ud   r6.2<4;1,0>:ub                   {F@7}
        shr (8|M0)               acc2.0<1>:ud  r15.0<1;1,0>:ud   15:w              
(W)     shr (1|M0)               r7.0<1>:ud    r14.3<0;1,0>:ud   12:w               {F@1}
(W)     and (1|M0)               r7.1<1>:d     r12.3<0;1,0>:d    48:w              
(W)     shr (1|M0)               r7.2<1>:ud    r14.1<0;1,0>:ud   18:w              
(W)     shr (1|M0)               r7.3<1>:ud    r14.2<0;1,0>:ud   18:w              
        shl (8|M0)               r70.0<1>:d    r15.0<1;1,0>:d    2:w               {Compacted}
        mov (8|M0)               r71.0<1>:ud   r49.0<4;1,0>:ub                 
(W)     shr (1|M0)               r12.4<1>:ud   r14.1<0;1,0>:ud   26:w              
        bfn.0xF8 (8|M0)          r68.0<1>:ud   r67.0<1;0>:ud     r95.3<0;0>:ud     r68.0<1>:ud      // s0&s1|s2
        mov (8|M0)               r63.0<1>:f    r61.0<1;1,0>:ud                  {Compacted}
        mad (8|M0)               r88.0<1>:f    r3.1<0;0>:f       r66.0<1;0>:f      r3.0<0>:f        {Compacted}
        mad (8|M0)               r92.0<1>:f    r4.1<0;0>:f       r54.0<1;0>:f      r4.0<0>:f        {Compacted}
        mad (8|M0)               r62.0<1>:f    r55.0<1;0>:f      r18.0<1;0>:f      r91.0<1>:f       {Compacted}
        bfn.0xF8 (8|M0)          r65.0<1>:ud   r57.0<1;0>:ud     r95.3<0;0>:ud     r65.0<1>:ud      // s0&s1|s2
        mul (8|M0)               r69.0<1>:f    r87.0<1;1,0>:f    r23.0<1;1,0>:f   {Compacted,$5.dst}
(W)     shr (1|M0)               r12.2<1>:ud   r14.3<0;1,0>:ud   20:w              
(W)     mul (1|M0)               r3.3<1>:f     r12.1<0;1,0>:f    -r4.3<0;1,0>:f  
(W)     bfn.0xF8 (1|M0)          r3.6<1>:ud    r4.6<0;0>:ud      r95.1<0;0>:ud     r4.7<0>:ud       // s0&s1|s2
(W)     mov (1|M0)               r3.4<1>:f     r4.4<0;1,0>:ud                  
(W)     mul (1|M0)               r3.2<1>:f     r4.2<0;1,0>:f     r2.7<0;1,0>:f   
        mov (8|M0)               r48.0<1>:f    r58.0<1;1,0>:ud                  {Compacted}
(W)     mov (1|M0)               r3.5<1>:f     r4.5<0;1,0>:ud                  
        mov (8|M0)               r51.0<1>:f    r64.0<1;1,0>:ud                  {Compacted}
        bfn.0xF8 (8|M0)          r56.0<1>:ud   acc0.0<1;0>:ud    r95.3<0;0>:ud     r56.0<1>:ud      // s0&s1|s2
        mad (8|M0)               r86.0<1>:f    r2.6<0;0>:f       r13.0<1;0>:f      r2.5<0>:f       
        bfn.0xF8 (8|M0)          r59.0<1>:ud   acc2.0<1;0>:ud    r95.3<0;0>:ud     r59.0<1>:ud      // s0&s1|s2
(W)     bfn.0xF8 (1|M0)          r3.7<1>:ud    r7.0<0;0>:ud      r95.1<0;0>:ud     r7.1<0>:ud       // s0&s1|s2
(W)     and (1|M0)               r12.0<1>:d    r7.2<0;1,0>:d     48:w               {Compacted}
(W)     and (1|M0)               r12.3<1>:d    r7.3<0;1,0>:d     48:w               {Compacted}
        mov (8|M0)               r49.0<1>:ud   r60.3<4;1,0>:ub                 
        mov (8|M0)               r61.0<1>:ud   r52.2<4;1,0>:ub                 
        mov (8|M0)               r54.0<1>:ud   r6.1<4;1,0>:ub                   {F@7}
        mov (8|M0)               r55.0<1>:f    r50.0<1;1,0>:ud                  {Compacted}
        shr (8|M0)               acc0.0<1>:ud  r15.0<1;1,0>:ud   16:w              
(W)     shr (1|M0)               r2.7<1>:ud    r14.3<0;1,0>:ud   16:w               {F@6}
        shr (8|M0)               acc2.0<1>:ud  r15.0<1;1,0>:ud   7:w              
        and (8|M0)               r5.0<1>:d     r11.0<1;1,0>:d    252645135:d              
        shr (8|M0)               r13.0<1>:ud   r15.0<1;1,0>:ud   25:w               {F@2}
        shr (8|M0)               r50.0<1>:ud   r11.0<1;1,0>:ud   4:w               {F@1}
(W)     shr (1|M0)               r14.5<1>:ud   r14.3<0;1,0>:ud   28:w              
        mov (8|M0)               r8.0<1>:ud    r6.0<4;1,0>:ub                  
        shr (8|M0)               r10.0<1>:ud   r15.0<1;1,0>:ud   8:w              
        bfn.0xF8 (8|M0)          r71.0<1>:ud   r70.0<1;0>:ud     r95.3<0;0>:ud     r71.0<1>:ud      // s0&s1|s2
(W)     and (1|M0)               r14.4<1>:d    r12.4<0;1,0>:d    48:w              
        mov (8|M0)               r67.0<1>:f    r68.0<1;1,0>:ud                  {Compacted}
        mad (8|M0)               r89.0<1>:f    r3.1<0;0>:f       r63.0<1;0>:f      r3.0<0>:f        {Compacted}
        mad (8|M0)               r66.0<1>:f    r69.0<1;0>:f      r22.0<1;0>:f      r88.0<1>:f       {Compacted}
(W)     shr (1|M0)               r4.7<1>:ud    r14.3<0;1,0>:ud   24:w              
(W)     mov (1|M0)               r4.3<1>:f     r3.6<0;1,0>:ud                  
        mad (8|M0)               r93.0<1>:f    r4.1<0;0>:f       r48.0<1;0>:f      r4.0<0>:f        {Compacted}
        mov (8|M0)               r64.0<1>:f    r65.0<1;1,0>:ud                  {Compacted}
        mad (8|M0)               r97.0<1>:f    r2.6<0;0>:f       r51.0<1;0>:f      r2.5<0>:f       
        mad (8|M0)               r53.0<1>:f    r62.0<1;0>:f      r17.0<1;0>:f      r92.0<1>:f       {Compacted}
        mul (8|M0)               r72.0<1>:f    r86.0<1;1,0>:f    r27.0<1;1,0>:f   {Compacted,$6.dst}
        mov (8|M0)               r9.0<1>:f     r59.0<1;1,0>:ud                  {Compacted}
(W)     mov (1|M0)               r4.4<1>:f     r3.7<0;1,0>:ud                  
        shl (8|M0)               r7.0<1>:d     r15.0<1;1,0>:d    1:w               {Compacted}
(W)     bfn.0xF8 (1|M0)          r4.6<1>:ud    r12.2<0;0>:ud     r95.1<0;0>:ud     r12.3<0>:ud      // s0&s1|s2
        mad (8|M0)               r96.0<1>:f    r3.3<0;0>:f       r55.0<1;0>:f      r3.2<0>:f        {Compacted}
        bfn.0xF8 (8|M0)          r61.0<1>:ud   acc0.0<1;0>:ud    r95.3<0;0>:ud     r61.0<1>:ud      // s0&s1|s2
(W)     bfn.0xF8 (1|M0)          r4.5<1>:ud    r2.7<0;0>:ud      r95.1<0;0>:ud     r12.0<0>:ud      // s0&s1|s2
        bfn.0xF8 (8|M0)          r54.0<1>:ud   acc2.0<1;0>:ud    r95.3<0;0>:ud     r54.0<1>:ud      // s0&s1|s2
        mov (8|M0)               r11.0<1>:ud   r52.1<4;1,0>:ub                 
        bfn.0xF8 (8|M0)          r49.0<1>:ud   r13.0<1;0>:ud     r95.3<0;0>:ud     r49.0<1>:ud      // s0&s1|s2
        shr (8|M0)               r6.0<1>:ud    r15.0<1;1,0>:ud   26:w              
        mov (8|M0)               r48.0<1>:f    r56.0<1;1,0>:ud                  {Compacted}
(W)     mul (1|M0)               r4.0<1>:f     r4.2<0;1,0>:f     r3.4<0;1,0>:f   
(W)     mul (1|M0)               r4.1<1>:f     r12.1<0;1,0>:f    -r3.5<0;1,0>:f  
        shr (8|M0)               acc2.0<1>:ud  r15.0<1;1,0>:ud   17:w              
        mov (8|M0)               r62.0<1>:ud   r60.2<4;1,0>:ub                  {F@7}
        mov (8|M0)               r55.0<1>:ud   r5.3<4;1,0>:ub                   {F@4}
        and (8|M0)               r57.0<1>:d    r50.0<1;1,0>:d    252645135:d              
(W)     shr (1|M0)               r56.0<1>:ud   r14.2<0;1,0>:ud   26:w               {F@3}
        mov (8|M0)               r18.0<1>:ud   r60.1<4;1,0>:ub                 
        mad (8|M0)               r99.0<1>:f    r2.6<0;0>:f       r67.0<1;0>:f      r2.5<0>:f       
        mov (8|M0)               r69.0<1>:ud   r52.0<4;1,0>:ub                 
        mad (8|M0)               r98.0<1>:f    r3.1<0;0>:f       r64.0<1;0>:f      r3.0<0>:f        {Compacted}
        shr (8|M0)               r17.0<1>:ud   r15.0<1;1,0>:ud   9:w              
        mov (8|M0)               r59.0<1>:f    r71.0<1;1,0>:ud                  {Compacted}
        mad (8|M0)               r63.0<1>:f    r72.0<1;0>:f      r26.0<1;0>:f      r97.0<1>:f       {Compacted}
        mad (8|M0)               r100.0<1>:f   r3.3<0;0>:f       r9.0<1;0>:f       r3.2<0>:f        {Compacted}
        bfn.0xF8 (8|M0)          r8.0<1>:ud    r7.0<1;0>:ud      r95.3<0;0>:ud     r8.0<1>:ud       // s0&s1|s2
        mul (8|M0)               r68.0<1>:f    r96.0<1;1,0>:f    r31.0<1;1,0>:f   {Compacted,$7.dst}
(W)     mul (1|M0)               r2.7<1>:f     r4.2<0;1,0>:f     r4.3<0;1,0>:f   
        mad (8|M0)               acc0.0<1>:f   r66.0<1;0>:f      r21.0<1;0>:f      r89.0<1>:f       {Compacted}
        mov (8|M0)               r65.0<1>:f    r54.0<1;1,0>:ud                  {Compacted}
        mad (8|M0)               acc1.0<1>:f   r53.0<1;0>:f      r16.0<1;0>:f      r93.0<1>:f       {Compacted}
        bfn.0xF8 (8|M0)          r11.0<1>:ud   r10.0<1;0>:ud     r95.3<0;0>:ud     r11.0<1>:ud      // s0&s1|s2
        mov (8|M0)               r19.0<1>:f    r49.0<1;1,0>:ud                  {Compacted}
(W)     mov (1|M0)               r3.4<1>:f     r4.6<0;1,0>:ud                  
(W)     bfn.0xF8 (1|M0)          r3.5<1>:ud    r4.7<0;0>:ud      r95.1<0;0>:ud     r14.4<0>:ud      // s0&s1|s2
        mad (8|M0)               r101.0<1>:f   r4.1<0;0>:f       r48.0<1;0>:f      r4.0<0>:f        {Compacted}
        bfn.0xF8 (8|M0)          r62.0<1>:ud   acc2.0<1;0>:ud    r95.3<0;0>:ud     r62.0<1>:ud      {I@7} // s0&s1|s2
        bfn.0xF8 (8|M0)          r55.0<1>:ud   r6.0<1;0>:ud      r95.3<0;0>:ud     r55.0<1>:ud      {I@7} // s0&s1|s2
(W)     bfn.0xEA (1|M0)          r3.6<1>:ud    r14.5<0;0>:ud     r56.0<0;0>:ud     r95.2<0>:ud      {I@7} // s0|s1&s2
(W)     mul (1|M0)               r3.0<1>:f     r12.1<0;1,0>:f    -r4.4<0;1,0>:f  
(W)     mov (1|M0)               r3.1<1>:f     r4.5<0;1,0>:ud                  
        mov (8|M0)               r9.0<1>:ud    r5.2<4;1,0>:ub                   {F@7}
        shr (8|M0)               acc2.0<1>:ud  r15.0<1;1,0>:ud   18:w              
        mov (8|M0)               r16.0<1>:f    r61.0<1;1,0>:ud                  {Compacted}
        shr (8|M0)               r10.0<1>:ud   r15.0<1;1,0>:ud   27:w              
        mov (8|M0)               r48.0<1>:ud   r57.3<4;1,0>:ub                  {F@4}
        bfn.0xF8 (8|M0)          r69.0<1>:ud   r15.0<1;0>:ud     r95.3<0;0>:ud     r69.0<1>:ud      // s0&s1|s2
        bfn.0xF8 (8|M0)          r18.0<1>:ud   r17.0<1;0>:ud     r95.3<0;0>:ud     r18.0<1>:ud      // s0&s1|s2
        mad (8|M0)               r102.0<1>:f   r2.6<0;0>:f       r59.0<1;0>:f      r2.5<0>:f       
        mov (8|M0)               r52.0<1>:f    r8.0<1;1,0>:ud                   {Compacted}
        mov (8|M0)               r21.0<1>:ud   r5.1<4;1,0>:ub                  
        mad (8|M0)               r50.0<1>:f    acc0.0<1;0>:f     r20.0<1;0>:f      r98.0<1>:f      
        shr (8|M0)               r54.0<1>:ud   r15.0<1;1,0>:ud   1:w              
        mad (8|M0)               r103.0<1>:f   r3.3<0;0>:f       r65.0<1;0>:f      r3.2<0>:f        {Compacted}
        add (8|M0)               acc1.0<1>:f   r78.0<1;1,0>:f    acc1.0<1;1,0>:f 
        mov (8|M0)               r53.0<1>:f    r11.0<1;1,0>:ud                  {Compacted}
(W)     mov (1|M0)               r4.3<1>:f     r3.5<0;1,0>:ud                  
        mad (8|M0)               acc0.0<1>:f   r63.0<1;0>:f      r25.0<1;0>:f      r99.0<1>:f       {Compacted}
        mad (8|M0)               r6.0<1>:f     r68.0<1;0>:f      r30.0<1;0>:f      r100.0<1>:f      {Compacted,I@7}
        sync.nop                             null                             {Compacted,$8.dst}
        mul (8|M0)               r14.0<1>:f    r101.0<1;1,0>:f   r35.0<1;1,0>:f   {Compacted,I@7}
        mov (8|M0)               r22.0<1>:f    r55.0<1;1,0>:ud                  {Compacted}
(W)     mov (1|M0)               r4.4<1>:f     r3.6<0;1,0>:ud                  
        mad (8|M0)               r105.0<1>:f   r3.0<0;0>:f       r19.0<1;0>:f      r2.7<0>:f        {Compacted}
        bfn.0xF8 (8|M0)          r9.0<1>:ud    acc2.0<1;0>:ud    r95.3<0;0>:ud     r9.0<1>:ud       {I@7} // s0&s1|s2
        mad (8|M0)               r104.0<1>:f   r4.1<0;0>:f       r16.0<1;0>:f      r4.0<0>:f        {Compacted}
        bfn.0xF8 (8|M0)          r48.0<1>:ud   r10.0<1;0>:ud     r95.3<0;0>:ud     r48.0<1>:ud      {I@6} // s0&s1|s2
(W)     mul (1|M0)               r2.5<1>:f     r4.2<0;1,0>:f     r3.1<0;1,0>:f   
(W)     mul (1|M0)               r2.6<1>:f     r12.1<0;1,0>:f    -r3.4<0;1,0>:f  
        shr (8|M0)               acc2.0<1>:ud  r15.0<1;1,0>:ud   10:w              
        mov (8|M0)               r20.0<1>:f    r62.0<1;1,0>:ud                  {Compacted}
        mov (8|M0)               r13.0<1>:ud   r60.0<4;1,0>:ub                 
        shr (8|M0)               r11.0<1>:ud   r15.0<1;1,0>:ud   19:w              
        mov (8|M0)               r16.0<1>:ud   r57.2<4;1,0>:ub                  {F@4}
        mov (8|M0)               r23.0<1>:f    r69.0<1;1,0>:ud                  {Compacted,I@7}
        mov (8|M0)               r56.0<1>:f    r18.0<1;1,0>:ud                  {Compacted,I@7}
        mad (8|M0)               r119.0<1>:f   r3.3<0;0>:f       r52.0<1;0>:f      r3.2<0>:f        {Compacted}
        shr (8|M0)               r58.0<1>:ud   r15.0<1;1,0>:ud   2:w              
        add (8|M0)               r17.0<1>:f    acc1.0<1;1,0>:f   r50.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r118.0<1>:f   r4.1<0;0>:f       r53.0<1;0>:f      r4.0<0>:f        {Compacted}
        mov (8|M0)               r25.0<1>:ud   r57.1<4;1,0>:ub                 
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r24.0<1;0>:f      r102.0<1>:f     
        mad (8|M0)               acc1.0<1>:f   r6.0<1;0>:f       r29.0<1;0>:f      r103.0<1>:f      {Compacted}
        mad (8|M0)               r55.0<1>:f    r14.0<1;0>:f      r34.0<1;0>:f      r104.0<1>:f      {Compacted}
        sync.nop                             null                             {Compacted,$9.dst}
        mul (8|M0)               r10.0<1>:f    r105.0<1;1,0>:f   r39.0<1;1,0>:f   {Compacted,I@7}
(W)     mul (1|M0)               r3.1<1>:f     r4.2<0;1,0>:f     r4.3<0;1,0>:f   
        mad (8|M0)               r116.0<1>:f   r2.6<0;0>:f       r22.0<1;0>:f      r2.5<0>:f       
        bfn.0xF8 (8|M0)          r21.0<1>:ud   acc2.0<1;0>:ud    r95.3<0;0>:ud     r21.0<1>:ud      // s0&s1|s2
        mad (8|M0)               r117.0<1>:f   r3.0<0;0>:f       r20.0<1;0>:f      r2.7<0>:f        {Compacted}
        bfn.0xF8 (8|M0)          r13.0<1>:ud   r54.0<1;0>:ud     r95.3<0;0>:ud     r13.0<1>:ud      {I@6} // s0&s1|s2
        bfn.0xF8 (8|M0)          r16.0<1>:ud   r11.0<1;0>:ud     r95.3<0;0>:ud     r16.0<1>:ud      {I@5} // s0&s1|s2
(W)     mul (1|M0)               r3.2<1>:f     r12.1<0;1,0>:f    -r4.4<0;1,0>:f  
        mov (8|M0)               r49.0<1>:ud   r5.0<4;1,0>:ub                  
        mov (8|M0)               r24.0<1>:f    r9.0<1;1,0>:ud                   {Compacted}
        shr (8|M0)               r6.0<1>:ud    r15.0<1;1,0>:ud   11:w               {F@7}
        mov (8|M0)               r14.0<1>:f    r48.0<1;1,0>:ud                  {Compacted}
        mad (8|M0)               r115.0<1>:f   r4.1<0;0>:f       r23.0<1;0>:f      r4.0<0>:f        {Compacted}
        mad (8|M0)               r114.0<1>:f   r3.0<0;0>:f       r56.0<1;0>:f      r2.7<0>:f        {Compacted}
        add (8|M0)               acc0.0<1>:f   r17.0<1;1,0>:f    acc0.0<1;1,0>:f 
        sync.nop                             null                             {Compacted,$10.dst}
        mul (8|M0)               r22.0<1>:f    r116.0<1;1,0>:f   r43.0<1;1,0>:f   {Compacted,F@7}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r28.0<1;0>:f      r119.0<1>:f     
        mov (8|M0)               r8.0<1>:f     r13.0<1;1,0>:ud                  {Compacted,I@4}
        mov (8|M0)               r11.0<1>:f    r21.0<1;1,0>:ud                  {Compacted,I@3}
        shr (8|M0)               r12.0<1>:ud   r15.0<1;1,0>:ud   3:w               {F@7}
        mad (8|M0)               acc2.0<1>:f   r55.0<1;0>:f      r33.0<1;0>:f      r118.0<1>:f      {Compacted}
        mad (8|M0)               acc3.0<1>:f   r10.0<1;0>:f      r38.0<1;0>:f      r117.0<1>:f      {Compacted}
        bfn.0xF8 (8|M0)          r49.0<1>:ud   r58.0<1;0>:ud     r95.3<0;0>:ud     r49.0<1>:ud      {I@3} // s0&s1|s2
        mad (8|M0)               r113.0<1>:f   r2.6<0;0>:f       r24.0<1;0>:f      r2.5<0>:f        {F@7}
        bfn.0xF8 (8|M0)          r25.0<1>:ud   r6.0<1;0>:ud      r95.3<0;0>:ud     r25.0<1>:ud      {I@3} // s0&s1|s2
        mov (8|M0)               r4.0<1>:f     r16.0<1;1,0>:ud                  {Compacted}
        mad (8|M0)               r111.0<1>:f   r3.2<0;0>:f       r14.0<1;0>:f      r3.1<0>:f        {Compacted}
        mov (8|M0)               r17.0<1>:ud   r57.0<4;1,0>:ub                  {F@7}
        add (8|M0)               r7.0<1>:f     acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               r112.0<1>:f   r3.0<0;0>:f       r8.0<1;0>:f       r2.7<0>:f        {Compacted,F@7}
        mad (8|M0)               r110.0<1>:f   r2.6<0;0>:f       r11.0<1;0>:f      r2.5<0>:f        {F@7}
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r32.0<1;0>:f      r115.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     r37.0<1;0>:f      r114.0<1>:f     
        mov (8|M0)               r19.0<1>:f    r49.0<1;1,0>:ud                  {Compacted,I@3}
        mad (8|M0)               acc3.0<1>:f   r22.0<1;0>:f      r42.0<1;0>:f      r113.0<1>:f      {Compacted,F@7}
        mov (8|M0)               r15.0<1>:f    r25.0<1;1,0>:ud                  {Compacted,I@2}
        mad (8|M0)               r109.0<1>:f   r3.2<0;0>:f       r4.0<1;0>:f       r3.1<0>:f        {Compacted,F@7}
        sync.nop                             null                             {Compacted,$11.dst}
        mul (8|M0)               acc0.0<1>:f   r111.0<1;1,0>:f   r47.0<1;1,0>:f   {Compacted,F@7}
        bfn.0xF8 (8|M0)          r17.0<1>:ud   r12.0<1;0>:ud     r95.3<0;0>:ud     r17.0<1>:ud      {I@1} // s0&s1|s2
        add (8|M0)               acc1.0<1>:f   r7.0<1;1,0>:f     acc1.0<1;1,0>:f  {F@7}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r36.0<1;0>:f      r112.0<1>:f      {F@7}
        mad (8|M0)               r108.0<1>:f   r2.6<0;0>:f       r19.0<1;0>:f      r2.5<0>:f        {F@7}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r41.0<1;0>:f      r110.0<1>:f     
        mad (8|M0)               r106.0<1>:f   r3.2<0;0>:f       r15.0<1;0>:f      r3.1<0>:f        {Compacted,F@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r46.0<1;0>:f      r109.0<1>:f      {F@7}
        mov (8|M0)               r8.0<1>:f     r17.0<1;1,0>:ud                  {Compacted,I@1}
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   acc2.0<1;1,0>:f 
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     r40.0<1;0>:f      r108.0<1>:f      {F@6}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r45.0<1;0>:f      r106.0<1>:f      {F@5}
        mad (8|M0)               r107.0<1>:f   r3.2<0;0>:f       r8.0<1;0>:f       r3.1<0>:f        {Compacted,F@4}
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   acc2.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r44.0<1;0>:f      r107.0<1>:f      {F@2}
        add (8|M0)               r78.0<1>:f    acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
(~f1.1) goto (8|M0)                          L10984                  L10984                
L5464:
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        add (8|M0)               r3.0<1>:d     r76.0<1;1,0>:d    r75.6<0;1,0>:d   {Compacted}
        add3 (8|M0)              r8.0<1>:d     r76.0<1;0>:d      r75.6<0;0>:d      128:w              
        add3 (8|M0)              r13.0<1>:d    r76.0<1;0>:d      r75.6<0;0>:d      256:w              
(W)     send.ugm (1|M0)          r4       r3      null:0  a0.0        0x2240E500           {ExBSO,A@3,$12} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r9       r8      null:0  a0.0        0x2240E500           {ExBSO,A@2,$13} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r14      r13     null:0  a0.0        0x2240E500           {ExBSO,A@1,$14} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        add3 (8|M0)              r18.0<1>:d    r76.0<1;0>:d      r75.6<0;0>:d      384:w              
        add3 (8|M0)              r23.0<1>:d    r76.0<1;0>:d      r75.6<0;0>:d      512:w              
(W)     send.ugm (1|M0)          r19      r18     null:0  a0.0        0x2240E500           {ExBSO,A@2,$15} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r24      r23     null:0  a0.0        0x2240E500           {ExBSO,A@1,$0} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        add3 (8|M0)              r28.0<1>:d    r76.0<1;0>:d      r75.6<0;0>:d      640:w              
        add3 (8|M0)              r33.0<1>:d    r76.0<1;0>:d      r75.6<0;0>:d      768:w              
(W)     send.ugm (1|M0)          r29      r28     null:0  a0.0        0x2240E500           {ExBSO,A@2,$1} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r34      r33     null:0  a0.0        0x2240E500           {ExBSO,A@1,$2} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        add3 (8|M0)              r3.0<1>:d     r76.0<1;0>:d      r75.6<0;0>:d      896:w               {$12.src}
(W)     mov (1|M0)               f1.1<1>:uw    r74.5<0;1,0>:uw                 
(W)     send.ugm (1|M0)          r38      r3      null:0  a0.0        0x2240E500           {ExBSO,A@2,$3} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        mul (8|M0)               acc0.0<1>:f   r90.0<1;1,0>:f    r7.0<1;1,0>:f    {Compacted,$12.dst}
        mul (8|M0)               acc1.0<1>:f   r87.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted,$13.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r6.0<1;0>:f       r91.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r86.0<1;1,0>:f    r17.0<1;1,0>:f   {Compacted,$14.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r11.0<1;0>:f      r88.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r5.0<1;0>:f       r92.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r16.0<1;0>:f      r97.0<1>:f      
        mul (8|M0)               acc3.0<1>:f   r96.0<1;1,0>:f    r22.0<1;1,0>:f   {Compacted,$15.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r10.0<1;0>:f      r89.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r4.0<1;0>:f       r93.0<1>:f      
        mul (8|M0)               r47.0<1>:f    r101.0<1;1,0>:f   r27.0<1;1,0>:f   {Compacted,$0.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r15.0<1;0>:f      r99.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r21.0<1;0>:f      r100.0<1>:f     
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r9.0<1;0>:f       r98.0<1>:f      
        add (8|M0)               acc0.0<1>:f   r79.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mul (8|M0)               r5.0<1>:f     r105.0<1;1,0>:f   r32.0<1;1,0>:f   {Compacted,$1.dst}
        mad (8|M0)               r4.0<1>:f     r47.0<1;0>:f      r26.0<1;0>:f      r104.0<1>:f      {Compacted,F@6}
        mad (8|M0)               r13.0<1>:f    acc2.0<1;0>:f     r14.0<1;0>:f      r102.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r20.0<1;0>:f      r103.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mul (8|M0)               r10.0<1>:f    r116.0<1;1,0>:f   r37.0<1;1,0>:f   {Compacted,$2.dst}
        mad (8|M0)               r9.0<1>:f     r5.0<1;0>:f       r31.0<1;0>:f      r117.0<1>:f      {Compacted,F@6}
        mad (8|M0)               r7.0<1>:f     r4.0<1;0>:f       r25.0<1;0>:f      r118.0<1>:f      {Compacted,F@6}
        mad (8|M0)               r6.0<1>:f     acc3.0<1;0>:f     r19.0<1;0>:f      r119.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r13.0<1;1,0>:f   {Compacted,F@7}
        mul (8|M0)               acc1.0<1>:f   r111.0<1;1,0>:f   r41.0<1;1,0>:f   {Compacted,$3.dst}
        mad (8|M0)               acc2.0<1>:f   r10.0<1;0>:f      r36.0<1;0>:f      r113.0<1>:f      {Compacted,F@6}
        mad (8|M0)               acc3.0<1>:f   r9.0<1;0>:f       r30.0<1;0>:f      r114.0<1>:f      {Compacted,F@6}
        mad (8|M0)               r11.0<1>:f    r7.0<1;0>:f       r24.0<1;0>:f      r115.0<1>:f      {Compacted,F@6}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r6.0<1;1,0>:f    {Compacted,F@6}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r40.0<1;0>:f      r109.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r35.0<1;0>:f      r110.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r29.0<1;0>:f      r112.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r11.0<1;1,0>:f   {Compacted,F@5}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r39.0<1;0>:f      r106.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r34.0<1;0>:f      r108.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc3.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r38.0<1;0>:f      r107.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc2.0<1;1,0>:f 
        add (8|M0)               r79.0<1>:f    acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
(~f1.1) goto (8|M0)                          L10984                  L10984                
L6264:
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        add (8|M0)               r3.0<1>:d     r94.0<1;1,0>:d    r75.4<0;1,0>:d   {Compacted}
        add3 (8|M0)              r8.0<1>:d     r94.0<1;0>:d      r75.4<0;0>:d      128:w              
        add3 (8|M0)              r13.0<1>:d    r94.0<1;0>:d      r75.4<0;0>:d      256:w              
(W)     send.ugm (1|M0)          r4       r3      null:0  a0.0        0x2240E500           {ExBSO,A@3,$4} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r9       r8      null:0  a0.0        0x2240E500           {ExBSO,A@2,$5} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r14      r13     null:0  a0.0        0x2240E500           {ExBSO,A@1,$6} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        add3 (8|M0)              r18.0<1>:d    r94.0<1;0>:d      r75.4<0;0>:d      384:w              
        add3 (8|M0)              r23.0<1>:d    r94.0<1;0>:d      r75.4<0;0>:d      512:w              
(W)     send.ugm (1|M0)          r19      r18     null:0  a0.0        0x2240E500           {ExBSO,A@2,$7} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r24      r23     null:0  a0.0        0x2240E500           {ExBSO,A@1,$8} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        add3 (8|M0)              r28.0<1>:d    r94.0<1;0>:d      r75.4<0;0>:d      640:w              
        add3 (8|M0)              r33.0<1>:d    r94.0<1;0>:d      r75.4<0;0>:d      768:w              
(W)     send.ugm (1|M0)          r29      r28     null:0  a0.0        0x2240E500           {ExBSO,A@2,$9} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r34      r33     null:0  a0.0        0x2240E500           {ExBSO,A@1,$10} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        add3 (8|M0)              r3.0<1>:d     r94.0<1;0>:d      r75.4<0;0>:d      896:w               {$4.src}
(W)     mov (1|M0)               f1.1<1>:uw    r74.6<0;1,0>:uw                 
(W)     send.ugm (1|M0)          r38      r3      null:0  a0.0        0x2240E500           {ExBSO,A@2,$11} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        mul (8|M0)               acc0.0<1>:f   r90.0<1;1,0>:f    r7.0<1;1,0>:f    {Compacted,$4.dst}
        mul (8|M0)               acc1.0<1>:f   r87.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted,$5.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r6.0<1;0>:f       r91.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r86.0<1;1,0>:f    r17.0<1;1,0>:f   {Compacted,$6.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r11.0<1;0>:f      r88.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r5.0<1;0>:f       r92.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r16.0<1;0>:f      r97.0<1>:f      
        mul (8|M0)               acc3.0<1>:f   r96.0<1;1,0>:f    r22.0<1;1,0>:f   {Compacted,$7.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r10.0<1;0>:f      r89.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r4.0<1;0>:f       r93.0<1>:f      
        mul (8|M0)               r47.0<1>:f    r101.0<1;1,0>:f   r27.0<1;1,0>:f   {Compacted,$8.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r15.0<1;0>:f      r99.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r21.0<1;0>:f      r100.0<1>:f     
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r9.0<1;0>:f       r98.0<1>:f      
        add (8|M0)               acc0.0<1>:f   r80.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mul (8|M0)               r5.0<1>:f     r105.0<1;1,0>:f   r32.0<1;1,0>:f   {Compacted,$9.dst}
        mad (8|M0)               r4.0<1>:f     r47.0<1;0>:f      r26.0<1;0>:f      r104.0<1>:f      {Compacted,F@6}
        mad (8|M0)               r13.0<1>:f    acc2.0<1;0>:f     r14.0<1;0>:f      r102.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r20.0<1;0>:f      r103.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mul (8|M0)               r10.0<1>:f    r116.0<1;1,0>:f   r37.0<1;1,0>:f   {Compacted,$10.dst}
        mad (8|M0)               r9.0<1>:f     r5.0<1;0>:f       r31.0<1;0>:f      r117.0<1>:f      {Compacted,F@6}
        mad (8|M0)               r7.0<1>:f     r4.0<1;0>:f       r25.0<1;0>:f      r118.0<1>:f      {Compacted,F@6}
        mad (8|M0)               r6.0<1>:f     acc3.0<1;0>:f     r19.0<1;0>:f      r119.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r13.0<1;1,0>:f   {Compacted,F@7}
        mul (8|M0)               acc1.0<1>:f   r111.0<1;1,0>:f   r41.0<1;1,0>:f   {Compacted,$11.dst}
        mad (8|M0)               acc2.0<1>:f   r10.0<1;0>:f      r36.0<1;0>:f      r113.0<1>:f      {Compacted,F@6}
        mad (8|M0)               acc3.0<1>:f   r9.0<1;0>:f       r30.0<1;0>:f      r114.0<1>:f      {Compacted,F@6}
        mad (8|M0)               r11.0<1>:f    r7.0<1;0>:f       r24.0<1;0>:f      r115.0<1>:f      {Compacted,F@6}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r6.0<1;1,0>:f    {Compacted,F@6}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r40.0<1;0>:f      r109.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r35.0<1;0>:f      r110.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r29.0<1;0>:f      r112.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r11.0<1;1,0>:f   {Compacted,F@5}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r39.0<1;0>:f      r106.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r34.0<1;0>:f      r108.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc3.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r38.0<1;0>:f      r107.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc2.0<1;1,0>:f 
        add (8|M0)               r80.0<1>:f    acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
(~f1.1) goto (8|M0)                          L10984                  L10984                
L7064:
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        add (8|M0)               r3.0<1>:d     r94.0<1;1,0>:d    r74.7<0;1,0>:d   {Compacted}
        add3 (8|M0)              r8.0<1>:d     r94.0<1;0>:d      r74.7<0;0>:d      128:w              
        add3 (8|M0)              r13.0<1>:d    r94.0<1;0>:d      r74.7<0;0>:d      256:w              
(W)     send.ugm (1|M0)          r4       r3      null:0  a0.0        0x2240E500           {ExBSO,A@3,$12} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r9       r8      null:0  a0.0        0x2240E500           {ExBSO,A@2,$13} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r14      r13     null:0  a0.0        0x2240E500           {ExBSO,A@1,$14} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        add3 (8|M0)              r18.0<1>:d    r94.0<1;0>:d      r74.7<0;0>:d      384:w              
        add3 (8|M0)              r23.0<1>:d    r94.0<1;0>:d      r74.7<0;0>:d      512:w              
(W)     send.ugm (1|M0)          r19      r18     null:0  a0.0        0x2240E500           {ExBSO,A@2,$15} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r24      r23     null:0  a0.0        0x2240E500           {ExBSO,A@1,$0} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        add3 (8|M0)              r28.0<1>:d    r94.0<1;0>:d      r74.7<0;0>:d      640:w              
        add3 (8|M0)              r33.0<1>:d    r94.0<1;0>:d      r74.7<0;0>:d      768:w              
(W)     send.ugm (1|M0)          r29      r28     null:0  a0.0        0x2240E500           {ExBSO,A@2,$1} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r34      r33     null:0  a0.0        0x2240E500           {ExBSO,A@1,$2} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        add3 (8|M0)              r3.0<1>:d     r94.0<1;0>:d      r74.7<0;0>:d      896:w               {$12.src}
(W)     mov (1|M0)               f1.1<1>:uw    r74.7<0;1,0>:uw                 
(W)     send.ugm (1|M0)          r38      r3      null:0  a0.0        0x2240E500           {ExBSO,A@2,$3} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        mul (8|M0)               acc0.0<1>:f   r90.0<1;1,0>:f    r7.0<1;1,0>:f    {Compacted,$12.dst}
        mul (8|M0)               acc1.0<1>:f   r87.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted,$13.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r6.0<1;0>:f       r91.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r86.0<1;1,0>:f    r17.0<1;1,0>:f   {Compacted,$14.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r11.0<1;0>:f      r88.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r5.0<1;0>:f       r92.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r16.0<1;0>:f      r97.0<1>:f      
        mul (8|M0)               acc3.0<1>:f   r96.0<1;1,0>:f    r22.0<1;1,0>:f   {Compacted,$15.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r10.0<1;0>:f      r89.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r4.0<1;0>:f       r93.0<1>:f      
        mul (8|M0)               r47.0<1>:f    r101.0<1;1,0>:f   r27.0<1;1,0>:f   {Compacted,$0.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r15.0<1;0>:f      r99.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r21.0<1;0>:f      r100.0<1>:f     
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r9.0<1;0>:f       r98.0<1>:f      
        add (8|M0)               acc0.0<1>:f   r81.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mul (8|M0)               r5.0<1>:f     r105.0<1;1,0>:f   r32.0<1;1,0>:f   {Compacted,$1.dst}
        mad (8|M0)               r4.0<1>:f     r47.0<1;0>:f      r26.0<1;0>:f      r104.0<1>:f      {Compacted,F@6}
        mad (8|M0)               r13.0<1>:f    acc2.0<1;0>:f     r14.0<1;0>:f      r102.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r20.0<1;0>:f      r103.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mul (8|M0)               r10.0<1>:f    r116.0<1;1,0>:f   r37.0<1;1,0>:f   {Compacted,$2.dst}
        mad (8|M0)               r9.0<1>:f     r5.0<1;0>:f       r31.0<1;0>:f      r117.0<1>:f      {Compacted,F@6}
        mad (8|M0)               r7.0<1>:f     r4.0<1;0>:f       r25.0<1;0>:f      r118.0<1>:f      {Compacted,F@6}
        mad (8|M0)               r6.0<1>:f     acc3.0<1;0>:f     r19.0<1;0>:f      r119.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r13.0<1;1,0>:f   {Compacted,F@7}
        mul (8|M0)               acc1.0<1>:f   r111.0<1;1,0>:f   r41.0<1;1,0>:f   {Compacted,$3.dst}
        mad (8|M0)               acc2.0<1>:f   r10.0<1;0>:f      r36.0<1;0>:f      r113.0<1>:f      {Compacted,F@6}
        mad (8|M0)               acc3.0<1>:f   r9.0<1;0>:f       r30.0<1;0>:f      r114.0<1>:f      {Compacted,F@6}
        mad (8|M0)               r11.0<1>:f    r7.0<1;0>:f       r24.0<1;0>:f      r115.0<1>:f      {Compacted,F@6}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r6.0<1;1,0>:f    {Compacted,F@6}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r40.0<1;0>:f      r109.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r35.0<1;0>:f      r110.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r29.0<1;0>:f      r112.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r11.0<1;1,0>:f   {Compacted,F@5}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r39.0<1;0>:f      r106.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r34.0<1;0>:f      r108.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc3.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r38.0<1;0>:f      r107.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc2.0<1;1,0>:f 
        add (8|M0)               r81.0<1>:f    acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
(~f1.1) goto (8|M0)                          L10984                  L10984                
L7864:
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        add (8|M0)               r3.0<1>:d     r94.0<1;1,0>:d    r74.6<0;1,0>:d   {Compacted}
        add3 (8|M0)              r8.0<1>:d     r94.0<1;0>:d      r74.6<0;0>:d      128:w              
        add3 (8|M0)              r13.0<1>:d    r94.0<1;0>:d      r74.6<0;0>:d      256:w              
(W)     send.ugm (1|M0)          r4       r3      null:0  a0.0        0x2240E500           {ExBSO,A@3,$4} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r9       r8      null:0  a0.0        0x2240E500           {ExBSO,A@2,$5} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r14      r13     null:0  a0.0        0x2240E500           {ExBSO,A@1,$6} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        add3 (8|M0)              r18.0<1>:d    r94.0<1;0>:d      r74.6<0;0>:d      384:w              
        add3 (8|M0)              r23.0<1>:d    r94.0<1;0>:d      r74.6<0;0>:d      512:w              
(W)     send.ugm (1|M0)          r19      r18     null:0  a0.0        0x2240E500           {ExBSO,A@2,$7} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r24      r23     null:0  a0.0        0x2240E500           {ExBSO,A@1,$8} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        add3 (8|M0)              r28.0<1>:d    r94.0<1;0>:d      r74.6<0;0>:d      640:w              
        add3 (8|M0)              r33.0<1>:d    r94.0<1;0>:d      r74.6<0;0>:d      768:w              
(W)     send.ugm (1|M0)          r29      r28     null:0  a0.0        0x2240E500           {ExBSO,A@2,$9} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r34      r33     null:0  a0.0        0x2240E500           {ExBSO,A@1,$10} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        add3 (8|M0)              r3.0<1>:d     r94.0<1;0>:d      r74.6<0;0>:d      896:w               {$4.src}
(W)     send.ugm (1|M0)          r38      r3      null:0  a0.0        0x2240E500           {ExBSO,A@1,$11} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        mul (8|M0)               acc0.0<1>:f   r90.0<1;1,0>:f    r7.0<1;1,0>:f    {Compacted,$4.dst}
        mul (8|M0)               acc1.0<1>:f   r87.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted,$5.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r6.0<1;0>:f       r91.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r86.0<1;1,0>:f    r17.0<1;1,0>:f   {Compacted,$6.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r11.0<1;0>:f      r88.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r5.0<1;0>:f       r92.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r16.0<1;0>:f      r97.0<1>:f      
        mul (8|M0)               acc3.0<1>:f   r96.0<1;1,0>:f    r22.0<1;1,0>:f   {Compacted,$7.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r10.0<1;0>:f      r89.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r4.0<1;0>:f       r93.0<1>:f      
        mul (8|M0)               r47.0<1>:f    r101.0<1;1,0>:f   r27.0<1;1,0>:f   {Compacted,$8.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r15.0<1;0>:f      r99.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r21.0<1;0>:f      r100.0<1>:f     
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r9.0<1;0>:f       r98.0<1>:f      
        add (8|M0)               acc0.0<1>:f   r82.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mul (8|M0)               r5.0<1>:f     r105.0<1;1,0>:f   r32.0<1;1,0>:f   {Compacted,$9.dst}
        mad (8|M0)               r4.0<1>:f     r47.0<1;0>:f      r26.0<1;0>:f      r104.0<1>:f      {Compacted,F@6}
        mad (8|M0)               r13.0<1>:f    acc2.0<1;0>:f     r14.0<1;0>:f      r102.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r20.0<1;0>:f      r103.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mul (8|M0)               r10.0<1>:f    r116.0<1;1,0>:f   r37.0<1;1,0>:f   {Compacted,$10.dst}
        mad (8|M0)               r9.0<1>:f     r5.0<1;0>:f       r31.0<1;0>:f      r117.0<1>:f      {Compacted,F@6}
        mad (8|M0)               r7.0<1>:f     r4.0<1;0>:f       r25.0<1;0>:f      r118.0<1>:f      {Compacted,F@6}
        mad (8|M0)               r6.0<1>:f     acc3.0<1;0>:f     r19.0<1;0>:f      r119.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r13.0<1;1,0>:f   {Compacted,F@7}
        mul (8|M0)               acc1.0<1>:f   r111.0<1;1,0>:f   r41.0<1;1,0>:f   {Compacted,$11.dst}
        mad (8|M0)               acc2.0<1>:f   r10.0<1;0>:f      r36.0<1;0>:f      r113.0<1>:f      {Compacted,F@6}
        mad (8|M0)               acc3.0<1>:f   r9.0<1;0>:f       r30.0<1;0>:f      r114.0<1>:f      {Compacted,F@6}
        mad (8|M0)               r11.0<1>:f    r7.0<1;0>:f       r24.0<1;0>:f      r115.0<1>:f      {Compacted,F@6}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r6.0<1;1,0>:f    {Compacted,F@6}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r40.0<1;0>:f      r109.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r35.0<1;0>:f      r110.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r29.0<1;0>:f      r112.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r11.0<1;1,0>:f   {Compacted,F@5}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r39.0<1;0>:f      r106.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r34.0<1;0>:f      r108.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc3.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r38.0<1;0>:f      r107.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc2.0<1;1,0>:f 
        add (8|M0)               r82.0<1>:f    acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
(~f1.0) goto (8|M0)                          L10984                  L10984                
L8648:
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        add (8|M0)               r3.0<1>:d     r94.0<1;1,0>:d    r74.5<0;1,0>:d   {Compacted}
        add3 (8|M0)              r8.0<1>:d     r94.0<1;0>:d      r74.5<0;0>:d      128:w              
        add3 (8|M0)              r13.0<1>:d    r94.0<1;0>:d      r74.5<0;0>:d      256:w              
(W)     send.ugm (1|M0)          r4       r3      null:0  a0.0        0x2240E500           {ExBSO,A@3,$12} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r9       r8      null:0  a0.0        0x2240E500           {ExBSO,A@2,$13} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r14      r13     null:0  a0.0        0x2240E500           {ExBSO,A@1,$14} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        add3 (8|M0)              r18.0<1>:d    r94.0<1;0>:d      r74.5<0;0>:d      384:w              
        add3 (8|M0)              r23.0<1>:d    r94.0<1;0>:d      r74.5<0;0>:d      512:w              
(W)     send.ugm (1|M0)          r19      r18     null:0  a0.0        0x2240E500           {ExBSO,A@2,$15} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r24      r23     null:0  a0.0        0x2240E500           {ExBSO,A@1,$0} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        add3 (8|M0)              r28.0<1>:d    r94.0<1;0>:d      r74.5<0;0>:d      640:w              
        add3 (8|M0)              r33.0<1>:d    r94.0<1;0>:d      r74.5<0;0>:d      768:w              
(W)     send.ugm (1|M0)          r29      r28     null:0  a0.0        0x2240E500           {ExBSO,A@2,$1} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r34      r33     null:0  a0.0        0x2240E500           {ExBSO,A@1,$2} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        add3 (8|M0)              r3.0<1>:d     r94.0<1;0>:d      r74.5<0;0>:d      896:w               {$12.src}
(W)     send.ugm (1|M0)          r38      r3      null:0  a0.0        0x2240E500           {ExBSO,A@1,$3} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        mul (8|M0)               acc0.0<1>:f   r90.0<1;1,0>:f    r7.0<1;1,0>:f    {Compacted,$12.dst}
        mul (8|M0)               acc1.0<1>:f   r87.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted,$13.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r6.0<1;0>:f       r91.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r86.0<1;1,0>:f    r17.0<1;1,0>:f   {Compacted,$14.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r11.0<1;0>:f      r88.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r5.0<1;0>:f       r92.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r16.0<1;0>:f      r97.0<1>:f      
        mul (8|M0)               acc3.0<1>:f   r96.0<1;1,0>:f    r22.0<1;1,0>:f   {Compacted,$15.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r10.0<1;0>:f      r89.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r4.0<1;0>:f       r93.0<1>:f      
        mul (8|M0)               r47.0<1>:f    r101.0<1;1,0>:f   r27.0<1;1,0>:f   {Compacted,$0.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r15.0<1;0>:f      r99.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r21.0<1;0>:f      r100.0<1>:f     
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r9.0<1;0>:f       r98.0<1>:f      
        add (8|M0)               acc0.0<1>:f   r83.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mul (8|M0)               r5.0<1>:f     r105.0<1;1,0>:f   r32.0<1;1,0>:f   {Compacted,$1.dst}
        mad (8|M0)               r4.0<1>:f     r47.0<1;0>:f      r26.0<1;0>:f      r104.0<1>:f      {Compacted,F@6}
        mad (8|M0)               r13.0<1>:f    acc2.0<1;0>:f     r14.0<1;0>:f      r102.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r20.0<1;0>:f      r103.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mul (8|M0)               r10.0<1>:f    r116.0<1;1,0>:f   r37.0<1;1,0>:f   {Compacted,$2.dst}
        mad (8|M0)               r9.0<1>:f     r5.0<1;0>:f       r31.0<1;0>:f      r117.0<1>:f      {Compacted,F@6}
        mad (8|M0)               r7.0<1>:f     r4.0<1;0>:f       r25.0<1;0>:f      r118.0<1>:f      {Compacted,F@6}
        mad (8|M0)               r6.0<1>:f     acc3.0<1;0>:f     r19.0<1;0>:f      r119.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r13.0<1;1,0>:f   {Compacted,F@7}
        mul (8|M0)               acc1.0<1>:f   r111.0<1;1,0>:f   r41.0<1;1,0>:f   {Compacted,$3.dst}
        mad (8|M0)               acc2.0<1>:f   r10.0<1;0>:f      r36.0<1;0>:f      r113.0<1>:f      {Compacted,F@6}
        mad (8|M0)               acc3.0<1>:f   r9.0<1;0>:f       r30.0<1;0>:f      r114.0<1>:f      {Compacted,F@6}
        mad (8|M0)               r11.0<1>:f    r7.0<1;0>:f       r24.0<1;0>:f      r115.0<1>:f      {Compacted,F@6}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r6.0<1;1,0>:f    {Compacted,F@6}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r40.0<1;0>:f      r109.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r35.0<1;0>:f      r110.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r29.0<1;0>:f      r112.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r11.0<1;1,0>:f   {Compacted,F@5}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r39.0<1;0>:f      r106.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r34.0<1;0>:f      r108.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc3.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r38.0<1;0>:f      r107.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc2.0<1;1,0>:f 
        add (8|M0)               r83.0<1>:f    acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
(~f0.1) goto (8|M0)                          L10984                  L10984                
L9432:
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        add (8|M0)               r3.0<1>:d     r94.0<1;1,0>:d    r74.4<0;1,0>:d   {Compacted}
        add3 (8|M0)              r8.0<1>:d     r94.0<1;0>:d      r74.4<0;0>:d      128:w              
        add3 (8|M0)              r13.0<1>:d    r94.0<1;0>:d      r74.4<0;0>:d      256:w              
(W)     send.ugm (1|M0)          r4       r3      null:0  a0.0        0x2240E500           {ExBSO,A@3,$4} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r9       r8      null:0  a0.0        0x2240E500           {ExBSO,A@2,$5} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r14      r13     null:0  a0.0        0x2240E500           {ExBSO,A@1,$6} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        add3 (8|M0)              r18.0<1>:d    r94.0<1;0>:d      r74.4<0;0>:d      384:w              
        add3 (8|M0)              r23.0<1>:d    r94.0<1;0>:d      r74.4<0;0>:d      512:w              
(W)     send.ugm (1|M0)          r19      r18     null:0  a0.0        0x2240E500           {ExBSO,A@2,$7} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r24      r23     null:0  a0.0        0x2240E500           {ExBSO,A@1,$8} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        add3 (8|M0)              r28.0<1>:d    r94.0<1;0>:d      r74.4<0;0>:d      640:w              
        add3 (8|M0)              r33.0<1>:d    r94.0<1;0>:d      r74.4<0;0>:d      768:w              
(W)     send.ugm (1|M0)          r29      r28     null:0  a0.0        0x2240E500           {ExBSO,A@2,$9} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r34      r33     null:0  a0.0        0x2240E500           {ExBSO,A@1,$10} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        add3 (8|M0)              r3.0<1>:d     r94.0<1;0>:d      r74.4<0;0>:d      896:w               {$4.src}
(W)     send.ugm (1|M0)          r38      r3      null:0  a0.0        0x2240E500           {ExBSO,A@1,$11} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        mul (8|M0)               acc0.0<1>:f   r90.0<1;1,0>:f    r7.0<1;1,0>:f    {Compacted,$4.dst}
        mul (8|M0)               acc1.0<1>:f   r87.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted,$5.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r6.0<1;0>:f       r91.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r86.0<1;1,0>:f    r17.0<1;1,0>:f   {Compacted,$6.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r11.0<1;0>:f      r88.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r5.0<1;0>:f       r92.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r16.0<1;0>:f      r97.0<1>:f      
        mul (8|M0)               acc3.0<1>:f   r96.0<1;1,0>:f    r22.0<1;1,0>:f   {Compacted,$7.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r10.0<1;0>:f      r89.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r4.0<1;0>:f       r93.0<1>:f      
        mul (8|M0)               r47.0<1>:f    r101.0<1;1,0>:f   r27.0<1;1,0>:f   {Compacted,$8.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r15.0<1;0>:f      r99.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r21.0<1;0>:f      r100.0<1>:f     
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r9.0<1;0>:f       r98.0<1>:f      
        add (8|M0)               acc0.0<1>:f   r84.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mul (8|M0)               r5.0<1>:f     r105.0<1;1,0>:f   r32.0<1;1,0>:f   {Compacted,$9.dst}
        mad (8|M0)               r4.0<1>:f     r47.0<1;0>:f      r26.0<1;0>:f      r104.0<1>:f      {Compacted,F@6}
        mad (8|M0)               r13.0<1>:f    acc2.0<1;0>:f     r14.0<1;0>:f      r102.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r20.0<1;0>:f      r103.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mul (8|M0)               r10.0<1>:f    r116.0<1;1,0>:f   r37.0<1;1,0>:f   {Compacted,$10.dst}
        mad (8|M0)               r9.0<1>:f     r5.0<1;0>:f       r31.0<1;0>:f      r117.0<1>:f      {Compacted,F@6}
        mad (8|M0)               r7.0<1>:f     r4.0<1;0>:f       r25.0<1;0>:f      r118.0<1>:f      {Compacted,F@6}
        mad (8|M0)               r6.0<1>:f     acc3.0<1;0>:f     r19.0<1;0>:f      r119.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r13.0<1;1,0>:f   {Compacted,F@7}
        mul (8|M0)               acc1.0<1>:f   r111.0<1;1,0>:f   r41.0<1;1,0>:f   {Compacted,$11.dst}
        mad (8|M0)               acc2.0<1>:f   r10.0<1;0>:f      r36.0<1;0>:f      r113.0<1>:f      {Compacted,F@6}
        mad (8|M0)               acc3.0<1>:f   r9.0<1;0>:f       r30.0<1;0>:f      r114.0<1>:f      {Compacted,F@6}
        mad (8|M0)               r11.0<1>:f    r7.0<1;0>:f       r24.0<1;0>:f      r115.0<1>:f      {Compacted,F@6}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r6.0<1;1,0>:f    {Compacted,F@6}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r40.0<1;0>:f      r109.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r35.0<1;0>:f      r110.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r29.0<1;0>:f      r112.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r11.0<1;1,0>:f   {Compacted,F@5}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r39.0<1;0>:f      r106.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r34.0<1;0>:f      r108.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc3.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r38.0<1;0>:f      r107.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc2.0<1;1,0>:f 
        add (8|M0)               r84.0<1>:f    acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
(~f0.0) goto (8|M0)                          L10984                  L10984                
L10216:
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        add (8|M0)               r3.0<1>:d     r94.0<1;1,0>:d    r95.4<0;1,0>:d   {Compacted}
        add3 (8|M0)              r8.0<1>:d     r94.0<1;0>:d      r95.4<0;0>:d      128:w              
        add3 (8|M0)              r13.0<1>:d    r94.0<1;0>:d      r95.4<0;0>:d      256:w              
(W)     send.ugm (1|M0)          r4       r3      null:0  a0.0        0x2240E500           {ExBSO,A@3,$12} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r9       r8      null:0  a0.0        0x2240E500           {ExBSO,A@2,$13} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r14      r13     null:0  a0.0        0x2240E500           {ExBSO,A@1,$14} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        add3 (8|M0)              r18.0<1>:d    r94.0<1;0>:d      r95.4<0;0>:d      384:w              
        add3 (8|M0)              r23.0<1>:d    r94.0<1;0>:d      r95.4<0;0>:d      512:w              
(W)     send.ugm (1|M0)          r19      r18     null:0  a0.0        0x2240E500           {ExBSO,A@2,$15} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r24      r23     null:0  a0.0        0x2240E500           {ExBSO,A@1,$0} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        add3 (8|M0)              r28.0<1>:d    r94.0<1;0>:d      r95.4<0;0>:d      640:w              
        add3 (8|M0)              r33.0<1>:d    r94.0<1;0>:d      r95.4<0;0>:d      768:w              
(W)     send.ugm (1|M0)          r29      r28     null:0  a0.0        0x2240E500           {ExBSO,A@2,$1} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r34      r33     null:0  a0.0        0x2240E500           {ExBSO,A@1,$2} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        add3 (8|M0)              r3.0<1>:d     r94.0<1;0>:d      r95.4<0;0>:d      896:w               {$12.src}
(W)     send.ugm (1|M0)          r38      r3      null:0  a0.0        0x2240E500           {ExBSO,A@1,$3} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        mul (8|M0)               acc0.0<1>:f   r90.0<1;1,0>:f    r7.0<1;1,0>:f    {Compacted,$12.dst}
        mul (8|M0)               acc1.0<1>:f   r87.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted,$13.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r6.0<1;0>:f       r91.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r86.0<1;1,0>:f    r17.0<1;1,0>:f   {Compacted,$14.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r11.0<1;0>:f      r88.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r5.0<1;0>:f       r92.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r16.0<1;0>:f      r97.0<1>:f      
        mul (8|M0)               acc3.0<1>:f   r96.0<1;1,0>:f    r22.0<1;1,0>:f   {Compacted,$15.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r10.0<1;0>:f      r89.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r4.0<1;0>:f       r93.0<1>:f      
        mul (8|M0)               r47.0<1>:f    r101.0<1;1,0>:f   r27.0<1;1,0>:f   {Compacted,$0.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r15.0<1;0>:f      r99.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r21.0<1;0>:f      r100.0<1>:f     
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r9.0<1;0>:f       r98.0<1>:f      
        add (8|M0)               acc0.0<1>:f   r85.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mul (8|M0)               r5.0<1>:f     r105.0<1;1,0>:f   r32.0<1;1,0>:f   {Compacted,$1.dst}
        mad (8|M0)               r4.0<1>:f     r47.0<1;0>:f      r26.0<1;0>:f      r104.0<1>:f      {Compacted,F@6}
        mad (8|M0)               r13.0<1>:f    acc2.0<1;0>:f     r14.0<1;0>:f      r102.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r20.0<1;0>:f      r103.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mul (8|M0)               r10.0<1>:f    r116.0<1;1,0>:f   r37.0<1;1,0>:f   {Compacted,$2.dst}
        mad (8|M0)               r9.0<1>:f     r5.0<1;0>:f       r31.0<1;0>:f      r117.0<1>:f      {Compacted,F@6}
        mad (8|M0)               r7.0<1>:f     r4.0<1;0>:f       r25.0<1;0>:f      r118.0<1>:f      {Compacted,F@6}
        mad (8|M0)               r6.0<1>:f     acc3.0<1;0>:f     r19.0<1;0>:f      r119.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r13.0<1;1,0>:f   {Compacted,F@7}
        mul (8|M0)               acc1.0<1>:f   r111.0<1;1,0>:f   r41.0<1;1,0>:f   {Compacted,$3.dst}
        mad (8|M0)               acc2.0<1>:f   r10.0<1;0>:f      r36.0<1;0>:f      r113.0<1>:f      {Compacted,F@6}
        mad (8|M0)               acc3.0<1>:f   r9.0<1;0>:f       r30.0<1;0>:f      r114.0<1>:f      {Compacted,F@6}
        mad (8|M0)               r11.0<1>:f    r7.0<1;0>:f       r24.0<1;0>:f      r115.0<1>:f      {Compacted,F@6}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r6.0<1;1,0>:f    {Compacted,F@6}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r40.0<1;0>:f      r109.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r35.0<1;0>:f      r110.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r29.0<1;0>:f      r112.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r11.0<1;1,0>:f   {Compacted,F@5}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r39.0<1;0>:f      r106.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r34.0<1;0>:f      r108.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc3.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r38.0<1;0>:f      r107.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc2.0<1;1,0>:f 
        add (8|M0)               r85.0<1>:f    acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
L10984:
        join (8|M0)                          L11112                                
L11000:
(W)     add (1|M0)               r95.0<1>:d    r95.0<0;1,0>:d    1:w               {Compacted}
(W)     addc (1|M0)              r2.0<1>:ud    r75.7<0;1,0>:ud   0xB0:ud              {AccWrEn,A@1}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r95.0<0;1,0>:ud   r74.0<0;1,0>:ud  {I@2}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r75.5<1>:ud   r3.0<0;1,0>:ud    r75.5<0;1,0>:ud  {I@1}
(~f1.1) goto (8|M0)                          L11112                  L11112                
L11080:
(W)     mov (1|M0)               r75.7<1>:d    r2.0<0;1,0>:d                   
(W)     jmpi                                 L968                                
L11112:
        join (8|M0)                          L13432                                
L11128:
(W)     shl (1|M0)               r2.5<1>:d     r74.1<0;1,0>:d    2:w              
(W)     add (1|M0)               r4.0<1>:d     r74.1<0;1,0>:d    -r2.2<0;1,0>:d  
(W)     addc (1|M0)              r7.0<1>:ud    r2.5<0;1,0>:ud    r1.4<0;1,0>:ud   {AccWrEn,I@2}
(W)     shr (1|M0)               r2.6<1>:ud    r74.1<0;1,0>:ud   30:w              
(W)     shl (1|M0)               r4.1<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r2.3<0;1,0>:d     0:w              
(W)     add3 (1|M0)              r3.1<1>:ud    r3.0<0;0>:ud      r2.6<0;0>:ud      r1.5<0>:ud       {I@2}
(W)     addc (1|M0)              r3.0<1>:ud    r4.1<0;1,0>:ud    r1.6<0;1,0>:ud   {AccWrEn}
(W)     shr (1|M0)               r5.0<1>:ud    r4.0<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r74.0<1>:ud   r6.0<0;0>:ud      r5.0<0;0>:ud      r1.7<0>:ud       {I@1}
(f0.1)  goto (8|M0)                          L13432                  L13432                
L11312:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r74.1<0;1,0>:ud   r2.2<0;1,0>:ud  
        cmp (8|M0)    (eq)f1.1   null<1>:ud    r73.0<0;1,0>:ud   r73.0<0;1,0>:ud              
(W)     add (1|M0)               r2.5<1>:d     r2.1<0;1,0>:d     -r2.2<0;1,0>:d  
(W&f1.0) sel (1|M0)              r75.6<1>:d    r7.0<0;1,0>:d     r3.0<0;1,0>:d   
(W&f1.0) sel (1|M0)              r75.5<1>:d    r3.1<0;1,0>:d     r74.0<0;1,0>:d   {I@6}
(W)     mov (8|M0)               r3.0<1>:f     0.0:f                               {Compacted,A@1}
        mov (8|M0)               r3.0<1>:f     r78.0<1;1,0>:f                   {Compacted}
(W&f1.0) sel (1|M0)              r75.4<1>:d    r2.2<0;1,0>:d     r2.5<0;1,0>:d   
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {F@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r5.4<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r5.5<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r2.0<1>:f     r5.4<0;1,0>:f     r5.5<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L11568                  L11568                
L11520:
(W)     mov (1|M0)               r4.0<2>:d     r75.6<0;1,0>:d                  
(W)     mov (1|M0)               r4.1<2>:d     r75.5<0;1,0>:d                  
(W)     send.ugm (1|M0)          null     r4      r2:1    0x0            0x02008584           {A@1,$4} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L11568:
        join (8|M0)                          L13432                                
L11584:
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r2.3<0;1,0>:d     1:w              
(f0.0)  goto (8|M0)                          L13432                  L13432                
L11616:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r79.0<1;1,0>:ud                 
        sync.nop                             null                             {Compacted,$4.src}
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.5<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.6<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r8.0<1>:f     r2.5<0;1,0>:f     r2.6<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L11848                  L11848                
L11752:
(W)     shl (1|M0)               r2.5<1>:d     r75.4<0;1,0>:d    2:w               {F@1}
(W)     shr (1|M0)               r2.6<1>:ud    r75.4<0;1,0>:ud   30:w              
(W)     addc (1|M0)              r3.0<1>:ud    r75.6<0;1,0>:ud   r2.5<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r6.1<2>:ud    r4.0<0;0>:ud      r75.5<0;0>:ud     r2.6<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r6      r8:1    0x0            0x02008584           {A@1,$5} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L11848:
        join (8|M0)                          L13432                                
L11864:
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r2.3<0;1,0>:ud    0x2:uw             
(~f1.0) goto (8|M0)                          L13432                  L13432                
L11896:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r80.0<1;1,0>:ud                 
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.5<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.6<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
        sync.nop                             null                             {Compacted,$5.src}
(W)     add (1|M0)               r8.0<1>:f     r2.5<0;1,0>:f     r2.6<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L12112                  L12112                
L12032:
(W)     shl (1|M0)               r2.5<1>:d     r75.4<0;1,0>:d    3:w               {F@1}
(W)     addc (1|M0)              r3.0<1>:ud    r75.6<0;1,0>:ud   r2.5<0;1,0>:ud   {AccWrEn,I@1}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r75.5<0;1,0>:ud  {I@1}
(W)     send.ugm (1|M0)          null     r6      r8:1    0x0            0x02008584           {A@1,$6} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L12112:
        join (8|M0)                          L13432                                
L12128:
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r2.3<0;1,0>:d     3:w              
(f0.1)  goto (8|M0)                          L13432                  L13432                
L12160:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r81.0<1;1,0>:ud                 
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.5<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.6<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
        sync.nop                             null                             {Compacted,$6.src}
(W)     add (1|M0)               r8.0<1>:f     r2.5<0;1,0>:f     r2.6<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L12376                  L12376                
L12296:
(W)     mul (1|M0)               r2.5<1>:d     r75.4<0;1,0>:d    12:w               {F@1}
(W)     addc (1|M0)              r3.0<1>:ud    r75.6<0;1,0>:ud   r2.5<0;1,0>:ud   {AccWrEn,I@1}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r75.5<0;1,0>:ud  {I@1}
(W)     send.ugm (1|M0)          null     r6      r8:1    0x0            0x02008584           {A@1,$7} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L12376:
        join (8|M0)                          L13432                                
L12392:
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r2.3<0;1,0>:ud    0x4:uw             
(~f0.0) goto (8|M0)                          L13432                  L13432                
L12424:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r82.0<1;1,0>:ud                 
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.5<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.6<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
        sync.nop                             null                             {Compacted,$7.src}
(W)     add (1|M0)               r8.0<1>:f     r2.5<0;1,0>:f     r2.6<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L12640                  L12640                
L12560:
(W)     shl (1|M0)               r2.5<1>:d     r75.4<0;1,0>:d    4:w               {F@1}
(W)     addc (1|M0)              r3.0<1>:ud    r75.6<0;1,0>:ud   r2.5<0;1,0>:ud   {AccWrEn,I@1}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r75.5<0;1,0>:ud  {I@1}
(W)     send.ugm (1|M0)          null     r6      r8:1    0x0            0x02008584           {A@1,$8} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L12640:
        join (8|M0)                          L13432                                
L12656:
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r2.3<0;1,0>:d     5:w              
(f1.0)  goto (8|M0)                          L13432                  L13432                
L12688:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r83.0<1;1,0>:ud                 
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.5<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.6<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
        sync.nop                             null                             {Compacted,$8.src}
(W)     add (1|M0)               r8.0<1>:f     r2.5<0;1,0>:f     r2.6<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L12904                  L12904                
L12824:
(W)     mul (1|M0)               r2.5<1>:d     r75.4<0;1,0>:d    20:w               {F@1}
(W)     addc (1|M0)              r3.0<1>:ud    r75.6<0;1,0>:ud   r2.5<0;1,0>:ud   {AccWrEn,I@1}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r75.5<0;1,0>:ud  {I@1}
(W)     send.ugm (1|M0)          null     r6      r8:1    0x0            0x02008584           {A@1,$9} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L12904:
        join (8|M0)                          L13432                                
L12920:
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r2.3<0;1,0>:ud    0x6:uw             
(~f0.1) goto (8|M0)                          L13432                  L13432                
L12952:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r84.0<1;1,0>:ud                 
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.5<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.6<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
        sync.nop                             null                             {Compacted,$9.src}
(W)     add (1|M0)               r8.0<1>:f     r2.5<0;1,0>:f     r2.6<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L13168                  L13168                
L13088:
(W)     mul (1|M0)               r2.5<1>:d     r75.4<0;1,0>:d    24:w               {F@1}
(W)     addc (1|M0)              r3.0<1>:ud    r75.6<0;1,0>:ud   r2.5<0;1,0>:ud   {AccWrEn,I@1}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r75.5<0;1,0>:ud  {I@1}
(W)     send.ugm (1|M0)          null     r6      r8:1    0x0            0x02008584           {A@1,$10} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L13168:
        join (8|M0)                          L13432                                
L13184:
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r2.3<0;1,0>:d     7:w              
(f0.0)  goto (8|M0)                          L13432                  L13432                
L13216:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r85.0<1;1,0>:ud                 
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.5<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.6<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
        sync.nop                             null                             {Compacted,$10.src}
(W)     add (1|M0)               r8.0<1>:f     r2.5<0;1,0>:f     r2.6<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L13432                  L13432                
L13352:
(W)     mul (1|M0)               r2.5<1>:d     r75.4<0;1,0>:d    28:w               {F@1}
(W)     addc (1|M0)              r3.0<1>:ud    r75.6<0;1,0>:ud   r2.5<0;1,0>:ud   {AccWrEn,I@1}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r75.5<0;1,0>:ud  {I@1}
(W)     send.ugm (1|M0)          null     r6      r8:1    0x0            0x02008584           {A@1,$11} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L13432:
        join (8|M0)                          L13448                                
L13448:
(W)     mov (8|M0)               r127.0<1>:f   r73.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L13472:
(W)     mov (16|M0)              null<1>:ud    0x5D8120AC:ud                             
(W)     mov (16|M0)              null<1>:ud    0x8244A268:ud                             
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
