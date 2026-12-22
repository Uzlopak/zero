// As ocloc compiled it with -cl-intel-256-GRF-per-thread (not hand-edited): the same instructions as shipped, with the scratch registers renumbered (r127 becomes r255).
L0:
(W)     mov (8|M0)               r255.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r255.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     and (1|M0)               r255.0<1>:uw  r0.4<0;1,0>:uw    0xFF:uw             
(W)     add (1|M0)               r255.2<1>:ud  r255.2<0;1,0>:ud  0x40:ud              {I@2}
(W)     add (1|M0)               r255.2<1>:ud  r255.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     mad (1|M0)               r255.2<1>:ud  r255.2<0;0>:ud    r255.0<0;0>:uw    0x60:uw              {I@1}
(W)     mov (8|M0)               r4.0<1>:ud    r1.0<1;1,0>:ud                  
(W)     send.dc0 (8|M0)          r1       r255    null:0  0x0            0x022843FD           {A@1,$0} // wr:1h+0, rd:2; oword aligned block read x4
(W)     add (1|M0)               r255.2<1>:ud  r255.2<0;1,0>:ud  0x40:uw              {$0.src}
(W)     send.dc0 (8|M0)          r3       r255    null:0  0x0            0x021842FD           {A@1,$1} // wr:1h+0, rd:1; oword aligned block read x2
        nop                    
        nop                    
(W)     mov (8|M0)               r255.0<1>:ud  0x0:ud                              {$1.src}
(W)     and (1|M0)               r255.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r255.2<1>:ud  r255.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r5       r255    null:0  0x0            0x022843FD           {A@1,$2} // wr:1h+0, rd:2; oword aligned block read x4
(W)     mov (8|M0)               r2.0<1>:ud    r0.0<1;1,0>:ud                   {$0.dst}
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     addc (1|M0)              r7.0<1>:ud    r6.0<0;1,0>:ud    0x4:ud              {AccWrEn,A@1}
        sync.nop                             null                             {Compacted,$1.dst}
