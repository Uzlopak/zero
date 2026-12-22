// grf256: ocloc disasm of shaders/qwen4/moe/moe_iq4xs_a16.cl compiled with -cl-intel-256-GRF-per-thread. Not hand-edited.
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
(W)     mov (8|M0)               r62.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     mov (1|M0)               r71.0<1>:d    r62.7<0;1,0>:d                   {A@1}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     mov (1|M0)               a0.0<1>:ud    r6.3<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r72.0<1>:d    r62.1<0;1,0>:d    5:w               {Compacted}
(W)     shl (1|M0)               r71.1<1>:d    r71.0<0;1,0>:d    2:w               {Compacted,I@3}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     mov (1|M0)               r2.0<1>:ud    r71.1<0;1,0>:d                   {I@1}
(W)     send.ugm (1|M0)          r3       r2      null:0  a0.0        0x22108500           {ExBSO,A@1,$1} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     mov (1|M0)               r71.2<1>:d    r3.0<0;1,0>:d                    {$1.dst}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r72.0<0;1,0>:ud   r71.2<0;1,0>:ud  {I@1}
(~f0.0) goto (8|M0)                          L17712                  L17712                
L432:
        cmp (8|M0)    (lt)f1.1   null<1>:uw    r1.0<1;1,0>:uw    0x100:uw             
(~f1.1) goto (8|M0)                          L1312                  L1312                
L464:
        and (8|M0)               r2.0<1>:w     r1.0<1;1,0>:w     15:w              
(W)     mov (1|M0)               r2.4<1>:f     5.310016e-16:f                              
        shr (8|M0)               r7.0<1>:uw    r1.0<1;1,0>:uw    1:w              
(W)     mov (1|M0)               r5.0<1>:hf    0x18:hf                             
        cmp (8|M0)    (lt)f1.1   null<1>:uw    r1.0<1;1,0>:uw    0xC0:uw             
        cmp (8|M0)    (lt)f0.0   null<1>:uw    r2.0<1;1,0>:uw    0xC:uw              {I@3}
        cmp (8|M0)    (lt)f1.0   null<1>:uw    r2.0<1;1,0>:uw    0x8:uw             
        cmp (8|M0)    (lt)f0.1   null<1>:uw    r2.0<1;1,0>:uw    0x4:uw             
        shl (8|M0)               r3.0<1>:w     r1.0<1;1,0>:w     3:w              
        bfn.0x78 (8|M0)          r10.0<1>:uw   r7.0<1;0>:uw      r5.0<0;0>:w       24:w               {A@1} // (~s0|~s1)^~s2
(W)     mov (1|M0)               r71.3<1>:d    0xFF00:uw                             
        shl (8|M0)               r75.0<1>:w    r1.0<1;1,0>:w     2:w              
