// stateless: as the shipped kernel without its ze-options line, so 64-bit stateless addressing (-cl-intel-greater-than-4GB-buffer-required). Compiled from a throwaway .cl, not hand-edited.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r40.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     addc (1|M0)              r3.0<1>:ud    r1.6<0;1,0>:ud    0x8:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r41.2<1>:d    r40.6<0;1,0>:d                   {I@3}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@3}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r1.7<0;1,0>:ud   {I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r41.2<0;1,0>:d    r2.2<0;1,0>:uw   {$0.dst}
(W)     send.ugm (1|M0)          r5       r6      null:0  0x0            0x02108580           {A@1,$1} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mov (1|M0)               r41.3<1>:d    r40.1<0;1,0>:d                  
(W)     mach (1|M0)              r7.0<1>:d     r41.2<0;1,0>:d    r2.1<0;1,0>:d   
(W)     mov (8|M0)               r42.0<1>:w    0x76543210:v                              
(W)     add (1|M0)               r2.3<1>:d     r7.0<0;1,0>:d     r41.3<0;1,0>:d   {I@2}
(W)     mov (1|M0)               r41.1<1>:d    r40.8<0;1,0>:ub                 
(W)     shl (1|M0)               r2.4<1>:d     r2.3<0;1,0>:d     9:w               {I@2}
        shl (8|M0)               r3.0<1>:d     r42.0<1;1,0>:uw   2:w              
(W)     shl (1|M0)               r2.6<1>:d     r41.1<0;1,0>:d    5:w               {I@3}
(W)     shl (1|M0)               r2.7<1>:d     r2.4<0;1,0>:d     2:w               {I@3}
        add (8|M0)               acc0.0<1>:d   r2.6<0;1,0>:d     r3.0<1;1,0>:d    {I@2}
        add (8|M0)               r15.0<1>:d    r42.0<1;1,0>:uw   16:w              
        shl (8|M0)               r48.0<1>:d    acc0.0<1;1,0>:d   2:w              
(W)     cmp (1|M0)    (eq)f0.1   null<1>:d     r5.0<0;1,0>:d     0:w               {$1.dst}
(W&~f0.1) sel (1|M0)             r2.5<1>:d     r5.0<0;1,0>:d     32:w              
(W)     mul (1|M0)               acc0.0<1>:d   r2.3<0;1,0>:d     r2.10<0;1,0>:uw  {I@1}
(W)     mach (1|M0)              r6.0<1>:d     r2.3<0;1,0>:d     r2.5<0;1,0>:d   
(W)     addc (1|M0)              r8.0<1>:ud    r2.7<0;1,0>:ud    r1.2<0;1,0>:ud   {AccWrEn}
(W)     mul (1|M0)               r7.0<1>:d     r6.0<0;1,0>:d     258:w               {Compacted,I@2}
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r10.0<1>:ud   r8.0<0;1,0>:ud    0x400:ud              {AccWrEn,I@3}
(W)     add (1|M0)               r5.2<1>:d     r2.5<0;1,0>:d     -1:w              
(W)     shl (1|M0)               r5.1<1>:d     r7.0<0;1,0>:d     2:w               {Compacted,I@4}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r11.0<1>:ud   r10.0<0;1,0>:ud   r48.0<1;1,0>:ud  {AccWrEn,Compacted,I@4}
        sel (8|M0)    (lt)f0.0   r3.0<1>:ud    r42.0<1;1,0>:uw   r5.2<0;1,0>:ud   {I@4}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r41.0<1>:ud   r5.1<0;1,0>:ud    r1.0<0;1,0>:ud   {AccWrEn,I@5}
