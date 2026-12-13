// Scalar bookkeeping stays in r6.6 (expert) and, after local IDs die, r1.0..7:
// count-base+7, K/32, tile start, weight row offset, empty-tile flag,
// second, third and fourth tile offsets. No scratch or extra GRFs.
// Setup copies need explicit fixed-pipe waits: removing the spill sends changes
// instruction distances, including the predicates that guard partial tiles.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     and (1|M0)               r127.0<1>:uw  r0.4<0;1,0>:uw    0xFF:uw             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x40:ud              {I@2}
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
(W)     send.dc0 (8|M0)          r5       r127    null:0  0x0            0x022843FD           {A@1,$2} // wr:1h+0, rd:2; oword aligned block read x4
(W)     mov (8|M0)               r2.0<1>:ud    r0.0<1;1,0>:ud                   {$0.dst}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     mov (1|M0)               r4.0<1>:d     r2.7<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               a0.0<1>:ud    r6.2<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$1.dst}
(W)     mov (8|M0)               r3.0<1>:f     r4.0<1;1,0>:f                    {Compacted,I@2}
(W)     shl (1|M0)               r127.2<1>:d   r2.1<0;1,0>:d     5:w              
(W)     shl (1|M0)               r6.7<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,F@1}
(W)     mov (1|M0)               r6.6<1>:ud    r4.0<0;1,0>:ud
(W)     mov (1|M0)               r7.0<1>:ud    r6.7<0;1,0>:d                    {I@1}
(W)     send.ugm (1|M0)          r127     r7      null:0  a0.0        0x22108500           {ExBSO,A@1,$4} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     mov (1|M0)               r127.4<1>:d   r127.0<0;1,0>:d                  {$4.dst}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r127.2<0;1,0>:ud  r127.4<0;1,0>:ud {I@1}
(~f0.0) goto (8|M0)                          L17032                  L17032                
L480:
        cmp (8|M0)    (lt)f1.1   null<1>:uw    r1.0<1;1,0>:uw    0x100:uw             
(~f1.1) goto (8|M0)                          L1528                  L1528                
L512:
        and (8|M0)               r97.0<1>:w    r1.0<1;1,0>:w     15:w              
(W)     mov (1|M0)               r97.4<1>:f    5.310016e-16:f                              
        cmp (8|M0)    (lt)f0.0   null<1>:uw    r97.0<1;1,0>:uw   0xC:uw              {I@1}
        cmp (8|M0)    (lt)f1.0   null<1>:uw    r97.0<1;1,0>:uw   0x8:uw             
        cmp (8|M0)    (lt)f0.1   null<1>:uw    r97.0<1;1,0>:uw   0x4:uw             
(W)     mov (1|M0)               r3.8<1>:hf    0x18:hf                             
        cmp (8|M0)    (lt)f1.1   null<1>:uw    r1.0<1;1,0>:uw    0xC0:uw             
        shr (8|M0)               r3.0<1>:uw    r1.0<1;1,0>:uw    1:w              
(f0.0)  sel (8|M0)               r126.0<1>:d   r97.4<0;1,0>:d    1901675829:d               {F@2}
(f1.0)  mov (8|M0)               r126.0<1>:f   0xF6EADDCF:f                               {I@1}
(f0.1)  mov (8|M0)               r126.0<1>:f   0xBFAD9881:f                              
        cmp (8|M0)    (lt)f1.0   null<1>:uw    r1.0<1;1,0>:uw    0x80:uw              {F@2}
        cmp (8|M0)    (lt)f0.1   null<1>:uw    r1.0<1;1,0>:uw    0x40:uw              {F@1}
        shl (8|M0)               r86.0<1>:w    r1.0<1;1,0>:w     3:w              
        bfn.0x78 (8|M0)          r12.0<1>:uw   r3.0<1;0>:uw      r3.8<0;0>:w       24:w               // (~s0|~s1)^~s2
(f1.1)  sel (8|M0)               r125.0<1>:d   r97.4<0;1,0>:d    1901675829:d              
        bfn.0x78 (8|M0)          r14.0<1>:uw   r86.0<1;0>:uw     r3.8<0;0>:w       24:w               {I@3} // (~s0|~s1)^~s2
(f1.0)  mov (8|M0)               r125.0<1>:f   0xF6EADDCF:f                               {I@2}
        mov (8|M0)               r83.0<1>:d    r12.0<1;1,0>:uw                 
(f0.1)  mov (8|M0)               r125.0<1>:f   0xBFAD9881:f                              
        shl (8|M0)               r126.0<1>:d   r126.0<1;1,0>:d   r14.0<1;1,0>:uw  {I@2}
        shl (8|M0)               r125.0<1>:d   r125.0<1;1,0>:d   r83.0<1;1,0>:d   {Compacted,A@1}
        asr (8|M0)               r126.0<1>:d   r126.0<1;1,0>:d   24:w               {Compacted,I@2}
        asr (8|M0)               r125.0<1>:d   r125.0<1;1,0>:d   24:w               {Compacted,I@2}
        mov (8|M0)               r13.0<1>:f    r126.0<1;1,0>:d                  {Compacted,I@2}
        mov (8|M0)               r11.0<1>:f    r125.0<1;1,0>:d                  {Compacted,I@1}
        shl (8|M0)               r87.0<1>:w    r1.0<1;1,0>:w     2:w              
        mov (8|M0)               r82.0<1>:hf   r13.0<1;1,0>:f                   {F@2}
        mov (8|M0)               r7.0<2>:hf    r11.0<1;1,0>:f                   {F@2}
        mov (8|M0)               r10.0<1>:ud   r87.0<1;1,0>:uw                  {I@1}
        mov (8|M0)               r93.1<2>:uw   r7.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r93.0<2>:uw   r82.0<1;1,0>:uw                 
        mov (8|M0)               r91.8<1>:hf   r82.8<1;1,0>:hf                 
        send.slm (8|M0)          null     r10     r93:1   0x0            0x02000504           {A@1,$5} // wr:1+1, rd:0; store.slm.d32.a32
(~f1.1) goto (8|M0)                          L1528                  L1528                
L1032:
(W)     mov (1|M0)               r6.2<1>:f     5.310016e-16:f                              
        mov (8|M0)               r85.0<1>:d    r87.0<1;1,0>:uw                 
