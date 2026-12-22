// moe_sum, subgroup 16: ocloc compile of the shipped .cl with intel_reqd_sub_group_size(16), disassembled. Not hand-edited.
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
(W)     mov (8|M0)               r2.0<1>:ud    r0.0<1;1,0>:ud                   {$0.dst}
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$1.dst}
(W)     shl (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     7:w               {Compacted,A@1}
        add3 (16|M0)             r7.0<1>:d     r3.0<0;0>:d       r1.0<1;0>:uw      r4.0<0>:d        {I@1}
        sync.nop                             null                             {Compacted,$2.dst}
        cmp (16|M0)   (lt)f0.0   null<1>:d     r7.0<1;1,0>:ud    r5.6<0;1,0>:ud   {I@1}
(~f0.0) goto (16|M0)                         L1704                  L1704                
L368:
(W)     mov (1|M0)               a0.0<1>:ud    r6.1<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r16.0<1>:ud   r2.6<0;1,0>:d     6:w              
(W)     mul (1|M0)               acc0.0<1>:d   r2.6<0;1,0>:d     r5.12<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r9.0<1>:d     r2.6<0;1,0>:d     r5.6<0;1,0>:d    {Compacted}
(W)     send.ugm (1|M0)          r17      r16     null:0  a0.0        0x22108500           {ExBSO,A@3,$3} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
        add (16|M0)              r10.0<1>:d    r9.0<0;1,0>:d     r7.0<1;1,0>:d    {Compacted,I@1}
(W)     mov (1|M0)               a0.0<1>:ud    r6.0<0;1,0>:d                    {A@1}
        shl (16|M0)              r12.0<1>:d    r10.0<1;1,0>:d    2:w               {Compacted,I@2}
(W)     mov (1|M0)               r3.3<1>:f     0xBF317200:f                              
        sync.nop                             null                             {Compacted,I@1}
        send.ugm (16|M0)         r14      r12     null:0  a0.0        0x24200500           {ExBSO,$4} // wr:2+0, rd:2; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               r3.5<1>:f     0xB5BFBE8E:f                              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.6<0;1,0>:ud    r5.14<0;1,0>:uw 
(W)     mach (1|M0)              r25.0<1>:ud   r2.6<0;1,0>:ud    r5.7<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r9.3<1>:f     0x4F800000:f                               {Compacted}
(W)     mov (1|M0)               r24.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r24.0<0;1,0>:ud   r5.12<0;1,0>:uw  {I@1}
(W)     mach (1|M0)              r27.0<1>:ud   r24.0<0;1,0>:ud   r5.6<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r26.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r5.6<0;1,0>:ud    r25.0<0;1,0>:uw 
(W)     mach (1|M0)              r28.0<1>:d    r5.6<0;1,0>:ud    r25.0<0;1,0>:d  
        addc (8|M0)              r29.0<1>:ud   r26.0<0;1,0>:ud   r7.0<1;1,0>:ud   {AccWrEn,Compacted,I@3}
(W)     add (1|M0)               r5.5<1>:d     r27.0<0;1,0>:d    r28.0<0;1,0>:d   {Compacted,I@2}
        add (8|M0)               r34.0<1>:ud   acc0.0<1;1,0>:ud  r5.5<0;1,0>:ud   {I@1}
        addc (8|M8)              r30.0<1>:ud   r26.0<0;1,0>:ud   r8.0<1;1,0>:ud   {AccWrEn}
        add (8|M8)               r35.0<1>:ud   acc0.0<1;1,0>:ud  r5.5<0;1,0>:ud  
        shl (16|M0)              r31.0<1>:d    r29.0<1;1,0>:d    2:w               {Compacted,I@2}
        shl (16|M0)              r34.0<1>:d    r34.0<1;1,0>:d    2:w               {Compacted,I@2}
        shr (16|M0)              r29.0<1>:ud   r29.0<1;1,0>:ud   30:w              
        addc (8|M0)              r36.0<1>:ud   r31.0<1;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@3}
        or (16|M0)               r34.0<1>:d    r34.0<1;1,0>:d    r29.0<1;1,0>:d   {Compacted,I@2}
        add3 (8|M0)              r38.0<1>:ud   acc0.0<1;0>:ud    r34.0<1;0>:ud     r5.1<0>:ud       {I@1}
        addc (8|M8)              r37.0<1>:ud   r32.0<1;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn}
        add3 (8|M8)              r39.0<1>:ud   acc0.0<1;0>:ud    r35.0<1;0>:ud     r5.1<0>:ud      