(W)     shr (1|M0)               r2.3<1>:ud    r7.0<0;1,0>:ud    30:w              
        add (8|M0)               r8.0<1>:d     r42.0<1;1,0>:uw   8:w              
        mul (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     1032:w               {Compacted,I@5}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sel (8|M0)    (lt)f0.0   r10.0<1>:ud   r8.0<1;1,0>:ud    r5.2<0;1,0>:ud   {Compacted,I@3}
        addc (8|M0)              r4.0<1>:ud    r41.0<0;1,0>:ud   r3.0<1;1,0>:ud   {AccWrEn,Compacted,I@3}
(W)     add3 (1|M0)              r41.4<1>:ud   r6.0<0;0>:ud      r2.3<0;0>:ud      r1.1<0>:ud       {I@3}
        mul (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    1032:w               {Compacted,I@3}
        add (8|M0)               r13.0<1>:ud   acc0.0<1;1,0>:ud  r41.4<0;1,0>:ud  {I@2}
        addc (8|M0)              r14.0<1>:ud   r4.0<1;1,0>:ud    0x400:ud              {AccWrEn,Compacted}
        sel (8|M0)    (lt)f0.0   r17.0<1>:ud   r15.0<1;1,0>:ud   r5.2<0;1,0>:ud   {Compacted}
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r7.0<1>:ud    r41.0<0;1,0>:ud   r10.0<1;1,0>:ud  {AccWrEn,Compacted,I@5}
        add (8|M0)               r3.0<1>:d     r42.0<1;1,0>:uw   24:w              
        mul (8|M0)               r17.0<1>:d    r17.0<1;1,0>:d    1032:w               {Compacted,I@4}
        add (8|M0)               r18.0<1>:ud   acc0.0<1;1,0>:ud  r41.4<0;1,0>:ud 
        addc (8|M0)              r19.0<1>:ud   r7.0<1;1,0>:ud    0x400:ud              {AccWrEn,Compacted,I@4}
        sel (8|M0)    (lt)f0.0   r4.0<1>:ud    r3.0<1;1,0>:ud    r5.2<0;1,0>:ud   {Compacted,I@4}
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r20.0<1>:ud   r41.0<0;1,0>:ud   r17.0<1;1,0>:ud  {AccWrEn,Compacted,I@5}
        mul (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     1032:w               {Compacted,I@3}
        add (8|M0)               r21.0<1>:ud   acc0.0<1;1,0>:ud  r41.4<0;1,0>:ud 
        addc (8|M0)              r22.0<1>:ud   r20.0<1;1,0>:ud   0x400:ud              {AccWrEn,Compacted,I@3}
        add (8|M0)               r26.1<2>:ud   r16.0<1;1,0>:ud   r13.0<1;1,0>:ud  {Compacted}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r23.0<1>:ud   r41.0<0;1,0>:ud   r4.0<1;1,0>:ud   {AccWrEn,Compacted,I@5}
        mov (8|M0)               r26.0<2>:d    r14.0<1;1,0>:d                  
        add (8|M0)               r24.0<1>:ud   acc0.0<1;1,0>:ud  r41.4<0;1,0>:ud 
        addc (8|M0)              r7.0<1>:ud    r23.0<1;1,0>:ud   0x400:ud              {AccWrEn,Compacted,I@3}
        send.ugm (8|M0)          r75      r26     null:0  0x0            0x04201580           {A@3,$2} // wr:2+0, rd:2; load.ugm.d32x2.a64
        mov (8|M0)               r25.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M0)               r28.1<2>:ud   r6.0<1;1,0>:ud    r18.0<1;1,0>:ud  {Compacted}
        add (8|M0)               r30.1<2>:ud   r10.0<1;1,0>:ud   r21.0<1;1,0>:ud  {Compacted}
        mov (8|M0)               r28.0<2>:d    r19.0<1;1,0>:d                  
        add (8|M0)               r32.1<2>:ud   r25.0<1;1,0>:ud   r24.0<1;1,0>:ud  {Compacted,I@4}
        mov (8|M0)               r30.0<2>:d    r22.0<1;1,0>:d                  
        mov (8|M0)               r32.0<2>:d    r7.0<1;1,0>:d                   
        send.ugm (8|M0)          r34      r28     null:0  0x0            0x04201580           {A@4,$3} // wr:2+0, rd:2; load.ugm.d32x2.a64
        send.ugm (8|M0)          r36      r30     null:0  0x0            0x04201580           {A@2,$4} // wr:2+0, rd:2; load.ugm.d32x2.a64
        send.ugm (8|M0)          r38      r32     null:0  0x0            0x04201580           {A@1,$5} // wr:2+0, rd:2; load.ugm.d32x2.a64
(W)     shr (1|M0)               r10.0<1>:ud   r2.4<0;1,0>:ud    30:w              
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r2.5<0;1,0>:ud    r42.0<1;1,0>:uw 
(W)     add3 (1|M0)              r5.3<1>:ud    r9.0<0;0>:ud      r10.0<0;0>:ud     r1.3<0>:ud       {I@2}
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r15.0<1;1,0>:ud   r2.5<0;1,0>:ud  
(W)     add (1|M0)               r14.5<1>:ud   r5.0<0;1,0>:ud    r5.3<0;1,0>:ud   {I@2}
(W)     mov (1|M0)               r41.10<1>:uw  f0.0<0;1,0>:uw                   {Compacted}
        add (8|M0)               r16.1<2>:ud   r12.0<1;1,0>:ud   r14.5<0;1,0>:ud  {I@2}
        mov (8|M0)               r16.0<2>:d    r11.0<1;1,0>:d                  
(W)     mov (1|M0)               f1.1<1>:uw    r41.10<0;1,0>:uw                 {I@3}
        send.ugm (8|M0)          r26      r16     null:0  0x0            0x04403580           {A@2,$6} // wr:2+0, rd:4; load.ugm.d32x4.a64
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r8.0<1;1,0>:ud    r2.5<0;1,0>:ud  
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r3.0<1;1,0>:ud    r2.5<0;1,0>:ud  
(W)     mov (8|M0)               r6.0<1>:ud    0x0:uw                             
(W)     mov (8|M0)               r3.0<1>:f     -inf:f                               {Compacted,I@2}
(f1.1)  sel (8|M0)               r72.0<1>:f    r75.0<1;1,0>:f    -inf:f               {$2.dst}
        cmp (8|M0)    (ne)f1.1   r4.0<1>:f     r72.0<1;1,0>:f    -inf:f               {F@1}
        mov (8|M0)               r6.0<1>:d     -r4.0<1;1,0>:d                   {F@1}
(W)     mov (1|M0)               r5.2<1>:uw    f1.1<0;1,0>:uw                  
(f1.0)  sel (8|M0)               r92.0<1>:f    r34.0<1;1,0>:f    -inf:f               {$3.dst}
(f0.1)  sel (8|M0)               r63.0<1>:f    r36.0<1;1,0>:f    -inf:f               {$4.dst}
(f0.0)  sel (8|M0)               r60.0<1>:f    r38.0<1;1,0>:f    -inf:f               {$5.dst}
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   r72.0<1;1,0>:f    r92.0<1;1,0>:f   {Compacted,F@3}
        sel (8|M0)    (ge)f0.0   acc1.0<1>:f   r63.0<1;1,0>:f    r60.0<1;1,0>:f   {Compacted,F@2}
(W)     sel (4|M0)    (ge)f0.0   r9.1<1>:ud    r6.0<1;1,0>:ud    r6.4<1;1,0>:ud   {I@2}
        sel (8|M0)    (ge)f0.0   r3.0<1>:f     acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
(W)     sel (2|M0)    (ge)f0.0   r5.1<1>:ud    r9.1<1;1,0>:ud    r9.3<1;1,0>:ud   {I@1}
(W)     mov (4|M0)               r13.0<1>:ud   r3.4<1;1,0>:ud                   {F@1}
(W)     sel (1|M0)    (ge)f0.0   r14.4<1>:d    r5.1<0;1,0>:ud    r5.2<0;1,0>:ud   {I@2}
(W)     sel (4|M0)    (ge)f0.0   r14.0<1>:f    r3.0<1;1,0>:f     r13.0<1;1,0>:f   {I@2}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r14.4<0;1,0>:d    0:w               {I@1}
(W)     mov (2|M0)               r15.0<1>:ud   r14.2<1;1,0>:ud                  {F@1}
(f1.0)  sel (8|M0)               r86.0<1>:f    r35.0<1;1,0>:f    0.0:f              
(W)     sel (2|M0)    (ge)f0.0   r6.0<1>:f     r14.0<1;1,0>:f    r15.0<1;1,0>:f   {I@1}
(f0.1)  sel (8|M0)               r66.0<1>:f    r37.0<1;1,0>:f    0.0:f              
(f0.0)  sel (8|M0)               r62.0<1>:f    r39.0<1;1,0>:f    0.0:f              
(W)     mov (1|M0)               r4.0<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
(W)     sel (1|M0)    (ge)f0.0   r41.6<1>:f    r6.0<0;1,0>:f     r6.1<0;1,0>:f    {F@3}
(f1.1)  goto (8|M0)                          L3800                  L3800                
L1592:
(W)     cmp (8|M0)    (eq)f0.0   null<1>:f     r72.0<0;1,0>:f    -inf:f              
        add (8|M0)               acc0.0<1>:f   r72.0<1;1,0>:f    -r41.6<0;1,0>:f  {Compacted,F@2}
(W)     mov (1|M0)               f1.1<1>:uw    r41.10<0;1,0>:uw                
        mul (8|M0)               r3.0<1>:f     acc0.0<1;1,0>:f   1.442695e+00:f              
(~f0.0) sel (8|M0)               r4.0<1>:d     r48.0<1;1,0>:d    0:w              
        sync.nop                             null                             {Compacted,F@1}
        math.exp (8|M0)          r124.0<1>:f   r3.0<1;1,0>:f                    {$7}
        addc (8|M0)              r5.0<1>:ud    r41.0<0;1,0>:ud   r4.0<1;1,0>:ud   {AccWrEn,Compacted,I@1}
(W)     mov (1|M0)               r2.3<1>:f     0.0:f                               {Compacted}
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
(f1.1)  sel (8|M0)               r74.0<1>:f    r76.0<1;1,0>:f    0.0:f              
        add (8|M0)               r8.1<2>:ud    r6.0<1;1,0>:ud    r41.4<0;1,0>:ud  {I@1}
        mov (8|M0)               r8.0<2>:d     r5.0<1;1,0>:d                   
        add (8|M0)               r3.0<1>:d     r48.0<1;1,0>:d    1032:w               {Compacted,$7.src}
        send.ugm (8|M0)          r10      r8      null:0  0x0            0x04403580           {A@2,$8} // wr:2+0, rd:4; load.ugm.d32x4.a64
(W)     mov (1|M0)               r41.5<1>:f    r124.1<0;1,0>:f                  {$7.dst}
(W)     mad (1|M0)               r2.4<1>:f     r2.3<0;0>:f       r124.0<0;0>:f     r74.0<0>:f       {F@2}
(W)     mad (1|M0)               r41.7<1>:f    r2.4<0;0>:f       r41.5<0;0>:f      r74.1<0>:f       {F@1}
(~f0.0) sel (8|M0)               acc0.0<1>:f   r10.0<1;1,0>:f    0.0:f               {$8.dst}
(~f0.0) sel (8|M0)               acc1.0<1>:f   r11.0<1;1,0>:f    0.0:f              
(~f0.0) sel (8|M0)               acc2.0<1>:f   r12.0<1;1,0>:f    0.0:f              
(~f0.0) sel (8|M0)               acc3.0<1>:f   r13.0<1;1,0>:f    0.0:f              
(W)     cmp (8|M0)    (eq)f0.0   null<1>:f     r72.1<0;1,0>:f    -inf:f              
        mad (8|M0)               r122.0<1>:f   r2.3<0;0>:f       acc0.0<1;0>:f     r124.0<0>:f      {Compacted}
        mad (8|M0)               r102.0<1>:f   r2.3<0;0>:f       acc1.0<1;0>:f     r124.0<0>:f      {Compacted}
        mad (8|M0)               r84.0<1>:f    r2.3<0;0>:f       acc2.0<1;0>:f     r124.0<0>:f      {Compacted}
(f0.0)  mov (8|M0)               r3.0<1>:d     0:w                              
        mad (8|M0)               r57.0<1>:f    r2.3<0;0>:f       acc3.0<1;0>:f     r124.0<0>:f      {Compacted}
        addc (8|M0)              r118.0<1>:ud  r41.0<0;1,0>:ud   r3.0<1;1,0>:ud   {AccWrEn,Compacted,A@1}
        add (8|M0)               r117.0<1>:ud  acc0.0<1;1,0>:ud  r41.4<0;1,0>:ud 
(f0.0)  goto (8|M0)                          L2064                  L2064                
L2000:
        mov (8|M0)               r4.0<2>:d     r118.0<1;1,0>:d                  {I@3}
        mov (8|M0)               r4.1<2>:d     r117.0<1;1,0>:d                  {I@3}
        send.ugm (8|M0)          r80      r4      null:0  0x0            0x04403580           {A@1,$9} // wr:2+0, rd:4; load.ugm.d32x4.a64
        goto (8|M0)                          L2064                  L2128                
L2064:
        join (8|M0)                          L2128                                
L2080:
        mov (8|M0)               r80.0<1>:ud   0x0:ud                              {$9.dst}
        mov (8|M0)               r81.0<1>:ud   0x0:ud                             
        mov (8|M0)               r82.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r83.0<1>:f    0.0:f                               {Compacted}
L2128:
        join (8|M0)                          L3800                                
L2144:
(W)     cmp (8|M0)    (eq)f1.1   null<1>:f     r72.2<0;1,0>:f    -inf:f              
        add (8|M0)               r7.0<1>:d     r48.0<1;1,0>:d    2064:w              
        sync.nop                             null                             {Compacted,$9.dst}
        mad (8|M0)               r3.0<1>:f     r122.0<1;0>:f     r80.0<1;0>:f      r41.5<0>:f       {Compacted,I@4}
        mad (8|M0)               r4.0<1>:f     r102.0<1;0>:f     r81.0<1;0>:f      r41.5<0>:f       {Compacted,I@3}
(f1.1)  mov (8|M0)               r7.0<1>:d     0:w                              
        mad (8|M0)               r5.0<1>:f     r84.0<1;0>:f      r82.0<1;0>:f      r41.5<0>:f       {Compacted,F@5}
        addc (8|M0)              r8.0<1>:ud    r41.0<0;1,0>:ud   r7.0<1;1,0>:ud   {AccWrEn,Compacted,I@1}
        add (8|M0)               r7.0<1>:d     r48.0<1;1,0>:d    3096:w              
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mad (8|M0)               r6.0<1>:f     r57.0<1;0>:f      r83.0<1;0>:f      r41.5<0>:f       {Compacted,F@5}
        add (8|M0)               r10.1<2>:ud   r9.0<1;1,0>:ud    r41.4<0;1,0>:ud  {I@1}
        mov (8|M0)               r10.0<2>:d    r8.0<1;1,0>:d                   
(W)     mad (1|M0)               r2.3<1>:f     r41.7<0;0>:f      r124.2<0;0>:f     r74.2<0>:f      
        send.ugm (8|M0)          r12      r10     null:0  0x0            0x04403580           {A@1,$10} // wr:2+0, rd:4; load.ugm.d32x4.a64
(W)     mov (1|M0)               r41.5<1>:f    r124.3<0;1,0>:f                 
(W)     mad (1|M0)               r41.7<1>:f    r2.3<0;0>:f       r41.5<0;0>:f      r74.3<0>:f       {F@1}
(~f1.1) sel (8|M0)               acc1.0<1>:f   r12.0<1;1,0>:f    0.0:f               {$10.dst}
(~f1.1) sel (8|M0)               acc3.0<1>:f   r13.0<1;1,0>:f    0.0:f              
(~f1.1) sel (8|M0)               acc2.0<1>:f   r14.0<1;1,0>:f    0.0:f              
(~f1.1) sel (8|M0)               acc0.0<1>:f   r15.0<1;1,0>:f    0.0:f              
(W)     cmp (8|M0)    (eq)f1.1   null<1>:f     r72.3<0;1,0>:f    -inf:f              
        mad (8|M0)               r39.0<1>:f    r3.0<1;0>:f       acc1.0<1;0>:f     r124.2<0>:f      {Compacted}
        mad (8|M0)               r38.0<1>:f    r4.0<1;0>:f       acc3.0<1;0>:f     r124.2<0>:f      {Compacted}
        mad (8|M0)               r121.0<1>:f   r5.0<1;0>:f       acc2.0<1;0>:f     r124.2<0>:f      {Compacted}
(f1.1)  mov (8|M0)               r7.0<1>:d     0:w                              
        mad (8|M0)               r78.0<1>:f    r6.0<1;0>:f       acc0.0<1;0>:f     r124.2<0>:f      {Compacted}
        addc (8|M0)              r116.0<1>:ud  r41.0<0;1,0>:ud   r7.0<1;1,0>:ud   {AccWrEn,Compacted,A@1}
        add (8|M0)               r115.0<1>:ud  acc0.0<1;1,0>:ud  r41.4<0;1,0>:ud 
(f1.1)  goto (8|M0)                          L2592                  L2592                
L2528:
        mov (8|M0)               r4.0<2>:d     r116.0<1;1,0>:d                  {I@3}
        mov (8|M0)               r4.1<2>:d     r115.0<1;1,0>:d                  {I@3}
        send.ugm (8|M0)          r96      r4      null:0  0x0            0x04403580           {A@1,$11} // wr:2+0, rd:4; load.ugm.d32x4.a64
        goto (8|M0)                          L2592                  L2656                
L2592:
        join (8|M0)                          L2656                                
L2608:
        mov (8|M0)               r96.0<1>:ud   0x0:ud                              {$11.dst}
        mov (8|M0)               r97.0<1>:ud   0x0:ud                             
        mov (8|M0)               r98.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r99.0<1>:f    0.0:f                               {Compacted}
L2656:
        join (8|M0)                          L3800                                
L2672:
(W)     cmp (8|M0)    (eq)f1.0   null<1>:f     r72.4<0;1,0>:f    -inf:f              
        add (8|M0)               r7.0<1>:d     r48.0<1;1,0>:d    4128:w              
        sync.nop                             null                             {Compacted,$11.dst}
        mad (8|M0)               r3.0<1>:f     r39.0<1;0>:f      r96.0<1;0>:f      r41.5<0>:f       {Compacted,I@4}
        mad (8|M0)               r4.0<1>:f     r38.0<1;0>:f      r97.0<1;0>:f      r41.5<0>:f       {Compacted,I@3}
(f1.0)  mov (8|M0)               r7.0<1>:d     0:w                              
        mad (8|M0)               r5.0<1>:f     r121.0<1;0>:f     r98.0<1;0>:f      r41.5<0>:f       {Compacted,F@5}
        addc (8|M0)              r8.0<1>:ud    r41.0<0;1,0>:ud   r7.0<1;1,0>:ud   {AccWrEn,Compacted,I@1}
        add (8|M0)               r7.0<1>:d     r48.0<1;1,0>:d    5160:w              
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mad (8|M0)               r6.0<1>:f     r78.0<1;0>:f      r99.0<1;0>:f      r41.5<0>:f       {Compacted,F@5}
        add (8|M0)               r10.1<2>:ud   r9.0<1;1,0>:ud    r41.4<0;1,0>:ud  {I@1}
        mov (8|M0)               r10.0<2>:d    r8.0<1;1,0>:d                   
(W)     mad (1|M0)               r2.3<1>:f     r41.7<0;0>:f      r124.4<0;0>:f     r74.4<0>:f      
        send.ugm (8|M0)          r12      r10     null:0  0x0            0x04403580           {A@1,$12} // wr:2+0, rd:4; load.ugm.d32x4.a64
(W)     mov (1|M0)               r41.5<1>:ud   r124.5<0;1,0>:ud                 {F@2}
(W)     mad (1|M0)               r2.3<1>:f     r2.3<0;0>:f       r41.5<0;0>:f      r74.5<0>:f       {A@1}
(~f1.0) sel (8|M0)               acc1.0<1>:f   r12.0<1;1,0>:f    0.0:f               {$12.dst}
(~f1.0) sel (8|M0)               acc3.0<1>:f   r13.0<1;1,0>:f    0.0:f              
(~f1.0) sel (8|M0)               acc2.0<1>:f   r14.0<1;1,0>:f    0.0:f              
(~f1.0) sel (8|M0)               acc0.0<1>:f   r15.0<1;1,0>:f    0.0:f              
(W)     cmp (8|M0)    (eq)f1.0   null<1>:f     r72.5<0;1,0>:f    -inf:f              
        mad (8|M0)               r47.0<1>:f    r3.0<1;0>:f       acc1.0<1;0>:f     r124.4<0>:f      {Compacted}
        mad (8|M0)               r46.0<1>:f    r4.0<1;0>:f       acc3.0<1;0>:f     r124.4<0>:f      {Compacted}
        mad (8|M0)               r24.0<1>:f    r5.0<1;0>:f       acc2.0<1;0>:f     r124.4<0>:f      {Compacted}
(f1.0)  mov (8|M0)               r7.0<1>:d     0:w                              
        mad (8|M0)               r120.0<1>:f   r6.0<1;0>:f       acc0.0<1;0>:f     r124.4<0>:f      {Compacted}
        addc (8|M0)              r114.0<1>:ud  r41.0<0;1,0>:ud   r7.0<1;1,0>:ud   {AccWrEn,Compacted,A@1}
        add (8|M0)               r113.0<1>:ud  acc0.0<1;1,0>:ud  r41.4<0;1,0>:ud 
(f1.0)  goto (8|M0)                          L3120                  L3120                
L3056:
        mov (8|M0)               r4.0<2>:d     r114.0<1;1,0>:d                  {I@3}
        mov (8|M0)               r4.1<2>:d     r113.0<1;1,0>:d                  {I@3}
        send.ugm (8|M0)          r88      r4      null:0  0x0            0x04403580           {A@1,$13} // wr:2+0, rd:4; load.ugm.d32x4.a64
        goto (8|M0)                          L3120                  L3184                
L3120:
        join (8|M0)                          L3184                                
L3136:
        mov (8|M0)               r88.0<1>:ud   0x0:ud                              {$13.dst}
        mov (8|M0)               r89.0<1>:ud   0x0:ud                             
        mov (8|M0)               r90.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r91.0<1>:f    0.0:f                               {Compacted}
L3184:
        join (8|M0)                          L3800                                
L3200:
(W)     cmp (8|M0)    (eq)f0.1   null<1>:f     r72.6<0;1,0>:f    -inf:f              
        add (8|M0)               r4.0<1>:d     r48.0<1;1,0>:d    6192:w               {$13.src}
        sync.nop                             null                             {Compacted,$13.dst}
        mad (8|M0)               r7.0<1>:f     r24.0<1;0>:f      r90.0<1;0>:f      r41.5<0>:f       {Compacted,F@3}
        mad (8|M0)               r3.0<1>:f     r47.0<1;0>:f      r88.0<1;0>:f      r41.5<0>:f       {Compacted,I@4}
(f0.1)  mov (8|M0)               r4.0<1>:d     0:w                              
        mad (8|M0)               r6.0<1>:f     r46.0<1;0>:f      r89.0<1;0>:f      r41.5<0>:f       {Compacted,I@4}
        addc (8|M0)              r5.0<1>:ud    r41.0<0;1,0>:ud   r4.0<1;1,0>:ud   {AccWrEn,Compacted,I@1}
        add (8|M0)               r4.0<1>:d     r48.0<1;1,0>:d    7224:w              
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mad (8|M0)               r10.0<1>:f    r120.0<1;0>:f     r91.0<1;0>:f      r41.5<0>:f       {Compacted,F@5}
        add (8|M0)               r12.1<2>:ud   r8.0<1;1,0>:ud    r41.4<0;1,0>:ud  {I@1}
        mov (8|M0)               r12.0<2>:d    r5.0<1;1,0>:d                   
(W)     mad (1|M0)               r9.0<1>:f     r2.3<0;0>:f       r124.6<0;0>:f     r74.6<0>:f      
        send.ugm (8|M0)          r14      r12     null:0  0x0            0x04403580           {A@1,$14} // wr:2+0, rd:4; load.ugm.d32x4.a64
(W)     mov (1|M0)               r2.3<1>:f     r124.7<0;1,0>:f                 
(W)     mad (1|M0)               r2.4<1>:f     r9.0<0;0>:f       r2.3<0;0>:f       r74.7<0>:f       {F@1}
(~f0.1) sel (8|M0)               acc1.0<1>:f   r14.0<1;1,0>:f    0.0:f               {$14.dst}
(~f0.1) sel (8|M0)               acc3.0<1>:f   r15.0<1;1,0>:f    0.0:f              
(~f0.1) sel (8|M0)               acc2.0<1>:f   r16.0<1;1,0>:f    0.0:f              
(~f0.1) sel (8|M0)               acc0.0<1>:f   r17.0<1;1,0>:f    0.0:f              
(W)     cmp (8|M0)    (eq)f0.1   null<1>:f     r72.7<0;1,0>:f    -inf:f              
        mad (8|M0)               r43.0<1>:f    r3.0<1;0>:f       acc1.0<1;0>:f     r124.6<0>:f      {Compacted}
        mad (8|M0)               r22.0<1>:f    r6.0<1;0>:f       acc3.0<1;0>:f     r124.6<0>:f      {Compacted}
        mad (8|M0)               r118.0<1>:f   r7.0<1;0>:f       acc2.0<1;0>:f     r124.6<0>:f      {Compacted}
(f0.1)  mov (8|M0)               r4.0<1>:d     0:w                              
        mad (8|M0)               r101.0<1>:f   r10.0<1;0>:f      acc0.0<1;0>:f     r124.6<0>:f      {Compacted}
        addc (8|M0)              r100.0<1>:ud  r41.0<0;1,0>:ud   r4.0<1;1,0>:ud   {AccWrEn,Compacted,A@1}
        add (8|M0)               r99.0<1>:ud   acc0.0<1;1,0>:ud  r41.4<0;1,0>:ud 
(f0.1)  goto (8|M0)                          L3648                  L3648                
L3584:
        mov (8|M0)               r4.0<2>:d     r100.0<1;1,0>:d                  {I@3}
        mov (8|M0)               r4.1<2>:d     r99.0<1;1,0>:d                   {I@3}
        send.ugm (8|M0)          r112     r4      null:0  0x0            0x04403580           {A@1,$15} // wr:2+0, rd:4; load.ugm.d32x4.a64
        goto (8|M0)                          L3648                  L3712                
L3648:
        join (8|M0)                          L3712                                
L3664:
        mov (8|M0)               r112.0<1>:ud  0x0:ud                              {$15.dst}
        mov (8|M0)               r113.0<1>:ud  0x0:ud                             
        mov (8|M0)               r114.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r115.0<1>:f   0.0:f                               {Compacted}
L3712:
        join (8|M0)                          L3800                                
L3728:
        sync.nop                             null                             {Compacted,$15.dst}
        mad (8|M0)               r116.0<1>:f   r43.0<1;0>:f      r112.0<1;0>:f     r2.3<0>:f        {Compacted,I@3}
        mad (8|M0)               r117.0<1>:f   r22.0<1;0>:f      r113.0<1;0>:f     r2.3<0>:f        {Compacted,I@2}
        mad (8|M0)               r118.0<1>:f   r118.0<1;0>:f     r114.0<1;0>:f     r2.3<0>:f        {Compacted,F@4}
        mad (8|M0)               r119.0<1>:f   r101.0<1;0>:f     r115.0<1;0>:f     r2.3<0>:f        {Compacted,F@4}
(W)     mov (1|M0)               r41.5<1>:f    r2.4<0;1,0>:f                   
        goto (8|M0)                          L3800                  L3872                
L3800:
        join (8|M0)                          L3872                                
L3816:
(W)     mov (1|M0)               r41.5<1>:ud   0x0:ud                              {F@1}
        mov (8|M0)               r116.0<1>:ud  0x0:ud                             
        mov (8|M0)               r117.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r118.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r119.0<1>:f   0.0:f                               {Compacted}
L3872:
        join (8|M0)                          L3888                                
L3888:
        cmp (8|M0)    (ne)f0.0   r3.0<1>:f     r92.0<1;1,0>:f    -inf:f              
        sync.allrd                           ($11,$13,$15)                
(W)     mov (8|M0)               r4.0<1>:ud    0x0:uw                              {$9.src}
        mov (8|M0)               r4.0<1>:d     -r3.0<1;1,0>:d                   {F@1}
(W)     sel (4|M0)    (ge)f0.0   r2.3<1>:ud    r4.0<1;1,0>:ud    r4.4<1;1,0>:ud   {I@1}
(W)     sel (2|M0)    (ge)f0.0   r5.0<1>:ud    r2.3<1;1,0>:ud    r2.5<1;1,0>:ud   {I@1}
(W)     sel (1|M0)    (ge)f0.0   r6.0<1>:d     r5.0<0;1,0>:ud    r5.1<0;1,0>:ud   {I@1}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r6.0<0;1,0>:d     0:w               {I@1}
(f0.0)  goto (8|M0)                          L6184                  L6184                
L4032:
(W)     cmp (8|M0)    (eq)f0.0   null<1>:f     r92.0<0;1,0>:f    -inf:f               {A@1}
        add (8|M0)               r4.0<1>:d     r48.0<1;1,0>:d    8256:w              
        add (8|M0)               acc0.0<1>:f   r92.0<1;1,0>:f    -r41.6<0;1,0>:f  {Compacted}
(f0.0)  mov (8|M0)               r4.0<1>:d     0:w                              
        mul (8|M0)               r3.0<1>:f     acc0.0<1;1,0>:f   1.442695e+00:f              
        addc (8|M0)              r5.0<1>:ud    r41.0<0;1,0>:ud   r4.0<1;1,0>:ud   {AccWrEn,Compacted,A@1}
        math.exp (8|M0)          r61.0<1>:f    r3.0<1;1,0>:f                    {$0}
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M0)               r4.0<1>:d     r48.0<1;1,0>:d    9288:w              
        add (8|M0)               r8.1<2>:ud    r6.0<1;1,0>:ud    r41.4<0;1,0>:ud  {I@2}
        mov (8|M0)               r8.0<2>:d     r5.0<1;1,0>:d                   
(W)     mad (1|M0)               r2.3<1>:f     r41.5<0;0>:f      r61.0<0;0>:f      r86.0<0>:f       {$0.dst}
        send.ugm (8|M0)          r10      r8      null:0  0x0            0x04403580           {A@1,$1} // wr:2+0, rd:4; load.ugm.d32x4.a64
(W)     mov (1|M0)               r41.7<1>:f    r61.1<0;1,0>:f                  
(W)     mad (1|M0)               r42.4<1>:f    r2.3<0;0>:f       r41.7<0;0>:f      r86.1<0>:f       {F@1}
(~f0.0) sel (8|M0)               acc0.0<1>:f   r10.0<1;1,0>:f    0.0:f               {$1.dst}
(~f0.0) sel (8|M0)               acc1.0<1>:f   r11.0<1;1,0>:f    0.0:f              
(~f0.0) sel (8|M0)               acc2.0<1>:f   r12.0<1;1,0>:f    0.0:f              
(~f0.0) sel (8|M0)               acc3.0<1>:f   r13.0<1;1,0>:f    0.0:f              
(W)     cmp (8|M0)    (eq)f0.0   null<1>:f     r92.1<0;1,0>:f    -inf:f              
        mad (8|M0)               r18.0<1>:f    r116.0<1;0>:f     acc0.0<1;0>:f     r61.0<0>:f       {Compacted}
        mad (8|M0)               r98.0<1>:f    r117.0<1;0>:f     acc1.0<1;0>:f     r61.0<0>:f       {Compacted,$11.dst}
        mad (8|M0)               r77.0<1>:f    r118.0<1;0>:f     acc2.0<1;0>:f     r61.0<0>:f       {Compacted}
(f0.0)  mov (8|M0)               r4.0<1>:d     0:w                              
        mad (8|M0)               r44.0<1>:f    r119.0<1;0>:f     acc3.0<1;0>:f     r61.0<0>:f       {Compacted}
        addc (8|M0)              r110.0<1>:ud  r41.0<0;1,0>:ud   r4.0<1;1,0>:ud   {AccWrEn,Compacted,A@1}
        add (8|M0)               r109.0<1>:ud  acc0.0<1;1,0>:ud  r41.4<0;1,0>:ud 
(f0.0)  goto (8|M0)                          L4480                  L4480                
L4416:
        mov (8|M0)               r4.0<2>:d     r110.0<1;1,0>:d                  {I@3}
        mov (8|M0)               r4.1<2>:d     r109.0<1;1,0>:d                  {I@3}
        send.ugm (8|M0)          r56      r4      null:0  0x0            0x04403580           {A@1,$2} // wr:2+0, rd:4; load.ugm.d32x4.a64
        goto (8|M0)                          L4480                  L4544                
L4480:
        join (8|M0)                          L4544                                
L4496:
        mov (8|M0)               r56.0<1>:ud   0x0:ud                              {$2.dst}
        mov (8|M0)               r57.0<1>:ud   0x0:ud                             
        mov (8|M0)               r58.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r59.0<1>:f    0.0:f                               {Compacted}
L4544:
        join (8|M0)                          L6184                                
L4560:
(W)     cmp (8|M0)    (eq)f1.1   null<1>:f     r92.2<0;1,0>:f    -inf:f              
        add (8|M0)               r7.0<1>:d     r48.0<1;1,0>:d    10320:w              
        sync.nop                             null                             {Compacted,$2.dst}
        mad (8|M0)               r3.0<1>:f     r18.0<1;0>:f      r56.0<1;0>:f      r41.7<0>:f       {Compacted,I@4}
        mad (8|M0)               r4.0<1>:f     r98.0<1;0>:f      r57.0<1;0>:f      r41.7<0>:f       {Compacted,I@3}
(f1.1)  mov (8|M0)               r7.0<1>:d     0:w                              
        mad (8|M0)               r5.0<1>:f     r77.0<1;0>:f      r58.0<1;0>:f      r41.7<0>:f       {Compacted,F@5}
        addc (8|M0)              r8.0<1>:ud    r41.0<0;1,0>:ud   r7.0<1;1,0>:ud   {AccWrEn,Compacted,I@1}
        add (8|M0)               r7.0<1>:d     r48.0<1;1,0>:d    11352:w              
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mad (8|M0)               r6.0<1>:f     r44.0<1;0>:f      r59.0<1;0>:f      r41.7<0>:f       {Compacted,F@5}
        add (8|M0)               r10.1<2>:ud   r9.0<1;1,0>:ud    r41.4<0;1,0>:ud  {I@1}
        mov (8|M0)               r10.0<2>:d    r8.0<1;1,0>:d                   
(W)     mad (1|M0)               r2.3<1>:f     r42.4<0;0>:f      r61.2<0;0>:f      r86.2<0>:f      
        send.ugm (8|M0)          r12      r10     null:0  0x0            0x04403580           {A@1,$3} // wr:2+0, rd:4; load.ugm.d32x4.a64
(W)     mov (1|M0)               r41.7<1>:f    r61.3<0;1,0>:f                  
(W)     mad (1|M0)               r42.4<1>:f    r2.3<0;0>:f       r41.7<0;0>:f      r86.3<0>:f       {F@1}
(~f1.1) sel (8|M0)               acc1.0<1>:f   r12.0<1;1,0>:f    0.0:f               {$3.dst}
(~f1.1) sel (8|M0)               acc3.0<1>:f   r13.0<1;1,0>:f    0.0:f              
(~f1.1) sel (8|M0)               acc2.0<1>:f   r14.0<1;1,0>:f    0.0:f              
(~f1.1) sel (8|M0)               acc0.0<1>:f   r15.0<1;1,0>:f    0.0:f              
(W)     cmp (8|M0)    (eq)f1.1   null<1>:f     r92.3<0;1,0>:f    -inf:f              
        mad (8|M0)               r110.0<1>:f   r3.0<1;0>:f       acc1.0<1;0>:f     r61.2<0>:f       {Compacted}
        mad (8|M0)               r106.0<1>:f   r4.0<1;0>:f       acc3.0<1;0>:f     r61.2<0>:f       {Compacted}
        mad (8|M0)               r97.0<1>:f    r5.0<1;0>:f       acc2.0<1;0>:f     r61.2<0>:f       {Compacted}
(f1.1)  mov (8|M0)               r7.0<1>:d     0:w                              
        mad (8|M0)               r56.0<1>:f    r6.0<1;0>:f       acc0.0<1;0>:f     r61.2<0>:f       {Compacted}
        addc (8|M0)              r108.0<1>:ud  r41.0<0;1,0>:ud   r7.0<1;1,0>:ud   {AccWrEn,Compacted,A@1}
        add (8|M0)               r107.0<1>:ud  acc0.0<1;1,0>:ud  r41.4<0;1,0>:ud 
(f1.1)  goto (8|M0)                          L5008                  L5008                
L4944:
        mov (8|M0)               r4.0<2>:d     r108.0<1;1,0>:d                  {I@3}
        mov (8|M0)               r4.1<2>:d     r107.0<1;1,0>:d                  {I@3}
        send.ugm (8|M0)          r52      r4      null:0  0x0            0x04403580           {A@1,$4} // wr:2+0, rd:4; load.ugm.d32x4.a64
        goto (8|M0)                          L5008                  L5072                
L5008:
        join (8|M0)                          L5072                                
L5024:
        mov (8|M0)               r52.0<1>:ud   0x0:ud                              {$4.dst}
        mov (8|M0)               r53.0<1>:ud   0x0:ud                             
        mov (8|M0)               r54.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r55.0<1>:f    0.0:f                               {Compacted}
L5072:
        join (8|M0)                          L6184                                
L5088:
(W)     cmp (8|M0)    (eq)f1.0   null<1>:f     r92.4<0;1,0>:f    -inf:f              
        add (8|M0)               r7.0<1>:d     r48.0<1;1,0>:d    12384:w              
        sync.nop                             null                             {Compacted,$4.dst}
        mad (8|M0)               r3.0<1>:f     r110.0<1;0>:f     r52.0<1;0>:f      r41.7<0>:f       {Compacted,I@4}
        mad (8|M0)               r4.0<1>:f     r106.0<1;0>:f     r53.0<1;0>:f      r41.7<0>:f       {Compacted,I@3}
(f1.0)  mov (8|M0)               r7.0<1>:d     0:w                              
        mad (8|M0)               r5.0<1>:f     r97.0<1;0>:f      r54.0<1;0>:f      r41.7<0>:f       {Compacted,F@5}
        addc (8|M0)              r8.0<1>:ud    r41.0<0;1,0>:ud   r7.0<1;1,0>:ud   {AccWrEn,Compacted,I@1}
        add (8|M0)               r7.0<1>:d     r48.0<1;1,0>:d    13416:w              
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mad (8|M0)               r6.0<1>:f     r56.0<1;0>:f      r55.0<1;0>:f      r41.7<0>:f       {Compacted,F@5}
        add (8|M0)               r10.1<2>:ud   r9.0<1;1,0>:ud    r41.4<0;1,0>:ud  {I@1}
        mov (8|M0)               r10.0<2>:d    r8.0<1;1,0>:d                   
(W)     mad (1|M0)               r2.3<1>:f     r42.4<0;0>:f      r61.4<0;0>:f      r86.4<0>:f      
        send.ugm (8|M0)          r12      r10     null:0  0x0            0x04403580           {A@1,$5} // wr:2+0, rd:4; load.ugm.d32x4.a64
(W)     mov (1|M0)               r41.7<1>:f    r61.5<0;1,0>:f                  
(W)     mad (1|M0)               r2.3<1>:f     r2.3<0;0>:f       r41.7<0;0>:f      r86.5<0>:f       {F@1}
(~f1.0) sel (8|M0)               acc1.0<1>:f   r12.0<1;1,0>:f    0.0:f               {$5.dst}
(~f1.0) sel (8|M0)               acc3.0<1>:f   r13.0<1;1,0>:f    0.0:f              
(~f1.0) sel (8|M0)               acc2.0<1>:f   r14.0<1;1,0>:f    0.0:f              
(~f1.0) sel (8|M0)               acc0.0<1>:f   r15.0<1;1,0>:f    0.0:f              
(W)     cmp (8|M0)    (eq)f1.0   null<1>:f     r92.5<0;1,0>:f    -inf:f              
        mad (8|M0)               r11.0<1>:f    r3.0<1;0>:f       acc1.0<1;0>:f     r61.4<0>:f       {Compacted}
        mad (8|M0)               r10.0<1>:f    r4.0<1;0>:f       acc3.0<1;0>:f     r61.4<0>:f       {Compacted}
        mad (8|M0)               r104.0<1>:f   r5.0<1;0>:f       acc2.0<1;0>:f     r61.4<0>:f       {Compacted}
(f1.0)  mov (8|M0)               r7.0<1>:d     0:w                              
        mad (8|M0)               r96.0<1>:f    r6.0<1;0>:f       acc0.0<1;0>:f     r61.4<0>:f       {Compacted}
        addc (8|M0)              r106.0<1>:ud  r41.0<0;1,0>:ud   r7.0<1;1,0>:ud   {AccWrEn,Compacted,A@1}
        add (8|M0)               r105.0<1>:ud  acc0.0<1;1,0>:ud  r41.4<0;1,0>:ud 
(f1.0)  goto (8|M0)                          L5536                  L5536                
L5472:
        mov (8|M0)               r4.0<2>:d     r106.0<1;1,0>:d                  {I@3}
        mov (8|M0)               r4.1<2>:d     r105.0<1;1,0>:d                  {I@3}
        send.ugm (8|M0)          r32      r4      null:0  0x0            0x04403580           {A@1,$7} // wr:2+0, rd:4; load.ugm.d32x4.a64
        goto (8|M0)                          L5536                  L5600                
L5536:
        join (8|M0)                          L5600                                
L5552:
        mov (8|M0)               r32.0<1>:ud   0x0:ud                              {$7.dst}
        mov (8|M0)               r33.0<1>:ud   0x0:ud                             
        mov (8|M0)               r34.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r35.0<1>:f    0.0:f                               {Compacted}
L5600:
        join (8|M0)                          L6184                                
L5616:
(W)     cmp (8|M0)    (eq)f0.1   null<1>:f     r92.6<0;1,0>:f    -inf:f              
        add (8|M0)               r4.0<1>:d     r48.0<1;1,0>:d    14448:w               {$7.src}
        sync.nop                             null                             {Compacted,$7.dst}
        mad (8|M0)               r3.0<1>:f     r11.0<1;0>:f      r32.0<1;0>:f      r41.7<0>:f       {Compacted,I@4}
        mad (8|M0)               r6.0<1>:f     r10.0<1;0>:f      r33.0<1;0>:f      r41.7<0>:f       {Compacted,I@3}
(f0.1)  mov (8|M0)               r4.0<1>:d     0:w                              
        mad (8|M0)               r7.0<1>:f     r104.0<1;0>:f     r34.0<1;0>:f      r41.7<0>:f       {Compacted,F@5}
        addc (8|M0)              r5.0<1>:ud    r41.0<0;1,0>:ud   r4.0<1;1,0>:ud   {AccWrEn,Compacted,I@1}
        add (8|M0)               r4.0<1>:d     r48.0<1;1,0>:d    15480:w              
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
(W)     mad (1|M0)               r9.0<1>:f     r2.3<0;0>:f       r61.6<0;0>:f      r86.6<0>:f      
        add (8|M0)               r12.1<2>:ud   r8.0<1;1,0>:ud    r41.4<0;1,0>:ud  {I@1}
        mov (8|M0)               r12.0<2>:d    r5.0<1;1,0>:d                   
        mad (8|M0)               r10.0<1>:f    r96.0<1;0>:f      r35.0<1;0>:f      r41.7<0>:f       {Compacted,F@6}
        send.ugm (8|M0)          r14      r12     null:0  0x0            0x04403580           {A@1,$8} // wr:2+0, rd:4; load.ugm.d32x4.a64
(W)     mov (1|M0)               r2.3<1>:f     r61.7<0;1,0>:f                  
(W)     mad (1|M0)               r41.5<1>:f    r9.0<0;0>:f       r2.3<0;0>:f       r86.7<0>:f       {F@1}
(~f0.1) sel (8|M0)               acc1.0<1>:f   r14.0<1;1,0>:f    0.0:f               {$8.dst}
(~f0.1) sel (8|M0)               acc3.0<1>:f   r15.0<1;1,0>:f    0.0:f              
(~f0.1) sel (8|M0)               acc2.0<1>:f   r16.0<1;1,0>:f    0.0:f              
(~f0.1) sel (8|M0)               acc0.0<1>:f   r17.0<1;1,0>:f    0.0:f              
(W)     cmp (8|M0)    (eq)f0.1   null<1>:f     r92.7<0;1,0>:f    -inf:f              
        mad (8|M0)               r103.0<1>:f   r3.0<1;0>:f       acc1.0<1;0>:f     r61.6<0>:f       {Compacted}
        mad (8|M0)               r94.0<1>:f    r6.0<1;0>:f       acc3.0<1;0>:f     r61.6<0>:f       {Compacted}
        mad (8|M0)               r76.0<1>:f    r7.0<1;0>:f       acc2.0<1;0>:f     r61.6<0>:f       {Compacted}
(f0.1)  mov (8|M0)               r4.0<1>:d     0:w                              
        mad (8|M0)               r52.0<1>:f    r10.0<1;0>:f      acc0.0<1;0>:f     r61.6<0>:f       {Compacted}
        addc (8|M0)              r92.0<1>:ud   r41.0<0;1,0>:ud   r4.0<1;1,0>:ud   {AccWrEn,Compacted,A@1}
        add (8|M0)               r91.0<1>:ud   acc0.0<1;1,0>:ud  r41.4<0;1,0>:ud  {$13.dst}
(f0.1)  goto (8|M0)                          L6064                  L6064                
L6000:
        mov (8|M0)               r4.0<2>:d     r92.0<1;1,0>:d                   {I@3}
        mov (8|M0)               r4.1<2>:d     r91.0<1;1,0>:d                   {I@3}
        send.ugm (8|M0)          r108     r4      null:0  0x0            0x04403580           {A@1,$10} // wr:2+0, rd:4; load.ugm.d32x4.a64
        goto (8|M0)                          L6064                  L6128                
L6064:
        join (8|M0)                          L6128                                
L6080:
        mov (8|M0)               r108.0<1>:ud  0x0:ud                              {$10.dst}
        mov (8|M0)               r109.0<1>:ud  0x0:ud                             
        mov (8|M0)               r110.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r111.0<1>:f   0.0:f                               {Compacted}
L6128:
        join (8|M0)                          L6184                                
L6144:
        sync.nop                             null                             {Compacted,$10.dst}
        mad (8|M0)               r116.0<1>:f   r103.0<1;0>:f     r108.0<1;0>:f     r2.3<0>:f        {Compacted,I@3}
        mad (8|M0)               r117.0<1>:f   r94.0<1;0>:f      r109.0<1;0>:f     r2.3<0>:f        {Compacted,I@2}
        mad (8|M0)               r118.0<1>:f   r76.0<1;0>:f      r110.0<1;0>:f     r2.3<0>:f        {Compacted,F@4}
        mad (8|M0)               r119.0<1>:f   r52.0<1;0>:f      r111.0<1;0>:f     r2.3<0>:f        {Compacted,F@4}
L6184:
        join (8|M0)                          L6200                                
L6200:
        cmp (8|M0)    (ne)f1.1   r3.0<1>:f     r63.0<1;1,0>:f    -inf:f              
        sync.allrd                           ($4,$7,$10)                
(W)     mov (8|M0)               r4.0<1>:ud    0x0:uw                              {$2.src}
        mov (8|M0)               r4.0<1>:d     -r3.0<1;1,0>:d                   {F@1}
(W)     sel (4|M0)    (ge)f0.0   r2.3<1>:ud    r4.0<1;1,0>:ud    r4.4<1;1,0>:ud   {I@1}
(W)     sel (2|M0)    (ge)f0.0   r5.0<1>:ud    r2.3<1;1,0>:ud    r2.5<1;1,0>:ud   {I@1}
(W)     sel (1|M0)    (ge)f0.0   r6.0<1>:d     r5.0<0;1,0>:ud    r5.1<0;1,0>:ud   {I@1}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r6.0<0;1,0>:d     0:w               {I@1}
(f1.1)  goto (8|M0)                          L8504                  L8504                
L6344:
(W)     cmp (8|M0)    (eq)f0.0   null<1>:f     r63.0<0;1,0>:f    -inf:f              
        add (8|M0)               r4.0<1>:d     r48.0<1;1,0>:d    16512:w              
        add (8|M0)               acc0.0<1>:f   r63.0<1;1,0>:f    -r41.6<0;1,0>:f  {Compacted}
(f0.0)  mov (8|M0)               r4.0<1>:d     0:w                              
        mul (8|M0)               r3.0<1>:f     acc0.0<1;1,0>:f   1.442695e+00:f              
        addc (8|M0)              r5.0<1>:ud    r41.0<0;1,0>:ud   r4.0<1;1,0>:ud   {AccWrEn,Compacted,A@1}
        math.exp (8|M0)          r125.0<1>:f   r3.0<1;1,0>:f                    {$12}
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M0)               r4.0<1>:d     r48.0<1;1,0>:d    17544:w              
        add (8|M0)               r8.1<2>:ud    r6.0<1;1,0>:ud    r41.4<0;1,0>:ud  {I@2}
        mov (8|M0)               r8.0<2>:d     r5.0<1;1,0>:d                   
