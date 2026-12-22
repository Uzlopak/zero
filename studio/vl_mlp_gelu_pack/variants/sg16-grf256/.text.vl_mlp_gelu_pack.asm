// As ocloc compiled it from a throwaway vl_mlp_gelu_pack.cl: SIMD16 (intel_reqd_sub_group_size(16)), 256 GRF (-cl-intel-256-GRF-per-thread), group 256. Not hand-edited.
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
(W)     mov (8|M0)               r30.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     shl (1|M0)               r2.0<1>:d     r30.1<0;1,0>:d    8:w               {Compacted,A@1}
        add3 (16|M0)             r34.0<1>:d    r2.0<0;0>:d       r1.0<1;0>:uw      r4.0<0>:d        {I@1}
        sync.nop                             null                             {Compacted,$2.dst}
        cmp (16|M0)   (lt)f1.1   null<1>:d     r34.0<1;1,0>:ud   r5.0<0;1,0>:ud   {I@1}
(~f1.1) goto (16|M0)                         L3928                  L3928                
L368:
(W)     mov (1|M0)               a0.0<1>:ud    r5.1<0;1,0>:d                    {A@1}
        shl (16|M0)              r2.0<1>:d     r34.0<1;1,0>:d    3:w               {Compacted,$1.dst}
(W)     mov (1|M0)               r20.0<1>:ud   0x3D372713:ud                             
(W)     mov (1|M0)               r21.0<1>:ud   0x3F800000:ud                             
(W)     mov (1|M0)               r4.3<1>:ud    0x3F000000:ud                             
(W)     mov (1|M0)               r4.4<1>:ud    0x3E2AAAAA:ud                             
(W)     mov (1|M0)               r4.5<1>:ud    0x3D2AA9C1:ud                             
        send.ugm (16|M0)         r6       r2      null:0  a0.0        0x24401500           {ExBSO,A@6,$3} // wr:2+0, rd:4; load.ugm.d32x2.a32.bss[a0.0]
(W)     mov (1|M0)               r4.6<1>:ud    0x3C088908:ud                             
(W)     mov (1|M0)               r4.7<1>:ud    0x39506967:ud                             
(W)     mov (1|M0)               r5.3<1>:ud    0x3AB743CE:ud                             
(W)     mov (1|M0)               r5.4<1>:ud    0xB5BFBE8E:ud                             
(W)     mov (1|M0)               r31.0<1>:ud   0xBF317200:ud                             
(W)     mov (1|M0)               r5.5<1>:ud    0x3FB8AA3B:ud                             
(W)     mov (1|M0)               r5.6<1>:ud    0x3E2AAAAB:ud                             
        mul (16|M0)              acc0.0<1>:f   r6.0<1;1,0>:f     r6.0<1;1,0>:f    {Compacted,$3.dst}
        mul (16|M0)              acc2.0<1>:f   r6.0<1;1,0>:f     7.978846e-01:f              
        mul (16|M0)              acc4.0<1>:f   r8.0<1;1,0>:f     r8.0<1;1,0>:f    {Compacted}
        mad (16|M0)              r22.0<1>:f    r21.0<0;0>:f      acc0.0<1;0>:f     r20.0<0>:f       {Compacted,I@7}
        mul (16|M0)              acc6.0<1>:f   r8.0<1;1,0>:f     7.978846e-01:f              
        mad (16|M0)              r24.0<1>:f    r21.0<0;0>:f      acc4.0<1;0>:f     r20.0<0>:f       {Compacted}
        mul (16|M0)              r38.0<1>:f    acc2.0<1;1,0>:f   r22.0<1;1,0>:f   {Compacted,F@3}
        mul (16|M0)              r79.0<1>:f    r6.0<1;1,0>:f     0.5:f               {Compacted}
        mul (16|M0)              r81.0<1>:f    r8.0<1;1,0>:f     0.5:f               {Compacted}
        cmp (16|M0)   (eq)f1.0   null<1>:f     r38.0<1;1,0>:f    r38.0<1;1,0>:f   {F@3}
        mul (16|M0)              r86.0<1>:f    acc6.0<1;1,0>:f   r24.0<1;1,0>:f   {Compacted}
