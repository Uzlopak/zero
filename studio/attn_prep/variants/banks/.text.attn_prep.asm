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
(W)     mov (8|M0)               r47.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.allwr                           ($0,$2)                
(W)     addc (1|M0)              r2.0<1>:ud    r6.0<0;1,0>:ud    0x4:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r48.0<1>:d    r47.6<0;1,0>:d                   {I@3}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$1.dst}
(W)     mov (1|M0)               r8.0<2>:f     r2.0<0;1,0>:f                    {Compacted,I@3}
(W)     add (1|M0)               r8.1<2>:ud    r3.0<0;1,0>:ud    r6.1<0;1,0>:ud   {I@1}
(W)     send.ugm (1|M0)          r9       r8      null:0  0x0            0x02108580           {A@1,$3} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     cmp (16|M0)   (lt)f1.0   null<1>:d     r48.0<0;1,0>:ud   r9.0<0;1,0>:ud   {$3.dst}
(~f1.0) goto (16|M0)                         L3616                  L3616                
L424:
(W)     mov (2|M0)               r2.0<1>:f     r6.0<1;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r48.1<1>:f    r47.1<0;1,0>:f                   {Compacted}
(W)     send.ugm (1|M0)          r49      r2      null:0  0x0            0x0210B580           {A@2,$4} // wr:1+0, rd:1; load.ugm.d32x4t.a64
(W)     cmp (16|M0)   (lt)f0.0   null<1>:d     r48.1<0;1,0>:ud   r6.2<0;1,0>:ud   {F@1}
(f0.0)  goto (16|M0)                         L568                  L568                
L488:
(W)     mul (1|M0)               acc0.0<1>:d   r48.0<0;1,0>:d    r6.6<0;1,0>:uw   {Compacted}
(W)     mach (1|M0)              r8.0<1>:d     r48.0<0;1,0>:d    r6.3<0;1,0>:d    {Compacted}
(W)     mov (2|M0)               r48.4<1>:f    r4.4<1;1,0>:f                   
(W)     mov (2|M0)               r48.6<1>:ud   r5.0<1;1,0>:ud                  
(W)     add3 (1|M0)              r48.2<1>:d    r8.0<0;0>:d       r48.1<0;0>:d      -r6.2<0>:d       {I@2}
        goto (16|M0)                         L568                  L648                
L568:
        join (16|M0)                         L648                                
