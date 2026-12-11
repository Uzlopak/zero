L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     and (1|M0)               r127.0<1>:uw  r0.4<0;1,0>:uw    0xFF:uw             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x40:ud              {I@2}
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     mad (1|M0)               r127.2<1>:ud  r127.2<0;0>:ud    r127.0<0;0>:uw    0x60:uw              {I@1}
(W)     mov (8|M0)               r4.0<1>:ud    r1.0<1;1,0>:ud                  
(W)     send.dc0 (8|M0)          r1       r127    null:0  0x0            0x022843FD           {A@1,$0} // wr:1h+0, rd:2; oword aligned block read x4
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x40:uw              {$0.src}
(W)     send.dc0 (8|M0)          r3       r127    null:0  0x0            0x021842FD           {A@1,$1} // wr:1h+0, rd:1; oword aligned block read x2
        nop                    
        nop                    
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                              {$1.src}
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r5       r127    null:0  0x0            0x022843FD           {A@1,$2} // wr:1h+0, rd:2; oword aligned block read x4
(W)     mov (8|M0)               r49.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     shl (1|M0)               r51.0<1>:d    r6.2<0;1,0>:d     8:w               {Compacted,A@1}
        mov (8|M0)               r52.0<1>:d    r1.0<1;1,0>:uw                   {$0.dst}
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r51.0<0;1,0>:ud   r52.0<1;1,0>:ud  {I@1}
(~f0.1) goto (8|M0)                          L2392                  L2392                
L360:
        and (8|M0)               r2.0<1>:w     r1.0<1;1,0>:w     15:w              
(W)     mov (1|M0)               r51.1<1>:d    r4.0<0;1,0>:d                   
(W)     mov (1|M0)               r51.2<1>:d    r4.1<0;1,0>:d                   
(W)     mov (1|M0)               r51.3<1>:d    r4.6<0;1,0>:d                   
(W)     mov (1|M0)               r51.4<1>:d    r4.7<0;1,0>:d                   
(W)     mov (1|M0)               r51.5<1>:d    r5.0<0;1,0>:d                   
(W)     mov (1|M0)               r51.6<1>:d    r5.1<0;1,0>:d                   
(W)     mov (1|M0)               r51.7<1>:d    r4.4<0;1,0>:d                   
(W)     mov (1|M0)               r56.0<1>:d    r4.5<0;1,0>:d                   
(W)     mov (1|M0)               r56.1<1>:d    r4.2<0;1,0>:d                   
(W)     mov (1|M0)               r58.0<1>:d    r4.3<0;1,0>:d                   
(W)     mov (1|M0)               r58.1<1>:d    15:w                              
        mov (8|M0)               r57.0<1>:f    r52.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r53.0<1>:d    r2.0<1;1,0>:uw                  
L576:
        shr (8|M0)               r60.0<1>:ud   r57.0<1;1,0>:ud   4:w               {F@1}
        shr (8|M0)               r59.0<1>:ud   r57.0<1;1,0>:ud   8:w              
        and (8|M0)    (eq)f1.1   null<1>:d     r60.0<1;1,0>:d    15:w               {I@2}
(~f1.1) cmp (8|M0)    (ne)f1.1   null<1>:d     r59.0<1;1,0>:d    0:w               {I@2}
(~f1.1) goto (8|M0)                          L2304                  L2304                
L656:
        cmp (8|M0)    (eq)f0.0   null<1>:d     r59.0<1;1,0>:d    0:w               {Compacted}
(~f0.0) goto (8|M0)                          L736                  L736                
L680:
        mov (8|M0)               r61.0<1>:f    r53.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r62.0<2>:ud   r5.2<0;1,0>:ud                  
        mov (8|M0)               r62.1<2>:ud   r5.3<0;1,0>:ud                  
        goto (8|M0)                          L736                  L880                
L736:
        join (8|M0)                          L880                                
L752:
        shl (8|M0)               r2.0<1>:d     r59.0<1;1,0>:d    4:w               {Compacted}
        add (8|M0)               r8.0<1>:d     r2.0<1;1,0>:d     -16:w               {Compacted,I@1}
        or (8|M0)                r61.0<1>:d    r2.0<1;1,0>:d     r53.0<1;1,0>:d   {Compacted,F@1}
        bfn.0xEA (8|M0)          r8.0<1>:ud    r8.0<1;0>:ud      r60.0<1;0>:ud     r58.1<0>:ud      {I@2} // s0|s1&s2
        sync.nop                             null                             {Compacted,$1.dst}
        sync.nop                             null                             {Compacted,$3.src}
        shl (8|M0)               r3.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@1}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r3.0<1;1,0>:ud    r51.1<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r62.1<2>:ud   r12.0<1;0>:ud     r8.0<1;0>:ud      r51.2<0>:ud      {I@1}
        mov (8|M0)               r62.0<2>:d    r7.0<1;1,0>:d                   
L880:
        join (8|M0)                          L2304                                
L896:
        shl (8|M0)               r64.0<1>:d    r61.0<1;1,0>:d    2:w               {Compacted}
        shr (8|M0)               r65.0<1>:ud   r61.0<1;1,0>:ud   30:w              
        addc (8|M0)              r2.0<1>:ud    r64.0<1;1,0>:ud   r51.1<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        send.ugm (8|M0)          r9       r62     null:0  0x0            0x04100580           {$4} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        and (8|M0)               r69.0<1>:d    r57.0<1;1,0>:d    -256:w               {Compacted}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r65.0<1;0>:ud     r51.2<0>:ud      {I@2}
        mov (8|M0)               r10.0<2>:d    r2.0<1;1,0>:d                   
(W)     mov (1|M0)               r56.2<1>:d    0:w                              
        send.ugm (8|M0)          r12      r10     null:0  0x0            0x04100580           {A@2,$5} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r71.0<1>:f    0.0:f                               {Compacted}
        sync.nop                             null                             {Compacted,$4.dst}
        sync.nop                             null                             {Compacted,$3.src}
        shl (8|M0)               r3.0<1>:d     r9.0<1;1,0>:d     9:w               {Compacted,$1.dst}
        shr (8|M0)               r9.0<1>:ud    r9.0<1;1,0>:ud    23:w              
        addc (8|M0)              r66.0<1>:ud   r3.0<1;1,0>:ud    r51.3<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        add3 (8|M0)              r67.0<1>:ud   acc0.0<1;0>:ud    r9.0<1;0>:ud      r51.4<0>:ud      {I@2}
        shl (8|M0)               r7.0<1>:d     r12.0<1;1,0>:d    9:w               {Compacted,$5.dst}
        shr (8|M0)               r12.0<1>:ud   r12.0<1;1,0>:ud   23:w              
        addc (8|M0)              r68.0<1>:ud   r7.0<1;1,0>:ud    r51.5<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        add3 (8|M0)              r70.0<1>:ud   acc0.0<1;0>:ud    r12.0<1;0>:ud     r51.6<0>:ud      {I@2}
