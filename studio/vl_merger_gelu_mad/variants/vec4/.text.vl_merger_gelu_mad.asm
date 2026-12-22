// Variant vec4: four floats a work-item with 128-bit loads and stores, the tail below count value by value; ocloc output of a throwaway .cl, not hand-edited.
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
(W)     mov (8|M0)               r26.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     shl (1|M0)               r2.0<1>:d     r26.1<0;1,0>:d    8:w               {Compacted,A@1}
        add3 (8|M0)              r27.0<1>:d    r2.0<0;0>:d       r1.0<1;0>:uw      r4.0<0>:d        {I@1}
        shl (8|M0)               r30.0<1>:d    r27.0<1;1,0>:d    2:w               {Compacted,I@1}
        sync.nop                             null                             {Compacted,$2.dst}
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r30.0<1;1,0>:ud   r5.0<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L8992                  L8992                
L376:
        add (8|M0)               r2.0<1>:d     r30.0<1;1,0>:d    4:w               {Compacted}
(W)     mov (1|M0)               r4.3<1>:ud    0x3F000000:ud                             
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r2.0<1;1,0>:ud    r5.0<0;1,0>:ud   {I@2}
(W)     mov (1|M0)               r4.4<1>:ud    0x3E2AAAAA:ud                             
(W)     mov (1|M0)               r4.5<1>:ud    0x3D2AA9C1:ud                             
(W)     mov (1|M0)               r4.6<1>:ud    0x3C088908:ud                             
(W)     mov (1|M0)               r4.7<1>:ud    0x39506967:ud                             
(W)     mov (1|M0)               r5.3<1>:f     0x3AB743CE:f                              
(W)     mov (1|M0)               r5.4<1>:f     0xB5BFBE8E:f                              
(W)     mov (1|M0)               r31.0<1>:f    0xBF317200:f                              
(W)     mov (1|M0)               r5.5<1>:f     1.442695e+00:f                              
(W)     mov (1|M0)               r5.6<1>:f     0x3E2AAAAB:f                              
(W)     mov (1|M0)               r31.1<1>:f    0.044715:f                              
(W)     mov (1|M0)               r5.7<1>:f     1.0:f                               {Compacted}
(f0.1)  goto (8|M0)                          L7232                  L7232                
L600:
(W)     mov (1|M0)               a0.0<1>:ud    r5.1<0;1,0>:d                    {A@1}
        shl (8|M0)               r50.0<1>:d    r27.0<1;1,0>:d    4:w               {Compacted}
        send.ugm (8|M0)          r6       r50     null:0  a0.0        0x22403500           {ExBSO,A@1,$3} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        mul (8|M0)               acc0.0<1>:f   r6.0<1;1,0>:f     r6.0<1;1,0>:f    {Compacted,$3.dst}
        mul (8|M0)               acc1.0<1>:f   r6.0<1;1,0>:f     7.978846e-01:f              
        mad (8|M0)               r22.0<1>:f    r5.7<0;0>:f       acc0.0<1;0>:f     r31.1<0>:f       {F@3}
        mul (8|M0)               acc2.0<1>:f   r7.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted}
        mul (8|M0)               r51.0<1>:f    acc1.0<1;1,0>:f   r22.0<1;1,0>:f   {Compacted,F@2}
        mul (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     r8.0<1;1,0>:f    {Compacted}
        mul (8|M0)               acc1.0<1>:f   r9.0<1;1,0>:f     r9.0<1;1,0>:f    {Compacted}
        cmp (8|M0)    (eq)f0.0   null<1>:f     r51.0<1;1,0>:f    r51.0<1;1,0>:f   {Compacted,F@3}
        mul (8|M0)               acc3.0<1>:f   r7.0<1;1,0>:f     7.978846e-01:f              
        mul (8|M0)               r12.0<1>:f    r8.0<1;1,0>:f     7.978846e-01:f              
        mul (8|M0)               r13.0<1>:f    r9.0<1;1,0>:f     7.978846e-01:f              
        mad (8|M0)               r23.0<1>:f    r5.7<0;0>:f       acc2.0<1;0>:f     r31.1<0>:f      
        mad (8|M0)               acc0.0<1>:f   r5.7<0;0>:f       acc0.0<1;0>:f     r31.1<0>:f      
        mad (8|M0)               acc1.0<1>:f   r5.7<0;0>:f       acc1.0<1;0>:f     r31.1<0>:f      
        mul (8|M0)               r52.0<1>:f    r6.0<1;1,0>:f     0.5:f               {Compacted}
        mul (8|M0)               r53.0<1>:f    r7.0<1;1,0>:f     0.5:f               {Compacted}
        mul (8|M0)               r56.0<1>:f    r8.0<1;1,0>:f     0.5:f               {Compacted}
        mul (8|M0)               r57.0<1>:f    r9.0<1;1,0>:f     0.5:f               {Compacted}
        mul (8|M0)               r54.0<1>:f    acc3.0<1;1,0>:f   r23.0<1;1,0>:f   {Compacted,F@7}
        mul (8|M0)               r55.0<1>:f    r12.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mul (8|M0)               r58.0<1>:f    r13.0<1;1,0>:f    acc1.0<1;1,0>:f 
(f0.0)  goto (8|M0)                          L936                  L936                
L904:
        mov (8|M0)               r51.0<1>:f    qnan(0x3FFFFF):f                              
        goto (8|M0)                          L936                  L2408                
L936:
        join (8|M0)                          L2408                                
L952:
        cmp (8|M0)    (lt)f1.1   null<1>:f     (abs)r51.0<1;1,0>:f  9.227935e-04:f            {F@1}
(f1.1)  goto (8|M0)                          L2408                  L2408                
L984:
        cmp (8|M0)    (lt)f1.0   null<1>:f     (abs)r51.0<1;1,0>:f  0x3EACB527:f           
(f1.0)  goto (8|M0)                          L1664                  L1664                
L1016:
        cmp (8|M0)    (lt)f0.1   null<1>:f     (abs)r51.0<1;1,0>:f  0x41987E0C:f           
(f0.1)  goto (8|M0)                          L1112                  L1112                
L1048:
        cmp (8|M0)    (gt)f0.0   null<1>:f     r51.0<1;1,0>:f    0.0:f               {I@6}
(W)     mov (1|M0)               r2.0<1>:ud    0x3F800000:ud                             
(f0.0)  sel (8|M0)               r51.0<1>:f    r2.0<0;1,0>:f     -1.0:f               {I@1}
        goto (8|M0)                          L1112                  L2408                
L1112:
        join (8|M0)                          L1664                                
L1128:
        mul (8|M0)               acc0.0<1>:f   r51.0<1;1,0>:f    2.0:f               {Compacted,F@1}
(W)     mov (1|M0)               r42.0<1>:uw   0x1:uw                             
        mad (8|M0)               acc1.0<1>:f   r4.3<0;0>:f       acc0.0<1;0>:f     r5.5<0>:f       
        cmp (8|M0)    (lt)f0.0   null<1>:f     acc0.0<1;1,0>:f   -105.0:f              
        rndd (8|M0)              acc1.0<1>:f   acc1.0<1;1,0>:f                 
        cmp (8|M0)    (gt)f1.1   null<1>:f     acc0.0<1;1,0>:f   105.0:f              
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r31.0<0>:f      
        add (8|M0)               r34.0<1>:f    acc1.0<1;1,0>:f   0.0:f               {Compacted}
        mad (8|M0)               r15.0<1>:f    acc0.0<1;0>:f     acc1.0<1;0>:f     r5.4<0>:f       
        math.exp (8|M0)          r35.0<1>:f    r34.0<1;1,0>:f                   {@2,$4}
        mad (8|M0)               acc0.0<1>:f   r5.3<0;0>:f       r15.0<1;0>:f      r4.7<0>:f        {F@1}
        mul (8|M0)               r22.0<1>:f    r15.0<1;1,0>:f    r15.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   r4.6<0;0>:f       acc0.0<1;0>:f     r15.0<1>:f       {Compacted}
(W)     mov (1|M0)               r39.0<1>:ud   0x4F800000:ud                             
        mad (8|M0)               acc0.0<1>:f   r4.5<0;0>:f       acc0.0<1;0>:f     r15.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r4.4<0;0>:f       acc0.0<1;0>:f     r15.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r4.3<0;0>:f       acc0.0<1;0>:f     r15.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r15.0<1;0>:f      acc0.0<1;0>:f     r22.0<1>:f       {Compacted,F@5}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        mul (8|M0)               r35.0<1>:f    r35.0<1;1,0>:f    acc0.0<1;1,0>:f  {$4.dst}
(f0.0)  mov (8|M0)               r35.0<1>:ud   0x0:ud                              {F@1}
(f1.1)  mov (8|M0)               r35.0<1>:ud   0x7F800000:ud                             
        add (8|M0)               r37.0<1>:f    r35.0<1;1,0>:f    1.0:f               {Compacted,I@1}
        add (8|M0)               acc0.0<1>:f   r35.0<1;1,0>:f    -1.0:f               {Compacted}
        and (8|M0)    (eq)f1.1   r38.0<1>:d    r37.0<1;1,0>:d    2139095040:d               {F@2}
        and (8|M0)    (eq)f0.1   null<1>:d     r37.0<1;1,0>:d    8388607:d              
        cmp (8|M0)    (eq)f0.0   null<1>:d     r38.0<1;1,0>:d    0:w               {Compacted,I@2}
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r38.0<1;1,0>:ud   0x64000000:ud             
(f0.1)  sel (8|M0)               r44.0<1>:uw   r42.0<0;1,0>:uw   0x0:uw             
(f1.1)  sel (8|M0)               r40.0<1>:f    r39.0<0;1,0>:f    1.0:f              
(f0.0)  sel (8|M0)               r43.0<1>:uw   r42.0<0;1,0>:uw   0x0:uw             
(f1.0)  mov (8|M0)               r40.0<1>:ud   0x2F800000:ud                              {F@1}
        or (8|M0)     (ne)f0.0   null<1>:uw    r43.0<1;1,0>:uw   r44.0<1;1,0>:uw  {I@2}
        mul (8|M0)               r41.0<1>:f    r37.0<1;1,0>:f    r40.0<1;1,0>:f   {Compacted,I@2}
        math.inv (8|M0)          r41.0<1>:f    r41.0<1;1,0>:f                   {@1,$5}
(W)     not (1|M0)               f0.0<1>:uw    f0.0<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r41.0<1;1,0>:f    acc0.0<1;1,0>:f  {$5.dst}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r40.0<1;1,0>:f   {Compacted}
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:f     acc0.0<1;1,0>:f   r37.0<1;1,0>:f   {I@1}
(~f0.0) sel (8|M0)               r51.0<1>:f    acc1.0<1;1,0>:f   1.0:f              
        goto (8|M0)                          L1664                  L2408                
L1664:
        join (8|M0)                          L2408                                
L1680:
        mad (8|M0)               acc0.0<1>:f   r4.3<0;0>:f       (abs)r51.0<1;0>:f  r5.5<0>:f       {F@1}
        cmp (8|M0)    (ge)f0.0   null<1>:f     r51.0<1;1,0>:f    0.0:f               {Compacted}
        rndd (8|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f                 
        cmp (8|M0)    (le)f1.1   null<1>:f     r51.0<1;1,0>:f    0.0:f              
        mad (8|M0)               acc1.0<1>:f   (abs)r51.0<1;0>:f  acc0.0<1;0>:f    r31.0<0>:f      
(W)     mov (1|M0)               r35.0<1>:ud   0xC0000000:ud                             
        mad (8|M0)               r19.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r5.4<0>:f       
(f0.0)  sel (8|M0)               acc1.0<1>:f   r35.0<0;1,0>:f    2.0:f               {I@1}
        mad (8|M0)               acc2.0<1>:f   r5.3<0;0>:f       r19.0<1;0>:f      r4.7<0>:f        {F@2}
(f1.1)  sel (8|M0)               acc3.0<1>:f   r35.0<0;1,0>:f    2.0:f              
        mad (8|M0)               acc2.0<1>:f   r4.6<0;0>:f       acc2.0<1;0>:f     r19.0<1>:f       {Compacted}
        add (8|M0)               r36.0<1>:f    acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   r4.5<0;0>:f       acc2.0<1;0>:f     r19.0<1>:f       {Compacted}
        add (8|M0)               r39.0<1>:f    acc3.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   r4.4<0;0>:f       acc1.0<1;0>:f     r19.0<1>:f       {Compacted}
        math.exp (8|M0)          r37.0<1>:f    r36.0<1;1,0>:f                   {@4,$6}
        mad (8|M0)               acc0.0<1>:f   r4.3<0;0>:f       acc0.0<1;0>:f     r19.0<1>:f       {Compacted}
        math.exp (8|M0)          r40.0<1>:f    r39.0<1;1,0>:f                   {@3,$7}
        mul (8|M0)               acc0.0<1>:f   r19.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mul (8|M0)               acc1.0<1>:f   r51.0<1;1,0>:f    r51.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   r19.0<1;0>:f      acc0.0<1;0>:f     r19.0<1>:f       {Compacted}
(W)     mov (1|M0)               r47.0<1>:uw   0x1:uw                             
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
(W)     mov (1|M0)               r44.0<1>:ud   0x4F800000:ud                             
        mul (8|M0)               r37.0<1>:f    r37.0<1;1,0>:f    acc0.0<1;1,0>:f  {$6.dst}
        mul (8|M0)               r40.0<1>:f    r40.0<1;1,0>:f    acc0.0<1;1,0>:f  {$7.dst}
        math.inv (8|M0)          r38.0<1>:f    r37.0<1;1,0>:f                   {@2,$8}
        mul (8|M0)               r8.0<1>:f     r51.0<1;1,0>:f    acc1.0<1;1,0>:f 
        math.inv (8|M0)          r41.0<1>:f    r40.0<1;1,0>:f                   {@2,$9}
(~f0.0) mov (8|M0)               r37.0<1>:ud   r38.0<1;1,0>:ud                  {$8.dst}
(~f1.1) mov (8|M0)               r40.0<1>:ud   r41.0<1;1,0>:ud                  {$9.dst}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r8.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               acc2.0<1>:f   r37.0<1;1,0>:f    r40.0<1;1,0>:f   {Compacted,A@1}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   8.333334e-03:f              
        mul (8|M0)               r42.0<1>:f    acc2.0<1;1,0>:f   2.0:f               {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc1.0<1;0>:f     r8.0<1;0>:f       r5.6<0>:f        {Compacted}
        and (8|M0)    (eq)f1.0   r43.0<1>:d    r42.0<1;1,0>:d    2139095040:d               {F@2}
        and (8|M0)    (eq)f0.0   null<1>:d     r42.0<1;1,0>:d    8388607:d              
        add (8|M0)               acc0.0<1>:f   r51.0<1;1,0>:f    acc0.0<1;1,0>:f 
        cmp (8|M0)    (eq)f1.1   null<1>:d     r43.0<1;1,0>:d    0:w               {I@2}
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r43.0<1;1,0>:ud   0x64000000:ud             
(f0.0)  sel (8|M0)               r49.0<1>:uw   r47.0<0;1,0>:uw   0x0:uw             
(f1.0)  sel (8|M0)               r45.0<1>:f    r44.0<0;1,0>:f    1.0:f              
(f1.1)  sel (8|M0)               r48.0<1>:uw   r47.0<0;1,0>:uw   0x0:uw             
(f0.1)  mov (8|M0)               r45.0<1>:ud   0x2F800000:ud                              {F@1}
        or (8|M0)     (ne)f1.1   null<1>:uw    r48.0<1;1,0>:uw   r49.0<1;1,0>:uw  {I@2}
        mul (8|M0)               r46.0<1>:f    r42.0<1;1,0>:f    r45.0<1;1,0>:f   {Compacted,I@2}
        math.inv (8|M0)          r46.0<1>:f    r46.0<1;1,0>:f                   {@1,$10}
(W)     not (1|M0)               f1.1<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r46.0<1;1,0>:f    acc0.0<1;1,0>:f  {$10.dst}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r45.0<1;1,0>:f   {Compacted}
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     acc0.0<1;1,0>:f   r42.0<1;1,0>:f   {I@1}
(~f1.1) sel (8|M0)               r51.0<1>:f    acc1.0<1;1,0>:f   1.0:f              
L2408:
        join (8|M0)                          L7232                                
L2424:
        cmp (8|M0)    (eq)f0.0   null<1>:f     r54.0<1;1,0>:f    r54.0<1;1,0>:f   {Compacted}
(f0.0)  goto (8|M0)                          L2480                  L2480                
L2448:
        mov (8|M0)               r54.0<1>:f    qnan(0x3FFFFF):f                              
        goto (8|M0)                          L2480                  L3968                
L2480:
        join (8|M0)                          L3968                                
L2496:
        cmp (8|M0)    (lt)f1.1   null<1>:f     (abs)r54.0<1;1,0>:f  9.227935e-04:f            {F@1}
(f1.1)  goto (8|M0)                          L3968                  L3968                
L2528:
        cmp (8|M0)    (lt)f1.0   null<1>:f     (abs)r54.0<1;1,0>:f  0x3EACB527:f           
(f1.0)  goto (8|M0)                          L3216                  L3216                
L2560:
        cmp (8|M0)    (lt)f0.1   null<1>:f     (abs)r54.0<1;1,0>:f  0x41987E0C:f           
(f0.1)  goto (8|M0)                          L2656                  L2656                
L2592:
        cmp (8|M0)    (gt)f0.1   null<1>:f     r54.0<1;1,0>:f    0.0:f               {I@1}
(W)     mov (1|M0)               r2.0<1>:ud    0x3F800000:ud                             
(f0.1)  sel (8|M0)               r54.0<1>:f    r2.0<0;1,0>:f     -1.0:f               {I@1}
        goto (8|M0)                          L2656                  L3968                
L2656:
        join (8|M0)                          L3216                                
L2672:
        mul (8|M0)               acc0.0<1>:f   r54.0<1;1,0>:f    2.0:f               {Compacted,F@1}
(W)     mov (1|M0)               r39.0<1>:ud   0x4F800000:ud                             
        mad (8|M0)               acc1.0<1>:f   r4.3<0;0>:f       acc0.0<1;0>:f     r5.5<0>:f       
        cmp (8|M0)    (lt)f0.0   null<1>:f     acc0.0<1;1,0>:f   -105.0:f              
        rndd (8|M0)              acc1.0<1>:f   acc1.0<1;1,0>:f                 
        cmp (8|M0)    (gt)f1.1   null<1>:f     acc0.0<1;1,0>:f   105.0:f              
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r31.0<0>:f      
        add (8|M0)               r34.0<1>:f    acc1.0<1;1,0>:f   0.0:f               {Compacted}
        mad (8|M0)               r15.0<1>:f    acc0.0<1;0>:f     acc1.0<1;0>:f     r5.4<0>:f       
        math.exp (8|M0)          r35.0<1>:f    r34.0<1;1,0>:f                   {@2,$11}
        mad (8|M0)               acc0.0<1>:f   r5.3<0;0>:f       r15.0<1;0>:f      r4.7<0>:f        {F@1}
        mul (8|M0)               r22.0<1>:f    r15.0<1;1,0>:f    r15.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   r4.6<0;0>:f       acc0.0<1;0>:f     r15.0<1>:f       {Compacted}
(W)     mov (1|M0)               r42.0<1>:uw   0x1:uw                             
        mad (8|M0)               acc0.0<1>:f   r4.5<0;0>:f       acc0.0<1;0>:f     r15.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r4.4<0;0>:f       acc0.0<1;0>:f     r15.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r4.3<0;0>:f       acc0.0<1;0>:f     r15.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r15.0<1;0>:f      acc0.0<1;0>:f     r22.0<1>:f       {Compacted,F@5}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        mul (8|M0)               r35.0<1>:f    r35.0<1;1,0>:f    acc0.0<1;1,0>:f  {$11.dst}
(f0.0)  mov (8|M0)               r35.0<1>:ud   0x0:ud                              {F@1}
(f1.1)  mov (8|M0)               r35.0<1>:ud   0x7F800000:ud                             
        add (8|M0)               r37.0<1>:f    r35.0<1;1,0>:f    1.0:f               {Compacted,I@1}
        add (8|M0)               acc0.0<1>:f   r35.0<1;1,0>:f    -1.0:f               {Compacted}
        and (8|M0)    (eq)f0.0   r38.0<1>:d    r37.0<1;1,0>:d    2139095040:d               {F@2}
        and (8|M0)    (eq)f1.1   null<1>:d     r37.0<1;1,0>:d    8388607:d              
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r38.0<1;1,0>:ud   0x64000000:ud              {I@2}
(f0.0)  sel (8|M0)               r40.0<1>:f    r39.0<0;1,0>:f    1.0:f              
(f1.1)  sel (8|M0)               r44.0<1>:uw   r42.0<0;1,0>:uw   0x0:uw             
(f1.0)  mov (8|M0)               r40.0<1>:ud   0x2F800000:ud                              {F@1}
        cmp (8|M0)    (eq)f1.0   null<1>:d     r38.0<1;1,0>:d    0:w              
        mul (8|M0)               r41.0<1>:f    r37.0<1;1,0>:f    r40.0<1;1,0>:f   {Compacted,I@2}
        math.inv (8|M0)          r41.0<1>:f    r41.0<1;1,0>:f                   {@1,$12}
(f1.0)  sel (8|M0)               r43.0<1>:uw   r42.0<0;1,0>:uw   0x0:uw             
        mul (8|M0)               acc1.0<1>:f   r41.0<1;1,0>:f    acc0.0<1;1,0>:f  {$12.dst}
        or (8|M0)     (ne)f1.0   null<1>:uw    r43.0<1;1,0>:uw   r44.0<1;1,0>:uw  {I@1}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r40.0<1;1,0>:f   {Compacted}
(W)     not (1|M0)               f1.0<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:f     acc0.0<1;1,0>:f   r37.0<1;1,0>:f   {I@1}
(~f1.0) sel (8|M0)               r54.0<1>:f    acc1.0<1;1,0>:f   1.0:f              
        goto (8|M0)                          L3216                  L3968                
L3216:
        join (8|M0)                          L3968                                
L3232:
        mad (8|M0)               acc0.0<1>:f   r4.3<0;0>:f       (abs)r54.0<1;0>:f  r5.5<0>:f       {F@1}
        cmp (8|M0)    (ge)f1.0   null<1>:f     r54.0<1;1,0>:f    0.0:f              
        rndd (8|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f                 
        cmp (8|M0)    (le)f0.1   null<1>:f     r54.0<1;1,0>:f    0.0:f              
        mad (8|M0)               acc1.0<1>:f   (abs)r54.0<1;0>:f  acc0.0<1;0>:f    r31.0<0>:f      
(W)     mov (1|M0)               r35.0<1>:ud   0xC0000000:ud                             
        mad (8|M0)               r19.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r5.4<0>:f       
(f1.0)  sel (8|M0)               acc1.0<1>:f   r35.0<0;1,0>:f    2.0:f               {I@1}
        mad (8|M0)               acc2.0<1>:f   r5.3<0;0>:f       r19.0<1;0>:f      r4.7<0>:f        {F@2}
(f0.1)  sel (8|M0)               acc3.0<1>:f   r35.0<0;1,0>:f    2.0:f              
        mad (8|M0)               acc2.0<1>:f   r4.6<0;0>:f       acc2.0<1;0>:f     r19.0<1>:f       {Compacted}
        add (8|M0)               r36.0<1>:f    acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   r4.5<0;0>:f       acc2.0<1;0>:f     r19.0<1>:f       {Compacted}
        add (8|M0)               r39.0<1>:f    acc3.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   r4.4<0;0>:f       acc1.0<1;0>:f     r19.0<1>:f       {Compacted}
        math.exp (8|M0)          r37.0<1>:f    r36.0<1;1,0>:f                   {@4,$13}
        mad (8|M0)               acc0.0<1>:f   r4.3<0;0>:f       acc0.0<1;0>:f     r19.0<1>:f       {Compacted}
        math.exp (8|M0)          r40.0<1>:f    r39.0<1;1,0>:f                   {@3,$14}
        mul (8|M0)               acc0.0<1>:f   r19.0<1;1,0>:f    acc0.0<1;1,0>:f 
(W)     mov (1|M0)               r44.0<1>:ud   0x4F800000:ud                             
        mad (8|M0)               acc0.0<1>:f   r19.0<1;0>:f      acc0.0<1;0>:f     r19.0<1>:f       {Compacted}
        mul (8|M0)               acc1.0<1>:f   r54.0<1;1,0>:f    r54.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
(W)     mov (1|M0)               r47.0<1>:uw   0x1:uw                             
        mul (8|M0)               r37.0<1>:f    r37.0<1;1,0>:f    acc0.0<1;1,0>:f  {$13.dst}
        mul (8|M0)               r40.0<1>:f    r40.0<1;1,0>:f    acc0.0<1;1,0>:f  {$14.dst}
        math.inv (8|M0)          r38.0<1>:f    r37.0<1;1,0>:f                   {@2,$15}
        mul (8|M0)               r8.0<1>:f     r54.0<1;1,0>:f    acc1.0<1;1,0>:f 
        math.inv (8|M0)          r41.0<1>:f    r40.0<1;1,0>:f                   {@2,$0}
(~f1.0) mov (8|M0)               r37.0<1>:ud   r38.0<1;1,0>:ud                  {$15.dst}
(~f0.1) mov (8|M0)               r40.0<1>:ud   r41.0<1;1,0>:ud                  {$0.dst}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r8.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               acc2.0<1>:f   r37.0<1;1,0>:f    r40.0<1;1,0>:f   {Compacted,A@1}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   8.333334e-03:f              
        mul (8|M0)               r42.0<1>:f    acc2.0<1;1,0>:f   2.0:f               {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc1.0<1;0>:f     r8.0<1;0>:f       r5.6<0>:f        {Compacted}
        and (8|M0)    (eq)f1.1   r43.0<1>:d    r42.0<1;1,0>:d    2139095040:d               {F@2}
        and (8|M0)    (eq)f1.0   null<1>:d     r42.0<1;1,0>:d    8388607:d              
        add (8|M0)               acc0.0<1>:f   r54.0<1;1,0>:f    acc0.0<1;1,0>:f 
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r43.0<1;1,0>:ud   0x64000000:ud              {I@2}
(f1.1)  sel (8|M0)               r45.0<1>:f    r44.0<0;1,0>:f    1.0:f              
(f1.0)  sel (8|M0)               r49.0<1>:uw   r47.0<0;1,0>:uw   0x0:uw             
(f0.1)  mov (8|M0)               r45.0<1>:ud   0x2F800000:ud                              {F@1}
        cmp (8|M0)    (eq)f0.1   null<1>:d     r43.0<1;1,0>:d    0:w              
        mul (8|M0)               r46.0<1>:f    r42.0<1;1,0>:f    r45.0<1;1,0>:f   {Compacted,I@2}
        math.inv (8|M0)          r46.0<1>:f    r46.0<1;1,0>:f                   {@1,$2}
(f0.1)  sel (8|M0)               r48.0<1>:uw   r47.0<0;1,0>:uw   0x0:uw             
        mul (8|M0)               acc1.0<1>:f   r46.0<1;1,0>:f    acc0.0<1;1,0>:f  {$2.dst}
        or (8|M0)     (ne)f0.1   null<1>:uw    r48.0<1;1,0>:uw   r49.0<1;1,0>:uw  {I@1}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r45.0<1;1,0>:f   {Compacted}
(W)     not (1|M0)               f0.1<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
(f0.1)  cmp (8|M0)    (eq)f0.1   null<1>:f     acc0.0<1;1,0>:f   r42.0<1;1,0>:f   {I@1}
(~f0.1) sel (8|M0)               r54.0<1>:f    acc1.0<1;1,0>:f   1.0:f              
L3968:
        join (8|M0)                          L7232                                
L3984:
        cmp (8|M0)    (eq)f0.0   null<1>:f     r55.0<1;1,0>:f    r55.0<1;1,0>:f   {Compacted}
(f0.0)  goto (8|M0)                          L4040                  L4040                
L4008:
        mov (8|M0)               r55.0<1>:f    qnan(0x3FFFFF):f                              
        goto (8|M0)                          L4040                  L5512                
L4040:
        join (8|M0)                          L5512                                
L4056:
        cmp (8|M0)    (lt)f1.1   null<1>:f     (abs)r55.0<1;1,0>:f  9.227935e-04:f            {F@1}
(f1.1)  goto (8|M0)                          L5512                  L5512                
L4088:
        cmp (8|M0)    (lt)f1.0   null<1>:f     (abs)r55.0<1;1,0>:f  0x3EACB527:f           
(f1.0)  goto (8|M0)                          L4768                  L4768                
L4120:
        cmp (8|M0)    (lt)f0.1   null<1>:f     (abs)r55.0<1;1,0>:f  0x41987E0C:f           
(f0.1)  goto (8|M0)                          L4216                  L4216                
L4152:
        cmp (8|M0)    (gt)f1.0   null<1>:f     r55.0<1;1,0>:f    0.0:f               {I@2}
(W)     mov (1|M0)               r2.0<1>:ud    0x3F800000:ud                             
(f1.0)  sel (8|M0)               r55.0<1>:f    r2.0<0;1,0>:f     -1.0:f               {I@1}
        goto (8|M0)                          L4216                  L5512                
L4216:
        join (8|M0)                          L4768                                
L4232:
        mul (8|M0)               acc0.0<1>:f   r55.0<1;1,0>:f    2.0:f               {Compacted,F@1}
(W)     mov (1|M0)               r39.0<1>:ud   0x4F800000:ud                             
        mad (8|M0)               acc1.0<1>:f   r4.3<0;0>:f       acc0.0<1;0>:f     r5.5<0>:f       
        cmp (8|M0)    (lt)f0.0   null<1>:f     acc0.0<1;1,0>:f   -105.0:f              
        rndd (8|M0)              acc1.0<1>:f   acc1.0<1;1,0>:f                 
        cmp (8|M0)    (gt)f1.1   null<1>:f     acc0.0<1;1,0>:f   105.0:f              
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r31.0<0>:f      
        add (8|M0)               r34.0<1>:f    acc1.0<1;1,0>:f   0.0:f               {Compacted}
        mad (8|M0)               r15.0<1>:f    acc0.0<1;0>:f     acc1.0<1;0>:f     r5.4<0>:f       
        math.exp (8|M0)          r35.0<1>:f    r34.0<1;1,0>:f                   {@2,$3}
        mad (8|M0)               acc0.0<1>:f   r5.3<0;0>:f       r15.0<1;0>:f      r4.7<0>:f        {F@1}
        mul (8|M0)               r22.0<1>:f    r15.0<1;1,0>:f    r15.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   r4.6<0;0>:f       acc0.0<1;0>:f     r15.0<1>:f       {Compacted}
(W)     mov (1|M0)               r42.0<1>:uw   0x1:uw                             
        mad (8|M0)               acc0.0<1>:f   r4.5<0;0>:f       acc0.0<1;0>:f     r15.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r4.4<0;0>:f       acc0.0<1;0>:f     r15.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r4.3<0;0>:f       acc0.0<1;0>:f     r15.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r15.0<1;0>:f      acc0.0<1;0>:f     r22.0<1>:f       {Compacted,F@5}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        mul (8|M0)               r35.0<1>:f    r35.0<1;1,0>:f    acc0.0<1;1,0>:f  {$3.dst}
(f0.0)  mov (8|M0)               r35.0<1>:ud   0x0:ud                              {F@1}
(f1.1)  mov (8|M0)               r35.0<1>:ud   0x7F800000:ud                             
        add (8|M0)               r37.0<1>:f    r35.0<1;1,0>:f    1.0:f               {Compacted,I@1}
        add (8|M0)               acc0.0<1>:f   r35.0<1;1,0>:f    -1.0:f               {Compacted}
        and (8|M0)    (eq)f0.1   r38.0<1>:d    r37.0<1;1,0>:d    2139095040:d               {F@2}
(f0.1)  sel (8|M0)               r40.0<1>:f    r39.0<0;1,0>:f    1.0:f              
        cmp (8|M0)    (eq)f0.0   null<1>:d     r38.0<1;1,0>:d    0:w               {Compacted,I@1}
        and (8|M0)    (eq)f0.1   null<1>:d     r37.0<1;1,0>:d    8388607:d               {F@1}
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r38.0<1;1,0>:ud   0x64000000:ud             
(f0.0)  sel (8|M0)               r43.0<1>:uw   r42.0<0;1,0>:uw   0x0:uw             
(f0.1)  sel (8|M0)               r44.0<1>:uw   r42.0<0;1,0>:uw   0x0:uw             
(f1.0)  mov (8|M0)               r40.0<1>:ud   0x2F800000:ud                             
        or (8|M0)     (ne)f0.0   null<1>:uw    r43.0<1;1,0>:uw   r44.0<1;1,0>:uw  {I@2}
        mul (8|M0)               r41.0<1>:f    r37.0<1;1,0>:f    r40.0<1;1,0>:f   {Compacted,I@2}
        math.inv (8|M0)          r41.0<1>:f    r41.0<1;1,0>:f                   {@1,$4}
(W)     not (1|M0)               f0.0<1>:uw    f0.0<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r41.0<1;1,0>:f    acc0.0<1;1,0>:f  {$4.dst}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r40.0<1;1,0>:f   {Compacted}
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:f     acc0.0<1;1,0>:f   r37.0<1;1,0>:f   {I@1}
(~f0.0) sel (8|M0)               r55.0<1>:f    acc1.0<1;1,0>:f   1.0:f              
        goto (8|M0)                          L4768                  L5512                
L4768:
        join (8|M0)                          L5512                                
L4784:
        mad (8|M0)               acc0.0<1>:f   r4.3<0;0>:f       (abs)r55.0<1;0>:f  r5.5<0>:f       {F@1}
        cmp (8|M0)    (ge)f0.0   null<1>:f     r55.0<1;1,0>:f    0.0:f               {Compacted}
        rndd (8|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f                 
        cmp (8|M0)    (le)f1.1   null<1>:f     r55.0<1;1,0>:f    0.0:f              
        mad (8|M0)               acc1.0<1>:f   (abs)r55.0<1;0>:f  acc0.0<1;0>:f    r31.0<0>:f      
(W)     mov (1|M0)               r35.0<1>:ud   0xC0000000:ud                             
        mad (8|M0)               r19.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r5.4<0>:f       
(f0.0)  sel (8|M0)               acc1.0<1>:f   r35.0<0;1,0>:f    2.0:f               {I@1}
        mad (8|M0)               acc2.0<1>:f   r5.3<0;0>:f       r19.0<1;0>:f      r4.7<0>:f        {F@2}
(f1.1)  sel (8|M0)               acc3.0<1>:f   r35.0<0;1,0>:f    2.0:f              
        mad (8|M0)               acc2.0<1>:f   r4.6<0;0>:f       acc2.0<1;0>:f     r19.0<1>:f       {Compacted}
        add (8|M0)               r36.0<1>:f    acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   r4.5<0;0>:f       acc2.0<1;0>:f     r19.0<1>:f       {Compacted}
        add (8|M0)               r39.0<1>:f    acc3.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   r4.4<0;0>:f       acc1.0<1;0>:f     r19.0<1>:f       {Compacted}
        math.exp (8|M0)          r37.0<1>:f    r36.0<1;1,0>:f                   {@4,$5}
        mad (8|M0)               acc0.0<1>:f   r4.3<0;0>:f       acc0.0<1;0>:f     r19.0<1>:f       {Compacted}
        math.exp (8|M0)          r40.0<1>:f    r39.0<1;1,0>:f                   {@3,$6}
        mul (8|M0)               acc0.0<1>:f   r19.0<1;1,0>:f    acc0.0<1;1,0>:f 
(W)     mov (1|M0)               r44.0<1>:ud   0x4F800000:ud                             
        mad (8|M0)               acc0.0<1>:f   r19.0<1;0>:f      acc0.0<1;0>:f     r19.0<1>:f       {Compacted}
        mul (8|M0)               acc1.0<1>:f   r55.0<1;1,0>:f    r55.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
(W)     mov (1|M0)               r47.0<1>:uw   0x1:uw                             
        mul (8|M0)               r37.0<1>:f    r37.0<1;1,0>:f    acc0.0<1;1,0>:f  {$5.dst}
        mul (8|M0)               r40.0<1>:f    r40.0<1;1,0>:f    acc0.0<1;1,0>:f  {$6.dst}
        math.inv (8|M0)          r38.0<1>:f    r37.0<1;1,0>:f                   {@2,$7}
        mul (8|M0)               r8.0<1>:f     r55.0<1;1,0>:f    acc1.0<1;1,0>:f 
        math.inv (8|M0)          r41.0<1>:f    r40.0<1;1,0>:f                   {@2,$8}
(~f0.0) mov (8|M0)               r37.0<1>:ud   r38.0<1;1,0>:ud                  {$7.dst}
(~f1.1) mov (8|M0)               r40.0<1>:ud   r41.0<1;1,0>:ud                  {$8.dst}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r8.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               acc2.0<1>:f   r37.0<1;1,0>:f    r40.0<1;1,0>:f   {Compacted,A@1}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   8.333334e-03:f              
        mul (8|M0)               r42.0<1>:f    acc2.0<1;1,0>:f   2.0:f               {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc1.0<1;0>:f     r8.0<1;0>:f       r5.6<0>:f        {Compacted}
        and (8|M0)    (eq)f0.0   r43.0<1>:d    r42.0<1;1,0>:d    2139095040:d               {F@2}
        add (8|M0)               acc0.0<1>:f   r55.0<1;1,0>:f    acc0.0<1;1,0>:f 
(f0.0)  sel (8|M0)               r45.0<1>:f    r44.0<0;1,0>:f    1.0:f              
        cmp (8|M0)    (eq)f1.1   null<1>:d     r43.0<1;1,0>:d    0:w               {I@1}
        and (8|M0)    (eq)f0.0   null<1>:d     r42.0<1;1,0>:d    8388607:d               {F@1}
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r43.0<1;1,0>:ud   0x64000000:ud             
(f1.1)  sel (8|M0)               r48.0<1>:uw   r47.0<0;1,0>:uw   0x0:uw             
(f0.0)  sel (8|M0)               r49.0<1>:uw   r47.0<0;1,0>:uw   0x0:uw             
(f0.1)  mov (8|M0)               r45.0<1>:ud   0x2F800000:ud                             
        or (8|M0)     (ne)f1.1   null<1>:uw    r48.0<1;1,0>:uw   r49.0<1;1,0>:uw  {I@2}
        mul (8|M0)               r46.0<1>:f    r42.0<1;1,0>:f    r45.0<1;1,0>:f   {Compacted,I@2}
        math.inv (8|M0)          r46.0<1>:f    r46.0<1;1,0>:f                   {@1,$9}
(W)     not (1|M0)               f1.1<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r46.0<1;1,0>:f    acc0.0<1;1,0>:f  {$9.dst}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r45.0<1;1,0>:f   {Compacted}
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     acc0.0<1;1,0>:f   r42.0<1;1,0>:f   {I@1}
(~f1.1) sel (8|M0)               r55.0<1>:f    acc1.0<1;1,0>:f   1.0:f              
L5512:
        join (8|M0)                          L7232                                
L5528:
        cmp (8|M0)    (eq)f0.0   null<1>:f     r58.0<1;1,0>:f    r58.0<1;1,0>:f   {Compacted}
(f0.0)  goto (8|M0)                          L5584                  L5584                
L5552:
        mov (8|M0)               r58.0<1>:f    qnan(0x3FFFFF):f                              
        goto (8|M0)                          L5584                  L7072                
L5584:
        join (8|M0)                          L7072                                
L5600:
        cmp (8|M0)    (lt)f1.1   null<1>:f     (abs)r58.0<1;1,0>:f  9.227935e-04:f            {F@1}
(f1.1)  goto (8|M0)                          L7072                  L7072                
L5632:
        cmp (8|M0)    (lt)f1.0   null<1>:f     (abs)r58.0<1;1,0>:f  0x3EACB527:f           
(f1.0)  goto (8|M0)                          L6320                  L6320                
L5664:
        cmp (8|M0)    (lt)f0.1   null<1>:f     (abs)r58.0<1;1,0>:f  0x41987E0C:f           
(f0.1)  goto (8|M0)                          L5760                  L5760                
L5696:
        cmp (8|M0)    (gt)f1.1   null<1>:f     r58.0<1;1,0>:f    0.0:f               {I@3}
(W)     mov (1|M0)               r2.0<1>:ud    0x3F800000:ud                             
(f1.1)  sel (8|M0)               r58.0<1>:f    r2.0<0;1,0>:f     -1.0:f               {I@1}
        goto (8|M0)                          L5760                  L7072                
L5760:
        join (8|M0)                          L6320                                
L5776:
        mul (8|M0)               acc0.0<1>:f   r58.0<1;1,0>:f    2.0:f               {Compacted,F@1}
(W)     mov (1|M0)               r39.0<1>:ud   0x4F800000:ud                             
        mad (8|M0)               acc1.0<1>:f   r4.3<0;0>:f       acc0.0<1;0>:f     r5.5<0>:f       
        cmp (8|M0)    (lt)f0.0   null<1>:f     acc0.0<1;1,0>:f   -105.0:f              
        rndd (8|M0)              acc1.0<1>:f   acc1.0<1;1,0>:f                 
        cmp (8|M0)    (gt)f1.1   null<1>:f     acc0.0<1;1,0>:f   105.0:f              
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r31.0<0>:f      
        add (8|M0)               r34.0<1>:f    acc1.0<1;1,0>:f   0.0:f               {Compacted}
        mad (8|M0)               r15.0<1>:f    acc0.0<1;0>:f     acc1.0<1;0>:f     r5.4<0>:f       
        math.exp (8|M0)          r35.0<1>:f    r34.0<1;1,0>:f                   {@2,$10}
        mad (8|M0)               acc0.0<1>:f   r5.3<0;0>:f       r15.0<1;0>:f      r4.7<0>:f        {F@1}
        mul (8|M0)               r22.0<1>:f    r15.0<1;1,0>:f    r15.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   r4.6<0;0>:f       acc0.0<1;0>:f     r15.0<1>:f       {Compacted}
(W)     mov (1|M0)               r42.0<1>:uw   0x1:uw                             
        mad (8|M0)               acc0.0<1>:f   r4.5<0;0>:f       acc0.0<1;0>:f     r15.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r4.4<0;0>:f       acc0.0<1;0>:f     r15.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r4.3<0;0>:f       acc0.0<1;0>:f     r15.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r15.0<1;0>:f      acc0.0<1;0>:f     r22.0<1>:f       {Compacted,F@5}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        mul (8|M0)               r35.0<1>:f    r35.0<1;1,0>:f    acc0.0<1;1,0>:f  {$10.dst}
(f0.0)  mov (8|M0)               r35.0<1>:ud   0x0:ud                              {F@1}
(f1.1)  mov (8|M0)               r35.0<1>:ud   0x7F800000:ud                             
        add (8|M0)               r37.0<1>:f    r35.0<1;1,0>:f    1.0:f               {Compacted,I@1}
        add (8|M0)               acc0.0<1>:f   r35.0<1;1,0>:f    -1.0:f               {Compacted}
        and (8|M0)    (eq)f1.0   r38.0<1>:d    r37.0<1;1,0>:d    2139095040:d               {F@2}
        and (8|M0)    (eq)f1.1   null<1>:d     r37.0<1;1,0>:d    8388607:d              
(f1.0)  sel (8|M0)               r40.0<1>:f    r39.0<0;1,0>:f    1.0:f              
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r38.0<1;1,0>:ud   0x64000000:ud              {A@1}
(f1.1)  sel (8|M0)               r44.0<1>:uw   r42.0<0;1,0>:uw   0x0:uw             
(f1.0)  mov (8|M0)               r40.0<1>:ud   0x2F800000:ud                             
        cmp (8|M0)    (eq)f1.0   null<1>:d     r38.0<1;1,0>:d    0:w              
        mul (8|M0)               r41.0<1>:f    r37.0<1;1,0>:f    r40.0<1;1,0>:f   {Compacted,I@2}
        math.inv (8|M0)          r41.0<1>:f    r41.0<1;1,0>:f                   {@1,$11}
(f1.0)  sel (8|M0)               r43.0<1>:uw   r42.0<0;1,0>:uw   0x0:uw             
        mul (8|M0)               acc1.0<1>:f   r41.0<1;1,0>:f    acc0.0<1;1,0>:f  {$11.dst}
        or (8|M0)     (ne)f1.0   null<1>:uw    r43.0<1;1,0>:uw   r44.0<1;1,0>:uw  {I@1}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r40.0<1;1,0>:f   {Compacted}
(W)     not (1|M0)               f1.0<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:f     acc0.0<1;1,0>:f   r37.0<1;1,0>:f   {I@1}
(~f1.0) sel (8|M0)               r58.0<1>:f    acc1.0<1;1,0>:f   1.0:f              
        goto (8|M0)                          L6320                  L7072                
L6320:
        join (8|M0)                          L7072                                
L6336:
        mad (8|M0)               acc0.0<1>:f   r4.3<0;0>:f       (abs)r58.0<1;0>:f  r5.5<0>:f       {F@1}
        cmp (8|M0)    (ge)f1.0   null<1>:f     r58.0<1;1,0>:f    0.0:f              
        rndd (8|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f                 
        cmp (8|M0)    (le)f0.1   null<1>:f     r58.0<1;1,0>:f    0.0:f              
        mad (8|M0)               acc1.0<1>:f   (abs)r58.0<1;0>:f  acc0.0<1;0>:f    r31.0<0>:f      
(W)     mov (1|M0)               r35.0<1>:ud   0xC0000000:ud                             
        mad (8|M0)               r19.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r5.4<0>:f       
(f1.0)  sel (8|M0)               acc1.0<1>:f   r35.0<0;1,0>:f    2.0:f               {I@1}
        mad (8|M0)               acc2.0<1>:f   r5.3<0;0>:f       r19.0<1;0>:f      r4.7<0>:f        {F@2}
(f0.1)  sel (8|M0)               acc3.0<1>:f   r35.0<0;1,0>:f    2.0:f              
        mad (8|M0)               acc2.0<1>:f   r4.6<0;0>:f       acc2.0<1;0>:f     r19.0<1>:f       {Compacted}
        add (8|M0)               r36.0<1>:f    acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   r4.5<0;0>:f       acc2.0<1;0>:f     r19.0<1>:f       {Compacted}
        add (8|M0)               r39.0<1>:f    acc3.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   r4.4<0;0>:f       acc1.0<1;0>:f     r19.0<1>:f       {Compacted}
        math.exp (8|M0)          r37.0<1>:f    r36.0<1;1,0>:f                   {@4,$12}
        mad (8|M0)               acc0.0<1>:f   r4.3<0;0>:f       acc0.0<1;0>:f     r19.0<1>:f       {Compacted}
        math.exp (8|M0)          r40.0<1>:f    r39.0<1;1,0>:f                   {@3,$13}
        mul (8|M0)               acc0.0<1>:f   r19.0<1;1,0>:f    acc0.0<1;1,0>:f 
(W)     mov (1|M0)               r44.0<1>:ud   0x4F800000:ud                             
        mad (8|M0)               acc0.0<1>:f   r19.0<1;0>:f      acc0.0<1;0>:f     r19.0<1>:f       {Compacted}
        mul (8|M0)               acc1.0<1>:f   r58.0<1;1,0>:f    r58.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
(W)     mov (1|M0)               r47.0<1>:uw   0x1:uw                             
        mul (8|M0)               r37.0<1>:f    r37.0<1;1,0>:f    acc0.0<1;1,0>:f  {$12.dst}
        mul (8|M0)               r40.0<1>:f    r40.0<1;1,0>:f    acc0.0<1;1,0>:f  {$13.dst}
        math.inv (8|M0)          r38.0<1>:f    r37.0<1;1,0>:f                   {@2,$14}
        mul (8|M0)               r8.0<1>:f     r58.0<1;1,0>:f    acc1.0<1;1,0>:f 
        math.inv (8|M0)          r41.0<1>:f    r40.0<1;1,0>:f                   {@2,$15}
(~f1.0) mov (8|M0)               r37.0<1>:ud   r38.0<1;1,0>:ud                  {$14.dst}
(~f0.1) mov (8|M0)               r40.0<1>:ud   r41.0<1;1,0>:ud                  {$15.dst}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r8.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               acc2.0<1>:f   r37.0<1;1,0>:f    r40.0<1;1,0>:f   {Compacted,A@1}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   8.333334e-03:f              
        mul (8|M0)               r42.0<1>:f    acc2.0<1;1,0>:f   2.0:f               {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc1.0<1;0>:f     r8.0<1;0>:f       r5.6<0>:f        {Compacted}
        and (8|M0)    (eq)f0.1   r43.0<1>:d    r42.0<1;1,0>:d    2139095040:d               {F@2}
        and (8|M0)    (eq)f1.0   null<1>:d     r42.0<1;1,0>:d    8388607:d              
        add (8|M0)               acc0.0<1>:f   r58.0<1;1,0>:f    acc0.0<1;1,0>:f 
(f0.1)  sel (8|M0)               r45.0<1>:f    r44.0<0;1,0>:f    1.0:f              
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r43.0<1;1,0>:ud   0x64000000:ud              {A@1}
(f1.0)  sel (8|M0)               r49.0<1>:uw   r47.0<0;1,0>:uw   0x0:uw             
(f0.1)  mov (8|M0)               r45.0<1>:ud   0x2F800000:ud                             
        cmp (8|M0)    (eq)f0.1   null<1>:d     r43.0<1;1,0>:d    0:w              
        mul (8|M0)               r46.0<1>:f    r42.0<1;1,0>:f    r45.0<1;1,0>:f   {Compacted,I@2}
        math.inv (8|M0)          r46.0<1>:f    r46.0<1;1,0>:f                   {@1,$0}
(f0.1)  sel (8|M0)               r48.0<1>:uw   r47.0<0;1,0>:uw   0x0:uw             
        mul (8|M0)               acc1.0<1>:f   r46.0<1;1,0>:f    acc0.0<1;1,0>:f  {$0.dst}
        or (8|M0)     (ne)f0.1   null<1>:uw    r48.0<1;1,0>:uw   r49.0<1;1,0>:uw  {I@1}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r45.0<1;1,0>:f   {Compacted}
(W)     not (1|M0)               f0.1<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
(f0.1)  cmp (8|M0)    (eq)f0.1   null<1>:f     acc0.0<1;1,0>:f   r42.0<1;1,0>:f   {I@1}
(~f0.1) sel (8|M0)               r58.0<1>:f    acc1.0<1;1,0>:f   1.0:f              
L7072:
        join (8|M0)                          L7232                                
L7088:
        add (8|M0)               acc0.0<1>:f   r51.0<1;1,0>:f    1.0:f               {Compacted}
        add (8|M0)               acc1.0<1>:f   r54.0<1;1,0>:f    1.0:f               {Compacted}
        add (8|M0)               acc2.0<1>:f   r55.0<1;1,0>:f    1.0:f               {Compacted}
        add (8|M0)               acc3.0<1>:f   r58.0<1;1,0>:f    1.0:f               {Compacted,F@4}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        mul (8|M0)               r8.0<1>:f     r52.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mul (8|M0)               r9.0<1>:f     r53.0<1;1,0>:f    acc1.0<1;1,0>:f 
        mul (8|M0)               r10.0<1>:f    r56.0<1;1,0>:f    acc2.0<1;1,0>:f 
        mul (8|M0)               r11.0<1>:f    r57.0<1;1,0>:f    acc3.0<1;1,0>:f 
        send.ugm (8|M0)          null     r50     r8:4    a0.0        0x22003504           {ExBSO,A@1,$2} // wr:1+4, rd:0; store.ugm.d32x4.a32.bss[a0.0]
        goto (8|M0)                          L7232                  L8992                
L7232:
        join (8|M0)                          L8992                                
L7248:
(W)     mov (1|M0)               a0.0<1>:ud    r5.1<0;1,0>:d                    {A@1}
        shl (8|M0)               r59.0<1>:d    r30.0<1;1,0>:d    2:w               {Compacted,$3.src}
        send.ugm (8|M0)          r2       r59     null:0  a0.0        0x22100500           {ExBSO,A@1,$4} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        mul (8|M0)               acc0.0<1>:f   r2.0<1;1,0>:f     r2.0<1;1,0>:f    {Compacted,$4.dst}
        mul (8|M0)               acc1.0<1>:f   r2.0<1;1,0>:f     7.978846e-01:f              
        mad (8|M0)               r9.0<1>:f     r5.7<0;0>:f       acc0.0<1;0>:f     r31.1<0>:f       {$2.src}
        mul (8|M0)               r60.0<1>:f    r2.0<1;1,0>:f     0.5:f               {Compacted}
        mul (8|M0)               r62.0<1>:f    acc1.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted,F@2}
        cmp (8|M0)    (eq)f0.0   null<1>:f     r62.0<1;1,0>:f    r62.0<1;1,0>:f   {Compacted,F@1}
(f0.0)  goto (8|M0)                          L7400                  L7400                
L7368:
        mov (8|M0)               r62.0<1>:f    qnan(0x3FFFFF):f                              
        goto (8|M0)                          L7400                  L8880                
L7400:
        join (8|M0)                          L8880                                
L7416:
        cmp (8|M0)    (lt)f1.1   null<1>:f     (abs)r62.0<1;1,0>:f  9.227935e-04:f            {F@1}
(f1.1)  goto (8|M0)                          L8880                  L8880                
L7448:
        cmp (8|M0)    (lt)f1.0   null<1>:f     (abs)r62.0<1;1,0>:f  0x3EACB527:f           
(f1.0)  goto (8|M0)                          L8136                  L8136                
L7480:
        cmp (8|M0)    (lt)f0.1   null<1>:f     (abs)r62.0<1;1,0>:f  0x41987E0C:f           
(f0.1)  goto (8|M0)                          L7576                  L7576                
L7512:
        cmp (8|M0)    (gt)f1.0   null<1>:f     r62.0<1;1,0>:f    0.0:f               {I@2}
(W)     mov (1|M0)               r2.0<1>:ud    0x3F800000:ud                             
(f1.0)  sel (8|M0)               r62.0<1>:f    r2.0<0;1,0>:f     -1.0:f               {I@1}
        goto (8|M0)                          L7576                  L8880                
L7576:
        join (8|M0)                          L8136                                
L7592:
        mul (8|M0)               acc0.0<1>:f   r62.0<1;1,0>:f    2.0:f               {Compacted,F@1}
(W)     mov (1|M0)               r39.0<1>:ud   0x4F800000:ud                             
        mad (8|M0)               acc1.0<1>:f   r4.3<0;0>:f       acc0.0<1;0>:f     r5.5<0>:f       
        cmp (8|M0)    (lt)f0.0   null<1>:f     acc0.0<1;1,0>:f   -105.0:f              
        rndd (8|M0)              acc1.0<1>:f   acc1.0<1;1,0>:f                 
        cmp (8|M0)    (gt)f1.1   null<1>:f     acc0.0<1;1,0>:f   105.0:f              
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r31.0<0>:f      
        add (8|M0)               r34.0<1>:f    acc1.0<1;1,0>:f   0.0:f               {Compacted}
        mad (8|M0)               r15.0<1>:f    acc0.0<1;0>:f     acc1.0<1;0>:f     r5.4<0>:f       
        math.exp (8|M0)          r35.0<1>:f    r34.0<1;1,0>:f                   {@2,$5}
        mad (8|M0)               acc0.0<1>:f   r5.3<0;0>:f       r15.0<1;0>:f      r4.7<0>:f        {F@1}
        mul (8|M0)               r22.0<1>:f    r15.0<1;1,0>:f    r15.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   r4.6<0;0>:f       acc0.0<1;0>:f     r15.0<1>:f       {Compacted}
(W)     mov (1|M0)               r42.0<1>:uw   0x1:uw                             
        mad (8|M0)               acc0.0<1>:f   r4.5<0;0>:f       acc0.0<1;0>:f     r15.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r4.4<0;0>:f       acc0.0<1;0>:f     r15.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r4.3<0;0>:f       acc0.0<1;0>:f     r15.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r15.0<1;0>:f      acc0.0<1;0>:f     r22.0<1>:f       {Compacted,F@5}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        mul (8|M0)               r35.0<1>:f    r35.0<1;1,0>:f    acc0.0<1;1,0>:f  {$5.dst}
(f0.0)  mov (8|M0)               r35.0<1>:ud   0x0:ud                              {F@1}
(f1.1)  mov (8|M0)               r35.0<1>:ud   0x7F800000:ud                             
        add (8|M0)               r37.0<1>:f    r35.0<1;1,0>:f    1.0:f               {Compacted,I@1}
        add (8|M0)               acc0.0<1>:f   r35.0<1;1,0>:f    -1.0:f               {Compacted}
        and (8|M0)    (eq)f0.1   r38.0<1>:d    r37.0<1;1,0>:d    2139095040:d               {F@2}
        and (8|M0)    (eq)f0.0   null<1>:d     r37.0<1;1,0>:d    8388607:d              
(f0.1)  sel (8|M0)               r40.0<1>:f    r39.0<0;1,0>:f    1.0:f              
        cmp (8|M0)    (eq)f0.1   null<1>:d     r38.0<1;1,0>:d    0:w               {A@1}
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r38.0<1;1,0>:ud   0x64000000:ud             
(f0.0)  sel (8|M0)               r44.0<1>:uw   r42.0<0;1,0>:uw   0x0:uw             
(f0.1)  sel (8|M0)               r43.0<1>:uw   r42.0<0;1,0>:uw   0x0:uw             
(f1.0)  mov (8|M0)               r40.0<1>:ud   0x2F800000:ud                             
        or (8|M0)     (ne)f0.1   null<1>:uw    r43.0<1;1,0>:uw   r44.0<1;1,0>:uw  {I@2}
        mul (8|M0)               r41.0<1>:f    r37.0<1;1,0>:f    r40.0<1;1,0>:f   {Compacted,I@2}
        math.inv (8|M0)          r41.0<1>:f    r41.0<1;1,0>:f                   {@1,$6}
(W)     not (1|M0)               f1.1<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r41.0<1;1,0>:f    acc0.0<1;1,0>:f  {$6.dst}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r40.0<1;1,0>:f   {Compacted}
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     acc0.0<1;1,0>:f   r37.0<1;1,0>:f   {I@1}
(~f1.1) sel (8|M0)               r62.0<1>:f    acc1.0<1;1,0>:f   1.0:f              
        goto (8|M0)                          L8136                  L8880                
L8136:
        join (8|M0)                          L8880                                
L8152:
        mad (8|M0)               acc0.0<1>:f   r4.3<0;0>:f       (abs)r62.0<1;0>:f  r5.5<0>:f       {F@1}
        cmp (8|M0)    (ge)f1.1   null<1>:f     r62.0<1;1,0>:f    0.0:f              
        rndd (8|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f                 
        cmp (8|M0)    (le)f1.0   null<1>:f     r62.0<1;1,0>:f    0.0:f              
        mad (8|M0)               acc1.0<1>:f   (abs)r62.0<1;0>:f  acc0.0<1;0>:f    r31.0<0>:f      
(W)     mov (1|M0)               r35.0<1>:ud   0xC0000000:ud                             
        mad (8|M0)               r19.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r5.4<0>:f       
(f1.1)  sel (8|M0)               acc1.0<1>:f   r35.0<0;1,0>:f    2.0:f               {I@1}
        mad (8|M0)               acc2.0<1>:f   r5.3<0;0>:f       r19.0<1;0>:f      r4.7<0>:f        {F@2}
(f1.0)  sel (8|M0)               acc3.0<1>:f   r35.0<0;1,0>:f    2.0:f              
        mad (8|M0)               acc2.0<1>:f   r4.6<0;0>:f       acc2.0<1;0>:f     r19.0<1>:f       {Compacted}
        add (8|M0)               r36.0<1>:f    acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   r4.5<0;0>:f       acc2.0<1;0>:f     r19.0<1>:f       {Compacted}
        add (8|M0)               r39.0<1>:f    acc3.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   r4.4<0;0>:f       acc1.0<1;0>:f     r19.0<1>:f       {Compacted}
        math.exp (8|M0)          r37.0<1>:f    r36.0<1;1,0>:f                   {@4,$7}
        mad (8|M0)               acc0.0<1>:f   r4.3<0;0>:f       acc0.0<1;0>:f     r19.0<1>:f       {Compacted}
        math.exp (8|M0)          r40.0<1>:f    r39.0<1;1,0>:f                   {@3,$8}
        mul (8|M0)               acc0.0<1>:f   r19.0<1;1,0>:f    acc0.0<1;1,0>:f 
(W)     mov (1|M0)               r44.0<1>:ud   0x4F800000:ud                             
        mad (8|M0)               acc0.0<1>:f   r19.0<1;0>:f      acc0.0<1;0>:f     r19.0<1>:f       {Compacted}
        mul (8|M0)               acc1.0<1>:f   r62.0<1;1,0>:f    r62.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
(W)     mov (1|M0)               r47.0<1>:uw   0x1:uw                             
        mul (8|M0)               r37.0<1>:f    r37.0<1;1,0>:f    acc0.0<1;1,0>:f  {$7.dst}
        mul (8|M0)               r40.0<1>:f    r40.0<1;1,0>:f    acc0.0<1;1,0>:f  {$8.dst}
        math.inv (8|M0)          r38.0<1>:f    r37.0<1;1,0>:f                   {@2,$9}
        mul (8|M0)               r8.0<1>:f     r62.0<1;1,0>:f    acc1.0<1;1,0>:f 
        math.inv (8|M0)          r41.0<1>:f    r40.0<1;1,0>:f                   {@2,$10}
(~f1.1) mov (8|M0)               r37.0<1>:ud   r38.0<1;1,0>:ud                  {$9.dst}
(~f1.0) mov (8|M0)               r40.0<1>:ud   r41.0<1;1,0>:ud                  {$10.dst}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r8.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               acc2.0<1>:f   r37.0<1;1,0>:f    r40.0<1;1,0>:f   {Compacted,A@1}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   8.333334e-03:f              
        mul (8|M0)               r42.0<1>:f    acc2.0<1;1,0>:f   2.0:f               {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc1.0<1;0>:f     r8.0<1;0>:f       r5.6<0>:f        {Compacted}
        and (8|M0)    (eq)f0.0   r43.0<1>:d    r42.0<1;1,0>:d    2139095040:d               {F@2}
        and (8|M0)    (eq)f1.1   null<1>:d     r42.0<1;1,0>:d    8388607:d              
        add (8|M0)               acc0.0<1>:f   r62.0<1;1,0>:f    acc0.0<1;1,0>:f 
(f0.0)  sel (8|M0)               r45.0<1>:f    r44.0<0;1,0>:f    1.0:f              
        cmp (8|M0)    (eq)f0.0   null<1>:d     r43.0<1;1,0>:d    0:w               {Compacted,A@1}
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r43.0<1;1,0>:ud   0x64000000:ud             
(f1.1)  sel (8|M0)               r49.0<1>:uw   r47.0<0;1,0>:uw   0x0:uw             
(f0.0)  sel (8|M0)               r48.0<1>:uw   r47.0<0;1,0>:uw   0x0:uw             
(f0.1)  mov (8|M0)               r45.0<1>:ud   0x2F800000:ud                             
        or (8|M0)     (ne)f0.0   null<1>:uw    r48.0<1;1,0>:uw   r49.0<1;1,0>:uw  {I@2}
        mul (8|M0)               r46.0<1>:f    r42.0<1;1,0>:f    r45.0<1;1,0>:f   {Compacted,I@2}
        math.inv (8|M0)          r46.0<1>:f    r46.0<1;1,0>:f                   {@1,$11}
(W)     not (1|M0)               f1.0<1>:uw    f0.0<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r46.0<1;1,0>:f    acc0.0<1;1,0>:f  {$11.dst}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r45.0<1;1,0>:f   {Compacted}
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:f     acc0.0<1;1,0>:f   r42.0<1;1,0>:f   {I@1}
(~f1.0) sel (8|M0)               r62.0<1>:f    acc1.0<1;1,0>:f   1.0:f              
L8880:
        join (8|M0)                          L8992                                
L8896:
        add (8|M0)               r30.0<1>:d    r30.0<1;1,0>:d    1:w               {Compacted}
        add (8|M0)               acc0.0<1>:f   r62.0<1;1,0>:f    1.0:f               {Compacted,F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r30.0<1;1,0>:ud   r5.0<0;1,0>:ud   {I@2}
        mul (8|M0)               r2.0<1>:f     r60.0<1;1,0>:f    acc0.0<1;1,0>:f 
        send.ugm (8|M0)          null     r59     r2:1    a0.0        0x22000504           {ExBSO,A@1,$3} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
(f0.0)  goto.b (8|M0)                        L8992                  L7232                
L8992:
        join (8|M0)                          L9008                                
L9008:
(W)     mov (8|M0)               r127.0<1>:f   r26.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L9032:
(W)     mov (16|M0)              null<1>:ud    0x5456ADBD:ud                             
(W)     mov (16|M0)              null<1>:ud    0xB98DFAA9:ud                             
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