(f1.1)  sel (8|M0)               r9.0<1>:d     r2.4<0;1,0>:d     1901675829:d              
(f0.0)  sel (8|M0)               r4.0<1>:d     r2.4<0;1,0>:d     1901675829:d              
(f1.0)  mov (8|M0)               r4.0<1>:f     0xF6EADDCF:f                               {I@1}
(f0.1)  mov (8|M0)               r4.0<1>:f     0xBFAD9881:f                              
        cmp (8|M0)    (lt)f1.0   null<1>:uw    r1.0<1;1,0>:uw    0x80:uw              {F@2}
        cmp (8|M0)    (lt)f0.1   null<1>:uw    r1.0<1;1,0>:uw    0x40:uw              {F@1}
        bfn.0x78 (8|M0)          r8.0<1>:uw    r3.0<1;0>:uw      r5.0<0;0>:w       24:w               // (~s0|~s1)^~s2
        mov (8|M0)               r73.0<1>:d    r10.0<1;1,0>:uw                 
        mov (8|M0)               r2.0<1>:ud    r75.0<1;1,0>:uw                 
        shl (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     r8.0<1;1,0>:uw   {I@3}
(f1.0)  mov (8|M0)               r9.0<1>:f     0xF6EADDCF:f                              
(f0.1)  mov (8|M0)               r9.0<1>:f     0xBFAD9881:f                              
        shr (8|M0)               r74.0<1>:ud   r4.0<1;1,0>:ud    24:w               {I@1}
        shl (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     r73.0<1;1,0>:d   {Compacted,F@1}
        shr (8|M0)               acc0.0<1>:ud  r9.0<1;1,0>:ud    16:w               {I@1}
        bfn.0xF8 (8|M0)          r3.0<1>:ud    acc0.0<1;0>:ud    r71.3<0;0>:ud     r74.0<1>:ud      // s0&s1|s2
        send.slm (8|M0)          null     r2      r3:1    0x0            0x02000504           {A@1,$3} // wr:1+1, rd:0; store.slm.d32.a32
(~f1.1) goto (8|M0)                          L1312                  L1312                
L936:
(W)     mov (1|M0)               r2.0<1>:f     5.310016e-16:f                               {$3.src}
        mov (8|M0)               r76.0<1>:d    r75.0<1;1,0>:uw                 
(f1.0)  sel (8|M0)               r4.0<1>:d     r2.0<0;1,0>:d     1901675829:d               {F@1}
(f0.1)  mov (8|M0)               r4.0<1>:f     0xF6EADDCF:f                               {I@1}
        add (8|M0)               r7.0<1>:d     r76.0<1;1,0>:d    256:w               {Compacted}
        shl (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     r73.0<1;1,0>:d   {Compacted,F@1}
        shr (8|M0)               acc0.0<1>:ud  r4.0<1;1,0>:ud    16:w               {I@1}
        bfn.0xF8 (8|M0)          r3.0<1>:ud    acc0.0<1;0>:ud    r71.3<0;0>:ud     r74.0<1>:ud      // s0&s1|s2
        send.slm (8|M0)          null     r7      r3:1    0x0            0x02000504           {A@1,$4} // wr:1+1, rd:0; store.slm.d32.a32
(~f1.0) goto (8|M0)                          L1312                  L1312                
L1080:
(W)     mov (1|M0)               r2.0<1>:f     5.310016e-16:f                              
(W)     mov (1|M0)               r4.0<1>:d     32512:w                              
        or (8|M0)                r8.0<1>:d     r76.0<1;1,0>:d    512:w               {Compacted}
(f0.1)  sel (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     1901675829:d               {F@1}
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   r73.0<1;1,0>:d   {$4.src}
        shr (8|M0)               acc0.0<1>:ud  r3.0<1;1,0>:ud    16:w               {I@1}
        bfn.0xF8 (8|M0)          r7.0<1>:ud    acc0.0<1;0>:ud    r4.0<0;0>:ud      r74.0<1>:ud      // s0&s1|s2
        send.slm (8|M0)          null     r8      r7:1    0x0            0x02000504           {A@1,$5} // wr:1+1, rd:0; store.slm.d32.a32
(~f0.1) goto (8|M0)                          L1312                  L1312                
L1216:
(W)     mov (1|M0)               r2.0<1>:f     0x71594535:f                              
(W)     mov (1|M0)               r4.0<1>:d     32000:w                              
        or (8|M0)                r8.0<1>:d     r76.0<1;1,0>:d    768:w               {Compacted,$5.src}
        shl (8|M0)               r3.0<1>:d     r2.0<0;1,0>:d     r73.0<1;1,0>:d   {Compacted,F@1}
        shr (8|M0)               acc0.0<1>:ud  r3.0<1;1,0>:ud    16:w               {I@1}
        bfn.0xF8 (8|M0)          r7.0<1>:ud    acc0.0<1;0>:ud    r4.0<0;0>:ud      r74.0<1>:ud      // s0&s1|s2
        send.slm (8|M0)          null     r8      r7:1    0x0            0x02000504           {A@1,$6} // wr:1+1, rd:0; store.slm.d32.a32
L1312:
        join (8|M0)                          L17712                                
L1328:
        sync.nop                             null                             {Compacted,$3.src}
(W)     send.slm (1|M0)          r2       r62     null:0  0x0            0x0210001F           {$7} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$4.src}
(W)     mov (2|M0)               r3.10<1>:ub   r62.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$7.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$8} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r4.0<1>:ud    r71.1<0;1,0>:d                  
(W)     shr (1|M0)               r72.2<1>:ud   r5.4<0;1,0>:ud    5:w              
(W)     add3 (1|M0)              r71.7<1>:d    r71.2<0;0>:d      -r72.0<0;0>:d     7:w              
(W)     mov (8|M0)               r77.0<1>:w    0x76543210:v                              
(W)     shl (1|M0)               r71.5<1>:d    r62.6<0;1,0>:d    6:w              
(W)     shl (1|M0)               r71.6<1>:d    r62.8<0;1,0>:ub   3:w              
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r72.2<0;1,0>:d    0:w               {I@5}
(W)     send.ugm (1|M0)          r5       r4      null:0  a0.0        0x22108500           {ExBSO,$9} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     shr (1|M0)               r72.1<1>:ud   r71.7<0;1,0>:ud   3:w               {I@5}
(W)     mov (1|M0)               r71.4<1>:d    r5.0<0;1,0>:d                    {$9.dst}
(~f0.0) goto (8|M0)                          L2400                  L2400                
L1616:
        mov (8|M0)               r92.0<1>:ud   0x0:ud                             
        mov (8|M0)               r93.0<1>:ud   0x0:ud                             
        mov (8|M0)               r94.0<1>:ud   0x0:ud                             
        mov (8|M0)               r95.0<1>:ud   0x0:ud                             
        mov (8|M0)               r96.0<1>:ud   0x0:ud                             
        mov (8|M0)               r97.0<1>:ud   0x0:ud                             
        mov (8|M0)               r98.0<1>:ud   0x0:ud                             
        mov (8|M0)               r99.0<1>:ud   0x0:ud                             
        mov (8|M0)               r108.0<1>:ud  0x0:ud                             
        mov (8|M0)               r109.0<1>:ud  0x0:ud                             
        mov (8|M0)               r110.0<1>:ud  0x0:ud                             
        mov (8|M0)               r111.0<1>:ud  0x0:ud                             
        mov (8|M0)               r112.0<1>:ud  0x0:ud                             
        mov (8|M0)               r113.0<1>:ud  0x0:ud                             
        mov (8|M0)               r114.0<1>:ud  0x0:ud                             
        mov (8|M0)               r115.0<1>:ud  0x0:ud                             
        mov (8|M0)               r124.0<1>:ud  0x0:ud                             
        mov (8|M0)               r125.0<1>:ud  0x0:ud                             
        mov (8|M0)               r126.0<1>:ud  0x0:ud                             
        mov (8|M0)               r127.0<1>:ud  0x0:ud                             
        mov (8|M0)               r128.0<1>:ud  0x0:ud                             
        mov (8|M0)               r129.0<1>:ud  0x0:ud                             
        mov (8|M0)               r130.0<1>:ud  0x0:ud                             
        mov (8|M0)               r131.0<1>:ud  0x0:ud                             
        mov (8|M0)               r152.0<1>:ud  0x0:ud                             
        mov (8|M0)               r153.0<1>:ud  0x0:ud                             
        mov (8|M0)               r154.0<1>:ud  0x0:ud                             
        mov (8|M0)               r155.0<1>:ud  0x0:ud                             
        mov (8|M0)               r156.0<1>:ud  0x0:ud                             
        mov (8|M0)               r157.0<1>:ud  0x0:ud                             
        mov (8|M0)               r158.0<1>:ud  0x0:ud                             
        mov (8|M0)               r159.0<1>:ud  0x0:ud                             
        mov (8|M0)               r116.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r117.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r118.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r119.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r120.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r121.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r122.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r123.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r188.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r189.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r190.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r191.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r192.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r193.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r194.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r195.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r140.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r141.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r142.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r143.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r144.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r145.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r146.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r147.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r220.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r221.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r222.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r223.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r224.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r225.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r226.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r227.0<1>:f   0.0:f                               {Compacted}
        goto (8|M0)                          L2400                  L9560                
L2400:
        join (8|M0)                          L9560                                
L2416:
(W)     add (1|M0)               r2.0<1>:d     r71.4<0;1,0>:d    r72.0<0;1,0>:d   {Compacted}
        sync.nop                             null                             {Compacted,$6.src}
(W)     shr (1|M0)               r7.0<1>:ud    r5.4<0;1,0>:ud    8:w               {$5.src}
(W)     mov (1|M0)               r9.1<1>:d     192:w                              
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r72.1<0;1,0>:d    0:w              
(W)     mul (1|M0)               r72.3<1>:d    r72.2<0;1,0>:d    1088:w              
        sync.nop                             null                             {Compacted,$8.src}
(W)     shr (1|M0)               r3.0<1>:ud    r2.0<0;1,0>:ud    3:w               {I@5}
(W)     mul (1|M0)               r72.4<1>:d    r72.2<0;1,0>:d    1632:w              
(W)     shl (1|M0)               r78.0<1>:d    r5.4<0;1,0>:d     4:w               {Compacted}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r71.7<0;1,0>:ud   0xF:uw             
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r71.7<0;1,0>:ud   0x17:uw             
(W)     mul (1|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r72.4<0;1,0>:uw  {Compacted,I@5}
(W)     mov (1|M0)               r78.10<1>:uw  f0.0<0;1,0>:uw                   {Compacted}
(W)     mov (1|M0)               r78.4<1>:d    15728880:d                              
(W)     mach (1|M0)              r4.0<1>:d     r3.0<0;1,0>:d     r72.2<0;1,0>:d   {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r71.0<0;1,0>:d    r5.10<0;1,0>:uw  {Compacted}
(W)     mov (1|M0)               r72.6<1>:d    15:w                              
        mov (8|M0)               r220.0<1>:ud  0x0:ud                              {F@7}
(W)     mach (1|M0)              r5.0<1>:d     r71.0<0;1,0>:d    r5.5<0;1,0>:d    {Compacted}
(W)     mul (1|M0)               r75.5<1>:d    r4.0<0;1,0>:d     544:w               {Compacted,I@5}
(W)     add (1|M0)               r3.0<1>:d     r4.0<0;1,0>:d     r72.2<0;1,0>:d   {Compacted}
        mov (8|M0)               r221.0<1>:ud  0x0:ud                              {F@7}
        mov (8|M0)               r222.0<1>:ud  0x0:ud                              {F@6}
(W)     add3 (1|M0)              r4.1<1>:d     r5.0<0;0>:d       r71.5<0;0>:d      r71.6<0>:d       {I@5}
        mov (8|M0)               r223.0<1>:ud  0x0:ud                              {F@5}
        mov (8|M0)               r224.0<1>:ud  0x0:ud                              {F@4}
        mov (8|M0)               r225.0<1>:ud  0x0:ud                              {F@3}
        mov (8|M0)               r226.0<1>:ud  0x0:ud                              {F@2}
(W)     shr (1|M0)               r6.7<1>:ud    r4.1<0;1,0>:ud    5:w               {I@5}
(W)     shr (1|M0)               r4.2<1>:ud    r4.1<0;1,0>:ud    3:w              
        mov (8|M0)               r227.0<1>:ud  0x0:ud                              {F@1}
        mov (8|M0)               r140.0<1>:ud  0x0:ud                             
        mov (8|M0)               r141.0<1>:ud  0x0:ud                             
(W)     mul (1|M0)               acc0.0<1>:d   r6.7<0;1,0>:d     r7.0<0;1,0>:uw   {Compacted,I@5}
(W)     shl (1|M0)               r2.0<1>:d     r4.2<0;1,0>:d     6:w               {Compacted,I@5}
(W)     and (1|M0)               r12.0<1>:d    r4.2<0;1,0>:d     3:w               {Compacted}
(W)     mach (1|M0)              r8.0<1>:d     r6.7<0;1,0>:d     r7.0<0;1,0>:d    {Compacted}
        mov (8|M0)               r142.0<1>:ud  0x0:ud                             
        mov (8|M0)               r143.0<1>:ud  0x0:ud                             
        mov (8|M0)               r144.0<1>:ud  0x0:ud                             
        mov (8|M0)               r145.0<1>:f   0.0:f                               {Compacted}
(W)     mul (1|M0)               r9.0<1>:d     r8.0<0;1,0>:d     4352:w               {I@4}
        mov (8|M0)               r146.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r147.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r188.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r189.0<1>:f   0.0:f                               {Compacted}
(W)     bfn.0xEA (1|M0)          r75.4<1>:ud   r9.0<0;0>:ud      r2.0<0;0>:ud      r9.1<0>:ud       {I@1} // s0|s1&s2
(W)     mov (1|M0)               r2.0<1>:d     256:w                              
        mov (8|M0)               r190.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r191.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r192.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r193.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r194.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r195.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r116.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r117.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r118.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r119.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r120.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r121.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r122.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r123.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r92.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r93.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r94.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r95.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r96.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r97.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r98.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r99.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r108.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r109.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r110.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r111.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r112.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r113.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r114.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r115.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r124.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r125.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r126.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r127.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r128.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r129.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r130.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r131.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r152.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r153.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r154.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r155.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r156.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r157.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r158.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r159.0<1>:f   0.0:f                               {Compacted}
(W)     mov (1|M0)               r72.7<1>:d    0:w                              
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r71.7<0;1,0>:ud   0x1F:uw             
(W)     add (1|M0)               r78.2<1>:d    r75.5<0;1,0>:d    r72.3<0;1,0>:d  
(W)     add (1|M0)               r78.3<1>:d    r75.5<0;1,0>:d    r72.4<0;1,0>:d  
(W)     mul (1|M0)               r78.1<1>:d    r3.0<0;1,0>:d     544:w               {Compacted}
(W)     add (1|M0)               r75.6<1>:d    r5.7<0;1,0>:d     r75.4<0;1,0>:d   {I@7}
(W)     add (1|M0)               r75.7<1>:d    r6.0<0;1,0>:d     r75.4<0;1,0>:d  
(W)     mad (1|M0)               r72.5<1>:d    r2.0<0;0>:w       r12.0<0;0>:d      192:w               {I@7}
L3528:
(W)     shr (1|M0)               r2.0<1>:ud    r72.7<0;1,0>:ud   3:w               {I@7}
(W)     and (1|M0)               r77.4<1>:d    r72.7<0;1,0>:d    7:w              
(W)     shl (1|M0)               r4.1<1>:d     r72.7<0;1,0>:d    7:w              
(W)     mov (1|M0)               a0.0<1>:ud    r6.2<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               f1.1<1>:uw    r78.10<0;1,0>:uw                
(W)     mul (1|M0)               r4.0<1>:d     r2.0<0;1,0>:d     4352:w               {I@5}
        sync.nop                             null                             {Compacted,$1.src}
(W)     shl (1|M0)               r3.0<1>:d     r77.4<0;1,0>:d    9:w               {Compacted,I@5}
(W)     and (1|M0)               r5.0<1>:d     r4.1<0;1,0>:d     128:w               {Compacted,I@5}
(W)     add3 (1|M0)              r5.1<1>:d     r5.7<0;0>:d       r75.4<0;0>:d      r4.0<0>:d        {I@3}
(W)     and (1|M0)               r6.7<1>:d     r3.0<0;1,0>:d     3072:w               {I@3}
(W)     add3 (1|M0)              r8.0<1>:d     r75.6<0;0>:d      r4.0<0;0>:d       16:w              
(W)     add3 (1|M0)              r4.1<1>:d     r6.0<0;0>:d       r75.4<0;0>:d      r4.0<0>:d       
(W)     add3 (1|M0)              r9.0<1>:d     r75.6<0;0>:d      r4.0<0;0>:d       32:w               {$12.src}
(W)     add (1|M0)               r2.0<1>:d     r5.1<0;1,0>:d     r72.5<0;1,0>:d   {I@5}
(W)     mov (1|M0)               r7.0<1>:ud    r5.1<0;1,0>:ud                   {$10.src}
(W)     send.ugm (1|M0)          r80      r8      null:0  a0.0        0x2210B500           {ExBSO,A@5,$14} // wr:1+0, rd:1; load.ugm.d32x4t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$14.src}
(W)     add (1|M0)               r8.0<1>:d     r4.1<0;1,0>:d     r72.5<0;1,0>:d   {I@4}
(W)     send.ugm (1|M0)          r81      r9      null:0  a0.0        0x2210C500           {ExBSO,A@4,$15} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     add3 (1|M0)              r3.0<1>:d     r2.0<0;0>:d       r6.7<0;0>:d       r5.0<0>:d        {I@3}
(W)     send.ugm (1|M0)          r79      r7      null:0  a0.0        0x2210B500           {ExBSO,A@3,$0} // wr:1+0, rd:1; load.ugm.d32x4t.a32.bss[a0.0]
(W)     add3 (1|M0)              r11.0<1>:d    r75.7<0;0>:d      r4.0<0;0>:d       16:w               {$11.src}
(W)     mov (1|M0)               r10.0<1>:ud   r4.1<0;1,0>:ud                   {$13.src}
(W)     add3 (1|M0)              r7.0<1>:d     r75.7<0;0>:d      r4.0<0;0>:d       32:w               {$0.src}
(W)     send.ugm (1|M0)          r160     r3      null:0  a0.0        0x2240E500           {ExBSO,A@4,$1} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                    {A@1}
(W)     add3 (1|M0)              r9.0<1>:d     r8.0<0;0>:d       r6.7<0;0>:d       r5.0<0>:d        {$15.src}
(W)     send.ugm (1|M0)          r82      r10     null:0  a0.0        0x2210B500           {ExBSO,A@4,$13} // wr:1+0, rd:1; load.ugm.d32x4t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r83      r11     null:0  a0.0        0x2210B500           {ExBSO,$11} // wr:1+0, rd:1; load.ugm.d32x4t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r100     r7      null:0  a0.0        0x2210C500           {ExBSO,A@3,$10} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r148     r9      null:0  a0.0        0x2240E500           {ExBSO,A@1,$12} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(f1.1)  goto (8|M0)                          L9496                  L9496                
L4024:
(W)     shl (1|M0)               r2.1<1>:d     r77.4<0;1,0>:d    1:w              
        mov (8|M0)               r4.0<1>:d     r80.0<1;1,0>:uw                  {$14.dst}
(W)     shl (1|M0)               r2.0<1>:d     r77.4<0;1,0>:d    2:w               {Compacted}
        shr (8|M0)               acc0.0<1>:ud  r160.0<1;1,0>:ud  4:w               {$1.dst}
        mov (8|M0)               acc2.0<1>:f   r79.0<1;1,0>:hf                  {$0.dst}
(W)     shl (1|M0)               r77.5<1>:d    r72.7<0;1,0>:d    9:w              
        shr (8|M0)               r4.0<1>:ud    r4.0<1;1,0>:ud    r2.1<0;1,0>:d    {I@4}
        sync.nop                             null                             {Compacted,$15.dst}
        shr (8|M0)               acc4.0<1>:ud  r81.0<1;1,0>:ud   r2.0<0;1,0>:d    {I@4}
        bfn.0x60 (8|M0)          r12.0<1>:ud   r160.0<1;0>:ud    acc0.0<1;0>:ud    r78.4<0>:ud      // (s0^s1)&s2
(W)     mov (1|M0)               a0.0<1>:ud    r6.1<0;1,0>:d                    {A@1}
(W)     add3 (1|M0)              r5.0<1>:d     r75.5<0;0>:d      r77.5<0;0>:d      256:w               {I@5}
        shl (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     4:w               {Compacted,I@5}
(W)     shl (1|M0)               r77.6<1>:d    r72.7<0;1,0>:d    5:w              
        sync.nop                             null                             {Compacted,$13.src}
        shl (8|M0)               r10.0<1>:d    r12.0<1;1,0>:d    4:w               {Compacted,I@5}
        and (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     48:w               {Compacted,I@3}
(W)     send.ugm (1|M0)          r26      r5      null:0  a0.0        0x2240E500           {ExBSO,$2} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        bfn.0x96 (8|M0)          r12.0<1>:ud   r160.0<1;0>:ud    r10.0<1;0>:ud     r12.0<1>:ud      {I@2} // s0^s1^s2
        bfn.0xF8 (8|M0)          r4.0<1>:ud    acc4.0<1;0>:ud    r72.6<0;0>:ud     r4.0<1>:ud       {I@2} // s0&s1|s2
        shl (8|M0)               r14.0<1>:d    r12.1<4;1,0>:ub   2:w               {I@2}
        shl (8|M0)               r11.0<1>:d    r12.0<4;1,0>:ub   2:w               {$11.src}
        shl (8|M0)               r16.0<1>:d    r12.3<4;1,0>:ub   2:w              
        add (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     -32:w               {Compacted,I@4}
        shl (8|M0)               r15.0<1>:d    r12.2<4;1,0>:ub   2:w              
        send.slm (8|M0)          r3       r14     null:0  0x0            0x02100500           {A@5,$3} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r13      r11     null:0  0x0            0x02100500           {A@4,$4} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$10.src}
        mov (8|M0)               r7.0<1>:f     r4.0<1;1,0>:d                    {Compacted,I@2}
        send.slm (8|M0)          r4       r15     null:0  0x0            0x02100500           {A@1,$7} // wr:1+0, rd:1; load.slm.d32.a32
        mul (8|M0)               r101.0<1>:f   acc2.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
        shr (8|M0)               acc0.0<1>:ud  r161.0<1;1,0>:ud  4:w              
        sync.nop                             null                             {Compacted,F@1}
        send.slm (8|M0)          r7       r16     null:0  0x0            0x02100500           {$9} // wr:1+0, rd:1; load.slm.d32.a32
        bfn.0x60 (8|M0)          r9.0<1>:ud    r161.0<1;0>:ud    acc0.0<1;0>:ud    r78.4<0>:ud      {$12.src} // (s0^s1)&s2
        shl (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     16:w               {Compacted,$3.dst}
        shr (8|M0)               acc0.0<1>:ud  r162.0<1;1,0>:ud  4:w              
        shl (8|M0)               r18.0<1>:d    r9.0<1;1,0>:d     4:w               {Compacted,I@3}
        sync.nop                             null                             {Compacted,$4.dst}
        or (8|M0)                r63.0<1>:d    r13.0<1;1,0>:d    r3.0<1;1,0>:d    {Compacted,I@3}
        bfn.0x60 (8|M0)          r16.0<1>:ud   r162.0<1;0>:ud    acc0.0<1;0>:ud    r78.4<0>:ud      {$9.src} // (s0^s1)&s2
        bfn.0x96 (8|M0)          r9.0<1>:ud    r161.0<1;0>:ud    r18.0<1;0>:ud     r9.0<1>:ud       {I@3} // s0^s1^s2
        shl (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     16:w               {Compacted,$9.dst}
        shl (8|M0)               r13.0<1>:d    r9.3<4;1,0>:ub    2:w               {I@2}
        sync.nop                             null                             {Compacted,$7.dst}
        or (8|M0)                r64.0<1>:d    r4.0<1;1,0>:d     r7.0<1;1,0>:d    {Compacted,I@2}
        shl (8|M0)               r12.0<1>:d    r9.1<4;1,0>:ub    2:w              
        shl (8|M0)               r15.0<1>:d    r9.2<4;1,0>:ub    2:w              
        shl (8|M0)               r10.0<1>:d    r9.0<4;1,0>:ub    2:w              
        send.slm (8|M0)          r4       r13     null:0  0x0            0x02100500           {A@4,$3} // wr:1+0, rd:1; load.slm.d32.a32
        shl (8|M0)               r7.0<1>:d     r16.0<1;1,0>:d    4:w               {Compacted}
        send.slm (8|M0)          r14      r12     null:0  0x0            0x02100500           {A@4,$4} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r3       r15     null:0  0x0            0x02100500           {A@3,$7} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r11      r10     null:0  0x0            0x02100500           {A@2,$9} // wr:1+0, rd:1; load.slm.d32.a32
        bfn.0x96 (8|M0)          r16.0<1>:ud   r162.0<1;0>:ud    r7.0<1;0>:ud      r16.0<1>:ud      {I@1} // s0^s1^s2
        shl (8|M0)               r9.0<1>:d     r16.1<4;1,0>:ub   2:w               {I@1}
        shl (8|M0)               r10.0<1>:d    r16.0<4;1,0>:ub   2:w               {$9.src}
        shl (8|M0)               r13.0<1>:d    r16.2<4;1,0>:ub   2:w               {$3.src}
        shl (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     16:w               {Compacted,$3.dst}
        shl (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    16:w               {Compacted,$4.dst}
        send.slm (8|M0)          r15      r9      null:0  0x0            0x02100500           {A@5,$3} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r12      r10     null:0  0x0            0x02100500           {A@4,$4} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$7.dst}
        or (8|M0)                r66.0<1>:d    r3.0<1;1,0>:d     r4.0<1;1,0>:d    {Compacted,I@2}
        shr (8|M0)               acc0.0<1>:ud  r163.0<1;1,0>:ud  4:w              
        sync.nop                             null                             {Compacted,$9.dst}
        or (8|M0)                r65.0<1>:d    r11.0<1;1,0>:d    r14.0<1;1,0>:d   {Compacted,I@3}
        shl (8|M0)               r14.0<1>:d    r16.3<4;1,0>:ub   2:w              
        send.slm (8|M0)          r11      r13     null:0  0x0            0x02100500           {A@2,$7} // wr:1+0, rd:1; load.slm.d32.a32
        bfn.0x60 (8|M0)          r8.0<1>:ud    r163.0<1;0>:ud    acc0.0<1;0>:ud    r78.4<0>:ud      // (s0^s1)&s2
        mov (8|M0)               r4.0<1>:d     r83.0<1;1,0>:uw                  {$11.dst}
        send.slm (8|M0)          r3       r14     null:0  0x0            0x02100500           {A@3,$9} // wr:1+0, rd:1; load.slm.d32.a32
        shl (8|M0)               r18.0<1>:d    r8.0<1;1,0>:d     4:w               {Compacted,I@2}
        shl (8|M0)               r15.0<1>:d    r15.0<1;1,0>:d    16:w               {Compacted,$3.dst}
        shr (8|M0)               r4.0<1>:ud    r4.0<1;1,0>:ud    r2.1<0;1,0>:d    {I@3}
        bfn.0x96 (8|M0)          r8.0<1>:ud    r163.0<1;0>:ud    r18.0<1;0>:ud     r8.0<1>:ud       {I@3} // s0^s1^s2
        sync.nop                             null                             {Compacted,$4.dst}
        or (8|M0)                r67.0<1>:d    r12.0<1;1,0>:d    r15.0<1;1,0>:d   {Compacted,I@3}
        shl (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     4:w               {Compacted,I@3}
        shl (8|M0)               r10.0<1>:d    r8.1<4;1,0>:ub    2:w               {I@3}
        shl (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     16:w               {Compacted,$9.dst}
        shl (8|M0)               r7.0<1>:d     r8.0<4;1,0>:ub    2:w              
        shl (8|M0)               r15.0<1>:d    r8.3<4;1,0>:ub    2:w              
        shl (8|M0)               r14.0<1>:d    r8.2<4;1,0>:ub    2:w              
        send.slm (8|M0)          r13      r10     null:0  0x0            0x02100500           {A@5,$3} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$7.dst}
        or (8|M0)                r68.0<1>:d    r11.0<1;1,0>:d    r3.0<1;1,0>:d    {Compacted,I@4}
        send.slm (8|M0)          r9       r7      null:0  0x0            0x02100500           {A@4,$4} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r3       r15     null:0  0x0            0x02100500           {A@1,$7} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r12      r14     null:0  0x0            0x02100500           {$9} // wr:1+0, rd:1; load.slm.d32.a32
        and (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     48:w               {Compacted}
        shr (8|M0)               acc0.0<1>:ud  r100.0<1;1,0>:ud  r2.0<0;1,0>:d    {$10.dst}
        mov (8|M0)               acc2.0<1>:f   r82.0<1;1,0>:hf                  {$13.dst}
        bfn.0xF8 (8|M0)          r4.0<1>:ud    acc0.0<1;0>:ud    r72.6<0;0>:ud     r4.0<1>:ud       {I@2} // s0&s1|s2
        shl (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    16:w               {Compacted,$3.dst}
        add (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     -32:w               {Compacted,I@2}
        shl (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     16:w               {Compacted,$7.dst}
        sync.nop                             null                             {Compacted,$4.dst}
        or (8|M0)                r69.0<1>:d    r9.0<1;1,0>:d     r13.0<1;1,0>:d   {Compacted,I@3}
        shr (8|M0)               acc0.0<1>:ud  r148.0<1;1,0>:ud  4:w               {$12.dst}
        mov (8|M0)               r7.0<1>:f     r4.0<1;1,0>:d                    {Compacted,I@4}
        sync.nop                             null                             {Compacted,$9.dst}
        or (8|M0)                r70.0<1>:d    r12.0<1;1,0>:d    r3.0<1;1,0>:d    {Compacted,I@3}
        bfn.0x60 (8|M0)          r12.0<1>:ud   r148.0<1;0>:ud    acc0.0<1;0>:ud    r78.4<0>:ud      // (s0^s1)&s2
        mul (8|M0)               r102.0<1>:f   acc2.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,F@1}
        shr (8|M0)               acc0.0<1>:ud  r149.0<1;1,0>:ud  4:w              
        shl (8|M0)               r3.0<1>:d     r12.0<1;1,0>:d    4:w               {Compacted,I@2}
        bfn.0x60 (8|M0)          r9.0<1>:ud    r149.0<1;0>:ud    acc0.0<1;0>:ud    r78.4<0>:ud      // (s0^s1)&s2
        shr (8|M0)               acc0.0<1>:ud  r150.0<1;1,0>:ud  4:w              
        bfn.0x96 (8|M0)          r12.0<1>:ud   r148.0<1;0>:ud    r3.0<1;0>:ud      r12.0<1>:ud      {I@3} // s0^s1^s2
        bfn.0x60 (8|M0)          r16.0<1>:ud   r150.0<1;0>:ud    acc0.0<1;0>:ud    r78.4<0>:ud      // (s0^s1)&s2
        shr (8|M0)               acc0.0<1>:ud  r151.0<1;1,0>:ud  4:w              
        shl (8|M0)               r13.0<1>:d    r12.1<4;1,0>:ub   2:w               {I@3}
        shl (8|M0)               r2.0<1>:d     r12.0<4;1,0>:ub   2:w              
        shl (8|M0)               r15.0<1>:d    r12.3<4;1,0>:ub   2:w              
        shl (8|M0)               r14.0<1>:d    r12.2<4;1,0>:ub   2:w              
        bfn.0x60 (8|M0)          r17.0<1>:ud   r151.0<1;0>:ud    acc0.0<1;0>:ud    r78.4<0>:ud      // (s0^s1)&s2
        send.slm (8|M0)          r11      r13     null:0  0x0            0x02100500           {A@5,$3} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r10      r2      null:0  0x0            0x02100500           {A@4,$4} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r7       r15     null:0  0x0            0x02100500           {A@1,$7} // wr:1+0, rd:1; load.slm.d32.a32
        shl (8|M0)               r2.0<1>:d     r9.0<1;1,0>:d     4:w               {Compacted,$4.src}
        send.slm (8|M0)          r4       r14     null:0  0x0            0x02100500           {A@3,$9} // wr:1+0, rd:1; load.slm.d32.a32
(W)     add (1|M0)               r8.0<1>:ud    r5.0<0;1,0>:ud    0x80:uw             
        bfn.0x96 (8|M0)          r9.0<1>:ud    r149.0<1;0>:ud    r2.0<1;0>:ud      r9.0<1>:ud       {I@2} // s0^s1^s2
        shl (8|M0)               r2.0<1>:d     r16.0<1;1,0>:d    4:w               {Compacted}
(W)     send.ugm (1|M0)          r30      r8      null:0  a0.0        0x2240E500           {ExBSO,A@3,$5} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        shl (8|M0)               r12.0<1>:d    r9.1<4;1,0>:ub    2:w               {I@2}
        shl (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    16:w               {Compacted,$3.dst}
        shl (8|M0)               r3.0<1>:d     r9.0<4;1,0>:ub    2:w              
        shl (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     16:w               {Compacted,$7.dst}
        bfn.0x96 (8|M0)          r16.0<1>:ud   r150.0<1;0>:ud    r2.0<1;0>:ud      r16.0<1>:ud      {I@5} // s0^s1^s2
        send.slm (8|M0)          r14      r12     null:0  0x0            0x02100500           {A@5,$3} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$4.dst}
        or (8|M0)                r84.0<1>:d    r10.0<1;1,0>:d    r11.0<1;1,0>:d   {Compacted,I@4}
        shl (8|M0)               r11.0<1>:d    r9.3<4;1,0>:ub    2:w              
        shl (8|M0)               r2.0<1>:d     r17.0<1;1,0>:d    4:w               {Compacted}
        sync.nop                             null                             {Compacted,$9.dst}
        or (8|M0)                r85.0<1>:d    r4.0<1;1,0>:d     r7.0<1;1,0>:d    {Compacted,I@5}
        send.slm (8|M0)          r13      r3      null:0  0x0            0x02100500           {$7} // wr:1+0, rd:1; load.slm.d32.a32
        shl (8|M0)               r15.0<1>:d    r9.2<4;1,0>:ub    2:w              
        send.slm (8|M0)          r4       r11     null:0  0x0            0x02100500           {A@2,$9} // wr:1+0, rd:1; load.slm.d32.a32
        shl (8|M0)               r3.0<1>:d     r16.0<4;1,0>:ub   2:w               {$7.src}
        bfn.0x96 (8|M0)          r17.0<1>:ud   r151.0<1;0>:ud    r2.0<1;0>:ud      r17.0<1>:ud      // s0^s1^s2
        shl (8|M0)               r9.0<1>:d     r16.1<4;1,0>:ub   2:w              
        send.slm (8|M0)          r10      r15     null:0  0x0            0x02100500           {A@4,$4} // wr:1+0, rd:1; load.slm.d32.a32
(W)     add (1|M0)               r2.0<1>:d     r75.5<0;1,0>:d    r77.5<0;1,0>:d  
        send.slm (8|M0)          r7       r3      null:0  0x0            0x02100500           {A@4,$6} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$6.src}
        shl (8|M0)               r3.0<1>:d     r17.0<4;1,0>:ub   2:w               {I@3}
        shl (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    16:w               {Compacted,$3.dst}
        send.slm (8|M0)          r12      r9      null:0  0x0            0x02100500           {A@4,$3} // wr:1+0, rd:1; load.slm.d32.a32
(W)     send.ugm (1|M0)          r18      r2      null:0  a0.0        0x2240E500           {ExBSO,A@3,$8} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        shl (8|M0)               r11.0<1>:d    r16.2<4;1,0>:ub   2:w               {$9.src}
        send.slm (8|M0)          r9       r3      null:0  0x0            0x02100500           {A@3,$14} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$7.dst}
        or (8|M0)                r86.0<1>:d    r13.0<1;1,0>:d    r14.0<1;1,0>:d   {Compacted,I@2}
(W)     add (1|M0)               r3.0<1>:ud    r2.0<0;1,0>:ud    0x80:uw              {$14.src}
        shl (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     16:w               {Compacted,$9.dst}
        shl (8|M0)               r14.0<1>:d    r16.3<4;1,0>:ub   2:w              
        send.slm (8|M0)          r13      r11     null:0  0x0            0x02100500           {A@4,$7} // wr:1+0, rd:1; load.slm.d32.a32
(W)     send.ugm (1|M0)          r22      r3      null:0  a0.0        0x2240E500           {ExBSO,A@3,$9} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$4.dst}
        or (8|M0)                r87.0<1>:d    r10.0<1;1,0>:d    r4.0<1;1,0>:d    {Compacted,I@2}
        send.slm (8|M0)          r4       r14     null:0  0x0            0x02100500           {A@1,$4} // wr:1+0, rd:1; load.slm.d32.a32
        shl (8|M0)               r14.0<1>:d    r17.2<4;1,0>:ub   2:w               {$4.src}
        shl (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    16:w               {Compacted,$3.dst}
        shl (8|M0)               r10.0<1>:d    r17.1<4;1,0>:ub   2:w              
        sync.nop                             null                             {Compacted,$6.dst}
        or (8|M0)                r88.0<1>:d    r7.0<1;1,0>:d     r12.0<1;1,0>:d   {Compacted,I@2}
        shl (8|M0)               r12.0<1>:d    r17.3<4;1,0>:ub   2:w              
        send.slm (8|M0)          r7       r14     null:0  0x0            0x02100500           {A@2,$3} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r11      r10     null:0  0x0            0x02100500           {$15} // wr:1+0, rd:1; load.slm.d32.a32
        shl (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     16:w               {Compacted,$4.dst}
        sync.nop                             null                             {Compacted,$7.dst}
        or (8|M0)                r89.0<1>:d    r13.0<1;1,0>:d    r4.0<1;1,0>:d    {Compacted,I@1}
        send.slm (8|M0)          r4       r12     null:0  0x0            0x02100500           {A@1,$4} // wr:1+0, rd:1; load.slm.d32.a32
        shl (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    16:w               {Compacted,$15.dst}
        sync.nop                             null                             {Compacted,$14.dst}
        or (8|M0)                r90.0<1>:d    r9.0<1;1,0>:d     r11.0<1;1,0>:d   {Compacted,I@1}
        shl (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     16:w               {Compacted,$4.dst}
        sync.nop                             null                             {Compacted,$3.dst}
        or (8|M0)                r91.0<1>:d    r7.0<1;1,0>:d     r4.0<1;1,0>:d    {Compacted,I@1}
(W)     add3 (1|M0)              r4.0<1>:ud    r75.5<0;0>:d      r78.0<0;0>:d      r77.6<0>:d      
(W)     send.ugm (1|M0)          r7       r4      null:0  a0.0        0x2210C500           {ExBSO,A@1,$7} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$9.dst}
        dpas.8x8 (8|M0)          r10:d         null:d            r63:b             r18.0:b          {$8}
        shl (8|M0)               r36.0<1>:d    r10.0<1;1,0>:d    8:w               {Compacted,$8.dst}
        shl (8|M0)               r37.0<1>:d    r11.0<1;1,0>:d    8:w               {Compacted}
        shl (8|M0)               r38.0<1>:d    r12.0<1;1,0>:d    8:w               {Compacted}
        shl (8|M0)               r39.0<1>:d    r13.0<1;1,0>:d    8:w               {Compacted}
        shl (8|M0)               r40.0<1>:d    r14.0<1;1,0>:d    8:w               {Compacted}
        shl (8|M0)               r41.0<1>:d    r15.0<1;1,0>:d    8:w               {Compacted}
        shl (8|M0)               r42.0<1>:d    r16.0<1;1,0>:d    8:w               {Compacted}
        shl (8|M0)               r43.0<1>:d    r17.0<1;1,0>:d    8:w               {Compacted}
        sync.nop                             null                             {Compacted,A@1}
        sync.allwr                           ($2,$5)                
        dpas.8x8 (8|M0)          r44:d         r36:d             r63:b             r26.0:ub         {Atomic}
        dpas.8x8 (8|M0)          r35:d         null:d            r84:b             r18.0:b          {$3}
(W)     mov (8|M0)               r9.0<1>:f     r7.0<1;1,0>:f                    {Compacted,$7.dst}
        mul (8|M0)               acc0.0<1>:f   r9.2<0;1,0>:f     r101.0<1;1,0>:f  {Compacted,F@1}
        mul (8|M0)               acc1.0<1>:f   r9.3<0;1,0>:f     r101.0<1;1,0>:f  {Compacted}
        mul (8|M0)               acc2.0<1>:f   r9.4<0;1,0>:f     r101.0<1;1,0>:f  {Compacted}
        mul (8|M0)               acc3.0<1>:f   r9.5<0;1,0>:f     r101.0<1;1,0>:f  {Compacted}
        mul (8|M0)               acc4.0<1>:f   r9.0<0;1,0>:f     r101.0<1;1,0>:f  {Compacted}
        mul (8|M0)               acc5.0<1>:f   r9.1<0;1,0>:f     r101.0<1;1,0>:f  {Compacted}
        mov (8|M0)               r8.0<1>:f     r44.0<1;1,0>:d                   {Compacted,$3.dst}
        mov (8|M0)               r4.0<1>:f     r45.0<1;1,0>:d                   {Compacted}
        mov (8|M0)               r52.0<1>:f    r46.0<1;1,0>:d                   {Compacted}
        mov (8|M0)               r53.0<1>:f    r47.0<1;1,0>:d                   {Compacted}
        mov (8|M0)               r56.0<1>:f    r48.0<1;1,0>:d                   {Compacted}
        mov (8|M0)               r57.0<1>:f    r49.0<1;1,0>:d                   {Compacted}
        mov (8|M0)               r60.0<1>:f    r50.0<1;1,0>:d                   {Compacted}
        mov (8|M0)               r61.0<1>:f    r51.0<1;1,0>:d                   {Compacted}
        shl (8|M0)               r44.0<1>:d    r35.0<1;1,0>:d    8:w               {Compacted,F@7}
        shl (8|M0)               r45.0<1>:d    r36.0<1;1,0>:d    8:w               {Compacted,F@7}
        shl (8|M0)               r46.0<1>:d    r37.0<1;1,0>:d    8:w               {Compacted,F@6}
        shl (8|M0)               r47.0<1>:d    r38.0<1;1,0>:d    8:w               {Compacted,F@5}
        shl (8|M0)               r48.0<1>:d    r39.0<1;1,0>:d    8:w               {Compacted,F@4}
        shl (8|M0)               r49.0<1>:d    r40.0<1;1,0>:d    8:w               {Compacted,F@3}
        shl (8|M0)               r50.0<1>:d    r41.0<1;1,0>:d    8:w               {Compacted,F@2}
        shl (8|M0)               r51.0<1>:d    r42.0<1;1,0>:d    8:w               {Compacted,F@1}
        mad (8|M0)               r154.0<1>:f   r154.0<1;0>:f     acc0.0<1;0>:f     r52.0<1>:f       {Compacted}
        mad (8|M0)               r155.0<1>:f   r155.0<1;0>:f     acc1.0<1;0>:f     r53.0<1>:f       {Compacted}
        mad (8|M0)               r156.0<1>:f   r156.0<1;0>:f     acc2.0<1;0>:f     r56.0<1>:f       {Compacted}
        mad (8|M0)               r157.0<1>:f   r157.0<1;0>:f     acc3.0<1;0>:f     r57.0<1>:f       {Compacted}
        sync.nop                             null                             {Compacted,A@1}
        dpas.8x8 (8|M0)          r52:d         r44:d             r84:b             r26.0:ub         {$4}
        mul (8|M0)               acc0.0<1>:f   r9.6<0;1,0>:f     r101.0<1;1,0>:f  {Compacted}
        mul (8|M0)               acc1.0<1>:f   r9.7<0;1,0>:f     r101.0<1;1,0>:f  {Compacted}
        mad (8|M0)               r152.0<1>:f   r152.0<1;0>:f     acc4.0<1;0>:f     r8.0<1>:f        {Compacted}
        mad (8|M0)               r153.0<1>:f   r153.0<1;0>:f     acc5.0<1;0>:f     r4.0<1>:f        {Compacted}
        mul (8|M0)               acc2.0<1>:f   r9.7<0;1,0>:f     r102.0<1;1,0>:f  {Compacted}
        mad (8|M0)               r158.0<1>:f   r158.0<1;0>:f     acc0.0<1;0>:f     r60.0<1>:f       {Compacted}
        mad (8|M0)               r159.0<1>:f   r159.0<1;0>:f     acc1.0<1;0>:f     r61.0<1>:f       {Compacted}
        mul (8|M0)               acc0.0<1>:f   r9.1<0;1,0>:f     r102.0<1;1,0>:f  {Compacted}
        mul (8|M0)               acc1.0<1>:f   r9.2<0;1,0>:f     r102.0<1;1,0>:f  {Compacted}
        mul (8|M0)               acc3.0<1>:f   r9.3<0;1,0>:f     r102.0<1;1,0>:f  {Compacted}
        mul (8|M0)               acc4.0<1>:f   r9.4<0;1,0>:f     r102.0<1;1,0>:f  {Compacted}
        mul (8|M0)               acc5.0<1>:f   r9.0<0;1,0>:f     r102.0<1;1,0>:f  {Compacted}
        mul (8|M0)               acc6.0<1>:f   r9.5<0;1,0>:f     r102.0<1;1,0>:f  {Compacted}
        mul (8|M0)               acc7.0<1>:f   r9.6<0;1,0>:f     r102.0<1;1,0>:f  {Compacted}
        mov (8|M0)               r4.0<1>:f     r52.0<1;1,0>:d                   {Compacted,$4.dst}
        mov (8|M0)               r8.0<1>:f     r53.0<1;1,0>:d                   {Compacted}
        mov (8|M0)               r12.0<1>:f    r54.0<1;1,0>:d                   {Compacted}
        mov (8|M0)               r13.0<1>:f    r55.0<1;1,0>:d                   {Compacted}
        mov (8|M0)               r16.0<1>:f    r56.0<1;1,0>:d                   {Compacted}
        mov (8|M0)               r17.0<1>:f    r57.0<1;1,0>:d                   {Compacted}
        mov (8|M0)               r20.0<1>:f    r58.0<1;1,0>:d                   {Compacted}
        mov (8|M0)               r21.0<1>:f    r59.0<1;1,0>:d                   {Compacted}
        mad (8|M0)               r124.0<1>:f   r124.0<1;0>:f     acc5.0<1;0>:f     r4.0<1>:f        {Compacted,F@7}
        mad (8|M0)               r125.0<1>:f   r125.0<1;0>:f     acc0.0<1;0>:f     r8.0<1>:f        {Compacted,F@7}
        mad (8|M0)               r126.0<1>:f   r126.0<1;0>:f     acc1.0<1;0>:f     r12.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r127.0<1>:f   r127.0<1;0>:f     acc3.0<1;0>:f     r13.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r128.0<1>:f   r128.0<1;0>:f     acc4.0<1;0>:f     r16.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r129.0<1>:f   r129.0<1;0>:f     acc6.0<1;0>:f     r17.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r130.0<1>:f   r130.0<1;0>:f     acc7.0<1;0>:f     r20.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r131.0<1>:f   r131.0<1;0>:f     acc2.0<1;0>:f     r21.0<1>:f       {Compacted,F@7}
(~f1.0) goto (8|M0)                          L9496                  L9496                
L7032:
(W)     add (1|M0)               r2.0<1>:d     r78.1<0;1,0>:d    r77.5<0;1,0>:d  
(W)     mov (1|M0)               a0.0<1>:ud    r6.1<0;1,0>:d                    {A@1}
(W)     add3 (1|M0)              r4.0<1>:d     r78.1<0;0>:d      r77.5<0;0>:d      256:w               {F@7}
(W)     add3 (1|M0)              r15.0<1>:ud   r78.1<0;0>:d      r78.0<0;0>:d      r77.6<0>:d      
(W)     add (1|M0)               r3.0<1>:ud    r2.0<0;1,0>:ud    0x80:uw              {I@4}
(W)     add (1|M0)               r5.0<1>:ud    r4.0<0;1,0>:ud    0x80:uw              {I@3}
        sync.nop                             null                             {Compacted,F@7}
(W)     send.ugm (1|M0)          r7       r2      null:0  a0.0        0x2240E500           {ExBSO,$7} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r11      r3      null:0  a0.0        0x2240E500           {ExBSO,A@2,$9} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r18      r4      null:0  a0.0        0x2240E500           {ExBSO,A@1,$2} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r22      r5      null:0  a0.0        0x2240E500           {ExBSO,A@1,$3} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r16      r15     null:0  a0.0        0x2210C500           {ExBSO,$4} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$9.dst}
        dpas.8x8 (8|M0)          r26:d         null:d            r63:b             r7.0:b           {$7}
(W)     mov (8|M0)               r17.0<1>:ud   r16.0<1;1,0>:ud                  {$4.dst}
        mul (8|M0)               acc0.0<1>:f   r17.0<0;1,0>:f    r101.0<1;1,0>:f  {Compacted,I@1}
        mul (8|M0)               acc1.0<1>:f   r17.1<0;1,0>:f    r101.0<1;1,0>:f  {Compacted}
        mul (8|M0)               acc2.0<1>:f   r17.2<0;1,0>:f    r101.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r34.0<1>:f    r17.6<0;1,0>:f    r101.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r35.0<1>:f    r17.7<0;1,0>:f    r101.0<1;1,0>:f  {Compacted}
        shl (8|M0)               r36.0<1>:d    r26.0<1;1,0>:d    8:w               {Compacted,$7.dst}
        shl (8|M0)               r37.0<1>:d    r27.0<1;1,0>:d    8:w               {Compacted}
        shl (8|M0)               r38.0<1>:d    r28.0<1;1,0>:d    8:w               {Compacted}
        shl (8|M0)               r39.0<1>:d    r29.0<1;1,0>:d    8:w               {Compacted}
        shl (8|M0)               r40.0<1>:d    r30.0<1;1,0>:d    8:w               {Compacted}
        shl (8|M0)               r41.0<1>:d    r31.0<1;1,0>:d    8:w               {Compacted}
        shl (8|M0)               r42.0<1>:d    r32.0<1;1,0>:d    8:w               {Compacted}
        shl (8|M0)               r43.0<1>:d    r33.0<1;1,0>:d    8:w               {Compacted}
        mul (8|M0)               acc5.0<1>:f   r17.3<0;1,0>:f    r101.0<1;1,0>:f  {Compacted}
        mul (8|M0)               acc6.0<1>:f   r17.4<0;1,0>:f    r101.0<1;1,0>:f  {Compacted}
        mul (8|M0)               acc7.0<1>:f   r17.5<0;1,0>:f    r101.0<1;1,0>:f  {Compacted}
        sync.nop                             null                             {Compacted,A@1}
        sync.allwr                           ($2,$3)                
        dpas.8x8 (8|M0)          r44:d         r36:d             r63:b             r18.0:ub         {Atomic}
        dpas.8x8 (8|M0)          r36:d         null:d            r84:b             r7.0:b           {$2}
        mul (8|M0)               acc3.0<1>:f   r17.2<0;1,0>:f    r102.0<1;1,0>:f  {Compacted}
        mul (8|M0)               acc4.0<1>:f   r17.3<0;1,0>:f    r102.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r10.0<1>:f    r17.5<0;1,0>:f    r102.0<1;1,0>:f  {Compacted,$2.src}
        mul (8|M0)               r11.0<1>:f    r17.7<0;1,0>:f    r102.0<1;1,0>:f  {Compacted}
        mov (8|M0)               r4.0<1>:f     r44.0<1;1,0>:d                   {Compacted,$2.dst}
        mov (8|M0)               r16.0<1>:f    r45.0<1;1,0>:d                   {Compacted}
        mov (8|M0)               r52.0<1>:f    r46.0<1;1,0>:d                   {Compacted}
        mov (8|M0)               r53.0<1>:f    r47.0<1;1,0>:d                   {Compacted}
        mov (8|M0)               r56.0<1>:f    r48.0<1;1,0>:d                   {Compacted}
        mov (8|M0)               r57.0<1>:f    r49.0<1;1,0>:d                   {Compacted}
        mov (8|M0)               r60.0<1>:f    r50.0<1;1,0>:d                   {Compacted}
        mov (8|M0)               r61.0<1>:f    r51.0<1;1,0>:d                   {Compacted}
        shl (8|M0)               r44.0<1>:d    r36.0<1;1,0>:d    8:w               {Compacted,F@7}
        shl (8|M0)               r45.0<1>:d    r37.0<1;1,0>:d    8:w               {Compacted,F@7}
        shl (8|M0)               r46.0<1>:d    r38.0<1;1,0>:d    8:w               {Compacted,F@6}
        shl (8|M0)               r47.0<1>:d    r39.0<1;1,0>:d    8:w               {Compacted,F@5}
        shl (8|M0)               r48.0<1>:d    r40.0<1;1,0>:d    8:w               {Compacted,F@4}
        shl (8|M0)               r49.0<1>:d    r41.0<1;1,0>:d    8:w               {Compacted,F@3}
        shl (8|M0)               r50.0<1>:d    r42.0<1;1,0>:d    8:w               {Compacted,F@2}
        shl (8|M0)               r51.0<1>:d    r43.0<1;1,0>:d    8:w               {Compacted,F@1}
        mad (8|M0)               r111.0<1>:f   r111.0<1;0>:f     acc5.0<1;0>:f     r53.0<1>:f       {Compacted}
        mad (8|M0)               r112.0<1>:f   r112.0<1;0>:f     acc6.0<1;0>:f     r56.0<1>:f       {Compacted}
        mad (8|M0)               r113.0<1>:f   r113.0<1;0>:f     acc7.0<1;0>:f     r57.0<1>:f       {Compacted}
        mad (8|M0)               r108.0<1>:f   r108.0<1;0>:f     acc0.0<1;0>:f     r4.0<1>:f        {Compacted}
        sync.nop                             null                             {Compacted,A@1}
        dpas.8x8 (8|M0)          r26:d         r44:d             r84:b             r18.0:ub         {$9}
        mad (8|M0)               r109.0<1>:f   r109.0<1;0>:f     acc1.0<1;0>:f     r16.0<1>:f       {Compacted}
        mad (8|M0)               r110.0<1>:f   r110.0<1;0>:f     acc2.0<1;0>:f     r52.0<1>:f       {Compacted}
        mul (8|M0)               acc0.0<1>:f   r17.0<0;1,0>:f    r102.0<1;1,0>:f  {Compacted}
        mul (8|M0)               acc1.0<1>:f   r17.6<0;1,0>:f    r102.0<1;1,0>:f  {Compacted}
        mul (8|M0)               acc2.0<1>:f   r17.1<0;1,0>:f    r102.0<1;1,0>:f  {Compacted}
        mul (8|M0)               acc5.0<1>:f   r17.4<0;1,0>:f    r102.0<1;1,0>:f  {Compacted}
        mad (8|M0)               r114.0<1>:f   r114.0<1;0>:f     r34.0<1;0>:f      r60.0<1>:f       {Compacted}
        mad (8|M0)               r115.0<1>:f   r115.0<1;0>:f     r35.0<1;0>:f      r61.0<1>:f       {Compacted}
        mov (8|M0)               r4.0<1>:f     r26.0<1;1,0>:d                   {Compacted,$9.dst}
        mov (8|M0)               r16.0<1>:f    r27.0<1;1,0>:d                   {Compacted}
        mov (8|M0)               r52.0<1>:f    r28.0<1;1,0>:d                   {Compacted}
        mov (8|M0)               r8.0<1>:f     r29.0<1;1,0>:d                   {Compacted}
        mov (8|M0)               r9.0<1>:f     r30.0<1;1,0>:d                   {Compacted}
        mov (8|M0)               r12.0<1>:f    r31.0<1;1,0>:d                   {Compacted}
        mov (8|M0)               r13.0<1>:f    r32.0<1;1,0>:d                   {Compacted}
        mov (8|M0)               r53.0<1>:f    r33.0<1;1,0>:d                   {Compacted}
        mad (8|M0)               r92.0<1>:f    r92.0<1;0>:f      acc0.0<1;0>:f     r4.0<1>:f        {Compacted,F@7}
        mad (8|M0)               r93.0<1>:f    r93.0<1;0>:f      acc2.0<1;0>:f     r16.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r94.0<1>:f    r94.0<1;0>:f      acc3.0<1;0>:f     r52.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r95.0<1>:f    r95.0<1;0>:f      acc4.0<1;0>:f     r8.0<1>:f        {Compacted,F@7}
        mad (8|M0)               r96.0<1>:f    r96.0<1;0>:f      acc5.0<1;0>:f     r9.0<1>:f        {Compacted,F@7}
        mad (8|M0)               r97.0<1>:f    r97.0<1;0>:f      r10.0<1;0>:f      r12.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r98.0<1>:f    r98.0<1;0>:f      acc1.0<1;0>:f     r13.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r99.0<1>:f    r99.0<1;0>:f      r11.0<1;0>:f      r53.0<1>:f       {Compacted,F@7}
(~f0.1) goto (8|M0)                          L9496                  L9496                
L7864:
(W)     add3 (1|M0)              r2.0<1>:d     r75.5<0;0>:d      r72.3<0;0>:d      r77.5<0>:d      
(W)     mov (1|M0)               a0.0<1>:ud    r6.1<0;1,0>:d                    {A@1}
(W)     add3 (1|M0)              r4.0<1>:d     r78.2<0;0>:d      r77.5<0;0>:d      256:w               {F@7}
(W)     add3 (1|M0)              r15.0<1>:ud   r78.2<0;0>:d      r78.0<0;0>:d      r77.6<0>:d      
(W)     add (1|M0)               r3.0<1>:ud    r2.0<0;1,0>:ud    0x80:uw              {I@4}
(W)     add (1|M0)               r5.0<1>:ud    r4.0<0;1,0>:ud    0x80:uw              {I@3}
(W)     send.ugm (1|M0)          r7       r2      null:0  a0.0        0x2240E500           {ExBSO,A@3,$2} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r11      r3      null:0  a0.0        0x2240E500           {ExBSO,A@1,$3} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r18      r4      null:0  a0.0        0x2240E500           {ExBSO,$4} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r22      r5      null:0  a0.0        0x2240E500           {ExBSO,A@1,$7} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r16      r15     null:0  a0.0        0x2210C500           {ExBSO,$9} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$3.dst}
        dpas.8x8 (8|M0)          r26:d         null:d            r63:b             r7.0:b           {$2}
(W)     mov (8|M0)               r17.0<1>:ud   r16.0<1;1,0>:ud                  {$9.dst}
        mul (8|M0)               acc0.0<1>:f   r17.0<0;1,0>:f    r101.0<1;1,0>:f  {Compacted,I@1}
        mul (8|M0)               acc1.0<1>:f   r17.1<0;1,0>:f    r101.0<1;1,0>:f  {Compacted}
        mul (8|M0)               acc2.0<1>:f   r17.2<0;1,0>:f    r101.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r34.0<1>:f    r17.6<0;1,0>:f    r101.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r35.0<1>:f    r17.7<0;1,0>:f    r101.0<1;1,0>:f  {Compacted}
        shl (8|M0)               r36.0<1>:d    r26.0<1;1,0>:d    8:w               {Compacted,$2.dst}
        shl (8|M0)               r37.0<1>:d    r27.0<1;1,0>:d    8:w               {Compacted}
        shl (8|M0)               r38.0<1>:d    r28.0<1;1,0>:d    8:w               {Compacted}
        shl (8|M0)               r39.0<1>:d    r29.0<1;1,0>:d    8:w               {Compacted}
        shl (8|M0)               r40.0<1>:d    r30.0<1;1,0>:d    8:w               {Compacted}
        shl (8|M0)               r41.0<1>:d    r31.0<1;1,0>:d    8:w               {Compacted}
        shl (8|M0)               r42.0<1>:d    r32.0<1;1,0>:d    8:w               {Compacted}
        shl (8|M0)               r43.0<1>:d    r33.0<1;1,0>:d    8:w               {Compacted}
        mul (8|M0)               acc5.0<1>:f   r17.3<0;1,0>:f    r101.0<1;1,0>:f  {Compacted}
        mul (8|M0)               acc6.0<1>:f   r17.4<0;1,0>:f    r101.0<1;1,0>:f  {Compacted}
        mul (8|M0)               acc7.0<1>:f   r17.5<0;1,0>:f    r101.0<1;1,0>:f  {Compacted}
        sync.nop                             null                             {Compacted,A@1}
        sync.allwr                           ($4,$7)                
        dpas.8x8 (8|M0)          r44:d         r36:d             r63:b             r18.0:ub         {Atomic}
        dpas.8x8 (8|M0)          r36:d         null:d            r84:b             r7.0:b           {$4}
        mul (8|M0)               acc3.0<1>:f   r17.2<0;1,0>:f    r102.0<1;1,0>:f  {Compacted}
        mul (8|M0)               acc4.0<1>:f   r17.3<0;1,0>:f    r102.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r10.0<1>:f    r17.5<0;1,0>:f    r102.0<1;1,0>:f  {Compacted,$4.src}
        mul (8|M0)               r11.0<1>:f    r17.7<0;1,0>:f    r102.0<1;1,0>:f  {Compacted}
        mov (8|M0)               r4.0<1>:f     r44.0<1;1,0>:d                   {Compacted,$4.dst}
        mov (8|M0)               r16.0<1>:f    r45.0<1;1,0>:d                   {Compacted}
        mov (8|M0)               r52.0<1>:f    r46.0<1;1,0>:d                   {Compacted}
        mov (8|M0)               r53.0<1>:f    r47.0<1;1,0>:d                   {Compacted}
        mov (8|M0)               r56.0<1>:f    r48.0<1;1,0>:d                   {Compacted}
        mov (8|M0)               r57.0<1>:f    r49.0<1;1,0>:d                   {Compacted}
        mov (8|M0)               r60.0<1>:f    r50.0<1;1,0>:d                   {Compacted}
        mov (8|M0)               r61.0<1>:f    r51.0<1;1,0>:d                   {Compacted}
        shl (8|M0)               r44.0<1>:d    r36.0<1;1,0>:d    8:w               {Compacted,F@7}
        shl (8|M0)               r45.0<1>:d    r37.0<1;1,0>:d    8:w               {Compacted,F@7}
        shl (8|M0)               r46.0<1>:d    r38.0<1;1,0>:d    8:w               {Compacted,F@6}
        shl (8|M0)               r47.0<1>:d    r39.0<1;1,0>:d    8:w               {Compacted,F@5}
        shl (8|M0)               r48.0<1>:d    r40.0<1;1,0>:d    8:w               {Compacted,F@4}
        shl (8|M0)               r49.0<1>:d    r41.0<1;1,0>:d    8:w               {Compacted,F@3}
        shl (8|M0)               r50.0<1>:d    r42.0<1;1,0>:d    8:w               {Compacted,F@2}
        shl (8|M0)               r51.0<1>:d    r43.0<1;1,0>:d    8:w               {Compacted,F@1}
        mad (8|M0)               r119.0<1>:f   r119.0<1;0>:f     acc5.0<1;0>:f     r53.0<1>:f       {Compacted}
        mad (8|M0)               r120.0<1>:f   r120.0<1;0>:f     acc6.0<1;0>:f     r56.0<1>:f       {Compacted}
        mad (8|M0)               r121.0<1>:f   r121.0<1;0>:f     acc7.0<1;0>:f     r57.0<1>:f       {Compacted}
        mad (8|M0)               r116.0<1>:f   r116.0<1;0>:f     acc0.0<1;0>:f     r4.0<1>:f        {Compacted}
        sync.nop                             null                             {Compacted,A@1}
        dpas.8x8 (8|M0)          r26:d         r44:d             r84:b             r18.0:ub         {$3}
        mad (8|M0)               r117.0<1>:f   r117.0<1;0>:f     acc1.0<1;0>:f     r16.0<1>:f       {Compacted}
        mad (8|M0)               r118.0<1>:f   r118.0<1;0>:f     acc2.0<1;0>:f     r52.0<1>:f       {Compacted}
        mul (8|M0)               acc0.0<1>:f   r17.0<0;1,0>:f    r102.0<1;1,0>:f  {Compacted}
        mul (8|M0)               acc1.0<1>:f   r17.6<0;1,0>:f    r102.0<1;1,0>:f  {Compacted}
        mul (8|M0)               acc2.0<1>:f   r17.1<0;1,0>:f    r102.0<1;1,0>:f  {Compacted}
        mul (8|M0)               acc5.0<1>:f   r17.4<0;1,0>:f    r102.0<1;1,0>:f  {Compacted}
        mad (8|M0)               r122.0<1>:f   r122.0<1;0>:f     r34.0<1;0>:f      r60.0<1>:f       {Compacted}
        mad (8|M0)               r123.0<1>:f   r123.0<1;0>:f     r35.0<1;0>:f      r61.0<1>:f       {Compacted}
        mov (8|M0)               r4.0<1>:f     r26.0<1;1,0>:d                   {Compacted,$3.dst}
        mov (8|M0)               r16.0<1>:f    r27.0<1;1,0>:d                   {Compacted}
        mov (8|M0)               r52.0<1>:f    r28.0<1;1,0>:d                   {Compacted}
        mov (8|M0)               r8.0<1>:f     r29.0<1;1,0>:d                   {Compacted}
        mov (8|M0)               r9.0<1>:f     r30.0<1;1,0>:d                   {Compacted}
        mov (8|M0)               r12.0<1>:f    r31.0<1;1,0>:d                   {Compacted}
        mov (8|M0)               r13.0<1>:f    r32.0<1;1,0>:d                   {Compacted}
        mov (8|M0)               r53.0<1>:f    r33.0<1;1,0>:d                   {Compacted}
        mad (8|M0)               r188.0<1>:f   r188.0<1;0>:f     acc0.0<1;0>:f     r4.0<1>:f        {Compacted,F@7}
        mad (8|M0)               r189.0<1>:f   r189.0<1;0>:f     acc2.0<1;0>:f     r16.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r190.0<1>:f   r190.0<1;0>:f     acc3.0<1;0>:f     r52.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r191.0<1>:f   r191.0<1;0>:f     acc4.0<1;0>:f     r8.0<1>:f        {Compacted,F@7}
        mad (8|M0)               r192.0<1>:f   r192.0<1;0>:f     acc5.0<1;0>:f     r9.0<1>:f        {Compacted,F@7}
        mad (8|M0)               r193.0<1>:f   r193.0<1;0>:f     r10.0<1;0>:f      r12.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r194.0<1>:f   r194.0<1;0>:f     acc1.0<1;0>:f     r13.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r195.0<1>:f   r195.0<1;0>:f     r11.0<1;0>:f      r53.0<1>:f       {Compacted,F@7}
(~f0.0) goto (8|M0)                          L9496                  L9496                
L8688:
(W)     add3 (1|M0)              r2.0<1>:d     r75.5<0;0>:d      r72.4<0;0>:d      r77.5<0>:d      
(W)     mov (1|M0)               a0.0<1>:ud    r6.1<0;1,0>:d                    {A@1}
(W)     add3 (1|M0)              r4.0<1>:d     r78.3<0;0>:d      r77.5<0;0>:d      256:w               {F@7}
(W)     add3 (1|M0)              r15.0<1>:ud   r78.3<0;0>:d      r78.0<0;0>:d      r77.6<0>:d      
(W)     add (1|M0)               r3.0<1>:ud    r2.0<0;1,0>:ud    0x80:uw              {I@4}
(W)     add (1|M0)               r5.0<1>:ud    r4.0<0;1,0>:ud    0x80:uw              {I@3}
(W)     send.ugm (1|M0)          r7       r2      null:0  a0.0        0x2240E500           {ExBSO,A@3,$4} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r11      r3      null:0  a0.0        0x2240E500           {ExBSO,A@1,$7} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r18      r4      null:0  a0.0        0x2240E500           {ExBSO,$9} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r22      r5      null:0  a0.0        0x2240E500           {ExBSO,A@1,$2} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r16      r15     null:0  a0.0        0x2210C500           {ExBSO,$3} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$7.dst}
        dpas.8x8 (8|M0)          r26:d         null:d            r63:b             r7.0:b           {$4}
(W)     mov (8|M0)               r17.0<1>:ud   r16.0<1;1,0>:ud                  {$3.dst}
        mul (8|M0)               acc0.0<1>:f   r17.0<0;1,0>:f    r101.0<1;1,0>:f  {Compacted,I@1}
        mul (8|M0)               acc1.0<1>:f   r17.1<0;1,0>:f    r101.0<1;1,0>:f  {Compacted}
        mul (8|M0)               acc2.0<1>:f   r17.2<0;1,0>:f    r101.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r34.0<1>:f    r17.6<0;1,0>:f    r101.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r35.0<1>:f    r17.7<0;1,0>:f    r101.0<1;1,0>:f  {Compacted}
        shl (8|M0)               r36.0<1>:d    r26.0<1;1,0>:d    8:w               {Compacted,$4.dst}
        shl (8|M0)               r37.0<1>:d    r27.0<1;1,0>:d    8:w               {Compacted}
        shl (8|M0)               r38.0<1>:d    r28.0<1;1,0>:d    8:w               {Compacted}
        shl (8|M0)               r39.0<1>:d    r29.0<1;1,0>:d    8:w               {Compacted}
        shl (8|M0)               r40.0<1>:d    r30.0<1;1,0>:d    8:w               {Compacted}
        shl (8|M0)               r41.0<1>:d    r31.0<1;1,0>:d    8:w               {Compacted}
        shl (8|M0)               r42.0<1>:d    r32.0<1;1,0>:d    8:w               {Compacted}
        shl (8|M0)               r43.0<1>:d    r33.0<1;1,0>:d    8:w               {Compacted}
        mul (8|M0)               acc5.0<1>:f   r17.3<0;1,0>:f    r101.0<1;1,0>:f  {Compacted}
        mul (8|M0)               acc6.0<1>:f   r17.4<0;1,0>:f    r101.0<1;1,0>:f  {Compacted}
        mul (8|M0)               acc7.0<1>:f   r17.5<0;1,0>:f    r101.0<1;1,0>:f  {Compacted}
        sync.nop                             null                             {Compacted,A@1}
        sync.allwr                           ($2,$9)                
        dpas.8x8 (8|M0)          r44:d         r36:d             r63:b             r18.0:ub         {Atomic}
        dpas.8x8 (8|M0)          r36:d         null:d            r84:b             r7.0:b           {$9}
        mul (8|M0)               acc3.0<1>:f   r17.2<0;1,0>:f    r102.0<1;1,0>:f  {Compacted}
        mul (8|M0)               acc4.0<1>:f   r17.3<0;1,0>:f    r102.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r10.0<1>:f    r17.5<0;1,0>:f    r102.0<1;1,0>:f  {Compacted,$9.src}
        mul (8|M0)               r11.0<1>:f    r17.7<0;1,0>:f    r102.0<1;1,0>:f  {Compacted}
        mov (8|M0)               r4.0<1>:f     r44.0<1;1,0>:d                   {Compacted,$9.dst}
        mov (8|M0)               r16.0<1>:f    r45.0<1;1,0>:d                   {Compacted}
        mov (8|M0)               r52.0<1>:f    r46.0<1;1,0>:d                   {Compacted}
        mov (8|M0)               r53.0<1>:f    r47.0<1;1,0>:d                   {Compacted}
        mov (8|M0)               r56.0<1>:f    r48.0<1;1,0>:d                   {Compacted}
        mov (8|M0)               r57.0<1>:f    r49.0<1;1,0>:d                   {Compacted}
        mov (8|M0)               r60.0<1>:f    r50.0<1;1,0>:d                   {Compacted}
        mov (8|M0)               r61.0<1>:f    r51.0<1;1,0>:d                   {Compacted}
        shl (8|M0)               r44.0<1>:d    r36.0<1;1,0>:d    8:w               {Compacted,F@7}
        shl (8|M0)               r45.0<1>:d    r37.0<1;1,0>:d    8:w               {Compacted,F@7}
        shl (8|M0)               r46.0<1>:d    r38.0<1;1,0>:d    8:w               {Compacted,F@6}
        shl (8|M0)               r47.0<1>:d    r39.0<1;1,0>:d    8:w               {Compacted,F@5}
        shl (8|M0)               r48.0<1>:d    r40.0<1;1,0>:d    8:w               {Compacted,F@4}
        shl (8|M0)               r49.0<1>:d    r41.0<1;1,0>:d    8:w               {Compacted,F@3}
        shl (8|M0)               r50.0<1>:d    r42.0<1;1,0>:d    8:w               {Compacted,F@2}
        shl (8|M0)               r51.0<1>:d    r43.0<1;1,0>:d    8:w               {Compacted,F@1}
        mad (8|M0)               r143.0<1>:f   r143.0<1;0>:f     acc5.0<1;0>:f     r53.0<1>:f       {Compacted}
        mad (8|M0)               r144.0<1>:f   r144.0<1;0>:f     acc6.0<1;0>:f     r56.0<1>:f       {Compacted}
        mad (8|M0)               r145.0<1>:f   r145.0<1;0>:f     acc7.0<1;0>:f     r57.0<1>:f       {Compacted}
        mad (8|M0)               r140.0<1>:f   r140.0<1;0>:f     acc0.0<1;0>:f     r4.0<1>:f        {Compacted}
        sync.nop                             null                             {Compacted,A@1}
        dpas.8x8 (8|M0)          r26:d         r44:d             r84:b             r18.0:ub         {$7}
        mad (8|M0)               r141.0<1>:f   r141.0<1;0>:f     acc1.0<1;0>:f     r16.0<1>:f       {Compacted}
        mad (8|M0)               r142.0<1>:f   r142.0<1;0>:f     acc2.0<1;0>:f     r52.0<1>:f       {Compacted}
        mul (8|M0)               acc0.0<1>:f   r17.0<0;1,0>:f    r102.0<1;1,0>:f  {Compacted}
        mul (8|M0)               acc1.0<1>:f   r17.6<0;1,0>:f    r102.0<1;1,0>:f  {Compacted}
        mul (8|M0)               acc2.0<1>:f   r17.1<0;1,0>:f    r102.0<1;1,0>:f  {Compacted}
        mul (8|M0)               acc5.0<1>:f   r17.4<0;1,0>:f    r102.0<1;1,0>:f  {Compacted}
        mad (8|M0)               r146.0<1>:f   r146.0<1;0>:f     r34.0<1;0>:f      r60.0<1>:f       {Compacted}
        mad (8|M0)               r147.0<1>:f   r147.0<1;0>:f     r35.0<1;0>:f      r61.0<1>:f       {Compacted}
        mov (8|M0)               r4.0<1>:f     r26.0<1;1,0>:d                   {Compacted,$7.dst}
        mov (8|M0)               r16.0<1>:f    r27.0<1;1,0>:d                   {Compacted}
        mov (8|M0)               r52.0<1>:f    r28.0<1;1,0>:d                   {Compacted}
        mov (8|M0)               r8.0<1>:f     r29.0<1;1,0>:d                   {Compacted}
        mov (8|M0)               r9.0<1>:f     r30.0<1;1,0>:d                   {Compacted}
        mov (8|M0)               r12.0<1>:f    r31.0<1;1,0>:d                   {Compacted}
        mov (8|M0)               r13.0<1>:f    r32.0<1;1,0>:d                   {Compacted}
        mov (8|M0)               r53.0<1>:f    r33.0<1;1,0>:d                   {Compacted}
        mad (8|M0)               r220.0<1>:f   r220.0<1;0>:f     acc0.0<1;0>:f     r4.0<1>:f        {Compacted,F@7}
        mad (8|M0)               r221.0<1>:f   r221.0<1;0>:f     acc2.0<1;0>:f     r16.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r222.0<1>:f   r222.0<1;0>:f     acc3.0<1;0>:f     r52.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r223.0<1>:f   r223.0<1;0>:f     acc4.0<1;0>:f     r8.0<1>:f        {Compacted,F@7}
        mad (8|M0)               r224.0<1>:f   r224.0<1;0>:f     acc5.0<1;0>:f     r9.0<1>:f        {Compacted,F@7}
        mad (8|M0)               r225.0<1>:f   r225.0<1;0>:f     r10.0<1;0>:f      r12.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r226.0<1>:f   r226.0<1;0>:f     acc1.0<1;0>:f     r13.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r227.0<1>:f   r227.0<1;0>:f     r11.0<1;0>:f      r53.0<1>:f       {Compacted,F@7}
L9496:
        join (8|M0)                          L9560                                
L9512:
(W)     add (1|M0)               r72.7<1>:d    r72.7<0;1,0>:d    1:w              
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r72.7<0;1,0>:ud   r72.2<0;1,0>:ud  {I@1}
(f1.1)  goto.b (8|M0)                        L9560                  L3528                
L9560:
        join (8|M0)                          L17712                                
L9576:
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r72.1<0;1,0>:d    0:w              
(f0.0)  goto (8|M0)                          L17712                  L17712                
L9608:
        sync.allrd                           ($6,$10)                
        mul (8|M0)               r7.0<1>:f     r152.0<1;1,0>:f   -1.442695e+00:f               {$5.src}
        add3 (8|M0)              r4.0<1>:d     r71.5<0;0>:d      r77.0<1;0>:uw     r71.6<0>:d       {F@7}
(W)     add (1|M0)               r2.0<1>:d     r71.4<0;1,0>:d    r72.0<0;1,0>:d   {Compacted}
(W)     shr (1|M0)               r77.7<1>:ud   r5.5<0;1,0>:ud    1:w              
(W)     mov (1|M0)               r2.1<1>:d     -64:w                              
        sync.nop                             null                             {Compacted,F@1}
        math.exp (8|M0)          r8.0<1>:f     r7.0<1;1,0>:f                    {$9}
        sync.allrd                           ($1,$8)                
        shl (8|M0)               r3.0<1>:d     r4.0<1;1,0>:d     2:w               {Compacted,I@4}
        shr (8|M0)               r4.0<1>:ud    r4.0<1;1,0>:ud    1:w              
        and (8|M0)    (eq)f0.0   null<1>:d     r77.0<1;1,0>:uw   1:w              
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r77.14<0;1,0>:uw {Compacted,I@5}
        add (8|M0)               r8.0<1>:f     r8.0<1;1,0>:f     1.0:f               {Compacted,$9.dst}
        and (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     7:w               {Compacted,I@3}
(W)     mach (1|M0)              r5.0<1>:d     r2.0<0;1,0>:d     r77.7<0;1,0>:d   {Compacted}
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r8.0<1>:f     r8.0<1;1,0>:f                    {$2}
        bfn.0xF8 (8|M0)          r103.0<1>:ud  r3.0<1;0>:ud      r2.1<0;0>:ud      r4.0<1>:ud       {I@2} // s0&s1|s2
        sync.nop                             null                             {Compacted,$2.dst}
        mul (8|M0)               acc0.0<1>:f   r152.0<1;1,0>:f   r8.0<1;1,0>:f    {Compacted,I@2}
        add (8|M0)               r104.0<1>:d   r5.0<0;1,0>:d     r103.0<1;1,0>:d  {Compacted,I@1}
        mul (8|M0)               r9.0<1>:f     acc0.0<1;1,0>:f   r124.0<1;1,0>:f  {Compacted,$12.src}
        sync.nop                             null                             {Compacted,$13.src}
        mov (8|M0)               r10.0<1>:hf   r9.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r105.0<1>:d   r10.0<1;1,0>:uw                  {F@1}
(W)     mov (4|M0)               r3.0<2>:d     r105.1<2;1,0>:d                  {I@1}
(W)     mov (4|M0)               r3.1<2>:d     r105.0<2;1,0>:d                 
        mov (8|M0)               r106.0<1>:f   r3.0<1;1,0>:f                    {Compacted,A@1}
(~f0.0) goto (8|M0)                          L10032                  L10032                
L9976:
        shl (8|M0)               r2.0<1>:d     r106.0<1;1,0>:d   16:w               {Compacted,F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r6.6<0;1,0>:d                    {A@1}
        shl (8|M0)               r3.0<1>:d     r104.0<1;1,0>:d   2:w               {Compacted}
        or (8|M0)                r2.0<1>:d     r2.0<1;1,0>:d     r105.0<1;1,0>:d  {Compacted,I@3}
        send.ugm (8|M0)          null     r3      r2:1    a0.0        0x22000504           {ExBSO,A@1,$3} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L10032:
        join (8|M0)                          L17712                                
L10048:
        mul (8|M0)               r2.0<1>:f     r153.0<1;1,0>:f   -1.442695e+00:f               {$3.src}
        math.exp (8|M0)          r3.0<1>:f     r2.0<1;1,0>:f                    {@1,$4}
        add (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,$4.dst}
        math.inv (8|M0)          r3.0<1>:f     r3.0<1;1,0>:f                    {@1,$5}
        mul (8|M0)               acc0.0<1>:f   r153.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,$5.dst}
        mul (8|M0)               r4.0<1>:f     acc0.0<1;1,0>:f   r125.0<1;1,0>:f  {Compacted}
        mov (8|M0)               r5.0<1>:hf    r4.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r107.0<1>:d   r5.0<1;1,0>:uw                   {F@1}
(W)     mov (4|M0)               r7.0<2>:d     r107.1<2;1,0>:d                  {I@1}
(W)     mov (4|M0)               r7.1<2>:d     r107.0<2;1,0>:d                 
        mov (8|M0)               r132.0<1>:f   r7.0<1;1,0>:f                    {Compacted,A@1}
(~f0.0) goto (8|M0)                          L10272                  L10272                
L10208:
        shl (8|M0)               r2.0<1>:d     r132.0<1;1,0>:d   16:w               {Compacted,F@1}
        shl (8|M0)               r3.0<1>:d     r104.0<1;1,0>:d   2:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.6<0;1,0>:d                    {A@1}
        or (8|M0)                r2.0<1>:d     r2.0<1;1,0>:d     r107.0<1;1,0>:d  {Compacted,I@3}
        add (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     32:w               {Compacted,I@3}
        send.ugm (8|M0)          null     r3      r2:1    a0.0        0x22000504           {ExBSO,A@1,$6} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L10272:
        join (8|M0)                          L17712                                
L10288:
        mul (8|M0)               r2.0<1>:f     r154.0<1;1,0>:f   -1.442695e+00:f               {$6.src}
        math.exp (8|M0)          r3.0<1>:f     r2.0<1;1,0>:f                    {@1,$7}
        add (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,$7.dst}
        math.inv (8|M0)          r3.0<1>:f     r3.0<1;1,0>:f                    {@1,$8}
        mul (8|M0)               acc0.0<1>:f   r154.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,$8.dst}
        mul (8|M0)               r4.0<1>:f     acc0.0<1;1,0>:f   r126.0<1;1,0>:f  {Compacted}
        mov (8|M0)               r5.0<1>:hf    r4.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r133.0<1>:d   r5.0<1;1,0>:uw                   {F@1}
(W)     mov (4|M0)               r7.0<2>:d     r133.1<2;1,0>:d                  {I@1}
(W)     mov (4|M0)               r7.1<2>:d     r133.0<2;1,0>:d                 
        mov (8|M0)               r134.0<1>:f   r7.0<1;1,0>:f                    {Compacted,A@1}
(~f0.0) goto (8|M0)                          L10512                  L10512                
L10448:
        shl (8|M0)               r2.0<1>:d     r134.0<1;1,0>:d   16:w               {Compacted,F@1}
        shl (8|M0)               r3.0<1>:d     r104.0<1;1,0>:d   2:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.6<0;1,0>:d                    {A@1}
        or (8|M0)                r2.0<1>:d     r2.0<1;1,0>:d     r133.0<1;1,0>:d  {Compacted,I@3}
        add (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     64:w               {Compacted,I@3}
        send.ugm (8|M0)          null     r3      r2:1    a0.0        0x22000504           {ExBSO,A@1,$9} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L10512:
        join (8|M0)                          L17712                                
L10528:
        mul (8|M0)               r2.0<1>:f     r155.0<1;1,0>:f   -1.442695e+00:f               {$9.src}
        math.exp (8|M0)          r3.0<1>:f     r2.0<1;1,0>:f                    {@1,$2}
        add (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,$2.dst}
        math.inv (8|M0)          r3.0<1>:f     r3.0<1;1,0>:f                    {@1,$0}
        mul (8|M0)               acc0.0<1>:f   r155.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,$0.dst}
        mul (8|M0)               r4.0<1>:f     acc0.0<1;1,0>:f   r127.0<1;1,0>:f  {Compacted}
        mov (8|M0)               r5.0<1>:hf    r4.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r135.0<1>:d   r5.0<1;1,0>:uw                   {F@1}
(W)     mov (4|M0)               r7.0<2>:d     r135.1<2;1,0>:d                  {I@1}
(W)     mov (4|M0)               r7.1<2>:d     r135.0<2;1,0>:d                 
        mov (8|M0)               r136.0<1>:f   r7.0<1;1,0>:f                    {Compacted,A@1}
(~f0.0) goto (8|M0)                          L10752                  L10752                
L10688:
        shl (8|M0)               r2.0<1>:d     r136.0<1;1,0>:d   16:w               {Compacted,F@1}
        shl (8|M0)               r3.0<1>:d     r104.0<1;1,0>:d   2:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.6<0;1,0>:d                    {A@1}
        or (8|M0)                r2.0<1>:d     r2.0<1;1,0>:d     r135.0<1;1,0>:d  {Compacted,I@3}
        add (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     96:w               {Compacted,I@3}
        send.ugm (8|M0)          null     r3      r2:1    a0.0        0x22000504           {ExBSO,A@1,$3} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L10752:
        join (8|M0)                          L17712                                
L10768:
        mul (8|M0)               r2.0<1>:f     r156.0<1;1,0>:f   -1.442695e+00:f               {$3.src}
        math.exp (8|M0)          r3.0<1>:f     r2.0<1;1,0>:f                    {@1,$4}
        add (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,$4.dst}
        math.inv (8|M0)          r3.0<1>:f     r3.0<1;1,0>:f                    {@1,$5}
        mul (8|M0)               acc0.0<1>:f   r156.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,$5.dst}
        mul (8|M0)               r4.0<1>:f     acc0.0<1;1,0>:f   r128.0<1;1,0>:f  {Compacted}
        mov (8|M0)               r5.0<1>:hf    r4.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r137.0<1>:d   r5.0<1;1,0>:uw                   {F@1}
(W)     mov (4|M0)               r7.0<2>:d     r137.1<2;1,0>:d                  {I@1}
(W)     mov (4|M0)               r7.1<2>:d     r137.0<2;1,0>:d                 
        mov (8|M0)               r138.0<1>:f   r7.0<1;1,0>:f                    {Compacted,A@1}
(~f0.0) goto (8|M0)                          L10992                  L10992                
L10928:
        shl (8|M0)               r2.0<1>:d     r138.0<1;1,0>:d   16:w               {Compacted,F@1}
        shl (8|M0)               r3.0<1>:d     r104.0<1;1,0>:d   2:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.6<0;1,0>:d                    {A@1}
        or (8|M0)                r2.0<1>:d     r2.0<1;1,0>:d     r137.0<1;1,0>:d  {Compacted,I@3}
        add (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     128:w               {Compacted,I@3}
        send.ugm (8|M0)          null     r3      r2:1    a0.0        0x22000504           {ExBSO,A@1,$6} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L10992:
        join (8|M0)                          L17712                                
L11008:
        mul (8|M0)               r2.0<1>:f     r157.0<1;1,0>:f   -1.442695e+00:f               {$6.src}
        math.exp (8|M0)          r3.0<1>:f     r2.0<1;1,0>:f                    {@1,$7}
        add (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,$7.dst}
        math.inv (8|M0)          r3.0<1>:f     r3.0<1;1,0>:f                    {@1,$8}
        mul (8|M0)               acc0.0<1>:f   r157.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,$8.dst}
        mul (8|M0)               r4.0<1>:f     acc0.0<1;1,0>:f   r129.0<1;1,0>:f  {Compacted}
        mov (8|M0)               r5.0<1>:hf    r4.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r139.0<1>:d   r5.0<1;1,0>:uw                   {F@1}
(W)     mov (4|M0)               r7.0<2>:d     r139.1<2;1,0>:d                  {I@1}
(W)     mov (4|M0)               r7.1<2>:d     r139.0<2;1,0>:d                 
        mov (8|M0)               r164.0<1>:f   r7.0<1;1,0>:f                    {Compacted,A@1}
(~f0.0) goto (8|M0)                          L11232                  L11232                
L11168:
        shl (8|M0)               r2.0<1>:d     r164.0<1;1,0>:d   16:w               {Compacted,F@1}
        shl (8|M0)               r3.0<1>:d     r104.0<1;1,0>:d   2:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.6<0;1,0>:d                    {A@1}
        or (8|M0)                r2.0<1>:d     r2.0<1;1,0>:d     r139.0<1;1,0>:d  {Compacted,I@3}
        add (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     160:w               {Compacted,I@3}
        send.ugm (8|M0)          null     r3      r2:1    a0.0        0x22000504           {ExBSO,A@1,$9} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L11232:
        join (8|M0)                          L17712                                
L11248:
        mul (8|M0)               r2.0<1>:f     r158.0<1;1,0>:f   -1.442695e+00:f               {$9.src}
        math.exp (8|M0)          r3.0<1>:f     r2.0<1;1,0>:f                    {@1,$2}
        add (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,$2.dst}
        math.inv (8|M0)          r3.0<1>:f     r3.0<1;1,0>:f                    {@1,$1}
        mul (8|M0)               acc0.0<1>:f   r158.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,$1.dst}
        mul (8|M0)               r4.0<1>:f     acc0.0<1;1,0>:f   r130.0<1;1,0>:f  {Compacted}
        mov (8|M0)               r5.0<1>:hf    r4.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r165.0<1>:d   r5.0<1;1,0>:uw                   {F@1}
(W)     mov (4|M0)               r7.0<2>:d     r165.1<2;1,0>:d                  {I@1}
(W)     mov (4|M0)               r7.1<2>:d     r165.0<2;1,0>:d                 
        mov (8|M0)               r166.0<1>:f   r7.0<1;1,0>:f                    {Compacted,A@1}
(~f0.0) goto (8|M0)                          L11472                  L11472                
L11408:
        shl (8|M0)               r2.0<1>:d     r166.0<1;1,0>:d   16:w               {Compacted,F@1}
        shl (8|M0)               r3.0<1>:d     r104.0<1;1,0>:d   2:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.6<0;1,0>:d                    {A@1}
        or (8|M0)                r2.0<1>:d     r2.0<1;1,0>:d     r165.0<1;1,0>:d  {Compacted,I@3}
        add (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     192:w               {Compacted,I@3}
        send.ugm (8|M0)          null     r3      r2:1    a0.0        0x22000504           {ExBSO,A@1,$3} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L11472:
        join (8|M0)                          L17712                                
L11488:
        mul (8|M0)               r2.0<1>:f     r159.0<1;1,0>:f   -1.442695e+00:f               {$3.src}
        math.exp (8|M0)          r3.0<1>:f     r2.0<1;1,0>:f                    {@1,$4}
        add (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,$4.dst}
        math.inv (8|M0)          r3.0<1>:f     r3.0<1;1,0>:f                    {@1,$5}
        mul (8|M0)               acc0.0<1>:f   r159.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,$5.dst}
        mul (8|M0)               r4.0<1>:f     acc0.0<1;1,0>:f   r131.0<1;1,0>:f  {Compacted}
        mov (8|M0)               r5.0<1>:hf    r4.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r167.0<1>:d   r5.0<1;1,0>:uw                   {F@1}
(W)     mov (4|M0)               r7.0<2>:d     r167.1<2;1,0>:d                  {I@1}
(W)     mov (4|M0)               r7.1<2>:d     r167.0<2;1,0>:d                 
        mov (8|M0)               r168.0<1>:f   r7.0<1;1,0>:f                    {Compacted,A@1}
(~f0.0) goto (8|M0)                          L11712                  L11712                
L11648:
        shl (8|M0)               r2.0<1>:d     r168.0<1;1,0>:d   16:w               {Compacted,F@1}
        shl (8|M0)               r3.0<1>:d     r104.0<1;1,0>:d   2:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.6<0;1,0>:d                    {A@1}
        or (8|M0)                r2.0<1>:d     r2.0<1;1,0>:d     r167.0<1;1,0>:d  {Compacted,I@3}
        add (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     224:w               {Compacted,I@3}
        send.ugm (8|M0)          null     r3      r2:1    a0.0        0x22000504           {ExBSO,A@1,$6} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L11712:
        join (8|M0)                          L17712                                
L11728:
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r72.1<0;1,0>:d    1:w              
(f1.1)  goto (8|M0)                          L17712                  L17712                
L11760:
        mul (8|M0)               r4.0<1>:f     r108.0<1;1,0>:f   -1.442695e+00:f              
(W)     add3 (1|M0)              r2.0<1>:d     r71.4<0;0>:d      r72.0<0;0>:d      8:w               {$6.src}
        sync.nop                             null                             {Compacted,F@1}
        math.exp (8|M0)          r7.0<1>:f     r4.0<1;1,0>:f                    {$7}
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r77.14<0;1,0>:uw {Compacted,I@1}
(W)     mach (1|M0)              r3.0<1>:d     r2.0<0;1,0>:d     r77.7<0;1,0>:d   {Compacted}
        add (8|M0)               r7.0<1>:f     r7.0<1;1,0>:f     1.0:f               {Compacted,$7.dst}
        add (8|M0)               r169.0<1>:d   r3.0<0;1,0>:d     r103.0<1;1,0>:d  {Compacted,I@1}
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r7.0<1>:f     r7.0<1;1,0>:f                    {$8}
        mul (8|M0)               acc0.0<1>:f   r108.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,$8.dst}
        mul (8|M0)               r8.0<1>:f     acc0.0<1;1,0>:f   r92.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r5.0<1>:hf    r8.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r170.0<1>:d   r5.0<1;1,0>:uw                   {F@1}
(W)     mov (4|M0)               r9.0<2>:d     r170.1<2;1,0>:d                  {I@1}
(W)     mov (4|M0)               r9.1<2>:d     r170.0<2;1,0>:d                 
        mov (8|M0)               r171.0<1>:f   r9.0<1;1,0>:f                    {Compacted,A@1}
(~f0.0) goto (8|M0)                          L12032                  L12032                
L11976:
        shl (8|M0)               r2.0<1>:d     r171.0<1;1,0>:d   16:w               {Compacted,F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r6.6<0;1,0>:d                    {A@1}
        shl (8|M0)               r3.0<1>:d     r169.0<1;1,0>:d   2:w               {Compacted}
        or (8|M0)                r2.0<1>:d     r2.0<1;1,0>:d     r170.0<1;1,0>:d  {Compacted,I@3}
        send.ugm (8|M0)          null     r3      r2:1    a0.0        0x22000504           {ExBSO,A@1,$9} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L12032:
        join (8|M0)                          L17712                                
L12048:
        mul (8|M0)               r2.0<1>:f     r109.0<1;1,0>:f   -1.442695e+00:f               {$9.src}
        math.exp (8|M0)          r3.0<1>:f     r2.0<1;1,0>:f                    {@1,$2}
        add (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,$2.dst}
        math.inv (8|M0)          r3.0<1>:f     r3.0<1;1,0>:f                    {@1,$13}
        mul (8|M0)               acc0.0<1>:f   r109.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,$13.dst}
        mul (8|M0)               r4.0<1>:f     acc0.0<1;1,0>:f   r93.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r5.0<1>:hf    r4.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r172.0<1>:d   r5.0<1;1,0>:uw                   {F@1}
(W)     mov (4|M0)               r7.0<2>:d     r172.1<2;1,0>:d                  {I@1}
(W)     mov (4|M0)               r7.1<2>:d     r172.0<2;1,0>:d                 
        mov (8|M0)               r173.0<1>:f   r7.0<1;1,0>:f                    {Compacted,A@1}
(~f0.0) goto (8|M0)                          L12272                  L12272                
L12208:
        shl (8|M0)               r2.0<1>:d     r173.0<1;1,0>:d   16:w               {Compacted,F@1}
        shl (8|M0)               r3.0<1>:d     r169.0<1;1,0>:d   2:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.6<0;1,0>:d                    {A@1}
        or (8|M0)                r2.0<1>:d     r2.0<1;1,0>:d     r172.0<1;1,0>:d  {Compacted,I@3}
        add (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     32:w               {Compacted,I@3}
        send.ugm (8|M0)          null     r3      r2:1    a0.0        0x22000504           {ExBSO,A@1,$3} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L12272:
        join (8|M0)                          L17712                                
L12288:
        mul (8|M0)               r2.0<1>:f     r110.0<1;1,0>:f   -1.442695e+00:f               {$3.src}
        math.exp (8|M0)          r3.0<1>:f     r2.0<1;1,0>:f                    {@1,$4}
        add (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,$4.dst}
        math.inv (8|M0)          r3.0<1>:f     r3.0<1;1,0>:f                    {@1,$5}
        mul (8|M0)               acc0.0<1>:f   r110.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,$5.dst}
        mul (8|M0)               r4.0<1>:f     acc0.0<1;1,0>:f   r94.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r5.0<1>:hf    r4.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r174.0<1>:d   r5.0<1;1,0>:uw                   {F@1}
(W)     mov (4|M0)               r7.0<2>:d     r174.1<2;1,0>:d                  {I@1}
(W)     mov (4|M0)               r7.1<2>:d     r174.0<2;1,0>:d                 
        mov (8|M0)               r175.0<1>:f   r7.0<1;1,0>:f                    {Compacted,A@1}
(~f0.0) goto (8|M0)                          L12512                  L12512                
L12448:
        shl (8|M0)               r2.0<1>:d     r175.0<1;1,0>:d   16:w               {Compacted,F@1}
        shl (8|M0)               r3.0<1>:d     r169.0<1;1,0>:d   2:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.6<0;1,0>:d                    {A@1}
        or (8|M0)                r2.0<1>:d     r2.0<1;1,0>:d     r174.0<1;1,0>:d  {Compacted,I@3}
        add (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     64:w               {Compacted,I@3}
        send.ugm (8|M0)          null     r3      r2:1    a0.0        0x22000504           {ExBSO,A@1,$6} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L12512:
        join (8|M0)                          L17712                                
L12528:
        mul (8|M0)               r2.0<1>:f     r111.0<1;1,0>:f   -1.442695e+00:f               {$6.src}
        math.exp (8|M0)          r3.0<1>:f     r2.0<1;1,0>:f                    {@1,$7}
        add (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,$7.dst}
        math.inv (8|M0)          r3.0<1>:f     r3.0<1;1,0>:f                    {@1,$8}
        mul (8|M0)               acc0.0<1>:f   r111.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,$8.dst}
        mul (8|M0)               r4.0<1>:f     acc0.0<1;1,0>:f   r95.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r5.0<1>:hf    r4.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r176.0<1>:d   r5.0<1;1,0>:uw                   {F@1}
(W)     mov (4|M0)               r7.0<2>:d     r176.1<2;1,0>:d                  {I@1}
(W)     mov (4|M0)               r7.1<2>:d     r176.0<2;1,0>:d                 
        mov (8|M0)               r177.0<1>:f   r7.0<1;1,0>:f                    {Compacted,A@1}
(~f0.0) goto (8|M0)                          L12752                  L12752                
L12688:
        shl (8|M0)               r2.0<1>:d     r177.0<1;1,0>:d   16:w               {Compacted,F@1}
        shl (8|M0)               r3.0<1>:d     r169.0<1;1,0>:d   2:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.6<0;1,0>:d                    {A@1}
        or (8|M0)                r2.0<1>:d     r2.0<1;1,0>:d     r176.0<1;1,0>:d  {Compacted,I@3}
        add (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     96:w               {Compacted,I@3}
        send.ugm (8|M0)          null     r3      r2:1    a0.0        0x22000504           {ExBSO,A@1,$9} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L12752:
        join (8|M0)                          L17712                                
L12768:
        mul (8|M0)               r2.0<1>:f     r112.0<1;1,0>:f   -1.442695e+00:f               {$9.src}
        math.exp (8|M0)          r3.0<1>:f     r2.0<1;1,0>:f                    {@1,$2}
        add (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,$2.dst}
        math.inv (8|M0)          r3.0<1>:f     r3.0<1;1,0>:f                    {@1,$11}
        mul (8|M0)               acc0.0<1>:f   r112.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,$11.dst}
        mul (8|M0)               r4.0<1>:f     acc0.0<1;1,0>:f   r96.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r5.0<1>:hf    r4.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r178.0<1>:d   r5.0<1;1,0>:uw                   {F@1}
(W)     mov (4|M0)               r7.0<2>:d     r178.1<2;1,0>:d                  {I@1}
(W)     mov (4|M0)               r7.1<2>:d     r178.0<2;1,0>:d                 
        mov (8|M0)               r179.0<1>:f   r7.0<1;1,0>:f                    {Compacted,A@1}
(~f0.0) goto (8|M0)                          L12992                  L12992                
L12928:
        shl (8|M0)               r2.0<1>:d     r179.0<1;1,0>:d   16:w               {Compacted,F@1}
        shl (8|M0)               r3.0<1>:d     r169.0<1;1,0>:d   2:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.6<0;1,0>:d                    {A@1}
        or (8|M0)                r2.0<1>:d     r2.0<1;1,0>:d     r178.0<1;1,0>:d  {Compacted,I@3}
        add (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     128:w               {Compacted,I@3}
        send.ugm (8|M0)          null     r3      r2:1    a0.0        0x22000504           {ExBSO,A@1,$3} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L12992:
        join (8|M0)                          L17712                                
L13008:
        mul (8|M0)               r2.0<1>:f     r113.0<1;1,0>:f   -1.442695e+00:f               {$3.src}
        math.exp (8|M0)          r3.0<1>:f     r2.0<1;1,0>:f                    {@1,$4}
        add (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,$4.dst}
        math.inv (8|M0)          r3.0<1>:f     r3.0<1;1,0>:f                    {@1,$5}
        mul (8|M0)               acc0.0<1>:f   r113.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,$5.dst}
        mul (8|M0)               r4.0<1>:f     acc0.0<1;1,0>:f   r97.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r5.0<1>:hf    r4.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r180.0<1>:d   r5.0<1;1,0>:uw                   {F@1}
(W)     mov (4|M0)               r7.0<2>:d     r180.1<2;1,0>:d                  {I@1}
(W)     mov (4|M0)               r7.1<2>:d     r180.0<2;1,0>:d                 
        mov (8|M0)               r181.0<1>:f   r7.0<1;1,0>:f                    {Compacted,A@1}
(~f0.0) goto (8|M0)                          L13232                  L13232                
L13168:
        shl (8|M0)               r2.0<1>:d     r181.0<1;1,0>:d   16:w               {Compacted,F@1}
        shl (8|M0)               r3.0<1>:d     r169.0<1;1,0>:d   2:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.6<0;1,0>:d                    {A@1}
        or (8|M0)                r2.0<1>:d     r2.0<1;1,0>:d     r180.0<1;1,0>:d  {Compacted,I@3}
        add (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     160:w               {Compacted,I@3}
        send.ugm (8|M0)          null     r3      r2:1    a0.0        0x22000504           {ExBSO,A@1,$6} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L13232:
        join (8|M0)                          L17712                                
L13248:
        mul (8|M0)               r2.0<1>:f     r114.0<1;1,0>:f   -1.442695e+00:f               {$6.src}
        math.exp (8|M0)          r3.0<1>:f     r2.0<1;1,0>:f                    {@1,$7}
        add (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,$7.dst}
        math.inv (8|M0)          r3.0<1>:f     r3.0<1;1,0>:f                    {@1,$8}
        mul (8|M0)               acc0.0<1>:f   r114.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,$8.dst}
        mul (8|M0)               r4.0<1>:f     acc0.0<1;1,0>:f   r98.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r5.0<1>:hf    r4.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r182.0<1>:d   r5.0<1;1,0>:uw                   {F@1}
(W)     mov (4|M0)               r7.0<2>:d     r182.1<2;1,0>:d                  {I@1}
(W)     mov (4|M0)               r7.1<2>:d     r182.0<2;1,0>:d                 
        mov (8|M0)               r183.0<1>:f   r7.0<1;1,0>:f                    {Compacted,A@1}
(~f0.0) goto (8|M0)                          L13472                  L13472                
L13408:
        shl (8|M0)               r2.0<1>:d     r183.0<1;1,0>:d   16:w               {Compacted,F@1}
        shl (8|M0)               r3.0<1>:d     r169.0<1;1,0>:d   2:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.6<0;1,0>:d                    {A@1}
        or (8|M0)                r2.0<1>:d     r2.0<1;1,0>:d     r182.0<1;1,0>:d  {Compacted,I@3}
        add (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     192:w               {Compacted,I@3}
        send.ugm (8|M0)          null     r3      r2:1    a0.0        0x22000504           {ExBSO,A@1,$9} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L13472:
        join (8|M0)                          L17712                                
L13488:
        mul (8|M0)               r2.0<1>:f     r115.0<1;1,0>:f   -1.442695e+00:f               {$9.src}
        math.exp (8|M0)          r3.0<1>:f     r2.0<1;1,0>:f                    {@1,$2}
        add (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,$2.dst}
        math.inv (8|M0)          r3.0<1>:f     r3.0<1;1,0>:f                    {@1,$10}
        mul (8|M0)               acc0.0<1>:f   r115.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,$10.dst}
        mul (8|M0)               r4.0<1>:f     acc0.0<1;1,0>:f   r99.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r5.0<1>:hf    r4.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r184.0<1>:d   r5.0<1;1,0>:uw                   {F@1}
(W)     mov (4|M0)               r7.0<2>:d     r184.1<2;1,0>:d                  {I@1}
(W)     mov (4|M0)               r7.1<2>:d     r184.0<2;1,0>:d                 
        mov (8|M0)               r185.0<1>:f   r7.0<1;1,0>:f                    {Compacted,A@1}
(~f0.0) goto (8|M0)                          L13712                  L13712                
L13648:
        shl (8|M0)               r2.0<1>:d     r185.0<1;1,0>:d   16:w               {Compacted,F@1}
        shl (8|M0)               r3.0<1>:d     r169.0<1;1,0>:d   2:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.6<0;1,0>:d                    {A@1}
        or (8|M0)                r2.0<1>:d     r2.0<1;1,0>:d     r184.0<1;1,0>:d  {Compacted,I@3}
        add (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     224:w               {Compacted,I@3}
        send.ugm (8|M0)          null     r3      r2:1    a0.0        0x22000504           {ExBSO,A@1,$3} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L13712:
        join (8|M0)                          L17712                                
L13728:
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r71.7<0;1,0>:ud   0x17:uw             
(~f1.0) goto (8|M0)                          L17712                  L17712                
L13760:
        mul (8|M0)               r4.0<1>:f     r116.0<1;1,0>:f   -1.442695e+00:f              
(W)     add3 (1|M0)              r2.0<1>:d     r71.4<0;0>:d      r72.0<0;0>:d      16:w               {$3.src}
        sync.nop                             null                             {Compacted,F@1}
        math.exp (8|M0)          r7.0<1>:f     r4.0<1;1,0>:f                    {$4}
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r77.14<0;1,0>:uw {Compacted,I@1}
(W)     mach (1|M0)              r3.0<1>:d     r2.0<0;1,0>:d     r77.7<0;1,0>:d   {Compacted}
        add (8|M0)               r7.0<1>:f     r7.0<1;1,0>:f     1.0:f               {Compacted,$4.dst}
        add (8|M0)               r186.0<1>:d   r3.0<0;1,0>:d     r103.0<1;1,0>:d  {Compacted,I@1}
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r7.0<1>:f     r7.0<1;1,0>:f                    {$5}
        mul (8|M0)               acc0.0<1>:f   r116.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,$5.dst}
        mul (8|M0)               r8.0<1>:f     acc0.0<1;1,0>:f   r188.0<1;1,0>:f  {Compacted}
        mov (8|M0)               r5.0<1>:hf    r8.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r187.0<1>:d   r5.0<1;1,0>:uw                   {F@1}
(W)     mov (4|M0)               r9.0<2>:d     r187.1<2;1,0>:d                  {I@1}
(W)     mov (4|M0)               r9.1<2>:d     r187.0<2;1,0>:d                 
        mov (8|M0)               r196.0<1>:f   r9.0<1;1,0>:f                    {Compacted,A@1}
(~f0.0) goto (8|M0)                          L14032                  L14032                
L13976:
        shl (8|M0)               r2.0<1>:d     r196.0<1;1,0>:d   16:w               {Compacted,F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r6.6<0;1,0>:d                    {A@1}
        shl (8|M0)               r3.0<1>:d     r186.0<1;1,0>:d   2:w               {Compacted}
        or (8|M0)                r2.0<1>:d     r2.0<1;1,0>:d     r187.0<1;1,0>:d  {Compacted,I@3}
        send.ugm (8|M0)          null     r3      r2:1    a0.0        0x22000504           {ExBSO,A@1,$6} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L14032:
        join (8|M0)                          L17712                                
L14048:
        mul (8|M0)               r2.0<1>:f     r117.0<1;1,0>:f   -1.442695e+00:f               {$6.src}
        math.exp (8|M0)          r3.0<1>:f     r2.0<1;1,0>:f                    {@1,$7}
        add (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,$7.dst}
        math.inv (8|M0)          r3.0<1>:f     r3.0<1;1,0>:f                    {@1,$8}
        mul (8|M0)               acc0.0<1>:f   r117.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,$8.dst}
        mul (8|M0)               r4.0<1>:f     acc0.0<1;1,0>:f   r189.0<1;1,0>:f  {Compacted}
        mov (8|M0)               r5.0<1>:hf    r4.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r197.0<1>:d   r5.0<1;1,0>:uw                   {F@1}
(W)     mov (4|M0)               r7.0<2>:d     r197.1<2;1,0>:d                  {I@1}
(W)     mov (4|M0)               r7.1<2>:d     r197.0<2;1,0>:d                 
        mov (8|M0)               r198.0<1>:f   r7.0<1;1,0>:f                    {Compacted,A@1}
(~f0.0) goto (8|M0)                          L14272                  L14272                
L14208:
        shl (8|M0)               r2.0<1>:d     r198.0<1;1,0>:d   16:w               {Compacted,F@1}
        shl (8|M0)               r3.0<1>:d     r186.0<1;1,0>:d   2:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.6<0;1,0>:d                    {A@1}
        or (8|M0)                r2.0<1>:d     r2.0<1;1,0>:d     r197.0<1;1,0>:d  {Compacted,I@3}
        add (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     32:w               {Compacted,I@3}
        send.ugm (8|M0)          null     r3      r2:1    a0.0        0x22000504           {ExBSO,A@1,$9} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L14272:
        join (8|M0)                          L17712                                
L14288:
        mul (8|M0)               r2.0<1>:f     r118.0<1;1,0>:f   -1.442695e+00:f               {$9.src}
        math.exp (8|M0)          r3.0<1>:f     r2.0<1;1,0>:f                    {@1,$2}
        add (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,$2.dst}
        math.inv (8|M0)          r3.0<1>:f     r3.0<1;1,0>:f                    {@1,$12}
        mul (8|M0)               acc0.0<1>:f   r118.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,$12.dst}
        mul (8|M0)               r4.0<1>:f     acc0.0<1;1,0>:f   r190.0<1;1,0>:f  {Compacted}
        mov (8|M0)               r5.0<1>:hf    r4.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r199.0<1>:d   r5.0<1;1,0>:uw                   {F@1}
(W)     mov (4|M0)               r7.0<2>:d     r199.1<2;1,0>:d                  {I@1}
(W)     mov (4|M0)               r7.1<2>:d     r199.0<2;1,0>:d                 
        mov (8|M0)               r200.0<1>:f   r7.0<1;1,0>:f                    {Compacted,A@1}
(~f0.0) goto (8|M0)                          L14512                  L14512                
L14448:
        shl (8|M0)               r2.0<1>:d     r200.0<1;1,0>:d   16:w               {Compacted,F@1}
        shl (8|M0)               r3.0<1>:d     r186.0<1;1,0>:d   2:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.6<0;1,0>:d                    {A@1}
        or (8|M0)                r2.0<1>:d     r2.0<1;1,0>:d     r199.0<1;1,0>:d  {Compacted,I@3}
        add (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     64:w               {Compacted,I@3}
        send.ugm (8|M0)          null     r3      r2:1    a0.0        0x22000504           {ExBSO,A@1,$3} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L14512:
        join (8|M0)                          L17712                                
L14528:
        mul (8|M0)               r2.0<1>:f     r119.0<1;1,0>:f   -1.442695e+00:f               {$3.src}
        math.exp (8|M0)          r3.0<1>:f     r2.0<1;1,0>:f                    {@1,$4}
        add (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,$4.dst}
        math.inv (8|M0)          r3.0<1>:f     r3.0<1;1,0>:f                    {@1,$5}
        mul (8|M0)               acc0.0<1>:f   r119.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,$5.dst}
        mul (8|M0)               r4.0<1>:f     acc0.0<1;1,0>:f   r191.0<1;1,0>:f  {Compacted}
        mov (8|M0)               r5.0<1>:hf    r4.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r201.0<1>:d   r5.0<1;1,0>:uw                   {F@1}
(W)     mov (4|M0)               r7.0<2>:d     r201.1<2;1,0>:d                  {I@1}
(W)     mov (4|M0)               r7.1<2>:d     r201.0<2;1,0>:d                 
        mov (8|M0)               r202.0<1>:f   r7.0<1;1,0>:f                    {Compacted,A@1}
(~f0.0) goto (8|M0)                          L14752                  L14752                
L14688:
        shl (8|M0)               r2.0<1>:d     r202.0<1;1,0>:d   16:w               {Compacted,F@1}
        shl (8|M0)               r3.0<1>:d     r186.0<1;1,0>:d   2:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.6<0;1,0>:d                    {A@1}
        or (8|M0)                r2.0<1>:d     r2.0<1;1,0>:d     r201.0<1;1,0>:d  {Compacted,I@3}
        add (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     96:w               {Compacted,I@3}
        send.ugm (8|M0)          null     r3      r2:1    a0.0        0x22000504           {ExBSO,A@1,$6} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L14752:
        join (8|M0)                          L17712                                
L14768:
        mul (8|M0)               r2.0<1>:f     r120.0<1;1,0>:f   -1.442695e+00:f               {$6.src}
        math.exp (8|M0)          r3.0<1>:f     r2.0<1;1,0>:f                    {@1,$7}
        add (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,$7.dst}
        math.inv (8|M0)          r3.0<1>:f     r3.0<1;1,0>:f                    {@1,$8}
        mul (8|M0)               acc0.0<1>:f   r120.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,$8.dst}
        mul (8|M0)               r4.0<1>:f     acc0.0<1;1,0>:f   r192.0<1;1,0>:f  {Compacted}
        mov (8|M0)               r5.0<1>:hf    r4.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r203.0<1>:d   r5.0<1;1,0>:uw                   {F@1}
(W)     mov (4|M0)               r7.0<2>:d     r203.1<2;1,0>:d                  {I@1}
(W)     mov (4|M0)               r7.1<2>:d     r203.0<2;1,0>:d                 
        mov (8|M0)               r204.0<1>:f   r7.0<1;1,0>:f                    {Compacted,A@1}
(~f0.0) goto (8|M0)                          L14992                  L14992                
L14928:
        shl (8|M0)               r2.0<1>:d     r204.0<1;1,0>:d   16:w               {Compacted,F@1}
        shl (8|M0)               r3.0<1>:d     r186.0<1;1,0>:d   2:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.6<0;1,0>:d                    {A@1}
        or (8|M0)                r2.0<1>:d     r2.0<1;1,0>:d     r203.0<1;1,0>:d  {Compacted,I@3}
        add (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     128:w               {Compacted,I@3}
        send.ugm (8|M0)          null     r3      r2:1    a0.0        0x22000504           {ExBSO,A@1,$9} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L14992:
        join (8|M0)                          L17712                                
L15008:
        mul (8|M0)               r2.0<1>:f     r121.0<1;1,0>:f   -1.442695e+00:f               {$9.src}
        math.exp (8|M0)          r3.0<1>:f     r2.0<1;1,0>:f                    {@1,$2}
        add (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,$2.dst}
        math.inv (8|M0)          r3.0<1>:f     r3.0<1;1,0>:f                    {@1,$14}
        mul (8|M0)               acc0.0<1>:f   r121.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,$14.dst}
        mul (8|M0)               r4.0<1>:f     acc0.0<1;1,0>:f   r193.0<1;1,0>:f  {Compacted}
        mov (8|M0)               r5.0<1>:hf    r4.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r205.0<1>:d   r5.0<1;1,0>:uw                   {F@1}
(W)     mov (4|M0)               r7.0<2>:d     r205.1<2;1,0>:d                  {I@1}
(W)     mov (4|M0)               r7.1<2>:d     r205.0<2;1,0>:d                 
        mov (8|M0)               r206.0<1>:f   r7.0<1;1,0>:f                    {Compacted,A@1}
(~f0.0) goto (8|M0)                          L15232                  L15232                
L15168:
        shl (8|M0)               r2.0<1>:d     r206.0<1;1,0>:d   16:w               {Compacted,F@1}
        shl (8|M0)               r3.0<1>:d     r186.0<1;1,0>:d   2:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.6<0;1,0>:d                    {A@1}
        or (8|M0)                r2.0<1>:d     r2.0<1;1,0>:d     r205.0<1;1,0>:d  {Compacted,I@3}
        add (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     160:w               {Compacted,I@3}
        send.ugm (8|M0)          null     r3      r2:1    a0.0        0x22000504           {ExBSO,A@1,$3} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L15232:
        join (8|M0)                          L17712                                
L15248:
        mul (8|M0)               r2.0<1>:f     r122.0<1;1,0>:f   -1.442695e+00:f               {$3.src}
        math.exp (8|M0)          r3.0<1>:f     r2.0<1;1,0>:f                    {@1,$4}
        add (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,$4.dst}
        math.inv (8|M0)          r3.0<1>:f     r3.0<1;1,0>:f                    {@1,$5}
        mul (8|M0)               acc0.0<1>:f   r122.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,$5.dst}
        mul (8|M0)               r4.0<1>:f     acc0.0<1;1,0>:f   r194.0<1;1,0>:f  {Compacted}
        mov (8|M0)               r5.0<1>:hf    r4.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r207.0<1>:d   r5.0<1;1,0>:uw                   {F@1}
(W)     mov (4|M0)               r7.0<2>:d     r207.1<2;1,0>:d                  {I@1}
(W)     mov (4|M0)               r7.1<2>:d     r207.0<2;1,0>:d                 
        mov (8|M0)               r208.0<1>:f   r7.0<1;1,0>:f                    {Compacted,A@1}
(~f0.0) goto (8|M0)                          L15472                  L15472                
L15408:
        shl (8|M0)               r2.0<1>:d     r208.0<1;1,0>:d   16:w               {Compacted,F@1}
        shl (8|M0)               r3.0<1>:d     r186.0<1;1,0>:d   2:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.6<0;1,0>:d                    {A@1}
        or (8|M0)                r2.0<1>:d     r2.0<1;1,0>:d     r207.0<1;1,0>:d  {Compacted,I@3}
        add (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     192:w               {Compacted,I@3}
        send.ugm (8|M0)          null     r3      r2:1    a0.0        0x22000504           {ExBSO,A@1,$6} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L15472:
        join (8|M0)                          L17712                                
L15488:
        mul (8|M0)               r2.0<1>:f     r123.0<1;1,0>:f   -1.442695e+00:f               {$6.src}
        math.exp (8|M0)          r3.0<1>:f     r2.0<1;1,0>:f                    {@1,$7}
        add (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,$7.dst}
        math.inv (8|M0)          r3.0<1>:f     r3.0<1;1,0>:f                    {@1,$8}
        mul (8|M0)               acc0.0<1>:f   r123.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,$8.dst}
        mul (8|M0)               r4.0<1>:f     acc0.0<1;1,0>:f   r195.0<1;1,0>:f  {Compacted}
        mov (8|M0)               r5.0<1>:hf    r4.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r209.0<1>:d   r5.0<1;1,0>:uw                   {F@1}
(W)     mov (4|M0)               r7.0<2>:d     r209.1<2;1,0>:d                  {I@1}
(W)     mov (4|M0)               r7.1<2>:d     r209.0<2;1,0>:d                 
        mov (8|M0)               r210.0<1>:f   r7.0<1;1,0>:f                    {Compacted,A@1}
(~f0.0) goto (8|M0)                          L15712                  L15712                
L15648:
        shl (8|M0)               r2.0<1>:d     r210.0<1;1,0>:d   16:w               {Compacted,F@1}
        shl (8|M0)               r3.0<1>:d     r186.0<1;1,0>:d   2:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.6<0;1,0>:d                    {A@1}
        or (8|M0)                r2.0<1>:d     r2.0<1;1,0>:d     r209.0<1;1,0>:d  {Compacted,I@3}
        add (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     224:w               {Compacted,I@3}
        send.ugm (8|M0)          null     r3      r2:1    a0.0        0x22000504           {ExBSO,A@1,$9} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L15712:
        join (8|M0)                          L17712                                
L15728:
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r71.7<0;1,0>:ud   0x1F:uw             
(~f0.1) goto (8|M0)                          L17712                  L17712                
L15760:
        mul (8|M0)               r4.0<1>:f     r140.0<1;1,0>:f   -1.442695e+00:f              
(W)     add3 (1|M0)              r2.0<1>:d     r71.4<0;0>:d      r72.0<0;0>:d      24:w               {$9.src}
        sync.nop                             null                             {Compacted,F@1}
        math.exp (8|M0)          r7.0<1>:f     r4.0<1;1,0>:f                    {$2}
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r77.14<0;1,0>:uw {Compacted,I@1}
(W)     mach (1|M0)              r3.0<1>:d     r2.0<0;1,0>:d     r77.7<0;1,0>:d   {Compacted}
        add (8|M0)               r7.0<1>:f     r7.0<1;1,0>:f     1.0:f               {Compacted,$2.dst}
        add (8|M0)               r211.0<1>:d   r3.0<0;1,0>:d     r103.0<1;1,0>:d  {Compacted,I@1}
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r7.0<1>:f     r7.0<1;1,0>:f                    {$15}
        mul (8|M0)               acc0.0<1>:f   r140.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,$15.dst}
        mul (8|M0)               r8.0<1>:f     acc0.0<1;1,0>:f   r220.0<1;1,0>:f  {Compacted}
        mov (8|M0)               r5.0<1>:hf    r8.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r212.0<1>:d   r5.0<1;1,0>:uw                   {F@1}
(W)     mov (4|M0)               r9.0<2>:d     r212.1<2;1,0>:d                  {I@1}
(W)     mov (4|M0)               r9.1<2>:d     r212.0<2;1,0>:d                 
        mov (8|M0)               r213.0<1>:f   r9.0<1;1,0>:f                    {Compacted,A@1}
(~f0.0) goto (8|M0)                          L16032                  L16032                
L15976:
        shl (8|M0)               r2.0<1>:d     r213.0<1;1,0>:d   16:w               {Compacted,F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r6.6<0;1,0>:d                    {A@1}
        shl (8|M0)               r3.0<1>:d     r211.0<1;1,0>:d   2:w               {Compacted}
        or (8|M0)                r2.0<1>:d     r2.0<1;1,0>:d     r212.0<1;1,0>:d  {Compacted,I@3}
        send.ugm (8|M0)          null     r3      r2:1    a0.0        0x22000504           {ExBSO,A@1,$3} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L16032:
        join (8|M0)                          L17712                                
L16048:
        mul (8|M0)               r2.0<1>:f     r141.0<1;1,0>:f   -1.442695e+00:f               {$3.src}
        math.exp (8|M0)          r3.0<1>:f     r2.0<1;1,0>:f                    {@1,$4}
        add (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,$4.dst}
        math.inv (8|M0)          r3.0<1>:f     r3.0<1;1,0>:f                    {@1,$5}
        mul (8|M0)               acc0.0<1>:f   r141.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,$5.dst}
        mul (8|M0)               r4.0<1>:f     acc0.0<1;1,0>:f   r221.0<1;1,0>:f  {Compacted}
        mov (8|M0)               r5.0<1>:hf    r4.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r214.0<1>:d   r5.0<1;1,0>:uw                   {F@1}
(W)     mov (4|M0)               r7.0<2>:d     r214.1<2;1,0>:d                  {I@1}
(W)     mov (4|M0)               r7.1<2>:d     r214.0<2;1,0>:d                 
        mov (8|M0)               r215.0<1>:f   r7.0<1;1,0>:f                    {Compacted,A@1}
(~f0.0) goto (8|M0)                          L16272                  L16272                
L16208:
        shl (8|M0)               r2.0<1>:d     r215.0<1;1,0>:d   16:w               {Compacted,F@1}
        shl (8|M0)               r3.0<1>:d     r211.0<1;1,0>:d   2:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.6<0;1,0>:d                    {A@1}
        or (8|M0)                r2.0<1>:d     r2.0<1;1,0>:d     r214.0<1;1,0>:d  {Compacted,I@3}
        add (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     32:w               {Compacted,I@3}
        send.ugm (8|M0)          null     r3      r2:1    a0.0        0x22000504           {ExBSO,A@1,$6} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L16272:
        join (8|M0)                          L17712                                
L16288:
        mul (8|M0)               r2.0<1>:f     r142.0<1;1,0>:f   -1.442695e+00:f               {$6.src}
        math.exp (8|M0)          r3.0<1>:f     r2.0<1;1,0>:f                    {@1,$7}
        add (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,$7.dst}
        math.inv (8|M0)          r3.0<1>:f     r3.0<1;1,0>:f                    {@1,$8}
        mul (8|M0)               acc0.0<1>:f   r142.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,$8.dst}
        mul (8|M0)               r4.0<1>:f     acc0.0<1;1,0>:f   r222.0<1;1,0>:f  {Compacted}
        mov (8|M0)               r5.0<1>:hf    r4.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r216.0<1>:d   r5.0<1;1,0>:uw                   {F@1}
(W)     mov (4|M0)               r7.0<2>:d     r216.1<2;1,0>:d                  {I@1}
(W)     mov (4|M0)               r7.1<2>:d     r216.0<2;1,0>:d                 
        mov (8|M0)               r217.0<1>:f   r7.0<1;1,0>:f                    {Compacted,A@1}
(~f0.0) goto (8|M0)                          L16512                  L16512                
L16448:
        shl (8|M0)               r2.0<1>:d     r217.0<1;1,0>:d   16:w               {Compacted,F@1}
        shl (8|M0)               r3.0<1>:d     r211.0<1;1,0>:d   2:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.6<0;1,0>:d                    {A@1}
        or (8|M0)                r2.0<1>:d     r2.0<1;1,0>:d     r216.0<1;1,0>:d  {Compacted,I@3}
        add (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     64:w               {Compacted,I@3}
        send.ugm (8|M0)          null     r3      r2:1    a0.0        0x22000504           {ExBSO,A@1,$9} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L16512:
        join (8|M0)                          L17712                                
L16528:
        mul (8|M0)               r2.0<1>:f     r143.0<1;1,0>:f   -1.442695e+00:f               {$9.src}
        math.exp (8|M0)          r3.0<1>:f     r2.0<1;1,0>:f                    {@1,$2}
        add (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,$2.dst}
        math.inv (8|M0)          r3.0<1>:f     r3.0<1;1,0>:f                    {@1,$0}
        mul (8|M0)               acc0.0<1>:f   r143.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,$0.dst}
        mul (8|M0)               r4.0<1>:f     acc0.0<1;1,0>:f   r223.0<1;1,0>:f  {Compacted}
        mov (8|M0)               r5.0<1>:hf    r4.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r218.0<1>:d   r5.0<1;1,0>:uw                   {F@1}
(W)     mov (4|M0)               r7.0<2>:d     r218.1<2;1,0>:d                  {I@1}
(W)     mov (4|M0)               r7.1<2>:d     r218.0<2;1,0>:d                 
        mov (8|M0)               r219.0<1>:f   r7.0<1;1,0>:f                    {Compacted,A@1}
(~f0.0) goto (8|M0)                          L16752                  L16752                
L16688:
        shl (8|M0)               r2.0<1>:d     r219.0<1;1,0>:d   16:w               {Compacted,F@1}
        shl (8|M0)               r3.0<1>:d     r211.0<1;1,0>:d   2:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.6<0;1,0>:d                    {A@1}
        or (8|M0)                r2.0<1>:d     r2.0<1;1,0>:d     r218.0<1;1,0>:d  {Compacted,I@3}
        add (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     96:w               {Compacted,I@3}
        send.ugm (8|M0)          null     r3      r2:1    a0.0        0x22000504           {ExBSO,A@1,$3} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L16752:
        join (8|M0)                          L17712                                
L16768:
        mul (8|M0)               r2.0<1>:f     r144.0<1;1,0>:f   -1.442695e+00:f               {$3.src}
        math.exp (8|M0)          r3.0<1>:f     r2.0<1;1,0>:f                    {@1,$4}
        add (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,$4.dst}
        math.inv (8|M0)          r3.0<1>:f     r3.0<1;1,0>:f                    {@1,$5}
        mul (8|M0)               acc0.0<1>:f   r144.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,$5.dst}
        mul (8|M0)               r4.0<1>:f     acc0.0<1;1,0>:f   r224.0<1;1,0>:f  {Compacted}
        mov (8|M0)               r5.0<1>:hf    r4.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r228.0<1>:d   r5.0<1;1,0>:uw                   {F@1}
(W)     mov (4|M0)               r7.0<2>:d     r228.1<2;1,0>:d                  {I@1}
(W)     mov (4|M0)               r7.1<2>:d     r228.0<2;1,0>:d                 
        mov (8|M0)               r229.0<1>:f   r7.0<1;1,0>:f                    {Compacted,A@1}
(~f0.0) goto (8|M0)                          L16992                  L16992                
L16928:
        shl (8|M0)               r2.0<1>:d     r229.0<1;1,0>:d   16:w               {Compacted,F@1}
        shl (8|M0)               r3.0<1>:d     r211.0<1;1,0>:d   2:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.6<0;1,0>:d                    {A@1}
        or (8|M0)                r2.0<1>:d     r2.0<1;1,0>:d     r228.0<1;1,0>:d  {Compacted,I@3}
        add (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     128:w               {Compacted,I@3}
        send.ugm (8|M0)          null     r3      r2:1    a0.0        0x22000504           {ExBSO,A@1,$6} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L16992:
        join (8|M0)                          L17712                                
L17008:
        mul (8|M0)               r2.0<1>:f     r145.0<1;1,0>:f   -1.442695e+00:f               {$6.src}
        math.exp (8|M0)          r3.0<1>:f     r2.0<1;1,0>:f                    {@1,$7}
        add (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,$7.dst}
        math.inv (8|M0)          r3.0<1>:f     r3.0<1;1,0>:f                    {@1,$8}
        mul (8|M0)               acc0.0<1>:f   r145.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,$8.dst}
        mul (8|M0)               r4.0<1>:f     acc0.0<1;1,0>:f   r225.0<1;1,0>:f  {Compacted}
        mov (8|M0)               r5.0<1>:hf    r4.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r230.0<1>:d   r5.0<1;1,0>:uw                   {F@1}
(W)     mov (4|M0)               r7.0<2>:d     r230.1<2;1,0>:d                  {I@1}
(W)     mov (4|M0)               r7.1<2>:d     r230.0<2;1,0>:d                 
        mov (8|M0)               r231.0<1>:f   r7.0<1;1,0>:f                    {Compacted,A@1}
(~f0.0) goto (8|M0)                          L17232                  L17232                
L17168:
        shl (8|M0)               r2.0<1>:d     r231.0<1;1,0>:d   16:w               {Compacted,F@1}
        shl (8|M0)               r3.0<1>:d     r211.0<1;1,0>:d   2:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.6<0;1,0>:d                    {A@1}
        or (8|M0)                r2.0<1>:d     r2.0<1;1,0>:d     r230.0<1;1,0>:d  {Compacted,I@3}
        add (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     160:w               {Compacted,I@3}
        send.ugm (8|M0)          null     r3      r2:1    a0.0        0x22000504           {ExBSO,A@1,$9} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L17232:
        join (8|M0)                          L17712                                
L17248:
        mul (8|M0)               r2.0<1>:f     r146.0<1;1,0>:f   -1.442695e+00:f               {$9.src}
        math.exp (8|M0)          r3.0<1>:f     r2.0<1;1,0>:f                    {@1,$2}
        add (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,$2.dst}
        math.inv (8|M0)          r3.0<1>:f     r3.0<1;1,0>:f                    {@1,$1}
        mul (8|M0)               acc0.0<1>:f   r146.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,$1.dst}
        mul (8|M0)               r4.0<1>:f     acc0.0<1;1,0>:f   r226.0<1;1,0>:f  {Compacted}
        mov (8|M0)               r5.0<1>:hf    r4.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r232.0<1>:d   r5.0<1;1,0>:uw                   {F@1}
(W)     mov (4|M0)               r7.0<2>:d     r232.1<2;1,0>:d                  {I@1}
(W)     mov (4|M0)               r7.1<2>:d     r232.0<2;1,0>:d                 
        mov (8|M0)               r233.0<1>:f   r7.0<1;1,0>:f                    {Compacted,A@1}
(~f0.0) goto (8|M0)                          L17472                  L17472                
L17408:
        shl (8|M0)               r2.0<1>:d     r233.0<1;1,0>:d   16:w               {Compacted,F@1}
        shl (8|M0)               r3.0<1>:d     r211.0<1;1,0>:d   2:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.6<0;1,0>:d                    {A@1}
        or (8|M0)                r2.0<1>:d     r2.0<1;1,0>:d     r232.0<1;1,0>:d  {Compacted,I@3}
        add (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     192:w               {Compacted,I@3}
        send.ugm (8|M0)          null     r3      r2:1    a0.0        0x22000504           {ExBSO,A@1,$3} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L17472:
        join (8|M0)                          L17712                                
L17488:
        mul (8|M0)               r2.0<1>:f     r147.0<1;1,0>:f   -1.442695e+00:f               {$3.src}
        math.exp (8|M0)          r3.0<1>:f     r2.0<1;1,0>:f                    {@1,$4}
        add (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,$4.dst}
        math.inv (8|M0)          r3.0<1>:f     r3.0<1;1,0>:f                    {@1,$5}
        mul (8|M0)               acc0.0<1>:f   r147.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,$5.dst}
        mul (8|M0)               r4.0<1>:f     acc0.0<1;1,0>:f   r227.0<1;1,0>:f  {Compacted}
        mov (8|M0)               r5.0<1>:hf    r4.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r234.0<1>:d   r5.0<1;1,0>:uw                   {F@1}
(W)     mov (4|M0)               r7.0<2>:d     r234.1<2;1,0>:d                  {I@1}
(W)     mov (4|M0)               r7.1<2>:d     r234.0<2;1,0>:d                 
        mov (8|M0)               r235.0<1>:f   r7.0<1;1,0>:f                    {Compacted,A@1}
(~f0.0) goto (8|M0)                          L17712                  L17712                
L17648:
        shl (8|M0)               r2.0<1>:d     r235.0<1;1,0>:d   16:w               {Compacted,F@1}
        shl (8|M0)               r3.0<1>:d     r211.0<1;1,0>:d   2:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.6<0;1,0>:d                    {A@1}
        or (8|M0)                r2.0<1>:d     r2.0<1;1,0>:d     r234.0<1;1,0>:d  {Compacted,I@3}
        add (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     224:w               {Compacted,I@3}
        send.ugm (8|M0)          null     r3      r2:1    a0.0        0x22000504           {ExBSO,A@1,$6} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L17712:
        join (8|M0)                          L17728                                
L17728:
(W)     mov (8|M0)               r255.0<1>:f   r62.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r255    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L17752:
(W)     mov (16|M0)              null<1>:ud    0x7D904FC:ud                             
(W)     mov (16|M0)              null<1>:ud    0x52C7AE51:ud                             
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