(W)     mad (1|M0)               r2.3<1>:f     r41.5<0;0>:f      r125.0<0;0>:f     r66.0<0>:f       {$12.dst}
        send.ugm (8|M0)          r10      r8      null:0  0x0            0x04403580           {A@1,$14} // wr:2+0, rd:4; load.ugm.d32x4.a64
(W)     mov (1|M0)               r41.7<1>:f    r125.1<0;1,0>:f                 
(W)     mad (1|M0)               r42.4<1>:f    r2.3<0;0>:f       r41.7<0;0>:f      r66.1<0>:f       {F@1}
(~f0.0) sel (8|M0)               acc0.0<1>:f   r10.0<1;1,0>:f    0.0:f               {$14.dst}
(~f0.0) sel (8|M0)               acc1.0<1>:f   r11.0<1;1,0>:f    0.0:f              
(~f0.0) sel (8|M0)               acc2.0<1>:f   r12.0<1;1,0>:f    0.0:f              
(~f0.0) sel (8|M0)               acc3.0<1>:f   r13.0<1;1,0>:f    0.0:f              
(W)     cmp (8|M0)    (eq)f0.0   null<1>:f     r63.1<0;1,0>:f    -inf:f              
        mad (8|M0)               r90.0<1>:f    r116.0<1;0>:f     acc0.0<1;0>:f     r125.0<0>:f      {Compacted,$13.dst}
        mad (8|M0)               r51.0<1>:f    r117.0<1;0>:f     acc1.0<1;0>:f     r125.0<0>:f      {Compacted}
        mad (8|M0)               r43.0<1>:f    r118.0<1;0>:f     acc2.0<1;0>:f     r125.0<0>:f      {Compacted}