(W)     mov (1|M0)               r3.0<1>:d     r2.6<0;1,0>:d                    {I@3}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r10.0<2>:f    r7.0<0;1,0>:f                    {Compacted,I@3}
(W)     add (1|M0)               r10.1<2>:ud   r8.0<0;1,0>:ud    r6.1<0;1,0>:ud   {I@1}
(W)     send.ugm (1|M0)          r9       r10     null:0  0x0            0x02108580           {A@1,$3} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     cmp (16|M0)   (lt)f1.0   null<1>:d     r3.0<0;1,0>:ud    r9.0<0;1,0>:ud   {$3.dst}
(~f1.0) goto (16|M0)                         L3840                  L3840                
L424:
(W)     mov (2|M0)               r12.0<1>:f    r6.0<1;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r3.1<1>:f     r2.1<0;1,0>:f                    {Compacted}
(W)     send.ugm (1|M0)          r11      r12     null:0  0x0            0x0210B580           {A@2,$4} // wr:1+0, rd:1; load.ugm.d32x4t.a64
(W)     cmp (16|M0)   (lt)f0.0   null<1>:d     r3.1<0;1,0>:ud    r6.2<0;1,0>:ud   {F@1}
(f0.0)  goto (16|M0)                         L568                  L568                
L488:
(W)     mul (1|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r6.6<0;1,0>:uw   {Compacted}
(W)     mov (2|M0)               r3.4<1>:f     r4.4<1;1,0>:f                   
(W)     mov (2|M0)               r3.6<1>:ud    r5.0<1;1,0>:ud                  
(W)     mach (1|M0)              r13.0<1>:d    r3.0<0;1,0>:d     r6.3<0;1,0>:d    {Compacted}
(W)     add3 (1|M0)              r3.2<1>:d     r13.0<0;0>:d      r3.1<0;0>:d       -r6.2<0>:d       {I@1}
        goto (16|M0)                         L568                  L664                
L568:
        join (16|M0)                         L664                                
L584:
(W)     mul (1|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r6.4<0;1,0>:uw   {Compacted}
(W)     mov (2|M0)               r3.4<1>:ud    r4.2<1;1,0>:ud                   {F@1}
(W)     mov (2|M0)               r3.6<1>:ud    r4.0<1;1,0>:ud                  
(W)     mach (1|M0)              r14.0<1>:d    r3.0<0;1,0>:d     r6.2<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r3.3<1>:d     r14.0<0;1,0>:d    r3.1<0;1,0>:d    {I@1}
(W)     shl (1|M0)               r3.2<1>:d     r3.3<0;1,0>:d     1:w               {I@1}
L664:
        join (16|M0)                         L3840                                
L680:
(W)     mul (1|M0)               acc0.0<1>:d   r3.2<0;1,0>:d     r6.8<0;1,0>:uw   {I@2}
        mov (16|M0)              r20.0<1>:d    r1.0<1;1,0>:uw                  
(W)     mach (1|M0)              r15.0<1>:d    r3.2<0;1,0>:d     r6.4<0;1,0>:d   
(W)     mov (8|M0)               r46.0<1>:w    0x76543210:v                              
        shl (16|M0)              r22.0<1>:d    r20.0<1;1,0>:d    2:w               {Compacted,I@3}
(W)     shl (1|M0)               r6.6<1>:d     r15.0<0;1,0>:d    2:w               {Compacted,I@3}
(W)     shr (1|M0)               r8.1<1>:ud    r15.0<0;1,0>:ud   30:w              
        shr (16|M0)              r20.0<1>:ud   r20.0<1;1,0>:ud   30:w              
(W)     add (8|M0)               r46.8<1>:w    r46.0<1;1,0>:w    8:w               {I@5}
(W)     addc (1|M0)              r16.0<1>:ud   r6.6<0;1,0>:ud    r3.6<0;1,0>:ud   {AccWrEn,I@4}
        cmp (16|M0)   (eq)f0.1   null<1>:w     r46.0<1;1,0>:w    0:w               {I@2}
(W)     mov (1|M0)               r18.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r24.0<1>:ud   r16.0<0;1,0>:ud   r22.0<1;1,0>:ud  {AccWrEn,Compacted,I@3}
(W)     add3 (1|M0)              r6.7<1>:ud    r18.0<0;0>:ud     r8.1<0;0>:ud      r3.7<0>:ud       {I@2}
        mov (8|M0)               r28.0<2>:d    r24.0<1;1,0>:d                   {I@2}
        add3 (8|M0)              r26.0<1>:ud   acc0.0<1;0>:ud    r6.7<0;0>:ud      r20.0<1>:ud      {I@2}
        addc (8|M8)              r25.0<1>:ud   r16.0<0;1,0>:ud   r23.0<1;1,0>:ud  {AccWrEn}
        mov (8|M0)               r28.1<2>:d    r26.0<1;1,0>:d                   {I@2}
        add3 (8|M8)              r27.0<1>:ud   acc0.0<1;0>:ud    r6.7<0;0>:ud      r21.0<1>:ud     
        addc (8|M0)              r32.0<1>:ud   r24.0<1;1,0>:ud   0x200:ud              {AccWrEn,Compacted}
        mov (8|M8)               r30.0<2>:d    r25.0<1;1,0>:d                   {I@4}
        mov (8|M8)               r30.1<2>:d    r27.0<1;1,0>:d                   {I@3}
        mov (8|M0)               r17.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r33.0<1>:ud   r25.0<1;1,0>:ud   0x200:ud              {AccWrEn}
        send.ugm (16|M0)         r34      r28     null:0  0x0            0x08200580           {A@3,$5} // wr:4+0, rd:2; load.ugm.d32.a64
        mov (8|M8)               r19.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M0)               r36.1<2>:ud   r17.0<1;1,0>:ud   r26.0<1;1,0>:ud  {Compacted,I@3}
        mov (8|M0)               r36.0<2>:d    r32.0<1;1,0>:d                  
        add (8|M8)               r38.1<2>:ud   r19.0<1;1,0>:ud   r27.0<1;1,0>:ud  {Compacted,I@3}
        mov (8|M8)               r38.0<2>:d    r33.0<1;1,0>:d                  
        send.ugm (16|M0)         r40      r36     null:0  0x0            0x08200580           {A@1,$6} // wr:4+0, rd:2; load.ugm.d32.a64
        mul (16|M0)              acc0.0<1>:f   r40.0<1;1,0>:f    r40.0<1;1,0>:f   {Compacted,$6.dst}
        mad (16|M0)              r42.0<1>:f    acc0.0<1;0>:f     r34.0<1;0>:f      r34.0<1>:f       {$5.dst}
(W)     mov (4|M0)               r125.0<1>:f   r42.0<1;1,0>:f                   {F@1}
(W)     mov (4|M0)               r14.4<1>:f    r42.4<1;1,0>:f                  
(W)     mov (4|M0)               r176.0<1>:f   r43.0<1;1,0>:f                  
(W)     mov (4|M0)               r15.4<1>:f    r43.4<1;1,0>:f                  
(~f0.1) goto (16|M0)                         L1480                  L1480                
L1208:
(W)     add (1|M0)               r7.1<1>:f     r125.0<0;1,0>:f   r125.1<0;1,0>:f  {F@4}
(W)     add (1|M0)               r7.2<1>:f     r125.2<0;1,0>:f   r125.3<0;1,0>:f 
(W)     add (1|M0)               r7.4<1>:f     r14.4<0;1,0>:f    r14.5<0;1,0>:f   {F@5}
(W)     add (1|M0)               r7.5<1>:f     r14.6<0;1,0>:f    r14.7<0;1,0>:f  
(W)     add (1|M0)               r8.2<1>:f     r176.0<0;1,0>:f   r176.1<0;1,0>:f  {F@6}
(W)     add (1|M0)               r8.3<1>:f     r176.2<0;1,0>:f   r176.3<0;1,0>:f 
(W)     add (1|M0)               r8.5<1>:f     r15.4<0;1,0>:f    r15.5<0;1,0>:f   {F@7}
(W)     add (1|M0)               r8.6<1>:f     r15.6<0;1,0>:f    r15.7<0;1,0>:f  
(W)     add (1|M0)               r7.3<1>:f     r7.1<0;1,0>:f     r7.2<0;1,0>:f    {F@7}
(W)     add (1|M0)               r7.6<1>:f     r7.4<0;1,0>:f     r7.5<0;1,0>:f    {F@6}
(W)     add (1|M0)               r8.4<1>:f     r8.2<0;1,0>:f     r8.3<0;1,0>:f    {F@5}
(W)     shl (1|M0)               r48.0<1>:d    r2.8<0;1,0>:ub    2:w              
(W)     add (1|M0)               r8.7<1>:f     r8.5<0;1,0>:f     r8.6<0;1,0>:f    {F@4}
(W)     add (1|M0)               r7.7<1>:f     r7.3<0;1,0>:f     r7.6<0;1,0>:f    {F@3}
(W)     add (1|M0)               r9.1<1>:f     r8.4<0;1,0>:f     r8.7<0;1,0>:f    {F@2}
(W)     add (1|M0)               r47.0<1>:f    r7.7<0;1,0>:f     r9.1<0;1,0>:f    {F@1}
(W)     send.slm (1|M0)          null     r48     r47:1   0x0            0x02008504           {A@1,$7} // wr:1+1, rd:0; store.slm.d32x1t.a32
L1480:
        join (16|M0)                         L3840                                
L1496:
(W)     send.slm (1|M0)          r49      r2      null:0  0x0            0x0210001F           {$8} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r50.2<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r50.10<1>:ub  r2.11<0;1,0>:ub                  {F@1}
(W)     mov (8|M0)               null<1>:ud    r49.0<1;1,0>:ud                  {$8.dst}
(W)     send.gtwy (1|M0)         null     r50     null:0  0x0            0x02000004           {A@2,$9} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        mov (16|M0)              r51.0<1>:d    r1.0<1;1,0>:uw                  
        cmp (16|M0)   (gt)f0.1   null<1>:d     r6.4<0;1,0>:ud    r51.0<1;1,0>:ud  {I@1}
(~f0.1) goto (16|M0)                         L3840                  L3840                
L1632:
(W)     mov (1|M0)               r54.0<1>:ud   0x0:uw                             
(W)     add (1|M0)               r11.4<1>:d    r11.0<0;1,0>:d    r3.0<0;1,0>:d    {Compacted,$4.dst}
(W)     mov (1|M0)               r10.4<1>:f    r6.4<0;1,0>:ud                  
(W)     mov (1|M0)               r11.5<1>:f    r6.5<0;1,0>:ud                  
(W)     math.log (1|M0)          r12.3<1>:f    r11.3<0;1,0>:f                   {$10}
        sync.nop                             null                             {Compacted,I@2}
(W)     send.slm (1|M0)          r53      r54     null:0  0x0            0x0210C500           {$11} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     mul (1|M0)               acc0.0<1>:d   r11.4<0;1,0>:d    r6.6<0;1,0>:uw   {I@1}
(W)     math.inv (1|M0)          r10.5<1>:f    r10.4<0;1,0>:f                   {@2,$12}
(W)     mach (1|M0)              r56.0<1>:d    r11.4<0;1,0>:d    r6.3<0;1,0>:d   
        sync.nop                             null                             {Compacted,F@1}
(W)     math.inv (1|M0)          r11.6<1>:f    r11.5<0;1,0>:f                   {$13}
(W)     add3 (1|M0)              r12.4<1>:d    r56.0<0;0>:d      r3.1<0;0>:d       -r6.2<0>:d       {I@1}
        mov (16|M0)              r59.0<1>:f    r51.0<1;1,0>:f                   {Compacted}
(W)     add (1|M0)               r9.3<1>:f     r53.0<0;1,0>:f    0.0:f               {Compacted,$11.dst}
(W)     shr (1|M0)               r9.2<1>:ud    r6.5<0;1,0>:ud    1:w              
        sync.nop                             null                             {Compacted,$10.dst}
(W)     mul (1|M0)               acc0.0<1>:d   r12.4<0;1,0>:d    r6.8<0;1,0>:uw   {I@2}
(W)     mov (1|M0)               r12.6<1>:d    r5.2<0;1,0>:d                   
(W)     mov (1|M0)               r12.7<1>:d    r5.3<0;1,0>:d                   
(W)     add (1|M0)               r9.4<1>:f     r9.3<0;1,0>:f     r53.1<0;1,0>:f   {F@1}
(W)     mach (1|M0)              r55.0<1>:d    r12.4<0;1,0>:d    r6.4<0;1,0>:d   
(W)     mul (1|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r6.4<0;1,0>:uw   {Compacted}
(W)     mov (1|M0)               r13.1<1>:d    r3.4<0;1,0>:d                   
(W)     mov (1|M0)               r13.2<1>:d    r3.5<0;1,0>:d                   
(W)     add (1|M0)               r9.5<1>:f     r9.4<0;1,0>:f     r53.2<0;1,0>:f   {F@1}
(W)     mach (1|M0)              r57.0<1>:d    r3.0<0;1,0>:d     r6.2<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               r13.3<1>:d    r5.4<0;1,0>:d                   
(W)     mov (1|M0)               r13.4<1>:d    r5.5<0;1,0>:d                   
(W)     mov (1|M0)               r13.5<1>:d    r5.6<0;1,0>:d                   
(W)     add (1|M0)               r9.6<1>:f     r9.5<0;1,0>:f     r53.3<0;1,0>:f   {F@1}
(W)     add (1|M0)               r12.5<1>:d    r57.0<0;1,0>:d    r3.1<0;1,0>:d    {I@4}
(W)     mov (1|M0)               r13.6<1>:d    r5.7<0;1,0>:d                   
(W)     mov (1|M0)               r13.7<1>:d    r4.6<0;1,0>:d                   
(W)     mov (1|M0)               r14.1<1>:d    r4.7<0;1,0>:d                   
(W)     add (1|M0)               r9.7<1>:f     r9.6<0;1,0>:f     r53.4<0;1,0>:f   {F@1}
(W)     mul (1|M0)               acc0.0<1>:d   r12.5<0;1,0>:d    r6.8<0;1,0>:uw   {I@4}
(W)     mov (1|M0)               r11.7<1>:f    r11.4<0;1,0>:ud                  {$13.dst}
(W)     mach (1|M0)              r58.0<1>:d    r12.5<0;1,0>:d    r6.4<0;1,0>:d   
(W)     add (1|M0)               r10.2<1>:f    r9.7<0;1,0>:f     r53.5<0;1,0>:f   {F@2}
        sync.nop                             null                             {Compacted,$12.dst}
(W)     add (1|M0)               r10.3<1>:f    r10.2<0;1,0>:f    r53.6<0;1,0>:f   {F@1}
(W)     add (1|M0)               r12.2<1>:f    r10.3<0;1,0>:f    r53.7<0;1,0>:f   {F@1}
(W)     mad (1|M0)               r10.6<1>:f    r11.2<0;0>:f      r10.5<0;0>:f      r12.2<0>:f       {F@1}
(W)     math.rsqt (1|M0)         r10.7<1>:f    r10.6<0;1,0>:f                   {@1,$14}
L2280:
(~f0.0) goto (16|M0)                         L2328                  L2328                
L2296:
        mov (16|M0)              r61.0<1>:ud   0x0:ud                              {$15.dst}
        goto (16|M0)                         L2328                  L2504                
L2328:
        join (16|M0)                         L2504                                
L2344:
        add (16|M0)              r64.0<1>:d    r15.0<0;1,0>:d    r59.0<1;1,0>:d   {Compacted}
        shl (16|M0)              r66.0<1>:d    r64.0<1;1,0>:d    2:w               {Compacted,I@1}
        shr (16|M0)              r64.0<1>:ud   r64.0<1;1,0>:ud   30:w              
        addc (8|M0)              r68.0<1>:ud   r66.0<1;1,0>:ud   r12.6<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        mov (8|M0)               r70.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r69.0<1>:ud   r67.0<1;1,0>:ud   r12.6<0;1,0>:ud  {AccWrEn}
        sync.nop                             null                             {Compacted,$15.src}
        add3 (8|M0)              r72.1<2>:ud   r70.0<1;0>:ud     r64.0<1;0>:ud     r12.7<0>:ud      {I@2}
        mov (8|M8)               r71.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r72.0<2>:d    r68.0<1;1,0>:d                  
        add3 (8|M8)              r74.1<2>:ud   r71.0<1;0>:ud     r65.0<1;0>:ud     r12.7<0>:ud      {I@2}
        mov (8|M8)               r74.0<2>:d    r69.0<1;1,0>:d                  
        send.ugm (16|M0)         r61      r72     null:0  0x0            0x08200580           {A@1,$15} // wr:4+0, rd:2; load.ugm.d32.a64
L2504:
        join (16|M0)                         L3840                                
L2520:
        shl (16|M0)              r80.0<1>:d    r59.0<1;1,0>:d    2:w               {Compacted}
        shr (16|M0)              r84.0<1>:ud   r59.0<1;1,0>:ud   30:w              
        cmp (16|M0)   (eq)f1.1   null<1>:d     r59.0<1;1,0>:d    r51.0<1;1,0>:d  
        addc (8|M0)              r82.0<1>:ud   r80.0<1;1,0>:ud   r13.1<0;1,0>:ud  {AccWrEn,Compacted,I@3}
        cmp (16|M0)   (lt)f1.0   null<1>:d     r59.0<1;1,0>:ud   r6.5<0;1,0>:ud  
        mov (8|M0)               r63.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r83.0<1>:ud   r81.0<1;1,0>:ud   r13.1<0;1,0>:ud  {AccWrEn}
(f1.1)  sel (16|M0)              acc2.0<1>:f   r34.0<1;1,0>:f    r40.0<1;1,0>:f   {Compacted}
        add3 (8|M0)              r86.1<2>:ud   r63.0<1;0>:ud     r84.0<1;0>:ud     r13.2<0>:ud      {I@2}
        mov (8|M8)               r90.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r86.0<2>:d    r82.0<1;1,0>:d                  
        sync.nop                             null                             {Compacted,$14.dst}
        mul (16|M0)              acc0.0<1>:f   acc2.0<1;1,0>:f   r10.7<0;1,0>:f   {Compacted,A@2}
        add3 (8|M8)              r88.1<2>:ud   r90.0<1;0>:ud     r85.0<1;0>:ud     r13.2<0>:ud     
        mov (8|M8)               r88.0<2>:d    r83.0<1;1,0>:d                  
        send.ugm (16|M0)         r91      r86     null:0  0x0            0x08200580           {A@1,$2} // wr:4+0, rd:2; load.ugm.d32.a64
        sync.allrd                           ($0,$1)                
        mul (16|M0)              r93.0<1>:f    acc0.0<1;1,0>:f   r91.0<1;1,0>:f   {Compacted,$2.dst}
(~f1.0) goto (16|M0)                         L3264                  L3264                
L2760:
        cmp (16|M0)   (lt)f1.1   null<1>:d     r59.0<1;1,0>:ud   r9.2<0;1,0>:ud   {F@3}
        add (16|M0)              r95.0<1>:d    r59.0<1;1,0>:d    -r9.2<0;1,0>:d   {Compacted}
        add (16|M0)              r99.0<1>:d    r59.0<1;1,0>:d    r9.2<0;1,0>:d    {Compacted}
(f1.1)  sel (16|M0)              r97.0<1>:d    r59.0<1;1,0>:d    r95.0<1;1,0>:d   {Compacted,I@2}
(f1.1)  sel (16|M0)              r101.0<1>:d   r99.0<1;1,0>:d    r95.0<1;1,0>:d   {Compacted,I@2}
        mov (16|M0)              r103.0<1>:f   r97.0<1;1,0>:ud                  {Compacted,I@2}
        shl (16|M0)              r109.0<1>:d   r101.0<1;1,0>:d   2:w               {Compacted,I@1}
        shr (16|M0)              r112.0<1>:ud  r101.0<1;1,0>:ud  30:w              
        mul (16|M0)              r103.0<1>:f   r103.0<1;1,0>:f   -2.0:f               {Compacted,F@1}
        addc (8|M0)              r114.0<1>:ud  r16.0<0;1,0>:ud   r109.0<1;1,0>:ud {AccWrEn,Compacted,I@2}
        mul (16|M0)              acc2.0<1>:f   r103.0<1;1,0>:f   r11.6<0;1,0>:f   {Compacted,F@1}
        mov (8|M0)               r111.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r115.0<1>:ud  r16.0<0;1,0>:ud   r110.0<1;1,0>:ud {AccWrEn}
        mul (16|M0)              r103.0<1>:f   acc2.0<1;1,0>:f   r12.3<0;1,0>:f   {Compacted}
        add3 (8|M0)              r177.0<1>:ud  r111.0<1;0>:ud    r6.7<0;0>:ud      r112.0<1>:ud     {I@2}
        mov (8|M8)               r118.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r123.0<1>:ud  r109.0<1;1,0>:ud  r13.1<0;1,0>:ud  {AccWrEn,Compacted}
        sync.nop                             null                             {Compacted,F@1}
        math.exp (16|M0)         r105.0<1>:f   r103.0<1;1,0>:f                  {$3}
        mov (8|M0)               r126.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M8)              r178.0<1>:ud  r118.0<1;0>:ud    r6.7<0;0>:ud      r113.0<1>:ud     {I@3}
        addc (8|M8)              r124.0<1>:ud  r110.0<1;1,0>:ud  r13.1<0;1,0>:ud  {AccWrEn}
        mov (8|M0)               r119.1<2>:ud  r177.0<1;1,0>:ud                
        mov (8|M0)               r119.0<2>:d   r114.0<1;1,0>:d                 
        add3 (8|M0)              r128.1<2>:ud  r126.0<1;0>:ud    r112.0<1;0>:ud    r13.2<0>:ud      {I@5}
        mov (8|M8)               r121.1<2>:ud  r178.0<1;1,0>:ud                 {I@5}
        mov (8|M8)               r127.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M8)               r121.0<2>:d   r115.0<1;1,0>:d                 
        mov (8|M0)               r128.0<2>:d   r123.0<1;1,0>:d                 
        mul (16|M0)              r107.0<1>:f   r105.0<1;1,0>:f   r11.7<0;1,0>:f   {Compacted,$3.dst}
        add3 (8|M8)              r130.1<2>:ud  r127.0<1;0>:ud    r113.0<1;0>:ud    r13.2<0>:ud      {I@3}
        send.ugm (16|M0)         r116     r119    null:0  0x0            0x08200580           {A@3,$4} // wr:4+0, rd:2; load.ugm.d32.a64
        mov (8|M8)               r130.0<2>:d   r124.0<1;1,0>:d                 
        sync.nop                             null                             {Compacted,F@1}
        math.sin (16|M0)         r138.0<1>:f   r107.0<1;1,0>:f                  {$5}
        send.ugm (16|M0)         r132     r128    null:0  0x0            0x08200580           {A@1,$6} // wr:4+0, rd:2; load.ugm.d32.a64
        math.cos (16|M0)         r136.0<1>:f   r107.0<1;1,0>:f                  {$8}
        mul (16|M0)              acc0.0<1>:f   r116.0<1;1,0>:f   r10.7<0;1,0>:f   {Compacted,$4.dst}
        mul (16|M0)              r134.0<1>:f   acc0.0<1;1,0>:f   r132.0<1;1,0>:f  {Compacted,$6.dst}