(~f1.0) goto (16|M0)                         L2200                  L2200                
L728:
        cmp (16|M0)   (lt)f1.0   null<1>:f     (abs)r38.0<1;1,0>:f  9.227935e-04:f            {I@1}
(f1.0)  goto (16|M0)                         L2200                  L2232                
L760:
        cmp (16|M0)   (lt)f0.1   null<1>:f     (abs)r38.0<1;1,0>:f  0x3EACB527:f           
(f0.1)  goto (16|M0)                         L1448                  L1448                
L792:
        cmp (16|M0)   (lt)f0.0   null<1>:f     (abs)r38.0<1;1,0>:f  0x41987E0C:f           
(f0.0)  goto (16|M0)                         L880                  L880                
L824:
        cmp (16|M0)   (gt)f0.1   null<1>:f     r38.0<1;1,0>:f    0.0:f               {I@2}
(W)     mov (1|M0)               r2.0<1>:ud    0x3F800000:ud                             
(f0.1)  sel (16|M0)              r38.0<1>:f    r2.0<0;1,0>:f     -1.0:f               {Compacted,I@1}
        goto (16|M0)                         L880                  L2232                
L880:
        join (16|M0)                         L1448                                
L896:
        mul (16|M0)              acc0.0<1>:f   r38.0<1;1,0>:f    2.0:f               {Compacted,F@1}