(W)     mul (1|M0)               r3.1<1>:f     r17.0<0;1,0>:f    -1.442695e+00:f               {$3.dst}
(W)     cmp (1|M0)    (gt)f1.1   null<1>:f     r17.0<0;1,0>:f    105.0:f              
(W)     rndz (1|M0)              r49.0<1>:f    r3.1<0;1,0>:f                    {Compacted,F@2}
(W)     cmp (1|M0)    (lt)f1.0   null<1>:f     r17.0<0;1,0>:f    -105.0:f              
(W)     mad (1|M0)               r3.2<1>:f     -r17.0<0;0>:f     r3.3<0;0>:f       r49.0<0>:f       {F@2}
(W)     math.exp (1|M0)          r48.0<1>:f    r49.0<0;1,0>:f                   {$5}
(W)     mad (1|M0)               r3.4<1>:f     r3.2<0;0>:f       r3.5<0;0>:f       r49.0<0>:f       {F@1}
(W)     mul (1|M0)               r49.1<1>:f    r3.4<0;1,0>:f     1.442695e+00:f               {F@1}
(W)     math.exp (1|M0)          r48.1<1>:f    r49.1<0;1,0>:f                   {@1,$6}
        sync.nop                             null                             {Compacted,$6.dst}
(W)     mul (1|M0)               r3.6<1>:f     r48.0<0;1,0>:f    r48.1<0;1,0>:f   {$5.dst}
(W)     add (1|M0)               r3.7<1>:f     r3.6<0;1,0>:f     1.0:f               {F@1}
(W&~f1.1) sel (1|M0)             r4.3<1>:f     r3.7<0;1,0>:f     1.0:f               {F@1}
(W&~f1.0) sel (1|M0)             r4.4<1>:f     r4.3<0;1,0>:f     inf:f               {F@1}
(W)     and (1|M0)    (eq)f0.1   r4.5<1>:d     r4.4<0;1,0>:d     2139095040:d               {F@1}
(W)     and (1|M0)               r5.4<1>:d     r4.4<0;1,0>:d     8388607:d              
(W)     cmp (16|M0)   (eq)f1.1   null<1>:d     r5.4<0;1,0>:d     0:w               {I@1}
(W)     cmp (1|M0)    (ge)f0.0   null<1>:ud    r4.5<0;1,0>:ud    0x64000000:ud             
(W&f0.1) sel (1|M0)              r4.6<1>:f     r9.3<0;1,0>:f     1.0:f              
(W&~f1.1) cmp (16|M0) (eq)f1.1   null<1>:d     r4.5<0;1,0>:d     0:w              
(W&~f0.0) sel (1|M0)             r4.7<1>:f     r4.6<0;1,0>:f     0x2F800000:f               {F@1}
(W)     cmp (16|M0)   (eq)f0.0   null<1>:d     r5.7<0;1,0>:d     0:w               {Compacted,F@1}
(W)     mul (1|M0)               r5.2<1>:f     r4.4<0;1,0>:f     r4.7<0;1,0>:f   
(W)     not (1|M0)               f1.0<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
        sync.nop                             null                             {Compacted,F@1}
(W)     math.inv (1|M0)          r5.3<1>:f     r5.2<0;1,0>:f                    {$7}
        sync.nop                             null                             {Compacted,$4.dst}