(f0.0)  mov (8|M0)               r4.0<1>:d     0:w                              
        mad (8|M0)               r127.0<1>:f   r119.0<1;0>:f     acc3.0<1;0>:f     r125.0<0>:f      {Compacted}
        sync.nop                             null                             {Compacted,$11.dst}
        addc (8|M0)              r98.0<1>:ud   r41.0<0;1,0>:ud   r4.0<1;1,0>:ud   {AccWrEn,Compacted,A@1}
        add (8|M0)               r97.0<1>:ud   acc0.0<1;1,0>:ud  r41.4<0;1,0>:ud 
(f0.0)  goto (8|M0)                          L6800                  L6800                
L6736:
        mov (8|M0)               r4.0<2>:d     r98.0<1;1,0>:d                   {I@3}
        mov (8|M0)               r4.1<2>:d     r97.0<1;1,0>:d                   {I@3}
        send.ugm (8|M0)          r72      r4      null:0  0x0            0x04403580           {A@1,$0} // wr:2+0, rd:4; load.ugm.d32x4.a64
        goto (8|M0)                          L6800                  L6864                
L6800:
        join (8|M0)                          L6864                                
L6816:
        mov (8|M0)               r72.0<1>:ud   0x0:ud                              {$0.dst}
        mov (8|M0)               r73.0<1>:ud   0x0:ud                             
        mov (8|M0)               r74.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r75.0<1>:f    0.0:f                               {Compacted}