(f1.0)  sel (8|M0)               r3.0<1>:d     r6.2<0;1,0>:d     1901675829:d               {F@1}
(f0.1)  mov (8|M0)               r3.0<1>:f     0xF6EADDCF:f                               {I@1}
        add (8|M0)               r8.0<1>:d     r85.0<1;1,0>:d    256:w               {Compacted}
        shl (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     r83.0<1;1,0>:d   {Compacted,F@1}
        mov (8|M0)               r90.8<1>:hf   r82.8<1;1,0>:hf                 
        asr (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     24:w               {Compacted,I@1}
        mov (8|M0)               r9.0<1>:f     r3.0<1;1,0>:d                    {Compacted,I@1}
        mov (8|M0)               r3.0<2>:hf    r9.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r92.1<2>:uw   r3.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r92.0<2>:uw   r82.0<1;1,0>:uw                 
        send.slm (8|M0)          null     r8      r92:1   0x0            0x02000504           {A@1,$6} // wr:1+1, rd:0; store.slm.d32.a32
(~f1.0) goto (8|M0)                          L1528                  L1528                
L1224:
(W)     mov (1|M0)               r127.0<1>:f   5.310016e-16:f                              
        mov (8|M0)               r89.8<1>:hf   r82.8<1;1,0>:hf                 
(f0.1)  sel (8|M0)               acc0.0<1>:d   r127.0<0;1,0>:d   1901675829:d               {F@2}
        shl (8|M0)               r125.0<1>:d   acc0.0<1;1,0>:d   r83.0<1;1,0>:d  
        shr (8|M0)               r125.0<1>:ud  r125.0<1;1,0>:ud  24:w               {I@1}
        mov (8|M0)               r7.0<2>:hf    r125.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r91.1<2>:uw   r7.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r91.0<2>:uw   r82.0<1;1,0>:uw                 
        or (8|M0)                r7.0<1>:d     r85.0<1;1,0>:d    512:w               {Compacted}
        send.slm (8|M0)          null     r7      r91:1   0x0            0x02000504           {A@1,$7} // wr:1+1, rd:0; store.slm.d32.a32
(~f0.1) goto (8|M0)                          L1528                  L1528                
L1392:
(W)     mov (1|M0)               r6.2<1>:f     0x71594535:f                              
        or (8|M0)                r102.0<1>:d   r85.0<1;1,0>:d    768:w               {Compacted}
        shl (8|M0)               r84.0<1>:d    r6.2<0;1,0>:d     r83.0<1;1,0>:d   {Compacted,F@1}
        mov (8|M0)               r88.0<2>:uw   r82.0<1;1,0>:uw                 
        shr (8|M0)               r84.0<1>:ud   r84.0<1;1,0>:ud   24:w               {I@2}
        sync.nop                             null                             {Compacted,$3.src}
        mov (8|M0)               r4.0<2>:hf    r84.0<1;1,0>:ud                  {I@1}
        mov (8|M0)               r82.8<1>:uw   r4.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r88.1<2>:uw   r82.8<1;1,0>:uw                  {I@1}
        send.slm (8|M0)          null     r102    r88:1   0x0            0x02000504           {A@1,$8} // wr:1+1, rd:0; store.slm.d32.a32
L1528:
        join (8|M0)                          L17032                                
L1544:
        sync.nop                             null                             {Compacted,$8.src}
(W)     send.slm (1|M0)          r88      r2      null:0  0x0            0x0210001F           {$9} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r87.2<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r87.10<1>:ub  r2.11<0;1,0>:ub                  {F@1}
(W)     mov (8|M0)               null<1>:ud    r88.0<1;1,0>:ud                  {$9.dst}
(W)     send.gtwy (1|M0)         null     r87     null:0  0x0            0x02000004           {A@2,$10} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     shr (1|M0)               r9.0<1>:ud    r5.4<0;1,0>:ud    5:w              
(W)     add3 (1|M0)              r8.0<1>:d     r127.4<0;0>:d     -r127.2<0;0>:d    7:w               {$6.src}
(W)     mov (8|M0)               r124.0<1>:f   r9.0<1;1,0>:f                    {Compacted,I@2}
(W)     shl (1|M0)               r127.0<1>:d   r2.6<0;1,0>:d     7:w               {Compacted}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r124.0<0;1,0>:d   0:w               {F@1}
(W)     shl (1|M0)               r6.2<1>:d     r2.8<0;1,0>:ub    4:w              
(W)     mov (1|M0)               r1.0<1>:ud    r8.0<0;1,0>:ud                   {A@4}
(W)     mov (1|M0)               r1.1<1>:ud    r9.0<0;1,0>:ud
(W)     add (1|M0)               r127.3<1>:d   r127.4<0;1,0>:d   -r127.2<0;1,0>:d
(W)     add (1|M0)               r6.7<1>:d     r127.0<0;1,0>:d   r6.2<0;1,0>:d    {I@2}
(~f0.0) goto (8|M0)                          L2824                  L2824                
L1784:
        mov (8|M0)               r31.0<1>:d    0:w                              
        mov (8|M0)               r32.0<1>:d    0:w                              
        mov (8|M0)               r33.0<1>:d    0:w                              
        mov (8|M0)               r34.0<1>:d    0:w                              
        mov (8|M0)               r35.0<1>:d    0:w                              
        mov (8|M0)               r36.0<1>:d    0:w                              
        mov (8|M0)               r37.0<1>:d    0:w                              
        mov (8|M0)               r38.0<1>:d    0:w                              
        mov (8|M0)               r23.0<1>:d    0:w                              
        mov (8|M0)               r24.0<1>:d    0:w                              
        mov (8|M0)               r25.0<1>:d    0:w                              
        mov (8|M0)               r26.0<1>:d    0:w                              
        mov (8|M0)               r27.0<1>:d    0:w                              
        mov (8|M0)               r28.0<1>:d    0:w                              
        mov (8|M0)               r29.0<1>:d    0:w                              
        mov (8|M0)               r30.0<1>:d    0:w                              
        mov (8|M0)               r15.0<1>:d    0:w                              
        mov (8|M0)               r16.0<1>:d    0:w                              
        mov (8|M0)               r17.0<1>:d    0:w                              
        mov (8|M0)               r18.0<1>:d    0:w                              
        mov (8|M0)               r19.0<1>:d    0:w                              
        mov (8|M0)               r20.0<1>:d    0:w                              
        mov (8|M0)               r21.0<1>:d    0:w                              
        mov (8|M0)               r22.0<1>:d    0:w                              
        mov (8|M0)               r7.0<1>:d     0:w                               {$7.src}
        mov (8|M0)               r8.0<1>:d     0:w                               {$11.src}
        mov (8|M0)               r9.0<1>:d     0:w                              
        mov (8|M0)               r10.0<1>:d    0:w                               {$5.src}
        mov (8|M0)               r11.0<1>:d    0:w                              
        mov (8|M0)               r12.0<1>:d    0:w                              
        mov (8|M0)               r13.0<1>:d    0:w                              
        mov (8|M0)               r14.0<1>:d    0:w                              
        mov (8|M0)               r39.0<1>:d    0:w                              
        mov (8|M0)               r40.0<1>:d    0:w                              
        mov (8|M0)               r41.0<1>:d    0:w                              
        mov (8|M0)               r42.0<1>:d    0:w                              
        mov (8|M0)               r43.0<1>:d    0:w                              
        mov (8|M0)               r44.0<1>:d    0:w                              
        mov (8|M0)               r45.0<1>:d    0:w                              
        mov (8|M0)               r46.0<1>:d    0:w                              
        mov (8|M0)               r47.0<1>:d    0:w                              
        mov (8|M0)               r48.0<1>:d    0:w                              
        mov (8|M0)               r49.0<1>:d    0:w                              
        mov (8|M0)               r50.0<1>:d    0:w                              
        mov (8|M0)               r51.0<1>:d    0:w                              
        mov (8|M0)               r52.0<1>:d    0:w                              
        mov (8|M0)               r53.0<1>:d    0:w                              
        mov (8|M0)               r54.0<1>:d    0:w                              
        mov (8|M0)               r55.0<1>:d    0:w                              
        mov (8|M0)               r56.0<1>:d    0:w                              
        mov (8|M0)               r57.0<1>:d    0:w                              
        mov (8|M0)               r58.0<1>:d    0:w                              
        mov (8|M0)               r59.0<1>:d    0:w                              
        mov (8|M0)               r60.0<1>:d    0:w                              
        mov (8|M0)               r61.0<1>:d    0:w                              
        mov (8|M0)               r62.0<1>:d    0:w                              
        mov (8|M0)               r63.0<1>:d    0:w                              
        mov (8|M0)               r64.0<1>:d    0:w                              
        mov (8|M0)               r65.0<1>:d    0:w                              
        mov (8|M0)               r66.0<1>:d    0:w                              
        mov (8|M0)               r67.0<1>:d    0:w                              
        mov (8|M0)               r68.0<1>:d    0:w                              
        mov (8|M0)               r69.0<1>:d    0:w                              
        mov (8|M0)               r70.0<1>:d    0:w                              
        goto (8|M0)                          L2824                  L8600                
L2824:
        join (8|M0)                          L8600                                
L2840:
        sync.nop                             null                             {Compacted,$3.src}
        sync.nop                             null                             {A@1}
(W)     mov (1|M0)               r3.0<1>:ud    r6.6<0;1,0>:ud
(W)     mov (1|M0)               r4.0<1>:ud    r1.0<0;1,0>:ud
        sync.nop                             null                             {A@1}
        sync.nop                             null                             {I@1}
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r74.0<1>:d    r5.4<0;1,0>:d     4:w               {Compacted}
(W)     mov (1|M0)               r6.2<1>:d     252645135:d                              
(W)     mov (1|M0)               r127.7<1>:d   15:w                              
        mov (8|M0)               r63.0<1>:ud   0x0:ud                             
        mov (8|M0)               r64.0<1>:ud   0x0:ud                             
        mov (8|M0)               r65.0<1>:ud   0x0:ud                             
        mov (8|M0)               r66.0<1>:ud   0x0:ud                             
        mov (8|M0)               r67.0<1>:ud   0x0:ud                             
        mov (8|M0)               r68.0<1>:ud   0x0:ud                             
        mov (8|M0)               r69.0<1>:ud   0x0:ud                             
        mov (8|M0)               r70.0<1>:ud   0x0:ud                             
        mov (8|M0)               r55.0<1>:ud   0x0:ud                             
        mov (8|M0)               r56.0<1>:ud   0x0:ud                             
        mov (8|M0)               r57.0<1>:ud   0x0:ud                             
        mov (8|M0)               r58.0<1>:ud   0x0:ud                             
        mov (8|M0)               r59.0<1>:ud   0x0:ud                             
        mov (8|M0)               r60.0<1>:ud   0x0:ud                             
        mov (8|M0)               r61.0<1>:ud   0x0:ud                             
        mov (8|M0)               r62.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r47.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r48.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r49.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r50.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r51.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r52.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r53.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r54.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r39.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r40.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r41.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r42.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r43.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r44.0<1>:f    0.0:f                               {Compacted}
(W)     shl (1|M0)               r127.0<1>:d   r3.0<0;1,0>:d     2:w               {Compacted,$12.dst}
        mov (8|M0)               r45.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r71.0<1>:ud   r127.0<0;1,0>:d                  {I@1}
        mov (8|M0)               r46.0<1>:f    0.0:f                               {Compacted}
        sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          r127     r71     null:0  a0.0        0x22108500           {ExBSO,$13} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
        mov (8|M0)               r7.0<1>:f     0.0:f                               {Compacted,$7.src}
        mov (8|M0)               r8.0<1>:f     0.0:f                               {Compacted,$11.src}
        mov (8|M0)               r9.0<1>:f     0.0:f                               {Compacted}
        mov (8|M0)               r10.0<1>:f    0.0:f                               {Compacted,$5.src}
        mov (8|M0)               r11.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r12.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r13.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r14.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r15.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r16.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r17.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r18.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r19.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r20.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r21.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r22.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r31.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r32.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r33.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r34.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r35.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r36.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r37.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r38.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r23.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r24.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r25.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r26.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r27.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r28.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r29.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r30.0<1>:f    0.0:f                               {Compacted}
(W)     add (1|M0)               r127.1<1>:d   r127.0<0;1,0>:d   r127.2<0;1,0>:d  {$13.dst}
(W)     shr (1|M0)               r127.0<1>:ud  r5.4<0;1,0>:ud    1:w              
(W)     mul (1|M0)               acc0.0<1>:d   r127.1<0;1,0>:d   r127.0<0;1,0>:uw {Compacted,I@1}
(W)     mach (1|M0)              r127.0<1>:d   r127.1<0;1,0>:d   r127.0<0;1,0>:d  {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r5.10<0;1,0>:uw  {Compacted}
(W)     mov (1|M0)               r71.0<1>:d    r127.0<0;1,0>:d                  {I@2}
(W)     shr (1|M0)               r127.0<1>:ud  r5.4<0;1,0>:ud    8:w              
(W)     mul (1|M0)               r127.1<1>:d   r127.0<0;1,0>:d   1088:w               {Compacted,I@1}
(W)     mach (1|M0)              r127.0<1>:d   r3.0<0;1,0>:d     r5.5<0;1,0>:d    {Compacted}
(W)     shl (1|M0)               r3.0<1>:d     r5.4<0;1,0>:d     5:w               {Compacted}
(W)     add (1|M0)               r127.0<1>:d   r127.0<0;1,0>:d   r6.7<0;1,0>:d    {Compacted,I@2}
(W)     shr (1|M0)               r127.0<1>:ud  r127.0<0;1,0>:ud  3:w               {I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r127.0<0;1,0>:d   r127.2<0;1,0>:uw {Compacted,I@1}
(W)     mach (1|M0)              r72.0<1>:d    r127.0<0;1,0>:d   r127.1<0;1,0>:d  {Compacted}
(W)     shr (1|M0)               r127.0<1>:ud  r4.0<0;1,0>:ud    3:w              
(W)     mul (1|M0)               r4.0<1>:d     r5.4<0;1,0>:d     48:w               {Compacted}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r127.0<0;1,0>:d   0:w               {I@2}
(W)     add3 (1|M0)              r127.0<1>:d   r127.4<0;0>:d     -r127.2<0;0>:d    7:w              
        sync.nop                             null                             {A@1}
(W)     mov (1|M0)               r1.6<1>:ud    r3.0<0;1,0>:ud                   {A@3}
(W)     mov (1|M0)               r1.7<1>:ud    r4.0<0;1,0>:ud
        sync.nop                             null                             {A@1}
(W)     mov (1|M0)               r73.0<1>:uw   f0.0<0;1,0>:uw                   {Compacted}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r127.0<0;1,0>:ud  0xF:uw              {I@2}
        sync.nop                             null                             {A@1}
(W)     mov (1|M0)               r1.2<1>:ud    r71.0<0;1,0>:ud                  {A@2}
(W)     mov (1|M0)               r1.3<1>:ud    r72.0<0;1,0>:ud
(W)     mov (1|M0)               r1.4<1>:ud    r73.0<0;1,0>:ud
(W)     mov (1|M0)               r1.5<1>:ud    r74.0<0;1,0>:ud
        sync.nop                             null                             {A@1}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r127.0<0;1,0>:ud  0x17:uw             
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r127.0<0;1,0>:ud  0x1F:uw             
(W)     mov (1|M0)               r127.0<1>:d   0:w                              
L3912:
        sync.nop                             null                             {Compacted,$12.dst}
        sync.nop                             null                             {Compacted,$15.src}
(W)     mov (1|M0)               r72.0<1>:ud   r1.3<0;1,0>:ud
        sync.nop                             null                             {I@1}
        sync.nop                             null                             {Compacted,$6.dst}
(W)     shr (1|M0)               r89.0<1>:ud   r127.0<0;1,0>:ud  3:w               {I@1}
(W)     and (1|M0)               r100.0<1>:d   r127.0<0;1,0>:d   7:w               {Compacted}
(W)     mul (1|M0)               r98.0<1>:d    r89.0<0;1,0>:d    1088:w               {Compacted,I@2}
(W)     mov (1|M0)               a0.0<1>:ud    r6.1<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r105.0<1>:d   r100.0<0;1,0>:d   7:w               {Compacted,I@3}
(W)     mov (1|M0)               r112.0<1>:ud  r1.4<0;1,0>:ud
        sync.nop                             null                             {I@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     add3 (1|M0)              r86.1<1>:d    r5.7<0;0>:d       r72.0<0;0>:d      r98.0<0>:d       {I@3}
(W)     add (1|M0)               r86.0<1>:d    r5.7<0;1,0>:d     r72.0<0;1,0>:d   {Compacted}
        sync.allrd                           ($8,$10)                
(W)     mov (1|M0)               r87.0<1>:ud   r86.1<0;1,0>:ud                  {I@2}
(W)     add (1|M0)               r100.1<1>:d   r86.1<0;1,0>:d    r127.1<0;1,0>:d 
(W)     send.ugm (1|M0)          r90      r87     null:0  a0.0        0x2210B500           {ExBSO,A@2,$2} // wr:1+0, rd:1; load.ugm.d32x4t.a32.bss[a0.0]
(W)     add3 (1|M0)              r84.0<1>:d    r86.1<0;0>:d      r127.1<0;0>:d     16:w               {$1.src}
(W)     add3 (1|M0)              r83.0<1>:d    r86.1<0;0>:d      r127.1<0;0>:d     32:w               {$4.src}
(W)     add3 (1|M0)              r88.0<1>:d    r86.0<0;0>:d      r98.0<0;0>:d      16:w              
(W)     add3 (1|M0)              r87.0<1>:d    r86.0<0;0>:d      r98.0<0;0>:d      32:w               {$2.src}
        sync.nop                             null                             {Compacted,$9.src}
(W)     mov (1|M0)               r85.0<1>:ud   r100.1<0;1,0>:ud                 {I@5}
(W)     add3 (1|M0)              r82.0<1>:d    r100.1<0;0>:d     r105.0<0;0>:d     64:w              
(W)     add3 (1|M0)              r86.0<1>:d    r86.1<0;0>:d      r105.0<0;0>:d     64:w              
(W)     send.ugm (1|M0)          r79      r84     null:0  a0.0        0x2210B500           {ExBSO,A@7,$1} // wr:1+0, rd:1; load.ugm.d32x4t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r80      r83     null:0  a0.0        0x2210C500           {ExBSO,A@6,$4} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r89      r88     null:0  a0.0        0x2210B500           {ExBSO,A@5,$6} // wr:1+0, rd:1; load.ugm.d32x4t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r81      r87     null:0  a0.0        0x2210C500           {ExBSO,A@4,$8} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$14.src}
(W)     send.ugm (1|M0)          r3       r85     null:0  a0.0        0x2210B500           {ExBSO,A@3,$9} // wr:1+0, rd:1; load.ugm.d32x4t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r75      r82     null:0  a0.0        0x2240E500           {ExBSO,A@2,$3} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r71      r86     null:0  a0.0        0x2240E500           {ExBSO,A@1,$12} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     mov (1|M0)               f1.1<1>:uw    r112.0<0;1,0>:uw                 {$13.dst}
(f1.1)  goto (8|M0)                          L8504                  L8504                
L4392:
(W)     shl (1|M0)               r3.5<1>:d     r100.0<0;1,0>:d   2:w               {Compacted,$9.dst}
(W)     shl (1|M0)               r3.4<1>:d     r100.0<0;1,0>:d   1:w               {Compacted}
        sync.nop                             null                             {Compacted,$8.dst}
        shr (8|M0)               acc0.0<1>:ud  r81.0<1;1,0>:ud   r3.5<0;1,0>:d    {I@2}
        mov (8|M0)               r81.0<1>:d    r89.0<1;1,0>:uw                  {$6.dst}
        and (8|M0)               r87.0<1>:d    r72.0<1;1,0>:d    252645135:d               {$12.dst}
        shr (8|M0)               r81.0<1>:ud   r81.0<1;1,0>:ud   r3.4<0;1,0>:d    {I@2}
        and (8|M0)               r86.0<1>:d    r73.0<1;1,0>:d    252645135:d              
        shl (8|M0)               r81.0<1>:d    r81.0<1;1,0>:d    4:w               {Compacted,I@2}
        and (8|M0)               r83.0<1>:d    r71.0<1;1,0>:d    252645135:d               {$4.src}
        and (8|M0)               r81.0<1>:d    r81.0<1;1,0>:d    48:w               {Compacted,I@2}
        shr (8|M0)               acc2.0<1>:ud  r87.0<1;1,0>:ud   4:w              
        bfn.0xF8 (8|M0)          r81.0<1>:ud   acc0.0<1;0>:ud    r127.7<0;0>:ud    r81.0<1>:ud      {I@2} // s0&s1|s2
        shr (8|M0)               acc0.0<1>:ud  r86.0<1;1,0>:ud   4:w              
        add (8|M0)               r81.0<1>:d    r81.0<1;1,0>:d    -32:w               {Compacted,I@2}
        shr (8|M0)               r83.0<1>:ud   r83.0<1;1,0>:ud   4:w              
        bfn.0xEA (8|M0)          r87.0<1>:ud   acc2.0<1;0>:ud    r72.0<1;0>:ud     r6.2<0>:ud       // s0|s1&s2
        bfn.0xEA (8|M0)          r86.0<1>:ud   acc0.0<1;0>:ud    r73.0<1;0>:ud     r6.2<0>:ud       // s0|s1&s2
        mov (8|M0)               r126.0<1>:f   r81.0<1;1,0>:d                   {Compacted,I@4}
        sync.nop                             null                             {Compacted,$2.dst}
        mov (8|M0)               acc0.0<1>:f   r90.0<1;1,0>:hf                  {I@1}
        bfn.0xEA (8|M0)          r83.0<1>:ud   r83.0<1;0>:ud     r71.0<1;0>:ud     r6.2<0>:ud       // s0|s1&s2
        shl (8|M0)               r84.0<1>:d    r87.0<1;1,0>:d    2:w               {Compacted,$1.src}
        shl (8|M0)               r82.0<1>:d    r86.0<1;1,0>:d    2:w               {Compacted,$3.src}
        mul (8|M0)               r4.0<1>:f     acc0.0<1;1,0>:f   r126.0<1;1,0>:f  {Compacted,F@2}
        shr (8|M0)               r87.0<1>:ud   r87.0<1;1,0>:ud   14:w              
        shr (8|M0)               r86.0<1>:ud   r86.0<1;1,0>:ud   14:w              
        shr (8|M0)               r81.0<1>:ud   r71.0<1;1,0>:ud   4:w              
        shr (8|M0)               r88.0<1>:ud   r72.0<1;1,0>:ud   4:w              
        shl (8|M0)               r116.0<1>:d   r83.0<1;1,0>:d    2:w               {Compacted,I@7}
        and (8|M0)               r87.0<1>:d    r87.0<1;1,0>:d    1020:w               {Compacted,I@5}
        and (8|M0)               r86.0<1>:d    r86.0<1;1,0>:d    1020:w               {Compacted,I@5}
        and (8|M0)               r114.0<1>:d   r81.0<1;1,0>:d    252645135:d               {I@5}
        shr (8|M0)               r83.0<1>:ud   r83.0<1;1,0>:ud   14:w              
        send.slm (8|M0)          r106     r87     null:0  0x0            0x02100500           {A@4,$15} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r108     r86     null:0  0x0            0x02100500           {A@3,$0} // wr:1+0, rd:1; load.slm.d32.a32
        and (8|M0)               r85.0<1>:d    r88.0<1;1,0>:d    252645135:d              
        shr (8|M0)               acc0.0<1>:ud  r114.0<1;1,0>:ud  4:w               {A@1}
        and (8|M0)               r83.0<1>:d    r83.0<1;1,0>:d    1020:w               {Compacted,I@3}
        shr (8|M0)               r87.0<1>:ud   r73.0<1;1,0>:ud   4:w               {$15.src}
        shr (8|M0)               r86.0<1>:ud   r74.0<1;1,0>:ud   4:w               {$0.src}
        send.slm (8|M0)          r104     r83     null:0  0x0            0x02100500           {A@3,$13} // wr:1+0, rd:1; load.slm.d32.a32
        and (8|M0)               r82.0<1>:d    r82.0<1;1,0>:d    1020:w               {Compacted}
        shr (8|M0)               acc2.0<1>:ud  r85.0<1;1,0>:ud   4:w              
        bfn.0xEA (8|M0)          r91.0<1>:ud   acc0.0<1;0>:ud    r81.0<1;0>:ud     r6.2<0>:ud       // s0|s1&s2
        sync.nop                             null                             {Compacted,$13.src}
        and (8|M0)               r83.0<1>:d    r87.0<1;1,0>:d    252645135:d               {I@5}
        and (8|M0)               r81.0<1>:d    r86.0<1;1,0>:d    252645135:d               {I@5}
        send.slm (8|M0)          r107     r82     null:0  0x0            0x02100500           {A@5,$14} // wr:1+0, rd:1; load.slm.d32.a32
        and (8|M0)               r84.0<1>:d    r84.0<1;1,0>:d    1020:w               {Compacted}
        bfn.0xEA (8|M0)          r90.0<1>:ud   acc2.0<1;0>:ud    r88.0<1;0>:ud     r6.2<0>:ud       // s0|s1&s2
        shr (8|M0)               acc0.0<1>:ud  r83.0<1;1,0>:ud   4:w               {I@4}
        shr (8|M0)               acc2.0<1>:ud  r81.0<1;1,0>:ud   4:w               {I@4}
        sync.nop                             null                             {Compacted,$14.src}
        mov (8|M0)               r82.0<1>:d    r79.0<1;1,0>:uw                  {$1.dst}
        and (8|M0)               r85.0<1>:d    r74.0<1;1,0>:d    252645135:d              
        send.slm (8|M0)          r105     r84     null:0  0x0            0x02100500           {A@6,$5} // wr:1+0, rd:1; load.slm.d32.a32
        bfn.0xEA (8|M0)          r89.0<1>:ud   acc0.0<1;0>:ud    r87.0<1;0>:ud     r6.2<0>:ud       // s0|s1&s2
        shr (8|M0)               r82.0<1>:ud   r82.0<1;1,0>:ud   r3.4<0;1,0>:d    {I@3}
        shr (8|M0)               acc0.0<1>:ud  r85.0<1;1,0>:ud   4:w               {I@3}
        bfn.0xEA (8|M0)          r84.0<1>:ud   acc2.0<1;0>:ud    r86.0<1;0>:ud     r6.2<0>:ud       {$5.src} // s0|s1&s2
        shr (8|M0)               r83.0<1>:ud   r75.0<1;1,0>:ud   4:w               {$3.dst}
        shr (8|M0)               r120.0<1>:ud  r89.0<1;1,0>:ud   14:w               {I@5}
        shl (8|M0)               r82.0<1>:d    r82.0<1;1,0>:d    4:w               {Compacted,I@5}
        bfn.0xEA (8|M0)          r85.0<1>:ud   acc0.0<1;0>:ud    r74.0<1;0>:ud     r6.2<0>:ud       // s0|s1&s2
        shr (8|M0)               r117.0<1>:ud  r84.0<1;1,0>:ud   14:w               {I@5}
        and (8|M0)               r115.0<1>:d   r83.0<1;1,0>:d    252645135:d               {I@5}
        shr (8|M0)               acc0.0<1>:ud  r80.0<1;1,0>:ud   r3.5<0;1,0>:d    {$4.dst}
        shl (8|M0)               r124.0<1>:d   r90.0<1;1,0>:d    2:w               {Compacted}
        and (8|M0)               r120.0<1>:d   r120.0<1;1,0>:d   1020:w               {Compacted,I@7}
        and (8|M0)               r82.0<1>:d    r82.0<1;1,0>:d    48:w               {Compacted,I@7}
        shl (8|M0)               r119.0<1>:d   r85.0<1;1,0>:d    2:w               {Compacted,I@7}
        and (8|M0)               r117.0<1>:d   r117.0<1;1,0>:d   1020:w               {Compacted,I@7}
        shr (8|M0)               acc2.0<1>:ud  r115.0<1;1,0>:ud  4:w               {I@7}
        send.slm (8|M0)          r100     r120    null:0  0x0            0x02100500           {A@5,$7} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r102     r117    null:0  0x0            0x02100500           {A@2,$10} // wr:1+0, rd:1; load.slm.d32.a32
        and (8|M0)               r116.0<1>:d   r116.0<1;1,0>:d   1020:w               {Compacted}
        and (8|M0)               r124.0<1>:d   r124.0<1;1,0>:d   1020:w               {Compacted}
        bfn.0xF8 (8|M0)          r82.0<1>:ud   acc0.0<1;0>:ud    r127.7<0;0>:ud    r82.0<1>:ud      // s0&s1|s2
        and (8|M0)               r119.0<1>:d   r119.0<1;1,0>:d   1020:w               {Compacted}
        bfn.0xEA (8|M0)          r120.0<1>:ud  acc2.0<1;0>:ud    r83.0<1;0>:ud     r6.2<0>:ud       {$7.src} // s0|s1&s2
        shr (8|M0)               r117.0<1>:ud  r76.0<1;1,0>:ud   4:w               {$10.src}
        send.slm (8|M0)          r103     r116    null:0  0x0            0x02100500           {A@6,$11} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r97      r124    null:0  0x0            0x02100500           {A@5,$2} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r109     r119    null:0  0x0            0x02100500           {A@3,$1} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r82.0<1>:d    r82.0<1;1,0>:d    -32:w               {Compacted}
        sync.nop                             null                             {Compacted,$11.src}
        shr (8|M0)               r116.0<1>:ud  r120.0<1;1,0>:ud  14:w               {I@3}
        sync.nop                             null                             {Compacted,$2.src}
        and (8|M0)               r124.0<1>:d   r117.0<1;1,0>:d   252645135:d               {I@3}
        shl (8|M0)               r119.0<1>:d   r120.0<1;1,0>:d   2:w               {Compacted,$1.src}
        shr (8|M0)               r122.0<1>:ud  r91.0<1;1,0>:ud   14:w              
        mov (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:hf                  
        shl (8|M0)               r118.0<1>:d   r84.0<1;1,0>:d    2:w               {Compacted}
        mov (8|M0)               r71.0<1>:f    r82.0<1;1,0>:d                   {Compacted,I@6}
        and (8|M0)               r116.0<1>:d   r116.0<1;1,0>:d   1020:w               {Compacted,I@5}
        shr (8|M0)               acc2.0<1>:ud  r124.0<1;1,0>:ud  4:w               {I@5}
        and (8|M0)               r119.0<1>:d   r119.0<1;1,0>:d   1020:w               {Compacted,I@5}
        send.slm (8|M0)          r80      r116    null:0  0x0            0x02100500           {A@3,$4} // wr:1+0, rd:1; load.slm.d32.a32
        and (8|M0)               r113.0<1>:d   r76.0<1;1,0>:d    252645135:d              
        and (8|M0)               r122.0<1>:d   r122.0<1;1,0>:d   1020:w               {Compacted}
        and (8|M0)               r118.0<1>:d   r118.0<1;1,0>:d   1020:w               {Compacted}
        mul (8|M0)               r3.0<1>:f     acc0.0<1;1,0>:f   r71.0<1;1,0>:f   {Compacted,F@1}
        send.slm (8|M0)          r79      r119    null:0  0x0            0x02100500           {A@4,$6} // wr:1+0, rd:1; load.slm.d32.a32
        shr (8|M0)               r116.0<1>:ud  r77.0<1;1,0>:ud   4:w               {$4.src}
        bfn.0xEA (8|M0)          r119.0<1>:ud  acc2.0<1;0>:ud    r117.0<1;0>:ud    r6.2<0>:ud       {$6.src} // s0|s1&s2
        send.slm (8|M0)          r96      r122    null:0  0x0            0x02100500           {A@4,$8} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r101     r118    null:0  0x0            0x02100500           {A@3,$9} // wr:1+0, rd:1; load.slm.d32.a32
        shl (8|M0)               r123.0<1>:d   r89.0<1;1,0>:d    2:w               {Compacted}
        and (8|M0)               r84.0<1>:d    r75.0<1;1,0>:d    252645135:d              
        shr (8|M0)               acc0.0<1>:ud  r113.0<1;1,0>:ud  4:w               {F@1}
        shr (8|M0)               r115.0<1>:ud  r119.0<1;1,0>:ud  14:w               {I@4}
        and (8|M0)               r122.0<1>:d   r116.0<1;1,0>:d   252645135:d               {$8.src}
        shl (8|M0)               r118.0<1>:d   r119.0<1;1,0>:d   2:w               {Compacted,$9.src}
        and (8|M0)               r111.0<1>:d   r78.0<1;1,0>:d    252645135:d              
        and (8|M0)               r123.0<1>:d   r123.0<1;1,0>:d   1020:w               {Compacted,I@7}
        shr (8|M0)               r84.0<1>:ud   r84.0<1;1,0>:ud   4:w               {I@7}
        bfn.0xEA (8|M0)          r113.0<1>:ud  acc0.0<1;0>:ud    r76.0<1;0>:ud     r6.2<0>:ud       // s0|s1&s2
        and (8|M0)               r115.0<1>:d   r115.0<1;1,0>:d   1020:w               {Compacted,I@7}
        shr (8|M0)               acc0.0<1>:ud  r122.0<1;1,0>:ud  4:w               {I@7}
        and (8|M0)               r118.0<1>:d   r118.0<1;1,0>:d   1020:w               {Compacted,I@7}
        send.slm (8|M0)          r99      r123    null:0  0x0            0x02100500           {A@6,$3} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r82      r115    null:0  0x0            0x02100500           {A@3,$12} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r81      r118    null:0  0x0            0x02100500           {A@1,$15} // wr:1+0, rd:1; load.slm.d32.a32
        shr (8|M0)               acc2.0<1>:ud  r111.0<1;1,0>:ud  4:w              
        bfn.0xEA (8|M0)          r84.0<1>:ud   r84.0<1;0>:ud     r75.0<1;0>:ud     r6.2<0>:ud       // s0|s1&s2
        shl (8|M0)               r123.0<1>:d   r113.0<1;1,0>:d   2:w               {Compacted,$3.src}
        shr (8|M0)               r115.0<1>:ud  r78.0<1;1,0>:ud   4:w               {$12.src}
        bfn.0xEA (8|M0)          r118.0<1>:ud  acc0.0<1;0>:ud    r116.0<1;0>:ud    r6.2<0>:ud       {$15.src} // s0|s1&s2
        shr (8|M0)               r113.0<1>:ud  r113.0<1;1,0>:ud  14:w              
        bfn.0xEA (8|M0)          r111.0<1>:ud  acc2.0<1;0>:ud    r78.0<1;0>:ud     r6.2<0>:ud       // s0|s1&s2
        shl (8|M0)               r126.0<1>:d   r84.0<1;1,0>:d    2:w               {Compacted,I@6}
        and (8|M0)               r120.0<1>:d   r115.0<1;1,0>:d   252645135:d               {I@5}
        shr (8|M0)               r114.0<1>:ud  r118.0<1;1,0>:ud  14:w               {I@5}
        and (8|M0)               r113.0<1>:d   r113.0<1;1,0>:d   1020:w               {Compacted,I@5}
        shr (8|M0)               r84.0<1>:ud   r84.0<1;1,0>:ud   14:w              
        shr (8|M0)               r121.0<1>:ud  r90.0<1;1,0>:ud   14:w              
        send.slm (8|M0)          r90      r113    null:0  0x0            0x02100500           {A@1,$0} // wr:1+0, rd:1; load.slm.d32.a32
        shr (8|M0)               acc0.0<1>:ud  r120.0<1;1,0>:ud  4:w              
        and (8|M0)               r114.0<1>:d   r114.0<1;1,0>:d   1020:w               {Compacted}
        and (8|M0)               r84.0<1>:d    r84.0<1;1,0>:d    1020:w               {Compacted}
        shl (8|M0)               r113.0<1>:d   r111.0<1;1,0>:d   2:w               {Compacted,$0.src}
        shr (8|M0)               r111.0<1>:ud  r111.0<1;1,0>:ud  14:w              
        send.slm (8|M0)          r88      r84     null:0  0x0            0x02100500           {A@3,$13} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r84      r114    null:0  0x0            0x02100500           {$14} // wr:1+0, rd:1; load.slm.d32.a32
        and (8|M0)               r111.0<1>:d   r111.0<1;1,0>:d   1020:w               {Compacted,I@1}
        bfn.0xEA (8|M0)          r114.0<1>:ud  acc0.0<1;0>:ud    r115.0<1;0>:ud    r6.2<0>:ud       {$14.src} // s0|s1&s2
        send.slm (8|M0)          r94      r111    null:0  0x0            0x02100500           {A@2,$5} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$5.src}
        shr (8|M0)               r111.0<1>:ud  r114.0<1;1,0>:ud  14:w               {I@1}
        and (8|M0)               r112.0<1>:d   r77.0<1;1,0>:d    252645135:d              
        and (8|M0)               r111.0<1>:d   r111.0<1;1,0>:d   1020:w               {Compacted,I@2}
        shr (8|M0)               acc0.0<1>:ud  r112.0<1;1,0>:ud  4:w               {I@2}
        send.slm (8|M0)          r86      r111    null:0  0x0            0x02100500           {A@2,$7} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$7.src}
(W)     mov (1|M0)               r111.0<1>:ud  r1.2<0;1,0>:ud
        sync.nop                             null                             {I@1}
(W)     shl (1|M0)               r127.6<1>:d   r127.0<0;1,0>:d   9:w               {Compacted}
        and (8|M0)               r121.0<1>:d   r121.0<1;1,0>:d   1020:w               {Compacted}
        bfn.0xEA (8|M0)          r112.0<1>:ud  acc0.0<1;0>:ud    r77.0<1;0>:ud     r6.2<0>:ud       // s0|s1&s2
        send.slm (8|M0)          r98      r121    null:0  0x0            0x02100500           {A@2,$11} // wr:1+0, rd:1; load.slm.d32.a32
(W)     mov (1|M0)               a0.0<1>:ud    r6.0<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$11.src}
        shl (8|M0)               r121.0<1>:d   r112.0<1;1,0>:d   2:w               {Compacted,I@2}
        shl (8|M0)               r125.0<1>:d   r91.0<1;1,0>:d    2:w               {Compacted}
        and (8|M0)               r121.0<1>:d   r121.0<1;1,0>:d   1020:w               {Compacted,I@2}
        and (8|M0)               r123.0<1>:d   r123.0<1;1,0>:d   1020:w               {Compacted}
        send.slm (8|M0)          r91      r121    null:0  0x0            0x02100500           {A@2,$2} // wr:1+0, rd:1; load.slm.d32.a32
        and (8|M0)               r126.0<1>:d   r126.0<1;1,0>:d   1020:w               {Compacted}
        and (8|M0)               r125.0<1>:d   r125.0<1;1,0>:d   1020:w               {Compacted}
        send.slm (8|M0)          r89      r123    null:0  0x0            0x02100500           {A@3,$1} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r87      r126    null:0  0x0            0x02100500           {A@2,$4} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r95      r125    null:0  0x0            0x02100500           {A@1,$6} // wr:1+0, rd:1; load.slm.d32.a32
        shr (8|M0)               r112.0<1>:ud  r112.0<1;1,0>:ud  14:w              
        shr (8|M0)               r85.0<1>:ud   r85.0<1;1,0>:ud   14:w              
        and (8|M0)               r112.0<1>:d   r112.0<1;1,0>:d   1020:w               {Compacted,I@2}
        shl (8|M0)               r117.0<1>:d   r118.0<1;1,0>:d   2:w               {Compacted}
        send.slm (8|M0)          r92      r112    null:0  0x0            0x02100500           {A@2,$8} // wr:1+0, rd:1; load.slm.d32.a32
        shl (8|M0)               r112.0<1>:d   r114.0<1;1,0>:d   2:w               {Compacted,$8.src}
        and (8|M0)               r113.0<1>:d   r113.0<1;1,0>:d   1020:w               {Compacted}
        and (8|M0)               r85.0<1>:d    r85.0<1;1,0>:d    1020:w               {Compacted}
        and (8|M0)               r112.0<1>:d   r112.0<1;1,0>:d   1020:w               {Compacted,I@3}
        send.slm (8|M0)          r93      r113    null:0  0x0            0x02100500           {A@3,$9} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r110     r85     null:0  0x0            0x02100500           {A@2,$3} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r85      r112    null:0  0x0            0x02100500           {A@1,$12} // wr:1+0, rd:1; load.slm.d32.a32
        and (8|M0)               r117.0<1>:d   r117.0<1;1,0>:d   1020:w               {Compacted}
        send.slm (8|M0)          r83      r117    null:0  0x0            0x02100500           {A@1,$15} // wr:1+0, rd:1; load.slm.d32.a32
(W)     shl (1|M0)               r127.5<1>:d   r111.0<0;1,0>:d   2:w               {Compacted,$10.dst}
(W)     add (1|M0)               r6.4<1>:d     r127.5<0;1,0>:d   r127.6<0;1,0>:d  {I@1}
(W)     mov (1|M0)               r71.0<1>:ud   r6.4<0;1,0>:ud                   {I@1}
        sync.nop                             null                             {Compacted,$2.src}
(W)     send.ugm (1|M0)          r119     r71     null:0  a0.0        0x2240E500           {ExBSO,A@1,$0} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     add (1|M0)               r71.0<1>:ud   r71.0<0;1,0>:ud   0x80:uw              {$0.src}
        sync.allrd                           ($1,$4,$6)                
(W)     send.ugm (1|M0)          r123     r71     null:0  a0.0        0x2240E500           {ExBSO,A@1,$13} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     add3 (1|M0)              r71.0<1>:d    r127.5<0;0>:d     r127.6<0;0>:d     256:w               {$13.src}
        sync.allrd                           ($9,$12)                
(W)     send.ugm (1|M0)          r111     r71     null:0  a0.0        0x2240E500           {ExBSO,A@1,$14} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     add (1|M0)               r71.0<1>:ud   r71.0<0;1,0>:ud   0x80:uw              {$14.src}
        sync.nop                             null                             {Compacted,$15.src}
(W)     send.ugm (1|M0)          r115     r71     null:0  a0.0        0x2240E500           {ExBSO,A@1,$5} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        sync.allwr                           ($0,$1,$5,$11,$13,$14,$15)                
        dpas.8x8 (8|M0)          r71:f         null:f            r103:hf           r119.0:hf        {$3}
        sync.allwr                           ($2,$3,$6,$7,$8,$9,$10)                
        dpas.8x8 (8|M0)          r71:f         r71:f             r95:hf            r111.0:hf        {$11}
        mad (8|M0)               r23.0<1>:f    r23.0<1;0>:f      r4.0<1;0>:f       r71.0<1>:f       {Compacted,$11.dst}
        mad (8|M0)               r24.0<1>:f    r24.0<1;0>:f      r4.0<1;0>:f       r72.0<1>:f       {Compacted}
        mad (8|M0)               r25.0<1>:f    r25.0<1;0>:f      r4.0<1;0>:f       r73.0<1>:f       {Compacted}
        mad (8|M0)               r26.0<1>:f    r26.0<1;0>:f      r4.0<1;0>:f       r74.0<1>:f       {Compacted}
        mad (8|M0)               r27.0<1>:f    r27.0<1;0>:f      r4.0<1;0>:f       r75.0<1>:f       {Compacted}
        mad (8|M0)               r28.0<1>:f    r28.0<1;0>:f      r4.0<1;0>:f       r76.0<1>:f       {Compacted}
        mad (8|M0)               r29.0<1>:f    r29.0<1;0>:f      r4.0<1;0>:f       r77.0<1>:f       {Compacted}
        mad (8|M0)               r30.0<1>:f    r30.0<1;0>:f      r4.0<1;0>:f       r78.0<1>:f       {Compacted}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$4.dst}
        dpas.8x8 (8|M0)          r71:f         null:f            r87:hf            r119.0:hf        {$2}
        sync.nop                             null                             {Compacted,$2.dst}
        dpas.8x8 (8|M0)          r71:f         r71:f             r79:hf            r111.0:hf        {$12}
        mad (8|M0)               r31.0<1>:f    r31.0<1;0>:f      r3.0<1;0>:f       r71.0<1>:f       {Compacted,$12.dst}
        mad (8|M0)               r32.0<1>:f    r32.0<1;0>:f      r3.0<1;0>:f       r72.0<1>:f       {Compacted}
        mad (8|M0)               r33.0<1>:f    r33.0<1;0>:f      r3.0<1;0>:f       r73.0<1>:f       {Compacted}
        mad (8|M0)               r34.0<1>:f    r34.0<1;0>:f      r3.0<1;0>:f       r74.0<1>:f       {Compacted}
        mad (8|M0)               r35.0<1>:f    r35.0<1;0>:f      r3.0<1;0>:f       r75.0<1>:f       {Compacted}
        mad (8|M0)               r36.0<1>:f    r36.0<1;0>:f      r3.0<1;0>:f       r76.0<1>:f       {Compacted}
        mad (8|M0)               r37.0<1>:f    r37.0<1;0>:f      r3.0<1;0>:f       r77.0<1>:f       {Compacted}
        mad (8|M0)               r38.0<1>:f    r38.0<1;0>:f      r3.0<1;0>:f       r78.0<1>:f       {Compacted}
(~f1.0) goto (8|M0)                          L8504                  L8504                
L7272:
(W)     mov (1|M0)               r71.0<1>:ud   r1.5<0;1,0>:ud                   {A@7}
        sync.nop                             null                             {I@1}
(W)     mov (1|M0)               a0.0<1>:ud    r6.0<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r117.0<1>:d   r6.4<0;1,0>:d     r71.0<0;1,0>:d   {Compacted,$0.dst}
(W)     add3 (1|M0)              r71.0<1>:d    r6.4<0;0>:d       r71.0<0;0>:d      256:w              
(W)     add (1|M0)               r74.0<1>:ud   r117.0<0;1,0>:ud  0x80:uw              {A@2}
(W)     send.ugm (1|M0)          r119     r117    null:0  a0.0        0x2240E500           {ExBSO,$13} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r123     r74     null:0  a0.0        0x2240E500           {ExBSO,A@1,$14} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r111     r71     null:0  a0.0        0x2240E500           {ExBSO,$15} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     add (1|M0)               r71.0<1>:ud   r71.0<0;1,0>:ud   0x80:uw              {$15.src}
        sync.nop                             null                             {Compacted,$13.src}
(W)     send.ugm (1|M0)          r115     r71     null:0  a0.0        0x2240E500           {ExBSO,A@1,$0} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$14.dst}
        sync.nop                             null                             {Compacted,$0.src}
        dpas.8x8 (8|M0)          r71:f         null:f            r103:hf           r119.0:hf        {$13}
        sync.allwr                           ($0,$13)                
        dpas.8x8 (8|M0)          r71:f         r71:f             r95:hf            r111.0:hf        {$15}
        mad (8|M0)               r15.0<1>:f    r15.0<1;0>:f      r4.0<1;0>:f       r71.0<1>:f       {Compacted,$15.dst}
        mad (8|M0)               r16.0<1>:f    r16.0<1;0>:f      r4.0<1;0>:f       r72.0<1>:f       {Compacted}
        mad (8|M0)               r17.0<1>:f    r17.0<1;0>:f      r4.0<1;0>:f       r73.0<1>:f       {Compacted}
        mad (8|M0)               r18.0<1>:f    r18.0<1;0>:f      r4.0<1;0>:f       r74.0<1>:f       {Compacted}
        mad (8|M0)               r19.0<1>:f    r19.0<1;0>:f      r4.0<1;0>:f       r75.0<1>:f       {Compacted}
        mad (8|M0)               r20.0<1>:f    r20.0<1;0>:f      r4.0<1;0>:f       r76.0<1>:f       {Compacted}
        mad (8|M0)               r21.0<1>:f    r21.0<1;0>:f      r4.0<1;0>:f       r77.0<1>:f       {Compacted}
        mad (8|M0)               r22.0<1>:f    r22.0<1;0>:f      r4.0<1;0>:f       r78.0<1>:f       {Compacted}
        sync.nop                             null                             {Compacted,A@1}
        dpas.8x8 (8|M0)          r71:f         null:f            r87:hf            r119.0:hf        {$14}
        dpas.8x8 (8|M0)          r71:f         r71:f             r79:hf            r111.0:hf        {$14}
        mad (8|M0)               r7.0<1>:f     r7.0<1;0>:f       r3.0<1;0>:f       r71.0<1>:f       {Compacted,$14.dst}
        mad (8|M0)               r8.0<1>:f     r8.0<1;0>:f       r3.0<1;0>:f       r72.0<1>:f       {Compacted}
        mad (8|M0)               r9.0<1>:f     r9.0<1;0>:f       r3.0<1;0>:f       r73.0<1>:f       {Compacted}
        mad (8|M0)               r10.0<1>:f    r10.0<1;0>:f      r3.0<1;0>:f       r74.0<1>:f       {Compacted}
        mad (8|M0)               r11.0<1>:f    r11.0<1;0>:f      r3.0<1;0>:f       r75.0<1>:f       {Compacted}
        mad (8|M0)               r12.0<1>:f    r12.0<1;0>:f      r3.0<1;0>:f       r76.0<1>:f       {Compacted}
        mad (8|M0)               r13.0<1>:f    r13.0<1;0>:f      r3.0<1;0>:f       r77.0<1>:f       {Compacted}
        mad (8|M0)               r14.0<1>:f    r14.0<1;0>:f      r3.0<1;0>:f       r78.0<1>:f       {Compacted}
(~f0.1) goto (8|M0)                          L8504                  L8504                
L7688:
(W)     mov (1|M0)               r71.0<1>:ud   r1.6<0;1,0>:ud                   {A@7}
        sync.nop                             null                             {I@1}
(W)     mov (1|M0)               a0.0<1>:ud    r6.0<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r116.0<1>:d   r6.4<0;1,0>:d     r71.0<0;1,0>:d   {Compacted,$15.dst}
(W)     add3 (1|M0)              r71.0<1>:d    r6.4<0;0>:d       r71.0<0;0>:d      256:w              
(W)     add (1|M0)               r73.0<1>:ud   r116.0<0;1,0>:ud  0x80:uw              {A@2}
(W)     send.ugm (1|M0)          r119     r116    null:0  a0.0        0x2240E500           {ExBSO,$0} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r123     r73     null:0  a0.0        0x2240E500           {ExBSO,A@1,$13} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r111     r71     null:0  a0.0        0x2240E500           {ExBSO,$14} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     add (1|M0)               r71.0<1>:ud   r71.0<0;1,0>:ud   0x80:uw              {$14.src}
        sync.nop                             null                             {Compacted,$0.src}
(W)     send.ugm (1|M0)          r115     r71     null:0  a0.0        0x2240E500           {ExBSO,A@1,$15} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$13.dst}
        sync.nop                             null                             {Compacted,$15.src}
        dpas.8x8 (8|M0)          r71:f         null:f            r103:hf           r119.0:hf        {$0}
        sync.allwr                           ($0,$15)                
        dpas.8x8 (8|M0)          r71:f         r71:f             r95:hf            r111.0:hf        {$14}
        mad (8|M0)               r39.0<1>:f    r39.0<1;0>:f      r4.0<1;0>:f       r71.0<1>:f       {Compacted,$14.dst}
        mad (8|M0)               r40.0<1>:f    r40.0<1;0>:f      r4.0<1;0>:f       r72.0<1>:f       {Compacted}
        mad (8|M0)               r41.0<1>:f    r41.0<1;0>:f      r4.0<1;0>:f       r73.0<1>:f       {Compacted}
        mad (8|M0)               r42.0<1>:f    r42.0<1;0>:f      r4.0<1;0>:f       r74.0<1>:f       {Compacted}
        mad (8|M0)               r43.0<1>:f    r43.0<1;0>:f      r4.0<1;0>:f       r75.0<1>:f       {Compacted}
        mad (8|M0)               r44.0<1>:f    r44.0<1;0>:f      r4.0<1;0>:f       r76.0<1>:f       {Compacted}
        mad (8|M0)               r45.0<1>:f    r45.0<1;0>:f      r4.0<1;0>:f       r77.0<1>:f       {Compacted}
        mad (8|M0)               r46.0<1>:f    r46.0<1;0>:f      r4.0<1;0>:f       r78.0<1>:f       {Compacted}
        sync.nop                             null                             {Compacted,A@1}
        dpas.8x8 (8|M0)          r71:f         null:f            r87:hf            r119.0:hf        {$13}
        dpas.8x8 (8|M0)          r71:f         r71:f             r79:hf            r111.0:hf        {$13}
        mad (8|M0)               r47.0<1>:f    r47.0<1;0>:f      r3.0<1;0>:f       r71.0<1>:f       {Compacted,$13.dst}
        mad (8|M0)               r48.0<1>:f    r48.0<1;0>:f      r3.0<1;0>:f       r72.0<1>:f       {Compacted}
        mad (8|M0)               r49.0<1>:f    r49.0<1;0>:f      r3.0<1;0>:f       r73.0<1>:f       {Compacted}
        mad (8|M0)               r50.0<1>:f    r50.0<1;0>:f      r3.0<1;0>:f       r74.0<1>:f       {Compacted}
        mad (8|M0)               r51.0<1>:f    r51.0<1;0>:f      r3.0<1;0>:f       r75.0<1>:f       {Compacted}
        mad (8|M0)               r52.0<1>:f    r52.0<1;0>:f      r3.0<1;0>:f       r76.0<1>:f       {Compacted}
        mad (8|M0)               r53.0<1>:f    r53.0<1;0>:f      r3.0<1;0>:f       r77.0<1>:f       {Compacted}
        mad (8|M0)               r54.0<1>:f    r54.0<1;0>:f      r3.0<1;0>:f       r78.0<1>:f       {Compacted}
