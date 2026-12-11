L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r99.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     shl (1|M0)               r2.3<1>:d     r99.1<0;1,0>:d    4:w               {A@1}
(W)     add (1|M0)               r109.0<1>:d   r99.8<0;1,0>:ub   r2.3<0;1,0>:d    {I@1}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r109.0<0;1,0>:ud  r2.1<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L5464                  L5464                
L176:
(W)     mov (1|M0)               r109.1<1>:d   r99.6<0;1,0>:d                  
(W)     shr (1|M0)               r109.2<1>:ud  r2.0<0;1,0>:ud    8:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r109.1<0;1,0>:ud  r2.4<0;1,0>:uw   {I@2}
(W)     shl (1|M0)               r5.0<1>:d     r109.1<0;1,0>:d   2:w               {Compacted}
(W)     mach (1|M0)              r4.0<1>:ud    r109.1<0;1,0>:ud  r2.2<0;1,0>:ud   {AccWrEn}
(W)     shr (1|M0)               r6.0<1>:ud    r109.1<0;1,0>:ud  30:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r7.0<1>:ud    r5.0<0;1,0>:ud    r1.4<0;1,0>:ud   {AccWrEn,I@4}
(W)     mov (8|M0)               r110.0<1>:w   0x76543210:v                              
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r10.0<2>:f    r7.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r10.1<2>:ud   r8.0<0;0>:ud      r6.0<0;0>:ud      r1.5<0>:ud       {I@1}
        shl (8|M0)               r28.0<1>:w    r110.0<1;1,0>:w   2:w              
(W)     send.ugm (1|M0)          r11      r10     null:0  0x0            0x02108580           {A@1,$1} // wr:1+0, rd:1; load.ugm.d32x1t.a64
        mov (8|M0)               r29.0<1>:d    r28.0<1;1,0>:uw                  {I@1}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r109.2<0;1,0>:d   0:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r11.0<0;1,0>:ud   r2.2<0;1,0>:uw   {$1.dst}
(W)     mach (1|M0)              r13.0<1>:ud   r11.0<0;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r12.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r14.0<1>:ud   r12.0<0;1,0>:ud   r109.0<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0)               r15.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r14.0<0;1,0>:ud   r109.4<0;1,0>:uw {I@2}
(W)     mach (1|M0)              r18.0<1>:ud   r14.0<0;1,0>:ud   r109.2<0;1,0>:ud {AccWrEn}
(W)     add (1|M0)               r16.0<1>:ud   r15.0<0;1,0>:ud   r13.0<0;1,0>:ud  {Compacted,I@3}
(W)     mov (1|M0)               r17.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r109.2<0;1,0>:ud  r16.0<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r19.0<1>:d    r109.2<0;1,0>:ud  r16.0<0;1,0>:d  
(W)     mul (1|M0)               acc0.0<1>:ud  r17.0<0;1,0>:ud   0xB0:uw              {I@3}
(W)     mach (1|M0)              r22.0<1>:ud   r17.0<0;1,0>:ud   0xB0:ud              {AccWrEn}
(W)     add (1|M0)               r20.0<1>:d    r18.0<0;1,0>:d    r19.0<0;1,0>:d   {Compacted,I@3}
(W)     mov (1|M0)               r21.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               r23.0<1>:d    r20.0<0;1,0>:d    0xB0:uw              {I@2}
(W)     addc (1|M0)              r111.0<1>:ud  r21.0<0;1,0>:ud   r1.2<0;1,0>:ud   {AccWrEn,I@2}
(W)     add (1|M0)               r26.0<1>:d    r22.0<0;1,0>:d    r23.0<0;1,0>:d   {Compacted,I@2}
(W)     mov (1|M0)               r27.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r30.0<1>:ud   r3.0<0;1,0>:ud    r29.0<1;1,0>:ud  {AccWrEn,Compacted}
(W)     add3 (1|M0)              r109.3<1>:ud  r27.0<0;0>:ud     r26.0<0;0>:ud     r1.3<0>:ud       {I@2}
        add (8|M0)               r38.0<1>:ud   acc0.0<1;1,0>:ud  r4.0<0;1,0>:ud  
        shl (8|M0)               r39.0<1>:d    r30.0<1;1,0>:d    2:w               {Compacted,I@3}
        shr (8|M0)               r30.0<1>:ud   r30.0<1;1,0>:ud   30:w              
        shl (8|M0)               r38.0<1>:d    r38.0<1;1,0>:d    2:w               {Compacted,I@3}
        addc (8|M0)              r112.0<1>:ud  r39.0<1;1,0>:ud   r1.0<0;1,0>:ud   {AccWrEn,Compacted,I@3}
        or (8|M0)                r38.0<1>:d    r38.0<1;1,0>:d    r30.0<1;1,0>:d   {Compacted,I@2}
        add3 (8|M0)              r113.0<1>:ud  acc0.0<1;0>:ud    r38.0<1;0>:ud     r1.1<0>:ud       {I@1}
(~f0.1) goto (8|M0)                          L784                  L784                
L760:
        mov (8|M0)               r114.0<1>:f   0.0:f                               {Compacted}
        goto (8|M0)                          L784                  L5144                
L784:
        join (8|M0)                          L5144                                
L800:
(W)     mov (1|M0)               r109.4<1>:d   16:w                              
(W)     mov (1|M0)               r109.5<1>:d   48:w                              
(W)     mov (1|M0)               r109.6<1>:d   15:w                              
(W)     mov (1|M0)               r109.7<1>:d   0:w                              
        mov (8|M0)               r114.0<1>:f   0.0:f                               {Compacted}
(W)     mov (1|M0)               r110.4<1>:d   r111.0<0;1,0>:d                 
L888:
        addc (8|M0)              r3.0<1>:ud    r112.0<1;1,0>:ud  0x80:ud              {AccWrEn,Compacted}
