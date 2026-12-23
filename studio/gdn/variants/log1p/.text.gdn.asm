L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x022843FD           {A@1,$0} // wr:1h+0, rd:2; oword aligned block read x4
(W)     mov (8|M0)               r48.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     addc (1|M0)              r4.0<1>:ud    r3.0<0;1,0>:ud    0x4:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r4.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r5.0<0;1,0>:ud    r3.1<0;1,0>:ud   {I@1}
(W)     send.ugm (1|M0)          r49      r6      null:0  0x0            0x02108580           {A@1,$1} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r49.0<0;1,0>:d    0:w               {$1.dst}
(f0.1)  goto (8|M0)                          L5144                  L5144                
L208:
(W)     shl (1|M0)               r49.3<1>:d    r3.3<0;1,0>:d     8:w               {Compacted}
(W)     shl (1|M0)               r49.4<1>:d    r3.2<0;1,0>:d     7:w              
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r3.3<0;1,0>:d     0:w              
(W)     shl (1|M0)               r3.5<1>:d     r48.1<0;1,0>:d    4:w              
(W)     add (1|M0)               r49.5<1>:d    r49.3<0;1,0>:d    r49.4<0;1,0>:d   {I@3}
(W)     mov (1|M0)               r49.1<1>:d    r48.6<0;1,0>:d                  
(W)     mov (8|M0)               r50.0<1>:w    0x76543210:v                              
(W)     add (1|M0)               r49.2<1>:d    r48.8<0;1,0>:ub   r3.5<0;1,0>:d    {I@4}
(W)     shr (1|M0)               r49.6<1>:ud   r49.5<0;1,0>:ud   2:w               {I@4}
(~f0.0) goto (8|M0)                          L392                  L392                
L360:
(W)     mov (1|M0)               r49.7<1>:d    -32:w                              
        goto (8|M0)                          L392                  L784                
L392:
        join (8|M0)                          L784                                
