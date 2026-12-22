// Variant grf256: the shipped attn_g8.cl compiled with -cl-intel-256-GRF-per-thread (256 GRF, was 128); not hand-edited.
L0:
(W)     mov (8|M0)               r255.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r255.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     and (1|M0)               r255.0<1>:uw  r0.4<0;1,0>:uw    0xFF:uw             
(W)     add (1|M0)               r255.2<1>:ud  r255.2<0;1,0>:ud  0x40:ud              {I@2}
(W)     add (1|M0)               r255.2<1>:ud  r255.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     mad (1|M0)               r255.2<1>:ud  r255.2<0;0>:ud    r255.0<0;0>:uw    0x60:uw              {I@1}
(W)     mov (8|M0)               r4.0<1>:ud    r1.0<1;1,0>:ud                  
(W)     send.dc0 (8|M0)          r1       r255    null:0  0x0            0x022843FD           {A@1,$0} // wr:1h+0, rd:2; oword aligned block read x4
(W)     add (1|M0)               r255.2<1>:ud  r255.2<0;1,0>:ud  0x40:uw              {$0.src}
(W)     send.dc0 (8|M0)          r3       r255    null:0  0x0            0x021842FD           {A@1,$1} // wr:1h+0, rd:1; oword aligned block read x2
        nop                    
        nop                    
(W)     mov (8|M0)               r255.0<1>:ud  0x0:ud                              {$1.src}
(W)     and (1|M0)               r255.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r255.2<1>:ud  r255.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r5       r255    null:0  0x0            0x022843FD           {A@1,$2} // wr:1h+0, rd:2; oword aligned block read x4
(W)     mov (8|M0)               r61.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     mov (1|M0)               a0.0<1>:ud    r6.2<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$1.dst}
(W)     shl (1|M0)               r3.0<1>:ud    r61.6<0;1,0>:d    4:w               {I@3}
(W)     mul (1|M0)               acc0.0<1>:d   r61.6<0;1,0>:d    r5.4<0;1,0>:uw  
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r5.5<0;1,0>:d     0:w              
(W)     mov (1|M0)               r62.0<1>:d    r61.1<0;1,0>:d                  
(W)     mach (1|M0)              r63.0<1>:d    r61.6<0;1,0>:d    r5.2<0;1,0>:d   
(W)     mov (1|M0)               r62.1<1>:d    r61.7<0;1,0>:d                  
(W)     mov (8|M0)               r64.0<1>:w    0x76543210:v                              
(W)     send.ugm (1|M0)          r4       r3      null:0  a0.0        0x22108500           {ExBSO,A@7,$3} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$0.dst}
(W)     shl (1|M0)               r2.0<1>:d     r63.0<0;1,0>:d    3:w               {Compacted,I@3}
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.10<0;1,0>:uw  {Compacted,I@1}
(W)     mach (1|M0)              r66.0<1>:d    r2.0<0;1,0>:d     r5.5<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               r62.2<1>:d    r4.0<0;1,0>:d                    {$3.dst}
(W)     add (1|M0)               r5.0<1>:d     r62.2<0;1,0>:d    64:w               {Compacted,I@1}
(W)     shr (1|M0)               r62.3<1>:ud   r5.0<0;1,0>:ud    6:w               {I@1}
(~f1.0) goto (8|M0)                          L576                  L576                
L544:
(W)     mov (1|M0)               r62.4<1>:d    -1:w                              
        goto (8|M0)                          L576                  L1016                
L576:
        join (8|M0)                          L1016                                
