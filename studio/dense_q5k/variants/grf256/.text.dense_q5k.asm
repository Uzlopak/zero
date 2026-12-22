// grf256: the shipped dense_q5k.cl compiled with its build options and -cl-intel-256-GRF-per-thread (ocloc disasm, not hand-edited).
L0:
(W)     mov (8|M0)               r255.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r255.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r255.2<1>:ud  r255.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     mov (8|M0)               r32.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     shl (1|M0)               r2.0<1>:d     r32.1<0;1,0>:d    4:w               {Compacted,A@1}
(W)     add (1|M0)               r33.0<1>:d    r32.8<0;1,0>:ub   r2.0<0;1,0>:d    {I@1}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r33.0<0;1,0>:ud   r1.7<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L5088                  L5088                
L136:
(W)     shr (1|M0)               r33.1<1>:ud   r1.6<0;1,0>:ud    8:w              
(W)     mov (8|M0)               r35.0<1>:w    0x76543210:v                              
(W)     mul (1|M0)               acc0.0<1>:ud  r33.0<0;1,0>:ud   r33.2<0;1,0>:uw  {I@2}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r33.1<0;1,0>:d    0:w              
(W)     mach (1|M0)              r3.0<1>:ud    r33.0<0;1,0>:ud   r33.1<0;1,0>:ud  {AccWrEn}
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               r6.0<1>:d     r3.0<0;1,0>:d     0xB0:uw              {I@2}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.0<0;1,0>:ud    0xB0:uw              {I@2}
(W)     mach (1|M0)              r5.0<1>:ud    r2.0<0;1,0>:ud    0xB0:ud              {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r7.0<1>:d     r5.0<0;1,0>:d     r6.0<0;1,0>:d    {Compacted,I@2}
(W)     addc (1|M0)              r48.0<1>:ud   r4.0<0;1,0>:ud    r1.2<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r33.2<1>:ud   r8.0<0;0>:ud      r7.0<0;0>:ud      r1.3<0>:ud       {I@1}
(~f0.1) goto (8|M0)                          L368                  L368                
L344:
        mov (8|M0)               r49.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L368                  L4856                
L368:
        join (8|M0)                          L4856                                
L384:
        shl (8|M0)               r2.0<1>:w     r35.0<1;1,0>:w    2:w              
(W)     mov (1|M0)               r33.3<1>:d    r1.0<0;1,0>:d                   
(W)     mov (1|M0)               r35.4<1>:d    r1.1<0;1,0>:d                   
(W)     mov (1|M0)               r33.4<1>:d    16:w                              
(W)     mov (1|M0)               r33.5<1>:d    15:w                              
(W)     mov (1|M0)               r33.6<1>:d    48:w                              
(W)     mov (1|M0)               r33.7<1>:d    0:w                              
        mov (8|M0)               r49.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r35.5<1>:d    r48.0<0;1,0>:d                  
        mov (8|M0)               r64.0<1>:d    r2.0<1;1,0>:uw                   {I@7}
L536:
(W)     shl (1|M0)               r2.0<1>:d     r33.7<0;1,0>:d    8:w               {Compacted,I@3}
(W)     mov (1|M0)               r30.0<2>:d    r35.5<0;1,0>:d                   {I@3}
(W)     mov (1|M0)               r30.1<2>:d    r33.2<0;1,0>:d                  
(W)     add (1|M0)               r33.7<1>:d    r33.7<0;1,0>:d    1:w              
        addc (8|M0)              r3.0<1>:ud    r64.0<1;1,0>:ud   r2.0<0;1,0>:ud   {AccWrEn,Compacted,I@4}
(W)     send.ugm (1|M0)          r34      r30     null:0  0x0            0x0210B580           {A@3,$0} // wr:1+0, rd:1; load.ugm.d32x4t.a64
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r33.7<0;1,0>:ud   r33.1<0;1,0>:ud  {I@2}
        shl (8|M0)               r4.0<1>:d     r3.0<1;1,0>:d     2:w               {Compacted,I@2}
        shl (8|M0)               r5.0<1>:d     acc0.0<1;1,0>:d   2:w              
        shr (8|M0)               r3.0<1>:ud    r3.0<1;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r4.0<1;1,0>:ud    r33.3<0;1,0>:ud  {AccWrEn,Compacted,I@3}
        or (8|M0)                r5.0<1>:d     r5.0<1;1,0>:d     r3.0<1;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r40.0<2>:d    r6.0<1;1,0>:d                    {I@2}
        add3 (8|M0)              r7.0<1>:ud    acc0.0<1;0>:ud    r5.0<1;0>:ud      r35.4<0>:ud      {I@2}
        addc (8|M0)              r8.0<1>:ud    r6.0<1;1,0>:ud    0x80:ud              {AccWrEn,Compacted}
        mov (8|M0)               r40.1<2>:d    r7.0<1;1,0>:d                    {I@2}
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r10.0<1>:ud   r6.0<1;1,0>:ud    0x100:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r42      r40     null:0  0x0            0x04403580           {A@3,$1} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r46.1<2>:ud   r9.0<1;1,0>:ud    r7.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r12.0<1>:ud   r6.0<1;1,0>:ud    0x180:ud              {AccWrEn,Compacted}
        mov (8|M0)               r46.0<2>:d    r8.0<1;1,0>:d                   
        add (8|M0)               r54.1<2>:ud   r11.0<1;1,0>:ud   r7.0<1;1,0>:ud   {Compacted,I@3}
        mov (8|M0)               r13.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r14.0<1>:ud   r6.0<1;1,0>:ud    0x200:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r50      r46     null:0  0x0            0x04403580           {A@4,$2} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r54.0<2>:d    r10.0<1;1,0>:d                  
        add (8|M0)               r62.1<2>:ud   r13.0<1;1,0>:ud   r7.0<1;1,0>:ud   {Compacted,I@3}
        mov (8|M0)               r15.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r16.0<1>:ud   r6.0<1;1,0>:ud    0x280:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r58      r54     null:0  0x0            0x04403580           {A@4,$3} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r62.0<2>:d    r12.0<1;1,0>:d                  
        add (8|M0)               r70.1<2>:ud   r15.0<1;1,0>:ud   r7.0<1;1,0>:ud   {Compacted,I@3}
        mov (8|M0)               r17.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r18.0<1>:ud   r6.0<1;1,0>:ud    0x300:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r66      r62     null:0  0x0            0x04403580           {A@4,$4} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r70.0<2>:d    r14.0<1;1,0>:d                  
        add (8|M0)               r78.1<2>:ud   r17.0<1;1,0>:ud   r7.0<1;1,0>:ud   {Compacted,I@3}
        mov (8|M0)               r19.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r20.0<1>:ud   r6.0<1;1,0>:ud    0x380:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r74      r70     null:0  0x0            0x04403580           {A@4,$5} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r78.0<2>:d    r16.0<1;1,0>:d                  
        add (8|M0)               r86.1<2>:ud   r19.0<1;1,0>:ud   r7.0<1;1,0>:ud   {Compacted,I@3}
        mov (8|M0)               r21.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r22.0<1>:ud   r35.5<0;1,0>:ud   0x30:ud              {AccWrEn}
        send.ugm (8|M0)          r82      r78     null:0  0x0            0x04403580           {A@4,$6} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r86.0<2>:d    r18.0<1;1,0>:d                  
        add (8|M0)               r94.1<2>:ud   r21.0<1;1,0>:ud   r7.0<1;1,0>:ud   {Compacted,I@3}
(W)     mov (1|M0)               r23.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r24.0<1>:ud   r35.5<0;1,0>:ud   0x10:ud              {AccWrEn}
(W)     mov (1|M0)               r27.0<2>:f    r22.0<0;1,0>:f                   {Compacted,I@5}
        send.ugm (8|M0)          r90      r86     null:0  0x0            0x04403580           {A@4,$7} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r94.0<2>:d    r20.0<1;1,0>:d                  
(W)     add (1|M0)               r27.1<2>:ud   r23.0<0;1,0>:ud   r33.2<0;1,0>:ud  {I@3}
(W)     mov (1|M0)               r25.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r26.0<2>:f    r24.0<0;1,0>:f                   {Compacted,I@4}
(W)     addc (1|M0)              r65.0<1>:ud   r35.5<0;1,0>:ud   0xB0:ud              {AccWrEn}
        send.ugm (8|M0)          r98      r94     null:0  0x0            0x04403580           {A@4,$8} // wr:2+0, rd:4; load.ugm.d32x4.a64
(W)     mov (2|M0)               r31.0<1>:f    r27.0<1;1,0>:f                   {Compacted,A@2}
(W)     add (1|M0)               r26.1<2>:ud   r25.0<0;1,0>:ud   r33.2<0;1,0>:ud  {I@2}
        sync.nop                             null                             {Compacted,F@1}
(W)     send.ugm (1|M0)          r36      r31     null:0  0x0            0x0240E580           {$9} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     mov (2|M0)               r28.0<1>:f    r26.0<1;1,0>:f                   {Compacted,I@1}
(W)     send.ugm (1|M0)          r29      r28     null:0  0x0            0x0210C580           {A@1,$10} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     and (2|M0)               r107.0<1>:d   r34.1<1;1,0>:d    63:w               {Compacted,$0.dst}
(W)     shr (1|M0)               r109.0<1>:ud  r34.1<0;1,0>:ud   8:w              
(W)     shr (1|M0)               r110.0<1>:ud  r34.2<0;1,0>:ud   8:w              
(W)     mov (1|M0)               r118.0<1>:f   r34.0<0;1,0>:hf                 
(W)     mov (1|M0)               r120.0<1>:f   r34.1<0;1,0>:hf                 
(W)     shr (1|M0)               r126.0<1>:ud  r34.1<0;1,0>:ud   16:w              
(W)     shr (1|M0)               r127.0<1>:ud  r34.2<0;1,0>:ud   16:w              
(W)     mov (1|M0)               r117.0<1>:f   r107.0<0;1,0>:ud                 {Compacted,I@5}
(W)     mov (1|M0)               r119.0<1>:f   r107.1<0;1,0>:ud                 {Compacted}
(W)     and (1|M0)               r121.0<1>:d   r109.0<0;1,0>:d   63:w               {Compacted,I@4}
(W)     and (1|M0)               r122.0<1>:d   r110.0<0;1,0>:d   63:w               {Compacted,I@4}
(W)     shr (1|M0)               r150.0<1>:ud  r34.1<0;1,0>:ud   24:w              
(W)     shr (1|M0)               r151.0<1>:ud  r34.2<0;1,0>:ud   24:w              
(W)     shr (1|M0)               r152.0<1>:ud  r34.1<0;1,0>:ud   2:w              
(W)     shr (1|M0)               r153.0<1>:ud  r34.2<0;1,0>:ud   2:w              
(W)     and (1|M0)               r147.0<1>:d   r126.0<0;1,0>:d   63:w               {Compacted,I@7}
(W)     and (1|M0)               r148.0<1>:d   r127.0<0;1,0>:d   63:w               {Compacted,I@7}
(W)     mul (1|M0)               r136.0<1>:f   r118.0<0;1,0>:f   r117.0<0;1,0>:f  {Compacted,F@2}
(W)     mul (1|M0)               r137.0<1>:f   r120.0<0;1,0>:f   -r119.0<0;1,0>:f {Compacted,F@2}
(W)     mov (1|M0)               r142.0<1>:f   r121.0<0;1,0>:ud                 {Compacted,I@7}
(W)     mov (1|M0)               r143.0<1>:f   r122.0<0;1,0>:ud                 {Compacted,I@7}
(W)     shr (1|M0)               r174.0<1>:ud  r34.3<0;1,0>:ud   4:w              
(W)     shr (1|M0)               r178.0<1>:ud  r34.1<0;1,0>:ud   10:w              
(W)     shr (1|M0)               r179.0<1>:ud  r34.2<0;1,0>:ud   10:w              
(W)     and (1|M0)               r167.0<1>:d   r150.0<0;1,0>:d   63:w               {Compacted,I@7}
(W)     and (1|M0)               r168.0<1>:d   r151.0<0;1,0>:d   63:w               {Compacted,I@7}
(W)     and (1|M0)               r173.0<1>:d   r152.0<0;1,0>:d   48:w               {Compacted,I@7}
(W)     and (1|M0)               r176.0<1>:d   r153.0<0;1,0>:d   48:w               {Compacted,I@7}
(W)     mov (1|M0)               r165.0<1>:f   r147.0<0;1,0>:ud                 {Compacted,I@7}
(W)     mov (1|M0)               r166.0<1>:f   r148.0<0;1,0>:ud                 {Compacted,I@7}
(W)     mul (1|M0)               r160.0<1>:f   r118.0<0;1,0>:f   r142.0<0;1,0>:f  {Compacted,F@4}
(W)     mul (1|M0)               r161.0<1>:f   r120.0<0;1,0>:f   -r143.0<0;1,0>:f {Compacted,F@4}
(W)     shr (1|M0)               r210.0<1>:ud  r34.3<0;1,0>:ud   8:w              
(W)     shr (1|M0)               r214.0<1>:ud  r34.3<0;1,0>:ud   12:w              
(W)     shr (1|M0)               r217.0<1>:ud  r34.1<0;1,0>:ud   18:w              
(W)     shr (1|M0)               r218.0<1>:ud  r34.2<0;1,0>:ud   18:w              
(W)     and (1|M0)               r212.0<1>:d   r178.0<0;1,0>:d   48:w               {Compacted,I@7}
(W)     and (1|M0)               r216.0<1>:d   r179.0<0;1,0>:d   48:w               {Compacted,I@7}
(W)     mov (1|M0)               r202.0<1>:f   r167.0<0;1,0>:ud                 {Compacted,I@7}
(W)     mov (1|M0)               r203.0<1>:f   r168.0<0;1,0>:ud                 {Compacted,I@7}
(W)     bfn.0xF8 (1|M0)          r207.0<1>:ud  r34.3<0;0>:ud     r33.5<0;0>:ud     r173.0<0>:ud     {I@7} // s0&s1|s2
(W)     bfn.0xF8 (1|M0)          r208.0<1>:ud  r174.0<0;0>:ud    r33.5<0;0>:ud     r176.0<0>:ud     {I@7} // s0&s1|s2
(W)     mul (1|M0)               r196.0<1>:f   r118.0<0;1,0>:f   r165.0<0;1,0>:f  {Compacted,F@6}
(W)     mul (1|M0)               r197.0<1>:f   r120.0<0;1,0>:f   -r166.0<0;1,0>:f {Compacted,F@6}
(W)     shr (1|M0)               r18.0<1>:ud   r34.3<0;1,0>:ud   16:w              
(W)     shr (1|M0)               r22.0<1>:ud   r34.3<0;1,0>:ud   20:w              
(W)     shr (1|M0)               r26.0<1>:ud   r34.1<0;1,0>:ud   26:w              
(W)     and (1|M0)               r20.0<1>:d    r217.0<0;1,0>:d   48:w               {Compacted,I@7}
(W)     and (1|M0)               r24.0<1>:d    r218.0<0;1,0>:d   48:w               {Compacted,I@7}
(W)     bfn.0xF8 (1|M0)          r11.0<1>:ud   r210.0<0;0>:ud    r33.5<0;0>:ud     r212.0<0>:ud     {I@7} // s0&s1|s2
(W)     bfn.0xF8 (1|M0)          r12.0<1>:ud   r214.0<0;0>:ud    r33.5<0;0>:ud     r216.0<0>:ud     {I@7} // s0&s1|s2
(W)     mul (1|M0)               r4.0<1>:f     r118.0<0;1,0>:f   r202.0<0;1,0>:f  {Compacted,F@4}
(W)     mul (1|M0)               r5.0<1>:f     r120.0<0;1,0>:f   -r203.0<0;1,0>:f {Compacted,F@4}
(W)     mov (1|M0)               r9.0<1>:f     r207.0<0;1,0>:ud                 {Compacted,I@7}
(W)     mov (1|M0)               r10.0<1>:f    r208.0<0;1,0>:ud                 {Compacted,I@7}
(W)     shr (1|M0)               r118.1<1>:ud  r34.3<0;1,0>:ud   28:w              
(W)     shr (1|M0)               r120.1<1>:ud  r34.2<0;1,0>:ud   26:w              
(W)     bfn.0xF8 (1|M0)          r112.0<1>:ud  r22.0<0;0>:ud     r33.5<0;0>:ud     r24.0<0>:ud      {I@5} // s0&s1|s2
(W)     mov (1|M0)               r107.0<1>:f   r12.0<0;1,0>:ud                  {Compacted,I@4}
(W)     mul (1|M0)               r96.0<1>:f    r118.0<0;1,0>:f   r9.0<0;1,0>:f    {Compacted,F@3}
(W)     mul (1|M0)               r97.0<1>:f    r120.0<0;1,0>:f   -r10.0<0;1,0>:f  {Compacted,F@3}
(W)     bfn.0xEA (1|M0)          r152.0<1>:ud  r118.1<0;0>:ud    r120.1<0;0>:ud    r33.6<0>:ud      {I@2} // s0|s1&s2
(W)     mov (1|M0)               r150.0<1>:f   r112.0<0;1,0>:ud                 {Compacted,I@2}
(W)     mul (1|M0)               r145.0<1>:f   r120.0<0;1,0>:f   -r107.0<0;1,0>:f {Compacted,F@4}
(W)     mov (1|M0)               r199.0<1>:f   r152.0<0;1,0>:ud                 {Compacted,I@1}
(W)     mul (1|M0)               r193.0<1>:f   r120.0<0;1,0>:f   -r150.0<0;1,0>:f {Compacted,F@3}
(W)     mul (1|M0)               r225.0<1>:f   r120.0<0;1,0>:f   -r199.0<0;1,0>:f {Compacted,F@2}
        shr (8|M0)               acc2.0<1>:ud  r36.0<1;1,0>:ud   24:w               {$9.dst}
        shr (8|M0)               r111.0<1>:ud  r36.0<1;1,0>:ud   16:w              
        shr (8|M0)               acc6.0<1>:ud  r36.0<1;1,0>:ud   28:w              
        shr (8|M0)               r130.0<1>:ud  r36.0<1;1,0>:ud   8:w              
        shr (8|M0)               r131.0<1>:ud  r36.0<1;1,0>:ud   20:w              
        shr (8|M0)               r146.0<1>:ud  r37.0<1;1,0>:ud   24:w              
        shr (8|M0)               r104.0<1>:ud  r29.0<1;1,0>:ud   20:w               {$10.dst}
        shr (8|M0)               r108.0<1>:ud  r29.0<1;1,0>:ud   12:w              
        shr (8|M0)               r116.0<1>:ud  r29.0<1;1,0>:ud   4:w              
        shr (8|M0)               r124.0<1>:ud  r29.0<1;1,0>:ud   13:w              
        shr (8|M0)               acc4.0<1>:ud  r29.0<1;1,0>:ud   21:w              
        and (8|M0)               r104.0<1>:d   r104.0<1;1,0>:d   16:w               {Compacted,I@5}
        shr (8|M0)               r128.0<1>:ud  r29.0<1;1,0>:ud   22:w              
        and (8|M0)               r108.0<1>:d   r108.0<1;1,0>:d   16:w               {Compacted,I@6}
        shl (8|M0)               r134.0<1>:d   r29.0<1;1,0>:d    4:w               {Compacted}
        shr (8|M0)               r140.0<1>:ud  r29.0<1;1,0>:ud   5:w              
        bfn.0xF8 (8|M0)          r104.0<1>:ud  acc2.0<1;0>:ud    r33.5<0;0>:ud     r104.0<1>:ud     {I@5} // s0&s1|s2
        shr (8|M0)               r149.0<1>:ud  r29.0<1;1,0>:ud   14:w              
        and (8|M0)               r116.0<1>:d   r116.0<1;1,0>:d   16:w               {Compacted}
        and (8|M0)               r124.0<1>:d   r124.0<1;1,0>:d   16:w               {Compacted}
        bfn.0xEA (8|M0)          r141.0<1>:ud  acc6.0<1;0>:ud    acc4.0<1;0>:ud    r33.4<0>:ud      // s0|s1&s2
        and (8|M0)               r128.0<1>:d   r128.0<1;1,0>:d   16:w               {Compacted,I@7}
        bfn.0xF8 (8|M0)          r108.0<1>:ud  r111.0<1;0>:ud    r33.5<0;0>:ud     r108.0<1>:ud     {I@7} // s0&s1|s2
        mov (8|M0)               r135.0<1>:f   r104.0<1;1,0>:ud                 {Compacted,I@7}
        shr (8|M0)               r154.0<1>:ud  r36.0<1;1,0>:ud   12:w              
        shr (8|M0)               r162.0<1>:ud  r37.0<1;1,0>:ud   16:w              
        shr (8|M0)               acc6.0<1>:ud  r37.0<1;1,0>:ud   28:w              
        shl (8|M0)               r157.0<1>:d   r29.0<1;1,0>:d    3:w               {Compacted}
        shr (8|M0)               r164.0<1>:ud  r29.0<1;1,0>:ud   6:w              
        shr (8|M0)               r169.0<1>:ud  r29.0<1;1,0>:ud   15:w              
        shr (8|M0)               acc2.0<1>:ud  r29.0<1;1,0>:ud   23:w              
        shr (8|M0)               r177.0<1>:ud  r29.0<1;1,0>:ud   24:w              
        and (8|M0)               r134.0<1>:d   r134.0<1;1,0>:d   16:w               {Compacted}
        and (8|M0)               r140.0<1>:d   r140.0<1;1,0>:d   16:w               {Compacted}
        and (8|M0)               r149.0<1>:d   r149.0<1;1,0>:d   16:w               {Compacted}
        bfn.0xF8 (8|M0)          r116.0<1>:ud  r130.0<1;0>:ud    r33.5<0;0>:ud     r116.0<1>:ud     // s0&s1|s2
        bfn.0xF8 (8|M0)          r124.0<1>:ud  r131.0<1;0>:ud    r33.5<0;0>:ud     r124.0<1>:ud     // s0&s1|s2
        mov (8|M0)               r158.0<1>:f   r141.0<1;1,0>:ud                 {Compacted}
        bfn.0xF8 (8|M0)          r128.0<1>:ud  r146.0<1;0>:ud    r33.5<0;0>:ud     r128.0<1>:ud     // s0&s1|s2
        mov (8|M0)               r155.0<1>:f   r108.0<1;1,0>:ud                 {Compacted}
        mad (8|M0)               acc4.0<1>:f   r137.0<0;0>:f     r135.0<1;0>:f     r136.0<0>:f      {Compacted,F@3}
        shl (8|M0)               r194.0<1>:d   r29.0<1;1,0>:d    2:w               {Compacted}
        shr (8|M0)               r182.0<1>:ud  r36.0<1;1,0>:ud   4:w              
        shr (8|M0)               r190.0<1>:ud  r37.0<1;1,0>:ud   8:w              
        shr (8|M0)               r191.0<1>:ud  r37.0<1;1,0>:ud   20:w              
        shr (8|M0)               r206.0<1>:ud  r38.0<1;1,0>:ud   24:w              
        shr (8|M0)               r200.0<1>:ud  r29.0<1;1,0>:ud   7:w              
        shr (8|M0)               r209.0<1>:ud  r29.0<1;1,0>:ud   16:w              
        and (8|M0)               r157.0<1>:d   r157.0<1;1,0>:d   16:w               {Compacted}
        and (8|M0)               r164.0<1>:d   r164.0<1;1,0>:d   16:w               {Compacted}
        and (8|M0)               r169.0<1>:d   r169.0<1;1,0>:d   16:w               {Compacted}
        bfn.0xEA (8|M0)          r201.0<1>:ud  acc6.0<1;0>:ud    acc2.0<1;0>:ud    r33.4<0>:ud      // s0|s1&s2
        and (8|M0)               r177.0<1>:d   r177.0<1;1,0>:d   16:w               {Compacted}
        bfn.0xF8 (8|M0)          r134.0<1>:ud  r36.0<1;0>:ud     r33.5<0;0>:ud     r134.0<1>:ud     // s0&s1|s2
        bfn.0xF8 (8|M0)          r140.0<1>:ud  r154.0<1;0>:ud    r33.5<0;0>:ud     r140.0<1>:ud     // s0&s1|s2
        bfn.0xF8 (8|M0)          r149.0<1>:ud  r162.0<1;0>:ud    r33.5<0;0>:ud     r149.0<1>:ud     // s0&s1|s2
        mov (8|M0)               r183.0<1>:f   r116.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r187.0<1>:f   r124.0<1;1,0>:ud                 {Compacted}
        mad (8|M0)               acc2.0<1>:f   r161.0<0;0>:f     r158.0<1;0>:f     r160.0<0>:f      {Compacted,A@5}
        mov (8|M0)               r195.0<1>:f   r128.0<1;1,0>:ud                 {Compacted}
        mad (8|M0)               acc3.0<1>:f   r137.0<0;0>:f     r155.0<1;0>:f     r136.0<0>:f      {Compacted,F@6}
        mul (8|M0)               acc4.0<1>:f   acc4.0<1;1,0>:f   r45.0<1;1,0>:f   {Compacted,$1.dst}
        and (8|M0)               r194.0<1>:d   r194.0<1;1,0>:d   16:w               {Compacted}
        shr (8|M0)               r226.0<1>:ud  r37.0<1;1,0>:ud   12:w              
        shr (8|M0)               r6.0<1>:ud    r38.0<1;1,0>:ud   16:w              
        shr (8|M0)               r7.0<1>:ud    r38.0<1;1,0>:ud   28:w              
        shl (8|M0)               r236.0<1>:d   r29.0<1;1,0>:d    1:w               {Compacted}
        shr (8|M0)               r8.0<1>:ud    r29.0<1;1,0>:ud   8:w              
        shr (8|M0)               r13.0<1>:ud   r29.0<1;1,0>:ud   17:w              
        shr (8|M0)               r16.0<1>:ud   r29.0<1;1,0>:ud   25:w              
        shr (8|M0)               r25.0<1>:ud   r29.0<1;1,0>:ud   26:w              
        and (8|M0)               r200.0<1>:d   r200.0<1;1,0>:d   16:w               {Compacted}
        and (8|M0)               r209.0<1>:d   r209.0<1;1,0>:d   16:w               {Compacted}
        bfn.0xF8 (8|M0)          r157.0<1>:ud  r182.0<1;0>:ud    r33.5<0;0>:ud     r157.0<1>:ud     // s0&s1|s2
        bfn.0xF8 (8|M0)          r164.0<1>:ud  r190.0<1;0>:ud    r33.5<0;0>:ud     r164.0<1>:ud     // s0&s1|s2
        bfn.0xF8 (8|M0)          r169.0<1>:ud  r191.0<1;0>:ud    r33.5<0;0>:ud     r169.0<1>:ud     // s0&s1|s2
        mov (8|M0)               r2.0<1>:f     r201.0<1;1,0>:ud                 {Compacted}
        bfn.0xF8 (8|M0)          r177.0<1>:ud  r206.0<1;0>:ud    r33.5<0;0>:ud     r177.0<1>:ud     // s0&s1|s2
        mov (8|M0)               r219.0<1>:f   r134.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r222.0<1>:f   r140.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r234.0<1>:f   r149.0<1;1,0>:ud                 {Compacted}
        mad (8|M0)               r220.0<1>:f   r137.0<0;0>:f     r183.0<1;0>:f     r136.0<0>:f      {Compacted,F@7}
        mad (8|M0)               acc5.0<1>:f   r161.0<0;0>:f     r187.0<1;0>:f     r160.0<0>:f      {Compacted,F@7}
        mul (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r53.0<1;1,0>:f   {Compacted,$2.dst}
        mad (8|M0)               acc6.0<1>:f   r197.0<0;0>:f     r195.0<1;0>:f     r196.0<0>:f      {Compacted,F@7}
        mad (8|M0)               acc3.0<1>:f   acc4.0<1;0>:f     acc3.0<1;0>:f     r44.0<1>:f      
        bfn.0xF8 (8|M0)          r194.0<1>:ud  r37.0<1;0>:ud     r33.5<0;0>:ud     r194.0<1>:ud     // s0&s1|s2
        shr (8|M0)               r62.0<1>:ud   r37.0<1;1,0>:ud   4:w               {$4.src}
        shr (8|M0)               r86.0<1>:ud   r38.0<1;1,0>:ud   8:w               {$7.src}
        shr (8|M0)               r87.0<1>:ud   r38.0<1;1,0>:ud   20:w              
        shr (8|M0)               r110.0<1>:ud  r39.0<1;1,0>:ud   24:w              
        shr (8|M0)               r113.0<1>:ud  r29.0<1;1,0>:ud   18:w              
(W)     mov (1|M0)               r106.0<1>:f   r11.0<0;1,0>:ud                  {Compacted}
(W)     shr (1|M0)               r114.0<1>:ud  r34.3<0;1,0>:ud   24:w              
(W)     bfn.0xF8 (1|M0)          r111.0<1>:ud  r18.0<0;0>:ud     r33.5<0;0>:ud     r20.0<0>:ud      // s0&s1|s2
        shr (8|M0)               r104.0<1>:ud  r29.0<1;1,0>:ud   9:w              
(W)     and (1|M0)               r116.0<1>:d   r26.0<0;1,0>:d    48:w               {Compacted}
        and (8|M0)               r236.0<1>:d   r236.0<1;1,0>:d   16:w               {Compacted}
        and (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     16:w               {Compacted}
        and (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    16:w               {Compacted}
        bfn.0xEA (8|M0)          r105.0<1>:ud  r7.0<1;0>:ud      r16.0<1;0>:ud     r33.4<0>:ud      // s0|s1&s2
        and (8|M0)               r25.0<1>:d    r25.0<1;1,0>:d    16:w               {Compacted}
        bfn.0xF8 (8|M0)          r200.0<1>:ud  r226.0<1;0>:ud    r33.5<0;0>:ud     r200.0<1>:ud     // s0&s1|s2
        bfn.0xF8 (8|M0)          r209.0<1>:ud  r6.0<1;0>:ud      r33.5<0;0>:ud     r209.0<1>:ud     // s0&s1|s2
        mov (8|M0)               r46.0<1>:f    r157.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r63.0<1>:f    r164.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r78.0<1>:f    r169.0<1;1,0>:ud                 {Compacted,$6.src}
        mad (8|M0)               r79.0<1>:f    r5.0<0;0>:f       r2.0<1;0>:f       r4.0<0>:f        {Compacted}
        mov (8|M0)               r94.0<1>:f    r177.0<1;1,0>:ud                 {Compacted,$8.src}
        mad (8|M0)               r28.0<1>:f    r137.0<0;0>:f     r219.0<1;0>:f     r136.0<0>:f      {Compacted}
        mad (8|M0)               r56.0<1>:f    r161.0<0;0>:f     r222.0<1;0>:f     r160.0<0>:f      {Compacted}
        mad (8|M0)               r70.0<1>:f    r197.0<0;0>:f     r234.0<1;0>:f     r196.0<0>:f      {Compacted,$5.src}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     acc5.0<1;0>:f     r52.0<1>:f      
        mul (8|M0)               acc5.0<1>:f   acc6.0<1;1,0>:f   r61.0<1;1,0>:f   {Compacted,$3.dst}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r220.0<1;0>:f     r43.0<1>:f      
        mov (8|M0)               r126.0<1>:f   r194.0<1;1,0>:ud                 {Compacted}
        shr (8|M0)               r147.0<1>:ud  r39.0<1;1,0>:ud   28:w              
        shr (8|M0)               r148.0<1>:ud  r29.0<1;1,0>:ud   10:w              
        shr (8|M0)               r153.0<1>:ud  r29.0<1;1,0>:ud   19:w              
        shr (8|M0)               r141.0<1>:ud  r29.0<1;1,0>:ud   1:w              
        shr (8|M0)               r146.0<1>:ud  r39.0<1;1,0>:ud   16:w              
        shr (8|M0)               r135.0<1>:ud  r38.0<1;1,0>:ud   12:w              
        shr (8|M0)               r156.0<1>:ud  r29.0<1;1,0>:ud   27:w              
        and (8|M0)               r113.0<1>:d   r113.0<1;1,0>:d   16:w               {Compacted}
(W)     mul (1|M0)               r144.0<1>:f   r118.0<0;1,0>:f   r106.0<0;1,0>:f  {Compacted}
(W)     mov (1|M0)               r149.0<1>:f   r111.0<0;1,0>:ud                 {Compacted}
        and (8|M0)               r104.0<1>:d   r104.0<1;1,0>:d   16:w               {Compacted}
(W)     bfn.0xF8 (1|M0)          r151.0<1>:ud  r114.0<0;0>:ud    r33.5<0;0>:ud     r116.0<0>:ud     // s0&s1|s2
        bfn.0xF8 (8|M0)          r236.0<1>:ud  r62.0<1;0>:ud     r33.5<0;0>:ud     r236.0<1>:ud     // s0&s1|s2
        bfn.0xF8 (8|M0)          r8.0<1>:ud    r86.0<1;0>:ud     r33.5<0;0>:ud     r8.0<1>:ud       // s0&s1|s2
        bfn.0xF8 (8|M0)          r13.0<1>:ud   r87.0<1;0>:ud     r33.5<0;0>:ud     r13.0<1>:ud      // s0&s1|s2
        mov (8|M0)               r142.0<1>:f   r105.0<1;1,0>:ud                 {Compacted}
        bfn.0xF8 (8|M0)          r25.0<1>:ud   r110.0<1;0>:ud    r33.5<0;0>:ud     r25.0<1>:ud      // s0&s1|s2
        mov (8|M0)               r130.0<1>:f   r200.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r138.0<1>:f   r209.0<1;1,0>:ud                 {Compacted}
        mad (8|M0)               r124.0<1>:f   r161.0<0;0>:f     r46.0<1;0>:f      r160.0<0>:f      {Compacted}
        mad (8|M0)               r128.0<1>:f   r197.0<0;0>:f     r63.0<1;0>:f      r196.0<0>:f      {Compacted}
        and (8|M0)               r136.0<1>:d   r29.0<1;1,0>:d    16:w               {Compacted}
        mad (8|M0)               acc6.0<1>:f   r5.0<0;0>:f       r78.0<1;0>:f      r4.0<0>:f        {Compacted}
        mul (8|M0)               acc7.0<1>:f   r79.0<1;1,0>:f    r69.0<1;1,0>:f   {Compacted,$4.dst}
        mad (8|M0)               acc4.0<1>:f   r97.0<0;0>:f      r94.0<1;0>:f      r96.0<0>:f       {Compacted}
        mad (8|M0)               r125.0<1>:f   acc2.0<1;0>:f     r56.0<1;0>:f      r51.0<1>:f      
        mad (8|M0)               r129.0<1>:f   acc5.0<1;0>:f     r70.0<1;0>:f      r60.0<1>:f      
        mad (8|M0)               r121.0<1>:f   acc3.0<1;0>:f     r28.0<1;0>:f      r42.0<1>:f      
        mad (8|M0)               r160.0<1>:f   r197.0<0;0>:f     r126.0<1;0>:f     r196.0<0>:f      {Compacted}
        shr (8|M0)               r166.0<1>:ud  r38.0<1;1,0>:ud   4:w              
        shr (8|M0)               r187.0<1>:ud  r39.0<1;1,0>:ud   20:w              
        shr (8|M0)               r186.0<1>:ud  r39.0<1;1,0>:ud   8:w              
        shr (8|M0)               r188.0<1>:ud  r29.0<1;1,0>:ud   2:w              
        and (8|M0)               r148.0<1>:d   r148.0<1;1,0>:d   16:w               {Compacted}
        and (8|M0)               r153.0<1>:d   r153.0<1;1,0>:d   16:w               {Compacted}
        and (8|M0)               r141.0<1>:d   r141.0<1;1,0>:d   16:w               {Compacted}
        bfn.0xF8 (8|M0)          r113.0<1>:ud  r146.0<1;0>:ud    r33.5<0;0>:ud     r113.0<1>:ud     // s0&s1|s2
(W)     mul (1|M0)               r192.0<1>:f   r118.0<0;1,0>:f   r149.0<0;1,0>:f  {Compacted}
        bfn.0xF8 (8|M0)          r104.0<1>:ud  r135.0<1;0>:ud    r33.5<0;0>:ud     r104.0<1>:ud     // s0&s1|s2
(W)     mov (1|M0)               r198.0<1>:f   r151.0<0;1,0>:ud                 {Compacted}
        mov (8|M0)               r162.0<1>:f   r236.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r167.0<1>:f   r8.0<1;1,0>:ud                   {Compacted}
        mov (8|M0)               r182.0<1>:f   r13.0<1;1,0>:ud                  {Compacted}
        mad (8|M0)               r183.0<1>:f   r145.0<0;0>:f     r142.0<1;0>:f     r144.0<0>:f      {Compacted}
        mov (8|M0)               r190.0<1>:f   r25.0<1;1,0>:ud                  {Compacted,I@7}
        mad (8|M0)               r164.0<1>:f   r5.0<0;0>:f       r130.0<1;0>:f     r4.0<0>:f        {Compacted}
        mad (8|M0)               r174.0<1>:f   r97.0<0;0>:f      r138.0<1;0>:f     r96.0<0>:f       {Compacted}
        bfn.0xF8 (8|M0)          r136.0<1>:ud  r38.0<1;0>:ud     r33.5<0;0>:ud     r136.0<1>:ud     {I@7} // s0&s1|s2
        mad (8|M0)               r165.0<1>:f   acc7.0<1;0>:f     acc6.0<1;0>:f     r68.0<1>:f      
        mul (8|M0)               r140.0<1>:f   acc4.0<1;1,0>:f   r77.0<1;1,0>:f   {Compacted,$5.dst}
        shr (8|M0)               r196.0<1>:ud  r29.0<1;1,0>:ud   11:w              
        bfn.0xEA (8|M0)          r197.0<1>:ud  r147.0<1;0>:ud    r156.0<1;0>:ud    r33.4<0>:ud      // s0|s1&s2
        mad (8|M0)               r158.0<1>:f   r125.0<1;0>:f     r124.0<1;0>:f     r50.0<1>:f       {Compacted}
        mad (8|M0)               r161.0<1>:f   r129.0<1;0>:f     r128.0<1;0>:f     r59.0<1>:f       {Compacted}
        add (8|M0)               r157.0<1>:f   r49.0<1;1,0>:f    r121.0<1;1,0>:f  {Compacted}
        shr (8|M0)               r218.0<1>:ud  r39.0<1;1,0>:ud   12:w              
        shr (8|M0)               r221.0<1>:ud  r29.0<1;1,0>:ud   3:w              
        and (8|M0)               r188.0<1>:d   r188.0<1;1,0>:d   16:w               {Compacted,I@7}
        bfn.0xF8 (8|M0)          r148.0<1>:ud  r186.0<1;0>:ud    r33.5<0;0>:ud     r148.0<1>:ud     {I@7} // s0&s1|s2
        bfn.0xF8 (8|M0)          r153.0<1>:ud  r187.0<1;0>:ud    r33.5<0;0>:ud     r153.0<1>:ud     {I@7} // s0&s1|s2
        bfn.0xF8 (8|M0)          r141.0<1>:ud  r166.0<1;0>:ud    r33.5<0;0>:ud     r141.0<1>:ud     {I@7} // s0&s1|s2
        mov (8|M0)               r219.0<1>:f   r113.0<1;1,0>:ud                 {Compacted,I@7}
        mov (8|M0)               r214.0<1>:f   r104.0<1;1,0>:ud                 {Compacted,I@7}
(W)     mul (1|M0)               r224.0<1>:f   r118.0<0;1,0>:f   r198.0<0;1,0>:f  {Compacted}
        mad (8|M0)               r204.0<1>:f   r5.0<0;0>:f       r162.0<1;0>:f     r4.0<0>:f        {Compacted}
        mad (8|M0)               r208.0<1>:f   r97.0<0;0>:f      r167.0<1;0>:f     r96.0<0>:f       {Compacted}
        mad (8|M0)               r215.0<1>:f   r145.0<0;0>:f     r182.0<1;0>:f     r144.0<0>:f      {Compacted}
        mul (8|M0)               r183.0<1>:f   r183.0<1;1,0>:f   r85.0<1;1,0>:f   {Compacted,$6.dst}
        mad (8|M0)               r220.0<1>:f   r193.0<0;0>:f     r190.0<1;0>:f     r192.0<0>:f      {Compacted}
        mov (8|M0)               r206.0<1>:f   r136.0<1;1,0>:ud                 {Compacted,I@7}
        mad (8|M0)               r205.0<1>:f   r165.0<1;0>:f     r164.0<1;0>:f     r67.0<1>:f       {Compacted}
        mad (8|M0)               r209.0<1>:f   r140.0<1;0>:f     r174.0<1;0>:f     r76.0<1>:f       {Compacted}
        and (8|M0)               r196.0<1>:d   r196.0<1;1,0>:d   16:w               {Compacted,I@7}
        mov (8|M0)               r222.0<1>:f   r197.0<1;1,0>:ud                 {Compacted,I@7}
        mad (8|M0)               r201.0<1>:f   r161.0<1;0>:f     r160.0<1;0>:f     r58.0<1>:f       {Compacted}
        add (8|M0)               r200.0<1>:f   r157.0<1;1,0>:f   r158.0<1;1,0>:f  {Compacted}
        shr (8|M0)               r234.0<1>:ud  r39.0<1;1,0>:ud   4:w              
        and (8|M0)               r221.0<1>:d   r221.0<1;1,0>:d   16:w               {Compacted,I@7}
        bfn.0xF8 (8|M0)          r188.0<1>:ud  r39.0<1;0>:ud     r33.5<0;0>:ud     r188.0<1>:ud     {I@7} // s0&s1|s2
        mov (8|M0)               r235.0<1>:f   r148.0<1;1,0>:ud                 {Compacted,I@7}
        mov (8|M0)               r6.0<1>:f     r153.0<1;1,0>:ud                 {Compacted,I@6}
        mov (8|M0)               r230.0<1>:f   r141.0<1;1,0>:ud                 {Compacted,I@5}
        mad (8|M0)               r2.0<1>:f     r193.0<0;0>:f     r219.0<1;0>:f     r192.0<0>:f      {Compacted}
        mad (8|M0)               r232.0<1>:f   r145.0<0;0>:f     r214.0<1;0>:f     r144.0<0>:f      {Compacted}
        mad (8|M0)               r233.0<1>:f   r183.0<1;0>:f     r215.0<1;0>:f     r84.0<1>:f       {Compacted}
        mul (8|M0)               r220.0<1>:f   r220.0<1;1,0>:f   r93.0<1;1,0>:f   {Compacted,$7.dst}
        mad (8|M0)               r228.0<1>:f   r97.0<0;0>:f      r206.0<1;0>:f     r96.0<0>:f       {Compacted}
        mad (8|M0)               r227.0<1>:f   r205.0<1;0>:f     r204.0<1;0>:f     r66.0<1>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   r209.0<1;0>:f     r208.0<1;0>:f     r75.0<1>:f       {Compacted}
        bfn.0xF8 (8|M0)          r196.0<1>:ud  r218.0<1;0>:ud    r33.5<0;0>:ud     r196.0<1>:ud     {I@4} // s0&s1|s2
        mad (8|M0)               acc7.0<1>:f   r225.0<0;0>:f     r222.0<1;0>:f     r224.0<0>:f      {Compacted}
        add (8|M0)               acc6.0<1>:f   r200.0<1;1,0>:f   r201.0<1;1,0>:f  {Compacted}
        bfn.0xF8 (8|M0)          r221.0<1>:ud  r234.0<1;0>:ud    r33.5<0;0>:ud     r221.0<1>:ud     {I@3} // s0&s1|s2
        mov (8|M0)               r14.0<1>:f    r188.0<1;1,0>:ud                 {Compacted,I@3}
        mad (8|M0)               r16.0<1>:f    r193.0<0;0>:f     r235.0<1;0>:f     r192.0<0>:f      {Compacted}
        mad (8|M0)               r19.0<1>:f    r225.0<0;0>:f     r6.0<1;0>:f       r224.0<0>:f      {Compacted}
        mad (8|M0)               acc5.0<1>:f   r145.0<0;0>:f     r230.0<1;0>:f     r144.0<0>:f      {Compacted}
        mad (8|M0)               acc3.0<1>:f   r233.0<1;0>:f     r232.0<1;0>:f     r83.0<1>:f       {Compacted,F@7}
        mad (8|M0)               acc4.0<1>:f   r220.0<1;0>:f     r2.0<1;0>:f       r92.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r9.0<1>:f     acc2.0<1;0>:f     r228.0<1;0>:f     r74.0<1>:f       {F@7}
        mov (8|M0)               r18.0<1>:f    r196.0<1;1,0>:ud                 {Compacted,I@2}
        mul (8|M0)               acc7.0<1>:f   acc7.0<1;1,0>:f   r101.0<1;1,0>:f  {Compacted,$8.dst}
        add (8|M0)               acc6.0<1>:f   acc6.0<1;1,0>:f   r227.0<1;1,0>:f  {Compacted}
        mov (8|M0)               r30.0<1>:f    r221.0<1;1,0>:ud                 {Compacted,I@1}
        mad (8|M0)               acc2.0<1>:f   r193.0<0;0>:f     r14.0<1;0>:f      r192.0<0>:f      {Compacted,F@7}
        mad (8|M0)               r21.0<1>:f    acc3.0<1;0>:f     acc5.0<1;0>:f     r82.0<1>:f      
        mad (8|M0)               acc4.0<1>:f   acc4.0<1;0>:f     r16.0<1;0>:f      r91.0<1>:f      
        mad (8|M0)               acc5.0<1>:f   r225.0<0;0>:f     r18.0<1;0>:f      r224.0<0>:f      {Compacted,F@7}
        mad (8|M0)               acc7.0<1>:f   acc7.0<1;0>:f     r19.0<1;0>:f      r100.0<1>:f     
        add (8|M0)               acc6.0<1>:f   acc6.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted}
        mad (8|M0)               acc3.0<1>:f   r225.0<0;0>:f     r30.0<1;0>:f      r224.0<0>:f      {Compacted,F@7}
        mad (8|M0)               acc2.0<1>:f   acc4.0<1;0>:f     acc2.0<1;0>:f     r90.0<1>:f      
(W)     mov (1|M0)               r44.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc7.0<1;0>:f     acc5.0<1;0>:f     r99.0<1>:f       {I@1}
        add (8|M0)               acc1.0<1>:f   acc6.0<1;1,0>:f   r21.0<1;1,0>:f   {Compacted,F@7}
(W)     add (1|M0)               r33.2<1>:ud   r44.0<0;1,0>:ud   r33.2<0;1,0>:ud 
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc3.0<1;0>:f     r98.0<1>:f      
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   acc2.0<1;1,0>:f 
        add (8|M0)               r49.0<1>:f    acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
(~f1.1) goto (8|M0)                          L4856                  L4856                
L4824:
(W)     mov (1|M0)               r35.5<1>:d    r65.0<0;1,0>:d                  
(W)     jmpi                                 L536                                
L4856:
        join (8|M0)                          L5088                                
L4872:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                             
        mov (8|M0)               r2.0<1>:ud    r49.0<1;1,0>:ud                  {F@1}
        cmp (8|M0)    (eq)f0.0   null<1>:w     r35.0<1;1,0>:w    0:w              
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@2}
(W)     add (4|M0)               r4.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r5.0<1>:f     r4.0<0;1,0>:f     r4.2<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r5.1<1>:f     r4.1<0;1,0>:f     r4.3<0;1,0>:f   
(W)     add (1|M0)               r72.0<1>:f    r5.0<0;1,0>:f     r5.1<0;1,0>:f    {Compacted,F@1}
(~f0.0) goto (8|M0)                          L5088                  L5088                
L5000:
(W)     shl (1|M0)               r2.0<1>:d     r33.0<0;1,0>:d    2:w               {Compacted}
(W)     shr (1|M0)               r3.0<1>:ud    r33.0<0;1,0>:ud   30:w              
(W)     addc (1|M0)              r4.0<1>:ud    r2.0<0;1,0>:ud    r1.4<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,F@1}
(W)     mov (1|M0)               r6.0<2>:f     r4.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r6.1<2>:ud    r5.0<0;0>:ud      r3.0<0;0>:ud      r1.5<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r6      r72:1   0x0            0x02008584           {A@1,$11} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L5088:
        join (8|M0)                          L5104                                
L5104:
(W)     mov (8|M0)               r255.0<1>:f   r32.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r255    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L5128:
(W)     mov (16|M0)              null<1>:ud    0xA09547BC:ud                             
(W)     mov (16|M0)              null<1>:ud    0xE9413C04:ud                             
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
