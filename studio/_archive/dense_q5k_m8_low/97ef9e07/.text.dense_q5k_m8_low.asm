// Fused HC down epilogue: unchanged subgroup dot reduction, then scale and IEEE SiLU.
// Output stores are scalar per native SIMD8 thread: make their lane predicate uniform.
// The scalar math uses hc_low arithmetic, including exp range handling and division.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r73.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     shl (1|M0)               r2.2<1>:d     r73.1<0;1,0>:d    4:w               {A@1}
(W)     add (1|M0)               r74.0<1>:d    r73.8<0;1,0>:ub   r2.2<0;1,0>:d    {I@1}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r74.0<0;1,0>:ud   r1.7<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L19152                  L19152                
L176:
(W)     shr (1|M0)               r74.1<1>:ud   r1.6<0;1,0>:ud    8:w              
(W)     mov (8|M0)               r75.0<1>:w    0x76543210:v                              
(W)     mul (1|M0)               acc0.0<1>:ud  r74.0<0;1,0>:ud   r74.2<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r74.0<0;1,0>:ud   r74.1<0;1,0>:ud  {AccWrEn}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r74.1<0;1,0>:d    0:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               r2.2<1>:d     r4.0<0;1,0>:d     0xB0:uw              {I@3}
(W)     mul (1|M0)               acc0.0<1>:ud  r3.0<0;1,0>:ud    0xB0:uw              {I@2}
(W)     mach (1|M0)              r6.0<1>:ud    r3.0<0;1,0>:ud    0xB0:ud              {AccWrEn}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r7.0<1>:d     r6.0<0;1,0>:d     r2.2<0;1,0>:d    {Compacted,I@2}
(W)     addc (1|M0)              r76.0<1>:ud   r5.0<0;1,0>:ud    r1.2<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r74.2<1>:ud   r8.0<0;0>:ud      r7.0<0;0>:ud      r1.3<0>:ud       {I@1}
(~f0.0) goto (8|M0)                          L496                  L496                
L384:
        mov (8|M0)               r77.0<1>:ud   0x0:ud                             
        mov (8|M0)               r78.0<1>:ud   0x0:ud                             
        mov (8|M0)               r79.0<1>:ud   0x0:ud                             
        mov (8|M0)               r80.0<1>:ud   0x0:ud                             
        mov (8|M0)               r81.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r82.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r83.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r84.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L496                  L13440                
L496:
        join (8|M0)                          L13440                                
L512:
(W)     mul (1|M0)               acc0.0<1>:ud  r1.6<0;1,0>:ud    0xC:uw             
        shl (8|M0)               r3.0<1>:w     r75.0<1;1,0>:w    2:w              
(W)     mach (1|M0)              r4.0<1>:ud    r1.6<0;1,0>:ud    0xC:ud              {AccWrEn}
        mov (8|M0)               r85.0<1>:d    r3.0<1;1,0>:uw                   {I@2}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r1.6<0;1,0>:ud    0x14:uw             
(W)     mach (1|M0)              r6.0<1>:ud    r1.6<0;1,0>:ud    0x14:ud              {AccWrEn}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r2.0<0;1,0>:ud    0x1:uw             
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r1.6<0;1,0>:ud    0x18:uw             
(W)     mach (1|M0)              r8.0<1>:ud    r1.6<0;1,0>:ud    0x18:ud              {AccWrEn}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r2.0<0;1,0>:ud    0x2:uw             
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r1.6<0;1,0>:ud    0x1C:uw             
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r2.0<0;1,0>:ud    0x3:uw             
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r2.0<0;1,0>:ud    0x4:uw             
(W)     mov (1|M0)               r75.6<1>:d    r4.0<0;1,0>:d                   
(W)     mach (1|M0)              r4.0<1>:ud    r1.6<0;1,0>:ud    0x1C:ud              {AccWrEn}
(W)     mov (1|M0)               r75.5<1>:ud   r3.0<0;1,0>:ud                  
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r74.3<1>:d    r1.0<0;1,0>:d                   
(W)     mov (1|M0)               r74.4<1>:d    r1.1<0;1,0>:d                   
(W)     shl (1|M0)               r74.5<1>:d    r1.6<0;1,0>:d     2:w              
(W)     shr (1|M0)               r74.6<1>:ud   r1.6<0;1,0>:ud    30:w              
(W)     shl (1|M0)               r74.7<1>:d    r1.6<0;1,0>:d     3:w              
(W)     shr (1|M0)               r75.4<1>:ud   r1.6<0;1,0>:ud    29:w              
(W)     shl (1|M0)               r75.7<1>:d    r1.6<0;1,0>:d     4:w              
(W)     shr (1|M0)               r76.1<1>:ud   r1.6<0;1,0>:ud    28:w              
(W)     mov (1|M0)               r86.0<1>:d    16:w                              
(W)     mov (1|M0)               r86.1<1>:d    48:w                              
(W)     mov (1|M0)               r86.2<1>:d    15:w                              
        mov (8|M0)               r77.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r78.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r79.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r80.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r81.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r82.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r83.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r84.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r86.3<1>:d    0:w                              
(W)     mov (1|M0)               r86.4<1>:d    r76.0<0;1,0>:d                  
(W)     mov (1|M0)               r76.3<1>:d    r6.0<0;1,0>:d                   
(W)     mov (1|M0)               r76.2<1>:ud   r5.0<0;1,0>:ud                  
(W)     mov (1|M0)               r122.7<1>:uw  f1.1<0;1,0>:uw                  
(W)     mov (1|M0)               r76.5<1>:d    r8.0<0;1,0>:d                   
(W)     mov (1|M0)               r76.4<1>:ud   r7.0<0;1,0>:ud                  
(W)     mov (1|M0)               r122.6<1>:uw  f1.0<0;1,0>:uw                   {Compacted}
(W)     mov (1|M0)               r122.5<1>:uw  f0.1<0;1,0>:uw                  
(W)     mov (1|M0)               r122.4<1>:uw  f0.0<0;1,0>:uw                   {Compacted}
(W)     mov (1|M0)               r76.7<1>:d    r4.0<0;1,0>:d                   
(W)     mov (1|M0)               r76.6<1>:ud   r3.0<0;1,0>:ud                  
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r2.0<0;1,0>:ud    0x5:uw             
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r2.0<0;1,0>:ud    0x6:uw             
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r2.0<0;1,0>:ud    0x7:uw             
L1264:
(W)     shl (1|M0)               r2.2<1>:d     r86.3<0;1,0>:d    8:w              
(W)     mov (1|M0)               r26.0<2>:d    r86.4<0;1,0>:d                  
        addc (8|M0)              r3.0<1>:ud    r85.0<1;1,0>:ud   r2.2<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     mov (1|M0)               r26.1<2>:d    r74.2<0;1,0>:d                  
        shl (8|M0)               r4.0<1>:d     r3.0<1;1,0>:d     2:w               {Compacted,I@2}
        shl (8|M0)               r5.0<1>:d     acc0.0<1;1,0>:d   2:w              
        shr (8|M0)               r3.0<1>:ud    r3.0<1;1,0>:ud    30:w              
        addc (8|M0)              r87.0<1>:ud   r4.0<1;1,0>:ud    r74.3<0;1,0>:ud  {AccWrEn,Compacted,I@3}
        or (8|M0)                r5.0<1>:d     r5.0<1;1,0>:d     r3.0<1;1,0>:d    {Compacted,I@2}
(W)     send.ugm (1|M0)          r28      r26     null:0  0x0            0x0210B580           {$1} // wr:1+0, rd:1; load.ugm.d32x4t.a64
        add3 (8|M0)              r88.0<1>:ud   acc0.0<1;0>:ud    r5.0<1;0>:ud      r74.4<0>:ud      {I@1}
        addc (8|M0)              r6.0<1>:ud    r87.0<1;1,0>:ud   0x80:ud              {AccWrEn,Compacted}
        mov (8|M0)               r30.0<2>:d    r87.0<1;1,0>:d                  
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r8.0<1>:ud    r87.0<1;1,0>:ud   0x100:ud              {AccWrEn,Compacted}
        mov (8|M0)               r30.1<2>:d    r88.0<1;1,0>:d                   {I@5}
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r10.0<1>:ud   r87.0<1;1,0>:ud   0x180:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r32      r30     null:0  0x0            0x04403580           {A@3,$2} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r12.0<1>:ud   r87.0<1;1,0>:ud   0x200:ud              {AccWrEn,Compacted}
        add (8|M0)               r36.1<2>:ud   r7.0<1;1,0>:ud    r88.0<1;1,0>:ud  {Compacted}
        mov (8|M0)               r13.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r14.0<1>:ud   r87.0<1;1,0>:ud   0x280:ud              {AccWrEn,Compacted}
        mov (8|M0)               r36.0<2>:d    r6.0<1;1,0>:d                   
        mov (8|M0)               r3.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r4.0<1>:ud    r87.0<1;1,0>:ud   0x300:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r38      r36     null:0  0x0            0x04403580           {A@3,$3} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r5.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r15.0<1>:ud   r87.0<1;1,0>:ud   0x380:ud              {AccWrEn,Compacted}
        add (8|M0)               r42.1<2>:ud   r9.0<1;1,0>:ud    r88.0<1;1,0>:ud  {Compacted}
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r17.0<1>:ud   r86.4<0;1,0>:ud   0x30:ud              {AccWrEn}
        mov (8|M0)               r42.0<2>:d    r8.0<1;1,0>:d                   
(W)     mov (1|M0)               r18.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r19.0<1>:ud   r86.4<0;1,0>:ud   0x10:ud              {AccWrEn}
(W)     mov (1|M0)               r2.2<2>:d     r17.0<0;1,0>:d                   {I@4}
(W)     add (1|M0)               r2.3<2>:ud    r18.0<0;1,0>:ud   r74.2<0;1,0>:ud  {I@3}
(W)     mov (1|M0)               r20.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r19.2<2>:d    r19.0<0;1,0>:d                   {I@4}
(W)     mov (2|M0)               r21.0<1>:ud   r2.2<1;1,0>:ud                   {I@3}
(W)     add (1|M0)               r19.3<2>:ud   r20.0<0;1,0>:ud   r74.2<0;1,0>:ud  {I@3}
(W)     send.ugm (1|M0)          r22      r21     null:0  0x0            0x0240E580           {A@2,$4} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     mov (2|M0)               r27.0<1>:ud   r19.2<1;1,0>:ud                  {I@1}
        send.ugm (8|M0)          r44      r42     null:0  0x0            0x04403580           {$5} // wr:2+0, rd:4; load.ugm.d32x4.a64
(W)     send.ugm (1|M0)          r29      r27     null:0  0x0            0x0210C580           {A@1,$6} // wr:1+0, rd:1; load.ugm.d32x8t.a64
        add (8|M0)               r18.1<2>:ud   r11.0<1;1,0>:ud   r88.0<1;1,0>:ud  {Compacted}
        mov (8|M0)               r18.0<2>:d    r10.0<1;1,0>:d                  
        add (8|M0)               r20.1<2>:ud   r13.0<1;1,0>:ud   r88.0<1;1,0>:ud  {Compacted,$4.src}
        send.ugm (8|M0)          r48      r18     null:0  0x0            0x04403580           {A@2,$7} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r20.0<2>:d    r12.0<1;1,0>:d                  
        sync.nop                             null                             {Compacted,$6.src}
        add (8|M0)               r26.1<2>:ud   r3.0<1;1,0>:ud    r88.0<1;1,0>:ud  {Compacted,$1.src}
        send.ugm (8|M0)          r52      r20     null:0  0x0            0x04403580           {A@2,$8} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r26.0<2>:d    r14.0<1;1,0>:d                  
        add (8|M0)               r6.1<2>:ud    r5.0<1;1,0>:ud    r88.0<1;1,0>:ud  {Compacted}
        send.ugm (8|M0)          r56      r26     null:0  0x0            0x04403580           {A@2,$9} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r6.0<2>:d     r4.0<1;1,0>:d                   
        add (8|M0)               r8.1<2>:ud    r16.0<1;1,0>:ud   r88.0<1;1,0>:ud  {Compacted}
        send.ugm (8|M0)          r60      r6      null:0  0x0            0x04403580           {A@2,$10} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r8.0<2>:d     r15.0<1;1,0>:d                  
(W)     and (2|M0)               r2.4<1>:d     r28.1<1;1,0>:d    63:w               {$1.dst}
        send.ugm (8|M0)          r64      r8      null:0  0x0            0x04403580           {A@2,$11} // wr:2+0, rd:4; load.ugm.d32x4.a64
(W)     shr (1|M0)               r2.2<1>:ud    r28.1<0;1,0>:ud   8:w              
(W)     shr (1|M0)               r2.3<1>:ud    r28.2<0;1,0>:ud   8:w              
(W)     mov (1|M0)               r2.7<1>:f     r28.0<0;1,0>:hf                 
(W)     mov (1|M0)               r7.1<1>:f     r28.1<0;1,0>:hf                  {$10.src}
(W)     shr (1|M0)               r7.4<1>:ud    r28.1<0;1,0>:ud   16:w              
(W)     shr (1|M0)               r7.5<1>:ud    r28.2<0;1,0>:ud   16:w              
(W)     mov (1|M0)               r2.6<1>:f     r2.4<0;1,0>:ud                   {I@5}
(W)     mov (1|M0)               r7.0<1>:f     r2.5<0;1,0>:ud                   {Compacted}
(W)     and (1|M0)               r7.2<1>:d     r2.2<0;1,0>:d     63:w               {I@4}
(W)     and (1|M0)               r7.3<1>:d     r2.3<0;1,0>:d     63:w               {Compacted,I@4}
(W)     and (1|M0)               r16.3<1>:d    r7.4<0;1,0>:d     63:w               {I@4}
(W)     and (1|M0)               r16.4<1>:d    r7.5<0;1,0>:d     63:w               {I@4}
(W)     shr (1|M0)               r2.4<1>:ud    r28.2<0;1,0>:ud   2:w               {F@2}
(W)     mul (1|M0)               r7.6<1>:f     r2.7<0;1,0>:f     r2.6<0;1,0>:f   
(W)     mul (1|M0)               r16.0<1>:f    r7.1<0;1,0>:f     -r7.0<0;1,0>:f   {Compacted,F@2}
(W)     shr (1|M0)               r2.2<1>:ud    r28.2<0;1,0>:ud   24:w              
(W)     mov (1|M0)               r16.1<1>:f    r7.2<0;1,0>:ud                   {I@6}
(W)     shr (1|M0)               r2.3<1>:ud    r28.1<0;1,0>:ud   2:w              
(W)     mov (1|M0)               r16.2<1>:f    r7.3<0;1,0>:ud                   {I@6}
(W)     mul (1|M0)               r2.5<1>:f     r2.7<0;1,0>:f     r16.1<0;1,0>:f   {F@2}
(W)     mul (1|M0)               r2.6<1>:f     r7.1<0;1,0>:f     -r16.2<0;1,0>:f  {F@2}
(W)     shr (1|M0)               r7.7<1>:ud    r28.1<0;1,0>:ud   26:w              
(W)     shr (1|M0)               r7.4<1>:ud    r28.3<0;1,0>:ud   20:w              
(W)     mov (1|M0)               f1.1<1>:uw    r122.7<0;1,0>:uw                
        shr (8|M0)               r10.0<1>:ud   r22.0<1;1,0>:ud   4:w               {$4.dst}
        and (8|M0)               r11.0<1>:d    r22.0<1;1,0>:d    252645135:d              
        and (8|M0)               r5.0<1>:d     r10.0<1;1,0>:d    252645135:d               {I@2}
        shr (8|M0)               acc0.0<1>:ud  r29.0<1;1,0>:ud   20:w               {$6.dst}
        mov (8|M0)               r3.0<1>:ud    r11.3<4;1,0>:ub                  {I@3}
        shr (8|M0)               acc2.0<1>:ud  r29.0<1;1,0>:ud   12:w              
        mov (8|M0)               r6.0<1>:ud    r11.2<4;1,0>:ub                 
        shr (8|M0)               r8.0<1>:ud    r29.0<1;1,0>:ud   21:w               {$11.src}
        shr (8|M0)               r10.0<1>:ud   r23.0<1;1,0>:ud   4:w              
        mov (8|M0)               r9.0<1>:ud    r5.3<4;1,0>:ub                   {I@7}
        bfn.0xF8 (8|M0)          r3.0<1>:ud    acc0.0<1;0>:ud    r86.0<0;0>:ud     r3.0<1>:ud       {I@6} // s0&s1|s2
        and (8|M0)               r12.0<1>:d    r23.0<1;1,0>:d    252645135:d              
        shr (8|M0)               r13.0<1>:ud   r29.0<1;1,0>:ud   4:w              
        mov (8|M0)               r14.0<1>:ud   r11.1<4;1,0>:ub                 
        shr (8|M0)               acc0.0<1>:ud  r29.0<1;1,0>:ud   13:w              
        shr (8|M0)               r19.0<1>:ud   r29.0<1;1,0>:ud   22:w               {$7.src}
        mov (8|M0)               r18.0<1>:ud   r5.2<4;1,0>:ub                  
        bfn.0xF8 (8|M0)          r6.0<1>:ud    acc2.0<1;0>:ud    r86.0<0;0>:ud     r6.0<1>:ud       {I@7} // s0&s1|s2
        sync.nop                             null                             {Compacted,$8.src}
        and (8|M0)               r20.0<1>:d    r10.0<1;1,0>:d    252645135:d               {I@7}
        bfn.0xF8 (8|M0)          r9.0<1>:ud    r8.0<1;0>:ud      r86.0<0;0>:ud     r9.0<1>:ud       {I@7} // s0&s1|s2
        mov (8|M0)               r15.0<1>:f    r3.0<1;1,0>:ud                   {Compacted,I@7}
        mov (8|M0)               r4.0<1>:ud    r12.3<4;1,0>:ub                  {I@7}