L592:
(W)     add (1|M0)               r2.0<1>:d     r62.3<0;1,0>:d    r5.5<0;1,0>:d    {I@5}
(W)     add3 (1|M0)              r2.1<1>:d     r62.3<0;0>:d      r5.5<0;0>:d       -1:w              
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r4.0<1>:f     r5.5<0;1,0>:ud                   {Compacted,A@1}
(W)     mov (1|M0)               r3.3<1>:f     0xB4C00000:f                               {Compacted}
(W)     mov (1|M0)               r3.2<1>:f     r2.1<0;1,0>:ud                   {I@2}
(W)     math.inv (1|M0)          r4.1<1>:f     r4.0<0;1,0>:f                    {@3,$4}
(W)     mov (1|M0)               r2.2<1>:ud    r4.0<0;1,0>:f                    {$4.dst}
(W)     mov (1|M0)               r8.0<1>:ud    r3.2<0;1,0>:f                    {F@1}
(W)     mad (1|M0)               r5.0<1>:f     r4.1<0;0>:f       r3.3<0;0>:f       r4.1<0>:f       
(W)     add (1|M0)               r3.0<1>:d     r5.5<0;1,0>:d     -r2.2<0;1,0>:d   {I@2}
(W)     add3 (1|M0)              r3.1<1>:d     r2.0<0;0>:d       -r8.0<0;0>:d      -1:w               {I@2}
(W)     mul (1|M0)               r5.1<1>:f     r3.2<0;1,0>:f     r5.0<0;1,0>:f    {F@1}
(W)     mov (1|M0)               r9.0<1>:f     r3.0<0;1,0>:ud                   {Compacted,I@2}
(W)     mov (1|M0)               r9.1<1>:f     r3.1<0;1,0>:ud                   {Compacted,I@1}
(W)     mov (1|M0)               r6.3<1>:ud    r5.1<0;1,0>:f                    {F@3}
(W)     mov (1|M0)               r6.4<1>:f     r6.3<0;1,0>:ud                   {I@1}
(W)     mad (1|M0)               r6.5<1>:f     r3.2<0;0>:f       r6.4<0;0>:f       -r4.0<0>:f       {F@1}
(W)     mad (1|M0)               r2.1<1>:f     r9.1<0;0>:f       r6.4<0;0>:f       -r9.0<0>:f      
(W)     add (1|M0)               r7.0<1>:f     r6.5<0;1,0>:f     r2.1<0;1,0>:f    {F@1}
(W)     mul (1|M0)               r10.0<1>:f    r5.0<0;1,0>:f     r7.0<0;1,0>:f    {Compacted,F@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r11.0<1>:ud   r10.0<0;1,0>:f                   {A@1}
(W)     add (1|M0)               r11.1<1>:d    r11.0<0;1,0>:d    r6.3<0;1,0>:d    {I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r11.1<0;1,0>:d    r5.10<0;1,0>:uw  {I@1}
(W)     mach (1|M0)              r8.0<1>:d     r11.1<0;1,0>:d    r5.5<0;1,0>:d   
(W)     add3 (1|M0)              r12.0<1>:d    r2.0<0;0>:d       -r8.0<0;0>:d      -1:w               {I@1}
(W)     cmp (1|M0)    (ge)f0.1   r13.0<1>:ud   r12.0<0;1,0>:ud   r5.5<0;1,0>:ud   {I@1}
(W)     add3 (1|M0)              r62.4<1>:d    r11.0<0;0>:d      r6.3<0;0>:d       -r13.0<0>:d      {I@1}
L1016:
        join (8|M0)                          L1032                                
L1032:
(W)     mul (1|M0)               acc0.0<1>:d   r62.1<0;1,0>:d    r62.8<0;1,0>:uw  {I@2}
        mov (8|M0)               r67.0<1>:d    r1.0<1;1,0>:uw                  
(W)     mov (1|M0)               r62.6<1>:d    1024:w                              
(W)     mach (1|M0)              r65.0<1>:d    r62.1<0;1,0>:d    r62.4<0;1,0>:d  
(W)     add (1|M0)               r2.0<1>:d     r65.0<0;1,0>:d    r62.4<0;1,0>:d   {Compacted,I@1}
(W)     sel (1|M0)    (lt)f0.0   r62.5<1>:ud   r62.3<0;1,0>:ud   r2.0<0;1,0>:ud   {I@1}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r65.0<0;1,0>:ud   r62.5<0;1,0>:ud  {I@1}
(f0.0)  goto (8|M0)                          L1320                  L1320                
L1152:
        cmp (8|M0)    (lt)f0.1   null<1>:uw    r1.0<1;1,0>:uw    0x8:uw             
(~f0.1) goto (8|M0)                          L1320                  L11648                
L1184:
(W)     shl (1|M0)               r2.0<1>:d     r62.0<0;1,0>:d    3:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
        mov (8|M0)               r9.0<1>:f     -inf:f                               {Compacted}
        mov (8|M0)               r10.0<1>:d    0:w                              
        or (8|M0)                r4.0<1>:d     r2.0<0;1,0>:d     r67.0<1;1,0>:d   {Compacted,I@3}
(W)     mul (8|M0)               acc0.0<1>:d   r4.0<1;1,0>:d     r5.10<0;1,0>:uw  {Compacted,I@1}
        mach (8|M0)              r4.0<1>:d     r4.0<1;1,0>:d     r5.5<0;1,0>:d    {Compacted}
        add3 (8|M0)              r8.0<1>:d     r66.0<0;0>:d      r4.0<1;0>:d       r62.1<0>:d       {I@1}
        mad (8|M0)               r3.0<1>:d     r62.12<0;0>:w     r8.0<1;0>:d       1032:w               {I@1}
        send.ugm (8|M0)          null     r3      r9:2    a0.0        0x22001504           {ExBSO,A@1,$5} // wr:1+2, rd:0; store.ugm.d32x2.a32.bss[a0.0]
        goto (8|M0)                          L1320                  L11648                
L1320:
        join (8|M0)                          L11648                                
L1336:
        cmp (8|M0)    (lt)f0.0   null<1>:uw    r1.0<1;1,0>:uw    0x200:uw             
(~f0.0) goto (8|M0)                          L2160                  L2160                
L1368:
(W)     add (1|M0)               r2.0<1>:d     r63.0<0;1,0>:d    r62.0<0;1,0>:d   {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        shl (8|M0)               r4.0<1>:w     r1.0<1;1,0>:w     4:w              
        cmp (8|M0)    (lt)f1.1   null<1>:uw    r1.0<1;1,0>:uw    0x180:uw             
(W)     shl (1|M0)               r62.7<1>:d    r2.0<0;1,0>:d     9:w               {Compacted,I@4}
        mov (8|M0)               r11.0<1>:ud   r4.0<1;1,0>:uw                   {I@3}
        or (8|M0)                acc0.0<1>:d   r62.7<0;1,0>:d    r67.0<1;1,0>:d   {I@2}
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   4:w               {$5.src}
        send.ugm (8|M0)          r7       r3      null:0  a0.0        0x22403500           {ExBSO,A@1,$6} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.slm (8|M0)          null     r11     r7:4    0x0            0x02003504           {$6} // wr:1+4, rd:0; store.slm.d32x4.a32
(~f1.1) goto (8|M0)                          L1912                  L1912                
L1528:
        add (8|M0)               acc0.0<1>:d   r67.0<1;1,0>:d    128:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        cmp (8|M0)    (lt)f1.0   null<1>:uw    r1.0<1;1,0>:uw    0x100:uw             
        or (8|M0)                acc2.0<1>:d   acc0.0<1;1,0>:d   r62.7<0;1,0>:d  
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   4:w              
        shl (8|M0)               r3.0<1>:d     acc2.0<1;1,0>:d   4:w              
        sync.nop                             null                             {Compacted,$6.src}
        send.ugm (8|M0)          r7       r3      null:0  a0.0        0x22403500           {ExBSO,A@1,$7} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.slm (8|M0)          null     r2      r7:4    0x0            0x02003504           {$7} // wr:1+4, rd:0; store.slm.d32x4.a32
(~f1.0) goto (8|M0)                          L1912                  L1912                
L1672:
        add (8|M0)               acc0.0<1>:d   r67.0<1;1,0>:d    256:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        cmp (8|M0)    (lt)f0.1   null<1>:uw    r1.0<1;1,0>:uw    0x80:uw             
        or (8|M0)                acc2.0<1>:d   acc0.0<1;1,0>:d   r62.7<0;1,0>:d  
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   4:w               {$7.src}
        shl (8|M0)               r3.0<1>:d     acc2.0<1;1,0>:d   4:w              
        send.ugm (8|M0)          r7       r3      null:0  a0.0        0x22403500           {ExBSO,A@1,$8} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.slm (8|M0)          null     r2      r7:4    0x0            0x02003504           {$8} // wr:1+4, rd:0; store.slm.d32x4.a32
(~f0.1) goto (8|M0)                          L1912                  L1912                
L1808:
        add (8|M0)               acc0.0<1>:d   r67.0<1;1,0>:d    384:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        or (8|M0)                acc2.0<1>:d   acc0.0<1;1,0>:d   r62.7<0;1,0>:d  
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   4:w               {$8.src}
        shl (8|M0)               r3.0<1>:d     acc2.0<1;1,0>:d   4:w              
        send.ugm (8|M0)          r7       r3      null:0  a0.0        0x22403500           {ExBSO,A@1,$9} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.slm (8|M0)          null     r2      r7:4    0x0            0x02003504           {$9} // wr:1+4, rd:0; store.slm.d32x4.a32
L1912:
        join (8|M0)                          L2160                                
L1928:
        cmp (8|M0)    (lt)f0.0   null<1>:uw    r1.0<1;1,0>:uw    0x8:uw             
(~f0.0) goto (8|M0)                          L2160                  L2160                
L1960:
        sync.allrd                           ($8,$9)                
        shl (8|M0)               r2.0<1>:w     r1.0<1;1,0>:w     2:w               {$7.src}
        mov (8|M0)               r7.0<1>:f     -inf:f                               {Compacted,$6.src}
        mov (8|M0)               r10.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r12.0<1>:f    1.0:f                               {Compacted}
        or (8|M0)                r3.0<1>:w     r2.0<1;1,0>:w     10240:w               {I@1}
        or (8|M0)                r8.0<1>:w     r2.0<1;1,0>:w     10272:w              
        or (8|M0)                r2.0<1>:w     r2.0<1;1,0>:w     10304:w              
        mov (8|M0)               r4.0<1>:ud    r3.0<1;1,0>:uw                   {I@3}
        mov (8|M0)               r9.0<1>:ud    r8.0<1;1,0>:uw                   {I@3}
        mov (8|M0)               r11.0<1>:ud   r2.0<1;1,0>:uw                   {I@3}
        send.slm (8|M0)          null     r4      r7:1    0x0            0x02000504           {A@3,$10} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r9      r10:1   0x0            0x02000504           {A@2,$11} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r11     r12:1   0x0            0x02000504           {A@1,$12} // wr:1+1, rd:0; store.slm.d32.a32
L2160:
        join (8|M0)                          L11648                                
L2176:
        sync.allrd                           ($7,$8,$9)                
(W)     send.slm (1|M0)          r2       r61     null:0  0x0            0x0210001F           {$13} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$5.src}
(W)     mov (2|M0)               r3.10<1>:ub   r61.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$13.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$14} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     mov (1|M0)               r63.2<1>:d    r61.8<0;1,0>:ub                 
        mov (8|M0)               r71.0<1>:d    r64.0<1;1,0>:uw                 
        cmp (8|M0)    (eq)f0.1   null<1>:w     r64.0<1;1,0>:w    0:w              
(W)     shl (1|M0)               r63.1<1>:d    r5.2<0;1,0>:d     10:w              
(W)     cmp (8|M0)    (lt)f0.0   null<1>:uw    r61.8<0;1,0>:ub   0x8:uw             
(W)     shl (1|M0)               r63.3<1>:d    r63.2<0;1,0>:d    2:w               {I@5}
(W)     shl (1|M0)               r63.5<1>:d    r5.2<0;1,0>:d     7:w              
(W)     shl (1|M0)               r63.6<1>:d    r5.2<0;1,0>:d     9:w              
(W)     shl (1|M0)               r63.7<1>:d    r5.2<0;1,0>:d     11:w              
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
(W)     shl (1|M0)               r63.4<1>:d    r63.2<0;1,0>:d    3:w              
        shl (8|M0)               r72.0<1>:d    r71.0<1;1,0>:d    4:w               {Compacted,I@7}
(W)     or (1|M0)                r68.0<1>:d    r63.3<0;1,0>:d    10240:w               {I@6}
(W)     add (1|M0)               r69.0<1>:d    r63.3<0;1,0>:d    10304:w              
(W)     add (1|M0)               r70.0<1>:d    r63.3<0;1,0>:d    10272:w              
L2624:
(W)     shl (1|M0)               r64.4<1>:d    r65.0<0;1,0>:d    6:w               {Compacted}
(W)     add3 (1|M0)              r64.5<1>:d    r62.2<0;0>:d      -r64.4<0;0>:d     1:w               {I@1}
(W)     sel (1|M0)    (lt)f0.0   r64.6<1>:ud   r64.5<0;1,0>:ud   0x40:uw              {I@1}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r64.6<0;1,0>:ud   r63.2<0;1,0>:ud  {I@1}
(~f1.1) goto (8|M0)                          L5528                  L5528                
L2696:
(W)     add (1|M0)               r2.0<1>:d     r64.4<0;1,0>:d    r63.2<0;1,0>:d  
(W)     mov (1|M0)               r64.7<1>:d    r63.2<0;1,0>:d                  
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.4<0;1,0>:uw   {Compacted,I@2}
        sync.nop                             null                             {Compacted,$15.src}
(W)     mach (1|M0)              r3.0<1>:d     r2.0<0;1,0>:d     r5.2<0;1,0>:d    {Compacted,$14.src}
        sync.nop                             null                             {Compacted,$10.src}
(W)     add (1|M0)               r4.0<1>:d     r3.0<0;1,0>:d     r62.0<0;1,0>:d   {Compacted,I@1}
(W)     shl (1|M0)               r5.0<1>:d     r4.0<0;1,0>:d     6:w               {Compacted,I@1}
        or (8|M0)                r73.0<1>:d    r5.0<0;1,0>:d     r71.0<1;1,0>:d   {Compacted,I@1}
L2784:
        mov (8|M0)               r74.0<1>:ud   0x0:ud                             
        mov (8|M0)               r75.0<1>:ud   0x0:ud                             
        mov (8|M0)               r92.0<1>:ud   0x0:ud                             
        mov (8|M0)               r93.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r94.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r95.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r96.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r97.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r65.1<1>:d    0:w                              
L2888:
        sync.nop                             null                             {Compacted,$1.src}
(W)     shl (1|M0)               r2.0<1>:d     r65.1<0;1,0>:d    3:w               {Compacted,I@1}
(W)     mov (1|M0)               a0.0<1>:ud    r6.0<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r4.0<1>:d     r65.1<0;1,0>:d    7:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r65.1<0;1,0>:ud   0x7:uw             
        add (8|M0)               acc0.0<1>:d   r73.0<1;1,0>:d    r2.0<0;1,0>:d    {I@4}
(W)     or (1|M0)                r4.1<1>:d     r4.0<0;1,0>:d     1024:w               {Compacted,I@3}
(W)     or (1|M0)                r4.2<1>:d     r4.0<0;1,0>:d     2048:w              
(W)     or (1|M0)                r4.3<1>:d     r4.0<0;1,0>:d     3072:w              
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   4:w              
(W)     or (1|M0)                r4.4<1>:d     r4.0<0;1,0>:d     4096:w              
(W)     or (1|M0)                r4.5<1>:d     r4.0<0;1,0>:d     5120:w              
(W)     or (1|M0)                r4.6<1>:d     r4.0<0;1,0>:d     6144:w              
(W)     or (1|M0)                r4.7<1>:d     r4.0<0;1,0>:d     7168:w              
        sync.allrd                           ($6,$11,$12)                
        send.ugm (8|M0)          r8       r3      null:0  a0.0        0x22403500           {ExBSO,A@5,$2} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        add (8|M0)               r2.0<1>:d     r72.0<1;1,0>:d    r4.0<0;1,0>:d    {Compacted}
        add (8|M0)               r7.0<1>:d     r72.0<1;1,0>:d    r4.1<0;1,0>:d    {Compacted}
        add (8|M0)               r12.0<1>:d    r72.0<1;1,0>:d    r4.2<0;1,0>:d    {Compacted}
        add (8|M0)               r13.0<1>:d    r72.0<1;1,0>:d    r4.3<0;1,0>:d    {Compacted}
        sync.nop                             null                             {Compacted,$2.src}
        add (8|M0)               r3.0<1>:d     r72.0<1;1,0>:d    r4.4<0;1,0>:d    {Compacted,I@7}
        add (8|M0)               r14.0<1>:d    r72.0<1;1,0>:d    r4.5<0;1,0>:d    {Compacted,I@7}
        add (8|M0)               r15.0<1>:d    r72.0<1;1,0>:d    r4.6<0;1,0>:d    {Compacted,I@7}
        add (8|M0)               r16.0<1>:d    r72.0<1;1,0>:d    r4.7<0;1,0>:d    {Compacted,I@7}
        send.slm (8|M0)          r18      r2      null:0  0x0            0x02403500           {A@7,$3} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r22      r7      null:0  0x0            0x02403500           {A@7,$4} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r26      r12     null:0  0x0            0x02403500           {A@6,$5} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r30      r13     null:0  0x0            0x02403500           {A@5,$7} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r34      r3      null:0  0x0            0x02403500           {A@4,$8} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r38      r14     null:0  0x0            0x02403500           {A@3,$9} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r46      r15     null:0  0x0            0x02403500           {A@2,$13} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r50      r16     null:0  0x0            0x02403500           {A@1,$15} // wr:1+0, rd:4; load.slm.d32x4.a32
        sync.nop                             null                             {Compacted,$3.dst}
        mul (8|M0)               acc0.0<1>:f   r11.0<1;1,0>:f    r21.0<1;1,0>:f   {Compacted,$2.dst}
        mul (8|M0)               acc1.0<1>:f   r11.0<1;1,0>:f    r25.0<1;1,0>:f   {Compacted,$4.dst}
        mul (8|M0)               acc2.0<1>:f   r11.0<1;1,0>:f    r29.0<1;1,0>:f   {Compacted,$5.dst}
        mul (8|M0)               acc3.0<1>:f   r11.0<1;1,0>:f    r33.0<1;1,0>:f   {Compacted,$7.dst}
        mul (8|M0)               acc4.0<1>:f   r11.0<1;1,0>:f    r37.0<1;1,0>:f   {Compacted,$8.dst}
        mul (8|M0)               acc5.0<1>:f   r11.0<1;1,0>:f    r41.0<1;1,0>:f   {Compacted,$9.dst}
        mul (8|M0)               acc6.0<1>:f   r11.0<1;1,0>:f    r49.0<1;1,0>:f   {Compacted,$13.dst}
        mul (8|M0)               acc7.0<1>:f   r11.0<1;1,0>:f    r53.0<1;1,0>:f   {Compacted,$15.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r20.0<1;0>:f      r10.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r24.0<1;0>:f      r10.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r28.0<1;0>:f      r10.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r32.0<1;0>:f      r10.0<1>:f      
        mad (8|M0)               acc4.0<1>:f   acc4.0<1;0>:f     r36.0<1;0>:f      r10.0<1>:f      
        mad (8|M0)               acc5.0<1>:f   acc5.0<1;0>:f     r40.0<1;0>:f      r10.0<1>:f      
        mad (8|M0)               acc6.0<1>:f   acc6.0<1;0>:f     r48.0<1;0>:f      r10.0<1>:f      
        mad (8|M0)               acc7.0<1>:f   acc7.0<1;0>:f     r52.0<1;0>:f      r10.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r19.0<1;0>:f      r9.0<1>:f       
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r23.0<1;0>:f      r9.0<1>:f       
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r27.0<1;0>:f      r9.0<1>:f       
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r31.0<1;0>:f      r9.0<1>:f       
        mad (8|M0)               acc4.0<1>:f   acc4.0<1;0>:f     r35.0<1;0>:f      r9.0<1>:f       
        mad (8|M0)               acc5.0<1>:f   acc5.0<1;0>:f     r39.0<1;0>:f      r9.0<1>:f       
        mad (8|M0)               acc6.0<1>:f   acc6.0<1;0>:f     r47.0<1;0>:f      r9.0<1>:f       
        mad (8|M0)               acc7.0<1>:f   acc7.0<1;0>:f     r51.0<1;0>:f      r9.0<1>:f       
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r18.0<1;0>:f      r8.0<1>:f       
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r22.0<1;0>:f      r8.0<1>:f       
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r26.0<1;0>:f      r8.0<1>:f       
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r30.0<1;0>:f      r8.0<1>:f       
        mad (8|M0)               acc4.0<1>:f   acc4.0<1;0>:f     r34.0<1;0>:f      r8.0<1>:f       
        mad (8|M0)               acc5.0<1>:f   acc5.0<1;0>:f     r38.0<1;0>:f      r8.0<1>:f       
        mad (8|M0)               acc6.0<1>:f   acc6.0<1;0>:f     r46.0<1;0>:f      r8.0<1>:f       
        mad (8|M0)               acc7.0<1>:f   acc7.0<1;0>:f     r50.0<1;0>:f      r8.0<1>:f       
        add (8|M0)               r97.0<1>:f    r97.0<1;1,0>:f    acc0.0<1;1,0>:f 
        add (8|M0)               r96.0<1>:f    r96.0<1;1,0>:f    acc1.0<1;1,0>:f 
        add (8|M0)               r95.0<1>:f    r95.0<1;1,0>:f    acc2.0<1;1,0>:f 
        add (8|M0)               r94.0<1>:f    r94.0<1;1,0>:f    acc3.0<1;1,0>:f 
        add (8|M0)               r93.0<1>:f    r93.0<1;1,0>:f    acc4.0<1;1,0>:f 
        add (8|M0)               r92.0<1>:f    r92.0<1;1,0>:f    acc5.0<1;1,0>:f 
        add (8|M0)               r75.0<1>:f    r75.0<1;1,0>:f    acc6.0<1;1,0>:f 
        add (8|M0)               r74.0<1>:f    r74.0<1;1,0>:f    acc7.0<1;1,0>:f 
(~f1.1) goto (8|M0)                          L3936                  L3936                
L3912:
(W)     add (1|M0)               r65.1<1>:d    r65.1<0;1,0>:d    1:w               {Compacted}
(W)     jmpi                                 L2888                                
L3936:
        join (8|M0)                          L5528                                
L3952:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                             
        mov (8|M0)               r2.0<1>:ud    r97.0<1;1,0>:ud                  {F@7}
(W)     shl (1|M0)               r65.2<1>:d    r64.7<0;1,0>:d    5:w              
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@2}
(W)     add (4|M0)               r4.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r4.4<1>:f     r4.0<0;1,0>:f     r4.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r4.5<1>:f     r4.1<0;1,0>:f     r4.3<0;1,0>:f   
(W)     add (1|M0)               r65.3<1>:f    r4.4<0;1,0>:f     r4.5<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L4136                  L4136                
L4096:
(W)     mul (1|M0)               r2.0<1>:f     r65.3<0;1,0>:f    0.0625:f               {Compacted,F@1}
(W)     add (1|M0)               r3.0<1>:d     r65.2<0;1,0>:d    8192:w              
(W)     send.slm (1|M0)          null     r3      r2:1    0x0            0x02008504           {A@1,$2} // wr:1+1, rd:0; store.slm.d32x1t.a32
L4136:
        join (8|M0)                          L5528                                
L4152:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$2.src}
        mov (8|M0)               r2.0<1>:ud    r96.0<1;1,0>:ud                 
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r4.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r4.4<1>:f     r4.0<0;1,0>:f     r4.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r4.5<1>:f     r4.1<0;1,0>:f     r4.3<0;1,0>:f   
(W)     add (1|M0)               r65.4<1>:f    r4.4<0;1,0>:f     r4.5<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L4320                  L4320                
L4280:
(W)     mul (1|M0)               r2.0<1>:f     r65.4<0;1,0>:f    0.0625:f               {Compacted,F@1}
(W)     add (1|M0)               r3.0<1>:d     r65.2<0;1,0>:d    8196:w              
(W)     send.slm (1|M0)          null     r3      r2:1    0x0            0x02008504           {A@1,$3} // wr:1+1, rd:0; store.slm.d32x1t.a32
L4320:
        join (8|M0)                          L5528                                
