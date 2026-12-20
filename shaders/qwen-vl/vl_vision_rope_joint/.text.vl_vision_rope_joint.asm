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
(W)     mov (8|M0)               r27.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     shl (1|M0)               r2.0<1>:d     r27.1<0;1,0>:d    7:w               {Compacted,A@1}
        add3 (8|M0)              r30.0<1>:d    r2.0<0;0>:d       r1.0<1;0>:uw      r4.0<0>:d        {I@1}
        add (8|M0)               r29.0<1>:d    r2.0<0;1,0>:d     r1.0<1;1,0>:uw  
(W)     mul (8|M0)               acc0.0<1>:ud  r30.0<1;1,0>:ud   0x8E39:uw              {I@2}
        mach (8|M0)              r31.0<1>:ud   r30.0<1;1,0>:ud   0x38E38E39:ud              {AccWrEn}
        shr (8|M0)               r34.0<1>:ud   r31.0<1;1,0>:ud   7:w               {I@1}
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r34.0<1;1,0>:ud   r4.7<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L10840                  L10840                
L424:
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r4.6<0;1,0>:d     0:w              
        shr (8|M0)               r42.0<1>:ud   r31.0<1;1,0>:ud   8:w              
(f1.1)  goto (8|M0)                          L904                  L904                
L472:
        shr (8|M0)               r2.0<1>:ud    r31.0<1;1,0>:ud   9:w              
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r4.3<1>:f     r4.6<0;1,0>:ud                   {A@1}
(W)     mov (1|M0)               r7.0<1>:f     0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r4.5<1>:f     r4.3<0;1,0>:f                    {@2,$3}
        mov (8|M0)               r6.0<1>:f     r2.0<1;1,0>:ud                   {Compacted,I@2}
        sync.allwr                           ($2,$3)                
(W)     mad (1|M0)               r5.1<1>:f     r4.5<0;0>:f       r7.0<0;0>:f       r4.5<0>:f        {F@2}
(W)     mov (1|M0)               r3.0<1>:ud    r4.3<0;1,0>:f                    {$1.dst}
        mov (8|M0)               r9.0<1>:ud    r6.0<1;1,0>:f                    {F@2}
        mul (8|M0)               r8.0<1>:f     r6.0<1;1,0>:f     r5.1<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r4.4<1>:d     r4.6<0;1,0>:d     -r3.0<0;1,0>:d   {I@2}
        add (8|M0)               r9.0<1>:d     r2.0<1;1,0>:d     -r9.0<1;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r10.0<1>:ud   r8.0<1;1,0>:f                    {F@1}