L1144:
(W)     shl (1|M0)               r2.0<1>:d     r56.2<0;1,0>:d    1:w               {Compacted}
(W)     shr (1|M0)               r8.0<1>:ud    r56.2<0;1,0>:ud   31:w              
        addc (8|M0)              r3.0<1>:ud    r66.0<1;1,0>:ud   r2.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.3<1>:d     r56.2<0;1,0>:d    3:w              
        add3 (8|M0)              r7.0<1>:ud    acc0.0<1;0>:ud    r67.0<1;0>:ud     r8.0<0>:ud       {I@3}
        addc (8|M0)              r9.0<1>:ud    r69.0<1;1,0>:ud   r56.2<0;1,0>:ud  {AccWrEn,Compacted}
        mov (8|M0)               r22.0<2>:d    r3.0<1;1,0>:d                    {I@4}
        shl (8|M0)               r10.0<1>:d    r9.0<1;1,0>:d     2:w               {Compacted,I@2}
        shl (8|M0)               r12.0<1>:d    acc0.0<1;1,0>:d   2:w              
        addc (8|M0)              r11.0<1>:ud   r10.0<1;1,0>:ud   r51.7<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        mov (8|M0)               r22.1<2>:d    r7.0<1;1,0>:d                   
        mov (8|M0)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r13.0<1>:ud   r68.0<1;1,0>:ud   r2.0<0;1,0>:ud   {AccWrEn,Compacted}
        shr (8|M0)               r9.0<1>:ud    r9.0<1;1,0>:ud    30:w              
        add3 (8|M0)              r14.0<1>:ud   acc0.0<1;0>:ud    r70.0<1;0>:ud     r8.0<0>:ud      
        addc (8|M0)              r15.0<1>:ud   r3.0<1;1,0>:ud    0x2:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r2       r22     null:0  0x0            0x04100B80           {A@4,$6} // wr:2+0, rd:1; load.ugm.d16u32.a64
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r17.0<1>:ud   r13.0<1;1,0>:ud   0x2:ud              {AccWrEn,Compacted}
        mov (8|M0)               r24.0<2>:d    r13.0<1;1,0>:d                  
        mov (8|M0)               r19.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r20.0<1>:ud   r3.0<1;1,0>:ud    0x4:ud              {AccWrEn,Compacted}
        or (8|M0)                r12.0<1>:d    r12.0<1;1,0>:d    r9.0<1;1,0>:d    {Compacted,I@7}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r21.0<1>:ud   r13.0<1;1,0>:ud   0x4:ud              {AccWrEn,Compacted}
        add (8|M0)               r26.1<2>:ud   r16.0<1;1,0>:ud   r7.0<1;1,0>:ud   {Compacted,I@7}
        mov (8|M0)               r24.1<2>:d    r14.0<1;1,0>:d                  
        mov (8|M0)               r26.0<2>:d    r15.0<1;1,0>:d                  
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r28.0<1>:ud   r3.0<1;1,0>:ud    0x6:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r29      r24     null:0  0x0            0x04100B80           {A@4,$7} // wr:2+0, rd:1; load.ugm.d16u32.a64
        send.ugm (8|M0)          r30      r26     null:0  0x0            0x04100B80           {A@3,$8} // wr:2+0, rd:1; load.ugm.d16u32.a64
        add (8|M0)               r34.1<2>:ud   r19.0<1;1,0>:ud   r14.0<1;1,0>:ud  {Compacted}
        add3 (8|M0)              r32.1<2>:ud   r18.0<1;0>:ud     r12.0<1;0>:ud     r56.0<0>:ud     
        add (8|M0)               r22.1<2>:ud   r10.0<1;1,0>:ud   r7.0<1;1,0>:ud   {Compacted,$6.src}
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r34.0<2>:d    r17.0<1;1,0>:d                  
        mov (8|M0)               r32.0<2>:d    r11.0<1;1,0>:d                  
        mov (8|M0)               r22.0<2>:d    r20.0<1;1,0>:d                  
        addc (8|M0)              r16.0<1>:ud   r13.0<1;1,0>:ud   0x6:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r3       r34     null:0  0x0            0x04100B80           {A@4,$9} // wr:2+0, rd:1; load.ugm.d16u32.a64
        send.ugm (8|M0)          r36      r32     null:0  0x0            0x04403580           {A@3,$10} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r15      r22     null:0  0x0            0x04100B80           {A@2,$11} // wr:2+0, rd:1; load.ugm.d16u32.a64
        add (8|M0)               r24.1<2>:ud   r8.0<1;1,0>:ud    r14.0<1;1,0>:ud  {Compacted,$7.src}
        add (8|M0)               r26.1<2>:ud   r9.0<1;1,0>:ud    r7.0<1;1,0>:ud   {Compacted,$8.src}
        mov (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r24.0<2>:d    r21.0<1;1,0>:d                  
        mov (8|M0)               r26.0<2>:d    r28.0<1;1,0>:d                  
        send.ugm (8|M0)          r12      r24     null:0  0x0            0x04100B80           {A@2,$12} // wr:2+0, rd:1; load.ugm.d16u32.a64
        send.ugm (8|M0)          r10      r26     null:0  0x0            0x04100B80           {A@1,$13} // wr:2+0, rd:1; load.ugm.d16u32.a64
        add (8|M0)               r18.1<2>:ud   r11.0<1;1,0>:ud   r14.0<1;1,0>:ud  {Compacted}
        mov (8|M0)               r18.0<2>:d    r16.0<1;1,0>:d                  
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r6.3<0;1,0>:ud    0xFF:uw             
        send.ugm (8|M0)          r13      r18     null:0  0x0            0x04100B80           {A@2,$14} // wr:2+0, rd:1; load.ugm.d16u32.a64
        mov (8|M0)               acc0.0<1>:d   r2.0<2;1,0>:uw                   {$6.dst}
        shl (8|M0)               r17.0<1>:d    acc0.0<1;1,0>:d   16:w              
        mov (8|M0)               acc0.0<1>:d   r29.0<2;1,0>:uw                  {$7.dst}
        mov (8|M0)               acc2.0<1>:d   r30.0<2;1,0>:uw                  {$8.dst}
        shl (8|M0)               r22.0<1>:d    acc0.0<1;1,0>:d   16:w               {$11.src}
        shl (8|M0)               r8.0<1>:d     acc2.0<1;1,0>:d   16:w              
        mov (8|M0)               acc0.0<1>:d   r3.0<2;1,0>:uw                   {$9.dst}
        sync.nop                             null                             {Compacted,$10.dst}
        mul (8|M0)               acc2.0<1>:f   r36.0<1;1,0>:f    r17.0<1;1,0>:f   {Compacted,A@2}
        mov (8|M0)               r9.0<1>:d     r15.0<2;1,0>:uw                  {$11.dst}
        mul (8|M0)               acc3.0<1>:f   r37.0<1;1,0>:f    r8.0<1;1,0>:f    {Compacted}
        shl (8|M0)               r7.0<1>:d     acc0.0<1;1,0>:d   16:w              
        mad (8|M0)               acc0.0<1>:f   r71.0<1;0>:f      acc2.0<1;0>:f     r22.0<1>:f       {Compacted,A@1}
        shl (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     16:w               {Compacted}
        mad (8|M0)               r14.0<1>:f    acc0.0<1;0>:f     acc3.0<1;0>:f     r7.0<1>:f       
        sync.nop                             null                             {Compacted,$12.dst}
        mov (8|M0)               acc2.0<1>:d   r12.0<2;1,0>:uw                  {A@1}
        mov (8|M0)               acc0.0<1>:d   r10.0<2;1,0>:uw                  {$13.dst}
        mul (8|M0)               r16.0<1>:f    r38.0<1;1,0>:f    r9.0<1;1,0>:f    {Compacted,I@3}
        shl (8|M0)               r2.0<1>:d     acc2.0<1;1,0>:d   16:w              
        shl (8|M0)               r11.0<1>:d    acc0.0<1;1,0>:d   16:w              
        mov (8|M0)               acc0.0<1>:d   r13.0<2;1,0>:uw                  {$14.dst}
        mad (8|M0)               acc2.0<1>:f   r14.0<1;0>:f      r16.0<1;0>:f      r2.0<1>:f        {Compacted,A@1}
        mul (8|M0)               acc3.0<1>:f   r39.0<1;1,0>:f    r11.0<1;1,0>:f   {Compacted,I@2}
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   16:w              
        mad (8|M0)               r71.0<1>:f    acc2.0<1;0>:f     acc3.0<1;0>:f     r3.0<1>:f        {I@1}
(~f1.0) goto (8|M0)                          L2192                  L2192                
L2160:
(W)     add (1|M0)               r56.2<1>:d    r56.2<0;1,0>:d    4:w              
(W)     jmpi                                 L1144                                
L2192:
        join (8|M0)                          L2304                                
L2208:
        addc (8|M0)              r2.0<1>:ud    r64.0<1;1,0>:ud   r56.1<0;1,0>:ud  {AccWrEn,Compacted,F@3}
        shl (8|M0)               r7.0<1>:d     r57.0<1;1,0>:d    2:w               {Compacted}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r65.0<1;0>:ud     r58.0<0>:ud      {A@1}
        mov (8|M0)               r10.0<2>:d    r2.0<1;1,0>:d                   
        send.ugm (8|M0)          r3       r10     null:0  0x0            0x04100580           {A@1,$15} // wr:2+0, rd:1; load.ugm.d32.a64
        add (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     r71.0<1;1,0>:f   {Compacted,$15.dst}
        send.slm (8|M0)          null     r7      r3:1    0x0            0x02000504           {A@1,$3} // wr:1+1, rd:0; store.slm.d32.a32
L2304:
        join (8|M0)                          L2392                                
L2320:
        add (8|M0)               r72.0<1>:d    r57.0<1;1,0>:d    128:w               {Compacted}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r72.0<1;1,0>:ud   r51.0<0;1,0>:ud  {I@1}
(~f1.1) goto (8|M0)                          L2392                  L2392                
L2360:
        mov (8|M0)               r57.0<1>:d    r72.0<1;1,0>:d                  
(W)     jmpi                                 L576                                
L2392:
        join (8|M0)                          L2408                                
L2408:
(W)     send.slm (1|M0)          r2       r49     null:0  0x0            0x0210001F           {$0} // wr:1+0, rd:1; fence.slm.none.group
        sync.nop                             null                             {Compacted,$3.src}
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$1.dst}
(W)     mov (2|M0)               r3.10<1>:ub   r49.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$0.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$2} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     shl (1|M0)               r56.3<1>:d    r6.2<0;1,0>:d     4:w              
(W)     mov (1|M0)               r56.4<1>:f    0xB5BFBE8E:f                              
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r56.3<0;1,0>:ud   r52.0<1;1,0>:ud  {I@1}
(W)     mov (1|M0)               r56.5<1>:f    0xBF317200:f                              
(~f1.0) goto (8|M0)                          L8240                  L8240                
L2584:
        and (8|M0)    (eq)f1.1   null<1>:w     r1.0<1;1,0>:w     15:w              
(W)     mov (1|M0)               r56.6<1>:d    r6.0<0;1,0>:d                   
(W)     mov (1|M0)               r56.7<1>:d    r6.1<0;1,0>:d                   
        mov (8|M0)               r73.0<1>:f    r52.0<1;1,0>:f                   {Compacted}
L2640:
        shr (8|M0)    (ne)f0.0   r74.0<1>:ud   r73.0<1;1,0>:ud   4:w               {F@1}
(W)     mov (1|M0)               r2.0<1>:hf    0x1:hf                              {$3.src}
(f1.1)  sel (8|M0)               r7.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw              {F@1}
(f0.0)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw              {$2.src}
        or (8|M0)     (ne)f0.0   null<1>:uw    r3.0<1;1,0>:uw    r7.0<1;1,0>:uw   {I@1}
(~f0.0) goto (8|M0)                          L8152                  L8152                
L2736:
        shl (8|M0)               r75.0<1>:d    r73.0<1;1,0>:d    6:w               {Compacted}
(W)     mov (1|M0)               r2.0<1>:hf    0x4:hf                             
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          r76      r75     null:0  0x0            0x02403500           {$4} // wr:1+0, rd:4; load.slm.d32x4.a32
        cmp (8|M0)    (gt)f1.0   null<1>:f     r77.0<1;1,0>:f    r76.0<1;1,0>:f   {$4.dst}
        cmp (8|M0)    (gt)f0.0   r9.0<1>:f     r77.0<1;1,0>:f    r76.0<1;1,0>:f  
(f1.0)  sel (8|M0)               r3.0<2>:b     r2.0<0;1,0>:w     0:w               {F@3}
        add (8|M0)               r2.0<1>:d     r75.0<1;1,0>:d    16:w               {Compacted}
        or (8|M0)                r7.0<1>:d     r3.0<2;1,0>:ub    r75.0<1;1,0>:d   {I@2}
        send.slm (8|M0)          r80      r2      null:0  0x0            0x02403500           {A@2,$5} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r8       r7      null:0  0x0            0x02100500           {A@1,$6} // wr:1+0, rd:1; load.slm.d32.a32
        cmp (8|M0)    (gt)f1.0   null<1>:f     r78.0<1;1,0>:f    r8.0<1;1,0>:f    {$6.dst}
(~f1.0) sel (8|M0)               r10.0<1>:d    -r9.0<1;1,0>:d    2:w               {F@2}
        shl (8|M0)               r11.0<1>:d    r10.0<1;1,0>:d    2:w               {Compacted,I@1}
        or (8|M0)                r11.0<1>:d    r11.0<1;1,0>:d    r75.0<1;1,0>:d   {Compacted,I@1}
        send.slm (8|M0)          r12      r11     null:0  0x0            0x02100500           {A@1,$7} // wr:1+0, rd:1; load.slm.d32.a32
        cmp (8|M0)    (gt)f0.1   null<1>:f     r79.0<1;1,0>:f    r12.0<1;1,0>:f   {$7.dst}
(~f0.1) sel (8|M0)               r13.0<1>:d    r10.0<1;1,0>:d    3:w              
        shl (8|M0)               r14.0<1>:d    r13.0<1;1,0>:d    2:w               {Compacted,I@1}
        or (8|M0)                r14.0<1>:d    r14.0<1;1,0>:d    r75.0<1;1,0>:d   {Compacted,I@1}
        send.slm (8|M0)          r3       r14     null:0  0x0            0x02100500           {A@1,$8} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$8.dst}
        cmp (8|M0)    (gt)f0.0   null<1>:f     r80.0<1;1,0>:f    r3.0<1;1,0>:f    {$5.dst}
(~f0.0) sel (8|M0)               r7.0<1>:d     r13.0<1;1,0>:d    4:w              
        shl (8|M0)               r8.0<1>:d     r7.0<1;1,0>:d     2:w               {Compacted,A@1}
        or (8|M0)                r8.0<1>:d     r8.0<1;1,0>:d     r75.0<1;1,0>:d   {Compacted,I@1}
        send.slm (8|M0)          r9       r8      null:0  0x0            0x02100500           {A@1,$9} // wr:1+0, rd:1; load.slm.d32.a32
        cmp (8|M0)    (gt)f1.0   null<1>:f     r81.0<1;1,0>:f    r9.0<1;1,0>:f    {$9.dst}
        add (8|M0)               r9.0<1>:d     r75.0<1;1,0>:d    32:w               {Compacted,F@1}
        send.slm (8|M0)          r84      r9      null:0  0x0            0x02403500           {A@1,$10} // wr:1+0, rd:4; load.slm.d32x4.a32
(f1.0)  mov (8|M0)               r7.0<1>:d     5:w                              
        shl (8|M0)               r10.0<1>:d    r7.0<1;1,0>:d     2:w               {Compacted,I@1}
        or (8|M0)                r10.0<1>:d    r10.0<1;1,0>:d    r75.0<1;1,0>:d   {Compacted,I@1}
        send.slm (8|M0)          r11      r10     null:0  0x0            0x02100500           {A@1,$11} // wr:1+0, rd:1; load.slm.d32.a32
        cmp (8|M0)    (gt)f0.1   null<1>:f     r82.0<1;1,0>:f    r11.0<1;1,0>:f   {$11.dst}
(f0.1)  mov (8|M0)               r7.0<1>:d     6:w                              
        shl (8|M0)               r2.0<1>:d     r7.0<1;1,0>:d     2:w               {Compacted,I@1}
        add (8|M0)               r2.0<1>:d     r75.0<1;1,0>:d    r2.0<1;1,0>:d    {Compacted,I@1}
        send.slm (8|M0)          r3       r2      null:0  0x0            0x02100500           {A@1,$12} // wr:1+0, rd:1; load.slm.d32.a32
        cmp (8|M0)    (gt)f0.0   null<1>:f     r83.0<1;1,0>:f    r3.0<1;1,0>:f    {$12.dst}
(~f0.0) sel (8|M0)               r12.0<1>:d    r7.0<1;1,0>:d     7:w              
        shl (8|M0)               r8.0<1>:d     r12.0<1;1,0>:d    2:w               {Compacted,I@1}
        add (8|M0)               r8.0<1>:d     r75.0<1;1,0>:d    r8.0<1;1,0>:d    {Compacted,I@1}
        send.slm (8|M0)          r13      r8      null:0  0x0            0x02100500           {A@1,$13} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$13.dst}
        cmp (8|M0)    (gt)f1.0   null<1>:f     r84.0<1;1,0>:f    r13.0<1;1,0>:f   {$10.dst}
(~f1.0) sel (8|M0)               r10.0<1>:d    r12.0<1;1,0>:d    8:w              
        add (8|M0)               r12.0<1>:d    r75.0<1;1,0>:d    48:w               {Compacted}
        shl (8|M0)               r11.0<1>:d    r10.0<1;1,0>:d    2:w               {Compacted,A@2}
        send.slm (8|M0)          r88      r12     null:0  0x0            0x02403500           {A@2,$14} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r11.0<1>:d    r75.0<1;1,0>:d    r11.0<1;1,0>:d   {Compacted,I@1}
        send.slm (8|M0)          r14      r11     null:0  0x0            0x02100500           {A@1,$15} // wr:1+0, rd:1; load.slm.d32.a32
        cmp (8|M0)    (gt)f0.1   null<1>:f     r85.0<1;1,0>:f    r14.0<1;1,0>:f   {$15.dst}
(f0.1)  mov (8|M0)               r10.0<1>:d    9:w                              
        shl (8|M0)               r2.0<1>:d     r10.0<1;1,0>:d    2:w               {Compacted,I@1}
        add (8|M0)               r2.0<1>:d     r75.0<1;1,0>:d    r2.0<1;1,0>:d    {Compacted,I@1}
        send.slm (8|M0)          r3       r2      null:0  0x0            0x02100500           {A@1,$0} // wr:1+0, rd:1; load.slm.d32.a32
        shl (8|M0)               r2.0<1>:d     r74.0<1;1,0>:d    2:w               {Compacted,$0.src}
        cmp (8|M0)    (gt)f0.0   null<1>:f     r86.0<1;1,0>:f    r3.0<1;1,0>:f    {$0.dst}
        addc (8|M0)              r3.0<1>:ud    r56.6<0;1,0>:ud   r2.0<1;1,0>:ud   {AccWrEn,Compacted,A@1}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(f0.0)  mov (8|M0)               r10.0<1>:d    10:w                              
        add (8|M0)               r16.1<2>:ud   r14.0<1;1,0>:ud   r56.7<0;1,0>:ud  {I@2}
        shl (8|M0)               r7.0<1>:d     r10.0<1;1,0>:d    2:w               {Compacted,I@2}
        mov (8|M0)               r16.0<2>:d    r3.0<1;1,0>:d                   
        add (8|M0)               r7.0<1>:d     r75.0<1;1,0>:d    r7.0<1;1,0>:d    {Compacted,I@2}
        send.ugm (8|M0)          r93      r16     null:0  0x0            0x04100580           {A@2,$1} // wr:2+0, rd:1; load.ugm.d32.a64
        send.slm (8|M0)          r8       r7      null:0  0x0            0x02100500           {A@1,$4} // wr:1+0, rd:1; load.slm.d32.a32
        cmp (8|M0)    (gt)f1.0   null<1>:f     r87.0<1;1,0>:f    r8.0<1;1,0>:f    {$4.dst}
(~f1.0) sel (8|M0)               r9.0<1>:d     r10.0<1;1,0>:d    11:w              
        shl (8|M0)               r11.0<1>:d    r9.0<1;1,0>:d     2:w               {Compacted,I@1}
        add (8|M0)               r11.0<1>:d    r75.0<1;1,0>:d    r11.0<1;1,0>:d   {Compacted,I@1}
        send.slm (8|M0)          r13      r11     null:0  0x0            0x02100500           {A@1,$5} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$5.dst}
        cmp (8|M0)    (gt)f0.1   null<1>:f     r88.0<1;1,0>:f    r13.0<1;1,0>:f   {$14.dst}