L6864:
        join (8|M0)                          L8504                                
L6880:
(W)     cmp (8|M0)    (eq)f1.1   null<1>:f     r63.2<0;1,0>:f    -inf:f              
        add (8|M0)               r7.0<1>:d     r48.0<1;1,0>:d    18576:w              
        sync.nop                             null                             {Compacted,$0.dst}
        mad (8|M0)               r3.0<1>:f     r90.0<1;0>:f      r72.0<1;0>:f      r41.7<0>:f       {Compacted,I@4}
        mad (8|M0)               r4.0<1>:f     r51.0<1;0>:f      r73.0<1;0>:f      r41.7<0>:f       {Compacted,I@3}
(f1.1)  mov (8|M0)               r7.0<1>:d     0:w                              
        mad (8|M0)               r5.0<1>:f     r43.0<1;0>:f      r74.0<1;0>:f      r41.7<0>:f       {Compacted,F@5}
        addc (8|M0)              r8.0<1>:ud    r41.0<0;1,0>:ud   r7.0<1;1,0>:ud   {AccWrEn,Compacted,I@1}
        add (8|M0)               r7.0<1>:d     r48.0<1;1,0>:d    19608:w              
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mad (8|M0)               r6.0<1>:f     r127.0<1;0>:f     r75.0<1;0>:f      r41.7<0>:f       {Compacted,F@5}
        add (8|M0)               r10.1<2>:ud   r9.0<1;1,0>:ud    r41.4<0;1,0>:ud  {I@1}
        mov (8|M0)               r10.0<2>:d    r8.0<1;1,0>:d                   
(W)     mad (1|M0)               r2.3<1>:f     r42.4<0;0>:f      r125.2<0;0>:f     r66.2<0>:f      
        send.ugm (8|M0)          r12      r10     null:0  0x0            0x04403580           {A@1,$1} // wr:2+0, rd:4; load.ugm.d32x4.a64
(W)     mov (1|M0)               r41.7<1>:f    r125.3<0;1,0>:f                 
(W)     mad (1|M0)               r42.4<1>:f    r2.3<0;0>:f       r41.7<0;0>:f      r66.3<0>:f       {F@1}
(~f1.1) sel (8|M0)               acc1.0<1>:f   r12.0<1;1,0>:f    0.0:f               {$1.dst}
(~f1.1) sel (8|M0)               acc3.0<1>:f   r13.0<1;1,0>:f    0.0:f              
(~f1.1) sel (8|M0)               acc2.0<1>:f   r14.0<1;1,0>:f    0.0:f              
(~f1.1) sel (8|M0)               acc0.0<1>:f   r15.0<1;1,0>:f    0.0:f              
(W)     cmp (8|M0)    (eq)f1.1   null<1>:f     r63.3<0;1,0>:f    -inf:f              
        mad (8|M0)               r70.0<1>:f    r3.0<1;0>:f       acc1.0<1;0>:f     r125.2<0>:f      {Compacted}
        mad (8|M0)               r67.0<1>:f    r4.0<1;0>:f       acc3.0<1;0>:f     r125.2<0>:f      {Compacted}
        mad (8|M0)               r50.0<1>:f    r5.0<1;0>:f       acc2.0<1;0>:f     r125.2<0>:f      {Compacted}
(f1.1)  mov (8|M0)               r7.0<1>:d     0:w                              
        mad (8|M0)               r17.0<1>:f    r6.0<1;0>:f       acc0.0<1;0>:f     r125.2<0>:f      {Compacted,$6.src}
        addc (8|M0)              r96.0<1>:ud   r41.0<0;1,0>:ud   r7.0<1;1,0>:ud   {AccWrEn,Compacted,A@1}
        add (8|M0)               r95.0<1>:ud   acc0.0<1;1,0>:ud  r41.4<0;1,0>:ud 
(f1.1)  goto (8|M0)                          L7328                  L7328                
L7264:
        mov (8|M0)               r4.0<2>:d     r96.0<1;1,0>:d                   {I@3}
        mov (8|M0)               r4.1<2>:d     r95.0<1;1,0>:d                   {I@3}
        send.ugm (8|M0)          r76      r4      null:0  0x0            0x04403580           {A@1,$3} // wr:2+0, rd:4; load.ugm.d32x4.a64
        goto (8|M0)                          L7328                  L7392                
L7328:
        join (8|M0)                          L7392                                
L7344:
        mov (8|M0)               r76.0<1>:ud   0x0:ud                              {$3.dst}
        mov (8|M0)               r77.0<1>:ud   0x0:ud                             
        mov (8|M0)               r78.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r79.0<1>:f    0.0:f                               {Compacted}
L7392:
        join (8|M0)                          L8504                                
L7408:
(W)     cmp (8|M0)    (eq)f1.0   null<1>:f     r63.4<0;1,0>:f    -inf:f              
        add (8|M0)               r7.0<1>:d     r48.0<1;1,0>:d    20640:w              
        sync.nop                             null                             {Compacted,$3.dst}
        mad (8|M0)               r3.0<1>:f     r70.0<1;0>:f      r76.0<1;0>:f      r41.7<0>:f       {Compacted,I@4}
        mad (8|M0)               r4.0<1>:f     r67.0<1;0>:f      r77.0<1;0>:f      r41.7<0>:f       {Compacted,I@3}
(f1.0)  mov (8|M0)               r7.0<1>:d     0:w                              
        mad (8|M0)               r5.0<1>:f     r50.0<1;0>:f      r78.0<1;0>:f      r41.7<0>:f       {Compacted,F@5}
        addc (8|M0)              r8.0<1>:ud    r41.0<0;1,0>:ud   r7.0<1;1,0>:ud   {AccWrEn,Compacted,I@1}
        add (8|M0)               r7.0<1>:d     r48.0<1;1,0>:d    21672:w              
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mad (8|M0)               r6.0<1>:f     r17.0<1;0>:f      r79.0<1;0>:f      r41.7<0>:f       {Compacted,F@5}
        add (8|M0)               r10.1<2>:ud   r9.0<1;1,0>:ud    r41.4<0;1,0>:ud  {I@1}
        mov (8|M0)               r10.0<2>:d    r8.0<1;1,0>:d                   
(W)     mad (1|M0)               r2.3<1>:f     r42.4<0;0>:f      r125.4<0;0>:f     r66.4<0>:f      
        send.ugm (8|M0)          r12      r10     null:0  0x0            0x04403580           {A@1,$4} // wr:2+0, rd:4; load.ugm.d32x4.a64
(W)     mov (1|M0)               r41.7<1>:f    r125.5<0;1,0>:f                 
(W)     mad (1|M0)               r2.3<1>:f     r2.3<0;0>:f       r41.7<0;0>:f      r66.5<0>:f       {F@1}
(~f1.0) sel (8|M0)               acc1.0<1>:f   r12.0<1;1,0>:f    0.0:f               {$4.dst}
(~f1.0) sel (8|M0)               acc3.0<1>:f   r13.0<1;1,0>:f    0.0:f              
(~f1.0) sel (8|M0)               acc2.0<1>:f   r14.0<1;1,0>:f    0.0:f              
(~f1.0) sel (8|M0)               acc0.0<1>:f   r15.0<1;1,0>:f    0.0:f              
(W)     cmp (8|M0)    (eq)f1.0   null<1>:f     r63.5<0;1,0>:f    -inf:f              
        mad (8|M0)               r87.0<1>:f    r3.0<1;0>:f       acc1.0<1;0>:f     r125.4<0>:f      {Compacted}
        mad (8|M0)               r86.0<1>:f    r4.0<1;0>:f       acc3.0<1;0>:f     r125.4<0>:f      {Compacted}
        mad (8|M0)               r59.0<1>:f    r5.0<1;0>:f       acc2.0<1;0>:f     r125.4<0>:f      {Compacted,$2.dst}
(f1.0)  mov (8|M0)               r7.0<1>:d     0:w                              
        mad (8|M0)               r49.0<1>:f    r6.0<1;0>:f       acc0.0<1;0>:f     r125.4<0>:f      {Compacted}
        addc (8|M0)              r94.0<1>:ud   r41.0<0;1,0>:ud   r7.0<1;1,0>:ud   {AccWrEn,Compacted,A@1}
        add (8|M0)               r93.0<1>:ud   acc0.0<1;1,0>:ud  r41.4<0;1,0>:ud 
