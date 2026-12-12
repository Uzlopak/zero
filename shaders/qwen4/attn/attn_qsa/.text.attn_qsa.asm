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
(W)     mov (8|M0)               r61.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     mul (1|M0)               acc0.0<1>:d   r61.6<0;1,0>:d    r5.6<0;1,0>:uw   {A@1}
(W)     mach (1|M0)              r63.0<1>:d    r61.6<0;1,0>:d    r5.3<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r6.3<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     shl (1|M0)               r2.0<1>:d     r63.0<0;1,0>:d    3:w               {Compacted,I@2}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r5.6<0;1,0>:d     0:w              
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.12<0;1,0>:uw  {Compacted,I@2}
(W)     mach (1|M0)              r66.0<1>:d    r2.0<0;1,0>:d     r5.6<0;1,0>:d    {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r61.6<0;1,0>:d    r5.4<0;1,0>:uw  
(W)     mach (1|M0)              r64.0<1>:d    r61.6<0;1,0>:d    r5.2<0;1,0>:d   
(W)     mov (1|M0)               r62.0<1>:d    r61.1<0;1,0>:d                  
        sync.nop                             null                             {Compacted,$1.dst}
(W)     shl (1|M0)               r3.0<1>:ud    r64.0<0;1,0>:d    2:w               {I@2}
(W)     mov (1|M0)               r62.1<1>:d    r61.7<0;1,0>:d                  
(W)     send.ugm (1|M0)          r4       r3      null:0  a0.0        0x22108500           {ExBSO,A@2,$3} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     mov (8|M0)               r65.0<1>:w    0x76543210:v                              
(W)     mov (1|M0)               r62.2<1>:d    r4.0<0;1,0>:d                    {$3.dst}
(W)     add (1|M0)               r5.0<1>:d     r62.2<0;1,0>:d    63:w               {Compacted,I@1}
(W)     shr (1|M0)               r62.3<1>:ud   r5.0<0;1,0>:ud    6:w               {I@1}
(~f0.1) goto (8|M0)                          L608                  L608                
L576:
(W)     mov (1|M0)               r62.4<1>:d    -1:w                              
        goto (8|M0)                          L608                  L1056                
L608:
        join (8|M0)                          L1056                                
L624:
(W)     add (1|M0)               r2.0<1>:d     r62.3<0;1,0>:d    r5.6<0;1,0>:d    {I@5}
(W)     add3 (1|M0)              r2.1<1>:d     r62.3<0;0>:d      r5.6<0;0>:d       -1:w              
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r4.0<1>:f     r5.6<0;1,0>:ud                   {Compacted,A@1}
(W)     mov (1|M0)               r3.3<1>:f     0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r4.1<1>:f     r4.0<0;1,0>:f                    {@2,$4}
(W)     mov (1|M0)               r3.2<1>:f     r2.1<0;1,0>:ud                   {I@2}
        sync.nop                             null                             {Compacted,$4.dst}
(W)     mad (1|M0)               r5.0<1>:f     r4.1<0;0>:f       r3.3<0;0>:f       r4.1<0>:f        {F@2}
(W)     mov (1|M0)               r2.2<1>:ud    r4.0<0;1,0>:f                   
(W)     mov (1|M0)               r8.0<1>:ud    r3.2<0;1,0>:f                    {F@2}
(W)     mul (1|M0)               r5.1<1>:f     r3.2<0;1,0>:f     r5.0<0;1,0>:f    {F@1}
(W)     add (1|M0)               r3.0<1>:d     r5.6<0;1,0>:d     -r2.2<0;1,0>:d   {I@2}
(W)     add3 (1|M0)              r3.1<1>:d     r2.0<0;0>:d       -r8.0<0;0>:d      -1:w               {I@2}
(W)     mov (1|M0)               r6.4<1>:ud    r5.1<0;1,0>:f                    {F@1}
(W)     mov (1|M0)               r9.0<1>:f     r3.0<0;1,0>:ud                   {Compacted,I@3}
(W)     mov (1|M0)               r9.1<1>:f     r3.1<0;1,0>:ud                   {Compacted,I@2}
(W)     mov (1|M0)               r6.5<1>:f     r6.4<0;1,0>:ud                   {I@1}
(W)     mad (1|M0)               r6.6<1>:f     r3.2<0;0>:f       r6.5<0;0>:f       -r4.0<0>:f       {F@1}
(W)     mad (1|M0)               r2.1<1>:f     r9.1<0;0>:f       r6.5<0;0>:f       -r9.0<0>:f      
(W)     add (1|M0)               r7.0<1>:f     r6.6<0;1,0>:f     r2.1<0;1,0>:f    {F@1}
(W)     mul (1|M0)               r10.0<1>:f    r5.0<0;1,0>:f     r7.0<0;1,0>:f    {Compacted,F@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r11.0<1>:ud   r10.0<0;1,0>:f                   {A@1}
(W)     add (1|M0)               r11.1<1>:d    r11.0<0;1,0>:d    r6.4<0;1,0>:d    {I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r11.1<0;1,0>:d    r5.12<0;1,0>:uw  {I@1}
(W)     mach (1|M0)              r8.0<1>:d     r11.1<0;1,0>:d    r5.6<0;1,0>:d   
(W)     add3 (1|M0)              r12.0<1>:d    r2.0<0;0>:d       -r8.0<0;0>:d      -1:w               {I@1}
(W)     cmp (1|M0)    (ge)f0.1   r13.0<1>:ud   r12.0<0;1,0>:ud   r5.6<0;1,0>:ud   {I@1}
(W)     add3 (1|M0)              r62.4<1>:d    r11.0<0;0>:d      r6.4<0;0>:d       -r13.0<0>:d      {I@1}
L1056:
        join (8|M0)                          L1072                                
L1072:
(W)     mul (1|M0)               acc0.0<1>:d   r62.1<0;1,0>:d    r62.8<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r67.0<1>:d    r62.1<0;1,0>:d    r62.4<0;1,0>:d  
        mov (8|M0)               r70.0<1>:d    r1.0<1;1,0>:uw                  
(W)     add (1|M0)               r2.0<1>:d     r67.0<0;1,0>:d    r62.4<0;1,0>:d   {Compacted,I@2}
(W)     mov (1|M0)               r62.6<1>:d    1024:w                              
(W)     sel (1|M0)    (lt)f0.0   r62.5<1>:ud   r62.3<0;1,0>:ud   r2.0<0;1,0>:ud   {I@2}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r67.0<0;1,0>:ud   r62.5<0;1,0>:ud  {I@1}
(f0.0)  goto (8|M0)                          L1360                  L1360                
L1192:
        cmp (8|M0)    (lt)f0.0   null<1>:uw    r1.0<1;1,0>:uw    0x8:uw             
(~f0.0) goto (8|M0)                          L1360                  L11888                
L1224:
(W)     shl (1|M0)               r2.0<1>:d     r62.0<0;1,0>:d    3:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.0<0;1,0>:d                    {A@1}
        or (8|M0)                r4.0<1>:d     r2.0<0;1,0>:d     r70.0<1;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r9.0<1>:f     -inf:f                               {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r4.0<1;1,0>:d     r5.12<0;1,0>:uw  {Compacted,I@1}
        mach (8|M0)              r4.0<1>:d     r4.0<1;1,0>:d     r5.6<0;1,0>:d    {Compacted}
        mov (8|M0)               r10.0<1>:d    0:w                              
        add3 (8|M0)              r8.0<1>:d     r66.0<0;0>:d      r4.0<1;0>:d       r62.1<0>:d       {I@2}
        mad (8|M0)               r3.0<1>:d     r62.12<0;0>:w     r8.0<1;0>:d       1032:w               {I@1}
        send.ugm (8|M0)          null     r3      r9:2    a0.0        0x22001504           {ExBSO,A@1,$5} // wr:1+2, rd:0; store.ugm.d32x2.a32.bss[a0.0]
        goto (8|M0)                          L1360                  L11888                
L1360:
        join (8|M0)                          L11888                                
L1376:
        cmp (8|M0)    (lt)f1.1   null<1>:uw    r1.0<1;1,0>:uw    0x200:uw             
(~f1.1) goto (8|M0)                          L2200                  L2200                
L1408:
(W)     add (1|M0)               r2.0<1>:d     r63.0<0;1,0>:d    r62.0<0;1,0>:d   {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r62.7<1>:d    r2.0<0;1,0>:d     9:w               {Compacted,I@2}
        shl (8|M0)               r4.0<1>:w     r1.0<1;1,0>:w     4:w              
        or (8|M0)                acc0.0<1>:d   r62.7<0;1,0>:d    r70.0<1;1,0>:d   {I@2}
        cmp (8|M0)    (lt)f1.0   null<1>:uw    r1.0<1;1,0>:uw    0x180:uw             
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   4:w               {$5.src}
        mov (8|M0)               r11.0<1>:ud   r4.0<1;1,0>:uw                   {I@4}
        send.ugm (8|M0)          r7       r3      null:0  a0.0        0x22403500           {ExBSO,A@2,$6} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.slm (8|M0)          null     r11     r7:4    0x0            0x02003504           {A@1,$6} // wr:1+4, rd:0; store.slm.d32x4.a32
(~f1.0) goto (8|M0)                          L1952                  L1952                
L1568:
        add (8|M0)               acc0.0<1>:d   r70.0<1;1,0>:d    128:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
        or (8|M0)                acc2.0<1>:d   acc0.0<1;1,0>:d   r62.7<0;1,0>:d  
        cmp (8|M0)    (lt)f0.1   null<1>:uw    r1.0<1;1,0>:uw    0x100:uw             
        shl (8|M0)               r3.0<1>:d     acc2.0<1;1,0>:d   4:w              
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   4:w              
        sync.nop                             null                             {Compacted,$6.src}
        send.ugm (8|M0)          r7       r3      null:0  a0.0        0x22403500           {ExBSO,A@2,$7} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.slm (8|M0)          null     r2      r7:4    0x0            0x02003504           {A@1,$7} // wr:1+4, rd:0; store.slm.d32x4.a32
(~f0.1) goto (8|M0)                          L1952                  L1952                
L1712:
        add (8|M0)               acc0.0<1>:d   r70.0<1;1,0>:d    256:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
        or (8|M0)                acc2.0<1>:d   acc0.0<1;1,0>:d   r62.7<0;1,0>:d  
        cmp (8|M0)    (lt)f0.0   null<1>:uw    r1.0<1;1,0>:uw    0x80:uw             
        shl (8|M0)               r3.0<1>:d     acc2.0<1;1,0>:d   4:w              
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   4:w               {$7.src}
        send.ugm (8|M0)          r7       r3      null:0  a0.0        0x22403500           {ExBSO,A@2,$8} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.slm (8|M0)          null     r2      r7:4    0x0            0x02003504           {A@1,$8} // wr:1+4, rd:0; store.slm.d32x4.a32
(~f0.0) goto (8|M0)                          L1952                  L1952                
L1848:
        add (8|M0)               acc0.0<1>:d   r70.0<1;1,0>:d    384:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
        or (8|M0)                acc2.0<1>:d   acc0.0<1;1,0>:d   r62.7<0;1,0>:d  
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   4:w               {$8.src}
        shl (8|M0)               r3.0<1>:d     acc2.0<1;1,0>:d   4:w              
        send.ugm (8|M0)          r7       r3      null:0  a0.0        0x22403500           {ExBSO,A@1,$9} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.slm (8|M0)          null     r2      r7:4    0x0            0x02003504           {$9} // wr:1+4, rd:0; store.slm.d32x4.a32
L1952:
        join (8|M0)                          L2200                                
L1968:
        cmp (8|M0)    (lt)f1.1   null<1>:uw    r1.0<1;1,0>:uw    0x8:uw             
(~f1.1) goto (8|M0)                          L2200                  L2200                
L2000:
        sync.allrd                           ($8,$9)                
        shl (8|M0)               r2.0<1>:w     r1.0<1;1,0>:w     2:w               {$7.src}
        mov (8|M0)               r7.0<1>:f     -inf:f                               {Compacted,$6.src}
        or (8|M0)                r3.0<1>:w     r2.0<1;1,0>:w     10240:w               {I@1}
        or (8|M0)                r8.0<1>:w     r2.0<1;1,0>:w     10272:w              
        or (8|M0)                r2.0<1>:w     r2.0<1;1,0>:w     10304:w              
        mov (8|M0)               r10.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r12.0<1>:f    1.0:f                               {Compacted}
        mov (8|M0)               r4.0<1>:ud    r3.0<1;1,0>:uw                   {I@3}
        mov (8|M0)               r9.0<1>:ud    r8.0<1;1,0>:uw                   {I@3}
        mov (8|M0)               r11.0<1>:ud   r2.0<1;1,0>:uw                   {I@3}
        send.slm (8|M0)          null     r4      r7:1    0x0            0x02000504           {A@3,$10} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r9      r10:1   0x0            0x02000504           {A@2,$11} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r11     r12:1   0x0            0x02000504           {A@1,$12} // wr:1+1, rd:0; store.slm.d32.a32
L2200:
        join (8|M0)                          L11888                                
L2216:
        sync.allrd                           ($7,$8,$9)                
(W)     send.slm (1|M0)          r2       r61     null:0  0x0            0x0210001F           {$13} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$5.src}
(W)     mov (2|M0)               r3.10<1>:ub   r61.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$13.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$14} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     mov (1|M0)               r63.1<1>:d    r61.8<0;1,0>:ub                 
        shl (8|M0)               r68.0<1>:d    r70.0<1;1,0>:d    2:w               {Compacted}
(W)     shl (1|M0)               r4.0<1>:d     r62.0<0;1,0>:d    7:w               {Compacted,$10.src}
        mov (8|M0)               r73.0<1>:d    r65.0<1;1,0>:uw                 
(W)     shl (1|M0)               r63.2<1>:d    r63.1<0;1,0>:d    2:w               {I@4}
(W)     shl (1|M0)               r4.1<1>:d     r63.1<0;1,0>:d    3:w               {Compacted}
        cmp (8|M0)    (eq)f0.1   null<1>:w     r65.0<1;1,0>:w    0:w              
(W)     cmp (8|M0)    (lt)f0.0   null<1>:uw    r61.8<0;1,0>:ub   0x8:uw             
(W)     shl (1|M0)               r63.4<1>:d    r5.3<0;1,0>:d     7:w              
        mov (8|M0)               r76.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r77.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r78.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r79.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r80.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r81.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r82.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r83.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r84.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r85.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r86.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r87.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r88.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r89.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r90.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r91.0<1>:f    0.0:f                               {Compacted}
        add (8|M0)               r68.0<1>:d    r68.0<1;1,0>:d    10336:w               {I@7}
        shl (8|M0)               r74.0<1>:d    r73.0<1;1,0>:d    4:w               {Compacted,I@7}
(W)     or (1|M0)                r69.0<1>:d    r63.2<0;1,0>:d    10240:w               {I@7}
(W)     add (1|M0)               r71.0<1>:d    r63.2<0;1,0>:d    10304:w              
(W)     add (1|M0)               r72.0<1>:d    r63.2<0;1,0>:d    10272:w              
(W)     add (1|M0)               r63.3<1>:d    r4.0<0;1,0>:d     r4.1<0;1,0>:d    {I@7}
L2656:
(W)     shl (1|M0)               r64.1<1>:d    r67.0<0;1,0>:d    6:w               {Compacted}
(W)     add (1|M0)               r63.5<1>:d    r62.2<0;1,0>:d    -r64.1<0;1,0>:d  {I@1}
(W)     sel (1|M0)    (lt)f0.0   r63.6<1>:ud   r63.5<0;1,0>:ud   0x40:uw              {I@1}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r63.6<0;1,0>:ud   r70.0<1;1,0>:ud  {I@1}
(~f1.0) goto (8|M0)                          L2832                  L2832                
L2728:
        add3 (8|M0)              acc0.0<1>:d   r64.0<0;0>:d      r70.0<1;0>:d      r64.1<0>:d      
(W)     mov (1|M0)               a0.0<1>:ud    r6.3<0;1,0>:d                    {A@1}
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w              
        add (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     4:w               {Compacted,I@1}
        sync.allrd                           ($14,$15)                
        send.ugm (8|M0)          r3       r2      null:0  a0.0        0x22100500           {ExBSO,A@1,$2} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.slm (8|M0)          null     r68     r3:1    0x0            0x02000504           {$2} // wr:1+1, rd:0; store.slm.d32.a32
L2832:
        join (8|M0)                          L9392                                
L2848:
(W)     send.slm (1|M0)          r2       r61     null:0  0x0            0x0210001F           {$3} // wr:1+0, rd:1; fence.slm.none.group
        sync.allrd                           ($2,$15)                
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$14.src}
(W)     mov (2|M0)               r3.10<1>:ub   r61.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$3.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$4} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r63.6<0;1,0>:ud   r63.1<0;1,0>:ud 
(~f1.1) goto (8|M0)                          L5696                  L5696                
L2984:
(W)     mov (1|M0)               r63.7<1>:d    r63.1<0;1,0>:d                  
L3000:
        sync.nop                             null                             {Compacted,$5.src}
(W)     shl (1|M0)               r2.0<1>:d     r63.7<0;1,0>:d    2:w               {Compacted,I@1}
        mov (8|M0)               r92.0<1>:f    0.0:f                               {Compacted}
        sync.nop                             null                             {Compacted,$4.src}
(W)     add (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     10336:w               {I@1}
        mov (8|M0)               r93.0<1>:f    0.0:f                               {Compacted}
        sync.nop                             null                             {Compacted,I@1}
(W)     send.slm (1|M0)          r4       r3      null:0  0x0            0x02108500           {$7} // wr:1+0, rd:1; load.slm.d32x1t.a32
        mov (8|M0)               r94.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r95.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r96.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r97.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r98.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r99.0<1>:f    0.0:f                               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r4.0<0;1,0>:d     r5.6<0;1,0>:uw   {Compacted,$7.dst}
(W)     mach (1|M0)              r5.0<1>:d     r4.0<0;1,0>:d     r5.3<0;1,0>:d    {Compacted,$0.src}
(W)     mov (1|M0)               r64.2<1>:d    0:w                              
(W)     add (1|M0)               r6.4<1>:d     r5.0<0;1,0>:d     r62.0<0;1,0>:d   {Compacted,I@2}
        sync.nop                             null                             {Compacted,$6.src}
(W)     shl (1|M0)               r7.0<1>:d     r6.4<0;1,0>:d     6:w               {Compacted,I@1}
        or (8|M0)                r75.0<1>:d    r7.0<0;1,0>:d     r73.0<1;1,0>:d   {Compacted,I@1}
L3192:
(W)     shl (1|M0)               r2.0<1>:d     r64.2<0;1,0>:d    3:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.1<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r75.0<1;1,0>:d    r2.0<0;1,0>:d    {I@2}
(W)     shl (1|M0)               r4.0<1>:d     r64.2<0;1,0>:d    7:w               {Compacted}
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   4:w              
(W)     or (1|M0)                r4.1<1>:d     r4.0<0;1,0>:d     1024:w               {Compacted,I@2}
        sync.allrd                           ($11,$12)                
        send.ugm (8|M0)          r8       r3      null:0  a0.0        0x22403500           {ExBSO,A@2,$8} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(W)     or (1|M0)                r4.2<1>:d     r4.0<0;1,0>:d     2048:w              
(W)     or (1|M0)                r4.3<1>:d     r4.0<0;1,0>:d     3072:w              
(W)     or (1|M0)                r4.4<1>:d     r4.0<0;1,0>:d     4096:w              
(W)     or (1|M0)                r4.5<1>:d     r4.0<0;1,0>:d     5120:w              
(W)     or (1|M0)                r4.6<1>:d     r4.0<0;1,0>:d     6144:w              
(W)     or (1|M0)                r4.7<1>:d     r4.0<0;1,0>:d     7168:w              
        add (8|M0)               r2.0<1>:d     r74.0<1;1,0>:d    r4.0<0;1,0>:d    {Compacted}
        add (8|M0)               r7.0<1>:d     r74.0<1;1,0>:d    r4.1<0;1,0>:d    {Compacted,I@7}
        add (8|M0)               r12.0<1>:d    r74.0<1;1,0>:d    r4.2<0;1,0>:d    {Compacted,I@7}
        add (8|M0)               r13.0<1>:d    r74.0<1;1,0>:d    r4.3<0;1,0>:d    {Compacted,I@7}
        sync.nop                             null                             {Compacted,$8.src}
        add (8|M0)               r3.0<1>:d     r74.0<1;1,0>:d    r4.4<0;1,0>:d    {Compacted,I@7}
        add (8|M0)               r14.0<1>:d    r74.0<1;1,0>:d    r4.5<0;1,0>:d    {Compacted,I@7}
        add (8|M0)               r15.0<1>:d    r74.0<1;1,0>:d    r4.6<0;1,0>:d    {Compacted,I@7}
        add (8|M0)               r16.0<1>:d    r74.0<1;1,0>:d    r4.7<0;1,0>:d    {Compacted,I@7}
        send.slm (8|M0)          r18      r2      null:0  0x0            0x02403500           {A@7,$9} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r22      r7      null:0  0x0            0x02403500           {A@7,$10} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r26      r12     null:0  0x0            0x02403500           {A@6,$13} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r30      r13     null:0  0x0            0x02403500           {A@5,$3} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r34      r3      null:0  0x0            0x02403500           {A@4,$7} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r38      r14     null:0  0x0            0x02403500           {A@3,$15} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r46      r15     null:0  0x0            0x02403500           {A@2,$1} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r50      r16     null:0  0x0            0x02403500           {A@1,$0} // wr:1+0, rd:4; load.slm.d32x4.a32
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r64.2<0;1,0>:ud   0x7:uw             
        sync.nop                             null                             {Compacted,$9.dst}
        mul (8|M0)               acc0.0<1>:f   r11.0<1;1,0>:f    r21.0<1;1,0>:f   {Compacted,$8.dst}
        mul (8|M0)               acc1.0<1>:f   r11.0<1;1,0>:f    r25.0<1;1,0>:f   {Compacted,$10.dst}
        mul (8|M0)               acc2.0<1>:f   r11.0<1;1,0>:f    r29.0<1;1,0>:f   {Compacted,$13.dst}
        mul (8|M0)               acc3.0<1>:f   r11.0<1;1,0>:f    r33.0<1;1,0>:f   {Compacted,$3.dst}
        mul (8|M0)               r44.0<1>:f    r11.0<1;1,0>:f    r37.0<1;1,0>:f   {Compacted,$7.dst}
        mul (8|M0)               r2.0<1>:f     r11.0<1;1,0>:f    r41.0<1;1,0>:f   {Compacted,$15.dst}
        mul (8|M0)               r7.0<1>:f     r11.0<1;1,0>:f    r49.0<1;1,0>:f   {Compacted,$1.dst}
        mul (8|M0)               r12.0<1>:f    r11.0<1;1,0>:f    r53.0<1;1,0>:f   {Compacted,$0.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r20.0<1;0>:f      r10.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r24.0<1;0>:f      r10.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r28.0<1;0>:f      r10.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r32.0<1;0>:f      r10.0<1>:f      
        mad (8|M0)               r16.0<1>:f    r44.0<1;0>:f      r36.0<1;0>:f      r10.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r45.0<1>:f    r2.0<1;0>:f       r40.0<1;0>:f      r10.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r54.0<1>:f    r7.0<1;0>:f       r48.0<1;0>:f      r10.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r55.0<1>:f    r12.0<1;0>:f      r52.0<1;0>:f      r10.0<1>:f       {Compacted,F@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r19.0<1;0>:f      r9.0<1>:f       
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r23.0<1;0>:f      r9.0<1>:f       
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r27.0<1;0>:f      r9.0<1>:f       
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r31.0<1;0>:f      r9.0<1>:f       
        mad (8|M0)               r42.0<1>:f    r16.0<1;0>:f      r35.0<1;0>:f      r9.0<1>:f        {Compacted,F@7}
        mad (8|M0)               r17.0<1>:f    r45.0<1;0>:f      r39.0<1;0>:f      r9.0<1>:f        {Compacted,F@7}
        mad (8|M0)               r59.0<1>:f    r54.0<1;0>:f      r47.0<1;0>:f      r9.0<1>:f        {Compacted,F@7}
        mad (8|M0)               r4.0<1>:f     r55.0<1;0>:f      r51.0<1;0>:f      r9.0<1>:f        {Compacted,F@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r18.0<1;0>:f      r8.0<1>:f       
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r22.0<1;0>:f      r8.0<1>:f       
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r26.0<1;0>:f      r8.0<1>:f       
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r30.0<1;0>:f      r8.0<1>:f       
        mad (8|M0)               r3.0<1>:f     r42.0<1;0>:f      r34.0<1;0>:f      r8.0<1>:f        {Compacted,F@7}
        mad (8|M0)               r14.0<1>:f    r17.0<1;0>:f      r38.0<1;0>:f      r8.0<1>:f        {Compacted,F@7}
        mad (8|M0)               r15.0<1>:f    r59.0<1;0>:f      r46.0<1;0>:f      r8.0<1>:f        {Compacted,F@7}
        mad (8|M0)               r16.0<1>:f    r4.0<1;0>:f       r50.0<1;0>:f      r8.0<1>:f        {Compacted,F@7}
        add (8|M0)               r99.0<1>:f    r99.0<1;1,0>:f    acc0.0<1;1,0>:f 
        add (8|M0)               r98.0<1>:f    r98.0<1;1,0>:f    acc1.0<1;1,0>:f 
        add (8|M0)               r97.0<1>:f    r97.0<1;1,0>:f    acc2.0<1;1,0>:f 
        add (8|M0)               r96.0<1>:f    r96.0<1;1,0>:f    acc3.0<1;1,0>:f 
        add (8|M0)               r95.0<1>:f    r95.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,F@7}
        add (8|M0)               r94.0<1>:f    r94.0<1;1,0>:f    r14.0<1;1,0>:f   {Compacted,F@7}
        add (8|M0)               r93.0<1>:f    r93.0<1;1,0>:f    r15.0<1;1,0>:f   {Compacted,F@7}
        add (8|M0)               r92.0<1>:f    r92.0<1;1,0>:f    r16.0<1;1,0>:f   {Compacted,F@7}
(~f1.0) goto (8|M0)                          L4112                  L4112                
L4080:
(W)     add (1|M0)               r64.2<1>:d    r64.2<0;1,0>:d    1:w              
(W)     jmpi                                 L3192                                
L4112:
        join (8|M0)                          L5696                                
L4128:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                             
        mov (8|M0)               r2.0<1>:ud    r99.0<1;1,0>:ud                  {F@7}
(W)     shl (1|M0)               r64.3<1>:d    r63.7<0;1,0>:d    5:w              
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {A@2}
(W)     add (4|M0)               r4.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r4.4<1>:f     r4.0<0;1,0>:f     r4.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r4.5<1>:f     r4.1<0;1,0>:f     r4.3<0;1,0>:f   
(W)     add (1|M0)               r64.4<1>:f    r4.4<0;1,0>:f     r4.5<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L4312                  L4312                
L4272:
(W)     mul (1|M0)               r2.0<1>:f     r64.4<0;1,0>:f    0.0625:f               {Compacted,F@1}
(W)     add (1|M0)               r3.0<1>:d     r64.3<0;1,0>:d    8192:w              
(W)     send.slm (1|M0)          null     r3      r2:1    0x0            0x02008504           {A@1,$8} // wr:1+1, rd:0; store.slm.d32x1t.a32
L4312:
        join (8|M0)                          L5696                                
L4328:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$8.src}
        mov (8|M0)               r2.0<1>:ud    r98.0<1;1,0>:ud                 
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r4.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r4.4<1>:f     r4.0<0;1,0>:f     r4.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r4.5<1>:f     r4.1<0;1,0>:f     r4.3<0;1,0>:f   
(W)     add (1|M0)               r64.5<1>:f    r4.4<0;1,0>:f     r4.5<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L4496                  L4496                
L4456:
(W)     mul (1|M0)               r2.0<1>:f     r64.5<0;1,0>:f    0.0625:f               {Compacted,F@1}
(W)     add (1|M0)               r3.0<1>:d     r64.3<0;1,0>:d    8196:w              
(W)     send.slm (1|M0)          null     r3      r2:1    0x0            0x02008504           {A@1,$9} // wr:1+1, rd:0; store.slm.d32x1t.a32
L4496:
        join (8|M0)                          L5696                                
L4512:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$9.src}
        mov (8|M0)               r2.0<1>:ud    r97.0<1;1,0>:ud                 
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r4.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r4.4<1>:f     r4.0<0;1,0>:f     r4.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r4.5<1>:f     r4.1<0;1,0>:f     r4.3<0;1,0>:f   
(W)     add (1|M0)               r64.6<1>:f    r4.4<0;1,0>:f     r4.5<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L4680                  L4680                
L4640:
(W)     mul (1|M0)               r2.0<1>:f     r64.6<0;1,0>:f    0.0625:f               {Compacted,F@1}
(W)     add (1|M0)               r3.0<1>:d     r64.3<0;1,0>:d    8200:w              
(W)     send.slm (1|M0)          null     r3      r2:1    0x0            0x02008504           {A@1,$10} // wr:1+1, rd:0; store.slm.d32x1t.a32
L4680:
        join (8|M0)                          L5696                                
L4696:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$10.src}
        mov (8|M0)               r2.0<1>:ud    r96.0<1;1,0>:ud                 
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r4.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r4.4<1>:f     r4.0<0;1,0>:f     r4.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r4.5<1>:f     r4.1<0;1,0>:f     r4.3<0;1,0>:f   
(W)     add (1|M0)               r64.7<1>:f    r4.4<0;1,0>:f     r4.5<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L4864                  L4864                
L4824:
(W)     mul (1|M0)               r2.0<1>:f     r64.7<0;1,0>:f    0.0625:f               {Compacted,F@1}
(W)     add (1|M0)               r3.0<1>:d     r64.3<0;1,0>:d    8204:w              
(W)     send.slm (1|M0)          null     r3      r2:1    0x0            0x02008504           {A@1,$13} // wr:1+1, rd:0; store.slm.d32x1t.a32
L4864:
        join (8|M0)                          L5696                                
L4880:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$13.src}
        mov (8|M0)               r2.0<1>:ud    r95.0<1;1,0>:ud                 
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r4.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r4.4<1>:f     r4.0<0;1,0>:f     r4.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r4.5<1>:f     r4.1<0;1,0>:f     r4.3<0;1,0>:f   
(W)     add (1|M0)               r65.4<1>:f    r4.4<0;1,0>:f     r4.5<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L5048                  L5048                
L5008:
(W)     mul (1|M0)               r2.0<1>:f     r65.4<0;1,0>:f    0.0625:f               {Compacted,F@1}
(W)     add (1|M0)               r3.0<1>:d     r64.3<0;1,0>:d    8208:w              
(W)     send.slm (1|M0)          null     r3      r2:1    0x0            0x02008504           {A@1,$3} // wr:1+1, rd:0; store.slm.d32x1t.a32
L5048:
        join (8|M0)                          L5696                                
L5064:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$3.src}
        mov (8|M0)               r2.0<1>:ud    r94.0<1;1,0>:ud                 
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r4.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r4.4<1>:f     r4.0<0;1,0>:f     r4.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r4.5<1>:f     r4.1<0;1,0>:f     r4.3<0;1,0>:f   
(W)     add (1|M0)               r65.5<1>:f    r4.4<0;1,0>:f     r4.5<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L5232                  L5232                
L5192:
(W)     mul (1|M0)               r2.0<1>:f     r65.5<0;1,0>:f    0.0625:f               {Compacted,F@1}
(W)     add (1|M0)               r3.0<1>:d     r64.3<0;1,0>:d    8212:w              
(W)     send.slm (1|M0)          null     r3      r2:1    0x0            0x02008504           {A@1,$7} // wr:1+1, rd:0; store.slm.d32x1t.a32
L5232:
        join (8|M0)                          L5696                                
