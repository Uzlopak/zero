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
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r94.0<1>:ud   r2.6<0;1,0>:d     4:w               {I@3}
(W)     mul (1|M0)               acc0.0<1>:d   r2.6<0;1,0>:d     r5.4<0;1,0>:uw  
(W)     mach (1|M0)              r12.0<1>:d    r2.6<0;1,0>:d     r5.2<0;1,0>:d   
(W)     send.ugm (1|M0)          r93      r94     null:0  a0.0        0x22108500           {ExBSO,A@3,$3} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r5.7<0;1,0>:d     0:w              
(W)     shl (1|M0)               r6.5<1>:d     r12.0<0;1,0>:d    3:w               {Compacted,I@2}
(W)     mov (1|M0)               r93.6<1>:d    r2.1<0;1,0>:d                    {$3.dst}
(W)     mul (1|M0)               acc0.0<1>:d   r6.5<0;1,0>:d     r5.14<0;1,0>:uw  {I@2}
(W)     mov (1|M0)               r94.1<1>:d    r2.7<0;1,0>:d                   
(W)     mach (1|M0)              r95.0<1>:d    r6.5<0;1,0>:d     r5.7<0;1,0>:d   
(W)     mov (1|M0)               r94.3<1>:d    r93.0<0;1,0>:d                  
(W)     add (1|M0)               r6.4<1>:d     r94.3<0;1,0>:d    64:w               {I@1}
(W)     shr (1|M0)               r12.3<1>:ud   r6.4<0;1,0>:ud    6:w               {I@1}
(~f1.1) goto (8|M0)                          L568                  L568                
L536:
(W)     mov (1|M0)               r6.6<1>:d     -1:w                              
        goto (8|M0)                          L568                  L1040                
L568:
        join (8|M0)                          L1040                                
L584:
(W)     add (1|M0)               r12.6<1>:d    r12.3<0;1,0>:d    r5.7<0;1,0>:d    {I@5}
(W)     add3 (1|M0)              r6.5<1>:d     r12.3<0;0>:d      r5.7<0;0>:d       -1:w              
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r12.1<1>:f    r5.7<0;1,0>:ud                   {A@1}
(W)     mov (1|M0)               r6.7<1>:f     r6.5<0;1,0>:ud                   {I@2}
(W)     mov (1|M0)               r6.4<1>:ud    r12.1<0;1,0>:f                   {F@2}
(W)     math.inv (1|M0)          r12.2<1>:f    r12.1<0;1,0>:f                   {$4}
(W)     add (1|M0)               r93.0<1>:d    r5.7<0;1,0>:d     -r6.4<0;1,0>:d   {I@1}
(W)     mov (1|M0)               r6.4<1>:f     0xB4C00000:f                               {Compacted,I@1}
        sync.nop                             null                             {Compacted,$4.dst}
