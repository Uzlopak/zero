L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r3.0<1>:ud    r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        mov (8|M0)               r57.8<1>:w    0x76543210:v                               {A@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r3.1<0;1,0>:ud    r1.8<0;1,0>:uw   {I@3}
        mov (8|M0)               r5.0<1>:d     r57.8<1;1,0>:w                   {I@2}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r1.6<0;1,0>:ud    r1.5<0;1,0>:ud  
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r1.4<0;1,0>:ud    r5.0<1;1,0>:ud   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r3.1<0;1,0>:ud    r1.4<0;1,0>:ud  
(f0.1)  goto (8|M0)                          L232                  L232                
L208:
        mov (8|M0)               r6.0<1>:f     -inf:f                               {Compacted}
        goto (8|M0)                          L232                  L944                
L232:
        join (8|M0)                          L944                                
L248:
        mov (8|M0)               r7.0<1>:d     r5.0<1;1,0>:d                   
        mov (8|M0)               r6.0<1>:f     -inf:f                               {Compacted}
L272:
(~f0.0) goto (8|M0)                          L752                  L752                
L288:
(W)     mov (1|M0)               f1.1<1>:uw    0x0:uw                             
(f1.1)  goto (8|M0)                          L704                  L704                
L320:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r4.1<1>:f     r1.5<0;1,0>:ud                   {A@1}
(W)     mov (1|M0)               r82.4<1>:f    0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r4.2<1>:f     r4.1<0;1,0>:f                    {@2,$1}
        mov (8|M0)               r8.0<1>:f     r7.0<1;1,0>:ud                   {Compacted,I@5}
        sync.allwr                           ($0,$1)                
(W)     mad (1|M0)               r2.5<1>:f     r4.2<0;0>:f       r82.4<0;0>:f      r4.2<0>:f        {F@2}
(W)     mov (1|M0)               r2.3<1>:ud    r4.1<0;1,0>:f                   
        mov (8|M0)               r10.0<1>:ud   r8.0<1;1,0>:f                    {F@2}
        mul (8|M0)               r9.0<1>:f     r8.0<1;1,0>:f     r2.5<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r2.4<1>:d     r1.5<0;1,0>:d     -r2.3<0;1,0>:d   {I@2}
        add (8|M0)               r10.0<1>:d    r7.0<1;1,0>:d     -r10.0<1;1,0>:d  {Compacted,I@2}
        mov (8|M0)               r11.0<1>:ud   r9.0<1;1,0>:f                    {F@1}
(W)     mov (1|M0)               r4.3<1>:f     r2.4<0;1,0>:ud                   {I@3}
        mov (8|M0)               r12.0<1>:f    r10.0<1;1,0>:ud                  {Compacted,I@2}
        mov (8|M0)               r18.0<1>:f    r11.0<1;1,0>:ud                  {Compacted,I@1}
        mad (8|M0)               acc0.0<1>:f   r8.0<1;0>:f       r18.0<1;0>:f      -r4.1<0>:f       {Compacted,F@1}
        mad (8|M0)               acc1.0<1>:f   r12.0<1;0>:f      r18.0<1;0>:f      -r4.3<0>:f       {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mul (8|M0)               r16.0<1>:f    r2.5<0;1,0>:f     acc0.0<1;1,0>:f 
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
        mov (8|M0)               r19.0<1>:ud   r16.0<1;1,0>:f                   {A@1}
        add (8|M0)               r19.0<1>:d    r19.0<1;1,0>:d    r11.0<1;1,0>:d   {Compacted,I@1}
(W)     mul (8|M0)               acc0.0<1>:d   r19.0<1;1,0>:d    r1.10<0;1,0>:uw  {Compacted,I@1}
        mach (8|M0)              r19.0<1>:d    r19.0<1;1,0>:d    r1.5<0;1,0>:d    {Compacted}
        add (8|M0)               r17.0<1>:d    r7.0<1;1,0>:d     -r19.0<1;1,0>:d  {Compacted,I@1}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r17.0<1;1,0>:ud   r1.5<0;1,0>:ud   {I@1}
(~f1.0) sel (8|M0)               r24.0<1>:d    r1.5<0;1,0>:d     0:w              
        add3 (8|M0)              r24.0<1>:d    r7.0<1;0>:d       -r19.0<1;0>:d     -r24.0<1>:d      {I@1}
        cmp (8|M0)    (lt)f1.1   r20.0<1>:ud   r24.0<1;1,0>:ud   r1.6<0;1,0>:ud   {I@1}
L704:
        join (8|M0)                          L752                                
L720:
        cmp (8|M0)    (ne)f1.1   null<1>:d     r20.0<1;1,0>:d    0:w               {I@2}
(~f1.1) goto (8|M0)                          L752                  L856                
L752:
        join (8|M0)                          L856                                
L768:
        add (8|M0)               acc0.0<1>:d   r7.0<1;1,0>:d     r4.0<0;1,0>:d   
        sync.nop                             null                             {Compacted,$0.dst}
(W)     mov (1|M0)               a0.0<1>:ud    r2.1<0;1,0>:d                    {A@1}
        shl (8|M0)               r21.0<1>:d    acc0.0<1;1,0>:d   2:w              
        add (8|M0)               r21.0<1>:d    r21.0<1;1,0>:d    r1.7<0;1,0>:d    {Compacted,I@1}
        send.ugm (8|M0)          r22      r21     null:0  a0.0        0x22100500           {ExBSO,A@1,$2} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sel (8|M0)    (ge)f0.0   r6.0<1>:f     r6.0<1;1,0>:f     r22.0<1;1,0>:f   {Compacted,$2.dst}
L856:
        join (8|M0)                          L944                                
L872:
        add (8|M0)               r23.0<1>:d    r7.0<1;1,0>:d     8:w               {Compacted}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r23.0<1;1,0>:ud   r1.4<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L944                  L944                
L912:
        mov (8|M0)               r7.0<1>:d     r23.0<1;1,0>:d                  
(W)     jmpi                                 L272                                
L944:
        join (8|M0)                          L960                                
L960:
(W)     mov (8|M0)               r25.0<1>:ud   0xFF800000:ud                             
        mov (8|M0)               r25.0<1>:ud   r6.0<1;1,0>:ud                   {F@1}
(W)     mov (1|M0)               r2.7<1>:f     0xB5BFBE8E:f                               {$0.dst}
(W)     mov (4|M0)               r85.0<1>:ud   r25.4<1;1,0>:ud                  {I@1}
(W)     mov (1|M0)               r4.4<1>:f     0xBF317200:f                              
(W)     sel (4|M0)    (ge)f0.0   r26.0<1>:f    r25.0<1;1,0>:f    r85.0<1;1,0>:f   {I@1}
(W)     mov (2|M0)               r86.0<1>:ud   r26.2<1;1,0>:ud                  {F@1}
(W)     sel (2|M0)    (ge)f0.0   r27.0<1>:f    r26.0<1;1,0>:f    r86.0<1;1,0>:f   {I@1}
(W)     sel (1|M0)    (ge)f0.0   r2.6<1>:f     r27.0<0;1,0>:f    r27.1<0;1,0>:f   {F@1}
(f0.1)  goto (8|M0)                          L1144                  L1144                
L1120:
        mov (8|M0)               r28.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L1144                  L2016                
L1144:
        join (8|M0)                          L2016                                
L1160:
        mov (8|M0)               r29.0<1>:d    r5.0<1;1,0>:d                   
        mov (8|M0)               r28.0<1>:f    0.0:f                               {Compacted}
L1184:
(~f0.0) goto (8|M0)                          L1656                  L1656                
L1200:
(W)     mov (1|M0)               f1.1<1>:uw    0x0:uw                             
(f1.1)  goto (8|M0)                          L1608                  L1608                
L1232:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r4.5<1>:f     r1.5<0;1,0>:ud                   {A@1}
(W)     mov (1|M0)               r82.5<1>:f    0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r32.0<1>:f    r4.5<0;1,0>:f                    {@2,$3}
        mov (8|M0)               r30.0<1>:f    r29.0<1;1,0>:ud                  {Compacted,I@5}
        sync.nop                             null                             {Compacted,$3.dst}
(W)     mad (1|M0)               r26.4<1>:f    r32.0<0;0>:f      r82.5<0;0>:f      r32.0<0>:f       {F@2}
(W)     mov (1|M0)               r4.6<1>:ud    r4.5<0;1,0>:f                   
        mov (8|M0)               r33.0<1>:ud   r30.0<1;1,0>:f                   {F@2}
        mul (8|M0)               r31.0<1>:f    r30.0<1;1,0>:f    r26.4<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r4.7<1>:d     r1.5<0;1,0>:d     -r4.6<0;1,0>:d   {I@2}
        add (8|M0)               r33.0<1>:d    r29.0<1;1,0>:d    -r33.0<1;1,0>:d  {Compacted,I@2}
        mov (8|M0)               r34.0<1>:ud   r31.0<1;1,0>:f                   {F@1}
(W)     mov (1|M0)               r32.1<1>:f    r4.7<0;1,0>:ud                   {I@3}
        mov (8|M0)               r35.0<1>:f    r33.0<1;1,0>:ud                  {Compacted,I@2}
        mov (8|M0)               r42.0<1>:f    r34.0<1;1,0>:ud                  {Compacted,I@1}
        mad (8|M0)               acc0.0<1>:f   r30.0<1;0>:f      r42.0<1;0>:f      -r4.5<0>:f       {Compacted,F@1}
        mad (8|M0)               acc1.0<1>:f   r35.0<1;0>:f      r42.0<1;0>:f      -r32.1<0>:f      {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mul (8|M0)               r39.0<1>:f    r26.4<0;1,0>:f    acc0.0<1;1,0>:f 
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
        mov (8|M0)               r43.0<1>:ud   r39.0<1;1,0>:f                   {A@1}
        add (8|M0)               r43.0<1>:d    r43.0<1;1,0>:d    r34.0<1;1,0>:d   {Compacted,I@1}
(W)     mul (8|M0)               acc0.0<1>:d   r43.0<1;1,0>:d    r1.10<0;1,0>:uw  {Compacted,I@1}
        mach (8|M0)              r43.0<1>:d    r43.0<1;1,0>:d    r1.5<0;1,0>:d    {Compacted}
        add (8|M0)               r40.0<1>:d    r29.0<1;1,0>:d    -r43.0<1;1,0>:d  {Compacted,I@1}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r40.0<1;1,0>:ud   r1.5<0;1,0>:ud   {I@1}
(~f1.0) sel (8|M0)               r48.0<1>:d    r1.5<0;1,0>:d     0:w              
        add3 (8|M0)              r48.0<1>:d    r29.0<1;0>:d      -r43.0<1;0>:d     -r48.0<1>:d      {I@1}
        cmp (8|M0)    (lt)f1.0   r41.0<1>:ud   r48.0<1;1,0>:ud   r1.6<0;1,0>:ud   {I@1}
L1608:
        join (8|M0)                          L1656                                
L1624:
        cmp (8|M0)    (ne)f1.1   null<1>:d     r41.0<1;1,0>:d    0:w               {I@2}
(~f1.1) goto (8|M0)                          L1656                  L1928                
L1656:
        join (8|M0)                          L1928                                
L1672:
        add (8|M0)               acc0.0<1>:d   r29.0<1;1,0>:d    r4.0<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r2.1<0;1,0>:d                    {A@1}
        shl (8|M0)               r44.0<1>:d    acc0.0<1;1,0>:d   2:w              
        add (8|M0)               r44.0<1>:d    r44.0<1;1,0>:d    r1.7<0;1,0>:d    {Compacted,I@1}
        send.ugm (8|M0)          r45      r44     null:0  a0.0        0x22100500           {ExBSO,A@1,$4} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               acc0.0<1>:f   r45.0<1;1,0>:f    -r2.6<0;1,0>:f   {Compacted,$4.dst}
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   1.442695e+00:f              
        cmp (8|M0)    (lt)f1.0   null<1>:f     acc0.0<1;1,0>:f   -105.0:f              
        rndz (8|M0)              r49.0<1>:f    acc1.0<1;1,0>:f                  {Compacted}
        cmp (8|M0)    (gt)f1.1   null<1>:f     acc0.0<1;1,0>:f   105.0:f              
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r49.0<1;0>:f      r4.4<0>:f        {Compacted,F@2}
        math.exp (8|M0)          r51.0<1>:f    r49.0<1;1,0>:f                   {$5}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r49.0<1;0>:f      r2.7<0>:f        {Compacted}
        mul (8|M0)               r50.0<1>:f    acc0.0<1;1,0>:f   1.442695e+00:f              
        math.exp (8|M0)          r52.0<1>:f    r50.0<1;1,0>:f                   {@1,$6}
        sync.nop                             null                             {Compacted,$6.dst}
        mul (8|M0)               r51.0<1>:f    r51.0<1;1,0>:f    r52.0<1;1,0>:f   {Compacted,$5.dst}
(f1.0)  mov (8|M0)               r51.0<1>:f    0.0:f                              
(f1.1)  mov (8|M0)               r51.0<1>:f    inf:f                              
        add (8|M0)               r28.0<1>:f    r28.0<1;1,0>:f    r51.0<1;1,0>:f   {Compacted,F@1}
L1928:
        join (8|M0)                          L2016                                
L1944:
        add (8|M0)               r53.0<1>:d    r29.0<1;1,0>:d    8:w               {Compacted}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r53.0<1;1,0>:ud   r1.4<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L2016                  L2016                
L1984:
        mov (8|M0)               r29.0<1>:d    r53.0<1;1,0>:d                  
(W)     jmpi                                 L1184                                
L2016:
        join (8|M0)                          L2032                                
L2032:
(W)     mov (8|M0)               r55.0<1>:ud   0x0:ud                             
        mov (8|M0)               r55.0<1>:ud   r28.0<1;1,0>:ud                  {F@1}
(W)     mov (4|M0)               r87.0<1>:ud   r55.4<1;1,0>:ud                  {I@1}
(W)     add (4|M0)               r56.0<1>:f    r55.0<1;1,0>:f    r87.0<1;1,0>:f   {I@1}
(W)     add (1|M0)               r26.6<1>:f    r56.0<0;1,0>:f    r56.2<0;1,0>:f   {F@1}
(W)     add (1|M0)               r26.7<1>:f    r56.1<0;1,0>:f    r56.3<0;1,0>:f  
(W)     add (1|M0)               r26.5<1>:f    r26.6<0;1,0>:f    r26.7<0;1,0>:f   {F@1}
(~f0.1) goto (8|M0)                          L3264                  L3264                
L2160:
(W)     add (1|M0)               r27.2<1>:d    r1.4<0;1,0>:d     15:w              
(W)     shr (1|M0)               r27.5<1>:ud   r3.1<0;1,0>:ud    3:w              
(W)     shr (1|M0)               r27.3<1>:ud   r27.2<0;1,0>:ud   4:w               {I@2}
(W)     shl (1|M0)               r27.7<1>:d    r3.1<0;1,0>:d     5:w              
(W)     mul (1|M0)               acc0.0<1>:d   r27.5<0;1,0>:d    r27.6<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r57.0<1>:d    r27.5<0;1,0>:d    r27.3<0;1,0>:d  
        sync.nop                             null                             {Compacted,F@1}
(W)     math.inv (1|M0)          r27.4<1>:f    r26.5<0;1,0>:f                   {$7}
        sync.nop                             null                             {Compacted,$7.dst}
(W)     and (1|M0)               r32.2<1>:d    r27.7<0;1,0>:d    224:w               {I@3}
(W)     shl (1|M0)               r27.6<1>:d    r57.0<0;1,0>:d    8:w               {Compacted,I@2}
(W)     add3 (1|M0)              r32.3<1>:d    r2.0<0;0>:d       r27.6<0;0>:d      r32.2<0>:d       {I@1}
L2328:
(~f0.0) goto (8|M0)                          L2824                  L2824                
L2344:
(W)     mov (1|M0)               f0.1<1>:uw    0x0:uw                             
(f0.1)  goto (8|M0)                          L2752                  L2752                
L2376:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r32.4<1>:f    r1.5<0;1,0>:ud                   {A@1}
(W)     mov (1|M0)               r82.6<1>:f    0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r32.7<1>:f    r32.4<0;1,0>:f                   {@2,$9}
        mov (8|M0)               r58.0<1>:f    r5.0<1;1,0>:ud                   {Compacted}
        sync.nop                             null                             {Compacted,$9.dst}
(W)     mad (1|M0)               r56.4<1>:f    r32.7<0;0>:f      r82.6<0;0>:f      r32.7<0>:f       {F@2}
(W)     mov (1|M0)               r32.5<1>:ud   r32.4<0;1,0>:f                  
        mov (8|M0)               r60.0<1>:ud   r58.0<1;1,0>:f                   {F@2}
        mul (8|M0)               r59.0<1>:f    r58.0<1;1,0>:f    r56.4<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r32.6<1>:d    r1.5<0;1,0>:d     -r32.5<0;1,0>:d  {I@2}
        add (8|M0)               r60.0<1>:d    r5.0<1;1,0>:d     -r60.0<1;1,0>:d  {Compacted,I@2}
        mov (8|M0)               r61.0<1>:ud   r59.0<1;1,0>:f                   {F@1}
(W)     mov (1|M0)               r56.5<1>:f    r32.6<0;1,0>:ud                  {I@3}
        mov (8|M0)               r62.0<1>:f    r60.0<1;1,0>:ud                  {Compacted,I@2}
        mov (8|M0)               r70.0<1>:f    r61.0<1;1,0>:ud                  {Compacted,I@1}
        mad (8|M0)               acc0.0<1>:f   r58.0<1;0>:f      r70.0<1;0>:f      -r32.4<0>:f      {Compacted,F@1}
        mad (8|M0)               acc1.0<1>:f   r62.0<1;0>:f      r70.0<1;0>:f      -r56.5<0>:f      {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mul (8|M0)               r66.0<1>:f    r56.4<0;1,0>:f    acc0.0<1;1,0>:f 
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
        mov (8|M0)               r74.0<1>:ud   r66.0<1;1,0>:f                   {A@1}
        add (8|M0)               r74.0<1>:d    r74.0<1;1,0>:d    r61.0<1;1,0>:d   {Compacted,I@1}
(W)     mul (8|M0)               acc0.0<1>:d   r74.0<1;1,0>:d    r1.10<0;1,0>:uw  {Compacted,I@1}
        mach (8|M0)              r74.0<1>:d    r74.0<1;1,0>:d    r1.5<0;1,0>:d    {Compacted}
        add (8|M0)               r67.0<1>:d    r5.0<1;1,0>:d     -r74.0<1;1,0>:d  {Compacted,I@1}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r67.0<1;1,0>:ud   r1.5<0;1,0>:ud   {I@1}
(~f1.1) sel (8|M0)               r68.0<1>:d    r1.5<0;1,0>:d     0:w              
        add3 (8|M0)              r68.0<1>:d    r5.0<1;0>:d       -r74.0<1;0>:d     -r68.0<1>:d      {I@1}
        cmp (8|M0)    (lt)f0.1   r69.0<1>:ud   r68.0<1;1,0>:ud   r1.6<0;1,0>:ud   {I@1}
L2752:
        join (8|M0)                          L2824                                
L2768:
        cmp (8|M0)    (ne)f1.0   null<1>:d     r69.0<1;1,0>:d    0:w               {I@2}
(f1.0)  goto (8|M0)                          L2824                  L2824                
L2800:
        mov (8|M0)               r71.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L2824                  L3096                
L2824:
        join (8|M0)                          L3096                                
L2840:
        add (8|M0)               acc0.0<1>:d   r5.0<1;1,0>:d     r4.0<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r2.1<0;1,0>:d                    {A@1}
        shl (8|M0)               r72.0<1>:d    acc0.0<1;1,0>:d   2:w              
        add (8|M0)               r72.0<1>:d    r72.0<1;1,0>:d    r1.7<0;1,0>:d    {Compacted,I@1}
        send.ugm (8|M0)          r73      r72     null:0  a0.0        0x22100500           {ExBSO,A@1,$10} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               acc0.0<1>:f   r73.0<1;1,0>:f    -r2.6<0;1,0>:f   {Compacted,$10.dst}
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   1.442695e+00:f              
        cmp (8|M0)    (lt)f0.1   null<1>:f     acc0.0<1;1,0>:f   -105.0:f              
        rndz (8|M0)              r80.0<1>:f    acc1.0<1;1,0>:f                  {Compacted}
        cmp (8|M0)    (gt)f1.1   null<1>:f     acc0.0<1;1,0>:f   105.0:f              
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r80.0<1;0>:f      r4.4<0>:f        {Compacted,F@2}
        math.exp (8|M0)          r79.0<1>:f    r80.0<1;1,0>:f                   {$11}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r80.0<1;0>:f      r2.7<0>:f        {Compacted}
        mul (8|M0)               r77.0<1>:f    acc0.0<1;1,0>:f   1.442695e+00:f              
        math.exp (8|M0)          r81.0<1>:f    r77.0<1;1,0>:f                   {@1,$12}
        sync.nop                             null                             {Compacted,$12.dst}
        mul (8|M0)               r79.0<1>:f    r79.0<1;1,0>:f    r81.0<1;1,0>:f   {Compacted,$11.dst}
(f0.1)  mov (8|M0)               r79.0<1>:f    0.0:f                              
(f1.1)  mov (8|M0)               r79.0<1>:f    inf:f                              
        mul (8|M0)               r71.0<1>:f    r79.0<1;1,0>:f    r27.4<0;1,0>:f   {Compacted,F@1}
L3096:
        join (8|M0)                          L3264                                
L3112:
        shl (8|M0)               r83.0<1>:d    r5.0<1;1,0>:d     4:w               {Compacted}
        shl (8|M0)               r88.0<1>:d    r5.0<1;1,0>:d     1:w               {Compacted,$8.src}
        add (8|M0)               r5.0<1>:d     r5.0<1;1,0>:d     8:w               {Compacted}
        mov (8|M0)               r82.0<1>:hf   r71.0<1;1,0>:f                   {F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
        and (8|M0)               acc0.0<1>:d   r83.0<1;1,0>:d    -256:w               {Compacted,I@4}
        and (8|M0)               r88.0<1>:d    r88.0<1;1,0>:d    30:w               {Compacted,I@4}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r5.0<1;1,0>:ud    r1.4<0;1,0>:ud   {I@4}
        mov (8|M0)               r84.0<1>:ud   r82.0<1;1,0>:uw                  {F@1}
        add3 (8|M0)              r88.0<1>:d    r32.3<0;0>:d      acc0.0<1;0>:d     r88.0<1>:d       {I@3}
        send.ugm (8|M0)          null     r88     r84:1   a0.0        0x22000B04           {ExBSO,A@1,$8} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
(f1.0)  goto.b (8|M0)                        L3264                  L2328                
L3264:
        join (8|M0)                          L3280                                
L3280:
(W)     mov (8|M0)               r127.0<1>:f   r3.0<1;1,0>:f                    {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L3304:
(W)     mov (16|M0)              null<1>:ud    0x8FED164:ud                             
(W)     mov (16|M0)              null<1>:ud    0xAD4852D2:ud                             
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