L5248:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$7.src}
        mov (8|M0)               r2.0<1>:ud    r93.0<1;1,0>:ud                 
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r4.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r4.4<1>:f     r4.0<0;1,0>:f     r4.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r4.5<1>:f     r4.1<0;1,0>:f     r4.3<0;1,0>:f   
(W)     add (1|M0)               r65.6<1>:f    r4.4<0;1,0>:f     r4.5<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L5416                  L5416                
L5376:
(W)     mul (1|M0)               r2.0<1>:f     r65.6<0;1,0>:f    0.0625:f               {Compacted,F@1}
(W)     add (1|M0)               r3.0<1>:d     r64.3<0;1,0>:d    8216:w              
(W)     send.slm (1|M0)          null     r3      r2:1    0x0            0x02008504           {A@1,$6} // wr:1+1, rd:0; store.slm.d32x1t.a32
L5416:
        join (8|M0)                          L5696                                
L5432:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$6.src}
        mov (8|M0)               r2.0<1>:ud    r92.0<1;1,0>:ud                 
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r4.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r4.4<1>:f     r4.0<0;1,0>:f     r4.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r4.5<1>:f     r4.1<0;1,0>:f     r4.3<0;1,0>:f   
(W)     add (1|M0)               r65.7<1>:f    r4.4<0;1,0>:f     r4.5<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L5600                  L5600                
L5560:
(W)     mul (1|M0)               r2.0<1>:f     r65.7<0;1,0>:f    0.0625:f               {Compacted,F@1}
(W)     add (1|M0)               r3.0<1>:d     r64.3<0;1,0>:d    8220:w              
(W)     send.slm (1|M0)          null     r3      r2:1    0x0            0x02008504           {A@1,$5} // wr:1+1, rd:0; store.slm.d32x1t.a32
L5600:
        join (8|M0)                          L5696                                