(~f0.1) sel (8|M0)               r7.0<1>:d     r9.0<1;1,0>:d     12:w              
        shl (8|M0)               r8.0<1>:d     r7.0<1;1,0>:d     2:w               {Compacted,A@1}
        add (8|M0)               r8.0<1>:d     r75.0<1;1,0>:d    r8.0<1;1,0>:d    {Compacted,I@1}
        send.slm (8|M0)          r10      r8      null:0  0x0            0x02100500           {A@1,$6} // wr:1+0, rd:1; load.slm.d32.a32
        cmp (8|M0)    (gt)f0.1   null<1>:f     r89.0<1;1,0>:f    r10.0<1;1,0>:f   {$6.dst}
(f0.1)  mov (8|M0)               r7.0<1>:d     13:w                              
        shl (8|M0)               r2.0<1>:d     r7.0<1;1,0>:d     2:w               {Compacted,I@1}
        add (8|M0)               r2.0<1>:d     r75.0<1;1,0>:d    r2.0<1;1,0>:d    {Compacted,I@1}
        send.slm (8|M0)          r11      r2      null:0  0x0            0x02100500           {A@1,$7} // wr:1+0, rd:1; load.slm.d32.a32
        cmp (8|M0)    (gt)f0.0   null<1>:f     r90.0<1;1,0>:f    r11.0<1;1,0>:f   {$7.dst}
(f0.0)  mov (8|M0)               r7.0<1>:d     14:w                              
        sync.nop                             null                             {Compacted,$1.dst}
        cmp (8|M0)    (ge)f0.0   null<1>:f     r93.0<1;1,0>:f    0.0:f               {Compacted,I@1}
        shl (8|M0)               r3.0<1>:d     r7.0<1;1,0>:d     2:w               {Compacted}
        add (8|M0)               r3.0<1>:d     r75.0<1;1,0>:d    r3.0<1;1,0>:d    {Compacted,I@1}
        send.slm (8|M0)          r9       r3      null:0  0x0            0x02100500           {A@1,$8} // wr:1+0, rd:1; load.slm.d32.a32
        cmp (8|M0)    (gt)f0.1   null<1>:f     r91.0<1;1,0>:f    r9.0<1;1,0>:f    {$8.dst}
(~f0.1) sel (8|M0)               r92.0<1>:d    r7.0<1;1,0>:d     15:w              
(~f0.0) goto (8|M0)                          L8088                  L8088                
L3928:
        shl (8|M0)               r2.0<1>:d     r92.0<1;1,0>:d    2:w               {Compacted,I@2}
        add (8|M0)               r2.0<1>:d     r75.0<1;1,0>:d    r2.0<1;1,0>:d    {Compacted,I@1}
        send.slm (8|M0)          r3       r2      null:0  0x0            0x02100500           {A@1,$9} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               acc0.0<1>:f   r76.0<1;1,0>:f    -r3.0<1;1,0>:f   {Compacted,$9.dst}
        add (8|M0)               acc1.0<1>:f   r77.0<1;1,0>:f    -r3.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   acc0.0<1;1,0>:f   1.442695e+00:f              
        cmp (8|M0)    (lt)f1.0   null<1>:f     acc0.0<1;1,0>:f   -105.0:f              
        rndz (8|M0)              r12.0<1>:f    acc2.0<1;1,0>:f                  {Compacted}
        mul (8|M0)               acc2.0<1>:f   acc1.0<1;1,0>:f   1.442695e+00:f              
        mad (8|M0)               acc3.0<1>:f   acc0.0<1;0>:f     r12.0<1;0>:f      r56.5<0>:f       {Compacted,F@2}
        rndz (8|M0)              r16.0<1>:f    acc2.0<1;1,0>:f                  {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     r12.0<1;0>:f      r56.4<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc1.0<1;0>:f     r16.0<1;0>:f      r56.5<0>:f       {Compacted,F@2}
        mul (8|M0)               r9.0<1>:f     acc2.0<1;1,0>:f   1.442695e+00:f              
        math.exp (8|M0)          r11.0<1>:f    r12.0<1;1,0>:f                   {$10}
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     r16.0<1;0>:f      r56.4<0>:f       {Compacted}
        math.exp (8|M0)          r13.0<1>:f    r9.0<1;1,0>:f                    {@2,$11}
        cmp (8|M0)    (gt)f0.1   null<1>:f     acc0.0<1;1,0>:f   105.0:f              
        mul (8|M0)               r15.0<1>:f    acc2.0<1;1,0>:f   1.442695e+00:f              
        add (8|M0)               acc0.0<1>:f   r78.0<1;1,0>:f    -r3.0<1;1,0>:f   {Compacted}
        cmp (8|M0)    (lt)f0.0   null<1>:f     acc1.0<1;1,0>:f   -105.0:f              
        sync.nop                             null                             {Compacted,$11.dst}
        mul (8|M0)               r11.0<1>:f    r11.0<1;1,0>:f    r13.0<1;1,0>:f   {Compacted,$10.dst}
        math.exp (8|M0)          r9.0<1>:f     r16.0<1;1,0>:f                   {$12}
        mul (8|M0)               acc2.0<1>:f   acc0.0<1;1,0>:f   1.442695e+00:f              
        math.exp (8|M0)          r12.0<1>:f    r15.0<1;1,0>:f                   {@5,$13}
(f1.0)  mov (8|M0)               r11.0<1>:ud   0x0:ud                              {F@2}
        cmp (8|M0)    (gt)f1.0   null<1>:f     acc1.0<1;1,0>:f   105.0:f               {I@1}
        rndz (8|M0)              r13.0<1>:f    acc2.0<1;1,0>:f                  {Compacted}
        add (8|M0)               acc1.0<1>:f   r79.0<1;1,0>:f    -r3.0<1;1,0>:f   {Compacted}
        sync.nop                             null                             {Compacted,$13.dst}
        mul (8|M0)               r9.0<1>:f     r9.0<1;1,0>:f     r12.0<1;1,0>:f   {Compacted,$12.dst}
(~f0.1) sel (8|M0)               r2.0<1>:f     r11.0<1;1,0>:f    inf:f              
        mad (8|M0)               acc3.0<1>:f   acc0.0<1;0>:f     r13.0<1;0>:f      r56.5<0>:f       {Compacted,F@4}
(f0.0)  mov (8|M0)               r9.0<1>:ud    0x0:ud                              {F@3}
        mul (8|M0)               acc2.0<1>:f   acc1.0<1;1,0>:f   1.442695e+00:f              
(f1.0)  mov (8|M0)               r9.0<1>:ud    0x7F800000:ud                             
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r13.0<1;0>:f      r56.4<0>:f       {Compacted}
        add (8|M0)               r94.0<1>:f    r2.0<1;1,0>:f     r9.0<1;1,0>:f    {Compacted,A@1}
        rndz (8|M0)              r9.0<1>:f     acc2.0<1;1,0>:f                  {Compacted}
        mul (8|M0)               r11.0<1>:f    acc3.0<1;1,0>:f   1.442695e+00:f              
        mad (8|M0)               acc2.0<1>:f   acc1.0<1;0>:f     r9.0<1;0>:f       r56.5<0>:f       {Compacted,F@2}
        math.exp (8|M0)          r12.0<1>:f    r13.0<1;1,0>:f                   {$14}
        cmp (8|M0)    (lt)f0.1   null<1>:f     acc0.0<1;1,0>:f   -105.0:f              
        cmp (8|M0)    (gt)f0.0   null<1>:f     acc0.0<1;1,0>:f   105.0:f              
        math.exp (8|M0)          r15.0<1>:f    r11.0<1;1,0>:f                   {@4,$15}
        mad (8|M0)               acc0.0<1>:f   acc2.0<1;0>:f     r9.0<1;0>:f       r56.4<0>:f       {Compacted}
        add (8|M0)               acc2.0<1>:f   r80.0<1;1,0>:f    -r3.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r10.0<1>:f    acc0.0<1;1,0>:f   1.442695e+00:f              
        cmp (8|M0)    (lt)f1.0   null<1>:f     acc1.0<1;1,0>:f   -105.0:f              
        sync.nop                             null                             {Compacted,$15.dst}
        mul (8|M0)               r12.0<1>:f    r12.0<1;1,0>:f    r15.0<1;1,0>:f   {Compacted,$14.dst}
        math.exp (8|M0)          r11.0<1>:f    r9.0<1;1,0>:f                    {$0}
        mul (8|M0)               acc0.0<1>:f   acc2.0<1;1,0>:f   1.442695e+00:f              
        math.exp (8|M0)          r13.0<1>:f    r10.0<1;1,0>:f                   {@4,$1}
(f0.1)  mov (8|M0)               r12.0<1>:ud   0x0:ud                              {F@2}
(f0.0)  mov (8|M0)               r12.0<1>:ud   0x7F800000:ud                             
        cmp (8|M0)    (gt)f0.1   null<1>:f     acc1.0<1;1,0>:f   105.0:f               {I@2}
        add (8|M0)               r95.0<1>:f    r94.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted,I@1}
        rndz (8|M0)              r12.0<1>:f    acc0.0<1;1,0>:f                  {Compacted}
        sync.nop                             null                             {Compacted,$1.dst}
        mul (8|M0)               r11.0<1>:f    r11.0<1;1,0>:f    r13.0<1;1,0>:f   {Compacted,$0.dst}
(f1.0)  mov (8|M0)               r11.0<1>:ud   0x0:ud                              {F@1}
        mad (8|M0)               acc0.0<1>:f   acc2.0<1;0>:f     r12.0<1;0>:f      r56.5<0>:f       {Compacted}
(f0.1)  mov (8|M0)               r11.0<1>:ud   0x7F800000:ud                             
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r12.0<1;0>:f      r56.4<0>:f       {Compacted}
        add (8|M0)               r96.0<1>:f    r95.0<1;1,0>:f    r11.0<1;1,0>:f   {Compacted,I@1}
        add (8|M0)               acc1.0<1>:f   r81.0<1;1,0>:f    -r3.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r9.0<1>:f     acc0.0<1;1,0>:f   1.442695e+00:f              
        mul (8|M0)               acc0.0<1>:f   acc1.0<1;1,0>:f   1.442695e+00:f              
        cmp (8|M0)    (lt)f0.0   null<1>:f     acc2.0<1;1,0>:f   -105.0:f              
        math.exp (8|M0)          r10.0<1>:f    r12.0<1;1,0>:f                   {$4}
        cmp (8|M0)    (gt)f1.0   null<1>:f     acc2.0<1;1,0>:f   105.0:f              
        math.exp (8|M0)          r13.0<1>:f    r9.0<1;1,0>:f                    {@4,$5}
        rndz (8|M0)              r16.0<1>:f    acc0.0<1;1,0>:f                  {Compacted}
        add (8|M0)               acc0.0<1>:f   r82.0<1;1,0>:f    -r3.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc1.0<1;0>:f     r16.0<1;0>:f      r56.5<0>:f       {Compacted,F@2}
        mul (8|M0)               acc3.0<1>:f   acc0.0<1;1,0>:f   1.442695e+00:f              
        sync.nop                             null                             {Compacted,$5.dst}
        mul (8|M0)               r10.0<1>:f    r10.0<1;1,0>:f    r13.0<1;1,0>:f   {Compacted,$4.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r16.0<1;0>:f      r56.4<0>:f       {Compacted}
(f0.0)  mov (8|M0)               r10.0<1>:ud   0x0:ud                              {F@2}
        rndz (8|M0)              r17.0<1>:f    acc3.0<1;1,0>:f                  {Compacted}
(f1.0)  mov (8|M0)               r10.0<1>:ud   0x7F800000:ud                             
        mul (8|M0)               r12.0<1>:f    acc2.0<1;1,0>:f   1.442695e+00:f              
        add (8|M0)               r97.0<1>:f    r96.0<1;1,0>:f    r10.0<1;1,0>:f   {Compacted,I@1}
        mad (8|M0)               acc2.0<1>:f   acc0.0<1;0>:f     r17.0<1;0>:f      r56.5<0>:f       {Compacted,F@3}
        cmp (8|M0)    (lt)f0.1   null<1>:f     acc1.0<1;1,0>:f   -105.0:f              
        math.exp (8|M0)          r9.0<1>:f     r16.0<1;1,0>:f                   {$6}
        cmp (8|M0)    (gt)f0.0   null<1>:f     acc1.0<1;1,0>:f   105.0:f              
        math.exp (8|M0)          r13.0<1>:f    r12.0<1;1,0>:f                   {@5,$7}
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r17.0<1;0>:f      r56.4<0>:f       {Compacted}
        add (8|M0)               acc2.0<1>:f   r83.0<1;1,0>:f    -r3.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r14.0<1>:f    acc1.0<1;1,0>:f   1.442695e+00:f              
        mul (8|M0)               acc1.0<1>:f   acc2.0<1;1,0>:f   1.442695e+00:f              
        cmp (8|M0)    (lt)f1.0   null<1>:f     acc0.0<1;1,0>:f   -105.0:f              
        sync.nop                             null                             {Compacted,$7.dst}
        mul (8|M0)               r9.0<1>:f     r9.0<1;1,0>:f     r13.0<1;1,0>:f   {Compacted,$6.dst}
        math.exp (8|M0)          r12.0<1>:f    r17.0<1;1,0>:f                   {$8}
        rndz (8|M0)              r16.0<1>:f    acc1.0<1;1,0>:f                  {Compacted}
(f0.1)  mov (8|M0)               r9.0<1>:ud    0x0:ud                              {F@2}
        math.exp (8|M0)          r13.0<1>:f    r14.0<1;1,0>:f                   {$9}
        cmp (8|M0)    (gt)f0.1   null<1>:f     acc0.0<1;1,0>:f   105.0:f               {I@1}
(f0.0)  mov (8|M0)               r9.0<1>:ud    0x7F800000:ud                             
        mad (8|M0)               acc0.0<1>:f   acc2.0<1;0>:f     r16.0<1;0>:f      r56.5<0>:f       {Compacted,F@2}
        add (8|M0)               acc1.0<1>:f   r84.0<1;1,0>:f    -r3.0<1;1,0>:f   {Compacted}
        sync.nop                             null                             {Compacted,$9.dst}
        mul (8|M0)               r12.0<1>:f    r12.0<1;1,0>:f    r13.0<1;1,0>:f   {Compacted,$8.dst}
        add (8|M0)               r98.0<1>:f    r97.0<1;1,0>:f    r9.0<1;1,0>:f    {Compacted,I@1}
(f1.0)  mov (8|M0)               r12.0<1>:ud   0x0:ud                              {F@2}
        mul (8|M0)               acc3.0<1>:f   acc1.0<1;1,0>:f   1.442695e+00:f              
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r16.0<1;0>:f      r56.4<0>:f       {Compacted}
(f0.1)  mov (8|M0)               r12.0<1>:ud   0x7F800000:ud                             
        mul (8|M0)               r9.0<1>:f     acc0.0<1;1,0>:f   1.442695e+00:f              
        add (8|M0)               r99.0<1>:f    r98.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted,A@1}
        rndz (8|M0)              r12.0<1>:f    acc3.0<1;1,0>:f                  {Compacted}
        cmp (8|M0)    (lt)f0.0   null<1>:f     acc2.0<1;1,0>:f   -105.0:f              
        math.exp (8|M0)          r13.0<1>:f    r16.0<1;1,0>:f                   {$10}
        cmp (8|M0)    (gt)f1.0   null<1>:f     acc2.0<1;1,0>:f   105.0:f              
        math.exp (8|M0)          r14.0<1>:f    r9.0<1;1,0>:f                    {@5,$11}
        mad (8|M0)               acc0.0<1>:f   acc1.0<1;0>:f     r12.0<1;0>:f      r56.5<0>:f       {Compacted,F@3}
        add (8|M0)               acc2.0<1>:f   r85.0<1;1,0>:f    -r3.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r12.0<1;0>:f      r56.4<0>:f       {Compacted}
        mul (8|M0)               acc3.0<1>:f   acc2.0<1;1,0>:f   1.442695e+00:f              
        cmp (8|M0)    (lt)f0.1   null<1>:f     acc1.0<1;1,0>:f   -105.0:f              
        sync.nop                             null                             {Compacted,$11.dst}
        mul (8|M0)               r13.0<1>:f    r13.0<1;1,0>:f    r14.0<1;1,0>:f   {Compacted,$10.dst}
        mul (8|M0)               r15.0<1>:f    acc0.0<1;1,0>:f   1.442695e+00:f              
        rndz (8|M0)              r16.0<1>:f    acc3.0<1;1,0>:f                  {Compacted}