(~f0.0) goto (8|M0)                          L8504                  L8504                
L8104:
(W)     mov (1|M0)               r71.0<1>:ud   r1.7<0;1,0>:ud                   {A@7}
        sync.nop                             null                             {I@1}
(W)     mov (1|M0)               a0.0<1>:ud    r6.0<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r115.0<1>:d   r6.4<0;1,0>:d     r71.0<0;1,0>:d   {Compacted,$14.dst}
(W)     add3 (1|M0)              r71.0<1>:d    r6.4<0;0>:d       r71.0<0;0>:d      256:w              
(W)     add (1|M0)               r72.0<1>:ud   r115.0<0;1,0>:ud  0x80:uw              {A@2}
(W)     send.ugm (1|M0)          r119     r115    null:0  a0.0        0x2240E500           {ExBSO,$15} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r123     r72     null:0  a0.0        0x2240E500           {ExBSO,A@1,$0} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r111     r71     null:0  a0.0        0x2240E500           {ExBSO,$13} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     add (1|M0)               r71.0<1>:ud   r71.0<0;1,0>:ud   0x80:uw              {$13.src}
        sync.nop                             null                             {Compacted,$15.src}
(W)     send.ugm (1|M0)          r115     r71     null:0  a0.0        0x2240E500           {ExBSO,A@1,$14} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
        sync.nop                             null                             {Compacted,$14.src}
        dpas.8x8 (8|M0)          r71:f         null:f            r103:hf           r119.0:hf        {$15}
        sync.allwr                           ($14,$15)                
        dpas.8x8 (8|M0)          r71:f         r71:f             r95:hf            r111.0:hf        {$13}
        mad (8|M0)               r55.0<1>:f    r55.0<1;0>:f      r4.0<1;0>:f       r71.0<1>:f       {Compacted,$13.dst}
        mad (8|M0)               r56.0<1>:f    r56.0<1;0>:f      r4.0<1;0>:f       r72.0<1>:f       {Compacted}
        mad (8|M0)               r57.0<1>:f    r57.0<1;0>:f      r4.0<1;0>:f       r73.0<1>:f       {Compacted}
        mad (8|M0)               r58.0<1>:f    r58.0<1;0>:f      r4.0<1;0>:f       r74.0<1>:f       {Compacted}
        mad (8|M0)               r59.0<1>:f    r59.0<1;0>:f      r4.0<1;0>:f       r75.0<1>:f       {Compacted}
        mad (8|M0)               r60.0<1>:f    r60.0<1;0>:f      r4.0<1;0>:f       r76.0<1>:f       {Compacted}
        mad (8|M0)               r61.0<1>:f    r61.0<1;0>:f      r4.0<1;0>:f       r77.0<1>:f       {Compacted}
        mad (8|M0)               r62.0<1>:f    r62.0<1;0>:f      r4.0<1;0>:f       r78.0<1>:f       {Compacted}
        sync.nop                             null                             {Compacted,A@1}
        dpas.8x8 (8|M0)          r71:f         null:f            r87:hf            r119.0:hf        {$0}
        dpas.8x8 (8|M0)          r71:f         r71:f             r79:hf            r111.0:hf        {$0}
        mad (8|M0)               r63.0<1>:f    r63.0<1;0>:f      r3.0<1;0>:f       r71.0<1>:f       {Compacted,$0.dst}
        mad (8|M0)               r64.0<1>:f    r64.0<1;0>:f      r3.0<1;0>:f       r72.0<1>:f       {Compacted}
        mad (8|M0)               r65.0<1>:f    r65.0<1;0>:f      r3.0<1;0>:f       r73.0<1>:f       {Compacted}
        mad (8|M0)               r66.0<1>:f    r66.0<1;0>:f      r3.0<1;0>:f       r74.0<1>:f       {Compacted}
        mad (8|M0)               r67.0<1>:f    r67.0<1;0>:f      r3.0<1;0>:f       r75.0<1>:f       {Compacted}
        mad (8|M0)               r68.0<1>:f    r68.0<1;0>:f      r3.0<1;0>:f       r76.0<1>:f       {Compacted}
        mad (8|M0)               r69.0<1>:f    r69.0<1;0>:f      r3.0<1;0>:f       r77.0<1>:f       {Compacted}
        mad (8|M0)               r70.0<1>:f    r70.0<1;0>:f      r3.0<1;0>:f       r78.0<1>:f       {Compacted}