L584:
(W)     mul (1|M0)               acc0.0<1>:d   r48.0<0;1,0>:d    r6.4<0;1,0>:uw   {Compacted}
(W)     mach (1|M0)              r2.0<1>:d     r48.0<0;1,0>:d    r6.2<0;1,0>:d    {Compacted,$4.src}
(W)     mov (2|M0)               r48.4<1>:ud   r4.2<1;1,0>:ud                   {F@1}
(W)     add (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     r48.1<0;1,0>:d   {Compacted,I@2}
(W)     mov (2|M0)               r48.6<1>:ud   r4.0<1;1,0>:ud                  
(W)     shl (1|M0)               r48.2<1>:d    r3.0<0;1,0>:d     1:w               {Compacted,I@2}
L648:
        join (16|M0)                         L3616                                
L664:
(W)     mul (1|M0)               acc0.0<1>:d   r48.2<0;1,0>:d    r6.8<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r54.0<1>:d    r48.2<0;1,0>:d    r6.4<0;1,0>:d   
        mov (16|M0)              r8.0<1>:d     r1.0<1;1,0>:uw                  
        sync.nop                             null                             {Compacted,$4.src}
(W)     shl (1|M0)               r2.0<1>:d     r54.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r12.0<1>:ud   r54.0<0;1,0>:ud   30:w              
(W)     addc (1|M0)              r55.0<1>:ud   r2.0<0;1,0>:ud    r48.6<0;1,0>:ud  {AccWrEn,I@2}
        shl (16|M0)              r10.0<1>:d    r8.0<1;1,0>:d     2:w               {Compacted}
(W)     mov (1|M0)               r14.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        shr (16|M0)              r8.0<1>:ud    r8.0<1;1,0>:ud    30:w              
        addc (8|M0)              r15.0<1>:ud   r55.0<0;1,0>:ud   r10.0<1;1,0>:ud  {AccWrEn,Compacted,I@3}
(W)     add3 (1|M0)              r54.1<1>:ud   r14.0<0;0>:ud     r12.0<0;0>:ud     r48.7<0>:ud      {I@3}
        mov (8|M0)               r27.0<2>:d    r15.0<1;1,0>:d                   {I@2}
        add3 (8|M0)              r17.0<1>:ud   acc0.0<1;0>:ud    r54.1<0;0>:ud     r8.0<1>:ud       {I@2}
        addc (8|M8)              r16.0<1>:ud   r55.0<0;1,0>:ud   r11.0<1;1,0>:ud  {AccWrEn}
        mov (8|M0)               r27.1<2>:d    r17.0<1;1,0>:d                   {I@2}
        add3 (8|M8)              r18.0<1>:ud   acc0.0<1;0>:ud    r54.1<0;0>:ud     r9.0<1>:ud      
        addc (8|M0)              r19.0<1>:ud   r15.0<1;1,0>:ud   0x200:ud              {AccWrEn,Compacted}
        mov (8|M8)               r29.0<2>:d    r16.0<1;1,0>:d                   {I@4}
        mov (8|M0)               r21.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r20.0<1>:ud   r16.0<1;1,0>:ud   0x200:ud              {AccWrEn}
        add (8|M0)               r23.1<2>:ud   r21.0<1;1,0>:ud   r17.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r23.0<2>:d    r19.0<1;1,0>:d                  
        add (8|M8)               r25.1<2>:ud   r22.0<1;1,0>:ud   r18.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r25.0<2>:d    r20.0<1;1,0>:d                  
        mov (8|M8)               r29.1<2>:d    r18.0<1;1,0>:d                  
        send.ugm (16|M0)         r60      r23     null:0  0x0            0x08200580           {A@2,$5} // wr:4+0, rd:2; load.ugm.d32.a64
        send.ugm (16|M0)         r58      r27     null:0  0x0            0x08200580           {A@1,$6} // wr:4+0, rd:2; load.ugm.d32.a64
(W)     mov (8|M0)               r31.0<1>:w    0x76543210:v                              
(W)     add (8|M0)               r31.8<1>:w    r31.0<1;1,0>:w    8:w               {I@1}
        cmp (16|M0)   (eq)f0.1   null<1>:w     r31.0<1;1,0>:w    0:w               {I@1}
        mul (16|M0)              acc0.0<1>:f   r60.0<1;1,0>:f    r60.0<1;1,0>:f   {Compacted,$5.dst}
        mad (16|M0)              r34.0<1>:f    acc0.0<1;0>:f     r58.0<1;0>:f      r58.0<1>:f       {$6.dst}
(W)     mov (4|M0)               r74.0<1>:f    r34.0<1;1,0>:f                   {F@1}
(W)     mov (4|M0)               r64.4<1>:f    r34.4<1;1,0>:f                  
(W)     mov (4|M0)               r75.0<1>:f    r35.0<1;1,0>:f                  
(W)     mov (4|M0)               r65.4<1>:f    r35.4<1;1,0>:f                  
(~f0.1) goto (16|M0)                         L1400                  L1400                
L1200:
// r36, r38 and r40 below: the two or three registers one instruction reads do not share a bank or a parity.
(W)     add (1|M0)               r36.0<1>:f    r74.0<0;1,0>:f    r74.1<0;1,0>:f   {Compacted,F@4}
(W)     add (1|M0)               r3.0<1>:f     r74.2<0;1,0>:f    r74.3<0;1,0>:f
(W)     add (1|M0)               r7.0<1>:f     r64.4<0;1,0>:f    r64.5<0;1,0>:f   {F@5}
(W)     add (1|M0)               r8.0<1>:f     r64.6<0;1,0>:f    r64.7<0;1,0>:f  
(W)     add (1|M0)               r11.0<1>:f    r75.0<0;1,0>:f    r75.1<0;1,0>:f   {Compacted,F@6}
(W)     add (1|M0)               r12.0<1>:f    r75.2<0;1,0>:f    r75.3<0;1,0>:f  
(W)     add (1|M0)               r14.0<1>:f    r65.4<0;1,0>:f    r65.5<0;1,0>:f   {F@7}
(W)     add (1|M0)               r38.0<1>:f    r65.6<0;1,0>:f    r65.7<0;1,0>:f
(W)     add (1|M0)               r6.6<1>:f     r36.0<0;1,0>:f    r3.0<0;1,0>:f    {Compacted,F@7}
(W)     add (1|M0)               r9.0<1>:f     r7.0<0;1,0>:f     r8.0<0;1,0>:f    {Compacted,F@6}
(W)     add (1|M0)               r13.0<1>:f    r11.0<0;1,0>:f    r12.0<0;1,0>:f   {Compacted,F@5}
(W)     add (1|M0)               r16.0<1>:f    r14.0<0;1,0>:f    r38.0<0;1,0>:f   {Compacted,F@4}
(W)     add (1|M0)               r10.0<1>:f    r6.6<0;1,0>:f     r9.0<0;1,0>:f    {Compacted,F@3}
(W)     add (1|M0)               r17.0<1>:f    r13.0<0;1,0>:f    r16.0<0;1,0>:f   {Compacted,F@2}
(W)     shl (1|M0)               r19.0<1>:d    r47.8<0;1,0>:ub   2:w              
(W)     add (1|M0)               r18.0<1>:f    r10.0<0;1,0>:f    r17.0<0;1,0>:f   {Compacted,F@1}
(W)     send.slm (1|M0)          null     r19     r18:1   0x0            0x02008504           {A@1,$7} // wr:1+1, rd:0; store.slm.d32x1t.a32
L1400:
        join (16|M0)                         L3616                                
L1416:
(W)     send.slm (1|M0)          r2       r47     null:0  0x0            0x0210001F           {$8} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted}
(W)     mov (2|M0)               r3.10<1>:ub   r47.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$8.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$9} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        mov (16|M0)              r62.0<1>:d    r1.0<1;1,0>:uw                  
        cmp (16|M0)   (gt)f0.1   null<1>:d     r6.4<0;1,0>:ud    r62.0<1;1,0>:ud  {I@1}