(f0.0)  mov (8|M0)               r13.0<1>:ud   0x0:ud                              {F@3}
        cmp (8|M0)    (gt)f0.0   null<1>:f     acc1.0<1;1,0>:f   105.0:f               {I@1}
        add (8|M0)               acc0.0<1>:f   r86.0<1;1,0>:f    -r3.0<1;1,0>:f   {Compacted}
        math.exp (8|M0)          r9.0<1>:f     r12.0<1;1,0>:f                   {$12}
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r16.0<1;0>:f      r56.5<0>:f       {Compacted,F@3}
        math.exp (8|M0)          r14.0<1>:f    r15.0<1;1,0>:f                   {$13}
        mul (8|M0)               acc3.0<1>:f   acc0.0<1;1,0>:f   1.442695e+00:f              
(f1.0)  mov (8|M0)               r13.0<1>:ud   0x7F800000:ud                             
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r16.0<1;0>:f      r56.4<0>:f       {Compacted}
        rndz (8|M0)              r17.0<1>:f    acc3.0<1;1,0>:f                  {Compacted}
        sync.nop                             null                             {Compacted,$13.dst}
        mul (8|M0)               r9.0<1>:f     r9.0<1;1,0>:f     r14.0<1;1,0>:f   {Compacted,$12.dst}
        add (8|M0)               r100.0<1>:f   r99.0<1;1,0>:f    r13.0<1;1,0>:f   {Compacted,I@1}
        mul (8|M0)               r12.0<1>:f    acc1.0<1;1,0>:f   1.442695e+00:f              
(f0.1)  mov (8|M0)               r9.0<1>:ud    0x0:ud                              {F@3}
        mad (8|M0)               acc1.0<1>:f   acc0.0<1;0>:f     r17.0<1;0>:f      r56.5<0>:f       {Compacted}
(f0.0)  mov (8|M0)               r9.0<1>:ud    0x7F800000:ud                             
        cmp (8|M0)    (lt)f1.0   null<1>:f     acc2.0<1;1,0>:f   -105.0:f              
        sync.nop                             null                             {Compacted,F@4}
        math.exp (8|M0)          r13.0<1>:f    r16.0<1;1,0>:f                   {$14}
        add (8|M0)               r101.0<1>:f   r100.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted,I@1}
        math.exp (8|M0)          r14.0<1>:f    r12.0<1;1,0>:f                   {@4,$15}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r17.0<1;0>:f      r56.4<0>:f       {Compacted}
        cmp (8|M0)    (gt)f0.1   null<1>:f     acc2.0<1;1,0>:f   105.0:f              
        mul (8|M0)               r9.0<1>:f     acc1.0<1;1,0>:f   1.442695e+00:f              
        add (8|M0)               acc1.0<1>:f   r87.0<1;1,0>:f    -r3.0<1;1,0>:f   {Compacted}
        cmp (8|M0)    (lt)f0.0   null<1>:f     acc0.0<1;1,0>:f   -105.0:f              
        sync.nop                             null                             {Compacted,$15.dst}
        mul (8|M0)               r13.0<1>:f    r13.0<1;1,0>:f    r14.0<1;1,0>:f   {Compacted,$14.dst}
        math.exp (8|M0)          r12.0<1>:f    r17.0<1;1,0>:f                   {$0}
        mul (8|M0)               acc2.0<1>:f   acc1.0<1;1,0>:f   1.442695e+00:f              
(f1.0)  mov (8|M0)               r13.0<1>:ud   0x0:ud                              {F@2}
        math.exp (8|M0)          r14.0<1>:f    r9.0<1;1,0>:f                    {$1}
        cmp (8|M0)    (gt)f1.0   null<1>:f     acc0.0<1;1,0>:f   105.0:f               {I@1}
(f0.1)  mov (8|M0)               r13.0<1>:ud   0x7F800000:ud                             
        rndz (8|M0)              r16.0<1>:f    acc2.0<1;1,0>:f                  {Compacted}
        add (8|M0)               acc0.0<1>:f   r88.0<1;1,0>:f    -r3.0<1;1,0>:f   {Compacted}
        sync.nop                             null                             {Compacted,$1.dst}
        mul (8|M0)               r12.0<1>:f    r12.0<1;1,0>:f    r14.0<1;1,0>:f   {Compacted,$0.dst}
        add (8|M0)               r102.0<1>:f   r101.0<1;1,0>:f   r13.0<1;1,0>:f   {Compacted,I@1}
        mad (8|M0)               acc2.0<1>:f   acc1.0<1;0>:f     r16.0<1;0>:f      r56.5<0>:f       {Compacted,F@4}
(f0.0)  mov (8|M0)               r12.0<1>:ud   0x0:ud                              {F@3}
        mul (8|M0)               acc3.0<1>:f   acc0.0<1;1,0>:f   1.442695e+00:f              
(f1.0)  mov (8|M0)               r12.0<1>:ud   0x7F800000:ud                             
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r16.0<1;0>:f      r56.4<0>:f       {Compacted}
        add (8|M0)               r103.0<1>:f   r102.0<1;1,0>:f   r12.0<1;1,0>:f   {Compacted,A@1}
        rndz (8|M0)              r12.0<1>:f    acc3.0<1;1,0>:f                  {Compacted}
        mul (8|M0)               r13.0<1>:f    acc2.0<1;1,0>:f   1.442695e+00:f              
        mad (8|M0)               acc2.0<1>:f   acc0.0<1;0>:f     r12.0<1;0>:f      r56.5<0>:f       {Compacted,F@2}
        cmp (8|M0)    (lt)f0.1   null<1>:f     acc1.0<1;1,0>:f   -105.0:f              
        math.exp (8|M0)          r9.0<1>:f     r16.0<1;1,0>:f                   {$4}
        cmp (8|M0)    (gt)f0.0   null<1>:f     acc1.0<1;1,0>:f   105.0:f              
        math.exp (8|M0)          r14.0<1>:f    r13.0<1;1,0>:f                   {@4,$5}
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r12.0<1;0>:f      r56.4<0>:f       {Compacted}
        add (8|M0)               acc2.0<1>:f   r89.0<1;1,0>:f    -r3.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r15.0<1>:f    acc1.0<1;1,0>:f   1.442695e+00:f              
        mul (8|M0)               acc1.0<1>:f   acc2.0<1;1,0>:f   1.442695e+00:f              
        cmp (8|M0)    (lt)f1.0   null<1>:f     acc0.0<1;1,0>:f   -105.0:f              
        sync.nop                             null                             {Compacted,$5.dst}
        mul (8|M0)               r9.0<1>:f     r9.0<1;1,0>:f     r14.0<1;1,0>:f   {Compacted,$4.dst}
        math.exp (8|M0)          r13.0<1>:f    r12.0<1;1,0>:f                   {$6}
        rndz (8|M0)              r16.0<1>:f    acc1.0<1;1,0>:f                  {Compacted}
(f0.1)  mov (8|M0)               r9.0<1>:ud    0x0:ud                              {F@2}
        math.exp (8|M0)          r14.0<1>:f    r15.0<1;1,0>:f                   {$7}
        cmp (8|M0)    (gt)f0.1   null<1>:f     acc0.0<1;1,0>:f   105.0:f               {I@1}
(f0.0)  mov (8|M0)               r9.0<1>:ud    0x7F800000:ud                             
        mad (8|M0)               acc0.0<1>:f   acc2.0<1;0>:f     r16.0<1;0>:f      r56.5<0>:f       {Compacted,F@2}
        add (8|M0)               acc1.0<1>:f   r90.0<1;1,0>:f    -r3.0<1;1,0>:f   {Compacted}
        sync.nop                             null                             {Compacted,$7.dst}
        mul (8|M0)               r13.0<1>:f    r13.0<1;1,0>:f    r14.0<1;1,0>:f   {Compacted,$6.dst}
        add (8|M0)               r104.0<1>:f   r103.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted,I@1}
(f1.0)  mov (8|M0)               r13.0<1>:ud   0x0:ud                              {F@2}
        mul (8|M0)               acc3.0<1>:f   acc1.0<1;1,0>:f   1.442695e+00:f              
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r16.0<1;0>:f      r56.4<0>:f       {Compacted}
(f0.1)  mov (8|M0)               r13.0<1>:ud   0x7F800000:ud                             
        cmp (8|M0)    (lt)f0.0   null<1>:f     acc2.0<1;1,0>:f   -105.0:f              
        cmp (8|M0)    (gt)f1.0   null<1>:f     acc2.0<1;1,0>:f   105.0:f               {I@2}
        mul (8|M0)               r9.0<1>:f     acc0.0<1;1,0>:f   1.442695e+00:f              
        add (8|M0)               r105.0<1>:f   r104.0<1;1,0>:f   r13.0<1;1,0>:f   {Compacted,A@1}
        add (8|M0)               acc0.0<1>:f   r91.0<1;1,0>:f    -r3.0<1;1,0>:f   {Compacted}
        rndz (8|M0)              r13.0<1>:f    acc3.0<1;1,0>:f                  {Compacted}
        math.exp (8|M0)          r12.0<1>:f    r16.0<1;1,0>:f                   {$8}
        mul (8|M0)               acc2.0<1>:f   acc0.0<1;1,0>:f   1.442695e+00:f              
        math.exp (8|M0)          r14.0<1>:f    r9.0<1;1,0>:f                    {@5,$9}
        mad (8|M0)               acc3.0<1>:f   acc1.0<1;0>:f     r13.0<1;0>:f      r56.5<0>:f       {Compacted,F@2}
        rndz (8|M0)              r16.0<1>:f    acc2.0<1;1,0>:f                  {Compacted,$8.src}
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     r13.0<1;0>:f      r56.4<0>:f       {Compacted}
        sync.nop                             null                             {Compacted,$9.dst}
        mul (8|M0)               r12.0<1>:f    r12.0<1;1,0>:f    r14.0<1;1,0>:f   {Compacted,$8.dst}
        mad (8|M0)               acc3.0<1>:f   acc0.0<1;0>:f     r16.0<1;0>:f      r56.5<0>:f       {Compacted,F@3}
(f0.0)  mov (8|M0)               r12.0<1>:ud   0x0:ud                              {F@2}
        mul (8|M0)               r15.0<1>:f    acc2.0<1;1,0>:f   1.442695e+00:f              
(f1.0)  mov (8|M0)               r12.0<1>:ud   0x7F800000:ud                             
        cmp (8|M0)    (lt)f0.1   null<1>:f     acc1.0<1;1,0>:f   -105.0:f              
        math.exp (8|M0)          r9.0<1>:f     r13.0<1;1,0>:f                   {$10}
        add (8|M0)               r106.0<1>:f   r105.0<1;1,0>:f   r12.0<1;1,0>:f   {Compacted,I@1}
        math.exp (8|M0)          r14.0<1>:f    r15.0<1;1,0>:f                   {@3,$11}
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     r16.0<1;0>:f      r56.4<0>:f       {Compacted}
        cmp (8|M0)    (gt)f0.0   null<1>:f     acc1.0<1;1,0>:f   105.0:f              
        mul (8|M0)               r12.0<1>:f    acc2.0<1;1,0>:f   1.442695e+00:f              
        cmp (8|M0)    (lt)f1.0   null<1>:f     acc0.0<1;1,0>:f   -105.0:f              
        math.exp (8|M0)          r13.0<1>:f    r16.0<1;1,0>:f                   {$12}
        sync.nop                             null                             {Compacted,$11.dst}
        mul (8|M0)               r9.0<1>:f     r9.0<1;1,0>:f     r14.0<1;1,0>:f   {Compacted,$10.dst}
(f0.1)  mov (8|M0)               r9.0<1>:ud    0x0:ud                              {F@1}
        math.exp (8|M0)          r14.0<1>:f    r12.0<1;1,0>:f                   {$13}
        cmp (8|M0)    (gt)f0.1   null<1>:f     acc0.0<1;1,0>:f   105.0:f               {I@1}