L8504:
        join (8|M0)                          L8600                                
L8520:
        sync.nop                             null                             {Compacted,F@1}
        sync.nop                             null                             {Compacted,$3.dst}
(W)     mov (1|M0)               r78.0<1>:ud   r1.1<0;1,0>:ud
        sync.nop                             null                             {I@1}
(W)     add (1|M0)               r127.0<1>:d   r127.0<0;1,0>:d   1:w               {Compacted}
        sync.nop                             null                             {Compacted,$13.dst}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r127.0<0;1,0>:ud  r78.0<0;1,0>:ud  {I@1}
(f1.1)  goto.b (8|M0)                        L8600                  L3912                
L8600:
        join (8|M0)                          L17032                                
L8616:
        sync.nop                             null                             {Compacted,$3.dst}
(W)     mov (1|M0)               r77.0<1>:ud   r1.0<0;1,0>:ud
        sync.nop                             null                             {I@1}
(W)     shr (1|M0)               r127.0<1>:ud  r77.0<0;1,0>:ud   3:w               {$14.dst}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r127.0<0;1,0>:d   0:w               {I@1}
(f1.1)  goto (8|M0)                          L17032                  L17032                
L8688:
        sync.nop                             null                             {Compacted,$12.dst}
(W)     mov (1|M0)               r71.0<1>:ud   r6.6<0;1,0>:ud
        sync.nop                             null                             {I@1}
