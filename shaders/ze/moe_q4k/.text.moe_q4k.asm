L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r61.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     mov (16|M0)              a0.0<1>:uw    0x0:uw                              {A@1}
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     shl (1|M0)               r2.3<1>:d     r61.1<0;1,0>:d    7:w               {A@1}
(W)     shl (1|M0)               r3.0<1>:d     r61.8<0;1,0>:ub   3:w              
(W)     add (1|M0)               r80.0<1>:d    r2.3<0;1,0>:d     r3.0<0;1,0>:d    {Compacted,I@1}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r80.0<0;1,0>:ud   r2.1<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L6704                  L6704                
L200:
(W)     mov (1|M0)               r80.1<1>:d    r61.6<0;1,0>:d                  
(W)     shr (1|M0)               r80.2<1>:ud   r2.0<0;1,0>:ud    8:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r80.1<0;1,0>:ud   r2.4<0;1,0>:uw   {I@2}
(W)     shl (1|M0)               r5.0<1>:d     r80.1<0;1,0>:d    2:w               {Compacted}
(W)     mach (1|M0)              r4.0<1>:ud    r80.1<0;1,0>:ud   r2.2<0;1,0>:ud   {AccWrEn}
(W)     shr (1|M0)               r6.0<1>:ud    r80.1<0;1,0>:ud   30:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r7.0<1>:ud    r5.0<0;1,0>:ud    r1.4<0;1,0>:ud   {AccWrEn,I@4}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r80.2<0;1,0>:d    0:w              
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r10.0<2>:f    r7.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r10.1<2>:ud   r8.0<0;0>:ud      r6.0<0;0>:ud      r1.5<0>:ud       {I@1}
(W)     mov (8|M0)               r81.0<1>:w    0x76543210:v                              
(W)     send.ugm (1|M0)          r11      r10     null:0  0x0            0x02108580           {A@1,$1} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mov (1|M0)               r80.5<1>:d    r1.0<0;1,0>:d                   
(W)     mov (1|M0)               r80.6<1>:d    r1.1<0;1,0>:d                   
(W)     mov (1|M0)               r80.4<1>:d    r4.0<0;1,0>:d                   
(W)     mov (1|M0)               r80.3<1>:ud   r3.0<0;1,0>:ud                  
(W)     mul (1|M0)               acc0.0<1>:ud  r11.0<0;1,0>:ud   r2.2<0;1,0>:uw   {$1.dst}
(W)     mach (1|M0)              r13.0<1>:ud   r11.0<0;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r12.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r14.0<1>:ud   r12.0<0;1,0>:ud   r80.0<0;1,0>:ud  {AccWrEn,I@1}
(W)     mov (1|M0)               r15.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shr (1|M0)               r19.0<1>:ud   r14.0<0;1,0>:ud   3:w               {I@2}
(W)     add (1|M0)               r16.0<1>:ud   r15.0<0;1,0>:ud   r13.0<0;1,0>:ud  {Compacted,I@2}
(W)     shl (1|M0)               r18.0<1>:d    r16.0<0;1,0>:d    29:w               {Compacted,I@1}
(W)     shr (1|M0)               r17.0<1>:ud   r16.0<0;1,0>:ud   3:w              
(W)     or (1|M0)                r20.0<1>:d    r19.0<0;1,0>:d    r18.0<0;1,0>:d   {Compacted,I@2}
(W)     mul (1|M0)               acc0.0<1>:ud  r20.0<0;1,0>:ud   r80.4<0;1,0>:uw  {I@1}
(W)     mach (1|M0)              r22.0<1>:ud   r20.0<0;1,0>:ud   r80.2<0;1,0>:ud  {AccWrEn}
(W)     mov (1|M0)               r21.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r80.2<0;1,0>:ud   r17.0<0;1,0>:uw 
(W)     mach (1|M0)              r23.0<1>:d    r80.2<0;1,0>:ud   r17.0<0;1,0>:d  
(W)     mul (1|M0)               acc0.0<1>:ud  r21.0<0;1,0>:ud   0x480:uw              {I@3}
(W)     mach (1|M0)              r26.0<1>:ud   r21.0<0;1,0>:ud   0x480:ud              {AccWrEn}
(W)     add (1|M0)               r24.0<1>:d    r22.0<0;1,0>:d    r23.0<0;1,0>:d   {Compacted,I@3}
(W)     mov (1|M0)               r25.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               r27.0<1>:d    r24.0<0;1,0>:d    0x480:uw              {I@2}
(W)     addc (1|M0)              r82.0<1>:ud   r25.0<0;1,0>:ud   r1.2<0;1,0>:ud   {AccWrEn,I@2}
(W)     add (1|M0)               r30.0<1>:d    r26.0<0;1,0>:d    r27.0<0;1,0>:d   {Compacted,I@2}
(W)     mov (1|M0)               r31.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r80.7<1>:ud   r31.0<0;0>:ud     r30.0<0;0>:ud     r1.3<0>:ud       {I@1}
(~f0.1) goto (8|M0)                          L800                  L800                
L776:
        mov (8|M0)               r83.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L800                  L6464                
L800:
        join (8|M0)                          L6464                                
L816:
        shl (8|M0)               r3.0<1>:d     r81.0<1;1,0>:uw   4:w              
        shr (8|M0)               r85.0<1>:ud   r81.0<1;1,0>:uw   1:w              
(W)     mov (1|M0)               r81.4<1>:d    0:w                              
        mov (8|M0)               r83.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r81.5<1>:d    r82.0<0;1,0>:d                  
        and (8|M0)               r84.0<1>:d    r3.0<1;1,0>:d     16:w               {Compacted,I@4}
        add (8|M0)               r86.0<1>:d    r85.0<1;1,0>:d    4:w               {Compacted,I@4}
L904:
(W)     mov (1|M0)               r2.4<2>:d     r81.5<0;1,0>:d                   {I@3}
(W)     mov (1|M0)               r2.5<2>:d     r80.7<0;1,0>:d                  
        shl (8|M0)               r4.0<1>:uw    r85.0<2;1,0>:uw   0x2:uw              {Compacted}
(W)     mov (2|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@2}
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
(W)     send.ugm (1|M0)          r87      r3      null:0  0x0            0x0240E580           {A@2,$4} // wr:1+0, rd:4; load.ugm.d32x32t.a64
        add (8|M0)               a0.0<1>:uw    r4.0<1;1,0>:uw    0xAE0:uw              {A@1}
        shl (8|M0)               r8.0<1>:uw    r86.0<2;1,0>:uw   0x2:uw              {Compacted}