(f0.0)  mov (8|M0)               r9.0<1>:ud    0x7F800000:ud                             
        sync.nop                             null                             {Compacted,$13.dst}
        mul (8|M0)               r13.0<1>:f    r13.0<1;1,0>:f    r14.0<1;1,0>:f   {Compacted,$12.dst}
        add (8|M0)               r107.0<1>:f   r106.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted,I@1}
(f1.0)  mov (8|M0)               r13.0<1>:ud   0x0:ud                              {F@2}
(f0.1)  mov (8|M0)               r13.0<1>:ud   0x7F800000:ud                             
        add (8|M0)               acc0.0<1>:f   r107.0<1;1,0>:f   r13.0<1;1,0>:f   {Compacted,A@1}
        mul (8|M0)               r108.0<1>:f   r93.0<1;1,0>:f    acc0.0<1;1,0>:f 
        cmp (8|M0)    (gt)f0.0   null<1>:f     r2.0<1;1,0>:f     r108.0<1;1,0>:f  {F@1}
(~f0.0) goto (8|M0)                          L6984                  L6984                
L6952:
        mov (8|M0)               r92.0<1>:d    0:w                              
        goto (8|M0)                          L6984                  L8088                
L6984:
        join (8|M0)                          L8088                                
L7000:
        cmp (8|M0)    (gt)f1.0   null<1>:f     r94.0<1;1,0>:f    r108.0<1;1,0>:f 
(~f1.0) goto (8|M0)                          L7064                  L7064                
L7032:
        mov (8|M0)               r92.0<1>:d    1:w                              
        goto (8|M0)                          L7064                  L8088                
L7064:
        join (8|M0)                          L8088                                
L7080:
        cmp (8|M0)    (gt)f0.1   null<1>:f     r95.0<1;1,0>:f    r108.0<1;1,0>:f 
(~f0.1) goto (8|M0)                          L7144                  L7144                
L7112:
        mov (8|M0)               r92.0<1>:d    2:w                              
        goto (8|M0)                          L7144                  L8088                
L7144:
        join (8|M0)                          L8088                                
L7160:
        cmp (8|M0)    (gt)f0.0   null<1>:f     r96.0<1;1,0>:f    r108.0<1;1,0>:f 
(~f0.0) goto (8|M0)                          L7224                  L7224                
L7192:
        mov (8|M0)               r92.0<1>:d    3:w                              
        goto (8|M0)                          L7224                  L8088                
L7224:
        join (8|M0)                          L8088                                
L7240:
        cmp (8|M0)    (gt)f1.0   null<1>:f     r97.0<1;1,0>:f    r108.0<1;1,0>:f 
(~f1.0) goto (8|M0)                          L7304                  L7304                
L7272:
        mov (8|M0)               r92.0<1>:d    4:w                              
        goto (8|M0)                          L7304                  L8088                
L7304:
        join (8|M0)                          L8088                                
L7320:
        cmp (8|M0)    (gt)f0.1   null<1>:f     r98.0<1;1,0>:f    r108.0<1;1,0>:f 
(~f0.1) goto (8|M0)                          L7384                  L7384                
L7352:
        mov (8|M0)               r92.0<1>:d    5:w                              
        goto (8|M0)                          L7384                  L8088                
L7384:
        join (8|M0)                          L8088                                
L7400:
        cmp (8|M0)    (gt)f0.0   null<1>:f     r99.0<1;1,0>:f    r108.0<1;1,0>:f 
(~f0.0) goto (8|M0)                          L7464                  L7464                
L7432:
        mov (8|M0)               r92.0<1>:d    6:w                              
        goto (8|M0)                          L7464                  L8088                
L7464:
        join (8|M0)                          L8088                                
L7480:
        cmp (8|M0)    (gt)f1.0   null<1>:f     r100.0<1;1,0>:f   r108.0<1;1,0>:f 
(~f1.0) goto (8|M0)                          L7544                  L7544                
L7512:
        mov (8|M0)               r92.0<1>:d    7:w                              
        goto (8|M0)                          L7544                  L8088                
L7544:
        join (8|M0)                          L8088                                
L7560:
        cmp (8|M0)    (gt)f0.1   null<1>:f     r101.0<1;1,0>:f   r108.0<1;1,0>:f 
(~f0.1) goto (8|M0)                          L7624                  L7624                
L7592:
        mov (8|M0)               r92.0<1>:d    8:w                              
        goto (8|M0)                          L7624                  L8088                
L7624:
        join (8|M0)                          L8088                                
L7640:
        cmp (8|M0)    (gt)f0.0   null<1>:f     r102.0<1;1,0>:f   r108.0<1;1,0>:f 
(~f0.0) goto (8|M0)                          L7704                  L7704                
L7672:
        mov (8|M0)               r92.0<1>:d    9:w                              
        goto (8|M0)                          L7704                  L8088                
L7704:
        join (8|M0)                          L8088                                
L7720:
        cmp (8|M0)    (gt)f1.0   null<1>:f     r103.0<1;1,0>:f   r108.0<1;1,0>:f 
(~f1.0) goto (8|M0)                          L7784                  L7784                
L7752:
        mov (8|M0)               r92.0<1>:d    10:w                              
        goto (8|M0)                          L7784                  L8088                
L7784:
        join (8|M0)                          L8088                                
L7800:
        cmp (8|M0)    (gt)f0.1   null<1>:f     r104.0<1;1,0>:f   r108.0<1;1,0>:f 
(~f0.1) goto (8|M0)                          L7864                  L7864                
L7832:
        mov (8|M0)               r92.0<1>:d    11:w                              
        goto (8|M0)                          L7864                  L8088                
L7864:
        join (8|M0)                          L8088                                
L7880:
        cmp (8|M0)    (gt)f0.0   null<1>:f     r105.0<1;1,0>:f   r108.0<1;1,0>:f 
(~f0.0) goto (8|M0)                          L7944                  L7944                
L7912:
        mov (8|M0)               r92.0<1>:d    12:w                              
        goto (8|M0)                          L7944                  L8088                
L7944:
        join (8|M0)                          L8088                                
L7960:
        cmp (8|M0)    (gt)f1.0   null<1>:f     r106.0<1;1,0>:f   r108.0<1;1,0>:f 
(~f1.0) goto (8|M0)                          L8024                  L8024                
L7992:
        mov (8|M0)               r92.0<1>:d    13:w                              
        goto (8|M0)                          L8024                  L8088                
L8024:
        join (8|M0)                          L8088                                
L8040:
        cmp (8|M0)    (gt)f0.1   null<1>:f     r107.0<1;1,0>:f   r108.0<1;1,0>:f 
(~f0.1) mov (8|M0)               r92.0<1>:d    15:w                              
(f0.1)  mov (8|M0)               r92.0<1>:d    14:w                              
L8088:
        join (8|M0)                          L8152                                
L8104:
        add (8|M0)               r2.0<1>:d     r73.0<1;1,0>:d    8192:w              
        mov (8|M0)               r3.0<1>:ud    r92.0<4;1,0>:ub                  {I@3}
        send.slm (8|M0)          null     r2      r3:1    0x0            0x02000904           {A@1,$3} // wr:1+1, rd:0; store.slm.d8u32.a32
L8152:
        join (8|M0)                          L8240                                
L8168:
        add (8|M0)               r109.0<1>:d   r73.0<1;1,0>:d    128:w               {Compacted}
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r109.0<1;1,0>:ud  r56.3<0;1,0>:ud  {A@1}
(~f0.0) goto (8|M0)                          L8240                  L8240                
L8208:
        mov (8|M0)               r73.0<1>:d    r109.0<1;1,0>:d                 
(W)     jmpi                                 L2640                                
L8240:
        join (8|M0)                          L8256                                
L8256:
        sync.nop                             null                             {Compacted,$3.src}
(W)     send.slm (1|M0)          r2       r49     null:0  0x0            0x0210001F           {$14} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$2.src}
(W)     mov (2|M0)               r3.10<1>:ub   r49.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$14.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$15} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r6.2<0;1,0>:d     0:w              
(~f1.0) cmp (8|M0)    (ne)f1.0   null<1>:w     r1.0<1;1,0>:w     0:w              
(f1.0)  goto (8|M0)                          L8632                  L8632                
L8400:
(W)     mov (1|M0)               r58.2<1>:d    0:w                              
(W)     mov (1|M0)               r110.0<2>:b   0:w                              
L8432:
(W)     add (1|M0)               r58.3<1>:d    r58.2<0;1,0>:d    1:w               {I@2}
(W)     add (1|M0)               r2.0<1>:d     r58.2<0;1,0>:d    8320:w              
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r58.3<0;1,0>:ud   r6.2<0;1,0>:ud   {I@2}
(W)     mov (1|M0)               r3.0<1>:ud    r110.0<0;1,0>:ub                 {$15.src}
(W)     send.slm (1|M0)          null     r2      r3:1    0x0            0x02000904           {A@1,$0} // wr:1+1, rd:0; store.slm.d8u32.a32
(~f1.1) goto (8|M0)                          L8632                  L8632                
L8528:
(W)     shl (1|M0)               r2.0<1>:d     r58.2<0;1,0>:d    4:w               {Compacted,$0.src}
(W)     mov (1|M0)               r8.0<1>:d     r110.0<0;1,0>:ub                
(W)     mov (1|M0)               r58.2<1>:d    r58.3<0;1,0>:d                  
(W)     add3 (1|M0)              r3.0<1>:d     r2.0<0;0>:d       r8.0<0;0>:d       8192:w               {I@2}
(W)     send.slm (1|M0)          r7       r3      null:0  0x0            0x02100900           {A@1,$1} // wr:1+0, rd:1; load.slm.d8u32.a32
(W)     mov (1|M0)               r110.0<2>:b   r7.0<0;1,0>:b                    {$1.dst}
(W)     jmpi                                 L8432                                
L8632:
        join (8|M0)                          L8648                                
L8648:
        sync.nop                             null                             {Compacted,$0.src}
(W)     send.slm (1|M0)          r2       r49     null:0  0x0            0x0210001F           {$2} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$15.src}
(W)     mov (2|M0)               r3.10<1>:ub   r49.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$2.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$3} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r6.2<0;1,0>:ud    r52.0<1;1,0>:ud 
(~f1.0) goto (8|M0)                          L13752                  L13752                
L8776:
        add (8|M0)               r2.0<1>:d     r52.0<1;1,0>:d    8320:w              
        shl (8|M0)               r7.0<1>:d     r52.0<1;1,0>:d    4:w               {Compacted}
        sync.nop                             null                             {Compacted,$3.src}
        send.slm (8|M0)          r3       r2      null:0  0x0            0x02100900           {A@2,$4} // wr:1+0, rd:1; load.slm.d8u32.a32
        shl (8|M0)               r9.0<1>:d     r52.0<1;1,0>:d    10:w               {Compacted}
(W)     mov (1|M0)               r6.6<1>:hf    0x4:hf                             
        mov (8|M0)               r12.0<1>:d    r3.0<4;1,0>:ub                   {$4.dst}
        add3 (8|M0)              r8.0<1>:d     r7.0<1;0>:d       r12.0<1;0>:d      8192:w               {I@1}
        shl (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    6:w               {Compacted}
        add (8|M0)               r10.0<1>:d    r9.0<1;1,0>:d     r12.0<1;1,0>:d   {Compacted,I@1}
        send.slm (8|M0)          r13      r10     null:0  0x0            0x02403500           {A@1,$5} // wr:1+0, rd:4; load.slm.d32x4.a32
        or (8|M0)                r21.0<1>:d    r10.0<1;1,0>:d    16:w               {Compacted}
        send.slm (8|M0)          r22      r21     null:0  0x0            0x02403500           {A@1,$6} // wr:1+0, rd:4; load.slm.d32x4.a32
        cmp (8|M0)    (gt)f0.1   null<1>:f     r14.0<1;1,0>:f    r13.0<1;1,0>:f   {$5.dst}
(f0.1)  sel (8|M0)               r11.0<2>:b    r6.6<0;1,0>:w     0:w               {F@2}
        cmp (8|M0)    (gt)f0.1   r2.0<1>:f     r14.0<1;1,0>:f    r13.0<1;1,0>:f   {I@1}
        or (8|M0)                r17.0<1>:d    r11.0<2;1,0>:ub   r10.0<1;1,0>:d  
        send.slm (8|M0)          r18      r17     null:0  0x0            0x02100500           {A@1,$7} // wr:1+0, rd:1; load.slm.d32.a32
        cmp (8|M0)    (gt)f0.1   null<1>:f     r15.0<1;1,0>:f    r18.0<1;1,0>:f   {$7.dst}
(~f0.1) sel (8|M0)               r3.0<1>:d     -r2.0<1;1,0>:d    2:w               {F@2}
        shl (8|M0)               r19.0<1>:d    r3.0<1;1,0>:d     2:w               {Compacted,I@1}
        or (8|M0)                r19.0<1>:d    r19.0<1;1,0>:d    r10.0<1;1,0>:d   {Compacted,I@1}
        send.slm (8|M0)          r9       r19     null:0  0x0            0x02100500           {A@1,$8} // wr:1+0, rd:1; load.slm.d32.a32
        cmp (8|M0)    (gt)f0.0   null<1>:f     r16.0<1;1,0>:f    r9.0<1;1,0>:f    {$8.dst}
(~f0.0) sel (8|M0)               r12.0<1>:d    r3.0<1;1,0>:d     3:w              
        shl (8|M0)               r20.0<1>:d    r12.0<1;1,0>:d    2:w               {Compacted,I@1}
        or (8|M0)                r20.0<1>:d    r20.0<1;1,0>:d    r10.0<1;1,0>:d   {Compacted,I@1}
        send.slm (8|M0)          r11      r20     null:0  0x0            0x02100500           {A@1,$9} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$9.dst}
        cmp (8|M0)    (gt)f1.1   null<1>:f     r22.0<1;1,0>:f    r11.0<1;1,0>:f   {$6.dst}