(W)     mov (1|M0)               a0.0<1>:ud    r6.3<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r127.4<0;1,0>:d   r127.2<0;1,0>:d 
(W)     mul (1|M0)               acc0.0<1>:d   r71.0<0;1,0>:d    r5.12<0;1,0>:uw  {Compacted,$15.dst}
(W)     mach (1|M0)              r5.0<1>:d     r71.0<0;1,0>:d    r5.6<0;1,0>:d    {Compacted}
(W)     mov (8|M0)               r71.0<1>:w    0x76543210:v                              
        add3 (8|M0)              acc0.0<1>:d   r5.0<0;0>:d       r71.0<1;0>:uw     r127.2<0>:d      {I@1}
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w               {$9.dst}
        send.ugm (8|M0)          r101     r3      null:0  a0.0        0x22100500           {ExBSO,A@1,$0} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (4|M0)               r125.0<1>:f   r101.0<1;1,0>:f                  {$0.dst}
(W)     mov (4|M0)               r4.0<1>:d     r101.4<1;1,0>:d                  {$3.src}
(f1.0)  goto (8|M0)                          L10736                  L10736                
L8872:
(W)     mul (1|M0)               acc0.0<1>:d   r125.0<0;1,0>:d   r5.10<0;1,0>:uw  {Compacted,F@1}
(W)     mach (1|M0)              r71.0<1>:d    r125.0<0;1,0>:d   r5.5<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r127.3<0;1,0>:ud  0x1:uw             
(W)     add (1|M0)               r127.0<1>:d   r6.7<0;1,0>:d     r71.0<0;1,0>:d   {Compacted,I@3}
        mov (8|M0)               r85.0<1>:f    r23.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r5.0<1>:d     r127.0<0;1,0>:d   2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r5      r85:1   a0.0        0x2200B704           {ExBSO,A@1,$9} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f1.1) goto (8|M0)                          L9800                  L9800                
L8976:
(W)     mul (1|M0)               acc0.0<1>:d   r125.1<0;1,0>:d   r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r5.0<1>:d     r125.1<0;1,0>:d   r5.5<0;1,0>:d    {$9.src}
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r127.3<0;1,0>:d   2:w              
(W)     add (1|M0)               r127.0<1>:d   r6.7<0;1,0>:d     r5.0<0;1,0>:d    {Compacted,I@3}
        mov (8|M0)               r84.0<1>:f    r24.0<1;1,0>:f                   {Compacted,$1.src}
(W)     shl (1|M0)               r127.0<1>:d   r127.0<0;1,0>:d   2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r127    r84:1   a0.0        0x2200B704           {ExBSO,A@1,$12} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(f0.1)  goto (8|M0)                          L9800                  L9800                
L9096:
(W)     mul (1|M0)               acc0.0<1>:d   r125.2<0;1,0>:d   r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r5.0<1>:d     r125.2<0;1,0>:d   r5.5<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r127.3<0;1,0>:ud  0x3:uw             
        sync.nop                             null                             {Compacted,$12.src}
(W)     add (1|M0)               r127.0<1>:d   r6.7<0;1,0>:d     r5.0<0;1,0>:d    {Compacted,I@3}
        mov (8|M0)               r83.0<1>:f    r25.0<1;1,0>:f                   {Compacted,$4.src}
(W)     shl (1|M0)               r5.0<1>:d     r127.0<0;1,0>:d   2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r5      r83:1   a0.0        0x2200B704           {ExBSO,A@1,$13} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f0.0) goto (8|M0)                          L9800                  L9800                
L9224:
(W)     mul (1|M0)               acc0.0<1>:d   r125.3<0;1,0>:d   r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r5.0<1>:d     r125.3<0;1,0>:d   r5.5<0;1,0>:d    {$13.src}
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r127.3<0;1,0>:d   4:w              
(W)     add (1|M0)               r127.0<1>:d   r6.7<0;1,0>:d     r5.0<0;1,0>:d    {Compacted,I@3}
        mov (8|M0)               r82.0<1>:f    r26.0<1;1,0>:f                   {Compacted,$3.src}
(W)     shl (1|M0)               r127.0<1>:d   r127.0<0;1,0>:d   2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r127    r82:1   a0.0        0x2200B704           {ExBSO,A@1,$14} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(f1.0)  goto (8|M0)                          L9800                  L9800                
L9344:
(W)     mul (1|M0)               acc0.0<1>:d   r4.0<0;1,0>:d     r5.10<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r4.0<0;1,0>:d     r5.5<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r127.3<0;1,0>:ud  0x5:uw             
        sync.nop                             null                             {Compacted,$14.src}
(W)     add (1|M0)               r127.0<1>:d   r6.7<0;1,0>:d     r5.0<0;1,0>:d    {Compacted,I@3}
        mov (8|M0)               r81.0<1>:f    r27.0<1;1,0>:f                   {Compacted,$8.dst}
(W)     shl (1|M0)               r5.0<1>:d     r127.0<0;1,0>:d   2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r5      r81:1   a0.0        0x2200B704           {ExBSO,A@1,$15} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f0.1) goto (8|M0)                          L9800                  L9800                
L9456:
(W)     mul (1|M0)               acc0.0<1>:d   r4.1<0;1,0>:d     r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r5.0<1>:d     r4.1<0;1,0>:d     r5.5<0;1,0>:d    {$15.src}
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r127.3<0;1,0>:d   6:w              
(W)     add (1|M0)               r127.0<1>:d   r6.7<0;1,0>:d     r5.0<0;1,0>:d    {Compacted,I@3}
        mov (8|M0)               r80.0<1>:f    r28.0<1;1,0>:f                   {Compacted,$4.dst}
(W)     shl (1|M0)               r127.0<1>:d   r127.0<0;1,0>:d   2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r127    r80:1   a0.0        0x2200B704           {ExBSO,A@1,$0} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(f0.0)  goto (8|M0)                          L9800                  L9800                
L9576:
(W)     mul (1|M0)               acc0.0<1>:d   r4.2<0;1,0>:d     r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r5.0<1>:d     r4.2<0;1,0>:d     r5.5<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r127.3<0;1,0>:ud  0x7:uw             
(W)     add (1|M0)               r4.4<1>:d     r6.7<0;1,0>:d     r5.0<0;1,0>:d    {I@3}
        mov (8|M0)               r79.0<1>:f    r29.0<1;1,0>:f                   {Compacted,$1.dst}