(W)     mad (1|M0)               r12.5<1>:f    r12.2<0;0>:f      r6.4<0;0>:f       r12.2<0>:f       {F@1}
(W)     mov (1|M0)               r6.4<1>:ud    r6.7<0;1,0>:f                    {F@1}
(W)     mul (1|M0)               r12.2<1>:f    r6.7<0;1,0>:f     r12.5<0;1,0>:f  
(W)     add3 (1|M0)              r93.1<1>:d    r12.6<0;0>:d      -r6.4<0;0>:d      -1:w               {I@1}
(W)     mov (1|M0)               r12.2<1>:ud   r12.2<0;1,0>:f                   {F@1}
(W)     mov (1|M0)               r6.4<1>:f     r93.0<0;1,0>:ud                  {Compacted,I@2}
(W)     mov (1|M0)               r6.5<1>:f     r93.1<0;1,0>:ud                 
(W)     mov (1|M0)               r12.4<1>:f    r12.2<0;1,0>:ud                  {I@1}
(W)     mad (1|M0)               r6.7<1>:f     r6.7<0;0>:f       r12.4<0;0>:f      -r12.1<0>:f      {F@1}
(W)     mad (1|M0)               r6.4<1>:f     r6.5<0;0>:f       r12.4<0;0>:f      -r6.4<0>:f      
(W)     add (1|M0)               r6.4<1>:f     r6.7<0;1,0>:f     r6.4<0;1,0>:f    {F@1}
(W)     mul (1|M0)               r6.4<1>:f     r12.5<0;1,0>:f    r6.4<0;1,0>:f    {F@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r6.5<1>:ud    r6.4<0;1,0>:f                    {A@1}
(W)     add (1|M0)               r6.4<1>:d     r6.5<0;1,0>:d     r12.2<0;1,0>:d   {I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r6.4<0;1,0>:d     r5.14<0;1,0>:uw  {I@1}
(W)     mach (1|M0)              r93.0<1>:d    r6.4<0;1,0>:d     r5.7<0;1,0>:d   
(W)     add3 (1|M0)              r6.4<1>:d     r12.6<0;0>:d      -r93.0<0;0>:d     -1:w               {I@1}
(W)     cmp (1|M0)    (ge)f1.0   r6.4<1>:ud    r6.4<0;1,0>:ud    r5.7<0;1,0>:ud   {I@1}
(W)     add3 (1|M0)              r6.6<1>:d     r6.5<0;0>:d       r12.2<0;0>:d      -r6.4<0>:d       {I@1}
L1040:
        join (8|M0)                          L1056                                
L1056:
(W)     mul (1|M0)               acc0.0<1>:d   r94.1<0;1,0>:d    r6.12<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r94.0<1>:d    r94.1<0;1,0>:d    r6.6<0;1,0>:d   
        mov (8|M0)               r92.0<1>:d    r1.0<1;1,0>:uw                  
(W)     add (1|M0)               r6.4<1>:d     r94.0<0;1,0>:d    r6.6<0;1,0>:d    {I@2}
(W)     sel (1|M0)    (lt)f0.0   r94.2<1>:ud   r12.3<0;1,0>:ud   r6.4<0;1,0>:ud   {I@1}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r94.0<0;1,0>:ud   r94.2<0;1,0>:ud  {I@1}
(f1.0)  goto (8|M0)                          L1360                  L1360                
L1168:
        cmp (8|M0)    (lt)f0.1   null<1>:uw    r1.0<1;1,0>:uw    0x8:uw             
(~f0.1) goto (8|M0)                          L1360                  L16952                
L1200:
(W)     shl (1|M0)               r6.4<1>:d     r93.6<0;1,0>:d    3:w              
(W)     mov (1|M0)               a0.0<1>:ud    r6.1<0;1,0>:d                    {A@1}
        or (8|M0)                r4.0<1>:d     r6.4<0;1,0>:d     r92.0<1;1,0>:d   {Compacted,I@2}
(W)     mov (1|M0)               r6.4<1>:d     1024:w                              
(W)     mul (8|M0)               acc0.0<1>:d   r4.0<1;1,0>:d     r5.14<0;1,0>:uw  {Compacted,I@2}
        mach (8|M0)              r4.0<1>:d     r4.0<1;1,0>:d     r5.7<0;1,0>:d    {Compacted}
        mov (8|M0)               r3.0<1>:f     -inf:f                               {Compacted,$1.dst}
        add3 (8|M0)              r8.0<1>:d     r95.0<0;0>:d      r4.0<1;0>:d       r94.1<0>:d       {I@1}
        mov (8|M0)               r4.0<1>:d     0:w                              
        mad (8|M0)               r7.0<1>:d     r6.8<0;0>:w       r8.0<1;0>:d       1032:w               {I@2}
        send.ugm (8|M0)          null     r7      r3:2    a0.0        0x22001504           {ExBSO,A@1,$5} // wr:1+2, rd:0; store.ugm.d32x2.a32.bss[a0.0]
        goto (8|M0)                          L1360                  L16952                
L1360:
        join (8|M0)                          L16952                                
L1376:
        cmp (8|M0)    (lt)f0.0   null<1>:uw    r1.0<1;1,0>:uw    0x200:uw             
(W)     mov (8|M0)               r93.0<1>:w    0x76543210:v                              
(~f0.0) goto (8|M0)                          L1952                  L1952                
L1424:
        sync.nop                             null                             {Compacted,$5.src}
        shl (8|M0)               r3.0<1>:w     r1.0<1;1,0>:w     3:w               {$1.dst}
        and (8|M0)               r3.0<1>:w     r3.0<1;1,0>:w     56:w               {I@1}
        mov (8|M0)               r16.0<1>:d    r3.0<1;1,0>:uw                   {I@1}
        shr (8|M0)               r3.0<1>:ud    r92.0<1;1,0>:ud   3:w              
        and (8|M0)               r11.0<1>:d    r3.0<1;1,0>:d     7:w               {Compacted,I@1}
        mov (8|M0)               r3.0<1>:f     r92.0<1;1,0>:f                   {Compacted,I@1}
L1512:
(W)     add (1|M0)               r6.4<1>:d     r12.0<0;1,0>:d    r93.6<0;1,0>:d  
        sync.nop                             null                             {Compacted,$6.src}
        shl (8|M0)               r4.0<1>:d     r3.0<1;1,0>:d     4:w               {Compacted,F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r6.0<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r6.4<1>:d     r6.4<0;1,0>:d     13:w               {I@3}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r3.0<1;1,0>:ud    0x180:uw             
        or (8|M0)                r4.0<1>:d     r6.4<0;1,0>:d     r4.0<1;1,0>:d    {Compacted,I@2}
        send.ugm (8|M0)          r7       r4      null:0  a0.0        0x22403500           {ExBSO,A@1,$7} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        and (8|M0)               r4.0<1>:d     r3.0<1;1,0>:d     448:w               {Compacted,$7.src}
        bfn.0xFE (8|M0)          r4.0<1>:ud    r4.0<1;0>:ud      r16.0<1;0>:ud     r11.0<1>:ud      {I@1} // s0|s1|s2
        shl (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     4:w               {Compacted,I@1}
        sync.nop                             null                             {Compacted,$7.dst}
        send.slm (8|M0)          null     r4      r7:4    0x0            0x02003504           {A@1,$6} // wr:1+4, rd:0; store.slm.d32x4.a32
(~f1.1) goto (8|M0)                          L1712                  L1712                
L1688:
        add (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     128:w               {Compacted}
(W)     jmpi                                 L1512                                
L1712:
        join (8|M0)                          L1952                                
L1728:
        cmp (8|M0)    (lt)f1.0   null<1>:uw    r1.0<1;1,0>:uw    0x8:uw             
(~f1.0) goto (8|M0)                          L1952                  L1952                
L1760:
        shl (8|M0)               r4.0<1>:w     r1.0<1;1,0>:w     2:w               {$6.src}
        or (8|M0)                r3.0<1>:w     r4.0<1;1,0>:w     10240:w               {I@1}
        mov (8|M0)               r7.0<1>:ud    r3.0<1;1,0>:uw                   {I@1}
        mov (8|M0)               r3.0<1>:f     -inf:f                               {Compacted,I@1}
        send.slm (8|M0)          null     r7      r3:1    0x0            0x02000504           {A@1,$8} // wr:1+1, rd:0; store.slm.d32.a32
        or (8|M0)                r3.0<1>:w     r4.0<1;1,0>:w     10272:w               {$8.src}
        or (8|M0)                r4.0<1>:w     r4.0<1;1,0>:w     10304:w              
        mov (8|M0)               r7.0<1>:ud    r3.0<1;1,0>:uw                   {I@2}
        mov (8|M0)               r3.0<1>:f     0.0:f                               {Compacted,I@1}
        mov (8|M0)               r4.0<1>:ud    r4.0<1;1,0>:uw                  
        sync.nop                             null                             {Compacted,F@1}
        send.slm (8|M0)          null     r7      r3:1    0x0            0x02000504           {$9} // wr:1+1, rd:0; store.slm.d32.a32
        mov (8|M0)               r3.0<1>:f     1.0:f                               {Compacted,$9.src}
        send.slm (8|M0)          null     r4      r3:1    0x0            0x02000504           {A@1,$10} // wr:1+1, rd:0; store.slm.d32.a32
L1952:
        join (8|M0)                          L16952                                
L1968:
(W)     mov (1|M0)               r94.16<2>:b   r2.8<0;1,0>:b                   
(W)     mul (1|M0)               r6.7<1>:d     r5.2<0;1,0>:d     144:w              
        sync.allrd                           ($5,$10)                
(W)     send.slm (1|M0)          r3       r2      null:0  0x0            0x0210001F           {$1} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (8|M0)               null<1>:ud    r3.0<1;1,0>:ud                   {$1.dst}
(W)     mov (1|M0)               r3.2<1>:ud    0x0:ud                             
(W)     mov (2|M0)               r3.10<1>:ub   r2.11<0;1,0>:ub                 
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@1,$11} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     mov (1|M0)               r93.4<1>:d    r94.16<0;1,0>:ub                
        mov (8|M0)               r71.0<1>:d    r93.0<1;1,0>:uw                 
        mov (8|M0)               r72.0<1>:ud   0x0:ud                             
        mov (8|M0)               r73.0<1>:ud   0x0:ud                             
        mov (8|M0)               r74.0<1>:ud   0x0:ud                             
        mov (8|M0)               r75.0<1>:ud   0x0:ud                             
        mov (8|M0)               r78.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r79.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r80.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r81.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r82.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r83.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r86.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r87.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r88.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r89.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r90.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r91.0<1>:f    0.0:f                               {Compacted}
L2304:
(W)     shl (1|M0)               r93.5<1>:d    r94.0<0;1,0>:d    6:w               {Compacted}
(W)     mov (1|M0)               r6.0<1>:f     -7.052966e-38:f                               {Compacted}
(W)     add3 (1|M0)              r93.7<1>:d    r94.3<0;0>:d      -r93.5<0;0>:d     1:w               {I@1}
(W)     sel (1|M0)    (lt)f0.0   r6.5<1>:ud    r93.7<0;1,0>:ud   0x40:uw              {I@1}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r6.5<0;1,0>:ud    r93.4<0;1,0>:ud  {I@1}
(~f0.1) goto (8|M0)                          L12232                  L12232                
L2384:
(W)     mov (1|M0)               r6.6<1>:f     7.052966e-38:f                               {Compacted}
(W)     mov (1|M0)               r6.4<1>:d     r93.4<0;1,0>:d
// The chunk's first key of this subgroup, into the same five registers the middle of a round asks into.
        sync.allrd
(W)     add (1|M0)               r11.0<1>:d    r93.5<0;1,0>:d    r93.4<0;1,0>:d    {I@1}
(W)     mul (1|M0)               r11.0<1>:d    r11.0<0;1,0>:d    r6.14<0;1,0>:uw   {I@1}
(W)     mul (1|M0)               r11.1<1>:d    r93.6<0;1,0>:d    144:w
(W)     add3 (1|M0)              r11.0<1>:d    r5.3<0;0>:d       r11.0<0;0>:d      r11.1<0>:d       {I@1}
        mul (8|M0)               r13.0<1>:d    r93.0<1;1,0>:w    16:w
        add (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    r11.0<0;1,0>:d    {I@1}
        add (8|M0)               r14.0<1>:d    r13.0<1;1,0>:d    8:w               {I@1}
(W)     add (1|M0)               r11.0<1>:d    r11.0<0;1,0>:d    128:w             {I@3}
(W)     mov (1|M0)               a0.0<1>:ud    r6.2<0;1,0>:d
        send.ugm (8|M0)          r42      r13     null:0  a0.0        0x22201500           {ExBSO,A@1,$6} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        send.ugm (8|M0)          r76      r14     null:0  a0.0        0x22201500           {ExBSO,$11} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r44      r11     null:0  a0.0        0x2210B500           {ExBSO,$12} // wr:1+0, rd:1; load.ugm.d32x4t.a32.bss[a0.0]
L2408:
// This round's key, asked for one round ahead. Moved to r10..r14, where the code below reads it (lane l's scales are
// word l of the 16 bytes, as a d16u32 load gave them). The waits for sources cover what the two loads here used to
// wait for by taking their wait ids.
        sync.allrd
        sync.allwr                           ($6,$11,$12)
        mov (8|M0)               r10.0<1>:ud   r42.0<1;1,0>:ud
        mov (8|M0)               r11.0<1>:ud   r43.0<1;1,0>:ud
        mov (8|M0)               r12.0<1>:ud   r76.0<1;1,0>:ud
        mov (8|M0)               r13.0<1>:ud   r77.0<1;1,0>:ud
        mov (8|M0)               r14.0<1>:ud   r44.0<1;1,0>:uw
        and (8|M0)               r4.0<1>:d     r14.0<2;1,0>:uw   255:w               {I@1}
        shr (8|M0)               r8.0<1>:ud    r10.0<1;1,0>:ud   12:w
        shr (8|M0)               r9.0<1>:ud    r10.0<1;1,0>:ud   8:w
        shl (8|M0)               r7.0<1>:d     r4.0<1;1,0>:d     20:w               {Compacted,I@3}
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r4.0<1;1,0>:ud    0x7:uw             
        and (8|M0)               acc0.0<1>:d   r8.0<1;1,0>:d     15:w               {Compacted,I@4}
        shr (8|M0)               r16.0<1>:ud   r10.0<1;1,0>:ud   4:w              
        shr (8|M0)               r17.0<1>:ud   r11.0<1;1,0>:ud   12:w              
        mov (8|M0)               r3.0<1>:f     r4.0<1;1,0>:ud                   {Compacted}
        cmp (8|M0)    (eq)f1.0   null<1>:d     r4.0<1;1,0>:d     127:w              
        and (8|M0)               acc2.0<1>:d   r9.0<1;1,0>:d     15:w               {Compacted,I@7}
        add (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     1006632960:d               {I@7}
        shl (8|M0)               r15.0<1>:d    acc0.0<1;1,0>:d   22:w              
        shl (8|M0)               r8.0<1>:d     acc0.0<1;1,0>:d   28:w              
        shr (8|M0)               r25.0<1>:ud   r10.0<1;1,0>:ud   24:w              
        shr (8|M0)               r19.0<1>:ud   r10.0<1;1,0>:ud   6:w              
        and (8|M0)               r29.0<1>:d    r10.0<1;1,0>:d    -2147483648:d              
        shr (8|M0)               r20.0<1>:ud   r11.0<1;1,0>:ud   8:w              
        and (8|M0)               acc0.0<1>:d   r16.0<1;1,0>:d    15:w               {Compacted,I@7}
        and (8|M0)               r17.0<1>:d    r17.0<1;1,0>:d    15:w               {Compacted,I@7}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     1.953125e-03:f               {Compacted,F@1}
        shl (8|M0)               r18.0<1>:d    acc2.0<1;1,0>:d   22:w              
        bfn.0xE0 (8|M0)          r4.0<1>:ud    r15.0<1;0>:ud     r8.0<1;0>:ud      r6.0<0>:ud       {I@7} // (s0|s1)&s2
(f1.1)  mov (8|M0)               r3.0<1>:ud    r7.0<1;1,0>:ud                   {F@1}
        shl (8|M0)               r9.0<1>:d     acc2.0<1;1,0>:d   28:w              
        shr (8|M0)               r8.0<1>:ud    r10.0<1;1,0>:ud   20:w              
        and (8|M0)               r28.0<1>:d    r10.0<1;1,0>:d    15:w               {Compacted}
        shr (8|M0)               r21.0<1>:ud   r11.0<1;1,0>:ud   4:w              
        bfn.0xF8 (8|M0)          r29.0<1>:ud   r19.0<1;0>:ud     r6.6<0;0>:ud      r29.0<1>:ud      {I@7} // s0&s1|s2
        and (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    15:w               {Compacted,I@7}
        shl (8|M0)               r23.0<1>:d    acc0.0<1;1,0>:d   22:w              
        shl (8|M0)               r26.0<1>:d    r17.0<1;1,0>:d    22:w               {Compacted,I@7}
(~f1.0) sel (8|M0)               acc2.0<1>:f   r3.0<1;1,0>:f     qnan(0x3FFFFF):f               {A@7}
        bfn.0xE0 (8|M0)          r22.0<1>:ud   r18.0<1;0>:ud     r9.0<1;0>:ud      r6.0<0>:ud       // (s0|s1)&s2
        and (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     15:w               {Compacted,I@7}
        shl (8|M0)               r16.0<1>:d    acc0.0<1;1,0>:d   28:w              
        shl (8|M0)               r17.0<1>:d    r17.0<1;1,0>:d    28:w               {Compacted}
        mul (8|M0)               r18.0<1>:f    r4.0<1;1,0>:f     8.507059e+37:f               {Compacted,I@4}
        shr (8|M0)               r9.0<1>:ud    r10.0<1;1,0>:ud   16:w              
        shl (8|M0)               r10.0<1>:d    r25.0<1;1,0>:d    22:w               {Compacted}
        shl (8|M0)               r25.0<1>:d    r25.0<1;1,0>:d    28:w               {Compacted}
        shr (8|M0)               r24.0<1>:ud   r12.0<1;1,0>:ud   12:w              
        shr (8|M0)               r15.0<1>:ud   r14.0<2;1,0>:uw   8:w              
        shl (8|M0)               r34.0<1>:d    r28.0<1;1,0>:d    22:w               {Compacted}
        and (8|M0)               r21.0<1>:d    r21.0<1;1,0>:d    15:w               {Compacted}
        shl (8|M0)               r27.0<1>:d    r20.0<1;1,0>:d    22:w               {Compacted}
        mul (8|M0)               r19.0<1>:f    r22.0<1;1,0>:f    8.507059e+37:f               {Compacted}
        bfn.0xE0 (8|M0)          r23.0<1>:ud   r23.0<1;0>:ud     r16.0<1;0>:ud     r6.0<0>:ud       {I@7} // (s0|s1)&s2
        mul (8|M0)               r54.0<1>:f    r18.0<1;1,0>:f    acc2.0<1;1,0>:f  {F@2}
        and (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     15:w               {Compacted,I@7}
        shl (8|M0)               r28.0<1>:d    r28.0<1;1,0>:d    28:w               {Compacted}
        shl (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    28:w               {Compacted}
        shl (8|M0)               r22.0<1>:d    r8.0<1;1,0>:d     22:w               {Compacted,F@2}
        shr (8|M0)               r16.0<1>:ud   r11.0<1;1,0>:ud   20:w              
        bfn.0xE0 (8|M0)          r18.0<1>:ud   r10.0<1;0>:ud     r25.0<1;0>:ud     r6.0<0>:ud       {F@1} // (s0|s1)&s2
        shl (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     28:w               {Compacted}
        mul (8|M0)               r10.0<1>:f    r29.0<1;1,0>:f    8.507059e+37:f               {Compacted,I@2}
        bfn.0xE0 (8|M0)          r25.0<1>:ud   r26.0<1;0>:ud     r17.0<1;0>:ud     r6.0<0>:ud       // (s0|s1)&s2
        shr (8|M0)               r29.0<1>:ud   r11.0<1;1,0>:ud   24:w               {F@1}
        shr (8|M0)               r17.0<1>:ud   r12.0<1;1,0>:ud   8:w              
        cmp (8|M0)    (gt)f0.1   null<1>:uw    r14.0<2;1,0>:uw   0x7FF:uw             
        and (8|M0)               r33.0<1>:d    r11.0<1;1,0>:d    -2147483648:d              
        and (8|M0)               r32.0<1>:d    r11.0<1;1,0>:d    15:w               {Compacted}
        and (8|M0)               r24.0<1>:d    r24.0<1;1,0>:d    15:w               {Compacted}
        shl (8|M0)               r7.0<1>:d     r15.0<1;1,0>:d    20:w               {Compacted}
        shl (8|M0)               r30.0<1>:d    r21.0<1;1,0>:d    22:w               {Compacted}
        mul (8|M0)               r55.0<1>:f    r19.0<1;1,0>:f    acc2.0<1;1,0>:f 
        bfn.0xE0 (8|M0)          r31.0<1>:ud   r34.0<1;0>:ud     r28.0<1;0>:ud     r6.0<0>:ud       // (s0|s1)&s2
        and (8|M0)               r16.0<1>:d    r16.0<1;1,0>:d    15:w               {Compacted}
        mul (8|M0)               r18.0<1>:f    r18.0<1;1,0>:f    8.507059e+37:f               {Compacted}
        shr (8|M0)               r26.0<1>:ud   r11.0<1;1,0>:ud   6:w              
        bfn.0xE0 (8|M0)          r14.0<1>:ud   r27.0<1;0>:ud     r20.0<1;0>:ud     r6.0<0>:ud       // (s0|s1)&s2
        and (8|M0)               r17.0<1>:d    r17.0<1;1,0>:d    15:w               {Compacted,I@7}
        shl (8|M0)               r21.0<1>:d    r21.0<1;1,0>:d    28:w               {Compacted}
        bfn.0xE0 (8|M0)          r19.0<1>:ud   r22.0<1;0>:ud     r8.0<1;0>:ud      r6.0<0>:ud       {F@2} // (s0|s1)&s2
        mul (8|M0)               r28.0<1>:f    r23.0<1;1,0>:f    8.507059e+37:f               {Compacted,I@7}
        shr (8|M0)               r8.0<1>:ud    r11.0<1;1,0>:ud   16:w              
        shl (8|M0)               r23.0<1>:d    r9.0<1;1,0>:d     22:w               {Compacted,F@1}
        shl (8|M0)               r11.0<1>:d    r29.0<1;1,0>:d    22:w               {Compacted}
        shl (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     28:w               {Compacted}
        shl (8|M0)               r29.0<1>:d    r29.0<1;1,0>:d    28:w               {Compacted}
        mov (8|M0)               r4.0<1>:f     r15.0<1;1,0>:ud                  {Compacted}
        cmp (8|M0)    (eq)f0.0   null<1>:d     r15.0<1;1,0>:d    127:w               {Compacted}
        add (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     1006632960:d              
        mul (8|M0)               r51.0<1>:f    r18.0<1;1,0>:f    acc2.0<1;1,0>:f 
        bfn.0xF8 (8|M0)          r33.0<1>:ud   r26.0<1;0>:ud     r6.6<0;0>:ud      r33.0<1>:ud      // s0&s1|s2
        mul (8|M0)               r14.0<1>:f    r14.0<1;1,0>:f    8.507059e+37:f               {Compacted}
        shl (8|M0)               r27.0<1>:d    r17.0<1;1,0>:d    22:w               {Compacted,I@7}
        shl (8|M0)               r22.0<1>:d    r24.0<1;1,0>:d    22:w               {Compacted}
        mul (8|M0)               r19.0<1>:f    r19.0<1;1,0>:f    8.507059e+37:f               {Compacted,I@7}
        mul (8|M0)               acc1.0<1>:f   r28.0<1;1,0>:f    acc2.0<1;1,0>:f 
        and (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     15:w               {Compacted,I@7}
        bfn.0xE0 (8|M0)          r11.0<1>:ud   r11.0<1;0>:ud     r29.0<1;0>:ud     r6.0<0>:ud       {I@7} // (s0|s1)&s2
        bfn.0xE0 (8|M0)          r15.0<1>:ud   r30.0<1;0>:ud     r21.0<1;0>:ud     r6.0<0>:ud       {F@5} // (s0|s1)&s2
        shl (8|M0)               r18.0<1>:d    r32.0<1;1,0>:d    22:w               {Compacted,F@4}
        bfn.0xE0 (8|M0)          r26.0<1>:ud   r23.0<1;0>:ud     r9.0<1;0>:ud      r6.0<0>:ud       // (s0|s1)&s2
        shl (8|M0)               r17.0<1>:d    r17.0<1;1,0>:d    28:w               {Compacted}
        shl (8|M0)               r24.0<1>:d    r24.0<1;1,0>:d    28:w               {Compacted}
        shr (8|M0)               r28.0<1>:ud   r13.0<1;1,0>:ud   8:w               {F@1}
        shl (8|M0)               r32.0<1>:d    r32.0<1;1,0>:d    28:w               {Compacted}
        shl (8|M0)               r23.0<1>:d    r16.0<1;1,0>:d    22:w               {Compacted}
        shl (8|M0)               r16.0<1>:d    r16.0<1;1,0>:d    28:w               {Compacted}
        and (8|M0)               r40.0<1>:d    r12.0<1;1,0>:d    -2147483648:d              
        mul (8|M0)               r47.0<1>:f    r10.0<1;1,0>:f    acc2.0<1;1,0>:f 
        shr (8|M0)               r34.0<1>:ud   r12.0<1;1,0>:ud   6:w              
        mul (8|M0)               r4.0<1>:f     r4.0<1;1,0>:f     1.953125e-03:f               {Compacted}
        mul (8|M0)               r46.0<1>:f    r14.0<1;1,0>:f    acc2.0<1;1,0>:f 
        mul (8|M0)               r48.0<1>:f    r19.0<1;1,0>:f    acc2.0<1;1,0>:f 
        mul (8|M0)               r30.0<1>:f    r26.0<1;1,0>:f    8.507059e+37:f               {Compacted,I@7}
        bfn.0xE0 (8|M0)          r21.0<1>:ud   r22.0<1;0>:ud     r24.0<1;0>:ud     r6.0<0>:ud       {I@7} // (s0|s1)&s2
        and (8|M0)               r28.0<1>:d    r28.0<1;1,0>:d    15:w               {Compacted,I@7}
        mul (8|M0)               r10.0<1>:f    r25.0<1;1,0>:f    8.507059e+37:f               {Compacted}
(f0.1)  mov (8|M0)               r4.0<1>:ud    r7.0<1;1,0>:ud                   {F@5}
        mul (8|M0)               r14.0<1>:f    r11.0<1;1,0>:f    8.507059e+37:f               {Compacted}
        shl (8|M0)               r19.0<1>:d    r8.0<1;1,0>:d     22:w               {Compacted,F@4}
        bfn.0xE0 (8|M0)          r26.0<1>:ud   r18.0<1;0>:ud     r32.0<1;0>:ud     r6.0<0>:ud       {A@3} // (s0|s1)&s2
        mul (8|M0)               r22.0<1>:f    r15.0<1;1,0>:f    8.507059e+37:f               {Compacted,I@5}
        bfn.0xE0 (8|M0)          r11.0<1>:ud   r27.0<1;0>:ud     r17.0<1;0>:ud     r6.0<0>:ud       {F@2} // (s0|s1)&s2
        shl (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     28:w               {Compacted}
        bfn.0xE0 (8|M0)          r15.0<1>:ud   r23.0<1;0>:ud     r16.0<1;0>:ud     r6.0<0>:ud       {F@1} // (s0|s1)&s2
        shr (8|M0)               r20.0<1>:ud   r12.0<1;1,0>:ud   4:w              
        and (8|M0)               r29.0<1>:d    r12.0<1;1,0>:d    15:w               {Compacted}
        bfn.0xF8 (8|M0)          r40.0<1>:ud   r34.0<1;0>:ud     r6.6<0;0>:ud      r40.0<1>:ud      // s0&s1|s2
        shr (8|M0)               r24.0<1>:ud   r12.0<1;1,0>:ud   20:w              
        mul (8|M0)               r9.0<1>:f     r10.0<1;1,0>:f    acc2.0<1;1,0>:f 
        mul (8|M0)               r7.0<1>:f     r33.0<1;1,0>:f    8.507059e+37:f               {Compacted,I@7}
        shr (8|M0)               r17.0<1>:ud   r12.0<1;1,0>:ud   16:w              
        mul (8|M0)               r27.0<1>:f    r26.0<1;1,0>:f    8.507059e+37:f               {Compacted,A@7}
        mul (8|M0)               r76.0<1>:f    r22.0<1;1,0>:f    acc2.0<1;1,0>:f 
        shl (8|M0)               r34.0<1>:d    r28.0<1;1,0>:d    22:w               {Compacted}
(~f0.0) sel (8|M0)               acc3.0<1>:f   r4.0<1;1,0>:f     qnan(0x3FFFFF):f              
        shr (8|M0)               r33.0<1>:ud   r12.0<1;1,0>:ud   24:w               {F@4}
        bfn.0xE0 (8|M0)          r26.0<1>:ud   r19.0<1;0>:ud     r8.0<1;0>:ud      r6.0<0>:ud       {A@3} // (s0|s1)&s2
        mul (8|M0)               r22.0<1>:f    r15.0<1;1,0>:f    8.507059e+37:f               {Compacted,I@7}
        shl (8|M0)               r28.0<1>:d    r28.0<1;1,0>:d    28:w               {Compacted}
        mul (8|M0)               r12.0<1>:f    r11.0<1;1,0>:f    8.507059e+37:f               {Compacted,I@3}
        mul (8|M0)               r31.0<1>:f    r31.0<1;1,0>:f    8.507059e+37:f               {Compacted}
        mul (8|M0)               r49.0<1>:f    r30.0<1;1,0>:f    acc2.0<1;1,0>:f 
        mul (8|M0)               r52.0<1>:f    r22.0<1;1,0>:f    acc2.0<1;1,0>:f  {F@4}
        mul (8|M0)               r58.0<1>:f    r12.0<1;1,0>:f    acc3.0<1;1,0>:f  {F@4}
        mul (8|M0)               r30.0<1>:f    r26.0<1;1,0>:f    8.507059e+37:f               {Compacted,I@2}
        bfn.0xE0 (8|M0)          r22.0<1>:ud   r34.0<1;0>:ud     r28.0<1;0>:ud     r6.0<0>:ud       {A@1} // (s0|s1)&s2
        shr (8|M0)               r12.0<1>:ud   r13.0<1;1,0>:ud   16:w               {F@2}
        shr (8|M0)               r25.0<1>:ud   r13.0<1;1,0>:ud   12:w              
        mul (8|M0)               r50.0<1>:f    r14.0<1;1,0>:f    acc2.0<1;1,0>:f 
        mul (8|M0)               r7.0<1>:f     r7.0<1;1,0>:f     acc2.0<1;1,0>:f 
        mul (8|M0)               r77.0<1>:f    r27.0<1;1,0>:f    acc2.0<1;1,0>:f 
        mul (8|M0)               acc0.0<1>:f   r31.0<1;1,0>:f    acc2.0<1;1,0>:f 
        mul (8|M0)               r53.0<1>:f    r30.0<1;1,0>:f    acc2.0<1;1,0>:f  {F@5}
        and (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    15:w               {Compacted,I@2}
        mul (8|M0)               r3.0<1>:f     r22.0<1;1,0>:f    8.507059e+37:f               {Compacted}
        and (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    15:w               {Compacted}
        and (8|M0)               r25.0<1>:d    r25.0<1;1,0>:d    15:w               {Compacted,I@3}
        mul (8|M0)               r59.0<1>:f    r3.0<1;1,0>:f     acc3.0<1;1,0>:f  {F@1}
        shl (8|M0)               r3.0<1>:d     r12.0<1;1,0>:d    22:w               {Compacted,A@1}
        shl (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    28:w               {Compacted}
        shl (8|M0)               r18.0<1>:d    r20.0<1;1,0>:d    22:w               {Compacted,I@4}
        shl (8|M0)               r31.0<1>:d    r25.0<1;1,0>:d    22:w               {Compacted,I@4}
        shl (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    28:w               {Compacted}
        shl (8|M0)               r25.0<1>:d    r25.0<1;1,0>:d    28:w               {Compacted}
        bfn.0xE0 (8|M0)          r3.0<1>:ud    r3.0<1;0>:ud      r12.0<1;0>:ud     r6.0<0>:ud       {I@5} // (s0|s1)&s2
        bfn.0xE0 (8|M0)          r14.0<1>:ud   r18.0<1;0>:ud     r20.0<1;0>:ud     r6.0<0>:ud       {I@3} // (s0|s1)&s2
        bfn.0xE0 (8|M0)          r18.0<1>:ud   r31.0<1;0>:ud     r25.0<1;0>:ud     r6.0<0>:ud       {I@3} // (s0|s1)&s2
        shr (8|M0)               r25.0<1>:ud   r13.0<1;1,0>:ud   24:w              
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     8.507059e+37:f               {Compacted,I@4}
        and (8|M0)               r24.0<1>:d    r24.0<1;1,0>:d    15:w               {Compacted}
        mul (8|M0)               r4.0<1>:f     r21.0<1;1,0>:f    8.507059e+37:f               {Compacted}
        shl (8|M0)               r23.0<1>:d    r33.0<1;1,0>:d    22:w               {Compacted}
        mul (8|M0)               r27.0<1>:f    r14.0<1;1,0>:f    8.507059e+37:f               {Compacted,I@5}
        shr (8|M0)               r21.0<1>:ud   r13.0<1;1,0>:ud   4:w               {F@2}
        shl (8|M0)               r33.0<1>:d    r33.0<1;1,0>:d    28:w               {Compacted}
        shl (8|M0)               r14.0<1>:d    r25.0<1;1,0>:d    22:w               {Compacted,A@1}
        shl (8|M0)               r25.0<1>:d    r25.0<1;1,0>:d    28:w               {Compacted}
        mul (8|M0)               r85.0<1>:f    r3.0<1;1,0>:f     acc3.0<1;1,0>:f 
        shl (8|M0)               r3.0<1>:d     r71.0<1;1,0>:d    4:w               {Compacted,F@1}
        and (8|M0)               r17.0<1>:d    r17.0<1;1,0>:d    15:w               {Compacted}
        shl (8|M0)               r15.0<1>:d    r24.0<1;1,0>:d    22:w               {Compacted,I@7}
        and (8|M0)               r21.0<1>:d    r21.0<1;1,0>:d    15:w               {Compacted,I@7}
        bfn.0xE0 (8|M0)          r11.0<1>:ud   r23.0<1;0>:ud     r33.0<1;0>:ud     r6.0<0>:ud       {I@7} // (s0|s1)&s2
        bfn.0xE0 (8|M0)          r14.0<1>:ud   r14.0<1;0>:ud     r25.0<1;0>:ud     r6.0<0>:ud       {I@6} // (s0|s1)&s2
        shl (8|M0)               r24.0<1>:d    r24.0<1;1,0>:d    28:w               {Compacted}
        send.slm (8|M0)          r106     r3      null:0  0x0            0x02403500           {A@7,$0} // wr:1+0, rd:4; load.slm.d32x4.a32
        and (8|M0)               r32.0<1>:d    r13.0<1;1,0>:d    -2147483648:d              
        shr (8|M0)               r16.0<1>:ud   r13.0<1;1,0>:ud   20:w              
        shl (8|M0)               r19.0<1>:d    r29.0<1;1,0>:d    22:w               {Compacted}
        and (8|M0)               r20.0<1>:d    r13.0<1;1,0>:d    15:w               {Compacted}
        shr (8|M0)               r31.0<1>:ud   r13.0<1;1,0>:ud   6:w              
        shl (8|M0)               r23.0<1>:d    r17.0<1;1,0>:d    22:w               {Compacted,I@7}
        shl (8|M0)               r26.0<1>:d    r21.0<1;1,0>:d    22:w               {Compacted,I@7}
        mul (8|M0)               r11.0<1>:f    r11.0<1;1,0>:f    8.507059e+37:f               {Compacted,I@7}
        mul (8|M0)               r14.0<1>:f    r14.0<1;1,0>:f    8.507059e+37:f               {Compacted,I@7}
        bfn.0xE0 (8|M0)          r15.0<1>:ud   r15.0<1;0>:ud     r24.0<1;0>:ud     r6.0<0>:ud       {I@7} // (s0|s1)&s2
        shl (8|M0)               r29.0<1>:d    r29.0<1;1,0>:d    28:w               {Compacted}
        shl (8|M0)               r17.0<1>:d    r17.0<1;1,0>:d    28:w               {Compacted}
        shl (8|M0)               r21.0<1>:d    r21.0<1;1,0>:d    28:w               {Compacted}
        mul (8|M0)               r18.0<1>:f    r18.0<1;1,0>:f    8.507059e+37:f               {Compacted}
        and (8|M0)               r16.0<1>:d    r16.0<1;1,0>:d    15:w               {Compacted,I@7}
        bfn.0xF8 (8|M0)          r32.0<1>:ud   r31.0<1;0>:ud     r6.6<0;0>:ud      r32.0<1>:ud      {I@7} // s0&s1|s2
        mul (8|M0)               r70.0<1>:f    r11.0<1;1,0>:f    acc3.0<1;1,0>:f  {F@3}
        mul (8|M0)               r63.0<1>:f    r14.0<1;1,0>:f    acc3.0<1;1,0>:f  {F@3}
        mul (8|M0)               r13.0<1>:f    r15.0<1;1,0>:f    8.507059e+37:f               {Compacted,I@6}
        bfn.0xE0 (8|M0)          r19.0<1>:ud   r19.0<1;0>:ud     r29.0<1;0>:ud     r6.0<0>:ud       {I@5} // (s0|s1)&s2
        bfn.0xE0 (8|M0)          r17.0<1>:ud   r23.0<1;0>:ud     r17.0<1;0>:ud     r6.0<0>:ud       {I@5} // (s0|s1)&s2
        bfn.0xE0 (8|M0)          r11.0<1>:ud   r26.0<1;0>:ud     r21.0<1;0>:ud     r6.0<0>:ud       {A@3} // (s0|s1)&s2
        add (8|M0)               r14.0<1>:d    r3.0<1;1,0>:d     128:w               {Compacted,F@2}
        shl (8|M0)               r15.0<1>:d    r20.0<1;1,0>:d    22:w               {Compacted,F@1}
        shl (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    28:w               {Compacted}
        send.slm (8|M0)          r102     r14     null:0  0x0            0x02403500           {A@3,$1} // wr:1+0, rd:4; load.slm.d32x4.a32
        mul (8|M0)               r60.0<1>:f    r18.0<1;1,0>:f    acc3.0<1;1,0>:f 
        shl (8|M0)               r22.0<1>:d    r16.0<1;1,0>:d    22:w               {Compacted}
        mul (8|M0)               r100.0<1>:f   r13.0<1;1,0>:f    acc3.0<1;1,0>:f 
        mul (8|M0)               r19.0<1>:f    r19.0<1;1,0>:f    8.507059e+37:f               {Compacted}
        mul (8|M0)               r17.0<1>:f    r17.0<1;1,0>:f    8.507059e+37:f               {Compacted}
        mul (8|M0)               r18.0<1>:f    r32.0<1;1,0>:f    8.507059e+37:f               {Compacted}
        shl (8|M0)               r16.0<1>:d    r16.0<1;1,0>:d    28:w               {Compacted}
        bfn.0xE0 (8|M0)          r13.0<1>:ud   r15.0<1;0>:ud     r20.0<1;0>:ud     r6.0<0>:ud       {A@3} // (s0|s1)&s2
        mul (8|M0)               r15.0<1>:f    r11.0<1;1,0>:f    8.507059e+37:f               {Compacted,I@1}
        add (8|M0)               r45.0<1>:d    r3.0<1;1,0>:d     6144:w              
        add (8|M0)               r66.0<1>:d    r3.0<1;1,0>:d     7168:w              
        sync.nop                             null                             {Compacted,$1.src}
        mul (8|M0)               r14.0<1>:f    r54.0<1;1,0>:f    r109.0<1;1,0>:f  {Compacted,$0.dst}
        mul (8|M0)               r56.0<1>:f    r19.0<1;1,0>:f    acc3.0<1;1,0>:f  {F@5}
        mul (8|M0)               r101.0<1>:f   r17.0<1;1,0>:f    acc3.0<1;1,0>:f  {F@5}
        mul (8|M0)               r65.0<1>:f    r18.0<1;1,0>:f    acc3.0<1;1,0>:f  {F@5}
        bfn.0xE0 (8|M0)          r11.0<1>:ud   r22.0<1;0>:ud     r16.0<1;0>:ud     r6.0<0>:ud       {F@5} // (s0|s1)&s2
        mul (8|M0)               r61.0<1>:f    r15.0<1;1,0>:f    acc3.0<1;1,0>:f 
        add (8|M0)               r19.0<1>:d    r3.0<1;1,0>:d     5120:w               {F@4}
        add (8|M0)               r17.0<1>:d    r3.0<1;1,0>:d     3072:w               {F@3}
        add (8|M0)               r18.0<1>:d    r3.0<1;1,0>:d     4096:w               {F@2}
        add (8|M0)               r16.0<1>:d    r3.0<1;1,0>:d     2048:w              
        add (8|M0)               r15.0<1>:d    r3.0<1;1,0>:d     1024:w               {Compacted,F@1}
        send.slm (8|M0)          r96      r19     null:0  0x0            0x02403500           {A@5,$2} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r114     r17     null:0  0x0            0x02403500           {A@4,$3} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r122     r18     null:0  0x0            0x02403500           {A@3,$4} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r110     r16     null:0  0x0            0x02403500           {A@2,$5} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r118     r15     null:0  0x0            0x02403500           {A@1,$7} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r18      r45     null:0  0x0            0x02403500           {$8} // wr:1+0, rd:4; load.slm.d32x4.a32
        mad (8|M0)               acc2.0<1>:f   r14.0<1;0>:f      r55.0<1;0>:f      r108.0<1>:f      {Compacted}
        send.slm (8|M0)          r14      r66     null:0  0x0            0x02403500           {A@1,$9} // wr:1+0, rd:4; load.slm.d32x4.a32
        mul (8|M0)               r13.0<1>:f    r13.0<1;1,0>:f    8.507059e+37:f               {Compacted}
        mul (8|M0)               r11.0<1>:f    r11.0<1;1,0>:f    8.507059e+37:f               {Compacted}
        mul (8|M0)               r64.0<1>:f    r13.0<1;1,0>:f    acc3.0<1;1,0>:f  {F@2}
        mul (8|M0)               r13.0<1>:f    r47.0<1;1,0>:f    r105.0<1;1,0>:f  {Compacted,$1.dst}
        mad (8|M0)               r44.0<1>:f    acc2.0<1;0>:f     acc1.0<1;0>:f     r107.0<1>:f     
        mad (8|M0)               r13.0<1>:f    r13.0<1;0>:f      r51.0<1;0>:f      r104.0<1>:f      {Compacted,F@2}
        mul (8|M0)               acc2.0<1>:f   r4.0<1;1,0>:f     acc3.0<1;1,0>:f 
        mul (8|M0)               r41.0<1>:f    r54.0<1;1,0>:f    r99.0<1;1,0>:f   {Compacted,$2.dst}
        mul (8|M0)               r33.0<1>:f    r54.0<1;1,0>:f    r117.0<1;1,0>:f  {Compacted,$3.dst}
        mul (8|M0)               r29.0<1>:f    r54.0<1;1,0>:f    r125.0<1;1,0>:f  {Compacted,$4.dst}
        mul (8|M0)               r37.0<1>:f    r54.0<1;1,0>:f    r113.0<1;1,0>:f  {Compacted,$5.dst}
        mul (8|M0)               r84.0<1>:f    r11.0<1;1,0>:f    acc3.0<1;1,0>:f 
        mul (8|M0)               r43.0<1>:f    r54.0<1;1,0>:f    r21.0<1;1,0>:f   {Compacted,$8.dst}
        mad (8|M0)               r12.0<1>:f    r44.0<1;0>:f      acc0.0<1;0>:f     r106.0<1>:f      {Compacted,F@7}
        mul (8|M0)               r42.0<1>:f    r54.0<1;1,0>:f    r17.0<1;1,0>:f   {Compacted,$9.dst}
        mul (8|M0)               r4.0<1>:f     r40.0<1;1,0>:f    8.507059e+37:f               {Compacted}
        mad (8|M0)               r13.0<1>:f    r13.0<1;0>:f      r48.0<1;0>:f      r103.0<1>:f      {Compacted,F@7}
        mul (8|M0)               r11.0<1>:f    r54.0<1;1,0>:f    r121.0<1;1,0>:f  {Compacted,$7.dst}
        add (8|M0)               r44.0<1>:f    r12.0<1;1,0>:f    0.0:f               {Compacted,F@5}
        mul (8|M0)               r62.0<1>:f    r4.0<1;1,0>:f     acc3.0<1;1,0>:f  {F@4}
        mad (8|M0)               r12.0<1>:f    r13.0<1;0>:f      r49.0<1;0>:f      r102.0<1>:f      {Compacted,F@4}
        mul (8|M0)               acc3.0<1>:f   r27.0<1;1,0>:f    acc3.0<1;1,0>:f 
        mad (8|M0)               r17.0<1>:f    r11.0<1;0>:f      r55.0<1;0>:f      r120.0<1>:f      {Compacted,F@5}
        mad (8|M0)               r25.0<1>:f    r37.0<1;0>:f      r55.0<1;0>:f      r112.0<1>:f      {Compacted}
        mad (8|M0)               r21.0<1>:f    r33.0<1;0>:f      r55.0<1;0>:f      r116.0<1>:f      {Compacted}
        mad (8|M0)               r13.0<1>:f    r29.0<1;0>:f      r55.0<1;0>:f      r124.0<1>:f      {Compacted}
        mad (8|M0)               r24.0<1>:f    r41.0<1;0>:f      r55.0<1;0>:f      r98.0<1>:f       {Compacted}
        mad (8|M0)               r11.0<1>:f    r43.0<1;0>:f      r55.0<1;0>:f      r20.0<1>:f       {Compacted}
        mad (8|M0)               r10.0<1>:f    r42.0<1;0>:f      r55.0<1;0>:f      r16.0<1>:f       {Compacted}
        add (8|M0)               r42.0<1>:f    r44.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted,F@7}
        mad (8|M0)               r17.0<1>:f    r17.0<1;0>:f      acc1.0<1;0>:f     r119.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r16.0<1>:f    r25.0<1;0>:f      acc1.0<1;0>:f     r111.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r20.0<1>:f    r21.0<1;0>:f      acc1.0<1;0>:f     r115.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r13.0<1>:f    r13.0<1;0>:f      acc1.0<1;0>:f     r123.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r12.0<1>:f    r24.0<1;0>:f      acc1.0<1;0>:f     r97.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r11.0<1>:f    r11.0<1;0>:f      acc1.0<1;0>:f     r19.0<1>:f       {Compacted,F@7}
        mad (8|M0)               acc1.0<1>:f   r10.0<1;0>:f      acc1.0<1;0>:f     r15.0<1>:f       {Compacted,F@7}
        add (8|M0)               r67.0<1>:d    r3.0<1;1,0>:d     6272:w              
        mad (8|M0)               r17.0<1>:f    r17.0<1;0>:f      acc0.0<1;0>:f     r118.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r16.0<1>:f    r16.0<1;0>:f      acc0.0<1;0>:f     r110.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r15.0<1>:f    r20.0<1;0>:f      acc0.0<1;0>:f     r114.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r13.0<1>:f    r13.0<1;0>:f      acc0.0<1;0>:f     r122.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r12.0<1>:f    r12.0<1;0>:f      acc0.0<1;0>:f     r96.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r11.0<1>:f    r11.0<1;0>:f      acc0.0<1;0>:f     r18.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r10.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r14.0<1>:f      
        add (8|M0)               r14.0<1>:d    r3.0<1;1,0>:d     256:w               {Compacted,F@1}
        add (8|M0)               r18.0<1>:d    r3.0<1;1,0>:d     5248:w              
        send.slm (8|M0)          r102     r14     null:0  0x0            0x02403500           {A@2,$10} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r68.0<1>:d    r3.0<1;1,0>:d     7296:w              
        add (8|M0)               r54.0<1>:f    r17.0<1;1,0>:f    0.0:f               {Compacted}
        add (8|M0)               r66.0<1>:f    r16.0<1;1,0>:f    0.0:f               {Compacted}
        add (8|M0)               r57.0<1>:f    r15.0<1;1,0>:f    0.0:f               {Compacted}
        add (8|M0)               r14.0<1>:d    r3.0<1;1,0>:d     1152:w               {Compacted,$10.src}
        add (8|M0)               r17.0<1>:d    r3.0<1;1,0>:d     4224:w               {F@3}
        add (8|M0)               r16.0<1>:d    r3.0<1;1,0>:d     3200:w               {F@2}
        add (8|M0)               r15.0<1>:d    r3.0<1;1,0>:d     2176:w               {F@1}
        send.slm (8|M0)          r118     r67     null:0  0x0            0x02403500           {$14} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r114     r18     null:0  0x0            0x02403500           {A@6,$15} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r106     r14     null:0  0x0            0x02403500           {A@4,$0} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r122     r17     null:0  0x0            0x02403500           {A@3,$1} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r110     r16     null:0  0x0            0x02403500           {A@2,$2} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r96      r15     null:0  0x0            0x02403500           {A@1,$3} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r14      r68     null:0  0x0            0x02403500           {$4} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r55.0<1>:f    r13.0<1;1,0>:f    0.0:f               {Compacted}
        mul (8|M0)               acc1.0<1>:f   r9.0<1;1,0>:f     r105.0<1;1,0>:f  {Compacted,$10.dst}
        add (8|M0)               r45.0<1>:f    r12.0<1;1,0>:f    0.0:f               {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r46.0<1;0>:f      r104.0<1>:f     
        add (8|M0)               r44.0<1>:f    r11.0<1;1,0>:f    0.0:f               {Compacted}
        mul (8|M0)               r67.0<1>:f    r47.0<1;1,0>:f    r121.0<1;1,0>:f  {Compacted,$14.dst}
        mul (8|M0)               r37.0<1>:f    r47.0<1;1,0>:f    r117.0<1;1,0>:f  {Compacted,$15.dst}
        mul (8|M0)               r29.0<1>:f    r47.0<1;1,0>:f    r125.0<1;1,0>:f  {Compacted,$1.dst}
        mul (8|M0)               r33.0<1>:f    r47.0<1;1,0>:f    r113.0<1;1,0>:f  {Compacted,$2.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r76.0<1;0>:f      r103.0<1>:f     
        mul (8|M0)               acc0.0<1>:f   r47.0<1;1,0>:f    r109.0<1;1,0>:f  {Compacted,$0.dst}
        mul (8|M0)               r13.0<1>:f    r47.0<1;1,0>:f    r99.0<1;1,0>:f   {Compacted,$3.dst}
        mul (8|M0)               r41.0<1>:f    r47.0<1;1,0>:f    r17.0<1;1,0>:f   {Compacted,$4.dst}
        add (8|M0)               r43.0<1>:f    r10.0<1;1,0>:f    0.0:f               {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r77.0<1;0>:f      r102.0<1>:f     
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r51.0<1;0>:f      r108.0<1>:f     
        mad (8|M0)               r25.0<1>:f    r13.0<1;0>:f      r51.0<1;0>:f      r98.0<1>:f       {Compacted,F@5}
        mad (8|M0)               r21.0<1>:f    r33.0<1;0>:f      r51.0<1;0>:f      r112.0<1>:f      {Compacted}
        mad (8|M0)               r13.0<1>:f    r29.0<1;0>:f      r51.0<1;0>:f      r124.0<1>:f      {Compacted}
        mad (8|M0)               r24.0<1>:f    r37.0<1;0>:f      r51.0<1;0>:f      r116.0<1>:f      {Compacted}
        mad (8|M0)               r11.0<1>:f    r67.0<1;0>:f      r51.0<1;0>:f      r120.0<1>:f      {Compacted}
        mad (8|M0)               r10.0<1>:f    r41.0<1;0>:f      r51.0<1;0>:f      r16.0<1>:f       {Compacted,F@7}
        add (8|M0)               r47.0<1>:f    r42.0<1;1,0>:f    acc1.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r48.0<1;0>:f      r107.0<1>:f     
        mad (8|M0)               acc1.0<1>:f   r25.0<1;0>:f      r48.0<1;0>:f      r97.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r20.0<1>:f    r21.0<1;0>:f      r48.0<1;0>:f      r111.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r13.0<1>:f    r13.0<1;0>:f      r48.0<1;0>:f      r123.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r12.0<1>:f    r24.0<1;0>:f      r48.0<1;0>:f      r115.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r11.0<1>:f    r11.0<1;0>:f      r48.0<1;0>:f      r119.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r10.0<1>:f    r10.0<1;0>:f      r48.0<1;0>:f      r15.0<1>:f       {Compacted,F@7}
        add (8|M0)               r19.0<1>:d    r3.0<1;1,0>:d     6400:w              
        mad (8|M0)               r17.0<1>:f    acc0.0<1;0>:f     r49.0<1;0>:f      r106.0<1>:f     
        mad (8|M0)               r16.0<1>:f    acc1.0<1;0>:f     r49.0<1;0>:f      r96.0<1>:f      
        mad (8|M0)               r15.0<1>:f    r20.0<1;0>:f      r49.0<1;0>:f      r110.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r13.0<1>:f    r13.0<1;0>:f      r49.0<1;0>:f      r122.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r12.0<1>:f    r12.0<1;0>:f      r49.0<1;0>:f      r114.0<1>:f      {Compacted,F@7}
        mad (8|M0)               acc0.0<1>:f   r11.0<1;0>:f      r49.0<1;0>:f      r118.0<1>:f      {Compacted,F@7}
        mad (8|M0)               acc1.0<1>:f   r10.0<1;0>:f      r49.0<1;0>:f      r14.0<1>:f       {Compacted,F@7}
        add (8|M0)               r18.0<1>:d    r3.0<1;1,0>:d     5376:w              
        add (8|M0)               r68.0<1>:f    r43.0<1;1,0>:f    acc1.0<1;1,0>:f 
        add (8|M0)               r10.0<1>:d    r3.0<1;1,0>:d     384:w               {Compacted,F@2}
        add (8|M0)               r49.0<1>:f    r57.0<1;1,0>:f    r15.0<1;1,0>:f   {Compacted}
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          r106     r10     null:0  0x0            0x02403500           {$5} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r48.0<1>:f    r55.0<1;1,0>:f    r13.0<1;1,0>:f   {Compacted}
        add (8|M0)               r67.0<1>:f    r44.0<1;1,0>:f    acc0.0<1;1,0>:f 
        add (8|M0)               r57.0<1>:d    r3.0<1;1,0>:d     7424:w               {F@3}
        add (8|M0)               r10.0<1>:d    r3.0<1;1,0>:d     1280:w               {Compacted,$5.src}
        add (8|M0)               r55.0<1>:f    r45.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted}
        add (8|M0)               r13.0<1>:d    r3.0<1;1,0>:d     4352:w               {F@3}
        add (8|M0)               r11.0<1>:d    r3.0<1;1,0>:d     2304:w              
        add (8|M0)               r12.0<1>:d    r3.0<1;1,0>:d     3328:w               {F@1}
        send.slm (8|M0)          r114     r19     null:0  0x0            0x02403500           {$7} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r96      r18     null:0  0x0            0x02403500           {$8} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r102     r10     null:0  0x0            0x02403500           {A@4,$9} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r110     r13     null:0  0x0            0x02403500           {A@3,$10} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r122     r11     null:0  0x0            0x02403500           {A@2,$14} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r118     r12     null:0  0x0            0x02403500           {A@1,$15} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r18      r57     null:0  0x0            0x02403500           {$0} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r54.0<1>:f    r54.0<1;1,0>:f    r17.0<1;1,0>:f   {Compacted}
        add (8|M0)               r17.0<1>:d    r3.0<1;1,0>:d     1408:w               {Compacted,F@1}
        add (8|M0)               r51.0<1>:f    r66.0<1;1,0>:f    r16.0<1;1,0>:f   {Compacted}
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          r10      r17     null:0  0x0            0x02403500           {$1} // wr:1+0, rd:4; load.slm.d32x4.a32
        mul (8|M0)               acc1.0<1>:f   r7.0<1;1,0>:f     r109.0<1;1,0>:f  {Compacted,$5.dst}
        mul (8|M0)               r45.0<1>:f    r9.0<1;1,0>:f     r117.0<1;1,0>:f  {Compacted,$7.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r50.0<1;0>:f      r108.0<1>:f     
        mul (8|M0)               r41.0<1>:f    r9.0<1;1,0>:f     r99.0<1;1,0>:f   {Compacted,$8.dst}
        mul (8|M0)               r15.0<1>:f    r9.0<1;1,0>:f     r105.0<1;1,0>:f  {Compacted,$9.dst}
        mul (8|M0)               r33.0<1>:f    r9.0<1;1,0>:f     r113.0<1;1,0>:f  {Compacted,$10.dst}
        mul (8|M0)               acc0.0<1>:f   r9.0<1;1,0>:f     r125.0<1;1,0>:f  {Compacted,$14.dst}
        mul (8|M0)               r37.0<1>:f    r9.0<1;1,0>:f     r121.0<1;1,0>:f  {Compacted,$15.dst}
        mul (8|M0)               r25.0<1>:f    r9.0<1;1,0>:f     r21.0<1;1,0>:f   {Compacted,$0.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r52.0<1;0>:f      r107.0<1>:f     
        mul (8|M0)               r14.0<1>:f    r7.0<1;1,0>:f     r13.0<1;1,0>:f   {Compacted,$1.dst}
        mad (8|M0)               r9.0<1>:f     acc1.0<1;0>:f     r53.0<1;0>:f      r106.0<1>:f     
        mad (8|M0)               acc1.0<1>:f   r15.0<1;0>:f      r46.0<1;0>:f      r104.0<1>:f      {Compacted,F@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r46.0<1;0>:f      r124.0<1>:f     
        mad (8|M0)               r17.0<1>:f    r37.0<1;0>:f      r46.0<1;0>:f      r120.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r16.0<1>:f    r33.0<1;0>:f      r46.0<1;0>:f      r112.0<1>:f      {Compacted}
        mad (8|M0)               r15.0<1>:f    r41.0<1;0>:f      r46.0<1;0>:f      r98.0<1>:f       {Compacted}
        mad (8|M0)               r24.0<1>:f    r45.0<1;0>:f      r46.0<1;0>:f      r116.0<1>:f      {Compacted}
        mad (8|M0)               r25.0<1>:f    r25.0<1;0>:f      r46.0<1;0>:f      r20.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r12.0<1>:f    r14.0<1;0>:f      r50.0<1;0>:f      r12.0<1>:f       {Compacted,F@7}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r76.0<1;0>:f      r103.0<1>:f     
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r76.0<1;0>:f      r123.0<1>:f     
        mad (8|M0)               r17.0<1>:f    r17.0<1;0>:f      r76.0<1;0>:f      r119.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r16.0<1>:f    r16.0<1;0>:f      r76.0<1;0>:f      r111.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r15.0<1>:f    r15.0<1;0>:f      r76.0<1;0>:f      r97.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r24.0<1>:f    r24.0<1;0>:f      r76.0<1;0>:f      r115.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r13.0<1>:f    r25.0<1;0>:f      r76.0<1;0>:f      r19.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r12.0<1>:f    r12.0<1;0>:f      r52.0<1;0>:f      r11.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r20.0<1>:f    acc1.0<1;0>:f     r77.0<1;0>:f      r102.0<1>:f     
        mad (8|M0)               r19.0<1>:f    acc0.0<1;0>:f     r77.0<1;0>:f      r122.0<1>:f     
        mad (8|M0)               r17.0<1>:f    r17.0<1;0>:f      r77.0<1;0>:f      r118.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r16.0<1>:f    r16.0<1;0>:f      r77.0<1;0>:f      r110.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r15.0<1>:f    r15.0<1;0>:f      r77.0<1;0>:f      r96.0<1>:f       {Compacted,F@7}
        mad (8|M0)               acc1.0<1>:f   r24.0<1;0>:f      r77.0<1;0>:f      r114.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r13.0<1>:f    r13.0<1;0>:f      r77.0<1;0>:f      r18.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r10.0<1>:f    r12.0<1;0>:f      r53.0<1;0>:f      r10.0<1>:f       {Compacted,F@7}
        add (8|M0)               acc0.0<1>:f   r54.0<1;1,0>:f    r20.0<1;1,0>:f   {Compacted,F@7}
        add (8|M0)               r57.0<1>:f    r55.0<1;1,0>:f    r15.0<1;1,0>:f   {Compacted,F@5}
        add (8|M0)               r55.0<1>:f    r67.0<1;1,0>:f    acc1.0<1;1,0>:f 
        add (8|M0)               r67.0<1>:f    r68.0<1;1,0>:f    r13.0<1;1,0>:f   {Compacted,F@5}
        add (8|M0)               r68.0<1>:f    acc0.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted,F@5}
// The next key (r6.4 + 16, if this subgroup has one) is asked for here, from the middle of this round: r42/r43 and
// r76/r77 take its 16 code bytes a lane, r44 its 16 scale bytes. Nothing reads these five from here on, and the next
// round's top waits for them. r11, r13 and r14 only carry the addresses, and the SLM loads below write them again,
// so the sends must have read them first.
(W)     add (1|M0)               r11.0<1>:d    r6.4<0;1,0>:d     16:w
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r11.0<0;1,0>:ud   r6.5<0;1,0>:ud    {I@1}
(W)     add (1|M0)               r11.0<1>:d    r11.0<0;1,0>:d    r93.5<0;1,0>:d
(W)     mul (1|M0)               r11.0<1>:d    r11.0<0;1,0>:d    r6.14<0;1,0>:uw   {I@1}
(W)     mul (1|M0)               r11.1<1>:d    r93.6<0;1,0>:d    144:w
(W)     add3 (1|M0)              r11.0<1>:d    r5.3<0;0>:d       r11.0<0;0>:d      r11.1<0>:d       {I@1}
        mul (8|M0)               r13.0<1>:d    r93.0<1;1,0>:w    16:w              {F@2}
        add (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    r11.0<0;1,0>:d    {I@1}
        add (8|M0)               r14.0<1>:d    r13.0<1;1,0>:d    8:w               {I@1}
(W)     add (1|M0)               r11.0<1>:d    r11.0<0;1,0>:d    128:w             {I@3}
(W)     mov (1|M0)               a0.0<1>:ud    r6.2<0;1,0>:d
(f1.0)  send.ugm (8|M0)          r42      r13     null:0  a0.0        0x22201500           {ExBSO,A@1,$6} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
(f1.0)  send.ugm (8|M0)          r76      r14     null:0  a0.0        0x22201500           {ExBSO,$11} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
(W&f1.0) send.ugm (1|M0)         r44      r11     null:0  a0.0        0x2210B500           {ExBSO,$12} // wr:1+0, rd:1; load.ugm.d32x4t.a32.bss[a0.0]
        sync.allrd                           ($6,$11,$12)
        add (8|M0)               r10.0<1>:d    r3.0<1;1,0>:d     512:w               {Compacted,F@1}
        add (8|M0)               r12.0<1>:d    r3.0<1;1,0>:d     4480:w
        send.slm (8|M0)          r106     r10     null:0  0x0            0x02403500           {A@2,$2} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r15.0<1>:d    r3.0<1;1,0>:d     7552:w              
        add (8|M0)               r14.0<1>:d    r3.0<1;1,0>:d     6528:w              
        add (8|M0)               r13.0<1>:d    r3.0<1;1,0>:d     5504:w              
        add (8|M0)               r11.0<1>:d    r3.0<1;1,0>:d     3456:w              
        add (8|M0)               r10.0<1>:d    r3.0<1;1,0>:d     2432:w               {$2.src}
        send.slm (8|M0)          r114     r12     null:0  0x0            0x02403500           {A@6,$3} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r118     r15     null:0  0x0            0x02403500           {A@5,$4} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r124     r14     null:0  0x0            0x02403500           {A@4,$5} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r96      r13     null:0  0x0            0x02403500           {A@3,$7} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r110     r11     null:0  0x0            0x02403500           {A@2,$8} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r102     r10     null:0  0x0            0x02403500           {A@1,$9} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r25.0<1>:d    r3.0<1;1,0>:d     3584:w              
        add (8|M0)               r66.0<1>:f    r48.0<1;1,0>:f    r16.0<1;1,0>:f   {Compacted}
        add (8|M0)               r11.0<1>:d    r3.0<1;1,0>:d     2560:w               {$8.src}
        add (8|M0)               r10.0<1>:d    r3.0<1;1,0>:d     1536:w               {Compacted,$9.src}
        mul (8|M0)               acc1.0<1>:f   acc2.0<1;1,0>:f   r109.0<1;1,0>:f  {Compacted,$2.dst}
        add (8|M0)               r51.0<1>:f    r51.0<1;1,0>:f    r19.0<1;1,0>:f   {Compacted}
        send.slm (8|M0)          r18      r10     null:0  0x0            0x02403500           {A@1,$10} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r54.0<1>:f    r49.0<1;1,0>:f    r17.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r58.0<1;0>:f      r108.0<1>:f     
        send.slm (8|M0)          r14      r11     null:0  0x0            0x02403500           {A@2,$14} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r10      r25     null:0  0x0            0x02403500           {$15} // wr:1+0, rd:4; load.slm.d32x4.a32
        mad (8|M0)               r24.0<1>:f    acc1.0<1;0>:f     acc3.0<1;0>:f     r107.0<1>:f     
        add (8|M0)               r9.0<1>:f     r47.0<1;1,0>:f    r9.0<1;1,0>:f    {Compacted}
        mul (8|M0)               r41.0<1>:f    r7.0<1;1,0>:f     r117.0<1;1,0>:f  {Compacted,$3.dst}
        mul (8|M0)               r45.0<1>:f    r7.0<1;1,0>:f     r121.0<1;1,0>:f  {Compacted,$4.dst}
        mul (8|M0)               r37.0<1>:f    r7.0<1;1,0>:f     r99.0<1;1,0>:f   {Compacted,$7.dst}
        mul (8|M0)               acc0.0<1>:f   r7.0<1;1,0>:f     r105.0<1;1,0>:f  {Compacted,$9.dst}
        mul (8|M0)               r49.0<1>:f    r7.0<1;1,0>:f     r127.0<1;1,0>:f  {Compacted,$5.dst}
        mul (8|M0)               acc1.0<1>:f   r7.0<1;1,0>:f     r113.0<1;1,0>:f  {Compacted,$8.dst}
        mad (8|M0)               r7.0<1>:f     r24.0<1;0>:f      r56.0<1;0>:f      r106.0<1>:f      {Compacted,F@7}
        mul (8|M0)               r17.0<1>:f    acc2.0<1;1,0>:f   r17.0<1;1,0>:f   {Compacted,$14.dst}
        mul (8|M0)               r13.0<1>:f    acc2.0<1;1,0>:f   r13.0<1;1,0>:f   {Compacted,$15.dst}
        mad (8|M0)               r33.0<1>:f    acc0.0<1;0>:f     r50.0<1;0>:f      r104.0<1>:f     
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r50.0<1;0>:f      r112.0<1>:f     
        mad (8|M0)               r25.0<1>:f    r41.0<1;0>:f      r50.0<1;0>:f      r116.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r24.0<1>:f    r37.0<1;0>:f      r50.0<1;0>:f      r98.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r23.0<1>:f    r49.0<1;0>:f      r50.0<1;0>:f      r126.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r22.0<1>:f    r45.0<1;0>:f      r50.0<1;0>:f      r120.0<1>:f      {Compacted}
        add (8|M0)               r7.0<1>:f     r9.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,F@7}
        mul (8|M0)               acc0.0<1>:f   acc2.0<1;1,0>:f   r21.0<1;1,0>:f   {Compacted,$10.dst}
        mad (8|M0)               r33.0<1>:f    r33.0<1;0>:f      r52.0<1;0>:f      r103.0<1>:f      {Compacted,F@7}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r52.0<1;0>:f      r111.0<1>:f     
        mad (8|M0)               r29.0<1>:f    r25.0<1;0>:f      r52.0<1;0>:f      r115.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r21.0<1>:f    r24.0<1;0>:f      r52.0<1;0>:f      r97.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r25.0<1>:f    r23.0<1;0>:f      r52.0<1;0>:f      r125.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r28.0<1>:f    r22.0<1;0>:f      r52.0<1;0>:f      r119.0<1>:f      {Compacted,F@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r58.0<1;0>:f      r20.0<1>:f      
        mad (8|M0)               r16.0<1>:f    r17.0<1;0>:f      r58.0<1;0>:f      r16.0<1>:f       {Compacted}
        mad (8|M0)               r23.0<1>:f    r13.0<1;0>:f      r58.0<1;0>:f      r12.0<1>:f       {Compacted}
        mad (8|M0)               r22.0<1>:f    r33.0<1;0>:f      r53.0<1;0>:f      r102.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r13.0<1>:f    acc1.0<1;0>:f     r53.0<1;0>:f      r110.0<1>:f     
        mad (8|M0)               r9.0<1>:f     r29.0<1;0>:f      r53.0<1;0>:f      r114.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r21.0<1>:f    r21.0<1;0>:f      r53.0<1;0>:f      r96.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r20.0<1>:f    r25.0<1;0>:f      r53.0<1;0>:f      r124.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r17.0<1>:f    r28.0<1;0>:f      r53.0<1;0>:f      r118.0<1>:f      {Compacted,F@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc3.0<1;0>:f     r19.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   r16.0<1;0>:f      acc3.0<1;0>:f     r15.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r15.0<1>:f    r23.0<1;0>:f      acc3.0<1;0>:f     r11.0<1>:f       {Compacted,F@7}
        add (8|M0)               r13.0<1>:f    r54.0<1;1,0>:f    r13.0<1;1,0>:f   {Compacted,F@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r56.0<1;0>:f      r18.0<1>:f      
        mad (8|M0)               r11.0<1>:f    acc1.0<1;0>:f     r56.0<1;0>:f      r14.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   r15.0<1;0>:f      r56.0<1;0>:f      r10.0<1>:f       {Compacted,F@4}
        add (8|M0)               r39.0<1>:f    r55.0<1;1,0>:f    r20.0<1;1,0>:f   {Compacted}
        add (8|M0)               r55.0<1>:f    r13.0<1;1,0>:f    acc1.0<1;1,0>:f  {F@5}
        add (8|M0)               r10.0<1>:d    r3.0<1;1,0>:d     640:w               {Compacted,F@3}
        add (8|M0)               acc1.0<1>:f   r51.0<1;1,0>:f    r22.0<1;1,0>:f   {Compacted}
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          r110     r10     null:0  0x0            0x02403500           {$0} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r54.0<1>:f    r68.0<1;1,0>:f    acc0.0<1;1,0>:f 
        add (8|M0)               r13.0<1>:d    r3.0<1;1,0>:d     7680:w               {F@3}
        add (8|M0)               r41.0<1>:f    acc1.0<1;1,0>:f   r11.0<1;1,0>:f   {Compacted}
        add (8|M0)               r10.0<1>:d    r3.0<1;1,0>:d     4608:w               {$0.src}
        add (8|M0)               r12.0<1>:d    r3.0<1;1,0>:d     6656:w              
        add (8|M0)               r11.0<1>:d    r3.0<1;1,0>:d     5632:w               {F@1}
        send.slm (8|M0)          r118     r13     null:0  0x0            0x02403500           {A@4,$1} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r106     r12     null:0  0x0            0x02403500           {A@2,$2} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r50      r11     null:0  0x0            0x02403500           {A@1,$3} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r37.0<1>:d    r3.0<1;1,0>:d     5760:w              
        add (8|M0)               r9.0<1>:f     r66.0<1;1,0>:f    r9.0<1;1,0>:f    {Compacted}
        add (8|M0)               r38.0<1>:f    r57.0<1;1,0>:f    r21.0<1;1,0>:f   {Compacted}
        add (8|M0)               r40.0<1>:f    r67.0<1;1,0>:f    r17.0<1;1,0>:f   {Compacted}
        send.slm (8|M0)          r66      r10     null:0  0x0            0x02403500           {A@1,$4} // wr:1+0, rd:4; load.slm.d32x4.a32
        mul (8|M0)               acc0.0<1>:f   r62.0<1;1,0>:f    r113.0<1;1,0>:f  {Compacted,$0.dst}
        add (8|M0)               r13.0<1>:d    r3.0<1;1,0>:d     4736:w               {$1.src}
        add (8|M0)               r12.0<1>:d    r3.0<1;1,0>:d     3712:w               {$2.src}
        add (8|M0)               r11.0<1>:d    r3.0<1;1,0>:d     2688:w               {$3.src}
        add (8|M0)               r57.0<1>:d    r3.0<1;1,0>:d     6784:w              
        add (8|M0)               r10.0<1>:d    r3.0<1;1,0>:d     1664:w               {Compacted,$4.src}
        send.slm (8|M0)          r102     r13     null:0  0x0            0x02403500           {A@5,$5} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r96      r12     null:0  0x0            0x02403500           {A@4,$7} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r122     r11     null:0  0x0            0x02403500           {A@3,$8} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r114     r10     null:0  0x0            0x02403500           {A@1,$9} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r10      r57     null:0  0x0            0x02403500           {$10} // wr:1+0, rd:4; load.slm.d32x4.a32
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r70.0<1;0>:f      r112.0<1>:f     
        send.slm (8|M0)          r14      r37     null:0  0x0            0x02403500           {$14} // wr:1+0, rd:4; load.slm.d32x4.a32
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r100.0<1;0>:f     r111.0<1>:f     
        mul (8|M0)               r45.0<1>:f    acc2.0<1;1,0>:f   r121.0<1;1,0>:f  {Compacted,$1.dst}
        mul (8|M0)               r49.0<1>:f    acc2.0<1;1,0>:f   r109.0<1;1,0>:f  {Compacted,$2.dst}
        mul (8|M0)               acc1.0<1>:f   acc2.0<1;1,0>:f   r53.0<1;1,0>:f   {Compacted,$3.dst}
        mul (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r69.0<1;1,0>:f   {Compacted,$4.dst}
        mad (8|M0)               r8.0<1>:f     acc0.0<1;0>:f     r101.0<1;0>:f     r110.0<1>:f     
        mul (8|M0)               r21.0<1>:f    r62.0<1;1,0>:f    r105.0<1;1,0>:f  {Compacted,$5.dst}
        mul (8|M0)               r25.0<1>:f    r62.0<1;1,0>:f    r99.0<1;1,0>:f   {Compacted,$7.dst}
        mul (8|M0)               r29.0<1>:f    r62.0<1;1,0>:f    r125.0<1;1,0>:f  {Compacted,$8.dst}
        mul (8|M0)               r33.0<1>:f    r62.0<1;1,0>:f    r13.0<1;1,0>:f   {Compacted,$10.dst}
        mad (8|M0)               r37.0<1>:f    acc2.0<1;0>:f     r58.0<1;0>:f      r68.0<1>:f       {$14.src}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r58.0<1;0>:f      r52.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   r49.0<1;0>:f      r58.0<1;0>:f      r108.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r34.0<1>:f    r45.0<1;0>:f      r58.0<1;0>:f      r120.0<1>:f      {Compacted}
        mul (8|M0)               r17.0<1>:f    r62.0<1;1,0>:f    r17.0<1;1,0>:f   {Compacted,$14.dst}
        add (8|M0)               r7.0<1>:f     r7.0<1;1,0>:f     r8.0<1;1,0>:f    {Compacted,F@7}
        mul (8|M0)               acc2.0<1>:f   r62.0<1;1,0>:f    r117.0<1;1,0>:f  {Compacted,$9.dst}
        mad (8|M0)               r37.0<1>:f    r37.0<1;0>:f      acc3.0<1;0>:f     r67.0<1>:f       {Compacted,F@7}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     acc3.0<1;0>:f     r51.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc3.0<1;0>:f     r107.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   r34.0<1;0>:f      acc3.0<1;0>:f     r119.0<1>:f      {Compacted,F@7}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r70.0<1;0>:f      r116.0<1>:f     
        mad (8|M0)               r29.0<1>:f    r29.0<1;0>:f      r70.0<1;0>:f      r124.0<1>:f      {Compacted}
        mad (8|M0)               r13.0<1>:f    r25.0<1;0>:f      r70.0<1;0>:f      r98.0<1>:f       {Compacted}
        mad (8|M0)               r28.0<1>:f    r21.0<1;0>:f      r70.0<1;0>:f      r104.0<1>:f      {Compacted}
        mad (8|M0)               r8.0<1>:f     r17.0<1;0>:f      r70.0<1;0>:f      r16.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r16.0<1>:f    r33.0<1;0>:f      r70.0<1;0>:f      r12.0<1>:f       {Compacted}
        mad (8|M0)               r25.0<1>:f    r37.0<1;0>:f      r56.0<1;0>:f      r66.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r21.0<1>:f    acc1.0<1;0>:f     r56.0<1;0>:f      r50.0<1>:f      
        mad (8|M0)               r24.0<1>:f    acc0.0<1;0>:f     r56.0<1;0>:f      r106.0<1>:f     
        mad (8|M0)               r4.0<1>:f     acc3.0<1;0>:f     r56.0<1;0>:f      r118.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r100.0<1;0>:f     r115.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   r29.0<1;0>:f      r100.0<1;0>:f     r123.0<1>:f      {Compacted,F@7}
        mad (8|M0)               acc1.0<1>:f   r13.0<1;0>:f      r100.0<1;0>:f     r97.0<1>:f       {Compacted,F@7}
        mad (8|M0)               acc0.0<1>:f   r28.0<1;0>:f      r100.0<1;0>:f     r103.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r8.0<1>:f     r8.0<1;0>:f       r100.0<1;0>:f     r15.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r16.0<1>:f    r16.0<1;0>:f      r100.0<1;0>:f     r11.0<1>:f       {Compacted,F@7}
        add (8|M0)               r23.0<1>:f    r9.0<1;1,0>:f     r25.0<1;1,0>:f   {Compacted,F@7}
        add (8|M0)               r19.0<1>:f    r39.0<1;1,0>:f    r24.0<1;1,0>:f   {Compacted,F@7}
        mad (8|M0)               r15.0<1>:f    acc2.0<1;0>:f     r101.0<1;0>:f     r114.0<1>:f     
        mad (8|M0)               r9.0<1>:f     acc3.0<1;0>:f     r101.0<1;0>:f     r122.0<1>:f     
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r101.0<1;0>:f     r96.0<1>:f      
        mad (8|M0)               r12.0<1>:f    acc0.0<1;0>:f     r101.0<1;0>:f     r102.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   r8.0<1;0>:f       r101.0<1;0>:f     r14.0<1>:f       {Compacted,F@7}
        mad (8|M0)               acc2.0<1>:f   r16.0<1;0>:f      r101.0<1;0>:f     r10.0<1>:f       {Compacted,F@7}
        add (8|M0)               acc0.0<1>:f   r38.0<1;1,0>:f    r21.0<1;1,0>:f   {Compacted}
        add (8|M0)               r69.0<1>:f    r19.0<1;1,0>:f    acc2.0<1;1,0>:f  {F@7}
        add (8|M0)               r8.0<1>:d     r3.0<1;1,0>:d     768:w               {Compacted,F@4}
        add (8|M0)               r14.0<1>:d    r3.0<1;1,0>:d     5888:w              
        send.slm (8|M0)          r102     r8      null:0  0x0            0x02403500           {A@2,$15} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r8.0<1>:d     r3.0<1;1,0>:d     896:w               {Compacted,$15.src}
        add (8|M0)               r16.0<1>:d    r3.0<1;1,0>:d     7936:w               {F@3}
        send.slm (8|M0)          r106     r8      null:0  0x0            0x02403500           {A@2,$0} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r8.0<1>:d     r3.0<1;1,0>:d     7808:w               {$0.src}
        add (8|M0)               r58.0<1>:f    r54.0<1;1,0>:f    r15.0<1;1,0>:f   {Compacted}
        add (8|M0)               r67.0<1>:f    r55.0<1;1,0>:f    acc1.0<1;1,0>:f 
        send.slm (8|M0)          r54      r8      null:0  0x0            0x02403500           {A@1,$1} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r66.0<1>:f    r23.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted}
        add (8|M0)               r68.0<1>:f    acc0.0<1;1,0>:f   acc3.0<1;1,0>:f 
        add (8|M0)               r15.0<1>:d    r3.0<1;1,0>:d     6912:w              
        mul (8|M0)               acc3.0<1>:f   r60.0<1;1,0>:f    r105.0<1;1,0>:f  {Compacted,$15.dst}
        add (8|M0)               r13.0<1>:d    r3.0<1;1,0>:d     4864:w              
        add (8|M0)               r8.0<1>:d     r3.0<1;1,0>:d     1792:w               {Compacted,$1.src}
        add (8|M0)               r12.0<1>:d    r3.0<1;1,0>:d     3840:w               {F@3}
        add (8|M0)               r11.0<1>:d    r3.0<1;1,0>:d     2816:w              
        send.slm (8|M0)          r30      r14     null:0  0x0            0x02403500           {$2} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r22      r16     null:0  0x0            0x02403500           {$3} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r26      r15     null:0  0x0            0x02403500           {A@5,$4} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r122     r13     null:0  0x0            0x02403500           {A@4,$5} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r110     r8      null:0  0x0            0x02403500           {A@3,$7} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r118     r12     null:0  0x0            0x02403500           {A@2,$8} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r114     r11     null:0  0x0            0x02403500           {A@1,$9} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r52.0<1>:d    r3.0<1;1,0>:d     2944:w              
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r59.0<1;0>:f      r104.0<1>:f     
        add (8|M0)               r8.0<1>:d     r3.0<1;1,0>:d     1920:w               {Compacted,$7.src}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r61.0<1;0>:f      r103.0<1>:f     
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          r14      r8      null:0  0x0            0x02403500           {$10} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r10      r52     null:0  0x0            0x02403500           {$14} // wr:1+0, rd:4; load.slm.d32x4.a32
        mul (8|M0)               acc1.0<1>:f   r65.0<1;1,0>:f    r109.0<1;1,0>:f  {Compacted,$0.dst}
        mul (8|M0)               acc0.0<1>:f   r62.0<1;1,0>:f    r57.0<1;1,0>:f   {Compacted,$1.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r63.0<1;0>:f      r108.0<1>:f     
        mul (8|M0)               r51.0<1>:f    r60.0<1;1,0>:f    r33.0<1;1,0>:f   {Compacted,$2.dst}
        mul (8|M0)               r49.0<1>:f    r60.0<1;1,0>:f    r125.0<1;1,0>:f  {Compacted,$5.dst}
        mul (8|M0)               r19.0<1>:f    r60.0<1;1,0>:f    r113.0<1;1,0>:f  {Compacted,$7.dst}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r64.0<1;0>:f      r102.0<1>:f     
        mul (8|M0)               r45.0<1>:f    r60.0<1;1,0>:f    r121.0<1;1,0>:f  {Compacted,$8.dst}
        sync.nop                             null                             {Compacted,$14.src}
        mul (8|M0)               r52.0<1>:f    r60.0<1;1,0>:f    r29.0<1;1,0>:f   {Compacted,$4.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r70.0<1;0>:f      r56.0<1>:f      
        mad (8|M0)               r21.0<1>:f    acc1.0<1;0>:f     r84.0<1;0>:f      r107.0<1>:f     
        mul (8|M0)               acc1.0<1>:f   r60.0<1;1,0>:f    r25.0<1;1,0>:f   {Compacted,$3.dst}
        mul (8|M0)               acc2.0<1>:f   r60.0<1;1,0>:f    r117.0<1;1,0>:f  {Compacted,$9.dst}
        add (8|M0)               r9.0<1>:f     r41.0<1;1,0>:f    r9.0<1;1,0>:f    {Compacted}
        add (8|M0)               r7.0<1>:f     r7.0<1;1,0>:f     acc3.0<1;1,0>:f 
        mad (8|M0)               r41.0<1>:f    acc0.0<1;0>:f     r100.0<1;0>:f     r55.0<1>:f      
        mad (8|M0)               r37.0<1>:f    r19.0<1;0>:f      r59.0<1;0>:f      r112.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r25.0<1>:f    acc2.0<1;0>:f     r59.0<1;0>:f      r116.0<1>:f     
        mad (8|M0)               r33.0<1>:f    r45.0<1;0>:f      r59.0<1;0>:f      r120.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r20.0<1>:f    r49.0<1;0>:f      r59.0<1;0>:f      r124.0<1>:f      {Compacted}
        mad (8|M0)               r19.0<1>:f    r51.0<1;0>:f      r59.0<1;0>:f      r32.0<1>:f       {Compacted}
        mad (8|M0)               r18.0<1>:f    r52.0<1;0>:f      r59.0<1;0>:f      r28.0<1>:f       {Compacted}
        mad (8|M0)               r29.0<1>:f    acc1.0<1;0>:f     r59.0<1;0>:f      r24.0<1>:f      
        mad (8|M0)               r8.0<1>:f     r21.0<1;0>:f      r85.0<1;0>:f      r106.0<1>:f      {Compacted,$10.src}
        mul (8|M0)               r32.0<1>:f    r65.0<1;1,0>:f    r13.0<1;1,0>:f   {Compacted,$14.dst}
        mul (8|M0)               acc0.0<1>:f   r65.0<1;1,0>:f    r17.0<1;1,0>:f   {Compacted,$10.dst}
        add (8|M0)               r4.0<1>:f     r40.0<1;1,0>:f    r4.0<1;1,0>:f    {Compacted}
        mad (8|M0)               acc2.0<1>:f   r41.0<1;0>:f      r101.0<1;0>:f     r54.0<1>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   r37.0<1;0>:f      r61.0<1;0>:f      r111.0<1>:f      {Compacted}
        mad (8|M0)               acc3.0<1>:f   r25.0<1;0>:f      r61.0<1;0>:f      r115.0<1>:f      {Compacted}
        mad (8|M0)               r24.0<1>:f    r33.0<1;0>:f      r61.0<1;0>:f      r119.0<1>:f      {Compacted}
        mad (8|M0)               r20.0<1>:f    r20.0<1;0>:f      r61.0<1;0>:f      r123.0<1>:f      {Compacted}
        mad (8|M0)               r19.0<1>:f    r19.0<1;0>:f      r61.0<1;0>:f      r31.0<1>:f       {Compacted}
        mad (8|M0)               r18.0<1>:f    r18.0<1;0>:f      r61.0<1;0>:f      r27.0<1>:f       {Compacted}
        mad (8|M0)               r17.0<1>:f    r29.0<1;0>:f      r61.0<1;0>:f      r23.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r63.0<1;0>:f      r16.0<1>:f      
        mad (8|M0)               r21.0<1>:f    r32.0<1;0>:f      r63.0<1;0>:f      r12.0<1>:f       {Compacted}
        add (8|M0)               r23.0<1>:f    r4.0<1;1,0>:f     acc2.0<1;1,0>:f  {F@7}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r64.0<1;0>:f      r110.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r64.0<1;0>:f      r114.0<1>:f     
        mad (8|M0)               r4.0<1>:f     r24.0<1;0>:f      r64.0<1;0>:f      r118.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r20.0<1>:f    r20.0<1;0>:f      r64.0<1;0>:f      r122.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r19.0<1>:f    r19.0<1;0>:f      r64.0<1;0>:f      r30.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r18.0<1>:f    r18.0<1;0>:f      r64.0<1;0>:f      r26.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r17.0<1>:f    r17.0<1;0>:f      r64.0<1;0>:f      r22.0<1>:f       {Compacted,F@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r84.0<1;0>:f      r15.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   r21.0<1;0>:f      r84.0<1;0>:f      r11.0<1>:f       {Compacted,F@7}
        add (8|M0)               acc1.0<1>:f   r58.0<1;1,0>:f    acc1.0<1;1,0>:f 
        add (8|M0)               acc3.0<1>:f   r9.0<1;1,0>:f     acc3.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r85.0<1;0>:f      r14.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r85.0<1;0>:f      r10.0<1>:f      
        add (8|M0)               r10.0<1>:d    r3.0<1;1,0>:d     4992:w               {F@1}
        add (8|M0)               r24.0<1>:f    acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        add (8|M0)               r25.0<1>:f    acc3.0<1;1,0>:f   acc2.0<1;1,0>:f 
        add (8|M0)               r11.0<1>:d    r3.0<1;1,0>:d     6016:w              
        add (8|M0)               r9.0<1>:d     r3.0<1;1,0>:d     3968:w              
        add (8|M0)               r12.0<1>:d    r3.0<1;1,0>:d     7040:w              
        add (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     8064:w              
        send.slm (8|M0)          r38      r10     null:0  0x0            0x02403500           {A@5,$15} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r46      r11     null:0  0x0            0x02403500           {A@4,$0} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r30      r9      null:0  0x0            0x02403500           {A@3,$1} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r50      r12     null:0  0x0            0x02403500           {A@2,$2} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r26      r3      null:0  0x0            0x02403500           {A@1,$3} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r34.0<1>:f    r23.0<1;1,0>:f    r17.0<1;1,0>:f   {Compacted}
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                              {$3.src}
        mul (8|M0)               r22.0<1>:f    r65.0<1;1,0>:f    r41.0<1;1,0>:f   {Compacted,$15.dst}
        add (8|M0)               r3.0<1>:f     r7.0<1;1,0>:f     r8.0<1;1,0>:f    {Compacted,I@1}
        mul (8|M0)               r21.0<1>:f    r65.0<1;1,0>:f    r49.0<1;1,0>:f   {Compacted,$0.dst}
        mul (8|M0)               acc3.0<1>:f   r65.0<1;1,0>:f    r33.0<1;1,0>:f   {Compacted,$1.dst}
        mul (8|M0)               acc0.0<1>:f   r65.0<1;1,0>:f    r53.0<1;1,0>:f   {Compacted,$2.dst}
        mul (8|M0)               acc1.0<1>:f   r65.0<1;1,0>:f    r29.0<1;1,0>:f   {Compacted,$3.dst}
        cmp (8|M0)    (eq)f0.0   null<1>:w     r93.0<1;1,0>:w    0:w              
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r63.0<1;0>:f      r32.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   r22.0<1;0>:f      r63.0<1;0>:f      r40.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r8.0<1>:f     r21.0<1;0>:f      r63.0<1;0>:f      r48.0<1>:f       {Compacted,F@6}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r63.0<1;0>:f      r52.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r63.0<1;0>:f      r28.0<1>:f      
(W)     mov (4|M0)               r17.0<1>:ud   r3.4<1;1,0>:ud                  
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r84.0<1;0>:f      r31.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r84.0<1;0>:f      r39.0<1>:f      
        mad (8|M0)               r8.0<1>:f     r8.0<1;0>:f       r84.0<1;0>:f      r47.0<1>:f       {Compacted,F@5}
        mad (8|M0)               r7.0<1>:f     acc0.0<1;0>:f     r84.0<1;0>:f      r51.0<1>:f      
        mad (8|M0)               r13.0<1>:f    acc1.0<1;0>:f     r84.0<1;0>:f      r27.0<1>:f      
(W)     add (4|M0)               r3.0<1>:f     r3.0<1;1,0>:f     r17.0<1;1,0>:f   {I@1}
        add (8|M0)               r4.0<1>:f     r67.0<1;1,0>:f    r4.0<1;1,0>:f    {Compacted}
        add (8|M0)               r37.0<1>:f    r66.0<1;1,0>:f    r20.0<1;1,0>:f   {Compacted}
        add (8|M0)               r36.0<1>:f    r68.0<1;1,0>:f    r19.0<1;1,0>:f   {Compacted}
        add (8|M0)               r35.0<1>:f    r69.0<1;1,0>:f    r18.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r85.0<1;0>:f      r30.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r85.0<1;0>:f      r38.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   r8.0<1;0>:f       r85.0<1;0>:f      r46.0<1>:f       {Compacted,F@7}
        mad (8|M0)               acc1.0<1>:f   r7.0<1;0>:f       r85.0<1;0>:f      r50.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r7.0<1>:f     r13.0<1;0>:f      r85.0<1;0>:f      r26.0<1>:f       {Compacted,F@7}
(W)     add (1|M0)               r3.4<1>:f     r3.0<0;1,0>:f     r3.2<0;1,0>:f    {F@7}
(W)     add (1|M0)               r3.5<1>:f     r3.1<0;1,0>:f     r3.3<0;1,0>:f   
        add (8|M0)               r10.0<1>:f    r4.0<1;1,0>:f     acc3.0<1;1,0>:f  {F@7}
        add (8|M0)               r11.0<1>:f    r37.0<1;1,0>:f    acc2.0<1;1,0>:f  {F@7}
        add (8|M0)               r9.0<1>:f     r36.0<1;1,0>:f    acc0.0<1;1,0>:f  {F@7}
        add (8|M0)               r8.0<1>:f     r35.0<1;1,0>:f    acc1.0<1;1,0>:f  {F@7}
        add (8|M0)               r7.0<1>:f     r34.0<1;1,0>:f    r7.0<1;1,0>:f    {Compacted,F@7}
(W)     add (1|M0)               r94.5<1>:f    r3.4<0;1,0>:f     r3.5<0;1,0>:f    {F@6}
(~f0.0) goto (8|M0)                          L10736                  L10736                
L10680:
(W)     mul (1|M0)               r4.0<1>:f     r94.5<0;1,0>:f    0.0625:f               {Compacted,F@1}
(W)     shl (1|M0)               r94.5<1>:d    r6.4<0;1,0>:d     5:w               {F@1}
(W)     add (1|M0)               r3.0<1>:d     r94.5<0;1,0>:d    8192:w               {I@1}
(W)     send.slm (1|M0)          null     r3      r4:1    0x0            0x02008504           {A@1,$4} // wr:1+1, rd:0; store.slm.d32x1t.a32
L10736:
        join (8|M0)                          L12232                                
L10752:
(W)     mov (8|M0)               r4.0<1>:ud    0x0:ud                              {$4.src}
        mov (8|M0)               r4.0<1>:ud    r24.0<1;1,0>:ud                 
(W)     mov (4|M0)               r3.0<1>:ud    r4.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r3.0<1>:f     r4.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r3.4<1>:f     r3.0<0;1,0>:f     r3.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r3.5<1>:f     r3.1<0;1,0>:f     r3.3<0;1,0>:f   
(W)     add (1|M0)               r94.5<1>:f    r3.4<0;1,0>:f     r3.5<0;1,0>:f    {F@1}
(~f0.0) goto (8|M0)                          L10936                  L10936                
L10880:
(W)     mul (1|M0)               r4.0<1>:f     r94.5<0;1,0>:f    0.0625:f               {Compacted,F@1}
(W)     shl (1|M0)               r94.5<1>:d    r6.4<0;1,0>:d     5:w               {F@1}
(W)     add (1|M0)               r3.0<1>:d     r94.5<0;1,0>:d    8196:w               {I@1}
(W)     send.slm (1|M0)          null     r3      r4:1    0x0            0x02008504           {A@1,$5} // wr:1+1, rd:0; store.slm.d32x1t.a32
L10936:
        join (8|M0)                          L12232                                
L10952:
(W)     mov (8|M0)               r4.0<1>:ud    0x0:ud                              {$5.src}
        mov (8|M0)               r4.0<1>:ud    r25.0<1;1,0>:ud                 
(W)     mov (4|M0)               r3.0<1>:ud    r4.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r3.0<1>:f     r4.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r3.4<1>:f     r3.0<0;1,0>:f     r3.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r3.5<1>:f     r3.1<0;1,0>:f     r3.3<0;1,0>:f   
(W)     add (1|M0)               r94.5<1>:f    r3.4<0;1,0>:f     r3.5<0;1,0>:f    {F@1}
(~f0.0) goto (8|M0)                          L11136                  L11136                
L11080:
(W)     mul (1|M0)               r4.0<1>:f     r94.5<0;1,0>:f    0.0625:f               {Compacted,F@1}
(W)     shl (1|M0)               r94.5<1>:d    r6.4<0;1,0>:d     5:w               {F@1}
(W)     add (1|M0)               r3.0<1>:d     r94.5<0;1,0>:d    8200:w               {I@1}
(W)     send.slm (1|M0)          null     r3      r4:1    0x0            0x02008504           {A@1,$7} // wr:1+1, rd:0; store.slm.d32x1t.a32
L11136:
        join (8|M0)                          L12232                                
L11152:
(W)     mov (8|M0)               r4.0<1>:ud    0x0:ud                              {$7.src}
        mov (8|M0)               r4.0<1>:ud    r10.0<1;1,0>:ud                 
(W)     mov (4|M0)               r3.0<1>:ud    r4.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r3.0<1>:f     r4.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r3.4<1>:f     r3.0<0;1,0>:f     r3.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r3.5<1>:f     r3.1<0;1,0>:f     r3.3<0;1,0>:f   
(W)     add (1|M0)               r94.5<1>:f    r3.4<0;1,0>:f     r3.5<0;1,0>:f    {F@1}
(~f0.0) goto (8|M0)                          L11336                  L11336                
L11280:
(W)     mul (1|M0)               r4.0<1>:f     r94.5<0;1,0>:f    0.0625:f               {Compacted,F@1}
(W)     shl (1|M0)               r94.5<1>:d    r6.4<0;1,0>:d     5:w               {F@1}
(W)     add (1|M0)               r3.0<1>:d     r94.5<0;1,0>:d    8204:w               {I@1}
(W)     send.slm (1|M0)          null     r3      r4:1    0x0            0x02008504           {A@1,$8} // wr:1+1, rd:0; store.slm.d32x1t.a32
L11336:
        join (8|M0)                          L12232                                
L11352:
(W)     mov (8|M0)               r4.0<1>:ud    0x0:ud                              {$8.src}
        mov (8|M0)               r4.0<1>:ud    r11.0<1;1,0>:ud                 
(W)     mov (4|M0)               r3.0<1>:ud    r4.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r3.0<1>:f     r4.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r3.4<1>:f     r3.0<0;1,0>:f     r3.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r3.5<1>:f     r3.1<0;1,0>:f     r3.3<0;1,0>:f   
(W)     add (1|M0)               r94.5<1>:f    r3.4<0;1,0>:f     r3.5<0;1,0>:f    {F@1}
(~f0.0) goto (8|M0)                          L11536                  L11536                
L11480:
(W)     mul (1|M0)               r4.0<1>:f     r94.5<0;1,0>:f    0.0625:f               {Compacted,F@1}
(W)     shl (1|M0)               r94.5<1>:d    r6.4<0;1,0>:d     5:w               {F@1}
(W)     add (1|M0)               r3.0<1>:d     r94.5<0;1,0>:d    8208:w               {I@1}
(W)     send.slm (1|M0)          null     r3      r4:1    0x0            0x02008504           {A@1,$9} // wr:1+1, rd:0; store.slm.d32x1t.a32
L11536:
        join (8|M0)                          L12232                                
L11552:
(W)     mov (8|M0)               r4.0<1>:ud    0x0:ud                              {$9.src}
        mov (8|M0)               r4.0<1>:ud    r9.0<1;1,0>:ud                  
(W)     mov (4|M0)               r3.0<1>:ud    r4.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r3.0<1>:f     r4.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r3.4<1>:f     r3.0<0;1,0>:f     r3.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r3.5<1>:f     r3.1<0;1,0>:f     r3.3<0;1,0>:f   
(W)     add (1|M0)               r94.5<1>:f    r3.4<0;1,0>:f     r3.5<0;1,0>:f    {F@1}
(~f0.0) goto (8|M0)                          L11736                  L11736                
L11680:
(W)     mul (1|M0)               r4.0<1>:f     r94.5<0;1,0>:f    0.0625:f               {Compacted,F@1}
(W)     shl (1|M0)               r94.5<1>:d    r6.4<0;1,0>:d     5:w               {F@1}
(W)     add (1|M0)               r3.0<1>:d     r94.5<0;1,0>:d    8212:w               {I@1}
(W)     send.slm (1|M0)          null     r3      r4:1    0x0            0x02008504           {A@1,$10} // wr:1+1, rd:0; store.slm.d32x1t.a32
L11736:
        join (8|M0)                          L12232                                
L11752:
(W)     mov (8|M0)               r4.0<1>:ud    0x0:ud                              {$10.src}
        mov (8|M0)               r4.0<1>:ud    r8.0<1;1,0>:ud                  
(W)     mov (4|M0)               r3.0<1>:ud    r4.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r3.0<1>:f     r4.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r3.4<1>:f     r3.0<0;1,0>:f     r3.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r3.5<1>:f     r3.1<0;1,0>:f     r3.3<0;1,0>:f   
(W)     add (1|M0)               r94.5<1>:f    r3.4<0;1,0>:f     r3.5<0;1,0>:f    {F@1}
(~f0.0) goto (8|M0)                          L11936                  L11936                
L11880:
(W)     mul (1|M0)               r4.0<1>:f     r94.5<0;1,0>:f    0.0625:f               {Compacted,F@1}
(W)     shl (1|M0)               r94.5<1>:d    r6.4<0;1,0>:d     5:w               {F@1}
(W)     add (1|M0)               r3.0<1>:d     r94.5<0;1,0>:d    8216:w               {I@1}
(W)     send.slm (1|M0)          null     r3      r4:1    0x0            0x02008504           {A@1,$14} // wr:1+1, rd:0; store.slm.d32x1t.a32
L11936:
        join (8|M0)                          L12232                                
L11952:
(W)     mov (8|M0)               r4.0<1>:ud    0x0:ud                              {$14.src}
        mov (8|M0)               r4.0<1>:ud    r7.0<1;1,0>:ud                  
(W)     mov (4|M0)               r3.0<1>:ud    r4.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r3.0<1>:f     r4.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r3.4<1>:f     r3.0<0;1,0>:f     r3.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r3.5<1>:f     r3.1<0;1,0>:f     r3.3<0;1,0>:f   
(W)     add (1|M0)               r94.5<1>:f    r3.4<0;1,0>:f     r3.5<0;1,0>:f    {F@1}
(~f0.0) goto (8|M0)                          L12136                  L12136                
L12080:
(W)     mul (1|M0)               r4.0<1>:f     r94.5<0;1,0>:f    0.0625:f               {Compacted,F@1}
(W)     shl (1|M0)               r94.5<1>:d    r6.4<0;1,0>:d     5:w               {F@1}
(W)     add (1|M0)               r3.0<1>:d     r94.5<0;1,0>:d    8220:w               {I@1}
(W)     send.slm (1|M0)          null     r3      r4:1    0x0            0x02008504           {A@1,$13} // wr:1+1, rd:0; store.slm.d32x1t.a32
L12136:
        join (8|M0)                          L12232                                
L12152:
(W)     add (1|M0)               r94.5<1>:d    r6.4<0;1,0>:d     16:w              
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r94.5<0;1,0>:ud   r6.5<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L12232                  L12232                
L12200:
(W)     mov (1|M0)               r6.4<1>:d     r94.5<0;1,0>:d                  
(W)     jmpi                                 L2408                                
L12232:
        join (8|M0)                          L14592                                
L12248:
        sync.allrd                           ($4,$5,$7,$8,$9,$10,$11,$12,$13,$14)                
(W)     send.slm (1|M0)          r3       r2      null:0  0x0            0x0210001F           {$15} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (8|M0)               null<1>:ud    r3.0<1;1,0>:ud                   {$15.dst}
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,I@1}
(W)     mov (2|M0)               r3.10<1>:ub   r2.11<0;1,0>:ub                  {F@1}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@1,$0} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     cmp (8|M0)    (lt)f0.0   null<1>:uw    r94.16<0;1,0>:ub  0x8:uw             
(~f0.0) goto (8|M0)                          L13472                  L13472                
L12384:
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r93.7<0;1,0>:ud   r71.0<1;1,0>:ud 
(f0.0)  goto (8|M0)                          L12440                  L12440                
L12416:
        mov (8|M0)               r8.0<1>:f     -inf:f                               {Compacted,$6.src}
        goto (8|M0)                          L12440                  L12648                
L12440:
        join (8|M0)                          L12648                                
L12456:
        mov (8|M0)               r7.0<1>:d     r71.0<1;1,0>:d                   {$6.src}
        mov (8|M0)               r8.0<1>:f     -inf:f                               {Compacted}
L12480:
        shl (8|M0)               r4.0<1>:d     r7.0<1;1,0>:d     5:w               {Compacted,I@1}
(W)     shl (1|M0)               r93.7<1>:d    r93.4<0;1,0>:d    2:w              
        or (8|M0)                acc0.0<1>:d   r4.0<1;1,0>:d     r93.7<0;1,0>:d   {I@1}
        add (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   8192:w              
        sync.nop                             null                             {Compacted,$0.src}
        send.slm (8|M0)          r3       r4      null:0  0x0            0x02100500           {A@1,$1} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$1.dst}
        sel (8|M0)    (ge)f0.0   r8.0<1>:f     r8.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r3.0<1>:d     r7.0<1;1,0>:d     8:w               {Compacted,F@1}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r3.0<1;1,0>:ud    r6.5<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L12648                  L12648                
L12616:
        mov (8|M0)               r7.0<1>:d     r3.0<1;1,0>:d                   
(W)     jmpi                                 L12480                                
L12648:
        join (8|M0)                          L13472                                
L12664:
(W)     shl (1|M0)               r93.28<2>:b   r2.8<0;1,0>:b     2:w              
(W)     mov (8|M0)               r4.0<1>:f     -inf:f                               {Compacted,$6.src}
        mov (8|M0)               r4.0<1>:f     r8.0<1;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r9.1<1>:d     r93.28<0;1,0>:ub                 {I@1}
        sync.nop                             null                             {Compacted,$0.src}
(W)     mov (4|M0)               r3.0<1>:ud    r4.4<1;1,0>:ud                   {F@1}
(W)     or (1|M0)                r11.0<1>:d    r9.1<0;1,0>:d     10240:w               {I@2}
(W)     sel (4|M0)    (ge)f0.0   r4.0<1>:f     r4.0<1;1,0>:f     r3.0<1;1,0>:f    {I@2}
        sync.nop                             null                             {Compacted,I@1}
(W)     send.slm (1|M0)          r10      r11     null:0  0x0            0x02108500           {$2} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (2|M0)               r3.0<1>:ud    r4.2<1;1,0>:ud                   {F@1}
(W)     sel (2|M0)    (ge)f0.0   r3.0<1>:f     r4.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     sel (1|M0)    (ge)f0.0   r93.7<1>:f    r3.0<0;1,0>:f     r3.1<0;1,0>:f    {F@1}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     sel (1|M0)    (ge)f0.0   r9.0<1>:f     r10.0<0;1,0>:f    r93.7<0;1,0>:f   {F@1}
(f0.0)  goto (8|M0)                          L12904                  L12904                
L12880:
        mov (8|M0)               r8.0<1>:f     0.0:f                               {Compacted}
        goto (8|M0)                          L12904                  L13152                
L12904:
        join (8|M0)                          L13152                                
L12920:
        mov (8|M0)               r7.0<1>:d     r71.0<1;1,0>:d                  
        mov (8|M0)               r8.0<1>:f     0.0:f                               {Compacted}
L12944:
        shl (8|M0)               r3.0<1>:d     r7.0<1;1,0>:d     5:w               {Compacted,I@1}
(W)     shl (1|M0)               r93.7<1>:d    r93.4<0;1,0>:d    2:w               {F@3}
        or (8|M0)                acc0.0<1>:d   r3.0<1;1,0>:d     r93.7<0;1,0>:d   {I@1}
        add (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   8192:w              
        send.slm (8|M0)          r4       r3      null:0  0x0            0x02100500           {A@1,$3} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               acc0.0<1>:f   r4.0<1;1,0>:f     -r9.0<0;1,0>:f   {Compacted,$3.dst}
        mul (8|M0)               r4.0<1>:f     acc0.0<1;1,0>:f   1.442695e+00:f              
        math.exp (8|M0)          r4.0<1>:f     r4.0<1;1,0>:f                    {@1,$15}
        send.slm (8|M0)          null     r3      r4:1    0x0            0x02000504           {$15} // wr:1+1, rd:0; store.slm.d32.a32
        add (8|M0)               r3.0<1>:d     r7.0<1;1,0>:d     8:w               {Compacted,$15.src}
        add (8|M0)               r8.0<1>:f     r8.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r3.0<1;1,0>:ud    r6.5<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L13152                  L13152                
L13120:
        mov (8|M0)               r7.0<1>:d     r3.0<1;1,0>:d                   
(W)     jmpi                                 L12944                                
L13152:
        join (8|M0)                          L13472                                
L13168:
(W)     mov (8|M0)               r4.0<1>:ud    0x0:ud                              {F@1}
        mov (8|M0)               r4.0<1>:ud    r8.0<1;1,0>:ud                  
        cmp (8|M0)    (eq)f0.1   null<1>:w     r93.0<1;1,0>:w    0:w              
(W)     mov (4|M0)               r3.0<1>:ud    r4.4<1;1,0>:ud                   {I@2}
(W)     add (4|M0)               r3.0<1>:f     r4.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r3.4<1>:f     r3.0<0;1,0>:f     r3.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r3.5<1>:f     r3.1<0;1,0>:f     r3.3<0;1,0>:f   
(W)     add (1|M0)               r3.1<1>:f     r3.4<0;1,0>:f     r3.5<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L13472                  L13472                
L13312:
(W)     add (1|M0)               r93.7<1>:f    r10.0<0;1,0>:f    -r9.0<0;1,0>:f   {Compacted}
(W)     or (1|M0)                r3.0<1>:d     r9.1<0;1,0>:d     10304:w              
(W)     mul (1|M0)               r93.7<1>:f    r93.7<0;1,0>:f    1.442695e+00:f               {F@1}
(W)     or (1|M0)                r4.0<1>:d     r9.1<0;1,0>:d     10272:w              
        sync.nop                             null                             {Compacted,F@1}
(W)     math.exp (1|M0)          r7.0<1>:f     r93.7<0;1,0>:f                   {$1}
(W)     send.slm (1|M0)          null     r3      r7:1    0x0            0x02008504           {A@2,$1} // wr:1+1, rd:0; store.slm.d32x1t.a32
        sync.nop                             null                             {Compacted,$1.src}
(W)     send.slm (1|M0)          r3       r4      null:0  0x0            0x02108500           {A@1,$2} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mad (1|M0)               r3.0<1>:f     r3.1<0;0>:f       r7.0<0;0>:f       r3.0<0>:f        {Compacted,$2.dst}
(W)     send.slm (1|M0)          null     r4      r3:1    0x0            0x02008504           {A@1,$3} // wr:1+1, rd:0; store.slm.d32x1t.a32
(W)     send.slm (1|M0)          null     r11     r9:1    0x0            0x02008504           {$15} // wr:1+1, rd:0; store.slm.d32x1t.a32
L13472:
        join (8|M0)                          L14592                                
L13488:
        sync.allrd                           ($0,$3)                
(W)     send.slm (1|M0)          r3       r2      null:0  0x0            0x0210001F           {$6} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (8|M0)               null<1>:ud    r3.0<1;1,0>:ud                   {$6.dst}
(W)     mov (1|M0)               r3.2<1>:ud    0x0:ud                             
(W)     mov (2|M0)               r3.10<1>:ub   r2.11<0;1,0>:ub                 
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@1,$11} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     mov (1|M0)               r3.0<1>:ud    0x2840:uw                              {$11.src}
(W)     mov (1|M0)               r93.7<1>:d    0:w                              
        sync.nop                             null                             {Compacted,$6.src}
(W)     send.slm (1|M0)          r4       r3      null:0  0x0            0x0210C500           {A@2,$4} // wr:1+0, rd:1; load.slm.d32x8t.a32
        mul (8|M0)               r72.0<1>:f    r72.0<1;1,0>:f    r4.0<0;1,0>:f    {Compacted,$4.dst}
        mul (8|M0)               r73.0<1>:f    r73.0<1;1,0>:f    r4.0<0;1,0>:f    {Compacted}
        mul (8|M0)               r74.0<1>:f    r74.0<1;1,0>:f    r4.1<0;1,0>:f    {Compacted}
        mul (8|M0)               r75.0<1>:f    r75.0<1;1,0>:f    r4.1<0;1,0>:f    {Compacted}
        mul (8|M0)               r78.0<1>:f    r78.0<1;1,0>:f    r4.2<0;1,0>:f    {Compacted}
        mul (8|M0)               r79.0<1>:f    r79.0<1;1,0>:f    r4.2<0;1,0>:f    {Compacted}
        mul (8|M0)               r80.0<1>:f    r80.0<1;1,0>:f    r4.3<0;1,0>:f    {Compacted}
        mul (8|M0)               r81.0<1>:f    r81.0<1;1,0>:f    r4.3<0;1,0>:f    {Compacted}
        mul (8|M0)               r82.0<1>:f    r82.0<1;1,0>:f    r4.4<0;1,0>:f    {Compacted}
        mul (8|M0)               r83.0<1>:f    r83.0<1;1,0>:f    r4.4<0;1,0>:f    {Compacted}
        mul (8|M0)               r86.0<1>:f    r86.0<1;1,0>:f    r4.5<0;1,0>:f    {Compacted}
        mul (8|M0)               r87.0<1>:f    r87.0<1;1,0>:f    r4.5<0;1,0>:f    {Compacted}
        mul (8|M0)               r88.0<1>:f    r88.0<1;1,0>:f    r4.6<0;1,0>:f    {Compacted}
        mul (8|M0)               r89.0<1>:f    r89.0<1;1,0>:f    r4.6<0;1,0>:f    {Compacted}
        mul (8|M0)               r90.0<1>:f    r90.0<1;1,0>:f    r4.7<0;1,0>:f    {Compacted}
        mul (8|M0)               r91.0<1>:f    r91.0<1;1,0>:f    r4.7<0;1,0>:f    {Compacted}
// Values, eight keys a message. Lanes of a gather are keys: a d64 holds this subgroup's eight code bytes of one key.
// A = the eight keys being added (codes r56-r57, scale bytes r58, coefficients r60-r67), B = the eight under way
// (r36-r37, r38, r28-r35). r39, r40 = code and scale addresses of B's next keys, r41.0 = eight strides,
// r43.4 = keys left to add, r43.5 = SLM address of the next coefficients, r43.6 = keys left to ask for.
L13784:
(W)     mul (1|M0)               r43.0<1>:d    r93.5<0;1,0>:d    r6.14<0;1,0>:uw  {A@1}
(W)     mul (1|M0)               r43.1<1>:d    r93.6<0;1,0>:d    144:w
(W)     add3 (1|M0)              r43.2<1>:d    r5.4<0;0>:d       r43.0<0;0>:d      r43.1<0>:d       {I@1}
(W)     add (1|M0)               r43.2<1>:d    r43.2<0;1,0>:d    r92.0<0;1,0>:d   {I@1}
(W)     shr (1|M0)               r43.3<1>:ud   r92.0<0;1,0>:ud   3:w
(W)     add3 (1|M0)              r43.3<1>:d    r43.3<0;0>:d      -r92.0<0;0>:d     128:w             {I@1}
        mul (8|M0)               r39.0<1>:d    r93.0<1;1,0>:uw   r6.14<0;1,0>:uw
        add (8|M0)               r39.0<1>:d    r39.0<1;1,0>:d    r43.2<0;1,0>:d   {I@1}
        add (8|M0)               r40.0<1>:d    r39.0<1;1,0>:d    r43.3<0;1,0>:d   {I@1}
(W)     shl (1|M0)               r41.0<1>:d    r6.7<0;1,0>:d     3:w
(W)     mov (1|M0)               r43.4<1>:d    r6.5<0;1,0>:d
(W)     mov (1|M0)               r43.6<1>:d    r6.5<0;1,0>:d
(W)     mov (1|M0)               r43.5<1>:d    8192:w
(W)     mov (1|M0)               a0.0<1>:ud    r6.3<0;1,0>:d                    {A@1}
// The first eight keys, into B.
        cmp (8|M0)    (lt)f1.0   null<1>:w     r93.0<1;1,0>:w    r43.12<0;1,0>:w  {A@1}
(f1.0)  send.ugm (8|M0)          r36      r39     null:0  a0.0        0x22200700           {ExBSO,A@1,$1} // wr:1+0, rd:2; load.ugm.d64.a32.bss[a0.0]
(f1.0)  send.ugm (8|M0)          r38      r40     null:0  a0.0        0x22100900           {ExBSO,$2} // wr:1+0, rd:1; load.ugm.d8u32.a32.bss[a0.0]
(W)     mov (1|M0)               r46.0<1>:d    r43.5<0;1,0>:d
(W)     send.slm (1|M0)          r28      r46     null:0  0x0            0x0280F500           {A@1,$3} // wr:1+0, rd:8; load.slm.d32x64t.a32
        add (8|M0)               r39.0<1>:d    r39.0<1;1,0>:d    r41.0<0;1,0>:d   {$1.src}
        add (8|M0)               r40.0<1>:d    r40.0<1;1,0>:d    r41.0<0;1,0>:d   {$2.src}
(W)     add (1|M0)               r43.5<1>:d    r43.5<0;1,0>:d    256:w
(W)     add (1|M0)               r43.6<1>:d    r43.6<0;1,0>:d    -8:w
// Eight keys: B becomes A, and the next eight are asked for before A is added.
L13786:
(W)     mov (16|M0)              r60.0<1>:ud   r28.0<1;1,0>:ud                  {$3.dst}
(W)     mov (16|M0)              r62.0<1>:ud   r30.0<1;1,0>:ud
(W)     mov (16|M0)              r64.0<1>:ud   r32.0<1;1,0>:ud
(W)     mov (16|M0)              r66.0<1>:ud   r34.0<1;1,0>:ud
(W)     mov (16|M0)              r56.0<1>:ud   r36.0<1;1,0>:ud                  {$1.dst}
(W)     mov (8|M0)               r58.0<1>:ud   r38.0<1;1,0>:ud                  {$2.dst}
(W)     cmp (1|M0)    (gt)f1.1   null<1>:d     r43.6<0;1,0>:d    0:w              {A@1}
(W&~f1.1) jmpi                               L13788
        cmp (8|M0)    (lt)f1.0   null<1>:w     r93.0<1;1,0>:w    r43.12<0;1,0>:w
(f1.0)  send.ugm (8|M0)          r36      r39     null:0  a0.0        0x22200700           {ExBSO,A@1,$1} // wr:1+0, rd:2; load.ugm.d64.a32.bss[a0.0]
(f1.0)  send.ugm (8|M0)          r38      r40     null:0  a0.0        0x22100900           {ExBSO,$2} // wr:1+0, rd:1; load.ugm.d8u32.a32.bss[a0.0]
(W)     mov (1|M0)               r46.0<1>:d    r43.5<0;1,0>:d
(W)     send.slm (1|M0)          r28      r46     null:0  0x0            0x0280F500           {A@1,$3} // wr:1+0, rd:8; load.slm.d32x64t.a32
        add (8|M0)               r39.0<1>:d    r39.0<1;1,0>:d    r41.0<0;1,0>:d   {$1.src}
        add (8|M0)               r40.0<1>:d    r40.0<1;1,0>:d    r41.0<0;1,0>:d   {$2.src}
(W)     add (1|M0)               r43.5<1>:d    r43.5<0;1,0>:d    256:w
(W)     add (1|M0)               r43.6<1>:d    r43.6<0;1,0>:d    -8:w
// The eight E4M3 scales of A, one a lane.
L13788:
        mov (8|M0)               r47.0<1>:ud   r58.0<4;1,0>:ub                  {A@1}
        cmp (8|M0)    (gt)f0.0   null<1>:uw    r58.0<4;1,0>:ub   0x7:uw
        mov (8|M0)               r44.0<1>:f    r58.0<4;1,0>:ub
        shl (8|M0)               r48.0<1>:d    r47.0<1;1,0>:d    20:w             {I@2}
        cmp (8|M0)    (eq)f0.1   null<1>:w     r58.0<4;1,0>:b    127:w
        add (8|M0)               r48.0<1>:d    r48.0<1;1,0>:d    1006632960:d     {I@2}
        mul (8|M0)               r44.0<1>:f    r44.0<1;1,0>:f    1.953125e-03:f   {F@1}
(f0.0)  mov (8|M0)               r44.0<1>:f    r48.0<1;1,0>:f                   {A@1}
(f0.1)  mov (8|M0)               r44.0<1>:f    qnan(0x3FFFFF):f                 {F@1}
// Key 0 of A.
        mov (8|M0)               r8.0<1>:ud    r56.0<1;1,0>:ub
        shl (8|M0)               r14.0<1>:d    r8.0<1;1,0>:d     22:w             {I@1}
        shl (8|M0)               r9.0<1>:d     r8.0<1;1,0>:d     28:w             {I@2}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    4:w              {I@3}
        shl (8|M0)               r15.0<1>:d    r8.0<1;1,0>:d     22:w             {I@1}
        shl (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     28:w             {I@2}
        bfn.0xE0 (8|M0)          r9.0<1>:ud    r14.0<1;0>:ud     r9.0<1;0>:ud      r6.0<0>:ud       {I@4} // (s0|s1)&s2
        bfn.0xE0 (8|M0)          r7.0<1>:ud    r15.0<1;0>:ud     r8.0<1;0>:ud      r6.0<0>:ud       {I@2} // (s0|s1)&s2
        mul (8|M0)               acc0.0<1>:f   r9.0<1;1,0>:f     8.507059e+37:f   {I@2}
        mul (8|M0)               acc1.0<1>:f   r7.0<1;1,0>:f     8.507059e+37:f   {I@1}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r44.0<0;1,0>:f   {F@2}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r44.0<0;1,0>:f   {F@2}
        mad (8|M0)               r72.0<1>:f    r72.0<1;0>:f      acc0.0<1;0>:f     r60.0<0>:f
        mad (8|M0)               r74.0<1>:f    r74.0<1;0>:f      acc0.0<1;0>:f     r60.1<0>:f
        mad (8|M0)               r78.0<1>:f    r78.0<1;0>:f      acc0.0<1;0>:f     r60.2<0>:f
        mad (8|M0)               r80.0<1>:f    r80.0<1;0>:f      acc0.0<1;0>:f     r60.3<0>:f
        mad (8|M0)               r82.0<1>:f    r82.0<1;0>:f      acc0.0<1;0>:f     r60.4<0>:f
        mad (8|M0)               r86.0<1>:f    r86.0<1;0>:f      acc0.0<1;0>:f     r60.5<0>:f
        mad (8|M0)               r88.0<1>:f    r88.0<1;0>:f      acc0.0<1;0>:f     r60.6<0>:f
        mad (8|M0)               r90.0<1>:f    r90.0<1;0>:f      acc0.0<1;0>:f     r60.7<0>:f
        mad (8|M0)               r73.0<1>:f    r73.0<1;0>:f      acc1.0<1;0>:f     r60.0<0>:f
        mad (8|M0)               r75.0<1>:f    r75.0<1;0>:f      acc1.0<1;0>:f     r60.1<0>:f
        mad (8|M0)               r79.0<1>:f    r79.0<1;0>:f      acc1.0<1;0>:f     r60.2<0>:f
        mad (8|M0)               r81.0<1>:f    r81.0<1;0>:f      acc1.0<1;0>:f     r60.3<0>:f
        mad (8|M0)               r83.0<1>:f    r83.0<1;0>:f      acc1.0<1;0>:f     r60.4<0>:f
        mad (8|M0)               r87.0<1>:f    r87.0<1;0>:f      acc1.0<1;0>:f     r60.5<0>:f
        mad (8|M0)               r89.0<1>:f    r89.0<1;0>:f      acc1.0<1;0>:f     r60.6<0>:f
        mad (8|M0)               r91.0<1>:f    r91.0<1;0>:f      acc1.0<1;0>:f     r60.7<0>:f
(W)     cmp (1|M0)    (le)f1.1   null<1>:d     r43.4<0;1,0>:d    1:w
(W&f1.1) jmpi                                L14448
// Key 1.
        mov (8|M0)               r8.0<1>:ud    r56.8<1;1,0>:ub
        shl (8|M0)               r14.0<1>:d    r8.0<1;1,0>:d     22:w             {I@1}
        shl (8|M0)               r9.0<1>:d     r8.0<1;1,0>:d     28:w             {I@2}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    4:w              {I@3}
        shl (8|M0)               r15.0<1>:d    r8.0<1;1,0>:d     22:w             {I@1}
        shl (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     28:w             {I@2}
        bfn.0xE0 (8|M0)          r9.0<1>:ud    r14.0<1;0>:ud     r9.0<1;0>:ud      r6.0<0>:ud       {I@4} // (s0|s1)&s2
        bfn.0xE0 (8|M0)          r7.0<1>:ud    r15.0<1;0>:ud     r8.0<1;0>:ud      r6.0<0>:ud       {I@2} // (s0|s1)&s2
        mul (8|M0)               acc0.0<1>:f   r9.0<1;1,0>:f     8.507059e+37:f   {I@2}
        mul (8|M0)               acc1.0<1>:f   r7.0<1;1,0>:f     8.507059e+37:f   {I@1}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r44.1<0;1,0>:f   {F@2}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r44.1<0;1,0>:f   {F@2}
        mad (8|M0)               r72.0<1>:f    r72.0<1;0>:f      acc0.0<1;0>:f     r61.0<0>:f
        mad (8|M0)               r74.0<1>:f    r74.0<1;0>:f      acc0.0<1;0>:f     r61.1<0>:f
        mad (8|M0)               r78.0<1>:f    r78.0<1;0>:f      acc0.0<1;0>:f     r61.2<0>:f
        mad (8|M0)               r80.0<1>:f    r80.0<1;0>:f      acc0.0<1;0>:f     r61.3<0>:f
        mad (8|M0)               r82.0<1>:f    r82.0<1;0>:f      acc0.0<1;0>:f     r61.4<0>:f
        mad (8|M0)               r86.0<1>:f    r86.0<1;0>:f      acc0.0<1;0>:f     r61.5<0>:f
        mad (8|M0)               r88.0<1>:f    r88.0<1;0>:f      acc0.0<1;0>:f     r61.6<0>:f
        mad (8|M0)               r90.0<1>:f    r90.0<1;0>:f      acc0.0<1;0>:f     r61.7<0>:f
        mad (8|M0)               r73.0<1>:f    r73.0<1;0>:f      acc1.0<1;0>:f     r61.0<0>:f
        mad (8|M0)               r75.0<1>:f    r75.0<1;0>:f      acc1.0<1;0>:f     r61.1<0>:f
        mad (8|M0)               r79.0<1>:f    r79.0<1;0>:f      acc1.0<1;0>:f     r61.2<0>:f
        mad (8|M0)               r81.0<1>:f    r81.0<1;0>:f      acc1.0<1;0>:f     r61.3<0>:f
        mad (8|M0)               r83.0<1>:f    r83.0<1;0>:f      acc1.0<1;0>:f     r61.4<0>:f
        mad (8|M0)               r87.0<1>:f    r87.0<1;0>:f      acc1.0<1;0>:f     r61.5<0>:f
        mad (8|M0)               r89.0<1>:f    r89.0<1;0>:f      acc1.0<1;0>:f     r61.6<0>:f
        mad (8|M0)               r91.0<1>:f    r91.0<1;0>:f      acc1.0<1;0>:f     r61.7<0>:f
(W)     cmp (1|M0)    (le)f1.1   null<1>:d     r43.4<0;1,0>:d    2:w
(W&f1.1) jmpi                                L14448
// Key 2.
        mov (8|M0)               r8.0<1>:ud    r56.16<1;1,0>:ub
        shl (8|M0)               r14.0<1>:d    r8.0<1;1,0>:d     22:w             {I@1}
        shl (8|M0)               r9.0<1>:d     r8.0<1;1,0>:d     28:w             {I@2}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    4:w              {I@3}
        shl (8|M0)               r15.0<1>:d    r8.0<1;1,0>:d     22:w             {I@1}
        shl (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     28:w             {I@2}
        bfn.0xE0 (8|M0)          r9.0<1>:ud    r14.0<1;0>:ud     r9.0<1;0>:ud      r6.0<0>:ud       {I@4} // (s0|s1)&s2
        bfn.0xE0 (8|M0)          r7.0<1>:ud    r15.0<1;0>:ud     r8.0<1;0>:ud      r6.0<0>:ud       {I@2} // (s0|s1)&s2
        mul (8|M0)               acc0.0<1>:f   r9.0<1;1,0>:f     8.507059e+37:f   {I@2}
        mul (8|M0)               acc1.0<1>:f   r7.0<1;1,0>:f     8.507059e+37:f   {I@1}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r44.2<0;1,0>:f   {F@2}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r44.2<0;1,0>:f   {F@2}
        mad (8|M0)               r72.0<1>:f    r72.0<1;0>:f      acc0.0<1;0>:f     r62.0<0>:f
        mad (8|M0)               r74.0<1>:f    r74.0<1;0>:f      acc0.0<1;0>:f     r62.1<0>:f
        mad (8|M0)               r78.0<1>:f    r78.0<1;0>:f      acc0.0<1;0>:f     r62.2<0>:f
        mad (8|M0)               r80.0<1>:f    r80.0<1;0>:f      acc0.0<1;0>:f     r62.3<0>:f
        mad (8|M0)               r82.0<1>:f    r82.0<1;0>:f      acc0.0<1;0>:f     r62.4<0>:f
        mad (8|M0)               r86.0<1>:f    r86.0<1;0>:f      acc0.0<1;0>:f     r62.5<0>:f
        mad (8|M0)               r88.0<1>:f    r88.0<1;0>:f      acc0.0<1;0>:f     r62.6<0>:f
        mad (8|M0)               r90.0<1>:f    r90.0<1;0>:f      acc0.0<1;0>:f     r62.7<0>:f
        mad (8|M0)               r73.0<1>:f    r73.0<1;0>:f      acc1.0<1;0>:f     r62.0<0>:f
        mad (8|M0)               r75.0<1>:f    r75.0<1;0>:f      acc1.0<1;0>:f     r62.1<0>:f
        mad (8|M0)               r79.0<1>:f    r79.0<1;0>:f      acc1.0<1;0>:f     r62.2<0>:f
        mad (8|M0)               r81.0<1>:f    r81.0<1;0>:f      acc1.0<1;0>:f     r62.3<0>:f
        mad (8|M0)               r83.0<1>:f    r83.0<1;0>:f      acc1.0<1;0>:f     r62.4<0>:f
        mad (8|M0)               r87.0<1>:f    r87.0<1;0>:f      acc1.0<1;0>:f     r62.5<0>:f
        mad (8|M0)               r89.0<1>:f    r89.0<1;0>:f      acc1.0<1;0>:f     r62.6<0>:f
        mad (8|M0)               r91.0<1>:f    r91.0<1;0>:f      acc1.0<1;0>:f     r62.7<0>:f
(W)     cmp (1|M0)    (le)f1.1   null<1>:d     r43.4<0;1,0>:d    3:w
(W&f1.1) jmpi                                L14448
// Key 3.
        mov (8|M0)               r8.0<1>:ud    r56.24<1;1,0>:ub
        shl (8|M0)               r14.0<1>:d    r8.0<1;1,0>:d     22:w             {I@1}
        shl (8|M0)               r9.0<1>:d     r8.0<1;1,0>:d     28:w             {I@2}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    4:w              {I@3}
        shl (8|M0)               r15.0<1>:d    r8.0<1;1,0>:d     22:w             {I@1}
        shl (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     28:w             {I@2}
        bfn.0xE0 (8|M0)          r9.0<1>:ud    r14.0<1;0>:ud     r9.0<1;0>:ud      r6.0<0>:ud       {I@4} // (s0|s1)&s2
        bfn.0xE0 (8|M0)          r7.0<1>:ud    r15.0<1;0>:ud     r8.0<1;0>:ud      r6.0<0>:ud       {I@2} // (s0|s1)&s2
        mul (8|M0)               acc0.0<1>:f   r9.0<1;1,0>:f     8.507059e+37:f   {I@2}
        mul (8|M0)               acc1.0<1>:f   r7.0<1;1,0>:f     8.507059e+37:f   {I@1}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r44.3<0;1,0>:f   {F@2}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r44.3<0;1,0>:f   {F@2}
        mad (8|M0)               r72.0<1>:f    r72.0<1;0>:f      acc0.0<1;0>:f     r63.0<0>:f
        mad (8|M0)               r74.0<1>:f    r74.0<1;0>:f      acc0.0<1;0>:f     r63.1<0>:f
        mad (8|M0)               r78.0<1>:f    r78.0<1;0>:f      acc0.0<1;0>:f     r63.2<0>:f
        mad (8|M0)               r80.0<1>:f    r80.0<1;0>:f      acc0.0<1;0>:f     r63.3<0>:f
        mad (8|M0)               r82.0<1>:f    r82.0<1;0>:f      acc0.0<1;0>:f     r63.4<0>:f
        mad (8|M0)               r86.0<1>:f    r86.0<1;0>:f      acc0.0<1;0>:f     r63.5<0>:f
        mad (8|M0)               r88.0<1>:f    r88.0<1;0>:f      acc0.0<1;0>:f     r63.6<0>:f
        mad (8|M0)               r90.0<1>:f    r90.0<1;0>:f      acc0.0<1;0>:f     r63.7<0>:f
        mad (8|M0)               r73.0<1>:f    r73.0<1;0>:f      acc1.0<1;0>:f     r63.0<0>:f
        mad (8|M0)               r75.0<1>:f    r75.0<1;0>:f      acc1.0<1;0>:f     r63.1<0>:f
        mad (8|M0)               r79.0<1>:f    r79.0<1;0>:f      acc1.0<1;0>:f     r63.2<0>:f
        mad (8|M0)               r81.0<1>:f    r81.0<1;0>:f      acc1.0<1;0>:f     r63.3<0>:f
        mad (8|M0)               r83.0<1>:f    r83.0<1;0>:f      acc1.0<1;0>:f     r63.4<0>:f
        mad (8|M0)               r87.0<1>:f    r87.0<1;0>:f      acc1.0<1;0>:f     r63.5<0>:f
        mad (8|M0)               r89.0<1>:f    r89.0<1;0>:f      acc1.0<1;0>:f     r63.6<0>:f
        mad (8|M0)               r91.0<1>:f    r91.0<1;0>:f      acc1.0<1;0>:f     r63.7<0>:f
(W)     cmp (1|M0)    (le)f1.1   null<1>:d     r43.4<0;1,0>:d    4:w
(W&f1.1) jmpi                                L14448
// Key 4.
        mov (8|M0)               r8.0<1>:ud    r57.0<1;1,0>:ub
        shl (8|M0)               r14.0<1>:d    r8.0<1;1,0>:d     22:w             {I@1}
        shl (8|M0)               r9.0<1>:d     r8.0<1;1,0>:d     28:w             {I@2}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    4:w              {I@3}
        shl (8|M0)               r15.0<1>:d    r8.0<1;1,0>:d     22:w             {I@1}
        shl (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     28:w             {I@2}
        bfn.0xE0 (8|M0)          r9.0<1>:ud    r14.0<1;0>:ud     r9.0<1;0>:ud      r6.0<0>:ud       {I@4} // (s0|s1)&s2
        bfn.0xE0 (8|M0)          r7.0<1>:ud    r15.0<1;0>:ud     r8.0<1;0>:ud      r6.0<0>:ud       {I@2} // (s0|s1)&s2
        mul (8|M0)               acc0.0<1>:f   r9.0<1;1,0>:f     8.507059e+37:f   {I@2}
        mul (8|M0)               acc1.0<1>:f   r7.0<1;1,0>:f     8.507059e+37:f   {I@1}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r44.4<0;1,0>:f   {F@2}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r44.4<0;1,0>:f   {F@2}
        mad (8|M0)               r72.0<1>:f    r72.0<1;0>:f      acc0.0<1;0>:f     r64.0<0>:f
        mad (8|M0)               r74.0<1>:f    r74.0<1;0>:f      acc0.0<1;0>:f     r64.1<0>:f
        mad (8|M0)               r78.0<1>:f    r78.0<1;0>:f      acc0.0<1;0>:f     r64.2<0>:f
        mad (8|M0)               r80.0<1>:f    r80.0<1;0>:f      acc0.0<1;0>:f     r64.3<0>:f
        mad (8|M0)               r82.0<1>:f    r82.0<1;0>:f      acc0.0<1;0>:f     r64.4<0>:f
        mad (8|M0)               r86.0<1>:f    r86.0<1;0>:f      acc0.0<1;0>:f     r64.5<0>:f
        mad (8|M0)               r88.0<1>:f    r88.0<1;0>:f      acc0.0<1;0>:f     r64.6<0>:f
        mad (8|M0)               r90.0<1>:f    r90.0<1;0>:f      acc0.0<1;0>:f     r64.7<0>:f
        mad (8|M0)               r73.0<1>:f    r73.0<1;0>:f      acc1.0<1;0>:f     r64.0<0>:f
        mad (8|M0)               r75.0<1>:f    r75.0<1;0>:f      acc1.0<1;0>:f     r64.1<0>:f
        mad (8|M0)               r79.0<1>:f    r79.0<1;0>:f      acc1.0<1;0>:f     r64.2<0>:f
        mad (8|M0)               r81.0<1>:f    r81.0<1;0>:f      acc1.0<1;0>:f     r64.3<0>:f
        mad (8|M0)               r83.0<1>:f    r83.0<1;0>:f      acc1.0<1;0>:f     r64.4<0>:f
        mad (8|M0)               r87.0<1>:f    r87.0<1;0>:f      acc1.0<1;0>:f     r64.5<0>:f
        mad (8|M0)               r89.0<1>:f    r89.0<1;0>:f      acc1.0<1;0>:f     r64.6<0>:f
        mad (8|M0)               r91.0<1>:f    r91.0<1;0>:f      acc1.0<1;0>:f     r64.7<0>:f
(W)     cmp (1|M0)    (le)f1.1   null<1>:d     r43.4<0;1,0>:d    5:w
(W&f1.1) jmpi                                L14448
// Key 5.
        mov (8|M0)               r8.0<1>:ud    r57.8<1;1,0>:ub
        shl (8|M0)               r14.0<1>:d    r8.0<1;1,0>:d     22:w             {I@1}
        shl (8|M0)               r9.0<1>:d     r8.0<1;1,0>:d     28:w             {I@2}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    4:w              {I@3}
        shl (8|M0)               r15.0<1>:d    r8.0<1;1,0>:d     22:w             {I@1}
        shl (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     28:w             {I@2}
        bfn.0xE0 (8|M0)          r9.0<1>:ud    r14.0<1;0>:ud     r9.0<1;0>:ud      r6.0<0>:ud       {I@4} // (s0|s1)&s2
        bfn.0xE0 (8|M0)          r7.0<1>:ud    r15.0<1;0>:ud     r8.0<1;0>:ud      r6.0<0>:ud       {I@2} // (s0|s1)&s2
        mul (8|M0)               acc0.0<1>:f   r9.0<1;1,0>:f     8.507059e+37:f   {I@2}
        mul (8|M0)               acc1.0<1>:f   r7.0<1;1,0>:f     8.507059e+37:f   {I@1}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r44.5<0;1,0>:f   {F@2}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r44.5<0;1,0>:f   {F@2}
        mad (8|M0)               r72.0<1>:f    r72.0<1;0>:f      acc0.0<1;0>:f     r65.0<0>:f
        mad (8|M0)               r74.0<1>:f    r74.0<1;0>:f      acc0.0<1;0>:f     r65.1<0>:f
        mad (8|M0)               r78.0<1>:f    r78.0<1;0>:f      acc0.0<1;0>:f     r65.2<0>:f
        mad (8|M0)               r80.0<1>:f    r80.0<1;0>:f      acc0.0<1;0>:f     r65.3<0>:f
        mad (8|M0)               r82.0<1>:f    r82.0<1;0>:f      acc0.0<1;0>:f     r65.4<0>:f
        mad (8|M0)               r86.0<1>:f    r86.0<1;0>:f      acc0.0<1;0>:f     r65.5<0>:f
        mad (8|M0)               r88.0<1>:f    r88.0<1;0>:f      acc0.0<1;0>:f     r65.6<0>:f
        mad (8|M0)               r90.0<1>:f    r90.0<1;0>:f      acc0.0<1;0>:f     r65.7<0>:f
        mad (8|M0)               r73.0<1>:f    r73.0<1;0>:f      acc1.0<1;0>:f     r65.0<0>:f
        mad (8|M0)               r75.0<1>:f    r75.0<1;0>:f      acc1.0<1;0>:f     r65.1<0>:f
        mad (8|M0)               r79.0<1>:f    r79.0<1;0>:f      acc1.0<1;0>:f     r65.2<0>:f
        mad (8|M0)               r81.0<1>:f    r81.0<1;0>:f      acc1.0<1;0>:f     r65.3<0>:f
        mad (8|M0)               r83.0<1>:f    r83.0<1;0>:f      acc1.0<1;0>:f     r65.4<0>:f
        mad (8|M0)               r87.0<1>:f    r87.0<1;0>:f      acc1.0<1;0>:f     r65.5<0>:f
        mad (8|M0)               r89.0<1>:f    r89.0<1;0>:f      acc1.0<1;0>:f     r65.6<0>:f
        mad (8|M0)               r91.0<1>:f    r91.0<1;0>:f      acc1.0<1;0>:f     r65.7<0>:f
(W)     cmp (1|M0)    (le)f1.1   null<1>:d     r43.4<0;1,0>:d    6:w
(W&f1.1) jmpi                                L14448
// Key 6.
        mov (8|M0)               r8.0<1>:ud    r57.16<1;1,0>:ub
        shl (8|M0)               r14.0<1>:d    r8.0<1;1,0>:d     22:w             {I@1}
        shl (8|M0)               r9.0<1>:d     r8.0<1;1,0>:d     28:w             {I@2}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    4:w              {I@3}
        shl (8|M0)               r15.0<1>:d    r8.0<1;1,0>:d     22:w             {I@1}
        shl (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     28:w             {I@2}
        bfn.0xE0 (8|M0)          r9.0<1>:ud    r14.0<1;0>:ud     r9.0<1;0>:ud      r6.0<0>:ud       {I@4} // (s0|s1)&s2
        bfn.0xE0 (8|M0)          r7.0<1>:ud    r15.0<1;0>:ud     r8.0<1;0>:ud      r6.0<0>:ud       {I@2} // (s0|s1)&s2
        mul (8|M0)               acc0.0<1>:f   r9.0<1;1,0>:f     8.507059e+37:f   {I@2}
        mul (8|M0)               acc1.0<1>:f   r7.0<1;1,0>:f     8.507059e+37:f   {I@1}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r44.6<0;1,0>:f   {F@2}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r44.6<0;1,0>:f   {F@2}
        mad (8|M0)               r72.0<1>:f    r72.0<1;0>:f      acc0.0<1;0>:f     r66.0<0>:f
        mad (8|M0)               r74.0<1>:f    r74.0<1;0>:f      acc0.0<1;0>:f     r66.1<0>:f
        mad (8|M0)               r78.0<1>:f    r78.0<1;0>:f      acc0.0<1;0>:f     r66.2<0>:f
        mad (8|M0)               r80.0<1>:f    r80.0<1;0>:f      acc0.0<1;0>:f     r66.3<0>:f
        mad (8|M0)               r82.0<1>:f    r82.0<1;0>:f      acc0.0<1;0>:f     r66.4<0>:f
        mad (8|M0)               r86.0<1>:f    r86.0<1;0>:f      acc0.0<1;0>:f     r66.5<0>:f
        mad (8|M0)               r88.0<1>:f    r88.0<1;0>:f      acc0.0<1;0>:f     r66.6<0>:f
        mad (8|M0)               r90.0<1>:f    r90.0<1;0>:f      acc0.0<1;0>:f     r66.7<0>:f
        mad (8|M0)               r73.0<1>:f    r73.0<1;0>:f      acc1.0<1;0>:f     r66.0<0>:f
        mad (8|M0)               r75.0<1>:f    r75.0<1;0>:f      acc1.0<1;0>:f     r66.1<0>:f
        mad (8|M0)               r79.0<1>:f    r79.0<1;0>:f      acc1.0<1;0>:f     r66.2<0>:f
        mad (8|M0)               r81.0<1>:f    r81.0<1;0>:f      acc1.0<1;0>:f     r66.3<0>:f
        mad (8|M0)               r83.0<1>:f    r83.0<1;0>:f      acc1.0<1;0>:f     r66.4<0>:f
        mad (8|M0)               r87.0<1>:f    r87.0<1;0>:f      acc1.0<1;0>:f     r66.5<0>:f
        mad (8|M0)               r89.0<1>:f    r89.0<1;0>:f      acc1.0<1;0>:f     r66.6<0>:f
        mad (8|M0)               r91.0<1>:f    r91.0<1;0>:f      acc1.0<1;0>:f     r66.7<0>:f
(W)     cmp (1|M0)    (le)f1.1   null<1>:d     r43.4<0;1,0>:d    7:w
(W&f1.1) jmpi                                L14448
// Key 7.
        mov (8|M0)               r8.0<1>:ud    r57.24<1;1,0>:ub
        shl (8|M0)               r14.0<1>:d    r8.0<1;1,0>:d     22:w             {I@1}
        shl (8|M0)               r9.0<1>:d     r8.0<1;1,0>:d     28:w             {I@2}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    4:w              {I@3}
        shl (8|M0)               r15.0<1>:d    r8.0<1;1,0>:d     22:w             {I@1}
        shl (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     28:w             {I@2}
        bfn.0xE0 (8|M0)          r9.0<1>:ud    r14.0<1;0>:ud     r9.0<1;0>:ud      r6.0<0>:ud       {I@4} // (s0|s1)&s2
        bfn.0xE0 (8|M0)          r7.0<1>:ud    r15.0<1;0>:ud     r8.0<1;0>:ud      r6.0<0>:ud       {I@2} // (s0|s1)&s2
        mul (8|M0)               acc0.0<1>:f   r9.0<1;1,0>:f     8.507059e+37:f   {I@2}
        mul (8|M0)               acc1.0<1>:f   r7.0<1;1,0>:f     8.507059e+37:f   {I@1}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r44.7<0;1,0>:f   {F@2}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r44.7<0;1,0>:f   {F@2}
        mad (8|M0)               r72.0<1>:f    r72.0<1;0>:f      acc0.0<1;0>:f     r67.0<0>:f
        mad (8|M0)               r74.0<1>:f    r74.0<1;0>:f      acc0.0<1;0>:f     r67.1<0>:f
        mad (8|M0)               r78.0<1>:f    r78.0<1;0>:f      acc0.0<1;0>:f     r67.2<0>:f
        mad (8|M0)               r80.0<1>:f    r80.0<1;0>:f      acc0.0<1;0>:f     r67.3<0>:f
        mad (8|M0)               r82.0<1>:f    r82.0<1;0>:f      acc0.0<1;0>:f     r67.4<0>:f
        mad (8|M0)               r86.0<1>:f    r86.0<1;0>:f      acc0.0<1;0>:f     r67.5<0>:f
        mad (8|M0)               r88.0<1>:f    r88.0<1;0>:f      acc0.0<1;0>:f     r67.6<0>:f
        mad (8|M0)               r90.0<1>:f    r90.0<1;0>:f      acc0.0<1;0>:f     r67.7<0>:f
        mad (8|M0)               r73.0<1>:f    r73.0<1;0>:f      acc1.0<1;0>:f     r67.0<0>:f
        mad (8|M0)               r75.0<1>:f    r75.0<1;0>:f      acc1.0<1;0>:f     r67.1<0>:f
        mad (8|M0)               r79.0<1>:f    r79.0<1;0>:f      acc1.0<1;0>:f     r67.2<0>:f
        mad (8|M0)               r81.0<1>:f    r81.0<1;0>:f      acc1.0<1;0>:f     r67.3<0>:f
        mad (8|M0)               r83.0<1>:f    r83.0<1;0>:f      acc1.0<1;0>:f     r67.4<0>:f
        mad (8|M0)               r87.0<1>:f    r87.0<1;0>:f      acc1.0<1;0>:f     r67.5<0>:f
        mad (8|M0)               r89.0<1>:f    r89.0<1;0>:f      acc1.0<1;0>:f     r67.6<0>:f
        mad (8|M0)               r91.0<1>:f    r91.0<1;0>:f      acc1.0<1;0>:f     r67.7<0>:f
(W)     add (1|M0)               r43.4<1>:d    r43.4<0;1,0>:d    -8:w
(W)     cmp (1|M0)    (gt)f1.1   null<1>:d     r43.4<0;1,0>:d    0:w              {I@1}
(W&f1.1) jmpi                                L13786
L14448:
        join (8|M0)                          L14592                                
L14464:
(W)     send.slm (1|M0)          r3       r2      null:0  0x0            0x0210001F           {$2} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (8|M0)               null<1>:ud    r3.0<1;1,0>:ud                   {$2.dst}
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,I@1}
(W)     mov (2|M0)               r3.10<1>:ub   r2.11<0;1,0>:ub                  {F@1}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@1,$12} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     add (1|M0)               r94.0<1>:d    r94.0<0;1,0>:d    1:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r94.0<0;1,0>:ud   r94.2<0;1,0>:ud  {I@1}
(f0.0)  goto.b (8|M0)                        L14592                  L2304                
L14592:
        join (8|M0)                          L16952                                
L14608:
(W)     shl (1|M0)               r6.2<1>:d     r93.6<0;1,0>:d    3:w              
        sync.allrd                           ($0,$3,$4,$5,$7,$8,$9,$10,$12,$13,$14)                
        shl (8|M0)               r3.0<1>:d     r1.0<1;1,0>:uw    3:w               {$11.src}
(W)     mul (1|M0)               acc0.0<1>:d   r6.2<0;1,0>:d     r5.14<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r6.0<1>:d     r6.2<0;1,0>:d     r5.7<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r6.1<0;1,0>:d                    {A@1}
(W)     add3 (1|M0)              r6.0<1>:d     r95.0<0;0>:d      r6.0<0;0>:d       r94.1<0>:d       {I@2}
        cmp (8|M0)    (eq)f1.1   null<1>:w     r1.0<1;1,0>:w     0:w              
(W)     mul (1|M0)               r6.3<1>:d     r6.0<0;1,0>:d     1032:w               {Compacted,I@2}
        mov (8|M0)               r7.0<1>:f     r72.0<1;1,0>:f                   {Compacted,$6.src}
        mov (8|M0)               r8.0<1>:f     r73.0<1;1,0>:f                   {Compacted}
        add (8|M0)               r4.0<1>:d     r6.3<0;1,0>:d     r3.0<1;1,0>:d    {Compacted,I@1}
        send.ugm (8|M0)          null     r4      r7:2    a0.0        0x22001504           {ExBSO,A@1,$1} // wr:1+2, rd:0; store.ugm.d32x2.a32.bss[a0.0]
(~f1.1) goto (8|M0)                          L14936                  L14936                
L14800:
(W)     mov (1|M0)               r6.0<1>:ud    0x2820:uw                             
(W)     mov (1|M0)               a0.0<1>:ud    r6.1<0;1,0>:d                    {A@1}
(W)     send.slm (1|M0)          r94      r6      null:0  0x0            0x02108500           {A@2,$2} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r6.0<1>:ud    0x2800:uw                              {$2.src}
        sync.nop                             null                             {Compacted,$1.src}
(W)     send.slm (1|M0)          r4       r6      null:0  0x0            0x02108500           {A@1,$3} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     add (1|M0)               r6.0<1>:ud    r6.3<0;1,0>:d     1024:w               {$3.src}
        sync.nop                             null                             {Compacted,$3.dst}
(W)     mov (1|M0)               r4.1<1>:f     r94.0<0;1,0>:f                   {Compacted,$2.dst}
(W)     send.ugm (1|M0)          null     r6      r4:1    a0.0        0x22009504           {ExBSO,A@1,$4} // wr:1+1, rd:0; store.ugm.d32x2t.a32.bss[a0.0]
L14936:
        join (8|M0)                          L16952                                
L14952:
(W)     add (1|M0)               r6.0<1>:d     r6.2<0;1,0>:d     1:w               {Compacted,$4.src}
(W)     mov (1|M0)               a0.0<1>:ud    r6.1<0;1,0>:d                    {A@1}
(W)     mul (1|M0)               acc0.0<1>:d   r6.0<0;1,0>:d     r5.14<0;1,0>:uw  {Compacted,I@2}
(W)     mach (1|M0)              r6.0<1>:d     r6.0<0;1,0>:d     r5.7<0;1,0>:d    {Compacted}
        cmp (8|M0)    (eq)f1.0   null<1>:w     r1.0<1;1,0>:w     1:w              
(W)     add3 (1|M0)              r6.0<1>:d     r95.0<0;0>:d      r6.0<0;0>:d       r94.1<0>:d       {I@2}
        mov (8|M0)               r7.0<1>:f     r74.0<1;1,0>:f                   {Compacted,$1.src}
(W)     mul (1|M0)               r6.3<1>:d     r6.0<0;1,0>:d     1032:w               {Compacted,I@1}
        mov (8|M0)               r8.0<1>:f     r75.0<1;1,0>:f                   {Compacted}
        add (8|M0)               r4.0<1>:d     r6.3<0;1,0>:d     r3.0<1;1,0>:d    {Compacted,I@1}
        send.ugm (8|M0)          null     r4      r7:2    a0.0        0x22001504           {ExBSO,A@1,$5} // wr:1+2, rd:0; store.ugm.d32x2.a32.bss[a0.0]
(~f1.0) goto (8|M0)                          L15224                  L15224                
L15088:
(W)     mov (1|M0)               r6.0<1>:ud    0x2824:uw                             
(W)     mov (1|M0)               a0.0<1>:ud    r6.1<0;1,0>:d                    {A@1}
(W)     send.slm (1|M0)          r94      r6      null:0  0x0            0x02108500           {A@2,$6} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r6.0<1>:ud    0x2804:uw                              {$6.src}
        sync.nop                             null                             {Compacted,$5.src}
(W)     send.slm (1|M0)          r4       r6      null:0  0x0            0x02108500           {A@1,$7} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     add (1|M0)               r6.0<1>:ud    r6.3<0;1,0>:d     1024:w               {$7.src}
        sync.nop                             null                             {Compacted,$7.dst}
(W)     mov (1|M0)               r4.1<1>:f     r94.0<0;1,0>:f                   {Compacted,$6.dst}
(W)     send.ugm (1|M0)          null     r6      r4:1    a0.0        0x22009504           {ExBSO,A@1,$8} // wr:1+1, rd:0; store.ugm.d32x2t.a32.bss[a0.0]
L15224:
        join (8|M0)                          L16952                                
L15240:
(W)     add (1|M0)               r6.0<1>:d     r6.2<0;1,0>:d     2:w               {Compacted,$8.src}
(W)     mov (1|M0)               a0.0<1>:ud    r6.1<0;1,0>:d                    {A@1}
(W)     mul (1|M0)               acc0.0<1>:d   r6.0<0;1,0>:d     r5.14<0;1,0>:uw  {Compacted,I@2}
(W)     mach (1|M0)              r6.0<1>:d     r6.0<0;1,0>:d     r5.7<0;1,0>:d    {Compacted}
        cmp (8|M0)    (eq)f0.1   null<1>:w     r1.0<1;1,0>:w     2:w              
(W)     add3 (1|M0)              r6.0<1>:d     r95.0<0;0>:d      r6.0<0;0>:d       r94.1<0>:d       {I@2}
        mov (8|M0)               r7.0<1>:f     r78.0<1;1,0>:f                   {Compacted,$5.src}
(W)     mul (1|M0)               r6.3<1>:d     r6.0<0;1,0>:d     1032:w               {Compacted,I@1}
        mov (8|M0)               r8.0<1>:f     r79.0<1;1,0>:f                   {Compacted}
        add (8|M0)               r4.0<1>:d     r6.3<0;1,0>:d     r3.0<1;1,0>:d    {Compacted,I@1}
        send.ugm (8|M0)          null     r4      r7:2    a0.0        0x22001504           {ExBSO,A@1,$9} // wr:1+2, rd:0; store.ugm.d32x2.a32.bss[a0.0]
(~f0.1) goto (8|M0)                          L15512                  L15512                
L15376:
(W)     mov (1|M0)               r6.0<1>:ud    0x2828:uw                             
(W)     mov (1|M0)               a0.0<1>:ud    r6.1<0;1,0>:d                    {A@1}
(W)     send.slm (1|M0)          r94      r6      null:0  0x0            0x02108500           {A@2,$10} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r6.0<1>:ud    0x2808:uw                              {$10.src}
        sync.nop                             null                             {Compacted,$9.src}
(W)     send.slm (1|M0)          r4       r6      null:0  0x0            0x02108500           {A@1,$11} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     add (1|M0)               r6.0<1>:ud    r6.3<0;1,0>:d     1024:w               {$11.src}
        sync.nop                             null                             {Compacted,$11.dst}
(W)     mov (1|M0)               r4.1<1>:f     r94.0<0;1,0>:f                   {Compacted,$10.dst}
(W)     send.ugm (1|M0)          null     r6      r4:1    a0.0        0x22009504           {ExBSO,A@1,$12} // wr:1+1, rd:0; store.ugm.d32x2t.a32.bss[a0.0]
L15512:
        join (8|M0)                          L16952                                
L15528:
(W)     add (1|M0)               r6.0<1>:d     r6.2<0;1,0>:d     3:w               {Compacted,$12.src}
(W)     mov (1|M0)               a0.0<1>:ud    r6.1<0;1,0>:d                    {A@1}
(W)     mul (1|M0)               acc0.0<1>:d   r6.0<0;1,0>:d     r5.14<0;1,0>:uw  {Compacted,I@2}
(W)     mach (1|M0)              r6.0<1>:d     r6.0<0;1,0>:d     r5.7<0;1,0>:d    {Compacted}
        cmp (8|M0)    (eq)f0.0   null<1>:w     r1.0<1;1,0>:w     3:w              
(W)     add3 (1|M0)              r6.0<1>:d     r95.0<0;0>:d      r6.0<0;0>:d       r94.1<0>:d       {I@2}
        mov (8|M0)               r7.0<1>:f     r80.0<1;1,0>:f                   {Compacted,$9.src}
(W)     mul (1|M0)               r6.3<1>:d     r6.0<0;1,0>:d     1032:w               {Compacted,I@1}
        mov (8|M0)               r8.0<1>:f     r81.0<1;1,0>:f                   {Compacted}
        add (8|M0)               r4.0<1>:d     r6.3<0;1,0>:d     r3.0<1;1,0>:d    {Compacted,I@1}
        send.ugm (8|M0)          null     r4      r7:2    a0.0        0x22001504           {ExBSO,A@1,$13} // wr:1+2, rd:0; store.ugm.d32x2.a32.bss[a0.0]
(~f0.0) goto (8|M0)                          L15800                  L15800                
L15664:
(W)     mov (1|M0)               r6.0<1>:ud    0x282C:uw                             
(W)     mov (1|M0)               a0.0<1>:ud    r6.1<0;1,0>:d                    {A@1}
(W)     send.slm (1|M0)          r94      r6      null:0  0x0            0x02108500           {A@2,$14} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r6.0<1>:ud    0x280C:uw                              {$14.src}
        sync.nop                             null                             {Compacted,$13.src}
(W)     send.slm (1|M0)          r4       r6      null:0  0x0            0x02108500           {A@1,$0} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     add (1|M0)               r6.0<1>:ud    r6.3<0;1,0>:d     1024:w               {$0.src}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     mov (1|M0)               r4.1<1>:f     r94.0<0;1,0>:f                   {Compacted,$14.dst}
(W)     send.ugm (1|M0)          null     r6      r4:1    a0.0        0x22009504           {ExBSO,A@1,$1} // wr:1+1, rd:0; store.ugm.d32x2t.a32.bss[a0.0]
L15800:
        join (8|M0)                          L16952                                
L15816:
(W)     add (1|M0)               r6.0<1>:d     r6.2<0;1,0>:d     4:w               {Compacted,$1.src}
(W)     mov (1|M0)               a0.0<1>:ud    r6.1<0;1,0>:d                    {A@1}
(W)     mul (1|M0)               acc0.0<1>:d   r6.0<0;1,0>:d     r5.14<0;1,0>:uw  {Compacted,I@2}
(W)     mach (1|M0)              r6.0<1>:d     r6.0<0;1,0>:d     r5.7<0;1,0>:d    {Compacted}
        cmp (8|M0)    (eq)f1.1   null<1>:w     r1.0<1;1,0>:w     4:w              
(W)     add3 (1|M0)              r6.0<1>:d     r95.0<0;0>:d      r6.0<0;0>:d       r94.1<0>:d       {I@2}
        mov (8|M0)               r7.0<1>:f     r82.0<1;1,0>:f                   {Compacted,$13.src}
(W)     mul (1|M0)               r6.3<1>:d     r6.0<0;1,0>:d     1032:w               {Compacted,I@1}
        mov (8|M0)               r8.0<1>:f     r83.0<1;1,0>:f                   {Compacted}
        add (8|M0)               r4.0<1>:d     r6.3<0;1,0>:d     r3.0<1;1,0>:d    {Compacted,I@1}
        send.ugm (8|M0)          null     r4      r7:2    a0.0        0x22001504           {ExBSO,A@1,$2} // wr:1+2, rd:0; store.ugm.d32x2.a32.bss[a0.0]
(~f1.1) goto (8|M0)                          L16088                  L16088                
L15952:
(W)     mov (1|M0)               r6.0<1>:ud    0x2830:uw                             
(W)     mov (1|M0)               a0.0<1>:ud    r6.1<0;1,0>:d                    {A@1}
(W)     send.slm (1|M0)          r94      r6      null:0  0x0            0x02108500           {A@2,$3} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r6.0<1>:ud    0x2810:uw                              {$3.src}
        sync.nop                             null                             {Compacted,$2.src}
(W)     send.slm (1|M0)          r4       r6      null:0  0x0            0x02108500           {A@1,$4} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     add (1|M0)               r6.0<1>:ud    r6.3<0;1,0>:d     1024:w               {$4.src}
        sync.nop                             null                             {Compacted,$4.dst}
(W)     mov (1|M0)               r4.1<1>:f     r94.0<0;1,0>:f                   {Compacted,$3.dst}
(W)     send.ugm (1|M0)          null     r6      r4:1    a0.0        0x22009504           {ExBSO,A@1,$5} // wr:1+1, rd:0; store.ugm.d32x2t.a32.bss[a0.0]
L16088:
        join (8|M0)                          L16952                                
L16104:
(W)     add (1|M0)               r6.0<1>:d     r6.2<0;1,0>:d     5:w               {Compacted,$5.src}
(W)     mov (1|M0)               a0.0<1>:ud    r6.1<0;1,0>:d                    {A@1}
(W)     mul (1|M0)               acc0.0<1>:d   r6.0<0;1,0>:d     r5.14<0;1,0>:uw  {Compacted,I@2}
(W)     mach (1|M0)              r6.0<1>:d     r6.0<0;1,0>:d     r5.7<0;1,0>:d    {Compacted}
        cmp (8|M0)    (eq)f1.0   null<1>:w     r1.0<1;1,0>:w     5:w              
(W)     add3 (1|M0)              r6.0<1>:d     r95.0<0;0>:d      r6.0<0;0>:d       r94.1<0>:d       {I@2}
        mov (8|M0)               r7.0<1>:f     r86.0<1;1,0>:f                   {Compacted,$2.src}
(W)     mul (1|M0)               r6.3<1>:d     r6.0<0;1,0>:d     1032:w               {Compacted,I@1}
        mov (8|M0)               r8.0<1>:f     r87.0<1;1,0>:f                   {Compacted}
        add (8|M0)               r4.0<1>:d     r6.3<0;1,0>:d     r3.0<1;1,0>:d    {Compacted,I@1}
        send.ugm (8|M0)          null     r4      r7:2    a0.0        0x22001504           {ExBSO,A@1,$6} // wr:1+2, rd:0; store.ugm.d32x2.a32.bss[a0.0]
(~f1.0) goto (8|M0)                          L16376                  L16376                
L16240:
(W)     mov (1|M0)               r6.0<1>:ud    0x2834:uw                             
(W)     mov (1|M0)               a0.0<1>:ud    r6.1<0;1,0>:d                    {A@1}
(W)     send.slm (1|M0)          r94      r6      null:0  0x0            0x02108500           {A@2,$7} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r6.0<1>:ud    0x2814:uw                              {$7.src}
        sync.nop                             null                             {Compacted,$6.src}
(W)     send.slm (1|M0)          r4       r6      null:0  0x0            0x02108500           {A@1,$8} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     add (1|M0)               r6.0<1>:ud    r6.3<0;1,0>:d     1024:w               {$8.src}
        sync.nop                             null                             {Compacted,$8.dst}
(W)     mov (1|M0)               r4.1<1>:f     r94.0<0;1,0>:f                   {Compacted,$7.dst}
(W)     send.ugm (1|M0)          null     r6      r4:1    a0.0        0x22009504           {ExBSO,A@1,$9} // wr:1+1, rd:0; store.ugm.d32x2t.a32.bss[a0.0]
L16376:
        join (8|M0)                          L16952                                
L16392:
(W)     add (1|M0)               r6.0<1>:d     r6.2<0;1,0>:d     6:w               {Compacted,$9.src}
(W)     mov (1|M0)               a0.0<1>:ud    r6.1<0;1,0>:d                    {A@1}
(W)     mul (1|M0)               acc0.0<1>:d   r6.0<0;1,0>:d     r5.14<0;1,0>:uw  {Compacted,I@2}
(W)     mach (1|M0)              r6.0<1>:d     r6.0<0;1,0>:d     r5.7<0;1,0>:d    {Compacted}
        cmp (8|M0)    (eq)f0.1   null<1>:w     r1.0<1;1,0>:w     6:w              
(W)     add3 (1|M0)              r6.0<1>:d     r95.0<0;0>:d      r6.0<0;0>:d       r94.1<0>:d       {I@2}
        mov (8|M0)               r7.0<1>:f     r88.0<1;1,0>:f                   {Compacted,$6.src}
(W)     mul (1|M0)               r6.3<1>:d     r6.0<0;1,0>:d     1032:w               {Compacted,I@1}
        mov (8|M0)               r8.0<1>:f     r89.0<1;1,0>:f                   {Compacted}
        add (8|M0)               r4.0<1>:d     r6.3<0;1,0>:d     r3.0<1;1,0>:d    {Compacted,I@1}
        send.ugm (8|M0)          null     r4      r7:2    a0.0        0x22001504           {ExBSO,A@1,$10} // wr:1+2, rd:0; store.ugm.d32x2.a32.bss[a0.0]
(~f0.1) goto (8|M0)                          L16664                  L16664                
L16528:
(W)     mov (1|M0)               r6.0<1>:ud    0x2838:uw                             
(W)     mov (1|M0)               a0.0<1>:ud    r6.1<0;1,0>:d                    {A@1}
(W)     send.slm (1|M0)          r94      r6      null:0  0x0            0x02108500           {A@2,$11} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r6.0<1>:ud    0x2818:uw                              {$11.src}
        sync.nop                             null                             {Compacted,$10.src}
(W)     send.slm (1|M0)          r4       r6      null:0  0x0            0x02108500           {A@1,$12} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     add (1|M0)               r6.0<1>:ud    r6.3<0;1,0>:d     1024:w               {$12.src}
        sync.nop                             null                             {Compacted,$12.dst}
(W)     mov (1|M0)               r4.1<1>:f     r94.0<0;1,0>:f                   {Compacted,$11.dst}
(W)     send.ugm (1|M0)          null     r6      r4:1    a0.0        0x22009504           {ExBSO,A@1,$13} // wr:1+1, rd:0; store.ugm.d32x2t.a32.bss[a0.0]
L16664:
        join (8|M0)                          L16952                                
L16680:
(W)     add (1|M0)               r6.0<1>:d     r6.2<0;1,0>:d     7:w               {Compacted,$13.src}
(W)     mov (1|M0)               a0.0<1>:ud    r6.1<0;1,0>:d                    {A@1}
(W)     mul (1|M0)               acc0.0<1>:d   r6.0<0;1,0>:d     r5.14<0;1,0>:uw  {Compacted,I@2}
(W)     mach (1|M0)              r6.0<1>:d     r6.0<0;1,0>:d     r5.7<0;1,0>:d    {Compacted}
        cmp (8|M0)    (eq)f0.0   null<1>:w     r1.0<1;1,0>:w     7:w              
(W)     add3 (1|M0)              r6.0<1>:d     r95.0<0;0>:d      r6.0<0;0>:d       r94.1<0>:d       {I@2}
        mov (8|M0)               r7.0<1>:f     r90.0<1;1,0>:f                   {Compacted,$10.src}
(W)     mul (1|M0)               r6.2<1>:d     r6.0<0;1,0>:d     1032:w               {Compacted,I@1}
        mov (8|M0)               r8.0<1>:f     r91.0<1;1,0>:f                   {Compacted}
        add (8|M0)               r3.0<1>:d     r6.2<0;1,0>:d     r3.0<1;1,0>:d    {Compacted,I@1}
        send.ugm (8|M0)          null     r3      r7:2    a0.0        0x22001504           {ExBSO,A@1,$14} // wr:1+2, rd:0; store.ugm.d32x2.a32.bss[a0.0]
(~f0.0) goto (8|M0)                          L16952                  L16952                
L16816:
(W)     mov (1|M0)               r6.0<1>:ud    0x283C:uw                             
(W)     mov (1|M0)               a0.0<1>:ud    r6.1<0;1,0>:d                    {A@1}
(W)     send.slm (1|M0)          r4       r6      null:0  0x0            0x02108500           {A@2,$0} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r6.0<1>:ud    0x281C:uw                              {$0.src}
        sync.nop                             null                             {Compacted,$14.src}
(W)     send.slm (1|M0)          r3       r6      null:0  0x0            0x02108500           {A@1,$1} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     add (1|M0)               r6.0<1>:ud    r6.2<0;1,0>:d     1024:w               {$1.src}
        sync.nop                             null                             {Compacted,$1.dst}
(W)     mov (1|M0)               r3.1<1>:f     r4.0<0;1,0>:f                    {Compacted,$0.dst}
(W)     send.ugm (1|M0)          null     r6      r3:1    a0.0        0x22009504           {ExBSO,A@1,$2} // wr:1+1, rd:0; store.ugm.d32x2t.a32.bss[a0.0]
L16952:
        join (8|M0)                          L16968                                
L16968:
(W)     mov (8|M0)               r112.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
(W)     send.gtwy (1|M0)         null     r112    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L16992:
(W)     mov (16|M0)              null<1>:ud    0x71582F57:ud                             
(W)     mov (16|M0)              null<1>:ud    0x7CD6BC30:ud                             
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