(~f1.1) sel (8|M0)               r2.0<1>:d     r12.0<1;1,0>:d    4:w              
        shl (8|M0)               r17.0<1>:d    r2.0<1;1,0>:d     2:w               {Compacted,I@1}
        or (8|M0)                r17.0<1>:d    r17.0<1;1,0>:d    r10.0<1;1,0>:d   {Compacted,I@1}
        send.slm (8|M0)          r18      r17     null:0  0x0            0x02100500           {A@1,$10} // wr:1+0, rd:1; load.slm.d32.a32
        cmp (8|M0)    (gt)f1.0   null<1>:f     r23.0<1;1,0>:f    r18.0<1;1,0>:f   {$10.dst}
        or (8|M0)                r18.0<1>:d    r10.0<1;1,0>:d    32:w               {Compacted,F@1}
        send.slm (8|M0)          r26      r18     null:0  0x0            0x02403500           {A@1,$11} // wr:1+0, rd:4; load.slm.d32x4.a32
(f1.0)  mov (8|M0)               r2.0<1>:d     5:w                              
        shl (8|M0)               r3.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@1}
        or (8|M0)                r3.0<1>:d     r3.0<1;1,0>:d     r10.0<1;1,0>:d   {Compacted,I@1}
        send.slm (8|M0)          r9       r3      null:0  0x0            0x02100500           {A@1,$12} // wr:1+0, rd:1; load.slm.d32.a32
        cmp (8|M0)    (gt)f0.1   null<1>:f     r24.0<1;1,0>:f    r9.0<1;1,0>:f    {$12.dst}
(f0.1)  mov (8|M0)               r2.0<1>:d     6:w                              
        shl (8|M0)               r11.0<1>:d    r2.0<1;1,0>:d     2:w               {Compacted,I@1}
        add (8|M0)               r11.0<1>:d    r10.0<1;1,0>:d    r11.0<1;1,0>:d   {Compacted,I@1}
        send.slm (8|M0)          r12      r11     null:0  0x0            0x02100500           {A@1,$13} // wr:1+0, rd:1; load.slm.d32.a32
        cmp (8|M0)    (gt)f0.0   null<1>:f     r25.0<1;1,0>:f    r12.0<1;1,0>:f   {$13.dst}
(~f0.0) sel (8|M0)               r19.0<1>:d    r2.0<1;1,0>:d     7:w              
        shl (8|M0)               r17.0<1>:d    r19.0<1;1,0>:d    2:w               {Compacted,I@1}
        add (8|M0)               r17.0<1>:d    r10.0<1;1,0>:d    r17.0<1;1,0>:d   {Compacted,I@1}
        send.slm (8|M0)          r20      r17     null:0  0x0            0x02100500           {A@1,$14} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$14.dst}
        cmp (8|M0)    (gt)f1.1   null<1>:f     r26.0<1;1,0>:f    r20.0<1;1,0>:f   {$11.dst}
(~f1.1) sel (8|M0)               r3.0<1>:d     r19.0<1;1,0>:d    8:w              
        or (8|M0)                r19.0<1>:d    r10.0<1;1,0>:d    48:w               {Compacted}
        shl (8|M0)               r9.0<1>:d     r3.0<1;1,0>:d     2:w               {Compacted,A@2}
        send.slm (8|M0)          r30      r19     null:0  0x0            0x02403500           {A@2,$15} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r9.0<1>:d     r10.0<1;1,0>:d    r9.0<1;1,0>:d    {Compacted,I@1}
        send.slm (8|M0)          r21      r9      null:0  0x0            0x02100500           {A@1,$0} // wr:1+0, rd:1; load.slm.d32.a32
        cmp (8|M0)    (gt)f1.0   null<1>:f     r27.0<1;1,0>:f    r21.0<1;1,0>:f   {$0.dst}
(f1.0)  mov (8|M0)               r3.0<1>:d     9:w                              
        shl (8|M0)               r2.0<1>:d     r3.0<1;1,0>:d     2:w               {Compacted,I@1}
        add (8|M0)               r2.0<1>:d     r10.0<1;1,0>:d    r2.0<1;1,0>:d    {Compacted,I@1}
        send.slm (8|M0)          r11      r2      null:0  0x0            0x02100500           {A@1,$1} // wr:1+0, rd:1; load.slm.d32.a32
        cmp (8|M0)    (gt)f0.1   null<1>:f     r28.0<1;1,0>:f    r11.0<1;1,0>:f   {$1.dst}
(f0.1)  mov (8|M0)               r3.0<1>:d     10:w                              
        shl (8|M0)               r12.0<1>:d    r3.0<1;1,0>:d     2:w               {Compacted,A@1}
        add (8|M0)               r12.0<1>:d    r10.0<1;1,0>:d    r12.0<1;1,0>:d   {Compacted,I@1}
        send.slm (8|M0)          r17      r12     null:0  0x0            0x02100500           {A@1,$2} // wr:1+0, rd:1; load.slm.d32.a32
        cmp (8|M0)    (gt)f0.0   null<1>:f     r29.0<1;1,0>:f    r17.0<1;1,0>:f   {$2.dst}
(~f0.0) sel (8|M0)               r18.0<1>:d    r3.0<1;1,0>:d     11:w              
        shl (8|M0)               r9.0<1>:d     r18.0<1;1,0>:d    2:w               {Compacted,I@1}
        add (8|M0)               r9.0<1>:d     r10.0<1;1,0>:d    r9.0<1;1,0>:d    {Compacted,I@1}
        send.slm (8|M0)          r20      r9      null:0  0x0            0x02100500           {A@1,$3} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$3.dst}
        cmp (8|M0)    (gt)f1.1   null<1>:f     r30.0<1;1,0>:f    r20.0<1;1,0>:f   {$15.dst}
(~f1.1) sel (8|M0)               r2.0<1>:d     r18.0<1;1,0>:d    12:w              
        shl (8|M0)               r11.0<1>:d    r2.0<1;1,0>:d     2:w               {Compacted,A@1}
        add (8|M0)               r11.0<1>:d    r10.0<1;1,0>:d    r11.0<1;1,0>:d   {Compacted,I@1}
        send.slm (8|M0)          r21      r11     null:0  0x0            0x02100500           {A@1,$4} // wr:1+0, rd:1; load.slm.d32.a32
        cmp (8|M0)    (gt)f1.0   null<1>:f     r31.0<1;1,0>:f    r21.0<1;1,0>:f   {$4.dst}
(f1.0)  mov (8|M0)               r2.0<1>:d     13:w                              
        shl (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@1}
        add (8|M0)               r3.0<1>:d     r10.0<1;1,0>:d    r2.0<1;1,0>:d    {Compacted,I@1}
        send.slm (8|M0)          r12      r3      null:0  0x0            0x02100500           {A@1,$5} // wr:1+0, rd:1; load.slm.d32.a32
        cmp (8|M0)    (gt)f0.1   null<1>:f     r32.0<1;1,0>:f    r12.0<1;1,0>:f   {$5.dst}
(f0.1)  mov (8|M0)               r2.0<1>:d     56:w                              
        add (8|M0)               r9.0<1>:d     r10.0<1;1,0>:d    r2.0<1;1,0>:d    {Compacted,I@1}
        send.slm (8|M0)          r17      r9      null:0  0x0            0x02100500           {A@1,$6} // wr:1+0, rd:1; load.slm.d32.a32
        cmp (8|M0)    (gt)f0.0   null<1>:f     r33.0<1;1,0>:f    r17.0<1;1,0>:f   {$6.dst}
(f0.0)  mov (8|M0)               r2.0<1>:d     60:w                              
        add (8|M0)               r2.0<1>:d     r10.0<1;1,0>:d    r2.0<1;1,0>:d    {Compacted,I@1}
        send.slm (8|M0)          r11      r2      null:0  0x0            0x02100500           {A@1,$7} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               acc0.0<1>:f   r13.0<1;1,0>:f    -r11.0<1;1,0>:f  {Compacted,$7.dst}
        add (8|M0)               acc1.0<1>:f   r14.0<1;1,0>:f    -r11.0<1;1,0>:f  {Compacted}
        mul (8|M0)               acc2.0<1>:f   acc0.0<1;1,0>:f   1.442695e+00:f              
        add (8|M0)               acc3.0<1>:f   r15.0<1;1,0>:f    -r11.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r21.0<1>:f    acc1.0<1;1,0>:f   1.442695e+00:f              
        rndz (8|M0)              r12.0<1>:f    acc2.0<1;1,0>:f                  {Compacted}
        mul (8|M0)               r34.0<1>:f    acc3.0<1;1,0>:f   1.442695e+00:f              
        rndz (8|M0)              r36.0<1>:f    r21.0<1;1,0>:f                   {Compacted,F@3}
        mad (8|M0)               r38.0<1>:f    acc0.0<1;0>:f     r12.0<1;0>:f      r56.5<0>:f       {Compacted,F@3}
        add (8|M0)               acc2.0<1>:f   r16.0<1;1,0>:f    -r11.0<1;1,0>:f  {Compacted}
        add (8|M0)               r39.0<1>:f    r22.0<1;1,0>:f    -r11.0<1;1,0>:f  {Compacted}
        rndz (8|M0)              r9.0<1>:f     r34.0<1;1,0>:f                   {Compacted,F@5}
        mad (8|M0)               r42.0<1>:f    acc1.0<1;0>:f     r36.0<1;0>:f      r56.5<0>:f       {Compacted,F@5}
        mad (8|M0)               r37.0<1>:f    r38.0<1;0>:f      r12.0<1;0>:f      r56.4<0>:f       {Compacted,F@5}
        mul (8|M0)               r17.0<1>:f    acc2.0<1;1,0>:f   1.442695e+00:f              
        mul (8|M0)               r21.0<1>:f    r39.0<1;1,0>:f    1.442695e+00:f               {F@5}
        mad (8|M0)               r46.0<1>:f    acc3.0<1;0>:f     r9.0<1;0>:f       r56.5<0>:f       {Compacted,F@5}
        mad (8|M0)               r40.0<1>:f    r42.0<1;0>:f      r36.0<1;0>:f      r56.4<0>:f       {Compacted,F@5}
        mul (8|M0)               r37.0<1>:f    r37.0<1;1,0>:f    1.442695e+00:f               {F@5}
        add (8|M0)               r43.0<1>:f    r23.0<1;1,0>:f    -r11.0<1;1,0>:f  {Compacted}
        cmp (8|M0)    (lt)f0.0   null<1>:f     acc0.0<1;1,0>:f   -105.0:f              
        add (8|M0)               r34.0<1>:f    r24.0<1;1,0>:f    -r11.0<1;1,0>:f  {Compacted}
        math.exp (8|M0)          r38.0<1>:f    r12.0<1;1,0>:f                   {$8}
        rndz (8|M0)              r20.0<1>:f    r17.0<1;1,0>:f                   {Compacted,F@7}
        rndz (8|M0)              r16.0<1>:f    r21.0<1;1,0>:f                   {Compacted,F@7}
        mad (8|M0)               r13.0<1>:f    r46.0<1;0>:f      r9.0<1;0>:f       r56.4<0>:f       {Compacted,F@7}
        mul (8|M0)               r40.0<1>:f    r40.0<1;1,0>:f    1.442695e+00:f               {F@7}
        math.exp (8|M0)          r41.0<1>:f    r37.0<1;1,0>:f                   {@7,$9}
        mul (8|M0)               r15.0<1>:f    r43.0<1;1,0>:f    1.442695e+00:f               {F@7}
        cmp (8|M0)    (lt)f1.1   null<1>:f     acc1.0<1;1,0>:f   -105.0:f              
        mul (8|M0)               r45.0<1>:f    r34.0<1;1,0>:f    1.442695e+00:f               {F@7}
        sync.nop                             null                             {Compacted,F@7}
        math.exp (8|M0)          r17.0<1>:f    r36.0<1;1,0>:f                   {$10}
        mad (8|M0)               r14.0<1>:f    acc2.0<1;0>:f     r20.0<1;0>:f      r56.5<0>:f       {Compacted}
        mad (8|M0)               r54.0<1>:f    r39.0<1;0>:f      r16.0<1;0>:f      r56.5<0>:f       {Compacted,F@7}
        mul (8|M0)               r13.0<1>:f    r13.0<1;1,0>:f    1.442695e+00:f               {F@7}
        math.exp (8|M0)          r42.0<1>:f    r40.0<1;1,0>:f                   {@7,$11}
        add (8|M0)               r46.0<1>:f    r25.0<1;1,0>:f    -r11.0<1;1,0>:f  {Compacted}
        rndz (8|M0)              r48.0<1>:f    r15.0<1;1,0>:f                   {Compacted,F@7}
        cmp (8|M0)    (gt)f1.0   null<1>:f     acc0.0<1;1,0>:f   105.0:f              
        cmp (8|M0)    (gt)f0.1   null<1>:f     acc1.0<1;1,0>:f   105.0:f              
        math.exp (8|M0)          r21.0<1>:f    r9.0<1;1,0>:f                    {$12}
        sync.nop                             null                             {Compacted,$9.dst}
        mul (8|M0)               r38.0<1>:f    r38.0<1;1,0>:f    r41.0<1;1,0>:f   {Compacted,$8.dst}
        sync.nop                             null                             {Compacted,$10.src}
        rndz (8|M0)              r36.0<1>:f    r45.0<1;1,0>:f                   {Compacted,F@7}
        mad (8|M0)               r44.0<1>:f    r14.0<1;0>:f      r20.0<1;0>:f      r56.4<0>:f       {Compacted,F@7}
        mad (8|M0)               acc1.0<1>:f   r54.0<1;0>:f      r16.0<1;0>:f      r56.4<0>:f       {Compacted,F@7}
        math.exp (8|M0)          r47.0<1>:f    r13.0<1;1,0>:f                   {@7,$13}
