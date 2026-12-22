// moe_sum, 256 GRF: ocloc compile of the shipped .cl with -cl-intel-256-GRF-per-thread, disassembled. Not hand-edited.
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
        sync.nop                             null                             {Compacted,$1.dst}
(W)     shl (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     7:w               {Compacted,A@1}
        add3 (8|M0)              r7.0<1>:d     r3.0<0;0>:d       r1.0<1;0>:uw      r4.0<0>:d        {I@1}
        sync.nop                             null                             {Compacted,$2.dst}
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r7.0<1;1,0>:ud    r5.6<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L1600                  L1600                
L368:
(W)     mov (1|M0)               a0.0<1>:ud    r6.1<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r12.0<1>:ud   r2.6<0;1,0>:d     6:w              
(W)     mul (1|M0)               acc0.0<1>:d   r2.6<0;1,0>:d     r5.12<0;1,0>:uw  {Compacted}
(W)     mov (1|M0)               r3.3<1>:f     0xBF317200:f                              
(W)     mov (1|M0)               r3.5<1>:f     0xB5BFBE8E:f                              
(W)     mach (1|M0)              r8.0<1>:d     r2.6<0;1,0>:d     r5.6<0;1,0>:d    {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.6<0;1,0>:ud    r5.14<0;1,0>:uw 
(W)     mov (1|M0)               r8.3<1>:f     0x4F800000:f                               {Compacted}
(W)     send.ugm (1|M0)          r13      r12     null:0  a0.0        0x22108500           {ExBSO,A@4,$3} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r6.0<0;1,0>:d                    {A@1}
        add (8|M0)               acc2.0<1>:d   r8.0<0;1,0>:d     r7.0<1;1,0>:d    {I@3}
(W)     mach (1|M0)              r17.0<1>:ud   r2.6<0;1,0>:ud    r5.7<0;1,0>:ud   {AccWrEn}
        shl (8|M0)               r10.0<1>:d    acc2.0<1;1,0>:d   2:w              
(W)     mov (1|M0)               r16.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        send.ugm (8|M0)          r11      r10     null:0  a0.0        0x22100500           {ExBSO,A@2,$4} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mul (1|M0)               acc0.0<1>:ud  r16.0<0;1,0>:ud   r5.12<0;1,0>:uw  {I@1}
(W)     mach (1|M0)              r19.0<1>:ud   r16.0<0;1,0>:ud   r5.6<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r18.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r5.6<0;1,0>:ud    r17.0<0;1,0>:uw 
(W)     mach (1|M0)              r20.0<1>:d    r5.6<0;1,0>:ud    r17.0<0;1,0>:d  
        addc (8|M0)              r21.0<1>:ud   r18.0<0;1,0>:ud   r7.0<1;1,0>:ud   {AccWrEn,Compacted,I@3}
(W)     add (1|M0)               r5.5<1>:d     r19.0<0;1,0>:d    r20.0<0;1,0>:d   {Compacted,I@2}
        shl (8|M0)               r23.0<1>:d    r21.0<1;1,0>:d    2:w               {Compacted,I@2}
        shr (8|M0)               r21.0<1>:ud   r21.0<1;1,0>:ud   30:w              
        add (8|M0)               r22.0<1>:ud   acc0.0<1;1,0>:ud  r5.5<0;1,0>:ud   {I@3}
        addc (8|M0)              r24.0<1>:ud   r23.0<1;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@3}
        shl (8|M0)               r22.0<1>:d    r22.0<1;1,0>:d    2:w               {Compacted,I@2}
        or (8|M0)                r22.0<1>:d    r22.0<1;1,0>:d    r21.0<1;1,0>:d   {Compacted,I@1}
        add3 (8|M0)              r26.0<1>:ud   acc0.0<1;0>:ud    r22.0<1;0>:ud     r5.1<0>:ud       {I@1}
(W)     mul (1|M0)               r3.1<1>:f     r13.0<0;1,0>:f    -1.442695e+00:f               {$3.dst}
(W)     cmp (1|M0)    (gt)f1.1   null<1>:f     r13.0<0;1,0>:f    105.0:f              
(W)     cmp (1|M0)    (lt)f1.0   null<1>:f     r13.0<0;1,0>:f    -105.0:f              
(W)     rndz (1|M0)              r36.0<1>:f    r3.1<0;1,0>:f                    {Compacted,F@3}
(W)     mad (1|M0)               r3.2<1>:f     -r13.0<0;0>:f     r3.3<0;0>:f       r36.0<0>:f       {F@1}
(W)     math.exp (1|M0)          r33.0<1>:f    r36.0<0;1,0>:f                   {$5}
(W)     mad (1|M0)               r3.4<1>:f     r3.2<0;0>:f       r3.5<0;0>:f       r36.0<0>:f       {F@1}
(W)     mul (1|M0)               r36.1<1>:f    r3.4<0;1,0>:f     1.442695e+00:f               {F@1}
(W)     math.exp (1|M0)          r33.1<1>:f    r36.1<0;1,0>:f                   {@1,$6}
        sync.nop                             null                             {Compacted,$6.dst}
(W)     mul (1|M0)               r3.6<1>:f     r33.0<0;1,0>:f    r33.1<0;1,0>:f   {$5.dst}
(W)     add (1|M0)               r3.7<1>:f     r3.6<0;1,0>:f     1.0:f               {F@1}
(W&~f1.1) sel (1|M0)             r4.3<1>:f     r3.7<0;1,0>:f     1.0:f               {F@1}
(W&~f1.0) sel (1|M0)             r4.4<1>:f     r4.3<0;1,0>:f     inf:f               {F@1}
(W)     and (1|M0)    (eq)f0.1   r4.5<1>:d     r4.4<0;1,0>:d     2139095040:d               {F@1}
(W)     and (1|M0)               r5.4<1>:d     r4.4<0;1,0>:d     8388607:d              
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r5.4<0;1,0>:d     0:w               {I@1}
(W)     cmp (1|M0)    (ge)f0.0   null<1>:ud    r4.5<0;1,0>:ud    0x64000000:ud             
(W&f0.1) sel (1|M0)              r4.6<1>:f     r8.3<0;1,0>:f     1.0:f              
(W&~f1.1) cmp (8|M0)  (eq)f1.1   null<1>:d     r4.5<0;1,0>:d     0:w              
(W&~f0.0) sel (1|M0)             r4.7<1>:f     r4.6<0;1,0>:f     0x2F800000:f               {F@1}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r5.7<0;1,0>:d     0:w               {F@1}
(W)     mul (1|M0)               r5.2<1>:f     r4.4<0;1,0>:f     r4.7<0;1,0>:f   
(W)     not (1|M0)               f1.0<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
        sync.nop                             null                             {Compacted,F@1}
(W)     math.inv (1|M0)          r5.3<1>:f     r5.2<0;1,0>:f                    {$7}
        sync.nop                             null                             {Compacted,$4.dst}
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:f     r11.0<1;1,0>:f    r4.4<0;1,0>:f    {I@1}
        mul (8|M0)               acc0.0<1>:f   r5.3<0;1,0>:f     r11.0<1;1,0>:f   {Compacted,$7.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r4.7<0;1,0>:f    {Compacted}
(~f1.0) sel (8|M0)               r15.0<1>:f    acc0.0<1;1,0>:f   1.0:f              
(f0.0)  goto (8|M0)                          L1544                  L1544                
L1200:
(W)     shl (1|M0)               r6.4<1>:d     r2.6<0;1,0>:d     1:w              
(W)     shl (1|M0)               r6.6<1>:d     r5.6<0;1,0>:d     2:w              
(W)     shr (1|M0)               r8.1<1>:ud    r5.6<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r6.7<1>:d     0:w                              
(W)     add (1|M0)               r6.5<1>:d     r6.4<0;1,0>:d     1:w               {I@4}
(W)     mul (1|M0)               acc0.0<1>:d   r6.5<0;1,0>:d     r5.14<0;1,0>:uw  {A@1}
(W)     mach (1|M0)              r25.0<1>:d    r6.5<0;1,0>:d     r5.7<0;1,0>:d   
L1312:
(W)     add (1|M0)               r8.2<1>:d     r25.0<0;1,0>:d    r6.7<0;1,0>:d    {I@1}
(W)     mov (1|M0)               a0.0<1>:ud    r6.2<0;1,0>:d                    {A@1}
        mov (8|M0)               r27.0<2>:d    r24.0<1;1,0>:d                  
        mov (8|M0)               r27.1<2>:d    r26.0<1;1,0>:d                  
(W)     add (1|M0)               r6.7<1>:d     r6.7<0;1,0>:d     1:w              
(W)     shl (1|M0)               r29.0<1>:ud   r8.2<0;1,0>:d     2:w               {I@5}
        addc (8|M0)              r31.0<1>:ud   r24.0<1;1,0>:ud   r6.6<0;1,0>:ud   {AccWrEn,Compacted}
        send.ugm (8|M0)          r30      r27     null:0  0x0            0x04100580           {A@4,$8} // wr:2+0, rd:1; load.ugm.d32.a64
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r6.7<0;1,0>:ud    r5.7<0;1,0>:ud   {I@3}
(W)     send.ugm (1|M0)          r32      r29     null:0  a0.0        0x22108500           {ExBSO,A@3,$9} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
        add3 (8|M0)              r26.0<1>:ud   acc0.0<1;0>:ud    r26.0<1;0>:ud     r8.1<0>:ud      
        sync.nop                             null                             {Compacted,$9.dst}
        mad (8|M0)               r15.0<1>:f    r15.0<1;0>:f      r30.0<1;0>:f      r32.0<0>:f       {Compacted,$8.dst}
(~f0.1) goto (8|M0)                          L1544                  L1544                
L1512:
        mov (8|M0)               r24.0<1>:d    r31.0<1;1,0>:d                   {I@4}
(W)     jmpi                                 L1312                                
L1544:
        join (8|M0)                          L1600                                
L1560:
(W)     mov (1|M0)               a0.0<1>:ud    r6.3<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,F@1}
        send.ugm (8|M0)          null     r10     r15:1   a0.0        0x22000504           {ExBSO,$10} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L1600:
        join (8|M0)                          L1616                                
L1616:
(W)     mov (8|M0)               r255.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
(W)     send.gtwy (1|M0)         null     r255    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L1640:
(W)     mov (16|M0)              null<1>:ud    0xD68779DC:ud                             
(W)     mov (16|M0)              null<1>:ud    0x1503CA27:ud                             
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