L5616:
(W)     add (1|M0)               r66.1<1>:d    r63.7<0;1,0>:d    16:w              
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r66.1<0;1,0>:ud   r63.6<0;1,0>:ud  {I@1}
(~f1.0) goto (8|M0)                          L5696                  L5696                
L5664:
(W)     mov (1|M0)               r63.7<1>:d    r66.1<0;1,0>:d                  
(W)     jmpi                                 L3000                                
L5696:
        join (8|M0)                          L9392                                
L5712:
        sync.allrd                           ($3,$5,$6,$7,$8,$9,$10,$13)                
(W)     send.slm (1|M0)          r2       r61     null:0  0x0            0x0210001F           {$11} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$4.src}
(W)     mov (2|M0)               r3.10<1>:ub   r61.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$11.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$12} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(~f0.0) goto (8|M0)                          L6824                  L6824                
L5832:
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r63.5<0;1,0>:ud   r73.0<1;1,0>:ud 
(f1.0)  goto (8|M0)                          L5888                  L5888                
L5864:
        mov (8|M0)               r100.0<1>:f   -inf:f                               {Compacted}
        goto (8|M0)                          L5888                  L6080                
L5888:
        join (8|M0)                          L6080                                
L5904:
        mov (8|M0)               r101.0<1>:d   r73.0<1;1,0>:d                  
        mov (8|M0)               r100.0<1>:f   -inf:f                               {Compacted}
