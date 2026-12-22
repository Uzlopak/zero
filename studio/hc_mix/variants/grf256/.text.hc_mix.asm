// hc_mix as ocloc compiles a copy of the shipped hc_mix.cl with -cl-intel-256-GRF-per-thread: not hand-edited.
L0:
(W)     mov (8|M0)               r255.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r255.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     and (1|M0)               r255.0<1>:uw  r0.4<0;1,0>:uw    0xFF:uw             
(W)     add (1|M0)               r255.2<1>:ud  r255.2<0;1,0>:ud  0x20:ud              {I@2}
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
(W)     send.dc0 (8|M0)          r5       r255    null:0  0x0            0x021842FD           {A@1,$2} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r2.0<1>:ud    r0.0<1;1,0>:ud                   {$0.dst}
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r5.2<0;1,0>:d     0:w               {A@1}
        sync.nop                             null                             {Compacted,$1.dst}
(W)     shl (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     7:w               {Compacted,I@3}
        add3 (8|M0)              r6.0<1>:d     r3.0<0;0>:d       r1.0<1;0>:uw      r4.0<0>:d        {I@1}
(~f1.0) goto (8|M0)                          L400                  L400                
L368:
        mov (8|M0)               r7.0<1>:d     -1:w                              
        goto (8|M0)                          L400                  L752                
L400:
        join (8|M0)                          L752                                
L416:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r4.3<1>:f     r5.2<0;1,0>:ud                   {A@1}
(W)     mov (1|M0)               r42.0<1>:f    0xB4C00000:f                               {Compacted}
        mov (8|M0)               r8.0<1>:f     r6.0<1;1,0>:ud                   {Compacted,I@6}
(W)     math.inv (1|M0)          r4.4<1>:f     r4.3<0;1,0>:f                    {@3,$3}
(W)     mov (1|M0)               r3.1<1>:ud    r4.3<0;1,0>:f                    {$3.dst}
        mov (8|M0)               r10.0<1>:ud   r8.0<1;1,0>:f                    {F@1}
(W)     mad (1|M0)               r3.3<1>:f     r4.4<0;0>:f       r42.0<0;0>:f      r4.4<0>:f       
(W)     add (1|M0)               r3.2<1>:d     r5.2<0;1,0>:d     -r3.1<0;1,0>:d   {I@2}
        add (8|M0)               r10.0<1>:d    r6.0<1;1,0>:d     -r10.0<1;1,0>:d  {Compacted,I@2}
        mul (8|M0)               r9.0<1>:f     r8.0<1;1,0>:f     r3.3<0;1,0>:f    {Compacted,F@1}
(W)     mov (1|M0)               r4.5<1>:f     r3.2<0;1,0>:ud                   {I@2}
        mov (8|M0)               r12.0<1>:f    r10.0<1;1,0>:ud                  {Compacted,I@1}
        mov (8|M0)               r11.0<1>:ud   r9.0<1;1,0>:f                    {F@3}
        mov (8|M0)               r18.0<1>:f    r11.0<1;1,0>:ud                  {Compacted,I@1}
        mad (8|M0)               acc0.0<1>:f   r8.0<1;0>:f       r18.0<1;0>:f      -r4.3<0>:f       {Compacted,F@1}
        mad (8|M0)               acc1.0<1>:f   r12.0<1;0>:f      r18.0<1;0>:f      -r4.5<0>:f       {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mul (8|M0)               r16.0<1>:f    r3.3<0;1,0>:f     acc0.0<1;1,0>:f 
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
        mov (8|M0)               r17.0<1>:ud   r16.0<1;1,0>:f                   {A@1}
        add (8|M0)               r19.0<1>:d    r17.0<1;1,0>:d    r11.0<1;1,0>:d   {Compacted,I@1}
(W)     mul (8|M0)               acc0.0<1>:d   r19.0<1;1,0>:d    r5.4<0;1,0>:uw   {Compacted,I@1}
        mach (8|M0)              r19.0<1>:d    r19.0<1;1,0>:d    r5.2<0;1,0>:d    {Compacted}
        add (8|M0)               r19.0<1>:d    r6.0<1;1,0>:d     -r19.0<1;1,0>:d  {Compacted,I@1}
        cmp (8|M0)    (ge)f1.1   r20.0<1>:ud   r19.0<1;1,0>:ud   r5.2<0;1,0>:ud   {I@1}
        add3 (8|M0)              r7.0<1>:d     r17.0<1;0>:d      r11.0<1;0>:d      -r20.0<1>:d      {I@1}
L752:
        join (8|M0)                          L768                                
L768:
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r5.3<0;1,0>:d     0:w              
(~f0.1) goto (8|M0)                          L824                  L824                
L800:
        mov (8|M0)               r21.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L824                  L1560                
L824:
        join (8|M0)                          L1560                                
L840:
(W)     mul (8|M0)               acc0.0<1>:d   r7.0<1;1,0>:d     r5.4<0;1,0>:uw   {Compacted,I@6}
(W)     mov (1|M0)               r3.4<1>:f     0xB5BFBE8E:f                              
(W)     mov (1|M0)               r3.5<1>:f     0xBF317200:f                              
        mach (8|M0)              r22.0<1>:d    r7.0<1;1,0>:d     r5.2<0;1,0>:d    {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r7.0<1;1,0>:d     r5.6<0;1,0>:uw   {Compacted}
(W)     mov (1|M0)               r3.6<1>:d     0:w                              
        mov (8|M0)               r21.0<1>:f    0.0:f                               {Compacted}
        mach (8|M0)              r24.0<1>:d    r7.0<1;1,0>:d     r5.3<0;1,0>:d    {Compacted}
        add (8|M0)               r22.0<1>:d    r6.0<1;1,0>:d     -r22.0<1;1,0>:d  {Compacted,I@4}
(W)     mul (8|M0)               acc0.0<1>:d   r24.0<1;1,0>:d    r5.4<0;1,0>:uw   {Compacted,I@2}
        mach (8|M0)              r24.0<1>:d    r24.0<1;1,0>:d    r5.2<0;1,0>:d    {Compacted}
L952:
(W)     mul (1|M0)               acc0.0<1>:d   r3.6<0;1,0>:d     r5.4<0;1,0>:uw  
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r37.14<1>:hf  0x1:hf                             
(W)     mach (1|M0)              r5.0<1>:d     r3.6<0;1,0>:d     r5.2<0;1,0>:d   
(W)     mov (1|M0)               r37.6<1>:f    0x4F800000:f                               {Compacted}
(W)     add (1|M0)               r3.6<1>:d     r3.6<0;1,0>:d     1:w              
        add3 (8|M0)              acc0.0<1>:d   r24.0<1;0>:d      r22.0<1;0>:d      r5.0<0>:d        {I@2}
        shl (8|M0)               r23.0<1>:d    acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          r26      r23     null:0  a0.0        0x22100500           {ExBSO,A@1,$4} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r25      r23     null:0  a0.0        0x22100500           {ExBSO,$5} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        mul (8|M0)               acc0.0<1>:f   r26.0<1;1,0>:f    -1.442695e+00:f               {$4.dst}
        cmp (8|M0)    (gt)f1.1   null<1>:f     r26.0<1;1,0>:f    105.0:f              
        cmp (8|M0)    (lt)f1.0   null<1>:f     r26.0<1;1,0>:f    -105.0:f              
        rndz (8|M0)              r28.0<1>:f    acc0.0<1;1,0>:f                  {Compacted}
        mad (8|M0)               acc0.0<1>:f   -r26.0<1;0>:f     r28.0<1;0>:f      r3.5<0>:f        {Compacted,F@1}
        math.exp (8|M0)          r30.0<1>:f    r28.0<1;1,0>:f                   {$6}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r28.0<1;0>:f      r3.4<0>:f        {Compacted}
        mul (8|M0)               r29.0<1>:f    acc0.0<1;1,0>:f   1.442695e+00:f              
        math.exp (8|M0)          r31.0<1>:f    r29.0<1;1,0>:f                   {@1,$7}
        sync.nop                             null                             {Compacted,$7.dst}
        mul (8|M0)               acc0.0<1>:f   r30.0<1;1,0>:f    r31.0<1;1,0>:f   {Compacted,$6.dst}
        add (8|M0)               r30.0<1>:f    acc0.0<1;1,0>:f   1.0:f               {Compacted}
(f1.1)  mov (8|M0)               r30.0<1>:f    1.0:f                              
(~f1.0) sel (8|M0)               r32.0<1>:f    r30.0<1;1,0>:f    inf:f               {F@1}
        and (8|M0)    (eq)f1.1   r33.0<1>:d    r32.0<1;1,0>:d    2139095040:d               {F@1}
        and (8|M0)    (eq)f0.1   null<1>:d     r32.0<1;1,0>:d    8388607:d              
        cmp (8|M0)    (eq)f0.0   null<1>:d     r33.0<1;1,0>:d    0:w               {Compacted,I@2}
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r33.0<1;1,0>:ud   0x64000000:ud             
(f0.1)  sel (8|M0)               r40.0<1>:uw   r37.14<0;1,0>:uw  0x0:uw             
(f1.1)  sel (8|M0)               r35.0<1>:f    r37.6<0;1,0>:f    1.0:f              
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r3.6<0;1,0>:ud    r5.3<0;1,0>:ud  
(f0.0)  sel (8|M0)               r37.4<1>:uw   r37.14<0;1,0>:uw  0x0:uw             
(f1.0)  mov (8|M0)               r35.0<1>:f    0x2F800000:f                              
        or (8|M0)     (ne)f0.0   null<1>:uw    r37.4<1;1,0>:uw   r40.0<1;1,0>:uw  {I@1}
        mul (8|M0)               r36.0<1>:f    r32.0<1;1,0>:f    r35.0<1;1,0>:f   {Compacted,F@1}
        math.inv (8|M0)          r36.0<1>:f    r36.0<1;1,0>:f                   {@1,$8}
(W)     not (1|M0)               f1.1<1>:uw    f0.0<0;1,0>:uw                   {Compacted}
        sync.nop                             null                             {Compacted,$8.dst}
        mul (8|M0)               acc0.0<1>:f   r36.0<1;1,0>:f    r25.0<1;1,0>:f   {Compacted,$5.dst}
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     r25.0<1;1,0>:f    r32.0<1;1,0>:f   {I@1}
        mul (8|M0)               r36.0<1>:f    acc0.0<1;1,0>:f   r35.0<1;1,0>:f   {Compacted}
(f1.1)  mov (8|M0)               r36.0<1>:f    1.0:f                              
        add (8|M0)               r21.0<1>:f    r21.0<1;1,0>:f    r36.0<1;1,0>:f   {Compacted,F@1}
(f0.1)  goto.b (8|M0)                        L1560                  L952                
L1560:
        join (8|M0)                          L1576                                
L1576:
(W)     mov (1|M0)               r3.7<1>:f     r5.3<0;1,0>:ud                  
(W)     mov (1|M0)               r40.4<1>:f    0x4F800000:f                               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        shl (8|M0)               r39.0<1>:d    r6.0<1;1,0>:d     2:w               {Compacted}
(W)     mov (8|M0)               r255.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
(W)     and (1|M0)    (eq)f1.0   r4.6<1>:d     r3.7<0;1,0>:d     2139095040:d               {F@3}
(W)     and (1|M0)               r37.1<1>:d    r3.7<0;1,0>:d     8388607:d              
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r37.1<0;1,0>:d    0:w               {I@1}
(W)     cmp (1|M0)    (ge)f0.0   null<1>:ud    r4.6<0;1,0>:ud    0x64000000:ud             
(W&f1.0) sel (1|M0)              r4.7<1>:f     r40.4<0;1,0>:f    1.0:f               {F@2}
(W&~f0.1) cmp (8|M0)  (eq)f0.1   null<1>:d     r4.6<0;1,0>:d     0:w              
(W&~f0.0) sel (1|M0)             r5.1<1>:f     r4.7<0;1,0>:f     0x2F800000:f               {F@1}
(W)     mul (1|M0)               r5.7<1>:f     r3.7<0;1,0>:f     r5.1<0;1,0>:f    {F@1}
(W)     not (1|M0)               f0.0<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
        sync.nop                             null                             {Compacted,F@1}
(W)     math.inv (1|M0)          r37.0<1>:f    r5.7<0;1,0>:f                    {$9}
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:f     r21.0<1;1,0>:f    r3.7<0;1,0>:f    {I@1}
        mul (8|M0)               acc0.0<1>:f   r37.0<0;1,0>:f    r21.0<1;1,0>:f   {Compacted,$9.dst}
        mul (8|M0)               r38.0<1>:f    acc0.0<1;1,0>:f   r5.1<0;1,0>:f    {Compacted}
(f0.0)  mov (8|M0)               r38.0<1>:f    1.0:f                              
        send.ugm (8|M0)          null     r39     r38:1   a0.0        0x22000504           {ExBSO,A@1,$10} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
(W)     send.gtwy (1|M0)         null     r255    null:0  0x0            0x02000010           {EOT} // wr:1+0, rd:0; end of thread
L1872:
(W)     mov (16|M0)              null<1>:ud    0x66332C1:ud                             
(W)     mov (16|M0)              null<1>:ud    0xBF85CEC4:ud                             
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
