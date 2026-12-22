// As ocloc compiled it from a scratch .cl: SIMD8 as shipped, two blocks a loop turn with the four key loads of both issued before the dot products (block b and b + 16 of the group). Not hand-edited.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r118.0<1>:ud  r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     mov (1|M0)               r36.4<1>:d    r118.7<0;1,0>:d                  {A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     shl (1|M0)               r2.5<1>:d     r36.4<0;1,0>:d    2:w               {I@1}
(W)     shl (1|M0)               r2.6<1>:d     r2.5<0;1,0>:d     2:w               {I@1}
(W)     shr (1|M0)               r3.0<1>:ud    r2.5<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r4.0<1>:ud    r2.6<0;1,0>:ud    r1.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r4.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r6.1<2>:ud    r5.0<0;0>:ud      r3.0<0;0>:ud      r1.7<0>:ud       {I@1}
(W)     send.ugm (1|M0)          r7       r6      null:0  0x0            0x02108580           {A@1,$1} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     add (1|M0)               r8.0<1>:d     r7.0<0;1,0>:d     1:w               {Compacted,$1.dst}
(W)     shr (1|M0)               r119.0<1>:ud  r8.0<0;1,0>:ud    2:w               {I@1}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r119.0<0;1,0>:ud  r2.0<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L6056                  L6056                
L288:
(W)     mov (8|M0)               r36.0<1>:w    0x76543210:v                              
(W)     shl (1|M0)               r2.5<1>:d     r36.4<0;1,0>:d    7:w              
        mov (8|M0)               r3.0<1>:d     r36.0<1;1,0>:uw                  {I@2}
        addc (8|M0)              r4.0<1>:ud    r2.5<0;1,0>:ud    r3.0<1;1,0>:ud   {AccWrEn,Compacted,I@1}
        shl (8|M0)               r5.0<1>:d     r4.0<1;1,0>:d     4:w               {Compacted,I@1}
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   4:w              
        shr (8|M0)               r4.0<1>:ud    r4.0<1;1,0>:ud    28:w              
        addc (8|M0)              r123.0<1>:ud  r5.0<1;1,0>:ud    r1.0<0;1,0>:ud   {AccWrEn,Compacted,I@3}
        or (8|M0)                r6.0<1>:d     r6.0<1;1,0>:d     r4.0<1;1,0>:d    {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r118.1<0;1,0>:d   4:w               {Compacted}
        add3 (8|M0)              r122.0<1>:ud  acc0.0<1;0>:ud    r6.0<1;0>:ud      r1.1<0>:ud       {I@2}
        addc (8|M0)              r125.0<1>:ud  r123.0<1;1,0>:ud  0x80:ud              {AccWrEn,Compacted}
(W)     add (1|M0)               r119.4<1>:d   r118.8<0;1,0>:ub  r5.0<0;1,0>:d    {I@3}
        add (8|M0)               r124.0<1>:ud  acc0.0<1;1,0>:ud  r122.0<1;1,0>:ud {I@3}
        addc (8|M0)              r127.0<1>:ud  r123.0<1;1,0>:ud  0x100:ud              {AccWrEn,Compacted}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r119.4<0;1,0>:ud  r119.0<0;1,0>:ud {I@3}
        add (8|M0)               r126.0<1>:ud  acc0.0<1;1,0>:ud  r122.0<1;1,0>:ud
        addc (8|M0)              r13.0<1>:ud   r123.0<1;1,0>:ud  0x180:ud              {AccWrEn,Compacted}
        add (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud  r122.0<1;1,0>:ud
        addc (8|M0)              r15.0<1>:ud   r123.0<1;1,0>:ud  0x200:ud              {AccWrEn,Compacted}
        add (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud  r122.0<1;1,0>:ud
        addc (8|M0)              r17.0<1>:ud   r123.0<1;1,0>:ud  0x280:ud              {AccWrEn,Compacted}
        add (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud  r122.0<1;1,0>:ud
        addc (8|M0)              r19.0<1>:ud   r123.0<1;1,0>:ud  0x300:ud              {AccWrEn,Compacted}
        add (8|M0)               r18.0<1>:ud   acc0.0<1;1,0>:ud  r122.0<1;1,0>:ud
        addc (8|M0)              r21.0<1>:ud   r123.0<1;1,0>:ud  0x380:ud              {AccWrEn,Compacted}
        add (8|M0)               r20.0<1>:ud   acc0.0<1;1,0>:ud  r122.0<1;1,0>:ud
        addc (8|M0)              r23.0<1>:ud   r123.0<1;1,0>:ud  0x400:ud              {AccWrEn,Compacted}
        add (8|M0)               r22.0<1>:ud   acc0.0<1;1,0>:ud  r122.0<1;1,0>:ud
        addc (8|M0)              r25.0<1>:ud   r123.0<1;1,0>:ud  0x480:ud              {AccWrEn,Compacted}
        add (8|M0)               r24.0<1>:ud   acc0.0<1;1,0>:ud  r122.0<1;1,0>:ud
        addc (8|M0)              r27.0<1>:ud   r123.0<1;1,0>:ud  0x500:ud              {AccWrEn,Compacted}
        add (8|M0)               r26.0<1>:ud   acc0.0<1;1,0>:ud  r122.0<1;1,0>:ud
        addc (8|M0)              r29.0<1>:ud   r123.0<1;1,0>:ud  0x580:ud              {AccWrEn,Compacted}
        add (8|M0)               r28.0<1>:ud   acc0.0<1;1,0>:ud  r122.0<1;1,0>:ud
        addc (8|M0)              r31.0<1>:ud   r123.0<1;1,0>:ud  0x600:ud              {AccWrEn,Compacted}
        add (8|M0)               r30.0<1>:ud   acc0.0<1;1,0>:ud  r122.0<1;1,0>:ud
        addc (8|M0)              r33.0<1>:ud   r123.0<1;1,0>:ud  0x680:ud              {AccWrEn,Compacted}
        add (8|M0)               r32.0<1>:ud   acc0.0<1;1,0>:ud  r122.0<1;1,0>:ud
        addc (8|M0)              r35.0<1>:ud   r123.0<1;1,0>:ud  0x700:ud              {AccWrEn,Compacted}
        add (8|M0)               r34.0<1>:ud   acc0.0<1;1,0>:ud  r122.0<1;1,0>:ud
        addc (8|M0)              r38.0<1>:ud   r123.0<1;1,0>:ud  0x780:ud              {AccWrEn,Compacted}
        add (8|M0)               r37.0<1>:ud   acc0.0<1;1,0>:ud  r122.0<1;1,0>:ud
(W)     mul (1|M0)               acc0.0<1>:d   r36.4<0;1,0>:d    r2.2<0;1,0>:uw  
(W)     mach (1|M0)              r3.0<1>:d     r36.4<0;1,0>:d    r2.1<0;1,0>:d   
(W)     shl (1|M0)               r2.5<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     shr (1|M0)               r2.6<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r120.0<1>:ud  r2.5<0;1,0>:ud    r1.4<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r119.1<1>:ud  r4.0<0;0>:ud      r2.6<0;0>:ud      r1.5<0>:ud       {I@1}
(~f0.1) goto (8|M0)                          L6056                  L6056                
L928:
        mov (8|M0)               r4.0<2>:d     r123.0<1;1,0>:d                 
        mov (8|M0)               r6.0<2>:d     r125.0<1;1,0>:d                 
        mov (8|M0)               r8.0<2>:d     r127.0<1;1,0>:d                 
        mov (8|M0)               r10.0<2>:d    r13.0<1;1,0>:d                  
        mov (8|M0)               r4.1<2>:d     r122.0<1;1,0>:d                 
        mov (8|M0)               r6.1<2>:d     r124.0<1;1,0>:d                 
        mov (8|M0)               r8.1<2>:d     r126.0<1;1,0>:d                 
        mov (8|M0)               r10.1<2>:d    r12.0<1;1,0>:d                  
        mov (8|M0)               r12.0<2>:d    r15.0<1;1,0>:d                  
        mov (8|M0)               r12.1<2>:d    r14.0<1;1,0>:d                  
        mov (8|M0)               r14.0<2>:d    r17.0<1;1,0>:d                  
        mov (8|M0)               r14.1<2>:d    r16.0<1;1,0>:d                  
        mov (8|M0)               r16.0<2>:d    r19.0<1;1,0>:d                  
        mov (8|M0)               r16.1<2>:d    r18.0<1;1,0>:d                  
        mov (8|M0)               r18.0<2>:d    r21.0<1;1,0>:d                  
        mov (8|M0)               r18.1<2>:d    r20.0<1;1,0>:d                  
        mov (8|M0)               r20.0<2>:d    r23.0<1;1,0>:d                  
        mov (8|M0)               r20.1<2>:d    r22.0<1;1,0>:d                  
        mov (8|M0)               r22.0<2>:d    r25.0<1;1,0>:d                  
        mov (8|M0)               r22.1<2>:d    r24.0<1;1,0>:d                  
        mov (8|M0)               r24.0<2>:d    r27.0<1;1,0>:d                  
        mov (8|M0)               r24.1<2>:d    r26.0<1;1,0>:d                  
        mov (8|M0)               r26.0<2>:d    r29.0<1;1,0>:d                  
        mov (8|M0)               r26.1<2>:d    r28.0<1;1,0>:d                  
        mov (8|M0)               r28.0<2>:d    r31.0<1;1,0>:d                  
        mov (8|M0)               r28.1<2>:d    r30.0<1;1,0>:d                  
        mov (8|M0)               r30.0<2>:d    r33.0<1;1,0>:d                  
        mov (8|M0)               r30.1<2>:d    r32.0<1;1,0>:d                  
        mov (8|M0)               r32.0<2>:d    r35.0<1;1,0>:d                  
        mov (8|M0)               r32.1<2>:d    r34.0<1;1,0>:d                  
        mov (8|M0)               r34.0<2>:d    r38.0<1;1,0>:d                  
        mov (8|M0)               r34.1<2>:d    r37.0<1;1,0>:d                  
        send.ugm (8|M0)          r114     r4      null:0  0x0            0x04403580           {$2} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r110     r6      null:0  0x0            0x04403580           {$3} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r106     r8      null:0  0x0            0x04403580           {$4} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r102     r10     null:0  0x0            0x04403580           {$5} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r98      r12     null:0  0x0            0x04403580           {$6} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r94      r14     null:0  0x0            0x04403580           {$7} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r90      r16     null:0  0x0            0x04403580           {$8} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r86      r18     null:0  0x0            0x04403580           {$9} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r82      r20     null:0  0x0            0x04403580           {$10} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r78      r22     null:0  0x0            0x04403580           {$11} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r74      r24     null:0  0x0            0x04403580           {A@7,$12} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r70      r26     null:0  0x0            0x04403580           {A@7,$13} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r66      r28     null:0  0x0            0x04403580           {A@7,$14} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r62      r30     null:0  0x0            0x04403580           {A@5,$15} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r58      r32     null:0  0x0            0x04403580           {A@3,$0} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r54      r34     null:0  0x0            0x04403580           {A@1,$1} // wr:2+0, rd:4; load.ugm.d32x4.a64
(W)     shl (1|M0)               r120.1<1>:d   r2.2<0;1,0>:d     4:w              
        cmp (8|M0)    (eq)f0.1   null<1>:w     r36.0<1;1,0>:w    0:w              
(W)     shl (1|M0)               r119.3<1>:d   r2.2<0;1,0>:d     5:w              
(W)     mov (1|M0)               r119.2<1>:f   r1.2<0;1,0>:f                   
(W)     mov (1|M0)               r119.7<1>:d   r1.3<0;1,0>:d                   
        mov (8|M0)               r121.0<1>:d   r36.0<1;1,0>:uw                 
L1792:
(W)     add (1|M0)               r119.6<1>:d   r119.4<0;1,0>:d   r120.1<0;1,0>:d  {I@5}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r119.6<0;1,0>:ud  r119.0<0;1,0>:ud {I@1}
(W&f1.1) sel (1|M0)              r119.5<1>:d   r119.6<0;1,0>:d   r119.4<0;1,0>:d 
(W)     shl (2|M0)               r3.0<1>:d     r119.4<1;1,0>:d   5:w               {Compacted,I@1}
        sync.nop                             null                             {Compacted,$2.src}
        or (8|M0)                r4.0<1>:d     r3.0<0;1,0>:d     r121.0<1;1,0>:d  {Compacted,I@1}
        or (8|M0)                r9.0<1>:d     r3.1<0;1,0>:d     r121.0<1;1,0>:d  {Compacted,$4.src}
        shl (8|M0)               r5.0<1>:d     r4.0<1;1,0>:d     4:w               {Compacted,I@2}
        sync.nop                             null                             {Compacted,$8.src}
        shl (8|M0)               r16.0<1>:d    r9.0<1;1,0>:d     4:w               {Compacted,I@2}
        sync.nop                             null                             {Compacted,$3.src}
        addc (8|M0)              r7.0<1>:ud    r5.0<1;1,0>:ud    r119.2<0;1,0>:ud {AccWrEn,Compacted,A@1}
        shr (8|M0)               r6.0<1>:ud    r4.0<1;1,0>:ud    28:w              
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$9.src}
        addc (8|M0)              r18.0<1>:ud   r16.0<1;1,0>:ud   r119.2<0;1,0>:ud {AccWrEn,Compacted,I@4}
        shr (8|M0)               r17.0<1>:ud   r9.0<1;1,0>:ud    28:w              
        sync.nop                             null                             {Compacted,$5.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r6.0<1;0>:ud      r119.7<0>:ud     {I@3}
        mov (8|M0)               r19.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
        sync.nop                             null                             {Compacted,$10.src}
        add3 (8|M0)              r20.1<2>:ud   r19.0<1;0>:ud     r17.0<1;0>:ud     r119.7<0>:ud     {I@2}
        send.ugm (8|M0)          r12      r10     null:0  0x0            0x04403580           {A@2,$2} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r20.0<2>:d    r18.0<1;1,0>:d                  
        add (8|M0)               r5.0<1>:d     r4.0<1;1,0>:d     8:w               {Compacted}
        send.ugm (8|M0)          r22      r20     null:0  0x0            0x04403580           {A@2,$4} // wr:2+0, rd:4; load.ugm.d32x4.a64
        sync.nop                             null                             {Compacted,$13.src}
        shl (8|M0)               r26.0<1>:d    r5.0<1;1,0>:d     4:w               {Compacted,I@1}
        add (8|M0)               r7.0<1>:d     r9.0<1;1,0>:d     8:w               {Compacted}
        addc (8|M0)              r6.0<1>:ud    r26.0<1;1,0>:ud   r119.2<0;1,0>:ud {AccWrEn,Compacted,I@2}
        shr (8|M0)               r5.0<1>:ud    r5.0<1;1,0>:ud    28:w              
        mov (8|M0)               r3.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        shl (8|M0)               r8.0<1>:d     r7.0<1;1,0>:d     4:w               {Compacted,I@4}
        sync.nop                             null                             {Compacted,$2.src}
        add3 (8|M0)              r10.1<2>:ud   r3.0<1;0>:ud      r5.0<1;0>:ud      r119.7<0>:ud     {I@2}
        mov (8|M0)               r10.0<2>:d    r6.0<1;1,0>:d                   
        addc (8|M0)              r16.0<1>:ud   r8.0<1;1,0>:ud    r119.2<0;1,0>:ud {AccWrEn,Compacted,I@3}
        send.ugm (8|M0)          r27      r10     null:0  0x0            0x04403580           {A@2,$3} // wr:2+0, rd:4; load.ugm.d32x4.a64
        shr (8|M0)               r7.0<1>:ud    r7.0<1;1,0>:ud    28:w              
        mov (8|M0)               r17.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M0)               r20.0<1>:d    r4.0<1;1,0>:d     16:w               {Compacted,$4.src}
        add3 (8|M0)              r18.1<2>:ud   r17.0<1;0>:ud     r7.0<1;0>:ud      r119.7<0>:ud     {I@2}
        mov (8|M0)               r18.0<2>:d    r16.0<1;1,0>:d                  
        add (8|M0)               r6.0<1>:d     r9.0<1;1,0>:d     16:w               {Compacted}
        send.ugm (8|M0)          r31      r18     null:0  0x0            0x04403580           {A@2,$5} // wr:2+0, rd:4; load.ugm.d32x4.a64
        shl (8|M0)               r21.0<1>:d    r20.0<1;1,0>:d    4:w               {Compacted}
        shl (8|M0)               r8.0<1>:d     r6.0<1;1,0>:d     4:w               {Compacted,I@2}
        addc (8|M0)              r3.0<1>:ud    r21.0<1;1,0>:ud   r119.2<0;1,0>:ud {AccWrEn,Compacted,I@2}
        shr (8|M0)               r6.0<1>:ud    r6.0<1;1,0>:ud    28:w              
        mov (8|M0)               r5.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r7.0<1>:ud    r8.0<1;1,0>:ud    r119.2<0;1,0>:ud {AccWrEn,Compacted,I@4}
        shr (8|M0)               r20.0<1>:ud   r20.0<1;1,0>:ud   28:w              
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$3.src}
        add3 (8|M0)              r10.1<2>:ud   r5.0<1;0>:ud      r20.0<1;0>:ud     r119.7<0>:ud     {I@2}
        sync.nop                             null                             {Compacted,$5.src}
        add3 (8|M0)              r18.1<2>:ud   r16.0<1;0>:ud     r6.0<1;0>:ud      r119.7<0>:ud     {I@2}
        mov (8|M0)               r18.0<2>:d    r7.0<1;1,0>:d                   
        mov (8|M0)               r10.0<2>:d    r3.0<1;1,0>:d                   
        send.ugm (8|M0)          r39      r18     null:0  0x0            0x04403580           {A@2,$6} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r35      r10     null:0  0x0            0x04403580           {A@1,$7} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r17.0<1>:d    r4.0<1;1,0>:d     24:w               {Compacted}
        add (8|M0)               r8.0<1>:d     r9.0<1;1,0>:d     24:w               {Compacted}
        shl (8|M0)               r21.0<1>:d    r17.0<1;1,0>:d    4:w               {Compacted,I@2}
        shl (8|M0)               r20.0<1>:d    r8.0<1;1,0>:d     4:w               {Compacted,I@2}
        addc (8|M0)              r3.0<1>:ud    r21.0<1;1,0>:ud   r119.2<0;1,0>:ud {AccWrEn,Compacted,I@2}
        shr (8|M0)               r17.0<1>:ud   r17.0<1;1,0>:ud   28:w              
        mov (8|M0)               r5.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r6.0<1>:ud    r20.0<1;1,0>:ud   r119.2<0;1,0>:ud {AccWrEn,Compacted,I@4}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    28:w              
        sync.nop                             null                             {Compacted,$7.src}
        add3 (8|M0)              r10.1<2>:ud   r5.0<1;0>:ud      r17.0<1;0>:ud     r119.7<0>:ud     {I@3}
        mov (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r10.0<2>:d    r3.0<1;1,0>:d                   
        sync.nop                             null                             {Compacted,$6.src}
        add3 (8|M0)              r18.1<2>:ud   r4.0<1;0>:ud      r8.0<1;0>:ud      r119.7<0>:ud     {I@2}
        send.ugm (8|M0)          r43      r10     null:0  0x0            0x04403580           {A@2,$8} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r18.0<2>:d    r6.0<1;1,0>:d                   
        mul (8|M0)               acc0.0<1>:f   r15.0<1;1,0>:f    r117.0<1;1,0>:f  {Compacted,$2.dst}
        send.ugm (8|M0)          r47      r18     null:0  0x0            0x04403580           {A@1,$9} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mul (8|M0)               acc1.0<1>:f   r15.0<1;1,0>:f    r101.0<1;1,0>:f  {Compacted,$6.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r116.0<1;0>:f     r14.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r25.0<1;1,0>:f    r117.0<1;1,0>:f  {Compacted,$4.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r100.0<1;0>:f     r14.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r115.0<1;0>:f     r13.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r116.0<1;0>:f     r24.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r99.0<1;0>:f      r13.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r114.0<1;0>:f     r12.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r115.0<1;0>:f     r23.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r98.0<1;0>:f      r12.0<1>:f      
        mul (8|M0)               acc3.0<1>:f   r25.0<1;1,0>:f    r101.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r8.0<1>:f     r25.0<1;1,0>:f    r85.0<1;1,0>:f   {Compacted,$10.dst}
        add (8|M0)               r9.0<1>:f     acc0.0<1;1,0>:f   0.0:f               {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r114.0<1;0>:f     r22.0<1>:f      
        add (8|M0)               r16.0<1>:f    acc1.0<1;1,0>:f   0.0:f               {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r100.0<1;0>:f     r24.0<1>:f      
        mul (8|M0)               acc1.0<1>:f   r15.0<1;1,0>:f    r85.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   r8.0<1;0>:f       r84.0<1;0>:f      r24.0<1>:f       {Compacted,F@6}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r99.0<1;0>:f      r23.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r84.0<1;0>:f      r14.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r83.0<1;0>:f      r23.0<1>:f      
        add (8|M0)               r21.0<1>:f    acc2.0<1;1,0>:f   0.0:f               {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r98.0<1;0>:f      r22.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r83.0<1;0>:f      r13.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r82.0<1;0>:f      r22.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r15.0<1;1,0>:f    r69.0<1;1,0>:f   {Compacted,$14.dst}
        mul (8|M0)               r26.0<1>:f    r30.0<1;1,0>:f    r113.0<1;1,0>:f  {Compacted,$3.dst}
        add (8|M0)               r11.0<1>:f    acc3.0<1;1,0>:f   0.0:f               {Compacted,$8.src}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r82.0<1;0>:f      r12.0<1>:f      
        add (8|M0)               r3.0<1>:f     acc0.0<1;1,0>:f   0.0:f               {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r68.0<1;0>:f      r14.0<1>:f      
        mul (8|M0)               acc0.0<1>:f   r25.0<1;1,0>:f    r69.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc3.0<1>:f   r26.0<1;0>:f      r112.0<1;0>:f     r29.0<1>:f       {Compacted,F@6}
        add (8|M0)               r6.0<1>:f     acc1.0<1;1,0>:f   0.0:f               {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r67.0<1;0>:f      r13.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r68.0<1;0>:f      r24.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r111.0<1;0>:f     r28.0<1>:f      
        mad (8|M0)               r17.0<1>:f    acc2.0<1;0>:f     r66.0<1;0>:f      r12.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r67.0<1;0>:f      r23.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r110.0<1;0>:f     r27.0<1>:f      
        mul (8|M0)               acc1.0<1>:f   r34.0<1;1,0>:f    r113.0<1;1,0>:f  {Compacted,$5.dst}
        mul (8|M0)               acc2.0<1>:f   r34.0<1;1,0>:f    r97.0<1;1,0>:f   {Compacted,$7.dst}
        add (8|M0)               r10.0<1>:f    r9.0<1;1,0>:f     acc3.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r112.0<1;0>:f     r33.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r96.0<1;0>:f      r33.0<1>:f      
        sync.nop                             null                             {Compacted,$9.src}
        add (8|M0)               r19.0<1>:f    r17.0<1;1,0>:f    0.0:f               {Compacted,F@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r66.0<1;0>:f      r22.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r111.0<1;0>:f     r32.0<1>:f      
        mul (8|M0)               acc3.0<1>:f   r30.0<1;1,0>:f    r97.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r95.0<1;0>:f      r32.0<1>:f      
        add (8|M0)               r7.0<1>:f     acc0.0<1;1,0>:f   0.0:f               {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r110.0<1;0>:f     r31.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r96.0<1;0>:f      r29.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r94.0<1;0>:f      r31.0<1>:f      
        mul (8|M0)               acc0.0<1>:f   r30.0<1;1,0>:f    r81.0<1;1,0>:f   {Compacted,$11.dst}
        mul (8|M0)               r18.0<1>:f    r30.0<1;1,0>:f    r65.0<1;1,0>:f   {Compacted,$15.dst}
        add (8|M0)               r4.0<1>:f     r21.0<1;1,0>:f    acc1.0<1;1,0>:f 
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r95.0<1;0>:f      r28.0<1>:f      
        add (8|M0)               r13.0<1>:f    r11.0<1;1,0>:f    acc2.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r80.0<1;0>:f      r29.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   r18.0<1;0>:f      r64.0<1;0>:f      r29.0<1>:f       {Compacted,F@5}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r94.0<1;0>:f      r27.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r79.0<1;0>:f      r28.0<1>:f      
        mul (8|M0)               acc1.0<1>:f   r34.0<1;1,0>:f    r81.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r63.0<1;0>:f      r28.0<1>:f      
        add (8|M0)               r5.0<1>:f     r16.0<1;1,0>:f    acc3.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r78.0<1;0>:f      r27.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r80.0<1;0>:f      r33.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r62.0<1;0>:f      r27.0<1>:f      
        mul (8|M0)               acc3.0<1>:f   r34.0<1;1,0>:f    r65.0<1;1,0>:f   {Compacted}
        sync.nop                             null                             {Compacted,$6.dst}
        mul (8|M0)               r12.0<1>:f    r42.0<1;1,0>:f    r109.0<1;1,0>:f  {Compacted,$4.dst}
        add (8|M0)               r8.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r79.0<1;0>:f      r32.0<1>:f      
        add (8|M0)               r15.0<1>:f    r19.0<1;1,0>:f    acc2.0<1;1,0>:f 
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r64.0<1;0>:f      r33.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   r12.0<1;0>:f      r108.0<1;0>:f     r41.0<1>:f       {Compacted,F@5}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r78.0<1;0>:f      r31.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r63.0<1;0>:f      r32.0<1>:f      
        mul (8|M0)               acc0.0<1>:f   r38.0<1;1,0>:f    r109.0<1;1,0>:f  {Compacted,$7.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r107.0<1;0>:f     r40.0<1>:f      
        add (8|M0)               r9.0<1>:f     r3.0<1;1,0>:f     acc1.0<1;1,0>:f 
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r62.0<1;0>:f      r31.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r108.0<1;0>:f     r37.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r106.0<1;0>:f     r39.0<1>:f      
        mul (8|M0)               acc1.0<1>:f   r38.0<1;1,0>:f    r93.0<1;1,0>:f   {Compacted,$8.dst}
        mul (8|M0)               r19.0<1>:f    r38.0<1;1,0>:f    r77.0<1;1,0>:f   {Compacted,$12.dst}
        add (8|M0)               r16.0<1>:f    r7.0<1;1,0>:f     acc3.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r107.0<1;0>:f     r36.0<1>:f      
        add (8|M0)               r6.0<1>:f     r4.0<1;1,0>:f     acc2.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r92.0<1;0>:f      r37.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   r19.0<1;0>:f      r76.0<1;0>:f      r37.0<1>:f       {Compacted,F@5}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r106.0<1;0>:f     r35.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r91.0<1;0>:f      r36.0<1>:f      
        mul (8|M0)               acc3.0<1>:f   r42.0<1;1,0>:f    r93.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r75.0<1;0>:f      r36.0<1>:f      
        add (8|M0)               r11.0<1>:f    r10.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r90.0<1;0>:f      r35.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r92.0<1;0>:f      r41.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r74.0<1;0>:f      r35.0<1>:f      
        mul (8|M0)               acc0.0<1>:f   r42.0<1;1,0>:f    r77.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r21.0<1>:f    r42.0<1;1,0>:f    r61.0<1;1,0>:f   {Compacted,$0.dst}
        add (8|M0)               r3.0<1>:f     r5.0<1;1,0>:f     acc1.0<1;1,0>:f 
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r91.0<1;0>:f      r40.0<1>:f      
        add (8|M0)               r7.0<1>:f     r8.0<1;1,0>:f     acc2.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r76.0<1;0>:f      r41.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   r21.0<1;0>:f      r60.0<1;0>:f      r41.0<1>:f       {Compacted,F@5}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r90.0<1;0>:f      r39.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r75.0<1;0>:f      r40.0<1>:f      
        mul (8|M0)               acc1.0<1>:f   r38.0<1;1,0>:f    r61.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r59.0<1;0>:f      r40.0<1>:f      
        add (8|M0)               r14.0<1>:f    r13.0<1;1,0>:f    acc3.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r74.0<1;0>:f      r39.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r60.0<1;0>:f      r37.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r58.0<1;0>:f      r39.0<1>:f      
        sync.nop                             null                             {Compacted,$8.dst}
        mul (8|M0)               acc3.0<1>:f   r46.0<1;1,0>:f    r105.0<1;1,0>:f  {Compacted,$5.dst}
        mul (8|M0)               r21.0<1>:f    r46.0<1;1,0>:f    r89.0<1;1,0>:f   {Compacted,$9.dst}
        add (8|M0)               r10.0<1>:f    r9.0<1;1,0>:f     acc0.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r59.0<1;0>:f      r36.0<1>:f      
        add (8|M0)               r5.0<1>:f     r16.0<1;1,0>:f    acc2.0<1;1,0>:f 
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r104.0<1;0>:f     r45.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r50.0<1;1,0>:f    r105.0<1;1,0>:f  {Compacted,$9.dst}
        mul (8|M0)               acc0.0<1>:f   r50.0<1;1,0>:f    r89.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r24.0<1>:f    r46.0<1;1,0>:f    r73.0<1;1,0>:f   {Compacted,$13.dst}
        mul (8|M0)               r25.0<1>:f    r50.0<1;1,0>:f    r73.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r8.0<1>:f     r21.0<1;0>:f      r88.0<1;0>:f      r45.0<1>:f       {Compacted,F@7}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r58.0<1;0>:f      r35.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r103.0<1;0>:f     r44.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r88.0<1;0>:f      r49.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r104.0<1;0>:f     r49.0<1>:f      
        mul (8|M0)               r26.0<1>:f    r46.0<1;1,0>:f    r57.0<1;1,0>:f   {Compacted,$1.dst}
        mul (8|M0)               r27.0<1>:f    r50.0<1;1,0>:f    r57.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r21.0<1>:f    r25.0<1;0>:f      r72.0<1;0>:f      r49.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r17.0<1>:f    r8.0<1;0>:f       r87.0<1;0>:f      r44.0<1>:f       {Compacted,F@7}
        add (8|M0)               r4.0<1>:f     r15.0<1;1,0>:f    acc1.0<1;1,0>:f 
        mad (8|M0)               r18.0<1>:f    acc3.0<1;0>:f     r102.0<1;0>:f     r43.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r87.0<1;0>:f      r48.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   r24.0<1;0>:f      r72.0<1;0>:f      r45.0<1>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r103.0<1;0>:f     r48.0<1>:f      
(W)     mov (8|M0)               r28.0<1>:ud   0x0:ud                             
        mad (8|M0)               acc3.0<1>:f   r26.0<1;0>:f      r56.0<1;0>:f      r45.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r8.0<1>:f     r21.0<1;0>:f      r71.0<1;0>:f      r48.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r16.0<1>:f    r17.0<1;0>:f      r86.0<1;0>:f      r43.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r23.0<1>:f    acc0.0<1;0>:f     r86.0<1;0>:f      r47.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   r27.0<1;0>:f      r56.0<1;0>:f      r49.0<1>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r71.0<1;0>:f      r44.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r102.0<1;0>:f     r47.0<1>:f      
        add (8|M0)               r28.0<1>:f    r11.0<1;1,0>:f    r18.0<1;1,0>:f   {Compacted,A@1}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r55.0<1;0>:f      r44.0<1>:f      
        mad (8|M0)               r17.0<1>:f    r8.0<1;0>:f       r70.0<1;0>:f      r47.0<1>:f       {Compacted,F@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r55.0<1;0>:f      r48.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r70.0<1;0>:f      r43.0<1>:f      
(W)     mov (8|M0)               r11.0<1>:ud   0x0:ud                              {F@5}
(W)     mov (4|M0)               r21.0<1>:ud   r28.4<1;1,0>:ud                 
(W)     mov (8|M0)               r20.0<1>:ud   0x0:ud                             
        add (8|M0)               r11.0<1>:f    r3.0<1;1,0>:f     r16.0<1;1,0>:f   {Compacted,I@3}
        add (8|M0)               r20.0<1>:f    r6.0<1;1,0>:f     acc2.0<1;1,0>:f  {I@1}
(W)     mov (8|M0)               r6.0<1>:ud    0x0:ud                              {F@1}
        add (8|M0)               r6.0<1>:f     r14.0<1;1,0>:f    r23.0<1;1,0>:f   {Compacted,I@1}
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     r54.0<1;0>:f      r43.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r54.0<1;0>:f      r47.0<1>:f      
(W)     add (4|M0)               r8.0<1>:f     r28.0<1;1,0>:f    r21.0<1;1,0>:f  
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
(W)     mov (4|M0)               r18.0<1>:ud   r11.4<1;1,0>:ud                 
(W)     mov (8|M0)               r14.0<1>:ud   0x0:ud                              {F@4}
(W)     mov (4|M0)               r22.0<1>:ud   r20.4<1;1,0>:ud                 
(W)     mov (4|M0)               r19.0<1>:ud   r6.4<1;1,0>:ud                  
        add (8|M0)               r3.0<1>:f     r7.0<1;1,0>:f     acc1.0<1;1,0>:f  {I@5}
        add (8|M0)               r14.0<1>:f    r10.0<1;1,0>:f    r17.0<1;1,0>:f   {Compacted,I@3}
(W)     add (1|M0)               r2.5<1>:f     r8.0<0;1,0>:f     r8.2<0;1,0>:f    {F@3}
(W)     add (1|M0)               r2.6<1>:f     r8.1<0;1,0>:f     r8.3<0;1,0>:f   
(W)     add (4|M0)               r24.0<1>:f    r20.0<1;1,0>:f    r22.0<1;1,0>:f   {I@2}
(W)     mov (8|M0)               r7.0<1>:ud    0x0:ud                              {F@5}
(W)     mov (8|M0)               r10.0<1>:ud   0x0:ud                              {F@4}
(W)     add (4|M0)               r8.0<1>:f     r11.0<1;1,0>:f    r18.0<1;1,0>:f  
(W)     add (4|M0)               r20.0<1>:f    r6.0<1;1,0>:f     r19.0<1;1,0>:f   {I@3}
        add (8|M0)               r7.0<1>:f     r4.0<1;1,0>:f     acc2.0<1;1,0>:f  {I@2}
        add (8|M0)               r10.0<1>:f    r5.0<1;1,0>:f     acc0.0<1;1,0>:f  {I@1}
(W)     mov (4|M0)               r11.0<1>:ud   r3.4<1;1,0>:ud                   {F@4}
(W)     mov (4|M0)               r6.0<1>:ud    r14.4<1;1,0>:ud                  {F@3}
(W)     add (1|M0)               r21.1<1>:f    r2.5<0;1,0>:f     r2.6<0;1,0>:f   
(W)     add (1|M0)               r12.0<1>:f    r24.0<0;1,0>:f    r24.2<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r12.1<1>:f    r24.1<0;1,0>:f    r24.3<0;1,0>:f  
(W)     add (1|M0)               r2.5<1>:f     r8.0<0;1,0>:f     r8.2<0;1,0>:f   
(W)     add (1|M0)               r2.6<1>:f     r8.1<0;1,0>:f     r8.3<0;1,0>:f   
(W)     add (4|M0)               r16.0<1>:f    r14.0<1;1,0>:f    r6.0<1;1,0>:f    {I@1}
(W)     add (4|M0)               r8.0<1>:f     r3.0<1;1,0>:f     r11.0<1;1,0>:f  
(W)     mov (4|M0)               r6.0<1>:ud    r10.4<1;1,0>:ud                  {A@2}
(W)     mov (4|M0)               r3.0<1>:ud    r7.4<1;1,0>:ud                   {F@1}
(W)     add (1|M0)               r21.0<1>:f    r12.0<0;1,0>:f    r12.1<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r120.7<1>:f   r2.5<0;1,0>:f     r2.6<0;1,0>:f   
(W)     add (4|M0)               r11.0<1>:f    r10.0<1;1,0>:f    r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r12.0<1>:f    r20.0<0;1,0>:f    r20.2<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r12.1<1>:f    r20.1<0;1,0>:f    r20.3<0;1,0>:f  
(W)     add (1|M0)               r2.5<1>:f     r8.0<0;1,0>:f     r8.2<0;1,0>:f   
(W)     add (1|M0)               r2.6<1>:f     r8.1<0;1,0>:f     r8.3<0;1,0>:f   
(W)     add (4|M0)               r8.0<1>:f     r7.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r11.4<1>:f    r11.0<0;1,0>:f    r11.2<0;1,0>:f   {F@6}
(W)     add (1|M0)               r11.5<1>:f    r11.1<0;1,0>:f    r11.3<0;1,0>:f  
(W)     add (1|M0)               r120.6<1>:f   r12.0<0;1,0>:f    r12.1<0;1,0>:f   {F@6}
(W)     add (1|M0)               r120.5<1>:f   r2.5<0;1,0>:f     r2.6<0;1,0>:f    {F@5}
(W)     add (1|M0)               r12.0<1>:f    r16.0<0;1,0>:f    r16.2<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r12.1<1>:f    r16.1<0;1,0>:f    r16.3<0;1,0>:f  
(W)     add (1|M0)               r2.5<1>:f     r8.0<0;1,0>:f     r8.2<0;1,0>:f    {F@7}
(W)     add (1|M0)               r2.6<1>:f     r8.1<0;1,0>:f     r8.3<0;1,0>:f   
(W)     add (1|M0)               r120.2<1>:f   r11.4<0;1,0>:f    r11.5<0;1,0>:f   {F@7}
(W)     add (1|M0)               r120.4<1>:f   r12.0<0;1,0>:f    r12.1<0;1,0>:f   {F@4}
(W)     add (1|M0)               r120.3<1>:f   r2.5<0;1,0>:f     r2.6<0;1,0>:f    {F@3}
(~f0.1) goto (8|M0)                          L5992                  L5992                
L5576:
(W)     sel (1|M0)    (ge)f0.0   r2.5<1>:f     r21.1<0;1,0>:f    0.0:f              
(W)     sel (1|M0)    (ge)f0.0   r3.1<1>:f     r120.7<0;1,0>:f   0.0:f              
(W)     shl (1|M0)               r6.1<1>:d     r119.4<0;1,0>:d   2:w              
(W)     add (1|M0)               r3.0<1>:f     r2.5<0;1,0>:f     0.0:f               {Compacted,F@2}
(W)     sel (1|M0)    (ge)f0.0   r4.1<1>:f     r120.5<0;1,0>:f   0.0:f              
(W)     addc (1|M0)              r7.0<1>:ud    r120.0<0;1,0>:ud  r6.1<0;1,0>:ud   {AccWrEn,I@1}
(W)     add (1|M0)               r4.0<1>:f     r3.0<0;1,0>:f     r3.1<0;1,0>:f    {Compacted,F@2}
(W)     sel (1|M0)    (ge)f0.0   r5.1<1>:f     r120.3<0;1,0>:f   0.0:f              
(W)     shr (1|M0)               r6.2<1>:ud    r119.4<0;1,0>:ud  30:w              
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r5.0<1>:f     r4.0<0;1,0>:f     r4.1<0;1,0>:f    {Compacted,F@2}
(W)     mov (1|M0)               r10.0<2>:d    r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r10.1<2>:ud   r8.0<0;0>:ud      r119.1<0;0>:ud    r6.2<0>:ud       {I@2}
(W)     add (1|M0)               r6.0<1>:f     r5.0<0;1,0>:f     r5.1<0;1,0>:f    {Compacted,F@1}
(W)     send.ugm (1|M0)          null     r10     r6:1    0x0            0x02008584           {A@1,$2} // wr:1+1, rd:0; store.ugm.d32x1t.a64
(~f1.1) goto (8|M0)                          L5992                  L5992                
L5792:
(W)     sel (1|M0)    (ge)f0.0   r2.5<1>:f     r21.0<0;1,0>:f    0.0:f              
(W)     sel (1|M0)    (ge)f0.0   r3.1<1>:f     r120.6<0;1,0>:f   0.0:f              
(W)     shl (1|M0)               r6.1<1>:d     r119.6<0;1,0>:d   2:w               {$2.src}
(W)     add (1|M0)               r3.0<1>:f     r2.5<0;1,0>:f     0.0:f               {Compacted,F@2}
(W)     sel (1|M0)    (ge)f0.0   r4.1<1>:f     r120.4<0;1,0>:f   0.0:f              
(W)     addc (1|M0)              r7.0<1>:ud    r120.0<0;1,0>:ud  r6.1<0;1,0>:ud   {AccWrEn,I@1}
(W)     add (1|M0)               r4.0<1>:f     r3.0<0;1,0>:f     r3.1<0;1,0>:f    {Compacted,F@2}
(W)     sel (1|M0)    (ge)f0.0   r5.1<1>:f     r120.2<0;1,0>:f   0.0:f              
(W)     shr (1|M0)               r6.2<1>:ud    r119.6<0;1,0>:ud  30:w              
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r5.0<1>:f     r4.0<0;1,0>:f     r4.1<0;1,0>:f    {Compacted,F@2}
(W)     mov (1|M0)               r10.0<2>:d    r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r10.1<2>:ud   r8.0<0;0>:ud      r119.1<0;0>:ud    r6.2<0>:ud       {I@2}
(W)     add (1|M0)               r6.0<1>:f     r5.0<0;1,0>:f     r5.1<0;1,0>:f    {Compacted,F@1}
(W)     send.ugm (1|M0)          null     r10     r6:1    0x0            0x02008584           {A@1,$3} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L5992:
        join (8|M0)                          L6056                                
L6008:
(W)     add (1|M0)               r119.4<1>:d   r119.4<0;1,0>:d   r119.3<0;1,0>:d 
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r119.4<0;1,0>:ud  r119.0<0;1,0>:ud {I@1}
(f0.0)  goto.b (8|M0)                        L6056                  L1792                
L6056:
        join (8|M0)                          L6072                                
L6072:
(W)     mov (8|M0)               r127.0<1>:f   r118.0<1;1,0>:f                  {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L6096:
(W)     mov (16|M0)              null<1>:ud    0x1BC6E169:ud                             
(W)     mov (16|M0)              null<1>:ud    0x40F0B1FD:ud                             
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
        illegal                
