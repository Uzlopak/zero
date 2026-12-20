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
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r5.2<0;1,0>:uw   {Compacted,A@1}
        sync.nop                             null                             {Compacted,$1.dst}
(W)     shl (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     7:w               {Compacted,I@3}
(W)     mach (1|M0)              r6.0<1>:d     r5.0<0;1,0>:d     r5.1<0;1,0>:d    {Compacted}
        add3 (8|M0)              r8.0<1>:d     r3.0<0;0>:d       r1.0<1;0>:uw      r4.0<0>:d        {I@2}
(W)     mul (1|M0)               r3.1<1>:d     r6.0<0;1,0>:d     4608:w               {I@2}
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r8.0<1;1,0>:ud    r3.1<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L2056                  L2056                
L400:
(W)     mul (8|M0)               acc0.0<1>:ud  r8.0<1;1,0>:ud    0x8E39:uw             
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r5.0<0;1,0>:d     0:w              
        mach (8|M0)              r7.0<1>:ud    r8.0<1;1,0>:ud    0x38E38E39:ud              {AccWrEn}
        shr (8|M0)               r14.0<1>:ud   r7.0<1;1,0>:ud    8:w               {I@1}
        shr (8|M0)               r11.0<1>:ud   r7.0<1;1,0>:ud    9:w              
        mad (8|M0)               r10.0<1>:d    r8.0<1;0>:d       r14.0<1;0>:d      -1152:w               {I@2}
(f0.0)  goto (8|M0)                          L936                  L936                
L512:
        shr (8|M0)               r9.0<1>:ud    r7.0<1;1,0>:ud    10:w              
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r4.3<1>:f     r5.0<0;1,0>:ud                   {Compacted,A@1}
(W)     mov (1|M0)               r6.7<1>:f     0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r4.4<1>:f     r4.3<0;1,0>:f                    {@2,$3}
        mov (8|M0)               r12.0<1>:f    r9.0<1;1,0>:ud                   {Compacted,I@2}
        sync.nop                             null                             {Compacted,$3.dst}
(W)     mad (1|M0)               r3.4<1>:f     r4.4<0;0>:f       r6.7<0;0>:f       r4.4<0>:f        {F@2}
(W)     mov (1|M0)               r3.2<1>:ud    r4.3<0;1,0>:f                   
        mov (8|M0)               r15.0<1>:ud   r12.0<1;1,0>:f                   {F@2}
        mul (8|M0)               r13.0<1>:f    r12.0<1;1,0>:f    r3.4<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r3.3<1>:d     r5.0<0;1,0>:d     -r3.2<0;1,0>:d   {I@2}
        add (8|M0)               r15.0<1>:d    r9.0<1;1,0>:d     -r15.0<1;1,0>:d  {Compacted,I@2}
        mov (8|M0)               r18.0<1>:ud   r13.0<1;1,0>:f                   {F@1}
(W)     mov (1|M0)               r4.5<1>:f     r3.3<0;1,0>:ud                   {I@3}
        mov (8|M0)               r16.0<1>:f    r15.0<1;1,0>:ud                  {Compacted,I@2}
        mov (8|M0)               r22.0<1>:f    r18.0<1;1,0>:ud                  {Compacted,I@1}
        mad (8|M0)               acc0.0<1>:f   r12.0<1;0>:f      r22.0<1;0>:f      -r4.3<0>:f       {Compacted,F@1}
        mad (8|M0)               acc1.0<1>:f   r16.0<1;0>:f      r22.0<1;0>:f      -r4.5<0>:f       {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mul (8|M0)               r21.0<1>:f    r3.4<0;1,0>:f     acc0.0<1;1,0>:f 
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
        mov (8|M0)               r23.0<1>:ud   r21.0<1;1,0>:f                   {A@1}
        add (8|M0)               r26.0<1>:d    r23.0<1;1,0>:d    r18.0<1;1,0>:d   {Compacted,I@1}
(W)     mul (8|M0)               acc0.0<1>:d   r26.0<1;1,0>:d    r5.0<0;1,0>:uw   {Compacted,I@1}
        mach (8|M0)              r26.0<1>:d    r26.0<1;1,0>:d    r5.0<0;1,0>:d    {Compacted}
        add (8|M0)               r24.0<1>:d    r9.0<1;1,0>:d     -r26.0<1;1,0>:d  {Compacted,I@1}
        cmp (8|M0)    (ge)f0.1   r28.0<1>:ud   r24.0<1;1,0>:ud   r5.0<0;1,0>:ud   {I@1}
        add3 (8|M0)              acc0.0<1>:d   r23.0<1;0>:d      r18.0<1;0>:d      -r28.0<1>:d      {I@1}
        and (8|M0)               r28.0<1>:d    r5.0<0;1,0>:d     r28.0<1;1,0>:d   {Compacted}
        shl (8|M0)               r29.0<1>:d    acc0.0<1;1,0>:d   1:w              
        add3 (8|M0)              acc0.0<1>:d   r9.0<1;0>:d       -r26.0<1;0>:d     -r28.0<1>:d      {I@2}
        shl (8|M0)               r27.0<1>:d    acc0.0<1;1,0>:d   1:w              
        goto (8|M0)                          L936                  L984                
L936:
        join (8|M0)                          L984                                
L952:
        mov (8|M0)               r27.0<1>:d    -2:w                              
        mov (8|M0)               r29.0<1>:d    -2:w                              
L984:
        join (8|M0)                          L2056                                
L1000:
(W)     and (1|M0)    (eq)f0.0   r6.1<1>:d     r5.3<0;1,0>:d     2139095040:d              
(W)     and (1|M0)    (eq)f1.1   r3.5<1>:d     r5.2<0;1,0>:d     2139095040:d              
(W)     mov (1|M0)               r69.0<1>:f    0x4F800000:f                               {Compacted}
(W)     and (1|M0)               r6.6<1>:d     r5.3<0;1,0>:d     8388607:d              
(W)     cmp (1|M0)    (ge)f1.0   null<1>:ud    r6.1<0;1,0>:ud    0x64000000:ud              {I@3}
(W)     and (1|M0)               r5.7<1>:d     r5.2<0;1,0>:d     8388607:d              
(W&f0.0) sel (1|M0)              r6.2<1>:f     r69.0<0;1,0>:f    1.0:f               {F@1}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r6.6<0;1,0>:d     0:w               {A@1}
(W)     cmp (1|M0)    (ge)f0.1   null<1>:ud    r3.5<0;1,0>:ud    0x64000000:ud             
(W&~f1.0) sel (1|M0)             r6.3<1>:f     r6.2<0;1,0>:f     0x2F800000:f              
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r5.7<0;1,0>:d     0:w               {A@1}
(W&f1.1) sel (1|M0)              r3.6<1>:f     r69.0<0;1,0>:f    1.0:f              
(W&~f0.0) cmp (8|M0)  (eq)f0.0   null<1>:d     r6.1<0;1,0>:d     0:w              
(W)     mov (1|M0)               r4.6<1>:d     1:w                              
(W)     mul (1|M0)               r6.4<1>:f     r5.3<0;1,0>:f     r6.3<0;1,0>:f   
(W&~f0.1) sel (1|M0)             r3.7<1>:f     r3.6<0;1,0>:f     0x2F800000:f               {F@2}
(W&~f1.0) cmp (8|M0)  (eq)f1.0   null<1>:d     r3.5<0;1,0>:d     0:w              
        bfn.0xEA (8|M0)          r31.0<1>:ud   r29.0<1;0>:ud     r11.0<1;0>:ud     r4.6<0>:ud       {I@2} // s0|s1&s2
        sync.nop                             null                             {Compacted,F@2}
(W)     math.inv (1|M0)          r6.5<1>:f     r6.4<0;1,0>:f                    {$4}
(W)     not (1|M0)               f1.1<1>:uw    f0.0<0;1,0>:uw                   {Compacted}
(W)     mul (1|M0)               r4.7<1>:f     r5.2<0;1,0>:f     r3.7<0;1,0>:f    {F@1}
        bfn.0xEA (8|M0)          r30.0<1>:ud   r27.0<1;0>:ud     r14.0<1;0>:ud     r4.6<0>:ud       // s0|s1&s2
        mov (8|M0)               r35.0<1>:f    r31.0<1;1,0>:ud                  {Compacted,I@3}
(W)     not (1|M0)               f1.0<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
        sync.nop                             null                             {Compacted,F@2}
(W)     math.inv (1|M0)          r5.6<1>:f     r4.7<0;1,0>:f                    {$5}
        mov (8|M0)               r32.0<1>:f    r30.0<1;1,0>:ud                  {Compacted,I@2}
        sync.nop                             null                             {Compacted,$4.dst}
        mul (8|M0)               acc0.0<1>:f   r6.5<0;1,0>:f     r35.0<1;1,0>:f   {Compacted,F@2}
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     r35.0<1;1,0>:f    r5.3<0;1,0>:f    {$5.dst}
        mul (8|M0)               acc1.0<1>:f   r5.6<0;1,0>:f     r32.0<1;1,0>:f   {Compacted,F@3}
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:f     r32.0<1;1,0>:f    r5.2<0;1,0>:f    {I@1}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r6.3<0;1,0>:f    {Compacted}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r3.7<0;1,0>:f    {Compacted}
(~f1.1) sel (8|M0)               r37.0<1>:f    acc0.0<1;1,0>:f   1.0:f              
(~f1.0) sel (8|M0)               r34.0<1>:f    acc1.0<1;1,0>:f   1.0:f              
        mov (8|M0)               r42.0<1>:ud   r37.0<1;1,0>:f                   {F@2}
        mov (8|M0)               r38.0<1>:ud   r34.0<1;1,0>:f                   {F@1}
        sel (8|M0)    (lt)f0.0   r44.0<1>:ud   r42.0<1;1,0>:ud   0x2F:uw              {I@2}
        sel (8|M0)    (lt)f0.0   r40.0<1>:ud   r38.0<1;1,0>:ud   0x2F:uw              {I@2}
        sel (8|M0)    (lt)f0.0   r39.0<1>:ud   r38.0<1;1,0>:ud   0x2E:uw             
        mov (8|M0)               r47.0<1>:f    r44.0<1;1,0>:ud                  {Compacted,I@3}
        mul (8|M0)               acc0.0<1>:d   r44.0<1;1,0>:d    48:w               {Compacted}
        sel (8|M0)    (lt)f0.0   r43.0<1>:ud   r42.0<1;1,0>:ud   0x2E:uw             
        add (8|M0)               r48.0<1>:d    acc0.0<1;1,0>:d   r40.0<1;1,0>:d   {I@4}
        add3 (8|M0)              r44.0<1>:d    acc0.0<1;0>:d     r39.0<1;0>:d      1:w               {A@1}
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        mul (8|M0)               acc0.0<1>:d   r43.0<1;1,0>:d    48:w               {Compacted,I@4}
        mad (8|M0)               acc2.0<1>:d   r10.0<1;0>:d      r44.0<1;0>:d      1152:w               {I@3}
        add (8|M0)               r41.0<1>:d    r39.0<1;1,0>:d    1:w               {Compacted}
        mad (8|M0)               r49.0<1>:d    r10.0<1;0>:d      r48.0<1;0>:d      1152:w              
        add3 (8|M0)              r60.0<1>:d    acc0.0<1;0>:d     r40.0<1;0>:d      48:w              
        shl (8|M0)               r51.0<1>:d    acc2.0<1;1,0>:d   2:w              
        add3 (8|M0)              r56.0<1>:d    acc0.0<1;0>:d     r41.0<1;0>:d      48:w               {I@4}
        send.ugm (8|M0)          r53      r51     null:0  a0.0        0x22100500           {ExBSO,A@2,$6} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        shl (8|M0)               r49.0<1>:d    r49.0<1;1,0>:d    2:w               {Compacted}
        mad (8|M0)               acc0.0<1>:d   r10.0<1;0>:d      r60.0<1;0>:d      1152:w              
        send.ugm (8|M0)          r52      r49     null:0  a0.0        0x22100500           {ExBSO,A@2,$7} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        mad (8|M0)               acc2.0<1>:d   r10.0<1;0>:d      r56.0<1;0>:d      1152:w              
        shl (8|M0)               r58.0<1>:d    acc0.0<1;1,0>:d   2:w              
        shl (8|M0)               r55.0<1>:d    acc2.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          r61      r58     null:0  a0.0        0x22100500           {ExBSO,A@2,$8} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r57      r55     null:0  a0.0        0x22100500           {ExBSO,A@1,$9} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        mov (8|M0)               r45.0<1>:f    r40.0<1;1,0>:ud                  {Compacted}
        add (8|M0)               (sat)r50.0<1>:f  r37.0<1;1,0>:f  -r47.0<1;1,0>:f {Compacted}
        add (8|M0)               (sat)acc0.0<1>:f  r34.0<1;1,0>:f  -r45.0<1;1,0>:f {Compacted,F@2}
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        add (8|M0)               acc1.0<1>:f   -acc0.0<1;1,0>:f  1.0:f               {Compacted}
        shl (8|M0)               r68.0<1>:d    r8.0<1;1,0>:d     2:w               {Compacted}
        mul (8|M0)               acc2.0<1>:f   r53.0<1;1,0>:f    acc0.0<1;1,0>:f  {$6.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     acc1.0<1;0>:f     r52.0<1>:f       {$7.dst}
        mad (8|M0)               acc1.0<1>:f   -acc2.0<1;0>:f    acc1.0<1;0>:f     r61.0<1>:f       {$8.dst}
        mul (8|M0)               acc0.0<1>:f   r57.0<1;1,0>:f    acc0.0<1;1,0>:f  {$9.dst}
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     acc1.0<1;0>:f     r50.0<1>:f       {F@7}
        mad (8|M0)               r67.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r50.0<1>:f      
        send.ugm (8|M0)          null     r68     r67:1   a0.0        0x22000504           {ExBSO,A@1,$10} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L2056:
        join (8|M0)                          L2072                                
L2072:
(W)     mov (8|M0)               r127.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L2096:
(W)     mov (16|M0)              null<1>:ud    0xD0C42DFE:ud                             
(W)     mov (16|M0)              null<1>:ud    0x77BABA08:ud                             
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