(W)     mov (1|M0)               r5.2<1>:f     r4.4<0;1,0>:ud                   {I@3}
        mov (8|M0)               r11.0<1>:f    r9.0<1;1,0>:ud                   {Compacted,I@2}
        mov (8|M0)               r18.0<1>:f    r10.0<1;1,0>:ud                  {Compacted,I@1}
        mad (8|M0)               acc0.0<1>:f   r6.0<1;0>:f       r18.0<1;0>:f      -r4.3<0>:f       {Compacted,F@1}
        mad (8|M0)               acc1.0<1>:f   r11.0<1;0>:f      r18.0<1;0>:f      -r5.2<0>:f       {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mul (8|M0)               r14.0<1>:f    r5.1<0;1,0>:f     acc0.0<1;1,0>:f 
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
        mov (8|M0)               r15.0<1>:ud   r14.0<1;1,0>:f                   {A@1}
        add (8|M0)               r7.0<1>:d     r15.0<1;1,0>:d    r10.0<1;1,0>:d   {Compacted,I@1}
(W)     mul (8|M0)               acc0.0<1>:d   r7.0<1;1,0>:d     r4.12<0;1,0>:uw  {Compacted,I@1}
        mach (8|M0)              r7.0<1>:d     r7.0<1;1,0>:d     r4.6<0;1,0>:d    {Compacted}
        add (8|M0)               r8.0<1>:d     r2.0<1;1,0>:d     -r7.0<1;1,0>:d   {Compacted,I@1}
        cmp (8|M0)    (ge)f0.0   r16.0<1>:ud   r8.0<1;1,0>:ud    r4.6<0;1,0>:ud   {Compacted,I@1}
        add3 (8|M0)              acc0.0<1>:d   r15.0<1;0>:d      r10.0<1;0>:d      -r16.0<1>:d      {I@1}
        and (8|M0)               r16.0<1>:d    r4.6<0;1,0>:d     r16.0<1;1,0>:d   {Compacted}
        shl (8|M0)               r32.0<1>:d    acc0.0<1;1,0>:d   1:w              
        add3 (8|M0)              acc0.0<1>:d   r2.0<1;0>:d       -r7.0<1;0>:d      -r16.0<1>:d      {I@2}
        shl (8|M0)               r36.0<1>:d    acc0.0<1;1,0>:d   1:w              
        goto (8|M0)                          L904                  L952                
L904:
        join (8|M0)                          L952                                
L920:
        mov (8|M0)               r36.0<1>:d    -2:w                              
        mov (8|M0)               r32.0<1>:d    -2:w                              
L952:
        join (8|M0)                          L10840                                
L968:
        shr (8|M0)               r33.0<1>:ud   r31.0<1;1,0>:ud   3:w              
(W)     mov (1|M0)               r5.1<1>:d     1:w                               {$2.dst}
        mul (8|M0)               acc0.0<1>:d   r33.0<1;1,0>:d    -36:w               {Compacted,I@2}
        sync.nop                             null                             {Compacted,$1.dst}
        bfn.0xEA (8|M0)          r3.0<1>:ud    r36.0<1;0>:ud     r34.0<1;0>:ud     r5.1<0>:ud       {I@2} // s0|s1&s2
        add3 (8|M0)              r46.0<1>:d    acc0.0<1;0>:d     r29.0<1;0>:d      r4.0<0>:d       
        add3 (8|M0)              r6.0<1>:d     acc0.0<1;0>:d     r30.0<1;0>:d      -18:w              
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r46.0<1;1,0>:ud   0x12:uw              {I@2}
(W)     add (1|M0)               r4.0<1>:d     r5.0<0;1,0>:d     -1065350751:d              
        bfn.0xEA (8|M0)          r2.0<1>:ud    r32.0<1;0>:ud     r42.0<1;0>:ud     r5.1<0>:ud       // s0|s1&s2
(W)     mov (1|M0)               r38.0<1>:f    -0.0:f                               {Compacted}
(f1.0)  mov (8|M0)               r6.0<1>:f     r46.0<1;1,0>:f                   {I@4}
(~f1.0) mov (8|M0)               r2.0<1>:f     r3.0<1;1,0>:f                    {I@1}
        mov (8|M0)               r48.0<1>:f    r6.0<1;1,0>:ud                   {Compacted,F@2}
(W)     mov (1|M0)               r38.1<1>:f    0x7FFFFF:f                              
        cmp (8|M0)    (eq)f0.1   null<1>:d     r48.0<1;1,0>:d    987371264:d               {F@2}
(W)     mov (1|M0)               r37.0<1>:f    0x4B400000:f                               {Compacted}
        mov (8|M0)               r35.0<1>:f    r2.0<1;1,0>:ud                   {Compacted}
(~f0.1) cmp (8|M0)    (eq)f0.1   null<1>:d     r48.0<1;1,0>:d    969974724:d              
(~f0.1) cmp (8|M0)    (eq)f0.1   null<1>:d     r48.0<1;1,0>:d    998371128:d              
(~f0.1) cmp (8|M0)    (eq)f0.1   null<1>:d     r48.0<1;1,0>:d    992228577:d              
(~f0.1) cmp (8|M0)    (eq)f0.1   null<1>:d     r48.0<1;1,0>:d    1030953463:d              
(f0.1)  cmp (8|M0)    (lt)f0.1   null<1>:ud    r4.0<0;1,0>:ud    0x9A1:uw             
(f0.1)  goto (8|M0)                          L6576                  L6576                
L1304:
(W)     and (1|M0)               r4.0<1>:d     r5.0<0;1,0>:d     8323072:d              
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r48.0<1;1,0>:ud   0x7F7FFFFF:ud             
(W)     add (1|M0)               r5.1<1>:d     r4.0<0;1,0>:d     65536:d               {I@2}
(W)     add (1|M0)               r2.0<1>:d     r5.0<0;1,0>:d     2139095040:d               {F@1}
(W)     mov (1|M0)               r6.1<1>:d     20:w                              
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
(W)     shr (1|M0)               r8.0<1>:ud    r5.1<0;1,0>:ud    17:w               {I@4}
(~f0.0) cmp (8|M0)    (gt)f0.0   null<1>:d     r2.0<0;1,0>:d     -16777218:d               {I@4}
(W)     mad (1|M0)               r2.0<1>:ud    r6.2<0;0>:w       r8.0<0;0>:d       12:w               {I@2}
(W)     and (1|M0)               r37.1<1>:d    r5.0<0;1,0>:d     8388607:d              
(W)     send.ugm (1|M0)          r7       r2      null:0  a0.0        0x2210A500           {ExBSO,A@2,$4} // wr:1+0, rd:1; load.ugm.d32x3t.a32.bss[a0.0]
(W)     mov (1|M0)               r38.2<1>:d    1065353216:d                              
(W)     mov (1|M0)               r12.0<1>:d    1073725440:d                              
(W)     bfn.0xF8 (1|M0)          r3.1<1>:ud    r5.0<0;0>:ud      r38.1<0;0>:ud     r38.2<0>:ud      {I@2} // s0&s1|s2
(W)     bfn.0xE0 (1|M0)          r9.3<1>:ud    r37.1<0;0>:ud     r38.2<0;0>:ud     r12.0<0>:d       {I@2} // (s0|s1)&s2
(W)     mov (1|M0)               r7.4<1>:ud    0xBF800000:ud                              {$4.dst}
(W)     add (1|M0)               r7.3<1>:f     r3.1<0;1,0>:f     -r9.3<0;1,0>:f   {A@2}
(W)     shr (1|M0)               r37.2<1>:ud   r5.0<0;1,0>:ud    23:w              
(W)     add (1|M0)               r3.0<1>:d     r5.0<0;1,0>:d     1081999360:d              
(W)     mov (1|M0)               r4.2<1>:ud    0x3E800000:ud                             
(W)     mov (1|M0)               r4.3<1>:ud    0x3EAAAAAB:ud                             
(W)     add (1|M0)               r3.2<1>:d     r37.2<0;1,0>:d    -127:w               {I@4}
(W)     mov (1|M0)               r2.0<1>:f     -0.5:f                               {Compacted}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:d     r3.0<0;1,0>:d     2147221505:d               {I@4}
(W)     mov (1|M0)               r6.0<1>:f     r3.2<0;1,0>:d                    {Compacted,I@2}
(W)     mov (1|M0)               r8.1<1>:f     0x3F317000:f                              
(W)     mov (1|M0)               r38.3<1>:f    4097.0:f                              
(W)     mov (1|M0)               r37.5<1>:f    0.0:f                               {Compacted}
(W)     mad (1|M0)               r10.0<1>:f    r7.4<0;0>:f       r7.2<0;0>:f       r9.3<0>:f       
(W)     mul (1|M0)               r4.1<1>:f     r7.3<0;1,0>:f     r7.2<0;1,0>:f    {F@7}
(W)     mov (2|M0)               r9.0<1>:f     r7.0<1;1,0>:f                    {Compacted}
(W)     add (1|M0)               r11.0<1>:f    r4.1<0;1,0>:f     r10.0<0;1,0>:f   {Compacted,F@2}
(W)     mov (1|M0)               r9.3<1>:f     0x3805FDF4:f                              
(W)     mad (1|M0)               r5.1<1>:f     r4.3<0;0>:f       -r11.0<0;0>:f     r4.2<0>:f        {F@2}
(W)     add (1|M0)               r4.0<1>:f     r9.0<0;1,0>:f     r10.0<0;1,0>:f   {Compacted}
(W)     mul (1|M0)               r6.1<1>:f     r11.0<0;1,0>:f    r11.0<0;1,0>:f   {Compacted}
(W)     mad (1|M0)               r3.2<1>:f     r9.1<0;0>:f       r6.0<0;0>:f       r9.3<0>:f        {F@4}
(W)     mad (1|M0)               r8.0<1>:f     r2.0<0;0>:f       r11.0<0;0>:f      r5.1<0>:f        {Compacted,F@4}
(W&~f1.1) sel (1|M0)             r7.1<1>:d     r4.1<0;1,0>:d     0:w              
(W&f1.1) sel (1|M0)              r10.0<1>:d    r4.1<0;1,0>:d     0:w               {F@4}
(W)     mad (1|M0)               r3.1<1>:f     r4.0<0;0>:f       r6.0<0;0>:f       r8.1<0>:f       
(W)     mad (1|M0)               r7.0<1>:f     r3.2<0;0>:f       r6.1<0;0>:f       r8.0<0>:f        {F@2}
(W)     add (1|M0)               r37.3<1>:f    r3.1<0;1,0>:f     r7.1<0;1,0>:f    {A@2}
(W)     add (1|M0)               r37.4<1>:f    r7.0<0;1,0>:f     r10.0<0;1,0>:f   {Compacted,A@1}
(W)     add (1|M0)               r5.1<1>:f     r37.3<0;1,0>:f    r37.4<0;1,0>:f   {F@1}
(W)     mad (1|M0)               r2.0<1>:f     r5.1<0;0>:f       r5.1<0;0>:f       r38.3<0>:f       {F@1}
(W)     mad (1|M0)               r38.4<1>:f    r2.0<0;0>:f       -r5.1<0;0>:f      r38.3<0>:f       {F@1}
        mul (8|M0)               r43.0<1>:f    r38.4<0;1,0>:f    r48.0<1;1,0>:f   {Compacted,F@1}
        mov (8|M0)               r9.0<1>:f     (abs)r43.0<1;1,0>:f              {Compacted,F@1}
(~f0.0) cmp (8|M0)    (gt)f0.0   null<1>:ud    r9.0<1;1,0>:ud    0x42819F00:ud              {F@1}
(f0.0)  goto (8|M0)                          L2368                  L2368                
L2032:
(W)     mov (1|M0)               r5.1<1>:ud    0x3FB8AA3B:ud                             
(W)     add (1|M0)               r2.0<1>:f     r37.3<0;1,0>:f    -r38.4<0;1,0>:f 
        mad (8|M0)               r8.0<1>:f     r37.0<0;0>:f      r43.0<1;0>:f      r5.1<0>:f        {Compacted,I@1}
(W)     add (1|M0)               r4.0<1>:f     r37.4<0;1,0>:f    r2.0<0;1,0>:f    {Compacted,F@2}
        add (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     0xCB400000:f               {Compacted,F@2}
(W)     mul (1|M0)               r3.0<1>:f     r4.0<0;1,0>:f     0.0:f               {Compacted,F@2}
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   0x3F317200:f              
(W)     mov (1|M0)               r13.0<1>:ud   0x35BFBE8E:ud                             
(W)     mad (1|M0)               r6.0<1>:f     r3.0<0;0>:f       r38.4<0;0>:f      r37.5<0>:f       {F@2}
        mad (8|M0)               acc1.0<1>:f   -acc1.0<1;0>:f    r48.0<1;0>:f      r38.4<0>:f      
        mad (8|M0)               acc2.0<1>:f   r6.0<0;0>:f       r48.0<1;0>:f      r4.0<0>:f        {Compacted,F@2}
        mad (8|M0)               acc0.0<1>:f   acc1.0<1;0>:f     -acc0.0<1;0>:f    r13.0<0>:f       {I@1}
(W)     mov (1|M0)               r16.0<1>:ud   0x3C07D9FE:ud                             
(W)     mov (1|M0)               r2.0<1>:ud    0x3D2B8392:ud                             
        add (8|M0)               r7.0<1>:f     acc2.0<1;1,0>:f   acc0.0<1;1,0>:f 
(W)     mov (1|M0)               r3.0<1>:ud    0x3E2AACAC:ud                             
        mad (8|M0)               acc0.0<1>:f   r2.0<0;0>:f       r7.0<1;0>:f       r16.0<0>:f       {Compacted,A@1}
(W)     mov (1|M0)               r4.0<1>:ud    0x3EFFFF34:ud                             
        mad (8|M0)               acc0.0<1>:f   r3.0<0;0>:f       acc0.0<1;0>:f     r7.0<1>:f        {Compacted,I@2}
(W)     mov (1|M0)               r5.1<1>:ud    0x3F7FFFFE:ud                             
        mad (8|M0)               acc0.0<1>:f   r4.0<0;0>:f       acc0.0<1;0>:f     r7.0<1>:f        {Compacted,I@2}
(W)     mov (1|M0)               r6.0<1>:ud    0x3F800000:ud                             
        mad (8|M0)               acc0.0<1>:f   r5.1<0;0>:f       acc0.0<1;0>:f     r7.0<1>:f        {Compacted,I@2}
        shl (8|M0)               r9.0<1>:d     r8.0<1;1,0>:d     23:w               {Compacted}
        mad (8|M0)               r8.0<1>:f     r6.0<0;0>:f       acc0.0<1;0>:f     r7.0<1>:f        {Compacted,A@1}
        add (8|M0)               r39.0<1>:d    r9.0<1;1,0>:d     r8.0<1;1,0>:d    {Compacted,F@1}
        goto (8|M0)                          L2368                  L6608                
L2368:
        join (8|M0)                          L6576                                
L2384:
        add (8|M0)               r2.0<1>:d     r48.0<1;1,0>:d    -2139095040:d              
(W)     and (1|M0)               r37.6<1>:d    r37.2<0;1,0>:d    255:w              
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r2.0<1;1,0>:ud    0xC0000000:ud              {I@2}
        shr (8|M0)               r40.0<1>:ud   r48.0<1;1,0>:ud   23:w              
        and (8|M0)               r41.0<1>:d    r48.0<1;1,0>:d    8388607:d              
(f1.0)  goto (8|M0)                          L2808                  L2808                
L2480:
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r48.0<1;1,0>:ud   0x4B7FFFFF:ud             
(f0.1)  goto (8|M0)                          L2744                  L2744                
L2512:
        add (8|M0)               r2.0<1>:d     r48.0<1;1,0>:d    8388608:d              
        shr (8|M0)               r2.0<1>:ud    r2.0<1;1,0>:ud    23:w               {I@1}
        and (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     31:w               {Compacted,I@1}
        shl (8|M0)               r44.0<1>:d    r48.0<1;1,0>:d    acc0.0<1;1,0>:d 
        and (8|M0)    (eq)f0.0   null<1>:d     r44.0<1;1,0>:d    8388607:d               {I@1}
(~f0.0) goto (8|M0)                          L2680                  L2680                
L2600:
        and (8|M0)    (eq)f1.0   null<1>:d     r44.0<1;1,0>:d    8388608:d              
(W)     mov (1|M0)               r2.0<1>:hf    0x2:hf                             
(f1.0)  sel (8|M0)               r3.0<2>:b     r2.0<0;1,0>:w     1:w               {F@1}
        mov (8|M0)               r45.0<1>:b    r3.0<2;1,0>:b                    {I@1}
        goto (8|M0)                          L2680                  L2856                
L2680:
        join (8|M0)                          L2744                                
L2696:
(W)     mov (1|M0)               r2.0<2>:b     0:w                              
        mov (8|M0)               r45.0<1>:b    r2.0<0;1,0>:b                    {I@1}
        goto (8|M0)                          L2744                  L2856                
L2744:
        join (8|M0)                          L2808                                
L2760:
(W)     mov (1|M0)               r2.0<2>:b     2:w                              
        mov (8|M0)               r45.0<1>:b    r2.0<0;1,0>:b                    {I@1}
        goto (8|M0)                          L2808                  L2856                
L2808:
        join (8|M0)                          L2856                                
L2824:
(W)     mov (1|M0)               r2.0<2>:b     0:w                              
        mov (8|M0)               r45.0<1>:b    r2.0<0;1,0>:b                    {I@1}
L2856:
        join (8|M0)                          L6576                                
L2872:
(W)     cmp (8|M0)    (ne)f1.1   null<1>:d     r37.6<0;1,0>:d    127:w              
(W)     and (1|M0)               r2.0<1>:d     r5.0<0;1,0>:d     -2139095041:d              
        bfn.0xF8 (8|M0)          r3.0<1>:ud    r48.0<1;0>:ud     r38.1<0;0>:ud     r40.0<1>:ud      // s0&s1|s2
(W&~f1.1) cmp (8|M0)  (ne)f1.1   null<1>:d     r2.0<0;1,0>:d     0:w               {I@2}
(f1.1)  cmp (8|M0)    (ne)f1.1   null<1>:d     r3.0<1;1,0>:d     0:w               {I@2}
(f1.1)  goto (8|M0)                          L3016                  L3016                
L2968:
        add (8|M0)               r4.0<1>:f     r5.0<0;1,0>:f     r48.0<1;1,0>:f   {Compacted}
        bfn.0xEA (8|M0)          r2.0<1>:ud    r38.2<0;0>:ud     r4.0<1;0>:ud      r38.0<0>:ud      {F@1} // s0|s1&s2
        mul (8|M0)               r39.0<1>:f    r2.0<1;1,0>:f     r2.0<1;1,0>:f    {Compacted,I@1}
        goto (8|M0)                          L3016                  L6608                
L3016:
        join (8|M0)                          L6576                                
L3032:
(W)     cmp (8|M0)    (ne)f0.0   null<1>:d     r37.6<0;1,0>:d    255:w              
        cmp (8|M0)    (ne)f1.1   null<1>:d     r40.0<1;1,0>:d    255:w              
(W)     mov (1|M0)               r2.0<1>:hf    0x1:hf                             
(W&~f0.0) cmp (8|M0)  (eq)f0.0   null<1>:d     r37.1<0;1,0>:d    0:w              
(~f1.1) cmp (8|M0)    (eq)f1.1   null<1>:d     r41.0<1;1,0>:d    0:w              
(f0.0)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw              {F@1}
(f1.1)  sel (8|M0)               r4.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        and (8|M0)    (ne)f1.1   null<1>:uw    r3.0<1;1,0>:uw    r4.0<1;1,0>:uw   {I@1}
(f1.1)  goto (8|M0)                          L3200                  L3200                
L3176:
        add (8|M0)               r39.0<1>:f    r5.0<0;1,0>:f     r48.0<1;1,0>:f   {Compacted}
        goto (8|M0)                          L3200                  L6608                
L3200:
        join (8|M0)                          L6576                                
L3216:
(W)     cmp (8|M0)    (ne)f1.0   null<1>:f     r5.0<0;1,0>:f     0.0:f              
(W)     shr (1|M0)               r37.7<1>:ud   r5.0<0;1,0>:ud    31:w              
        mov (8|M0)               r47.0<1>:d    r45.0<1;1,0>:ub                 
(f1.0)  goto (8|M0)                          L3400                  L3400                
L3280:
        and (8|M0)               acc0.0<1>:d   r47.0<1;1,0>:d    r37.7<0;1,0>:d   {I@2}
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w              
(W)     mul (1|M0)               r2.0<1>:f     r5.0<0;1,0>:f     r5.0<0;1,0>:f    {Compacted}
        or (8|M0)                r3.0<1>:d     r3.0<1;1,0>:d     2408:w               {I@1}
        send.ugm (8|M0)          r4       r3      null:0  a0.0        0x22100500           {ExBSO,A@1,$5} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$5.dst}
        mul (8|M0)               r39.0<1>:f    r2.0<0;1,0>:f     r4.0<1;1,0>:f    {Compacted,F@1}
        goto (8|M0)                          L3400                  L6608                
L3400:
        join (8|M0)                          L6576                                
L3416:
        cmp (8|M0)    (ne)f0.1   null<1>:d     r40.0<1;1,0>:d    255:w              
(W)     not (1|M0)               f1.0<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
(~f1.0) cmp (8|M0)    (ne)f1.0   null<1>:d     r47.0<1;1,0>:d    0:w              
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:f     r5.0<0;1,0>:f     -1.0:f               {A@1}
(f1.0)  goto (8|M0)                          L6488                  L6488                
L3488:
        cmp (8|M0)    (ne)f1.0   null<1>:d     r40.0<1;1,0>:d    255:w               {F@1}
(f1.0)  cmp (8|M0)    (ne)f1.0   null<1>:d     r37.6<0;1,0>:d    255:w              
(f1.0)  goto (8|M0)                          L3776                  L3776                
L3536:
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r37.6<0;1,0>:ud   0x7F:uw             
(f0.0)  goto (8|M0)                          L3736                  L3736                
L3568:
        and (8|M0)               acc0.0<1>:d   r47.0<1;1,0>:d    r37.7<0;1,0>:d  
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w              
(W)     cmp (8|M0)    (eq)f1.1   null<1>:f     (abs)r5.0<0;1,0>:f  inf:f            
        or (8|M0)                r4.0<1>:d     r4.0<1;1,0>:d     2408:w               {I@1}
(W)     mul (1|M0)               r2.0<1>:f     r5.0<0;1,0>:f     r5.0<0;1,0>:f    {Compacted}
        sync.nop                             null                             {Compacted,I@1}
        send.ugm (8|M0)          r6       r4      null:0  a0.0        0x22100500           {ExBSO,$6} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        mul (8|M0)               r3.0<1>:f     r2.0<0;1,0>:f     r48.0<1;1,0>:f   {Compacted,F@1}
(f1.1)  mov (8|M0)               r3.0<1>:f     inf:f                              
        sync.nop                             null                             {Compacted,$6.dst}
        mul (8|M0)               r39.0<1>:f    r3.0<1;1,0>:f     r6.0<1;1,0>:f    {Compacted,F@1}
        goto (8|M0)                          L3736                  L6608                
L3736:
        join (8|M0)                          L3776                                
L3752:
        mov (8|M0)               r39.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L3776                  L6608                
L3776:
        join (8|M0)                          L6488                                
L3792:
(W)     cmp (1|M0)    (gt)f1.1   r2.0<1>:f     r5.0<0;1,0>:f     0.0:f              
(W)     mov (1|M0)               r3.0<1>:d     -r2.0<0;1,0>:d                   {F@1}
        or (8|M0)     (eq)f1.0   null<1>:d     r47.0<1;1,0>:d    r3.0<0;1,0>:d    {I@1}
(f1.0)  goto (8|M0)                          L6448                  L6448                
L3856:
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r37.6<0;1,0>:d    0:w              
(W)     mul (1|M0)               r2.0<1>:f     (abs)r5.0<0;1,0>:f  0x5F800000:f             {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r38.5<1>:f    0x807FFFFF:f                              
(W&f0.1) sel (1|M0)              r4.0<1>:f     r2.0<0;1,0>:f     (abs)r5.0<0;1,0>:f {F@2}
(W)     and (1|M0)               r3.0<1>:d     r4.0<0;1,0>:d     7864320:d               {F@1}
(W)     bfn.0xF8 (1|M0)          r45.2<1>:ud   r4.0<0;0>:ud      r38.5<0;0>:ud     r38.2<0>:ud      // s0&s1|s2
(W)     add (1|M0)               r4.1<1>:d     r3.0<0;1,0>:d     524288:d               {I@2}
(W)     shr (1|M0)               r6.0<1>:ud    r4.1<0;1,0>:ud    20:w               {I@1}
(W)     shl (1|M0)               r6.1<1>:d     r6.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     add (1|M0)               r7.0<1>:ud    r6.1<0;1,0>:d     924:w               {I@1}
(W)     send.ugm (1|M0)          r8       r7      null:0  a0.0        0x22108500           {ExBSO,A@1,$7} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     shl (1|M0)               r7.0<1>:d     r6.0<0;1,0>:d     3:w               {Compacted,$7.src}
(W)     mov (1|M0)               r6.0<1>:f     (abs)r4.0<0;1,0>:f               {Compacted,I@1}
(W)     mov (1|M0)               r38.6<1>:f    r8.0<0;1,0>:f                    {Compacted,$7.dst}
(W)     add (1|M0)               r8.0<1>:ud    r7.0<0;1,0>:d     960:w               {F@1}
(W)     mul (1|M0)               r9.0<1>:f     r38.6<0;1,0>:f    r45.2<0;1,0>:f  
(W)     and (1|M0)               r2.0<1>:d     r9.0<0;1,0>:d     1966080:d               {F@1}
(W)     add (1|M0)               r5.0<1>:d     r2.0<0;1,0>:d     131072:d               {I@1}
(W)     shr (1|M0)               r3.0<1>:ud    r5.0<0;1,0>:ud    18:w               {I@1}
(W)     send.ugm (1|M0)          r5       r8      null:0  a0.0        0x22109500           {ExBSO,A@1,$8} // wr:1+0, rd:1; load.ugm.d32x2t.a32.bss[a0.0]
(W)     shl (1|M0)               r3.1<1>:d     r3.0<0;1,0>:d     2:w               {Compacted}
(W)     shl (1|M0)               r2.0<1>:d     r3.0<0;1,0>:d     3:w               {Compacted}
(W)     add (1|M0)               r10.0<1>:ud   r3.1<0;1,0>:d     1032:w               {I@2}
(W)     add (1|M0)               r12.0<1>:ud   r2.0<0;1,0>:d     1068:w               {I@2}
(W)     send.ugm (1|M0)          r11      r10     null:0  a0.0        0x22108500           {ExBSO,A@2,$9} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     add (1|M0)               r3.0<1>:d     r6.0<0;1,0>:d     -1060634624:d              
(W)     asr (1|M0)               r9.2<1>:d     r3.0<0;1,0>:d     23:w               {Compacted,I@1}
(W)     mov (2|M0)               r49.0<1>:f    r5.0<1;1,0>:f                    {Compacted,$8.dst}
(W)     mov (1|M0)               r38.7<1>:f    r11.0<0;1,0>:f                   {Compacted,$9.dst}
(W)     mul (1|M0)               r4.1<1>:f     r9.0<0;1,0>:f     r38.7<0;1,0>:f   {F@1}
(W)     send.ugm (1|M0)          r9       r12     null:0  a0.0        0x22109500           {ExBSO,A@1,$10} // wr:1+0, rd:1; load.ugm.d32x2t.a32.bss[a0.0]
(W)     and (1|M0)               r4.2<1>:d     r4.1<0;1,0>:d     507904:d              
(W)     add (1|M0)               r6.1<1>:d     r4.2<0;1,0>:d     16384:w               {I@1}
(W)     shr (1|M0)               r7.1<1>:ud    r6.1<0;1,0>:ud    15:w               {I@1}
(W)     mov (1|M0)               r6.2<1>:hf    -qnan(0x1C0):hf                              {I@1}
(W)     shl (1|M0)               r2.1<1>:d     r7.1<0;1,0>:d     2:w               {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r7.1<0;1,0>:d     3:w              
(W)     add (1|M0)               r13.0<1>:ud   r2.1<0;1,0>:d     1140:w               {I@2}
(W)     add (1|M0)               r11.0<1>:ud   r5.2<0;1,0>:d     1208:w               {I@2}
(W)     send.ugm (1|M0)          r10      r13     null:0  a0.0        0x22108500           {ExBSO,A@2,$11} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r14      r11     null:0  a0.0        0x22109500           {ExBSO,A@1,$12} // wr:1+0, rd:1; load.ugm.d32x2t.a32.bss[a0.0]
(W&f0.1) sel (1|M0)              r3.1<1>:d     r6.2<0;1,0>:w     0:w               {F@1}
        and (8|M0)               acc0.0<1>:d   r47.0<1;1,0>:d    r37.7<0;1,0>:d  
        sync.nop                             null                             {Compacted,$10.dst}
(W)     add (1|M0)               r8.0<1>:d     r9.2<0;1,0>:d     r3.1<0;1,0>:d    {I@2}
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   2:w              
(W)     mov (1|M0)               r45.4<1>:f    r8.0<0;1,0>:d                    {Compacted,I@2}
        or (8|M0)                r6.0<1>:d     r6.0<1;1,0>:d     2408:w               {I@1}
(W)     add (1|M0)               r45.5<1>:f    r49.0<0;1,0>:f    r45.4<0;1,0>:f   {F@1}
        sync.nop                             null                             {Compacted,I@1}
        send.ugm (8|M0)          r39      r6      null:0  a0.0        0x22100500           {ExBSO,$13} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (2|M0)               r50.0<1>:f    r9.0<1;1,0>:f                    {Compacted}
(W)     add (1|M0)               r45.6<1>:f    r45.5<0;1,0>:f    r50.0<0;1,0>:f   {F@1}
(W)     mov (1|M0)               r45.3<1>:f    r10.0<0;1,0>:f                   {Compacted,$11.dst}
(W)     mov (2|M0)               r51.0<1>:f    r14.0<1;1,0>:f                   {Compacted,$12.dst}
(W)     mul (1|M0)               r49.2<1>:f    r4.1<0;1,0>:f     r45.3<0;1,0>:f   {F@2}
(W)     add (1|M0)               r45.7<1>:f    r45.6<0;1,0>:f    r51.0<0;1,0>:f   {F@2}
(W)     add (1|M0)               r49.3<1>:f    r49.2<0;1,0>:f    0xBFB88000:f               {F@2}
(W)     add (1|M0)               r49.4<1>:f    r45.7<0;1,0>:f    r49.3<0;1,0>:f   {F@1}
(W)     shr (1|M0)               r2.0<1>:ud    r49.4<0;1,0>:ud   23:w               {F@1}
(W)     and (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     255:w               {Compacted,I@1}
        add (8|M0)               r52.0<1>:d    r3.0<0;1,0>:d     r40.0<1;1,0>:d   {Compacted,I@1}
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r52.0<1;1,0>:ud   0x109:uw              {I@1}
(f0.1)  goto (8|M0)                          L4864                  L4864                
L4744:
(W)     shr (1|M0)               r2.0<1>:ud    r49.4<0;1,0>:ud   29:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
(W)     and (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     4:w               {Compacted,I@2}
(W)     add (1|M0)               r4.0<1>:ud    r3.0<0;1,0>:d     2396:w               {I@1}
(W)     send.ugm (1|M0)          r5       r4      null:0  a0.0        0x22108500           {ExBSO,A@1,$14} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$14.dst}
(W)     mul (1|M0)               r6.0<1>:f     r5.0<0;1,0>:f     r5.0<0;1,0>:f    {Compacted,$13.src}
        sync.nop                             null                             {Compacted,$13.dst}
        mul (8|M0)               r39.0<1>:f    r39.0<1;1,0>:f    r6.0<0;1,0>:f    {Compacted,F@1}
        goto (8|M0)                          L4864                  L6608                
L4864:
        join (8|M0)                          L6448                                
L4880:
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r52.0<1;1,0>:ud   0xC0:uw             
(~f0.1) goto (8|M0)                          L6448                  L6608                
L4912:
(W)     mul (1|M0)               r10.0<1>:f    r38.6<0;1,0>:f    r38.7<0;1,0>:f  
(W)     add (1|M0)               r2.0<1>:f     r45.4<0;1,0>:f    -r45.5<0;1,0>:f 
(W)     mul (1|M0)               r9.1<1>:f     r10.0<0;1,0>:f    r45.3<0;1,0>:f   {F@2}
(W)     add (1|M0)               r3.1<1>:f     r45.5<0;1,0>:f    -r45.6<0;1,0>:f 
(W)     mad (1|M0)               r9.2<1>:f     -r45.2<0;0>:f     r45.2<0;0>:f      r38.3<0>:f      
(W)     mad (1|M0)               r2.2<1>:f     -r9.1<0;0>:f      r9.1<0;0>:f       r38.3<0>:f       {F@3}
(W)     add (1|M0)               r4.1<1>:f     r45.6<0;1,0>:f    -r45.7<0;1,0>:f 
(W)     add (1|M0)               r3.0<1>:f     r49.0<0;1,0>:f    r2.0<0;1,0>:f    {Compacted}
(W)     add (1|M0)               r4.0<1>:f     r50.0<0;1,0>:f    r3.1<0;1,0>:f    {Compacted,F@5}
(W)     mad (1|M0)               r12.0<1>:f    -r2.2<0;0>:f      r9.1<0;0>:f       r38.3<0>:f       {F@4}
(W)     mad (1|M0)               r2.0<1>:f     -r9.2<0;0>:f      r45.2<0;0>:f      r38.3<0>:f      
(W)     add (1|M0)               r5.0<1>:f     r51.0<0;1,0>:f    r4.1<0;1,0>:f    {Compacted,F@5}
(W)     add (1|M0)               r5.1<1>:f     r3.0<0;1,0>:f     r4.0<0;1,0>:f    {Compacted,F@4}
(W)     add (1|M0)               r2.1<1>:f     r45.2<0;1,0>:f    -r2.0<0;1,0>:f   {F@3}
(W)     mad (1|M0)               r3.0<1>:f     -r49.2<0;0>:f     r2.0<0;0>:f       r12.0<0>:f      
(W)     mad (1|M0)               r4.0<1>:f     -r12.0<0;0>:f     r10.0<0;0>:f      r45.3<0>:f      
        sync.nop                             null                             {Compacted,$13.src}
(W)     add (1|M0)               r6.0<1>:f     r5.1<0;1,0>:f     r5.0<0;1,0>:f    {Compacted,F@4}
(W)     mad (1|M0)               r4.1<1>:f     r3.0<0;0>:f       r2.1<0;0>:f       r12.0<0>:f       {F@3}
(W)     add (1|M0)               r7.0<1>:f     r49.1<0;1,0>:f    r6.0<0;1,0>:f    {Compacted,F@2}
(W)     mad (1|M0)               r5.0<1>:f     r4.1<0;0>:f       r2.0<0;0>:f       r4.0<0>:f        {Compacted,F@2}
(W)     add (1|M0)               r8.0<1>:f     r50.1<0;1,0>:f    r7.0<0;1,0>:f    {Compacted,F@2}
(W)     mad (1|M0)               r6.1<1>:f     r5.0<0;0>:f       r2.1<0;0>:f       r4.0<0>:f        {F@2}
(W)     mov (1|M0)               r6.2<1>:ud    0x3E246F69:ud                             
(W)     add (1|M0)               r9.0<1>:f     r51.1<0;1,0>:f    r8.0<0;1,0>:f    {Compacted,F@2}
(W)     add (1|M0)               r6.5<1>:f     r49.3<0;1,0>:f    r6.1<0;1,0>:f    {F@2}
(W)     mov (1|M0)               r8.0<1>:ud    0x3DAB1EA1:ud                              {F@2}
(W)     add (1|M0)               r6.0<1>:f     r45.7<0;1,0>:f    -r49.4<0;1,0>:f 
(W)     mov (1|M0)               r7.0<1>:ud    0xBEB1C35D:ud                             
(W)     mad (1|M0)               r13.0<1>:f    r6.2<0;0>:f       -r6.5<0;0>:f      r8.0<0>:f        {A@2}
(W)     mov (1|M0)               r9.2<1>:ud    0x3A6A6369:ud                             
(W)     add (1|M0)               r6.4<1>:f     r49.3<0;1,0>:f    r6.0<0;1,0>:f    {F@2}
(W)     mad (1|M0)               r9.1<1>:f     r7.0<0;0>:f       r6.5<0;0>:f       r13.0<0>:f       {A@2}
(W)     add (1|M0)               r3.0<1>:f     r6.4<0;1,0>:f     r6.1<0;1,0>:f    {F@2}
(W)     mad (1|M0)               r12.0<1>:f    r9.2<0;0>:f       r6.5<0;0>:f       r9.1<0>:f        {A@1}
(W)     add (1|M0)               r2.0<1>:f     r9.0<0;1,0>:f     r3.0<0;1,0>:f    {Compacted,F@2}
(W)     mad (1|M0)               r2.1<1>:f     r49.4<0;0>:f      r6.5<0;0>:f       r12.0<0>:f       {F@2}
(W)     mov (1|M0)               r9.0<1>:ud    0x47C00000:ud                              {F@2}
(W)     add (1|M0)               r4.1<1>:f     r2.0<0;1,0>:f     r2.1<0;1,0>:f    {F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
(W)     mad (1|M0)               r7.0<1>:f     -r4.1<0;0>:f      r4.1<0;0>:f       r38.3<0>:f       {F@1}
(W)     add (1|M0)               r2.2<1>:f     r49.4<0;1,0>:f    -r2.1<0;1,0>:f  
(W)     mad (1|M0)               r10.0<1>:f    -r7.0<0;0>:f      r4.1<0;0>:f       r38.3<0>:f       {F@2}
(W)     add (1|M0)               r4.2<1>:f     r2.1<0;1,0>:f     -r4.1<0;1,0>:f  
        mad (8|M0)               r3.0<1>:f     r9.0<0;0>:f       r48.0<1;0>:f      r10.0<0>:f       {Compacted,A@2}
(W)     add (1|M0)               r8.1<1>:f     r4.1<0;1,0>:f     -r10.0<0;1,0>:f  {Compacted}
        shl (8|M0)               r9.0<1>:d     r3.0<1;1,0>:d     3:w               {Compacted,F@2}
        mul (8|M0)               acc0.0<1>:f   r8.1<0;1,0>:f     r48.0<1;1,0>:f   {Compacted,F@1}
        and (8|M0)               acc2.0<1>:d   r9.0<1;1,0>:d     1016:w               {Compacted,I@1}
(W)     mad (1|M0)               r4.0<1>:f     r2.2<0;0>:f       r6.5<0;0>:f       r12.0<0>:f      
        add (8|M0)               r9.0<1>:d     acc2.0<1;1,0>:d   1344:w              
(W)     add (1|M0)               r5.0<1>:f     r2.0<0;1,0>:f     r4.2<0;1,0>:f    {Compacted}
        sync.nop                             null                             {Compacted,I@1}
        send.ugm (8|M0)          r54      r9      null:0  a0.0        0x22201500           {ExBSO,$15} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r8.1<0;0>:f       r37.5<0>:f      
        add (8|M0)               acc1.0<1>:f   r3.0<1;1,0>:f     -98304.0:f               {Compacted}
(W)     add (1|M0)               r8.0<1>:f     r4.0<0;1,0>:f     r5.0<0;1,0>:f    {Compacted,F@3}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r10.0<0;0>:f      r37.5<0>:f      
(W)     mov (1|M0)               r2.1<1>:ud    0x3E75FDF0:ud                             
        mad (8|M0)               acc1.0<1>:f   -acc1.0<1;0>:f    r48.0<1;0>:f      r10.0<0>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r48.0<1;0>:f      r8.0<0>:f        {Compacted,F@3}
(W)     mov (1|M0)               r2.0<1>:ud    0x3D635847:ud                             
        add (8|M0)               r12.0<1>:f    acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
(W)     mov (1|M0)               r4.0<1>:ud    0x3F317218:ud                             
        mad (8|M0)               acc0.0<1>:f   r2.1<0;0>:f       r12.0<1;0>:f      r2.0<0>:f        {Compacted,A@1}
        shl (8|M0)               r6.0<1>:d     r3.0<1;1,0>:d     10:w               {Compacted}
        mad (8|M0)               acc0.0<1>:f   r4.0<0;0>:f       acc0.0<1;0>:f     r12.0<1>:f       {Compacted,I@2}
        asr (8|M0)               r53.0<1>:d    r6.0<1;1,0>:d     17:w               {Compacted,I@1}
        mul (8|M0)               acc0.0<1>:f   r12.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (8|M0)               r56.0<1>:f    r55.0<1;0>:f      acc0.0<1;0>:f     r54.0<1>:f       {Compacted,$15.dst}
        add (8|M0)               r57.0<1>:f    r54.0<1;1,0>:f    r56.0<1;1,0>:f   {Compacted,F@1}
        shr (8|M0)               r6.0<1>:ud    r57.0<1;1,0>:ud   23:w               {F@1}
        and (8|M0)               acc0.0<1>:d   r6.0<1;1,0>:d     255:w               {Compacted,I@1}
        add (8|M0)               r58.0<1>:d    acc0.0<1;1,0>:d   r53.0<1;1,0>:d  
        cmp (8|M0)    (lt)f0.0   null<1>:d     r58.0<1;1,0>:d    255:w               {Compacted,I@1}
(f0.0)  goto (8|M0)                          L5920                  L5920                
L5896:
        mul (8|M0)               r39.0<1>:f    r39.0<1;1,0>:f    inf:f               {Compacted,$13.dst}
        goto (8|M0)                          L5920                  L6608                
L5920:
        join (8|M0)                          L6448                                
L5936:
        cmp (8|M0)    (gt)f1.1   null<1>:d     r58.0<1;1,0>:d    0:w              
(f1.1)  goto (8|M0)                          L6376                  L6376                
L5968:
        cmp (8|M0)    (gt)f1.0   null<1>:d     r58.0<1;1,0>:d    -10:w              
(f1.0)  goto (8|M0)                          L6168                  L6168                
L6000:
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r58.0<1;1,0>:ud   0xFFFFFFDF:ud             
(f0.1)  goto (8|M0)                          L6064                  L6064                
L6032:
        sync.nop                             null                             {Compacted,$13.dst}
        mul (8|M0)               r39.0<1>:f    r39.0<1;1,0>:f    0.0:f               {Compacted,F@1}
        goto (8|M0)                          L6064                  L6608                
L6064:
        join (8|M0)                          L6168                                
L6080:
        shl (8|M0)               r3.0<1>:d     r53.0<1;1,0>:d    23:w               {Compacted}
        sync.nop                             null                             {Compacted,$13.dst}
        mul (8|M0)               r2.0<1>:f     r39.0<1;1,0>:f    5.421011e-20:f               {Compacted,F@1}
        add (8|M0)               acc0.0<1>:d   r3.0<1;1,0>:d     1602224128:d               {I@1}
        and (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2139095040:d              
        mul (8|M0)               acc0.0<1>:f   r57.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,I@1}
        mad (8|M0)               r39.0<1>:f    r37.5<0;0>:f      acc0.0<1;0>:f     r2.0<1>:f        {Compacted,F@2}
        goto (8|M0)                          L6168                  L6608                
L6168:
        join (8|M0)                          L6376                                
L6184:
        shl (8|M0)               r2.0<1>:d     r53.0<1;1,0>:d    23:w               {Compacted,F@1}
        mad (8|M0)               acc0.0<1>:f   -r57.0<1;0>:f     r57.0<1;0>:f      r38.3<0>:f       {Compacted}
        add (8|M0)               acc2.0<1>:d   r2.0<1;1,0>:d     1602224128:d               {I@1}
        add (8|M0)               acc1.0<1>:f   r54.0<1;1,0>:f    -r57.0<1;1,0>:f  {Compacted}
        mad (8|M0)               acc0.0<1>:f   -acc0.0<1;0>:f    r57.0<1;0>:f      r38.3<0>:f      
        and (8|M0)               r2.0<1>:d     acc2.0<1;1,0>:d   2139095040:d              
        add (8|M0)               acc1.0<1>:f   r56.0<1;1,0>:f    acc1.0<1;1,0>:f 
        mul (8|M0)               r8.0<1>:f     acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,I@1}
        add (8|M0)               acc0.0<1>:f   r57.0<1;1,0>:f    -acc0.0<1;1,0>:f
        mul (8|M0)               acc2.0<1>:f   r39.0<1;1,0>:f    5.421011e-20:f               {Compacted,$13.dst}
        add (8|M0)               acc0.0<1>:f   acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mul (8|M0)               r9.0<1>:f     acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted}
        mul (8|M0)               acc0.0<1>:f   acc2.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted,F@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc2.0<1;0>:f     r8.0<1>:f       
        add (8|M0)               r39.0<1>:f    acc0.0<1;1,0>:f   0.0:f               {Compacted}
        goto (8|M0)                          L6376                  L6608                
L6376:
        join (8|M0)                          L6448                                
L6392:
        shl (8|M0)               r2.0<1>:d     r58.0<1;1,0>:d    23:w               {Compacted}
        bfn.0xEA (8|M0)          r2.0<1>:ud    r2.0<1;0>:ud      r57.0<1;0>:ud     r38.5<0>:ud      {I@1} // s0|s1&s2
        sync.nop                             null                             {Compacted,$13.dst}
        mul (8|M0)               r39.0<1>:f    r39.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted,A@1}
        goto (8|M0)                          L6448                  L6608                
L6448:
        join (8|M0)                          L6488                                
L6464:
        mov (8|M0)               r39.0<1>:f    qnan(0x0):f                               {Compacted,$13.dst}
        goto (8|M0)                          L6488                  L6608                
L6488:
        join (8|M0)                          L6576                                
L6504:
        shl (8|M0)               r2.0<1>:d     r47.0<1;1,0>:d    2:w               {Compacted,F@2}
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        or (8|M0)                r2.0<1>:d     r2.0<1;1,0>:d     2408:w               {I@2}
        send.ugm (8|M0)          r39      r2      null:0  a0.0        0x22100500           {ExBSO,A@1,$13} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        goto (8|M0)                          L6576                  L6608                
L6576:
        join (8|M0)                          L6608                                
L6592:
        mov (8|M0)               r39.0<1>:f    0x3F7FFFFF:f                               {$13.dst}
L6608:
        join (8|M0)                          L10840                                
L6624:
        sync.nop                             null                             {Compacted,$13.dst}
        mul (8|M0)               r59.0<1>:f    r39.0<1;1,0>:f    r35.0<1;1,0>:f   {Compacted,F@1}
        cmp (8|M0)    (gt)f0.0   null<1>:f     (abs)r59.0<1;1,0>:f  10000.0:f            {F@1}
        mov (8|M0)               r62.0<1>:f    (abs)r59.0<1;1,0>:f              {Compacted}
(f0.0)  goto (8|M0)                          L7184                  L7184                
L6680:
        add (8|M0)               acc0.0<1>:f   r59.0<1;1,0>:f    0x3FC90FDB:f              
(W)     mov (1|M0)               r4.0<1>:ud    0x3EA2F983:ud                             
(W)     mov (1|M0)               r4.1<1>:ud    0xC0490000:ud                             
        mad (8|M0)               r3.0<1>:f     r37.0<0;0>:f      acc0.0<1;0>:f     r4.0<0>:f        {Compacted,I@2}
(W)     mov (1|M0)               r4.2<1>:ud    0xBA7DA000:ud                             
        shl (8|M0)               r6.0<1>:d     r3.0<1;1,0>:d     31:w               {Compacted,F@1}
        add (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     0xCB400000:f               {Compacted}
(W)     mov (1|M0)               r4.3<1>:ud    0xB4222000:ud                             
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -0.5:f               {Compacted}
(W)     mov (1|M0)               r4.4<1>:ud    0xACB4611A:ud                             
        mad (8|M0)               acc1.0<1>:f   r59.0<1;0>:f      acc0.0<1;0>:f     r4.1<0>:f        {Compacted,I@5}
(W)     mov (1|M0)               r2.0<1>:ud    0x362EDEF8:ud                             
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r4.2<0>:f        {I@5}
(W)     mov (1|M0)               r2.1<1>:ud    0xB94FB7FF:ud                             
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r4.3<0>:f        {I@4}
(W)     mov (1|M0)               r2.2<1>:ud    0x3C08876A:ud                             
        mad (8|M0)               r7.0<1>:f     acc1.0<1;0>:f     acc0.0<1;0>:f     r4.4<0>:f        {I@4}
        mad (8|M0)               r10.0<1>:f    r37.0<0;0>:f      (abs)r59.0<1;0>:f  r4.0<0>:f      
        mul (8|M0)               r12.0<1>:f    r7.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,F@2}
        shl (8|M0)               r3.0<1>:d     r10.0<1;1,0>:d    31:w               {Compacted,F@2}
        add (8|M0)               acc0.0<1>:f   r10.0<1;1,0>:f    0xCB400000:f               {Compacted}
        xor (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     r7.0<1;1,0>:d    {Compacted}
        mad (8|M0)               acc1.0<1>:f   (abs)r59.0<1;0>:f  acc0.0<1;0>:f    r4.1<0>:f       
        mad (8|M0)               acc2.0<1>:f   r2.1<0;0>:f       r12.0<1;0>:f      r2.0<0>:f        {Compacted,A@3}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r4.2<0>:f       
(W)     mov (1|M0)               r2.3<1>:ud    0xBE2AAAA6:ud                             
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r4.3<0>:f       
        mad (8|M0)               acc2.0<1>:f   r2.2<0;0>:f       acc2.0<1;0>:f     r12.0<1>:f       {Compacted,I@4}
        mad (8|M0)               r7.0<1>:f     acc1.0<1;0>:f     acc0.0<1;0>:f     r4.4<0>:f        {I@2}
        mad (8|M0)               acc0.0<1>:f   r2.3<0;0>:f       acc2.0<1;0>:f     r12.0<1>:f       {Compacted,I@1}
        mul (8|M0)               r9.0<1>:f     r7.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,F@2}
        mul (8|M0)               acc0.0<1>:f   r12.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   r2.1<0;0>:f       r9.0<1;0>:f       r2.0<0>:f        {Compacted,F@2}
        mad (8|M0)               r60.0<1>:f    r6.0<1;0>:f       acc0.0<1;0>:f     r6.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r2.2<0;0>:f       acc1.0<1;0>:f     r9.0<1>:f        {Compacted}
        xor (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     r7.0<1;1,0>:d    {Compacted}
        mad (8|M0)               acc0.0<1>:f   r2.3<0;0>:f       acc0.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               acc0.0<1>:f   r9.0<1;1,0>:f     acc0.0<1;1,0>:f 
        mad (8|M0)               r8.0<1>:f     r3.0<1;0>:f       acc0.0<1;0>:f     r3.0<1>:f        {Compacted,I@1}
        bfn.0x78 (8|M0)          r61.0<1>:ud   r59.0<1;0>:ud     r38.0<0;0>:ud     r8.0<1>:ud       {F@1} // (~s0|~s1)^~s2
        goto (8|M0)                          L7184                  L10424                
L7184:
        join (8|M0)                          L10424                                
L7200:
(W)     mov (1|M0)               r5.0<1>:f     0x800000:f                               {Compacted}
        shr (8|M0)               r4.0<1>:ud    r62.0<1;1,0>:ud   23:w              
        bfn.0xF8 (8|M0)          r2.0<1>:ud    r62.0<1;0>:ud     r38.1<0;0>:ud     r5.0<0>:d        {F@1} // s0&s1|s2
        add (8|M0)               r25.0<1>:d    r4.0<1;1,0>:d     -120:w               {Compacted,I@2}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x63AB:uw              {I@2}
        mach (8|M0)              r3.0<1>:d     r2.0<1;1,0>:d     -28220501:d              
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x63AB:uw             
        mach (8|M0)              r6.0<1>:d     r2.0<1;1,0>:ud    0xFE5163AB:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x9041:uw             
        mach (8|M0)              r7.0<1>:d     r2.0<1;1,0>:d     1011060801:d              
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r25.0<1;1,0>:ud   0x1F:uw              {I@7}
        addc (8|M0)              r8.0<1>:ud    r7.0<1;1,0>:ud    r6.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     mov (1|M0)               r5.0<1>:hf    -qnan(0x1E0):hf                             
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x9041:uw             
        mach (8|M0)              r10.0<1>:d    r2.0<1;1,0>:ud    0x3C439041:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x9599:uw             
        add (8|M0)               r11.0<1>:d    r10.0<1;1,0>:d    r9.0<1;1,0>:d    {Compacted,I@2}
        mach (8|M0)              r12.0<1>:d    r2.0<1;1,0>:d     -614296167:d              
(W)     mov (1|M0)               r50.2<1>:f    0.5:f                               {Compacted}
        addc (8|M0)              r13.0<1>:ud   r11.0<1;1,0>:ud   r12.0<1;1,0>:ud  {AccWrEn,Compacted,I@1}
(W)     mov (1|M0)               r49.5<1>:f    0x3D2AAAAB:f                              
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x9599:uw             
        mach (8|M0)              r15.0<1>:d    r2.0<1;1,0>:ud    0xDB629599:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0xDDC0:uw             
        add (8|M0)               r16.0<1>:d    r15.0<1;1,0>:d    r14.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r6.0<1>:d     r2.0<1;1,0>:d     -181084736:d              
        and (8|M0)               r14.0<1>:d    r25.0<1;1,0>:d    31:w               {Compacted}
        addc (8|M0)              r17.0<1>:ud   r16.0<1;1,0>:ud   r6.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     mov (1|M0)               r49.6<1>:f    0xBAB60B60:f                              
        mov (8|M0)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0xDDC0:uw             
        mach (8|M0)              r7.0<1>:d     r2.0<1;1,0>:ud    0xF534DDC0:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x57D1:uw             
        add (8|M0)               r10.0<1>:d    r7.0<1;1,0>:d     r18.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r11.0<1>:d    r2.0<1;1,0>:d     -64530479:d              
(f1.0)  sel (8|M0)               r26.0<1>:d    r13.0<1;1,0>:d    r17.0<1;1,0>:d  
        addc (8|M0)              r19.0<1>:ud   r10.0<1;1,0>:ud   r11.0<1;1,0>:ud  {AccWrEn,Compacted,I@2}
(W)     mov (1|M0)               r49.7<1>:f    2.48006e-05:f                              
        mov (8|M0)               r20.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x57D1:uw             
        mach (8|M0)              r12.0<1>:d    r2.0<1;1,0>:ud    0xFC2757D1:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x1529:uw             
        add (8|M0)               r15.0<1>:d    r12.0<1;1,0>:d    r20.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r6.0<1>:d     r2.0<1;1,0>:d     1313084713:d              
(W)     mov (1|M0)               r50.3<1>:f    0xB492923A:f                              
        addc (8|M0)              r21.0<1>:ud   r15.0<1;1,0>:ud   r6.0<1;1,0>:ud   {AccWrEn,Compacted,I@1}
(f1.0)  sel (8|M0)               r15.0<1>:d    r17.0<1;1,0>:d    r19.0<1;1,0>:d  
        mov (8|M0)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x1529:uw             
        mach (8|M0)              r7.0<1>:d     r2.0<1;1,0>:ud    0x4E441529:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x836E:uw             
        add (8|M0)               r16.0<1>:d    r7.0<1;1,0>:d     r22.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r10.0<1>:d    r2.0<1;1,0>:d     -1560706194:d              
(f1.0)  sel (8|M0)               r7.0<1>:d     r19.0<1;1,0>:d    r21.0<1;1,0>:d  
        addc (8|M0)              r23.0<1>:ud   r16.0<1;1,0>:ud   r10.0<1;1,0>:ud  {AccWrEn,Compacted,I@2}
(f1.0)  sel (8|M0)               r16.0<1>:d    r3.0<1;1,0>:d     r8.0<1;1,0>:d   
        mov (8|M0)               r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x836E:uw             
        mach (8|M0)              r11.0<1>:d    r2.0<1;1,0>:ud    0xA2F9836E:ud              {AccWrEn}
(f1.0)  sel (8|M0)               acc2.0<1>:d   r5.0<0;1,0>:w     0:w               {F@6}
        add (8|M0)               r12.0<1>:d    r11.0<1;1,0>:d    r24.0<1;1,0>:d   {Compacted,I@2}
        add3 (8|M0)              r28.0<1>:d    acc2.0<1;0>:d     r4.0<1;0>:d       -120:w              
(f1.0)  sel (8|M0)               r6.0<1>:d     r21.0<1;1,0>:d    r23.0<1;1,0>:d  
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r28.0<1;1,0>:ud   0x1F:uw              {I@2}
(f1.0)  sel (8|M0)               r10.0<1>:d    r8.0<1;1,0>:d     r13.0<1;1,0>:d  
(f1.0)  mov (8|M0)               r12.0<1>:f    r23.0<1;1,0>:f                  
        add (8|M0)               r13.0<1>:d    -r4.0<1;1,0>:d    24:w               {Compacted}
(f1.1)  sel (8|M0)               r11.0<1>:d    r5.0<0;1,0>:w     0:w              
(f1.1)  mov (8|M0)               r12.0<1>:f    r6.0<1;1,0>:f                    {I@5}
        add3 (8|M0)              r3.0<1>:d     r11.0<1;0>:d      acc2.0<1;0>:d     r25.0<1>:d       {I@1}
(f1.1)  mov (8|M0)               r6.0<1>:f     r7.0<1;1,0>:f                   
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r3.0<1;1,0>:ud    0x1F:uw              {I@1}
(f1.1)  mov (8|M0)               r7.0<1>:f     r15.0<1;1,0>:f                  
(f1.1)  mov (8|M0)               r15.0<1>:f    r26.0<1;1,0>:f                  
(f1.1)  mov (8|M0)               r26.0<1>:f    r10.0<1;1,0>:f                  
(f0.0)  sel (8|M0)               acc2.0<1>:d   r5.0<0;1,0>:w     0:w              
(f0.0)  mov (8|M0)               r12.0<1>:f    r6.0<1;1,0>:f                    {F@4}
        add3 (8|M0)              r17.0<1>:d    acc2.0<1;0>:d     r11.0<1;0>:d      r28.0<1>:d      
(f0.0)  mov (8|M0)               r6.0<1>:f     r7.0<1;1,0>:f                    {F@4}
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r17.0<1;1,0>:ud   0x1F:uw              {I@1}
(f0.0)  mov (8|M0)               r7.0<1>:f     r15.0<1;1,0>:f                   {F@4}
(~f1.1) mov (8|M0)               r16.0<1>:f    r10.0<1;1,0>:f                  
        and (8|M0)               acc2.0<1>:d   r13.0<1;1,0>:d    31:w               {Compacted}
(f0.0)  mov (8|M0)               r15.0<1>:f    r26.0<1;1,0>:f                   {F@5}
(~f0.0) mov (8|M0)               r16.0<1>:f    r26.0<1;1,0>:f                  
(f0.1)  sel (8|M0)               r8.0<1>:d     r6.0<1;1,0>:d     r12.0<1;1,0>:d   {F@5}
(f0.1)  sel (8|M0)               r9.0<1>:d     r7.0<1;1,0>:d     r6.0<1;1,0>:d    {F@4}
(f0.1)  sel (8|M0)               r10.0<1>:d    r5.0<0;1,0>:w     0:w               {F@3}
(f0.1)  sel (8|M0)               r2.0<1>:d     r15.0<1;1,0>:d    r7.0<1;1,0>:d    {F@2}
(f0.1)  sel (8|M0)               r3.0<1>:d     r16.0<1;1,0>:d    r15.0<1;1,0>:d   {F@1}
        shl (8|M0)               r18.0<1>:d    r8.0<1;1,0>:d     r14.0<1;1,0>:d   {Compacted,I@5}
        shr (8|M0)               r19.0<1>:ud   r9.0<1;1,0>:ud    acc2.0<1;1,0>:d  {I@5}
        cmp (8|M0)    (eq)f0.1   null<1>:d     r10.0<1;1,0>:d    -r17.0<1;1,0>:d  {I@5}
        or (8|M0)                r18.0<1>:d    r18.0<1;1,0>:d    r19.0<1;1,0>:d   {Compacted,I@2}
        shl (8|M0)               r11.0<1>:d    r9.0<1;1,0>:d     r14.0<1;1,0>:d   {Compacted}
        shr (8|M0)               r12.0<1>:ud   r2.0<1;1,0>:ud    acc2.0<1;1,0>:d 
(f0.1)  sel (8|M0)               r4.0<1>:d     r8.0<1;1,0>:d     r18.0<1;1,0>:d   {I@3}
        shr (8|M0)               r13.0<1>:ud   r3.0<1;1,0>:ud    acc2.0<1;1,0>:d 
        shr (8|M0)               r6.0<1>:ud    r4.0<1;1,0>:ud    29:w               {I@2}
        or (8|M0)                r11.0<1>:d    r11.0<1;1,0>:d    r12.0<1;1,0>:d   {Compacted}
(f0.1)  mov (8|M0)               r11.0<1>:f    r9.0<1;1,0>:f                    {I@1}
        and (8|M0)               r3.0<1>:d     r6.0<1;1,0>:d     1:w               {Compacted}
        shl (8|M0)               r7.0<1>:d     r4.0<1;1,0>:d     2:w               {Compacted}
        shr (8|M0)               acc2.0<1>:ud  r11.0<1;1,0>:ud   30:w               {F@1}
        mov (8|M0)               r24.0<1>:d    -r3.0<1;1,0>:d                   {I@3}
        shl (8|M0)               r14.0<1>:d    r2.0<1;1,0>:d     r14.0<1;1,0>:d   {Compacted}
        bfn.0x1E (8|M0)          r12.0<1>:ud   r7.0<1;0>:ud      acc2.0<1;0>:ud    r24.0<1>:ud      {I@2} // (s0|s1)^s2
        or (8|M0)                r14.0<1>:d    r14.0<1;1,0>:d    r13.0<1;1,0>:d   {Compacted,I@2}
(f0.1)  mov (8|M0)               r14.0<1>:f    r2.0<1;1,0>:f                    {I@1}
        lzd (8|M0)               r2.0<1>:ud    r12.0<1;1,0>:ud                  {F@1}
(W)     mov (1|M0)               r18.0<1>:d    31:w                              
        shl (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    2:w               {Compacted}
        shr (8|M0)               acc2.0<1>:ud  r14.0<1;1,0>:ud   30:w              
        add (8|M0)               r9.0<1>:d     r2.0<1;1,0>:d     1:w               {Compacted,I@4}
        shl (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted}
        bfn.0x78 (8|M0)          r13.0<1>:ud   r2.0<1;0>:ud      r18.0<0;0>:ud     r18.0<0>:ud      {I@5} // (~s0|~s1)^~s2
        bfn.0x1E (8|M0)          r8.0<1>:ud    r11.0<1;0>:ud     acc2.0<1;0>:ud    r24.0<1>:ud      {I@5} // (s0|s1)^s2
        and (8|M0)               acc2.0<1>:d   r9.0<1;1,0>:d     31:w               {Compacted,I@4}
        xor (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    r24.0<1;1,0>:d   {Compacted,I@4}
        shr (8|M0)               r16.0<1>:ud   r8.0<1;1,0>:ud    r13.0<1;1,0>:d   {I@3}
        shl (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    acc2.0<1;1,0>:d 
        shl (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     acc2.0<1;1,0>:d 
        shr (8|M0)               r14.0<1>:ud   r14.0<1;1,0>:ud   r13.0<1;1,0>:d   {I@4}
        shl (8|M0)               r10.0<1>:d    r6.0<1;1,0>:d     31:w               {Compacted}
        or (8|M0)                r12.0<1>:d    r12.0<1;1,0>:d    r16.0<1;1,0>:d   {Compacted,I@4}
        or (8|M0)                r6.0<1>:d     r8.0<1;1,0>:d     r14.0<1;1,0>:d   {Compacted,I@3}
        shr (8|M0)               r15.0<1>:ud   r12.0<1;1,0>:ud   9:w               {I@2}
        shl (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    23:w               {Compacted}
        shr (8|M0)               r17.0<1>:ud   r6.0<1;1,0>:ud    9:w               {I@3}
        shl (8|M0)               r7.0<1>:d     r2.0<1;1,0>:d     23:w               {Compacted}
        or (8|M0)                r12.0<1>:d    r12.0<1;1,0>:d    r17.0<1;1,0>:d   {Compacted,I@2}
(W)     mov (1|M0)               r5.0<1>:f     0.5:f                               {Compacted}
        lzd (8|M0)               r20.0<1>:ud   r12.0<1;1,0>:ud                  {I@1}
        add (8|M0)               r15.0<1>:d    r15.0<1;1,0>:d    -r7.0<1;1,0>:d   {Compacted}
        add (8|M0)               acc2.0<1>:d   r20.0<1;1,0>:d    1:w               {Compacted,I@2}
        bfn.0x78 (8|M0)          r8.0<1>:ud    r20.0<1;0>:ud     r18.0<0;0>:ud     r18.0<0>:ud      // (~s0|~s1)^~s2
        and (8|M0)               acc2.0<1>:d   acc2.0<1;1,0>:d   31:w              
        shr (8|M0)               r8.0<1>:ud    r6.0<1;1,0>:ud    r8.0<1;1,0>:d    {I@2}
        shl (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    acc2.0<1;1,0>:d 
        add3 (8|M0)              acc2.0<1>:d   r2.0<1;0>:d       r20.0<1;0>:d      1:w              
        add3 (8|M0)              r11.0<1>:d    r15.0<1;0>:d      r10.0<1;0>:d      r5.0<0>:d        {F@1}
        or (8|M0)                r12.0<1>:d    r12.0<1;1,0>:d    r8.0<1;1,0>:d    {Compacted,I@3}
(W)     mov (1|M0)               r9.0<1>:f     0x3FC90FDA:f                              
        shl (8|M0)               r7.0<1>:d     acc2.0<1;1,0>:d   23:w              
(W)     mov (1|M0)               r5.0<1>:f     -4.056482e+31:f                               {Compacted,I@3}
        mul (8|M0)               acc2.0<1>:f   r11.0<1;1,0>:f    0x3FC90FDA:f               {I@1}
        shr (8|M0)               r12.0<1>:ud   r12.0<1;1,0>:ud   9:w              
(W)     mov (1|M0)               r13.0<1>:f    1.0:f                               {Compacted}
(W)     mov (1|M0)               r9.1<1>:f     0x33A22168:f                              
        mad (8|M0)               acc2.0<1>:f   -acc2.0<1;0>:f    r11.0<1;0>:f      r9.0<0>:f        {F@5}
        add3 (8|M0)              r12.0<1>:d    r12.0<1;0>:d      -r7.0<1;0>:d      r5.0<0>:d        {A@1}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r11.0<1;0>:f      r9.1<0>:f        {Compacted,F@2}
        shr (8|M0)               r7.0<1>:ud    r4.0<1;1,0>:ud    30:w              
        add3 (8|M0)              r14.0<1>:d    r12.0<1;0>:d      r10.0<1;0>:d      r13.0<0>:d       {I@2}
        add (8|M0)               r65.0<1>:d    r3.0<1;1,0>:d     r7.0<1;1,0>:d    {Compacted,I@2}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r14.0<1;0>:f      r9.0<0>:f        {Compacted,I@2}
        and (8|M0)    (eq)f0.0   null<1>:d     r65.0<1;1,0>:d    1:w               {Compacted,I@1}
        mad (8|M0)               r63.0<1>:f    acc2.0<1;0>:f     r11.0<1;0>:f      r9.0<0>:f        {Compacted}
(W)     mov (1|M0)               r68.0<1>:f    0x2D47D74E:f                              
        mad (8|M0)               acc3.0<1>:f   r63.0<1;0>:f      -r11.0<1;0>:f     r9.0<0>:f        {Compacted,F@2}
(W)     mov (1|M0)               r50.4<1>:f    0x310F74F6:f                              
(W)     mov (1|M0)               r50.5<1>:f    0x3E2AAAAB:f                              
(W)     mov (1|M0)               r50.6<1>:f    8.333332e-03:f                              
(W)     mov (1|M0)               r50.7<1>:f    0xB95009D4:f                              
(W)     mov (1|M0)               r51.2<1>:f    2.725e-06:f                              
(W)     mov (1|M0)               r68.1<1>:f    1.589691e-10:f                              
(W)     mov (1|M0)               r51.3<1>:f    -2.505076e-08:f                              
        mul (8|M0)               r86.0<1>:f    r63.0<1;1,0>:f    r63.0<1;1,0>:f   {Compacted}
        add (8|M0)               r64.0<1>:f    acc2.0<1;1,0>:f   -acc3.0<1;1,0>:f
(f0.0)  goto (8|M0)                          L9640                  L9640                
L9504:
        mad (8|M0)               acc0.0<1>:f   r51.3<0;0>:f      r86.0<1;0>:f      r68.1<0>:f       {Compacted,F@2}
        mul (8|M0)               acc1.0<1>:f   r63.0<1;1,0>:f    r86.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   r51.2<0;0>:f      acc0.0<1;0>:f     r86.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r50.7<0;0>:f      acc0.0<1;0>:f     r86.0<1>:f       {Compacted}
        mad (8|M0)               r13.0<1>:f    r50.6<0;0>:f      acc0.0<1;0>:f     r86.0<1>:f       {Compacted}
        mul (8|M0)               acc0.0<1>:f   acc1.0<1;1,0>:f   r13.0<1;1,0>:f   {Compacted,F@1}
        mad (8|M0)               acc0.0<1>:f   -acc0.0<1;0>:f    r64.0<1;0>:f      r50.2<0>:f      
        mad (8|M0)               acc0.0<1>:f   -r64.0<1;0>:f     acc0.0<1;0>:f     r86.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r50.5<0>:f      
        add (8|M0)               acc0.0<1>:f   r63.0<1;1,0>:f    -acc0.0<1;1,0>:f
        mov (8|M0)               r66.0<1>:f    -acc0.0<1;1,0>:f                 {Compacted}
        goto (8|M0)                          L9640                  L9888                
L9640:
        join (8|M0)                          L9888                                
L9656:
        mad (8|M0)               acc0.0<1>:f   r50.4<0;0>:f      -r86.0<1;0>:f     r68.0<0>:f       {Compacted}
        mov (8|M0)               r3.0<1>:f     (abs)r63.0<1;1,0>:f              {Compacted}
        mad (8|M0)               acc0.0<1>:f   r50.3<0;0>:f      acc0.0<1;0>:f     r86.0<1>:f       {Compacted}
        add (8|M0)               r7.0<1>:d     r3.0<1;1,0>:d     -1050253722:d               {F@2}
        mad (8|M0)               acc0.0<1>:f   r49.7<0;0>:f      acc0.0<1;0>:f     r86.0<1>:f       {Compacted}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r3.0<1;1,0>:ud    0x3F480000:ud             
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r7.0<1;1,0>:ud    0xAE6667:ud              {I@2}
        mad (8|M0)               acc0.0<1>:f   r49.6<0;0>:f      acc0.0<1;0>:f     r86.0<1>:f       {Compacted}
        add (8|M0)               r6.0<1>:d     r3.0<1;1,0>:d     -16777216:d              
        mad (8|M0)               acc0.0<1>:f   r49.5<0;0>:f      acc0.0<1;0>:f     r86.0<1>:f       {Compacted}
        mul (8|M0)               acc1.0<1>:f   r63.0<1;1,0>:f    r64.0<1;1,0>:f   {Compacted}
(f1.1)  sel (8|M0)               r16.0<1>:f    r6.0<1;1,0>:f     0.0:f               {I@1}
        mul (8|M0)               acc0.0<1>:f   r86.0<1;1,0>:f    acc0.0<1;1,0>:f 
(f1.0)  mov (8|M0)               r16.0<1>:ud   0x3E900000:ud                              {F@2}
        mad (8|M0)               acc0.0<1>:f   -acc1.0<1;0>:f    acc0.0<1;0>:f     r86.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   -r16.0<1;0>:f     r86.0<1;0>:f      r50.2<0>:f       {Compacted,I@1}
        add (8|M0)               acc2.0<1>:f   -r16.0<1;1,0>:f   1.0:f               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -acc1.0<1;1,0>:f
        add (8|M0)               r66.0<1>:f    acc2.0<1;1,0>:f   acc0.0<1;1,0>:f 
L9888:
        join (8|M0)                          L10424                                
L9904:
        shl (8|M0)               r4.0<1>:d     r65.0<1;1,0>:d    30:w               {Compacted}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r62.0<1;1,0>:ud   0x7F7FFFFF:ud             
        bfn.0x78 (8|M0)          r2.0<1>:ud    r4.0<1;0>:ud      r38.0<0;0>:ud     r66.0<1>:ud      {A@1} // (~s0|~s1)^~s2
        and (8|M0)               r72.0<1>:d    r4.0<1;1,0>:d     -2147483648:d              
(~f1.0) sel (8|M0)               r60.0<1>:f    r2.0<1;1,0>:f     qnan(0x0):f               {I@2}
(f0.0)  goto (8|M0)                          L10240                  L10240                
L9992:
        mad (8|M0)               acc0.0<1>:f   r50.4<0;0>:f      -r86.0<1;0>:f     r68.0<0>:f       {Compacted}
        mov (8|M0)               r3.0<1>:f     (abs)r63.0<1;1,0>:f              {Compacted}
        mad (8|M0)               acc0.0<1>:f   r50.3<0;0>:f      acc0.0<1;0>:f     r86.0<1>:f       {Compacted}
        add (8|M0)               r7.0<1>:d     r3.0<1;1,0>:d     -1050253722:d               {F@2}
        mad (8|M0)               acc0.0<1>:f   r49.7<0;0>:f      acc0.0<1;0>:f     r86.0<1>:f       {Compacted}
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r3.0<1;1,0>:ud    0x3F480000:ud             
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r7.0<1;1,0>:ud    0xAE6667:ud              {I@2}
        mad (8|M0)               acc0.0<1>:f   r49.6<0;0>:f      acc0.0<1;0>:f     r86.0<1>:f       {Compacted}
        add (8|M0)               r6.0<1>:d     r3.0<1;1,0>:d     -16777216:d              
        mad (8|M0)               acc0.0<1>:f   r49.5<0;0>:f      acc0.0<1;0>:f     r86.0<1>:f       {Compacted}
        mul (8|M0)               acc1.0<1>:f   r63.0<1;1,0>:f    r64.0<1;1,0>:f   {Compacted}
(f0.1)  sel (8|M0)               r16.0<1>:f    r6.0<1;1,0>:f     0.0:f               {I@1}
        mul (8|M0)               acc0.0<1>:f   r86.0<1;1,0>:f    acc0.0<1;1,0>:f 
(f0.0)  mov (8|M0)               r16.0<1>:ud   0x3E900000:ud                              {F@2}
        mad (8|M0)               acc0.0<1>:f   -acc1.0<1;0>:f    acc0.0<1;0>:f     r86.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   -r16.0<1;0>:f     r86.0<1;0>:f      r50.2<0>:f       {Compacted,I@1}
        add (8|M0)               acc2.0<1>:f   -r16.0<1;1,0>:f   1.0:f               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -acc1.0<1;1,0>:f
        add (8|M0)               r67.0<1>:f    acc2.0<1;1,0>:f   acc0.0<1;1,0>:f 
        goto (8|M0)                          L10240                  L10368                
L10240:
        join (8|M0)                          L10368                                
L10256:
        mad (8|M0)               acc0.0<1>:f   r51.3<0;0>:f      r86.0<1;0>:f      r68.1<0>:f       {Compacted}
        mul (8|M0)               acc1.0<1>:f   r63.0<1;1,0>:f    r86.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   r51.2<0;0>:f      acc0.0<1;0>:f     r86.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r50.7<0;0>:f      acc0.0<1;0>:f     r86.0<1>:f       {Compacted}
        mad (8|M0)               r13.0<1>:f    r50.6<0;0>:f      acc0.0<1;0>:f     r86.0<1>:f       {Compacted}
        mul (8|M0)               acc0.0<1>:f   acc1.0<1;1,0>:f   r13.0<1;1,0>:f   {Compacted,F@1}
        mad (8|M0)               acc0.0<1>:f   -acc0.0<1;0>:f    r64.0<1;0>:f      r50.2<0>:f      
        mad (8|M0)               acc0.0<1>:f   -r64.0<1;0>:f     acc0.0<1;0>:f     r86.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r50.5<0>:f      
        add (8|M0)               r67.0<1>:f    r63.0<1;1,0>:f    -acc0.0<1;1,0>:f
L10368:
        join (8|M0)                          L10424                                
L10384:
        xor (8|M0)               r4.0<1>:d     r59.0<1;1,0>:d    r67.0<1;1,0>:d   {Compacted,F@1}
        bfn.0x96 (8|M0)          r2.0<1>:ud    r4.0<1;0>:ud      r72.0<1;0>:ud     r62.0<1>:ud      {I@1} // s0^s1^s2
(~f1.0) sel (8|M0)               r61.0<1>:f    r2.0<1;1,0>:f     qnan(0x0):f               {I@1}
L10424:
        join (8|M0)                          L10840                                
L10440:
        and (8|M0)               r4.0<1>:d     r33.0<1;1,0>:d    15:w               {Compacted}
        mul (8|M0)               r2.0<1>:d     r34.0<1;1,0>:d    3456:w               {F@1}
        mul (8|M0)               acc2.0<1>:d   r4.0<1;1,0>:d     72:w               {Compacted,I@2}
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     acc2.0<1;1,0>:d  {I@3}
        add3 (8|M0)              r7.0<1>:d     r2.0<1;0>:d       acc2.0<1;0>:d     r46.0<1>:d      
        add3 (8|M0)              acc2.0<1>:d   acc0.0<1;0>:d     r46.0<1;0>:d      36:w              
        add3 (8|M0)              r6.0<1>:d     acc0.0<1;0>:d     r46.0<1;0>:d      1188:w              
        add3 (8|M0)              acc0.0<1>:d   acc0.0<1;0>:d     r46.0<1;0>:d      1152:w              
        shl (8|M0)               r9.0<1>:d     acc2.0<1;1,0>:d   2:w              
        shl (8|M0)               r11.0<1>:d    r6.0<1;1,0>:d     2:w               {Compacted,I@3}
        send.ugm (8|M0)          r13      r9      null:0  a0.0        0x22100500           {ExBSO,A@2,$0} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r14      r11     null:0  a0.0        0x22100500           {ExBSO,A@1,$1} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        shl (8|M0)               r12.0<1>:d    r7.0<1;1,0>:d     2:w               {Compacted}
        shl (8|M0)               r15.0<1>:d    acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          r16      r12     null:0  a0.0        0x22100500           {ExBSO,A@2,$3} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r17      r15     null:0  a0.0        0x22100500           {ExBSO,A@1,$4} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        mul (8|M0)               acc0.0<1>:f   r61.0<1;1,0>:f    r13.0<1;1,0>:f   {Compacted,$0.dst}
        mul (8|M0)               acc1.0<1>:f   r13.0<1;1,0>:f    r60.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   r61.0<1;1,0>:f    r14.0<1;1,0>:f   {Compacted,$1.dst}
        mul (8|M0)               acc3.0<1>:f   r14.0<1;1,0>:f    r60.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r22.0<1>:f    -acc0.0<1;0>:f    r16.0<1;0>:f      r60.0<1>:f       {$3.dst}
        mad (8|M0)               r2.0<1>:f     acc1.0<1;0>:f     r16.0<1;0>:f      r61.0<1>:f      
        mad (8|M0)               r3.0<1>:f     -acc2.0<1;0>:f    r17.0<1;0>:f      r60.0<1>:f       {$4.dst}
        mad (8|M0)               r23.0<1>:f    acc3.0<1;0>:f     r17.0<1;0>:f      r61.0<1>:f      
        send.ugm (8|M0)          null     r12     r22:1   a0.0        0x22000504           {ExBSO,A@4,$5} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r9      r2:1    a0.0        0x22000504           {ExBSO,A@3,$6} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r15     r3:1    a0.0        0x22000504           {ExBSO,A@2,$7} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r11     r23:1   a0.0        0x22000504           {ExBSO,A@1,$8} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L10840:
        join (8|M0)                          L10856                                
L10856:
(W)     mov (8|M0)               r127.0<1>:f   r27.0<1;1,0>:f                   {Compacted,$2.src}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L10880:
(W)     mov (16|M0)              null<1>:ud    0xD3EDF0E9:ud                             
(W)     mov (16|M0)              null<1>:ud    0x95520BF5:ud                             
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