(f0.0)  mov (8|M0)               r38.0<1>:f    0.0:f                              
        add (8|M0)               acc0.0<1>:f   r26.0<1;1,0>:f    -r11.0<1;1,0>:f  {Compacted}
        cmp (8|M0)    (lt)f0.0   null<1>:f     acc3.0<1;1,0>:f   -105.0:f              
        mul (8|M0)               r37.0<1>:f    r46.0<1;1,0>:f    1.442695e+00:f               {F@7}
        mad (8|M0)               r55.0<1>:f    r43.0<1;0>:f      r48.0<1;0>:f      r56.5<0>:f       {Compacted,F@7}
        sync.nop                             null                             {Compacted,$11.dst}
        mul (8|M0)               r17.0<1>:f    r17.0<1;1,0>:f    r42.0<1;1,0>:f   {Compacted,$10.dst}
        mad (8|M0)               r22.0<1>:f    r34.0<1;0>:f      r36.0<1;0>:f      r56.5<0>:f       {Compacted,F@7}
        mul (8|M0)               r44.0<1>:f    r44.0<1;1,0>:f    1.442695e+00:f               {F@7}
        mul (8|M0)               r12.0<1>:f    acc1.0<1;1,0>:f   1.442695e+00:f              
        mul (8|M0)               r23.0<1>:f    acc0.0<1;1,0>:f   1.442695e+00:f              
(f1.1)  mov (8|M0)               r17.0<1>:f    0.0:f                              
        cmp (8|M0)    (gt)f1.1   null<1>:f     acc3.0<1;1,0>:f   105.0:f              
        add (8|M0)               r50.0<1>:f    r27.0<1;1,0>:f    -r11.0<1;1,0>:f  {Compacted}
        math.exp (8|M0)          r9.0<1>:f     r20.0<1;1,0>:f                   {$14}
        rndz (8|M0)              r24.0<1>:f    r37.0<1;1,0>:f                   {Compacted,F@7}
        mad (8|M0)               acc3.0<1>:f   r55.0<1;0>:f      r48.0<1;0>:f      r56.4<0>:f       {Compacted,F@7}
        add (8|M0)               r19.0<1>:f    r28.0<1;1,0>:f    -r11.0<1;1,0>:f  {Compacted}
        sync.nop                             null                             {Compacted,$13.dst}
        mul (8|M0)               r21.0<1>:f    r21.0<1;1,0>:f    r47.0<1;1,0>:f   {Compacted,$12.dst}
(~f1.0) sel (8|M0)               acc1.0<1>:f   r38.0<1;1,0>:f    inf:f              
        math.exp (8|M0)          r13.0<1>:f    r44.0<1;1,0>:f                   {@7,$15}
        rndz (8|M0)              r40.0<1>:f    r23.0<1;1,0>:f                   {Compacted,F@7}
        math.exp (8|M0)          r25.0<1>:f    r12.0<1;1,0>:f                   {$0}
(f0.1)  mov (8|M0)               r17.0<1>:f    inf:f                              
        math.exp (8|M0)          r20.0<1>:f    r16.0<1;1,0>:f                   {$1}
        mad (8|M0)               r37.0<1>:f    r22.0<1;0>:f      r36.0<1;0>:f      r56.4<0>:f       {Compacted}
(f0.0)  mov (8|M0)               r21.0<1>:f    0.0:f                              
        cmp (8|M0)    (lt)f1.0   null<1>:f     acc2.0<1;1,0>:f   -105.0:f              
        cmp (8|M0)    (gt)f0.1   null<1>:f     acc2.0<1;1,0>:f   105.0:f              
        cmp (8|M0)    (lt)f0.0   null<1>:f     r39.0<1;1,0>:f    -105.0:f              
        mul (8|M0)               r18.0<1>:f    r50.0<1;1,0>:f    1.442695e+00:f              
        mad (8|M0)               r42.0<1>:f    r46.0<1;0>:f      r24.0<1;0>:f      r56.5<0>:f       {Compacted}
        mul (8|M0)               r15.0<1>:f    acc3.0<1;1,0>:f   1.442695e+00:f              
        mul (8|M0)               acc3.0<1>:f   r19.0<1;1,0>:f    1.442695e+00:f              
        mad (8|M0)               r23.0<1>:f    acc0.0<1;0>:f     r40.0<1;0>:f      r56.5<0>:f       {Compacted,F@7}
        add (8|M0)               r45.0<1>:f    acc1.0<1;1,0>:f   r17.0<1;1,0>:f   {Compacted,F@7}
        mul (8|M0)               r37.0<1>:f    r37.0<1;1,0>:f    1.442695e+00:f               {F@7}
(f1.1)  mov (8|M0)               r21.0<1>:f    inf:f                              
        cmp (8|M0)    (gt)f1.1   null<1>:f     r39.0<1;1,0>:f    105.0:f              
        add (8|M0)               acc2.0<1>:f   r29.0<1;1,0>:f    -r11.0<1;1,0>:f  {Compacted}
        sync.nop                             null                             {Compacted,$15.src}
        rndz (8|M0)              r44.0<1>:f    r18.0<1;1,0>:f                   {Compacted,F@7}
        mad (8|M0)               r22.0<1>:f    r42.0<1;0>:f      r24.0<1;0>:f      r56.4<0>:f       {Compacted,F@7}
        math.exp (8|M0)          r16.0<1>:f    r15.0<1;1,0>:f                   {@7,$2}
        add (8|M0)               r27.0<1>:f    r30.0<1;1,0>:f    -r11.0<1;1,0>:f  {Compacted}
        sync.nop                             null                             {Compacted,$15.dst}
        mul (8|M0)               r9.0<1>:f     r9.0<1;1,0>:f     r13.0<1;1,0>:f   {Compacted,$14.dst}
        math.exp (8|M0)          r12.0<1>:f    r48.0<1;1,0>:f                   {$3}
        sync.nop                             null                             {Compacted,$1.dst}
        mul (8|M0)               r20.0<1>:f    r20.0<1;1,0>:f    r25.0<1;1,0>:f   {Compacted,$0.dst}
        rndz (8|M0)              r28.0<1>:f    acc3.0<1;1,0>:f                  {Compacted}
        add (8|M0)               acc3.0<1>:f   r45.0<1;1,0>:f    r21.0<1;1,0>:f   {Compacted,F@7}
        mad (8|M0)               r18.0<1>:f    r23.0<1;0>:f      r40.0<1;0>:f      r56.4<0>:f       {Compacted}
        math.exp (8|M0)          r15.0<1>:f    r37.0<1;1,0>:f                   {$4}
(f1.0)  mov (8|M0)               r9.0<1>:f     0.0:f                              
        sync.nop                             null                             {Compacted,F@6}
        math.exp (8|M0)          r13.0<1>:f    r36.0<1;1,0>:f                   {$5}
(f0.0)  mov (8|M0)               r20.0<1>:f    0.0:f                              
        cmp (8|M0)    (lt)f1.0   null<1>:f     r43.0<1;1,0>:f    -105.0:f              
(f0.1)  mov (8|M0)               r9.0<1>:f     inf:f                              
        cmp (8|M0)    (lt)f0.0   null<1>:f     r34.0<1;1,0>:f    -105.0:f              
        cmp (8|M0)    (gt)f0.1   null<1>:f     r43.0<1;1,0>:f    105.0:f              
        mul (8|M0)               r26.0<1>:f    acc2.0<1;1,0>:f   1.442695e+00:f              
        mad (8|M0)               r42.0<1>:f    r50.0<1;0>:f      r44.0<1;0>:f      r56.5<0>:f       {Compacted}
        mul (8|M0)               r22.0<1>:f    r22.0<1;1,0>:f    1.442695e+00:f              
        add (8|M0)               acc1.0<1>:f   r31.0<1;1,0>:f    -r11.0<1;1,0>:f  {Compacted}
        mad (8|M0)               r35.0<1>:f    r19.0<1;0>:f      r28.0<1;0>:f      r56.5<0>:f       {Compacted}
        mul (8|M0)               r18.0<1>:f    r18.0<1;1,0>:f    1.442695e+00:f              
        mul (8|M0)               r36.0<1>:f    r27.0<1;1,0>:f    1.442695e+00:f               {$5.src}
(f1.1)  mov (8|M0)               r20.0<1>:f    inf:f                              
        add (8|M0)               acc3.0<1>:f   acc3.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted,F@7}
        cmp (8|M0)    (gt)f1.1   null<1>:f     r34.0<1;1,0>:f    105.0:f              
        math.exp (8|M0)          r25.0<1>:f    r24.0<1;1,0>:f                   {$6}
        rndz (8|M0)              r29.0<1>:f    r26.0<1;1,0>:f                   {Compacted,F@7}
        mad (8|M0)               r3.0<1>:f     r42.0<1;0>:f      r44.0<1;0>:f      r56.4<0>:f       {Compacted,F@7}
        math.exp (8|M0)          r23.0<1>:f    r22.0<1;1,0>:f                   {@7,$7}
        sync.nop                             null                             {Compacted,$3.dst}
        mul (8|M0)               r12.0<1>:f    r12.0<1;1,0>:f    r16.0<1;1,0>:f   {Compacted,$2.dst}
        sync.nop                             null                             {Compacted,$5.dst}
        mul (8|M0)               r13.0<1>:f    r13.0<1;1,0>:f    r15.0<1;1,0>:f   {Compacted,$4.dst}
        mul (8|M0)               r41.0<1>:f    acc1.0<1;1,0>:f   1.442695e+00:f              
        rndz (8|M0)              r37.0<1>:f    r36.0<1;1,0>:f                   {Compacted,F@7}
        add (8|M0)               r9.0<1>:f     acc3.0<1;1,0>:f   r20.0<1;1,0>:f   {Compacted,F@7}
        send.slm (8|M0)          r20      r8      null:0  0x0            0x02100900           {A@1,$8} // wr:1+0, rd:1; load.slm.d8u32.a32
        mad (8|M0)               r24.0<1>:f    r35.0<1;0>:f      r28.0<1;0>:f      r56.4<0>:f       {Compacted,$6.src}
        add (8|M0)               acc3.0<1>:f   r32.0<1;1,0>:f    -r11.0<1;1,0>:f  {Compacted}
        math.exp (8|M0)          r22.0<1>:f    r18.0<1;1,0>:f                   {$9}
(f1.0)  mov (8|M0)               r12.0<1>:f    0.0:f                              
        math.exp (8|M0)          r16.0<1>:f    r40.0<1;1,0>:f                   {$10}
(f0.0)  mov (8|M0)               r13.0<1>:f    0.0:f                              
        cmp (8|M0)    (lt)f1.0   null<1>:f     r46.0<1;1,0>:f    -105.0:f              
(f0.1)  mov (8|M0)               r12.0<1>:f    inf:f                              
        cmp (8|M0)    (lt)f0.0   null<1>:f     acc0.0<1;1,0>:f   -105.0:f              
        cmp (8|M0)    (gt)f0.1   null<1>:f     r46.0<1;1,0>:f    105.0:f              
        mad (8|M0)               r26.0<1>:f    acc2.0<1;0>:f     r29.0<1;0>:f      r56.5<0>:f       {Compacted}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     1.442695e+00:f              
        rndz (8|M0)              r45.0<1>:f    r41.0<1;1,0>:f                   {Compacted}
        mad (8|M0)               r43.0<1>:f    r27.0<1;0>:f      r37.0<1;0>:f      r56.5<0>:f       {Compacted}
        mul (8|M0)               r24.0<1>:f    r24.0<1;1,0>:f    1.442695e+00:f              
        mul (8|M0)               r34.0<1>:f    acc3.0<1;1,0>:f   1.442695e+00:f              
(f1.1)  mov (8|M0)               r13.0<1>:f    inf:f                              
        add (8|M0)               r21.0<1>:f    r9.0<1;1,0>:f     r12.0<1;1,0>:f   {Compacted,F@7}
        cmp (8|M0)    (gt)f1.1   null<1>:f     acc0.0<1;1,0>:f   105.0:f              
        add (8|M0)               acc0.0<1>:f   r33.0<1;1,0>:f    -r11.0<1;1,0>:f  {Compacted}
        sync.nop                             null                             {Compacted,$9.src}
        mad (8|M0)               r18.0<1>:f    r26.0<1;0>:f      r29.0<1;0>:f      r56.4<0>:f       {Compacted,F@7}
        math.exp (8|M0)          r17.0<1>:f    r3.0<1;1,0>:f                    {@7,$11}
        sync.nop                             null                             {Compacted,$7.dst}
        mul (8|M0)               r25.0<1>:f    r25.0<1;1,0>:f    r23.0<1;1,0>:f   {Compacted,$6.dst}
        math.exp (8|M0)          r15.0<1>:f    r44.0<1;1,0>:f                   {$12}
        sync.nop                             null                             {Compacted,$10.dst}
        mul (8|M0)               r16.0<1>:f    r16.0<1;1,0>:f    r22.0<1;1,0>:f   {Compacted,$9.dst}
        mad (8|M0)               r30.0<1>:f    acc1.0<1;0>:f     r45.0<1;0>:f      r56.5<0>:f       {Compacted,F@7}
        rndz (8|M0)              r32.0<1>:f    r34.0<1;1,0>:f                   {Compacted,F@7}
        sync.nop                             null                             {Compacted,$8.src}
        add (8|M0)               r8.0<1>:f     r21.0<1;1,0>:f    r13.0<1;1,0>:f   {Compacted,F@7}
        mad (8|M0)               r26.0<1>:f    r43.0<1;0>:f      r37.0<1;0>:f      r56.4<0>:f       {Compacted}
        math.exp (8|M0)          r3.0<1>:f     r28.0<1;1,0>:f                   {$13}
(f1.0)  mov (8|M0)               r25.0<1>:f    0.0:f                              
        sync.nop                             null                             {Compacted,F@7}
        math.exp (8|M0)          r23.0<1>:f    r24.0<1;1,0>:f                   {$14}
(f0.0)  mov (8|M0)               r16.0<1>:f    0.0:f                              
        cmp (8|M0)    (lt)f1.0   null<1>:f     r50.0<1;1,0>:f    -105.0:f              
