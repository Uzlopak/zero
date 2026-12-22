// unroll2: the shipped dense_q5k_m8.cl with its block loop unrolled twice (#pragma unroll 2 for nounroll), compiled with the same build options and ocloc disasm, not hand-edited.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r74.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     shl (1|M0)               r2.4<1>:d     r74.1<0;1,0>:d    4:w               {A@1}
(W)     add (1|M0)               r75.2<1>:d    r74.8<0;1,0>:ub   r2.4<0;1,0>:d    {I@1}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r75.2<0;1,0>:ud   r2.1<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L17744                  L17744                
L176:
(W)     shr (1|M0)               r75.1<1>:ud   r2.0<0;1,0>:ud    8:w              
(W)     mov (8|M0)               r76.0<1>:w    0x76543210:v                              
(W)     mul (1|M0)               acc0.0<1>:ud  r75.2<0;1,0>:ud   r75.2<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r75.2<0;1,0>:ud   r75.1<0;1,0>:ud  {AccWrEn}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r75.1<0;1,0>:d    0:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               r2.4<1>:d     r4.0<0;1,0>:d     0xB0:uw              {I@3}
(W)     mul (1|M0)               acc0.0<1>:ud  r3.0<0;1,0>:ud    0xB0:uw              {I@2}
(W)     mach (1|M0)              r6.0<1>:ud    r3.0<0;1,0>:ud    0xB0:ud              {AccWrEn}
(W)     and (1|M0)               r75.0<1>:d    r2.3<0;1,0>:d     2147483647:d              
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r7.0<1>:d     r6.0<0;1,0>:d     r2.4<0;1,0>:d    {Compacted,I@3}
(W)     addc (1|M0)              r9.0<1>:ud    r5.0<0;1,0>:ud    r1.2<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r75.3<1>:ud   r8.0<0;0>:ud      r7.0<0;0>:ud      r1.3<0>:ud       {I@1}
(~f1.1) goto (8|M0)                          L512                  L512                
L400:
        mov (8|M0)               r68.0<1>:ud   0x0:ud                             
        mov (8|M0)               r70.0<1>:ud   0x0:ud                             
        mov (8|M0)               r71.0<1>:ud   0x0:ud                             
        mov (8|M0)               r72.0<1>:ud   0x0:ud                             
        mov (8|M0)               r73.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r77.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r78.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r69.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L512                  L15304                
L512:
        join (8|M0)                          L15304                                
L528:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.0<0;1,0>:ud    0xC:uw             
        shl (8|M0)               r3.0<1>:w     r76.0<1;1,0>:w    2:w              
(W)     mach (1|M0)              r4.0<1>:ud    r2.0<0;1,0>:ud    0xC:ud              {AccWrEn}
        mov (8|M0)               r77.0<1>:d    r3.0<1;1,0>:uw                   {A@2}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.0<0;1,0>:ud    0x14:uw             
(W)     mach (1|M0)              r6.0<1>:ud    r2.0<0;1,0>:ud    0x14:ud              {AccWrEn}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r75.0<0;1,0>:ud   0x1:uw             
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.0<0;1,0>:ud    0x18:uw             
(W)     mach (1|M0)              r8.0<1>:ud    r2.0<0;1,0>:ud    0x18:ud              {AccWrEn}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r75.0<0;1,0>:ud   0x2:uw             
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.0<0;1,0>:ud    0x1C:uw             
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r75.0<0;1,0>:ud   0x3:uw             
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r75.0<0;1,0>:ud   0x4:uw             
(W)     mov (1|M0)               r94.5<1>:d    r4.0<0;1,0>:d                   
(W)     mov (1|M0)               r108.13<1>:uw  f0.0<0;1,0>:uw                 
(W)     mach (1|M0)              r4.0<1>:ud    r2.0<0;1,0>:ud    0x1C:ud              {AccWrEn}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r75.0<0;1,0>:ud   0x5:uw             
(W)     mov (1|M0)               r94.6<1>:ud   r3.0<0;1,0>:ud                  
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shr (1|M0)               r108.5<1>:ud  r2.0<0;1,0>:ud    9:w              
(W)     mov (1|M0)               r108.4<1>:d   r1.0<0;1,0>:d                   
(W)     mov (1|M0)               r108.3<1>:d   r1.1<0;1,0>:d                   
(W)     shl (1|M0)               r108.2<1>:d   r2.0<0;1,0>:d     2:w               {Compacted}
(W)     shr (1|M0)               r108.1<1>:ud  r2.0<0;1,0>:ud    30:w              
(W)     shl (1|M0)               r108.0<1>:d   r2.0<0;1,0>:d     3:w               {Compacted}
(W)     shr (1|M0)               r94.7<1>:ud   r2.0<0;1,0>:ud    29:w              
(W)     shl (1|M0)               r76.5<1>:d    r2.0<0;1,0>:d     4:w               {Compacted}
(W)     shr (1|M0)               r76.4<1>:ud   r2.0<0;1,0>:ud    28:w              
(W)     mov (1|M0)               r94.2<1>:d    16:w                              
(W)     mov (1|M0)               r94.1<1>:d    48:w                              
(W)     mov (1|M0)               r94.0<1>:d    15:w                              
        mov (8|M0)               r93.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r92.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r91.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r90.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r89.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r88.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r87.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r96.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r76.7<1>:d    0:w                              
(W)     mov (1|M0)               r76.6<1>:d    r9.0<0;1,0>:d                   
(W)     mov (1|M0)               r75.6<1>:d    r6.0<0;1,0>:d                   
(W)     mov (1|M0)               r75.7<1>:ud   r5.0<0;1,0>:ud                  
(W)     mov (1|M0)               r75.4<1>:d    r8.0<0;1,0>:d                   
(W)     mov (1|M0)               r75.5<1>:ud   r7.0<0;1,0>:ud                  
(W)     mov (1|M0)               r108.14<1>:uw  f1.1<0;1,0>:uw                  {Compacted}
(W)     mov (1|M0)               r108.15<1>:uw  f1.0<0;1,0>:uw                 
(W)     mov (1|M0)               r109.0<1>:uw  f0.1<0;1,0>:uw                   {Compacted}
(W)     mov (1|M0)               r94.3<1>:d    r4.0<0;1,0>:d                   
(W)     mov (1|M0)               r108.12<1>:uw  f0.0<0;1,0>:uw                  {Compacted}
(W)     mov (1|M0)               r94.4<1>:ud   r3.0<0;1,0>:ud                  
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r75.0<0;1,0>:ud   0x6:uw             
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r75.0<0;1,0>:ud   0x7:uw             
L1280:
(W)     shl (1|M0)               r2.4<1>:d     r76.7<0;1,0>:d    8:w              
(W)     mov (1|M0)               r26.0<2>:d    r76.6<0;1,0>:d                  
        addc (8|M0)              r3.0<1>:ud    r77.0<1;1,0>:ud   r2.4<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     mov (1|M0)               r26.1<2>:d    r75.3<0;1,0>:d                  
        shl (8|M0)               r4.0<1>:d     r3.0<1;1,0>:d     2:w               {Compacted,I@2}
        shl (8|M0)               r5.0<1>:d     acc0.0<1;1,0>:d   2:w              
        shr (8|M0)               r3.0<1>:ud    r3.0<1;1,0>:ud    30:w              
        addc (8|M0)              r86.0<1>:ud   r4.0<1;1,0>:ud    r108.4<0;1,0>:ud {AccWrEn,Compacted,I@3}
        or (8|M0)                r5.0<1>:d     r5.0<1;1,0>:d     r3.0<1;1,0>:d    {Compacted,I@2}
(W)     send.ugm (1|M0)          r28      r26     null:0  0x0            0x0210B580           {$1} // wr:1+0, rd:1; load.ugm.d32x4t.a64
        add3 (8|M0)              r85.0<1>:ud   acc0.0<1;0>:ud    r5.0<1;0>:ud      r108.3<0>:ud     {I@1}
        addc (8|M0)              r6.0<1>:ud    r86.0<1;1,0>:ud   0x80:ud              {AccWrEn,Compacted}
        mov (8|M0)               r30.0<2>:d    r86.0<1;1,0>:d                  
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r8.0<1>:ud    r86.0<1;1,0>:ud   0x100:ud              {AccWrEn,Compacted}
        mov (8|M0)               r30.1<2>:d    r85.0<1;1,0>:d                   {I@5}
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r10.0<1>:ud   r86.0<1;1,0>:ud   0x180:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r32      r30     null:0  0x0            0x04403580           {A@3,$2} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r12.0<1>:ud   r86.0<1;1,0>:ud   0x200:ud              {AccWrEn,Compacted}
        add (8|M0)               r36.1<2>:ud   r7.0<1;1,0>:ud    r85.0<1;1,0>:ud  {Compacted}
        mov (8|M0)               r13.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r14.0<1>:ud   r86.0<1;1,0>:ud   0x280:ud              {AccWrEn,Compacted}
        mov (8|M0)               r36.0<2>:d    r6.0<1;1,0>:d                   
        mov (8|M0)               r3.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r4.0<1>:ud    r86.0<1;1,0>:ud   0x300:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r38      r36     null:0  0x0            0x04403580           {A@3,$3} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r5.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r15.0<1>:ud   r86.0<1;1,0>:ud   0x380:ud              {AccWrEn,Compacted}
        add (8|M0)               r42.1<2>:ud   r9.0<1;1,0>:ud    r85.0<1;1,0>:ud  {Compacted}
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r17.0<1>:ud   r76.6<0;1,0>:ud   0x30:ud              {AccWrEn}
        mov (8|M0)               r42.0<2>:d    r8.0<1;1,0>:d                   
(W)     mov (1|M0)               r18.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r19.0<1>:ud   r76.6<0;1,0>:ud   0x10:ud              {AccWrEn}
(W)     mov (1|M0)               r2.4<2>:d     r17.0<0;1,0>:d                   {I@4}
(W)     add (1|M0)               r2.5<2>:ud    r18.0<0;1,0>:ud   r75.3<0;1,0>:ud  {I@3}
(W)     mov (1|M0)               r20.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r19.2<2>:d    r19.0<0;1,0>:d                   {I@4}
(W)     mov (2|M0)               r21.0<1>:ud   r2.4<1;1,0>:ud                   {I@3}
(W)     add (1|M0)               r19.3<2>:ud   r20.0<0;1,0>:ud   r75.3<0;1,0>:ud  {I@3}
(W)     send.ugm (1|M0)          r22      r21     null:0  0x0            0x0240E580           {A@2,$4} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     mov (2|M0)               r27.0<1>:ud   r19.2<1;1,0>:ud                  {I@1}
        send.ugm (8|M0)          r44      r42     null:0  0x0            0x04403580           {$5} // wr:2+0, rd:4; load.ugm.d32x4.a64
