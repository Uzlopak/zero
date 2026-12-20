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
        sync.nop                             null                             {Compacted,$1.dst}
(W)     shl (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     8:w               {Compacted,A@1}
        add3 (8|M0)              r6.0<1>:d     r3.0<0;0>:d       r1.0<1;0>:uw      r4.0<0>:d        {I@1}
        sync.nop                             null                             {Compacted,$2.dst}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r6.0<1;1,0>:ud    r5.0<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L2256                  L2256                
L368:
(W)     mov (1|M0)               a0.0<1>:ud    r5.1<0;1,0>:d                    {A@1}
        shl (8|M0)               r7.0<1>:d     r6.0<1;1,0>:d     2:w               {Compacted}
(W)     mov (1|M0)               r4.3<1>:ud    0x3D372713:ud                             
(W)     mov (1|M0)               r3.1<1>:ud    0x3F800000:ud                             
        send.ugm (8|M0)          r8       r7      null:0  a0.0        0x22100500           {ExBSO,A@3,$3} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        mul (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     r8.0<1;1,0>:f    {Compacted,$3.dst}
        mul (8|M0)               acc1.0<1>:f   r8.0<1;1,0>:f     7.978846e-01:f              
        mad (8|M0)               r11.0<1>:f    r3.1<0;0>:f       acc0.0<1;0>:f     r4.3<0>:f        {Compacted,I@1}
        mul (8|M0)               r12.0<1>:f    r8.0<1;1,0>:f     0.5:f               {Compacted}
        mul (8|M0)               r14.0<1>:f    acc1.0<1;1,0>:f   r11.0<1;1,0>:f   {Compacted,F@2}
        cmp (8|M0)    (eq)f1.0   null<1>:f     r14.0<1;1,0>:f    r14.0<1;1,0>:f   {F@1}
(~f1.0) goto (8|M0)                          L2152                  L2152                
L520:
        cmp (8|M0)    (lt)f0.1   null<1>:f     (abs)r14.0<1;1,0>:f  9.227935e-04:f           
(f0.1)  goto (8|M0)                          L2152                  L2184                
L552:
        cmp (8|M0)    (lt)f0.1   null<1>:f     (abs)r14.0<1;1,0>:f  0x3EACB527:f            {I@1}
(W)     mov (1|M0)               r3.2<1>:ud    0x3F000000:ud                             
(W)     mov (1|M0)               r3.3<1>:ud    0x3E2AAAAA:ud                             
(W)     mov (1|M0)               r3.4<1>:ud    0x3D2AA9C1:ud                             
(W)     mov (1|M0)               r3.5<1>:ud    0x3C088908:ud                             
(W)     mov (1|M0)               r4.4<1>:ud    0x39506967:ud                             
(W)     mov (1|M0)               r3.6<1>:f     0x3AB743CE:f                              
(W)     mov (1|M0)               r3.7<1>:f     0xB5BFBE8E:f                              
(W)     mov (1|M0)               r15.0<1>:f    0xBF317200:f                              
(W)     mov (1|M0)               r4.5<1>:f     1.442695e+00:f                              
(f0.1)  goto (8|M0)                          L1376                  L1376                
L728:
        cmp (8|M0)    (lt)f0.0   null<1>:f     (abs)r14.0<1;1,0>:f  0x41987E0C:f           
(f0.0)  goto (8|M0)                          L824                  L824                
L760:
        cmp (8|M0)    (gt)f0.0   null<1>:f     r14.0<1;1,0>:f    0.0:f               {I@1}
(W)     mov (1|M0)               r4.7<1>:ud    0x3F800000:ud                             
(f0.0)  sel (8|M0)               r14.0<1>:f    r4.7<0;1,0>:f     -1.0:f               {I@1}
        goto (8|M0)                          L824                  L2184                
L824:
        join (8|M0)                          L1376                                
L840:
        mul (8|M0)               acc0.0<1>:f   r14.0<1;1,0>:f    2.0:f               {Compacted,F@1}
(W)     mov (1|M0)               r5.7<1>:ud    0x4F800000:ud                             
        mad (8|M0)               acc1.0<1>:f   r3.2<0;0>:f       acc0.0<1;0>:f     r4.5<0>:f       
        cmp (8|M0)    (lt)f1.1   null<1>:f     acc0.0<1;1,0>:f   -105.0:f              
        rndd (8|M0)              acc1.0<1>:f   acc1.0<1;1,0>:f                 
        cmp (8|M0)    (gt)f1.0   null<1>:f     acc0.0<1;1,0>:f   105.0:f              
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r15.0<0>:f      
        add (8|M0)               r21.0<1>:f    acc1.0<1;1,0>:f   0.0:f               {Compacted}
        mad (8|M0)               r19.0<1>:f    acc0.0<1;0>:f     acc1.0<1;0>:f     r3.7<0>:f       
        math.exp (8|M0)          r22.0<1>:f    r21.0<1;1,0>:f                   {@2,$4}
        mad (8|M0)               acc0.0<1>:f   r3.6<0;0>:f       r19.0<1;0>:f      r4.4<0>:f        {Compacted,F@1}
        mul (8|M0)               r27.0<1>:f    r19.0<1;1,0>:f    r19.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   r3.5<0;0>:f       acc0.0<1;0>:f     r19.0<1>:f       {Compacted}
(W)     mov (1|M0)               r15.10<1>:uw  0x1:uw                             
        mad (8|M0)               acc0.0<1>:f   r3.4<0;0>:f       acc0.0<1;0>:f     r19.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r3.3<0;0>:f       acc0.0<1;0>:f     r19.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r3.2<0;0>:f       acc0.0<1;0>:f     r19.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r19.0<1;0>:f      acc0.0<1;0>:f     r27.0<1>:f       {Compacted,F@5}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        mul (8|M0)               r22.0<1>:f    r22.0<1;1,0>:f    acc0.0<1;1,0>:f  {$4.dst}
(f1.1)  mov (8|M0)               r22.0<1>:ud   0x0:ud                              {F@1}
(f1.0)  mov (8|M0)               r22.0<1>:ud   0x7F800000:ud                             
        add (8|M0)               r30.0<1>:f    r22.0<1;1,0>:f    1.0:f               {Compacted,I@1}
        add (8|M0)               acc0.0<1>:f   r22.0<1;1,0>:f    -1.0:f               {Compacted}
        and (8|M0)    (eq)f1.1   r31.0<1>:d    r30.0<1;1,0>:d    2139095040:d               {F@2}
        and (8|M0)    (eq)f0.0   null<1>:d     r30.0<1;1,0>:d    8388607:d              
(f1.1)  sel (8|M0)               r32.0<1>:f    r5.7<0;1,0>:f     1.0:f              
        cmp (8|M0)    (eq)f1.1   null<1>:d     r31.0<1;1,0>:d    0:w               {A@1}
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r31.0<1;1,0>:ud   0x64000000:ud             
(f0.0)  sel (8|M0)               r15.2<1>:uw   r15.10<0;1,0>:uw  0x0:uw             
(f1.1)  sel (8|M0)               r5.6<1>:uw    r15.10<0;1,0>:uw  0x0:uw             
(f0.1)  mov (8|M0)               r32.0<1>:ud   0x2F800000:ud                             
        or (8|M0)     (ne)f1.1   null<1>:uw    r5.6<1;1,0>:uw    r15.2<1;1,0>:uw  {I@2}
        mul (8|M0)               r33.0<1>:f    r30.0<1;1,0>:f    r32.0<1;1,0>:f   {Compacted,I@2}
        math.inv (8|M0)          r33.0<1>:f    r33.0<1;1,0>:f                   {@1,$5}
(W)     not (1|M0)               f0.1<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r33.0<1;1,0>:f    acc0.0<1;1,0>:f  {$5.dst}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r32.0<1;1,0>:f   {Compacted}
(f0.1)  cmp (8|M0)    (eq)f0.1   null<1>:f     acc0.0<1;1,0>:f   r30.0<1;1,0>:f   {I@1}
(~f0.1) sel (8|M0)               r14.0<1>:f    acc1.0<1;1,0>:f   1.0:f              
        goto (8|M0)                          L1376                  L2184                
L1376:
        join (8|M0)                          L2152                                
L1392:
        mad (8|M0)               acc0.0<1>:f   r3.2<0;0>:f       (abs)r14.0<1;0>:f  r4.5<0>:f       {F@1}
        cmp (8|M0)    (ge)f0.1   null<1>:f     r14.0<1;1,0>:f    0.0:f              
        rndd (8|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f                 
        cmp (8|M0)    (le)f0.0   null<1>:f     r14.0<1;1,0>:f    0.0:f              
        mad (8|M0)               acc1.0<1>:f   (abs)r14.0<1;0>:f  acc0.0<1;0>:f    r15.0<0>:f      
(W)     mov (1|M0)               r15.6<1>:ud   0xC0000000:ud                             
        mad (8|M0)               r42.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r3.7<0>:f       
(f0.1)  sel (8|M0)               acc1.0<1>:f   r15.6<0;1,0>:f    2.0:f               {I@1}
        mad (8|M0)               acc2.0<1>:f   r3.6<0;0>:f       r42.0<1;0>:f      r4.4<0>:f        {Compacted,F@2}
(f0.0)  sel (8|M0)               acc3.0<1>:f   r15.6<0;1,0>:f    2.0:f              
        mad (8|M0)               acc2.0<1>:f   r3.5<0;0>:f       acc2.0<1;0>:f     r42.0<1>:f       {Compacted}
        add (8|M0)               r43.0<1>:f    acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   r3.4<0;0>:f       acc2.0<1;0>:f     r42.0<1>:f       {Compacted}
        add (8|M0)               r51.0<1>:f    acc3.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   r3.3<0;0>:f       acc1.0<1;0>:f     r42.0<1>:f       {Compacted}
        math.exp (8|M0)          r47.0<1>:f    r43.0<1;1,0>:f                   {@4,$6}
        mad (8|M0)               acc0.0<1>:f   r3.2<0;0>:f       acc0.0<1;0>:f     r42.0<1>:f       {Compacted}
        math.exp (8|M0)          r52.0<1>:f    r51.0<1;1,0>:f                   {@3,$7}
        mul (8|M0)               acc0.0<1>:f   r42.0<1;1,0>:f    acc0.0<1;1,0>:f 
(W)     mov (1|M0)               r15.7<1>:ud   0x4F800000:ud                             
        mad (8|M0)               acc0.0<1>:f   r42.0<1;0>:f      acc0.0<1;0>:f     r42.0<1>:f       {Compacted}
        mul (8|M0)               acc1.0<1>:f   r14.0<1;1,0>:f    r14.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
(W)     mov (1|M0)               r15.11<1>:uw  0x1:uw                             
        mul (8|M0)               r47.0<1>:f    r47.0<1;1,0>:f    acc0.0<1;1,0>:f  {$6.dst}
        mul (8|M0)               r52.0<1>:f    r52.0<1;1,0>:f    acc0.0<1;1,0>:f  {$7.dst}
        math.inv (8|M0)          r50.0<1>:f    r47.0<1;1,0>:f                   {@2,$8}
        mul (8|M0)               r38.0<1>:f    r14.0<1;1,0>:f    acc1.0<1;1,0>:f 
        math.inv (8|M0)          r53.0<1>:f    r52.0<1;1,0>:f                   {@2,$9}
(~f0.1) mov (8|M0)               r47.0<1>:ud   r50.0<1;1,0>:ud                  {$8.dst}
(~f0.0) mov (8|M0)               r52.0<1>:ud   r53.0<1;1,0>:ud                  {$9.dst}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r38.0<1;1,0>:f   {Compacted,F@1}
        add (8|M0)               acc2.0<1>:f   r47.0<1;1,0>:f    r52.0<1;1,0>:f   {Compacted,A@1}
(W)     mov (1|M0)               r4.6<1>:ud    0x3E2AAAAB:ud                             
        mul (8|M0)               r54.0<1>:f    acc2.0<1;1,0>:f   2.0:f               {Compacted}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   8.333334e-03:f              
        and (8|M0)    (eq)f1.0   r55.0<1>:d    r54.0<1;1,0>:d    2139095040:d               {F@2}
        and (8|M0)    (eq)f1.1   null<1>:d     r54.0<1;1,0>:d    8388607:d              
        mad (8|M0)               acc0.0<1>:f   acc1.0<1;0>:f     r38.0<1;0>:f      r4.6<0>:f        {Compacted,I@3}
(f1.0)  sel (8|M0)               r56.0<1>:f    r15.7<0;1,0>:f    1.0:f              
        cmp (8|M0)    (eq)f1.0   null<1>:d     r55.0<1;1,0>:d    0:w               {A@1}
        cmp (8|M0)    (ge)f0.0   null<1>:ud    r55.0<1;1,0>:ud   0x64000000:ud             
(f1.1)  sel (8|M0)               r60.0<1>:uw   r15.11<0;1,0>:uw  0x0:uw             
        add (8|M0)               acc0.0<1>:f   r14.0<1;1,0>:f    acc0.0<1;1,0>:f 
(f1.0)  sel (8|M0)               r59.0<1>:uw   r15.11<0;1,0>:uw  0x0:uw             
(f0.0)  mov (8|M0)               r56.0<1>:f    0x2F800000:f                              
        or (8|M0)     (ne)f1.0   null<1>:uw    r59.0<1;1,0>:uw   r60.0<1;1,0>:uw  {I@1}
        mul (8|M0)               r57.0<1>:f    r54.0<1;1,0>:f    r56.0<1;1,0>:f   {Compacted,F@1}
        math.inv (8|M0)          r57.0<1>:f    r57.0<1;1,0>:f                   {@1,$10}
(W)     not (1|M0)               f0.0<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r57.0<1;1,0>:f    acc0.0<1;1,0>:f  {$10.dst}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r56.0<1;1,0>:f   {Compacted}
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:f     acc0.0<1;1,0>:f   r54.0<1;1,0>:f   {I@1}
(~f0.0) sel (8|M0)               r14.0<1>:f    acc1.0<1;1,0>:f   1.0:f              
        goto (8|M0)                          L2152                  L2184                
L2152:
        join (8|M0)                          L2184                                
L2168:
        mov (8|M0)               r14.0<1>:f    qnan(0x3FFFFF):f                              
L2184:
        join (8|M0)                          L2256                                
L2200:
        add (8|M0)               acc0.0<1>:f   r14.0<1;1,0>:f    1.0:f               {Compacted,F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        mul (8|M0)               r58.0<1>:f    r12.0<1;1,0>:f    acc0.0<1;1,0>:f 
        send.ugm (8|M0)          null     r7      r58:1   a0.0        0x22000504           {ExBSO,A@1,$11} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L2256:
        join (8|M0)                          L2272                                
L2272:
(W)     mov (8|M0)               r127.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L2296:
(W)     mov (16|M0)              null<1>:ud    0x21497A11:ud                             
(W)     mov (16|M0)              null<1>:ud    0x390C50A5:ud                             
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
