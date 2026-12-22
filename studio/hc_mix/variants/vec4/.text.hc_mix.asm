// hc_mix as ocloc compiles a throwaway .cl with four values a lane (vload4), SIMD8: not hand-edited.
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
(W)     mov (8|M0)               r81.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     shl (1|M0)               r2.0<1>:d     r81.1<0;1,0>:d    7:w               {Compacted,A@1}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r5.2<0;1,0>:d     0:w               {$2.dst}
        add3 (8|M0)              r82.0<1>:d    r2.0<0;0>:d       r1.0<1;0>:uw      r4.0<0>:d        {I@2}
        shl (8|M0)               r83.0<1>:d    r82.0<1;1,0>:d    2:w               {Compacted,I@1}
(~f1.1) goto (8|M0)                          L400                  L400                
L368:
        mov (8|M0)               r84.0<1>:d    -1:w                              
        goto (8|M0)                          L400                  L736                
L400:
        join (8|M0)                          L736                                
L416:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r4.3<1>:f     r5.2<0;1,0>:ud                   {A@1}
(W)     mov (1|M0)               r10.0<1>:f    0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r8.0<1>:f     r4.3<0;1,0>:f                    {@2,$3}
        mov (8|M0)               r7.0<1>:f     r83.0<1;1,0>:ud                  {Compacted,I@6}
        sync.nop                             null                             {Compacted,$3.dst}
(W)     mad (1|M0)               r11.0<1>:f    r8.0<0;0>:f       r10.0<0;0>:f      r8.0<0>:f        {Compacted,F@2}
(W)     mov (1|M0)               r5.0<1>:ud    r4.3<0;1,0>:f                   
        mov (8|M0)               r13.0<1>:ud   r7.0<1;1,0>:f                    {F@2}
        mul (8|M0)               r12.0<1>:f    r7.0<1;1,0>:f     r11.0<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r6.0<1>:d     r5.2<0;1,0>:d     -r5.0<0;1,0>:d   {Compacted,I@2}
        add (8|M0)               r13.0<1>:d    r83.0<1;1,0>:d    -r13.0<1;1,0>:d  {Compacted,I@2}
        mov (8|M0)               r14.0<1>:ud   r12.0<1;1,0>:f                   {F@1}