L4336:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$3.src}
        mov (8|M0)               r2.0<1>:ud    r95.0<1;1,0>:ud                 
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r4.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r4.4<1>:f     r4.0<0;1,0>:f     r4.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r4.5<1>:f     r4.1<0;1,0>:f     r4.3<0;1,0>:f   
(W)     add (1|M0)               r65.5<1>:f    r4.4<0;1,0>:f     r4.5<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L4504                  L4504                
L4464:
(W)     mul (1|M0)               r2.0<1>:f     r65.5<0;1,0>:f    0.0625:f               {Compacted,F@1}
(W)     add (1|M0)               r3.0<1>:d     r65.2<0;1,0>:d    8200:w              
(W)     send.slm (1|M0)          null     r3      r2:1    0x0            0x02008504           {A@1,$4} // wr:1+1, rd:0; store.slm.d32x1t.a32
L4504:
        join (8|M0)                          L5528                                
L4520:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$4.src}
        mov (8|M0)               r2.0<1>:ud    r94.0<1;1,0>:ud                 
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r4.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r4.4<1>:f     r4.0<0;1,0>:f     r4.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r4.5<1>:f     r4.1<0;1,0>:f     r4.3<0;1,0>:f   
(W)     add (1|M0)               r65.6<1>:f    r4.4<0;1,0>:f     r4.5<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L4688                  L4688                
L4648:
(W)     mul (1|M0)               r2.0<1>:f     r65.6<0;1,0>:f    0.0625:f               {Compacted,F@1}
(W)     add (1|M0)               r3.0<1>:d     r65.2<0;1,0>:d    8204:w              
(W)     send.slm (1|M0)          null     r3      r2:1    0x0            0x02008504           {A@1,$5} // wr:1+1, rd:0; store.slm.d32x1t.a32
L4688:
        join (8|M0)                          L5528                                