(f1.0)  goto (8|M0)                          L7856                  L7856                
L7792:
        mov (8|M0)               r4.0<2>:d     r94.0<1;1,0>:d                   {I@3}
        mov (8|M0)               r4.1<2>:d     r93.0<1;1,0>:d                   {I@3}
        send.ugm (8|M0)          r44      r4      null:0  0x0            0x04403580           {A@1,$5} // wr:2+0, rd:4; load.ugm.d32x4.a64
        goto (8|M0)                          L7856                  L7920                
L7856:
        join (8|M0)                          L7920                                
L7872:
        mov (8|M0)               r44.0<1>:ud   0x0:ud                              {$5.dst}
        mov (8|M0)               r45.0<1>:ud   0x0:ud                             
        mov (8|M0)               r46.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r47.0<1>:f    0.0:f                               {Compacted}
L7920:
        join (8|M0)                          L8504                                
L7936:
(W)     cmp (8|M0)    (eq)f0.1   null<1>:f     r63.6<0;1,0>:f    -inf:f              
        add (8|M0)               r4.0<1>:d     r48.0<1;1,0>:d    22704:w               {$5.src}
        sync.nop                             null                             {Compacted,$5.dst}
        mad (8|M0)               r3.0<1>:f     r87.0<1;0>:f      r44.0<1;0>:f      r41.7<0>:f       {Compacted,I@4}
        mad (8|M0)               r6.0<1>:f     r86.0<1;0>:f      r45.0<1;0>:f      r41.7<0>:f       {Compacted,I@3}
(f0.1)  mov (8|M0)               r4.0<1>:d     0:w                              
        mad (8|M0)               r7.0<1>:f     r59.0<1;0>:f      r46.0<1;0>:f      r41.7<0>:f       {Compacted,F@5}
        addc (8|M0)              r5.0<1>:ud    r41.0<0;1,0>:ud   r4.0<1;1,0>:ud   {AccWrEn,Compacted,I@1}
        add (8|M0)               r4.0<1>:d     r48.0<1;1,0>:d    23736:w              
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mad (8|M0)               r10.0<1>:f    r49.0<1;0>:f      r47.0<1;0>:f      r41.7<0>:f       {Compacted,F@5}
        add (8|M0)               r12.1<2>:ud   r8.0<1;1,0>:ud    r41.4<0;1,0>:ud  {I@1}
        mov (8|M0)               r12.0<2>:d    r5.0<1;1,0>:d                   
(W)     mad (1|M0)               r9.0<1>:f     r2.3<0;0>:f       r125.6<0;0>:f     r66.6<0>:f      
        send.ugm (8|M0)          r14      r12     null:0  0x0            0x04403580           {A@1,$7} // wr:2+0, rd:4; load.ugm.d32x4.a64
(W)     mov (1|M0)               r2.3<1>:f     r125.7<0;1,0>:f                 
(W)     mad (1|M0)               r41.5<1>:f    r9.0<0;0>:f       r2.3<0;0>:f       r66.7<0>:f       {F@1}
(~f0.1) sel (8|M0)               acc1.0<1>:f   r14.0<1;1,0>:f    0.0:f               {$7.dst}
(~f0.1) sel (8|M0)               acc3.0<1>:f   r15.0<1;1,0>:f    0.0:f              
(~f0.1) sel (8|M0)               acc2.0<1>:f   r16.0<1;1,0>:f    0.0:f              
(~f0.1) sel (8|M0)               acc0.0<1>:f   r17.0<1;1,0>:f    0.0:f              
(W)     cmp (8|M0)    (eq)f0.1   null<1>:f     r63.7<0;1,0>:f    -inf:f              
        mad (8|M0)               r58.0<1>:f    r3.0<1;0>:f       acc1.0<1;0>:f     r125.6<0>:f      {Compacted}
        mad (8|M0)               r46.0<1>:f    r6.0<1;0>:f       acc3.0<1;0>:f     r125.6<0>:f      {Compacted}
        mad (8|M0)               r36.0<1>:f    r7.0<1;0>:f       acc2.0<1;0>:f     r125.6<0>:f      {Compacted}
(f0.1)  mov (8|M0)               r4.0<1>:d     0:w                              
        mad (8|M0)               r16.0<1>:f    r10.0<1;0>:f      acc0.0<1;0>:f     r125.6<0>:f      {Compacted}
        addc (8|M0)              r90.0<1>:ud   r41.0<0;1,0>:ud   r4.0<1;1,0>:ud   {AccWrEn,Compacted,A@1}
        add (8|M0)               r89.0<1>:ud   acc0.0<1;1,0>:ud  r41.4<0;1,0>:ud 
(f0.1)  goto (8|M0)                          L8384                  L8384                
L8320:
        mov (8|M0)               r4.0<2>:d     r90.0<1;1,0>:d                   {I@3}
        mov (8|M0)               r4.1<2>:d     r89.0<1;1,0>:d                   {I@3}
        send.ugm (8|M0)          r68      r4      null:0  0x0            0x04403580           {A@1,$8} // wr:2+0, rd:4; load.ugm.d32x4.a64
        goto (8|M0)                          L8384                  L8448                
L8384:
        join (8|M0)                          L8448                                
L8400:
        mov (8|M0)               r68.0<1>:ud   0x0:ud                              {$8.dst}
        mov (8|M0)               r69.0<1>:ud   0x0:ud                             
        mov (8|M0)               r70.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r71.0<1>:f    0.0:f                               {Compacted}
L8448:
        join (8|M0)                          L8504                                
L8464:
        sync.nop                             null                             {Compacted,$8.dst}
        mad (8|M0)               r116.0<1>:f   r58.0<1;0>:f      r68.0<1;0>:f      r2.3<0>:f        {Compacted,I@3}
        mad (8|M0)               r117.0<1>:f   r46.0<1;0>:f      r69.0<1;0>:f      r2.3<0>:f        {Compacted,I@2}
        mad (8|M0)               r118.0<1>:f   r36.0<1;0>:f      r70.0<1;0>:f      r2.3<0>:f        {Compacted,F@4}
        mad (8|M0)               r119.0<1>:f   r16.0<1;0>:f      r71.0<1;0>:f      r2.3<0>:f        {Compacted,F@4}
L8504:
        join (8|M0)                          L8520                                
L8520:
        cmp (8|M0)    (ne)f1.0   r3.0<1>:f     r60.0<1;1,0>:f    -inf:f              
        sync.allrd                           ($3,$5,$8)                
(W)     mov (8|M0)               r4.0<1>:ud    0x0:uw                              {$0.src}
        mov (8|M0)               r4.0<1>:d     -r3.0<1;1,0>:d                   {F@1}
(W)     sel (4|M0)    (ge)f0.0   r2.3<1>:ud    r4.0<1;1,0>:ud    r4.4<1;1,0>:ud   {I@1}
(W)     sel (2|M0)    (ge)f0.0   r5.0<1>:ud    r2.3<1;1,0>:ud    r2.5<1;1,0>:ud   {I@1}
(W)     sel (1|M0)    (ge)f0.0   r6.0<1>:d     r5.0<0;1,0>:ud    r5.1<0;1,0>:ud   {I@1}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r6.0<0;1,0>:d     0:w               {I@1}
(f1.0)  goto (8|M0)                          L10824                  L10824                
L8664:
(W)     cmp (8|M0)    (eq)f0.0   null<1>:f     r60.0<0;1,0>:f    -inf:f              
        add (8|M0)               r4.0<1>:d     r48.0<1;1,0>:d    24768:w              
        add (8|M0)               acc0.0<1>:f   r60.0<1;1,0>:f    -r41.6<0;1,0>:f  {Compacted}
(f0.0)  mov (8|M0)               r4.0<1>:d     0:w                              
        mul (8|M0)               r3.0<1>:f     acc0.0<1;1,0>:f   1.442695e+00:f              
        addc (8|M0)              r5.0<1>:ud    r41.0<0;1,0>:ud   r4.0<1;1,0>:ud   {AccWrEn,Compacted,A@1}
        math.exp (8|M0)          r120.0<1>:f   r3.0<1;1,0>:f                    {$11}
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M0)               r4.0<1>:d     r48.0<1;1,0>:d    25800:w              
        add (8|M0)               r8.1<2>:ud    r6.0<1;1,0>:ud    r41.4<0;1,0>:ud  {I@2}
        mov (8|M0)               r8.0<2>:d     r5.0<1;1,0>:d                   
(W)     mad (1|M0)               r2.3<1>:f     r41.5<0;0>:f      r120.0<0;0>:f     r62.0<0>:f       {$11.dst}
        send.ugm (8|M0)          r10      r8      null:0  0x0            0x04403580           {A@1,$12} // wr:2+0, rd:4; load.ugm.d32x4.a64
(W)     mov (1|M0)               r41.6<1>:f    r120.1<0;1,0>:f                 
(W)     mad (1|M0)               r41.7<1>:f    r2.3<0;0>:f       r41.6<0;0>:f      r62.1<0>:f       {F@1}
(~f0.0) sel (8|M0)               acc0.0<1>:f   r10.0<1;1,0>:f    0.0:f               {$12.dst}
(~f0.0) sel (8|M0)               acc1.0<1>:f   r11.0<1;1,0>:f    0.0:f              
(~f0.0) sel (8|M0)               acc2.0<1>:f   r12.0<1;1,0>:f    0.0:f              
(~f0.0) sel (8|M0)               acc3.0<1>:f   r13.0<1;1,0>:f    0.0:f              
(W)     cmp (8|M0)    (eq)f0.0   null<1>:f     r60.1<0;1,0>:f    -inf:f              
        mad (8|M0)               r31.0<1>:f    r116.0<1;0>:f     acc0.0<1;0>:f     r120.0<0>:f      {Compacted}
        mad (8|M0)               r126.0<1>:f   r117.0<1;0>:f     acc1.0<1;0>:f     r120.0<0>:f      {Compacted}
        mad (8|M0)               r121.0<1>:f   r118.0<1;0>:f     acc2.0<1;0>:f     r120.0<0>:f      {Compacted}
(f0.0)  mov (8|M0)               r4.0<1>:d     0:w                              
        mad (8|M0)               r104.0<1>:f   r119.0<1;0>:f     acc3.0<1;0>:f     r120.0<0>:f      {Compacted}
        sync.nop                             null                             {Compacted,$13.dst}
        addc (8|M0)              r88.0<1>:ud   r41.0<0;1,0>:ud   r4.0<1;1,0>:ud   {AccWrEn,Compacted,A@1}
        add (8|M0)               r87.0<1>:ud   acc0.0<1;1,0>:ud  r41.4<0;1,0>:ud 
(f0.0)  goto (8|M0)                          L9120                  L9120                
L9056:
        mov (8|M0)               r4.0<2>:d     r88.0<1;1,0>:d                   {I@3}
        mov (8|M0)               r4.1<2>:d     r87.0<1;1,0>:d                   {I@3}
        send.ugm (8|M0)          r100     r4      null:0  0x0            0x04403580           {A@1,$14} // wr:2+0, rd:4; load.ugm.d32x4.a64
        goto (8|M0)                          L9120                  L9184                
L9120:
        join (8|M0)                          L9184                                
L9136:
        mov (8|M0)               r100.0<1>:ud  0x0:ud                              {$14.dst}
        mov (8|M0)               r101.0<1>:ud  0x0:ud                             
        mov (8|M0)               r102.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r103.0<1>:f   0.0:f                               {Compacted}
L9184:
        join (8|M0)                          L10824                                
L9200:
(W)     cmp (8|M0)    (eq)f1.1   null<1>:f     r60.2<0;1,0>:f    -inf:f              
        add (8|M0)               r7.0<1>:d     r48.0<1;1,0>:d    26832:w              
        sync.nop                             null                             {Compacted,$14.dst}
        mad (8|M0)               r3.0<1>:f     r31.0<1;0>:f      r100.0<1;0>:f     r41.6<0>:f       {Compacted,I@4}
        mad (8|M0)               r4.0<1>:f     r126.0<1;0>:f     r101.0<1;0>:f     r41.6<0>:f       {Compacted,I@3}
(f1.1)  mov (8|M0)               r7.0<1>:d     0:w                              
        mad (8|M0)               r5.0<1>:f     r121.0<1;0>:f     r102.0<1;0>:f     r41.6<0>:f       {Compacted,F@5}
        addc (8|M0)              r8.0<1>:ud    r41.0<0;1,0>:ud   r7.0<1;1,0>:ud   {AccWrEn,Compacted,I@1}
        add (8|M0)               r7.0<1>:d     r48.0<1;1,0>:d    27864:w              
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mad (8|M0)               r6.0<1>:f     r104.0<1;0>:f     r103.0<1;0>:f     r41.6<0>:f       {Compacted,F@5}
        add (8|M0)               r10.1<2>:ud   r9.0<1;1,0>:ud    r41.4<0;1,0>:ud  {I@1}
        mov (8|M0)               r10.0<2>:d    r8.0<1;1,0>:d                   