(f1.0)  cmp (16|M0)   (eq)f1.0   null<1>:f     r14.0<1;1,0>:f    r4.4<0;1,0>:f    {I@1}
        mul (16|M0)              acc0.0<1>:f   r5.3<0;1,0>:f     r14.0<1;1,0>:f   {Compacted,$7.dst}
        mul (16|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f   r4.7<0;1,0>:f    {Compacted}
(~f1.0) sel (16|M0)              r22.0<1>:f    acc0.0<1;1,0>:f   1.0:f              
(f0.0)  goto (16|M0)                         L1648                  L1648                
L1248:
(W)     shl (1|M0)               r6.4<1>:d     r2.6<0;1,0>:d     1:w              
(W)     shl (1|M0)               r6.6<1>:d     r5.6<0;1,0>:d     2:w              
(W)     add (1|M0)               r6.5<1>:d     r6.4<0;1,0>:d     1:w               {I@2}
(W)     shr (1|M0)               r9.1<1>:ud    r5.6<0;1,0>:ud    30:w              
(W)     mul (1|M0)               acc0.0<1>:d   r6.5<0;1,0>:d     r5.14<0;1,0>:uw  {A@1}
(W)     mov (1|M0)               r6.7<1>:d     0:w                              
(W)     mach (1|M0)              r33.0<1>:d    r6.5<0;1,0>:d     r5.7<0;1,0>:d   
L1360:
(W)     add (1|M0)               r9.2<1>:d     r33.0<0;1,0>:d    r6.7<0;1,0>:d    {I@1}
(W)     mov (1|M0)               a0.0<1>:ud    r6.2<0;1,0>:d                    {A@1}
        mov (8|M0)               r40.0<2>:d    r36.0<1;1,0>:d                  
        mov (8|M8)               r42.0<2>:d    r37.0<1;1,0>:d                  
(W)     shl (1|M0)               r44.0<1>:ud   r9.2<0;1,0>:d     2:w               {I@4}
        mov (8|M0)               r40.1<2>:d    r38.0<1;1,0>:d                  
        mov (8|M8)               r42.1<2>:d    r39.0<1;1,0>:d                  
(W)     send.ugm (1|M0)          r45      r44     null:0  a0.0        0x22108500           {ExBSO,A@3,$8} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
        send.ugm (16|M0)         r50      r40     null:0  0x0            0x08200580           {A@1,$9} // wr:4+0, rd:2; load.ugm.d32.a64
(W)     add (1|M0)               r6.7<1>:d     r6.7<0;1,0>:d     1:w              
        addc (8|M0)              r46.0<1>:ud   r36.0<1;1,0>:ud   r6.6<0;1,0>:ud   {AccWrEn,Compacted}
(W)     cmp (16|M0)   (lt)f0.1   null<1>:d     r6.7<0;1,0>:ud    r5.7<0;1,0>:ud   {I@2}
        add3 (8|M0)              r38.0<1>:ud   acc0.0<1;0>:ud    r38.0<1;0>:ud     r9.1<0>:ud      
        addc (8|M8)              r47.0<1>:ud   r37.0<1;1,0>:ud   r6.6<0;1,0>:ud   {AccWrEn}
        add3 (8|M8)              r39.0<1>:ud   acc0.0<1;0>:ud    r39.0<1;0>:ud     r9.1<0>:ud      
        sync.nop                             null                             {Compacted,$9.dst}
        mad (16|M0)              r22.0<1>:f    r22.0<1;0>:f      r50.0<1;0>:f      r45.0<0>:f       {Compacted,$8.dst}
(~f0.1) goto (16|M0)                         L1648                  L1648                
L1624:
        mov (16|M0)              r36.0<1>:f    r46.0<1;1,0>:f                   {Compacted,A@3}
(W)     jmpi                                 L1360                                
L1648:
        join (16|M0)                         L1704                                
L1664:
(W)     mov (1|M0)               a0.0<1>:ud    r6.3<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,F@2}
        send.ugm (16|M0)         null     r12     r22:2   a0.0        0x24000504           {ExBSO,$10} // wr:2+2, rd:0; store.ugm.d32.a32.bss[a0.0]
L1704:
        join (16|M0)                         L1720                                
L1720:
(W)     mov (8|M0)               r127.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L1744:
(W)     mov (16|M0)              null<1>:ud    0xAA2A3083:ud                             
(W)     mov (16|M0)              null<1>:ud    0xC5450943:ud                             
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