L4704:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$5.src}
        mov (8|M0)               r2.0<1>:ud    r93.0<1;1,0>:ud                 
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r4.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r4.4<1>:f     r4.0<0;1,0>:f     r4.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r4.5<1>:f     r4.1<0;1,0>:f     r4.3<0;1,0>:f   
(W)     add (1|M0)               r65.7<1>:f    r4.4<0;1,0>:f     r4.5<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L4872                  L4872                
L4832:
(W)     mul (1|M0)               r2.0<1>:f     r65.7<0;1,0>:f    0.0625:f               {Compacted,F@1}
(W)     add (1|M0)               r3.0<1>:d     r65.2<0;1,0>:d    8208:w              
(W)     send.slm (1|M0)          null     r3      r2:1    0x0            0x02008504           {A@1,$7} // wr:1+1, rd:0; store.slm.d32x1t.a32
L4872:
        join (8|M0)                          L5528                                
L4888:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$7.src}
        mov (8|M0)               r2.0<1>:ud    r92.0<1;1,0>:ud                 
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r4.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r4.4<1>:f     r4.0<0;1,0>:f     r4.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r4.5<1>:f     r4.1<0;1,0>:f     r4.3<0;1,0>:f   
(W)     add (1|M0)               r66.1<1>:f    r4.4<0;1,0>:f     r4.5<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L5056                  L5056                
L5016:
(W)     mul (1|M0)               r2.0<1>:f     r66.1<0;1,0>:f    0.0625:f               {Compacted,F@1}
(W)     add (1|M0)               r3.0<1>:d     r65.2<0;1,0>:d    8212:w              
(W)     send.slm (1|M0)          null     r3      r2:1    0x0            0x02008504           {A@1,$8} // wr:1+1, rd:0; store.slm.d32x1t.a32
L5056:
        join (8|M0)                          L5528                                
L5072:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$8.src}
        mov (8|M0)               r2.0<1>:ud    r75.0<1;1,0>:ud                 
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r4.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r4.4<1>:f     r4.0<0;1,0>:f     r4.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r4.5<1>:f     r4.1<0;1,0>:f     r4.3<0;1,0>:f   
(W)     add (1|M0)               r66.2<1>:f    r4.4<0;1,0>:f     r4.5<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L5240                  L5240                
L5200:
(W)     mul (1|M0)               r2.0<1>:f     r66.2<0;1,0>:f    0.0625:f               {Compacted,F@1}
(W)     add (1|M0)               r3.0<1>:d     r65.2<0;1,0>:d    8216:w              
(W)     send.slm (1|M0)          null     r3      r2:1    0x0            0x02008504           {A@1,$9} // wr:1+1, rd:0; store.slm.d32x1t.a32
L5240:
        join (8|M0)                          L5528                                
L5256:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$9.src}
        mov (8|M0)               r2.0<1>:ud    r74.0<1;1,0>:ud                 
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r4.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r4.4<1>:f     r4.0<0;1,0>:f     r4.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r4.5<1>:f     r4.1<0;1,0>:f     r4.3<0;1,0>:f   
(W)     add (1|M0)               r66.3<1>:f    r4.4<0;1,0>:f     r4.5<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L5424                  L5424                
L5384:
(W)     mul (1|M0)               r2.0<1>:f     r66.3<0;1,0>:f    0.0625:f               {Compacted,F@1}
(W)     add (1|M0)               r3.0<1>:d     r65.2<0;1,0>:d    8220:w              
(W)     send.slm (1|M0)          null     r3      r2:1    0x0            0x02008504           {A@1,$1} // wr:1+1, rd:0; store.slm.d32x1t.a32
L5424:
        join (8|M0)                          L5528                                
L5440:
(W)     add (1|M0)               r66.4<1>:d    r64.7<0;1,0>:d    16:w              
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r66.4<0;1,0>:ud   r64.6<0;1,0>:ud  {I@1}
(~f1.0) goto (8|M0)                          L5528                  L5528                
L5488:
        add (8|M0)               r73.0<1>:d    r73.0<1;1,0>:d    r63.1<0;1,0>:d   {Compacted}
(W)     mov (1|M0)               r64.7<1>:d    r66.4<0;1,0>:d                  
(W)     jmpi                                 L2784                                
L5528:
        join (8|M0)                          L9192                                
L5544:
        sync.allrd                           ($1,$2,$3,$4,$5,$7,$8,$9)                
(W)     send.slm (1|M0)          r2       r61     null:0  0x0            0x0210001F           {$13} // wr:1+0, rd:1; fence.slm.none.group
        sync.nop                             null                             {Compacted,$15.src}
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$14.src}
(W)     mov (2|M0)               r3.10<1>:ub   r61.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$13.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$13} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(~f0.0) goto (8|M0)                          L6664                  L6664                
L5672:
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r64.5<0;1,0>:ud   r71.0<1;1,0>:ud 
(f1.0)  goto (8|M0)                          L5728                  L5728                
L5704:
        mov (8|M0)               r98.0<1>:f    -inf:f                               {Compacted}
        goto (8|M0)                          L5728                  L5920                
L5728:
        join (8|M0)                          L5920                                
L5744:
        mov (8|M0)               r99.0<1>:d    r71.0<1;1,0>:d                  
        mov (8|M0)               r98.0<1>:f    -inf:f                               {Compacted}
L5768:
        shl (8|M0)               r2.0<1>:d     r99.0<1;1,0>:d    5:w               {Compacted,I@1}
        add (8|M0)               r100.0<1>:d   r99.0<1;1,0>:d    8:w               {Compacted}
        or (8|M0)                acc0.0<1>:d   r2.0<1;1,0>:d     r63.3<0;1,0>:d   {I@2}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r100.0<1;1,0>:ud  r64.6<0;1,0>:ud  {I@2}
        add (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   8192:w              
        sync.nop                             null                             {Compacted,$13.src}
        send.slm (8|M0)          r3       r2      null:0  0x0            0x02100500           {A@1,$6} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$6.dst}
        sel (8|M0)    (ge)f0.0   r98.0<1>:f    r98.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,F@1}
(~f1.1) goto (8|M0)                          L5920                  L5920                
L5888:
        mov (8|M0)               r99.0<1>:d    r100.0<1;1,0>:d                 
(W)     jmpi                                 L5768                                
L5920:
        join (8|M0)                          L6664                                
L5936:
(W)     mov (8|M0)               r2.0<1>:ud    0xFF800000:ud                             
        mov (8|M0)               r2.0<1>:f     r98.0<1;1,0>:f                   {Compacted,A@1}
(W)     send.slm (1|M0)          r101     r68     null:0  0x0            0x02108500           {$10} // wr:1+0, rd:1; load.slm.d32x1t.a32
        sync.nop                             null                             {Compacted,$13.src}
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {F@1}
        sync.nop                             null                             {Compacted,$10.src}
(W)     sel (4|M0)    (ge)f0.0   r4.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     mov (2|M0)               r5.0<1>:ud    r4.2<1;1,0>:ud                   {F@1}
        sync.nop                             null                             {Compacted,$6.src}
(W)     sel (2|M0)    (ge)f0.0   r7.0<1>:f     r4.0<1;1,0>:f     r5.0<1;1,0>:f    {I@1}
(W)     sel (1|M0)    (ge)f0.0   r6.3<1>:f     r7.0<0;1,0>:f     r7.1<0;1,0>:f    {F@1}
        sync.nop                             null                             {Compacted,$10.dst}
        sync.nop                             null                             {Compacted,$0.src}
(W)     sel (1|M0)    (ge)f0.0   r102.0<1>:f   r101.0<0;1,0>:f   r6.3<0;1,0>:f    {F@1}
(f1.0)  goto (8|M0)                          L6152                  L6152                
L6128:
        mov (8|M0)               r103.0<1>:f   0.0:f                               {Compacted}
        goto (8|M0)                          L6152                  L6408                
L6152:
        join (8|M0)                          L6408                                
L6168:
        mov (8|M0)               r104.0<1>:d   r71.0<1;1,0>:d                  
        mov (8|M0)               r103.0<1>:f   0.0:f                               {Compacted}
