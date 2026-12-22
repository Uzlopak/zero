// Variant simd16: ocloc output of a throwaway .cl with intel_reqd_sub_group_size(16), same math and one word per work-item. Not hand-edited.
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
(W)     mov (8|M0)               r20.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     shl (1|M0)               r2.0<1>:d     r20.1<0;1,0>:d    8:w               {Compacted,A@1}
        add3 (16|M0)             r79.0<1>:d    r2.0<0;0>:d       r1.0<1;0>:uw      r4.0<0>:d        {I@1}
        sync.nop                             null                             {Compacted,$2.dst}
        cmp (16|M0)   (lt)f1.1   null<1>:d     r79.0<1;1,0>:ud   r5.2<0;1,0>:ud   {I@1}
(~f1.1) goto (16|M0)                         L4008                  L4008                
L368:
(W)     mul (8|M0)               acc0.0<1>:ud  r79.0<1;1,0>:ud   0x8E39:uw             
        mach (8|M0)              r2.0<1>:ud    r79.0<1;1,0>:ud   0x38E38E39:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:ud  r80.0<1;1,0>:ud   0x8E39:uw             
        mach (8|M8)              r3.0<1>:ud    r80.0<1;1,0>:ud   0x38E38E39:ud              {AccWrEn,$1.dst}
(W)     mov (1|M0)               a0.0<1>:ud    r5.3<0;1,0>:d                    {A@1}
        shr (16|M0)              r6.0<1>:ud    r2.0<1;1,0>:ud    9:w               {I@2}
(W)     mul (8|M0)               acc0.0<1>:d   r6.0<1;1,0>:d     0xF700:uw              {I@1}
        mach (8|M0)              r6.0<1>:d     r6.0<1;1,0>:d     536868608:d              
(W)     mul (8|M8)               acc0.0<1>:d   r7.0<1;1,0>:d     0xF700:uw             
        shl (16|M0)              r8.0<1>:d     r79.0<1;1,0>:d    3:w               {Compacted}
        mach (8|M8)              r7.0<1>:d     r7.0<1;1,0>:d     536868608:d              
        send.ugm (16|M0)         r10      r8      null:0  a0.0        0x24401500           {ExBSO,A@2,$3} // wr:2+0, rd:4; load.ugm.d32x2.a32.bss[a0.0]
        add (16|M0)              r6.0<1>:d     r6.0<1;1,0>:d     r79.0<1;1,0>:d   {Compacted,I@1}
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        shl (16|M0)              r6.0<1>:d     r6.0<1;1,0>:d     3:w               {Compacted,I@2}
(W)     mov (1|M0)               r24.0<1>:ud   0x3D372713:ud                             
        send.ugm (16|M0)         r14      r6      null:0  a0.0        0x24401500           {ExBSO,A@2,$4} // wr:2+0, rd:4; load.ugm.d32x2.a32.bss[a0.0]