(W)     mov (1|M0)               r28.0<2>:d    r110.4<0;1,0>:d                  {I@2}
        mov (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r5.0<1>:ud    r112.0<1;1,0>:ud  0x100:ud              {AccWrEn,Compacted}
(W)     mov (1|M0)               r28.1<2>:d    r109.3<0;1,0>:d                 
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r7.0<1>:ud    r112.0<1;1,0>:ud  0x180:ud              {AccWrEn,Compacted}
(W)     send.ugm (1|M0)          r30      r28     null:0  0x0            0x0210B580           {A@3,$2} // wr:1+0, rd:1; load.ugm.d32x4t.a64
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r9.0<1>:ud    r112.0<1;1,0>:ud  0x200:ud              {AccWrEn,Compacted}
        mov (8|M0)               r32.0<2>:d    r112.0<1;1,0>:d                 
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r11.0<1>:ud   r112.0<1;1,0>:ud  0x280:ud              {AccWrEn,Compacted}
        mov (8|M0)               r32.1<2>:d    r113.0<1;1,0>:d                 
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r13.0<1>:ud   r112.0<1;1,0>:ud  0x300:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r34      r32     null:0  0x0            0x04403580           {A@3,$3} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r15.0<1>:ud   r112.0<1;1,0>:ud  0x380:ud              {AccWrEn,Compacted}
        add (8|M0)               r38.1<2>:ud   r4.0<1;1,0>:ud    r113.0<1;1,0>:ud {Compacted}
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r17.0<1>:ud   r110.4<0;1,0>:ud  0x30:ud              {AccWrEn}
        mov (8|M0)               r38.0<2>:d    r3.0<1;1,0>:d                   
(W)     mov (1|M0)               r18.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r19.0<1>:ud   r110.4<0;1,0>:ud  0x10:ud              {AccWrEn}
(W)     mov (1|M0)               r20.0<2>:f    r17.0<0;1,0>:f                   {Compacted,I@4}
(W)     add (1|M0)               r20.1<2>:ud   r18.0<0;1,0>:ud   r109.3<0;1,0>:ud {I@2}
(W)     mov (1|M0)               r21.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r23.0<2>:f    r19.0<0;1,0>:f                   {Compacted,I@3}
(W)     mov (2|M0)               r22.0<1>:f    r20.0<1;1,0>:f                   {Compacted,A@2}
(W)     add (1|M0)               r23.1<2>:ud   r21.0<0;1,0>:ud   r109.3<0;1,0>:ud {I@1}
        sync.nop                             null                             {Compacted,F@1}
(W)     send.ugm (1|M0)          r24      r22     null:0  0x0            0x0240E580           {$4} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     mov (2|M0)               r29.0<1>:f    r23.0<1;1,0>:f                   {Compacted,I@1}
        send.ugm (8|M0)          r42      r38     null:0  0x0            0x04403580           {$5} // wr:2+0, rd:4; load.ugm.d32x4.a64
(W)     send.ugm (1|M0)          r31      r29     null:0  0x0            0x0210C580           {A@1,$6} // wr:1+0, rd:1; load.ugm.d32x8t.a64
        add (8|M0)               r46.1<2>:ud   r6.0<1;1,0>:ud    r113.0<1;1,0>:ud {Compacted}
        mov (8|M0)               r46.0<2>:d    r5.0<1;1,0>:d                   
        add (8|M0)               r54.1<2>:ud   r8.0<1;1,0>:ud    r113.0<1;1,0>:ud {Compacted}
        send.ugm (8|M0)          r50      r46     null:0  0x0            0x04403580           {A@2,$7} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r54.0<2>:d    r7.0<1;1,0>:d                   
        add (8|M0)               r62.1<2>:ud   r10.0<1;1,0>:ud   r113.0<1;1,0>:ud {Compacted}
        send.ugm (8|M0)          r58      r54     null:0  0x0            0x04403580           {A@2,$8} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r62.0<2>:d    r9.0<1;1,0>:d                   
        add (8|M0)               r70.1<2>:ud   r12.0<1;1,0>:ud   r113.0<1;1,0>:ud {Compacted}
        send.ugm (8|M0)          r66      r62     null:0  0x0            0x04403580           {A@2,$9} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r70.0<2>:d    r11.0<1;1,0>:d                  
        add (8|M0)               r78.1<2>:ud   r14.0<1;1,0>:ud   r113.0<1;1,0>:ud {Compacted}
        send.ugm (8|M0)          r74      r70     null:0  0x0            0x04403580           {A@2,$10} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r78.0<2>:d    r13.0<1;1,0>:d                  
        add (8|M0)               r86.1<2>:ud   r16.0<1;1,0>:ud   r113.0<1;1,0>:ud {Compacted}
        send.ugm (8|M0)          r82      r78     null:0  0x0            0x04403580           {A@2,$11} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r86.0<2>:d    r15.0<1;1,0>:d                  
(W)     add (1|M0)               r109.7<1>:d   r109.7<0;1,0>:d   1:w              
        send.ugm (8|M0)          r90      r86     null:0  0x0            0x04403580           {A@2,$12} // wr:2+0, rd:4; load.ugm.d32x4.a64
(W)     addc (1|M0)              r115.0<1>:ud  r110.4<0;1,0>:ud  0xB0:ud              {AccWrEn}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r109.7<0;1,0>:ud  r109.2<0;1,0>:ud {I@2}
(W)     and (2|M0)               r96.0<1>:d    r30.1<1;1,0>:d    63:w               {Compacted,$2.dst}
(W)     shr (1|M0)               r101.0<1>:ud  r30.1<0;1,0>:ud   8:w              
(W)     shr (1|M0)               r102.0<1>:ud  r30.2<0;1,0>:ud   8:w              
(W)     mov (1|M0)               r3.0<1>:f     r30.0<0;1,0>:hf                 
(W)     mov (1|M0)               r5.0<1>:f     r30.1<0;1,0>:hf                 
(W)     shr (1|M0)               r14.0<1>:ud   r30.1<0;1,0>:ud   16:w              
(W)     shr (1|M0)               r15.0<1>:ud   r30.2<0;1,0>:ud   16:w              
(W)     mov (1|M0)               r2.3<1>:f     r96.0<0;1,0>:ud                  {Compacted,I@5}
(W)     mov (1|M0)               r4.0<1>:f     r96.1<0;1,0>:ud                  {Compacted}
(W)     and (1|M0)               r6.0<1>:d     r101.0<0;1,0>:d   63:w               {Compacted,I@4}
(W)     and (1|M0)               r7.0<1>:d     r102.0<0;1,0>:d   63:w               {Compacted,I@4}
(W)     shr (1|M0)               r57.0<1>:ud   r30.1<0;1,0>:ud   24:w              
(W)     shr (1|M0)               r62.0<1>:ud   r30.2<0;1,0>:ud   24:w               {$9.src}
(W)     shr (1|M0)               r64.0<1>:ud   r30.1<0;1,0>:ud   2:w              
(W)     shr (1|M0)               r65.0<1>:ud   r30.2<0;1,0>:ud   2:w              
        sync.nop                             null                             {Compacted,$7.src}
(W)     and (1|M0)               r47.0<1>:d    r14.0<0;1,0>:d    63:w               {Compacted,I@7}
(W)     and (1|M0)               r48.0<1>:d    r15.0<0;1,0>:d    63:w               {Compacted,I@7}
(W)     mul (1|M0)               r28.0<1>:f    r3.0<0;1,0>:f     r2.3<0;1,0>:f    {Compacted,F@2}
        sync.nop                             null                             {Compacted,$6.src}
(W)     mul (1|M0)               r29.0<1>:f    r5.0<0;1,0>:f     -r4.0<0;1,0>:f   {Compacted,F@2}
(W)     mov (1|M0)               r41.0<1>:f    r6.0<0;1,0>:ud                   {Compacted,I@7}
(W)     mov (1|M0)               r46.0<1>:f    r7.0<0;1,0>:ud                   {Compacted,I@7}
(W)     shr (1|M0)               r11.0<1>:ud   r30.2<0;1,0>:ud   10:w              
(W)     and (1|M0)               r104.0<1>:d   r57.0<0;1,0>:d    63:w               {Compacted,I@7}
(W)     and (1|M0)               r105.0<1>:d   r62.0<0;1,0>:d    63:w               {Compacted,I@7}
        shr (8|M0)               r94.0<1>:ud   r24.0<1;1,0>:ud   4:w               {$4.dst}
        and (8|M0)               r95.0<1>:d    r24.0<1;1,0>:d    252645135:d              
        and (8|M0)               r103.0<1>:d   r94.0<1;1,0>:d    252645135:d               {I@2}
        shr (8|M0)               acc2.0<1>:ud  r31.0<1;1,0>:ud   20:w               {$6.dst}
        mov (8|M0)               r100.0<1>:ud  r95.3<4;1,0>:ub                  {I@3}
        shr (8|M0)               r13.0<1>:ud   r25.0<1;1,0>:ud   4:w              
        and (8|M0)               r16.0<1>:d    r25.0<1;1,0>:d    252645135:d              
        shr (8|M0)               r106.0<1>:ud  r31.0<1;1,0>:ud   12:w              
        mov (8|M0)               r108.0<1>:ud  r95.2<4;1,0>:ub                 
        shr (8|M0)               r10.0<1>:ud   r31.0<1;1,0>:ud   21:w              
        mov (8|M0)               r12.0<1>:ud   r103.3<4;1,0>:ub                 {I@7}
        bfn.0xF8 (8|M0)          r100.0<1>:ud  acc2.0<1;0>:ud    r109.4<0;0>:ud    r100.0<1>:ud     {I@7} // s0&s1|s2
        shr (8|M0)               r18.0<1>:ud   r31.0<1;1,0>:ud   4:w              
        mov (8|M0)               r20.0<1>:ud   r95.1<4;1,0>:ub                 
        shr (8|M0)               acc2.0<1>:ud  r31.0<1;1,0>:ud   13:w              
        shr (8|M0)               r54.0<1>:ud   r31.0<1;1,0>:ud   22:w               {$8.src}
        mov (8|M0)               r40.0<1>:ud   r103.2<4;1,0>:ub                
        and (8|M0)               r63.0<1>:d    r13.0<1;1,0>:d    252645135:d              
        mov (8|M0)               r56.0<1>:ud   r16.3<4;1,0>:ub                 
        bfn.0xF8 (8|M0)          r108.0<1>:ud  r106.0<1;0>:ud    r109.4<0;0>:ud    r108.0<1>:ud     {I@7} // s0&s1|s2
        bfn.0xF8 (8|M0)          r12.0<1>:ud   r10.0<1;0>:ud     r109.4<0;0>:ud    r12.0<1>:ud      {I@7} // s0&s1|s2
        mov (8|M0)               r22.0<1>:f    r100.0<1;1,0>:ud                 {Compacted,I@7}
(W)     and (1|M0)               r5.1<1>:d     r64.0<0;1,0>:d    48:w               {Compacted}
(W)     and (1|M0)               r8.0<1>:d     r65.0<0;1,0>:d    48:w               {Compacted}
(W)     mov (1|M0)               r101.0<1>:f   r47.0<0;1,0>:ud                  {Compacted}
(W)     mov (1|M0)               r102.0<1>:f   r48.0<0;1,0>:ud                  {Compacted}
(W)     shr (1|M0)               r6.0<1>:ud    r30.3<0;1,0>:ud   4:w               {F@5}
(W)     mul (1|M0)               r96.0<1>:f    r3.0<0;1,0>:f     r41.0<0;1,0>:f   {Compacted}
(W)     mul (1|M0)               r97.0<1>:f    r5.0<0;1,0>:f     -r46.0<0;1,0>:f  {Compacted,F@5}
        shr (8|M0)               r4.0<1>:ud    r26.0<1;1,0>:ud   4:w              
        and (8|M0)               r9.0<1>:d     r26.0<1;1,0>:d    252645135:d              
        shl (8|M0)               r70.0<1>:d    r31.0<1;1,0>:d    4:w               {Compacted,$10.src}
        mov (8|M0)               r72.0<1>:ud   r95.0<4;1,0>:ub                 
        shr (8|M0)               r86.0<1>:ud   r31.0<1;1,0>:ud   5:w               {$12.src}
        mov (8|M0)               r88.0<1>:ud   r103.1<4;1,0>:ub                
        shr (8|M0)               r98.0<1>:ud   r31.0<1;1,0>:ud   14:w              
        bfn.0xF8 (8|M0)          r20.0<1>:ud   r18.0<1;0>:ud     r109.4<0;0>:ud    r20.0<1>:ud      // s0&s1|s2
        bfn.0xF8 (8|M0)          r40.0<1>:ud   acc2.0<1;0>:ud    r109.4<0;0>:ud    r40.0<1>:ud      // s0&s1|s2
        bfn.0xF8 (8|M0)          r56.0<1>:ud   r54.0<1;0>:ud     r109.4<0;0>:ud    r56.0<1>:ud      // s0&s1|s2
        shr (8|M0)               r106.0<1>:ud  r31.0<1;1,0>:ud   23:w              
        mov (8|M0)               r78.0<1>:f    r108.0<1;1,0>:ud                 {Compacted,$11.src}
(W)     shr (1|M0)               r10.0<1>:ud   r30.1<0;1,0>:ud   10:w              
        mov (8|M0)               r94.0<1>:f    r12.0<1;1,0>:ud                  {Compacted}
        mov (8|M0)               r100.0<1>:ud  r16.2<4;1,0>:ub                  {F@7}
        mad (8|M0)               acc2.0<1>:f   r29.0<0;0>:f      r22.0<1;0>:f      r28.0<0>:f       {Compacted,I@5}
        mov (8|M0)               r108.0<1>:ud  r63.3<4;1,0>:ub                  {F@3}
(W)     shr (1|M0)               r96.1<1>:ud   r30.2<0;1,0>:ud   18:w              
(W)     and (1|M0)               r89.0<1>:d    r11.0<0;1,0>:d    48:w               {Compacted}
(W)     mov (1|M0)               r57.0<1>:f    r104.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r62.0<1>:f    r105.0<0;1,0>:ud                 {Compacted}
(W)     bfn.0xF8 (1|M0)          r64.0<1>:ud   r30.3<0;0>:ud     r109.6<0;0>:ud    r5.1<0>:ud       // s0&s1|s2
(W)     mul (1|M0)               r48.0<1>:f    r3.0<0;1,0>:f     r101.0<0;1,0>:f  {Compacted}
(W)     mul (1|M0)               r49.0<1>:f    r5.0<0;1,0>:f     -r102.0<0;1,0>:f {Compacted}
(W)     bfn.0xF8 (1|M0)          r65.0<1>:ud   r6.0<0;0>:ud      r109.6<0;0>:ud    r8.0<0>:ud       // s0&s1|s2
        mov (8|M0)               r73.0<1>:ud   r9.3<4;1,0>:ub                  
(W)     shr (1|M0)               r95.0<1>:ud   r30.1<0;1,0>:ud   18:w              
        bfn.0xF8 (8|M0)          r72.0<1>:ud   r70.0<1;0>:ud     r109.4<0;0>:ud    r72.0<1>:ud      // s0&s1|s2
        bfn.0xF8 (8|M0)          r88.0<1>:ud   r86.0<1;0>:ud     r109.4<0;0>:ud    r88.0<1>:ud      // s0&s1|s2
        shl (8|M0)               r18.0<1>:d    r31.0<1;1,0>:d    3:w               {Compacted}
        mov (8|M0)               r14.0<1>:f    r20.0<1;1,0>:ud                  {Compacted}
        shr (8|M0)               r38.0<1>:ud   r31.0<1;1,0>:ud   6:w               {$5.src}
        shr (8|M0)               r54.0<1>:ud   r31.0<1;1,0>:ud   15:w              
        mov (8|M0)               r46.0<1>:f    r56.0<1;1,0>:ud                  {Compacted}
        mad (8|M0)               r15.0<1>:f    r29.0<0;0>:f      r78.0<1;0>:f      r28.0<0>:f       {Compacted}
(W)     and (1|M0)               r80.0<1>:d    r10.0<0;1,0>:d    48:w               {Compacted}
        mad (8|M0)               acc3.0<1>:f   r97.0<0;0>:f      r94.0<1;0>:f      r96.0<0>:f       {Compacted,F@7}
        mov (8|M0)               r22.0<1>:f    r40.0<1;1,0>:ud                  {Compacted}
        bfn.0xF8 (8|M0)          r100.0<1>:ud  r98.0<1;0>:ud     r109.4<0;0>:ud    r100.0<1>:ud     // s0&s1|s2
        mul (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r37.0<1;1,0>:f   {Compacted,$3.dst}
        bfn.0xF8 (8|M0)          r108.0<1>:ud  r106.0<1;0>:ud    r109.4<0;0>:ud    r108.0<1>:ud     // s0&s1|s2
        shr (8|M0)               r70.0<1>:ud   r31.0<1;1,0>:ud   24:w              
(W)     shr (1|M0)               r86.0<1>:ud   r30.3<0;1,0>:ud   12:w              
        mov (8|M0)               r20.0<1>:ud   r103.0<4;1,0>:ub                 {F@6}
        mov (8|M0)               r56.0<1>:ud   r63.2<4;1,0>:ub                  {F@5}
(W)     shr (1|M0)               r78.0<1>:ud   r30.3<0;1,0>:ud   8:w               {F@4}
        and (8|M0)               r94.0<1>:d    r4.0<1;1,0>:d     252645135:d               {F@3}
        mov (8|M0)               r40.0<1>:ud   r16.1<4;1,0>:ub                  {F@2}
        shl (8|M0)               r107.0<1>:d   r31.0<1;1,0>:d    2:w               {Compacted}
(W)     shr (1|M0)               r47.0<1>:ud   r30.3<0;1,0>:ud   16:w              
        mov (8|M0)               r21.0<1>:ud   r9.2<4;1,0>:ub                  
        mov (8|M0)               r12.0<1>:ud   r63.1<4;1,0>:ub                 
(W)     mul (1|M0)               r17.0<1>:f    r5.0<0;1,0>:f     -r62.0<0;1,0>:f  {Compacted}
(W)     mov (1|M0)               r28.1<1>:f    r65.0<0;1,0>:ud                  {Compacted}
(W)     and (1|M0)               r48.1<1>:d    r95.0<0;1,0>:d    48:w               {Compacted}
        mad (8|M0)               r101.0<1>:f   r29.0<0;0>:f      r14.0<1;0>:f      r28.0<0>:f       {Compacted}
        mad (8|M0)               r7.0<1>:f     r49.0<0;0>:f      r46.0<1;0>:f      r48.0<0>:f       {Compacted}
        shr (8|M0)               r10.0<1>:ud   r31.0<1;1,0>:ud   7:w              
        mul (8|M0)               r23.0<1>:f    acc3.0<1;1,0>:f   r45.0<1;1,0>:f   {Compacted,$5.dst}
        mov (8|M0)               r98.0<1>:f    r72.0<1;1,0>:ud                  {Compacted}
        mov (8|M0)               r6.0<1>:f     r100.0<1;1,0>:ud                 {Compacted}
        mad (8|M0)               r102.0<1>:f   acc2.0<1;0>:f     r15.0<1;0>:f      r36.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   r97.0<0;0>:f      r22.0<1;0>:f      r96.0<0>:f       {Compacted}
        bfn.0xF8 (8|M0)          r73.0<1>:ud   r70.0<1;0>:ud     r109.4<0;0>:ud    r73.0<1>:ud      // s0&s1|s2
        mov (8|M0)               r103.0<1>:f   r88.0<1;1,0>:ud                  {Compacted}
(W)     bfn.0xF8 (1|M0)          r30.4<1>:ud   r86.0<0;0>:ud     r109.6<0;0>:ud    r89.0<0>:ud      // s0&s1|s2
        bfn.0xF8 (8|M0)          r20.0<1>:ud   r18.0<1;0>:ud     r109.4<0;0>:ud    r20.0<1>:ud      // s0&s1|s2
        bfn.0xF8 (8|M0)          r56.0<1>:ud   r54.0<1;0>:ud     r109.4<0;0>:ud    r56.0<1>:ud      // s0&s1|s2
        mov (8|M0)               r4.0<1>:ud    r16.0<4;1,0>:ub                 
(W)     bfn.0xF8 (1|M0)          r29.1<1>:ud   r78.0<0;0>:ud     r109.6<0;0>:ud    r80.0<0>:ud      // s0&s1|s2
        mov (8|M0)               r41.0<1>:ud   r94.3<4;1,0>:ub                 
        bfn.0xF8 (8|M0)          r40.0<1>:ud   r38.0<1;0>:ud     r109.4<0;0>:ud    r40.0<1>:ud      // s0&s1|s2
        and (8|M0)               r62.0<1>:d    r27.0<1;1,0>:d    252645135:d               {F@7}
        mov (8|M0)               r14.0<1>:f    r108.0<1;1,0>:ud                 {Compacted}
        shr (8|M0)               r46.0<1>:ud   r27.0<1;1,0>:ud   4:w               {F@7}
(W)     mov (1|M0)               r22.0<1>:f    r64.0<0;1,0>:ud                  {Compacted}
        shr (8|M0)               r18.0<1>:ud   r31.0<1;1,0>:ud   16:w              
(W)     shr (1|M0)               r54.0<1>:ud   r30.3<0;1,0>:ud   20:w              
(W)     mul (1|M0)               r16.0<1>:f    r3.0<0;1,0>:f     r57.0<0;1,0>:f   {Compacted,I@7}
        shr (8|M0)               r38.0<1>:ud   r31.0<1;1,0>:ud   25:w              
(W)     shr (1|M0)               r64.0<1>:ud   r30.1<0;1,0>:ud   26:w               {F@2}
(W)     and (1|M0)               r57.0<1>:d    r96.1<0;1,0>:d    48:w               {Compacted,F@1}
(W)     shr (1|M0)               r26.0<1>:ud   r30.3<0;1,0>:ud   28:w              
        shr (8|M0)               r11.0<1>:ud   r31.0<1;1,0>:ud   17:w              
        mov (8|M0)               r13.0<1>:ud   r94.2<4;1,0>:ub                 
        shl (8|M0)               r95.0<1>:d    r31.0<1;1,0>:d    1:w               {Compacted}
        mul (8|M0)               r7.0<1>:f     r7.0<1;1,0>:f     r53.0<1;1,0>:f   {Compacted,$7.dst}
        bfn.0xF8 (8|M0)          r12.0<1>:ud   r10.0<1;0>:ud     r109.4<0;0>:ud    r12.0<1>:ud      // s0&s1|s2
        mad (8|M0)               r72.0<1>:f    r29.0<0;0>:f      r98.0<1;0>:f      r28.0<0>:f       {Compacted}
        mov (8|M0)               r100.0<1>:ud  r63.0<4;1,0>:ub                 
        mad (8|M0)               r87.0<1>:f    r49.0<0;0>:f      r6.0<1;0>:f       r48.0<0>:f       {Compacted}
        mad (8|M0)               r81.0<1>:f    r23.0<1;0>:f      acc2.0<1;0>:f     r44.0<1>:f       {Compacted}
(W)     mov (1|M0)               r15.0<1>:f    r30.4<0;1,0>:ud                  {Compacted}
        mov (8|M0)               r79.0<1>:f    r20.0<1;1,0>:ud                  {Compacted}
(W)     bfn.0xF8 (1|M0)          r16.1<1>:ud   r47.0<0;0>:ud     r109.6<0;0>:ud    r48.1<0>:ud      // s0&s1|s2
        mad (8|M0)               r78.0<1>:f    r102.0<1;0>:f     r101.0<1;0>:f     r35.0<1>:f       {Compacted}
        mad (8|M0)               r80.0<1>:f    r97.0<0;0>:f      r103.0<1;0>:f     r96.0<0>:f       {Compacted}
        bfn.0xF8 (8|M0)          r4.0<1>:ud    r107.0<1;0>:ud    r109.4<0;0>:ud    r4.0<1>:ud       // s0&s1|s2
        mov (8|M0)               r86.0<1>:f    r40.0<1;1,0>:ud                  {Compacted}
        mov (8|M0)               r108.0<1>:ud  r9.1<4;1,0>:ub                  
(W)     mul (1|M0)               r8.0<1>:f     r3.0<0;1,0>:f     r22.0<0;1,0>:f   {Compacted}
        bfn.0xF8 (8|M0)          r21.0<1>:ud   r18.0<1;0>:ud     r109.4<0;0>:ud    r21.0<1>:ud      // s0&s1|s2
        bfn.0xF8 (8|M0)          r41.0<1>:ud   r38.0<1;0>:ud     r109.4<0;0>:ud    r41.0<1>:ud      // s0&s1|s2
(W)     and (1|M0)               r24.0<1>:d    r64.0<0;1,0>:d    48:w               {Compacted}
(W)     bfn.0xF8 (1|M0)          r17.1<1>:ud   r54.0<0;0>:ud     r109.6<0;0>:ud    r57.0<0>:ud      // s0&s1|s2
(W)     mul (1|M0)               r10.0<1>:f    r5.0<0;1,0>:f     -r28.1<0;1,0>:f  {Compacted,I@7}
(W)     shr (1|M0)               r28.0<1>:ud   r30.2<0;1,0>:ud   26:w               {F@7}
        mov (8|M0)               r6.0<1>:f     r73.0<1;1,0>:ud                  {Compacted}
        shr (8|M0)               r106.0<1>:ud  r31.0<1;1,0>:ud   8:w              
        mov (8|M0)               r20.0<1>:ud   r62.3<4;1,0>:ub                  {F@7}
        mov (8|M0)               r102.0<1>:f   r56.0<1;1,0>:ud                  {Compacted}
        mad (8|M0)               r103.0<1>:f   r17.0<0;0>:f      r14.0<1;0>:f      r16.0<0>:f       {Compacted}
(W)     shr (1|M0)               r22.0<1>:ud   r30.3<0;1,0>:ud   24:w               {F@5}
        shr (8|M0)               r18.0<1>:ud   r31.0<1;1,0>:ud   26:w              
(W)     mov (1|M0)               r14.0<1>:f    r29.1<0;1,0>:ud                  {Compacted}
        and (8|M0)               r29.0<1>:d    r46.0<1;1,0>:d    252645135:d               {F@1}
        shr (8|M0)               r70.0<1>:ud   r31.0<1;1,0>:ud   18:w              
        bfn.0xF8 (8|M0)          r13.0<1>:ud   r11.0<1;0>:ud     r109.4<0;0>:ud    r13.0<1>:ud      // s0&s1|s2
        bfn.0xF8 (8|M0)          r100.0<1>:ud  r95.0<1;0>:ud     r109.4<0;0>:ud    r100.0<1>:ud     // s0&s1|s2
        mad (8|M0)               r37.0<1>:f    r7.0<1;0>:f       r87.0<1;0>:f      r52.0<1>:f       {Compacted}
(W)     mul (1|M0)               r65.0<1>:f    r5.0<0;1,0>:f     -r15.0<0;1,0>:f  {Compacted}
        mad (8|M0)               r32.0<1>:f    r97.0<0;0>:f      r79.0<1;0>:f      r96.0<0>:f       {Compacted}
        mad (8|M0)               r33.0<1>:f    r81.0<1;0>:f      r80.0<1;0>:f      r43.0<1>:f       {Compacted}
        mov (8|M0)               r40.0<1>:ud   r9.0<4;1,0>:ub                  
        mad (8|M0)               r36.0<1>:f    r49.0<0;0>:f      r86.0<1;0>:f      r48.0<0>:f       {Compacted}
        mov (8|M0)               r38.0<1>:f    r12.0<1;1,0>:ud                  {Compacted}
        mov (8|M0)               r63.0<1>:f    r41.0<1;1,0>:ud                  {Compacted}
        shr (8|M0)               r54.0<1>:ud   r31.0<1;1,0>:ud   9:w              
(W)     mov (1|M0)               r73.0<1>:f    r16.1<0;1,0>:ud                  {Compacted}
        mad (8|M0)               acc2.0<1>:f   r10.0<0;0>:f      r6.0<1;0>:f       r8.0<0>:f        {Compacted}
        bfn.0xF8 (8|M0)          r108.0<1>:ud  r106.0<1;0>:ud    r109.4<0;0>:ud    r108.0<1>:ud     {I@7} // s0&s1|s2
        mov (8|M0)               r56.0<1>:ud   r94.1<4;1,0>:ub                 
        mad (8|M0)               r39.0<1>:f    r17.0<0;0>:f      r102.0<1;0>:f     r16.0<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r78.0<1;0>:f      r72.0<1;0>:f      r34.0<1>:f       {Compacted}
        mul (8|M0)               r103.0<1>:f   r103.0<1;1,0>:f   r61.0<1;1,0>:f   {Compacted,$8.dst}
        bfn.0xF8 (8|M0)          r20.0<1>:ud   r18.0<1;0>:ud     r109.4<0;0>:ud    r20.0<1>:ud      {I@7} // s0&s1|s2
        mov (8|M0)               r46.0<1>:f    r21.0<1;1,0>:ud                  {Compacted,I@7}
(W)     mul (1|M0)               r64.0<1>:f    r3.0<0;1,0>:f     r14.0<0;1,0>:f   {Compacted}
        mov (8|M0)               r88.0<1>:ud   r29.3<4;1,0>:ub                 
(W)     bfn.0xF8 (1|M0)          r79.0<1>:ud   r22.0<0;0>:ud     r109.6<0;0>:ud    r24.0<0>:ud      // s0&s1|s2
(W)     bfn.0xEA (1|M0)          r80.0<1>:ud   r26.0<0;0>:ud     r28.0<0;0>:ud     r109.5<0>:ud     {F@7} // s0|s1&s2
        shr (8|M0)               r86.0<1>:ud   r31.0<1;1,0>:ud   27:w               {F@7}
        mov (8|M0)               r34.0<1>:f    r4.0<1;1,0>:ud                   {Compacted}
        mov (8|M0)               r72.0<1>:ud   r62.2<4;1,0>:ub                  {F@5}
(W)     mov (1|M0)               r78.0<1>:f    r17.1<0;1,0>:ud                  {Compacted}
        mov (8|M0)               r98.0<1>:f    r100.0<1;1,0>:ud                 {Compacted,I@7}
        mad (8|M0)               r95.0<1>:f    r33.0<1;0>:f      r32.0<1;0>:f      r42.0<1>:f       {Compacted}
        bfn.0xF8 (8|M0)          r40.0<1>:ud   r31.0<1;0>:ud     r109.4<0;0>:ud    r40.0<1>:ud      {I@7} // s0&s1|s2
        mad (8|M0)               r97.0<1>:f    r37.0<1;0>:f      r36.0<1;0>:f      r51.0<1>:f       {Compacted}
        mov (8|M0)               r6.0<1>:f     r13.0<1;1,0>:ud                  {Compacted}
        mul (8|M0)               r47.0<1>:f    acc2.0<1;1,0>:f   r69.0<1;1,0>:f   {Compacted,$9.dst}
        shr (8|M0)               r106.0<1>:ud  r31.0<1;1,0>:ud   1:w              
        mov (8|M0)               r102.0<1>:f   r108.0<1;1,0>:ud                 {Compacted,I@7}
        bfn.0xF8 (8|M0)          r56.0<1>:ud   r54.0<1;0>:ud     r109.4<0;0>:ud    r56.0<1>:ud      {I@7} // s0&s1|s2
        add (8|M0)               r89.0<1>:f    r114.0<1;1,0>:f   acc3.0<1;1,0>:f 
        mad (8|M0)               r101.0<1>:f   r103.0<1;0>:f     r39.0<1;0>:f      r60.0<1>:f       {Compacted}
        mov (8|M0)               r21.0<1>:ud   r62.1<4;1,0>:ub                 
        shr (8|M0)               r14.0<1>:ud   r31.0<1;1,0>:ud   10:w               {F@7}
        mad (8|M0)               r12.0<1>:f    r65.0<0;0>:f      r63.0<1;0>:f      r64.0<0>:f       {Compacted}
        mov (8|M0)               r22.0<1>:f    r20.0<1;1,0>:ud                  {Compacted,A@7}
(W)     mul (1|M0)               r24.0<1>:f    r3.0<0;1,0>:f     r73.0<0;1,0>:f   {Compacted}
        shr (8|M0)               r26.0<1>:ud   r31.0<1;1,0>:ud   19:w              
        mov (8|M0)               r28.0<1>:ud   r29.2<4;1,0>:ub                 
        bfn.0xF8 (8|M0)          r88.0<1>:ud   r86.0<1;0>:ud     r109.4<0;0>:ud    r88.0<1>:ud      {I@7} // s0&s1|s2
        mad (8|M0)               acc3.0<1>:f   r49.0<0;0>:f      r34.0<1;0>:f      r48.0<0>:f       {Compacted}
        bfn.0xF8 (8|M0)          r72.0<1>:ud   r70.0<1;0>:ud     r109.4<0;0>:ud    r72.0<1>:ud      {I@7} // s0&s1|s2
        mad (8|M0)               acc2.0<1>:f   r17.0<0;0>:f      r38.0<1;0>:f      r16.0<0>:f       {Compacted}
(W)     mul (1|M0)               r25.0<1>:f    r5.0<0;1,0>:f     -r78.0<0;1,0>:f  {Compacted}
(W)     mov (1|M0)               r32.0<1>:f    r80.0<0;1,0>:ud                  {Compacted}
        mov (8|M0)               r108.0<1>:ud  r94.0<4;1,0>:ub                  {F@7}
(W)     mov (1|M0)               r30.0<1>:f    r79.0<0;1,0>:ud                  {Compacted}
        mad (8|M0)               r103.0<1>:f   r10.0<0;0>:f      r46.0<1;0>:f      r8.0<0>:f        {Compacted}
        mad (8|M0)               r36.0<1>:f    r17.0<0;0>:f      r98.0<1;0>:f      r16.0<0>:f       {Compacted}
        shr (8|M0)               r54.0<1>:ud   r31.0<1;1,0>:ud   11:w              
        mov (8|M0)               r42.0<1>:f    r56.0<1;1,0>:ud                  {Compacted,I@7}
        add (8|M0)               r33.0<1>:f    r89.0<1;1,0>:f    r95.0<1;1,0>:f   {Compacted}
        bfn.0xF8 (8|M0)          r21.0<1>:ud   r14.0<1;0>:ud     r109.4<0;0>:ud    r21.0<1>:ud      {I@7} // s0&s1|s2
        mul (8|M0)               r12.0<1>:f    r12.0<1;1,0>:f    r77.0<1;1,0>:f   {Compacted,$10.dst}
        bfn.0xF8 (8|M0)          r28.0<1>:ud   r26.0<1;0>:ud     r109.4<0;0>:ud    r28.0<1>:ud      {I@6} // s0&s1|s2
        mov (8|M0)               r48.0<1>:ud   r62.0<4;1,0>:ub                  {F@7}
        mad (8|M0)               r34.0<1>:f    r97.0<1;0>:f      acc3.0<1;0>:f     r50.0<1>:f       {Compacted}
        mov (8|M0)               r38.0<1>:f    r40.0<1;1,0>:ud                  {Compacted}
        mad (8|M0)               r37.0<1>:f    r101.0<1;0>:f     acc2.0<1;0>:f     r59.0<1>:f       {Compacted}
        mad (8|M0)               r52.0<1>:f    r25.0<0;0>:f      r22.0<1;0>:f      r24.0<0>:f       {Compacted,F@7}
(W)     mul (1|M0)               r65.1<1>:f    r5.0<0;1,0>:f     -r32.0<0;1,0>:f  {Compacted,F@7}
        bfn.0xF8 (8|M0)          r108.0<1>:ud  r106.0<1;0>:ud    r109.4<0;0>:ud    r108.0<1>:ud     {I@5} // s0&s1|s2
        mad (8|M0)               r46.0<1>:f    r65.0<0;0>:f      r6.0<1;0>:f       r64.0<0>:f       {Compacted}
(W)     mul (1|M0)               r64.1<1>:f    r3.0<0;1,0>:f     r30.0<0;1,0>:f   {Compacted}
        mad (8|M0)               r41.0<1>:f    r47.0<1;0>:f      r103.0<1;0>:f     r68.0<1>:f       {Compacted}
        mov (8|M0)               r56.0<1>:ud   r29.1<4;1,0>:ub                  {F@7}
        mov (8|M0)               r62.0<1>:f    r88.0<1;1,0>:ud                  {Compacted,I@3}
        mov (8|M0)               r50.0<1>:f    r72.0<1;1,0>:ud                  {Compacted}
        mad (8|M0)               r40.0<1>:f    r10.0<0;0>:f      r102.0<1;0>:f     r8.0<0>:f        {Compacted}
        shr (8|M0)               r47.0<1>:ud   r31.0<1;1,0>:ud   2:w               {F@4}
        shr (8|M0)               r94.0<1>:ud   r31.0<1;1,0>:ud   3:w              
        mad (8|M0)               r80.0<1>:f    r65.0<0;0>:f      r42.0<1;0>:f      r64.0<0>:f       {Compacted}
        mov (8|M0)               r86.0<1>:f    r21.0<1;1,0>:ud                  {Compacted}
        mov (8|M0)               r96.0<1>:ud   r29.0<4;1,0>:ub                 
        add (8|M0)               r70.0<1>:f    r33.0<1;1,0>:f    r34.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r71.0<1>:f    r37.0<1;0>:f      r36.0<1;0>:f      r58.0<1>:f       {Compacted}
        mul (8|M0)               r52.0<1>:f    r52.0<1;1,0>:f    r85.0<1;1,0>:f   {Compacted,$11.dst}
        mov (8|M0)               r78.0<1>:f    r108.0<1;1,0>:ud                 {Compacted,I@5}
        mad (8|M0)               r81.0<1>:f    r12.0<1;0>:f      r46.0<1;0>:f      r76.0<1>:f       {Compacted}
        bfn.0xF8 (8|M0)          r56.0<1>:ud   r54.0<1;0>:ud     r109.4<0;0>:ud    r56.0<1>:ud      {I@4} // s0&s1|s2
        mad (8|M0)               r72.0<1>:f    r10.0<0;0>:f      r38.0<1;0>:f      r8.0<0>:f        {Compacted}
        mad (8|M0)               r103.0<1>:f   r65.1<0;0>:f      r62.0<1;0>:f      r64.1<0>:f       {F@7}
        mad (8|M0)               r87.0<1>:f    r25.0<0;0>:f      r50.0<1;0>:f      r24.0<0>:f       {Compacted,F@7}
        mov (8|M0)               r102.0<1>:f   r28.0<1;1,0>:ud                  {Compacted}
        mad (8|M0)               r73.0<1>:f    r41.0<1;0>:f      r40.0<1;0>:f      r67.0<1>:f       {Compacted}
        bfn.0xF8 (8|M0)          r48.0<1>:ud   r47.0<1;0>:ud     r109.4<0;0>:ud    r48.0<1>:ud      {I@4} // s0&s1|s2
        bfn.0xF8 (8|M0)          r96.0<1>:ud   r94.0<1;0>:ud     r109.4<0;0>:ud    r96.0<1>:ud      {I@3} // s0&s1|s2
        add (8|M0)               r104.0<1>:f   r70.0<1;1,0>:f    r71.0<1;1,0>:f   {Compacted,F@7}
        mad (8|M0)               r108.0<1>:f   r65.0<0;0>:f      r78.0<1;0>:f      r64.0<0>:f       {Compacted,F@7}
        mad (8|M0)               r3.0<1>:f     r81.0<1;0>:f      r80.0<1;0>:f      r75.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r8.0<1>:f     r25.0<0;0>:f      r86.0<1;0>:f      r24.0<0>:f       {Compacted}
        mov (8|M0)               r10.0<1>:f    r56.0<1;1,0>:ud                  {Compacted,I@3}
        sync.nop                             null                             {Compacted,$12.dst}
        mul (8|M0)               r103.0<1>:f   r103.0<1;1,0>:f   r93.0<1;1,0>:f   {Compacted,F@7}
        mad (8|M0)               r9.0<1>:f     r52.0<1;0>:f      r87.0<1;0>:f      r84.0<1>:f       {Compacted,F@7}
        mad (8|M0)               acc2.0<1>:f   r65.1<0;0>:f      r102.0<1;0>:f     r64.1<0>:f       {F@7}
        mad (8|M0)               r105.0<1>:f   r73.0<1;0>:f      r72.0<1;0>:f      r66.0<1>:f       {Compacted,F@7}
        mov (8|M0)               r6.0<1>:f     r48.0<1;1,0>:ud                  {Compacted,I@2}
        mov (8|M0)               r22.0<1>:f    r96.0<1;1,0>:ud                  {Compacted,I@1}
        mad (8|M0)               r13.0<1>:f    r3.0<1;0>:f       r108.0<1;0>:f     r74.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r28.0<1>:f    r65.1<0;0>:f      r10.0<1;0>:f      r64.1<0>:f       {F@7}
        mad (8|M0)               r21.0<1>:f    r9.0<1;0>:f       r8.0<1;0>:f       r83.0<1>:f       {Compacted,F@7}
        mad (8|M0)               acc2.0<1>:f   r103.0<1;0>:f     acc2.0<1;0>:f     r92.0<1>:f       {Compacted}
        add (8|M0)               acc3.0<1>:f   r104.0<1;1,0>:f   r105.0<1;1,0>:f  {Compacted,F@7}
        mad (8|M0)               r20.0<1>:f    r25.0<0;0>:f      r6.0<1;0>:f       r24.0<0>:f       {Compacted,F@7}
        mad (8|M0)               r32.0<1>:f    r65.1<0;0>:f      r22.0<1;0>:f      r64.1<0>:f       {F@7}
        mad (8|M0)               r33.0<1>:f    acc2.0<1;0>:f     r28.0<1;0>:f      r91.0<1>:f       {F@6}
        add (8|M0)               acc3.0<1>:f   acc3.0<1;1,0>:f   r13.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc2.0<1>:f   r21.0<1;0>:f      r20.0<1;0>:f      r82.0<1>:f       {Compacted,F@4}
(W)     mov (1|M0)               r36.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        mad (8|M0)               r35.0<1>:f    r33.0<1;0>:f      r32.0<1;0>:f      r90.0<1>:f       {Compacted,F@3}
        add (8|M0)               r34.0<1>:f    acc3.0<1;1,0>:f   acc2.0<1;1,0>:f 
        addc (8|M0)              r116.0<1>:ud  r112.0<1;1,0>:ud  0x400:ud              {AccWrEn,Compacted}
(W)     add (1|M0)               r109.3<1>:ud  r36.0<0;1,0>:ud   r109.3<0;1,0>:ud {I@2}
        add (8|M0)               r114.0<1>:f   r34.0<1;1,0>:f    r35.0<1;1,0>:f   {Compacted,F@1}
        add (8|M0)               r113.0<1>:ud  acc0.0<1;1,0>:ud  r113.0<1;1,0>:ud
(~f1.1) goto (8|M0)                          L5144                  L5144                
L5104:
        mov (8|M0)               r112.0<1>:f   r116.0<1;1,0>:f                  {Compacted,I@4}
(W)     mov (1|M0)               r110.4<1>:d   r115.0<0;1,0>:d                 
(W)     jmpi                                 L888                                
L5144:
        join (8|M0)                          L5464                                
L5160:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r114.0<1;1,0>:ud                 {F@2}
        cmp (8|M0)    (eq)f0.0   null<1>:w     r110.0<1;1,0>:w   0:w              
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@2}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r6.0<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r6.1<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r118.0<1>:f   r6.0<0;1,0>:f     r6.1<0;1,0>:f    {Compacted,F@1}
(~f0.0) goto (8|M0)                          L5464                  L5464                
L5288:
(W)     mul (1|M0)               acc0.0<1>:ud  r109.1<0;1,0>:ud  r2.2<0;1,0>:uw  
(W)     mach (1|M0)              r4.0<1>:ud    r109.1<0;1,0>:ud  r2.1<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r5.0<1>:ud    r3.0<0;1,0>:ud    r109.0<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,F@1}
(W)     shl (1|M0)               r8.0<1>:d     r5.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     add (1|M0)               r7.0<1>:ud    r6.0<0;1,0>:ud    r4.0<0;1,0>:ud   {Compacted,I@2}
(W)     shr (1|M0)               r9.0<1>:ud    r5.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r12.0<1>:ud   r8.0<0;1,0>:ud    r1.6<0;1,0>:ud   {AccWrEn,I@3}
(W)     shl (1|M0)               r10.0<1>:d    r7.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     mov (1|M0)               r13.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     or (1|M0)                r11.0<1>:d    r10.0<0;1,0>:d    r9.0<0;1,0>:d    {Compacted,I@2}
(W)     mov (1|M0)               r14.0<2>:f    r12.0<0;1,0>:f                   {Compacted}
(W)     add3 (1|M0)              r14.1<2>:ud   r13.0<0;0>:ud     r11.0<0;0>:ud     r1.7<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r14     r118:1  0x0            0x02008584           {A@1,$13} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L5464:
        join (8|M0)                          L5480                                
L5480:
(W)     mov (8|M0)               r127.0<1>:f   r99.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L5504:
(W)     mov (16|M0)              null<1>:ud    0xA9707B80:ud                             
(W)     mov (16|M0)              null<1>:ud    0x85B61E10:ud                             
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