(W)     shl (1|M0)               r5.0<1>:d     r4.4<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r5      r79:1   a0.0        0x2200B704           {ExBSO,A@1,$7} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f1.0) goto (8|M0)                          L9800                  L9800                
L9704:
(W)     mul (1|M0)               acc0.0<1>:d   r4.3<0;1,0>:d     r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r127.0<1>:d   r4.3<0;1,0>:d     r5.5<0;1,0>:d    {$0.src}
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$7.src}
(W)     add (1|M0)               r5.0<1>:d     r6.7<0;1,0>:d     r127.0<0;1,0>:d  {Compacted,I@2}
        mov (8|M0)               r78.0<1>:f    r30.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r127.0<1>:d   r5.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r127    r78:1   a0.0        0x2200B704           {ExBSO,A@1,$10} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
L9800:
        join (8|M0)                          L10736                                
L9816:
        sync.allrd                           ($7,$13,$15)                
(W)     or (1|M0)                r5.0<1>:d     r6.7<0;1,0>:d     8:w               {Compacted,$9.src}
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r4.4<1>:d     r5.0<0;1,0>:d     r71.0<0;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r77.0<1>:f    r31.0<1;1,0>:f                   {Compacted}
        sync.allrd                           ($0,$10,$12,$14)                
(W)     shl (1|M0)               r127.0<1>:d   r4.4<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r127    r77:1   a0.0        0x2200B704           {ExBSO,A@1,$1} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f1.1) goto (8|M0)                          L10736                  L10776                
L9928:
(W)     mul (1|M0)               acc0.0<1>:d   r125.1<0;1,0>:d   r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r127.0<1>:d   r125.1<0;1,0>:d   r5.5<0;1,0>:d    {$1.src}
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r127.3<0;1,0>:d   2:w              
(W)     add (1|M0)               r4.4<1>:d     r5.0<0;1,0>:d     r127.0<0;1,0>:d  {Compacted,I@3}
        mov (8|M0)               r76.0<1>:f    r32.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r127.0<1>:d   r4.4<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r127    r76:1   a0.0        0x2200B704           {ExBSO,A@1,$4} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(f0.1)  goto (8|M0)                          L10736                  L10776                
L10048:
(W)     mul (1|M0)               acc0.0<1>:d   r125.2<0;1,0>:d   r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r127.0<1>:d   r125.2<0;1,0>:d   r5.5<0;1,0>:d    {$4.src}
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r127.3<0;1,0>:ud  0x3:uw             
(W)     add (1|M0)               r4.4<1>:d     r5.0<0;1,0>:d     r127.0<0;1,0>:d  {Compacted,I@3}
        mov (8|M0)               r75.0<1>:f    r33.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r127.0<1>:d   r4.4<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r127    r75:1   a0.0        0x2200B704           {ExBSO,A@1,$6} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f0.0) goto (8|M0)                          L10736                  L10776                
L10168:
(W)     mul (1|M0)               acc0.0<1>:d   r125.3<0;1,0>:d   r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r127.0<1>:d   r125.3<0;1,0>:d   r5.5<0;1,0>:d    {$6.src}
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r127.3<0;1,0>:d   4:w              
(W)     add (1|M0)               r4.4<1>:d     r5.0<0;1,0>:d     r127.0<0;1,0>:d  {Compacted,I@3}
        mov (8|M0)               r74.0<1>:f    r34.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r127.0<1>:d   r4.4<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r127    r74:1   a0.0        0x2200B704           {ExBSO,A@1,$8} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(f1.1)  goto (8|M0)                          L10736                  L10776                
L10288:
(W)     mul (1|M0)               acc0.0<1>:d   r4.0<0;1,0>:d     r5.10<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r127.0<1>:d   r4.0<0;1,0>:d     r5.5<0;1,0>:d    {Compacted,$8.src}
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r127.3<0;1,0>:ud  0x5:uw             
(W)     add (1|M0)               r4.4<1>:d     r5.0<0;1,0>:d     r127.0<0;1,0>:d  {Compacted,I@3}
        mov (8|M0)               r73.0<1>:f    r35.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r127.0<1>:d   r4.4<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r127    r73:1   a0.0        0x2200B704           {ExBSO,A@1,$5} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f1.0) goto (8|M0)                          L10736                  L10776                
L10392:
(W)     mul (1|M0)               acc0.0<1>:d   r4.1<0;1,0>:d     r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r127.0<1>:d   r4.1<0;1,0>:d     r5.5<0;1,0>:d    {$5.src}
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r127.3<0;1,0>:d   6:w              
(W)     add (1|M0)               r4.4<1>:d     r5.0<0;1,0>:d     r127.0<0;1,0>:d  {Compacted,I@3}
        mov (8|M0)               r72.0<1>:f    r36.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r127.0<1>:d   r4.4<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r127    r72:1   a0.0        0x2200B704           {ExBSO,A@1,$3} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(f0.1)  goto (8|M0)                          L10736                  L10776                
L10512:
(W)     mul (1|M0)               acc0.0<1>:d   r4.2<0;1,0>:d     r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r127.0<1>:d   r4.2<0;1,0>:d     r5.5<0;1,0>:d    {$3.src}
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r127.3<0;1,0>:ud  0x7:uw             
(W)     add (1|M0)               r4.4<1>:d     r5.0<0;1,0>:d     r127.0<0;1,0>:d  {Compacted,I@3}
        mov (8|M0)               r71.0<1>:f    r37.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r127.0<1>:d   r4.4<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r127    r71:1   a0.0        0x2200B704           {ExBSO,A@1,$11} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f0.0) goto (8|M0)                          L10736                  L10776                
L10632:
(W)     mul (1|M0)               acc0.0<1>:d   r4.3<0;1,0>:d     r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r127.0<1>:d   r4.3<0;1,0>:d     r5.5<0;1,0>:d    {$11.src}
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r5.1<1>:d     r5.0<0;1,0>:d     r127.0<0;1,0>:d  {Compacted,I@2}
        mov (8|M0)               r23.0<1>:f    r38.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r127.0<1>:d   r5.1<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r127    r23:1   a0.0        0x2200B704           {ExBSO,A@1,$2} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
        goto (8|M0)                          L10736                  L10776                
L10736:
        join (8|M0)                          L10776                                
L10752:
        sync.allrd                           ($7,$13,$15)                
(W)     or (1|M0)                r5.0<1>:d     r6.7<0;1,0>:d     8:w               {Compacted,$9.src}
L10776:
        join (8|M0)                          L17032                                
L10792:
        sync.nop                             null                             {Compacted,$8.src}
(W)     mov (1|M0)               r74.0<1>:ud   r1.0<0;1,0>:ud
        sync.nop                             null                             {I@1}
        sync.allrd                           ($7,$13,$15)                
(W)     shr (1|M0)               r5.1<1>:ud    r74.0<0;1,0>:ud   3:w               {$9.dst}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r5.1<0;1,0>:d     1:w               {I@1}
(f1.1)  goto (8|M0)                          L17032                  L17032                
L10880:
(W)     mov (1|M0)               a0.0<1>:ud    r6.3<0;1,0>:d                    {A@1}
        add (8|M0)               r4.0<1>:d     r3.0<1;1,0>:d     32:w               {Compacted}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$10,$11,$14)                
(W)     add (1|M0)               r127.0<1>:d   r127.2<0;1,0>:d   8:w               {Compacted,$12.src}
        send.ugm (8|M0)          r99      r4      null:0  a0.0        0x22100500           {ExBSO,A@2,$13} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r127.4<0;1,0>:d   r127.0<0;1,0>:d  {I@1}
(W)     mov (4|M0)               r124.4<1>:d   r99.0<1;1,0>:d                   {$13.dst}
(W)     mov (4|M0)               r124.0<1>:d   r99.4<1;1,0>:d                  
(f1.0)  goto (8|M0)                          L12888                  L12888                
L11008:
(W)     mul (1|M0)               acc0.0<1>:d   r124.4<0;1,0>:d   r5.10<0;1,0>:uw  {I@3}
(W)     add3 (1|M0)              r5.2<1>:d     r127.4<0;0>:d     -r127.2<0;0>:d    -8:w              
(W)     mach (1|M0)              r23.0<1>:d    r124.4<0;1,0>:d   r5.5<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r5.2<0;1,0>:ud    0x1:uw              {I@3}
(W)     add (1|M0)               r5.1<1>:d     r6.7<0;1,0>:d     r23.0<0;1,0>:d   {I@3}
        mov (8|M0)               r30.0<1>:f    r15.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r127.0<1>:d   r5.1<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r127    r30:1   a0.0        0x2200B704           {ExBSO,A@1,$14} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f1.0) goto (8|M0)                          L11992                  L11992                
L11152:
(W)     mul (1|M0)               acc0.0<1>:d   r124.5<0;1,0>:d   r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r127.0<1>:d   r124.5<0;1,0>:d   r5.5<0;1,0>:d    {$14.src}
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r5.2<0;1,0>:d     2:w              
(W)     add (1|M0)               r5.1<1>:d     r6.7<0;1,0>:d     r127.0<0;1,0>:d  {I@3}
        mov (8|M0)               r29.0<1>:f    r16.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r127.0<1>:d   r5.1<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r127    r29:1   a0.0        0x2200B704           {ExBSO,A@1,$15} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(f0.1)  goto (8|M0)                          L11992                  L11992                
L11280:
(W)     mul (1|M0)               acc0.0<1>:d   r124.6<0;1,0>:d   r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r127.0<1>:d   r124.6<0;1,0>:d   r5.5<0;1,0>:d    {$15.src}
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r5.2<0;1,0>:ud    0x3:uw             
(W)     add (1|M0)               r5.1<1>:d     r6.7<0;1,0>:d     r127.0<0;1,0>:d  {I@3}
        mov (8|M0)               r28.0<1>:f    r17.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r127.0<1>:d   r5.1<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r127    r28:1   a0.0        0x2200B704           {ExBSO,A@1,$0} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f0.0) goto (8|M0)                          L11992                  L11992                
L11408:
(W)     mul (1|M0)               acc0.0<1>:d   r124.7<0;1,0>:d   r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r127.0<1>:d   r124.7<0;1,0>:d   r5.5<0;1,0>:d    {$0.src}
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r5.2<0;1,0>:d     4:w              
(W)     add (1|M0)               r5.1<1>:d     r6.7<0;1,0>:d     r127.0<0;1,0>:d  {I@3}
        mov (8|M0)               r27.0<1>:f    r18.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r127.0<1>:d   r5.1<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r127    r27:1   a0.0        0x2200B704           {ExBSO,A@1,$9} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(f1.1)  goto (8|M0)                          L11992                  L11992                
L11536:
(W)     mul (1|M0)               acc0.0<1>:d   r124.0<0;1,0>:d   r5.10<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r127.0<1>:d   r124.0<0;1,0>:d   r5.5<0;1,0>:d    {Compacted,$9.src}
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r5.2<0;1,0>:ud    0x5:uw             
(W)     add (1|M0)               r5.1<1>:d     r6.7<0;1,0>:d     r127.0<0;1,0>:d  {I@3}
        mov (8|M0)               r26.0<1>:f    r19.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r127.0<1>:d   r5.1<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r127    r26:1   a0.0        0x2200B704           {ExBSO,A@1,$12} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f0.1) goto (8|M0)                          L11992                  L11992                
L11648:
(W)     mul (1|M0)               acc0.0<1>:d   r124.1<0;1,0>:d   r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r127.0<1>:d   r124.1<0;1,0>:d   r5.5<0;1,0>:d    {$12.src}
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r5.2<0;1,0>:d     6:w              
(W)     add (1|M0)               r5.1<1>:d     r6.7<0;1,0>:d     r127.0<0;1,0>:d  {I@3}
        mov (8|M0)               r25.0<1>:f    r20.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r127.0<1>:d   r5.1<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r127    r25:1   a0.0        0x2200B704           {ExBSO,A@1,$13} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(f0.0)  goto (8|M0)                          L11992                  L11992                
L11776:
(W)     mul (1|M0)               acc0.0<1>:d   r124.2<0;1,0>:d   r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r127.0<1>:d   r124.2<0;1,0>:d   r5.5<0;1,0>:d    {$13.src}
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r5.2<0;1,0>:ud    0x7:uw             
(W)     add (1|M0)               r5.1<1>:d     r6.7<0;1,0>:d     r127.0<0;1,0>:d  {I@3}
        mov (8|M0)               r24.0<1>:f    r21.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r127.0<1>:d   r5.1<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r127    r24:1   a0.0        0x2200B704           {ExBSO,A@1,$7} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f1.1) goto (8|M0)                          L11992                  L11992                
L11904:
(W)     mul (1|M0)               acc0.0<1>:d   r124.3<0;1,0>:d   r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r127.0<1>:d   r124.3<0;1,0>:d   r5.5<0;1,0>:d    {$7.src}
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r127.0<1>:d   r6.7<0;1,0>:d     r127.0<0;1,0>:d  {Compacted,I@2}
        mov (8|M0)               r126.0<1>:f   r22.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r127.0<1>:d   r127.0<0;1,0>:d   2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r127    r126:1  a0.0        0x2200B704           {ExBSO,A@1,$10} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
L11992:
        join (8|M0)                          L12888                                
L12008:
(W)     add (1|M0)               r5.1<1>:d     r5.0<0;1,0>:d     r23.0<0;1,0>:d   {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:d                    {A@1}
        mov (8|M0)               r125.0<1>:f   r7.0<1;1,0>:f                    {Compacted}
        sync.allrd                           ($0,$7,$9,$10,$12,$13,$14,$15)                
(W)     shl (1|M0)               r127.0<1>:d   r5.1<0;1,0>:d     2:w               {Compacted,I@2}
(W)     send.ugm (1|M0)          null     r127    r125:1  a0.0        0x2200B704           {ExBSO,A@1,$1} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f1.0) goto (8|M0)                          L12888                  L12888                
L12096:
(W)     mul (1|M0)               acc0.0<1>:d   r124.5<0;1,0>:d   r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r127.0<1>:d   r124.5<0;1,0>:d   r5.5<0;1,0>:d    {$1.src}
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r5.2<0;1,0>:d     2:w              
(W)     add (1|M0)               r5.1<1>:d     r5.0<0;1,0>:d     r127.0<0;1,0>:d  {Compacted,I@3}
        mov (8|M0)               r123.0<1>:f   r8.0<1;1,0>:f                    {Compacted}
(W)     shl (1|M0)               r127.0<1>:d   r5.1<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r127    r123:1  a0.0        0x2200B704           {ExBSO,A@1,$4} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(f1.0)  goto (8|M0)                          L12888                  L12888                
L12216:
(W)     mul (1|M0)               acc0.0<1>:d   r124.6<0;1,0>:d   r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r127.0<1>:d   r124.6<0;1,0>:d   r5.5<0;1,0>:d    {$4.src}
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r5.2<0;1,0>:ud    0x3:uw             
(W)     add (1|M0)               r5.1<1>:d     r5.0<0;1,0>:d     r127.0<0;1,0>:d  {Compacted,I@3}
        mov (8|M0)               r122.0<1>:f   r9.0<1;1,0>:f                    {Compacted}
