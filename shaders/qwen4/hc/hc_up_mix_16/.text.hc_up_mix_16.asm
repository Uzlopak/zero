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
(W)     mov (8|M0)               r89.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     shl (1|M0)               r2.1<1>:d     r89.1<0;1,0>:d    4:w               {Compacted,A@1}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r2.1<0;1,0>:ud    r5.4<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L20176                  L20176                
L352:
(W)     shl (1|M0)               r2.2<1>:d     r89.8<0;1,0>:ub   3:w              
(W)     shr (1|M0)               r2.0<1>:ud    r89.8<0;1,0>:ub   2:w              
        mov (8|M0)               r3.0<1>:w     0x76543210:v                               {$1.dst}
(W)     and (1|M0)               r2.2<1>:d     r2.2<0;1,0>:d     24:w               {I@3}
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.10<0;1,0>:uw  {Compacted,I@3}
(W)     shl (1|M0)               r6.7<1>:d     r89.6<0;1,0>:d    5:w              
        add (8|M0)               r88.0<1>:d    r2.2<0;1,0>:d     r3.0<1;1,0>:w    {I@3}
(W)     mach (1|M0)              r3.0<1>:d     r2.0<0;1,0>:d     r5.5<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.2<0;1,0>:d                    {A@1}
        add3 (8|M0)              r30.0<1>:d    r3.0<0;0>:d       r6.7<0;0>:d       r88.0<1>:d       {I@2}
(W)     add (1|M0)               r2.2<1>:d     r5.4<0;1,0>:d     -r2.1<0;1,0>:d  
        mul (8|M0)               r8.0<1>:ud    r30.0<1;1,0>:ud   0xD4:uw              {I@2}
(W)     sel (1|M0)    (lt)f0.0   r2.2<1>:ud    r2.2<0;1,0>:ud    0x10:uw              {I@2}
        add3 (8|M0)              r37.0<1>:d    r6.0<0;0>:d       r8.0<1;0>:d       208:w               {I@2}
(W)     add (1|M0)               r2.3<1>:d     r2.2<0;1,0>:d     -1:w               {I@2}
        send.ugm (8|M0)          r47      r37     null:0  a0.0        0x22100B00           {ExBSO,A@2,$3} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
(W)     and (1|M0)               r2.3<1>:d     r2.3<0;1,0>:d     -8:w               {Compacted,I@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.1<0;1,0>:ud    r5.12<0;1,0>:uw 
(W)     sel (1|M0)    (lt)f0.0   r2.3<1>:ud    r2.3<0;1,0>:ud    0x8:uw              {I@2}
(W)     mach (1|M0)              r3.0<1>:ud    r2.1<0;1,0>:ud    r5.6<0;1,0>:ud  
(W)     or (1|M0)                r2.3<1>:d     r2.1<0;1,0>:d     r2.3<0;1,0>:d    {I@2}
        mov (8|M0)               r110.0<1>:f   0.0:f                               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r5.12<0;1,0>:uw  {I@1}
        mov (8|M0)               r109.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r108.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r107.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r106.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r105.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r104.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r103.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r102.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r101.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r100.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r99.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r98.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r97.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r96.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r95.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r3.4<1>:d     0:w                              
        add (8|M0)               r90.0<1>:d    r6.0<0;1,0>:d     r8.0<1;1,0>:d    {Compacted}
        add3 (8|M0)              r111.0<1>:d   r6.0<0;0>:d       r8.0<1;0>:d       128:w              
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r5.6<0;1,0>:ud  
        mov (8|M0)               r7.0<1>:uw    r47.0<2;1,0>:uw                  {$3.dst}
        mov (8|M0)               r91.0<1>:f    r7.0<1;1,0>:hf                   {I@1}
L896:
(W)     shl (1|M0)               r2.3<1>:d     r3.4<0;1,0>:d     3:w              
(W)     mov (1|M0)               a0.0<1>:ud    r6.2<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r3.3<1>:d     r3.4<0;1,0>:d     6:w              
        add3 (8|M0)              r44.0<1>:d    r90.0<1;0>:d      r2.3<0;0>:d       192:w               {I@3}
(W)     shl (1|M0)               r3.2<1>:d     r3.4<0;1,0>:d     5:w              
        send.ugm (8|M0)          r80      r44     null:0  a0.0        0x22201500           {ExBSO,A@2,$4} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
(W)     shl (1|M0)               r3.1<1>:d     r3.4<0;1,0>:d     10:w              
(W)     mov (1|M0)               r2.7<1>:f     0.0:f                               {Compacted}
(W)     mov (1|M0)               r2.6<1>:f     0xF0F0F0F:f                              
(W)     mov (1|M0)               r2.5<1>:d     8:w                              
(W)     mov (1|M0)               r2.4<1>:d     16:w                              
        add (8|M0)               r94.0<1>:d    r90.0<1;1,0>:d    r3.3<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               r2.3<1>:d     0:w                              
L1088:
(W)     shl (1|M0)               r3.5<1>:d     r2.3<0;1,0>:d     3:w               {I@1}
(W)     mov (1|M0)               a0.0<1>:ud    r6.2<0;1,0>:d                    {A@1}
        add3 (8|M0)              r69.0<1>:d    r111.0<1;0>:d     r3.2<0;0>:d       r3.5<0>:d        {I@2}
        add3 (8|M0)              r41.0<1>:d    r90.0<1;0>:d      r3.3<0;0>:d       r3.5<0>:d       
        add3 (8|M0)              r70.0<1>:d    r94.0<1;0>:d      r3.5<0;0>:d       32:w              
        send.ugm (8|M0)          r74      r69     null:0  a0.0        0x22201500           {ExBSO,A@3,$5} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        send.ugm (8|M0)          r82      r41     null:0  a0.0        0x22201500           {ExBSO,A@2,$6} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
(W)     shl (1|M0)               r3.5<1>:d     r2.3<0;1,0>:d     6:w              
        send.ugm (8|M0)          r78      r70     null:0  a0.0        0x22201500           {ExBSO,A@2,$7} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
(W)     or (1|M0)                r3.6<1>:d     r3.1<0;1,0>:d     r3.5<0;1,0>:d    {I@1}
(W)     mov (1|M0)               a0.0<1>:ud    r6.1<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r3.7<1>:d     r3.6<0;1,0>:d     r3.0<0;1,0>:d    {I@2}
(W)     add (1|M0)               r4.1<1>:d     r3.6<0;1,0>:d     r4.0<0;1,0>:d   
(W)     or (1|M0)                r3.5<1>:d     r3.6<0;1,0>:d     256:w              
(W)     shl (1|M0)               r4.2<1>:d     r3.7<0;1,0>:d     2:w               {I@3}
(W)     shl (1|M0)               r3.7<1>:d     r4.1<0;1,0>:d     2:w               {I@3}
(W)     add (1|M0)               r4.3<1>:d     r3.5<0;1,0>:d     r3.0<0;1,0>:d    {I@3}
(W)     add (1|M0)               r10.0<1>:d    r4.2<0;1,0>:d     r5.7<0;1,0>:d    {I@3}
(W)     add (1|M0)               r9.0<1>:d     r3.7<0;1,0>:d     r5.7<0;1,0>:d    {I@3}
        sync.nop                             null                             {Compacted,$5.src}
(W)     send.ugm (1|M0)          r66      r10     null:0  a0.0        0x2240E500           {ExBSO,A@2,$8} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r58      r9      null:0  a0.0        0x2240E500           {ExBSO,A@1,$9} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     shl (1|M0)               r3.7<1>:d     r4.3<0;1,0>:d     2:w              
(W)     add (1|M0)               r10.0<1>:ud   r10.0<0;1,0>:ud   0x80:uw              {$8.src}
(W)     add (1|M0)               r8.0<1>:d     r3.7<0;1,0>:d     r5.7<0;1,0>:d    {I@2}
(W)     add (1|M0)               r9.0<1>:ud    r9.0<0;1,0>:ud    0x80:uw              {$9.src}
(W)     send.ugm (1|M0)          r34      r8      null:0  a0.0        0x2240E500           {ExBSO,A@2,$10} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$7.src}
(W)     send.ugm (1|M0)          r70      r10     null:0  a0.0        0x2240E500           {ExBSO,$11} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r62      r9      null:0  a0.0        0x2240E500           {ExBSO,A@1,$12} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     add (1|M0)               r8.0<1>:ud    r8.0<0;1,0>:ud    0x80:uw              {$10.src}
(W)     add (1|M0)               r4.1<1>:d     r3.5<0;1,0>:d     r4.0<0;1,0>:d   
        sync.nop                             null                             {Compacted,$6.src}