(W)     mov (1|M0)               r25.0<1>:ud   0x3F800000:ud                             
(W)     mov (1|M0)               r4.3<1>:ud    0x3F000000:ud                             
(W)     mov (1|M0)               r4.4<1>:ud    0x3E2AAAAA:ud                             
(W)     mov (1|M0)               r4.5<1>:ud    0x3D2AA9C1:ud                             
(W)     mov (1|M0)               r4.6<1>:ud    0x3C088908:ud                             
(W)     mov (1|M0)               r4.7<1>:ud    0x39506967:ud                             
(W)     mov (1|M0)               r5.0<1>:ud    0x3AB743CE:ud                             
(W)     mov (1|M0)               r5.1<1>:ud    0xB5BFBE8E:ud                             
(W)     mov (1|M0)               r94.0<1>:f    0xBF317200:f                              
(W)     mov (1|M0)               r5.6<1>:f     1.442695e+00:f                              
(W)     mov (1|M0)               r5.7<1>:f     0x3E2AAAAB:f                              
        sync.nop                             null                             {Compacted,$4.dst}
        add (16|M0)              r18.0<1>:f    r10.0<1;1,0>:f    r14.0<1;1,0>:f   {Compacted,$3.dst}
        mul (16|M0)              acc2.0<1>:f   r18.0<1;1,0>:f    r18.0<1;1,0>:f   {Compacted,F@1}
        mul (16|M0)              r26.0<1>:f    r18.0<1;1,0>:f    7.978846e-01:f              
        mad (16|M0)              r28.0<1>:f    r25.0<0;0>:f      acc2.0<1;0>:f     r24.0<0>:f       {Compacted,I@7}
        add (16|M0)              r30.0<1>:f    r12.0<1;1,0>:f    r16.0<1;1,0>:f   {Compacted}
        mul (16|M0)              r86.0<1>:f    r26.0<1;1,0>:f    r28.0<1;1,0>:f   {Compacted,F@2}
        mul (16|M0)              r34.0<1>:f    r30.0<1;1,0>:f    r30.0<1;1,0>:f   {Compacted,F@2}
        cmp (16|M0)   (eq)f1.0   null<1>:f     r86.0<1;1,0>:f    r86.0<1;1,0>:f   {F@2}
        mul (16|M0)              r36.0<1>:f    r30.0<1;1,0>:f    7.978846e-01:f              
        mad (16|M0)              r38.0<1>:f    r25.0<0;0>:f      r34.0<1;0>:f      r24.0<0>:f       {Compacted,F@3}
        mul (16|M0)              r81.0<1>:f    r18.0<1;1,0>:f    0.5:f               {Compacted}
        mul (16|M0)              r83.0<1>:f    r30.0<1;1,0>:f    0.5:f               {Compacted}
        mul (16|M0)              r90.0<1>:f    r36.0<1;1,0>:f    r38.0<1;1,0>:f   {Compacted,F@3}
(~f1.0) goto (16|M0)                         L2344                  L2344                
L944:
        cmp (16|M0)   (lt)f1.0   null<1>:f     (abs)r86.0<1;1,0>:f  9.227935e-04:f            {I@1}
(f1.0)  goto (16|M0)                         L2344                  L2376                
L976:
        cmp (16|M0)   (lt)f0.1   null<1>:f     (abs)r86.0<1;1,0>:f  0x3EACB527:f           
(f0.1)  goto (16|M0)                         L1632                  L1632                
L1008:
        cmp (16|M0)   (lt)f0.0   null<1>:f     (abs)r86.0<1;1,0>:f  0x41987E0C:f           
(f0.0)  goto (16|M0)                         L1096                  L1096                
L1040:
        cmp (16|M0)   (gt)f0.1   null<1>:f     r86.0<1;1,0>:f    0.0:f               {I@2}
(W)     mov (1|M0)               r2.0<1>:ud    0x3F800000:ud                             
(f0.1)  sel (16|M0)              r86.0<1>:f    r2.0<0;1,0>:f     -1.0:f               {Compacted,I@1}
        goto (16|M0)                         L1096                  L2376                
L1096:
        join (16|M0)                         L1632                                