(W)     shl (1|M0)               r127.0<1>:d   r5.1<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r127    r122:1  a0.0        0x2200B704           {ExBSO,A@1,$6} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f0.1) goto (8|M0)                          L12888                  L12888                
L12336:
(W)     mul (1|M0)               acc0.0<1>:d   r124.7<0;1,0>:d   r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r127.0<1>:d   r124.7<0;1,0>:d   r5.5<0;1,0>:d    {$6.src}
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r5.2<0;1,0>:d     4:w              
(W)     add (1|M0)               r5.1<1>:d     r5.0<0;1,0>:d     r127.0<0;1,0>:d  {Compacted,I@3}
        mov (8|M0)               r121.0<1>:f   r10.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r127.0<1>:d   r5.1<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r127    r121:1  a0.0        0x2200B704           {ExBSO,A@1,$8} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(f0.0)  goto (8|M0)                          L12888                  L12888                
L12456:
(W)     mul (1|M0)               acc0.0<1>:d   r124.0<0;1,0>:d   r5.10<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r127.0<1>:d   r124.0<0;1,0>:d   r5.5<0;1,0>:d    {Compacted,$8.src}
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r5.2<0;1,0>:ud    0x5:uw             
(W)     add (1|M0)               r5.1<1>:d     r5.0<0;1,0>:d     r127.0<0;1,0>:d  {Compacted,I@3}
        mov (8|M0)               r120.0<1>:f   r11.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r127.0<1>:d   r5.1<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r127    r120:1  a0.0        0x2200B704           {ExBSO,A@1,$5} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f1.1) goto (8|M0)                          L12888                  L12888                
L12560:
(W)     mul (1|M0)               acc0.0<1>:d   r124.1<0;1,0>:d   r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r127.0<1>:d   r124.1<0;1,0>:d   r5.5<0;1,0>:d    {$5.src}
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r5.2<0;1,0>:d     6:w              
(W)     add (1|M0)               r5.1<1>:d     r5.0<0;1,0>:d     r127.0<0;1,0>:d  {Compacted,I@3}
        mov (8|M0)               r119.0<1>:f   r12.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r127.0<1>:d   r5.1<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r127    r119:1  a0.0        0x2200B704           {ExBSO,A@1,$3} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(f1.0)  goto (8|M0)                          L12888                  L12888                
L12680:
(W)     mul (1|M0)               acc0.0<1>:d   r124.2<0;1,0>:d   r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r127.0<1>:d   r124.2<0;1,0>:d   r5.5<0;1,0>:d    {$3.src}
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r5.2<0;1,0>:ud    0x7:uw             
(W)     add (1|M0)               r5.1<1>:d     r5.0<0;1,0>:d     r127.0<0;1,0>:d  {Compacted,I@3}
        mov (8|M0)               r118.0<1>:f   r13.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r127.0<1>:d   r5.1<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r127    r118:1  a0.0        0x2200B704           {ExBSO,A@1,$11} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f0.1) goto (8|M0)                          L12888                  L12888                
L12800:
(W)     mul (1|M0)               acc0.0<1>:d   r124.3<0;1,0>:d   r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r127.0<1>:d   r124.3<0;1,0>:d   r5.5<0;1,0>:d    {$11.src}
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r5.1<1>:d     r5.0<0;1,0>:d     r127.0<0;1,0>:d  {Compacted,I@2}
        mov (8|M0)               r107.0<1>:f   r14.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r127.0<1>:d   r5.1<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r127    r107:1  a0.0        0x2200B704           {ExBSO,A@1,$2} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
L12888:
        join (8|M0)                          L17032                                
L12904:
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$15)                
(W)     add3 (1|M0)              r127.0<1>:d   r127.4<0;0>:d     -r127.2<0;0>:d    7:w               {$14.src}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r127.0<0;1,0>:ud  0x17:uw              {I@1}
(~f0.0) goto (8|M0)                          L17032                  L17032                
L12968:
(W)     mov (1|M0)               a0.0<1>:ud    r6.3<0;1,0>:d                    {A@1}
        add (8|M0)               r106.0<1>:d   r3.0<1;1,0>:d     64:w               {Compacted}
(W)     add (1|M0)               r127.0<1>:d   r127.2<0;1,0>:d   16:w               {Compacted}
        send.ugm (8|M0)          r96      r106    null:0  a0.0        0x22100500           {ExBSO,A@2,$14} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r127.4<0;1,0>:d   r127.0<0;1,0>:d  {I@1}
(W)     mov (4|M0)               r126.0<1>:f   r96.0<1;1,0>:f                   {$14.dst}
(W)     mov (4|M0)               r122.0<1>:d   r96.4<1;1,0>:d                  
(f1.1)  goto (8|M0)                          L14944                  L14944                
L13080:
(W)     mul (1|M0)               acc0.0<1>:d   r126.0<0;1,0>:d   r5.10<0;1,0>:uw  {Compacted,F@1}
(W)     add3 (1|M0)              r127.1<1>:d   r127.4<0;0>:d     -r127.2<0;0>:d    -16:w              
(W)     mach (1|M0)              r4.0<1>:d     r126.0<0;1,0>:d   r5.5<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r127.1<0;1,0>:ud  0x1:uw              {I@3}
(W)     add (1|M0)               r5.1<1>:d     r6.7<0;1,0>:d     r4.0<0;1,0>:d    {I@3}
        mov (8|M0)               r114.0<1>:f   r39.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r127.0<1>:d   r5.1<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r127    r114:1  a0.0        0x2200B704           {ExBSO,A@1,$15} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f0.1) goto (8|M0)                          L14048                  L14048                
L13208:
(W)     mul (1|M0)               acc0.0<1>:d   r126.1<0;1,0>:d   r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r127.0<1>:d   r126.1<0;1,0>:d   r5.5<0;1,0>:d    {$15.src}
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r127.1<0;1,0>:d   2:w              
(W)     add (1|M0)               r5.1<1>:d     r6.7<0;1,0>:d     r127.0<0;1,0>:d  {I@3}
        mov (8|M0)               r113.0<1>:f   r40.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r127.0<1>:d   r5.1<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r127    r113:1  a0.0        0x2200B704           {ExBSO,A@1,$0} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(f1.0)  goto (8|M0)                          L14048                  L14048                
L13336:
(W)     mul (1|M0)               acc0.0<1>:d   r126.2<0;1,0>:d   r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r127.0<1>:d   r126.2<0;1,0>:d   r5.5<0;1,0>:d    {$0.src}
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r127.1<0;1,0>:ud  0x3:uw             
(W)     add (1|M0)               r5.1<1>:d     r6.7<0;1,0>:d     r127.0<0;1,0>:d  {I@3}
        mov (8|M0)               r112.0<1>:f   r41.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r127.0<1>:d   r5.1<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r127    r112:1  a0.0        0x2200B704           {ExBSO,A@1,$9} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f0.0) goto (8|M0)                          L14048                  L14048                
L13464:
(W)     mul (1|M0)               acc0.0<1>:d   r126.3<0;1,0>:d   r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r127.0<1>:d   r126.3<0;1,0>:d   r5.5<0;1,0>:d    {$9.src}
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r127.1<0;1,0>:d   4:w              
(W)     add (1|M0)               r5.1<1>:d     r6.7<0;1,0>:d     r127.0<0;1,0>:d  {I@3}
        mov (8|M0)               r111.0<1>:f   r42.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r127.0<1>:d   r5.1<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r127    r111:1  a0.0        0x2200B704           {ExBSO,A@1,$12} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(f1.1)  goto (8|M0)                          L14048                  L14048                
L13592:
(W)     mul (1|M0)               acc0.0<1>:d   r122.0<0;1,0>:d   r5.10<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r127.0<1>:d   r122.0<0;1,0>:d   r5.5<0;1,0>:d    {Compacted,$12.src}
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r127.1<0;1,0>:ud  0x5:uw             
(W)     add (1|M0)               r5.1<1>:d     r6.7<0;1,0>:d     r127.0<0;1,0>:d  {I@3}
        mov (8|M0)               r110.0<1>:f   r43.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r127.0<1>:d   r5.1<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r127    r110:1  a0.0        0x2200B704           {ExBSO,A@1,$13} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f1.0) goto (8|M0)                          L14048                  L14048                
L13704:
(W)     mul (1|M0)               acc0.0<1>:d   r122.1<0;1,0>:d   r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r127.0<1>:d   r122.1<0;1,0>:d   r5.5<0;1,0>:d    {$13.src}
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r127.1<0;1,0>:d   6:w              
(W)     add (1|M0)               r5.1<1>:d     r6.7<0;1,0>:d     r127.0<0;1,0>:d  {I@3}
        mov (8|M0)               r109.0<1>:f   r44.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r127.0<1>:d   r5.1<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r127    r109:1  a0.0        0x2200B704           {ExBSO,A@1,$14} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(f0.0)  goto (8|M0)                          L14048                  L14048                
L13832:
(W)     mul (1|M0)               acc0.0<1>:d   r122.2<0;1,0>:d   r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r127.0<1>:d   r122.2<0;1,0>:d   r5.5<0;1,0>:d    {$14.src}
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r127.1<0;1,0>:ud  0x7:uw             
(W)     add (1|M0)               r5.1<1>:d     r6.7<0;1,0>:d     r127.0<0;1,0>:d  {I@3}
        mov (8|M0)               r108.0<1>:f   r45.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r127.0<1>:d   r5.1<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r127    r108:1  a0.0        0x2200B704           {ExBSO,A@1,$7} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f1.1) goto (8|M0)                          L14048                  L14048                
L13960:
(W)     mul (1|M0)               acc0.0<1>:d   r122.3<0;1,0>:d   r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r127.0<1>:d   r122.3<0;1,0>:d   r5.5<0;1,0>:d    {$7.src}
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r127.0<1>:d   r6.7<0;1,0>:d     r127.0<0;1,0>:d  {Compacted,I@2}
        mov (8|M0)               r104.0<1>:f   r46.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r127.0<1>:d   r127.0<0;1,0>:d   2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r127    r104:1  a0.0        0x2200B704           {ExBSO,A@1,$10} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
L14048:
        join (8|M0)                          L14944                                
L14064:
(W)     add (1|M0)               r5.1<1>:d     r5.0<0;1,0>:d     r4.0<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:d                    {A@1}
        mov (8|M0)               r103.0<1>:f   r47.0<1;1,0>:f                   {Compacted}
        sync.allrd                           ($0,$7,$9,$10,$12,$13,$14,$15)                
(W)     shl (1|M0)               r127.0<1>:d   r5.1<0;1,0>:d     2:w               {Compacted,I@2}
(W)     send.ugm (1|M0)          null     r127    r103:1  a0.0        0x2200B704           {ExBSO,A@1,$1} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f0.1) goto (8|M0)                          L14944                  L14944                
L14152:
(W)     mul (1|M0)               acc0.0<1>:d   r126.1<0;1,0>:d   r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r127.0<1>:d   r126.1<0;1,0>:d   r5.5<0;1,0>:d    {$1.src}
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r127.1<0;1,0>:d   2:w              
(W)     add (1|M0)               r5.1<1>:d     r5.0<0;1,0>:d     r127.0<0;1,0>:d  {Compacted,I@3}
        mov (8|M0)               r102.0<1>:f   r48.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r127.0<1>:d   r5.1<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r127    r102:1  a0.0        0x2200B704           {ExBSO,A@1,$4} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(f1.0)  goto (8|M0)                          L14944                  L14944                
L14272:
(W)     mul (1|M0)               acc0.0<1>:d   r126.2<0;1,0>:d   r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r127.0<1>:d   r126.2<0;1,0>:d   r5.5<0;1,0>:d    {$4.src}
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r127.1<0;1,0>:ud  0x3:uw             
(W)     add (1|M0)               r5.1<1>:d     r5.0<0;1,0>:d     r127.0<0;1,0>:d  {Compacted,I@3}
        mov (8|M0)               r101.0<1>:f   r49.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r127.0<1>:d   r5.1<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r127    r101:1  a0.0        0x2200B704           {ExBSO,A@1,$6} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f0.1) goto (8|M0)                          L14944                  L14944                
L14392:
(W)     mul (1|M0)               acc0.0<1>:d   r126.3<0;1,0>:d   r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r127.0<1>:d   r126.3<0;1,0>:d   r5.5<0;1,0>:d    {$6.src}
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r127.1<0;1,0>:d   4:w              
(W)     add (1|M0)               r5.1<1>:d     r5.0<0;1,0>:d     r127.0<0;1,0>:d  {Compacted,I@3}
        mov (8|M0)               r91.0<1>:f    r50.0<1;1,0>:f                   {Compacted,$7.src}
(W)     shl (1|M0)               r127.0<1>:d   r5.1<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r127    r91:1   a0.0        0x2200B704           {ExBSO,A@1,$8} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(f0.0)  goto (8|M0)                          L14944                  L14944                
L14512:
(W)     mul (1|M0)               acc0.0<1>:d   r122.0<0;1,0>:d   r5.10<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r127.0<1>:d   r122.0<0;1,0>:d   r5.5<0;1,0>:d    {Compacted,$8.src}
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r127.1<0;1,0>:ud  0x5:uw             
(W)     add (1|M0)               r5.1<1>:d     r5.0<0;1,0>:d     r127.0<0;1,0>:d  {Compacted,I@3}
        mov (8|M0)               r90.0<1>:f    r51.0<1;1,0>:f                   {Compacted,$2.dst}
(W)     shl (1|M0)               r127.0<1>:d   r5.1<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r127    r90:1   a0.0        0x2200B704           {ExBSO,A@1,$5} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f1.1) goto (8|M0)                          L14944                  L14944                
L14616:
(W)     mul (1|M0)               acc0.0<1>:d   r122.1<0;1,0>:d   r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r127.0<1>:d   r122.1<0;1,0>:d   r5.5<0;1,0>:d    {$5.src}
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r127.1<0;1,0>:d   6:w              
(W)     add (1|M0)               r5.1<1>:d     r5.0<0;1,0>:d     r127.0<0;1,0>:d  {Compacted,I@3}
        mov (8|M0)               r89.0<1>:f    r52.0<1;1,0>:f                   {Compacted,$6.dst}
