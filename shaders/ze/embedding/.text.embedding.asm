L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     and (1|M0)               r127.0<1>:uw  r0.4<0;1,0>:uw    0xFF:uw             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x20:ud              {I@2}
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
(W)     send.dc0 (8|M0)          r5       r127    null:0  0x0            0x021842FD           {A@1,$2} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r2.0<1>:ud    r0.0<1;1,0>:ud                   {$0.dst}
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     cmp (16|M0)   (lt)f1.0   null<1>:d     r2.1<0;1,0>:ud    r5.0<0;1,0>:ud   {A@1}
(~f1.0) goto (16|M0)                         L1624                  L1624                
L336:
(W)     shl (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     2:w               {Compacted,$1.dst}
(W)     shr (1|M0)               r3.1<1>:ud    r2.1<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r6.0<1>:ud    r3.0<0;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r8.0<2>:f     r6.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r8.1<2>:ud    r7.0<0;0>:ud      r3.1<0;0>:ud      r4.1<0>:ud       {I@1}
(W)     send.ugm (1|M0)          r9       r8      null:0  0x0            0x02108580           {A@1,$3} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     cmp (16|M0)   (lt)f0.1   null<1>:d     r9.0<0;1,0>:ud    r5.2<0;1,0>:ud   {$3.dst}
(~f0.1) goto (16|M0)                         L1624                  L1624                
L456:
(W)     shr (1|M0)               r3.2<1>:ud    r5.1<0;1,0>:ud    5:w              
        mov (16|M0)              r13.0<1>:d    r1.0<1;1,0>:uw                  
(W)     mul (1|M0)               acc0.0<1>:d   r9.0<0;1,0>:d     r3.4<0;1,0>:uw   {Compacted,I@2}
(W)     mach (1|M0)              r10.0<1>:d    r9.0<0;1,0>:d     r3.2<0;1,0>:d    {Compacted}
        shr (16|M0)              r15.0<1>:ud   r13.0<1;1,0>:ud   4:w               {I@3}
(W)     shl (1|M0)               r3.3<1>:d     r10.0<0;1,0>:d    1:w               {Compacted,I@2}
(W)     shr (1|M0)               r3.4<1>:ud    r10.0<0;1,0>:ud   31:w              
(W)     addc (1|M0)              r11.0<1>:ud   r3.3<0;1,0>:ud    r4.4<0;1,0>:ud   {AccWrEn,I@2}
        and (16|M0)              r15.0<1>:d    r15.0<1;1,0>:d    4094:w              
(W)     mov (1|M0)               r12.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r17.0<1>:ud   r11.0<0;1,0>:ud   r15.0<1;1,0>:ud  {AccWrEn,Compacted,I@2}
(W)     add3 (1|M0)              r3.5<1>:ud    r12.0<0;0>:ud     r3.4<0;0>:ud      r4.5<0>:ud       {I@2}
(W)     shr (1|M0)               r3.6<1>:ud    r5.1<0;1,0>:ud    2:w              
        add (8|M0)               r19.0<1>:ud   acc0.0<1;1,0>:ud  r3.5<0;1,0>:ud   {I@2}
        addc (8|M8)              r18.0<1>:ud   r11.0<0;1,0>:ud   r16.0<1;1,0>:ud  {AccWrEn}
        and (16|M0)              r24.0<1>:d    r13.0<1;1,0>:d    0xFFFC:uw             
        add (8|M8)               r20.0<1>:ud   acc0.0<1;1,0>:ud  r3.5<0;1,0>:ud  
(W)     mul (1|M0)               acc0.0<1>:d   r9.0<0;1,0>:d     r3.12<0;1,0>:uw  {Compacted,I@5}
(W)     mach (1|M0)              r21.0<1>:d    r9.0<0;1,0>:d     r3.6<0;1,0>:d    {Compacted}
        cmp (16|M0)   (gt)f0.0   null<1>:d     r5.1<0;1,0>:ud    r13.0<1;1,0>:ud 
(W)     shl (1|M0)               r3.7<1>:d     r21.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r6.1<1>:ud    r21.0<0;1,0>:ud   30:w              
(W)     addc (1|M0)              r22.0<1>:ud   r3.7<0;1,0>:ud    r4.2<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r23.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r26.0<1>:ud   r22.0<0;1,0>:ud   r24.0<1;1,0>:ud  {AccWrEn,Compacted,I@2}
(W)     add3 (1|M0)              r5.3<1>:ud    r23.0<0;0>:ud     r6.1<0;0>:ud      r4.3<0>:ud       {I@2}
        add (8|M0)               r28.0<1>:ud   acc0.0<1;1,0>:ud  r5.3<0;1,0>:ud   {I@1}
        addc (8|M8)              r27.0<1>:ud   r22.0<0;1,0>:ud   r25.0<1;1,0>:ud  {AccWrEn}
        add (8|M8)               r29.0<1>:ud   acc0.0<1;1,0>:ud  r5.3<0;1,0>:ud  
(W)     mul (1|M0)               acc0.0<1>:d   r2.1<0;1,0>:d     r5.2<0;1,0>:uw  
(W)     mach (1|M0)              r30.0<1>:d    r2.1<0;1,0>:d     r5.1<0;1,0>:d   
        addc (8|M0)              r31.0<1>:ud   r30.0<0;1,0>:ud   r13.0<1;1,0>:ud  {AccWrEn,Compacted,I@1}
        mov (8|M0)               r34.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r32.0<1>:ud   r30.0<0;1,0>:ud   r14.0<1;1,0>:ud  {AccWrEn}
        mov (8|M8)               r35.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        shl (16|M0)              r36.0<1>:d    r31.0<1;1,0>:d    2:w               {Compacted,I@2}
        shl (16|M0)              r34.0<1>:d    r34.0<1;1,0>:d    2:w               {Compacted,I@2}
        shr (16|M0)              r31.0<1>:ud   r31.0<1;1,0>:ud   30:w              
        addc (8|M0)              r38.0<1>:ud   r36.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn,Compacted,I@3}
        or (16|M0)               r34.0<1>:d    r34.0<1;1,0>:d    r31.0<1;1,0>:d   {Compacted,I@2}
        add3 (8|M0)              r40.0<1>:ud   acc0.0<1;0>:ud    r34.0<1;0>:ud     r4.7<0>:ud       {I@1}
        addc (8|M8)              r39.0<1>:ud   r37.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn}
        add3 (8|M8)              r41.0<1>:ud   acc0.0<1;0>:ud    r35.0<1;0>:ud     r4.7<0>:ud      