(W)     shr (1|M0)               r3.0<1>:ud    r28.1<0;1,0>:ud   24:w               {F@1}
        mov (8|M0)               r21.0<1>:ud   r11.0<4;1,0>:ub                 
        shr (8|M0)               r27.0<1>:ud   r29.0<1;1,0>:ud   5:w               {$9.src}
        mov (8|M0)               r30.0<1>:ud   r5.1<4;1,0>:ub                   {$2.src}
        mov (8|M0)               r36.0<1>:ud   r12.2<4;1,0>:ub                  {$3.src}
        bfn.0xF8 (8|M0)          r14.0<1>:ud   r13.0<1;0>:ud     r86.0<0;0>:ud     r14.0<1>:ud      // s0&s1|s2
        bfn.0xF8 (8|M0)          r18.0<1>:ud   acc0.0<1;0>:ud    r86.0<0;0>:ud     r18.0<1>:ud      {I@7} // s0&s1|s2
        mov (8|M0)               r26.0<1>:f    r6.0<1;1,0>:ud                   {Compacted,I@7}
        shr (8|M0)               acc0.0<1>:ud  r29.0<1;1,0>:ud   14:w              
        shl (8|M0)               r8.0<1>:d     r29.0<1;1,0>:d    4:w               {Compacted}
        mov (8|M0)               r31.0<1>:f    r9.0<1;1,0>:ud                   {Compacted,I@7}
(W)     mov (1|M0)               r3.1<1>:f     r16.3<0;1,0>:ud                 
(W)     mov (1|M0)               r3.2<1>:f     r16.4<0;1,0>:ud                 
        mad (8|M0)               r92.0<1>:f    r16.0<0;0>:f      r15.0<1;0>:f      r7.6<0>:f        {Compacted}
        bfn.0xF8 (8|M0)          r4.0<1>:ud    r19.0<1;0>:ud     r86.0<0;0>:ud     r4.0<1>:ud       {I@7} // s0&s1|s2
        shr (8|M0)               acc2.0<1>:ud  r29.0<1;1,0>:ud   23:w              
        mov (8|M0)               r13.0<1>:ud   r20.3<4;1,0>:ub                 
(W)     and (1|M0)               r6.0<1>:d     r3.0<0;1,0>:d     63:w               {Compacted,F@5}
(W)     and (1|M0)               r6.1<1>:d     r2.2<0;1,0>:d     63:w              
(W)     and (1|M0)               r6.2<1>:d     r2.3<0;1,0>:d     48:w              
(W)     shr (1|M0)               r6.3<1>:ud    r28.3<0;1,0>:ud   4:w              
(W)     and (1|M0)               r6.4<1>:d     r2.4<0;1,0>:d     48:w              
(W)     shr (1|M0)               r6.5<1>:ud    r28.1<0;1,0>:ud   10:w              
(W)     shr (1|M0)               r6.6<1>:ud    r28.2<0;1,0>:ud   10:w              
        shr (8|M0)               r9.0<1>:ud    r24.0<1;1,0>:ud   4:w               {F@4}
        and (8|M0)               r15.0<1>:d    r24.0<1;1,0>:d    252645135:d               {F@1}
        shl (8|M0)               r37.0<1>:d    r29.0<1;1,0>:d    3:w               {Compacted}
        shr (8|M0)               r68.0<1>:ud   r29.0<1;1,0>:ud   6:w              
        mov (8|M0)               r42.0<1>:ud   r5.0<4;1,0>:ub                   {$5.src}
        mov (8|M0)               r69.0<1>:ud   r12.1<4;1,0>:ub                 
(W)     shr (1|M0)               r3.3<1>:ud    r28.2<0;1,0>:ud   18:w              
        bfn.0xF8 (8|M0)          r30.0<1>:ud   r27.0<1;0>:ud     r86.0<0;0>:ud     r30.0<1>:ud      // s0&s1|s2
        mov (8|M0)               r17.0<1>:f    r14.0<1;1,0>:ud                  {Compacted}
        mov (8|M0)               r43.0<1>:f    r18.0<1;1,0>:ud                  {Compacted}
        mad (8|M0)               r91.0<1>:f    r16.0<0;0>:f      r26.0<1;0>:f      r7.6<0>:f        {Compacted}
        bfn.0xF8 (8|M0)          r36.0<1>:ud   acc0.0<1;0>:ud    r86.0<0;0>:ud     r36.0<1>:ud      // s0&s1|s2
        bfn.0xF8 (8|M0)          r21.0<1>:ud   r8.0<1;0>:ud      r86.0<0;0>:ud     r21.0<1>:ud      // s0&s1|s2
        mad (8|M0)               r96.0<1>:f    r2.6<0;0>:f       r31.0<1;0>:f      r2.5<0>:f       
        mul (8|M0)               r19.0<1>:f    r92.0<1;1,0>:f    r35.0<1;1,0>:f   {Compacted,$2.dst}
        bfn.0xF8 (8|M0)          r13.0<1>:ud   acc2.0<1;0>:ud    r86.0<0;0>:ud     r13.0<1>:ud      // s0&s1|s2
(W)     shr (1|M0)               r3.0<1>:ud    r28.3<0;1,0>:ud   12:w              
(W)     mul (1|M0)               r2.2<1>:f     r2.7<0;1,0>:f     r3.1<0;1,0>:f   
(W)     mul (1|M0)               r2.3<1>:f     r7.1<0;1,0>:f     -r3.2<0;1,0>:f  
(W)     mov (1|M0)               r2.4<1>:f     r6.0<0;1,0>:ud                   {Compacted}
(W)     mov (1|M0)               r5.0<1>:f     r6.1<0;1,0>:ud                   {Compacted,I@7}
(W)     bfn.0xF8 (1|M0)          r5.1<1>:ud    r28.3<0;0>:ud     r86.2<0;0>:ud     r6.2<0>:ud       // s0&s1|s2
(W)     bfn.0xF8 (1|M0)          r5.2<1>:ud    r6.3<0;0>:ud      r86.2<0;0>:ud     r6.4<0>:ud       // s0&s1|s2
        and (8|M0)               r27.0<1>:d    r9.0<1;1,0>:d     252645135:d              
        shr (8|M0)               acc2.0<1>:ud  r29.0<1;1,0>:ud   15:w              
        shr (8|M0)               acc0.0<1>:ud  r29.0<1;1,0>:ud   24:w              
        mov (8|M0)               r26.0<1>:ud   r20.2<4;1,0>:ub                  {F@7}
        mov (8|M0)               r10.0<1>:ud   r15.3<4;1,0>:ub                 
        mov (8|M0)               r8.0<1>:f     r4.0<1;1,0>:ud                   {Compacted,I@7}
(W)     and (1|M0)               r3.1<1>:d     r6.6<0;1,0>:d     48:w               {F@5}
(W)     shr (1|M0)               r3.2<1>:ud    r28.1<0;1,0>:ud   18:w               {F@4}
(W)     shr (1|M0)               r4.0<1>:ud    r28.3<0;1,0>:ud   8:w               {F@1}
(W)     and (1|M0)               r4.1<1>:d     r6.5<0;1,0>:d     48:w              
        shl (8|M0)               r72.0<1>:d    r29.0<1;1,0>:d    2:w               {Compacted}
        bfn.0xF8 (8|M0)          r42.0<1>:ud   r37.0<1;0>:ud     r86.0<0;0>:ud     r42.0<1>:ud      // s0&s1|s2
        bfn.0xF8 (8|M0)          r69.0<1>:ud   r68.0<1;0>:ud     r86.0<0;0>:ud     r69.0<1>:ud      // s0&s1|s2
(W)     and (1|M0)               r7.5<1>:d     r3.3<0;1,0>:d     48:w              
        mov (8|M0)               r70.0<1>:f    r30.0<1;1,0>:ud                  {Compacted}
        mad (8|M0)               r90.0<1>:f    r16.0<0;0>:f      r17.0<1;0>:f      r7.6<0>:f        {Compacted}
        mad (8|M0)               r95.0<1>:f    r2.6<0;0>:f       r43.0<1;0>:f      r2.5<0>:f       
        mul (8|M0)               r71.0<1>:f    r96.0<1;1,0>:f    r41.0<1;1,0>:f   {Compacted,$3.dst}
        mov (8|M0)               r11.0<1>:f    r21.0<1;1,0>:ud                  {Compacted}
        mad (8|M0)               r31.0<1>:f    r19.0<1;0>:f      r34.0<1;0>:f      r91.0<1>:f       {Compacted}
(W)     mul (1|M0)               r3.4<1>:f     r2.7<0;1,0>:f     r2.4<0;1,0>:f   
(W)     mul (1|M0)               r3.5<1>:f     r7.1<0;1,0>:f     -r5.0<0;1,0>:f  
(W)     mov (1|M0)               r3.6<1>:f     r5.1<0;1,0>:ud                  
        mov (8|M0)               r9.0<1>:f     r36.0<1;1,0>:ud                  {Compacted}
(W)     mov (1|M0)               r3.7<1>:f     r5.2<0;1,0>:ud                  
        bfn.0xF8 (8|M0)          r26.0<1>:ud   acc2.0<1;0>:ud    r86.0<0;0>:ud     r26.0<1>:ud      {I@7} // s0&s1|s2
        bfn.0xF8 (8|M0)          r10.0<1>:ud   acc0.0<1;0>:ud    r86.0<0;0>:ud     r10.0<1>:ud      {I@7} // s0&s1|s2
        mad (8|M0)               r100.0<1>:f   r2.3<0;0>:f       r8.0<1;0>:f       r2.2<0>:f        {Compacted}
(W)     bfn.0xF8 (1|M0)          r7.2<1>:ud    r3.0<0;0>:ud      r86.2<0;0>:ud     r3.1<0>:ud       {I@7} // s0&s1|s2
(W)     and (1|M0)               r7.3<1>:d     r3.2<0;1,0>:d     48:w               {I@7}
        mov (8|M0)               r6.0<1>:ud    r12.0<4;1,0>:ub                 
(W)     bfn.0xF8 (1|M0)          r7.0<1>:ud    r4.0<0;0>:ud      r86.2<0;0>:ud     r4.1<0>:ud       {I@7} // s0&s1|s2
        mov (8|M0)               r37.0<1>:ud   r15.2<4;1,0>:ub                 
        shr (8|M0)               r30.0<1>:ud   r29.0<1;1,0>:ud   16:w              
        mov (8|M0)               r17.0<1>:ud   r20.1<4;1,0>:ub                  {F@7}
        shr (8|M0)               acc2.0<1>:ud  r29.0<1;1,0>:ud   7:w              
        mov (8|M0)               r19.0<1>:f    r13.0<1;1,0>:ud                  {Compacted}
(W)     shr (1|M0)               r2.4<1>:ud    r28.3<0;1,0>:ud   16:w               {F@7}
        and (8|M0)               r14.0<1>:d    r25.0<1;1,0>:d    252645135:d              
        shr (8|M0)               acc0.0<1>:ud  r29.0<1;1,0>:ud   25:w              
        mov (8|M0)               r12.0<1>:ud   r27.3<4;1,0>:ub                 
        shr (8|M0)               r13.0<1>:ud   r25.0<1;1,0>:ud   4:w               {F@1}
        mov (8|M0)               r22.0<1>:ud   r20.0<4;1,0>:ub                 
        mov (8|M0)               r23.0<1>:ud   r15.1<4;1,0>:ub                 
        shl (8|M0)               r68.0<1>:d    r29.0<1;1,0>:d    1:w               {Compacted}
        mad (8|M0)               r94.0<1>:f    r2.6<0;0>:f       r70.0<1;0>:f      r2.5<0>:f       
        mad (8|M0)               r89.0<1>:f    r16.0<0;0>:f      r11.0<1;0>:f      r7.6<0>:f        {Compacted}
        mov (8|M0)               r36.0<1>:f    r69.0<1;1,0>:ud                  {Compacted}
        mov (8|M0)               r5.0<1>:f     r42.0<1;1,0>:ud                  {Compacted}
        mad (8|M0)               r99.0<1>:f    r2.3<0;0>:f       r9.0<1;0>:f       r2.2<0>:f        {Compacted}
        mad (8|M0)               r18.0<1>:f    r71.0<1;0>:f      r40.0<1;0>:f      r95.0<1>:f       {Compacted}
        mov (8|M0)               r24.0<1>:f    r10.0<1;1,0>:ud                  {Compacted}
        mul (8|M0)               r43.0<1>:f    r100.0<1;1,0>:f   r47.0<1;1,0>:f   {Compacted,$5.dst}
(W)     shr (1|M0)               r3.0<1>:ud    r28.3<0;1,0>:ud   28:w              
(W)     shr (1|M0)               r3.1<1>:ud    r28.2<0;1,0>:ud   26:w              
        mad (8|M0)               r4.0<1>:f     r31.0<1;0>:f      r33.0<1;0>:f      r90.0<1>:f       {Compacted}
        bfn.0xF8 (8|M0)          r6.0<1>:ud    r72.0<1;0>:ud     r86.0<0;0>:ud     r6.0<1>:ud       // s0&s1|s2
        bfn.0xF8 (8|M0)          r37.0<1>:ud   r30.0<1;0>:ud     r86.0<0;0>:ud     r37.0<1>:ud      // s0&s1|s2
        bfn.0xF8 (8|M0)          r17.0<1>:ud   acc2.0<1;0>:ud    r86.0<0;0>:ud     r17.0<1>:ud      // s0&s1|s2
        mad (8|M0)               r104.0<1>:f   r3.5<0;0>:f       r19.0<1;0>:f      r3.4<0>:f        {Compacted}
        shr (8|M0)               r25.0<1>:ud   r29.0<1;1,0>:ud   17:w              
        bfn.0xF8 (8|M0)          r12.0<1>:ud   acc0.0<1;0>:ud    r86.0<0;0>:ud     r12.0<1>:ud      {I@7} // s0&s1|s2
        mov (8|M0)               r20.0<1>:ud   r14.3<4;1,0>:ub                 
        mov (8|M0)               r11.0<1>:f    r26.0<1;1,0>:ud                  {Compacted}
        shr (8|M0)               acc0.0<1>:ud  r29.0<1;1,0>:ud   8:w              
