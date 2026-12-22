// hc_low, four values per item (groups of 128 items cover 512 values): the compiler's dump of a loop over the
// four lanes of each item with a guard against rows, at subgroup 8. Not hand-edited; four scalar loads and stores per item.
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
        sync.nop                             null                             {Compacted,$1.dst}
(W)     shl (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     7:w               {Compacted,A@1}
        add3 (8|M0)              r6.0<1>:d     r3.0<0;0>:d       r1.0<1;0>:uw      r4.0<0>:d        {I@1}
        shl (8|M0)               r7.0<1>:d     r6.0<1;1,0>:d     2:w               {Compacted,I@1}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r7.0<1;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L2768                  L2768                
L368:
        sync.nop                             null                             {Compacted,$2.dst}
(W)     mov (1|M0)               a0.0<1>:ud    r5.1<0;1,0>:d                    {A@1}
        shl (8|M0)               r8.0<1>:d     r6.0<1;1,0>:d     4:w               {Compacted}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r7.0<1;1,0>:ud    r4.7<0;1,0>:ud  
(W)     mov (1|M0)               r3.1<1>:f     0xB5BFBE8E:f                              
        send.ugm (8|M0)          r9       r8      null:0  a0.0        0x22100500           {ExBSO,A@2,$3} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               r3.2<1>:f     0xBF317200:f                              
        mul (8|M0)               r10.0<1>:f    r9.0<1;1,0>:f     r5.0<0;1,0>:f    {Compacted,$3.dst}
(~f1.1) goto (8|M0)                          L920                  L920                
L488:
        mul (8|M0)               acc0.0<1>:f   r10.0<1;1,0>:f    -1.442695e+00:f               {F@1}
        cmp (8|M0)    (gt)f0.1   null<1>:f     r10.0<1;1,0>:f    105.0:f              
        rndz (8|M0)              r12.0<1>:f    acc0.0<1;1,0>:f                  {Compacted}
        cmp (8|M0)    (lt)f0.0   null<1>:f     r10.0<1;1,0>:f    -105.0:f              
        mad (8|M0)               acc0.0<1>:f   -r10.0<1;0>:f     r12.0<1;0>:f      r3.2<0>:f        {Compacted,F@2}
        math.exp (8|M0)          r14.0<1>:f    r12.0<1;1,0>:f                   {$4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r12.0<1;0>:f      r3.1<0>:f        {Compacted}
(W)     mov (1|M0)               r3.7<1>:f     0x4F800000:f                               {Compacted}
        mul (8|M0)               r13.0<1>:f    acc0.0<1;1,0>:f   1.442695e+00:f              
(W)     mov (1|M0)               r4.6<1>:hf    0x1:hf                             
        math.exp (8|M0)          r15.0<1>:f    r13.0<1;1,0>:f                   {@2,$5}
        sync.nop                             null                             {Compacted,$5.dst}
        mul (8|M0)               acc0.0<1>:f   r14.0<1;1,0>:f    r15.0<1;1,0>:f   {Compacted,$4.dst}
        add (8|M0)               r14.0<1>:f    acc0.0<1;1,0>:f   1.0:f               {Compacted}
(f0.1)  mov (8|M0)               r14.0<1>:f    1.0:f                              
(~f0.0) sel (8|M0)               r16.0<1>:f    r14.0<1;1,0>:f    inf:f               {F@1}
        and (8|M0)    (eq)f1.0   r17.0<1>:d    r16.0<1;1,0>:d    2139095040:d               {F@1}
        cmp (8|M0)    (ge)f1.1   null<1>:ud    r17.0<1;1,0>:ud   0x64000000:ud              {I@1}
(f1.0)  sel (8|M0)               r19.0<1>:f    r3.7<0;1,0>:f     1.0:f              
        cmp (8|M0)    (eq)f1.0   null<1>:d     r17.0<1;1,0>:d    0:w               {F@1}
(f1.1)  mov (8|M0)               r19.0<1>:f    0x2F800000:f                              
        and (8|M0)    (eq)f1.1   null<1>:d     r16.0<1;1,0>:d    8388607:d               {F@1}
(f1.0)  sel (8|M0)               r3.6<1>:uw    r4.6<0;1,0>:uw    0x0:uw             
        mul (8|M0)               r20.0<1>:f    r16.0<1;1,0>:f    r19.0<1;1,0>:f   {Compacted}
(f1.1)  sel (8|M0)               r5.4<1>:uw    r4.6<0;1,0>:uw    0x0:uw             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r20.0<1>:f    r20.0<1;1,0>:f                   {$6}
        or (8|M0)     (ne)f1.0   null<1>:uw    r3.6<1;1,0>:uw    r5.4<1;1,0>:uw   {I@1}
        mul (8|M0)               acc0.0<1>:f   r20.0<1;1,0>:f    r10.0<1;1,0>:f   {Compacted,$6.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r19.0<1;1,0>:f   {Compacted}
(W)     not (1|M0)               f1.0<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:f     r10.0<1;1,0>:f    r16.0<1;1,0>:f   {I@1}
(~f1.0) sel (8|M0)               r10.0<1>:f    acc0.0<1;1,0>:f   1.0:f              
L920:
        join (8|M0)                          L2768                                
L936:
        add (8|M0)               r21.0<1>:d    r7.0<1;1,0>:d     1:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.1<0;1,0>:d                    {A@1}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r21.0<1;1,0>:ud   r4.6<0;1,0>:ud   {A@1}
        send.ugm (8|M0)          null     r8      r10:1   a0.0        0x22000504           {ExBSO,$7} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
(~f1.0) goto (8|M0)                          L2768                  L2768                
L1008:
(W)     mov (1|M0)               a0.0<1>:ud    r5.1<0;1,0>:d                    {A@1}
        shl (8|M0)               r22.0<1>:d    r21.0<1;1,0>:d    2:w               {Compacted}
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r21.0<1;1,0>:ud   r4.7<0;1,0>:ud  
        send.ugm (8|M0)          r23      r22     null:0  a0.0        0x22100500           {ExBSO,A@2,$8} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        mul (8|M0)               r24.0<1>:f    r23.0<1;1,0>:f    r5.0<0;1,0>:f    {Compacted,$8.dst}
(~f0.1) goto (8|M0)                          L1520                  L1520                
L1088:
        mul (8|M0)               acc0.0<1>:f   r24.0<1;1,0>:f    -1.442695e+00:f               {F@1}
        cmp (8|M0)    (gt)f0.0   null<1>:f     r24.0<1;1,0>:f    105.0:f              
        rndz (8|M0)              r28.0<1>:f    acc0.0<1;1,0>:f                  {Compacted}
        cmp (8|M0)    (lt)f1.1   null<1>:f     r24.0<1;1,0>:f    -105.0:f              
        mad (8|M0)               acc0.0<1>:f   -r24.0<1;0>:f     r28.0<1;0>:f      r3.2<0>:f        {Compacted,F@2}
        math.exp (8|M0)          r29.0<1>:f    r28.0<1;1,0>:f                   {$9}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r28.0<1;0>:f      r3.1<0>:f        {Compacted}
(W)     mov (1|M0)               r4.4<1>:f     0x4F800000:f                               {Compacted}
        mul (8|M0)               r27.0<1>:f    acc0.0<1;1,0>:f   1.442695e+00:f              
(W)     mov (1|M0)               r4.7<1>:hf    0x1:hf                             
        math.exp (8|M0)          r30.0<1>:f    r27.0<1;1,0>:f                   {@2,$10}
        sync.nop                             null                             {Compacted,$10.dst}
        mul (8|M0)               acc0.0<1>:f   r29.0<1;1,0>:f    r30.0<1;1,0>:f   {Compacted,$9.dst}
        add (8|M0)               r29.0<1>:f    acc0.0<1;1,0>:f   1.0:f               {Compacted}
(f0.0)  mov (8|M0)               r29.0<1>:f    1.0:f                              
(~f1.1) sel (8|M0)               r31.0<1>:f    r29.0<1;1,0>:f    inf:f               {F@1}
        and (8|M0)    (eq)f0.1   r32.0<1>:d    r31.0<1;1,0>:d    2139095040:d               {F@1}
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r32.0<1;1,0>:ud   0x64000000:ud              {I@1}
(f0.1)  sel (8|M0)               r33.0<1>:f    r4.4<0;1,0>:f     1.0:f              
        cmp (8|M0)    (eq)f0.1   null<1>:d     r32.0<1;1,0>:d    0:w               {F@1}
(f1.0)  mov (8|M0)               r33.0<1>:f    0x2F800000:f                              
        and (8|M0)    (eq)f1.0   null<1>:d     r31.0<1;1,0>:d    8388607:d               {F@1}
(f0.1)  sel (8|M0)               r63.0<1>:uw   r4.7<0;1,0>:uw    0x0:uw             
        mul (8|M0)               r34.0<1>:f    r31.0<1;1,0>:f    r33.0<1;1,0>:f   {Compacted}
(f1.0)  sel (8|M0)               r64.0<1>:uw   r4.7<0;1,0>:uw    0x0:uw             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r34.0<1>:f    r34.0<1;1,0>:f                   {$11}
        or (8|M0)     (ne)f0.1   null<1>:uw    r63.0<1;1,0>:uw   r64.0<1;1,0>:uw  {I@1}
        mul (8|M0)               acc0.0<1>:f   r34.0<1;1,0>:f    r24.0<1;1,0>:f   {Compacted,$11.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r33.0<1;1,0>:f   {Compacted}
(W)     not (1|M0)               f0.1<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
(f0.1)  cmp (8|M0)    (eq)f0.1   null<1>:f     r24.0<1;1,0>:f    r31.0<1;1,0>:f   {I@1}
(~f0.1) sel (8|M0)               r24.0<1>:f    acc0.0<1;1,0>:f   1.0:f              
L1520:
        join (8|M0)                          L2768                                
L1536:
        add (8|M0)               r35.0<1>:d    r7.0<1;1,0>:d     2:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.1<0;1,0>:d                    {A@1}
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r35.0<1;1,0>:ud   r4.6<0;1,0>:ud   {A@1}
        send.ugm (8|M0)          null     r22     r24:1   a0.0        0x22000504           {ExBSO,$12} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
(~f0.1) goto (8|M0)                          L2768                  L2768                
L1608:
(W)     mov (1|M0)               a0.0<1>:ud    r5.1<0;1,0>:d                    {A@1}
        shl (8|M0)               r36.0<1>:d    r35.0<1;1,0>:d    2:w               {Compacted}
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r35.0<1;1,0>:ud   r4.7<0;1,0>:ud  
        send.ugm (8|M0)          r37      r36     null:0  a0.0        0x22100500           {ExBSO,A@2,$13} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        mul (8|M0)               r38.0<1>:f    r37.0<1;1,0>:f    r5.0<0;1,0>:f    {Compacted,$13.dst}
(~f0.0) goto (8|M0)                          L2112                  L2112                
L1688:
        mul (8|M0)               acc0.0<1>:f   r38.0<1;1,0>:f    -1.442695e+00:f               {F@1}
        cmp (8|M0)    (gt)f1.1   null<1>:f     r38.0<1;1,0>:f    105.0:f              
        rndz (8|M0)              r40.0<1>:f    acc0.0<1;1,0>:f                  {Compacted}
        cmp (8|M0)    (lt)f1.0   null<1>:f     r38.0<1;1,0>:f    -105.0:f              
        mad (8|M0)               acc0.0<1>:f   -r38.0<1;0>:f     r40.0<1;0>:f      r3.2<0>:f        {Compacted,F@2}
        math.exp (8|M0)          r42.0<1>:f    r40.0<1;1,0>:f                   {$14}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r40.0<1;0>:f      r3.1<0>:f        {Compacted}
(W)     mov (1|M0)               r4.5<1>:f     0x4F800000:f                               {Compacted}
        mul (8|M0)               r41.0<1>:f    acc0.0<1;1,0>:f   1.442695e+00:f              
(W)     mov (1|M0)               r5.12<1>:hf   0x1:hf                             
        math.exp (8|M0)          r43.0<1>:f    r41.0<1;1,0>:f                   {@2,$15}
        sync.nop                             null                             {Compacted,$15.dst}
        mul (8|M0)               acc0.0<1>:f   r42.0<1;1,0>:f    r43.0<1;1,0>:f   {Compacted,$14.dst}
        add (8|M0)               r42.0<1>:f    acc0.0<1;1,0>:f   1.0:f               {Compacted}
(f1.1)  mov (8|M0)               r42.0<1>:f    1.0:f                              
(~f1.0) sel (8|M0)               r44.0<1>:f    r42.0<1;1,0>:f    inf:f               {F@1}
        and (8|M0)    (eq)f0.0   r45.0<1>:d    r44.0<1;1,0>:d    2139095040:d               {F@1}
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r45.0<1;1,0>:ud   0x64000000:ud              {I@1}
(f0.0)  sel (8|M0)               r47.0<1>:f    r4.5<0;1,0>:f     1.0:f              
        cmp (8|M0)    (eq)f0.0   null<1>:d     r45.0<1;1,0>:d    0:w               {Compacted,F@1}
(f0.1)  mov (8|M0)               r47.0<1>:f    0x2F800000:f                              
        and (8|M0)    (eq)f0.1   null<1>:d     r44.0<1;1,0>:d    8388607:d               {F@1}
(f0.0)  sel (8|M0)               r65.0<1>:uw   r5.12<0;1,0>:uw   0x0:uw             
        mul (8|M0)               r48.0<1>:f    r44.0<1;1,0>:f    r47.0<1;1,0>:f   {Compacted}
(f0.1)  sel (8|M0)               r66.0<1>:uw   r5.12<0;1,0>:uw   0x0:uw             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r48.0<1>:f    r48.0<1;1,0>:f                   {$0}
        or (8|M0)     (ne)f0.0   null<1>:uw    r65.0<1;1,0>:uw   r66.0<1;1,0>:uw  {I@1}
        mul (8|M0)               acc0.0<1>:f   r48.0<1;1,0>:f    r38.0<1;1,0>:f   {Compacted,$0.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r47.0<1;1,0>:f   {Compacted}
(W)     not (1|M0)               f0.0<1>:uw    f0.0<0;1,0>:uw                   {Compacted}
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:f     r38.0<1;1,0>:f    r44.0<1;1,0>:f   {I@1}
(~f0.0) sel (8|M0)               r38.0<1>:f    acc0.0<1;1,0>:f   1.0:f              
L2112:
        join (8|M0)                          L2768                                
L2128:
        add (8|M0)               r49.0<1>:d    r7.0<1;1,0>:d     3:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.1<0;1,0>:d                    {A@1}
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r49.0<1;1,0>:ud   r4.6<0;1,0>:ud   {A@1}
        send.ugm (8|M0)          null     r36     r38:1   a0.0        0x22000504           {ExBSO,$1} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
(~f0.0) goto (8|M0)                          L2768                  L2768                
L2200:
(W)     mov (1|M0)               a0.0<1>:ud    r5.1<0;1,0>:d                    {A@1}
        shl (8|M0)               r50.0<1>:d    r49.0<1;1,0>:d    2:w               {Compacted}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r49.0<1;1,0>:ud   r4.7<0;1,0>:ud  
        send.ugm (8|M0)          r51      r50     null:0  a0.0        0x22100500           {ExBSO,A@2,$3} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        mul (8|M0)               r52.0<1>:f    r51.0<1;1,0>:f    r5.0<0;1,0>:f    {Compacted,$3.dst}
(~f1.1) goto (8|M0)                          L2712                  L2712                
L2280:
        mul (8|M0)               acc0.0<1>:f   r52.0<1;1,0>:f    -1.442695e+00:f               {F@1}
        cmp (8|M0)    (gt)f1.0   null<1>:f     r52.0<1;1,0>:f    105.0:f              
        rndz (8|M0)              r56.0<1>:f    acc0.0<1;1,0>:f                  {Compacted}
        cmp (8|M0)    (lt)f0.1   null<1>:f     r52.0<1;1,0>:f    -105.0:f              
        mad (8|M0)               acc0.0<1>:f   -r52.0<1;0>:f     r56.0<1;0>:f      r3.2<0>:f        {Compacted,F@2}
        math.exp (8|M0)          r57.0<1>:f    r56.0<1;1,0>:f                   {$4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r56.0<1;0>:f      r3.1<0>:f        {Compacted}
(W)     mov (1|M0)               r5.7<1>:f     0x4F800000:f                               {Compacted}
        mul (8|M0)               r55.0<1>:f    acc0.0<1;1,0>:f   1.442695e+00:f              
(W)     mov (1|M0)               r5.13<1>:hf   0x1:hf                             
        math.exp (8|M0)          r58.0<1>:f    r55.0<1;1,0>:f                   {@2,$5}
        sync.nop                             null                             {Compacted,$5.dst}
        mul (8|M0)               acc0.0<1>:f   r57.0<1;1,0>:f    r58.0<1;1,0>:f   {Compacted,$4.dst}
        add (8|M0)               r57.0<1>:f    acc0.0<1;1,0>:f   1.0:f               {Compacted}
(f1.0)  mov (8|M0)               r57.0<1>:f    1.0:f                              
(~f0.1) sel (8|M0)               r59.0<1>:f    r57.0<1;1,0>:f    inf:f               {F@1}
        and (8|M0)    (eq)f1.1   r60.0<1>:d    r59.0<1;1,0>:d    2139095040:d               {F@1}
        cmp (8|M0)    (ge)f0.0   null<1>:ud    r60.0<1;1,0>:ud   0x64000000:ud              {I@1}
(f1.1)  sel (8|M0)               r61.0<1>:f    r5.7<0;1,0>:f     1.0:f              
        cmp (8|M0)    (eq)f1.1   null<1>:d     r60.0<1;1,0>:d    0:w               {F@1}
(f0.0)  mov (8|M0)               r61.0<1>:f    0x2F800000:f                              
        and (8|M0)    (eq)f0.0   null<1>:d     r59.0<1;1,0>:d    8388607:d               {F@1}
(f1.1)  sel (8|M0)               r67.0<1>:uw   r5.13<0;1,0>:uw   0x0:uw             
        mul (8|M0)               r62.0<1>:f    r59.0<1;1,0>:f    r61.0<1;1,0>:f   {Compacted}
(f0.0)  sel (8|M0)               r68.0<1>:uw   r5.13<0;1,0>:uw   0x0:uw             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r62.0<1>:f    r62.0<1;1,0>:f                   {$6}
        or (8|M0)     (ne)f1.1   null<1>:uw    r67.0<1;1,0>:uw   r68.0<1;1,0>:uw  {I@1}
        mul (8|M0)               acc0.0<1>:f   r62.0<1;1,0>:f    r52.0<1;1,0>:f   {Compacted,$6.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r61.0<1;1,0>:f   {Compacted}
(W)     not (1|M0)               f1.1<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     r52.0<1;1,0>:f    r59.0<1;1,0>:f   {I@1}
(~f1.1) sel (8|M0)               r52.0<1>:f    acc0.0<1;1,0>:f   1.0:f              
L2712:
        join (8|M0)                          L2768                                
L2728:
(W)     mov (1|M0)               a0.0<1>:ud    r5.1<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,F@1}
        send.ugm (8|M0)          null     r50     r52:1   a0.0        0x22000504           {ExBSO,$8} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L2768:
        join (8|M0)                          L2784                                
L2784:
(W)     mov (8|M0)               r127.0<1>:f   r2.0<1;1,0>:f                    {Compacted,$2.src}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L2808:
(W)     mov (16|M0)              null<1>:ud    0xAB48C1E9:ud                             
(W)     mov (16|M0)              null<1>:ud    0xE0F578FE:ud                             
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