(~f0.1) goto (16|M0)                         L3616                  L3616                
L1552:
(W)     mov (1|M0)               r2.0<1>:ud    0x0:uw                             
(W)     add (1|M0)               r17.0<1>:d    r49.0<0;1,0>:d    r48.0<0;1,0>:d   {Compacted,$4.dst}
        sync.nop                             null                             {Compacted,$9.src}
(W)     send.slm (1|M0)          r3       r2      null:0  0x0            0x0210C500           {A@2,$10} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     mul (1|M0)               acc0.0<1>:d   r17.0<0;1,0>:d    r6.6<0;1,0>:uw   {Compacted,I@1}
(W)     mov (1|M0)               r14.0<1>:f    r6.4<0;1,0>:ud                   {Compacted}
(W)     mach (1|M0)              r20.0<1>:d    r17.0<0;1,0>:d    r6.3<0;1,0>:d    {Compacted}
        sync.nop                             null                             {Compacted,F@1}
(W)     math.inv (1|M0)          r15.0<1>:f    r14.0<0;1,0>:f                   {$11}
(W)     add (1|M0)               r6.6<1>:f     r3.0<0;1,0>:f     0.0:f               {Compacted,$10.dst}
(W)     add3 (1|M0)              r21.0<1>:d    r20.0<0;0>:d      r48.1<0;0>:d      -r6.2<0>:d       {I@1}
(W)     add (1|M0)               r7.0<1>:f     r6.6<0;1,0>:f     r3.1<0;1,0>:f    {F@1}
(W)     mul (1|M0)               acc0.0<1>:d   r21.0<0;1,0>:d    r6.8<0;1,0>:uw   {Compacted,I@1}
(W)     add (1|M0)               r8.0<1>:f     r7.0<0;1,0>:f     r3.2<0;1,0>:f    {Compacted,F@1}
(W)     mach (1|M0)              r64.0<1>:d    r21.0<0;1,0>:d    r6.4<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r9.0<1>:f     r8.0<0;1,0>:f     r3.3<0;1,0>:f    {Compacted,F@1}
(W)     mul (1|M0)               acc0.0<1>:d   r48.0<0;1,0>:d    r6.4<0;1,0>:uw   {Compacted}
(W)     add (1|M0)               r10.0<1>:f    r9.0<0;1,0>:f     r3.4<0;1,0>:f    {Compacted,F@1}
(W)     mov (1|M0)               r18.0<1>:f    r6.5<0;1,0>:ud                   {Compacted,$7.src}
(W)     add (1|M0)               r11.0<1>:f    r10.0<0;1,0>:f    r3.5<0;1,0>:f    {Compacted,F@2}
(W)     mach (1|M0)              r22.0<1>:d    r48.0<0;1,0>:d    r6.2<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r12.0<1>:f    r11.0<0;1,0>:f    r3.6<0;1,0>:f    {Compacted,F@1}
(W)     math.log (1|M0)          r49.7<1>:f    r49.3<0;1,0>:f                   {$12}
(W)     add (1|M0)               r40.0<1>:f    r12.0<0;1,0>:f    r3.7<0;1,0>:f    {Compacted,F@1}
(W)     math.inv (1|M0)          r49.5<1>:f    r18.0<0;1,0>:f                   {$13}
        sync.allwr                           ($11,$12,$13)                