(W)     mad (1|M0)               r2.3<1>:f     r41.7<0;0>:f      r120.2<0;0>:f     r62.2<0>:f      
        send.ugm (8|M0)          r12      r10     null:0  0x0            0x04403580           {A@1,$0} // wr:2+0, rd:4; load.ugm.d32x4.a64
(W)     mov (1|M0)               r41.6<1>:f    r120.3<0;1,0>:f                 
(W)     mad (1|M0)               r41.7<1>:f    r2.3<0;0>:f       r41.6<0;0>:f      r62.3<0>:f       {F@1}
(~f1.1) sel (8|M0)               acc1.0<1>:f   r12.0<1;1,0>:f    0.0:f               {$0.dst}
(~f1.1) sel (8|M0)               acc3.0<1>:f   r13.0<1;1,0>:f    0.0:f              
(~f1.1) sel (8|M0)               acc2.0<1>:f   r14.0<1;1,0>:f    0.0:f              
(~f1.1) sel (8|M0)               acc0.0<1>:f   r15.0<1;1,0>:f    0.0:f              
(W)     cmp (8|M0)    (eq)f1.1   null<1>:f     r60.3<0;1,0>:f    -inf:f              
        mad (8|M0)               r14.0<1>:f    r4.0<1;0>:f       acc3.0<1;0>:f     r120.2<0>:f      {Compacted}
        mad (8|M0)               r15.0<1>:f    r3.0<1;0>:f       acc1.0<1;0>:f     r120.2<0>:f      {Compacted}
        mad (8|M0)               r124.0<1>:f   r5.0<1;0>:f       acc2.0<1;0>:f     r120.2<0>:f      {Compacted}
(f1.1)  mov (8|M0)               r7.0<1>:d     0:w                              
        mad (8|M0)               r112.0<1>:f   r6.0<1;0>:f       acc0.0<1;0>:f     r120.2<0>:f      {Compacted,$15.dst}
        addc (8|M0)              r86.0<1>:ud   r41.0<0;1,0>:ud   r7.0<1;1,0>:ud   {AccWrEn,Compacted,A@1}
        add (8|M0)               r85.0<1>:ud   acc0.0<1;1,0>:ud  r41.4<0;1,0>:ud 
(f1.1)  goto (8|M0)                          L9648                  L9648                
L9584:
        mov (8|M0)               r4.0<2>:d     r86.0<1;1,0>:d                   {I@3}
        mov (8|M0)               r4.1<2>:d     r85.0<1;1,0>:d                   {I@3}
        send.ugm (8|M0)          r104     r4      null:0  0x0            0x04403580           {A@1,$1} // wr:2+0, rd:4; load.ugm.d32x4.a64
        goto (8|M0)                          L9648                  L9712                
L9648:
        join (8|M0)                          L9712                                
L9664:
        mov (8|M0)               r104.0<1>:ud  0x0:ud                              {$1.dst}
        mov (8|M0)               r105.0<1>:ud  0x0:ud                             
        mov (8|M0)               r106.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r107.0<1>:f   0.0:f                               {Compacted}
L9712:
        join (8|M0)                          L10824                                
L9728:
(W)     cmp (8|M0)    (eq)f1.0   null<1>:f     r60.4<0;1,0>:f    -inf:f              
        add (8|M0)               r7.0<1>:d     r48.0<1;1,0>:d    28896:w              
        sync.nop                             null                             {Compacted,$1.dst}
        mad (8|M0)               r3.0<1>:f     r15.0<1;0>:f      r104.0<1;0>:f     r41.6<0>:f       {Compacted,I@4}
        mad (8|M0)               r4.0<1>:f     r14.0<1;0>:f      r105.0<1;0>:f     r41.6<0>:f       {Compacted,I@3}
(f1.0)  mov (8|M0)               r7.0<1>:d     0:w                              
        mad (8|M0)               r5.0<1>:f     r124.0<1;0>:f     r106.0<1;0>:f     r41.6<0>:f       {Compacted,F@5}
        addc (8|M0)              r8.0<1>:ud    r41.0<0;1,0>:ud   r7.0<1;1,0>:ud   {AccWrEn,Compacted,I@1}
        add (8|M0)               r7.0<1>:d     r48.0<1;1,0>:d    29928:w              
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mad (8|M0)               r6.0<1>:f     r112.0<1;0>:f     r107.0<1;0>:f     r41.6<0>:f       {Compacted,F@5}
        add (8|M0)               r10.1<2>:ud   r9.0<1;1,0>:ud    r41.4<0;1,0>:ud  {I@1}
        mov (8|M0)               r10.0<2>:d    r8.0<1;1,0>:d                   
(W)     mad (1|M0)               r2.3<1>:f     r41.7<0;0>:f      r120.4<0;0>:f     r62.4<0>:f      
        send.ugm (8|M0)          r12      r10     null:0  0x0            0x04403580           {A@1,$2} // wr:2+0, rd:4; load.ugm.d32x4.a64
(W)     mov (1|M0)               r41.6<1>:f    r120.5<0;1,0>:f                 
(W)     mad (1|M0)               r2.3<1>:f     r2.3<0;0>:f       r41.6<0;0>:f      r62.5<0>:f       {F@1}
(~f1.0) sel (8|M0)               acc1.0<1>:f   r12.0<1;1,0>:f    0.0:f               {$2.dst}
(~f1.0) sel (8|M0)               acc3.0<1>:f   r13.0<1;1,0>:f    0.0:f              
(~f1.0) sel (8|M0)               acc2.0<1>:f   r14.0<1;1,0>:f    0.0:f              
(~f1.0) sel (8|M0)               acc0.0<1>:f   r15.0<1;1,0>:f    0.0:f              
(W)     cmp (8|M0)    (eq)f1.0   null<1>:f     r60.5<0;1,0>:f    -inf:f              
        mad (8|M0)               r30.0<1>:f    r3.0<1;0>:f       acc1.0<1;0>:f     r120.4<0>:f      {Compacted}
        mad (8|M0)               r12.0<1>:f    r5.0<1;0>:f       acc2.0<1;0>:f     r120.4<0>:f      {Compacted}
        mad (8|M0)               r123.0<1>:f   r6.0<1;0>:f       acc0.0<1;0>:f     r120.4<0>:f      {Compacted}
(f1.0)  mov (8|M0)               r7.0<1>:d     0:w                              
        mad (8|M0)               r18.0<1>:f    r4.0<1;0>:f       acc3.0<1;0>:f     r120.4<0>:f      {Compacted}
        addc (8|M0)              r84.0<1>:ud   r41.0<0;1,0>:ud   r7.0<1;1,0>:ud   {AccWrEn,Compacted,A@1}
        add (8|M0)               r83.0<1>:ud   acc0.0<1;1,0>:ud  r41.4<0;1,0>:ud  {$9.dst}
(f1.0)  goto (8|M0)                          L10176                  L10176                
L10112:
        mov (8|M0)               r4.0<2>:d     r84.0<1;1,0>:d                   {A@1}
        mov (8|M0)               r4.1<2>:d     r83.0<1;1,0>:d                   {I@3}
        send.ugm (8|M0)          r68      r4      null:0  0x0            0x04403580           {A@1,$8} // wr:2+0, rd:4; load.ugm.d32x4.a64
        goto (8|M0)                          L10176                  L10240                
L10176:
        join (8|M0)                          L10240                                
L10192:
        mov (8|M0)               r68.0<1>:ud   0x0:ud                              {$8.dst}
        mov (8|M0)               r69.0<1>:ud   0x0:ud                             
        mov (8|M0)               r70.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r71.0<1>:f    0.0:f                               {Compacted}
L10240:
        join (8|M0)                          L10824                                
L10256:
(W)     cmp (8|M0)    (eq)f0.1   null<1>:f     r60.6<0;1,0>:f    -inf:f              
        add (8|M0)               r4.0<1>:d     r48.0<1;1,0>:d    30960:w               {$8.src}
        sync.nop                             null                             {Compacted,$8.dst}
        mad (8|M0)               r7.0<1>:f     r12.0<1;0>:f      r70.0<1;0>:f      r41.6<0>:f       {Compacted,F@3}
        mad (8|M0)               r3.0<1>:f     r30.0<1;0>:f      r68.0<1;0>:f      r41.6<0>:f       {Compacted,I@4}
(f0.1)  mov (8|M0)               r4.0<1>:d     0:w                              
        mad (8|M0)               r6.0<1>:f     r18.0<1;0>:f      r69.0<1;0>:f      r41.6<0>:f       {Compacted,I@4}
        addc (8|M0)              r5.0<1>:ud    r41.0<0;1,0>:ud   r4.0<1;1,0>:ud   {AccWrEn,Compacted,I@1}
        add (8|M0)               r4.0<1>:d     r48.0<1;1,0>:d    31992:w              
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mad (8|M0)               r10.0<1>:f    r123.0<1;0>:f     r71.0<1;0>:f      r41.6<0>:f       {Compacted,F@5}
        add (8|M0)               r12.1<2>:ud   r8.0<1;1,0>:ud    r41.4<0;1,0>:ud  {A@1}
        mov (8|M0)               r12.0<2>:d    r5.0<1;1,0>:d                   
(W)     mad (1|M0)               r9.0<1>:f     r2.3<0;0>:f       r120.6<0;0>:f     r62.6<0>:f      
        send.ugm (8|M0)          r14      r12     null:0  0x0            0x04403580           {A@1,$4} // wr:2+0, rd:4; load.ugm.d32x4.a64
(W)     mov (1|M0)               r2.3<1>:f     r120.7<0;1,0>:f                 
(W)     mad (1|M0)               r41.5<1>:f    r9.0<0;0>:f       r2.3<0;0>:f       r62.7<0>:f       {F@1}
(~f0.1) sel (8|M0)               acc1.0<1>:f   r14.0<1;1,0>:f    0.0:f               {$4.dst}
(~f0.1) sel (8|M0)               acc3.0<1>:f   r15.0<1;1,0>:f    0.0:f              
(~f0.1) sel (8|M0)               acc2.0<1>:f   r16.0<1;1,0>:f    0.0:f              
(~f0.1) sel (8|M0)               acc0.0<1>:f   r17.0<1;1,0>:f    0.0:f              
(W)     cmp (8|M0)    (eq)f0.1   null<1>:f     r60.7<0;1,0>:f    -inf:f              
        mad (8|M0)               r11.0<1>:f    r3.0<1;0>:f       acc1.0<1;0>:f     r120.6<0>:f      {Compacted}
        mad (8|M0)               r122.0<1>:f   r6.0<1;0>:f       acc3.0<1;0>:f     r120.6<0>:f      {Compacted}
        mad (8|M0)               r119.0<1>:f   r7.0<1;0>:f       acc2.0<1;0>:f     r120.6<0>:f      {Compacted}
(f0.1)  mov (8|M0)               r4.0<1>:d     0:w                              
        mad (8|M0)               r111.0<1>:f   r10.0<1;0>:f      acc0.0<1;0>:f     r120.6<0>:f      {Compacted,$10.dst}
        addc (8|M0)              r82.0<1>:ud   r41.0<0;1,0>:ud   r4.0<1;1,0>:ud   {AccWrEn,Compacted,A@1}
        add (8|M0)               r81.0<1>:ud   acc0.0<1;1,0>:ud  r41.4<0;1,0>:ud 
(f0.1)  goto (8|M0)                          L10704                  L10704                
L10640:
        mov (8|M0)               r4.0<2>:d     r82.0<1;1,0>:d                   {I@3}
        mov (8|M0)               r4.1<2>:d     r81.0<1;1,0>:d                   {I@3}
        send.ugm (8|M0)          r64      r4      null:0  0x0            0x04403580           {A@1,$5} // wr:2+0, rd:4; load.ugm.d32x4.a64
        goto (8|M0)                          L10704                  L10768                
L10704:
        join (8|M0)                          L10768                                
L10720:
        mov (8|M0)               r64.0<1>:ud   0x0:ud                              {$5.dst}
        mov (8|M0)               r65.0<1>:ud   0x0:ud                             
        mov (8|M0)               r66.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r67.0<1>:f    0.0:f                               {Compacted}
L10768:
        join (8|M0)                          L10824                                
L10784:
        sync.nop                             null                             {Compacted,$5.dst}
        mad (8|M0)               r116.0<1>:f   r11.0<1;0>:f      r64.0<1;0>:f      r2.3<0>:f        {Compacted,I@3}
        mad (8|M0)               r117.0<1>:f   r122.0<1;0>:f     r65.0<1;0>:f      r2.3<0>:f        {Compacted,I@2}
        mad (8|M0)               r118.0<1>:f   r119.0<1;0>:f     r66.0<1;0>:f      r2.3<0>:f        {Compacted,F@4}
        mad (8|M0)               r119.0<1>:f   r111.0<1;0>:f     r67.0<1;0>:f      r2.3<0>:f        {Compacted,F@4}