(W)     mov (1|M0)               r16.0<1>:f    r6.0<0;1,0>:ud                   {Compacted,I@3}
        mov (8|M0)               r17.0<1>:f    r13.0<1;1,0>:ud                  {Compacted,I@2}
        mov (8|M0)               r22.0<1>:f    r14.0<1;1,0>:ud                  {Compacted,I@1}
        mad (8|M0)               acc0.0<1>:f   r7.0<1;0>:f       r22.0<1;0>:f      -r4.3<0>:f       {Compacted,F@1}
        mad (8|M0)               acc1.0<1>:f   r17.0<1;0>:f      r22.0<1;0>:f      -r16.0<0>:f      {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mul (8|M0)               r26.0<1>:f    r11.0<0;1,0>:f    acc0.0<1;1,0>:f 
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
        mov (8|M0)               r27.0<1>:ud   r26.0<1;1,0>:f                   {A@1}
        add (8|M0)               r28.0<1>:d    r27.0<1;1,0>:d    r14.0<1;1,0>:d   {Compacted,I@1}
(W)     mul (8|M0)               acc0.0<1>:d   r28.0<1;1,0>:d    r5.4<0;1,0>:uw   {Compacted,I@1}
        mach (8|M0)              r28.0<1>:d    r28.0<1;1,0>:d    r5.2<0;1,0>:d    {Compacted}
        add (8|M0)               r28.0<1>:d    r83.0<1;1,0>:d    -r28.0<1;1,0>:d  {Compacted,I@1}
        cmp (8|M0)    (ge)f0.1   r29.0<1>:ud   r28.0<1;1,0>:ud   r5.2<0;1,0>:ud   {I@1}
        add3 (8|M0)              r84.0<1>:d    r27.0<1;0>:d      r14.0<1;0>:d      -r29.0<1>:d      {I@1}
L736:
        join (8|M0)                          L752                                
L752:
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r5.3<0;1,0>:d     0:w              
(~f1.0) goto (8|M0)                          L848                  L848                
L784:
        mov (8|M0)               r85.0<1>:ud   0x0:ud                             
        mov (8|M0)               r86.0<1>:ud   0x0:ud                             
        mov (8|M0)               r87.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r88.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L848                  L2880                
L848:
        join (8|M0)                          L2880                                
L864:
(W)     mul (8|M0)               acc0.0<1>:d   r84.0<1;1,0>:d    r5.4<0;1,0>:uw   {Compacted,I@7}
        mach (8|M0)              r90.0<1>:d    r84.0<1;1,0>:d    r5.2<0;1,0>:d    {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r84.0<1;1,0>:d    r5.6<0;1,0>:uw   {Compacted}
        mach (8|M0)              r92.0<1>:d    r84.0<1;1,0>:d    r5.3<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               r89.0<1>:f    0xB5BFBE8E:f                              
(W)     mul (8|M0)               acc0.0<1>:d   r92.0<1;1,0>:d    r5.4<0;1,0>:uw   {Compacted,I@1}
(W)     mov (1|M0)               r91.0<1>:f    0xBF317200:f                              
(W)     mov (1|M0)               r89.1<1>:d    0:w                              
        mov (8|M0)               r88.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r87.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r86.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r85.0<1>:f    0.0:f                               {Compacted}
        add (8|M0)               r90.0<1>:d    r83.0<1;1,0>:d    -r90.0<1;1,0>:d  {Compacted}
        mach (8|M0)              r92.0<1>:d    r92.0<1;1,0>:d    r5.2<0;1,0>:d    {Compacted}
L1000:
(W)     mul (1|M0)               acc0.0<1>:d   r89.1<0;1,0>:d    r5.4<0;1,0>:uw   {I@3}
(W)     mach (1|M0)              r5.0<1>:d     r89.1<0;1,0>:d    r5.2<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        add3 (8|M0)              acc0.0<1>:d   r92.0<1;0>:d      r90.0<1;0>:d      r5.0<0>:d        {I@2}
(W)     mov (1|M0)               r60.0<1>:f    0x4F800000:f                               {Compacted}
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   2:w              
(W)     mov (1|M0)               r61.0<1>:hf   0x1:hf                             
        sync.nop                             null                             {Compacted,I@1}
        send.ugm (8|M0)          r8       r6      null:0  a0.0        0x22403500           {ExBSO,$4} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r89.1<1>:d    r89.1<0;1,0>:d    1:w               {Compacted}
        send.ugm (8|M0)          r12      r6      null:0  a0.0        0x22403500           {ExBSO,$5} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        mul (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     -1.442695e+00:f               {$4.dst}
        mul (8|M0)               acc1.0<1>:f   r9.0<1;1,0>:f     -1.442695e+00:f              
        mul (8|M0)               acc2.0<1>:f   r10.0<1;1,0>:f    -1.442695e+00:f              
        mul (8|M0)               acc3.0<1>:f   r11.0<1;1,0>:f    -1.442695e+00:f              
        rndz (8|M0)              r20.0<1>:f    acc0.0<1;1,0>:f                  {Compacted}
        rndz (8|M0)              r21.0<1>:f    acc1.0<1;1,0>:f                  {Compacted}
        rndz (8|M0)              r24.0<1>:f    acc2.0<1;1,0>:f                  {Compacted}
        rndz (8|M0)              r25.0<1>:f    acc3.0<1;1,0>:f                  {Compacted}
        mad (8|M0)               acc0.0<1>:f   -r8.0<1;0>:f      r20.0<1;0>:f      r91.0<0>:f       {Compacted,F@4}
        mad (8|M0)               acc1.0<1>:f   -r9.0<1;0>:f      r21.0<1;0>:f      r91.0<0>:f       {Compacted,F@4}
        mad (8|M0)               acc2.0<1>:f   -r10.0<1;0>:f     r24.0<1;0>:f      r91.0<0>:f       {Compacted,F@4}
        mad (8|M0)               acc3.0<1>:f   -r11.0<1;0>:f     r25.0<1;0>:f      r91.0<0>:f       {Compacted,F@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r20.0<1;0>:f      r89.0<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r21.0<1;0>:f      r89.0<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r24.0<1;0>:f      r89.0<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r25.0<1;0>:f      r89.0<0>:f       {Compacted}
        mul (8|M0)               r32.0<1>:f    acc0.0<1;1,0>:f   1.442695e+00:f              
        mul (8|M0)               r33.0<1>:f    acc1.0<1;1,0>:f   1.442695e+00:f              
        math.exp (8|M0)          r36.0<1>:f    r20.0<1;1,0>:f                   {$6}
        mul (8|M0)               r34.0<1>:f    acc2.0<1;1,0>:f   1.442695e+00:f              
        math.exp (8|M0)          r38.0<1>:f    r21.0<1;1,0>:f                   {$7}
        mul (8|M0)               r35.0<1>:f    acc3.0<1;1,0>:f   1.442695e+00:f              
        math.exp (8|M0)          r37.0<1>:f    r32.0<1;1,0>:f                   {@4,$8}
        cmp (8|M0)    (gt)f1.1   null<1>:f     r8.0<1;1,0>:f     105.0:f              
        math.exp (8|M0)          r39.0<1>:f    r33.0<1;1,0>:f                   {@4,$9}
        cmp (8|M0)    (gt)f1.0   null<1>:f     r9.0<1;1,0>:f     105.0:f              
        math.exp (8|M0)          r40.0<1>:f    r24.0<1;1,0>:f                   {$10}
        math.exp (8|M0)          r42.0<1>:f    r25.0<1;1,0>:f                   {$11}
        cmp (8|M0)    (gt)f0.0   null<1>:f     r10.0<1;1,0>:f    105.0:f              
        math.exp (8|M0)          r41.0<1>:f    r34.0<1;1,0>:f                   {@5,$12}
        cmp (8|M0)    (gt)f0.1   null<1>:f     r11.0<1;1,0>:f    105.0:f              
        math.exp (8|M0)          r43.0<1>:f    r35.0<1;1,0>:f                   {@5,$13}
        sync.nop                             null                             {Compacted,$8.dst}
        mul (8|M0)               acc0.0<1>:f   r36.0<1;1,0>:f    r37.0<1;1,0>:f   {Compacted,$6.dst}
        sync.nop                             null                             {Compacted,$9.dst}
        mul (8|M0)               acc1.0<1>:f   r38.0<1;1,0>:f    r39.0<1;1,0>:f   {Compacted,$7.dst}
        sync.nop                             null                             {Compacted,$12.dst}
        mul (8|M0)               acc2.0<1>:f   r40.0<1;1,0>:f    r41.0<1;1,0>:f   {Compacted,$10.dst}
        sync.nop                             null                             {Compacted,$13.dst}
        mul (8|M0)               acc3.0<1>:f   r42.0<1;1,0>:f    r43.0<1;1,0>:f   {Compacted,$11.dst}
        add (8|M0)               r48.0<1>:f    acc0.0<1;1,0>:f   1.0:f               {Compacted}
        add (8|M0)               r49.0<1>:f    acc1.0<1;1,0>:f   1.0:f               {Compacted}
(f1.1)  mov (8|M0)               r48.0<1>:f    1.0:f                              
(f1.0)  mov (8|M0)               r49.0<1>:f    1.0:f                              
        cmp (8|M0)    (lt)f1.1   null<1>:f     r8.0<1;1,0>:f     -105.0:f              
        cmp (8|M0)    (lt)f1.0   null<1>:f     r9.0<1;1,0>:f     -105.0:f              
        add (8|M0)               r50.0<1>:f    acc2.0<1;1,0>:f   1.0:f               {Compacted}
        add (8|M0)               r51.0<1>:f    acc3.0<1;1,0>:f   1.0:f               {Compacted}
(f0.0)  mov (8|M0)               r50.0<1>:f    1.0:f                              
(f0.1)  mov (8|M0)               r51.0<1>:f    1.0:f                              
        cmp (8|M0)    (lt)f0.0   null<1>:f     r10.0<1;1,0>:f    -105.0:f              
        cmp (8|M0)    (lt)f0.1   null<1>:f     r11.0<1;1,0>:f    -105.0:f              
(~f1.1) sel (8|M0)               r52.0<1>:f    r48.0<1;1,0>:f    inf:f               {F@7}
(~f1.0) sel (8|M0)               r53.0<1>:f    r49.0<1;1,0>:f    inf:f               {F@7}
(~f0.0) sel (8|M0)               r54.0<1>:f    r50.0<1;1,0>:f    inf:f               {F@6}
(~f0.1) sel (8|M0)               r55.0<1>:f    r51.0<1;1,0>:f    inf:f               {F@6}
        and (8|M0)    (eq)f1.0   r57.0<1>:d    r53.0<1;1,0>:d    2139095040:d               {F@3}
        and (8|M0)    (eq)f0.1   r56.0<1>:d    r52.0<1;1,0>:d    2139095040:d               {F@1}
        and (8|M0)    (eq)f0.0   r58.0<1>:d    r54.0<1;1,0>:d    2139095040:d              
        and (8|M0)    (eq)f1.1   r59.0<1>:d    r55.0<1;1,0>:d    2139095040:d              
(f1.0)  sel (8|M0)               r63.0<1>:f    r60.0<0;1,0>:f    1.0:f              
(f0.1)  sel (8|M0)               r62.0<1>:f    r60.0<0;1,0>:f    1.0:f              
        cmp (8|M0)    (eq)f1.0   null<1>:d     r56.0<1;1,0>:d    0:w               {A@2}
        and (8|M0)    (eq)f0.1   null<1>:d     r52.0<1;1,0>:d    8388607:d               {F@1}
(f0.0)  sel (8|M0)               r64.0<1>:f    r60.0<0;1,0>:f    1.0:f              
(f1.1)  sel (8|M0)               r65.0<1>:f    r60.0<0;1,0>:f    1.0:f              
        and (8|M0)    (eq)f0.0   null<1>:d     r53.0<1;1,0>:d    8388607:d               {F@2}
        cmp (8|M0)    (eq)f1.1   null<1>:d     r57.0<1;1,0>:d    0:w               {F@1}
(f1.0)  sel (8|M0)               r66.0<1>:uw   r61.0<0;1,0>:uw   0x0:uw             
(f0.1)  sel (8|M0)               r67.0<1>:uw   r61.0<0;1,0>:uw   0x0:uw             
        and (8|M0)    (eq)f1.0   null<1>:d     r54.0<1;1,0>:d    8388607:d              
        cmp (8|M0)    (eq)f0.1   null<1>:d     r58.0<1;1,0>:d    0:w               {I@7}
(f0.0)  sel (8|M0)               r69.0<1>:uw   r61.0<0;1,0>:uw   0x0:uw             
(f1.1)  sel (8|M0)               r68.0<1>:uw   r61.0<0;1,0>:uw   0x0:uw             
        cmp (8|M0)    (eq)f0.0   null<1>:d     r59.0<1;1,0>:d    0:w               {Compacted,I@7}
        and (8|M0)    (eq)f1.1   null<1>:d     r55.0<1;1,0>:d    8388607:d              
(f1.0)  sel (8|M0)               r71.0<1>:uw   r61.0<0;1,0>:uw   0x0:uw             
(f0.1)  sel (8|M0)               r70.0<1>:uw   r61.0<0;1,0>:uw   0x0:uw             
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r57.0<1;1,0>:ud   0x64000000:ud             
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r56.0<1;1,0>:ud   0x64000000:ud             
(f0.0)  sel (8|M0)               r72.0<1>:uw   r61.0<0;1,0>:uw   0x0:uw             
(f1.1)  sel (8|M0)               r73.0<1>:uw   r61.0<0;1,0>:uw   0x0:uw             
        cmp (8|M0)    (ge)f0.0   null<1>:ud    r58.0<1;1,0>:ud   0x64000000:ud             
        cmp (8|M0)    (ge)f1.1   null<1>:ud    r59.0<1;1,0>:ud   0x64000000:ud             
(f1.0)  mov (8|M0)               r63.0<1>:f    0x2F800000:f                              
(f0.1)  mov (8|M0)               r62.0<1>:f    0x2F800000:f                              
        or (8|M0)     (ne)f1.0   null<1>:uw    r66.0<1;1,0>:uw   r67.0<1;1,0>:uw  {F@2}
(f0.0)  mov (8|M0)               r64.0<1>:f    0x2F800000:f                              
        or (8|M0)     (ne)f0.1   null<1>:uw    r70.0<1;1,0>:uw   r71.0<1;1,0>:uw  {A@2}
(f1.1)  mov (8|M0)               r65.0<1>:f    0x2F800000:f                              
        mul (8|M0)               r74.0<1>:f    r52.0<1;1,0>:f    r62.0<1;1,0>:f   {Compacted}
        or (8|M0)     (ne)f0.0   null<1>:uw    r72.0<1;1,0>:uw   r73.0<1;1,0>:uw  {A@3}
        or (8|M0)     (ne)f1.1   null<1>:uw    r68.0<1;1,0>:uw   r69.0<1;1,0>:uw  {F@2}
        mul (8|M0)               r75.0<1>:f    r53.0<1;1,0>:f    r63.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r76.0<1>:f    r54.0<1;1,0>:f    r64.0<1;1,0>:f   {Compacted}
(W)     not (1|M0)               f1.0<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
        sync.nop                             null                             {Compacted,F@3}
        math.inv (8|M0)          r74.0<1>:f    r74.0<1;1,0>:f                   {$14}
        mul (8|M0)               r77.0<1>:f    r55.0<1;1,0>:f    r65.0<1;1,0>:f   {Compacted}
(W)     not (1|M0)               f0.1<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
        math.inv (8|M0)          r75.0<1>:f    r75.0<1;1,0>:f                   {@3,$15}
(W)     not (1|M0)               f0.0<1>:uw    f0.0<0;1,0>:uw                   {Compacted}
        sync.nop                             null                             {Compacted,F@2}
        math.inv (8|M0)          r76.0<1>:f    r76.0<1;1,0>:f                   {$0}
(W)     not (1|M0)               f1.1<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
        sync.nop                             null                             {Compacted,$5.dst}
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:f     r12.0<1;1,0>:f    r52.0<1;1,0>:f   {I@4}
        mul (8|M0)               acc0.0<1>:f   r74.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted,$14.dst}
        sync.nop                             null                             {Compacted,F@3}
        math.inv (8|M0)          r77.0<1>:f    r77.0<1;1,0>:f                   {$2}
(f0.1)  cmp (8|M0)    (eq)f0.1   null<1>:f     r14.0<1;1,0>:f    r54.0<1;1,0>:f   {I@3}
        mul (8|M0)               acc1.0<1>:f   r75.0<1;1,0>:f    r13.0<1;1,0>:f   {Compacted,$15.dst}
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:f     r15.0<1;1,0>:f    r55.0<1;1,0>:f   {I@2}
        mul (8|M0)               acc2.0<1>:f   r76.0<1;1,0>:f    r14.0<1;1,0>:f   {Compacted,$0.dst}
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     r13.0<1;1,0>:f    r53.0<1;1,0>:f   {I@1}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r62.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc3.0<1>:f   r77.0<1;1,0>:f    r15.0<1;1,0>:f   {Compacted,$2.dst}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r63.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r64.0<1;1,0>:f   {Compacted}
(~f1.0) sel (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f              
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r89.1<0;1,0>:ud   r5.3<0;1,0>:ud   {F@1}
        mul (8|M0)               r77.0<1>:f    acc3.0<1;1,0>:f   r65.0<1;1,0>:f   {Compacted}
(~f1.1) sel (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   1.0:f              
(~f0.1) sel (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   1.0:f              
(f0.0)  mov (8|M0)               r77.0<1>:f    1.0:f                              
        add (8|M0)               r85.0<1>:f    r85.0<1;1,0>:f    acc0.0<1;1,0>:f 
        add (8|M0)               r86.0<1>:f    r86.0<1;1,0>:f    acc1.0<1;1,0>:f 
        add (8|M0)               r87.0<1>:f    r87.0<1;1,0>:f    acc2.0<1;1,0>:f 
        add (8|M0)               r88.0<1>:f    r88.0<1;1,0>:f    r77.0<1;1,0>:f   {Compacted,F@4}
(f1.0)  goto.b (8|M0)                        L2880                  L1000                
L2880:
        join (8|M0)                          L2896                                
L2896:
(W)     mov (1|M0)               r2.0<1>:f     r5.3<0;1,0>:ud                   {Compacted}
(W)     mov (1|M0)               r4.3<1>:ud    0x4F800000:ud                             
(W)     and (1|M0)               r10.0<1>:d    r2.0<0;1,0>:d     8388607:d               {F@1}
(W)     and (1|M0)    (eq)f0.0   r3.0<1>:d     r2.0<0;1,0>:d     2139095040:d               {$1.dst}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r10.0<0;1,0>:d    0:w               {I@2}
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        shl (8|M0)               r33.0<1>:d    r82.0<1;1,0>:d    4:w               {Compacted}
(W&f0.0) sel (1|M0)              r5.0<1>:f     r4.3<0;1,0>:f     1.0:f              
(W)     cmp (1|M0)    (ge)f0.1   null<1>:ud    r3.0<0;1,0>:ud    0x64000000:ud              {I@4}
(W&~f1.1) cmp (8|M0)  (eq)f1.1   null<1>:d     r3.0<0;1,0>:d     0:w              
(W)     and (1|M0)    (eq)f0.0   r15.0<1>:d    r2.0<0;1,0>:d     2139095040:d               {F@1}
(W)     mov (8|M0)               r127.0<1>:ud  r81.0<1;1,0>:ud                 
(W&~f0.1) sel (1|M0)             r6.0<1>:f     r5.0<0;1,0>:f     0x2F800000:f              
(W)     not (1|M0)               f1.0<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r10.0<0;1,0>:d    0:w               {F@1}
(W)     cmp (1|M0)    (ge)f1.1   null<1>:ud    r15.0<0;1,0>:ud   0x64000000:ud              {I@4}
(W)     mul (1|M0)               r7.0<1>:f     r2.0<0;1,0>:f     r6.0<0;1,0>:f    {Compacted}
(W&f0.0) sel (1|M0)              r16.0<1>:f    r4.3<0;1,0>:f     1.0:f              
(W)     math.inv (1|M0)          r8.0<1>:f     r7.0<0;1,0>:f                    {@2,$3}
(W&~f0.1) cmp (8|M0)  (eq)f0.1   null<1>:d     r15.0<0;1,0>:d    0:w              
(W&~f1.1) sel (1|M0)             r17.0<1>:f    r16.0<0;1,0>:f    0x2F800000:f               {F@1}
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:f     r85.0<1;1,0>:f    r2.0<0;1,0>:f    {I@4}
(W)     mul (1|M0)               r18.0<1>:f    r2.0<0;1,0>:f     r17.0<0;1,0>:f   {Compacted,F@2}
        mul (8|M0)               acc0.0<1>:f   r8.0<0;1,0>:f     r85.0<1;1,0>:f   {Compacted,$3.dst}
(W)     not (1|M0)               f0.0<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
(W)     math.inv (1|M0)          r19.0<1>:f    r18.0<0;1,0>:f                   {@2,$4}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r6.0<0;1,0>:f    {Compacted}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r10.0<0;1,0>:d    0:w              
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:f     r86.0<1;1,0>:f    r2.0<0;1,0>:f    {I@2}
        mul (8|M0)               acc1.0<1>:f   r19.0<0;1,0>:f    r86.0<1;1,0>:f   {Compacted,$4.dst}
(~f1.0) sel (8|M0)               r11.0<1>:f    acc0.0<1;1,0>:f   1.0:f              
(W)     and (1|M0)    (eq)f1.0   r21.0<1>:d    r2.0<0;1,0>:d     2139095040:d               {F@1}
        mul (8|M0)               acc0.0<1>:f   acc1.0<1;1,0>:f   r17.0<0;1,0>:f   {Compacted}
(~f0.0) sel (8|M0)               r12.0<1>:f    acc0.0<1;1,0>:f   1.0:f              
(W)     cmp (1|M0)    (ge)f0.1   null<1>:ud    r21.0<0;1,0>:ud   0x64000000:ud              {I@1}
(W&~f1.1) cmp (8|M0)  (eq)f1.1   null<1>:d     r21.0<0;1,0>:d    0:w              
(W)     and (1|M0)    (eq)f0.0   r27.0<1>:d    r2.0<0;1,0>:d     2139095040:d               {F@1}
(W&f1.0) sel (1|M0)              r22.0<1>:f    r4.3<0;1,0>:f     1.0:f              
(W&~f0.1) sel (1|M0)             r23.0<1>:f    r22.0<0;1,0>:f    0x2F800000:f               {F@1}
(W)     not (1|M0)               f1.0<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r10.0<0;1,0>:d    0:w               {F@1}
(W)     cmp (1|M0)    (ge)f1.1   null<1>:ud    r27.0<0;1,0>:ud   0x64000000:ud              {I@3}
(W&f0.0) sel (1|M0)              r28.0<1>:f    r4.3<0;1,0>:f     1.0:f              
(W)     mul (1|M0)               r24.0<1>:f    r2.0<0;1,0>:f     r23.0<0;1,0>:f   {Compacted}
(W&~f0.1) cmp (8|M0)  (eq)f0.1   null<1>:d     r27.0<0;1,0>:d    0:w              
(W&~f1.1) sel (1|M0)             r29.0<1>:f    r28.0<0;1,0>:f    0x2F800000:f               {F@2}
(W)     math.inv (1|M0)          r25.0<1>:f    r24.0<0;1,0>:f                   {@2,$5}
(W)     mul (1|M0)               r30.0<1>:f    r2.0<0;1,0>:f     r29.0<0;1,0>:f   {Compacted,F@1}
(W)     not (1|M0)               f0.0<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
        sync.nop                             null                             {Compacted,F@1}
(W)     math.inv (1|M0)          r31.0<1>:f    r30.0<0;1,0>:f                   {$6}
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:f     r87.0<1;1,0>:f    r2.0<0;1,0>:f    {I@5}
        mul (8|M0)               acc0.0<1>:f   r25.0<0;1,0>:f    r87.0<1;1,0>:f   {Compacted,$5.dst}
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:f     r88.0<1;1,0>:f    r2.0<0;1,0>:f    {I@1}
        mul (8|M0)               acc1.0<1>:f   r31.0<0;1,0>:f    r88.0<1;1,0>:f   {Compacted,$6.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r23.0<0;1,0>:f   {Compacted}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r29.0<0;1,0>:f   {Compacted}
(~f1.0) sel (8|M0)               r13.0<1>:f    acc0.0<1;1,0>:f   1.0:f              
(~f0.0) sel (8|M0)               r14.0<1>:f    acc1.0<1;1,0>:f   1.0:f              
        send.ugm (8|M0)          null     r33     r11:4   a0.0        0x22003504           {ExBSO,A@1,$7} // wr:1+4, rd:0; store.ugm.d32x4.a32.bss[a0.0]
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT} // wr:1+0, rd:0; end of thread
L3720:
(W)     mov (16|M0)              null<1>:ud    0x1D81EDF5:ud                             
(W)     mov (16|M0)              null<1>:ud    0xCB0DAFF1:ud                             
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