L5928:
        shl (8|M0)               r2.0<1>:d     r101.0<1;1,0>:d   5:w               {Compacted,I@1}
        add (8|M0)               r102.0<1>:d   r101.0<1;1,0>:d   8:w               {Compacted}
        or (8|M0)                acc0.0<1>:d   r2.0<1;1,0>:d     r63.2<0;1,0>:d   {I@2}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r102.0<1;1,0>:ud  r63.6<0;1,0>:ud  {I@2}
        add (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   8192:w              
        sync.nop                             null                             {Compacted,$12.src}
        send.slm (8|M0)          r3       r2      null:0  0x0            0x02100500           {A@1,$14} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$14.dst}
        sel (8|M0)    (ge)f0.0   r100.0<1>:f   r100.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,F@1}
(~f1.1) goto (8|M0)                          L6080                  L6080                
L6048:
        mov (8|M0)               r101.0<1>:d   r102.0<1;1,0>:d                 
(W)     jmpi                                 L5928                                
L6080:
        join (8|M0)                          L6824                                
L6096:
(W)     mov (8|M0)               r2.0<1>:ud    0xFF800000:ud                             
        mov (8|M0)               r2.0<1>:f     r100.0<1;1,0>:f                  {Compacted,A@1}
(W)     send.slm (1|M0)          r103     r69     null:0  0x0            0x02108500           {$8} // wr:1+0, rd:1; load.slm.d32x1t.a32
        sync.nop                             null                             {Compacted,$12.src}
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {F@1}
(W)     sel (4|M0)    (ge)f0.0   r4.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
        sync.nop                             null                             {Compacted,$0.src}
(W)     mov (2|M0)               r5.0<1>:ud    r4.2<1;1,0>:ud                   {F@1}
        sync.nop                             null                             {Compacted,$6.src}
(W)     sel (2|M0)    (ge)f0.0   r7.0<1>:f     r4.0<1;1,0>:f     r5.0<1;1,0>:f    {I@1}
(W)     sel (1|M0)    (ge)f0.0   r6.4<1>:f     r7.0<0;1,0>:f     r7.1<0;1,0>:f    {F@1}
        sync.nop                             null                             {Compacted,$8.dst}
        sync.nop                             null                             {Compacted,$1.src}
(W)     sel (1|M0)    (ge)f0.0   r104.0<1>:f   r103.0<0;1,0>:f   r6.4<0;1,0>:f    {F@1}
(f1.0)  goto (8|M0)                          L6312                  L6312                
L6288:
        mov (8|M0)               r105.0<1>:f   0.0:f                               {Compacted}
        goto (8|M0)                          L6312                  L6568                
L6312:
        join (8|M0)                          L6568                                
L6328:
        mov (8|M0)               r106.0<1>:d   r73.0<1;1,0>:d                  
        mov (8|M0)               r105.0<1>:f   0.0:f                               {Compacted}
L6352:
        sync.nop                             null                             {Compacted,$2.src}
        shl (8|M0)               r2.0<1>:d     r106.0<1;1,0>:d   5:w               {Compacted,I@1}
        add (8|M0)               r107.0<1>:d   r106.0<1;1,0>:d   8:w               {Compacted}
        or (8|M0)                acc0.0<1>:d   r2.0<1;1,0>:d     r63.2<0;1,0>:d   {I@2}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r107.0<1;1,0>:ud  r63.6<0;1,0>:ud  {I@2}
        add (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   8192:w              
        send.slm (8|M0)          r3       r2      null:0  0x0            0x02100500           {A@1,$4} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$4.dst}
        add (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     -r104.0<0;1,0>:f {Compacted,F@3}
        mul (8|M0)               r3.0<1>:f     acc0.0<1;1,0>:f   1.442695e+00:f              
        math.exp (8|M0)          r4.0<1>:f     r3.0<1;1,0>:f                    {@1,$9}
        sync.nop                             null                             {Compacted,$9.dst}
        send.slm (8|M0)          null     r2      r4:1    0x0            0x02000504           {$2} // wr:1+1, rd:0; store.slm.d32.a32
        add (8|M0)               r105.0<1>:f   r105.0<1;1,0>:f   r4.0<1;1,0>:f    {Compacted}
(~f1.0) goto (8|M0)                          L6568                  L6568                
L6536:
        mov (8|M0)               r106.0<1>:d   r107.0<1;1,0>:d                 
(W)     jmpi                                 L6352                                
L6568:
        join (8|M0)                          L6824                                
L6584:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$2.src}
        mov (8|M0)               r2.0<1>:ud    r105.0<1;1,0>:ud                 {F@1}
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r4.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r4.4<1>:f     r4.0<0;1,0>:f     r4.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r4.5<1>:f     r4.1<0;1,0>:f     r4.3<0;1,0>:f   
(W)     add (1|M0)               r66.2<1>:f    r4.4<0;1,0>:f     r4.5<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L6824                  L6824                
L6712:
(W)     add (1|M0)               r2.0<1>:f     r103.0<0;1,0>:f   -r104.0<0;1,0>:f {Compacted}
(W)     mul (1|M0)               r3.0<1>:f     r2.0<0;1,0>:f     1.442695e+00:f               {F@1}
(W)     math.exp (1|M0)          r7.0<1>:f     r3.0<0;1,0>:f                    {@1,$10}
(W)     send.slm (1|M0)          null     r71     r7:1    0x0            0x02008504           {$10} // wr:1+1, rd:0; store.slm.d32x1t.a32
(W)     send.slm (1|M0)          r4       r72     null:0  0x0            0x02108500           {$13} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mad (1|M0)               r5.0<1>:f     r66.2<0;0>:f      r7.0<0;0>:f       r4.0<0>:f        {Compacted,$13.dst}
(W)     send.slm (1|M0)          null     r72     r5:1    0x0            0x02008504           {A@1,$0} // wr:1+1, rd:0; store.slm.d32x1t.a32
(W)     send.slm (1|M0)          null     r69     r104:1  0x0            0x02008504           {$1} // wr:1+1, rd:0; store.slm.d32x1t.a32
L6824:
        join (8|M0)                          L9392                                
L6840:
        sync.nop                             null                             {Compacted,$2.src}
(W)     send.slm (1|M0)          r2       r61     null:0  0x0            0x0210001F           {$3} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:ud    0x0:ud                              {$12.src}
(W)     mov (2|M0)               r3.10<1>:ub   r61.11<0;1,0>:ub                
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$3.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$7} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     mov (1|M0)               r4.0<1>:ud    0x2840:uw                             
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r63.5<0;1,0>:ud   0x4:uw             
        sync.nop                             null                             {Compacted,$10.src}
