// Variant grf256: the shipped attn_qsa_nvfp4.cl compiled with -cl-intel-256-GRF-per-thread (256 GRF, was 128); not hand-edited.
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
(W)     mov (8|M0)               r9.0<1>:ud    r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     mul (1|M0)               acc0.0<1>:d   r9.6<0;1,0>:d     r5.6<0;1,0>:uw   {A@1}
(W)     mov (1|M0)               a0.0<1>:ud    r6.7<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r6.2<0;1,0>:d     0:w              
(W)     mach (1|M0)              r7.0<1>:d     r9.6<0;1,0>:d     r5.3<0;1,0>:d   
(W)     mov (1|M0)               r212.6<1>:d   r9.1<0;1,0>:d                   
(W)     mov (1|M0)               r212.2<1>:d   r9.7<0;1,0>:d                   
(W)     shl (1|M0)               r5.0<1>:d     r7.0<0;1,0>:d     3:w               {Compacted,I@3}
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r6.4<0;1,0>:uw   {Compacted,I@1}
(W)     mach (1|M0)              r213.0<1>:d   r5.0<0;1,0>:d     r6.2<0;1,0>:d    {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r9.6<0;1,0>:d     r5.4<0;1,0>:uw  
(W)     mach (1|M0)              r216.0<1>:d   r9.6<0;1,0>:d     r5.2<0;1,0>:d   
(W)     shl (1|M0)               r212.0<1>:ud  r216.0<0;1,0>:d   2:w               {I@1}
(W)     send.ugm (1|M0)          r5       r212    null:0  a0.0        0x22108500           {ExBSO,A@1,$3} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     mov (1|M0)               r212.5<1>:d   r5.0<0;1,0>:d                    {$3.dst}
(W)     add (1|M0)               r5.0<1>:d     r212.5<0;1,0>:d   63:w               {Compacted,I@1}
(W)     shr (1|M0)               r212.4<1>:ud  r5.0<0;1,0>:ud    6:w               {I@1}
(~f1.0) goto (8|M0)                          L576                  L576                
L544:
(W)     mov (1|M0)               r5.2<1>:d     -1:w                              
        goto (8|M0)                          L576                  L984                
L576:
        join (8|M0)                          L984                                
L592:
(W)     add (1|M0)               r213.1<1>:d   r212.4<0;1,0>:d   r6.2<0;1,0>:d    {I@5}
(W)     add3 (1|M0)              r7.1<1>:d     r212.4<0;0>:d     r6.2<0;0>:d       -1:w              
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r5.7<1>:f     r6.2<0;1,0>:ud                   {A@1}
(W)     mov (1|M0)               r5.6<1>:f     r7.1<0;1,0>:ud                   {I@2}
(W)     mov (1|M0)               r5.0<1>:ud    r5.7<0;1,0>:f                    {F@2}
(W)     math.inv (1|M0)          r212.3<1>:f   r5.7<0;1,0>:f                    {$4}
(W)     add (1|M0)               r212.0<1>:d   r6.2<0;1,0>:d     -r5.0<0;1,0>:d   {Compacted,I@1}
(W)     mov (1|M0)               r5.0<1>:f     0xB4C00000:f                               {Compacted,I@1}
        sync.nop                             null                             {Compacted,$4.dst}
(W)     mad (1|M0)               r212.7<1>:f   r212.3<0;0>:f     r5.0<0;0>:f       r212.3<0>:f      {F@1}
(W)     mov (1|M0)               r5.0<1>:ud    r5.6<0;1,0>:f                    {F@1}
(W)     mul (1|M0)               r7.1<1>:f     r5.6<0;1,0>:f     r212.7<0;1,0>:f 
(W)     add3 (1|M0)              r212.1<1>:d   r213.1<0;0>:d     -r5.0<0;0>:d      -1:w               {I@1}
(W)     mov (1|M0)               r5.0<1>:f     r212.0<0;1,0>:ud                 {Compacted,I@1}
(W)     mov (1|M0)               r212.3<1>:ud  r7.1<0;1,0>:f                    {F@2}
(W)     mov (1|M0)               r5.1<1>:f     r212.1<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r212.0<1>:f   r212.3<0;1,0>:ud                 {Compacted,I@1}
(W)     mad (1|M0)               r5.6<1>:f     r5.6<0;0>:f       r212.0<0;0>:f     -r5.7<0>:f       {F@1}
(W)     mad (1|M0)               r5.0<1>:f     r5.1<0;0>:f       r212.0<0;0>:f     -r5.0<0>:f       {Compacted}
(W)     add (1|M0)               r5.0<1>:f     r5.6<0;1,0>:f     r5.0<0;1,0>:f    {Compacted,F@1}
(W)     mul (1|M0)               r5.0<1>:f     r212.7<0;1,0>:f   r5.0<0;1,0>:f    {Compacted,F@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r5.1<1>:ud    r5.0<0;1,0>:f                    {A@1}
(W)     add (1|M0)               r5.0<1>:d     r5.1<0;1,0>:d     r212.3<0;1,0>:d  {I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r6.4<0;1,0>:uw   {Compacted,I@1}
(W)     mach (1|M0)              r5.0<1>:d     r5.0<0;1,0>:d     r6.2<0;1,0>:d    {Compacted}
(W)     add3 (1|M0)              r5.0<1>:d     r213.1<0;0>:d     -r5.0<0;0>:d      -1:w               {I@1}
(W)     cmp (1|M0)    (ge)f1.1   r5.0<1>:ud    r5.0<0;1,0>:ud    r6.2<0;1,0>:ud   {I@1}
(W)     add3 (1|M0)              r5.2<1>:d     r5.1<0;0>:d       r212.3<0;0>:d     -r5.0<0>:d       {I@1}
L984:
        join (8|M0)                          L1000                                
L1000:
(W)     mul (1|M0)               acc0.0<1>:d   r212.2<0;1,0>:d   r5.4<0;1,0>:uw   {I@2}
        mov (8|M0)               r102.0<1>:d   r1.0<1;1,0>:uw                   {$0.dst}
(W)     mach (1|M0)              r212.0<1>:d   r212.2<0;1,0>:d   r5.2<0;1,0>:d   
(W)     add (1|M0)               r5.0<1>:d     r212.0<0;1,0>:d   r5.2<0;1,0>:d    {Compacted,I@1}
(W)     sel (1|M0)    (lt)f0.0   r212.4<1>:ud  r212.4<0;1,0>:ud  r5.0<0;1,0>:ud   {I@1}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r212.0<0;1,0>:ud  r212.4<0;1,0>:ud {I@1}
(f0.1)  goto (8|M0)                          L1288                  L1288                
L1104:
        cmp (8|M0)    (lt)f0.0   null<1>:uw    r1.0<1;1,0>:uw    0x8:uw             
(~f0.0) goto (8|M0)                          L1288                  L17160                
L1136:
(W)     shl (1|M0)               r5.0<1>:d     r212.6<0;1,0>:d   3:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                    {A@1}
        mov (8|M0)               r2.0<1>:f     -inf:f                               {Compacted}
        mov (8|M0)               r3.0<1>:d     0:w                               {$1.dst}
        or (8|M0)                r4.0<1>:d     r5.0<0;1,0>:d     r102.0<1;1,0>:d  {Compacted,I@3}
(W)     mov (1|M0)               r5.0<1>:d     1024:w                              
(W)     mul (8|M0)               acc0.0<1>:d   r4.0<1;1,0>:d     r6.4<0;1,0>:uw   {Compacted,I@2}
        mach (8|M0)              r4.0<1>:d     r4.0<1;1,0>:d     r6.2<0;1,0>:d    {Compacted}
        add3 (8|M0)              r8.0<1>:d     r213.0<0;0>:d     r4.0<1;0>:d       r212.2<0>:d      {I@1}
        mad (8|M0)               r4.0<1>:d     r5.0<0;0>:w       r8.0<1;0>:d       1032:w               {I@1}
        send.ugm (8|M0)          null     r4      r2:2    a0.0        0x22001504           {ExBSO,A@1,$5} // wr:1+2, rd:0; store.ugm.d32x2.a32.bss[a0.0]
        goto (8|M0)                          L1288                  L17160                
L1288:
        join (8|M0)                          L17160                                
L1304:
        cmp (8|M0)    (lt)f1.1   null<1>:uw    r1.0<1;1,0>:uw    0x200:uw             
(W)     mov (8|M0)               r111.0<1>:w   0x76543210:v                              
(~f1.1) goto (8|M0)                          L2296                  L2296                
L1352:
(W)     add (1|M0)               r5.0<1>:d     r7.0<0;1,0>:d     r212.6<0;1,0>:d  {Compacted}
        shr (8|M0)               r2.0<1>:ud    r102.0<1;1,0>:ud  3:w               {$5.src}
(W)     mov (1|M0)               a0.0<1>:ud    r6.3<0;1,0>:d                    {A@1}
        shl (8|M0)               r3.0<1>:w     r1.0<1;1,0>:w     3:w               {$1.dst}
        and (8|M0)               r4.0<1>:d     r102.0<1;1,0>:d   448:w               {Compacted}
(W)     shl (1|M0)               r5.0<1>:d     r5.0<0;1,0>:d     9:w               {Compacted,I@5}
        and (8|M0)               r7.0<1>:d     r2.0<1;1,0>:d     7:w               {Compacted,I@5}
        cmp (8|M0)    (lt)f1.0   null<1>:uw    r1.0<1;1,0>:uw    0x180:uw             
        and (8|M0)               r3.0<1>:w     r3.0<1;1,0>:w     56:w               {I@5}
        or (8|M0)                acc0.0<1>:d   r5.0<0;1,0>:d     r102.0<1;1,0>:d  {I@4}
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   4:w              
        send.ugm (8|M0)          r10      r2      null:0  a0.0        0x22403500           {ExBSO,A@1,$6} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        mov (8|M0)               r2.0<1>:d     r3.0<1;1,0>:uw                   {$6.src}
        bfn.0xFE (8|M0)          r3.0<1>:ud    r4.0<1;0>:ud      r2.0<1;0>:ud      r7.0<1>:ud       {I@1} // s0|s1|s2
        shl (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     4:w               {Compacted,I@1}
        send.slm (8|M0)          null     r3      r10:4   0x0            0x02003504           {A@1,$6} // wr:1+4, rd:0; store.slm.d32x4.a32
(~f1.0) goto (8|M0)                          L2032                  L2032                
L1584:
        add (8|M0)               acc0.0<1>:d   r102.0<1;1,0>:d   128:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.3<0;1,0>:d                    {A@1}
        cmp (8|M0)    (lt)f0.1   null<1>:uw    r1.0<1;1,0>:uw    0x100:uw             
        or (8|M0)                acc2.0<1>:d   acc0.0<1;1,0>:d   r5.0<0;1,0>:d   
        and (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   448:w              
        shl (8|M0)               r3.0<1>:d     acc2.0<1;1,0>:d   4:w               {$6.src}
        send.ugm (8|M0)          r10      r3      null:0  a0.0        0x22403500           {ExBSO,A@1,$7} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        bfn.0xFE (8|M0)          r3.0<1>:ud    r4.0<1;0>:ud      r2.0<1;0>:ud      r7.0<1>:ud       {$7.src} // s0|s1|s2
        shl (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     4:w               {Compacted,I@1}
        send.slm (8|M0)          null     r3      r10:4   0x0            0x02003504           {A@1,$7} // wr:1+4, rd:0; store.slm.d32x4.a32
(~f0.1) goto (8|M0)                          L2032                  L2032                
L1744:
        add (8|M0)               acc0.0<1>:d   r102.0<1;1,0>:d   256:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.3<0;1,0>:d                    {A@1}
        cmp (8|M0)    (lt)f0.0   null<1>:uw    r1.0<1;1,0>:uw    0x80:uw             
        or (8|M0)                acc2.0<1>:d   acc0.0<1;1,0>:d   r5.0<0;1,0>:d   
        and (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   448:w              
        shl (8|M0)               r3.0<1>:d     acc2.0<1;1,0>:d   4:w               {$7.src}
        send.ugm (8|M0)          r10      r3      null:0  a0.0        0x22403500           {ExBSO,A@1,$8} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        bfn.0xFE (8|M0)          r3.0<1>:ud    r4.0<1;0>:ud      r2.0<1;0>:ud      r7.0<1>:ud       {$8.src} // s0|s1|s2
        shl (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     4:w               {Compacted,I@1}
        send.slm (8|M0)          null     r3      r10:4   0x0            0x02003504           {A@1,$8} // wr:1+4, rd:0; store.slm.d32x4.a32
(~f0.0) goto (8|M0)                          L2032                  L2032                
L1904:
        add (8|M0)               acc0.0<1>:d   r102.0<1;1,0>:d   384:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.3<0;1,0>:d                    {A@1}
        or (8|M0)                acc2.0<1>:d   acc0.0<1;1,0>:d   r5.0<0;1,0>:d   
        and (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   448:w              
        shl (8|M0)               r3.0<1>:d     acc2.0<1;1,0>:d   4:w               {$8.src}
        bfn.0xFE (8|M0)          r2.0<1>:ud    r4.0<1;0>:ud      r2.0<1;0>:ud      r7.0<1>:ud       {I@2} // s0|s1|s2
        send.ugm (8|M0)          r10      r3      null:0  a0.0        0x22403500           {ExBSO,A@2,$9} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        shl (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     4:w               {Compacted,I@1}
        send.slm (8|M0)          null     r2      r10:4   0x0            0x02003504           {A@1,$9} // wr:1+4, rd:0; store.slm.d32x4.a32
L2032:
        join (8|M0)                          L2296                                
L2048:
        cmp (8|M0)    (lt)f1.1   null<1>:uw    r1.0<1;1,0>:uw    0x8:uw             
(~f1.1) goto (8|M0)                          L2296                  L2296                
L2080:
        sync.allrd                           ($7,$8)                
        shl (8|M0)               r3.0<1>:w     r1.0<1;1,0>:w     2:w               {$6.src}
        sync.nop                             null                             {Compacted,$9.src}
        or (8|M0)                r2.0<1>:w     r3.0<1;1,0>:w     10240:w               {I@1}
        mov (8|M0)               r4.0<1>:ud    r2.0<1;1,0>:uw                   {I@1}
        mov (8|M0)               r2.0<1>:f     -inf:f                               {Compacted,I@1}
        send.slm (8|M0)          null     r4      r2:1    0x0            0x02000504           {A@1,$10} // wr:1+1, rd:0; store.slm.d32.a32
        or (8|M0)                r2.0<1>:w     r3.0<1;1,0>:w     10272:w               {$10.src}
        or (8|M0)                r3.0<1>:w     r3.0<1;1,0>:w     10304:w              
        mov (8|M0)               r4.0<1>:ud    r2.0<1;1,0>:uw                   {I@2}
        mov (8|M0)               r2.0<1>:f     0.0:f                               {Compacted,I@1}
        mov (8|M0)               r3.0<1>:ud    r3.0<1;1,0>:uw                  
        sync.nop                             null                             {Compacted,F@1}
        send.slm (8|M0)          null     r4      r2:1    0x0            0x02000504           {$11} // wr:1+1, rd:0; store.slm.d32.a32
        mov (8|M0)               r2.0<1>:f     1.0:f                               {Compacted,$11.src}
        send.slm (8|M0)          null     r3      r2:1    0x0            0x02000504           {A@1,$12} // wr:1+1, rd:0; store.slm.d32.a32
L2296:
        join (8|M0)                          L17160                                
L2312:
(W)     mul (1|M0)               r111.4<1>:d   r5.3<0;1,0>:d     144:w              
        sync.allrd                           ($5,$9,$12)                
(W)     send.slm (1|M0)          r2       r9      null:0  0x0            0x0210001F           {$13} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$13.dst}
(W)     mov (1|M0)               r2.2<1>:f     0.0:f                               {Compacted,I@1}
(W)     mov (2|M0)               r2.10<1>:ub   r9.11<0;1,0>:ub                  {F@1}
(W)     send.gtwy (1|M0)         null     r2      null:0  0x0            0x02000004           {A@1,$14} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     mov (1|M0)               r212.3<1>:d   r9.8<0;1,0>:ub                  
        mov (8|M0)               r210.0<1>:d   r111.0<1;1,0>:uw                
        shl (8|M0)               r211.0<1>:d   r102.0<1;1,0>:d   2:w               {Compacted}
(W)     mul (1|M0)               r5.6<1>:d     r212.6<0;1,0>:d   144:w              
        shl (8|M0)               r5.0<1>:w     r111.0<1;1,0>:w   4:w              
        sync.allrd                           ($6,$7,$8)                
        shr (8|M0)               r3.0<1>:ud    r102.0<1;1,0>:ud  3:w               {$1.dst}
(W)     shl (1|M0)               r111.5<1>:d   r212.3<0;1,0>:d   2:w               {I@6}
        shl (8|M0)               r8.0<1>:d     r210.0<1;1,0>:d   4:w               {Compacted,I@6}
        shl (8|M0)               r2.0<1>:d     r210.0<1;1,0>:d   1:w               {Compacted,$14.src}
        cmp (8|M0)    (eq)f0.1   null<1>:w     r111.0<1;1,0>:w   0:w              
(W)     cmp (8|M0)    (lt)f0.0   null<1>:uw    r9.8<0;1,0>:ub    0x8:uw             
        mov (8|M0)               r128.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r127.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r126.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r125.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r124.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r123.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r122.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r121.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r120.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r119.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r118.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r117.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r116.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r115.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r114.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r113.0<1>:f   0.0:f                               {Compacted}
        add (8|M0)               r211.0<1>:d   r211.0<1;1,0>:d   10336:w               {I@7}
(W)     add (1|M0)               r111.7<1>:d   r5.6<0;1,0>:d     r5.4<0;1,0>:d    {I@7}
(W)     add (1|M0)               r111.6<1>:d   r5.6<0;1,0>:d     r5.5<0;1,0>:d   
        mov (8|M0)               r135.0<1>:d   r5.0<1;1,0>:uw                   {I@7}
        add (8|M0)               r130.0<1>:d   r3.0<1;1,0>:d     128:w               {Compacted,I@7}
(W)     or (1|M0)                r215.0<1>:d   r111.5<0;1,0>:d   10240:w               {I@7}
(W)     add (1|M0)               r217.0<1>:d   r111.5<0;1,0>:d   10304:w              
(W)     add (1|M0)               r214.0<1>:d   r111.5<0;1,0>:d   10272:w              
        add (8|M0)               r209.0<1>:d   r8.0<1;1,0>:d     1024:w               {Compacted}
        add (8|M0)               r208.0<1>:d   r8.0<1;1,0>:d     2048:w              
        add (8|M0)               r207.0<1>:d   r8.0<1;1,0>:d     3072:w              
        add (8|M0)               r206.0<1>:d   r8.0<1;1,0>:d     4096:w              
        add (8|M0)               r205.0<1>:d   r8.0<1;1,0>:d     5120:w              
        add (8|M0)               r204.0<1>:d   r8.0<1;1,0>:d     6144:w              
        add (8|M0)               r203.0<1>:d   r8.0<1;1,0>:d     7168:w              
        add (8|M0)               r202.0<1>:d   r8.0<1;1,0>:d     128:w               {Compacted}
        add (8|M0)               r201.0<1>:d   r8.0<1;1,0>:d     1152:w               {Compacted}
        add (8|M0)               r200.0<1>:d   r8.0<1;1,0>:d     2176:w              
        add (8|M0)               r199.0<1>:d   r8.0<1;1,0>:d     3200:w              
        add (8|M0)               r195.0<1>:d   r8.0<1;1,0>:d     4224:w              
        add (8|M0)               r194.0<1>:d   r8.0<1;1,0>:d     5248:w              
        add (8|M0)               r193.0<1>:d   r8.0<1;1,0>:d     6272:w              
        add (8|M0)               r192.0<1>:d   r8.0<1;1,0>:d     7296:w              
        add (8|M0)               r191.0<1>:d   r8.0<1;1,0>:d     256:w               {Compacted}
        add (8|M0)               r190.0<1>:d   r8.0<1;1,0>:d     1280:w               {Compacted}
        add (8|M0)               r189.0<1>:d   r8.0<1;1,0>:d     2304:w              
        add (8|M0)               r187.0<1>:d   r8.0<1;1,0>:d     3328:w              
        add (8|M0)               r185.0<1>:d   r8.0<1;1,0>:d     4352:w              
        add (8|M0)               r184.0<1>:d   r8.0<1;1,0>:d     5376:w              
        add (8|M0)               r183.0<1>:d   r8.0<1;1,0>:d     6400:w              
        add (8|M0)               r182.0<1>:d   r8.0<1;1,0>:d     7424:w              
        add (8|M0)               r179.0<1>:d   r8.0<1;1,0>:d     384:w               {Compacted}
        add (8|M0)               r172.0<1>:d   r8.0<1;1,0>:d     1408:w               {Compacted}
        add (8|M0)               r171.0<1>:d   r8.0<1;1,0>:d     2432:w              
        add (8|M0)               r170.0<1>:d   r8.0<1;1,0>:d     3456:w              
        add (8|M0)               r169.0<1>:d   r8.0<1;1,0>:d     4480:w              
        add (8|M0)               r168.0<1>:d   r8.0<1;1,0>:d     5504:w              
        add (8|M0)               r167.0<1>:d   r8.0<1;1,0>:d     6528:w              
        add (8|M0)               r166.0<1>:d   r8.0<1;1,0>:d     7552:w              
        add (8|M0)               r165.0<1>:d   r8.0<1;1,0>:d     512:w               {Compacted}
        add (8|M0)               r163.0<1>:d   r8.0<1;1,0>:d     1536:w               {Compacted}
        add (8|M0)               r162.0<1>:d   r8.0<1;1,0>:d     2560:w              
        add (8|M0)               r161.0<1>:d   r8.0<1;1,0>:d     3584:w              
        add (8|M0)               r160.0<1>:d   r8.0<1;1,0>:d     4608:w              
        add (8|M0)               r159.0<1>:d   r8.0<1;1,0>:d     5632:w              
        add (8|M0)               r158.0<1>:d   r8.0<1;1,0>:d     6656:w              
        add (8|M0)               r157.0<1>:d   r8.0<1;1,0>:d     7680:w              
        add (8|M0)               r156.0<1>:d   r8.0<1;1,0>:d     640:w               {Compacted}
        add (8|M0)               r155.0<1>:d   r8.0<1;1,0>:d     1664:w               {Compacted}
        add (8|M0)               r154.0<1>:d   r8.0<1;1,0>:d     2688:w              
        add (8|M0)               r153.0<1>:d   r8.0<1;1,0>:d     3712:w              
        add (8|M0)               r152.0<1>:d   r8.0<1;1,0>:d     4736:w              
        add (8|M0)               r151.0<1>:d   r8.0<1;1,0>:d     5760:w              
        add (8|M0)               r150.0<1>:d   r8.0<1;1,0>:d     6784:w              
        add (8|M0)               r149.0<1>:d   r8.0<1;1,0>:d     7808:w              
        add (8|M0)               r148.0<1>:d   r8.0<1;1,0>:d     768:w               {Compacted}
        add (8|M0)               r147.0<1>:d   r8.0<1;1,0>:d     1792:w               {Compacted}
        add (8|M0)               r146.0<1>:d   r8.0<1;1,0>:d     2816:w              
        add (8|M0)               r145.0<1>:d   r8.0<1;1,0>:d     3840:w              
        add (8|M0)               r144.0<1>:d   r8.0<1;1,0>:d     4864:w              
        add (8|M0)               r143.0<1>:d   r8.0<1;1,0>:d     5888:w              
        add (8|M0)               r142.0<1>:d   r8.0<1;1,0>:d     6912:w              
        add (8|M0)               r141.0<1>:d   r8.0<1;1,0>:d     7936:w              
        add (8|M0)               r140.0<1>:d   r8.0<1;1,0>:d     896:w               {Compacted}
        add (8|M0)               r139.0<1>:d   r8.0<1;1,0>:d     1920:w               {Compacted}
        add (8|M0)               r138.0<1>:d   r8.0<1;1,0>:d     2944:w              
        add (8|M0)               r137.0<1>:d   r8.0<1;1,0>:d     3968:w              
        add (8|M0)               r136.0<1>:d   r8.0<1;1,0>:d     4992:w              
        add (8|M0)               r133.0<1>:d   r8.0<1;1,0>:d     6016:w              
        add (8|M0)               r129.0<1>:d   r8.0<1;1,0>:d     7040:w              
        add (8|M0)               r7.0<1>:d     r8.0<1;1,0>:d     8064:w              
        add (8|M0)               r131.0<1>:d   r2.0<1;1,0>:d     128:w               {Compacted}
L3744:
(W)     shl (1|M0)               r212.7<1>:d   r212.0<0;1,0>:d   6:w               {Compacted}
(W)     add (1|M0)               r212.1<1>:d   r212.5<0;1,0>:d   -r212.7<0;1,0>:d {I@1}
(W)     sel (1|M0)    (lt)f0.0   r111.1<1>:ud  r212.1<0;1,0>:ud  0x40:uw              {I@1}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r111.1<0;1,0>:ud  r102.0<1;1,0>:ud {I@1}
(~f1.0) goto (8|M0)                          L3912                  L3912                
L3816:
        add3 (8|M0)              acc0.0<1>:d   r216.0<0;0>:d     r102.0<1;0>:d     r212.7<0>:d     
(W)     mov (1|M0)               a0.0<1>:ud    r6.7<0;1,0>:d                    {A@1}
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w              
        add (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     4:w               {Compacted,I@1}
        sync.nop                             null                             {Compacted,$15.src}
        send.ugm (8|M0)          r2       r3      null:0  a0.0        0x22100500           {ExBSO,A@1,$0} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.slm (8|M0)          null     r211    r2:1    0x0            0x02000504           {$0} // wr:1+1, rd:0; store.slm.d32.a32
L3912:
        join (8|M0)                          L14536                                
L3928:
        sync.allrd                           ($0,$15)                
(W)     send.slm (1|M0)          r2       r9      null:0  0x0            0x0210001F           {$1} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$1.dst}
(W)     mov (1|M0)               r2.2<1>:f     0.0:f                               {Compacted,I@1}
(W)     mov (2|M0)               r2.10<1>:ub   r9.11<0;1,0>:ub                  {F@1}
(W)     send.gtwy (1|M0)         null     r2      null:0  0x0            0x02000004           {A@1,$2} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r111.1<0;1,0>:ud  r212.3<0;1,0>:ud
(W)     mov (1|M0)               r111.0<1>:f   -7.052966e-38:f                               {Compacted}
(~f1.0) goto (8|M0)                          L12368                  L12368                
L4072:
(W)     mov (1|M0)               r111.3<1>:f   7.052966e-38:f                               {Compacted}
(W)     mov (1|M0)               r111.2<1>:d   r212.3<0;1,0>:d                 
L4096:
(W)     shl (1|M0)               r212.7<1>:d   r111.2<0;1,0>:d   2:w               {I@1}
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:d                    {A@1}
        send.slm (8|M0)          r106     r8      null:0  0x0            0x02403500           {$4} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r218     r202    null:0  0x0            0x02403500           {$5} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r230     r209    null:0  0x0            0x02403500           {$6} // wr:1+0, rd:4; load.slm.d32x4.a32
        sync.allrd                           ($2,$3)                
(W)     add (1|M0)               r2.0<1>:d     r212.7<0;1,0>:d   10336:w               {I@2}
        send.slm (8|M0)          r234     r208    null:0  0x0            0x02403500           {$7} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r242     r207    null:0  0x0            0x02403500           {$8} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r238     r206    null:0  0x0            0x02403500           {$9} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r250     r205    null:0  0x0            0x02403500           {$10} // wr:1+0, rd:4; load.slm.d32x4.a32
(W)     send.slm (1|M0)          r3       r2      null:0  0x0            0x02108500           {A@1,$11} // wr:1+0, rd:1; load.slm.d32x1t.a32
        send.slm (8|M0)          r246     r204    null:0  0x0            0x02403500           {$12} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r222     r203    null:0  0x0            0x02403500           {$13} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r226     r201    null:0  0x0            0x02403500           {$14} // wr:1+0, rd:4; load.slm.d32x4.a32
(W)     mul (1|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r111.8<0;1,0>:uw {Compacted,$11.dst}
(W)     mach (1|M0)              r2.0<1>:d     r3.0<0;1,0>:d     r111.4<0;1,0>:d  {Compacted}
        add3 (8|M0)              r3.0<1>:d     r2.0<0;0>:d       r111.7<0;0>:d     r135.0<1>:d      {I@1}
        add3 (8|M0)              r2.0<1>:d     r2.0<0;0>:d       r111.7<0;0>:d     r131.0<1>:d     
        send.ugm (8|M0)          r66      r3      null:0  a0.0        0x22403500           {ExBSO,A@2,$1} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r11      r2      null:0  a0.0        0x22100B00           {ExBSO,A@1,$11} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        shr (8|M0)               r4.0<1>:ud    r66.0<1;1,0>:ud   12:w               {$1.dst}
        shr (8|M0)               r5.0<1>:ud    r66.0<1;1,0>:ud   8:w              
        and (8|M0)               r3.0<1>:d     r11.0<2;1,0>:uw   255:w               {$11.dst}
        shr (8|M0)               r20.0<1>:ud   r66.0<1;1,0>:ud   4:w              
        shr (8|M0)               r21.0<1>:ud   r67.0<1;1,0>:ud   12:w              
        and (8|M0)               acc0.0<1>:d   r4.0<1;1,0>:d     15:w               {Compacted,I@5}
        and (8|M0)               acc2.0<1>:d   r5.0<1;1,0>:d     15:w               {Compacted,I@5}
        shl (8|M0)               r10.0<1>:d    r3.0<1;1,0>:d     20:w               {Compacted,I@5}
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r3.0<1;1,0>:ud    0x7:uw             
        mov (8|M0)               r2.0<1>:f     r3.0<1;1,0>:ud                   {Compacted}
        shl (8|M0)               r14.0<1>:d    acc0.0<1;1,0>:d   22:w              
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   28:w              
        and (8|M0)               acc0.0<1>:d   r20.0<1;1,0>:d    15:w               {Compacted,I@7}
        shl (8|M0)               r15.0<1>:d    acc2.0<1;1,0>:d   22:w              
        add (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    1006632960:d               {I@6}
        shl (8|M0)               r5.0<1>:d     acc2.0<1;1,0>:d   28:w              
        shr (8|M0)               r29.0<1>:ud   r66.0<1;1,0>:ud   24:w              
        cmp (8|M0)    (eq)f1.0   null<1>:d     r3.0<1;1,0>:d     127:w              
        and (8|M0)               acc2.0<1>:d   r21.0<1;1,0>:d    15:w               {Compacted}
        bfn.0xE0 (8|M0)          r3.0<1>:ud    r14.0<1;0>:ud     r4.0<1;0>:ud      r111.0<0>:ud     {A@1} // (s0|s1)&s2
        mul (8|M0)               r2.0<1>:f     r2.0<1;1,0>:f     1.953125e-03:f               {Compacted}
        shl (8|M0)               r14.0<1>:d    acc0.0<1;1,0>:d   22:w              
        shr (8|M0)               acc4.0<1>:ud  r66.0<1;1,0>:ud   6:w              
        and (8|M0)               r33.0<1>:d    r66.0<1;1,0>:d    -2147483648:d              
        shr (8|M0)               r4.0<1>:ud    r66.0<1;1,0>:ud   20:w              
        bfn.0xE0 (8|M0)          r13.0<1>:ud   r15.0<1;0>:ud     r5.0<1;0>:ud      r111.0<0>:ud     {I@7} // (s0|s1)&s2
(f1.1)  mov (8|M0)               r2.0<1>:ud    r10.0<1;1,0>:ud                  {F@1}
        shl (8|M0)               r20.0<1>:d    acc0.0<1;1,0>:d   28:w              
        shr (8|M0)               r24.0<1>:ud   r67.0<1;1,0>:ud   8:w              
        and (8|M0)               acc0.0<1>:d   r66.0<1;1,0>:d    15:w               {Compacted}
        shl (8|M0)               r15.0<1>:d    r29.0<1;1,0>:d    22:w               {Compacted}
        shl (8|M0)               r18.0<1>:d    acc2.0<1;1,0>:d   22:w              
        shl (8|M0)               r29.0<1>:d    r29.0<1;1,0>:d    28:w               {Compacted}
        shr (8|M0)               r5.0<1>:ud    r66.0<1;1,0>:ud   16:w              
        shl (8|M0)               r21.0<1>:d    acc2.0<1;1,0>:d   28:w              
        shr (8|M0)               r25.0<1>:ud   r67.0<1;1,0>:ud   4:w              
        mul (8|M0)               acc2.0<1>:f   r3.0<1;1,0>:f     8.507059e+37:f               {Compacted,I@2}
        bfn.0xF8 (8|M0)          r33.0<1>:ud   acc4.0<1;0>:ud    r111.3<0;0>:ud    r33.0<1>:ud      // s0&s1|s2
        and (8|M0)               acc4.0<1>:d   r4.0<1;1,0>:d     15:w               {Compacted}
(~f1.0) sel (8|M0)               r74.0<1>:f    r2.0<1;1,0>:f     qnan(0x3FFFFF):f              
        bfn.0xE0 (8|M0)          r16.0<1>:ud   r14.0<1;0>:ud     r20.0<1;0>:ud     r111.0<0>:ud     // (s0|s1)&s2
        and (8|M0)               acc6.0<1>:d   r24.0<1;1,0>:d    15:w               {Compacted}
        shl (8|M0)               r22.0<1>:d    acc0.0<1;1,0>:d   22:w              
        mul (8|M0)               r14.0<1>:f    r13.0<1;1,0>:f    8.507059e+37:f               {Compacted,I@3}
        shr (8|M0)               r28.0<1>:ud   r68.0<1;1,0>:ud   12:w              
        shl (8|M0)               r32.0<1>:d    acc0.0<1;1,0>:d   28:w              
        bfn.0xE0 (8|M0)          r13.0<1>:ud   r15.0<1;0>:ud     r29.0<1;0>:ud     r111.0<0>:ud     {F@1} // (s0|s1)&s2
        shr (8|M0)               r10.0<1>:ud   r11.0<2;1,0>:uw   8:w              
        and (8|M0)               acc0.0<1>:d   r5.0<1;1,0>:d     15:w               {Compacted}
        bfn.0xE0 (8|M0)          r15.0<1>:ud   r18.0<1;0>:ud     r21.0<1;0>:ud     r111.0<0>:ud     // (s0|s1)&s2
        and (8|M0)               r25.0<1>:d    r25.0<1;1,0>:d    15:w               {Compacted}
        shr (8|M0)               r29.0<1>:ud   r67.0<1;1,0>:ud   24:w              
        shr (8|M0)               r20.0<1>:ud   r67.0<1;1,0>:ud   20:w              
        shl (8|M0)               r19.0<1>:d    acc4.0<1;1,0>:d   22:w              
        mul (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r74.0<1;1,0>:f   {Compacted}
        shl (8|M0)               r30.0<1>:d    acc6.0<1;1,0>:d   22:w              
        shr (8|M0)               r21.0<1>:ud   r68.0<1;1,0>:ud   8:w              
        shl (8|M0)               r4.0<1>:d     acc4.0<1;1,0>:d   28:w              
        mul (8|M0)               r12.0<1>:f    r33.0<1;1,0>:f    8.507059e+37:f               {Compacted}
        cmp (8|M0)    (gt)f1.1   null<1>:uw    r11.0<2;1,0>:uw   0x7FF:uw             
        and (8|M0)               acc4.0<1>:d   r28.0<1;1,0>:d    15:w               {Compacted}
        bfn.0xE0 (8|M0)          r17.0<1>:ud   r22.0<1;0>:ud     r32.0<1;0>:ud     r111.0<0>:ud     // (s0|s1)&s2
        shl (8|M0)               r24.0<1>:d    acc6.0<1;1,0>:d   28:w              
        shr (8|M0)               r23.0<1>:ud   r67.0<1;1,0>:ud   6:w              
        shl (8|M0)               r3.0<1>:d     r10.0<1;1,0>:d    20:w               {Compacted}
        and (8|M0)               r33.0<1>:d    r67.0<1;1,0>:d    -2147483648:d               {F@1}
        mul (8|M0)               r11.0<1>:f    r15.0<1;1,0>:f    8.507059e+37:f               {Compacted,I@7}
        shl (8|M0)               r22.0<1>:d    acc0.0<1;1,0>:d   22:w              
        mul (8|M0)               r13.0<1>:f    r13.0<1;1,0>:f    8.507059e+37:f               {Compacted}
        shl (8|M0)               r18.0<1>:d    r25.0<1;1,0>:d    22:w               {Compacted}
        shl (8|M0)               r15.0<1>:d    r29.0<1;1,0>:d    22:w               {Compacted,F@2}
        shl (8|M0)               r5.0<1>:d     acc0.0<1;1,0>:d   28:w              
        mul (8|M0)               r16.0<1>:f    r16.0<1;1,0>:f    8.507059e+37:f               {Compacted}
        mul (8|M0)               acc1.0<1>:f   r14.0<1;1,0>:f    r74.0<1;1,0>:f   {Compacted,I@1}
        and (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    15:w               {Compacted}
        shl (8|M0)               r25.0<1>:d    r25.0<1;1,0>:d    28:w               {Compacted}
        shl (8|M0)               r29.0<1>:d    r29.0<1;1,0>:d    28:w               {Compacted}
        shr (8|M0)               r85.0<1>:ud   r68.0<1;1,0>:ud   4:w              
        and (8|M0)               r21.0<1>:d    r21.0<1;1,0>:d    15:w               {Compacted}
        mul (8|M0)               r75.0<1>:f    r12.0<1;1,0>:f    r74.0<1;1,0>:f   {Compacted}
        bfn.0xE0 (8|M0)          r14.0<1>:ud   r19.0<1;0>:ud     r4.0<1;0>:ud      r111.0<0>:ud     {F@2} // (s0|s1)&s2
        mov (8|M0)               r2.0<1>:f     r10.0<1;1,0>:ud                  {Compacted}
        bfn.0xE0 (8|M0)          r12.0<1>:ud   r30.0<1;0>:ud     r24.0<1;0>:ud     r111.0<0>:ud     {F@2} // (s0|s1)&s2
        and (8|M0)               r4.0<1>:d     r67.0<1;1,0>:d    15:w               {Compacted}
        shl (8|M0)               r19.0<1>:d    acc4.0<1;1,0>:d   22:w              
        shr (8|M0)               r89.0<1>:ud   r67.0<1;1,0>:ud   16:w              
        shr (8|M0)               r84.0<1>:ud   r69.0<1;1,0>:ud   12:w              
        add (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     1006632960:d              
        bfn.0xF8 (8|M0)          r33.0<1>:ud   r23.0<1;0>:ud     r111.3<0;0>:ud    r33.0<1>:ud      // s0&s1|s2
        mul (8|M0)               acc0.0<1>:f   r17.0<1;1,0>:f    8.507059e+37:f               {Compacted}
        shl (8|M0)               r28.0<1>:d    acc4.0<1;1,0>:d   28:w              
        mul (8|M0)               r176.0<1>:f   r11.0<1;1,0>:f    r74.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r134.0<1>:f   r13.0<1;1,0>:f    r74.0<1;1,0>:f   {Compacted}
        sync.nop                             null                             {Compacted,$4.dst}
        mul (8|M0)               acc4.0<1>:f   acc2.0<1;1,0>:f   r109.0<1;1,0>:f  {Compacted,I@1}
        bfn.0xE0 (8|M0)          r17.0<1>:ud   r22.0<1;0>:ud     r5.0<1;0>:ud      r111.0<0>:ud     {F@4} // (s0|s1)&s2
        cmp (8|M0)    (eq)f1.0   null<1>:d     r10.0<1;1,0>:d    127:w              
        mul (8|M0)               acc6.0<1>:f   r16.0<1;1,0>:f    r74.0<1;1,0>:f   {Compacted}
        shl (8|M0)               r11.0<1>:d    r20.0<1;1,0>:d    22:w               {Compacted,F@4}
        bfn.0xE0 (8|M0)          r13.0<1>:ud   r18.0<1;0>:ud     r25.0<1;0>:ud     r111.0<0>:ud     {F@3} // (s0|s1)&s2
        bfn.0xE0 (8|M0)          r5.0<1>:ud    r15.0<1;0>:ud     r29.0<1;0>:ud     r111.0<0>:ud     // (s0|s1)&s2
        and (8|M0)               r85.0<1>:d    r85.0<1;1,0>:d    15:w               {Compacted}
        mul (8|M0)               r16.0<1>:f    r14.0<1;1,0>:f    8.507059e+37:f               {Compacted}
        shl (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    28:w               {Compacted}
        shl (8|M0)               r15.0<1>:d    r21.0<1;1,0>:d    22:w               {Compacted}
        shr (8|M0)               r97.0<1>:ud   r68.0<1;1,0>:ud   24:w              
        and (8|M0)               r104.0<1>:d   r68.0<1;1,0>:d    -2147483648:d              
        shr (8|M0)               r73.0<1>:ud   r69.0<1;1,0>:ud   8:w              
        mul (8|M0)               r2.0<1>:f     r2.0<1;1,0>:f     1.953125e-03:f               {Compacted}
        shr (8|M0)               r22.0<1>:ud   r68.0<1;1,0>:ud   6:w              
        mul (8|M0)               r10.0<1>:f    r12.0<1;1,0>:f    8.507059e+37:f               {Compacted,I@7}
        shl (8|M0)               r14.0<1>:d    r4.0<1;1,0>:d     22:w               {Compacted,F@3}
        shl (8|M0)               r21.0<1>:d    r21.0<1;1,0>:d    28:w               {Compacted}
        shr (8|M0)               r88.0<1>:ud   r68.0<1;1,0>:ud   20:w              
        and (8|M0)               r89.0<1>:d    r89.0<1;1,0>:d    15:w               {Compacted}
        and (8|M0)               r84.0<1>:d    r84.0<1;1,0>:d    15:w               {Compacted}
(f1.1)  mov (8|M0)               r2.0<1>:ud    r3.0<1;1,0>:ud                   {F@2}
        bfn.0xE0 (8|M0)          r12.0<1>:ud   r19.0<1;0>:ud     r28.0<1;0>:ud     r111.0<0>:ud     {F@1} // (s0|s1)&s2
        shl (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     28:w               {Compacted}
        mad (8|M0)               r18.0<1>:f    acc4.0<1;0>:f     acc1.0<1;0>:f     r108.0<1>:f     
        sync.nop                             null                             {Compacted,$5.dst}
        mul (8|M0)               r19.0<1>:f    r75.0<1;1,0>:f    r221.0<1;1,0>:f  {Compacted,I@2}
        mul (8|M0)               r80.0<1>:f    r13.0<1;1,0>:f    8.507059e+37:f               {Compacted}
        mul (8|M0)               r86.0<1>:f    r17.0<1;1,0>:f    8.507059e+37:f               {Compacted}
        mul (8|M0)               r77.0<1>:f    r5.0<1;1,0>:f     8.507059e+37:f               {Compacted}
        shl (8|M0)               r79.0<1>:d    r85.0<1;1,0>:d    22:w               {Compacted}
        bfn.0xE0 (8|M0)          r78.0<1>:ud   r11.0<1;0>:ud     r20.0<1;0>:ud     r111.0<0>:ud     // (s0|s1)&s2
        mul (8|M0)               r3.0<1>:f     r33.0<1;1,0>:f    8.507059e+37:f               {Compacted}
        shl (8|M0)               r83.0<1>:d    r97.0<1;1,0>:d    22:w               {Compacted}
        and (8|M0)               r73.0<1>:d    r73.0<1;1,0>:d    15:w               {Compacted}
        bfn.0xF8 (8|M0)          r104.0<1>:ud  r22.0<1;0>:ud     r111.3<0;0>:ud    r104.0<1>:ud     // s0&s1|s2
        bfn.0xE0 (8|M0)          r76.0<1>:ud   r15.0<1;0>:ud     r21.0<1;0>:ud     r111.0<0>:ud     // (s0|s1)&s2
        shl (8|M0)               r85.0<1>:d    r85.0<1;1,0>:d    28:w               {Compacted}
        and (8|M0)               r88.0<1>:d    r88.0<1;1,0>:d    15:w               {Compacted}
        shl (8|M0)               r82.0<1>:d    r89.0<1;1,0>:d    22:w               {Compacted}
        shl (8|M0)               r90.0<1>:d    r84.0<1;1,0>:d    22:w               {Compacted}
(~f1.0) sel (8|M0)               acc7.0<1>:f   r2.0<1;1,0>:f     qnan(0x3FFFFF):f              
        mul (8|M0)               r67.0<1>:f    r12.0<1;1,0>:f    8.507059e+37:f               {Compacted}
        bfn.0xE0 (8|M0)          r81.0<1>:ud   r14.0<1;0>:ud     r4.0<1;0>:ud      r111.0<0>:ud     {I@7} // (s0|s1)&s2
        shl (8|M0)               r97.0<1>:d    r97.0<1;1,0>:d    28:w               {Compacted}
        mul (8|M0)               acc4.0<1>:f   acc0.0<1;1,0>:f   r74.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc5.0<1>:f   r16.0<1;1,0>:f    r74.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r91.0<1>:f    r18.0<1;0>:f      acc6.0<1;0>:f     r107.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r98.0<1>:f    r19.0<1;0>:f      r134.0<1;0>:f     r220.0<1>:f      {Compacted,F@7}
        shl (8|M0)               r89.0<1>:d    r89.0<1;1,0>:d    28:w               {Compacted}
        shl (8|M0)               r84.0<1>:d    r84.0<1;1,0>:d    28:w               {Compacted}
        and (8|M0)               r101.0<1>:d   r68.0<1;1,0>:d    15:w               {Compacted}
        shr (8|M0)               r96.0<1>:ud   r68.0<1;1,0>:ud   16:w              
        mul (8|M0)               r178.0<1>:f   r10.0<1;1,0>:f    r74.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r177.0<1>:f   r80.0<1;1,0>:f    r74.0<1;1,0>:f   {Compacted,F@7}
        send.slm (8|M0)          r26      r200    null:0  0x0            0x02403500           {$1} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r22      r199    null:0  0x0            0x02403500           {$4} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r14      r194    null:0  0x0            0x02403500           {A@5,$5} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r18      r195    null:0  0x0            0x02403500           {A@3,$11} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r10      r193    null:0  0x0            0x02403500           {A@2,$15} // wr:1+0, rd:4; load.slm.d32x4.a32
        mul (8|M0)               r175.0<1>:f   r77.0<1;1,0>:f    r74.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r174.0<1>:f   r3.0<1;1,0>:f     r74.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc0.0<1>:f   r86.0<1;1,0>:f    r74.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r80.0<1>:f    r78.0<1;1,0>:f    8.507059e+37:f               {Compacted}
        send.slm (8|M0)          r2       r192    null:0  0x0            0x02403500           {A@3,$0} // wr:1+0, rd:4; load.slm.d32x4.a32
        mul (8|M0)               r71.0<1>:f    r104.0<1;1,0>:f   8.507059e+37:f               {Compacted}
        mul (8|M0)               r77.0<1>:f    r76.0<1;1,0>:f    8.507059e+37:f               {Compacted}
        shl (8|M0)               r86.0<1>:d    r73.0<1;1,0>:d    22:w               {Compacted,F@4}
        bfn.0xE0 (8|M0)          r78.0<1>:ud   r79.0<1;0>:ud     r85.0<1;0>:ud     r111.0<0>:ud     {F@3} // (s0|s1)&s2
        mul (8|M0)               r173.0<1>:f   r67.0<1;1,0>:f    acc7.0<1;1,0>:f 
        mul (8|M0)               r87.0<1>:f    r81.0<1;1,0>:f    8.507059e+37:f               {Compacted}
        bfn.0xE0 (8|M0)          r76.0<1>:ud   r83.0<1;0>:ud     r97.0<1;0>:ud     r111.0<0>:ud     {A@3} // (s0|s1)&s2
        shl (8|M0)               r73.0<1>:d    r73.0<1;1,0>:d    28:w               {Compacted}
        shl (8|M0)               r79.0<1>:d    r88.0<1;1,0>:d    22:w               {Compacted}
        mad (8|M0)               r67.0<1>:f    r91.0<1;0>:f      acc4.0<1;0>:f     r106.0<1>:f      {Compacted}
        bfn.0xE0 (8|M0)          r81.0<1>:ud   r82.0<1;0>:ud     r89.0<1;0>:ud     r111.0<0>:ud     {A@2} // (s0|s1)&s2
        bfn.0xE0 (8|M0)          r83.0<1>:ud   r90.0<1;0>:ud     r84.0<1;0>:ud     r111.0<0>:ud     {I@7} // (s0|s1)&s2
        mad (8|M0)               r97.0<1>:f    r98.0<1;0>:f      acc5.0<1;0>:f     r219.0<1>:f      {Compacted,I@5}
        shl (8|M0)               r88.0<1>:d    r88.0<1;1,0>:d    28:w               {Compacted}
        mul (8|M0)               r107.0<1>:f   r71.0<1;1,0>:f    acc7.0<1;1,0>:f 
        mul (8|M0)               r198.0<1>:f   r77.0<1;1,0>:f    acc7.0<1;1,0>:f 
        mul (8|M0)               r181.0<1>:f   r87.0<1;1,0>:f    r74.0<1;1,0>:f   {Compacted}
        bfn.0xE0 (8|M0)          r71.0<1>:ud   r86.0<1;0>:ud     r73.0<1;0>:ud     r111.0<0>:ud     {A@3} // (s0|s1)&s2
        mul (8|M0)               r76.0<1>:f    r76.0<1;1,0>:f    8.507059e+37:f               {Compacted}
        mul (8|M0)               r70.0<1>:f    r83.0<1;1,0>:f    8.507059e+37:f               {Compacted,I@3}
        mul (8|M0)               r87.0<1>:f    r81.0<1;1,0>:f    8.507059e+37:f               {Compacted}
        mad (8|M0)               r37.0<1>:f    r97.0<1;0>:f      acc0.0<1;0>:f     r218.0<1>:f      {Compacted}
        bfn.0xE0 (8|M0)          r77.0<1>:ud   r79.0<1;0>:ud     r88.0<1;0>:ud     r111.0<0>:ud     {A@2} // (s0|s1)&s2
        add (8|M0)               r86.0<1>:f    r67.0<1;1,0>:f    0.0:f               {Compacted,I@2}
        mul (8|M0)               r61.0<1>:f    acc2.0<1;1,0>:f   r233.0<1;1,0>:f  {Compacted,$6.dst}
        mul (8|M0)               r57.0<1>:f    acc2.0<1;1,0>:f   r237.0<1;1,0>:f  {Compacted,$7.dst}
        mul (8|M0)               r53.0<1>:f    acc2.0<1;1,0>:f   r245.0<1;1,0>:f  {Compacted,$8.dst}
        mul (8|M0)               r49.0<1>:f    acc2.0<1;1,0>:f   r241.0<1;1,0>:f  {Compacted,$9.dst}
        mul (8|M0)               r41.0<1>:f    acc2.0<1;1,0>:f   r249.0<1;1,0>:f  {Compacted,$12.dst}
        and (8|M0)               r85.0<1>:d    r69.0<1;1,0>:d    15:w               {Compacted}
        mul (8|M0)               r83.0<1>:f    acc2.0<1;1,0>:f   r225.0<1;1,0>:f  {Compacted,$13.dst}
        sync.nop                             null                             {Compacted,$10.dst}
        mul (8|M0)               r79.0<1>:f    acc2.0<1;1,0>:f   r253.0<1;1,0>:f  {Compacted,I@2}
        shr (8|M0)               r72.0<1>:ud   r69.0<1;1,0>:ud   4:w              
        shr (8|M0)               r64.0<1>:ud   r69.0<1;1,0>:ud   20:w              
        shr (8|M0)               r89.0<1>:ud   r69.0<1;1,0>:ud   24:w              
        shr (8|M0)               r90.0<1>:ud   r69.0<1;1,0>:ud   6:w              
        and (8|M0)               r84.0<1>:d    r69.0<1;1,0>:d    -2147483648:d              
        shr (8|M0)               r69.0<1>:ud   r69.0<1;1,0>:ud   16:w              
        mul (8|M0)               acc2.0<1>:f   r80.0<1;1,0>:f    r74.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r110.0<1>:f   r76.0<1;1,0>:f    acc7.0<1;1,0>:f 
        mul (8|M0)               acc3.0<1>:f   r87.0<1;1,0>:f    r74.0<1;1,0>:f   {Compacted}
        add (8|M0)               r186.0<1>:f   r86.0<1;1,0>:f    r37.0<1;1,0>:f   {Compacted,F@7}
        mul (8|M0)               r66.0<1>:f    r71.0<1;1,0>:f    8.507059e+37:f               {Compacted}
        mul (8|M0)               r33.0<1>:f    r75.0<1;1,0>:f    r229.0<1;1,0>:f  {Compacted,$14.dst}
        mul (8|M0)               r36.0<1>:f    r75.0<1;1,0>:f    r29.0<1;1,0>:f   {Compacted,$1.dst}
        mul (8|M0)               r25.0<1>:f    r75.0<1;1,0>:f    r25.0<1;1,0>:f   {Compacted,$4.dst}
        shl (8|M0)               r82.0<1>:d    r101.0<1;1,0>:d   22:w               {Compacted}
        mad (8|M0)               r60.0<1>:f    r61.0<1;0>:f      acc1.0<1;0>:f     r232.0<1>:f      {Compacted}
        mad (8|M0)               r45.0<1>:f    r57.0<1;0>:f      acc1.0<1;0>:f     r236.0<1>:f      {Compacted}
        mad (8|M0)               r56.0<1>:f    r53.0<1;0>:f      acc1.0<1;0>:f     r244.0<1>:f      {Compacted}
        mad (8|M0)               r48.0<1>:f    r49.0<1;0>:f      acc1.0<1;0>:f     r240.0<1>:f      {Compacted}
        mad (8|M0)               r53.0<1>:f    r79.0<1;0>:f      acc1.0<1;0>:f     r252.0<1>:f      {Compacted}
        mad (8|M0)               r41.0<1>:f    r41.0<1;0>:f      acc1.0<1;0>:f     r248.0<1>:f      {Compacted}
        mad (8|M0)               acc1.0<1>:f   r83.0<1;0>:f      acc1.0<1;0>:f     r224.0<1>:f      {Compacted}
        mul (8|M0)               r76.0<1>:f    r75.0<1;1,0>:f    r13.0<1;1,0>:f   {Compacted,$15.dst}
        shl (8|M0)               r74.0<1>:d    r85.0<1;1,0>:d    22:w               {Compacted,I@7}
        mul (8|M0)               r37.0<1>:f    r75.0<1;1,0>:f    r21.0<1;1,0>:f   {Compacted,$11.dst}
        mul (8|M0)               r71.0<1>:f    r75.0<1;1,0>:f    r17.0<1;1,0>:f   {Compacted,$5.dst}
        shl (8|M0)               r101.0<1>:d   r101.0<1;1,0>:d   28:w               {Compacted}
        shl (8|M0)               r85.0<1>:d    r85.0<1;1,0>:d    28:w               {Compacted}
        mul (8|M0)               r75.0<1>:f    r75.0<1;1,0>:f    r5.0<1;1,0>:f    {Compacted,$0.dst}
        and (8|M0)               r96.0<1>:d    r96.0<1;1,0>:d    15:w               {Compacted}
        and (8|M0)               r72.0<1>:d    r72.0<1;1,0>:d    15:w               {Compacted,I@7}
        and (8|M0)               r64.0<1>:d    r64.0<1;1,0>:d    15:w               {Compacted,I@7}
        and (8|M0)               r69.0<1>:d    r69.0<1;1,0>:d    15:w               {Compacted,I@7}
        mad (8|M0)               r21.0<1>:f    r60.0<1;0>:f      acc6.0<1;0>:f     r231.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r45.0<1>:f    r45.0<1;0>:f      acc6.0<1;0>:f     r235.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r44.0<1>:f    r56.0<1;0>:f      acc6.0<1;0>:f     r243.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r48.0<1>:f    r48.0<1;0>:f      acc6.0<1;0>:f     r239.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r17.0<1>:f    r53.0<1;0>:f      acc6.0<1;0>:f     r251.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r41.0<1>:f    r41.0<1;0>:f      acc6.0<1;0>:f     r247.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r29.0<1>:f    acc1.0<1;0>:f     acc6.0<1;0>:f     r223.0<1>:f     
        mul (8|M0)               r104.0<1>:f   r70.0<1;1,0>:f    acc7.0<1;1,0>:f 
        mul (8|M0)               r73.0<1>:f    r77.0<1;1,0>:f    8.507059e+37:f               {Compacted}
        mul (8|M0)               r80.0<1>:f    r78.0<1;1,0>:f    8.507059e+37:f               {Compacted}
        mul (8|M0)               r106.0<1>:f   r66.0<1;1,0>:f    acc7.0<1;1,0>:f 
        bfn.0xE0 (8|M0)          r81.0<1>:ud   r82.0<1;0>:ud     r101.0<1;0>:ud    r111.0<0>:ud     {I@6} // (s0|s1)&s2
        bfn.0xE0 (8|M0)          r61.0<1>:ud   r74.0<1;0>:ud     r85.0<1;0>:ud     r111.0<0>:ud     {I@6} // (s0|s1)&s2
        mad (8|M0)               acc1.0<1>:f   r33.0<1;0>:f      r134.0<1;0>:f     r228.0<1>:f      {Compacted}
        mad (8|M0)               r40.0<1>:f    r36.0<1;0>:f      r134.0<1;0>:f     r28.0<1>:f       {Compacted}
        mad (8|M0)               r28.0<1>:f    r25.0<1;0>:f      r134.0<1;0>:f     r24.0<1>:f       {Compacted}
        mad (8|M0)               r5.0<1>:f     r37.0<1;0>:f      r134.0<1;0>:f     r20.0<1>:f       {Compacted}
        mad (8|M0)               r39.0<1>:f    r71.0<1;0>:f      r134.0<1;0>:f     r16.0<1>:f       {Compacted}
        mad (8|M0)               r37.0<1>:f    r76.0<1;0>:f      r134.0<1;0>:f     r12.0<1>:f       {Compacted}
        mad (8|M0)               r25.0<1>:f    r75.0<1;0>:f      r134.0<1;0>:f     r4.0<1>:f        {Compacted}
        send.slm (8|M0)          r74      r191    null:0  0x0            0x02403500           {A@1,$6} // wr:1+0, rd:4; load.slm.d32x4.a32
        shl (8|M0)               r63.0<1>:d    r89.0<1;1,0>:d    22:w               {Compacted}
        shl (8|M0)               r70.0<1>:d    r64.0<1;1,0>:d    22:w               {Compacted}
        shl (8|M0)               r78.0<1>:d    r72.0<1;1,0>:d    22:w               {Compacted}
        shl (8|M0)               r66.0<1>:d    r69.0<1;1,0>:d    22:w               {Compacted}
        shl (8|M0)               r82.0<1>:d    r96.0<1;1,0>:d    22:w               {Compacted}
        shl (8|M0)               r89.0<1>:d    r89.0<1;1,0>:d    28:w               {Compacted}
        shl (8|M0)               r64.0<1>:d    r64.0<1;1,0>:d    28:w               {Compacted}
        shl (8|M0)               r72.0<1>:d    r72.0<1;1,0>:d    28:w               {Compacted}
        shl (8|M0)               r69.0<1>:d    r69.0<1;1,0>:d    28:w               {Compacted}
        shl (8|M0)               r96.0<1>:d    r96.0<1;1,0>:d    28:w               {Compacted}
        mad (8|M0)               r33.0<1>:f    r21.0<1;0>:f      acc4.0<1;0>:f     r230.0<1>:f      {Compacted}
        mad (8|M0)               r21.0<1>:f    r45.0<1;0>:f      acc4.0<1;0>:f     r234.0<1>:f      {Compacted}
        mad (8|M0)               r20.0<1>:f    r44.0<1;0>:f      acc4.0<1;0>:f     r242.0<1>:f      {Compacted}
        mad (8|M0)               r32.0<1>:f    r48.0<1;0>:f      acc4.0<1;0>:f     r238.0<1>:f      {Compacted}
        mad (8|M0)               r17.0<1>:f    r17.0<1;0>:f      acc4.0<1;0>:f     r250.0<1>:f      {Compacted}
        mad (8|M0)               r16.0<1>:f    r41.0<1;0>:f      acc4.0<1;0>:f     r246.0<1>:f      {Compacted}
        mad (8|M0)               r29.0<1>:f    r29.0<1;0>:f      acc4.0<1;0>:f     r222.0<1>:f      {Compacted}
        send.slm (8|M0)          r234     r179    null:0  0x0            0x02403500           {A@6,$7} // wr:1+0, rd:4; load.slm.d32x4.a32
        mul (8|M0)               acc4.0<1>:f   r80.0<1;1,0>:f    acc7.0<1;1,0>:f 
        bfn.0xF8 (8|M0)          r84.0<1>:ud   r90.0<1;0>:ud     r111.3<0;0>:ud    r84.0<1>:ud      // s0&s1|s2
        bfn.0xE0 (8|M0)          r63.0<1>:ud   r63.0<1;0>:ud     r89.0<1;0>:ud     r111.0<0>:ud     {I@6} // (s0|s1)&s2
        bfn.0xE0 (8|M0)          r52.0<1>:ud   r70.0<1;0>:ud     r64.0<1;0>:ud     r111.0<0>:ud     {I@6} // (s0|s1)&s2
        bfn.0xE0 (8|M0)          r67.0<1>:ud   r78.0<1;0>:ud     r72.0<1;0>:ud     r111.0<0>:ud     {I@6} // (s0|s1)&s2
        bfn.0xE0 (8|M0)          r24.0<1>:ud   r66.0<1;0>:ud     r69.0<1;0>:ud     r111.0<0>:ud     {I@6} // (s0|s1)&s2
        bfn.0xE0 (8|M0)          r80.0<1>:ud   r82.0<1;0>:ud     r96.0<1;0>:ud     r111.0<0>:ud     {A@1} // (s0|s1)&s2
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     acc5.0<1;0>:f     r227.0<1>:f     
        mad (8|M0)               r12.0<1>:f    r40.0<1;0>:f      acc5.0<1;0>:f     r27.0<1>:f       {Compacted}
        mad (8|M0)               r28.0<1>:f    r28.0<1;0>:f      acc5.0<1;0>:f     r23.0<1>:f       {Compacted}
        mad (8|M0)               r5.0<1>:f     r5.0<1;0>:f       acc5.0<1;0>:f     r19.0<1>:f       {Compacted}
        mad (8|M0)               r4.0<1>:f     r39.0<1;0>:f      acc5.0<1;0>:f     r15.0<1>:f       {Compacted}
        mad (8|M0)               r27.0<1>:f    r37.0<1;0>:f      acc5.0<1;0>:f     r11.0<1>:f       {Compacted}
        mad (8|M0)               acc5.0<1>:f   r25.0<1;0>:f      acc5.0<1;0>:f     r3.0<1>:f        {Compacted}
        send.slm (8|M0)          r246     r165    null:0  0x0            0x02403500           {$8} // wr:1+0, rd:4; load.slm.d32x4.a32
        mul (8|M0)               r81.0<1>:f    r81.0<1;1,0>:f    8.507059e+37:f               {Compacted}
        mul (8|M0)               r36.0<1>:f    r61.0<1;1,0>:f    8.507059e+37:f               {Compacted}
        mul (8|M0)               r62.0<1>:f    r84.0<1;1,0>:f    8.507059e+37:f               {Compacted,I@6}
        mul (8|M0)               r49.0<1>:f    r63.0<1;1,0>:f    8.507059e+37:f               {Compacted,I@5}
        mul (8|M0)               r35.0<1>:f    r52.0<1;1,0>:f    8.507059e+37:f               {Compacted,I@4}
        mul (8|M0)               r57.0<1>:f    r67.0<1;1,0>:f    8.507059e+37:f               {Compacted,I@3}
        mul (8|M0)               r24.0<1>:f    r24.0<1;1,0>:f    8.507059e+37:f               {Compacted,I@2}
        mul (8|M0)               r72.0<1>:f    r80.0<1;1,0>:f    8.507059e+37:f               {Compacted,I@1}
        add (8|M0)               r15.0<1>:f    r29.0<1;1,0>:f    0.0:f               {Compacted}
        mad (8|M0)               r13.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r226.0<1>:f     
        mad (8|M0)               r12.0<1>:f    r12.0<1;0>:f      acc0.0<1;0>:f     r26.0<1>:f       {Compacted}
        mad (8|M0)               r11.0<1>:f    r28.0<1;0>:f      acc0.0<1;0>:f     r22.0<1>:f       {Compacted}
        mad (8|M0)               r5.0<1>:f     r5.0<1;0>:f       acc0.0<1;0>:f     r18.0<1>:f       {Compacted}
        mad (8|M0)               r4.0<1>:f     r4.0<1;0>:f       acc0.0<1;0>:f     r14.0<1>:f       {Compacted}
        mad (8|M0)               r3.0<1>:f     r27.0<1;0>:f      acc0.0<1;0>:f     r10.0<1>:f       {Compacted}
        mad (8|M0)               r2.0<1>:f     acc5.0<1;0>:f     acc0.0<1;0>:f     r2.0<1>:f       
        mul (8|M0)               r14.0<1>:f    r176.0<1;1,0>:f   r77.0<1;1,0>:f   {Compacted,$6.dst}
        send.slm (8|M0)          r230     r156    null:0  0x0            0x02403500           {$9} // wr:1+0, rd:4; load.slm.d32x4.a32
        mul (8|M0)               acc5.0<1>:f   r73.0<1;1,0>:f    acc7.0<1;1,0>:f 
        mul (8|M0)               acc0.0<1>:f   r81.0<1;1,0>:f    acc7.0<1;1,0>:f 
        mul (8|M0)               r108.0<1>:f   r36.0<1;1,0>:f    acc7.0<1;1,0>:f 
        mul (8|M0)               acc6.0<1>:f   r62.0<1;1,0>:f    acc7.0<1;1,0>:f 
        mul (8|M0)               r134.0<1>:f   r49.0<1;1,0>:f    acc7.0<1;1,0>:f 
        mul (8|M0)               r132.0<1>:f   r35.0<1;1,0>:f    acc7.0<1;1,0>:f 
        mul (8|M0)               acc1.0<1>:f   r57.0<1;1,0>:f    acc7.0<1;1,0>:f 
        mul (8|M0)               r164.0<1>:f   r24.0<1;1,0>:f    acc7.0<1;1,0>:f 
        mul (8|M0)               acc7.0<1>:f   r72.0<1;1,0>:f    acc7.0<1;1,0>:f 
        send.slm (8|M0)          r252     r190    null:0  0x0            0x02403500           {$10} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r238     r189    null:0  0x0            0x02403500           {$11} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r242     r185    null:0  0x0            0x02403500           {$12} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r50      r183    null:0  0x0            0x02403500           {$13} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r46      r182    null:0  0x0            0x02403500           {A@5,$14} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r54      r184    null:0  0x0            0x02403500           {A@3,$1} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r62      r187    null:0  0x0            0x02403500           {$4} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r218.0<1>:f   r15.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted}
        add (8|M0)               r21.0<1>:f    r21.0<1;1,0>:f    0.0:f               {Compacted}
        add (8|M0)               r20.0<1>:f    r20.0<1;1,0>:f    0.0:f               {Compacted}
        add (8|M0)               r23.0<1>:f    r33.0<1;1,0>:f    0.0:f               {Compacted}
        add (8|M0)               r19.0<1>:f    r32.0<1;1,0>:f    0.0:f               {Compacted}
        mad (8|M0)               r14.0<1>:f    r14.0<1;0>:f      r178.0<1;0>:f     r76.0<1>:f       {Compacted}
        mul (8|M0)               r15.0<1>:f    r174.0<1;1,0>:f   r237.0<1;1,0>:f  {Compacted,$7.dst}
        add (8|M0)               r17.0<1>:f    r17.0<1;1,0>:f    0.0:f               {Compacted}
        add (8|M0)               r16.0<1>:f    r16.0<1;1,0>:f    0.0:f               {Compacted}
        add (8|M0)               r223.0<1>:f   r21.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted,F@7}
        add (8|M0)               r222.0<1>:f   r20.0<1;1,0>:f    r11.0<1;1,0>:f   {Compacted,F@7}
        add (8|M0)               r224.0<1>:f   r23.0<1;1,0>:f    r13.0<1;1,0>:f   {Compacted,F@7}
        add (8|M0)               r221.0<1>:f   r19.0<1;1,0>:f    r5.0<1;1,0>:f    {Compacted,F@7}
        mad (8|M0)               r45.0<1>:f    r14.0<1;0>:f      r177.0<1;0>:f     r75.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r44.0<1>:f    r15.0<1;0>:f      r175.0<1;0>:f     r236.0<1>:f      {Compacted,F@7}
        send.slm (8|M0)          r18      r167    null:0  0x0            0x02403500           {A@3,$5} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r220.0<1>:f   r17.0<1;1,0>:f    r4.0<1;1,0>:f    {Compacted}
        mul (8|M0)               r13.0<1>:f    r173.0<1;1,0>:f   r249.0<1;1,0>:f  {Compacted,$8.dst}
        add (8|M0)               r219.0<1>:f   r16.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted}
        send.slm (8|M0)          r38      r172    null:0  0x0            0x02403500           {$6} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r26      r169    null:0  0x0            0x02403500           {$7} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r34      r171    null:0  0x0            0x02403500           {$8} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r30      r170    null:0  0x0            0x02403500           {$2} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r22      r168    null:0  0x0            0x02403500           {$3} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r14      r166    null:0  0x0            0x02403500           {A@1,$15} // wr:1+0, rd:4; load.slm.d32x4.a32
        mad (8|M0)               r225.0<1>:f   r45.0<1;0>:f      r181.0<1;0>:f     r74.0<1>:f       {Compacted}
        mad (8|M0)               r227.0<1>:f   r44.0<1;0>:f      acc2.0<1;0>:f     r235.0<1>:f      {Compacted}
        mad (8|M0)               r226.0<1>:f   r13.0<1;0>:f      r198.0<1;0>:f     r248.0<1>:f      {Compacted}
        mul (8|M0)               r45.0<1>:f    r107.0<1;1,0>:f   r233.0<1;1,0>:f  {Compacted,$9.dst}
        mul (8|M0)               r73.0<1>:f    r176.0<1;1,0>:f   r255.0<1;1,0>:f  {Compacted,$10.dst}
        mul (8|M0)               r69.0<1>:f    r176.0<1;1,0>:f   r241.0<1;1,0>:f  {Compacted,$11.dst}
        mul (8|M0)               r43.0<1>:f    r176.0<1;1,0>:f   r245.0<1;1,0>:f  {Compacted,$12.dst}
        mul (8|M0)               r61.0<1>:f    r176.0<1;1,0>:f   r49.0<1;1,0>:f   {Compacted,$14.dst}
        mul (8|M0)               r5.0<1>:f     r176.0<1;1,0>:f   r57.0<1;1,0>:f   {Compacted,$1.dst}
        mul (8|M0)               r44.0<1>:f    r176.0<1;1,0>:f   r65.0<1;1,0>:f   {Compacted,$4.dst}
        mul (8|M0)               r13.0<1>:f    r176.0<1;1,0>:f   r53.0<1;1,0>:f   {Compacted,$13.dst}
        send.slm (8|M0)          r90      r161    null:0  0x0            0x02403500           {$9} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r86      r160    null:0  0x0            0x02403500           {$10} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r94      r162    null:0  0x0            0x02403500           {$11} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r98      r163    null:0  0x0            0x02403500           {$12} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r82      r159    null:0  0x0            0x02403500           {$13} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r78      r158    null:0  0x0            0x02403500           {$14} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r248     r157    null:0  0x0            0x02403500           {A@7,$1} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r12.0<1>:f    r186.0<1;1,0>:f   r225.0<1;1,0>:f  {Compacted}
        mad (8|M0)               r42.0<1>:f    r227.0<1;0>:f     acc3.0<1;0>:f     r234.0<1>:f      {Compacted}
        mad (8|M0)               r53.0<1>:f    r45.0<1;0>:f      r110.0<1;0>:f     r232.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r49.0<1>:f    r73.0<1;0>:f      r178.0<1;0>:f     r254.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r45.0<1>:f    r69.0<1;0>:f      r178.0<1;0>:f     r240.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r44.0<1>:f    r44.0<1;0>:f      r178.0<1;0>:f     r64.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r43.0<1>:f    r43.0<1;0>:f      r178.0<1;0>:f     r244.0<1>:f      {Compacted}
        mad (8|M0)               r5.0<1>:f     r5.0<1;0>:f       r178.0<1;0>:f     r56.0<1>:f       {Compacted}
        mad (8|M0)               r4.0<1>:f     r13.0<1;0>:f      r178.0<1;0>:f     r52.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r48.0<1>:f    r61.0<1;0>:f      r178.0<1;0>:f     r48.0<1>:f       {Compacted}
        mul (8|M0)               r11.0<1>:f    r174.0<1;1,0>:f   r21.0<1;1,0>:f   {Compacted,$5.dst}
        mad (8|M0)               r57.0<1>:f    r226.0<1;0>:f     acc4.0<1;0>:f     r247.0<1>:f      {Compacted}
        add (8|M0)               r42.0<1>:f    r12.0<1;1,0>:f    r42.0<1;1,0>:f   {Compacted,F@7}
        mul (8|M0)               r41.0<1>:f    r174.0<1;1,0>:f   r41.0<1;1,0>:f   {Compacted,$6.dst}
        mul (8|M0)               r37.0<1>:f    r174.0<1;1,0>:f   r37.0<1;1,0>:f   {Compacted,$8.dst}
        mul (8|M0)               r33.0<1>:f    r174.0<1;1,0>:f   r33.0<1;1,0>:f   {Compacted,$2.dst}
        mul (8|M0)               r17.0<1>:f    r174.0<1;1,0>:f   r17.0<1;1,0>:f   {Compacted,$15.dst}
        mul (8|M0)               r13.0<1>:f    r174.0<1;1,0>:f   r29.0<1;1,0>:f   {Compacted,$7.dst}
        mul (8|M0)               r12.0<1>:f    r174.0<1;1,0>:f   r25.0<1;1,0>:f   {Compacted,$3.dst}
        mad (8|M0)               r21.0<1>:f    r53.0<1;0>:f      acc5.0<1;0>:f     r231.0<1>:f      {Compacted}
        mad (8|M0)               r25.0<1>:f    r49.0<1;0>:f      r177.0<1;0>:f     r253.0<1>:f      {Compacted}
        mad (8|M0)               r29.0<1>:f    r45.0<1;0>:f      r177.0<1;0>:f     r239.0<1>:f      {Compacted}
        mad (8|M0)               r3.0<1>:f     r44.0<1;0>:f      r177.0<1;0>:f     r63.0<1>:f       {Compacted}
        mad (8|M0)               r43.0<1>:f    r43.0<1;0>:f      r177.0<1;0>:f     r243.0<1>:f      {Compacted}
        mad (8|M0)               r5.0<1>:f     r5.0<1;0>:f       r177.0<1;0>:f     r55.0<1>:f       {Compacted}
        mad (8|M0)               r4.0<1>:f     r4.0<1;0>:f       r177.0<1;0>:f     r51.0<1>:f       {Compacted}
        mad (8|M0)               r48.0<1>:f    r48.0<1;0>:f      r177.0<1;0>:f     r47.0<1>:f       {Compacted}
        mad (8|M0)               r10.0<1>:f    r57.0<1;0>:f      acc0.0<1;0>:f     r246.0<1>:f      {Compacted}
        send.slm (8|M0)          r234     r155    null:0  0x0            0x02403500           {$4} // wr:1+0, rd:4; load.slm.d32x4.a32
        mad (8|M0)               r40.0<1>:f    r41.0<1;0>:f      r175.0<1;0>:f     r40.0<1>:f       {Compacted}
        mad (8|M0)               r36.0<1>:f    r37.0<1;0>:f      r175.0<1;0>:f     r36.0<1>:f       {Compacted}
        mad (8|M0)               r32.0<1>:f    r33.0<1;0>:f      r175.0<1;0>:f     r32.0<1>:f       {Compacted}
        mad (8|M0)               r13.0<1>:f    r13.0<1;0>:f      r175.0<1;0>:f     r28.0<1>:f       {Compacted}
        mad (8|M0)               r12.0<1>:f    r12.0<1;0>:f      r175.0<1;0>:f     r24.0<1>:f       {Compacted}
        mad (8|M0)               r11.0<1>:f    r11.0<1;0>:f      r175.0<1;0>:f     r20.0<1>:f       {Compacted}
        mad (8|M0)               r16.0<1>:f    r17.0<1;0>:f      r175.0<1;0>:f     r16.0<1>:f       {Compacted}
        mad (8|M0)               r2.0<1>:f     r21.0<1;0>:f      acc7.0<1;0>:f     r230.0<1>:f      {Compacted}
        mul (8|M0)               r41.0<1>:f    r173.0<1;1,0>:f   r101.0<1;1,0>:f  {Compacted,$12.dst}
        mul (8|M0)               r37.0<1>:f    r173.0<1;1,0>:f   r97.0<1;1,0>:f   {Compacted,$11.dst}
        mul (8|M0)               r33.0<1>:f    r173.0<1;1,0>:f   r93.0<1;1,0>:f   {Compacted,$9.dst}
        mul (8|M0)               r28.0<1>:f    r173.0<1;1,0>:f   r89.0<1;1,0>:f   {Compacted,$10.dst}
        mul (8|M0)               r24.0<1>:f    r173.0<1;1,0>:f   r85.0<1;1,0>:f   {Compacted,$13.dst}
        mul (8|M0)               r20.0<1>:f    r173.0<1;1,0>:f   r81.0<1;1,0>:f   {Compacted,$14.dst}
        mul (8|M0)               r17.0<1>:f    r173.0<1;1,0>:f   r251.0<1;1,0>:f  {Compacted,$1.dst}
        mad (8|M0)               r21.0<1>:f    r25.0<1;0>:f      r181.0<1;0>:f     r252.0<1>:f      {Compacted}
        mad (8|M0)               r25.0<1>:f    r29.0<1;0>:f      r181.0<1;0>:f     r238.0<1>:f      {Compacted}
        mad (8|M0)               r51.0<1>:f    r3.0<1;0>:f       r181.0<1;0>:f     r62.0<1>:f       {Compacted}
        mad (8|M0)               r49.0<1>:f    r43.0<1;0>:f      r181.0<1;0>:f     r242.0<1>:f      {Compacted}
        mad (8|M0)               r47.0<1>:f    r5.0<1;0>:f       r181.0<1;0>:f     r54.0<1>:f       {Compacted}
        mad (8|M0)               r45.0<1>:f    r4.0<1;0>:f       r181.0<1;0>:f     r50.0<1>:f       {Compacted}
        mad (8|M0)               r44.0<1>:f    r48.0<1;0>:f      r181.0<1;0>:f     r46.0<1>:f       {Compacted}
        add (8|M0)               r10.0<1>:f    r42.0<1;1,0>:f    r10.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r43.0<1>:f    r40.0<1;0>:f      acc2.0<1;0>:f     r39.0<1>:f       {Compacted}
        mad (8|M0)               r42.0<1>:f    r36.0<1;0>:f      acc2.0<1;0>:f     r35.0<1>:f       {Compacted}
        mad (8|M0)               r40.0<1>:f    r32.0<1;0>:f      acc2.0<1;0>:f     r31.0<1>:f       {Compacted}
        mad (8|M0)               r39.0<1>:f    r13.0<1;0>:f      acc2.0<1;0>:f     r27.0<1>:f       {Compacted}
        mad (8|M0)               r36.0<1>:f    r12.0<1;0>:f      acc2.0<1;0>:f     r23.0<1>:f       {Compacted}
        mad (8|M0)               r13.0<1>:f    r11.0<1;0>:f      acc2.0<1;0>:f     r19.0<1>:f       {Compacted}
        mad (8|M0)               r35.0<1>:f    r16.0<1;0>:f      acc2.0<1;0>:f     r15.0<1>:f       {Compacted}
        send.slm (8|M0)          r226     r154    null:0  0x0            0x02403500           {$5} // wr:1+0, rd:4; load.slm.d32x4.a32
        mad (8|M0)               r12.0<1>:f    r41.0<1;0>:f      r198.0<1;0>:f     r100.0<1>:f      {Compacted}
        mad (8|M0)               r11.0<1>:f    r37.0<1;0>:f      r198.0<1;0>:f     r96.0<1>:f       {Compacted}
        mad (8|M0)               r33.0<1>:f    r33.0<1;0>:f      r198.0<1;0>:f     r92.0<1>:f       {Compacted}
        mad (8|M0)               r5.0<1>:f     r28.0<1;0>:f      r198.0<1;0>:f     r88.0<1>:f       {Compacted}
        mad (8|M0)               r4.0<1>:f     r24.0<1;0>:f      r198.0<1;0>:f     r84.0<1>:f       {Compacted}
        mad (8|M0)               r3.0<1>:f     r20.0<1;0>:f      r198.0<1;0>:f     r80.0<1>:f       {Compacted}
        mad (8|M0)               r32.0<1>:f    r17.0<1;0>:f      r198.0<1;0>:f     r250.0<1>:f      {Compacted}
        add (8|M0)               r29.0<1>:f    r223.0<1;1,0>:f   r25.0<1;1,0>:f   {Compacted}
        add (8|M0)               r27.0<1>:f    r221.0<1;1,0>:f   r49.0<1;1,0>:f   {Compacted}
        add (8|M0)               r24.0<1>:f    r219.0<1;1,0>:f   r45.0<1;1,0>:f   {Compacted}
        add (8|M0)               r23.0<1>:f    r218.0<1;1,0>:f   r44.0<1;1,0>:f   {Compacted}
        add (8|M0)               r25.0<1>:f    r220.0<1;1,0>:f   r47.0<1;1,0>:f   {Compacted}
        send.slm (8|M0)          r218     r148    null:0  0x0            0x02403500           {A@1,$6} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r31.0<1>:f    r224.0<1;1,0>:f   r21.0<1;1,0>:f   {Compacted}
        add (8|M0)               r100.0<1>:f   r10.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted}
        mad (8|M0)               r19.0<1>:f    r43.0<1;0>:f      acc3.0<1;0>:f     r38.0<1>:f       {Compacted}
        mad (8|M0)               r21.0<1>:f    r42.0<1;0>:f      acc3.0<1;0>:f     r34.0<1>:f       {Compacted}
        mad (8|M0)               r17.0<1>:f    r40.0<1;0>:f      acc3.0<1;0>:f     r30.0<1>:f       {Compacted}
        mad (8|M0)               r16.0<1>:f    r39.0<1;0>:f      acc3.0<1;0>:f     r26.0<1>:f       {Compacted}
        mad (8|M0)               r15.0<1>:f    r36.0<1;0>:f      acc3.0<1;0>:f     r22.0<1>:f       {Compacted}
        mad (8|M0)               r20.0<1>:f    r13.0<1;0>:f      acc3.0<1;0>:f     r18.0<1>:f       {Compacted}
        mad (8|M0)               r13.0<1>:f    r35.0<1;0>:f      acc3.0<1;0>:f     r14.0<1>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r12.0<1;0>:f      acc4.0<1;0>:f     r99.0<1>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   r11.0<1;0>:f      acc4.0<1;0>:f     r95.0<1>:f       {Compacted}
        mad (8|M0)               r10.0<1>:f    r33.0<1;0>:f      acc4.0<1;0>:f     r91.0<1>:f       {Compacted}
        mad (8|M0)               r5.0<1>:f     r5.0<1;0>:f       acc4.0<1;0>:f     r87.0<1>:f       {Compacted}
        mad (8|M0)               r4.0<1>:f     r4.0<1;0>:f       acc4.0<1;0>:f     r83.0<1>:f       {Compacted}
        mad (8|M0)               r3.0<1>:f     r3.0<1;0>:f       acc4.0<1;0>:f     r79.0<1>:f       {Compacted}
        mad (8|M0)               acc4.0<1>:f   r32.0<1;0>:f      acc4.0<1;0>:f     r249.0<1>:f      {Compacted}
        add (8|M0)               r28.0<1>:f    r222.0<1;1,0>:f   r51.0<1;1,0>:f   {Compacted}
        send.slm (8|M0)          r222     r140    null:0  0x0            0x02403500           {A@1,$7} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r230     r151    null:0  0x0            0x02403500           {$8} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r15.0<1>:f    r25.0<1;1,0>:f    r15.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r12.0<1>:f    acc3.0<1;0>:f     acc0.0<1;0>:f     r98.0<1>:f      
        mad (8|M0)               r11.0<1>:f    acc2.0<1;0>:f     acc0.0<1;0>:f     r94.0<1>:f      
        mad (8|M0)               r10.0<1>:f    r10.0<1;0>:f      acc0.0<1;0>:f     r90.0<1>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r5.0<1;0>:f       acc0.0<1;0>:f     r86.0<1>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   r4.0<1;0>:f       acc0.0<1;0>:f     r82.0<1>:f       {Compacted}
        mad (8|M0)               r3.0<1>:f     r3.0<1;0>:f       acc0.0<1;0>:f     r78.0<1>:f       {Compacted}
        mad (8|M0)               r2.0<1>:f     acc4.0<1;0>:f     acc0.0<1;0>:f     r248.0<1>:f     
        add (8|M0)               acc4.0<1>:f   r27.0<1;1,0>:f    r16.0<1;1,0>:f   {Compacted}
        send.slm (8|M0)          r252     r152    null:0  0x0            0x02403500           {$9} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r238     r150    null:0  0x0            0x02403500           {$10} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r242     r149    null:0  0x0            0x02403500           {$11} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r174.0<1>:f   r15.0<1;1,0>:f    acc2.0<1;1,0>:f  {F@7}
        mul (8|M0)               acc2.0<1>:f   r104.0<1;1,0>:f   r221.0<1;1,0>:f  {Compacted,$6.dst}
        send.slm (8|M0)          r246     r153    null:0  0x0            0x02403500           {A@4,$12} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r173.0<1>:f   acc4.0<1;1,0>:f   acc3.0<1;1,0>:f 
        send.slm (8|M0)          r58      r146    null:0  0x0            0x02403500           {$13} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r62      r147    null:0  0x0            0x02403500           {$14} // wr:1+0, rd:4; load.slm.d32x4.a32
        mad (8|M0)               r4.0<1>:f     acc2.0<1;0>:f     r106.0<1;0>:f     r220.0<1>:f     
        send.slm (8|M0)          r54      r145    null:0  0x0            0x02403500           {$1} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r46      r143    null:0  0x0            0x02403500           {$6} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r42      r142    null:0  0x0            0x02403500           {$0} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r38      r141    null:0  0x0            0x02403500           {$2} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r50      r144    null:0  0x0            0x02403500           {$3} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               acc4.0<1>:f   r31.0<1;1,0>:f    r19.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc3.0<1>:f   r29.0<1;1,0>:f    r21.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   r24.0<1;1,0>:f    r20.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc2.0<1>:f   r23.0<1;1,0>:f    r13.0<1;1,0>:f   {Compacted}
        add (8|M0)               r17.0<1>:f    r28.0<1;1,0>:f    r17.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r5.0<1>:f     acc6.0<1;1,0>:f   r225.0<1;1,0>:f  {Compacted,$7.dst}
        mad (8|M0)               r37.0<1>:f    r4.0<1;0>:f       acc1.0<1;0>:f     r219.0<1>:f      {Compacted,F@7}
        add (8|M0)               r98.0<1>:f    acc4.0<1;1,0>:f   r12.0<1;1,0>:f   {Compacted}
        add (8|M0)               r99.0<1>:f    acc3.0<1;1,0>:f   r11.0<1;1,0>:f   {Compacted}
        add (8|M0)               r175.0<1>:f   acc0.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted}
        add (8|M0)               r176.0<1>:f   acc2.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted}
        add (8|M0)               r101.0<1>:f   r17.0<1;1,0>:f    r10.0<1;1,0>:f   {Compacted,F@7}
        mad (8|M0)               r36.0<1>:f    r5.0<1;0>:f       r134.0<1;0>:f     r224.0<1>:f      {Compacted,F@7}
        send.slm (8|M0)          r30      r139    null:0  0x0            0x02403500           {$7} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r22      r137    null:0  0x0            0x02403500           {$15} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r26      r138    null:0  0x0            0x02403500           {$4} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r18      r136    null:0  0x0            0x02403500           {$5} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r14      r133    null:0  0x0            0x02403500           {A@2,$8} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r10      r129    null:0  0x0            0x02403500           {$9} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r2       r7      null:0  0x0            0x02403500           {A@1,$10} // wr:1+0, rd:4; load.slm.d32x4.a32
        mad (8|M0)               acc0.0<1>:f   r37.0<1;0>:f      r108.0<1;0>:f     r218.0<1>:f      {Compacted}
        mul (8|M0)               r67.0<1>:f    r107.0<1;1,0>:f   r237.0<1;1,0>:f  {Compacted,$4.dst}
        mul (8|M0)               r68.0<1>:f    r107.0<1;1,0>:f   r229.0<1;1,0>:f  {Compacted,$5.dst}
        mul (8|M0)               r81.0<1>:f    r107.0<1;1,0>:f   r233.0<1;1,0>:f  {Compacted,$8.dst}
        mul (8|M0)               r85.0<1>:f    r107.0<1;1,0>:f   r255.0<1;1,0>:f  {Compacted,$9.dst}
        mul (8|M0)               r77.0<1>:f    r107.0<1;1,0>:f   r241.0<1;1,0>:f  {Compacted,$10.dst}
        mul (8|M0)               r73.0<1>:f    r107.0<1;1,0>:f   r245.0<1;1,0>:f  {Compacted,$11.dst}
        mul (8|M0)               acc3.0<1>:f   r107.0<1;1,0>:f   r249.0<1;1,0>:f  {Compacted,$12.dst}
        mad (8|M0)               r89.0<1>:f    r36.0<1;0>:f      r132.0<1;0>:f     r223.0<1>:f      {Compacted}
        add (8|M0)               r35.0<1>:f    r100.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mul (8|M0)               r57.0<1>:f    r104.0<1;1,0>:f   r57.0<1;1,0>:f   {Compacted,$1.dst}
        mul (8|M0)               r49.0<1>:f    r104.0<1;1,0>:f   r49.0<1;1,0>:f   {Compacted,$6.dst}
        mul (8|M0)               r45.0<1>:f    r104.0<1;1,0>:f   r45.0<1;1,0>:f   {Compacted,$0.dst}
        mul (8|M0)               r41.0<1>:f    r104.0<1;1,0>:f   r41.0<1;1,0>:f   {Compacted,$2.dst}
        mul (8|M0)               acc0.0<1>:f   r104.0<1;1,0>:f   r53.0<1;1,0>:f   {Compacted,$3.dst}
        mul (8|M0)               acc4.0<1>:f   r104.0<1;1,0>:f   r65.0<1;1,0>:f   {Compacted,$14.dst}
        mul (8|M0)               acc2.0<1>:f   r104.0<1;1,0>:f   r61.0<1;1,0>:f   {Compacted,$13.dst}
        mad (8|M0)               r96.0<1>:f    r67.0<1;0>:f      r110.0<1;0>:f     r236.0<1>:f      {Compacted}
        mad (8|M0)               r92.0<1>:f    r68.0<1;0>:f      r110.0<1;0>:f     r228.0<1>:f      {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r110.0<1;0>:f     r248.0<1>:f     
        mad (8|M0)               r69.0<1>:f    r85.0<1;0>:f      r110.0<1;0>:f     r254.0<1>:f      {Compacted}
        mad (8|M0)               r68.0<1>:f    r81.0<1;0>:f      r110.0<1;0>:f     r232.0<1>:f      {Compacted}
        mad (8|M0)               r67.0<1>:f    r77.0<1;0>:f      r110.0<1;0>:f     r240.0<1>:f      {Compacted}
        mad (8|M0)               r66.0<1>:f    r73.0<1;0>:f      r110.0<1;0>:f     r244.0<1>:f      {Compacted}
        mad (8|M0)               r76.0<1>:f    r89.0<1;0>:f      r164.0<1;0>:f     r222.0<1>:f      {Compacted}
(W)     mov (8|M0)               r34.0<1>:ud   0x0:ud                             
        mul (8|M0)               r25.0<1>:f    acc6.0<1;1,0>:f   r25.0<1;1,0>:f   {Compacted,$15.dst}
        mad (8|M0)               r64.0<1>:f    acc4.0<1;0>:f     r106.0<1;0>:f     r64.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r106.0<1;0>:f     r60.0<1>:f      
        mad (8|M0)               r57.0<1>:f    r57.0<1;0>:f      r106.0<1;0>:f     r56.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r106.0<1;0>:f     r52.0<1>:f      
        mad (8|M0)               r48.0<1>:f    r49.0<1;0>:f      r106.0<1;0>:f     r48.0<1>:f       {Compacted}
        mad (8|M0)               r45.0<1>:f    r45.0<1;0>:f      r106.0<1;0>:f     r44.0<1>:f       {Compacted}
        mad (8|M0)               r41.0<1>:f    r41.0<1;0>:f      r106.0<1;0>:f     r40.0<1>:f       {Compacted}
        mad (8|M0)               r65.0<1>:f    r96.0<1;0>:f      acc5.0<1;0>:f     r235.0<1>:f      {Compacted}
        mad (8|M0)               r73.0<1>:f    r92.0<1;0>:f      acc5.0<1;0>:f     r227.0<1>:f      {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     acc5.0<1;0>:f     r247.0<1>:f     
        mad (8|M0)               r69.0<1>:f    r69.0<1;0>:f      acc5.0<1;0>:f     r253.0<1>:f      {Compacted}
        mad (8|M0)               r68.0<1>:f    r68.0<1;0>:f      acc5.0<1;0>:f     r231.0<1>:f      {Compacted}
        mad (8|M0)               r67.0<1>:f    r67.0<1;0>:f      acc5.0<1;0>:f     r239.0<1>:f      {Compacted}
        mad (8|M0)               acc5.0<1>:f   r66.0<1;0>:f      acc5.0<1;0>:f     r243.0<1>:f      {Compacted}
        mul (8|M0)               r71.0<1>:f    acc6.0<1;1,0>:f   r21.0<1;1,0>:f   {Compacted,$5.dst}
        mul (8|M0)               r80.0<1>:f    acc6.0<1;1,0>:f   r17.0<1;1,0>:f   {Compacted,$8.dst}
        mul (8|M0)               r75.0<1>:f    acc6.0<1;1,0>:f   r5.0<1;1,0>:f    {Compacted,$10.dst}
        mul (8|M0)               r77.0<1>:f    acc6.0<1;1,0>:f   r13.0<1;1,0>:f   {Compacted,$9.dst}
        mul (8|M0)               acc4.0<1>:f   acc6.0<1;1,0>:f   r33.0<1;1,0>:f   {Compacted,$7.dst}
        mul (8|M0)               acc6.0<1>:f   acc6.0<1;1,0>:f   r29.0<1;1,0>:f   {Compacted,$4.dst}
        add (8|M0)               r34.0<1>:f    r35.0<1;1,0>:f    r76.0<1;1,0>:f   {Compacted,I@1}
        mad (8|M0)               r53.0<1>:f    r64.0<1;0>:f      acc1.0<1;0>:f     r63.0<1>:f       {Compacted}
        mad (8|M0)               r21.0<1>:f    acc2.0<1;0>:f     acc1.0<1;0>:f     r59.0<1>:f      
        mad (8|M0)               r49.0<1>:f    r57.0<1;0>:f      acc1.0<1;0>:f     r55.0<1>:f       {Compacted}
        mad (8|M0)               r52.0<1>:f    acc0.0<1;0>:f     acc1.0<1;0>:f     r51.0<1>:f      
        mad (8|M0)               r29.0<1>:f    r48.0<1;0>:f      acc1.0<1;0>:f     r47.0<1>:f       {Compacted}
        mad (8|M0)               r17.0<1>:f    r45.0<1;0>:f      acc1.0<1;0>:f     r43.0<1>:f       {Compacted}
        mad (8|M0)               r45.0<1>:f    r41.0<1;0>:f      acc1.0<1;0>:f     r39.0<1>:f       {Compacted}
        mad (8|M0)               r65.0<1>:f    r65.0<1;0>:f      acc7.0<1;0>:f     r234.0<1>:f      {Compacted}
        mad (8|M0)               r40.0<1>:f    r73.0<1;0>:f      acc7.0<1;0>:f     r226.0<1>:f      {Compacted}
        mad (8|M0)               r56.0<1>:f    acc3.0<1;0>:f     acc7.0<1;0>:f     r246.0<1>:f     
        mad (8|M0)               r37.0<1>:f    r69.0<1;0>:f      acc7.0<1;0>:f     r252.0<1>:f      {Compacted}
        mad (8|M0)               r36.0<1>:f    r68.0<1;0>:f      acc7.0<1;0>:f     r230.0<1>:f      {Compacted}
        mad (8|M0)               r35.0<1>:f    r67.0<1;0>:f      acc7.0<1;0>:f     r238.0<1>:f      {Compacted}
        mad (8|M0)               acc5.0<1>:f   acc5.0<1;0>:f     acc7.0<1;0>:f     r242.0<1>:f     
        mad (8|M0)               r44.0<1>:f    acc4.0<1;0>:f     r134.0<1;0>:f     r32.0<1>:f      
        mad (8|M0)               r28.0<1>:f    acc6.0<1;0>:f     r134.0<1;0>:f     r28.0<1>:f      
        mad (8|M0)               r13.0<1>:f    r25.0<1;0>:f      r134.0<1;0>:f     r24.0<1>:f       {Compacted}
        mad (8|M0)               r43.0<1>:f    r71.0<1;0>:f      r134.0<1;0>:f     r20.0<1>:f       {Compacted}
        mad (8|M0)               r48.0<1>:f    r80.0<1;0>:f      r134.0<1;0>:f     r16.0<1>:f       {Compacted}
        mad (8|M0)               r5.0<1>:f     r77.0<1;0>:f      r134.0<1;0>:f     r12.0<1>:f       {Compacted}
        mad (8|M0)               r25.0<1>:f    r75.0<1;0>:f      r134.0<1;0>:f     r4.0<1>:f        {Compacted}
(W)     mov (4|M0)               r47.0<1>:ud   r34.4<1;1,0>:ud                 
        mad (8|M0)               r24.0<1>:f    r53.0<1;0>:f      r108.0<1;0>:f     r62.0<1>:f       {Compacted}
        mad (8|M0)               r32.0<1>:f    r21.0<1;0>:f      r108.0<1;0>:f     r58.0<1>:f       {Compacted}
        mad (8|M0)               r21.0<1>:f    r49.0<1;0>:f      r108.0<1;0>:f     r54.0<1>:f       {Compacted}
        mad (8|M0)               r20.0<1>:f    r52.0<1;0>:f      r108.0<1;0>:f     r50.0<1>:f       {Compacted}
        mad (8|M0)               r29.0<1>:f    r29.0<1;0>:f      r108.0<1;0>:f     r46.0<1>:f       {Compacted}
        mad (8|M0)               r17.0<1>:f    r17.0<1;0>:f      r108.0<1;0>:f     r42.0<1>:f       {Compacted}
        mad (8|M0)               r16.0<1>:f    r45.0<1;0>:f      r108.0<1;0>:f     r38.0<1>:f       {Compacted}
        add (8|M0)               acc5.0<1>:f   r176.0<1;1,0>:f   acc5.0<1;1,0>:f 
        add (8|M0)               r41.0<1>:f    r98.0<1;1,0>:f    r65.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc6.0<1>:f   r44.0<1;0>:f      r132.0<1;0>:f     r31.0<1>:f       {Compacted}
        mad (8|M0)               acc7.0<1>:f   r28.0<1;0>:f      r132.0<1;0>:f     r27.0<1>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r13.0<1;0>:f      r132.0<1;0>:f     r23.0<1>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   r43.0<1;0>:f      r132.0<1;0>:f     r19.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r48.0<1;0>:f      r132.0<1;0>:f     r15.0<1>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   r5.0<1;0>:f       r132.0<1;0>:f     r11.0<1>:f       {Compacted}
        mad (8|M0)               acc4.0<1>:f   r25.0<1;0>:f      r132.0<1;0>:f     r3.0<1>:f        {Compacted}
        add (8|M0)               r40.0<1>:f    r99.0<1;1,0>:f    r40.0<1;1,0>:f   {Compacted}
        add (8|M0)               r39.0<1>:f    r101.0<1;1,0>:f   r56.0<1;1,0>:f   {Compacted}
        add (8|M0)               r37.0<1>:f    r173.0<1;1,0>:f   r37.0<1;1,0>:f   {Compacted}
        add (8|M0)               r36.0<1>:f    r174.0<1;1,0>:f   r36.0<1;1,0>:f   {Compacted}
        add (8|M0)               r35.0<1>:f    r175.0<1;1,0>:f   r35.0<1;1,0>:f   {Compacted}
(W)     add (4|M0)               r3.0<1>:f     r34.0<1;1,0>:f    r47.0<1;1,0>:f   {I@1}
        add (8|M0)               r16.0<1>:f    acc5.0<1;1,0>:f   r16.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r4.0<1>:f     acc6.0<1;0>:f     r164.0<1;0>:f     r30.0<1>:f      
        mad (8|M0)               r15.0<1>:f    acc7.0<1;0>:f     r164.0<1;0>:f     r26.0<1>:f      
        mad (8|M0)               r13.0<1>:f    acc3.0<1;0>:f     r164.0<1;0>:f     r22.0<1>:f      
        mad (8|M0)               r12.0<1>:f    acc2.0<1;0>:f     r164.0<1;0>:f     r18.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r164.0<1;0>:f     r14.0<1>:f      
        mad (8|M0)               r5.0<1>:f     acc1.0<1;0>:f     r164.0<1;0>:f     r10.0<1>:f      
        mad (8|M0)               acc4.0<1>:f   acc4.0<1;0>:f     r164.0<1;0>:f     r2.0<1>:f       
        add (8|M0)               acc1.0<1>:f   r41.0<1;1,0>:f    r24.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc5.0<1>:f   r40.0<1;1,0>:f    r32.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc6.0<1>:f   r39.0<1;1,0>:f    r21.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc7.0<1>:f   r37.0<1;1,0>:f    r20.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc3.0<1>:f   r36.0<1;1,0>:f    r29.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc2.0<1>:f   r35.0<1;1,0>:f    r17.0<1;1,0>:f   {Compacted}
(W)     add (1|M0)               r3.4<1>:f     r3.0<0;1,0>:f     r3.2<0;1,0>:f   
(W)     add (1|M0)               r3.5<1>:f     r3.1<0;1,0>:f     r3.3<0;1,0>:f   
        add (8|M0)               r14.0<1>:f    r16.0<1;1,0>:f    acc4.0<1;1,0>:f 
        add (8|M0)               r4.0<1>:f     acc1.0<1;1,0>:f   r4.0<1;1,0>:f    {Compacted}
        add (8|M0)               r10.0<1>:f    acc5.0<1;1,0>:f   r15.0<1;1,0>:f   {Compacted}
        add (8|M0)               r13.0<1>:f    acc6.0<1;1,0>:f   r13.0<1;1,0>:f   {Compacted}
        add (8|M0)               r12.0<1>:f    acc7.0<1;1,0>:f   r12.0<1;1,0>:f   {Compacted}
        add (8|M0)               r11.0<1>:f    acc3.0<1;1,0>:f   acc0.0<1;1,0>:f 
(W)     shl (1|M0)               r2.4<1>:d     r111.2<0;1,0>:d   5:w              
        add (8|M0)               r5.0<1>:f     acc2.0<1;1,0>:f   r5.0<1;1,0>:f    {Compacted}
(W)     add (1|M0)               r2.0<1>:f     r3.4<0;1,0>:f     r3.5<0;1,0>:f    {F@7}
(~f0.1) goto (8|M0)                          L10984                  L10984                
L10944:
(W)     mul (1|M0)               r3.0<1>:f     r2.0<0;1,0>:f     0.0625:f               {Compacted,F@1}
(W)     add (1|M0)               r2.0<1>:d     r2.4<0;1,0>:d     8192:w               {A@1}
(W)     send.slm (1|M0)          null     r2      r3:1    0x0            0x02008504           {A@1,$11} // wr:1+1, rd:0; store.slm.d32x1t.a32
L10984:
        join (8|M0)                          L12368                                
L11000:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                              {$11.src}
        mov (8|M0)               r3.0<1>:ud    r4.0<1;1,0>:ud                  
(W)     mov (4|M0)               r2.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r2.0<1>:f     r3.0<1;1,0>:f     r2.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.5<1>:f     r2.0<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.6<1>:f     r2.1<0;1,0>:f     r2.3<0;1,0>:f   
(W)     add (1|M0)               r2.0<1>:f     r2.5<0;1,0>:f     r2.6<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L11168                  L11168                
L11128:
(W)     mul (1|M0)               r3.0<1>:f     r2.0<0;1,0>:f     0.0625:f               {Compacted,F@1}
(W)     add (1|M0)               r2.0<1>:d     r2.4<0;1,0>:d     8196:w               {F@1}
(W)     send.slm (1|M0)          null     r2      r3:1    0x0            0x02008504           {A@1,$12} // wr:1+1, rd:0; store.slm.d32x1t.a32
L11168:
        join (8|M0)                          L12368                                
L11184:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                              {$12.src}
        mov (8|M0)               r3.0<1>:ud    r10.0<1;1,0>:ud                 
(W)     mov (4|M0)               r2.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r2.0<1>:f     r3.0<1;1,0>:f     r2.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.5<1>:f     r2.0<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.6<1>:f     r2.1<0;1,0>:f     r2.3<0;1,0>:f   
(W)     add (1|M0)               r2.0<1>:f     r2.5<0;1,0>:f     r2.6<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L11352                  L11352                
L11312:
(W)     mul (1|M0)               r3.0<1>:f     r2.0<0;1,0>:f     0.0625:f               {Compacted,F@1}
(W)     add (1|M0)               r2.0<1>:d     r2.4<0;1,0>:d     8200:w               {F@1}
(W)     send.slm (1|M0)          null     r2      r3:1    0x0            0x02008504           {A@1,$13} // wr:1+1, rd:0; store.slm.d32x1t.a32
L11352:
        join (8|M0)                          L12368                                
L11368:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                              {$13.src}
        mov (8|M0)               r3.0<1>:ud    r13.0<1;1,0>:ud                 
(W)     mov (4|M0)               r2.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r2.0<1>:f     r3.0<1;1,0>:f     r2.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.5<1>:f     r2.0<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.6<1>:f     r2.1<0;1,0>:f     r2.3<0;1,0>:f   
(W)     add (1|M0)               r2.0<1>:f     r2.5<0;1,0>:f     r2.6<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L11536                  L11536                
L11496:
(W)     mul (1|M0)               r3.0<1>:f     r2.0<0;1,0>:f     0.0625:f               {Compacted,F@1}
(W)     add (1|M0)               r2.0<1>:d     r2.4<0;1,0>:d     8204:w               {F@1}
(W)     send.slm (1|M0)          null     r2      r3:1    0x0            0x02008504           {A@1,$14} // wr:1+1, rd:0; store.slm.d32x1t.a32
L11536:
        join (8|M0)                          L12368                                
L11552:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                              {$14.src}
        mov (8|M0)               r3.0<1>:ud    r12.0<1;1,0>:ud                 
(W)     mov (4|M0)               r2.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r2.0<1>:f     r3.0<1;1,0>:f     r2.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.5<1>:f     r2.0<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.6<1>:f     r2.1<0;1,0>:f     r2.3<0;1,0>:f   
(W)     add (1|M0)               r2.0<1>:f     r2.5<0;1,0>:f     r2.6<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L11720                  L11720                
L11680:
(W)     mul (1|M0)               r3.0<1>:f     r2.0<0;1,0>:f     0.0625:f               {Compacted,F@1}
(W)     add (1|M0)               r2.0<1>:d     r2.4<0;1,0>:d     8208:w               {F@1}
(W)     send.slm (1|M0)          null     r2      r3:1    0x0            0x02008504           {A@1,$1} // wr:1+1, rd:0; store.slm.d32x1t.a32
L11720:
        join (8|M0)                          L12368                                
L11736:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                              {$1.src}
        mov (8|M0)               r3.0<1>:ud    r11.0<1;1,0>:ud                 
(W)     mov (4|M0)               r2.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r2.0<1>:f     r3.0<1;1,0>:f     r2.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.5<1>:f     r2.0<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.6<1>:f     r2.1<0;1,0>:f     r2.3<0;1,0>:f   
(W)     add (1|M0)               r2.0<1>:f     r2.5<0;1,0>:f     r2.6<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L11904                  L11904                
L11864:
(W)     mul (1|M0)               r3.0<1>:f     r2.0<0;1,0>:f     0.0625:f               {Compacted,F@1}
(W)     add (1|M0)               r2.0<1>:d     r2.4<0;1,0>:d     8212:w               {F@1}
(W)     send.slm (1|M0)          null     r2      r3:1    0x0            0x02008504           {A@1,$4} // wr:1+1, rd:0; store.slm.d32x1t.a32
L11904:
        join (8|M0)                          L12368                                
L11920:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                              {$4.src}
        mov (8|M0)               r3.0<1>:ud    r5.0<1;1,0>:ud                  
(W)     mov (4|M0)               r2.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r2.0<1>:f     r3.0<1;1,0>:f     r2.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.5<1>:f     r2.0<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.6<1>:f     r2.1<0;1,0>:f     r2.3<0;1,0>:f   
(W)     add (1|M0)               r2.0<1>:f     r2.5<0;1,0>:f     r2.6<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L12088                  L12088                
L12048:
(W)     mul (1|M0)               r3.0<1>:f     r2.0<0;1,0>:f     0.0625:f               {Compacted,F@1}
(W)     add (1|M0)               r2.0<1>:d     r2.4<0;1,0>:d     8216:w               {F@1}
(W)     send.slm (1|M0)          null     r2      r3:1    0x0            0x02008504           {A@1,$5} // wr:1+1, rd:0; store.slm.d32x1t.a32
L12088:
        join (8|M0)                          L12368                                
L12104:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                              {$5.src}
        mov (8|M0)               r3.0<1>:ud    r14.0<1;1,0>:ud                 
(W)     mov (4|M0)               r2.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r2.0<1>:f     r3.0<1;1,0>:f     r2.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.5<1>:f     r2.0<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.6<1>:f     r2.1<0;1,0>:f     r2.3<0;1,0>:f   
(W)     add (1|M0)               r2.0<1>:f     r2.5<0;1,0>:f     r2.6<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L12272                  L12272                
L12232:
(W)     mul (1|M0)               r3.0<1>:f     r2.0<0;1,0>:f     0.0625:f               {Compacted,F@1}
(W)     add (1|M0)               r2.0<1>:d     r2.4<0;1,0>:d     8220:w               {F@1}
(W)     send.slm (1|M0)          null     r2      r3:1    0x0            0x02008504           {A@1,$3} // wr:1+1, rd:0; store.slm.d32x1t.a32
L12272:
        join (8|M0)                          L12368                                
L12288:
(W)     add (1|M0)               r212.7<1>:d   r111.2<0;1,0>:d   16:w              
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r212.7<0;1,0>:ud  r111.1<0;1,0>:ud {I@1}
(~f1.1) goto (8|M0)                          L12368                  L12368                
L12336:
(W)     mov (1|M0)               r111.2<1>:d   r212.7<0;1,0>:d                 
(W)     jmpi                                 L4096                                
L12368:
        join (8|M0)                          L14536                                
L12384:
        sync.allrd                           ($1,$2,$3,$4,$5,$11,$12,$13,$14)                
(W)     send.slm (1|M0)          r2       r9      null:0  0x0            0x0210001F           {$6} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$6.dst}
(W)     mov (1|M0)               r2.2<1>:f     0.0:f                               {Compacted,I@1}
(W)     mov (2|M0)               r2.10<1>:ub   r9.11<0;1,0>:ub                  {F@1}
(W)     send.gtwy (1|M0)         null     r2      null:0  0x0            0x02000004           {A@1,$7} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(~f0.0) goto (8|M0)                          L13456                  L13456                
L12504:
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r212.1<0;1,0>:ud  r210.0<1;1,0>:ud
(f1.1)  goto (8|M0)                          L12560                  L12560                
L12536:
        mov (8|M0)               r5.0<1>:f     -inf:f                               {Compacted}
        goto (8|M0)                          L12560                  L12752                
L12560:
        join (8|M0)                          L12752                                
L12576:
        mov (8|M0)               r4.0<1>:d     r210.0<1;1,0>:d                 
        mov (8|M0)               r5.0<1>:f     -inf:f                               {Compacted}
L12600:
        shl (8|M0)               r3.0<1>:d     r4.0<1;1,0>:d     5:w               {Compacted,I@1}
        or (8|M0)                acc0.0<1>:d   r3.0<1;1,0>:d     r111.5<0;1,0>:d  {I@1}
        add (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   8192:w              
        sync.nop                             null                             {Compacted,$7.src}
        send.slm (8|M0)          r2       r3      null:0  0x0            0x02100500           {A@1,$8} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$8.dst}
        sel (8|M0)    (ge)f0.0   r5.0<1>:f     r5.0<1;1,0>:f     r2.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r2.0<1>:d     r4.0<1;1,0>:d     8:w               {Compacted,F@1}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r2.0<1;1,0>:ud    r111.1<0;1,0>:ud {I@1}
(~f1.0) goto (8|M0)                          L12752                  L12752                
L12720:
        mov (8|M0)               r4.0<1>:d     r2.0<1;1,0>:d                   
(W)     jmpi                                 L12600                                
L12752:
        join (8|M0)                          L13456                                
L12768:
(W)     mov (8|M0)               r3.0<1>:ud    0xFF800000:ud                             
        mov (8|M0)               r3.0<1>:f     r5.0<1;1,0>:f                    {Compacted,I@1}
(W)     send.slm (1|M0)          r11      r215    null:0  0x0            0x02108500           {$9} // wr:1+0, rd:1; load.slm.d32x1t.a32
        sync.nop                             null                             {Compacted,$7.src}
(W)     mov (4|M0)               r2.0<1>:ud    r3.4<1;1,0>:ud                   {F@1}
(W)     sel (4|M0)    (ge)f0.0   r3.0<1>:f     r3.0<1;1,0>:f     r2.0<1;1,0>:f    {I@1}
(W)     mov (2|M0)               r2.0<1>:ud    r3.2<1;1,0>:ud                   {F@1}
(W)     sel (2|M0)    (ge)f0.0   r2.0<1>:f     r3.0<1;1,0>:f     r2.0<1;1,0>:f    {I@1}
(W)     sel (1|M0)    (ge)f0.0   r212.1<1>:f   r2.0<0;1,0>:f     r2.1<0;1,0>:f    {F@1}
        sync.nop                             null                             {Compacted,$9.dst}
(W)     sel (1|M0)    (ge)f0.0   r10.0<1>:f    r11.0<0;1,0>:f    r212.1<0;1,0>:f  {F@1}
(f1.1)  goto (8|M0)                          L12960                  L12960                
L12936:
        mov (8|M0)               r5.0<1>:f     0.0:f                               {Compacted}
        goto (8|M0)                          L12960                  L13200                
L12960:
        join (8|M0)                          L13200                                
L12976:
        mov (8|M0)               r4.0<1>:d     r210.0<1;1,0>:d                 
        mov (8|M0)               r5.0<1>:f     0.0:f                               {Compacted}
L13000:
        shl (8|M0)               r2.0<1>:d     r4.0<1;1,0>:d     5:w               {Compacted,I@1}
        or (8|M0)                acc0.0<1>:d   r2.0<1;1,0>:d     r111.5<0;1,0>:d  {I@1}
        add (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   8192:w              
        send.slm (8|M0)          r3       r2      null:0  0x0            0x02100500           {A@1,$10} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$10.dst}
        add (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     -r10.0<0;1,0>:f  {Compacted,F@3}
        mul (8|M0)               r3.0<1>:f     acc0.0<1;1,0>:f   1.442695e+00:f              
        math.exp (8|M0)          r3.0<1>:f     r3.0<1;1,0>:f                    {@1,$6}
        send.slm (8|M0)          null     r2      r3:1    0x0            0x02000504           {$6} // wr:1+1, rd:0; store.slm.d32.a32
        add (8|M0)               r2.0<1>:d     r4.0<1;1,0>:d     8:w               {Compacted,$6.src}
        add (8|M0)               r5.0<1>:f     r5.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r2.0<1;1,0>:ud    r111.1<0;1,0>:ud {I@1}
(~f1.1) goto (8|M0)                          L13200                  L13200                
L13168:
        mov (8|M0)               r4.0<1>:d     r2.0<1;1,0>:d                   
(W)     jmpi                                 L13000                                
L13200:
        join (8|M0)                          L13456                                
L13216:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                              {F@1}
        mov (8|M0)               r3.0<1>:ud    r5.0<1;1,0>:ud                  
(W)     mov (4|M0)               r2.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r2.0<1>:f     r3.0<1;1,0>:f     r2.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.4<1>:f     r2.0<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.5<1>:f     r2.1<0;1,0>:f     r2.3<0;1,0>:f   
(W)     add (1|M0)               r2.1<1>:f     r2.4<0;1,0>:f     r2.5<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L13456                  L13456                
L13344:
(W)     add (1|M0)               r212.1<1>:f   r11.0<0;1,0>:f    -r10.0<0;1,0>:f  {Compacted}
(W)     mul (1|M0)               r212.1<1>:f   r212.1<0;1,0>:f   1.442695e+00:f               {F@1}
(W)     math.exp (1|M0)          r3.0<1>:f     r212.1<0;1,0>:f                  {@1,$8}
(W)     send.slm (1|M0)          null     r217    r3:1    0x0            0x02008504           {$8} // wr:1+1, rd:0; store.slm.d32x1t.a32
(W)     send.slm (1|M0)          r2       r214    null:0  0x0            0x02108500           {$9} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mad (1|M0)               r2.0<1>:f     r2.1<0;0>:f       r3.0<0;0>:f       r2.0<0>:f        {Compacted,$9.dst}
(W)     send.slm (1|M0)          null     r214    r2:1    0x0            0x02008504           {A@1,$10} // wr:1+1, rd:0; store.slm.d32x1t.a32
(W)     send.slm (1|M0)          null     r215    r10:1   0x0            0x02008504           {$0} // wr:1+1, rd:0; store.slm.d32x1t.a32
L13456:
        join (8|M0)                          L14536                                
L13472:
        sync.allrd                           ($7,$10)                
(W)     send.slm (1|M0)          r2       r9      null:0  0x0            0x0210001F           {$6} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$6.dst}
(W)     mov (1|M0)               r2.2<1>:ud    0x0:ud                             
(W)     mov (2|M0)               r2.10<1>:ub   r9.11<0;1,0>:ub                 
(W)     send.gtwy (1|M0)         null     r2      null:0  0x0            0x02000004           {A@1,$9} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     mov (1|M0)               r2.0<1>:ud    0x2840:uw                              {$9.src}
(W)     mov (1|M0)               r212.7<1>:d   0:w                              
        sync.nop                             null                             {Compacted,$8.src}
(W)     send.slm (1|M0)          r3       r2      null:0  0x0            0x0210C500           {A@2,$6} // wr:1+0, rd:1; load.slm.d32x8t.a32
        mul (8|M0)               r114.0<1>:f   r114.0<1;1,0>:f   r3.0<0;1,0>:f    {Compacted,$6.dst}
        mul (8|M0)               r113.0<1>:f   r113.0<1;1,0>:f   r3.0<0;1,0>:f    {Compacted}
        mul (8|M0)               r116.0<1>:f   r116.0<1;1,0>:f   r3.1<0;1,0>:f    {Compacted}
        mul (8|M0)               r115.0<1>:f   r115.0<1;1,0>:f   r3.1<0;1,0>:f    {Compacted}
        mul (8|M0)               r118.0<1>:f   r118.0<1;1,0>:f   r3.2<0;1,0>:f    {Compacted}
        mul (8|M0)               r117.0<1>:f   r117.0<1;1,0>:f   r3.2<0;1,0>:f    {Compacted}
        mul (8|M0)               r120.0<1>:f   r120.0<1;1,0>:f   r3.3<0;1,0>:f    {Compacted}
        mul (8|M0)               r119.0<1>:f   r119.0<1;1,0>:f   r3.3<0;1,0>:f    {Compacted}
        mul (8|M0)               r122.0<1>:f   r122.0<1;1,0>:f   r3.4<0;1,0>:f    {Compacted}
        mul (8|M0)               r121.0<1>:f   r121.0<1;1,0>:f   r3.4<0;1,0>:f    {Compacted}
        mul (8|M0)               r124.0<1>:f   r124.0<1;1,0>:f   r3.5<0;1,0>:f    {Compacted}
        mul (8|M0)               r123.0<1>:f   r123.0<1;1,0>:f   r3.5<0;1,0>:f    {Compacted}
        mul (8|M0)               r126.0<1>:f   r126.0<1;1,0>:f   r3.6<0;1,0>:f    {Compacted}
        mul (8|M0)               r125.0<1>:f   r125.0<1;1,0>:f   r3.6<0;1,0>:f    {Compacted}
        mul (8|M0)               r128.0<1>:f   r128.0<1;1,0>:f   r3.7<0;1,0>:f    {Compacted}
        mul (8|M0)               r127.0<1>:f   r127.0<1;1,0>:f   r3.7<0;1,0>:f    {Compacted}
L13768:
(W)     shl (1|M0)               r212.1<1>:d   r212.7<0;1,0>:d   2:w               {I@1}
(W)     mov (1|M0)               a0.0<1>:ud    r6.6<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r213.1<1>:d   r212.7<0;1,0>:d   5:w              
(W)     add (1|M0)               r212.7<1>:d   r212.7<0;1,0>:d   1:w              
(W)     add (1|M0)               r2.0<1>:d     r212.1<0;1,0>:d   10336:w               {I@4}
(W)     add (1|M0)               r12.0<1>:d    r213.1<0;1,0>:d   8192:w               {I@3}
(W)     send.slm (1|M0)          r3       r2      null:0  0x0            0x02108500           {A@1,$2} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mul (1|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r111.8<0;1,0>:uw {Compacted,$2.dst}
(W)     mach (1|M0)              r2.0<1>:d     r3.0<0;1,0>:d     r111.4<0;1,0>:d  {Compacted}
        add3 (8|M0)              r4.0<1>:d     r2.0<0;0>:d       r111.6<0;0>:d     r102.0<1>:d      {I@1}
        add3 (8|M0)              r2.0<1>:d     r2.0<0;0>:d       r111.6<0;0>:d     r130.0<1>:d     
        send.ugm (8|M0)          r3       r4      null:0  a0.0        0x22100900           {ExBSO,A@2,$11} // wr:1+0, rd:1; load.ugm.d8u32.a32.bss[a0.0]
        send.ugm (8|M0)          r5       r2      null:0  a0.0        0x22100900           {ExBSO,A@1,$12} // wr:1+0, rd:1; load.ugm.d8u32.a32.bss[a0.0]
        mov (8|M0)               r4.0<1>:d     r3.0<4;1,0>:ub                   {$11.dst}
        mov (8|M0)               r3.0<1>:d     r5.0<4;1,0>:ub                   {$12.dst}
        cmp (8|M0)    (gt)f1.1   null<1>:uw    r5.0<4;1,0>:ub    0x7:uw             
        cmp (8|M0)    (eq)f1.0   null<1>:w     r5.0<4;1,0>:b     127:w              
        mov (8|M0)               r2.0<1>:f     r5.0<4;1,0>:ub                   {Compacted}
        sync.nop                             null                             {Compacted,$0.src}
        shl (8|M0)               r10.0<1>:d    r4.0<1;1,0>:d     22:w               {Compacted,I@4}
        shl (8|M0)               r20.0<1>:d    r4.0<1;1,0>:d     28:w               {Compacted}
        shr (8|M0)               r4.0<1>:ud    r4.0<1;1,0>:ud    4:w              
        shl (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     20:w               {Compacted,I@6}
        mul (8|M0)               r2.0<1>:f     r2.0<1;1,0>:f     1.953125e-03:f               {Compacted,F@1}
        bfn.0xE0 (8|M0)          r5.0<1>:ud    r10.0<1;0>:ud     r20.0<1;0>:ud     r111.0<0>:ud     {I@3} // (s0|s1)&s2
        shl (8|M0)               r11.0<1>:d    r4.0<1;1,0>:d     22:w               {Compacted,I@3}
        shl (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     28:w               {Compacted}
        add (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     1006632960:d               {I@4}
        mul (8|M0)               acc0.0<1>:f   r5.0<1;1,0>:f     8.507059e+37:f               {Compacted,I@4}
        bfn.0xE0 (8|M0)          r10.0<1>:ud   r11.0<1;0>:ud     r4.0<1;0>:ud      r111.0<0>:ud     {I@2} // (s0|s1)&s2
(W)     send.slm (1|M0)          r4       r12     null:0  0x0            0x0210C500           {A@1,$9} // wr:1+0, rd:1; load.slm.d32x8t.a32
(f1.1)  mov (8|M0)               r2.0<1>:f     r3.0<1;1,0>:f                   
(f1.0)  mov (8|M0)               r2.0<1>:f     qnan(0x3FFFFF):f                              
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r212.7<0;1,0>:ud  r111.1<0;1,0>:ud {F@2}
        mul (8|M0)               acc1.0<1>:f   r10.0<1;1,0>:f    8.507059e+37:f               {Compacted}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,F@2}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted}
        mad (8|M0)               r114.0<1>:f   r114.0<1;0>:f     acc0.0<1;0>:f     r4.0<0>:f        {Compacted,$9.dst}
        mad (8|M0)               r113.0<1>:f   r113.0<1;0>:f     acc1.0<1;0>:f     r4.0<0>:f        {Compacted}
        mad (8|M0)               r116.0<1>:f   r116.0<1;0>:f     acc0.0<1;0>:f     r4.1<0>:f        {Compacted}
        mad (8|M0)               r115.0<1>:f   r115.0<1;0>:f     acc1.0<1;0>:f     r4.1<0>:f        {Compacted}
        mad (8|M0)               r118.0<1>:f   r118.0<1;0>:f     acc0.0<1;0>:f     r4.2<0>:f        {Compacted}
        mad (8|M0)               r117.0<1>:f   r117.0<1;0>:f     acc1.0<1;0>:f     r4.2<0>:f        {Compacted}
        mad (8|M0)               r120.0<1>:f   r120.0<1;0>:f     acc0.0<1;0>:f     r4.3<0>:f        {Compacted}
        mad (8|M0)               r119.0<1>:f   r119.0<1;0>:f     acc1.0<1;0>:f     r4.3<0>:f        {Compacted}
        mad (8|M0)               r122.0<1>:f   r122.0<1;0>:f     acc0.0<1;0>:f     r4.4<0>:f        {Compacted}
        mad (8|M0)               r121.0<1>:f   r121.0<1;0>:f     acc1.0<1;0>:f     r4.4<0>:f        {Compacted}
        mad (8|M0)               r124.0<1>:f   r124.0<1;0>:f     acc0.0<1;0>:f     r4.5<0>:f        {Compacted}
        mad (8|M0)               r123.0<1>:f   r123.0<1;0>:f     acc1.0<1;0>:f     r4.5<0>:f        {Compacted}
        mad (8|M0)               r126.0<1>:f   r126.0<1;0>:f     acc0.0<1;0>:f     r4.6<0>:f        {Compacted}
        mad (8|M0)               r125.0<1>:f   r125.0<1;0>:f     acc1.0<1;0>:f     r4.6<0>:f        {Compacted}
        mad (8|M0)               r128.0<1>:f   r128.0<1;0>:f     acc0.0<1;0>:f     r4.7<0>:f        {Compacted}
        mad (8|M0)               r127.0<1>:f   r127.0<1;0>:f     acc1.0<1;0>:f     r4.7<0>:f        {Compacted}
(f1.1)  goto.b (8|M0)                        L14392                  L13768                
L14392:
        join (8|M0)                          L14536                                
L14408:
(W)     send.slm (1|M0)          r2       r9      null:0  0x0            0x0210001F           {$6} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$6.dst}
(W)     mov (1|M0)               r2.2<1>:f     0.0:f                               {Compacted,I@1}
(W)     mov (2|M0)               r2.10<1>:ub   r9.11<0;1,0>:ub                  {F@1}
(W)     send.gtwy (1|M0)         null     r2      null:0  0x0            0x02000004           {A@1,$15} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     add (1|M0)               r212.0<1>:d   r212.0<0;1,0>:d   1:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r212.0<0;1,0>:ud  r212.4<0;1,0>:ud {I@1}
(f1.0)  goto.b (8|M0)                        L14536                  L3744                
L14536:
        join (8|M0)                          L17160                                
L14552:
(W)     shl (1|M0)               r6.5<1>:d     r212.6<0;1,0>:d   3:w              
        sync.allrd                           ($1,$2,$3,$4,$5,$7,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     r1.0<1;1,0>:uw    3:w               {$0.src}
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                    {A@1}
        cmp (8|M0)    (eq)f0.1   null<1>:w     r1.0<1;1,0>:w     0:w              
        mov (8|M0)               r3.0<1>:ud    r114.0<1;1,0>:ud                 {$8.src}
(W)     mul (1|M0)               acc0.0<1>:d   r6.5<0;1,0>:d     r6.4<0;1,0>:uw   {I@5}
        mov (8|M0)               r4.0<1>:ud    r113.0<1;1,0>:ud                
        mov (8|M0)               r7.0<1>:ud    r116.0<1;1,0>:ud                
(W)     mach (1|M0)              r212.0<1>:d   r6.5<0;1,0>:d     r6.2<0;1,0>:d   
        mov (8|M0)               r8.0<1>:f     r115.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r10.0<1>:f    r118.0<1;1,0>:f                  {Compacted,$0.src}
        mov (8|M0)               r11.0<1>:f    r117.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r12.0<1>:f    r120.0<1;1,0>:f                  {Compacted}
(W)     add3 (1|M0)              r6.3<1>:d     r212.0<0;0>:d     r212.2<0;0>:d     r213.0<0>:d      {I@1}
        mov (8|M0)               r13.0<1>:f    r119.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r14.0<1>:f    r122.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r15.0<1>:f    r121.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r16.0<1>:f    r124.0<1;1,0>:f                  {Compacted}
(W)     mul (1|M0)               r6.3<1>:d     r6.3<0;1,0>:d     1032:w               {Compacted,I@1}
        mov (8|M0)               r17.0<1>:f    r123.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r18.0<1>:f    r126.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r19.0<1>:f    r125.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r20.0<1>:f    r128.0<1;1,0>:f                  {Compacted}
        add (8|M0)               r5.0<1>:d     r6.3<0;1,0>:d     r2.0<1;1,0>:d    {Compacted,I@1}
        mov (8|M0)               r21.0<1>:f    r127.0<1;1,0>:f                  {Compacted}
        sync.nop                             null                             {Compacted,I@1}
        send.ugm (8|M0)          null     r5      r3:2    a0.0        0x22001504           {ExBSO,$9} // wr:1+2, rd:0; store.ugm.d32x2.a32.bss[a0.0]
(~f0.1) goto (8|M0)                          L15024                  L15024                
L14888:
(W)     mov (1|M0)               r212.0<1>:ud  0x2820:uw                             
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$9.src}
(W)     send.slm (1|M0)          r4       r212    null:0  0x0            0x02108500           {A@2,$10} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r212.0<1>:ud  0x2800:uw                              {$10.src}
(W)     send.slm (1|M0)          r3       r212    null:0  0x0            0x02108500           {A@1,$11} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     add (1|M0)               r212.0<1>:ud  r6.3<0;1,0>:d     1024:w               {$11.src}
        sync.nop                             null                             {Compacted,$11.dst}
(W)     mov (1|M0)               r3.1<1>:f     r4.0<0;1,0>:f                    {Compacted,$10.dst}
(W)     send.ugm (1|M0)          null     r212    r3:1    a0.0        0x22009504           {ExBSO,A@1,$12} // wr:1+1, rd:0; store.ugm.d32x2t.a32.bss[a0.0]
L15024:
        join (8|M0)                          L17160                                
L15040:
(W)     add (1|M0)               r6.3<1>:d     r6.5<0;1,0>:d     1:w              
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                    {A@1}
        cmp (8|M0)    (eq)f0.0   null<1>:w     r1.0<1;1,0>:w     1:w              
(W)     mul (1|M0)               acc0.0<1>:d   r6.3<0;1,0>:d     r6.4<0;1,0>:uw   {I@3}
(W)     mach (1|M0)              r212.0<1>:d   r6.3<0;1,0>:d     r6.2<0;1,0>:d    {$12.src}
(W)     add3 (1|M0)              r6.3<1>:d     r212.0<0;0>:d     r212.2<0;0>:d     r213.0<0>:d      {I@1}
(W)     mul (1|M0)               r6.3<1>:d     r6.3<0;1,0>:d     1032:w               {Compacted,I@1}
        sync.nop                             null                             {Compacted,$9.src}
        add (8|M0)               r3.0<1>:d     r6.3<0;1,0>:d     r2.0<1;1,0>:d    {Compacted,I@1}
        send.ugm (8|M0)          null     r3      r7:2    a0.0        0x22001504           {ExBSO,A@1,$13} // wr:1+2, rd:0; store.ugm.d32x2.a32.bss[a0.0]
(~f0.0) goto (8|M0)                          L15328                  L15328                
L15192:
(W)     mov (1|M0)               r212.0<1>:ud  0x2824:uw                             
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                    {A@1}
(W)     send.slm (1|M0)          r4       r212    null:0  0x0            0x02108500           {A@2,$14} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r212.0<1>:ud  0x2804:uw                              {$14.src}
        sync.nop                             null                             {Compacted,$13.src}
(W)     send.slm (1|M0)          r3       r212    null:0  0x0            0x02108500           {A@1,$15} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     add (1|M0)               r212.0<1>:ud  r6.3<0;1,0>:d     1024:w               {$15.src}
        sync.nop                             null                             {Compacted,$15.dst}
(W)     mov (1|M0)               r3.1<1>:f     r4.0<0;1,0>:f                    {Compacted,$14.dst}
(W)     send.ugm (1|M0)          null     r212    r3:1    a0.0        0x22009504           {ExBSO,A@1,$0} // wr:1+1, rd:0; store.ugm.d32x2t.a32.bss[a0.0]
L15328:
        join (8|M0)                          L17160                                
L15344:
(W)     add (1|M0)               r6.3<1>:d     r6.5<0;1,0>:d     2:w              
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                    {A@1}
        cmp (8|M0)    (eq)f1.1   null<1>:w     r1.0<1;1,0>:w     2:w              
(W)     mul (1|M0)               acc0.0<1>:d   r6.3<0;1,0>:d     r6.4<0;1,0>:uw   {I@3}
(W)     mach (1|M0)              r212.0<1>:d   r6.3<0;1,0>:d     r6.2<0;1,0>:d    {$0.src}
(W)     add3 (1|M0)              r6.3<1>:d     r212.0<0;0>:d     r212.2<0;0>:d     r213.0<0>:d      {I@1}
(W)     mul (1|M0)               r6.3<1>:d     r6.3<0;1,0>:d     1032:w               {Compacted,I@1}
        sync.nop                             null                             {Compacted,$13.src}
        add (8|M0)               r3.0<1>:d     r6.3<0;1,0>:d     r2.0<1;1,0>:d    {Compacted,I@1}
        send.ugm (8|M0)          null     r3      r10:2   a0.0        0x22001504           {ExBSO,A@1,$1} // wr:1+2, rd:0; store.ugm.d32x2.a32.bss[a0.0]
(~f1.1) goto (8|M0)                          L15632                  L15632                
L15496:
(W)     mov (1|M0)               r212.0<1>:ud  0x2828:uw                             
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                    {A@1}
(W)     send.slm (1|M0)          r4       r212    null:0  0x0            0x02108500           {A@2,$2} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r212.0<1>:ud  0x2808:uw                              {$2.src}
        sync.nop                             null                             {Compacted,$1.src}
(W)     send.slm (1|M0)          r3       r212    null:0  0x0            0x02108500           {A@1,$3} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     add (1|M0)               r212.0<1>:ud  r6.3<0;1,0>:d     1024:w               {$3.src}
        sync.nop                             null                             {Compacted,$3.dst}
(W)     mov (1|M0)               r3.1<1>:f     r4.0<0;1,0>:f                    {Compacted,$2.dst}
(W)     send.ugm (1|M0)          null     r212    r3:1    a0.0        0x22009504           {ExBSO,A@1,$4} // wr:1+1, rd:0; store.ugm.d32x2t.a32.bss[a0.0]
L15632:
        join (8|M0)                          L17160                                
L15648:
(W)     add (1|M0)               r6.3<1>:d     r6.5<0;1,0>:d     3:w              
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                    {A@1}
        cmp (8|M0)    (eq)f1.0   null<1>:w     r1.0<1;1,0>:w     3:w              
(W)     mul (1|M0)               acc0.0<1>:d   r6.3<0;1,0>:d     r6.4<0;1,0>:uw   {I@3}
(W)     mach (1|M0)              r212.0<1>:d   r6.3<0;1,0>:d     r6.2<0;1,0>:d    {$4.src}
(W)     add3 (1|M0)              r6.3<1>:d     r212.0<0;0>:d     r212.2<0;0>:d     r213.0<0>:d      {I@1}
(W)     mul (1|M0)               r6.3<1>:d     r6.3<0;1,0>:d     1032:w               {Compacted,I@1}
        sync.nop                             null                             {Compacted,$1.src}
        add (8|M0)               r3.0<1>:d     r6.3<0;1,0>:d     r2.0<1;1,0>:d    {Compacted,I@1}
        send.ugm (8|M0)          null     r3      r12:2   a0.0        0x22001504           {ExBSO,A@1,$5} // wr:1+2, rd:0; store.ugm.d32x2.a32.bss[a0.0]
(~f1.0) goto (8|M0)                          L15936                  L15936                
L15800:
(W)     mov (1|M0)               r212.0<1>:ud  0x282C:uw                             
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                    {A@1}
(W)     send.slm (1|M0)          r4       r212    null:0  0x0            0x02108500           {A@2,$6} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r212.0<1>:ud  0x280C:uw                              {$6.src}
        sync.nop                             null                             {Compacted,$5.src}
(W)     send.slm (1|M0)          r3       r212    null:0  0x0            0x02108500           {A@1,$7} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     add (1|M0)               r212.0<1>:ud  r6.3<0;1,0>:d     1024:w               {$7.src}
        sync.nop                             null                             {Compacted,$7.dst}
(W)     mov (1|M0)               r3.1<1>:f     r4.0<0;1,0>:f                    {Compacted,$6.dst}
(W)     send.ugm (1|M0)          null     r212    r3:1    a0.0        0x22009504           {ExBSO,A@1,$8} // wr:1+1, rd:0; store.ugm.d32x2t.a32.bss[a0.0]
L15936:
        join (8|M0)                          L17160                                
L15952:
(W)     add (1|M0)               r6.3<1>:d     r6.5<0;1,0>:d     4:w              
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                    {A@1}
        cmp (8|M0)    (eq)f0.1   null<1>:w     r1.0<1;1,0>:w     4:w              
(W)     mul (1|M0)               acc0.0<1>:d   r6.3<0;1,0>:d     r6.4<0;1,0>:uw   {I@3}
(W)     mach (1|M0)              r212.0<1>:d   r6.3<0;1,0>:d     r6.2<0;1,0>:d    {$8.src}
(W)     add3 (1|M0)              r6.3<1>:d     r212.0<0;0>:d     r212.2<0;0>:d     r213.0<0>:d      {I@1}
(W)     mul (1|M0)               r6.3<1>:d     r6.3<0;1,0>:d     1032:w               {Compacted,I@1}
        sync.nop                             null                             {Compacted,$5.src}
        add (8|M0)               r3.0<1>:d     r6.3<0;1,0>:d     r2.0<1;1,0>:d    {Compacted,I@1}
        send.ugm (8|M0)          null     r3      r14:2   a0.0        0x22001504           {ExBSO,A@1,$9} // wr:1+2, rd:0; store.ugm.d32x2.a32.bss[a0.0]
(~f0.1) goto (8|M0)                          L16240                  L16240                
L16104:
(W)     mov (1|M0)               r212.0<1>:ud  0x2830:uw                             
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                    {A@1}
(W)     send.slm (1|M0)          r4       r212    null:0  0x0            0x02108500           {A@2,$10} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r212.0<1>:ud  0x2810:uw                              {$10.src}
        sync.nop                             null                             {Compacted,$9.src}
(W)     send.slm (1|M0)          r3       r212    null:0  0x0            0x02108500           {A@1,$11} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     add (1|M0)               r212.0<1>:ud  r6.3<0;1,0>:d     1024:w               {$11.src}
        sync.nop                             null                             {Compacted,$11.dst}
(W)     mov (1|M0)               r3.1<1>:f     r4.0<0;1,0>:f                    {Compacted,$10.dst}
(W)     send.ugm (1|M0)          null     r212    r3:1    a0.0        0x22009504           {ExBSO,A@1,$12} // wr:1+1, rd:0; store.ugm.d32x2t.a32.bss[a0.0]
L16240:
        join (8|M0)                          L17160                                
L16256:
(W)     add (1|M0)               r6.3<1>:d     r6.5<0;1,0>:d     5:w              
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                    {A@1}
        cmp (8|M0)    (eq)f0.0   null<1>:w     r1.0<1;1,0>:w     5:w              
(W)     mul (1|M0)               acc0.0<1>:d   r6.3<0;1,0>:d     r6.4<0;1,0>:uw   {I@3}
(W)     mach (1|M0)              r212.0<1>:d   r6.3<0;1,0>:d     r6.2<0;1,0>:d    {$12.src}
(W)     add3 (1|M0)              r6.3<1>:d     r212.0<0;0>:d     r212.2<0;0>:d     r213.0<0>:d      {I@1}
(W)     mul (1|M0)               r6.3<1>:d     r6.3<0;1,0>:d     1032:w               {Compacted,I@1}
        sync.nop                             null                             {Compacted,$9.src}
        add (8|M0)               r3.0<1>:d     r6.3<0;1,0>:d     r2.0<1;1,0>:d    {Compacted,I@1}
        send.ugm (8|M0)          null     r3      r16:2   a0.0        0x22001504           {ExBSO,A@1,$13} // wr:1+2, rd:0; store.ugm.d32x2.a32.bss[a0.0]
(~f0.0) goto (8|M0)                          L16544                  L16544                
L16408:
(W)     mov (1|M0)               r212.0<1>:ud  0x2834:uw                             
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                    {A@1}
(W)     send.slm (1|M0)          r4       r212    null:0  0x0            0x02108500           {A@2,$14} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r212.0<1>:ud  0x2814:uw                              {$14.src}
        sync.nop                             null                             {Compacted,$13.src}
(W)     send.slm (1|M0)          r3       r212    null:0  0x0            0x02108500           {A@1,$15} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     add (1|M0)               r212.0<1>:ud  r6.3<0;1,0>:d     1024:w               {$15.src}
        sync.nop                             null                             {Compacted,$15.dst}
(W)     mov (1|M0)               r3.1<1>:f     r4.0<0;1,0>:f                    {Compacted,$14.dst}
(W)     send.ugm (1|M0)          null     r212    r3:1    a0.0        0x22009504           {ExBSO,A@1,$0} // wr:1+1, rd:0; store.ugm.d32x2t.a32.bss[a0.0]
L16544:
        join (8|M0)                          L17160                                
L16560:
(W)     add (1|M0)               r6.3<1>:d     r6.5<0;1,0>:d     6:w              
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                    {A@1}
        cmp (8|M0)    (eq)f1.1   null<1>:w     r1.0<1;1,0>:w     6:w              
(W)     mul (1|M0)               acc0.0<1>:d   r6.3<0;1,0>:d     r6.4<0;1,0>:uw   {I@3}
(W)     mach (1|M0)              r212.0<1>:d   r6.3<0;1,0>:d     r6.2<0;1,0>:d    {$0.src}
(W)     add3 (1|M0)              r6.3<1>:d     r212.0<0;0>:d     r212.2<0;0>:d     r213.0<0>:d      {I@1}
(W)     mul (1|M0)               r6.3<1>:d     r6.3<0;1,0>:d     1032:w               {Compacted,I@1}
        sync.nop                             null                             {Compacted,$13.src}
        add (8|M0)               r3.0<1>:d     r6.3<0;1,0>:d     r2.0<1;1,0>:d    {Compacted,I@1}
        send.ugm (8|M0)          null     r3      r18:2   a0.0        0x22001504           {ExBSO,A@1,$1} // wr:1+2, rd:0; store.ugm.d32x2.a32.bss[a0.0]
(~f1.1) goto (8|M0)                          L16848                  L16848                
L16712:
(W)     mov (1|M0)               r212.0<1>:ud  0x2838:uw                             
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                    {A@1}
(W)     send.slm (1|M0)          r4       r212    null:0  0x0            0x02108500           {A@2,$2} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r212.0<1>:ud  0x2818:uw                              {$2.src}
        sync.nop                             null                             {Compacted,$1.src}
(W)     send.slm (1|M0)          r3       r212    null:0  0x0            0x02108500           {A@1,$3} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     add (1|M0)               r212.0<1>:ud  r6.3<0;1,0>:d     1024:w               {$3.src}
        sync.nop                             null                             {Compacted,$3.dst}
(W)     mov (1|M0)               r3.1<1>:f     r4.0<0;1,0>:f                    {Compacted,$2.dst}
(W)     send.ugm (1|M0)          null     r212    r3:1    a0.0        0x22009504           {ExBSO,A@1,$4} // wr:1+1, rd:0; store.ugm.d32x2t.a32.bss[a0.0]
L16848:
        join (8|M0)                          L17160                                
L16864:
(W)     add (1|M0)               r6.3<1>:d     r6.5<0;1,0>:d     7:w              
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                    {A@1}
        cmp (8|M0)    (eq)f1.0   null<1>:w     r1.0<1;1,0>:w     7:w              
(W)     mul (1|M0)               acc0.0<1>:d   r6.3<0;1,0>:d     r6.4<0;1,0>:uw   {I@3}
(W)     mach (1|M0)              r6.0<1>:d     r6.3<0;1,0>:d     r6.2<0;1,0>:d   
(W)     add3 (1|M0)              r6.0<1>:d     r6.0<0;0>:d       r212.2<0;0>:d     r213.0<0>:d      {I@1}
(W)     mul (1|M0)               r6.1<1>:d     r6.0<0;1,0>:d     1032:w               {Compacted,I@1}
        add (8|M0)               r2.0<1>:d     r6.1<0;1,0>:d     r2.0<1;1,0>:d    {Compacted,I@1}
        send.ugm (8|M0)          null     r2      r20:2   a0.0        0x22001504           {ExBSO,A@1,$5} // wr:1+2, rd:0; store.ugm.d32x2.a32.bss[a0.0]
(~f1.0) goto (8|M0)                          L17160                  L17160                
L17008:
(W)     mov (1|M0)               r6.0<1>:ud    0x283C:uw                             
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                    {A@1}
        sync.allrd                           ($1,$4)                
(W)     send.slm (1|M0)          r3       r6      null:0  0x0            0x02108500           {A@2,$6} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r6.0<1>:ud    0x281C:uw                              {$6.src}
        sync.nop                             null                             {Compacted,$5.src}
(W)     send.slm (1|M0)          r2       r6      null:0  0x0            0x02108500           {A@1,$7} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     add (1|M0)               r6.0<1>:ud    r6.1<0;1,0>:d     1024:w               {$7.src}
        sync.nop                             null                             {Compacted,$7.dst}
(W)     mov (1|M0)               r2.1<1>:f     r3.0<0;1,0>:f                    {Compacted,$6.dst}
(W)     send.ugm (1|M0)          null     r6      r2:1    a0.0        0x22009504           {ExBSO,A@1,$8} // wr:1+1, rd:0; store.ugm.d32x2t.a32.bss[a0.0]
L17160:
        join (8|M0)                          L17176                                
L17176:
(W)     mov (8|M0)               r240.0<1>:f   r9.0<1;1,0>:f                    {Compacted}
(W)     send.gtwy (1|M0)         null     r240    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L17200:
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