(W)     send.ugm (1|M0)          r29      r27     null:0  0x0            0x0210C580           {A@1,$6} // wr:1+0, rd:1; load.ugm.d32x8t.a64
        add (8|M0)               r18.1<2>:ud   r11.0<1;1,0>:ud   r85.0<1;1,0>:ud  {Compacted}
        mov (8|M0)               r18.0<2>:d    r10.0<1;1,0>:d                  
        add (8|M0)               r20.1<2>:ud   r13.0<1;1,0>:ud   r85.0<1;1,0>:ud  {Compacted,$4.src}
        send.ugm (8|M0)          r48      r18     null:0  0x0            0x04403580           {A@2,$7} // wr:2+0, rd:4; load.ugm.d32x4.a64
        sync.nop                             null                             {Compacted,$6.src}
        add (8|M0)               r26.1<2>:ud   r3.0<1;1,0>:ud    r85.0<1;1,0>:ud  {Compacted,$1.src}
        mov (8|M0)               r20.0<2>:d    r12.0<1;1,0>:d                  
        mov (8|M0)               r26.0<2>:d    r14.0<1;1,0>:d                  
        send.ugm (8|M0)          r52      r20     null:0  0x0            0x04403580           {A@2,$8} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r56      r26     null:0  0x0            0x04403580           {A@1,$9} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r6.1<2>:ud    r5.0<1;1,0>:ud    r85.0<1;1,0>:ud  {Compacted}
        mov (8|M0)               r6.0<2>:d     r4.0<1;1,0>:d                   
        add (8|M0)               r8.1<2>:ud    r16.0<1;1,0>:ud   r85.0<1;1,0>:ud  {Compacted}
        send.ugm (8|M0)          r60      r6      null:0  0x0            0x04403580           {A@2,$10} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r8.0<2>:d     r15.0<1;1,0>:d                  
(W)     and (2|M0)               r2.4<1>:d     r28.1<1;1,0>:d    63:w               {$1.dst}
        send.ugm (8|M0)          r64      r8      null:0  0x0            0x04403580           {A@2,$11} // wr:2+0, rd:4; load.ugm.d32x4.a64
(W)     shr (1|M0)               r2.6<1>:ud    r28.1<0;1,0>:ud   8:w              
(W)     shr (1|M0)               r2.7<1>:ud    r28.2<0;1,0>:ud   8:w              
(W)     mov (1|M0)               r7.1<1>:f     r28.0<0;1,0>:hf                  {$10.src}
(W)     mov (1|M0)               r7.3<1>:f     r28.1<0;1,0>:hf                 
(W)     shr (1|M0)               r7.6<1>:ud    r28.1<0;1,0>:ud   16:w              
(W)     shr (1|M0)               r7.7<1>:ud    r28.2<0;1,0>:ud   16:w              
(W)     mov (1|M0)               r7.0<1>:f     r2.4<0;1,0>:ud                   {Compacted,I@5}
(W)     mov (1|M0)               r7.2<1>:f     r2.5<0;1,0>:ud                  
(W)     and (1|M0)               r7.4<1>:d     r2.6<0;1,0>:d     63:w               {I@4}
(W)     and (1|M0)               r7.5<1>:d     r2.7<0;1,0>:d     63:w               {I@4}
(W)     and (1|M0)               r16.1<1>:d    r7.7<0;1,0>:d     63:w               {I@3}
(W)     mul (1|M0)               r16.0<1>:f    r7.1<0;1,0>:f     r7.0<0;1,0>:f    {Compacted,F@2}
(W)     mul (1|M0)               r2.4<1>:f     r7.3<0;1,0>:f     -r7.2<0;1,0>:f   {F@2}
(W)     mov (1|M0)               r2.5<1>:f     r7.4<0;1,0>:ud                   {I@3}
(W)     and (1|M0)               r2.7<1>:d     r7.6<0;1,0>:d     63:w              
(W)     mov (1|M0)               r2.6<1>:f     r7.5<0;1,0>:ud                   {I@3}
(W)     shr (1|M0)               r7.4<1>:ud    r28.3<0;1,0>:ud   16:w               {F@2}
(W)     shr (1|M0)               r7.6<1>:ud    r28.3<0;1,0>:ud   20:w              
(W)     mov (1|M0)               f0.0<1>:uw    r108.13<0;1,0>:uw               
        shr (8|M0)               r10.0<1>:ud   r22.0<1;1,0>:ud   4:w               {$4.dst}
        and (8|M0)               r11.0<1>:d    r22.0<1;1,0>:d    252645135:d              
        and (8|M0)               r5.0<1>:d     r10.0<1;1,0>:d    252645135:d               {I@2}
        shr (8|M0)               acc0.0<1>:ud  r29.0<1;1,0>:ud   20:w               {$6.dst}
        mov (8|M0)               r3.0<1>:ud    r11.3<4;1,0>:ub                  {I@3}
        shr (8|M0)               r4.0<1>:ud    r29.0<1;1,0>:ud   12:w              
        mov (8|M0)               r6.0<1>:ud    r11.2<4;1,0>:ub                 
        shr (8|M0)               acc2.0<1>:ud  r29.0<1;1,0>:ud   21:w              
        sync.nop                             null                             {Compacted,$11.src}
        mov (8|M0)               r9.0<1>:ud    r5.3<4;1,0>:ub                   {I@6}
        bfn.0xF8 (8|M0)          r3.0<1>:ud    acc0.0<1;0>:ud    r94.2<0;0>:ud     r3.0<1>:ud       {I@5} // s0&s1|s2
        and (8|M0)               r12.0<1>:d    r23.0<1;1,0>:d    252645135:d              
        shr (8|M0)               r10.0<1>:ud   r23.0<1;1,0>:ud   4:w              
        shr (8|M0)               r13.0<1>:ud   r29.0<1;1,0>:ud   4:w              
        mov (8|M0)               r14.0<1>:ud   r11.1<4;1,0>:ub                 
        shr (8|M0)               acc0.0<1>:ud  r29.0<1;1,0>:ud   13:w              
        shr (8|M0)               r19.0<1>:ud   r29.0<1;1,0>:ud   22:w               {$7.src}
        mov (8|M0)               r18.0<1>:ud   r5.2<4;1,0>:ub                  
        bfn.0xF8 (8|M0)          r6.0<1>:ud    r4.0<1;0>:ud      r94.2<0;0>:ud     r6.0<1>:ud       {I@7} // s0&s1|s2
        bfn.0xF8 (8|M0)          r9.0<1>:ud    acc2.0<1;0>:ud    r94.2<0;0>:ud     r9.0<1>:ud       {I@7} // s0&s1|s2
        mov (8|M0)               r15.0<1>:f    r3.0<1;1,0>:ud                   {Compacted,I@7}
        mov (8|M0)               r4.0<1>:ud    r12.3<4;1,0>:ub                  {I@7}
        mov (8|M0)               r21.0<1>:ud   r11.0<4;1,0>:ub                  {$8.src}
        shr (8|M0)               acc2.0<1>:ud  r29.0<1;1,0>:ud   5:w              
        mov (8|M0)               r30.0<1>:ud   r5.1<4;1,0>:ub                   {$2.src}
        mov (8|M0)               r36.0<1>:ud   r12.2<4;1,0>:ub                  {$3.src}
        and (8|M0)               r20.0<1>:d    r10.0<1;1,0>:d    252645135:d              
        bfn.0xF8 (8|M0)          r14.0<1>:ud   r13.0<1;0>:ud     r94.2<0;0>:ud     r14.0<1>:ud      // s0&s1|s2
        bfn.0xF8 (8|M0)          r18.0<1>:ud   acc0.0<1;0>:ud    r94.2<0;0>:ud     r18.0<1>:ud      {I@7} // s0&s1|s2
        shl (8|M0)               r8.0<1>:d     r29.0<1;1,0>:d    4:w               {Compacted}
        sync.nop                             null                             {Compacted,$9.src}
        mov (8|M0)               r26.0<1>:f    r6.0<1;1,0>:ud                   {Compacted,I@7}
(W)     shr (1|M0)               r3.0<1>:ud    r28.1<0;1,0>:ud   24:w               {F@2}
(W)     shr (1|M0)               r3.1<1>:ud    r28.2<0;1,0>:ud   24:w              
(W)     shr (1|M0)               r3.2<1>:ud    r28.1<0;1,0>:ud   2:w              
(W)     shr (1|M0)               r3.3<1>:ud    r28.2<0;1,0>:ud   2:w              
        mov (8|M0)               r31.0<1>:f    r9.0<1;1,0>:ud                   {Compacted}
(W)     mul (1|M0)               r3.4<1>:f     r7.1<0;1,0>:f     r2.5<0;1,0>:f   
(W)     mul (1|M0)               r3.5<1>:f     r7.3<0;1,0>:f     -r2.6<0;1,0>:f  
(W)     mov (1|M0)               r3.6<1>:f     r2.7<0;1,0>:ud                  
(W)     mov (1|M0)               r3.7<1>:f     r16.1<0;1,0>:ud                 
        mad (8|M0)               r81.0<1>:f    r2.4<0;0>:f       r15.0<1;0>:f      r16.0<0>:f       {Compacted}
        bfn.0xF8 (8|M0)          r4.0<1>:ud    r19.0<1;0>:ud     r94.2<0;0>:ud     r4.0<1>:ud       // s0&s1|s2
        shr (8|M0)               acc0.0<1>:ud  r29.0<1;1,0>:ud   14:w              
(W)     shr (1|M0)               r6.5<1>:ud    r28.1<0;1,0>:ud   10:w               {F@7}
        shr (8|M0)               r9.0<1>:ud    r24.0<1;1,0>:ud   4:w               {F@6}
(W)     shr (1|M0)               r2.5<1>:ud    r28.2<0;1,0>:ud   10:w               {F@5}
        shl (8|M0)               r37.0<1>:d    r29.0<1;1,0>:d    3:w               {Compacted}
        mov (8|M0)               r42.0<1>:ud   r5.0<4;1,0>:ub                   {$5.src}
        shr (8|M0)               r11.0<1>:ud   r29.0<1;1,0>:ud   23:w              
        bfn.0xF8 (8|M0)          r30.0<1>:ud   acc2.0<1;0>:ud    r94.2<0;0>:ud     r30.0<1>:ud      // s0&s1|s2
        mov (8|M0)               r13.0<1>:ud   r20.3<4;1,0>:ub                 
        mov (8|M0)               r17.0<1>:f    r14.0<1;1,0>:ud                  {Compacted}
        mov (8|M0)               r43.0<1>:f    r18.0<1;1,0>:ud                  {Compacted}
(W)     shr (1|M0)               r6.3<1>:ud    r28.3<0;1,0>:ud   4:w              
        bfn.0xF8 (8|M0)          r21.0<1>:ud   r8.0<1;0>:ud      r94.2<0;0>:ud     r21.0<1>:ud      // s0&s1|s2
        mad (8|M0)               r82.0<1>:f    r2.4<0;0>:f       r26.0<1;0>:f      r16.0<0>:f       {Compacted}