(W)     addc (1|M0)              r93.0<1>:ud   r81.5<0;1,0>:ud   0x80:ud              {AccWrEn}
(W)     shl (1|M0)               r13.0<1>:d    r81.4<0;1,0>:d    8:w               {Compacted}
(W)     mov (1|M0)               r12.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r14.0<1>:ud   r80.3<0;1,0>:ud   r13.0<0;1,0>:ud  {AccWrEn,I@2}
(W)     mov (1|M0)               r82.1<1>:d    15:w                              
(W)     mov (1|M0)               r15.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r17.0<1>:d    r14.0<0;1,0>:d    2:w               {Compacted,I@3}
(W)     add (1|M0)               r16.0<1>:ud   r15.0<0;1,0>:ud   r80.4<0;1,0>:ud  {Compacted,I@2}
(W)     shr (1|M0)               r18.0<1>:ud   r14.0<0;1,0>:ud   30:w              
(W)     addc (1|M0)              r94.0<1>:ud   r17.0<0;1,0>:ud   r80.5<0;1,0>:ud  {AccWrEn,I@3}
(W)     shl (1|M0)               r19.0<1>:d    r16.0<0;1,0>:d    2:w               {Compacted,I@3}
(W)     mov (1|M0)               r22.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     or (1|M0)                r20.0<1>:d    r19.0<0;1,0>:d    r18.0<0;1,0>:d   {Compacted,I@2}
(W)     mov (1|M0)               r82.2<1>:d    0:w                              
(W)     add (1|M0)               r81.6<1>:ud   r12.0<0;1,0>:ud   r80.7<0;1,0>:ud 
(W)     add3 (1|M0)              r81.7<1>:ud   r22.0<0;0>:ud     r20.0<0;0>:ud     r80.6<0>:ud      {I@3}
        mov (8|M0)               r5.0<1>:d     r[a0.0]<1,0>:d                   {$4.dst}
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r8.0<1;1,0>:uw    0xAE0:uw              {A@1}
        sync.nop                             null                             {Compacted,$2.src}
        shr (8|M0)               r6.0<1>:ud    r5.0<1;1,0>:ud    r84.0<1;1,0>:d   {I@3}
        mov (8|M0)               r7.0<1>:w     r6.0<2;1,0>:w                    {I@1}
        mov (8|M0)               r9.0<1>:d     r[a0.0]<1,0>:d                   {$3.src}
        shr (8|M0)               r10.0<1>:ud   r9.0<1;1,0>:ud    r84.0<1;1,0>:d   {I@1}
        mov (8|M0)               r91.0<1>:f    r7.0<1;1,0>:hf                  
        mov (8|M0)               r11.0<1>:w    r10.0<2;1,0>:w                   {I@1}
        mov (8|M0)               r92.0<1>:f    r11.0<1;1,0>:hf                  {I@1}