(W)     mov (1|M0)               r54.0<1>:ud   0x4F800000:ud                             
(W)     mov (1|M0)               r61.0<1>:uw   0x1:uw                             
        mad (16|M0)              acc2.0<1>:f   r4.3<0;0>:f       acc0.0<1;0>:f     r5.5<0>:f       
        cmp (16|M0)   (lt)f1.1   null<1>:f     acc0.0<1;1,0>:f   -105.0:f              
        cmp (16|M0)   (gt)f1.0   null<1>:f     acc0.0<1;1,0>:f   105.0:f              
        rndd (16|M0)             acc2.0<1>:f   acc2.0<1;1,0>:f                 
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     acc2.0<1;0>:f     r31.0<0>:f      
        add (16|M0)              r44.0<1>:f    acc2.0<1;1,0>:f   0.0:f               {Compacted}
        mad (16|M0)              r18.0<1>:f    acc0.0<1;0>:f     acc2.0<1;0>:f     r5.4<0>:f       
        math.exp (16|M0)         r46.0<1>:f    r44.0<1;1,0>:f                   {@2,$4}
        mad (16|M0)              acc0.0<1>:f   r5.3<0;0>:f       r18.0<1;0>:f      r4.7<0>:f        {F@1}
        mul (16|M0)              r22.0<1>:f    r18.0<1;1,0>:f    r18.0<1;1,0>:f   {Compacted}
        mad (16|M0)              acc0.0<1>:f   r4.6<0;0>:f       acc0.0<1;0>:f     r18.0<1>:f       {Compacted}
        mad (16|M0)              acc0.0<1>:f   r4.5<0;0>:f       acc0.0<1;0>:f     r18.0<1>:f       {Compacted}
        mad (16|M0)              acc0.0<1>:f   r4.4<0;0>:f       acc0.0<1;0>:f     r18.0<1>:f       {Compacted}
        mad (16|M0)              acc0.0<1>:f   r4.3<0;0>:f       acc0.0<1;0>:f     r18.0<1>:f       {Compacted}
        mad (16|M0)              acc0.0<1>:f   r18.0<1;0>:f      acc0.0<1;0>:f     r22.0<1>:f       {Compacted,F@5}
        add (16|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        mul (16|M0)              r46.0<1>:f    r46.0<1;1,0>:f    acc0.0<1;1,0>:f  {$4.dst}
(f1.1)  mov (16|M0)              r46.0<1>:ud   0x0:ud                              {F@1}
(f1.0)  mov (16|M0)              r46.0<1>:ud   0x7F800000:ud                             
        add (16|M0)              r50.0<1>:f    r46.0<1;1,0>:f    1.0:f               {Compacted,I@1}
        add (16|M0)              acc0.0<1>:f   r46.0<1;1,0>:f    -1.0:f               {Compacted}
        and (16|M0)   (eq)f0.0   r52.0<1>:d    r50.0<1;1,0>:d    2139095040:d               {F@2}
        and (16|M0)   (eq)f1.0   null<1>:d     r50.0<1;1,0>:d    8388607:d              
        cmp (16|M0)   (ge)f0.1   null<1>:d     r52.0<1;1,0>:ud   0x64000000:ud              {I@2}
        cmp (16|M0)   (eq)f1.1   null<1>:d     r52.0<1;1,0>:d    0:w              
(f0.0)  sel (16|M0)              r55.0<1>:f    r54.0<0;1,0>:f    1.0:f               {Compacted}
(f1.0)  sel (16|M0)              acc2.0<1>:uw  r61.0<0;1,0>:uw   0x0:uw             
(f0.1)  mov (16|M0)              r55.0<1>:ud   0x2F800000:ud                              {F@1}
(f1.1)  sel (16|M0)              acc4.0<1>:uw  r61.0<0;1,0>:uw   0x0:uw             
        mul (16|M0)              r57.0<1>:f    r50.0<1;1,0>:f    r55.0<1;1,0>:f   {Compacted,I@2}
        or (16|M0)    (ne)f1.1   null<1>:uw    acc4.0<1;1,0>:uw  acc2.0<1;1,0>:uw
        sync.nop                             null                             {Compacted,F@1}
        math.inv (16|M0)         r57.0<1>:f    r57.0<1;1,0>:f                   {$5}
(W)     not (1|M0)               f1.1<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
        sync.nop                             null                             {Compacted,$5.dst}
        mul (16|M0)              acc2.0<1>:f   r57.0<1;1,0>:f    acc0.0<1;1,0>:f  {I@2}
        mul (16|M0)              acc2.0<1>:f   acc2.0<1;1,0>:f   r55.0<1;1,0>:f   {Compacted}
(f1.1)  cmp (16|M0)   (eq)f1.1   null<1>:f     acc0.0<1;1,0>:f   r50.0<1;1,0>:f   {I@1}
(~f1.1) sel (16|M0)              r38.0<1>:f    acc2.0<1;1,0>:f   1.0:f              
        goto (16|M0)                         L1448                  L2232                
L1448:
        join (16|M0)                         L2200                                
L1464:
        mad (16|M0)              acc0.0<1>:f   r4.3<0;0>:f       (abs)r38.0<1;0>:f  r5.5<0>:f       {F@1}
        cmp (16|M0)   (ge)f1.1   null<1>:f     r38.0<1;1,0>:f    0.0:f              
        cmp (16|M0)   (le)f1.0   null<1>:f     r38.0<1;1,0>:f    0.0:f              
        rndd (16|M0)             acc0.0<1>:f   acc0.0<1;1,0>:f                 
(W)     mov (1|M0)               r50.0<1>:ud   0xC0000000:ud                             
        mul (16|M0)              acc2.0<1>:f   r38.0<1;1,0>:f    r38.0<1;1,0>:f   {Compacted}
        mad (16|M0)              acc4.0<1>:f   (abs)r38.0<1;0>:f  acc0.0<1;0>:f    r31.0<0>:f      
(f1.1)  sel (16|M0)              acc6.0<1>:f   r50.0<0;1,0>:f    2.0:f               {Compacted,I@1}
(f1.0)  sel (16|M0)              r59.0<1>:f    r50.0<0;1,0>:f    2.0:f               {Compacted}
        mad (16|M0)              r26.0<1>:f    acc4.0<1;0>:f     acc0.0<1;0>:f     r5.4<0>:f       
        add (16|M0)              r51.0<1>:f    acc6.0<1;1,0>:f   acc0.0<1;1,0>:f 
        add (16|M0)              r59.0<1>:f    r59.0<1;1,0>:f    acc0.0<1;1,0>:f  {F@3}
        mad (16|M0)              acc0.0<1>:f   r5.3<0;0>:f       r26.0<1;0>:f      r4.7<0>:f        {F@3}
        math.exp (16|M0)         r53.0<1>:f    r51.0<1;1,0>:f                   {@3,$6}
        mad (16|M0)              acc0.0<1>:f   r4.6<0;0>:f       acc0.0<1;0>:f     r26.0<1>:f       {Compacted}
        math.exp (16|M0)         r61.0<1>:f    r59.0<1;1,0>:f                   {@3,$7}
        mad (16|M0)              acc0.0<1>:f   r4.5<0;0>:f       acc0.0<1;0>:f     r26.0<1>:f       {Compacted}
(W)     mov (1|M0)               r69.0<1>:ud   0x4F800000:ud                             
        mul (16|M0)              r8.0<1>:f     r38.0<1;1,0>:f    acc2.0<1;1,0>:f 
        mad (16|M0)              acc0.0<1>:f   r4.4<0;0>:f       acc0.0<1;0>:f     r26.0<1>:f       {Compacted}
(W)     mov (1|M0)               r76.0<1>:uw   0x1:uw                             
        mul (16|M0)              acc2.0<1>:f   acc2.0<1;1,0>:f   r8.0<1;1,0>:f    {Compacted,F@2}
        mad (16|M0)              acc0.0<1>:f   r4.3<0;0>:f       acc0.0<1;0>:f     r26.0<1>:f       {Compacted}
        mul (16|M0)              acc2.0<1>:f   acc2.0<1;1,0>:f   8.333334e-03:f              
        mul (16|M0)              acc0.0<1>:f   r26.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r8.0<1;0>:f       r5.6<0>:f        {Compacted}
        mad (16|M0)              acc0.0<1>:f   r26.0<1;0>:f      acc0.0<1;0>:f     r26.0<1>:f       {Compacted}
        add (16|M0)              acc2.0<1>:f   r38.0<1;1,0>:f    acc2.0<1;1,0>:f 
        add (16|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        mul (16|M0)              r53.0<1>:f    r53.0<1;1,0>:f    acc0.0<1;1,0>:f  {$6.dst}
        mul (16|M0)              r61.0<1>:f    r61.0<1;1,0>:f    acc0.0<1;1,0>:f  {$7.dst}
        math.inv (16|M0)         r55.0<1>:f    r53.0<1;1,0>:f                   {@2,$8}
        math.inv (16|M0)         r63.0<1>:f    r61.0<1;1,0>:f                   {@1,$9}
(f1.1)  sel (16|M0)              acc0.0<1>:f   r53.0<1;1,0>:f    r55.0<1;1,0>:f   {Compacted,$8.dst}
(~f1.0) mov (16|M0)              r61.0<1>:ud   r63.0<1;1,0>:ud                  {$9.dst}
        add (16|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f   r61.0<1;1,0>:f   {Compacted,I@1}
        mul (16|M0)              r65.0<1>:f    acc0.0<1;1,0>:f   2.0:f               {Compacted}
        and (16|M0)   (eq)f1.1   r67.0<1>:d    r65.0<1;1,0>:d    2139095040:d               {F@1}
        and (16|M0)   (eq)f0.1   null<1>:d     r65.0<1;1,0>:d    8388607:d              
        cmp (16|M0)   (ge)f0.0   null<1>:d     r67.0<1;1,0>:ud   0x64000000:ud              {I@2}
        cmp (16|M0)   (eq)f1.0   null<1>:d     r67.0<1;1,0>:d    0:w              
(f1.1)  sel (16|M0)              r70.0<1>:f    r69.0<0;1,0>:f    1.0:f               {Compacted}
(f0.1)  sel (16|M0)              acc0.0<1>:uw  r76.0<0;1,0>:uw   0x0:uw             
(f0.0)  mov (16|M0)              r70.0<1>:ud   0x2F800000:ud                              {F@1}
(f1.0)  sel (16|M0)              acc4.0<1>:uw  r76.0<0;1,0>:uw   0x0:uw             
        mul (16|M0)              r72.0<1>:f    r65.0<1;1,0>:f    r70.0<1;1,0>:f   {Compacted,I@2}
        or (16|M0)    (ne)f1.0   null<1>:uw    acc4.0<1;1,0>:uw  acc0.0<1;1,0>:uw
        sync.nop                             null                             {Compacted,F@1}
        math.inv (16|M0)         r72.0<1>:f    r72.0<1;1,0>:f                   {$10}
(W)     not (1|M0)               f1.0<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
        sync.nop                             null                             {Compacted,$10.dst}
        mul (16|M0)              acc0.0<1>:f   r72.0<1;1,0>:f    acc2.0<1;1,0>:f  {I@2}
        mul (16|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f   r70.0<1;1,0>:f   {Compacted}
(f1.0)  cmp (16|M0)   (eq)f1.0   null<1>:f     acc2.0<1;1,0>:f   r65.0<1;1,0>:f   {I@1}
(~f1.0) sel (16|M0)              r38.0<1>:f    acc0.0<1;1,0>:f   1.0:f              
        goto (16|M0)                         L2200                  L2232                
L2200:
        join (16|M0)                         L2232                                
L2216:
        mov (16|M0)              r38.0<1>:ud   0x7FFFFFFF:ud                              {F@1}
L2232:
        join (16|M0)                         L3928                                
L2248:
        cmp (16|M0)   (eq)f1.1   null<1>:f     r86.0<1;1,0>:f    r86.0<1;1,0>:f  
(~f1.1) goto (16|M0)                         L3744                  L3744                
L2280:
        cmp (16|M0)   (lt)f1.0   null<1>:f     (abs)r86.0<1;1,0>:f  9.227935e-04:f           
(f1.0)  goto (16|M0)                         L3744                  L3776                
L2312:
        cmp (16|M0)   (lt)f0.1   null<1>:f     (abs)r86.0<1;1,0>:f  0x3EACB527:f           
(f0.1)  goto (16|M0)                         L3000                  L3000                
L2344:
        cmp (16|M0)   (lt)f0.0   null<1>:f     (abs)r86.0<1;1,0>:f  0x41987E0C:f           
(f0.0)  goto (16|M0)                         L2432                  L2432                
L2376:
        cmp (16|M0)   (gt)f1.0   null<1>:f     r86.0<1;1,0>:f    0.0:f               {I@3}
(W)     mov (1|M0)               r2.0<1>:ud    0x3F800000:ud                             
(f1.0)  sel (16|M0)              r86.0<1>:f    r2.0<0;1,0>:f     -1.0:f               {Compacted,I@1}
        goto (16|M0)                         L2432                  L3776                
L2432:
        join (16|M0)                         L3000                                
L2448:
        mul (16|M0)              acc0.0<1>:f   r86.0<1;1,0>:f    2.0:f               {Compacted,F@1}
(W)     mov (1|M0)               r54.0<1>:ud   0x4F800000:ud                             
(W)     mov (1|M0)               r61.0<1>:uw   0x1:uw                             
        mad (16|M0)              acc2.0<1>:f   r4.3<0;0>:f       acc0.0<1;0>:f     r5.5<0>:f       
        cmp (16|M0)   (lt)f1.1   null<1>:f     acc0.0<1;1,0>:f   -105.0:f              
        cmp (16|M0)   (gt)f1.0   null<1>:f     acc0.0<1;1,0>:f   105.0:f              
        rndd (16|M0)             acc2.0<1>:f   acc2.0<1;1,0>:f                 
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     acc2.0<1;0>:f     r31.0<0>:f      
        add (16|M0)              r44.0<1>:f    acc2.0<1;1,0>:f   0.0:f               {Compacted}
        mad (16|M0)              r18.0<1>:f    acc0.0<1;0>:f     acc2.0<1;0>:f     r5.4<0>:f       
        math.exp (16|M0)         r46.0<1>:f    r44.0<1;1,0>:f                   {@2,$11}
        mad (16|M0)              acc0.0<1>:f   r5.3<0;0>:f       r18.0<1;0>:f      r4.7<0>:f        {F@1}
        mul (16|M0)              r22.0<1>:f    r18.0<1;1,0>:f    r18.0<1;1,0>:f   {Compacted}
        mad (16|M0)              acc0.0<1>:f   r4.6<0;0>:f       acc0.0<1;0>:f     r18.0<1>:f       {Compacted}
        mad (16|M0)              acc0.0<1>:f   r4.5<0;0>:f       acc0.0<1;0>:f     r18.0<1>:f       {Compacted}
        mad (16|M0)              acc0.0<1>:f   r4.4<0;0>:f       acc0.0<1;0>:f     r18.0<1>:f       {Compacted}
        mad (16|M0)              acc0.0<1>:f   r4.3<0;0>:f       acc0.0<1;0>:f     r18.0<1>:f       {Compacted}
        mad (16|M0)              acc0.0<1>:f   r18.0<1;0>:f      acc0.0<1;0>:f     r22.0<1>:f       {Compacted,F@5}
        add (16|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        mul (16|M0)              r46.0<1>:f    r46.0<1;1,0>:f    acc0.0<1;1,0>:f  {$11.dst}
(f1.1)  mov (16|M0)              r46.0<1>:ud   0x0:ud                              {F@1}
(f1.0)  mov (16|M0)              r46.0<1>:ud   0x7F800000:ud                             
        add (16|M0)              r50.0<1>:f    r46.0<1;1,0>:f    1.0:f               {Compacted,I@1}
        add (16|M0)              acc0.0<1>:f   r46.0<1;1,0>:f    -1.0:f               {Compacted}
        and (16|M0)   (eq)f0.1   r52.0<1>:d    r50.0<1;1,0>:d    2139095040:d               {F@2}
        and (16|M0)   (eq)f0.0   null<1>:d     r50.0<1;1,0>:d    8388607:d              
(f0.1)  sel (16|M0)              r55.0<1>:f    r54.0<0;1,0>:f    1.0:f               {Compacted}
        cmp (16|M0)   (ge)f0.1   null<1>:d     r52.0<1;1,0>:ud   0x64000000:ud              {A@1}
(f0.0)  sel (16|M0)              acc2.0<1>:uw  r61.0<0;1,0>:uw   0x0:uw             
(f0.1)  mov (16|M0)              r55.0<1>:ud   0x2F800000:ud                             
        cmp (16|M0)   (eq)f0.1   null<1>:d     r52.0<1;1,0>:d    0:w              
        mul (16|M0)              r57.0<1>:f    r50.0<1;1,0>:f    r55.0<1;1,0>:f   {Compacted,I@2}
(f0.1)  sel (16|M0)              acc4.0<1>:uw  r61.0<0;1,0>:uw   0x0:uw             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (16|M0)         r57.0<1>:f    r57.0<1;1,0>:f                   {$12}
        or (16|M0)    (ne)f0.1   null<1>:uw    acc4.0<1;1,0>:uw  acc2.0<1;1,0>:uw
        sync.nop                             null                             {Compacted,$12.dst}
        mul (16|M0)              acc2.0<1>:f   r57.0<1;1,0>:f    acc0.0<1;1,0>:f  {I@1}
        mul (16|M0)              acc2.0<1>:f   acc2.0<1;1,0>:f   r55.0<1;1,0>:f   {Compacted}
(W)     not (1|M0)               f0.1<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
(f0.1)  cmp (16|M0)   (eq)f0.1   null<1>:f     acc0.0<1;1,0>:f   r50.0<1;1,0>:f   {I@1}
(~f0.1) sel (16|M0)              r86.0<1>:f    acc2.0<1;1,0>:f   1.0:f              
        goto (16|M0)                         L3000                  L3776                
L3000:
        join (16|M0)                         L3744                                
L3016:
        mad (16|M0)              acc0.0<1>:f   r4.3<0;0>:f       (abs)r86.0<1;0>:f  r5.5<0>:f       {F@1}
        cmp (16|M0)   (ge)f0.1   null<1>:f     r86.0<1;1,0>:f    0.0:f              
        cmp (16|M0)   (le)f0.0   null<1>:f     r86.0<1;1,0>:f    0.0:f              
        rndd (16|M0)             acc0.0<1>:f   acc0.0<1;1,0>:f                 
(W)     mov (1|M0)               r50.0<1>:ud   0xC0000000:ud                             
(W)     mov (1|M0)               r69.0<1>:ud   0x4F800000:ud                             
        mul (16|M0)              acc2.0<1>:f   r86.0<1;1,0>:f    r86.0<1;1,0>:f   {Compacted}
        mad (16|M0)              acc4.0<1>:f   (abs)r86.0<1;0>:f  acc0.0<1;0>:f    r31.0<0>:f      
(f0.1)  sel (16|M0)              acc6.0<1>:f   r50.0<0;1,0>:f    2.0:f               {Compacted,I@2}
(f0.0)  sel (16|M0)              r59.0<1>:f    r50.0<0;1,0>:f    2.0:f               {Compacted}
        mad (16|M0)              r26.0<1>:f    acc4.0<1;0>:f     acc0.0<1;0>:f     r5.4<0>:f       
        add (16|M0)              r51.0<1>:f    acc6.0<1;1,0>:f   acc0.0<1;1,0>:f 
        add (16|M0)              r59.0<1>:f    r59.0<1;1,0>:f    acc0.0<1;1,0>:f  {F@3}
        mad (16|M0)              acc0.0<1>:f   r5.3<0;0>:f       r26.0<1;0>:f      r4.7<0>:f        {F@3}
        math.exp (16|M0)         r53.0<1>:f    r51.0<1;1,0>:f                   {@3,$13}
        mad (16|M0)              acc0.0<1>:f   r4.6<0;0>:f       acc0.0<1;0>:f     r26.0<1>:f       {Compacted}
        math.exp (16|M0)         r61.0<1>:f    r59.0<1;1,0>:f                   {@3,$14}
        mad (16|M0)              acc0.0<1>:f   r4.5<0;0>:f       acc0.0<1;0>:f     r26.0<1>:f       {Compacted}
        mul (16|M0)              r8.0<1>:f     r86.0<1;1,0>:f    acc2.0<1;1,0>:f 
(W)     mov (1|M0)               r76.0<1>:uw   0x1:uw                             
        mad (16|M0)              acc0.0<1>:f   r4.4<0;0>:f       acc0.0<1;0>:f     r26.0<1>:f       {Compacted}
        mul (16|M0)              acc2.0<1>:f   acc2.0<1;1,0>:f   r8.0<1;1,0>:f    {Compacted,F@2}
        mad (16|M0)              acc0.0<1>:f   r4.3<0;0>:f       acc0.0<1;0>:f     r26.0<1>:f       {Compacted}
        mul (16|M0)              acc2.0<1>:f   acc2.0<1;1,0>:f   8.333334e-03:f              
        mul (16|M0)              acc0.0<1>:f   r26.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r8.0<1;0>:f       r5.6<0>:f        {Compacted}
        mad (16|M0)              acc0.0<1>:f   r26.0<1;0>:f      acc0.0<1;0>:f     r26.0<1>:f       {Compacted}
        add (16|M0)              acc2.0<1>:f   r86.0<1;1,0>:f    acc2.0<1;1,0>:f 
        add (16|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        mul (16|M0)              r53.0<1>:f    r53.0<1;1,0>:f    acc0.0<1;1,0>:f  {$13.dst}
        mul (16|M0)              r61.0<1>:f    r61.0<1;1,0>:f    acc0.0<1;1,0>:f  {$14.dst}
        math.inv (16|M0)         r55.0<1>:f    r53.0<1;1,0>:f                   {@2,$15}
        math.inv (16|M0)         r63.0<1>:f    r61.0<1;1,0>:f                   {@1,$0}
(f0.1)  sel (16|M0)              acc0.0<1>:f   r53.0<1;1,0>:f    r55.0<1;1,0>:f   {Compacted,$15.dst}
(~f0.0) mov (16|M0)              r61.0<1>:ud   r63.0<1;1,0>:ud                  {$0.dst}
        add (16|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f   r61.0<1;1,0>:f   {Compacted,I@1}
        mul (16|M0)              r65.0<1>:f    acc0.0<1;1,0>:f   2.0:f               {Compacted}
        and (16|M0)   (eq)f0.0   r67.0<1>:d    r65.0<1;1,0>:d    2139095040:d               {F@1}
        and (16|M0)   (eq)f1.1   null<1>:d     r65.0<1;1,0>:d    8388607:d              
(f0.0)  sel (16|M0)              r70.0<1>:f    r69.0<0;1,0>:f    1.0:f               {Compacted}
        cmp (16|M0)   (ge)f0.0   null<1>:d     r67.0<1;1,0>:ud   0x64000000:ud              {A@1}
(f1.1)  sel (16|M0)              acc0.0<1>:uw  r76.0<0;1,0>:uw   0x0:uw             
(f0.0)  mov (16|M0)              r70.0<1>:ud   0x2F800000:ud                             
        cmp (16|M0)   (eq)f0.0   null<1>:d     r67.0<1;1,0>:d    0:w               {Compacted}
        mul (16|M0)              r72.0<1>:f    r65.0<1;1,0>:f    r70.0<1;1,0>:f   {Compacted,I@2}
(f0.0)  sel (16|M0)              acc4.0<1>:uw  r76.0<0;1,0>:uw   0x0:uw             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (16|M0)         r72.0<1>:f    r72.0<1;1,0>:f                   {$1}
        or (16|M0)    (ne)f0.0   null<1>:uw    acc4.0<1;1,0>:uw  acc0.0<1;1,0>:uw
        sync.nop                             null                             {Compacted,$1.dst}
        mul (16|M0)              acc0.0<1>:f   r72.0<1;1,0>:f    acc2.0<1;1,0>:f  {I@1}
        mul (16|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f   r70.0<1;1,0>:f   {Compacted}
(W)     not (1|M0)               f0.0<1>:uw    f0.0<0;1,0>:uw                   {Compacted}
(f0.0)  cmp (16|M0)   (eq)f0.0   null<1>:f     acc2.0<1;1,0>:f   r65.0<1;1,0>:f   {I@1}
(~f0.0) sel (16|M0)              r86.0<1>:f    acc0.0<1;1,0>:f   1.0:f              
        goto (16|M0)                         L3744                  L3776                
L3744:
        join (16|M0)                         L3776                                
L3760:
        mov (16|M0)              r86.0<1>:ud   0x7FFFFFFF:ud                              {F@1}
L3776:
        join (16|M0)                         L3928                                
L3792:
        add (16|M0)              acc0.0<1>:f   r86.0<1;1,0>:f    1.0:f               {Compacted,I@2}
        add (16|M0)              acc2.0<1>:f   r38.0<1;1,0>:f    1.0:f               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        mul (16|M0)              acc0.0<1>:f   r81.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mul (16|M0)              acc2.0<1>:f   r79.0<1;1,0>:f    acc2.0<1;1,0>:f 
        shl (16|M0)              r12.0<1>:d    r34.0<1;1,0>:d    2:w               {Compacted}
        mov (16|M0)              r10.0<2>:hf   acc0.0<1;1,0>:f                 
        mov (16|M0)              r8.0<2>:hf    acc2.0<1;1,0>:f                 
        mov (16|M0)              r8.1<2>:uw    r10.0<2;1,0>:uw                  {A@1}
        send.ugm (16|M0)         null     r12     r8:2    a0.0        0x24000504           {ExBSO,A@1,$2} // wr:2+2, rd:0; store.ugm.d32.a32.bss[a0.0]
L3928:
        join (16|M0)                         L3944                                
L3944:
(W)     mov (8|M0)               r255.0<1>:f   r30.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r255    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L3968:
(W)     mov (16|M0)              null<1>:ud    0xDE5BE63F:ud                             
(W)     mov (16|M0)              null<1>:ud    0x76F6FACC:ud                             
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