(W)     send.ugm (1|M0)          r38      r8      null:0  a0.0        0x2240E500           {ExBSO,A@2,$13} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     shl (1|M0)               r3.5<1>:d     r4.1<0;1,0>:d     2:w               {I@1}
(W)     shl (1|M0)               r4.1<1>:d     r2.3<0;1,0>:d     2:w              
(W)     add (1|M0)               r7.0<1>:d     r3.5<0;1,0>:d     r5.7<0;1,0>:d    {A@2}
(W)     and (1|M0)               r3.7<1>:d     r4.1<0;1,0>:d     8:w               {I@2}
(W)     send.ugm (1|M0)          r26      r7      null:0  a0.0        0x2240E500           {ExBSO,A@2,$14} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     add (1|M0)               r7.0<1>:ud    r7.0<0;1,0>:ud    0x80:uw              {$14.src}
(W)     bfn.0xF8 (1|M0)          r3.5<1>:ud    r4.1<0;0>:ud      r2.5<0;0>:ud      r2.4<0>:ud       // s0&s1|s2
(W)     send.ugm (1|M0)          r30      r7      null:0  a0.0        0x2240E500           {ExBSO,A@2,$15} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     or (1|M0)                r4.1<1>:d     r3.6<0;1,0>:d     512:w              
(W)     or (1|M0)                r3.6<1>:d     r3.6<0;1,0>:d     768:w              
(W)     add (1|M0)               r4.2<1>:d     r4.1<0;1,0>:d     r3.0<0;1,0>:d    {I@2}
(W)     add (1|M0)               r4.1<1>:d     r4.1<0;1,0>:d     r4.0<0;1,0>:d    {Compacted}
(W)     shl (1|M0)               r4.2<1>:d     r4.2<0;1,0>:d     2:w               {I@2}
(W)     shl (1|M0)               r4.1<1>:d     r4.1<0;1,0>:d     2:w               {Compacted,I@2}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r2.3<0;1,0>:ud    0x3:uw             
        shl (8|M0)               r48.0<1>:d    r74.0<1;1,0>:d    4:w               {Compacted,$5.dst}
        shl (8|M0)               r49.0<1>:d    r74.0<1;1,0>:d    2:w               {Compacted}
        and (8|M0)               r48.0<1>:d    r48.0<1;1,0>:d    808464432:d               {I@2}
        and (8|M0)               r49.0<1>:d    r49.0<1;1,0>:d    808464432:d               {I@2}
        sync.nop                             null                             {Compacted,$6.dst}
        bfn.0xF8 (8|M0)          r48.0<1>:ud   r82.0<1;0>:ud     r2.6<0;0>:ud      r48.0<1>:ud      {A@1} // s0&s1|s2
        shl (8|M0)               r45.0<1>:d    r75.0<1;1,0>:d    4:w               {Compacted}
        add (8|M0)               r86.0<1>:d    r48.0<1;1,0>:d    1616928864:d               {I@2}
        bfn.0xF8 (8|M0)          r49.0<1>:ud   r78.0<1;0>:ud     r2.6<0;0>:ud      r49.0<1>:ud      {$7.dst} // s0&s1|s2
        sync.nop                             null                             {Compacted,$15.src}
        xor (8|M0)               r7.0<2>:b     r86.0<4;1,0>:b    -128:w               {I@2}
        and (8|M0)               r45.0<1>:d    r45.0<1;1,0>:d    808464432:d              
        xor (8|M0)               r8.0<2>:b     r86.1<4;1,0>:b    -128:w               {$13.src}
        add (8|M0)               r84.0<1>:d    r49.0<1;1,0>:d    1616928864:d               {I@4}
        mov (8|M0)               r112.0<4>:ub  r7.0<2;1,0>:ub                   {I@4}
        shl (8|M0)               r57.0<1>:d    r75.0<1;1,0>:d    2:w               {Compacted}
        xor (8|M0)               r9.0<2>:b     r86.2<4;1,0>:b    -128:w               {$12.src}
        bfn.0xF8 (8|M0)          r45.0<1>:ud   r83.0<1;0>:ud     r2.6<0;0>:ud      r45.0<1>:ud      {I@6} // s0&s1|s2
        mov (8|M0)               r120.0<4>:ub  r8.0<2;1,0>:ub                   {I@6}
        xor (8|M0)               r7.0<2>:b     r84.0<4;1,0>:b    -128:w               {I@6}
        sync.nop                             null                             {Compacted,$4.src}
        mov (8|M0)               r44.0<1>:f    r112.0<4;1,0>:b                  {I@6}
        xor (8|M0)               r14.0<2>:b    r86.3<4;1,0>:b    -128:w              
        xor (8|M0)               r13.0<2>:b    r84.1<4;1,0>:b    -128:w              
        and (8|M0)               r57.0<1>:d    r57.0<1;1,0>:d    808464432:d               {I@7}
        mov (8|M0)               r76.0<4>:ub   r9.0<2;1,0>:ub                   {I@7}
        add (8|M0)               r45.0<1>:d    r45.0<1;1,0>:d    1616928864:d               {I@7}
        mov (8|M0)               r124.0<1>:f   r120.0<4;1,0>:b                  {I@7}
        mov (8|M0)               r54.0<4>:ub   r7.0<2;1,0>:ub                   {I@6}
        sync.nop                             null                             {Compacted,$8.dst}
        mad (8|M0)               acc0.0<1>:f   r2.7<0;0>:f       r44.0<1;0>:f      r66.0<0>:f       {Compacted,F@2}
        mad (8|M0)               acc1.0<1>:f   r2.7<0;0>:f       r44.0<1;0>:f      r66.1<0>:f      
        mad (8|M0)               acc2.0<1>:f   r2.7<0;0>:f       r44.0<1;0>:f      r66.2<0>:f      
        mad (8|M0)               acc3.0<1>:f   r2.7<0;0>:f       r44.0<1;0>:f      r66.3<0>:f      
        mad (8|M0)               r12.0<1>:f    r2.7<0;0>:f       r44.0<1;0>:f      r66.4<0>:f       {Compacted}
        mad (8|M0)               r16.0<1>:f    r2.7<0;0>:f       r44.0<1;0>:f      r66.5<0>:f       {Compacted}
        mad (8|M0)               r122.0<1>:f   r2.7<0;0>:f       r44.0<1;0>:f      r66.6<0>:f       {Compacted}
        mad (8|M0)               r121.0<1>:f   r2.7<0;0>:f       r44.0<1;0>:f      r66.7<0>:f      
        mad (8|M0)               r120.0<1>:f   r2.7<0;0>:f       r44.0<1;0>:f      r58.0<0>:f       {Compacted,$9.dst}
        mad (8|M0)               r119.0<1>:f   r2.7<0;0>:f       r44.0<1;0>:f      r58.1<0>:f      
        mad (8|M0)               r115.0<1>:f   r2.7<0;0>:f       r44.0<1;0>:f      r58.2<0>:f      
        mad (8|M0)               r114.0<1>:f   r2.7<0;0>:f       r44.0<1;0>:f      r58.3<0>:f      
        mad (8|M0)               r77.0<1>:f    r2.7<0;0>:f       r44.0<1;0>:f      r58.4<0>:f       {Compacted}
        mad (8|M0)               r9.0<1>:f     r2.7<0;0>:f       r44.0<1;0>:f      r58.5<0>:f       {Compacted,I@3}
        mad (8|M0)               r43.0<1>:f    r2.7<0;0>:f       r44.0<1;0>:f      r58.6<0>:f       {Compacted}
        mad (8|M0)               r42.0<1>:f    r2.7<0;0>:f       r44.0<1;0>:f      r58.7<0>:f      
        xor (8|M0)               r10.0<2>:b    r84.2<4;1,0>:b    -128:w               {$11.src}
        mov (8|M0)               r116.0<4>:ub  r13.0<2;1,0>:ub                 
        bfn.0xF8 (8|M0)          r57.0<1>:ud   r79.0<1;0>:ud     r2.6<0;0>:ud      r57.0<1>:ud      // s0&s1|s2
        mov (8|M0)               r126.0<1>:f   r76.0<4;1,0>:b                  
        mov (8|M0)               r87.0<1>:d    r45.0<1;1,0>:d                   {I@5}
        xor (8|M0)               r15.0<2>:b    r45.0<4;1,0>:b    -128:w              
        mov (8|M0)               r117.0<1>:f   r54.0<4;1,0>:b                   {I@6}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r124.0<1;0>:f     r67.0<0>:f       {Compacted}
        mov (8|M0)               r76.0<4>:ub   r14.0<2;1,0>:ub                  {F@3}
        mad (8|M0)               r113.0<1>:f   acc1.0<1;0>:f     r124.0<1;0>:f     r67.1<0>:f       {Compacted}
        mad (8|M0)               r14.0<1>:f    acc2.0<1;0>:f     r124.0<1;0>:f     r67.2<0>:f       {Compacted,I@1}
        mad (8|M0)               r13.0<1>:f    acc3.0<1;0>:f     r124.0<1;0>:f     r67.3<0>:f       {Compacted}
        mad (8|M0)               r112.0<1>:f   r12.0<1;0>:f      r124.0<1;0>:f     r67.4<0>:f       {Compacted}
        mad (8|M0)               r12.0<1>:f    r16.0<1;0>:f      r124.0<1;0>:f     r67.5<0>:f       {Compacted}
        mad (8|M0)               r122.0<1>:f   r122.0<1;0>:f     r124.0<1;0>:f     r67.6<0>:f       {Compacted}
        mad (8|M0)               r118.0<1>:f   r121.0<1;0>:f     r124.0<1;0>:f     r67.7<0>:f       {Compacted}
        mad (8|M0)               r11.0<1>:f    r120.0<1;0>:f     r124.0<1;0>:f     r59.0<0>:f       {Compacted}
        mad (8|M0)               r121.0<1>:f   r119.0<1;0>:f     r124.0<1;0>:f     r59.1<0>:f       {Compacted}
        mad (8|M0)               r23.0<1>:f    r115.0<1;0>:f     r124.0<1;0>:f     r59.2<0>:f       {Compacted}
        mad (8|M0)               r120.0<1>:f   r114.0<1;0>:f     r124.0<1;0>:f     r59.3<0>:f       {Compacted}
        mad (8|M0)               r119.0<1>:f   r77.0<1;0>:f      r124.0<1;0>:f     r59.4<0>:f       {Compacted}
        mad (8|M0)               r53.0<1>:f    r9.0<1;0>:f       r124.0<1;0>:f     r59.5<0>:f       {Compacted}
        mad (8|M0)               r9.0<1>:f     r43.0<1;0>:f      r124.0<1;0>:f     r59.6<0>:f       {Compacted}
        mad (8|M0)               r115.0<1>:f   r42.0<1;0>:f      r124.0<1;0>:f     r59.7<0>:f       {Compacted}
        mov (8|M0)               r52.0<4>:ub   r10.0<2;1,0>:ub                 
        mov (8|M0)               r116.0<1>:f   r116.0<4;1,0>:b                 
        add (8|M0)               r57.0<1>:d    r57.0<1;1,0>:d    1616928864:d              
        mad (8|M0)               acc1.0<1>:f   r2.7<0;0>:f       r117.0<1;0>:f     r34.1<0>:f       {$10.dst}
        mad (8|M0)               r92.0<1>:f    acc0.0<1;0>:f     r126.0<1;0>:f     r68.0<0>:f       {Compacted}
        xor (8|M0)               r8.0<2>:b     r84.3<4;1,0>:b    -128:w              
        mad (8|M0)               acc0.0<1>:f   r2.7<0;0>:f       r117.0<1;0>:f     r34.0<0>:f       {Compacted}
        mov (8|M0)               r77.0<4>:ub   r15.0<2;1,0>:ub                  {F@7}
        xor (8|M0)               r10.0<2>:b    r87.1<4;1,0>:b    -128:w              
        mov (8|M0)               r7.0<1>:f     r76.0<4;1,0>:b                  
        mad (8|M0)               acc2.0<1>:f   r113.0<1;0>:f     r126.0<1;0>:f     r68.1<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r14.0<1;0>:f      r126.0<1;0>:f     r68.2<0>:f       {Compacted}
        mad (8|M0)               r76.0<1>:f    r13.0<1;0>:f      r126.0<1;0>:f     r68.3<0>:f       {Compacted}
        mad (8|M0)               r51.0<1>:f    r112.0<1;0>:f     r126.0<1;0>:f     r68.4<0>:f       {Compacted}
        mad (8|M0)               r112.0<1>:f   r12.0<1;0>:f      r126.0<1;0>:f     r68.5<0>:f       {Compacted}
        mad (8|M0)               r124.0<1>:f   r122.0<1;0>:f     r126.0<1;0>:f     r68.6<0>:f       {Compacted}
        mad (8|M0)               r123.0<1>:f   r118.0<1;0>:f     r126.0<1;0>:f     r68.7<0>:f       {Compacted}
        mad (8|M0)               r118.0<1>:f   r11.0<1;0>:f      r126.0<1;0>:f     r60.0<0>:f       {Compacted}
        mad (8|M0)               r56.0<1>:f    r121.0<1;0>:f     r126.0<1;0>:f     r60.1<0>:f       {Compacted}
        mad (8|M0)               r122.0<1>:f   r23.0<1;0>:f      r126.0<1;0>:f     r60.2<0>:f       {Compacted}
        mad (8|M0)               r55.0<1>:f    r120.0<1;0>:f     r126.0<1;0>:f     r60.3<0>:f       {Compacted}
        mad (8|M0)               r13.0<1>:f    r119.0<1;0>:f     r126.0<1;0>:f     r60.4<0>:f       {Compacted}
        mad (8|M0)               r121.0<1>:f   r53.0<1;0>:f      r126.0<1;0>:f     r60.5<0>:f       {Compacted}
        mad (8|M0)               r12.0<1>:f    r9.0<1;0>:f       r126.0<1;0>:f     r60.6<0>:f       {Compacted}
        mad (8|M0)               r119.0<1>:f   r115.0<1;0>:f     r126.0<1;0>:f     r60.7<0>:f       {Compacted}
        mov (8|M0)               r85.0<1>:d    r57.0<1;1,0>:d                   {I@4}
        mad (8|M0)               r25.0<1>:f    acc1.0<1;0>:f     r116.0<1;0>:f     r35.1<0>:f       {Compacted}
        mov (8|M0)               r24.0<1>:f    r77.0<4;1,0>:b                   {I@3}
        xor (8|M0)               r9.0<2>:b     r57.0<4;1,0>:b    -128:w               {F@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r116.0<1;0>:f     r35.0<0>:f       {Compacted}
        mov (8|M0)               r115.0<1>:f   r52.0<4;1,0>:b                  
        mad (8|M0)               acc1.0<1>:f   r92.0<1;0>:f      r7.0<1;0>:f       r69.0<0>:f       {Compacted}
        mov (8|M0)               r114.0<4>:ub  r8.0<2;1,0>:ub                  
        mov (8|M0)               r92.0<4>:ub   r10.0<2;1,0>:ub                  {A@1}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r7.0<1;0>:f       r69.1<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r7.0<1;0>:f       r69.2<0>:f       {Compacted}
        mad (8|M0)               r44.0<1>:f    r76.0<1;0>:f      r7.0<1;0>:f       r69.3<0>:f       {Compacted}
        mad (8|M0)               r113.0<1>:f   r51.0<1;0>:f      r7.0<1;0>:f       r69.4<0>:f       {Compacted}
        mad (8|M0)               r112.0<1>:f   r112.0<1;0>:f     r7.0<1;0>:f       r69.5<0>:f       {Compacted}
        mad (8|M0)               r76.0<1>:f    r124.0<1;0>:f     r7.0<1;0>:f       r69.6<0>:f       {Compacted}
        mad (8|M0)               r126.0<1>:f   r123.0<1;0>:f     r7.0<1;0>:f       r69.7<0>:f       {Compacted}
        mad (8|M0)               r125.0<1>:f   r118.0<1;0>:f     r7.0<1;0>:f       r61.0<0>:f       {Compacted}
        mad (8|M0)               r118.0<1>:f   r56.0<1;0>:f      r7.0<1;0>:f       r61.1<0>:f       {Compacted}
        mad (8|M0)               r54.0<1>:f    r122.0<1;0>:f     r7.0<1;0>:f       r61.2<0>:f       {Compacted}
        mad (8|M0)               r53.0<1>:f    r55.0<1;0>:f      r7.0<1;0>:f       r61.3<0>:f       {Compacted}
        mad (8|M0)               r124.0<1>:f   r13.0<1;0>:f      r7.0<1;0>:f       r61.4<0>:f       {Compacted}
        mad (8|M0)               r43.0<1>:f    r121.0<1;0>:f     r7.0<1;0>:f       r61.5<0>:f       {Compacted}
        mad (8|M0)               r42.0<1>:f    r12.0<1;0>:f      r7.0<1;0>:f       r61.6<0>:f       {Compacted}
        mad (8|M0)               r7.0<1>:f     r119.0<1;0>:f     r7.0<1;0>:f       r61.7<0>:f       {Compacted}
        xor (8|M0)               r8.0<2>:b     r87.2<4;1,0>:b    -128:w              
        xor (8|M0)               r18.0<2>:b    r87.3<4;1,0>:b    -128:w              
        xor (8|M0)               r22.0<2>:b    r85.1<4;1,0>:b    -128:w               {I@6}
        mov (8|M0)               r47.0<4>:ub   r9.0<2;1,0>:ub                   {I@6}
        mad (8|M0)               r52.0<1>:f    acc0.0<1;0>:f     r115.0<1;0>:f     r36.0<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r24.0<1;0>:f      r70.0<0>:f       {Compacted,$11.dst}
        mov (8|M0)               r114.0<1>:f   r114.0<4;1,0>:b                  {I@6}
        mov (8|M0)               r17.0<1>:f    r92.0<4;1,0>:b                   {I@5}
        mov (8|M0)               r19.0<4>:ub   r8.0<2;1,0>:ub                   {I@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r24.0<1;0>:f      r70.1<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r24.0<1;0>:f      r70.2<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r44.0<1;0>:f      r24.0<1;0>:f      r70.3<0>:f       {Compacted}
        mad (8|M0)               r13.0<1>:f    r113.0<1;0>:f     r24.0<1;0>:f      r70.4<0>:f       {Compacted}
        mad (8|M0)               r12.0<1>:f    r112.0<1;0>:f     r24.0<1;0>:f      r70.5<0>:f       {Compacted}
        mad (8|M0)               r11.0<1>:f    r76.0<1;0>:f      r24.0<1;0>:f      r70.6<0>:f       {Compacted}
        mad (8|M0)               r10.0<1>:f    r126.0<1;0>:f     r24.0<1;0>:f      r70.7<0>:f       {Compacted}
        sync.nop                             null                             {Compacted,$12.dst}
        mad (8|M0)               r9.0<1>:f     r125.0<1;0>:f     r24.0<1;0>:f      r62.0<0>:f       {Compacted,I@2}
        mad (8|M0)               r8.0<1>:f     r118.0<1;0>:f     r24.0<1;0>:f      r62.1<0>:f       {Compacted,I@1}
        mad (8|M0)               r127.0<1>:f   r54.0<1;0>:f      r24.0<1;0>:f      r62.2<0>:f       {Compacted}
        mad (8|M0)               r126.0<1>:f   r53.0<1;0>:f      r24.0<1;0>:f      r62.3<0>:f       {Compacted}
        mad (8|M0)               r125.0<1>:f   r124.0<1;0>:f     r24.0<1;0>:f      r62.4<0>:f       {Compacted}
        mad (8|M0)               r124.0<1>:f   r43.0<1;0>:f      r24.0<1;0>:f      r62.5<0>:f       {Compacted}
        mad (8|M0)               r123.0<1>:f   r42.0<1;0>:f      r24.0<1;0>:f      r62.6<0>:f       {Compacted}
        mad (8|M0)               r54.0<1>:f    r7.0<1;0>:f       r24.0<1;0>:f      r62.7<0>:f       {Compacted}
        mad (8|M0)               r20.0<1>:f    r25.0<1;0>:f      r115.0<1;0>:f     r36.1<0>:f       {Compacted}
        mov (8|M0)               r87.0<4>:ub   r18.0<2;1,0>:ub                 
        mov (8|M0)               r55.0<4>:ub   r22.0<2;1,0>:ub                 
        mov (8|M0)               r120.0<1>:f   r47.0<4;1,0>:b                  
        mad (8|M0)               r86.0<1>:f    acc1.0<1;0>:f     r17.0<1;0>:f      r71.0<0>:f       {Compacted}
        mad (8|M0)               r53.0<1>:f    r52.0<1;0>:f      r114.0<1;0>:f     r37.0<0>:f       {Compacted}
        shr (8|M0)               r77.0<1>:ud   r80.0<1;1,0>:ud   r3.7<0;1,0>:d    {$4.dst}
        mov (8|M0)               r122.0<1>:f   r19.0<4;1,0>:b                  
        mad (8|M0)               r92.0<1>:f    acc2.0<1;0>:f     r17.0<1;0>:f      r71.1<0>:f       {Compacted}
        mad (8|M0)               r93.0<1>:f    acc3.0<1;0>:f     r17.0<1;0>:f      r71.2<0>:f       {Compacted}
        mad (8|M0)               r112.0<1>:f   acc0.0<1;0>:f     r17.0<1;0>:f      r71.3<0>:f       {Compacted}
        mad (8|M0)               r113.0<1>:f   r13.0<1;0>:f      r17.0<1;0>:f      r71.4<0>:f       {Compacted}
        mad (8|M0)               r118.0<1>:f   r12.0<1;0>:f      r17.0<1;0>:f      r71.5<0>:f       {Compacted}
        mad (8|M0)               r11.0<1>:f    r11.0<1;0>:f      r17.0<1;0>:f      r71.6<0>:f       {Compacted}
        mad (8|M0)               r12.0<1>:f    r10.0<1;0>:f      r17.0<1;0>:f      r71.7<0>:f       {Compacted}
        mad (8|M0)               r13.0<1>:f    r9.0<1;0>:f       r17.0<1;0>:f      r63.0<0>:f       {Compacted}
        mad (8|M0)               r14.0<1>:f    r8.0<1;0>:f       r17.0<1;0>:f      r63.1<0>:f       {Compacted}
        mad (8|M0)               r127.0<1>:f   r127.0<1;0>:f     r17.0<1;0>:f      r63.2<0>:f       {Compacted}
        mad (8|M0)               r8.0<1>:f     r126.0<1;0>:f     r17.0<1;0>:f      r63.3<0>:f       {Compacted}
        mad (8|M0)               r9.0<1>:f     r125.0<1;0>:f     r17.0<1;0>:f      r63.4<0>:f       {Compacted}
        mad (8|M0)               r10.0<1>:f    r124.0<1;0>:f     r17.0<1;0>:f      r63.5<0>:f       {Compacted}
        mad (8|M0)               r15.0<1>:f    r123.0<1;0>:f     r17.0<1;0>:f      r63.6<0>:f       {Compacted}
        mad (8|M0)               r124.0<1>:f   r54.0<1;0>:f      r17.0<1;0>:f      r63.7<0>:f       {Compacted}
        xor (8|M0)               r7.0<2>:b     r85.2<4;1,0>:b    -128:w              
        mad (8|M0)               r76.0<1>:f    r20.0<1;0>:f      r114.0<1;0>:f     r37.1<0>:f       {Compacted}
        mov (8|M0)               r42.0<1>:f    r87.0<4;1,0>:b                   {I@4}
        mov (8|M0)               r44.0<1>:f    r55.0<4;1,0>:b                   {I@3}
        mov (8|M0)               r119.0<1>:f   r77.0<4;1,0>:b                   {I@2}
        xor (8|M0)               r16.0<2>:b    r85.3<4;1,0>:b    -128:w              
        mad (8|M0)               acc2.0<1>:f   r53.0<1;0>:f      r120.0<1;0>:f     r38.0<0>:f       {Compacted,$13.dst}
        mad (8|M0)               acc3.0<1>:f   r86.0<1;0>:f      r122.0<1;0>:f     r72.0<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r92.0<1;0>:f      r122.0<1;0>:f     r72.1<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   r93.0<1;0>:f      r122.0<1;0>:f     r72.2<0>:f       {Compacted}
        mad (8|M0)               r48.0<1>:f    r112.0<1;0>:f     r122.0<1;0>:f     r72.3<0>:f       {Compacted}
        mad (8|M0)               r49.0<1>:f    r113.0<1;0>:f     r122.0<1;0>:f     r72.4<0>:f       {Compacted}
        mad (8|M0)               r50.0<1>:f    r118.0<1;0>:f     r122.0<1;0>:f     r72.5<0>:f       {Compacted}
        mad (8|M0)               r112.0<1>:f   r11.0<1;0>:f      r122.0<1;0>:f     r72.6<0>:f       {Compacted}
        mad (8|M0)               r113.0<1>:f   r12.0<1;0>:f      r122.0<1;0>:f     r72.7<0>:f       {Compacted}
        mad (8|M0)               r123.0<1>:f   r13.0<1;0>:f      r122.0<1;0>:f     r64.0<0>:f       {Compacted}
        mad (8|M0)               r12.0<1>:f    r14.0<1;0>:f      r122.0<1;0>:f     r64.1<0>:f       {Compacted}
        mad (8|M0)               r13.0<1>:f    r127.0<1;0>:f     r122.0<1;0>:f     r64.2<0>:f       {Compacted}
        mad (8|M0)               r14.0<1>:f    r8.0<1;0>:f       r122.0<1;0>:f     r64.3<0>:f       {Compacted}
        mad (8|M0)               r17.0<1>:f    r9.0<1;0>:f       r122.0<1;0>:f     r64.4<0>:f       {Compacted}
        mad (8|M0)               r127.0<1>:f   r10.0<1;0>:f      r122.0<1;0>:f     r64.5<0>:f       {Compacted}
        mad (8|M0)               r15.0<1>:f    r15.0<1;0>:f      r122.0<1;0>:f     r64.6<0>:f       {Compacted}
        mad (8|M0)               r19.0<1>:f    r124.0<1;0>:f     r122.0<1;0>:f     r64.7<0>:f       {Compacted}
        mov (8|M0)               r126.0<4>:ub  r7.0<2;1,0>:ub                   {I@2}
        mul (8|M0)               r119.0<1>:f   r91.0<1;1,0>:f    r119.0<1;1,0>:f  {Compacted}
        mov (8|M0)               r21.0<4>:ub   r16.0<2;1,0>:ub                  {I@2}
        mad (8|M0)               r20.0<1>:f    acc2.0<1;0>:f     r44.0<1;0>:f      r39.0<0>:f       {Compacted}
        mad (8|M0)               r7.0<1>:f     r76.0<1;0>:f      r120.0<1;0>:f     r38.1<0>:f       {Compacted,I@2}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r42.0<1;0>:f      r73.0<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r42.0<1;0>:f      r73.1<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r42.0<1;0>:f      r73.2<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   r48.0<1;0>:f      r42.0<1;0>:f      r73.3<0>:f       {Compacted}
        mad (8|M0)               r76.0<1>:f    r49.0<1;0>:f      r42.0<1;0>:f      r73.4<0>:f       {Compacted}
        mad (8|M0)               r49.0<1>:f    r50.0<1;0>:f      r42.0<1;0>:f      r73.5<0>:f       {Compacted}
        mad (8|M0)               r48.0<1>:f    r112.0<1;0>:f     r42.0<1;0>:f      r73.6<0>:f       {Compacted}
        mad (8|M0)               r8.0<1>:f     r113.0<1;0>:f     r42.0<1;0>:f      r73.7<0>:f       {Compacted}
        mad (8|M0)               r125.0<1>:f   r123.0<1;0>:f     r42.0<1;0>:f      r65.0<0>:f       {Compacted}
        mad (8|M0)               r124.0<1>:f   r12.0<1;0>:f      r42.0<1;0>:f      r65.1<0>:f       {Compacted}
        mad (8|M0)               r112.0<1>:f   r13.0<1;0>:f      r42.0<1;0>:f      r65.2<0>:f       {Compacted}
        mad (8|M0)               r93.0<1>:f    r14.0<1;0>:f      r42.0<1;0>:f      r65.3<0>:f       {Compacted}
        mad (8|M0)               r73.0<1>:f    r17.0<1;0>:f      r42.0<1;0>:f      r65.4<0>:f       {Compacted}
        mad (8|M0)               r72.0<1>:f    r127.0<1;0>:f     r42.0<1;0>:f      r65.5<0>:f       {Compacted}
        mad (8|M0)               r68.0<1>:f    r15.0<1;0>:f      r42.0<1;0>:f      r65.6<0>:f       {Compacted}
        mad (8|M0)               r12.0<1>:f    r19.0<1;0>:f      r42.0<1;0>:f      r65.7<0>:f       {Compacted}
        shr (8|M0)               r18.0<1>:ud   r80.0<1;1,0>:ud   r3.5<0;1,0>:d   
        mov (8|M0)               r46.0<1>:f    r126.0<4;1,0>:b                 
        mad (8|M0)               acc3.0<1>:f   r95.0<1;0>:f      acc3.0<1;0>:f     r119.0<1>:f      {Compacted}
        mad (8|M0)               acc0.0<1>:f   r96.0<1;0>:f      acc0.0<1;0>:f     r119.0<1>:f      {Compacted}
        mad (8|M0)               r69.0<1>:f    r97.0<1;0>:f      acc1.0<1;0>:f     r119.0<1>:f      {Compacted}
        mad (8|M0)               r77.0<1>:f    r98.0<1;0>:f      acc2.0<1;0>:f     r119.0<1>:f      {Compacted}
        mad (8|M0)               r87.0<1>:f    r99.0<1;0>:f      r76.0<1;0>:f      r119.0<1>:f      {Compacted}
        mad (8|M0)               r92.0<1>:f    r100.0<1;0>:f     r49.0<1;0>:f      r119.0<1>:f      {Compacted}
        mad (8|M0)               r96.0<1>:f    r101.0<1;0>:f     r48.0<1;0>:f      r119.0<1>:f      {Compacted}
        mad (8|M0)               r97.0<1>:f    r102.0<1;0>:f     r8.0<1;0>:f       r119.0<1>:f      {Compacted}
        mad (8|M0)               r113.0<1>:f   r103.0<1;0>:f     r125.0<1;0>:f     r119.0<1>:f      {Compacted}
        mad (8|M0)               r118.0<1>:f   r104.0<1;0>:f     r124.0<1;0>:f     r119.0<1>:f      {Compacted}
        mad (8|M0)               r125.0<1>:f   r105.0<1;0>:f     r112.0<1;0>:f     r119.0<1>:f      {Compacted}
        mad (8|M0)               r126.0<1>:f   r106.0<1;0>:f     r93.0<1;0>:f      r119.0<1>:f      {Compacted}
        mad (8|M0)               r127.0<1>:f   r107.0<1;0>:f     r73.0<1;0>:f      r119.0<1>:f      {Compacted}
        mad (8|M0)               r9.0<1>:f     r108.0<1;0>:f     r72.0<1;0>:f      r119.0<1>:f      {Compacted}
        mad (8|M0)               r42.0<1>:f    r109.0<1;0>:f     r68.0<1;0>:f      r119.0<1>:f      {Compacted}
        mad (8|M0)               r52.0<1>:f    r110.0<1;0>:f     r12.0<1;0>:f      r119.0<1>:f      {Compacted}
(W)     add (1|M0)               r8.0<1>:d     r4.2<0;1,0>:d     r5.7<0;1,0>:d    {F@7}
        mov (8|M0)               r66.0<1>:f    r21.0<4;1,0>:b                   {I@3}
        mov (8|M0)               r122.0<1>:f   r18.0<4;1,0>:b                   {I@2}
        mad (8|M0)               acc1.0<1>:f   r20.0<1;0>:f      r46.0<1;0>:f      r40.0<0>:f       {Compacted}
(W)     send.ugm (1|M0)          r18      r8      null:0  a0.0        0x2240E500           {ExBSO,A@1,$0} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        mad (8|M0)               acc2.0<1>:f   r7.0<1;0>:f       r44.0<1;0>:f      r39.1<0>:f       {Compacted}
(W)     add (1|M0)               r8.0<1>:ud    r8.0<0;1,0>:ud    0x80:uw              {$0.src}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r46.0<1;0>:f      r40.1<0>:f       {Compacted}
        sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          r22      r8      null:0  a0.0        0x2240E500           {ExBSO,$1} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        shr (8|M0)               r119.0<1>:ud  r82.0<1;1,0>:ud   4:w              
        and (8|M0)               r68.0<1>:d    r74.0<1;1,0>:d    808464432:d              
(W)     add (1|M0)               r7.0<1>:d     r4.1<0;1,0>:d     r5.7<0;1,0>:d    {F@2}
        bfn.0xF8 (8|M0)          r68.0<1>:ud   r119.0<1;0>:ud    r2.6<0;0>:ud      r68.0<1>:ud      {I@2} // s0&s1|s2
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r66.0<1;0>:f      r41.0<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r66.0<1;0>:f      r41.1<0>:f       {Compacted}
        add (8|M0)               r121.0<1>:d   r68.0<1;1,0>:d    1616928864:d               {I@1}
(W)     send.ugm (1|M0)          r10      r7      null:0  a0.0        0x2240E500           {ExBSO,$2} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     add (1|M0)               r7.0<1>:ud    r7.0<0;1,0>:ud    0x80:uw              {$2.src}
        sync.nop                             null                             {Compacted,$1.src}
        xor (8|M0)               r8.0<2>:b     r121.0<4;1,0>:b   -128:w               {I@2}
(W)     send.ugm (1|M0)          r14      r7      null:0  a0.0        0x2240E500           {ExBSO,A@2,$3} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        shr (8|M0)               r106.0<1>:ud  r83.0<1;1,0>:ud   4:w              
        and (8|M0)               r49.0<1>:d    r75.0<1;1,0>:d    808464432:d              
        mul (8|M0)               r47.0<1>:f    r91.0<1;1,0>:f    r122.0<1;1,0>:f  {Compacted}
        xor (8|M0)               r7.0<2>:b     r121.1<4;1,0>:b   -128:w               {$3.src}
        mov (8|M0)               r48.0<4>:ub   r8.0<2;1,0>:ub                   {I@4}
        bfn.0xF8 (8|M0)          r49.0<1>:ud   r106.0<1;0>:ud    r2.6<0;0>:ud      r49.0<1>:ud      {I@3} // s0&s1|s2
        mad (8|M0)               r45.0<1>:f    acc3.0<1;0>:f     acc1.0<1;0>:f     r47.0<1>:f       {F@1}
        mad (8|M0)               r43.0<1>:f    acc0.0<1;0>:f     acc2.0<1;0>:f     r47.0<1>:f      
        xor (8|M0)               r8.0<2>:b     r121.2<4;1,0>:b   -128:w              
        mov (8|M0)               r68.0<1>:f    r48.0<4;1,0>:b                   {I@3}
        mad (8|M0)               acc2.0<1>:f   r2.7<0;0>:f       r117.0<1;0>:f     r34.2<0>:f      
        mad (8|M0)               acc3.0<1>:f   r2.7<0;0>:f       r117.0<1;0>:f     r34.3<0>:f      
        mad (8|M0)               acc1.0<1>:f   r2.7<0;0>:f       r117.0<1;0>:f     r34.4<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r2.7<0;0>:f       r117.0<1;0>:f     r34.5<0>:f       {Compacted}
        mad (8|M0)               r59.0<1>:f    r2.7<0;0>:f       r117.0<1;0>:f     r34.6<0>:f       {Compacted}
        mad (8|M0)               r124.0<1>:f   r2.7<0;0>:f       r117.0<1;0>:f     r34.7<0>:f      
        mad (8|M0)               r67.0<1>:f    r2.7<0;0>:f       r117.0<1;0>:f     r26.0<0>:f       {Compacted,$14.dst}
        mad (8|M0)               r71.0<1>:f    r2.7<0;0>:f       r117.0<1;0>:f     r26.1<0>:f      
        mad (8|M0)               r64.0<1>:f    r2.7<0;0>:f       r117.0<1;0>:f     r26.2<0>:f      
        mad (8|M0)               r58.0<1>:f    r2.7<0;0>:f       r117.0<1;0>:f     r26.3<0>:f      
        mad (8|M0)               r56.0<1>:f    r2.7<0;0>:f       r117.0<1;0>:f     r26.4<0>:f       {Compacted}
        mad (8|M0)               r82.0<1>:f    r2.7<0;0>:f       r117.0<1;0>:f     r26.5<0>:f       {Compacted}
        mad (8|M0)               r57.0<1>:f    r2.7<0;0>:f       r117.0<1;0>:f     r26.6<0>:f       {Compacted}
        mad (8|M0)               r50.0<1>:f    r2.7<0;0>:f       r117.0<1;0>:f     r26.7<0>:f      
        mov (8|M0)               r117.0<4>:ub  r7.0<2;1,0>:ub                   {F@1}
        add (8|M0)               r49.0<1>:d    r49.0<1;1,0>:d    1616928864:d               {I@3}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r116.0<1;0>:f     r35.2<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r116.0<1;0>:f     r35.3<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r116.0<1;0>:f     r35.4<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r116.0<1;0>:f     r35.5<0>:f       {Compacted}
        mad (8|M0)               r60.0<1>:f    r59.0<1;0>:f      r116.0<1;0>:f     r35.6<0>:f       {Compacted}
        mad (8|M0)               r124.0<1>:f   r124.0<1;0>:f     r116.0<1;0>:f     r35.7<0>:f       {Compacted}
        mad (8|M0)               r59.0<1>:f    r67.0<1;0>:f      r116.0<1;0>:f     r27.0<0>:f       {Compacted}
        mad (8|M0)               r123.0<1>:f   r71.0<1;0>:f      r116.0<1;0>:f     r27.1<0>:f       {Compacted}
        mad (8|M0)               r70.0<1>:f    r64.0<1;0>:f      r116.0<1;0>:f     r27.2<0>:f       {Compacted}
        mad (8|M0)               r67.0<1>:f    r58.0<1;0>:f      r116.0<1;0>:f     r27.3<0>:f       {Compacted}
        mad (8|M0)               r58.0<1>:f    r56.0<1;0>:f      r116.0<1;0>:f     r27.4<0>:f       {Compacted}
        mad (8|M0)               r56.0<1>:f    r82.0<1;0>:f      r116.0<1;0>:f     r27.5<0>:f       {Compacted}
        mad (8|M0)               r65.0<1>:f    r57.0<1;0>:f      r116.0<1;0>:f     r27.6<0>:f       {Compacted}
        mad (8|M0)               r64.0<1>:f    r50.0<1;0>:f      r116.0<1;0>:f     r27.7<0>:f       {Compacted}
        xor (8|M0)               r7.0<2>:b     r121.3<4;1,0>:b   -128:w              
        mov (8|M0)               r76.0<1>:f    r117.0<4;1,0>:b                  {I@3}
        mov (8|M0)               r57.0<4>:ub   r8.0<2;1,0>:ub                   {F@3}
        mov (8|M0)               r122.0<1>:d   r49.0<1;1,0>:d                   {I@3}
        mad (8|M0)               r84.0<1>:f    acc2.0<1;0>:f     r115.0<1;0>:f     r36.2<0>:f       {Compacted}
        mad (8|M0)               r63.0<1>:f    acc3.0<1;0>:f     r115.0<1;0>:f     r36.3<0>:f       {Compacted}
        mad (8|M0)               r62.0<1>:f    acc1.0<1;0>:f     r115.0<1;0>:f     r36.4<0>:f       {Compacted}
        mad (8|M0)               r61.0<1>:f    acc0.0<1;0>:f     r115.0<1;0>:f     r36.5<0>:f       {Compacted}
        mad (8|M0)               r54.0<1>:f    r60.0<1;0>:f      r115.0<1;0>:f     r36.6<0>:f       {Compacted}
        mad (8|M0)               r60.0<1>:f    r124.0<1;0>:f     r115.0<1;0>:f     r36.7<0>:f       {Compacted}
        mad (8|M0)               r59.0<1>:f    r59.0<1;0>:f      r115.0<1;0>:f     r28.0<0>:f       {Compacted}
        mad (8|M0)               r53.0<1>:f    r123.0<1;0>:f     r115.0<1;0>:f     r28.1<0>:f       {Compacted}
        mad (8|M0)               r124.0<1>:f   r70.0<1;0>:f      r115.0<1;0>:f     r28.2<0>:f       {Compacted}
        mad (8|M0)               r123.0<1>:f   r67.0<1;0>:f      r115.0<1;0>:f     r28.3<0>:f       {Compacted}
        mad (8|M0)               r116.0<1>:f   r58.0<1;0>:f      r115.0<1;0>:f     r28.4<0>:f       {Compacted}
        mad (8|M0)               r58.0<1>:f    r56.0<1;0>:f      r115.0<1;0>:f     r28.5<0>:f       {Compacted}
        mad (8|M0)               r56.0<1>:f    r65.0<1;0>:f      r115.0<1;0>:f     r28.6<0>:f       {Compacted}
        mad (8|M0)               r55.0<1>:f    r64.0<1;0>:f      r115.0<1;0>:f     r28.7<0>:f       {Compacted}
        xor (8|M0)               r8.0<2>:b     r49.0<4;1,0>:b    -128:w              
        mov (8|M0)               r86.0<1>:f    r57.0<4;1,0>:b                   {I@3}
        mov (8|M0)               r115.0<4>:ub  r7.0<2;1,0>:ub                   {F@2}
        mov (8|M0)               r112.0<4>:ub  r8.0<2;1,0>:ub                   {I@2}
        xor (8|M0)               r7.0<2>:b     r122.1<4;1,0>:b   -128:w              
        mov (8|M0)               r95.0<1>:f    r115.0<4;1,0>:b                  {I@3}
        xor (8|M0)               r8.0<2>:b     r122.2<4;1,0>:b   -128:w              
        mad (8|M0)               acc2.0<1>:f   r2.7<0;0>:f       r68.0<1;0>:f      r18.0<0>:f       {Compacted,$0.dst}
        mad (8|M0)               acc3.0<1>:f   r2.7<0;0>:f       r68.0<1;0>:f      r18.1<0>:f      
        mad (8|M0)               acc1.0<1>:f   r2.7<0;0>:f       r68.0<1;0>:f      r18.2<0>:f      
        mad (8|M0)               acc0.0<1>:f   r2.7<0;0>:f       r68.0<1;0>:f      r18.3<0>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r76.0<1;0>:f      r19.0<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r76.0<1;0>:f      r19.1<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r76.0<1;0>:f      r19.2<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r76.0<1;0>:f      r19.3<0>:f       {Compacted}
        mad (8|M0)               r67.0<1>:f    r84.0<1;0>:f      r114.0<1;0>:f     r37.2<0>:f       {Compacted}
        mad (8|M0)               r65.0<1>:f    r63.0<1;0>:f      r114.0<1;0>:f     r37.3<0>:f       {Compacted}
        mad (8|M0)               r84.0<1>:f    r62.0<1;0>:f      r114.0<1;0>:f     r37.4<0>:f       {Compacted}
        mad (8|M0)               r83.0<1>:f    r61.0<1;0>:f      r114.0<1;0>:f     r37.5<0>:f       {Compacted}
        mad (8|M0)               r64.0<1>:f    r54.0<1;0>:f      r114.0<1;0>:f     r37.6<0>:f       {Compacted}
        mad (8|M0)               r63.0<1>:f    r60.0<1;0>:f      r114.0<1;0>:f     r37.7<0>:f       {Compacted}
        mad (8|M0)               r62.0<1>:f    r59.0<1;0>:f      r114.0<1;0>:f     r29.0<0>:f       {Compacted}
        mad (8|M0)               r61.0<1>:f    r53.0<1;0>:f      r114.0<1;0>:f     r29.1<0>:f       {Compacted}
        mad (8|M0)               r60.0<1>:f    r124.0<1;0>:f     r114.0<1;0>:f     r29.2<0>:f       {Compacted}
        mad (8|M0)               r54.0<1>:f    r123.0<1;0>:f     r114.0<1;0>:f     r29.3<0>:f       {Compacted}
        mad (8|M0)               r53.0<1>:f    r116.0<1;0>:f     r114.0<1;0>:f     r29.4<0>:f       {Compacted}
        mad (8|M0)               r51.0<1>:f    r58.0<1;0>:f      r114.0<1;0>:f     r29.5<0>:f       {Compacted}
        mad (8|M0)               r50.0<1>:f    r56.0<1;0>:f      r114.0<1;0>:f     r29.6<0>:f       {Compacted}
        mad (8|M0)               r82.0<1>:f    r55.0<1;0>:f      r114.0<1;0>:f     r29.7<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r86.0<1;0>:f      r20.0<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r86.0<1;0>:f      r20.1<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r86.0<1;0>:f      r20.2<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r86.0<1;0>:f      r20.3<0>:f       {Compacted}
        mov (8|M0)               r117.0<4>:ub  r7.0<2;1,0>:ub                   {I@2}
        mad (8|M0)               r102.0<1>:f   r67.0<1;0>:f      r120.0<1;0>:f     r38.2<0>:f       {Compacted}
        mad (8|M0)               r119.0<1>:f   r65.0<1;0>:f      r120.0<1;0>:f     r38.3<0>:f       {Compacted}
        mad (8|M0)               r123.0<1>:f   r84.0<1;0>:f      r120.0<1;0>:f     r38.4<0>:f       {Compacted}
        mad (8|M0)               r124.0<1>:f   r83.0<1;0>:f      r120.0<1;0>:f     r38.5<0>:f       {Compacted}
        mad (8|M0)               r55.0<1>:f    r64.0<1;0>:f      r120.0<1;0>:f     r38.6<0>:f       {Compacted}
        mad (8|M0)               r56.0<1>:f    r63.0<1;0>:f      r120.0<1;0>:f     r38.7<0>:f       {Compacted}
        mad (8|M0)               r57.0<1>:f    r62.0<1;0>:f      r120.0<1;0>:f     r30.0<0>:f       {Compacted,$15.dst}
        mad (8|M0)               r114.0<1>:f   r61.0<1;0>:f      r120.0<1;0>:f     r30.1<0>:f       {Compacted}
        mad (8|M0)               r115.0<1>:f   r60.0<1;0>:f      r120.0<1;0>:f     r30.2<0>:f       {Compacted}
        mad (8|M0)               r116.0<1>:f   r54.0<1;0>:f      r120.0<1;0>:f     r30.3<0>:f       {Compacted}
        mad (8|M0)               r83.0<1>:f    r53.0<1;0>:f      r120.0<1;0>:f     r30.4<0>:f       {Compacted}
        mad (8|M0)               r84.0<1>:f    r51.0<1;0>:f      r120.0<1;0>:f     r30.5<0>:f       {Compacted}
        mad (8|M0)               r85.0<1>:f    r50.0<1;0>:f      r120.0<1;0>:f     r30.6<0>:f       {Compacted}
        mad (8|M0)               r50.0<1>:f    r82.0<1;0>:f      r120.0<1;0>:f     r30.7<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r95.0<1;0>:f      r21.0<0>:f       {Compacted}
        mov (8|M0)               r60.0<1>:f    r112.0<4;1,0>:b                 
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r95.0<1;0>:f      r21.1<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r95.0<1;0>:f      r21.2<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r95.0<1;0>:f      r21.3<0>:f       {Compacted}
        xor (8|M0)               r7.0<2>:b     r122.3<4;1,0>:b   -128:w              
        mad (8|M0)               r105.0<1>:f   r102.0<1;0>:f     r44.0<1;0>:f      r39.2<0>:f       {Compacted}
        mad (8|M0)               r106.0<1>:f   r119.0<1;0>:f     r44.0<1;0>:f      r39.3<0>:f       {Compacted}
        mad (8|M0)               r48.0<1>:f    r123.0<1;0>:f     r44.0<1;0>:f      r39.4<0>:f       {Compacted}
        mad (8|M0)               r53.0<1>:f    r124.0<1;0>:f     r44.0<1;0>:f      r39.5<0>:f       {Compacted}
        mad (8|M0)               r70.0<1>:f    r55.0<1;0>:f      r44.0<1;0>:f      r39.6<0>:f       {Compacted}
        mad (8|M0)               r71.0<1>:f    r56.0<1;0>:f      r44.0<1;0>:f      r39.7<0>:f       {Compacted}
        mad (8|M0)               r72.0<1>:f    r57.0<1;0>:f      r44.0<1;0>:f      r31.0<0>:f       {Compacted}
        mad (8|M0)               r73.0<1>:f    r114.0<1;0>:f     r44.0<1;0>:f      r31.1<0>:f       {Compacted}
        mad (8|M0)               r112.0<1>:f   r115.0<1;0>:f     r44.0<1;0>:f      r31.2<0>:f       {Compacted}
        mad (8|M0)               r114.0<1>:f   r116.0<1;0>:f     r44.0<1;0>:f      r31.3<0>:f       {Compacted}
        mad (8|M0)               r98.0<1>:f    r83.0<1;0>:f      r44.0<1;0>:f      r31.4<0>:f       {Compacted}
        mad (8|M0)               r99.0<1>:f    r84.0<1;0>:f      r44.0<1;0>:f      r31.5<0>:f       {Compacted}
        mad (8|M0)               r100.0<1>:f   r85.0<1;0>:f      r44.0<1;0>:f      r31.6<0>:f       {Compacted}
        mad (8|M0)               r101.0<1>:f   r50.0<1;0>:f      r44.0<1;0>:f      r31.7<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r60.0<1;0>:f      r22.0<0>:f       {Compacted,$1.dst}
        mov (8|M0)               r116.0<1>:f   r117.0<4;1,0>:b                  {I@2}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r60.0<1;0>:f      r22.1<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r60.0<1;0>:f      r22.2<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r60.0<1;0>:f      r22.3<0>:f       {Compacted}
        mov (8|M0)               r49.0<4>:ub   r8.0<2;1,0>:ub                  
        mov (8|M0)               r84.0<4>:ub   r7.0<2;1,0>:ub                   {A@2}
        mad (8|M0)               r82.0<1>:f    r105.0<1;0>:f     r46.0<1;0>:f      r40.2<0>:f       {Compacted}
        mad (8|M0)               r83.0<1>:f    r106.0<1;0>:f     r46.0<1;0>:f      r40.3<0>:f       {Compacted}
        mad (8|M0)               r85.0<1>:f    r48.0<1;0>:f      r46.0<1;0>:f      r40.4<0>:f       {Compacted}
        mad (8|M0)               r93.0<1>:f    r53.0<1;0>:f      r46.0<1;0>:f      r40.5<0>:f       {Compacted}
        mad (8|M0)               r102.0<1>:f   r70.0<1;0>:f      r46.0<1;0>:f      r40.6<0>:f       {Compacted}
        mad (8|M0)               r70.0<1>:f    r71.0<1;0>:f      r46.0<1;0>:f      r40.7<0>:f       {Compacted}
        mad (8|M0)               r71.0<1>:f    r72.0<1;0>:f      r46.0<1;0>:f      r32.0<0>:f       {Compacted}
        mad (8|M0)               r103.0<1>:f   r73.0<1;0>:f      r46.0<1;0>:f      r32.1<0>:f       {Compacted}
        mad (8|M0)               r104.0<1>:f   r112.0<1;0>:f     r46.0<1;0>:f      r32.2<0>:f       {Compacted}
        mad (8|M0)               r105.0<1>:f   r114.0<1;0>:f     r46.0<1;0>:f      r32.3<0>:f       {Compacted}
        mad (8|M0)               r106.0<1>:f   r98.0<1;0>:f      r46.0<1;0>:f      r32.4<0>:f       {Compacted}
        mad (8|M0)               r107.0<1>:f   r99.0<1;0>:f      r46.0<1;0>:f      r32.5<0>:f       {Compacted}
        mad (8|M0)               r108.0<1>:f   r100.0<1;0>:f     r46.0<1;0>:f      r32.6<0>:f       {Compacted}
        mad (8|M0)               r109.0<1>:f   r101.0<1;0>:f     r46.0<1;0>:f      r32.7<0>:f       {Compacted}
        mov (8|M0)               r58.0<1>:f    r49.0<4;1,0>:b                   {I@2}
        shr (8|M0)               r99.0<1>:ud   r81.0<1;1,0>:ud   r3.7<0;1,0>:d    {F@4}
        mad (8|M0)               r98.0<1>:f    acc2.0<1;0>:f     r116.0<1;0>:f     r23.0<0>:f       {Compacted}
        mad (8|M0)               r112.0<1>:f   acc3.0<1;0>:f     r116.0<1;0>:f     r23.1<0>:f       {Compacted}
        mad (8|M0)               r110.0<1>:f   acc1.0<1;0>:f     r116.0<1;0>:f     r23.2<0>:f       {Compacted}
        mad (8|M0)               r101.0<1>:f   acc0.0<1;0>:f     r116.0<1;0>:f     r23.3<0>:f       {Compacted}
(W)     add (1|M0)               r3.7<1>:d     r3.6<0;1,0>:d     r3.0<0;1,0>:d   
(W)     add (1|M0)               r3.6<1>:d     r3.6<0;1,0>:d     r4.0<0;1,0>:d   
        mov (8|M0)               r114.0<1>:f   r84.0<4;1,0>:b                   {I@4}
        mad (8|M0)               r53.0<1>:f    r82.0<1;0>:f      r66.0<1;0>:f      r41.2<0>:f       {Compacted}
        mad (8|M0)               r8.0<1>:f     r83.0<1;0>:f      r66.0<1;0>:f      r41.3<0>:f       {Compacted}
        mad (8|M0)               r124.0<1>:f   r85.0<1;0>:f      r66.0<1;0>:f      r41.4<0>:f       {Compacted}
        mad (8|M0)               r121.0<1>:f   r93.0<1;0>:f      r66.0<1;0>:f      r41.5<0>:f       {Compacted}
        mad (8|M0)               r120.0<1>:f   r102.0<1;0>:f     r66.0<1;0>:f      r41.6<0>:f       {Compacted}
        mad (8|M0)               r93.0<1>:f    r70.0<1;0>:f      r66.0<1;0>:f      r41.7<0>:f       {Compacted}
        mad (8|M0)               r85.0<1>:f    r71.0<1;0>:f      r66.0<1;0>:f      r33.0<0>:f       {Compacted}
        mad (8|M0)               r57.0<1>:f    r103.0<1;0>:f     r66.0<1;0>:f      r33.1<0>:f       {Compacted}
        mad (8|M0)               r56.0<1>:f    r104.0<1;0>:f     r66.0<1;0>:f      r33.2<0>:f       {Compacted}
        mad (8|M0)               r41.0<1>:f    r105.0<1;0>:f     r66.0<1;0>:f      r33.3<0>:f       {Compacted}
        mad (8|M0)               r40.0<1>:f    r106.0<1;0>:f     r66.0<1;0>:f      r33.4<0>:f       {Compacted}
        mad (8|M0)               r37.0<1>:f    r107.0<1;0>:f     r66.0<1;0>:f      r33.5<0>:f       {Compacted}
        mad (8|M0)               r36.0<1>:f    r108.0<1;0>:f     r66.0<1;0>:f      r33.6<0>:f       {Compacted}
        mad (8|M0)               r28.0<1>:f    r109.0<1;0>:f     r66.0<1;0>:f      r33.7<0>:f       {Compacted}
(W)     shl (1|M0)               r3.7<1>:d     r3.7<0;1,0>:d     2:w               {I@2}
(W)     shl (1|M0)               r3.6<1>:d     r3.6<0;1,0>:d     2:w               {I@2}
        mov (8|M0)               r105.0<1>:f   r99.0<4;1,0>:b                  
        mad (8|M0)               acc2.0<1>:f   r98.0<1;0>:f      r58.0<1;0>:f      r24.0<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r112.0<1;0>:f     r58.0<1;0>:f      r24.1<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   r110.0<1;0>:f     r58.0<1;0>:f      r24.2<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r101.0<1;0>:f     r58.0<1;0>:f      r24.3<0>:f       {Compacted}
        mad (8|M0)               r29.0<1>:f    r69.0<1;0>:f      r53.0<1;0>:f      r47.0<1>:f       {Compacted}
        mad (8|M0)               r82.0<1>:f    r77.0<1;0>:f      r8.0<1;0>:f       r47.0<1>:f       {Compacted}
        mad (8|M0)               r115.0<1>:f   r87.0<1;0>:f      r124.0<1;0>:f     r47.0<1>:f       {Compacted}
        mad (8|M0)               r117.0<1>:f   r92.0<1;0>:f      r121.0<1;0>:f     r47.0<1>:f       {Compacted}
        mad (8|M0)               r119.0<1>:f   r96.0<1;0>:f      r120.0<1;0>:f     r47.0<1>:f       {Compacted}
        mad (8|M0)               r120.0<1>:f   r97.0<1;0>:f      r93.0<1;0>:f      r47.0<1>:f       {Compacted}
        mad (8|M0)               r121.0<1>:f   r113.0<1;0>:f     r85.0<1;0>:f      r47.0<1>:f       {Compacted}
        mad (8|M0)               r122.0<1>:f   r118.0<1;0>:f     r57.0<1;0>:f      r47.0<1>:f       {Compacted}
        mad (8|M0)               r123.0<1>:f   r125.0<1;0>:f     r56.0<1;0>:f      r47.0<1>:f       {Compacted}
        mad (8|M0)               r124.0<1>:f   r126.0<1;0>:f     r41.0<1;0>:f      r47.0<1>:f       {Compacted}
        mad (8|M0)               r113.0<1>:f   r127.0<1;0>:f     r40.0<1;0>:f      r47.0<1>:f       {Compacted}
        mad (8|M0)               r118.0<1>:f   r9.0<1;0>:f       r37.0<1;0>:f      r47.0<1>:f       {Compacted}
        mad (8|M0)               r125.0<1>:f   r42.0<1;0>:f      r36.0<1;0>:f      r47.0<1>:f       {Compacted}
        mad (8|M0)               r36.0<1>:f    r52.0<1;0>:f      r28.0<1;0>:f      r47.0<1>:f       {Compacted}
(W)     add (1|M0)               r7.0<1>:d     r3.6<0;1,0>:d     r5.7<0;1,0>:d    {I@1}
        mul (8|M0)               r34.0<1>:f    r91.0<1;1,0>:f    r105.0<1;1,0>:f  {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r114.0<1;0>:f     r25.0<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r114.0<1;0>:f     r25.1<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r114.0<1;0>:f     r25.2<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r114.0<1;0>:f     r25.3<0>:f       {Compacted}
(W)     add (1|M0)               r8.0<1>:d     r3.7<0;1,0>:d     r5.7<0;1,0>:d   
        mad (8|M0)               r40.0<1>:f    r45.0<1;0>:f      acc2.0<1;0>:f     r34.0<1>:f       {Compacted,F@5}
        mad (8|M0)               r39.0<1>:f    r43.0<1;0>:f      acc3.0<1;0>:f     r34.0<1>:f       {Compacted}
        mad (8|M0)               r33.0<1>:f    r29.0<1;0>:f      acc1.0<1;0>:f     r34.0<1>:f       {Compacted}
        mad (8|M0)               r29.0<1>:f    r82.0<1;0>:f      acc0.0<1;0>:f     r34.0<1>:f       {Compacted}
        sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          r50      r8      null:0  a0.0        0x2240E500           {ExBSO,$4} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r42      r7      null:0  a0.0        0x2240E500           {ExBSO,A@3,$5} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     add (1|M0)               r8.0<1>:ud    r8.0<0;1,0>:ud    0x80:uw              {$4.src}
(W)     add (1|M0)               r7.0<1>:ud    r7.0<0;1,0>:ud    0x80:uw              {$5.src}
(W)     send.ugm (1|M0)          r54      r8      null:0  a0.0        0x2240E500           {ExBSO,A@2,$6} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r46      r7      null:0  a0.0        0x2240E500           {ExBSO,A@1,$7} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        shr (8|M0)               r61.0<1>:ud   r74.0<1;1,0>:ud   2:w              
        shr (8|M0)               r110.0<1>:ud  r78.0<1;1,0>:ud   4:w              
        and (8|M0)               r61.0<1>:d    r61.0<1;1,0>:d    808464432:d               {I@2}
        shr (8|M0)               r126.0<1>:ud  r79.0<1;1,0>:ud   4:w              
        bfn.0xF8 (8|M0)          r61.0<1>:ud   r110.0<1;0>:ud    r2.6<0;0>:ud      r61.0<1>:ud      {I@2} // s0&s1|s2
        mad (8|M0)               acc2.0<1>:f   r2.7<0;0>:f       r68.0<1;0>:f      r18.4<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r2.7<0;0>:f       r68.0<1;0>:f      r18.5<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   r2.7<0;0>:f       r68.0<1;0>:f      r18.6<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r2.7<0;0>:f       r68.0<1;0>:f      r18.7<0>:f      
        mad (8|M0)               r32.0<1>:f    r2.7<0;0>:f       r68.0<1;0>:f      r10.0<0>:f       {Compacted,$2.dst}
        mad (8|M0)               r69.0<1>:f    r2.7<0;0>:f       r68.0<1;0>:f      r10.1<0>:f      
        mad (8|M0)               r102.0<1>:f   r2.7<0;0>:f       r68.0<1;0>:f      r10.2<0>:f      
        mad (8|M0)               r59.0<1>:f    r2.7<0;0>:f       r68.0<1;0>:f      r10.3<0>:f      
        mad (8|M0)               r64.0<1>:f    r2.7<0;0>:f       r68.0<1;0>:f      r10.4<0>:f       {Compacted}
        mad (8|M0)               r82.0<1>:f    r2.7<0;0>:f       r68.0<1;0>:f      r10.5<0>:f       {Compacted}
        mad (8|M0)               r62.0<1>:f    r2.7<0;0>:f       r68.0<1;0>:f      r10.6<0>:f       {Compacted}
        mad (8|M0)               r41.0<1>:f    r2.7<0;0>:f       r68.0<1;0>:f      r10.7<0>:f      
        add (8|M0)               r92.0<1>:d    r61.0<1;1,0>:d    1616928864:d               {I@1}
        shr (8|M0)               r61.0<1>:ud   r75.0<1;1,0>:ud   2:w              
        sync.nop                             null                             {Compacted,$7.src}
        xor (8|M0)               r7.0<2>:b     r92.0<4;1,0>:b    -128:w               {I@2}
        xor (8|M0)               r8.0<2>:b     r92.1<4;1,0>:b    -128:w               {$6.src}
        and (8|M0)               r61.0<1>:d    r61.0<1;1,0>:d    808464432:d               {I@3}
        mov (8|M0)               r26.0<4>:ub   r7.0<2;1,0>:ub                   {I@3}
        bfn.0xF8 (8|M0)          r61.0<1>:ud   r126.0<1;0>:ud    r2.6<0;0>:ud      r61.0<1>:ud      {I@2} // s0&s1|s2
        xor (8|M0)               r7.0<2>:b     r92.2<4;1,0>:b    -128:w              
        mov (8|M0)               r28.0<1>:f    r26.0<4;1,0>:b                   {I@3}
        mov (8|M0)               r26.0<4>:ub   r8.0<2;1,0>:ub                   {F@1}
        add (8|M0)               r61.0<1>:d    r61.0<1;1,0>:d    1616928864:d               {I@3}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r76.0<1;0>:f      r19.4<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r76.0<1;0>:f      r19.5<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r76.0<1;0>:f      r19.6<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r76.0<1;0>:f      r19.7<0>:f       {Compacted}
        mad (8|M0)               r9.0<1>:f     r32.0<1;0>:f      r76.0<1;0>:f      r11.0<0>:f       {Compacted}
        mad (8|M0)               r8.0<1>:f     r69.0<1;0>:f      r76.0<1;0>:f      r11.1<0>:f       {Compacted,I@2}
        mad (8|M0)               r127.0<1>:f   r102.0<1;0>:f     r76.0<1;0>:f      r11.2<0>:f       {Compacted}
        mad (8|M0)               r126.0<1>:f   r59.0<1;0>:f      r76.0<1;0>:f      r11.3<0>:f       {Compacted}
        mad (8|M0)               r96.0<1>:f    r64.0<1;0>:f      r76.0<1;0>:f      r11.4<0>:f       {Compacted}
        mad (8|M0)               r78.0<1>:f    r82.0<1;0>:f      r76.0<1;0>:f      r11.5<0>:f       {Compacted}
        mad (8|M0)               r74.0<1>:f    r62.0<1;0>:f      r76.0<1;0>:f      r11.6<0>:f       {Compacted}
        mad (8|M0)               r73.0<1>:f    r41.0<1;0>:f      r76.0<1;0>:f      r11.7<0>:f       {Compacted}
        xor (8|M0)               r27.0<2>:b    r92.3<4;1,0>:b    -128:w              
        mov (8|M0)               r32.0<1>:f    r26.0<4;1,0>:b                  
        mov (8|M0)               r59.0<4>:ub   r7.0<2;1,0>:ub                   {F@6}
        mov (8|M0)               r93.0<1>:d    r61.0<1;1,0>:d                   {I@3}
        mad (8|M0)               r79.0<1>:f    acc2.0<1;0>:f     r86.0<1;0>:f      r20.4<0>:f       {Compacted}
        mad (8|M0)               r77.0<1>:f    acc3.0<1;0>:f     r86.0<1;0>:f      r20.5<0>:f       {Compacted}
        mad (8|M0)               r76.0<1>:f    acc1.0<1;0>:f     r86.0<1;0>:f      r20.6<0>:f       {Compacted}
        mad (8|M0)               r75.0<1>:f    acc0.0<1;0>:f     r86.0<1;0>:f      r20.7<0>:f       {Compacted}
        mad (8|M0)               r71.0<1>:f    r9.0<1;0>:f       r86.0<1;0>:f      r12.0<0>:f       {Compacted}
        mad (8|M0)               r69.0<1>:f    r8.0<1;0>:f       r86.0<1;0>:f      r12.1<0>:f       {Compacted}
        mad (8|M0)               r68.0<1>:f    r127.0<1;0>:f     r86.0<1;0>:f      r12.2<0>:f       {Compacted}
        mad (8|M0)               r41.0<1>:f    r126.0<1;0>:f     r86.0<1;0>:f      r12.3<0>:f       {Compacted}
        mad (8|M0)               r37.0<1>:f    r96.0<1;0>:f      r86.0<1;0>:f      r12.4<0>:f       {Compacted}
        mad (8|M0)               r26.0<1>:f    r78.0<1;0>:f      r86.0<1;0>:f      r12.5<0>:f       {Compacted}
        mad (8|M0)               r9.0<1>:f     r74.0<1;0>:f      r86.0<1;0>:f      r12.6<0>:f       {Compacted}
        mad (8|M0)               r7.0<1>:f     r73.0<1;0>:f      r86.0<1;0>:f      r12.7<0>:f       {Compacted,I@2}
        xor (8|M0)               r8.0<2>:b     r61.0<4;1,0>:b    -128:w               {F@7}
        mov (8|M0)               r38.0<1>:f    r59.0<4;1,0>:b                  
        mov (8|M0)               r78.0<4>:ub   r27.0<2;1,0>:ub                  {F@4}
        mov (8|M0)               r112.0<4>:ub  r8.0<2;1,0>:ub                   {I@2}
        mov (8|M0)               r59.0<1>:f    r78.0<4;1,0>:b                   {I@2}
        xor (8|M0)               r8.0<2>:b     r93.2<4;1,0>:b    -128:w              
        mad (8|M0)               acc2.0<1>:f   r2.7<0;0>:f       r28.0<1;0>:f      r50.0<0>:f       {Compacted,$4.dst}
        mad (8|M0)               acc3.0<1>:f   r2.7<0;0>:f       r28.0<1;0>:f      r50.1<0>:f      
        mad (8|M0)               acc1.0<1>:f   r2.7<0;0>:f       r28.0<1;0>:f      r50.2<0>:f      
        mad (8|M0)               acc0.0<1>:f   r2.7<0;0>:f       r28.0<1;0>:f      r50.3<0>:f      
        mad (8|M0)               r87.0<1>:f    r2.7<0;0>:f       r28.0<1;0>:f      r50.4<0>:f       {Compacted}
        mad (8|M0)               r85.0<1>:f    r2.7<0;0>:f       r28.0<1;0>:f      r50.5<0>:f       {Compacted}
        mad (8|M0)               r84.0<1>:f    r2.7<0;0>:f       r28.0<1;0>:f      r50.6<0>:f       {Compacted}
        mad (8|M0)               r83.0<1>:f    r2.7<0;0>:f       r28.0<1;0>:f      r50.7<0>:f      
        mad (8|M0)               r82.0<1>:f    r2.7<0;0>:f       r28.0<1;0>:f      r42.0<0>:f       {Compacted,$5.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r32.0<1;0>:f      r51.0<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r32.0<1;0>:f      r51.1<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r32.0<1;0>:f      r51.2<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r32.0<1;0>:f      r51.3<0>:f       {Compacted}
        mad (8|M0)               r96.0<1>:f    r87.0<1;0>:f      r32.0<1;0>:f      r51.4<0>:f       {Compacted,F@7}
        mad (8|M0)               r87.0<1>:f    r85.0<1;0>:f      r32.0<1;0>:f      r51.5<0>:f       {Compacted,F@7}
        mad (8|M0)               r74.0<1>:f    r84.0<1;0>:f      r32.0<1;0>:f      r51.6<0>:f       {Compacted,F@7}
        mad (8|M0)               r73.0<1>:f    r83.0<1;0>:f      r32.0<1;0>:f      r51.7<0>:f       {Compacted,F@7}
        mad (8|M0)               r72.0<1>:f    r82.0<1;0>:f      r32.0<1;0>:f      r43.0<0>:f       {Compacted,F@7}
        mad (8|M0)               r70.0<1>:f    r79.0<1;0>:f      r95.0<1;0>:f      r21.4<0>:f       {Compacted}
        mad (8|M0)               r86.0<1>:f    r77.0<1;0>:f      r95.0<1;0>:f      r21.5<0>:f       {Compacted}
        mad (8|M0)               r85.0<1>:f    r76.0<1;0>:f      r95.0<1;0>:f      r21.6<0>:f       {Compacted}
        mad (8|M0)               r84.0<1>:f    r75.0<1;0>:f      r95.0<1;0>:f      r21.7<0>:f       {Compacted}
        mad (8|M0)               r83.0<1>:f    r71.0<1;0>:f      r95.0<1;0>:f      r13.0<0>:f       {Compacted}
        mad (8|M0)               r82.0<1>:f    r69.0<1;0>:f      r95.0<1;0>:f      r13.1<0>:f       {Compacted}
        mad (8|M0)               r79.0<1>:f    r68.0<1;0>:f      r95.0<1;0>:f      r13.2<0>:f       {Compacted}
        mad (8|M0)               r77.0<1>:f    r41.0<1;0>:f      r95.0<1;0>:f      r13.3<0>:f       {Compacted}
        mad (8|M0)               r76.0<1>:f    r37.0<1;0>:f      r95.0<1;0>:f      r13.4<0>:f       {Compacted}
        mad (8|M0)               r75.0<1>:f    r26.0<1;0>:f      r95.0<1;0>:f      r13.5<0>:f       {Compacted}
        mad (8|M0)               r69.0<1>:f    r9.0<1;0>:f       r95.0<1;0>:f      r13.6<0>:f       {Compacted}
        mad (8|M0)               r71.0<1>:f    r7.0<1;0>:f       r95.0<1;0>:f      r13.7<0>:f       {Compacted}
        xor (8|M0)               r7.0<2>:b     r93.1<4;1,0>:b    -128:w               {F@1}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r38.0<1;0>:f      r52.0<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r38.0<1;0>:f      r52.1<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r38.0<1;0>:f      r52.2<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r38.0<1;0>:f      r52.3<0>:f       {Compacted}
        mad (8|M0)               r64.0<1>:f    r96.0<1;0>:f      r38.0<1;0>:f      r52.4<0>:f       {Compacted}
        mad (8|M0)               r41.0<1>:f    r87.0<1;0>:f      r38.0<1;0>:f      r52.5<0>:f       {Compacted}
        mad (8|M0)               r37.0<1>:f    r74.0<1;0>:f      r38.0<1;0>:f      r52.6<0>:f       {Compacted}
        mad (8|M0)               r35.0<1>:f    r73.0<1;0>:f      r38.0<1;0>:f      r52.7<0>:f       {Compacted}
        mad (8|M0)               r9.0<1>:f     r72.0<1;0>:f      r38.0<1;0>:f      r44.0<0>:f       {Compacted}
        mov (8|M0)               r126.0<4>:ub  r7.0<2;1,0>:ub                   {I@1}
        mad (8|M0)               r70.0<1>:f    r70.0<1;0>:f      r60.0<1;0>:f      r22.4<0>:f       {Compacted}
        mad (8|M0)               r72.0<1>:f    r86.0<1;0>:f      r60.0<1;0>:f      r22.5<0>:f       {Compacted}
        mad (8|M0)               r73.0<1>:f    r85.0<1;0>:f      r60.0<1;0>:f      r22.6<0>:f       {Compacted}
        mad (8|M0)               r74.0<1>:f    r84.0<1;0>:f      r60.0<1;0>:f      r22.7<0>:f       {Compacted}
        mad (8|M0)               r26.0<1>:f    r83.0<1;0>:f      r60.0<1;0>:f      r14.0<0>:f       {Compacted,$3.dst}
        mad (8|M0)               r95.0<1>:f    r82.0<1;0>:f      r60.0<1;0>:f      r14.1<0>:f       {Compacted}
        mad (8|M0)               r96.0<1>:f    r79.0<1;0>:f      r60.0<1;0>:f      r14.2<0>:f       {Compacted}
        mad (8|M0)               r97.0<1>:f    r77.0<1;0>:f      r60.0<1;0>:f      r14.3<0>:f       {Compacted}
        mad (8|M0)               r98.0<1>:f    r76.0<1;0>:f      r60.0<1;0>:f      r14.4<0>:f       {Compacted}
        mad (8|M0)               r99.0<1>:f    r75.0<1;0>:f      r60.0<1;0>:f      r14.5<0>:f       {Compacted}
        mad (8|M0)               r100.0<1>:f   r69.0<1;0>:f      r60.0<1;0>:f      r14.6<0>:f       {Compacted}
        mad (8|M0)               r102.0<1>:f   r71.0<1;0>:f      r60.0<1;0>:f      r14.7<0>:f       {Compacted}
        mad (8|M0)               r101.0<1>:f   acc2.0<1;0>:f     r59.0<1;0>:f      r53.0<0>:f       {Compacted}
        mov (8|M0)               r84.0<1>:f    r112.0<4;1,0>:b                 
        mad (8|M0)               r127.0<1>:f   acc3.0<1;0>:f     r59.0<1;0>:f      r53.1<0>:f       {Compacted}
        mad (8|M0)               r60.0<1>:f    acc1.0<1;0>:f     r59.0<1;0>:f      r53.2<0>:f       {Compacted}
        mad (8|M0)               r61.0<1>:f    acc0.0<1;0>:f     r59.0<1;0>:f      r53.3<0>:f       {Compacted}
        mad (8|M0)               r62.0<1>:f    r64.0<1;0>:f      r59.0<1;0>:f      r53.4<0>:f       {Compacted}
        mad (8|M0)               r63.0<1>:f    r41.0<1;0>:f      r59.0<1;0>:f      r53.5<0>:f       {Compacted}
        mad (8|M0)               r64.0<1>:f    r37.0<1;0>:f      r59.0<1;0>:f      r53.6<0>:f       {Compacted}
        mad (8|M0)               r65.0<1>:f    r35.0<1;0>:f      r59.0<1;0>:f      r53.7<0>:f       {Compacted}
        mad (8|M0)               r66.0<1>:f    r9.0<1;0>:f       r59.0<1;0>:f      r45.0<0>:f       {Compacted}
        xor (8|M0)               r7.0<2>:b     r93.3<4;1,0>:b    -128:w              
        mov (8|M0)               r85.0<1>:f    r126.0<4;1,0>:b                  {I@2}
        mov (8|M0)               r68.0<4>:ub   r8.0<2;1,0>:ub                  
        mad (8|M0)               acc3.0<1>:f   r70.0<1;0>:f      r116.0<1;0>:f     r23.4<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   r72.0<1;0>:f      r116.0<1;0>:f     r23.5<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r73.0<1;0>:f      r116.0<1;0>:f     r23.6<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   r74.0<1;0>:f      r116.0<1;0>:f     r23.7<0>:f       {Compacted}
        mad (8|M0)               r71.0<1>:f    r26.0<1;0>:f      r116.0<1;0>:f     r15.0<0>:f       {Compacted}
        mad (8|M0)               r72.0<1>:f    r95.0<1;0>:f      r116.0<1;0>:f     r15.1<0>:f       {Compacted}
        mad (8|M0)               r73.0<1>:f    r96.0<1;0>:f      r116.0<1;0>:f     r15.2<0>:f       {Compacted}
        mad (8|M0)               r86.0<1>:f    r97.0<1;0>:f      r116.0<1;0>:f     r15.3<0>:f       {Compacted}
        mad (8|M0)               r95.0<1>:f    r98.0<1;0>:f      r116.0<1;0>:f     r15.4<0>:f       {Compacted}
        mad (8|M0)               r96.0<1>:f    r99.0<1;0>:f      r116.0<1;0>:f     r15.5<0>:f       {Compacted}
        mad (8|M0)               r97.0<1>:f    r100.0<1;0>:f     r116.0<1;0>:f     r15.6<0>:f       {Compacted}
        mad (8|M0)               r30.0<1>:f    r102.0<1;0>:f     r116.0<1;0>:f     r15.7<0>:f       {Compacted}
        mad (8|M0)               r9.0<1>:f     r101.0<1;0>:f     r84.0<1;0>:f      r54.0<0>:f       {Compacted,$6.dst}
        mad (8|M0)               r26.0<1>:f    r127.0<1;0>:f     r84.0<1;0>:f      r54.1<0>:f       {Compacted}
        mad (8|M0)               r27.0<1>:f    r60.0<1;0>:f      r84.0<1;0>:f      r54.2<0>:f       {Compacted}
        mad (8|M0)               r31.0<1>:f    r61.0<1;0>:f      r84.0<1;0>:f      r54.3<0>:f       {Compacted}
        mad (8|M0)               r35.0<1>:f    r62.0<1;0>:f      r84.0<1;0>:f      r54.4<0>:f       {Compacted}
        mad (8|M0)               r37.0<1>:f    r63.0<1;0>:f      r84.0<1;0>:f      r54.5<0>:f       {Compacted}
        mad (8|M0)               r41.0<1>:f    r64.0<1;0>:f      r84.0<1;0>:f      r54.6<0>:f       {Compacted}
        mad (8|M0)               r60.0<1>:f    r65.0<1;0>:f      r84.0<1;0>:f      r54.7<0>:f       {Compacted}
        mad (8|M0)               r61.0<1>:f    r66.0<1;0>:f      r84.0<1;0>:f      r46.0<0>:f       {Compacted,$7.dst}
        shr (8|M0)               r76.0<1>:ud   r81.0<1;1,0>:ud   r3.5<0;1,0>:d   
        mad (8|M0)               r62.0<1>:f    acc3.0<1;0>:f     r58.0<1;0>:f      r24.4<0>:f       {Compacted}
        mad (8|M0)               r63.0<1>:f    acc1.0<1;0>:f     r58.0<1;0>:f      r24.5<0>:f       {Compacted}
        mad (8|M0)               r64.0<1>:f    acc0.0<1;0>:f     r58.0<1;0>:f      r24.6<0>:f       {Compacted}
        mad (8|M0)               r65.0<1>:f    acc2.0<1;0>:f     r58.0<1;0>:f      r24.7<0>:f       {Compacted}
        mad (8|M0)               r66.0<1>:f    r71.0<1;0>:f      r58.0<1;0>:f      r16.0<0>:f       {Compacted}
        mad (8|M0)               r67.0<1>:f    r72.0<1;0>:f      r58.0<1;0>:f      r16.1<0>:f       {Compacted}
        mad (8|M0)               r69.0<1>:f    r73.0<1;0>:f      r58.0<1;0>:f      r16.2<0>:f       {Compacted}
        mad (8|M0)               r70.0<1>:f    r86.0<1;0>:f      r58.0<1;0>:f      r16.3<0>:f       {Compacted}
        mad (8|M0)               r71.0<1>:f    r95.0<1;0>:f      r58.0<1;0>:f      r16.4<0>:f       {Compacted}
        mad (8|M0)               r72.0<1>:f    r96.0<1;0>:f      r58.0<1;0>:f      r16.5<0>:f       {Compacted}
        mad (8|M0)               r73.0<1>:f    r97.0<1;0>:f      r58.0<1;0>:f      r16.6<0>:f       {Compacted}
        mad (8|M0)               r74.0<1>:f    r30.0<1;0>:f      r58.0<1;0>:f      r16.7<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r9.0<1;0>:f       r85.0<1;0>:f      r55.0<0>:f       {Compacted}
        mov (8|M0)               r30.0<1>:f    r68.0<4;1,0>:b                   {I@2}
        mov (8|M0)               r58.0<4>:ub   r7.0<2;1,0>:ub                   {F@3}
        mad (8|M0)               r78.0<1>:f    r26.0<1;0>:f      r85.0<1;0>:f      r55.1<0>:f       {Compacted}
        mad (8|M0)               r77.0<1>:f    r27.0<1;0>:f      r85.0<1;0>:f      r55.2<0>:f       {Compacted}
        mad (8|M0)               r68.0<1>:f    r31.0<1;0>:f      r85.0<1;0>:f      r55.3<0>:f       {Compacted}
        mad (8|M0)               r35.0<1>:f    r35.0<1;0>:f      r85.0<1;0>:f      r55.4<0>:f       {Compacted}
        mad (8|M0)               r26.0<1>:f    r37.0<1;0>:f      r85.0<1;0>:f      r55.5<0>:f       {Compacted}
        mad (8|M0)               r9.0<1>:f     r41.0<1;0>:f      r85.0<1;0>:f      r55.6<0>:f       {Compacted}
        mad (8|M0)               r8.0<1>:f     r60.0<1;0>:f      r85.0<1;0>:f      r55.7<0>:f       {Compacted}
        mad (8|M0)               r7.0<1>:f     r61.0<1;0>:f      r85.0<1;0>:f      r47.0<0>:f       {Compacted,I@1}
        mov (8|M0)               r86.0<1>:f    r76.0<4;1,0>:b                  
        mad (8|M0)               r83.0<1>:f    acc3.0<1;0>:f     r30.0<1;0>:f      r56.0<0>:f       {Compacted,F@7}
        mad (8|M0)               acc3.0<1>:f   r62.0<1;0>:f      r114.0<1;0>:f     r25.4<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   r63.0<1;0>:f      r114.0<1;0>:f     r25.5<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r64.0<1;0>:f      r114.0<1;0>:f     r25.6<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   r65.0<1;0>:f      r114.0<1;0>:f     r25.7<0>:f       {Compacted}
        mad (8|M0)               r104.0<1>:f   r66.0<1;0>:f      r114.0<1;0>:f     r17.0<0>:f       {Compacted}
        mad (8|M0)               r61.0<1>:f    r67.0<1;0>:f      r114.0<1;0>:f     r17.1<0>:f       {Compacted}
        mad (8|M0)               r60.0<1>:f    r69.0<1;0>:f      r114.0<1;0>:f     r17.2<0>:f       {Compacted}
        mad (8|M0)               r25.0<1>:f    r70.0<1;0>:f      r114.0<1;0>:f     r17.3<0>:f       {Compacted}
        mad (8|M0)               r24.0<1>:f    r71.0<1;0>:f      r114.0<1;0>:f     r17.4<0>:f       {Compacted}
        mad (8|M0)               r21.0<1>:f    r72.0<1;0>:f      r114.0<1;0>:f     r17.5<0>:f       {Compacted}
        mad (8|M0)               r20.0<1>:f    r73.0<1;0>:f      r114.0<1;0>:f     r17.6<0>:f       {Compacted}
        mad (8|M0)               r101.0<1>:f   r74.0<1;0>:f      r114.0<1;0>:f     r17.7<0>:f       {Compacted}
        mov (8|M0)               r126.0<1>:f   r58.0<4;1,0>:b                  
        mad (8|M0)               r67.0<1>:f    r78.0<1;0>:f      r30.0<1;0>:f      r56.1<0>:f       {Compacted}
        mad (8|M0)               r66.0<1>:f    r77.0<1;0>:f      r30.0<1;0>:f      r56.2<0>:f       {Compacted}
        mad (8|M0)               r65.0<1>:f    r68.0<1;0>:f      r30.0<1;0>:f      r56.3<0>:f       {Compacted}
        mad (8|M0)               r64.0<1>:f    r35.0<1;0>:f      r30.0<1;0>:f      r56.4<0>:f       {Compacted}
        mad (8|M0)               r58.0<1>:f    r26.0<1;0>:f      r30.0<1;0>:f      r56.5<0>:f       {Compacted}
        mad (8|M0)               r41.0<1>:f    r9.0<1;0>:f       r30.0<1;0>:f      r56.6<0>:f       {Compacted}
        mad (8|M0)               r37.0<1>:f    r8.0<1;0>:f       r30.0<1;0>:f      r56.7<0>:f       {Compacted}
        mad (8|M0)               r35.0<1>:f    r7.0<1;0>:f       r30.0<1;0>:f      r48.0<0>:f       {Compacted}
        mul (8|M0)               r18.0<1>:f    r91.0<1;1,0>:f    r86.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r68.0<1>:f    r115.0<1;0>:f     acc3.0<1;0>:f     r34.0<1>:f       {Compacted}
        mad (8|M0)               r62.0<1>:f    r117.0<1;0>:f     acc1.0<1;0>:f     r34.0<1>:f       {Compacted}
        mad (8|M0)               r103.0<1>:f   r119.0<1;0>:f     acc0.0<1;0>:f     r34.0<1>:f       {Compacted}
        mad (8|M0)               r70.0<1>:f    r120.0<1;0>:f     acc2.0<1;0>:f     r34.0<1>:f       {Compacted}
        mad (8|M0)               r31.0<1>:f    r121.0<1;0>:f     r104.0<1;0>:f     r34.0<1>:f       {Compacted}
        mad (8|M0)               r11.0<1>:f    r122.0<1;0>:f     r61.0<1;0>:f      r34.0<1>:f       {Compacted}
        mad (8|M0)               r10.0<1>:f    r123.0<1;0>:f     r60.0<1;0>:f      r34.0<1>:f       {Compacted}
        mad (8|M0)               r9.0<1>:f     r124.0<1;0>:f     r25.0<1;0>:f      r34.0<1>:f       {Compacted}
        mad (8|M0)               r8.0<1>:f     r113.0<1;0>:f     r24.0<1;0>:f      r34.0<1>:f       {Compacted}
        mad (8|M0)               r7.0<1>:f     r118.0<1;0>:f     r21.0<1;0>:f      r34.0<1>:f       {Compacted}
        mad (8|M0)               r127.0<1>:f   r125.0<1;0>:f     r20.0<1;0>:f      r34.0<1>:f       {Compacted}
        mad (8|M0)               r20.0<1>:f    r36.0<1;0>:f      r101.0<1;0>:f     r34.0<1>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r83.0<1;0>:f      r126.0<1;0>:f     r57.0<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   r67.0<1;0>:f      r126.0<1;0>:f     r57.1<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r66.0<1;0>:f      r126.0<1;0>:f     r57.2<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   r65.0<1;0>:f      r126.0<1;0>:f     r57.3<0>:f       {Compacted}
        mad (8|M0)               r100.0<1>:f   r64.0<1;0>:f      r126.0<1;0>:f     r57.4<0>:f       {Compacted}
        mad (8|M0)               r93.0<1>:f    r58.0<1;0>:f      r126.0<1;0>:f     r57.5<0>:f       {Compacted}
        mad (8|M0)               r92.0<1>:f    r41.0<1;0>:f      r126.0<1;0>:f     r57.6<0>:f       {Compacted}
        mad (8|M0)               r61.0<1>:f    r37.0<1;0>:f      r126.0<1;0>:f     r57.7<0>:f       {Compacted}
        mad (8|M0)               r60.0<1>:f    r35.0<1;0>:f      r126.0<1;0>:f     r49.0<0>:f       {Compacted}
        mad (8|M0)               r112.0<1>:f   r2.7<0;0>:f       r28.0<1;0>:f      r42.1<0>:f      
        mad (8|M0)               r119.0<1>:f   r2.7<0;0>:f       r28.0<1;0>:f      r42.2<0>:f      
        mad (8|M0)               r12.0<1>:f    r2.7<0;0>:f       r28.0<1;0>:f      r42.3<0>:f      
        mad (8|M0)               r25.0<1>:f    r2.7<0;0>:f       r28.0<1;0>:f      r42.4<0>:f       {Compacted}
        mad (8|M0)               r36.0<1>:f    r2.7<0;0>:f       r28.0<1;0>:f      r42.5<0>:f       {Compacted}
        mad (8|M0)               r52.0<1>:f    r2.7<0;0>:f       r28.0<1;0>:f      r42.6<0>:f       {Compacted}
        mad (8|M0)               r50.0<1>:f    r2.7<0;0>:f       r28.0<1;0>:f      r42.7<0>:f      
        mad (8|M0)               r95.0<1>:f    r40.0<1;0>:f      acc3.0<1;0>:f     r18.0<1>:f       {Compacted}
        mad (8|M0)               r96.0<1>:f    r39.0<1;0>:f      acc1.0<1;0>:f     r18.0<1>:f       {Compacted}
        mad (8|M0)               r97.0<1>:f    r33.0<1;0>:f      acc0.0<1;0>:f     r18.0<1>:f       {Compacted}
        mad (8|M0)               r98.0<1>:f    r29.0<1;0>:f      acc2.0<1;0>:f     r18.0<1>:f       {Compacted}
        mad (8|M0)               r99.0<1>:f    r68.0<1;0>:f      r100.0<1;0>:f     r18.0<1>:f       {Compacted}
        mad (8|M0)               r100.0<1>:f   r62.0<1;0>:f      r93.0<1;0>:f      r18.0<1>:f       {Compacted}
        mad (8|M0)               r101.0<1>:f   r103.0<1;0>:f     r92.0<1;0>:f      r18.0<1>:f       {Compacted}
        mad (8|M0)               r102.0<1>:f   r70.0<1;0>:f      r61.0<1;0>:f      r18.0<1>:f       {Compacted}
        mad (8|M0)               r103.0<1>:f   r31.0<1;0>:f      r60.0<1;0>:f      r18.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r112.0<1;0>:f     r32.0<1;0>:f      r43.1<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   r119.0<1;0>:f     r32.0<1;0>:f      r43.2<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   r12.0<1;0>:f      r32.0<1;0>:f      r43.3<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r25.0<1;0>:f      r32.0<1;0>:f      r43.4<0>:f       {Compacted}
        mad (8|M0)               r53.0<1>:f    r36.0<1;0>:f      r32.0<1;0>:f      r43.5<0>:f       {Compacted}
        mad (8|M0)               r51.0<1>:f    r52.0<1;0>:f      r32.0<1;0>:f      r43.6<0>:f       {Compacted}
        mad (8|M0)               r29.0<1>:f    r50.0<1;0>:f      r32.0<1;0>:f      r43.7<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r38.0<1;0>:f      r44.1<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r38.0<1;0>:f      r44.2<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r38.0<1;0>:f      r44.3<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r38.0<1;0>:f      r44.4<0>:f       {Compacted}
        mad (8|M0)               r33.0<1>:f    r53.0<1;0>:f      r38.0<1;0>:f      r44.5<0>:f       {Compacted,F@7}
        mad (8|M0)               r32.0<1>:f    r51.0<1;0>:f      r38.0<1;0>:f      r44.6<0>:f       {Compacted,F@7}
        mad (8|M0)               r15.0<1>:f    r29.0<1;0>:f      r38.0<1;0>:f      r44.7<0>:f       {Compacted,F@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r59.0<1;0>:f      r45.1<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r59.0<1;0>:f      r45.2<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r59.0<1;0>:f      r45.3<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r59.0<1;0>:f      r45.4<0>:f       {Compacted}
        mad (8|M0)               r17.0<1>:f    r33.0<1;0>:f      r59.0<1;0>:f      r45.5<0>:f       {Compacted,F@7}
        mad (8|M0)               r16.0<1>:f    r32.0<1;0>:f      r59.0<1;0>:f      r45.6<0>:f       {Compacted,F@7}
        mad (8|M0)               r121.0<1>:f   r15.0<1;0>:f      r59.0<1;0>:f      r45.7<0>:f       {Compacted,F@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r84.0<1;0>:f      r46.1<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r84.0<1;0>:f      r46.2<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r84.0<1;0>:f      r46.3<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r84.0<1;0>:f      r46.4<0>:f       {Compacted}
        mad (8|M0)               r123.0<1>:f   r17.0<1;0>:f      r84.0<1;0>:f      r46.5<0>:f       {Compacted,F@7}
        mad (8|M0)               r122.0<1>:f   r16.0<1;0>:f      r84.0<1;0>:f      r46.6<0>:f       {Compacted,F@7}
        mad (8|M0)               r113.0<1>:f   r121.0<1;0>:f     r84.0<1;0>:f      r46.7<0>:f       {Compacted,F@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r85.0<1;0>:f      r47.1<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r85.0<1;0>:f      r47.2<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r85.0<1;0>:f      r47.3<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r85.0<1;0>:f      r47.4<0>:f       {Compacted}
        mad (8|M0)               r115.0<1>:f   r123.0<1;0>:f     r85.0<1;0>:f      r47.5<0>:f       {Compacted,F@7}
        mad (8|M0)               r114.0<1>:f   r122.0<1;0>:f     r85.0<1;0>:f      r47.6<0>:f       {Compacted,F@7}
        mad (8|M0)               r104.0<1>:f   r113.0<1;0>:f     r85.0<1;0>:f      r47.7<0>:f       {Compacted,F@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r30.0<1;0>:f      r48.1<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r30.0<1;0>:f      r48.2<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r30.0<1;0>:f      r48.3<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r30.0<1;0>:f      r48.4<0>:f       {Compacted}
        mad (8|M0)               r106.0<1>:f   r115.0<1;0>:f     r30.0<1;0>:f      r48.5<0>:f       {Compacted,F@7}
        mad (8|M0)               r105.0<1>:f   r114.0<1;0>:f     r30.0<1;0>:f      r48.6<0>:f       {Compacted,F@7}
        mad (8|M0)               r73.0<1>:f    r104.0<1;0>:f     r30.0<1;0>:f      r48.7<0>:f       {Compacted,F@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r126.0<1;0>:f     r49.1<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r126.0<1;0>:f     r49.2<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r126.0<1;0>:f     r49.3<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r126.0<1;0>:f     r49.4<0>:f       {Compacted}
        mad (8|M0)               r77.0<1>:f    r106.0<1;0>:f     r126.0<1;0>:f     r49.5<0>:f       {Compacted,F@7}
        mad (8|M0)               r76.0<1>:f    r105.0<1;0>:f     r126.0<1;0>:f     r49.6<0>:f       {Compacted,F@7}
        mad (8|M0)               r72.0<1>:f    r73.0<1;0>:f      r126.0<1;0>:f     r49.7<0>:f       {Compacted,F@7}
        mad (8|M0)               r104.0<1>:f   r11.0<1;0>:f      acc0.0<1;0>:f     r18.0<1>:f       {Compacted}
        mad (8|M0)               r105.0<1>:f   r10.0<1;0>:f      acc1.0<1;0>:f     r18.0<1>:f       {Compacted}
        mad (8|M0)               r106.0<1>:f   r9.0<1;0>:f       acc2.0<1;0>:f     r18.0<1>:f       {Compacted}
        mad (8|M0)               r107.0<1>:f   r8.0<1;0>:f       acc3.0<1;0>:f     r18.0<1>:f       {Compacted}
        mad (8|M0)               r108.0<1>:f   r7.0<1;0>:f       r77.0<1;0>:f      r18.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r109.0<1>:f   r127.0<1;0>:f     r76.0<1;0>:f      r18.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r110.0<1>:f   r20.0<1;0>:f      r72.0<1;0>:f      r18.0<1>:f       {Compacted,F@7}
(~f0.1) goto (8|M0)                          L9416                  L9416                
L9392:
(W)     add (1|M0)               r2.3<1>:d     r2.3<0;1,0>:d     1:w               {Compacted}
(W)     jmpi                                 L1088                                
L9416:
        join (8|M0)                          L9496                                
L9432:
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r3.4<0;1,0>:d     0:w              
(~f1.1) goto (8|M0)                          L9496                  L9496                
L9464:
(W)     add (1|M0)               r3.4<1>:d     r3.4<0;1,0>:d     1:w              
(W)     jmpi                                 L896                                
L9496:
        join (8|M0)                          L20176                                
L9512:
(W)     shl (1|M0)               r2.0<1>:d     r2.0<0;1,0>:d     7:w               {Compacted}
        shl (8|M0)               r17.0<1>:d    r88.0<1;1,0>:d    2:w               {Compacted}
        add (8|M0)               r40.0<1>:d    r2.0<0;1,0>:d     r17.0<1;1,0>:d   {Compacted,I@1}
        add3 (8|M0)              r39.0<1>:d    r2.0<0;0>:d       r17.0<1;0>:d      512:w              
        add3 (8|M0)              r38.0<1>:d    r2.0<0;0>:d       r17.0<1;0>:d      1024:w              
        add3 (8|M0)              r37.0<1>:d    r2.0<0;0>:d       r17.0<1;0>:d      1536:w              
        add3 (8|M0)              r36.0<1>:d    r2.0<0;0>:d       r17.0<1;0>:d      2048:w              
        add3 (8|M0)              r35.0<1>:d    r2.0<0;0>:d       r17.0<1;0>:d      2560:w              
        add3 (8|M0)              r34.0<1>:d    r2.0<0;0>:d       r17.0<1;0>:d      3072:w              
        add3 (8|M0)              r33.0<1>:d    r2.0<0;0>:d       r17.0<1;0>:d      3584:w              
        add3 (8|M0)              r32.0<1>:d    r2.0<0;0>:d       r17.0<1;0>:d      4096:w              
        add3 (8|M0)              r31.0<1>:d    r2.0<0;0>:d       r17.0<1;0>:d      4608:w              
        add3 (8|M0)              r30.0<1>:d    r2.0<0;0>:d       r17.0<1;0>:d      5120:w              
        add3 (8|M0)              r29.0<1>:d    r2.0<0;0>:d       r17.0<1;0>:d      5632:w              
        add3 (8|M0)              r28.0<1>:d    r2.0<0;0>:d       r17.0<1;0>:d      6144:w              
        add3 (8|M0)              r27.0<1>:d    r2.0<0;0>:d       r17.0<1;0>:d      6656:w              
        add3 (8|M0)              r26.0<1>:d    r2.0<0;0>:d       r17.0<1;0>:d      7168:w              
        add3 (8|M0)              r25.0<1>:d    r2.0<0;0>:d       r17.0<1;0>:d      7680:w              
        send.slm (8|M0)          null     r40     r95:1   0x0            0x02000504           {$8} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r39     r96:1   0x0            0x02000504           {$9} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r38     r97:1   0x0            0x02000504           {$10} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r37     r98:1   0x0            0x02000504           {$11} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r36     r99:1   0x0            0x02000504           {$12} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r35     r100:1  0x0            0x02000504           {A@7,$13} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r34     r101:1  0x0            0x02000504           {A@7,$14} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r33     r102:1  0x0            0x02000504           {A@7,$15} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r32     r103:1  0x0            0x02000504           {A@7,$0} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r31     r104:1  0x0            0x02000504           {A@7,$1} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r30     r105:1  0x0            0x02000504           {A@6,$2} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r29     r106:1  0x0            0x02000504           {A@5,$3} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r28     r107:1  0x0            0x02000504           {A@4,$4} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r27     r108:1  0x0            0x02000504           {A@3,$5} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r26     r109:1  0x0            0x02000504           {A@2,$6} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r25     r110:1  0x0            0x02000504           {A@1,$7} // wr:1+1, rd:0; store.slm.d32.a32
(W)     send.slm (1|M0)          r94      r89     null:0  0x0            0x0210001F           {$8} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r12.2<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r12.10<1>:ub  r89.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r94.0<1;1,0>:ud                  {$8.dst}
(W)     send.gtwy (1|M0)         null     r12     null:0  0x0            0x02000004           {A@2,$9} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        mov (8|M0)               r10.0<1>:d    r1.0<1;1,0>:uw                  
(W)     mov (1|M0)               r2.0<1>:d     24:w                              
(W)     shl (1|M0)               r2.5<1>:d     r5.5<0;1,0>:d     3:w              
(W)     bfn.0xF8 (1|M0)          r2.0<1>:ud    r10.0<0;0>:ud     r2.0<0;0>:ud      r6.7<0>:ud       {I@2} // s0&s1|s2
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r2.3<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     add (1|M0)               r2.4<1>:d     r2.0<0;1,0>:d     r5.5<0;1,0>:d   
(W)     mov (1|M0)               r4.0<1>:ud    r2.3<0;1,0>:ud                   {I@2}
(W)     add (1|M0)               r6.0<1>:d     r2.3<0;1,0>:d     r2.5<0;1,0>:d   
(W)     mad (1|M0)               r5.0<1>:d     r2.3<0;0>:d       r5.5<0;0>:d       12:w              
(W)     shl (1|M0)               r3.0<1>:d     r2.4<0;1,0>:d     2:w               {Compacted,I@4}
(W)     send.ugm (1|M0)          r22      r4      null:0  a0.0        0x2210C500           {ExBSO,A@4,$10} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r20      r6      null:0  a0.0        0x2210C500           {ExBSO,A@3,$11} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r19      r5      null:0  a0.0        0x2210C500           {ExBSO,A@2,$12} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r21      r3      null:0  a0.0        0x2210C500           {ExBSO,A@1,$13} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
        shr (8|M0)               r24.0<1>:ud   r10.0<1;1,0>:ud   5:w              
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r24.0<1;1,0>:ud   r2.2<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L20176                  L20176                
L10392:
        add (8|M0)               r78.0<1>:d    r2.1<0;1,0>:d     r24.0<1;1,0>:d   {Compacted}
        shl (8|M0)               r38.0<1>:d    r10.0<1;1,0>:d    2:w               {Compacted,$10.src}
        shl (8|M0)               r58.0<1>:d    r78.0<1;1,0>:d    2:w               {Compacted,I@2}
        shl (8|M0)               r65.0<1>:d    r24.0<1;1,0>:d    9:w               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r58.0<0;1,0>:d    r5.10<0;1,0>:uw  {Compacted,I@2}
        add (8|M0)               r82.0<1>:d    r58.0<1;1,0>:d    1:w               {Compacted}
        and (8|M0)               r23.0<1>:d    r38.0<1;1,0>:d    124:w               {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r58.0<0;1,0>:d    r5.5<0;1,0>:d    {Compacted,$12.src}
        add (8|M0)               r87.0<1>:d    r58.0<1;1,0>:d    2:w               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r82.0<0;1,0>:d    r5.10<0;1,0>:uw  {Compacted,I@4}
(W)     mov (1|M0)               a0.2<1>:ud    r6.3<0;1,0>:d                    {A@1}
        or (8|M0)                r62.0<1>:d    r65.0<1;1,0>:d    r23.0<1;1,0>:d   {Compacted,I@5}
(W)     add (1|M0)               r2.3<1>:d     r2.0<0;1,0>:d     r5.0<0;1,0>:d    {Compacted,I@5}
(W)     mach (1|M0)              r5.0<1>:d     r82.0<0;1,0>:d    r5.5<0;1,0>:d    {Compacted}
        add (8|M0)               r98.0<1>:d    r58.0<1;1,0>:d    3:w               {Compacted,$11.src}
(W)     mul (1|M0)               acc0.0<1>:d   r87.0<0;1,0>:d    r5.10<0;1,0>:uw  {Compacted,I@7}
        send.slm (8|M0)          r106     r62     null:0  0x0            0x02100500           {A@5,$14} // wr:1+0, rd:1; load.slm.d32.a32
        or (8|M0)                r63.0<1>:d    r62.0<1;1,0>:d    128:w               {Compacted}
(W)     shl (1|M0)               r6.0<1>:d     r2.3<0;1,0>:d     2:w               {Compacted,I@5}
(W)     add (1|M0)               r2.3<1>:d     r2.0<0;1,0>:d     r5.0<0;1,0>:d    {Compacted,I@5}
(W)     mach (1|M0)              r5.0<1>:d     r87.0<0;1,0>:d    r5.5<0;1,0>:d    {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r98.0<0;1,0>:d    r5.10<0;1,0>:uw  {Compacted,I@6}
(W)     send.ugm (1|M0)          r74      r6      null:0  a0.2        0x2210C500           {ExBSO,A@4,$15} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.2]
        or (8|M0)                r61.0<1>:d    r62.0<1;1,0>:d    256:w               {Compacted}
        sync.nop                             null                             {Compacted,$15.src}
(W)     shl (1|M0)               r6.0<1>:d     r2.3<0;1,0>:d     2:w               {Compacted,I@4}
(W)     add (1|M0)               r2.3<1>:d     r2.0<0;1,0>:d     r5.0<0;1,0>:d    {Compacted,I@4}
(W)     mach (1|M0)              r5.0<1>:d     r98.0<0;1,0>:d    r5.5<0;1,0>:d    {Compacted}
        send.slm (8|M0)          r98      r63     null:0  0x0            0x02100500           {A@1,$0} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r91      r61     null:0  0x0            0x02100500           {$1} // wr:1+0, rd:1; load.slm.d32.a32
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:d                    {A@1}
        mul (8|M0)               acc0.0<1>:f   r106.0<1;1,0>:f   -1.442695e+00:f               {$14.dst}
        or (8|M0)                r60.0<1>:d    r62.0<1;1,0>:d    384:w               {Compacted}
(W)     send.ugm (1|M0)          r83      r6      null:0  a0.2        0x2210C500           {ExBSO,$2} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.2]
(W)     mov (1|M0)               r2.4<1>:f     0xBF317200:f                              
        shl (8|M0)               r64.0<1>:d    r78.0<1;1,0>:d    4:w               {Compacted}
        rndz (8|M0)              r48.0<1>:f    acc0.0<1;1,0>:f                  {Compacted}
(W)     shl (1|M0)               r6.0<1>:d     r2.3<0;1,0>:d     2:w               {Compacted,$2.src}
        mul (8|M0)               acc0.0<1>:f   r98.0<1;1,0>:f    -1.442695e+00:f               {$0.dst}
(W)     add (1|M0)               r2.3<1>:d     r2.0<0;1,0>:d     r5.0<0;1,0>:d    {Compacted}
        send.slm (8|M0)          r90      r60     null:0  0x0            0x02100500           {A@4,$3} // wr:1+0, rd:1; load.slm.d32.a32
        send.ugm (8|M0)          r15      r64     null:0  a0.0        0x22403500           {ExBSO,A@3,$4} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        mul (8|M0)               acc1.0<1>:f   r91.0<1;1,0>:f    -1.442695e+00:f               {$1.dst}
        mad (8|M0)               acc2.0<1>:f   -r106.0<1;0>:f    r48.0<1;0>:f      r2.4<0>:f        {Compacted,F@3}
        rndz (8|M0)              r57.0<1>:f    acc0.0<1;1,0>:f                  {Compacted}
(W)     shl (1|M0)               r5.0<1>:d     r2.3<0;1,0>:d     2:w               {Compacted,I@1}
(W)     mov (1|M0)               r2.3<1>:f     0xB5BFBE8E:f                               {I@1}
        rndz (8|M0)              r73.0<1>:f    acc1.0<1;1,0>:f                  {Compacted}
        mad (8|M0)               acc0.0<1>:f   -r98.0<1;0>:f     r57.0<1;0>:f      r2.4<0>:f        {Compacted,F@3}
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r48.0<1;0>:f      r2.3<0>:f        {Compacted,F@3}
(W)     send.ugm (1|M0)          r93      r6      null:0  a0.2        0x2210C500           {ExBSO,$5} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.2]
        mad (8|M0)               acc2.0<1>:f   -r91.0<1;0>:f     r73.0<1;0>:f      r2.4<0>:f        {Compacted,F@3}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r57.0<1;0>:f      r2.3<0>:f        {Compacted}
        mul (8|M0)               r34.0<1>:f    acc1.0<1;1,0>:f   1.442695e+00:f               {$14.src}
(W)     send.ugm (1|M0)          r92      r5      null:0  a0.2        0x2210C500           {ExBSO,$14} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.2]
        math.exp (8|M0)          r56.0<1>:f    r48.0<1;1,0>:f                   {$6}
        mul (8|M0)               acc1.0<1>:f   r90.0<1;1,0>:f    -1.442695e+00:f               {$3.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r73.0<1;0>:f      r2.3<0>:f        {Compacted}
        mul (8|M0)               r51.0<1>:f    acc0.0<1;1,0>:f   1.442695e+00:f              
        math.exp (8|M0)          r55.0<1>:f    r34.0<1;1,0>:f                   {@4,$7}
        cmp (8|M0)    (gt)f0.0   null<1>:f     r106.0<1;1,0>:f   105.0:f              
        math.exp (8|M0)          r53.0<1>:f    r57.0<1;1,0>:f                   {$8}
        rndz (8|M0)              r72.0<1>:f    acc1.0<1;1,0>:f                  {Compacted}
        mul (8|M0)               r45.0<1>:f    acc2.0<1;1,0>:f   1.442695e+00:f              
        math.exp (8|M0)          r52.0<1>:f    r51.0<1;1,0>:f                   {@4,$9}
        cmp (8|M0)    (lt)f1.0   null<1>:f     r106.0<1;1,0>:f   -105.0:f              
        cmp (8|M0)    (gt)f0.1   null<1>:f     r98.0<1;1,0>:f    105.0:f              
        math.exp (8|M0)          r47.0<1>:f    r73.0<1;1,0>:f                   {$10}
        sync.nop                             null                             {Compacted,$7.dst}
        mul (8|M0)               acc0.0<1>:f   r56.0<1;1,0>:f    r55.0<1;1,0>:f   {Compacted,$6.dst}
        mad (8|M0)               acc1.0<1>:f   -r90.0<1;0>:f     r72.0<1;0>:f      r2.4<0>:f        {Compacted,F@5}
        sync.nop                             null                             {Compacted,$4.src}
        math.exp (8|M0)          r28.0<1>:f    r45.0<1;1,0>:f                   {@5,$11}
        cmp (8|M0)    (lt)f1.1   null<1>:f     r98.0<1;1,0>:f    -105.0:f              
        sync.nop                             null                             {Compacted,$9.dst}
        mul (8|M0)               acc2.0<1>:f   r53.0<1;1,0>:f    r52.0<1;1,0>:f   {Compacted,$8.dst}
        add (8|M0)               r56.0<1>:f    acc0.0<1;1,0>:f   1.0:f               {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc1.0<1;0>:f     r72.0<1;0>:f      r2.3<0>:f        {Compacted}
(f0.0)  mov (8|M0)               r56.0<1>:f    1.0:f                              
        cmp (8|M0)    (gt)f0.0   null<1>:f     r91.0<1;1,0>:f    105.0:f              
        sync.nop                             null                             {Compacted,$11.dst}
        mul (8|M0)               acc1.0<1>:f   r47.0<1;1,0>:f    r28.0<1;1,0>:f   {Compacted,$10.dst}
        add (8|M0)               r53.0<1>:f    acc2.0<1;1,0>:f   1.0:f               {Compacted}
        mul (8|M0)               r33.0<1>:f    acc0.0<1;1,0>:f   1.442695e+00:f              
(~f1.0) sel (8|M0)               r127.0<1>:f   r56.0<1;1,0>:f    inf:f               {F@5}
(f0.1)  mov (8|M0)               r53.0<1>:f    1.0:f                              
        cmp (8|M0)    (lt)f1.0   null<1>:f     r91.0<1;1,0>:f    -105.0:f              
        math.exp (8|M0)          r50.0<1>:f    r72.0<1;1,0>:f                   {$12}
        add (8|M0)               r47.0<1>:f    acc1.0<1;1,0>:f   1.0:f               {Compacted}
        math.exp (8|M0)          r4.0<1>:f     r33.0<1;1,0>:f                   {@5,$13}
(~f1.1) sel (8|M0)               r124.0<1>:f   r53.0<1;1,0>:f    inf:f               {F@3}
(f0.0)  mov (8|M0)               r47.0<1>:f    1.0:f                              
        cmp (8|M0)    (gt)f0.1   null<1>:f     r90.0<1;1,0>:f    105.0:f              
        and (8|M0)    (eq)f1.1   r113.0<1>:d   r127.0<1;1,0>:d   2139095040:d               {F@3}
(~f1.0) sel (8|M0)               r121.0<1>:f   r47.0<1;1,0>:f    inf:f               {F@2}
        and (8|M0)    (eq)f1.0   r122.0<1>:d   r124.0<1;1,0>:d   2139095040:d               {F@1}
(W)     mov (1|M0)               r2.6<1>:f     0x4F800000:f                               {Compacted}
        sync.nop                             null                             {Compacted,$13.dst}
        mul (8|M0)               acc0.0<1>:f   r50.0<1;1,0>:f    r4.0<1;1,0>:f    {Compacted,$12.dst}
        cmp (8|M0)    (lt)f0.0   null<1>:f     r90.0<1;1,0>:f    -105.0:f              
(f1.1)  sel (8|M0)               r112.0<1>:f   r2.6<0;1,0>:f     1.0:f               {F@3}
        add (8|M0)               r50.0<1>:f    acc0.0<1;1,0>:f   1.0:f               {Compacted}
(W)     mov (1|M0)               r2.14<1>:uw   f1.0<0;1,0>:uw                   {Compacted}
        cmp (8|M0)    (ge)f1.1   null<1>:ud    r113.0<1;1,0>:ud  0x64000000:ud              {A@2}
(f0.1)  mov (8|M0)               r50.0<1>:f    1.0:f                              
        cmp (8|M0)    (eq)f0.1   null<1>:d     r113.0<1;1,0>:d   0:w               {F@1}
(~f0.0) sel (8|M0)               r120.0<1>:f   r50.0<1;1,0>:f    inf:f              
(W)     mov (1|M0)               f0.0<1>:uw    r2.14<0;1,0>:uw                  {A@1}
(W)     mov (1|M0)               r2.10<1>:hf   0x1:hf                             
        and (8|M0)    (eq)f1.0   null<1>:d     r127.0<1;1,0>:d   8388607:d              
(f1.1)  mov (8|M0)               r112.0<1>:f   0x2F800000:f                              
        cmp (8|M0)    (eq)f1.1   null<1>:d     r122.0<1;1,0>:d   0:w               {F@1}
(f0.1)  sel (8|M0)               r4.0<1>:uw    r2.10<0;1,0>:uw   0x0:uw             
(f0.0)  sel (8|M0)               r111.0<1>:f   r2.6<0;1,0>:f     1.0:f              
        and (8|M0)    (eq)f0.1   r3.0<1>:d     r121.0<1;1,0>:d   2139095040:d              
        cmp (8|M0)    (ge)f0.0   null<1>:ud    r122.0<1;1,0>:ud  0x64000000:ud              {F@1}
(f1.0)  sel (8|M0)               r5.0<1>:uw    r2.10<0;1,0>:uw   0x0:uw              {$14.src}
(W)     mov (1|M0)               r2.11<1>:uw   f1.1<0;1,0>:uw                  
(f1.1)  sel (8|M0)               r8.0<1>:uw    r2.10<0;1,0>:uw   0x0:uw             
        and (8|M0)    (eq)f1.0   null<1>:d     r124.0<1;1,0>:d   8388607:d              
        and (8|M0)    (eq)f1.1   r25.0<1>:d    r120.0<1;1,0>:d   2139095040:d              
(f0.0)  mov (8|M0)               r111.0<1>:f   0x2F800000:f                              
        cmp (8|M0)    (ge)f0.0   null<1>:ud    r3.0<1;1,0>:ud    0x64000000:ud              {A@1}
(f1.0)  sel (8|M0)               r7.0<1>:uw    r2.10<0;1,0>:uw   0x0:uw             
(W)     mov (1|M0)               r2.14<1>:uw   f1.1<0;1,0>:uw                   {Compacted}
        and (8|M0)    (eq)f1.0   null<1>:d     r121.0<1;1,0>:d   8388607:d              
(f0.1)  sel (8|M0)               r115.0<1>:f   r2.6<0;1,0>:f     1.0:f              
(f0.0)  mov (8|M0)               r115.0<1>:f   0x2F800000:f                              
(W)     mov (1|M0)               f0.0<1>:uw    r2.14<0;1,0>:uw                  {A@1}
        cmp (8|M0)    (eq)f1.1   null<1>:d     r3.0<1;1,0>:d     0:w              
        or (8|M0)     (ne)f0.1   null<1>:uw    r4.0<1;1,0>:uw    r5.0<1;1,0>:uw  
(f1.0)  sel (8|M0)               r5.0<1>:uw    r2.10<0;1,0>:uw   0x0:uw             
        and (8|M0)    (eq)f1.0   null<1>:d     r120.0<1;1,0>:d   8388607:d              
(f0.0)  sel (8|M0)               r77.0<1>:f    r2.6<0;1,0>:f     1.0:f              
(W)     mov (1|M0)               f0.0<1>:uw    r2.11<0;1,0>:uw                  {F@1}
        or (8|M0)     (ne)f0.0   null<1>:uw    r8.0<1;1,0>:uw    r7.0<1;1,0>:uw  
(f1.1)  sel (8|M0)               r9.0<1>:uw    r2.10<0;1,0>:uw   0x0:uw             
(W)     mov (1|M0)               r2.15<1>:uw   f1.0<0;1,0>:uw                  
        cmp (8|M0)    (ge)f1.1   null<1>:ud    r25.0<1;1,0>:ud   0x64000000:ud             
(W)     mov (1|M0)               r2.11<1>:uw   f0.0<0;1,0>:uw                  
(W)     mov (1|M0)               f0.0<1>:uw    r2.15<0;1,0>:uw                  {I@3}
        cmp (8|M0)    (eq)f1.0   null<1>:d     r25.0<1;1,0>:d    0:w              
(W)     mov (1|M0)               r3.8<1>:uw    f1.1<0;1,0>:uw                  
        or (8|M0)     (ne)f1.1   null<1>:uw    r9.0<1;1,0>:uw    r5.0<1;1,0>:uw  
(f0.0)  sel (8|M0)               r5.0<1>:uw    r2.10<0;1,0>:uw   0x0:uw             
(W)     mov (1|M0)               f0.0<1>:uw    r3.8<0;1,0>:uw                   {I@3}
        sync.nop                             null                             {Compacted,$4.dst}
        mul (8|M0)               acc0.0<1>:f   r74.0<1;1,0>:f    r15.0<1;1,0>:f   {Compacted,$15.dst}
        mul (8|M0)               r39.0<1>:f    r127.0<1;1,0>:f   r112.0<1;1,0>:f  {Compacted}
(W)     not (1|M0)               f0.1<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
(f1.0)  sel (8|M0)               r3.0<1>:uw    r2.10<0;1,0>:uw   0x0:uw             
        mul (8|M0)               acc1.0<1>:f   r83.0<1;1,0>:f    r16.0<1;1,0>:f   {Compacted,$2.dst}
        mul (8|M0)               r36.0<1>:f    r124.0<1;1,0>:f   r111.0<1;1,0>:f  {Compacted}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r22.0<1;1,0>:f   {Compacted,$10.dst}
        math.inv (8|M0)          r39.0<1>:f    r39.0<1;1,0>:f                   {@4,$7}
(f0.0)  mov (8|M0)               r77.0<1>:f    0x2F800000:f                              
        or (8|M0)     (ne)f1.0   null<1>:uw    r3.0<1;1,0>:uw    r5.0<1;1,0>:uw   {I@1}
(W)     not (1|M0)               f0.0<1>:uw    r2.11<0;1,0>:uw                  {F@1}
        mul (8|M0)               acc2.0<1>:f   r93.0<1;1,0>:f    r17.0<1;1,0>:f   {Compacted,$5.dst}
        mul (8|M0)               r31.0<1>:f    r121.0<1;1,0>:f   r115.0<1;1,0>:f  {Compacted,$1.src}
(W)     not (1|M0)               f1.1<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r21.0<1;1,0>:f   {Compacted}
        math.inv (8|M0)          r36.0<1>:f    r36.0<1;1,0>:f                   {$10}
(f0.1)  cmp (8|M0)    (eq)f0.1   null<1>:f     acc0.0<1;1,0>:f   r127.0<1;1,0>:f 
        mul (8|M0)               acc3.0<1>:f   r92.0<1;1,0>:f    r18.0<1;1,0>:f   {Compacted,$14.dst}
        mul (8|M0)               acc0.0<1>:f   r39.0<1;1,0>:f    acc0.0<1;1,0>:f  {$7.dst}
        mul (8|M0)               r27.0<1>:f    r120.0<1;1,0>:f   r77.0<1;1,0>:f   {Compacted,$5.src}
        mul (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r20.0<1;1,0>:f   {Compacted}
(W)     not (1|M0)               f1.0<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
        math.inv (8|M0)          r31.0<1>:f    r31.0<1;1,0>:f                   {@7,$15}
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:f     acc1.0<1;1,0>:f   r124.0<1;1,0>:f  {I@3}
        mul (8|M0)               acc1.0<1>:f   r36.0<1;1,0>:f    acc1.0<1;1,0>:f  {$10.dst}
        mul (8|M0)               acc3.0<1>:f   acc3.0<1;1,0>:f   r19.0<1;1,0>:f   {Compacted,$12.dst}
        mul (8|M0)               r39.0<1>:f    acc0.0<1;1,0>:f   r112.0<1;1,0>:f  {Compacted}
        math.inv (8|M0)          r27.0<1>:f    r27.0<1;1,0>:f                   {@6,$1}
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     acc2.0<1;1,0>:f   r121.0<1;1,0>:f  {I@2}
(f0.1)  mov (8|M0)               r39.0<1>:f    1.0:f                              
        mul (8|M0)               acc0.0<1>:f   r31.0<1;1,0>:f    acc2.0<1;1,0>:f  {$15.dst}
        mul (8|M0)               r36.0<1>:f    acc1.0<1;1,0>:f   r111.0<1;1,0>:f  {Compacted}
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:f     acc3.0<1;1,0>:f   r120.0<1;1,0>:f  {I@1}
        add (8|M0)               acc1.0<1>:f   r39.0<1;1,0>:f    0.0:f               {Compacted,F@4}
(f0.0)  mov (8|M0)               r36.0<1>:f    1.0:f                              
        mul (8|M0)               r27.0<1>:f    r27.0<1;1,0>:f    acc3.0<1;1,0>:f  {$1.dst}
        mul (8|M0)               r31.0<1>:f    acc0.0<1;1,0>:f   r115.0<1;1,0>:f  {Compacted}
        add (8|M0)               r36.0<1>:f    acc1.0<1;1,0>:f   r36.0<1;1,0>:f   {Compacted,F@3}
(f1.1)  mov (8|M0)               r31.0<1>:f    1.0:f                              
(W)     mul (1|M0)               acc0.0<1>:d   r78.0<0;1,0>:d    r5.10<0;1,0>:uw  {Compacted,A@2}
        add (8|M0)               r103.0<1>:d   r24.0<1;1,0>:d    4:w               {Compacted,$0.src}
        mul (8|M0)               r27.0<1>:f    r27.0<1;1,0>:f    r77.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc2.0<1>:f   r36.0<1;1,0>:f    r31.0<1;1,0>:f   {Compacted,F@2}
(W)     mach (1|M0)              r5.0<1>:d     r78.0<0;1,0>:d    r5.5<0;1,0>:d    {Compacted}
(f1.0)  mov (8|M0)               r27.0<1>:f    1.0:f                              
(W)     mov (1|M0)               a0.0<1>:ud    r6.6<0;1,0>:d                    {A@1}
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r103.0<1;1,0>:ud  r2.2<0;1,0>:ud   {I@3}
(W)     add (1|M0)               r2.5<1>:d     r5.0<0;1,0>:d     r2.0<0;1,0>:d    {Compacted,I@3}
        add (8|M0)               r27.0<1>:f    acc2.0<1;1,0>:f   r27.0<1;1,0>:f   {Compacted,F@1}
(W)     shl (1|M0)               r5.0<1>:d     r2.5<0;1,0>:d     2:w               {Compacted,I@1}
        mul (8|M0)               r27.0<1>:f    r27.0<1;1,0>:f    0.25:f               {Compacted,F@1}
(W)     send.ugm (1|M0)          null     r5      r27:1   a0.0        0x2200B704           {ExBSO,A@1,$4} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f0.1) goto (8|M0)                          L20176                  L20176                
L12888:
        shl (8|M0)               r88.0<1>:d    r103.0<1;1,0>:d   9:w               {Compacted}
        add3 (8|M0)              r77.0<1>:d    r2.1<0;0>:d       r24.0<1;0>:d      4:w              
        or (8|M0)                r64.0<1>:d    r88.0<1;1,0>:d    r23.0<1;1,0>:d   {Compacted,I@2}
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:d                    {A@1}
        send.slm (8|M0)          r103     r64     null:0  0x0            0x02100500           {A@2,$5} // wr:1+0, rd:1; load.slm.d32.a32
        or (8|M0)                r86.0<1>:d    r64.0<1;1,0>:d    128:w               {Compacted}
        shl (8|M0)               r60.0<1>:d    r77.0<1;1,0>:d    2:w               {Compacted}
        send.slm (8|M0)          r95      r86     null:0  0x0            0x02100500           {A@2,$7} // wr:1+0, rd:1; load.slm.d32.a32
        shl (8|M0)               r87.0<1>:d    r77.0<1;1,0>:d    4:w               {Compacted}
        or (8|M0)                r85.0<1>:d    r64.0<1;1,0>:d    256:w               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r60.0<0;1,0>:d    r5.10<0;1,0>:uw  {Compacted,I@3}
        add (8|M0)               r84.0<1>:d    r60.0<1;1,0>:d    1:w               {Compacted}
        sync.nop                             null                             {Compacted,$9.src}
        send.ugm (8|M0)          r11      r87     null:0  a0.0        0x22403500           {ExBSO,A@4,$10} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$10.src}
        send.slm (8|M0)          r87      r85     null:0  0x0            0x02100500           {A@3,$11} // wr:1+0, rd:1; load.slm.d32.a32
(W)     mach (1|M0)              r5.0<1>:d     r60.0<0;1,0>:d    r5.5<0;1,0>:d    {Compacted,$4.src}
(W)     mul (1|M0)               acc0.0<1>:d   r84.0<0;1,0>:d    r5.10<0;1,0>:uw  {Compacted,I@2}
        add (8|M0)               r92.0<1>:d    r60.0<1;1,0>:d    2:w               {Compacted}
(W)     add (1|M0)               r2.5<1>:d     r2.0<0;1,0>:d     r5.0<0;1,0>:d    {Compacted,I@3}
(W)     mach (1|M0)              r5.0<1>:d     r84.0<0;1,0>:d    r5.5<0;1,0>:d    {Compacted}
        or (8|M0)                r84.0<1>:d    r64.0<1;1,0>:d    384:w               {Compacted}
(W)     mov (1|M0)               a0.2<1>:ud    r6.3<0;1,0>:d                    {A@1}
        mul (8|M0)               r83.0<1>:f    r103.0<1;1,0>:f   -1.442695e+00:f               {$5.dst}
        send.slm (8|M0)          r86      r84     null:0  0x0            0x02100500           {A@2,$12} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r102.0<1>:d   r60.0<1;1,0>:d    3:w               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r92.0<0;1,0>:d    r5.10<0;1,0>:uw  {Compacted}
        mul (8|M0)               acc2.0<1>:f   r95.0<1;1,0>:f    -1.442695e+00:f               {$7.dst}
(W)     shl (1|M0)               r6.0<1>:d     r2.5<0;1,0>:d     2:w               {Compacted}
        rndz (8|M0)              r44.0<1>:f    r83.0<1;1,0>:f                   {Compacted,F@2}
(W)     add (1|M0)               r2.5<1>:d     r2.0<0;1,0>:d     r5.0<0;1,0>:d    {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r92.0<0;1,0>:d    r5.5<0;1,0>:d    {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r102.0<0;1,0>:d   r5.10<0;1,0>:uw  {Compacted,I@5}
(W)     send.ugm (1|M0)          r71      r6      null:0  a0.2        0x2210C500           {ExBSO,A@4,$14} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.2]
        mul (8|M0)               acc3.0<1>:f   r87.0<1;1,0>:f    -1.442695e+00:f               {$11.dst}
        rndz (8|M0)              r53.0<1>:f    acc2.0<1;1,0>:f                  {Compacted}
        mad (8|M0)               acc2.0<1>:f   -r103.0<1;0>:f    r44.0<1;0>:f      r2.4<0>:f        {Compacted,F@3}
        sync.nop                             null                             {Compacted,$14.src}
(W)     shl (1|M0)               r6.0<1>:d     r2.5<0;1,0>:d     2:w               {Compacted,I@3}
(W)     add (1|M0)               r2.5<1>:d     r2.0<0;1,0>:d     r5.0<0;1,0>:d    {Compacted,I@3}
(W)     mach (1|M0)              r5.0<1>:d     r102.0<0;1,0>:d   r5.5<0;1,0>:d    {Compacted}
(W)     send.ugm (1|M0)          r82      r6      null:0  a0.2        0x2210C500           {ExBSO,A@3,$15} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.2]
        rndz (8|M0)              r69.0<1>:f    acc3.0<1;1,0>:f                  {Compacted}
        mad (8|M0)               acc0.0<1>:f   -r95.0<1;0>:f     r53.0<1;0>:f      r2.4<0>:f        {Compacted,A@1}
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r44.0<1;0>:f      r2.3<0>:f        {Compacted}
(W)     shl (1|M0)               r6.0<1>:d     r2.5<0;1,0>:d     2:w               {Compacted,$15.src}
(W)     add (1|M0)               r2.5<1>:d     r2.0<0;1,0>:d     r5.0<0;1,0>:d    {Compacted}
(W)     send.ugm (1|M0)          r90      r6      null:0  a0.2        0x2210C500           {ExBSO,A@2,$0} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.2]
        mul (8|M0)               acc2.0<1>:f   r86.0<1;1,0>:f    -1.442695e+00:f               {$12.dst}
        mad (8|M0)               acc3.0<1>:f   -r87.0<1;0>:f     r69.0<1;0>:f      r2.4<0>:f        {Compacted,F@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r53.0<1;0>:f      r2.3<0>:f        {Compacted}
        mul (8|M0)               r32.0<1>:f    acc1.0<1;1,0>:f   1.442695e+00:f              
(W)     shl (1|M0)               r5.0<1>:d     r2.5<0;1,0>:d     2:w               {Compacted,I@1}
        math.exp (8|M0)          r55.0<1>:f    r44.0<1;1,0>:f                   {$1}
(W)     send.ugm (1|M0)          r88      r5      null:0  a0.2        0x2210C500           {ExBSO,A@1,$4} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.2]
        rndz (8|M0)              r68.0<1>:f    acc2.0<1;1,0>:f                  {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc3.0<1;0>:f     r69.0<1;0>:f      r2.3<0>:f        {Compacted}
        mul (8|M0)               r50.0<1>:f    acc0.0<1;1,0>:f   1.442695e+00:f              
        math.exp (8|M0)          r54.0<1>:f    r32.0<1;1,0>:f                   {@4,$5}
        cmp (8|M0)    (gt)f1.1   null<1>:f     r103.0<1;1,0>:f   105.0:f              
        math.exp (8|M0)          r52.0<1>:f    r53.0<1;1,0>:f                   {$7}
        mad (8|M0)               acc0.0<1>:f   -r86.0<1;0>:f     r68.0<1;0>:f      r2.4<0>:f        {Compacted,F@4}
        mul (8|M0)               r41.0<1>:f    acc1.0<1;1,0>:f   1.442695e+00:f              
        math.exp (8|M0)          r51.0<1>:f    r50.0<1;1,0>:f                   {@4,$9}
        cmp (8|M0)    (lt)f1.0   null<1>:f     r103.0<1;1,0>:f   -105.0:f              
        cmp (8|M0)    (gt)f0.1   null<1>:f     r95.0<1;1,0>:f    105.0:f              
        math.exp (8|M0)          r46.0<1>:f    r69.0<1;1,0>:f                   {$11}
        sync.nop                             null                             {Compacted,$5.dst}
        mul (8|M0)               acc1.0<1>:f   r55.0<1;1,0>:f    r54.0<1;1,0>:f   {Compacted,$1.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r68.0<1;0>:f      r2.3<0>:f        {Compacted}
        math.exp (8|M0)          r27.0<1>:f    r41.0<1;1,0>:f                   {@5,$12}
        cmp (8|M0)    (gt)f0.0   null<1>:f     r87.0<1;1,0>:f    105.0:f              
        sync.nop                             null                             {Compacted,$9.dst}
        mul (8|M0)               acc2.0<1>:f   r52.0<1;1,0>:f    r51.0<1;1,0>:f   {Compacted,$7.dst}
        add (8|M0)               r55.0<1>:f    acc1.0<1;1,0>:f   1.0:f               {Compacted}
        mul (8|M0)               r31.0<1>:f    acc0.0<1;1,0>:f   1.442695e+00:f              
(f1.1)  mov (8|M0)               r55.0<1>:f    1.0:f                              
        cmp (8|M0)    (lt)f1.1   null<1>:f     r95.0<1;1,0>:f    -105.0:f              
        math.exp (8|M0)          r49.0<1>:f    r68.0<1;1,0>:f                   {$1}
        sync.nop                             null                             {Compacted,$12.dst}
        mul (8|M0)               acc0.0<1>:f   r46.0<1;1,0>:f    r27.0<1;1,0>:f   {Compacted,$11.dst}
        add (8|M0)               r52.0<1>:f    acc2.0<1;1,0>:f   1.0:f               {Compacted}
        math.exp (8|M0)          r127.0<1>:f   r31.0<1;1,0>:f                   {@5,$5}
(~f1.0) sel (8|M0)               r126.0<1>:f   r55.0<1;1,0>:f    inf:f               {F@4}
(f0.1)  mov (8|M0)               r52.0<1>:f    1.0:f                              
        cmp (8|M0)    (lt)f1.0   null<1>:f     r87.0<1;1,0>:f    -105.0:f              
        add (8|M0)               r46.0<1>:f    acc0.0<1;1,0>:f   1.0:f               {Compacted}
        cmp (8|M0)    (gt)f0.1   null<1>:f     r86.0<1;1,0>:f    105.0:f              
(~f1.1) sel (8|M0)               r123.0<1>:f   r52.0<1;1,0>:f    inf:f               {F@4}
(f0.0)  mov (8|M0)               r46.0<1>:f    1.0:f                              
        sync.nop                             null                             {Compacted,$5.dst}
        mul (8|M0)               acc0.0<1>:f   r49.0<1;1,0>:f    r127.0<1;1,0>:f  {Compacted,$1.dst}
        and (8|M0)    (eq)f1.1   r111.0<1>:d   r126.0<1;1,0>:d   2139095040:d               {F@3}
        cmp (8|M0)    (lt)f0.0   null<1>:f     r86.0<1;1,0>:f    -105.0:f              
(~f1.0) sel (8|M0)               r119.0<1>:f   r46.0<1;1,0>:f    inf:f               {F@3}
        and (8|M0)    (eq)f1.0   r120.0<1>:d   r123.0<1;1,0>:d   2139095040:d               {F@1}
        add (8|M0)               r49.0<1>:f    acc0.0<1;1,0>:f   1.0:f               {Compacted}
(f0.1)  mov (8|M0)               r49.0<1>:f    1.0:f                              
        and (8|M0)    (eq)f0.1   null<1>:d     r126.0<1;1,0>:d   8388607:d               {F@1}
(W)     mov (1|M0)               r2.10<1>:hf   0x1:hf                             
(W)     mov (1|M0)               r2.14<1>:uw   f1.0<0;1,0>:uw                   {Compacted}
(~f0.0) sel (8|M0)               r118.0<1>:f   r49.0<1;1,0>:f    inf:f              
        cmp (8|M0)    (ge)f0.0   null<1>:ud    r111.0<1;1,0>:ud  0x64000000:ud              {A@1}
(W)     mov (1|M0)               r2.6<1>:f     0x4F800000:f                               {Compacted}
        cmp (8|M0)    (eq)f1.0   null<1>:d     r111.0<1;1,0>:d   0:w              
(f0.1)  sel (8|M0)               r5.0<1>:uw    r2.10<0;1,0>:uw   0x0:uw              {$4.src}
(W)     mov (1|M0)               f0.1<1>:uw    r2.14<0;1,0>:uw                  {I@4}
(f1.1)  sel (8|M0)               r110.0<1>:f   r2.6<0;1,0>:f     1.0:f               {F@1}
(f0.0)  mov (8|M0)               r110.0<1>:f   0x2F800000:f                              
        cmp (8|M0)    (eq)f0.0   null<1>:d     r120.0<1;1,0>:d   0:w               {Compacted,F@1}
(f1.0)  sel (8|M0)               r3.0<1>:uw    r2.10<0;1,0>:uw   0x0:uw             
(f0.1)  sel (8|M0)               r109.0<1>:f   r2.6<0;1,0>:f     1.0:f               {$6.src}
        and (8|M0)    (eq)f1.0   r127.0<1>:d   r119.0<1;1,0>:d   2139095040:d              
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r120.0<1;1,0>:ud  0x64000000:ud              {F@1}
        and (8|M0)    (eq)f1.1   null<1>:d     r123.0<1;1,0>:d   8388607:d              
(W)     mov (1|M0)               r2.11<1>:uw   f0.0<0;1,0>:uw                  
(f0.0)  sel (8|M0)               r7.0<1>:uw    r2.10<0;1,0>:uw   0x0:uw             
        and (8|M0)    (eq)f0.0   r15.0<1>:d    r118.0<1;1,0>:d   2139095040:d              
(f0.1)  mov (8|M0)               r109.0<1>:f   0x2F800000:f                              
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r127.0<1;1,0>:ud  0x64000000:ud              {A@1}
(f1.1)  sel (8|M0)               r4.0<1>:uw    r2.10<0;1,0>:uw   0x0:uw             
(W)     mov (1|M0)               r2.14<1>:uw   f0.0<0;1,0>:uw                   {Compacted}
        and (8|M0)    (eq)f1.1   null<1>:d     r119.0<1;1,0>:d   8388607:d              
(f1.0)  sel (8|M0)               r114.0<1>:f   r2.6<0;1,0>:f     1.0:f              
(f0.1)  mov (8|M0)               r114.0<1>:f   0x2F800000:f                              
(W)     mov (1|M0)               f0.1<1>:uw    r2.14<0;1,0>:uw                  {A@1}
        cmp (8|M0)    (eq)f0.0   null<1>:d     r127.0<1;1,0>:d   0:w               {Compacted}
        or (8|M0)     (ne)f1.0   null<1>:uw    r3.0<1;1,0>:uw    r5.0<1;1,0>:uw  
(f1.1)  sel (8|M0)               r5.0<1>:uw    r2.10<0;1,0>:uw   0x0:uw             
        and (8|M0)    (eq)f1.1   null<1>:d     r118.0<1;1,0>:d   8388607:d              
(f0.1)  sel (8|M0)               r76.0<1>:f    r2.6<0;1,0>:f     1.0:f              
(W)     mov (1|M0)               f0.1<1>:uw    r2.11<0;1,0>:uw                  {F@1}
        or (8|M0)     (ne)f0.1   null<1>:uw    r7.0<1;1,0>:uw    r4.0<1;1,0>:uw  
(f0.0)  sel (8|M0)               r8.0<1>:uw    r2.10<0;1,0>:uw   0x0:uw             
(W)     mov (1|M0)               r2.15<1>:uw   f1.1<0;1,0>:uw                  
        cmp (8|M0)    (ge)f0.0   null<1>:ud    r15.0<1;1,0>:ud   0x64000000:ud             
(W)     mov (1|M0)               r2.11<1>:uw   f0.1<0;1,0>:uw                  
(W)     mov (1|M0)               f0.1<1>:uw    r2.15<0;1,0>:uw                  {I@3}
        cmp (8|M0)    (eq)f1.1   null<1>:d     r15.0<1;1,0>:d    0:w              
(W)     mov (1|M0)               r3.8<1>:uw    f0.0<0;1,0>:uw                   {Compacted}
        or (8|M0)     (ne)f0.0   null<1>:uw    r8.0<1;1,0>:uw    r5.0<1;1,0>:uw  
(f0.1)  sel (8|M0)               r5.0<1>:uw    r2.10<0;1,0>:uw   0x0:uw             
(W)     mov (1|M0)               f0.1<1>:uw    r3.8<0;1,0>:uw                   {I@3}
        sync.nop                             null                             {Compacted,$14.dst}
        mul (8|M0)               acc0.0<1>:f   r71.0<1;1,0>:f    r11.0<1;1,0>:f   {Compacted,$10.dst}
        mul (8|M0)               r38.0<1>:f    r126.0<1;1,0>:f   r110.0<1;1,0>:f  {Compacted}
(W)     not (1|M0)               f1.0<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
(f1.1)  sel (8|M0)               r3.0<1>:uw    r2.10<0;1,0>:uw   0x0:uw             
        mul (8|M0)               acc1.0<1>:f   r82.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted,$15.dst}
        mul (8|M0)               r35.0<1>:f    r123.0<1;1,0>:f   r109.0<1;1,0>:f  {Compacted,$13.src}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r22.0<1;1,0>:f   {Compacted}
        math.inv (8|M0)          r38.0<1>:f    r38.0<1;1,0>:f                   {@4,$7}
(f0.1)  mov (8|M0)               r76.0<1>:f    0x2F800000:f                              
        or (8|M0)     (ne)f1.1   null<1>:uw    r3.0<1;1,0>:uw    r5.0<1;1,0>:uw   {I@1}
(W)     not (1|M0)               f0.1<1>:uw    r2.11<0;1,0>:uw                  {F@1}
        mul (8|M0)               acc2.0<1>:f   r90.0<1;1,0>:f    r13.0<1;1,0>:f   {Compacted,$0.dst}
        mul (8|M0)               r30.0<1>:f    r119.0<1;1,0>:f   r114.0<1;1,0>:f  {Compacted,$2.src}
(W)     not (1|M0)               f0.0<1>:uw    f0.0<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r21.0<1;1,0>:f   {Compacted}
        math.inv (8|M0)          r35.0<1>:f    r35.0<1;1,0>:f                   {$9}
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:f     acc0.0<1;1,0>:f   r126.0<1;1,0>:f 
        mul (8|M0)               acc3.0<1>:f   r88.0<1;1,0>:f    r14.0<1;1,0>:f   {Compacted,$4.dst}
        mul (8|M0)               acc0.0<1>:f   r38.0<1;1,0>:f    acc0.0<1;1,0>:f  {$7.dst}
        mul (8|M0)               r26.0<1>:f    r118.0<1;1,0>:f   r76.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r20.0<1;1,0>:f   {Compacted}
(W)     not (1|M0)               f1.1<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
        math.inv (8|M0)          r30.0<1>:f    r30.0<1;1,0>:f                   {@7,$10}
(f0.1)  cmp (8|M0)    (eq)f0.1   null<1>:f     acc1.0<1;1,0>:f   r123.0<1;1,0>:f  {I@3}
        mul (8|M0)               acc1.0<1>:f   r35.0<1;1,0>:f    acc1.0<1;1,0>:f  {$9.dst}
        mul (8|M0)               acc3.0<1>:f   acc3.0<1;1,0>:f   r19.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r38.0<1>:f    acc0.0<1;1,0>:f   r110.0<1;1,0>:f  {Compacted}
        math.inv (8|M0)          r26.0<1>:f    r26.0<1;1,0>:f                   {@6,$11}
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:f     acc2.0<1;1,0>:f   r119.0<1;1,0>:f  {I@2}
(f1.0)  mov (8|M0)               r38.0<1>:f    1.0:f                              
        mul (8|M0)               acc0.0<1>:f   r30.0<1;1,0>:f    acc2.0<1;1,0>:f  {$10.dst}
        mul (8|M0)               r35.0<1>:f    acc1.0<1;1,0>:f   r109.0<1;1,0>:f  {Compacted}
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     acc3.0<1;1,0>:f   r118.0<1;1,0>:f  {I@1}
        add (8|M0)               acc1.0<1>:f   r38.0<1;1,0>:f    0.0:f               {Compacted,F@4}
(f0.1)  mov (8|M0)               r35.0<1>:f    1.0:f                              
        mul (8|M0)               r26.0<1>:f    r26.0<1;1,0>:f    acc3.0<1;1,0>:f  {$11.dst}
        mul (8|M0)               r30.0<1>:f    acc0.0<1;1,0>:f   r114.0<1;1,0>:f  {Compacted}
        add (8|M0)               r34.0<1>:f    acc1.0<1;1,0>:f   r35.0<1;1,0>:f   {Compacted,F@3}
(f0.0)  mov (8|M0)               r30.0<1>:f    1.0:f                              
(W)     mul (1|M0)               acc0.0<1>:d   r77.0<0;1,0>:d    r5.10<0;1,0>:uw  {Compacted,A@2}
        add (8|M0)               r101.0<1>:d   r24.0<1;1,0>:d    8:w               {Compacted}
        mul (8|M0)               r26.0<1>:f    r26.0<1;1,0>:f    r76.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc2.0<1>:f   r34.0<1;1,0>:f    r30.0<1;1,0>:f   {Compacted,F@2}
(W)     mach (1|M0)              r5.0<1>:d     r77.0<0;1,0>:d    r5.5<0;1,0>:d    {Compacted}
(f1.1)  mov (8|M0)               r26.0<1>:f    1.0:f                              
(W)     mov (1|M0)               a0.0<1>:ud    r6.6<0;1,0>:d                    {A@1}
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r101.0<1;1,0>:ud  r2.2<0;1,0>:ud   {I@3}
(W)     add (1|M0)               r2.5<1>:d     r5.0<0;1,0>:d     r2.0<0;1,0>:d    {Compacted,I@3}
        add (8|M0)               r26.0<1>:f    acc2.0<1;1,0>:f   r26.0<1;1,0>:f   {Compacted,F@1}
(W)     shl (1|M0)               r5.0<1>:d     r2.5<0;1,0>:d     2:w               {Compacted,I@1}
        mul (8|M0)               r26.0<1>:f    r26.0<1;1,0>:f    0.25:f               {Compacted,F@1}
(W)     send.ugm (1|M0)          null     r5      r26:1   a0.0        0x2200B704           {ExBSO,A@1,$12} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f0.0) goto (8|M0)                          L20176                  L20176                
L15328:
        add3 (8|M0)              r76.0<1>:d    r2.1<0;0>:d       r24.0<1;0>:d      8:w              
        shl (8|M0)               r82.0<1>:d    r101.0<1;1,0>:d   9:w               {Compacted}
        shl (8|M0)               r59.0<1>:d    r76.0<1;1,0>:d    2:w               {Compacted,I@2}
        or (8|M0)                r63.0<1>:d    r82.0<1;1,0>:d    r23.0<1;1,0>:d   {Compacted,I@2}
(W)     mul (1|M0)               acc0.0<1>:d   r59.0<0;1,0>:d    r5.10<0;1,0>:uw  {Compacted,I@2}
(W)     mach (1|M0)              r5.0<1>:d     r59.0<0;1,0>:d    r5.5<0;1,0>:d    {Compacted,$12.src}
(W)     mov (1|M0)               a0.2<1>:ud    r6.3<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r2.5<1>:d     r2.0<0;1,0>:d     r5.0<0;1,0>:d    {Compacted,I@3}
        send.slm (8|M0)          r102     r63     null:0  0x0            0x02100500           {$13} // wr:1+0, rd:1; load.slm.d32.a32
        or (8|M0)                r80.0<1>:d    r63.0<1;1,0>:d    128:w               {Compacted}
        shl (8|M0)               r81.0<1>:d    r76.0<1;1,0>:d    4:w               {Compacted}
        add (8|M0)               r83.0<1>:d    r59.0<1;1,0>:d    1:w               {Compacted}
(W)     shl (1|M0)               r6.0<1>:d     r2.5<0;1,0>:d     2:w               {Compacted,I@4}
        send.slm (8|M0)          r94      r80     null:0  0x0            0x02100500           {A@4,$14} // wr:1+0, rd:1; load.slm.d32.a32
        or (8|M0)                r79.0<1>:d    r63.0<1;1,0>:d    256:w               {Compacted}
        send.ugm (8|M0)          r7       r81     null:0  a0.0        0x22403500           {ExBSO,A@4,$15} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r70      r6      null:0  a0.2        0x2210C500           {ExBSO,A@2,$0} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.2]
(W)     mul (1|M0)               acc0.0<1>:d   r83.0<0;1,0>:d    r5.10<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r83.0<0;1,0>:d    r5.5<0;1,0>:d    {Compacted}
        send.slm (8|M0)          r83      r79     null:0  0x0            0x02100500           {A@1,$1} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r90.0<1>:d    r59.0<1;1,0>:d    2:w               {Compacted}
        mul (8|M0)               r77.0<1>:f    r102.0<1;1,0>:f   -1.442695e+00:f               {$13.dst}
        add (8|M0)               r100.0<1>:d   r59.0<1;1,0>:d    3:w               {Compacted}
        or (8|M0)                r78.0<1>:d    r63.0<1;1,0>:d    384:w               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r90.0<0;1,0>:d    r5.10<0;1,0>:uw  {Compacted,I@3}
(W)     add (1|M0)               r2.5<1>:d     r2.0<0;1,0>:d     r5.0<0;1,0>:d    {Compacted}
        mul (8|M0)               acc2.0<1>:f   r94.0<1;1,0>:f    -1.442695e+00:f               {$14.dst}
        sync.nop                             null                             {Compacted,$8.src}
        rndz (8|M0)              r40.0<1>:f    r77.0<1;1,0>:f                   {Compacted,F@2}
(W)     mach (1|M0)              r5.0<1>:d     r90.0<0;1,0>:d    r5.5<0;1,0>:d    {Compacted}
        send.slm (8|M0)          r82      r78     null:0  0x0            0x02100500           {A@4,$2} // wr:1+0, rd:1; load.slm.d32.a32
(W)     mul (1|M0)               acc0.0<1>:d   r100.0<0;1,0>:d   r5.10<0;1,0>:uw  {Compacted}
        mul (8|M0)               acc3.0<1>:f   r83.0<1;1,0>:f    -1.442695e+00:f               {$1.dst}
        sync.nop                             null                             {Compacted,$0.src}
(W)     shl (1|M0)               r6.0<1>:d     r2.5<0;1,0>:d     2:w               {Compacted,I@3}
        rndz (8|M0)              r52.0<1>:f    acc2.0<1;1,0>:f                  {Compacted}
        mad (8|M0)               acc2.0<1>:f   -r102.0<1;0>:f    r40.0<1;0>:f      r2.4<0>:f        {Compacted,F@3}
(W)     add (1|M0)               r2.5<1>:d     r2.0<0;1,0>:d     r5.0<0;1,0>:d    {Compacted,I@3}
(W)     mach (1|M0)              r5.0<1>:d     r100.0<0;1,0>:d   r5.5<0;1,0>:d    {Compacted}
        sync.nop                             null                             {Compacted,$15.src}
(W)     send.ugm (1|M0)          r81      r6      null:0  a0.2        0x2210C500           {ExBSO,A@3,$4} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.2]
        rndz (8|M0)              r61.0<1>:f    acc3.0<1;1,0>:f                  {Compacted}
        mad (8|M0)               acc0.0<1>:f   -r94.0<1;0>:f     r52.0<1;0>:f      r2.4<0>:f        {Compacted,A@1}
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r40.0<1;0>:f      r2.3<0>:f        {Compacted}
(W)     shl (1|M0)               r6.0<1>:d     r2.5<0;1,0>:d     2:w               {Compacted,$4.src}
(W)     add (1|M0)               r2.5<1>:d     r2.0<0;1,0>:d     r5.0<0;1,0>:d    {Compacted}
(W)     send.ugm (1|M0)          r85      r6      null:0  a0.2        0x2210C500           {ExBSO,A@2,$5} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.2]
        mad (8|M0)               acc2.0<1>:f   -r83.0<1;0>:f     r61.0<1;0>:f      r2.4<0>:f        {Compacted,F@3}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r52.0<1;0>:f      r2.3<0>:f        {Compacted}
        mul (8|M0)               r30.0<1>:f    acc1.0<1;1,0>:f   1.442695e+00:f              
(W)     shl (1|M0)               r5.0<1>:d     r2.5<0;1,0>:d     2:w               {Compacted,I@1}
        math.exp (8|M0)          r54.0<1>:f    r40.0<1;1,0>:f                   {$6}
(W)     send.ugm (1|M0)          r84      r5      null:0  a0.2        0x2210C500           {ExBSO,A@1,$7} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.2]
        mul (8|M0)               acc1.0<1>:f   r82.0<1;1,0>:f    -1.442695e+00:f               {$2.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r61.0<1;0>:f      r2.3<0>:f        {Compacted}
        mul (8|M0)               r49.0<1>:f    acc0.0<1;1,0>:f   1.442695e+00:f              
        math.exp (8|M0)          r53.0<1>:f    r30.0<1;1,0>:f                   {@4,$8}
        cmp (8|M0)    (gt)f1.0   null<1>:f     r102.0<1;1,0>:f   105.0:f              
        math.exp (8|M0)          r51.0<1>:f    r52.0<1;1,0>:f                   {$9}
        rndz (8|M0)              r60.0<1>:f    acc1.0<1;1,0>:f                  {Compacted}
        mul (8|M0)               r35.0<1>:f    acc2.0<1;1,0>:f   1.442695e+00:f              
        math.exp (8|M0)          r50.0<1>:f    r49.0<1;1,0>:f                   {@4,$10}
        cmp (8|M0)    (gt)f0.0   null<1>:f     r94.0<1;1,0>:f    105.0:f              
        math.exp (8|M0)          r45.0<1>:f    r61.0<1;1,0>:f                   {$11}
        sync.nop                             null                             {Compacted,$8.dst}
        mul (8|M0)               acc0.0<1>:f   r54.0<1;1,0>:f    r53.0<1;1,0>:f   {Compacted,$6.dst}
        mad (8|M0)               acc1.0<1>:f   -r82.0<1;0>:f     r60.0<1;0>:f      r2.4<0>:f        {Compacted,F@4}
        math.exp (8|M0)          r26.0<1>:f    r35.0<1;1,0>:f                   {@4,$12}
        cmp (8|M0)    (lt)f1.1   null<1>:f     r102.0<1;1,0>:f   -105.0:f              
        cmp (8|M0)    (lt)f0.1   null<1>:f     r94.0<1;1,0>:f    -105.0:f              
        sync.nop                             null                             {Compacted,$10.dst}
        mul (8|M0)               acc2.0<1>:f   r51.0<1;1,0>:f    r50.0<1;1,0>:f   {Compacted,$9.dst}
        add (8|M0)               r54.0<1>:f    acc0.0<1;1,0>:f   1.0:f               {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc1.0<1;0>:f     r60.0<1;0>:f      r2.3<0>:f        {Compacted}
(f1.0)  mov (8|M0)               r54.0<1>:f    1.0:f                              
        cmp (8|M0)    (gt)f1.0   null<1>:f     r83.0<1;1,0>:f    105.0:f              
        sync.nop                             null                             {Compacted,$12.dst}
        mul (8|M0)               acc1.0<1>:f   r45.0<1;1,0>:f    r26.0<1;1,0>:f   {Compacted,$11.dst}
        add (8|M0)               r51.0<1>:f    acc2.0<1;1,0>:f   1.0:f               {Compacted}
        mul (8|M0)               r29.0<1>:f    acc0.0<1;1,0>:f   1.442695e+00:f               {$3.src}
(f0.0)  mov (8|M0)               r51.0<1>:f    1.0:f                              
        cmp (8|M0)    (lt)f0.0   null<1>:f     r83.0<1;1,0>:f    -105.0:f              
        math.exp (8|M0)          r48.0<1>:f    r60.0<1;1,0>:f                   {$13}
(~f1.1) sel (8|M0)               r125.0<1>:f   r54.0<1;1,0>:f    inf:f               {F@7}
        add (8|M0)               r45.0<1>:f    acc1.0<1;1,0>:f   1.0:f               {Compacted}
        math.exp (8|M0)          r124.0<1>:f   r29.0<1;1,0>:f                   {@5,$14}
(~f0.1) sel (8|M0)               r122.0<1>:f   r51.0<1;1,0>:f    inf:f               {F@4}
(f1.0)  mov (8|M0)               r45.0<1>:f    1.0:f                              
        cmp (8|M0)    (gt)f1.1   null<1>:f     r82.0<1;1,0>:f    105.0:f              
        and (8|M0)    (eq)f0.1   r109.0<1>:d   r125.0<1;1,0>:d   2139095040:d               {A@3}
(~f0.0) sel (8|M0)               r117.0<1>:f   r45.0<1;1,0>:f    inf:f               {F@2}
        and (8|M0)    (eq)f0.0   r118.0<1>:d   r122.0<1;1,0>:d   2139095040:d               {F@1}
(W)     mov (1|M0)               r2.6<1>:f     0x4F800000:f                               {Compacted}
        sync.nop                             null                             {Compacted,$14.dst}
        mul (8|M0)               acc0.0<1>:f   r48.0<1;1,0>:f    r124.0<1;1,0>:f  {Compacted,$13.dst}
        cmp (8|M0)    (lt)f1.0   null<1>:f     r82.0<1;1,0>:f    -105.0:f              
(f0.1)  sel (8|M0)               r108.0<1>:f   r2.6<0;1,0>:f     1.0:f               {F@3}
        add (8|M0)               r48.0<1>:f    acc0.0<1;1,0>:f   1.0:f               {Compacted}
(W)     mov (1|M0)               r2.14<1>:uw   f0.0<0;1,0>:uw                   {Compacted}
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r109.0<1;1,0>:ud  0x64000000:ud              {A@2}
(f1.1)  mov (8|M0)               r48.0<1>:f    1.0:f                              
        cmp (8|M0)    (eq)f1.1   null<1>:d     r109.0<1;1,0>:d   0:w               {F@1}
(~f1.0) sel (8|M0)               r116.0<1>:f   r48.0<1;1,0>:f    inf:f              
(W)     mov (1|M0)               f1.0<1>:uw    r2.14<0;1,0>:uw                  {A@1}
(W)     mov (1|M0)               r2.10<1>:hf   0x1:hf                             
        and (8|M0)    (eq)f0.0   null<1>:d     r125.0<1;1,0>:d   8388607:d              
(f0.1)  mov (8|M0)               r108.0<1>:f   0x2F800000:f                              
        cmp (8|M0)    (eq)f0.1   null<1>:d     r118.0<1;1,0>:d   0:w               {F@1}
(f1.1)  sel (8|M0)               r3.0<1>:uw    r2.10<0;1,0>:uw   0x0:uw             
(f1.0)  sel (8|M0)               r107.0<1>:f   r2.6<0;1,0>:f     1.0:f              
        and (8|M0)    (eq)f1.1   r126.0<1>:d   r117.0<1;1,0>:d   2139095040:d              
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r118.0<1;1,0>:ud  0x64000000:ud              {F@1}
(f0.0)  sel (8|M0)               r5.0<1>:uw    r2.10<0;1,0>:uw   0x0:uw              {$7.src}
(W)     mov (1|M0)               r2.11<1>:uw   f0.1<0;1,0>:uw                  
(f0.1)  sel (8|M0)               r12.0<1>:uw   r2.10<0;1,0>:uw   0x0:uw             
        and (8|M0)    (eq)f0.0   null<1>:d     r122.0<1;1,0>:d   8388607:d              
        and (8|M0)    (eq)f0.1   r11.0<1>:d    r116.0<1;1,0>:d   2139095040:d              
(f1.0)  mov (8|M0)               r107.0<1>:f   0x2F800000:f                              
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r126.0<1;1,0>:ud  0x64000000:ud              {A@1}
(f0.0)  sel (8|M0)               r4.0<1>:uw    r2.10<0;1,0>:uw   0x0:uw             
(W)     mov (1|M0)               r2.14<1>:uw   f0.1<0;1,0>:uw                   {Compacted}
        and (8|M0)    (eq)f0.0   null<1>:d     r117.0<1;1,0>:d   8388607:d              
(f1.1)  sel (8|M0)               r113.0<1>:f   r2.6<0;1,0>:f     1.0:f              
(f1.0)  mov (8|M0)               r113.0<1>:f   0x2F800000:f                              
(W)     mov (1|M0)               f1.0<1>:uw    r2.14<0;1,0>:uw                  {A@1}
        cmp (8|M0)    (eq)f0.1   null<1>:d     r126.0<1;1,0>:d   0:w              
        or (8|M0)     (ne)f1.1   null<1>:uw    r3.0<1;1,0>:uw    r5.0<1;1,0>:uw  
(f0.0)  sel (8|M0)               r5.0<1>:uw    r2.10<0;1,0>:uw   0x0:uw             
        and (8|M0)    (eq)f0.0   null<1>:d     r116.0<1;1,0>:d   8388607:d              
(f1.0)  sel (8|M0)               r75.0<1>:f    r2.6<0;1,0>:f     1.0:f              
(W)     mov (1|M0)               f1.0<1>:uw    r2.11<0;1,0>:uw                  {F@1}
        or (8|M0)     (ne)f1.0   null<1>:uw    r12.0<1;1,0>:uw   r4.0<1;1,0>:uw  
        sync.nop                             null                             {Compacted,$0.dst}
        mul (8|M0)               acc0.0<1>:f   r70.0<1;1,0>:f    r7.0<1;1,0>:f    {Compacted,$15.dst}
(W)     mov (1|M0)               r2.15<1>:uw   f0.0<0;1,0>:uw                  
(f0.1)  sel (8|M0)               r7.0<1>:uw    r2.10<0;1,0>:uw   0x0:uw              {F@1}
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r11.0<1;1,0>:ud   0x64000000:ud             
(W)     mov (1|M0)               r2.11<1>:uw   f1.0<0;1,0>:uw                  
(W)     mov (1|M0)               f1.0<1>:uw    r2.15<0;1,0>:uw                  {I@4}
        cmp (8|M0)    (eq)f0.0   null<1>:d     r11.0<1;1,0>:d    0:w               {Compacted}
(W)     mov (1|M0)               r3.8<1>:uw    f0.1<0;1,0>:uw                  
        or (8|M0)     (ne)f0.1   null<1>:uw    r7.0<1;1,0>:uw    r5.0<1;1,0>:uw   {I@6}
(f1.0)  sel (8|M0)               r5.0<1>:uw    r2.10<0;1,0>:uw   0x0:uw             
(W)     mov (1|M0)               f1.0<1>:uw    r3.8<0;1,0>:uw                   {I@3}
        mul (8|M0)               r37.0<1>:f    r125.0<1;1,0>:f   r108.0<1;1,0>:f  {Compacted}
(W)     not (1|M0)               f1.1<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
(f0.0)  sel (8|M0)               r3.0<1>:uw    r2.10<0;1,0>:uw   0x0:uw             
        mul (8|M0)               acc1.0<1>:f   r81.0<1;1,0>:f    r8.0<1;1,0>:f    {Compacted,$4.dst}
        mul (8|M0)               r34.0<1>:f    r122.0<1;1,0>:f   r107.0<1;1,0>:f  {Compacted}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r22.0<1;1,0>:f   {Compacted}
        math.inv (8|M0)          r37.0<1>:f    r37.0<1;1,0>:f                   {@4,$1}
(f1.0)  mov (8|M0)               r75.0<1>:f    0x2F800000:f                              
        or (8|M0)     (ne)f0.0   null<1>:uw    r3.0<1;1,0>:uw    r5.0<1;1,0>:uw   {I@1}
(W)     not (1|M0)               f1.0<1>:uw    r2.11<0;1,0>:uw                  {F@1}
        mul (8|M0)               acc2.0<1>:f   r85.0<1;1,0>:f    r9.0<1;1,0>:f    {Compacted,$5.dst}
        mul (8|M0)               r29.0<1>:f    r117.0<1;1,0>:f   r113.0<1;1,0>:f  {Compacted}
(W)     not (1|M0)               f0.1<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r21.0<1;1,0>:f   {Compacted}
        math.inv (8|M0)          r34.0<1>:f    r34.0<1;1,0>:f                   {$2}
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     acc0.0<1;1,0>:f   r125.0<1;1,0>:f 
        mul (8|M0)               acc3.0<1>:f   r84.0<1;1,0>:f    r10.0<1;1,0>:f   {Compacted,$7.dst}
        mul (8|M0)               acc0.0<1>:f   r37.0<1;1,0>:f    acc0.0<1;1,0>:f  {$1.dst}
        mul (8|M0)               r25.0<1>:f    r116.0<1;1,0>:f   r75.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r20.0<1;1,0>:f   {Compacted}
(W)     not (1|M0)               f0.0<1>:uw    f0.0<0;1,0>:uw                   {Compacted}
        math.inv (8|M0)          r29.0<1>:f    r29.0<1;1,0>:f                   {@7,$3}
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:f     acc1.0<1;1,0>:f   r122.0<1;1,0>:f  {I@3}
        mul (8|M0)               acc1.0<1>:f   r34.0<1;1,0>:f    acc1.0<1;1,0>:f  {$2.dst}
        mul (8|M0)               acc3.0<1>:f   acc3.0<1;1,0>:f   r19.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r37.0<1>:f    acc0.0<1;1,0>:f   r108.0<1;1,0>:f  {Compacted}
        math.inv (8|M0)          r25.0<1>:f    r25.0<1;1,0>:f                   {@6,$4}
(f0.1)  cmp (8|M0)    (eq)f0.1   null<1>:f     acc2.0<1;1,0>:f   r117.0<1;1,0>:f  {I@2}
(f1.1)  mov (8|M0)               r37.0<1>:f    1.0:f                              
        mul (8|M0)               acc0.0<1>:f   r29.0<1;1,0>:f    acc2.0<1;1,0>:f  {$3.dst}
        mul (8|M0)               r34.0<1>:f    acc1.0<1;1,0>:f   r107.0<1;1,0>:f  {Compacted}
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:f     acc3.0<1;1,0>:f   r116.0<1;1,0>:f  {I@1}
        add (8|M0)               acc1.0<1>:f   r37.0<1;1,0>:f    0.0:f               {Compacted,F@4}
(f1.0)  mov (8|M0)               r34.0<1>:f    1.0:f                              
        mul (8|M0)               r25.0<1>:f    r25.0<1;1,0>:f    acc3.0<1;1,0>:f  {$4.dst}
        mul (8|M0)               r29.0<1>:f    acc0.0<1;1,0>:f   r113.0<1;1,0>:f  {Compacted}
        add (8|M0)               r32.0<1>:f    acc1.0<1;1,0>:f   r34.0<1;1,0>:f   {Compacted,F@3}
(f0.1)  mov (8|M0)               r29.0<1>:f    1.0:f                              
(W)     mul (1|M0)               acc0.0<1>:d   r76.0<0;1,0>:d    r5.10<0;1,0>:uw  {Compacted,A@2}
        add (8|M0)               r99.0<1>:d    r24.0<1;1,0>:d    12:w               {Compacted}
        mul (8|M0)               r25.0<1>:f    r25.0<1;1,0>:f    r75.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc2.0<1>:f   r32.0<1;1,0>:f    r29.0<1;1,0>:f   {Compacted,F@2}
(W)     mach (1|M0)              r5.0<1>:d     r76.0<0;1,0>:d    r5.5<0;1,0>:d    {Compacted}
(f0.0)  mov (8|M0)               r25.0<1>:f    1.0:f                              
(W)     mov (1|M0)               a0.0<1>:ud    r6.6<0;1,0>:d                    {A@1}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r99.0<1;1,0>:ud   r2.2<0;1,0>:ud   {I@3}
(W)     add (1|M0)               r2.5<1>:d     r5.0<0;1,0>:d     r2.0<0;1,0>:d    {Compacted,I@3}
        add (8|M0)               r25.0<1>:f    acc2.0<1;1,0>:f   r25.0<1;1,0>:f   {Compacted,F@1}
(W)     shl (1|M0)               r5.0<1>:d     r2.5<0;1,0>:d     2:w               {Compacted,I@1}
        mul (8|M0)               r25.0<1>:f    r25.0<1;1,0>:f    0.25:f               {Compacted,F@1}
(W)     send.ugm (1|M0)          null     r5      r25:1   a0.0        0x2200B704           {ExBSO,A@1,$5} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f1.1) goto (8|M0)                          L20176                  L20176                
L17784:
        shl (8|M0)               r56.0<1>:d    r99.0<1;1,0>:d    9:w               {Compacted}
        add3 (8|M0)              r75.0<1>:d    r2.1<0;0>:d       r24.0<1;0>:d      12:w              
        or (8|M0)                r61.0<1>:d    r56.0<1;1,0>:d    r23.0<1;1,0>:d   {Compacted,I@2}
        shl (8|M0)               r57.0<1>:d    r75.0<1;1,0>:d    2:w               {Compacted,I@2}
        send.slm (8|M0)          r74      r61     null:0  0x0            0x02100500           {A@2,$6} // wr:1+0, rd:1; load.slm.d32.a32
        or (8|M0)                r42.0<1>:d    r61.0<1;1,0>:d    128:w               {Compacted}
        or (8|M0)                r41.0<1>:d    r61.0<1;1,0>:d    256:w               {Compacted}
        send.slm (8|M0)          r70      r42     null:0  0x0            0x02100500           {A@2,$7} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r67      r41     null:0  0x0            0x02100500           {A@1,$8} // wr:1+0, rd:1; load.slm.d32.a32
(W)     mul (1|M0)               acc0.0<1>:d   r57.0<0;1,0>:d    r5.10<0;1,0>:uw  {Compacted}
        add (8|M0)               r81.0<1>:d    r57.0<1;1,0>:d    1:w               {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r57.0<0;1,0>:d    r5.5<0;1,0>:d    {Compacted,$5.src}
        or (8|M0)                r40.0<1>:d    r61.0<1;1,0>:d    384:w               {Compacted}
        add (8|M0)               r86.0<1>:d    r57.0<1;1,0>:d    2:w               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r81.0<0;1,0>:d    r5.10<0;1,0>:uw  {Compacted,I@4}
(W)     mov (1|M0)               a0.2<1>:ud    r6.3<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:d                    {A@1}
        mul (8|M0)               acc2.0<1>:f   r74.0<1;1,0>:f    -1.442695e+00:f               {$6.dst}
(W)     add (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     r5.0<0;1,0>:d    {Compacted,I@6}
(W)     mach (1|M0)              r5.0<1>:d     r81.0<0;1,0>:d    r5.5<0;1,0>:d    {Compacted}
        send.slm (8|M0)          r66      r40     null:0  0x0            0x02100500           {A@7,$9} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r95.0<1>:d    r57.0<1;1,0>:d    3:w               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r86.0<0;1,0>:d    r5.10<0;1,0>:uw  {Compacted,I@7}
        shl (8|M0)               r55.0<1>:d    r75.0<1;1,0>:d    4:w               {Compacted}
        mul (8|M0)               acc3.0<1>:f   r70.0<1;1,0>:f    -1.442695e+00:f               {$7.dst}
        rndz (8|M0)              r16.0<1>:f    acc2.0<1;1,0>:f                  {Compacted}
(W)     shl (1|M0)               r6.0<1>:d     r2.1<0;1,0>:d     2:w               {Compacted,I@5}
(W)     add (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     r5.0<0;1,0>:d    {Compacted,I@5}
(W)     mach (1|M0)              r5.0<1>:d     r86.0<0;1,0>:d    r5.5<0;1,0>:d    {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r95.0<0;1,0>:d    r5.10<0;1,0>:uw  {Compacted,I@6}
        send.ugm (8|M0)          r123     r55     null:0  a0.0        0x22403500           {ExBSO,A@5,$10} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r63      r6      null:0  a0.2        0x2210C500           {ExBSO,A@4,$11} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.2]
        mul (8|M0)               acc2.0<1>:f   r67.0<1;1,0>:f    -1.442695e+00:f               {$8.dst}
        rndz (8|M0)              r24.0<1>:f    acc3.0<1;1,0>:f                  {Compacted}
        mad (8|M0)               acc3.0<1>:f   -r74.0<1;0>:f     r16.0<1;0>:f      r2.4<0>:f        {Compacted,F@3}
        sync.nop                             null                             {Compacted,$11.src}
(W)     shl (1|M0)               r6.0<1>:d     r2.1<0;1,0>:d     2:w               {Compacted,I@3}
(W)     add (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     r5.0<0;1,0>:d    {Compacted,I@3}
(W)     mach (1|M0)              r5.0<1>:d     r95.0<0;1,0>:d    r5.5<0;1,0>:d    {Compacted}
(W)     send.ugm (1|M0)          r62      r6      null:0  a0.2        0x2210C500           {ExBSO,A@3,$12} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.2]
        rndz (8|M0)              r28.0<1>:f    acc2.0<1;1,0>:f                  {Compacted}
        mad (8|M0)               acc0.0<1>:f   -r70.0<1;0>:f     r24.0<1;0>:f      r2.4<0>:f        {Compacted,A@1}
        mad (8|M0)               acc1.0<1>:f   acc3.0<1;0>:f     r16.0<1;0>:f      r2.3<0>:f        {Compacted}
(W)     shl (1|M0)               r6.0<1>:d     r2.1<0;1,0>:d     2:w               {Compacted,$12.src}
(W)     add (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     r5.0<0;1,0>:d    {Compacted}
(W)     send.ugm (1|M0)          r69      r6      null:0  a0.2        0x2210C500           {ExBSO,A@2,$13} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.2]
        mul (8|M0)               acc2.0<1>:f   r66.0<1;1,0>:f    -1.442695e+00:f               {$9.dst}
        mad (8|M0)               acc3.0<1>:f   -r67.0<1;0>:f     r28.0<1;0>:f      r2.4<0>:f        {Compacted,F@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r24.0<1;0>:f      r2.3<0>:f        {Compacted}
        mul (8|M0)               r11.0<1>:f    acc1.0<1;1,0>:f   1.442695e+00:f              
(W)     shl (1|M0)               r5.0<1>:d     r2.1<0;1,0>:d     2:w               {Compacted,I@1}
        math.exp (8|M0)          r43.0<1>:f    r16.0<1;1,0>:f                   {$14}
(W)     send.ugm (1|M0)          r64      r5      null:0  a0.2        0x2210C500           {ExBSO,A@1,$15} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.2]
        rndz (8|M0)              r25.0<1>:f    acc2.0<1;1,0>:f                  {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc3.0<1;0>:f     r28.0<1;0>:f      r2.3<0>:f        {Compacted}
        mul (8|M0)               r17.0<1>:f    acc0.0<1;1,0>:f   1.442695e+00:f              
        math.exp (8|M0)          r120.0<1>:f   r11.0<1;1,0>:f                   {@4,$0}
        cmp (8|M0)    (gt)f0.1   null<1>:f     r74.0<1;1,0>:f    105.0:f              
        math.exp (8|M0)          r42.0<1>:f    r24.0<1;1,0>:f                   {$1}
        mad (8|M0)               acc0.0<1>:f   -r66.0<1;0>:f     r25.0<1;0>:f      r2.4<0>:f        {Compacted,F@4}
        mul (8|M0)               r13.0<1>:f    acc1.0<1;1,0>:f   1.442695e+00:f              
        math.exp (8|M0)          r99.0<1>:f    r17.0<1;1,0>:f                   {@4,$2}
        cmp (8|M0)    (gt)f0.0   null<1>:f     r70.0<1;1,0>:f    105.0:f              
        math.exp (8|M0)          r40.0<1>:f    r28.0<1;1,0>:f                   {$3}
        sync.nop                             null                             {Compacted,$0.dst}
        mul (8|M0)               acc1.0<1>:f   r43.0<1;1,0>:f    r120.0<1;1,0>:f  {Compacted,$14.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r25.0<1;0>:f      r2.3<0>:f        {Compacted}
        math.exp (8|M0)          r68.0<1>:f    r13.0<1;1,0>:f                   {@4,$4}
        cmp (8|M0)    (lt)f1.1   null<1>:f     r74.0<1;1,0>:f    -105.0:f              
        cmp (8|M0)    (gt)f1.0   null<1>:f     r67.0<1;1,0>:f    105.0:f              
        sync.nop                             null                             {Compacted,$2.dst}
        mul (8|M0)               acc2.0<1>:f   r42.0<1;1,0>:f    r99.0<1;1,0>:f   {Compacted,$1.dst}
        add (8|M0)               r43.0<1>:f    acc1.0<1;1,0>:f   1.0:f               {Compacted}
        mul (8|M0)               r9.0<1>:f     acc0.0<1;1,0>:f   1.442695e+00:f              
(f0.1)  mov (8|M0)               r43.0<1>:f    1.0:f                              
        cmp (8|M0)    (lt)f0.1   null<1>:f     r70.0<1;1,0>:f    -105.0:f              
        math.exp (8|M0)          r41.0<1>:f    r25.0<1;1,0>:f                   {$5}
        sync.nop                             null                             {Compacted,$4.dst}
        mul (8|M0)               acc0.0<1>:f   r40.0<1;1,0>:f    r68.0<1;1,0>:f   {Compacted,$3.dst}
        add (8|M0)               r42.0<1>:f    acc2.0<1;1,0>:f   1.0:f               {Compacted}
        math.exp (8|M0)          r48.0<1>:f    r9.0<1;1,0>:f                    {@5,$6}
(f0.0)  mov (8|M0)               r42.0<1>:f    1.0:f                              
        cmp (8|M0)    (lt)f0.0   null<1>:f     r67.0<1;1,0>:f    -105.0:f              
(~f1.1) sel (8|M0)               r99.0<1>:f    r43.0<1;1,0>:f    inf:f               {F@6}
        add (8|M0)               r40.0<1>:f    acc0.0<1;1,0>:f   1.0:f               {Compacted}
(~f0.1) sel (8|M0)               r92.0<1>:f    r42.0<1;1,0>:f    inf:f               {F@4}
        cmp (8|M0)    (gt)f1.1   null<1>:f     r66.0<1;1,0>:f    105.0:f              
(f1.0)  mov (8|M0)               r40.0<1>:f    1.0:f                              
        sync.nop                             null                             {Compacted,$6.dst}
        mul (8|M0)               acc0.0<1>:f   r41.0<1;1,0>:f    r48.0<1;1,0>:f   {Compacted,$5.dst}
        and (8|M0)    (eq)f0.1   r94.0<1>:d    r99.0<1;1,0>:d    2139095040:d               {A@4}
        cmp (8|M0)    (lt)f1.0   null<1>:f     r66.0<1;1,0>:f    -105.0:f              
(~f0.0) sel (8|M0)               r79.0<1>:f    r40.0<1;1,0>:f    inf:f               {F@3}
        and (8|M0)    (eq)f0.0   r97.0<1>:d    r92.0<1;1,0>:d    2139095040:d               {F@1}
        add (8|M0)               r41.0<1>:f    acc0.0<1;1,0>:f   1.0:f               {Compacted}
(f1.1)  mov (8|M0)               r41.0<1>:f    1.0:f                              
        and (8|M0)    (eq)f1.1   null<1>:d     r99.0<1;1,0>:d    8388607:d               {F@1}
(W)     mov (1|M0)               r2.2<1>:hf    0x1:hf                             
(W)     mov (1|M0)               r2.6<1>:uw    f0.0<0;1,0>:uw                   {Compacted}
(~f1.0) sel (8|M0)               r78.0<1>:f    r41.0<1;1,0>:f    inf:f              
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r94.0<1;1,0>:ud   0x64000000:ud              {A@1}
(W)     mov (1|M0)               r2.2<1>:f     0x4F800000:f                               {Compacted}
        cmp (8|M0)    (eq)f0.0   null<1>:d     r94.0<1;1,0>:d    0:w               {Compacted}
(f1.1)  sel (8|M0)               r5.0<1>:uw    r2.2<0;1,0>:uw    0x0:uw              {$15.src}
(W)     mov (1|M0)               f1.1<1>:uw    r2.6<0;1,0>:uw                   {I@4}
(f0.1)  sel (8|M0)               r72.0<1>:f    r2.2<0;1,0>:f     1.0:f               {F@1}
(f1.0)  mov (8|M0)               r72.0<1>:f    0x2F800000:f                              
        cmp (8|M0)    (eq)f1.0   null<1>:d     r97.0<1;1,0>:d    0:w               {F@1}
(f0.0)  sel (8|M0)               r6.0<1>:uw    r2.2<0;1,0>:uw    0x0:uw              {$13.src}
(f1.1)  sel (8|M0)               r71.0<1>:f    r2.2<0;1,0>:f     1.0:f              
        and (8|M0)    (eq)f0.0   r107.0<1>:d   r79.0<1;1,0>:d    2139095040:d              
        cmp (8|M0)    (ge)f1.1   null<1>:ud    r97.0<1;1,0>:ud   0x64000000:ud              {F@1}
        and (8|M0)    (eq)f0.1   null<1>:d     r92.0<1;1,0>:d    8388607:d              
(W)     mov (1|M0)               r2.3<1>:uw    f1.0<0;1,0>:uw                  
(f1.0)  sel (8|M0)               r4.0<1>:uw    r2.2<0;1,0>:uw    0x0:uw             
        and (8|M0)    (eq)f1.0   r115.0<1>:d   r78.0<1;1,0>:d    2139095040:d              
(f1.1)  mov (8|M0)               r71.0<1>:f    0x2F800000:f                              
        cmp (8|M0)    (ge)f1.1   null<1>:ud    r107.0<1;1,0>:ud  0x64000000:ud              {A@1}
(f0.1)  sel (8|M0)               r3.0<1>:uw    r2.2<0;1,0>:uw    0x0:uw             
(W)     mov (1|M0)               r2.6<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
        and (8|M0)    (eq)f0.1   null<1>:d     r79.0<1;1,0>:d    8388607:d              
(f0.0)  sel (8|M0)               r73.0<1>:f    r2.2<0;1,0>:f     1.0:f              
(f1.1)  mov (8|M0)               r73.0<1>:f    0x2F800000:f                              
(W)     mov (1|M0)               f1.1<1>:uw    r2.6<0;1,0>:uw                   {A@1}
        cmp (8|M0)    (eq)f1.0   null<1>:d     r107.0<1;1,0>:d   0:w              
        or (8|M0)     (ne)f0.0   null<1>:uw    r6.0<1;1,0>:uw    r5.0<1;1,0>:uw  
(f0.1)  sel (8|M0)               r5.0<1>:uw    r2.2<0;1,0>:uw    0x0:uw             
        and (8|M0)    (eq)f0.1   null<1>:d     r78.0<1;1,0>:d    8388607:d              
(f1.1)  sel (8|M0)               r65.0<1>:f    r2.2<0;1,0>:f     1.0:f              
(W)     mov (1|M0)               f1.1<1>:uw    r2.3<0;1,0>:uw                   {F@1}
        or (8|M0)     (ne)f1.1   null<1>:uw    r4.0<1;1,0>:uw    r3.0<1;1,0>:uw  
(f1.0)  sel (8|M0)               r7.0<1>:uw    r2.2<0;1,0>:uw    0x0:uw             
(W)     mov (1|M0)               r2.7<1>:uw    f0.1<0;1,0>:uw                  
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r115.0<1;1,0>:ud  0x64000000:ud             
(W)     mov (1|M0)               r2.3<1>:uw    f1.1<0;1,0>:uw                  
(W)     mov (1|M0)               f1.1<1>:uw    r2.7<0;1,0>:uw                   {I@3}
        cmp (8|M0)    (eq)f0.1   null<1>:d     r115.0<1;1,0>:d   0:w              
(W)     mov (1|M0)               r2.8<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
        or (8|M0)     (ne)f1.0   null<1>:uw    r7.0<1;1,0>:uw    r5.0<1;1,0>:uw  
(f1.1)  sel (8|M0)               r5.0<1>:uw    r2.2<0;1,0>:uw    0x0:uw             
(W)     mov (1|M0)               f1.1<1>:uw    r2.8<0;1,0>:uw                   {I@3}
        sync.nop                             null                             {Compacted,$11.dst}
        mul (8|M0)               acc0.0<1>:f   r63.0<1;1,0>:f    r123.0<1;1,0>:f  {Compacted,$10.dst}
        mul (8|M0)               r33.0<1>:f    r99.0<1;1,0>:f    r72.0<1;1,0>:f   {Compacted}
(W)     not (1|M0)               f0.0<1>:uw    f0.0<0;1,0>:uw                   {Compacted}
(f0.1)  sel (8|M0)               r6.0<1>:uw    r2.2<0;1,0>:uw    0x0:uw             
        mul (8|M0)               acc1.0<1>:f   r62.0<1;1,0>:f    r124.0<1;1,0>:f  {Compacted,$12.dst}
        mul (8|M0)               r32.0<1>:f    r92.0<1;1,0>:f    r71.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r22.0<1;1,0>:f   {Compacted}
        math.inv (8|M0)          r33.0<1>:f    r33.0<1;1,0>:f                   {@4,$7}
(f1.1)  mov (8|M0)               r65.0<1>:f    0x2F800000:f                              
        or (8|M0)     (ne)f0.1   null<1>:uw    r6.0<1;1,0>:uw    r5.0<1;1,0>:uw   {I@1}
(W)     not (1|M0)               f1.1<1>:uw    r2.3<0;1,0>:uw                   {F@1}
        mul (8|M0)               acc2.0<1>:f   r69.0<1;1,0>:f    r125.0<1;1,0>:f  {Compacted,$13.dst}
        mul (8|M0)               r28.0<1>:f    r79.0<1;1,0>:f    r73.0<1;1,0>:f   {Compacted}
(W)     not (1|M0)               f1.0<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r21.0<1;1,0>:f   {Compacted}
        math.inv (8|M0)          r32.0<1>:f    r32.0<1;1,0>:f                   {$8}
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:f     acc0.0<1;1,0>:f   r99.0<1;1,0>:f  
        mul (8|M0)               acc3.0<1>:f   r64.0<1;1,0>:f    r126.0<1;1,0>:f  {Compacted,$15.dst}
        mul (8|M0)               acc0.0<1>:f   r33.0<1;1,0>:f    acc0.0<1;1,0>:f  {$7.dst}
        mul (8|M0)               r18.0<1>:f    r78.0<1;1,0>:f    r65.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r20.0<1;1,0>:f   {Compacted}
(W)     not (1|M0)               f0.1<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
        math.inv (8|M0)          r28.0<1>:f    r28.0<1;1,0>:f                   {@7,$9}
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     acc1.0<1;1,0>:f   r92.0<1;1,0>:f   {I@3}
        mul (8|M0)               acc1.0<1>:f   r32.0<1;1,0>:f    acc1.0<1;1,0>:f  {$8.dst}
        mul (8|M0)               acc3.0<1>:f   acc3.0<1;1,0>:f   r19.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r33.0<1>:f    acc0.0<1;1,0>:f   r72.0<1;1,0>:f   {Compacted}
        math.inv (8|M0)          r18.0<1>:f    r18.0<1;1,0>:f                   {@6,$10}
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:f     acc2.0<1;1,0>:f   r79.0<1;1,0>:f   {I@2}
(f0.0)  mov (8|M0)               r33.0<1>:f    1.0:f                              
        mul (8|M0)               acc0.0<1>:f   r28.0<1;1,0>:f    acc2.0<1;1,0>:f  {$9.dst}
        mul (8|M0)               r32.0<1>:f    acc1.0<1;1,0>:f   r71.0<1;1,0>:f   {Compacted}
(f0.1)  cmp (8|M0)    (eq)f0.1   null<1>:f     acc3.0<1;1,0>:f   r78.0<1;1,0>:f   {I@1}
        add (8|M0)               acc1.0<1>:f   r33.0<1;1,0>:f    0.0:f               {Compacted,F@4}
(f1.1)  mov (8|M0)               r32.0<1>:f    1.0:f                              
        mul (8|M0)               r18.0<1>:f    r18.0<1;1,0>:f    acc3.0<1;1,0>:f  {$10.dst}
        mul (8|M0)               r28.0<1>:f    acc0.0<1;1,0>:f   r73.0<1;1,0>:f   {Compacted}
        add (8|M0)               r4.0<1>:f     acc1.0<1;1,0>:f   r32.0<1;1,0>:f   {Compacted,F@3}
(f1.0)  mov (8|M0)               r28.0<1>:f    1.0:f                              
(W)     mul (1|M0)               acc0.0<1>:d   r75.0<0;1,0>:d    r5.10<0;1,0>:uw  {Compacted,A@2}
        mul (8|M0)               r18.0<1>:f    r18.0<1;1,0>:f    r65.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc2.0<1>:f   r4.0<1;1,0>:f     r28.0<1;1,0>:f   {Compacted,F@2}
(W)     mach (1|M0)              r6.0<1>:d     r75.0<0;1,0>:d    r5.5<0;1,0>:d    {Compacted}
(f0.1)  mov (8|M0)               r18.0<1>:f    1.0:f                              
(W)     mov (1|M0)               a0.0<1>:ud    r6.6<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r6.0<1>:d     r6.0<0;1,0>:d     r2.0<0;1,0>:d    {Compacted,I@2}
        add (8|M0)               r18.0<1>:f    acc2.0<1;1,0>:f   r18.0<1;1,0>:f   {Compacted,F@1}
(W)     shl (1|M0)               r6.0<1>:d     r6.0<0;1,0>:d     2:w               {Compacted,I@1}
        mul (8|M0)               r18.0<1>:f    r18.0<1;1,0>:f    0.25:f               {Compacted,F@1}
(W)     send.ugm (1|M0)          null     r6      r18:1   a0.0        0x2200B704           {ExBSO,A@1,$11} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
L20176:
        join (8|M0)                          L20192                                
L20192:
(W)     mov (8|M0)               r112.0<1>:f   r89.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r112    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L20216:
(W)     mov (16|M0)              null<1>:ud    0x51765F78:ud                             
(W)     mov (16|M0)              null<1>:ud    0x40FFE33C:ud                             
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