(W)     and (1|M0)               r6.0<1>:d     r3.0<0;1,0>:d     63:w               {Compacted}
(W)     and (1|M0)               r6.1<1>:d     r3.1<0;1,0>:d     63:w               {Compacted}
(W)     and (1|M0)               r6.2<1>:d     r3.2<0;1,0>:d     48:w              
(W)     and (1|M0)               r6.4<1>:d     r3.3<0;1,0>:d     48:w              
        mad (8|M0)               r79.0<1>:f    r3.5<0;0>:f       r31.0<1;0>:f      r3.4<0>:f        {Compacted,F@7}
(W)     mul (1|M0)               r2.6<1>:f     r7.1<0;1,0>:f     r3.6<0;1,0>:f    {F@7}
        and (8|M0)               r15.0<1>:d    r24.0<1;1,0>:d    252645135:d               {F@6}
(W)     mul (1|M0)               r2.7<1>:f     r7.3<0;1,0>:f     -r3.7<0;1,0>:f  
        sync.nop                             null                             {Compacted,$2.dst}
        mul (8|M0)               acc2.0<1>:f   r81.0<1;1,0>:f    r35.0<1;1,0>:f   {Compacted,I@7}
        bfn.0xF8 (8|M0)          r36.0<1>:ud   acc0.0<1;0>:ud    r94.2<0;0>:ud     r36.0<1>:ud      // s0&s1|s2
        and (8|M0)               r27.0<1>:d    r9.0<1;1,0>:d     252645135:d              
        mov (8|M0)               r8.0<1>:f     r4.0<1;1,0>:ud                   {Compacted,I@7}
(W)     shr (1|M0)               r3.0<1>:ud    r28.3<0;1,0>:ud   12:w              
(W)     and (1|M0)               r3.1<1>:d     r2.5<0;1,0>:d     48:w              
(W)     shr (1|M0)               r4.0<1>:ud    r28.3<0;1,0>:ud   8:w               {F@1}
(W)     and (1|M0)               r4.1<1>:d     r6.5<0;1,0>:d     48:w              
        shr (8|M0)               acc0.0<1>:ud  r29.0<1;1,0>:ud   6:w              
        shl (8|M0)               r71.0<1>:d    r29.0<1;1,0>:d    2:w               {Compacted}
        mov (8|M0)               r69.0<1>:ud   r12.1<4;1,0>:ub                 
        mov (8|M0)               r72.0<1>:ud   r12.0<4;1,0>:ub                 
        bfn.0xF8 (8|M0)          r42.0<1>:ud   r37.0<1;0>:ud     r94.2<0;0>:ud     r42.0<1>:ud      // s0&s1|s2
        mov (8|M0)               r70.0<1>:f    r30.0<1;1,0>:ud                  {Compacted}
        shr (8|M0)               r14.0<1>:ud   r29.0<1;1,0>:ud   15:w              
        bfn.0xF8 (8|M0)          r13.0<1>:ud   r11.0<1;0>:ud     r94.2<0;0>:ud     r13.0<1>:ud      // s0&s1|s2
        shr (8|M0)               r18.0<1>:ud   r29.0<1;1,0>:ud   24:w              
        mad (8|M0)               r83.0<1>:f    r2.4<0;0>:f       r17.0<1;0>:f      r16.0<0>:f       {Compacted}
        mad (8|M0)               r80.0<1>:f    r3.5<0;0>:f       r43.0<1;0>:f      r3.4<0>:f        {Compacted}
        mov (8|M0)               r26.0<1>:ud   r20.2<4;1,0>:ub                 
(W)     mov (1|M0)               r5.0<1>:f     r6.0<0;1,0>:ud                   {Compacted}
(W)     mov (1|M0)               r5.1<1>:f     r6.1<0;1,0>:ud                   {Compacted}
(W)     shr (1|M0)               r3.2<1>:ud    r28.1<0;1,0>:ud   18:w              
(W)     bfn.0xF8 (1|M0)          r5.2<1>:ud    r28.3<0;0>:ud     r94.0<0;0>:ud     r6.2<0>:ud       // s0&s1|s2
(W)     shr (1|M0)               r3.3<1>:ud    r28.2<0;1,0>:ud   18:w              
(W)     bfn.0xF8 (1|M0)          r5.3<1>:ud    r6.3<0;0>:ud      r94.0<0;0>:ud     r6.4<0>:ud       // s0&s1|s2
        mov (8|M0)               r10.0<1>:ud   r15.3<4;1,0>:ub                 
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r34.0<1;0>:f      r82.0<1>:f      
        mov (8|M0)               r9.0<1>:f     r36.0<1;1,0>:ud                  {Compacted}
        mad (8|M0)               r78.0<1>:f    r2.7<0;0>:f       r8.0<1;0>:f       r2.6<0>:f        {Compacted}
(W)     bfn.0xF8 (1|M0)          r7.2<1>:ud    r3.0<0;0>:ud      r94.0<0;0>:ud     r3.1<0>:ud       // s0&s1|s2
(W)     bfn.0xF8 (1|M0)          r7.0<1>:ud    r4.0<0;0>:ud      r94.0<0;0>:ud     r4.1<0>:ud       // s0&s1|s2
        mov (8|M0)               r12.0<1>:ud   r27.3<4;1,0>:ub                 
        mov (8|M0)               r11.0<1>:f    r21.0<1;1,0>:ud                  {Compacted,I@7}
        mul (8|M0)               acc3.0<1>:f   r79.0<1;1,0>:f    r41.0<1;1,0>:f   {Compacted,$3.dst}
        shr (8|M0)               r8.0<1>:ud    r29.0<1;1,0>:ud   25:w               {F@3}
        bfn.0xF8 (8|M0)          r69.0<1>:ud   acc0.0<1;0>:ud    r94.2<0;0>:ud     r69.0<1>:ud      // s0&s1|s2
        mov (8|M0)               r37.0<1>:ud   r15.2<4;1,0>:ub                 
        bfn.0xF8 (8|M0)          r72.0<1>:ud   r71.0<1;0>:ud     r94.2<0;0>:ud     r72.0<1>:ud      // s0&s1|s2
        shr (8|M0)               r30.0<1>:ud   r29.0<1;1,0>:ud   16:w              
        mad (8|M0)               r70.0<1>:f    r3.5<0;0>:f       r70.0<1;0>:f      r3.4<0>:f        {Compacted}
        mov (8|M0)               r17.0<1>:ud   r20.1<4;1,0>:ub                 
        bfn.0xF8 (8|M0)          r26.0<1>:ud   r14.0<1;0>:ud     r94.2<0;0>:ud     r26.0<1>:ud      // s0&s1|s2
(W)     mul (1|M0)               r2.5<1>:f     r7.1<0;1,0>:f     r5.0<0;1,0>:f   
(W)     mul (1|M0)               r3.6<1>:f     r7.3<0;1,0>:f     -r5.1<0;1,0>:f  
(W)     and (1|M0)               r7.5<1>:d     r3.2<0;1,0>:d     48:w              
(W)     mov (1|M0)               r3.7<1>:f     r5.2<0;1,0>:ud                  
(W)     and (1|M0)               r7.7<1>:d     r3.3<0;1,0>:d     48:w              
(W)     mov (1|M0)               r4.2<1>:f     r5.3<0;1,0>:ud                  
        mov (8|M0)               r19.0<1>:f    r13.0<1;1,0>:ud                  {Compacted}
        bfn.0xF8 (8|M0)          r10.0<1>:ud   r18.0<1;0>:ud     r94.2<0;0>:ud     r10.0<1>:ud      // s0&s1|s2
        shr (8|M0)               acc0.0<1>:ud  r29.0<1;1,0>:ud   7:w              
        mad (8|M0)               r84.0<1>:f    r2.4<0;0>:f       r11.0<1;0>:f      r16.0<0>:f       {Compacted,F@7}
        mad (8|M0)               r36.0<1>:f    acc3.0<1;0>:f     r40.0<1;0>:f      r80.0<1>:f      
        bfn.0xF8 (8|M0)          r12.0<1>:ud   r8.0<1;0>:ud      r94.2<0;0>:ud     r12.0<1>:ud      {I@7} // s0&s1|s2
        mad (8|M0)               r71.0<1>:f    r2.7<0;0>:f       r9.0<1;0>:f       r2.6<0>:f        {Compacted,I@7}
        and (8|M0)               r14.0<1>:d    r25.0<1;1,0>:d    252645135:d              
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r33.0<1;0>:f      r83.0<1>:f      
        shr (8|M0)               r13.0<1>:ud   r25.0<1;1,0>:ud   4:w               {F@5}
        mov (8|M0)               r18.0<1>:f    r42.0<1;1,0>:ud                  {Compacted,I@5}
(W)     mov (1|M0)               r9.1<1>:f     r7.0<0;1,0>:ud                   {Compacted}
(W)     mov (1|M0)               r9.2<1>:f     r7.2<0;1,0>:ud                  
        mov (8|M0)               r31.0<1>:ud   r27.2<4;1,0>:ub                 
        shr (8|M0)               r25.0<1>:ud   r29.0<1;1,0>:ud   17:w              
        shl (8|M0)               r73.0<1>:d    r29.0<1;1,0>:d    1:w               {Compacted}
        shr (8|M0)               r23.0<1>:ud   r29.0<1;1,0>:ud   8:w              
        mov (8|M0)               r22.0<1>:ud   r20.0<4;1,0>:ub                 
(W)     shr (1|M0)               r16.1<1>:ud   r28.1<0;1,0>:ud   26:w              
        mov (8|M0)               r24.0<1>:ud   r15.1<4;1,0>:ub                 
        mul (8|M0)               acc3.0<1>:f   r78.0<1;1,0>:f    r47.0<1;1,0>:f   {Compacted,$5.dst}
        mov (8|M0)               r43.0<1>:f    r69.0<1;1,0>:ud                  {Compacted}
        bfn.0xF8 (8|M0)          r37.0<1>:ud   r30.0<1;0>:ud     r94.2<0;0>:ud     r37.0<1>:ud      // s0&s1|s2
        bfn.0xF8 (8|M0)          r17.0<1>:ud   acc0.0<1;0>:ud    r94.2<0;0>:ud     r17.0<1>:ud      // s0&s1|s2
        mov (8|M0)               r11.0<1>:f    r26.0<1;1,0>:ud                  {Compacted}
(W)     mul (1|M0)               r2.4<1>:f     r7.1<0;1,0>:f     r3.7<0;1,0>:f   
        mov (8|M0)               r6.0<1>:f     r10.0<1;1,0>:ud                  {Compacted}