L6192:
        sync.nop                             null                             {Compacted,$11.src}
        shl (8|M0)               r2.0<1>:d     r104.0<1;1,0>:d   5:w               {Compacted,I@1}
        add (8|M0)               r105.0<1>:d   r104.0<1;1,0>:d   8:w               {Compacted}
        or (8|M0)                acc0.0<1>:d   r2.0<1;1,0>:d     r63.3<0;1,0>:d   {I@2}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r105.0<1;1,0>:ud  r64.6<0;1,0>:ud  {I@2}
        add (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   8192:w              
        send.slm (8|M0)          r3       r2      null:0  0x0            0x02100500           {A@1,$12} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$12.dst}
        add (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     -r102.0<0;1,0>:f {Compacted,F@3}
        mul (8|M0)               r3.0<1>:f     acc0.0<1;1,0>:f   1.442695e+00:f              
        math.exp (8|M0)          r4.0<1>:f     r3.0<1;1,0>:f                    {@1,$14}
        sync.nop                             null                             {Compacted,$14.dst}
        send.slm (8|M0)          null     r2      r4:1    0x0            0x02000504           {$11} // wr:1+1, rd:0; store.slm.d32.a32
        add (8|M0)               r103.0<1>:f   r103.0<1;1,0>:f   r4.0<1;1,0>:f    {Compacted}
(~f1.0) goto (8|M0)                          L6408                  L6408                
L6376:
        mov (8|M0)               r104.0<1>:d   r105.0<1;1,0>:d                 
(W)     jmpi                                 L6192                                
L6408:
        join (8|M0)                          L6664                                
L6424:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$11.src}
        mov (8|M0)               r2.0<1>:ud    r103.0<1;1,0>:ud                 {F@1}
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r4.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r4.4<1>:f     r4.0<0;1,0>:f     r4.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r4.5<1>:f     r4.1<0;1,0>:f     r4.3<0;1,0>:f   
(W)     add (1|M0)               r66.5<1>:f    r4.4<0;1,0>:f     r4.5<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L6664                  L6664                
L6552:
(W)     add (1|M0)               r2.0<1>:f     r101.0<0;1,0>:f   -r102.0<0;1,0>:f {Compacted}
(W)     mul (1|M0)               r3.0<1>:f     r2.0<0;1,0>:f     1.442695e+00:f               {F@1}
(W)     math.exp (1|M0)          r7.0<1>:f     r3.0<0;1,0>:f                    {@1,$2}
(W)     send.slm (1|M0)          null     r69     r7:1    0x0            0x02008504           {$2} // wr:1+1, rd:0; store.slm.d32x1t.a32
(W)     send.slm (1|M0)          r4       r70     null:0  0x0            0x02108500           {$3} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mad (1|M0)               r5.0<1>:f     r66.5<0;0>:f      r7.0<0;0>:f       r4.0<0>:f        {Compacted,$3.dst}
(W)     send.slm (1|M0)          null     r70     r5:1    0x0            0x02008504           {A@1,$4} // wr:1+1, rd:0; store.slm.d32x1t.a32
(W)     send.slm (1|M0)          null     r68     r102:1  0x0            0x02008504           {$0} // wr:1+1, rd:0; store.slm.d32x1t.a32
L6664:
        join (8|M0)                          L9192                                
L6680:
        sync.nop                             null                             {Compacted,$11.src}
(W)     send.slm (1|M0)          r2       r61     null:0  0x0            0x0210001F           {$5} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:ud    0x0:ud                              {$13.src}
(W)     mov (2|M0)               r3.10<1>:ub   r61.11<0;1,0>:ub                
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$5.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$7} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     mov (1|M0)               r4.0<1>:ud    0x2840:uw                              {$10.src}
(W)     mul (1|M0)               acc0.0<1>:d   r64.4<0;1,0>:d    r5.4<0;1,0>:uw  
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r64.5<0;1,0>:ud   0x4:uw             
(W)     mach (1|M0)              r5.0<1>:d     r64.4<0;1,0>:d    r5.2<0;1,0>:d    {$4.src}
        sync.allrd                           ($2,$6)                
(W)     send.slm (1|M0)          r7       r4      null:0  0x0            0x0210C500           {A@4,$8} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     add (1|M0)               r6.3<1>:d     r5.0<0;1,0>:d     r62.0<0;1,0>:d   {Compacted,I@1}
(W)     shl (1|M0)               r8.0<1>:d     r6.3<0;1,0>:d     7:w               {Compacted,I@1}
        mul (8|M0)               r108.0<1>:f   r90.0<1;1,0>:f    r7.0<0;1,0>:f    {Compacted,$8.dst}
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
(W)     add (1|M0)               r66.6<1>:d    r8.0<0;1,0>:d     r63.4<0;1,0>:d   {I@1}
(f1.1)  goto (8|M0)                          L8480                  L8480                
L7056:
(W)     mov (1|M0)               r66.7<1>:d    4:w                              
(W)     mov (1|M0)               r68.1<1>:d    0:w                               {$0.src}
L7088:
(W)     shl (1|M0)               r2.0<1>:d     r66.6<0;1,0>:d    3:w               {Compacted,I@4}
(W)     mov (1|M0)               a0.0<1>:ud    r6.1<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r2.1<1>:d     r66.6<0;1,0>:d    r63.5<0;1,0>:d  
(W)     mad (1|M0)               r5.1<1>:d     r66.6<0;0>:d      r5.2<0;0>:d       384:w              
(W)     shl (1|M0)               r6.3<1>:d     r68.1<0;1,0>:d    5:w               {I@5}
        sync.nop                             null                             {Compacted,$7.src}
(W)     mov (1|M0)               r3.0<1>:ud    r2.0<0;1,0>:ud                   {I@5}
(W)     add (1|M0)               r5.0<1>:d     r63.7<0;1,0>:d    r2.0<0;1,0>:d    {Compacted}
(W)     shl (1|M0)               r4.0<1>:d     r2.1<0;1,0>:d     3:w               {Compacted,I@5}
(W)     shl (1|M0)               r7.0<1>:d     r5.1<0;1,0>:d     3:w               {Compacted,I@5}
(W)     add (1|M0)               r8.0<1>:d     r6.3<0;1,0>:d     8192:w               {I@5}
        sync.allrd                           ($11,$12)                
(W)     send.ugm (1|M0)          r10      r3      null:0  a0.0        0x2220D500           {ExBSO,A@5,$9} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r18      r5      null:0  a0.0        0x2220D500           {ExBSO,A@4,$1} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r14      r4      null:0  a0.0        0x2220D500           {ExBSO,A@3,$6} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r22      r7      null:0  a0.0        0x2220D500           {ExBSO,A@2,$15} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
(W)     add (1|M0)               r9.0<1>:d     r6.3<0;1,0>:d     8208:w              
(W)     add (1|M0)               r12.0<1>:d    r6.3<0;1,0>:d     8216:w              
(W)     add (1|M0)               r13.0<1>:d    r6.3<0;1,0>:d     8220:w              
(W)     send.slm (1|M0)          r16      r8      null:0  0x0            0x0210B500           {A@4,$12} // wr:1+0, rd:1; load.slm.d32x4t.a32
(W)     add (1|M0)               r2.0<1>:d     r6.3<0;1,0>:d     8248:w              
(W)     send.slm (1|M0)          r17      r9      null:0  0x0            0x02109500           {A@4,$14} // wr:1+0, rd:1; load.slm.d32x2t.a32
        sync.nop                             null                             {Compacted,$6.src}
(W)     send.slm (1|M0)          r4       r12     null:0  0x0            0x0210C500           {A@3,$11} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     send.slm (1|M0)          r20      r13     null:0  0x0            0x02108500           {A@2,$13} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     add (1|M0)               r3.0<1>:d     r6.3<0;1,0>:d     8252:w               {$9.src}
(W)     send.slm (1|M0)          r21      r2      null:0  0x0            0x0210C500           {A@2,$10} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     add (1|M0)               r24.0<1>:d    r6.3<0;1,0>:d     8284:w              
(W)     add (1|M0)               r7.0<1>:d     r6.3<0;1,0>:d     8280:w               {$15.src}
(W)     add (1|M0)               r26.0<1>:d    r6.3<0;1,0>:d     8316:w              
        sync.nop                             null                             {Compacted,$1.src}
(W)     send.slm (1|M0)          r5       r3      null:0  0x0            0x02108500           {A@4,$2} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     add (1|M0)               r68.2<1>:d    r66.7<0;1,0>:d    4:w              
(W)     send.slm (1|M0)          r28      r24     null:0  0x0            0x0210C500           {A@4,$3} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     send.slm (1|M0)          r25      r7      null:0  0x0            0x0210C500           {A@3,$4} // wr:1+0, rd:1; load.slm.d32x8t.a32
        sync.nop                             null                             {Compacted,$11.src}