(W)     send.slm (1|M0)          r7       r4      null:0  0x0            0x0210C500           {A@2,$6} // wr:1+0, rd:1; load.slm.d32x8t.a32
        mul (8|M0)               r108.0<1>:f   r90.0<1;1,0>:f    r7.0<0;1,0>:f    {Compacted,$6.dst}
        mul (8|M0)               r109.0<1>:f   r91.0<1;1,0>:f    r7.0<0;1,0>:f    {Compacted}
        mul (8|M0)               r110.0<1>:f   r88.0<1;1,0>:f    r7.1<0;1,0>:f    {Compacted}
        mul (8|M0)               r111.0<1>:f   r89.0<1;1,0>:f    r7.1<0;1,0>:f    {Compacted}
        mul (8|M0)               r112.0<1>:f   r86.0<1;1,0>:f    r7.2<0;1,0>:f    {Compacted}
        mul (8|M0)               r113.0<1>:f   r87.0<1;1,0>:f    r7.2<0;1,0>:f    {Compacted}
        mul (8|M0)               r114.0<1>:f   r84.0<1;1,0>:f    r7.3<0;1,0>:f    {Compacted}
        mul (8|M0)               r115.0<1>:f   r85.0<1;1,0>:f    r7.3<0;1,0>:f    {Compacted}
        mul (8|M0)               r116.0<1>:f   r82.0<1;1,0>:f    r7.4<0;1,0>:f    {Compacted}
        mul (8|M0)               r117.0<1>:f   r83.0<1;1,0>:f    r7.4<0;1,0>:f    {Compacted}
        mul (8|M0)               r118.0<1>:f   r80.0<1;1,0>:f    r7.5<0;1,0>:f    {Compacted}
        mul (8|M0)               r119.0<1>:f   r81.0<1;1,0>:f    r7.5<0;1,0>:f    {Compacted}
        mul (8|M0)               r120.0<1>:f   r78.0<1;1,0>:f    r7.6<0;1,0>:f    {Compacted}
        mul (8|M0)               r121.0<1>:f   r79.0<1;1,0>:f    r7.6<0;1,0>:f    {Compacted}
        mul (8|M0)               r122.0<1>:f   r76.0<1;1,0>:f    r7.7<0;1,0>:f    {Compacted}
        mul (8|M0)               r123.0<1>:f   r77.0<1;1,0>:f    r7.7<0;1,0>:f    {Compacted}