(W)     mul (1|M0)               r7.6<1>:f     r2.7<0;1,0>:f     r3.6<0;1,0>:f   
(W)     mul (1|M0)               r9.0<1>:f     r7.1<0;1,0>:f     -r3.7<0;1,0>:f  
(W)     mov (1|M0)               r9.1<1>:f     r7.0<0;1,0>:ud                   {Compacted}
(W)     mov (1|M0)               r9.2<1>:f     r7.2<0;1,0>:ud                  
(W)     bfn.0xF8 (1|M0)          r9.3<1>:ud    r2.4<0;0>:ud      r86.2<0;0>:ud     r7.3<0>:ud       {F@7} // s0&s1|s2
(W)     bfn.0xF8 (1|M0)          r9.4<1>:ud    r7.4<0;0>:ud      r86.2<0;0>:ud     r7.5<0>:ud       // s0&s1|s2
(W)     shr (1|M0)               r9.5<1>:ud    r28.3<0;1,0>:ud   24:w              
(W)     and (1|M0)               r9.6<1>:d     r7.7<0;1,0>:d     48:w              
        and (8|M0)               r10.0<1>:d    r13.0<1;1,0>:d    252645135:d               {F@7}
        mov (8|M0)               r31.0<1>:ud   r27.2<4;1,0>:ub                  {F@7}
        shr (8|M0)               acc2.0<1>:ud  r29.0<1;1,0>:ud   26:w              
        bfn.0xF8 (8|M0)          r22.0<1>:ud   r68.0<1;0>:ud     r86.0<0;0>:ud     r22.0<1>:ud      // s0&s1|s2
        mad (8|M0)               r98.0<1>:f    r2.3<0;0>:f       r36.0<1;0>:f      r2.2<0>:f        {Compacted}
        mad (8|M0)               r93.0<1>:f    r2.6<0;0>:f       r5.0<1;0>:f       r2.5<0>:f       
        mad (8|M0)               r30.0<1>:f    r43.0<1;0>:f      r46.0<1;0>:f      r99.0<1>:f       {Compacted}
        mad (8|M0)               r21.0<1>:f    r18.0<1;0>:f      r39.0<1;0>:f      r94.0<1>:f       {Compacted}
        mov (8|M0)               r42.0<1>:f    r17.0<1;1,0>:ud                  {Compacted}
        sync.nop                             null                             {Compacted,$7.dst}
        mul (8|M0)               r69.0<1>:f    r104.0<1;1,0>:f   r51.0<1;1,0>:f   {Compacted,F@7}
        mad (8|M0)               r8.0<1>:f     r4.0<1;0>:f       r32.0<1;0>:f      r89.0<1>:f       {Compacted}
        mov (8|M0)               r26.0<1>:f    r6.0<1;1,0>:ud                   {Compacted}
        mad (8|M0)               r103.0<1>:f   r3.5<0;0>:f       r11.0<1;0>:f      r3.4<0>:f        {Compacted}
        bfn.0xF8 (8|M0)          r23.0<1>:ud   acc0.0<1;0>:ud    r86.0<0;0>:ud     r23.0<1>:ud      // s0&s1|s2
        mad (8|M0)               r108.0<1>:f   r9.0<0;0>:f       r24.0<1;0>:f      r7.6<0>:f        {Compacted}
(W)     bfn.0xEA (1|M0)          r7.0<1>:ud    r3.0<0;0>:ud      r3.1<0;0>:ud      r86.1<0>:ud      // s0|s1&s2
(W)     mul (1|M0)               r2.4<1>:f     r2.7<0;1,0>:f     r9.1<0;1,0>:f    {I@7}
        mov (8|M0)               r28.0<1>:ud   r15.0<4;1,0>:ub                 
(W)     mov (1|M0)               r3.2<1>:f     r9.4<0;1,0>:ud                   {I@7}
        mov (8|M0)               r13.0<1>:f    r12.0<1;1,0>:ud                  {Compacted,I@7}
(W)     bfn.0xF8 (1|M0)          r3.3<1>:ud    r9.5<0;0>:ud      r86.2<0;0>:ud     r9.6<0>:ud       // s0&s1|s2
        bfn.0xF8 (8|M0)          r31.0<1>:ud   r25.0<1;0>:ud     r86.0<0;0>:ud     r31.0<1>:ud      {I@7} // s0&s1|s2
        bfn.0xF8 (8|M0)          r20.0<1>:ud   acc2.0<1;0>:ud    r86.0<0;0>:ud     r20.0<1>:ud      // s0&s1|s2
        shr (8|M0)               r5.0<1>:ud    r29.0<1;1,0>:ud   9:w              
(W)     mul (1|M0)               r2.5<1>:f     r7.1<0;1,0>:f     -r9.2<0;1,0>:f  
(W)     mov (1|M0)               r2.6<1>:f     r9.3<0;1,0>:ud                  
        mov (8|M0)               r17.0<1>:ud   r14.2<4;1,0>:ub                  {F@7}
        mov (8|M0)               r4.0<1>:f     r37.0<1;1,0>:ud                  {Compacted}
        mov (8|M0)               r6.0<1>:ud    r27.1<4;1,0>:ub                  {F@7}
        shr (8|M0)               acc2.0<1>:ud  r29.0<1;1,0>:ud   18:w              
        mov (8|M0)               r16.0<1>:ud   r10.3<4;1,0>:ub                 
        shr (8|M0)               acc0.0<1>:ud  r29.0<1;1,0>:ud   27:w              
        shr (8|M0)               r34.0<1>:ud   r29.0<1;1,0>:ud   1:w              
        mov (8|M0)               r35.0<1>:ud   r10.2<4;1,0>:ub                 
        mad (8|M0)               r18.0<1>:f    r21.0<1;0>:f      r38.0<1;0>:f      r93.0<1>:f       {Compacted}
        mad (8|M0)               r102.0<1>:f   r3.5<0;0>:f       r42.0<1;0>:f      r3.4<0>:f        {Compacted}
        mad (8|M0)               r97.0<1>:f    r2.3<0;0>:f       r26.0<1;0>:f      r2.2<0>:f        {Compacted}
        mad (8|M0)               r24.0<1>:f    r30.0<1;0>:f      r45.0<1;0>:f      r98.0<1>:f       {Compacted}
        mov (8|M0)               r32.0<1>:f    r23.0<1;1,0>:ud                  {Compacted}
        mul (8|M0)               r33.0<1>:f    r108.0<1;1,0>:f   r55.0<1;1,0>:f   {Compacted,$8.dst}
        bfn.0xF8 (8|M0)          r28.0<1>:ud   r29.0<1;0>:ud     r86.0<0;0>:ud     r28.0<1>:ud      // s0&s1|s2
        add (8|M0)               r12.0<1>:f    r84.0<1;1,0>:f    r8.0<1;1,0>:f    {Compacted}
        mov (8|M0)               r25.0<1>:f    r22.0<1;1,0>:ud                  {Compacted,I@7}
        mad (8|M0)               r19.0<1>:f    r69.0<1;0>:f      r50.0<1;0>:f      r103.0<1>:f      {Compacted}
        mad (8|M0)               r112.0<1>:f   r2.5<0;0>:f       r13.0<1;0>:f      r2.4<0>:f        {Compacted}
(W)     mul (1|M0)               r3.0<1>:f     r2.7<0;1,0>:f     r2.6<0;1,0>:f   
        mad (8|M0)               r107.0<1>:f   r9.0<0;0>:f       r4.0<1;0>:f       r7.6<0>:f        {Compacted}
        bfn.0xF8 (8|M0)          r6.0<1>:ud    r5.0<1;0>:ud      r86.0<0;0>:ud     r6.0<1>:ud       {I@7} // s0&s1|s2
        bfn.0xF8 (8|M0)          r17.0<1>:ud   acc2.0<1;0>:ud    r86.0<0;0>:ud     r17.0<1>:ud      // s0&s1|s2
        bfn.0xF8 (8|M0)          r16.0<1>:ud   acc0.0<1;0>:ud    r86.0<0;0>:ud     r16.0<1>:ud      {I@7} // s0&s1|s2
        mov (8|M0)               r21.0<1>:f    r31.0<1;1,0>:ud                  {Compacted}
        mov (8|M0)               r26.0<1>:ud   r14.1<4;1,0>:ub                  {F@7}
        mov (8|M0)               r30.0<1>:f    r20.0<1;1,0>:ud                  {Compacted}
        shr (8|M0)               acc0.0<1>:ud  r29.0<1;1,0>:ud   19:w              
        mov (8|M0)               r8.0<1>:ud    r27.0<4;1,0>:ub                  {F@7}
        shr (8|M0)               acc2.0<1>:ud  r29.0<1;1,0>:ud   10:w              
(W)     mul (1|M0)               r4.0<1>:f     r7.1<0;1,0>:f     -r3.2<0;1,0>:f  
(W)     mov (1|M0)               r4.1<1>:f     r3.3<0;1,0>:ud                  
(W)     mov (1|M0)               r4.2<1>:f     r7.0<0;1,0>:ud                   {Compacted}
        shr (8|M0)               r36.0<1>:ud   r29.0<1;1,0>:ud   2:w              
        mad (8|M0)               r106.0<1>:f   r9.0<0;0>:f       r32.0<1;0>:f      r7.6<0>:f        {Compacted}
        mad (8|M0)               r101.0<1>:f   r3.5<0;0>:f       r25.0<1;0>:f      r3.4<0>:f        {Compacted,F@7}
        mad (8|M0)               r13.0<1>:f    r24.0<1;0>:f      r44.0<1;0>:f      r97.0<1>:f       {Compacted}
        add (8|M0)               r5.0<1>:f     r12.0<1;1,0>:f    r18.0<1;1,0>:f   {Compacted,I@7}
        mad (8|M0)               r11.0<1>:f    r19.0<1;0>:f      r49.0<1;0>:f      r102.0<1>:f      {Compacted}
        mul (8|M0)               r15.0<1>:f    r112.0<1;1,0>:f   r59.0<1;1,0>:f   {Compacted,$9.dst}
        mov (8|M0)               r31.0<1>:f    r6.0<1;1,0>:ud                   {Compacted}
        mad (8|M0)               r111.0<1>:f   r2.5<0;0>:f       r21.0<1;0>:f      r2.4<0>:f        {Compacted}
        mov (8|M0)               r20.0<1>:f    r28.0<1;1,0>:ud                  {Compacted}
        mad (8|M0)               r27.0<1>:f    r33.0<1;0>:f      r54.0<1;0>:f      r107.0<1>:f      {Compacted,I@3}
        bfn.0xF8 (8|M0)          r35.0<1>:ud   acc0.0<1;0>:ud    r86.0<0;0>:ud     r35.0<1>:ud      // s0&s1|s2
        bfn.0xF8 (8|M0)          r8.0<1>:ud    r34.0<1;0>:ud     r86.0<0;0>:ud     r8.0<1>:ud       // s0&s1|s2
        bfn.0xF8 (8|M0)          r26.0<1>:ud   acc2.0<1;0>:ud    r86.0<0;0>:ud     r26.0<1>:ud      // s0&s1|s2
        mad (8|M0)               r116.0<1>:f   r4.0<0;0>:f       r30.0<1;0>:f      r3.0<0>:f        {Compacted}