(W)     mad (1|M0)               r16.0<1>:f    r49.2<0;0>:f      r15.0<0;0>:f      r40.0<0>:f       {Compacted,F@1}
(W)     add (1|M0)               r23.0<1>:d    r22.0<0;1,0>:d    r48.1<0;1,0>:d   {Compacted,I@1}
        sync.nop                             null                             {Compacted,F@1}
(W)     math.rsqt (1|M0)         r49.4<1>:f    r16.0<0;1,0>:f                   {$14}
        mov (16|M0)              r66.0<1>:f    r62.0<1;1,0>:f                   {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r23.0<0;1,0>:d    r6.8<0;1,0>:uw   {Compacted,I@1}
(W)     shr (1|M0)               r48.3<1>:ud   r6.5<0;1,0>:ud    1:w              
(W)     mov (1|M0)               r54.2<1>:f    r5.2<0;1,0>:f                   
(W)     mov (1|M0)               r54.3<1>:f    r5.3<0;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r54.4<1>:f    r48.4<0;1,0>:f                  
(W)     mov (1|M0)               r54.5<1>:f    r48.5<0;1,0>:f                  
(W)     mov (1|M0)               r54.6<1>:d    r5.4<0;1,0>:d                   
(W)     mov (1|M0)               r54.7<1>:d    r5.5<0;1,0>:d                   
(W)     mov (1|M0)               r55.1<1>:d    r5.6<0;1,0>:d                   
(W)     mov (1|M0)               r55.2<1>:d    r5.7<0;1,0>:d                   
(W)     mov (1|M0)               r55.3<1>:d    r4.6<0;1,0>:d                   
(W)     mov (1|M0)               r55.4<1>:d    r4.7<0;1,0>:d                   
(W)     mov (1|M0)               r49.6<1>:f    r17.0<0;1,0>:ud                  {Compacted}
(W)     mach (1|M0)              r65.0<1>:d    r23.0<0;1,0>:d    r6.4<0;1,0>:d    {Compacted}
L2064:
(~f0.0) goto (16|M0)                         L2112                  L2112                
L2080:
        mov (16|M0)              r68.0<1>:ud   0x0:ud                              {$15.dst}
        goto (16|M0)                         L2112                  L2296                
L2112:
        join (16|M0)                         L2296                                
L2128:
        add (16|M0)              r8.0<1>:d     r54.0<0;1,0>:d    r66.0<1;1,0>:d   {Compacted,F@6}
        shl (16|M0)              r10.0<1>:d    r8.0<1;1,0>:d     2:w               {Compacted,I@1}
        addc (8|M0)              r12.0<1>:ud   r10.0<1;1,0>:ud   r54.2<0;1,0>:ud  {AccWrEn,Compacted,A@1}
        shr (16|M0)              r8.0<1>:ud    r8.0<1;1,0>:ud    30:w              
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r13.0<1>:ud   r11.0<1;1,0>:ud   r54.2<0;1,0>:ud  {AccWrEn}
        sync.allrd                           ($1,$14)                
        add3 (8|M0)              r15.1<2>:ud   r14.0<1;0>:ud     r8.0<1;0>:ud      r54.3<0>:ud      {A@2}
        mov (8|M8)               r19.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$0.src}
        mov (8|M0)               r15.0<2>:d    r12.0<1;1,0>:d                  
        add3 (8|M8)              r17.1<2>:ud   r19.0<1;0>:ud     r9.0<1;0>:ud      r54.3<0>:ud      {I@2}
        mov (8|M8)               r17.0<2>:d    r13.0<1;1,0>:d                   {F@1}
        send.ugm (16|M0)         r68      r15     null:0  0x0            0x08200580           {A@1,$15} // wr:4+0, rd:2; load.ugm.d32.a64