(f1.1)  goto (8|M0)                          L8624                  L8624                
L7144:
(W)     mov (1|M0)               r66.3<1>:d    4:w                              
(W)     mov (1|M0)               r66.4<1>:d    0:w                              
L7176:
(W)     shl (1|M0)               r2.0<1>:d     r66.4<0;1,0>:d    2:w               {Compacted,I@1}
(W)     mov (1|M0)               a0.0<1>:ud    r6.2<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$7.src}
(W)     add (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     10336:w               {I@2}
(W)     add (1|M0)               r66.5<1>:d    r66.3<0;1,0>:d    4:w              
(W)     send.slm (1|M0)          r4       r3      null:0  0x0            0x0210B500           {A@2,$5} // wr:1+0, rd:1; load.slm.d32x4t.a32
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r66.5<0;1,0>:ud   r63.6<0;1,0>:ud  {I@1}
(W)     mov (1|M0)               r66.6<1>:d    r66.3<0;1,0>:d                  
(W)     mul (4|M0)               acc0.0<1>:d   r4.0<1;1,0>:d     r63.8<0;1,0>:uw  {$5.dst}
(W)     mach (4|M0)              r7.0<1>:d     r4.0<1;1,0>:d     r63.4<0;1,0>:d   {A@7}
(W)     shl (1|M0)               r4.0<1>:d     r66.4<0;1,0>:d    5:w               {Compacted}
        sync.nop                             null                             {Compacted,$0.src}
(W)     add (1|M0)               r5.0<1>:d     r7.0<0;1,0>:d     r63.3<0;1,0>:d   {Compacted,I@2}
(W)     add (1|M0)               r6.4<1>:d     r7.1<0;1,0>:d     r63.3<0;1,0>:d  
(W)     shl (1|M0)               r8.0<1>:d     r5.0<0;1,0>:d     3:w               {Compacted,I@2}
(W)     add (1|M0)               r7.4<1>:d     r7.2<0;1,0>:d     r63.3<0;1,0>:d   {F@7}
        sync.allrd                           ($11,$12)                
(W)     send.ugm (1|M0)          r10      r8      null:0  a0.0        0x2220D500           {ExBSO,A@2,$14} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
(W)     shl (1|M0)               r9.0<1>:d     r6.4<0;1,0>:d     3:w               {Compacted}
(W)     add (1|M0)               r2.1<1>:d     r7.3<0;1,0>:d     r63.3<0;1,0>:d  
(W)     send.ugm (1|M0)          r14      r9      null:0  a0.0        0x2220D500           {ExBSO,A@2,$15} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
(W)     shl (1|M0)               r2.0<1>:d     r7.4<0;1,0>:d     3:w               {Compacted}
(W)     shl (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     3:w               {Compacted,I@2}
(W)     send.ugm (1|M0)          r18      r2      null:0  a0.0        0x2220D500           {ExBSO,A@2,$4} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r22      r3      null:0  a0.0        0x2220D500           {ExBSO,A@1,$9} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
(W)     add (1|M0)               r12.0<1>:d    r4.0<0;1,0>:d     8208:w              
(W)     add (1|M0)               r13.0<1>:d    r4.0<0;1,0>:d     8216:w              
(W)     add (1|M0)               r5.0<1>:d     r4.0<0;1,0>:d     8192:w              
(W)     add (1|M0)               r8.0<1>:d     r4.0<0;1,0>:d     8220:w               {$14.src}
(W)     send.slm (1|M0)          r17      r12     null:0  0x0            0x02109500           {A@4,$2} // wr:1+0, rd:1; load.slm.d32x2t.a32
(W)     send.slm (1|M0)          r20      r13     null:0  0x0            0x0210C500           {A@3,$11} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     send.slm (1|M0)          r16      r5      null:0  0x0            0x0210B500           {A@2,$12} // wr:1+0, rd:1; load.slm.d32x4t.a32
        sync.nop                             null                             {Compacted,$15.src}
(W)     send.slm (1|M0)          r9       r8      null:0  0x0            0x02108500           {A@1,$8} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     add (1|M0)               r7.0<1>:d     r4.0<0;1,0>:d     8248:w              
(W)     add (1|M0)               r2.0<1>:d     r4.0<0;1,0>:d     8252:w               {$4.src}
(W)     send.slm (1|M0)          r21      r7      null:0  0x0            0x0210C500           {A@2,$10} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     send.slm (1|M0)          r24      r2      null:0  0x0            0x02108500           {A@1,$13} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     add (1|M0)               r25.0<1>:d    r4.0<0;1,0>:d     8284:w              
(W)     add (1|M0)               r3.0<1>:d     r4.0<0;1,0>:d     8280:w               {$9.src}
(W)     send.slm (1|M0)          r29      r25     null:0  0x0            0x0210C500           {A@2,$0} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     send.slm (1|M0)          r28      r3      null:0  0x0            0x0210C500           {A@1,$1} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     add (1|M0)               r26.0<1>:d    r4.0<0;1,0>:d     8316:w              
        sync.nop                             null                             {Compacted,$12.src}
(W)     send.slm (1|M0)          r5       r26     null:0  0x0            0x02108500           {A@1,$3} // wr:1+0, rd:1; load.slm.d32x1t.a32
        sync.nop                             null                             {Compacted,$12.dst}
        mad (8|M0)               r27.0<1>:f    r108.0<1;0>:f     r10.0<1;0>:f      r16.0<0>:f       {Compacted,$14.dst}
        mad (8|M0)               acc1.0<1>:f   r109.0<1;0>:f     r11.0<1;0>:f      r16.0<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   r110.0<1;0>:f     r10.0<1;0>:f      r16.1<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r111.0<1;0>:f     r11.0<1;0>:f      r16.1<0>:f       {Compacted}
        mad (8|M0)               r32.0<1>:f    r112.0<1;0>:f     r10.0<1;0>:f      r16.2<0>:f       {Compacted}
        mad (8|M0)               r33.0<1>:f    r113.0<1;0>:f     r11.0<1;0>:f      r16.2<0>:f       {Compacted}
        mad (8|M0)               r7.0<1>:f     r114.0<1;0>:f     r10.0<1;0>:f      r16.3<0>:f       {Compacted,$10.src}
        mad (8|M0)               r2.0<1>:f     r115.0<1;0>:f     r11.0<1;0>:f      r16.3<0>:f       {Compacted,$13.src}
        mad (8|M0)               r34.0<1>:f    r116.0<1;0>:f     r10.0<1;0>:f      r17.0<0>:f       {Compacted,$2.dst}
        mad (8|M0)               r35.0<1>:f    r117.0<1;0>:f     r11.0<1;0>:f      r17.0<0>:f       {Compacted}
        mad (8|M0)               r3.0<1>:f     r118.0<1;0>:f     r10.0<1;0>:f      r17.1<0>:f       {Compacted,$1.src}
        mad (8|M0)               r4.0<1>:f     r119.0<1;0>:f     r11.0<1;0>:f      r17.1<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r120.0<1;0>:f     r10.0<1;0>:f      r20.0<0>:f       {Compacted,$11.dst}
        mad (8|M0)               r36.0<1>:f    r121.0<1;0>:f     r11.0<1;0>:f      r20.0<0>:f       {Compacted}
        mad (8|M0)               r37.0<1>:f    r122.0<1;0>:f     r10.0<1;0>:f      r9.0<0>:f        {Compacted,$8.dst}
        mad (8|M0)               r38.0<1>:f    r123.0<1;0>:f     r11.0<1;0>:f      r9.0<0>:f        {Compacted}
        mad (8|M0)               r12.0<1>:f    r27.0<1;0>:f      r14.0<1;0>:f      r20.2<0>:f       {Compacted,$15.dst}
        mad (8|M0)               r13.0<1>:f    acc1.0<1;0>:f     r15.0<1;0>:f      r20.2<0>:f       {Compacted}
        mad (8|M0)               r39.0<1>:f    acc2.0<1;0>:f     r14.0<1;0>:f      r20.3<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r15.0<1;0>:f      r20.3<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   r32.0<1;0>:f      r14.0<1;0>:f      r20.4<0>:f       {Compacted}
        mad (8|M0)               r42.0<1>:f    r33.0<1;0>:f      r15.0<1;0>:f      r20.4<0>:f       {Compacted}
        mad (8|M0)               r43.0<1>:f    r7.0<1;0>:f       r14.0<1;0>:f      r20.5<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   r2.0<1;0>:f       r15.0<1;0>:f      r20.5<0>:f       {Compacted}
        mad (8|M0)               r45.0<1>:f    r34.0<1;0>:f      r14.0<1;0>:f      r20.6<0>:f       {Compacted}
        sync.nop                             null                             {Compacted,$3.src}
        mad (8|M0)               r26.0<1>:f    acc0.0<1;0>:f     r14.0<1;0>:f      r21.0<0>:f       {Compacted,$10.dst}
        mad (8|M0)               r10.0<1>:f    r3.0<1;0>:f       r14.0<1;0>:f      r20.7<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r35.0<1;0>:f      r15.0<1;0>:f      r20.6<0>:f       {Compacted}
        mad (8|M0)               r11.0<1>:f    r4.0<1;0>:f       r15.0<1;0>:f      r20.7<0>:f       {Compacted}
        mad (8|M0)               r27.0<1>:f    r36.0<1;0>:f      r15.0<1;0>:f      r21.0<0>:f       {Compacted}
        mad (8|M0)               r30.0<1>:f    r37.0<1;0>:f      r14.0<1;0>:f      r24.0<0>:f       {Compacted,$13.dst}
        mad (8|M0)               r8.0<1>:f     r38.0<1;0>:f      r15.0<1;0>:f      r24.0<0>:f       {Compacted}
        mad (8|M0)               r16.0<1>:f    r12.0<1;0>:f      r18.0<1;0>:f      r21.2<0>:f       {Compacted,$4.dst}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r19.0<1;0>:f      r21.3<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r18.0<1;0>:f      r21.4<0>:f       {Compacted}
        mad (8|M0)               r7.0<1>:f     r13.0<1;0>:f      r19.0<1;0>:f      r21.2<0>:f       {Compacted}
        mad (8|M0)               r2.0<1>:f     r39.0<1;0>:f      r18.0<1;0>:f      r21.3<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r19.0<1;0>:f      r21.5<0>:f       {Compacted}
        mad (8|M0)               r32.0<1>:f    r45.0<1;0>:f      r18.0<1;0>:f      r21.6<0>:f       {Compacted}
        mad (8|M0)               r3.0<1>:f     r42.0<1;0>:f      r19.0<1;0>:f      r21.4<0>:f       {Compacted}
        mad (8|M0)               r4.0<1>:f     r43.0<1;0>:f      r18.0<1;0>:f      r21.5<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r19.0<1;0>:f      r21.6<0>:f       {Compacted}
        mad (8|M0)               r14.0<1>:f    r10.0<1;0>:f      r18.0<1;0>:f      r21.7<0>:f       {Compacted}
        mad (8|M0)               r15.0<1>:f    r11.0<1;0>:f      r19.0<1;0>:f      r21.7<0>:f       {Compacted}
        mad (8|M0)               r24.0<1>:f    r30.0<1;0>:f      r18.0<1;0>:f      r29.0<0>:f       {Compacted,$0.dst}
        mad (8|M0)               r12.0<1>:f    r26.0<1;0>:f      r18.0<1;0>:f      r28.0<0>:f       {Compacted,$1.dst}
        mad (8|M0)               r34.0<1>:f    r8.0<1;0>:f       r19.0<1;0>:f      r29.0<0>:f       {Compacted}
        mad (8|M0)               r13.0<1>:f    r27.0<1;0>:f      r19.0<1;0>:f      r28.0<0>:f       {Compacted}
        mad (8|M0)               r108.0<1>:f   r16.0<1;0>:f      r22.0<1;0>:f      r28.2<0>:f       {Compacted,$9.dst}
        mad (8|M0)               r111.0<1>:f   acc3.0<1;0>:f     r23.0<1;0>:f      r28.3<0>:f       {Compacted}
        mad (8|M0)               r112.0<1>:f   acc1.0<1;0>:f     r22.0<1;0>:f      r28.4<0>:f       {Compacted}
        mad (8|M0)               r109.0<1>:f   r7.0<1;0>:f       r23.0<1;0>:f      r28.2<0>:f       {Compacted}
        mad (8|M0)               r110.0<1>:f   r2.0<1;0>:f       r22.0<1;0>:f      r28.3<0>:f       {Compacted}
        mad (8|M0)               r115.0<1>:f   acc2.0<1;0>:f     r23.0<1;0>:f      r28.5<0>:f       {Compacted}
        mad (8|M0)               r116.0<1>:f   r32.0<1;0>:f      r22.0<1;0>:f      r28.6<0>:f       {Compacted}
        mad (8|M0)               r113.0<1>:f   r3.0<1;0>:f       r23.0<1;0>:f      r28.4<0>:f       {Compacted}
        mad (8|M0)               r114.0<1>:f   r4.0<1;0>:f       r22.0<1;0>:f      r28.5<0>:f       {Compacted}
        mad (8|M0)               r117.0<1>:f   acc0.0<1;0>:f     r23.0<1;0>:f      r28.6<0>:f       {Compacted}
        mad (8|M0)               r118.0<1>:f   r14.0<1;0>:f      r22.0<1;0>:f      r28.7<0>:f       {Compacted}
        mad (8|M0)               r119.0<1>:f   r15.0<1;0>:f      r23.0<1;0>:f      r28.7<0>:f       {Compacted}
        mad (8|M0)               r122.0<1>:f   r24.0<1;0>:f      r22.0<1;0>:f      r5.0<0>:f        {Compacted,$3.dst}
        mad (8|M0)               r120.0<1>:f   r12.0<1;0>:f      r22.0<1;0>:f      r29.7<0>:f       {Compacted}
        mad (8|M0)               r123.0<1>:f   r34.0<1;0>:f      r23.0<1;0>:f      r5.0<0>:f        {Compacted}
        mad (8|M0)               r121.0<1>:f   r13.0<1;0>:f      r23.0<1;0>:f      r29.7<0>:f       {Compacted}
(f1.0)  goto (8|M0)                          L8400                  L8400                
L8352:
(W)     mov (1|M0)               r66.4<1>:d    r66.3<0;1,0>:d                  
(W)     mov (1|M0)               r66.3<1>:d    r66.5<0;1,0>:d                  
(W)     jmpi                                 L7176                                
L8400:
        join (8|M0)                          L8624                                
L8416:
        mov (8|M0)               r90.0<1>:ud   r108.0<1;1,0>:ud                
        mov (8|M0)               r91.0<1>:ud   r109.0<1;1,0>:ud                
        mov (8|M0)               r88.0<1>:ud   r110.0<1;1,0>:ud                
        mov (8|M0)               r89.0<1>:ud   r111.0<1;1,0>:ud                
        mov (8|M0)               r86.0<1>:ud   r112.0<1;1,0>:ud                
        mov (8|M0)               r87.0<1>:ud   r113.0<1;1,0>:ud                 {F@7}
        mov (8|M0)               r84.0<1>:ud   r114.0<1;1,0>:ud                 {F@7}
        mov (8|M0)               r85.0<1>:ud   r115.0<1;1,0>:ud                
        mov (8|M0)               r82.0<1>:f    r116.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r83.0<1>:f    r117.0<1;1,0>:f                  {Compacted,F@7}
        mov (8|M0)               r80.0<1>:f    r118.0<1;1,0>:f                  {Compacted,F@7}
        mov (8|M0)               r81.0<1>:f    r119.0<1;1,0>:f                  {Compacted,F@7}
        mov (8|M0)               r78.0<1>:f    r120.0<1;1,0>:f                  {Compacted,F@7}
        mov (8|M0)               r79.0<1>:f    r121.0<1;1,0>:f                  {Compacted,F@6}
        mov (8|M0)               r76.0<1>:f    r122.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r77.0<1>:f    r123.0<1;1,0>:f                  {Compacted}
        goto (8|M0)                          L8624                  L8840                
L8624:
        join (8|M0)                          L8840                                
L8640:
        mov (8|M0)               r90.0<1>:ud   r108.0<1;1,0>:ud                
        mov (8|M0)               r91.0<1>:ud   r109.0<1;1,0>:ud                
        mov (8|M0)               r88.0<1>:ud   r110.0<1;1,0>:ud                
        mov (8|M0)               r89.0<1>:ud   r111.0<1;1,0>:ud                
        mov (8|M0)               r86.0<1>:ud   r112.0<1;1,0>:ud                
        mov (8|M0)               r87.0<1>:ud   r113.0<1;1,0>:ud                
        mov (8|M0)               r84.0<1>:ud   r114.0<1;1,0>:ud                
        mov (8|M0)               r85.0<1>:f    r115.0<1;1,0>:f                  {Compacted,I@7}
        mov (8|M0)               r82.0<1>:f    r116.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r83.0<1>:f    r117.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r80.0<1>:f    r118.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r81.0<1>:f    r119.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r78.0<1>:f    r120.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r79.0<1>:f    r121.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r76.0<1>:f    r122.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r77.0<1>:f    r123.0<1;1,0>:f                  {Compacted}
(W)     mov (1|M0)               r66.6<1>:d    0:w                              
L8840:
        join (8|M0)                          L9392                                
L8856:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r66.6<0;1,0>:ud   r63.6<0;1,0>:ud  {I@2}
(~f1.1) goto (8|M0)                          L9248                  L9248                
L8888:
(W)     shl (1|M0)               r2.0<1>:d     r66.6<0;1,0>:d    2:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.2<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$7.src}
(W)     add (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     10336:w               {I@2}
(W)     shl (1|M0)               r8.0<1>:d     r66.6<0;1,0>:d    5:w               {Compacted}
(W)     send.slm (1|M0)          r4       r3      null:0  0x0            0x02108500           {A@2,$5} // wr:1+0, rd:1; load.slm.d32x1t.a32
        sync.nop                             null                             {Compacted,$11.src}
(W)     add (1|M0)               r9.0<1>:d     r8.0<0;1,0>:d     8192:w               {I@1}
(W)     add (1|M0)               r66.6<1>:d    r66.6<0;1,0>:d    1:w              
        sync.nop                             null                             {Compacted,$12.src}
(W)     send.slm (1|M0)          r12      r9      null:0  0x0            0x0210C500           {A@2,$14} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r66.6<0;1,0>:ud   r63.6<0;1,0>:ud  {I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r4.0<0;1,0>:d     r63.8<0;1,0>:uw  {Compacted,$5.dst}
(W)     mach (1|M0)              r5.0<1>:d     r4.0<0;1,0>:d     r63.4<0;1,0>:d   {Compacted,$0.src}
(W)     add (1|M0)               r6.4<1>:d     r5.0<0;1,0>:d     r63.3<0;1,0>:d   {I@1}
(W)     shl (1|M0)               r7.0<1>:d     r6.4<0;1,0>:d     3:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          r10      r7      null:0  a0.0        0x2220D500           {ExBSO,A@1,$4} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$4.dst}
        mad (8|M0)               r90.0<1>:f    r90.0<1;0>:f      r10.0<1;0>:f      r12.0<0>:f       {Compacted,$14.dst}
        mad (8|M0)               r91.0<1>:f    r91.0<1;0>:f      r11.0<1;0>:f      r12.0<0>:f       {Compacted}
        mad (8|M0)               r88.0<1>:f    r88.0<1;0>:f      r10.0<1;0>:f      r12.1<0>:f       {Compacted}
        mad (8|M0)               r89.0<1>:f    r89.0<1;0>:f      r11.0<1;0>:f      r12.1<0>:f       {Compacted}
        mad (8|M0)               r86.0<1>:f    r86.0<1;0>:f      r10.0<1;0>:f      r12.2<0>:f       {Compacted}
        mad (8|M0)               r87.0<1>:f    r87.0<1;0>:f      r11.0<1;0>:f      r12.2<0>:f       {Compacted}
        mad (8|M0)               r84.0<1>:f    r84.0<1;0>:f      r10.0<1;0>:f      r12.3<0>:f       {Compacted}
        mad (8|M0)               r85.0<1>:f    r85.0<1;0>:f      r11.0<1;0>:f      r12.3<0>:f       {Compacted}
        mad (8|M0)               r82.0<1>:f    r82.0<1;0>:f      r10.0<1;0>:f      r12.4<0>:f       {Compacted}
        mad (8|M0)               r83.0<1>:f    r83.0<1;0>:f      r11.0<1;0>:f      r12.4<0>:f       {Compacted}
        mad (8|M0)               r80.0<1>:f    r80.0<1;0>:f      r10.0<1;0>:f      r12.5<0>:f       {Compacted}
        mad (8|M0)               r81.0<1>:f    r81.0<1;0>:f      r11.0<1;0>:f      r12.5<0>:f       {Compacted}
        mad (8|M0)               r78.0<1>:f    r78.0<1;0>:f      r10.0<1;0>:f      r12.6<0>:f       {Compacted}
        mad (8|M0)               r79.0<1>:f    r79.0<1;0>:f      r11.0<1;0>:f      r12.6<0>:f       {Compacted}
        mad (8|M0)               r76.0<1>:f    r76.0<1;0>:f      r10.0<1;0>:f      r12.7<0>:f       {Compacted}
        mad (8|M0)               r77.0<1>:f    r77.0<1;0>:f      r11.0<1;0>:f      r12.7<0>:f       {Compacted}
(f1.1)  goto.b (8|M0)                        L9248                  L8888                
L9248:
        join (8|M0)                          L9392                                
L9264:
(W)     send.slm (1|M0)          r2       r61     null:0  0x0            0x0210001F           {$9} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$7.src}
(W)     mov (2|M0)               r3.10<1>:ub   r61.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$9.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$15} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     add (1|M0)               r67.0<1>:d    r67.0<0;1,0>:d    1:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r67.0<0;1,0>:ud   r62.5<0;1,0>:ud  {I@1}
(f1.0)  goto.b (8|M0)                        L9392                  L2656                
L9392:
        join (8|M0)                          L11888                                