(f1.1)  mov (16|M0)              r134.0<1>:f   -r134.0<1;1,0>:f                 {Compacted,F@1}
        sync.nop                             null                             {Compacted,$5.dst}
        mul (16|M0)              acc0.0<1>:f   r134.0<1;1,0>:f   r138.0<1;1,0>:f  {Compacted,F@1}
        mad (16|M0)              r93.0<1>:f    acc0.0<1;0>:f     r136.0<1;0>:f     r93.0<1>:f       {$8.dst}
L3264:
        join (16|M0)                         L3840                                
L3280:
(f0.0)  goto (16|M0)                         L3592                  L3592                
L3296:
        add (16|M0)              r140.0<1>:d   r55.0<0;1,0>:d    r59.0<1;1,0>:d   {Compacted}
        shl (16|M0)              r142.0<1>:d   r140.0<1;1,0>:d   2:w               {Compacted,I@1}
        shr (16|M0)              r144.0<1>:ud  r140.0<1;1,0>:ud  30:w              
        addc (8|M0)              r146.0<1>:ud  r142.0<1;1,0>:ud  r13.3<0;1,0>:ud  {AccWrEn,Compacted,A@1}
        mov (8|M0)               r150.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r147.0<1>:ud  r143.0<1;1,0>:ud  r13.3<0;1,0>:ud  {AccWrEn}
        add3 (8|M0)              r152.1<2>:ud  r150.0<1;0>:ud    r144.0<1;0>:ud    r13.4<0>:ud      {I@2}
        mov (8|M8)               r151.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r148.0<1>:ud  r142.0<1;1,0>:ud  r13.5<0;1,0>:ud  {AccWrEn,Compacted}
        mov (8|M0)               r152.0<2>:d   r146.0<1;1,0>:d                 
        add3 (8|M8)              r154.1<2>:ud  r151.0<1;0>:ud    r145.0<1;0>:ud    r13.4<0>:ud      {I@3}
        mov (8|M0)               r158.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r149.0<1>:ud  r143.0<1;1,0>:ud  r13.5<0;1,0>:ud  {AccWrEn}
        mov (8|M8)               r154.0<2>:d   r147.0<1;1,0>:d                 
        sync.nop                             null                             {Compacted,$15.src}
        add3 (8|M0)              r160.1<2>:ud  r158.0<1;0>:ud    r144.0<1;0>:ud    r13.6<0>:ud      {I@3}
        mov (8|M8)               r159.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r160.0<2>:d   r148.0<1;1,0>:d                 
        send.ugm (16|M0)         null     r152    r93:2   0x0            0x08000584           {A@4,$0} // wr:4+2, rd:0; store.ugm.d32.a64
        add3 (8|M8)              r162.1<2>:ud  r159.0<1;0>:ud    r145.0<1;0>:ud    r13.6<0>:ud      {I@2}
        mov (8|M8)               r162.0<2>:d   r149.0<1;1,0>:d                 
        send.ugm (16|M0)         null     r160    r61:2   0x0            0x08000584           {A@1,$15} // wr:4+2, rd:0; store.ugm.d32.a64
        goto (16|M0)                         L3592                  L3760                