L2296:
        join (16|M0)                         L3616                                
L2312:
        shl (16|M0)              r9.0<1>:d     r66.0<1;1,0>:d    2:w               {Compacted}
        addc (8|M0)              r14.0<1>:ud   r9.0<1;1,0>:ud    r54.4<0;1,0>:ud  {AccWrEn,Compacted,I@1}
        shr (16|M0)              r12.0<1>:ud   r66.0<1;1,0>:ud   30:w              
        sync.nop                             null                             {Compacted,$1.src}
        mov (8|M0)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$15.src}
        addc (8|M8)              r15.0<1>:ud   r10.0<1;1,0>:ud   r54.4<0;1,0>:ud  {AccWrEn}
        sync.nop                             null                             {Compacted,$0.src}
        add3 (8|M0)              r19.1<2>:ud   r18.0<1;0>:ud     r12.0<1;0>:ud     r54.5<0>:ud      {I@2}
        mov (8|M8)               r23.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r19.0<2>:d    r14.0<1;1,0>:d                  
        add3 (8|M8)              r21.1<2>:ud   r23.0<1;0>:ud     r13.0<1;0>:ud     r54.5<0>:ud      {I@2}
        mov (8|M8)               r21.0<2>:d    r15.0<1;1,0>:d                  
        cmp (16|M0)   (eq)f1.1   null<1>:d     r66.0<1;1,0>:d    r62.0<1;1,0>:d  
        send.ugm (16|M0)         r24      r19     null:0  0x0            0x08200580           {A@2,$2} // wr:4+0, rd:2; load.ugm.d32.a64
        cmp (16|M0)   (lt)f1.0   null<1>:d     r66.0<1;1,0>:ud   r6.5<0;1,0>:ud  
(f1.1)  sel (16|M0)              acc0.0<1>:f   r58.0<1;1,0>:f    r60.0<1;1,0>:f   {Compacted}
        mul (16|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f   r49.4<0;1,0>:f   {Compacted,$14.dst}
        mul (16|M0)              r70.0<1>:f    acc0.0<1;1,0>:f   r24.0<1;1,0>:f   {Compacted,$2.dst}
(~f1.0) goto (16|M0)                         L3040                  L3040                
L2544:
        cmp (16|M0)   (lt)f1.1   null<1>:d     r66.0<1;1,0>:ud   r48.3<0;1,0>:ud  {F@3}
        add (16|M0)              r2.0<1>:d     r66.0<1;1,0>:d    -r48.3<0;1,0>:d  {Compacted}
        add (16|M0)              r7.0<1>:d     r66.0<1;1,0>:d    r48.3<0;1,0>:d   {Compacted}
(f1.1)  sel (16|M0)              r9.0<1>:d     r7.0<1;1,0>:d     r2.0<1;1,0>:d    {Compacted,I@1}
        shl (16|M0)              r11.0<1>:d    r9.0<1;1,0>:d     2:w               {Compacted,I@1}
        addc (8|M0)              r13.0<1>:ud   r55.0<0;1,0>:ud   r11.0<1;1,0>:ud  {AccWrEn,Compacted,A@1}
        shr (16|M0)              r16.0<1>:ud   r9.0<1;1,0>:ud    30:w              
        mov (8|M0)               r15.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r14.0<1>:ud   r55.0<0;1,0>:ud   r12.0<1;1,0>:ud  {AccWrEn}
        add3 (8|M0)              r21.0<1>:ud   r15.0<1;0>:ud     r54.1<0;0>:ud     r16.0<1>:ud      {I@2}
        mov (8|M8)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r19.0<1>:ud   r11.0<1;1,0>:ud   r54.4<0;1,0>:ud  {AccWrEn,Compacted}
        add3 (8|M8)              r22.0<1>:ud   r18.0<1;0>:ud     r54.1<0;0>:ud     r17.0<1>:ud      {I@2}
        mov (8|M0)               r23.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r20.0<1>:ud   r12.0<1;1,0>:ud   r54.4<0;1,0>:ud  {AccWrEn}
        mov (8|M0)               r24.1<2>:ud   r21.0<1;1,0>:ud                 
        sync.nop                             null                             {Compacted,$15.src}
        mov (8|M8)               r26.1<2>:ud   r22.0<1;1,0>:ud                  {I@4}
        mov (8|M0)               r24.0<2>:d    r13.0<1;1,0>:d                  
        mov (8|M8)               r30.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M8)               r26.0<2>:d    r14.0<1;1,0>:d                  
        add3 (8|M0)              r33.1<2>:ud   r23.0<1;0>:ud     r16.0<1;0>:ud     r54.5<0>:ud      {I@7}
        send.ugm (16|M0)         r31      r24     null:0  0x0            0x08200580           {A@2,$3} // wr:4+0, rd:2; load.ugm.d32.a64
        add3 (8|M8)              r35.1<2>:ud   r30.0<1;0>:ud     r17.0<1;0>:ud     r54.5<0>:ud     
        mov (8|M0)               r33.0<2>:d    r19.0<1;1,0>:d                  
        mov (8|M8)               r35.0<2>:d    r20.0<1;1,0>:d                  