(W)     mul (1|M0)               r9.0<1>:f     r7.3<0;1,0>:f     -r4.2<0;1,0>:f  
(W)     bfn.0xF8 (1|M0)          r9.3<1>:ud    r7.4<0;0>:ud      r94.0<0;0>:ud     r7.5<0>:ud       {F@7} // s0&s1|s2
(W)     bfn.0xF8 (1|M0)          r9.4<1>:ud    r7.6<0;0>:ud      r94.0<0;0>:ud     r7.7<0>:ud       // s0&s1|s2
        mad (8|M0)               acc0.0<1>:f   acc2.0<1;0>:f     r32.0<1;0>:f      r84.0<1>:f       {I@3}
        mad (8|M0)               r95.0<1>:f    r3.5<0;0>:f       r18.0<1;0>:f      r3.4<0>:f        {Compacted,F@7}
(W)     mul (1|M0)               r3.3<1>:f     r7.1<0;1,0>:f     r9.1<0;1,0>:f    {F@7}
        bfn.0xF8 (8|M0)          r31.0<1>:ud   r25.0<1;0>:ud     r94.2<0;0>:ud     r31.0<1>:ud      // s0&s1|s2
        mov (8|M0)               r20.0<1>:ud   r14.3<4;1,0>:ub                 
        mad (8|M0)               r69.0<1>:f    r3.6<0;0>:f       r19.0<1;0>:f      r2.5<0>:f       
        mad (8|M0)               acc1.0<1>:f   r36.0<1;0>:f      r39.0<1;0>:f      r70.0<1>:f       {Compacted}
        and (8|M0)               r4.0<1>:d     r13.0<1;1,0>:d    252645135:d               {F@6}
        mov (8|M0)               r32.0<1>:f    r12.0<1;1,0>:ud                  {Compacted}
        mov (8|M0)               r18.0<1>:ud   r27.1<4;1,0>:ub                  {F@5}
(W)     mul (1|M0)               r3.4<1>:f     r7.3<0;1,0>:f     -r9.2<0;1,0>:f  
        shr (8|M0)               r19.0<1>:ud   r29.0<1;1,0>:ud   26:w               {F@4}
        shr (8|M0)               r13.0<1>:ud   r29.0<1;1,0>:ud   9:w              
(W)     shr (1|M0)               r3.1<1>:ud    r28.3<0;1,0>:ud   28:w              
(W)     shr (1|M0)               r3.2<1>:ud    r28.2<0;1,0>:ud   26:w              
(W)     shr (1|M0)               r9.5<1>:ud    r28.3<0;1,0>:ud   24:w              
        bfn.0xF8 (8|M0)          r22.0<1>:ud   r73.0<1;0>:ud     r94.2<0;0>:ud     r22.0<1>:ud      // s0&s1|s2
