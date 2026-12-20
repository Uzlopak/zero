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
(W)     mov (8|M0)               r9.0<1>:ud    r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     shl (1|M0)               r2.0<1>:d     r9.1<0;1,0>:d     8:w               {Compacted,A@1}
        add3 (8|M0)              r16.0<1>:d    r2.0<0;0>:d       r1.0<1;0>:uw      r4.0<0>:d        {I@1}
        sync.nop                             null                             {Compacted,$2.dst}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r16.0<1;1,0>:ud   r5.0<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L3912                  L3912                
L368:
(W)     mov (1|M0)               a0.0<1>:ud    r5.1<0;1,0>:d                    {A@1}
        shl (8|M0)               r2.0<1>:d     r16.0<1;1,0>:d    3:w               {Compacted}
(W)     mov (1|M0)               r12.0<1>:ud   0x3D372713:ud                             
(W)     mov (1|M0)               r13.0<1>:ud   0x3F800000:ud                             
        send.ugm (8|M0)          r3       r2      null:0  a0.0        0x22201500           {ExBSO,A@3,$1} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
(W)     mov (1|M0)               r5.3<1>:ud    0x3F000000:ud                             
(W)     mov (1|M0)               r5.4<1>:ud    0x3E2AAAAA:ud                             
(W)     mov (1|M0)               r5.5<1>:ud    0x3D2AA9C1:ud                             
(W)     mov (1|M0)               r5.6<1>:ud    0x3C088908:ud                             
(W)     mov (1|M0)               r5.7<1>:ud    0x39506967:ud                             
(W)     mov (1|M0)               r26.0<1>:ud   0x3AB743CE:ud                             
(W)     mov (1|M0)               r26.1<1>:ud   0xB5BFBE8E:ud                             
(W)     mov (1|M0)               r26.2<1>:ud   0xBF317200:ud                             
(W)     mov (1|M0)               r48.0<1>:f    1.442695e+00:f                              
(W)     mov (1|M0)               r26.3<1>:f    0x3E2AAAAB:f                              
        mul (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,$1.dst}
        mul (8|M0)               acc1.0<1>:f   r3.0<1;1,0>:f     7.978846e-01:f              
        mad (8|M0)               r14.0<1>:f    r13.0<0;0>:f      acc0.0<1;0>:f     r12.0<0>:f       {Compacted,I@7}
        mul (8|M0)               acc2.0<1>:f   r4.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted}
        mul (8|M0)               r19.0<1>:f    acc1.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted,F@2}
        mul (8|M0)               acc0.0<1>:f   r4.0<1;1,0>:f     7.978846e-01:f              
        cmp (8|M0)    (eq)f1.0   null<1>:f     r19.0<1;1,0>:f    r19.0<1;1,0>:f   {F@2}
        mad (8|M0)               r15.0<1>:f    r13.0<0;0>:f      acc2.0<1;0>:f     r12.0<0>:f       {Compacted}
        mul (8|M0)               r17.0<1>:f    r3.0<1;1,0>:f     0.5:f               {Compacted}
        mul (8|M0)               r23.0<1>:f    r4.0<1;1,0>:f     0.5:f               {Compacted}
        mul (8|M0)               r22.0<1>:f    acc0.0<1;1,0>:f   r15.0<1;1,0>:f   {Compacted,F@3}
(~f1.0) goto (8|M0)                          L2192                  L2192                
L728:
        cmp (8|M0)    (lt)f1.0   null<1>:f     (abs)r19.0<1;1,0>:f  9.227935e-04:f            {I@1}
(f1.0)  goto (8|M0)                          L2192                  L2224                
L760:
        cmp (8|M0)    (lt)f0.1   null<1>:f     (abs)r19.0<1;1,0>:f  0x3EACB527:f           
(f0.1)  goto (8|M0)                          L1432                  L1432                
L792:
        cmp (8|M0)    (lt)f0.0   null<1>:f     (abs)r19.0<1;1,0>:f  0x41987E0C:f           