L1112:
        mul (16|M0)              acc0.0<1>:f   r86.0<1;1,0>:f    2.0:f               {Compacted,F@1}
        mad (16|M0)              acc2.0<1>:f   r4.3<0;0>:f       acc0.0<1;0>:f     r5.6<0>:f       
        rndd (16|M0)             acc2.0<1>:f   acc2.0<1;1,0>:f                 
        mad (16|M0)              r14.0<1>:f    acc0.0<1;0>:f     acc2.0<1;0>:f     r94.0<0>:f      
        mad (16|M0)              r18.0<1>:f    r14.0<1;0>:f      acc2.0<1;0>:f     r5.1<0>:f        {Compacted,F@1}
        mad (16|M0)              r24.0<1>:f    r5.0<0;0>:f       r18.0<1;0>:f      r4.7<0>:f        {Compacted,F@1}
        mad (16|M0)              r28.0<1>:f    r4.6<0;0>:f       r24.0<1;0>:f      r18.0<1>:f       {Compacted,F@1}
        mad (16|M0)              r32.0<1>:f    r4.5<0;0>:f       r28.0<1;0>:f      r18.0<1>:f       {Compacted,F@1}
        mad (16|M0)              r36.0<1>:f    r4.4<0;0>:f       r32.0<1;0>:f      r18.0<1>:f       {Compacted,F@1}
        add (16|M0)              r44.0<1>:f    acc2.0<1;1,0>:f   0.0:f               {Compacted}
        mul (16|M0)              r22.0<1>:f    r18.0<1;1,0>:f    r18.0<1;1,0>:f   {Compacted}
        mad (16|M0)              acc2.0<1>:f   r4.3<0;0>:f       r36.0<1;0>:f      r18.0<1>:f       {Compacted,F@3}
        math.exp (16|M0)         r46.0<1>:f    r44.0<1;1,0>:f                   {@3,$5}
        cmp (16|M0)   (lt)f1.1   null<1>:f     acc0.0<1;1,0>:f   -105.0:f              
        cmp (16|M0)   (gt)f1.0   null<1>:f     acc0.0<1;1,0>:f   105.0:f              
        mad (16|M0)              acc0.0<1>:f   r18.0<1;0>:f      acc2.0<1;0>:f     r22.0<1>:f       {Compacted,F@4}
        add (16|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        mul (16|M0)              r46.0<1>:f    r46.0<1;1,0>:f    acc0.0<1;1,0>:f  {$5.dst}
(f1.1)  mov (16|M0)              r46.0<1>:ud   0x0:ud                              {F@1}
(f1.0)  mov (16|M0)              r46.0<1>:ud   0x7F800000:ud                             
        add (16|M0)              r50.0<1>:f    r46.0<1;1,0>:f    1.0:f               {Compacted,I@1}
        and (16|M0)   (eq)f0.0   r52.0<1>:d    r50.0<1;1,0>:d    2139095040:d               {F@1}
        and (16|M0)   (eq)f1.0   null<1>:d     r50.0<1;1,0>:d    8388607:d              
        cmp (16|M0)   (eq)f1.1   null<1>:d     r52.0<1;1,0>:d    0:w               {I@2}
        cmp (16|M0)   (ge)f0.1   null<1>:d     r52.0<1;1,0>:ud   0x64000000:ud             
(W)     mov (1|M0)               r61.0<1>:uw   0x1:uw                             
(W)     mov (1|M0)               r54.0<1>:ud   0x4F800000:ud                             
(f1.1)  sel (16|M0)              acc0.0<1>:uw  r61.0<0;1,0>:uw   0x0:uw              {I@2}
(f1.0)  sel (16|M0)              acc2.0<1>:uw  r61.0<0;1,0>:uw   0x0:uw             
(f0.0)  sel (16|M0)              r55.0<1>:f    r54.0<0;1,0>:f    1.0:f               {Compacted,I@3}
(f0.1)  mov (16|M0)              r55.0<1>:ud   0x2F800000:ud                              {F@1}
        or (16|M0)    (ne)f1.1   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
        mul (16|M0)              r57.0<1>:f    r50.0<1;1,0>:f    r55.0<1;1,0>:f   {Compacted,I@2}
        math.inv (16|M0)         r57.0<1>:f    r57.0<1;1,0>:f                   {@1,$6}
(W)     not (1|M0)               f1.1<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
        add (16|M0)              acc0.0<1>:f   r46.0<1;1,0>:f    -1.0:f               {Compacted,I@2}
        mul (16|M0)              acc2.0<1>:f   r57.0<1;1,0>:f    acc0.0<1;1,0>:f  {$6.dst}
(f1.1)  cmp (16|M0)   (eq)f1.1   null<1>:f     acc0.0<1;1,0>:f   r50.0<1;1,0>:f   {I@1}
        mul (16|M0)              acc0.0<1>:f   acc2.0<1;1,0>:f   r55.0<1;1,0>:f   {Compacted}
(~f1.1) sel (16|M0)              r86.0<1>:f    acc0.0<1;1,0>:f   1.0:f              
        goto (16|M0)                         L1632                  L2376                
L1632:
        join (16|M0)                         L2344                                
L1648:
        mad (16|M0)              acc0.0<1>:f   r4.3<0;0>:f       (abs)r86.0<1;0>:f  r5.6<0>:f       {F@1}
        rndd (16|M0)             acc0.0<1>:f   acc0.0<1;1,0>:f                 
        mad (16|M0)              acc2.0<1>:f   (abs)r86.0<1;0>:f  acc0.0<1;0>:f    r94.0<0>:f      
        mad (16|M0)              r26.0<1>:f    acc2.0<1;0>:f     acc0.0<1;0>:f     r5.1<0>:f       
        mad (16|M0)              acc2.0<1>:f   r5.0<0;0>:f       r26.0<1;0>:f      r4.7<0>:f        {Compacted,F@1}
        mad (16|M0)              acc2.0<1>:f   r4.6<0;0>:f       acc2.0<1;0>:f     r26.0<1>:f       {Compacted}
        cmp (16|M0)   (ge)f1.1   null<1>:f     r86.0<1;1,0>:f    0.0:f              
        cmp (16|M0)   (le)f1.0   null<1>:f     r86.0<1;1,0>:f    0.0:f              
        mad (16|M0)              acc2.0<1>:f   r4.5<0;0>:f       acc2.0<1;0>:f     r26.0<1>:f       {Compacted}
(W)     mov (1|M0)               r50.0<1>:ud   0xC0000000:ud                             
        mad (16|M0)              acc2.0<1>:f   r4.4<0;0>:f       acc2.0<1;0>:f     r26.0<1>:f       {Compacted}
(f1.1)  sel (16|M0)              r51.0<1>:f    r50.0<0;1,0>:f    2.0:f               {Compacted,I@1}
(f1.0)  sel (16|M0)              r59.0<1>:f    r50.0<0;1,0>:f    2.0:f               {Compacted}
        mad (16|M0)              acc2.0<1>:f   r4.3<0;0>:f       acc2.0<1;0>:f     r26.0<1>:f       {Compacted}
        add (16|M0)              r51.0<1>:f    r51.0<1;1,0>:f    acc0.0<1;1,0>:f  {F@3}
        add (16|M0)              r59.0<1>:f    r59.0<1;1,0>:f    acc0.0<1;1,0>:f  {F@3}
        mul (16|M0)              acc0.0<1>:f   r26.0<1;1,0>:f    acc2.0<1;1,0>:f 
        math.exp (16|M0)         r53.0<1>:f    r51.0<1;1,0>:f                   {@3,$7}
        mad (16|M0)              acc0.0<1>:f   r26.0<1;0>:f      acc0.0<1;0>:f     r26.0<1>:f       {Compacted}
        math.exp (16|M0)         r61.0<1>:f    r59.0<1;1,0>:f                   {@3,$8}
        add (16|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        mul (16|M0)              r53.0<1>:f    r53.0<1;1,0>:f    acc0.0<1;1,0>:f  {$7.dst}
        mul (16|M0)              r61.0<1>:f    r61.0<1;1,0>:f    acc0.0<1;1,0>:f  {$8.dst}
        math.inv (16|M0)         r55.0<1>:f    r53.0<1;1,0>:f                   {@2,$9}
        mul (16|M0)              acc0.0<1>:f   r86.0<1;1,0>:f    r86.0<1;1,0>:f   {Compacted}
        math.inv (16|M0)         r63.0<1>:f    r61.0<1;1,0>:f                   {@2,$10}
(f1.1)  sel (16|M0)              acc2.0<1>:f   r53.0<1;1,0>:f    r55.0<1;1,0>:f   {Compacted,$9.dst}
(~f1.0) mov (16|M0)              r61.0<1>:ud   r63.0<1;1,0>:ud                  {$10.dst}
        add (16|M0)              acc2.0<1>:f   acc2.0<1;1,0>:f   r61.0<1;1,0>:f   {Compacted,I@1}
        mul (16|M0)              r65.0<1>:f    acc2.0<1;1,0>:f   2.0:f               {Compacted}
        and (16|M0)   (eq)f1.1   r67.0<1>:d    r65.0<1;1,0>:d    2139095040:d               {F@1}
        and (16|M0)   (eq)f0.1   null<1>:d     r65.0<1;1,0>:d    8388607:d              
        cmp (16|M0)   (eq)f1.0   null<1>:d     r67.0<1;1,0>:d    0:w               {I@2}
        cmp (16|M0)   (ge)f0.0   null<1>:d     r67.0<1;1,0>:ud   0x64000000:ud             
(W)     mov (1|M0)               r76.0<1>:uw   0x1:uw                             
(W)     mov (1|M0)               r69.0<1>:ud   0x4F800000:ud                             
        mul (16|M0)              r8.0<1>:f     r86.0<1;1,0>:f    acc0.0<1;1,0>:f 
(f1.0)  sel (16|M0)              r77.0<1>:uw   r76.0<0;1,0>:uw   0x0:uw              {Compacted,I@2}
(f0.1)  sel (16|M0)              r78.0<1>:uw   r76.0<0;1,0>:uw   0x0:uw              {Compacted}
(f1.1)  sel (16|M0)              r70.0<1>:f    r69.0<0;1,0>:f    1.0:f               {Compacted,I@3}
(f0.0)  mov (16|M0)              r70.0<1>:ud   0x2F800000:ud                              {F@1}
        mul (16|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f   r8.0<1;1,0>:f    {Compacted}
        or (16|M0)    (ne)f1.0   null<1>:uw    r77.0<1;1,0>:uw   r78.0<1;1,0>:uw  {I@2}
        mul (16|M0)              r72.0<1>:f    r65.0<1;1,0>:f    r70.0<1;1,0>:f   {Compacted,I@2}
        mul (16|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f   8.333334e-03:f              
        math.inv (16|M0)         r72.0<1>:f    r72.0<1;1,0>:f                   {@2,$11}
(W)     not (1|M0)               f1.0<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r8.0<1;0>:f       r5.7<0>:f        {Compacted}
        add (16|M0)              acc0.0<1>:f   r86.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mul (16|M0)              acc2.0<1>:f   r72.0<1;1,0>:f    acc0.0<1;1,0>:f  {$11.dst}
(f1.0)  cmp (16|M0)   (eq)f1.0   null<1>:f     acc0.0<1;1,0>:f   r65.0<1;1,0>:f   {I@1}
        mul (16|M0)              acc0.0<1>:f   acc2.0<1;1,0>:f   r70.0<1;1,0>:f   {Compacted}
(~f1.0) sel (16|M0)              r86.0<1>:f    acc0.0<1;1,0>:f   1.0:f              
        goto (16|M0)                         L2344                  L2376                
L2344:
        join (16|M0)                         L2376                                
L2360:
        mov (16|M0)              r86.0<1>:ud   0x7FFFFFFF:ud                              {F@1}
L2376:
        join (16|M0)                         L4008                                
L2392:
        cmp (16|M0)   (eq)f1.1   null<1>:f     r90.0<1;1,0>:f    r90.0<1;1,0>:f  
(~f1.1) goto (16|M0)                         L3824                  L3824                
L2424:
        cmp (16|M0)   (lt)f1.0   null<1>:f     (abs)r90.0<1;1,0>:f  9.227935e-04:f           
(f1.0)  goto (16|M0)                         L3824                  L3856                
L2456:
        cmp (16|M0)   (lt)f0.1   null<1>:f     (abs)r90.0<1;1,0>:f  0x3EACB527:f           
(f0.1)  goto (16|M0)                         L3112                  L3112                
L2488:
        cmp (16|M0)   (lt)f0.0   null<1>:f     (abs)r90.0<1;1,0>:f  0x41987E0C:f           
(f0.0)  goto (16|M0)                         L2576                  L2576                
L2520:
        cmp (16|M0)   (gt)f1.0   null<1>:f     r90.0<1;1,0>:f    0.0:f               {I@3}
(W)     mov (1|M0)               r2.0<1>:ud    0x3F800000:ud                             
(f1.0)  sel (16|M0)              r90.0<1>:f    r2.0<0;1,0>:f     -1.0:f               {Compacted,I@1}
        goto (16|M0)                         L2576                  L3856                
L2576:
        join (16|M0)                         L3112                                
L2592:
        mul (16|M0)              acc0.0<1>:f   r90.0<1;1,0>:f    2.0:f               {Compacted,F@1}
        mad (16|M0)              acc2.0<1>:f   r4.3<0;0>:f       acc0.0<1;0>:f     r5.6<0>:f       
        rndd (16|M0)             acc2.0<1>:f   acc2.0<1;1,0>:f                 
        mad (16|M0)              r14.0<1>:f    acc0.0<1;0>:f     acc2.0<1;0>:f     r94.0<0>:f      
        mad (16|M0)              r18.0<1>:f    r14.0<1;0>:f      acc2.0<1;0>:f     r5.1<0>:f        {Compacted,F@1}
        mad (16|M0)              r24.0<1>:f    r5.0<0;0>:f       r18.0<1;0>:f      r4.7<0>:f        {Compacted,F@1}
        mad (16|M0)              r28.0<1>:f    r4.6<0;0>:f       r24.0<1;0>:f      r18.0<1>:f       {Compacted,F@1}
        mad (16|M0)              r32.0<1>:f    r4.5<0;0>:f       r28.0<1;0>:f      r18.0<1>:f       {Compacted,F@1}
        mad (16|M0)              r36.0<1>:f    r4.4<0;0>:f       r32.0<1;0>:f      r18.0<1>:f       {Compacted,F@1}
        add (16|M0)              r44.0<1>:f    acc2.0<1;1,0>:f   0.0:f               {Compacted}
        mul (16|M0)              r22.0<1>:f    r18.0<1;1,0>:f    r18.0<1;1,0>:f   {Compacted}
        mad (16|M0)              acc2.0<1>:f   r4.3<0;0>:f       r36.0<1;0>:f      r18.0<1>:f       {Compacted,F@3}
        math.exp (16|M0)         r46.0<1>:f    r44.0<1;1,0>:f                   {@3,$12}
        cmp (16|M0)   (lt)f1.1   null<1>:f     acc0.0<1;1,0>:f   -105.0:f              
        cmp (16|M0)   (gt)f1.0   null<1>:f     acc0.0<1;1,0>:f   105.0:f              
        mad (16|M0)              acc0.0<1>:f   r18.0<1;0>:f      acc2.0<1;0>:f     r22.0<1>:f       {Compacted,F@4}
        add (16|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        mul (16|M0)              r46.0<1>:f    r46.0<1;1,0>:f    acc0.0<1;1,0>:f  {$12.dst}
(f1.1)  mov (16|M0)              r46.0<1>:ud   0x0:ud                              {F@1}
(f1.0)  mov (16|M0)              r46.0<1>:ud   0x7F800000:ud                             
        add (16|M0)              r50.0<1>:f    r46.0<1;1,0>:f    1.0:f               {Compacted,I@1}
        and (16|M0)   (eq)f0.1   r52.0<1>:d    r50.0<1;1,0>:d    2139095040:d               {F@1}
(W)     mov (1|M0)               r54.0<1>:ud   0x4F800000:ud                             
        and (16|M0)   (eq)f0.0   null<1>:d     r50.0<1;1,0>:d    8388607:d              
(f0.1)  sel (16|M0)              r55.0<1>:f    r54.0<0;1,0>:f    1.0:f               {Compacted,I@2}
        cmp (16|M0)   (ge)f0.1   null<1>:d     r52.0<1;1,0>:ud   0x64000000:ud              {F@1}
(W)     mov (1|M0)               r61.0<1>:uw   0x1:uw                             
        add (16|M0)              acc0.0<1>:f   r46.0<1;1,0>:f    -1.0:f               {Compacted}
(f0.1)  mov (16|M0)              r55.0<1>:ud   0x2F800000:ud                             
        cmp (16|M0)   (eq)f0.1   null<1>:d     r52.0<1;1,0>:d    0:w              
(f0.0)  sel (16|M0)              r63.0<1>:uw   r61.0<0;1,0>:uw   0x0:uw              {Compacted,I@3}
(f0.1)  sel (16|M0)              acc2.0<1>:uw  r61.0<0;1,0>:uw   0x0:uw             
        or (16|M0)    (ne)f0.1   null<1>:uw    acc2.0<1;1,0>:uw  r63.0<1;1,0>:uw  {I@2}
        mul (16|M0)              r57.0<1>:f    r50.0<1;1,0>:f    r55.0<1;1,0>:f   {Compacted}
        math.inv (16|M0)         r57.0<1>:f    r57.0<1;1,0>:f                   {@1,$13}
(W)     not (1|M0)               f0.1<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
        sync.nop                             null                             {Compacted,$13.dst}
        mul (16|M0)              acc2.0<1>:f   r57.0<1;1,0>:f    acc0.0<1;1,0>:f  {A@2}
        mul (16|M0)              acc2.0<1>:f   acc2.0<1;1,0>:f   r55.0<1;1,0>:f   {Compacted}
(f0.1)  cmp (16|M0)   (eq)f0.1   null<1>:f     acc0.0<1;1,0>:f   r50.0<1;1,0>:f   {I@1}
(~f0.1) sel (16|M0)              r90.0<1>:f    acc2.0<1;1,0>:f   1.0:f              
        goto (16|M0)                         L3112                  L3856                
L3112:
        join (16|M0)                         L3824                                
L3128:
        mad (16|M0)              acc0.0<1>:f   r4.3<0;0>:f       (abs)r90.0<1;0>:f  r5.6<0>:f       {F@1}
        rndd (16|M0)             acc0.0<1>:f   acc0.0<1;1,0>:f                 
        mad (16|M0)              acc2.0<1>:f   (abs)r90.0<1;0>:f  acc0.0<1;0>:f    r94.0<0>:f      
        mad (16|M0)              r26.0<1>:f    acc2.0<1;0>:f     acc0.0<1;0>:f     r5.1<0>:f       
        mad (16|M0)              acc2.0<1>:f   r5.0<0;0>:f       r26.0<1;0>:f      r4.7<0>:f        {Compacted,F@1}
        mad (16|M0)              acc2.0<1>:f   r4.6<0;0>:f       acc2.0<1;0>:f     r26.0<1>:f       {Compacted}
        cmp (16|M0)   (ge)f0.1   null<1>:f     r90.0<1;1,0>:f    0.0:f              
        cmp (16|M0)   (le)f0.0   null<1>:f     r90.0<1;1,0>:f    0.0:f              
        mad (16|M0)              acc2.0<1>:f   r4.5<0;0>:f       acc2.0<1;0>:f     r26.0<1>:f       {Compacted}
(W)     mov (1|M0)               r50.0<1>:ud   0xC0000000:ud                             
        mad (16|M0)              acc2.0<1>:f   r4.4<0;0>:f       acc2.0<1;0>:f     r26.0<1>:f       {Compacted}
(f0.1)  sel (16|M0)              r51.0<1>:f    r50.0<0;1,0>:f    2.0:f               {Compacted,I@1}
(f0.0)  sel (16|M0)              r59.0<1>:f    r50.0<0;1,0>:f    2.0:f               {Compacted}
        mad (16|M0)              acc2.0<1>:f   r4.3<0;0>:f       acc2.0<1;0>:f     r26.0<1>:f       {Compacted}
        add (16|M0)              r51.0<1>:f    r51.0<1;1,0>:f    acc0.0<1;1,0>:f  {F@3}
        add (16|M0)              r59.0<1>:f    r59.0<1;1,0>:f    acc0.0<1;1,0>:f  {F@3}
        mul (16|M0)              acc0.0<1>:f   r26.0<1;1,0>:f    acc2.0<1;1,0>:f 
        math.exp (16|M0)         r53.0<1>:f    r51.0<1;1,0>:f                   {@3,$14}
        mad (16|M0)              acc0.0<1>:f   r26.0<1;0>:f      acc0.0<1;0>:f     r26.0<1>:f       {Compacted}
        math.exp (16|M0)         r61.0<1>:f    r59.0<1;1,0>:f                   {@3,$15}
        add (16|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        mul (16|M0)              r53.0<1>:f    r53.0<1;1,0>:f    acc0.0<1;1,0>:f  {$14.dst}
        mul (16|M0)              r61.0<1>:f    r61.0<1;1,0>:f    acc0.0<1;1,0>:f  {$15.dst}
        math.inv (16|M0)         r55.0<1>:f    r53.0<1;1,0>:f                   {@2,$0}
(W)     mov (1|M0)               r69.0<1>:ud   0x4F800000:ud                             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (16|M0)         r63.0<1>:f    r61.0<1;1,0>:f                   {$1}
(f0.1)  sel (16|M0)              acc0.0<1>:f   r53.0<1;1,0>:f    r55.0<1;1,0>:f   {Compacted,$0.dst}
(~f0.0) mov (16|M0)              r61.0<1>:ud   r63.0<1;1,0>:ud                  {$1.dst}
        add (16|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f   r61.0<1;1,0>:f   {Compacted,I@1}
        mul (16|M0)              r65.0<1>:f    acc0.0<1;1,0>:f   2.0:f               {Compacted}
        and (16|M0)   (eq)f0.0   r67.0<1>:d    r65.0<1;1,0>:d    2139095040:d               {F@1}
        and (16|M0)   (eq)f1.1   null<1>:d     r65.0<1;1,0>:d    8388607:d              
(f0.0)  sel (16|M0)              r70.0<1>:f    r69.0<0;1,0>:f    1.0:f               {Compacted}
        cmp (16|M0)   (ge)f0.0   null<1>:d     r67.0<1;1,0>:ud   0x64000000:ud              {A@1}
        mul (16|M0)              acc0.0<1>:f   r90.0<1;1,0>:f    r90.0<1;1,0>:f   {Compacted}
(f0.0)  mov (16|M0)              r70.0<1>:ud   0x2F800000:ud                             
        cmp (16|M0)   (eq)f0.0   null<1>:d     r67.0<1;1,0>:d    0:w               {Compacted}
(W)     mov (1|M0)               r76.0<1>:uw   0x1:uw                             
        mul (16|M0)              r8.0<1>:f     r90.0<1;1,0>:f    acc0.0<1;1,0>:f 
(f0.0)  sel (16|M0)              r77.0<1>:uw   r76.0<0;1,0>:uw   0x0:uw              {Compacted,I@1}
(f1.1)  sel (16|M0)              r78.0<1>:uw   r76.0<0;1,0>:uw   0x0:uw              {Compacted}
        mul (16|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f   r8.0<1;1,0>:f    {Compacted,F@1}
        or (16|M0)    (ne)f0.0   null<1>:uw    r77.0<1;1,0>:uw   r78.0<1;1,0>:uw  {I@1}
        mul (16|M0)              r72.0<1>:f    r65.0<1;1,0>:f    r70.0<1;1,0>:f   {Compacted}
        mul (16|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f   8.333334e-03:f              
        math.inv (16|M0)         r72.0<1>:f    r72.0<1;1,0>:f                   {@2,$2}
(W)     not (1|M0)               f0.0<1>:uw    f0.0<0;1,0>:uw                   {Compacted}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r8.0<1;0>:f       r5.7<0>:f        {Compacted}
        add (16|M0)              acc0.0<1>:f   r90.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mul (16|M0)              acc2.0<1>:f   r72.0<1;1,0>:f    acc0.0<1;1,0>:f  {$2.dst}
(f0.0)  cmp (16|M0)   (eq)f0.0   null<1>:f     acc0.0<1;1,0>:f   r65.0<1;1,0>:f   {I@1}
        mul (16|M0)              acc0.0<1>:f   acc2.0<1;1,0>:f   r70.0<1;1,0>:f   {Compacted}
(~f0.0) sel (16|M0)              r90.0<1>:f    acc0.0<1;1,0>:f   1.0:f              
        goto (16|M0)                         L3824                  L3856                
L3824:
        join (16|M0)                         L3856                                
L3840:
        mov (16|M0)              r90.0<1>:ud   0x7FFFFFFF:ud                              {F@1}
L3856:
        join (16|M0)                         L4008                                
L3872:
        add (16|M0)              acc0.0<1>:f   r90.0<1;1,0>:f    1.0:f               {Compacted,I@2}
        add (16|M0)              acc2.0<1>:f   r86.0<1;1,0>:f    1.0:f               {Compacted}
        mul (16|M0)              acc0.0<1>:f   r83.0<1;1,0>:f    acc0.0<1;1,0>:f 
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mul (16|M0)              acc2.0<1>:f   r81.0<1;1,0>:f    acc2.0<1;1,0>:f 
        mov (16|M0)              r10.0<2>:hf   acc0.0<1;1,0>:f                 
        shl (16|M0)              r12.0<1>:d    r79.0<1;1,0>:d    2:w               {Compacted}
        mov (16|M0)              r8.0<2>:hf    acc2.0<1;1,0>:f                 
        mov (16|M0)              r8.1<2>:uw    r10.0<2;1,0>:uw                  {A@1}
        send.ugm (16|M0)         null     r12     r8:2    a0.0        0x24000504           {ExBSO,A@1,$3} // wr:2+2, rd:0; store.ugm.d32.a32.bss[a0.0]
L4008:
        join (16|M0)                         L4024                                
L4024:
(W)     mov (8|M0)               r127.0<1>:f   r20.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L4048:
(W)     mov (16|M0)              null<1>:ud    0x6461736A:ud                             
(W)     mov (16|M0)              null<1>:ud    0xEFFAF70F:ud                             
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