L408:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r4.0<1>:f     r3.3<0;1,0>:ud                   {Compacted,A@1}
(W)     mov (1|M0)               r6.0<1>:f     0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r4.2<1>:f     r4.0<0;1,0>:f                    {@2,$2}
(W)     mov (1|M0)               r4.1<1>:f     r49.1<0;1,0>:ud                  {Compacted,I@7}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     mad (1|M0)               r5.0<1>:f     r4.2<0;0>:f       r6.0<0;0>:f       r4.2<0>:f        {F@2}
(W)     mov (1|M0)               r3.5<1>:ud    r4.0<0;1,0>:f                   
(W)     mov (1|M0)               r5.2<1>:ud    r4.1<0;1,0>:f                    {F@2}
(W)     mul (1|M0)               r5.1<1>:f     r4.1<0;1,0>:f     r5.0<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r4.4<1>:d     r3.3<0;1,0>:d     -r3.5<0;1,0>:d   {I@2}
(W)     add (1|M0)               r4.5<1>:d     r49.1<0;1,0>:d    -r5.2<0;1,0>:d   {I@2}
(W)     mov (1|M0)               r7.0<1>:ud    r5.1<0;1,0>:f                    {F@1}
(W)     mov (1|M0)               r8.0<1>:f     r4.4<0;1,0>:ud                   {Compacted,I@3}
(W)     mov (1|M0)               r8.1<1>:f     r4.5<0;1,0>:ud                   {I@2}
(W)     mov (1|M0)               r7.1<1>:f     r7.0<0;1,0>:ud                   {Compacted,I@1}
(W)     mad (1|M0)               r3.5<1>:f     r4.1<0;0>:f       r7.1<0;0>:f       -r4.0<0>:f       {F@1}
(W)     mad (1|M0)               r3.6<1>:f     r8.1<0;0>:f       r7.1<0;0>:f       -r8.0<0>:f      
(W)     add (1|M0)               r9.0<1>:f     r3.5<0;1,0>:f     r3.6<0;1,0>:f    {F@1}
(W)     mul (1|M0)               r10.0<1>:f    r5.0<0;1,0>:f     r9.0<0;1,0>:f    {Compacted,F@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r6.0<1>:ud    r10.0<0;1,0>:f                   {A@1}
(W)     add (1|M0)               r11.0<1>:d    r6.0<0;1,0>:d     r7.0<0;1,0>:d    {Compacted,I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r11.0<0;1,0>:d    r3.6<0;1,0>:uw   {Compacted,I@1}
(W)     mach (1|M0)              r14.0<1>:d    r11.0<0;1,0>:d    r3.3<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r12.0<1>:d    r49.1<0;1,0>:d    -r14.0<0;1,0>:d  {Compacted,I@1}
(W)     cmp (1|M0)    (lt)f1.1   null<1>:ud    r12.0<0;1,0>:ud   r3.3<0;1,0>:ud   {I@1}
(W&~f1.1) sel (1|M0)             r13.0<1>:d    r3.3<0;1,0>:d     0:w              
(W)     add3 (1|M0)              r4.0<1>:d     r49.1<0;0>:d      -r14.0<0;0>:d     -r13.0<0>:d      {I@1}
(W)     shl (1|M0)               r49.7<1>:d    r4.0<0;1,0>:d     5:w               {Compacted,I@1}
L784:
        join (8|M0)                          L5144                                
L800:
(W)     shl (1|M0)               r3.5<1>:d     r49.1<0;1,0>:d    7:w              
(W)     mov (1|M0)               r50.5<1>:d    r1.0<0;1,0>:d                   
(W)     add (1|M0)               r3.6<1>:d     r49.3<0;1,0>:d    r3.5<0;1,0>:d    {I@2}
(W)     shl (1|M0)               r4.2<1>:d     r49.1<0;1,0>:d    12:w              
(W)     addc (1|M0)              r4.0<1>:ud    r3.6<0;1,0>:ud    r49.2<0;1,0>:ud  {AccWrEn,I@2}
(W)     shl (1|M0)               r4.3<1>:d     r49.2<0;1,0>:d    5:w              
(W)     shl (1|M0)               r4.1<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.1<1>:d     r49.1<0;1,0>:d    2:w               {Compacted}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r5.2<1>:d     r4.2<0;1,0>:d     r4.3<0;1,0>:d    {I@4}
(W)     addc (1|M0)              r53.0<1>:ud   r4.1<0;1,0>:ud    r50.5<0;1,0>:ud  {AccWrEn,I@4}
        or (8|M0)                r8.0<1>:d     r5.2<0;1,0>:d     r50.0<1;1,0>:uw  {I@2}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r7.0<1>:ud    r5.1<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
        shl (8|M0)               r10.0<1>:d    r8.0<1;1,0>:d     4:w               {Compacted,I@3}
        add (8|M0)               r11.0<1>:d    r8.0<1;1,0>:d     8:w               {Compacted}
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r84.0<1>:ud   r5.1<0;1,0>:ud    r2.4<0;1,0>:ud   {AccWrEn}
        add (8|M0)               r15.0<1>:d    r8.0<1;1,0>:d     16:w               {Compacted}
        shl (8|M0)               r14.0<1>:d    r11.0<1;1,0>:d    4:w               {Compacted,I@4}
(W)     mov (1|M0)               r12.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r13.0<1>:ud   r10.0<1;1,0>:ud   r2.0<0;1,0>:ud   {AccWrEn,Compacted}
        add (8|M0)               r19.0<1>:d    r8.0<1;1,0>:d     24:w               {Compacted}
        shl (8|M0)               r18.0<1>:d    r15.0<1;1,0>:d    4:w               {Compacted,I@5}
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r17.0<1>:ud   r14.0<1;1,0>:ud   r2.0<0;1,0>:ud   {AccWrEn,Compacted,I@6}
        shl (8|M0)               r22.0<1>:d    r19.0<1;1,0>:d    4:w               {Compacted,I@4}
        mov (8|M0)               r20.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r21.0<1>:ud   r18.0<1;1,0>:ud   r2.0<0;1,0>:ud   {AccWrEn,Compacted,I@5}
        shr (8|M0)               r11.0<1>:ud   r11.0<1;1,0>:ud   28:w              
        mov (8|M0)               r23.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r24.0<1>:ud   r22.0<1;1,0>:ud   r2.0<0;1,0>:ud   {AccWrEn,Compacted,I@5}
        shr (8|M0)               r10.0<1>:ud   r8.0<1;1,0>:ud    28:w              
        shr (8|M0)               r15.0<1>:ud   r15.0<1;1,0>:ud   28:w              
        shr (8|M0)               r19.0<1>:ud   r19.0<1;1,0>:ud   28:w              
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r56.1<2>:ud   r20.0<1;0>:ud     r11.0<1;0>:ud     r2.1<0>:ud       {I@7}
        add3 (8|M0)              r54.1<2>:ud   r16.0<1;0>:ud     r10.0<1;0>:ud     r2.1<0>:ud       {I@5}
        add3 (8|M0)              r64.1<2>:ud   r23.0<1;0>:ud     r15.0<1;0>:ud     r2.1<0>:ud       {I@5}
        mov (8|M0)               r56.0<2>:d    r17.0<1;1,0>:d                  
        add3 (8|M0)              r68.1<2>:ud   r14.0<1;0>:ud     r19.0<1;0>:ud     r2.1<0>:ud       {I@5}
        mov (8|M0)               r54.0<2>:d    r13.0<1;1,0>:d                  
        mov (8|M0)               r64.0<2>:d    r21.0<1;1,0>:d                  
        mov (8|M0)               r68.0<2>:d    r24.0<1;1,0>:d                  
        send.ugm (8|M0)          r29      r56     null:0  0x0            0x04403580           {A@5,$3} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r25      r54     null:0  0x0            0x04403580           {A@3,$4} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r33      r64     null:0  0x0            0x04403580           {A@2,$5} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r37      r68     null:0  0x0            0x04403580           {A@1,$6} // wr:2+0, rd:4; load.ugm.d32x4.a64
(W)     addc (1|M0)              r8.0<1>:ud    r5.1<0;1,0>:ud    r1.4<0;1,0>:ud   {AccWrEn}
(W)     shl (1|M0)               r3.6<1>:d     r3.3<0;1,0>:d     5:w              
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r11.0<1>:ud   r5.1<0;1,0>:ud    r1.2<0;1,0>:ud   {AccWrEn}
(W)     shr (1|M0)               r6.2<1>:ud    r49.1<0;1,0>:ud   30:w              
        cmp (8|M0)    (eq)f1.1   null<1>:w     r50.0<1;1,0>:w    0:w              
(W)     shr (1|M0)               r3.7<1>:ud    r4.0<0;1,0>:ud    30:w              
(W)     shl (1|M0)               r6.1<1>:d     r5.0<0;1,0>:d     2:w               {Compacted}
(W)     mov (1|M0)               r6.3<1>:d     -r3.6<0;1,0>:d                   {I@7}
(W)     asr (1|M0)               r6.4<1>:d     -r3.6<0;1,0>:d    31:w              
(W)     mov (1|M0)               r13.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        or (8|M0)                r51.0<1>:d    r49.7<0;1,0>:d    r50.0<1;1,0>:uw 
(W)     mov (1|M0)               r50.6<1>:d    r1.1<0;1,0>:d                   
(W)     and (1|M0)               r53.3<1>:d    r3.4<0;1,0>:d     2:w              
(W)     mov (1|M0)               r14.0<2>:f    r8.0<0;1,0>:f                    {Compacted}
(W)     add3 (1|M0)              r14.1<2>:ud   r10.0<0;0>:ud     r6.2<0;0>:ud      r1.5<0>:ud       {I@7}
(W)     mov (1|M0)               r4.0<2>:f     r11.0<0;1,0>:f                   {Compacted,I@7}
(W)     or (1|M0)                r8.1<1>:d     r6.1<0;1,0>:d     r3.7<0;1,0>:d    {I@7}
(W)     shr (1|M0)               r4.2<1>:ud    r6.3<0;1,0>:ud    28:w               {I@7}
(W)     shl (1|M0)               r4.3<1>:d     r6.4<0;1,0>:d     4:w               {I@7}
(W)     add3 (1|M0)              r4.1<2>:ud    r13.0<0;0>:ud     r6.2<0;0>:ud      r1.3<0>:ud       {I@7}
(W)     send.ugm (1|M0)          r61      r14     null:0  0x0            0x02108580           {A@2,$7} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     send.ugm (1|M0)          r72      r4      null:0  0x0            0x02108580           {A@1,$8} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mov (1|M0)               r53.6<1>:f    r2.6<0;1,0>:f                   
(W)     mov (1|M0)               r53.7<1>:f    r2.7<0;1,0>:f                   
(W)     mov (1|M0)               r61.1<1>:d    r1.6<0;1,0>:d                    {$7.dst}
(W)     mov (1|M0)               r61.2<1>:d    r1.7<0;1,0>:d                   
(W)     shl (1|M0)               r61.3<1>:d    r49.5<0;1,0>:d    2:w              
(W)     shr (1|M0)               r87.0<1>:ud   r49.5<0;1,0>:ud   30:w              
(W)     shl (1|M0)               r61.4<1>:d    r3.2<0;1,0>:d     2:w              
(W)     shr (1|M0)               r87.1<1>:ud   r3.2<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r61.5<1>:d    0:w                              
(W)     add (1|M0)               r50.4<1>:d    r3.5<0;1,0>:d     r49.2<0;1,0>:d  
(W)     mov (1|M0)               r84.1<1>:ud   r7.0<0;1,0>:ud                  
(W)     shl (1|M0)               r53.4<1>:d    -r3.6<0;1,0>:d    4:w              
(W)     add3 (1|M0)              r53.1<1>:ud   r9.0<0;0>:ud      r6.2<0;0>:ud      r2.3<0>:ud      
(W)     add3 (1|M0)              r53.2<1>:ud   r12.0<0;0>:ud     r6.2<0;0>:ud      r2.5<0>:ud      
        add (8|M0)               r52.0<1>:d    r51.0<1;1,0>:d    r3.6<0;1,0>:d    {Compacted}
(f1.1)  cmp (8|M0)    (ne)f1.1   null<1>:d     r53.3<0;1,0>:d    0:w              
(W)     add3 (1|M0)              r50.7<1>:ud   r6.0<0;0>:ud      r8.1<0;0>:ud      r50.6<0>:ud     
(W)     or (1|M0)                r53.5<1>:d    r4.3<0;1,0>:d     r4.2<0;1,0>:d   
        mov (8|M0)               r66.0<1>:f    r29.0<1;1,0>:f                   {Compacted,$3.dst}
        mov (8|M0)               r67.0<1>:f    r30.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r70.0<1>:f    r31.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r60.0<1>:f    r32.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r58.0<1>:f    r25.0<1;1,0>:f                   {Compacted,$4.dst}
        mov (8|M0)               r59.0<1>:f    r26.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r62.0<1>:f    r27.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r63.0<1>:f    r28.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r71.0<1>:f    r33.0<1;1,0>:f                   {Compacted,$5.dst}
        mov (8|M0)               r74.0<1>:f    r34.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r75.0<1>:f    r35.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r78.0<1>:f    r36.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r79.0<1>:f    r37.0<1;1,0>:f                   {Compacted,$6.dst}
        mov (8|M0)               r82.0<1>:f    r38.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r83.0<1>:f    r39.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r86.0<1>:f    r40.0<1;1,0>:f                   {Compacted}
L2136:
        shl (8|M0)               r6.0<1>:d     r52.0<1;1,0>:d    4:w               {Compacted,I@4}
        add (8|M0)               r8.0<1>:d     r52.0<1;1,0>:d    8:w               {Compacted}
        shr (8|M0)               r9.0<1>:ud    r52.0<1;1,0>:ud   28:w              
        add (8|M0)               r12.0<1>:d    r52.0<1;1,0>:d    16:w               {Compacted}
        addc (8|M0)              r7.0<1>:ud    r6.0<1;1,0>:ud    r50.5<0;1,0>:ud  {AccWrEn,Compacted,I@4}
        shl (8|M0)               r10.0<1>:d    r8.0<1;1,0>:d     4:w               {Compacted,I@4}
(W)     mov (1|M0)               r4.0<2>:d     r84.1<0;1,0>:d                   {$8.src}
(W)     mov (1|M0)               r4.1<2>:f     r53.1<0;1,0>:f                   {Compacted}
        add (8|M0)               r16.0<1>:d    r52.0<1;1,0>:d    24:w               {Compacted}
        shl (8|M0)               r14.0<1>:d    r12.0<1;1,0>:d    4:w               {Compacted,I@5}
        add3 (8|M0)              r13.0<1>:ud   acc0.0<1;0>:ud    r9.0<1;0>:ud      r50.6<0>:ud     
        addc (8|M0)              r11.0<1>:ud   r10.0<1;1,0>:ud   r50.5<0;1,0>:ud  {AccWrEn,Compacted,I@5}
(W)     send.ugm (1|M0)          r5       r4      null:0  0x0            0x02108580           {A@1,$9} // wr:1+0, rd:1; load.ugm.d32x1t.a64
        mov (8|M0)               r15.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$9.src}
        shl (8|M0)               r4.0<1>:d     r16.0<1;1,0>:d    4:w               {Compacted,I@5}
        addc (8|M0)              r17.0<1>:ud   r14.0<1;1,0>:ud   r50.5<0;1,0>:ud  {AccWrEn,Compacted,I@5}
        add (8|M0)               r20.0<1>:d    r51.0<1;1,0>:d    8:w               {Compacted}
        mov (8|M0)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r19.0<1>:ud   r4.0<1;1,0>:ud    r50.5<0;1,0>:ud  {AccWrEn,Compacted,I@4}
        add (8|M0)               r24.0<1>:d    r51.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r9.0<1>:d     r20.0<1;1,0>:d    4:w               {Compacted,I@4}
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r21.0<1>:ud   r7.0<1;1,0>:ud    r53.4<0;1,0>:ud  {AccWrEn,Compacted}
        add (8|M0)               r25.0<1>:d    r51.0<1;1,0>:d    24:w               {Compacted}
        shl (8|M0)               r23.0<1>:d    r24.0<1;1,0>:d    4:w               {Compacted,I@5}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r22.0<1>:ud   r9.0<1;1,0>:ud    r50.5<0;1,0>:ud  {AccWrEn,Compacted,I@6}
        shl (8|M0)               r4.0<1>:d     r25.0<1;1,0>:d    4:w               {Compacted,I@4}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r26.0<1>:ud   r23.0<1;1,0>:ud   r50.5<0;1,0>:ud  {AccWrEn,Compacted,I@5}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    28:w              
        mov (8|M0)               r30.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r27.0<1>:ud   r4.0<1;1,0>:ud    r50.5<0;1,0>:ud  {AccWrEn,Compacted,I@5}
        shr (8|M0)               r12.0<1>:ud   r12.0<1;1,0>:ud   28:w              
        shr (8|M0)               r16.0<1>:ud   r16.0<1;1,0>:ud   28:w              
        shr (8|M0)               r20.0<1>:ud   r20.0<1;1,0>:ud   28:w              
        shr (8|M0)               r24.0<1>:ud   r24.0<1;1,0>:ud   28:w              
        shr (8|M0)               r25.0<1>:ud   r25.0<1;1,0>:ud   28:w              
        mov (8|M0)               r31.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r28.0<2>:f    r53.0<0;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r28.1<2>:d    r50.7<0;1,0>:d                  
        mov (8|M0)               r32.0<2>:d    r7.0<1;1,0>:d                   
        add3 (8|M0)              r40.1<2>:ud   r10.0<1;0>:ud     r13.0<1;0>:ud     r53.5<0>:ud     
        add3 (8|M0)              r34.1<2>:ud   r15.0<1;0>:ud     r8.0<1;0>:ud      r50.6<0>:ud     
(W)     mov (1|M0)               r4.0<2>:f     r84.0<0;1,0>:f                   {Compacted,I@7}
(W)     mov (1|M0)               r4.1<2>:d     r53.2<0;1,0>:d                  
        add3 (8|M0)              r36.1<2>:ud   r18.0<1;0>:ud     r12.0<1;0>:ud     r50.6<0>:ud      {I@7}
        add3 (8|M0)              r38.1<2>:ud   r6.0<1;0>:ud      r16.0<1;0>:ud     r50.6<0>:ud      {I@7}
        add3 (8|M0)              r42.1<2>:ud   r14.0<1;0>:ud     r20.0<1;0>:ud     r50.6<0>:ud      {I@7}
        add3 (8|M0)              r44.1<2>:ud   r30.0<1;0>:ud     r24.0<1;0>:ud     r50.6<0>:ud      {I@7}
        add3 (8|M0)              r46.1<2>:ud   r31.0<1;0>:ud     r25.0<1;0>:ud     r50.6<0>:ud      {I@7}
        mov (8|M0)               r32.1<2>:d    r13.0<1;1,0>:d                  
        mov (8|M0)               r40.0<2>:d    r21.0<1;1,0>:d                  
        mov (8|M0)               r34.0<2>:d    r11.0<1;1,0>:d                  
        mov (8|M0)               r36.0<2>:d    r17.0<1;1,0>:d                  
        mov (8|M0)               r38.0<2>:d    r19.0<1;1,0>:d                  
        mov (8|M0)               r42.0<2>:d    r22.0<1;1,0>:d                  
        mov (8|M0)               r44.0<2>:d    r26.0<1;1,0>:d                  
        mov (8|M0)               r46.0<2>:d    r27.0<1;1,0>:d                  
        sync.nop                             null                             {Compacted,F@2}
(W)     send.ugm (1|M0)          r73      r28     null:0  0x0            0x02108580           {$10} // wr:1+0, rd:1; load.ugm.d32x1t.a64
        sync.nop                             null                             {Compacted,F@1}
(W)     send.ugm (1|M0)          r76      r4      null:0  0x0            0x02108580           {$11} // wr:1+0, rd:1; load.ugm.d32x1t.a64
        send.ugm (8|M0)          r116     r32     null:0  0x0            0x04403580           {A@7,$12} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r100     r40     null:0  0x0            0x04403580           {A@7,$13} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r88      r34     null:0  0x0            0x04403580           {A@6,$14} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r92      r36     null:0  0x0            0x04403580           {A@5,$15} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r96      r38     null:0  0x0            0x04403580           {A@4,$0} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r108     r42     null:0  0x0            0x04403580           {A@3,$1} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r120     r44     null:0  0x0            0x04403580           {A@2,$2} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r104     r46     null:0  0x0            0x04403580           {A@1,$3} // wr:2+0, rd:4; load.ugm.d32x4.a64
        sync.nop                             null                             {Compacted,$9.dst}
(W)     add (1|M0)               r61.6<1>:f    r5.0<0;1,0>:f     r72.0<0;1,0>:f   {Compacted,$8.dst}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:f     r61.6<0;1,0>:f    20.0:f               {F@1}
(f1.0)  goto (8|M0)                          L3144                  L3144                
L3064:
(W)     mul (1|M0)               r3.5<1>:f     r61.6<0;1,0>:f    1.442695e+00:f              
        sync.nop                             null                             {Compacted,$11.src}
(W)     math.exp (1|M0)          r4.0<1>:f     r3.5<0;1,0>:f                    {@1,$4}
(W)     add (1|M0)               r5.0<1>:f     r4.0<0;1,0>:f     1.0:f               {Compacted,$4.dst}
(W)     math.log (1|M0)          r6.0<1>:f     r5.0<0;1,0>:f                    {@1,$5}
// log1p(e) = log(1 + e) * e / ((1 + e) - 1): the digits lost in 1 + e cancel. e itself where 1 + e is 1.
(W)     add (1|M0)               r3.5<1>:f     r5.0<0;1,0>:f     -1.0:f               {$5.dst}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:f     r3.5<0;1,0>:f     0.0:f                {F@1}
(W)     mul (1|M0)               r6.0<1>:f     r6.0<0;1,0>:f     r4.0<0;1,0>:f        {F@1}
(W)     math.inv (1|M0)          r3.5<1>:f     r3.5<0;1,0>:f                        {@1,$5}
(W)     mul (1|M0)               r5.0<1>:f     r6.0<0;1,0>:f     r3.5<0;1,0>:f        {$5.dst}
(W&f1.0) mov (1|M0)              r5.0<1>:f     r4.0<0;1,0>:f                          {F@1}
(W)     mul (1|M0)               r61.6<1>:f    r5.0<0;1,0>:f     6.931472e-01:f       {F@1}
L3144:
        join (8|M0)                          L4848                                
L3160:
        mul (8|M0)               acc0.0<1>:f   r60.0<1;1,0>:f    r91.0<1;1,0>:f   {Compacted,$14.dst}
(W)     mul (1|M0)               r3.5<1>:f     r61.6<0;1,0>:f    1.442695e+00:f               {F@2}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r90.0<1;0>:f      r70.0<1>:f      
(W)     mul (1|M0)               r7.0<1>:f     r3.5<0;1,0>:f     r61.0<0;1,0>:f   {Compacted,F@2}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r89.0<1;0>:f      r67.0<1>:f      
(W)     math.exp (1|M0)          r87.2<1>:f    r7.0<0;1,0>:f                    {@2,$6}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r88.0<1;0>:f      r66.0<1>:f      
(W)     mul (1|M0)               r8.0<1>:f     r76.0<0;1,0>:f    -1.442695e+00:f               {$11.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r119.0<1;0>:f     r63.0<1>:f       {$12.dst}
(W)     math.exp (1|M0)          r9.0<1>:f     r8.0<0;1,0>:f                    {@2,$7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r118.0<1;0>:f     r62.0<1>:f      
(W)     add (1|M0)               r10.0<1>:f    r9.0<0;1,0>:f     1.0:f               {Compacted,$7.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r117.0<1;0>:f     r59.0<1>:f      
(W)     math.inv (1|M0)          r11.0<1>:f    r10.0<0;1,0>:f                   {@2,$8}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r116.0<1;0>:f     r58.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r95.0<1;0>:f      r78.0<1>:f       {$15.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r94.0<1;0>:f      r75.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r93.0<1;0>:f      r74.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r92.0<1;0>:f      r71.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r99.0<1;0>:f      r86.0<1>:f       {$0.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r98.0<1;0>:f      r83.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r97.0<1;0>:f      r82.0<1>:f      
        mad (8|M0)               r6.0<1>:f     acc0.0<1;0>:f     r96.0<1;0>:f      r79.0<1>:f      
(W)     add (1|M0)               r11.1<1>:f    r6.0<0;1,0>:f     r6.1<0;1,0>:f    {F@1}
(W)     add (1|M0)               r11.2<1>:f    r6.2<0;1,0>:f     r6.3<0;1,0>:f   
(W)     add (1|M0)               r4.0<1>:f     r6.4<0;1,0>:f     r6.5<0;1,0>:f   
(W)     add (1|M0)               r4.1<1>:f     r6.6<0;1,0>:f     r6.7<0;1,0>:f   
        sync.nop                             null                             {Compacted,$8.dst}
(W)     add (1|M0)               r12.0<1>:f    r11.1<0;1,0>:f    r11.2<0;1,0>:f   {F@3}
(W)     add (1|M0)               r5.0<1>:f     r4.0<0;1,0>:f     r4.1<0;1,0>:f    {Compacted,F@2}
(W)     add (1|M0)               r13.0<1>:f    r12.0<0;1,0>:f    r5.0<0;1,0>:f    {Compacted,F@1}
        sync.allwr                           ($6,$10)                
(W)     mad (1|M0)               r3.5<1>:f     r73.0<0;0>:f      r13.0<0;0>:f      -r87.2<0>:f      {F@1}
(W)     mul (1|M0)               r80.0<1>:f    r3.5<0;1,0>:f     r11.0<0;1,0>:f   {Compacted,F@1}
(~f1.1) goto (8|M0)                          L3760                  L3760                
L3664:
(W)     shl (1|M0)               r3.5<1>:d     r50.4<0;1,0>:d    2:w               {F@1}
(W)     shr (1|M0)               r4.0<1>:ud    r50.4<0;1,0>:ud   30:w              
(W)     addc (1|M0)              r5.0<1>:ud    r3.5<0;1,0>:ud    r53.6<0;1,0>:ud  {AccWrEn,I@2}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r8.0<2>:f     r5.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r8.1<2>:ud    r6.0<0;0>:ud      r4.0<0;0>:ud      r53.7<0>:ud      {I@1}
(W)     send.ugm (1|M0)          null     r8      r80:1   0x0            0x02008584           {A@1,$9} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L3760:
        join (8|M0)                          L4848                                
L3776:
        mul (8|M0)               acc0.0<1>:f   r58.0<1;1,0>:f    r87.2<0;1,0>:f   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r60.0<1;1,0>:f    r87.2<0;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   r59.0<1;1,0>:f    r87.2<0;1,0>:f   {Compacted}
        mul (8|M0)               acc3.0<1>:f   r70.0<1;1,0>:f    r87.2<0;1,0>:f   {Compacted}
        mad (8|M0)               r58.0<1>:f    acc0.0<1;0>:f     r116.0<1;0>:f     r80.0<0>:f       {Compacted}
        mad (8|M0)               r60.0<1>:f    acc1.0<1;0>:f     r91.0<1;0>:f      r80.0<0>:f       {Compacted}
        mul (8|M0)               acc0.0<1>:f   r71.0<1;1,0>:f    r87.2<0;1,0>:f   {Compacted}
        mul (8|M0)               r8.0<1>:f     r62.0<1;1,0>:f    r87.2<0;1,0>:f   {Compacted,$9.src}
        mul (8|M0)               r13.0<1>:f    r67.0<1;1,0>:f    r87.2<0;1,0>:f   {Compacted}
        mad (8|M0)               r59.0<1>:f    acc2.0<1;0>:f     r117.0<1;0>:f     r80.0<0>:f       {Compacted}
        mad (8|M0)               r70.0<1>:f    acc3.0<1;0>:f     r90.0<1;0>:f      r80.0<0>:f       {Compacted}
        mad (8|M0)               r71.0<1>:f    acc0.0<1;0>:f     r92.0<1;0>:f      r80.0<0>:f       {Compacted}
        mul (8|M0)               acc0.0<1>:f   r74.0<1;1,0>:f    r87.2<0;1,0>:f   {Compacted}
        sync.nop                             null                             {Compacted,$1.dst}
        mul (8|M0)               acc2.0<1>:f   r60.0<1;1,0>:f    r111.0<1;1,0>:f  {Compacted,F@7}
        mul (8|M0)               acc3.0<1>:f   r63.0<1;1,0>:f    r87.2<0;1,0>:f   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r66.0<1;1,0>:f    r87.2<0;1,0>:f   {Compacted}
        mad (8|M0)               r62.0<1>:f    r8.0<1;0>:f       r118.0<1;0>:f     r80.0<0>:f       {Compacted,F@7}
        mad (8|M0)               r67.0<1>:f    r13.0<1;0>:f      r89.0<1;0>:f      r80.0<0>:f       {Compacted,F@7}
        mad (8|M0)               r74.0<1>:f    acc0.0<1;0>:f     r93.0<1;0>:f      r80.0<0>:f       {Compacted}
        mul (8|M0)               acc0.0<1>:f   r75.0<1;1,0>:f    r87.2<0;1,0>:f   {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r110.0<1;0>:f     r70.0<1>:f       {F@7}
        mad (8|M0)               r63.0<1>:f    acc3.0<1;0>:f     r119.0<1;0>:f     r80.0<0>:f       {Compacted}
        mad (8|M0)               r66.0<1>:f    acc1.0<1;0>:f     r88.0<1;0>:f      r80.0<0>:f       {Compacted}
        mad (8|M0)               r75.0<1>:f    acc0.0<1;0>:f     r94.0<1;0>:f      r80.0<0>:f       {Compacted}
        mul (8|M0)               acc0.0<1>:f   r78.0<1;1,0>:f    r87.2<0;1,0>:f   {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r109.0<1;0>:f     r67.0<1>:f       {F@7}
        mad (8|M0)               r78.0<1>:f    acc0.0<1;0>:f     r95.0<1;0>:f      r80.0<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc1.0<1;0>:f     r108.0<1;0>:f     r66.0<1>:f       {F@5}
        mul (8|M0)               acc1.0<1>:f   r79.0<1;1,0>:f    r87.2<0;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r103.0<1;0>:f     r63.0<1>:f       {$13.dst}
        mul (8|M0)               acc2.0<1>:f   r82.0<1;1,0>:f    r87.2<0;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r102.0<1;0>:f     r62.0<1>:f      
        mad (8|M0)               r79.0<1>:f    acc1.0<1;0>:f     r96.0<1;0>:f      r80.0<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r101.0<1;0>:f     r59.0<1>:f      
        mul (8|M0)               acc1.0<1>:f   r83.0<1;1,0>:f    r87.2<0;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r100.0<1;0>:f     r58.0<1>:f      
        mad (8|M0)               r82.0<1>:f    acc2.0<1;0>:f     r97.0<1;0>:f      r80.0<0>:f       {Compacted}
        sync.nop                             null                             {Compacted,$2.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r123.0<1;0>:f     r78.0<1>:f       {F@7}
        mul (8|M0)               acc2.0<1>:f   r86.0<1;1,0>:f    r87.2<0;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r122.0<1;0>:f     r75.0<1>:f      
        mad (8|M0)               r83.0<1>:f    acc1.0<1;0>:f     r98.0<1;0>:f      r80.0<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r121.0<1;0>:f     r74.0<1>:f      
        mad (8|M0)               r86.0<1>:f    acc2.0<1;0>:f     r99.0<1;0>:f      r80.0<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r120.0<1;0>:f     r71.0<1>:f      
        cmp (8|M0)    (eq)f1.0   null<1>:w     r50.0<1;1,0>:w    0:w              
        sync.nop                             null                             {Compacted,$3.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r107.0<1;0>:f     r86.0<1>:f       {F@2}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r106.0<1;0>:f     r83.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r105.0<1;0>:f     r82.0<1>:f      
        mad (8|M0)               r6.0<1>:f     acc0.0<1;0>:f     r104.0<1;0>:f     r79.0<1>:f      
(W)     mov (4|M0)               r81.0<1>:ud   r6.0<1;1,0>:ud                   {F@1}
(W)     mov (4|M0)               r72.4<1>:ud   r6.4<1;1,0>:ud                  
(~f1.0) goto (8|M0)                          L4584                  L4584                
L4368:
(W)     add (1|M0)               r3.5<1>:f     r81.0<0;1,0>:f    r81.1<0;1,0>:f   {I@3}
(W)     add (1|M0)               r3.6<1>:f     r81.2<0;1,0>:f    r81.3<0;1,0>:f  
(W)     add (1|M0)               r4.1<1>:f     r72.4<0;1,0>:f    r72.5<0;1,0>:f   {I@2}
(W)     add (1|M0)               r4.2<1>:f     r72.6<0;1,0>:f    r72.7<0;1,0>:f  
(W)     shl (1|M0)               r7.0<1>:d     r50.4<0;1,0>:d    2:w               {Compacted}
(W)     add (1|M0)               r4.0<1>:f     r3.5<0;1,0>:f     r3.6<0;1,0>:f    {F@3}
(W)     add (1|M0)               r5.0<1>:f     r4.1<0;1,0>:f     r4.2<0;1,0>:f    {F@2}
(W)     addc (1|M0)              r9.0<1>:ud    r7.0<0;1,0>:ud    r61.1<0;1,0>:ud  {AccWrEn,I@1}
(W)     shr (1|M0)               r8.1<1>:ud    r50.4<0;1,0>:ud   30:w              
(W)     add (1|M0)               r6.0<1>:f     r4.0<0;1,0>:f     r5.0<0;1,0>:f    {Compacted,F@1}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r12.0<2>:d    r9.0<0;1,0>:d                    {I@3}
(W)     mul (1|M0)               r8.0<1>:f     r6.0<0;1,0>:f     0x3DB504F3:f               {F@1}
(W)     add3 (1|M0)              r12.1<2>:ud   r10.0<0;0>:ud     r8.1<0;0>:ud      r61.2<0>:ud      {I@2}
(W)     send.ugm (1|M0)          null     r12     r8:1    0x0            0x02008584           {A@1,$4} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L4584:
        join (8|M0)                          L4848                                
L4600:
(W)     addc (1|M0)              r77.0<1>:ud   r53.0<0;1,0>:ud   r61.3<0;1,0>:ud  {AccWrEn}
(W)     add (1|M0)               r61.5<1>:d    r61.5<0;1,0>:d    1:w              
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r5.0<1>:ud    r84.1<0;1,0>:ud   r61.4<0;1,0>:ud  {AccWrEn}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r61.5<0;1,0>:ud   r49.0<0;1,0>:ud  {I@3}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$4.src}
(W)     addc (1|M0)              r85.0<1>:ud   r84.0<0;1,0>:ud   r61.4<0;1,0>:ud  {AccWrEn}
(W)     add3 (1|M0)              r50.7<1>:ud   r4.0<0;0>:ud      r50.7<0;0>:ud     r87.0<0>:ud      {I@5}
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r85.1<1>:ud   r5.0<0;1,0>:ud                   {I@6}
(W)     add3 (1|M0)              r53.1<1>:ud   r8.0<0;0>:ud      r53.1<0;0>:ud     r87.1<0>:ud      {I@5}
(W)     add3 (1|M0)              r53.2<1>:ud   r9.0<0;0>:ud      r53.2<0;0>:ud     r87.1<0>:ud      {I@3}
(~f0.1) goto (8|M0)                          L4848                  L4848                
L4784:
        add (8|M0)               r51.0<1>:d    r51.0<1;1,0>:d    r49.6<0;1,0>:d   {Compacted}
        add (8|M0)               r52.0<1>:d    r52.0<1;1,0>:d    r49.6<0;1,0>:d   {Compacted}
(W)     add (1|M0)               r50.4<1>:d    r50.4<0;1,0>:d    r49.4<0;1,0>:d  
(W)     mov (2|M0)               r84.0<1>:f    r85.0<1;1,0>:f                   {Compacted,I@7}
(W)     mov (1|M0)               r53.0<1>:f    r77.0<0;1,0>:f                   {Compacted}
(W)     jmpi                                 L2136                                
L4848:
        join (8|M0)                          L5144                                
L4864:
(W)     cmp (8|M0)    (ne)f0.0   null<1>:d     r53.3<0;1,0>:d    0:w              
(f0.0)  goto (8|M0)                          L5144                  L5144                
L4896:
        mov (8|M0)               r4.0<1>:ud    r79.0<1;1,0>:ud                  {$11.src}
        mov (8|M0)               r5.0<1>:ud    r82.0<1;1,0>:ud                 
        mov (8|M0)               r6.0<1>:ud    r83.0<1;1,0>:ud                 
        mov (8|M0)               r7.0<1>:ud    r86.0<1;1,0>:ud                 
        sync.nop                             null                             {Compacted,$4.src}
        mov (8|M0)               r8.0<1>:ud    r71.0<1;1,0>:ud                  {$9.src}
        mov (8|M0)               r9.0<1>:ud    r74.0<1;1,0>:ud                 
        mov (8|M0)               r10.0<1>:f    r75.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r11.0<1>:f    r78.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r12.0<1>:f    r66.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r13.0<1>:f    r67.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r14.0<1>:f    r70.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r15.0<1>:f    r60.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r16.0<1>:f    r58.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r17.0<1>:f    r59.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r18.0<1>:f    r62.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r19.0<1>:f    r63.0<1;1,0>:f                   {Compacted}
        send.ugm (8|M0)          null     r54     r16:4   0x0            0x04003584           {A@1,$5} // wr:2+4, rd:0; store.ugm.d32x4.a64
        send.ugm (8|M0)          null     r56     r12:4   0x0            0x04003584           {$6} // wr:2+4, rd:0; store.ugm.d32x4.a64
        send.ugm (8|M0)          null     r64     r8:4    0x0            0x04003584           {A@1,$7} // wr:2+4, rd:0; store.ugm.d32x4.a64
        send.ugm (8|M0)          null     r68     r4:4    0x0            0x04003584           {$8} // wr:2+4, rd:0; store.ugm.d32x4.a64
L5144:
        join (8|M0)                          L5160                                
L5160:
(W)     mov (8|M0)               r127.0<1>:f   r48.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L5184:
(W)     mov (16|M0)              null<1>:ud    0x74221608:ud                             
(W)     mov (16|M0)              null<1>:ud    0x961455F2:ud                             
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