L9408:
(W)     shl (1|M0)               r66.7<1>:d    r62.0<0;1,0>:d    3:w               {Compacted}
(W)     shl (1|M0)               r67.1<1>:d    r63.1<0;1,0>:d    4:w               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r66.7<0;1,0>:d    r5.12<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r4.0<1>:d     r66.7<0;1,0>:d    r5.6<0;1,0>:d    {$2.src}
(W)     mov (1|M0)               a0.0<1>:ud    r6.0<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$1.src}
(W)     add3 (1|M0)              r69.1<1>:d    r4.0<0;0>:d       r62.1<0;0>:d      r66.0<0>:d       {I@2}
        cmp (8|M0)    (eq)f0.1   null<1>:w     r1.0<1;1,0>:w     0:w              
        sync.allrd                           ($3,$5,$6,$7,$8,$9,$10,$13)                
(W)     mad (1|M0)               r2.0<1>:d     r67.1<0;0>:d      r69.1<0;0>:d      258:w               {I@2}
        sync.allrd                           ($4,$12,$14,$15)                
(W)     shl (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r3      r90:2   a0.0        0x2200C704           {ExBSO,A@1,$1} // wr:1+2, rd:0; store.ugm.d64x8t.a32.bss[a0.0]
(~f0.1) goto (8|M0)                          L9752                  L9752                
L9600:
(W)     mov (1|M0)               r2.0<1>:ud    0x2820:uw                             
(W)     mov (1|M0)               r4.0<1>:ud    0x2800:uw                             
        sync.nop                             null                             {Compacted,$1.src}
(W)     send.slm (1|M0)          r3       r2      null:0  0x0            0x02108500           {A@2,$2} // wr:1+0, rd:1; load.slm.d32x1t.a32
        sync.nop                             null                             {Compacted,$0.src}
(W)     send.slm (1|M0)          r5       r4      null:0  0x0            0x02108500           {A@1,$3} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               a0.0<1>:ud    r6.0<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$10.src}
(W)     mad (1|M0)               r7.0<1>:ud    r62.12<0;0>:w     r69.1<0;0>:d      1032:w               {$6.src}
        sync.nop                             null                             {Compacted,$3.dst}
(W)     mov (1|M0)               r5.1<1>:f     r3.0<0;1,0>:f                    {Compacted,$2.dst}
(W)     send.ugm (1|M0)          null     r7      r5:1    a0.0        0x22009504           {ExBSO,A@1,$4} // wr:1+1, rd:0; store.ugm.d32x2t.a32.bss[a0.0]
L9752:
        join (8|M0)                          L11888                                
L9768:
(W)     add (1|M0)               r2.0<1>:d     r66.7<0;1,0>:d    1:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.0<0;1,0>:d                    {A@1}
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.12<0;1,0>:uw  {Compacted,I@2}
(W)     mach (1|M0)              r4.0<1>:d     r2.0<0;1,0>:d     r5.6<0;1,0>:d    {Compacted}
        cmp (8|M0)    (eq)f0.0   null<1>:w     r1.0<1;1,0>:w     1:w              
(W)     add3 (1|M0)              r69.2<1>:d    r4.0<0;0>:d       r62.1<0;0>:d      r66.0<0>:d       {I@2}
        sync.nop                             null                             {Compacted,$1.src}
(W)     mad (1|M0)               r3.0<1>:d     r67.1<0;0>:d      r69.2<0;0>:d      258:w               {I@1}
        sync.allrd                           ($0,$4)                
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r5      r88:2   a0.0        0x2200C704           {ExBSO,A@1,$5} // wr:1+2, rd:0; store.ugm.d64x8t.a32.bss[a0.0]
(~f0.0) goto (8|M0)                          L10064                  L10064                
L9920:
(W)     mov (1|M0)               r2.0<1>:ud    0x2824:uw                             
(W)     mov (1|M0)               r4.0<1>:ud    0x2804:uw                             
(W)     send.slm (1|M0)          r3       r2      null:0  0x0            0x02108500           {A@2,$7} // wr:1+0, rd:1; load.slm.d32x1t.a32
        sync.nop                             null                             {Compacted,$5.src}
(W)     send.slm (1|M0)          r5       r4      null:0  0x0            0x02108500           {A@1,$8} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               a0.0<1>:ud    r6.0<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$10.src}
(W)     mad (1|M0)               r7.0<1>:ud    r62.12<0;0>:w     r69.2<0;0>:d      1032:w               {$6.src}
        sync.nop                             null                             {Compacted,$8.dst}
(W)     mov (1|M0)               r5.1<1>:f     r3.0<0;1,0>:f                    {Compacted,$7.dst}
(W)     send.ugm (1|M0)          null     r7      r5:1    a0.0        0x22009504           {ExBSO,A@1,$9} // wr:1+1, rd:0; store.ugm.d32x2t.a32.bss[a0.0]
L10064:
        join (8|M0)                          L11888                                
L10080:
(W)     add (1|M0)               r2.0<1>:d     r66.7<0;1,0>:d    2:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.0<0;1,0>:d                    {A@1}
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.12<0;1,0>:uw  {Compacted,I@2}
(W)     mach (1|M0)              r4.0<1>:d     r2.0<0;1,0>:d     r5.6<0;1,0>:d    {Compacted}
        cmp (8|M0)    (eq)f1.1   null<1>:w     r1.0<1;1,0>:w     2:w              
(W)     add3 (1|M0)              r69.3<1>:d    r4.0<0;0>:d       r62.1<0;0>:d      r66.0<0>:d       {I@2}
(W)     mad (1|M0)               r3.0<1>:d     r67.1<0;0>:d      r69.3<0;0>:d      258:w               {I@1}
        sync.allrd                           ($5,$9)                
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r5      r86:2   a0.0        0x2200C704           {ExBSO,A@1,$13} // wr:1+2, rd:0; store.ugm.d64x8t.a32.bss[a0.0]
(~f1.1) goto (8|M0)                          L10368                  L10368                
L10224:
(W)     mov (1|M0)               r2.0<1>:ud    0x2828:uw                             
(W)     mov (1|M0)               r4.0<1>:ud    0x2808:uw                             
(W)     send.slm (1|M0)          r3       r2      null:0  0x0            0x02108500           {A@2,$14} // wr:1+0, rd:1; load.slm.d32x1t.a32
        sync.nop                             null                             {Compacted,$13.src}
(W)     send.slm (1|M0)          r5       r4      null:0  0x0            0x02108500           {A@1,$15} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               a0.0<1>:ud    r6.0<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$10.src}
(W)     mad (1|M0)               r7.0<1>:ud    r62.12<0;0>:w     r69.3<0;0>:d      1032:w               {$6.src}
        sync.nop                             null                             {Compacted,$15.dst}
(W)     mov (1|M0)               r5.1<1>:f     r3.0<0;1,0>:f                    {Compacted,$14.dst}
(W)     send.ugm (1|M0)          null     r7      r5:1    a0.0        0x22009504           {ExBSO,A@1,$2} // wr:1+1, rd:0; store.ugm.d32x2t.a32.bss[a0.0]
L10368:
        join (8|M0)                          L11888                                
L10384:
(W)     add (1|M0)               r2.0<1>:d     r66.7<0;1,0>:d    3:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.0<0;1,0>:d                    {A@1}
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.12<0;1,0>:uw  {Compacted,I@2}
(W)     mach (1|M0)              r4.0<1>:d     r2.0<0;1,0>:d     r5.6<0;1,0>:d    {Compacted}
        cmp (8|M0)    (eq)f1.0   null<1>:w     r1.0<1;1,0>:w     3:w              
