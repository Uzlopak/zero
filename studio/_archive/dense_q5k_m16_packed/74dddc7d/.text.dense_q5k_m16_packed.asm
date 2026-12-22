// Input layout per 32 channels: word 8*c+l holds original channel 4*l+c.
// Scalar SIMD8 block reads restore the same four FP32 operands per lane; no rounding.
// Only the activation load messages differ from dense_q5k_m16; FMA/reduction order is unchanged.
// Scalar stores are already one per hardware SIMD8 thread. Make their lane test
// uniform so the output path needs no lane-zero divergence. Row and token guards remain.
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
(W)     add (1|M0)               r103.5<1>:d   r73.8<0;1,0>:ub   r2.5<0;1,0>:d    {I@1}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r103.5<0;1,0>:ud  r2.1<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L22424                  L22424                
L176:
(W)     shr (1|M0)               r103.4<1>:ud  r2.0<0;1,0>:ud    8:w              
(W)     mov (8|M0)               r105.0<1>:w   0x76543210:v                              
(W)     mul (1|M0)               acc0.0<1>:ud  r103.5<0;1,0>:ud  r103.8<0;1,0>:uw {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r103.5<0;1,0>:ud  r103.4<0;1,0>:ud {AccWrEn}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r103.4<0;1,0>:d   0:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               r2.5<1>:d     r4.0<0;1,0>:d     0xB0:uw              {I@3}
(W)     mul (1|M0)               acc0.0<1>:ud  r3.0<0;1,0>:ud    0xB0:uw              {I@2}
(W)     mach (1|M0)              r6.0<1>:ud    r3.0<0;1,0>:ud    0xB0:ud              {AccWrEn}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r7.0<1>:d     r6.0<0;1,0>:d     r2.5<0;1,0>:d    {Compacted,I@2}
(W)     addc (1|M0)              r5.0<1>:ud    r5.0<0;1,0>:ud    r1.2<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r75.5<1>:ud   r8.0<0;0>:ud      r7.0<0;0>:ud      r1.3<0>:ud       {I@1}
(~f0.0) goto (8|M0)                          L592                  L592                
L384:
        mov (8|M0)               r93.0<1>:ud   0x0:ud                             
        mov (8|M0)               r92.0<1>:ud   0x0:ud                             
        mov (8|M0)               r91.0<1>:ud   0x0:ud                             
        mov (8|M0)               r90.0<1>:ud   0x0:ud                             
        mov (8|M0)               r89.0<1>:ud   0x0:ud                             
        mov (8|M0)               r88.0<1>:ud   0x0:ud                             
        mov (8|M0)               r87.0<1>:ud   0x0:ud                             
        mov (8|M0)               r86.0<1>:ud   0x0:ud                             
        mov (8|M0)               r85.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r84.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r83.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r82.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r81.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r80.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r79.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r78.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L592                  L17992                
L592:
        join (8|M0)                          L17992                                
L608:
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r2.3<0;1,0>:ud    0x1:uw             
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r2.3<0;1,0>:ud    0x2:uw             
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r2.3<0;1,0>:ud    0x3:uw             
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r2.3<0;1,0>:ud    0x4:uw             
(W)     mov (1|M0)               r103.14<1>:uw  f1.1<0;1,0>:uw                  {Compacted}
(W)     mov (1|M0)               r103.15<1>:uw  f1.0<0;1,0>:uw                 
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r2.3<0;1,0>:ud    0x5:uw             
(W)     mov (1|M0)               r105.8<1>:uw  f0.1<0;1,0>:uw                  
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r2.3<0;1,0>:ud    0x6:uw             
(W)     mov (1|M0)               r105.9<1>:uw  f0.0<0;1,0>:uw                  
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r2.3<0;1,0>:ud    0x7:uw             
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r2.3<0;1,0>:ud    0x8:uw             
        shl (8|M0)               r3.0<1>:w     r105.0<1;1,0>:w   2:w              
(W)     mov (1|M0)               r105.10<1>:uw  f1.1<0;1,0>:uw                 
(W)     mov (1|M0)               r105.11<1>:uw  f1.0<0;1,0>:uw                 
(W)     mov (1|M0)               r105.12<1>:uw  f0.1<0;1,0>:uw                 
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r2.3<0;1,0>:ud    0x9:uw             
(W)     mov (1|M0)               r105.13<1>:uw  f0.0<0;1,0>:uw                 
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r2.3<0;1,0>:ud    0xA:uw             
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r2.3<0;1,0>:ud    0xB:uw             
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r2.3<0;1,0>:ud    0xC:uw             
        add (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r3.0<1;1,0>:uw   {Compacted,I@7}
(W)     shl (1|M0)               r75.4<1>:d    r2.0<0;1,0>:d     3:w               {Compacted}
(W)     mul (1|M0)               r75.3<1>:ud   r2.0<0;1,0>:ud    0xC:uw             
(W)     shl (1|M0)               r75.2<1>:d    r2.0<0;1,0>:d     4:w               {Compacted}
(W)     mul (1|M0)               r75.1<1>:ud   r2.0<0;1,0>:ud    0x14:uw             
(W)     mul (1|M0)               r75.0<1>:ud   r2.0<0;1,0>:ud    0x18:uw             
(W)     mul (1|M0)               r74.7<1>:ud   r2.0<0;1,0>:ud    0x1C:uw             
(W)     shl (1|M0)               r74.6<1>:d    r2.0<0;1,0>:d     5:w               {Compacted}
(W)     mul (1|M0)               r74.5<1>:ud   r2.0<0;1,0>:ud    0x24:uw             
(W)     mul (1|M0)               r74.4<1>:ud   r2.0<0;1,0>:ud    0x28:uw             
(W)     mul (1|M0)               r74.3<1>:ud   r2.0<0;1,0>:ud    0x2C:uw             
(W)     mul (1|M0)               r74.2<1>:ud   r2.0<0;1,0>:ud    0x30:uw             
(W)     mul (1|M0)               r74.1<1>:ud   r2.0<0;1,0>:ud    0x34:uw             
(W)     mul (1|M0)               r74.0<1>:ud   r2.0<0;1,0>:ud    0x38:uw             
(W)     mul (1|M0)               r103.3<1>:ud  r2.0<0;1,0>:ud    0x3C:uw             
(W)     mov (1|M0)               r103.2<1>:d   16:w                              
(W)     mov (1|M0)               r103.6<1>:d   48:w                              
(W)     mov (1|M0)               r103.1<1>:d   15:w                              
        mov (8|M0)               r93.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r92.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r91.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r90.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r89.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r88.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r87.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r86.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r85.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r84.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r83.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r82.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r81.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r80.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r79.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r78.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r103.0<1>:d   0:w                              
(W)     mov (1|M0)               r75.7<1>:d    r5.0<0;1,0>:d                   
        shl (8|M0)               r77.0<1>:d    r3.0<1;1,0>:uw    2:w              
(W)     mov (1|M0)               r105.14<1>:uw  f1.1<0;1,0>:uw                  {Compacted}
(W)     mov (1|M0)               r105.15<1>:uw  f1.0<0;1,0>:uw                 
(W)     mov (1|M0)               r106.0<1>:uw  f0.1<0;1,0>:uw                   {Compacted}
        shl (8|M0)               r76.0<1>:d    acc0.0<1;1,0>:d   2:w              
(W)     mov (1|M0)               r106.1<1>:uw  f0.0<0;1,0>:uw                   {Compacted}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r2.3<0;1,0>:ud    0xD:uw             
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r2.3<0;1,0>:ud    0xE:uw             
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r2.3<0;1,0>:ud    0xF:uw             
L1472:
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
(W)     shl (1|M0)               r75.6<1>:d    r103.0<0;1,0>:d   10:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        add (8|M0)               r102.0<1>:d   r77.0<1;1,0>:d    r75.6<0;1,0>:d   {Compacted,I@2}
        add3 (8|M0)              r3.0<1>:d     r77.0<1;0>:d      r75.6<0;0>:d      128:w              
        add3 (8|M0)              r4.0<1>:d     r77.0<1;0>:d      r75.6<0;0>:d      256:w              
(W)     send.ugm (1|M0)          r16      r102    null:0  a0.0        0x2240E500           {ExBSO,A@3,$4} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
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
(W)     mov (1|M0)               f1.1<1>:uw    r103.14<0;1,0>:uw               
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
        bfn.0xF8 (8|M0)          r6.0<1>:ud    acc0.0<1;0>:ud    r103.2<0;0>:ud    r6.0<1>:ud       // s0&s1|s2
        and (8|M0)               r49.0<1>:d    r9.0<1;1,0>:d     252645135:d              
        mov (8|M0)               r53.0<1>:ud   r48.1<4;1,0>:ub                 
(W)     shr (1|M0)               r4.7<1>:ud    r14.1<0;1,0>:ud   24:w              
        shr (8|M0)               acc0.0<1>:ud  r15.0<1;1,0>:ud   4:w              
        shr (8|M0)               r55.0<1>:ud   r15.0<1;1,0>:ud   13:w              
        mov (8|M0)               r56.0<1>:ud   r5.2<4;1,0>:ub                  
        shr (8|M0)               r57.0<1>:ud   r15.0<1;1,0>:ud   22:w              
(W)     and (1|M0)               r4.5<1>:d     r12.4<0;1,0>:d    63:w              
(W)     and (1|M0)               r4.6<1>:d     r12.5<0;1,0>:d    63:w              
        bfn.0xF8 (8|M0)          r50.0<1>:ud   acc2.0<1;0>:ud    r103.2<0;0>:ud    r50.0<1>:ud      // s0&s1|s2
        bfn.0xF8 (8|M0)          r51.0<1>:ud   r13.0<1;0>:ud     r103.2<0;0>:ud    r51.0<1>:ud      // s0&s1|s2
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
        bfn.0xF8 (8|M0)          r53.0<1>:ud   acc0.0<1;0>:ud    r103.2<0;0>:ud    r53.0<1>:ud      // s0&s1|s2
        bfn.0xF8 (8|M0)          r56.0<1>:ud   r55.0<1;0>:ud     r103.2<0;0>:ud    r56.0<1>:ud      // s0&s1|s2
        shl (8|M0)               r13.0<1>:d    r15.0<1;1,0>:d    4:w               {Compacted}
        mov (8|M0)               r59.0<1>:f    r50.0<1;1,0>:ud                  {Compacted}
        mov (8|M0)               r62.0<1>:f    r51.0<1;1,0>:ud                  {Compacted}
(W)     shr (1|M0)               r12.2<1>:ud   r14.1<0;1,0>:ud   10:w              
(W)     shr (1|M0)               r12.3<1>:ud   r14.2<0;1,0>:ud   10:w              
        mad (8|M0)               r98.0<1>:f    r4.1<0;0>:f       r54.0<1;0>:f      r4.0<0>:f        {Compacted}
        bfn.0xF8 (8|M0)          r7.0<1>:ud    r57.0<1;0>:ud     r103.2<0;0>:ud    r7.0<1>:ud       // s0&s1|s2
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
        bfn.0xF8 (8|M0)          r61.0<1>:ud   r60.0<1;0>:ud     r103.2<0;0>:ud    r61.0<1>:ud      // s0&s1|s2
        bfn.0xF8 (8|M0)          r64.0<1>:ud   acc2.0<1;0>:ud    r103.2<0;0>:ud    r64.0<1>:ud      // s0&s1|s2
        mov (8|M0)               r66.0<1>:f    r56.0<1;1,0>:ud                  {Compacted}
        bfn.0xF8 (8|M0)          r58.0<1>:ud   r13.0<1;0>:ud     r103.2<0;0>:ud    r58.0<1>:ud      // s0&s1|s2
        mad (8|M0)               r99.0<1>:f    r4.1<0;0>:f       r59.0<1;0>:f      r4.0<0>:f        {Compacted}
        mov (8|M0)               r54.0<1>:f    r53.0<1;1,0>:ud                  {Compacted}
        sync.nop                             null                             {Compacted,$4.dst}
        mul (8|M0)               r55.0<1>:f    r98.0<1;1,0>:f    r19.0<1;1,0>:f   {Compacted,F@7}
        shl (8|M0)               r57.0<1>:d    r15.0<1;1,0>:d    3:w               {Compacted}
        mad (8|M0)               r95.0<1>:f    r3.1<0;0>:f       r62.0<1;0>:f      r3.0<0>:f        {Compacted,F@7}
(W)     shr (1|M0)               r4.6<1>:ud    r14.3<0;1,0>:ud   8:w               {F@6}
(W)     and (1|M0)               r4.7<1>:d     r12.2<0;1,0>:d    48:w              
(W)     mul (1|M0)               r2.5<1>:f     r4.2<0;1,0>:f     r3.2<0;1,0>:f   
(W)     mul (1|M0)               r2.6<1>:f     r12.1<0;1,0>:f    -r3.3<0;1,0>:f  
(W)     mov (1|M0)               r4.3<1>:f     r3.5<0;1,0>:ud                  
(W)     bfn.0xF8 (1|M0)          r4.4<1>:ud    r14.3<0;0>:ud     r103.1<0;0>:ud    r3.6<0>:ud       // s0&s1|s2
(W)     mov (1|M0)               r2.7<1>:f     r3.4<0;1,0>:ud                  
(W)     bfn.0xF8 (1|M0)          r4.5<1>:ud    r3.7<0;0>:ud      r103.1<0;0>:ud    r12.0<0>:ud      // s0&s1|s2
        bfn.0xF8 (8|M0)          r50.0<1>:ud   acc0.0<1;0>:ud    r103.2<0;0>:ud    r50.0<1>:ud      // s0&s1|s2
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
        bfn.0xF8 (8|M0)          r68.0<1>:ud   r67.0<1;0>:ud     r103.2<0;0>:ud    r68.0<1>:ud      // s0&s1|s2
        mov (8|M0)               r63.0<1>:f    r61.0<1;1,0>:ud                  {Compacted}
        mad (8|M0)               r96.0<1>:f    r3.1<0;0>:f       r66.0<1;0>:f      r3.0<0>:f        {Compacted}
        mad (8|M0)               r100.0<1>:f   r4.1<0;0>:f       r54.0<1;0>:f      r4.0<0>:f        {Compacted}
        mad (8|M0)               r62.0<1>:f    r55.0<1;0>:f      r18.0<1;0>:f      r99.0<1>:f       {Compacted}
        bfn.0xF8 (8|M0)          r65.0<1>:ud   r57.0<1;0>:ud     r103.2<0;0>:ud    r65.0<1>:ud      // s0&s1|s2
        mul (8|M0)               r69.0<1>:f    r95.0<1;1,0>:f    r23.0<1;1,0>:f   {Compacted,$5.dst}
(W)     shr (1|M0)               r12.2<1>:ud   r14.3<0;1,0>:ud   20:w              
(W)     mul (1|M0)               r3.3<1>:f     r12.1<0;1,0>:f    -r4.3<0;1,0>:f  
(W)     bfn.0xF8 (1|M0)          r3.6<1>:ud    r4.6<0;0>:ud      r103.1<0;0>:ud    r4.7<0>:ud       // s0&s1|s2
(W)     mov (1|M0)               r3.4<1>:f     r4.4<0;1,0>:ud                  
(W)     mul (1|M0)               r3.2<1>:f     r4.2<0;1,0>:f     r2.7<0;1,0>:f   
        mov (8|M0)               r48.0<1>:f    r58.0<1;1,0>:ud                  {Compacted}
(W)     mov (1|M0)               r3.5<1>:f     r4.5<0;1,0>:ud                  
        mov (8|M0)               r51.0<1>:f    r64.0<1;1,0>:ud                  {Compacted}
        bfn.0xF8 (8|M0)          r56.0<1>:ud   acc0.0<1;0>:ud    r103.2<0;0>:ud    r56.0<1>:ud      // s0&s1|s2
        mad (8|M0)               r94.0<1>:f    r2.6<0;0>:f       r13.0<1;0>:f      r2.5<0>:f       
        bfn.0xF8 (8|M0)          r59.0<1>:ud   acc2.0<1;0>:ud    r103.2<0;0>:ud    r59.0<1>:ud      // s0&s1|s2
(W)     bfn.0xF8 (1|M0)          r3.7<1>:ud    r7.0<0;0>:ud      r103.1<0;0>:ud    r7.1<0>:ud       // s0&s1|s2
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
        bfn.0xF8 (8|M0)          r71.0<1>:ud   r70.0<1;0>:ud     r103.2<0;0>:ud    r71.0<1>:ud      // s0&s1|s2
(W)     and (1|M0)               r14.4<1>:d    r12.4<0;1,0>:d    48:w              
        mov (8|M0)               r67.0<1>:f    r68.0<1;1,0>:ud                  {Compacted}
        mad (8|M0)               r97.0<1>:f    r3.1<0;0>:f       r63.0<1;0>:f      r3.0<0>:f        {Compacted}
        mad (8|M0)               r66.0<1>:f    r69.0<1;0>:f      r22.0<1;0>:f      r96.0<1>:f       {Compacted}
(W)     shr (1|M0)               r4.7<1>:ud    r14.3<0;1,0>:ud   24:w              
(W)     mov (1|M0)               r4.3<1>:f     r3.6<0;1,0>:ud                  
        mad (8|M0)               r101.0<1>:f   r4.1<0;0>:f       r48.0<1;0>:f      r4.0<0>:f        {Compacted}
        mov (8|M0)               r64.0<1>:f    r65.0<1;1,0>:ud                  {Compacted}
        mad (8|M0)               r104.0<1>:f   r2.6<0;0>:f       r51.0<1;0>:f      r2.5<0>:f       
        mad (8|M0)               r53.0<1>:f    r62.0<1;0>:f      r17.0<1;0>:f      r100.0<1>:f      {Compacted}
        mul (8|M0)               r72.0<1>:f    r94.0<1;1,0>:f    r27.0<1;1,0>:f   {Compacted,$6.dst}
        mov (8|M0)               r9.0<1>:f     r59.0<1;1,0>:ud                  {Compacted}
(W)     mov (1|M0)               r4.4<1>:f     r3.7<0;1,0>:ud                  
        shl (8|M0)               r7.0<1>:d     r15.0<1;1,0>:d    1:w               {Compacted}
(W)     bfn.0xF8 (1|M0)          r4.6<1>:ud    r12.2<0;0>:ud     r103.1<0;0>:ud    r12.3<0>:ud      // s0&s1|s2
        bfn.0xF8 (8|M0)          r61.0<1>:ud   acc0.0<1;0>:ud    r103.2<0;0>:ud    r61.0<1>:ud      // s0&s1|s2
(W)     bfn.0xF8 (1|M0)          r4.5<1>:ud    r2.7<0;0>:ud      r103.1<0;0>:ud    r12.0<0>:ud      // s0&s1|s2
        bfn.0xF8 (8|M0)          r54.0<1>:ud   acc2.0<1;0>:ud    r103.2<0;0>:ud    r54.0<1>:ud      // s0&s1|s2
        mov (8|M0)               r11.0<1>:ud   r52.1<4;1,0>:ub                 
        bfn.0xF8 (8|M0)          r49.0<1>:ud   r13.0<1;0>:ud     r103.2<0;0>:ud    r49.0<1>:ud      // s0&s1|s2
        shr (8|M0)               r6.0<1>:ud    r15.0<1;1,0>:ud   26:w              
        mad (8|M0)               r70.0<1>:f    r3.3<0;0>:f       r55.0<1;0>:f      r3.2<0>:f        {Compacted,I@7}
        mov (8|M0)               r48.0<1>:f    r56.0<1;1,0>:ud                  {Compacted}
(W)     mul (1|M0)               r4.0<1>:f     r4.2<0;1,0>:f     r3.4<0;1,0>:f   
(W)     mul (1|M0)               r4.1<1>:f     r12.1<0;1,0>:f    -r3.5<0;1,0>:f  
        shr (8|M0)               acc2.0<1>:ud  r15.0<1;1,0>:ud   17:w              
        mov (8|M0)               r62.0<1>:ud   r60.2<4;1,0>:ub                  {F@7}
        and (8|M0)               r57.0<1>:d    r50.0<1;1,0>:d    252645135:d              
        mov (8|M0)               r55.0<1>:ud   r5.3<4;1,0>:ub                   {F@4}
(W)     shr (1|M0)               r56.0<1>:ud   r14.2<0;1,0>:ud   26:w               {F@3}
        mov (8|M0)               r18.0<1>:ud   r60.1<4;1,0>:ub                 
        mov (8|M0)               r69.0<1>:ud   r52.0<4;1,0>:ub                 
        mad (8|M0)               r64.0<1>:f    r3.1<0;0>:f       r64.0<1;0>:f      r3.0<0>:f        {Compacted}
        shr (8|M0)               r17.0<1>:ud   r15.0<1;1,0>:ud   9:w              
        mov (8|M0)               r59.0<1>:f    r71.0<1;1,0>:ud                  {Compacted}
        mad (8|M0)               r63.0<1>:f    r72.0<1;0>:f      r26.0<1;0>:f      r104.0<1>:f      {Compacted}
        bfn.0xF8 (8|M0)          r8.0<1>:ud    r7.0<1;0>:ud      r103.2<0;0>:ud    r8.0<1>:ud       // s0&s1|s2
(W)     mul (1|M0)               r2.7<1>:f     r4.2<0;1,0>:f     r4.3<0;1,0>:f   
        mad (8|M0)               acc0.0<1>:f   r66.0<1;0>:f      r21.0<1;0>:f      r97.0<1>:f       {Compacted}
        mov (8|M0)               r65.0<1>:f    r54.0<1;1,0>:ud                  {Compacted}
        mad (8|M0)               acc1.0<1>:f   r53.0<1;0>:f      r16.0<1;0>:f      r101.0<1>:f      {Compacted}
        bfn.0xF8 (8|M0)          r11.0<1>:ud   r10.0<1;0>:ud     r103.2<0;0>:ud    r11.0<1>:ud      // s0&s1|s2
        mov (8|M0)               r19.0<1>:f    r49.0<1;1,0>:ud                  {Compacted}
        mul (8|M0)               r68.0<1>:f    r70.0<1;1,0>:f    r31.0<1;1,0>:f   {Compacted,$7.dst}
(W)     mov (1|M0)               r3.4<1>:f     r4.6<0;1,0>:ud                  
(W)     bfn.0xF8 (1|M0)          r3.5<1>:ud    r4.7<0;0>:ud      r103.1<0;0>:ud    r14.4<0>:ud      {F@7} // s0&s1|s2
        bfn.0xF8 (8|M0)          r62.0<1>:ud   acc2.0<1;0>:ud    r103.2<0;0>:ud    r62.0<1>:ud      {I@7} // s0&s1|s2
        bfn.0xF8 (8|M0)          r55.0<1>:ud   r6.0<1;0>:ud      r103.2<0;0>:ud    r55.0<1>:ud      {I@7} // s0&s1|s2
(W)     bfn.0xEA (1|M0)          r3.6<1>:ud    r14.5<0;0>:ud     r56.0<0;0>:ud     r103.6<0>:ud     {I@7} // s0|s1&s2
(W)     mul (1|M0)               r3.0<1>:f     r12.1<0;1,0>:f    -r4.4<0;1,0>:f  
(W)     mov (1|M0)               r3.1<1>:f     r4.5<0;1,0>:ud                  
        shr (8|M0)               acc2.0<1>:ud  r15.0<1;1,0>:ud   18:w              
        mad (8|M0)               r66.0<1>:f    r2.6<0;0>:f       r67.0<1;0>:f      r2.5<0>:f       
        mov (8|M0)               r16.0<1>:f    r61.0<1;1,0>:ud                  {Compacted}
        shr (8|M0)               r10.0<1>:ud   r15.0<1;1,0>:ud   27:w              
        mad (8|M0)               r67.0<1>:f    r3.3<0;0>:f       r9.0<1;0>:f       r3.2<0>:f        {Compacted}
        mad (8|M0)               r61.0<1>:f    r4.1<0;0>:f       r48.0<1;0>:f      r4.0<0>:f        {Compacted}
        mov (8|M0)               r9.0<1>:ud    r5.2<4;1,0>:ub                   {F@2}
        mov (8|M0)               r48.0<1>:ud   r57.3<4;1,0>:ub                  {F@1}
        bfn.0xF8 (8|M0)          r69.0<1>:ud   r15.0<1;0>:ud     r103.2<0;0>:ud    r69.0<1>:ud      // s0&s1|s2
        bfn.0xF8 (8|M0)          r18.0<1>:ud   r17.0<1;0>:ud     r103.2<0;0>:ud    r18.0<1>:ud      // s0&s1|s2
        mad (8|M0)               r59.0<1>:f    r2.6<0;0>:f       r59.0<1;0>:f      r2.5<0>:f       
        mov (8|M0)               r52.0<1>:f    r8.0<1;1,0>:ud                   {Compacted}
        mov (8|M0)               r21.0<1>:ud   r5.1<4;1,0>:ub                  
        mad (8|M0)               r50.0<1>:f    acc0.0<1;0>:f     r20.0<1;0>:f      r64.0<1>:f      
        shr (8|M0)               r54.0<1>:ud   r15.0<1;1,0>:ud   1:w              
        add (8|M0)               acc1.0<1>:f   r78.0<1;1,0>:f    acc1.0<1;1,0>:f 
        mov (8|M0)               r53.0<1>:f    r11.0<1;1,0>:ud                  {Compacted}
(W)     mov (1|M0)               r4.3<1>:f     r3.5<0;1,0>:ud                  
        mov (8|M0)               r22.0<1>:f    r55.0<1;1,0>:ud                  {Compacted,I@7}
(W)     mov (1|M0)               r4.4<1>:f     r3.6<0;1,0>:ud                   {I@7}
        mad (8|M0)               acc0.0<1>:f   r63.0<1;0>:f      r25.0<1;0>:f      r66.0<1>:f       {Compacted}
        mad (8|M0)               r6.0<1>:f     r68.0<1;0>:f      r30.0<1;0>:f      r67.0<1>:f       {Compacted}
        mul (8|M0)               r14.0<1>:f    r61.0<1;1,0>:f    r35.0<1;1,0>:f   {Compacted,$8.dst}
        bfn.0xF8 (8|M0)          r9.0<1>:ud    acc2.0<1;0>:ud    r103.2<0;0>:ud    r9.0<1>:ud       {I@6} // s0&s1|s2
        bfn.0xF8 (8|M0)          r48.0<1>:ud   r10.0<1;0>:ud     r103.2<0;0>:ud    r48.0<1>:ud      {I@6} // s0&s1|s2
(W)     mul (1|M0)               r2.5<1>:f     r4.2<0;1,0>:f     r3.1<0;1,0>:f   
(W)     mul (1|M0)               r2.6<1>:f     r12.1<0;1,0>:f    -r3.4<0;1,0>:f  
        shr (8|M0)               acc2.0<1>:ud  r15.0<1;1,0>:ud   10:w              
        mov (8|M0)               r20.0<1>:f    r62.0<1;1,0>:ud                  {Compacted}
        mov (8|M0)               r13.0<1>:ud   r60.0<4;1,0>:ub                 
        shr (8|M0)               r11.0<1>:ud   r15.0<1;1,0>:ud   19:w               {F@7}
        mad (8|M0)               r63.0<1>:f    r3.3<0;0>:f       r65.0<1;0>:f      r3.2<0>:f        {Compacted}
        mad (8|M0)               r60.0<1>:f    r3.0<0;0>:f       r19.0<1;0>:f      r2.7<0>:f        {Compacted,I@2}
        mad (8|M0)               r65.0<1>:f    r4.1<0;0>:f       r16.0<1;0>:f      r4.0<0>:f        {Compacted}
        mov (8|M0)               r16.0<1>:ud   r57.2<4;1,0>:ub                  {F@1}
        mov (8|M0)               r23.0<1>:f    r69.0<1;1,0>:ud                  {Compacted}
        mov (8|M0)               r56.0<1>:f    r18.0<1;1,0>:ud                  {Compacted}
        shr (8|M0)               r58.0<1>:ud   r15.0<1;1,0>:ud   2:w              
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r50.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r25.0<1>:ud   r57.1<4;1,0>:ub                 
(W)     mul (1|M0)               r3.1<1>:f     r4.2<0;1,0>:f     r4.3<0;1,0>:f   
        bfn.0xF8 (8|M0)          r21.0<1>:ud   acc2.0<1;0>:ud    r103.2<0;0>:ud    r21.0<1>:ud      // s0&s1|s2
        bfn.0xF8 (8|M0)          r13.0<1>:ud   r54.0<1;0>:ud     r103.2<0;0>:ud    r13.0<1>:ud      // s0&s1|s2
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r24.0<1;0>:f      r59.0<1>:f      
        mad (8|M0)               r7.0<1>:f     r6.0<1;0>:f       r29.0<1;0>:f      r63.0<1>:f       {Compacted}
        mul (8|M0)               r10.0<1>:f    r60.0<1;1,0>:f    r39.0<1;1,0>:f   {Compacted,$9.dst}
        mad (8|M0)               acc2.0<1>:f   r14.0<1;0>:f      r34.0<1;0>:f      r65.0<1>:f       {Compacted,I@2}
        bfn.0xF8 (8|M0)          r16.0<1>:ud   r11.0<1;0>:ud     r103.2<0;0>:ud    r16.0<1>:ud      // s0&s1|s2
        mad (8|M0)               r50.0<1>:f    r3.3<0;0>:f       r52.0<1;0>:f      r3.2<0>:f        {Compacted}
        mov (8|M0)               r49.0<1>:ud   r5.0<4;1,0>:ub                  
        mad (8|M0)               r51.0<1>:f    r4.1<0;0>:f       r53.0<1;0>:f      r4.0<0>:f        {Compacted}
        mov (8|M0)               r24.0<1>:f    r9.0<1;1,0>:ud                   {Compacted}
        shr (8|M0)               r6.0<1>:ud    r15.0<1;1,0>:ud   11:w               {F@6}
        mov (8|M0)               r14.0<1>:f    r48.0<1;1,0>:ud                  {Compacted}
        mad (8|M0)               r52.0<1>:f    r2.6<0;0>:f       r22.0<1;0>:f      r2.5<0>:f       
(W)     mul (1|M0)               r3.2<1>:f     r12.1<0;1,0>:f    -r4.4<0;1,0>:f  
        mad (8|M0)               r53.0<1>:f    r3.0<0;0>:f       r20.0<1;0>:f      r2.7<0>:f        {Compacted}
        mad (8|M0)               r54.0<1>:f    r3.0<0;0>:f       r56.0<1;0>:f      r2.7<0>:f        {Compacted,I@4}
        mov (8|M0)               r8.0<1>:f     r13.0<1;1,0>:ud                  {Compacted}
        add (8|M0)               r18.0<1>:f    acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mov (8|M0)               r11.0<1>:f    r21.0<1;1,0>:ud                  {Compacted,I@3}
        bfn.0xF8 (8|M0)          r49.0<1>:ud   r58.0<1;0>:ud     r103.2<0;0>:ud    r49.0<1>:ud      {I@2} // s0&s1|s2
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r33.0<1;0>:f      r51.0<1>:f       {F@7}
        mad (8|M0)               r48.0<1>:f    r4.1<0;0>:f       r23.0<1;0>:f      r4.0<0>:f        {Compacted}
        bfn.0xF8 (8|M0)          r25.0<1>:ud   r6.0<1;0>:ud      r103.2<0;0>:ud    r25.0<1>:ud      {I@2} // s0&s1|s2
        sync.nop                             null                             {Compacted,$10.dst}
        mul (8|M0)               r22.0<1>:f    r52.0<1;1,0>:f    r43.0<1;1,0>:f   {Compacted,F@7}
        shr (8|M0)               r12.0<1>:ud   r15.0<1;1,0>:ud   3:w               {F@7}
        mad (8|M0)               acc3.0<1>:f   r7.0<1;0>:f       r28.0<1;0>:f      r50.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r10.0<1;0>:f      r38.0<1;0>:f      r53.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r56.0<1>:f    r3.2<0;0>:f       r14.0<1;0>:f      r3.1<0>:f        {Compacted}
        mov (8|M0)               r17.0<1>:ud   r57.0<4;1,0>:ub                 
        mad (8|M0)               r55.0<1>:f    r2.6<0;0>:f       r24.0<1;0>:f      r2.5<0>:f       
        mov (8|M0)               r4.0<1>:f     r16.0<1;1,0>:ud                  {Compacted}
        mad (8|M0)               r58.0<1>:f    r2.6<0;0>:f       r11.0<1;0>:f      r2.5<0>:f        {A@4}
        mov (8|M0)               r19.0<1>:f    r49.0<1;1,0>:ud                  {Compacted}
        mad (8|M0)               r13.0<1>:f    acc1.0<1;0>:f     r32.0<1;0>:f      r48.0<1>:f       {F@7}
        mov (8|M0)               r15.0<1>:f    r25.0<1;1,0>:ud                  {Compacted,A@2}
        add (8|M0)               acc3.0<1>:f   r18.0<1;1,0>:f    acc3.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r37.0<1;0>:f      r54.0<1>:f      
        mad (8|M0)               r57.0<1>:f    r3.0<0;0>:f       r8.0<1;0>:f       r2.7<0>:f        {Compacted,I@1}
        sync.nop                             null                             {Compacted,$11.dst}
        mul (8|M0)               acc2.0<1>:f   r56.0<1;1,0>:f    r47.0<1;1,0>:f   {Compacted,F@7}
        bfn.0xF8 (8|M0)          r17.0<1>:ud   r12.0<1;0>:ud     r103.2<0;0>:ud    r17.0<1>:ud      // s0&s1|s2
        mad (8|M0)               acc1.0<1>:f   r22.0<1;0>:f      r42.0<1;0>:f      r55.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r49.0<1>:f    r3.2<0;0>:f       r4.0<1;0>:f       r3.1<0>:f        {Compacted,F@7}
        mad (8|M0)               r69.0<1>:f    r2.6<0;0>:f       r19.0<1;0>:f      r2.5<0>:f        {F@7}
        mad (8|M0)               r62.0<1>:f    r3.2<0;0>:f       r15.0<1;0>:f      r3.1<0>:f        {Compacted,F@7}
        add (8|M0)               acc3.0<1>:f   acc3.0<1;1,0>:f   r13.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r36.0<1;0>:f      r57.0<1>:f       {F@7}
        mov (8|M0)               r8.0<1>:f     r17.0<1;1,0>:ud                  {Compacted,I@1}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r41.0<1;0>:f      r58.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r46.0<1;0>:f      r49.0<1>:f       {F@7}
        add (8|M0)               acc0.0<1>:f   acc3.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               r68.0<1>:f    r3.2<0;0>:f       r8.0<1;0>:f       r3.1<0>:f        {Compacted,F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r40.0<1;0>:f      r69.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r45.0<1;0>:f      r62.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r44.0<1;0>:f      r68.0<1>:f       {F@4}
        add (8|M0)               r78.0<1>:f    acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
(~f1.1) goto (8|M0)                          L17864                  L17864                
L5944:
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
(W)     mov (1|M0)               f1.1<1>:uw    r103.15<0;1,0>:uw               
(W)     send.ugm (1|M0)          r38      r3      null:0  a0.0        0x2240E500           {ExBSO,A@2,$3} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        mul (8|M0)               acc0.0<1>:f   r98.0<1;1,0>:f    r7.0<1;1,0>:f    {Compacted,$12.dst}
        mul (8|M0)               acc1.0<1>:f   r95.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted,$13.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r6.0<1;0>:f       r99.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r94.0<1;1,0>:f    r17.0<1;1,0>:f   {Compacted,$14.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r11.0<1;0>:f      r96.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r5.0<1;0>:f       r100.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r16.0<1;0>:f      r104.0<1>:f     
        mul (8|M0)               acc3.0<1>:f   r70.0<1;1,0>:f    r22.0<1;1,0>:f   {Compacted,$15.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r10.0<1;0>:f      r97.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r4.0<1;0>:f       r101.0<1>:f     
        mul (8|M0)               r47.0<1>:f    r61.0<1;1,0>:f    r27.0<1;1,0>:f   {Compacted,$0.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r15.0<1;0>:f      r66.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r21.0<1;0>:f      r67.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r9.0<1;0>:f       r64.0<1>:f      
        add (8|M0)               acc0.0<1>:f   r79.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mul (8|M0)               r5.0<1>:f     r60.0<1;1,0>:f    r32.0<1;1,0>:f   {Compacted,$1.dst}
        mad (8|M0)               r4.0<1>:f     r47.0<1;0>:f      r26.0<1;0>:f      r65.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r13.0<1>:f    acc2.0<1;0>:f     r14.0<1;0>:f      r59.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r20.0<1;0>:f      r63.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mul (8|M0)               r10.0<1>:f    r52.0<1;1,0>:f    r37.0<1;1,0>:f   {Compacted,$2.dst}
        mad (8|M0)               r9.0<1>:f     r5.0<1;0>:f       r31.0<1;0>:f      r53.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r7.0<1>:f     r4.0<1;0>:f       r25.0<1;0>:f      r51.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r6.0<1>:f     acc3.0<1;0>:f     r19.0<1;0>:f      r50.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r13.0<1;1,0>:f   {Compacted,F@7}
        mul (8|M0)               acc1.0<1>:f   r56.0<1;1,0>:f    r41.0<1;1,0>:f   {Compacted,$3.dst}
        mad (8|M0)               acc2.0<1>:f   r10.0<1;0>:f      r36.0<1;0>:f      r55.0<1>:f       {Compacted,F@6}
        mad (8|M0)               acc3.0<1>:f   r9.0<1;0>:f       r30.0<1;0>:f      r54.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r11.0<1>:f    r7.0<1;0>:f       r24.0<1;0>:f      r48.0<1>:f       {Compacted,F@6}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r6.0<1;1,0>:f    {Compacted,F@6}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r40.0<1;0>:f      r49.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r35.0<1;0>:f      r58.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r29.0<1;0>:f      r57.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r11.0<1;1,0>:f   {Compacted,F@5}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r39.0<1;0>:f      r62.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r34.0<1;0>:f      r69.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc3.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r38.0<1;0>:f      r68.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc2.0<1;1,0>:f 
        add (8|M0)               r79.0<1>:f    acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
(~f1.1) goto (8|M0)                          L17864                  L17864                
L6744:
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        add (8|M0)               r3.0<1>:d     r102.0<1;1,0>:d   r75.4<0;1,0>:d   {Compacted}
        add3 (8|M0)              r8.0<1>:d     r102.0<1;0>:d     r75.4<0;0>:d      128:w              
        add3 (8|M0)              r13.0<1>:d    r102.0<1;0>:d     r75.4<0;0>:d      256:w              
(W)     send.ugm (1|M0)          r4       r3      null:0  a0.0        0x2240E500           {ExBSO,A@3,$4} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r9       r8      null:0  a0.0        0x2240E500           {ExBSO,A@2,$5} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r14      r13     null:0  a0.0        0x2240E500           {ExBSO,A@1,$6} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        add3 (8|M0)              r18.0<1>:d    r102.0<1;0>:d     r75.4<0;0>:d      384:w              
        add3 (8|M0)              r23.0<1>:d    r102.0<1;0>:d     r75.4<0;0>:d      512:w              
(W)     send.ugm (1|M0)          r19      r18     null:0  a0.0        0x2240E500           {ExBSO,A@2,$7} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r24      r23     null:0  a0.0        0x2240E500           {ExBSO,A@1,$8} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        add3 (8|M0)              r28.0<1>:d    r102.0<1;0>:d     r75.4<0;0>:d      640:w              
        add3 (8|M0)              r33.0<1>:d    r102.0<1;0>:d     r75.4<0;0>:d      768:w              
(W)     send.ugm (1|M0)          r29      r28     null:0  a0.0        0x2240E500           {ExBSO,A@2,$9} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r34      r33     null:0  a0.0        0x2240E500           {ExBSO,A@1,$10} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        add3 (8|M0)              r3.0<1>:d     r102.0<1;0>:d     r75.4<0;0>:d      896:w               {$4.src}
(W)     mov (1|M0)               f1.1<1>:uw    r105.8<0;1,0>:uw                
(W)     send.ugm (1|M0)          r38      r3      null:0  a0.0        0x2240E500           {ExBSO,A@2,$11} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        mul (8|M0)               acc0.0<1>:f   r98.0<1;1,0>:f    r7.0<1;1,0>:f    {Compacted,$4.dst}
        mul (8|M0)               acc1.0<1>:f   r95.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted,$5.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r6.0<1;0>:f       r99.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r94.0<1;1,0>:f    r17.0<1;1,0>:f   {Compacted,$6.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r11.0<1;0>:f      r96.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r5.0<1;0>:f       r100.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r16.0<1;0>:f      r104.0<1>:f     
        mul (8|M0)               acc3.0<1>:f   r70.0<1;1,0>:f    r22.0<1;1,0>:f   {Compacted,$7.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r10.0<1;0>:f      r97.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r4.0<1;0>:f       r101.0<1>:f     
        mul (8|M0)               r47.0<1>:f    r61.0<1;1,0>:f    r27.0<1;1,0>:f   {Compacted,$8.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r15.0<1;0>:f      r66.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r21.0<1;0>:f      r67.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r9.0<1;0>:f       r64.0<1>:f      
        add (8|M0)               acc0.0<1>:f   r80.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mul (8|M0)               r5.0<1>:f     r60.0<1;1,0>:f    r32.0<1;1,0>:f   {Compacted,$9.dst}
        mad (8|M0)               r4.0<1>:f     r47.0<1;0>:f      r26.0<1;0>:f      r65.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r13.0<1>:f    acc2.0<1;0>:f     r14.0<1;0>:f      r59.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r20.0<1;0>:f      r63.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mul (8|M0)               r10.0<1>:f    r52.0<1;1,0>:f    r37.0<1;1,0>:f   {Compacted,$10.dst}
        mad (8|M0)               r9.0<1>:f     r5.0<1;0>:f       r31.0<1;0>:f      r53.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r7.0<1>:f     r4.0<1;0>:f       r25.0<1;0>:f      r51.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r6.0<1>:f     acc3.0<1;0>:f     r19.0<1;0>:f      r50.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r13.0<1;1,0>:f   {Compacted,F@7}
        mul (8|M0)               acc1.0<1>:f   r56.0<1;1,0>:f    r41.0<1;1,0>:f   {Compacted,$11.dst}
        mad (8|M0)               acc2.0<1>:f   r10.0<1;0>:f      r36.0<1;0>:f      r55.0<1>:f       {Compacted,F@6}
        mad (8|M0)               acc3.0<1>:f   r9.0<1;0>:f       r30.0<1;0>:f      r54.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r11.0<1>:f    r7.0<1;0>:f       r24.0<1;0>:f      r48.0<1>:f       {Compacted,F@6}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r6.0<1;1,0>:f    {Compacted,F@6}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r40.0<1;0>:f      r49.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r35.0<1;0>:f      r58.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r29.0<1;0>:f      r57.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r11.0<1;1,0>:f   {Compacted,F@5}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r39.0<1;0>:f      r62.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r34.0<1;0>:f      r69.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc3.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r38.0<1;0>:f      r68.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc2.0<1;1,0>:f 
        add (8|M0)               r80.0<1>:f    acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
(~f1.1) goto (8|M0)                          L17864                  L17864                
L7544:
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        add (8|M0)               r3.0<1>:d     r102.0<1;1,0>:d   r75.3<0;1,0>:d   {Compacted}
        add3 (8|M0)              r8.0<1>:d     r102.0<1;0>:d     r75.3<0;0>:d      128:w              
        add3 (8|M0)              r13.0<1>:d    r102.0<1;0>:d     r75.3<0;0>:d      256:w              
(W)     send.ugm (1|M0)          r4       r3      null:0  a0.0        0x2240E500           {ExBSO,A@3,$12} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r9       r8      null:0  a0.0        0x2240E500           {ExBSO,A@2,$13} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r14      r13     null:0  a0.0        0x2240E500           {ExBSO,A@1,$14} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        add3 (8|M0)              r18.0<1>:d    r102.0<1;0>:d     r75.3<0;0>:d      384:w              
        add3 (8|M0)              r23.0<1>:d    r102.0<1;0>:d     r75.3<0;0>:d      512:w              
(W)     send.ugm (1|M0)          r19      r18     null:0  a0.0        0x2240E500           {ExBSO,A@2,$15} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r24      r23     null:0  a0.0        0x2240E500           {ExBSO,A@1,$0} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        add3 (8|M0)              r28.0<1>:d    r102.0<1;0>:d     r75.3<0;0>:d      640:w              
        add3 (8|M0)              r33.0<1>:d    r102.0<1;0>:d     r75.3<0;0>:d      768:w              
(W)     send.ugm (1|M0)          r29      r28     null:0  a0.0        0x2240E500           {ExBSO,A@2,$1} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r34      r33     null:0  a0.0        0x2240E500           {ExBSO,A@1,$2} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        add3 (8|M0)              r3.0<1>:d     r102.0<1;0>:d     r75.3<0;0>:d      896:w               {$12.src}
(W)     mov (1|M0)               f1.1<1>:uw    r105.9<0;1,0>:uw                
(W)     send.ugm (1|M0)          r38      r3      null:0  a0.0        0x2240E500           {ExBSO,A@2,$3} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        mul (8|M0)               acc0.0<1>:f   r98.0<1;1,0>:f    r7.0<1;1,0>:f    {Compacted,$12.dst}
        mul (8|M0)               acc1.0<1>:f   r95.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted,$13.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r6.0<1;0>:f       r99.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r94.0<1;1,0>:f    r17.0<1;1,0>:f   {Compacted,$14.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r11.0<1;0>:f      r96.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r5.0<1;0>:f       r100.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r16.0<1;0>:f      r104.0<1>:f     
        mul (8|M0)               acc3.0<1>:f   r70.0<1;1,0>:f    r22.0<1;1,0>:f   {Compacted,$15.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r10.0<1;0>:f      r97.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r4.0<1;0>:f       r101.0<1>:f     
        mul (8|M0)               r47.0<1>:f    r61.0<1;1,0>:f    r27.0<1;1,0>:f   {Compacted,$0.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r15.0<1;0>:f      r66.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r21.0<1;0>:f      r67.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r9.0<1;0>:f       r64.0<1>:f      
        add (8|M0)               acc0.0<1>:f   r81.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mul (8|M0)               r5.0<1>:f     r60.0<1;1,0>:f    r32.0<1;1,0>:f   {Compacted,$1.dst}
        mad (8|M0)               r4.0<1>:f     r47.0<1;0>:f      r26.0<1;0>:f      r65.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r13.0<1>:f    acc2.0<1;0>:f     r14.0<1;0>:f      r59.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r20.0<1;0>:f      r63.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mul (8|M0)               r10.0<1>:f    r52.0<1;1,0>:f    r37.0<1;1,0>:f   {Compacted,$2.dst}
        mad (8|M0)               r9.0<1>:f     r5.0<1;0>:f       r31.0<1;0>:f      r53.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r7.0<1>:f     r4.0<1;0>:f       r25.0<1;0>:f      r51.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r6.0<1>:f     acc3.0<1;0>:f     r19.0<1;0>:f      r50.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r13.0<1;1,0>:f   {Compacted,F@7}
        mul (8|M0)               acc1.0<1>:f   r56.0<1;1,0>:f    r41.0<1;1,0>:f   {Compacted,$3.dst}
        mad (8|M0)               acc2.0<1>:f   r10.0<1;0>:f      r36.0<1;0>:f      r55.0<1>:f       {Compacted,F@6}
        mad (8|M0)               acc3.0<1>:f   r9.0<1;0>:f       r30.0<1;0>:f      r54.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r11.0<1>:f    r7.0<1;0>:f       r24.0<1;0>:f      r48.0<1>:f       {Compacted,F@6}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r6.0<1;1,0>:f    {Compacted,F@6}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r40.0<1;0>:f      r49.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r35.0<1;0>:f      r58.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r29.0<1;0>:f      r57.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r11.0<1;1,0>:f   {Compacted,F@5}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r39.0<1;0>:f      r62.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r34.0<1;0>:f      r69.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc3.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r38.0<1;0>:f      r68.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc2.0<1;1,0>:f 
        add (8|M0)               r81.0<1>:f    acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
(~f1.1) goto (8|M0)                          L17864                  L17864                
L8344:
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        add (8|M0)               r3.0<1>:d     r102.0<1;1,0>:d   r75.2<0;1,0>:d   {Compacted}
        add3 (8|M0)              r8.0<1>:d     r102.0<1;0>:d     r75.2<0;0>:d      128:w              
        add3 (8|M0)              r13.0<1>:d    r102.0<1;0>:d     r75.2<0;0>:d      256:w              
(W)     send.ugm (1|M0)          r4       r3      null:0  a0.0        0x2240E500           {ExBSO,A@3,$4} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r9       r8      null:0  a0.0        0x2240E500           {ExBSO,A@2,$5} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r14      r13     null:0  a0.0        0x2240E500           {ExBSO,A@1,$6} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        add3 (8|M0)              r18.0<1>:d    r102.0<1;0>:d     r75.2<0;0>:d      384:w              
        add3 (8|M0)              r23.0<1>:d    r102.0<1;0>:d     r75.2<0;0>:d      512:w              
(W)     send.ugm (1|M0)          r19      r18     null:0  a0.0        0x2240E500           {ExBSO,A@2,$7} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r24      r23     null:0  a0.0        0x2240E500           {ExBSO,A@1,$8} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        add3 (8|M0)              r28.0<1>:d    r102.0<1;0>:d     r75.2<0;0>:d      640:w              
        add3 (8|M0)              r33.0<1>:d    r102.0<1;0>:d     r75.2<0;0>:d      768:w              
(W)     send.ugm (1|M0)          r29      r28     null:0  a0.0        0x2240E500           {ExBSO,A@2,$9} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r34      r33     null:0  a0.0        0x2240E500           {ExBSO,A@1,$10} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        add3 (8|M0)              r3.0<1>:d     r102.0<1;0>:d     r75.2<0;0>:d      896:w               {$4.src}
(W)     mov (1|M0)               f1.1<1>:uw    r105.10<0;1,0>:uw               
(W)     send.ugm (1|M0)          r38      r3      null:0  a0.0        0x2240E500           {ExBSO,A@2,$11} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        mul (8|M0)               acc0.0<1>:f   r98.0<1;1,0>:f    r7.0<1;1,0>:f    {Compacted,$4.dst}
        mul (8|M0)               acc1.0<1>:f   r95.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted,$5.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r6.0<1;0>:f       r99.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r94.0<1;1,0>:f    r17.0<1;1,0>:f   {Compacted,$6.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r11.0<1;0>:f      r96.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r5.0<1;0>:f       r100.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r16.0<1;0>:f      r104.0<1>:f     
        mul (8|M0)               acc3.0<1>:f   r70.0<1;1,0>:f    r22.0<1;1,0>:f   {Compacted,$7.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r10.0<1;0>:f      r97.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r4.0<1;0>:f       r101.0<1>:f     
        mul (8|M0)               r47.0<1>:f    r61.0<1;1,0>:f    r27.0<1;1,0>:f   {Compacted,$8.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r15.0<1;0>:f      r66.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r21.0<1;0>:f      r67.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r9.0<1;0>:f       r64.0<1>:f      
        add (8|M0)               acc0.0<1>:f   r82.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mul (8|M0)               r5.0<1>:f     r60.0<1;1,0>:f    r32.0<1;1,0>:f   {Compacted,$9.dst}
        mad (8|M0)               r4.0<1>:f     r47.0<1;0>:f      r26.0<1;0>:f      r65.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r13.0<1>:f    acc2.0<1;0>:f     r14.0<1;0>:f      r59.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r20.0<1;0>:f      r63.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mul (8|M0)               r10.0<1>:f    r52.0<1;1,0>:f    r37.0<1;1,0>:f   {Compacted,$10.dst}
        mad (8|M0)               r9.0<1>:f     r5.0<1;0>:f       r31.0<1;0>:f      r53.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r7.0<1>:f     r4.0<1;0>:f       r25.0<1;0>:f      r51.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r6.0<1>:f     acc3.0<1;0>:f     r19.0<1;0>:f      r50.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r13.0<1;1,0>:f   {Compacted,F@7}
        mul (8|M0)               acc1.0<1>:f   r56.0<1;1,0>:f    r41.0<1;1,0>:f   {Compacted,$11.dst}
        mad (8|M0)               acc2.0<1>:f   r10.0<1;0>:f      r36.0<1;0>:f      r55.0<1>:f       {Compacted,F@6}
        mad (8|M0)               acc3.0<1>:f   r9.0<1;0>:f       r30.0<1;0>:f      r54.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r11.0<1>:f    r7.0<1;0>:f       r24.0<1;0>:f      r48.0<1>:f       {Compacted,F@6}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r6.0<1;1,0>:f    {Compacted,F@6}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r40.0<1;0>:f      r49.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r35.0<1;0>:f      r58.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r29.0<1;0>:f      r57.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r11.0<1;1,0>:f   {Compacted,F@5}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r39.0<1;0>:f      r62.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r34.0<1;0>:f      r69.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc3.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r38.0<1;0>:f      r68.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc2.0<1;1,0>:f 
        add (8|M0)               r82.0<1>:f    acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
(~f1.1) goto (8|M0)                          L17864                  L17864                
L9144:
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        add (8|M0)               r3.0<1>:d     r102.0<1;1,0>:d   r75.1<0;1,0>:d   {Compacted}
        add3 (8|M0)              r8.0<1>:d     r102.0<1;0>:d     r75.1<0;0>:d      128:w              
        add3 (8|M0)              r13.0<1>:d    r102.0<1;0>:d     r75.1<0;0>:d      256:w              
(W)     send.ugm (1|M0)          r4       r3      null:0  a0.0        0x2240E500           {ExBSO,A@3,$12} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r9       r8      null:0  a0.0        0x2240E500           {ExBSO,A@2,$13} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r14      r13     null:0  a0.0        0x2240E500           {ExBSO,A@1,$14} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        add3 (8|M0)              r18.0<1>:d    r102.0<1;0>:d     r75.1<0;0>:d      384:w              
        add3 (8|M0)              r23.0<1>:d    r102.0<1;0>:d     r75.1<0;0>:d      512:w              
(W)     send.ugm (1|M0)          r19      r18     null:0  a0.0        0x2240E500           {ExBSO,A@2,$15} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r24      r23     null:0  a0.0        0x2240E500           {ExBSO,A@1,$0} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        add3 (8|M0)              r28.0<1>:d    r102.0<1;0>:d     r75.1<0;0>:d      640:w              
        add3 (8|M0)              r33.0<1>:d    r102.0<1;0>:d     r75.1<0;0>:d      768:w              
(W)     send.ugm (1|M0)          r29      r28     null:0  a0.0        0x2240E500           {ExBSO,A@2,$1} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r34      r33     null:0  a0.0        0x2240E500           {ExBSO,A@1,$2} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        add3 (8|M0)              r3.0<1>:d     r102.0<1;0>:d     r75.1<0;0>:d      896:w               {$12.src}
(W)     mov (1|M0)               f1.1<1>:uw    r105.11<0;1,0>:uw               
(W)     send.ugm (1|M0)          r38      r3      null:0  a0.0        0x2240E500           {ExBSO,A@2,$3} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        mul (8|M0)               acc0.0<1>:f   r98.0<1;1,0>:f    r7.0<1;1,0>:f    {Compacted,$12.dst}
        mul (8|M0)               acc1.0<1>:f   r95.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted,$13.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r6.0<1;0>:f       r99.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r94.0<1;1,0>:f    r17.0<1;1,0>:f   {Compacted,$14.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r11.0<1;0>:f      r96.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r5.0<1;0>:f       r100.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r16.0<1;0>:f      r104.0<1>:f     
        mul (8|M0)               acc3.0<1>:f   r70.0<1;1,0>:f    r22.0<1;1,0>:f   {Compacted,$15.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r10.0<1;0>:f      r97.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r4.0<1;0>:f       r101.0<1>:f     
        mul (8|M0)               r47.0<1>:f    r61.0<1;1,0>:f    r27.0<1;1,0>:f   {Compacted,$0.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r15.0<1;0>:f      r66.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r21.0<1;0>:f      r67.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r9.0<1;0>:f       r64.0<1>:f      
        add (8|M0)               acc0.0<1>:f   r83.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mul (8|M0)               r5.0<1>:f     r60.0<1;1,0>:f    r32.0<1;1,0>:f   {Compacted,$1.dst}
        mad (8|M0)               r4.0<1>:f     r47.0<1;0>:f      r26.0<1;0>:f      r65.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r13.0<1>:f    acc2.0<1;0>:f     r14.0<1;0>:f      r59.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r20.0<1;0>:f      r63.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mul (8|M0)               r10.0<1>:f    r52.0<1;1,0>:f    r37.0<1;1,0>:f   {Compacted,$2.dst}
        mad (8|M0)               r9.0<1>:f     r5.0<1;0>:f       r31.0<1;0>:f      r53.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r7.0<1>:f     r4.0<1;0>:f       r25.0<1;0>:f      r51.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r6.0<1>:f     acc3.0<1;0>:f     r19.0<1;0>:f      r50.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r13.0<1;1,0>:f   {Compacted,F@7}
        mul (8|M0)               acc1.0<1>:f   r56.0<1;1,0>:f    r41.0<1;1,0>:f   {Compacted,$3.dst}
        mad (8|M0)               acc2.0<1>:f   r10.0<1;0>:f      r36.0<1;0>:f      r55.0<1>:f       {Compacted,F@6}
        mad (8|M0)               acc3.0<1>:f   r9.0<1;0>:f       r30.0<1;0>:f      r54.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r11.0<1>:f    r7.0<1;0>:f       r24.0<1;0>:f      r48.0<1>:f       {Compacted,F@6}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r6.0<1;1,0>:f    {Compacted,F@6}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r40.0<1;0>:f      r49.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r35.0<1;0>:f      r58.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r29.0<1;0>:f      r57.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r11.0<1;1,0>:f   {Compacted,F@5}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r39.0<1;0>:f      r62.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r34.0<1;0>:f      r69.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc3.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r38.0<1;0>:f      r68.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc2.0<1;1,0>:f 
        add (8|M0)               r83.0<1>:f    acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
(~f1.1) goto (8|M0)                          L17864                  L17864                
L9944:
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        add (8|M0)               r3.0<1>:d     r102.0<1;1,0>:d   r75.0<0;1,0>:d   {Compacted}
        add3 (8|M0)              r8.0<1>:d     r102.0<1;0>:d     r75.0<0;0>:d      128:w              
        add3 (8|M0)              r13.0<1>:d    r102.0<1;0>:d     r75.0<0;0>:d      256:w              
(W)     send.ugm (1|M0)          r4       r3      null:0  a0.0        0x2240E500           {ExBSO,A@3,$4} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r9       r8      null:0  a0.0        0x2240E500           {ExBSO,A@2,$5} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r14      r13     null:0  a0.0        0x2240E500           {ExBSO,A@1,$6} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        add3 (8|M0)              r18.0<1>:d    r102.0<1;0>:d     r75.0<0;0>:d      384:w              
        add3 (8|M0)              r23.0<1>:d    r102.0<1;0>:d     r75.0<0;0>:d      512:w              
(W)     send.ugm (1|M0)          r19      r18     null:0  a0.0        0x2240E500           {ExBSO,A@2,$7} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r24      r23     null:0  a0.0        0x2240E500           {ExBSO,A@1,$8} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        add3 (8|M0)              r28.0<1>:d    r102.0<1;0>:d     r75.0<0;0>:d      640:w              
        add3 (8|M0)              r33.0<1>:d    r102.0<1;0>:d     r75.0<0;0>:d      768:w              
(W)     send.ugm (1|M0)          r29      r28     null:0  a0.0        0x2240E500           {ExBSO,A@2,$9} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r34      r33     null:0  a0.0        0x2240E500           {ExBSO,A@1,$10} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        add3 (8|M0)              r3.0<1>:d     r102.0<1;0>:d     r75.0<0;0>:d      896:w               {$4.src}
(W)     mov (1|M0)               f1.1<1>:uw    r105.12<0;1,0>:uw               
(W)     send.ugm (1|M0)          r38      r3      null:0  a0.0        0x2240E500           {ExBSO,A@2,$11} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        mul (8|M0)               acc0.0<1>:f   r98.0<1;1,0>:f    r7.0<1;1,0>:f    {Compacted,$4.dst}
        mul (8|M0)               acc1.0<1>:f   r95.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted,$5.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r6.0<1;0>:f       r99.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r94.0<1;1,0>:f    r17.0<1;1,0>:f   {Compacted,$6.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r11.0<1;0>:f      r96.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r5.0<1;0>:f       r100.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r16.0<1;0>:f      r104.0<1>:f     
        mul (8|M0)               acc3.0<1>:f   r70.0<1;1,0>:f    r22.0<1;1,0>:f   {Compacted,$7.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r10.0<1;0>:f      r97.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r4.0<1;0>:f       r101.0<1>:f     
        mul (8|M0)               r47.0<1>:f    r61.0<1;1,0>:f    r27.0<1;1,0>:f   {Compacted,$8.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r15.0<1;0>:f      r66.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r21.0<1;0>:f      r67.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r9.0<1;0>:f       r64.0<1>:f      
        add (8|M0)               acc0.0<1>:f   r84.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mul (8|M0)               r5.0<1>:f     r60.0<1;1,0>:f    r32.0<1;1,0>:f   {Compacted,$9.dst}
        mad (8|M0)               r4.0<1>:f     r47.0<1;0>:f      r26.0<1;0>:f      r65.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r13.0<1>:f    acc2.0<1;0>:f     r14.0<1;0>:f      r59.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r20.0<1;0>:f      r63.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mul (8|M0)               r10.0<1>:f    r52.0<1;1,0>:f    r37.0<1;1,0>:f   {Compacted,$10.dst}
        mad (8|M0)               r9.0<1>:f     r5.0<1;0>:f       r31.0<1;0>:f      r53.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r7.0<1>:f     r4.0<1;0>:f       r25.0<1;0>:f      r51.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r6.0<1>:f     acc3.0<1;0>:f     r19.0<1;0>:f      r50.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r13.0<1;1,0>:f   {Compacted,F@7}
        mul (8|M0)               acc1.0<1>:f   r56.0<1;1,0>:f    r41.0<1;1,0>:f   {Compacted,$11.dst}
        mad (8|M0)               acc2.0<1>:f   r10.0<1;0>:f      r36.0<1;0>:f      r55.0<1>:f       {Compacted,F@6}
        mad (8|M0)               acc3.0<1>:f   r9.0<1;0>:f       r30.0<1;0>:f      r54.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r11.0<1>:f    r7.0<1;0>:f       r24.0<1;0>:f      r48.0<1>:f       {Compacted,F@6}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r6.0<1;1,0>:f    {Compacted,F@6}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r40.0<1;0>:f      r49.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r35.0<1;0>:f      r58.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r29.0<1;0>:f      r57.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r11.0<1;1,0>:f   {Compacted,F@5}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r39.0<1;0>:f      r62.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r34.0<1;0>:f      r69.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc3.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r38.0<1;0>:f      r68.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc2.0<1;1,0>:f 
        add (8|M0)               r84.0<1>:f    acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
(~f1.1) goto (8|M0)                          L17864                  L17864                
L10744:
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        add (8|M0)               r3.0<1>:d     r102.0<1;1,0>:d   r74.7<0;1,0>:d   {Compacted}
        add3 (8|M0)              r8.0<1>:d     r102.0<1;0>:d     r74.7<0;0>:d      128:w              
        add3 (8|M0)              r13.0<1>:d    r102.0<1;0>:d     r74.7<0;0>:d      256:w              
(W)     send.ugm (1|M0)          r4       r3      null:0  a0.0        0x2240E500           {ExBSO,A@3,$12} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r9       r8      null:0  a0.0        0x2240E500           {ExBSO,A@2,$13} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r14      r13     null:0  a0.0        0x2240E500           {ExBSO,A@1,$14} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        add3 (8|M0)              r18.0<1>:d    r102.0<1;0>:d     r74.7<0;0>:d      384:w              
        add3 (8|M0)              r23.0<1>:d    r102.0<1;0>:d     r74.7<0;0>:d      512:w              
(W)     send.ugm (1|M0)          r19      r18     null:0  a0.0        0x2240E500           {ExBSO,A@2,$15} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r24      r23     null:0  a0.0        0x2240E500           {ExBSO,A@1,$0} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        add3 (8|M0)              r28.0<1>:d    r102.0<1;0>:d     r74.7<0;0>:d      640:w              
        add3 (8|M0)              r33.0<1>:d    r102.0<1;0>:d     r74.7<0;0>:d      768:w              
(W)     send.ugm (1|M0)          r29      r28     null:0  a0.0        0x2240E500           {ExBSO,A@2,$1} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r34      r33     null:0  a0.0        0x2240E500           {ExBSO,A@1,$2} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        add3 (8|M0)              r3.0<1>:d     r102.0<1;0>:d     r74.7<0;0>:d      896:w               {$12.src}
(W)     mov (1|M0)               f1.1<1>:uw    r105.13<0;1,0>:uw               
(W)     send.ugm (1|M0)          r38      r3      null:0  a0.0        0x2240E500           {ExBSO,A@2,$3} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        mul (8|M0)               acc0.0<1>:f   r98.0<1;1,0>:f    r7.0<1;1,0>:f    {Compacted,$12.dst}
        mul (8|M0)               acc1.0<1>:f   r95.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted,$13.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r6.0<1;0>:f       r99.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r94.0<1;1,0>:f    r17.0<1;1,0>:f   {Compacted,$14.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r11.0<1;0>:f      r96.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r5.0<1;0>:f       r100.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r16.0<1;0>:f      r104.0<1>:f     
        mul (8|M0)               acc3.0<1>:f   r70.0<1;1,0>:f    r22.0<1;1,0>:f   {Compacted,$15.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r10.0<1;0>:f      r97.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r4.0<1;0>:f       r101.0<1>:f     
        mul (8|M0)               r47.0<1>:f    r61.0<1;1,0>:f    r27.0<1;1,0>:f   {Compacted,$0.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r15.0<1;0>:f      r66.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r21.0<1;0>:f      r67.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r9.0<1;0>:f       r64.0<1>:f      
        add (8|M0)               acc0.0<1>:f   r85.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mul (8|M0)               r5.0<1>:f     r60.0<1;1,0>:f    r32.0<1;1,0>:f   {Compacted,$1.dst}
        mad (8|M0)               r4.0<1>:f     r47.0<1;0>:f      r26.0<1;0>:f      r65.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r13.0<1>:f    acc2.0<1;0>:f     r14.0<1;0>:f      r59.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r20.0<1;0>:f      r63.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mul (8|M0)               r10.0<1>:f    r52.0<1;1,0>:f    r37.0<1;1,0>:f   {Compacted,$2.dst}
        mad (8|M0)               r9.0<1>:f     r5.0<1;0>:f       r31.0<1;0>:f      r53.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r7.0<1>:f     r4.0<1;0>:f       r25.0<1;0>:f      r51.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r6.0<1>:f     acc3.0<1;0>:f     r19.0<1;0>:f      r50.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r13.0<1;1,0>:f   {Compacted,F@7}
        mul (8|M0)               acc1.0<1>:f   r56.0<1;1,0>:f    r41.0<1;1,0>:f   {Compacted,$3.dst}
        mad (8|M0)               acc2.0<1>:f   r10.0<1;0>:f      r36.0<1;0>:f      r55.0<1>:f       {Compacted,F@6}
        mad (8|M0)               acc3.0<1>:f   r9.0<1;0>:f       r30.0<1;0>:f      r54.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r11.0<1>:f    r7.0<1;0>:f       r24.0<1;0>:f      r48.0<1>:f       {Compacted,F@6}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r6.0<1;1,0>:f    {Compacted,F@6}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r40.0<1;0>:f      r49.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r35.0<1;0>:f      r58.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r29.0<1;0>:f      r57.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r11.0<1;1,0>:f   {Compacted,F@5}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r39.0<1;0>:f      r62.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r34.0<1;0>:f      r69.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc3.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r38.0<1;0>:f      r68.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc2.0<1;1,0>:f 
        add (8|M0)               r85.0<1>:f    acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
(~f1.1) goto (8|M0)                          L17864                  L17864                
L11544:
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        add (8|M0)               r3.0<1>:d     r102.0<1;1,0>:d   r74.6<0;1,0>:d   {Compacted}
        add3 (8|M0)              r8.0<1>:d     r102.0<1;0>:d     r74.6<0;0>:d      128:w              
        add3 (8|M0)              r13.0<1>:d    r102.0<1;0>:d     r74.6<0;0>:d      256:w              
(W)     send.ugm (1|M0)          r4       r3      null:0  a0.0        0x2240E500           {ExBSO,A@3,$4} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r9       r8      null:0  a0.0        0x2240E500           {ExBSO,A@2,$5} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r14      r13     null:0  a0.0        0x2240E500           {ExBSO,A@1,$6} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        add3 (8|M0)              r18.0<1>:d    r102.0<1;0>:d     r74.6<0;0>:d      384:w              
        add3 (8|M0)              r23.0<1>:d    r102.0<1;0>:d     r74.6<0;0>:d      512:w              
(W)     send.ugm (1|M0)          r19      r18     null:0  a0.0        0x2240E500           {ExBSO,A@2,$7} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r24      r23     null:0  a0.0        0x2240E500           {ExBSO,A@1,$8} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        add3 (8|M0)              r28.0<1>:d    r102.0<1;0>:d     r74.6<0;0>:d      640:w              
        add3 (8|M0)              r33.0<1>:d    r102.0<1;0>:d     r74.6<0;0>:d      768:w              
(W)     send.ugm (1|M0)          r29      r28     null:0  a0.0        0x2240E500           {ExBSO,A@2,$9} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r34      r33     null:0  a0.0        0x2240E500           {ExBSO,A@1,$10} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        add3 (8|M0)              r3.0<1>:d     r102.0<1;0>:d     r74.6<0;0>:d      896:w               {$4.src}
(W)     mov (1|M0)               f1.1<1>:uw    r105.14<0;1,0>:uw               
(W)     send.ugm (1|M0)          r38      r3      null:0  a0.0        0x2240E500           {ExBSO,A@2,$11} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        mul (8|M0)               acc0.0<1>:f   r98.0<1;1,0>:f    r7.0<1;1,0>:f    {Compacted,$4.dst}
        mul (8|M0)               acc1.0<1>:f   r95.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted,$5.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r6.0<1;0>:f       r99.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r94.0<1;1,0>:f    r17.0<1;1,0>:f   {Compacted,$6.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r11.0<1;0>:f      r96.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r5.0<1;0>:f       r100.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r16.0<1;0>:f      r104.0<1>:f     
        mul (8|M0)               acc3.0<1>:f   r70.0<1;1,0>:f    r22.0<1;1,0>:f   {Compacted,$7.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r10.0<1;0>:f      r97.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r4.0<1;0>:f       r101.0<1>:f     
        mul (8|M0)               r47.0<1>:f    r61.0<1;1,0>:f    r27.0<1;1,0>:f   {Compacted,$8.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r15.0<1;0>:f      r66.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r21.0<1;0>:f      r67.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r9.0<1;0>:f       r64.0<1>:f      
        add (8|M0)               acc0.0<1>:f   r93.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mul (8|M0)               r5.0<1>:f     r60.0<1;1,0>:f    r32.0<1;1,0>:f   {Compacted,$9.dst}
        mad (8|M0)               r4.0<1>:f     r47.0<1;0>:f      r26.0<1;0>:f      r65.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r13.0<1>:f    acc2.0<1;0>:f     r14.0<1;0>:f      r59.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r20.0<1;0>:f      r63.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mul (8|M0)               r10.0<1>:f    r52.0<1;1,0>:f    r37.0<1;1,0>:f   {Compacted,$10.dst}
        mad (8|M0)               r9.0<1>:f     r5.0<1;0>:f       r31.0<1;0>:f      r53.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r7.0<1>:f     r4.0<1;0>:f       r25.0<1;0>:f      r51.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r6.0<1>:f     acc3.0<1;0>:f     r19.0<1;0>:f      r50.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r13.0<1;1,0>:f   {Compacted,F@7}
        mul (8|M0)               acc1.0<1>:f   r56.0<1;1,0>:f    r41.0<1;1,0>:f   {Compacted,$11.dst}
        mad (8|M0)               acc2.0<1>:f   r10.0<1;0>:f      r36.0<1;0>:f      r55.0<1>:f       {Compacted,F@6}
        mad (8|M0)               acc3.0<1>:f   r9.0<1;0>:f       r30.0<1;0>:f      r54.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r11.0<1>:f    r7.0<1;0>:f       r24.0<1;0>:f      r48.0<1>:f       {Compacted,F@6}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r6.0<1;1,0>:f    {Compacted,F@6}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r40.0<1;0>:f      r49.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r35.0<1;0>:f      r58.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r29.0<1;0>:f      r57.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r11.0<1;1,0>:f   {Compacted,F@5}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r39.0<1;0>:f      r62.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r34.0<1;0>:f      r69.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc3.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r38.0<1;0>:f      r68.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc2.0<1;1,0>:f 
        add (8|M0)               r93.0<1>:f    acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
(~f1.1) goto (8|M0)                          L17864                  L17864                
L12344:
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        add (8|M0)               r3.0<1>:d     r102.0<1;1,0>:d   r74.5<0;1,0>:d   {Compacted}
        add3 (8|M0)              r8.0<1>:d     r102.0<1;0>:d     r74.5<0;0>:d      128:w              
        add3 (8|M0)              r13.0<1>:d    r102.0<1;0>:d     r74.5<0;0>:d      256:w              
(W)     send.ugm (1|M0)          r4       r3      null:0  a0.0        0x2240E500           {ExBSO,A@3,$12} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r9       r8      null:0  a0.0        0x2240E500           {ExBSO,A@2,$13} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r14      r13     null:0  a0.0        0x2240E500           {ExBSO,A@1,$14} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        add3 (8|M0)              r18.0<1>:d    r102.0<1;0>:d     r74.5<0;0>:d      384:w              
        add3 (8|M0)              r23.0<1>:d    r102.0<1;0>:d     r74.5<0;0>:d      512:w              
(W)     send.ugm (1|M0)          r19      r18     null:0  a0.0        0x2240E500           {ExBSO,A@2,$15} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r24      r23     null:0  a0.0        0x2240E500           {ExBSO,A@1,$0} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        add3 (8|M0)              r28.0<1>:d    r102.0<1;0>:d     r74.5<0;0>:d      640:w              
        add3 (8|M0)              r33.0<1>:d    r102.0<1;0>:d     r74.5<0;0>:d      768:w              
(W)     send.ugm (1|M0)          r29      r28     null:0  a0.0        0x2240E500           {ExBSO,A@2,$1} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r34      r33     null:0  a0.0        0x2240E500           {ExBSO,A@1,$2} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        add3 (8|M0)              r3.0<1>:d     r102.0<1;0>:d     r74.5<0;0>:d      896:w               {$12.src}
(W)     mov (1|M0)               f1.1<1>:uw    r105.15<0;1,0>:uw               
(W)     send.ugm (1|M0)          r38      r3      null:0  a0.0        0x2240E500           {ExBSO,A@2,$3} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        mul (8|M0)               acc0.0<1>:f   r98.0<1;1,0>:f    r7.0<1;1,0>:f    {Compacted,$12.dst}
        mul (8|M0)               acc1.0<1>:f   r95.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted,$13.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r6.0<1;0>:f       r99.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r94.0<1;1,0>:f    r17.0<1;1,0>:f   {Compacted,$14.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r11.0<1;0>:f      r96.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r5.0<1;0>:f       r100.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r16.0<1;0>:f      r104.0<1>:f     
        mul (8|M0)               acc3.0<1>:f   r70.0<1;1,0>:f    r22.0<1;1,0>:f   {Compacted,$15.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r10.0<1;0>:f      r97.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r4.0<1;0>:f       r101.0<1>:f     
        mul (8|M0)               r47.0<1>:f    r61.0<1;1,0>:f    r27.0<1;1,0>:f   {Compacted,$0.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r15.0<1;0>:f      r66.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r21.0<1;0>:f      r67.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r9.0<1;0>:f       r64.0<1>:f      
        add (8|M0)               acc0.0<1>:f   r92.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mul (8|M0)               r5.0<1>:f     r60.0<1;1,0>:f    r32.0<1;1,0>:f   {Compacted,$1.dst}
        mad (8|M0)               r4.0<1>:f     r47.0<1;0>:f      r26.0<1;0>:f      r65.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r13.0<1>:f    acc2.0<1;0>:f     r14.0<1;0>:f      r59.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r20.0<1;0>:f      r63.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mul (8|M0)               r10.0<1>:f    r52.0<1;1,0>:f    r37.0<1;1,0>:f   {Compacted,$2.dst}
        mad (8|M0)               r9.0<1>:f     r5.0<1;0>:f       r31.0<1;0>:f      r53.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r7.0<1>:f     r4.0<1;0>:f       r25.0<1;0>:f      r51.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r6.0<1>:f     acc3.0<1;0>:f     r19.0<1;0>:f      r50.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r13.0<1;1,0>:f   {Compacted,F@7}
        mul (8|M0)               acc1.0<1>:f   r56.0<1;1,0>:f    r41.0<1;1,0>:f   {Compacted,$3.dst}
        mad (8|M0)               acc2.0<1>:f   r10.0<1;0>:f      r36.0<1;0>:f      r55.0<1>:f       {Compacted,F@6}
        mad (8|M0)               acc3.0<1>:f   r9.0<1;0>:f       r30.0<1;0>:f      r54.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r11.0<1>:f    r7.0<1;0>:f       r24.0<1;0>:f      r48.0<1>:f       {Compacted,F@6}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r6.0<1;1,0>:f    {Compacted,F@6}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r40.0<1;0>:f      r49.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r35.0<1;0>:f      r58.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r29.0<1;0>:f      r57.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r11.0<1;1,0>:f   {Compacted,F@5}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r39.0<1;0>:f      r62.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r34.0<1;0>:f      r69.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc3.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r38.0<1;0>:f      r68.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc2.0<1;1,0>:f 
        add (8|M0)               r92.0<1>:f    acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
(~f1.1) goto (8|M0)                          L17864                  L17864                
L13144:
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        add (8|M0)               r3.0<1>:d     r102.0<1;1,0>:d   r74.4<0;1,0>:d   {Compacted}
        add3 (8|M0)              r8.0<1>:d     r102.0<1;0>:d     r74.4<0;0>:d      128:w              
        add3 (8|M0)              r13.0<1>:d    r102.0<1;0>:d     r74.4<0;0>:d      256:w              
(W)     send.ugm (1|M0)          r4       r3      null:0  a0.0        0x2240E500           {ExBSO,A@3,$4} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r9       r8      null:0  a0.0        0x2240E500           {ExBSO,A@2,$5} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r14      r13     null:0  a0.0        0x2240E500           {ExBSO,A@1,$6} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        add3 (8|M0)              r18.0<1>:d    r102.0<1;0>:d     r74.4<0;0>:d      384:w              
        add3 (8|M0)              r23.0<1>:d    r102.0<1;0>:d     r74.4<0;0>:d      512:w              
(W)     send.ugm (1|M0)          r19      r18     null:0  a0.0        0x2240E500           {ExBSO,A@2,$7} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r24      r23     null:0  a0.0        0x2240E500           {ExBSO,A@1,$8} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        add3 (8|M0)              r28.0<1>:d    r102.0<1;0>:d     r74.4<0;0>:d      640:w              
        add3 (8|M0)              r33.0<1>:d    r102.0<1;0>:d     r74.4<0;0>:d      768:w              
(W)     send.ugm (1|M0)          r29      r28     null:0  a0.0        0x2240E500           {ExBSO,A@2,$9} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r34      r33     null:0  a0.0        0x2240E500           {ExBSO,A@1,$10} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        add3 (8|M0)              r3.0<1>:d     r102.0<1;0>:d     r74.4<0;0>:d      896:w               {$4.src}
(W)     mov (1|M0)               f1.1<1>:uw    r106.0<0;1,0>:uw                
(W)     send.ugm (1|M0)          r38      r3      null:0  a0.0        0x2240E500           {ExBSO,A@2,$11} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        mul (8|M0)               acc0.0<1>:f   r98.0<1;1,0>:f    r7.0<1;1,0>:f    {Compacted,$4.dst}
        mul (8|M0)               acc1.0<1>:f   r95.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted,$5.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r6.0<1;0>:f       r99.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r94.0<1;1,0>:f    r17.0<1;1,0>:f   {Compacted,$6.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r11.0<1;0>:f      r96.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r5.0<1;0>:f       r100.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r16.0<1;0>:f      r104.0<1>:f     
        mul (8|M0)               acc3.0<1>:f   r70.0<1;1,0>:f    r22.0<1;1,0>:f   {Compacted,$7.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r10.0<1;0>:f      r97.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r4.0<1;0>:f       r101.0<1>:f     
        mul (8|M0)               r47.0<1>:f    r61.0<1;1,0>:f    r27.0<1;1,0>:f   {Compacted,$8.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r15.0<1;0>:f      r66.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r21.0<1;0>:f      r67.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r9.0<1;0>:f       r64.0<1>:f      
        add (8|M0)               acc0.0<1>:f   r91.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mul (8|M0)               r5.0<1>:f     r60.0<1;1,0>:f    r32.0<1;1,0>:f   {Compacted,$9.dst}
        mad (8|M0)               r4.0<1>:f     r47.0<1;0>:f      r26.0<1;0>:f      r65.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r13.0<1>:f    acc2.0<1;0>:f     r14.0<1;0>:f      r59.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r20.0<1;0>:f      r63.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mul (8|M0)               r10.0<1>:f    r52.0<1;1,0>:f    r37.0<1;1,0>:f   {Compacted,$10.dst}
        mad (8|M0)               r9.0<1>:f     r5.0<1;0>:f       r31.0<1;0>:f      r53.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r7.0<1>:f     r4.0<1;0>:f       r25.0<1;0>:f      r51.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r6.0<1>:f     acc3.0<1;0>:f     r19.0<1;0>:f      r50.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r13.0<1;1,0>:f   {Compacted,F@7}
        mul (8|M0)               acc1.0<1>:f   r56.0<1;1,0>:f    r41.0<1;1,0>:f   {Compacted,$11.dst}
        mad (8|M0)               acc2.0<1>:f   r10.0<1;0>:f      r36.0<1;0>:f      r55.0<1>:f       {Compacted,F@6}
        mad (8|M0)               acc3.0<1>:f   r9.0<1;0>:f       r30.0<1;0>:f      r54.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r11.0<1>:f    r7.0<1;0>:f       r24.0<1;0>:f      r48.0<1>:f       {Compacted,F@6}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r6.0<1;1,0>:f    {Compacted,F@6}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r40.0<1;0>:f      r49.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r35.0<1;0>:f      r58.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r29.0<1;0>:f      r57.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r11.0<1;1,0>:f   {Compacted,F@5}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r39.0<1;0>:f      r62.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r34.0<1;0>:f      r69.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc3.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r38.0<1;0>:f      r68.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc2.0<1;1,0>:f 
        add (8|M0)               r91.0<1>:f    acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
(~f1.1) goto (8|M0)                          L17864                  L17864                
L13944:
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        add (8|M0)               r3.0<1>:d     r102.0<1;1,0>:d   r74.3<0;1,0>:d   {Compacted}
        add3 (8|M0)              r8.0<1>:d     r102.0<1;0>:d     r74.3<0;0>:d      128:w              
        add3 (8|M0)              r13.0<1>:d    r102.0<1;0>:d     r74.3<0;0>:d      256:w              
(W)     send.ugm (1|M0)          r4       r3      null:0  a0.0        0x2240E500           {ExBSO,A@3,$12} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r9       r8      null:0  a0.0        0x2240E500           {ExBSO,A@2,$13} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r14      r13     null:0  a0.0        0x2240E500           {ExBSO,A@1,$14} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        add3 (8|M0)              r18.0<1>:d    r102.0<1;0>:d     r74.3<0;0>:d      384:w              
        add3 (8|M0)              r23.0<1>:d    r102.0<1;0>:d     r74.3<0;0>:d      512:w              
(W)     send.ugm (1|M0)          r19      r18     null:0  a0.0        0x2240E500           {ExBSO,A@2,$15} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r24      r23     null:0  a0.0        0x2240E500           {ExBSO,A@1,$0} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        add3 (8|M0)              r28.0<1>:d    r102.0<1;0>:d     r74.3<0;0>:d      640:w              
        add3 (8|M0)              r33.0<1>:d    r102.0<1;0>:d     r74.3<0;0>:d      768:w              
(W)     send.ugm (1|M0)          r29      r28     null:0  a0.0        0x2240E500           {ExBSO,A@2,$1} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r34      r33     null:0  a0.0        0x2240E500           {ExBSO,A@1,$2} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        add3 (8|M0)              r3.0<1>:d     r102.0<1;0>:d     r74.3<0;0>:d      896:w               {$12.src}
(W)     mov (1|M0)               f1.1<1>:uw    r106.1<0;1,0>:uw                
(W)     send.ugm (1|M0)          r38      r3      null:0  a0.0        0x2240E500           {ExBSO,A@2,$3} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        mul (8|M0)               acc0.0<1>:f   r98.0<1;1,0>:f    r7.0<1;1,0>:f    {Compacted,$12.dst}
        mul (8|M0)               acc1.0<1>:f   r95.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted,$13.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r6.0<1;0>:f       r99.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r94.0<1;1,0>:f    r17.0<1;1,0>:f   {Compacted,$14.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r11.0<1;0>:f      r96.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r5.0<1;0>:f       r100.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r16.0<1;0>:f      r104.0<1>:f     
        mul (8|M0)               acc3.0<1>:f   r70.0<1;1,0>:f    r22.0<1;1,0>:f   {Compacted,$15.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r10.0<1;0>:f      r97.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r4.0<1;0>:f       r101.0<1>:f     
        mul (8|M0)               r47.0<1>:f    r61.0<1;1,0>:f    r27.0<1;1,0>:f   {Compacted,$0.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r15.0<1;0>:f      r66.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r21.0<1;0>:f      r67.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r9.0<1;0>:f       r64.0<1>:f      
        add (8|M0)               acc0.0<1>:f   r90.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mul (8|M0)               r5.0<1>:f     r60.0<1;1,0>:f    r32.0<1;1,0>:f   {Compacted,$1.dst}
        mad (8|M0)               r4.0<1>:f     r47.0<1;0>:f      r26.0<1;0>:f      r65.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r13.0<1>:f    acc2.0<1;0>:f     r14.0<1;0>:f      r59.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r20.0<1;0>:f      r63.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mul (8|M0)               r10.0<1>:f    r52.0<1;1,0>:f    r37.0<1;1,0>:f   {Compacted,$2.dst}
        mad (8|M0)               r9.0<1>:f     r5.0<1;0>:f       r31.0<1;0>:f      r53.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r7.0<1>:f     r4.0<1;0>:f       r25.0<1;0>:f      r51.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r6.0<1>:f     acc3.0<1;0>:f     r19.0<1;0>:f      r50.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r13.0<1;1,0>:f   {Compacted,F@7}
        mul (8|M0)               acc1.0<1>:f   r56.0<1;1,0>:f    r41.0<1;1,0>:f   {Compacted,$3.dst}
        mad (8|M0)               acc2.0<1>:f   r10.0<1;0>:f      r36.0<1;0>:f      r55.0<1>:f       {Compacted,F@6}
        mad (8|M0)               acc3.0<1>:f   r9.0<1;0>:f       r30.0<1;0>:f      r54.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r11.0<1>:f    r7.0<1;0>:f       r24.0<1;0>:f      r48.0<1>:f       {Compacted,F@6}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r6.0<1;1,0>:f    {Compacted,F@6}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r40.0<1;0>:f      r49.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r35.0<1;0>:f      r58.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r29.0<1;0>:f      r57.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r11.0<1;1,0>:f   {Compacted,F@5}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r39.0<1;0>:f      r62.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r34.0<1;0>:f      r69.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc3.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r38.0<1;0>:f      r68.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc2.0<1;1,0>:f 
        add (8|M0)               r90.0<1>:f    acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
(~f1.1) goto (8|M0)                          L17864                  L17864                
L14744:
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        add (8|M0)               r3.0<1>:d     r102.0<1;1,0>:d   r74.2<0;1,0>:d   {Compacted}
        add3 (8|M0)              r8.0<1>:d     r102.0<1;0>:d     r74.2<0;0>:d      128:w              
        add3 (8|M0)              r13.0<1>:d    r102.0<1;0>:d     r74.2<0;0>:d      256:w              
(W)     send.ugm (1|M0)          r4       r3      null:0  a0.0        0x2240E500           {ExBSO,A@3,$4} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r9       r8      null:0  a0.0        0x2240E500           {ExBSO,A@2,$5} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r14      r13     null:0  a0.0        0x2240E500           {ExBSO,A@1,$6} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        add3 (8|M0)              r18.0<1>:d    r102.0<1;0>:d     r74.2<0;0>:d      384:w              
        add3 (8|M0)              r23.0<1>:d    r102.0<1;0>:d     r74.2<0;0>:d      512:w              
(W)     send.ugm (1|M0)          r19      r18     null:0  a0.0        0x2240E500           {ExBSO,A@2,$7} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r24      r23     null:0  a0.0        0x2240E500           {ExBSO,A@1,$8} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        add3 (8|M0)              r28.0<1>:d    r102.0<1;0>:d     r74.2<0;0>:d      640:w              
        add3 (8|M0)              r33.0<1>:d    r102.0<1;0>:d     r74.2<0;0>:d      768:w              
(W)     send.ugm (1|M0)          r29      r28     null:0  a0.0        0x2240E500           {ExBSO,A@2,$9} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r34      r33     null:0  a0.0        0x2240E500           {ExBSO,A@1,$10} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        add3 (8|M0)              r3.0<1>:d     r102.0<1;0>:d     r74.2<0;0>:d      896:w               {$4.src}
(W)     send.ugm (1|M0)          r38      r3      null:0  a0.0        0x2240E500           {ExBSO,A@1,$11} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        mul (8|M0)               acc0.0<1>:f   r98.0<1;1,0>:f    r7.0<1;1,0>:f    {Compacted,$4.dst}
        mul (8|M0)               acc1.0<1>:f   r95.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted,$5.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r6.0<1;0>:f       r99.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r94.0<1;1,0>:f    r17.0<1;1,0>:f   {Compacted,$6.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r11.0<1;0>:f      r96.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r5.0<1;0>:f       r100.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r16.0<1;0>:f      r104.0<1>:f     
        mul (8|M0)               acc3.0<1>:f   r70.0<1;1,0>:f    r22.0<1;1,0>:f   {Compacted,$7.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r10.0<1;0>:f      r97.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r4.0<1;0>:f       r101.0<1>:f     
        mul (8|M0)               r47.0<1>:f    r61.0<1;1,0>:f    r27.0<1;1,0>:f   {Compacted,$8.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r15.0<1;0>:f      r66.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r21.0<1;0>:f      r67.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r9.0<1;0>:f       r64.0<1>:f      
        add (8|M0)               acc0.0<1>:f   r89.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mul (8|M0)               r5.0<1>:f     r60.0<1;1,0>:f    r32.0<1;1,0>:f   {Compacted,$9.dst}
        mad (8|M0)               r4.0<1>:f     r47.0<1;0>:f      r26.0<1;0>:f      r65.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r13.0<1>:f    acc2.0<1;0>:f     r14.0<1;0>:f      r59.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r20.0<1;0>:f      r63.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mul (8|M0)               r10.0<1>:f    r52.0<1;1,0>:f    r37.0<1;1,0>:f   {Compacted,$10.dst}
        mad (8|M0)               r9.0<1>:f     r5.0<1;0>:f       r31.0<1;0>:f      r53.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r7.0<1>:f     r4.0<1;0>:f       r25.0<1;0>:f      r51.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r6.0<1>:f     acc3.0<1;0>:f     r19.0<1;0>:f      r50.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r13.0<1;1,0>:f   {Compacted,F@7}
        mul (8|M0)               acc1.0<1>:f   r56.0<1;1,0>:f    r41.0<1;1,0>:f   {Compacted,$11.dst}
        mad (8|M0)               acc2.0<1>:f   r10.0<1;0>:f      r36.0<1;0>:f      r55.0<1>:f       {Compacted,F@6}
        mad (8|M0)               acc3.0<1>:f   r9.0<1;0>:f       r30.0<1;0>:f      r54.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r11.0<1>:f    r7.0<1;0>:f       r24.0<1;0>:f      r48.0<1>:f       {Compacted,F@6}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r6.0<1;1,0>:f    {Compacted,F@6}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r40.0<1;0>:f      r49.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r35.0<1;0>:f      r58.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r29.0<1;0>:f      r57.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r11.0<1;1,0>:f   {Compacted,F@5}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r39.0<1;0>:f      r62.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r34.0<1;0>:f      r69.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc3.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r38.0<1;0>:f      r68.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc2.0<1;1,0>:f 
        add (8|M0)               r89.0<1>:f    acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
(~f1.0) goto (8|M0)                          L17864                  L17864                
L15528:
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        add (8|M0)               r3.0<1>:d     r102.0<1;1,0>:d   r74.1<0;1,0>:d   {Compacted}
        add3 (8|M0)              r8.0<1>:d     r102.0<1;0>:d     r74.1<0;0>:d      128:w              
        add3 (8|M0)              r13.0<1>:d    r102.0<1;0>:d     r74.1<0;0>:d      256:w              
(W)     send.ugm (1|M0)          r4       r3      null:0  a0.0        0x2240E500           {ExBSO,A@3,$12} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r9       r8      null:0  a0.0        0x2240E500           {ExBSO,A@2,$13} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r14      r13     null:0  a0.0        0x2240E500           {ExBSO,A@1,$14} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        add3 (8|M0)              r18.0<1>:d    r102.0<1;0>:d     r74.1<0;0>:d      384:w              
        add3 (8|M0)              r23.0<1>:d    r102.0<1;0>:d     r74.1<0;0>:d      512:w              
(W)     send.ugm (1|M0)          r19      r18     null:0  a0.0        0x2240E500           {ExBSO,A@2,$15} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r24      r23     null:0  a0.0        0x2240E500           {ExBSO,A@1,$0} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        add3 (8|M0)              r28.0<1>:d    r102.0<1;0>:d     r74.1<0;0>:d      640:w              
        add3 (8|M0)              r33.0<1>:d    r102.0<1;0>:d     r74.1<0;0>:d      768:w              
(W)     send.ugm (1|M0)          r29      r28     null:0  a0.0        0x2240E500           {ExBSO,A@2,$1} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r34      r33     null:0  a0.0        0x2240E500           {ExBSO,A@1,$2} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        add3 (8|M0)              r3.0<1>:d     r102.0<1;0>:d     r74.1<0;0>:d      896:w               {$12.src}
(W)     send.ugm (1|M0)          r38      r3      null:0  a0.0        0x2240E500           {ExBSO,A@1,$3} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        mul (8|M0)               acc0.0<1>:f   r98.0<1;1,0>:f    r7.0<1;1,0>:f    {Compacted,$12.dst}
        mul (8|M0)               acc1.0<1>:f   r95.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted,$13.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r6.0<1;0>:f       r99.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r94.0<1;1,0>:f    r17.0<1;1,0>:f   {Compacted,$14.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r11.0<1;0>:f      r96.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r5.0<1;0>:f       r100.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r16.0<1;0>:f      r104.0<1>:f     
        mul (8|M0)               acc3.0<1>:f   r70.0<1;1,0>:f    r22.0<1;1,0>:f   {Compacted,$15.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r10.0<1;0>:f      r97.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r4.0<1;0>:f       r101.0<1>:f     
        mul (8|M0)               r47.0<1>:f    r61.0<1;1,0>:f    r27.0<1;1,0>:f   {Compacted,$0.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r15.0<1;0>:f      r66.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r21.0<1;0>:f      r67.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r9.0<1;0>:f       r64.0<1>:f      
        add (8|M0)               acc0.0<1>:f   r88.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mul (8|M0)               r5.0<1>:f     r60.0<1;1,0>:f    r32.0<1;1,0>:f   {Compacted,$1.dst}
        mad (8|M0)               r4.0<1>:f     r47.0<1;0>:f      r26.0<1;0>:f      r65.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r13.0<1>:f    acc2.0<1;0>:f     r14.0<1;0>:f      r59.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r20.0<1;0>:f      r63.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mul (8|M0)               r10.0<1>:f    r52.0<1;1,0>:f    r37.0<1;1,0>:f   {Compacted,$2.dst}
        mad (8|M0)               r9.0<1>:f     r5.0<1;0>:f       r31.0<1;0>:f      r53.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r7.0<1>:f     r4.0<1;0>:f       r25.0<1;0>:f      r51.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r6.0<1>:f     acc3.0<1;0>:f     r19.0<1;0>:f      r50.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r13.0<1;1,0>:f   {Compacted,F@7}
        mul (8|M0)               acc1.0<1>:f   r56.0<1;1,0>:f    r41.0<1;1,0>:f   {Compacted,$3.dst}
        mad (8|M0)               acc2.0<1>:f   r10.0<1;0>:f      r36.0<1;0>:f      r55.0<1>:f       {Compacted,F@6}
        mad (8|M0)               acc3.0<1>:f   r9.0<1;0>:f       r30.0<1;0>:f      r54.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r11.0<1>:f    r7.0<1;0>:f       r24.0<1;0>:f      r48.0<1>:f       {Compacted,F@6}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r6.0<1;1,0>:f    {Compacted,F@6}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r40.0<1;0>:f      r49.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r35.0<1;0>:f      r58.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r29.0<1;0>:f      r57.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r11.0<1;1,0>:f   {Compacted,F@5}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r39.0<1;0>:f      r62.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r34.0<1;0>:f      r69.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc3.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r38.0<1;0>:f      r68.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc2.0<1;1,0>:f 
        add (8|M0)               r88.0<1>:f    acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
(~f0.1) goto (8|M0)                          L17864                  L17864                
L16312:
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        add (8|M0)               r3.0<1>:d     r102.0<1;1,0>:d   r74.0<0;1,0>:d   {Compacted}
        add3 (8|M0)              r8.0<1>:d     r102.0<1;0>:d     r74.0<0;0>:d      128:w              
        add3 (8|M0)              r13.0<1>:d    r102.0<1;0>:d     r74.0<0;0>:d      256:w              
(W)     send.ugm (1|M0)          r4       r3      null:0  a0.0        0x2240E500           {ExBSO,A@3,$4} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r9       r8      null:0  a0.0        0x2240E500           {ExBSO,A@2,$5} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r14      r13     null:0  a0.0        0x2240E500           {ExBSO,A@1,$6} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        add3 (8|M0)              r18.0<1>:d    r102.0<1;0>:d     r74.0<0;0>:d      384:w              
        add3 (8|M0)              r23.0<1>:d    r102.0<1;0>:d     r74.0<0;0>:d      512:w              
(W)     send.ugm (1|M0)          r19      r18     null:0  a0.0        0x2240E500           {ExBSO,A@2,$7} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r24      r23     null:0  a0.0        0x2240E500           {ExBSO,A@1,$8} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        add3 (8|M0)              r28.0<1>:d    r102.0<1;0>:d     r74.0<0;0>:d      640:w              
        add3 (8|M0)              r33.0<1>:d    r102.0<1;0>:d     r74.0<0;0>:d      768:w              
(W)     send.ugm (1|M0)          r29      r28     null:0  a0.0        0x2240E500           {ExBSO,A@2,$9} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r34      r33     null:0  a0.0        0x2240E500           {ExBSO,A@1,$10} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        add3 (8|M0)              r3.0<1>:d     r102.0<1;0>:d     r74.0<0;0>:d      896:w               {$4.src}
(W)     send.ugm (1|M0)          r38      r3      null:0  a0.0        0x2240E500           {ExBSO,A@1,$11} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        mul (8|M0)               acc0.0<1>:f   r98.0<1;1,0>:f    r7.0<1;1,0>:f    {Compacted,$4.dst}
        mul (8|M0)               acc1.0<1>:f   r95.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted,$5.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r6.0<1;0>:f       r99.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r94.0<1;1,0>:f    r17.0<1;1,0>:f   {Compacted,$6.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r11.0<1;0>:f      r96.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r5.0<1;0>:f       r100.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r16.0<1;0>:f      r104.0<1>:f     
        mul (8|M0)               acc3.0<1>:f   r70.0<1;1,0>:f    r22.0<1;1,0>:f   {Compacted,$7.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r10.0<1;0>:f      r97.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r4.0<1;0>:f       r101.0<1>:f     
        mul (8|M0)               r47.0<1>:f    r61.0<1;1,0>:f    r27.0<1;1,0>:f   {Compacted,$8.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r15.0<1;0>:f      r66.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r21.0<1;0>:f      r67.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r9.0<1;0>:f       r64.0<1>:f      
        add (8|M0)               acc0.0<1>:f   r87.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mul (8|M0)               r5.0<1>:f     r60.0<1;1,0>:f    r32.0<1;1,0>:f   {Compacted,$9.dst}
        mad (8|M0)               r4.0<1>:f     r47.0<1;0>:f      r26.0<1;0>:f      r65.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r13.0<1>:f    acc2.0<1;0>:f     r14.0<1;0>:f      r59.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r20.0<1;0>:f      r63.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mul (8|M0)               r10.0<1>:f    r52.0<1;1,0>:f    r37.0<1;1,0>:f   {Compacted,$10.dst}
        mad (8|M0)               r9.0<1>:f     r5.0<1;0>:f       r31.0<1;0>:f      r53.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r7.0<1>:f     r4.0<1;0>:f       r25.0<1;0>:f      r51.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r6.0<1>:f     acc3.0<1;0>:f     r19.0<1;0>:f      r50.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r13.0<1;1,0>:f   {Compacted,F@7}
        mul (8|M0)               acc1.0<1>:f   r56.0<1;1,0>:f    r41.0<1;1,0>:f   {Compacted,$11.dst}
        mad (8|M0)               acc2.0<1>:f   r10.0<1;0>:f      r36.0<1;0>:f      r55.0<1>:f       {Compacted,F@6}
        mad (8|M0)               acc3.0<1>:f   r9.0<1;0>:f       r30.0<1;0>:f      r54.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r11.0<1>:f    r7.0<1;0>:f       r24.0<1;0>:f      r48.0<1>:f       {Compacted,F@6}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r6.0<1;1,0>:f    {Compacted,F@6}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r40.0<1;0>:f      r49.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r35.0<1;0>:f      r58.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r29.0<1;0>:f      r57.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r11.0<1;1,0>:f   {Compacted,F@5}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r39.0<1;0>:f      r62.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r34.0<1;0>:f      r69.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc3.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r38.0<1;0>:f      r68.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc2.0<1;1,0>:f 
        add (8|M0)               r87.0<1>:f    acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
(~f0.0) goto (8|M0)                          L17864                  L17864                
L17096:
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        add (8|M0)               r3.0<1>:d     r102.0<1;1,0>:d   r103.3<0;1,0>:d  {Compacted}
        add3 (8|M0)              r8.0<1>:d     r102.0<1;0>:d     r103.3<0;0>:d     128:w              
        add3 (8|M0)              r13.0<1>:d    r102.0<1;0>:d     r103.3<0;0>:d     256:w              
(W)     send.ugm (1|M0)          r4       r3      null:0  a0.0        0x2240E500           {ExBSO,A@3,$12} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r9       r8      null:0  a0.0        0x2240E500           {ExBSO,A@2,$13} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r14      r13     null:0  a0.0        0x2240E500           {ExBSO,A@1,$14} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        add3 (8|M0)              r18.0<1>:d    r102.0<1;0>:d     r103.3<0;0>:d     384:w              
        add3 (8|M0)              r23.0<1>:d    r102.0<1;0>:d     r103.3<0;0>:d     512:w              
(W)     send.ugm (1|M0)          r19      r18     null:0  a0.0        0x2240E500           {ExBSO,A@2,$15} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r24      r23     null:0  a0.0        0x2240E500           {ExBSO,A@1,$0} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        add3 (8|M0)              r28.0<1>:d    r102.0<1;0>:d     r103.3<0;0>:d     640:w              
        add3 (8|M0)              r33.0<1>:d    r102.0<1;0>:d     r103.3<0;0>:d     768:w              
(W)     send.ugm (1|M0)          r29      r28     null:0  a0.0        0x2240E500           {ExBSO,A@2,$1} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r34      r33     null:0  a0.0        0x2240E500           {ExBSO,A@1,$2} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        add3 (8|M0)              r3.0<1>:d     r102.0<1;0>:d     r103.3<0;0>:d     896:w               {$12.src}
(W)     send.ugm (1|M0)          r38      r3      null:0  a0.0        0x2240E500           {ExBSO,A@1,$3} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        mul (8|M0)               acc0.0<1>:f   r98.0<1;1,0>:f    r7.0<1;1,0>:f    {Compacted,$12.dst}
        mul (8|M0)               acc1.0<1>:f   r95.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted,$13.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r6.0<1;0>:f       r99.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r94.0<1;1,0>:f    r17.0<1;1,0>:f   {Compacted,$14.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r11.0<1;0>:f      r96.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r5.0<1;0>:f       r100.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r16.0<1;0>:f      r104.0<1>:f     
        mul (8|M0)               acc3.0<1>:f   r70.0<1;1,0>:f    r22.0<1;1,0>:f   {Compacted,$15.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r10.0<1;0>:f      r97.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r4.0<1;0>:f       r101.0<1>:f     
        mul (8|M0)               r47.0<1>:f    r61.0<1;1,0>:f    r27.0<1;1,0>:f   {Compacted,$0.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r15.0<1;0>:f      r66.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r21.0<1;0>:f      r67.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r9.0<1;0>:f       r64.0<1>:f      
        add (8|M0)               acc0.0<1>:f   r86.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mul (8|M0)               r5.0<1>:f     r60.0<1;1,0>:f    r32.0<1;1,0>:f   {Compacted,$1.dst}
        mad (8|M0)               r4.0<1>:f     r47.0<1;0>:f      r26.0<1;0>:f      r65.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r13.0<1>:f    acc2.0<1;0>:f     r14.0<1;0>:f      r59.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r20.0<1;0>:f      r63.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mul (8|M0)               r10.0<1>:f    r52.0<1;1,0>:f    r37.0<1;1,0>:f   {Compacted,$2.dst}
        mad (8|M0)               r9.0<1>:f     r5.0<1;0>:f       r31.0<1;0>:f      r53.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r7.0<1>:f     r4.0<1;0>:f       r25.0<1;0>:f      r51.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r6.0<1>:f     acc3.0<1;0>:f     r19.0<1;0>:f      r50.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r13.0<1;1,0>:f   {Compacted,F@7}
        mul (8|M0)               acc1.0<1>:f   r56.0<1;1,0>:f    r41.0<1;1,0>:f   {Compacted,$3.dst}
        mad (8|M0)               acc2.0<1>:f   r10.0<1;0>:f      r36.0<1;0>:f      r55.0<1>:f       {Compacted,F@6}
        mad (8|M0)               acc3.0<1>:f   r9.0<1;0>:f       r30.0<1;0>:f      r54.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r11.0<1>:f    r7.0<1;0>:f       r24.0<1;0>:f      r48.0<1>:f       {Compacted,F@6}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r6.0<1;1,0>:f    {Compacted,F@6}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r40.0<1;0>:f      r49.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r35.0<1;0>:f      r58.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r29.0<1;0>:f      r57.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r11.0<1;1,0>:f   {Compacted,F@5}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r39.0<1;0>:f      r62.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r34.0<1;0>:f      r69.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc3.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r38.0<1;0>:f      r68.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc2.0<1;1,0>:f 
        add (8|M0)               r86.0<1>:f    acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
L17864:
        join (8|M0)                          L17992                                
L17880:
(W)     add (1|M0)               r103.0<1>:d   r103.0<0;1,0>:d   1:w               {Compacted}
(W)     addc (1|M0)              r2.0<1>:ud    r75.7<0;1,0>:ud   0xB0:ud              {AccWrEn,A@1}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r103.0<0;1,0>:ud  r103.4<0;1,0>:ud {I@2}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r75.5<1>:ud   r3.0<0;1,0>:ud    r75.5<0;1,0>:ud  {I@1}
(~f1.1) goto (8|M0)                          L17992                  L17992                
L17960:
(W)     mov (1|M0)               r75.7<1>:d    r2.0<0;1,0>:d                   
(W)     jmpi                                 L1472                                
L17992:
        join (8|M0)                          L22424                                
L18008:
(W)     shl (1|M0)               r2.5<1>:d     r103.5<0;1,0>:d   2:w              
(W)     add (1|M0)               r4.0<1>:d     r103.5<0;1,0>:d   -r2.2<0;1,0>:d  
(W)     addc (1|M0)              r7.0<1>:ud    r2.5<0;1,0>:ud    r1.4<0;1,0>:ud   {AccWrEn,I@2}
(W)     shr (1|M0)               r2.6<1>:ud    r103.5<0;1,0>:ud  30:w              
(W)     shl (1|M0)               r4.1<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r2.3<0;1,0>:d     0:w              
(W)     add3 (1|M0)              r3.1<1>:ud    r3.0<0;0>:ud      r2.6<0;0>:ud      r1.5<0>:ud       {I@2}
(W)     addc (1|M0)              r3.0<1>:ud    r4.1<0;1,0>:ud    r1.6<0;1,0>:ud   {AccWrEn}
(W)     shr (1|M0)               r5.0<1>:ud    r4.0<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r103.0<1>:ud  r6.0<0;0>:ud      r5.0<0;0>:ud      r1.7<0>:ud       {I@1}
(f1.1)  goto (8|M0)                          L22424                  L22424                
L18192:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r103.5<0;1,0>:ud  r2.2<0;1,0>:ud  
        cmp (8|M0)    (eq)f1.1   null<1>:w     r73.0<0;1,0>:w    r73.0<0;1,0>:w              
(W)     add (1|M0)               r2.5<1>:d     r2.1<0;1,0>:d     -r2.2<0;1,0>:d  
(W&f1.0) sel (1|M0)              r105.6<1>:d   r7.0<0;1,0>:d     r3.0<0;1,0>:d   
(W&f1.0) sel (1|M0)              r105.5<1>:d   r3.1<0;1,0>:d     r103.0<0;1,0>:d  {I@6}
(W)     mov (8|M0)               r3.0<1>:f     0.0:f                               {Compacted,A@1}
        mov (8|M0)               r3.0<1>:f     r78.0<1;1,0>:f                   {Compacted}
(W&f1.0) sel (1|M0)              r105.4<1>:d   r2.2<0;1,0>:d     r2.5<0;1,0>:d   
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {F@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r5.4<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r5.5<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r2.0<1>:f     r5.4<0;1,0>:f     r5.5<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L18448                  L18448                
L18400:
(W)     mov (1|M0)               r4.0<2>:d     r105.6<0;1,0>:d                 
(W)     mov (1|M0)               r4.1<2>:d     r105.5<0;1,0>:d                 
(W)     send.ugm (1|M0)          null     r4      r2:1    0x0            0x02008584           {A@1,$4} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L18448:
        join (8|M0)                          L22424                                
L18464:
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r2.3<0;1,0>:d     1:w              
(f1.0)  goto (8|M0)                          L22424                  L22424                
L18496:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r79.0<1;1,0>:ud                 
        sync.nop                             null                             {Compacted,$4.src}
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.5<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.6<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r8.0<1>:f     r2.5<0;1,0>:f     r2.6<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L18728                  L18728                
L18632:
(W)     shl (1|M0)               r2.5<1>:d     r105.4<0;1,0>:d   2:w               {F@1}
(W)     shr (1|M0)               r2.6<1>:ud    r105.4<0;1,0>:ud  30:w              
(W)     addc (1|M0)              r3.0<1>:ud    r105.6<0;1,0>:ud  r2.5<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r6.1<2>:ud    r4.0<0;0>:ud      r105.5<0;0>:ud    r2.6<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r6      r8:1    0x0            0x02008584           {A@1,$5} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L18728:
        join (8|M0)                          L22424                                
L18744:
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r2.3<0;1,0>:ud    0x2:uw             
(~f0.1) goto (8|M0)                          L22424                  L22424                
L18776:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r80.0<1;1,0>:ud                 
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.5<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.6<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
        sync.nop                             null                             {Compacted,$5.src}
(W)     add (1|M0)               r8.0<1>:f     r2.5<0;1,0>:f     r2.6<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L18992                  L18992                
L18912:
(W)     shl (1|M0)               r2.5<1>:d     r105.4<0;1,0>:d   3:w               {F@1}
(W)     addc (1|M0)              r3.0<1>:ud    r105.6<0;1,0>:ud  r2.5<0;1,0>:ud   {AccWrEn,I@1}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r105.5<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0)          null     r6      r8:1    0x0            0x02008584           {A@1,$6} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L18992:
        join (8|M0)                          L22424                                
L19008:
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r2.3<0;1,0>:d     3:w              
(f0.0)  goto (8|M0)                          L22424                  L22424                
L19040:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r81.0<1;1,0>:ud                 
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.5<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.6<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
        sync.nop                             null                             {Compacted,$6.src}
(W)     add (1|M0)               r8.0<1>:f     r2.5<0;1,0>:f     r2.6<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L19256                  L19256                
L19176:
(W)     mul (1|M0)               r2.5<1>:d     r105.4<0;1,0>:d   12:w               {F@1}
(W)     addc (1|M0)              r3.0<1>:ud    r105.6<0;1,0>:ud  r2.5<0;1,0>:ud   {AccWrEn,I@1}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r105.5<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0)          null     r6      r8:1    0x0            0x02008584           {A@1,$7} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L19256:
        join (8|M0)                          L22424                                
L19272:
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r2.3<0;1,0>:ud    0x4:uw             
(~f1.0) goto (8|M0)                          L22424                  L22424                
L19304:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r82.0<1;1,0>:ud                 
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.5<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.6<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
        sync.nop                             null                             {Compacted,$7.src}
(W)     add (1|M0)               r8.0<1>:f     r2.5<0;1,0>:f     r2.6<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L19520                  L19520                
L19440:
(W)     shl (1|M0)               r2.5<1>:d     r105.4<0;1,0>:d   4:w               {F@1}
(W)     addc (1|M0)              r3.0<1>:ud    r105.6<0;1,0>:ud  r2.5<0;1,0>:ud   {AccWrEn,I@1}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r105.5<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0)          null     r6      r8:1    0x0            0x02008584           {A@1,$8} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L19520:
        join (8|M0)                          L22424                                
L19536:
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r2.3<0;1,0>:d     5:w              
(f0.1)  goto (8|M0)                          L22424                  L22424                
L19568:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r83.0<1;1,0>:ud                 
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.5<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.6<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
        sync.nop                             null                             {Compacted,$8.src}
(W)     add (1|M0)               r8.0<1>:f     r2.5<0;1,0>:f     r2.6<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L19784                  L19784                
L19704:
(W)     mul (1|M0)               r2.5<1>:d     r105.4<0;1,0>:d   20:w               {F@1}
(W)     addc (1|M0)              r3.0<1>:ud    r105.6<0;1,0>:ud  r2.5<0;1,0>:ud   {AccWrEn,I@1}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r105.5<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0)          null     r6      r8:1    0x0            0x02008584           {A@1,$9} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L19784:
        join (8|M0)                          L22424                                
L19800:
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r2.3<0;1,0>:ud    0x6:uw             
(~f0.0) goto (8|M0)                          L22424                  L22424                
L19832:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r84.0<1;1,0>:ud                 
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.5<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.6<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
        sync.nop                             null                             {Compacted,$9.src}
(W)     add (1|M0)               r8.0<1>:f     r2.5<0;1,0>:f     r2.6<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L20048                  L20048                
L19968:
(W)     mul (1|M0)               r2.5<1>:d     r105.4<0;1,0>:d   24:w               {F@1}
(W)     addc (1|M0)              r3.0<1>:ud    r105.6<0;1,0>:ud  r2.5<0;1,0>:ud   {AccWrEn,I@1}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r105.5<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0)          null     r6      r8:1    0x0            0x02008584           {A@1,$10} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L20048:
        join (8|M0)                          L22424                                
L20064:
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r2.3<0;1,0>:d     7:w              
(f1.0)  goto (8|M0)                          L22424                  L22424                
L20096:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r85.0<1;1,0>:ud                 
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.5<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.6<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
        sync.nop                             null                             {Compacted,$10.src}
(W)     add (1|M0)               r8.0<1>:f     r2.5<0;1,0>:f     r2.6<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L20312                  L20312                
L20232:
(W)     mul (1|M0)               r2.5<1>:d     r105.4<0;1,0>:d   28:w               {F@1}
(W)     addc (1|M0)              r3.0<1>:ud    r105.6<0;1,0>:ud  r2.5<0;1,0>:ud   {AccWrEn,I@1}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r105.5<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0)          null     r6      r8:1    0x0            0x02008584           {A@1,$11} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L20312:
        join (8|M0)                          L22424                                
L20328:
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r2.3<0;1,0>:ud    0x8:uw             
(~f0.1) goto (8|M0)                          L22424                  L22424                
L20360:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r93.0<1;1,0>:ud                 
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.5<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.6<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
        sync.nop                             null                             {Compacted,$11.src}
(W)     add (1|M0)               r8.0<1>:f     r2.5<0;1,0>:f     r2.6<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L20576                  L20576                
L20496:
(W)     shl (1|M0)               r2.5<1>:d     r105.4<0;1,0>:d   5:w               {F@1}
(W)     addc (1|M0)              r3.0<1>:ud    r105.6<0;1,0>:ud  r2.5<0;1,0>:ud   {AccWrEn,I@1}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r105.5<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0)          null     r6      r8:1    0x0            0x02008584           {A@1,$12} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L20576:
        join (8|M0)                          L22424                                
L20592:
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r2.3<0;1,0>:d     9:w              
(f0.0)  goto (8|M0)                          L22424                  L22424                
L20624:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r92.0<1;1,0>:ud                 
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.5<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.6<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
        sync.nop                             null                             {Compacted,$12.src}
(W)     add (1|M0)               r8.0<1>:f     r2.5<0;1,0>:f     r2.6<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L20840                  L20840                
L20760:
(W)     mul (1|M0)               r2.5<1>:d     r105.4<0;1,0>:d   36:w               {F@1}
(W)     addc (1|M0)              r3.0<1>:ud    r105.6<0;1,0>:ud  r2.5<0;1,0>:ud   {AccWrEn,I@1}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r105.5<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0)          null     r6      r8:1    0x0            0x02008584           {A@1,$13} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L20840:
        join (8|M0)                          L22424                                
L20856:
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r2.3<0;1,0>:ud    0xA:uw             
(~f1.0) goto (8|M0)                          L22424                  L22424                
L20888:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r91.0<1;1,0>:ud                 
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.5<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.6<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
        sync.nop                             null                             {Compacted,$13.src}
(W)     add (1|M0)               r8.0<1>:f     r2.5<0;1,0>:f     r2.6<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L21104                  L21104                
L21024:
(W)     mul (1|M0)               r2.5<1>:d     r105.4<0;1,0>:d   40:w               {F@1}
(W)     addc (1|M0)              r3.0<1>:ud    r105.6<0;1,0>:ud  r2.5<0;1,0>:ud   {AccWrEn,I@1}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r105.5<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0)          null     r6      r8:1    0x0            0x02008584           {A@1,$14} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L21104:
        join (8|M0)                          L22424                                
L21120:
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r2.3<0;1,0>:d     11:w              
(f0.1)  goto (8|M0)                          L22424                  L22424                
L21152:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r90.0<1;1,0>:ud                 
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.5<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.6<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
        sync.nop                             null                             {Compacted,$14.src}
(W)     add (1|M0)               r8.0<1>:f     r2.5<0;1,0>:f     r2.6<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L21368                  L21368                
L21288:
(W)     mul (1|M0)               r2.5<1>:d     r105.4<0;1,0>:d   44:w               {F@1}
(W)     addc (1|M0)              r3.0<1>:ud    r105.6<0;1,0>:ud  r2.5<0;1,0>:ud   {AccWrEn,I@1}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r105.5<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0)          null     r6      r8:1    0x0            0x02008584           {A@1,$15} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L21368:
        join (8|M0)                          L22424                                
L21384:
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r2.3<0;1,0>:ud    0xC:uw             
(~f0.0) goto (8|M0)                          L22424                  L22424                
L21416:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r89.0<1;1,0>:ud                 
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.5<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.6<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
        sync.nop                             null                             {Compacted,$15.src}
(W)     add (1|M0)               r8.0<1>:f     r2.5<0;1,0>:f     r2.6<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L21632                  L21632                
L21552:
(W)     mul (1|M0)               r2.5<1>:d     r105.4<0;1,0>:d   48:w               {F@1}
(W)     addc (1|M0)              r3.0<1>:ud    r105.6<0;1,0>:ud  r2.5<0;1,0>:ud   {AccWrEn,I@1}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r105.5<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0)          null     r6      r8:1    0x0            0x02008584           {A@1,$0} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L21632:
        join (8|M0)                          L22424                                
L21648:
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r2.3<0;1,0>:d     13:w              
(f1.0)  goto (8|M0)                          L22424                  L22424                
L21680:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r88.0<1;1,0>:ud                 
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.5<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.6<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
        sync.nop                             null                             {Compacted,$0.src}
(W)     add (1|M0)               r8.0<1>:f     r2.5<0;1,0>:f     r2.6<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L21896                  L21896                
L21816:
(W)     mul (1|M0)               r2.5<1>:d     r105.4<0;1,0>:d   52:w               {F@1}
(W)     addc (1|M0)              r3.0<1>:ud    r105.6<0;1,0>:ud  r2.5<0;1,0>:ud   {AccWrEn,I@1}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r105.5<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0)          null     r6      r8:1    0x0            0x02008584           {A@1,$1} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L21896:
        join (8|M0)                          L22424                                
L21912:
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r2.3<0;1,0>:ud    0xE:uw             
(~f0.1) goto (8|M0)                          L22424                  L22424                
L21944:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r87.0<1;1,0>:ud                 
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.5<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.6<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
        sync.nop                             null                             {Compacted,$1.src}
(W)     add (1|M0)               r8.0<1>:f     r2.5<0;1,0>:f     r2.6<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L22160                  L22160                
L22080:
(W)     mul (1|M0)               r2.5<1>:d     r105.4<0;1,0>:d   56:w               {F@1}
(W)     addc (1|M0)              r3.0<1>:ud    r105.6<0;1,0>:ud  r2.5<0;1,0>:ud   {AccWrEn,I@1}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r105.5<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0)          null     r6      r8:1    0x0            0x02008584           {A@1,$2} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L22160:
        join (8|M0)                          L22424                                
L22176:
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r2.3<0;1,0>:d     15:w              
(f0.0)  goto (8|M0)                          L22424                  L22424                
L22208:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r86.0<1;1,0>:ud                 
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.5<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.6<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
        sync.nop                             null                             {Compacted,$2.src}
(W)     add (1|M0)               r8.0<1>:f     r2.5<0;1,0>:f     r2.6<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L22424                  L22424                
L22344:
(W)     mul (1|M0)               r2.5<1>:d     r105.4<0;1,0>:d   60:w               {F@1}
(W)     addc (1|M0)              r3.0<1>:ud    r105.6<0;1,0>:ud  r2.5<0;1,0>:ud   {AccWrEn,I@1}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r105.5<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0)          null     r6      r8:1    0x0            0x02008584           {A@1,$3} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L22424:
        join (8|M0)                          L22440                                
L22440:
(W)     mov (8|M0)               r127.0<1>:f   r73.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L22464:
(W)     mov (16|M0)              null<1>:ud    0xA868B7CA:ud                             
(W)     mov (16|M0)              null<1>:ud    0xC63479C4:ud                             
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