(W)     mul (1|M0)               r3.1<1>:f     r2.7<0;1,0>:f     r4.1<0;1,0>:f   
(W)     mul (1|M0)               r3.2<1>:f     r7.1<0;1,0>:f     -r4.2<0;1,0>:f  
        mov (8|M0)               r25.0<1>:f    r16.0<1;1,0>:ud                  {Compacted}
        mov (8|M0)               r24.0<1>:ud   r10.1<4;1,0>:ub                 
        mov (8|M0)               r12.0<1>:ud   r14.0<4;1,0>:ub                  {F@7}
        mov (8|M0)               r18.0<1>:f    r17.0<1;1,0>:ud                  {Compacted}
        shr (8|M0)               acc0.0<1>:ud  r29.0<1;1,0>:ud   11:w              
        add (8|M0)               r6.0<1>:f     r5.0<1;1,0>:f     r13.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r21.0<1>:f    r11.0<1;0>:f      r48.0<1;0>:f      r101.0<1>:f      {Compacted}
        mad (8|M0)               r110.0<1>:f   r2.5<0;0>:f       r31.0<1;0>:f      r2.4<0>:f        {Compacted,F@7}
        shr (8|M0)               r28.0<1>:ud   r29.0<1;1,0>:ud   3:w               {F@7}
        mad (8|M0)               r105.0<1>:f   r9.0<0;0>:f       r20.0<1;0>:f      r7.6<0>:f        {Compacted}
        mad (8|M0)               acc2.0<1>:f   r15.0<1;0>:f      r58.0<1;0>:f      r111.0<1>:f      {Compacted,A@5}
        mov (8|M0)               r23.0<1>:f    r26.0<1;1,0>:ud                  {Compacted}
        sync.nop                             null                             {Compacted,$10.dst}
        mul (8|M0)               r16.0<1>:f    r116.0<1;1,0>:f   r63.0<1;1,0>:f   {Compacted,F@7}
        mad (8|M0)               r120.0<1>:f   r3.2<0;0>:f       r25.0<1;0>:f      r3.1<0>:f        {Compacted,F@7}
        mad (8|M0)               acc3.0<1>:f   r27.0<1;0>:f      r53.0<1;0>:f      r106.0<1>:f      {Compacted}
        mov (8|M0)               r17.0<1>:f    r8.0<1;1,0>:ud                   {Compacted}
        bfn.0xF8 (8|M0)          r12.0<1>:ud   r36.0<1;0>:ud     r86.0<0;0>:ud     r12.0<1>:ud      {I@3} // s0&s1|s2
        mad (8|M0)               r115.0<1>:f   r4.0<0;0>:f       r18.0<1;0>:f      r3.0<0>:f        {Compacted,F@7}
        mov (8|M0)               r5.0<1>:ud    r10.0<4;1,0>:ub                  {F@7}
        bfn.0xF8 (8|M0)          r24.0<1>:ud   acc0.0<1;0>:ud    r86.0<0;0>:ud     r24.0<1>:ud      // s0&s1|s2
        mov (8|M0)               r7.0<1>:f     r35.0<1;1,0>:ud                  {Compacted}
        mad (8|M0)               r11.0<1>:f    acc2.0<1;0>:f     r57.0<1;0>:f      r110.0<1>:f      {F@7}
        mad (8|M0)               r114.0<1>:f   r4.0<0;0>:f       r23.0<1;0>:f      r3.0<0>:f        {Compacted,F@7}
        add (8|M0)               acc1.0<1>:f   r6.0<1;1,0>:f     r21.0<1;1,0>:f   {Compacted,A@1}
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     r52.0<1;0>:f      r105.0<1>:f     
        mad (8|M0)               r109.0<1>:f   r2.5<0;0>:f       r17.0<1;0>:f      r2.4<0>:f        {Compacted,F@7}
        mov (8|M0)               r13.0<1>:f    r12.0<1;1,0>:ud                  {Compacted}
        mul (8|M0)               acc3.0<1>:f   r120.0<1;1,0>:f   r67.0<1;1,0>:f   {Compacted,$11.dst}
        mad (8|M0)               acc0.0<1>:f   r16.0<1;0>:f      r62.0<1;0>:f      r115.0<1>:f      {Compacted,F@7}
        bfn.0xF8 (8|M0)          r5.0<1>:ud    r28.0<1;0>:ud     r86.0<0;0>:ud     r5.0<1>:ud       // s0&s1|s2
        mov (8|M0)               r10.0<1>:f    r24.0<1;1,0>:ud                  {Compacted}
        mad (8|M0)               r119.0<1>:f   r3.2<0;0>:f       r7.0<1;0>:f       r3.1<0>:f        {Compacted,F@7}
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   acc2.0<1;1,0>:f 
        mad (8|M0)               acc2.0<1>:f   r11.0<1;0>:f      r56.0<1;0>:f      r109.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r113.0<1>:f   r4.0<0;0>:f       r13.0<1;0>:f      r3.0<0>:f        {Compacted,F@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r61.0<1;0>:f      r114.0<1>:f     
        mov (8|M0)               r17.0<1>:f    r5.0<1;1,0>:ud                   {Compacted,I@1}
        mad (8|M0)               r118.0<1>:f   r3.2<0;0>:f       r10.0<1;0>:f      r3.1<0>:f        {Compacted,F@7}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r66.0<1;0>:f      r119.0<1>:f      {F@7}
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   acc2.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r60.0<1;0>:f      r113.0<1>:f      {F@6}
        mad (8|M0)               r117.0<1>:f   r3.2<0;0>:f       r17.0<1;0>:f      r3.1<0>:f        {Compacted,F@5}
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     r65.0<1;0>:f      r118.0<1>:f      {F@5}
        add (8|M0)               acc0.0<1>:f   acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r64.0<1;0>:f      r117.0<1>:f      {F@3}
        add (8|M0)               r84.0<1>:f    acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
(~f1.1) goto (8|M0)                          L13312                  L13312                
L5888:
        addc (8|M0)              r3.0<1>:ud    r87.0<1;1,0>:ud   r74.5<0;1,0>:ud  {AccWrEn,Compacted,A@1}
(W)     mov (1|M0)               f1.1<1>:uw    r122.6<0;1,0>:uw                
        add3 (8|M0)              r4.0<1>:ud    acc0.0<1;0>:ud    r88.0<1;0>:ud     r74.6<0>:ud     
        addc (8|M0)              r5.0<1>:ud    r3.0<1;1,0>:ud    0x80:ud              {AccWrEn,Compacted,I@3}
        mov (8|M0)               r6.0<2>:d     r3.0<1;1,0>:d                   
        mov (8|M0)               r6.1<2>:d     r4.0<1;1,0>:d                    {I@3}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r9.0<1>:ud    r3.0<1;1,0>:ud    0x100:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r10      r6      null:0  0x0            0x04403580           {A@3,$12} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r14.1<2>:ud   r8.0<1;1,0>:ud    r4.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r14.0<2>:d    r5.0<1;1,0>:d                   
        addc (8|M0)              r17.0<1>:ud   r3.0<1;1,0>:ud    0x180:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r18      r14     null:0  0x0            0x04403580           {A@2,$13} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r22.1<2>:ud   r16.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r22.0<2>:d    r9.0<1;1,0>:d                   
        addc (8|M0)              r25.0<1>:ud   r3.0<1;1,0>:ud    0x200:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r26      r22     null:0  0x0            0x04403580           {A@2,$14} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r30.1<2>:ud   r24.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,$12.src}
        mov (8|M0)               r30.0<2>:d    r17.0<1;1,0>:d                  
        addc (8|M0)              r7.0<1>:ud    r3.0<1;1,0>:ud    0x280:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r32      r30     null:0  0x0            0x04403580           {A@2,$15} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r36.1<2>:ud   r6.0<1;1,0>:ud    r4.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r5.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r36.0<2>:d    r25.0<1;1,0>:d                  
        addc (8|M0)              r8.0<1>:ud    r3.0<1;1,0>:ud    0x300:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r38      r36     null:0  0x0            0x04403580           {A@2,$0} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r14.1<2>:ud   r5.0<1;1,0>:ud    r4.0<1;1,0>:ud   {Compacted,$13.src}
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r14.0<2>:d    r7.0<1;1,0>:d                   
        addc (8|M0)              r16.0<1>:ud   r3.0<1;1,0>:ud    0x380:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r42      r14     null:0  0x0            0x04403580           {A@2,$1} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r22.1<2>:ud   r9.0<1;1,0>:ud    r4.0<1;1,0>:ud   {Compacted,$14.src}
        mov (8|M0)               r17.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r22.0<2>:d    r8.0<1;1,0>:d                   
        add (8|M0)               r24.1<2>:ud   r17.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,I@2}
        send.ugm (8|M0)          r46      r22     null:0  0x0            0x04403580           {A@2,$2} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r24.0<2>:d    r16.0<1;1,0>:d                  
        send.ugm (8|M0)          r50      r24     null:0  0x0            0x04403580           {A@1,$3} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mul (8|M0)               acc0.0<1>:f   r92.0<1;1,0>:f    r13.0<1;1,0>:f   {Compacted,$12.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r12.0<1;0>:f      r91.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r11.0<1;0>:f      r90.0<1>:f      
        mul (8|M0)               acc1.0<1>:f   r96.0<1;1,0>:f    r21.0<1;1,0>:f   {Compacted,$13.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r10.0<1;0>:f      r89.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r20.0<1;0>:f      r95.0<1>:f      
        add (8|M0)               acc0.0<1>:f   r83.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r19.0<1;0>:f      r94.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r100.0<1;1,0>:f   r29.0<1;1,0>:f   {Compacted,$14.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r18.0<1;0>:f      r93.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r28.0<1;0>:f      r99.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r27.0<1;0>:f      r98.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r104.0<1;1,0>:f   r35.0<1;1,0>:f   {Compacted,$15.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r26.0<1;0>:f      r97.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r34.0<1;0>:f      r103.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r33.0<1;0>:f      r102.0<1>:f     
        mul (8|M0)               acc2.0<1>:f   r108.0<1;1,0>:f   r41.0<1;1,0>:f   {Compacted,$0.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r32.0<1;0>:f      r101.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r40.0<1;0>:f      r107.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r39.0<1;0>:f      r106.0<1>:f     
        mul (8|M0)               acc2.0<1>:f   r112.0<1;1,0>:f   r45.0<1;1,0>:f   {Compacted,$1.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r38.0<1;0>:f      r105.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r44.0<1;0>:f      r111.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r43.0<1;0>:f      r110.0<1>:f     
        mul (8|M0)               acc2.0<1>:f   r116.0<1;1,0>:f   r49.0<1;1,0>:f   {Compacted,$2.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r42.0<1;0>:f      r109.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r48.0<1;0>:f      r115.0<1>:f     
        mul (8|M0)               acc3.0<1>:f   r120.0<1;1,0>:f   r53.0<1;1,0>:f   {Compacted,$3.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r47.0<1;0>:f      r114.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r52.0<1;0>:f      r119.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r46.0<1;0>:f      r113.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     r51.0<1;0>:f      r118.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r50.0<1;0>:f      r117.0<1>:f     
        add (8|M0)               r83.0<1>:f    acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
(~f1.1) goto (8|M0)                          L13312                  L13312                
L6960:
        addc (8|M0)              r3.0<1>:ud    r87.0<1;1,0>:ud   r74.7<0;1,0>:ud  {AccWrEn,Compacted,A@1}
(W)     mov (1|M0)               f1.1<1>:uw    r122.5<0;1,0>:uw                
        add3 (8|M0)              r4.0<1>:ud    acc0.0<1;0>:ud    r88.0<1;0>:ud     r75.4<0>:ud     
        addc (8|M0)              r5.0<1>:ud    r3.0<1;1,0>:ud    0x80:ud              {AccWrEn,Compacted,I@3}
        mov (8|M0)               r6.0<2>:d     r3.0<1;1,0>:d                   
        mov (8|M0)               r6.1<2>:d     r4.0<1;1,0>:d                    {I@3}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r9.0<1>:ud    r3.0<1;1,0>:ud    0x100:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r10      r6      null:0  0x0            0x04403580           {A@3,$4} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r14.1<2>:ud   r8.0<1;1,0>:ud    r4.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r14.0<2>:d    r5.0<1;1,0>:d                   
        addc (8|M0)              r17.0<1>:ud   r3.0<1;1,0>:ud    0x180:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r18      r14     null:0  0x0            0x04403580           {A@2,$5} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r22.1<2>:ud   r16.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r22.0<2>:d    r9.0<1;1,0>:d                   
        addc (8|M0)              r25.0<1>:ud   r3.0<1;1,0>:ud    0x200:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r26      r22     null:0  0x0            0x04403580           {A@2,$6} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r30.1<2>:ud   r24.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,$4.src}
        mov (8|M0)               r30.0<2>:d    r17.0<1;1,0>:d                  
        addc (8|M0)              r7.0<1>:ud    r3.0<1;1,0>:ud    0x280:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r32      r30     null:0  0x0            0x04403580           {A@2,$7} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r36.1<2>:ud   r6.0<1;1,0>:ud    r4.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r5.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r36.0<2>:d    r25.0<1;1,0>:d                  
        addc (8|M0)              r8.0<1>:ud    r3.0<1;1,0>:ud    0x300:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r38      r36     null:0  0x0            0x04403580           {A@2,$8} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r14.1<2>:ud   r5.0<1;1,0>:ud    r4.0<1;1,0>:ud   {Compacted,$5.src}
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r14.0<2>:d    r7.0<1;1,0>:d                   
        addc (8|M0)              r16.0<1>:ud   r3.0<1;1,0>:ud    0x380:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r42      r14     null:0  0x0            0x04403580           {A@2,$9} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r22.1<2>:ud   r9.0<1;1,0>:ud    r4.0<1;1,0>:ud   {Compacted,$6.src}
        mov (8|M0)               r17.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r22.0<2>:d    r8.0<1;1,0>:d                   
        add (8|M0)               r24.1<2>:ud   r17.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,I@2}
        send.ugm (8|M0)          r46      r22     null:0  0x0            0x04403580           {A@2,$10} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r24.0<2>:d    r16.0<1;1,0>:d                  
        send.ugm (8|M0)          r50      r24     null:0  0x0            0x04403580           {A@1,$11} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mul (8|M0)               acc0.0<1>:f   r92.0<1;1,0>:f    r13.0<1;1,0>:f   {Compacted,$4.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r12.0<1;0>:f      r91.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r11.0<1;0>:f      r90.0<1>:f      
        mul (8|M0)               acc1.0<1>:f   r96.0<1;1,0>:f    r21.0<1;1,0>:f   {Compacted,$5.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r10.0<1;0>:f      r89.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r20.0<1;0>:f      r95.0<1>:f      
        add (8|M0)               acc0.0<1>:f   r82.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r19.0<1;0>:f      r94.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r100.0<1;1,0>:f   r29.0<1;1,0>:f   {Compacted,$6.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r18.0<1;0>:f      r93.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r28.0<1;0>:f      r99.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r27.0<1;0>:f      r98.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r104.0<1;1,0>:f   r35.0<1;1,0>:f   {Compacted,$7.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r26.0<1;0>:f      r97.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r34.0<1;0>:f      r103.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r33.0<1;0>:f      r102.0<1>:f     
        mul (8|M0)               acc2.0<1>:f   r108.0<1;1,0>:f   r41.0<1;1,0>:f   {Compacted,$8.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r32.0<1;0>:f      r101.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r40.0<1;0>:f      r107.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r39.0<1;0>:f      r106.0<1>:f     
        mul (8|M0)               acc2.0<1>:f   r112.0<1;1,0>:f   r45.0<1;1,0>:f   {Compacted,$9.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r38.0<1;0>:f      r105.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r44.0<1;0>:f      r111.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r43.0<1;0>:f      r110.0<1>:f     
        mul (8|M0)               acc2.0<1>:f   r116.0<1;1,0>:f   r49.0<1;1,0>:f   {Compacted,$10.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r42.0<1;0>:f      r109.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r48.0<1;0>:f      r115.0<1>:f     
        mul (8|M0)               acc3.0<1>:f   r120.0<1;1,0>:f   r53.0<1;1,0>:f   {Compacted,$11.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r47.0<1;0>:f      r114.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r52.0<1;0>:f      r119.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r46.0<1;0>:f      r113.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     r51.0<1;0>:f      r118.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r50.0<1;0>:f      r117.0<1>:f     
        add (8|M0)               r82.0<1>:f    acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
(~f1.1) goto (8|M0)                          L13312                  L13312                
L8032:
        addc (8|M0)              r3.0<1>:ud    r87.0<1;1,0>:ud   r75.5<0;1,0>:ud  {AccWrEn,Compacted,A@1}
(W)     mov (1|M0)               f1.1<1>:uw    r122.4<0;1,0>:uw                
        add3 (8|M0)              r4.0<1>:ud    acc0.0<1;0>:ud    r88.0<1;0>:ud     r75.6<0>:ud     
        addc (8|M0)              r5.0<1>:ud    r3.0<1;1,0>:ud    0x80:ud              {AccWrEn,Compacted,I@3}
        mov (8|M0)               r6.0<2>:d     r3.0<1;1,0>:d                   
        mov (8|M0)               r6.1<2>:d     r4.0<1;1,0>:d                    {I@3}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r9.0<1>:ud    r3.0<1;1,0>:ud    0x100:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r10      r6      null:0  0x0            0x04403580           {A@3,$12} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r14.1<2>:ud   r8.0<1;1,0>:ud    r4.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r14.0<2>:d    r5.0<1;1,0>:d                   
        addc (8|M0)              r17.0<1>:ud   r3.0<1;1,0>:ud    0x180:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r18      r14     null:0  0x0            0x04403580           {A@2,$13} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r22.1<2>:ud   r16.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r22.0<2>:d    r9.0<1;1,0>:d                   
        addc (8|M0)              r25.0<1>:ud   r3.0<1;1,0>:ud    0x200:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r26      r22     null:0  0x0            0x04403580           {A@2,$14} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r30.1<2>:ud   r24.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,$12.src}
        mov (8|M0)               r30.0<2>:d    r17.0<1;1,0>:d                  
        addc (8|M0)              r7.0<1>:ud    r3.0<1;1,0>:ud    0x280:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r32      r30     null:0  0x0            0x04403580           {A@2,$15} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r36.1<2>:ud   r6.0<1;1,0>:ud    r4.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r5.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r36.0<2>:d    r25.0<1;1,0>:d                  
        addc (8|M0)              r8.0<1>:ud    r3.0<1;1,0>:ud    0x300:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r38      r36     null:0  0x0            0x04403580           {A@2,$0} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r14.1<2>:ud   r5.0<1;1,0>:ud    r4.0<1;1,0>:ud   {Compacted,$13.src}
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r14.0<2>:d    r7.0<1;1,0>:d                   
        addc (8|M0)              r16.0<1>:ud   r3.0<1;1,0>:ud    0x380:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r42      r14     null:0  0x0            0x04403580           {A@2,$1} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r22.1<2>:ud   r9.0<1;1,0>:ud    r4.0<1;1,0>:ud   {Compacted,$14.src}
        mov (8|M0)               r17.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r22.0<2>:d    r8.0<1;1,0>:d                   
        add (8|M0)               r24.1<2>:ud   r17.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,I@2}
        send.ugm (8|M0)          r46      r22     null:0  0x0            0x04403580           {A@2,$2} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r24.0<2>:d    r16.0<1;1,0>:d                  
        send.ugm (8|M0)          r50      r24     null:0  0x0            0x04403580           {A@1,$3} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mul (8|M0)               acc0.0<1>:f   r92.0<1;1,0>:f    r13.0<1;1,0>:f   {Compacted,$12.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r12.0<1;0>:f      r91.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r11.0<1;0>:f      r90.0<1>:f      
        mul (8|M0)               acc1.0<1>:f   r96.0<1;1,0>:f    r21.0<1;1,0>:f   {Compacted,$13.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r10.0<1;0>:f      r89.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r20.0<1;0>:f      r95.0<1>:f      
        add (8|M0)               acc0.0<1>:f   r81.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r19.0<1;0>:f      r94.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r100.0<1;1,0>:f   r29.0<1;1,0>:f   {Compacted,$14.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r18.0<1;0>:f      r93.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r28.0<1;0>:f      r99.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r27.0<1;0>:f      r98.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r104.0<1;1,0>:f   r35.0<1;1,0>:f   {Compacted,$15.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r26.0<1;0>:f      r97.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r34.0<1;0>:f      r103.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r33.0<1;0>:f      r102.0<1>:f     
        mul (8|M0)               acc2.0<1>:f   r108.0<1;1,0>:f   r41.0<1;1,0>:f   {Compacted,$0.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r32.0<1;0>:f      r101.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r40.0<1;0>:f      r107.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r39.0<1;0>:f      r106.0<1>:f     
        mul (8|M0)               acc2.0<1>:f   r112.0<1;1,0>:f   r45.0<1;1,0>:f   {Compacted,$1.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r38.0<1;0>:f      r105.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r44.0<1;0>:f      r111.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r43.0<1;0>:f      r110.0<1>:f     
        mul (8|M0)               acc2.0<1>:f   r116.0<1;1,0>:f   r49.0<1;1,0>:f   {Compacted,$2.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r42.0<1;0>:f      r109.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r48.0<1;0>:f      r115.0<1>:f     
        mul (8|M0)               acc3.0<1>:f   r120.0<1;1,0>:f   r53.0<1;1,0>:f   {Compacted,$3.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r47.0<1;0>:f      r114.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r52.0<1;0>:f      r119.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r46.0<1;0>:f      r113.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     r51.0<1;0>:f      r118.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r50.0<1;0>:f      r117.0<1>:f     
        add (8|M0)               r81.0<1>:f    acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
(~f1.1) goto (8|M0)                          L13312                  L13312                
L9104:
        addc (8|M0)              r3.0<1>:ud    r87.0<1;1,0>:ud   r75.7<0;1,0>:ud  {AccWrEn,Compacted,A@1}
        add3 (8|M0)              r4.0<1>:ud    acc0.0<1;0>:ud    r88.0<1;0>:ud     r76.1<0>:ud     
        addc (8|M0)              r5.0<1>:ud    r3.0<1;1,0>:ud    0x80:ud              {AccWrEn,Compacted,I@2}
        mov (8|M0)               r6.0<2>:d     r3.0<1;1,0>:d                   
        mov (8|M0)               r6.1<2>:d     r4.0<1;1,0>:d                    {I@3}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r9.0<1>:ud    r3.0<1;1,0>:ud    0x100:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r10      r6      null:0  0x0            0x04403580           {A@3,$4} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r14.1<2>:ud   r8.0<1;1,0>:ud    r4.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r14.0<2>:d    r5.0<1;1,0>:d                   
        addc (8|M0)              r17.0<1>:ud   r3.0<1;1,0>:ud    0x180:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r18      r14     null:0  0x0            0x04403580           {A@2,$5} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r22.1<2>:ud   r16.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r22.0<2>:d    r9.0<1;1,0>:d                   
        addc (8|M0)              r25.0<1>:ud   r3.0<1;1,0>:ud    0x200:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r26      r22     null:0  0x0            0x04403580           {A@2,$6} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r30.1<2>:ud   r24.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,$4.src}
        mov (8|M0)               r30.0<2>:d    r17.0<1;1,0>:d                  
        addc (8|M0)              r7.0<1>:ud    r3.0<1;1,0>:ud    0x280:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r32      r30     null:0  0x0            0x04403580           {A@2,$7} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r36.1<2>:ud   r6.0<1;1,0>:ud    r4.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r5.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r36.0<2>:d    r25.0<1;1,0>:d                  
        addc (8|M0)              r8.0<1>:ud    r3.0<1;1,0>:ud    0x300:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r38      r36     null:0  0x0            0x04403580           {A@2,$8} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r14.1<2>:ud   r5.0<1;1,0>:ud    r4.0<1;1,0>:ud   {Compacted,$5.src}
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r14.0<2>:d    r7.0<1;1,0>:d                   
        addc (8|M0)              r16.0<1>:ud   r3.0<1;1,0>:ud    0x380:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r42      r14     null:0  0x0            0x04403580           {A@2,$9} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r22.1<2>:ud   r9.0<1;1,0>:ud    r4.0<1;1,0>:ud   {Compacted,$6.src}
        mov (8|M0)               r17.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r22.0<2>:d    r8.0<1;1,0>:d                   
        add (8|M0)               r24.1<2>:ud   r17.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,I@2}
        send.ugm (8|M0)          r46      r22     null:0  0x0            0x04403580           {A@2,$10} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r24.0<2>:d    r16.0<1;1,0>:d                  
        send.ugm (8|M0)          r50      r24     null:0  0x0            0x04403580           {A@1,$11} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mul (8|M0)               acc0.0<1>:f   r92.0<1;1,0>:f    r13.0<1;1,0>:f   {Compacted,$4.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r12.0<1;0>:f      r91.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r11.0<1;0>:f      r90.0<1>:f      
        mul (8|M0)               acc1.0<1>:f   r96.0<1;1,0>:f    r21.0<1;1,0>:f   {Compacted,$5.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r10.0<1;0>:f      r89.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r20.0<1;0>:f      r95.0<1>:f      
        add (8|M0)               acc0.0<1>:f   r80.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r19.0<1;0>:f      r94.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r100.0<1;1,0>:f   r29.0<1;1,0>:f   {Compacted,$6.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r18.0<1;0>:f      r93.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r28.0<1;0>:f      r99.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r27.0<1;0>:f      r98.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r104.0<1;1,0>:f   r35.0<1;1,0>:f   {Compacted,$7.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r26.0<1;0>:f      r97.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r34.0<1;0>:f      r103.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r33.0<1;0>:f      r102.0<1>:f     
        mul (8|M0)               acc2.0<1>:f   r108.0<1;1,0>:f   r41.0<1;1,0>:f   {Compacted,$8.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r32.0<1;0>:f      r101.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r40.0<1;0>:f      r107.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r39.0<1;0>:f      r106.0<1>:f     
        mul (8|M0)               acc2.0<1>:f   r112.0<1;1,0>:f   r45.0<1;1,0>:f   {Compacted,$9.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r38.0<1;0>:f      r105.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r44.0<1;0>:f      r111.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r43.0<1;0>:f      r110.0<1>:f     
        mul (8|M0)               acc2.0<1>:f   r116.0<1;1,0>:f   r49.0<1;1,0>:f   {Compacted,$10.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r42.0<1;0>:f      r109.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r48.0<1;0>:f      r115.0<1>:f     
        mul (8|M0)               acc3.0<1>:f   r120.0<1;1,0>:f   r53.0<1;1,0>:f   {Compacted,$11.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r47.0<1;0>:f      r114.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r52.0<1;0>:f      r119.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r46.0<1;0>:f      r113.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     r51.0<1;0>:f      r118.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r50.0<1;0>:f      r117.0<1>:f     
        add (8|M0)               r80.0<1>:f    acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
(~f1.0) goto (8|M0)                          L13312                  L13312                
L10160:
        addc (8|M0)              r3.0<1>:ud    r87.0<1;1,0>:ud   r76.2<0;1,0>:ud  {AccWrEn,Compacted,A@1}
        add3 (8|M0)              r4.0<1>:ud    acc0.0<1;0>:ud    r88.0<1;0>:ud     r76.3<0>:ud     
        addc (8|M0)              r5.0<1>:ud    r3.0<1;1,0>:ud    0x80:ud              {AccWrEn,Compacted,I@2}
        mov (8|M0)               r6.0<2>:d     r3.0<1;1,0>:d                   
        mov (8|M0)               r6.1<2>:d     r4.0<1;1,0>:d                    {I@3}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r9.0<1>:ud    r3.0<1;1,0>:ud    0x100:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r10      r6      null:0  0x0            0x04403580           {A@3,$12} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r14.1<2>:ud   r8.0<1;1,0>:ud    r4.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r14.0<2>:d    r5.0<1;1,0>:d                   
        addc (8|M0)              r17.0<1>:ud   r3.0<1;1,0>:ud    0x180:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r18      r14     null:0  0x0            0x04403580           {A@2,$13} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r22.1<2>:ud   r16.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r22.0<2>:d    r9.0<1;1,0>:d                   
        addc (8|M0)              r25.0<1>:ud   r3.0<1;1,0>:ud    0x200:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r26      r22     null:0  0x0            0x04403580           {A@2,$14} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r30.1<2>:ud   r24.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,$12.src}
        mov (8|M0)               r30.0<2>:d    r17.0<1;1,0>:d                  
        addc (8|M0)              r7.0<1>:ud    r3.0<1;1,0>:ud    0x280:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r32      r30     null:0  0x0            0x04403580           {A@2,$15} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r36.1<2>:ud   r6.0<1;1,0>:ud    r4.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r5.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r36.0<2>:d    r25.0<1;1,0>:d                  
        addc (8|M0)              r8.0<1>:ud    r3.0<1;1,0>:ud    0x300:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r38      r36     null:0  0x0            0x04403580           {A@2,$0} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r14.1<2>:ud   r5.0<1;1,0>:ud    r4.0<1;1,0>:ud   {Compacted,$13.src}
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r14.0<2>:d    r7.0<1;1,0>:d                   
        addc (8|M0)              r16.0<1>:ud   r3.0<1;1,0>:ud    0x380:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r42      r14     null:0  0x0            0x04403580           {A@2,$1} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r22.1<2>:ud   r9.0<1;1,0>:ud    r4.0<1;1,0>:ud   {Compacted,$14.src}
        mov (8|M0)               r17.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r22.0<2>:d    r8.0<1;1,0>:d                   
        add (8|M0)               r24.1<2>:ud   r17.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,I@2}
        send.ugm (8|M0)          r46      r22     null:0  0x0            0x04403580           {A@2,$2} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r24.0<2>:d    r16.0<1;1,0>:d                  
        send.ugm (8|M0)          r50      r24     null:0  0x0            0x04403580           {A@1,$3} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mul (8|M0)               acc0.0<1>:f   r92.0<1;1,0>:f    r13.0<1;1,0>:f   {Compacted,$12.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r12.0<1;0>:f      r91.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r11.0<1;0>:f      r90.0<1>:f      
        mul (8|M0)               acc1.0<1>:f   r96.0<1;1,0>:f    r21.0<1;1,0>:f   {Compacted,$13.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r10.0<1;0>:f      r89.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r20.0<1;0>:f      r95.0<1>:f      
        add (8|M0)               acc0.0<1>:f   r79.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r19.0<1;0>:f      r94.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r100.0<1;1,0>:f   r29.0<1;1,0>:f   {Compacted,$14.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r18.0<1;0>:f      r93.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r28.0<1;0>:f      r99.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r27.0<1;0>:f      r98.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r104.0<1;1,0>:f   r35.0<1;1,0>:f   {Compacted,$15.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r26.0<1;0>:f      r97.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r34.0<1;0>:f      r103.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r33.0<1;0>:f      r102.0<1>:f     
        mul (8|M0)               acc2.0<1>:f   r108.0<1;1,0>:f   r41.0<1;1,0>:f   {Compacted,$0.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r32.0<1;0>:f      r101.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r40.0<1;0>:f      r107.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r39.0<1;0>:f      r106.0<1>:f     
        mul (8|M0)               acc2.0<1>:f   r112.0<1;1,0>:f   r45.0<1;1,0>:f   {Compacted,$1.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r38.0<1;0>:f      r105.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r44.0<1;0>:f      r111.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r43.0<1;0>:f      r110.0<1>:f     
        mul (8|M0)               acc2.0<1>:f   r116.0<1;1,0>:f   r49.0<1;1,0>:f   {Compacted,$2.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r42.0<1;0>:f      r109.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r48.0<1;0>:f      r115.0<1>:f     
        mul (8|M0)               acc3.0<1>:f   r120.0<1;1,0>:f   r53.0<1;1,0>:f   {Compacted,$3.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r47.0<1;0>:f      r114.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r52.0<1;0>:f      r119.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r46.0<1;0>:f      r113.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     r51.0<1;0>:f      r118.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r50.0<1;0>:f      r117.0<1>:f     
        add (8|M0)               r79.0<1>:f    acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
(~f0.1) goto (8|M0)                          L13312                  L13312                
L11216:
        addc (8|M0)              r3.0<1>:ud    r87.0<1;1,0>:ud   r76.4<0;1,0>:ud  {AccWrEn,Compacted,A@1}
        add3 (8|M0)              r4.0<1>:ud    acc0.0<1;0>:ud    r88.0<1;0>:ud     r76.5<0>:ud     
        addc (8|M0)              r5.0<1>:ud    r3.0<1;1,0>:ud    0x80:ud              {AccWrEn,Compacted,I@2}
        mov (8|M0)               r6.0<2>:d     r3.0<1;1,0>:d                   
        mov (8|M0)               r6.1<2>:d     r4.0<1;1,0>:d                    {I@3}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r9.0<1>:ud    r3.0<1;1,0>:ud    0x100:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r10      r6      null:0  0x0            0x04403580           {A@3,$4} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r14.1<2>:ud   r8.0<1;1,0>:ud    r4.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r14.0<2>:d    r5.0<1;1,0>:d                   
        addc (8|M0)              r17.0<1>:ud   r3.0<1;1,0>:ud    0x180:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r18      r14     null:0  0x0            0x04403580           {A@2,$5} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r22.1<2>:ud   r16.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r22.0<2>:d    r9.0<1;1,0>:d                   
        addc (8|M0)              r25.0<1>:ud   r3.0<1;1,0>:ud    0x200:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r26      r22     null:0  0x0            0x04403580           {A@2,$6} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r30.1<2>:ud   r24.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,$4.src}
        mov (8|M0)               r30.0<2>:d    r17.0<1;1,0>:d                  
        addc (8|M0)              r7.0<1>:ud    r3.0<1;1,0>:ud    0x280:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r32      r30     null:0  0x0            0x04403580           {A@2,$7} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r36.1<2>:ud   r6.0<1;1,0>:ud    r4.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r5.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r36.0<2>:d    r25.0<1;1,0>:d                  
        addc (8|M0)              r8.0<1>:ud    r3.0<1;1,0>:ud    0x300:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r38      r36     null:0  0x0            0x04403580           {A@2,$8} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r14.1<2>:ud   r5.0<1;1,0>:ud    r4.0<1;1,0>:ud   {Compacted,$5.src}
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r14.0<2>:d    r7.0<1;1,0>:d                   
        addc (8|M0)              r16.0<1>:ud   r3.0<1;1,0>:ud    0x380:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r42      r14     null:0  0x0            0x04403580           {A@2,$9} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r22.1<2>:ud   r9.0<1;1,0>:ud    r4.0<1;1,0>:ud   {Compacted,$6.src}
        mov (8|M0)               r17.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r22.0<2>:d    r8.0<1;1,0>:d                   
        add (8|M0)               r24.1<2>:ud   r17.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,I@2}
        send.ugm (8|M0)          r46      r22     null:0  0x0            0x04403580           {A@2,$10} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r24.0<2>:d    r16.0<1;1,0>:d                  
        send.ugm (8|M0)          r50      r24     null:0  0x0            0x04403580           {A@1,$11} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mul (8|M0)               acc0.0<1>:f   r92.0<1;1,0>:f    r13.0<1;1,0>:f   {Compacted,$4.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r12.0<1;0>:f      r91.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r11.0<1;0>:f      r90.0<1>:f      
        mul (8|M0)               acc1.0<1>:f   r96.0<1;1,0>:f    r21.0<1;1,0>:f   {Compacted,$5.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r10.0<1;0>:f      r89.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r20.0<1;0>:f      r95.0<1>:f      
        add (8|M0)               acc0.0<1>:f   r78.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r19.0<1;0>:f      r94.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r100.0<1;1,0>:f   r29.0<1;1,0>:f   {Compacted,$6.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r18.0<1;0>:f      r93.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r28.0<1;0>:f      r99.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r27.0<1;0>:f      r98.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r104.0<1;1,0>:f   r35.0<1;1,0>:f   {Compacted,$7.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r26.0<1;0>:f      r97.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r34.0<1;0>:f      r103.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r33.0<1;0>:f      r102.0<1>:f     
        mul (8|M0)               acc2.0<1>:f   r108.0<1;1,0>:f   r41.0<1;1,0>:f   {Compacted,$8.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r32.0<1;0>:f      r101.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r40.0<1;0>:f      r107.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r39.0<1;0>:f      r106.0<1>:f     
        mul (8|M0)               acc2.0<1>:f   r112.0<1;1,0>:f   r45.0<1;1,0>:f   {Compacted,$9.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r38.0<1;0>:f      r105.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r44.0<1;0>:f      r111.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r43.0<1;0>:f      r110.0<1>:f     
        mul (8|M0)               acc2.0<1>:f   r116.0<1;1,0>:f   r49.0<1;1,0>:f   {Compacted,$10.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r42.0<1;0>:f      r109.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r48.0<1;0>:f      r115.0<1>:f     
        mul (8|M0)               acc3.0<1>:f   r120.0<1;1,0>:f   r53.0<1;1,0>:f   {Compacted,$11.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r47.0<1;0>:f      r114.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r52.0<1;0>:f      r119.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r46.0<1;0>:f      r113.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     r51.0<1;0>:f      r118.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r50.0<1;0>:f      r117.0<1>:f     
        add (8|M0)               r78.0<1>:f    acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
(~f0.0) goto (8|M0)                          L13312                  L13312                
L12272:
        addc (8|M0)              r3.0<1>:ud    r87.0<1;1,0>:ud   r76.6<0;1,0>:ud  {AccWrEn,Compacted,A@1}
        add3 (8|M0)              r4.0<1>:ud    acc0.0<1;0>:ud    r88.0<1;0>:ud     r76.7<0>:ud     
        addc (8|M0)              r5.0<1>:ud    r3.0<1;1,0>:ud    0x80:ud              {AccWrEn,Compacted,I@2}
        mov (8|M0)               r6.0<2>:d     r3.0<1;1,0>:d                   
        mov (8|M0)               r6.1<2>:d     r4.0<1;1,0>:d                    {I@3}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r9.0<1>:ud    r3.0<1;1,0>:ud    0x100:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r10      r6      null:0  0x0            0x04403580           {A@3,$12} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r14.1<2>:ud   r8.0<1;1,0>:ud    r4.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r14.0<2>:d    r5.0<1;1,0>:d                   
        addc (8|M0)              r17.0<1>:ud   r3.0<1;1,0>:ud    0x180:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r18      r14     null:0  0x0            0x04403580           {A@2,$13} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r22.1<2>:ud   r16.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r22.0<2>:d    r9.0<1;1,0>:d                   
        addc (8|M0)              r25.0<1>:ud   r3.0<1;1,0>:ud    0x200:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r26      r22     null:0  0x0            0x04403580           {A@2,$14} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r30.1<2>:ud   r24.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,$12.src}
        mov (8|M0)               r30.0<2>:d    r17.0<1;1,0>:d                  
        addc (8|M0)              r7.0<1>:ud    r3.0<1;1,0>:ud    0x280:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r32      r30     null:0  0x0            0x04403580           {A@2,$15} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r36.1<2>:ud   r6.0<1;1,0>:ud    r4.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r5.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r36.0<2>:d    r25.0<1;1,0>:d                  
        addc (8|M0)              r8.0<1>:ud    r3.0<1;1,0>:ud    0x300:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r38      r36     null:0  0x0            0x04403580           {A@2,$0} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r14.1<2>:ud   r5.0<1;1,0>:ud    r4.0<1;1,0>:ud   {Compacted,$13.src}
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r14.0<2>:d    r7.0<1;1,0>:d                   
        addc (8|M0)              r16.0<1>:ud   r3.0<1;1,0>:ud    0x380:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r42      r14     null:0  0x0            0x04403580           {A@2,$1} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r22.1<2>:ud   r9.0<1;1,0>:ud    r4.0<1;1,0>:ud   {Compacted,$14.src}
        mov (8|M0)               r17.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r22.0<2>:d    r8.0<1;1,0>:d                   
        add (8|M0)               r24.1<2>:ud   r17.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,I@2}
        send.ugm (8|M0)          r46      r22     null:0  0x0            0x04403580           {A@2,$2} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r24.0<2>:d    r16.0<1;1,0>:d                  
        send.ugm (8|M0)          r50      r24     null:0  0x0            0x04403580           {A@1,$3} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mul (8|M0)               acc0.0<1>:f   r92.0<1;1,0>:f    r13.0<1;1,0>:f   {Compacted,$12.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r12.0<1;0>:f      r91.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r11.0<1;0>:f      r90.0<1>:f      
        mul (8|M0)               acc1.0<1>:f   r96.0<1;1,0>:f    r21.0<1;1,0>:f   {Compacted,$13.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r10.0<1;0>:f      r89.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r20.0<1;0>:f      r95.0<1>:f      
        add (8|M0)               acc0.0<1>:f   r77.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r19.0<1;0>:f      r94.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r100.0<1;1,0>:f   r29.0<1;1,0>:f   {Compacted,$14.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r18.0<1;0>:f      r93.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r28.0<1;0>:f      r99.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r27.0<1;0>:f      r98.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r104.0<1;1,0>:f   r35.0<1;1,0>:f   {Compacted,$15.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r26.0<1;0>:f      r97.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r34.0<1;0>:f      r103.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r33.0<1;0>:f      r102.0<1>:f     
        mul (8|M0)               acc2.0<1>:f   r108.0<1;1,0>:f   r41.0<1;1,0>:f   {Compacted,$0.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r32.0<1;0>:f      r101.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r40.0<1;0>:f      r107.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r39.0<1;0>:f      r106.0<1>:f     
        mul (8|M0)               acc2.0<1>:f   r112.0<1;1,0>:f   r45.0<1;1,0>:f   {Compacted,$1.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r38.0<1;0>:f      r105.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r44.0<1;0>:f      r111.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r43.0<1;0>:f      r110.0<1>:f     
        mul (8|M0)               acc2.0<1>:f   r116.0<1;1,0>:f   r49.0<1;1,0>:f   {Compacted,$2.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r42.0<1;0>:f      r109.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r48.0<1;0>:f      r115.0<1>:f     
        mul (8|M0)               acc3.0<1>:f   r120.0<1;1,0>:f   r53.0<1;1,0>:f   {Compacted,$3.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r47.0<1;0>:f      r114.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r52.0<1;0>:f      r119.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r46.0<1;0>:f      r113.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     r51.0<1;0>:f      r118.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r50.0<1;0>:f      r117.0<1>:f     
        add (8|M0)               r77.0<1>:f    acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
L13312:
        join (8|M0)                          L13440                                
L13328:
(W)     add (1|M0)               r86.3<1>:d    r86.3<0;1,0>:d    1:w               {Compacted}
(W)     addc (1|M0)              r121.0<1>:ud  r86.4<0;1,0>:ud   0xB0:ud              {AccWrEn,A@1}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r86.3<0;1,0>:ud   r74.1<0;1,0>:ud  {I@2}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r74.2<1>:ud   r3.0<0;1,0>:ud    r74.2<0;1,0>:ud  {I@1}
(~f1.1) goto (8|M0)                          L13440                  L13440                
L13408:
(W)     mov (1|M0)               r86.4<1>:d    r121.0<0;1,0>:d                 
(W)     jmpi                                 L1264                                
L13440:
        join (8|M0)                          L19152                                
L13456:
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r2.0<0;1,0>:d     0:w              
(f0.1)  goto (8|M0)                          L19152                  L19152                
L13488:
(W)     mov (8|M0)               r4.0<1>:f     0.0:f                               {Compacted}
        mov (8|M0)               r4.0<1>:f     r84.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r2.2<1>:d     r74.0<0;1,0>:d    2:w               {Compacted}
(W)     mov (4|M0)               r5.0<1>:ud    r4.4<1;1,0>:ud                   {F@1}
        cmp (8|M0)    (eq)f1.1   null<1>:ud    r73.0<0;1,0>:ud   r73.0<0;1,0>:ud              
(W)     addc (1|M0)              r122.0<1>:ud  r2.2<0;1,0>:ud    r1.4<0;1,0>:ud   {AccWrEn,I@3}
(W)     add (4|M0)               r6.0<1>:f     r4.0<1;1,0>:f     r5.0<1;1,0>:f    {I@3}
(W)     shr (1|M0)               r2.3<1>:ud    r74.0<0;1,0>:ud   30:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r6.4<1>:f     r6.0<0;1,0>:f     r6.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.5<1>:f     r6.1<0;1,0>:f     r6.3<0;1,0>:f   
(W)     mov (1|M0)               r86.7<1>:f    0xB5BFBE8E:f                              
(W)     mov (1|M0)               r121.1<1>:f   0xBF317200:f                              
(W)     add3 (1|M0)              r86.5<1>:ud   r3.0<0;0>:ud      r2.3<0;0>:ud      r1.5<0>:ud       {I@1}
(W)     add (1|M0)               r86.6<1>:f    r6.4<0;1,0>:f     r6.5<0;1,0>:f    {F@3}
(~f1.1) goto (8|M0)                          L14176                  L14176                
L13712:
(W)     mul (1|M0)               r2.2<1>:f     r86.6<0;1,0>:f    r2.1<0;1,0>:f    {F@1}
(W)     mov (1|M0)               r2.4<1>:ud    0x4F800000:ud                             
(W)     mul (1|M0)               r2.3<1>:f     r2.2<0;1,0>:f     -1.442695e+00:f               {A@1}
(W)     cmp (1|M0)    (gt)f0.0   null<1>:f     r2.2<0;1,0>:f     105.0:f              
(W)     rndz (1|M0)              r3.0<1>:f     r2.3<0;1,0>:f                    {Compacted,F@2}
(W)     cmp (1|M0)    (lt)f1.0   null<1>:f     r2.2<0;1,0>:f     -105.0:f              
(W)     mad (1|M0)               r3.2<1>:f     -r2.2<0;0>:f      r121.1<0;0>:f     r3.0<0>:f        {F@2}
(W)     math.exp (1|M0)          r5.0<1>:f     r3.0<0;1,0>:f                    {$4}
(W)     mad (1|M0)               r4.2<1>:f     r3.2<0;0>:f       r86.7<0;0>:f      r3.0<0>:f        {F@1}
(W)     mov (1|M0)               r4.0<2>:d     r122.0<0;1,0>:d                 
(W)     mul (1|M0)               r3.1<1>:f     r4.2<0;1,0>:f     1.442695e+00:f               {F@1}
(W)     mov (1|M0)               r4.1<2>:d     r86.5<0;1,0>:d                  
        sync.nop                             null                             {Compacted,F@1}
(W)     math.exp (1|M0)          r5.1<1>:f     r3.1<0;1,0>:f                    {$5}
        sync.nop                             null                             {Compacted,$5.dst}
(W)     mul (1|M0)               r6.0<1>:f     r5.0<0;1,0>:f     r5.1<0;1,0>:f    {Compacted,$4.dst}
(W)     add (1|M0)               r7.0<1>:f     r6.0<0;1,0>:f     1.0:f               {Compacted,F@1}
(W&~f0.0) sel (1|M0)             r8.0<1>:f     r7.0<0;1,0>:f     1.0:f               {F@1}
(W&~f1.0) sel (1|M0)             r9.0<1>:f     r8.0<0;1,0>:f     inf:f               {F@1}
(W)     and (1|M0)    (eq)f0.0   r2.3<1>:d     r9.0<0;1,0>:d     2139095040:d               {F@1}
(W)     cmp (1|M0)    (ge)f0.1   null<1>:ud    r2.3<0;1,0>:ud    0x64000000:ud              {I@1}
(W&f0.0) sel (1|M0)              r9.1<1>:f     r2.4<0;1,0>:f     1.0:f              
(W&~f0.1) sel (1|M0)             r4.2<1>:f     r9.1<0;1,0>:f     0x2F800000:f               {F@1}
(W)     and (1|M0)    (eq)f0.1   null<1>:d     r9.0<0;1,0>:d     8388607:d               {F@1}
(W)     mul (1|M0)               r3.0<1>:f     r9.0<0;1,0>:f     r4.2<0;1,0>:f    {Compacted}
(W)     math.inv (1|M0)          r4.3<1>:f     r3.0<0;1,0>:f                    {@1,$6}
(W&~f0.1) cmp (1|M0)  (eq)f0.1   null<1>:d     r2.3<0;1,0>:d     0:w              
(W)     mul (1|M0)               r5.0<1>:f     r4.3<0;1,0>:f     r2.2<0;1,0>:f    {$6.dst}
(W)     mul (1|M0)               r6.0<1>:f     r5.0<0;1,0>:f     r4.2<0;1,0>:f    {Compacted,F@1}
(W)     not (1|M0)               f0.0<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
(W&f0.0) cmp (1|M0)   (eq)f0.0   null<1>:f     r2.2<0;1,0>:f     r9.0<0;1,0>:f    {I@1}
(W&~f0.0) sel (1|M0)             r8.0<1>:f     r6.0<0;1,0>:f     1.0:f               {F@2}
(W)     send.ugm (1|M0)          null     r4      r8:1    0x0            0x02008584           {A@1,$7} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L14176:
        join (8|M0)                          L19152                                
L14192:
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r2.0<0;1,0>:d     1:w              
(f0.0)  goto (8|M0)                          L19152                  L19152                
L14224:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r83.0<1;1,0>:ud                 
        sync.nop                             null                             {Compacted,$7.src}
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.2<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.3<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r121.2<1>:f   r2.2<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L14864                  L14864                
L14360:
(W)     mul (1|M0)               r2.2<1>:f     r121.2<0;1,0>:f   r2.1<0;1,0>:f    {F@1}
(W)     mov (1|M0)               r2.4<1>:ud    0x4F800000:ud                             
(W)     mul (1|M0)               r2.3<1>:f     r2.2<0;1,0>:f     -1.442695e+00:f               {F@1}
(W)     cmp (1|M0)    (gt)f1.0   null<1>:f     r2.2<0;1,0>:f     105.0:f              
(W)     rndz (1|M0)              r3.0<1>:f     r2.3<0;1,0>:f                    {Compacted,F@2}
(W)     cmp (1|M0)    (lt)f0.1   null<1>:f     r2.2<0;1,0>:f     -105.0:f              
(W)     mad (1|M0)               r3.2<1>:f     -r2.2<0;0>:f      r121.1<0;0>:f     r3.0<0>:f        {F@2}
(W)     math.exp (1|M0)          r5.0<1>:f     r3.0<0;1,0>:f                    {$8}
(W)     mad (1|M0)               r4.0<1>:f     r3.2<0;0>:f       r86.7<0;0>:f      r3.0<0>:f        {F@1}
(W)     shr (1|M0)               r7.1<1>:ud    r1.7<0;1,0>:ud    30:w              
(W)     mul (1|M0)               r3.1<1>:f     r4.0<0;1,0>:f     1.442695e+00:f               {F@1}
(W)     math.exp (1|M0)          r5.1<1>:f     r3.1<0;1,0>:f                    {@1,$9}
        sync.nop                             null                             {Compacted,$9.dst}
(W)     mul (1|M0)               r6.0<1>:f     r5.0<0;1,0>:f     r5.1<0;1,0>:f    {Compacted,$8.dst}
(W)     add (1|M0)               r7.0<1>:f     r6.0<0;1,0>:f     1.0:f               {Compacted,F@1}
(W&~f1.0) sel (1|M0)             r8.0<1>:f     r7.0<0;1,0>:f     1.0:f               {F@1}
(W)     shl (1|M0)               r7.0<1>:d     r1.7<0;1,0>:d     2:w               {Compacted,F@1}
(W&~f0.1) sel (1|M0)             r9.0<1>:f     r8.0<0;1,0>:f     inf:f              
(W)     addc (1|M0)              r10.0<1>:ud   r122.0<0;1,0>:ud  r7.0<0;1,0>:ud   {AccWrEn,I@1}
(W)     and (1|M0)    (eq)f1.0   r2.3<1>:d     r9.0<0;1,0>:d     2139095040:d               {F@1}
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r12.0<2>:d    r10.0<0;1,0>:d                   {I@3}
(W)     add3 (1|M0)              r12.1<2>:ud   r11.0<0;0>:ud     r86.5<0;0>:ud     r7.1<0>:ud       {I@2}
(W&f1.0) sel (1|M0)              r9.1<1>:f     r2.4<0;1,0>:f     1.0:f              
(W)     cmp (1|M0)    (ge)f0.0   null<1>:ud    r2.3<0;1,0>:ud    0x64000000:ud             
(W)     and (1|M0)    (eq)f1.0   null<1>:d     r9.0<0;1,0>:d     8388607:d               {F@1}
(W&~f0.0) sel (1|M0)             r4.0<1>:f     r9.1<0;1,0>:f     0x2F800000:f              
(W&~f1.0) cmp (1|M0)  (eq)f1.0   null<1>:d     r2.3<0;1,0>:d     0:w              
(W)     mul (1|M0)               r3.0<1>:f     r9.0<0;1,0>:f     r4.0<0;1,0>:f    {Compacted,F@1}
(W)     math.inv (1|M0)          r4.1<1>:f     r3.0<0;1,0>:f                    {@1,$10}
(W)     not (1|M0)               f0.1<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
(W)     mul (1|M0)               r5.0<1>:f     r4.1<0;1,0>:f     r2.2<0;1,0>:f    {$10.dst}
(W)     mul (1|M0)               r6.0<1>:f     r5.0<0;1,0>:f     r4.0<0;1,0>:f    {Compacted,F@1}
(W&f0.1) cmp (1|M0)   (eq)f0.1   null<1>:f     r2.2<0;1,0>:f     r9.0<0;1,0>:f    {I@1}
(W&~f0.1) sel (1|M0)             r8.0<1>:f     r6.0<0;1,0>:f     1.0:f               {F@2}
(W)     send.ugm (1|M0)          null     r12     r8:1    0x0            0x02008584           {A@1,$11} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L14864:
        join (8|M0)                          L19152                                
L14880:
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r2.0<0;1,0>:ud    0x2:uw             
(~f1.0) goto (8|M0)                          L19152                  L19152                
L14912:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r82.0<1;1,0>:ud                 
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.2<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.3<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r121.3<1>:f   r2.2<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L15560                  L15560                
L15040:
(W)     mul (1|M0)               r2.2<1>:f     r121.3<0;1,0>:f   r2.1<0;1,0>:f    {F@1}
(W)     mov (1|M0)               r2.4<1>:ud    0x4F800000:ud                             
(W)     mul (1|M0)               r2.3<1>:f     r2.2<0;1,0>:f     -1.442695e+00:f               {F@1}
(W)     cmp (1|M0)    (gt)f0.1   null<1>:f     r2.2<0;1,0>:f     105.0:f              
(W)     rndz (1|M0)              r3.0<1>:f     r2.3<0;1,0>:f                    {Compacted,F@2}
(W)     cmp (1|M0)    (lt)f0.0   null<1>:f     r2.2<0;1,0>:f     -105.0:f              
(W)     mad (1|M0)               r3.2<1>:f     -r2.2<0;0>:f      r121.1<0;0>:f     r3.0<0>:f        {F@2}
(W)     math.exp (1|M0)          r5.0<1>:f     r3.0<0;1,0>:f                    {$12}
(W)     mad (1|M0)               r4.0<1>:f     r3.2<0;0>:f       r86.7<0;0>:f      r3.0<0>:f        {F@1}
(W)     shr (1|M0)               r7.1<1>:ud    r1.7<0;1,0>:ud    29:w              
(W)     mul (1|M0)               r3.1<1>:f     r4.0<0;1,0>:f     1.442695e+00:f               {F@1}
(W)     math.exp (1|M0)          r5.1<1>:f     r3.1<0;1,0>:f                    {@1,$13}
        sync.nop                             null                             {Compacted,$13.dst}
(W)     mul (1|M0)               r6.0<1>:f     r5.0<0;1,0>:f     r5.1<0;1,0>:f    {Compacted,$12.dst}
(W)     add (1|M0)               r7.0<1>:f     r6.0<0;1,0>:f     1.0:f               {Compacted,F@1}
        sync.nop                             null                             {Compacted,$11.src}
(W&~f0.1) sel (1|M0)             r8.0<1>:f     r7.0<0;1,0>:f     1.0:f               {F@1}
(W)     shl (1|M0)               r7.0<1>:d     r1.7<0;1,0>:d     3:w               {Compacted,F@1}
(W&~f0.0) sel (1|M0)             r9.0<1>:f     r8.0<0;1,0>:f     inf:f              
(W)     addc (1|M0)              r10.0<1>:ud   r122.0<0;1,0>:ud  r7.0<0;1,0>:ud   {AccWrEn,I@1}
(W)     and (1|M0)    (eq)f0.1   r2.3<1>:d     r9.0<0;1,0>:d     2139095040:d               {F@1}
(W)     and (1|M0)    (eq)f0.0   null<1>:d     r9.0<0;1,0>:d     8388607:d              
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r12.0<2>:d    r10.0<0;1,0>:d                   {I@4}
(W)     cmp (1|M0)    (ge)f1.0   null<1>:ud    r2.3<0;1,0>:ud    0x64000000:ud              {I@4}
(W&f0.1) sel (1|M0)              r9.1<1>:f     r2.4<0;1,0>:f     1.0:f              
(W&~f0.0) cmp (1|M0)  (eq)f0.0   null<1>:d     r2.3<0;1,0>:d     0:w              
(W)     add3 (1|M0)              r12.1<2>:ud   r11.0<0;0>:ud     r86.5<0;0>:ud     r7.1<0>:ud       {I@4}
(W&~f1.0) sel (1|M0)             r4.0<1>:f     r9.1<0;1,0>:f     0x2F800000:f               {F@1}
(W)     mul (1|M0)               r3.0<1>:f     r9.0<0;1,0>:f     r4.0<0;1,0>:f    {Compacted,F@1}
(W)     not (1|M0)               f1.0<1>:uw    f0.0<0;1,0>:uw                   {Compacted}
        sync.nop                             null                             {Compacted,F@1}
(W)     math.inv (1|M0)          r4.1<1>:f     r3.0<0;1,0>:f                    {$14}
(W&f1.0) cmp (1|M0)   (eq)f1.0   null<1>:f     r2.2<0;1,0>:f     r9.0<0;1,0>:f    {I@1}
(W)     mul (1|M0)               r5.0<1>:f     r4.1<0;1,0>:f     r2.2<0;1,0>:f    {$14.dst}
(W)     mul (1|M0)               r6.0<1>:f     r5.0<0;1,0>:f     r4.0<0;1,0>:f    {Compacted,F@1}
(W&~f1.0) sel (1|M0)             r8.0<1>:f     r6.0<0;1,0>:f     1.0:f               {F@1}
(W)     send.ugm (1|M0)          null     r12     r8:1    0x0            0x02008584           {A@1,$15} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L15560:
        join (8|M0)                          L19152                                
L15576:
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r2.0<0;1,0>:d     3:w              
(f0.1)  goto (8|M0)                          L19152                  L19152                
L15608:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r81.0<1;1,0>:ud                 
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.2<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.3<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r121.4<1>:f   r2.2<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L16280                  L16280                
L15736:
(W)     mul (1|M0)               r2.2<1>:f     r121.4<0;1,0>:f   r2.1<0;1,0>:f    {F@1}
(W)     mov (1|M0)               r2.4<1>:ud    0x4F800000:ud                             
(W)     mul (1|M0)               r2.3<1>:f     r2.2<0;1,0>:f     -1.442695e+00:f               {F@1}
(W)     cmp (1|M0)    (gt)f0.0   null<1>:f     r2.2<0;1,0>:f     105.0:f              
(W)     rndz (1|M0)              r3.0<1>:f     r2.3<0;1,0>:f                    {Compacted,F@2}
(W)     cmp (1|M0)    (lt)f1.0   null<1>:f     r2.2<0;1,0>:f     -105.0:f              
(W)     mad (1|M0)               r3.2<1>:f     -r2.2<0;0>:f      r121.1<0;0>:f     r3.0<0>:f        {F@2}
(W)     math.exp (1|M0)          r5.0<1>:f     r3.0<0;1,0>:f                    {$0}
(W)     mad (1|M0)               r4.0<1>:f     r3.2<0;0>:f       r86.7<0;0>:f      r3.0<0>:f        {F@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r1.7<0;1,0>:ud    0xC:uw             
(W)     mul (1|M0)               r3.1<1>:f     r4.0<0;1,0>:f     1.442695e+00:f               {F@1}
(W)     mach (1|M0)              r11.0<1>:ud   r1.7<0;1,0>:ud    0xC:ud              {AccWrEn}
        sync.nop                             null                             {Compacted,F@1}
(W)     math.exp (1|M0)          r5.1<1>:f     r3.1<0;1,0>:f                    {$1}
        sync.nop                             null                             {Compacted,$1.dst}
(W)     mul (1|M0)               r6.0<1>:f     r5.0<0;1,0>:f     r5.1<0;1,0>:f    {Compacted,$0.dst}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r7.0<1>:f     r6.0<0;1,0>:f     1.0:f               {Compacted,F@1}
        sync.allrd                           ($11,$15)                
(W&~f0.0) sel (1|M0)             r8.0<1>:f     r7.0<0;1,0>:f     1.0:f               {F@1}
(W)     addc (1|M0)              r7.0<1>:ud    r122.0<0;1,0>:ud  r10.0<0;1,0>:ud  {AccWrEn,A@1}
(W&~f1.0) sel (1|M0)             r9.0<1>:f     r8.0<0;1,0>:f     inf:f              
(W)     mov (1|M0)               r12.0<2>:d    r7.0<0;1,0>:d                    {I@1}
(W)     and (1|M0)    (eq)f0.0   r2.3<1>:d     r9.0<0;1,0>:d     2139095040:d               {F@1}
(W)     cmp (1|M0)    (ge)f0.1   null<1>:ud    r2.3<0;1,0>:ud    0x64000000:ud              {I@1}
(W&f0.0) sel (1|M0)              r9.1<1>:f     r2.4<0;1,0>:f     1.0:f              
(W&~f0.1) sel (1|M0)             r4.0<1>:f     r9.1<0;1,0>:f     0x2F800000:f               {F@1}
(W)     and (1|M0)    (eq)f0.1   null<1>:d     r9.0<0;1,0>:d     8388607:d               {F@1}
(W)     mul (1|M0)               r3.0<1>:f     r9.0<0;1,0>:f     r4.0<0;1,0>:f    {Compacted}
(W)     math.inv (1|M0)          r4.1<1>:f     r3.0<0;1,0>:f                    {@1,$2}
(W&~f0.1) cmp (1|M0)  (eq)f0.1   null<1>:d     r2.3<0;1,0>:d     0:w              
(W)     mul (1|M0)               r5.0<1>:f     r4.1<0;1,0>:f     r2.2<0;1,0>:f    {$2.dst}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               r6.0<1>:f     r5.0<0;1,0>:f     r4.0<0;1,0>:f    {Compacted,F@1}
(W)     not (1|M0)               f0.0<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
(W)     add3 (1|M0)              r12.1<2>:ud   r3.0<0;0>:ud      r86.5<0;0>:ud     r11.0<0>:ud      {I@2}
(W&f0.0) cmp (1|M0)   (eq)f0.0   null<1>:f     r2.2<0;1,0>:f     r9.0<0;1,0>:f    {I@2}
(W&~f0.0) sel (1|M0)             r8.0<1>:f     r6.0<0;1,0>:f     1.0:f               {F@2}
(W)     send.ugm (1|M0)          null     r12     r8:1    0x0            0x02008584           {A@1,$3} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L16280:
        join (8|M0)                          L19152                                
L16296:
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r2.0<0;1,0>:ud    0x4:uw             
(~f0.0) goto (8|M0)                          L19152                  L19152                
L16328:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r80.0<1;1,0>:ud                 
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.2<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.3<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r121.5<1>:f   r2.2<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L16976                  L16976                
L16456:
(W)     mul (1|M0)               r2.2<1>:f     r121.5<0;1,0>:f   r2.1<0;1,0>:f    {F@1}
(W)     mov (1|M0)               r2.4<1>:ud    0x4F800000:ud                             
(W)     mul (1|M0)               r2.3<1>:f     r2.2<0;1,0>:f     -1.442695e+00:f               {F@1}
(W)     cmp (1|M0)    (gt)f1.0   null<1>:f     r2.2<0;1,0>:f     105.0:f              
(W)     rndz (1|M0)              r3.0<1>:f     r2.3<0;1,0>:f                    {Compacted,F@2}
(W)     cmp (1|M0)    (lt)f0.1   null<1>:f     r2.2<0;1,0>:f     -105.0:f              
(W)     mad (1|M0)               r3.2<1>:f     -r2.2<0;0>:f      r121.1<0;0>:f     r3.0<0>:f        {F@2}
(W)     math.exp (1|M0)          r5.0<1>:f     r3.0<0;1,0>:f                    {$4}
(W)     mad (1|M0)               r4.0<1>:f     r3.2<0;0>:f       r86.7<0;0>:f      r3.0<0>:f        {F@1}
(W)     shr (1|M0)               r7.1<1>:ud    r1.7<0;1,0>:ud    28:w              
(W)     mul (1|M0)               r3.1<1>:f     r4.0<0;1,0>:f     1.442695e+00:f               {F@1}
(W)     math.exp (1|M0)          r5.1<1>:f     r3.1<0;1,0>:f                    {@1,$5}
        sync.nop                             null                             {Compacted,$5.dst}
(W)     mul (1|M0)               r6.0<1>:f     r5.0<0;1,0>:f     r5.1<0;1,0>:f    {Compacted,$4.dst}
(W)     add (1|M0)               r7.0<1>:f     r6.0<0;1,0>:f     1.0:f               {Compacted,F@1}
        sync.allrd                           ($3,$11,$15)                
(W&~f1.0) sel (1|M0)             r8.0<1>:f     r7.0<0;1,0>:f     1.0:f               {F@1}
(W)     shl (1|M0)               r7.0<1>:d     r1.7<0;1,0>:d     4:w               {Compacted,F@1}
(W&~f0.1) sel (1|M0)             r9.0<1>:f     r8.0<0;1,0>:f     inf:f              
(W)     addc (1|M0)              r10.0<1>:ud   r122.0<0;1,0>:ud  r7.0<0;1,0>:ud   {AccWrEn,I@1}
(W)     and (1|M0)    (eq)f1.0   r2.3<1>:d     r9.0<0;1,0>:d     2139095040:d               {F@1}
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r12.0<2>:d    r10.0<0;1,0>:d                   {I@3}
(W)     add3 (1|M0)              r12.1<2>:ud   r11.0<0;0>:ud     r86.5<0;0>:ud     r7.1<0>:ud       {I@2}
(W&f1.0) sel (1|M0)              r9.1<1>:f     r2.4<0;1,0>:f     1.0:f              
(W)     cmp (1|M0)    (ge)f0.0   null<1>:ud    r2.3<0;1,0>:ud    0x64000000:ud             
(W)     and (1|M0)    (eq)f1.0   null<1>:d     r9.0<0;1,0>:d     8388607:d               {F@1}
(W&~f0.0) sel (1|M0)             r4.0<1>:f     r9.1<0;1,0>:f     0x2F800000:f              
(W&~f1.0) cmp (1|M0)  (eq)f1.0   null<1>:d     r2.3<0;1,0>:d     0:w              
(W)     mul (1|M0)               r3.0<1>:f     r9.0<0;1,0>:f     r4.0<0;1,0>:f    {Compacted,F@1}
(W)     math.inv (1|M0)          r4.1<1>:f     r3.0<0;1,0>:f                    {@1,$6}
(W)     not (1|M0)               f0.1<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
(W)     mul (1|M0)               r5.0<1>:f     r4.1<0;1,0>:f     r2.2<0;1,0>:f    {$6.dst}
(W)     mul (1|M0)               r6.0<1>:f     r5.0<0;1,0>:f     r4.0<0;1,0>:f    {Compacted,F@1}
(W&f0.1) cmp (1|M0)   (eq)f0.1   null<1>:f     r2.2<0;1,0>:f     r9.0<0;1,0>:f    {I@1}
(W&~f0.1) sel (1|M0)             r8.0<1>:f     r6.0<0;1,0>:f     1.0:f               {F@2}
(W)     send.ugm (1|M0)          null     r12     r8:1    0x0            0x02008584           {A@1,$7} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L16976:
        join (8|M0)                          L19152                                
L16992:
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r2.0<0;1,0>:d     5:w              
(f1.0)  goto (8|M0)                          L19152                  L19152                
L17024:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r79.0<1;1,0>:ud                 
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.2<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.3<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r121.6<1>:f   r2.2<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L17704                  L17704                
L17152:
(W)     mul (1|M0)               r2.2<1>:f     r121.6<0;1,0>:f   r2.1<0;1,0>:f    {F@1}
(W)     mov (1|M0)               r2.4<1>:ud    0x4F800000:ud                             
(W)     mul (1|M0)               r2.3<1>:f     r2.2<0;1,0>:f     -1.442695e+00:f               {F@1}
(W)     cmp (1|M0)    (gt)f0.1   null<1>:f     r2.2<0;1,0>:f     105.0:f              
(W)     rndz (1|M0)              r3.0<1>:f     r2.3<0;1,0>:f                    {Compacted,F@2}
(W)     cmp (1|M0)    (lt)f0.0   null<1>:f     r2.2<0;1,0>:f     -105.0:f              
(W)     mad (1|M0)               r3.2<1>:f     -r2.2<0;0>:f      r121.1<0;0>:f     r3.0<0>:f        {F@2}
(W)     math.exp (1|M0)          r5.0<1>:f     r3.0<0;1,0>:f                    {$8}
(W)     mad (1|M0)               r4.0<1>:f     r3.2<0;0>:f       r86.7<0;0>:f      r3.0<0>:f        {F@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r1.7<0;1,0>:ud    0x14:uw             
(W)     mul (1|M0)               r3.1<1>:f     r4.0<0;1,0>:f     1.442695e+00:f               {F@1}
(W)     mach (1|M0)              r11.0<1>:ud   r1.7<0;1,0>:ud    0x14:ud              {AccWrEn}
        sync.nop                             null                             {Compacted,F@1}
(W)     math.exp (1|M0)          r5.1<1>:f     r3.1<0;1,0>:f                    {$9}
        sync.nop                             null                             {Compacted,$9.dst}
(W)     mul (1|M0)               r6.0<1>:f     r5.0<0;1,0>:f     r5.1<0;1,0>:f    {Compacted,$8.dst}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r7.0<1>:f     r6.0<0;1,0>:f     1.0:f               {Compacted,F@1}
        sync.allrd                           ($3,$7,$11,$15)                
(W&~f0.1) sel (1|M0)             r8.0<1>:f     r7.0<0;1,0>:f     1.0:f               {F@1}
(W)     addc (1|M0)              r7.0<1>:ud    r122.0<0;1,0>:ud  r10.0<0;1,0>:ud  {AccWrEn,A@1}
(W&~f0.0) sel (1|M0)             r9.0<1>:f     r8.0<0;1,0>:f     inf:f              
(W)     mov (1|M0)               r12.0<2>:d    r7.0<0;1,0>:d                    {I@1}
(W)     and (1|M0)    (eq)f0.1   r2.3<1>:d     r9.0<0;1,0>:d     2139095040:d               {F@1}
(W)     and (1|M0)    (eq)f0.0   null<1>:d     r9.0<0;1,0>:d     8388607:d              
(W)     cmp (1|M0)    (ge)f1.0   null<1>:ud    r2.3<0;1,0>:ud    0x64000000:ud              {I@2}
(W&f0.1) sel (1|M0)              r9.1<1>:f     r2.4<0;1,0>:f     1.0:f              
(W&~f0.0) cmp (1|M0)  (eq)f0.0   null<1>:d     r2.3<0;1,0>:d     0:w              
(W&~f1.0) sel (1|M0)             r4.0<1>:f     r9.1<0;1,0>:f     0x2F800000:f               {F@1}
(W)     mul (1|M0)               r3.0<1>:f     r9.0<0;1,0>:f     r4.0<0;1,0>:f    {Compacted,F@1}
(W)     not (1|M0)               f1.0<1>:uw    f0.0<0;1,0>:uw                   {Compacted}
        sync.nop                             null                             {Compacted,F@1}
(W)     math.inv (1|M0)          r4.1<1>:f     r3.0<0;1,0>:f                    {$10}
(W&f1.0) cmp (1|M0)   (eq)f1.0   null<1>:f     r2.2<0;1,0>:f     r9.0<0;1,0>:f    {I@1}
(W)     mul (1|M0)               r5.0<1>:f     r4.1<0;1,0>:f     r2.2<0;1,0>:f    {$10.dst}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               r6.0<1>:f     r5.0<0;1,0>:f     r4.0<0;1,0>:f    {Compacted,F@1}
(W)     add3 (1|M0)              r12.1<2>:ud   r3.0<0;0>:ud      r86.5<0;0>:ud     r11.0<0>:ud      {I@1}
(W&~f1.0) sel (1|M0)             r8.0<1>:f     r6.0<0;1,0>:f     1.0:f               {F@1}
(W)     send.ugm (1|M0)          null     r12     r8:1    0x0            0x02008584           {A@1,$12} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L17704:
        join (8|M0)                          L19152                                
L17720:
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r2.0<0;1,0>:ud    0x6:uw             
(~f0.1) goto (8|M0)                          L19152                  L19152                
L17752:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r78.0<1;1,0>:ud                 
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.2<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.3<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r121.7<1>:f   r2.2<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L18424                  L18424                
L17880:
(W)     mul (1|M0)               r2.2<1>:f     r121.7<0;1,0>:f   r2.1<0;1,0>:f    {F@1}
(W)     mov (1|M0)               r2.4<1>:ud    0x4F800000:ud                             
(W)     mul (1|M0)               r2.3<1>:f     r2.2<0;1,0>:f     -1.442695e+00:f               {F@1}
(W)     cmp (1|M0)    (gt)f0.0   null<1>:f     r2.2<0;1,0>:f     105.0:f              
(W)     rndz (1|M0)              r3.0<1>:f     r2.3<0;1,0>:f                    {Compacted,F@2}
(W)     cmp (1|M0)    (lt)f1.0   null<1>:f     r2.2<0;1,0>:f     -105.0:f              
(W)     mad (1|M0)               r3.2<1>:f     -r2.2<0;0>:f      r121.1<0;0>:f     r3.0<0>:f        {F@2}
(W)     math.exp (1|M0)          r5.0<1>:f     r3.0<0;1,0>:f                    {$13}
(W)     mad (1|M0)               r4.0<1>:f     r3.2<0;0>:f       r86.7<0;0>:f      r3.0<0>:f        {F@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r1.7<0;1,0>:ud    0x18:uw             
(W)     mul (1|M0)               r3.1<1>:f     r4.0<0;1,0>:f     1.442695e+00:f               {F@1}
(W)     mach (1|M0)              r11.0<1>:ud   r1.7<0;1,0>:ud    0x18:ud              {AccWrEn}
        sync.nop                             null                             {Compacted,F@1}
(W)     math.exp (1|M0)          r5.1<1>:f     r3.1<0;1,0>:f                    {$14}
        sync.nop                             null                             {Compacted,$14.dst}
(W)     mul (1|M0)               r6.0<1>:f     r5.0<0;1,0>:f     r5.1<0;1,0>:f    {Compacted,$13.dst}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r7.0<1>:f     r6.0<0;1,0>:f     1.0:f               {Compacted,F@1}
        sync.allrd                           ($3,$7,$11,$12,$15)                
(W&~f0.0) sel (1|M0)             r8.0<1>:f     r7.0<0;1,0>:f     1.0:f               {F@1}
(W)     addc (1|M0)              r7.0<1>:ud    r122.0<0;1,0>:ud  r10.0<0;1,0>:ud  {AccWrEn,A@1}
(W&~f1.0) sel (1|M0)             r9.0<1>:f     r8.0<0;1,0>:f     inf:f              
(W)     mov (1|M0)               r12.0<2>:d    r7.0<0;1,0>:d                    {I@1}
(W)     and (1|M0)    (eq)f0.0   r2.3<1>:d     r9.0<0;1,0>:d     2139095040:d               {F@1}
(W)     cmp (1|M0)    (ge)f0.1   null<1>:ud    r2.3<0;1,0>:ud    0x64000000:ud              {I@1}
(W&f0.0) sel (1|M0)              r9.1<1>:f     r2.4<0;1,0>:f     1.0:f              
(W&~f0.1) sel (1|M0)             r4.0<1>:f     r9.1<0;1,0>:f     0x2F800000:f               {F@1}
(W)     and (1|M0)    (eq)f0.1   null<1>:d     r9.0<0;1,0>:d     8388607:d               {F@1}
(W)     mul (1|M0)               r3.0<1>:f     r9.0<0;1,0>:f     r4.0<0;1,0>:f    {Compacted}
(W)     math.inv (1|M0)          r4.1<1>:f     r3.0<0;1,0>:f                    {@1,$0}
(W&~f0.1) cmp (1|M0)  (eq)f0.1   null<1>:d     r2.3<0;1,0>:d     0:w              
(W)     mul (1|M0)               r5.0<1>:f     r4.1<0;1,0>:f     r2.2<0;1,0>:f    {$0.dst}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               r6.0<1>:f     r5.0<0;1,0>:f     r4.0<0;1,0>:f    {Compacted,F@1}
(W)     not (1|M0)               f0.0<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
(W)     add3 (1|M0)              r12.1<2>:ud   r3.0<0;0>:ud      r86.5<0;0>:ud     r11.0<0>:ud      {I@2}
(W&f0.0) cmp (1|M0)   (eq)f0.0   null<1>:f     r2.2<0;1,0>:f     r9.0<0;1,0>:f    {I@2}
(W&~f0.0) sel (1|M0)             r8.0<1>:f     r6.0<0;1,0>:f     1.0:f               {F@2}
(W)     send.ugm (1|M0)          null     r12     r8:1    0x0            0x02008584           {A@1,$1} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L18424:
        join (8|M0)                          L19152                                
L18440:
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r2.0<0;1,0>:d     7:w              
(f0.0)  goto (8|M0)                          L19152                  L19152                
L18472:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r77.0<1;1,0>:ud                 
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.2<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.3<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r122.1<1>:f   r2.2<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L19152                  L19152                
L18600:
(W)     mul (1|M0)               r2.2<1>:f     r122.1<0;1,0>:f   r2.1<0;1,0>:f    {F@1}
(W)     mov (1|M0)               r2.4<1>:ud    0x4F800000:ud                             
(W)     mul (1|M0)               r2.3<1>:f     r2.2<0;1,0>:f     -1.442695e+00:f               {F@1}
(W)     cmp (1|M0)    (gt)f1.0   null<1>:f     r2.2<0;1,0>:f     105.0:f              
(W)     rndz (1|M0)              r3.0<1>:f     r2.3<0;1,0>:f                    {Compacted,F@2}
(W)     cmp (1|M0)    (lt)f0.1   null<1>:f     r2.2<0;1,0>:f     -105.0:f              
(W)     mad (1|M0)               r3.2<1>:f     -r2.2<0;0>:f      r121.1<0;0>:f     r3.0<0>:f        {F@2}
(W)     math.exp (1|M0)          r5.0<1>:f     r3.0<0;1,0>:f                    {$2}
(W)     mad (1|M0)               r4.0<1>:f     r3.2<0;0>:f       r86.7<0;0>:f      r3.0<0>:f        {F@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r1.7<0;1,0>:ud    0x1C:uw             
(W)     mul (1|M0)               r3.1<1>:f     r4.0<0;1,0>:f     1.442695e+00:f               {F@1}
(W)     mach (1|M0)              r11.0<1>:ud   r1.7<0;1,0>:ud    0x1C:ud              {AccWrEn}
        sync.nop                             null                             {Compacted,F@1}
(W)     math.exp (1|M0)          r5.1<1>:f     r3.1<0;1,0>:f                    {$4}
        sync.nop                             null                             {Compacted,$4.dst}
(W)     mul (1|M0)               r6.0<1>:f     r5.0<0;1,0>:f     r5.1<0;1,0>:f    {Compacted,$2.dst}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r7.0<1>:f     r6.0<0;1,0>:f     1.0:f               {Compacted,F@1}
        sync.allrd                           ($1,$3,$7,$11,$12,$15)                
(W&~f1.0) sel (1|M0)             r8.0<1>:f     r7.0<0;1,0>:f     1.0:f               {F@1}
(W)     addc (1|M0)              r7.0<1>:ud    r122.0<0;1,0>:ud  r10.0<0;1,0>:ud  {AccWrEn,A@1}
(W&~f0.1) sel (1|M0)             r9.0<1>:f     r8.0<0;1,0>:f     inf:f              
(W)     mov (1|M0)               r12.0<2>:d    r7.0<0;1,0>:d                    {I@1}
(W)     and (1|M0)    (eq)f1.0   r2.3<1>:d     r9.0<0;1,0>:d     2139095040:d               {F@1}
(W)     and (1|M0)    (eq)f1.1   null<1>:d     r9.0<0;1,0>:d     8388607:d              
(W)     cmp (1|M0)    (ge)f0.0   null<1>:ud    r2.3<0;1,0>:ud    0x64000000:ud              {I@2}
(W&f1.0) sel (1|M0)              r9.1<1>:f     r2.4<0;1,0>:f     1.0:f              
(W&~f1.1) cmp (1|M0)  (eq)f1.1   null<1>:d     r2.3<0;1,0>:d     0:w              
(W&~f0.0) sel (1|M0)             r4.0<1>:f     r9.1<0;1,0>:f     0x2F800000:f               {F@1}
(W)     mul (1|M0)               r3.0<1>:f     r9.0<0;1,0>:f     r4.0<0;1,0>:f    {Compacted,F@1}
(W)     not (1|M0)               f1.0<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
        sync.nop                             null                             {Compacted,F@1}
(W)     math.inv (1|M0)          r4.1<1>:f     r3.0<0;1,0>:f                    {$5}
(W&f1.0) cmp (1|M0)   (eq)f1.0   null<1>:f     r2.2<0;1,0>:f     r9.0<0;1,0>:f    {I@1}
(W)     mul (1|M0)               r5.0<1>:f     r4.1<0;1,0>:f     r2.2<0;1,0>:f    {$5.dst}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               r6.0<1>:f     r5.0<0;1,0>:f     r4.0<0;1,0>:f    {Compacted,F@1}
(W)     add3 (1|M0)              r12.1<2>:ud   r3.0<0;0>:ud      r86.5<0;0>:ud     r11.0<0>:ud      {I@1}
(W&~f1.0) sel (1|M0)             r8.0<1>:f     r6.0<0;1,0>:f     1.0:f               {F@1}
(W)     send.ugm (1|M0)          null     r12     r8:1    0x0            0x02008584           {A@1,$6} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L19152:
        join (8|M0)                          L19168                                
L19168:
(W)     mov (8|M0)               r127.0<1>:f   r73.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L19192:
(W)     mov (16|M0)              null<1>:ud    0x45686ACD:ud                             
(W)     mov (16|M0)              null<1>:ud    0x9DAA33F7:ud                             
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
