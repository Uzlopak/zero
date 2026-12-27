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
(W)     mov (8|M0)               r102.0<1>:ud  r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     mul (1|M0)               acc0.0<1>:d   r102.6<0;1,0>:d   r5.6<0;1,0>:uw   {A@1}
(W)     mach (1|M0)              r103.0<1>:d   r102.6<0;1,0>:d   r5.3<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r6.7<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     shl (1|M0)               r2.0<1>:d     r103.0<0;1,0>:d   3:w               {Compacted,I@2}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r6.2<0;1,0>:d     0:w              
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r6.4<0;1,0>:uw   {Compacted,I@2}
(W)     mach (1|M0)              r114.0<1>:d   r2.0<0;1,0>:d     r6.2<0;1,0>:d    {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r102.6<0;1,0>:d   r5.4<0;1,0>:uw  
(W)     mach (1|M0)              r115.0<1>:d   r102.6<0;1,0>:d   r5.2<0;1,0>:d   
(W)     mov (1|M0)               r103.6<1>:d   r102.1<0;1,0>:d                 
        sync.nop                             null                             {Compacted,$1.dst}
(W)     shl (1|M0)               r3.0<1>:ud    r115.0<0;1,0>:d   2:w               {I@2}
(W)     mov (1|M0)               r112.4<1>:d   r102.7<0;1,0>:d                 
(W)     send.ugm (1|M0)          r4       r3      null:0  a0.0        0x22108500           {ExBSO,A@2,$3} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     mov (1|M0)               r112.6<1>:d   r4.0<0;1,0>:d                    {$3.dst}
(W)     add (1|M0)               r5.0<1>:d     r112.6<0;1,0>:d   63:w               {Compacted,I@1}
(W)     shr (1|M0)               r103.2<1>:ud  r5.0<0;1,0>:ud    6:w               {I@1}
(~f0.0) goto (8|M0)                          L592                  L592                
L560:
(W)     mov (1|M0)               r103.1<1>:d   -1:w                              
        goto (8|M0)                          L592                  L1024                
L592:
        join (8|M0)                          L1024                                
L608:
(W)     add (1|M0)               r2.0<1>:d     r103.2<0;1,0>:d   r6.2<0;1,0>:d    {I@5}
(W)     add3 (1|M0)              r2.1<1>:d     r103.2<0;0>:d     r6.2<0;0>:d       -1:w              
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r4.0<1>:f     r6.2<0;1,0>:ud                   {Compacted,A@1}
(W)     mov (1|M0)               r3.3<1>:f     0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r4.1<1>:f     r4.0<0;1,0>:f                    {@2,$4}
(W)     mov (1|M0)               r3.2<1>:f     r2.1<0;1,0>:ud                   {I@2}
        sync.nop                             null                             {Compacted,$4.dst}
(W)     mad (1|M0)               r5.0<1>:f     r4.1<0;0>:f       r3.3<0;0>:f       r4.1<0>:f        {F@2}
(W)     mov (1|M0)               r2.2<1>:ud    r4.0<0;1,0>:f                   
(W)     mov (1|M0)               r5.6<1>:ud    r3.2<0;1,0>:f                    {F@2}
(W)     mul (1|M0)               r5.1<1>:f     r3.2<0;1,0>:f     r5.0<0;1,0>:f    {F@1}
(W)     add (1|M0)               r3.0<1>:d     r6.2<0;1,0>:d     -r2.2<0;1,0>:d   {I@2}
(W)     add3 (1|M0)              r3.1<1>:d     r2.0<0;0>:d       -r5.6<0;0>:d      -1:w               {I@2}
(W)     mov (1|M0)               r7.0<1>:ud    r5.1<0;1,0>:f                    {F@1}
(W)     mov (1|M0)               r8.0<1>:f     r3.0<0;1,0>:ud                   {Compacted,I@3}
(W)     mov (1|M0)               r8.1<1>:f     r3.1<0;1,0>:ud                   {Compacted,I@2}
(W)     mov (1|M0)               r7.1<1>:f     r7.0<0;1,0>:ud                   {Compacted,I@1}
(W)     mad (1|M0)               r7.2<1>:f     r3.2<0;0>:f       r7.1<0;0>:f       -r4.0<0>:f       {F@1}
(W)     mad (1|M0)               r2.1<1>:f     r8.1<0;0>:f       r7.1<0;0>:f       -r8.0<0>:f      
(W)     add (1|M0)               r9.0<1>:f     r7.2<0;1,0>:f     r2.1<0;1,0>:f    {F@1}
(W)     mul (1|M0)               r10.0<1>:f    r5.0<0;1,0>:f     r9.0<0;1,0>:f    {Compacted,F@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r11.0<1>:ud   r10.0<0;1,0>:f                   {A@1}
(W)     add (1|M0)               r11.1<1>:d    r11.0<0;1,0>:d    r7.0<0;1,0>:d    {Compacted,I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r11.1<0;1,0>:d    r6.4<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r12.0<1>:d    r11.1<0;1,0>:d    r6.2<0;1,0>:d   
(W)     add3 (1|M0)              r13.0<1>:d    r2.0<0;0>:d       -r12.0<0;0>:d     -1:w               {I@1}
(W)     cmp (1|M0)    (ge)f1.1   r16.0<1>:ud   r13.0<0;1,0>:ud   r6.2<0;1,0>:ud   {I@1}
(W)     add3 (1|M0)              r103.1<1>:d   r11.0<0;0>:d      r7.0<0;0>:d       -r16.0<0>:d      {I@1}
L1024:
        join (8|M0)                          L1040                                
L1040:
(W)     mul (1|M0)               acc0.0<1>:d   r112.4<0;1,0>:d   r103.2<0;1,0>:uw {I@2}
(W)     mach (1|M0)              r113.0<1>:d   r112.4<0;1,0>:d   r103.1<0;1,0>:d 
        mov (8|M0)               r104.0<1>:d   r1.0<1;1,0>:uw                  
(W)     add (1|M0)               r2.0<1>:d     r113.0<0;1,0>:d   r103.1<0;1,0>:d  {Compacted,I@2}
(W)     sel (1|M0)    (lt)f0.0   r112.5<1>:ud  r103.2<0;1,0>:ud  r2.0<0;1,0>:ud   {I@1}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r113.0<0;1,0>:ud  r112.5<0;1,0>:ud {I@1}
(f1.1)  goto (8|M0)                          L1328                  L1328                
L1144:
        cmp (8|M0)    (lt)f1.0   null<1>:uw    r1.0<1;1,0>:uw    0x8:uw             
(~f1.0) goto (8|M0)                          L1328                  L17280                
L1176:
(W)     shl (1|M0)               r2.0<1>:d     r103.6<0;1,0>:d   3:w               {Compacted}
(W)     mov (1|M0)               r3.0<1>:d     1024:w                              
        or (8|M0)                r4.0<1>:d     r2.0<0;1,0>:d     r104.0<1;1,0>:d  {Compacted,I@2}
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                    {A@1}
(W)     mul (8|M0)               acc0.0<1>:d   r4.0<1;1,0>:d     r6.4<0;1,0>:uw   {Compacted,I@2}
        mach (8|M0)              r4.0<1>:d     r4.0<1;1,0>:d     r6.2<0;1,0>:d    {Compacted}
        mov (8|M0)               r9.0<1>:f     -inf:f                               {Compacted}
        add3 (8|M0)              r8.0<1>:d     r114.0<0;0>:d     r4.0<1;0>:d       r112.4<0>:d      {I@1}
        mov (8|M0)               r10.0<1>:d    0:w                              
        mad (8|M0)               r7.0<1>:d     r3.0<0;0>:w       r8.0<1;0>:d       1032:w               {I@2}
        send.ugm (8|M0)          null     r7      r9:2    a0.0        0x22001504           {ExBSO,A@1,$5} // wr:1+2, rd:0; store.ugm.d32x2.a32.bss[a0.0]
        goto (8|M0)                          L1328                  L17280                
L1328:
        join (8|M0)                          L17280                                
L1344:
        cmp (8|M0)    (lt)f0.1   null<1>:uw    r1.0<1;1,0>:uw    0x200:uw             
(W)     mov (8|M0)               r112.0<1>:w   0x76543210:v                              
(~f0.1) goto (8|M0)                          L1896                  L1896                
L1392:
        shl (8|M0)               r2.0<1>:w     r1.0<1;1,0>:w     3:w              
        shr (8|M0)               r3.0<1>:ud    r104.0<1;1,0>:ud  3:w              
        and (8|M0)               r2.0<1>:w     r2.0<1;1,0>:w     56:w               {I@2}
        mov (8|M0)               r20.0<1>:f    r104.0<1;1,0>:f                  {Compacted}
        and (8|M0)               r22.0<1>:d    r3.0<1;1,0>:d     7:w               {Compacted,I@2}
        mov (8|M0)               r24.0<1>:d    r2.0<1;1,0>:uw                   {I@2}
L1472:
(W)     add (1|M0)               r2.0<1>:d     r103.0<0;1,0>:d   r103.6<0;1,0>:d  {Compacted}
        shl (8|M0)               r4.0<1>:d     r20.0<1;1,0>:d    4:w               {Compacted,F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r6.3<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     13:w               {Compacted,I@3}
        and (8|M0)               r12.0<1>:d    r20.0<1;1,0>:d    448:w               {Compacted}
        or (8|M0)                r4.0<1>:d     r3.0<0;1,0>:d     r4.0<1;1,0>:d    {Compacted,I@2}
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r20.0<1;1,0>:ud   0x180:uw             
        sync.nop                             null                             {Compacted,$6.src}
        send.ugm (8|M0)          r7       r4      null:0  a0.0        0x22403500           {ExBSO,A@2,$7} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        bfn.0xFE (8|M0)          r11.0<1>:ud   r12.0<1;0>:ud     r24.0<1;0>:ud     r22.0<1>:ud      // s0|s1|s2
        shl (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    4:w               {Compacted,I@1}
        sync.nop                             null                             {Compacted,$7.dst}
        send.slm (8|M0)          null     r11     r7:4    0x0            0x02003504           {A@1,$6} // wr:1+4, rd:0; store.slm.d32x4.a32
(~f0.0) goto (8|M0)                          L1656                  L1656                
L1632:
        add (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    128:w               {Compacted}
(W)     jmpi                                 L1472                                
L1656:
        join (8|M0)                          L1896                                
L1672:
        cmp (8|M0)    (lt)f1.1   null<1>:uw    r1.0<1;1,0>:uw    0x8:uw             
(~f1.1) goto (8|M0)                          L1896                  L1896                
L1704:
        shl (8|M0)               r2.0<1>:w     r1.0<1;1,0>:w     2:w              
        sync.nop                             null                             {Compacted,$6.src}
        mov (8|M0)               r7.0<1>:f     -inf:f                               {Compacted,$5.src}
        or (8|M0)                r3.0<1>:w     r2.0<1;1,0>:w     10240:w               {I@1}
        or (8|M0)                r8.0<1>:w     r2.0<1;1,0>:w     10272:w              
        or (8|M0)                r2.0<1>:w     r2.0<1;1,0>:w     10304:w              
        mov (8|M0)               r10.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r12.0<1>:f    1.0:f                               {Compacted}
        mov (8|M0)               r4.0<1>:ud    r3.0<1;1,0>:uw                   {I@3}
        mov (8|M0)               r9.0<1>:ud    r8.0<1;1,0>:uw                   {I@3}
        mov (8|M0)               r11.0<1>:ud   r2.0<1;1,0>:uw                   {I@3}
        send.slm (8|M0)          null     r4      r7:1    0x0            0x02000504           {A@3,$8} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r9      r10:1   0x0            0x02000504           {A@2,$9} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r11     r12:1   0x0            0x02000504           {A@1,$10} // wr:1+1, rd:0; store.slm.d32.a32
L1896:
        join (8|M0)                          L17280                                
L1912:
(W)     mov (1|M0)               r112.28<2>:b  r102.8<0;1,0>:b                 
(W)     mul (1|M0)               r103.4<1>:d   r5.3<0;1,0>:d     144:w              
(W)     send.slm (1|M0)          r2       r102    null:0  0x0            0x0210001F           {$11} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:ud    0x0:ud                             
(W)     mov (2|M0)               r3.10<1>:ub   r102.11<0;1,0>:ub               
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$11.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$12} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     mov (1|M0)               r103.5<1>:d   r112.28<0;1,0>:ub               
        mov (8|M0)               r111.0<1>:d   r112.0<1;1,0>:uw                
        mov (8|M0)               r127.0<1>:ud  0x0:ud                             
        mov (8|M0)               r126.0<1>:ud  0x0:ud                             
        mov (8|M0)               r125.0<1>:ud  0x0:ud                             
        mov (8|M0)               r124.0<1>:ud  0x0:ud                             
        mov (8|M0)               r123.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r122.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r121.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r120.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r116.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r110.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r109.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r108.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r107.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r106.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r117.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r105.0<1>:f   0.0:f                               {Compacted}
L2232:
(W)     shl (1|M0)               r5.0<1>:d     r113.0<0;1,0>:d   6:w               {Compacted}
(W)     add (1|M0)               r103.7<1>:d   r112.6<0;1,0>:d   -r5.0<0;1,0>:d   {I@1}
(W)     sel (1|M0)    (lt)f0.0   r103.2<1>:ud  r103.7<0;1,0>:ud  0x40:uw              {I@1}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r103.2<0;1,0>:ud  r104.0<1;1,0>:ud {I@1}
(~f1.0) goto (8|M0)                          L2432                  L2432                
L2304:
        add3 (8|M0)              acc0.0<1>:d   r115.0<0;0>:d     r5.0<0;0>:d       r104.0<1>:d     
(W)     mov (1|M0)               a0.0<1>:ud    r6.7<0;1,0>:d                    {A@1}
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w              
        shl (8|M0)               r4.0<1>:d     r104.0<1;1,0>:d   2:w               {Compacted,$8.src}
        add (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     4:w               {Compacted,I@2}
        add (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     10336:w               {I@2}
        sync.allrd                           ($12,$13)                
        send.ugm (8|M0)          r3       r2      null:0  a0.0        0x22100500           {ExBSO,A@2,$14} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.slm (8|M0)          null     r4      r3:1    0x0            0x02000504           {A@1,$14} // wr:1+1, rd:0; store.slm.d32.a32
L2432:
        join (8|M0)                          L14928                                
L2448:
(W)     send.slm (1|M0)          r2       r102    null:0  0x0            0x0210001F           {$15} // wr:1+0, rd:1; fence.slm.none.group
        sync.allrd                           ($13,$14)                
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$12.src}
(W)     mov (2|M0)               r3.10<1>:ub   r102.11<0;1,0>:ub                {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$15.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$0} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
// Each thread asks for four of the chunk's value rows, one lane a 64-byte line (bytes 0, 48, 96 and 128 of a row), so that the
// value loop finds them in L1. The data are never read. Lanes past the chunk's last key send nothing. $12 is waited for before
// the key loop's own $12 and, for threads without keys, after the key loop.
(W)     shl (1|M0)               r99.0<1>:d    r104.0<0;1,0>:ud  1:w                  {A@1}
(W)     add (1|M0)               r99.0<1>:d    r99.0<0;1,0>:d    10336:w              {I@1}
(W)     send.slm (1|M0)          r119     r99     null:0  0x0            0x0210B500           {A@1,$12} // wr:1+0, rd:1; load.slm.d32x4t.a32
(W)     shr (1|M0)               r99.1<1>:ud   r104.0<0;1,0>:ud  1:w                  {A@1}
(W)     add (1|M0)               r99.2<1>:d    r103.2<0;1,0>:d   -r99.1<0;1,0>:d      {I@1}
// Token 0 asks for nothing: a single token, as in plain generation, gains nothing from it and loses 2 %. r102.6 is the token's
// group index, so all threads of a group take the same way.
(W)     cmp (1|M0)   (eq)f1.0    null<1>:d     r102.6<0;1,0>:d   0:w                  {A@1}
(W&f1.0) mov (1|M0)              r99.2<1>:d    0:w                                    {A@1}
(W)     mul (1|M0)               r99.3<1>:d    r103.6<0;1,0>:d   144:w                {A@1}
(W)     add (1|M0)               r99.3<1>:d    r99.3<0;1,0>:d    r5.5<0;1,0>:d        {A@1}
(W)     mov (8|M0)               r98.0<1>:w    0x11110000:uv                          {A@1}
(W)     mov (8|M0)               r98.8<1>:w    0x33332222:uv                          {A@1}
(W)     mov (8|M0)               r97.0<1>:w    0x86308630:uv                          {A@1}
(W)     mov (8|M0)               r97.8<1>:w    0x86308630:uv                          {A@1}
(W)     cmp (16|M0)  (lt)f1.0    null<1>:w     r98.0<1;1,0>:w    r99.4<0;1,0>:w       {A@1}
(W)     shl (16|M0)              r97.0<1>:w    r97.0<1;1,0>:w    4:w                  {A@1}
(W)     mov (4|M0)               r100.0<1>:d   r119.0<0;1,0>:d                        {$12.dst}
(W)     mov (4|M0)               r100.4<1>:d   r119.1<0;1,0>:d
(W)     mov (4|M0)               r101.0<1>:d   r119.2<0;1,0>:d
(W)     mov (4|M0)               r101.4<1>:d   r119.3<0;1,0>:d
(W)     mul (16|M0)              r100.0<1>:d   r100.0<1;1,0>:d   r103.8<0;1,0>:uw     {A@1}
(W)     add (16|M0)              r100.0<1>:d   r100.0<1;1,0>:d   r99.3<0;1,0>:d       {A@1}
(W)     add (16|M0)              r100.0<1>:d   r100.0<1;1,0>:d   r97.0<1;1,0>:w       {A@1}
(W)     mov (1|M0)               a0.0<1>:ud    r6.6<0;1,0>:d                          {A@1}
(W&f1.0) send.ugm (16|M0)        r118     r100    null:0  a0.0           0x24200500   {ExBSO,A@1,$12} // wr:2+0, rd:2; load.ugm.d32.a32.bss[a0.0]
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r103.2<0;1,0>:ud  r103.5<0;1,0>:ud     {A@1}
(W)     mov (1|M0)               r103.0<1>:f   -7.052966e-38:f                               {Compacted}
(~f1.0) goto (8|M0)                          L12488                  L12488                
L2592:
(W)     mov (1|M0)               r103.3<1>:f   7.052966e-38:f                               {Compacted}
(W)     mov (1|M0)               r103.1<1>:d   r103.5<0;1,0>:d                 
L2616:
        sync.nop                             null                             {Compacted,$1.src}
(W)     shl (1|M0)               r2.0<1>:d     r103.1<0;1,0>:d   2:w               {Compacted,I@1}
        sync.allrd                           ($6,$8)                
(W)     mul (1|M0)               r7.0<1>:d     r103.6<0;1,0>:d   144:w               {Compacted,$5.src}
        sync.nop                             null                             {Compacted,$0.src}
(W)     add (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     10336:w               {I@2}
        shl (8|M0)               r11.0<1>:w    r112.0<1;1,0>:w   4:w               {$10.src}
(W)     send.slm (1|M0)          r4       r3      null:0  0x0            0x02108500           {A@2,$2} // wr:1+0, rd:1; load.slm.d32x1t.a32
        shl (8|M0)               r12.0<1>:d    r111.0<1;1,0>:d   1:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:d                    {A@1}
(W)     mul (1|M0)               acc0.0<1>:d   r4.0<0;1,0>:d     r103.8<0;1,0>:uw {Compacted,$2.dst}
(W)     mach (1|M0)              r5.0<1>:d     r4.0<0;1,0>:d     r103.4<0;1,0>:d  {Compacted}
(W)     add (1|M0)               r5.1<1>:d     r7.0<0;1,0>:d     r5.0<0;1,0>:d    {Compacted,I@1}
(W)     add3 (1|M0)              r10.0<1>:d    r5.4<0;0>:d       r7.0<0;0>:d       r5.0<0>:d        {$9.src}
        add3 (8|M0)              r8.0<1>:d     r5.4<0;0>:d       r11.0<1;0>:uw     r5.1<0>:d        {I@2}
        add3 (8|M0)              r12.0<1>:d    r10.0<0;0>:d      r12.0<1;0>:d      128:w               {I@2}
        send.ugm (8|M0)          r13      r8      null:0  a0.0        0x22403500           {ExBSO,A@2,$3} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r2       r12     null:0  a0.0        0x22100B00           {ExBSO,A@1,$4} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        shr (8|M0)               r9.0<1>:ud    r13.0<1;1,0>:ud   12:w               {$3.dst}
        and (8|M0)               r3.0<1>:d     r2.0<2;1,0>:uw    255:w               {$4.dst}
        shr (8|M0)               r20.0<1>:ud   r13.0<1;1,0>:ud   8:w              
        shr (8|M0)               r21.0<1>:ud   r13.0<1;1,0>:ud   4:w              
        and (8|M0)               acc0.0<1>:d   r9.0<1;1,0>:d     15:w               {Compacted,I@4}
        shl (8|M0)               r4.0<1>:d     r3.0<1;1,0>:d     20:w               {Compacted,I@4}
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r3.0<1;1,0>:ud    0x7:uw             
        shr (8|M0)               r8.0<1>:ud    r14.0<1;1,0>:ud   12:w              
        shr (8|M0)               r12.0<1>:ud   r13.0<1;1,0>:ud   20:w              
        mov (8|M0)               r17.0<1>:f    r3.0<1;1,0>:ud                   {Compacted}
        cmp (8|M0)    (eq)f1.1   null<1>:d     r3.0<1;1,0>:d     127:w              
        and (8|M0)               acc2.0<1>:d   r20.0<1;1,0>:d    15:w               {Compacted,I@7}
        and (8|M0)               r21.0<1>:d    r21.0<1;1,0>:d    15:w               {Compacted,I@7}
        shl (8|M0)               r18.0<1>:d    acc0.0<1;1,0>:d   22:w              
        add (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     1006632960:d               {I@7}
        shl (8|M0)               r9.0<1>:d     acc0.0<1;1,0>:d   28:w              
        shr (8|M0)               r24.0<1>:ud   r13.0<1;1,0>:ud   24:w              
        shr (8|M0)               r11.0<1>:ud   r13.0<1;1,0>:ud   6:w              
        and (8|M0)               r25.0<1>:d    r13.0<1;1,0>:d    -2147483648:d              
        shr (8|M0)               r28.0<1>:ud   r14.0<1;1,0>:ud   8:w              
        and (8|M0)               acc0.0<1>:d   r13.0<1;1,0>:d    15:w               {Compacted}
        and (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     15:w               {Compacted}
        and (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    15:w               {Compacted}
        mul (8|M0)               r17.0<1>:f    r17.0<1;1,0>:f    1.953125e-03:f               {Compacted,F@1}
        shl (8|M0)               r7.0<1>:d     acc2.0<1;1,0>:d   22:w              
        shl (8|M0)               r26.0<1>:d    r21.0<1;1,0>:d    22:w               {Compacted}
        bfn.0xE0 (8|M0)          r10.0<1>:ud   r18.0<1;0>:ud     r9.0<1;0>:ud      r103.0<0>:ud     {I@7} // (s0|s1)&s2
(f0.0)  mov (8|M0)               r17.0<1>:ud   r4.0<1;1,0>:ud                   {F@1}
        shl (8|M0)               r20.0<1>:d    acc2.0<1;1,0>:d   28:w              
        shl (8|M0)               r21.0<1>:d    r21.0<1;1,0>:d    28:w               {Compacted}
        shr (8|M0)               r4.0<1>:ud    r2.0<2;1,0>:uw    8:w              
        shr (8|M0)               r32.0<1>:ud   r13.0<1;1,0>:ud   16:w              
        shr (8|M0)               r33.0<1>:ud   r15.0<1;1,0>:ud   12:w              
        cmp (8|M0)    (gt)f1.0   null<1>:uw    r2.0<2;1,0>:uw    0x7FF:uw             
        shl (8|M0)               r19.0<1>:d    r24.0<1;1,0>:d    22:w               {Compacted}
        bfn.0xF8 (8|M0)          r25.0<1>:ud   r11.0<1;0>:ud     r103.3<0;0>:ud    r25.0<1>:ud      // s0&s1|s2
        and (8|M0)               r28.0<1>:d    r28.0<1;1,0>:d    15:w               {Compacted}
        shl (8|M0)               r23.0<1>:d    acc0.0<1;1,0>:d   22:w              
        shl (8|M0)               r22.0<1>:d    r8.0<1;1,0>:d     22:w               {Compacted}
        shl (8|M0)               r30.0<1>:d    r12.0<1;1,0>:d    22:w               {Compacted}
        mul (8|M0)               r18.0<1>:f    r10.0<1;1,0>:f    8.507059e+37:f               {Compacted}
(~f1.1) sel (8|M0)               acc2.0<1>:f   r17.0<1;1,0>:f    qnan(0x3FFFFF):f              
        bfn.0xE0 (8|M0)          r9.0<1>:ud    r7.0<1;0>:ud      r20.0<1;0>:ud     r103.0<0>:ud     // (s0|s1)&s2
        shl (8|M0)               r24.0<1>:d    r24.0<1;1,0>:d    28:w               {Compacted}
        shl (8|M0)               r29.0<1>:d    acc0.0<1;1,0>:d   28:w              
        shl (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     28:w               {Compacted}
        shl (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    28:w               {Compacted}
        shr (8|M0)               r17.0<1>:ud   r14.0<1;1,0>:ud   4:w               {F@1}
        shl (8|M0)               r7.0<1>:d     r4.0<1;1,0>:d     20:w               {Compacted}
        bfn.0xE0 (8|M0)          r20.0<1>:ud   r26.0<1;0>:ud     r21.0<1;0>:ud     r103.0<0>:ud     // (s0|s1)&s2
        shr (8|M0)               r21.0<1>:ud   r14.0<1;1,0>:ud   20:w              
        and (8|M0)               r37.0<1>:d    r14.0<1;1,0>:d    -2147483648:d              
        and (8|M0)               r41.0<1>:d    r14.0<1;1,0>:d    15:w               {Compacted}
        and (8|M0)               r32.0<1>:d    r32.0<1;1,0>:d    15:w               {Compacted}
        and (8|M0)               r33.0<1>:d    r33.0<1;1,0>:d    15:w               {Compacted}
        mul (8|M0)               r34.0<1>:f    r25.0<1;1,0>:f    8.507059e+37:f               {Compacted}
        shl (8|M0)               r35.0<1>:d    r28.0<1;1,0>:d    22:w               {Compacted}
        mov (8|M0)               r10.0<1>:f    r4.0<1;1,0>:ud                   {Compacted}
        mul (8|M0)               r11.0<1>:f    r18.0<1;1,0>:f    acc2.0<1;1,0>:f 
        mul (8|M0)               r27.0<1>:f    r9.0<1;1,0>:f     8.507059e+37:f               {Compacted}
        bfn.0xE0 (8|M0)          r31.0<1>:ud   r19.0<1;0>:ud     r24.0<1;0>:ud     r103.0<0>:ud     // (s0|s1)&s2
        bfn.0xE0 (8|M0)          r36.0<1>:ud   r22.0<1;0>:ud     r8.0<1;0>:ud      r103.0<0>:ud     // (s0|s1)&s2
        and (8|M0)               r17.0<1>:d    r17.0<1;1,0>:d    15:w               {Compacted,I@7}
        add (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     1006632960:d               {I@7}
        and (8|M0)               r21.0<1>:d    r21.0<1;1,0>:d    15:w               {Compacted,I@7}
        shl (8|M0)               r28.0<1>:d    r28.0<1;1,0>:d    28:w               {Compacted}
        shr (8|M0)               r18.0<1>:ud   r14.0<1;1,0>:ud   6:w               {F@2}
        shr (8|M0)               r9.0<1>:ud    r14.0<1;1,0>:ud   24:w               {F@1}
        bfn.0xE0 (8|M0)          r19.0<1>:ud   r23.0<1;0>:ud     r29.0<1;0>:ud     r103.0<0>:ud     // (s0|s1)&s2
        mul (8|M0)               r24.0<1>:f    r20.0<1;1,0>:f    8.507059e+37:f               {Compacted,I@7}
        bfn.0xE0 (8|M0)          r8.0<1>:ud    r30.0<1;0>:ud     r12.0<1;0>:ud     r103.0<0>:ud     // (s0|s1)&s2
        shr (8|M0)               r29.0<1>:ud   r16.0<1;1,0>:ud   12:w              
        shr (8|M0)               r40.0<1>:ud   r15.0<1;1,0>:ud   8:w              
        cmp (8|M0)    (eq)f0.1   null<1>:d     r4.0<1;1,0>:d     127:w              
        shl (8|M0)               r26.0<1>:d    r32.0<1;1,0>:d    22:w               {Compacted}
        mul (8|M0)               r38.0<1>:f    r34.0<1;1,0>:f    acc2.0<1;1,0>:f 
        mul (8|M0)               r10.0<1>:f    r10.0<1;1,0>:f    1.953125e-03:f               {Compacted}
        mul (8|M0)               r22.0<1>:f    r27.0<1;1,0>:f    acc2.0<1;1,0>:f 
        mul (8|M0)               r25.0<1>:f    r31.0<1;1,0>:f    8.507059e+37:f               {Compacted}
        shl (8|M0)               r2.0<1>:d     r17.0<1;1,0>:d    22:w               {Compacted}
        bfn.0xE0 (8|M0)          r39.0<1>:ud   r35.0<1;0>:ud     r28.0<1;0>:ud     r103.0<0>:ud     {I@7} // (s0|s1)&s2
        bfn.0xF8 (8|M0)          r37.0<1>:ud   r18.0<1;0>:ud     r103.3<0;0>:ud    r37.0<1>:ud      {I@7} // s0&s1|s2
        mul (8|M0)               r23.0<1>:f    r36.0<1;1,0>:f    8.507059e+37:f               {Compacted,I@7}
        shr (8|M0)               r20.0<1>:ud   r14.0<1;1,0>:ud   16:w               {F@6}
        shr (8|M0)               r12.0<1>:ud   r15.0<1;1,0>:ud   4:w              
        shl (8|M0)               r30.0<1>:d    r33.0<1;1,0>:d    22:w               {Compacted}
        and (8|M0)               r29.0<1>:d    r29.0<1;1,0>:d    15:w               {Compacted,I@7}
        shl (8|M0)               r32.0<1>:d    r32.0<1;1,0>:d    28:w               {Compacted}
        mul (8|M0)               r34.0<1>:f    r8.0<1;1,0>:f     8.507059e+37:f               {Compacted}
(f1.0)  mov (8|M0)               r10.0<1>:ud   r7.0<1;1,0>:ud                   {F@5}
        shl (8|M0)               r27.0<1>:d    r9.0<1;1,0>:d     22:w               {Compacted,F@4}
        shl (8|M0)               r17.0<1>:d    r17.0<1;1,0>:d    28:w               {Compacted}
        shl (8|M0)               r35.0<1>:d    r41.0<1;1,0>:d    22:w               {Compacted}
        mul (8|M0)               acc0.0<1>:f   r24.0<1;1,0>:f    acc2.0<1;1,0>:f 
        shl (8|M0)               r33.0<1>:d    r33.0<1;1,0>:d    28:w               {Compacted}
        shl (8|M0)               r7.0<1>:d     r21.0<1;1,0>:d    22:w               {Compacted}
        shl (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     28:w               {Compacted}
        shl (8|M0)               r41.0<1>:d    r41.0<1;1,0>:d    28:w               {Compacted}
        shr (8|M0)               r24.0<1>:ud   r15.0<1;1,0>:ud   24:w               {F@1}
        shl (8|M0)               r21.0<1>:d    r21.0<1;1,0>:d    28:w               {Compacted}
        and (8|M0)               r49.0<1>:d    r15.0<1;1,0>:d    15:w               {Compacted}
        and (8|M0)               r40.0<1>:d    r40.0<1;1,0>:d    15:w               {Compacted}
        mul (8|M0)               r28.0<1>:f    r19.0<1;1,0>:f    8.507059e+37:f               {Compacted}
        mul (8|M0)               r18.0<1>:f    r25.0<1;1,0>:f    acc2.0<1;1,0>:f 
        mul (8|M0)               r43.0<1>:f    r39.0<1;1,0>:f    8.507059e+37:f               {Compacted}
        and (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    15:w               {Compacted}
        and (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    15:w               {Compacted}
        bfn.0xE0 (8|M0)          r31.0<1>:ud   r26.0<1;0>:ud     r32.0<1;0>:ud     r103.0<0>:ud     // (s0|s1)&s2
        mul (8|M0)               r45.0<1>:f    r34.0<1;1,0>:f    acc2.0<1;1,0>:f 
        bfn.0xE0 (8|M0)          r42.0<1>:ud   r2.0<1;0>:ud      r17.0<1;0>:ud     r103.0<0>:ud     // (s0|s1)&s2
        bfn.0xE0 (8|M0)          r8.0<1>:ud    r30.0<1;0>:ud     r33.0<1;0>:ud     r103.0<0>:ud     // (s0|s1)&s2
        bfn.0xE0 (8|M0)          r4.0<1>:ud    r27.0<1;0>:ud     r9.0<1;0>:ud      r103.0<0>:ud     {I@7} // (s0|s1)&s2
        mul (8|M0)               r19.0<1>:f    r37.0<1;1,0>:f    8.507059e+37:f               {Compacted}
        and (8|M0)               r25.0<1>:d    r15.0<1;1,0>:d    -2147483648:d               {F@4}
        shl (8|M0)               r34.0<1>:d    r24.0<1;1,0>:d    22:w               {Compacted,A@2}
        shr (8|M0)               r17.0<1>:ud   r15.0<1;1,0>:ud   20:w              
        shr (8|M0)               r2.0<1>:ud    r15.0<1;1,0>:ud   6:w              
        bfn.0xE0 (8|M0)          r33.0<1>:ud   r7.0<1;0>:ud      r21.0<1;0>:ud     r103.0<0>:ud     // (s0|s1)&s2
        bfn.0xE0 (8|M0)          r27.0<1>:ud   r35.0<1;0>:ud     r41.0<1;0>:ud     r103.0<0>:ud     // (s0|s1)&s2
        shl (8|M0)               r24.0<1>:d    r24.0<1;1,0>:d    28:w               {Compacted}
        shl (8|M0)               r7.0<1>:d     r29.0<1;1,0>:d    22:w               {Compacted}
        shr (8|M0)               r41.0<1>:ud   r15.0<1;1,0>:ud   16:w              
        shl (8|M0)               r29.0<1>:d    r29.0<1;1,0>:d    28:w               {Compacted}
        mul (8|M0)               r44.0<1>:f    r23.0<1;1,0>:f    acc2.0<1;1,0>:f 
        mul (8|M0)               r39.0<1>:f    r43.0<1;1,0>:f    acc2.0<1;1,0>:f 
        shl (8|M0)               r46.0<1>:d    r20.0<1;1,0>:d    22:w               {Compacted}
        shl (8|M0)               r26.0<1>:d    r40.0<1;1,0>:d    22:w               {Compacted}
        shr (8|M0)               r32.0<1>:ud   r16.0<1;1,0>:ud   8:w              
(~f0.1) sel (8|M0)               acc3.0<1>:f   r10.0<1;1,0>:f    qnan(0x3FFFFF):f              
        mul (8|M0)               r47.0<1>:f    r4.0<1;1,0>:f     8.507059e+37:f               {Compacted}
        mul (8|M0)               r48.0<1>:f    r19.0<1;1,0>:f    acc2.0<1;1,0>:f  {F@5}
        and (8|M0)               r17.0<1>:d    r17.0<1;1,0>:d    15:w               {Compacted,I@7}
        bfn.0xF8 (8|M0)          r25.0<1>:ud   r2.0<1;0>:ud      r103.3<0;0>:ud    r25.0<1>:ud      {I@7} // s0&s1|s2
        mul (8|M0)               r35.0<1>:f    r33.0<1;1,0>:f    8.507059e+37:f               {Compacted,A@7}
        and (8|M0)               r41.0<1>:d    r41.0<1;1,0>:d    15:w               {Compacted,I@7}
        mul (8|M0)               r23.0<1>:f    r31.0<1;1,0>:f    8.507059e+37:f               {Compacted}
        shl (8|M0)               r43.0<1>:d    r49.0<1;1,0>:d    22:w               {Compacted,F@6}
        shl (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    28:w               {Compacted}
        shl (8|M0)               r40.0<1>:d    r40.0<1;1,0>:d    28:w               {Compacted}
        shl (8|M0)               r10.0<1>:d    r12.0<1;1,0>:d    22:w               {Compacted,F@5}
        shr (8|M0)               r4.0<1>:ud    r16.0<1;1,0>:ud   4:w               {F@4}
        mul (8|M0)               r19.0<1>:f    r27.0<1;1,0>:f    8.507059e+37:f               {Compacted}
        bfn.0xE0 (8|M0)          r33.0<1>:ud   r7.0<1;0>:ud      r29.0<1;0>:ud     r103.0<0>:ud     {F@3} // (s0|s1)&s2
        mul (8|M0)               r31.0<1>:f    r8.0<1;1,0>:f     8.507059e+37:f               {Compacted}
        shl (8|M0)               r49.0<1>:d    r49.0<1;1,0>:d    28:w               {Compacted}
        shl (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    28:w               {Compacted}
        bfn.0xE0 (8|M0)          r27.0<1>:ud   r34.0<1;0>:ud     r24.0<1;0>:ud     r103.0<0>:ud     {F@2} // (s0|s1)&s2
        and (8|M0)               r29.0<1>:d    r16.0<1;1,0>:d    15:w               {Compacted}
        mul (8|M0)               r30.0<1>:f    r42.0<1;1,0>:f    8.507059e+37:f               {Compacted}
        mul (8|M0)               acc1.0<1>:f   r28.0<1;1,0>:f    acc2.0<1;1,0>:f 
        and (8|M0)               r32.0<1>:d    r32.0<1;1,0>:d    15:w               {Compacted}
        mul (8|M0)               r21.0<1>:f    r23.0<1;1,0>:f    acc2.0<1;1,0>:f 
        and (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     15:w               {Compacted,I@7}
        mul (8|M0)               r50.0<1>:f    r31.0<1;1,0>:f    acc3.0<1;1,0>:f  {F@4}
        bfn.0xE0 (8|M0)          r2.0<1>:ud    r10.0<1;0>:ud     r12.0<1;0>:ud     r103.0<0>:ud     {I@5} // (s0|s1)&s2
        mul (8|M0)               r42.0<1>:f    r47.0<1;1,0>:f    acc2.0<1;1,0>:f 
        bfn.0xE0 (8|M0)          r28.0<1>:ud   r26.0<1;0>:ud     r40.0<1;0>:ud     r103.0<0>:ud     {F@4} // (s0|s1)&s2
        shl (8|M0)               r23.0<1>:d    r17.0<1;1,0>:d    22:w               {Compacted,F@3}
        bfn.0xE0 (8|M0)          r31.0<1>:ud   r43.0<1;0>:ud     r49.0<1;0>:ud     r103.0<0>:ud     {F@2} // (s0|s1)&s2
        shr (8|M0)               r12.0<1>:ud   r16.0<1;1,0>:ud   20:w              
        shl (8|M0)               r47.0<1>:d    r41.0<1;1,0>:d    22:w               {Compacted,F@1}
        bfn.0xE0 (8|M0)          r26.0<1>:ud   r46.0<1;0>:ud     r20.0<1;0>:ud     r103.0<0>:ud     // (s0|s1)&s2
        shl (8|M0)               r17.0<1>:d    r17.0<1;1,0>:d    28:w               {Compacted}
        shl (8|M0)               r43.0<1>:d    r29.0<1;1,0>:d    22:w               {Compacted,I@7}
        shl (8|M0)               r41.0<1>:d    r41.0<1;1,0>:d    28:w               {Compacted}
        mul (8|M0)               r20.0<1>:f    r25.0<1;1,0>:f    8.507059e+37:f               {Compacted,I@4}
        shl (8|M0)               r29.0<1>:d    r29.0<1;1,0>:d    28:w               {Compacted}
        mul (8|M0)               r25.0<1>:f    r27.0<1;1,0>:f    8.507059e+37:f               {Compacted}
        mul (8|M0)               r8.0<1>:f     r30.0<1;1,0>:f    acc2.0<1;1,0>:f 
        mul (8|M0)               r40.0<1>:f    r28.0<1;1,0>:f    8.507059e+37:f               {Compacted}
        and (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    15:w               {Compacted}
        mul (8|M0)               r10.0<1>:f    r26.0<1;1,0>:f    8.507059e+37:f               {Compacted}
        bfn.0xE0 (8|M0)          r24.0<1>:ud   r23.0<1;0>:ud     r17.0<1;0>:ud     r103.0<0>:ud     {I@5} // (s0|s1)&s2
        shl (8|M0)               r30.0<1>:d    r32.0<1;1,0>:d    22:w               {Compacted,F@3}
        mul (8|M0)               r27.0<1>:f    r25.0<1;1,0>:f    acc3.0<1;1,0>:f 
        mul (8|M0)               r28.0<1>:f    r19.0<1;1,0>:f    acc2.0<1;1,0>:f 
        bfn.0xE0 (8|M0)          r23.0<1>:ud   r47.0<1;0>:ud     r41.0<1;0>:ud     r103.0<0>:ud     {I@5} // (s0|s1)&s2
        shl (8|M0)               r32.0<1>:d    r32.0<1;1,0>:d    28:w               {Compacted}
        bfn.0xE0 (8|M0)          r25.0<1>:ud   r43.0<1;0>:ud     r29.0<1;0>:ud     r103.0<0>:ud     {A@2} // (s0|s1)&s2
        shl (8|M0)               r19.0<1>:d    r4.0<1;1,0>:d     22:w               {Compacted,F@1}
        shl (8|M0)               r29.0<1>:d    r111.0<1;1,0>:d   4:w               {Compacted}
        shl (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     28:w               {Compacted}
        send.slm (8|M0)          r62      r29     null:0  0x0            0x02403500           {A@2,$7} // wr:1+0, rd:4; load.slm.d32x4.a32
        mul (8|M0)               r52.0<1>:f    r35.0<1;1,0>:f    acc2.0<1;1,0>:f 
        mul (8|M0)               r34.0<1>:f    r40.0<1;1,0>:f    acc3.0<1;1,0>:f 
        bfn.0xE0 (8|M0)          r26.0<1>:ud   r30.0<1;0>:ud     r32.0<1;0>:ud     r103.0<0>:ud     // (s0|s1)&s2
        mul (8|M0)               acc2.0<1>:f   r10.0<1;1,0>:f    acc2.0<1;1,0>:f 
        bfn.0xE0 (8|M0)          r30.0<1>:ud   r19.0<1;0>:ud     r4.0<1;0>:ud      r103.0<0>:ud     {I@2} // (s0|s1)&s2
        shl (8|M0)               r3.0<1>:d     r12.0<1;1,0>:d    22:w               {Compacted}
        mul (8|M0)               r10.0<1>:f    r23.0<1;1,0>:f    8.507059e+37:f               {Compacted}
        shl (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    28:w               {Compacted}
        mul (8|M0)               r46.0<1>:f    r2.0<1;1,0>:f     8.507059e+37:f               {Compacted}
        mul (8|M0)               r19.0<1>:f    r25.0<1;1,0>:f    8.507059e+37:f               {Compacted,I@3}
        mul (8|M0)               r41.0<1>:f    r10.0<1;1,0>:f    acc3.0<1;1,0>:f  {F@3}
        mul (8|M0)               r2.0<1>:f     r31.0<1;1,0>:f    8.507059e+37:f               {Compacted}
        bfn.0xE0 (8|M0)          r4.0<1>:ud    r3.0<1;0>:ud      r12.0<1;0>:ud     r103.0<0>:ud     {I@1} // (s0|s1)&s2
        add (8|M0)               r25.0<1>:d    r29.0<1;1,0>:d    5120:w               {F@3}
        add (8|M0)               r10.0<1>:d    r29.0<1;1,0>:d    3072:w               {F@2}
        mul (8|M0)               r31.0<1>:f    r30.0<1;1,0>:f    8.507059e+37:f               {Compacted}
        add (8|M0)               r3.0<1>:d     r29.0<1;1,0>:d    2048:w              
        add (8|M0)               r12.0<1>:d    r29.0<1;1,0>:d    4096:w              
        add (8|M0)               r30.0<1>:d    r29.0<1;1,0>:d    1024:w               {Compacted,F@1}
        shr (8|M0)               r49.0<1>:ud   r16.0<1;1,0>:ud   16:w              
        send.slm (8|M0)          r86      r25     null:0  0x0            0x02403500           {A@6,$11} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r78      r10     null:0  0x0            0x02403500           {A@5,$15} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r74      r3      null:0  0x0            0x02403500           {A@4,$2} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r82      r12     null:0  0x0            0x02403500           {A@3,$3} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r66      r30     null:0  0x0            0x02403500           {A@2,$4} // wr:1+0, rd:4; load.slm.d32x4.a32
        mul (8|M0)               r32.0<1>:f    r26.0<1;1,0>:f    8.507059e+37:f               {Compacted}
        and (8|M0)               r49.0<1>:d    r49.0<1;1,0>:d    15:w               {Compacted,I@1}
        mul (8|M0)               r35.0<1>:f    r33.0<1;1,0>:f    8.507059e+37:f               {Compacted}
        mul (8|M0)               r17.0<1>:f    r46.0<1;1,0>:f    acc3.0<1;1,0>:f 
        shl (8|M0)               r54.0<1>:d    r49.0<1;1,0>:d    22:w               {Compacted,I@1}
        mul (8|M0)               r46.0<1>:f    r32.0<1;1,0>:f    acc3.0<1;1,0>:f  {F@3}
        shl (8|M0)               r49.0<1>:d    r49.0<1;1,0>:d    28:w               {Compacted}
        mul (8|M0)               r32.0<1>:f    r11.0<1;1,0>:f    r65.0<1;1,0>:f   {Compacted,$7.dst}
        mul (8|M0)               r53.0<1>:f    r2.0<1;1,0>:f     acc3.0<1;1,0>:f 
        mul (8|M0)               r23.0<1>:f    r4.0<1;1,0>:f     8.507059e+37:f               {Compacted}
        mul (8|M0)               r33.0<1>:f    r35.0<1;1,0>:f    acc3.0<1;1,0>:f  {F@6}
        bfn.0xE0 (8|M0)          r2.0<1>:ud    r54.0<1;0>:ud     r49.0<1;0>:ud     r103.0<0>:ud     {A@1} // (s0|s1)&s2
        shr (8|M0)               r4.0<1>:ud    r16.0<1;1,0>:ud   24:w               {F@2}
        mad (8|M0)               r35.0<1>:f    r32.0<1;0>:f      r22.0<1;0>:f      r64.0<1>:f       {Compacted}
        mul (8|M0)               r7.0<1>:f     r20.0<1;1,0>:f    acc3.0<1;1,0>:f 
        mul (8|M0)               r25.0<1>:f    r11.0<1;1,0>:f    r89.0<1;1,0>:f   {Compacted,$11.dst}
        mul (8|M0)               r10.0<1>:f    r11.0<1;1,0>:f    r81.0<1;1,0>:f   {Compacted,$15.dst}
        mul (8|M0)               r3.0<1>:f     r11.0<1;1,0>:f    r77.0<1;1,0>:f   {Compacted,$2.dst}
        mul (8|M0)               r12.0<1>:f    r11.0<1;1,0>:f    r85.0<1;1,0>:f   {Compacted,$3.dst}
        mul (8|M0)               r47.0<1>:f    r11.0<1;1,0>:f    r69.0<1;1,0>:f   {Compacted,$4.dst}
        mul (8|M0)               r26.0<1>:f    r2.0<1;1,0>:f     8.507059e+37:f               {Compacted,I@2}
        shl (8|M0)               r43.0<1>:d    r4.0<1;1,0>:d     22:w               {Compacted,I@1}
        mul (8|M0)               r20.0<1>:f    r24.0<1;1,0>:f    8.507059e+37:f               {Compacted}
        mad (8|M0)               r2.0<1>:f     r35.0<1;0>:f      acc0.0<1;0>:f     r63.0<1>:f       {Compacted,F@7}
        shl (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     28:w               {Compacted}
        mul (8|M0)               r56.0<1>:f    r31.0<1;1,0>:f    acc3.0<1;1,0>:f 
        and (8|M0)               r49.0<1>:d    r16.0<1;1,0>:d    -2147483648:d              
        mul (8|M0)               r24.0<1>:f    r20.0<1;1,0>:f    acc3.0<1;1,0>:f  {F@3}
        mad (8|M0)               r31.0<1>:f    r2.0<1;0>:f       acc1.0<1;0>:f     r62.0<1>:f       {Compacted,F@3}
        bfn.0xE0 (8|M0)          r32.0<1>:ud   r43.0<1;0>:ud     r4.0<1;0>:ud      r103.0<0>:ud     {I@2} // (s0|s1)&s2
        mul (8|M0)               r20.0<1>:f    r19.0<1;1,0>:f    acc3.0<1;1,0>:f 
        shr (8|M0)               r19.0<1>:ud   r16.0<1;1,0>:ud   6:w               {F@1}
        mad (8|M0)               r14.0<1>:f    r47.0<1;0>:f      r22.0<1;0>:f      r68.0<1>:f       {Compacted}
        mad (8|M0)               r2.0<1>:f     r3.0<1;0>:f       r22.0<1;0>:f      r76.0<1>:f       {Compacted}
        mad (8|M0)               r16.0<1>:f    r10.0<1;0>:f      r22.0<1;0>:f      r80.0<1>:f       {Compacted,I@1}
        mad (8|M0)               r35.0<1>:f    r12.0<1;0>:f      r22.0<1;0>:f      r84.0<1>:f       {Compacted}
        mad (8|M0)               r15.0<1>:f    r25.0<1;0>:f      r22.0<1;0>:f      r88.0<1>:f       {Compacted}
        bfn.0xF8 (8|M0)          r49.0<1>:ud   r19.0<1;0>:ud     r103.3<0;0>:ud    r49.0<1>:ud      // s0&s1|s2
        mul (8|M0)               r19.0<1>:f    r32.0<1;1,0>:f    8.507059e+37:f               {Compacted,I@1}
        mad (8|M0)               r51.0<1>:f    r14.0<1;0>:f      acc0.0<1;0>:f     r67.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r54.0<1>:f    r2.0<1;0>:f       acc0.0<1;0>:f     r75.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r55.0<1>:f    r16.0<1;0>:f      acc0.0<1;0>:f     r79.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r4.0<1>:f     r35.0<1;0>:f      acc0.0<1;0>:f     r83.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r43.0<1>:f    r15.0<1;0>:f      acc0.0<1;0>:f     r87.0<1>:f       {Compacted,F@6}
        mul (8|M0)               r47.0<1>:f    r19.0<1;1,0>:f    acc3.0<1;1,0>:f  {F@6}
        mad (8|M0)               r3.0<1>:f     r51.0<1;0>:f      acc1.0<1;0>:f     r66.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r10.0<1>:f    r54.0<1;0>:f      acc1.0<1;0>:f     r74.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r12.0<1>:f    r55.0<1;0>:f      acc1.0<1;0>:f     r78.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r25.0<1>:f    r4.0<1;0>:f       acc1.0<1;0>:f     r82.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r32.0<1>:f    r43.0<1;0>:f      acc1.0<1;0>:f     r86.0<1>:f       {Compacted,F@6}
        add (8|M0)               r19.0<1>:d    r29.0<1;1,0>:d    128:w               {Compacted,F@6}
        add (8|M0)               r51.0<1>:d    r29.0<1;1,0>:d    6144:w               {F@5}
        add (8|M0)               r4.0<1>:d     r29.0<1;1,0>:d    7168:w               {F@2}
        send.slm (8|M0)          r58      r19     null:0  0x0            0x02403500           {A@3,$7} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r62      r51     null:0  0x0            0x02403500           {A@2,$11} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r66      r4      null:0  0x0            0x02403500           {A@1,$15} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r14.0<1>:f    r3.0<1;1,0>:f     0.0:f               {Compacted}
        add (8|M0)               r2.0<1>:f     r10.0<1;1,0>:f    0.0:f               {Compacted}
        add (8|M0)               r16.0<1>:f    r12.0<1;1,0>:f    0.0:f               {Compacted}
        add (8|M0)               r3.0<1>:d     r29.0<1;1,0>:d    1152:w               {Compacted,F@3}
        add (8|M0)               r10.0<1>:d    r29.0<1;1,0>:d    2176:w               {F@2}
        add (8|M0)               r12.0<1>:d    r29.0<1;1,0>:d    3200:w               {F@1}
        send.slm (8|M0)          r70      r3      null:0  0x0            0x02403500           {A@3,$2} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r74      r10     null:0  0x0            0x02403500           {A@2,$3} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r82      r12     null:0  0x0            0x02403500           {A@1,$4} // wr:1+0, rd:4; load.slm.d32x4.a32
        mul (8|M0)               r13.0<1>:f    r49.0<1;1,0>:f    8.507059e+37:f               {Compacted}
        add (8|M0)               r30.0<1>:f    r31.0<1;1,0>:f    0.0:f               {Compacted}
        mul (8|M0)               r43.0<1>:f    r38.0<1;1,0>:f    r61.0<1;1,0>:f   {Compacted,$7.dst}
        mul (8|M0)               r19.0<1>:f    r11.0<1;1,0>:f    r65.0<1;1,0>:f   {Compacted,$11.dst}
        mul (8|M0)               r31.0<1>:f    r13.0<1;1,0>:f    acc3.0<1;1,0>:f  {F@4}
        mul (8|M0)               r13.0<1>:f    r23.0<1;1,0>:f    acc3.0<1;1,0>:f 
        mul (8|M0)               r23.0<1>:f    r11.0<1;1,0>:f    r69.0<1;1,0>:f   {Compacted,$15.dst}
        add (8|M0)               r15.0<1>:f    r32.0<1;1,0>:f    0.0:f               {Compacted}
        mul (8|M0)               acc3.0<1>:f   r26.0<1;1,0>:f    acc3.0<1;1,0>:f 
        mad (8|M0)               r32.0<1>:f    r43.0<1;0>:f      r18.0<1;0>:f      r60.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r26.0<1>:f    r19.0<1;0>:f      r22.0<1;0>:f      r64.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r4.0<1>:f     r23.0<1;0>:f      r22.0<1;0>:f      r68.0<1>:f       {Compacted,F@5}
        mul (8|M0)               r54.0<1>:f    r38.0<1;1,0>:f    r73.0<1;1,0>:f   {Compacted,$2.dst}
        mul (8|M0)               r55.0<1>:f    r38.0<1;1,0>:f    r77.0<1;1,0>:f   {Compacted,$3.dst}
        mul (8|M0)               r43.0<1>:f    r38.0<1;1,0>:f    r85.0<1;1,0>:f   {Compacted,$4.dst}
        mad (8|M0)               r9.0<1>:f     r32.0<1;0>:f      r45.0<1;0>:f      r59.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r3.0<1>:f     r26.0<1;0>:f      acc0.0<1;0>:f     r63.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r10.0<1>:f    r4.0<1;0>:f       acc0.0<1;0>:f     r67.0<1>:f       {Compacted,F@6}
        add (8|M0)               r35.0<1>:f    r25.0<1;1,0>:f    0.0:f               {Compacted}
        mad (8|M0)               r12.0<1>:f    r54.0<1;0>:f      r18.0<1;0>:f      r72.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r32.0<1>:f    r55.0<1;0>:f      r18.0<1;0>:f      r76.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r11.0<1>:f    r43.0<1;0>:f      r18.0<1;0>:f      r84.0<1>:f       {Compacted,F@7}
        mad (8|M0)               acc0.0<1>:f   r9.0<1;0>:f       r21.0<1;0>:f      r58.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r9.0<1>:f     r3.0<1;0>:f       acc1.0<1;0>:f     r62.0<1>:f       {Compacted,F@7}
        mad (8|M0)               acc1.0<1>:f   r10.0<1;0>:f      acc1.0<1;0>:f     r66.0<1>:f       {Compacted,F@7}
        add (8|M0)               r10.0<1>:d    r29.0<1;1,0>:d    256:w               {Compacted,F@1}
        add (8|M0)               r51.0<1>:f    r30.0<1;1,0>:f    acc0.0<1;1,0>:f 
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          r58      r10     null:0  0x0            0x02403500           {$7} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r57.0<1>:f    acc1.0<1;1,0>:f   0.0:f               {Compacted}
        mad (8|M0)               acc1.0<1>:f   r12.0<1;0>:f      r45.0<1;0>:f      r71.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r32.0<1;0>:f      r45.0<1;0>:f      r75.0<1>:f       {Compacted}
        mad (8|M0)               r25.0<1>:f    r11.0<1;0>:f      r45.0<1;0>:f      r83.0<1>:f       {Compacted}
        add (8|M0)               r30.0<1>:f    r9.0<1;1,0>:f     0.0:f               {Compacted}
        add (8|M0)               r19.0<1>:d    r29.0<1;1,0>:d    7296:w              
        add (8|M0)               r12.0<1>:d    r29.0<1;1,0>:d    4224:w               {F@4}
        add (8|M0)               r11.0<1>:d    r29.0<1;1,0>:d    5248:w               {F@2}
        add (8|M0)               r9.0<1>:d     r29.0<1;1,0>:d    6272:w               {F@1}
        send.slm (8|M0)          r62      r12     null:0  0x0            0x02403500           {A@3,$11} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r66      r11     null:0  0x0            0x02403500           {A@2,$15} // wr:1+0, rd:4; load.slm.d32x4.a32
        mad (8|M0)               r26.0<1>:f    acc1.0<1;0>:f     r21.0<1;0>:f      r70.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r21.0<1;0>:f      r74.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   r25.0<1;0>:f      r21.0<1;0>:f      r82.0<1>:f       {Compacted}
        send.slm (8|M0)          r70      r9      null:0  0x0            0x02403500           {A@1,$2} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r74      r19     null:0  0x0            0x02403500           {A@2,$3} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r43.0<1>:f    r2.0<1;1,0>:f     acc0.0<1;1,0>:f 
        add (8|M0)               r2.0<1>:d     r29.0<1;1,0>:d    1280:w               {Compacted,F@1}
        add (8|M0)               r4.0<1>:d     r29.0<1;1,0>:d    2304:w              
        send.slm (8|M0)          r78      r2      null:0  0x0            0x02403500           {A@2,$4} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r82      r4      null:0  0x0            0x02403500           {A@1,$5} // wr:1+0, rd:4; load.slm.d32x4.a32
        mul (8|M0)               acc0.0<1>:f   r44.0<1;1,0>:f    r61.0<1;1,0>:f   {Compacted,$7.dst}
        add (8|M0)               r54.0<1>:f    r14.0<1;1,0>:f    r26.0<1;1,0>:f   {Compacted}
        add (8|M0)               r3.0<1>:f     r16.0<1;1,0>:f    acc1.0<1;1,0>:f 
        mul (8|M0)               r23.0<1>:f    r38.0<1;1,0>:f    r69.0<1;1,0>:f   {Compacted,$15.dst}
        mul (8|M0)               r25.0<1>:f    r38.0<1;1,0>:f    r73.0<1;1,0>:f   {Compacted,$2.dst}
        sync.nop                             null                             {Compacted,$3.dst}
        mul (8|M0)               r12.0<1>:f    r38.0<1;1,0>:f    r77.0<1;1,0>:f   {Compacted,$11.src}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r39.0<1;0>:f      r60.0<1>:f      
        mul (8|M0)               acc1.0<1>:f   r38.0<1;1,0>:f    r65.0<1;1,0>:f   {Compacted,$11.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r8.0<1;0>:f       r59.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r18.0<1;0>:f      r64.0<1>:f      
        mad (8|M0)               r19.0<1>:f    r23.0<1;0>:f      r18.0<1;0>:f      r68.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r26.0<1>:f    r25.0<1;0>:f      r18.0<1;0>:f      r72.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r22.0<1>:f    r12.0<1;0>:f      r18.0<1;0>:f      r76.0<1>:f       {Compacted,F@7}
        mul (8|M0)               r2.0<1>:f     r44.0<1;1,0>:f    r81.0<1;1,0>:f   {Compacted,$4.dst}
        mul (8|M0)               r4.0<1>:f     r44.0<1;1,0>:f    r85.0<1;1,0>:f   {Compacted,$5.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r28.0<1;0>:f      r58.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r45.0<1;0>:f      r63.0<1>:f      
        mad (8|M0)               r36.0<1>:f    r19.0<1;0>:f      r45.0<1;0>:f      r67.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r55.0<1>:f    r26.0<1;0>:f      r45.0<1;0>:f      r71.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r37.0<1>:f    r22.0<1;0>:f      r45.0<1;0>:f      r75.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r10.0<1>:f    r2.0<1;0>:f       r39.0<1;0>:f      r80.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r38.0<1>:f    r4.0<1;0>:f       r39.0<1;0>:f      r84.0<1>:f       {Compacted,F@7}
        add (8|M0)               r32.0<1>:f    r51.0<1;1,0>:f    acc0.0<1;1,0>:f 
        add (8|M0)               r45.0<1>:d    r29.0<1;1,0>:d    384:w               {Compacted,F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r21.0<1;0>:f      r62.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   r36.0<1;0>:f      r21.0<1;0>:f      r66.0<1>:f       {Compacted}
        mad (8|M0)               r12.0<1>:f    r55.0<1;0>:f      r21.0<1;0>:f      r70.0<1>:f       {Compacted}
        mad (8|M0)               r11.0<1>:f    r37.0<1;0>:f      r21.0<1;0>:f      r74.0<1>:f       {Compacted}
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          r58      r45     null:0  0x0            0x02403500           {$7} // wr:1+0, rd:4; load.slm.d32x4.a32
        mad (8|M0)               r18.0<1>:f    r10.0<1;0>:f      r8.0<1;0>:f       r79.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r25.0<1>:f    r38.0<1;0>:f      r8.0<1;0>:f       r83.0<1>:f       {Compacted,F@7}
        add (8|M0)               r21.0<1>:d    r29.0<1;1,0>:d    4352:w               {F@3}
        add (8|M0)               r9.0<1>:f     r35.0<1;1,0>:f    acc1.0<1;1,0>:f 
        add (8|M0)               r19.0<1>:f    r15.0<1;1,0>:f    acc0.0<1;1,0>:f 
        add (8|M0)               r26.0<1>:f    r30.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted}
        add (8|M0)               r10.0<1>:d    r29.0<1;1,0>:d    3328:w               {F@5}
        add (8|M0)               r16.0<1>:d    r29.0<1;1,0>:d    5376:w              
        add (8|M0)               r15.0<1>:d    r29.0<1;1,0>:d    6400:w               {F@2}
        add (8|M0)               r12.0<1>:d    r29.0<1;1,0>:d    7424:w               {F@1}
        send.slm (8|M0)          r70      r21     null:0  0x0            0x02403500           {A@5,$11} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r66      r10     null:0  0x0            0x02403500           {A@4,$15} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r86      r12     null:0  0x0            0x02403500           {A@1,$2} // wr:1+0, rd:4; load.slm.d32x4.a32
        mad (8|M0)               acc1.0<1>:f   r18.0<1;0>:f      r28.0<1;0>:f      r78.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r25.0<1;0>:f      r28.0<1;0>:f      r82.0<1>:f       {Compacted}
        send.slm (8|M0)          r78      r16     null:0  0x0            0x02403500           {A@2,$3} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r82      r15     null:0  0x0            0x02403500           {A@1,$4} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r14.0<1>:f    r54.0<1;1,0>:f    acc1.0<1;1,0>:f 
        add (8|M0)               r2.0<1>:d     r29.0<1;1,0>:d    1408:w               {Compacted}
        add (8|M0)               r22.0<1>:f    r57.0<1;1,0>:f    r11.0<1;1,0>:f   {Compacted}
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          r62      r2      null:0  0x0            0x02403500           {$8} // wr:1+0, rd:4; load.slm.d32x4.a32
        mul (8|M0)               acc1.0<1>:f   r48.0<1;1,0>:f    r61.0<1;1,0>:f   {Compacted,$7.dst}
        add (8|M0)               r36.0<1>:f    r43.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mul (8|M0)               r25.0<1>:f    r44.0<1;1,0>:f    r73.0<1;1,0>:f   {Compacted,$11.dst}
        mul (8|M0)               r23.0<1>:f    r44.0<1;1,0>:f    r69.0<1;1,0>:f   {Compacted,$15.dst}
        mul (8|M0)               r10.0<1>:f    r44.0<1;1,0>:f    r89.0<1;1,0>:f   {Compacted,$2.dst}
        mul (8|M0)               r30.0<1>:f    r44.0<1;1,0>:f    r81.0<1;1,0>:f   {Compacted,$3.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r42.0<1;0>:f      r60.0<1>:f      
        mul (8|M0)               acc0.0<1>:f   r44.0<1;1,0>:f    r85.0<1;1,0>:f   {Compacted,$4.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r52.0<1;0>:f      r59.0<1>:f      
        mad (8|M0)               r16.0<1>:f    r23.0<1;0>:f      r39.0<1;0>:f      r68.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r15.0<1>:f    r25.0<1;0>:f      r39.0<1;0>:f      r72.0<1>:f       {Compacted}
        mad (8|M0)               r37.0<1>:f    r30.0<1;0>:f      r39.0<1;0>:f      r80.0<1>:f       {Compacted,F@6}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r39.0<1;0>:f      r84.0<1>:f      
        mad (8|M0)               r12.0<1>:f    r10.0<1;0>:f      r39.0<1;0>:f      r88.0<1>:f       {Compacted}
        mul (8|M0)               r4.0<1>:f     r48.0<1;1,0>:f    r65.0<1;1,0>:f   {Compacted,$8.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     acc2.0<1;0>:f     r58.0<1>:f      
        mad (8|M0)               r38.0<1>:f    r16.0<1;0>:f      r8.0<1;0>:f       r67.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r43.0<1>:f    r15.0<1;0>:f      r8.0<1;0>:f       r71.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r51.0<1>:f    r37.0<1;0>:f      r8.0<1;0>:f       r79.0<1>:f       {Compacted,F@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r8.0<1;0>:f       r83.0<1>:f      
        mad (8|M0)               r18.0<1>:f    r12.0<1;0>:f      r8.0<1;0>:f       r87.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r23.0<1>:f    r4.0<1;0>:f       r42.0<1;0>:f      r64.0<1>:f       {Compacted,F@7}
        add (8|M0)               r2.0<1>:f     r32.0<1;1,0>:f    acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   r38.0<1;0>:f      r28.0<1;0>:f      r66.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r30.0<1>:f    r43.0<1;0>:f      r28.0<1;0>:f      r70.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r35.0<1>:f    r51.0<1;0>:f      r28.0<1;0>:f      r78.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r10.0<1>:f    acc0.0<1;0>:f     r28.0<1;0>:f      r82.0<1>:f      
        mad (8|M0)               r21.0<1>:f    r18.0<1;0>:f      r28.0<1;0>:f      r86.0<1>:f       {Compacted,F@7}
        add (8|M0)               r38.0<1>:d    r29.0<1;1,0>:d    512:w               {Compacted,F@5}
        add (8|M0)               r39.0<1>:d    r29.0<1;1,0>:d    2432:w              
        send.slm (8|M0)          r58      r38     null:0  0x0            0x02403500           {A@2,$7} // wr:1+0, rd:4; load.slm.d32x4.a32
        mad (8|M0)               acc0.0<1>:f   r23.0<1;0>:f      r52.0<1;0>:f      r63.0<1>:f       {Compacted}
        add (8|M0)               r18.0<1>:d    r29.0<1;1,0>:d    3456:w               {F@2}
        add (8|M0)               r16.0<1>:f    r3.0<1;1,0>:f     acc1.0<1;1,0>:f 
        add (8|M0)               r15.0<1>:f    r9.0<1;1,0>:f     r30.0<1;1,0>:f   {Compacted}
        add (8|M0)               r37.0<1>:f    r19.0<1;1,0>:f    r35.0<1;1,0>:f   {Compacted}
        add (8|M0)               r23.0<1>:d    r29.0<1;1,0>:d    4480:w               {F@4}
        add (8|M0)               r3.0<1>:d     r29.0<1;1,0>:d    5504:w               {F@3}
        add (8|M0)               r9.0<1>:d     r29.0<1;1,0>:d    6528:w               {F@2}
        add (8|M0)               r19.0<1>:d    r29.0<1;1,0>:d    7552:w               {F@1}
        send.slm (8|M0)          r66      r39     null:0  0x0            0x02403500           {A@6,$11} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r70      r23     null:0  0x0            0x02403500           {A@4,$15} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r82      r3      null:0  0x0            0x02403500           {A@3,$2} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r90      r9      null:0  0x0            0x02403500           {A@2,$3} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r94      r19     null:0  0x0            0x02403500           {A@1,$4} // wr:1+0, rd:4; load.slm.d32x4.a32
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc2.0<1;0>:f     r62.0<1>:f      
        send.slm (8|M0)          r62      r18     null:0  0x0            0x02403500           {A@1,$9} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r12.0<1>:f    r14.0<1;1,0>:f    acc0.0<1;1,0>:f 
        add (8|M0)               r4.0<1>:d     r29.0<1;1,0>:d    1536:w               {Compacted}
        add (8|M0)               r11.0<1>:f    r26.0<1;1,0>:f    r10.0<1;1,0>:f   {Compacted}
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          r74      r4      null:0  0x0            0x02403500           {$10} // wr:1+0, rd:4; load.slm.d32x4.a32
        mul (8|M0)               acc1.0<1>:f   r50.0<1;1,0>:f    r61.0<1;1,0>:f   {Compacted,$7.dst}
        add (8|M0)               r8.0<1>:f     r22.0<1;1,0>:f    r21.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r28.0<1>:f    r48.0<1;1,0>:f    r85.0<1;1,0>:f   {Compacted,$2.dst}
        mul (8|M0)               r26.0<1>:f    r48.0<1;1,0>:f    r73.0<1;1,0>:f   {Compacted,$15.dst}
        sync.nop                             null                             {Compacted,$9.src}
        mul (8|M0)               r18.0<1>:f    r48.0<1;1,0>:f    r93.0<1;1,0>:f   {Compacted,$3.dst}
        mul (8|M0)               r23.0<1>:f    r48.0<1;1,0>:f    r97.0<1;1,0>:f   {Compacted,$4.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r34.0<1;0>:f      r60.0<1>:f      
        mul (8|M0)               acc0.0<1>:f   r48.0<1;1,0>:f    r69.0<1;1,0>:f   {Compacted,$11.dst}
        mul (8|M0)               r25.0<1>:f    r48.0<1;1,0>:f    r65.0<1;1,0>:f   {Compacted,$9.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r17.0<1;0>:f      r59.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r42.0<1;0>:f      r68.0<1>:f      
        mad (8|M0)               r19.0<1>:f    r25.0<1;0>:f      r42.0<1;0>:f      r64.0<1>:f       {Compacted,F@3}
        mad (8|M0)               r10.0<1>:f    r26.0<1;0>:f      r42.0<1;0>:f      r72.0<1>:f       {Compacted}
        mad (8|M0)               r30.0<1>:f    r28.0<1;0>:f      r42.0<1;0>:f      r84.0<1>:f       {Compacted}
        mad (8|M0)               r4.0<1>:f     r18.0<1;0>:f      r42.0<1;0>:f      r92.0<1>:f       {Compacted,$10.src}
        mad (8|M0)               r14.0<1>:f    r23.0<1;0>:f      r42.0<1;0>:f      r96.0<1>:f       {Compacted}
        mul (8|M0)               r35.0<1>:f    r50.0<1;1,0>:f    r77.0<1;1,0>:f   {Compacted,$10.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r53.0<1;0>:f      r58.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r52.0<1;0>:f      r67.0<1>:f      
        mad (8|M0)               r39.0<1>:f    r19.0<1;0>:f      r52.0<1;0>:f      r63.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r43.0<1>:f    r10.0<1;0>:f      r52.0<1;0>:f      r71.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r21.0<1>:f    r30.0<1;0>:f      r52.0<1;0>:f      r83.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r22.0<1>:f    r4.0<1;0>:f       r52.0<1;0>:f      r91.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r25.0<1>:f    r14.0<1;0>:f      r52.0<1;0>:f      r95.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r26.0<1>:f    r35.0<1;0>:f      r34.0<1;0>:f      r76.0<1>:f       {Compacted,F@7}
        add (8|M0)               r32.0<1>:f    r2.0<1;1,0>:f     acc1.0<1;1,0>:f 
        mad (8|M0)               r28.0<1>:f    acc0.0<1;0>:f     acc2.0<1;0>:f     r66.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   r39.0<1;0>:f      acc2.0<1;0>:f     r62.0<1>:f       {Compacted,F@7}
        mad (8|M0)               acc0.0<1>:f   r43.0<1;0>:f      acc2.0<1;0>:f     r70.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r2.0<1>:f     r21.0<1;0>:f      acc2.0<1;0>:f     r82.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r3.0<1>:f     r22.0<1;0>:f      acc2.0<1;0>:f     r90.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r9.0<1>:f     r25.0<1;0>:f      acc2.0<1;0>:f     r94.0<1>:f       {Compacted,F@7}
        add (8|M0)               r21.0<1>:d    r29.0<1;1,0>:d    640:w               {Compacted,F@3}
        mad (8|M0)               acc2.0<1>:f   r26.0<1;0>:f      r17.0<1;0>:f      r75.0<1>:f       {Compacted}
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          r66      r21     null:0  0x0            0x02403500           {$7} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r22.0<1>:d    r29.0<1;1,0>:d    2560:w               {F@3}
        add (8|M0)               r25.0<1>:d    r29.0<1;1,0>:d    3584:w               {F@2}
        add (8|M0)               r30.0<1>:f    r16.0<1;1,0>:f    acc1.0<1;1,0>:f 
        add (8|M0)               r4.0<1>:f     r15.0<1;1,0>:f    acc0.0<1;1,0>:f 
        add (8|M0)               r14.0<1>:f    r37.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted}
        add (8|M0)               r26.0<1>:d    r29.0<1;1,0>:d    4608:w               {F@4}
        add (8|M0)               r16.0<1>:d    r29.0<1;1,0>:d    5632:w               {F@3}
        add (8|M0)               r15.0<1>:d    r29.0<1;1,0>:d    6656:w               {F@2}
        add (8|M0)               r2.0<1>:d     r29.0<1;1,0>:d    7680:w               {F@1}
        send.slm (8|M0)          r58      r22     null:0  0x0            0x02403500           {A@6,$11} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r62      r25     null:0  0x0            0x02403500           {A@5,$15} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r78      r16     null:0  0x0            0x02403500           {A@3,$2} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r90      r15     null:0  0x0            0x02403500           {A@2,$3} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r94      r2      null:0  0x0            0x02403500           {A@1,$4} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r35.0<1>:f    r11.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted}
        add (8|M0)               r38.0<1>:f    r8.0<1;1,0>:f     r9.0<1;1,0>:f    {Compacted}
        mad (8|M0)               r39.0<1>:f    acc2.0<1;0>:f     r53.0<1;0>:f      r74.0<1>:f      
        sync.nop                             null                             {$12.dst}
        send.slm (8|M0)          r74      r26     null:0  0x0            0x02403500           {A@1,$12} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r3.0<1>:d     r29.0<1;1,0>:d    1664:w               {Compacted}
        add (8|M0)               r8.0<1>:d     r29.0<1;1,0>:d    2688:w              
        send.slm (8|M0)          r70      r3      null:0  0x0            0x02403500           {A@2,$6} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r82      r8      null:0  0x0            0x02403500           {A@1,$14} // wr:1+0, rd:4; load.slm.d32x4.a32
        mul (8|M0)               acc1.0<1>:f   r7.0<1;1,0>:f     r69.0<1;1,0>:f   {Compacted,$7.dst}
        mul (8|M0)               r18.0<1>:f    r50.0<1;1,0>:f    r61.0<1;1,0>:f   {Compacted,$11.dst}
        mul (8|M0)               r19.0<1>:f    r50.0<1;1,0>:f    r65.0<1;1,0>:f   {Compacted,$15.dst}
        mul (8|M0)               r22.0<1>:f    r50.0<1;1,0>:f    r81.0<1;1,0>:f   {Compacted,$2.dst}
        mul (8|M0)               r16.0<1>:f    r50.0<1;1,0>:f    r93.0<1;1,0>:f   {Compacted,$3.dst}
        mul (8|M0)               r15.0<1>:f    r50.0<1;1,0>:f    r97.0<1;1,0>:f   {Compacted,$4.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r27.0<1;0>:f      r68.0<1>:f      
        mul (8|M0)               acc0.0<1>:f   r50.0<1;1,0>:f    r77.0<1;1,0>:f   {Compacted,$12.dst}
        add (8|M0)               r10.0<1>:f    r36.0<1;1,0>:f    r28.0<1;1,0>:f   {Compacted}
        add (8|M0)               r42.0<1>:f    r12.0<1;1,0>:f    r39.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r26.0<1>:f    r7.0<1;1,0>:f     r73.0<1;1,0>:f   {Compacted,$6.dst}
        mul (8|M0)               r36.0<1>:f    r7.0<1;1,0>:f     r85.0<1;1,0>:f   {Compacted,$14.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r24.0<1;0>:f      r67.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   r18.0<1;0>:f      r34.0<1;0>:f      r60.0<1>:f       {Compacted}
        mad (8|M0)               r11.0<1>:f    r19.0<1;0>:f      r34.0<1;0>:f      r64.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r34.0<1;0>:f      r76.0<1>:f      
        mad (8|M0)               r3.0<1>:f     r22.0<1;0>:f      r34.0<1;0>:f      r80.0<1>:f       {Compacted}
        mad (8|M0)               r8.0<1>:f     r16.0<1;0>:f      r34.0<1;0>:f      r92.0<1>:f       {Compacted}
        mad (8|M0)               r9.0<1>:f     r15.0<1;0>:f      r34.0<1;0>:f      r96.0<1>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r41.0<1;0>:f      r66.0<1>:f      
        mad (8|M0)               r22.0<1>:f    r26.0<1;0>:f      r27.0<1;0>:f      r72.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r40.0<1>:f    r36.0<1;0>:f      r27.0<1;0>:f      r84.0<1>:f       {Compacted,F@7}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r17.0<1;0>:f      r59.0<1>:f      
        mad (8|M0)               r39.0<1>:f    r11.0<1;0>:f      r17.0<1;0>:f      r63.0<1>:f       {Compacted,F@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r17.0<1;0>:f      r75.0<1>:f      
        mad (8|M0)               r18.0<1>:f    r3.0<1;0>:f       r17.0<1;0>:f      r79.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r19.0<1>:f    r8.0<1;0>:f       r17.0<1;0>:f      r91.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r21.0<1>:f    r9.0<1;0>:f       r17.0<1;0>:f      r95.0<1>:f       {Compacted,F@7}
        add (8|M0)               r25.0<1>:f    r32.0<1;1,0>:f    acc1.0<1;1,0>:f 
        mad (8|M0)               r23.0<1>:f    r22.0<1;0>:f      r24.0<1;0>:f      r71.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r3.0<1>:f     r40.0<1;0>:f      r24.0<1;0>:f      r83.0<1>:f       {Compacted,F@7}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r53.0<1;0>:f      r58.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   r39.0<1;0>:f      r53.0<1;0>:f      r62.0<1>:f       {Compacted,F@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r53.0<1;0>:f      r74.0<1>:f      
        mad (8|M0)               r32.0<1>:f    r18.0<1;0>:f      r53.0<1;0>:f      r78.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r28.0<1>:f    r19.0<1;0>:f      r53.0<1;0>:f      r90.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r11.0<1>:f    r21.0<1;0>:f      r53.0<1;0>:f      r94.0<1>:f       {Compacted,F@7}
        add (8|M0)               r22.0<1>:d    r29.0<1;1,0>:d    768:w               {Compacted,F@7}
        add (8|M0)               r8.0<1>:f     r10.0<1;1,0>:f    acc2.0<1;1,0>:f 
        send.slm (8|M0)          r62      r22     null:0  0x0            0x02403500           {A@1,$7} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r9.0<1>:f     r30.0<1;1,0>:f    acc1.0<1;1,0>:f 
        add (8|M0)               r17.0<1>:f    r4.0<1;1,0>:f     acc0.0<1;1,0>:f 
        add (8|M0)               r26.0<1>:f    r14.0<1;1,0>:f    r32.0<1;1,0>:f   {Compacted,F@6}
        add (8|M0)               r10.0<1>:d    r29.0<1;1,0>:d    3712:w               {F@4}
        add (8|M0)               r15.0<1>:d    r29.0<1;1,0>:d    7808:w              
        add (8|M0)               r2.0<1>:d     r29.0<1;1,0>:d    4736:w              
        add (8|M0)               r4.0<1>:d     r29.0<1;1,0>:d    5760:w               {F@2}
        add (8|M0)               r14.0<1>:d    r29.0<1;1,0>:d    6784:w               {F@1}
        send.slm (8|M0)          r50      r10     null:0  0x0            0x02403500           {A@5,$11} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r66      r2      null:0  0x0            0x02403500           {A@3,$15} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r78      r14     null:0  0x0            0x02403500           {A@1,$2} // wr:1+0, rd:4; load.slm.d32x4.a32
        mad (8|M0)               acc1.0<1>:f   r23.0<1;0>:f      r41.0<1;0>:f      r70.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r3.0<1;0>:f       r41.0<1;0>:f      r82.0<1>:f       {Compacted}
        send.slm (8|M0)          r70      r4      null:0  0x0            0x02403500           {A@2,$3} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r82      r15     null:0  0x0            0x02403500           {A@1,$4} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r36.0<1>:f    r38.0<1;1,0>:f    r11.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   r33.0<1;1,0>:f    r65.0<1;1,0>:f   {Compacted,$7.dst}
        add (8|M0)               r16.0<1>:d    r29.0<1;1,0>:d    4864:w              
        add (8|M0)               r3.0<1>:d     r29.0<1;1,0>:d    1792:w               {Compacted}
        add (8|M0)               r19.0<1>:f    r42.0<1;1,0>:f    acc1.0<1;1,0>:f 
        add (8|M0)               r21.0<1>:f    r8.0<1;1,0>:f     acc0.0<1;1,0>:f 
        add (8|M0)               r12.0<1>:d    r29.0<1;1,0>:d    3840:w              
        add (8|M0)               r8.0<1>:d     r29.0<1;1,0>:d    2816:w               {F@1}
        sync.nop                             null                             {Compacted,$3.src}
        mul (8|M0)               r4.0<1>:f     r7.0<1;1,0>:f     r53.0<1;1,0>:f   {Compacted,$11.dst}
        mul (8|M0)               r10.0<1>:f    r7.0<1;1,0>:f     r69.0<1;1,0>:f   {Compacted,$15.dst}
        mul (8|M0)               r22.0<1>:f    r7.0<1;1,0>:f     r81.0<1;1,0>:f   {Compacted,$2.dst}
        mul (8|M0)               r14.0<1>:f    r7.0<1;1,0>:f     r73.0<1;1,0>:f   {Compacted,$3.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r46.0<1;0>:f      r64.0<1>:f      
        mul (8|M0)               r23.0<1>:f    r7.0<1;1,0>:f     r85.0<1;1,0>:f   {Compacted,$4.dst}
        sync.nop                             null                             {Compacted,I@4}
        send.slm (8|M0)          r98      r16     null:0  0x0            0x02403500           {$7} // wr:1+0, rd:4; load.slm.d32x4.a32
        sync.nop                             null                             {Compacted,I@3}
        send.slm (8|M0)          r42      r3      null:0  0x0            0x02403500           {$11} // wr:1+0, rd:4; load.slm.d32x4.a32
        sync.nop                             null                             {Compacted,I@2}
        send.slm (8|M0)          r94      r12     null:0  0x0            0x02403500           {$15} // wr:1+0, rd:4; load.slm.d32x4.a32
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          r74      r8      null:0  0x0            0x02403500           {$2} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r34.0<1>:f    r35.0<1;1,0>:f    r28.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r56.0<1;0>:f      r63.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   r4.0<1;0>:f       r27.0<1;0>:f      r52.0<1>:f       {Compacted,F@7}
        mad (8|M0)               acc0.0<1>:f   r10.0<1;0>:f      r27.0<1;0>:f      r68.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r30.0<1>:f    r14.0<1;0>:f      r27.0<1;0>:f      r72.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r3.0<1>:f     r22.0<1;0>:f      r27.0<1;0>:f      r80.0<1>:f       {Compacted,$11.src}
        sync.nop                             null                             {Compacted,$2.src}
        mad (8|M0)               r8.0<1>:f     r23.0<1;0>:f      r27.0<1;0>:f      r84.0<1>:f       {Compacted,F@7}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r20.0<1;0>:f      r62.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r24.0<1;0>:f      r51.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r24.0<1;0>:f      r67.0<1>:f      
        mad (8|M0)               r2.0<1>:f     r30.0<1;0>:f      r24.0<1;0>:f      r71.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r4.0<1>:f     r3.0<1;0>:f       r24.0<1;0>:f      r79.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r10.0<1>:f    r8.0<1;0>:f       r24.0<1;0>:f      r83.0<1>:f       {Compacted,F@6}
        add (8|M0)               r12.0<1>:f    r25.0<1;1,0>:f    acc2.0<1;1,0>:f  {$15.src}
        mad (8|M0)               r25.0<1>:f    acc1.0<1;0>:f     r41.0<1;0>:f      r50.0<1>:f      
        mad (8|M0)               r27.0<1>:f    acc0.0<1;0>:f     r41.0<1;0>:f      r66.0<1>:f      
        mad (8|M0)               r35.0<1>:f    r2.0<1;0>:f       r41.0<1;0>:f      r70.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r11.0<1>:f    r4.0<1;0>:f       r41.0<1;0>:f      r78.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r28.0<1>:f    r10.0<1;0>:f      r41.0<1;0>:f      r82.0<1>:f       {Compacted,F@6}
        mul (8|M0)               r37.0<1>:f    r33.0<1;1,0>:f    r101.0<1;1,0>:f  {Compacted,$7.dst}
        mul (8|M0)               acc1.0<1>:f   r33.0<1;1,0>:f    r45.0<1;1,0>:f   {Compacted,$11.dst}
        mul (8|M0)               acc2.0<1>:f   r33.0<1;1,0>:f    r97.0<1;1,0>:f   {Compacted,$15.dst}
        mul (8|M0)               acc0.0<1>:f   r33.0<1;1,0>:f    r77.0<1;1,0>:f   {Compacted,$2.dst}
        add (8|M0)               r24.0<1>:f    r17.0<1;1,0>:f    r27.0<1;1,0>:f   {Compacted,F@7}
        add (8|M0)               r17.0<1>:d    r29.0<1;1,0>:d    896:w               {Compacted,F@1}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r46.0<1;0>:f      r44.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r46.0<1;0>:f      r76.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r46.0<1;0>:f      r96.0<1>:f      
        mad (8|M0)               r23.0<1>:f    r37.0<1;0>:f      r46.0<1;0>:f      r100.0<1>:f      {Compacted}
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          r38      r17     null:0  0x0            0x02403500           {$3} // wr:1+0, rd:4; load.slm.d32x4.a32
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r56.0<1;0>:f      r43.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r56.0<1;0>:f      r75.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r56.0<1;0>:f      r95.0<1>:f      
        mad (8|M0)               r16.0<1>:f    r23.0<1;0>:f      r56.0<1;0>:f      r99.0<1>:f       {Compacted,F@4}
        add (8|M0)               r7.0<1>:f     r34.0<1;1,0>:f    r11.0<1;1,0>:f   {Compacted}
        add (8|M0)               r18.0<1>:f    r9.0<1;1,0>:f     r25.0<1;1,0>:f   {Compacted}
        add (8|M0)               r32.0<1>:f    r26.0<1;1,0>:f    r35.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r20.0<1;0>:f      r42.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r20.0<1;0>:f      r74.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r20.0<1;0>:f      r94.0<1>:f      
        mad (8|M0)               r14.0<1>:f    r16.0<1;0>:f      r20.0<1;0>:f      r98.0<1>:f       {Compacted,F@7}
        add (8|M0)               r11.0<1>:d    r29.0<1;1,0>:d    5888:w               {F@7}
        add (8|M0)               r25.0<1>:d    r29.0<1;1,0>:d    6912:w               {F@6}
        add (8|M0)               r26.0<1>:d    r29.0<1;1,0>:d    7936:w               {F@5}
        send.slm (8|M0)          r42      r11     null:0  0x0            0x02403500           {A@3,$4} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r62      r25     null:0  0x0            0x02403500           {A@2,$7} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r66      r26     null:0  0x0            0x02403500           {A@1,$11} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r3.0<1>:d     r29.0<1;1,0>:d    2944:w              
        add (8|M0)               r8.0<1>:d     r29.0<1;1,0>:d    4992:w              
        add (8|M0)               r16.0<1>:d    r29.0<1;1,0>:d    8064:w               {F@1}
        add (8|M0)               r22.0<1>:f    r19.0<1;1,0>:f    acc1.0<1;1,0>:f 
        add (8|M0)               r15.0<1>:f    r21.0<1;1,0>:f    acc0.0<1;1,0>:f 
        add (8|M0)               r23.0<1>:f    r18.0<1;1,0>:f    acc2.0<1;1,0>:f 
        add (8|M0)               r9.0<1>:f     r24.0<1;1,0>:f    r14.0<1;1,0>:f   {Compacted}
        add (8|M0)               r2.0<1>:d     r29.0<1;1,0>:d    1920:w               {Compacted}
        add (8|M0)               r4.0<1>:d     r29.0<1;1,0>:d    3968:w              
        add (8|M0)               r10.0<1>:d    r29.0<1;1,0>:d    6016:w              
        add (8|M0)               r14.0<1>:d    r29.0<1;1,0>:d    7040:w               {F@1}
        mul (8|M0)               acc1.0<1>:f   r31.0<1;1,0>:f    r41.0<1;1,0>:f   {Compacted,$3.dst}
        send.slm (8|M0)          r70      r3      null:0  0x0            0x02403500           {A@7,$15} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r86      r8      null:0  0x0            0x02403500           {A@6,$2} // wr:1+0, rd:4; load.slm.d32x4.a32
        sync.nop                             null                             {Compacted,I@5}
        send.slm (8|M0)          r98      r16     null:0  0x0            0x02403500           {$3} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r58      r2      null:0  0x0            0x02403500           {A@4,$0} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r74      r4      null:0  0x0            0x02403500           {A@3,$13} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r90      r10     null:0  0x0            0x02403500           {A@2,$5} // wr:1+0, rd:4; load.slm.d32x4.a32
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          r94      r14     null:0  0x0            0x02403500           {$8} // wr:1+0, rd:4; load.slm.d32x4.a32
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r47.0<1;0>:f      r40.0<1>:f      
        mul (8|M0)               r19.0<1>:f    r33.0<1;1,0>:f    r65.0<1;1,0>:f   {Compacted,$7.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r13.0<1;0>:f      r39.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r33.0<1;1,0>:f    r45.0<1;1,0>:f   {Compacted,$4.dst}
        mul (8|M0)               acc0.0<1>:f   r33.0<1;1,0>:f    r69.0<1;1,0>:f   {Compacted,$11.dst}
        mad (8|M0)               r24.0<1>:f    acc1.0<1;0>:f     acc3.0<1;0>:f     r38.0<1>:f      
(W)     mov (8|M0)               r25.0<1>:ud   0x0:ud                             
        sync.nop                             null                             {Compacted,$5.src}
        mul (8|M0)               r10.0<1>:f    r31.0<1;1,0>:f    r73.0<1;1,0>:f   {Compacted,$15.dst}
        sync.nop                             null                             {Compacted,$3.src}
        mul (8|M0)               r16.0<1>:f    r31.0<1;1,0>:f    r89.0<1;1,0>:f   {Compacted,$2.dst}
        mul (8|M0)               r27.0<1>:f    r31.0<1;1,0>:f    r101.0<1;1,0>:f  {Compacted,$3.dst}
        mul (8|M0)               r8.0<1>:f     r31.0<1;1,0>:f    r61.0<1;1,0>:f   {Compacted,$0.dst}
        sync.nop                             null                             {Compacted,$8.src}
        mul (8|M0)               r14.0<1>:f    r31.0<1;1,0>:f    r77.0<1;1,0>:f   {Compacted,$13.dst}
        mul (8|M0)               r17.0<1>:f    r31.0<1;1,0>:f    r93.0<1;1,0>:f   {Compacted,$5.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r46.0<1;0>:f      r44.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   r19.0<1;0>:f      r46.0<1;0>:f      r64.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r46.0<1;0>:f      r68.0<1>:f      
        mul (8|M0)               r26.0<1>:f    r31.0<1;1,0>:f    r97.0<1;1,0>:f   {Compacted,$8.dst}
        add (8|M0)               r25.0<1>:f    r12.0<1;1,0>:f    r24.0<1;1,0>:f   {Compacted,A@1}
        add (8|M0)               r37.0<1>:f    r36.0<1;1,0>:f    r28.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r56.0<1;0>:f      r43.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r56.0<1;0>:f      r63.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r56.0<1;0>:f      r67.0<1>:f      
        mad (8|M0)               r19.0<1>:f    r8.0<1;0>:f       r47.0<1;0>:f      r60.0<1>:f       {Compacted}
        mad (8|M0)               r21.0<1>:f    r10.0<1;0>:f      r47.0<1;0>:f      r72.0<1>:f       {Compacted}
        mad (8|M0)               r29.0<1>:f    r14.0<1;0>:f      r47.0<1;0>:f      r76.0<1>:f       {Compacted}
        mad (8|M0)               r30.0<1>:f    r16.0<1;0>:f      r47.0<1;0>:f      r88.0<1>:f       {Compacted}
        mad (8|M0)               r33.0<1>:f    r17.0<1;0>:f      r47.0<1;0>:f      r92.0<1>:f       {Compacted}
        mad (8|M0)               r34.0<1>:f    r26.0<1;0>:f      r47.0<1;0>:f      r96.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r36.0<1>:f    r27.0<1;0>:f      r47.0<1;0>:f      r100.0<1>:f      {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r20.0<1;0>:f      r42.0<1>:f
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r20.0<1;0>:f      r62.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r20.0<1;0>:f      r66.0<1>:f      
        mad (8|M0)               r4.0<1>:f     r19.0<1;0>:f      r13.0<1;0>:f      r59.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r8.0<1>:f     r21.0<1;0>:f      r13.0<1;0>:f      r71.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r24.0<1>:f    r29.0<1;0>:f      r13.0<1;0>:f      r75.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r10.0<1>:f    r30.0<1;0>:f      r13.0<1;0>:f      r87.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r14.0<1>:f    r33.0<1;0>:f      r13.0<1;0>:f      r91.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r16.0<1>:f    r34.0<1;0>:f      r13.0<1;0>:f      r95.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r17.0<1>:f    r36.0<1;0>:f      r13.0<1;0>:f      r99.0<1>:f       {Compacted,F@7}
        add (8|M0)               r27.0<1>:f    r32.0<1;1,0>:f    acc2.0<1;1,0>:f
        add (8|M0)               r11.0<1>:f    r7.0<1;1,0>:f     acc1.0<1;1,0>:f 
        add (8|M0)               r18.0<1>:f    r37.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (8|M0)               r19.0<1>:f    r4.0<1;0>:f       acc3.0<1;0>:f     r58.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r20.0<1>:f    r8.0<1;0>:f       acc3.0<1;0>:f     r70.0<1>:f       {Compacted,F@7}
        mad (8|M0)               acc1.0<1>:f   r24.0<1;0>:f      acc3.0<1;0>:f     r74.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r28.0<1>:f    r10.0<1;0>:f      acc3.0<1;0>:f     r86.0<1>:f       {Compacted,F@7}
        mad (8|M0)               acc0.0<1>:f   r14.0<1;0>:f      acc3.0<1;0>:f     r90.0<1>:f       {Compacted,F@7}
        mad (8|M0)               acc2.0<1>:f   r16.0<1;0>:f      acc3.0<1;0>:f     r94.0<1>:f       {Compacted,F@7}
        mad (8|M0)               acc3.0<1>:f   r17.0<1;0>:f      acc3.0<1;0>:f     r98.0<1>:f       {Compacted,F@7}
        add (8|M0)               r19.0<1>:f    r22.0<1;1,0>:f    r19.0<1;1,0>:f   {Compacted,F@7}
        add (8|M0)               r17.0<1>:f    r15.0<1;1,0>:f    r20.0<1;1,0>:f   {Compacted,F@7}
        add (8|M0)               r16.0<1>:f    r23.0<1;1,0>:f    acc1.0<1;1,0>:f  {F@7}
        add (8|M0)               r14.0<1>:f    r27.0<1;1,0>:f    acc0.0<1;1,0>:f  {F@6}
        add (8|M0)               r12.0<1>:f    r11.0<1;1,0>:f    acc2.0<1;1,0>:f  {F@6}
        add (8|M0)               r15.0<1>:f    r9.0<1;1,0>:f     r28.0<1;1,0>:f   {Compacted,F@7}
        add (8|M0)               r11.0<1>:f    r18.0<1;1,0>:f    acc3.0<1;1,0>:f  {F@7}
// The eight head sums reduced together and stored at once. Per head, lanes l0..l7: a = lanes 0-3 + lanes 4-7,
// c = a0 + a2, a1 + a3, sum = c0 + c1, then / 16 (the order of the shipped halving). Heads 0..7 in r25, r19, r17, r16,
// r15, r14, r12, r11. Lane moves are integer moves, the adds take aligned sources.
(W)     mov (4|M0)               r2.0<1>:ud    r25.0<1;1,0>:ud                  {A@1}
(W)     mov (4|M0)               r2.4<1>:ud    r19.0<1;1,0>:ud
(W)     mov (4|M0)               r9.0<1>:ud    r25.4<1;1,0>:ud
(W)     mov (4|M0)               r9.4<1>:ud    r19.4<1;1,0>:ud
(W)     add (8|M0)               r2.0<1>:f     r2.0<1;1,0>:f     r9.0<1;1,0>:f    {I@1}
(W)     mov (4|M0)               r3.0<1>:ud    r17.0<1;1,0>:ud
(W)     mov (4|M0)               r3.4<1>:ud    r16.0<1;1,0>:ud
(W)     mov (4|M0)               r13.0<1>:ud   r17.4<1;1,0>:ud
(W)     mov (4|M0)               r13.4<1>:ud   r16.4<1;1,0>:ud
(W)     add (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     r13.0<1;1,0>:f   {I@1}
(W)     mov (4|M0)               r7.0<1>:ud    r15.0<1;1,0>:ud
(W)     mov (4|M0)               r7.4<1>:ud    r14.0<1;1,0>:ud
(W)     mov (4|M0)               r26.0<1>:ud   r15.4<1;1,0>:ud
(W)     mov (4|M0)               r26.4<1>:ud   r14.4<1;1,0>:ud
(W)     add (8|M0)               r7.0<1>:f     r7.0<1;1,0>:f     r26.0<1;1,0>:f   {I@1}
(W)     mov (4|M0)               r8.0<1>:ud    r12.0<1;1,0>:ud
(W)     mov (4|M0)               r8.4<1>:ud    r11.0<1;1,0>:ud
(W)     mov (4|M0)               r27.0<1>:ud   r12.4<1;1,0>:ud
(W)     mov (4|M0)               r27.4<1>:ud   r11.4<1;1,0>:ud
(W)     add (8|M0)               r8.0<1>:f     r8.0<1;1,0>:f     r27.0<1;1,0>:f   {I@1}
// r2, r3 = a of heads 0-3, r7, r8 = a of heads 4-7. Then c0 and c1 of each head side by side.
(W)     mov (8|M0)               r9.0<1>:ud    r2.0<4;2,1>:ud                   {F@1}
(W)     mov (8|M0)               r10.0<1>:ud   r2.2<4;2,1>:ud
(W)     add (8|M0)               r9.0<1>:f     r9.0<1;1,0>:f     r10.0<1;1,0>:f   {I@1}
(W)     mov (8|M0)               r10.0<1>:ud   r7.0<4;2,1>:ud                   {F@1}
(W)     mov (8|M0)               r13.0<1>:ud   r7.2<4;2,1>:ud
(W)     add (8|M0)               r10.0<1>:f    r10.0<1;1,0>:f    r13.0<1;1,0>:f   {I@1}
(W)     mov (8|M0)               r2.0<1>:ud    r9.0<2;1,0>:ud                   {F@1}
(W)     mov (8|M0)               r3.0<1>:ud    r9.1<2;1,0>:ud
(W)     add (8|M0)               r2.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     mul (8|M0)               r2.0<1>:f     r2.0<1;1,0>:f     0.0625:f         {F@1}
(W)     shl (1|M0)               r3.0<1>:d     r103.1<0;1,0>:d   5:w              {F@2}
(W)     add (1|M0)               r3.0<1>:d     r3.0<0;1,0>:d     8192:w           {I@1}
(W)     send.slm (1|M0)          null     r3      r2:1    0x0            0x0200C504           {A@1,$1} // wr:1+1, rd:0; store.slm.d32x8t.a32
(W)     jmpi                                 L12416
(~f0.1) goto (8|M0)                          L11056                  L11056
L11008:
(W)     shl (1|M0)               r2.1<1>:d     r103.1<0;1,0>:d   5:w               {Compacted}
(W)     mul (1|M0)               r2.0<1>:f     r5.0<0;1,0>:f     0.0625:f               {Compacted,F@3}
(W)     add (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     8192:w               {I@1}
(W)     send.slm (1|M0)          null     r3      r2:1    0x0            0x02008504           {A@1,$7} // wr:1+1, rd:0; store.slm.d32x1t.a32
L11056:
        join (8|M0)                          L12488                                
L11072:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$7.src}
        mov (8|M0)               r2.0<1>:ud    r19.0<1;1,0>:ud                 
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r4.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r4.4<1>:f     r4.0<0;1,0>:f     r4.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r4.5<1>:f     r4.1<0;1,0>:f     r4.3<0;1,0>:f   
(W)     add (1|M0)               r5.0<1>:f     r4.4<0;1,0>:f     r4.5<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L11248                  L11248                
L11200:
(W)     shl (1|M0)               r2.1<1>:d     r103.1<0;1,0>:d   5:w               {Compacted}
(W)     mul (1|M0)               r2.0<1>:f     r5.0<0;1,0>:f     0.0625:f               {Compacted,F@1}
(W)     add (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     8196:w               {I@1}
(W)     send.slm (1|M0)          null     r3      r2:1    0x0            0x02008504           {A@1,$11} // wr:1+1, rd:0; store.slm.d32x1t.a32
L11248:
        join (8|M0)                          L12488                                
L11264:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$11.src}
        mov (8|M0)               r2.0<1>:ud    r17.0<1;1,0>:ud                 
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r4.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r4.4<1>:f     r4.0<0;1,0>:f     r4.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r4.5<1>:f     r4.1<0;1,0>:f     r4.3<0;1,0>:f   
(W)     add (1|M0)               r5.0<1>:f     r4.4<0;1,0>:f     r4.5<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L11440                  L11440                
L11392:
(W)     shl (1|M0)               r2.1<1>:d     r103.1<0;1,0>:d   5:w               {Compacted}
(W)     mul (1|M0)               r2.0<1>:f     r5.0<0;1,0>:f     0.0625:f               {Compacted,F@1}
(W)     add (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     8200:w               {I@1}
(W)     send.slm (1|M0)          null     r3      r2:1    0x0            0x02008504           {A@1,$15} // wr:1+1, rd:0; store.slm.d32x1t.a32
L11440:
        join (8|M0)                          L12488                                
L11456:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$15.src}
        mov (8|M0)               r2.0<1>:ud    r16.0<1;1,0>:ud                 
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r4.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r4.4<1>:f     r4.0<0;1,0>:f     r4.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r4.5<1>:f     r4.1<0;1,0>:f     r4.3<0;1,0>:f   
(W)     add (1|M0)               r5.0<1>:f     r4.4<0;1,0>:f     r4.5<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L11632                  L11632                
L11584:
(W)     shl (1|M0)               r2.1<1>:d     r103.1<0;1,0>:d   5:w               {Compacted}
(W)     mul (1|M0)               r2.0<1>:f     r5.0<0;1,0>:f     0.0625:f               {Compacted,F@1}
(W)     add (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     8204:w               {I@1}
(W)     send.slm (1|M0)          null     r3      r2:1    0x0            0x02008504           {A@1,$2} // wr:1+1, rd:0; store.slm.d32x1t.a32
L11632:
        join (8|M0)                          L12488                                
L11648:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$2.src}
        mov (8|M0)               r2.0<1>:ud    r15.0<1;1,0>:ud                 
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r4.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r4.4<1>:f     r4.0<0;1,0>:f     r4.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r4.5<1>:f     r4.1<0;1,0>:f     r4.3<0;1,0>:f   
(W)     add (1|M0)               r5.0<1>:f     r4.4<0;1,0>:f     r4.5<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L11824                  L11824                
L11776:
(W)     shl (1|M0)               r2.1<1>:d     r103.1<0;1,0>:d   5:w               {Compacted}
(W)     mul (1|M0)               r2.0<1>:f     r5.0<0;1,0>:f     0.0625:f               {Compacted,F@1}
(W)     add (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     8208:w               {I@1}
(W)     send.slm (1|M0)          null     r3      r2:1    0x0            0x02008504           {A@1,$3} // wr:1+1, rd:0; store.slm.d32x1t.a32
L11824:
        join (8|M0)                          L12488                                
L11840:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$3.src}
        mov (8|M0)               r2.0<1>:ud    r14.0<1;1,0>:ud                 
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r4.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r4.4<1>:f     r4.0<0;1,0>:f     r4.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r4.5<1>:f     r4.1<0;1,0>:f     r4.3<0;1,0>:f   
(W)     add (1|M0)               r5.0<1>:f     r4.4<0;1,0>:f     r4.5<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L12016                  L12016                
L11968:
(W)     shl (1|M0)               r2.1<1>:d     r103.1<0;1,0>:d   5:w               {Compacted}
(W)     mul (1|M0)               r2.0<1>:f     r5.0<0;1,0>:f     0.0625:f               {Compacted,F@1}
(W)     add (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     8212:w               {I@1}
(W)     send.slm (1|M0)          null     r3      r2:1    0x0            0x02008504           {A@1,$4} // wr:1+1, rd:0; store.slm.d32x1t.a32
L12016:
        join (8|M0)                          L12488                                
L12032:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$4.src}
        mov (8|M0)               r2.0<1>:ud    r12.0<1;1,0>:ud                 
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r4.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r4.4<1>:f     r4.0<0;1,0>:f     r4.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r4.5<1>:f     r4.1<0;1,0>:f     r4.3<0;1,0>:f   
(W)     add (1|M0)               r5.0<1>:f     r4.4<0;1,0>:f     r4.5<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L12208                  L12208                
L12160:
(W)     shl (1|M0)               r2.1<1>:d     r103.1<0;1,0>:d   5:w               {Compacted}
(W)     mul (1|M0)               r2.0<1>:f     r5.0<0;1,0>:f     0.0625:f               {Compacted,F@1}
(W)     add (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     8216:w               {I@1}
(W)     send.slm (1|M0)          null     r3      r2:1    0x0            0x02008504           {A@1,$9} // wr:1+1, rd:0; store.slm.d32x1t.a32
L12208:
        join (8|M0)                          L12488                                
L12224:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$9.src}
        mov (8|M0)               r2.0<1>:ud    r11.0<1;1,0>:ud                 
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r4.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r4.4<1>:f     r4.0<0;1,0>:f     r4.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r4.5<1>:f     r4.1<0;1,0>:f     r4.3<0;1,0>:f   
(W)     add (1|M0)               r5.0<1>:f     r4.4<0;1,0>:f     r4.5<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L12400                  L12400                
L12352:
(W)     shl (1|M0)               r2.1<1>:d     r103.1<0;1,0>:d   5:w               {Compacted}
(W)     mul (1|M0)               r2.0<1>:f     r5.0<0;1,0>:f     0.0625:f               {Compacted,F@1}
(W)     add (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     8220:w               {I@1}
(W)     send.slm (1|M0)          null     r3      r2:1    0x0            0x02008504           {A@1,$1} // wr:1+1, rd:0; store.slm.d32x1t.a32
L12400:
        join (8|M0)                          L12488                                
L12416:
(W)     add (1|M0)               r5.0<1>:d     r103.1<0;1,0>:d   16:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r5.0<0;1,0>:ud    r103.2<0;1,0>:ud {I@1}
(~f0.1) goto (8|M0)                          L12488                  L12488                
L12456:
(W)     mov (1|M0)               r103.1<1>:d   r5.0<0;1,0>:d                   
(W)     jmpi                                 L2616                                
L12488:
        join (8|M0)                          L14928                                
L12504:
        sync.nop                             null                             {$12.dst}
        sync.allrd                           ($1,$2,$3,$4,$7,$9,$11,$15)
(W)     send.slm (1|M0)          r2       r102    null:0  0x0            0x0210001F           {$10} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$0.src}
(W)     mov (2|M0)               r3.10<1>:ub   r102.11<0;1,0>:ub                {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$10.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$12} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     cmp (8|M0)    (lt)f0.0   null<1>:uw    r112.28<0;1,0>:ub  0x8:uw            
(~f0.0) goto (8|M0)                          L13784                  L13784                
L12640:
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r103.7<0;1,0>:ud  r111.0<1;1,0>:ud
(f0.1)  goto (8|M0)                          L12712                  L12712                
L12672:
        sync.allrd                           ($6,$9)                
        mov (8|M0)               r10.0<1>:f    -inf:f                               {Compacted,$5.src}
        goto (8|M0)                          L12712                  L12920                
L12712:
        join (8|M0)                          L12920                                
L12728:
        mov (8|M0)               r118.0<1>:d   r111.0<1;1,0>:d                 
        sync.allrd                           ($6,$9)                
        mov (8|M0)               r10.0<1>:f    -inf:f                               {Compacted,$5.src}
L12768:
        shl (8|M0)               r2.0<1>:d     r118.0<1;1,0>:d   5:w               {Compacted,I@1}
(W)     shl (1|M0)               r3.0<1>:d     r103.5<0;1,0>:d   2:w               {Compacted,$12.src}
        or (8|M0)                acc0.0<1>:d   r2.0<1;1,0>:d     r3.0<0;1,0>:d    {I@1}
        add (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   8192:w              
        send.slm (8|M0)          r4       r2      null:0  0x0            0x02100500           {A@1,$6} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r2.0<1>:d     r118.0<1;1,0>:d   8:w               {Compacted,$6.src}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r2.0<1;1,0>:ud    r103.2<0;1,0>:ud {I@1}
        sync.nop                             null                             {Compacted,$6.dst}
        sel (8|M0)    (ge)f0.0   r10.0<1>:f    r10.0<1;1,0>:f    r4.0<1;1,0>:f    {Compacted,F@1}
(~f1.1) goto (8|M0)                          L12920                  L12920                
L12888:
        mov (8|M0)               r118.0<1>:d   r2.0<1;1,0>:d                   
(W)     jmpi                                 L12768                                
L12920:
        join (8|M0)                          L13784                                
L12936:
(W)     shl (1|M0)               r2.0<2>:b     r102.8<0;1,0>:b   2:w              
(W)     mov (8|M0)               r3.0<1>:f     -inf:f                               {Compacted,$12.src}
        mov (8|M0)               r3.0<1>:f     r10.0<1;1,0>:f                   {Compacted,F@2}
(W)     mov (1|M0)               r103.1<1>:d   r2.0<0;1,0>:ub                   {I@1}
        sync.nop                             null                             {Compacted,$8.src}
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {F@1}
        sync.nop                             null                             {Compacted,$10.src}
(W)     or (1|M0)                r12.0<1>:d    r103.1<0;1,0>:d   10240:w               {I@2}
        sync.allrd                           ($5,$6)                
(W)     sel (4|M0)    (ge)f0.0   r7.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@2}
        sync.nop                             null                             {Compacted,I@1}
(W)     send.slm (1|M0)          r11      r12     null:0  0x0            0x02108500           {$14} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (2|M0)               r5.0<1>:ud    r7.2<1;1,0>:ud                   {F@1}
(W)     sel (2|M0)    (ge)f0.0   r8.0<1>:f     r7.0<1;1,0>:f     r5.0<1;1,0>:f    {I@1}
        sync.nop                             null                             {Compacted,$9.src}
(W)     sel (1|M0)    (ge)f0.0   r9.0<1>:f     r8.0<0;1,0>:f     r8.1<0;1,0>:f    {F@1}
        sync.nop                             null                             {Compacted,$14.dst}
(W)     sel (1|M0)    (ge)f0.0   r10.0<1>:f    r11.0<0;1,0>:f    r9.0<0;1,0>:f    {F@1}
(f0.1)  goto (8|M0)                          L13208                  L13208                
L13184:
        mov (8|M0)               r8.0<1>:f     0.0:f                               {Compacted}
        goto (8|M0)                          L13208                  L13472                
L13208:
        join (8|M0)                          L13472                                
L13224:
        mov (8|M0)               r119.0<1>:d   r111.0<1;1,0>:d                 
        mov (8|M0)               r8.0<1>:f     0.0:f                               {Compacted}
L13248:
        sync.nop                             null                             {Compacted,$0.src}
        shl (8|M0)               r2.0<1>:d     r119.0<1;1,0>:d   5:w               {Compacted,I@1}
(W)     shl (1|M0)               r3.0<1>:d     r103.5<0;1,0>:d   2:w               {Compacted}
        or (8|M0)                acc0.0<1>:d   r2.0<1;1,0>:d     r3.0<0;1,0>:d    {I@1}
        add (8|M0)               r3.0<1>:d     r119.0<1;1,0>:d   8:w               {Compacted}
        add (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   8192:w              
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r3.0<1;1,0>:ud    r103.2<0;1,0>:ud {I@2}
        send.slm (8|M0)          r4       r2      null:0  0x0            0x02100500           {A@2,$5} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$5.dst}
        add (8|M0)               acc0.0<1>:f   r4.0<1;1,0>:f     -r10.0<0;1,0>:f  {Compacted,F@3}
        mul (8|M0)               r4.0<1>:f     acc0.0<1;1,0>:f   1.442695e+00:f              
        math.exp (8|M0)          r7.0<1>:f     r4.0<1;1,0>:f                    {@1,$8}
        sync.nop                             null                             {Compacted,$8.dst}
        send.slm (8|M0)          null     r2      r7:1    0x0            0x02000504           {$0} // wr:1+1, rd:0; store.slm.d32.a32
        add (8|M0)               r8.0<1>:f     r8.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted}
(~f1.0) goto (8|M0)                          L13472                  L13472                
L13440:
        mov (8|M0)               r119.0<1>:d   r3.0<1;1,0>:d                   
(W)     jmpi                                 L13248                                
L13472:
        join (8|M0)                          L13784                                
L13488:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$0.src}
        mov (8|M0)               r2.0<1>:ud    r8.0<1;1,0>:ud                   {F@1}
        cmp (8|M0)    (eq)f0.1   null<1>:w     r112.0<1;1,0>:w   0:w              
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@2}
(W)     add (4|M0)               r4.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r4.4<1>:f     r4.0<0;1,0>:f     r4.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r4.5<1>:f     r4.1<0;1,0>:f     r4.3<0;1,0>:f   
(W)     add (1|M0)               r10.1<1>:f    r4.4<0;1,0>:f     r4.5<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L13784                  L13784                
L13632:
(W)     add (1|M0)               r2.0<1>:f     r11.0<0;1,0>:f    -r10.0<0;1,0>:f  {Compacted}
(W)     or (1|M0)                r4.0<1>:d     r103.1<0;1,0>:d   10304:w              
(W)     mul (1|M0)               r3.0<1>:f     r2.0<0;1,0>:f     1.442695e+00:f               {F@1}
(W)     or (1|M0)                r5.0<1>:d     r103.1<0;1,0>:d   10272:w              
        sync.nop                             null                             {Compacted,F@1}
(W)     math.exp (1|M0)          r7.0<1>:f     r3.0<0;1,0>:f                    {$7}
(W)     send.slm (1|M0)          null     r4      r7:1    0x0            0x02008504           {A@2,$7} // wr:1+1, rd:0; store.slm.d32x1t.a32
(W)     send.slm (1|M0)          r8       r5      null:0  0x0            0x02108500           {A@1,$11} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mad (1|M0)               r9.0<1>:f     r10.1<0;0>:f      r7.0<0;0>:f       r8.0<0>:f        {Compacted,$11.dst}
(W)     send.slm (1|M0)          null     r5      r9:1    0x0            0x02008504           {A@1,$15} // wr:1+1, rd:0; store.slm.d32x1t.a32
(W)     send.slm (1|M0)          null     r12     r10:1   0x0            0x02008504           {$2} // wr:1+1, rd:0; store.slm.d32x1t.a32
L13784:
        join (8|M0)                          L14928
// The first eight keys' values are asked for before the softmax barrier, so the loads run under it.
        sync.allrd                           null
(W)     mov (1|M0)               a0.0<1>:ud    r6.6<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r39.0<1>:d    10336:w
(W)     send.slm (1|M0)          r72      r39     null:0  0x0            0x0280F500           {A@1,$5} // wr:1+0, rd:8; load.slm.d32x64t.a32
(W)     shr (1|M0)               r43.0<1>:ud   r104.0<0;1,0>:ud  3:w              {A@1}
(W)     mul (1|M0)               r43.1<1>:d    r103.6<0;1,0>:d   144:w            {A@1}
(W)     shl (1|M0)               r43.7<1>:d    r43.0<0;1,0>:d    3:w              {A@1}
(W)     add3 (1|M0)              r43.2<1>:d    r5.5<0;0>:d       r43.1<0;0>:d      r43.7<0>:d       {A@1}
(W)     add3 (1|M0)              r43.3<1>:d    r43.0<0;0>:d      -r43.7<0;0>:d     128:w            {A@1}
        mov (8|M0)               r42.0<1>:d    r111.0<1;1,0>:d                  {A@1}
// The first eight keys, into B. Lanes past the chunk's last key send nothing.
        sync.nop                             null                             {$5.dst}
        mul (8|M0)               r39.0<1>:d    r72.0<1;1,0>:d    r103.8<0;1,0>:uw {A@1}
        add (8|M0)               r39.0<1>:d    r39.0<1;1,0>:d    r43.2<0;1,0>:d   {A@1}
        add (8|M0)               r40.0<1>:d    r39.0<1;1,0>:d    r43.3<0;1,0>:d   {A@1}
        cmp (8|M0)    (lt)f1.0   null<1>:d     r42.0<1;1,0>:d    r103.2<0;1,0>:d  {A@1}
(f1.0)  send.ugm (8|M0)          r36      r39     null:0  a0.0        0x22200700           {ExBSO,A@1,$1} // wr:1+0, rd:2; load.ugm.d64.a32.bss[a0.0]
(f1.0)  send.ugm (8|M0)          r38      r40     null:0  a0.0        0x22100900           {ExBSO,A@1,$2} // wr:1+0, rd:1; load.ugm.d8u32.a32.bss[a0.0]
        add (8|M0)               r42.0<1>:d    r42.0<1;1,0>:d    8:w              {A@1}
(W)     mov (8|M0)               r72.0<1>:ud   r73.0<1;1,0>:ud
(W)     mov (8|M0)               r73.0<1>:ud   r74.0<1;1,0>:ud
(W)     mov (8|M0)               r74.0<1>:ud   r75.0<1;1,0>:ud
(W)     mov (8|M0)               r75.0<1>:ud   r76.0<1;1,0>:ud
(W)     mov (8|M0)               r76.0<1>:ud   r77.0<1;1,0>:ud
(W)     mov (8|M0)               r77.0<1>:ud   r78.0<1;1,0>:ud
(W)     mov (8|M0)               r78.0<1>:ud   r79.0<1;1,0>:ud
L13800:
        sync.nop                             null                             {Compacted,$0.src}
(W)     send.slm (1|M0)          r2       r102    null:0  0x0            0x0210001F           {$3} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:ud    0x0:ud                              {$12.src}
(W)     mov (2|M0)               r3.10<1>:ub   r102.11<0;1,0>:ub               
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$3.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$4} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        sync.nop                             null                             {Compacted,$7.src}
(W)     mov (1|M0)               r4.0<1>:ud    0x2840:uw                              {$8.src}
(W)     mov (1|M0)               r103.1<1>:d   0:w                              
        sync.allrd                           ($5,$6)                
(W)     send.slm (1|M0)          r7       r4      null:0  0x0            0x0210C500           {A@2,$9} // wr:1+0, rd:1; load.slm.d32x8t.a32
        mul (8|M0)               r127.0<1>:f   r127.0<1;1,0>:f   r7.0<0;1,0>:f    {Compacted,$9.dst}
        mul (8|M0)               r126.0<1>:f   r126.0<1;1,0>:f   r7.0<0;1,0>:f    {Compacted}
        mul (8|M0)               r125.0<1>:f   r125.0<1;1,0>:f   r7.1<0;1,0>:f    {Compacted}
        mul (8|M0)               r124.0<1>:f   r124.0<1;1,0>:f   r7.1<0;1,0>:f    {Compacted}
        mul (8|M0)               r123.0<1>:f   r123.0<1;1,0>:f   r7.2<0;1,0>:f    {Compacted}
        mul (8|M0)               r122.0<1>:f   r122.0<1;1,0>:f   r7.2<0;1,0>:f    {Compacted}
        mul (8|M0)               r121.0<1>:f   r121.0<1;1,0>:f   r7.3<0;1,0>:f    {Compacted}
        mul (8|M0)               r120.0<1>:f   r120.0<1;1,0>:f   r7.3<0;1,0>:f    {Compacted}
        mul (8|M0)               r116.0<1>:f   r116.0<1;1,0>:f   r7.4<0;1,0>:f    {Compacted}
        mul (8|M0)               r110.0<1>:f   r110.0<1;1,0>:f   r7.4<0;1,0>:f    {Compacted}
        mul (8|M0)               r109.0<1>:f   r109.0<1;1,0>:f   r7.5<0;1,0>:f    {Compacted}
        mul (8|M0)               r108.0<1>:f   r108.0<1;1,0>:f   r7.5<0;1,0>:f    {Compacted}
        mul (8|M0)               r107.0<1>:f   r107.0<1;1,0>:f   r7.6<0;1,0>:f    {Compacted}
        mul (8|M0)               r106.0<1>:f   r106.0<1;1,0>:f   r7.6<0;1,0>:f    {Compacted}
        mul (8|M0)               r117.0<1>:f   r117.0<1;1,0>:f   r7.7<0;1,0>:f    {Compacted}
        mul (8|M0)               r105.0<1>:f   r105.0<1;1,0>:f   r7.7<0;1,0>:f    {Compacted}
// Values, eight keys a turn. The lanes of a gather are keys: a d64 holds this subgroup's eight code bytes of one key,
// and one d8 gather brings the subgroup's scale byte of the eight keys. A = the eight keys being added (codes r56-r57,
// scale bytes r58, coefficients r64-r71), B = the eight under way (r36-r37, r38, r28-r35). r72-r79 = the chunk's 64
// cells, the next B's in r72. r43.2 = the subgroup's code address at cell 0, r43.3 = scale minus code address,
// r45.0 = keys left to add, r45.1 = SLM address of the next coefficients, r45.2 = keys left to ask for,
// r42 = the keys of the next B, one a lane.
(W)     mov (1|M0)               r45.0<1>:d    r103.2<0;1,0>:d
(W)     add (1|M0)               r45.2<1>:d    r103.2<0;1,0>:d   -8:w
(W)     mov (1|M0)               r45.1<1>:d    8192:w
(W)     mov (1|M0)               r46.0<1>:d    r45.1<0;1,0>:d                   {A@1}
(W)     send.slm (1|M0)          r28      r46     null:0  0x0            0x0280F500           {A@1,$3} // wr:1+0, rd:8; load.slm.d32x64t.a32
(W)     add (1|M0)               r45.1<1>:d    r45.1<0;1,0>:d    256:w
// Eight keys: B becomes A, and the next eight are asked for before A is added.
L14104:
(W)     mov (16|M0)              r56.0<1>:ud   r36.0<1;1,0>:ud                  {$1.dst}
(W)     mov (8|M0)               r58.0<1>:ud   r38.0<1;1,0>:ud                  {$2.dst}
(W)     mov (16|M0)              r64.0<1>:ud   r28.0<1;1,0>:ud                  {$3.dst}
(W)     mov (16|M0)              r66.0<1>:ud   r30.0<1;1,0>:ud
(W)     mov (16|M0)              r68.0<1>:ud   r32.0<1;1,0>:ud
(W)     mov (16|M0)              r70.0<1>:ud   r34.0<1;1,0>:ud
(W)     cmp (1|M0)    (gt)f1.1   null<1>:d     r45.2<0;1,0>:d    0:w              {A@1}
(W&~f1.1) jmpi                               L14106
        mul (8|M0)               r39.0<1>:d    r72.0<1;1,0>:d    r103.8<0;1,0>:uw {A@1}
        add (8|M0)               r39.0<1>:d    r39.0<1;1,0>:d    r43.2<0;1,0>:d   {A@1}
        add (8|M0)               r40.0<1>:d    r39.0<1;1,0>:d    r43.3<0;1,0>:d   {A@1}
        cmp (8|M0)    (lt)f1.0   null<1>:d     r42.0<1;1,0>:d    r103.2<0;1,0>:d  {A@1}
(f1.0)  send.ugm (8|M0)          r36      r39     null:0  a0.0        0x22200700           {ExBSO,A@1,$1} // wr:1+0, rd:2; load.ugm.d64.a32.bss[a0.0]
(f1.0)  send.ugm (8|M0)          r38      r40     null:0  a0.0        0x22100900           {ExBSO,A@1,$2} // wr:1+0, rd:1; load.ugm.d8u32.a32.bss[a0.0]
(W)     mov (1|M0)               r46.0<1>:d    r45.1<0;1,0>:d                   {A@1}
(W)     send.slm (1|M0)          r28      r46     null:0  0x0            0x0280F500           {A@1,$3} // wr:1+0, rd:8; load.slm.d32x64t.a32
        add (8|M0)               r42.0<1>:d    r42.0<1;1,0>:d    8:w              {A@1}
(W)     add (1|M0)               r45.1<1>:d    r45.1<0;1,0>:d    256:w
(W)     add (1|M0)               r45.2<1>:d    r45.2<0;1,0>:d    -8:w
(W)     mov (8|M0)               r72.0<1>:ud   r73.0<1;1,0>:ud
(W)     mov (8|M0)               r73.0<1>:ud   r74.0<1;1,0>:ud
(W)     mov (8|M0)               r74.0<1>:ud   r75.0<1;1,0>:ud
(W)     mov (8|M0)               r75.0<1>:ud   r76.0<1;1,0>:ud
(W)     mov (8|M0)               r76.0<1>:ud   r77.0<1;1,0>:ud
(W)     mov (8|M0)               r77.0<1>:ud   r78.0<1;1,0>:ud
(W)     mov (8|M0)               r78.0<1>:ud   r79.0<1;1,0>:ud
// The eight E4M3 scales of A, one a lane.
L14106:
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
        mov (8|M0)               r8.0<1>:ud    r56.0<1;1,0>:ub                  {A@1}
        shl (8|M0)               r14.0<1>:d    r8.0<1;1,0>:d     22:w             {I@1}
        shl (8|M0)               r9.0<1>:d     r8.0<1;1,0>:d     28:w             {I@2}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    4:w              {I@3}
        shl (8|M0)               r15.0<1>:d    r8.0<1;1,0>:d     22:w             {I@1}
        shl (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     28:w             {I@2}
        bfn.0xE0 (8|M0)          r9.0<1>:ud    r14.0<1;0>:ud     r9.0<1;0>:ud      r103.0<0>:ud     {I@4} // (s0|s1)&s2
        bfn.0xE0 (8|M0)          r7.0<1>:ud    r15.0<1;0>:ud     r8.0<1;0>:ud      r103.0<0>:ud     {I@2} // (s0|s1)&s2
        mul (8|M0)               acc0.0<1>:f   r9.0<1;1,0>:f     8.507059e+37:f   {I@2}
        mul (8|M0)               acc1.0<1>:f   r7.0<1;1,0>:f     8.507059e+37:f   {I@1}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r44.0<0;1,0>:f   {F@2}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r44.0<0;1,0>:f   {F@2}
        mad (8|M0)               r127.0<1>:f   r127.0<1;0>:f     acc0.0<1;0>:f     r64.0<0>:f       {Compacted,F@2}
        mad (8|M0)               r125.0<1>:f   r125.0<1;0>:f     acc0.0<1;0>:f     r64.1<0>:f       {Compacted}
        mad (8|M0)               r123.0<1>:f   r123.0<1;0>:f     acc0.0<1;0>:f     r64.2<0>:f       {Compacted}
        mad (8|M0)               r121.0<1>:f   r121.0<1;0>:f     acc0.0<1;0>:f     r64.3<0>:f       {Compacted}
        mad (8|M0)               r116.0<1>:f   r116.0<1;0>:f     acc0.0<1;0>:f     r64.4<0>:f       {Compacted}
        mad (8|M0)               r109.0<1>:f   r109.0<1;0>:f     acc0.0<1;0>:f     r64.5<0>:f       {Compacted}
        mad (8|M0)               r107.0<1>:f   r107.0<1;0>:f     acc0.0<1;0>:f     r64.6<0>:f       {Compacted}
        mad (8|M0)               r117.0<1>:f   r117.0<1;0>:f     acc0.0<1;0>:f     r64.7<0>:f       {Compacted}
        mad (8|M0)               r126.0<1>:f   r126.0<1;0>:f     acc1.0<1;0>:f     r64.0<0>:f       {Compacted}
        mad (8|M0)               r124.0<1>:f   r124.0<1;0>:f     acc1.0<1;0>:f     r64.1<0>:f       {Compacted}
        mad (8|M0)               r122.0<1>:f   r122.0<1;0>:f     acc1.0<1;0>:f     r64.2<0>:f       {Compacted}
        mad (8|M0)               r120.0<1>:f   r120.0<1;0>:f     acc1.0<1;0>:f     r64.3<0>:f       {Compacted}
        mad (8|M0)               r110.0<1>:f   r110.0<1;0>:f     acc1.0<1;0>:f     r64.4<0>:f       {Compacted}
        mad (8|M0)               r108.0<1>:f   r108.0<1;0>:f     acc1.0<1;0>:f     r64.5<0>:f       {Compacted}
        mad (8|M0)               r106.0<1>:f   r106.0<1;0>:f     acc1.0<1;0>:f     r64.6<0>:f       {Compacted}
        mad (8|M0)               r105.0<1>:f   r105.0<1;0>:f     acc1.0<1;0>:f     r64.7<0>:f       {Compacted}
(W)     cmp (1|M0)    (le)f1.1   null<1>:d     r45.0<0;1,0>:d    1:w
(W&f1.1) jmpi                                L14784
// Key 1.
        mov (8|M0)               r8.0<1>:ud    r56.8<1;1,0>:ub
        shl (8|M0)               r14.0<1>:d    r8.0<1;1,0>:d     22:w             {I@1}
        shl (8|M0)               r9.0<1>:d     r8.0<1;1,0>:d     28:w             {I@2}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    4:w              {I@3}
        shl (8|M0)               r15.0<1>:d    r8.0<1;1,0>:d     22:w             {I@1}
        shl (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     28:w             {I@2}
        bfn.0xE0 (8|M0)          r9.0<1>:ud    r14.0<1;0>:ud     r9.0<1;0>:ud      r103.0<0>:ud     {I@4} // (s0|s1)&s2
        bfn.0xE0 (8|M0)          r7.0<1>:ud    r15.0<1;0>:ud     r8.0<1;0>:ud      r103.0<0>:ud     {I@2} // (s0|s1)&s2
        mul (8|M0)               acc0.0<1>:f   r9.0<1;1,0>:f     8.507059e+37:f   {I@2}
        mul (8|M0)               acc1.0<1>:f   r7.0<1;1,0>:f     8.507059e+37:f   {I@1}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r44.1<0;1,0>:f   {F@2}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r44.1<0;1,0>:f   {F@2}
        mad (8|M0)               r127.0<1>:f   r127.0<1;0>:f     acc0.0<1;0>:f     r65.0<0>:f       {Compacted,F@2}
        mad (8|M0)               r125.0<1>:f   r125.0<1;0>:f     acc0.0<1;0>:f     r65.1<0>:f       {Compacted}
        mad (8|M0)               r123.0<1>:f   r123.0<1;0>:f     acc0.0<1;0>:f     r65.2<0>:f       {Compacted}
        mad (8|M0)               r121.0<1>:f   r121.0<1;0>:f     acc0.0<1;0>:f     r65.3<0>:f       {Compacted}
        mad (8|M0)               r116.0<1>:f   r116.0<1;0>:f     acc0.0<1;0>:f     r65.4<0>:f       {Compacted}
        mad (8|M0)               r109.0<1>:f   r109.0<1;0>:f     acc0.0<1;0>:f     r65.5<0>:f       {Compacted}
        mad (8|M0)               r107.0<1>:f   r107.0<1;0>:f     acc0.0<1;0>:f     r65.6<0>:f       {Compacted}
        mad (8|M0)               r117.0<1>:f   r117.0<1;0>:f     acc0.0<1;0>:f     r65.7<0>:f       {Compacted}
        mad (8|M0)               r126.0<1>:f   r126.0<1;0>:f     acc1.0<1;0>:f     r65.0<0>:f       {Compacted}
        mad (8|M0)               r124.0<1>:f   r124.0<1;0>:f     acc1.0<1;0>:f     r65.1<0>:f       {Compacted}
        mad (8|M0)               r122.0<1>:f   r122.0<1;0>:f     acc1.0<1;0>:f     r65.2<0>:f       {Compacted}
        mad (8|M0)               r120.0<1>:f   r120.0<1;0>:f     acc1.0<1;0>:f     r65.3<0>:f       {Compacted}
        mad (8|M0)               r110.0<1>:f   r110.0<1;0>:f     acc1.0<1;0>:f     r65.4<0>:f       {Compacted}
        mad (8|M0)               r108.0<1>:f   r108.0<1;0>:f     acc1.0<1;0>:f     r65.5<0>:f       {Compacted}
        mad (8|M0)               r106.0<1>:f   r106.0<1;0>:f     acc1.0<1;0>:f     r65.6<0>:f       {Compacted}
        mad (8|M0)               r105.0<1>:f   r105.0<1;0>:f     acc1.0<1;0>:f     r65.7<0>:f       {Compacted}
(W)     cmp (1|M0)    (le)f1.1   null<1>:d     r45.0<0;1,0>:d    2:w
(W&f1.1) jmpi                                L14784
// Key 2.
        mov (8|M0)               r8.0<1>:ud    r56.16<1;1,0>:ub
        shl (8|M0)               r14.0<1>:d    r8.0<1;1,0>:d     22:w             {I@1}
        shl (8|M0)               r9.0<1>:d     r8.0<1;1,0>:d     28:w             {I@2}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    4:w              {I@3}
        shl (8|M0)               r15.0<1>:d    r8.0<1;1,0>:d     22:w             {I@1}
        shl (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     28:w             {I@2}
        bfn.0xE0 (8|M0)          r9.0<1>:ud    r14.0<1;0>:ud     r9.0<1;0>:ud      r103.0<0>:ud     {I@4} // (s0|s1)&s2
        bfn.0xE0 (8|M0)          r7.0<1>:ud    r15.0<1;0>:ud     r8.0<1;0>:ud      r103.0<0>:ud     {I@2} // (s0|s1)&s2
        mul (8|M0)               acc0.0<1>:f   r9.0<1;1,0>:f     8.507059e+37:f   {I@2}
        mul (8|M0)               acc1.0<1>:f   r7.0<1;1,0>:f     8.507059e+37:f   {I@1}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r44.2<0;1,0>:f   {F@2}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r44.2<0;1,0>:f   {F@2}
        mad (8|M0)               r127.0<1>:f   r127.0<1;0>:f     acc0.0<1;0>:f     r66.0<0>:f       {Compacted,F@2}
        mad (8|M0)               r125.0<1>:f   r125.0<1;0>:f     acc0.0<1;0>:f     r66.1<0>:f       {Compacted}
        mad (8|M0)               r123.0<1>:f   r123.0<1;0>:f     acc0.0<1;0>:f     r66.2<0>:f       {Compacted}
        mad (8|M0)               r121.0<1>:f   r121.0<1;0>:f     acc0.0<1;0>:f     r66.3<0>:f       {Compacted}
        mad (8|M0)               r116.0<1>:f   r116.0<1;0>:f     acc0.0<1;0>:f     r66.4<0>:f       {Compacted}
        mad (8|M0)               r109.0<1>:f   r109.0<1;0>:f     acc0.0<1;0>:f     r66.5<0>:f       {Compacted}
        mad (8|M0)               r107.0<1>:f   r107.0<1;0>:f     acc0.0<1;0>:f     r66.6<0>:f       {Compacted}
        mad (8|M0)               r117.0<1>:f   r117.0<1;0>:f     acc0.0<1;0>:f     r66.7<0>:f       {Compacted}
        mad (8|M0)               r126.0<1>:f   r126.0<1;0>:f     acc1.0<1;0>:f     r66.0<0>:f       {Compacted}
        mad (8|M0)               r124.0<1>:f   r124.0<1;0>:f     acc1.0<1;0>:f     r66.1<0>:f       {Compacted}
        mad (8|M0)               r122.0<1>:f   r122.0<1;0>:f     acc1.0<1;0>:f     r66.2<0>:f       {Compacted}
        mad (8|M0)               r120.0<1>:f   r120.0<1;0>:f     acc1.0<1;0>:f     r66.3<0>:f       {Compacted}
        mad (8|M0)               r110.0<1>:f   r110.0<1;0>:f     acc1.0<1;0>:f     r66.4<0>:f       {Compacted}
        mad (8|M0)               r108.0<1>:f   r108.0<1;0>:f     acc1.0<1;0>:f     r66.5<0>:f       {Compacted}
        mad (8|M0)               r106.0<1>:f   r106.0<1;0>:f     acc1.0<1;0>:f     r66.6<0>:f       {Compacted}
        mad (8|M0)               r105.0<1>:f   r105.0<1;0>:f     acc1.0<1;0>:f     r66.7<0>:f       {Compacted}
(W)     cmp (1|M0)    (le)f1.1   null<1>:d     r45.0<0;1,0>:d    3:w
(W&f1.1) jmpi                                L14784
// Key 3.
        mov (8|M0)               r8.0<1>:ud    r56.24<1;1,0>:ub
        shl (8|M0)               r14.0<1>:d    r8.0<1;1,0>:d     22:w             {I@1}
        shl (8|M0)               r9.0<1>:d     r8.0<1;1,0>:d     28:w             {I@2}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    4:w              {I@3}
        shl (8|M0)               r15.0<1>:d    r8.0<1;1,0>:d     22:w             {I@1}
        shl (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     28:w             {I@2}
        bfn.0xE0 (8|M0)          r9.0<1>:ud    r14.0<1;0>:ud     r9.0<1;0>:ud      r103.0<0>:ud     {I@4} // (s0|s1)&s2
        bfn.0xE0 (8|M0)          r7.0<1>:ud    r15.0<1;0>:ud     r8.0<1;0>:ud      r103.0<0>:ud     {I@2} // (s0|s1)&s2
        mul (8|M0)               acc0.0<1>:f   r9.0<1;1,0>:f     8.507059e+37:f   {I@2}
        mul (8|M0)               acc1.0<1>:f   r7.0<1;1,0>:f     8.507059e+37:f   {I@1}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r44.3<0;1,0>:f   {F@2}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r44.3<0;1,0>:f   {F@2}
        mad (8|M0)               r127.0<1>:f   r127.0<1;0>:f     acc0.0<1;0>:f     r67.0<0>:f       {Compacted,F@2}
        mad (8|M0)               r125.0<1>:f   r125.0<1;0>:f     acc0.0<1;0>:f     r67.1<0>:f       {Compacted}
        mad (8|M0)               r123.0<1>:f   r123.0<1;0>:f     acc0.0<1;0>:f     r67.2<0>:f       {Compacted}
        mad (8|M0)               r121.0<1>:f   r121.0<1;0>:f     acc0.0<1;0>:f     r67.3<0>:f       {Compacted}
        mad (8|M0)               r116.0<1>:f   r116.0<1;0>:f     acc0.0<1;0>:f     r67.4<0>:f       {Compacted}
        mad (8|M0)               r109.0<1>:f   r109.0<1;0>:f     acc0.0<1;0>:f     r67.5<0>:f       {Compacted}
        mad (8|M0)               r107.0<1>:f   r107.0<1;0>:f     acc0.0<1;0>:f     r67.6<0>:f       {Compacted}
        mad (8|M0)               r117.0<1>:f   r117.0<1;0>:f     acc0.0<1;0>:f     r67.7<0>:f       {Compacted}
        mad (8|M0)               r126.0<1>:f   r126.0<1;0>:f     acc1.0<1;0>:f     r67.0<0>:f       {Compacted}
        mad (8|M0)               r124.0<1>:f   r124.0<1;0>:f     acc1.0<1;0>:f     r67.1<0>:f       {Compacted}
        mad (8|M0)               r122.0<1>:f   r122.0<1;0>:f     acc1.0<1;0>:f     r67.2<0>:f       {Compacted}
        mad (8|M0)               r120.0<1>:f   r120.0<1;0>:f     acc1.0<1;0>:f     r67.3<0>:f       {Compacted}
        mad (8|M0)               r110.0<1>:f   r110.0<1;0>:f     acc1.0<1;0>:f     r67.4<0>:f       {Compacted}
        mad (8|M0)               r108.0<1>:f   r108.0<1;0>:f     acc1.0<1;0>:f     r67.5<0>:f       {Compacted}
        mad (8|M0)               r106.0<1>:f   r106.0<1;0>:f     acc1.0<1;0>:f     r67.6<0>:f       {Compacted}
        mad (8|M0)               r105.0<1>:f   r105.0<1;0>:f     acc1.0<1;0>:f     r67.7<0>:f       {Compacted}
(W)     cmp (1|M0)    (le)f1.1   null<1>:d     r45.0<0;1,0>:d    4:w
(W&f1.1) jmpi                                L14784
// Key 4.
        mov (8|M0)               r8.0<1>:ud    r57.0<1;1,0>:ub
        shl (8|M0)               r14.0<1>:d    r8.0<1;1,0>:d     22:w             {I@1}
        shl (8|M0)               r9.0<1>:d     r8.0<1;1,0>:d     28:w             {I@2}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    4:w              {I@3}
        shl (8|M0)               r15.0<1>:d    r8.0<1;1,0>:d     22:w             {I@1}
        shl (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     28:w             {I@2}
        bfn.0xE0 (8|M0)          r9.0<1>:ud    r14.0<1;0>:ud     r9.0<1;0>:ud      r103.0<0>:ud     {I@4} // (s0|s1)&s2
        bfn.0xE0 (8|M0)          r7.0<1>:ud    r15.0<1;0>:ud     r8.0<1;0>:ud      r103.0<0>:ud     {I@2} // (s0|s1)&s2
        mul (8|M0)               acc0.0<1>:f   r9.0<1;1,0>:f     8.507059e+37:f   {I@2}
        mul (8|M0)               acc1.0<1>:f   r7.0<1;1,0>:f     8.507059e+37:f   {I@1}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r44.4<0;1,0>:f   {F@2}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r44.4<0;1,0>:f   {F@2}
        mad (8|M0)               r127.0<1>:f   r127.0<1;0>:f     acc0.0<1;0>:f     r68.0<0>:f       {Compacted,F@2}
        mad (8|M0)               r125.0<1>:f   r125.0<1;0>:f     acc0.0<1;0>:f     r68.1<0>:f       {Compacted}
        mad (8|M0)               r123.0<1>:f   r123.0<1;0>:f     acc0.0<1;0>:f     r68.2<0>:f       {Compacted}
        mad (8|M0)               r121.0<1>:f   r121.0<1;0>:f     acc0.0<1;0>:f     r68.3<0>:f       {Compacted}
        mad (8|M0)               r116.0<1>:f   r116.0<1;0>:f     acc0.0<1;0>:f     r68.4<0>:f       {Compacted}
        mad (8|M0)               r109.0<1>:f   r109.0<1;0>:f     acc0.0<1;0>:f     r68.5<0>:f       {Compacted}
        mad (8|M0)               r107.0<1>:f   r107.0<1;0>:f     acc0.0<1;0>:f     r68.6<0>:f       {Compacted}
        mad (8|M0)               r117.0<1>:f   r117.0<1;0>:f     acc0.0<1;0>:f     r68.7<0>:f       {Compacted}
        mad (8|M0)               r126.0<1>:f   r126.0<1;0>:f     acc1.0<1;0>:f     r68.0<0>:f       {Compacted}
        mad (8|M0)               r124.0<1>:f   r124.0<1;0>:f     acc1.0<1;0>:f     r68.1<0>:f       {Compacted}
        mad (8|M0)               r122.0<1>:f   r122.0<1;0>:f     acc1.0<1;0>:f     r68.2<0>:f       {Compacted}
        mad (8|M0)               r120.0<1>:f   r120.0<1;0>:f     acc1.0<1;0>:f     r68.3<0>:f       {Compacted}
        mad (8|M0)               r110.0<1>:f   r110.0<1;0>:f     acc1.0<1;0>:f     r68.4<0>:f       {Compacted}
        mad (8|M0)               r108.0<1>:f   r108.0<1;0>:f     acc1.0<1;0>:f     r68.5<0>:f       {Compacted}
        mad (8|M0)               r106.0<1>:f   r106.0<1;0>:f     acc1.0<1;0>:f     r68.6<0>:f       {Compacted}
        mad (8|M0)               r105.0<1>:f   r105.0<1;0>:f     acc1.0<1;0>:f     r68.7<0>:f       {Compacted}
(W)     cmp (1|M0)    (le)f1.1   null<1>:d     r45.0<0;1,0>:d    5:w
(W&f1.1) jmpi                                L14784
// Key 5.
        mov (8|M0)               r8.0<1>:ud    r57.8<1;1,0>:ub
        shl (8|M0)               r14.0<1>:d    r8.0<1;1,0>:d     22:w             {I@1}
        shl (8|M0)               r9.0<1>:d     r8.0<1;1,0>:d     28:w             {I@2}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    4:w              {I@3}
        shl (8|M0)               r15.0<1>:d    r8.0<1;1,0>:d     22:w             {I@1}
        shl (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     28:w             {I@2}
        bfn.0xE0 (8|M0)          r9.0<1>:ud    r14.0<1;0>:ud     r9.0<1;0>:ud      r103.0<0>:ud     {I@4} // (s0|s1)&s2
        bfn.0xE0 (8|M0)          r7.0<1>:ud    r15.0<1;0>:ud     r8.0<1;0>:ud      r103.0<0>:ud     {I@2} // (s0|s1)&s2
        mul (8|M0)               acc0.0<1>:f   r9.0<1;1,0>:f     8.507059e+37:f   {I@2}
        mul (8|M0)               acc1.0<1>:f   r7.0<1;1,0>:f     8.507059e+37:f   {I@1}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r44.5<0;1,0>:f   {F@2}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r44.5<0;1,0>:f   {F@2}
        mad (8|M0)               r127.0<1>:f   r127.0<1;0>:f     acc0.0<1;0>:f     r69.0<0>:f       {Compacted,F@2}
        mad (8|M0)               r125.0<1>:f   r125.0<1;0>:f     acc0.0<1;0>:f     r69.1<0>:f       {Compacted}
        mad (8|M0)               r123.0<1>:f   r123.0<1;0>:f     acc0.0<1;0>:f     r69.2<0>:f       {Compacted}
        mad (8|M0)               r121.0<1>:f   r121.0<1;0>:f     acc0.0<1;0>:f     r69.3<0>:f       {Compacted}
        mad (8|M0)               r116.0<1>:f   r116.0<1;0>:f     acc0.0<1;0>:f     r69.4<0>:f       {Compacted}
        mad (8|M0)               r109.0<1>:f   r109.0<1;0>:f     acc0.0<1;0>:f     r69.5<0>:f       {Compacted}
        mad (8|M0)               r107.0<1>:f   r107.0<1;0>:f     acc0.0<1;0>:f     r69.6<0>:f       {Compacted}
        mad (8|M0)               r117.0<1>:f   r117.0<1;0>:f     acc0.0<1;0>:f     r69.7<0>:f       {Compacted}
        mad (8|M0)               r126.0<1>:f   r126.0<1;0>:f     acc1.0<1;0>:f     r69.0<0>:f       {Compacted}
        mad (8|M0)               r124.0<1>:f   r124.0<1;0>:f     acc1.0<1;0>:f     r69.1<0>:f       {Compacted}
        mad (8|M0)               r122.0<1>:f   r122.0<1;0>:f     acc1.0<1;0>:f     r69.2<0>:f       {Compacted}
        mad (8|M0)               r120.0<1>:f   r120.0<1;0>:f     acc1.0<1;0>:f     r69.3<0>:f       {Compacted}
        mad (8|M0)               r110.0<1>:f   r110.0<1;0>:f     acc1.0<1;0>:f     r69.4<0>:f       {Compacted}
        mad (8|M0)               r108.0<1>:f   r108.0<1;0>:f     acc1.0<1;0>:f     r69.5<0>:f       {Compacted}
        mad (8|M0)               r106.0<1>:f   r106.0<1;0>:f     acc1.0<1;0>:f     r69.6<0>:f       {Compacted}
        mad (8|M0)               r105.0<1>:f   r105.0<1;0>:f     acc1.0<1;0>:f     r69.7<0>:f       {Compacted}
(W)     cmp (1|M0)    (le)f1.1   null<1>:d     r45.0<0;1,0>:d    6:w
(W&f1.1) jmpi                                L14784
// Key 6.
        mov (8|M0)               r8.0<1>:ud    r57.16<1;1,0>:ub
        shl (8|M0)               r14.0<1>:d    r8.0<1;1,0>:d     22:w             {I@1}
        shl (8|M0)               r9.0<1>:d     r8.0<1;1,0>:d     28:w             {I@2}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    4:w              {I@3}
        shl (8|M0)               r15.0<1>:d    r8.0<1;1,0>:d     22:w             {I@1}
        shl (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     28:w             {I@2}
        bfn.0xE0 (8|M0)          r9.0<1>:ud    r14.0<1;0>:ud     r9.0<1;0>:ud      r103.0<0>:ud     {I@4} // (s0|s1)&s2
        bfn.0xE0 (8|M0)          r7.0<1>:ud    r15.0<1;0>:ud     r8.0<1;0>:ud      r103.0<0>:ud     {I@2} // (s0|s1)&s2
        mul (8|M0)               acc0.0<1>:f   r9.0<1;1,0>:f     8.507059e+37:f   {I@2}
        mul (8|M0)               acc1.0<1>:f   r7.0<1;1,0>:f     8.507059e+37:f   {I@1}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r44.6<0;1,0>:f   {F@2}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r44.6<0;1,0>:f   {F@2}
        mad (8|M0)               r127.0<1>:f   r127.0<1;0>:f     acc0.0<1;0>:f     r70.0<0>:f       {Compacted,F@2}
        mad (8|M0)               r125.0<1>:f   r125.0<1;0>:f     acc0.0<1;0>:f     r70.1<0>:f       {Compacted}
        mad (8|M0)               r123.0<1>:f   r123.0<1;0>:f     acc0.0<1;0>:f     r70.2<0>:f       {Compacted}
        mad (8|M0)               r121.0<1>:f   r121.0<1;0>:f     acc0.0<1;0>:f     r70.3<0>:f       {Compacted}
        mad (8|M0)               r116.0<1>:f   r116.0<1;0>:f     acc0.0<1;0>:f     r70.4<0>:f       {Compacted}
        mad (8|M0)               r109.0<1>:f   r109.0<1;0>:f     acc0.0<1;0>:f     r70.5<0>:f       {Compacted}
        mad (8|M0)               r107.0<1>:f   r107.0<1;0>:f     acc0.0<1;0>:f     r70.6<0>:f       {Compacted}
        mad (8|M0)               r117.0<1>:f   r117.0<1;0>:f     acc0.0<1;0>:f     r70.7<0>:f       {Compacted}
        mad (8|M0)               r126.0<1>:f   r126.0<1;0>:f     acc1.0<1;0>:f     r70.0<0>:f       {Compacted}
        mad (8|M0)               r124.0<1>:f   r124.0<1;0>:f     acc1.0<1;0>:f     r70.1<0>:f       {Compacted}
        mad (8|M0)               r122.0<1>:f   r122.0<1;0>:f     acc1.0<1;0>:f     r70.2<0>:f       {Compacted}
        mad (8|M0)               r120.0<1>:f   r120.0<1;0>:f     acc1.0<1;0>:f     r70.3<0>:f       {Compacted}
        mad (8|M0)               r110.0<1>:f   r110.0<1;0>:f     acc1.0<1;0>:f     r70.4<0>:f       {Compacted}
        mad (8|M0)               r108.0<1>:f   r108.0<1;0>:f     acc1.0<1;0>:f     r70.5<0>:f       {Compacted}
        mad (8|M0)               r106.0<1>:f   r106.0<1;0>:f     acc1.0<1;0>:f     r70.6<0>:f       {Compacted}
        mad (8|M0)               r105.0<1>:f   r105.0<1;0>:f     acc1.0<1;0>:f     r70.7<0>:f       {Compacted}
(W)     cmp (1|M0)    (le)f1.1   null<1>:d     r45.0<0;1,0>:d    7:w
(W&f1.1) jmpi                                L14784
// Key 7.
        mov (8|M0)               r8.0<1>:ud    r57.24<1;1,0>:ub
        shl (8|M0)               r14.0<1>:d    r8.0<1;1,0>:d     22:w             {I@1}
        shl (8|M0)               r9.0<1>:d     r8.0<1;1,0>:d     28:w             {I@2}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    4:w              {I@3}
        shl (8|M0)               r15.0<1>:d    r8.0<1;1,0>:d     22:w             {I@1}
        shl (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     28:w             {I@2}
        bfn.0xE0 (8|M0)          r9.0<1>:ud    r14.0<1;0>:ud     r9.0<1;0>:ud      r103.0<0>:ud     {I@4} // (s0|s1)&s2
        bfn.0xE0 (8|M0)          r7.0<1>:ud    r15.0<1;0>:ud     r8.0<1;0>:ud      r103.0<0>:ud     {I@2} // (s0|s1)&s2
        mul (8|M0)               acc0.0<1>:f   r9.0<1;1,0>:f     8.507059e+37:f   {I@2}
        mul (8|M0)               acc1.0<1>:f   r7.0<1;1,0>:f     8.507059e+37:f   {I@1}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r44.7<0;1,0>:f   {F@2}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r44.7<0;1,0>:f   {F@2}
        mad (8|M0)               r127.0<1>:f   r127.0<1;0>:f     acc0.0<1;0>:f     r71.0<0>:f       {Compacted,F@2}
        mad (8|M0)               r125.0<1>:f   r125.0<1;0>:f     acc0.0<1;0>:f     r71.1<0>:f       {Compacted}
        mad (8|M0)               r123.0<1>:f   r123.0<1;0>:f     acc0.0<1;0>:f     r71.2<0>:f       {Compacted}
        mad (8|M0)               r121.0<1>:f   r121.0<1;0>:f     acc0.0<1;0>:f     r71.3<0>:f       {Compacted}
        mad (8|M0)               r116.0<1>:f   r116.0<1;0>:f     acc0.0<1;0>:f     r71.4<0>:f       {Compacted}
        mad (8|M0)               r109.0<1>:f   r109.0<1;0>:f     acc0.0<1;0>:f     r71.5<0>:f       {Compacted}
        mad (8|M0)               r107.0<1>:f   r107.0<1;0>:f     acc0.0<1;0>:f     r71.6<0>:f       {Compacted}
        mad (8|M0)               r117.0<1>:f   r117.0<1;0>:f     acc0.0<1;0>:f     r71.7<0>:f       {Compacted}
        mad (8|M0)               r126.0<1>:f   r126.0<1;0>:f     acc1.0<1;0>:f     r71.0<0>:f       {Compacted}
        mad (8|M0)               r124.0<1>:f   r124.0<1;0>:f     acc1.0<1;0>:f     r71.1<0>:f       {Compacted}
        mad (8|M0)               r122.0<1>:f   r122.0<1;0>:f     acc1.0<1;0>:f     r71.2<0>:f       {Compacted}
        mad (8|M0)               r120.0<1>:f   r120.0<1;0>:f     acc1.0<1;0>:f     r71.3<0>:f       {Compacted}
        mad (8|M0)               r110.0<1>:f   r110.0<1;0>:f     acc1.0<1;0>:f     r71.4<0>:f       {Compacted}
        mad (8|M0)               r108.0<1>:f   r108.0<1;0>:f     acc1.0<1;0>:f     r71.5<0>:f       {Compacted}
        mad (8|M0)               r106.0<1>:f   r106.0<1;0>:f     acc1.0<1;0>:f     r71.6<0>:f       {Compacted}
        mad (8|M0)               r105.0<1>:f   r105.0<1;0>:f     acc1.0<1;0>:f     r71.7<0>:f       {Compacted}
(W)     add (1|M0)               r45.0<1>:d    r45.0<0;1,0>:d    -8:w
(W)     cmp (1|M0)    (gt)f1.1   null<1>:d     r45.0<0;1,0>:d    0:w              {I@1}
(W&f1.1) jmpi                                L14104
L14784:
        join (8|M0)                          L14928
L14800:
(W)     send.slm (1|M0)          r2       r102    null:0  0x0            0x0210001F           {$0} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted}
(W)     mov (2|M0)               r3.10<1>:ub   r102.11<0;1,0>:ub                {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$0.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$13} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     add (1|M0)               r113.0<1>:d   r113.0<0;1,0>:d   1:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r113.0<0;1,0>:ud  r112.5<0;1,0>:ud {I@1}
(f0.0)  goto.b (8|M0)                        L14928                  L2232                
L14928:
        join (8|M0)                          L17280                                
L14944:
(W)     shl (1|M0)               r6.3<1>:d     r103.6<0;1,0>:d   3:w              
        shl (8|M0)               r21.0<1>:d    r1.0<1;1,0>:uw    3:w              
(W)     mul (1|M0)               acc0.0<1>:d   r6.3<0;1,0>:d     r6.4<0;1,0>:uw   {I@2}
        sync.allrd                           ($7,$14)                
(W)     mach (1|M0)              r4.0<1>:d     r6.3<0;1,0>:d     r6.2<0;1,0>:d    {$8.src}
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$15.src}
(W)     add3 (1|M0)              r5.0<1>:d     r114.0<0;0>:d     r4.0<0;0>:d       r112.4<0>:d      {I@2}
        cmp (8|M0)    (eq)f1.1   null<1>:w     r1.0<1;1,0>:w     0:w              
(W)     mul (1|M0)               r6.5<1>:d     r5.0<0;1,0>:d     1032:w               {Compacted,I@2}
        sync.allrd                           ($0,$1,$2,$3,$4,$9)                
        mov (8|M0)               r2.0<1>:f     r127.0<1;1,0>:f                  {Compacted,$11.src}
        sync.nop                             null                             {Compacted,$13.src}
        mov (8|M0)               r3.0<1>:f     r126.0<1;1,0>:f                  {Compacted,$12.src}
        sync.allrd                           ($5,$6)                
        add (8|M0)               r7.0<1>:d     r6.5<0;1,0>:d     r21.0<1;1,0>:d   {Compacted,I@1}
        send.ugm (8|M0)          null     r7      r2:2    a0.0        0x22001504           {ExBSO,A@1,$14} // wr:1+2, rd:0; store.ugm.d32x2.a32.bss[a0.0]
(~f1.1) goto (8|M0)                          L15312                  L15312                
L15184:
(W)     mov (1|M0)               r2.0<1>:ud    0x2820:uw                              {$14.src}
(W)     mov (1|M0)               r4.0<1>:ud    0x2800:uw                             
(W)     send.slm (1|M0)          r3       r2      null:0  0x0            0x02108500           {A@2,$15} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     send.slm (1|M0)          r5       r4      null:0  0x0            0x02108500           {A@1,$0} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r7.0<1>:ud    r6.5<0;1,0>:d     1024:w              
        sync.nop                             null                             {Compacted,$0.dst}
(W)     mov (1|M0)               r5.1<1>:f     r3.0<0;1,0>:f                    {Compacted,$15.dst}
(W)     send.ugm (1|M0)          null     r7      r5:1    a0.0        0x22009504           {ExBSO,A@1,$1} // wr:1+1, rd:0; store.ugm.d32x2t.a32.bss[a0.0]
L15312:
        join (8|M0)                          L17280                                
L15328:
(W)     add (1|M0)               r4.0<1>:d     r6.3<0;1,0>:d     1:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                    {A@1}
(W)     mul (1|M0)               acc0.0<1>:d   r4.0<0;1,0>:d     r6.4<0;1,0>:uw   {Compacted,I@2}
(W)     mach (1|M0)              r5.0<1>:d     r4.0<0;1,0>:d     r6.2<0;1,0>:d    {Compacted,$1.src}
        cmp (8|M0)    (eq)f1.0   null<1>:w     r1.0<1;1,0>:w     1:w              
        sync.nop                             null                             {Compacted,$14.src}
(W)     add3 (1|M0)              r7.0<1>:d     r114.0<0;0>:d     r5.0<0;0>:d       r112.4<0>:d      {I@2}
        mov (8|M0)               r2.0<1>:f     r125.0<1;1,0>:f                  {Compacted}
(W)     mul (1|M0)               r6.5<1>:d     r7.0<0;1,0>:d     1032:w               {Compacted,I@1}
        mov (8|M0)               r3.0<1>:f     r124.0<1;1,0>:f                  {Compacted}
        add (8|M0)               r8.0<1>:d     r6.5<0;1,0>:d     r21.0<1;1,0>:d   {Compacted,I@1}
        send.ugm (8|M0)          null     r8      r2:2    a0.0        0x22001504           {ExBSO,A@1,$3} // wr:1+2, rd:0; store.ugm.d32x2.a32.bss[a0.0]
(~f1.0) goto (8|M0)                          L15600                  L15600                
L15472:
(W)     mov (1|M0)               r2.0<1>:ud    0x2824:uw                              {$3.src}
(W)     mov (1|M0)               r4.0<1>:ud    0x2804:uw                             
(W)     send.slm (1|M0)          r3       r2      null:0  0x0            0x02108500           {A@2,$4} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     send.slm (1|M0)          r5       r4      null:0  0x0            0x02108500           {A@1,$5} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r7.0<1>:ud    r6.5<0;1,0>:d     1024:w              
        sync.nop                             null                             {Compacted,$5.dst}
(W)     mov (1|M0)               r5.1<1>:f     r3.0<0;1,0>:f                    {Compacted,$4.dst}
(W)     send.ugm (1|M0)          null     r7      r5:1    a0.0        0x22009504           {ExBSO,A@1,$6} // wr:1+1, rd:0; store.ugm.d32x2t.a32.bss[a0.0]
L15600:
        join (8|M0)                          L17280                                
L15616:
(W)     add (1|M0)               r4.0<1>:d     r6.3<0;1,0>:d     2:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                    {A@1}
(W)     mul (1|M0)               acc0.0<1>:d   r4.0<0;1,0>:d     r6.4<0;1,0>:uw   {Compacted,I@2}
(W)     mach (1|M0)              r5.0<1>:d     r4.0<0;1,0>:d     r6.2<0;1,0>:d    {Compacted,$6.src}
        cmp (8|M0)    (eq)f0.1   null<1>:w     r1.0<1;1,0>:w     2:w              
(W)     add3 (1|M0)              r7.0<1>:d     r114.0<0;0>:d     r5.0<0;0>:d       r112.4<0>:d      {I@2}
        mov (8|M0)               r2.0<1>:f     r123.0<1;1,0>:f                  {Compacted,$3.src}
(W)     mul (1|M0)               r6.5<1>:d     r7.0<0;1,0>:d     1032:w               {Compacted,I@1}
        mov (8|M0)               r3.0<1>:f     r122.0<1;1,0>:f                  {Compacted}
        add (8|M0)               r8.0<1>:d     r6.5<0;1,0>:d     r21.0<1;1,0>:d   {Compacted,I@1}
        send.ugm (8|M0)          null     r8      r2:2    a0.0        0x22001504           {ExBSO,A@1,$7} // wr:1+2, rd:0; store.ugm.d32x2.a32.bss[a0.0]
(~f0.1) goto (8|M0)                          L15880                  L15880                
L15752:
(W)     mov (1|M0)               r2.0<1>:ud    0x2828:uw                              {$7.src}
(W)     mov (1|M0)               r4.0<1>:ud    0x2808:uw                             
(W)     send.slm (1|M0)          r3       r2      null:0  0x0            0x02108500           {A@2,$8} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     send.slm (1|M0)          r5       r4      null:0  0x0            0x02108500           {A@1,$11} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r7.0<1>:ud    r6.5<0;1,0>:d     1024:w              
        sync.nop                             null                             {Compacted,$11.dst}
(W)     mov (1|M0)               r5.1<1>:f     r3.0<0;1,0>:f                    {Compacted,$8.dst}
(W)     send.ugm (1|M0)          null     r7      r5:1    a0.0        0x22009504           {ExBSO,A@1,$12} // wr:1+1, rd:0; store.ugm.d32x2t.a32.bss[a0.0]
L15880:
        join (8|M0)                          L17280                                
L15896:
(W)     add (1|M0)               r4.0<1>:d     r6.3<0;1,0>:d     3:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                    {A@1}
(W)     mul (1|M0)               acc0.0<1>:d   r4.0<0;1,0>:d     r6.4<0;1,0>:uw   {Compacted,I@2}
(W)     mach (1|M0)              r5.0<1>:d     r4.0<0;1,0>:d     r6.2<0;1,0>:d    {Compacted,$12.src}
        cmp (8|M0)    (eq)f0.0   null<1>:w     r1.0<1;1,0>:w     3:w              
(W)     add3 (1|M0)              r7.0<1>:d     r114.0<0;0>:d     r5.0<0;0>:d       r112.4<0>:d      {I@2}
        mov (8|M0)               r2.0<1>:f     r121.0<1;1,0>:f                  {Compacted,$7.src}
(W)     mul (1|M0)               r6.5<1>:d     r7.0<0;1,0>:d     1032:w               {Compacted,I@1}
        mov (8|M0)               r3.0<1>:f     r120.0<1;1,0>:f                  {Compacted}
        add (8|M0)               r8.0<1>:d     r6.5<0;1,0>:d     r21.0<1;1,0>:d   {Compacted,I@1}
        send.ugm (8|M0)          null     r8      r2:2    a0.0        0x22001504           {ExBSO,A@1,$13} // wr:1+2, rd:0; store.ugm.d32x2.a32.bss[a0.0]
(~f0.0) goto (8|M0)                          L16160                  L16160                
L16032:
(W)     mov (1|M0)               r2.0<1>:ud    0x282C:uw                              {$13.src}
(W)     mov (1|M0)               r4.0<1>:ud    0x280C:uw                             
(W)     send.slm (1|M0)          r3       r2      null:0  0x0            0x02108500           {A@2,$14} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     send.slm (1|M0)          r5       r4      null:0  0x0            0x02108500           {A@1,$15} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r7.0<1>:ud    r6.5<0;1,0>:d     1024:w              
        sync.nop                             null                             {Compacted,$15.dst}
(W)     mov (1|M0)               r5.1<1>:f     r3.0<0;1,0>:f                    {Compacted,$14.dst}
(W)     send.ugm (1|M0)          null     r7      r5:1    a0.0        0x22009504           {ExBSO,A@1,$0} // wr:1+1, rd:0; store.ugm.d32x2t.a32.bss[a0.0]
L16160:
        join (8|M0)                          L17280                                
L16176:
(W)     add (1|M0)               r4.0<1>:d     r6.3<0;1,0>:d     4:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                    {A@1}
(W)     mul (1|M0)               acc0.0<1>:d   r4.0<0;1,0>:d     r6.4<0;1,0>:uw   {Compacted,I@2}
(W)     mach (1|M0)              r5.0<1>:d     r4.0<0;1,0>:d     r6.2<0;1,0>:d    {Compacted,$0.src}
        cmp (8|M0)    (eq)f1.1   null<1>:w     r1.0<1;1,0>:w     4:w              
(W)     add3 (1|M0)              r7.0<1>:d     r114.0<0;0>:d     r5.0<0;0>:d       r112.4<0>:d      {I@2}
        mov (8|M0)               r2.0<1>:f     r116.0<1;1,0>:f                  {Compacted,$13.src}
(W)     mul (1|M0)               r6.5<1>:d     r7.0<0;1,0>:d     1032:w               {Compacted,I@1}
        mov (8|M0)               r3.0<1>:f     r110.0<1;1,0>:f                  {Compacted}
        add (8|M0)               r8.0<1>:d     r6.5<0;1,0>:d     r21.0<1;1,0>:d   {Compacted,I@1}
        send.ugm (8|M0)          null     r8      r2:2    a0.0        0x22001504           {ExBSO,A@1,$1} // wr:1+2, rd:0; store.ugm.d32x2.a32.bss[a0.0]
(~f1.1) goto (8|M0)                          L16440                  L16440                
L16312:
(W)     mov (1|M0)               r2.0<1>:ud    0x2830:uw                              {$1.src}
(W)     mov (1|M0)               r4.0<1>:ud    0x2810:uw                             
(W)     send.slm (1|M0)          r3       r2      null:0  0x0            0x02108500           {A@2,$3} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     send.slm (1|M0)          r5       r4      null:0  0x0            0x02108500           {A@1,$4} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r7.0<1>:ud    r6.5<0;1,0>:d     1024:w              
        sync.nop                             null                             {Compacted,$4.dst}
(W)     mov (1|M0)               r5.1<1>:f     r3.0<0;1,0>:f                    {Compacted,$3.dst}
(W)     send.ugm (1|M0)          null     r7      r5:1    a0.0        0x22009504           {ExBSO,A@1,$5} // wr:1+1, rd:0; store.ugm.d32x2t.a32.bss[a0.0]
L16440:
        join (8|M0)                          L17280                                
L16456:
(W)     add (1|M0)               r4.0<1>:d     r6.3<0;1,0>:d     5:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                    {A@1}
(W)     mul (1|M0)               acc0.0<1>:d   r4.0<0;1,0>:d     r6.4<0;1,0>:uw   {Compacted,I@2}
(W)     mach (1|M0)              r5.0<1>:d     r4.0<0;1,0>:d     r6.2<0;1,0>:d    {Compacted,$5.src}
        cmp (8|M0)    (eq)f1.0   null<1>:w     r1.0<1;1,0>:w     5:w              
(W)     add3 (1|M0)              r7.0<1>:d     r114.0<0;0>:d     r5.0<0;0>:d       r112.4<0>:d      {I@2}
        mov (8|M0)               r2.0<1>:f     r109.0<1;1,0>:f                  {Compacted,$1.src}
(W)     mul (1|M0)               r6.5<1>:d     r7.0<0;1,0>:d     1032:w               {Compacted,I@1}
        mov (8|M0)               r3.0<1>:f     r108.0<1;1,0>:f                  {Compacted}
        add (8|M0)               r8.0<1>:d     r6.5<0;1,0>:d     r21.0<1;1,0>:d   {Compacted,I@1}
        send.ugm (8|M0)          null     r8      r2:2    a0.0        0x22001504           {ExBSO,A@1,$6} // wr:1+2, rd:0; store.ugm.d32x2.a32.bss[a0.0]
(~f1.0) goto (8|M0)                          L16720                  L16720                
L16592:
(W)     mov (1|M0)               r2.0<1>:ud    0x2834:uw                              {$6.src}
(W)     mov (1|M0)               r4.0<1>:ud    0x2814:uw                             
(W)     send.slm (1|M0)          r3       r2      null:0  0x0            0x02108500           {A@2,$7} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     send.slm (1|M0)          r5       r4      null:0  0x0            0x02108500           {A@1,$8} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r7.0<1>:ud    r6.5<0;1,0>:d     1024:w              
        sync.nop                             null                             {Compacted,$8.dst}
(W)     mov (1|M0)               r5.1<1>:f     r3.0<0;1,0>:f                    {Compacted,$7.dst}
(W)     send.ugm (1|M0)          null     r7      r5:1    a0.0        0x22009504           {ExBSO,A@1,$11} // wr:1+1, rd:0; store.ugm.d32x2t.a32.bss[a0.0]
L16720:
        join (8|M0)                          L17280                                
L16736:
(W)     add (1|M0)               r4.0<1>:d     r6.3<0;1,0>:d     6:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                    {A@1}
(W)     mul (1|M0)               acc0.0<1>:d   r4.0<0;1,0>:d     r6.4<0;1,0>:uw   {Compacted,I@2}
(W)     mach (1|M0)              r5.0<1>:d     r4.0<0;1,0>:d     r6.2<0;1,0>:d    {Compacted,$11.src}
        cmp (8|M0)    (eq)f0.1   null<1>:w     r1.0<1;1,0>:w     6:w              
(W)     add3 (1|M0)              r7.0<1>:d     r114.0<0;0>:d     r5.0<0;0>:d       r112.4<0>:d      {I@2}
        mov (8|M0)               r2.0<1>:f     r107.0<1;1,0>:f                  {Compacted,$6.src}
(W)     mul (1|M0)               r6.5<1>:d     r7.0<0;1,0>:d     1032:w               {Compacted,I@1}
        mov (8|M0)               r3.0<1>:f     r106.0<1;1,0>:f                  {Compacted}
        add (8|M0)               r8.0<1>:d     r6.5<0;1,0>:d     r21.0<1;1,0>:d   {Compacted,I@1}
        send.ugm (8|M0)          null     r8      r2:2    a0.0        0x22001504           {ExBSO,A@1,$12} // wr:1+2, rd:0; store.ugm.d32x2.a32.bss[a0.0]
(~f0.1) goto (8|M0)                          L17000                  L17000                
L16872:
(W)     mov (1|M0)               r2.0<1>:ud    0x2838:uw                              {$12.src}
(W)     mov (1|M0)               r4.0<1>:ud    0x2818:uw                             
(W)     send.slm (1|M0)          r3       r2      null:0  0x0            0x02108500           {A@2,$13} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     send.slm (1|M0)          r5       r4      null:0  0x0            0x02108500           {A@1,$14} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r7.0<1>:ud    r6.5<0;1,0>:d     1024:w              
        sync.nop                             null                             {Compacted,$14.dst}
(W)     mov (1|M0)               r5.1<1>:f     r3.0<0;1,0>:f                    {Compacted,$13.dst}
(W)     send.ugm (1|M0)          null     r7      r5:1    a0.0        0x22009504           {ExBSO,A@1,$15} // wr:1+1, rd:0; store.ugm.d32x2t.a32.bss[a0.0]
L17000:
        join (8|M0)                          L17280                                
L17016:
(W)     add (1|M0)               r4.0<1>:d     r6.3<0;1,0>:d     7:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                    {A@1}
(W)     mul (1|M0)               acc0.0<1>:d   r4.0<0;1,0>:d     r6.4<0;1,0>:uw   {Compacted,I@2}
(W)     mach (1|M0)              r5.0<1>:d     r4.0<0;1,0>:d     r6.2<0;1,0>:d    {Compacted,$15.src}
        cmp (8|M0)    (eq)f0.0   null<1>:w     r1.0<1;1,0>:w     7:w              
(W)     add3 (1|M0)              r7.0<1>:d     r114.0<0;0>:d     r5.0<0;0>:d       r112.4<0>:d      {I@2}
        mov (8|M0)               r2.0<1>:f     r117.0<1;1,0>:f                  {Compacted,$12.src}
(W)     mul (1|M0)               r6.0<1>:d     r7.0<0;1,0>:d     1032:w               {Compacted,I@1}
        mov (8|M0)               r3.0<1>:f     r105.0<1;1,0>:f                  {Compacted}
        add (8|M0)               r8.0<1>:d     r6.0<0;1,0>:d     r21.0<1;1,0>:d   {Compacted,I@1}
        send.ugm (8|M0)          null     r8      r2:2    a0.0        0x22001504           {ExBSO,A@1,$0} // wr:1+2, rd:0; store.ugm.d32x2.a32.bss[a0.0]
(~f0.0) goto (8|M0)                          L17280                  L17280                
L17152:
(W)     mov (1|M0)               r2.0<1>:ud    0x283C:uw                              {$0.src}
(W)     mov (1|M0)               r4.0<1>:ud    0x281C:uw                             
(W)     send.slm (1|M0)          r3       r2      null:0  0x0            0x02108500           {A@2,$1} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     send.slm (1|M0)          r5       r4      null:0  0x0            0x02108500           {A@1,$3} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r7.0<1>:ud    r6.0<0;1,0>:d     1024:w              
        sync.nop                             null                             {Compacted,$3.dst}
(W)     mov (1|M0)               r5.1<1>:f     r3.0<0;1,0>:f                    {Compacted,$1.dst}
(W)     send.ugm (1|M0)          null     r7      r5:1    a0.0        0x22009504           {ExBSO,A@1,$4} // wr:1+1, rd:0; store.ugm.d32x2t.a32.bss[a0.0]
L17280:
        join (8|M0)                          L17296                                
L17296:
(W)     mov (8|M0)               r127.0<1>:f   r102.0<1;1,0>:f                  {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L17320:
(W)     mov (16|M0)              null<1>:ud    0xAB7485E:ud                             
(W)     mov (16|M0)              null<1>:ud    0xF30D25E3:ud                             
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