(W)     send.slm (1|M0)          r12      r26     null:0  0x0            0x02108500           {A@2,$0} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r68.3<1>:d    r66.7<0;1,0>:d                  
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r68.2<0;1,0>:ud   r64.6<0;1,0>:ud  {I@2}
(W)     add (1|M0)               r66.6<1>:d    r66.6<0;1,0>:d    r63.6<0;1,0>:d  
        sync.nop                             null                             {Compacted,$12.dst}
        mad (8|M0)               acc0.0<1>:f   r108.0<1;0>:f     r10.0<1;0>:f      r16.0<0>:f       {Compacted,$9.dst}
        mad (8|M0)               acc1.0<1>:f   r109.0<1;0>:f     r11.0<1;0>:f      r16.0<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   r110.0<1;0>:f     r10.0<1;0>:f      r16.1<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r111.0<1;0>:f     r11.0<1;0>:f      r16.1<0>:f       {Compacted}
        mad (8|M0)               acc4.0<1>:f   r112.0<1;0>:f     r10.0<1;0>:f      r16.2<0>:f       {Compacted}
        mad (8|M0)               acc5.0<1>:f   r113.0<1;0>:f     r11.0<1;0>:f      r16.2<0>:f       {Compacted}
        mad (8|M0)               acc6.0<1>:f   r114.0<1;0>:f     r10.0<1;0>:f      r16.3<0>:f       {Compacted}
        mad (8|M0)               acc7.0<1>:f   r115.0<1;0>:f     r11.0<1;0>:f      r16.3<0>:f       {Compacted}
        mad (8|M0)               r32.0<1>:f    r116.0<1;0>:f     r10.0<1;0>:f      r17.0<0>:f       {Compacted,$14.dst}
        mad (8|M0)               r33.0<1>:f    r117.0<1;0>:f     r11.0<1;0>:f      r17.0<0>:f       {Compacted}
        mad (8|M0)               r7.0<1>:f     r118.0<1;0>:f     r10.0<1;0>:f      r17.1<0>:f       {Compacted,$4.src}
        mad (8|M0)               r24.0<1>:f    r119.0<1;0>:f     r11.0<1;0>:f      r17.1<0>:f       {Compacted,$3.src}
        mad (8|M0)               r34.0<1>:f    r120.0<1;0>:f     r10.0<1;0>:f      r4.0<0>:f        {Compacted,$11.dst}
        mad (8|M0)               r35.0<1>:f    r121.0<1;0>:f     r11.0<1;0>:f      r4.0<0>:f        {Compacted}
        mad (8|M0)               r36.0<1>:f    r122.0<1;0>:f     r10.0<1;0>:f      r20.0<0>:f       {Compacted,$13.dst}
        mad (8|M0)               r37.0<1>:f    r123.0<1;0>:f     r11.0<1;0>:f      r20.0<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r14.0<1;0>:f      r4.2<0>:f        {Compacted,$6.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r15.0<1;0>:f      r4.2<0>:f        {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r14.0<1;0>:f      r4.3<0>:f        {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r15.0<1;0>:f      r4.3<0>:f        {Compacted}
        mad (8|M0)               acc4.0<1>:f   acc4.0<1;0>:f     r14.0<1;0>:f      r4.4<0>:f        {Compacted}
        mad (8|M0)               acc5.0<1>:f   acc5.0<1;0>:f     r15.0<1;0>:f      r4.4<0>:f        {Compacted}
        mad (8|M0)               acc6.0<1>:f   acc6.0<1;0>:f     r14.0<1;0>:f      r4.5<0>:f        {Compacted}
        mad (8|M0)               acc7.0<1>:f   acc7.0<1;0>:f     r15.0<1;0>:f      r4.5<0>:f        {Compacted}
        mad (8|M0)               r45.0<1>:f    r32.0<1;0>:f      r14.0<1;0>:f      r4.6<0>:f        {Compacted}
        mad (8|M0)               r10.0<1>:f    r33.0<1;0>:f      r15.0<1;0>:f      r4.6<0>:f        {Compacted}
        mad (8|M0)               r11.0<1>:f    r7.0<1;0>:f       r14.0<1;0>:f      r4.7<0>:f        {Compacted}
        mad (8|M0)               r20.0<1>:f    r24.0<1;0>:f      r15.0<1;0>:f      r4.7<0>:f        {Compacted}
        mad (8|M0)               r8.0<1>:f     r34.0<1;0>:f      r14.0<1;0>:f      r21.0<0>:f       {Compacted,$10.dst}
        mad (8|M0)               r9.0<1>:f     r35.0<1;0>:f      r15.0<1;0>:f      r21.0<0>:f       {Compacted}
        sync.nop                             null                             {Compacted,$0.src}
        mad (8|M0)               r26.0<1>:f    r36.0<1;0>:f      r14.0<1;0>:f      r5.0<0>:f        {Compacted,$2.dst}
        mad (8|M0)               r27.0<1>:f    r37.0<1;0>:f      r15.0<1;0>:f      r5.0<0>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r18.0<1;0>:f      r21.2<0>:f       {Compacted,$1.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r19.0<1;0>:f      r21.2<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r18.0<1;0>:f      r21.3<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r19.0<1;0>:f      r21.3<0>:f       {Compacted}
        mad (8|M0)               acc4.0<1>:f   acc4.0<1;0>:f     r18.0<1;0>:f      r21.4<0>:f       {Compacted}
        mad (8|M0)               acc5.0<1>:f   acc5.0<1;0>:f     r19.0<1;0>:f      r21.4<0>:f       {Compacted}
        mad (8|M0)               acc6.0<1>:f   acc6.0<1;0>:f     r18.0<1;0>:f      r21.5<0>:f       {Compacted}
        mad (8|M0)               acc7.0<1>:f   acc7.0<1;0>:f     r19.0<1;0>:f      r21.5<0>:f       {Compacted}
        mad (8|M0)               r30.0<1>:f    r45.0<1;0>:f      r18.0<1;0>:f      r21.6<0>:f       {Compacted}
        mad (8|M0)               r31.0<1>:f    r10.0<1;0>:f      r19.0<1;0>:f      r21.6<0>:f       {Compacted}
        mad (8|M0)               r14.0<1>:f    r11.0<1;0>:f      r18.0<1;0>:f      r21.7<0>:f       {Compacted}
        mad (8|M0)               r15.0<1>:f    r20.0<1;0>:f      r19.0<1;0>:f      r21.7<0>:f       {Compacted}
        mad (8|M0)               r13.0<1>:f    r8.0<1;0>:f       r18.0<1;0>:f      r25.0<0>:f       {Compacted,$4.dst}
        mad (8|M0)               r32.0<1>:f    r9.0<1;0>:f       r19.0<1;0>:f      r25.0<0>:f       {Compacted}
        mad (8|M0)               r33.0<1>:f    r26.0<1;0>:f      r18.0<1;0>:f      r28.0<0>:f       {Compacted,$3.dst}
        mad (8|M0)               r34.0<1>:f    r27.0<1;0>:f      r19.0<1;0>:f      r28.0<0>:f       {Compacted}
        mad (8|M0)               r108.0<1>:f   acc0.0<1;0>:f     r22.0<1;0>:f      r25.2<0>:f       {Compacted,$15.dst}
        mad (8|M0)               r109.0<1>:f   acc1.0<1;0>:f     r23.0<1;0>:f      r25.2<0>:f       {Compacted}
        mad (8|M0)               r110.0<1>:f   acc2.0<1;0>:f     r22.0<1;0>:f      r25.3<0>:f       {Compacted}
        mad (8|M0)               r111.0<1>:f   acc3.0<1;0>:f     r23.0<1;0>:f      r25.3<0>:f       {Compacted}
        mad (8|M0)               r112.0<1>:f   acc4.0<1;0>:f     r22.0<1;0>:f      r25.4<0>:f       {Compacted}
        mad (8|M0)               r113.0<1>:f   acc5.0<1;0>:f     r23.0<1;0>:f      r25.4<0>:f       {Compacted}
        mad (8|M0)               r114.0<1>:f   acc6.0<1;0>:f     r22.0<1;0>:f      r25.5<0>:f       {Compacted}
        mad (8|M0)               r115.0<1>:f   acc7.0<1;0>:f     r23.0<1;0>:f      r25.5<0>:f       {Compacted}
        mad (8|M0)               r116.0<1>:f   r30.0<1;0>:f      r22.0<1;0>:f      r25.6<0>:f       {Compacted}
        mad (8|M0)               r117.0<1>:f   r31.0<1;0>:f      r23.0<1;0>:f      r25.6<0>:f       {Compacted}
        mad (8|M0)               r118.0<1>:f   r14.0<1;0>:f      r22.0<1;0>:f      r25.7<0>:f       {Compacted}
        mad (8|M0)               r119.0<1>:f   r15.0<1;0>:f      r23.0<1;0>:f      r25.7<0>:f       {Compacted}
        mad (8|M0)               r120.0<1>:f   r13.0<1;0>:f      r22.0<1;0>:f      r28.7<0>:f       {Compacted}
        mad (8|M0)               r121.0<1>:f   r32.0<1;0>:f      r23.0<1;0>:f      r28.7<0>:f       {Compacted}
        mad (8|M0)               r122.0<1>:f   r33.0<1;0>:f      r22.0<1;0>:f      r12.0<0>:f       {Compacted,$0.dst}
        mad (8|M0)               r123.0<1>:f   r34.0<1;0>:f      r23.0<1;0>:f      r12.0<0>:f       {Compacted}
(f1.1)  goto (8|M0)                          L8256                  L8256                
L8208:
(W)     mov (1|M0)               r68.1<1>:d    r66.7<0;1,0>:d                  
(W)     mov (1|M0)               r66.7<1>:d    r68.2<0;1,0>:d                  
(W)     jmpi                                 L7088                                
L8256:
        join (8|M0)                          L8480                                
L8272:
        mov (8|M0)               r90.0<1>:ud   r108.0<1;1,0>:ud                
        mov (8|M0)               r91.0<1>:ud   r109.0<1;1,0>:ud                
        mov (8|M0)               r88.0<1>:ud   r110.0<1;1,0>:ud                
        mov (8|M0)               r89.0<1>:ud   r111.0<1;1,0>:ud                
        mov (8|M0)               r86.0<1>:ud   r112.0<1;1,0>:ud                
        mov (8|M0)               r87.0<1>:ud   r113.0<1;1,0>:ud                 {F@7}
        mov (8|M0)               r84.0<1>:ud   r114.0<1;1,0>:ud                 {F@7}
        mov (8|M0)               r85.0<1>:ud   r115.0<1;1,0>:ud                 {F@7}
        mov (8|M0)               r82.0<1>:f    r116.0<1;1,0>:f                  {Compacted,F@7}
        mov (8|M0)               r83.0<1>:f    r117.0<1;1,0>:f                  {Compacted,F@7}
        mov (8|M0)               r80.0<1>:f    r118.0<1;1,0>:f                  {Compacted,F@7}
        mov (8|M0)               r81.0<1>:f    r119.0<1;1,0>:f                  {Compacted,F@7}
        mov (8|M0)               r78.0<1>:f    r120.0<1;1,0>:f                  {Compacted,F@7}
        mov (8|M0)               r79.0<1>:f    r121.0<1;1,0>:f                  {Compacted,F@7}
        mov (8|M0)               r76.0<1>:f    r122.0<1;1,0>:f                  {Compacted,F@7}
        mov (8|M0)               r77.0<1>:f    r123.0<1;1,0>:f                  {Compacted,F@7}
        goto (8|M0)                          L8480                  L8696                
L8480:
        join (8|M0)                          L8696                                
L8496:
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
(W)     mov (1|M0)               r68.3<1>:d    0:w                               {$0.src}
L8696:
        join (8|M0)                          L9192                                
L8712:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r68.3<0;1,0>:ud   r64.6<0;1,0>:ud  {I@2}
(~f1.1) goto (8|M0)                          L9048                  L9048                
L8744:
(W)     mov (1|M0)               a0.0<1>:ud    r6.1<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r2.0<1>:d     r66.6<0;1,0>:d    3:w               {Compacted}
(W)     shl (1|M0)               r3.0<1>:d     r68.3<0;1,0>:d    5:w               {Compacted,$7.src}
(W)     add (1|M0)               r68.3<1>:d    r68.3<0;1,0>:d    1:w               {Compacted,$0.src}
(W)     add (1|M0)               r4.0<1>:d     r3.0<0;1,0>:d     8192:w               {I@2}
        sync.allrd                           ($11,$12)                
(W)     send.ugm (1|M0)          r10      r2      null:0  a0.0        0x2220D500           {ExBSO,$9} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r68.3<0;1,0>:ud   r64.6<0;1,0>:ud  {I@2}
(W)     send.slm (1|M0)          r12      r4      null:0  0x0            0x0210C500           {A@2,$1} // wr:1+0, rd:1; load.slm.d32x8t.a32
        sync.nop                             null                             {Compacted,$1.dst}
        mad (8|M0)               r90.0<1>:f    r90.0<1;0>:f      r10.0<1;0>:f      r12.0<0>:f       {Compacted,$9.dst}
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
(~f1.0) goto (8|M0)                          L9048                  L9048                
L9016:
(W)     add (1|M0)               r66.6<1>:d    r66.6<0;1,0>:d    r63.5<0;1,0>:d  
(W)     jmpi                                 L8744                                
L9048:
        join (8|M0)                          L9192                                
L9064:
(W)     send.slm (1|M0)          r2       r61     null:0  0x0            0x0210001F           {$6} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$7.src}
(W)     mov (2|M0)               r3.10<1>:ub   r61.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$6.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$15} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     add (1|M0)               r65.0<1>:d    r65.0<0;1,0>:d    1:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r65.0<0;1,0>:ud   r62.5<0;1,0>:ud  {I@1}
(f1.0)  goto.b (8|M0)                        L9192                  L2624                
L9192:
        join (8|M0)                          L11648                                
L9208:
(W)     shl (1|M0)               r68.4<1>:d    r62.0<0;1,0>:d    3:w               {Compacted,$0.src}
(W)     shl (1|M0)               r70.1<1>:d    r63.2<0;1,0>:d    4:w               {$4.src}
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
        cmp (8|M0)    (eq)f0.1   null<1>:w     r1.0<1;1,0>:w     0:w              
(W)     mul (1|M0)               acc0.0<1>:d   r68.4<0;1,0>:d    r5.10<0;1,0>:uw  {I@4}
        sync.nop                             null                             {Compacted,$11.src}
(W)     mach (1|M0)              r4.0<1>:d     r68.4<0;1,0>:d    r5.5<0;1,0>:d    {$10.src}
(W)     add3 (1|M0)              r68.5<1>:d    r4.0<0;0>:d       r62.1<0;0>:d      r66.0<0>:d       {I@1}
        sync.allrd                           ($1,$2,$3,$5,$7,$8,$9)                
(W)     mad (1|M0)               r2.0<1>:d     r70.1<0;0>:d      r68.5<0;0>:d      258:w               {I@1}
        sync.allrd                           ($13,$14,$15)                
(W)     shl (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r3      r90:2   a0.0        0x2200C704           {ExBSO,A@1,$0} // wr:1+2, rd:0; store.ugm.d64x8t.a32.bss[a0.0]
(~f0.1) goto (8|M0)                          L9552                  L9552                
L9408:
(W)     mov (1|M0)               r2.0<1>:ud    0x2820:uw                             
(W)     mov (1|M0)               r4.0<1>:ud    0x2800:uw                             
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$2.src}
(W)     mad (1|M0)               r7.0<1>:ud    r62.12<0;0>:w     r68.5<0;0>:d      1032:w               {$6.src}
        sync.nop                             null                             {Compacted,$0.src}
(W)     send.slm (1|M0)          r3       r2      null:0  0x0            0x02108500           {A@4,$1} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     send.slm (1|M0)          r5       r4      null:0  0x0            0x02108500           {A@2,$3} // wr:1+0, rd:1; load.slm.d32x1t.a32
        sync.nop                             null                             {Compacted,$3.dst}
(W)     mov (1|M0)               r5.1<1>:f     r3.0<0;1,0>:f                    {Compacted,$1.dst}
(W)     send.ugm (1|M0)          null     r7      r5:1    a0.0        0x22009504           {ExBSO,A@1,$4} // wr:1+1, rd:0; store.ugm.d32x2t.a32.bss[a0.0]
L9552:
        join (8|M0)                          L11648                                
L9568:
(W)     add (1|M0)               r2.0<1>:d     r68.4<0;1,0>:d    1:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
        cmp (8|M0)    (eq)f0.0   null<1>:w     r1.0<1;1,0>:w     1:w              
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.10<0;1,0>:uw  {Compacted,I@3}
(W)     mach (1|M0)              r4.0<1>:d     r2.0<0;1,0>:d     r5.5<0;1,0>:d    {Compacted}
(W)     add3 (1|M0)              r68.6<1>:d    r4.0<0;0>:d       r62.1<0;0>:d      r66.0<0>:d       {I@1}
        sync.nop                             null                             {Compacted,$0.src}
(W)     mad (1|M0)               r3.0<1>:d     r70.1<0;0>:d      r68.6<0;0>:d      258:w               {I@1}
        sync.nop                             null                             {Compacted,$4.src}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r5      r88:2   a0.0        0x2200C704           {ExBSO,A@1,$5} // wr:1+2, rd:0; store.ugm.d64x8t.a32.bss[a0.0]
(~f0.0) goto (8|M0)                          L9856                  L9856                
L9712:
(W)     mov (1|M0)               r2.0<1>:ud    0x2824:uw                             
(W)     mov (1|M0)               r4.0<1>:ud    0x2804:uw                             
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$2.src}
(W)     mad (1|M0)               r7.0<1>:ud    r62.12<0;0>:w     r68.6<0;0>:d      1032:w               {$6.src}
(W)     send.slm (1|M0)          r3       r2      null:0  0x0            0x02108500           {A@4,$7} // wr:1+0, rd:1; load.slm.d32x1t.a32
        sync.nop                             null                             {Compacted,$5.src}
(W)     send.slm (1|M0)          r5       r4      null:0  0x0            0x02108500           {A@2,$8} // wr:1+0, rd:1; load.slm.d32x1t.a32
        sync.nop                             null                             {Compacted,$8.dst}
(W)     mov (1|M0)               r5.1<1>:f     r3.0<0;1,0>:f                    {Compacted,$7.dst}
(W)     send.ugm (1|M0)          null     r7      r5:1    a0.0        0x22009504           {ExBSO,A@1,$9} // wr:1+1, rd:0; store.ugm.d32x2t.a32.bss[a0.0]
L9856:
        join (8|M0)                          L11648                                
L9872:
(W)     add (1|M0)               r2.0<1>:d     r68.4<0;1,0>:d    2:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
        cmp (8|M0)    (eq)f1.1   null<1>:w     r1.0<1;1,0>:w     2:w              
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.10<0;1,0>:uw  {Compacted,I@3}
(W)     mach (1|M0)              r4.0<1>:d     r2.0<0;1,0>:d     r5.5<0;1,0>:d    {Compacted}
(W)     add3 (1|M0)              r68.7<1>:d    r4.0<0;0>:d       r62.1<0;0>:d      r66.0<0>:d       {I@1}
(W)     mad (1|M0)               r3.0<1>:d     r70.1<0;0>:d      r68.7<0;0>:d      258:w               {I@1}
        sync.allrd                           ($5,$9)                
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r5      r86:2   a0.0        0x2200C704           {ExBSO,A@1,$10} // wr:1+2, rd:0; store.ugm.d64x8t.a32.bss[a0.0]
(~f1.1) goto (8|M0)                          L10160                  L10160                
L10016:
(W)     mov (1|M0)               r2.0<1>:ud    0x2828:uw                             
(W)     mov (1|M0)               r4.0<1>:ud    0x2808:uw                             
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$2.src}
(W)     mad (1|M0)               r7.0<1>:ud    r62.12<0;0>:w     r68.7<0;0>:d      1032:w               {$6.src}
(W)     send.slm (1|M0)          r3       r2      null:0  0x0            0x02108500           {A@4,$13} // wr:1+0, rd:1; load.slm.d32x1t.a32
        sync.nop                             null                             {Compacted,$10.src}