L10824:
        join (8|M0)                          L10840                                
L10840:
        mul (8|M0)               r7.0<1>:f     r26.0<1;1,0>:f    -1.442695e+00:f               {$6.dst}
        mul (8|M0)               r8.0<1>:f     r27.0<1;1,0>:f    -1.442695e+00:f              
        mul (8|M0)               r9.0<1>:f     r28.0<1;1,0>:f    -1.442695e+00:f              
        mul (8|M0)               r10.0<1>:f    r29.0<1;1,0>:f    -1.442695e+00:f              
        math.exp (8|M0)          r11.0<1>:f    r7.0<1;1,0>:f                    {@4,$7}
        math.exp (8|M0)          r12.0<1>:f    r8.0<1;1,0>:f                    {@3,$10}
(W)     add (1|M0)               r41.4<1>:d    r2.2<0;1,0>:d     r41.2<0;1,0>:d  
        math.exp (8|M0)          r13.0<1>:f    r9.0<1;1,0>:f                    {@2,$11}
        add (8|M0)               r11.0<1>:f    r11.0<1;1,0>:f    1.0:f               {Compacted,$7.dst}
        math.exp (8|M0)          r14.0<1>:f    r10.0<1;1,0>:f                   {@2,$12}
        add (8|M0)               r12.0<1>:f    r12.0<1;1,0>:f    1.0:f               {Compacted,$10.dst}
(W)     shl (1|M0)               r41.2<1>:d    r2.1<0;1,0>:d     3:w              
        add (8|M0)               r13.0<1>:f    r13.0<1;1,0>:f    1.0:f               {Compacted,$11.dst}
        add (8|M0)               r14.0<1>:f    r14.0<1;1,0>:f    1.0:f               {Compacted,$12.dst}
        sync.nop                             null                             {Compacted,I@1}
(W)     math.inv (1|M0)          r2.1<1>:f     r41.5<0;1,0>:f                   {$13}
        math.inv (8|M0)          r11.0<1>:f    r11.0<1;1,0>:f                   {@4,$15}
        math.inv (8|M0)          r12.0<1>:f    r12.0<1;1,0>:f                   {@3,$0}
        mul (8|M0)               acc0.0<1>:f   r116.0<1;1,0>:f   r2.1<0;1,0>:f    {Compacted,$13.dst}
        math.inv (8|M0)          r13.0<1>:f    r13.0<1;1,0>:f                   {@3,$2}
        mul (8|M0)               acc1.0<1>:f   r117.0<1;1,0>:f   r2.1<0;1,0>:f    {Compacted}
        math.inv (8|M0)          r14.0<1>:f    r14.0<1;1,0>:f                   {@3,$4}
        mul (8|M0)               acc2.0<1>:f   r118.0<1;1,0>:f   r2.1<0;1,0>:f    {Compacted}
        mul (8|M0)               acc3.0<1>:f   r119.0<1;1,0>:f   r2.1<0;1,0>:f    {Compacted}
        sync.nop                             null                             {Compacted,$15.dst}
        mul (8|M0)               r80.0<1>:f    acc0.0<1;1,0>:f   r11.0<1;1,0>:f   {Compacted,$9.dst}
        sync.nop                             null                             {Compacted,$0.dst}
        mul (8|M0)               r79.0<1>:f    acc1.0<1;1,0>:f   r12.0<1;1,0>:f   {Compacted,$3.dst}
        mul (8|M0)               r78.0<1>:f    acc2.0<1;1,0>:f   r13.0<1;1,0>:f   {Compacted,$2.dst}
        mul (8|M0)               r77.0<1>:f    acc3.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted,$4.dst}
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   (abs)r80.0<1;1,0>:f  (abs)r79.0<1;1,0>:f {Compacted,F@3}
        sel (8|M0)    (ge)f0.0   acc1.0<1>:f   (abs)r78.0<1;1,0>:f  (abs)r77.0<1;1,0>:f {Compacted,F@2}
(W)     mov (8|M0)               r9.0<1>:f     -inf:f                               {Compacted}
        sel (8|M0)    (ge)f0.0   r9.0<1>:f     acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
(W)     shl (1|M0)               r41.7<1>:d    r41.3<0;1,0>:d    3:w              
(W)     mov (4|M0)               r10.0<1>:ud   r9.4<1;1,0>:ud                   {F@1}
(W)     add (1|M0)               r41.6<1>:d    r41.7<0;1,0>:d    r41.1<0;1,0>:d   {I@2}
(W)     sel (4|M0)    (ge)f0.0   r15.0<1>:f    r9.0<1;1,0>:f     r10.0<1;1,0>:f   {I@2}
(W)     mov (2|M0)               r16.0<1>:ud   r15.2<1;1,0>:ud                  {F@1}
(W)     sel (2|M0)    (ge)f0.0   r17.0<1>:f    r15.0<1;1,0>:f    r16.0<1;1,0>:f   {I@1}
(W)     sel (1|M0)    (ge)f0.0   r41.3<1>:f    r17.0<0;1,0>:f    r17.1<0;1,0>:f   {F@1}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:f     r41.3<0;1,0>:f    0.0:f               {F@1}
(~f0.1) goto (8|M0)                          L11432                  L11432                
L11384:
(W)     math.inv (1|M0)          r2.1<1>:f     r41.3<0;1,0>:f                   {$6}
(W)     mul (1|M0)               r41.0<1>:f    r2.1<0;1,0>:f     32767.0:f               {$6.dst}
        goto (8|M0)                          L11432                  L11456                
L11432:
        join (8|M0)                          L11456                                
L11448:
(W)     mov (1|M0)               r41.0<1>:f    0.0:f                               {Compacted}
L11456:
        join (8|M0)                          L11472                                
L11472:
        cmp (8|M0)    (eq)f0.0   null<1>:w     r42.0<1;1,0>:w    0:w              
(~f0.0) goto (8|M0)                          L11664                  L11664                
L11504:
(W)     mul (1|M0)               acc0.0<1>:d   r41.6<0;1,0>:d    r2.0<0;1,0>:uw   {Compacted}
(W)     mach (1|M0)              r3.0<1>:d     r41.6<0;1,0>:d    r2.0<0;1,0>:d    {Compacted}
        sync.allrd                           ($1,$5,$8)                
(W)     mul (1|M0)               r4.0<1>:f     r41.3<0;1,0>:f    3.051851e-05:f               {$14.src}
(W)     add (1|M0)               r2.1<1>:d     r3.0<0;1,0>:d     r41.4<0;1,0>:d   {A@1}
(W)     shl (1|M0)               r2.2<1>:d     r2.1<0;1,0>:d     2:w               {I@1}
(W)     shr (1|M0)               r4.1<1>:ud    r2.1<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r5.0<1>:ud    r2.2<0;1,0>:ud    r1.4<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r8.0<2>:f     r5.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r8.1<2>:ud    r6.0<0;0>:ud      r4.1<0;0>:ud      r1.5<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r8      r4:1    0x0            0x02008584           {A@1,$7} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L11664:
        join (8|M0)                          L11680                                
L11680:
(W)     shr (1|M0)               r15.1<1>:ud   r41.4<0;1,0>:ud   3:w              
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r41.4<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r15.0<1>:d    r2.0<0;1,0>:d     r41.2<0;1,0>:d   {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r15.1<0;1,0>:d    r41.4<0;1,0>:uw  {I@3}
        mul (8|M0)               acc2.0<1>:f   r80.0<1;1,0>:f    r41.0<0;1,0>:f   {Compacted}
        mul (8|M0)               acc3.0<1>:f   r79.0<1;1,0>:f    r41.0<0;1,0>:f   {Compacted}
(W)     mach (1|M0)              r16.0<1>:d    r15.1<0;1,0>:d    r41.2<0;1,0>:d  
        mul (8|M0)               acc0.0<1>:f   r78.0<1;1,0>:f    r41.0<0;1,0>:f   {Compacted,A@1}
        rnde (8|M0)              r7.0<1>:f     acc2.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r9.0<1>:f     acc3.0<1;1,0>:f                  {Compacted}
(W)     add3 (1|M0)              r3.0<1>:d     r16.0<0;0>:d      r41.7<0;0>:d      r41.1<0>:d      
        sync.allrd                           ($1,$5,$7,$8)                
(W)     shl (1|M0)               r4.0<1>:d     r41.4<0;1,0>:d    3:w               {Compacted,$14.src}
        rnde (8|M0)              r11.0<1>:f    acc0.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r8.0<1>:d     r7.0<1;1,0>:f                    {Compacted,F@3}
(W)     and (1|M0)               r5.0<1>:d     r4.0<0;1,0>:d     56:w               {Compacted,I@2}
(W)     shl (1|M0)               r7.0<1>:d     r3.0<0;1,0>:d     7:w               {Compacted}
        mul (8|M0)               acc0.0<1>:f   r77.0<1;1,0>:f    r41.0<0;1,0>:f   {Compacted}
        mov (8|M0)               r10.0<1>:d    r9.0<1;1,0>:f                    {Compacted,F@3}
(W)     add3 (1|M0)              r9.0<1>:d     r15.0<0;0>:d      r7.0<0;0>:d       r5.0<0>:d        {I@2}
        rnde (8|M0)              r13.0<1>:f    acc0.0<1;1,0>:f                  {Compacted}
(W)     shl (1|M0)               r6.0<1>:d     r9.0<0;1,0>:d     2:w               {Compacted,I@1}
        mov (8|M0)               r12.0<1>:d    r11.0<1;1,0>:f                   {Compacted,F@3}
(W)     addc (1|M0)              r11.0<1>:ud   r6.0<0;1,0>:ud    r1.4<0;1,0>:ud   {AccWrEn,A@1}
        mov (8|M0)               r14.0<1>:d    r13.0<1;1,0>:f                   {Compacted}
(W)     shr (1|M0)               r13.0<1>:ud   r9.0<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r9.0<1>:ud    r11.0<0;1,0>:ud   0x100:ud              {AccWrEn,I@4}
        shr (8|M0)               r16.0<1>:ud   r8.0<1;1,0>:ud    8:w              
        shr (8|M0)               r3.0<1>:ud    r10.0<1;1,0>:ud   8:w              
        shr (8|M0)               r17.0<1>:ud   r12.0<1;1,0>:ud   8:w              
        shr (8|M0)               r4.0<1>:ud    r14.0<1;1,0>:ud   8:w               {I@7}
(W)     add3 (1|M0)              r11.1<1>:ud   r2.0<0;0>:ud      r13.0<0;0>:ud     r1.5<0>:ud       {I@6}
(W)     mov (1|M0)               r13.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r11.2<2>:d    r11.0<0;1,0>:d                  
(W)     mov (1|M0)               r9.2<2>:d     r9.0<0;1,0>:d                    {I@7}
        mov (8|M0)               r5.0<4>:b     r16.0<1;1,0>:d                   {I@7}
        mov (8|M0)               r7.0<4>:b     r17.0<1;1,0>:d                   {I@7}
        mov (8|M0)               r6.0<4>:b     r4.0<1;1,0>:d                    {I@7}
(W)     mov (1|M0)               r11.3<2>:d    r11.1<0;1,0>:d                   {I@7}
(W)     add (1|M0)               r9.3<2>:ud    r13.0<0;1,0>:ud   r11.1<0;1,0>:ud  {I@7}
        mov (8|M0)               r5.1<4>:b     r3.0<1;1,0>:d                   
        mov (8|M0)               r4.0<4>:b     r14.0<1;1,0>:d                  
        mov (8|M0)               r3.0<4>:b     r12.0<1;1,0>:d                  
(W)     mov (8|M0)               r127.0<1>:f   r40.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r15.0<4>:b    r8.0<1;1,0>:d                   
(W)     mov (2|M0)               r2.0<1>:ud    r11.2<1;1,0>:ud                  {I@6}
        mov (8|M0)               r5.2<4>:b     r7.0<4;1,0>:b                   
        mov (8|M0)               r15.1<4>:b    r10.0<1;1,0>:d                  
        mov (8|M0)               r5.3<4>:b     r6.0<4;1,0>:b                   
        mov (8|M0)               r15.2<4>:b    r3.0<4;1,0>:b                    {I@6}
(W)     mov (2|M0)               r6.0<1>:ud    r9.2<1;1,0>:ud                  
        mov (8|M0)               r15.3<4>:b    r4.0<4;1,0>:b                   
(W)     send.ugm (1|M0)          null     r2      r5:1    0x0            0x0200B784           {A@4,$9} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(W)     send.ugm (1|M0)          null     r6      r15:1   0x0            0x0200B784           {A@1,$10} // wr:1+1, rd:0; store.ugm.d64x4t.a64
        sync.nop                             null                             {Compacted,F@1}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT} // wr:1+0, rd:0; end of thread
L12416:
(W)     mov (16|M0)              null<1>:ud    0xA5A0347:ud                             
(W)     mov (16|M0)              null<1>:ud    0xDB1232F7:ud                             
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