L1376:
(W)     shl (1|M0)               r2.3<1>:d     r82.2<0;1,0>:d    8:w              
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r82.2<0;1,0>:ud   0x2:uw             
(W)     addc (1|M0)              r3.0<1>:ud    r93.0<0;1,0>:ud   r2.3<0;1,0>:ud   {AccWrEn,I@2}
(W)     shl (1|M0)               r82.3<1>:d    r82.2<0;1,0>:d    1:w              
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r5.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@3}
(W)     add (1|M0)               r5.1<2>:ud    r4.0<0;1,0>:ud    r81.6<0;1,0>:ud  {I@1}
(W)     shl (1|M0)               r82.4<1>:d    r82.2<0;1,0>:d    4:w              
(W)     mov (2|M0)               r6.0<1>:f     r5.0<1;1,0>:f                    {Compacted,A@1}
(W)     addc (1|M0)              r7.0<1>:ud    r6.0<0;1,0>:ud    0x80:ud              {AccWrEn,F@1}
(W)     send.ugm (1|M0)          r95      r6      null:0  0x0            0x0240E580           {$2} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     add (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud  r6.1<0;1,0>:ud  
(W)     mov (1|M0)               r9.0<1>:f     r7.0<0;1,0>:f                    {Compacted,I@2}
(W)     mov (1|M0)               r9.1<1>:ud    r8.0<0;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          r99      r9      null:0  0x0            0x0240E580           {A@1,$3} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(f1.1)  goto (8|M0)                          L1776                  L1776                
L1600:
(W)     add (1|M0)               r2.3<1>:d     r82.4<0;1,0>:d    -32:w              
        shr (8|M0)               acc0.0<1>:ud  r88.0<1;1,0>:ud   r2.3<0;1,0>:d    {I@1}
        shr (8|M0)               acc2.0<1>:ud  r89.0<1;1,0>:ud   r2.3<0;1,0>:d   
        shr (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud  2:w              
        shr (8|M0)               acc0.0<1>:ud  r90.0<1;1,0>:ud   r2.3<0;1,0>:d   
        shr (8|M0)               r5.0<1>:ud    acc2.0<1;1,0>:ud  2:w              
        and (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     48:w               {Compacted,I@3}
        and (8|M0)               r5.0<1>:d     r5.0<1;1,0>:d     48:w               {Compacted,I@2}
        bfn.0xF8 (8|M0)          r103.0<1>:ud  acc0.0<1;0>:ud    r82.1<0;0>:ud     r4.0<1>:ud       {I@2} // s0&s1|s2
        shr (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud  4:w              
        bfn.0xF8 (8|M0)          r104.0<1>:ud  acc0.0<1;0>:ud    r82.1<0;0>:ud     r5.0<1>:ud       {I@3} // s0&s1|s2
        goto (8|M0)                          L1776                  L1840                
L1776:
        join (8|M0)                          L1840                                
L1792:
        shr (8|M0)               r3.0<1>:ud    r88.0<1;1,0>:ud   r82.4<0;1,0>:d  
        shr (8|M0)               r4.0<1>:ud    r89.0<1;1,0>:ud   r82.4<0;1,0>:d  
        and (8|M0)               r103.0<1>:d   r3.0<1;1,0>:d     63:w               {Compacted,I@2}
        and (8|M0)               r104.0<1>:d   r4.0<1;1,0>:d     63:w               {Compacted,I@2}
L1840:
        join (8|M0)                          L6328                                
L1856:
(W)     shl (1|M0)               r2.3<1>:d     r82.2<0;1,0>:d    6:w              
        and (8|M0)               r25.0<1>:d    r95.0<1;1,0>:d    252645135:d               {$2.dst}
(W)     shl (1|M0)               r3.0<1>:d     r2.3<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.0<1>:ud    r2.3<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r4.0<1>:ud    r94.0<0;1,0>:ud   r3.0<0;1,0>:ud   {AccWrEn,I@2}
        mov (8|M0)               r26.0<1>:f    r103.0<1;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r8.0<2>:d     r4.0<0;1,0>:d                    {I@2}
(W)     add3 (1|M0)              r7.0<1>:ud    r6.0<0;0>:ud      r81.7<0;0>:ud     r5.0<0>:ud       {I@2}
(W)     addc (1|M0)              r9.0<1>:ud    r4.0<0;1,0>:ud    0x20:ud              {AccWrEn,$3.src}
(W)     mov (1|M0)               r8.1<2>:d     r7.0<0;1,0>:d                    {I@2}
(W)     mov (1|M0)               r13.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     send.ugm (1|M0)          r12      r8      null:0  0x0            0x0210C580           {A@2,$5} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     mov (1|M0)               r14.0<2>:d    r9.0<0;1,0>:d                   
(W)     addc (1|M0)              r15.0<1>:ud   r4.0<0;1,0>:ud    0x40:ud              {AccWrEn}
(W)     add (1|M0)               r14.1<2>:ud   r13.0<0;1,0>:ud   r7.0<0;1,0>:ud   {Compacted,I@3}
(W)     mov (1|M0)               r17.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     send.ugm (1|M0)          r16      r14     null:0  0x0            0x0210C580           {A@2,$6} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     mov (1|M0)               r18.0<2>:d    r15.0<0;1,0>:d                  
(W)     addc (1|M0)              r19.0<1>:ud   r4.0<0;1,0>:ud    0x60:ud              {AccWrEn}
(W)     add (1|M0)               r18.1<2>:ud   r17.0<0;1,0>:ud   r7.0<0;1,0>:ud   {Compacted,I@3}
(W)     mov (1|M0)               r21.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     send.ugm (1|M0)          r20      r18     null:0  0x0            0x0210C580           {A@2,$7} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     mov (1|M0)               r22.0<2>:d    r19.0<0;1,0>:d                  
(W)     add (1|M0)               r22.1<2>:ud   r21.0<0;1,0>:ud   r7.0<0;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r27.0<1>:f    r104.0<1;1,0>:ud                 {Compacted}
(W)     send.ugm (1|M0)          r24      r22     null:0  0x0            0x0210C580           {A@1,$8} // wr:1+0, rd:1; load.ugm.d32x8t.a64
        and (8|M0)               r29.0<1>:d    r96.0<1;1,0>:d    252645135:d              
        mov (8|M0)               r28.0<4>:ub   r25.3<4;1,0>:ub                 
        and (8|M0)               r38.0<1>:d    r97.0<1;1,0>:d    252645135:d              
        mov (8|M0)               r33.0<4>:ub   r25.2<4;1,0>:ub                 
        mul (8|M0)               acc0.0<1>:f   r91.0<1;1,0>:f    r26.0<1;1,0>:f   {Compacted,F@2}
        mul (8|M0)               acc1.0<1>:f   r92.0<1;1,0>:f    -r27.0<1;1,0>:f  {Compacted,F@2}
        mov (8|M0)               r37.0<4>:ub   r29.3<4;1,0>:ub                  {I@4}
        mov (8|M0)               r36.0<1>:f    r28.0<4;1,0>:ub                  {Compacted,I@4}
        and (8|M0)               r46.0<1>:d    r98.0<1;1,0>:d    252645135:d              
        mov (8|M0)               r39.0<4>:ub   r25.1<4;1,0>:ub                 
        mov (8|M0)               r42.0<4>:ub   r29.2<4;1,0>:ub                 
        mov (8|M0)               r45.0<4>:ub   r38.3<4;1,0>:ub                  {I@6}
        mov (8|M0)               r40.0<1>:f    r33.0<4;1,0>:ub                  {Compacted,I@6}
        mov (8|M0)               r44.0<1>:f    r37.0<4;1,0>:ub                  {Compacted,I@5}
        mad (8|M0)               r41.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r36.0<1>:f       {F@3}
        and (8|M0)               r58.0<1>:d    r99.0<1;1,0>:d    252645135:d               {$3.dst}
        mov (8|M0)               r51.0<4>:ub   r29.1<4;1,0>:ub                 
        mov (8|M0)               r54.0<4>:ub   r38.2<4;1,0>:ub                 
        mov (8|M0)               r57.0<4>:ub   r46.3<4;1,0>:ub                  {I@7}
        mov (8|M0)               r48.0<1>:f    r39.0<4;1,0>:ub                  {Compacted,I@7}
        mov (8|M0)               r52.0<1>:f    r42.0<4;1,0>:ub                  {Compacted,I@6}
        mov (8|M0)               r56.0<1>:f    r45.0<4;1,0>:ub                  {Compacted,I@5}
        mad (8|M0)               r50.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r40.0<1>:f       {F@6}
        mad (8|M0)               acc2.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r44.0<1>:f       {F@6}
        and (8|M0)               r78.0<1>:d    r100.0<1;1,0>:d   252645135:d              
        mov (8|M0)               r64.0<1>:f    r25.0<4;1,0>:ub                  {Compacted}
        mov (8|M0)               r71.0<4>:ub   r38.1<4;1,0>:ub                 
        mov (8|M0)               r74.0<4>:ub   r46.2<4;1,0>:ub                 
        mov (8|M0)               r77.0<4>:ub   r58.3<4;1,0>:ub                  {I@7}
        mov (8|M0)               r69.0<1>:f    r51.0<4;1,0>:ub                  {Compacted,I@7}
        mov (8|M0)               r72.0<1>:f    r54.0<4;1,0>:ub                  {Compacted,I@6}
        mov (8|M0)               r76.0<1>:f    r57.0<4;1,0>:ub                  {Compacted,I@5}
        mad (8|M0)               r66.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r48.0<1>:f       {F@7}
        mad (8|M0)               r70.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r52.0<1>:f       {F@7}
        mad (8|M0)               r73.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r56.0<1>:f       {F@7}
        mul (8|M0)               acc3.0<1>:f   r41.0<1;1,0>:f    r12.3<0;1,0>:f   {Compacted,$5.dst}
        mul (8|M0)               r53.0<1>:f    acc2.0<1;1,0>:f   r12.7<0;1,0>:f   {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r50.0<1;0>:f      r12.2<0>:f       {Compacted,F@7}
        and (8|M0)               r35.0<1>:d    r101.0<1;1,0>:d   252645135:d              
        mov (8|M0)               r9.0<1>:f     r29.0<4;1,0>:ub                  {Compacted}
        mov (8|M0)               r23.0<4>:ub   r46.1<4;1,0>:ub                 
        mov (8|M0)               r27.0<4>:ub   r58.2<4;1,0>:ub                 
        mov (8|M0)               r34.0<4>:ub   r78.3<4;1,0>:ub                  {I@7}
        mad (8|M0)               r3.0<1>:f     acc1.0<1;0>:f     acc0.0<1;0>:f     r64.0<1>:f       {F@7}
        mov (8|M0)               r17.0<1>:f    r71.0<4;1,0>:ub                  {Compacted,I@7}
        mov (8|M0)               r25.0<1>:f    r74.0<4;1,0>:ub                  {Compacted,I@6}
        mov (8|M0)               r33.0<1>:f    r77.0<4;1,0>:ub                  {Compacted,I@5}
        mad (8|M0)               r10.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r69.0<1>:f      
        mad (8|M0)               r22.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r72.0<1>:f       {$8.src}
        mad (8|M0)               acc2.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r76.0<1>:f      
        mad (8|M0)               r13.0<1>:f    r53.0<1;0>:f      r70.0<1;0>:f      r12.6<0>:f       {Compacted,F@7}
        mad (8|M0)               r8.0<1>:f     acc3.0<1;0>:f     r66.0<1;0>:f      r12.1<0>:f       {Compacted}
        mul (8|M0)               r73.0<1>:f    r73.0<1;1,0>:f    r16.3<0;1,0>:f   {Compacted,$6.dst}
        mov (8|M0)               r63.0<4>:ub   r58.1<4;1,0>:ub                 
        mov (8|M0)               r45.0<1>:f    r38.0<4;1,0>:ub                  {Compacted}
        mad (8|M0)               r39.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r9.0<1>:f       
        mov (8|M0)               r57.0<1>:f    r23.0<4;1,0>:ub                  {Compacted,I@4}
        mov (8|M0)               r64.0<1>:f    r27.0<4;1,0>:ub                  {Compacted,I@3}
        mad (8|M0)               r54.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r17.0<1>:f      
        mad (8|M0)               r62.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r25.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r33.0<1>:f      
        mov (8|M0)               r69.0<4>:ub   r35.3<4;1,0>:ub                 
        mul (8|M0)               r26.0<1>:f    acc2.0<1;1,0>:f   r16.7<0;1,0>:f   {Compacted}
        and (8|M0)               r70.0<1>:d    r102.0<1;1,0>:d   252645135:d               {F@7}
        mad (8|M0)               acc2.0<1>:f   r13.0<1;0>:f      r10.0<1;0>:f      r12.5<0>:f       {Compacted}
        mov (8|M0)               r66.0<4>:ub   r78.2<4;1,0>:ub                  {F@7}
        mov (8|M0)               r68.0<1>:f    r34.0<4;1,0>:ub                  {Compacted,I@5}
        mad (8|M0)               r36.0<1>:f    r8.0<1;0>:f       r3.0<1;0>:f       r12.0<0>:f       {Compacted}
        mad (8|M0)               r56.0<1>:f    r73.0<1;0>:f      r22.0<1;0>:f      r16.2<0>:f       {Compacted}
        mov (8|M0)               r7.0<4>:ub    r78.1<4;1,0>:ub                 
        mov (8|M0)               r77.0<1>:f    r46.0<4;1,0>:ub                  {Compacted}
        mov (8|M0)               r4.0<1>:f     r63.0<4;1,0>:ub                  {Compacted,I@5}
        mad (8|M0)               r74.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r45.0<1>:f      
        mad (8|M0)               r79.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r57.0<1>:f      
        mad (8|M0)               r6.0<1>:f     acc1.0<1;0>:f     acc0.0<1;0>:f     r64.0<1>:f      
        mul (8|M0)               r65.0<1>:f    acc3.0<1;1,0>:f   r20.3<0;1,0>:f   {Compacted,$7.dst}
        mov (8|M0)               r10.0<4>:ub   r35.2<4;1,0>:ub                  {F@7}
        mov (8|M0)               r13.0<4>:ub   r70.3<4;1,0>:ub                  {I@4}
        mad (8|M0)               r72.0<1>:f    acc2.0<1;0>:f     r39.0<1;0>:f      r12.4<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r26.0<1;0>:f      r62.0<1;0>:f      r16.6<0>:f       {Compacted}
        mov (8|M0)               r8.0<1>:f     r66.0<4;1,0>:ub                  {Compacted,I@4}
        mad (8|M0)               r9.0<1>:f     acc1.0<1;0>:f     acc0.0<1;0>:f     r68.0<1>:f      
        add (8|M0)               r71.0<1>:f    r83.0<1;1,0>:f    r36.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r76.0<1>:f    r56.0<1;0>:f      r54.0<1;0>:f      r16.1<0>:f       {Compacted}
        mov (8|M0)               r12.0<1>:f    r69.0<4;1,0>:ub                  {Compacted}
        mov (8|M0)               r33.0<1>:f    r58.0<4;1,0>:ub                  {Compacted}
        mov (8|M0)               r42.0<4>:ub   r70.2<4;1,0>:ub                 
        mov (8|M0)               r37.0<1>:f    r7.0<4;1,0>:ub                   {Compacted,I@4}
        mad (8|M0)               r22.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r77.0<1>:f      
        mad (8|M0)               r34.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r4.0<1>:f       
        mov (8|M0)               r40.0<1>:f    r10.0<4;1,0>:ub                  {Compacted,I@3}
        mov (8|M0)               r39.0<4>:ub   r35.1<4;1,0>:ub                 
        mov (8|M0)               r44.0<1>:f    r13.0<4;1,0>:ub                  {Compacted,I@3}
        mad (8|M0)               r25.0<1>:f    acc3.0<1;0>:f     r79.0<1;0>:f      r16.5<0>:f       {Compacted}
        mad (8|M0)               r38.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r8.0<1>:f       
        mad (8|M0)               r36.0<1>:f    r65.0<1;0>:f      r6.0<1;0>:f       r20.2<0>:f       {Compacted}
        mul (8|M0)               r9.0<1>:f     r9.0<1;1,0>:f     r20.7<0;1,0>:f   {Compacted}
        add (8|M0)               r14.0<1>:f    r71.0<1;1,0>:f    r72.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r15.0<1>:f    r76.0<1;0>:f      r74.0<1;0>:f      r16.0<0>:f       {Compacted}
        mad (8|M0)               r41.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r12.0<1>:f      
        mov (8|M0)               r53.0<1>:f    r78.0<4;1,0>:ub                  {Compacted}
        mov (8|M0)               r67.0<4>:ub   r70.1<4;1,0>:ub                 
        mad (8|M0)               r47.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r33.0<1>:f      
        mov (8|M0)               r68.0<1>:f    r42.0<4;1,0>:ub                  {Compacted,I@3}
        mad (8|M0)               r58.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r37.0<1>:f      
        mad (8|M0)               r66.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r40.0<1>:f      
        mov (8|M0)               r64.0<1>:f    r39.0<4;1,0>:ub                  {Compacted,I@2}
        mad (8|M0)               r69.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r44.0<1>:f      
        mad (8|M0)               r46.0<1>:f    r25.0<1;0>:f      r22.0<1;0>:f      r16.4<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r36.0<1;0>:f      r34.0<1;0>:f      r20.1<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   r9.0<1;0>:f       r38.0<1;0>:f      r20.6<0>:f       {Compacted}
        add (8|M0)               r45.0<1>:f    r14.0<1;1,0>:f    r15.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r41.0<1>:f    r41.0<1;1,0>:f    r24.3<0;1,0>:f   {Compacted,$8.dst}
        mov (8|M0)               r77.0<1>:f    r35.0<4;1,0>:ub                  {Compacted}
        mad (8|M0)               r74.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r53.0<1>:f      
        mov (8|M0)               r4.0<1>:f     r67.0<4;1,0>:ub                  {Compacted,I@1}
        mad (8|M0)               r10.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r68.0<1>:f      
        mad (8|M0)               r78.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r64.0<1>:f       {F@7}
        mul (8|M0)               r69.0<1>:f    r69.0<1;1,0>:f    r24.7<0;1,0>:f   {Compacted,F@7}
        mad (8|M0)               r72.0<1>:f    acc3.0<1;0>:f     r47.0<1;0>:f      r20.0<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r58.0<1;0>:f      r20.5<0>:f       {Compacted}
        add (8|M0)               acc3.0<1>:f   r45.0<1;1,0>:f    r46.0<1;1,0>:f   {Compacted,F@7}
        mad (8|M0)               r3.0<1>:f     r41.0<1;0>:f      r66.0<1;0>:f      r24.2<0>:f       {Compacted,F@7}
        mov (8|M0)               r17.0<1>:f    r70.0<4;1,0>:ub                  {Compacted}
        mad (8|M0)               r14.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r77.0<1>:f       {F@7}
        mad (8|M0)               r18.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r4.0<1>:f        {F@7}
        mad (8|M0)               r12.0<1>:f    acc2.0<1;0>:f     r74.0<1;0>:f      r20.4<0>:f       {Compacted}
        add (8|M0)               acc3.0<1>:f   acc3.0<1;1,0>:f   r72.0<1;1,0>:f   {Compacted,F@7}
        mad (8|M0)               acc2.0<1>:f   r3.0<1;0>:f       r78.0<1;0>:f      r24.1<0>:f       {Compacted,F@6}
        mad (8|M0)               r20.0<1>:f    r69.0<1;0>:f      r10.0<1;0>:f      r24.6<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r17.0<1>:f       {F@7}
        add (8|M0)               acc1.0<1>:f   acc3.0<1;1,0>:f   r12.0<1;1,0>:f   {Compacted,F@5}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r14.0<1;0>:f      r24.0<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r20.0<1;0>:f      r18.0<1;0>:f      r24.5<0>:f       {Compacted,F@4}
(W)     add (1|M0)               r82.5<1>:d    r82.3<0;1,0>:d    1:w              
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   acc2.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   acc3.0<1;0>:f     acc0.0<1;0>:f     r24.4<0>:f      
(W)     shl (1|M0)               r82.6<1>:d    r82.5<0;1,0>:d    3:w               {I@1}
        add (8|M0)               r105.0<1>:f   acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
(f1.1)  goto (8|M0)                          L4056                  L4056                
L3880:
(W)     add (1|M0)               r2.3<1>:d     r82.6<0;1,0>:d    -32:w               {I@2}
        shr (8|M0)               acc0.0<1>:ud  r88.0<1;1,0>:ud   r2.3<0;1,0>:d    {A@1}
        shr (8|M0)               acc2.0<1>:ud  r89.0<1;1,0>:ud   r2.3<0;1,0>:d   
        shr (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud  2:w              
        shr (8|M0)               acc0.0<1>:ud  r90.0<1;1,0>:ud   r2.3<0;1,0>:d   
        shr (8|M0)               r5.0<1>:ud    acc2.0<1;1,0>:ud  2:w              
        and (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     48:w               {Compacted,I@3}
        and (8|M0)               r5.0<1>:d     r5.0<1;1,0>:d     48:w               {Compacted,I@2}
        bfn.0xF8 (8|M0)          r106.0<1>:ud  acc0.0<1;0>:ud    r82.1<0;0>:ud     r4.0<1>:ud       {I@2} // s0&s1|s2
        shr (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud  4:w              
        bfn.0xF8 (8|M0)          r107.0<1>:ud  acc0.0<1;0>:ud    r82.1<0;0>:ud     r5.0<1>:ud       {I@3} // s0&s1|s2
        goto (8|M0)                          L4056                  L4120                
L4056:
        join (8|M0)                          L4120                                
L4072:
        shr (8|M0)               r3.0<1>:ud    r88.0<1;1,0>:ud   r82.6<0;1,0>:d  
        shr (8|M0)               r4.0<1>:ud    r89.0<1;1,0>:ud   r82.6<0;1,0>:d  
        and (8|M0)               r106.0<1>:d   r3.0<1;1,0>:d     63:w               {Compacted,I@2}
        and (8|M0)               r107.0<1>:d   r4.0<1;1,0>:d     63:w               {Compacted,I@2}
L4120:
        join (8|M0)                          L6328                                
L4136:
(W)     shl (1|M0)               r2.3<1>:d     r82.5<0;1,0>:d    5:w              
        shr (8|M0)               r25.0<1>:ud   r95.0<1;1,0>:ud   4:w              
(W)     shl (1|M0)               r3.0<1>:d     r2.3<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.0<1>:ud    r2.3<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r4.0<1>:ud    r94.0<0;1,0>:ud   r3.0<0;1,0>:ud   {AccWrEn,I@2}
        shr (8|M0)               r26.0<1>:ud   r96.0<1;1,0>:ud   4:w              
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r8.0<2>:d     r4.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.0<1>:ud    r6.0<0;0>:ud      r81.7<0;0>:ud     r5.0<0>:ud       {I@2}
(W)     addc (1|M0)              r9.0<1>:ud    r4.0<0;1,0>:ud    0x20:ud              {AccWrEn}
(W)     mov (1|M0)               r8.1<2>:d     r7.0<0;1,0>:d                    {I@2}
(W)     mov (1|M0)               r13.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     send.ugm (1|M0)          r12      r8      null:0  0x0            0x0210C580           {A@2,$9} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     mov (1|M0)               r14.0<2>:d    r9.0<0;1,0>:d                   
(W)     addc (1|M0)              r15.0<1>:ud   r4.0<0;1,0>:ud    0x40:ud              {AccWrEn}
(W)     add (1|M0)               r14.1<2>:ud   r13.0<0;1,0>:ud   r7.0<0;1,0>:ud   {Compacted,I@3}
(W)     mov (1|M0)               r17.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     send.ugm (1|M0)          r16      r14     null:0  0x0            0x0210C580           {A@2,$10} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     mov (1|M0)               r18.0<2>:d    r15.0<0;1,0>:d                  
(W)     addc (1|M0)              r19.0<1>:ud   r4.0<0;1,0>:ud    0x60:ud              {AccWrEn}
(W)     add (1|M0)               r18.1<2>:ud   r17.0<0;1,0>:ud   r7.0<0;1,0>:ud   {Compacted,I@3}
(W)     mov (1|M0)               r21.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     send.ugm (1|M0)          r20      r18     null:0  0x0            0x0210C580           {A@2,$11} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     mov (1|M0)               r22.0<2>:d    r19.0<0;1,0>:d                  
(W)     add (1|M0)               r22.1<2>:ud   r21.0<0;1,0>:ud   r7.0<0;1,0>:ud   {Compacted,I@2}
        and (8|M0)               r25.0<1>:d    r25.0<1;1,0>:d    252645135:d              
(W)     send.ugm (1|M0)          r24      r22     null:0  0x0            0x0210C580           {A@2,$12} // wr:1+0, rd:1; load.ugm.d32x8t.a64
        mov (8|M0)               r27.0<1>:f    r106.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r28.0<1>:f    r107.0<1;1,0>:ud                 {Compacted}
        shr (8|M0)               r30.0<1>:ud   r97.0<1;1,0>:ud   4:w              
        and (8|M0)               r26.0<1>:d    r26.0<1;1,0>:d    252645135:d              
        mov (8|M0)               r29.0<4>:ub   r25.3<4;1,0>:ub                  {I@3}
        shr (8|M0)               r42.0<1>:ud   r98.0<1;1,0>:ud   4:w              
        mov (8|M0)               r37.0<4>:ub   r25.2<4;1,0>:ub                 
        mul (8|M0)               acc0.0<1>:f   r91.0<1;1,0>:f    r27.0<1;1,0>:f   {Compacted,F@2}
        mul (8|M0)               acc1.0<1>:f   r92.0<1;1,0>:f    -r28.0<1;1,0>:f  {Compacted,F@2}
        and (8|M0)               r30.0<1>:d    r30.0<1;1,0>:d    252645135:d               {I@5}
        mov (8|M0)               r41.0<4>:ub   r26.3<4;1,0>:ub                  {I@5}
        mov (8|M0)               r40.0<1>:f    r29.0<4;1,0>:ub                  {Compacted,I@5}
        shr (8|M0)               r50.0<1>:ud   r99.0<1;1,0>:ud   4:w              
        mov (8|M0)               r43.0<4>:ub   r25.1<4;1,0>:ub                 
        mov (8|M0)               r46.0<4>:ub   r26.2<4;1,0>:ub                 
        and (8|M0)               r42.0<1>:d    r42.0<1;1,0>:d    252645135:d               {I@7}
        mov (8|M0)               r44.0<1>:f    r37.0<4;1,0>:ub                  {Compacted,I@7}
        mov (8|M0)               r49.0<4>:ub   r30.3<4;1,0>:ub                  {I@6}
        mov (8|M0)               r48.0<1>:f    r41.0<4;1,0>:ub                  {Compacted,I@6}
        mad (8|M0)               acc2.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r40.0<1>:f       {F@3}
        shr (8|M0)               r70.0<1>:ud   r100.0<1;1,0>:ud  4:w              
        mov (8|M0)               r55.0<4>:ub   r26.1<4;1,0>:ub                 
        mov (8|M0)               r58.0<4>:ub   r30.2<4;1,0>:ub                 
        and (8|M0)               r50.0<1>:d    r50.0<1;1,0>:d    252645135:d               {I@7}
        mov (8|M0)               r52.0<1>:f    r43.0<4;1,0>:ub                  {Compacted,I@7}
        mov (8|M0)               r56.0<1>:f    r46.0<4;1,0>:ub                  {Compacted,I@7}
        mov (8|M0)               r69.0<4>:ub   r42.3<4;1,0>:ub                  {I@6}
        mad (8|M0)               r54.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r44.0<1>:f       {F@5}
        mov (8|M0)               r68.0<1>:f    r49.0<4;1,0>:ub                  {Compacted,I@6}
        mad (8|M0)               acc3.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r48.0<1>:f       {F@6}
        shr (8|M0)               r10.0<1>:ud   r101.0<1;1,0>:ud  4:w              
        mov (8|M0)               r72.0<1>:f    r25.0<4;1,0>:ub                  {Compacted}
        mov (8|M0)               r3.0<4>:ub    r30.1<4;1,0>:ub                 
        mov (8|M0)               r6.0<4>:ub    r42.2<4;1,0>:ub                 
        and (8|M0)               r70.0<1>:d    r70.0<1;1,0>:d    252645135:d               {I@7}
        mul (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r12.3<0;1,0>:f   {Compacted,$9.dst}
        mov (8|M0)               r77.0<1>:f    r55.0<4;1,0>:ub                  {Compacted,I@7}
        mov (8|M0)               r4.0<1>:f     r58.0<4;1,0>:ub                  {Compacted,I@7}
        mov (8|M0)               r9.0<4>:ub    r50.3<4;1,0>:ub                  {I@6}
        mad (8|M0)               r74.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r52.0<1>:f       {F@7}
        mad (8|M0)               r78.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r56.0<1>:f       {F@7}
        mov (8|M0)               r8.0<1>:f     r69.0<4;1,0>:ub                  {Compacted,I@6}
        mad (8|M0)               r5.0<1>:f     acc1.0<1;0>:f     acc0.0<1;0>:f     r68.0<1>:f       {F@7}
        mul (8|M0)               acc3.0<1>:f   acc3.0<1;1,0>:f   r12.7<0;1,0>:f   {Compacted}
        mad (8|M0)               r76.0<1>:f    acc2.0<1;0>:f     r54.0<1;0>:f      r12.2<0>:f       {Compacted}
        shr (8|M0)               r51.0<1>:ud   r102.0<1;1,0>:ud  4:w              
        mov (8|M0)               r47.0<4>:ub   r50.2<4;1,0>:ub                 
        mov (8|M0)               r44.0<4>:ub   r42.1<4;1,0>:ub                 
        mov (8|M0)               r25.0<1>:f    r26.0<4;1,0>:ub                  {Compacted}
        and (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    252645135:d               {I@7}
        sync.nop                             null                             {Compacted,$11.src}
        mad (8|M0)               r18.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r72.0<1>:f       {F@7}
        mov (8|M0)               r37.0<1>:f    r3.0<4;1,0>:ub                   {Compacted,I@7}
        mov (8|M0)               r49.0<4>:ub   r70.3<4;1,0>:ub                  {I@6}
        mad (8|M0)               r43.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r4.0<1>:f        {F@7}
        mov (8|M0)               r48.0<1>:f    r9.0<4;1,0>:ub                   {Compacted,I@6}
        mad (8|M0)               acc2.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r8.0<1>:f        {F@7}
        sync.nop                             null                             {Compacted,$10.dst}
        mul (8|M0)               r5.0<1>:f     r5.0<1;1,0>:f     r16.3<0;1,0>:f   {Compacted,F@7}
        mad (8|M0)               r28.0<1>:f    acc3.0<1;0>:f     r78.0<1;0>:f      r12.6<0>:f       {Compacted}
        mov (8|M0)               r45.0<1>:f    r6.0<4;1,0>:ub                   {Compacted}
        mad (8|M0)               r21.0<1>:f    r76.0<1;0>:f      r74.0<1;0>:f      r12.1<0>:f       {Compacted,F@7}
        mad (8|M0)               r26.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r77.0<1>:f      
        mov (8|M0)               r75.0<4>:ub   r70.2<4;1,0>:ub                 
        and (8|M0)               r51.0<1>:d    r51.0<1;1,0>:d    252645135:d               {I@6}
        mov (8|M0)               r73.0<1>:f    r47.0<4;1,0>:ub                  {Compacted,I@6}
        mov (8|M0)               r68.0<1>:f    r44.0<4;1,0>:ub                  {Compacted,I@5}
        mad (8|M0)               r54.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r25.0<1>:f      
        mov (8|M0)               r72.0<4>:ub   r50.1<4;1,0>:ub                 
        mad (8|M0)               r58.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r37.0<1>:f      
        mul (8|M0)               r46.0<1>:f    acc2.0<1;1,0>:f   r16.7<0;1,0>:f   {Compacted}
        mov (8|M0)               r57.0<1>:f    r30.0<4;1,0>:ub                  {Compacted}
        mad (8|M0)               acc2.0<1>:f   r5.0<1;0>:f       r43.0<1;0>:f      r16.2<0>:f       {Compacted,F@7}
        mad (8|M0)               acc3.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r45.0<1>:f       {F@7}
        mad (8|M0)               r74.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r48.0<1>:f      
        mov (8|M0)               r76.0<1>:f    r49.0<4;1,0>:ub                  {Compacted,I@4}
        mad (8|M0)               r52.0<1>:f    r21.0<1;0>:f      r18.0<1;0>:f      r12.0<0>:f       {Compacted}
        mov (8|M0)               r77.0<4>:ub   r10.3<4;1,0>:ub                 
        mad (8|M0)               r56.0<1>:f    r28.0<1;0>:f      r26.0<1;0>:f      r12.5<0>:f       {Compacted}
        mov (8|M0)               r27.0<4>:ub   r70.1<4;1,0>:ub                 
        mov (8|M0)               r39.0<4>:ub   r10.2<4;1,0>:ub                 
        mov (8|M0)               r9.0<1>:f     r42.0<4;1,0>:ub                  {Compacted}
        mov (8|M0)               r41.0<4>:ub   r51.3<4;1,0>:ub                  {I@5}
        mad (8|M0)               r11.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r68.0<1>:f      
        mov (8|M0)               r37.0<1>:f    r75.0<4;1,0>:ub                  {Compacted}
        mad (8|M0)               r6.0<1>:f     acc1.0<1;0>:f     acc0.0<1;0>:f     r57.0<1>:f       {F@7}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r58.0<1;0>:f      r16.1<0>:f       {Compacted}
        mad (8|M0)               r17.0<1>:f    r46.0<1;0>:f      acc3.0<1;0>:f     r16.6<0>:f       {Compacted}
        sync.nop                             null                             {Compacted,$11.dst}
        mul (8|M0)               r74.0<1>:f    r74.0<1;1,0>:f    r20.3<0;1,0>:f   {Compacted,F@7}
        mov (8|M0)               r21.0<1>:f    r72.0<4;1,0>:ub                  {Compacted,I@5}
        mad (8|M0)               r38.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r76.0<1>:f       {F@7}
        add (8|M0)               r78.0<1>:f    r105.0<1;1,0>:f   r52.0<1;1,0>:f   {Compacted,F@7}
        mad (8|M0)               acc3.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r73.0<1>:f      
        mov (8|M0)               r40.0<1>:f    r77.0<4;1,0>:ub                  {Compacted,I@4}
        mad (8|M0)               r3.0<1>:f     r56.0<1;0>:f      r54.0<1;0>:f      r12.4<0>:f       {Compacted}
        mov (8|M0)               r59.0<4>:ub   r10.1<4;1,0>:ub                 
        mov (8|M0)               r49.0<1>:f    r50.0<4;1,0>:ub                  {Compacted}
        mov (8|M0)               r53.0<1>:f    r27.0<4;1,0>:ub                  {Compacted,I@4}
        mov (8|M0)               r68.0<1>:f    r39.0<4;1,0>:ub                  {Compacted,I@3}
        mad (8|M0)               r58.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r37.0<1>:f      
        mad (8|M0)               r43.0<1>:f    acc2.0<1;0>:f     r6.0<1;0>:f       r16.0<0>:f       {Compacted}
        mad (8|M0)               r46.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r9.0<1>:f       
        mov (8|M0)               r71.0<4>:ub   r51.2<4;1,0>:ub                 
        mad (8|M0)               r48.0<1>:f    r17.0<1;0>:f      r11.0<1;0>:f      r16.5<0>:f       {Compacted}
        mov (8|M0)               r72.0<1>:f    r41.0<4;1,0>:ub                  {Compacted,I@3}
        mul (8|M0)               r38.0<1>:f    r38.0<1;1,0>:f    r20.7<0;1,0>:f   {Compacted}
        mad (8|M0)               r52.0<1>:f    r74.0<1;0>:f      acc3.0<1;0>:f     r20.2<0>:f       {Compacted}
        mad (8|M0)               r69.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r40.0<1>:f      
        add (8|M0)               r42.0<1>:f    r78.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted}
        mad (8|M0)               r50.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r21.0<1>:f      
        mov (8|M0)               r77.0<1>:f    r70.0<4;1,0>:ub                  {Compacted}
        mov (8|M0)               r12.0<4>:ub   r51.1<4;1,0>:ub                 
        mov (8|M0)               r4.0<1>:f     r59.0<4;1,0>:ub                  {Compacted,I@3}
        mad (8|M0)               r75.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r49.0<1>:f      
        mad (8|M0)               r11.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r68.0<1>:f      
        mov (8|M0)               r13.0<1>:f    r71.0<4;1,0>:ub                  {Compacted,I@2}
        mad (8|M0)               r14.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r72.0<1>:f       {F@7}
        mad (8|M0)               r74.0<1>:f    r48.0<1;0>:f      r46.0<1;0>:f      r16.4<0>:f       {Compacted}
        mad (8|M0)               r78.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r53.0<1>:f      
        mad (8|M0)               r3.0<1>:f     r38.0<1;0>:f      r58.0<1;0>:f      r20.6<0>:f       {Compacted}
        mul (8|M0)               r69.0<1>:f    r69.0<1;1,0>:f    r24.3<0;1,0>:f   {Compacted,$12.dst}
        add (8|M0)               r73.0<1>:f    r42.0<1;1,0>:f    r43.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r76.0<1>:f    r52.0<1;0>:f      r50.0<1;0>:f      r20.1<0>:f       {Compacted}
        mov (8|M0)               r25.0<1>:f    r10.0<4;1,0>:ub                  {Compacted}
        mad (8|M0)               r18.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r77.0<1>:f      
        mov (8|M0)               r37.0<1>:f    r12.0<4;1,0>:ub                  {Compacted,I@1}
        mad (8|M0)               r30.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r4.0<1>:f       
        mul (8|M0)               r14.0<1>:f    r14.0<1;1,0>:f    r24.7<0;1,0>:f   {Compacted,F@7}
        mad (8|M0)               r38.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r13.0<1>:f      
        mad (8|M0)               r21.0<1>:f    r3.0<1;0>:f       r78.0<1;0>:f      r20.5<0>:f       {Compacted,F@7}
        mad (8|M0)               r32.0<1>:f    r69.0<1;0>:f      r11.0<1;0>:f      r24.2<0>:f       {Compacted,F@7}
        add (8|M0)               r15.0<1>:f    r73.0<1;1,0>:f    r74.0<1;1,0>:f   {Compacted,F@7}
        mad (8|M0)               r16.0<1>:f    r76.0<1;0>:f      r75.0<1;0>:f      r20.0<0>:f       {Compacted,F@7}
        mov (8|M0)               r45.0<1>:f    r51.0<4;1,0>:ub                  {Compacted}
        mad (8|M0)               r42.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r25.0<1>:f       {F@7}
        mad (8|M0)               r46.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r37.0<1>:f       {F@7}
        mad (8|M0)               r48.0<1>:f    r14.0<1;0>:f      r38.0<1;0>:f      r24.6<0>:f       {Compacted,F@7}
        mad (8|M0)               r40.0<1>:f    r21.0<1;0>:f      r18.0<1;0>:f      r20.4<0>:f       {Compacted,F@7}
        mad (8|M0)               acc3.0<1>:f   r32.0<1;0>:f      r30.0<1;0>:f      r24.1<0>:f       {Compacted,F@7}
        add (8|M0)               acc2.0<1>:f   r15.0<1;1,0>:f    r16.0<1;1,0>:f   {Compacted,F@7}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r82.2<0;1,0>:ud   0x3:uw             
        mad (8|M0)               acc0.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r45.0<1>:f       {F@7}
        mad (8|M0)               acc1.0<1>:f   r48.0<1;0>:f      r46.0<1;0>:f      r24.5<0>:f       {Compacted,F@5}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r42.0<1;0>:f      r24.0<0>:f       {Compacted}
        add (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r40.0<1;1,0>:f   {Compacted,F@6}
        mad (8|M0)               acc0.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r24.4<0>:f      
        add (8|M0)               acc1.0<1>:f   acc2.0<1;1,0>:f   acc3.0<1;1,0>:f 
        add (8|M0)               r83.0<1>:f    acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
(~f0.0) goto (8|M0)                          L6328                  L6328                
L6296:
(W)     add (1|M0)               r82.2<1>:d    r82.2<0;1,0>:d    1:w              
(W)     jmpi                                 L1376                                
L6328:
        join (8|M0)                          L6464                                
L6344:
(W)     add (1|M0)               r81.4<1>:d    r81.4<0;1,0>:d    1:w              
(W)     addc (1|M0)              r108.0<1>:ud  r81.5<0;1,0>:ud   0x480:ud              {AccWrEn,A@1}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r81.4<0;1,0>:ud   r80.2<0;1,0>:ud  {I@2}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r80.7<1>:ud   r3.0<0;1,0>:ud    r80.7<0;1,0>:ud  {I@1}
(~f0.0) goto (8|M0)                          L6464                  L6464                
L6432:
(W)     mov (1|M0)               r81.5<1>:d    r108.0<0;1,0>:d                 
(W)     jmpi                                 L904                                
L6464:
        join (8|M0)                          L6704                                
L6480:
(W)     mul (1|M0)               acc0.0<1>:ud  r80.1<0;1,0>:ud   r2.2<0;1,0>:uw  
(W)     mach (1|M0)              r4.0<1>:ud    r80.1<0;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn}
        mov (8|M0)               r8.0<1>:d     r81.0<1;1,0>:uw                 
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r5.0<1>:ud    r3.0<0;1,0>:ud    r80.0<0;1,0>:ud  {AccWrEn,I@1}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$2.src}
        sync.nop                             null                             {Compacted,$3.src}
        addc (8|M0)              r9.0<1>:ud    r5.0<0;1,0>:ud    r8.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     add (1|M0)               r7.0<1>:ud    r6.0<0;1,0>:ud    r4.0<0;1,0>:ud   {Compacted,I@2}
        shl (8|M0)               r11.0<1>:d    r9.0<1;1,0>:d     2:w               {Compacted,I@2}
        add (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud  r7.0<0;1,0>:ud   {I@2}
        shr (8|M0)               r9.0<1>:ud    r9.0<1;1,0>:ud    30:w              
        addc (8|M0)              r12.0<1>:ud   r11.0<1;1,0>:ud   r1.6<0;1,0>:ud   {AccWrEn,Compacted,I@3}
        shl (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    2:w               {Compacted,I@3}
        mov (8|M0)               r13.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        or (8|M0)                r10.0<1>:d    r10.0<1;1,0>:d    r9.0<1;1,0>:d    {Compacted,I@2}
        add3 (8|M0)              r14.1<2>:ud   r13.0<1;0>:ud     r10.0<1;0>:ud     r1.7<0>:ud       {I@1}
        mov (8|M0)               r14.0<2>:d    r12.0<1;1,0>:d                  
        send.ugm (8|M0)          null     r14     r83:1   0x0            0x04000584           {A@1,$13} // wr:2+1, rd:0; store.ugm.d32.a64
L6704:
        join (8|M0)                          L6720                                
L6720:
(W)     mov (8|M0)               r127.0<1>:f   r61.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L6744:
(W)     mov (16|M0)              null<1>:ud    0x50DC1BFA:ud                             
(W)     mov (16|M0)              null<1>:ud    0x7ED60F79:ud                             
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