(W)     send.slm (1|M0)          r5       r4      null:0  0x0            0x02108500           {A@2,$14} // wr:1+0, rd:1; load.slm.d32x1t.a32
        sync.nop                             null                             {Compacted,$14.dst}
(W)     mov (1|M0)               r5.1<1>:f     r3.0<0;1,0>:f                    {Compacted,$13.dst}
(W)     send.ugm (1|M0)          null     r7      r5:1    a0.0        0x22009504           {ExBSO,A@1,$15} // wr:1+1, rd:0; store.ugm.d32x2t.a32.bss[a0.0]
L10160:
        join (8|M0)                          L11648                                
L10176:
(W)     add (1|M0)               r2.0<1>:d     r68.4<0;1,0>:d    3:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
        cmp (8|M0)    (eq)f1.0   null<1>:w     r1.0<1;1,0>:w     3:w              
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.10<0;1,0>:uw  {Compacted,I@3}
(W)     mach (1|M0)              r4.0<1>:d     r2.0<0;1,0>:d     r5.5<0;1,0>:d    {Compacted}
        sync.nop                             null                             {Compacted,$2.src}
(W)     add3 (1|M0)              r69.1<1>:d    r4.0<0;0>:d       r62.1<0;0>:d      r66.0<0>:d       {I@1}
(W)     mad (1|M0)               r3.0<1>:d     r70.1<0;0>:d      r69.1<0;0>:d      258:w               {I@1}
        sync.allrd                           ($10,$15)                
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r5      r84:2   a0.0        0x2200C704           {ExBSO,A@1,$1} // wr:1+2, rd:0; store.ugm.d64x8t.a32.bss[a0.0]
(~f1.0) goto (8|M0)                          L10464                  L10464                
L10328:
(W)     mov (1|M0)               r2.0<1>:ud    0x282C:uw                             
(W)     mov (1|M0)               r4.0<1>:ud    0x280C:uw                             
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
(W)     mad (1|M0)               r7.0<1>:ud    r62.12<0;0>:w     r69.1<0;0>:d      1032:w               {$6.src}
(W)     send.slm (1|M0)          r3       r2      null:0  0x0            0x02108500           {A@4,$3} // wr:1+0, rd:1; load.slm.d32x1t.a32
        sync.nop                             null                             {Compacted,$1.src}