(W)     add3 (1|M0)              r69.4<1>:d    r4.0<0;0>:d       r62.1<0;0>:d      r66.0<0>:d       {I@2}
(W)     mad (1|M0)               r3.0<1>:d     r67.1<0;0>:d      r69.4<0;0>:d      258:w               {I@1}
        sync.allrd                           ($2,$13)                
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r5      r84:2   a0.0        0x2200C704           {ExBSO,A@1,$3} // wr:1+2, rd:0; store.ugm.d64x8t.a32.bss[a0.0]
(~f1.0) goto (8|M0)                          L10672                  L10672                
L10528:
(W)     mov (1|M0)               r2.0<1>:ud    0x282C:uw                             
(W)     mov (1|M0)               r4.0<1>:ud    0x280C:uw                             
(W)     send.slm (1|M0)          r3       r2      null:0  0x0            0x02108500           {A@2,$0} // wr:1+0, rd:1; load.slm.d32x1t.a32
        sync.nop                             null                             {Compacted,$3.src}
(W)     send.slm (1|M0)          r5       r4      null:0  0x0            0x02108500           {A@1,$1} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               a0.0<1>:ud    r6.0<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$10.src}
(W)     mad (1|M0)               r7.0<1>:ud    r62.12<0;0>:w     r69.4<0;0>:d      1032:w               {$6.src}
        sync.nop                             null                             {Compacted,$1.dst}
(W)     mov (1|M0)               r5.1<1>:f     r3.0<0;1,0>:f                    {Compacted,$0.dst}
(W)     send.ugm (1|M0)          null     r7      r5:1    a0.0        0x22009504           {ExBSO,A@1,$4} // wr:1+1, rd:0; store.ugm.d32x2t.a32.bss[a0.0]
L10672:
        join (8|M0)                          L11888                                
L10688:
(W)     add (1|M0)               r2.0<1>:d     r66.7<0;1,0>:d    4:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.0<0;1,0>:d                    {A@1}
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.12<0;1,0>:uw  {Compacted,I@2}
(W)     mach (1|M0)              r4.0<1>:d     r2.0<0;1,0>:d     r5.6<0;1,0>:d    {Compacted}
        cmp (8|M0)    (eq)f0.1   null<1>:w     r1.0<1;1,0>:w     4:w              
(W)     add3 (1|M0)              r69.5<1>:d    r4.0<0;0>:d       r62.1<0;0>:d      r66.0<0>:d       {I@2}
(W)     mad (1|M0)               r3.0<1>:d     r67.1<0;0>:d      r69.5<0;0>:d      258:w               {I@1}
        sync.allrd                           ($3,$4)                
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r5      r82:2   a0.0        0x2200C704           {ExBSO,A@1,$7} // wr:1+2, rd:0; store.ugm.d64x8t.a32.bss[a0.0]
(~f0.1) goto (8|M0)                          L10976                  L10976                
L10832:
(W)     mov (1|M0)               r2.0<1>:ud    0x2830:uw                             
(W)     mov (1|M0)               r4.0<1>:ud    0x2810:uw                             
(W)     send.slm (1|M0)          r3       r2      null:0  0x0            0x02108500           {A@2,$8} // wr:1+0, rd:1; load.slm.d32x1t.a32
        sync.nop                             null                             {Compacted,$7.src}
(W)     send.slm (1|M0)          r5       r4      null:0  0x0            0x02108500           {A@1,$9} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               a0.0<1>:ud    r6.0<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$10.src}
(W)     mad (1|M0)               r7.0<1>:ud    r62.12<0;0>:w     r69.5<0;0>:d      1032:w               {$6.src}
        sync.nop                             null                             {Compacted,$9.dst}
(W)     mov (1|M0)               r5.1<1>:f     r3.0<0;1,0>:f                    {Compacted,$8.dst}
(W)     send.ugm (1|M0)          null     r7      r5:1    a0.0        0x22009504           {ExBSO,A@1,$14} // wr:1+1, rd:0; store.ugm.d32x2t.a32.bss[a0.0]
L10976:
        join (8|M0)                          L11888                                
L10992:
(W)     add (1|M0)               r2.0<1>:d     r66.7<0;1,0>:d    5:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.0<0;1,0>:d                    {A@1}
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.12<0;1,0>:uw  {Compacted,I@2}
(W)     mach (1|M0)              r4.0<1>:d     r2.0<0;1,0>:d     r5.6<0;1,0>:d    {Compacted}
        cmp (8|M0)    (eq)f0.0   null<1>:w     r1.0<1;1,0>:w     5:w              
(W)     add3 (1|M0)              r69.6<1>:d    r4.0<0;0>:d       r62.1<0;0>:d      r66.0<0>:d       {I@2}
(W)     mad (1|M0)               r3.0<1>:d     r67.1<0;0>:d      r69.6<0;0>:d      258:w               {I@1}
        sync.allrd                           ($7,$14)                
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r5      r80:2   a0.0        0x2200C704           {ExBSO,A@1,$15} // wr:1+2, rd:0; store.ugm.d64x8t.a32.bss[a0.0]
(~f0.0) goto (8|M0)                          L11280                  L11280                
L11136:
(W)     mov (1|M0)               r2.0<1>:ud    0x2834:uw                             
(W)     mov (1|M0)               r4.0<1>:ud    0x2814:uw                             
(W)     send.slm (1|M0)          r3       r2      null:0  0x0            0x02108500           {A@2,$5} // wr:1+0, rd:1; load.slm.d32x1t.a32
        sync.nop                             null                             {Compacted,$15.src}
(W)     send.slm (1|M0)          r5       r4      null:0  0x0            0x02108500           {A@1,$13} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               a0.0<1>:ud    r6.0<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$10.src}
(W)     mad (1|M0)               r7.0<1>:ud    r62.12<0;0>:w     r69.6<0;0>:d      1032:w               {$6.src}
        sync.nop                             null                             {Compacted,$13.dst}
(W)     mov (1|M0)               r5.1<1>:f     r3.0<0;1,0>:f                    {Compacted,$5.dst}
(W)     send.ugm (1|M0)          null     r7      r5:1    a0.0        0x22009504           {ExBSO,A@1,$0} // wr:1+1, rd:0; store.ugm.d32x2t.a32.bss[a0.0]
L11280:
        join (8|M0)                          L11888                                
L11296:
(W)     add (1|M0)               r2.0<1>:d     r66.7<0;1,0>:d    6:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.0<0;1,0>:d                    {A@1}
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.12<0;1,0>:uw  {Compacted,I@2}
(W)     mach (1|M0)              r4.0<1>:d     r2.0<0;1,0>:d     r5.6<0;1,0>:d    {Compacted}
        cmp (8|M0)    (eq)f1.1   null<1>:w     r1.0<1;1,0>:w     6:w              
(W)     add3 (1|M0)              r69.7<1>:d    r4.0<0;0>:d       r62.1<0;0>:d      r66.0<0>:d       {I@2}
(W)     mad (1|M0)               r3.0<1>:d     r67.1<0;0>:d      r69.7<0;0>:d      258:w               {I@1}
        sync.allrd                           ($0,$15)                
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r5      r78:2   a0.0        0x2200C704           {ExBSO,A@1,$1} // wr:1+2, rd:0; store.ugm.d64x8t.a32.bss[a0.0]
(~f1.1) goto (8|M0)                          L11584                  L11584                
L11440:
(W)     mov (1|M0)               r2.0<1>:ud    0x2838:uw                             
(W)     mov (1|M0)               r4.0<1>:ud    0x2818:uw                             
(W)     send.slm (1|M0)          r3       r2      null:0  0x0            0x02108500           {A@2,$2} // wr:1+0, rd:1; load.slm.d32x1t.a32
        sync.nop                             null                             {Compacted,$1.src}
(W)     send.slm (1|M0)          r5       r4      null:0  0x0            0x02108500           {A@1,$3} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               a0.0<1>:ud    r6.0<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$10.src}
(W)     mad (1|M0)               r7.0<1>:ud    r62.12<0;0>:w     r69.7<0;0>:d      1032:w               {$6.src}
        sync.nop                             null                             {Compacted,$3.dst}
(W)     mov (1|M0)               r5.1<1>:f     r3.0<0;1,0>:f                    {Compacted,$2.dst}
(W)     send.ugm (1|M0)          null     r7      r5:1    a0.0        0x22009504           {ExBSO,A@1,$4} // wr:1+1, rd:0; store.ugm.d32x2t.a32.bss[a0.0]
L11584:
        join (8|M0)                          L11888                                
L11600:
(W)     add (1|M0)               r2.0<1>:d     r66.7<0;1,0>:d    7:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.0<0;1,0>:d                    {A@1}
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.12<0;1,0>:uw  {Compacted,I@2}
(W)     mach (1|M0)              r4.0<1>:d     r2.0<0;1,0>:d     r5.6<0;1,0>:d    {Compacted}
        cmp (8|M0)    (eq)f1.0   null<1>:w     r1.0<1;1,0>:w     7:w              
(W)     add3 (1|M0)              r72.1<1>:d    r4.0<0;0>:d       r62.1<0;0>:d      r66.0<0>:d       {I@2}
(W)     mad (1|M0)               r3.0<1>:d     r67.1<0;0>:d      r72.1<0;0>:d      258:w               {I@1}
        sync.allrd                           ($1,$4)                
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r5      r76:2   a0.0        0x2200C704           {ExBSO,A@1,$8} // wr:1+2, rd:0; store.ugm.d64x8t.a32.bss[a0.0]
(~f1.0) goto (8|M0)                          L11888                  L11888                
L11744:
(W)     mov (1|M0)               r2.0<1>:ud    0x283C:uw                             
(W)     mov (1|M0)               r4.0<1>:ud    0x281C:uw                             
(W)     send.slm (1|M0)          r3       r2      null:0  0x0            0x02108500           {A@2,$9} // wr:1+0, rd:1; load.slm.d32x1t.a32
        sync.nop                             null                             {Compacted,$8.src}
(W)     send.slm (1|M0)          r5       r4      null:0  0x0            0x02108500           {A@1,$13} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               a0.0<1>:ud    r6.0<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$10.src}
(W)     mad (1|M0)               r7.0<1>:ud    r62.12<0;0>:w     r72.1<0;0>:d      1032:w               {$6.src}
        sync.nop                             null                             {Compacted,$13.dst}
(W)     mov (1|M0)               r5.1<1>:f     r3.0<0;1,0>:f                    {Compacted,$9.dst}
(W)     send.ugm (1|M0)          null     r7      r5:1    a0.0        0x22009504           {ExBSO,A@1,$14} // wr:1+1, rd:0; store.ugm.d32x2t.a32.bss[a0.0]
L11888:
        join (8|M0)                          L11904                                
L11904:
(W)     mov (8|M0)               r127.0<1>:f   r61.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L11928:
(W)     mov (16|M0)              null<1>:ud    0x124B0F5C:ud                             
(W)     mov (16|M0)              null<1>:ud    0x81797F1E:ud                             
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