(W)     shl (1|M0)               r127.0<1>:d   r5.1<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r127    r89:1   a0.0        0x2200B704           {ExBSO,A@1,$3} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(f1.0)  goto (8|M0)                          L14944                  L14944                
L14736:
(W)     mul (1|M0)               acc0.0<1>:d   r122.2<0;1,0>:d   r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r127.0<1>:d   r122.2<0;1,0>:d   r5.5<0;1,0>:d    {$3.src}
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r127.1<0;1,0>:ud  0x7:uw             
(W)     add (1|M0)               r5.1<1>:d     r5.0<0;1,0>:d     r127.0<0;1,0>:d  {Compacted,I@3}
        mov (8|M0)               r88.0<1>:f    r53.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r127.0<1>:d   r5.1<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r127    r88:1   a0.0        0x2200B704           {ExBSO,A@1,$11} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f0.1) goto (8|M0)                          L14944                  L14944                
L14856:
(W)     mul (1|M0)               acc0.0<1>:d   r122.3<0;1,0>:d   r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r127.0<1>:d   r122.3<0;1,0>:d   r5.5<0;1,0>:d    {$11.src}
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r5.1<1>:d     r5.0<0;1,0>:d     r127.0<0;1,0>:d  {Compacted,I@2}
        mov (8|M0)               r15.0<1>:f    r54.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r127.0<1>:d   r5.1<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r127    r15:1   a0.0        0x2200B704           {ExBSO,A@1,$2} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
L14944:
        join (8|M0)                          L17032                                
L14960:
(W)     add3 (1|M0)              r5.1<1>:d     r127.4<0;0>:d     -r127.2<0;0>:d    7:w              
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r5.1<0;1,0>:ud    0x1F:uw              {I@1}
(~f0.0) goto (8|M0)                          L17032                  L17032                
L15008:
(W)     mov (1|M0)               a0.0<1>:ud    r6.3<0;1,0>:d                    {A@1}
        add (8|M0)               r7.0<1>:d     r3.0<1;1,0>:d     96:w               {Compacted,$7.src}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14)                
(W)     add (1|M0)               r127.0<1>:d   r127.2<0;1,0>:d   24:w               {Compacted,$15.src}
        send.ugm (8|M0)          r95      r7      null:0  a0.0        0x22100500           {ExBSO,A@2,$15} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r127.4<0;1,0>:d   r127.0<0;1,0>:d  {I@1}
(W)     mov (4|M0)               r123.0<1>:f   r95.0<1;1,0>:f                   {$15.dst}
(W)     mov (4|M0)               r121.0<1>:d   r95.4<1;1,0>:d                  
(f1.1)  goto (8|M0)                          L17032                  L17032                
L15136:
(W)     mul (1|M0)               acc0.0<1>:d   r123.0<0;1,0>:d   r5.10<0;1,0>:uw  {Compacted,F@1}
(W)     add3 (1|M0)              r121.4<1>:d   r127.4<0;0>:d     -r127.2<0;0>:d    -24:w              
(W)     mach (1|M0)              r3.0<1>:d     r123.0<0;1,0>:d   r5.5<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r121.4<0;1,0>:ud  0x1:uw              {I@3}
(W)     add (1|M0)               r37.0<1>:d    r6.7<0;1,0>:d     r3.0<0;1,0>:d    {Compacted,I@3}
        mov (8|M0)               r14.0<1>:f    r55.0<1;1,0>:f                   {Compacted}
        sync.nop                             null                             {Compacted,$1.dst}
(W)     shl (1|M0)               r79.0<1>:d    r37.0<0;1,0>:d    2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r79     r14:1   a0.0        0x2200B704           {ExBSO,A@1,$0} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f0.0) goto (8|M0)                          L16056                  L16056                
L15264:
(W)     mul (1|M0)               acc0.0<1>:d   r123.1<0;1,0>:d   r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r36.0<1>:d    r123.1<0;1,0>:d   r5.5<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r121.4<0;1,0>:d   2:w              
(W)     add (1|M0)               r35.0<1>:d    r6.7<0;1,0>:d     r36.0<0;1,0>:d   {Compacted,I@3}
        mov (8|M0)               r13.0<1>:f    r56.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r78.0<1>:d    r35.0<0;1,0>:d    2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r78     r13:1   a0.0        0x2200B704           {ExBSO,A@1,$1} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(f1.0)  goto (8|M0)                          L16056                  L16056                
L15384:
(W)     mul (1|M0)               acc0.0<1>:d   r123.2<0;1,0>:d   r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r34.0<1>:d    r123.2<0;1,0>:d   r5.5<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r121.4<0;1,0>:ud  0x3:uw             
(W)     add (1|M0)               r33.0<1>:d    r6.7<0;1,0>:d     r34.0<0;1,0>:d   {Compacted,I@3}
        mov (8|M0)               r12.0<1>:f    r57.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r77.0<1>:d    r33.0<0;1,0>:d    2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r77     r12:1   a0.0        0x2200B704           {ExBSO,A@1,$7} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f0.1) goto (8|M0)                          L16056                  L16056                
L15504:
(W)     mul (1|M0)               acc0.0<1>:d   r123.3<0;1,0>:d   r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r32.0<1>:d    r123.3<0;1,0>:d   r5.5<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r121.4<0;1,0>:d   4:w              
(W)     add (1|M0)               r31.0<1>:d    r6.7<0;1,0>:d     r32.0<0;1,0>:d   {Compacted,I@3}
        mov (8|M0)               r11.0<1>:f    r58.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r76.0<1>:d    r31.0<0;1,0>:d    2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r76     r11:1   a0.0        0x2200B704           {ExBSO,A@1,$12} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(f1.1)  goto (8|M0)                          L16056                  L16056                
L15624:
(W)     mul (1|M0)               acc0.0<1>:d   r121.0<0;1,0>:d   r5.10<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r30.0<1>:d    r121.0<0;1,0>:d   r5.5<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r121.4<0;1,0>:ud  0x5:uw             
(W)     add (1|M0)               r29.0<1>:d    r6.7<0;1,0>:d     r30.0<0;1,0>:d   {Compacted,I@3}
        mov (8|M0)               r10.0<1>:f    r59.0<1;1,0>:f                   {Compacted,$5.src}
(W)     shl (1|M0)               r75.0<1>:d    r29.0<0;1,0>:d    2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r75     r10:1   a0.0        0x2200B704           {ExBSO,A@1,$13} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f1.0) goto (8|M0)                          L16056                  L16056                
L15728:
(W)     mul (1|M0)               acc0.0<1>:d   r121.1<0;1,0>:d   r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r28.0<1>:d    r121.1<0;1,0>:d   r5.5<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r121.4<0;1,0>:d   6:w              
(W)     add (1|M0)               r27.0<1>:d    r6.7<0;1,0>:d     r28.0<0;1,0>:d   {Compacted,I@3}
        mov (8|M0)               r9.0<1>:f     r60.0<1;1,0>:f                   {Compacted,$11.src}
(W)     shl (1|M0)               r74.0<1>:d    r27.0<0;1,0>:d    2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r74     r9:1    a0.0        0x2200B704           {ExBSO,A@1,$14} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(f0.1)  goto (8|M0)                          L16056                  L16056                
L15848:
(W)     mul (1|M0)               acc0.0<1>:d   r121.2<0;1,0>:d   r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r26.0<1>:d    r121.2<0;1,0>:d   r5.5<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r121.4<0;1,0>:ud  0x7:uw             
(W)     add (1|M0)               r25.0<1>:d    r6.7<0;1,0>:d     r26.0<0;1,0>:d   {Compacted,I@3}
        mov (8|M0)               r8.0<1>:f     r61.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r73.0<1>:d    r25.0<0;1,0>:d    2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r73     r8:1    a0.0        0x2200B704           {ExBSO,A@1,$15} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f1.1) goto (8|M0)                          L16056                  L16056                
L15968:
(W)     mul (1|M0)               acc0.0<1>:d   r121.3<0;1,0>:d   r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r24.0<1>:d    r121.3<0;1,0>:d   r5.5<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r23.0<1>:d    r6.7<0;1,0>:d     r24.0<0;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r126.0<1>:f   r62.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r72.0<1>:d    r23.0<0;1,0>:d    2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r72     r126:1  a0.0        0x2200B704           {ExBSO,A@1,$9} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
L16056:
        join (8|M0)                          L17032                                
L16072:
(W)     add (1|M0)               r22.0<1>:d    r5.0<0;1,0>:d     r3.0<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:d                    {A@1}
        mov (8|M0)               r125.0<1>:f   r63.0<1;1,0>:f                   {Compacted}
        sync.nop                             null                             {Compacted,$7.src}
(W)     shl (1|M0)               r12.0<1>:d    r22.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     send.ugm (1|M0)          null     r12     r125:1  a0.0        0x2200B704           {ExBSO,A@1,$7} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f0.0) goto (8|M0)                          L17032                  L17032                
L16152:
(W)     mul (1|M0)               acc0.0<1>:d   r123.1<0;1,0>:d   r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r21.0<1>:d    r123.1<0;1,0>:d   r5.5<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r121.4<0;1,0>:d   2:w              
(W)     add (1|M0)               r20.0<1>:d    r5.0<0;1,0>:d     r21.0<0;1,0>:d   {Compacted,I@3}
        mov (8|M0)               r124.0<1>:f   r64.0<1;1,0>:f                   {Compacted}
        sync.nop                             null                             {Compacted,$12.src}
(W)     shl (1|M0)               r11.0<1>:d    r20.0<0;1,0>:d    2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r11     r124:1  a0.0        0x2200B704           {ExBSO,A@1,$12} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(f1.0)  goto (8|M0)                          L17032                  L17032                
L16280:
(W)     mul (1|M0)               acc0.0<1>:d   r123.2<0;1,0>:d   r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r19.0<1>:d    r123.2<0;1,0>:d   r5.5<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r121.4<0;1,0>:ud  0x3:uw             
(W)     add (1|M0)               r18.0<1>:d    r5.0<0;1,0>:d     r19.0<0;1,0>:d   {Compacted,I@3}
        mov (8|M0)               r122.0<1>:f   r65.0<1;1,0>:f                   {Compacted}
        sync.allrd                           ($5,$13)                
(W)     shl (1|M0)               r10.0<1>:d    r18.0<0;1,0>:d    2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r10     r122:1  a0.0        0x2200B704           {ExBSO,A@1,$5} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f0.1) goto (8|M0)                          L17032                  L17032                
L16416:
(W)     mul (1|M0)               acc0.0<1>:d   r123.3<0;1,0>:d   r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r17.0<1>:d    r123.3<0;1,0>:d   r5.5<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r121.4<0;1,0>:d   4:w              
(W)     add (1|M0)               r16.0<1>:d    r5.0<0;1,0>:d     r17.0<0;1,0>:d   {Compacted,I@3}
        mov (8|M0)               r106.0<1>:f   r66.0<1;1,0>:f                   {Compacted}
        sync.allrd                           ($11,$14)                
(W)     shl (1|M0)               r9.0<1>:d     r16.0<0;1,0>:d    2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r9      r106:1  a0.0        0x2200B704           {ExBSO,A@1,$13} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(f0.0)  goto (8|M0)                          L17032                  L17032                
L16552:
(W)     mul (1|M0)               acc0.0<1>:d   r121.0<0;1,0>:d   r5.10<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r15.0<1>:d    r121.0<0;1,0>:d   r5.5<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r121.4<0;1,0>:ud  0x5:uw             
        sync.nop                             null                             {Compacted,$0.src}
(W)     add (1|M0)               r14.0<1>:d    r5.0<0;1,0>:d     r15.0<0;1,0>:d   {Compacted,I@3}
        mov (8|M0)               r105.0<1>:f   r67.0<1;1,0>:f                   {Compacted}
        sync.nop                             null                             {Compacted,$15.src}
(W)     shl (1|M0)               r8.0<1>:d     r14.0<0;1,0>:d    2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r8      r105:1  a0.0        0x2200B704           {ExBSO,A@1,$14} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f1.1) goto (8|M0)                          L17032                  L17032                
L16672:
(W)     mul (1|M0)               acc0.0<1>:d   r121.1<0;1,0>:d   r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r13.0<1>:d    r121.1<0;1,0>:d   r5.5<0;1,0>:d    {$1.src}
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r121.4<0;1,0>:d   6:w              
        sync.nop                             null                             {Compacted,$7.src}
(W)     add (1|M0)               r12.0<1>:d    r5.0<0;1,0>:d     r13.0<0;1,0>:d   {Compacted,I@3}
        mov (8|M0)               r104.0<1>:f   r68.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r7.0<1>:d     r12.0<0;1,0>:d    2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r7      r104:1  a0.0        0x2200B704           {ExBSO,A@1,$15} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(f1.0)  goto (8|M0)                          L17032                  L17032                
L16800:
(W)     mul (1|M0)               acc0.0<1>:d   r121.2<0;1,0>:d   r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r11.0<1>:d    r121.2<0;1,0>:d   r5.5<0;1,0>:d    {$12.src}
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r121.4<0;1,0>:ud  0x7:uw             
        sync.nop                             null                             {Compacted,$5.src}
(W)     add (1|M0)               r10.0<1>:d    r5.0<0;1,0>:d     r11.0<0;1,0>:d   {Compacted,I@3}
        mov (8|M0)               r103.0<1>:f   r69.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r6.0<1>:d     r10.0<0;1,0>:d    2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r6      r103:1  a0.0        0x2200B704           {ExBSO,A@1,$0} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f0.1) goto (8|M0)                          L17032                  L17032                
L16928:
(W)     mul (1|M0)               acc0.0<1>:d   r121.3<0;1,0>:d   r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r9.0<1>:d     r121.3<0;1,0>:d   r5.5<0;1,0>:d    {$13.src}
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$14.src}
(W)     add (1|M0)               r8.0<1>:d     r5.0<0;1,0>:d     r9.0<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r94.0<1>:f    r70.0<1;1,0>:f                   {Compacted}
        sync.nop                             null                             {Compacted,$0.src}
(W)     shl (1|M0)               r6.0<1>:d     r8.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r6      r94:1   a0.0        0x2200B704           {ExBSO,A@1,$1} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
L17032:
        join (8|M0)                          L17048                                
L17048:
(W)     mov (8|M0)               r112.0<1>:f   r2.0<1;1,0>:f                    {Compacted,$9.src}
(W)     send.gtwy (1|M0)         null     r112    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L17072:
(W)     mov (16|M0)              null<1>:ud    0xBA77EF6A:ud                             
(W)     mov (16|M0)              null<1>:ud    0x636F38F6:ud                             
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
