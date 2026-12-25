L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x024844FD           {A@1,$0} // wr:1h+0, rd:4; oword aligned block read x8
(W)     mov (8|M0)               r58.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
// a0.2: positions [tokens][8][8] FP32. Block i has the position of pair 8l + i in lane l, on that pair's axis. The angle of
// each i loads its block into r1, at token * 256 + i * 32.
(W)     mov (1|M0) a0.2<1>:ud r5.7<0;1,0>:ud {A@1}
(W)     shr (1|M0)               r3.7<1>:ud    r3.5<0;1,0>:ud    23:w               {A@1}
(W)     cmp (8|M0)    (ne)f1.1   null<1>:f     r3.5<0;1,0>:f     0.0:f              
(W)     and (1|M0)               r33.5<1>:d    r3.7<0;1,0>:d     255:w               {I@1}
(W)     and (1|M0)               r34.4<1>:d    r3.5<0;1,0>:d     8388607:d              
(W)     mov (1|M0)               r34.1<1>:f    1.0:f                               {Compacted}
(W)     mov (1|M0)               r35.4<1>:uw   f1.1<0;1,0>:uw                  
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r33.5<0;1,0>:ud   0x7F:uw              {A@2}
(W)     mov (1|M0)               r9.0<1>:f     0x3FFFC000:f                              
(W)     add (1|M0)               r2.0<1>:d     r3.5<0;1,0>:d     1081999360:d              
(W)     and (1|M0)               r6.1<1>:d     r3.5<0;1,0>:d     8323072:d              
(W)     mov (1|M0)               r35.5<1>:uw   f1.1<0;1,0>:uw                  
(W)     cmp (8|M0)    (eq)f1.1   null<1>:f     (abs)r3.5<0;1,0>:f  inf:f             {A@1}
(W)     cmp (8|M0)    (ne)f0.0   null<1>:d     r33.5<0;1,0>:d    127:w              
(W)     or (1|M0)                r3.6<1>:d     r34.4<0;1,0>:d    1065353216:d              
(W)     bfn.0xE0 (1|M0)          r34.2<1>:ud   r34.4<0;0>:ud     r34.1<0;0>:ud     r9.0<0>:d        {A@2} // (s0|s1)&s2
(W)     cmp (8|M0)    (lt)f0.1   null<1>:d     r2.0<0;1,0>:d     2147221505:d              
(W)     add (1|M0)               r7.0<1>:d     r6.1<0;1,0>:d     65536:d              
(W)     mov (1|M0)               r35.6<1>:uw   f1.1<0;1,0>:uw                  
(W)     add (1|M0)               r34.0<1>:f    r3.6<0;1,0>:f     -r34.2<0;1,0>:f  {A@4}
(W)     and (1|M0)               r2.0<1>:d     r3.5<0;1,0>:d     -2139095041:d              
(W)     cmp (1|M0)    (gt)f1.1   r3.6<1>:f     r3.5<0;1,0>:f     0.0:f               {I@2}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r33.5<0;1,0>:d    0:w               {A@1}
(W)     mov (8|M0)               r57.0<1>:w    0x76543210:v                              
(W)     add (1|M0)               r5.7<1>:d     r3.7<0;1,0>:d     -127:w              
(W)     shr (1|M0)               r8.0<1>:ud    r7.0<0;1,0>:ud    17:w              
(W&~f0.0) cmp (8|M0)  (ne)f0.0   null<1>:d     r2.0<0;1,0>:d     0:w               {I@5}
(W)     mul (1|M0)               r2.0<1>:f     (abs)r3.5<0;1,0>:f  0x5F800000:f             {Compacted,I@1}
        mov (8|M0)               r62.0<1>:d    r57.0<1;1,0>:uw                 
(W)     mov (1|M0)               r6.0<1>:f     r5.7<0;1,0>:d                    {Compacted}
(W)     mul (1|M0)               r34.3<1>:d    r8.0<0;1,0>:d     12:w               {Compacted}
(W&f1.1) sel (1|M0)              r8.0<1>:f     r2.0<0;1,0>:f     (abs)r3.5<0;1,0>:f {A@1}
        shl (8|M0)               r96.0<1>:d    r62.0<1;1,0>:d    4:w               {Compacted}
(W)     mul (1|M0)               r33.7<1>:f    r6.0<0;1,0>:f     0x3F317000:f               {F@2}
(W)     mul (1|M0)               r33.6<1>:f    r6.0<0;1,0>:f     0x3805FDF4:f              
(W)     mov (1|M0)               r6.0<1>:f     (abs)r8.0<0;1,0>:f               {Compacted,F@3}
(W)     mov (1|M0)               r2.2<1>:hf    -qnan(0x1C0):hf                             
(W)     add (1|M0)               r7.0<1>:d     r6.0<0;1,0>:d     -1060634624:d               {F@2}
        mov (8|M0)               r6.0<1>:f     r96.0<1;1,0>:ud                  {Compacted,A@1}
(W&f1.1) sel (1|M0)              r5.7<1>:d     r2.2<0;1,0>:w     0:w               {F@2}
        mul (8|M0)               r93.0<1>:f    r6.0<1;1,0>:f     0.0078125:f               {Compacted,F@1}
(W)     mov (1|M0)               r32.5<1>:f    0x807FFFFF:f                              
        cmp (8|M0)    (eq)f1.1   null<1>:d     r93.0<1;1,0>:d    987371264:d               {F@2}
(W)     bfn.0xF8 (1|M0)          r33.4<1>:ud   r8.0<0;0>:ud      r32.5<0;0>:ud     r34.1<0>:ud      {F@1} // s0&s1|s2
(W)     add (1|M0)               r34.6<1>:d    r3.5<0;1,0>:d     -1065350751:d              
(W)     mov (1|M0)               r35.0<1>:d    -r3.6<0;1,0>:d                  
(~f1.1) cmp (8|M0)    (eq)f1.1   null<1>:d     r93.0<1;1,0>:d    969974724:d              
(W)     mul (1|M0)               r2.0<1>:f     r33.4<0;1,0>:f    4097.0:f               {I@4}
(W)     and (1|M0)               r3.6<1>:d     r8.0<0;1,0>:d     7864320:d              
(W)     cmp (8|M0)    (ne)f1.0   null<1>:d     r33.5<0;1,0>:d    255:w              
(~f1.1) cmp (8|M0)    (eq)f1.1   null<1>:d     r93.0<1;1,0>:d    998371128:d              
(W)     asr (1|M0)               r8.1<1>:d     r7.0<0;1,0>:d     23:w               {Compacted}
(W)     add (1|M0)               r2.1<1>:f     r2.0<0;1,0>:f     -r33.4<0;1,0>:f  {F@1}
(W)     add (1|M0)               r9.1<1>:d     r3.6<0;1,0>:d     524288:d               {I@4}
(~f1.1) cmp (8|M0)    (eq)f1.1   null<1>:d     r93.0<1;1,0>:d    992228577:d              
(W)     add (1|M0)               r9.0<1>:d     r8.1<0;1,0>:d     r5.7<0;1,0>:d    {I@3}
(W)     add (1|M0)               r33.2<1>:f    r2.0<0;1,0>:f     -r2.1<0;1,0>:f   {F@1}
(W)     shr (1|M0)               r10.0<1>:ud   r9.1<0;1,0>:ud    20:w               {I@3}
(~f1.1) cmp (8|M0)    (eq)f1.1   null<1>:d     r93.0<1;1,0>:d    1030953463:d              
(W)     mov (1|M0)               r33.0<1>:f    r58.1<0;1,0>:ud                  {Compacted}
(W)     add (1|M0)               r34.5<1>:d    r3.5<0;1,0>:d     2139095040:d              
(W)     shr (1|M0)               r32.7<1>:ud   r3.5<0;1,0>:ud    31:w              
(f1.1)  cmp (8|M0)    (lt)f1.1   null<1>:ud    r34.6<0;1,0>:ud   0x9A1:uw             
(W)     mul (1|M0)               r32.6<1>:f    r3.5<0;1,0>:f     r3.5<0;1,0>:f   
(W)     mov (1|M0)               r32.4<1>:f    -0.0:f                               {Compacted}
(W)     mov (1|M0)               r32.3<1>:f    0x7FFFFF:f                              
(W&~f1.0) cmp (8|M0)  (eq)f1.0   null<1>:d     r34.4<0;1,0>:d    0:w              
(W)     mov (1|M0)               r33.3<1>:f    r9.0<0;1,0>:d                    {Compacted,I@7}
(W)     add (1|M0)               r33.1<1>:f    r33.4<0;1,0>:f    -r33.2<0;1,0>:f  {F@6}
(W)     shl (1|M0)               r34.7<1>:d    r10.0<0;1,0>:d    2:w               {Compacted,I@6}
(W)     shl (1|M0)               r35.1<1>:d    r10.0<0;1,0>:d    3:w               {Compacted}
(f1.1)  goto (8|M0)                          L5992                  L5992                
L1136:
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r2.0<1>:ud    r34.3<0;1,0>:d    20:w              
(W)     send.ugm (1|M0)          r6       r2      null:0  a0.0        0x2210A500           {ExBSO,A@1,$1} // wr:1+0, rd:1; load.ugm.d32x3t.a32.bss[a0.0]
(W)     mul (1|M0)               r3.6<1>:f     r6.2<0;1,0>:f     r34.2<0;1,0>:f   {$1.dst}
(W)     mul (1|M0)               r7.3<1>:f     r34.0<0;1,0>:f    r6.2<0;1,0>:f   
(W)     add (1|M0)               r5.7<1>:f     r3.6<0;1,0>:f     -1.0:f               {F@2}
(W)     mov (2|M0)               r7.0<1>:ud    r6.0<1;1,0>:ud                  
(W)     add (1|M0)               r7.4<1>:f     r7.3<0;1,0>:f     r5.7<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.3<1>:f     r7.0<0;1,0>:f     r5.7<0;1,0>:f    {I@1}
(W)     mul (1|M0)               r7.5<1>:f     r7.4<0;1,0>:f     0.25:f               {F@2}
(W)     mul (1|M0)               r10.1<1>:f    r7.4<0;1,0>:f     r7.4<0;1,0>:f   
(W)     add (1|M0)               r8.0<1>:f     -r7.5<0;1,0>:f    0x3EAAAAAB:f               {F@2}
(W)     add (1|M0)               r2.1<1>:f     r33.6<0;1,0>:f    r7.1<0;1,0>:f   
(W)     mul (1|M0)               r9.0<1>:f     r7.4<0;1,0>:f     r8.0<0;1,0>:f    {Compacted,F@2}
(W&~f0.1) sel (1|M0)             r3.7<1>:d     r7.3<0;1,0>:d     0:w              
(W)     add (1|M0)               r10.0<1>:f    r9.0<0;1,0>:f     -0.5:f               {Compacted,F@1}
(W&f0.1) sel (1|M0)              r5.7<1>:d     r7.3<0;1,0>:d     0:w              
(W)     mul (1|M0)               r11.0<1>:f    r10.1<0;1,0>:f    r10.0<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r2.0<1>:f     r33.7<0;1,0>:f    r6.3<0;1,0>:f   
(W)     add (1|M0)               r3.6<1>:f     r2.1<0;1,0>:f     r11.0<0;1,0>:f   {F@2}
(W)     add (1|M0)               r35.5<1>:f    r2.0<0;1,0>:f     r3.7<0;1,0>:f    {A@2}
(W)     add (1|M0)               r35.4<1>:f    r3.6<0;1,0>:f     r5.7<0;1,0>:f    {A@1}
        mul (8|M0)               acc0.0<1>:f   r93.0<1;1,0>:f    4097.0:f              
(W)     add (1|M0)               r12.0<1>:f    r35.5<0;1,0>:f    r35.4<0;1,0>:f   {F@2}
        add (8|M0)               acc1.0<1>:f   r93.0<1;1,0>:f    -acc0.0<1;1,0>:f
(W)     mul (1|M0)               r8.0<1>:f     r12.0<0;1,0>:f    4097.0:f               {F@2}
        add (8|M0)               r104.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
(W)     add (1|M0)               r8.1<1>:f     r12.0<0;1,0>:f    r8.0<0;1,0>:f    {Compacted,F@2}
        add (8|M0)               r125.0<1>:f   r93.0<1;1,0>:f    -r104.0<1;1,0>:f {Compacted,F@2}
(W)     add (1|M0)               r5.7<1>:f     r8.1<0;1,0>:f     -r8.0<0;1,0>:f   {F@2}
        mul (8|M0)               r56.0<1>:f    r104.0<1;1,0>:f   r5.7<0;1,0>:f    {Compacted,F@1}
        mov (8|M0)               r2.0<1>:f     (abs)r56.0<1;1,0>:f              {Compacted,F@1}
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r2.0<1;1,0>:ud    0x42819F00:ud              {F@1}
(~f1.1) cmp (8|M0)    (gt)f1.1   null<1>:ud    r93.0<1;1,0>:ud   0x7F7FFFFF:ud             
(~f1.1) cmp (8|M0)    (gt)f1.1   null<1>:d     r34.5<0;1,0>:d    -16777218:d              
(f1.1)  goto (8|M0)                          L2008                  L2008                
L1656:
        mul (8|M0)               acc0.0<1>:f   r56.0<1;1,0>:f    1.442695e+00:f              
(W)     add (1|M0)               r2.0<1>:f     r35.5<0;1,0>:f    -r5.7<0;1,0>:f   {I@4}
        add (8|M0)               r9.0<1>:f     acc0.0<1;1,0>:f   0x4B400000:f               {Compacted}
(W)     add (1|M0)               r3.6<1>:f     r35.4<0;1,0>:f    r2.0<0;1,0>:f    {F@2}
        add (8|M0)               acc0.0<1>:f   r9.0<1;1,0>:f     0xCB400000:f               {Compacted,F@2}
        mul (8|M0)               acc1.0<1>:f   r125.0<1;1,0>:f   r5.7<0;1,0>:f    {Compacted}
        mul (8|M0)               acc2.0<1>:f   r125.0<1;1,0>:f   r3.6<0;1,0>:f    {Compacted,F@3}
        mul (8|M0)               acc3.0<1>:f   acc0.0<1;1,0>:f   0x3F317200:f              
        mul (8|M0)               r8.0<1>:f     r104.0<1;1,0>:f   r3.6<0;1,0>:f    {Compacted}
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   acc2.0<1;1,0>:f 
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   0x35BFBE8E:f              
        add (8|M0)               acc2.0<1>:f   r56.0<1;1,0>:f    -acc3.0<1;1,0>:f
        add (8|M0)               acc1.0<1>:f   r8.0<1;1,0>:f     acc1.0<1;1,0>:f  {F@4}
        add (8|M0)               acc0.0<1>:f   acc2.0<1;1,0>:f   -acc0.0<1;1,0>:f
        shl (8|M0)               r11.0<1>:d    r9.0<1;1,0>:d     23:w               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   0x3C07D9FE:f              
        add (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   0x3D2B8392:f              
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   0x3E2AACAC:f              
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   0x3EFFFF34:f              
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   9.999999e-01:f              
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r8.0<1>:f     acc0.0<1;1,0>:f   1.0:f               {Compacted}
        add (8|M0)               r88.0<1>:d    r11.0<1;1,0>:d    r8.0<1;1,0>:d    {Compacted,A@1}
        goto (8|M0)                          L2008                  L6024                
L2008:
        join (8|M0)                          L5992                                
L2024:
        add (8|M0)               r2.0<1>:d     r93.0<1;1,0>:d    -2139095040:d              
        shr (8|M0)               r100.0<1>:ud  r93.0<1;1,0>:ud   23:w              
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r2.0<1;1,0>:ud    0xC0000000:ud              {I@2}
        and (8|M0)               r25.0<1>:d    r93.0<1;1,0>:d    8388607:d              
(f1.1)  goto (8|M0)                          L2432                  L2432                
L2104:
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r93.0<1;1,0>:ud   0x4B7FFFFF:ud             
(f1.1)  goto (8|M0)                          L2368                  L2368                
L2136:
        add (8|M0)               r2.0<1>:d     r93.0<1;1,0>:d    8388608:d              
        shr (8|M0)               r2.0<1>:ud    r2.0<1;1,0>:ud    23:w               {I@1}
        and (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     31:w               {Compacted,I@1}
        shl (8|M0)               r91.0<1>:d    r93.0<1;1,0>:d    acc0.0<1;1,0>:d 
        and (8|M0)    (eq)f1.1   null<1>:d     r91.0<1;1,0>:d    8388607:d               {I@1}
(~f1.1) goto (8|M0)                          L2304                  L2304                
L2224:
        and (8|M0)    (eq)f1.1   null<1>:d     r91.0<1;1,0>:d    8388608:d              
(W)     mov (1|M0)               r2.0<1>:hf    0x2:hf                             
(f1.1)  sel (8|M0)               r6.0<2>:b     r2.0<0;1,0>:w     1:w               {F@1}
        mov (8|M0)               r9.0<1>:b     r6.0<2;1,0>:b                    {I@1}
        goto (8|M0)                          L2304                  L2480                
L2304:
        join (8|M0)                          L2368                                
L2320:
(W)     mov (1|M0)               r2.0<2>:b     0:w                              
        mov (8|M0)               r9.0<1>:b     r2.0<0;1,0>:b                    {I@1}
        goto (8|M0)                          L2368                  L2480                
L2368:
        join (8|M0)                          L2432                                
L2384:
(W)     mov (1|M0)               r2.0<2>:b     2:w                              
        mov (8|M0)               r9.0<1>:b     r2.0<0;1,0>:b                    {I@1}
        goto (8|M0)                          L2432                  L2480                
L2432:
        join (8|M0)                          L2480                                
L2448:
(W)     mov (1|M0)               r2.0<2>:b     0:w                              
        mov (8|M0)               r9.0<1>:b     r2.0<0;1,0>:b                    {I@1}
L2480:
        join (8|M0)                          L5992                                
L2496:
        bfn.0xF8 (8|M0)          r2.0<1>:ud    r93.0<1;0>:ud     r32.3<0;0>:ud     r100.0<1>:ud     // s0&s1|s2
(W)     mov (1|M0)               r3.12<1>:hf   0x1:hf                             
        cmp (8|M0)    (ne)f1.1   null<1>:d     r2.0<1;1,0>:d     0:w               {I@1}
(f0.0)  sel (8|M0)               r6.0<1>:uw    r3.12<0;1,0>:uw   0x0:uw              {F@1}
(f1.1)  sel (8|M0)               r7.0<1>:uw    r3.12<0;1,0>:uw   0x0:uw             
        and (8|M0)    (ne)f1.1   null<1>:uw    r6.0<1;1,0>:uw    r7.0<1;1,0>:uw   {I@1}
(f1.1)  goto (8|M0)                          L2656                  L2656                
L2608:
        add (8|M0)               r8.0<1>:f     r3.5<0;1,0>:f     r93.0<1;1,0>:f   {Compacted}
        bfn.0xEA (8|M0)          r2.0<1>:ud    r34.1<0;0>:ud     r8.0<1;0>:ud      r32.4<0>:ud      {F@1} // s0|s1&s2
        mul (8|M0)               r88.0<1>:f    r2.0<1;1,0>:f     r2.0<1;1,0>:f    {Compacted,I@1}
        goto (8|M0)                          L2656                  L6024                
L2656:
        join (8|M0)                          L5992                                
L2672:
        cmp (8|M0)    (ne)f1.1   null<1>:d     r100.0<1;1,0>:d   255:w              
(W)     mov (1|M0)               r2.0<1>:hf    0x1:hf                             
(f1.0)  sel (8|M0)               r6.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw              {F@1}
(~f1.1) cmp (8|M0)    (eq)f1.1   null<1>:d     r25.0<1;1,0>:d    0:w              
(f1.1)  sel (8|M0)               r7.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        and (8|M0)    (ne)f1.1   null<1>:uw    r6.0<1;1,0>:uw    r7.0<1;1,0>:uw   {I@1}
(f1.1)  goto (8|M0)                          L2808                  L2808                
L2784:
        add (8|M0)               r88.0<1>:f    r3.5<0;1,0>:f     r93.0<1;1,0>:f   {Compacted}
        goto (8|M0)                          L2808                  L6024                
L2808:
        join (8|M0)                          L5992                                
L2824:
(W)     mov (1|M0)               f1.1<1>:uw    r35.4<0;1,0>:uw                 
        mov (8|M0)               r71.0<1>:d    r9.0<1;1,0>:ub                  
(f1.1)  goto (8|M0)                          L2976                  L2976                
L2872:
        and (8|M0)               acc0.0<1>:d   r71.0<1;1,0>:d    r32.7<0;1,0>:d   {I@2}
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w              
        or (8|M0)                r2.0<1>:d     r2.0<1;1,0>:d     2408:w               {I@1}
        send.ugm (8|M0)          r6       r2      null:0  a0.0        0x22100500           {ExBSO,A@1,$2} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        mul (8|M0)               r88.0<1>:f    r32.6<0;1,0>:f    r6.0<1;1,0>:f    {Compacted,$2.dst}
        goto (8|M0)                          L2976                  L6024                
L2976:
        join (8|M0)                          L5992                                
L2992:
        cmp (8|M0)    (ne)f1.0   null<1>:d     r100.0<1;1,0>:d   255:w              
(W)     not (1|M0)               f1.1<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
(~f1.1) cmp (8|M0)    (ne)f1.1   null<1>:d     r71.0<1;1,0>:d    0:w              
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     r3.5<0;1,0>:f     -1.0:f               {A@1}
(f1.1)  goto (8|M0)                          L5904                  L5904                
L3064:
        cmp (8|M0)    (ne)f1.0   null<1>:d     r100.0<1;1,0>:d   255:w              
(f1.0)  cmp (8|M0)    (ne)f1.0   null<1>:d     r33.5<0;1,0>:d    255:w              
(~f1.0) goto (8|M0)                          L5648                  L5648                
L3112:
        or (8|M0)     (eq)f1.1   null<1>:d     r71.0<1;1,0>:d    r35.0<0;1,0>:d   {F@1}
(f1.1)  goto (8|M0)                          L5608                  L5608                
L3144:
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r2.0<1>:ud    r34.7<0;1,0>:d    924:w              
(W)     send.ugm (1|M0)          r6       r2      null:0  a0.0        0x22108500           {ExBSO,A@1,$3} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     mov (1|M0)               r17.3<1>:f    r6.0<0;1,0>:f                    {Compacted,$3.dst}
(W)     add (1|M0)               r6.0<1>:ud    r35.1<0;1,0>:d    960:w               {F@1}
(W)     mul (1|M0)               r3.6<1>:f     r17.3<0;1,0>:f    r33.4<0;1,0>:f  
        sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          r12      r6      null:0  a0.0        0x22109500           {ExBSO,$4} // wr:1+0, rd:1; load.ugm.d32x2t.a32.bss[a0.0]
(W)     and (1|M0)               r3.7<1>:d     r3.6<0;1,0>:d     1966080:d               {F@1}
        and (8|M0)               acc0.0<1>:d   r71.0<1;1,0>:d    r32.7<0;1,0>:d  
(W)     add (1|M0)               r5.7<1>:d     r3.7<0;1,0>:d     131072:d               {I@2}
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   2:w               {$4.src}
(W)     shr (1|M0)               r7.0<1>:ud    r5.7<0;1,0>:ud    18:w               {I@2}
        or (8|M0)                r6.0<1>:d     r6.0<1;1,0>:d     2408:w               {I@2}
(W)     shl (1|M0)               r7.1<1>:d     r7.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r2.1<1>:d     r7.0<0;1,0>:d     3:w               {Compacted}
(W)     add (1|M0)               r8.0<1>:ud    r7.1<0;1,0>:d     1032:w               {I@2}
(W)     add (1|M0)               r13.0<1>:ud   r2.1<0;1,0>:d     1068:w               {I@2}
(W)     send.ugm (1|M0)          r9       r8      null:0  a0.0        0x22108500           {ExBSO,A@2,$5} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$5.src}
(W)     send.ugm (1|M0)          r8       r13     null:0  a0.0        0x22109500           {ExBSO,A@1,$6} // wr:1+0, rd:1; load.ugm.d32x2t.a32.bss[a0.0]
        send.ugm (8|M0)          r88      r6      null:0  a0.0        0x22100500           {ExBSO,$7} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (2|M0)               r17.0<1>:f    r12.0<1;1,0>:f                   {Compacted,$4.dst}
(W)     add (1|M0)               r14.5<1>:f    r17.0<0;1,0>:f    r33.3<0;1,0>:f   {F@1}
(W)     mov (1|M0)               r17.2<1>:f    r9.0<0;1,0>:f                    {Compacted,$5.dst}
(W)     mul (1|M0)               r10.0<1>:f    r3.6<0;1,0>:f     r17.2<0;1,0>:f   {F@1}
(W)     and (1|M0)               r10.1<1>:d    r10.0<0;1,0>:d    507904:d               {F@1}
(W)     add (1|M0)               r11.0<1>:d    r10.1<0;1,0>:d    16384:w               {I@1}
(W)     shr (1|M0)               r2.0<1>:ud    r11.0<0;1,0>:ud   15:w               {I@1}
(W)     shl (1|M0)               r2.2<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     shl (1|M0)               r5.7<1>:d     r2.0<0;1,0>:d     3:w               {Compacted}
(W)     add (1|M0)               r14.0<1>:ud   r2.2<0;1,0>:d     1140:w               {I@2}
(W)     add (1|M0)               r15.0<1>:ud   r5.7<0;1,0>:d     1208:w               {I@2}
(W)     send.ugm (1|M0)          r9       r14     null:0  a0.0        0x22108500           {ExBSO,A@2,$8} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r16      r15     null:0  a0.0        0x22109500           {ExBSO,A@1,$9} // wr:1+0, rd:1; load.ugm.d32x2t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$9.src}
(W)     mov (2|M0)               r15.0<1>:f    r8.0<1;1,0>:f                    {Compacted,$6.dst}
        sync.nop                             null                             {Compacted,$8.src}
(W)     add (1|M0)               r14.4<1>:f    r14.5<0;1,0>:f    r15.0<0;1,0>:f   {F@1}
(W)     mov (1|M0)               r14.7<1>:f    r9.0<0;1,0>:f                    {Compacted,$8.dst}
(W)     mov (2|M0)               r14.0<1>:f    r16.0<1;1,0>:f                   {Compacted,$9.dst}
(W)     mul (1|M0)               r14.6<1>:f    r10.0<0;1,0>:f    r14.7<0;1,0>:f   {F@2}
(W)     add (1|M0)               r14.3<1>:f    r14.4<0;1,0>:f    r14.0<0;1,0>:f   {F@2}
(W)     add (1|M0)               r14.2<1>:f    r14.6<0;1,0>:f    0xBFB88000:f               {F@2}
(W)     add (1|M0)               r35.5<1>:f    r14.3<0;1,0>:f    r14.2<0;1,0>:f   {F@1}
(W)     shr (1|M0)               r2.0<1>:ud    r35.5<0;1,0>:ud   23:w               {F@1}
(W)     and (1|M0)               r3.6<1>:d     r2.0<0;1,0>:d     255:w               {Compacted,I@1}
        add (8|M0)               r95.0<1>:d    r3.6<0;1,0>:d     r100.0<1;1,0>:d  {Compacted,I@1}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r95.0<1;1,0>:ud   0x109:uw              {I@1}
(f1.1)  goto (8|M0)                          L3936                  L3936                
L3816:
(W)     shr (1|M0)               r2.0<1>:ud    r35.5<0;1,0>:ud   29:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
(W)     and (1|M0)               r3.6<1>:d     r2.0<0;1,0>:d     4:w               {Compacted,I@2}
        sync.nop                             null                             {Compacted,$7.src}
(W)     add (1|M0)               r6.0<1>:ud    r3.6<0;1,0>:d     2396:w               {I@1}
(W)     send.ugm (1|M0)          r7       r6      null:0  a0.0        0x22108500           {ExBSO,A@1,$10} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     mul (1|M0)               r5.7<1>:f     r7.0<0;1,0>:f     r7.0<0;1,0>:f    {Compacted,$10.dst}
        sync.nop                             null                             {Compacted,$7.dst}
        mul (8|M0)               r88.0<1>:f    r88.0<1;1,0>:f    r5.7<0;1,0>:f    {Compacted,F@1}
        goto (8|M0)                          L3936                  L6024                
L3936:
        join (8|M0)                          L5608                                
L3952:
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r95.0<1;1,0>:ud   0xC0:uw             
(~f1.0) goto (8|M0)                          L5608                  L6024                
L3984:
(W)     mul (1|M0)               r11.0<1>:f    r17.3<0;1,0>:f    r17.2<0;1,0>:f  
(W)     add (1|M0)               r2.0<1>:f     r33.3<0;1,0>:f    -r14.5<0;1,0>:f 
(W)     mul (1|M0)               r12.0<1>:f    r11.0<0;1,0>:f    r14.7<0;1,0>:f   {Compacted,F@2}
(W)     add (1|M0)               r3.6<1>:f     r17.0<0;1,0>:f    r2.0<0;1,0>:f    {Compacted,F@2}
(W)     mul (1|M0)               r2.0<1>:f     r12.0<0;1,0>:f    4097.0:f               {F@2}
(W)     add (1|M0)               r3.7<1>:f     r14.5<0;1,0>:f    -r14.4<0;1,0>:f 
(W)     add (1|M0)               r2.1<1>:f     r2.0<0;1,0>:f     -r12.0<0;1,0>:f  {Compacted,F@2}
(W)     add (1|M0)               r6.0<1>:f     r14.4<0;1,0>:f    -r14.3<0;1,0>:f  {$7.src}
(W)     add (1|M0)               r12.1<1>:f    r2.0<0;1,0>:f     -r2.1<0;1,0>:f   {F@2}
(W)     add (1|M0)               r5.7<1>:f     r15.0<0;1,0>:f    r3.7<0;1,0>:f   
(W)     add (1|M0)               r7.0<1>:f     r14.0<0;1,0>:f    r6.0<0;1,0>:f    {Compacted,F@3}
(W)     mul (1|M0)               r6.0<1>:f     r33.2<0;1,0>:f    r12.1<0;1,0>:f   {F@3}
(W)     add (1|M0)               r13.0<1>:f    r12.0<0;1,0>:f    -r12.1<0;1,0>:f  {Compacted}
(W)     mul (1|M0)               r3.7<1>:f     r33.1<0;1,0>:f    r12.1<0;1,0>:f  
(W)     add (1|M0)               r7.1<1>:f     r3.6<0;1,0>:f     r5.7<0;1,0>:f    {F@5}
(W)     add (1|M0)               r3.6<1>:f     r6.0<0;1,0>:f     -r14.6<0;1,0>:f  {F@4}
(W)     add (1|M0)               r8.0<1>:f     r7.1<0;1,0>:f     r7.0<0;1,0>:f    {Compacted,F@2}
(W)     add (1|M0)               r5.7<1>:f     r3.7<0;1,0>:f     r3.6<0;1,0>:f    {F@2}
(W)     mul (1|M0)               r7.0<1>:f     r33.2<0;1,0>:f    r13.0<0;1,0>:f   {Compacted}
(W)     mul (1|M0)               r8.1<1>:f     r33.1<0;1,0>:f    r13.0<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r9.0<1>:f     r17.1<0;1,0>:f    r8.0<0;1,0>:f    {Compacted,F@4}
(W)     add (1|M0)               r8.0<1>:f     r7.0<0;1,0>:f     r5.7<0;1,0>:f    {Compacted,F@3}
(W)     add (1|M0)               r10.0<1>:f    r15.1<0;1,0>:f    r9.0<0;1,0>:f    {Compacted,F@2}
(W)     add (1|M0)               r9.1<1>:f     r8.1<0;1,0>:f     r8.0<0;1,0>:f    {Compacted,F@2}
(W)     add (1|M0)               r35.4<1>:f    r14.1<0;1,0>:f    r10.0<0;1,0>:f   {F@2}
(W)     add (1|M0)               r9.5<1>:f     r14.2<0;1,0>:f    r9.1<0;1,0>:f    {F@2}
(W)     add (1|M0)               r9.0<1>:f     r14.3<0;1,0>:f    -r35.5<0;1,0>:f 
(W)     mul (1|M0)               r2.0<1>:f     r9.5<0;1,0>:f     0x3DAB1EA1:f               {F@2}
(W)     add (1|M0)               r9.4<1>:f     r14.2<0;1,0>:f    r9.0<0;1,0>:f    {F@2}
(W)     add (1|M0)               r9.2<1>:f     -r2.0<0;1,0>:f    0x3E246F69:f               {F@2}
(W)     add (1|M0)               r7.0<1>:f     r9.4<0;1,0>:f     r9.1<0;1,0>:f    {F@2}
(W)     mul (1|M0)               r6.0<1>:f     r9.5<0;1,0>:f     r9.2<0;1,0>:f    {F@2}
(W)     add (1|M0)               r7.4<1>:f     r35.4<0;1,0>:f    r7.0<0;1,0>:f    {F@2}
(W)     add (1|M0)               r10.0<1>:f    r6.0<0;1,0>:f     0xBEB1C35D:f               {F@2}
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
(W)     mul (1|M0)               r3.6<1>:f     r9.5<0;1,0>:f     r10.0<0;1,0>:f   {F@1}
(W)     add (1|M0)               r11.0<1>:f    r3.6<0;1,0>:f     8.941205e-04:f               {F@1}
(W)     mul (1|M0)               r7.1<1>:f     r9.5<0;1,0>:f     r11.0<0;1,0>:f   {F@1}
(W)     add (1|M0)               r7.5<1>:f     r35.5<0;1,0>:f    r7.1<0;1,0>:f    {F@1}
(W)     add (1|M0)               r8.1<1>:f     r7.4<0;1,0>:f     r7.5<0;1,0>:f    {F@1}
(W)     add (1|M0)               r5.7<1>:f     r35.5<0;1,0>:f    -r7.5<0;1,0>:f  
(W)     mul (1|M0)               r6.1<1>:f     r8.1<0;1,0>:f     4097.0:f               {F@2}
(W)     add (1|M0)               r2.0<1>:f     r7.5<0;1,0>:f     -r8.1<0;1,0>:f  
(W)     add (1|M0)               r3.6<1>:f     r6.1<0;1,0>:f     -r8.1<0;1,0>:f   {F@2}
(W)     add (1|M0)               r8.0<1>:f     r7.1<0;1,0>:f     r5.7<0;1,0>:f   
(W)     add (1|M0)               r10.0<1>:f    r6.1<0;1,0>:f     -r3.6<0;1,0>:f   {F@2}
(W)     add (1|M0)               r8.2<1>:f     r7.4<0;1,0>:f     r2.0<0;1,0>:f   
        mul (8|M0)               acc0.0<1>:f   r104.0<1;1,0>:f   r10.0<0;1,0>:f   {Compacted,F@2}
(W)     add (1|M0)               r6.0<1>:f     r8.0<0;1,0>:f     r8.2<0;1,0>:f    {Compacted,F@2}
        add (8|M0)               r7.0<1>:f     acc0.0<1;1,0>:f   98304.0:f               {Compacted}
        mul (8|M0)               r2.0<1>:f     r93.0<1;1,0>:f    r6.0<0;1,0>:f    {Compacted,F@2}
        shl (8|M0)               r6.0<1>:d     r7.0<1;1,0>:d     3:w               {Compacted,A@1}
(W)     add (1|M0)               r9.0<1>:f     r8.1<0;1,0>:f     -r10.0<0;1,0>:f  {Compacted}
        and (8|M0)               acc2.0<1>:d   r6.0<1;1,0>:d     1016:w               {Compacted,I@1}
        mul (8|M0)               acc1.0<1>:f   r125.0<1;1,0>:f   r9.0<0;1,0>:f    {Compacted,F@1}
        add (8|M0)               r6.0<1>:d     acc2.0<1;1,0>:d   1344:w              
        mul (8|M0)               acc2.0<1>:f   r104.0<1;1,0>:f   r9.0<0;1,0>:f    {Compacted,A@1}
        send.ugm (8|M0)          r98      r6      null:0  a0.0        0x22201500           {ExBSO,$11} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        mul (8|M0)               acc3.0<1>:f   r125.0<1;1,0>:f   r10.0<0;1,0>:f   {Compacted}
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   acc2.0<1;1,0>:f 
        add (8|M0)               acc2.0<1>:f   r7.0<1;1,0>:f     -98304.0:f               {Compacted}
        add (8|M0)               acc1.0<1>:f   acc3.0<1;1,0>:f   acc1.0<1;1,0>:f 
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -acc2.0<1;1,0>:f
        add (8|M0)               acc1.0<1>:f   r2.0<1;1,0>:f     acc1.0<1;1,0>:f 
        shl (8|M0)               r16.0<1>:d    r7.0<1;1,0>:d     10:w               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        asr (8|M0)               r55.0<1>:d    r16.0<1;1,0>:d    17:w               {Compacted,I@1}
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   5.550411e-02:f              
        add (8|M0)               r8.0<1>:f     acc1.0<1;1,0>:f   2.402265e-01:f              
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   r8.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r8.0<1>:f     acc1.0<1;1,0>:f   6.931472e-01:f              
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r8.0<1;1,0>:f    {Compacted,F@1}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r98.0<1;1,0>:f   {Compacted,$11.dst}
        add (8|M0)               r93.0<1>:f    acc0.0<1;1,0>:f   r99.0<1;1,0>:f   {Compacted}
        add (8|M0)               r111.0<1>:f   r98.0<1;1,0>:f    r93.0<1;1,0>:f   {Compacted,F@1}
        shr (8|M0)               r2.0<1>:ud    r111.0<1;1,0>:ud  23:w               {F@1}
        and (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     255:w               {Compacted,I@1}
        add (8|M0)               r76.0<1>:d    acc0.0<1;1,0>:d   r55.0<1;1,0>:d  
        cmp (8|M0)    (lt)f1.1   null<1>:d     r76.0<1;1,0>:d    255:w               {I@1}
(f1.1)  goto (8|M0)                          L5040                  L5040                
L5016:
        mul (8|M0)               r88.0<1>:f    r88.0<1;1,0>:f    inf:f               {Compacted,$7.dst}
        goto (8|M0)                          L5040                  L6024                
L5040:
        join (8|M0)                          L5608                                
L5056:
        cmp (8|M0)    (gt)f1.0   null<1>:d     r76.0<1;1,0>:d    0:w              
(f1.0)  goto (8|M0)                          L5536                  L5536                
L5088:
        cmp (8|M0)    (gt)f1.1   null<1>:d     r76.0<1;1,0>:d    -10:w              
(f1.1)  goto (8|M0)                          L5296                  L5296                
L5120:
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r76.0<1;1,0>:ud   0xFFFFFFDF:ud             
(f1.0)  goto (8|M0)                          L5184                  L5184                
L5152:
        sync.nop                             null                             {Compacted,$7.dst}
        mul (8|M0)               r88.0<1>:f    r88.0<1;1,0>:f    0.0:f               {Compacted,F@1}
        goto (8|M0)                          L5184                  L6024                
L5184:
        join (8|M0)                          L5296                                
L5200:
        shl (8|M0)               r6.0<1>:d     r55.0<1;1,0>:d    23:w               {Compacted}
        sync.nop                             null                             {Compacted,$7.dst}
        mul (8|M0)               acc0.0<1>:f   r88.0<1;1,0>:f    5.421011e-20:f               {Compacted,F@1}
        add (8|M0)               acc2.0<1>:d   r6.0<1;1,0>:d     1602224128:d               {I@1}
        and (8|M0)               r6.0<1>:d     acc2.0<1;1,0>:d   2139095040:d              
        mul (8|M0)               r7.0<1>:f     r111.0<1;1,0>:f   r6.0<1;1,0>:f    {Compacted,I@1}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r88.0<1>:f    acc0.0<1;1,0>:f   0.0:f               {Compacted}
        goto (8|M0)                          L5296                  L6024                
L5296:
        join (8|M0)                          L5536                                
L5312:
        mul (8|M0)               acc0.0<1>:f   r111.0<1;1,0>:f   4097.0:f              
        shl (8|M0)               r7.0<1>:d     r55.0<1;1,0>:d    23:w               {Compacted,F@3}
        add (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   -r111.0<1;1,0>:f {Compacted}
        add (8|M0)               acc2.0<1>:d   r7.0<1;1,0>:d     1602224128:d               {I@1}
        add (8|M0)               r10.0<1>:f    r98.0<1;1,0>:f    -r111.0<1;1,0>:f {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -acc1.0<1;1,0>:f
        and (8|M0)               r7.0<1>:d     acc2.0<1;1,0>:d   2139095040:d              
        add (8|M0)               acc1.0<1>:f   r93.0<1;1,0>:f    r10.0<1;1,0>:f   {Compacted,F@2}
        mul (8|M0)               acc2.0<1>:f   acc0.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,I@1}
        add (8|M0)               acc0.0<1>:f   r111.0<1;1,0>:f   -acc0.0<1;1,0>:f
        mul (8|M0)               r9.0<1>:f     r88.0<1;1,0>:f    5.421011e-20:f               {Compacted,$7.dst}
        add (8|M0)               acc0.0<1>:f   acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mul (8|M0)               acc1.0<1>:f   r9.0<1;1,0>:f     acc2.0<1;1,0>:f  {F@2}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
        mul (8|M0)               acc0.0<1>:f   r9.0<1;1,0>:f     acc0.0<1;1,0>:f 
        add (8|M0)               acc0.0<1>:f   acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        add (8|M0)               r88.0<1>:f    acc0.0<1;1,0>:f   0.0:f               {Compacted}
        goto (8|M0)                          L5536                  L6024                
L5536:
        join (8|M0)                          L5608                                
L5552:
        shl (8|M0)               r8.0<1>:d     r76.0<1;1,0>:d    23:w               {Compacted}
        bfn.0xEA (8|M0)          r8.0<1>:ud    r8.0<1;0>:ud      r111.0<1;0>:ud    r32.5<0>:ud      {I@1} // s0|s1&s2
        sync.nop                             null                             {Compacted,$7.dst}
        mul (8|M0)               r88.0<1>:f    r88.0<1;1,0>:f    r8.0<1;1,0>:f    {Compacted,A@1}
        goto (8|M0)                          L5608                  L6024                
L5608:
        join (8|M0)                          L5648                                
L5624:
        mov (8|M0)               r88.0<1>:f    qnan(0x0):f                               {Compacted,$7.dst}
        goto (8|M0)                          L5648                  L6024                
L5648:
        join (8|M0)                          L5904                                
L5664:
(W)     mov (1|M0)               f1.0<1>:uw    r35.5<0;1,0>:uw                 
(f1.0)  goto (8|M0)                          L5864                  L5864                
L5696:
        and (8|M0)               acc0.0<1>:d   r71.0<1;1,0>:d    r32.7<0;1,0>:d  
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   2:w               {$7.src}
(W)     mov (1|M0)               f1.1<1>:uw    r35.6<0;1,0>:uw                 
        or (8|M0)                r6.0<1>:d     r6.0<1;1,0>:d     2408:w               {I@2}
        mul (8|M0)               r2.0<1>:f     r32.6<0;1,0>:f    r93.0<1;1,0>:f   {Compacted}
        sync.nop                             null                             {Compacted,I@1}
        send.ugm (8|M0)          r7       r6      null:0  a0.0        0x22100500           {ExBSO,$12} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(f1.1)  mov (8|M0)               r2.0<1>:f     inf:f                              
        sync.allwr                           ($7,$12)                
        mul (8|M0)               r88.0<1>:f    r2.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,F@1}
        goto (8|M0)                          L5864                  L6024                
L5864:
        join (8|M0)                          L5904                                
L5880:
        mov (8|M0)               r88.0<1>:f    0.0:f                               {Compacted,$7.dst}
        goto (8|M0)                          L5904                  L6024                
L5904:
        join (8|M0)                          L5992                                
L5920:
        shl (8|M0)               r2.0<1>:d     r71.0<1;1,0>:d    2:w               {Compacted,F@2}
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        or (8|M0)                r2.0<1>:d     r2.0<1;1,0>:d     2408:w               {I@2}
        send.ugm (8|M0)          r88      r2      null:0  a0.0        0x22100500           {ExBSO,A@1,$7} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        goto (8|M0)                          L5992                  L6024                
L5992:
        join (8|M0)                          L6024                                
L6008:
        mov (8|M0)               r88.0<1>:f    0x3F7FFFFF:f                               {$7.dst}
L6024:
        join (8|M0)                          L6040                                
L6040:
        sync.nop                             null                             {Compacted,$7.dst}
        and (8|M0)    (eq)f1.0   r2.0<1>:d     r88.0<1;1,0>:d    2139095040:d               {F@1}
(W)     mov (1|M0)               r3.6<1>:ud    0x4F800000:ud                             
(W)     mov (1|M0)               r5.14<1>:uw   0x1:uw                             
(W)     mov (1|M0)               r32.2<1>:ud   0x3F000000:ud                             
        cmp (8|M0)    (ge)f1.1   null<1>:ud    r2.0<1;1,0>:ud    0x64000000:ud              {I@4}
(f1.0)  sel (8|M0)               r6.0<1>:f     r3.6<0;1,0>:f     1.0:f               {I@4}
        and (8|M0)    (eq)f1.0   null<1>:d     r88.0<1;1,0>:d    8388607:d               {F@1}
(W)     mov (1|M0)               r32.1<1>:ud   0x3D2AAAAB:ud                             
(f1.1)  mov (8|M0)               r6.0<1>:ud    0x2F800000:ud                             
        cmp (8|M0)    (eq)f1.1   null<1>:d     r2.0<1;1,0>:d     0:w              
(f1.0)  sel (8|M0)               r9.0<1>:uw    r5.14<0;1,0>:uw   0x0:uw              {I@7}
        mul (8|M0)               r7.0<1>:f     r88.0<1;1,0>:f    r6.0<1;1,0>:f    {Compacted,I@3}
(W)     mov (1|M0)               r32.0<1>:ud   0xBAB60B60:ud                             
(f1.1)  sel (8|M0)               r8.0<1>:uw    r5.14<0;1,0>:uw   0x0:uw             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r7.0<1>:f     r7.0<1;1,0>:f                    {$13}
        or (8|M0)     (ne)f1.1   null<1>:uw    r8.0<1;1,0>:uw    r9.0<1;1,0>:uw   {I@1}
(W)     shl (1|M0) r8.0<1>:ud r58.1<0;1,0>:ud 8:w {A@1}
(W)     send.ugm (1|M0) r1 r8 null:0 a0.2 0x2210C500 {ExBSO,A@1,$15}
        sync.nop null {$15.dst}
        mul (8|M0) acc0.0<1>:f r7.0<1;1,0>:f r1.0<1;1,0>:f {$13.dst}
(W)     mov (1|M0)               r31.7<1>:ud   0x37D00AE2:ud                             
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r6.0<1;1,0>:f    {Compacted}
(W)     not (1|M0)               f1.1<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
(W)     mov (1|M0)               r31.6<1>:ud   0xB492923A:ud                             
(W)     mov (1|M0)               r31.5<1>:ud   0xAD47D74E:ud                             
(W)     mov (1|M0)               r31.4<1>:ud   0x310F74F6:ud                             
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     r1.0<1;1,0>:f     r88.0<1;1,0>:f  {I@4}
(W)     mov (1|M0)               r31.3<1>:ud   0x3E2AAAAB:ud                             
(W)     mov (1|M0)               r31.2<1>:f    8.333332e-03:f                              
(W)     mov (1|M0)               r31.1<1>:f    0xB95009D4:f                              
(~f1.1) sel (8|M0)               r115.0<1>:f   acc0.0<1;1,0>:f   1.0:f              
(W)     mov (1|M0)               r31.0<1>:f    2.725e-06:f                              
        cmp (8|M0)    (gt)f1.1   null<1>:f     (abs)r115.0<1;1,0>:f  10000.0:f           {F@2}
(W)     mov (1|M0)               r30.7<1>:f    1.589691e-10:f                              
(W)     mov (1|M0)               r30.6<1>:f    -2.505076e-08:f                              
(W)     mov (1|M0)               r30.5<1>:f    0x3FC90FDA:f                              
(W)     mov (1|M0)               r30.4<1>:f    0x33A22168:f                              
(W)     mov (1|M0)               r30.3<1>:d    31:w                              
(W)     mov (1|M0)               r30.2<1>:d    8388608:d                              
(W)     mov (1|M0)               r30.1<1>:f    -1.666666e-01:f                              
(W)     mov (1|M0)               r30.0<1>:f    0x3C08876A:f                              
(W)     mov (1|M0)               r29.7<1>:f    0x362EDEF8:f                              
(W)     mov (1|M0)               r29.6<1>:f    0xB94FB7FF:f                              
(W)     mov (1|M0)               r29.5<1>:f    -5.126688e-12:f                              
(W)     mov (1|M0)               r29.4<1>:f    0xB4222000:f                              
(W)     mov (1|M0)               r29.3<1>:f    -9.675026e-04:f                              
(W)     mov (1|M0)               r29.2<1>:f    -3.140625e+00:f                              
(W)     mov (1|M0)               r29.1<1>:f    0x3EA2F983:f                              
(W)     mov (1|M0)               r29.0<1>:f    0x4B400000:f                               {Compacted}
        mov (8|M0)               r39.0<1>:f    (abs)r115.0<1;1,0>:f             {Compacted}
(f1.1)  goto (8|M0)                          L7152                  L7152                
L6776:
        add (8|M0)               acc0.0<1>:f   r115.0<1;1,0>:f   0x3FC90FDB:f              
        mad (8|M0)               r12.0<1>:f    r29.0<0;0>:f      (abs)r115.0<1;0>:f  r29.1<0>:f     {F@3}
        mad (8|M0)               r8.0<1>:f     r29.0<0;0>:f      acc0.0<1;0>:f     r29.1<0>:f       {Compacted}
        shl (8|M0)               r10.0<1>:d    r12.0<1;1,0>:d    31:w               {Compacted,F@2}
        shl (8|M0)               r6.0<1>:d     r8.0<1;1,0>:d     31:w               {Compacted,F@1}
        add (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     0xCB400000:f               {Compacted}
        add (8|M0)               acc1.0<1>:f   r12.0<1;1,0>:f    0xCB400000:f               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -0.5:f               {Compacted}
        mad (8|M0)               acc2.0<1>:f   (abs)r115.0<1;0>:f  acc1.0<1;0>:f   r29.2<0>:f      
        mad (8|M0)               acc3.0<1>:f   r115.0<1;0>:f     acc0.0<1;0>:f     r29.2<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     acc0.0<1;0>:f     r29.3<0>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     acc0.0<1;0>:f     r29.4<0>:f      
        mad (8|M0)               r7.0<1>:f     acc3.0<1;0>:f     acc0.0<1;0>:f     r29.5<0>:f      
        mad (8|M0)               acc0.0<1>:f   acc2.0<1;0>:f     acc1.0<1;0>:f     r29.3<0>:f      
        mul (8|M0)               r9.0<1>:f     r7.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,F@2}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r29.4<0>:f      
        xor (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     r7.0<1;1,0>:d    {Compacted,I@1}
        mad (8|M0)               acc2.0<1>:f   r29.6<0;0>:f      r9.0<1;0>:f       r29.7<0>:f       {F@2}
        mad (8|M0)               r7.0<1>:f     acc0.0<1;0>:f     acc1.0<1;0>:f     r29.5<0>:f       {I@1}
        mad (8|M0)               acc0.0<1>:f   r30.0<0;0>:f      acc2.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               r13.0<1>:f    r7.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,F@2}
        mad (8|M0)               acc0.0<1>:f   r30.1<0;0>:f      acc0.0<1;0>:f     r9.0<1>:f        {Compacted}
        mad (8|M0)               acc1.0<1>:f   r29.6<0;0>:f      r13.0<1;0>:f      r29.7<0>:f       {F@2}
        mul (8|M0)               acc0.0<1>:f   r9.0<1;1,0>:f     acc0.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   r30.0<0;0>:f      acc1.0<1;0>:f     r13.0<1>:f       {Compacted}
        mad (8|M0)               r61.0<1>:f    r6.0<1;0>:f       acc0.0<1;0>:f     r6.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r30.1<0;0>:f      acc1.0<1;0>:f     r13.0<1>:f       {Compacted}
        xor (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    r7.0<1;1,0>:d    {Compacted}
        mul (8|M0)               acc0.0<1>:f   r13.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (8|M0)               r8.0<1>:f     r10.0<1;0>:f      acc0.0<1;0>:f     r10.0<1>:f       {Compacted,I@1}
        bfn.0x78 (8|M0)          r60.0<1>:ud   r115.0<1;0>:ud    r32.4<0;0>:ud     r8.0<1>:ud       {F@1} // (~s0|~s1)^~s2
        goto (8|M0)                          L7152                  L10216                
L7152:
        join (8|M0)                          L10216                                
L7168:
        bfn.0xF8 (8|M0)          r2.0<1>:ud    r39.0<1;0>:ud     r32.3<0;0>:ud     r30.2<0>:ud      // s0&s1|s2
        shr (8|M0)               r8.0<1>:ud    r39.0<1;1,0>:ud   23:w              
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x63AB:uw              {I@2}
        mach (8|M0)              r6.0<1>:d     r2.0<1;1,0>:d     -28220501:d              
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x63AB:uw             
        mach (8|M0)              r7.0<1>:d     r2.0<1;1,0>:ud    0xFE5163AB:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x9041:uw             
        mach (8|M0)              r9.0<1>:d     r2.0<1;1,0>:d     1011060801:d              
(W)     mov (1|M0)               r3.12<1>:hf   -qnan(0x1E0):hf                             
        addc (8|M0)              r10.0<1>:ud   r9.0<1;1,0>:ud    r7.0<1;1,0>:ud   {AccWrEn,Compacted,I@1}
        mov (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x9041:uw             
        mach (8|M0)              r12.0<1>:d    r2.0<1;1,0>:ud    0x3C439041:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x9599:uw             
        add (8|M0)               r13.0<1>:d    r12.0<1;1,0>:d    r11.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r14.0<1>:d    r2.0<1;1,0>:d     -614296167:d              
        addc (8|M0)              r15.0<1>:ud   r13.0<1;1,0>:ud   r14.0<1;1,0>:ud  {AccWrEn,Compacted,I@1}
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x9599:uw             
        mach (8|M0)              r17.0<1>:d    r2.0<1;1,0>:ud    0xDB629599:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0xDDC0:uw             
        add (8|M0)               r18.0<1>:d    r17.0<1;1,0>:d    r16.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r7.0<1>:d     r2.0<1;1,0>:d     -181084736:d              
        add (8|M0)               r16.0<1>:d    -r8.0<1;1,0>:d    24:w               {Compacted}
        addc (8|M0)              r19.0<1>:ud   r18.0<1;1,0>:ud   r7.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        and (8|M0)               r16.0<1>:d    r16.0<1;1,0>:d    31:w               {Compacted,I@2}
        mov (8|M0)               r20.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0xDDC0:uw             
        mach (8|M0)              r9.0<1>:d     r2.0<1;1,0>:ud    0xF534DDC0:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x57D1:uw             
        add (8|M0)               r12.0<1>:d    r9.0<1;1,0>:d     r20.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r13.0<1>:d    r2.0<1;1,0>:d     -64530479:d              
        addc (8|M0)              r21.0<1>:ud   r12.0<1;1,0>:ud   r13.0<1;1,0>:ud  {AccWrEn,Compacted,I@1}
        mov (8|M0)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x57D1:uw             
        mach (8|M0)              r14.0<1>:d    r2.0<1;1,0>:ud    0xFC2757D1:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x1529:uw             
        add (8|M0)               r17.0<1>:d    r14.0<1;1,0>:d    r22.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r7.0<1>:d     r2.0<1;1,0>:d     1313084713:d              
        addc (8|M0)              r23.0<1>:ud   r17.0<1;1,0>:ud   r7.0<1;1,0>:ud   {AccWrEn,Compacted,I@1}
        add (8|M0)               r17.0<1>:d    r8.0<1;1,0>:d     -120:w               {Compacted}
        mov (8|M0)               r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x1529:uw             
        mach (8|M0)              r9.0<1>:d     r2.0<1;1,0>:ud    0x4E441529:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x836E:uw             
        add (8|M0)               r18.0<1>:d    r9.0<1;1,0>:d     r24.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r12.0<1>:d    r2.0<1;1,0>:d     -1560706194:d              
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r17.0<1;1,0>:ud   0x1F:uw             
        addc (8|M0)              r25.0<1>:ud   r18.0<1;1,0>:ud   r12.0<1;1,0>:ud  {AccWrEn,Compacted,I@2}
        and (8|M0)               r20.0<1>:d    r17.0<1;1,0>:d    31:w               {Compacted}
        mov (8|M0)               r26.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x836E:uw             
        mach (8|M0)              r13.0<1>:d    r2.0<1;1,0>:ud    0xA2F9836E:ud              {AccWrEn}
(f1.0)  sel (8|M0)               acc2.0<1>:d   r3.12<0;1,0>:w    0:w               {F@1}
        add (8|M0)               r14.0<1>:d    r13.0<1;1,0>:d    r26.0<1;1,0>:d   {Compacted,I@2}
        add3 (8|M0)              r13.0<1>:d    acc2.0<1;0>:d     r8.0<1;0>:d       -120:w              
(f1.0)  sel (8|M0)               r27.0<1>:d    r19.0<1;1,0>:d    r21.0<1;1,0>:d  
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r13.0<1;1,0>:ud   0x1F:uw              {I@2}
(f1.0)  sel (8|M0)               r28.0<1>:d    r15.0<1;1,0>:d    r19.0<1;1,0>:d  
(f1.0)  sel (8|M0)               r18.0<1>:d    r6.0<1;1,0>:d     r10.0<1;1,0>:d  
(f1.0)  sel (8|M0)               r7.0<1>:d     r23.0<1;1,0>:d    r25.0<1;1,0>:d  
(f1.1)  sel (8|M0)               r19.0<1>:d    r3.12<0;1,0>:w    0:w              
(f1.0)  sel (8|M0)               r9.0<1>:d     r21.0<1;1,0>:d    r23.0<1;1,0>:d  
        add3 (8|M0)              r6.0<1>:d     r19.0<1;0>:d      acc2.0<1;0>:d     r17.0<1>:d       {I@2}
(f1.0)  sel (8|M0)               acc2.0<1>:d   r10.0<1;1,0>:d    r15.0<1;1,0>:d  
(f1.0)  mov (8|M0)               r14.0<1>:f    r25.0<1;1,0>:f                  
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r6.0<1;1,0>:ud    0x1F:uw              {A@1}
(f1.1)  mov (8|M0)               r14.0<1>:f    r7.0<1;1,0>:f                   
(f1.1)  mov (8|M0)               r7.0<1>:f     r9.0<1;1,0>:f                   
(f1.1)  mov (8|M0)               r9.0<1>:f     r27.0<1;1,0>:f                  
(f1.0)  sel (8|M0)               r10.0<1>:d    r3.12<0;1,0>:w    0:w              
(f1.1)  mov (8|M0)               r27.0<1>:f    r28.0<1;1,0>:f                  
(f1.1)  mov (8|M0)               r28.0<1>:d    acc2.0<1;1,0>:d                  {F@1}
        add3 (8|M0)              r10.0<1>:d    r10.0<1;0>:d      r19.0<1;0>:d      r13.0<1>:d       {I@2}
(~f1.1) mov (8|M0)               r18.0<1>:d    acc2.0<1;1,0>:d                 
(f1.0)  mov (8|M0)               r14.0<1>:f    r7.0<1;1,0>:f                   
(~f1.0) mov (8|M0)               r18.0<1>:f    r28.0<1;1,0>:f                   {A@1}
(f1.0)  mov (8|M0)               r7.0<1>:f     r9.0<1;1,0>:f                   
(f1.0)  mov (8|M0)               r9.0<1>:f     r27.0<1;1,0>:f                  
(f1.0)  mov (8|M0)               r27.0<1>:f    r28.0<1;1,0>:f                  
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r10.0<1;1,0>:ud   0x1F:uw              {F@1}
(W)     mov (1|M0)               r17.0<1>:f    0.5:f                               {Compacted}
(f1.0)  sel (8|M0)               r11.0<1>:d    r7.0<1;1,0>:d     r14.0<1;1,0>:d  
(f1.0)  sel (8|M0)               r12.0<1>:d    r9.0<1;1,0>:d     r7.0<1;1,0>:d   
(f1.0)  sel (8|M0)               r15.0<1>:d    r3.12<0;1,0>:w    0:w              
(f1.0)  sel (8|M0)               r2.0<1>:d     r27.0<1;1,0>:d    r9.0<1;1,0>:d   
(f1.0)  sel (8|M0)               r6.0<1>:d     r18.0<1;1,0>:d    r27.0<1;1,0>:d  
        shl (8|M0)               r21.0<1>:d    r11.0<1;1,0>:d    r20.0<1;1,0>:d   {Compacted,I@5}
        shr (8|M0)               r22.0<1>:ud   r12.0<1;1,0>:ud   r16.0<1;1,0>:d   {I@5}
        cmp (8|M0)    (eq)f1.0   null<1>:d     r15.0<1;1,0>:d    -r10.0<1;1,0>:d  {I@5}
        or (8|M0)                r21.0<1>:d    r21.0<1;1,0>:d    r22.0<1;1,0>:d   {Compacted,I@2}
        shl (8|M0)               r13.0<1>:d    r12.0<1;1,0>:d    r20.0<1;1,0>:d   {Compacted}
        shr (8|M0)               r14.0<1>:ud   r2.0<1;1,0>:ud    r16.0<1;1,0>:d  
(f1.0)  sel (8|M0)               r7.0<1>:d     r11.0<1;1,0>:d    r21.0<1;1,0>:d   {I@3}
        shr (8|M0)               r16.0<1>:ud   r6.0<1;1,0>:ud    r16.0<1;1,0>:d  
        shr (8|M0)               r8.0<1>:ud    r7.0<1;1,0>:ud    29:w               {I@2}
        or (8|M0)                r13.0<1>:d    r13.0<1;1,0>:d    r14.0<1;1,0>:d   {Compacted}
(f1.0)  mov (8|M0)               r13.0<1>:f    r12.0<1;1,0>:f                   {I@1}
        and (8|M0)               r6.0<1>:d     r8.0<1;1,0>:d     1:w               {Compacted}
        shl (8|M0)               r9.0<1>:d     r7.0<1;1,0>:d     2:w               {Compacted}
        shr (8|M0)               acc2.0<1>:ud  r13.0<1;1,0>:ud   30:w               {F@1}
        mov (8|M0)               r24.0<1>:d    -r6.0<1;1,0>:d                   {I@3}
        shl (8|M0)               r20.0<1>:d    r2.0<1;1,0>:d     r20.0<1;1,0>:d   {Compacted}
        bfn.0x1E (8|M0)          r14.0<1>:ud   r9.0<1;0>:ud      acc2.0<1;0>:ud    r24.0<1>:ud      {I@2} // (s0|s1)^s2
        or (8|M0)                r20.0<1>:d    r20.0<1;1,0>:d    r16.0<1;1,0>:d   {Compacted,I@2}
(f1.0)  mov (8|M0)               r20.0<1>:f    r2.0<1;1,0>:f                    {I@1}
        lzd (8|M0)               r2.0<1>:ud    r14.0<1;1,0>:ud                  {F@1}
        shl (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    2:w               {Compacted}
        shr (8|M0)               acc2.0<1>:ud  r20.0<1;1,0>:ud   30:w              
        add (8|M0)               r12.0<1>:d    r2.0<1;1,0>:d     1:w               {Compacted,I@3}
        shl (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    2:w               {Compacted}
        bfn.0x78 (8|M0)          r15.0<1>:ud   r2.0<1;0>:ud      r30.3<0;0>:ud     r30.3<0>:ud      // (~s0|~s1)^~s2
        bfn.0x1E (8|M0)          r11.0<1>:ud   r13.0<1;0>:ud     acc2.0<1;0>:ud    r24.0<1>:ud      {I@5} // (s0|s1)^s2
        and (8|M0)               acc2.0<1>:d   r12.0<1;1,0>:d    31:w               {Compacted,I@4}
        xor (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    r24.0<1;1,0>:d   {Compacted,I@4}
        shr (8|M0)               r16.0<1>:ud   r11.0<1;1,0>:ud   r15.0<1;1,0>:d   {I@3}
        shl (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    acc2.0<1;1,0>:d 
        shl (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    acc2.0<1;1,0>:d 
        shr (8|M0)               r20.0<1>:ud   r20.0<1;1,0>:ud   r15.0<1;1,0>:d   {I@4}
        shl (8|M0)               r10.0<1>:d    r8.0<1;1,0>:d     31:w               {Compacted}
        or (8|M0)                r14.0<1>:d    r14.0<1;1,0>:d    r16.0<1;1,0>:d   {Compacted,I@4}
        or (8|M0)                r8.0<1>:d     r11.0<1;1,0>:d    r20.0<1;1,0>:d   {Compacted,I@3}
        shr (8|M0)               r13.0<1>:ud   r14.0<1;1,0>:ud   9:w               {I@2}
        shl (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    23:w               {Compacted}
        shr (8|M0)               r18.0<1>:ud   r8.0<1;1,0>:ud    9:w               {I@3}
        shl (8|M0)               r9.0<1>:d     r2.0<1;1,0>:d     23:w               {Compacted}
        or (8|M0)                r14.0<1>:d    r14.0<1;1,0>:d    r18.0<1;1,0>:d   {Compacted,I@2}
        add (8|M0)               acc2.0<1>:d   r13.0<1;1,0>:d    -r9.0<1;1,0>:d   {I@2}
        lzd (8|M0)               r16.0<1>:ud   r14.0<1;1,0>:ud                  {I@2}
        add3 (8|M0)              r21.0<1>:d    acc2.0<1;0>:d     r10.0<1;0>:d      r17.0<0>:d      
        add (8|M0)               acc2.0<1>:d   r16.0<1;1,0>:d    1:w               {Compacted,I@2}
        bfn.0x78 (8|M0)          r11.0<1>:ud   r16.0<1;0>:ud     r30.3<0;0>:ud     r30.3<0>:ud      // (~s0|~s1)^~s2
        and (8|M0)               acc2.0<1>:d   acc2.0<1;1,0>:d   31:w              
        shr (8|M0)               r11.0<1>:ud   r8.0<1;1,0>:ud    r11.0<1;1,0>:d   {I@2}
        shl (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    acc2.0<1;1,0>:d 
        add3 (8|M0)              r19.0<1>:d    r2.0<1;0>:d       r16.0<1;0>:d      1:w              
        or (8|M0)                r14.0<1>:d    r14.0<1;1,0>:d    r11.0<1;1,0>:d   {Compacted,I@2}
(W)     mov (1|M0)               r9.0<1>:f     -4.056482e+31:f                               {Compacted}
        mul (8|M0)               acc2.0<1>:f   r21.0<1;1,0>:f    0x3FC90FDA:f              
        shl (8|M0)               r19.0<1>:d    r19.0<1;1,0>:d    23:w               {Compacted,I@2}
        shr (8|M0)               r14.0<1>:ud   r14.0<1;1,0>:ud   9:w               {I@2}
(W)     mov (1|M0)               r13.0<1>:f    1.0:f                               {Compacted}
        mad (8|M0)               acc3.0<1>:f   -acc2.0<1;0>:f    r21.0<1;0>:f      r30.5<0>:f      
        add3 (8|M0)              r14.0<1>:d    r14.0<1;0>:d      -r19.0<1;0>:d     r9.0<0>:d        {A@1}
        shr (8|M0)               r2.0<1>:ud    r7.0<1;1,0>:ud    30:w              
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r21.0<1;0>:f      r30.4<0>:f       {Compacted}
        add3 (8|M0)              r17.0<1>:d    r14.0<1;0>:d      r10.0<1;0>:d      r13.0<0>:d       {A@2}
        add (8|M0)               r117.0<1>:d   r6.0<1;1,0>:d     r2.0<1;1,0>:d    {Compacted,I@2}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r17.0<1;0>:f      r30.5<0>:f       {Compacted,I@2}
        and (8|M0)    (eq)f1.0   null<1>:d     r117.0<1;1,0>:d   1:w               {I@1}
        add (8|M0)               r104.0<1>:f   acc2.0<1;1,0>:f   acc3.0<1;1,0>:f 
        add (8|M0)               acc2.0<1>:f   r104.0<1;1,0>:f   -acc2.0<1;1,0>:f {F@1}
        mul (8|M0)               r23.0<1>:f    r104.0<1;1,0>:f   r104.0<1;1,0>:f  {Compacted}
(W)     mov (1|M0)               r3.12<1>:uw   f1.0<0;1,0>:uw                   {Compacted}
        add (8|M0)               r72.0<1>:f    acc3.0<1;1,0>:f   -acc2.0<1;1,0>:f
(f1.0)  goto (8|M0)                          L9392                  L9392                
L9248:
        mad (8|M0)               acc0.0<1>:f   r30.6<0;0>:f      r23.0<1;0>:f      r30.7<0>:f       {F@2}
        mul (8|M0)               acc1.0<1>:f   r104.0<1;1,0>:f   r23.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   r31.0<0;0>:f      acc0.0<1;0>:f     r23.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r31.1<0;0>:f      acc0.0<1;0>:f     r23.0<1>:f       {Compacted}
        mad (8|M0)               r16.0<1>:f    r31.2<0;0>:f      acc0.0<1;0>:f     r23.0<1>:f       {Compacted}
        mul (8|M0)               acc0.0<1>:f   r16.0<1;1,0>:f    -acc1.0<1;1,0>:f {F@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r72.0<1;0>:f      r32.2<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   -r72.0<1;0>:f     acc0.0<1;0>:f     r23.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r31.3<0>:f      
        add (8|M0)               acc0.0<1>:f   r104.0<1;1,0>:f   -acc0.0<1;1,0>:f
        mov (8|M0)               r100.0<1>:f   -acc0.0<1;1,0>:f                 {Compacted}
        goto (8|M0)                          L9392                  L9648                
L9392:
        join (8|M0)                          L9648                                
L9408:
        mad (8|M0)               acc0.0<1>:f   r31.4<0;0>:f      r23.0<1;0>:f      r31.5<0>:f      
        mov (8|M0)               r6.0<1>:f     (abs)r104.0<1;1,0>:f             {Compacted}
        mad (8|M0)               acc0.0<1>:f   r31.6<0;0>:f      acc0.0<1;0>:f     r23.0<1>:f       {Compacted}
        add (8|M0)               r10.0<1>:d    r6.0<1;1,0>:d     -1050253722:d               {F@2}
        mad (8|M0)               acc0.0<1>:f   r31.7<0;0>:f      acc0.0<1;0>:f     r23.0<1>:f       {Compacted}
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r6.0<1;1,0>:ud    0x3F480000:ud             
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r10.0<1;1,0>:ud   0xAE6667:ud              {I@2}
        mad (8|M0)               acc0.0<1>:f   r32.0<0;0>:f      acc0.0<1;0>:f     r23.0<1>:f       {Compacted}
        add (8|M0)               r7.0<1>:d     r6.0<1;1,0>:d     -16777216:d              
        mad (8|M0)               acc0.0<1>:f   r32.1<0;0>:f      acc0.0<1;0>:f     r23.0<1>:f       {Compacted}
        mul (8|M0)               acc1.0<1>:f   r72.0<1;1,0>:f    -r104.0<1;1,0>:f {Compacted}
(f1.0)  sel (8|M0)               r17.0<1>:f    r7.0<1;1,0>:f     0.0:f               {I@1}
        mul (8|M0)               acc0.0<1>:f   r23.0<1;1,0>:f    acc0.0<1;1,0>:f 
(f1.1)  mov (8|M0)               r17.0<1>:ud   0x3E900000:ud                              {F@2}
        mad (8|M0)               acc0.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r23.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   -r17.0<1;0>:f     r23.0<1;0>:f      r32.2<0>:f       {Compacted,I@1}
        add (8|M0)               acc2.0<1>:f   -r17.0<1;1,0>:f   1.0:f               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -acc1.0<1;1,0>:f
        add (8|M0)               r100.0<1>:f   acc2.0<1;1,0>:f   acc0.0<1;1,0>:f 
L9648:
        join (8|M0)                          L10216                                
L9664:
        shl (8|M0)               r8.0<1>:d     r117.0<1;1,0>:d   30:w               {Compacted}
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r39.0<1;1,0>:ud   0x7F7FFFFF:ud             
(W)     mov (1|M0)               f1.0<1>:uw    r3.12<0;1,0>:uw                 
        bfn.0x78 (8|M0)          r2.0<1>:ud    r8.0<1;0>:ud      r32.4<0;0>:ud     r100.0<1>:ud     {A@1} // (~s0|~s1)^~s2
        and (8|M0)               r44.0<1>:d    r8.0<1;1,0>:d     -2147483648:d              
(~f1.1) sel (8|M0)               r61.0<1>:f    r2.0<1;1,0>:f     qnan(0x0):f               {I@2}
(f1.0)  goto (8|M0)                          L10024                  L10024                
L9768:
        mov (8|M0)               r6.0<1>:f     (abs)r104.0<1;1,0>:f             {Compacted}
        mad (8|M0)               acc0.0<1>:f   r31.4<0;0>:f      r23.0<1;0>:f      r31.5<0>:f      
        add (8|M0)               r10.0<1>:d    r6.0<1;1,0>:d     -1050253722:d               {F@2}
        mad (8|M0)               acc0.0<1>:f   r31.6<0;0>:f      acc0.0<1;0>:f     r23.0<1>:f       {Compacted}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r10.0<1;1,0>:ud   0xAE6667:ud              {I@1}
        add (8|M0)               r7.0<1>:d     r6.0<1;1,0>:d     -16777216:d              
        mad (8|M0)               acc0.0<1>:f   r31.7<0;0>:f      acc0.0<1;0>:f     r23.0<1>:f       {Compacted}
        mul (8|M0)               acc1.0<1>:f   r72.0<1;1,0>:f    -r104.0<1;1,0>:f {Compacted}
        mad (8|M0)               acc0.0<1>:f   r32.0<0;0>:f      acc0.0<1;0>:f     r23.0<1>:f       {Compacted}
(f1.0)  sel (8|M0)               r17.0<1>:f    r7.0<1;1,0>:f     0.0:f               {I@1}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r6.0<1;1,0>:ud    0x3F480000:ud              {F@1}
        mad (8|M0)               acc0.0<1>:f   r32.1<0;0>:f      acc0.0<1;0>:f     r23.0<1>:f       {Compacted}
        mul (8|M0)               acc0.0<1>:f   r23.0<1;1,0>:f    acc0.0<1;1,0>:f 
(f1.0)  mov (8|M0)               r17.0<1>:ud   0x3E900000:ud                             
        mad (8|M0)               acc0.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r23.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   -r17.0<1;0>:f     r23.0<1;0>:f      r32.2<0>:f       {Compacted,I@1}
        add (8|M0)               acc2.0<1>:f   -r17.0<1;1,0>:f   1.0:f               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -acc1.0<1;1,0>:f
        add (8|M0)               r97.0<1>:f    acc2.0<1;1,0>:f   acc0.0<1;1,0>:f 
        goto (8|M0)                          L10024                  L10160                
L10024:
        join (8|M0)                          L10160                                
L10040:
        mad (8|M0)               acc0.0<1>:f   r30.6<0;0>:f      r23.0<1;0>:f      r30.7<0>:f      
        mul (8|M0)               acc1.0<1>:f   r104.0<1;1,0>:f   r23.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   r31.0<0;0>:f      acc0.0<1;0>:f     r23.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r31.1<0;0>:f      acc0.0<1;0>:f     r23.0<1>:f       {Compacted}
        mad (8|M0)               r16.0<1>:f    r31.2<0;0>:f      acc0.0<1;0>:f     r23.0<1>:f       {Compacted}
        mul (8|M0)               acc0.0<1>:f   r16.0<1;1,0>:f    -acc1.0<1;1,0>:f {F@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r72.0<1;0>:f      r32.2<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   -r72.0<1;0>:f     acc0.0<1;0>:f     r23.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r31.3<0>:f      
        add (8|M0)               r97.0<1>:f    r104.0<1;1,0>:f   -acc0.0<1;1,0>:f
L10160:
        join (8|M0)                          L10216                                
L10176:
        xor (8|M0)               r8.0<1>:d     r115.0<1;1,0>:d   r97.0<1;1,0>:d   {Compacted,F@1}
        bfn.0x96 (8|M0)          r2.0<1>:ud    r8.0<1;0>:ud      r44.0<1;0>:ud     r39.0<1>:ud      {I@1} // s0^s1^s2
(~f1.1) sel (8|M0)               r60.0<1>:f    r2.0<1;1,0>:f     qnan(0x0):f               {I@1}
L10216:
        join (8|M0)                          L10232                                
L10232:
        add (8|M0)               r2.0<1>:d     r96.0<1;1,0>:d    2:w               {Compacted,F@1}
        mov (8|M0)               r6.0<1>:f     r2.0<1;1,0>:ud                   {Compacted,I@1}
        mul (8|M0)               r100.0<1>:f   r6.0<1;1,0>:f     0.0078125:f               {Compacted,F@1}
        cmp (8|M0)    (eq)f1.0   null<1>:d     r100.0<1;1,0>:d   987371264:d               {F@1}
(~f1.0) cmp (8|M0)    (eq)f1.0   null<1>:d     r100.0<1;1,0>:d   969974724:d              
(~f1.0) cmp (8|M0)    (eq)f1.0   null<1>:d     r100.0<1;1,0>:d   998371128:d              
(~f1.0) cmp (8|M0)    (eq)f1.0   null<1>:d     r100.0<1;1,0>:d   992228577:d              
(~f1.0) cmp (8|M0)    (eq)f1.0   null<1>:d     r100.0<1;1,0>:d   1030953463:d              
(f1.0)  cmp (8|M0)    (lt)f1.0   null<1>:ud    r34.6<0;1,0>:ud   0x9A1:uw             
(f1.0)  goto (8|M0)                          L15256                  L15256                
L10368:
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r2.0<1>:ud    r34.3<0;1,0>:d    20:w              
(W)     send.ugm (1|M0)          r6       r2      null:0  a0.0        0x2210A500           {ExBSO,A@1,$14} // wr:1+0, rd:1; load.ugm.d32x3t.a32.bss[a0.0]
(W)     mul (1|M0)               r3.6<1>:f     r6.2<0;1,0>:f     r34.2<0;1,0>:f   {$14.dst}
(W)     mul (1|M0)               r7.3<1>:f     r34.0<0;1,0>:f    r6.2<0;1,0>:f   
(W)     add (1|M0)               r5.7<1>:f     r3.6<0;1,0>:f     -1.0:f               {F@2}
(W)     mov (2|M0)               r7.0<1>:ud    r6.0<1;1,0>:ud                  
(W)     add (1|M0)               r7.4<1>:f     r7.3<0;1,0>:f     r5.7<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.3<1>:f     r7.0<0;1,0>:f     r5.7<0;1,0>:f    {I@1}
(W)     mul (1|M0)               r7.5<1>:f     r7.4<0;1,0>:f     0.25:f               {F@2}
(W)     mul (1|M0)               r10.1<1>:f    r7.4<0;1,0>:f     r7.4<0;1,0>:f   
(W)     add (1|M0)               r8.0<1>:f     -r7.5<0;1,0>:f    0x3EAAAAAB:f               {F@2}
(W)     add (1|M0)               r2.1<1>:f     r33.6<0;1,0>:f    r7.1<0;1,0>:f   
(W)     mul (1|M0)               r9.0<1>:f     r7.4<0;1,0>:f     r8.0<0;1,0>:f    {Compacted,F@2}
(W&~f0.1) sel (1|M0)             r3.7<1>:d     r7.3<0;1,0>:d     0:w              
(W)     add (1|M0)               r10.0<1>:f    r9.0<0;1,0>:f     -0.5:f               {Compacted,F@1}
(W&f0.1) sel (1|M0)              r5.7<1>:d     r7.3<0;1,0>:d     0:w              
(W)     mul (1|M0)               r11.0<1>:f    r10.1<0;1,0>:f    r10.0<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r2.0<1>:f     r33.7<0;1,0>:f    r6.3<0;1,0>:f   
(W)     add (1|M0)               r3.6<1>:f     r2.1<0;1,0>:f     r11.0<0;1,0>:f   {F@2}
(W)     add (1|M0)               r35.5<1>:f    r2.0<0;1,0>:f     r3.7<0;1,0>:f    {A@2}
(W)     add (1|M0)               r35.4<1>:f    r3.6<0;1,0>:f     r5.7<0;1,0>:f    {A@1}
        mul (8|M0)               acc0.0<1>:f   r100.0<1;1,0>:f   4097.0:f              
(W)     add (1|M0)               r12.0<1>:f    r35.5<0;1,0>:f    r35.4<0;1,0>:f   {F@2}
        add (8|M0)               acc1.0<1>:f   r100.0<1;1,0>:f   -acc0.0<1;1,0>:f
(W)     mul (1|M0)               r8.0<1>:f     r12.0<0;1,0>:f    4097.0:f               {F@2}
        add (8|M0)               r113.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
(W)     add (1|M0)               r8.1<1>:f     r12.0<0;1,0>:f    r8.0<0;1,0>:f    {Compacted,F@2}
        add (8|M0)               r47.0<1>:f    r100.0<1;1,0>:f   -r113.0<1;1,0>:f {Compacted,F@2}
(W)     add (1|M0)               r5.7<1>:f     r8.1<0;1,0>:f     -r8.0<0;1,0>:f   {F@2}
        mul (8|M0)               r65.0<1>:f    r113.0<1;1,0>:f   r5.7<0;1,0>:f    {Compacted,F@1}
        mov (8|M0)               r2.0<1>:f     (abs)r65.0<1;1,0>:f              {Compacted,F@1}
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r2.0<1;1,0>:ud    0x42819F00:ud              {F@1}
(~f1.1) cmp (8|M0)    (gt)f1.1   null<1>:ud    r100.0<1;1,0>:ud  0x7F7FFFFF:ud             
(~f1.1) cmp (8|M0)    (gt)f1.1   null<1>:d     r34.5<0;1,0>:d    -16777218:d              
(f1.1)  goto (8|M0)                          L11240                  L11240                
L10888:
        mul (8|M0)               acc0.0<1>:f   r65.0<1;1,0>:f    1.442695e+00:f              
(W)     add (1|M0)               r2.0<1>:f     r35.5<0;1,0>:f    -r5.7<0;1,0>:f   {I@4}
        add (8|M0)               r9.0<1>:f     acc0.0<1;1,0>:f   0x4B400000:f               {Compacted}
(W)     add (1|M0)               r3.6<1>:f     r35.4<0;1,0>:f    r2.0<0;1,0>:f    {F@2}
        add (8|M0)               acc0.0<1>:f   r9.0<1;1,0>:f     0xCB400000:f               {Compacted,F@2}
        mul (8|M0)               acc1.0<1>:f   r47.0<1;1,0>:f    r5.7<0;1,0>:f    {Compacted}
        mul (8|M0)               acc2.0<1>:f   r47.0<1;1,0>:f    r3.6<0;1,0>:f    {Compacted,F@3}
        mul (8|M0)               acc3.0<1>:f   acc0.0<1;1,0>:f   0x3F317200:f              
        mul (8|M0)               r8.0<1>:f     r113.0<1;1,0>:f   r3.6<0;1,0>:f    {Compacted}
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   acc2.0<1;1,0>:f 
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   0x35BFBE8E:f              
        add (8|M0)               acc2.0<1>:f   r65.0<1;1,0>:f    -acc3.0<1;1,0>:f
        add (8|M0)               acc1.0<1>:f   r8.0<1;1,0>:f     acc1.0<1;1,0>:f  {F@4}
        add (8|M0)               acc0.0<1>:f   acc2.0<1;1,0>:f   -acc0.0<1;1,0>:f
        shl (8|M0)               r11.0<1>:d    r9.0<1;1,0>:d     23:w               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   0x3C07D9FE:f              
        add (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   0x3D2B8392:f              
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   0x3E2AACAC:f              
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   0x3EFFFF34:f              
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   9.999999e-01:f              
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r8.0<1>:f     acc0.0<1;1,0>:f   1.0:f               {Compacted}
        add (8|M0)               r89.0<1>:d    r11.0<1;1,0>:d    r8.0<1;1,0>:d    {Compacted,A@1}
        goto (8|M0)                          L11240                  L15288                
L11240:
        join (8|M0)                          L15256                                
L11256:
        add (8|M0)               r2.0<1>:d     r100.0<1;1,0>:d   -2139095040:d              
        shr (8|M0)               r108.0<1>:ud  r100.0<1;1,0>:ud  23:w              
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r2.0<1;1,0>:ud    0xC0000000:ud              {I@2}
        and (8|M0)               r27.0<1>:d    r100.0<1;1,0>:d   8388607:d              
(f1.1)  goto (8|M0)                          L11664                  L11664                
L11336:
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r100.0<1;1,0>:ud  0x4B7FFFFF:ud             
(f1.0)  goto (8|M0)                          L11600                  L11600                
L11368:
        add (8|M0)               r2.0<1>:d     r100.0<1;1,0>:d   8388608:d              
        shr (8|M0)               r2.0<1>:ud    r2.0<1;1,0>:ud    23:w               {I@1}
        and (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     31:w               {Compacted,I@1}
        shl (8|M0)               r103.0<1>:d   r100.0<1;1,0>:d   acc0.0<1;1,0>:d 
        and (8|M0)    (eq)f1.1   null<1>:d     r103.0<1;1,0>:d   8388607:d               {I@1}
(~f1.1) goto (8|M0)                          L11536                  L11536                
L11456:
        and (8|M0)    (eq)f1.0   null<1>:d     r103.0<1;1,0>:d   8388608:d              
(W)     mov (1|M0)               r2.0<1>:hf    0x2:hf                             
(f1.0)  sel (8|M0)               r6.0<2>:b     r2.0<0;1,0>:w     1:w               {F@1}
        mov (8|M0)               r9.0<1>:b     r6.0<2;1,0>:b                    {I@1}
        goto (8|M0)                          L11536                  L11712                
L11536:
        join (8|M0)                          L11600                                
L11552:
(W)     mov (1|M0)               r2.0<2>:b     0:w                              
        mov (8|M0)               r9.0<1>:b     r2.0<0;1,0>:b                    {I@1}
        goto (8|M0)                          L11600                  L11712                
L11600:
        join (8|M0)                          L11664                                
L11616:
(W)     mov (1|M0)               r2.0<2>:b     2:w                              
        mov (8|M0)               r9.0<1>:b     r2.0<0;1,0>:b                    {I@1}
        goto (8|M0)                          L11664                  L11712                
L11664:
        join (8|M0)                          L11712                                
L11680:
(W)     mov (1|M0)               r2.0<2>:b     0:w                              
        mov (8|M0)               r9.0<1>:b     r2.0<0;1,0>:b                    {I@1}
L11712:
        join (8|M0)                          L15256                                
L11728:
        bfn.0xF8 (8|M0)          r2.0<1>:ud    r100.0<1;0>:ud    r32.3<0;0>:ud     r108.0<1>:ud     // s0&s1|s2
(W)     mov (1|M0)               r3.12<1>:hf   0x1:hf                             
        cmp (8|M0)    (ne)f1.1   null<1>:d     r2.0<1;1,0>:d     0:w               {I@1}
(f0.0)  sel (8|M0)               r6.0<1>:uw    r3.12<0;1,0>:uw   0x0:uw              {F@1}
(f1.1)  sel (8|M0)               r7.0<1>:uw    r3.12<0;1,0>:uw   0x0:uw             
        and (8|M0)    (ne)f1.0   null<1>:uw    r6.0<1;1,0>:uw    r7.0<1;1,0>:uw   {I@1}
(f1.0)  goto (8|M0)                          L11888                  L11888                
L11840:
        add (8|M0)               r8.0<1>:f     r3.5<0;1,0>:f     r100.0<1;1,0>:f  {Compacted}
        bfn.0xEA (8|M0)          r2.0<1>:ud    r34.1<0;0>:ud     r8.0<1;0>:ud      r32.4<0>:ud      {F@1} // s0|s1&s2
        mul (8|M0)               r89.0<1>:f    r2.0<1;1,0>:f     r2.0<1;1,0>:f    {Compacted,I@1}
        goto (8|M0)                          L11888                  L15288                
L11888:
        join (8|M0)                          L15256                                
L11904:
        cmp (8|M0)    (ne)f1.0   null<1>:d     r108.0<1;1,0>:d   255:w              
(W)     cmp (8|M0)    (ne)f1.1   null<1>:d     r33.5<0;1,0>:d    255:w              
(W)     mov (1|M0)               r2.0<1>:hf    0x1:hf                             
(~f1.0) cmp (8|M0)    (eq)f1.0   null<1>:d     r27.0<1;1,0>:d    0:w              
(W&~f1.1) cmp (8|M0)  (eq)f1.1   null<1>:d     r34.4<0;1,0>:d    0:w              
(f1.0)  sel (8|M0)               r7.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw              {F@1}
(f1.1)  sel (8|M0)               r6.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        and (8|M0)    (ne)f1.1   null<1>:uw    r6.0<1;1,0>:uw    r7.0<1;1,0>:uw   {I@1}
(f1.1)  goto (8|M0)                          L12072                  L12072                
L12048:
        add (8|M0)               r89.0<1>:f    r3.5<0;1,0>:f     r100.0<1;1,0>:f  {Compacted}
        goto (8|M0)                          L12072                  L15288                
L12072:
        join (8|M0)                          L15256                                
L12088:
(W)     mov (1|M0)               f1.0<1>:uw    r35.4<0;1,0>:uw                 
        mov (8|M0)               r90.0<1>:d    r9.0<1;1,0>:ub                  
(f1.0)  goto (8|M0)                          L12240                  L12240                
L12136:
        and (8|M0)               acc0.0<1>:d   r90.0<1;1,0>:d    r32.7<0;1,0>:d   {I@2}
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w              
        or (8|M0)                r2.0<1>:d     r2.0<1;1,0>:d     2408:w               {I@1}
        send.ugm (8|M0)          r6       r2      null:0  a0.0        0x22100500           {ExBSO,A@1,$15} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        mul (8|M0)               r89.0<1>:f    r32.6<0;1,0>:f    r6.0<1;1,0>:f    {Compacted,$15.dst}
        goto (8|M0)                          L12240                  L15288                
L12240:
        join (8|M0)                          L15256                                
L12256:
        cmp (8|M0)    (ne)f1.0   null<1>:d     r108.0<1;1,0>:d   255:w              
(W)     not (1|M0)               f1.0<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
(~f1.0) cmp (8|M0)    (ne)f1.0   null<1>:d     r90.0<1;1,0>:d    0:w              
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:f     r3.5<0;1,0>:f     -1.0:f               {A@1}
(f1.0)  goto (8|M0)                          L15168                  L15168                
L12328:
        cmp (8|M0)    (ne)f1.1   null<1>:d     r108.0<1;1,0>:d   255:w              
(f1.1)  cmp (8|M0)    (ne)f1.1   null<1>:d     r33.5<0;1,0>:d    255:w              
(~f1.1) goto (8|M0)                          L14912                  L14912                
L12376:
        or (8|M0)     (eq)f1.1   null<1>:d     r90.0<1;1,0>:d    r35.0<0;1,0>:d  
(f1.1)  goto (8|M0)                          L14872                  L14872                
L12408:
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r2.0<1>:ud    r34.7<0;1,0>:d    924:w              
(W)     send.ugm (1|M0)          r6       r2      null:0  a0.0        0x22108500           {ExBSO,A@1,$0} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     mov (1|M0)               r17.3<1>:f    r6.0<0;1,0>:f                    {Compacted,$0.dst}
(W)     add (1|M0)               r6.0<1>:ud    r35.1<0;1,0>:d    960:w               {F@1}
(W)     mul (1|M0)               r3.6<1>:f     r17.3<0;1,0>:f    r33.4<0;1,0>:f  
        sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          r12      r6      null:0  a0.0        0x22109500           {ExBSO,$1} // wr:1+0, rd:1; load.ugm.d32x2t.a32.bss[a0.0]
(W)     and (1|M0)               r3.7<1>:d     r3.6<0;1,0>:d     1966080:d               {F@1}
        and (8|M0)               acc0.0<1>:d   r90.0<1;1,0>:d    r32.7<0;1,0>:d  
(W)     add (1|M0)               r5.7<1>:d     r3.7<0;1,0>:d     131072:d               {I@2}
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   2:w               {$1.src}
(W)     shr (1|M0)               r7.0<1>:ud    r5.7<0;1,0>:ud    18:w               {I@2}
        or (8|M0)                r6.0<1>:d     r6.0<1;1,0>:d     2408:w               {I@2}
(W)     shl (1|M0)               r7.1<1>:d     r7.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r2.1<1>:d     r7.0<0;1,0>:d     3:w               {Compacted}
(W)     add (1|M0)               r8.0<1>:ud    r7.1<0;1,0>:d     1032:w               {I@2}
(W)     add (1|M0)               r13.0<1>:ud   r2.1<0;1,0>:d     1068:w               {I@2}
(W)     send.ugm (1|M0)          r9       r8      null:0  a0.0        0x22108500           {ExBSO,A@2,$2} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$2.src}
(W)     send.ugm (1|M0)          r8       r13     null:0  a0.0        0x22109500           {ExBSO,A@1,$3} // wr:1+0, rd:1; load.ugm.d32x2t.a32.bss[a0.0]
        send.ugm (8|M0)          r89      r6      null:0  a0.0        0x22100500           {ExBSO,$4} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (2|M0)               r17.0<1>:f    r12.0<1;1,0>:f                   {Compacted,$1.dst}
(W)     add (1|M0)               r14.5<1>:f    r17.0<0;1,0>:f    r33.3<0;1,0>:f   {F@1}
(W)     mov (1|M0)               r17.2<1>:f    r9.0<0;1,0>:f                    {Compacted,$2.dst}
(W)     mul (1|M0)               r10.0<1>:f    r3.6<0;1,0>:f     r17.2<0;1,0>:f   {F@1}
(W)     and (1|M0)               r10.1<1>:d    r10.0<0;1,0>:d    507904:d               {F@1}
(W)     add (1|M0)               r11.0<1>:d    r10.1<0;1,0>:d    16384:w               {I@1}
(W)     shr (1|M0)               r2.0<1>:ud    r11.0<0;1,0>:ud   15:w               {I@1}
(W)     shl (1|M0)               r2.2<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     shl (1|M0)               r5.7<1>:d     r2.0<0;1,0>:d     3:w               {Compacted}
(W)     add (1|M0)               r14.0<1>:ud   r2.2<0;1,0>:d     1140:w               {I@2}
(W)     add (1|M0)               r15.0<1>:ud   r5.7<0;1,0>:d     1208:w               {I@2}
(W)     send.ugm (1|M0)          r9       r14     null:0  a0.0        0x22108500           {ExBSO,A@2,$5} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r16      r15     null:0  a0.0        0x22109500           {ExBSO,A@1,$6} // wr:1+0, rd:1; load.ugm.d32x2t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$6.src}
(W)     mov (2|M0)               r15.0<1>:f    r8.0<1;1,0>:f                    {Compacted,$3.dst}
        sync.nop                             null                             {Compacted,$5.src}
(W)     add (1|M0)               r14.4<1>:f    r14.5<0;1,0>:f    r15.0<0;1,0>:f   {F@1}
(W)     mov (1|M0)               r14.7<1>:f    r9.0<0;1,0>:f                    {Compacted,$5.dst}
(W)     mov (2|M0)               r14.0<1>:f    r16.0<1;1,0>:f                   {Compacted,$6.dst}
(W)     mul (1|M0)               r14.6<1>:f    r10.0<0;1,0>:f    r14.7<0;1,0>:f   {F@2}
(W)     add (1|M0)               r14.3<1>:f    r14.4<0;1,0>:f    r14.0<0;1,0>:f   {F@2}
(W)     add (1|M0)               r14.2<1>:f    r14.6<0;1,0>:f    0xBFB88000:f               {F@2}
(W)     add (1|M0)               r35.5<1>:f    r14.3<0;1,0>:f    r14.2<0;1,0>:f   {F@1}
(W)     shr (1|M0)               r2.0<1>:ud    r35.5<0;1,0>:ud   23:w               {F@1}
(W)     and (1|M0)               r3.6<1>:d     r2.0<0;1,0>:d     255:w               {Compacted,I@1}
        add (8|M0)               r8.0<1>:d     r3.6<0;1,0>:d     r108.0<1;1,0>:d  {Compacted,I@1}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r8.0<1;1,0>:ud    0x109:uw              {I@1}
(f1.0)  goto (8|M0)                          L13200                  L13200                
L13080:
(W)     shr (1|M0)               r2.0<1>:ud    r35.5<0;1,0>:ud   29:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
(W)     and (1|M0)               r3.6<1>:d     r2.0<0;1,0>:d     4:w               {Compacted,I@2}
        sync.nop                             null                             {Compacted,$4.src}
(W)     add (1|M0)               r6.0<1>:ud    r3.6<0;1,0>:d     2396:w               {I@1}
(W)     send.ugm (1|M0)          r7       r6      null:0  a0.0        0x22108500           {ExBSO,A@1,$7} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     mul (1|M0)               r5.7<1>:f     r7.0<0;1,0>:f     r7.0<0;1,0>:f    {Compacted,$7.dst}
        sync.nop                             null                             {Compacted,$4.dst}
        mul (8|M0)               r89.0<1>:f    r89.0<1;1,0>:f    r5.7<0;1,0>:f    {Compacted,F@1}
        goto (8|M0)                          L13200                  L15288                
L13200:
        join (8|M0)                          L14872                                
L13216:
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r8.0<1;1,0>:ud    0xC0:uw             
(~f1.0) goto (8|M0)                          L14872                  L15288                
L13248:
(W)     mul (1|M0)               r11.0<1>:f    r17.3<0;1,0>:f    r17.2<0;1,0>:f  
(W)     add (1|M0)               r2.0<1>:f     r33.3<0;1,0>:f    -r14.5<0;1,0>:f 
(W)     mul (1|M0)               r12.0<1>:f    r11.0<0;1,0>:f    r14.7<0;1,0>:f   {Compacted,F@2}
(W)     add (1|M0)               r3.6<1>:f     r17.0<0;1,0>:f    r2.0<0;1,0>:f    {Compacted,F@2}
(W)     mul (1|M0)               r2.0<1>:f     r12.0<0;1,0>:f    4097.0:f               {F@2}
(W)     add (1|M0)               r3.7<1>:f     r14.5<0;1,0>:f    -r14.4<0;1,0>:f 
(W)     add (1|M0)               r2.1<1>:f     r2.0<0;1,0>:f     -r12.0<0;1,0>:f  {Compacted,F@2}
(W)     add (1|M0)               r6.0<1>:f     r14.4<0;1,0>:f    -r14.3<0;1,0>:f  {$4.src}
(W)     add (1|M0)               r12.1<1>:f    r2.0<0;1,0>:f     -r2.1<0;1,0>:f   {F@2}
(W)     add (1|M0)               r5.7<1>:f     r15.0<0;1,0>:f    r3.7<0;1,0>:f   
(W)     add (1|M0)               r7.0<1>:f     r14.0<0;1,0>:f    r6.0<0;1,0>:f    {Compacted,F@3}
(W)     mul (1|M0)               r6.0<1>:f     r33.2<0;1,0>:f    r12.1<0;1,0>:f   {F@3}
(W)     add (1|M0)               r13.0<1>:f    r12.0<0;1,0>:f    -r12.1<0;1,0>:f  {Compacted}
(W)     mul (1|M0)               r3.7<1>:f     r33.1<0;1,0>:f    r12.1<0;1,0>:f  
(W)     add (1|M0)               r7.1<1>:f     r3.6<0;1,0>:f     r5.7<0;1,0>:f    {F@5}
(W)     add (1|M0)               r3.6<1>:f     r6.0<0;1,0>:f     -r14.6<0;1,0>:f  {F@4}
(W)     add (1|M0)               r8.0<1>:f     r7.1<0;1,0>:f     r7.0<0;1,0>:f    {Compacted,A@2}
(W)     add (1|M0)               r5.7<1>:f     r3.7<0;1,0>:f     r3.6<0;1,0>:f    {F@2}
(W)     mul (1|M0)               r7.0<1>:f     r33.2<0;1,0>:f    r13.0<0;1,0>:f   {Compacted}
(W)     mul (1|M0)               r8.1<1>:f     r33.1<0;1,0>:f    r13.0<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r9.0<1>:f     r17.1<0;1,0>:f    r8.0<0;1,0>:f    {Compacted,F@4}
(W)     add (1|M0)               r8.0<1>:f     r7.0<0;1,0>:f     r5.7<0;1,0>:f    {Compacted,F@3}
(W)     add (1|M0)               r10.0<1>:f    r15.1<0;1,0>:f    r9.0<0;1,0>:f    {Compacted,F@2}
(W)     add (1|M0)               r9.1<1>:f     r8.1<0;1,0>:f     r8.0<0;1,0>:f    {Compacted,F@2}
(W)     add (1|M0)               r35.4<1>:f    r14.1<0;1,0>:f    r10.0<0;1,0>:f   {F@2}
(W)     add (1|M0)               r9.5<1>:f     r14.2<0;1,0>:f    r9.1<0;1,0>:f    {F@2}
(W)     add (1|M0)               r9.0<1>:f     r14.3<0;1,0>:f    -r35.5<0;1,0>:f 
(W)     mul (1|M0)               r2.0<1>:f     r9.5<0;1,0>:f     0x3DAB1EA1:f               {F@2}
(W)     add (1|M0)               r9.4<1>:f     r14.2<0;1,0>:f    r9.0<0;1,0>:f    {F@2}
(W)     add (1|M0)               r9.2<1>:f     -r2.0<0;1,0>:f    0x3E246F69:f               {F@2}
(W)     add (1|M0)               r7.0<1>:f     r9.4<0;1,0>:f     r9.1<0;1,0>:f    {F@2}
(W)     mul (1|M0)               r6.0<1>:f     r9.5<0;1,0>:f     r9.2<0;1,0>:f    {F@2}
(W)     add (1|M0)               r7.4<1>:f     r35.4<0;1,0>:f    r7.0<0;1,0>:f    {F@2}
(W)     add (1|M0)               r10.0<1>:f    r6.0<0;1,0>:f     0xBEB1C35D:f               {F@2}
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
(W)     mul (1|M0)               r3.6<1>:f     r9.5<0;1,0>:f     r10.0<0;1,0>:f   {F@1}
(W)     add (1|M0)               r11.0<1>:f    r3.6<0;1,0>:f     8.941205e-04:f               {F@1}
(W)     mul (1|M0)               r7.1<1>:f     r9.5<0;1,0>:f     r11.0<0;1,0>:f   {F@1}
(W)     add (1|M0)               r7.5<1>:f     r35.5<0;1,0>:f    r7.1<0;1,0>:f    {F@1}
(W)     add (1|M0)               r8.1<1>:f     r7.4<0;1,0>:f     r7.5<0;1,0>:f    {F@1}
(W)     add (1|M0)               r5.7<1>:f     r35.5<0;1,0>:f    -r7.5<0;1,0>:f  
(W)     mul (1|M0)               r6.1<1>:f     r8.1<0;1,0>:f     4097.0:f               {F@2}
(W)     add (1|M0)               r2.0<1>:f     r7.5<0;1,0>:f     -r8.1<0;1,0>:f  
(W)     add (1|M0)               r3.6<1>:f     r6.1<0;1,0>:f     -r8.1<0;1,0>:f   {F@2}
(W)     add (1|M0)               r8.0<1>:f     r7.1<0;1,0>:f     r5.7<0;1,0>:f   
(W)     add (1|M0)               r10.0<1>:f    r6.1<0;1,0>:f     -r3.6<0;1,0>:f   {F@2}
(W)     add (1|M0)               r8.2<1>:f     r7.4<0;1,0>:f     r2.0<0;1,0>:f   
        mul (8|M0)               acc0.0<1>:f   r113.0<1;1,0>:f   r10.0<0;1,0>:f   {Compacted,F@2}
(W)     add (1|M0)               r6.0<1>:f     r8.0<0;1,0>:f     r8.2<0;1,0>:f    {Compacted,F@2}
        add (8|M0)               r7.0<1>:f     acc0.0<1;1,0>:f   98304.0:f               {Compacted}
        mul (8|M0)               r2.0<1>:f     r100.0<1;1,0>:f   r6.0<0;1,0>:f    {Compacted,F@2}
        shl (8|M0)               r6.0<1>:d     r7.0<1;1,0>:d     3:w               {Compacted,A@1}
(W)     add (1|M0)               r9.0<1>:f     r8.1<0;1,0>:f     -r10.0<0;1,0>:f  {Compacted}
        and (8|M0)               acc2.0<1>:d   r6.0<1;1,0>:d     1016:w               {Compacted,I@1}
        mul (8|M0)               acc1.0<1>:f   r47.0<1;1,0>:f    r9.0<0;1,0>:f    {Compacted,F@1}
        add (8|M0)               r6.0<1>:d     acc2.0<1;1,0>:d   1344:w              
        mul (8|M0)               acc2.0<1>:f   r113.0<1;1,0>:f   r9.0<0;1,0>:f    {Compacted,A@1}
        send.ugm (8|M0)          r94      r6      null:0  a0.0        0x22201500           {ExBSO,$8} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        mul (8|M0)               acc3.0<1>:f   r47.0<1;1,0>:f    r10.0<0;1,0>:f   {Compacted}
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   acc2.0<1;1,0>:f 
        add (8|M0)               acc2.0<1>:f   r7.0<1;1,0>:f     -98304.0:f               {Compacted}
        add (8|M0)               acc1.0<1>:f   acc3.0<1;1,0>:f   acc1.0<1;1,0>:f 
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -acc2.0<1;1,0>:f
        add (8|M0)               acc1.0<1>:f   r2.0<1;1,0>:f     acc1.0<1;1,0>:f 
        shl (8|M0)               r16.0<1>:d    r7.0<1;1,0>:d     10:w               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        asr (8|M0)               r63.0<1>:d    r16.0<1;1,0>:d    17:w               {Compacted,I@1}
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   5.550411e-02:f              
        add (8|M0)               r8.0<1>:f     acc1.0<1;1,0>:f   2.402265e-01:f              
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   r8.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r8.0<1>:f     acc1.0<1;1,0>:f   6.931472e-01:f              
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r8.0<1;1,0>:f    {Compacted,F@1}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r94.0<1;1,0>:f   {Compacted,$8.dst}
        add (8|M0)               r109.0<1>:f   acc0.0<1;1,0>:f   r95.0<1;1,0>:f   {Compacted}
        add (8|M0)               r52.0<1>:f    r94.0<1;1,0>:f    r109.0<1;1,0>:f  {Compacted,F@1}
        shr (8|M0)               r2.0<1>:ud    r52.0<1;1,0>:ud   23:w               {F@1}
        and (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     255:w               {Compacted,I@1}
        add (8|M0)               r101.0<1>:d   acc0.0<1;1,0>:d   r63.0<1;1,0>:d  
        cmp (8|M0)    (lt)f1.1   null<1>:d     r101.0<1;1,0>:d   255:w               {I@1}
(f1.1)  goto (8|M0)                          L14304                  L14304                
L14280:
        mul (8|M0)               r89.0<1>:f    r89.0<1;1,0>:f    inf:f               {Compacted,$4.dst}
        goto (8|M0)                          L14304                  L15288                
L14304:
        join (8|M0)                          L14872                                
L14320:
        cmp (8|M0)    (gt)f1.0   null<1>:d     r101.0<1;1,0>:d   0:w              
(f1.0)  goto (8|M0)                          L14800                  L14800                
L14352:
        cmp (8|M0)    (gt)f1.1   null<1>:d     r101.0<1;1,0>:d   -10:w              
(f1.1)  goto (8|M0)                          L14560                  L14560                
L14384:
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r101.0<1;1,0>:ud  0xFFFFFFDF:ud             
(f1.0)  goto (8|M0)                          L14448                  L14448                
L14416:
        sync.nop                             null                             {Compacted,$4.dst}
        mul (8|M0)               r89.0<1>:f    r89.0<1;1,0>:f    0.0:f               {Compacted,F@1}
        goto (8|M0)                          L14448                  L15288                
L14448:
        join (8|M0)                          L14560                                
L14464:
        shl (8|M0)               r6.0<1>:d     r63.0<1;1,0>:d    23:w               {Compacted}
        sync.nop                             null                             {Compacted,$4.dst}
        mul (8|M0)               acc0.0<1>:f   r89.0<1;1,0>:f    5.421011e-20:f               {Compacted,F@1}
        add (8|M0)               acc2.0<1>:d   r6.0<1;1,0>:d     1602224128:d               {I@1}
        and (8|M0)               r6.0<1>:d     acc2.0<1;1,0>:d   2139095040:d              
        mul (8|M0)               r7.0<1>:f     r52.0<1;1,0>:f    r6.0<1;1,0>:f    {Compacted,I@1}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r89.0<1>:f    acc0.0<1;1,0>:f   0.0:f               {Compacted}
        goto (8|M0)                          L14560                  L15288                
L14560:
        join (8|M0)                          L14800                                
L14576:
        mul (8|M0)               acc0.0<1>:f   r52.0<1;1,0>:f    4097.0:f              
        shl (8|M0)               r7.0<1>:d     r63.0<1;1,0>:d    23:w               {Compacted,F@3}
        add (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   -r52.0<1;1,0>:f  {Compacted}
        add (8|M0)               acc2.0<1>:d   r7.0<1;1,0>:d     1602224128:d               {I@1}
        add (8|M0)               r10.0<1>:f    r94.0<1;1,0>:f    -r52.0<1;1,0>:f  {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -acc1.0<1;1,0>:f
        and (8|M0)               r7.0<1>:d     acc2.0<1;1,0>:d   2139095040:d              
        add (8|M0)               acc1.0<1>:f   r109.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted,F@2}
        mul (8|M0)               acc2.0<1>:f   acc0.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,I@1}
        add (8|M0)               acc0.0<1>:f   r52.0<1;1,0>:f    -acc0.0<1;1,0>:f
        mul (8|M0)               r9.0<1>:f     r89.0<1;1,0>:f    5.421011e-20:f               {Compacted,$4.dst}
        add (8|M0)               acc0.0<1>:f   acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mul (8|M0)               acc1.0<1>:f   r9.0<1;1,0>:f     acc2.0<1;1,0>:f  {F@2}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
        mul (8|M0)               acc0.0<1>:f   r9.0<1;1,0>:f     acc0.0<1;1,0>:f 
        add (8|M0)               acc0.0<1>:f   acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        add (8|M0)               r89.0<1>:f    acc0.0<1;1,0>:f   0.0:f               {Compacted}
        goto (8|M0)                          L14800                  L15288                
L14800:
        join (8|M0)                          L14872                                
L14816:
        shl (8|M0)               r8.0<1>:d     r101.0<1;1,0>:d   23:w               {Compacted}
        bfn.0xEA (8|M0)          r8.0<1>:ud    r8.0<1;0>:ud      r52.0<1;0>:ud     r32.5<0>:ud      {I@1} // s0|s1&s2
        sync.nop                             null                             {Compacted,$4.dst}
        mul (8|M0)               r89.0<1>:f    r89.0<1;1,0>:f    r8.0<1;1,0>:f    {Compacted,A@1}
        goto (8|M0)                          L14872                  L15288                
L14872:
        join (8|M0)                          L14912                                
L14888:
        mov (8|M0)               r89.0<1>:f    qnan(0x0):f                               {Compacted,$4.dst}
        goto (8|M0)                          L14912                  L15288                
L14912:
        join (8|M0)                          L15168                                
L14928:
(W)     mov (1|M0)               f1.1<1>:uw    r35.5<0;1,0>:uw                 
(f1.1)  goto (8|M0)                          L15128                  L15128                
L14960:
        and (8|M0)               acc0.0<1>:d   r90.0<1;1,0>:d    r32.7<0;1,0>:d  
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   2:w               {$4.src}
(W)     mov (1|M0)               f1.0<1>:uw    r35.6<0;1,0>:uw                 
        or (8|M0)                r6.0<1>:d     r6.0<1;1,0>:d     2408:w               {I@2}
        mul (8|M0)               r2.0<1>:f     r32.6<0;1,0>:f    r100.0<1;1,0>:f  {Compacted}
        sync.nop                             null                             {Compacted,I@1}
        send.ugm (8|M0)          r7       r6      null:0  a0.0        0x22100500           {ExBSO,$9} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(f1.0)  mov (8|M0)               r2.0<1>:f     inf:f                              
        sync.allwr                           ($4,$9)                
        mul (8|M0)               r89.0<1>:f    r2.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,F@1}
        goto (8|M0)                          L15128                  L15288                
L15128:
        join (8|M0)                          L15168                                
L15144:
        mov (8|M0)               r89.0<1>:f    0.0:f                               {Compacted,$4.dst}
        goto (8|M0)                          L15168                  L15288                
L15168:
        join (8|M0)                          L15256                                
L15184:
        shl (8|M0)               r2.0<1>:d     r90.0<1;1,0>:d    2:w               {Compacted,F@2}
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        or (8|M0)                r2.0<1>:d     r2.0<1;1,0>:d     2408:w               {I@2}
        send.ugm (8|M0)          r89      r2      null:0  a0.0        0x22100500           {ExBSO,A@1,$4} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        goto (8|M0)                          L15256                  L15288                
L15256:
        join (8|M0)                          L15288                                
L15272:
        mov (8|M0)               r89.0<1>:f    0x3F7FFFFF:f                               {$4.dst}
L15288:
        join (8|M0)                          L15304                                
L15304:
        sync.nop                             null                             {Compacted,$4.dst}
        and (8|M0)    (eq)f1.1   r2.0<1>:d     r89.0<1;1,0>:d    2139095040:d               {F@1}
(W)     mov (1|M0)               r3.6<1>:f     0x4F800000:f                               {Compacted}
(W)     mov (1|M0)               r5.14<1>:hf   0x1:hf                             
(f1.1)  sel (8|M0)               r6.0<1>:f     r3.6<0;1,0>:f     1.0:f               {F@2}
        cmp (8|M0)    (ge)f1.1   null<1>:ud    r2.0<1;1,0>:ud    0x64000000:ud              {A@1}
        cmp (8|M0)    (eq)f1.0   null<1>:d     r2.0<1;1,0>:d     0:w              
(f1.1)  mov (8|M0)               r6.0<1>:f     0x2F800000:f                              
        and (8|M0)    (eq)f1.1   null<1>:d     r89.0<1;1,0>:d    8388607:d               {F@1}
(f1.0)  sel (8|M0)               r8.0<1>:uw    r5.14<0;1,0>:uw   0x0:uw             
        mul (8|M0)               r7.0<1>:f     r89.0<1;1,0>:f    r6.0<1;1,0>:f    {Compacted}
(f1.1)  sel (8|M0)               r9.0<1>:uw    r5.14<0;1,0>:uw   0x0:uw             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r7.0<1>:f     r7.0<1;1,0>:f                    {$10}
        or (8|M0)     (ne)f1.0   null<1>:uw    r8.0<1;1,0>:uw    r9.0<1;1,0>:uw   {I@1}
(W)     shl (1|M0) r8.0<1>:ud r58.1<0;1,0>:ud 8:w {A@1}
(W)     add (1|M0) r8.0<1>:ud r8.0<0;1,0>:ud 32:uw {A@1}
(W)     send.ugm (1|M0) r1 r8 null:0 a0.2 0x2210C500 {ExBSO,A@1,$15}
        sync.nop null {$15.dst}
        mul (8|M0) acc0.0<1>:f r7.0<1;1,0>:f r1.0<1;1,0>:f {$10.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r6.0<1;1,0>:f    {Compacted}
(W)     not (1|M0)               f1.0<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:f     r1.0<1;1,0>:f     r89.0<1;1,0>:f  {I@1}
(~f1.0) sel (8|M0)               r118.0<1>:f   acc0.0<1;1,0>:f   1.0:f              
        cmp (8|M0)    (gt)f1.0   null<1>:f     (abs)r118.0<1;1,0>:f  10000.0:f           {F@1}
        mov (8|M0)               r42.0<1>:f    (abs)r118.0<1;1,0>:f             {Compacted}
(f1.0)  goto (8|M0)                          L15984                  L15984                
L15608:
        add (8|M0)               acc0.0<1>:f   r118.0<1;1,0>:f   0x3FC90FDB:f              
        mad (8|M0)               r12.0<1>:f    r29.0<0;0>:f      (abs)r118.0<1;0>:f  r29.1<0>:f    
        mad (8|M0)               r8.0<1>:f     r29.0<0;0>:f      acc0.0<1;0>:f     r29.1<0>:f       {Compacted}
        shl (8|M0)               r10.0<1>:d    r12.0<1;1,0>:d    31:w               {Compacted,F@2}
        shl (8|M0)               r6.0<1>:d     r8.0<1;1,0>:d     31:w               {Compacted,F@1}
        add (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     0xCB400000:f               {Compacted}
        add (8|M0)               acc1.0<1>:f   r12.0<1;1,0>:f    0xCB400000:f               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -0.5:f               {Compacted}
        mad (8|M0)               acc2.0<1>:f   (abs)r118.0<1;0>:f  acc1.0<1;0>:f   r29.2<0>:f      
        mad (8|M0)               acc3.0<1>:f   r118.0<1;0>:f     acc0.0<1;0>:f     r29.2<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     acc0.0<1;0>:f     r29.3<0>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     acc0.0<1;0>:f     r29.4<0>:f      
        mad (8|M0)               r7.0<1>:f     acc3.0<1;0>:f     acc0.0<1;0>:f     r29.5<0>:f      
        mad (8|M0)               acc0.0<1>:f   acc2.0<1;0>:f     acc1.0<1;0>:f     r29.3<0>:f      
        mul (8|M0)               r9.0<1>:f     r7.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,F@2}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r29.4<0>:f      
        xor (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     r7.0<1;1,0>:d    {Compacted,I@1}
        mad (8|M0)               acc2.0<1>:f   r29.6<0;0>:f      r9.0<1;0>:f       r29.7<0>:f       {F@2}
        mad (8|M0)               r7.0<1>:f     acc0.0<1;0>:f     acc1.0<1;0>:f     r29.5<0>:f       {I@1}
        mad (8|M0)               acc0.0<1>:f   r30.0<0;0>:f      acc2.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               r13.0<1>:f    r7.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,F@2}
        mad (8|M0)               acc0.0<1>:f   r30.1<0;0>:f      acc0.0<1;0>:f     r9.0<1>:f        {Compacted}
        mad (8|M0)               acc1.0<1>:f   r29.6<0;0>:f      r13.0<1;0>:f      r29.7<0>:f       {F@2}
        mul (8|M0)               acc0.0<1>:f   r9.0<1;1,0>:f     acc0.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   r30.0<0;0>:f      acc1.0<1;0>:f     r13.0<1>:f       {Compacted}
        mad (8|M0)               r66.0<1>:f    r6.0<1;0>:f       acc0.0<1;0>:f     r6.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r30.1<0;0>:f      acc1.0<1;0>:f     r13.0<1>:f       {Compacted}
        xor (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    r7.0<1;1,0>:d    {Compacted}
        mul (8|M0)               acc0.0<1>:f   r13.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (8|M0)               r8.0<1>:f     r10.0<1;0>:f      acc0.0<1;0>:f     r10.0<1>:f       {Compacted,I@1}
        bfn.0x78 (8|M0)          r65.0<1>:ud   r118.0<1;0>:ud    r32.4<0;0>:ud     r8.0<1>:ud       {F@1} // (~s0|~s1)^~s2
        goto (8|M0)                          L15984                  L19056                
L15984:
        join (8|M0)                          L19056                                
L16000:
        bfn.0xF8 (8|M0)          r2.0<1>:ud    r42.0<1;0>:ud     r32.3<0;0>:ud     r30.2<0>:ud      // s0&s1|s2
        shr (8|M0)               r8.0<1>:ud    r42.0<1;1,0>:ud   23:w              
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x63AB:uw              {I@2}
        mach (8|M0)              r6.0<1>:d     r2.0<1;1,0>:d     -28220501:d              
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x63AB:uw             
        mach (8|M0)              r7.0<1>:d     r2.0<1;1,0>:ud    0xFE5163AB:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x9041:uw             
        mach (8|M0)              r9.0<1>:d     r2.0<1;1,0>:d     1011060801:d              
(W)     mov (1|M0)               r3.12<1>:hf   -qnan(0x1E0):hf                             
        addc (8|M0)              r10.0<1>:ud   r9.0<1;1,0>:ud    r7.0<1;1,0>:ud   {AccWrEn,Compacted,I@1}
        mov (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x9041:uw             
        mach (8|M0)              r12.0<1>:d    r2.0<1;1,0>:ud    0x3C439041:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x9599:uw             
        add (8|M0)               r13.0<1>:d    r12.0<1;1,0>:d    r11.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r14.0<1>:d    r2.0<1;1,0>:d     -614296167:d              
        addc (8|M0)              r15.0<1>:ud   r13.0<1;1,0>:ud   r14.0<1;1,0>:ud  {AccWrEn,Compacted,I@1}
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x9599:uw             
        mach (8|M0)              r17.0<1>:d    r2.0<1;1,0>:ud    0xDB629599:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0xDDC0:uw             
        add (8|M0)               r18.0<1>:d    r17.0<1;1,0>:d    r16.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r7.0<1>:d     r2.0<1;1,0>:d     -181084736:d              
        add (8|M0)               r16.0<1>:d    -r8.0<1;1,0>:d    24:w               {Compacted}
        addc (8|M0)              r19.0<1>:ud   r18.0<1;1,0>:ud   r7.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        and (8|M0)               r16.0<1>:d    r16.0<1;1,0>:d    31:w               {Compacted,I@2}
        mov (8|M0)               r20.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0xDDC0:uw             
        mach (8|M0)              r9.0<1>:d     r2.0<1;1,0>:ud    0xF534DDC0:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x57D1:uw             
        add (8|M0)               r12.0<1>:d    r9.0<1;1,0>:d     r20.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r13.0<1>:d    r2.0<1;1,0>:d     -64530479:d              
        addc (8|M0)              r21.0<1>:ud   r12.0<1;1,0>:ud   r13.0<1;1,0>:ud  {AccWrEn,Compacted,I@1}
        mov (8|M0)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x57D1:uw             
        mach (8|M0)              r14.0<1>:d    r2.0<1;1,0>:ud    0xFC2757D1:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x1529:uw             
        add (8|M0)               r17.0<1>:d    r14.0<1;1,0>:d    r22.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r7.0<1>:d     r2.0<1;1,0>:d     1313084713:d              
        addc (8|M0)              r23.0<1>:ud   r17.0<1;1,0>:ud   r7.0<1;1,0>:ud   {AccWrEn,Compacted,I@1}
        add (8|M0)               r17.0<1>:d    r8.0<1;1,0>:d     -120:w               {Compacted}
        mov (8|M0)               r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x1529:uw             
        mach (8|M0)              r9.0<1>:d     r2.0<1;1,0>:ud    0x4E441529:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x836E:uw             
        add (8|M0)               r18.0<1>:d    r9.0<1;1,0>:d     r24.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r12.0<1>:d    r2.0<1;1,0>:d     -1560706194:d              
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r17.0<1;1,0>:ud   0x1F:uw             
        addc (8|M0)              r25.0<1>:ud   r18.0<1;1,0>:ud   r12.0<1;1,0>:ud  {AccWrEn,Compacted,I@2}
        and (8|M0)               r20.0<1>:d    r17.0<1;1,0>:d    31:w               {Compacted}
        mov (8|M0)               r26.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x836E:uw             
        mach (8|M0)              r13.0<1>:d    r2.0<1;1,0>:ud    0xA2F9836E:ud              {AccWrEn}
(f1.1)  sel (8|M0)               acc2.0<1>:d   r3.12<0;1,0>:w    0:w               {F@1}
        add (8|M0)               r14.0<1>:d    r13.0<1;1,0>:d    r26.0<1;1,0>:d   {Compacted,I@2}
        add3 (8|M0)              r13.0<1>:d    acc2.0<1;0>:d     r8.0<1;0>:d       -120:w              
(f1.1)  sel (8|M0)               r27.0<1>:d    r19.0<1;1,0>:d    r21.0<1;1,0>:d  
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r13.0<1;1,0>:ud   0x1F:uw              {I@2}
(f1.1)  sel (8|M0)               r28.0<1>:d    r15.0<1;1,0>:d    r19.0<1;1,0>:d  
(f1.1)  sel (8|M0)               r18.0<1>:d    r6.0<1;1,0>:d     r10.0<1;1,0>:d  
(f1.1)  sel (8|M0)               r7.0<1>:d     r23.0<1;1,0>:d    r25.0<1;1,0>:d  
(f1.0)  sel (8|M0)               r19.0<1>:d    r3.12<0;1,0>:w    0:w              
(f1.1)  sel (8|M0)               r9.0<1>:d     r21.0<1;1,0>:d    r23.0<1;1,0>:d  
        add3 (8|M0)              r6.0<1>:d     r19.0<1;0>:d      acc2.0<1;0>:d     r17.0<1>:d       {I@2}
(f1.1)  sel (8|M0)               acc2.0<1>:d   r10.0<1;1,0>:d    r15.0<1;1,0>:d  
(f1.1)  mov (8|M0)               r14.0<1>:f    r25.0<1;1,0>:f                  
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r6.0<1;1,0>:ud    0x1F:uw              {A@1}
(f1.0)  mov (8|M0)               r14.0<1>:f    r7.0<1;1,0>:f                   
(f1.0)  mov (8|M0)               r7.0<1>:f     r9.0<1;1,0>:f                   
(f1.0)  mov (8|M0)               r9.0<1>:f     r27.0<1;1,0>:f                  
(f1.1)  sel (8|M0)               r10.0<1>:d    r3.12<0;1,0>:w    0:w              
(f1.0)  mov (8|M0)               r27.0<1>:f    r28.0<1;1,0>:f                  
(f1.0)  mov (8|M0)               r28.0<1>:d    acc2.0<1;1,0>:d                  {F@1}
        add3 (8|M0)              r10.0<1>:d    r10.0<1;0>:d      r19.0<1;0>:d      r13.0<1>:d       {I@2}
(~f1.0) mov (8|M0)               r18.0<1>:d    acc2.0<1;1,0>:d                 
(f1.1)  mov (8|M0)               r14.0<1>:f    r7.0<1;1,0>:f                   
(~f1.1) mov (8|M0)               r18.0<1>:f    r28.0<1;1,0>:f                   {A@1}
(f1.1)  mov (8|M0)               r7.0<1>:f     r9.0<1;1,0>:f                   
(f1.1)  mov (8|M0)               r9.0<1>:f     r27.0<1;1,0>:f                  
(f1.1)  mov (8|M0)               r27.0<1>:f    r28.0<1;1,0>:f                  
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r10.0<1;1,0>:ud   0x1F:uw              {F@1}
(W)     mov (1|M0)               r17.0<1>:f    0.5:f                               {Compacted}
(f1.1)  sel (8|M0)               r11.0<1>:d    r7.0<1;1,0>:d     r14.0<1;1,0>:d  
(f1.1)  sel (8|M0)               r12.0<1>:d    r9.0<1;1,0>:d     r7.0<1;1,0>:d   
(f1.1)  sel (8|M0)               r15.0<1>:d    r3.12<0;1,0>:w    0:w              
(f1.1)  sel (8|M0)               r2.0<1>:d     r27.0<1;1,0>:d    r9.0<1;1,0>:d   
(f1.1)  sel (8|M0)               r6.0<1>:d     r18.0<1;1,0>:d    r27.0<1;1,0>:d  
        shl (8|M0)               r21.0<1>:d    r11.0<1;1,0>:d    r20.0<1;1,0>:d   {Compacted,I@5}
        shr (8|M0)               r22.0<1>:ud   r12.0<1;1,0>:ud   r16.0<1;1,0>:d   {I@5}
        cmp (8|M0)    (eq)f1.1   null<1>:d     r15.0<1;1,0>:d    -r10.0<1;1,0>:d  {I@5}
        or (8|M0)                r21.0<1>:d    r21.0<1;1,0>:d    r22.0<1;1,0>:d   {Compacted,I@2}
        shl (8|M0)               r13.0<1>:d    r12.0<1;1,0>:d    r20.0<1;1,0>:d   {Compacted}
        shr (8|M0)               r14.0<1>:ud   r2.0<1;1,0>:ud    r16.0<1;1,0>:d  
(f1.1)  sel (8|M0)               r7.0<1>:d     r11.0<1;1,0>:d    r21.0<1;1,0>:d   {I@3}
        shr (8|M0)               r16.0<1>:ud   r6.0<1;1,0>:ud    r16.0<1;1,0>:d  
        shr (8|M0)               r8.0<1>:ud    r7.0<1;1,0>:ud    29:w               {I@2}
        or (8|M0)                r13.0<1>:d    r13.0<1;1,0>:d    r14.0<1;1,0>:d   {Compacted}
(f1.1)  mov (8|M0)               r13.0<1>:f    r12.0<1;1,0>:f                   {I@1}
        and (8|M0)               r6.0<1>:d     r8.0<1;1,0>:d     1:w               {Compacted}
        shl (8|M0)               r9.0<1>:d     r7.0<1;1,0>:d     2:w               {Compacted}
        shr (8|M0)               acc2.0<1>:ud  r13.0<1;1,0>:ud   30:w               {F@1}
        mov (8|M0)               r24.0<1>:d    -r6.0<1;1,0>:d                   {I@3}
        shl (8|M0)               r20.0<1>:d    r2.0<1;1,0>:d     r20.0<1;1,0>:d   {Compacted}
        bfn.0x1E (8|M0)          r14.0<1>:ud   r9.0<1;0>:ud      acc2.0<1;0>:ud    r24.0<1>:ud      {I@2} // (s0|s1)^s2
        or (8|M0)                r20.0<1>:d    r20.0<1;1,0>:d    r16.0<1;1,0>:d   {Compacted,I@2}
(f1.1)  mov (8|M0)               r20.0<1>:f    r2.0<1;1,0>:f                    {I@1}
        lzd (8|M0)               r2.0<1>:ud    r14.0<1;1,0>:ud                  {F@1}
        shl (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    2:w               {Compacted}
        shr (8|M0)               acc2.0<1>:ud  r20.0<1;1,0>:ud   30:w              
        add (8|M0)               r12.0<1>:d    r2.0<1;1,0>:d     1:w               {Compacted,I@3}
        shl (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    2:w               {Compacted}
        bfn.0x78 (8|M0)          r15.0<1>:ud   r2.0<1;0>:ud      r30.3<0;0>:ud     r30.3<0>:ud      // (~s0|~s1)^~s2
        bfn.0x1E (8|M0)          r11.0<1>:ud   r13.0<1;0>:ud     acc2.0<1;0>:ud    r24.0<1>:ud      {I@5} // (s0|s1)^s2
        and (8|M0)               acc2.0<1>:d   r12.0<1;1,0>:d    31:w               {Compacted,I@4}
        xor (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    r24.0<1;1,0>:d   {Compacted,I@4}
        shr (8|M0)               r16.0<1>:ud   r11.0<1;1,0>:ud   r15.0<1;1,0>:d   {I@3}
        shl (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    acc2.0<1;1,0>:d 
        shl (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    acc2.0<1;1,0>:d 
        shr (8|M0)               r20.0<1>:ud   r20.0<1;1,0>:ud   r15.0<1;1,0>:d   {I@4}
        shl (8|M0)               r10.0<1>:d    r8.0<1;1,0>:d     31:w               {Compacted}
        or (8|M0)                r14.0<1>:d    r14.0<1;1,0>:d    r16.0<1;1,0>:d   {Compacted,I@4}
        or (8|M0)                r8.0<1>:d     r11.0<1;1,0>:d    r20.0<1;1,0>:d   {Compacted,I@3}
        shr (8|M0)               r13.0<1>:ud   r14.0<1;1,0>:ud   9:w               {I@2}
        shl (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    23:w               {Compacted}
        shr (8|M0)               r18.0<1>:ud   r8.0<1;1,0>:ud    9:w               {I@3}
        shl (8|M0)               r9.0<1>:d     r2.0<1;1,0>:d     23:w               {Compacted}
        or (8|M0)                r14.0<1>:d    r14.0<1;1,0>:d    r18.0<1;1,0>:d   {Compacted,I@2}
        add (8|M0)               acc2.0<1>:d   r13.0<1;1,0>:d    -r9.0<1;1,0>:d   {I@2}
        lzd (8|M0)               r16.0<1>:ud   r14.0<1;1,0>:ud                  {I@2}
        add3 (8|M0)              r21.0<1>:d    acc2.0<1;0>:d     r10.0<1;0>:d      r17.0<0>:d      
        add (8|M0)               acc2.0<1>:d   r16.0<1;1,0>:d    1:w               {Compacted,I@2}
        bfn.0x78 (8|M0)          r11.0<1>:ud   r16.0<1;0>:ud     r30.3<0;0>:ud     r30.3<0>:ud      // (~s0|~s1)^~s2
        and (8|M0)               acc2.0<1>:d   acc2.0<1;1,0>:d   31:w              
        shr (8|M0)               r11.0<1>:ud   r8.0<1;1,0>:ud    r11.0<1;1,0>:d   {I@2}
        shl (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    acc2.0<1;1,0>:d 
        add3 (8|M0)              r19.0<1>:d    r2.0<1;0>:d       r16.0<1;0>:d      1:w              
        or (8|M0)                r14.0<1>:d    r14.0<1;1,0>:d    r11.0<1;1,0>:d   {Compacted,I@2}
(W)     mov (1|M0)               r9.0<1>:f     -4.056482e+31:f                               {Compacted}
        mul (8|M0)               acc2.0<1>:f   r21.0<1;1,0>:f    0x3FC90FDA:f              
        shl (8|M0)               r19.0<1>:d    r19.0<1;1,0>:d    23:w               {Compacted,I@2}
        shr (8|M0)               r14.0<1>:ud   r14.0<1;1,0>:ud   9:w               {I@2}
(W)     mov (1|M0)               r13.0<1>:f    1.0:f                               {Compacted}
        mad (8|M0)               acc3.0<1>:f   -acc2.0<1;0>:f    r21.0<1;0>:f      r30.5<0>:f      
        add3 (8|M0)              r14.0<1>:d    r14.0<1;0>:d      -r19.0<1;0>:d     r9.0<0>:d        {A@1}
        shr (8|M0)               r2.0<1>:ud    r7.0<1;1,0>:ud    30:w              
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r21.0<1;0>:f      r30.4<0>:f       {Compacted}
        add3 (8|M0)              r17.0<1>:d    r14.0<1;0>:d      r10.0<1;0>:d      r13.0<0>:d       {A@2}
        add (8|M0)               r120.0<1>:d   r6.0<1;1,0>:d     r2.0<1;1,0>:d    {Compacted,I@2}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r17.0<1;0>:f      r30.5<0>:f       {Compacted,I@2}
        and (8|M0)    (eq)f1.1   null<1>:d     r120.0<1;1,0>:d   1:w               {I@1}
        add (8|M0)               r105.0<1>:f   acc2.0<1;1,0>:f   acc3.0<1;1,0>:f 
        add (8|M0)               acc2.0<1>:f   r105.0<1;1,0>:f   -acc2.0<1;1,0>:f {F@1}
        mul (8|M0)               r26.0<1>:f    r105.0<1;1,0>:f   r105.0<1;1,0>:f  {Compacted}
(W)     mov (1|M0)               r3.12<1>:uw   f1.1<0;1,0>:uw                  
        add (8|M0)               r73.0<1>:f    acc3.0<1;1,0>:f   -acc2.0<1;1,0>:f
(f1.1)  goto (8|M0)                          L18232                  L18232                
L18088:
        mad (8|M0)               acc0.0<1>:f   r30.6<0;0>:f      r26.0<1;0>:f      r30.7<0>:f       {F@2}
        mul (8|M0)               acc1.0<1>:f   r105.0<1;1,0>:f   r26.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   r31.0<0;0>:f      acc0.0<1;0>:f     r26.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r31.1<0;0>:f      acc0.0<1;0>:f     r26.0<1>:f       {Compacted}
        mad (8|M0)               r16.0<1>:f    r31.2<0;0>:f      acc0.0<1;0>:f     r26.0<1>:f       {Compacted}
        mul (8|M0)               acc0.0<1>:f   r16.0<1;1,0>:f    -acc1.0<1;1,0>:f {F@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r73.0<1;0>:f      r32.2<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   -r73.0<1;0>:f     acc0.0<1;0>:f     r26.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r31.3<0>:f      
        add (8|M0)               acc0.0<1>:f   r105.0<1;1,0>:f   -acc0.0<1;1,0>:f
        mov (8|M0)               r104.0<1>:f   -acc0.0<1;1,0>:f                 {Compacted}
        goto (8|M0)                          L18232                  L18488                
L18232:
        join (8|M0)                          L18488                                
L18248:
        mad (8|M0)               acc0.0<1>:f   r31.4<0;0>:f      r26.0<1;0>:f      r31.5<0>:f      
        mov (8|M0)               r6.0<1>:f     (abs)r105.0<1;1,0>:f             {Compacted}
        mad (8|M0)               acc0.0<1>:f   r31.6<0;0>:f      acc0.0<1;0>:f     r26.0<1>:f       {Compacted}
        add (8|M0)               r10.0<1>:d    r6.0<1;1,0>:d     -1050253722:d               {F@2}
        mad (8|M0)               acc0.0<1>:f   r31.7<0;0>:f      acc0.0<1;0>:f     r26.0<1>:f       {Compacted}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r6.0<1;1,0>:ud    0x3F480000:ud             
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r10.0<1;1,0>:ud   0xAE6667:ud              {I@2}
        mad (8|M0)               acc0.0<1>:f   r32.0<0;0>:f      acc0.0<1;0>:f     r26.0<1>:f       {Compacted}
        add (8|M0)               r7.0<1>:d     r6.0<1;1,0>:d     -16777216:d              
        mad (8|M0)               acc0.0<1>:f   r32.1<0;0>:f      acc0.0<1;0>:f     r26.0<1>:f       {Compacted}
        mul (8|M0)               acc1.0<1>:f   r73.0<1;1,0>:f    -r105.0<1;1,0>:f {Compacted}
(f1.1)  sel (8|M0)               r17.0<1>:f    r7.0<1;1,0>:f     0.0:f               {I@1}
        mul (8|M0)               acc0.0<1>:f   r26.0<1;1,0>:f    acc0.0<1;1,0>:f 
(f1.0)  mov (8|M0)               r17.0<1>:ud   0x3E900000:ud                              {F@2}
        mad (8|M0)               acc0.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r26.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   -r17.0<1;0>:f     r26.0<1;0>:f      r32.2<0>:f       {Compacted,I@1}
        add (8|M0)               acc2.0<1>:f   -r17.0<1;1,0>:f   1.0:f               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -acc1.0<1;1,0>:f
        add (8|M0)               r104.0<1>:f   acc2.0<1;1,0>:f   acc0.0<1;1,0>:f 
L18488:
        join (8|M0)                          L19056                                
L18504:
        shl (8|M0)               r8.0<1>:d     r120.0<1;1,0>:d   30:w               {Compacted}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r42.0<1;1,0>:ud   0x7F7FFFFF:ud             
(W)     mov (1|M0)               f1.1<1>:uw    r3.12<0;1,0>:uw                 
        bfn.0x78 (8|M0)          r2.0<1>:ud    r8.0<1;0>:ud      r32.4<0;0>:ud     r104.0<1>:ud     {A@1} // (~s0|~s1)^~s2
        and (8|M0)               r46.0<1>:d    r8.0<1;1,0>:d     -2147483648:d              
(~f1.0) sel (8|M0)               r66.0<1>:f    r2.0<1;1,0>:f     qnan(0x0):f               {I@2}
(f1.1)  goto (8|M0)                          L18864                  L18864                
L18608:
        mov (8|M0)               r6.0<1>:f     (abs)r105.0<1;1,0>:f             {Compacted}
        mad (8|M0)               acc0.0<1>:f   r31.4<0;0>:f      r26.0<1;0>:f      r31.5<0>:f      
        add (8|M0)               r10.0<1>:d    r6.0<1;1,0>:d     -1050253722:d               {F@2}
        mad (8|M0)               acc0.0<1>:f   r31.6<0;0>:f      acc0.0<1;0>:f     r26.0<1>:f       {Compacted}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r10.0<1;1,0>:ud   0xAE6667:ud              {I@1}
        add (8|M0)               r7.0<1>:d     r6.0<1;1,0>:d     -16777216:d              
        mad (8|M0)               acc0.0<1>:f   r31.7<0;0>:f      acc0.0<1;0>:f     r26.0<1>:f       {Compacted}
        mul (8|M0)               acc1.0<1>:f   r73.0<1;1,0>:f    -r105.0<1;1,0>:f {Compacted}
        mad (8|M0)               acc0.0<1>:f   r32.0<0;0>:f      acc0.0<1;0>:f     r26.0<1>:f       {Compacted}
(f1.1)  sel (8|M0)               r17.0<1>:f    r7.0<1;1,0>:f     0.0:f               {I@1}
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r6.0<1;1,0>:ud    0x3F480000:ud              {F@1}
        mad (8|M0)               acc0.0<1>:f   r32.1<0;0>:f      acc0.0<1;0>:f     r26.0<1>:f       {Compacted}
        mul (8|M0)               acc0.0<1>:f   r26.0<1;1,0>:f    acc0.0<1;1,0>:f 
(f1.1)  mov (8|M0)               r17.0<1>:ud   0x3E900000:ud                             
        mad (8|M0)               acc0.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r26.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   -r17.0<1;0>:f     r26.0<1;0>:f      r32.2<0>:f       {Compacted,I@1}
        add (8|M0)               acc2.0<1>:f   -r17.0<1;1,0>:f   1.0:f               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -acc1.0<1;1,0>:f
        add (8|M0)               r98.0<1>:f    acc2.0<1;1,0>:f   acc0.0<1;1,0>:f 
        goto (8|M0)                          L18864                  L19000                
L18864:
        join (8|M0)                          L19000                                
L18880:
        mad (8|M0)               acc0.0<1>:f   r30.6<0;0>:f      r26.0<1;0>:f      r30.7<0>:f      
        mul (8|M0)               acc1.0<1>:f   r105.0<1;1,0>:f   r26.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   r31.0<0;0>:f      acc0.0<1;0>:f     r26.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r31.1<0;0>:f      acc0.0<1;0>:f     r26.0<1>:f       {Compacted}
        mad (8|M0)               r16.0<1>:f    r31.2<0;0>:f      acc0.0<1;0>:f     r26.0<1>:f       {Compacted}
        mul (8|M0)               acc0.0<1>:f   r16.0<1;1,0>:f    -acc1.0<1;1,0>:f {F@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r73.0<1;0>:f      r32.2<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   -r73.0<1;0>:f     acc0.0<1;0>:f     r26.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r31.3<0>:f      
        add (8|M0)               r98.0<1>:f    r105.0<1;1,0>:f   -acc0.0<1;1,0>:f
L19000:
        join (8|M0)                          L19056                                
L19016:
        xor (8|M0)               r8.0<1>:d     r118.0<1;1,0>:d   r98.0<1;1,0>:d   {Compacted,F@1}
        bfn.0x96 (8|M0)          r2.0<1>:ud    r8.0<1;0>:ud      r46.0<1;0>:ud     r42.0<1>:ud      {I@1} // s0^s1^s2
(~f1.0) sel (8|M0)               r65.0<1>:f    r2.0<1;1,0>:f     qnan(0x0):f               {I@1}
L19056:
        join (8|M0)                          L19072                                
L19072:
        add (8|M0)               r2.0<1>:d     r96.0<1;1,0>:d    4:w               {Compacted,F@1}
        mov (8|M0)               r6.0<1>:f     r2.0<1;1,0>:ud                   {Compacted,I@1}
        mul (8|M0)               r101.0<1>:f   r6.0<1;1,0>:f     0.0078125:f               {Compacted,F@1}
        cmp (8|M0)    (eq)f1.1   null<1>:d     r101.0<1;1,0>:d   987371264:d               {F@1}
(~f1.1) cmp (8|M0)    (eq)f1.1   null<1>:d     r101.0<1;1,0>:d   969974724:d              
(~f1.1) cmp (8|M0)    (eq)f1.1   null<1>:d     r101.0<1;1,0>:d   998371128:d              
(~f1.1) cmp (8|M0)    (eq)f1.1   null<1>:d     r101.0<1;1,0>:d   992228577:d              
(~f1.1) cmp (8|M0)    (eq)f1.1   null<1>:d     r101.0<1;1,0>:d   1030953463:d              
(f1.1)  cmp (8|M0)    (lt)f1.1   null<1>:ud    r34.6<0;1,0>:ud   0x9A1:uw             
(f1.1)  goto (8|M0)                          L24080                  L24080                
L19208:
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r2.0<1>:ud    r34.3<0;1,0>:d    20:w              
(W)     send.ugm (1|M0)          r6       r2      null:0  a0.0        0x2210A500           {ExBSO,A@1,$11} // wr:1+0, rd:1; load.ugm.d32x3t.a32.bss[a0.0]
(W)     mul (1|M0)               r3.6<1>:f     r6.2<0;1,0>:f     r34.2<0;1,0>:f   {$11.dst}
(W)     mul (1|M0)               r7.3<1>:f     r34.0<0;1,0>:f    r6.2<0;1,0>:f   
(W)     add (1|M0)               r5.7<1>:f     r3.6<0;1,0>:f     -1.0:f               {F@2}
(W)     mov (2|M0)               r7.0<1>:ud    r6.0<1;1,0>:ud                  
(W)     add (1|M0)               r7.4<1>:f     r7.3<0;1,0>:f     r5.7<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.3<1>:f     r7.0<0;1,0>:f     r5.7<0;1,0>:f    {I@1}
(W)     mul (1|M0)               r7.5<1>:f     r7.4<0;1,0>:f     0.25:f               {F@2}
(W)     mul (1|M0)               r10.1<1>:f    r7.4<0;1,0>:f     r7.4<0;1,0>:f   
(W)     add (1|M0)               r8.0<1>:f     -r7.5<0;1,0>:f    0x3EAAAAAB:f               {F@2}
(W)     add (1|M0)               r2.1<1>:f     r33.6<0;1,0>:f    r7.1<0;1,0>:f   
(W)     mul (1|M0)               r9.0<1>:f     r7.4<0;1,0>:f     r8.0<0;1,0>:f    {Compacted,F@2}
(W&~f0.1) sel (1|M0)             r3.7<1>:d     r7.3<0;1,0>:d     0:w              
(W)     add (1|M0)               r10.0<1>:f    r9.0<0;1,0>:f     -0.5:f               {Compacted,F@1}
(W&f0.1) sel (1|M0)              r5.7<1>:d     r7.3<0;1,0>:d     0:w              
(W)     mul (1|M0)               r11.0<1>:f    r10.1<0;1,0>:f    r10.0<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r2.0<1>:f     r33.7<0;1,0>:f    r6.3<0;1,0>:f   
(W)     add (1|M0)               r3.6<1>:f     r2.1<0;1,0>:f     r11.0<0;1,0>:f   {F@2}
(W)     add (1|M0)               r35.5<1>:f    r2.0<0;1,0>:f     r3.7<0;1,0>:f    {A@2}
(W)     add (1|M0)               r35.4<1>:f    r3.6<0;1,0>:f     r5.7<0;1,0>:f    {A@1}
        mul (8|M0)               acc0.0<1>:f   r101.0<1;1,0>:f   4097.0:f              
(W)     add (1|M0)               r12.0<1>:f    r35.5<0;1,0>:f    r35.4<0;1,0>:f   {F@2}
        add (8|M0)               acc1.0<1>:f   r101.0<1;1,0>:f   -acc0.0<1;1,0>:f
(W)     mul (1|M0)               r8.0<1>:f     r12.0<0;1,0>:f    4097.0:f               {F@2}
        add (8|M0)               r117.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
(W)     add (1|M0)               r8.1<1>:f     r12.0<0;1,0>:f    r8.0<0;1,0>:f    {Compacted,F@2}
        add (8|M0)               r48.0<1>:f    r101.0<1;1,0>:f   -r117.0<1;1,0>:f {Compacted,F@2}
(W)     add (1|M0)               r5.7<1>:f     r8.1<0;1,0>:f     -r8.0<0;1,0>:f   {F@2}
        mul (8|M0)               r68.0<1>:f    r117.0<1;1,0>:f   r5.7<0;1,0>:f    {Compacted,F@1}
        mov (8|M0)               r2.0<1>:f     (abs)r68.0<1;1,0>:f              {Compacted,F@1}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r2.0<1;1,0>:ud    0x42819F00:ud              {F@1}
(~f1.0) cmp (8|M0)    (gt)f1.0   null<1>:ud    r101.0<1;1,0>:ud  0x7F7FFFFF:ud             
(~f1.0) cmp (8|M0)    (gt)f1.0   null<1>:d     r34.5<0;1,0>:d    -16777218:d              
(f1.0)  goto (8|M0)                          L20080                  L20080                
L19728:
        mul (8|M0)               acc0.0<1>:f   r68.0<1;1,0>:f    1.442695e+00:f              
(W)     add (1|M0)               r2.0<1>:f     r35.5<0;1,0>:f    -r5.7<0;1,0>:f   {I@4}
        add (8|M0)               r9.0<1>:f     acc0.0<1;1,0>:f   0x4B400000:f               {Compacted}
(W)     add (1|M0)               r3.6<1>:f     r35.4<0;1,0>:f    r2.0<0;1,0>:f    {F@2}
        add (8|M0)               acc0.0<1>:f   r9.0<1;1,0>:f     0xCB400000:f               {Compacted,F@2}
        mul (8|M0)               acc1.0<1>:f   r48.0<1;1,0>:f    r5.7<0;1,0>:f    {Compacted}
        mul (8|M0)               acc2.0<1>:f   r48.0<1;1,0>:f    r3.6<0;1,0>:f    {Compacted,F@3}
        mul (8|M0)               acc3.0<1>:f   acc0.0<1;1,0>:f   0x3F317200:f              
        mul (8|M0)               r8.0<1>:f     r117.0<1;1,0>:f   r3.6<0;1,0>:f    {Compacted}
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   acc2.0<1;1,0>:f 
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   0x35BFBE8E:f              
        add (8|M0)               acc2.0<1>:f   r68.0<1;1,0>:f    -acc3.0<1;1,0>:f
        add (8|M0)               acc1.0<1>:f   r8.0<1;1,0>:f     acc1.0<1;1,0>:f  {F@4}
        add (8|M0)               acc0.0<1>:f   acc2.0<1;1,0>:f   -acc0.0<1;1,0>:f
        shl (8|M0)               r11.0<1>:d    r9.0<1;1,0>:d     23:w               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   0x3C07D9FE:f              
        add (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   0x3D2B8392:f              
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   0x3E2AACAC:f              
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   0x3EFFFF34:f              
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   9.999999e-01:f              
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r8.0<1>:f     acc0.0<1;1,0>:f   1.0:f               {Compacted}
        add (8|M0)               r90.0<1>:d    r11.0<1;1,0>:d    r8.0<1;1,0>:d    {Compacted,A@1}
        goto (8|M0)                          L20080                  L24112                
L20080:
        join (8|M0)                          L24080                                
L20096:
        add (8|M0)               r2.0<1>:d     r101.0<1;1,0>:d   -2139095040:d              
        shr (8|M0)               r109.0<1>:ud  r101.0<1;1,0>:ud  23:w              
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r2.0<1;1,0>:ud    0xC0000000:ud              {I@2}
        and (8|M0)               r28.0<1>:d    r101.0<1;1,0>:d   8388607:d              
(f1.0)  goto (8|M0)                          L20504                  L20504                
L20176:
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r101.0<1;1,0>:ud  0x4B7FFFFF:ud             
(f1.1)  goto (8|M0)                          L20440                  L20440                
L20208:
        add (8|M0)               r2.0<1>:d     r101.0<1;1,0>:d   8388608:d              
        shr (8|M0)               r2.0<1>:ud    r2.0<1;1,0>:ud    23:w               {I@1}
        and (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     31:w               {Compacted,I@1}
        shl (8|M0)               r105.0<1>:d   r101.0<1;1,0>:d   acc0.0<1;1,0>:d 
        and (8|M0)    (eq)f1.0   null<1>:d     r105.0<1;1,0>:d   8388607:d               {I@1}
(~f1.0) goto (8|M0)                          L20376                  L20376                
L20296:
        and (8|M0)    (eq)f1.0   null<1>:d     r105.0<1;1,0>:d   8388608:d              
(W)     mov (1|M0)               r2.0<1>:hf    0x2:hf                             
(f1.0)  sel (8|M0)               r6.0<2>:b     r2.0<0;1,0>:w     1:w               {F@1}
        mov (8|M0)               r9.0<1>:b     r6.0<2;1,0>:b                    {I@1}
        goto (8|M0)                          L20376                  L20552                
L20376:
        join (8|M0)                          L20440                                
L20392:
(W)     mov (1|M0)               r2.0<2>:b     0:w                              
        mov (8|M0)               r9.0<1>:b     r2.0<0;1,0>:b                    {I@1}
        goto (8|M0)                          L20440                  L20552                
L20440:
        join (8|M0)                          L20504                                
L20456:
(W)     mov (1|M0)               r2.0<2>:b     2:w                              
        mov (8|M0)               r9.0<1>:b     r2.0<0;1,0>:b                    {I@1}
        goto (8|M0)                          L20504                  L20552                
L20504:
        join (8|M0)                          L20552                                
L20520:
(W)     mov (1|M0)               r2.0<2>:b     0:w                              
        mov (8|M0)               r9.0<1>:b     r2.0<0;1,0>:b                    {I@1}
L20552:
        join (8|M0)                          L24080                                
L20568:
        bfn.0xF8 (8|M0)          r2.0<1>:ud    r101.0<1;0>:ud    r32.3<0;0>:ud     r109.0<1>:ud     // s0&s1|s2
(W)     mov (1|M0)               r3.12<1>:hf   0x1:hf                             
        cmp (8|M0)    (ne)f1.1   null<1>:d     r2.0<1;1,0>:d     0:w               {I@1}
(f0.0)  sel (8|M0)               r6.0<1>:uw    r3.12<0;1,0>:uw   0x0:uw              {F@1}
(f1.1)  sel (8|M0)               r7.0<1>:uw    r3.12<0;1,0>:uw   0x0:uw             
        and (8|M0)    (ne)f1.1   null<1>:uw    r6.0<1;1,0>:uw    r7.0<1;1,0>:uw   {I@1}
(f1.1)  goto (8|M0)                          L20728                  L20728                
L20680:
        add (8|M0)               r8.0<1>:f     r3.5<0;1,0>:f     r101.0<1;1,0>:f  {Compacted}
        bfn.0xEA (8|M0)          r2.0<1>:ud    r34.1<0;0>:ud     r8.0<1;0>:ud      r32.4<0>:ud      {F@1} // s0|s1&s2
        mul (8|M0)               r90.0<1>:f    r2.0<1;1,0>:f     r2.0<1;1,0>:f    {Compacted,I@1}
        goto (8|M0)                          L20728                  L24112                
L20728:
        join (8|M0)                          L24080                                
L20744:
        cmp (8|M0)    (ne)f1.1   null<1>:d     r109.0<1;1,0>:d   255:w              
(W)     cmp (8|M0)    (ne)f1.0   null<1>:d     r33.5<0;1,0>:d    255:w              
(W)     mov (1|M0)               r2.0<1>:hf    0x1:hf                             
(~f1.1) cmp (8|M0)    (eq)f1.1   null<1>:d     r28.0<1;1,0>:d    0:w              
(W&~f1.0) cmp (8|M0)  (eq)f1.0   null<1>:d     r34.4<0;1,0>:d    0:w              
(f1.1)  sel (8|M0)               r7.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw              {F@1}
(f1.0)  sel (8|M0)               r6.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        and (8|M0)    (ne)f1.0   null<1>:uw    r6.0<1;1,0>:uw    r7.0<1;1,0>:uw   {I@1}
(f1.0)  goto (8|M0)                          L20912                  L20912                
L20888:
        add (8|M0)               r90.0<1>:f    r3.5<0;1,0>:f     r101.0<1;1,0>:f  {Compacted}
        goto (8|M0)                          L20912                  L24112                
L20912:
        join (8|M0)                          L24080                                
L20928:
(W)     mov (1|M0)               f1.1<1>:uw    r35.4<0;1,0>:uw                 
        mov (8|M0)               r91.0<1>:d    r9.0<1;1,0>:ub                  
(f1.1)  goto (8|M0)                          L21080                  L21080                
L20976:
        and (8|M0)               acc0.0<1>:d   r91.0<1;1,0>:d    r32.7<0;1,0>:d   {I@2}
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w              
        or (8|M0)                r2.0<1>:d     r2.0<1;1,0>:d     2408:w               {I@1}
        send.ugm (8|M0)          r6       r2      null:0  a0.0        0x22100500           {ExBSO,A@1,$12} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        mul (8|M0)               r90.0<1>:f    r32.6<0;1,0>:f    r6.0<1;1,0>:f    {Compacted,$12.dst}
        goto (8|M0)                          L21080                  L24112                
L21080:
        join (8|M0)                          L24080                                
L21096:
        cmp (8|M0)    (ne)f1.1   null<1>:d     r109.0<1;1,0>:d   255:w              
(W)     not (1|M0)               f1.1<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
(~f1.1) cmp (8|M0)    (ne)f1.1   null<1>:d     r91.0<1;1,0>:d    0:w              
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     r3.5<0;1,0>:f     -1.0:f               {A@1}
(f1.1)  goto (8|M0)                          L23992                  L23992                
L21168:
        cmp (8|M0)    (ne)f1.0   null<1>:d     r109.0<1;1,0>:d   255:w              
(f1.0)  cmp (8|M0)    (ne)f1.0   null<1>:d     r33.5<0;1,0>:d    255:w              
(~f1.0) goto (8|M0)                          L23736                  L23736                
L21216:
        or (8|M0)     (eq)f1.0   null<1>:d     r91.0<1;1,0>:d    r35.0<0;1,0>:d  
(f1.0)  goto (8|M0)                          L23696                  L23696                
L21248:
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r2.0<1>:ud    r34.7<0;1,0>:d    924:w              
(W)     send.ugm (1|M0)          r6       r2      null:0  a0.0        0x22108500           {ExBSO,A@1,$13} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     mov (1|M0)               r17.3<1>:f    r6.0<0;1,0>:f                    {Compacted,$13.dst}
(W)     add (1|M0)               r6.0<1>:ud    r35.1<0;1,0>:d    960:w               {F@1}
(W)     mul (1|M0)               r3.6<1>:f     r17.3<0;1,0>:f    r33.4<0;1,0>:f  
        sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          r12      r6      null:0  a0.0        0x22109500           {ExBSO,$14} // wr:1+0, rd:1; load.ugm.d32x2t.a32.bss[a0.0]
(W)     and (1|M0)               r3.7<1>:d     r3.6<0;1,0>:d     1966080:d               {F@1}
        and (8|M0)               acc0.0<1>:d   r91.0<1;1,0>:d    r32.7<0;1,0>:d  
(W)     add (1|M0)               r5.7<1>:d     r3.7<0;1,0>:d     131072:d               {I@2}
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   2:w               {$14.src}
(W)     shr (1|M0)               r7.0<1>:ud    r5.7<0;1,0>:ud    18:w               {I@2}
        or (8|M0)                r6.0<1>:d     r6.0<1;1,0>:d     2408:w               {I@2}
(W)     shl (1|M0)               r7.1<1>:d     r7.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r2.1<1>:d     r7.0<0;1,0>:d     3:w               {Compacted}
(W)     add (1|M0)               r8.0<1>:ud    r7.1<0;1,0>:d     1032:w               {I@2}
(W)     add (1|M0)               r13.0<1>:ud   r2.1<0;1,0>:d     1068:w               {I@2}
(W)     send.ugm (1|M0)          r9       r8      null:0  a0.0        0x22108500           {ExBSO,A@2,$15} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$15.src}
(W)     send.ugm (1|M0)          r8       r13     null:0  a0.0        0x22109500           {ExBSO,A@1,$0} // wr:1+0, rd:1; load.ugm.d32x2t.a32.bss[a0.0]
        send.ugm (8|M0)          r90      r6      null:0  a0.0        0x22100500           {ExBSO,$1} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (2|M0)               r18.0<1>:f    r12.0<1;1,0>:f                   {Compacted,$14.dst}
(W)     add (1|M0)               r14.5<1>:f    r18.0<0;1,0>:f    r33.3<0;1,0>:f   {F@1}
(W)     mov (1|M0)               r17.2<1>:f    r9.0<0;1,0>:f                    {Compacted,$15.dst}
(W)     mov (2|M0)               r17.0<1>:f    r8.0<1;1,0>:f                    {Compacted,$0.dst}
(W)     mul (1|M0)               r10.0<1>:f    r3.6<0;1,0>:f     r17.2<0;1,0>:f   {F@2}
(W)     add (1|M0)               r14.4<1>:f    r14.5<0;1,0>:f    r17.0<0;1,0>:f   {F@2}
(W)     and (1|M0)               r10.1<1>:d    r10.0<0;1,0>:d    507904:d               {F@2}
(W)     add (1|M0)               r11.0<1>:d    r10.1<0;1,0>:d    16384:w               {I@1}
(W)     shr (1|M0)               r2.0<1>:ud    r11.0<0;1,0>:ud   15:w               {I@1}
(W)     shl (1|M0)               r2.2<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     shl (1|M0)               r5.7<1>:d     r2.0<0;1,0>:d     3:w               {Compacted}
(W)     add (1|M0)               r14.0<1>:ud   r2.2<0;1,0>:d     1140:w               {I@2}
(W)     add (1|M0)               r15.0<1>:ud   r5.7<0;1,0>:d     1208:w               {I@2}
(W)     send.ugm (1|M0)          r9       r14     null:0  a0.0        0x22108500           {ExBSO,A@1,$2} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r16      r15     null:0  a0.0        0x22109500           {ExBSO,A@1,$3} // wr:1+0, rd:1; load.ugm.d32x2t.a32.bss[a0.0]
(W)     mov (1|M0)               r14.7<1>:f    r9.0<0;1,0>:f                    {Compacted,$2.dst}
(W)     mov (2|M0)               r14.0<1>:f    r16.0<1;1,0>:f                   {Compacted,$3.dst}
(W)     mul (1|M0)               r14.6<1>:f    r10.0<0;1,0>:f    r14.7<0;1,0>:f   {F@2}
(W)     add (1|M0)               r14.3<1>:f    r14.4<0;1,0>:f    r14.0<0;1,0>:f   {F@2}
(W)     add (1|M0)               r14.2<1>:f    r14.6<0;1,0>:f    0xBFB88000:f               {F@2}
(W)     add (1|M0)               r35.5<1>:f    r14.3<0;1,0>:f    r14.2<0;1,0>:f   {F@1}
(W)     shr (1|M0)               r2.0<1>:ud    r35.5<0;1,0>:ud   23:w               {F@1}
(W)     and (1|M0)               r3.6<1>:d     r2.0<0;1,0>:d     255:w               {Compacted,I@1}
        add (8|M0)               r15.0<1>:d    r3.6<0;1,0>:d     r109.0<1;1,0>:d  {Compacted,I@1}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r15.0<1;1,0>:ud   0x109:uw              {I@1}
(f1.0)  goto (8|M0)                          L22024                  L22024                
L21904:
(W)     shr (1|M0)               r2.0<1>:ud    r35.5<0;1,0>:ud   29:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
(W)     and (1|M0)               r3.6<1>:d     r2.0<0;1,0>:d     4:w               {Compacted,I@2}
        sync.nop                             null                             {Compacted,$1.src}
(W)     add (1|M0)               r6.0<1>:ud    r3.6<0;1,0>:d     2396:w               {I@1}
(W)     send.ugm (1|M0)          r7       r6      null:0  a0.0        0x22108500           {ExBSO,A@1,$4} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     mul (1|M0)               r5.7<1>:f     r7.0<0;1,0>:f     r7.0<0;1,0>:f    {Compacted,$4.dst}
        sync.nop                             null                             {Compacted,$1.dst}
        mul (8|M0)               r90.0<1>:f    r90.0<1;1,0>:f    r5.7<0;1,0>:f    {Compacted,F@1}
        goto (8|M0)                          L22024                  L24112                
L22024:
        join (8|M0)                          L23696                                
L22040:
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r15.0<1;1,0>:ud   0xC0:uw             
(~f1.1) goto (8|M0)                          L23696                  L24112                
L22072:
(W)     mul (1|M0)               r11.0<1>:f    r17.3<0;1,0>:f    r17.2<0;1,0>:f  
(W)     add (1|M0)               r2.0<1>:f     r33.3<0;1,0>:f    -r14.5<0;1,0>:f 
(W)     mul (1|M0)               r12.0<1>:f    r11.0<0;1,0>:f    r14.7<0;1,0>:f   {Compacted,F@2}
(W)     add (1|M0)               r3.6<1>:f     r18.0<0;1,0>:f    r2.0<0;1,0>:f    {Compacted,F@2}
(W)     mul (1|M0)               r2.0<1>:f     r12.0<0;1,0>:f    4097.0:f               {F@2}
(W)     add (1|M0)               r3.7<1>:f     r14.5<0;1,0>:f    -r14.4<0;1,0>:f 
(W)     add (1|M0)               r2.1<1>:f     r2.0<0;1,0>:f     -r12.0<0;1,0>:f  {Compacted,F@2}
(W)     add (1|M0)               r6.0<1>:f     r14.4<0;1,0>:f    -r14.3<0;1,0>:f  {$1.src}
(W)     add (1|M0)               r12.1<1>:f    r2.0<0;1,0>:f     -r2.1<0;1,0>:f   {F@2}
(W)     add (1|M0)               r5.7<1>:f     r17.0<0;1,0>:f    r3.7<0;1,0>:f   
(W)     add (1|M0)               r7.0<1>:f     r14.0<0;1,0>:f    r6.0<0;1,0>:f    {Compacted,F@3}
(W)     mul (1|M0)               r6.0<1>:f     r33.2<0;1,0>:f    r12.1<0;1,0>:f   {F@3}
(W)     add (1|M0)               r13.0<1>:f    r12.0<0;1,0>:f    -r12.1<0;1,0>:f  {Compacted}
(W)     mul (1|M0)               r3.7<1>:f     r33.1<0;1,0>:f    r12.1<0;1,0>:f  
(W)     add (1|M0)               r7.1<1>:f     r3.6<0;1,0>:f     r5.7<0;1,0>:f    {F@5}
(W)     add (1|M0)               r3.6<1>:f     r6.0<0;1,0>:f     -r14.6<0;1,0>:f  {F@4}
(W)     add (1|M0)               r8.0<1>:f     r7.1<0;1,0>:f     r7.0<0;1,0>:f    {Compacted,F@2}
(W)     add (1|M0)               r5.7<1>:f     r3.7<0;1,0>:f     r3.6<0;1,0>:f    {F@2}
(W)     mul (1|M0)               r7.0<1>:f     r33.2<0;1,0>:f    r13.0<0;1,0>:f   {Compacted}
(W)     mul (1|M0)               r8.1<1>:f     r33.1<0;1,0>:f    r13.0<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r9.0<1>:f     r18.1<0;1,0>:f    r8.0<0;1,0>:f    {Compacted,F@4}
(W)     add (1|M0)               r8.0<1>:f     r7.0<0;1,0>:f     r5.7<0;1,0>:f    {Compacted,F@3}
(W)     add (1|M0)               r10.0<1>:f    r17.1<0;1,0>:f    r9.0<0;1,0>:f    {Compacted,F@2}
(W)     add (1|M0)               r9.1<1>:f     r8.1<0;1,0>:f     r8.0<0;1,0>:f    {Compacted,F@2}
(W)     add (1|M0)               r35.4<1>:f    r14.1<0;1,0>:f    r10.0<0;1,0>:f   {F@2}
(W)     add (1|M0)               r9.5<1>:f     r14.2<0;1,0>:f    r9.1<0;1,0>:f    {F@2}
(W)     add (1|M0)               r9.0<1>:f     r14.3<0;1,0>:f    -r35.5<0;1,0>:f 
(W)     mul (1|M0)               r2.0<1>:f     r9.5<0;1,0>:f     0x3DAB1EA1:f               {F@2}
(W)     add (1|M0)               r9.4<1>:f     r14.2<0;1,0>:f    r9.0<0;1,0>:f    {F@2}
(W)     add (1|M0)               r9.2<1>:f     -r2.0<0;1,0>:f    0x3E246F69:f               {F@2}
(W)     add (1|M0)               r7.0<1>:f     r9.4<0;1,0>:f     r9.1<0;1,0>:f    {F@2}
(W)     mul (1|M0)               r6.0<1>:f     r9.5<0;1,0>:f     r9.2<0;1,0>:f    {F@2}
(W)     add (1|M0)               r7.4<1>:f     r35.4<0;1,0>:f    r7.0<0;1,0>:f    {F@2}
(W)     add (1|M0)               r10.0<1>:f    r6.0<0;1,0>:f     0xBEB1C35D:f               {F@2}
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
(W)     mul (1|M0)               r3.6<1>:f     r9.5<0;1,0>:f     r10.0<0;1,0>:f   {F@1}
(W)     add (1|M0)               r11.0<1>:f    r3.6<0;1,0>:f     8.941205e-04:f               {F@1}
(W)     mul (1|M0)               r7.1<1>:f     r9.5<0;1,0>:f     r11.0<0;1,0>:f   {F@1}
(W)     add (1|M0)               r7.5<1>:f     r35.5<0;1,0>:f    r7.1<0;1,0>:f    {F@1}
(W)     add (1|M0)               r8.1<1>:f     r7.4<0;1,0>:f     r7.5<0;1,0>:f    {F@1}
(W)     add (1|M0)               r5.7<1>:f     r35.5<0;1,0>:f    -r7.5<0;1,0>:f  
(W)     mul (1|M0)               r6.1<1>:f     r8.1<0;1,0>:f     4097.0:f               {F@2}
(W)     add (1|M0)               r2.0<1>:f     r7.5<0;1,0>:f     -r8.1<0;1,0>:f  
(W)     add (1|M0)               r3.6<1>:f     r6.1<0;1,0>:f     -r8.1<0;1,0>:f   {F@2}
(W)     add (1|M0)               r8.0<1>:f     r7.1<0;1,0>:f     r5.7<0;1,0>:f   
(W)     add (1|M0)               r10.0<1>:f    r6.1<0;1,0>:f     -r3.6<0;1,0>:f   {F@2}
(W)     add (1|M0)               r8.2<1>:f     r7.4<0;1,0>:f     r2.0<0;1,0>:f   
        mul (8|M0)               acc0.0<1>:f   r117.0<1;1,0>:f   r10.0<0;1,0>:f   {Compacted,F@2}
(W)     add (1|M0)               r6.0<1>:f     r8.0<0;1,0>:f     r8.2<0;1,0>:f    {Compacted,F@2}
        add (8|M0)               r7.0<1>:f     acc0.0<1;1,0>:f   98304.0:f               {Compacted}
        mul (8|M0)               r2.0<1>:f     r101.0<1;1,0>:f   r6.0<0;1,0>:f    {Compacted,F@2}
        shl (8|M0)               r6.0<1>:d     r7.0<1;1,0>:d     3:w               {Compacted,A@1}
(W)     add (1|M0)               r9.0<1>:f     r8.1<0;1,0>:f     -r10.0<0;1,0>:f  {Compacted}
        and (8|M0)               acc2.0<1>:d   r6.0<1;1,0>:d     1016:w               {Compacted,I@1}
        mul (8|M0)               acc1.0<1>:f   r48.0<1;1,0>:f    r9.0<0;1,0>:f    {Compacted,F@1}
        add (8|M0)               r6.0<1>:d     acc2.0<1;1,0>:d   1344:w              
        mul (8|M0)               acc2.0<1>:f   r117.0<1;1,0>:f   r9.0<0;1,0>:f    {Compacted,A@1}
        send.ugm (8|M0)          r92      r6      null:0  a0.0        0x22201500           {ExBSO,$5} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        mul (8|M0)               acc3.0<1>:f   r48.0<1;1,0>:f    r10.0<0;1,0>:f   {Compacted}
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   acc2.0<1;1,0>:f 
        add (8|M0)               acc2.0<1>:f   r7.0<1;1,0>:f     -98304.0:f               {Compacted}
        add (8|M0)               acc1.0<1>:f   acc3.0<1;1,0>:f   acc1.0<1;1,0>:f 
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -acc2.0<1;1,0>:f
        add (8|M0)               acc1.0<1>:f   r2.0<1;1,0>:f     acc1.0<1;1,0>:f 
        shl (8|M0)               r16.0<1>:d    r7.0<1;1,0>:d     10:w               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        asr (8|M0)               r64.0<1>:d    r16.0<1;1,0>:d    17:w               {Compacted,I@1}
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   5.550411e-02:f              
        add (8|M0)               r8.0<1>:f     acc1.0<1;1,0>:f   2.402265e-01:f              
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   r8.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r8.0<1>:f     acc1.0<1;1,0>:f   6.931472e-01:f              
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r8.0<1;1,0>:f    {Compacted,F@1}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r92.0<1;1,0>:f   {Compacted,$5.dst}
        add (8|M0)               r112.0<1>:f   acc0.0<1;1,0>:f   r93.0<1;1,0>:f   {Compacted}
        add (8|M0)               r53.0<1>:f    r92.0<1;1,0>:f    r112.0<1;1,0>:f  {Compacted,F@1}
        shr (8|M0)               r2.0<1>:ud    r53.0<1;1,0>:ud   23:w               {F@1}
        and (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     255:w               {Compacted,I@1}
        add (8|M0)               r102.0<1>:d   acc0.0<1;1,0>:d   r64.0<1;1,0>:d  
        cmp (8|M0)    (lt)f1.0   null<1>:d     r102.0<1;1,0>:d   255:w               {I@1}
(f1.0)  goto (8|M0)                          L23128                  L23128                
L23104:
        mul (8|M0)               r90.0<1>:f    r90.0<1;1,0>:f    inf:f               {Compacted,$1.dst}
        goto (8|M0)                          L23128                  L24112                
L23128:
        join (8|M0)                          L23696                                
L23144:
        cmp (8|M0)    (gt)f1.1   null<1>:d     r102.0<1;1,0>:d   0:w              
(f1.1)  goto (8|M0)                          L23624                  L23624                
L23176:
        cmp (8|M0)    (gt)f1.0   null<1>:d     r102.0<1;1,0>:d   -10:w              
(f1.0)  goto (8|M0)                          L23384                  L23384                
L23208:
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r102.0<1;1,0>:ud  0xFFFFFFDF:ud             
(f1.1)  goto (8|M0)                          L23272                  L23272                
L23240:
        sync.nop                             null                             {Compacted,$1.dst}
        mul (8|M0)               r90.0<1>:f    r90.0<1;1,0>:f    0.0:f               {Compacted,F@1}
        goto (8|M0)                          L23272                  L24112                
L23272:
        join (8|M0)                          L23384                                
L23288:
        shl (8|M0)               r6.0<1>:d     r64.0<1;1,0>:d    23:w               {Compacted}
        sync.nop                             null                             {Compacted,$1.dst}
        mul (8|M0)               acc0.0<1>:f   r90.0<1;1,0>:f    5.421011e-20:f               {Compacted,F@1}
        add (8|M0)               acc2.0<1>:d   r6.0<1;1,0>:d     1602224128:d               {I@1}
        and (8|M0)               r6.0<1>:d     acc2.0<1;1,0>:d   2139095040:d              
        mul (8|M0)               r7.0<1>:f     r53.0<1;1,0>:f    r6.0<1;1,0>:f    {Compacted,I@1}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r90.0<1>:f    acc0.0<1;1,0>:f   0.0:f               {Compacted}
        goto (8|M0)                          L23384                  L24112                
L23384:
        join (8|M0)                          L23624                                
L23400:
        mul (8|M0)               acc0.0<1>:f   r53.0<1;1,0>:f    4097.0:f              
        shl (8|M0)               r7.0<1>:d     r64.0<1;1,0>:d    23:w               {Compacted,F@3}
        add (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   -r53.0<1;1,0>:f  {Compacted}
        add (8|M0)               acc2.0<1>:d   r7.0<1;1,0>:d     1602224128:d               {I@1}
        add (8|M0)               r10.0<1>:f    r92.0<1;1,0>:f    -r53.0<1;1,0>:f  {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -acc1.0<1;1,0>:f
        and (8|M0)               r7.0<1>:d     acc2.0<1;1,0>:d   2139095040:d              
        add (8|M0)               acc1.0<1>:f   r112.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted,F@2}
        mul (8|M0)               acc2.0<1>:f   acc0.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,I@1}
        add (8|M0)               acc0.0<1>:f   r53.0<1;1,0>:f    -acc0.0<1;1,0>:f
        mul (8|M0)               r9.0<1>:f     r90.0<1;1,0>:f    5.421011e-20:f               {Compacted,$1.dst}
        add (8|M0)               acc0.0<1>:f   acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mul (8|M0)               acc1.0<1>:f   r9.0<1;1,0>:f     acc2.0<1;1,0>:f  {F@2}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
        mul (8|M0)               acc0.0<1>:f   r9.0<1;1,0>:f     acc0.0<1;1,0>:f 
        add (8|M0)               acc0.0<1>:f   acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        add (8|M0)               r90.0<1>:f    acc0.0<1;1,0>:f   0.0:f               {Compacted}
        goto (8|M0)                          L23624                  L24112                
L23624:
        join (8|M0)                          L23696                                
L23640:
        shl (8|M0)               r8.0<1>:d     r102.0<1;1,0>:d   23:w               {Compacted}
        bfn.0xEA (8|M0)          r8.0<1>:ud    r8.0<1;0>:ud      r53.0<1;0>:ud     r32.5<0>:ud      {I@1} // s0|s1&s2
        sync.nop                             null                             {Compacted,$1.dst}
        mul (8|M0)               r90.0<1>:f    r90.0<1;1,0>:f    r8.0<1;1,0>:f    {Compacted,A@1}
        goto (8|M0)                          L23696                  L24112                
L23696:
        join (8|M0)                          L23736                                
L23712:
        mov (8|M0)               r90.0<1>:f    qnan(0x0):f                               {Compacted,$1.dst}
        goto (8|M0)                          L23736                  L24112                
L23736:
        join (8|M0)                          L23992                                
L23752:
(W)     mov (1|M0)               f1.0<1>:uw    r35.5<0;1,0>:uw                 
(f1.0)  goto (8|M0)                          L23952                  L23952                
L23784:
        and (8|M0)               acc0.0<1>:d   r91.0<1;1,0>:d    r32.7<0;1,0>:d  
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   2:w               {$1.src}
(W)     mov (1|M0)               f1.1<1>:uw    r35.6<0;1,0>:uw                 
        or (8|M0)                r6.0<1>:d     r6.0<1;1,0>:d     2408:w               {I@2}
        mul (8|M0)               r2.0<1>:f     r32.6<0;1,0>:f    r101.0<1;1,0>:f  {Compacted}
        sync.nop                             null                             {Compacted,I@1}
        send.ugm (8|M0)          r7       r6      null:0  a0.0        0x22100500           {ExBSO,$6} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(f1.1)  mov (8|M0)               r2.0<1>:f     inf:f                              
        sync.allwr                           ($1,$6)                
        mul (8|M0)               r90.0<1>:f    r2.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,F@1}
        goto (8|M0)                          L23952                  L24112                
L23952:
        join (8|M0)                          L23992                                
L23968:
        mov (8|M0)               r90.0<1>:f    0.0:f                               {Compacted,$1.dst}
        goto (8|M0)                          L23992                  L24112                
L23992:
        join (8|M0)                          L24080                                
L24008:
        shl (8|M0)               r2.0<1>:d     r91.0<1;1,0>:d    2:w               {Compacted,F@2}
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        or (8|M0)                r2.0<1>:d     r2.0<1;1,0>:d     2408:w               {I@2}
        send.ugm (8|M0)          r90      r2      null:0  a0.0        0x22100500           {ExBSO,A@1,$1} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        goto (8|M0)                          L24080                  L24112                
L24080:
        join (8|M0)                          L24112                                
L24096:
        mov (8|M0)               r90.0<1>:f    0x3F7FFFFF:f                               {$1.dst}
L24112:
        join (8|M0)                          L24128                                
L24128:
        sync.nop                             null                             {Compacted,$1.dst}
        and (8|M0)    (eq)f1.1   r2.0<1>:d     r90.0<1;1,0>:d    2139095040:d               {F@1}
(W)     mov (1|M0)               r3.6<1>:f     0x4F800000:f                               {Compacted}
(W)     mov (1|M0)               r5.14<1>:hf   0x1:hf                             
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r2.0<1;1,0>:ud    0x64000000:ud              {I@1}
(f1.1)  sel (8|M0)               r6.0<1>:f     r3.6<0;1,0>:f     1.0:f               {F@2}
        cmp (8|M0)    (eq)f1.1   null<1>:d     r2.0<1;1,0>:d     0:w               {F@1}
(f1.0)  mov (8|M0)               r6.0<1>:f     0x2F800000:f                              
        and (8|M0)    (eq)f1.0   null<1>:d     r90.0<1;1,0>:d    8388607:d               {F@1}
(f1.1)  sel (8|M0)               r8.0<1>:uw    r5.14<0;1,0>:uw   0x0:uw             
        mul (8|M0)               r7.0<1>:f     r90.0<1;1,0>:f    r6.0<1;1,0>:f    {Compacted}
(f1.0)  sel (8|M0)               r9.0<1>:uw    r5.14<0;1,0>:uw   0x0:uw             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r7.0<1>:f     r7.0<1;1,0>:f                    {$7}
        or (8|M0)     (ne)f1.1   null<1>:uw    r8.0<1;1,0>:uw    r9.0<1;1,0>:uw   {I@1}
(W)     shl (1|M0) r8.0<1>:ud r58.1<0;1,0>:ud 8:w {A@1}
(W)     add (1|M0) r8.0<1>:ud r8.0<0;1,0>:ud 64:uw {A@1}
(W)     send.ugm (1|M0) r1 r8 null:0 a0.2 0x2210C500 {ExBSO,A@1,$15}
        sync.nop null {$15.dst}
        mul (8|M0) acc0.0<1>:f r7.0<1;1,0>:f r1.0<1;1,0>:f {$7.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r6.0<1;1,0>:f    {Compacted}
(W)     not (1|M0)               f1.1<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     r1.0<1;1,0>:f     r90.0<1;1,0>:f  {I@1}
(~f1.1) sel (8|M0)               r119.0<1>:f   acc0.0<1;1,0>:f   1.0:f              
        cmp (8|M0)    (gt)f1.1   null<1>:f     (abs)r119.0<1;1,0>:f  10000.0:f           {F@1}
        mov (8|M0)               r43.0<1>:f    (abs)r119.0<1;1,0>:f             {Compacted}
(f1.1)  goto (8|M0)                          L24808                  L24808                
L24432:
        add (8|M0)               acc0.0<1>:f   r119.0<1;1,0>:f   0x3FC90FDB:f              
        mad (8|M0)               r12.0<1>:f    r29.0<0;0>:f      (abs)r119.0<1;0>:f  r29.1<0>:f    
        mad (8|M0)               r8.0<1>:f     r29.0<0;0>:f      acc0.0<1;0>:f     r29.1<0>:f       {Compacted}
        shl (8|M0)               r10.0<1>:d    r12.0<1;1,0>:d    31:w               {Compacted,F@2}
        shl (8|M0)               r6.0<1>:d     r8.0<1;1,0>:d     31:w               {Compacted,F@1}
        add (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     0xCB400000:f               {Compacted}
        add (8|M0)               acc1.0<1>:f   r12.0<1;1,0>:f    0xCB400000:f               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -0.5:f               {Compacted}
        mad (8|M0)               acc2.0<1>:f   (abs)r119.0<1;0>:f  acc1.0<1;0>:f   r29.2<0>:f      
        mad (8|M0)               acc3.0<1>:f   r119.0<1;0>:f     acc0.0<1;0>:f     r29.2<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     acc0.0<1;0>:f     r29.3<0>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     acc0.0<1;0>:f     r29.4<0>:f      
        mad (8|M0)               r7.0<1>:f     acc3.0<1;0>:f     acc0.0<1;0>:f     r29.5<0>:f      
        mad (8|M0)               acc0.0<1>:f   acc2.0<1;0>:f     acc1.0<1;0>:f     r29.3<0>:f      
        mul (8|M0)               r9.0<1>:f     r7.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,F@2}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r29.4<0>:f      
        xor (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     r7.0<1;1,0>:d    {Compacted,I@1}
        mad (8|M0)               acc2.0<1>:f   r29.6<0;0>:f      r9.0<1;0>:f       r29.7<0>:f       {F@2}
        mad (8|M0)               r7.0<1>:f     acc0.0<1;0>:f     acc1.0<1;0>:f     r29.5<0>:f       {I@1}
        mad (8|M0)               acc0.0<1>:f   r30.0<0;0>:f      acc2.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               r13.0<1>:f    r7.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,F@2}
        mad (8|M0)               acc0.0<1>:f   r30.1<0;0>:f      acc0.0<1;0>:f     r9.0<1>:f        {Compacted}
        mad (8|M0)               acc1.0<1>:f   r29.6<0;0>:f      r13.0<1;0>:f      r29.7<0>:f       {F@2}
        mul (8|M0)               acc0.0<1>:f   r9.0<1;1,0>:f     acc0.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   r30.0<0;0>:f      acc1.0<1;0>:f     r13.0<1>:f       {Compacted}
        mad (8|M0)               r73.0<1>:f    r6.0<1;0>:f       acc0.0<1;0>:f     r6.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r30.1<0;0>:f      acc1.0<1;0>:f     r13.0<1>:f       {Compacted}
        xor (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    r7.0<1;1,0>:d    {Compacted}
        mul (8|M0)               acc0.0<1>:f   r13.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (8|M0)               r8.0<1>:f     r10.0<1;0>:f      acc0.0<1;0>:f     r10.0<1>:f       {Compacted,I@1}
        bfn.0x78 (8|M0)          r72.0<1>:ud   r119.0<1;0>:ud    r32.4<0;0>:ud     r8.0<1>:ud       {F@1} // (~s0|~s1)^~s2
        goto (8|M0)                          L24808                  L27872                
L24808:
        join (8|M0)                          L27872                                
L24824:
        bfn.0xF8 (8|M0)          r2.0<1>:ud    r43.0<1;0>:ud     r32.3<0;0>:ud     r30.2<0>:ud      // s0&s1|s2
        shr (8|M0)               r8.0<1>:ud    r43.0<1;1,0>:ud   23:w              
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x63AB:uw              {I@2}
        mach (8|M0)              r6.0<1>:d     r2.0<1;1,0>:d     -28220501:d              
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x63AB:uw             
        mach (8|M0)              r7.0<1>:d     r2.0<1;1,0>:ud    0xFE5163AB:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x9041:uw             
        mach (8|M0)              r9.0<1>:d     r2.0<1;1,0>:d     1011060801:d              
(W)     mov (1|M0)               r3.12<1>:hf   -qnan(0x1E0):hf                             
        addc (8|M0)              r10.0<1>:ud   r9.0<1;1,0>:ud    r7.0<1;1,0>:ud   {AccWrEn,Compacted,I@1}
        mov (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x9041:uw             
        mach (8|M0)              r12.0<1>:d    r2.0<1;1,0>:ud    0x3C439041:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x9599:uw             
        add (8|M0)               r13.0<1>:d    r12.0<1;1,0>:d    r11.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r14.0<1>:d    r2.0<1;1,0>:d     -614296167:d              
        addc (8|M0)              r15.0<1>:ud   r13.0<1;1,0>:ud   r14.0<1;1,0>:ud  {AccWrEn,Compacted,I@1}
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x9599:uw             
        mach (8|M0)              r17.0<1>:d    r2.0<1;1,0>:ud    0xDB629599:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0xDDC0:uw             
        add (8|M0)               r18.0<1>:d    r17.0<1;1,0>:d    r16.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r7.0<1>:d     r2.0<1;1,0>:d     -181084736:d              
        add (8|M0)               r16.0<1>:d    -r8.0<1;1,0>:d    24:w               {Compacted}
        addc (8|M0)              r19.0<1>:ud   r18.0<1;1,0>:ud   r7.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        and (8|M0)               r16.0<1>:d    r16.0<1;1,0>:d    31:w               {Compacted,I@2}
        mov (8|M0)               r20.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0xDDC0:uw             
        mach (8|M0)              r9.0<1>:d     r2.0<1;1,0>:ud    0xF534DDC0:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x57D1:uw             
        add (8|M0)               r12.0<1>:d    r9.0<1;1,0>:d     r20.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r13.0<1>:d    r2.0<1;1,0>:d     -64530479:d              
        addc (8|M0)              r21.0<1>:ud   r12.0<1;1,0>:ud   r13.0<1;1,0>:ud  {AccWrEn,Compacted,I@1}
        mov (8|M0)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x57D1:uw             
        mach (8|M0)              r14.0<1>:d    r2.0<1;1,0>:ud    0xFC2757D1:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x1529:uw             
        add (8|M0)               r17.0<1>:d    r14.0<1;1,0>:d    r22.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r7.0<1>:d     r2.0<1;1,0>:d     1313084713:d              
        addc (8|M0)              r23.0<1>:ud   r17.0<1;1,0>:ud   r7.0<1;1,0>:ud   {AccWrEn,Compacted,I@1}
        add (8|M0)               r17.0<1>:d    r8.0<1;1,0>:d     -120:w               {Compacted}
        mov (8|M0)               r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x1529:uw             
        mach (8|M0)              r9.0<1>:d     r2.0<1;1,0>:ud    0x4E441529:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x836E:uw             
        add (8|M0)               r18.0<1>:d    r9.0<1;1,0>:d     r24.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r12.0<1>:d    r2.0<1;1,0>:d     -1560706194:d              
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r17.0<1;1,0>:ud   0x1F:uw             
        addc (8|M0)              r25.0<1>:ud   r18.0<1;1,0>:ud   r12.0<1;1,0>:ud  {AccWrEn,Compacted,I@2}
        and (8|M0)               r20.0<1>:d    r17.0<1;1,0>:d    31:w               {Compacted}
        mov (8|M0)               r26.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x836E:uw             
        mach (8|M0)              r13.0<1>:d    r2.0<1;1,0>:ud    0xA2F9836E:ud              {AccWrEn}
(f1.0)  sel (8|M0)               acc2.0<1>:d   r3.12<0;1,0>:w    0:w               {F@1}
        add (8|M0)               r14.0<1>:d    r13.0<1;1,0>:d    r26.0<1;1,0>:d   {Compacted,I@2}
        add3 (8|M0)              r13.0<1>:d    acc2.0<1;0>:d     r8.0<1;0>:d       -120:w              
(f1.0)  sel (8|M0)               r27.0<1>:d    r19.0<1;1,0>:d    r21.0<1;1,0>:d  
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r13.0<1;1,0>:ud   0x1F:uw              {I@2}
(f1.0)  sel (8|M0)               r28.0<1>:d    r15.0<1;1,0>:d    r19.0<1;1,0>:d  
(f1.0)  sel (8|M0)               r18.0<1>:d    r6.0<1;1,0>:d     r10.0<1;1,0>:d  
(f1.0)  sel (8|M0)               r7.0<1>:d     r23.0<1;1,0>:d    r25.0<1;1,0>:d  
(f1.1)  sel (8|M0)               r19.0<1>:d    r3.12<0;1,0>:w    0:w              
(f1.0)  sel (8|M0)               r9.0<1>:d     r21.0<1;1,0>:d    r23.0<1;1,0>:d  
        add3 (8|M0)              r6.0<1>:d     r19.0<1;0>:d      acc2.0<1;0>:d     r17.0<1>:d       {I@2}
(f1.0)  sel (8|M0)               acc2.0<1>:d   r10.0<1;1,0>:d    r15.0<1;1,0>:d  
(f1.0)  mov (8|M0)               r14.0<1>:f    r25.0<1;1,0>:f                  
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r6.0<1;1,0>:ud    0x1F:uw              {A@1}
(f1.1)  mov (8|M0)               r14.0<1>:f    r7.0<1;1,0>:f                   
(f1.1)  mov (8|M0)               r7.0<1>:f     r9.0<1;1,0>:f                   
(f1.1)  mov (8|M0)               r9.0<1>:f     r27.0<1;1,0>:f                  
(f1.0)  sel (8|M0)               r10.0<1>:d    r3.12<0;1,0>:w    0:w              
(f1.1)  mov (8|M0)               r27.0<1>:f    r28.0<1;1,0>:f                  
(f1.1)  mov (8|M0)               r28.0<1>:d    acc2.0<1;1,0>:d                  {F@1}
        add3 (8|M0)              r10.0<1>:d    r10.0<1;0>:d      r19.0<1;0>:d      r13.0<1>:d       {I@2}
(~f1.1) mov (8|M0)               r18.0<1>:d    acc2.0<1;1,0>:d                 
(f1.0)  mov (8|M0)               r14.0<1>:f    r7.0<1;1,0>:f                   
(~f1.0) mov (8|M0)               r18.0<1>:f    r28.0<1;1,0>:f                   {A@1}
(f1.0)  mov (8|M0)               r7.0<1>:f     r9.0<1;1,0>:f                   
(f1.0)  mov (8|M0)               r9.0<1>:f     r27.0<1;1,0>:f                  
(f1.0)  mov (8|M0)               r27.0<1>:f    r28.0<1;1,0>:f                  
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r10.0<1;1,0>:ud   0x1F:uw              {F@1}
(W)     mov (1|M0)               r17.0<1>:f    0.5:f                               {Compacted}
(f1.0)  sel (8|M0)               r11.0<1>:d    r7.0<1;1,0>:d     r14.0<1;1,0>:d  
(f1.0)  sel (8|M0)               r12.0<1>:d    r9.0<1;1,0>:d     r7.0<1;1,0>:d   
(f1.0)  sel (8|M0)               r15.0<1>:d    r3.12<0;1,0>:w    0:w              
(f1.0)  sel (8|M0)               r2.0<1>:d     r27.0<1;1,0>:d    r9.0<1;1,0>:d   
(f1.0)  sel (8|M0)               r6.0<1>:d     r18.0<1;1,0>:d    r27.0<1;1,0>:d  
        shl (8|M0)               r21.0<1>:d    r11.0<1;1,0>:d    r20.0<1;1,0>:d   {Compacted,I@5}
        shr (8|M0)               r22.0<1>:ud   r12.0<1;1,0>:ud   r16.0<1;1,0>:d   {I@5}
        cmp (8|M0)    (eq)f1.0   null<1>:d     r15.0<1;1,0>:d    -r10.0<1;1,0>:d  {I@5}
        or (8|M0)                r21.0<1>:d    r21.0<1;1,0>:d    r22.0<1;1,0>:d   {Compacted,I@2}
        shl (8|M0)               r13.0<1>:d    r12.0<1;1,0>:d    r20.0<1;1,0>:d   {Compacted}
        shr (8|M0)               r14.0<1>:ud   r2.0<1;1,0>:ud    r16.0<1;1,0>:d  
(f1.0)  sel (8|M0)               r7.0<1>:d     r11.0<1;1,0>:d    r21.0<1;1,0>:d   {I@3}
        shr (8|M0)               r16.0<1>:ud   r6.0<1;1,0>:ud    r16.0<1;1,0>:d  
        shr (8|M0)               r8.0<1>:ud    r7.0<1;1,0>:ud    29:w               {I@2}
        or (8|M0)                r13.0<1>:d    r13.0<1;1,0>:d    r14.0<1;1,0>:d   {Compacted}
(f1.0)  mov (8|M0)               r13.0<1>:f    r12.0<1;1,0>:f                   {I@1}
        and (8|M0)               r6.0<1>:d     r8.0<1;1,0>:d     1:w               {Compacted}
        shl (8|M0)               r9.0<1>:d     r7.0<1;1,0>:d     2:w               {Compacted}
        shr (8|M0)               acc2.0<1>:ud  r13.0<1;1,0>:ud   30:w               {F@1}
        mov (8|M0)               r24.0<1>:d    -r6.0<1;1,0>:d                   {I@3}
        shl (8|M0)               r20.0<1>:d    r2.0<1;1,0>:d     r20.0<1;1,0>:d   {Compacted}
        bfn.0x1E (8|M0)          r14.0<1>:ud   r9.0<1;0>:ud      acc2.0<1;0>:ud    r24.0<1>:ud      {I@2} // (s0|s1)^s2
        or (8|M0)                r20.0<1>:d    r20.0<1;1,0>:d    r16.0<1;1,0>:d   {Compacted,I@2}
(f1.0)  mov (8|M0)               r20.0<1>:f    r2.0<1;1,0>:f                    {I@1}
        lzd (8|M0)               r2.0<1>:ud    r14.0<1;1,0>:ud                  {F@1}
        shl (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    2:w               {Compacted}
        shr (8|M0)               acc2.0<1>:ud  r20.0<1;1,0>:ud   30:w              
        add (8|M0)               r12.0<1>:d    r2.0<1;1,0>:d     1:w               {Compacted,I@3}
        shl (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    2:w               {Compacted}
        bfn.0x78 (8|M0)          r15.0<1>:ud   r2.0<1;0>:ud      r30.3<0;0>:ud     r30.3<0>:ud      // (~s0|~s1)^~s2
        bfn.0x1E (8|M0)          r11.0<1>:ud   r13.0<1;0>:ud     acc2.0<1;0>:ud    r24.0<1>:ud      {I@5} // (s0|s1)^s2
        and (8|M0)               acc2.0<1>:d   r12.0<1;1,0>:d    31:w               {Compacted,I@4}
        xor (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    r24.0<1;1,0>:d   {Compacted,I@4}
        shr (8|M0)               r16.0<1>:ud   r11.0<1;1,0>:ud   r15.0<1;1,0>:d   {I@3}
        shl (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    acc2.0<1;1,0>:d 
        shl (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    acc2.0<1;1,0>:d 
        shr (8|M0)               r20.0<1>:ud   r20.0<1;1,0>:ud   r15.0<1;1,0>:d   {I@4}
        shl (8|M0)               r10.0<1>:d    r8.0<1;1,0>:d     31:w               {Compacted}
        or (8|M0)                r14.0<1>:d    r14.0<1;1,0>:d    r16.0<1;1,0>:d   {Compacted,I@4}
        or (8|M0)                r8.0<1>:d     r11.0<1;1,0>:d    r20.0<1;1,0>:d   {Compacted,I@3}
        shr (8|M0)               r13.0<1>:ud   r14.0<1;1,0>:ud   9:w               {I@2}
        shl (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    23:w               {Compacted}
        shr (8|M0)               r18.0<1>:ud   r8.0<1;1,0>:ud    9:w               {I@3}
        shl (8|M0)               r9.0<1>:d     r2.0<1;1,0>:d     23:w               {Compacted}
        or (8|M0)                r14.0<1>:d    r14.0<1;1,0>:d    r18.0<1;1,0>:d   {Compacted,I@2}
        add (8|M0)               acc2.0<1>:d   r13.0<1;1,0>:d    -r9.0<1;1,0>:d   {I@2}
        lzd (8|M0)               r16.0<1>:ud   r14.0<1;1,0>:ud                  {I@2}
        add3 (8|M0)              r21.0<1>:d    acc2.0<1;0>:d     r10.0<1;0>:d      r17.0<0>:d      
        add (8|M0)               acc2.0<1>:d   r16.0<1;1,0>:d    1:w               {Compacted,I@2}
        bfn.0x78 (8|M0)          r11.0<1>:ud   r16.0<1;0>:ud     r30.3<0;0>:ud     r30.3<0>:ud      // (~s0|~s1)^~s2
        and (8|M0)               acc2.0<1>:d   acc2.0<1;1,0>:d   31:w              
        shr (8|M0)               r11.0<1>:ud   r8.0<1;1,0>:ud    r11.0<1;1,0>:d   {I@2}
        shl (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    acc2.0<1;1,0>:d 
        add3 (8|M0)              r19.0<1>:d    r2.0<1;0>:d       r16.0<1;0>:d      1:w              
        or (8|M0)                r14.0<1>:d    r14.0<1;1,0>:d    r11.0<1;1,0>:d   {Compacted,I@2}
(W)     mov (1|M0)               r9.0<1>:f     -4.056482e+31:f                               {Compacted}
        mul (8|M0)               acc2.0<1>:f   r21.0<1;1,0>:f    0x3FC90FDA:f              
        shl (8|M0)               r19.0<1>:d    r19.0<1;1,0>:d    23:w               {Compacted,I@2}
        shr (8|M0)               r14.0<1>:ud   r14.0<1;1,0>:ud   9:w               {I@2}
(W)     mov (1|M0)               r13.0<1>:f    1.0:f                               {Compacted}
        mad (8|M0)               acc3.0<1>:f   -acc2.0<1;0>:f    r21.0<1;0>:f      r30.5<0>:f      
        add3 (8|M0)              r14.0<1>:d    r14.0<1;0>:d      -r19.0<1;0>:d     r9.0<0>:d        {A@1}
        shr (8|M0)               r2.0<1>:ud    r7.0<1;1,0>:ud    30:w              
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r21.0<1;0>:f      r30.4<0>:f       {Compacted}
        add3 (8|M0)              r17.0<1>:d    r14.0<1;0>:d      r10.0<1;0>:d      r13.0<0>:d       {A@2}
        add (8|M0)               r126.0<1>:d   r6.0<1;1,0>:d     r2.0<1;1,0>:d    {Compacted,I@2}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r17.0<1;0>:f      r30.5<0>:f       {Compacted,I@2}
        and (8|M0)    (eq)f1.0   null<1>:d     r126.0<1;1,0>:d   1:w               {I@1}
        add (8|M0)               r106.0<1>:f   acc2.0<1;1,0>:f   acc3.0<1;1,0>:f 
        add (8|M0)               acc2.0<1>:f   r106.0<1;1,0>:f   -acc2.0<1;1,0>:f {F@1}
        mul (8|M0)               r38.0<1>:f    r106.0<1;1,0>:f   r106.0<1;1,0>:f  {Compacted}
(W)     mov (1|M0)               r3.12<1>:uw   f1.0<0;1,0>:uw                   {Compacted}
        add (8|M0)               r74.0<1>:f    acc3.0<1;1,0>:f   -acc2.0<1;1,0>:f
(f1.0)  goto (8|M0)                          L27048                  L27048                
L26904:
        mad (8|M0)               acc0.0<1>:f   r30.6<0;0>:f      r38.0<1;0>:f      r30.7<0>:f       {F@2}
        mul (8|M0)               acc1.0<1>:f   r106.0<1;1,0>:f   r38.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   r31.0<0;0>:f      acc0.0<1;0>:f     r38.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r31.1<0;0>:f      acc0.0<1;0>:f     r38.0<1>:f       {Compacted}
        mad (8|M0)               r16.0<1>:f    r31.2<0;0>:f      acc0.0<1;0>:f     r38.0<1>:f       {Compacted}
        mul (8|M0)               acc0.0<1>:f   r16.0<1;1,0>:f    -acc1.0<1;1,0>:f {F@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r74.0<1;0>:f      r32.2<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   -r74.0<1;0>:f     acc0.0<1;0>:f     r38.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r31.3<0>:f      
        add (8|M0)               acc0.0<1>:f   r106.0<1;1,0>:f   -acc0.0<1;1,0>:f
        mov (8|M0)               r107.0<1>:f   -acc0.0<1;1,0>:f                 {Compacted}
        goto (8|M0)                          L27048                  L27304                
L27048:
        join (8|M0)                          L27304                                
L27064:
        mad (8|M0)               acc0.0<1>:f   r31.4<0;0>:f      r38.0<1;0>:f      r31.5<0>:f      
        mov (8|M0)               r6.0<1>:f     (abs)r106.0<1;1,0>:f             {Compacted}
        mad (8|M0)               acc0.0<1>:f   r31.6<0;0>:f      acc0.0<1;0>:f     r38.0<1>:f       {Compacted}
        add (8|M0)               r10.0<1>:d    r6.0<1;1,0>:d     -1050253722:d               {F@2}
        mad (8|M0)               acc0.0<1>:f   r31.7<0;0>:f      acc0.0<1;0>:f     r38.0<1>:f       {Compacted}
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r6.0<1;1,0>:ud    0x3F480000:ud             
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r10.0<1;1,0>:ud   0xAE6667:ud              {I@2}
        mad (8|M0)               acc0.0<1>:f   r32.0<0;0>:f      acc0.0<1;0>:f     r38.0<1>:f       {Compacted}
        add (8|M0)               r7.0<1>:d     r6.0<1;1,0>:d     -16777216:d              
        mad (8|M0)               acc0.0<1>:f   r32.1<0;0>:f      acc0.0<1;0>:f     r38.0<1>:f       {Compacted}
        mul (8|M0)               acc1.0<1>:f   r74.0<1;1,0>:f    -r106.0<1;1,0>:f {Compacted}
(f1.0)  sel (8|M0)               r17.0<1>:f    r7.0<1;1,0>:f     0.0:f               {I@1}
        mul (8|M0)               acc0.0<1>:f   r38.0<1;1,0>:f    acc0.0<1;1,0>:f 
(f1.1)  mov (8|M0)               r17.0<1>:ud   0x3E900000:ud                              {F@2}
        mad (8|M0)               acc0.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r38.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   -r17.0<1;0>:f     r38.0<1;0>:f      r32.2<0>:f       {Compacted,I@1}
        add (8|M0)               acc2.0<1>:f   -r17.0<1;1,0>:f   1.0:f               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -acc1.0<1;1,0>:f
        add (8|M0)               r107.0<1>:f   acc2.0<1;1,0>:f   acc0.0<1;1,0>:f 
L27304:
        join (8|M0)                          L27872                                
L27320:
        shl (8|M0)               r8.0<1>:d     r126.0<1;1,0>:d   30:w               {Compacted}
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r43.0<1;1,0>:ud   0x7F7FFFFF:ud             
(W)     mov (1|M0)               f1.0<1>:uw    r3.12<0;1,0>:uw                 
        bfn.0x78 (8|M0)          r2.0<1>:ud    r8.0<1;0>:ud      r32.4<0;0>:ud     r107.0<1>:ud     {A@1} // (~s0|~s1)^~s2
        and (8|M0)               r48.0<1>:d    r8.0<1;1,0>:d     -2147483648:d              
(~f1.1) sel (8|M0)               r73.0<1>:f    r2.0<1;1,0>:f     qnan(0x0):f               {I@2}
(f1.0)  goto (8|M0)                          L27680                  L27680                
L27424:
        mov (8|M0)               r6.0<1>:f     (abs)r106.0<1;1,0>:f             {Compacted}
        mad (8|M0)               acc0.0<1>:f   r31.4<0;0>:f      r38.0<1;0>:f      r31.5<0>:f      
        add (8|M0)               r10.0<1>:d    r6.0<1;1,0>:d     -1050253722:d               {F@2}
        mad (8|M0)               acc0.0<1>:f   r31.6<0;0>:f      acc0.0<1;0>:f     r38.0<1>:f       {Compacted}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r10.0<1;1,0>:ud   0xAE6667:ud              {I@1}
        add (8|M0)               r7.0<1>:d     r6.0<1;1,0>:d     -16777216:d              
        mad (8|M0)               acc0.0<1>:f   r31.7<0;0>:f      acc0.0<1;0>:f     r38.0<1>:f       {Compacted}
        mul (8|M0)               acc1.0<1>:f   r74.0<1;1,0>:f    -r106.0<1;1,0>:f {Compacted}
        mad (8|M0)               acc0.0<1>:f   r32.0<0;0>:f      acc0.0<1;0>:f     r38.0<1>:f       {Compacted}
(f1.0)  sel (8|M0)               r17.0<1>:f    r7.0<1;1,0>:f     0.0:f               {I@1}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r6.0<1;1,0>:ud    0x3F480000:ud              {F@1}
        mad (8|M0)               acc0.0<1>:f   r32.1<0;0>:f      acc0.0<1;0>:f     r38.0<1>:f       {Compacted}
        mul (8|M0)               acc0.0<1>:f   r38.0<1;1,0>:f    acc0.0<1;1,0>:f 
(f1.0)  mov (8|M0)               r17.0<1>:ud   0x3E900000:ud                             
        mad (8|M0)               acc0.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r38.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   -r17.0<1;0>:f     r38.0<1;0>:f      r32.2<0>:f       {Compacted,I@1}
        add (8|M0)               acc2.0<1>:f   -r17.0<1;1,0>:f   1.0:f               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -acc1.0<1;1,0>:f
        add (8|M0)               r99.0<1>:f    acc2.0<1;1,0>:f   acc0.0<1;1,0>:f 
        goto (8|M0)                          L27680                  L27816                
L27680:
        join (8|M0)                          L27816                                
L27696:
        mad (8|M0)               acc0.0<1>:f   r30.6<0;0>:f      r38.0<1;0>:f      r30.7<0>:f      
        mul (8|M0)               acc1.0<1>:f   r106.0<1;1,0>:f   r38.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   r31.0<0;0>:f      acc0.0<1;0>:f     r38.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r31.1<0;0>:f      acc0.0<1;0>:f     r38.0<1>:f       {Compacted}
        mad (8|M0)               r16.0<1>:f    r31.2<0;0>:f      acc0.0<1;0>:f     r38.0<1>:f       {Compacted}
        mul (8|M0)               acc0.0<1>:f   r16.0<1;1,0>:f    -acc1.0<1;1,0>:f {F@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r74.0<1;0>:f      r32.2<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   -r74.0<1;0>:f     acc0.0<1;0>:f     r38.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r31.3<0>:f      
        add (8|M0)               r99.0<1>:f    r106.0<1;1,0>:f   -acc0.0<1;1,0>:f
L27816:
        join (8|M0)                          L27872                                
L27832:
        xor (8|M0)               r8.0<1>:d     r119.0<1;1,0>:d   r99.0<1;1,0>:d   {Compacted,F@1}
        bfn.0x96 (8|M0)          r2.0<1>:ud    r8.0<1;0>:ud      r48.0<1;0>:ud     r43.0<1>:ud      {I@1} // s0^s1^s2
(~f1.1) sel (8|M0)               r72.0<1>:f    r2.0<1;1,0>:f     qnan(0x0):f               {I@1}
L27872:
        join (8|M0)                          L27888                                
L27888:
        add (8|M0)               r2.0<1>:d     r96.0<1;1,0>:d    6:w               {Compacted,F@1}
        mov (8|M0)               r6.0<1>:f     r2.0<1;1,0>:ud                   {Compacted,I@1}
        mul (8|M0)               r102.0<1>:f   r6.0<1;1,0>:f     0.0078125:f               {Compacted,F@1}
        cmp (8|M0)    (eq)f1.0   null<1>:d     r102.0<1;1,0>:d   987371264:d               {F@1}
(~f1.0) cmp (8|M0)    (eq)f1.0   null<1>:d     r102.0<1;1,0>:d   969974724:d              
(~f1.0) cmp (8|M0)    (eq)f1.0   null<1>:d     r102.0<1;1,0>:d   998371128:d              
(~f1.0) cmp (8|M0)    (eq)f1.0   null<1>:d     r102.0<1;1,0>:d   992228577:d              
(~f1.0) cmp (8|M0)    (eq)f1.0   null<1>:d     r102.0<1;1,0>:d   1030953463:d              
(f1.0)  cmp (8|M0)    (lt)f1.0   null<1>:ud    r34.6<0;1,0>:ud   0x9A1:uw             
(f1.0)  goto (8|M0)                          L32912                  L32912                
L28024:
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r2.0<1>:ud    r34.3<0;1,0>:d    20:w              
(W)     send.ugm (1|M0)          r6       r2      null:0  a0.0        0x2210A500           {ExBSO,A@1,$8} // wr:1+0, rd:1; load.ugm.d32x3t.a32.bss[a0.0]
(W)     mul (1|M0)               r3.6<1>:f     r6.2<0;1,0>:f     r34.2<0;1,0>:f   {$8.dst}
(W)     mul (1|M0)               r7.3<1>:f     r34.0<0;1,0>:f    r6.2<0;1,0>:f   
(W)     add (1|M0)               r5.7<1>:f     r3.6<0;1,0>:f     -1.0:f               {F@2}
(W)     mov (2|M0)               r7.0<1>:ud    r6.0<1;1,0>:ud                  
(W)     add (1|M0)               r7.4<1>:f     r7.3<0;1,0>:f     r5.7<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.3<1>:f     r7.0<0;1,0>:f     r5.7<0;1,0>:f    {I@1}
(W)     mul (1|M0)               r7.5<1>:f     r7.4<0;1,0>:f     0.25:f               {F@2}
(W)     mul (1|M0)               r10.1<1>:f    r7.4<0;1,0>:f     r7.4<0;1,0>:f   
(W)     add (1|M0)               r8.0<1>:f     -r7.5<0;1,0>:f    0x3EAAAAAB:f               {F@2}
(W)     add (1|M0)               r2.1<1>:f     r33.6<0;1,0>:f    r7.1<0;1,0>:f   
(W)     mul (1|M0)               r9.0<1>:f     r7.4<0;1,0>:f     r8.0<0;1,0>:f    {Compacted,F@2}
(W&~f0.1) sel (1|M0)             r3.7<1>:d     r7.3<0;1,0>:d     0:w              
(W)     add (1|M0)               r10.0<1>:f    r9.0<0;1,0>:f     -0.5:f               {Compacted,F@1}
(W&f0.1) sel (1|M0)              r5.7<1>:d     r7.3<0;1,0>:d     0:w              
(W)     mul (1|M0)               r11.0<1>:f    r10.1<0;1,0>:f    r10.0<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r2.0<1>:f     r33.7<0;1,0>:f    r6.3<0;1,0>:f   
(W)     add (1|M0)               r3.6<1>:f     r2.1<0;1,0>:f     r11.0<0;1,0>:f   {F@2}
(W)     add (1|M0)               r35.5<1>:f    r2.0<0;1,0>:f     r3.7<0;1,0>:f    {A@2}
(W)     add (1|M0)               r35.4<1>:f    r3.6<0;1,0>:f     r5.7<0;1,0>:f    {A@1}
        mul (8|M0)               acc0.0<1>:f   r102.0<1;1,0>:f   4097.0:f              
(W)     add (1|M0)               r12.0<1>:f    r35.5<0;1,0>:f    r35.4<0;1,0>:f   {F@2}
        add (8|M0)               acc1.0<1>:f   r102.0<1;1,0>:f   -acc0.0<1;1,0>:f
(W)     mul (1|M0)               r8.0<1>:f     r12.0<0;1,0>:f    4097.0:f               {F@2}
        add (8|M0)               r122.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
(W)     add (1|M0)               r8.1<1>:f     r12.0<0;1,0>:f    r8.0<0;1,0>:f    {Compacted,F@2}
        add (8|M0)               r51.0<1>:f    r102.0<1;1,0>:f   -r122.0<1;1,0>:f {Compacted,F@2}
(W)     add (1|M0)               r5.7<1>:f     r8.1<0;1,0>:f     -r8.0<0;1,0>:f   {F@2}
        mul (8|M0)               r69.0<1>:f    r122.0<1;1,0>:f   r5.7<0;1,0>:f    {Compacted,F@1}
        mov (8|M0)               r2.0<1>:f     (abs)r69.0<1;1,0>:f              {Compacted,F@1}
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r2.0<1;1,0>:ud    0x42819F00:ud              {F@1}
(~f1.1) cmp (8|M0)    (gt)f1.1   null<1>:ud    r102.0<1;1,0>:ud  0x7F7FFFFF:ud             
(~f1.1) cmp (8|M0)    (gt)f1.1   null<1>:d     r34.5<0;1,0>:d    -16777218:d              
(f1.1)  goto (8|M0)                          L28896                  L28896                
L28544:
        mul (8|M0)               acc0.0<1>:f   r69.0<1;1,0>:f    1.442695e+00:f              
(W)     add (1|M0)               r2.0<1>:f     r35.5<0;1,0>:f    -r5.7<0;1,0>:f   {I@4}
        add (8|M0)               r9.0<1>:f     acc0.0<1;1,0>:f   0x4B400000:f               {Compacted}
(W)     add (1|M0)               r3.6<1>:f     r35.4<0;1,0>:f    r2.0<0;1,0>:f    {F@2}
        add (8|M0)               acc0.0<1>:f   r9.0<1;1,0>:f     0xCB400000:f               {Compacted,F@2}
        mul (8|M0)               acc1.0<1>:f   r51.0<1;1,0>:f    r5.7<0;1,0>:f    {Compacted}
        mul (8|M0)               acc2.0<1>:f   r51.0<1;1,0>:f    r3.6<0;1,0>:f    {Compacted,F@3}
        mul (8|M0)               acc3.0<1>:f   acc0.0<1;1,0>:f   0x3F317200:f              
        mul (8|M0)               r8.0<1>:f     r122.0<1;1,0>:f   r3.6<0;1,0>:f    {Compacted}
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   acc2.0<1;1,0>:f 
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   0x35BFBE8E:f              
        add (8|M0)               acc2.0<1>:f   r69.0<1;1,0>:f    -acc3.0<1;1,0>:f
        add (8|M0)               acc1.0<1>:f   r8.0<1;1,0>:f     acc1.0<1;1,0>:f  {F@4}
        add (8|M0)               acc0.0<1>:f   acc2.0<1;1,0>:f   -acc0.0<1;1,0>:f
        shl (8|M0)               r11.0<1>:d    r9.0<1;1,0>:d     23:w               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   0x3C07D9FE:f              
        add (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   0x3D2B8392:f              
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   0x3E2AACAC:f              
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   0x3EFFFF34:f              
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   9.999999e-01:f              
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r8.0<1>:f     acc0.0<1;1,0>:f   1.0:f               {Compacted}
        add (8|M0)               r92.0<1>:d    r11.0<1;1,0>:d    r8.0<1;1,0>:d    {Compacted,A@1}
        goto (8|M0)                          L28896                  L32944                
L28896:
        join (8|M0)                          L32912                                
L28912:
        add (8|M0)               r2.0<1>:d     r102.0<1;1,0>:d   -2139095040:d              
        shr (8|M0)               r112.0<1>:ud  r102.0<1;1,0>:ud  23:w              
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r2.0<1;1,0>:ud    0xC0000000:ud              {I@2}
        and (8|M0)               r36.0<1>:d    r102.0<1;1,0>:d   8388607:d              
(f1.1)  goto (8|M0)                          L29320                  L29320                
L28992:
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r102.0<1;1,0>:ud  0x4B7FFFFF:ud             
(f1.0)  goto (8|M0)                          L29256                  L29256                
L29024:
        add (8|M0)               r2.0<1>:d     r102.0<1;1,0>:d   8388608:d              
        shr (8|M0)               r2.0<1>:ud    r2.0<1;1,0>:ud    23:w               {I@1}
        and (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     31:w               {Compacted,I@1}
        shl (8|M0)               r108.0<1>:d   r102.0<1;1,0>:d   acc0.0<1;1,0>:d 
        and (8|M0)    (eq)f1.1   null<1>:d     r108.0<1;1,0>:d   8388607:d               {I@1}
(~f1.1) goto (8|M0)                          L29192                  L29192                
L29112:
        and (8|M0)    (eq)f1.0   null<1>:d     r108.0<1;1,0>:d   8388608:d              
(W)     mov (1|M0)               r2.0<1>:hf    0x2:hf                             
(f1.0)  sel (8|M0)               r6.0<2>:b     r2.0<0;1,0>:w     1:w               {F@1}
        mov (8|M0)               r9.0<1>:b     r6.0<2;1,0>:b                    {I@1}
        goto (8|M0)                          L29192                  L29368                
L29192:
        join (8|M0)                          L29256                                
L29208:
(W)     mov (1|M0)               r2.0<2>:b     0:w                              
        mov (8|M0)               r9.0<1>:b     r2.0<0;1,0>:b                    {I@1}
        goto (8|M0)                          L29256                  L29368                
L29256:
        join (8|M0)                          L29320                                
L29272:
(W)     mov (1|M0)               r2.0<2>:b     2:w                              
        mov (8|M0)               r9.0<1>:b     r2.0<0;1,0>:b                    {I@1}
        goto (8|M0)                          L29320                  L29368                
L29320:
        join (8|M0)                          L29368                                
L29336:
(W)     mov (1|M0)               r2.0<2>:b     0:w                              
        mov (8|M0)               r9.0<1>:b     r2.0<0;1,0>:b                    {I@1}
L29368:
        join (8|M0)                          L32912                                
L29384:
        bfn.0xF8 (8|M0)          r2.0<1>:ud    r102.0<1;0>:ud    r32.3<0;0>:ud     r112.0<1>:ud     // s0&s1|s2
(W)     mov (1|M0)               r3.12<1>:hf   0x1:hf                             
        cmp (8|M0)    (ne)f1.1   null<1>:d     r2.0<1;1,0>:d     0:w               {I@1}
(f0.0)  sel (8|M0)               r6.0<1>:uw    r3.12<0;1,0>:uw   0x0:uw              {F@1}
(f1.1)  sel (8|M0)               r7.0<1>:uw    r3.12<0;1,0>:uw   0x0:uw             
        and (8|M0)    (ne)f1.0   null<1>:uw    r6.0<1;1,0>:uw    r7.0<1;1,0>:uw   {I@1}
(f1.0)  goto (8|M0)                          L29544                  L29544                
L29496:
        add (8|M0)               r8.0<1>:f     r3.5<0;1,0>:f     r102.0<1;1,0>:f  {Compacted}
        bfn.0xEA (8|M0)          r2.0<1>:ud    r34.1<0;0>:ud     r8.0<1;0>:ud      r32.4<0>:ud      {F@1} // s0|s1&s2
        mul (8|M0)               r92.0<1>:f    r2.0<1;1,0>:f     r2.0<1;1,0>:f    {Compacted,I@1}
        goto (8|M0)                          L29544                  L32944                
L29544:
        join (8|M0)                          L32912                                
L29560:
        cmp (8|M0)    (ne)f1.0   null<1>:d     r112.0<1;1,0>:d   255:w              
(W)     cmp (8|M0)    (ne)f1.1   null<1>:d     r33.5<0;1,0>:d    255:w              
(W)     mov (1|M0)               r2.0<1>:hf    0x1:hf                             
(~f1.0) cmp (8|M0)    (eq)f1.0   null<1>:d     r36.0<1;1,0>:d    0:w              
(W&~f1.1) cmp (8|M0)  (eq)f1.1   null<1>:d     r34.4<0;1,0>:d    0:w              
(f1.0)  sel (8|M0)               r7.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw              {F@1}
(f1.1)  sel (8|M0)               r6.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        and (8|M0)    (ne)f1.1   null<1>:uw    r6.0<1;1,0>:uw    r7.0<1;1,0>:uw   {I@1}
(f1.1)  goto (8|M0)                          L29728                  L29728                
L29704:
        add (8|M0)               r92.0<1>:f    r3.5<0;1,0>:f     r102.0<1;1,0>:f  {Compacted}
        goto (8|M0)                          L29728                  L32944                
L29728:
        join (8|M0)                          L32912                                
L29744:
(W)     mov (1|M0)               f1.0<1>:uw    r35.4<0;1,0>:uw                 
        mov (8|M0)               r93.0<1>:d    r9.0<1;1,0>:ub                  
(f1.0)  goto (8|M0)                          L29896                  L29896                
L29792:
        and (8|M0)               acc0.0<1>:d   r93.0<1;1,0>:d    r32.7<0;1,0>:d   {I@2}
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w              
        or (8|M0)                r2.0<1>:d     r2.0<1;1,0>:d     2408:w               {I@1}
        send.ugm (8|M0)          r6       r2      null:0  a0.0        0x22100500           {ExBSO,A@1,$9} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        mul (8|M0)               r92.0<1>:f    r32.6<0;1,0>:f    r6.0<1;1,0>:f    {Compacted,$9.dst}
        goto (8|M0)                          L29896                  L32944                
L29896:
        join (8|M0)                          L32912                                
L29912:
        cmp (8|M0)    (ne)f1.0   null<1>:d     r112.0<1;1,0>:d   255:w              
(W)     not (1|M0)               f1.0<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
(~f1.0) cmp (8|M0)    (ne)f1.0   null<1>:d     r93.0<1;1,0>:d    0:w              
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:f     r3.5<0;1,0>:f     -1.0:f               {A@1}
(f1.0)  goto (8|M0)                          L32824                  L32824                
L29984:
        cmp (8|M0)    (ne)f1.1   null<1>:d     r112.0<1;1,0>:d   255:w              
(f1.1)  cmp (8|M0)    (ne)f1.1   null<1>:d     r33.5<0;1,0>:d    255:w              
(~f1.1) goto (8|M0)                          L32568                  L32568                
L30032:
        or (8|M0)     (eq)f1.1   null<1>:d     r93.0<1;1,0>:d    r35.0<0;1,0>:d  
(f1.1)  goto (8|M0)                          L32528                  L32528                
L30064:
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r2.0<1>:ud    r34.7<0;1,0>:d    924:w              
(W)     send.ugm (1|M0)          r6       r2      null:0  a0.0        0x22108500           {ExBSO,A@1,$10} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     mov (1|M0)               r17.3<1>:f    r6.0<0;1,0>:f                    {Compacted,$10.dst}
(W)     add (1|M0)               r6.0<1>:ud    r35.1<0;1,0>:d    960:w               {F@1}
(W)     mul (1|M0)               r3.6<1>:f     r17.3<0;1,0>:f    r33.4<0;1,0>:f  
        sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          r12      r6      null:0  a0.0        0x22109500           {ExBSO,$11} // wr:1+0, rd:1; load.ugm.d32x2t.a32.bss[a0.0]
(W)     and (1|M0)               r3.7<1>:d     r3.6<0;1,0>:d     1966080:d               {F@1}
        and (8|M0)               acc0.0<1>:d   r93.0<1;1,0>:d    r32.7<0;1,0>:d  
(W)     add (1|M0)               r5.7<1>:d     r3.7<0;1,0>:d     131072:d               {I@2}
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   2:w               {$11.src}
(W)     shr (1|M0)               r7.0<1>:ud    r5.7<0;1,0>:ud    18:w               {I@2}
        or (8|M0)                r6.0<1>:d     r6.0<1;1,0>:d     2408:w               {I@2}
(W)     shl (1|M0)               r7.1<1>:d     r7.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r2.1<1>:d     r7.0<0;1,0>:d     3:w               {Compacted}
(W)     add (1|M0)               r8.0<1>:ud    r7.1<0;1,0>:d     1032:w               {I@2}
(W)     add (1|M0)               r13.0<1>:ud   r2.1<0;1,0>:d     1068:w               {I@2}
(W)     send.ugm (1|M0)          r9       r8      null:0  a0.0        0x22108500           {ExBSO,A@2,$12} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$12.src}
(W)     send.ugm (1|M0)          r8       r13     null:0  a0.0        0x22109500           {ExBSO,A@1,$13} // wr:1+0, rd:1; load.ugm.d32x2t.a32.bss[a0.0]
        send.ugm (8|M0)          r92      r6      null:0  a0.0        0x22100500           {ExBSO,$14} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (2|M0)               r17.0<1>:f    r12.0<1;1,0>:f                   {Compacted,$11.dst}
(W)     add (1|M0)               r14.5<1>:f    r17.0<0;1,0>:f    r33.3<0;1,0>:f   {F@1}
(W)     mov (1|M0)               r17.2<1>:f    r9.0<0;1,0>:f                    {Compacted,$12.dst}
(W)     mul (1|M0)               r10.0<1>:f    r3.6<0;1,0>:f     r17.2<0;1,0>:f   {F@1}
(W)     and (1|M0)               r10.1<1>:d    r10.0<0;1,0>:d    507904:d               {F@1}
(W)     add (1|M0)               r11.0<1>:d    r10.1<0;1,0>:d    16384:w               {I@1}
(W)     shr (1|M0)               r2.0<1>:ud    r11.0<0;1,0>:ud   15:w               {I@1}
(W)     shl (1|M0)               r2.2<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     shl (1|M0)               r5.7<1>:d     r2.0<0;1,0>:d     3:w               {Compacted}
(W)     add (1|M0)               r14.0<1>:ud   r2.2<0;1,0>:d     1140:w               {I@2}
(W)     add (1|M0)               r15.0<1>:ud   r5.7<0;1,0>:d     1208:w               {I@2}
(W)     send.ugm (1|M0)          r9       r14     null:0  a0.0        0x22108500           {ExBSO,A@2,$15} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r16      r15     null:0  a0.0        0x22109500           {ExBSO,A@1,$0} // wr:1+0, rd:1; load.ugm.d32x2t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$0.src}
(W)     mov (2|M0)               r15.0<1>:f    r8.0<1;1,0>:f                    {Compacted,$13.dst}
        sync.nop                             null                             {Compacted,$15.src}
(W)     add (1|M0)               r14.4<1>:f    r14.5<0;1,0>:f    r15.0<0;1,0>:f   {F@1}
(W)     mov (1|M0)               r14.7<1>:f    r9.0<0;1,0>:f                    {Compacted,$15.dst}
(W)     mov (2|M0)               r14.0<1>:f    r16.0<1;1,0>:f                   {Compacted,$0.dst}
(W)     mul (1|M0)               r14.6<1>:f    r10.0<0;1,0>:f    r14.7<0;1,0>:f   {F@2}
(W)     add (1|M0)               r14.3<1>:f    r14.4<0;1,0>:f    r14.0<0;1,0>:f   {F@2}
(W)     add (1|M0)               r14.2<1>:f    r14.6<0;1,0>:f    0xBFB88000:f               {F@2}
(W)     add (1|M0)               r35.5<1>:f    r14.3<0;1,0>:f    r14.2<0;1,0>:f   {F@1}
(W)     shr (1|M0)               r2.0<1>:ud    r35.5<0;1,0>:ud   23:w               {F@1}
(W)     and (1|M0)               r3.6<1>:d     r2.0<0;1,0>:d     255:w               {Compacted,I@1}
        add (8|M0)               r19.0<1>:d    r3.6<0;1,0>:d     r112.0<1;1,0>:d  {Compacted,I@1}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r19.0<1;1,0>:ud   0x109:uw              {I@1}
(f1.0)  goto (8|M0)                          L30856                  L30856                
L30736:
(W)     shr (1|M0)               r2.0<1>:ud    r35.5<0;1,0>:ud   29:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
(W)     and (1|M0)               r3.6<1>:d     r2.0<0;1,0>:d     4:w               {Compacted,I@2}
        sync.nop                             null                             {Compacted,$14.src}
(W)     add (1|M0)               r6.0<1>:ud    r3.6<0;1,0>:d     2396:w               {I@1}
(W)     send.ugm (1|M0)          r7       r6      null:0  a0.0        0x22108500           {ExBSO,A@1,$1} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     mul (1|M0)               r5.7<1>:f     r7.0<0;1,0>:f     r7.0<0;1,0>:f    {Compacted,$1.dst}
        sync.nop                             null                             {Compacted,$14.dst}
        mul (8|M0)               r92.0<1>:f    r92.0<1;1,0>:f    r5.7<0;1,0>:f    {Compacted,F@1}
        goto (8|M0)                          L30856                  L32944                
L30856:
        join (8|M0)                          L32528                                
L30872:
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r19.0<1;1,0>:ud   0xC0:uw             
(~f1.0) goto (8|M0)                          L32528                  L32944                
L30904:
(W)     mul (1|M0)               r11.0<1>:f    r17.3<0;1,0>:f    r17.2<0;1,0>:f  
(W)     add (1|M0)               r2.0<1>:f     r33.3<0;1,0>:f    -r14.5<0;1,0>:f 
(W)     mul (1|M0)               r12.0<1>:f    r11.0<0;1,0>:f    r14.7<0;1,0>:f   {Compacted,F@2}
(W)     add (1|M0)               r3.6<1>:f     r17.0<0;1,0>:f    r2.0<0;1,0>:f    {Compacted,F@2}
(W)     mul (1|M0)               r2.0<1>:f     r12.0<0;1,0>:f    4097.0:f               {F@2}
(W)     add (1|M0)               r3.7<1>:f     r14.5<0;1,0>:f    -r14.4<0;1,0>:f 
(W)     add (1|M0)               r2.1<1>:f     r2.0<0;1,0>:f     -r12.0<0;1,0>:f  {Compacted,F@2}
(W)     add (1|M0)               r6.0<1>:f     r14.4<0;1,0>:f    -r14.3<0;1,0>:f  {$14.src}
(W)     add (1|M0)               r12.1<1>:f    r2.0<0;1,0>:f     -r2.1<0;1,0>:f   {F@2}
(W)     add (1|M0)               r5.7<1>:f     r15.0<0;1,0>:f    r3.7<0;1,0>:f   
(W)     add (1|M0)               r7.0<1>:f     r14.0<0;1,0>:f    r6.0<0;1,0>:f    {Compacted,F@3}
(W)     mul (1|M0)               r6.0<1>:f     r33.2<0;1,0>:f    r12.1<0;1,0>:f   {F@3}
(W)     add (1|M0)               r13.0<1>:f    r12.0<0;1,0>:f    -r12.1<0;1,0>:f  {Compacted}
(W)     mul (1|M0)               r3.7<1>:f     r33.1<0;1,0>:f    r12.1<0;1,0>:f  
(W)     add (1|M0)               r7.1<1>:f     r3.6<0;1,0>:f     r5.7<0;1,0>:f    {F@5}
(W)     add (1|M0)               r3.6<1>:f     r6.0<0;1,0>:f     -r14.6<0;1,0>:f  {F@4}
(W)     add (1|M0)               r8.0<1>:f     r7.1<0;1,0>:f     r7.0<0;1,0>:f    {Compacted,F@2}
(W)     add (1|M0)               r5.7<1>:f     r3.7<0;1,0>:f     r3.6<0;1,0>:f    {F@2}
(W)     mul (1|M0)               r7.0<1>:f     r33.2<0;1,0>:f    r13.0<0;1,0>:f   {Compacted}
(W)     mul (1|M0)               r8.1<1>:f     r33.1<0;1,0>:f    r13.0<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r9.0<1>:f     r17.1<0;1,0>:f    r8.0<0;1,0>:f    {Compacted,F@4}
(W)     add (1|M0)               r8.0<1>:f     r7.0<0;1,0>:f     r5.7<0;1,0>:f    {Compacted,F@3}
(W)     add (1|M0)               r10.0<1>:f    r15.1<0;1,0>:f    r9.0<0;1,0>:f    {Compacted,F@2}
(W)     add (1|M0)               r9.1<1>:f     r8.1<0;1,0>:f     r8.0<0;1,0>:f    {Compacted,F@2}
(W)     add (1|M0)               r35.4<1>:f    r14.1<0;1,0>:f    r10.0<0;1,0>:f   {F@2}
(W)     add (1|M0)               r9.5<1>:f     r14.2<0;1,0>:f    r9.1<0;1,0>:f    {F@2}
(W)     add (1|M0)               r9.0<1>:f     r14.3<0;1,0>:f    -r35.5<0;1,0>:f 
(W)     mul (1|M0)               r2.0<1>:f     r9.5<0;1,0>:f     0x3DAB1EA1:f               {F@2}
(W)     add (1|M0)               r9.4<1>:f     r14.2<0;1,0>:f    r9.0<0;1,0>:f    {F@2}
(W)     add (1|M0)               r9.2<1>:f     -r2.0<0;1,0>:f    0x3E246F69:f               {F@2}
(W)     add (1|M0)               r7.0<1>:f     r9.4<0;1,0>:f     r9.1<0;1,0>:f    {F@2}
(W)     mul (1|M0)               r6.0<1>:f     r9.5<0;1,0>:f     r9.2<0;1,0>:f    {F@2}
(W)     add (1|M0)               r7.4<1>:f     r35.4<0;1,0>:f    r7.0<0;1,0>:f    {F@2}
(W)     add (1|M0)               r10.0<1>:f    r6.0<0;1,0>:f     0xBEB1C35D:f               {F@2}
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
(W)     mul (1|M0)               r3.6<1>:f     r9.5<0;1,0>:f     r10.0<0;1,0>:f   {F@1}
(W)     add (1|M0)               r11.0<1>:f    r3.6<0;1,0>:f     8.941205e-04:f               {F@1}
(W)     mul (1|M0)               r7.1<1>:f     r9.5<0;1,0>:f     r11.0<0;1,0>:f   {F@1}
(W)     add (1|M0)               r7.5<1>:f     r35.5<0;1,0>:f    r7.1<0;1,0>:f    {F@1}
(W)     add (1|M0)               r8.1<1>:f     r7.4<0;1,0>:f     r7.5<0;1,0>:f    {F@1}
(W)     add (1|M0)               r5.7<1>:f     r35.5<0;1,0>:f    -r7.5<0;1,0>:f  
(W)     mul (1|M0)               r6.1<1>:f     r8.1<0;1,0>:f     4097.0:f               {F@2}
(W)     add (1|M0)               r2.0<1>:f     r7.5<0;1,0>:f     -r8.1<0;1,0>:f  
(W)     add (1|M0)               r3.6<1>:f     r6.1<0;1,0>:f     -r8.1<0;1,0>:f   {F@2}
(W)     add (1|M0)               r8.0<1>:f     r7.1<0;1,0>:f     r5.7<0;1,0>:f   
(W)     add (1|M0)               r10.0<1>:f    r6.1<0;1,0>:f     -r3.6<0;1,0>:f   {F@2}
(W)     add (1|M0)               r8.2<1>:f     r7.4<0;1,0>:f     r2.0<0;1,0>:f   
        mul (8|M0)               acc0.0<1>:f   r122.0<1;1,0>:f   r10.0<0;1,0>:f   {Compacted,F@2}
(W)     add (1|M0)               r6.0<1>:f     r8.0<0;1,0>:f     r8.2<0;1,0>:f    {Compacted,F@2}
        add (8|M0)               r7.0<1>:f     acc0.0<1;1,0>:f   98304.0:f               {Compacted}
        mul (8|M0)               r2.0<1>:f     r102.0<1;1,0>:f   r6.0<0;1,0>:f    {Compacted,F@2}
        shl (8|M0)               r6.0<1>:d     r7.0<1;1,0>:d     3:w               {Compacted,A@1}
(W)     add (1|M0)               r9.0<1>:f     r8.1<0;1,0>:f     -r10.0<0;1,0>:f  {Compacted}
        and (8|M0)               acc2.0<1>:d   r6.0<1;1,0>:d     1016:w               {Compacted,I@1}
        mul (8|M0)               acc1.0<1>:f   r51.0<1;1,0>:f    r9.0<0;1,0>:f    {Compacted,F@1}
        add (8|M0)               r6.0<1>:d     acc2.0<1;1,0>:d   1344:w              
        mul (8|M0)               acc2.0<1>:f   r122.0<1;1,0>:f   r9.0<0;1,0>:f    {Compacted,A@1}
        send.ugm (8|M0)          r90      r6      null:0  a0.0        0x22201500           {ExBSO,$2} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        mul (8|M0)               acc3.0<1>:f   r51.0<1;1,0>:f    r10.0<0;1,0>:f   {Compacted}
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   acc2.0<1;1,0>:f 
        add (8|M0)               acc2.0<1>:f   r7.0<1;1,0>:f     -98304.0:f               {Compacted}
        add (8|M0)               acc1.0<1>:f   acc3.0<1;1,0>:f   acc1.0<1;1,0>:f 
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -acc2.0<1;1,0>:f
        add (8|M0)               acc1.0<1>:f   r2.0<1;1,0>:f     acc1.0<1;1,0>:f 
        shl (8|M0)               r16.0<1>:d    r7.0<1;1,0>:d     10:w               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        asr (8|M0)               r67.0<1>:d    r16.0<1;1,0>:d    17:w               {Compacted,I@1}
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   5.550411e-02:f              
        add (8|M0)               r8.0<1>:f     acc1.0<1;1,0>:f   2.402265e-01:f              
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   r8.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r8.0<1>:f     acc1.0<1;1,0>:f   6.931472e-01:f              
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r8.0<1;1,0>:f    {Compacted,F@1}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r90.0<1;1,0>:f   {Compacted,$2.dst}
        add (8|M0)               r116.0<1>:f   acc0.0<1;1,0>:f   r91.0<1;1,0>:f   {Compacted}
        add (8|M0)               r54.0<1>:f    r90.0<1;1,0>:f    r116.0<1;1,0>:f  {Compacted,F@1}
        shr (8|M0)               r2.0<1>:ud    r54.0<1;1,0>:ud   23:w               {F@1}
        and (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     255:w               {Compacted,I@1}
        add (8|M0)               r103.0<1>:d   acc0.0<1;1,0>:d   r67.0<1;1,0>:d  
        cmp (8|M0)    (lt)f1.1   null<1>:d     r103.0<1;1,0>:d   255:w               {I@1}
(f1.1)  goto (8|M0)                          L31960                  L31960                
L31936:
        mul (8|M0)               r92.0<1>:f    r92.0<1;1,0>:f    inf:f               {Compacted,$14.dst}
        goto (8|M0)                          L31960                  L32944                
L31960:
        join (8|M0)                          L32528                                
L31976:
        cmp (8|M0)    (gt)f1.0   null<1>:d     r103.0<1;1,0>:d   0:w              
(f1.0)  goto (8|M0)                          L32456                  L32456                
L32008:
        cmp (8|M0)    (gt)f1.1   null<1>:d     r103.0<1;1,0>:d   -10:w              
(f1.1)  goto (8|M0)                          L32216                  L32216                
L32040:
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r103.0<1;1,0>:ud  0xFFFFFFDF:ud             
(f1.0)  goto (8|M0)                          L32104                  L32104                
L32072:
        sync.nop                             null                             {Compacted,$14.dst}
        mul (8|M0)               r92.0<1>:f    r92.0<1;1,0>:f    0.0:f               {Compacted,F@1}
        goto (8|M0)                          L32104                  L32944                
L32104:
        join (8|M0)                          L32216                                
L32120:
        shl (8|M0)               r6.0<1>:d     r67.0<1;1,0>:d    23:w               {Compacted}
        sync.nop                             null                             {Compacted,$14.dst}
        mul (8|M0)               acc0.0<1>:f   r92.0<1;1,0>:f    5.421011e-20:f               {Compacted,F@1}
        add (8|M0)               acc2.0<1>:d   r6.0<1;1,0>:d     1602224128:d               {I@1}
        and (8|M0)               r6.0<1>:d     acc2.0<1;1,0>:d   2139095040:d              
        mul (8|M0)               r7.0<1>:f     r54.0<1;1,0>:f    r6.0<1;1,0>:f    {Compacted,I@1}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r92.0<1>:f    acc0.0<1;1,0>:f   0.0:f               {Compacted}
        goto (8|M0)                          L32216                  L32944                
L32216:
        join (8|M0)                          L32456                                
L32232:
        mul (8|M0)               acc0.0<1>:f   r54.0<1;1,0>:f    4097.0:f              
        shl (8|M0)               r7.0<1>:d     r67.0<1;1,0>:d    23:w               {Compacted,F@3}
        add (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   -r54.0<1;1,0>:f  {Compacted}
        add (8|M0)               acc2.0<1>:d   r7.0<1;1,0>:d     1602224128:d               {I@1}
        add (8|M0)               r10.0<1>:f    r90.0<1;1,0>:f    -r54.0<1;1,0>:f  {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -acc1.0<1;1,0>:f
        and (8|M0)               r7.0<1>:d     acc2.0<1;1,0>:d   2139095040:d              
        add (8|M0)               acc1.0<1>:f   r116.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted,F@2}
        mul (8|M0)               acc2.0<1>:f   acc0.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,I@1}
        add (8|M0)               acc0.0<1>:f   r54.0<1;1,0>:f    -acc0.0<1;1,0>:f
        mul (8|M0)               r9.0<1>:f     r92.0<1;1,0>:f    5.421011e-20:f               {Compacted,$14.dst}
        add (8|M0)               acc0.0<1>:f   acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mul (8|M0)               acc1.0<1>:f   r9.0<1;1,0>:f     acc2.0<1;1,0>:f  {F@2}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
        mul (8|M0)               acc0.0<1>:f   r9.0<1;1,0>:f     acc0.0<1;1,0>:f 
        add (8|M0)               acc0.0<1>:f   acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        add (8|M0)               r92.0<1>:f    acc0.0<1;1,0>:f   0.0:f               {Compacted}
        goto (8|M0)                          L32456                  L32944                
L32456:
        join (8|M0)                          L32528                                
L32472:
        shl (8|M0)               r8.0<1>:d     r103.0<1;1,0>:d   23:w               {Compacted}
        bfn.0xEA (8|M0)          r8.0<1>:ud    r8.0<1;0>:ud      r54.0<1;0>:ud     r32.5<0>:ud      {I@1} // s0|s1&s2
        sync.nop                             null                             {Compacted,$14.dst}
        mul (8|M0)               r92.0<1>:f    r92.0<1;1,0>:f    r8.0<1;1,0>:f    {Compacted,A@1}
        goto (8|M0)                          L32528                  L32944                
L32528:
        join (8|M0)                          L32568                                
L32544:
        mov (8|M0)               r92.0<1>:f    qnan(0x0):f                               {Compacted,$14.dst}
        goto (8|M0)                          L32568                  L32944                
L32568:
        join (8|M0)                          L32824                                
L32584:
(W)     mov (1|M0)               f1.1<1>:uw    r35.5<0;1,0>:uw                 
(f1.1)  goto (8|M0)                          L32784                  L32784                
L32616:
        and (8|M0)               acc0.0<1>:d   r93.0<1;1,0>:d    r32.7<0;1,0>:d  
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   2:w               {$14.src}
(W)     mov (1|M0)               f1.0<1>:uw    r35.6<0;1,0>:uw                 
        or (8|M0)                r6.0<1>:d     r6.0<1;1,0>:d     2408:w               {I@2}
        mul (8|M0)               r2.0<1>:f     r32.6<0;1,0>:f    r102.0<1;1,0>:f  {Compacted}
        sync.nop                             null                             {Compacted,I@1}
        send.ugm (8|M0)          r7       r6      null:0  a0.0        0x22100500           {ExBSO,$3} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(f1.0)  mov (8|M0)               r2.0<1>:f     inf:f                              
        sync.allwr                           ($3,$14)                
        mul (8|M0)               r92.0<1>:f    r2.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,F@1}
        goto (8|M0)                          L32784                  L32944                
L32784:
        join (8|M0)                          L32824                                
L32800:
        mov (8|M0)               r92.0<1>:f    0.0:f                               {Compacted,$14.dst}
        goto (8|M0)                          L32824                  L32944                
L32824:
        join (8|M0)                          L32912                                
L32840:
        shl (8|M0)               r2.0<1>:d     r93.0<1;1,0>:d    2:w               {Compacted,F@2}
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        or (8|M0)                r2.0<1>:d     r2.0<1;1,0>:d     2408:w               {I@2}
        send.ugm (8|M0)          r92      r2      null:0  a0.0        0x22100500           {ExBSO,A@1,$14} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        goto (8|M0)                          L32912                  L32944                
L32912:
        join (8|M0)                          L32944                                
L32928:
        mov (8|M0)               r92.0<1>:f    0x3F7FFFFF:f                               {$14.dst}
L32944:
        join (8|M0)                          L32960                                
L32960:
        sync.nop                             null                             {Compacted,$14.dst}
        and (8|M0)    (eq)f1.1   r2.0<1>:d     r92.0<1;1,0>:d    2139095040:d               {F@1}
(W)     mov (1|M0)               r3.6<1>:f     0x4F800000:f                               {Compacted}
(W)     mov (1|M0)               r5.14<1>:hf   0x1:hf                             
(f1.1)  sel (8|M0)               r6.0<1>:f     r3.6<0;1,0>:f     1.0:f               {F@2}
        cmp (8|M0)    (ge)f1.1   null<1>:ud    r2.0<1;1,0>:ud    0x64000000:ud              {A@1}
        cmp (8|M0)    (eq)f1.0   null<1>:d     r2.0<1;1,0>:d     0:w              
(f1.1)  mov (8|M0)               r6.0<1>:f     0x2F800000:f                              
        and (8|M0)    (eq)f1.1   null<1>:d     r92.0<1;1,0>:d    8388607:d               {F@1}
(f1.0)  sel (8|M0)               r8.0<1>:uw    r5.14<0;1,0>:uw   0x0:uw             
        mul (8|M0)               r7.0<1>:f     r92.0<1;1,0>:f    r6.0<1;1,0>:f    {Compacted}
(f1.1)  sel (8|M0)               r9.0<1>:uw    r5.14<0;1,0>:uw   0x0:uw             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r7.0<1>:f     r7.0<1;1,0>:f                    {$4}
        or (8|M0)     (ne)f1.0   null<1>:uw    r8.0<1;1,0>:uw    r9.0<1;1,0>:uw   {I@1}
(W)     shl (1|M0) r8.0<1>:ud r58.1<0;1,0>:ud 8:w {A@1}
(W)     add (1|M0) r8.0<1>:ud r8.0<0;1,0>:ud 96:uw {A@1}
(W)     send.ugm (1|M0) r1 r8 null:0 a0.2 0x2210C500 {ExBSO,A@1,$15}
        sync.nop null {$15.dst}
        mul (8|M0) acc0.0<1>:f r7.0<1;1,0>:f r1.0<1;1,0>:f {$4.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r6.0<1;1,0>:f    {Compacted}
(W)     not (1|M0)               f1.0<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:f     r1.0<1;1,0>:f     r92.0<1;1,0>:f  {I@1}
(~f1.0) sel (8|M0)               r122.0<1>:f   acc0.0<1;1,0>:f   1.0:f              
        cmp (8|M0)    (gt)f1.0   null<1>:f     (abs)r122.0<1;1,0>:f  10000.0:f           {F@1}
        mov (8|M0)               r46.0<1>:f    (abs)r122.0<1;1,0>:f             {Compacted}
(f1.0)  goto (8|M0)                          L33640                  L33640                
L33264:
        add (8|M0)               acc0.0<1>:f   r122.0<1;1,0>:f   0x3FC90FDB:f              
        mad (8|M0)               r12.0<1>:f    r29.0<0;0>:f      (abs)r122.0<1;0>:f  r29.1<0>:f    
        mad (8|M0)               r8.0<1>:f     r29.0<0;0>:f      acc0.0<1;0>:f     r29.1<0>:f       {Compacted}
        shl (8|M0)               r10.0<1>:d    r12.0<1;1,0>:d    31:w               {Compacted,F@2}
        shl (8|M0)               r6.0<1>:d     r8.0<1;1,0>:d     31:w               {Compacted,F@1}
        add (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     0xCB400000:f               {Compacted}
        add (8|M0)               acc1.0<1>:f   r12.0<1;1,0>:f    0xCB400000:f               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -0.5:f               {Compacted}
        mad (8|M0)               acc2.0<1>:f   (abs)r122.0<1;0>:f  acc1.0<1;0>:f   r29.2<0>:f      
        mad (8|M0)               acc3.0<1>:f   r122.0<1;0>:f     acc0.0<1;0>:f     r29.2<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     acc0.0<1;0>:f     r29.3<0>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     acc0.0<1;0>:f     r29.4<0>:f      
        mad (8|M0)               r7.0<1>:f     acc3.0<1;0>:f     acc0.0<1;0>:f     r29.5<0>:f      
        mad (8|M0)               acc0.0<1>:f   acc2.0<1;0>:f     acc1.0<1;0>:f     r29.3<0>:f      
        mul (8|M0)               r9.0<1>:f     r7.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,F@2}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r29.4<0>:f      
        xor (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     r7.0<1;1,0>:d    {Compacted,I@1}
        mad (8|M0)               acc2.0<1>:f   r29.6<0;0>:f      r9.0<1;0>:f       r29.7<0>:f       {F@2}
        mad (8|M0)               r7.0<1>:f     acc0.0<1;0>:f     acc1.0<1;0>:f     r29.5<0>:f       {I@1}
        mad (8|M0)               acc0.0<1>:f   r30.0<0;0>:f      acc2.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               r13.0<1>:f    r7.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,F@2}
        mad (8|M0)               acc0.0<1>:f   r30.1<0;0>:f      acc0.0<1;0>:f     r9.0<1>:f        {Compacted}
        mad (8|M0)               acc1.0<1>:f   r29.6<0;0>:f      r13.0<1;0>:f      r29.7<0>:f       {F@2}
        mul (8|M0)               acc0.0<1>:f   r9.0<1;1,0>:f     acc0.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   r30.0<0;0>:f      acc1.0<1;0>:f     r13.0<1>:f       {Compacted}
        mad (8|M0)               r78.0<1>:f    r6.0<1;0>:f       acc0.0<1;0>:f     r6.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r30.1<0;0>:f      acc1.0<1;0>:f     r13.0<1>:f       {Compacted}
        xor (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    r7.0<1;1,0>:d    {Compacted}
        mul (8|M0)               acc0.0<1>:f   r13.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (8|M0)               r8.0<1>:f     r10.0<1;0>:f      acc0.0<1;0>:f     r10.0<1>:f       {Compacted,I@1}
        bfn.0x78 (8|M0)          r77.0<1>:ud   r122.0<1;0>:ud    r32.4<0;0>:ud     r8.0<1>:ud       {F@1} // (~s0|~s1)^~s2
        goto (8|M0)                          L33640                  L36712                
L33640:
        join (8|M0)                          L36712                                
L33656:
        bfn.0xF8 (8|M0)          r2.0<1>:ud    r46.0<1;0>:ud     r32.3<0;0>:ud     r30.2<0>:ud      // s0&s1|s2
        shr (8|M0)               r8.0<1>:ud    r46.0<1;1,0>:ud   23:w              
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x63AB:uw              {I@2}
        mach (8|M0)              r6.0<1>:d     r2.0<1;1,0>:d     -28220501:d              
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x63AB:uw             
        mach (8|M0)              r7.0<1>:d     r2.0<1;1,0>:ud    0xFE5163AB:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x9041:uw             
        mach (8|M0)              r9.0<1>:d     r2.0<1;1,0>:d     1011060801:d              
(W)     mov (1|M0)               r3.12<1>:hf   -qnan(0x1E0):hf                             
        addc (8|M0)              r10.0<1>:ud   r9.0<1;1,0>:ud    r7.0<1;1,0>:ud   {AccWrEn,Compacted,I@1}
        mov (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x9041:uw             
        mach (8|M0)              r12.0<1>:d    r2.0<1;1,0>:ud    0x3C439041:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x9599:uw             
        add (8|M0)               r13.0<1>:d    r12.0<1;1,0>:d    r11.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r14.0<1>:d    r2.0<1;1,0>:d     -614296167:d              
        addc (8|M0)              r15.0<1>:ud   r13.0<1;1,0>:ud   r14.0<1;1,0>:ud  {AccWrEn,Compacted,I@1}
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x9599:uw             
        mach (8|M0)              r17.0<1>:d    r2.0<1;1,0>:ud    0xDB629599:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0xDDC0:uw             
        add (8|M0)               r18.0<1>:d    r17.0<1;1,0>:d    r16.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r7.0<1>:d     r2.0<1;1,0>:d     -181084736:d              
        add (8|M0)               r16.0<1>:d    -r8.0<1;1,0>:d    24:w               {Compacted}
        addc (8|M0)              r19.0<1>:ud   r18.0<1;1,0>:ud   r7.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        and (8|M0)               r16.0<1>:d    r16.0<1;1,0>:d    31:w               {Compacted,I@2}
        mov (8|M0)               r20.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0xDDC0:uw             
        mach (8|M0)              r9.0<1>:d     r2.0<1;1,0>:ud    0xF534DDC0:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x57D1:uw             
        add (8|M0)               r12.0<1>:d    r9.0<1;1,0>:d     r20.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r13.0<1>:d    r2.0<1;1,0>:d     -64530479:d              
        addc (8|M0)              r21.0<1>:ud   r12.0<1;1,0>:ud   r13.0<1;1,0>:ud  {AccWrEn,Compacted,I@1}
        mov (8|M0)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x57D1:uw             
        mach (8|M0)              r14.0<1>:d    r2.0<1;1,0>:ud    0xFC2757D1:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x1529:uw             
        add (8|M0)               r17.0<1>:d    r14.0<1;1,0>:d    r22.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r7.0<1>:d     r2.0<1;1,0>:d     1313084713:d              
        addc (8|M0)              r23.0<1>:ud   r17.0<1;1,0>:ud   r7.0<1;1,0>:ud   {AccWrEn,Compacted,I@1}
        add (8|M0)               r17.0<1>:d    r8.0<1;1,0>:d     -120:w               {Compacted}
        mov (8|M0)               r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x1529:uw             
        mach (8|M0)              r9.0<1>:d     r2.0<1;1,0>:ud    0x4E441529:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x836E:uw             
        add (8|M0)               r18.0<1>:d    r9.0<1;1,0>:d     r24.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r12.0<1>:d    r2.0<1;1,0>:d     -1560706194:d              
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r17.0<1;1,0>:ud   0x1F:uw             
        addc (8|M0)              r25.0<1>:ud   r18.0<1;1,0>:ud   r12.0<1;1,0>:ud  {AccWrEn,Compacted,I@2}
        and (8|M0)               r20.0<1>:d    r17.0<1;1,0>:d    31:w               {Compacted}
        mov (8|M0)               r26.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x836E:uw             
        mach (8|M0)              r13.0<1>:d    r2.0<1;1,0>:ud    0xA2F9836E:ud              {AccWrEn}
(f1.1)  sel (8|M0)               acc2.0<1>:d   r3.12<0;1,0>:w    0:w               {F@1}
        add (8|M0)               r14.0<1>:d    r13.0<1;1,0>:d    r26.0<1;1,0>:d   {Compacted,I@2}
        add3 (8|M0)              r13.0<1>:d    acc2.0<1;0>:d     r8.0<1;0>:d       -120:w              
(f1.1)  sel (8|M0)               r27.0<1>:d    r19.0<1;1,0>:d    r21.0<1;1,0>:d  
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r13.0<1;1,0>:ud   0x1F:uw              {I@2}
(f1.1)  sel (8|M0)               r28.0<1>:d    r15.0<1;1,0>:d    r19.0<1;1,0>:d  
(f1.1)  sel (8|M0)               r18.0<1>:d    r6.0<1;1,0>:d     r10.0<1;1,0>:d  
(f1.1)  sel (8|M0)               r7.0<1>:d     r23.0<1;1,0>:d    r25.0<1;1,0>:d  
(f1.0)  sel (8|M0)               r19.0<1>:d    r3.12<0;1,0>:w    0:w              
(f1.1)  sel (8|M0)               r9.0<1>:d     r21.0<1;1,0>:d    r23.0<1;1,0>:d  
        add3 (8|M0)              r6.0<1>:d     r19.0<1;0>:d      acc2.0<1;0>:d     r17.0<1>:d       {I@2}
(f1.1)  sel (8|M0)               acc2.0<1>:d   r10.0<1;1,0>:d    r15.0<1;1,0>:d  
(f1.1)  mov (8|M0)               r14.0<1>:f    r25.0<1;1,0>:f                  
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r6.0<1;1,0>:ud    0x1F:uw              {A@1}
(f1.0)  mov (8|M0)               r14.0<1>:f    r7.0<1;1,0>:f                   
(f1.0)  mov (8|M0)               r7.0<1>:f     r9.0<1;1,0>:f                   
(f1.0)  mov (8|M0)               r9.0<1>:f     r27.0<1;1,0>:f                  
(f1.1)  sel (8|M0)               r10.0<1>:d    r3.12<0;1,0>:w    0:w              
(f1.0)  mov (8|M0)               r27.0<1>:f    r28.0<1;1,0>:f                  
(f1.0)  mov (8|M0)               r28.0<1>:d    acc2.0<1;1,0>:d                  {F@1}
        add3 (8|M0)              r10.0<1>:d    r10.0<1;0>:d      r19.0<1;0>:d      r13.0<1>:d       {I@2}
(~f1.0) mov (8|M0)               r18.0<1>:d    acc2.0<1;1,0>:d                 
(f1.1)  mov (8|M0)               r14.0<1>:f    r7.0<1;1,0>:f                   
(~f1.1) mov (8|M0)               r18.0<1>:f    r28.0<1;1,0>:f                   {A@1}
(f1.1)  mov (8|M0)               r7.0<1>:f     r9.0<1;1,0>:f                   
(f1.1)  mov (8|M0)               r9.0<1>:f     r27.0<1;1,0>:f                  
(f1.1)  mov (8|M0)               r27.0<1>:f    r28.0<1;1,0>:f                  
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r10.0<1;1,0>:ud   0x1F:uw              {F@1}
(W)     mov (1|M0)               r17.0<1>:f    0.5:f                               {Compacted}
(f1.1)  sel (8|M0)               r11.0<1>:d    r7.0<1;1,0>:d     r14.0<1;1,0>:d  
(f1.1)  sel (8|M0)               r12.0<1>:d    r9.0<1;1,0>:d     r7.0<1;1,0>:d   
(f1.1)  sel (8|M0)               r15.0<1>:d    r3.12<0;1,0>:w    0:w              
(f1.1)  sel (8|M0)               r2.0<1>:d     r27.0<1;1,0>:d    r9.0<1;1,0>:d   
(f1.1)  sel (8|M0)               r6.0<1>:d     r18.0<1;1,0>:d    r27.0<1;1,0>:d  
        shl (8|M0)               r21.0<1>:d    r11.0<1;1,0>:d    r20.0<1;1,0>:d   {Compacted,I@5}
        shr (8|M0)               r22.0<1>:ud   r12.0<1;1,0>:ud   r16.0<1;1,0>:d   {I@5}
        cmp (8|M0)    (eq)f1.1   null<1>:d     r15.0<1;1,0>:d    -r10.0<1;1,0>:d  {I@5}
        or (8|M0)                r21.0<1>:d    r21.0<1;1,0>:d    r22.0<1;1,0>:d   {Compacted,I@2}
        shl (8|M0)               r13.0<1>:d    r12.0<1;1,0>:d    r20.0<1;1,0>:d   {Compacted}
        shr (8|M0)               r14.0<1>:ud   r2.0<1;1,0>:ud    r16.0<1;1,0>:d  
(f1.1)  sel (8|M0)               r7.0<1>:d     r11.0<1;1,0>:d    r21.0<1;1,0>:d   {I@3}
        shr (8|M0)               r16.0<1>:ud   r6.0<1;1,0>:ud    r16.0<1;1,0>:d  
        shr (8|M0)               r8.0<1>:ud    r7.0<1;1,0>:ud    29:w               {I@2}
        or (8|M0)                r13.0<1>:d    r13.0<1;1,0>:d    r14.0<1;1,0>:d   {Compacted}
(f1.1)  mov (8|M0)               r13.0<1>:f    r12.0<1;1,0>:f                   {I@1}
        and (8|M0)               r6.0<1>:d     r8.0<1;1,0>:d     1:w               {Compacted}
        shl (8|M0)               r9.0<1>:d     r7.0<1;1,0>:d     2:w               {Compacted}
        shr (8|M0)               acc2.0<1>:ud  r13.0<1;1,0>:ud   30:w               {F@1}
        mov (8|M0)               r24.0<1>:d    -r6.0<1;1,0>:d                   {I@3}
        shl (8|M0)               r20.0<1>:d    r2.0<1;1,0>:d     r20.0<1;1,0>:d   {Compacted}
        bfn.0x1E (8|M0)          r14.0<1>:ud   r9.0<1;0>:ud      acc2.0<1;0>:ud    r24.0<1>:ud      {I@2} // (s0|s1)^s2
        or (8|M0)                r20.0<1>:d    r20.0<1;1,0>:d    r16.0<1;1,0>:d   {Compacted,I@2}
(f1.1)  mov (8|M0)               r20.0<1>:f    r2.0<1;1,0>:f                    {I@1}
        lzd (8|M0)               r2.0<1>:ud    r14.0<1;1,0>:ud                  {F@1}
        shl (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    2:w               {Compacted}
        shr (8|M0)               acc2.0<1>:ud  r20.0<1;1,0>:ud   30:w              
        add (8|M0)               r12.0<1>:d    r2.0<1;1,0>:d     1:w               {Compacted,I@3}
        shl (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    2:w               {Compacted}
        bfn.0x78 (8|M0)          r15.0<1>:ud   r2.0<1;0>:ud      r30.3<0;0>:ud     r30.3<0>:ud      // (~s0|~s1)^~s2
        bfn.0x1E (8|M0)          r11.0<1>:ud   r13.0<1;0>:ud     acc2.0<1;0>:ud    r24.0<1>:ud      {I@5} // (s0|s1)^s2
        and (8|M0)               acc2.0<1>:d   r12.0<1;1,0>:d    31:w               {Compacted,I@4}
        xor (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    r24.0<1;1,0>:d   {Compacted,I@4}
        shr (8|M0)               r16.0<1>:ud   r11.0<1;1,0>:ud   r15.0<1;1,0>:d   {I@3}
        shl (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    acc2.0<1;1,0>:d 
        shl (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    acc2.0<1;1,0>:d 
        shr (8|M0)               r20.0<1>:ud   r20.0<1;1,0>:ud   r15.0<1;1,0>:d   {I@4}
        shl (8|M0)               r10.0<1>:d    r8.0<1;1,0>:d     31:w               {Compacted}
        or (8|M0)                r14.0<1>:d    r14.0<1;1,0>:d    r16.0<1;1,0>:d   {Compacted,I@4}
        or (8|M0)                r8.0<1>:d     r11.0<1;1,0>:d    r20.0<1;1,0>:d   {Compacted,I@3}
        shr (8|M0)               r13.0<1>:ud   r14.0<1;1,0>:ud   9:w               {I@2}
        shl (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    23:w               {Compacted}
        shr (8|M0)               r18.0<1>:ud   r8.0<1;1,0>:ud    9:w               {I@3}
        shl (8|M0)               r9.0<1>:d     r2.0<1;1,0>:d     23:w               {Compacted}
        or (8|M0)                r14.0<1>:d    r14.0<1;1,0>:d    r18.0<1;1,0>:d   {Compacted,I@2}
        add (8|M0)               acc2.0<1>:d   r13.0<1;1,0>:d    -r9.0<1;1,0>:d   {I@2}
        lzd (8|M0)               r16.0<1>:ud   r14.0<1;1,0>:ud                  {I@2}
        add3 (8|M0)              r21.0<1>:d    acc2.0<1;0>:d     r10.0<1;0>:d      r17.0<0>:d      
        add (8|M0)               acc2.0<1>:d   r16.0<1;1,0>:d    1:w               {Compacted,I@2}
        bfn.0x78 (8|M0)          r11.0<1>:ud   r16.0<1;0>:ud     r30.3<0;0>:ud     r30.3<0>:ud      // (~s0|~s1)^~s2
        and (8|M0)               acc2.0<1>:d   acc2.0<1;1,0>:d   31:w              
        shr (8|M0)               r11.0<1>:ud   r8.0<1;1,0>:ud    r11.0<1;1,0>:d   {I@2}
        shl (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    acc2.0<1;1,0>:d 
        add3 (8|M0)              r19.0<1>:d    r2.0<1;0>:d       r16.0<1;0>:d      1:w              
        or (8|M0)                r14.0<1>:d    r14.0<1;1,0>:d    r11.0<1;1,0>:d   {Compacted,I@2}
(W)     mov (1|M0)               r9.0<1>:f     -4.056482e+31:f                               {Compacted}
        mul (8|M0)               acc2.0<1>:f   r21.0<1;1,0>:f    0x3FC90FDA:f              
        shl (8|M0)               r19.0<1>:d    r19.0<1;1,0>:d    23:w               {Compacted,I@2}
        shr (8|M0)               r14.0<1>:ud   r14.0<1;1,0>:ud   9:w               {I@2}
(W)     mov (1|M0)               r13.0<1>:f    1.0:f                               {Compacted}
        mad (8|M0)               acc3.0<1>:f   -acc2.0<1;0>:f    r21.0<1;0>:f      r30.5<0>:f      
        add3 (8|M0)              r14.0<1>:d    r14.0<1;0>:d      -r19.0<1;0>:d     r9.0<0>:d        {A@1}
        shr (8|M0)               r2.0<1>:ud    r7.0<1;1,0>:ud    30:w              
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r21.0<1;0>:f      r30.4<0>:f       {Compacted}
        add3 (8|M0)              r17.0<1>:d    r14.0<1;0>:d      r10.0<1;0>:d      r13.0<0>:d       {A@2}
        add (8|M0)               r14.0<1>:d    r6.0<1;1,0>:d     r2.0<1;1,0>:d    {Compacted,I@2}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r17.0<1;0>:f      r30.5<0>:f       {Compacted,I@2}
        and (8|M0)    (eq)f1.1   null<1>:d     r14.0<1;1,0>:d    1:w               {I@1}
        add (8|M0)               r107.0<1>:f   acc2.0<1;1,0>:f   acc3.0<1;1,0>:f 
        add (8|M0)               acc2.0<1>:f   r107.0<1;1,0>:f   -acc2.0<1;1,0>:f {F@1}
        mul (8|M0)               r54.0<1>:f    r107.0<1;1,0>:f   r107.0<1;1,0>:f  {Compacted}
(W)     mov (1|M0)               r3.12<1>:uw   f1.1<0;1,0>:uw                  
        add (8|M0)               r75.0<1>:f    acc3.0<1;1,0>:f   -acc2.0<1;1,0>:f
(f1.1)  goto (8|M0)                          L35888                  L35888                
L35744:
        mad (8|M0)               acc0.0<1>:f   r30.6<0;0>:f      r54.0<1;0>:f      r30.7<0>:f       {F@2}
        mul (8|M0)               acc1.0<1>:f   r107.0<1;1,0>:f   r54.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   r31.0<0;0>:f      acc0.0<1;0>:f     r54.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r31.1<0;0>:f      acc0.0<1;0>:f     r54.0<1>:f       {Compacted}
        mad (8|M0)               r16.0<1>:f    r31.2<0;0>:f      acc0.0<1;0>:f     r54.0<1>:f       {Compacted}
        mul (8|M0)               acc0.0<1>:f   r16.0<1;1,0>:f    -acc1.0<1;1,0>:f {F@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r75.0<1;0>:f      r32.2<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   -r75.0<1;0>:f     acc0.0<1;0>:f     r54.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r31.3<0>:f      
        add (8|M0)               acc0.0<1>:f   r107.0<1;1,0>:f   -acc0.0<1;1,0>:f
        mov (8|M0)               r110.0<1>:f   -acc0.0<1;1,0>:f                 {Compacted}
        goto (8|M0)                          L35888                  L36144                
L35888:
        join (8|M0)                          L36144                                
L35904:
        mad (8|M0)               acc0.0<1>:f   r31.4<0;0>:f      r54.0<1;0>:f      r31.5<0>:f      
        mov (8|M0)               r6.0<1>:f     (abs)r107.0<1;1,0>:f             {Compacted}
        mad (8|M0)               acc0.0<1>:f   r31.6<0;0>:f      acc0.0<1;0>:f     r54.0<1>:f       {Compacted}
        add (8|M0)               r10.0<1>:d    r6.0<1;1,0>:d     -1050253722:d               {F@2}
        mad (8|M0)               acc0.0<1>:f   r31.7<0;0>:f      acc0.0<1;0>:f     r54.0<1>:f       {Compacted}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r6.0<1;1,0>:ud    0x3F480000:ud             
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r10.0<1;1,0>:ud   0xAE6667:ud              {I@2}
        mad (8|M0)               acc0.0<1>:f   r32.0<0;0>:f      acc0.0<1;0>:f     r54.0<1>:f       {Compacted}
        add (8|M0)               r7.0<1>:d     r6.0<1;1,0>:d     -16777216:d              
        mad (8|M0)               acc0.0<1>:f   r32.1<0;0>:f      acc0.0<1;0>:f     r54.0<1>:f       {Compacted}
        mul (8|M0)               acc1.0<1>:f   r75.0<1;1,0>:f    -r107.0<1;1,0>:f {Compacted}
(f1.1)  sel (8|M0)               r17.0<1>:f    r7.0<1;1,0>:f     0.0:f               {I@1}
        mul (8|M0)               acc0.0<1>:f   r54.0<1;1,0>:f    acc0.0<1;1,0>:f 
(f1.0)  mov (8|M0)               r17.0<1>:ud   0x3E900000:ud                              {F@2}
        mad (8|M0)               acc0.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r54.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   -r17.0<1;0>:f     r54.0<1;0>:f      r32.2<0>:f       {Compacted,I@1}
        add (8|M0)               acc2.0<1>:f   -r17.0<1;1,0>:f   1.0:f               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -acc1.0<1;1,0>:f
        add (8|M0)               r110.0<1>:f   acc2.0<1;1,0>:f   acc0.0<1;1,0>:f 
L36144:
        join (8|M0)                          L36712                                
L36160:
        shl (8|M0)               r8.0<1>:d     r14.0<1;1,0>:d    30:w               {Compacted}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r46.0<1;1,0>:ud   0x7F7FFFFF:ud             
(W)     mov (1|M0)               f1.1<1>:uw    r3.12<0;1,0>:uw                 
        bfn.0x78 (8|M0)          r2.0<1>:ud    r8.0<1;0>:ud      r32.4<0;0>:ud     r110.0<1>:ud     {A@1} // (~s0|~s1)^~s2
        and (8|M0)               r50.0<1>:d    r8.0<1;1,0>:d     -2147483648:d              
(~f1.0) sel (8|M0)               r78.0<1>:f    r2.0<1;1,0>:f     qnan(0x0):f               {I@2}
(f1.1)  goto (8|M0)                          L36520                  L36520                
L36264:
        mov (8|M0)               r6.0<1>:f     (abs)r107.0<1;1,0>:f             {Compacted}
        mad (8|M0)               acc0.0<1>:f   r31.4<0;0>:f      r54.0<1;0>:f      r31.5<0>:f      
        add (8|M0)               r10.0<1>:d    r6.0<1;1,0>:d     -1050253722:d               {F@2}
        mad (8|M0)               acc0.0<1>:f   r31.6<0;0>:f      acc0.0<1;0>:f     r54.0<1>:f       {Compacted}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r10.0<1;1,0>:ud   0xAE6667:ud              {I@1}
        add (8|M0)               r7.0<1>:d     r6.0<1;1,0>:d     -16777216:d              
        mad (8|M0)               acc0.0<1>:f   r31.7<0;0>:f      acc0.0<1;0>:f     r54.0<1>:f       {Compacted}
        mul (8|M0)               acc1.0<1>:f   r75.0<1;1,0>:f    -r107.0<1;1,0>:f {Compacted}
        mad (8|M0)               acc0.0<1>:f   r32.0<0;0>:f      acc0.0<1;0>:f     r54.0<1>:f       {Compacted}
(f1.1)  sel (8|M0)               r17.0<1>:f    r7.0<1;1,0>:f     0.0:f               {I@1}
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r6.0<1;1,0>:ud    0x3F480000:ud              {F@1}
        mad (8|M0)               acc0.0<1>:f   r32.1<0;0>:f      acc0.0<1;0>:f     r54.0<1>:f       {Compacted}
        mul (8|M0)               acc0.0<1>:f   r54.0<1;1,0>:f    acc0.0<1;1,0>:f 
(f1.1)  mov (8|M0)               r17.0<1>:ud   0x3E900000:ud                             
        mad (8|M0)               acc0.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r54.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   -r17.0<1;0>:f     r54.0<1;0>:f      r32.2<0>:f       {Compacted,I@1}
        add (8|M0)               acc2.0<1>:f   -r17.0<1;1,0>:f   1.0:f               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -acc1.0<1;1,0>:f
        add (8|M0)               r102.0<1>:f   acc2.0<1;1,0>:f   acc0.0<1;1,0>:f 
        goto (8|M0)                          L36520                  L36656                
L36520:
        join (8|M0)                          L36656                                
L36536:
        mad (8|M0)               acc0.0<1>:f   r30.6<0;0>:f      r54.0<1;0>:f      r30.7<0>:f      
        mul (8|M0)               acc1.0<1>:f   r107.0<1;1,0>:f   r54.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   r31.0<0;0>:f      acc0.0<1;0>:f     r54.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r31.1<0;0>:f      acc0.0<1;0>:f     r54.0<1>:f       {Compacted}
        mad (8|M0)               r16.0<1>:f    r31.2<0;0>:f      acc0.0<1;0>:f     r54.0<1>:f       {Compacted}
        mul (8|M0)               acc0.0<1>:f   r16.0<1;1,0>:f    -acc1.0<1;1,0>:f {F@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r75.0<1;0>:f      r32.2<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   -r75.0<1;0>:f     acc0.0<1;0>:f     r54.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r31.3<0>:f      
        add (8|M0)               r102.0<1>:f   r107.0<1;1,0>:f   -acc0.0<1;1,0>:f
L36656:
        join (8|M0)                          L36712                                
L36672:
        xor (8|M0)               r8.0<1>:d     r122.0<1;1,0>:d   r102.0<1;1,0>:d  {Compacted,F@1}
        bfn.0x96 (8|M0)          r2.0<1>:ud    r8.0<1;0>:ud      r50.0<1;0>:ud     r46.0<1>:ud      {I@1} // s0^s1^s2
(~f1.0) sel (8|M0)               r77.0<1>:f    r2.0<1;1,0>:f     qnan(0x0):f               {I@1}
L36712:
        join (8|M0)                          L36728                                
L36728:
        add (8|M0)               r76.0<1>:d    r96.0<1;1,0>:d    8:w               {Compacted}
        mov (8|M0)               r2.0<1>:f     r76.0<1;1,0>:ud                  {Compacted,I@1}
        mul (8|M0)               r126.0<1>:f   r2.0<1;1,0>:f     0.0078125:f               {Compacted,F@1}
        cmp (8|M0)    (eq)f1.1   null<1>:d     r126.0<1;1,0>:d   987371264:d               {F@1}
(~f1.1) cmp (8|M0)    (eq)f1.1   null<1>:d     r126.0<1;1,0>:d   969974724:d              
(~f1.1) cmp (8|M0)    (eq)f1.1   null<1>:d     r126.0<1;1,0>:d   998371128:d              
(~f1.1) cmp (8|M0)    (eq)f1.1   null<1>:d     r126.0<1;1,0>:d   992228577:d              
(~f1.1) cmp (8|M0)    (eq)f1.1   null<1>:d     r126.0<1;1,0>:d   1030953463:d              
(f1.1)  cmp (8|M0)    (lt)f1.1   null<1>:ud    r34.6<0;1,0>:ud   0x9A1:uw             
(f1.1)  goto (8|M0)                          L41752                  L41752                
L36864:
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r2.0<1>:ud    r34.3<0;1,0>:d    20:w              
(W)     send.ugm (1|M0)          r6       r2      null:0  a0.0        0x2210A500           {ExBSO,A@1,$5} // wr:1+0, rd:1; load.ugm.d32x3t.a32.bss[a0.0]
(W)     mul (1|M0)               r3.6<1>:f     r6.2<0;1,0>:f     r34.2<0;1,0>:f   {$5.dst}
(W)     mul (1|M0)               r7.3<1>:f     r34.0<0;1,0>:f    r6.2<0;1,0>:f   
(W)     add (1|M0)               r5.7<1>:f     r3.6<0;1,0>:f     -1.0:f               {F@2}
(W)     mov (2|M0)               r7.0<1>:ud    r6.0<1;1,0>:ud                  
(W)     add (1|M0)               r7.4<1>:f     r7.3<0;1,0>:f     r5.7<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.3<1>:f     r7.0<0;1,0>:f     r5.7<0;1,0>:f    {I@1}
(W)     mul (1|M0)               r7.5<1>:f     r7.4<0;1,0>:f     0.25:f               {F@2}
(W)     mul (1|M0)               r10.1<1>:f    r7.4<0;1,0>:f     r7.4<0;1,0>:f   
(W)     add (1|M0)               r8.0<1>:f     -r7.5<0;1,0>:f    0x3EAAAAAB:f               {F@2}
(W)     add (1|M0)               r2.1<1>:f     r33.6<0;1,0>:f    r7.1<0;1,0>:f   
(W)     mul (1|M0)               r9.0<1>:f     r7.4<0;1,0>:f     r8.0<0;1,0>:f    {Compacted,F@2}
(W&~f0.1) sel (1|M0)             r3.7<1>:d     r7.3<0;1,0>:d     0:w              
(W)     add (1|M0)               r10.0<1>:f    r9.0<0;1,0>:f     -0.5:f               {Compacted,F@1}
(W&f0.1) sel (1|M0)              r5.7<1>:d     r7.3<0;1,0>:d     0:w              
(W)     mul (1|M0)               r11.0<1>:f    r10.1<0;1,0>:f    r10.0<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r2.0<1>:f     r33.7<0;1,0>:f    r6.3<0;1,0>:f   
(W)     add (1|M0)               r3.6<1>:f     r2.1<0;1,0>:f     r11.0<0;1,0>:f   {F@2}
(W)     add (1|M0)               r35.5<1>:f    r2.0<0;1,0>:f     r3.7<0;1,0>:f    {A@2}
(W)     add (1|M0)               r35.4<1>:f    r3.6<0;1,0>:f     r5.7<0;1,0>:f    {A@1}
        mul (8|M0)               acc0.0<1>:f   r126.0<1;1,0>:f   4097.0:f              
(W)     add (1|M0)               r12.0<1>:f    r35.5<0;1,0>:f    r35.4<0;1,0>:f   {F@2}
        add (8|M0)               acc1.0<1>:f   r126.0<1;1,0>:f   -acc0.0<1;1,0>:f
(W)     mul (1|M0)               r8.0<1>:f     r12.0<0;1,0>:f    4097.0:f               {F@2}
        add (8|M0)               r19.0<1>:f    acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
(W)     add (1|M0)               r8.1<1>:f     r12.0<0;1,0>:f    r8.0<0;1,0>:f    {Compacted,F@2}
        add (8|M0)               r18.0<1>:f    r126.0<1;1,0>:f   -r19.0<1;1,0>:f  {Compacted,F@2}
(W)     add (1|M0)               r5.7<1>:f     r8.1<0;1,0>:f     -r8.0<0;1,0>:f   {F@2}
        mul (8|M0)               r71.0<1>:f    r19.0<1;1,0>:f    r5.7<0;1,0>:f    {Compacted,F@1}
        mov (8|M0)               r2.0<1>:f     (abs)r71.0<1;1,0>:f              {Compacted,F@1}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r2.0<1;1,0>:ud    0x42819F00:ud              {F@1}
(~f1.0) cmp (8|M0)    (gt)f1.0   null<1>:ud    r126.0<1;1,0>:ud  0x7F7FFFFF:ud             
(~f1.0) cmp (8|M0)    (gt)f1.0   null<1>:d     r34.5<0;1,0>:d    -16777218:d              
(f1.0)  goto (8|M0)                          L37736                  L37736                
L37384:
        mul (8|M0)               acc0.0<1>:f   r71.0<1;1,0>:f    1.442695e+00:f              
(W)     add (1|M0)               r2.0<1>:f     r35.5<0;1,0>:f    -r5.7<0;1,0>:f   {I@4}
        add (8|M0)               r9.0<1>:f     acc0.0<1;1,0>:f   0x4B400000:f               {Compacted}
(W)     add (1|M0)               r3.6<1>:f     r35.4<0;1,0>:f    r2.0<0;1,0>:f    {F@2}
        add (8|M0)               acc0.0<1>:f   r9.0<1;1,0>:f     0xCB400000:f               {Compacted,F@2}
        mul (8|M0)               acc1.0<1>:f   r18.0<1;1,0>:f    r5.7<0;1,0>:f    {Compacted}
        mul (8|M0)               acc2.0<1>:f   r18.0<1;1,0>:f    r3.6<0;1,0>:f    {Compacted,F@3}
        mul (8|M0)               acc3.0<1>:f   acc0.0<1;1,0>:f   0x3F317200:f              
        mul (8|M0)               r8.0<1>:f     r19.0<1;1,0>:f    r3.6<0;1,0>:f    {Compacted}
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   acc2.0<1;1,0>:f 
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   0x35BFBE8E:f              
        add (8|M0)               acc2.0<1>:f   r71.0<1;1,0>:f    -acc3.0<1;1,0>:f
        add (8|M0)               acc1.0<1>:f   r8.0<1;1,0>:f     acc1.0<1;1,0>:f  {F@4}
        add (8|M0)               acc0.0<1>:f   acc2.0<1;1,0>:f   -acc0.0<1;1,0>:f
        shl (8|M0)               r11.0<1>:d    r9.0<1;1,0>:d     23:w               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   0x3C07D9FE:f              
        add (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   0x3D2B8392:f              
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   0x3E2AACAC:f              
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   0x3EFFFF34:f              
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   9.999999e-01:f              
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r8.0<1>:f     acc0.0<1;1,0>:f   1.0:f               {Compacted}
        add (8|M0)               r125.0<1>:d   r11.0<1;1,0>:d    r8.0<1;1,0>:d    {Compacted,A@1}
        goto (8|M0)                          L37736                  L41784                
L37736:
        join (8|M0)                          L41752                                
L37752:
        add (8|M0)               r2.0<1>:d     r126.0<1;1,0>:d   -2139095040:d              
        shr (8|M0)               r116.0<1>:ud  r126.0<1;1,0>:ud  23:w              
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r2.0<1;1,0>:ud    0xC0000000:ud              {I@2}
        and (8|M0)               r37.0<1>:d    r126.0<1;1,0>:d   8388607:d              
(f1.0)  goto (8|M0)                          L38160                  L38160                
L37832:
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r126.0<1;1,0>:ud  0x4B7FFFFF:ud             
(f1.1)  goto (8|M0)                          L38096                  L38096                
L37864:
        add (8|M0)               r2.0<1>:d     r126.0<1;1,0>:d   8388608:d              
        shr (8|M0)               r2.0<1>:ud    r2.0<1;1,0>:ud    23:w               {I@1}
        and (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     31:w               {Compacted,I@1}
        shl (8|M0)               r113.0<1>:d   r126.0<1;1,0>:d   acc0.0<1;1,0>:d 
        and (8|M0)    (eq)f1.0   null<1>:d     r113.0<1;1,0>:d   8388607:d               {I@1}
(~f1.0) goto (8|M0)                          L38032                  L38032                
L37952:
        and (8|M0)    (eq)f1.0   null<1>:d     r113.0<1;1,0>:d   8388608:d              
(W)     mov (1|M0)               r2.0<1>:hf    0x2:hf                             
(f1.0)  sel (8|M0)               r6.0<2>:b     r2.0<0;1,0>:w     1:w               {F@1}
        mov (8|M0)               r9.0<1>:b     r6.0<2;1,0>:b                    {I@1}
        goto (8|M0)                          L38032                  L38208                
L38032:
        join (8|M0)                          L38096                                
L38048:
(W)     mov (1|M0)               r2.0<2>:b     0:w                              
        mov (8|M0)               r9.0<1>:b     r2.0<0;1,0>:b                    {I@1}
        goto (8|M0)                          L38096                  L38208                
L38096:
        join (8|M0)                          L38160                                
L38112:
(W)     mov (1|M0)               r2.0<2>:b     2:w                              
        mov (8|M0)               r9.0<1>:b     r2.0<0;1,0>:b                    {I@1}
        goto (8|M0)                          L38160                  L38208                
L38160:
        join (8|M0)                          L38208                                
L38176:
(W)     mov (1|M0)               r2.0<2>:b     0:w                              
        mov (8|M0)               r9.0<1>:b     r2.0<0;1,0>:b                    {I@1}
L38208:
        join (8|M0)                          L41752                                
L38224:
        bfn.0xF8 (8|M0)          r2.0<1>:ud    r126.0<1;0>:ud    r32.3<0;0>:ud     r116.0<1>:ud     // s0&s1|s2
(W)     mov (1|M0)               r3.12<1>:hf   0x1:hf                             
        cmp (8|M0)    (ne)f1.1   null<1>:d     r2.0<1;1,0>:d     0:w               {I@1}
(f0.0)  sel (8|M0)               r6.0<1>:uw    r3.12<0;1,0>:uw   0x0:uw              {F@1}
(f1.1)  sel (8|M0)               r7.0<1>:uw    r3.12<0;1,0>:uw   0x0:uw             
        and (8|M0)    (ne)f1.1   null<1>:uw    r6.0<1;1,0>:uw    r7.0<1;1,0>:uw   {I@1}
(f1.1)  goto (8|M0)                          L38384                  L38384                
L38336:
        add (8|M0)               r8.0<1>:f     r3.5<0;1,0>:f     r126.0<1;1,0>:f  {Compacted}
        bfn.0xEA (8|M0)          r2.0<1>:ud    r34.1<0;0>:ud     r8.0<1;0>:ud      r32.4<0>:ud      {F@1} // s0|s1&s2
        mul (8|M0)               r125.0<1>:f   r2.0<1;1,0>:f     r2.0<1;1,0>:f    {Compacted,I@1}
        goto (8|M0)                          L38384                  L41784                
L38384:
        join (8|M0)                          L41752                                
L38400:
        cmp (8|M0)    (ne)f1.1   null<1>:d     r116.0<1;1,0>:d   255:w              
(W)     cmp (8|M0)    (ne)f1.0   null<1>:d     r33.5<0;1,0>:d    255:w              
(W)     mov (1|M0)               r2.0<1>:hf    0x1:hf                             
(~f1.1) cmp (8|M0)    (eq)f1.1   null<1>:d     r37.0<1;1,0>:d    0:w              
(W&~f1.0) cmp (8|M0)  (eq)f1.0   null<1>:d     r34.4<0;1,0>:d    0:w              
(f1.1)  sel (8|M0)               r7.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw              {F@1}
(f1.0)  sel (8|M0)               r6.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        and (8|M0)    (ne)f1.0   null<1>:uw    r6.0<1;1,0>:uw    r7.0<1;1,0>:uw   {I@1}
(f1.0)  goto (8|M0)                          L38568                  L38568                
L38544:
        add (8|M0)               r125.0<1>:f   r3.5<0;1,0>:f     r126.0<1;1,0>:f  {Compacted}
        goto (8|M0)                          L38568                  L41784                
L38568:
        join (8|M0)                          L41752                                
L38584:
(W)     mov (1|M0)               f1.1<1>:uw    r35.4<0;1,0>:uw                 
        mov (8|M0)               r95.0<1>:d    r9.0<1;1,0>:ub                  
(f1.1)  goto (8|M0)                          L38736                  L38736                
L38632:
        and (8|M0)               acc0.0<1>:d   r95.0<1;1,0>:d    r32.7<0;1,0>:d   {I@2}
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w              
        or (8|M0)                r2.0<1>:d     r2.0<1;1,0>:d     2408:w               {I@1}
        send.ugm (8|M0)          r6       r2      null:0  a0.0        0x22100500           {ExBSO,A@1,$6} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        mul (8|M0)               r125.0<1>:f   r32.6<0;1,0>:f    r6.0<1;1,0>:f    {Compacted,$6.dst}
        goto (8|M0)                          L38736                  L41784                
L38736:
        join (8|M0)                          L41752                                
L38752:
        cmp (8|M0)    (ne)f1.1   null<1>:d     r116.0<1;1,0>:d   255:w              
(W)     not (1|M0)               f1.1<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
(~f1.1) cmp (8|M0)    (ne)f1.1   null<1>:d     r95.0<1;1,0>:d    0:w              
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     r3.5<0;1,0>:f     -1.0:f               {A@1}
(f1.1)  goto (8|M0)                          L41664                  L41664                
L38824:
        cmp (8|M0)    (ne)f1.0   null<1>:d     r116.0<1;1,0>:d   255:w              
(f1.0)  cmp (8|M0)    (ne)f1.0   null<1>:d     r33.5<0;1,0>:d    255:w              
(~f1.0) goto (8|M0)                          L41408                  L41408                
L38872:
        or (8|M0)     (eq)f1.0   null<1>:d     r95.0<1;1,0>:d    r35.0<0;1,0>:d  
(f1.0)  goto (8|M0)                          L41368                  L41368                
L38904:
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r2.0<1>:ud    r34.7<0;1,0>:d    924:w              
(W)     send.ugm (1|M0)          r6       r2      null:0  a0.0        0x22108500           {ExBSO,A@1,$7} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     mov (1|M0)               r17.3<1>:f    r6.0<0;1,0>:f                    {Compacted,$7.dst}
(W)     add (1|M0)               r6.0<1>:ud    r35.1<0;1,0>:d    960:w               {F@1}
(W)     mul (1|M0)               r3.6<1>:f     r17.3<0;1,0>:f    r33.4<0;1,0>:f  
        sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          r12      r6      null:0  a0.0        0x22109500           {ExBSO,$8} // wr:1+0, rd:1; load.ugm.d32x2t.a32.bss[a0.0]
(W)     and (1|M0)               r3.7<1>:d     r3.6<0;1,0>:d     1966080:d               {F@1}
        and (8|M0)               acc0.0<1>:d   r95.0<1;1,0>:d    r32.7<0;1,0>:d  
(W)     add (1|M0)               r5.7<1>:d     r3.7<0;1,0>:d     131072:d               {I@2}
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   2:w               {$8.src}
(W)     shr (1|M0)               r7.0<1>:ud    r5.7<0;1,0>:ud    18:w               {I@2}
        or (8|M0)                r6.0<1>:d     r6.0<1;1,0>:d     2408:w               {I@2}
(W)     shl (1|M0)               r7.1<1>:d     r7.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r2.1<1>:d     r7.0<0;1,0>:d     3:w               {Compacted}
(W)     add (1|M0)               r8.0<1>:ud    r7.1<0;1,0>:d     1032:w               {I@2}
(W)     add (1|M0)               r13.0<1>:ud   r2.1<0;1,0>:d     1068:w               {I@2}
(W)     send.ugm (1|M0)          r9       r8      null:0  a0.0        0x22108500           {ExBSO,A@2,$9} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$9.src}
(W)     send.ugm (1|M0)          r8       r13     null:0  a0.0        0x22109500           {ExBSO,A@1,$10} // wr:1+0, rd:1; load.ugm.d32x2t.a32.bss[a0.0]
        send.ugm (8|M0)          r125     r6      null:0  a0.0        0x22100500           {ExBSO,$11} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (2|M0)               r17.0<1>:f    r12.0<1;1,0>:f                   {Compacted,$8.dst}
(W)     add (1|M0)               r14.5<1>:f    r17.0<0;1,0>:f    r33.3<0;1,0>:f   {F@1}
(W)     mov (1|M0)               r17.2<1>:f    r9.0<0;1,0>:f                    {Compacted,$9.dst}
(W)     mul (1|M0)               r10.0<1>:f    r3.6<0;1,0>:f     r17.2<0;1,0>:f   {F@1}
(W)     and (1|M0)               r10.1<1>:d    r10.0<0;1,0>:d    507904:d               {F@1}
(W)     add (1|M0)               r11.0<1>:d    r10.1<0;1,0>:d    16384:w               {I@1}
(W)     shr (1|M0)               r2.0<1>:ud    r11.0<0;1,0>:ud   15:w               {I@1}
(W)     shl (1|M0)               r2.2<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     shl (1|M0)               r5.7<1>:d     r2.0<0;1,0>:d     3:w               {Compacted}
(W)     add (1|M0)               r14.0<1>:ud   r2.2<0;1,0>:d     1140:w               {I@2}
(W)     add (1|M0)               r15.0<1>:ud   r5.7<0;1,0>:d     1208:w               {I@2}
(W)     send.ugm (1|M0)          r9       r14     null:0  a0.0        0x22108500           {ExBSO,A@2,$12} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r16      r15     null:0  a0.0        0x22109500           {ExBSO,A@1,$13} // wr:1+0, rd:1; load.ugm.d32x2t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$13.src}
(W)     mov (2|M0)               r15.0<1>:f    r8.0<1;1,0>:f                    {Compacted,$10.dst}
        sync.nop                             null                             {Compacted,$12.src}
(W)     add (1|M0)               r14.4<1>:f    r14.5<0;1,0>:f    r15.0<0;1,0>:f   {F@1}
(W)     mov (1|M0)               r14.7<1>:f    r9.0<0;1,0>:f                    {Compacted,$12.dst}
(W)     mov (2|M0)               r14.0<1>:f    r16.0<1;1,0>:f                   {Compacted,$13.dst}
(W)     mul (1|M0)               r14.6<1>:f    r10.0<0;1,0>:f    r14.7<0;1,0>:f   {F@2}
(W)     add (1|M0)               r14.3<1>:f    r14.4<0;1,0>:f    r14.0<0;1,0>:f   {F@2}
(W)     add (1|M0)               r14.2<1>:f    r14.6<0;1,0>:f    0xBFB88000:f               {F@2}
(W)     add (1|M0)               r35.5<1>:f    r14.3<0;1,0>:f    r14.2<0;1,0>:f   {F@1}
(W)     shr (1|M0)               r2.0<1>:ud    r35.5<0;1,0>:ud   23:w               {F@1}
(W)     and (1|M0)               r3.6<1>:d     r2.0<0;1,0>:d     255:w               {Compacted,I@1}
        add (8|M0)               r21.0<1>:d    r3.6<0;1,0>:d     r116.0<1;1,0>:d  {Compacted,I@1}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r21.0<1;1,0>:ud   0x109:uw              {I@1}
(f1.0)  goto (8|M0)                          L39696                  L39696                
L39576:
(W)     shr (1|M0)               r2.0<1>:ud    r35.5<0;1,0>:ud   29:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
(W)     and (1|M0)               r3.6<1>:d     r2.0<0;1,0>:d     4:w               {Compacted,I@2}
        sync.nop                             null                             {Compacted,$11.src}
(W)     add (1|M0)               r6.0<1>:ud    r3.6<0;1,0>:d     2396:w               {I@1}
(W)     send.ugm (1|M0)          r7       r6      null:0  a0.0        0x22108500           {ExBSO,A@1,$14} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     mul (1|M0)               r5.7<1>:f     r7.0<0;1,0>:f     r7.0<0;1,0>:f    {Compacted,$14.dst}
        sync.nop                             null                             {Compacted,$11.dst}
        mul (8|M0)               r125.0<1>:f   r125.0<1;1,0>:f   r5.7<0;1,0>:f    {Compacted,F@1}
        goto (8|M0)                          L39696                  L41784                
L39696:
        join (8|M0)                          L41368                                
L39712:
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r21.0<1;1,0>:ud   0xC0:uw             
(~f1.1) goto (8|M0)                          L41368                  L41784                
L39744:
(W)     mul (1|M0)               r11.0<1>:f    r17.3<0;1,0>:f    r17.2<0;1,0>:f  
(W)     add (1|M0)               r2.0<1>:f     r33.3<0;1,0>:f    -r14.5<0;1,0>:f 
(W)     mul (1|M0)               r12.0<1>:f    r11.0<0;1,0>:f    r14.7<0;1,0>:f   {Compacted,F@2}
(W)     add (1|M0)               r3.6<1>:f     r17.0<0;1,0>:f    r2.0<0;1,0>:f    {Compacted,F@2}
(W)     mul (1|M0)               r2.0<1>:f     r12.0<0;1,0>:f    4097.0:f               {F@2}
(W)     add (1|M0)               r3.7<1>:f     r14.5<0;1,0>:f    -r14.4<0;1,0>:f 
(W)     add (1|M0)               r2.1<1>:f     r2.0<0;1,0>:f     -r12.0<0;1,0>:f  {Compacted,F@2}
(W)     add (1|M0)               r6.0<1>:f     r14.4<0;1,0>:f    -r14.3<0;1,0>:f  {$11.src}
(W)     add (1|M0)               r12.1<1>:f    r2.0<0;1,0>:f     -r2.1<0;1,0>:f   {F@2}
(W)     add (1|M0)               r5.7<1>:f     r15.0<0;1,0>:f    r3.7<0;1,0>:f   
(W)     add (1|M0)               r7.0<1>:f     r14.0<0;1,0>:f    r6.0<0;1,0>:f    {Compacted,F@3}
(W)     mul (1|M0)               r6.0<1>:f     r33.2<0;1,0>:f    r12.1<0;1,0>:f   {F@3}
(W)     add (1|M0)               r13.0<1>:f    r12.0<0;1,0>:f    -r12.1<0;1,0>:f  {Compacted}
(W)     mul (1|M0)               r3.7<1>:f     r33.1<0;1,0>:f    r12.1<0;1,0>:f  
(W)     add (1|M0)               r7.1<1>:f     r3.6<0;1,0>:f     r5.7<0;1,0>:f    {F@5}
(W)     add (1|M0)               r3.6<1>:f     r6.0<0;1,0>:f     -r14.6<0;1,0>:f  {F@4}
(W)     add (1|M0)               r8.0<1>:f     r7.1<0;1,0>:f     r7.0<0;1,0>:f    {Compacted,F@2}
(W)     add (1|M0)               r5.7<1>:f     r3.7<0;1,0>:f     r3.6<0;1,0>:f    {F@2}
(W)     mul (1|M0)               r7.0<1>:f     r33.2<0;1,0>:f    r13.0<0;1,0>:f   {Compacted}
(W)     mul (1|M0)               r8.1<1>:f     r33.1<0;1,0>:f    r13.0<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r9.0<1>:f     r17.1<0;1,0>:f    r8.0<0;1,0>:f    {Compacted,F@4}
(W)     add (1|M0)               r8.0<1>:f     r7.0<0;1,0>:f     r5.7<0;1,0>:f    {Compacted,F@3}
(W)     add (1|M0)               r10.0<1>:f    r15.1<0;1,0>:f    r9.0<0;1,0>:f    {Compacted,F@2}
(W)     add (1|M0)               r9.1<1>:f     r8.1<0;1,0>:f     r8.0<0;1,0>:f    {Compacted,F@2}
(W)     add (1|M0)               r35.4<1>:f    r14.1<0;1,0>:f    r10.0<0;1,0>:f   {F@2}
(W)     add (1|M0)               r9.5<1>:f     r14.2<0;1,0>:f    r9.1<0;1,0>:f    {F@2}
(W)     add (1|M0)               r9.0<1>:f     r14.3<0;1,0>:f    -r35.5<0;1,0>:f 
(W)     mul (1|M0)               r2.0<1>:f     r9.5<0;1,0>:f     0x3DAB1EA1:f               {F@2}
(W)     add (1|M0)               r9.4<1>:f     r14.2<0;1,0>:f    r9.0<0;1,0>:f    {F@2}
(W)     add (1|M0)               r9.2<1>:f     -r2.0<0;1,0>:f    0x3E246F69:f               {F@2}
(W)     add (1|M0)               r7.0<1>:f     r9.4<0;1,0>:f     r9.1<0;1,0>:f    {F@2}
(W)     mul (1|M0)               r6.0<1>:f     r9.5<0;1,0>:f     r9.2<0;1,0>:f    {F@2}
(W)     add (1|M0)               r7.4<1>:f     r35.4<0;1,0>:f    r7.0<0;1,0>:f    {F@2}
(W)     add (1|M0)               r10.0<1>:f    r6.0<0;1,0>:f     0xBEB1C35D:f               {F@2}
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
(W)     mul (1|M0)               r3.6<1>:f     r9.5<0;1,0>:f     r10.0<0;1,0>:f   {F@1}
(W)     add (1|M0)               r11.0<1>:f    r3.6<0;1,0>:f     8.941205e-04:f               {F@1}
(W)     mul (1|M0)               r7.1<1>:f     r9.5<0;1,0>:f     r11.0<0;1,0>:f   {F@1}
(W)     add (1|M0)               r7.5<1>:f     r35.5<0;1,0>:f    r7.1<0;1,0>:f    {F@1}
(W)     add (1|M0)               r8.1<1>:f     r7.4<0;1,0>:f     r7.5<0;1,0>:f    {F@1}
(W)     add (1|M0)               r5.7<1>:f     r35.5<0;1,0>:f    -r7.5<0;1,0>:f  
(W)     mul (1|M0)               r6.1<1>:f     r8.1<0;1,0>:f     4097.0:f               {F@2}
(W)     add (1|M0)               r2.0<1>:f     r7.5<0;1,0>:f     -r8.1<0;1,0>:f  
(W)     add (1|M0)               r3.6<1>:f     r6.1<0;1,0>:f     -r8.1<0;1,0>:f   {F@2}
(W)     add (1|M0)               r8.0<1>:f     r7.1<0;1,0>:f     r5.7<0;1,0>:f   
(W)     add (1|M0)               r10.0<1>:f    r6.1<0;1,0>:f     -r3.6<0;1,0>:f   {F@2}
(W)     add (1|M0)               r8.2<1>:f     r7.4<0;1,0>:f     r2.0<0;1,0>:f   
        mul (8|M0)               acc0.0<1>:f   r19.0<1;1,0>:f    r10.0<0;1,0>:f   {Compacted,F@2}
(W)     add (1|M0)               r6.0<1>:f     r8.0<0;1,0>:f     r8.2<0;1,0>:f    {Compacted,F@2}
        add (8|M0)               r7.0<1>:f     acc0.0<1;1,0>:f   98304.0:f               {Compacted}
        mul (8|M0)               r2.0<1>:f     r126.0<1;1,0>:f   r6.0<0;1,0>:f    {Compacted,F@2}
        shl (8|M0)               r6.0<1>:d     r7.0<1;1,0>:d     3:w               {Compacted,A@1}
(W)     add (1|M0)               r9.0<1>:f     r8.1<0;1,0>:f     -r10.0<0;1,0>:f  {Compacted}
        and (8|M0)               acc2.0<1>:d   r6.0<1;1,0>:d     1016:w               {Compacted,I@1}
        mul (8|M0)               acc1.0<1>:f   r18.0<1;1,0>:f    r9.0<0;1,0>:f    {Compacted,F@1}
        add (8|M0)               r6.0<1>:d     acc2.0<1;1,0>:d   1344:w              
        mul (8|M0)               acc2.0<1>:f   r19.0<1;1,0>:f    r9.0<0;1,0>:f    {Compacted,A@1}
        send.ugm (8|M0)          r82      r6      null:0  a0.0        0x22201500           {ExBSO,$15} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        mul (8|M0)               acc3.0<1>:f   r18.0<1;1,0>:f    r10.0<0;1,0>:f   {Compacted}
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   acc2.0<1;1,0>:f 
        add (8|M0)               acc2.0<1>:f   r7.0<1;1,0>:f     -98304.0:f               {Compacted}
        add (8|M0)               acc1.0<1>:f   acc3.0<1;1,0>:f   acc1.0<1;1,0>:f 
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -acc2.0<1;1,0>:f
        add (8|M0)               acc1.0<1>:f   r2.0<1;1,0>:f     acc1.0<1;1,0>:f 
        shl (8|M0)               r16.0<1>:d    r7.0<1;1,0>:d     10:w               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        asr (8|M0)               r70.0<1>:d    r16.0<1;1,0>:d    17:w               {Compacted,I@1}
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   5.550411e-02:f              
        add (8|M0)               r8.0<1>:f     acc1.0<1;1,0>:f   2.402265e-01:f              
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   r8.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r8.0<1>:f     acc1.0<1;1,0>:f   6.931472e-01:f              
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r8.0<1;1,0>:f    {Compacted,F@1}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r82.0<1;1,0>:f   {Compacted,$15.dst}
        add (8|M0)               r122.0<1>:f   acc0.0<1;1,0>:f   r83.0<1;1,0>:f   {Compacted}
        add (8|M0)               r55.0<1>:f    r82.0<1;1,0>:f    r122.0<1;1,0>:f  {Compacted,F@1}
        shr (8|M0)               r2.0<1>:ud    r55.0<1;1,0>:ud   23:w               {F@1}
        and (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     255:w               {Compacted,I@1}
        add (8|M0)               r105.0<1>:d   acc0.0<1;1,0>:d   r70.0<1;1,0>:d  
        cmp (8|M0)    (lt)f1.0   null<1>:d     r105.0<1;1,0>:d   255:w               {I@1}
(f1.0)  goto (8|M0)                          L40800                  L40800                
L40776:
        mul (8|M0)               r125.0<1>:f   r125.0<1;1,0>:f   inf:f               {Compacted,$11.dst}
        goto (8|M0)                          L40800                  L41784                
L40800:
        join (8|M0)                          L41368                                
L40816:
        cmp (8|M0)    (gt)f1.1   null<1>:d     r105.0<1;1,0>:d   0:w              
(f1.1)  goto (8|M0)                          L41296                  L41296                
L40848:
        cmp (8|M0)    (gt)f1.0   null<1>:d     r105.0<1;1,0>:d   -10:w              
(f1.0)  goto (8|M0)                          L41056                  L41056                
L40880:
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r105.0<1;1,0>:ud  0xFFFFFFDF:ud             
(f1.1)  goto (8|M0)                          L40944                  L40944                
L40912:
        sync.nop                             null                             {Compacted,$11.dst}
        mul (8|M0)               r125.0<1>:f   r125.0<1;1,0>:f   0.0:f               {Compacted,F@1}
        goto (8|M0)                          L40944                  L41784                
L40944:
        join (8|M0)                          L41056                                
L40960:
        shl (8|M0)               r6.0<1>:d     r70.0<1;1,0>:d    23:w               {Compacted}
        sync.nop                             null                             {Compacted,$11.dst}
        mul (8|M0)               acc0.0<1>:f   r125.0<1;1,0>:f   5.421011e-20:f               {Compacted,F@1}
        add (8|M0)               acc2.0<1>:d   r6.0<1;1,0>:d     1602224128:d               {I@1}
        and (8|M0)               r6.0<1>:d     acc2.0<1;1,0>:d   2139095040:d              
        mul (8|M0)               r7.0<1>:f     r55.0<1;1,0>:f    r6.0<1;1,0>:f    {Compacted,I@1}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r125.0<1>:f   acc0.0<1;1,0>:f   0.0:f               {Compacted}
        goto (8|M0)                          L41056                  L41784                
L41056:
        join (8|M0)                          L41296                                
L41072:
        mul (8|M0)               acc0.0<1>:f   r55.0<1;1,0>:f    4097.0:f              
        shl (8|M0)               r7.0<1>:d     r70.0<1;1,0>:d    23:w               {Compacted,F@3}
        add (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   -r55.0<1;1,0>:f  {Compacted}
        add (8|M0)               acc2.0<1>:d   r7.0<1;1,0>:d     1602224128:d               {I@1}
        add (8|M0)               r10.0<1>:f    r82.0<1;1,0>:f    -r55.0<1;1,0>:f  {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -acc1.0<1;1,0>:f
        and (8|M0)               r7.0<1>:d     acc2.0<1;1,0>:d   2139095040:d              
        add (8|M0)               acc1.0<1>:f   r122.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted,F@2}
        mul (8|M0)               acc2.0<1>:f   acc0.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,I@1}
        add (8|M0)               acc0.0<1>:f   r55.0<1;1,0>:f    -acc0.0<1;1,0>:f
        mul (8|M0)               r9.0<1>:f     r125.0<1;1,0>:f   5.421011e-20:f               {Compacted,$11.dst}
        add (8|M0)               acc0.0<1>:f   acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mul (8|M0)               acc1.0<1>:f   r9.0<1;1,0>:f     acc2.0<1;1,0>:f  {F@2}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
        mul (8|M0)               acc0.0<1>:f   r9.0<1;1,0>:f     acc0.0<1;1,0>:f 
        add (8|M0)               acc0.0<1>:f   acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        add (8|M0)               r125.0<1>:f   acc0.0<1;1,0>:f   0.0:f               {Compacted}
        goto (8|M0)                          L41296                  L41784                
L41296:
        join (8|M0)                          L41368                                
L41312:
        shl (8|M0)               r8.0<1>:d     r105.0<1;1,0>:d   23:w               {Compacted}
        bfn.0xEA (8|M0)          r8.0<1>:ud    r8.0<1;0>:ud      r55.0<1;0>:ud     r32.5<0>:ud      {I@1} // s0|s1&s2
        sync.nop                             null                             {Compacted,$11.dst}
        mul (8|M0)               r125.0<1>:f   r125.0<1;1,0>:f   r8.0<1;1,0>:f    {Compacted,A@1}
        goto (8|M0)                          L41368                  L41784                
L41368:
        join (8|M0)                          L41408                                
L41384:
        mov (8|M0)               r125.0<1>:f   qnan(0x0):f                               {Compacted,$11.dst}
        goto (8|M0)                          L41408                  L41784                
L41408:
        join (8|M0)                          L41664                                
L41424:
(W)     mov (1|M0)               f1.0<1>:uw    r35.5<0;1,0>:uw                 
(f1.0)  goto (8|M0)                          L41624                  L41624                
L41456:
        and (8|M0)               acc0.0<1>:d   r95.0<1;1,0>:d    r32.7<0;1,0>:d  
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   2:w               {$11.src}
(W)     mov (1|M0)               f1.1<1>:uw    r35.6<0;1,0>:uw                 
        or (8|M0)                r6.0<1>:d     r6.0<1;1,0>:d     2408:w               {I@2}
        mul (8|M0)               r2.0<1>:f     r32.6<0;1,0>:f    r126.0<1;1,0>:f  {Compacted}
        sync.nop                             null                             {Compacted,I@1}
        send.ugm (8|M0)          r7       r6      null:0  a0.0        0x22100500           {ExBSO,$0} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(f1.1)  mov (8|M0)               r2.0<1>:f     inf:f                              
        sync.allwr                           ($0,$11)                
        mul (8|M0)               r125.0<1>:f   r2.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,F@1}
        goto (8|M0)                          L41624                  L41784                
L41624:
        join (8|M0)                          L41664                                
L41640:
        mov (8|M0)               r125.0<1>:f   0.0:f                               {Compacted,$11.dst}
        goto (8|M0)                          L41664                  L41784                
L41664:
        join (8|M0)                          L41752                                
L41680:
        shl (8|M0)               r2.0<1>:d     r95.0<1;1,0>:d    2:w               {Compacted,F@2}
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        or (8|M0)                r2.0<1>:d     r2.0<1;1,0>:d     2408:w               {I@2}
        send.ugm (8|M0)          r125     r2      null:0  a0.0        0x22100500           {ExBSO,A@1,$11} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        goto (8|M0)                          L41752                  L41784                
L41752:
        join (8|M0)                          L41784                                
L41768:
        mov (8|M0)               r125.0<1>:f   0x3F7FFFFF:f                               {$11.dst}
L41784:
        join (8|M0)                          L41800                                
L41800:
        sync.nop                             null                             {Compacted,$11.dst}
        and (8|M0)    (eq)f1.1   r2.0<1>:d     r125.0<1;1,0>:d   2139095040:d               {F@1}
(W)     mov (1|M0)               r3.6<1>:f     0x4F800000:f                               {Compacted}
(W)     mov (1|M0)               r5.14<1>:hf   0x1:hf                             
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r2.0<1;1,0>:ud    0x64000000:ud              {I@1}
(f1.1)  sel (8|M0)               r6.0<1>:f     r3.6<0;1,0>:f     1.0:f               {F@2}
        cmp (8|M0)    (eq)f1.1   null<1>:d     r2.0<1;1,0>:d     0:w               {F@1}
(f1.0)  mov (8|M0)               r6.0<1>:f     0x2F800000:f                              
        and (8|M0)    (eq)f1.0   null<1>:d     r125.0<1;1,0>:d   8388607:d               {F@1}
(f1.1)  sel (8|M0)               r8.0<1>:uw    r5.14<0;1,0>:uw   0x0:uw             
        mul (8|M0)               r7.0<1>:f     r125.0<1;1,0>:f   r6.0<1;1,0>:f    {Compacted}
(f1.0)  sel (8|M0)               r9.0<1>:uw    r5.14<0;1,0>:uw   0x0:uw             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r7.0<1>:f     r7.0<1;1,0>:f                    {$1}
        or (8|M0)     (ne)f1.1   null<1>:uw    r8.0<1;1,0>:uw    r9.0<1;1,0>:uw   {I@1}
(W)     shl (1|M0) r8.0<1>:ud r58.1<0;1,0>:ud 8:w {A@1}
(W)     add (1|M0) r8.0<1>:ud r8.0<0;1,0>:ud 128:uw {A@1}
(W)     send.ugm (1|M0) r1 r8 null:0 a0.2 0x2210C500 {ExBSO,A@1,$15}
        sync.nop null {$15.dst}
        mul (8|M0) acc0.0<1>:f r7.0<1;1,0>:f r1.0<1;1,0>:f {$1.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r6.0<1;1,0>:f    {Compacted}
(W)     not (1|M0)               f1.1<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     r1.0<1;1,0>:f     r125.0<1;1,0>:f {I@1}
(~f1.1) sel (8|M0)               r38.0<1>:f    acc0.0<1;1,0>:f   1.0:f              
        cmp (8|M0)    (gt)f1.1   null<1>:f     (abs)r38.0<1;1,0>:f  10000.0:f            {F@1}
        mov (8|M0)               r50.0<1>:f    (abs)r38.0<1;1,0>:f              {Compacted}
(f1.1)  goto (8|M0)                          L42480                  L42480                
L42104:
        add (8|M0)               acc0.0<1>:f   r38.0<1;1,0>:f    0x3FC90FDB:f              
        mad (8|M0)               r12.0<1>:f    r29.0<0;0>:f      (abs)r38.0<1;0>:f  r29.1<0>:f     
        mad (8|M0)               r8.0<1>:f     r29.0<0;0>:f      acc0.0<1;0>:f     r29.1<0>:f       {Compacted}
        shl (8|M0)               r10.0<1>:d    r12.0<1;1,0>:d    31:w               {Compacted,F@2}
        shl (8|M0)               r6.0<1>:d     r8.0<1;1,0>:d     31:w               {Compacted,F@1}
        add (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     0xCB400000:f               {Compacted}
        add (8|M0)               acc1.0<1>:f   r12.0<1;1,0>:f    0xCB400000:f               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -0.5:f               {Compacted}
        mad (8|M0)               acc2.0<1>:f   (abs)r38.0<1;0>:f  acc1.0<1;0>:f    r29.2<0>:f      
        mad (8|M0)               acc3.0<1>:f   r38.0<1;0>:f      acc0.0<1;0>:f     r29.2<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     acc0.0<1;0>:f     r29.3<0>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     acc0.0<1;0>:f     r29.4<0>:f      
        mad (8|M0)               r7.0<1>:f     acc3.0<1;0>:f     acc0.0<1;0>:f     r29.5<0>:f      
        mad (8|M0)               acc0.0<1>:f   acc2.0<1;0>:f     acc1.0<1;0>:f     r29.3<0>:f      
        mul (8|M0)               r9.0<1>:f     r7.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,F@2}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r29.4<0>:f      
        xor (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     r7.0<1;1,0>:d    {Compacted,I@1}
        mad (8|M0)               acc2.0<1>:f   r29.6<0;0>:f      r9.0<1;0>:f       r29.7<0>:f       {F@2}
        mad (8|M0)               r7.0<1>:f     acc0.0<1;0>:f     acc1.0<1;0>:f     r29.5<0>:f       {I@1}
        mad (8|M0)               acc0.0<1>:f   r30.0<0;0>:f      acc2.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               r13.0<1>:f    r7.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,F@2}
        mad (8|M0)               acc0.0<1>:f   r30.1<0;0>:f      acc0.0<1;0>:f     r9.0<1>:f        {Compacted}
        mad (8|M0)               acc1.0<1>:f   r29.6<0;0>:f      r13.0<1;0>:f      r29.7<0>:f       {F@2}
        mul (8|M0)               acc0.0<1>:f   r9.0<1;1,0>:f     acc0.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   r30.0<0;0>:f      acc1.0<1;0>:f     r13.0<1>:f       {Compacted}
        mad (8|M0)               r81.0<1>:f    r6.0<1;0>:f       acc0.0<1;0>:f     r6.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r30.1<0;0>:f      acc1.0<1;0>:f     r13.0<1>:f       {Compacted}
        xor (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    r7.0<1;1,0>:d    {Compacted}
        mul (8|M0)               acc0.0<1>:f   r13.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (8|M0)               r8.0<1>:f     r10.0<1;0>:f      acc0.0<1;0>:f     r10.0<1>:f       {Compacted,I@1}
        bfn.0x78 (8|M0)          r80.0<1>:ud   r38.0<1;0>:ud     r32.4<0;0>:ud     r8.0<1>:ud       {F@1} // (~s0|~s1)^~s2
        goto (8|M0)                          L42480                  L45544                
L42480:
        join (8|M0)                          L45544                                
L42496:
        bfn.0xF8 (8|M0)          r2.0<1>:ud    r50.0<1;0>:ud     r32.3<0;0>:ud     r30.2<0>:ud      // s0&s1|s2
        shr (8|M0)               r8.0<1>:ud    r50.0<1;1,0>:ud   23:w              
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x63AB:uw              {I@2}
        mach (8|M0)              r6.0<1>:d     r2.0<1;1,0>:d     -28220501:d              
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x63AB:uw             
        mach (8|M0)              r7.0<1>:d     r2.0<1;1,0>:ud    0xFE5163AB:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x9041:uw             
        mach (8|M0)              r9.0<1>:d     r2.0<1;1,0>:d     1011060801:d              
(W)     mov (1|M0)               r3.12<1>:hf   -qnan(0x1E0):hf                             
        addc (8|M0)              r10.0<1>:ud   r9.0<1;1,0>:ud    r7.0<1;1,0>:ud   {AccWrEn,Compacted,I@1}
        mov (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x9041:uw             
        mach (8|M0)              r12.0<1>:d    r2.0<1;1,0>:ud    0x3C439041:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x9599:uw             
        add (8|M0)               r13.0<1>:d    r12.0<1;1,0>:d    r11.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r14.0<1>:d    r2.0<1;1,0>:d     -614296167:d              
        addc (8|M0)              r15.0<1>:ud   r13.0<1;1,0>:ud   r14.0<1;1,0>:ud  {AccWrEn,Compacted,I@1}
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x9599:uw             
        mach (8|M0)              r17.0<1>:d    r2.0<1;1,0>:ud    0xDB629599:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0xDDC0:uw             
        add (8|M0)               r18.0<1>:d    r17.0<1;1,0>:d    r16.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r7.0<1>:d     r2.0<1;1,0>:d     -181084736:d              
        add (8|M0)               r16.0<1>:d    -r8.0<1;1,0>:d    24:w               {Compacted}
        addc (8|M0)              r19.0<1>:ud   r18.0<1;1,0>:ud   r7.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        and (8|M0)               r16.0<1>:d    r16.0<1;1,0>:d    31:w               {Compacted,I@2}
        mov (8|M0)               r20.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0xDDC0:uw             
        mach (8|M0)              r9.0<1>:d     r2.0<1;1,0>:ud    0xF534DDC0:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x57D1:uw             
        add (8|M0)               r12.0<1>:d    r9.0<1;1,0>:d     r20.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r13.0<1>:d    r2.0<1;1,0>:d     -64530479:d              
        addc (8|M0)              r21.0<1>:ud   r12.0<1;1,0>:ud   r13.0<1;1,0>:ud  {AccWrEn,Compacted,I@1}
        mov (8|M0)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x57D1:uw             
        mach (8|M0)              r14.0<1>:d    r2.0<1;1,0>:ud    0xFC2757D1:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x1529:uw             
        add (8|M0)               r17.0<1>:d    r14.0<1;1,0>:d    r22.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r7.0<1>:d     r2.0<1;1,0>:d     1313084713:d              
        addc (8|M0)              r23.0<1>:ud   r17.0<1;1,0>:ud   r7.0<1;1,0>:ud   {AccWrEn,Compacted,I@1}
        add (8|M0)               r17.0<1>:d    r8.0<1;1,0>:d     -120:w               {Compacted}
        mov (8|M0)               r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x1529:uw             
        mach (8|M0)              r9.0<1>:d     r2.0<1;1,0>:ud    0x4E441529:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x836E:uw             
        add (8|M0)               r18.0<1>:d    r9.0<1;1,0>:d     r24.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r12.0<1>:d    r2.0<1;1,0>:d     -1560706194:d              
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r17.0<1;1,0>:ud   0x1F:uw             
        addc (8|M0)              r25.0<1>:ud   r18.0<1;1,0>:ud   r12.0<1;1,0>:ud  {AccWrEn,Compacted,I@2}
        and (8|M0)               r20.0<1>:d    r17.0<1;1,0>:d    31:w               {Compacted}
        mov (8|M0)               r26.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x836E:uw             
        mach (8|M0)              r13.0<1>:d    r2.0<1;1,0>:ud    0xA2F9836E:ud              {AccWrEn}
(f1.0)  sel (8|M0)               acc2.0<1>:d   r3.12<0;1,0>:w    0:w               {F@1}
        add (8|M0)               r14.0<1>:d    r13.0<1;1,0>:d    r26.0<1;1,0>:d   {Compacted,I@2}
        add3 (8|M0)              r13.0<1>:d    acc2.0<1;0>:d     r8.0<1;0>:d       -120:w              
(f1.0)  sel (8|M0)               r27.0<1>:d    r19.0<1;1,0>:d    r21.0<1;1,0>:d  
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r13.0<1;1,0>:ud   0x1F:uw              {I@2}
(f1.0)  sel (8|M0)               r28.0<1>:d    r15.0<1;1,0>:d    r19.0<1;1,0>:d  
(f1.0)  sel (8|M0)               r18.0<1>:d    r6.0<1;1,0>:d     r10.0<1;1,0>:d  
(f1.0)  sel (8|M0)               r7.0<1>:d     r23.0<1;1,0>:d    r25.0<1;1,0>:d  
(f1.1)  sel (8|M0)               r19.0<1>:d    r3.12<0;1,0>:w    0:w              
(f1.0)  sel (8|M0)               r9.0<1>:d     r21.0<1;1,0>:d    r23.0<1;1,0>:d  
        add3 (8|M0)              r6.0<1>:d     r19.0<1;0>:d      acc2.0<1;0>:d     r17.0<1>:d       {I@2}
(f1.0)  sel (8|M0)               acc2.0<1>:d   r10.0<1;1,0>:d    r15.0<1;1,0>:d  
(f1.0)  mov (8|M0)               r14.0<1>:f    r25.0<1;1,0>:f                  
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r6.0<1;1,0>:ud    0x1F:uw              {A@1}
(f1.1)  mov (8|M0)               r14.0<1>:f    r7.0<1;1,0>:f                   
(f1.1)  mov (8|M0)               r7.0<1>:f     r9.0<1;1,0>:f                   
(f1.1)  mov (8|M0)               r9.0<1>:f     r27.0<1;1,0>:f                  
(f1.0)  sel (8|M0)               r10.0<1>:d    r3.12<0;1,0>:w    0:w              
(f1.1)  mov (8|M0)               r27.0<1>:f    r28.0<1;1,0>:f                  
(f1.1)  mov (8|M0)               r28.0<1>:d    acc2.0<1;1,0>:d                  {F@1}
        add3 (8|M0)              r10.0<1>:d    r10.0<1;0>:d      r19.0<1;0>:d      r13.0<1>:d       {I@2}
(~f1.1) mov (8|M0)               r18.0<1>:d    acc2.0<1;1,0>:d                 
(f1.0)  mov (8|M0)               r14.0<1>:f    r7.0<1;1,0>:f                   
(~f1.0) mov (8|M0)               r18.0<1>:f    r28.0<1;1,0>:f                   {A@1}
(f1.0)  mov (8|M0)               r7.0<1>:f     r9.0<1;1,0>:f                   
(f1.0)  mov (8|M0)               r9.0<1>:f     r27.0<1;1,0>:f                  
(f1.0)  mov (8|M0)               r27.0<1>:f    r28.0<1;1,0>:f                  
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r10.0<1;1,0>:ud   0x1F:uw              {F@1}
(W)     mov (1|M0)               r17.0<1>:f    0.5:f                               {Compacted}
(f1.0)  sel (8|M0)               r11.0<1>:d    r7.0<1;1,0>:d     r14.0<1;1,0>:d  
(f1.0)  sel (8|M0)               r12.0<1>:d    r9.0<1;1,0>:d     r7.0<1;1,0>:d   
(f1.0)  sel (8|M0)               r15.0<1>:d    r3.12<0;1,0>:w    0:w              
(f1.0)  sel (8|M0)               r2.0<1>:d     r27.0<1;1,0>:d    r9.0<1;1,0>:d   
(f1.0)  sel (8|M0)               r6.0<1>:d     r18.0<1;1,0>:d    r27.0<1;1,0>:d  
        shl (8|M0)               r21.0<1>:d    r11.0<1;1,0>:d    r20.0<1;1,0>:d   {Compacted,I@5}
        shr (8|M0)               r22.0<1>:ud   r12.0<1;1,0>:ud   r16.0<1;1,0>:d   {I@5}
        cmp (8|M0)    (eq)f1.0   null<1>:d     r15.0<1;1,0>:d    -r10.0<1;1,0>:d  {I@5}
        or (8|M0)                r21.0<1>:d    r21.0<1;1,0>:d    r22.0<1;1,0>:d   {Compacted,I@2}
        shl (8|M0)               r13.0<1>:d    r12.0<1;1,0>:d    r20.0<1;1,0>:d   {Compacted}
        shr (8|M0)               r14.0<1>:ud   r2.0<1;1,0>:ud    r16.0<1;1,0>:d  
(f1.0)  sel (8|M0)               r7.0<1>:d     r11.0<1;1,0>:d    r21.0<1;1,0>:d   {I@3}
        shr (8|M0)               r16.0<1>:ud   r6.0<1;1,0>:ud    r16.0<1;1,0>:d  
        shr (8|M0)               r8.0<1>:ud    r7.0<1;1,0>:ud    29:w               {I@2}
        or (8|M0)                r13.0<1>:d    r13.0<1;1,0>:d    r14.0<1;1,0>:d   {Compacted}
(f1.0)  mov (8|M0)               r13.0<1>:f    r12.0<1;1,0>:f                   {I@1}
        and (8|M0)               r6.0<1>:d     r8.0<1;1,0>:d     1:w               {Compacted}
        shl (8|M0)               r9.0<1>:d     r7.0<1;1,0>:d     2:w               {Compacted}
        shr (8|M0)               acc2.0<1>:ud  r13.0<1;1,0>:ud   30:w               {F@1}
        mov (8|M0)               r24.0<1>:d    -r6.0<1;1,0>:d                   {I@3}
        shl (8|M0)               r20.0<1>:d    r2.0<1;1,0>:d     r20.0<1;1,0>:d   {Compacted}
        bfn.0x1E (8|M0)          r14.0<1>:ud   r9.0<1;0>:ud      acc2.0<1;0>:ud    r24.0<1>:ud      {I@2} // (s0|s1)^s2
        or (8|M0)                r20.0<1>:d    r20.0<1;1,0>:d    r16.0<1;1,0>:d   {Compacted,I@2}
(f1.0)  mov (8|M0)               r20.0<1>:f    r2.0<1;1,0>:f                    {I@1}
        lzd (8|M0)               r2.0<1>:ud    r14.0<1;1,0>:ud                  {F@1}
        shl (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    2:w               {Compacted}
        shr (8|M0)               acc2.0<1>:ud  r20.0<1;1,0>:ud   30:w              
        add (8|M0)               r12.0<1>:d    r2.0<1;1,0>:d     1:w               {Compacted,I@3}
        shl (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    2:w               {Compacted}
        bfn.0x78 (8|M0)          r15.0<1>:ud   r2.0<1;0>:ud      r30.3<0;0>:ud     r30.3<0>:ud      // (~s0|~s1)^~s2
        bfn.0x1E (8|M0)          r11.0<1>:ud   r13.0<1;0>:ud     acc2.0<1;0>:ud    r24.0<1>:ud      {I@5} // (s0|s1)^s2
        and (8|M0)               acc2.0<1>:d   r12.0<1;1,0>:d    31:w               {Compacted,I@4}
        xor (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    r24.0<1;1,0>:d   {Compacted,I@4}
        shr (8|M0)               r16.0<1>:ud   r11.0<1;1,0>:ud   r15.0<1;1,0>:d   {I@3}
        shl (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    acc2.0<1;1,0>:d 
        shl (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    acc2.0<1;1,0>:d 
        shr (8|M0)               r20.0<1>:ud   r20.0<1;1,0>:ud   r15.0<1;1,0>:d   {I@4}
        shl (8|M0)               r10.0<1>:d    r8.0<1;1,0>:d     31:w               {Compacted}
        or (8|M0)                r14.0<1>:d    r14.0<1;1,0>:d    r16.0<1;1,0>:d   {Compacted,I@4}
        or (8|M0)                r8.0<1>:d     r11.0<1;1,0>:d    r20.0<1;1,0>:d   {Compacted,I@3}
        shr (8|M0)               r13.0<1>:ud   r14.0<1;1,0>:ud   9:w               {I@2}
        shl (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    23:w               {Compacted}
        shr (8|M0)               r18.0<1>:ud   r8.0<1;1,0>:ud    9:w               {I@3}
        shl (8|M0)               r9.0<1>:d     r2.0<1;1,0>:d     23:w               {Compacted}
        or (8|M0)                r14.0<1>:d    r14.0<1;1,0>:d    r18.0<1;1,0>:d   {Compacted,I@2}
        add (8|M0)               acc2.0<1>:d   r13.0<1;1,0>:d    -r9.0<1;1,0>:d   {I@2}
        lzd (8|M0)               r16.0<1>:ud   r14.0<1;1,0>:ud                  {I@2}
        add3 (8|M0)              r21.0<1>:d    acc2.0<1;0>:d     r10.0<1;0>:d      r17.0<0>:d      
        add (8|M0)               acc2.0<1>:d   r16.0<1;1,0>:d    1:w               {Compacted,I@2}
        bfn.0x78 (8|M0)          r11.0<1>:ud   r16.0<1;0>:ud     r30.3<0;0>:ud     r30.3<0>:ud      // (~s0|~s1)^~s2
        and (8|M0)               acc2.0<1>:d   acc2.0<1;1,0>:d   31:w              
        shr (8|M0)               r11.0<1>:ud   r8.0<1;1,0>:ud    r11.0<1;1,0>:d   {I@2}
        shl (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    acc2.0<1;1,0>:d 
        add3 (8|M0)              r19.0<1>:d    r2.0<1;0>:d       r16.0<1;0>:d      1:w              
        or (8|M0)                r14.0<1>:d    r14.0<1;1,0>:d    r11.0<1;1,0>:d   {Compacted,I@2}
(W)     mov (1|M0)               r9.0<1>:f     -4.056482e+31:f                               {Compacted}
        mul (8|M0)               acc2.0<1>:f   r21.0<1;1,0>:f    0x3FC90FDA:f              
        shl (8|M0)               r19.0<1>:d    r19.0<1;1,0>:d    23:w               {Compacted,I@2}
        shr (8|M0)               r14.0<1>:ud   r14.0<1;1,0>:ud   9:w               {I@2}
(W)     mov (1|M0)               r13.0<1>:f    1.0:f                               {Compacted}
        mad (8|M0)               acc3.0<1>:f   -acc2.0<1;0>:f    r21.0<1;0>:f      r30.5<0>:f      
        add3 (8|M0)              r14.0<1>:d    r14.0<1;0>:d      -r19.0<1;0>:d     r9.0<0>:d        {A@1}
        shr (8|M0)               r2.0<1>:ud    r7.0<1;1,0>:ud    30:w              
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r21.0<1;0>:f      r30.4<0>:f       {Compacted}
        add3 (8|M0)              r17.0<1>:d    r14.0<1;0>:d      r10.0<1;0>:d      r13.0<0>:d       {A@2}
        add (8|M0)               r18.0<1>:d    r6.0<1;1,0>:d     r2.0<1;1,0>:d    {Compacted,I@2}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r17.0<1;0>:f      r30.5<0>:f       {Compacted,I@2}
        and (8|M0)    (eq)f1.0   null<1>:d     r18.0<1;1,0>:d    1:w               {I@1}
        add (8|M0)               r108.0<1>:f   acc2.0<1;1,0>:f   acc3.0<1;1,0>:f 
        add (8|M0)               acc2.0<1>:f   r108.0<1;1,0>:f   -acc2.0<1;1,0>:f {F@1}
        mul (8|M0)               r55.0<1>:f    r108.0<1;1,0>:f   r108.0<1;1,0>:f  {Compacted}
(W)     mov (1|M0)               r3.12<1>:uw   f1.0<0;1,0>:uw                   {Compacted}
        add (8|M0)               r84.0<1>:f    acc3.0<1;1,0>:f   -acc2.0<1;1,0>:f
(f1.0)  goto (8|M0)                          L44720                  L44720                
L44576:
        mad (8|M0)               acc0.0<1>:f   r30.6<0;0>:f      r55.0<1;0>:f      r30.7<0>:f       {F@2}
        mul (8|M0)               acc1.0<1>:f   r108.0<1;1,0>:f   r55.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   r31.0<0;0>:f      acc0.0<1;0>:f     r55.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r31.1<0;0>:f      acc0.0<1;0>:f     r55.0<1>:f       {Compacted}
        mad (8|M0)               r16.0<1>:f    r31.2<0;0>:f      acc0.0<1;0>:f     r55.0<1>:f       {Compacted}
        mul (8|M0)               acc0.0<1>:f   r16.0<1;1,0>:f    -acc1.0<1;1,0>:f {F@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r84.0<1;0>:f      r32.2<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   -r84.0<1;0>:f     acc0.0<1;0>:f     r55.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r31.3<0>:f      
        add (8|M0)               acc0.0<1>:f   r108.0<1;1,0>:f   -acc0.0<1;1,0>:f
        mov (8|M0)               r115.0<1>:f   -acc0.0<1;1,0>:f                 {Compacted}
        goto (8|M0)                          L44720                  L44976                
L44720:
        join (8|M0)                          L44976                                
L44736:
        mad (8|M0)               acc0.0<1>:f   r31.4<0;0>:f      r55.0<1;0>:f      r31.5<0>:f      
        mov (8|M0)               r6.0<1>:f     (abs)r108.0<1;1,0>:f             {Compacted}
        mad (8|M0)               acc0.0<1>:f   r31.6<0;0>:f      acc0.0<1;0>:f     r55.0<1>:f       {Compacted}
        add (8|M0)               r10.0<1>:d    r6.0<1;1,0>:d     -1050253722:d               {F@2}
        mad (8|M0)               acc0.0<1>:f   r31.7<0;0>:f      acc0.0<1;0>:f     r55.0<1>:f       {Compacted}
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r6.0<1;1,0>:ud    0x3F480000:ud             
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r10.0<1;1,0>:ud   0xAE6667:ud              {I@2}
        mad (8|M0)               acc0.0<1>:f   r32.0<0;0>:f      acc0.0<1;0>:f     r55.0<1>:f       {Compacted}
        add (8|M0)               r7.0<1>:d     r6.0<1;1,0>:d     -16777216:d              
        mad (8|M0)               acc0.0<1>:f   r32.1<0;0>:f      acc0.0<1;0>:f     r55.0<1>:f       {Compacted}
        mul (8|M0)               acc1.0<1>:f   r84.0<1;1,0>:f    -r108.0<1;1,0>:f {Compacted}
(f1.0)  sel (8|M0)               r17.0<1>:f    r7.0<1;1,0>:f     0.0:f               {I@1}
        mul (8|M0)               acc0.0<1>:f   r55.0<1;1,0>:f    acc0.0<1;1,0>:f 
(f1.1)  mov (8|M0)               r17.0<1>:ud   0x3E900000:ud                              {F@2}
        mad (8|M0)               acc0.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r55.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   -r17.0<1;0>:f     r55.0<1;0>:f      r32.2<0>:f       {Compacted,I@1}
        add (8|M0)               acc2.0<1>:f   -r17.0<1;1,0>:f   1.0:f               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -acc1.0<1;1,0>:f
        add (8|M0)               r115.0<1>:f   acc2.0<1;1,0>:f   acc0.0<1;1,0>:f 
L44976:
        join (8|M0)                          L45544                                
L44992:
        shl (8|M0)               r8.0<1>:d     r18.0<1;1,0>:d    30:w               {Compacted}
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r50.0<1;1,0>:ud   0x7F7FFFFF:ud             
(W)     mov (1|M0)               f1.0<1>:uw    r3.12<0;1,0>:uw                 
        bfn.0x78 (8|M0)          r2.0<1>:ud    r8.0<1;0>:ud      r32.4<0;0>:ud     r115.0<1>:ud     {A@1} // (~s0|~s1)^~s2
        and (8|M0)               r52.0<1>:d    r8.0<1;1,0>:d     -2147483648:d              
(~f1.1) sel (8|M0)               r81.0<1>:f    r2.0<1;1,0>:f     qnan(0x0):f               {I@2}
(f1.0)  goto (8|M0)                          L45352                  L45352                
L45096:
        mov (8|M0)               r6.0<1>:f     (abs)r108.0<1;1,0>:f             {Compacted}
        mad (8|M0)               acc0.0<1>:f   r31.4<0;0>:f      r55.0<1;0>:f      r31.5<0>:f      
        add (8|M0)               r10.0<1>:d    r6.0<1;1,0>:d     -1050253722:d               {F@2}
        mad (8|M0)               acc0.0<1>:f   r31.6<0;0>:f      acc0.0<1;0>:f     r55.0<1>:f       {Compacted}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r10.0<1;1,0>:ud   0xAE6667:ud              {I@1}
        add (8|M0)               r7.0<1>:d     r6.0<1;1,0>:d     -16777216:d              
        mad (8|M0)               acc0.0<1>:f   r31.7<0;0>:f      acc0.0<1;0>:f     r55.0<1>:f       {Compacted}
        mul (8|M0)               acc1.0<1>:f   r84.0<1;1,0>:f    -r108.0<1;1,0>:f {Compacted}
        mad (8|M0)               acc0.0<1>:f   r32.0<0;0>:f      acc0.0<1;0>:f     r55.0<1>:f       {Compacted}
(f1.0)  sel (8|M0)               r17.0<1>:f    r7.0<1;1,0>:f     0.0:f               {I@1}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r6.0<1;1,0>:ud    0x3F480000:ud              {F@1}
        mad (8|M0)               acc0.0<1>:f   r32.1<0;0>:f      acc0.0<1;0>:f     r55.0<1>:f       {Compacted}
        mul (8|M0)               acc0.0<1>:f   r55.0<1;1,0>:f    acc0.0<1;1,0>:f 
(f1.0)  mov (8|M0)               r17.0<1>:ud   0x3E900000:ud                             
        mad (8|M0)               acc0.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r55.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   -r17.0<1;0>:f     r55.0<1;0>:f      r32.2<0>:f       {Compacted,I@1}
        add (8|M0)               acc2.0<1>:f   -r17.0<1;1,0>:f   1.0:f               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -acc1.0<1;1,0>:f
        add (8|M0)               r106.0<1>:f   acc2.0<1;1,0>:f   acc0.0<1;1,0>:f 
        goto (8|M0)                          L45352                  L45488                
L45352:
        join (8|M0)                          L45488                                
L45368:
        mad (8|M0)               acc0.0<1>:f   r30.6<0;0>:f      r55.0<1;0>:f      r30.7<0>:f      
        mul (8|M0)               acc1.0<1>:f   r108.0<1;1,0>:f   r55.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   r31.0<0;0>:f      acc0.0<1;0>:f     r55.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r31.1<0;0>:f      acc0.0<1;0>:f     r55.0<1>:f       {Compacted}
        mad (8|M0)               r16.0<1>:f    r31.2<0;0>:f      acc0.0<1;0>:f     r55.0<1>:f       {Compacted}
        mul (8|M0)               acc0.0<1>:f   r16.0<1;1,0>:f    -acc1.0<1;1,0>:f {F@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r84.0<1;0>:f      r32.2<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   -r84.0<1;0>:f     acc0.0<1;0>:f     r55.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r31.3<0>:f      
        add (8|M0)               r106.0<1>:f   r108.0<1;1,0>:f   -acc0.0<1;1,0>:f
L45488:
        join (8|M0)                          L45544                                
L45504:
        xor (8|M0)               r8.0<1>:d     r38.0<1;1,0>:d    r106.0<1;1,0>:d  {Compacted,F@1}
        bfn.0x96 (8|M0)          r2.0<1>:ud    r8.0<1;0>:ud      r52.0<1;0>:ud     r50.0<1>:ud      {I@1} // s0^s1^s2
(~f1.1) sel (8|M0)               r80.0<1>:f    r2.0<1;1,0>:f     qnan(0x0):f               {I@1}
L45544:
        join (8|M0)                          L45560                                
L45560:
        add (8|M0)               r79.0<1>:d    r96.0<1;1,0>:d    10:w               {Compacted}
        mov (8|M0)               r2.0<1>:f     r79.0<1;1,0>:ud                  {Compacted,I@1}
        mul (8|M0)               r121.0<1>:f   r2.0<1;1,0>:f     0.0078125:f               {Compacted,F@1}
        cmp (8|M0)    (eq)f1.0   null<1>:d     r121.0<1;1,0>:d   987371264:d               {F@1}
(~f1.0) cmp (8|M0)    (eq)f1.0   null<1>:d     r121.0<1;1,0>:d   969974724:d              
(~f1.0) cmp (8|M0)    (eq)f1.0   null<1>:d     r121.0<1;1,0>:d   998371128:d              
(~f1.0) cmp (8|M0)    (eq)f1.0   null<1>:d     r121.0<1;1,0>:d   992228577:d              
(~f1.0) cmp (8|M0)    (eq)f1.0   null<1>:d     r121.0<1;1,0>:d   1030953463:d              
(f1.0)  cmp (8|M0)    (lt)f1.0   null<1>:ud    r34.6<0;1,0>:ud   0x9A1:uw             
(f1.0)  goto (8|M0)                          L50584                  L50584                
L45696:
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r2.0<1>:ud    r34.3<0;1,0>:d    20:w              
(W)     send.ugm (1|M0)          r6       r2      null:0  a0.0        0x2210A500           {ExBSO,A@1,$2} // wr:1+0, rd:1; load.ugm.d32x3t.a32.bss[a0.0]
(W)     mul (1|M0)               r3.6<1>:f     r6.2<0;1,0>:f     r34.2<0;1,0>:f   {$2.dst}
(W)     mul (1|M0)               r7.3<1>:f     r34.0<0;1,0>:f    r6.2<0;1,0>:f   
(W)     add (1|M0)               r5.7<1>:f     r3.6<0;1,0>:f     -1.0:f               {F@2}
(W)     mov (2|M0)               r7.0<1>:ud    r6.0<1;1,0>:ud                  
(W)     add (1|M0)               r7.4<1>:f     r7.3<0;1,0>:f     r5.7<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.3<1>:f     r7.0<0;1,0>:f     r5.7<0;1,0>:f    {I@1}
(W)     mul (1|M0)               r7.5<1>:f     r7.4<0;1,0>:f     0.25:f               {F@2}
(W)     mul (1|M0)               r10.1<1>:f    r7.4<0;1,0>:f     r7.4<0;1,0>:f   
(W)     add (1|M0)               r8.0<1>:f     -r7.5<0;1,0>:f    0x3EAAAAAB:f               {F@2}
(W)     add (1|M0)               r2.1<1>:f     r33.6<0;1,0>:f    r7.1<0;1,0>:f   
(W)     mul (1|M0)               r9.0<1>:f     r7.4<0;1,0>:f     r8.0<0;1,0>:f    {Compacted,F@2}
(W&~f0.1) sel (1|M0)             r3.7<1>:d     r7.3<0;1,0>:d     0:w              
(W)     add (1|M0)               r10.0<1>:f    r9.0<0;1,0>:f     -0.5:f               {Compacted,F@1}
(W&f0.1) sel (1|M0)              r5.7<1>:d     r7.3<0;1,0>:d     0:w              
(W)     mul (1|M0)               r11.0<1>:f    r10.1<0;1,0>:f    r10.0<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r2.0<1>:f     r33.7<0;1,0>:f    r6.3<0;1,0>:f   
(W)     add (1|M0)               r3.6<1>:f     r2.1<0;1,0>:f     r11.0<0;1,0>:f   {F@2}
(W)     add (1|M0)               r35.5<1>:f    r2.0<0;1,0>:f     r3.7<0;1,0>:f    {A@2}
(W)     add (1|M0)               r35.4<1>:f    r3.6<0;1,0>:f     r5.7<0;1,0>:f    {A@1}
        mul (8|M0)               acc0.0<1>:f   r121.0<1;1,0>:f   4097.0:f              
(W)     add (1|M0)               r12.0<1>:f    r35.5<0;1,0>:f    r35.4<0;1,0>:f   {F@2}
        add (8|M0)               acc1.0<1>:f   r121.0<1;1,0>:f   -acc0.0<1;1,0>:f
(W)     mul (1|M0)               r8.0<1>:f     r12.0<0;1,0>:f    4097.0:f               {F@2}
        add (8|M0)               r17.0<1>:f    acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
(W)     add (1|M0)               r8.1<1>:f     r12.0<0;1,0>:f    r8.0<0;1,0>:f    {Compacted,F@2}
        add (8|M0)               r127.0<1>:f   r121.0<1;1,0>:f   -r17.0<1;1,0>:f  {Compacted,F@2}
(W)     add (1|M0)               r5.7<1>:f     r8.1<0;1,0>:f     -r8.0<0;1,0>:f   {F@2}
        mul (8|M0)               r84.0<1>:f    r17.0<1;1,0>:f    r5.7<0;1,0>:f    {Compacted,F@1}
        mov (8|M0)               r2.0<1>:f     (abs)r84.0<1;1,0>:f              {Compacted,F@1}
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r2.0<1;1,0>:ud    0x42819F00:ud              {F@1}
(~f1.1) cmp (8|M0)    (gt)f1.1   null<1>:ud    r121.0<1;1,0>:ud  0x7F7FFFFF:ud             
(~f1.1) cmp (8|M0)    (gt)f1.1   null<1>:d     r34.5<0;1,0>:d    -16777218:d              
(f1.1)  goto (8|M0)                          L46568                  L46568                
L46216:
        mul (8|M0)               acc0.0<1>:f   r84.0<1;1,0>:f    1.442695e+00:f              
(W)     add (1|M0)               r2.0<1>:f     r35.5<0;1,0>:f    -r5.7<0;1,0>:f   {I@4}
        add (8|M0)               r9.0<1>:f     acc0.0<1;1,0>:f   0x4B400000:f               {Compacted}
(W)     add (1|M0)               r3.6<1>:f     r35.4<0;1,0>:f    r2.0<0;1,0>:f    {F@2}
        add (8|M0)               acc0.0<1>:f   r9.0<1;1,0>:f     0xCB400000:f               {Compacted,F@2}
        mul (8|M0)               acc1.0<1>:f   r127.0<1;1,0>:f   r5.7<0;1,0>:f    {Compacted}
        mul (8|M0)               acc2.0<1>:f   r127.0<1;1,0>:f   r3.6<0;1,0>:f    {Compacted,F@3}
        mul (8|M0)               acc3.0<1>:f   acc0.0<1;1,0>:f   0x3F317200:f              
        mul (8|M0)               r8.0<1>:f     r17.0<1;1,0>:f    r3.6<0;1,0>:f    {Compacted}
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   acc2.0<1;1,0>:f 
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   0x35BFBE8E:f              
        add (8|M0)               acc2.0<1>:f   r84.0<1;1,0>:f    -acc3.0<1;1,0>:f
        add (8|M0)               acc1.0<1>:f   r8.0<1;1,0>:f     acc1.0<1;1,0>:f  {F@4}
        add (8|M0)               acc0.0<1>:f   acc2.0<1;1,0>:f   -acc0.0<1;1,0>:f
        shl (8|M0)               r11.0<1>:d    r9.0<1;1,0>:d     23:w               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   0x3C07D9FE:f              
        add (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   0x3D2B8392:f              
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   0x3E2AACAC:f              
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   0x3EFFFF34:f              
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   9.999999e-01:f              
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r8.0<1>:f     acc0.0<1;1,0>:f   1.0:f               {Compacted}
        add (8|M0)               r117.0<1>:d   r11.0<1;1,0>:d    r8.0<1;1,0>:d    {Compacted,A@1}
        goto (8|M0)                          L46568                  L50616                
L46568:
        join (8|M0)                          L50584                                
L46584:
        add (8|M0)               r2.0<1>:d     r121.0<1;1,0>:d   -2139095040:d              
        shr (8|M0)               r124.0<1>:ud  r121.0<1;1,0>:ud  23:w              
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r2.0<1;1,0>:ud    0xC0000000:ud              {I@2}
        and (8|M0)               r47.0<1>:d    r121.0<1;1,0>:d   8388607:d              
(f1.1)  goto (8|M0)                          L46992                  L46992                
L46664:
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r121.0<1;1,0>:ud  0x4B7FFFFF:ud             
(f1.0)  goto (8|M0)                          L46928                  L46928                
L46696:
        add (8|M0)               r2.0<1>:d     r121.0<1;1,0>:d   8388608:d              
        shr (8|M0)               r2.0<1>:ud    r2.0<1;1,0>:ud    23:w               {I@1}
        and (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     31:w               {Compacted,I@1}
        shl (8|M0)               r119.0<1>:d   r121.0<1;1,0>:d   acc0.0<1;1,0>:d 
        and (8|M0)    (eq)f1.1   null<1>:d     r119.0<1;1,0>:d   8388607:d               {I@1}
(~f1.1) goto (8|M0)                          L46864                  L46864                
L46784:
        and (8|M0)    (eq)f1.0   null<1>:d     r119.0<1;1,0>:d   8388608:d              
(W)     mov (1|M0)               r2.0<1>:hf    0x2:hf                             
(f1.0)  sel (8|M0)               r6.0<2>:b     r2.0<0;1,0>:w     1:w               {F@1}
        mov (8|M0)               r9.0<1>:b     r6.0<2;1,0>:b                    {I@1}
        goto (8|M0)                          L46864                  L47040                
L46864:
        join (8|M0)                          L46928                                
L46880:
(W)     mov (1|M0)               r2.0<2>:b     0:w                              
        mov (8|M0)               r9.0<1>:b     r2.0<0;1,0>:b                    {I@1}
        goto (8|M0)                          L46928                  L47040                
L46928:
        join (8|M0)                          L46992                                
L46944:
(W)     mov (1|M0)               r2.0<2>:b     2:w                              
        mov (8|M0)               r9.0<1>:b     r2.0<0;1,0>:b                    {I@1}
        goto (8|M0)                          L46992                  L47040                
L46992:
        join (8|M0)                          L47040                                
L47008:
(W)     mov (1|M0)               r2.0<2>:b     0:w                              
        mov (8|M0)               r9.0<1>:b     r2.0<0;1,0>:b                    {I@1}
L47040:
        join (8|M0)                          L50584                                
L47056:
        bfn.0xF8 (8|M0)          r2.0<1>:ud    r121.0<1;0>:ud    r32.3<0;0>:ud     r124.0<1>:ud     // s0&s1|s2
(W)     mov (1|M0)               r3.12<1>:hf   0x1:hf                             
        cmp (8|M0)    (ne)f1.1   null<1>:d     r2.0<1;1,0>:d     0:w               {I@1}
(f0.0)  sel (8|M0)               r6.0<1>:uw    r3.12<0;1,0>:uw   0x0:uw              {F@1}
(f1.1)  sel (8|M0)               r7.0<1>:uw    r3.12<0;1,0>:uw   0x0:uw             
        and (8|M0)    (ne)f1.0   null<1>:uw    r6.0<1;1,0>:uw    r7.0<1;1,0>:uw   {I@1}
(f1.0)  goto (8|M0)                          L47216                  L47216                
L47168:
        add (8|M0)               r8.0<1>:f     r3.5<0;1,0>:f     r121.0<1;1,0>:f  {Compacted}
        bfn.0xEA (8|M0)          r2.0<1>:ud    r34.1<0;0>:ud     r8.0<1;0>:ud      r32.4<0>:ud      {F@1} // s0|s1&s2
        mul (8|M0)               r117.0<1>:f   r2.0<1;1,0>:f     r2.0<1;1,0>:f    {Compacted,I@1}
        goto (8|M0)                          L47216                  L50616                
L47216:
        join (8|M0)                          L50584                                
L47232:
        cmp (8|M0)    (ne)f1.0   null<1>:d     r124.0<1;1,0>:d   255:w              
(W)     cmp (8|M0)    (ne)f1.1   null<1>:d     r33.5<0;1,0>:d    255:w              
(W)     mov (1|M0)               r2.0<1>:hf    0x1:hf                             
(~f1.0) cmp (8|M0)    (eq)f1.0   null<1>:d     r47.0<1;1,0>:d    0:w              
(W&~f1.1) cmp (8|M0)  (eq)f1.1   null<1>:d     r34.4<0;1,0>:d    0:w              
(f1.0)  sel (8|M0)               r7.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw              {F@1}
(f1.1)  sel (8|M0)               r6.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        and (8|M0)    (ne)f1.1   null<1>:uw    r6.0<1;1,0>:uw    r7.0<1;1,0>:uw   {I@1}
(f1.1)  goto (8|M0)                          L47400                  L47400                
L47376:
        add (8|M0)               r117.0<1>:f   r3.5<0;1,0>:f     r121.0<1;1,0>:f  {Compacted}
        goto (8|M0)                          L47400                  L50616                
L47400:
        join (8|M0)                          L50584                                
L47416:
(W)     mov (1|M0)               f1.0<1>:uw    r35.4<0;1,0>:uw                 
        mov (8|M0)               r97.0<1>:d    r9.0<1;1,0>:ub                  
(f1.0)  goto (8|M0)                          L47568                  L47568                
L47464:
        and (8|M0)               acc0.0<1>:d   r97.0<1;1,0>:d    r32.7<0;1,0>:d   {I@2}
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w              
        or (8|M0)                r2.0<1>:d     r2.0<1;1,0>:d     2408:w               {I@1}
        send.ugm (8|M0)          r6       r2      null:0  a0.0        0x22100500           {ExBSO,A@1,$3} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        mul (8|M0)               r117.0<1>:f   r32.6<0;1,0>:f    r6.0<1;1,0>:f    {Compacted,$3.dst}
        goto (8|M0)                          L47568                  L50616                
L47568:
        join (8|M0)                          L50584                                
L47584:
        cmp (8|M0)    (ne)f1.0   null<1>:d     r124.0<1;1,0>:d   255:w              
(W)     not (1|M0)               f1.0<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
(~f1.0) cmp (8|M0)    (ne)f1.0   null<1>:d     r97.0<1;1,0>:d    0:w              
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:f     r3.5<0;1,0>:f     -1.0:f               {A@1}
(f1.0)  goto (8|M0)                          L50496                  L50496                
L47656:
        cmp (8|M0)    (ne)f1.1   null<1>:d     r124.0<1;1,0>:d   255:w              
(f1.1)  cmp (8|M0)    (ne)f1.1   null<1>:d     r33.5<0;1,0>:d    255:w              
(~f1.1) goto (8|M0)                          L50240                  L50240                
L47704:
        or (8|M0)     (eq)f1.1   null<1>:d     r97.0<1;1,0>:d    r35.0<0;1,0>:d  
(f1.1)  goto (8|M0)                          L50200                  L50200                
L47736:
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r2.0<1>:ud    r34.7<0;1,0>:d    924:w              
(W)     send.ugm (1|M0)          r6       r2      null:0  a0.0        0x22108500           {ExBSO,A@1,$4} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     mov (1|M0)               r18.3<1>:f    r6.0<0;1,0>:f                    {Compacted,$4.dst}
(W)     add (1|M0)               r6.0<1>:ud    r35.1<0;1,0>:d    960:w               {F@1}
(W)     mul (1|M0)               r3.6<1>:f     r18.3<0;1,0>:f    r33.4<0;1,0>:f  
        sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          r12      r6      null:0  a0.0        0x22109500           {ExBSO,$5} // wr:1+0, rd:1; load.ugm.d32x2t.a32.bss[a0.0]
(W)     and (1|M0)               r3.7<1>:d     r3.6<0;1,0>:d     1966080:d               {F@1}
        and (8|M0)               acc0.0<1>:d   r97.0<1;1,0>:d    r32.7<0;1,0>:d  
(W)     add (1|M0)               r5.7<1>:d     r3.7<0;1,0>:d     131072:d               {I@2}
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   2:w               {$5.src}
(W)     shr (1|M0)               r7.0<1>:ud    r5.7<0;1,0>:ud    18:w               {I@2}
        or (8|M0)                r6.0<1>:d     r6.0<1;1,0>:d     2408:w               {I@2}
(W)     shl (1|M0)               r7.1<1>:d     r7.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r2.1<1>:d     r7.0<0;1,0>:d     3:w               {Compacted}
(W)     add (1|M0)               r8.0<1>:ud    r7.1<0;1,0>:d     1032:w               {I@2}
(W)     add (1|M0)               r13.0<1>:ud   r2.1<0;1,0>:d     1068:w               {I@2}
(W)     send.ugm (1|M0)          r9       r8      null:0  a0.0        0x22108500           {ExBSO,A@2,$6} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$6.src}
(W)     send.ugm (1|M0)          r8       r13     null:0  a0.0        0x22109500           {ExBSO,A@1,$7} // wr:1+0, rd:1; load.ugm.d32x2t.a32.bss[a0.0]
        send.ugm (8|M0)          r117     r6      null:0  a0.0        0x22100500           {ExBSO,$8} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (2|M0)               r18.0<1>:f    r12.0<1;1,0>:f                   {Compacted,$5.dst}
(W)     add (1|M0)               r14.5<1>:f    r18.0<0;1,0>:f    r33.3<0;1,0>:f   {F@1}
(W)     mov (1|M0)               r18.2<1>:f    r9.0<0;1,0>:f                    {Compacted,$6.dst}
(W)     mul (1|M0)               r10.0<1>:f    r3.6<0;1,0>:f     r18.2<0;1,0>:f   {F@1}
(W)     and (1|M0)               r10.1<1>:d    r10.0<0;1,0>:d    507904:d               {F@1}
(W)     add (1|M0)               r11.0<1>:d    r10.1<0;1,0>:d    16384:w               {I@1}
(W)     shr (1|M0)               r2.0<1>:ud    r11.0<0;1,0>:ud   15:w               {I@1}
(W)     shl (1|M0)               r2.2<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     shl (1|M0)               r5.7<1>:d     r2.0<0;1,0>:d     3:w               {Compacted}
(W)     add (1|M0)               r14.0<1>:ud   r2.2<0;1,0>:d     1140:w               {I@2}
(W)     add (1|M0)               r15.0<1>:ud   r5.7<0;1,0>:d     1208:w               {I@2}
(W)     send.ugm (1|M0)          r9       r14     null:0  a0.0        0x22108500           {ExBSO,A@2,$9} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r16      r15     null:0  a0.0        0x22109500           {ExBSO,A@1,$10} // wr:1+0, rd:1; load.ugm.d32x2t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$10.src}
(W)     mov (2|M0)               r15.0<1>:f    r8.0<1;1,0>:f                    {Compacted,$7.dst}
        sync.nop                             null                             {Compacted,$9.src}
(W)     add (1|M0)               r14.4<1>:f    r14.5<0;1,0>:f    r15.0<0;1,0>:f   {F@1}
(W)     mov (1|M0)               r14.7<1>:f    r9.0<0;1,0>:f                    {Compacted,$9.dst}
(W)     mov (2|M0)               r14.0<1>:f    r16.0<1;1,0>:f                   {Compacted,$10.dst}
(W)     mul (1|M0)               r14.6<1>:f    r10.0<0;1,0>:f    r14.7<0;1,0>:f   {F@2}
(W)     add (1|M0)               r14.3<1>:f    r14.4<0;1,0>:f    r14.0<0;1,0>:f   {F@2}
(W)     add (1|M0)               r14.2<1>:f    r14.6<0;1,0>:f    0xBFB88000:f               {F@2}
(W)     add (1|M0)               r35.5<1>:f    r14.3<0;1,0>:f    r14.2<0;1,0>:f   {F@1}
(W)     shr (1|M0)               r2.0<1>:ud    r35.5<0;1,0>:ud   23:w               {F@1}
(W)     and (1|M0)               r3.6<1>:d     r2.0<0;1,0>:d     255:w               {Compacted,I@1}
        add (8|M0)               r23.0<1>:d    r3.6<0;1,0>:d     r124.0<1;1,0>:d  {Compacted,I@1}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r23.0<1;1,0>:ud   0x109:uw              {I@1}
(f1.0)  goto (8|M0)                          L48528                  L48528                
L48408:
(W)     shr (1|M0)               r2.0<1>:ud    r35.5<0;1,0>:ud   29:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
(W)     and (1|M0)               r3.6<1>:d     r2.0<0;1,0>:d     4:w               {Compacted,I@2}
        sync.nop                             null                             {Compacted,$8.src}
(W)     add (1|M0)               r6.0<1>:ud    r3.6<0;1,0>:d     2396:w               {I@1}
(W)     send.ugm (1|M0)          r7       r6      null:0  a0.0        0x22108500           {ExBSO,A@1,$11} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     mul (1|M0)               r5.7<1>:f     r7.0<0;1,0>:f     r7.0<0;1,0>:f    {Compacted,$11.dst}
        sync.nop                             null                             {Compacted,$8.dst}
        mul (8|M0)               r117.0<1>:f   r117.0<1;1,0>:f   r5.7<0;1,0>:f    {Compacted,F@1}
        goto (8|M0)                          L48528                  L50616                
L48528:
        join (8|M0)                          L50200                                
L48544:
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r23.0<1;1,0>:ud   0xC0:uw             
(~f1.0) goto (8|M0)                          L50200                  L50616                
L48576:
(W)     mul (1|M0)               r11.0<1>:f    r18.3<0;1,0>:f    r18.2<0;1,0>:f  
(W)     add (1|M0)               r2.0<1>:f     r33.3<0;1,0>:f    -r14.5<0;1,0>:f 
(W)     mul (1|M0)               r12.0<1>:f    r11.0<0;1,0>:f    r14.7<0;1,0>:f   {Compacted,F@2}
(W)     add (1|M0)               r3.6<1>:f     r18.0<0;1,0>:f    r2.0<0;1,0>:f    {Compacted,F@2}
(W)     mul (1|M0)               r2.0<1>:f     r12.0<0;1,0>:f    4097.0:f               {F@2}
(W)     add (1|M0)               r3.7<1>:f     r14.5<0;1,0>:f    -r14.4<0;1,0>:f 
(W)     add (1|M0)               r2.1<1>:f     r2.0<0;1,0>:f     -r12.0<0;1,0>:f  {Compacted,F@2}
(W)     add (1|M0)               r6.0<1>:f     r14.4<0;1,0>:f    -r14.3<0;1,0>:f  {$8.src}
(W)     add (1|M0)               r12.1<1>:f    r2.0<0;1,0>:f     -r2.1<0;1,0>:f   {F@2}
(W)     add (1|M0)               r5.7<1>:f     r15.0<0;1,0>:f    r3.7<0;1,0>:f   
(W)     add (1|M0)               r7.0<1>:f     r14.0<0;1,0>:f    r6.0<0;1,0>:f    {Compacted,F@3}
(W)     mul (1|M0)               r6.0<1>:f     r33.2<0;1,0>:f    r12.1<0;1,0>:f   {F@3}
(W)     add (1|M0)               r13.0<1>:f    r12.0<0;1,0>:f    -r12.1<0;1,0>:f  {Compacted}
(W)     mul (1|M0)               r3.7<1>:f     r33.1<0;1,0>:f    r12.1<0;1,0>:f  
(W)     add (1|M0)               r7.1<1>:f     r3.6<0;1,0>:f     r5.7<0;1,0>:f    {F@5}
(W)     add (1|M0)               r3.6<1>:f     r6.0<0;1,0>:f     -r14.6<0;1,0>:f  {F@4}
(W)     add (1|M0)               r8.0<1>:f     r7.1<0;1,0>:f     r7.0<0;1,0>:f    {Compacted,F@2}
(W)     add (1|M0)               r5.7<1>:f     r3.7<0;1,0>:f     r3.6<0;1,0>:f    {F@2}
(W)     mul (1|M0)               r7.0<1>:f     r33.2<0;1,0>:f    r13.0<0;1,0>:f   {Compacted}
(W)     mul (1|M0)               r8.1<1>:f     r33.1<0;1,0>:f    r13.0<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r9.0<1>:f     r18.1<0;1,0>:f    r8.0<0;1,0>:f    {Compacted,F@4}
(W)     add (1|M0)               r8.0<1>:f     r7.0<0;1,0>:f     r5.7<0;1,0>:f    {Compacted,F@3}
(W)     add (1|M0)               r10.0<1>:f    r15.1<0;1,0>:f    r9.0<0;1,0>:f    {Compacted,F@2}
(W)     add (1|M0)               r9.1<1>:f     r8.1<0;1,0>:f     r8.0<0;1,0>:f    {Compacted,F@2}
(W)     add (1|M0)               r35.4<1>:f    r14.1<0;1,0>:f    r10.0<0;1,0>:f   {F@2}
(W)     add (1|M0)               r9.5<1>:f     r14.2<0;1,0>:f    r9.1<0;1,0>:f    {F@2}
(W)     add (1|M0)               r9.0<1>:f     r14.3<0;1,0>:f    -r35.5<0;1,0>:f 
(W)     mul (1|M0)               r2.0<1>:f     r9.5<0;1,0>:f     0x3DAB1EA1:f               {F@2}
(W)     add (1|M0)               r9.4<1>:f     r14.2<0;1,0>:f    r9.0<0;1,0>:f    {F@2}
(W)     add (1|M0)               r9.2<1>:f     -r2.0<0;1,0>:f    0x3E246F69:f               {F@2}
(W)     add (1|M0)               r7.0<1>:f     r9.4<0;1,0>:f     r9.1<0;1,0>:f    {F@2}
(W)     mul (1|M0)               r6.0<1>:f     r9.5<0;1,0>:f     r9.2<0;1,0>:f    {F@2}
(W)     add (1|M0)               r7.4<1>:f     r35.4<0;1,0>:f    r7.0<0;1,0>:f    {F@2}
(W)     add (1|M0)               r10.0<1>:f    r6.0<0;1,0>:f     0xBEB1C35D:f               {F@2}
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
(W)     mul (1|M0)               r3.6<1>:f     r9.5<0;1,0>:f     r10.0<0;1,0>:f   {F@1}
(W)     add (1|M0)               r11.0<1>:f    r3.6<0;1,0>:f     8.941205e-04:f               {F@1}
(W)     mul (1|M0)               r7.1<1>:f     r9.5<0;1,0>:f     r11.0<0;1,0>:f   {F@1}
(W)     add (1|M0)               r7.5<1>:f     r35.5<0;1,0>:f    r7.1<0;1,0>:f    {F@1}
(W)     add (1|M0)               r8.1<1>:f     r7.4<0;1,0>:f     r7.5<0;1,0>:f    {F@1}
(W)     add (1|M0)               r5.7<1>:f     r35.5<0;1,0>:f    -r7.5<0;1,0>:f  
(W)     mul (1|M0)               r6.1<1>:f     r8.1<0;1,0>:f     4097.0:f               {F@2}
(W)     add (1|M0)               r2.0<1>:f     r7.5<0;1,0>:f     -r8.1<0;1,0>:f  
(W)     add (1|M0)               r3.6<1>:f     r6.1<0;1,0>:f     -r8.1<0;1,0>:f   {F@2}
(W)     add (1|M0)               r8.0<1>:f     r7.1<0;1,0>:f     r5.7<0;1,0>:f   
(W)     add (1|M0)               r10.0<1>:f    r6.1<0;1,0>:f     -r3.6<0;1,0>:f   {F@2}
(W)     add (1|M0)               r8.2<1>:f     r7.4<0;1,0>:f     r2.0<0;1,0>:f   
        mul (8|M0)               acc0.0<1>:f   r17.0<1;1,0>:f    r10.0<0;1,0>:f   {Compacted,F@2}
(W)     add (1|M0)               r6.0<1>:f     r8.0<0;1,0>:f     r8.2<0;1,0>:f    {Compacted,F@2}
        add (8|M0)               r7.0<1>:f     acc0.0<1;1,0>:f   98304.0:f               {Compacted}
        mul (8|M0)               r2.0<1>:f     r121.0<1;1,0>:f   r6.0<0;1,0>:f    {Compacted,F@2}
        shl (8|M0)               r6.0<1>:d     r7.0<1;1,0>:d     3:w               {Compacted,A@1}
(W)     add (1|M0)               r9.0<1>:f     r8.1<0;1,0>:f     -r10.0<0;1,0>:f  {Compacted}
        and (8|M0)               acc2.0<1>:d   r6.0<1;1,0>:d     1016:w               {Compacted,I@1}
        mul (8|M0)               acc1.0<1>:f   r127.0<1;1,0>:f   r9.0<0;1,0>:f    {Compacted,F@1}
        add (8|M0)               r6.0<1>:d     acc2.0<1;1,0>:d   1344:w              
        mul (8|M0)               acc2.0<1>:f   r17.0<1;1,0>:f    r9.0<0;1,0>:f    {Compacted,A@1}
        send.ugm (8|M0)          r74      r6      null:0  a0.0        0x22201500           {ExBSO,$12} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        mul (8|M0)               acc3.0<1>:f   r127.0<1;1,0>:f   r10.0<0;1,0>:f   {Compacted}
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   acc2.0<1;1,0>:f 
        add (8|M0)               acc2.0<1>:f   r7.0<1;1,0>:f     -98304.0:f               {Compacted}
        add (8|M0)               acc1.0<1>:f   acc3.0<1;1,0>:f   acc1.0<1;1,0>:f 
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -acc2.0<1;1,0>:f
        add (8|M0)               acc1.0<1>:f   r2.0<1;1,0>:f     acc1.0<1;1,0>:f 
        shl (8|M0)               r16.0<1>:d    r7.0<1;1,0>:d     10:w               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        asr (8|M0)               r82.0<1>:d    r16.0<1;1,0>:d    17:w               {Compacted,I@1}
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   5.550411e-02:f              
        add (8|M0)               r8.0<1>:f     acc1.0<1;1,0>:f   2.402265e-01:f              
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   r8.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r8.0<1>:f     acc1.0<1;1,0>:f   6.931472e-01:f              
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r8.0<1;1,0>:f    {Compacted,F@1}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r74.0<1;1,0>:f   {Compacted,$12.dst}
        add (8|M0)               r11.0<1>:f    acc0.0<1;1,0>:f   r75.0<1;1,0>:f   {Compacted}
        add (8|M0)               r68.0<1>:f    r74.0<1;1,0>:f    r11.0<1;1,0>:f   {Compacted,F@1}
        shr (8|M0)               r2.0<1>:ud    r68.0<1;1,0>:ud   23:w               {F@1}
        and (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     255:w               {Compacted,I@1}
        add (8|M0)               r106.0<1>:d   acc0.0<1;1,0>:d   r82.0<1;1,0>:d  
        cmp (8|M0)    (lt)f1.1   null<1>:d     r106.0<1;1,0>:d   255:w               {I@1}
(f1.1)  goto (8|M0)                          L49632                  L49632                
L49608:
        mul (8|M0)               r117.0<1>:f   r117.0<1;1,0>:f   inf:f               {Compacted,$8.dst}
        goto (8|M0)                          L49632                  L50616                
L49632:
        join (8|M0)                          L50200                                
L49648:
        cmp (8|M0)    (gt)f1.0   null<1>:d     r106.0<1;1,0>:d   0:w              
(f1.0)  goto (8|M0)                          L50128                  L50128                
L49680:
        cmp (8|M0)    (gt)f1.1   null<1>:d     r106.0<1;1,0>:d   -10:w              
(f1.1)  goto (8|M0)                          L49888                  L49888                
L49712:
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r106.0<1;1,0>:ud  0xFFFFFFDF:ud             
(f1.0)  goto (8|M0)                          L49776                  L49776                
L49744:
        sync.nop                             null                             {Compacted,$8.dst}
        mul (8|M0)               r117.0<1>:f   r117.0<1;1,0>:f   0.0:f               {Compacted,F@1}
        goto (8|M0)                          L49776                  L50616                
L49776:
        join (8|M0)                          L49888                                
L49792:
        shl (8|M0)               r6.0<1>:d     r82.0<1;1,0>:d    23:w               {Compacted}
        sync.nop                             null                             {Compacted,$8.dst}
        mul (8|M0)               acc0.0<1>:f   r117.0<1;1,0>:f   5.421011e-20:f               {Compacted,F@1}
        add (8|M0)               acc2.0<1>:d   r6.0<1;1,0>:d     1602224128:d               {I@1}
        and (8|M0)               r6.0<1>:d     acc2.0<1;1,0>:d   2139095040:d              
        mul (8|M0)               r7.0<1>:f     r68.0<1;1,0>:f    r6.0<1;1,0>:f    {Compacted,I@1}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r117.0<1>:f   acc0.0<1;1,0>:f   0.0:f               {Compacted}
        goto (8|M0)                          L49888                  L50616                
L49888:
        join (8|M0)                          L50128                                
L49904:
        mul (8|M0)               acc0.0<1>:f   r68.0<1;1,0>:f    4097.0:f              
        shl (8|M0)               r7.0<1>:d     r82.0<1;1,0>:d    23:w               {Compacted,F@3}
        add (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   -r68.0<1;1,0>:f  {Compacted}
        add (8|M0)               acc2.0<1>:d   r7.0<1;1,0>:d     1602224128:d               {I@1}
        add (8|M0)               r10.0<1>:f    r74.0<1;1,0>:f    -r68.0<1;1,0>:f  {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -acc1.0<1;1,0>:f
        and (8|M0)               r7.0<1>:d     acc2.0<1;1,0>:d   2139095040:d              
        add (8|M0)               acc1.0<1>:f   r11.0<1;1,0>:f    r10.0<1;1,0>:f   {Compacted,F@2}
        mul (8|M0)               acc2.0<1>:f   acc0.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,I@1}
        add (8|M0)               acc0.0<1>:f   r68.0<1;1,0>:f    -acc0.0<1;1,0>:f
        mul (8|M0)               r9.0<1>:f     r117.0<1;1,0>:f   5.421011e-20:f               {Compacted,$8.dst}
        add (8|M0)               acc0.0<1>:f   acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mul (8|M0)               acc1.0<1>:f   r9.0<1;1,0>:f     acc2.0<1;1,0>:f  {F@2}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
        mul (8|M0)               acc0.0<1>:f   r9.0<1;1,0>:f     acc0.0<1;1,0>:f 
        add (8|M0)               acc0.0<1>:f   acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        add (8|M0)               r117.0<1>:f   acc0.0<1;1,0>:f   0.0:f               {Compacted}
        goto (8|M0)                          L50128                  L50616                
L50128:
        join (8|M0)                          L50200                                
L50144:
        shl (8|M0)               r8.0<1>:d     r106.0<1;1,0>:d   23:w               {Compacted}
        bfn.0xEA (8|M0)          r8.0<1>:ud    r8.0<1;0>:ud      r68.0<1;0>:ud     r32.5<0>:ud      {I@1} // s0|s1&s2
        sync.nop                             null                             {Compacted,$8.dst}
        mul (8|M0)               r117.0<1>:f   r117.0<1;1,0>:f   r8.0<1;1,0>:f    {Compacted,A@1}
        goto (8|M0)                          L50200                  L50616                
L50200:
        join (8|M0)                          L50240                                
L50216:
        mov (8|M0)               r117.0<1>:f   qnan(0x0):f                               {Compacted,$8.dst}
        goto (8|M0)                          L50240                  L50616                
L50240:
        join (8|M0)                          L50496                                
L50256:
(W)     mov (1|M0)               f1.1<1>:uw    r35.5<0;1,0>:uw                 
(f1.1)  goto (8|M0)                          L50456                  L50456                
L50288:
        and (8|M0)               acc0.0<1>:d   r97.0<1;1,0>:d    r32.7<0;1,0>:d  
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   2:w               {$8.src}
(W)     mov (1|M0)               f1.0<1>:uw    r35.6<0;1,0>:uw                 
        or (8|M0)                r6.0<1>:d     r6.0<1;1,0>:d     2408:w               {I@2}
        mul (8|M0)               r2.0<1>:f     r32.6<0;1,0>:f    r121.0<1;1,0>:f  {Compacted}
        sync.nop                             null                             {Compacted,I@1}
        send.ugm (8|M0)          r7       r6      null:0  a0.0        0x22100500           {ExBSO,$13} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(f1.0)  mov (8|M0)               r2.0<1>:f     inf:f                              
        sync.allwr                           ($8,$13)                
        mul (8|M0)               r117.0<1>:f   r2.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,F@1}
        goto (8|M0)                          L50456                  L50616                
L50456:
        join (8|M0)                          L50496                                
L50472:
        mov (8|M0)               r117.0<1>:f   0.0:f                               {Compacted,$8.dst}
        goto (8|M0)                          L50496                  L50616                
L50496:
        join (8|M0)                          L50584                                
L50512:
        shl (8|M0)               r2.0<1>:d     r97.0<1;1,0>:d    2:w               {Compacted,F@2}
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        or (8|M0)                r2.0<1>:d     r2.0<1;1,0>:d     2408:w               {I@2}
        send.ugm (8|M0)          r117     r2      null:0  a0.0        0x22100500           {ExBSO,A@1,$8} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        goto (8|M0)                          L50584                  L50616                
L50584:
        join (8|M0)                          L50616                                
L50600:
        mov (8|M0)               r117.0<1>:f   0x3F7FFFFF:f                               {$8.dst}
L50616:
        join (8|M0)                          L50632                                
L50632:
        sync.nop                             null                             {Compacted,$8.dst}
        and (8|M0)    (eq)f1.1   r2.0<1>:d     r117.0<1;1,0>:d   2139095040:d               {F@1}
(W)     mov (1|M0)               r3.6<1>:f     0x4F800000:f                               {Compacted}
(W)     mov (1|M0)               r5.14<1>:hf   0x1:hf                             
(f1.1)  sel (8|M0)               r6.0<1>:f     r3.6<0;1,0>:f     1.0:f               {F@2}
        cmp (8|M0)    (ge)f1.1   null<1>:ud    r2.0<1;1,0>:ud    0x64000000:ud              {A@1}
        cmp (8|M0)    (eq)f1.0   null<1>:d     r2.0<1;1,0>:d     0:w              
(f1.1)  mov (8|M0)               r6.0<1>:f     0x2F800000:f                              
        and (8|M0)    (eq)f1.1   null<1>:d     r117.0<1;1,0>:d   8388607:d               {F@1}
(f1.0)  sel (8|M0)               r8.0<1>:uw    r5.14<0;1,0>:uw   0x0:uw             
        mul (8|M0)               r7.0<1>:f     r117.0<1;1,0>:f   r6.0<1;1,0>:f    {Compacted}
(f1.1)  sel (8|M0)               r9.0<1>:uw    r5.14<0;1,0>:uw   0x0:uw             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r7.0<1>:f     r7.0<1;1,0>:f                    {$14}
        or (8|M0)     (ne)f1.0   null<1>:uw    r8.0<1;1,0>:uw    r9.0<1;1,0>:uw   {I@1}
(W)     shl (1|M0) r8.0<1>:ud r58.1<0;1,0>:ud 8:w {A@1}
(W)     add (1|M0) r8.0<1>:ud r8.0<0;1,0>:ud 160:uw {A@1}
(W)     send.ugm (1|M0) r1 r8 null:0 a0.2 0x2210C500 {ExBSO,A@1,$15}
        sync.nop null {$15.dst}
        mul (8|M0) acc0.0<1>:f r7.0<1;1,0>:f r1.0<1;1,0>:f {$14.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r6.0<1;1,0>:f    {Compacted}
(W)     not (1|M0)               f1.0<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:f     r1.0<1;1,0>:f     r117.0<1;1,0>:f {I@1}
(~f1.0) sel (8|M0)               r50.0<1>:f    acc0.0<1;1,0>:f   1.0:f              
        cmp (8|M0)    (gt)f1.0   null<1>:f     (abs)r50.0<1;1,0>:f  10000.0:f            {F@1}
        mov (8|M0)               r54.0<1>:f    (abs)r50.0<1;1,0>:f              {Compacted}
(f1.0)  goto (8|M0)                          L51312                  L51312                
L50936:
        add (8|M0)               acc0.0<1>:f   r50.0<1;1,0>:f    0x3FC90FDB:f              
        mad (8|M0)               r12.0<1>:f    r29.0<0;0>:f      (abs)r50.0<1;0>:f  r29.1<0>:f     
        mad (8|M0)               r8.0<1>:f     r29.0<0;0>:f      acc0.0<1;0>:f     r29.1<0>:f       {Compacted}
        shl (8|M0)               r10.0<1>:d    r12.0<1;1,0>:d    31:w               {Compacted,F@2}
        shl (8|M0)               r6.0<1>:d     r8.0<1;1,0>:d     31:w               {Compacted,F@1}
        add (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     0xCB400000:f               {Compacted}
        add (8|M0)               acc1.0<1>:f   r12.0<1;1,0>:f    0xCB400000:f               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -0.5:f               {Compacted}
        mad (8|M0)               acc2.0<1>:f   (abs)r50.0<1;0>:f  acc1.0<1;0>:f    r29.2<0>:f      
        mad (8|M0)               acc3.0<1>:f   r50.0<1;0>:f      acc0.0<1;0>:f     r29.2<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     acc0.0<1;0>:f     r29.3<0>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     acc0.0<1;0>:f     r29.4<0>:f      
        mad (8|M0)               r7.0<1>:f     acc3.0<1;0>:f     acc0.0<1;0>:f     r29.5<0>:f      
        mad (8|M0)               acc0.0<1>:f   acc2.0<1;0>:f     acc1.0<1;0>:f     r29.3<0>:f      
        mul (8|M0)               r9.0<1>:f     r7.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,F@2}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r29.4<0>:f      
        xor (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     r7.0<1;1,0>:d    {Compacted,I@1}
        mad (8|M0)               acc2.0<1>:f   r29.6<0;0>:f      r9.0<1;0>:f       r29.7<0>:f       {F@2}
        mad (8|M0)               r7.0<1>:f     acc0.0<1;0>:f     acc1.0<1;0>:f     r29.5<0>:f       {I@1}
        mad (8|M0)               acc0.0<1>:f   r30.0<0;0>:f      acc2.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               r13.0<1>:f    r7.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,F@2}
        mad (8|M0)               acc0.0<1>:f   r30.1<0;0>:f      acc0.0<1;0>:f     r9.0<1>:f        {Compacted}
        mad (8|M0)               acc1.0<1>:f   r29.6<0;0>:f      r13.0<1;0>:f      r29.7<0>:f       {F@2}
        mul (8|M0)               acc0.0<1>:f   r9.0<1;1,0>:f     acc0.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   r30.0<0;0>:f      acc1.0<1;0>:f     r13.0<1>:f       {Compacted}
        mad (8|M0)               r86.0<1>:f    r6.0<1;0>:f       acc0.0<1;0>:f     r6.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r30.1<0;0>:f      acc1.0<1;0>:f     r13.0<1>:f       {Compacted}
        xor (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    r7.0<1;1,0>:d    {Compacted}
        mul (8|M0)               acc0.0<1>:f   r13.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (8|M0)               r8.0<1>:f     r10.0<1;0>:f      acc0.0<1;0>:f     r10.0<1>:f       {Compacted,I@1}
        bfn.0x78 (8|M0)          r85.0<1>:ud   r50.0<1;0>:ud     r32.4<0;0>:ud     r8.0<1>:ud       {F@1} // (~s0|~s1)^~s2
        goto (8|M0)                          L51312                  L54384                
L51312:
        join (8|M0)                          L54384                                
L51328:
        bfn.0xF8 (8|M0)          r2.0<1>:ud    r54.0<1;0>:ud     r32.3<0;0>:ud     r30.2<0>:ud      // s0&s1|s2
        shr (8|M0)               r8.0<1>:ud    r54.0<1;1,0>:ud   23:w              
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x63AB:uw              {I@2}
        mach (8|M0)              r6.0<1>:d     r2.0<1;1,0>:d     -28220501:d              
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x63AB:uw             
        mach (8|M0)              r7.0<1>:d     r2.0<1;1,0>:ud    0xFE5163AB:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x9041:uw             
        mach (8|M0)              r9.0<1>:d     r2.0<1;1,0>:d     1011060801:d              
(W)     mov (1|M0)               r3.12<1>:hf   -qnan(0x1E0):hf                             
        addc (8|M0)              r10.0<1>:ud   r9.0<1;1,0>:ud    r7.0<1;1,0>:ud   {AccWrEn,Compacted,I@1}
        mov (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x9041:uw             
        mach (8|M0)              r12.0<1>:d    r2.0<1;1,0>:ud    0x3C439041:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x9599:uw             
        add (8|M0)               r13.0<1>:d    r12.0<1;1,0>:d    r11.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r14.0<1>:d    r2.0<1;1,0>:d     -614296167:d              
        addc (8|M0)              r15.0<1>:ud   r13.0<1;1,0>:ud   r14.0<1;1,0>:ud  {AccWrEn,Compacted,I@1}
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x9599:uw             
        mach (8|M0)              r17.0<1>:d    r2.0<1;1,0>:ud    0xDB629599:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0xDDC0:uw             
        add (8|M0)               r18.0<1>:d    r17.0<1;1,0>:d    r16.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r7.0<1>:d     r2.0<1;1,0>:d     -181084736:d              
        add (8|M0)               r16.0<1>:d    -r8.0<1;1,0>:d    24:w               {Compacted}
        addc (8|M0)              r19.0<1>:ud   r18.0<1;1,0>:ud   r7.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        and (8|M0)               r16.0<1>:d    r16.0<1;1,0>:d    31:w               {Compacted,I@2}
        mov (8|M0)               r20.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0xDDC0:uw             
        mach (8|M0)              r9.0<1>:d     r2.0<1;1,0>:ud    0xF534DDC0:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x57D1:uw             
        add (8|M0)               r12.0<1>:d    r9.0<1;1,0>:d     r20.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r13.0<1>:d    r2.0<1;1,0>:d     -64530479:d              
        addc (8|M0)              r21.0<1>:ud   r12.0<1;1,0>:ud   r13.0<1;1,0>:ud  {AccWrEn,Compacted,I@1}
        mov (8|M0)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x57D1:uw             
        mach (8|M0)              r14.0<1>:d    r2.0<1;1,0>:ud    0xFC2757D1:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x1529:uw             
        add (8|M0)               r17.0<1>:d    r14.0<1;1,0>:d    r22.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r7.0<1>:d     r2.0<1;1,0>:d     1313084713:d              
        addc (8|M0)              r23.0<1>:ud   r17.0<1;1,0>:ud   r7.0<1;1,0>:ud   {AccWrEn,Compacted,I@1}
        add (8|M0)               r17.0<1>:d    r8.0<1;1,0>:d     -120:w               {Compacted}
        mov (8|M0)               r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x1529:uw             
        mach (8|M0)              r9.0<1>:d     r2.0<1;1,0>:ud    0x4E441529:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x836E:uw             
        add (8|M0)               r18.0<1>:d    r9.0<1;1,0>:d     r24.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r12.0<1>:d    r2.0<1;1,0>:d     -1560706194:d              
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r17.0<1;1,0>:ud   0x1F:uw             
        addc (8|M0)              r25.0<1>:ud   r18.0<1;1,0>:ud   r12.0<1;1,0>:ud  {AccWrEn,Compacted,I@2}
        and (8|M0)               r20.0<1>:d    r17.0<1;1,0>:d    31:w               {Compacted}
        mov (8|M0)               r26.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x836E:uw             
        mach (8|M0)              r13.0<1>:d    r2.0<1;1,0>:ud    0xA2F9836E:ud              {AccWrEn}
(f1.1)  sel (8|M0)               acc2.0<1>:d   r3.12<0;1,0>:w    0:w               {F@1}
        add (8|M0)               r14.0<1>:d    r13.0<1;1,0>:d    r26.0<1;1,0>:d   {Compacted,I@2}
        add3 (8|M0)              r13.0<1>:d    acc2.0<1;0>:d     r8.0<1;0>:d       -120:w              
(f1.1)  sel (8|M0)               r27.0<1>:d    r19.0<1;1,0>:d    r21.0<1;1,0>:d  
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r13.0<1;1,0>:ud   0x1F:uw              {I@2}
(f1.1)  sel (8|M0)               r28.0<1>:d    r15.0<1;1,0>:d    r19.0<1;1,0>:d  
(f1.1)  sel (8|M0)               r18.0<1>:d    r6.0<1;1,0>:d     r10.0<1;1,0>:d  
(f1.1)  sel (8|M0)               r7.0<1>:d     r23.0<1;1,0>:d    r25.0<1;1,0>:d  
(f1.0)  sel (8|M0)               r19.0<1>:d    r3.12<0;1,0>:w    0:w              
(f1.1)  sel (8|M0)               r9.0<1>:d     r21.0<1;1,0>:d    r23.0<1;1,0>:d  
        add3 (8|M0)              r6.0<1>:d     r19.0<1;0>:d      acc2.0<1;0>:d     r17.0<1>:d       {I@2}
(f1.1)  sel (8|M0)               acc2.0<1>:d   r10.0<1;1,0>:d    r15.0<1;1,0>:d  
(f1.1)  mov (8|M0)               r14.0<1>:f    r25.0<1;1,0>:f                  
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r6.0<1;1,0>:ud    0x1F:uw              {A@1}
(f1.0)  mov (8|M0)               r14.0<1>:f    r7.0<1;1,0>:f                   
(f1.0)  mov (8|M0)               r7.0<1>:f     r9.0<1;1,0>:f                   
(f1.0)  mov (8|M0)               r9.0<1>:f     r27.0<1;1,0>:f                  
(f1.1)  sel (8|M0)               r10.0<1>:d    r3.12<0;1,0>:w    0:w              
(f1.0)  mov (8|M0)               r27.0<1>:f    r28.0<1;1,0>:f                  
(f1.0)  mov (8|M0)               r28.0<1>:d    acc2.0<1;1,0>:d                  {F@1}
        add3 (8|M0)              r10.0<1>:d    r10.0<1;0>:d      r19.0<1;0>:d      r13.0<1>:d       {I@2}
(~f1.0) mov (8|M0)               r18.0<1>:d    acc2.0<1;1,0>:d                 
(f1.1)  mov (8|M0)               r14.0<1>:f    r7.0<1;1,0>:f                   
(~f1.1) mov (8|M0)               r18.0<1>:f    r28.0<1;1,0>:f                   {A@1}
(f1.1)  mov (8|M0)               r7.0<1>:f     r9.0<1;1,0>:f                   
(f1.1)  mov (8|M0)               r9.0<1>:f     r27.0<1;1,0>:f                  
(f1.1)  mov (8|M0)               r27.0<1>:f    r28.0<1;1,0>:f                  
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r10.0<1;1,0>:ud   0x1F:uw              {F@1}
(W)     mov (1|M0)               r17.0<1>:f    0.5:f                               {Compacted}
(f1.1)  sel (8|M0)               r11.0<1>:d    r7.0<1;1,0>:d     r14.0<1;1,0>:d  
(f1.1)  sel (8|M0)               r12.0<1>:d    r9.0<1;1,0>:d     r7.0<1;1,0>:d   
(f1.1)  sel (8|M0)               r15.0<1>:d    r3.12<0;1,0>:w    0:w              
(f1.1)  sel (8|M0)               r2.0<1>:d     r27.0<1;1,0>:d    r9.0<1;1,0>:d   
(f1.1)  sel (8|M0)               r6.0<1>:d     r18.0<1;1,0>:d    r27.0<1;1,0>:d  
        shl (8|M0)               r21.0<1>:d    r11.0<1;1,0>:d    r20.0<1;1,0>:d   {Compacted,I@5}
        shr (8|M0)               r22.0<1>:ud   r12.0<1;1,0>:ud   r16.0<1;1,0>:d   {I@5}
        cmp (8|M0)    (eq)f1.1   null<1>:d     r15.0<1;1,0>:d    -r10.0<1;1,0>:d  {I@5}
        or (8|M0)                r21.0<1>:d    r21.0<1;1,0>:d    r22.0<1;1,0>:d   {Compacted,I@2}
        shl (8|M0)               r13.0<1>:d    r12.0<1;1,0>:d    r20.0<1;1,0>:d   {Compacted}
        shr (8|M0)               r14.0<1>:ud   r2.0<1;1,0>:ud    r16.0<1;1,0>:d  
(f1.1)  sel (8|M0)               r7.0<1>:d     r11.0<1;1,0>:d    r21.0<1;1,0>:d   {I@3}
        shr (8|M0)               r16.0<1>:ud   r6.0<1;1,0>:ud    r16.0<1;1,0>:d  
        shr (8|M0)               r8.0<1>:ud    r7.0<1;1,0>:ud    29:w               {I@2}
        or (8|M0)                r13.0<1>:d    r13.0<1;1,0>:d    r14.0<1;1,0>:d   {Compacted}
(f1.1)  mov (8|M0)               r13.0<1>:f    r12.0<1;1,0>:f                   {I@1}
        and (8|M0)               r6.0<1>:d     r8.0<1;1,0>:d     1:w               {Compacted}
        shl (8|M0)               r9.0<1>:d     r7.0<1;1,0>:d     2:w               {Compacted}
        shr (8|M0)               acc2.0<1>:ud  r13.0<1;1,0>:ud   30:w               {F@1}
        mov (8|M0)               r24.0<1>:d    -r6.0<1;1,0>:d                   {I@3}
        shl (8|M0)               r20.0<1>:d    r2.0<1;1,0>:d     r20.0<1;1,0>:d   {Compacted}
        bfn.0x1E (8|M0)          r14.0<1>:ud   r9.0<1;0>:ud      acc2.0<1;0>:ud    r24.0<1>:ud      {I@2} // (s0|s1)^s2
        or (8|M0)                r20.0<1>:d    r20.0<1;1,0>:d    r16.0<1;1,0>:d   {Compacted,I@2}
(f1.1)  mov (8|M0)               r20.0<1>:f    r2.0<1;1,0>:f                    {I@1}
        lzd (8|M0)               r2.0<1>:ud    r14.0<1;1,0>:ud                  {F@1}
        shl (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    2:w               {Compacted}
        shr (8|M0)               acc2.0<1>:ud  r20.0<1;1,0>:ud   30:w              
        add (8|M0)               r12.0<1>:d    r2.0<1;1,0>:d     1:w               {Compacted,I@3}
        shl (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    2:w               {Compacted}
        bfn.0x78 (8|M0)          r15.0<1>:ud   r2.0<1;0>:ud      r30.3<0;0>:ud     r30.3<0>:ud      // (~s0|~s1)^~s2
        bfn.0x1E (8|M0)          r11.0<1>:ud   r13.0<1;0>:ud     acc2.0<1;0>:ud    r24.0<1>:ud      {I@5} // (s0|s1)^s2
        and (8|M0)               acc2.0<1>:d   r12.0<1;1,0>:d    31:w               {Compacted,I@4}
        xor (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    r24.0<1;1,0>:d   {Compacted,I@4}
        shr (8|M0)               r16.0<1>:ud   r11.0<1;1,0>:ud   r15.0<1;1,0>:d   {I@3}
        shl (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    acc2.0<1;1,0>:d 
        shl (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    acc2.0<1;1,0>:d 
        shr (8|M0)               r20.0<1>:ud   r20.0<1;1,0>:ud   r15.0<1;1,0>:d   {I@4}
        shl (8|M0)               r10.0<1>:d    r8.0<1;1,0>:d     31:w               {Compacted}
        or (8|M0)                r14.0<1>:d    r14.0<1;1,0>:d    r16.0<1;1,0>:d   {Compacted,I@4}
        or (8|M0)                r8.0<1>:d     r11.0<1;1,0>:d    r20.0<1;1,0>:d   {Compacted,I@3}
        shr (8|M0)               r13.0<1>:ud   r14.0<1;1,0>:ud   9:w               {I@2}
        shl (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    23:w               {Compacted}
        shr (8|M0)               r18.0<1>:ud   r8.0<1;1,0>:ud    9:w               {I@3}
        shl (8|M0)               r9.0<1>:d     r2.0<1;1,0>:d     23:w               {Compacted}
        or (8|M0)                r14.0<1>:d    r14.0<1;1,0>:d    r18.0<1;1,0>:d   {Compacted,I@2}
        add (8|M0)               acc2.0<1>:d   r13.0<1;1,0>:d    -r9.0<1;1,0>:d   {I@2}
        lzd (8|M0)               r16.0<1>:ud   r14.0<1;1,0>:ud                  {I@2}
        add3 (8|M0)              r21.0<1>:d    acc2.0<1;0>:d     r10.0<1;0>:d      r17.0<0>:d      
        add (8|M0)               acc2.0<1>:d   r16.0<1;1,0>:d    1:w               {Compacted,I@2}
        bfn.0x78 (8|M0)          r11.0<1>:ud   r16.0<1;0>:ud     r30.3<0;0>:ud     r30.3<0>:ud      // (~s0|~s1)^~s2
        and (8|M0)               acc2.0<1>:d   acc2.0<1;1,0>:d   31:w              
        shr (8|M0)               r11.0<1>:ud   r8.0<1;1,0>:ud    r11.0<1;1,0>:d   {I@2}
        shl (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    acc2.0<1;1,0>:d 
        add3 (8|M0)              r19.0<1>:d    r2.0<1;0>:d       r16.0<1;0>:d      1:w              
        or (8|M0)                r14.0<1>:d    r14.0<1;1,0>:d    r11.0<1;1,0>:d   {Compacted,I@2}
(W)     mov (1|M0)               r9.0<1>:f     -4.056482e+31:f                               {Compacted}
        mul (8|M0)               acc2.0<1>:f   r21.0<1;1,0>:f    0x3FC90FDA:f              
        shl (8|M0)               r19.0<1>:d    r19.0<1;1,0>:d    23:w               {Compacted,I@2}
        shr (8|M0)               r14.0<1>:ud   r14.0<1;1,0>:ud   9:w               {I@2}
(W)     mov (1|M0)               r13.0<1>:f    1.0:f                               {Compacted}
        mad (8|M0)               acc3.0<1>:f   -acc2.0<1;0>:f    r21.0<1;0>:f      r30.5<0>:f      
        add3 (8|M0)              r14.0<1>:d    r14.0<1;0>:d      -r19.0<1;0>:d     r9.0<0>:d        {A@1}
        shr (8|M0)               r2.0<1>:ud    r7.0<1;1,0>:ud    30:w              
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r21.0<1;0>:f      r30.4<0>:f       {Compacted}
        add3 (8|M0)              r17.0<1>:d    r14.0<1;0>:d      r10.0<1;0>:d      r13.0<0>:d       {A@2}
        add (8|M0)               r20.0<1>:d    r6.0<1;1,0>:d     r2.0<1;1,0>:d    {Compacted,I@2}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r17.0<1;0>:f      r30.5<0>:f       {Compacted,I@2}
        and (8|M0)    (eq)f1.1   null<1>:d     r20.0<1;1,0>:d    1:w               {I@1}
        add (8|M0)               r109.0<1>:f   acc2.0<1;1,0>:f   acc3.0<1;1,0>:f 
        add (8|M0)               acc2.0<1>:f   r109.0<1;1,0>:f   -acc2.0<1;1,0>:f {F@1}
        mul (8|M0)               r70.0<1>:f    r109.0<1;1,0>:f   r109.0<1;1,0>:f  {Compacted}
(W)     mov (1|M0)               r3.12<1>:uw   f1.1<0;1,0>:uw                  
        add (8|M0)               r85.0<1>:f    acc3.0<1;1,0>:f   -acc2.0<1;1,0>:f
(f1.1)  goto (8|M0)                          L53560                  L53560                
L53416:
        mad (8|M0)               acc0.0<1>:f   r30.6<0;0>:f      r70.0<1;0>:f      r30.7<0>:f       {F@2}
        mul (8|M0)               acc1.0<1>:f   r109.0<1;1,0>:f   r70.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   r31.0<0;0>:f      acc0.0<1;0>:f     r70.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r31.1<0;0>:f      acc0.0<1;0>:f     r70.0<1>:f       {Compacted}
        mad (8|M0)               r16.0<1>:f    r31.2<0;0>:f      acc0.0<1;0>:f     r70.0<1>:f       {Compacted}
        mul (8|M0)               acc0.0<1>:f   r16.0<1;1,0>:f    -acc1.0<1;1,0>:f {F@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r85.0<1;0>:f      r32.2<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   -r85.0<1;0>:f     acc0.0<1;0>:f     r70.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r31.3<0>:f      
        add (8|M0)               acc0.0<1>:f   r109.0<1;1,0>:f   -acc0.0<1;1,0>:f
        mov (8|M0)               r121.0<1>:f   -acc0.0<1;1,0>:f                 {Compacted}
        goto (8|M0)                          L53560                  L53816                
L53560:
        join (8|M0)                          L53816                                
L53576:
        mad (8|M0)               acc0.0<1>:f   r31.4<0;0>:f      r70.0<1;0>:f      r31.5<0>:f      
        mov (8|M0)               r6.0<1>:f     (abs)r109.0<1;1,0>:f             {Compacted}
        mad (8|M0)               acc0.0<1>:f   r31.6<0;0>:f      acc0.0<1;0>:f     r70.0<1>:f       {Compacted}
        add (8|M0)               r10.0<1>:d    r6.0<1;1,0>:d     -1050253722:d               {F@2}
        mad (8|M0)               acc0.0<1>:f   r31.7<0;0>:f      acc0.0<1;0>:f     r70.0<1>:f       {Compacted}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r6.0<1;1,0>:ud    0x3F480000:ud             
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r10.0<1;1,0>:ud   0xAE6667:ud              {I@2}
        mad (8|M0)               acc0.0<1>:f   r32.0<0;0>:f      acc0.0<1;0>:f     r70.0<1>:f       {Compacted}
        add (8|M0)               r7.0<1>:d     r6.0<1;1,0>:d     -16777216:d              
        mad (8|M0)               acc0.0<1>:f   r32.1<0;0>:f      acc0.0<1;0>:f     r70.0<1>:f       {Compacted}
        mul (8|M0)               acc1.0<1>:f   r85.0<1;1,0>:f    -r109.0<1;1,0>:f {Compacted}
(f1.1)  sel (8|M0)               r17.0<1>:f    r7.0<1;1,0>:f     0.0:f               {I@1}
        mul (8|M0)               acc0.0<1>:f   r70.0<1;1,0>:f    acc0.0<1;1,0>:f 
(f1.0)  mov (8|M0)               r17.0<1>:ud   0x3E900000:ud                              {F@2}
        mad (8|M0)               acc0.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r70.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   -r17.0<1;0>:f     r70.0<1;0>:f      r32.2<0>:f       {Compacted,I@1}
        add (8|M0)               acc2.0<1>:f   -r17.0<1;1,0>:f   1.0:f               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -acc1.0<1;1,0>:f
        add (8|M0)               r121.0<1>:f   acc2.0<1;1,0>:f   acc0.0<1;1,0>:f 
L53816:
        join (8|M0)                          L54384                                
L53832:
        shl (8|M0)               r8.0<1>:d     r20.0<1;1,0>:d    30:w               {Compacted}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r54.0<1;1,0>:ud   0x7F7FFFFF:ud             
(W)     mov (1|M0)               f1.1<1>:uw    r3.12<0;1,0>:uw                 
        bfn.0x78 (8|M0)          r2.0<1>:ud    r8.0<1;0>:ud      r32.4<0;0>:ud     r121.0<1>:ud     {A@1} // (~s0|~s1)^~s2
        and (8|M0)               r56.0<1>:d    r8.0<1;1,0>:d     -2147483648:d              
(~f1.0) sel (8|M0)               r86.0<1>:f    r2.0<1;1,0>:f     qnan(0x0):f               {I@2}
(f1.1)  goto (8|M0)                          L54192                  L54192                
L53936:
        mov (8|M0)               r6.0<1>:f     (abs)r109.0<1;1,0>:f             {Compacted}
        mad (8|M0)               acc0.0<1>:f   r31.4<0;0>:f      r70.0<1;0>:f      r31.5<0>:f      
        add (8|M0)               r10.0<1>:d    r6.0<1;1,0>:d     -1050253722:d               {F@2}
        mad (8|M0)               acc0.0<1>:f   r31.6<0;0>:f      acc0.0<1;0>:f     r70.0<1>:f       {Compacted}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r10.0<1;1,0>:ud   0xAE6667:ud              {I@1}
        add (8|M0)               r7.0<1>:d     r6.0<1;1,0>:d     -16777216:d              
        mad (8|M0)               acc0.0<1>:f   r31.7<0;0>:f      acc0.0<1;0>:f     r70.0<1>:f       {Compacted}
        mul (8|M0)               acc1.0<1>:f   r85.0<1;1,0>:f    -r109.0<1;1,0>:f {Compacted}
        mad (8|M0)               acc0.0<1>:f   r32.0<0;0>:f      acc0.0<1;0>:f     r70.0<1>:f       {Compacted}
(f1.1)  sel (8|M0)               r17.0<1>:f    r7.0<1;1,0>:f     0.0:f               {I@1}
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r6.0<1;1,0>:ud    0x3F480000:ud              {F@1}
        mad (8|M0)               acc0.0<1>:f   r32.1<0;0>:f      acc0.0<1;0>:f     r70.0<1>:f       {Compacted}
        mul (8|M0)               acc0.0<1>:f   r70.0<1;1,0>:f    acc0.0<1;1,0>:f 
(f1.1)  mov (8|M0)               r17.0<1>:ud   0x3E900000:ud                             
        mad (8|M0)               acc0.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r70.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   -r17.0<1;0>:f     r70.0<1;0>:f      r32.2<0>:f       {Compacted,I@1}
        add (8|M0)               acc2.0<1>:f   -r17.0<1;1,0>:f   1.0:f               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -acc1.0<1;1,0>:f
        add (8|M0)               r111.0<1>:f   acc2.0<1;1,0>:f   acc0.0<1;1,0>:f 
        goto (8|M0)                          L54192                  L54328                
L54192:
        join (8|M0)                          L54328                                
L54208:
        mad (8|M0)               acc0.0<1>:f   r30.6<0;0>:f      r70.0<1;0>:f      r30.7<0>:f      
        mul (8|M0)               acc1.0<1>:f   r109.0<1;1,0>:f   r70.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   r31.0<0;0>:f      acc0.0<1;0>:f     r70.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r31.1<0;0>:f      acc0.0<1;0>:f     r70.0<1>:f       {Compacted}
        mad (8|M0)               r16.0<1>:f    r31.2<0;0>:f      acc0.0<1;0>:f     r70.0<1>:f       {Compacted}
        mul (8|M0)               acc0.0<1>:f   r16.0<1;1,0>:f    -acc1.0<1;1,0>:f {F@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r85.0<1;0>:f      r32.2<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   -r85.0<1;0>:f     acc0.0<1;0>:f     r70.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r31.3<0>:f      
        add (8|M0)               r111.0<1>:f   r109.0<1;1,0>:f   -acc0.0<1;1,0>:f
L54328:
        join (8|M0)                          L54384                                
L54344:
        xor (8|M0)               r8.0<1>:d     r50.0<1;1,0>:d    r111.0<1;1,0>:d  {Compacted,F@1}
        bfn.0x96 (8|M0)          r2.0<1>:ud    r8.0<1;0>:ud      r56.0<1;0>:ud     r54.0<1>:ud      {I@1} // s0^s1^s2
(~f1.0) sel (8|M0)               r85.0<1>:f    r2.0<1;1,0>:f     qnan(0x0):f               {I@1}
L54384:
        join (8|M0)                          L54400                                
L54400:
        add (8|M0)               r84.0<1>:d    r96.0<1;1,0>:d    12:w               {Compacted}
        mov (8|M0)               r2.0<1>:f     r84.0<1;1,0>:ud                  {Compacted,I@1}
        mul (8|M0)               r118.0<1>:f   r2.0<1;1,0>:f     0.0078125:f               {Compacted,F@1}
        cmp (8|M0)    (eq)f1.1   null<1>:d     r118.0<1;1,0>:d   987371264:d               {F@1}
(~f1.1) cmp (8|M0)    (eq)f1.1   null<1>:d     r118.0<1;1,0>:d   969974724:d              
(~f1.1) cmp (8|M0)    (eq)f1.1   null<1>:d     r118.0<1;1,0>:d   998371128:d              
(~f1.1) cmp (8|M0)    (eq)f1.1   null<1>:d     r118.0<1;1,0>:d   992228577:d              
(~f1.1) cmp (8|M0)    (eq)f1.1   null<1>:d     r118.0<1;1,0>:d   1030953463:d              
(f1.1)  cmp (8|M0)    (lt)f1.1   null<1>:ud    r34.6<0;1,0>:ud   0x9A1:uw             
(f1.1)  goto (8|M0)                          L59424                  L59424                
L54536:
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r2.0<1>:ud    r34.3<0;1,0>:d    20:w              
(W)     send.ugm (1|M0)          r6       r2      null:0  a0.0        0x2210A500           {ExBSO,A@1,$15} // wr:1+0, rd:1; load.ugm.d32x3t.a32.bss[a0.0]
(W)     mul (1|M0)               r3.6<1>:f     r6.2<0;1,0>:f     r34.2<0;1,0>:f   {$15.dst}
(W)     mul (1|M0)               r7.3<1>:f     r34.0<0;1,0>:f    r6.2<0;1,0>:f   
(W)     add (1|M0)               r5.7<1>:f     r3.6<0;1,0>:f     -1.0:f               {F@2}
(W)     mov (2|M0)               r7.0<1>:ud    r6.0<1;1,0>:ud                  
(W)     add (1|M0)               r7.4<1>:f     r7.3<0;1,0>:f     r5.7<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.3<1>:f     r7.0<0;1,0>:f     r5.7<0;1,0>:f    {I@1}
(W)     mul (1|M0)               r7.5<1>:f     r7.4<0;1,0>:f     0.25:f               {F@2}
(W)     mul (1|M0)               r10.1<1>:f    r7.4<0;1,0>:f     r7.4<0;1,0>:f   
(W)     add (1|M0)               r8.0<1>:f     -r7.5<0;1,0>:f    0x3EAAAAAB:f               {F@2}
(W)     add (1|M0)               r2.1<1>:f     r33.6<0;1,0>:f    r7.1<0;1,0>:f   
(W)     mul (1|M0)               r9.0<1>:f     r7.4<0;1,0>:f     r8.0<0;1,0>:f    {Compacted,F@2}
(W&~f0.1) sel (1|M0)             r3.7<1>:d     r7.3<0;1,0>:d     0:w              
(W)     add (1|M0)               r10.0<1>:f    r9.0<0;1,0>:f     -0.5:f               {Compacted,F@1}
(W&f0.1) sel (1|M0)              r5.7<1>:d     r7.3<0;1,0>:d     0:w              
(W)     mul (1|M0)               r11.0<1>:f    r10.1<0;1,0>:f    r10.0<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r2.0<1>:f     r33.7<0;1,0>:f    r6.3<0;1,0>:f   
(W)     add (1|M0)               r3.6<1>:f     r2.1<0;1,0>:f     r11.0<0;1,0>:f   {F@2}
(W)     add (1|M0)               r35.5<1>:f    r2.0<0;1,0>:f     r3.7<0;1,0>:f    {A@2}
(W)     add (1|M0)               r35.4<1>:f    r3.6<0;1,0>:f     r5.7<0;1,0>:f    {A@1}
        mul (8|M0)               acc0.0<1>:f   r118.0<1;1,0>:f   4097.0:f              
(W)     add (1|M0)               r12.0<1>:f    r35.5<0;1,0>:f    r35.4<0;1,0>:f   {F@2}
        add (8|M0)               acc1.0<1>:f   r118.0<1;1,0>:f   -acc0.0<1;1,0>:f
(W)     mul (1|M0)               r8.0<1>:f     r12.0<0;1,0>:f    4097.0:f               {F@2}
        add (8|M0)               r120.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
(W)     add (1|M0)               r8.1<1>:f     r12.0<0;1,0>:f    r8.0<0;1,0>:f    {Compacted,F@2}
        add (8|M0)               r119.0<1>:f   r118.0<1;1,0>:f   -r120.0<1;1,0>:f {Compacted,F@2}
(W)     add (1|M0)               r5.7<1>:f     r8.1<0;1,0>:f     -r8.0<0;1,0>:f   {F@2}
        mul (8|M0)               r88.0<1>:f    r120.0<1;1,0>:f   r5.7<0;1,0>:f    {Compacted,F@1}
        mov (8|M0)               r2.0<1>:f     (abs)r88.0<1;1,0>:f              {Compacted,F@1}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r2.0<1;1,0>:ud    0x42819F00:ud              {F@1}
(~f1.0) cmp (8|M0)    (gt)f1.0   null<1>:ud    r118.0<1;1,0>:ud  0x7F7FFFFF:ud             
(~f1.0) cmp (8|M0)    (gt)f1.0   null<1>:d     r34.5<0;1,0>:d    -16777218:d              
(f1.0)  goto (8|M0)                          L55408                  L55408                
L55056:
        mul (8|M0)               acc0.0<1>:f   r88.0<1;1,0>:f    1.442695e+00:f              
(W)     add (1|M0)               r2.0<1>:f     r35.5<0;1,0>:f    -r5.7<0;1,0>:f   {I@4}
        add (8|M0)               r9.0<1>:f     acc0.0<1;1,0>:f   0x4B400000:f               {Compacted}
(W)     add (1|M0)               r3.6<1>:f     r35.4<0;1,0>:f    r2.0<0;1,0>:f    {F@2}
        add (8|M0)               acc0.0<1>:f   r9.0<1;1,0>:f     0xCB400000:f               {Compacted,F@2}
        mul (8|M0)               acc1.0<1>:f   r119.0<1;1,0>:f   r5.7<0;1,0>:f    {Compacted}
        mul (8|M0)               acc2.0<1>:f   r119.0<1;1,0>:f   r3.6<0;1,0>:f    {Compacted,F@3}
        mul (8|M0)               acc3.0<1>:f   acc0.0<1;1,0>:f   0x3F317200:f              
        mul (8|M0)               r8.0<1>:f     r120.0<1;1,0>:f   r3.6<0;1,0>:f    {Compacted}
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   acc2.0<1;1,0>:f 
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   0x35BFBE8E:f              
        add (8|M0)               acc2.0<1>:f   r88.0<1;1,0>:f    -acc3.0<1;1,0>:f
        add (8|M0)               acc1.0<1>:f   r8.0<1;1,0>:f     acc1.0<1;1,0>:f  {F@4}
        add (8|M0)               acc0.0<1>:f   acc2.0<1;1,0>:f   -acc0.0<1;1,0>:f
        shl (8|M0)               r11.0<1>:d    r9.0<1;1,0>:d     23:w               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   0x3C07D9FE:f              
        add (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   0x3D2B8392:f              
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   0x3E2AACAC:f              
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   0x3EFFFF34:f              
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   9.999999e-01:f              
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r8.0<1>:f     acc0.0<1;1,0>:f   1.0:f               {Compacted}
        add (8|M0)               r115.0<1>:d   r11.0<1;1,0>:d    r8.0<1;1,0>:d    {Compacted,A@1}
        goto (8|M0)                          L55408                  L59456                
L55408:
        join (8|M0)                          L59424                                
L55424:
        add (8|M0)               r2.0<1>:d     r118.0<1;1,0>:d   -2139095040:d              
        shr (8|M0)               r20.0<1>:ud   r118.0<1;1,0>:ud  23:w              
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r2.0<1;1,0>:ud    0xC0000000:ud              {I@2}
        and (8|M0)               r49.0<1>:d    r118.0<1;1,0>:d   8388607:d              
(f1.0)  goto (8|M0)                          L55832                  L55832                
L55504:
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r118.0<1;1,0>:ud  0x4B7FFFFF:ud             
(f1.1)  goto (8|M0)                          L55768                  L55768                
L55536:
        add (8|M0)               r2.0<1>:d     r118.0<1;1,0>:d   8388608:d              
        shr (8|M0)               r2.0<1>:ud    r2.0<1;1,0>:ud    23:w               {I@1}
        and (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     31:w               {Compacted,I@1}
        shl (8|M0)               r127.0<1>:d   r118.0<1;1,0>:d   acc0.0<1;1,0>:d 
        and (8|M0)    (eq)f1.0   null<1>:d     r127.0<1;1,0>:d   8388607:d               {I@1}
(~f1.0) goto (8|M0)                          L55704                  L55704                
L55624:
        and (8|M0)    (eq)f1.0   null<1>:d     r127.0<1;1,0>:d   8388608:d              
(W)     mov (1|M0)               r2.0<1>:hf    0x2:hf                             
(f1.0)  sel (8|M0)               r6.0<2>:b     r2.0<0;1,0>:w     1:w               {F@1}
        mov (8|M0)               r9.0<1>:b     r6.0<2;1,0>:b                    {I@1}
        goto (8|M0)                          L55704                  L55880                
L55704:
        join (8|M0)                          L55768                                
L55720:
(W)     mov (1|M0)               r2.0<2>:b     0:w                              
        mov (8|M0)               r9.0<1>:b     r2.0<0;1,0>:b                    {I@1}
        goto (8|M0)                          L55768                  L55880                
L55768:
        join (8|M0)                          L55832                                
L55784:
(W)     mov (1|M0)               r2.0<2>:b     2:w                              
        mov (8|M0)               r9.0<1>:b     r2.0<0;1,0>:b                    {I@1}
        goto (8|M0)                          L55832                  L55880                
L55832:
        join (8|M0)                          L55880                                
L55848:
(W)     mov (1|M0)               r2.0<2>:b     0:w                              
        mov (8|M0)               r9.0<1>:b     r2.0<0;1,0>:b                    {I@1}
L55880:
        join (8|M0)                          L59424                                
L55896:
        bfn.0xF8 (8|M0)          r2.0<1>:ud    r118.0<1;0>:ud    r32.3<0;0>:ud     r20.0<1>:ud      // s0&s1|s2
(W)     mov (1|M0)               r3.12<1>:hf   0x1:hf                             
        cmp (8|M0)    (ne)f1.1   null<1>:d     r2.0<1;1,0>:d     0:w               {I@1}
(f0.0)  sel (8|M0)               r6.0<1>:uw    r3.12<0;1,0>:uw   0x0:uw              {F@1}
(f1.1)  sel (8|M0)               r7.0<1>:uw    r3.12<0;1,0>:uw   0x0:uw             
        and (8|M0)    (ne)f1.1   null<1>:uw    r6.0<1;1,0>:uw    r7.0<1;1,0>:uw   {I@1}
(f1.1)  goto (8|M0)                          L56056                  L56056                
L56008:
        add (8|M0)               r8.0<1>:f     r3.5<0;1,0>:f     r118.0<1;1,0>:f  {Compacted}
        bfn.0xEA (8|M0)          r2.0<1>:ud    r34.1<0;0>:ud     r8.0<1;0>:ud      r32.4<0>:ud      {F@1} // s0|s1&s2
        mul (8|M0)               r115.0<1>:f   r2.0<1;1,0>:f     r2.0<1;1,0>:f    {Compacted,I@1}
        goto (8|M0)                          L56056                  L59456                
L56056:
        join (8|M0)                          L59424                                
L56072:
        cmp (8|M0)    (ne)f1.1   null<1>:d     r20.0<1;1,0>:d    255:w              
(W)     cmp (8|M0)    (ne)f1.0   null<1>:d     r33.5<0;1,0>:d    255:w              
(W)     mov (1|M0)               r2.0<1>:hf    0x1:hf                             
(~f1.1) cmp (8|M0)    (eq)f1.1   null<1>:d     r49.0<1;1,0>:d    0:w              
(W&~f1.0) cmp (8|M0)  (eq)f1.0   null<1>:d     r34.4<0;1,0>:d    0:w              
(f1.1)  sel (8|M0)               r7.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw              {F@1}
(f1.0)  sel (8|M0)               r6.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        and (8|M0)    (ne)f1.0   null<1>:uw    r6.0<1;1,0>:uw    r7.0<1;1,0>:uw   {I@1}
(f1.0)  goto (8|M0)                          L56240                  L56240                
L56216:
        add (8|M0)               r115.0<1>:f   r3.5<0;1,0>:f     r118.0<1;1,0>:f  {Compacted}
        goto (8|M0)                          L56240                  L59456                
L56240:
        join (8|M0)                          L59424                                
L56256:
(W)     mov (1|M0)               f1.1<1>:uw    r35.4<0;1,0>:uw                 
        mov (8|M0)               r21.0<1>:d    r9.0<1;1,0>:ub                  
(f1.1)  goto (8|M0)                          L56408                  L56408                
L56304:
        and (8|M0)               acc0.0<1>:d   r21.0<1;1,0>:d    r32.7<0;1,0>:d   {I@2}
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w              
        or (8|M0)                r2.0<1>:d     r2.0<1;1,0>:d     2408:w               {I@1}
        send.ugm (8|M0)          r6       r2      null:0  a0.0        0x22100500           {ExBSO,A@1,$0} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        mul (8|M0)               r115.0<1>:f   r32.6<0;1,0>:f    r6.0<1;1,0>:f    {Compacted,$0.dst}
        goto (8|M0)                          L56408                  L59456                
L56408:
        join (8|M0)                          L59424                                
L56424:
        cmp (8|M0)    (ne)f1.1   null<1>:d     r20.0<1;1,0>:d    255:w              
(W)     not (1|M0)               f1.1<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
(~f1.1) cmp (8|M0)    (ne)f1.1   null<1>:d     r21.0<1;1,0>:d    0:w              
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     r3.5<0;1,0>:f     -1.0:f               {A@1}
(f1.1)  goto (8|M0)                          L59336                  L59336                
L56496:
        cmp (8|M0)    (ne)f1.0   null<1>:d     r20.0<1;1,0>:d    255:w              
(f1.0)  cmp (8|M0)    (ne)f1.0   null<1>:d     r33.5<0;1,0>:d    255:w              
(~f1.0) goto (8|M0)                          L59080                  L59080                
L56544:
        or (8|M0)     (eq)f1.0   null<1>:d     r21.0<1;1,0>:d    r35.0<0;1,0>:d  
(f1.0)  goto (8|M0)                          L59040                  L59040                
L56576:
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r2.0<1>:ud    r34.7<0;1,0>:d    924:w              
(W)     send.ugm (1|M0)          r6       r2      null:0  a0.0        0x22108500           {ExBSO,A@1,$1} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     mov (1|M0)               r17.3<1>:f    r6.0<0;1,0>:f                    {Compacted,$1.dst}
(W)     add (1|M0)               r6.0<1>:ud    r35.1<0;1,0>:d    960:w               {F@1}
(W)     mul (1|M0)               r3.6<1>:f     r17.3<0;1,0>:f    r33.4<0;1,0>:f  
        sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          r12      r6      null:0  a0.0        0x22109500           {ExBSO,$2} // wr:1+0, rd:1; load.ugm.d32x2t.a32.bss[a0.0]
(W)     and (1|M0)               r3.7<1>:d     r3.6<0;1,0>:d     1966080:d               {F@1}
        and (8|M0)               acc0.0<1>:d   r21.0<1;1,0>:d    r32.7<0;1,0>:d  
(W)     add (1|M0)               r5.7<1>:d     r3.7<0;1,0>:d     131072:d               {I@2}
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   2:w               {$2.src}
(W)     shr (1|M0)               r7.0<1>:ud    r5.7<0;1,0>:ud    18:w               {I@2}
        or (8|M0)                r6.0<1>:d     r6.0<1;1,0>:d     2408:w               {I@2}
(W)     shl (1|M0)               r7.1<1>:d     r7.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r2.1<1>:d     r7.0<0;1,0>:d     3:w               {Compacted}
(W)     add (1|M0)               r8.0<1>:ud    r7.1<0;1,0>:d     1032:w               {I@2}
(W)     add (1|M0)               r13.0<1>:ud   r2.1<0;1,0>:d     1068:w               {I@2}
(W)     send.ugm (1|M0)          r9       r8      null:0  a0.0        0x22108500           {ExBSO,A@2,$3} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$3.src}
(W)     send.ugm (1|M0)          r8       r13     null:0  a0.0        0x22109500           {ExBSO,A@1,$4} // wr:1+0, rd:1; load.ugm.d32x2t.a32.bss[a0.0]
        send.ugm (8|M0)          r115     r6      null:0  a0.0        0x22100500           {ExBSO,$5} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (2|M0)               r17.0<1>:f    r12.0<1;1,0>:f                   {Compacted,$2.dst}
(W)     add (1|M0)               r14.5<1>:f    r17.0<0;1,0>:f    r33.3<0;1,0>:f   {F@1}
(W)     mov (1|M0)               r17.2<1>:f    r9.0<0;1,0>:f                    {Compacted,$3.dst}
(W)     mul (1|M0)               r10.0<1>:f    r3.6<0;1,0>:f     r17.2<0;1,0>:f   {F@1}
(W)     and (1|M0)               r10.1<1>:d    r10.0<0;1,0>:d    507904:d               {F@1}
(W)     add (1|M0)               r11.0<1>:d    r10.1<0;1,0>:d    16384:w               {I@1}
(W)     shr (1|M0)               r2.0<1>:ud    r11.0<0;1,0>:ud   15:w               {I@1}
(W)     shl (1|M0)               r2.2<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     shl (1|M0)               r5.7<1>:d     r2.0<0;1,0>:d     3:w               {Compacted}
(W)     add (1|M0)               r14.0<1>:ud   r2.2<0;1,0>:d     1140:w               {I@2}
(W)     add (1|M0)               r15.0<1>:ud   r5.7<0;1,0>:d     1208:w               {I@2}
(W)     send.ugm (1|M0)          r9       r14     null:0  a0.0        0x22108500           {ExBSO,A@2,$6} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r16      r15     null:0  a0.0        0x22109500           {ExBSO,A@1,$7} // wr:1+0, rd:1; load.ugm.d32x2t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$7.src}
(W)     mov (2|M0)               r15.0<1>:f    r8.0<1;1,0>:f                    {Compacted,$4.dst}
        sync.nop                             null                             {Compacted,$6.src}
(W)     add (1|M0)               r14.4<1>:f    r14.5<0;1,0>:f    r15.0<0;1,0>:f   {F@1}
(W)     mov (1|M0)               r14.7<1>:f    r9.0<0;1,0>:f                    {Compacted,$6.dst}
(W)     mov (2|M0)               r14.0<1>:f    r16.0<1;1,0>:f                   {Compacted,$7.dst}
(W)     mul (1|M0)               r14.6<1>:f    r10.0<0;1,0>:f    r14.7<0;1,0>:f   {F@2}
(W)     add (1|M0)               r14.3<1>:f    r14.4<0;1,0>:f    r14.0<0;1,0>:f   {F@2}
(W)     add (1|M0)               r14.2<1>:f    r14.6<0;1,0>:f    0xBFB88000:f               {F@2}
(W)     add (1|M0)               r35.5<1>:f    r14.3<0;1,0>:f    r14.2<0;1,0>:f   {F@1}
(W)     shr (1|M0)               r2.0<1>:ud    r35.5<0;1,0>:ud   23:w               {F@1}
(W)     and (1|M0)               r3.6<1>:d     r2.0<0;1,0>:d     255:w               {Compacted,I@1}
        add (8|M0)               r24.0<1>:d    r3.6<0;1,0>:d     r20.0<1;1,0>:d   {Compacted,I@1}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r24.0<1;1,0>:ud   0x109:uw              {I@1}
(f1.0)  goto (8|M0)                          L57368                  L57368                
L57248:
(W)     shr (1|M0)               r2.0<1>:ud    r35.5<0;1,0>:ud   29:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
(W)     and (1|M0)               r3.6<1>:d     r2.0<0;1,0>:d     4:w               {Compacted,I@2}
        sync.nop                             null                             {Compacted,$5.src}
(W)     add (1|M0)               r6.0<1>:ud    r3.6<0;1,0>:d     2396:w               {I@1}
(W)     send.ugm (1|M0)          r7       r6      null:0  a0.0        0x22108500           {ExBSO,A@1,$8} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     mul (1|M0)               r5.7<1>:f     r7.0<0;1,0>:f     r7.0<0;1,0>:f    {Compacted,$8.dst}
        sync.nop                             null                             {Compacted,$5.dst}
        mul (8|M0)               r115.0<1>:f   r115.0<1;1,0>:f   r5.7<0;1,0>:f    {Compacted,F@1}
        goto (8|M0)                          L57368                  L59456                
L57368:
        join (8|M0)                          L59040                                
L57384:
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r24.0<1;1,0>:ud   0xC0:uw             
(~f1.1) goto (8|M0)                          L59040                  L59456                
L57416:
(W)     mul (1|M0)               r11.0<1>:f    r17.3<0;1,0>:f    r17.2<0;1,0>:f  
(W)     add (1|M0)               r2.0<1>:f     r33.3<0;1,0>:f    -r14.5<0;1,0>:f 
(W)     mul (1|M0)               r12.0<1>:f    r11.0<0;1,0>:f    r14.7<0;1,0>:f   {Compacted,F@2}
(W)     add (1|M0)               r3.6<1>:f     r17.0<0;1,0>:f    r2.0<0;1,0>:f    {Compacted,F@2}
(W)     mul (1|M0)               r2.0<1>:f     r12.0<0;1,0>:f    4097.0:f               {F@2}
(W)     add (1|M0)               r3.7<1>:f     r14.5<0;1,0>:f    -r14.4<0;1,0>:f 
(W)     add (1|M0)               r2.1<1>:f     r2.0<0;1,0>:f     -r12.0<0;1,0>:f  {Compacted,F@2}
(W)     add (1|M0)               r6.0<1>:f     r14.4<0;1,0>:f    -r14.3<0;1,0>:f  {$5.src}
(W)     add (1|M0)               r12.1<1>:f    r2.0<0;1,0>:f     -r2.1<0;1,0>:f   {F@2}
(W)     add (1|M0)               r5.7<1>:f     r15.0<0;1,0>:f    r3.7<0;1,0>:f   
(W)     add (1|M0)               r7.0<1>:f     r14.0<0;1,0>:f    r6.0<0;1,0>:f    {Compacted,F@3}
(W)     mul (1|M0)               r6.0<1>:f     r33.2<0;1,0>:f    r12.1<0;1,0>:f   {F@3}
(W)     add (1|M0)               r13.0<1>:f    r12.0<0;1,0>:f    -r12.1<0;1,0>:f  {Compacted}
(W)     mul (1|M0)               r3.7<1>:f     r33.1<0;1,0>:f    r12.1<0;1,0>:f  
(W)     add (1|M0)               r7.1<1>:f     r3.6<0;1,0>:f     r5.7<0;1,0>:f    {F@5}
(W)     add (1|M0)               r3.6<1>:f     r6.0<0;1,0>:f     -r14.6<0;1,0>:f  {F@4}
(W)     add (1|M0)               r8.0<1>:f     r7.1<0;1,0>:f     r7.0<0;1,0>:f    {Compacted,F@2}
(W)     add (1|M0)               r5.7<1>:f     r3.7<0;1,0>:f     r3.6<0;1,0>:f    {F@2}
(W)     mul (1|M0)               r7.0<1>:f     r33.2<0;1,0>:f    r13.0<0;1,0>:f   {Compacted}
(W)     mul (1|M0)               r8.1<1>:f     r33.1<0;1,0>:f    r13.0<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r9.0<1>:f     r17.1<0;1,0>:f    r8.0<0;1,0>:f    {Compacted,F@4}
(W)     add (1|M0)               r8.0<1>:f     r7.0<0;1,0>:f     r5.7<0;1,0>:f    {Compacted,F@3}
(W)     add (1|M0)               r10.0<1>:f    r15.1<0;1,0>:f    r9.0<0;1,0>:f    {Compacted,F@2}
(W)     add (1|M0)               r9.1<1>:f     r8.1<0;1,0>:f     r8.0<0;1,0>:f    {Compacted,F@2}
(W)     add (1|M0)               r35.4<1>:f    r14.1<0;1,0>:f    r10.0<0;1,0>:f   {F@2}
(W)     add (1|M0)               r9.5<1>:f     r14.2<0;1,0>:f    r9.1<0;1,0>:f    {F@2}
(W)     add (1|M0)               r9.0<1>:f     r14.3<0;1,0>:f    -r35.5<0;1,0>:f 
(W)     mul (1|M0)               r2.0<1>:f     r9.5<0;1,0>:f     0x3DAB1EA1:f               {F@2}
(W)     add (1|M0)               r9.4<1>:f     r14.2<0;1,0>:f    r9.0<0;1,0>:f    {F@2}
(W)     add (1|M0)               r9.2<1>:f     -r2.0<0;1,0>:f    0x3E246F69:f               {F@2}
(W)     add (1|M0)               r7.0<1>:f     r9.4<0;1,0>:f     r9.1<0;1,0>:f    {F@2}
(W)     mul (1|M0)               r6.0<1>:f     r9.5<0;1,0>:f     r9.2<0;1,0>:f    {F@2}
(W)     add (1|M0)               r7.4<1>:f     r35.4<0;1,0>:f    r7.0<0;1,0>:f    {F@2}
(W)     add (1|M0)               r10.0<1>:f    r6.0<0;1,0>:f     0xBEB1C35D:f               {F@2}
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
(W)     mul (1|M0)               r3.6<1>:f     r9.5<0;1,0>:f     r10.0<0;1,0>:f   {F@1}
(W)     add (1|M0)               r11.0<1>:f    r3.6<0;1,0>:f     8.941205e-04:f               {F@1}
(W)     mul (1|M0)               r7.1<1>:f     r9.5<0;1,0>:f     r11.0<0;1,0>:f   {F@1}
(W)     add (1|M0)               r7.5<1>:f     r35.5<0;1,0>:f    r7.1<0;1,0>:f    {F@1}
(W)     add (1|M0)               r8.1<1>:f     r7.4<0;1,0>:f     r7.5<0;1,0>:f    {F@1}
(W)     add (1|M0)               r5.7<1>:f     r35.5<0;1,0>:f    -r7.5<0;1,0>:f  
(W)     mul (1|M0)               r6.1<1>:f     r8.1<0;1,0>:f     4097.0:f               {F@2}
(W)     add (1|M0)               r2.0<1>:f     r7.5<0;1,0>:f     -r8.1<0;1,0>:f  
(W)     add (1|M0)               r3.6<1>:f     r6.1<0;1,0>:f     -r8.1<0;1,0>:f   {F@2}
(W)     add (1|M0)               r8.0<1>:f     r7.1<0;1,0>:f     r5.7<0;1,0>:f   
(W)     add (1|M0)               r10.0<1>:f    r6.1<0;1,0>:f     -r3.6<0;1,0>:f   {F@2}
(W)     add (1|M0)               r8.2<1>:f     r7.4<0;1,0>:f     r2.0<0;1,0>:f   
        mul (8|M0)               acc0.0<1>:f   r120.0<1;1,0>:f   r10.0<0;1,0>:f   {Compacted,F@2}
(W)     add (1|M0)               r6.0<1>:f     r8.0<0;1,0>:f     r8.2<0;1,0>:f    {Compacted,F@2}
        add (8|M0)               r7.0<1>:f     acc0.0<1;1,0>:f   98304.0:f               {Compacted}
        mul (8|M0)               r2.0<1>:f     r118.0<1;1,0>:f   r6.0<0;1,0>:f    {Compacted,F@2}
        shl (8|M0)               r6.0<1>:d     r7.0<1;1,0>:d     3:w               {Compacted,A@1}
(W)     add (1|M0)               r9.0<1>:f     r8.1<0;1,0>:f     -r10.0<0;1,0>:f  {Compacted}
        and (8|M0)               acc2.0<1>:d   r6.0<1;1,0>:d     1016:w               {Compacted,I@1}
        mul (8|M0)               acc1.0<1>:f   r119.0<1;1,0>:f   r9.0<0;1,0>:f    {Compacted,F@1}
        add (8|M0)               r6.0<1>:d     acc2.0<1;1,0>:d   1344:w              
        mul (8|M0)               acc2.0<1>:f   r120.0<1;1,0>:f   r9.0<0;1,0>:f    {Compacted,A@1}
        send.ugm (8|M0)          r67      r6      null:0  a0.0        0x22201500           {ExBSO,$9} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        mul (8|M0)               acc3.0<1>:f   r119.0<1;1,0>:f   r10.0<0;1,0>:f   {Compacted}
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   acc2.0<1;1,0>:f 
        add (8|M0)               acc2.0<1>:f   r7.0<1;1,0>:f     -98304.0:f               {Compacted}
        add (8|M0)               acc1.0<1>:f   acc3.0<1;1,0>:f   acc1.0<1;1,0>:f 
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -acc2.0<1;1,0>:f
        add (8|M0)               acc1.0<1>:f   r2.0<1;1,0>:f     acc1.0<1;1,0>:f 
        shl (8|M0)               r16.0<1>:d    r7.0<1;1,0>:d     10:w               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        asr (8|M0)               r87.0<1>:d    r16.0<1;1,0>:d    17:w               {Compacted,I@1}
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   5.550411e-02:f              
        add (8|M0)               r8.0<1>:f     acc1.0<1;1,0>:f   2.402265e-01:f              
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   r8.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r8.0<1>:f     acc1.0<1;1,0>:f   6.931472e-01:f              
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r8.0<1;1,0>:f    {Compacted,F@1}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r67.0<1;1,0>:f   {Compacted,$9.dst}
        add (8|M0)               r16.0<1>:f    acc0.0<1;1,0>:f   r68.0<1;1,0>:f   {Compacted,I@1}
        add (8|M0)               r69.0<1>:f    r67.0<1;1,0>:f    r16.0<1;1,0>:f   {Compacted,F@1}
        shr (8|M0)               r2.0<1>:ud    r69.0<1;1,0>:ud   23:w               {F@1}
        and (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     255:w               {Compacted,I@1}
        add (8|M0)               r107.0<1>:d   acc0.0<1;1,0>:d   r87.0<1;1,0>:d  
        cmp (8|M0)    (lt)f1.0   null<1>:d     r107.0<1;1,0>:d   255:w               {I@1}
(f1.0)  goto (8|M0)                          L58472                  L58472                
L58448:
        mul (8|M0)               r115.0<1>:f   r115.0<1;1,0>:f   inf:f               {Compacted,$5.dst}
        goto (8|M0)                          L58472                  L59456                
L58472:
        join (8|M0)                          L59040                                
L58488:
        cmp (8|M0)    (gt)f1.1   null<1>:d     r107.0<1;1,0>:d   0:w              
(f1.1)  goto (8|M0)                          L58968                  L58968                
L58520:
        cmp (8|M0)    (gt)f1.0   null<1>:d     r107.0<1;1,0>:d   -10:w              
(f1.0)  goto (8|M0)                          L58728                  L58728                
L58552:
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r107.0<1;1,0>:ud  0xFFFFFFDF:ud             
(f1.1)  goto (8|M0)                          L58616                  L58616                
L58584:
        sync.nop                             null                             {Compacted,$5.dst}
        mul (8|M0)               r115.0<1>:f   r115.0<1;1,0>:f   0.0:f               {Compacted,F@1}
        goto (8|M0)                          L58616                  L59456                
L58616:
        join (8|M0)                          L58728                                
L58632:
        shl (8|M0)               r6.0<1>:d     r87.0<1;1,0>:d    23:w               {Compacted}
        sync.nop                             null                             {Compacted,$5.dst}
        mul (8|M0)               acc0.0<1>:f   r115.0<1;1,0>:f   5.421011e-20:f               {Compacted,F@1}
        add (8|M0)               acc2.0<1>:d   r6.0<1;1,0>:d     1602224128:d               {I@1}
        and (8|M0)               r6.0<1>:d     acc2.0<1;1,0>:d   2139095040:d              
        mul (8|M0)               r7.0<1>:f     r69.0<1;1,0>:f    r6.0<1;1,0>:f    {Compacted,I@1}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r115.0<1>:f   acc0.0<1;1,0>:f   0.0:f               {Compacted}
        goto (8|M0)                          L58728                  L59456                
L58728:
        join (8|M0)                          L58968                                
L58744:
        mul (8|M0)               acc0.0<1>:f   r69.0<1;1,0>:f    4097.0:f              
        shl (8|M0)               r7.0<1>:d     r87.0<1;1,0>:d    23:w               {Compacted,F@3}
        add (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   -r69.0<1;1,0>:f  {Compacted}
        add (8|M0)               acc2.0<1>:d   r7.0<1;1,0>:d     1602224128:d               {I@1}
        add (8|M0)               r10.0<1>:f    r67.0<1;1,0>:f    -r69.0<1;1,0>:f  {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -acc1.0<1;1,0>:f
        and (8|M0)               r7.0<1>:d     acc2.0<1;1,0>:d   2139095040:d              
        add (8|M0)               acc1.0<1>:f   r16.0<1;1,0>:f    r10.0<1;1,0>:f   {Compacted,F@2}
        mul (8|M0)               acc2.0<1>:f   acc0.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,I@1}
        add (8|M0)               acc0.0<1>:f   r69.0<1;1,0>:f    -acc0.0<1;1,0>:f
        mul (8|M0)               r9.0<1>:f     r115.0<1;1,0>:f   5.421011e-20:f               {Compacted,$5.dst}
        add (8|M0)               acc0.0<1>:f   acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mul (8|M0)               acc1.0<1>:f   r9.0<1;1,0>:f     acc2.0<1;1,0>:f  {F@2}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
        mul (8|M0)               acc0.0<1>:f   r9.0<1;1,0>:f     acc0.0<1;1,0>:f 
        add (8|M0)               acc0.0<1>:f   acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        add (8|M0)               r115.0<1>:f   acc0.0<1;1,0>:f   0.0:f               {Compacted}
        goto (8|M0)                          L58968                  L59456                
L58968:
        join (8|M0)                          L59040                                
L58984:
        shl (8|M0)               r8.0<1>:d     r107.0<1;1,0>:d   23:w               {Compacted}
        bfn.0xEA (8|M0)          r8.0<1>:ud    r8.0<1;0>:ud      r69.0<1;0>:ud     r32.5<0>:ud      {I@1} // s0|s1&s2
        sync.nop                             null                             {Compacted,$5.dst}
        mul (8|M0)               r115.0<1>:f   r115.0<1;1,0>:f   r8.0<1;1,0>:f    {Compacted,A@1}
        goto (8|M0)                          L59040                  L59456                
L59040:
        join (8|M0)                          L59080                                
L59056:
        mov (8|M0)               r115.0<1>:f   qnan(0x0):f                               {Compacted,$5.dst}
        goto (8|M0)                          L59080                  L59456                
L59080:
        join (8|M0)                          L59336                                
L59096:
(W)     mov (1|M0)               f1.0<1>:uw    r35.5<0;1,0>:uw                 
(f1.0)  goto (8|M0)                          L59296                  L59296                
L59128:
        and (8|M0)               acc0.0<1>:d   r21.0<1;1,0>:d    r32.7<0;1,0>:d  
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   2:w               {$5.src}
(W)     mov (1|M0)               f1.1<1>:uw    r35.6<0;1,0>:uw                 
        or (8|M0)                r6.0<1>:d     r6.0<1;1,0>:d     2408:w               {I@2}
        mul (8|M0)               r2.0<1>:f     r32.6<0;1,0>:f    r118.0<1;1,0>:f  {Compacted}
        sync.nop                             null                             {Compacted,I@1}
        send.ugm (8|M0)          r7       r6      null:0  a0.0        0x22100500           {ExBSO,$10} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(f1.1)  mov (8|M0)               r2.0<1>:f     inf:f                              
        sync.allwr                           ($5,$10)                
        mul (8|M0)               r115.0<1>:f   r2.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,F@1}
        goto (8|M0)                          L59296                  L59456                
L59296:
        join (8|M0)                          L59336                                
L59312:
        mov (8|M0)               r115.0<1>:f   0.0:f                               {Compacted,$5.dst}
        goto (8|M0)                          L59336                  L59456                
L59336:
        join (8|M0)                          L59424                                
L59352:
        shl (8|M0)               r2.0<1>:d     r21.0<1;1,0>:d    2:w               {Compacted,F@2}
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        or (8|M0)                r2.0<1>:d     r2.0<1;1,0>:d     2408:w               {I@2}
        send.ugm (8|M0)          r115     r2      null:0  a0.0        0x22100500           {ExBSO,A@1,$5} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        goto (8|M0)                          L59424                  L59456                
L59424:
        join (8|M0)                          L59456                                
L59440:
        mov (8|M0)               r115.0<1>:f   0x3F7FFFFF:f                               {$5.dst}
L59456:
        join (8|M0)                          L59472                                
L59472:
        sync.nop                             null                             {Compacted,$5.dst}
        and (8|M0)    (eq)f1.1   r2.0<1>:d     r115.0<1;1,0>:d   2139095040:d               {F@1}
(W)     mov (1|M0)               r3.6<1>:f     0x4F800000:f                               {Compacted}
(W)     mov (1|M0)               r5.14<1>:hf   0x1:hf                             
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r2.0<1;1,0>:ud    0x64000000:ud              {I@1}
(f1.1)  sel (8|M0)               r6.0<1>:f     r3.6<0;1,0>:f     1.0:f               {F@2}
        cmp (8|M0)    (eq)f1.1   null<1>:d     r2.0<1;1,0>:d     0:w               {F@1}
(f1.0)  mov (8|M0)               r6.0<1>:f     0x2F800000:f                              
        and (8|M0)    (eq)f1.0   null<1>:d     r115.0<1;1,0>:d   8388607:d               {F@1}
(f1.1)  sel (8|M0)               r8.0<1>:uw    r5.14<0;1,0>:uw   0x0:uw             
        mul (8|M0)               r7.0<1>:f     r115.0<1;1,0>:f   r6.0<1;1,0>:f    {Compacted}
(f1.0)  sel (8|M0)               r9.0<1>:uw    r5.14<0;1,0>:uw   0x0:uw             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r7.0<1>:f     r7.0<1;1,0>:f                    {$11}
        or (8|M0)     (ne)f1.1   null<1>:uw    r8.0<1;1,0>:uw    r9.0<1;1,0>:uw   {I@1}
(W)     shl (1|M0) r8.0<1>:ud r58.1<0;1,0>:ud 8:w {A@1}
(W)     add (1|M0) r8.0<1>:ud r8.0<0;1,0>:ud 192:uw {A@1}
(W)     send.ugm (1|M0) r1 r8 null:0 a0.2 0x2210C500 {ExBSO,A@1,$15}
        sync.nop null {$15.dst}
        mul (8|M0) acc0.0<1>:f r7.0<1;1,0>:f r1.0<1;1,0>:f {$11.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r6.0<1;1,0>:f    {Compacted}
(W)     not (1|M0)               f1.1<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     r1.0<1;1,0>:f     r115.0<1;1,0>:f {I@1}
(~f1.1) sel (8|M0)               r114.0<1>:f   acc0.0<1;1,0>:f   1.0:f              
        cmp (8|M0)    (gt)f1.1   null<1>:f     (abs)r114.0<1;1,0>:f  10000.0:f           {F@1}
        mov (8|M0)               r102.0<1>:f   (abs)r114.0<1;1,0>:f             {Compacted}
(f1.1)  goto (8|M0)                          L60152                  L60152                
L59776:
        add (8|M0)               acc0.0<1>:f   r114.0<1;1,0>:f   0x3FC90FDB:f              
        mad (8|M0)               r12.0<1>:f    r29.0<0;0>:f      (abs)r114.0<1;0>:f  r29.1<0>:f    
        mad (8|M0)               r8.0<1>:f     r29.0<0;0>:f      acc0.0<1;0>:f     r29.1<0>:f       {Compacted}
        shl (8|M0)               r10.0<1>:d    r12.0<1;1,0>:d    31:w               {Compacted,F@2}
        shl (8|M0)               r6.0<1>:d     r8.0<1;1,0>:d     31:w               {Compacted,F@1}
        add (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     0xCB400000:f               {Compacted}
        add (8|M0)               acc1.0<1>:f   r12.0<1;1,0>:f    0xCB400000:f               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -0.5:f               {Compacted}
        mad (8|M0)               acc2.0<1>:f   (abs)r114.0<1;0>:f  acc1.0<1;0>:f   r29.2<0>:f      
        mad (8|M0)               acc3.0<1>:f   r114.0<1;0>:f     acc0.0<1;0>:f     r29.2<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     acc0.0<1;0>:f     r29.3<0>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     acc0.0<1;0>:f     r29.4<0>:f      
        mad (8|M0)               r7.0<1>:f     acc3.0<1;0>:f     acc0.0<1;0>:f     r29.5<0>:f      
        mad (8|M0)               acc0.0<1>:f   acc2.0<1;0>:f     acc1.0<1;0>:f     r29.3<0>:f      
        mul (8|M0)               r9.0<1>:f     r7.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,F@2}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r29.4<0>:f      
        xor (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     r7.0<1;1,0>:d    {Compacted,I@1}
        mad (8|M0)               acc2.0<1>:f   r29.6<0;0>:f      r9.0<1;0>:f       r29.7<0>:f       {F@2}
        mad (8|M0)               r7.0<1>:f     acc0.0<1;0>:f     acc1.0<1;0>:f     r29.5<0>:f       {I@1}
        mad (8|M0)               acc0.0<1>:f   r30.0<0;0>:f      acc2.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               r13.0<1>:f    r7.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,F@2}
        mad (8|M0)               acc0.0<1>:f   r30.1<0;0>:f      acc0.0<1;0>:f     r9.0<1>:f        {Compacted}
        mad (8|M0)               acc1.0<1>:f   r29.6<0;0>:f      r13.0<1;0>:f      r29.7<0>:f       {F@2}
        mul (8|M0)               acc0.0<1>:f   r9.0<1;1,0>:f     acc0.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   r30.0<0;0>:f      acc1.0<1;0>:f     r13.0<1>:f       {Compacted}
        mad (8|M0)               r89.0<1>:f    r6.0<1;0>:f       acc0.0<1;0>:f     r6.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r30.1<0;0>:f      acc1.0<1;0>:f     r13.0<1>:f       {Compacted}
        xor (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    r7.0<1;1,0>:d    {Compacted}
        mul (8|M0)               acc0.0<1>:f   r13.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (8|M0)               r8.0<1>:f     r10.0<1;0>:f      acc0.0<1;0>:f     r10.0<1>:f       {Compacted,I@1}
        bfn.0x78 (8|M0)          r88.0<1>:ud   r114.0<1;0>:ud    r32.4<0;0>:ud     r8.0<1>:ud       {F@1} // (~s0|~s1)^~s2
        goto (8|M0)                          L60152                  L63216                
L60152:
        join (8|M0)                          L63216                                
L60168:
        bfn.0xF8 (8|M0)          r2.0<1>:ud    r102.0<1;0>:ud    r32.3<0;0>:ud     r30.2<0>:ud      // s0&s1|s2
        shr (8|M0)               r8.0<1>:ud    r102.0<1;1,0>:ud  23:w              
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x63AB:uw              {I@2}
        mach (8|M0)              r6.0<1>:d     r2.0<1;1,0>:d     -28220501:d              
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x63AB:uw             
        mach (8|M0)              r7.0<1>:d     r2.0<1;1,0>:ud    0xFE5163AB:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x9041:uw             
        mach (8|M0)              r9.0<1>:d     r2.0<1;1,0>:d     1011060801:d              
(W)     mov (1|M0)               r3.12<1>:hf   -qnan(0x1E0):hf                             
        addc (8|M0)              r10.0<1>:ud   r9.0<1;1,0>:ud    r7.0<1;1,0>:ud   {AccWrEn,Compacted,I@1}
        mov (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x9041:uw             
        mach (8|M0)              r12.0<1>:d    r2.0<1;1,0>:ud    0x3C439041:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x9599:uw             
        add (8|M0)               r13.0<1>:d    r12.0<1;1,0>:d    r11.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r14.0<1>:d    r2.0<1;1,0>:d     -614296167:d              
        addc (8|M0)              r15.0<1>:ud   r13.0<1;1,0>:ud   r14.0<1;1,0>:ud  {AccWrEn,Compacted,I@1}
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x9599:uw             
        mach (8|M0)              r17.0<1>:d    r2.0<1;1,0>:ud    0xDB629599:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0xDDC0:uw             
        add (8|M0)               r18.0<1>:d    r17.0<1;1,0>:d    r16.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r7.0<1>:d     r2.0<1;1,0>:d     -181084736:d              
        add (8|M0)               r16.0<1>:d    -r8.0<1;1,0>:d    24:w               {Compacted}
        addc (8|M0)              r19.0<1>:ud   r18.0<1;1,0>:ud   r7.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        and (8|M0)               r16.0<1>:d    r16.0<1;1,0>:d    31:w               {Compacted,I@2}
        mov (8|M0)               r20.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0xDDC0:uw             
        mach (8|M0)              r9.0<1>:d     r2.0<1;1,0>:ud    0xF534DDC0:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x57D1:uw             
        add (8|M0)               r12.0<1>:d    r9.0<1;1,0>:d     r20.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r13.0<1>:d    r2.0<1;1,0>:d     -64530479:d              
        addc (8|M0)              r21.0<1>:ud   r12.0<1;1,0>:ud   r13.0<1;1,0>:ud  {AccWrEn,Compacted,I@1}
        mov (8|M0)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x57D1:uw             
        mach (8|M0)              r14.0<1>:d    r2.0<1;1,0>:ud    0xFC2757D1:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x1529:uw             
        add (8|M0)               r17.0<1>:d    r14.0<1;1,0>:d    r22.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r7.0<1>:d     r2.0<1;1,0>:d     1313084713:d              
        addc (8|M0)              r23.0<1>:ud   r17.0<1;1,0>:ud   r7.0<1;1,0>:ud   {AccWrEn,Compacted,I@1}
        add (8|M0)               r17.0<1>:d    r8.0<1;1,0>:d     -120:w               {Compacted}
        mov (8|M0)               r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x1529:uw             
        mach (8|M0)              r9.0<1>:d     r2.0<1;1,0>:ud    0x4E441529:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x836E:uw             
        add (8|M0)               r18.0<1>:d    r9.0<1;1,0>:d     r24.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r12.0<1>:d    r2.0<1;1,0>:d     -1560706194:d              
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r17.0<1;1,0>:ud   0x1F:uw             
        addc (8|M0)              r25.0<1>:ud   r18.0<1;1,0>:ud   r12.0<1;1,0>:ud  {AccWrEn,Compacted,I@2}
        and (8|M0)               r20.0<1>:d    r17.0<1;1,0>:d    31:w               {Compacted}
        mov (8|M0)               r26.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x836E:uw             
        mach (8|M0)              r13.0<1>:d    r2.0<1;1,0>:ud    0xA2F9836E:ud              {AccWrEn}
(f1.0)  sel (8|M0)               acc2.0<1>:d   r3.12<0;1,0>:w    0:w               {F@1}
        add (8|M0)               r14.0<1>:d    r13.0<1;1,0>:d    r26.0<1;1,0>:d   {Compacted,I@2}
        add3 (8|M0)              r13.0<1>:d    acc2.0<1;0>:d     r8.0<1;0>:d       -120:w              
(f1.0)  sel (8|M0)               r27.0<1>:d    r19.0<1;1,0>:d    r21.0<1;1,0>:d  
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r13.0<1;1,0>:ud   0x1F:uw              {I@2}
(f1.0)  sel (8|M0)               r28.0<1>:d    r15.0<1;1,0>:d    r19.0<1;1,0>:d  
(f1.0)  sel (8|M0)               r18.0<1>:d    r6.0<1;1,0>:d     r10.0<1;1,0>:d  
(f1.0)  sel (8|M0)               r7.0<1>:d     r23.0<1;1,0>:d    r25.0<1;1,0>:d  
(f1.1)  sel (8|M0)               r19.0<1>:d    r3.12<0;1,0>:w    0:w              
(f1.0)  sel (8|M0)               r9.0<1>:d     r21.0<1;1,0>:d    r23.0<1;1,0>:d  
        add3 (8|M0)              r6.0<1>:d     r19.0<1;0>:d      acc2.0<1;0>:d     r17.0<1>:d       {I@2}
(f1.0)  sel (8|M0)               acc2.0<1>:d   r10.0<1;1,0>:d    r15.0<1;1,0>:d  
(f1.0)  mov (8|M0)               r14.0<1>:f    r25.0<1;1,0>:f                  
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r6.0<1;1,0>:ud    0x1F:uw              {A@1}
(f1.1)  mov (8|M0)               r14.0<1>:f    r7.0<1;1,0>:f                   
(f1.1)  mov (8|M0)               r7.0<1>:f     r9.0<1;1,0>:f                   
(f1.1)  mov (8|M0)               r9.0<1>:f     r27.0<1;1,0>:f                  
(f1.0)  sel (8|M0)               r10.0<1>:d    r3.12<0;1,0>:w    0:w              
(f1.1)  mov (8|M0)               r27.0<1>:f    r28.0<1;1,0>:f                  
(f1.1)  mov (8|M0)               r28.0<1>:d    acc2.0<1;1,0>:d                  {F@1}
        add3 (8|M0)              r10.0<1>:d    r10.0<1;0>:d      r19.0<1;0>:d      r13.0<1>:d       {I@2}
(~f1.1) mov (8|M0)               r18.0<1>:d    acc2.0<1;1,0>:d                 
(f1.0)  mov (8|M0)               r14.0<1>:f    r7.0<1;1,0>:f                   
(~f1.0) mov (8|M0)               r18.0<1>:f    r28.0<1;1,0>:f                   {A@1}
(f1.0)  mov (8|M0)               r7.0<1>:f     r9.0<1;1,0>:f                   
(f1.0)  mov (8|M0)               r9.0<1>:f     r27.0<1;1,0>:f                  
(f1.0)  mov (8|M0)               r27.0<1>:f    r28.0<1;1,0>:f                  
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r10.0<1;1,0>:ud   0x1F:uw              {F@1}
(W)     mov (1|M0)               r17.0<1>:f    0.5:f                               {Compacted}
(f1.0)  sel (8|M0)               r11.0<1>:d    r7.0<1;1,0>:d     r14.0<1;1,0>:d  
(f1.0)  sel (8|M0)               r12.0<1>:d    r9.0<1;1,0>:d     r7.0<1;1,0>:d   
(f1.0)  sel (8|M0)               r15.0<1>:d    r3.12<0;1,0>:w    0:w              
(f1.0)  sel (8|M0)               r2.0<1>:d     r27.0<1;1,0>:d    r9.0<1;1,0>:d   
(f1.0)  sel (8|M0)               r6.0<1>:d     r18.0<1;1,0>:d    r27.0<1;1,0>:d  
        shl (8|M0)               r21.0<1>:d    r11.0<1;1,0>:d    r20.0<1;1,0>:d   {Compacted,I@5}
        shr (8|M0)               r22.0<1>:ud   r12.0<1;1,0>:ud   r16.0<1;1,0>:d   {I@5}
        cmp (8|M0)    (eq)f1.0   null<1>:d     r15.0<1;1,0>:d    -r10.0<1;1,0>:d  {I@5}
        or (8|M0)                r21.0<1>:d    r21.0<1;1,0>:d    r22.0<1;1,0>:d   {Compacted,I@2}
        shl (8|M0)               r13.0<1>:d    r12.0<1;1,0>:d    r20.0<1;1,0>:d   {Compacted}
        shr (8|M0)               r14.0<1>:ud   r2.0<1;1,0>:ud    r16.0<1;1,0>:d  
(f1.0)  sel (8|M0)               r7.0<1>:d     r11.0<1;1,0>:d    r21.0<1;1,0>:d   {I@3}
        shr (8|M0)               r16.0<1>:ud   r6.0<1;1,0>:ud    r16.0<1;1,0>:d  
        shr (8|M0)               r8.0<1>:ud    r7.0<1;1,0>:ud    29:w               {I@2}
        or (8|M0)                r13.0<1>:d    r13.0<1;1,0>:d    r14.0<1;1,0>:d   {Compacted}
(f1.0)  mov (8|M0)               r13.0<1>:f    r12.0<1;1,0>:f                   {I@1}
        and (8|M0)               r6.0<1>:d     r8.0<1;1,0>:d     1:w               {Compacted}
        shl (8|M0)               r9.0<1>:d     r7.0<1;1,0>:d     2:w               {Compacted}
        shr (8|M0)               acc2.0<1>:ud  r13.0<1;1,0>:ud   30:w               {F@1}
        mov (8|M0)               r24.0<1>:d    -r6.0<1;1,0>:d                   {I@3}
        shl (8|M0)               r20.0<1>:d    r2.0<1;1,0>:d     r20.0<1;1,0>:d   {Compacted}
        bfn.0x1E (8|M0)          r14.0<1>:ud   r9.0<1;0>:ud      acc2.0<1;0>:ud    r24.0<1>:ud      {I@2} // (s0|s1)^s2
        or (8|M0)                r20.0<1>:d    r20.0<1;1,0>:d    r16.0<1;1,0>:d   {Compacted,I@2}
(f1.0)  mov (8|M0)               r20.0<1>:f    r2.0<1;1,0>:f                    {I@1}
        lzd (8|M0)               r2.0<1>:ud    r14.0<1;1,0>:ud                  {F@1}
        shl (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    2:w               {Compacted}
        shr (8|M0)               acc2.0<1>:ud  r20.0<1;1,0>:ud   30:w              
        add (8|M0)               r12.0<1>:d    r2.0<1;1,0>:d     1:w               {Compacted,I@3}
        shl (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    2:w               {Compacted}
        bfn.0x78 (8|M0)          r15.0<1>:ud   r2.0<1;0>:ud      r30.3<0;0>:ud     r30.3<0>:ud      // (~s0|~s1)^~s2
        bfn.0x1E (8|M0)          r11.0<1>:ud   r13.0<1;0>:ud     acc2.0<1;0>:ud    r24.0<1>:ud      {I@5} // (s0|s1)^s2
        and (8|M0)               acc2.0<1>:d   r12.0<1;1,0>:d    31:w               {Compacted,I@4}
        xor (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    r24.0<1;1,0>:d   {Compacted,I@4}
        shr (8|M0)               r16.0<1>:ud   r11.0<1;1,0>:ud   r15.0<1;1,0>:d   {I@3}
        shl (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    acc2.0<1;1,0>:d 
        shl (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    acc2.0<1;1,0>:d 
        shr (8|M0)               r20.0<1>:ud   r20.0<1;1,0>:ud   r15.0<1;1,0>:d   {I@4}
        shl (8|M0)               r10.0<1>:d    r8.0<1;1,0>:d     31:w               {Compacted}
        or (8|M0)                r14.0<1>:d    r14.0<1;1,0>:d    r16.0<1;1,0>:d   {Compacted,I@4}
        or (8|M0)                r8.0<1>:d     r11.0<1;1,0>:d    r20.0<1;1,0>:d   {Compacted,I@3}
        shr (8|M0)               r13.0<1>:ud   r14.0<1;1,0>:ud   9:w               {I@2}
        shl (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    23:w               {Compacted}
        shr (8|M0)               r18.0<1>:ud   r8.0<1;1,0>:ud    9:w               {I@3}
        shl (8|M0)               r9.0<1>:d     r2.0<1;1,0>:d     23:w               {Compacted}
        or (8|M0)                r14.0<1>:d    r14.0<1;1,0>:d    r18.0<1;1,0>:d   {Compacted,I@2}
        add (8|M0)               acc2.0<1>:d   r13.0<1;1,0>:d    -r9.0<1;1,0>:d   {I@2}
        lzd (8|M0)               r16.0<1>:ud   r14.0<1;1,0>:ud                  {I@2}
        add3 (8|M0)              r21.0<1>:d    acc2.0<1;0>:d     r10.0<1;0>:d      r17.0<0>:d      
        add (8|M0)               acc2.0<1>:d   r16.0<1;1,0>:d    1:w               {Compacted,I@2}
        bfn.0x78 (8|M0)          r11.0<1>:ud   r16.0<1;0>:ud     r30.3<0;0>:ud     r30.3<0>:ud      // (~s0|~s1)^~s2
        and (8|M0)               acc2.0<1>:d   acc2.0<1;1,0>:d   31:w              
        shr (8|M0)               r11.0<1>:ud   r8.0<1;1,0>:ud    r11.0<1;1,0>:d   {I@2}
        shl (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    acc2.0<1;1,0>:d 
        add3 (8|M0)              r19.0<1>:d    r2.0<1;0>:d       r16.0<1;0>:d      1:w              
        or (8|M0)                r14.0<1>:d    r14.0<1;1,0>:d    r11.0<1;1,0>:d   {Compacted,I@2}
(W)     mov (1|M0)               r9.0<1>:f     -4.056482e+31:f                               {Compacted}
        mul (8|M0)               acc2.0<1>:f   r21.0<1;1,0>:f    0x3FC90FDA:f              
        shl (8|M0)               r19.0<1>:d    r19.0<1;1,0>:d    23:w               {Compacted,I@2}
        shr (8|M0)               r14.0<1>:ud   r14.0<1;1,0>:ud   9:w               {I@2}
(W)     mov (1|M0)               r13.0<1>:f    1.0:f                               {Compacted}
        mad (8|M0)               acc3.0<1>:f   -acc2.0<1;0>:f    r21.0<1;0>:f      r30.5<0>:f      
        add3 (8|M0)              r14.0<1>:d    r14.0<1;0>:d      -r19.0<1;0>:d     r9.0<0>:d        {A@1}
        shr (8|M0)               r2.0<1>:ud    r7.0<1;1,0>:ud    30:w              
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r21.0<1;0>:f      r30.4<0>:f       {Compacted}
        add3 (8|M0)              r17.0<1>:d    r14.0<1;0>:d      r10.0<1;0>:d      r13.0<0>:d       {A@2}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r17.0<1;0>:f      r30.5<0>:f       {Compacted,I@1}
        add (8|M0)               r22.0<1>:d    r6.0<1;1,0>:d     r2.0<1;1,0>:d    {Compacted}
        add (8|M0)               r110.0<1>:f   acc2.0<1;1,0>:f   acc3.0<1;1,0>:f 
        and (8|M0)    (eq)f1.0   null<1>:d     r22.0<1;1,0>:d    1:w               {I@1}
        add (8|M0)               acc2.0<1>:f   r110.0<1;1,0>:f   -acc2.0<1;1,0>:f {F@1}
        mul (8|M0)               r87.0<1>:f    r110.0<1;1,0>:f   r110.0<1;1,0>:f  {Compacted}
        add (8|M0)               r88.0<1>:f    acc3.0<1;1,0>:f   -acc2.0<1;1,0>:f
(W)     mov (1|M0)               r3.12<1>:uw   f1.0<0;1,0>:uw                   {Compacted}
(f1.0)  goto (8|M0)                          L62392                  L62392                
L62248:
        mad (8|M0)               acc0.0<1>:f   r30.6<0;0>:f      r87.0<1;0>:f      r30.7<0>:f       {F@2}
        mul (8|M0)               acc1.0<1>:f   r110.0<1;1,0>:f   r87.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   r31.0<0;0>:f      acc0.0<1;0>:f     r87.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r31.1<0;0>:f      acc0.0<1;0>:f     r87.0<1>:f       {Compacted}
        mad (8|M0)               r16.0<1>:f    r31.2<0;0>:f      acc0.0<1;0>:f     r87.0<1>:f       {Compacted}
        mul (8|M0)               acc0.0<1>:f   r16.0<1;1,0>:f    -acc1.0<1;1,0>:f {F@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r88.0<1;0>:f      r32.2<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   -r88.0<1;0>:f     acc0.0<1;0>:f     r87.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r31.3<0>:f      
        add (8|M0)               acc0.0<1>:f   r110.0<1;1,0>:f   -acc0.0<1;1,0>:f
        mov (8|M0)               r9.0<1>:f     -acc0.0<1;1,0>:f                 {Compacted}
        goto (8|M0)                          L62392                  L62648                
L62392:
        join (8|M0)                          L62648                                
L62408:
        mad (8|M0)               acc0.0<1>:f   r31.4<0;0>:f      r87.0<1;0>:f      r31.5<0>:f      
        mov (8|M0)               r6.0<1>:f     (abs)r110.0<1;1,0>:f             {Compacted}
        mad (8|M0)               acc0.0<1>:f   r31.6<0;0>:f      acc0.0<1;0>:f     r87.0<1>:f       {Compacted}
        add (8|M0)               r10.0<1>:d    r6.0<1;1,0>:d     -1050253722:d               {F@2}
        mad (8|M0)               acc0.0<1>:f   r31.7<0;0>:f      acc0.0<1;0>:f     r87.0<1>:f       {Compacted}
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r6.0<1;1,0>:ud    0x3F480000:ud             
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r10.0<1;1,0>:ud   0xAE6667:ud              {I@2}
        mad (8|M0)               acc0.0<1>:f   r32.0<0;0>:f      acc0.0<1;0>:f     r87.0<1>:f       {Compacted}
        add (8|M0)               r7.0<1>:d     r6.0<1;1,0>:d     -16777216:d              
        mad (8|M0)               acc0.0<1>:f   r32.1<0;0>:f      acc0.0<1;0>:f     r87.0<1>:f       {Compacted}
        mul (8|M0)               acc1.0<1>:f   r88.0<1;1,0>:f    -r110.0<1;1,0>:f {Compacted}
(f1.0)  sel (8|M0)               r17.0<1>:f    r7.0<1;1,0>:f     0.0:f               {I@1}
        mul (8|M0)               acc0.0<1>:f   r87.0<1;1,0>:f    acc0.0<1;1,0>:f 
(f1.1)  mov (8|M0)               r17.0<1>:ud   0x3E900000:ud                              {F@2}
        mad (8|M0)               acc0.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r87.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   -r17.0<1;0>:f     r87.0<1;0>:f      r32.2<0>:f       {Compacted,I@1}
        add (8|M0)               acc2.0<1>:f   -r17.0<1;1,0>:f   1.0:f               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -acc1.0<1;1,0>:f
        add (8|M0)               r9.0<1>:f     acc2.0<1;1,0>:f   acc0.0<1;1,0>:f 
L62648:
        join (8|M0)                          L63216                                
L62664:
        shl (8|M0)               r8.0<1>:d     r22.0<1;1,0>:d    30:w               {Compacted}
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r102.0<1;1,0>:ud  0x7F7FFFFF:ud             
(W)     mov (1|M0)               f1.0<1>:uw    r3.12<0;1,0>:uw                 
        bfn.0x78 (8|M0)          r2.0<1>:ud    r8.0<1;0>:ud      r32.4<0;0>:ud     r9.0<1>:ud       {A@1} // (~s0|~s1)^~s2
        and (8|M0)               r59.0<1>:d    r8.0<1;1,0>:d     -2147483648:d              
(~f1.1) sel (8|M0)               r89.0<1>:f    r2.0<1;1,0>:f     qnan(0x0):f               {I@2}
(f1.0)  goto (8|M0)                          L63024                  L63024                
L62768:
        mov (8|M0)               r6.0<1>:f     (abs)r110.0<1;1,0>:f             {Compacted}
        mad (8|M0)               acc0.0<1>:f   r31.4<0;0>:f      r87.0<1;0>:f      r31.5<0>:f      
        add (8|M0)               r10.0<1>:d    r6.0<1;1,0>:d     -1050253722:d               {F@2}
        mad (8|M0)               acc0.0<1>:f   r31.6<0;0>:f      acc0.0<1;0>:f     r87.0<1>:f       {Compacted}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r10.0<1;1,0>:ud   0xAE6667:ud              {I@1}
        add (8|M0)               r7.0<1>:d     r6.0<1;1,0>:d     -16777216:d              
        mad (8|M0)               acc0.0<1>:f   r31.7<0;0>:f      acc0.0<1;0>:f     r87.0<1>:f       {Compacted}
        mul (8|M0)               acc1.0<1>:f   r88.0<1;1,0>:f    -r110.0<1;1,0>:f {Compacted}
        mad (8|M0)               acc0.0<1>:f   r32.0<0;0>:f      acc0.0<1;0>:f     r87.0<1>:f       {Compacted}
(f1.0)  sel (8|M0)               r17.0<1>:f    r7.0<1;1,0>:f     0.0:f               {I@1}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r6.0<1;1,0>:ud    0x3F480000:ud              {F@1}
        mad (8|M0)               acc0.0<1>:f   r32.1<0;0>:f      acc0.0<1;0>:f     r87.0<1>:f       {Compacted}
        mul (8|M0)               acc0.0<1>:f   r87.0<1;1,0>:f    acc0.0<1;1,0>:f 
(f1.0)  mov (8|M0)               r17.0<1>:ud   0x3E900000:ud                             
        mad (8|M0)               acc0.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r87.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   -r17.0<1;0>:f     r87.0<1;0>:f      r32.2<0>:f       {Compacted,I@1}
        add (8|M0)               acc2.0<1>:f   -r17.0<1;1,0>:f   1.0:f               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -acc1.0<1;1,0>:f
        add (8|M0)               r118.0<1>:f   acc2.0<1;1,0>:f   acc0.0<1;1,0>:f 
        goto (8|M0)                          L63024                  L63160                
L63024:
        join (8|M0)                          L63160                                
L63040:
        mad (8|M0)               acc0.0<1>:f   r30.6<0;0>:f      r87.0<1;0>:f      r30.7<0>:f      
        mul (8|M0)               acc1.0<1>:f   r110.0<1;1,0>:f   r87.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   r31.0<0;0>:f      acc0.0<1;0>:f     r87.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r31.1<0;0>:f      acc0.0<1;0>:f     r87.0<1>:f       {Compacted}
        mad (8|M0)               r16.0<1>:f    r31.2<0;0>:f      acc0.0<1;0>:f     r87.0<1>:f       {Compacted}
        mul (8|M0)               acc0.0<1>:f   r16.0<1;1,0>:f    -acc1.0<1;1,0>:f {F@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r88.0<1;0>:f      r32.2<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   -r88.0<1;0>:f     acc0.0<1;0>:f     r87.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r31.3<0>:f      
        add (8|M0)               r118.0<1>:f   r110.0<1;1,0>:f   -acc0.0<1;1,0>:f
L63160:
        join (8|M0)                          L63216                                
L63176:
        xor (8|M0)               r8.0<1>:d     r114.0<1;1,0>:d   r118.0<1;1,0>:d  {Compacted,F@1}
        bfn.0x96 (8|M0)          r2.0<1>:ud    r8.0<1;0>:ud      r59.0<1;0>:ud     r102.0<1>:ud     {I@1} // s0^s1^s2
(~f1.1) sel (8|M0)               r88.0<1>:f    r2.0<1;1,0>:f     qnan(0x0):f               {I@1}
L63216:
        join (8|M0)                          L63232                                
L63232:
        add (8|M0)               r87.0<1>:d    r96.0<1;1,0>:d    14:w               {Compacted}
        mov (8|M0)               r2.0<1>:f     r87.0<1;1,0>:ud                  {Compacted,I@1}
        mul (8|M0)               r116.0<1>:f   r2.0<1;1,0>:f     0.0078125:f               {Compacted,F@1}
        cmp (8|M0)    (eq)f1.0   null<1>:d     r116.0<1;1,0>:d   987371264:d               {F@1}
(~f1.0) cmp (8|M0)    (eq)f1.0   null<1>:d     r116.0<1;1,0>:d   969974724:d              
(~f1.0) cmp (8|M0)    (eq)f1.0   null<1>:d     r116.0<1;1,0>:d   998371128:d              
(~f1.0) cmp (8|M0)    (eq)f1.0   null<1>:d     r116.0<1;1,0>:d   992228577:d              
(~f1.0) cmp (8|M0)    (eq)f1.0   null<1>:d     r116.0<1;1,0>:d   1030953463:d              
(f1.0)  cmp (8|M0)    (lt)f1.0   null<1>:ud    r34.6<0;1,0>:ud   0x9A1:uw             
(f1.0)  goto (8|M0)                          L68256                  L68256                
L63368:
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r2.0<1>:ud    r34.3<0;1,0>:d    20:w              
(W)     send.ugm (1|M0)          r6       r2      null:0  a0.0        0x2210A500           {ExBSO,A@1,$12} // wr:1+0, rd:1; load.ugm.d32x3t.a32.bss[a0.0]
(W)     mul (1|M0)               r3.6<1>:f     r6.2<0;1,0>:f     r34.2<0;1,0>:f   {$12.dst}
(W)     mul (1|M0)               r7.3<1>:f     r34.0<0;1,0>:f    r6.2<0;1,0>:f   
(W)     add (1|M0)               r5.7<1>:f     r3.6<0;1,0>:f     -1.0:f               {F@2}
(W)     mov (2|M0)               r7.0<1>:ud    r6.0<1;1,0>:ud                  
(W)     add (1|M0)               r7.4<1>:f     r7.3<0;1,0>:f     r5.7<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.3<1>:f     r7.0<0;1,0>:f     r5.7<0;1,0>:f    {I@1}
(W)     mul (1|M0)               r7.5<1>:f     r7.4<0;1,0>:f     0.25:f               {F@2}
(W)     mul (1|M0)               r10.1<1>:f    r7.4<0;1,0>:f     r7.4<0;1,0>:f   
(W)     add (1|M0)               r8.0<1>:f     -r7.5<0;1,0>:f    0x3EAAAAAB:f               {F@2}
(W)     add (1|M0)               r2.1<1>:f     r33.6<0;1,0>:f    r7.1<0;1,0>:f   
(W)     mul (1|M0)               r9.0<1>:f     r7.4<0;1,0>:f     r8.0<0;1,0>:f    {Compacted,F@2}
(W&~f0.1) sel (1|M0)             r3.7<1>:d     r7.3<0;1,0>:d     0:w              
(W)     add (1|M0)               r10.0<1>:f    r9.0<0;1,0>:f     -0.5:f               {Compacted,F@1}
(W&f0.1) sel (1|M0)              r5.7<1>:d     r7.3<0;1,0>:d     0:w              
(W)     mul (1|M0)               r11.0<1>:f    r10.1<0;1,0>:f    r10.0<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r2.0<1>:f     r33.7<0;1,0>:f    r6.3<0;1,0>:f   
(W)     add (1|M0)               r3.6<1>:f     r2.1<0;1,0>:f     r11.0<0;1,0>:f   {F@2}
(W)     add (1|M0)               r33.7<1>:f    r2.0<0;1,0>:f     r3.7<0;1,0>:f    {A@2}
(W)     add (1|M0)               r33.6<1>:f    r3.6<0;1,0>:f     r5.7<0;1,0>:f    {A@1}
        mul (8|M0)               acc0.0<1>:f   r116.0<1;1,0>:f   4097.0:f              
(W)     add (1|M0)               r12.0<1>:f    r33.7<0;1,0>:f    r33.6<0;1,0>:f   {F@2}
        add (8|M0)               acc1.0<1>:f   r116.0<1;1,0>:f   -acc0.0<1;1,0>:f
(W)     mul (1|M0)               r8.0<1>:f     r12.0<0;1,0>:f    4097.0:f               {F@2}
        add (8|M0)               r124.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
(W)     add (1|M0)               r8.1<1>:f     r12.0<0;1,0>:f    r8.0<0;1,0>:f    {Compacted,F@2}
        add (8|M0)               r123.0<1>:f   r116.0<1;1,0>:f   -r124.0<1;1,0>:f {Compacted,F@2}
(W)     add (1|M0)               r5.7<1>:f     r8.1<0;1,0>:f     -r8.0<0;1,0>:f   {F@2}
        mul (8|M0)               r83.0<1>:f    r124.0<1;1,0>:f   r5.7<0;1,0>:f    {Compacted,F@1}
        mov (8|M0)               r2.0<1>:f     (abs)r83.0<1;1,0>:f              {Compacted,F@1}
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r2.0<1;1,0>:ud    0x42819F00:ud              {F@1}
(~f1.1) cmp (8|M0)    (gt)f1.1   null<1>:ud    r116.0<1;1,0>:ud  0x7F7FFFFF:ud             
(~f1.1) cmp (8|M0)    (gt)f1.1   null<1>:d     r34.5<0;1,0>:d    -16777218:d              
(f1.1)  goto (8|M0)                          L64240                  L64240                
L63888:
        mul (8|M0)               acc0.0<1>:f   r83.0<1;1,0>:f    1.442695e+00:f              
(W)     add (1|M0)               r2.0<1>:f     r33.7<0;1,0>:f    -r5.7<0;1,0>:f   {I@4}
        add (8|M0)               r9.0<1>:f     acc0.0<1;1,0>:f   0x4B400000:f               {Compacted}
(W)     add (1|M0)               r3.6<1>:f     r33.6<0;1,0>:f    r2.0<0;1,0>:f    {F@2}
        add (8|M0)               acc0.0<1>:f   r9.0<1;1,0>:f     0xCB400000:f               {Compacted,F@2}
        mul (8|M0)               acc1.0<1>:f   r123.0<1;1,0>:f   r5.7<0;1,0>:f    {Compacted}
        mul (8|M0)               acc2.0<1>:f   r123.0<1;1,0>:f   r3.6<0;1,0>:f    {Compacted,F@3}
        mul (8|M0)               acc3.0<1>:f   acc0.0<1;1,0>:f   0x3F317200:f              
        mul (8|M0)               r8.0<1>:f     r124.0<1;1,0>:f   r3.6<0;1,0>:f    {Compacted}
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   acc2.0<1;1,0>:f 
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   0x35BFBE8E:f              
        add (8|M0)               acc2.0<1>:f   r83.0<1;1,0>:f    -acc3.0<1;1,0>:f
        add (8|M0)               acc1.0<1>:f   r8.0<1;1,0>:f     acc1.0<1;1,0>:f  {F@4}
        add (8|M0)               acc0.0<1>:f   acc2.0<1;1,0>:f   -acc0.0<1;1,0>:f
        shl (8|M0)               r11.0<1>:d    r9.0<1;1,0>:d     23:w               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   0x3C07D9FE:f              
        add (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   0x3D2B8392:f              
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   0x3E2AACAC:f              
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   0x3EFFFF34:f              
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   9.999999e-01:f              
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r8.0<1>:f     acc0.0<1;1,0>:f   1.0:f               {Compacted}
        add (8|M0)               r122.0<1>:d   r11.0<1;1,0>:d    r8.0<1;1,0>:d    {Compacted,A@1}
        goto (8|M0)                          L64240                  L68288                
L64240:
        join (8|M0)                          L68256                                
L64256:
        add (8|M0)               r2.0<1>:d     r116.0<1;1,0>:d   -2139095040:d              
        shr (8|M0)               r120.0<1>:ud  r116.0<1;1,0>:ud  23:w              
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r2.0<1;1,0>:ud    0xC0000000:ud              {I@2}
        and (8|M0)               r45.0<1>:d    r116.0<1;1,0>:d   8388607:d              
(f1.0)  goto (8|M0)                          L64664                  L64664                
L64336:
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r116.0<1;1,0>:ud  0x4B7FFFFF:ud             
(f0.1)  goto (8|M0)                          L64600                  L64600                
L64368:
        add (8|M0)               r2.0<1>:d     r116.0<1;1,0>:d   8388608:d              
        shr (8|M0)               r2.0<1>:ud    r2.0<1;1,0>:ud    23:w               {I@1}
        and (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     31:w               {Compacted,I@1}
        shl (8|M0)               r114.0<1>:d   r116.0<1;1,0>:d   acc0.0<1;1,0>:d 
        and (8|M0)    (eq)f1.1   null<1>:d     r114.0<1;1,0>:d   8388607:d               {I@1}
(~f1.1) goto (8|M0)                          L64536                  L64536                
L64456:
        and (8|M0)    (eq)f1.0   null<1>:d     r114.0<1;1,0>:d   8388608:d              
(W)     mov (1|M0)               r2.0<1>:hf    0x2:hf                             
(f1.0)  sel (8|M0)               r6.0<2>:b     r2.0<0;1,0>:w     1:w               {F@1}
        mov (8|M0)               r9.0<1>:b     r6.0<2;1,0>:b                    {I@1}
        goto (8|M0)                          L64536                  L64712                
L64536:
        join (8|M0)                          L64600                                
L64552:
(W)     mov (1|M0)               r2.0<2>:b     0:w                              
        mov (8|M0)               r9.0<1>:b     r2.0<0;1,0>:b                    {I@1}
        goto (8|M0)                          L64600                  L64712                
L64600:
        join (8|M0)                          L64664                                
L64616:
(W)     mov (1|M0)               r2.0<2>:b     2:w                              
        mov (8|M0)               r9.0<1>:b     r2.0<0;1,0>:b                    {I@1}
        goto (8|M0)                          L64664                  L64712                
L64664:
        join (8|M0)                          L64712                                
L64680:
(W)     mov (1|M0)               r2.0<2>:b     0:w                              
        mov (8|M0)               r9.0<1>:b     r2.0<0;1,0>:b                    {I@1}
L64712:
        join (8|M0)                          L68256                                
L64728:
        bfn.0xF8 (8|M0)          r2.0<1>:ud    r116.0<1;0>:ud    r32.3<0;0>:ud     r120.0<1>:ud     // s0&s1|s2
(W)     mov (1|M0)               r3.12<1>:hf   0x1:hf                             
        cmp (8|M0)    (ne)f0.1   null<1>:d     r2.0<1;1,0>:d     0:w               {I@1}
(f0.0)  sel (8|M0)               r6.0<1>:uw    r3.12<0;1,0>:uw   0x0:uw              {F@1}
(f0.1)  sel (8|M0)               r7.0<1>:uw    r3.12<0;1,0>:uw   0x0:uw             
        and (8|M0)    (ne)f1.0   null<1>:uw    r6.0<1;1,0>:uw    r7.0<1;1,0>:uw   {I@1}
(f1.0)  goto (8|M0)                          L64888                  L64888                
L64840:
        add (8|M0)               r8.0<1>:f     r3.5<0;1,0>:f     r116.0<1;1,0>:f  {Compacted}
        bfn.0xEA (8|M0)          r2.0<1>:ud    r34.1<0;0>:ud     r8.0<1;0>:ud      r32.4<0>:ud      {F@1} // s0|s1&s2
        mul (8|M0)               r122.0<1>:f   r2.0<1;1,0>:f     r2.0<1;1,0>:f    {Compacted,I@1}
        goto (8|M0)                          L64888                  L68288                
L64888:
        join (8|M0)                          L68256                                
L64904:
        cmp (8|M0)    (ne)f0.1   null<1>:d     r120.0<1;1,0>:d   255:w              
(W)     cmp (8|M0)    (ne)f0.0   null<1>:d     r33.5<0;1,0>:d    255:w              
(W)     mov (1|M0)               r2.0<1>:hf    0x1:hf                             
(~f0.1) cmp (8|M0)    (eq)f0.1   null<1>:d     r45.0<1;1,0>:d    0:w              
(W&~f0.0) cmp (8|M0)  (eq)f0.0   null<1>:d     r34.4<0;1,0>:d    0:w              
(f0.1)  sel (8|M0)               r7.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw              {F@1}
(f0.0)  sel (8|M0)               r6.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        and (8|M0)    (ne)f0.1   null<1>:uw    r6.0<1;1,0>:uw    r7.0<1;1,0>:uw   {I@1}
(f0.1)  goto (8|M0)                          L65072                  L65072                
L65048:
        add (8|M0)               r122.0<1>:f   r3.5<0;1,0>:f     r116.0<1;1,0>:f  {Compacted}
        goto (8|M0)                          L65072                  L68288                
L65072:
        join (8|M0)                          L68256                                
L65088:
(W)     mov (1|M0)               f1.0<1>:uw    r35.4<0;1,0>:uw                 
        mov (8|M0)               r94.0<1>:d    r9.0<1;1,0>:ub                  
(f1.0)  goto (8|M0)                          L65240                  L65240                
L65136:
        and (8|M0)               acc0.0<1>:d   r94.0<1;1,0>:d    r32.7<0;1,0>:d   {I@2}
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w              
        or (8|M0)                r2.0<1>:d     r2.0<1;1,0>:d     2408:w               {I@1}
        send.ugm (8|M0)          r6       r2      null:0  a0.0        0x22100500           {ExBSO,A@1,$13} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        mul (8|M0)               r122.0<1>:f   r32.6<0;1,0>:f    r6.0<1;1,0>:f    {Compacted,$13.dst}
        goto (8|M0)                          L65240                  L68288                
L65240:
        join (8|M0)                          L68256                                
L65256:
        cmp (8|M0)    (ne)f0.0   null<1>:d     r120.0<1;1,0>:d   255:w              
(W)     not (1|M0)               f0.1<1>:uw    f0.0<0;1,0>:uw                   {Compacted}
(~f0.1) cmp (8|M0)    (ne)f0.1   null<1>:d     r94.0<1;1,0>:d    0:w              
(f0.1)  cmp (8|M0)    (eq)f0.1   null<1>:f     r3.5<0;1,0>:f     -1.0:f               {A@1}
(f0.1)  goto (8|M0)                          L68168                  L68168                
L65328:
        cmp (8|M0)    (ne)f1.0   null<1>:d     r120.0<1;1,0>:d   255:w              
(f1.0)  cmp (8|M0)    (ne)f1.0   null<1>:d     r33.5<0;1,0>:d    255:w              
(~f1.0) goto (8|M0)                          L67912                  L67912                
L65376:
        or (8|M0)     (eq)f1.1   null<1>:d     r94.0<1;1,0>:d    r35.0<0;1,0>:d  
(f1.1)  goto (8|M0)                          L67872                  L67872                
L65408:
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r2.0<1>:ud    r34.7<0;1,0>:d    924:w              
(W)     send.ugm (1|M0)          r6       r2      null:0  a0.0        0x22108500           {ExBSO,A@1,$14} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     mov (1|M0)               r33.7<1>:f    r6.0<0;1,0>:f                    {Compacted,$14.dst}
(W)     add (1|M0)               r6.0<1>:ud    r35.1<0;1,0>:d    960:w               {F@1}
(W)     mul (1|M0)               r3.5<1>:f     r33.7<0;1,0>:f    r33.4<0;1,0>:f  
        sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          r12      r6      null:0  a0.0        0x22109500           {ExBSO,$15} // wr:1+0, rd:1; load.ugm.d32x2t.a32.bss[a0.0]
(W)     and (1|M0)               r3.6<1>:d     r3.5<0;1,0>:d     1966080:d               {F@1}
        and (8|M0)               acc0.0<1>:d   r94.0<1;1,0>:d    r32.7<0;1,0>:d  
(W)     add (1|M0)               r5.7<1>:d     r3.6<0;1,0>:d     131072:d               {I@2}
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   2:w               {$15.src}
(W)     shr (1|M0)               r7.0<1>:ud    r5.7<0;1,0>:ud    18:w               {I@2}
        or (8|M0)                r6.0<1>:d     r6.0<1;1,0>:d     2408:w               {I@2}
(W)     shl (1|M0)               r7.1<1>:d     r7.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r2.1<1>:d     r7.0<0;1,0>:d     3:w               {Compacted}
(W)     add (1|M0)               r8.0<1>:ud    r7.1<0;1,0>:d     1032:w               {I@2}
(W)     add (1|M0)               r13.0<1>:ud   r2.1<0;1,0>:d     1068:w               {I@2}
(W)     send.ugm (1|M0)          r9       r8      null:0  a0.0        0x22108500           {ExBSO,A@2,$0} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$0.src}
(W)     send.ugm (1|M0)          r8       r13     null:0  a0.0        0x22109500           {ExBSO,A@1,$1} // wr:1+0, rd:1; load.ugm.d32x2t.a32.bss[a0.0]
        send.ugm (8|M0)          r122     r6      null:0  a0.0        0x22100500           {ExBSO,$2} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               r33.6<1>:f    r9.0<0;1,0>:f                    {Compacted,$0.dst}
(W)     mul (1|M0)               r10.0<1>:f    r3.5<0;1,0>:f     r33.6<0;1,0>:f   {F@1}
(W)     and (1|M0)               r10.1<1>:d    r10.0<0;1,0>:d    507904:d               {F@1}
(W)     add (1|M0)               r11.0<1>:d    r10.1<0;1,0>:d    16384:w               {I@1}
(W)     shr (1|M0)               r2.0<1>:ud    r11.0<0;1,0>:ud   15:w               {I@1}
(W)     shl (1|M0)               r2.2<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     shl (1|M0)               r5.7<1>:d     r2.0<0;1,0>:d     3:w               {Compacted}
(W)     add (1|M0)               r14.0<1>:ud   r2.2<0;1,0>:d     1140:w               {I@2}
(W)     add (1|M0)               r15.0<1>:ud   r5.7<0;1,0>:d     1208:w               {I@2}
(W)     send.ugm (1|M0)          r9       r14     null:0  a0.0        0x22108500           {ExBSO,A@2,$3} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r16      r15     null:0  a0.0        0x22109500           {ExBSO,A@1,$4} // wr:1+0, rd:1; load.ugm.d32x2t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$4.src}
(W)     mov (2|M0)               r15.0<1>:f    r12.0<1;1,0>:f                   {Compacted,$15.dst}
        sync.nop                             null                             {Compacted,$3.src}
(W)     mov (2|M0)               r14.0<1>:f    r8.0<1;1,0>:f                    {Compacted,$1.dst}
(W)     add (1|M0)               r14.5<1>:f    r15.0<0;1,0>:f    r33.3<0;1,0>:f   {F@2}
(W)     add (1|M0)               r14.4<1>:f    r14.5<0;1,0>:f    r14.0<0;1,0>:f   {F@1}
(W)     mov (1|M0)               r14.7<1>:f    r9.0<0;1,0>:f                    {Compacted,$3.dst}
(W)     mov (2|M0)               r35.0<1>:f    r16.0<1;1,0>:f                   {Compacted,$4.dst}
(W)     mul (1|M0)               r14.6<1>:f    r10.0<0;1,0>:f    r14.7<0;1,0>:f   {F@2}
(W)     add (1|M0)               r14.3<1>:f    r14.4<0;1,0>:f    r35.0<0;1,0>:f   {F@2}
(W)     add (1|M0)               r14.2<1>:f    r14.6<0;1,0>:f    0xBFB88000:f               {F@2}
(W)     add (1|M0)               r33.5<1>:f    r14.3<0;1,0>:f    r14.2<0;1,0>:f   {F@1}
(W)     shr (1|M0)               r2.0<1>:ud    r33.5<0;1,0>:ud   23:w               {F@1}
(W)     and (1|M0)               r3.5<1>:d     r2.0<0;1,0>:d     255:w               {Compacted,I@1}
        add (8|M0)               r125.0<1>:d   r3.5<0;1,0>:d     r120.0<1;1,0>:d  {Compacted,I@1}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r125.0<1;1,0>:ud  0x109:uw              {I@1}
(f1.0)  goto (8|M0)                          L66200                  L66200                
L66080:
(W)     shr (1|M0)               r2.0<1>:ud    r33.5<0;1,0>:ud   29:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
(W)     and (1|M0)               r3.5<1>:d     r2.0<0;1,0>:d     4:w               {Compacted,I@2}
        sync.nop                             null                             {Compacted,$2.src}
(W)     add (1|M0)               r6.0<1>:ud    r3.5<0;1,0>:d     2396:w               {I@1}
(W)     send.ugm (1|M0)          r7       r6      null:0  a0.0        0x22108500           {ExBSO,A@1,$5} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     mul (1|M0)               r5.7<1>:f     r7.0<0;1,0>:f     r7.0<0;1,0>:f    {Compacted,$5.dst}
        sync.nop                             null                             {Compacted,$2.dst}
        mul (8|M0)               r122.0<1>:f   r122.0<1;1,0>:f   r5.7<0;1,0>:f    {Compacted,F@1}
        goto (8|M0)                          L66200                  L68288                
L66200:
        join (8|M0)                          L67872                                
L66216:
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r125.0<1;1,0>:ud  0xC0:uw             
(~f1.0) goto (8|M0)                          L67872                  L68288                
L66248:
(W)     mul (1|M0)               r11.0<1>:f    r33.7<0;1,0>:f    r33.6<0;1,0>:f  
(W)     add (1|M0)               r2.0<1>:f     r33.3<0;1,0>:f    -r14.5<0;1,0>:f 
(W)     mul (1|M0)               r12.0<1>:f    r11.0<0;1,0>:f    r14.7<0;1,0>:f   {Compacted,F@2}
(W)     add (1|M0)               r3.5<1>:f     r15.0<0;1,0>:f    r2.0<0;1,0>:f    {Compacted,F@2}
(W)     mul (1|M0)               r2.0<1>:f     r12.0<0;1,0>:f    4097.0:f               {F@2}
(W)     add (1|M0)               r3.6<1>:f     r14.5<0;1,0>:f    -r14.4<0;1,0>:f 
(W)     add (1|M0)               r2.1<1>:f     r2.0<0;1,0>:f     -r12.0<0;1,0>:f  {Compacted,F@2}
(W)     add (1|M0)               r6.0<1>:f     r14.4<0;1,0>:f    -r14.3<0;1,0>:f  {$2.src}
(W)     add (1|M0)               r12.1<1>:f    r2.0<0;1,0>:f     -r2.1<0;1,0>:f   {F@2}
(W)     add (1|M0)               r5.7<1>:f     r14.0<0;1,0>:f    r3.6<0;1,0>:f   
(W)     add (1|M0)               r7.0<1>:f     r35.0<0;1,0>:f    r6.0<0;1,0>:f    {Compacted,F@3}
(W)     mul (1|M0)               r6.0<1>:f     r33.2<0;1,0>:f    r12.1<0;1,0>:f   {F@3}
(W)     add (1|M0)               r13.0<1>:f    r12.0<0;1,0>:f    -r12.1<0;1,0>:f  {Compacted}
(W)     mul (1|M0)               r3.6<1>:f     r33.1<0;1,0>:f    r12.1<0;1,0>:f  
(W)     add (1|M0)               r7.1<1>:f     r3.5<0;1,0>:f     r5.7<0;1,0>:f    {F@5}
(W)     add (1|M0)               r3.5<1>:f     r6.0<0;1,0>:f     -r14.6<0;1,0>:f  {F@4}
(W)     add (1|M0)               r8.0<1>:f     r7.1<0;1,0>:f     r7.0<0;1,0>:f    {Compacted,F@2}
(W)     add (1|M0)               r5.7<1>:f     r3.6<0;1,0>:f     r3.5<0;1,0>:f    {F@2}
(W)     mul (1|M0)               r7.0<1>:f     r33.2<0;1,0>:f    r13.0<0;1,0>:f   {Compacted}
(W)     mul (1|M0)               r8.1<1>:f     r33.1<0;1,0>:f    r13.0<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r9.0<1>:f     r15.1<0;1,0>:f    r8.0<0;1,0>:f    {Compacted,F@4}
(W)     add (1|M0)               r8.0<1>:f     r7.0<0;1,0>:f     r5.7<0;1,0>:f    {Compacted,F@3}
(W)     add (1|M0)               r10.0<1>:f    r14.1<0;1,0>:f    r9.0<0;1,0>:f    {Compacted,F@2}
(W)     add (1|M0)               r9.1<1>:f     r8.1<0;1,0>:f     r8.0<0;1,0>:f    {Compacted,F@2}
(W)     add (1|M0)               r33.4<1>:f    r35.1<0;1,0>:f    r10.0<0;1,0>:f   {F@2}
(W)     add (1|M0)               r9.5<1>:f     r14.2<0;1,0>:f    r9.1<0;1,0>:f    {F@2}
(W)     add (1|M0)               r9.0<1>:f     r14.3<0;1,0>:f    -r33.5<0;1,0>:f 
(W)     mul (1|M0)               r2.0<1>:f     r9.5<0;1,0>:f     0x3DAB1EA1:f               {F@2}
(W)     add (1|M0)               r9.4<1>:f     r14.2<0;1,0>:f    r9.0<0;1,0>:f    {F@2}
(W)     add (1|M0)               r9.2<1>:f     -r2.0<0;1,0>:f    0x3E246F69:f               {F@2}
(W)     add (1|M0)               r7.0<1>:f     r9.4<0;1,0>:f     r9.1<0;1,0>:f    {F@2}
(W)     mul (1|M0)               r6.0<1>:f     r9.5<0;1,0>:f     r9.2<0;1,0>:f    {F@2}
(W)     add (1|M0)               r7.4<1>:f     r33.4<0;1,0>:f    r7.0<0;1,0>:f    {F@2}
(W)     add (1|M0)               r10.0<1>:f    r6.0<0;1,0>:f     0xBEB1C35D:f               {F@2}
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
(W)     mul (1|M0)               r3.5<1>:f     r9.5<0;1,0>:f     r10.0<0;1,0>:f   {F@1}
(W)     add (1|M0)               r11.0<1>:f    r3.5<0;1,0>:f     8.941205e-04:f               {F@1}
(W)     mul (1|M0)               r7.1<1>:f     r9.5<0;1,0>:f     r11.0<0;1,0>:f   {F@1}
(W)     add (1|M0)               r7.5<1>:f     r33.5<0;1,0>:f    r7.1<0;1,0>:f    {F@1}
(W)     add (1|M0)               r8.1<1>:f     r7.4<0;1,0>:f     r7.5<0;1,0>:f    {F@1}
(W)     add (1|M0)               r5.7<1>:f     r33.5<0;1,0>:f    -r7.5<0;1,0>:f  
(W)     mul (1|M0)               r6.1<1>:f     r8.1<0;1,0>:f     4097.0:f               {F@2}
(W)     add (1|M0)               r2.0<1>:f     r7.5<0;1,0>:f     -r8.1<0;1,0>:f  
(W)     add (1|M0)               r3.5<1>:f     r6.1<0;1,0>:f     -r8.1<0;1,0>:f   {F@2}
(W)     add (1|M0)               r8.0<1>:f     r7.1<0;1,0>:f     r5.7<0;1,0>:f   
(W)     add (1|M0)               r10.0<1>:f    r6.1<0;1,0>:f     -r3.5<0;1,0>:f   {F@2}
(W)     add (1|M0)               r8.2<1>:f     r7.4<0;1,0>:f     r2.0<0;1,0>:f   
        mul (8|M0)               acc0.0<1>:f   r124.0<1;1,0>:f   r10.0<0;1,0>:f   {Compacted,F@2}
(W)     add (1|M0)               r6.0<1>:f     r8.0<0;1,0>:f     r8.2<0;1,0>:f    {Compacted,F@2}
        add (8|M0)               r7.0<1>:f     acc0.0<1;1,0>:f   98304.0:f               {Compacted}
        mul (8|M0)               r2.0<1>:f     r116.0<1;1,0>:f   r6.0<0;1,0>:f    {Compacted,F@2}
        shl (8|M0)               r6.0<1>:d     r7.0<1;1,0>:d     3:w               {Compacted,A@1}
(W)     add (1|M0)               r9.0<1>:f     r8.1<0;1,0>:f     -r10.0<0;1,0>:f  {Compacted}
        and (8|M0)               acc2.0<1>:d   r6.0<1;1,0>:d     1016:w               {Compacted,I@1}
        mul (8|M0)               acc1.0<1>:f   r123.0<1;1,0>:f   r9.0<0;1,0>:f    {Compacted,F@1}
        add (8|M0)               r6.0<1>:d     acc2.0<1;1,0>:d   1344:w              
        mul (8|M0)               acc2.0<1>:f   r124.0<1;1,0>:f   r9.0<0;1,0>:f    {Compacted,A@1}
        send.ugm (8|M0)          r63      r6      null:0  a0.0        0x22201500           {ExBSO,$6} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        mul (8|M0)               acc3.0<1>:f   r123.0<1;1,0>:f   r10.0<0;1,0>:f   {Compacted}
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   acc2.0<1;1,0>:f 
        add (8|M0)               acc2.0<1>:f   r7.0<1;1,0>:f     -98304.0:f               {Compacted}
        add (8|M0)               acc1.0<1>:f   acc3.0<1;1,0>:f   acc1.0<1;1,0>:f 
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -acc2.0<1;1,0>:f
        add (8|M0)               acc1.0<1>:f   r2.0<1;1,0>:f     acc1.0<1;1,0>:f 
        shl (8|M0)               r16.0<1>:d    r7.0<1;1,0>:d     10:w               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        asr (8|M0)               r59.0<1>:d    r16.0<1;1,0>:d    17:w               {Compacted,I@1}
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   5.550411e-02:f              
        add (8|M0)               r8.0<1>:f     acc1.0<1;1,0>:f   2.402265e-01:f              
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   r8.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r8.0<1>:f     acc1.0<1;1,0>:f   6.931472e-01:f              
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r8.0<1;1,0>:f    {Compacted,F@1}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r63.0<1;1,0>:f   {Compacted,$6.dst}
        add (8|M0)               r101.0<1>:f   acc0.0<1;1,0>:f   r64.0<1;1,0>:f   {Compacted}
        add (8|M0)               r51.0<1>:f    r63.0<1;1,0>:f    r101.0<1;1,0>:f  {Compacted,F@1}
        shr (8|M0)               r2.0<1>:ud    r51.0<1;1,0>:ud   23:w               {F@1}
        and (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     255:w               {Compacted,I@1}
        add (8|M0)               r98.0<1>:d    acc0.0<1;1,0>:d   r59.0<1;1,0>:d  
        cmp (8|M0)    (lt)f0.1   null<1>:d     r98.0<1;1,0>:d    255:w               {I@1}
(f0.1)  goto (8|M0)                          L67304                  L67304                
L67280:
        mul (8|M0)               r122.0<1>:f   r122.0<1;1,0>:f   inf:f               {Compacted,$2.dst}
        goto (8|M0)                          L67304                  L68288                
L67304:
        join (8|M0)                          L67872                                
L67320:
        cmp (8|M0)    (gt)f0.0   null<1>:d     r98.0<1;1,0>:d    0:w              
(f0.0)  goto (8|M0)                          L67800                  L67800                
L67352:
        cmp (8|M0)    (gt)f1.1   null<1>:d     r98.0<1;1,0>:d    -10:w              
(f1.1)  goto (8|M0)                          L67560                  L67560                
L67384:
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r98.0<1;1,0>:ud   0xFFFFFFDF:ud             
(f1.0)  goto (8|M0)                          L67448                  L67448                
L67416:
        sync.nop                             null                             {Compacted,$2.dst}
        mul (8|M0)               r122.0<1>:f   r122.0<1;1,0>:f   0.0:f               {Compacted,F@1}
        goto (8|M0)                          L67448                  L68288                
L67448:
        join (8|M0)                          L67560                                
L67464:
        shl (8|M0)               r6.0<1>:d     r59.0<1;1,0>:d    23:w               {Compacted}
        sync.nop                             null                             {Compacted,$2.dst}
        mul (8|M0)               acc0.0<1>:f   r122.0<1;1,0>:f   5.421011e-20:f               {Compacted,F@1}
        add (8|M0)               acc2.0<1>:d   r6.0<1;1,0>:d     1602224128:d               {I@1}
        and (8|M0)               r6.0<1>:d     acc2.0<1;1,0>:d   2139095040:d              
        mul (8|M0)               r7.0<1>:f     r51.0<1;1,0>:f    r6.0<1;1,0>:f    {Compacted,I@1}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r122.0<1>:f   acc0.0<1;1,0>:f   0.0:f               {Compacted}
        goto (8|M0)                          L67560                  L68288                
L67560:
        join (8|M0)                          L67800                                
L67576:
        mul (8|M0)               acc0.0<1>:f   r51.0<1;1,0>:f    4097.0:f              
        shl (8|M0)               r7.0<1>:d     r59.0<1;1,0>:d    23:w               {Compacted,F@3}
        add (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   -r51.0<1;1,0>:f  {Compacted}
        add (8|M0)               acc2.0<1>:d   r7.0<1;1,0>:d     1602224128:d               {I@1}
        add (8|M0)               r10.0<1>:f    r63.0<1;1,0>:f    -r51.0<1;1,0>:f  {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -acc1.0<1;1,0>:f
        and (8|M0)               r7.0<1>:d     acc2.0<1;1,0>:d   2139095040:d              
        add (8|M0)               acc1.0<1>:f   r101.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted,F@2}
        mul (8|M0)               acc2.0<1>:f   acc0.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,I@1}
        add (8|M0)               acc0.0<1>:f   r51.0<1;1,0>:f    -acc0.0<1;1,0>:f
        mul (8|M0)               r9.0<1>:f     r122.0<1;1,0>:f   5.421011e-20:f               {Compacted,$2.dst}
        add (8|M0)               acc0.0<1>:f   acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mul (8|M0)               acc1.0<1>:f   r9.0<1;1,0>:f     acc2.0<1;1,0>:f  {F@2}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
        mul (8|M0)               acc0.0<1>:f   r9.0<1;1,0>:f     acc0.0<1;1,0>:f 
        add (8|M0)               acc0.0<1>:f   acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        add (8|M0)               r122.0<1>:f   acc0.0<1;1,0>:f   0.0:f               {Compacted}
        goto (8|M0)                          L67800                  L68288                
L67800:
        join (8|M0)                          L67872                                
L67816:
        shl (8|M0)               r8.0<1>:d     r98.0<1;1,0>:d    23:w               {Compacted}
        bfn.0xEA (8|M0)          r8.0<1>:ud    r8.0<1;0>:ud      r51.0<1;0>:ud     r32.5<0>:ud      {I@1} // s0|s1&s2
        sync.nop                             null                             {Compacted,$2.dst}
        mul (8|M0)               r122.0<1>:f   r122.0<1;1,0>:f   r8.0<1;1,0>:f    {Compacted,A@1}
        goto (8|M0)                          L67872                  L68288                
L67872:
        join (8|M0)                          L67912                                
L67888:
        mov (8|M0)               r122.0<1>:f   qnan(0x0):f                               {Compacted,$2.dst}
        goto (8|M0)                          L67912                  L68288                
L67912:
        join (8|M0)                          L68168                                
L67928:
(W)     mov (1|M0)               f0.1<1>:uw    r35.5<0;1,0>:uw                 
(f0.1)  goto (8|M0)                          L68128                  L68128                
L67960:
        and (8|M0)               acc0.0<1>:d   r94.0<1;1,0>:d    r32.7<0;1,0>:d  
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   2:w               {$2.src}
(W)     mov (1|M0)               f0.0<1>:uw    r35.6<0;1,0>:uw                 
        or (8|M0)                r6.0<1>:d     r6.0<1;1,0>:d     2408:w               {I@2}
        mul (8|M0)               r2.0<1>:f     r32.6<0;1,0>:f    r116.0<1;1,0>:f  {Compacted}
        sync.nop                             null                             {Compacted,I@1}
        send.ugm (8|M0)          r7       r6      null:0  a0.0        0x22100500           {ExBSO,$7} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(f0.0)  mov (8|M0)               r2.0<1>:f     inf:f                              
        sync.allwr                           ($2,$7)                
        mul (8|M0)               r122.0<1>:f   r2.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,F@1}
        goto (8|M0)                          L68128                  L68288                
L68128:
        join (8|M0)                          L68168                                
L68144:
        mov (8|M0)               r122.0<1>:f   0.0:f                               {Compacted,$2.dst}
        goto (8|M0)                          L68168                  L68288                
L68168:
        join (8|M0)                          L68256                                
L68184:
        shl (8|M0)               r2.0<1>:d     r94.0<1;1,0>:d    2:w               {Compacted,F@2}
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        or (8|M0)                r2.0<1>:d     r2.0<1;1,0>:d     2408:w               {I@2}
        send.ugm (8|M0)          r122     r2      null:0  a0.0        0x22100500           {ExBSO,A@1,$2} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        goto (8|M0)                          L68256                  L68288                
L68256:
        join (8|M0)                          L68288                                
L68272:
        mov (8|M0)               r122.0<1>:f   0x3F7FFFFF:f                               {$2.dst}
L68288:
        join (8|M0)                          L68304                                
L68304:
        sync.nop                             null                             {Compacted,$2.dst}
        and (8|M0)    (eq)f0.1   r2.0<1>:d     r122.0<1;1,0>:d   2139095040:d               {F@1}
(W)     mov (1|M0)               r3.5<1>:f     0x4F800000:f                               {Compacted}
        and (8|M0)    (eq)f0.0   null<1>:d     r122.0<1;1,0>:d   8388607:d              
(W)     mov (1|M0)               r5.12<1>:hf   0x1:hf                             
        cmp (8|M0)    (eq)f1.1   null<1>:d     r2.0<1;1,0>:d     0:w               {I@2}
(f0.1)  sel (8|M0)               r6.0<1>:f     r3.5<0;1,0>:f     1.0:f               {F@2}
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r2.0<1;1,0>:ud    0x64000000:ud              {F@1}
(f0.0)  sel (8|M0)               r9.0<1>:uw    r5.12<0;1,0>:uw   0x0:uw             
(f1.1)  sel (8|M0)               r8.0<1>:uw    r5.12<0;1,0>:uw   0x0:uw             
(f0.1)  mov (8|M0)               r6.0<1>:f     0x2F800000:f                              
        or (8|M0)     (ne)f1.1   null<1>:uw    r8.0<1;1,0>:uw    r9.0<1;1,0>:uw   {I@1}
        mul (8|M0)               r7.0<1>:f     r122.0<1;1,0>:f   r6.0<1;1,0>:f    {Compacted,F@1}
        math.inv (8|M0)          r7.0<1>:f     r7.0<1;1,0>:f                    {@1,$8}
(W)     not (1|M0)               f0.1<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
(W)     shl (1|M0) r8.0<1>:ud r58.1<0;1,0>:ud 8:w {A@1}
(W)     add (1|M0) r8.0<1>:ud r8.0<0;1,0>:ud 224:uw {A@1}
(W)     send.ugm (1|M0) r1 r8 null:0 a0.2 0x2210C500 {ExBSO,A@1,$15}
        sync.nop null {$15.dst}
        mul (8|M0) acc0.0<1>:f r7.0<1;1,0>:f r1.0<1;1,0>:f {$8.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r6.0<1;1,0>:f    {Compacted}
(f0.1)  cmp (8|M0)    (eq)f0.1   null<1>:f     r1.0<1;1,0>:f     r122.0<1;1,0>:f {I@1}
(~f0.1) sel (8|M0)               r114.0<1>:f   acc0.0<1;1,0>:f   1.0:f              
        cmp (8|M0)    (gt)f0.0   null<1>:f     (abs)r114.0<1;1,0>:f  10000.0:f           {F@1}
        mov (8|M0)               r38.0<1>:f    (abs)r114.0<1;1,0>:f             {Compacted}
(f0.0)  goto (8|M0)                          L68976                  L68976                
L68600:
        add (8|M0)               acc0.0<1>:f   r114.0<1;1,0>:f   0x3FC90FDB:f              
        mad (8|M0)               r12.0<1>:f    r29.0<0;0>:f      (abs)r114.0<1;0>:f  r29.1<0>:f    
        mad (8|M0)               r8.0<1>:f     r29.0<0;0>:f      acc0.0<1;0>:f     r29.1<0>:f       {Compacted}
        shl (8|M0)               r10.0<1>:d    r12.0<1;1,0>:d    31:w               {Compacted,F@2}
        shl (8|M0)               r6.0<1>:d     r8.0<1;1,0>:d     31:w               {Compacted,F@1}
        add (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     0xCB400000:f               {Compacted}
        add (8|M0)               acc1.0<1>:f   r12.0<1;1,0>:f    0xCB400000:f               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -0.5:f               {Compacted}
        mad (8|M0)               acc2.0<1>:f   (abs)r114.0<1;0>:f  acc1.0<1;0>:f   r29.2<0>:f      
        mad (8|M0)               acc3.0<1>:f   r114.0<1;0>:f     acc0.0<1;0>:f     r29.2<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     acc0.0<1;0>:f     r29.3<0>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     acc0.0<1;0>:f     r29.4<0>:f      
        mad (8|M0)               r7.0<1>:f     acc3.0<1;0>:f     acc0.0<1;0>:f     r29.5<0>:f      
        mad (8|M0)               acc0.0<1>:f   acc2.0<1;0>:f     acc1.0<1;0>:f     r29.3<0>:f      
        mul (8|M0)               r9.0<1>:f     r7.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,F@2}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r29.4<0>:f      
        xor (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     r7.0<1;1,0>:d    {Compacted,I@1}
        mad (8|M0)               acc2.0<1>:f   r29.6<0;0>:f      r9.0<1;0>:f       r29.7<0>:f       {F@2}
        mad (8|M0)               r7.0<1>:f     acc0.0<1;0>:f     acc1.0<1;0>:f     r29.5<0>:f       {I@1}
        mad (8|M0)               acc0.0<1>:f   r30.0<0;0>:f      acc2.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               r13.0<1>:f    r7.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,F@2}
        mad (8|M0)               acc0.0<1>:f   r30.1<0;0>:f      acc0.0<1;0>:f     r9.0<1>:f        {Compacted}
        mad (8|M0)               acc1.0<1>:f   r29.6<0;0>:f      r13.0<1;0>:f      r29.7<0>:f       {F@2}
        mul (8|M0)               acc0.0<1>:f   r9.0<1;1,0>:f     acc0.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   r30.0<0;0>:f      acc1.0<1;0>:f     r13.0<1>:f       {Compacted}
        mad (8|M0)               r97.0<1>:f    r6.0<1;0>:f       acc0.0<1;0>:f     r6.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r30.1<0;0>:f      acc1.0<1;0>:f     r13.0<1>:f       {Compacted}
        xor (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    r7.0<1;1,0>:d    {Compacted}
        mul (8|M0)               acc0.0<1>:f   r13.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (8|M0)               r8.0<1>:f     r10.0<1;0>:f      acc0.0<1;0>:f     r10.0<1>:f       {Compacted,I@1}
        bfn.0x78 (8|M0)          r121.0<1>:ud  r114.0<1;0>:ud    r32.4<0;0>:ud     r8.0<1>:ud       {F@1} // (~s0|~s1)^~s2
        goto (8|M0)                          L68976                  L72008                
L68976:
        join (8|M0)                          L72008                                
L68992:
        bfn.0xF8 (8|M0)          r2.0<1>:ud    r38.0<1;0>:ud     r32.3<0;0>:ud     r30.2<0>:ud      // s0&s1|s2
        shr (8|M0)               r8.0<1>:ud    r38.0<1;1,0>:ud   23:w              
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x63AB:uw              {I@2}
        mach (8|M0)              r6.0<1>:d     r2.0<1;1,0>:d     -28220501:d              
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x63AB:uw             
        mach (8|M0)              r7.0<1>:d     r2.0<1;1,0>:ud    0xFE5163AB:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x9041:uw             
        mach (8|M0)              r9.0<1>:d     r2.0<1;1,0>:d     1011060801:d              
(W)     mov (1|M0)               r3.10<1>:hf   -qnan(0x1E0):hf                             
        addc (8|M0)              r10.0<1>:ud   r9.0<1;1,0>:ud    r7.0<1;1,0>:ud   {AccWrEn,Compacted,I@1}
        mov (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x9041:uw             
        mach (8|M0)              r12.0<1>:d    r2.0<1;1,0>:ud    0x3C439041:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x9599:uw             
        add (8|M0)               r13.0<1>:d    r12.0<1;1,0>:d    r11.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r14.0<1>:d    r2.0<1;1,0>:d     -614296167:d              
        addc (8|M0)              r15.0<1>:ud   r13.0<1;1,0>:ud   r14.0<1;1,0>:ud  {AccWrEn,Compacted,I@1}
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x9599:uw             
        mach (8|M0)              r17.0<1>:d    r2.0<1;1,0>:ud    0xDB629599:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0xDDC0:uw             
        add (8|M0)               r18.0<1>:d    r17.0<1;1,0>:d    r16.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r7.0<1>:d     r2.0<1;1,0>:d     -181084736:d              
        add (8|M0)               r16.0<1>:d    -r8.0<1;1,0>:d    24:w               {Compacted}
        addc (8|M0)              r19.0<1>:ud   r18.0<1;1,0>:ud   r7.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        and (8|M0)               r16.0<1>:d    r16.0<1;1,0>:d    31:w               {Compacted,I@2}
        mov (8|M0)               r20.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0xDDC0:uw             
        mach (8|M0)              r9.0<1>:d     r2.0<1;1,0>:ud    0xF534DDC0:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x57D1:uw             
        add (8|M0)               r12.0<1>:d    r9.0<1;1,0>:d     r20.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r13.0<1>:d    r2.0<1;1,0>:d     -64530479:d              
        addc (8|M0)              r21.0<1>:ud   r12.0<1;1,0>:ud   r13.0<1;1,0>:ud  {AccWrEn,Compacted,I@1}
        mov (8|M0)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x57D1:uw             
        mach (8|M0)              r14.0<1>:d    r2.0<1;1,0>:ud    0xFC2757D1:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x1529:uw             
        add (8|M0)               r17.0<1>:d    r14.0<1;1,0>:d    r22.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r7.0<1>:d     r2.0<1;1,0>:d     1313084713:d              
        addc (8|M0)              r23.0<1>:ud   r17.0<1;1,0>:ud   r7.0<1;1,0>:ud   {AccWrEn,Compacted,I@1}
        add (8|M0)               r17.0<1>:d    r8.0<1;1,0>:d     -120:w               {Compacted}
        mov (8|M0)               r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x1529:uw             
        mach (8|M0)              r9.0<1>:d     r2.0<1;1,0>:ud    0x4E441529:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x836E:uw             
        add (8|M0)               r18.0<1>:d    r9.0<1;1,0>:d     r24.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r12.0<1>:d    r2.0<1;1,0>:d     -1560706194:d              
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r17.0<1;1,0>:ud   0x1F:uw             
        addc (8|M0)              r25.0<1>:ud   r18.0<1;1,0>:ud   r12.0<1;1,0>:ud  {AccWrEn,Compacted,I@2}
        and (8|M0)               r20.0<1>:d    r17.0<1;1,0>:d    31:w               {Compacted}
        mov (8|M0)               r26.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x836E:uw             
        mach (8|M0)              r13.0<1>:d    r2.0<1;1,0>:ud    0xA2F9836E:ud              {AccWrEn}
(f1.1)  sel (8|M0)               acc2.0<1>:d   r3.10<0;1,0>:w    0:w               {F@1}
        add (8|M0)               r14.0<1>:d    r13.0<1;1,0>:d    r26.0<1;1,0>:d   {Compacted,I@2}
        add3 (8|M0)              r13.0<1>:d    acc2.0<1;0>:d     r8.0<1;0>:d       -120:w              
(f1.1)  sel (8|M0)               r27.0<1>:d    r19.0<1;1,0>:d    r21.0<1;1,0>:d  
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r13.0<1;1,0>:ud   0x1F:uw              {I@2}
(f1.1)  sel (8|M0)               r28.0<1>:d    r15.0<1;1,0>:d    r19.0<1;1,0>:d  
(f1.1)  sel (8|M0)               r18.0<1>:d    r6.0<1;1,0>:d     r10.0<1;1,0>:d  
(f1.1)  sel (8|M0)               r12.0<1>:d    r10.0<1;1,0>:d    r15.0<1;1,0>:d  
(f0.0)  sel (8|M0)               r19.0<1>:d    r3.10<0;1,0>:w    0:w              
(f1.1)  sel (8|M0)               r7.0<1>:d     r23.0<1;1,0>:d    r25.0<1;1,0>:d  
        add3 (8|M0)              r6.0<1>:d     r19.0<1;0>:d      acc2.0<1;0>:d     r17.0<1>:d       {I@2}
(f1.1)  sel (8|M0)               r9.0<1>:d     r21.0<1;1,0>:d    r23.0<1;1,0>:d  
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r6.0<1;1,0>:ud    0x1F:uw              {I@2}
(f1.1)  mov (8|M0)               r14.0<1>:f    r25.0<1;1,0>:f                  
(~f0.0) mov (8|M0)               r18.0<1>:f    r12.0<1;1,0>:f                  
(f0.0)  mov (8|M0)               r14.0<1>:f    r7.0<1;1,0>:f                   
(f0.1)  sel (8|M0)               acc2.0<1>:d   r3.10<0;1,0>:w    0:w              
(f0.0)  mov (8|M0)               r7.0<1>:f     r9.0<1;1,0>:f                    {I@3}
        add3 (8|M0)              r10.0<1>:d    acc2.0<1;0>:d     r19.0<1;0>:d      r13.0<1>:d      
(f0.0)  mov (8|M0)               r9.0<1>:f     r27.0<1;1,0>:f                  
(f0.0)  mov (8|M0)               r27.0<1>:f    r28.0<1;1,0>:f                  
(f0.0)  mov (8|M0)               r28.0<1>:f    r12.0<1;1,0>:f                  
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r10.0<1;1,0>:ud   0x1F:uw              {A@1}
(f0.1)  mov (8|M0)               r14.0<1>:f    r7.0<1;1,0>:f                   
(f0.1)  mov (8|M0)               r7.0<1>:f     r9.0<1;1,0>:f                   
(f0.1)  mov (8|M0)               r9.0<1>:f     r27.0<1;1,0>:f                  
(~f0.1) mov (8|M0)               r18.0<1>:f    r28.0<1;1,0>:f                  
(f0.1)  mov (8|M0)               r27.0<1>:f    r28.0<1;1,0>:f                  
(f0.0)  sel (8|M0)               r11.0<1>:d    r7.0<1;1,0>:d     r14.0<1;1,0>:d   {F@4}
(f0.0)  sel (8|M0)               r15.0<1>:d    r3.10<0;1,0>:w    0:w              
(f0.0)  sel (8|M0)               r12.0<1>:d    r9.0<1;1,0>:d     r7.0<1;1,0>:d    {F@3}
(f0.0)  sel (8|M0)               r2.0<1>:d     r27.0<1;1,0>:d    r9.0<1;1,0>:d    {F@1}
(f0.0)  sel (8|M0)               r6.0<1>:d     r18.0<1;1,0>:d    r27.0<1;1,0>:d  
        shl (8|M0)               r21.0<1>:d    r11.0<1;1,0>:d    r20.0<1;1,0>:d   {Compacted,I@5}
        shr (8|M0)               r22.0<1>:ud   r12.0<1;1,0>:ud   r16.0<1;1,0>:d   {I@4}
        cmp (8|M0)    (eq)f0.0   null<1>:d     r15.0<1;1,0>:d    -r10.0<1;1,0>:d 
        or (8|M0)                r21.0<1>:d    r21.0<1;1,0>:d    r22.0<1;1,0>:d   {Compacted,I@2}
        shl (8|M0)               r13.0<1>:d    r12.0<1;1,0>:d    r20.0<1;1,0>:d   {Compacted}
        shr (8|M0)               r14.0<1>:ud   r2.0<1;1,0>:ud    r16.0<1;1,0>:d  
(f0.0)  sel (8|M0)               r7.0<1>:d     r11.0<1;1,0>:d    r21.0<1;1,0>:d   {I@3}
        shr (8|M0)               r16.0<1>:ud   r6.0<1;1,0>:ud    r16.0<1;1,0>:d  
        shr (8|M0)               r8.0<1>:ud    r7.0<1;1,0>:ud    29:w               {I@2}
        or (8|M0)                r13.0<1>:d    r13.0<1;1,0>:d    r14.0<1;1,0>:d   {Compacted}
(f0.0)  mov (8|M0)               r13.0<1>:f    r12.0<1;1,0>:f                   {I@1}
        and (8|M0)               r6.0<1>:d     r8.0<1;1,0>:d     1:w               {Compacted}
        shl (8|M0)               r9.0<1>:d     r7.0<1;1,0>:d     2:w               {Compacted}
        shr (8|M0)               acc2.0<1>:ud  r13.0<1;1,0>:ud   30:w               {F@1}
        mov (8|M0)               r24.0<1>:d    -r6.0<1;1,0>:d                   {I@3}
        shl (8|M0)               r20.0<1>:d    r2.0<1;1,0>:d     r20.0<1;1,0>:d   {Compacted}
        bfn.0x1E (8|M0)          r14.0<1>:ud   r9.0<1;0>:ud      acc2.0<1;0>:ud    r24.0<1>:ud      {I@2} // (s0|s1)^s2
        or (8|M0)                r20.0<1>:d    r20.0<1;1,0>:d    r16.0<1;1,0>:d   {Compacted,I@2}
(f0.0)  mov (8|M0)               r20.0<1>:f    r2.0<1;1,0>:f                    {I@1}
        lzd (8|M0)               r2.0<1>:ud    r14.0<1;1,0>:ud                  {F@1}
        shl (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    2:w               {Compacted}
        shr (8|M0)               acc2.0<1>:ud  r20.0<1;1,0>:ud   30:w              
        add (8|M0)               r12.0<1>:d    r2.0<1;1,0>:d     1:w               {Compacted,I@3}
        shl (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    2:w               {Compacted}
        bfn.0x78 (8|M0)          r15.0<1>:ud   r2.0<1;0>:ud      r30.3<0;0>:ud     r30.3<0>:ud      // (~s0|~s1)^~s2
        bfn.0x1E (8|M0)          r11.0<1>:ud   r13.0<1;0>:ud     acc2.0<1;0>:ud    r24.0<1>:ud      {I@5} // (s0|s1)^s2
        and (8|M0)               acc2.0<1>:d   r12.0<1;1,0>:d    31:w               {Compacted,I@4}
        xor (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    r24.0<1;1,0>:d   {Compacted,I@4}
        shr (8|M0)               r16.0<1>:ud   r11.0<1;1,0>:ud   r15.0<1;1,0>:d   {I@3}
        shl (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    acc2.0<1;1,0>:d 
        shl (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    acc2.0<1;1,0>:d 
        shr (8|M0)               r20.0<1>:ud   r20.0<1;1,0>:ud   r15.0<1;1,0>:d   {I@4}
        shl (8|M0)               r10.0<1>:d    r8.0<1;1,0>:d     31:w               {Compacted}
        or (8|M0)                r14.0<1>:d    r14.0<1;1,0>:d    r16.0<1;1,0>:d   {Compacted,I@4}
        or (8|M0)                r8.0<1>:d     r11.0<1;1,0>:d    r20.0<1;1,0>:d   {Compacted,I@3}
        shr (8|M0)               r13.0<1>:ud   r14.0<1;1,0>:ud   9:w               {I@2}
        shl (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    23:w               {Compacted}
        shr (8|M0)               r18.0<1>:ud   r8.0<1;1,0>:ud    9:w               {I@3}
        shl (8|M0)               r9.0<1>:d     r2.0<1;1,0>:d     23:w               {Compacted}
        or (8|M0)                r14.0<1>:d    r14.0<1;1,0>:d    r18.0<1;1,0>:d   {Compacted,I@2}
(W)     mov (1|M0)               r17.0<1>:f    0.5:f                               {Compacted}
        lzd (8|M0)               r16.0<1>:ud   r14.0<1;1,0>:ud                  {I@1}
        add (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    -r9.0<1;1,0>:d   {Compacted}
        add (8|M0)               acc2.0<1>:d   r16.0<1;1,0>:d    1:w               {Compacted,I@2}
        bfn.0x78 (8|M0)          r11.0<1>:ud   r16.0<1;0>:ud     r30.3<0;0>:ud     r30.3<0>:ud      // (~s0|~s1)^~s2
        and (8|M0)               acc2.0<1>:d   acc2.0<1;1,0>:d   31:w              
        shr (8|M0)               r11.0<1>:ud   r8.0<1;1,0>:ud    r11.0<1;1,0>:d   {I@2}
        shl (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    acc2.0<1;1,0>:d 
        add3 (8|M0)              acc2.0<1>:d   r2.0<1;0>:d       r16.0<1;0>:d      1:w              
        add3 (8|M0)              r21.0<1>:d    r13.0<1;0>:d      r10.0<1;0>:d      r17.0<0>:d       {F@1}
        or (8|M0)                r14.0<1>:d    r14.0<1;1,0>:d    r11.0<1;1,0>:d   {Compacted,I@3}
(W)     mov (1|M0)               r9.0<1>:f     -4.056482e+31:f                               {Compacted}
        shl (8|M0)               r19.0<1>:d    acc2.0<1;1,0>:d   23:w              
        mul (8|M0)               acc2.0<1>:f   r21.0<1;1,0>:f    0x3FC90FDA:f               {A@1}
        shr (8|M0)               r14.0<1>:ud   r14.0<1;1,0>:ud   9:w              
(W)     mov (1|M0)               r13.0<1>:f    1.0:f                               {Compacted}
        mad (8|M0)               acc3.0<1>:f   -acc2.0<1;0>:f    r21.0<1;0>:f      r30.5<0>:f      
        add3 (8|M0)              r14.0<1>:d    r14.0<1;0>:d      -r19.0<1;0>:d     r9.0<0>:d        {A@1}
        shr (8|M0)               r2.0<1>:ud    r7.0<1;1,0>:ud    30:w              
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r21.0<1;0>:f      r30.4<0>:f       {Compacted}
        add3 (8|M0)              r17.0<1>:d    r14.0<1;0>:d      r10.0<1;0>:d      r13.0<0>:d       {A@2}
        add (8|M0)               r94.0<1>:d    r6.0<1;1,0>:d     r2.0<1;1,0>:d    {Compacted,I@2}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r17.0<1;0>:f      r30.5<0>:f       {Compacted,I@2}
        and (8|M0)    (eq)f0.0   null<1>:d     r94.0<1;1,0>:d    1:w               {Compacted,I@1}
        add (8|M0)               r103.0<1>:f   acc2.0<1;1,0>:f   acc3.0<1;1,0>:f 
        add (8|M0)               acc2.0<1>:f   r103.0<1;1,0>:f   -acc2.0<1;1,0>:f {F@1}
        mul (8|M0)               r22.0<1>:f    r103.0<1;1,0>:f   r103.0<1;1,0>:f  {Compacted}
        add (8|M0)               r70.0<1>:f    acc3.0<1;1,0>:f   -acc2.0<1;1,0>:f
(f0.0)  goto (8|M0)                          L71200                  L71200                
L71056:
        mad (8|M0)               acc0.0<1>:f   r30.6<0;0>:f      r22.0<1;0>:f      r30.7<0>:f       {F@2}
        mul (8|M0)               acc1.0<1>:f   r103.0<1;1,0>:f   r22.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   r31.0<0;0>:f      acc0.0<1;0>:f     r22.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r31.1<0;0>:f      acc0.0<1;0>:f     r22.0<1>:f       {Compacted}
        mad (8|M0)               r16.0<1>:f    r31.2<0;0>:f      acc0.0<1;0>:f     r22.0<1>:f       {Compacted}
        mul (8|M0)               acc0.0<1>:f   r16.0<1;1,0>:f    -acc1.0<1;1,0>:f {F@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r70.0<1;0>:f      r32.2<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   -r70.0<1;0>:f     acc0.0<1;0>:f     r22.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r31.3<0>:f      
        add (8|M0)               acc0.0<1>:f   r103.0<1;1,0>:f   -acc0.0<1;1,0>:f
        mov (8|M0)               r92.0<1>:f    -acc0.0<1;1,0>:f                 {Compacted}
        goto (8|M0)                          L71200                  L71456                
L71200:
        join (8|M0)                          L71456                                
L71216:
        mad (8|M0)               acc0.0<1>:f   r31.4<0;0>:f      r22.0<1;0>:f      r31.5<0>:f      
        mov (8|M0)               r6.0<1>:f     (abs)r103.0<1;1,0>:f             {Compacted}
        mad (8|M0)               acc0.0<1>:f   r31.6<0;0>:f      acc0.0<1;0>:f     r22.0<1>:f       {Compacted}
        add (8|M0)               r10.0<1>:d    r6.0<1;1,0>:d     -1050253722:d               {F@2}
        mad (8|M0)               acc0.0<1>:f   r31.7<0;0>:f      acc0.0<1;0>:f     r22.0<1>:f       {Compacted}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r6.0<1;1,0>:ud    0x3F480000:ud             
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r10.0<1;1,0>:ud   0xAE6667:ud              {I@2}
        mad (8|M0)               acc0.0<1>:f   r32.0<0;0>:f      acc0.0<1;0>:f     r22.0<1>:f       {Compacted}
        add (8|M0)               r7.0<1>:d     r6.0<1;1,0>:d     -16777216:d              
        mad (8|M0)               acc0.0<1>:f   r32.1<0;0>:f      acc0.0<1;0>:f     r22.0<1>:f       {Compacted}
        mul (8|M0)               acc1.0<1>:f   r70.0<1;1,0>:f    -r103.0<1;1,0>:f {Compacted}
(f1.1)  sel (8|M0)               r17.0<1>:f    r7.0<1;1,0>:f     0.0:f               {I@1}
        mul (8|M0)               acc0.0<1>:f   r22.0<1;1,0>:f    acc0.0<1;1,0>:f 
(f1.0)  mov (8|M0)               r17.0<1>:ud   0x3E900000:ud                              {F@2}
        mad (8|M0)               acc0.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r22.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   -r17.0<1;0>:f     r22.0<1;0>:f      r32.2<0>:f       {Compacted,I@1}
        add (8|M0)               acc2.0<1>:f   -r17.0<1;1,0>:f   1.0:f               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -acc1.0<1;1,0>:f
        add (8|M0)               r92.0<1>:f    acc2.0<1;1,0>:f   acc0.0<1;1,0>:f 
L71456:
        join (8|M0)                          L72008                                
L71472:
        shl (8|M0)               r8.0<1>:d     r94.0<1;1,0>:d    30:w               {Compacted}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r38.0<1;1,0>:ud   0x7F7FFFFF:ud             
        bfn.0x78 (8|M0)          r2.0<1>:ud    r8.0<1;0>:ud      r32.4<0;0>:ud     r92.0<1>:ud      {A@1} // (~s0|~s1)^~s2
        and (8|M0)               r26.0<1>:d    r8.0<1;1,0>:d     -2147483648:d              
(~f1.0) sel (8|M0)               r97.0<1>:f    r2.0<1;1,0>:f     qnan(0x0):f               {I@2}
(f0.0)  goto (8|M0)                          L71816                  L71816                
L71560:
        mad (8|M0)               acc0.0<1>:f   r31.4<0;0>:f      r22.0<1;0>:f      r31.5<0>:f      
        mov (8|M0)               r6.0<1>:f     (abs)r103.0<1;1,0>:f             {Compacted}
        mad (8|M0)               acc0.0<1>:f   r31.6<0;0>:f      acc0.0<1;0>:f     r22.0<1>:f       {Compacted}
        add (8|M0)               r10.0<1>:d    r6.0<1;1,0>:d     -1050253722:d               {F@2}
        mad (8|M0)               acc0.0<1>:f   r31.7<0;0>:f      acc0.0<1;0>:f     r22.0<1>:f       {Compacted}
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r6.0<1;1,0>:ud    0x3F480000:ud             
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r10.0<1;1,0>:ud   0xAE6667:ud              {I@2}
        mad (8|M0)               acc0.0<1>:f   r32.0<0;0>:f      acc0.0<1;0>:f     r22.0<1>:f       {Compacted}
        add (8|M0)               r7.0<1>:d     r6.0<1;1,0>:d     -16777216:d              
        mad (8|M0)               acc0.0<1>:f   r32.1<0;0>:f      acc0.0<1;0>:f     r22.0<1>:f       {Compacted}
        mul (8|M0)               acc1.0<1>:f   r70.0<1;1,0>:f    -r103.0<1;1,0>:f {Compacted}
(f0.1)  sel (8|M0)               r17.0<1>:f    r7.0<1;1,0>:f     0.0:f               {I@1}
        mul (8|M0)               acc0.0<1>:f   r22.0<1;1,0>:f    acc0.0<1;1,0>:f 
(f0.0)  mov (8|M0)               r17.0<1>:ud   0x3E900000:ud                              {F@2}
        mad (8|M0)               acc0.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r22.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   -r17.0<1;0>:f     r22.0<1;0>:f      r32.2<0>:f       {Compacted,I@1}
        add (8|M0)               acc2.0<1>:f   -r17.0<1;1,0>:f   1.0:f               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -acc1.0<1;1,0>:f
        add (8|M0)               r90.0<1>:f    acc2.0<1;1,0>:f   acc0.0<1;1,0>:f 
        goto (8|M0)                          L71816                  L71952                
L71816:
        join (8|M0)                          L71952                                
L71832:
        mad (8|M0)               acc0.0<1>:f   r30.6<0;0>:f      r22.0<1;0>:f      r30.7<0>:f      
        mul (8|M0)               acc1.0<1>:f   r103.0<1;1,0>:f   r22.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   r31.0<0;0>:f      acc0.0<1;0>:f     r22.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r31.1<0;0>:f      acc0.0<1;0>:f     r22.0<1>:f       {Compacted}
        mad (8|M0)               r16.0<1>:f    r31.2<0;0>:f      acc0.0<1;0>:f     r22.0<1>:f       {Compacted}
        mul (8|M0)               acc0.0<1>:f   r16.0<1;1,0>:f    -acc1.0<1;1,0>:f {F@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r70.0<1;0>:f      r32.2<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   -r70.0<1;0>:f     acc0.0<1;0>:f     r22.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r31.3<0>:f      
        add (8|M0)               r90.0<1>:f    r103.0<1;1,0>:f   -acc0.0<1;1,0>:f
L71952:
        join (8|M0)                          L72008                                
L71968:
        xor (8|M0)               r8.0<1>:d     r114.0<1;1,0>:d   r90.0<1;1,0>:d   {Compacted,F@1}
        bfn.0x96 (8|M0)          r2.0<1>:ud    r8.0<1;0>:ud      r26.0<1;0>:ud     r38.0<1>:ud      {I@1} // s0^s1^s2
(~f1.0) sel (8|M0)               r121.0<1>:f   r2.0<1;1,0>:f     qnan(0x0):f               {I@1}
L72008:
        join (8|M0)                          L72024                                
L72024:
(W)     mul (1|M0)               acc0.0<1>:ud  r58.1<0;1,0>:ud   r3.2<0;1,0>:uw  
(W)     mach (1|M0)              r64.0<1>:ud   r58.1<0;1,0>:ud   r3.1<0;1,0>:ud  
(W)     mul (1|M0)               acc0.0<1>:ud  r58.1<0;1,0>:ud   r3.0<0;1,0>:uw  
(W)     mach (1|M0)              r2.0<1>:ud    r58.1<0;1,0>:ud   r3.0<0;1,0>:ud   {Compacted,F@1}
(W)     shl (1|M0)               r63.0<1>:d    r58.6<0;1,0>:d    9:w               {Compacted}
(W)     shl (1|M0)               r5.6<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
        shl (8|M0)               r59.0<1>:d    r62.0<1;1,0>:d    5:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r4.6<0;1,0>:d                    {A@1}
(W)     add3 (1|M0)              r5.7<1>:d     r4.0<0;0>:d       r5.6<0;0>:d       r63.0<0>:d       {I@3}
(W)     add (1|M0)               r8.0<1>:d     r4.0<0;1,0>:d     r5.6<0;1,0>:d    {Compacted}
        add3 (8|M0)              r6.0<1>:d     r5.7<0;0>:d       r59.0<1;0>:d      256:w               {I@2}
        add3 (8|M0)              r7.0<1>:d     r8.0<0;0>:d       r63.0<0;0>:d      r59.0<1>:d       {I@2}
        send.ugm (8|M0)          r9       r6      null:0  a0.0        0x22804500           {ExBSO,A@2,$9} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.0]
        send.ugm (8|M0)          r18      r7      null:0  a0.0        0x22804500           {ExBSO,A@1,$10} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.1<0;1,0>:d                    {A@1}
        add (8|M0)               r123.0<1>:d   r59.0<1;1,0>:d    256:w               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r58.6<0;1,0>:ud   r3.6<0;1,0>:uw  
(W)     shr (1|M0)               r63.2<1>:ud   r58.1<0;1,0>:ud   3:w              
        send.ugm (8|M0)          r26      r123    null:0  a0.0        0x22804500           {ExBSO,A@3,$11} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.0]
        send.ugm (8|M0)          r34      r59     null:0  a0.0        0x22804500           {ExBSO,$12} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.0]
(W)     and (1|M0)               r63.1<1>:d    r58.1<0;1,0>:d    7:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r58.6<0;1,0>:ud   r3.2<0;1,0>:ud  
(W)     mov (1|M0)               a0.0<1>:ud    r5.3<0;1,0>:d                    {A@1}
        mul (8|M0)               acc2.0<1>:f   r9.0<1;1,0>:f     r9.0<1;1,0>:f    {Compacted,$9.dst}
        mul (8|M0)               acc3.0<1>:f   r10.0<1;1,0>:f    r10.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r17.0<1>:f    r13.0<1;1,0>:f    r13.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r48.0<1>:f    r14.0<1;1,0>:f    r14.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r2.0<1>:f     r11.0<1;1,0>:f    r11.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r42.0<1>:f    r15.0<1;1,0>:f    r15.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r8.0<1>:f     acc2.0<1;0>:f     r18.0<1;0>:f      r18.0<1>:f       {$10.dst}
        mad (8|M0)               r6.0<1>:f     acc3.0<1;0>:f     r19.0<1;0>:f      r19.0<1>:f      
        mad (8|M0)               r7.0<1>:f     r17.0<1;0>:f      r22.0<1;0>:f      r22.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r43.0<1>:f    r48.0<1;0>:f      r23.0<1;0>:f      r23.0<1>:f       {Compacted,F@6}
        mul (8|M0)               r54.0<1>:f    r12.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r50.0<1>:f    r16.0<1;1,0>:f    r16.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r46.0<1>:f    r2.0<1;0>:f       r20.0<1;0>:f      r20.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r47.0<1>:f    r42.0<1;0>:f      r24.0<1;0>:f      r24.0<1>:f       {Compacted,F@7}
        add (8|M0)               r8.0<1>:f     r8.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,F@6}
        add (8|M0)               r6.0<1>:f     r6.0<1;1,0>:f     r43.0<1;1,0>:f   {Compacted,F@6}
        mad (8|M0)               r49.0<1>:f    r54.0<1;0>:f      r21.0<1;0>:f      r21.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r51.0<1>:f    r50.0<1;0>:f      r25.0<1;0>:f      r25.0<1>:f       {Compacted,F@6}
        add (8|M0)               acc3.0<1>:f   r46.0<1;1,0>:f    r47.0<1;1,0>:f   {Compacted,F@5}
        add (8|M0)               acc2.0<1>:f   r8.0<1;1,0>:f     r6.0<1;1,0>:f    {Compacted,F@4}
        add (8|M0)               r49.0<1>:f    r49.0<1;1,0>:f    r51.0<1;1,0>:f   {Compacted,F@3}
        add (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   acc3.0<1;1,0>:f 
(W)     mov (8|M0)               r17.0<1>:ud   0x0:ud                             
        add (8|M0)               r17.0<1>:f    acc2.0<1;1,0>:f   r49.0<1;1,0>:f   {Compacted,A@1}
(W)     mach (1|M0)              r44.0<1>:ud   r58.6<0;1,0>:ud   r3.3<0;1,0>:ud   {AccWrEn}
(W)     mov (4|M0)               r2.0<1>:ud    r17.4<1;1,0>:ud                  {F@1}
(W)     mov (1|M0)               r43.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (4|M0)               r42.0<1>:f    r17.0<1;1,0>:f    r2.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r3.0<1>:f     r42.0<0;1,0>:f    r42.2<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r3.1<1>:f     r42.1<0;1,0>:f    r42.3<0;1,0>:f  
(W)     add (1|M0)               r4.0<1>:f     r3.0<0;1,0>:f     r3.1<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r3.0<1>:d     r43.0<0;1,0>:d    r63.2<0;1,0>:d   {Compacted,A@1}
(W)     mul (1|M0)               r5.1<1>:f     r4.0<0;1,0>:f     0.0078125:f               {Compacted}
(W)     shl (1|M0)               r4.0<1>:d     r3.0<0;1,0>:d     11:w               {Compacted,A@1}
(W)     add (1|M0)               r7.0<1>:f     r5.1<0;1,0>:f     1e-06:f              
(W)     add (1|M0)               r3.0<1>:d     r4.3<0;1,0>:d     r4.0<0;1,0>:d    {Compacted,I@1}
        sync.nop                             null                             {Compacted,F@1}
(W)     math.rsqt (1|M0)         r6.0<1>:f     r7.0<0;1,0>:f                    {$13}
        sync.nop                             null                             {Compacted,$13.dst}
        mul (8|M0)               r45.0<1>:f    r6.0<0;1,0>:f     r26.0<1;1,0>:f   {Compacted,$11.dst}
        mul (8|M0)               r8.0<1>:f     r6.0<0;1,0>:f     r27.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r46.0<1>:f    r6.0<0;1,0>:f     r28.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r2.0<1>:f     r6.0<0;1,0>:f     r29.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r17.0<1>:f    r6.0<0;1,0>:f     r30.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r42.0<1>:f    r6.0<0;1,0>:f     r31.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r47.0<1>:f    r6.0<0;1,0>:f     r32.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r48.0<1>:f    r6.0<0;1,0>:f     r33.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r7.0<1>:f     r6.0<0;1,0>:f     r34.0<1;1,0>:f   {Compacted,$12.dst}
        mul (8|M0)               r49.0<1>:f    r6.0<0;1,0>:f     r35.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r50.0<1>:f    r6.0<0;1,0>:f     r36.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r51.0<1>:f    r6.0<0;1,0>:f     r37.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r52.0<1>:f    r6.0<0;1,0>:f     r38.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r53.0<1>:f    r6.0<0;1,0>:f     r39.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r54.0<1>:f    r6.0<0;1,0>:f     r40.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r55.0<1>:f    r6.0<0;1,0>:f     r41.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r56.0<1>:f    r9.0<1;1,0>:f     r45.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r26.0<1>:f    r10.0<1;1,0>:f    r8.0<1;1,0>:f    {Compacted}
        mul (8|M0)               r27.0<1>:f    r11.0<1;1,0>:f    r46.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r28.0<1>:f    r12.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted}
        mul (8|M0)               acc3.0<1>:f   r13.0<1;1,0>:f    r17.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc0.0<1>:f   r14.0<1;1,0>:f    r42.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r15.0<1;1,0>:f    r47.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r32.0<1>:f    r16.0<1;1,0>:f    r48.0<1;1,0>:f   {Compacted}
        shl (8|M0)               r33.0<1>:w    r57.0<1;1,0>:w    8:w              
        mul (8|M0)               r36.0<1>:f    r19.0<1;1,0>:f    r49.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r37.0<1>:f    r20.0<1;1,0>:f    r50.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r40.0<1>:f    r22.0<1;1,0>:f    r52.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r41.0<1>:f    r23.0<1;1,0>:f    r53.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r45.0<1>:f    r25.0<1;1,0>:f    r55.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r8.0<1>:f     r21.0<1;1,0>:f    r51.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r10.0<1>:f    r66.0<1;1,0>:f    r26.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r2.0<1>:f     r61.0<1;1,0>:f    r56.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r11.0<1>:f    r73.0<1;1,0>:f    r27.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   r24.0<1;1,0>:f    r54.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r6.0<1>:f     r78.0<1;1,0>:f    r28.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r14.0<1>:f    r81.0<1;1,0>:f    acc3.0<1;1,0>:f 
        mul (8|M0)               r15.0<1>:f    r86.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mul (8|M0)               r57.0<1>:f    r18.0<1;1,0>:f    r7.0<1;1,0>:f    {Compacted,I@1}
        mul (8|M0)               r34.0<1>:f    r97.0<1;1,0>:f    r32.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r7.0<1>:f     r89.0<1;1,0>:f    acc1.0<1;1,0>:f 
        mul (8|M0)               r35.0<1>:f    r80.0<1;1,0>:f    -acc3.0<1;1,0>:f
        mul (8|M0)               r38.0<1>:f    r85.0<1;1,0>:f    -acc0.0<1;1,0>:f
        mul (8|M0)               r39.0<1>:f    r88.0<1;1,0>:f    -acc1.0<1;1,0>:f
        mov (8|M0)               r126.0<1>:d   r33.0<1;1,0>:uw                 
        mul (8|M0)               r19.0<1>:f    r65.0<1;1,0>:f    -r26.0<1;1,0>:f  {Compacted}
        mul (8|M0)               acc0.0<1>:f   r72.0<1;1,0>:f    -r27.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r23.0<1>:f    r77.0<1;1,0>:f    -r28.0<1;1,0>:f  {Compacted}
        mad (8|M0)               r12.0<1>:f    r10.0<1;0>:f      r36.0<1;0>:f      r65.0<1>:f       {Compacted}
        mad (8|M0)               r13.0<1>:f    r11.0<1;0>:f      r37.0<1;0>:f      r72.0<1>:f       {Compacted}
        mad (8|M0)               r16.0<1>:f    r6.0<1;0>:f       r8.0<1;0>:f       r77.0<1>:f       {Compacted}
        mad (8|M0)               r20.0<1>:f    r14.0<1;0>:f      r40.0<1;0>:f      r80.0<1>:f       {Compacted}
        mul (8|M0)               r18.0<1>:f    r60.0<1;1,0>:f    -r56.0<1;1,0>:f  {Compacted}
        mad (8|M0)               r21.0<1>:f    r15.0<1;0>:f      r41.0<1;0>:f      r85.0<1>:f       {Compacted}
        mad (8|M0)               r9.0<1>:f     r2.0<1;0>:f       r57.0<1;0>:f      r60.0<1>:f       {Compacted}
        mul (8|M0)               acc1.0<1>:f   r121.0<1;1,0>:f   -r32.0<1;1,0>:f  {Compacted}
        mad (8|M0)               r10.0<1>:f    r34.0<1;0>:f      r45.0<1;0>:f      r121.0<1>:f      {Compacted}
        mad (8|M0)               r2.0<1>:f     r7.0<1;0>:f       acc2.0<1;0>:f     r88.0<1>:f       {Compacted}
(W)     shl (1|M0)               r5.1<1>:d     r63.1<0;1,0>:d    2:w               {Compacted}
        mad (8|M0)               r27.0<1>:f    r35.0<1;0>:f      r40.0<1;0>:f      r81.0<1>:f       {Compacted}
        mad (8|M0)               r25.0<1>:f    acc0.0<1;0>:f     r37.0<1;0>:f      r73.0<1>:f      
        mad (8|M0)               r28.0<1>:f    r39.0<1;0>:f      acc2.0<1;0>:f     r89.0<1>:f       {Compacted}
        add3 (8|M0)              acc2.0<1>:d   r4.3<0;0>:d       r4.0<0;0>:d       r126.0<1>:d      {A@1}
        mov (8|M0)               r30.0<2>:hf   r12.0<1;1,0>:f                  
        mad (8|M0)               r6.0<1>:f     r19.0<1;0>:f      r36.0<1;0>:f      r66.0<1>:f       {Compacted}
        mov (8|M0)               r31.0<2>:hf   r13.0<1;1,0>:f                  
        mad (8|M0)               r14.0<1>:f    r23.0<1;0>:f      r8.0<1;0>:f       r78.0<1>:f       {Compacted}
        mad (8|M0)               r24.0<1>:f    r18.0<1;0>:f      r57.0<1;0>:f      r61.0<1>:f       {Compacted}
        mad (8|M0)               r15.0<1>:f    r38.0<1;0>:f      r41.0<1;0>:f      r86.0<1>:f       {Compacted}
        mov (8|M0)               r29.0<2>:hf   r9.0<1;1,0>:f                   
        mad (8|M0)               r7.0<1>:f     acc1.0<1;0>:f     r45.0<1;0>:f      r97.0<1>:f      
        mov (8|M0)               r22.0<2>:hf   r21.0<1;1,0>:f                  
        mov (8|M0)               r19.0<2>:hf   r20.0<1;1,0>:f                  
        mov (8|M0)               r8.0<2>:hf    r2.0<1;1,0>:f                   
        mov (8|M0)               r23.0<2>:hf   r10.0<1;1,0>:f                  
        mov (8|M0)               r18.0<2>:hf   r16.0<1;1,0>:f                  
        add3 (8|M0)              r17.0<1>:d    r3.0<0;0>:d       r126.0<1;0>:d     r5.1<0>:d        {I@2}
        mov (8|M0)               r12.0<2>:hf   r6.0<1;1,0>:f                   
        add3 (8|M0)              r13.0<1>:d    acc2.0<1;0>:d     r5.1<0;0>:d       64:w              
        add3 (8|M0)              r9.0<1>:d     acc2.0<1;0>:d     r5.1<0;0>:d       32:w               {F@7}
        mov (8|M0)               r26.0<2>:hf   r24.0<1;1,0>:f                  
        mov (8|M0)               r21.0<2>:hf   r27.0<1;1,0>:f                  
        add3 (8|M0)              r20.0<1>:d    acc2.0<1;0>:d     r5.1<0;0>:d       128:w               {F@7}
        add3 (8|M0)              r2.0<1>:d     acc2.0<1;0>:d     r5.1<0;0>:d       96:w               {F@6}
        mov (8|M0)               r10.0<2>:hf   r14.0<1;1,0>:f                  
        mov (8|M0)               r16.0<2>:hf   r25.0<1;1,0>:f                  
        mov (8|M0)               r12.1<2>:uw   r30.0<2;1,0>:uw                  {F@5}
        mov (8|M0)               r6.0<2>:hf    r15.0<1;1,0>:f                  
        mov (8|M0)               r26.1<2>:uw   r29.0<2;1,0>:uw                  {F@5}
        add3 (8|M0)              r24.0<1>:d    acc2.0<1;0>:d     r5.1<0;0>:d       160:w              
        mov (8|M0)               r21.1<2>:uw   r19.0<2;1,0>:uw                  {F@4}
        mov (8|M0)               r10.1<2>:uw   r18.0<2;1,0>:uw                  {F@3}
        mov (8|M0)               r14.0<2>:hf   r7.0<1;1,0>:f                   
        mov (8|M0)               r16.1<2>:uw   r31.0<2;1,0>:uw                  {F@3}
        mov (8|M0)               r25.0<2>:hf   r28.0<1;1,0>:f                  
        add3 (8|M0)              r30.0<1>:d    acc2.0<1;0>:d     r5.1<0;0>:d       224:w              
        mov (8|M0)               r6.1<2>:uw    r22.0<2;1,0>:uw                  {F@3}
        add3 (8|M0)              r29.0<1>:d    acc2.0<1;0>:d     r5.1<0;0>:d       192:w              
        mov (8|M0)               r14.1<2>:uw   r23.0<2;1,0>:uw                  {F@2}
        mov (8|M0)               r25.1<2>:uw   r8.0<2;1,0>:uw                   {F@1}
        send.ugm (8|M0)          null     r17     r26:1   a0.0        0x22000504           {ExBSO,A@7,$14} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r9      r12:1   a0.0        0x22000504           {ExBSO,$15} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r13     r16:1   a0.0        0x22000504           {ExBSO,A@6,$0} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r2      r10:1   a0.0        0x22000504           {ExBSO,$1} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r20     r21:1   a0.0        0x22000504           {ExBSO,$2} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r24     r6:1    a0.0        0x22000504           {ExBSO,A@4,$3} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r29     r25:1   a0.0        0x22000504           {ExBSO,A@1,$4} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r30     r14:1   a0.0        0x22000504           {ExBSO,$5} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               r3.0<1>:d     r44.0<0;1,0>:d                  
(~f0.0) goto (8|M0)                          L77456                  L77456                
L74032:
(W)     shl (1|M0)               r4.0<1>:d     r64.0<0;1,0>:d    2:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r4.7<0;1,0>:d                    {A@1}
(W)     add3 (1|M0)              r4.3<1>:d     r4.1<0;0>:d       r4.0<0;0>:d       r63.0<0>:d       {I@2}
(W)     add (1|M0)               r5.1<1>:d     r4.1<0;1,0>:d     r4.0<0;1,0>:d    {Compacted}
        sync.nop                             null                             {Compacted,$1.src}
        add3 (8|M0)              r2.0<1>:d     r4.3<0;0>:d       r59.0<1;0>:d      256:w               {I@2}
        sync.nop                             null                             {Compacted,$3.src}
        add3 (8|M0)              r6.0<1>:d     r5.1<0;0>:d       r63.0<0;0>:d      r59.0<1>:d       {I@2}
        send.ugm (8|M0)          r7       r2      null:0  a0.0        0x22804500           {ExBSO,A@2,$6} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.0]
        send.ugm (8|M0)          r18      r6      null:0  a0.0        0x22804500           {ExBSO,A@1,$7} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
(W)     mul (1|M0)               acc0.0<1>:d   r58.6<0;1,0>:d    r3.8<0;1,0>:uw  
(W)     mov (1|M0)               a0.2<1>:ud    r5.0<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r26      r123    null:0  a0.0        0x22804500           {ExBSO,$8} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.0]
        send.ugm (8|M0)          r34      r59     null:0  a0.0        0x22804500           {ExBSO,$9} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        mul (8|M0)               acc2.0<1>:f   r7.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,$6.dst}
        mul (8|M0)               acc3.0<1>:f   r8.0<1;1,0>:f     r8.0<1;1,0>:f    {Compacted}
        mul (8|M0)               r16.0<1>:f    r11.0<1;1,0>:f    r11.0<1;1,0>:f   {Compacted,$0.src}
        mul (8|M0)               r17.0<1>:f    r12.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted,$14.src}
        mul (8|M0)               r42.0<1>:f    r9.0<1;1,0>:f     r9.0<1;1,0>:f    {Compacted}
        mul (8|M0)               r50.0<1>:f    r13.0<1;1,0>:f    r13.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r15.0<1>:f    acc2.0<1;0>:f     r18.0<1;0>:f      r18.0<1>:f       {$7.dst}
        mad (8|M0)               r43.0<1>:f    acc3.0<1;0>:f     r19.0<1;0>:f      r19.0<1>:f      
        mad (8|M0)               r2.0<1>:f     r16.0<1;0>:f      r22.0<1;0>:f      r22.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r6.0<1>:f     r17.0<1;0>:f      r23.0<1;0>:f      r23.0<1>:f       {Compacted,F@6}
        mul (8|M0)               r54.0<1>:f    r10.0<1;1,0>:f    r10.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r51.0<1>:f    r14.0<1;1,0>:f    r14.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r46.0<1>:f    r42.0<1;0>:f      r20.0<1;0>:f      r20.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r47.0<1>:f    r50.0<1;0>:f      r24.0<1;0>:f      r24.0<1>:f       {Compacted,F@7}
        add (8|M0)               r15.0<1>:f    r15.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted,F@6}
        add (8|M0)               r43.0<1>:f    r43.0<1;1,0>:f    r6.0<1;1,0>:f    {Compacted,F@6}
        mad (8|M0)               r48.0<1>:f    r54.0<1;0>:f      r21.0<1;0>:f      r21.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r49.0<1>:f    r51.0<1;0>:f      r25.0<1;0>:f      r25.0<1>:f       {Compacted,F@6}
        add (8|M0)               acc3.0<1>:f   r46.0<1;1,0>:f    r47.0<1;1,0>:f   {Compacted,F@5}
        add (8|M0)               acc2.0<1>:f   r15.0<1;1,0>:f    r43.0<1;1,0>:f   {Compacted,F@4}
        add (8|M0)               r48.0<1>:f    r48.0<1;1,0>:f    r49.0<1;1,0>:f   {Compacted,F@3}
        add (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   acc3.0<1;1,0>:f 
(W)     mov (8|M0)               r16.0<1>:f    0.0:f                               {Compacted}
        add (8|M0)               r16.0<1>:f    acc2.0<1;1,0>:f   r48.0<1;1,0>:f   {Compacted,F@3}
(W)     mov (4|M0)               r3.0<1>:ud    r16.4<1;1,0>:ud                  {F@1}
(W)     add (4|M0)               r17.0<1>:f    r16.0<1;1,0>:f    r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.0<1>:f     r17.0<0;1,0>:f    r17.2<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r2.1<1>:f     r17.1<0;1,0>:f    r17.3<0;1,0>:f  
(W)     add (1|M0)               r4.1<1>:f     r2.0<0;1,0>:f     r2.1<0;1,0>:f    {F@1}
(W)     mach (1|M0)              r2.0<1>:d     r58.6<0;1,0>:d    r3.4<0;1,0>:d    {F@1}
(W)     mul (1|M0)               r5.1<1>:f     r4.1<0;1,0>:f     0.0078125:f               {Compacted}
(W)     add (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     r63.2<0;1,0>:d   {Compacted,I@1}
(W)     add (1|M0)               r6.0<1>:f     r5.1<0;1,0>:f     1e-06:f               {F@1}
(W)     shl (1|M0)               r4.1<1>:d     r3.0<0;1,0>:d     11:w               {Compacted,I@1}
        sync.nop                             null                             {Compacted,F@1}
(W)     math.rsqt (1|M0)         r42.0<1>:f    r6.0<0;1,0>:f                    {$10}
        sync.nop                             null                             {Compacted,$10.dst}
        mul (8|M0)               acc0.0<1>:f   r42.0<0;1,0>:f    r26.0<1;1,0>:f   {Compacted,$8.dst}
        mul (8|M0)               acc1.0<1>:f   r42.0<0;1,0>:f    r27.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   r42.0<0;1,0>:f    r28.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc3.0<1>:f   r42.0<0;1,0>:f    r29.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r46.0<1>:f    r42.0<0;1,0>:f    r30.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r16.0<1>:f    r42.0<0;1,0>:f    r31.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r47.0<1>:f    r42.0<0;1,0>:f    r32.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r17.0<1>:f    r42.0<0;1,0>:f    r33.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r48.0<1>:f    r42.0<0;1,0>:f    r34.0<1;1,0>:f   {Compacted,$9.dst}
        mul (8|M0)               r6.0<1>:f     r42.0<0;1,0>:f    r35.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r49.0<1>:f    r42.0<0;1,0>:f    r36.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r50.0<1>:f    r42.0<0;1,0>:f    r37.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r51.0<1>:f    r42.0<0;1,0>:f    r38.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r52.0<1>:f    r42.0<0;1,0>:f    r39.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r53.0<1>:f    r42.0<0;1,0>:f    r40.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r54.0<1>:f    r42.0<0;1,0>:f    r41.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc0.0<1>:f   r7.0<1;1,0>:f     acc0.0<1;1,0>:f 
        mul (8|M0)               r26.0<1>:f    r8.0<1;1,0>:f     acc1.0<1;1,0>:f 
        mul (8|M0)               r27.0<1>:f    r9.0<1;1,0>:f     acc2.0<1;1,0>:f 
        mul (8|M0)               acc3.0<1>:f   r10.0<1;1,0>:f    acc3.0<1;1,0>:f 
        mul (8|M0)               r29.0<1>:f    r11.0<1;1,0>:f    r46.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r12.0<1;1,0>:f    r16.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   r13.0<1;1,0>:f    r47.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r32.0<1>:f    r14.0<1;1,0>:f    r17.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r33.0<1>:f    r18.0<1;1,0>:f    r48.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r56.0<1>:f    r19.0<1;1,0>:f    r6.0<1;1,0>:f    {Compacted}
        mul (8|M0)               r36.0<1>:f    r20.0<1;1,0>:f    r49.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r37.0<1>:f    r21.0<1;1,0>:f    r50.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r40.0<1>:f    r22.0<1;1,0>:f    r51.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r41.0<1>:f    r23.0<1;1,0>:f    r52.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r44.0<1>:f    r24.0<1;1,0>:f    r53.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r45.0<1>:f    r25.0<1;1,0>:f    r54.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r34.0<1>:f    r66.0<1;1,0>:f    r26.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r15.0<1>:f    r61.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mul (8|M0)               r10.0<1>:f    r73.0<1;1,0>:f    r27.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r2.0<1>:f     r78.0<1;1,0>:f    acc3.0<1;1,0>:f 
        mul (8|M0)               r14.0<1>:f    r81.0<1;1,0>:f    r29.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r7.0<1>:f     r89.0<1;1,0>:f    acc2.0<1;1,0>:f 
        mul (8|M0)               r35.0<1>:f    r97.0<1;1,0>:f    r32.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r6.0<1>:f     r86.0<1;1,0>:f    acc1.0<1;1,0>:f 
        mul (8|M0)               r11.0<1>:f    r60.0<1;1,0>:f    -acc0.0<1;1,0>:f
        mul (8|M0)               acc1.0<1>:f   r85.0<1;1,0>:f    -acc1.0<1;1,0>:f
        mul (8|M0)               r39.0<1>:f    r88.0<1;1,0>:f    -acc2.0<1;1,0>:f
        mul (8|M0)               acc2.0<1>:f   r65.0<1;1,0>:f    -r26.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r19.0<1>:f    r72.0<1;1,0>:f    -r27.0<1;1,0>:f  {Compacted}
        mul (8|M0)               acc3.0<1>:f   r77.0<1;1,0>:f    -acc3.0<1;1,0>:f
        mul (8|M0)               r23.0<1>:f    r80.0<1;1,0>:f    -r29.0<1;1,0>:f  {Compacted}
        mad (8|M0)               r9.0<1>:f     r34.0<1;0>:f      r56.0<1;0>:f      r65.0<1>:f       {Compacted}
        mad (8|M0)               r8.0<1>:f     r15.0<1;0>:f      r33.0<1;0>:f      r60.0<1>:f       {Compacted}
        mad (8|M0)               r12.0<1>:f    r10.0<1;0>:f      r36.0<1;0>:f      r72.0<1>:f       {Compacted}
        mad (8|M0)               r13.0<1>:f    r2.0<1;0>:f       r37.0<1;0>:f      r77.0<1>:f       {Compacted}
        mad (8|M0)               r16.0<1>:f    r14.0<1;0>:f      r40.0<1;0>:f      r80.0<1>:f       {Compacted}
        mad (8|M0)               r20.0<1>:f    r35.0<1;0>:f      r45.0<1;0>:f      r121.0<1>:f      {Compacted}
        mad (8|M0)               r17.0<1>:f    r6.0<1;0>:f       r41.0<1;0>:f      r85.0<1>:f       {Compacted}
        mul (8|M0)               acc0.0<1>:f   r121.0<1;1,0>:f   -r32.0<1;1,0>:f  {Compacted}
        mad (8|M0)               r15.0<1>:f    r7.0<1;0>:f       r44.0<1;0>:f      r88.0<1>:f       {Compacted}
(W)     shl (1|M0)               r5.1<1>:d     r63.1<0;1,0>:d    5:w               {Compacted}
(W)     add (1|M0)               r3.0<1>:d     r4.4<0;1,0>:d     r4.1<0;1,0>:d    {I@2}
        mad (8|M0)               r25.0<1>:f    acc1.0<1;0>:f     r41.0<1;0>:f      r86.0<1>:f      
        mad (8|M0)               r21.0<1>:f    acc2.0<1;0>:f     r56.0<1;0>:f      r66.0<1>:f      
        mad (8|M0)               r24.0<1>:f    acc3.0<1;0>:f     r37.0<1;0>:f      r78.0<1>:f      
        mov (8|M0)               r29.0<2>:hf   r9.0<1;1,0>:f                   
        add3 (8|M0)              acc2.0<1>:d   r4.4<0;0>:d       r4.1<0;0>:d       r126.0<1>:d      {A@2}
        mov (8|M0)               r28.0<2>:hf   r8.0<1;1,0>:f                   
        mad (8|M0)               r2.0<1>:f     r11.0<1;0>:f      r33.0<1;0>:f      r61.0<1>:f       {Compacted}
        mov (8|M0)               r30.0<2>:hf   r12.0<1;1,0>:f                  
        mad (8|M0)               r14.0<1>:f    r19.0<1;0>:f      r36.0<1;0>:f      r73.0<1>:f       {Compacted}
        mov (8|M0)               r31.0<2>:hf   r13.0<1;1,0>:f                  
        mad (8|M0)               r6.0<1>:f     r23.0<1;0>:f      r40.0<1;0>:f      r81.0<1>:f       {Compacted}
        mad (8|M0)               r7.0<1>:f     r39.0<1;0>:f      r44.0<1;0>:f      r89.0<1>:f       {Compacted}
        mad (8|M0)               r27.0<1>:f    acc0.0<1;0>:f     r45.0<1;0>:f      r97.0<1>:f      
        mov (8|M0)               r18.0<2>:hf   r17.0<1;1,0>:f                  
        mov (8|M0)               r22.0<2>:hf   r20.0<1;1,0>:f                  
        mov (8|M0)               r11.0<2>:hf   r16.0<1;1,0>:f                  
        mov (8|M0)               r19.0<2>:hf   r15.0<1;1,0>:f                  
        mov (8|M0)               r9.0<2>:hf    r24.0<1;1,0>:f                  
        mov (8|M0)               r32.0<2>:hf   r2.0<1;1,0>:f                   
        mov (8|M0)               r8.0<2>:hf    r14.0<1;1,0>:f                   {F@7}
        mov (8|M0)               r13.0<2>:hf   r25.0<1;1,0>:f                  
        add3 (8|M0)              r23.0<1>:d    r3.0<0;0>:d       r126.0<1;0>:d     r5.1<0>:d        {A@2}
        mov (8|M0)               r12.0<2>:hf   r6.0<1;1,0>:f                   
        mov (8|M0)               r26.0<2>:hf   r21.0<1;1,0>:f                  
        add3 (8|M0)              r17.0<1>:d    acc2.0<1;0>:d     r5.1<0;0>:d       12:w               {F@7}
        add3 (8|M0)              r20.0<1>:d    acc2.0<1;0>:d     r5.1<0;0>:d       16:w               {F@7}
        add3 (8|M0)              r16.0<1>:d    acc2.0<1;0>:d     r5.1<0;0>:d       8:w               {F@7}
        mov (8|M0)               r15.0<2>:hf   r27.0<1;1,0>:f                  
        mov (8|M0)               r9.1<2>:uw    r31.0<2;1,0>:uw                  {F@7}
        mov (8|M0)               r32.1<2>:uw   r28.0<2;1,0>:uw                  {F@6}
        mov (8|M0)               r2.0<2>:hf    r7.0<1;1,0>:f                   
        mov (8|M0)               r8.1<2>:uw    r30.0<2;1,0>:uw                  {F@6}
        add3 (8|M0)              r14.0<1>:d    acc2.0<1;0>:d     r5.1<0;0>:d       4:w              
        mov (8|M0)               r13.1<2>:uw   r18.0<2;1,0>:uw                  {F@5}
        mov (8|M0)               r12.1<2>:uw   r11.0<2;1,0>:uw                  {F@4}
        add3 (8|M0)              r6.0<1>:d     acc2.0<1;0>:d     r5.1<0;0>:d       20:w              
        mov (8|M0)               r26.1<2>:uw   r29.0<2;1,0>:uw                  {F@3}
        add3 (8|M0)              r21.0<1>:d    acc2.0<1;0>:d     r5.1<0;0>:d       28:w              
        mov (8|M0)               r15.1<2>:uw   r22.0<2;1,0>:uw                  {F@2}
        mov (8|M0)               r2.1<2>:uw    r19.0<2;1,0>:uw                  {F@1}
        add3 (8|M0)              r11.0<1>:d    acc2.0<1;0>:d     r5.1<0;0>:d       24:w              
        send.ugm (8|M0)          null     r23     r32:1   a0.0        0x22000504           {ExBSO,A@7,$11} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r14     r26:1   a0.0        0x22000504           {ExBSO,A@5,$12} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r16     r8:1    a0.0        0x22000504           {ExBSO,$13} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r17     r9:1    a0.0        0x22000504           {ExBSO,$14} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r20     r12:1   a0.0        0x22000504           {ExBSO,$15} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r6      r13:1   a0.0        0x22000504           {ExBSO,$0} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r11     r2:1    a0.0        0x22000504           {ExBSO,A@1,$1} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r21     r15:1   a0.0        0x22000504           {ExBSO,$2} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        shl (8|M0)               r24.0<1>:d    r62.0<1;1,0>:d    6:w               {Compacted}
(W)     add (1|M0)               r3.0<1>:d     r4.2<0;1,0>:d     r4.0<0;1,0>:d    {Compacted}
(W)     shr (1|M0)               r4.1<1>:ud    r3.4<0;1,0>:ud    1:w              
        add3 (8|M0)              r7.0<1>:d     r3.0<0;0>:d       r63.0<0;0>:d      r24.0<1>:d       {I@2}
(W)     mul (1|M0)               acc0.0<1>:ud  r58.6<0;1,0>:ud   r4.2<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r19.0<1>:ud   r58.6<0;1,0>:ud   r4.1<0;1,0>:ud   {AccWrEn}
(W)     shr (1|M0)               r8.0<1>:ud    r58.1<0;1,0>:ud   4:w               {$13.src}
(W)     mov (1|M0)               r18.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        shl (8|M0)               r9.0<1>:d     r62.0<1;1,0>:d    8:w               {Compacted,$14.src}
(W)     mov (1|M0)               r2.0<1>:d     15:w                               {$1.src}
        sync.nop                             null                             {Compacted,$0.src}
(W)     add (1|M0)               r6.0<1>:d     r18.0<0;1,0>:d    r8.0<0;1,0>:d    {Compacted,I@3}
        bfn.0xEA (8|M0)          r9.0<1>:ud    r9.0<1;0>:ud      r58.1<0;0>:ud     r2.0<0>:ud       {I@2} // s0|s1&s2
(W)     shl (1|M0)               r2.1<1>:d     r6.0<0;1,0>:d     12:w               {Compacted,I@2}
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        shl (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     1:w               {Compacted,I@3}
(W)     add (1|M0)               r10.0<1>:d    r4.5<0;1,0>:d     r2.1<0;1,0>:d    {I@3}
(W)     add3 (1|M0)              r10.1<1>:d    r4.2<0;0>:d       r4.0<0;0>:d       r63.0<0>:d      
        sync.nop                             null                             {Compacted,$15.src}
        add (8|M0)               r12.0<1>:d    r10.0<0;1,0>:d    r9.0<1;1,0>:d    {Compacted,I@2}
        add3 (8|M0)              r13.0<1>:d    r10.0<0;0>:d      r9.0<1;0>:d       32:w              
        add3 (8|M0)              r6.0<1>:d     r10.0<0;0>:d      r9.0<1;0>:d       64:w              
        add3 (8|M0)              r2.0<1>:d     r10.0<0;0>:d      r9.0<1;0>:d       96:w              
        add3 (8|M0)              r17.0<1>:d    r10.1<0;0>:d      r24.0<1;0>:d      16:w               {I@5}
        send.ugm (8|M0)          r27      r7      null:0  a0.2        0x22403500           {ExBSO,$3} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.2]
        mov (8|M0)               r5.0<1>:hf    r27.0<1;1,0>:f                   {$3.dst}
        mov (8|M0)               r3.0<1>:hf    r28.0<1;1,0>:f                  
        mov (8|M0)               r7.0<1>:hf    r29.0<1;1,0>:f                  
        mov (8|M0)               r11.0<1>:hf   r30.0<1;1,0>:f                  
        mov (8|M0)               r8.0<1>:ud    r5.0<1;1,0>:uw                   {F@4}
        sync.nop                             null                             {Compacted,$12.src}
        mov (8|M0)               r14.0<1>:ud   r3.0<1;1,0>:uw                   {F@3}
        sync.nop                             null                             {Compacted,$2.src}
        mov (8|M0)               r15.0<1>:ud   r7.0<1;1,0>:uw                   {F@2}
        mov (8|M0)               r16.0<1>:ud   r11.0<1;1,0>:uw                  {F@1}
        send.ugm (8|M0)          null     r12     r8:1    a0.0        0x22000B04           {ExBSO,A@4,$4} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r13     r14:1   a0.0        0x22000B04           {ExBSO,A@3,$5} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r6      r15:1   a0.0        0x22000B04           {ExBSO,A@2,$6} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r2      r16:1   a0.0        0x22000B04           {ExBSO,A@1,$7} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
        add3 (8|M0)              r5.0<1>:d     r10.0<0;0>:d      r9.0<1;0>:d       128:w              
        add3 (8|M0)              r8.0<1>:d     r10.0<0;0>:d      r9.0<1;0>:d       160:w               {$4.src}
        add3 (8|M0)              r12.0<1>:d    r10.0<0;0>:d      r9.0<1;0>:d       224:w              
        add3 (8|M0)              r2.0<1>:d     r10.0<0;0>:d      r9.0<1;0>:d       192:w               {$7.src}
        add3 (8|M0)              r14.0<1>:d    r10.1<0;0>:d      r24.0<1;0>:d      32:w               {$5.src}
        shl (8|M0)               r16.0<1>:d    r62.0<1;1,0>:d    9:w               {Compacted}
        send.ugm (8|M0)          r20      r17     null:0  a0.2        0x22403500           {ExBSO,$8} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.2]
        add3 (8|M0)              r17.0<1>:d    r10.1<0;0>:d      r24.0<1;0>:d      48:w               {$8.src}
        mov (8|M0)               r3.0<1>:hf    r20.0<1;1,0>:f                   {$8.dst}
        mov (8|M0)               r7.0<1>:hf    r21.0<1;1,0>:f                  
        mov (8|M0)               r25.0<1>:hf   r22.0<1;1,0>:f                  
        mov (8|M0)               r11.0<1>:hf   r23.0<1;1,0>:f                  
        mov (8|M0)               r26.0<1>:ud   r3.0<1;1,0>:uw                   {F@4}
        sync.nop                             null                             {Compacted,$6.src}
        mov (8|M0)               r6.0<1>:ud    r7.0<1;1,0>:uw                   {F@3}
        mov (8|M0)               r4.0<1>:ud    r25.0<1;1,0>:uw                  {F@2}
        mov (8|M0)               r13.0<1>:ud   r11.0<1;1,0>:uw                  {F@1}
        send.ugm (8|M0)          null     r5      r26:1   a0.0        0x22000B04           {ExBSO,A@4,$9} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r8      r6:1    a0.0        0x22000B04           {ExBSO,A@3,$10} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r2      r4:1    a0.0        0x22000B04           {ExBSO,A@2,$12} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r12     r13:1   a0.0        0x22000B04           {ExBSO,A@1,$13} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
(W)     and (1|M0)               r3.0<1>:d     r58.1<0;1,0>:d    15:w               {Compacted}
        shl (8|M0)               r5.0<1>:d     r76.0<1;1,0>:d    5:w               {Compacted,$9.src}
        shl (8|M0)               r6.0<1>:d     r79.0<1;1,0>:d    5:w               {Compacted,$10.src}
(W)     shl (1|M0)               r7.0<1>:d     r3.0<0;1,0>:d     1:w               {Compacted,I@3}
        or (8|M0)                acc0.0<1>:d   r5.0<1;1,0>:d     r7.0<0;1,0>:d    {I@1}
        or (8|M0)                acc2.0<1>:d   r16.0<1;1,0>:d    r7.0<0;1,0>:d   
        or (8|M0)                r6.0<1>:d     r6.0<1;1,0>:d     r7.0<0;1,0>:d    {Compacted}
        add (8|M0)               r5.0<1>:d     r10.0<0;1,0>:d    acc0.0<1;1,0>:d 
        add3 (8|M0)              r3.0<1>:d     r10.0<0;0>:d      acc2.0<1;0>:d     288:w              
        add (8|M0)               r6.0<1>:d     r10.0<0;1,0>:d    r6.0<1;1,0>:d    {Compacted,I@3}
        send.ugm (8|M0)          r20      r14     null:0  a0.2        0x22403500           {ExBSO,$14} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.2]
        add3 (8|M0)              r14.0<1>:d    r10.0<0;0>:d      acc2.0<1;0>:d     352:w               {$14.src}
        mov (8|M0)               r8.0<1>:hf    r20.0<1;1,0>:f                   {$14.dst}
        mov (8|M0)               r2.0<1>:hf    r21.0<1;1,0>:f                   {$12.src}
        mov (8|M0)               r4.0<1>:hf    r22.0<1;1,0>:f                  
        mov (8|M0)               r9.0<1>:hf    r23.0<1;1,0>:f                  
        mov (8|M0)               r11.0<1>:ud   r8.0<1;1,0>:uw                   {F@4}
        sync.nop                             null                             {Compacted,$13.src}
        mov (8|M0)               r12.0<1>:ud   r2.0<1;1,0>:uw                   {F@3}
        mov (8|M0)               r13.0<1>:ud   r4.0<1;1,0>:uw                   {F@2}
        mov (8|M0)               r15.0<1>:ud   r9.0<1;1,0>:uw                   {F@1}
        send.ugm (8|M0)          null     r5      r11:1   a0.0        0x22000B04           {ExBSO,A@4,$15} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r3      r12:1   a0.0        0x22000B04           {ExBSO,A@3,$0} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r6      r13:1   a0.0        0x22000B04           {ExBSO,A@2,$1} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r14     r15:1   a0.0        0x22000B04           {ExBSO,A@1,$2} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
        shl (8|M0)               r8.0<1>:d     r84.0<1;1,0>:d    5:w               {Compacted}
        shl (8|M0)               r5.0<1>:d     r87.0<1;1,0>:d    5:w               {Compacted,$15.src}
        or (8|M0)                acc0.0<1>:d   r8.0<1;1,0>:d     r7.0<0;1,0>:d    {I@2}
        or (8|M0)                r5.0<1>:d     r5.0<1;1,0>:d     r7.0<0;1,0>:d    {Compacted,I@2}
        add3 (8|M0)              r11.0<1>:d    r10.0<0;0>:d      acc2.0<1;0>:d     416:w              
        add3 (8|M0)              r14.0<1>:d    r10.0<0;0>:d      acc2.0<1;0>:d     480:w               {$2.src}
        add (8|M0)               r8.0<1>:d     r10.0<0;1,0>:d    acc0.0<1;1,0>:d 
        add (8|M0)               r5.0<1>:d     r10.0<0;1,0>:d    r5.0<1;1,0>:d    {Compacted,I@4}
(W)     mov (1|M0)               r15.0<1>:f    r19.0<0;1,0>:f                   {Compacted}
        send.ugm (8|M0)          r20      r17     null:0  a0.2        0x22403500           {ExBSO,$3} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.2]
        mov (8|M0)               r2.0<1>:hf    r20.0<1;1,0>:f                   {$3.dst}
        mov (8|M0)               r3.0<1>:hf    r21.0<1;1,0>:f                   {$0.src}
        mov (8|M0)               r4.0<1>:hf    r22.0<1;1,0>:f                  
        mov (8|M0)               r6.0<1>:hf    r23.0<1;1,0>:f                   {$1.src}
        mov (8|M0)               r9.0<1>:ud    r2.0<1;1,0>:uw                   {F@4}
        mov (8|M0)               r12.0<1>:ud   r3.0<1;1,0>:uw                   {F@3}
        mov (8|M0)               r13.0<1>:ud   r4.0<1;1,0>:uw                   {F@2}
        mov (8|M0)               r7.0<1>:ud    r6.0<1;1,0>:uw                   {F@1}
        send.ugm (8|M0)          null     r8      r9:1    a0.0        0x22000B04           {ExBSO,A@4,$4} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r11     r12:1   a0.0        0x22000B04           {ExBSO,A@3,$5} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r5      r13:1   a0.0        0x22000B04           {ExBSO,A@2,$6} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r14     r7:1    a0.0        0x22000B04           {ExBSO,A@1,$7} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L77456:
        join (8|M0)                          L77472                                
L77472:
(W)     mov (8|M0)               r127.0<1>:f   r58.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L77496:
(W)     mov (16|M0)              null<1>:ud    0x293588FE:ud                             
(W)     mov (16|M0)              null<1>:ud    0x6ED8556D:ud                             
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