L3592:
        join (16|M0)                         L3760                                
L3608:
        add (16|M0)              r156.0<1>:d   r58.0<0;1,0>:d    r59.0<1;1,0>:d   {Compacted}
        shl (16|M0)              r164.0<1>:d   r156.0<1;1,0>:d   2:w               {Compacted,I@1}
        shr (16|M0)              r156.0<1>:ud  r156.0<1;1,0>:ud  30:w              
        addc (8|M0)              r166.0<1>:ud  r164.0<1;1,0>:ud  r13.7<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        mov (8|M0)               r170.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r167.0<1>:ud  r165.0<1;1,0>:ud  r13.7<0;1,0>:ud  {AccWrEn}
        add3 (8|M0)              r172.1<2>:ud  r170.0<1;0>:ud    r156.0<1;0>:ud    r14.1<0>:ud      {I@2}
        mov (8|M8)               r171.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r172.0<2>:d   r166.0<1;1,0>:d                 
        add3 (8|M8)              r174.1<2>:ud  r171.0<1;0>:ud    r157.0<1;0>:ud    r14.1<0>:ud      {I@2}
        mov (8|M8)               r174.0<2>:d   r167.0<1;1,0>:d                 
        send.ugm (16|M0)         null     r172    r93:2   0x0            0x08000584           {A@1,$1} // wr:4+2, rd:0; store.ugm.d32.a64
L3760:
        join (16|M0)                         L3840                                
L3776:
        add (16|M0)              r168.0<1>:d   r59.0<1;1,0>:d    128:w               {Compacted}
        cmp (16|M0)   (lt)f0.1   null<1>:d     r168.0<1;1,0>:ud  r6.4<0;1,0>:ud   {I@1}
(~f0.1) goto (16|M0)                         L3840                  L3840                
L3816:
        mov (16|M0)              r59.0<1>:f    r168.0<1;1,0>:f                  {Compacted}
(W)     jmpi                                 L2280                                
L3840:
        join (16|M0)                         L3856                                
L3856:
(W)     mov (8|M0)               r255.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
(W)     send.gtwy (1|M0)         null     r255    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L3880:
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
