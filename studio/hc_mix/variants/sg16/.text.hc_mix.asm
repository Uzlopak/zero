// hc_mix as ocloc compiles a copy of the shipped hc_mix.cl with intel_reqd_sub_group_size(16): SIMD16 logical subgroup, not hand-edited.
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
        sync.nop                             null                             {Compacted,$2.dst}
(W)     cmp (16|M0)   (eq)f1.0   null<1>:d     r5.2<0;1,0>:d     0:w               {A@1}
        sync.nop                             null                             {Compacted,$1.dst}
(W)     shl (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     7:w               {Compacted,I@3}
        add3 (16|M0)             r6.0<1>:d     r3.0<0;0>:d       r1.0<1;0>:uw      r4.0<0>:d        {I@1}
(~f1.0) goto (16|M0)                         L400                  L400                
L368:
        mov (16|M0)              r8.0<1>:d     -1:w                              
        goto (16|M0)                         L400                  L784                
L400:
        join (16|M0)                         L784                                
L416:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r4.3<1>:f     r5.2<0;1,0>:ud                   {A@1}
(W)     mov (1|M0)               r83.0<1>:f    0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r4.4<1>:f     r4.3<0;1,0>:f                    {@2,$3}
        mov (16|M0)              r10.0<1>:f    r6.0<1;1,0>:ud                   {Compacted,I@6}
        sync.nop                             null                             {Compacted,$3.dst}
(W)     mad (1|M0)               r3.3<1>:f     r4.4<0;0>:f       r83.0<0;0>:f      r4.4<0>:f        {F@2}
(W)     mov (1|M0)               r3.1<1>:ud    r4.3<0;1,0>:f                   
        mov (16|M0)              r14.0<1>:ud   r10.0<1;1,0>:f                   {F@2}
        mul (16|M0)              r12.0<1>:f    r10.0<1;1,0>:f    r3.3<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r3.2<1>:d     r5.2<0;1,0>:d     -r3.1<0;1,0>:d   {I@2}
        add (16|M0)              r14.0<1>:d    r6.0<1;1,0>:d     -r14.0<1;1,0>:d  {Compacted,I@2}
        mov (16|M0)              r18.0<1>:ud   r12.0<1;1,0>:f                   {F@1}
(W)     mov (1|M0)               r4.5<1>:f     r3.2<0;1,0>:ud                   {I@3}
        mov (16|M0)              r16.0<1>:f    r14.0<1;1,0>:ud                  {Compacted,I@2}
        mov (16|M0)              r22.0<1>:f    r18.0<1;1,0>:ud                  {Compacted,I@1}
        mad (16|M0)              acc0.0<1>:f   r10.0<1;0>:f      r22.0<1;0>:f      -r4.3<0>:f       {Compacted,F@1}
        mad (16|M0)              acc2.0<1>:f   r16.0<1;0>:f      r22.0<1;0>:f      -r4.5<0>:f       {Compacted}
        add (16|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f   acc2.0<1;1,0>:f 
        mul (16|M0)              r28.0<1>:f    r3.3<0;1,0>:f     acc0.0<1;1,0>:f 
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
        mov (16|M0)              r30.0<1>:ud   r28.0<1;1,0>:f                   {A@1}
        add (16|M0)              r32.0<1>:d    r30.0<1;1,0>:d    r18.0<1;1,0>:d   {Compacted,I@1}
(W)     mul (8|M0)               acc0.0<1>:d   r32.0<1;1,0>:d    r5.4<0;1,0>:uw   {Compacted,I@1}
        mach (8|M0)              r32.0<1>:d    r32.0<1;1,0>:d    r5.2<0;1,0>:d    {Compacted}
(W)     mul (8|M8)               acc0.0<1>:d   r33.0<1;1,0>:d    r5.4<0;1,0>:uw  
        mach (8|M8)              r33.0<1>:d    r33.0<1;1,0>:d    r5.2<0;1,0>:d    {Compacted}
        add (16|M0)              r32.0<1>:d    r6.0<1;1,0>:d     -r32.0<1;1,0>:d  {Compacted,I@1}
        cmp (16|M0)   (ge)f1.1   r36.0<1>:ud   r32.0<1;1,0>:ud   r5.2<0;1,0>:ud   {I@1}
        add3 (16|M0)             r8.0<1>:d     r30.0<1;0>:d      r18.0<1;0>:d      -r36.0<1>:d      {I@1}
L784:
        join (16|M0)                         L800                                
L800:
(W)     cmp (16|M0)   (eq)f0.1   null<1>:d     r5.3<0;1,0>:d     0:w              
(~f0.1) goto (16|M0)                         L864                  L864                
L832:
        mov (16|M0)              r34.0<1>:ud   0x0:ud                             
        goto (16|M0)                         L864                  L1656                
L864:
        join (16|M0)                         L1656                                
L880:
(W)     mul (8|M0)               acc0.0<1>:d   r8.0<1;1,0>:d     r5.4<0;1,0>:uw   {Compacted,I@7}
        mach (8|M0)              r38.0<1>:d    r8.0<1;1,0>:d     r5.2<0;1,0>:d    {Compacted}
(W)     mul (8|M8)               acc0.0<1>:d   r9.0<1;1,0>:d     r5.4<0;1,0>:uw  
        mach (8|M8)              r39.0<1>:d    r9.0<1;1,0>:d     r5.2<0;1,0>:d    {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r8.0<1;1,0>:d     r5.6<0;1,0>:uw   {Compacted}
        mach (8|M0)              r40.0<1>:d    r8.0<1;1,0>:d     r5.3<0;1,0>:d    {Compacted}
(W)     mul (8|M8)               acc0.0<1>:d   r9.0<1;1,0>:d     r5.6<0;1,0>:uw  
        mach (8|M8)              r41.0<1>:d    r9.0<1;1,0>:d     r5.3<0;1,0>:d    {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r40.0<1;1,0>:d    r5.4<0;1,0>:uw   {Compacted,I@3}
        mov (16|M0)              r34.0<1>:f    0.0:f                               {Compacted}
        add (16|M0)              r38.0<1>:d    r6.0<1;1,0>:d     -r38.0<1;1,0>:d  {Compacted}
        mach (8|M0)              r40.0<1>:d    r40.0<1;1,0>:d    r5.2<0;1,0>:d    {Compacted}
(W)     mul (8|M8)               acc0.0<1>:d   r41.0<1;1,0>:d    r5.4<0;1,0>:uw   {I@4}
(W)     mov (1|M0)               r3.4<1>:f     0xB5BFBE8E:f                              
(W)     mov (1|M0)               r3.5<1>:f     0xBF317200:f                              
(W)     mov (1|M0)               r3.6<1>:d     0:w                              
        mach (8|M8)              r41.0<1>:d    r41.0<1;1,0>:d    r5.2<0;1,0>:d    {Compacted}
L1064:
(W)     mul (1|M0)               acc0.0<1>:d   r3.6<0;1,0>:d     r5.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r5.0<1>:d     r3.6<0;1,0>:d     r5.2<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        add3 (16|M0)             r42.0<1>:d    r40.0<1;0>:d      r38.0<1;0>:d      r5.0<0>:d        {I@2}
        shl (16|M0)              r42.0<1>:d    r42.0<1;1,0>:d    2:w               {Compacted,I@1}
        send.ugm (16|M0)         r46      r42     null:0  a0.0        0x24200500           {ExBSO,A@1,$4} // wr:2+0, rd:2; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r72.6<1>:hf   0x1:hf                             
(W)     mov (1|M0)               r72.2<1>:f    0x4F800000:f                               {Compacted}
(W)     add (1|M0)               r3.6<1>:d     r3.6<0;1,0>:d     1:w              
        send.ugm (16|M0)         r44      r42     null:0  a0.0        0x24200500           {ExBSO,$5} // wr:2+0, rd:2; load.ugm.d32.a32.bss[a0.0]
        mul (16|M0)              acc0.0<1>:f   r46.0<1;1,0>:f    -1.442695e+00:f               {$4.dst}
        rndz (16|M0)             r52.0<1>:f    acc0.0<1;1,0>:f                  {Compacted}
        mad (16|M0)              acc0.0<1>:f   -r46.0<1;0>:f     r52.0<1;0>:f      r3.5<0>:f        {Compacted,F@1}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r52.0<1;0>:f      r3.4<0>:f        {Compacted}
        mul (16|M0)              r54.0<1>:f    acc0.0<1;1,0>:f   1.442695e+00:f              
        math.exp (16|M0)         r56.0<1>:f    r52.0<1;1,0>:f                   {$6}
        cmp (16|M0)   (gt)f0.0   null<1>:f     r46.0<1;1,0>:f    105.0:f              
        math.exp (16|M0)         r58.0<1>:f    r54.0<1;1,0>:f                   {@2,$7}
        cmp (16|M0)   (lt)f1.1   null<1>:f     r46.0<1;1,0>:f    -105.0:f              
        sync.nop                             null                             {Compacted,$7.dst}
        mul (16|M0)              acc0.0<1>:f   r56.0<1;1,0>:f    r58.0<1;1,0>:f   {Compacted,$6.dst}
        add (16|M0)              r56.0<1>:f    acc0.0<1;1,0>:f   1.0:f               {Compacted}
(f0.0)  mov (16|M0)              r56.0<1>:f    1.0:f                               {Compacted}
(~f1.1) sel (16|M0)              r60.0<1>:f    r56.0<1;1,0>:f    inf:f               {F@1}
        and (16|M0)   (eq)f1.0   r62.0<1>:d    r60.0<1;1,0>:d    2139095040:d               {F@1}
        and (16|M0)   (eq)f0.1   null<1>:d     r60.0<1;1,0>:d    8388607:d              
        cmp (16|M0)   (eq)f0.0   null<1>:d     r62.0<1;1,0>:d    0:w               {Compacted,I@2}
        cmp (16|M0)   (ge)f1.1   null<1>:d     r62.0<1;1,0>:ud   0x64000000:ud             
(f0.1)  sel (16|M0)              acc0.0<1>:uw  r72.6<0;1,0>:uw   0x0:uw             
(f0.0)  sel (16|M0)              acc2.0<1>:uw  r72.6<0;1,0>:uw   0x0:uw             
(f1.0)  sel (16|M0)              r64.0<1>:f    r72.2<0;1,0>:f    1.0:f               {Compacted}
(f1.1)  mov (16|M0)              r64.0<1>:f    0x2F800000:f                               {Compacted}
        or (16|M0)    (ne)f0.0   null<1>:uw    acc2.0<1;1,0>:uw  acc0.0<1;1,0>:uw
        mul (16|M0)              r66.0<1>:f    r60.0<1;1,0>:f    r64.0<1;1,0>:f   {Compacted,F@1}
        math.inv (16|M0)         r66.0<1>:f    r66.0<1;1,0>:f                   {@1,$8}
(W)     not (1|M0)               f1.1<1>:uw    f0.0<0;1,0>:uw                   {Compacted}
        sync.allwr                           ($5,$8)                
        mul (16|M0)              acc0.0<1>:f   r66.0<1;1,0>:f    r44.0<1;1,0>:f   {Compacted,A@2}
(W)     cmp (16|M0)   (lt)f0.1   null<1>:d     r3.6<0;1,0>:ud    r5.3<0;1,0>:ud  
(f1.1)  cmp (16|M0)   (eq)f1.1   null<1>:f     r44.0<1;1,0>:f    r60.0<1;1,0>:f   {I@2}
        mul (16|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f   r64.0<1;1,0>:f   {Compacted}
(~f1.1) sel (16|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f              
        add (16|M0)              r34.0<1>:f    r34.0<1;1,0>:f    acc0.0<1;1,0>:f 
(f0.1)  goto.b (16|M0)                       L1656                  L1064                
L1656:
        join (16|M0)                         L1672                                
L1672:
(W)     mov (1|M0)               r3.7<1>:f     r5.3<0;1,0>:ud                  
(W)     mov (1|M0)               r72.4<1>:f    0x4F800000:f                               {Compacted}
(W)     and (1|M0)    (eq)f1.0   r4.6<1>:d     r3.7<0;1,0>:d     2139095040:d               {F@2}
(W)     and (1|M0)               r72.1<1>:d    r3.7<0;1,0>:d     8388607:d              
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
(W)     cmp (16|M0)   (eq)f0.1   null<1>:d     r72.1<0;1,0>:d    0:w               {I@2}
(W)     cmp (1|M0)    (ge)f0.0   null<1>:ud    r4.6<0;1,0>:ud    0x64000000:ud             
(W&f1.0) sel (1|M0)              r4.7<1>:f     r72.4<0;1,0>:f    1.0:f               {F@1}
(W&~f0.1) cmp (16|M0) (eq)f0.1   null<1>:d     r4.6<0;1,0>:d     0:w              
(W&~f0.0) sel (1|M0)             r5.1<1>:f     r4.7<0;1,0>:f     0x2F800000:f               {F@1}
        shl (16|M0)              r79.0<1>:d    r6.0<1;1,0>:d     2:w               {Compacted}
(W)     mul (1|M0)               r5.7<1>:f     r3.7<0;1,0>:f     r5.1<0;1,0>:f    {F@1}
(W)     not (1|M0)               f0.0<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
        sync.nop                             null                             {Compacted,F@1}
(W)     math.inv (1|M0)          r72.0<1>:f    r5.7<0;1,0>:f                    {$9}
(f0.0)  cmp (16|M0)   (eq)f0.0   null<1>:f     r34.0<1;1,0>:f    r3.7<0;1,0>:f    {I@1}
        mul (16|M0)              acc0.0<1>:f   r72.0<0;1,0>:f    r34.0<1;1,0>:f   {Compacted,$9.dst}
        mul (16|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f   r5.1<0;1,0>:f    {Compacted}
(~f0.0) sel (16|M0)              r77.0<1>:f    acc0.0<1;1,0>:f   1.0:f              
(W)     mov (8|M0)               r127.0<1>:ud  r2.0<1;1,0>:ud                  
        sync.nop                             null                             {Compacted,F@1}
        send.ugm (16|M0)         null     r79     r77:2   a0.0        0x24000504           {ExBSO,$10} // wr:2+2, rd:0; store.ugm.d32.a32.bss[a0.0]
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L1984:
(W)     mov (16|M0)              null<1>:ud    0x6B7B9CDF:ud                             
(W)     mov (16|M0)              null<1>:ud    0xFC88699E:ud                             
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