(f0.0)  goto (8|M0)                          L888                  L888                
L824:
        cmp (8|M0)    (gt)f0.1   null<1>:f     r19.0<1;1,0>:f    0.0:f               {I@2}
(W)     mov (1|M0)               r2.0<1>:ud    0x3F800000:ud                             
(f0.1)  sel (8|M0)               r19.0<1>:f    r2.0<0;1,0>:f     -1.0:f               {I@1}
        goto (8|M0)                          L888                  L2224                
L888:
        join (8|M0)                          L1432                                
L904:
        mul (8|M0)               acc0.0<1>:f   r19.0<1;1,0>:f    2.0:f               {Compacted,F@1}
(W)     mov (1|M0)               r38.0<1>:uw   0x1:uw                             
        mad (8|M0)               acc1.0<1>:f   r5.3<0;0>:f       acc0.0<1;0>:f     r48.0<0>:f       {Compacted}
        cmp (8|M0)    (lt)f1.1   null<1>:f     acc0.0<1;1,0>:f   -105.0:f              
        rndd (8|M0)              acc1.0<1>:f   acc1.0<1;1,0>:f                 
        cmp (8|M0)    (gt)f1.0   null<1>:f     acc0.0<1;1,0>:f   105.0:f              
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r26.2<0>:f      
        add (8|M0)               r30.0<1>:f    acc1.0<1;1,0>:f   0.0:f               {Compacted}
        mad (8|M0)               r11.0<1>:f    acc0.0<1;0>:f     acc1.0<1;0>:f     r26.1<0>:f      
        math.exp (8|M0)          r31.0<1>:f    r30.0<1;1,0>:f                   {@2,$3}
        mad (8|M0)               acc0.0<1>:f   r26.0<0;0>:f      r11.0<1;0>:f      r5.7<0>:f        {Compacted,F@1}
        mul (8|M0)               r18.0<1>:f    r11.0<1;1,0>:f    r11.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   r5.6<0;0>:f       acc0.0<1;0>:f     r11.0<1>:f       {Compacted}
(W)     mov (1|M0)               r35.0<1>:ud   0x4F800000:ud                             
        mad (8|M0)               acc0.0<1>:f   r5.5<0;0>:f       acc0.0<1;0>:f     r11.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r5.4<0;0>:f       acc0.0<1;0>:f     r11.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r5.3<0;0>:f       acc0.0<1;0>:f     r11.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r11.0<1;0>:f      acc0.0<1;0>:f     r18.0<1>:f       {Compacted,F@5}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        mul (8|M0)               r31.0<1>:f    r31.0<1;1,0>:f    acc0.0<1;1,0>:f  {$3.dst}
(f1.1)  mov (8|M0)               r31.0<1>:ud   0x0:ud                              {F@1}
(f1.0)  mov (8|M0)               r31.0<1>:ud   0x7F800000:ud                             
        add (8|M0)               r33.0<1>:f    r31.0<1;1,0>:f    1.0:f               {Compacted,I@1}
        add (8|M0)               acc0.0<1>:f   r31.0<1;1,0>:f    -1.0:f               {Compacted}
        and (8|M0)    (eq)f0.0   r34.0<1>:d    r33.0<1;1,0>:d    2139095040:d               {F@2}
        and (8|M0)    (eq)f1.0   null<1>:d     r33.0<1;1,0>:d    8388607:d              
        cmp (8|M0)    (eq)f1.1   null<1>:d     r34.0<1;1,0>:d    0:w               {I@2}
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r34.0<1;1,0>:ud   0x64000000:ud             
(f1.0)  sel (8|M0)               r40.0<1>:uw   r38.0<0;1,0>:uw   0x0:uw             
(f0.0)  sel (8|M0)               r36.0<1>:f    r35.0<0;1,0>:f    1.0:f              
(f1.1)  sel (8|M0)               r39.0<1>:uw   r38.0<0;1,0>:uw   0x0:uw             
(f0.1)  mov (8|M0)               r36.0<1>:ud   0x2F800000:ud                              {F@1}
        or (8|M0)     (ne)f1.1   null<1>:uw    r39.0<1;1,0>:uw   r40.0<1;1,0>:uw  {I@2}
        mul (8|M0)               r37.0<1>:f    r33.0<1;1,0>:f    r36.0<1;1,0>:f   {Compacted,I@2}
        math.inv (8|M0)          r37.0<1>:f    r37.0<1;1,0>:f                   {@1,$4}