(f0.1)  mov (8|M0)               r25.0<1>:f    inf:f                              
        cmp (8|M0)    (lt)f0.0   null<1>:f     r19.0<1;1,0>:f    -105.0:f              
        cmp (8|M0)    (gt)f0.1   null<1>:f     r50.0<1;1,0>:f    105.0:f              
        mul (8|M0)               r11.0<1>:f    acc0.0<1;1,0>:f   1.442695e+00:f              
        mul (8|M0)               r18.0<1>:f    r18.0<1;1,0>:f    1.442695e+00:f              
        mad (8|M0)               r22.0<1>:f    r30.0<1;0>:f      r45.0<1;0>:f      r56.4<0>:f       {Compacted}
        mad (8|M0)               r43.0<1>:f    acc3.0<1;0>:f     r32.0<1;0>:f      r56.5<0>:f       {Compacted}
        mul (8|M0)               r26.0<1>:f    r26.0<1;1,0>:f    1.442695e+00:f               {F@7}
(f1.1)  mov (8|M0)               r16.0<1>:f    inf:f                              
        add (8|M0)               r13.0<1>:f    r8.0<1;1,0>:f     r25.0<1;1,0>:f   {Compacted,F@7}
        cmp (8|M0)    (gt)f1.1   null<1>:f     r19.0<1;1,0>:f    105.0:f              
        sync.nop                             null                             {Compacted,$14.src}
        rndz (8|M0)              r24.0<1>:f    r11.0<1;1,0>:f                   {Compacted,F@7}
        math.exp (8|M0)          r12.0<1>:f    r18.0<1;1,0>:f                   {@7,$15}
        sync.nop                             null                             {Compacted,$8.dst}
        shl (8|M0)               r11.0<1>:d    r20.0<4;1,0>:ub   2:w               {F@1}
        math.exp (8|M0)          r9.0<1>:f     r29.0<1;1,0>:f                   {$0}
        sync.nop                             null                             {Compacted,$12.dst}
        mul (8|M0)               r15.0<1>:f    r15.0<1;1,0>:f    r17.0<1;1,0>:f   {Compacted,$11.dst}
        math.exp (8|M0)          r14.0<1>:f    r37.0<1;1,0>:f                   {$1}
        sync.nop                             null                             {Compacted,$14.dst}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     r23.0<1;1,0>:f   {Compacted,$13.dst}
        mul (8|M0)               r22.0<1>:f    r22.0<1;1,0>:f    1.442695e+00:f              
        add (8|M0)               r8.0<1>:f     r13.0<1;1,0>:f    r16.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r18.0<1>:f    r43.0<1;0>:f      r32.0<1;0>:f      r56.4<0>:f       {Compacted,$15.src}
(f1.0)  mov (8|M0)               r15.0<1>:f    0.0:f                              
        sync.nop                             null                             {Compacted,F@6}
        math.exp (8|M0)          r17.0<1>:f    r26.0<1;1,0>:f                   {$2}
(f0.0)  mov (8|M0)               r3.0<1>:f     0.0:f                              
        cmp (8|M0)    (lt)f1.0   null<1>:f     acc2.0<1;1,0>:f   -105.0:f              
(f0.1)  mov (8|M0)               r15.0<1>:f    inf:f                              
        cmp (8|M0)    (lt)f0.0   null<1>:f     r27.0<1;1,0>:f    -105.0:f              
        cmp (8|M0)    (gt)f0.1   null<1>:f     acc2.0<1;1,0>:f   105.0:f              
        add (8|M0)               r11.0<1>:d    r10.0<1;1,0>:d    r11.0<1;1,0>:d   {Compacted,I@1}
        mad (8|M0)               r30.0<1>:f    acc0.0<1;0>:f     r24.0<1;0>:f      r56.5<0>:f       {Compacted}
        math.exp (8|M0)          r23.0<1>:f    r22.0<1;1,0>:f                   {@7,$3}
        mul (8|M0)               r18.0<1>:f    r18.0<1;1,0>:f    1.442695e+00:f               {F@7}
(f1.1)  mov (8|M0)               r3.0<1>:f     inf:f                              
        add (8|M0)               acc2.0<1>:f   r8.0<1;1,0>:f     r15.0<1;1,0>:f   {Compacted,F@6}
        cmp (8|M0)    (gt)f1.1   null<1>:f     r27.0<1;1,0>:f    105.0:f              
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          r16      r11     null:0  0x0            0x02100500           {$4} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$3.src}
        send.slm (8|M0)          r22      r2      null:0  0x0            0x02100500           {$5} // wr:1+0, rd:1; load.slm.d32.a32
        math.exp (8|M0)          r21.0<1>:f    r45.0<1;1,0>:f                   {$6}
        sync.nop                             null                             {Compacted,$0.dst}
        mul (8|M0)               r9.0<1>:f     r9.0<1;1,0>:f     r12.0<1;1,0>:f   {Compacted,$15.dst}
        sync.nop                             null                             {Compacted,$2.dst}
        mul (8|M0)               r14.0<1>:f    r14.0<1;1,0>:f    r17.0<1;1,0>:f   {Compacted,$1.dst}
        mad (8|M0)               r25.0<1>:f    r30.0<1;0>:f      r24.0<1;0>:f      r56.4<0>:f       {Compacted,F@7}
        math.exp (8|M0)          r13.0<1>:f    r18.0<1;1,0>:f                   {@7,$7}
        add (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,F@6}
(f1.0)  mov (8|M0)               r9.0<1>:f     0.0:f                              
        sync.nop                             null                             {Compacted,F@5}
        math.exp (8|M0)          r12.0<1>:f    r32.0<1;1,0>:f                   {$8}
(f0.0)  mov (8|M0)               r14.0<1>:f    0.0:f                              
        cmp (8|M0)    (lt)f1.0   null<1>:f     acc1.0<1;1,0>:f   -105.0:f              
(f0.1)  mov (8|M0)               r9.0<1>:f     inf:f                              
        cmp (8|M0)    (lt)f0.0   null<1>:f     acc3.0<1;1,0>:f   -105.0:f              
        cmp (8|M0)    (gt)f0.1   null<1>:f     acc1.0<1;1,0>:f   105.0:f              
        mul (8|M0)               r25.0<1>:f    r25.0<1;1,0>:f    1.442695e+00:f               {F@7}
(f1.1)  mov (8|M0)               r14.0<1>:f    inf:f                              
        add (8|M0)               acc1.0<1>:f   acc2.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted,F@5}
        cmp (8|M0)    (gt)f1.1   null<1>:f     acc3.0<1;1,0>:f   105.0:f              
        math.exp (8|M0)          r8.0<1>:f     r24.0<1;1,0>:f                   {$9}
        sync.nop                             null                             {Compacted,$6.dst}
        mul (8|M0)               r21.0<1>:f    r21.0<1;1,0>:f    r23.0<1;1,0>:f   {Compacted,$3.dst}
        sync.nop                             null                             {Compacted,$8.dst}
        mul (8|M0)               r12.0<1>:f    r12.0<1;1,0>:f    r13.0<1;1,0>:f   {Compacted,$7.dst}
        math.exp (8|M0)          r15.0<1>:f    r25.0<1;1,0>:f                   {@6,$10}
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted,F@5}
(f1.0)  mov (8|M0)               r21.0<1>:f    0.0:f                              
(f0.0)  mov (8|M0)               r12.0<1>:f    0.0:f                              
        cmp (8|M0)    (lt)f1.0   null<1>:f     acc0.0<1;1,0>:f   -105.0:f              
(f0.1)  mov (8|M0)               r21.0<1>:f    inf:f                              
        cmp (8|M0)    (gt)f0.0   null<1>:f     acc0.0<1;1,0>:f   105.0:f              
        sync.nop                             null                             {Compacted,$5.dst}
        add (8|M0)               r3.0<1>:f     r16.0<1;1,0>:f    -r22.0<1;1,0>:f  {Compacted,$4.dst}
(f1.1)  mov (8|M0)               r12.0<1>:f    inf:f                              
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r21.0<1;1,0>:f   {Compacted,F@4}
        sync.nop                             null                             {Compacted,$10.dst}
        mul (8|M0)               r8.0<1>:f     r8.0<1;1,0>:f     r15.0<1;1,0>:f   {Compacted,$9.dst}
        mul (8|M0)               acc2.0<1>:f   r3.0<1;1,0>:f     1.442695e+00:f               {F@4}
(f1.0)  mov (8|M0)               r8.0<1>:f     0.0:f                              
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r12.0<1;1,0>:f   {Compacted,F@5}
(f0.0)  mov (8|M0)               r8.0<1>:f     inf:f                              
        rndz (8|M0)              r13.0<1>:f    acc2.0<1;1,0>:f                  {Compacted}
        add (8|M0)               r14.0<1>:f    acc1.0<1;1,0>:f   r8.0<1;1,0>:f    {Compacted,F@2}
        mad (8|M0)               acc1.0<1>:f   r3.0<1;0>:f       r13.0<1;0>:f      r56.5<0>:f       {Compacted,F@2}
        and (8|M0)    (eq)f1.1   r15.0<1>:d    r14.0<1;1,0>:d    2139095040:d               {F@2}
        add (8|M0)               acc2.0<1>:d   r20.0<4;1,0>:ub   r7.0<1;1,0>:d   
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r13.0<1;0>:f      r56.4<0>:f       {Compacted}
(W)     mov (1|M0)               r2.0<1>:f     0x4F800000:f                               {Compacted}
        and (8|M0)    (eq)f0.1   null<1>:d     r14.0<1;1,0>:d    8388607:d              
        shl (8|M0)               r11.0<1>:d    acc2.0<1;1,0>:d   2:w              
        mul (8|M0)               r16.0<1>:f    acc1.0<1;1,0>:f   1.442695e+00:f              
        cmp (8|M0)    (eq)f0.0   null<1>:d     r15.0<1;1,0>:d    0:w               {Compacted,I@4}
        math.exp (8|M0)          r9.0<1>:f     r13.0<1;1,0>:f                   {$11}
(W)     mov (1|M0)               r2.2<1>:hf    0x1:hf                             
(f1.1)  sel (8|M0)               r8.0<1>:f     r2.0<0;1,0>:f     1.0:f               {F@3}
        math.exp (8|M0)          r10.0<1>:f    r16.0<1;1,0>:f                   {@3,$12}
        sync.nop                             null                             {Compacted,$11.src}
        addc (8|M0)              r13.0<1>:ud   r4.0<0;1,0>:ud    r11.0<1;1,0>:ud  {AccWrEn,Compacted,I@2}
        cmp (8|M0)    (lt)f1.1   null<1>:f     r3.0<1;1,0>:f     -105.0:f              
(f0.0)  sel (8|M0)               r12.0<1>:uw   r2.2<0;1,0>:uw    0x0:uw              {F@3}
(f0.1)  sel (8|M0)               r17.0<1>:uw   r2.2<0;1,0>:uw    0x0:uw             
        cmp (8|M0)    (gt)f0.1   null<1>:f     r3.0<1;1,0>:f     105.0:f               {I@1}
        mov (8|M0)               r2.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,F@3}
        sync.nop                             null                             {Compacted,$12.dst}
        mul (8|M0)               r9.0<1>:f     r9.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,$11.dst}
(f1.1)  mov (8|M0)               r9.0<1>:f     0.0:f                              
        add (8|M0)               r20.1<2>:ud   r2.0<1;1,0>:ud    r4.1<0;1,0>:ud   {I@1}
        mov (8|M0)               r20.0<2>:d    r13.0<1;1,0>:d                  
(~f0.1) sel (8|M0)               r18.0<1>:f    r9.0<1;1,0>:f     inf:f               {F@1}
        send.ugm (8|M0)          r9       r20     null:0  0x0            0x04100580           {A@1,$13} // wr:2+0, rd:1; load.ugm.d32.a64
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r15.0<1;1,0>:ud   0x64000000:ud             
        or (8|M0)     (ne)f0.0   null<1>:uw    r12.0<1;1,0>:uw   r17.0<1;1,0>:uw 
        shl (8|M0)               r16.0<1>:d    r52.0<1;1,0>:d    2:w               {Compacted}
(f1.0)  mov (8|M0)               r8.0<1>:f     0x2F800000:f                              
(W)     not (1|M0)               f1.1<1>:uw    f0.0<0;1,0>:uw                   {Compacted}
        mul (8|M0)               r15.0<1>:f    r14.0<1;1,0>:f    r8.0<1;1,0>:f    {Compacted,A@1}
        addc (8|M0)              r7.0<1>:ud    r5.4<0;1,0>:ud    r16.0<1;1,0>:ud  {AccWrEn,Compacted,I@2}
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r15.0<1>:f    r15.0<1;1,0>:f                   {$14}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     r18.0<1;1,0>:f    r14.0<1;1,0>:f   {I@3}
        addc (8|M0)              r12.0<1>:ud   r5.6<0;1,0>:ud    r16.0<1;1,0>:ud  {AccWrEn,Compacted}
        mul (8|M0)               acc2.0<1>:f   r15.0<1;1,0>:f    r18.0<1;1,0>:f   {Compacted,$14.dst}
        mov (8|M0)               r3.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M0)               r22.1<2>:ud   r10.0<1;1,0>:ud   r5.5<0;1,0>:ud   {I@3}
        mul (8|M0)               r15.0<1>:f    acc2.0<1;1,0>:f   r8.0<1;1,0>:f    {Compacted}
        mov (8|M0)               r22.0<2>:d    r7.0<1;1,0>:d                   
        add (8|M0)               r24.1<2>:ud   r3.0<1;1,0>:ud    r5.7<0;1,0>:ud   {I@3}
(f1.1)  mov (8|M0)               r15.0<1>:f    1.0:f                              
        mov (8|M0)               r24.0<2>:d    r12.0<1;1,0>:d                  
        send.ugm (8|M0)          null     r22     r9:1    0x0            0x04000584           {A@3,$13} // wr:2+1, rd:0; store.ugm.d32.a64
        send.ugm (8|M0)          null     r24     r15:1   0x0            0x04000584           {A@1,$15} // wr:2+1, rd:0; store.ugm.d32.a64
L13752:
        join (8|M0)                          L13768                                
L13768:
(W)     mov (8|M0)               r127.0<1>:f   r49.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L13792:
(W)     mov (16|M0)              null<1>:ud    0xE0A3CC3C:ud                             
(W)     mov (16|M0)              null<1>:ud    0xD02EE1E3:ud                             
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