(f1.1)  sel (16|M0)              r39.0<1>:d    r66.0<1;1,0>:d    r2.0<1;1,0>:d    {Compacted}
        send.ugm (16|M0)         r37      r33     null:0  0x0            0x08200580           {A@2,$4} // wr:4+0, rd:2; load.ugm.d32.a64
        mov (16|M0)              r41.0<1>:f    r39.0<1;1,0>:ud                  {Compacted,I@1}
        mul (16|M0)              acc0.0<1>:f   r41.0<1;1,0>:f    -2.0:f               {Compacted,F@1}
        mul (16|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f   r49.5<0;1,0>:f   {Compacted}
        mul (16|M0)              r41.0<1>:f    acc0.0<1;1,0>:f   r49.7<0;1,0>:f   {Compacted}
        math.exp (16|M0)         r43.0<1>:f    r41.0<1;1,0>:f                   {@1,$5}
        mul (16|M0)              r45.0<1>:f    r43.0<1;1,0>:f    r49.6<0;1,0>:f   {Compacted,$5.dst}
        math.sin (16|M0)         r52.0<1>:f    r45.0<1;1,0>:f                   {@1,$6}
        math.cos (16|M0)         r56.0<1>:f    r45.0<1;1,0>:f                   {$7}
        mul (16|M0)              acc0.0<1>:f   r31.0<1;1,0>:f    r49.4<0;1,0>:f   {Compacted,$3.dst}
        mul (16|M0)              r50.0<1>:f    acc0.0<1;1,0>:f   r37.0<1;1,0>:f   {Compacted,$4.dst}
(f1.1)  mov (16|M0)              r50.0<1>:f    -r50.0<1;1,0>:f                  {Compacted,F@1}
        sync.nop                             null                             {Compacted,$6.dst}
        mul (16|M0)              acc0.0<1>:f   r50.0<1;1,0>:f    r52.0<1;1,0>:f   {Compacted,F@1}
        mad (16|M0)              r70.0<1>:f    acc0.0<1;0>:f     r56.0<1;0>:f      r70.0<1>:f       {$7.dst}
L3040:
        join (16|M0)                         L3616                                
L3056:
(f0.0)  goto (16|M0)                         L3368                  L3368                
L3072:
        add (16|M0)              r2.0<1>:d     r64.0<0;1,0>:d    r66.0<1;1,0>:d   {Compacted}
        shl (16|M0)              r7.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@1}
        addc (8|M0)              r14.0<1>:ud   r7.0<1;1,0>:ud    r54.6<0;1,0>:ud  {AccWrEn,Compacted,A@1}
        shr (16|M0)              r12.0<1>:ud   r2.0<1;1,0>:ud    30:w              
        mov (8|M0)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r15.0<1>:ud   r8.0<1;1,0>:ud    r54.6<0;1,0>:ud  {AccWrEn}
        add3 (8|M0)              r19.1<2>:ud   r18.0<1;0>:ud     r12.0<1;0>:ud     r54.7<0>:ud      {I@2}
        mov (8|M8)               r23.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r24.0<1>:ud   r7.0<1;1,0>:ud    r55.1<0;1,0>:ud  {AccWrEn,Compacted}
        mov (8|M0)               r19.0<2>:d    r14.0<1;1,0>:d                  
        mov (8|M0)               r26.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r25.0<1>:ud   r8.0<1;1,0>:ud    r55.1<0;1,0>:ud  {AccWrEn}
        add3 (8|M8)              r21.1<2>:ud   r23.0<1;0>:ud     r13.0<1;0>:ud     r54.7<0>:ud      {I@5}
        mov (8|M8)               r31.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$15.src}
        add3 (8|M0)              r27.1<2>:ud   r26.0<1;0>:ud     r12.0<1;0>:ud     r55.2<0>:ud      {I@4}
        mov (8|M8)               r21.0<2>:d    r15.0<1;1,0>:d                  
        add3 (8|M8)              r29.1<2>:ud   r31.0<1;0>:ud     r13.0<1;0>:ud     r55.2<0>:ud      {I@3}
        mov (8|M0)               r27.0<2>:d    r24.0<1;1,0>:d                  
        mov (8|M8)               r29.0<2>:d    r25.0<1;1,0>:d                  
        send.ugm (16|M0)         null     r19     r70:2   0x0            0x08000584           {A@4,$0} // wr:4+2, rd:0; store.ugm.d32.a64
        send.ugm (16|M0)         null     r27     r68:2   0x0            0x08000584           {A@1,$15} // wr:4+2, rd:0; store.ugm.d32.a64
        goto (16|M0)                         L3368                  L3536                