(W)     send.slm (1|M0)          r5       r4      null:0  0x0            0x02108500           {A@2,$4} // wr:1+0, rd:1; load.slm.d32x1t.a32
        sync.nop                             null                             {Compacted,$4.dst}
(W)     mov (1|M0)               r5.1<1>:f     r3.0<0;1,0>:f                    {Compacted,$3.dst}
(W)     send.ugm (1|M0)          null     r7      r5:1    a0.0        0x22009504           {ExBSO,A@1,$7} // wr:1+1, rd:0; store.ugm.d32x2t.a32.bss[a0.0]
L10464:
        join (8|M0)                          L11648                                
L10480:
(W)     add (1|M0)               r2.0<1>:d     r68.4<0;1,0>:d    4:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
        cmp (8|M0)    (eq)f0.1   null<1>:w     r1.0<1;1,0>:w     4:w              
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.10<0;1,0>:uw  {Compacted,I@3}
(W)     mach (1|M0)              r4.0<1>:d     r2.0<0;1,0>:d     r5.5<0;1,0>:d    {Compacted}
(W)     add3 (1|M0)              r69.2<1>:d    r4.0<0;0>:d       r62.1<0;0>:d      r66.0<0>:d       {I@1}
(W)     mad (1|M0)               r3.0<1>:d     r70.1<0;0>:d      r69.2<0;0>:d      258:w               {I@1}
        sync.allrd                           ($1,$7)                
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r5      r82:2   a0.0        0x2200C704           {ExBSO,A@1,$8} // wr:1+2, rd:0; store.ugm.d64x8t.a32.bss[a0.0]
(~f0.1) goto (8|M0)                          L10760                  L10760                
L10624:
(W)     mov (1|M0)               r2.0<1>:ud    0x2830:uw                             
(W)     mov (1|M0)               r4.0<1>:ud    0x2810:uw                             
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
(W)     mad (1|M0)               r7.0<1>:ud    r62.12<0;0>:w     r69.2<0;0>:d      1032:w               {$6.src}
(W)     send.slm (1|M0)          r3       r2      null:0  0x0            0x02108500           {A@4,$0} // wr:1+0, rd:1; load.slm.d32x1t.a32
        sync.nop                             null                             {Compacted,$8.src}
(W)     send.slm (1|M0)          r5       r4      null:0  0x0            0x02108500           {A@2,$2} // wr:1+0, rd:1; load.slm.d32x1t.a32
        sync.nop                             null                             {Compacted,$2.dst}
(W)     mov (1|M0)               r5.1<1>:f     r3.0<0;1,0>:f                    {Compacted,$0.dst}
(W)     send.ugm (1|M0)          null     r7      r5:1    a0.0        0x22009504           {ExBSO,A@1,$5} // wr:1+1, rd:0; store.ugm.d32x2t.a32.bss[a0.0]
L10760:
        join (8|M0)                          L11648                                
L10776:
(W)     add (1|M0)               r2.0<1>:d     r68.4<0;1,0>:d    5:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
        cmp (8|M0)    (eq)f0.0   null<1>:w     r1.0<1;1,0>:w     5:w              
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.10<0;1,0>:uw  {Compacted,I@3}
(W)     mach (1|M0)              r4.0<1>:d     r2.0<0;1,0>:d     r5.5<0;1,0>:d    {Compacted}
(W)     add3 (1|M0)              r69.3<1>:d    r4.0<0;0>:d       r62.1<0;0>:d      r66.0<0>:d       {I@1}
(W)     mad (1|M0)               r3.0<1>:d     r70.1<0;0>:d      r69.3<0;0>:d      258:w               {I@1}
        sync.allrd                           ($5,$8)                
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r5      r80:2   a0.0        0x2200C704           {ExBSO,A@1,$9} // wr:1+2, rd:0; store.ugm.d64x8t.a32.bss[a0.0]
(~f0.0) goto (8|M0)                          L11056                  L11056                
L10920:
(W)     mov (1|M0)               r2.0<1>:ud    0x2834:uw                             
(W)     mov (1|M0)               r4.0<1>:ud    0x2814:uw                             
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
(W)     mad (1|M0)               r7.0<1>:ud    r62.12<0;0>:w     r69.3<0;0>:d      1032:w               {$6.src}
(W)     send.slm (1|M0)          r3       r2      null:0  0x0            0x02108500           {A@4,$10} // wr:1+0, rd:1; load.slm.d32x1t.a32
        sync.nop                             null                             {Compacted,$9.src}
(W)     send.slm (1|M0)          r5       r4      null:0  0x0            0x02108500           {A@2,$13} // wr:1+0, rd:1; load.slm.d32x1t.a32
        sync.nop                             null                             {Compacted,$13.dst}
(W)     mov (1|M0)               r5.1<1>:f     r3.0<0;1,0>:f                    {Compacted,$10.dst}
(W)     send.ugm (1|M0)          null     r7      r5:1    a0.0        0x22009504           {ExBSO,A@1,$14} // wr:1+1, rd:0; store.ugm.d32x2t.a32.bss[a0.0]
L11056:
        join (8|M0)                          L11648                                
L11072:
(W)     add (1|M0)               r2.0<1>:d     r68.4<0;1,0>:d    6:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
        cmp (8|M0)    (eq)f1.1   null<1>:w     r1.0<1;1,0>:w     6:w              
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.10<0;1,0>:uw  {Compacted,I@3}
(W)     mach (1|M0)              r4.0<1>:d     r2.0<0;1,0>:d     r5.5<0;1,0>:d    {Compacted}
(W)     add3 (1|M0)              r69.4<1>:d    r4.0<0;0>:d       r62.1<0;0>:d      r66.0<0>:d       {I@1}
(W)     mad (1|M0)               r3.0<1>:d     r70.1<0;0>:d      r69.4<0;0>:d      258:w               {I@1}
        sync.allrd                           ($9,$14)                
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r5      r78:2   a0.0        0x2200C704           {ExBSO,A@1,$15} // wr:1+2, rd:0; store.ugm.d64x8t.a32.bss[a0.0]
(~f1.1) goto (8|M0)                          L11352                  L11352                
L11216:
(W)     mov (1|M0)               r2.0<1>:ud    0x2838:uw                             
(W)     mov (1|M0)               r4.0<1>:ud    0x2818:uw                             
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
(W)     mad (1|M0)               r7.0<1>:ud    r62.12<0;0>:w     r69.4<0;0>:d      1032:w               {$6.src}
(W)     send.slm (1|M0)          r3       r2      null:0  0x0            0x02108500           {A@4,$1} // wr:1+0, rd:1; load.slm.d32x1t.a32
        sync.nop                             null                             {Compacted,$15.src}
(W)     send.slm (1|M0)          r5       r4      null:0  0x0            0x02108500           {A@2,$2} // wr:1+0, rd:1; load.slm.d32x1t.a32
        sync.nop                             null                             {Compacted,$2.dst}
(W)     mov (1|M0)               r5.1<1>:f     r3.0<0;1,0>:f                    {Compacted,$1.dst}
(W)     send.ugm (1|M0)          null     r7      r5:1    a0.0        0x22009504           {ExBSO,A@1,$3} // wr:1+1, rd:0; store.ugm.d32x2t.a32.bss[a0.0]
L11352:
        join (8|M0)                          L11648                                
L11368:
(W)     add (1|M0)               r2.0<1>:d     r68.4<0;1,0>:d    7:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
        cmp (8|M0)    (eq)f1.0   null<1>:w     r1.0<1;1,0>:w     7:w              
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.10<0;1,0>:uw  {Compacted,I@3}
(W)     mach (1|M0)              r4.0<1>:d     r2.0<0;1,0>:d     r5.5<0;1,0>:d    {Compacted}
(W)     add3 (1|M0)              r69.5<1>:d    r4.0<0;0>:d       r62.1<0;0>:d      r66.0<0>:d       {I@1}
(W)     mad (1|M0)               r3.0<1>:d     r70.1<0;0>:d      r69.5<0;0>:d      258:w               {I@1}
        sync.allrd                           ($3,$15)                
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r5      r76:2   a0.0        0x2200C704           {ExBSO,A@1,$4} // wr:1+2, rd:0; store.ugm.d64x8t.a32.bss[a0.0]
(~f1.0) goto (8|M0)                          L11648                  L11648                
L11512:
(W)     mov (1|M0)               r2.0<1>:ud    0x283C:uw                             
(W)     mov (1|M0)               r4.0<1>:ud    0x281C:uw                             
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
(W)     mad (1|M0)               r7.0<1>:ud    r62.12<0;0>:w     r69.5<0;0>:d      1032:w               {$6.src}
(W)     send.slm (1|M0)          r3       r2      null:0  0x0            0x02108500           {A@4,$7} // wr:1+0, rd:1; load.slm.d32x1t.a32
        sync.nop                             null                             {Compacted,$4.src}
(W)     send.slm (1|M0)          r5       r4      null:0  0x0            0x02108500           {A@2,$8} // wr:1+0, rd:1; load.slm.d32x1t.a32
        sync.nop                             null                             {Compacted,$8.dst}
(W)     mov (1|M0)               r5.1<1>:f     r3.0<0;1,0>:f                    {Compacted,$7.dst}
(W)     send.ugm (1|M0)          null     r7      r5:1    a0.0        0x22009504           {ExBSO,A@1,$10} // wr:1+1, rd:0; store.ugm.d32x2t.a32.bss[a0.0]
L11648:
        join (8|M0)                          L11664                                
L11664:
(W)     mov (8|M0)               r255.0<1>:f   r61.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r255    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L11688:
(W)     mov (16|M0)              null<1>:ud    0x31E8DA03:ud                             
(W)     mov (16|M0)              null<1>:ud    0x9B503006:ud                             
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