(W)     not (1|M0)               f1.1<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r37.0<1;1,0>:f    acc0.0<1;1,0>:f  {$4.dst}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r36.0<1;1,0>:f   {Compacted}
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     acc0.0<1;1,0>:f   r33.0<1;1,0>:f   {I@1}
(~f1.1) sel (8|M0)               r19.0<1>:f    acc1.0<1;1,0>:f   1.0:f              
        goto (8|M0)                          L1432                  L2224                
L1432:
        join (8|M0)                          L2192                                
L1448:
        mad (8|M0)               acc0.0<1>:f   r5.3<0;0>:f       (abs)r19.0<1;0>:f  r48.0<0>:f      {F@1}
        cmp (8|M0)    (ge)f1.1   null<1>:f     r19.0<1;1,0>:f    0.0:f              
        rndd (8|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f                 
        cmp (8|M0)    (le)f1.0   null<1>:f     r19.0<1;1,0>:f    0.0:f              
        mad (8|M0)               acc1.0<1>:f   (abs)r19.0<1;0>:f  acc0.0<1;0>:f    r26.2<0>:f      
(W)     mov (1|M0)               r31.0<1>:ud   0xC0000000:ud                             
        mad (8|M0)               r15.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r26.1<0>:f      
(f1.1)  sel (8|M0)               acc1.0<1>:f   r31.0<0;1,0>:f    2.0:f               {I@1}
        mad (8|M0)               acc2.0<1>:f   r26.0<0;0>:f      r15.0<1;0>:f      r5.7<0>:f        {Compacted,F@2}
(f1.0)  sel (8|M0)               acc3.0<1>:f   r31.0<0;1,0>:f    2.0:f              
        mad (8|M0)               acc2.0<1>:f   r5.6<0;0>:f       acc2.0<1;0>:f     r15.0<1>:f       {Compacted}
        add (8|M0)               r32.0<1>:f    acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   r5.5<0;0>:f       acc2.0<1;0>:f     r15.0<1>:f       {Compacted}
        add (8|M0)               r35.0<1>:f    acc3.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   r5.4<0;0>:f       acc1.0<1;0>:f     r15.0<1>:f       {Compacted}
        math.exp (8|M0)          r33.0<1>:f    r32.0<1;1,0>:f                   {@4,$5}
        mad (8|M0)               acc0.0<1>:f   r5.3<0;0>:f       acc0.0<1;0>:f     r15.0<1>:f       {Compacted}
        math.exp (8|M0)          r36.0<1>:f    r35.0<1;1,0>:f                   {@3,$6}
        mul (8|M0)               acc0.0<1>:f   r15.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mul (8|M0)               acc1.0<1>:f   r19.0<1;1,0>:f    r19.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   r15.0<1;0>:f      acc0.0<1;0>:f     r15.0<1>:f       {Compacted}
(W)     mov (1|M0)               r43.0<1>:uw   0x1:uw                             
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
(W)     mov (1|M0)               r40.0<1>:ud   0x4F800000:ud                             
        mul (8|M0)               r33.0<1>:f    r33.0<1;1,0>:f    acc0.0<1;1,0>:f  {$5.dst}
        mul (8|M0)               r36.0<1>:f    r36.0<1;1,0>:f    acc0.0<1;1,0>:f  {$6.dst}
        math.inv (8|M0)          r34.0<1>:f    r33.0<1;1,0>:f                   {@2,$7}
        mul (8|M0)               r4.0<1>:f     r19.0<1;1,0>:f    acc1.0<1;1,0>:f 
        math.inv (8|M0)          r37.0<1>:f    r36.0<1;1,0>:f                   {@2,$8}
(~f1.1) mov (8|M0)               r33.0<1>:ud   r34.0<1;1,0>:ud                  {$7.dst}
(~f1.0) mov (8|M0)               r36.0<1>:ud   r37.0<1;1,0>:ud                  {$8.dst}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r4.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               acc2.0<1>:f   r33.0<1;1,0>:f    r36.0<1;1,0>:f   {Compacted,A@1}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   8.333334e-03:f              
        mul (8|M0)               r38.0<1>:f    acc2.0<1;1,0>:f   2.0:f               {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc1.0<1;0>:f     r4.0<1;0>:f       r26.3<0>:f       {Compacted}
        and (8|M0)    (eq)f1.1   r39.0<1>:d    r38.0<1;1,0>:d    2139095040:d               {F@2}
        and (8|M0)    (eq)f0.1   null<1>:d     r38.0<1;1,0>:d    8388607:d              
        add (8|M0)               acc0.0<1>:f   r19.0<1;1,0>:f    acc0.0<1;1,0>:f 
        cmp (8|M0)    (eq)f1.0   null<1>:d     r39.0<1;1,0>:d    0:w               {I@2}
        cmp (8|M0)    (ge)f0.0   null<1>:ud    r39.0<1;1,0>:ud   0x64000000:ud             
(f0.1)  sel (8|M0)               r45.0<1>:uw   r43.0<0;1,0>:uw   0x0:uw             
(f1.1)  sel (8|M0)               r41.0<1>:f    r40.0<0;1,0>:f    1.0:f              
(f1.0)  sel (8|M0)               r44.0<1>:uw   r43.0<0;1,0>:uw   0x0:uw             
(f0.0)  mov (8|M0)               r41.0<1>:ud   0x2F800000:ud                              {F@1}
        or (8|M0)     (ne)f1.0   null<1>:uw    r44.0<1;1,0>:uw   r45.0<1;1,0>:uw  {I@2}
        mul (8|M0)               r42.0<1>:f    r38.0<1;1,0>:f    r41.0<1;1,0>:f   {Compacted,I@2}
        math.inv (8|M0)          r42.0<1>:f    r42.0<1;1,0>:f                   {@1,$9}
(W)     not (1|M0)               f1.0<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r42.0<1;1,0>:f    acc0.0<1;1,0>:f  {$9.dst}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r41.0<1;1,0>:f   {Compacted}
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:f     acc0.0<1;1,0>:f   r38.0<1;1,0>:f   {I@1}
(~f1.0) sel (8|M0)               r19.0<1>:f    acc1.0<1;1,0>:f   1.0:f              
        goto (8|M0)                          L2192                  L2224                
L2192:
        join (8|M0)                          L2224                                
L2208:
        mov (8|M0)               r19.0<1>:f    qnan(0x3FFFFF):f                              
L2224:
        join (8|M0)                          L3912                                
L2240:
        cmp (8|M0)    (eq)f1.1   null<1>:f     r22.0<1;1,0>:f    r22.0<1;1,0>:f  
(~f1.1) goto (8|M0)                          L3728                  L3728                
L2272:
        cmp (8|M0)    (lt)f1.0   null<1>:f     (abs)r22.0<1;1,0>:f  9.227935e-04:f           
(f1.0)  goto (8|M0)                          L3728                  L3760                
L2304:
        cmp (8|M0)    (lt)f0.1   null<1>:f     (abs)r22.0<1;1,0>:f  0x3EACB527:f           
(f0.1)  goto (8|M0)                          L2976                  L2976                
L2336:
        cmp (8|M0)    (lt)f0.0   null<1>:f     (abs)r22.0<1;1,0>:f  0x41987E0C:f           
(f0.0)  goto (8|M0)                          L2432                  L2432                
L2368:
        cmp (8|M0)    (gt)f1.0   null<1>:f     r22.0<1;1,0>:f    0.0:f               {I@3}
(W)     mov (1|M0)               r2.0<1>:ud    0x3F800000:ud                             
(f1.0)  sel (8|M0)               r22.0<1>:f    r2.0<0;1,0>:f     -1.0:f               {I@1}
        goto (8|M0)                          L2432                  L3760                
L2432:
        join (8|M0)                          L2976                                
L2448:
        mul (8|M0)               acc0.0<1>:f   r22.0<1;1,0>:f    2.0:f               {Compacted,F@1}
(W)     mov (1|M0)               r35.0<1>:ud   0x4F800000:ud                             
        mad (8|M0)               acc1.0<1>:f   r5.3<0;0>:f       acc0.0<1;0>:f     r48.0<0>:f       {Compacted}
        cmp (8|M0)    (lt)f1.1   null<1>:f     acc0.0<1;1,0>:f   -105.0:f              
        rndd (8|M0)              acc1.0<1>:f   acc1.0<1;1,0>:f                 
        cmp (8|M0)    (gt)f1.0   null<1>:f     acc0.0<1;1,0>:f   105.0:f              
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r26.2<0>:f      
        add (8|M0)               r30.0<1>:f    acc1.0<1;1,0>:f   0.0:f               {Compacted}
        mad (8|M0)               r11.0<1>:f    acc0.0<1;0>:f     acc1.0<1;0>:f     r26.1<0>:f      
        math.exp (8|M0)          r31.0<1>:f    r30.0<1;1,0>:f                   {@2,$10}
        mad (8|M0)               acc0.0<1>:f   r26.0<0;0>:f      r11.0<1;0>:f      r5.7<0>:f        {Compacted,F@1}
        mul (8|M0)               r18.0<1>:f    r11.0<1;1,0>:f    r11.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   r5.6<0;0>:f       acc0.0<1;0>:f     r11.0<1>:f       {Compacted}
(W)     mov (1|M0)               r38.0<1>:uw   0x1:uw                             
        mad (8|M0)               acc0.0<1>:f   r5.5<0;0>:f       acc0.0<1;0>:f     r11.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r5.4<0;0>:f       acc0.0<1;0>:f     r11.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r5.3<0;0>:f       acc0.0<1;0>:f     r11.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r11.0<1;0>:f      acc0.0<1;0>:f     r18.0<1>:f       {Compacted,F@5}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        mul (8|M0)               r31.0<1>:f    r31.0<1;1,0>:f    acc0.0<1;1,0>:f  {$10.dst}
(f1.1)  mov (8|M0)               r31.0<1>:ud   0x0:ud                              {F@1}
(f1.0)  mov (8|M0)               r31.0<1>:ud   0x7F800000:ud                             
        add (8|M0)               r33.0<1>:f    r31.0<1;1,0>:f    1.0:f               {Compacted,I@1}
        add (8|M0)               acc0.0<1>:f   r31.0<1;1,0>:f    -1.0:f               {Compacted}
        and (8|M0)    (eq)f0.1   r34.0<1>:d    r33.0<1;1,0>:d    2139095040:d               {F@2}
        and (8|M0)    (eq)f0.0   null<1>:d     r33.0<1;1,0>:d    8388607:d              
(f0.1)  sel (8|M0)               r36.0<1>:f    r35.0<0;1,0>:f    1.0:f              
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r34.0<1;1,0>:ud   0x64000000:ud              {A@1}
(f0.0)  sel (8|M0)               r40.0<1>:uw   r38.0<0;1,0>:uw   0x0:uw             
(f0.1)  mov (8|M0)               r36.0<1>:ud   0x2F800000:ud                             
        cmp (8|M0)    (eq)f0.1   null<1>:d     r34.0<1;1,0>:d    0:w              
        mul (8|M0)               r37.0<1>:f    r33.0<1;1,0>:f    r36.0<1;1,0>:f   {Compacted,I@2}
        math.inv (8|M0)          r37.0<1>:f    r37.0<1;1,0>:f                   {@1,$11}
(f0.1)  sel (8|M0)               r39.0<1>:uw   r38.0<0;1,0>:uw   0x0:uw             
        mul (8|M0)               acc1.0<1>:f   r37.0<1;1,0>:f    acc0.0<1;1,0>:f  {$11.dst}
        or (8|M0)     (ne)f0.1   null<1>:uw    r39.0<1;1,0>:uw   r40.0<1;1,0>:uw  {I@1}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r36.0<1;1,0>:f   {Compacted}
(W)     not (1|M0)               f0.1<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
(f0.1)  cmp (8|M0)    (eq)f0.1   null<1>:f     acc0.0<1;1,0>:f   r33.0<1;1,0>:f   {I@1}
(~f0.1) sel (8|M0)               r22.0<1>:f    acc1.0<1;1,0>:f   1.0:f              
        goto (8|M0)                          L2976                  L3760                
L2976:
        join (8|M0)                          L3728                                
L2992:
        mad (8|M0)               acc0.0<1>:f   r5.3<0;0>:f       (abs)r22.0<1;0>:f  r48.0<0>:f      {F@1}
        cmp (8|M0)    (ge)f0.1   null<1>:f     r22.0<1;1,0>:f    0.0:f              
        rndd (8|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f                 
        cmp (8|M0)    (le)f0.0   null<1>:f     r22.0<1;1,0>:f    0.0:f              
        mad (8|M0)               acc1.0<1>:f   (abs)r22.0<1;0>:f  acc0.0<1;0>:f    r26.2<0>:f      
(W)     mov (1|M0)               r31.0<1>:ud   0xC0000000:ud                             
        mad (8|M0)               r15.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r26.1<0>:f      
(f0.1)  sel (8|M0)               acc1.0<1>:f   r31.0<0;1,0>:f    2.0:f               {I@1}
        mad (8|M0)               acc2.0<1>:f   r26.0<0;0>:f      r15.0<1;0>:f      r5.7<0>:f        {Compacted,F@2}
(f0.0)  sel (8|M0)               acc3.0<1>:f   r31.0<0;1,0>:f    2.0:f              
        mad (8|M0)               acc2.0<1>:f   r5.6<0;0>:f       acc2.0<1;0>:f     r15.0<1>:f       {Compacted}
        add (8|M0)               r32.0<1>:f    acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   r5.5<0;0>:f       acc2.0<1;0>:f     r15.0<1>:f       {Compacted}
        add (8|M0)               r35.0<1>:f    acc3.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   r5.4<0;0>:f       acc1.0<1;0>:f     r15.0<1>:f       {Compacted}
        math.exp (8|M0)          r33.0<1>:f    r32.0<1;1,0>:f                   {@4,$12}
        mad (8|M0)               acc0.0<1>:f   r5.3<0;0>:f       acc0.0<1;0>:f     r15.0<1>:f       {Compacted}
        math.exp (8|M0)          r36.0<1>:f    r35.0<1;1,0>:f                   {@3,$13}
        mul (8|M0)               acc0.0<1>:f   r15.0<1;1,0>:f    acc0.0<1;1,0>:f 
(W)     mov (1|M0)               r40.0<1>:ud   0x4F800000:ud                             
        mad (8|M0)               acc0.0<1>:f   r15.0<1;0>:f      acc0.0<1;0>:f     r15.0<1>:f       {Compacted}
        mul (8|M0)               acc1.0<1>:f   r22.0<1;1,0>:f    r22.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
(W)     mov (1|M0)               r43.0<1>:uw   0x1:uw                             
        mul (8|M0)               r33.0<1>:f    r33.0<1;1,0>:f    acc0.0<1;1,0>:f  {$12.dst}
        mul (8|M0)               r36.0<1>:f    r36.0<1;1,0>:f    acc0.0<1;1,0>:f  {$13.dst}
        math.inv (8|M0)          r34.0<1>:f    r33.0<1;1,0>:f                   {@2,$14}
        mul (8|M0)               r4.0<1>:f     r22.0<1;1,0>:f    acc1.0<1;1,0>:f 
        math.inv (8|M0)          r37.0<1>:f    r36.0<1;1,0>:f                   {@2,$15}
(~f0.1) mov (8|M0)               r33.0<1>:ud   r34.0<1;1,0>:ud                  {$14.dst}
(~f0.0) mov (8|M0)               r36.0<1>:ud   r37.0<1;1,0>:ud                  {$15.dst}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r4.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               acc2.0<1>:f   r33.0<1;1,0>:f    r36.0<1;1,0>:f   {Compacted,A@1}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   8.333334e-03:f              
        mul (8|M0)               r38.0<1>:f    acc2.0<1;1,0>:f   2.0:f               {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc1.0<1;0>:f     r4.0<1;0>:f       r26.3<0>:f       {Compacted}
        and (8|M0)    (eq)f0.0   r39.0<1>:d    r38.0<1;1,0>:d    2139095040:d               {F@2}
        and (8|M0)    (eq)f1.1   null<1>:d     r38.0<1;1,0>:d    8388607:d              
        add (8|M0)               acc0.0<1>:f   r22.0<1;1,0>:f    acc0.0<1;1,0>:f 
(f0.0)  sel (8|M0)               r41.0<1>:f    r40.0<0;1,0>:f    1.0:f              
        cmp (8|M0)    (ge)f0.0   null<1>:ud    r39.0<1;1,0>:ud   0x64000000:ud              {A@1}
(f1.1)  sel (8|M0)               r45.0<1>:uw   r43.0<0;1,0>:uw   0x0:uw             
(f0.0)  mov (8|M0)               r41.0<1>:ud   0x2F800000:ud                             
        cmp (8|M0)    (eq)f0.0   null<1>:d     r39.0<1;1,0>:d    0:w               {Compacted}
        mul (8|M0)               r42.0<1>:f    r38.0<1;1,0>:f    r41.0<1;1,0>:f   {Compacted,I@2}
        math.inv (8|M0)          r42.0<1>:f    r42.0<1;1,0>:f                   {@1,$0}
(f0.0)  sel (8|M0)               r44.0<1>:uw   r43.0<0;1,0>:uw   0x0:uw             
        mul (8|M0)               acc1.0<1>:f   r42.0<1;1,0>:f    acc0.0<1;1,0>:f  {$0.dst}
        or (8|M0)     (ne)f0.0   null<1>:uw    r44.0<1;1,0>:uw   r45.0<1;1,0>:uw  {I@1}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r41.0<1;1,0>:f   {Compacted}
(W)     not (1|M0)               f0.0<1>:uw    f0.0<0;1,0>:uw                   {Compacted}
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:f     acc0.0<1;1,0>:f   r38.0<1;1,0>:f   {I@1}
(~f0.0) sel (8|M0)               r22.0<1>:f    acc1.0<1;1,0>:f   1.0:f              
        goto (8|M0)                          L3728                  L3760                
L3728:
        join (8|M0)                          L3760                                
L3744:
        mov (8|M0)               r22.0<1>:f    qnan(0x3FFFFF):f                              
L3760:
        join (8|M0)                          L3912                                
L3776:
        add (8|M0)               acc0.0<1>:f   r22.0<1;1,0>:f    1.0:f               {Compacted,F@1}
        add (8|M0)               acc1.0<1>:f   r19.0<1;1,0>:f    1.0:f               {Compacted}
        mul (8|M0)               r3.0<1>:f     r23.0<1;1,0>:f    acc0.0<1;1,0>:f 
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        mul (8|M0)               r2.0<1>:f     r17.0<1;1,0>:f    acc1.0<1;1,0>:f 
        mov (8|M0)               r6.0<2>:hf    r3.0<1;1,0>:f                    {F@2}
        shl (8|M0)               r7.0<1>:d     r16.0<1;1,0>:d    2:w               {Compacted}
        mov (8|M0)               r4.0<2>:hf    r2.0<1;1,0>:f                    {F@2}
        mov (8|M0)               r4.1<2>:uw    r6.0<2;1,0>:uw                   {A@1}
        send.ugm (8|M0)          null     r7      r4:1    a0.0        0x22000504           {ExBSO,A@1,$1} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L3912:
        join (8|M0)                          L3928                                
L3928:
(W)     mov (8|M0)               r127.0<1>:f   r9.0<1;1,0>:f                    {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L3952:
(W)     mov (16|M0)              null<1>:ud    0xAB1E4265:ud                             
(W)     mov (16|M0)              null<1>:ud    0x474E0747:ud                             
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