L3368:
        join (16|M0)                         L3536                                
L3384:
        add (16|M0)              r8.0<1>:d     r65.0<0;1,0>:d    r66.0<1;1,0>:d   {Compacted}
        shl (16|M0)              r10.0<1>:d    r8.0<1;1,0>:d     2:w               {Compacted,I@1}
        addc (8|M0)              r12.0<1>:ud   r10.0<1;1,0>:ud   r55.3<0;1,0>:ud  {AccWrEn,Compacted,I@1}
        shr (16|M0)              r8.0<1>:ud    r8.0<1;1,0>:ud    30:w              
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r13.0<1>:ud   r11.0<1;1,0>:ud   r55.3<0;1,0>:ud  {AccWrEn}
        add3 (8|M0)              r15.1<2>:ud   r14.0<1;0>:ud     r8.0<1;0>:ud      r55.4<0>:ud      {I@2}
        mov (8|M8)               r19.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$0.src}
        mov (8|M0)               r15.0<2>:d    r12.0<1;1,0>:d                  
        add3 (8|M8)              r17.1<2>:ud   r19.0<1;0>:ud     r9.0<1;0>:ud      r55.4<0>:ud      {I@2}
        mov (8|M8)               r17.0<2>:d    r13.0<1;1,0>:d                  
        send.ugm (16|M0)         null     r15     r70:2   0x0            0x08000584           {A@1,$1} // wr:4+2, rd:0; store.ugm.d32.a64
L3536:
        join (16|M0)                         L3616                                
L3552:
        add (16|M0)              r72.0<1>:d    r66.0<1;1,0>:d    128:w               {Compacted}
        cmp (16|M0)   (lt)f0.1   null<1>:d     r72.0<1;1,0>:ud   r6.4<0;1,0>:ud   {I@1}
(~f0.1) goto (16|M0)                         L3616                  L3616                
L3592:
        mov (16|M0)              r66.0<1>:f    r72.0<1;1,0>:f                   {Compacted}
(W)     jmpi                                 L2064                                
L3616:
        join (16|M0)                         L3632                                
L3632:
(W)     mov (8|M0)               r127.0<1>:f   r47.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L3656:
(W)     mov (16|M0)              null<1>:ud    0x6A113F3D:ud                             
(W)     mov (16|M0)              null<1>:ud    0x886D28FC:ud                             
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