(W)     and (1|M0)               r3.0<1>:d     r16.1<0;1,0>:d    48:w               {Compacted}
        bfn.0xF8 (8|M0)          r24.0<1>:ud   r23.0<1;0>:ud     r94.2<0;0>:ud     r24.0<1>:ud      // s0&s1|s2
        mov (8|M0)               r21.0<1>:f    r72.0<1;1,0>:ud                  {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     r46.0<1;0>:f      r71.0<1>:f      
        mov (8|M0)               r30.0<1>:f    r17.0<1;1,0>:ud                  {Compacted}
        mad (8|M0)               r104.0<1>:f   r3.6<0;0>:f       r11.0<1;0>:f      r2.5<0>:f       
        mad (8|M0)               r100.0<1>:f   r9.0<0;0>:f       r6.0<1;0>:f       r2.4<0>:f        {Compacted}
        mov (8|M0)               r5.0<1>:f     r37.0<1;1,0>:ud                  {Compacted}
(W)     mov (1|M0)               r3.7<1>:f     r9.4<0;1,0>:ud                  
(W)     mov (1|M0)               r3.5<1>:f     r9.3<0;1,0>:ud                  
        mad (8|M0)               r12.0<1>:f    acc1.0<1;0>:f     r38.0<1;0>:f      r95.0<1>:f      
        mad (8|M0)               r97.0<1>:f    r3.4<0;0>:f       r32.0<1;0>:f      r3.3<0>:f        {F@7}
        bfn.0xF8 (8|M0)          r20.0<1>:ud   r19.0<1;0>:ud     r94.2<0;0>:ud     r20.0<1>:ud      {I@7} // s0&s1|s2
        bfn.0xF8 (8|M0)          r18.0<1>:ud   r13.0<1;0>:ud     r94.2<0;0>:ud     r18.0<1>:ud      {I@7} // s0&s1|s2
        mov (8|M0)               r28.0<1>:ud   r15.0<4;1,0>:ub                 
        mul (8|M0)               acc3.0<1>:f   r69.0<1;1,0>:f    r51.0<1;1,0>:f   {Compacted,$7.dst}
        mad (8|M0)               r72.0<1>:f    r2.7<0;0>:f       r43.0<1;0>:f      r2.6<0>:f        {Compacted}
        mov (8|M0)               r17.0<1>:ud   r14.2<4;1,0>:ub                  {F@7}
        shr (8|M0)               r11.0<1>:ud   r29.0<1;1,0>:ud   18:w               {F@7}
        mov (8|M0)               r10.0<1>:f    r31.0<1;1,0>:ud                  {Compacted}
        shr (8|M0)               r36.0<1>:ud   r29.0<1;1,0>:ud   1:w              
        mov (8|M0)               r33.0<1>:f    r22.0<1;1,0>:ud                  {Compacted,I@7}
        add (8|M0)               r23.0<1>:f    r96.0<1;1,0>:f    acc0.0<1;1,0>:f  {I@7}
        mov (8|M0)               r34.0<1>:f    r24.0<1;1,0>:ud                  {Compacted}
        mad (8|M0)               r107.0<1>:f   r2.7<0;0>:f       r21.0<1;0>:f      r2.6<0>:f        {Compacted}
        mad (8|M0)               r105.0<1>:f   r3.6<0;0>:f       r30.0<1;0>:f      r2.5<0>:f       
        mul (8|M0)               r35.0<1>:f    r100.0<1;1,0>:f   r55.0<1;1,0>:f   {Compacted,$8.dst}
        mad (8|M0)               r101.0<1>:f   r9.0<0;0>:f       r5.0<1;0>:f       r2.4<0>:f        {Compacted}
        bfn.0xF8 (8|M0)          r28.0<1>:ud   r29.0<1;0>:ud     r94.2<0;0>:ud     r28.0<1>:ud      {I@4} // s0&s1|s2
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r50.0<1;0>:f      r104.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r45.0<1;0>:f      r72.0<1>:f       {F@7}
        bfn.0xF8 (8|M0)          r17.0<1>:ud   r11.0<1;0>:ud     r94.2<0;0>:ud     r17.0<1>:ud      {I@3} // s0&s1|s2
        mad (8|M0)               r98.0<1>:f    r3.4<0;0>:f       r10.0<1;0>:f      r3.3<0>:f        {F@7}
        mov (8|M0)               r22.0<1>:ud   r14.1<4;1,0>:ub                  {F@7}
        mov (8|M0)               r8.0<1>:ud    r27.0<4;1,0>:ub                 
        shr (8|M0)               r21.0<1>:ud   r29.0<1;1,0>:ud   10:w               {F@7}
(W)     mul (1|M0)               r2.6<1>:f     r7.1<0;1,0>:f     r3.5<0;1,0>:f   
(W)     mul (1|M0)               r2.7<1>:f     r7.3<0;1,0>:f     -r3.7<0;1,0>:f  
        mov (8|M0)               r16.0<1>:f    r20.0<1;1,0>:ud                  {Compacted}
        mov (8|M0)               r11.0<1>:f    r18.0<1;1,0>:ud                  {Compacted,I@4}
        mul (8|M0)               acc0.0<1>:f   r97.0<1;1,0>:f    r59.0<1;1,0>:f   {Compacted,$9.dst}
        shr (8|M0)               r31.0<1>:ud   r29.0<1;1,0>:ud   2:w              
        mad (8|M0)               r106.0<1>:f   r3.6<0;0>:f       r33.0<1;0>:f      r2.5<0>:f       
        add (8|M0)               r24.0<1>:f    r23.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r102.0<1>:f   r9.0<0;0>:f       r34.0<1;0>:f      r2.4<0>:f        {Compacted}
        mad (8|M0)               acc1.0<1>:f   r35.0<1;0>:f      r54.0<1;0>:f      r101.0<1>:f      {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r49.0<1;0>:f      r105.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r44.0<1;0>:f      r107.0<1>:f     
        mov (8|M0)               r27.0<1>:f    r28.0<1;1,0>:ud                  {Compacted,I@3}
        bfn.0xF8 (8|M0)          r8.0<1>:ud    r36.0<1;0>:ud     r94.2<0;0>:ud     r8.0<1>:ud       // s0&s1|s2
        bfn.0xF8 (8|M0)          r22.0<1>:ud   r21.0<1;0>:ud     r94.2<0;0>:ud     r22.0<1>:ud      {I@3} // s0&s1|s2
        mad (8|M0)               r73.0<1>:f    r2.7<0;0>:f       r16.0<1;0>:f      r2.6<0>:f        {Compacted,F@7}
        mad (8|M0)               r99.0<1>:f    r3.4<0;0>:f       r11.0<1;0>:f      r3.3<0>:f        {F@7}
        mov (8|M0)               r12.0<1>:ud   r14.0<4;1,0>:ub                  {F@7}
        mov (8|M0)               r23.0<1>:f    r17.0<1;1,0>:ud                  {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r58.0<1;0>:f      r98.0<1>:f      
(W)     bfn.0xF8 (1|M0)          r6.0<1>:ud    r9.5<0;0>:ud      r94.0<0;0>:ud     r3.0<0>:ud       // s0&s1|s2
(W)     bfn.0xEA (1|M0)          r6.1<1>:ud    r3.1<0;0>:ud      r3.2<0;0>:ud      r94.1<0>:ud      // s0|s1&s2
        shr (8|M0)               r15.0<1>:ud   r29.0<1;1,0>:ud   27:w              
        mad (8|M0)               r10.0<1>:f    acc1.0<1;0>:f     r53.0<1;0>:f      r102.0<1>:f      {F@7}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r48.0<1;0>:f      r106.0<1>:f     
        add (8|M0)               acc2.0<1>:f   r24.0<1;1,0>:f    acc2.0<1;1,0>:f 
        mad (8|M0)               r103.0<1>:f   r9.0<0;0>:f       r27.0<1;0>:f      r2.4<0>:f        {Compacted,F@7}
        mov (8|M0)               r18.0<1>:f    r8.0<1;1,0>:ud                   {Compacted,I@6}
        sync.nop                             null                             {Compacted,$10.dst}
        mul (8|M0)               acc1.0<1>:f   r73.0<1;1,0>:f    r63.0<1;1,0>:f   {Compacted,F@7}
        bfn.0xF8 (8|M0)          r12.0<1>:ud   r31.0<1;0>:ud     r94.2<0;0>:ud     r12.0<1>:ud      {I@4} // s0&s1|s2
        mov (8|M0)               r17.0<1>:f    r22.0<1;1,0>:ud                  {Compacted}
        mad (8|M0)               r96.0<1>:f    r2.7<0;0>:f       r23.0<1;0>:f      r2.6<0>:f        {Compacted,F@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r57.0<1;0>:f      r99.0<1>:f      
        mov (8|M0)               r14.0<1>:ud   r4.3<4;1,0>:ub                  
        shr (8|M0)               r5.0<1>:ud    r29.0<1;1,0>:ud   19:w              
        shr (8|M0)               r19.0<1>:ud   r29.0<1;1,0>:ud   11:w              
        mov (8|M0)               r25.0<1>:ud   r4.1<4;1,0>:ub                  
(W)     mov (1|M0)               r7.0<1>:f     r6.0<0;1,0>:ud                   {Compacted,I@7}
(W)     mov (1|M0)               r7.2<1>:f     r6.1<0;1,0>:ud                   {I@7}
        add (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   acc3.0<1;1,0>:f 
        mad (8|M0)               acc3.0<1>:f   r10.0<1;0>:f      r52.0<1;0>:f      r103.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r55.0<1>:f    r3.4<0;0>:f       r18.0<1;0>:f      r3.3<0>:f        {F@7}
        mov (8|M0)               r11.0<1>:f    r12.0<1;1,0>:ud                  {Compacted,I@5}
        mad (8|M0)               r54.0<1>:f    r2.7<0;0>:f       r17.0<1;0>:f      r2.6<0>:f        {Compacted,F@7}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r62.0<1;0>:f      r96.0<1>:f       {F@7}
        bfn.0xF8 (8|M0)          r14.0<1>:ud   r15.0<1;0>:ud     r94.2<0;0>:ud     r14.0<1>:ud      {I@4} // s0&s1|s2
        mov (8|M0)               r12.0<1>:ud   r4.2<4;1,0>:ub                   {F@3}
        bfn.0xF8 (8|M0)          r25.0<1>:ud   r19.0<1;0>:ud     r94.2<0;0>:ud     r25.0<1>:ud      {I@3} // s0&s1|s2
(W)     mul (1|M0)               r2.4<1>:f     r7.1<0;1,0>:f     r7.0<0;1,0>:f   
(W)     mul (1|M0)               r2.5<1>:f     r7.3<0;1,0>:f     -r7.2<0;1,0>:f  
        add (8|M0)               r22.0<1>:f    acc2.0<1;1,0>:f   acc3.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r56.0<1;0>:f      r55.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r61.0<1;0>:f      r54.0<1>:f       {F@6}
        bfn.0xF8 (8|M0)          r12.0<1>:ud   r5.0<1;0>:ud      r94.2<0;0>:ud     r12.0<1>:ud      {I@2} // s0&s1|s2
        mad (8|M0)               r56.0<1>:f    r2.7<0;0>:f       r11.0<1;0>:f      r2.6<0>:f        {Compacted}
        mov (8|M0)               r8.0<1>:f     r14.0<1;1,0>:ud                  {Compacted}
        shr (8|M0)               acc2.0<1>:ud  r29.0<1;1,0>:ud   3:w               {F@5}
        mov (8|M0)               r24.0<1>:ud   r4.0<4;1,0>:ub                  
        add (8|M0)               acc0.0<1>:f   r22.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mov (8|M0)               r9.0<1>:f     r12.0<1;1,0>:ud                  {Compacted,I@3}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r60.0<1;0>:f      r56.0<1>:f       {F@4}
        mad (8|M0)               r57.0<1>:f    r2.5<0;0>:f       r8.0<1;0>:f       r2.4<0>:f        {Compacted,F@4}
        bfn.0xF8 (8|M0)          r24.0<1>:ud   acc2.0<1;0>:ud    r94.2<0;0>:ud     r24.0<1>:ud      {I@1} // s0&s1|s2
        mad (8|M0)               r58.0<1>:f    r2.5<0;0>:f       r9.0<1;0>:f       r2.4<0>:f        {Compacted,F@3}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        sync.nop                             null                             {Compacted,$11.dst}
        mul (8|M0)               acc1.0<1>:f   r57.0<1;1,0>:f    r67.0<1;1,0>:f   {Compacted,F@3}
        mov (8|M0)               r10.0<1>:f    r25.0<1;1,0>:ud                  {Compacted}
        mov (8|M0)               r11.0<1>:f    r24.0<1;1,0>:ud                  {Compacted,I@1}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r66.0<1;0>:f      r58.0<1>:f       {F@5}
        mad (8|M0)               r59.0<1>:f    r2.5<0;0>:f       r10.0<1;0>:f      r2.4<0>:f        {Compacted,F@3}
        mad (8|M0)               r60.0<1>:f    r2.5<0;0>:f       r11.0<1;0>:f      r2.4<0>:f        {Compacted,F@3}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r65.0<1;0>:f      r59.0<1>:f       {F@2}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r64.0<1;0>:f      r60.0<1>:f       {F@2}
        add (8|M0)               r61.0<1>:f    acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
(f0.0)  goto (8|M0)                          L6176                  L6176                
L6080:
        mov (8|M0)               r68.0<1>:ud   r93.0<1;1,0>:ud                 
        mov (8|M0)               r17.0<1>:ud   r92.0<1;1,0>:ud                 
        mov (8|M0)               r16.0<1>:ud   r91.0<1;1,0>:ud                 
        mov (8|M0)               r9.0<1>:f     r90.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r8.0<1>:f     r89.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r5.0<1>:f     r88.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r4.0<1>:f     r87.0<1;1,0>:f                   {Compacted}
        goto (8|M0)                          L6176                  L14984                
L6176:
        join (8|M0)                          L14984                                
L6192:
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r108.5<0;1,0>:ud  r76.7<0;1,0>:ud 
(W&f0.0) cmp (8|M0)   (lt)f0.0   null<1>:d     r2.3<0;1,0>:d     0:w              
(~f0.0) goto (8|M0)                          L6264                  L6264                
L6240:
        mov (8|M0)               r62.0<1>:f    r61.0<1;1,0>:f                   {Compacted,F@5}
        goto (8|M0)                          L6264                  L7328                
L6264:
        join (8|M0)                          L7328                                
L6280:
        addc (8|M0)              r3.0<1>:ud    r86.0<1;1,0>:ud   r108.2<0;1,0>:ud {AccWrEn,Compacted}
        add3 (8|M0)              r4.0<1>:ud    acc0.0<1;0>:ud    r85.0<1;0>:ud     r108.1<0>:ud     {F@2}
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
        mul (8|M0)               acc0.0<1>:f   r81.0<1;1,0>:f    r13.0<1;1,0>:f   {Compacted,$12.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r12.0<1;0>:f      r82.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r11.0<1;0>:f      r83.0<1>:f      
        mul (8|M0)               acc1.0<1>:f   r79.0<1;1,0>:f    r21.0<1;1,0>:f   {Compacted,$13.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r10.0<1;0>:f      r84.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r20.0<1;0>:f      r80.0<1>:f      
        add (8|M0)               acc0.0<1>:f   r87.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r19.0<1;0>:f      r70.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r78.0<1;1,0>:f    r29.0<1;1,0>:f   {Compacted,$14.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r18.0<1;0>:f      r95.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r28.0<1;0>:f      r71.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r27.0<1;0>:f      r72.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r69.0<1;1,0>:f    r35.0<1;1,0>:f   {Compacted,$15.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r26.0<1;0>:f      r107.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r34.0<1;0>:f      r104.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r33.0<1;0>:f      r105.0<1>:f     
        mul (8|M0)               acc2.0<1>:f   r100.0<1;1,0>:f   r41.0<1;1,0>:f   {Compacted,$0.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r32.0<1;0>:f      r106.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r40.0<1;0>:f      r101.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r39.0<1;0>:f      r102.0<1>:f     
        mul (8|M0)               acc2.0<1>:f   r97.0<1;1,0>:f    r45.0<1;1,0>:f   {Compacted,$1.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r38.0<1;0>:f      r103.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r44.0<1;0>:f      r98.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r43.0<1;0>:f      r99.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r73.0<1;1,0>:f    r49.0<1;1,0>:f   {Compacted,$2.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r42.0<1;0>:f      r55.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r48.0<1;0>:f      r96.0<1>:f      
        mul (8|M0)               acc3.0<1>:f   r57.0<1;1,0>:f    r53.0<1;1,0>:f   {Compacted,$3.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r47.0<1;0>:f      r54.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r52.0<1;0>:f      r58.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r46.0<1;0>:f      r56.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     r51.0<1;0>:f      r59.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r50.0<1;0>:f      r60.0<1>:f      
        add (8|M0)               r68.0<1>:f    acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mov (8|M0)               r62.0<1>:f    r68.0<1;1,0>:f                   {Compacted,F@1}
L7328:
        join (8|M0)                          L14984                                
L7344:
(W)     mov (1|M0)               f1.1<1>:uw    r108.14<0;1,0>:uw               
(f1.1)  goto (8|M0)                          L7472                  L7472                
L7376:
        mov (8|M0)               r68.0<1>:ud   r93.0<1;1,0>:ud                  {F@1}
        mov (8|M0)               r17.0<1>:ud   r92.0<1;1,0>:ud                 
        mov (8|M0)               r16.0<1>:ud   r91.0<1;1,0>:ud                 
        mov (8|M0)               r9.0<1>:f     r90.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r8.0<1>:f     r89.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r5.0<1>:f     r88.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r4.0<1>:f     r62.0<1;1,0>:f                   {Compacted}
        goto (8|M0)                          L7472                  L14984                
L7472:
        join (8|M0)                          L14984                                
L7488:
(~f0.0) goto (8|M0)                          L7528                  L7528                
L7504:
        mov (8|M0)               r63.0<1>:f    r61.0<1;1,0>:f                   {Compacted}
        goto (8|M0)                          L7528                  L8592                
L7528:
        join (8|M0)                          L8592                                
L7544:
        addc (8|M0)              r3.0<1>:ud    r86.0<1;1,0>:ud   r108.0<0;1,0>:ud {AccWrEn,Compacted}
        add3 (8|M0)              r4.0<1>:ud    acc0.0<1;0>:ud    r85.0<1;0>:ud     r94.7<0>:ud      {F@2}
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
        mul (8|M0)               acc0.0<1>:f   r81.0<1;1,0>:f    r13.0<1;1,0>:f   {Compacted,$4.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r12.0<1;0>:f      r82.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r11.0<1;0>:f      r83.0<1>:f      
        mul (8|M0)               acc1.0<1>:f   r79.0<1;1,0>:f    r21.0<1;1,0>:f   {Compacted,$5.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r10.0<1;0>:f      r84.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r20.0<1;0>:f      r80.0<1>:f      
        add (8|M0)               acc0.0<1>:f   r88.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r19.0<1;0>:f      r70.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r78.0<1;1,0>:f    r29.0<1;1,0>:f   {Compacted,$6.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r18.0<1;0>:f      r95.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r28.0<1;0>:f      r71.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r27.0<1;0>:f      r72.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r69.0<1;1,0>:f    r35.0<1;1,0>:f   {Compacted,$7.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r26.0<1;0>:f      r107.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r34.0<1;0>:f      r104.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r33.0<1;0>:f      r105.0<1>:f     
        mul (8|M0)               acc2.0<1>:f   r100.0<1;1,0>:f   r41.0<1;1,0>:f   {Compacted,$8.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r32.0<1;0>:f      r106.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r40.0<1;0>:f      r101.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r39.0<1;0>:f      r102.0<1>:f     
        mul (8|M0)               acc2.0<1>:f   r97.0<1;1,0>:f    r45.0<1;1,0>:f   {Compacted,$9.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r38.0<1;0>:f      r103.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r44.0<1;0>:f      r98.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r43.0<1;0>:f      r99.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r73.0<1;1,0>:f    r49.0<1;1,0>:f   {Compacted,$10.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r42.0<1;0>:f      r55.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r48.0<1;0>:f      r96.0<1>:f      
        mul (8|M0)               acc3.0<1>:f   r57.0<1;1,0>:f    r53.0<1;1,0>:f   {Compacted,$11.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r47.0<1;0>:f      r54.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r52.0<1;0>:f      r58.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r46.0<1;0>:f      r56.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     r51.0<1;0>:f      r59.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r50.0<1;0>:f      r60.0<1>:f      
        add (8|M0)               r68.0<1>:f    acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mov (8|M0)               r63.0<1>:f    r68.0<1;1,0>:f                   {Compacted,F@1}
L8592:
        join (8|M0)                          L14984                                
L8608:
(W)     mov (1|M0)               f1.1<1>:uw    r108.15<0;1,0>:uw               
(f1.1)  goto (8|M0)                          L8736                  L8736                
L8640:
        mov (8|M0)               r68.0<1>:ud   r93.0<1;1,0>:ud                  {F@1}
        mov (8|M0)               r17.0<1>:ud   r92.0<1;1,0>:ud                 
        mov (8|M0)               r16.0<1>:ud   r91.0<1;1,0>:ud                 
        mov (8|M0)               r9.0<1>:f     r90.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r8.0<1>:f     r89.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r5.0<1>:f     r63.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r4.0<1>:f     r62.0<1;1,0>:f                   {Compacted}
        goto (8|M0)                          L8736                  L14984                
L8736:
        join (8|M0)                          L14984                                
L8752:
(~f0.0) goto (8|M0)                          L8792                  L8792                
L8768:
        mov (8|M0)               r64.0<1>:f    r61.0<1;1,0>:f                   {Compacted}
        goto (8|M0)                          L8792                  L9856                
L8792:
        join (8|M0)                          L9856                                
L8808:
        addc (8|M0)              r3.0<1>:ud    r86.0<1;1,0>:ud   r94.6<0;1,0>:ud  {AccWrEn,Compacted}
        add3 (8|M0)              r4.0<1>:ud    acc0.0<1;0>:ud    r85.0<1;0>:ud     r94.5<0>:ud      {F@2}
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
        mul (8|M0)               acc0.0<1>:f   r81.0<1;1,0>:f    r13.0<1;1,0>:f   {Compacted,$12.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r12.0<1;0>:f      r82.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r11.0<1;0>:f      r83.0<1>:f      
        mul (8|M0)               acc1.0<1>:f   r79.0<1;1,0>:f    r21.0<1;1,0>:f   {Compacted,$13.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r10.0<1;0>:f      r84.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r20.0<1;0>:f      r80.0<1>:f      
        add (8|M0)               acc0.0<1>:f   r89.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r19.0<1;0>:f      r70.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r78.0<1;1,0>:f    r29.0<1;1,0>:f   {Compacted,$14.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r18.0<1;0>:f      r95.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r28.0<1;0>:f      r71.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r27.0<1;0>:f      r72.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r69.0<1;1,0>:f    r35.0<1;1,0>:f   {Compacted,$15.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r26.0<1;0>:f      r107.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r34.0<1;0>:f      r104.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r33.0<1;0>:f      r105.0<1>:f     
        mul (8|M0)               acc2.0<1>:f   r100.0<1;1,0>:f   r41.0<1;1,0>:f   {Compacted,$0.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r32.0<1;0>:f      r106.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r40.0<1;0>:f      r101.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r39.0<1;0>:f      r102.0<1>:f     
        mul (8|M0)               acc2.0<1>:f   r97.0<1;1,0>:f    r45.0<1;1,0>:f   {Compacted,$1.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r38.0<1;0>:f      r103.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r44.0<1;0>:f      r98.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r43.0<1;0>:f      r99.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r73.0<1;1,0>:f    r49.0<1;1,0>:f   {Compacted,$2.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r42.0<1;0>:f      r55.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r48.0<1;0>:f      r96.0<1>:f      
        mul (8|M0)               acc3.0<1>:f   r57.0<1;1,0>:f    r53.0<1;1,0>:f   {Compacted,$3.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r47.0<1;0>:f      r54.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r52.0<1;0>:f      r58.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r46.0<1;0>:f      r56.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     r51.0<1;0>:f      r59.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r50.0<1;0>:f      r60.0<1>:f      
        add (8|M0)               r68.0<1>:f    acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mov (8|M0)               r64.0<1>:f    r68.0<1;1,0>:f                   {Compacted,F@1}
L9856:
        join (8|M0)                          L14984                                
L9872:
(W)     mov (1|M0)               f1.1<1>:uw    r109.0<0;1,0>:uw                
(f1.1)  goto (8|M0)                          L10000                  L10000                
L9904:
        mov (8|M0)               r68.0<1>:ud   r93.0<1;1,0>:ud                  {F@1}
        mov (8|M0)               r17.0<1>:ud   r92.0<1;1,0>:ud                 
        mov (8|M0)               r16.0<1>:ud   r91.0<1;1,0>:ud                 
        mov (8|M0)               r9.0<1>:f     r90.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r8.0<1>:f     r64.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r5.0<1>:f     r63.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r4.0<1>:f     r62.0<1;1,0>:f                   {Compacted}
        goto (8|M0)                          L10000                  L14984                
L10000:
        join (8|M0)                          L14984                                
L10016:
(~f0.0) goto (8|M0)                          L10056                  L10056                
L10032:
        mov (8|M0)               r65.0<1>:f    r61.0<1;1,0>:f                   {Compacted}
        goto (8|M0)                          L10056                  L11120                
L10056:
        join (8|M0)                          L11120                                
L10072:
        addc (8|M0)              r3.0<1>:ud    r86.0<1;1,0>:ud   r76.5<0;1,0>:ud  {AccWrEn,Compacted}
        add3 (8|M0)              r4.0<1>:ud    acc0.0<1;0>:ud    r85.0<1;0>:ud     r76.4<0>:ud      {F@2}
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
        mul (8|M0)               acc0.0<1>:f   r81.0<1;1,0>:f    r13.0<1;1,0>:f   {Compacted,$4.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r12.0<1;0>:f      r82.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r11.0<1;0>:f      r83.0<1>:f      
        mul (8|M0)               acc1.0<1>:f   r79.0<1;1,0>:f    r21.0<1;1,0>:f   {Compacted,$5.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r10.0<1;0>:f      r84.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r20.0<1;0>:f      r80.0<1>:f      
        add (8|M0)               acc0.0<1>:f   r90.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r19.0<1;0>:f      r70.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r78.0<1;1,0>:f    r29.0<1;1,0>:f   {Compacted,$6.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r18.0<1;0>:f      r95.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r28.0<1;0>:f      r71.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r27.0<1;0>:f      r72.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r69.0<1;1,0>:f    r35.0<1;1,0>:f   {Compacted,$7.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r26.0<1;0>:f      r107.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r34.0<1;0>:f      r104.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r33.0<1;0>:f      r105.0<1>:f     
        mul (8|M0)               acc2.0<1>:f   r100.0<1;1,0>:f   r41.0<1;1,0>:f   {Compacted,$8.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r32.0<1;0>:f      r106.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r40.0<1;0>:f      r101.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r39.0<1;0>:f      r102.0<1>:f     
        mul (8|M0)               acc2.0<1>:f   r97.0<1;1,0>:f    r45.0<1;1,0>:f   {Compacted,$9.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r38.0<1;0>:f      r103.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r44.0<1;0>:f      r98.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r43.0<1;0>:f      r99.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r73.0<1;1,0>:f    r49.0<1;1,0>:f   {Compacted,$10.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r42.0<1;0>:f      r55.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r48.0<1;0>:f      r96.0<1>:f      
        mul (8|M0)               acc3.0<1>:f   r57.0<1;1,0>:f    r53.0<1;1,0>:f   {Compacted,$11.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r47.0<1;0>:f      r54.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r52.0<1;0>:f      r58.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r46.0<1;0>:f      r56.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     r51.0<1;0>:f      r59.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r50.0<1;0>:f      r60.0<1>:f      
        add (8|M0)               r68.0<1>:f    acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mov (8|M0)               r65.0<1>:f    r68.0<1;1,0>:f                   {Compacted,F@1}
L11120:
        join (8|M0)                          L14984                                
L11136:
(W)     mov (1|M0)               f1.1<1>:uw    r108.12<0;1,0>:uw               
(f1.1)  goto (8|M0)                          L11264                  L11264                
L11168:
        mov (8|M0)               r68.0<1>:ud   r93.0<1;1,0>:ud                  {F@1}
        mov (8|M0)               r17.0<1>:ud   r92.0<1;1,0>:ud                 
        mov (8|M0)               r16.0<1>:ud   r91.0<1;1,0>:ud                 
        mov (8|M0)               r9.0<1>:f     r65.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r8.0<1>:f     r64.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r5.0<1>:f     r63.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r4.0<1>:f     r62.0<1;1,0>:f                   {Compacted}
        goto (8|M0)                          L11264                  L14984                
L11264:
        join (8|M0)                          L14984                                
L11280:
(~f0.0) goto (8|M0)                          L11320                  L11320                
L11296:
        mov (8|M0)               r66.0<1>:f    r61.0<1;1,0>:f                   {Compacted}
        goto (8|M0)                          L11320                  L12384                
L11320:
        join (8|M0)                          L12384                                
L11336:
        addc (8|M0)              r3.0<1>:ud    r86.0<1;1,0>:ud   r75.7<0;1,0>:ud  {AccWrEn,Compacted}
        add3 (8|M0)              r4.0<1>:ud    acc0.0<1;0>:ud    r85.0<1;0>:ud     r75.6<0>:ud      {F@2}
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
        mul (8|M0)               acc0.0<1>:f   r81.0<1;1,0>:f    r13.0<1;1,0>:f   {Compacted,$12.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r12.0<1;0>:f      r82.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r11.0<1;0>:f      r83.0<1>:f      
        mul (8|M0)               acc1.0<1>:f   r79.0<1;1,0>:f    r21.0<1;1,0>:f   {Compacted,$13.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r10.0<1;0>:f      r84.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r20.0<1;0>:f      r80.0<1>:f      
        add (8|M0)               acc0.0<1>:f   r91.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r19.0<1;0>:f      r70.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r78.0<1;1,0>:f    r29.0<1;1,0>:f   {Compacted,$14.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r18.0<1;0>:f      r95.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r28.0<1;0>:f      r71.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r27.0<1;0>:f      r72.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r69.0<1;1,0>:f    r35.0<1;1,0>:f   {Compacted,$15.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r26.0<1;0>:f      r107.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r34.0<1;0>:f      r104.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r33.0<1;0>:f      r105.0<1>:f     
        mul (8|M0)               acc2.0<1>:f   r100.0<1;1,0>:f   r41.0<1;1,0>:f   {Compacted,$0.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r32.0<1;0>:f      r106.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r40.0<1;0>:f      r101.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r39.0<1;0>:f      r102.0<1>:f     
        mul (8|M0)               acc2.0<1>:f   r97.0<1;1,0>:f    r45.0<1;1,0>:f   {Compacted,$1.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r38.0<1;0>:f      r103.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r44.0<1;0>:f      r98.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r43.0<1;0>:f      r99.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r73.0<1;1,0>:f    r49.0<1;1,0>:f   {Compacted,$2.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r42.0<1;0>:f      r55.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r48.0<1;0>:f      r96.0<1>:f      
        mul (8|M0)               acc3.0<1>:f   r57.0<1;1,0>:f    r53.0<1;1,0>:f   {Compacted,$3.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r47.0<1;0>:f      r54.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r52.0<1;0>:f      r58.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r46.0<1;0>:f      r56.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     r51.0<1;0>:f      r59.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r50.0<1;0>:f      r60.0<1>:f      
        add (8|M0)               r68.0<1>:f    acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mov (8|M0)               r66.0<1>:f    r68.0<1;1,0>:f                   {Compacted,F@1}
L12384:
        join (8|M0)                          L14984                                
L12400:
(f1.0)  goto (8|M0)                          L12512                  L12512                
L12416:
        mov (8|M0)               r68.0<1>:ud   r93.0<1;1,0>:ud                  {F@1}
        mov (8|M0)               r17.0<1>:ud   r92.0<1;1,0>:ud                 
        mov (8|M0)               r16.0<1>:ud   r66.0<1;1,0>:ud                 
        mov (8|M0)               r9.0<1>:f     r65.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r8.0<1>:f     r64.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r5.0<1>:f     r63.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r4.0<1>:f     r62.0<1;1,0>:f                   {Compacted}
        goto (8|M0)                          L12512                  L14984                
L12512:
        join (8|M0)                          L14984                                
L12528:
(~f0.0) goto (8|M0)                          L12568                  L12568                
L12544:
        mov (8|M0)               r68.0<1>:f    r61.0<1;1,0>:f                   {Compacted,I@6}
        goto (8|M0)                          L12568                  L13624                
L12568:
        join (8|M0)                          L13624                                
L12584:
        addc (8|M0)              r3.0<1>:ud    r86.0<1;1,0>:ud   r75.5<0;1,0>:ud  {AccWrEn,Compacted}
        add3 (8|M0)              r4.0<1>:ud    acc0.0<1;0>:ud    r85.0<1;0>:ud     r75.4<0>:ud      {F@2}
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
        mul (8|M0)               acc0.0<1>:f   r81.0<1;1,0>:f    r13.0<1;1,0>:f   {Compacted,$4.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r12.0<1;0>:f      r82.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r11.0<1;0>:f      r83.0<1>:f      
        mul (8|M0)               acc1.0<1>:f   r79.0<1;1,0>:f    r21.0<1;1,0>:f   {Compacted,$5.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r10.0<1;0>:f      r84.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r20.0<1;0>:f      r80.0<1>:f      
        add (8|M0)               acc0.0<1>:f   r92.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r19.0<1;0>:f      r70.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r78.0<1;1,0>:f    r29.0<1;1,0>:f   {Compacted,$6.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r18.0<1;0>:f      r95.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r28.0<1;0>:f      r71.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r27.0<1;0>:f      r72.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r69.0<1;1,0>:f    r35.0<1;1,0>:f   {Compacted,$7.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r26.0<1;0>:f      r107.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r34.0<1;0>:f      r104.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r33.0<1;0>:f      r105.0<1>:f     
        mul (8|M0)               acc2.0<1>:f   r100.0<1;1,0>:f   r41.0<1;1,0>:f   {Compacted,$8.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r32.0<1;0>:f      r106.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r40.0<1;0>:f      r101.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r39.0<1;0>:f      r102.0<1>:f     
        mul (8|M0)               acc2.0<1>:f   r97.0<1;1,0>:f    r45.0<1;1,0>:f   {Compacted,$9.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r38.0<1;0>:f      r103.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r44.0<1;0>:f      r98.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r43.0<1;0>:f      r99.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r73.0<1;1,0>:f    r49.0<1;1,0>:f   {Compacted,$10.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r42.0<1;0>:f      r55.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r48.0<1;0>:f      r96.0<1>:f      
        mul (8|M0)               acc3.0<1>:f   r57.0<1;1,0>:f    r53.0<1;1,0>:f   {Compacted,$11.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r47.0<1;0>:f      r54.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r52.0<1;0>:f      r58.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r46.0<1;0>:f      r56.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     r51.0<1;0>:f      r59.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r50.0<1;0>:f      r60.0<1>:f      
        add (8|M0)               r68.0<1>:f    acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
L13624:
        join (8|M0)                          L14984                                
L13640:
(f0.1)  goto (8|M0)                          L13752                  L13752                
L13656:
        mov (8|M0)               r17.0<1>:ud   r68.0<1;1,0>:ud                  {F@1}
        mov (8|M0)               r16.0<1>:ud   r66.0<1;1,0>:ud                 
        mov (8|M0)               r9.0<1>:ud    r65.0<1;1,0>:ud                 
        mov (8|M0)               r8.0<1>:f     r64.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r5.0<1>:f     r63.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r4.0<1>:f     r62.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r68.0<1>:f    r93.0<1;1,0>:f                   {Compacted,I@3}
        goto (8|M0)                          L13752                  L14984                
L13752:
        join (8|M0)                          L14984                                
L13768:
(~f0.0) goto (8|M0)                          L13880                  L13880                
L13784:
        mov (8|M0)               r17.0<1>:ud   r68.0<1;1,0>:ud                  {F@1}
        mov (8|M0)               r16.0<1>:ud   r66.0<1;1,0>:ud                 
        mov (8|M0)               r9.0<1>:ud    r65.0<1;1,0>:ud                 
        mov (8|M0)               r8.0<1>:f     r64.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r5.0<1>:f     r63.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r4.0<1>:f     r62.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r68.0<1>:f    r61.0<1;1,0>:f                   {Compacted,I@3}
        goto (8|M0)                          L13880                  L14984                
L13880:
        join (8|M0)                          L14984                                
L13896:
        addc (8|M0)              r3.0<1>:ud    r86.0<1;1,0>:ud   r94.4<0;1,0>:ud  {AccWrEn,Compacted}
        add3 (8|M0)              r4.0<1>:ud    acc0.0<1;0>:ud    r85.0<1;0>:ud     r94.3<0>:ud      {F@2}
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
        mul (8|M0)               acc0.0<1>:f   r81.0<1;1,0>:f    r13.0<1;1,0>:f   {Compacted,$12.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r12.0<1;0>:f      r82.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r11.0<1;0>:f      r83.0<1>:f      
        mul (8|M0)               acc1.0<1>:f   r79.0<1;1,0>:f    r21.0<1;1,0>:f   {Compacted,$13.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r10.0<1;0>:f      r84.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r20.0<1;0>:f      r80.0<1>:f      
        add (8|M0)               acc0.0<1>:f   r93.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r19.0<1;0>:f      r70.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r78.0<1;1,0>:f    r29.0<1;1,0>:f   {Compacted,$14.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r18.0<1;0>:f      r95.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r28.0<1;0>:f      r71.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r27.0<1;0>:f      r72.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r69.0<1;1,0>:f    r35.0<1;1,0>:f   {Compacted,$15.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r26.0<1;0>:f      r107.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r34.0<1;0>:f      r104.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r33.0<1;0>:f      r105.0<1>:f     
        mul (8|M0)               acc2.0<1>:f   r100.0<1;1,0>:f   r41.0<1;1,0>:f   {Compacted,$0.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r32.0<1;0>:f      r106.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r40.0<1;0>:f      r101.0<1>:f     
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r39.0<1;0>:f      r102.0<1>:f     
        mul (8|M0)               acc2.0<1>:f   r97.0<1;1,0>:f    r45.0<1;1,0>:f   {Compacted,$1.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r38.0<1;0>:f      r103.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r44.0<1;0>:f      r98.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r43.0<1;0>:f      r99.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r73.0<1;1,0>:f    r49.0<1;1,0>:f   {Compacted,$2.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r42.0<1;0>:f      r55.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r48.0<1;0>:f      r96.0<1>:f      
        mul (8|M0)               acc3.0<1>:f   r57.0<1;1,0>:f    r53.0<1;1,0>:f   {Compacted,$3.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r47.0<1;0>:f      r54.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r52.0<1;0>:f      r58.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r46.0<1;0>:f      r56.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     r51.0<1;0>:f      r59.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r50.0<1;0>:f      r60.0<1>:f      
        mov (8|M0)               r17.0<1>:f    r68.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r8.0<1>:f     r64.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r4.0<1>:f     r62.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r16.0<1>:f    r66.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r5.0<1>:f     r63.0<1;1,0>:f                   {Compacted}
        add (8|M0)               r68.0<1>:f    acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mov (8|M0)               r9.0<1>:f     r65.0<1;1,0>:f                   {Compacted}
L14984:
        join (8|M0)                          L15272                                
L15000:
(W)     add (1|M0)               r76.7<1>:d    r76.7<0;1,0>:d    1:w              
(W)     addc (1|M0)              r2.0<1>:ud    r76.6<0;1,0>:ud   0xB0:ud              {AccWrEn,A@2}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r76.7<0;1,0>:ud   r75.1<0;1,0>:ud  {I@2}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        mov (8|M0)               r70.0<1>:ud   r17.0<1;1,0>:ud                 
        mov (8|M0)               r71.0<1>:f    r16.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r72.0<1>:f    r9.0<1;1,0>:f                    {Compacted,F@2}
        mov (8|M0)               r73.0<1>:f    r8.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r78.0<1>:f    r5.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r79.0<1>:f    r4.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r69.0<1>:f    r61.0<1;1,0>:f                   {Compacted}
(W)     add (1|M0)               r75.3<1>:ud   r3.0<0;1,0>:ud    r75.3<0;1,0>:ud  {I@2}
(~f1.1) goto (8|M0)                          L15272                  L15272                
L15152:
        mov (8|M0)               r93.0<1>:ud   r68.0<1;1,0>:ud                 
        mov (8|M0)               r92.0<1>:ud   r17.0<1;1,0>:ud                 
        mov (8|M0)               r91.0<1>:ud   r16.0<1;1,0>:ud                 
        mov (8|M0)               r90.0<1>:f    r9.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r89.0<1>:f    r8.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r88.0<1>:f    r5.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r87.0<1>:f    r4.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r96.0<1>:f    r61.0<1;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r76.6<1>:d    r2.0<0;1,0>:d                   
(W)     jmpi                                 L1280                                
L15272:
        join (8|M0)                          L15304                                
L15288:
        mov (8|M0)               r77.0<1>:f    r78.0<1;1,0>:f                   {Compacted,F@7}
        mov (8|M0)               r78.0<1>:f    r79.0<1;1,0>:f                   {Compacted,F@7}
L15304:
        join (8|M0)                          L17744                                
L15320:
(W)     shl (1|M0)               r2.4<1>:d     r75.2<0;1,0>:d    2:w              
(W)     add (1|M0)               r4.0<1>:d     r75.2<0;1,0>:d    -r2.2<0;1,0>:d   {F@4}
(W)     addc (1|M0)              r7.0<1>:ud    r2.4<0;1,0>:ud    r1.4<0;1,0>:ud   {AccWrEn,I@2}
(W)     shr (1|M0)               r2.5<1>:ud    r75.2<0;1,0>:ud   30:w              
(W)     shl (1|M0)               r4.1<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r75.0<0;1,0>:d    0:w              
(W)     add3 (1|M0)              r3.1<1>:ud    r3.0<0;0>:ud      r2.5<0;0>:ud      r1.5<0>:ud       {I@2}
(W)     addc (1|M0)              r3.0<1>:ud    r4.1<0;1,0>:ud    r1.6<0;1,0>:ud   {AccWrEn}
(W)     shr (1|M0)               r5.0<1>:ud    r4.0<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r75.1<1>:ud   r6.0<0;0>:ud      r5.0<0;0>:ud      r1.7<0>:ud       {I@1}
(f1.0)  goto (8|M0)                          L17744                  L17744                
L15504:
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r75.2<0;1,0>:ud   r2.2<0;1,0>:ud  
        cmp (8|M0)    (eq)f1.1   null<1>:w     r76.0<1;1,0>:w    0:w              
(W)     add (1|M0)               r2.4<1>:d     r2.1<0;1,0>:d     -r2.2<0;1,0>:d  
(W&f0.0) sel (1|M0)              r75.3<1>:d    r7.0<0;1,0>:d     r3.0<0;1,0>:d   
(W&f0.0) sel (1|M0)              r75.2<1>:d    r3.1<0;1,0>:d     r75.1<0;1,0>:d   {I@6}
(W)     mov (8|M0)               r3.0<1>:f     0.0:f                               {Compacted,A@1}
        mov (8|M0)               r3.0<1>:f     r69.0<1;1,0>:f                   {Compacted}
(W&f0.0) sel (1|M0)              r75.1<1>:d    r2.2<0;1,0>:d     r2.4<0;1,0>:d   
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {F@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r5.4<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r5.5<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r2.0<1>:f     r5.4<0;1,0>:f     r5.5<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L15760                  L15760                
L15712:
(W)     mov (1|M0)               r4.0<2>:d     r75.3<0;1,0>:d                  
(W)     mov (1|M0)               r4.1<2>:d     r75.2<0;1,0>:d                  
(W)     send.ugm (1|M0)          null     r4      r2:1    0x0            0x02008584           {A@1,$4} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L15760:
        join (8|M0)                          L17744                                
L15776:
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r75.0<0;1,0>:d    1:w              
(f0.1)  goto (8|M0)                          L17744                  L17744                
L15808:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r78.0<1;1,0>:ud                 
        sync.nop                             null                             {Compacted,$4.src}
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.4<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.5<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r8.0<1>:f     r2.4<0;1,0>:f     r2.5<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L16040                  L16040                
L15944:
(W)     shl (1|M0)               r2.4<1>:d     r75.1<0;1,0>:d    2:w               {F@1}
(W)     shr (1|M0)               r2.5<1>:ud    r75.1<0;1,0>:ud   30:w              
(W)     addc (1|M0)              r3.0<1>:ud    r75.3<0;1,0>:ud   r2.4<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r6.1<2>:ud    r4.0<0;0>:ud      r75.2<0;0>:ud     r2.5<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r6      r8:1    0x0            0x02008584           {A@1,$5} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L16040:
        join (8|M0)                          L17744                                
L16056:
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r75.0<0;1,0>:ud   0x2:uw             
(~f0.0) goto (8|M0)                          L17744                  L17744                
L16088:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r77.0<1;1,0>:ud                 
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.4<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.5<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
        sync.nop                             null                             {Compacted,$5.src}
(W)     add (1|M0)               r8.0<1>:f     r2.4<0;1,0>:f     r2.5<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L16320                  L16320                
L16224:
(W)     shl (1|M0)               r2.4<1>:d     r75.1<0;1,0>:d    3:w               {F@1}
(W)     shr (1|M0)               r2.5<1>:ud    r75.1<0;1,0>:ud   29:w              
(W)     addc (1|M0)              r3.0<1>:ud    r75.3<0;1,0>:ud   r2.4<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r6.1<2>:ud    r4.0<0;0>:ud      r75.2<0;0>:ud     r2.5<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r6      r8:1    0x0            0x02008584           {A@1,$6} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L16320:
        join (8|M0)                          L17744                                
L16336:
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r75.0<0;1,0>:d    3:w              
(f1.0)  goto (8|M0)                          L17744                  L17744                
L16368:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r73.0<1;1,0>:ud                 
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.4<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.5<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r2.0<1>:f     r2.4<0;1,0>:f     r2.5<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L16600                  L16600                
L16496:
(W)     mul (1|M0)               acc0.0<1>:ud  r75.1<0;1,0>:ud   0xC:uw             
(W)     mach (1|M0)              r4.0<1>:ud    r75.1<0;1,0>:ud   0xC:ud              {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r5.0<1>:ud    r75.3<0;1,0>:ud   r3.0<0;1,0>:ud   {AccWrEn,I@1}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$6.src}
(W)     mov (1|M0)               r8.0<2>:f     r5.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r8.1<2>:ud    r6.0<0;0>:ud      r75.2<0;0>:ud     r4.0<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r8      r2:1    0x0            0x02008584           {A@1,$7} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L16600:
        join (8|M0)                          L17744                                
L16616:
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r75.0<0;1,0>:ud   0x4:uw             
(~f0.1) goto (8|M0)                          L17744                  L17744                
L16648:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r72.0<1;1,0>:ud                 
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
        sync.nop                             null                             {Compacted,$7.src}
(W)     add (1|M0)               r2.4<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.5<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
        sync.nop                             null                             {Compacted,$6.src}
(W)     add (1|M0)               r8.0<1>:f     r2.4<0;1,0>:f     r2.5<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L16888                  L16888                
L16792:
(W)     shl (1|M0)               r2.4<1>:d     r75.1<0;1,0>:d    4:w               {F@1}
(W)     shr (1|M0)               r2.5<1>:ud    r75.1<0;1,0>:ud   28:w              
(W)     addc (1|M0)              r3.0<1>:ud    r75.3<0;1,0>:ud   r2.4<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r6.1<2>:ud    r4.0<0;0>:ud      r75.2<0;0>:ud     r2.5<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r6      r8:1    0x0            0x02008584           {A@1,$8} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L16888:
        join (8|M0)                          L17744                                
L16904:
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r75.0<0;1,0>:d    5:w              
(f0.0)  goto (8|M0)                          L17744                  L17744                
L16936:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r71.0<1;1,0>:ud                 
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.4<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.5<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r2.0<1>:f     r2.4<0;1,0>:f     r2.5<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L17168                  L17168                
L17064:
(W)     mul (1|M0)               acc0.0<1>:ud  r75.1<0;1,0>:ud   0x14:uw             
(W)     mach (1|M0)              r4.0<1>:ud    r75.1<0;1,0>:ud   0x14:ud              {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r5.0<1>:ud    r75.3<0;1,0>:ud   r3.0<0;1,0>:ud   {AccWrEn,I@1}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$8.src}
(W)     mov (1|M0)               r8.0<2>:f     r5.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r8.1<2>:ud    r6.0<0;0>:ud      r75.2<0;0>:ud     r4.0<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r8      r2:1    0x0            0x02008584           {A@1,$9} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L17168:
        join (8|M0)                          L17744                                
L17184:
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r75.0<0;1,0>:ud   0x6:uw             
(~f1.0) goto (8|M0)                          L17744                  L17744                
L17216:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r70.0<1;1,0>:ud                 
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
        sync.nop                             null                             {Compacted,$9.src}
(W)     add (1|M0)               r2.4<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.5<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r2.0<1>:f     r2.4<0;1,0>:f     r2.5<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L17456                  L17456                
L17352:
(W)     mul (1|M0)               acc0.0<1>:ud  r75.1<0;1,0>:ud   0x18:uw             
(W)     mach (1|M0)              r4.0<1>:ud    r75.1<0;1,0>:ud   0x18:ud              {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r5.0<1>:ud    r75.3<0;1,0>:ud   r3.0<0;1,0>:ud   {AccWrEn,I@1}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$8.src}
(W)     mov (1|M0)               r8.0<2>:f     r5.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r8.1<2>:ud    r6.0<0;0>:ud      r75.2<0;0>:ud     r4.0<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r8      r2:1    0x0            0x02008584           {A@1,$10} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L17456:
        join (8|M0)                          L17744                                
L17472:
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r75.0<0;1,0>:d    7:w              
(f0.1)  goto (8|M0)                          L17744                  L17744                
L17504:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r68.0<1;1,0>:ud                 
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
        sync.nop                             null                             {Compacted,$10.src}
(W)     add (1|M0)               r2.4<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.5<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r2.0<1>:f     r2.4<0;1,0>:f     r2.5<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L17744                  L17744                
L17640:
(W)     mul (1|M0)               acc0.0<1>:ud  r75.1<0;1,0>:ud   0x1C:uw             
(W)     mach (1|M0)              r4.0<1>:ud    r75.1<0;1,0>:ud   0x1C:ud              {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r5.0<1>:ud    r75.3<0;1,0>:ud   r3.0<0;1,0>:ud   {AccWrEn,I@1}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$8.src}
(W)     mov (1|M0)               r8.0<2>:f     r5.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r8.1<2>:ud    r6.0<0;0>:ud      r75.2<0;0>:ud     r4.0<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r8      r2:1    0x0            0x02008584           {A@1,$11} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L17744:
        join (8|M0)                          L17760                                
L17760:
(W)     mov (8|M0)               r127.0<1>:f   r74.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L17784:
(W)     mov (16|M0)              null<1>:ud    0xDA05F016:ud                             
(W)     mov (16|M0)              null<1>:ud    0x7990B6F3:ud                             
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