(~f0.0) goto (16|M0)                         L1624                  L1624                
L1024:
        shl (16|M0)              r42.0<1>:d    r13.0<1;1,0>:d    3:w               {Compacted}
(W)     mov (1|M0)               r5.4<1>:d     24:w                              
        bfn.0x78 (16|M0)         r44.0<1>:ud   r42.0<1;0>:ud     r5.4<0;0>:ud      r5.4<0>:ud       {I@1} // (~s0|~s1)^~s2
L1064:
        mov (8|M0)               r50.0<2>:d    r26.0<1;1,0>:d                  
        mov (8|M8)               r52.0<2>:d    r27.0<1;1,0>:d                  
        mov (8|M0)               r50.1<2>:d    r28.0<1;1,0>:d                  
        mov (8|M8)               r52.1<2>:d    r29.0<1;1,0>:d                  
        mov (8|M0)               r46.0<2>:d    r17.0<1;1,0>:d                  
        send.ugm (16|M0)         r60      r50     null:0  0x0            0x08200580           {A@2,$5} // wr:4+0, rd:2; load.ugm.d32.a64
        mov (8|M8)               r48.0<2>:d    r18.0<1;1,0>:d                  
        mov (8|M0)               r46.1<2>:d    r19.0<1;1,0>:d                  
        mov (8|M8)               r48.1<2>:d    r20.0<1;1,0>:d                  
        addc (8|M0)              r66.0<1>:ud   r17.0<1;1,0>:ud   0x8:ud              {AccWrEn,Compacted}
        send.ugm (16|M0)         r58      r46     null:0  0x0            0x08200B80           {A@2,$6} // wr:4+0, rd:2; load.ugm.d16u32.a64
        add (8|M0)               r19.0<1>:ud   acc0.0<1;1,0>:ud  r19.0<1;1,0>:ud 
        addc (8|M8)              r67.0<1>:ud   r18.0<1;1,0>:ud   0x8:ud              {AccWrEn}
        add (16|M0)              r13.0<1>:d    r13.0<1;1,0>:d    128:w               {Compacted}
        add (8|M8)               r20.0<1>:ud   acc0.0<1;1,0>:ud  r20.0<1;1,0>:ud 
        addc (8|M0)              r68.0<1>:ud   r26.0<1;1,0>:ud   0x80:ud              {AccWrEn,Compacted}
        cmp (16|M0)   (lt)f1.1   null<1>:d     r13.0<1;1,0>:ud   r5.1<0;1,0>:ud   {I@3}
        add (8|M0)               r28.0<1>:ud   acc0.0<1;1,0>:ud  r28.0<1;1,0>:ud 
        addc (8|M8)              r69.0<1>:ud   r27.0<1;1,0>:ud   0x80:ud              {AccWrEn}
        mov (8|M0)               r54.0<2>:d    r38.0<1;1,0>:d                   {$4.src}
        add (8|M8)               r29.0<1>:ud   acc0.0<1;1,0>:ud  r29.0<1;1,0>:ud 
        addc (8|M0)              r70.0<1>:ud   r38.0<1;1,0>:ud   0x200:ud              {AccWrEn,Compacted}
        mov (8|M8)               r56.0<2>:d    r39.0<1;1,0>:d                  
        mov (8|M0)               r54.1<2>:d    r40.0<1;1,0>:d                  
        mov (8|M8)               r56.1<2>:d    r41.0<1;1,0>:d                  
        add (8|M0)               r40.0<1>:ud   acc0.0<1;1,0>:ud  r40.0<1;1,0>:ud 
        addc (8|M8)              r71.0<1>:ud   r39.0<1;1,0>:ud   0x200:ud              {AccWrEn}
        add (8|M8)               r41.0<1>:ud   acc0.0<1;1,0>:ud  r41.0<1;1,0>:ud 
        shl (16|M0)              r60.0<1>:d    r60.0<1;1,0>:d    r44.0<1;1,0>:d   {Compacted,$5.dst}
        asr (16|M0)              r60.0<1>:d    r60.0<1;1,0>:d    24:w               {Compacted,I@1}
        mov (16|M0)              r62.0<1>:f    r60.0<1;1,0>:d                   {Compacted,I@1}
        mov (16|M0)              r33.0<1>:uw   r58.0<2;1,0>:uw                  {$6.dst}
        mov (16|M0)              acc0.0<1>:f   r33.0<1;1,0>:hf                  {I@1}
        mul (16|M0)              r64.0<1>:f    acc0.0<1;1,0>:f   r62.0<1;1,0>:f   {Compacted,F@2}
        send.ugm (16|M0)         null     r54     r64:2   0x0            0x08000584           {A@1,$4} // wr:4+2, rd:0; store.ugm.d32.a64
(~f1.1) goto (16|M0)                         L1624                  L1624                
L1576:
        mov (16|M0)              r38.0<1>:f    r70.0<1;1,0>:f                   {Compacted}
        mov (16|M0)              r26.0<1>:f    r68.0<1;1,0>:f                   {Compacted}
        mov (16|M0)              r17.0<1>:d    r66.0<1;1,0>:d                  
(W)     jmpi                                 L1064                                
L1624:
        join (16|M0)                         L1640                                
L1640:
(W)     mov (8|M0)               r127.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L1664:
(W)     mov (16|M0)              null<1>:ud    0xD5B63C91:ud                             
(W)     mov (16|M0)              null<1>:ud    0xE3EABDBE:ud                             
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
