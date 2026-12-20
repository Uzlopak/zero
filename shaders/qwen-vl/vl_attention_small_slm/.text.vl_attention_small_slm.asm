L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     and (1|M0)               r127.0<1>:uw  r0.4<0;1,0>:uw    0xFF:uw             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@2}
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
(W)     mov (8|M0)               r53.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
        and (8|M0)    (eq)f0.0   r55.0<1>:d    r1.0<1;1,0>:uw    7:w               {A@1}
        shr (8|M0)               r54.0<1>:ud   r1.0<1;1,0>:uw    3:w              
        shl (8|M0)               r2.0<1>:d     r1.0<1;1,0>:uw    2:w              
        shl (8|M0)               r59.0<1>:d    r54.0<1;1,0>:d    5:w               {Compacted,I@2}
        or (8|M0)                r5.0<1>:d     r55.0<1;1,0>:d    8:w               {Compacted}
(W)     mov (1|M0)               r4.0<1>:d     8:w                              
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r55.0<1;1,0>:ud   r4.4<0;1,0>:ud  
        or (8|M0)                acc0.0<1>:d   r59.0<1;1,0>:d    r55.0<1;1,0>:d   {I@4}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r5.0<1;1,0>:ud    r4.4<0;1,0>:ud   {I@4}
        add (8|M0)               r56.0<1>:d    r2.0<1;1,0>:d     4096:w              
        bfn.0xFE (8|M0)          r6.0<1>:ud    r55.0<1;0>:ud     r4.0<0;0>:ud      r59.0<1>:ud      {I@5} // s0|s1|s2
        shl (8|M0)               r61.0<1>:d    acc0.0<1;1,0>:d   2:w              
(W)     mov (1|M0)               r5.0<1>:d     24:w                              
        or (8|M0)                r2.0<1>:d     r55.0<1;1,0>:d    16:w               {Compacted}
(W)     mov (1|M0)               r4.0<1>:d     16:w                              
        or (8|M0)                r3.0<1>:d     r55.0<1;1,0>:d    24:w               {Compacted,$1.dst}
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r55.0<1;1,0>:ud   0x4:uw             
(W)     mov (1|M0)               r58.11<1>:uw  f1.1<0;1,0>:uw                  
(W)     mov (1|M0)               r58.10<1>:uw  f1.0<0;1,0>:uw                   {Compacted}
        bfn.0xFE (8|M0)          r71.0<1>:ud   r55.0<1;0>:ud     r5.0<0;0>:ud      r59.0<1>:ud      {I@7} // s0|s1|s2
        bfn.0xFE (8|M0)          r69.0<1>:ud   r55.0<1;0>:ud     r4.0<0;0>:ud      r59.0<1>:ud      {I@6} // s0|s1|s2
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r2.0<1;1,0>:ud    r4.4<0;1,0>:ud  
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r3.0<1;1,0>:ud    r4.4<0;1,0>:ud   {I@7}
(W)     mul (1|M0)               r58.1<1>:d    r53.6<0;1,0>:d    288:w              
        shl (8|M0)               r57.0<1>:d    r54.0<1;1,0>:d    7:w               {Compacted}
        shl (8|M0)               r64.0<1>:d    r6.0<1;1,0>:d     2:w               {Compacted}
        shl (8|M0)               r71.0<1>:d    r71.0<1;1,0>:d    2:w               {Compacted,I@7}
        shl (8|M0)               r69.0<1>:d    r69.0<1;1,0>:d    2:w               {Compacted,I@7}
(W)     mul (1|M0)               r58.0<1>:d    r53.6<0;1,0>:d    72:w               {Compacted}
(W)     mov (1|M0)               r58.3<1>:d    0:w                              
        add (8|M0)               r62.0<1>:d    r61.0<1;1,0>:d    2048:w              
        add (8|M0)               r63.0<1>:d    r61.0<1;1,0>:d    2112:w              
        add (8|M0)               r67.0<1>:d    r61.0<1;1,0>:d    2080:w              
        add (8|M0)               r68.0<1>:d    r61.0<1;1,0>:d    2064:w              
(W)     mov (1|M0)               r58.12<1>:uw  f0.1<0;1,0>:uw                  
(W)     mov (1|M0)               r58.9<1>:uw   f1.1<0;1,0>:uw                  
(W)     add (1|M0)               r58.2<1>:d    r58.1<0;1,0>:d    4608:w              
        add (8|M0)               r60.0<1>:d    r57.0<1;1,0>:d    2048:w              
(W)     mov (1|M0)               r58.8<1>:uw   f1.0<0;1,0>:uw                   {Compacted}
        add (8|M0)               r65.0<1>:d    r64.0<1;1,0>:d    2048:w              
        add (8|M0)               r66.0<1>:d    r64.0<1;1,0>:d    2112:w              
        add (8|M0)               r72.0<1>:d    r71.0<1;1,0>:d    2048:w              
        add (8|M0)               r70.0<1>:d    r69.0<1;1,0>:d    2048:w              
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r55.0<1;1,0>:ud   0x2:uw             
L904:
(W)     shl (1|M0)               r2.0<1>:d     r58.3<0;1,0>:d    4:w               {Compacted}
        mov (8|M0)               r110.0<1>:f   r55.0<1;1,0>:f                   {Compacted}
        add (8|M0)               r73.0<1>:d    r54.0<1;1,0>:d    r2.0<0;1,0>:d    {Compacted,I@1}
        mul (8|M0)               acc0.0<1>:d   r73.0<1;1,0>:d    13824:w               {I@1}
        add (8|M0)               r74.0<1>:d    r58.1<0;1,0>:d    acc0.0<1;1,0>:d 
        add3 (8|M0)              r78.0<1>:d    r58.1<0;0>:d      acc0.0<1;0>:d     32:w              
        add3 (8|M0)              r79.0<1>:d    r58.1<0;0>:d      acc0.0<1;0>:d     40:w              
        add3 (8|M0)              r80.0<1>:d    r58.1<0;0>:d      acc0.0<1;0>:d     48:w              
        add3 (8|M0)              r81.0<1>:d    r58.1<0;0>:d      acc0.0<1;0>:d     56:w              
        add3 (8|M0)              r82.0<1>:d    r58.1<0;0>:d      acc0.0<1;0>:d     64:w              
        add3 (8|M0)              r83.0<1>:d    r58.1<0;0>:d      acc0.0<1;0>:d     72:w              
        add3 (8|M0)              r84.0<1>:d    r58.1<0;0>:d      acc0.0<1;0>:d     80:w              
        add3 (8|M0)              r85.0<1>:d    r58.1<0;0>:d      acc0.0<1;0>:d     88:w              
        add3 (8|M0)              r86.0<1>:d    r58.1<0;0>:d      acc0.0<1;0>:d     96:w              
        add3 (8|M0)              r87.0<1>:d    r58.1<0;0>:d      acc0.0<1;0>:d     104:w              
        add3 (8|M0)              r88.0<1>:d    r58.1<0;0>:d      acc0.0<1;0>:d     112:w              
        add3 (8|M0)              r89.0<1>:d    r58.1<0;0>:d      acc0.0<1;0>:d     120:w              
        add3 (8|M0)              r90.0<1>:d    r58.1<0;0>:d      acc0.0<1;0>:d     128:w              
        add3 (8|M0)              r91.0<1>:d    r58.1<0;0>:d      acc0.0<1;0>:d     136:w              
        add3 (8|M0)              r92.0<1>:d    r58.1<0;0>:d      acc0.0<1;0>:d     144:w              
        add3 (8|M0)              r93.0<1>:d    r58.1<0;0>:d      acc0.0<1;0>:d     152:w              
        add3 (8|M0)              r94.0<1>:d    r58.1<0;0>:d      acc0.0<1;0>:d     160:w              
        add3 (8|M0)              r95.0<1>:d    r58.1<0;0>:d      acc0.0<1;0>:d     168:w              
        add3 (8|M0)              r96.0<1>:d    r58.1<0;0>:d      acc0.0<1;0>:d     176:w              
        add3 (8|M0)              r97.0<1>:d    r58.1<0;0>:d      acc0.0<1;0>:d     184:w              
        add3 (8|M0)              r98.0<1>:d    r58.1<0;0>:d      acc0.0<1;0>:d     192:w              
        add3 (8|M0)              r99.0<1>:d    r58.1<0;0>:d      acc0.0<1;0>:d     200:w              
        add3 (8|M0)              r100.0<1>:d   r58.1<0;0>:d      acc0.0<1;0>:d     208:w              
        add3 (8|M0)              r101.0<1>:d   r58.1<0;0>:d      acc0.0<1;0>:d     216:w              
        add3 (8|M0)              r102.0<1>:d   r58.1<0;0>:d      acc0.0<1;0>:d     224:w              
        add3 (8|M0)              r103.0<1>:d   r58.1<0;0>:d      acc0.0<1;0>:d     232:w              
        add3 (8|M0)              r104.0<1>:d   r58.1<0;0>:d      acc0.0<1;0>:d     240:w              
        add3 (8|M0)              r105.0<1>:d   r58.1<0;0>:d      acc0.0<1;0>:d     248:w              
        add3 (8|M0)              r106.0<1>:d   r58.1<0;0>:d      acc0.0<1;0>:d     256:w              
        add3 (8|M0)              r107.0<1>:d   r58.1<0;0>:d      acc0.0<1;0>:d     264:w              
        add3 (8|M0)              r108.0<1>:d   r58.1<0;0>:d      acc0.0<1;0>:d     272:w              
        add3 (8|M0)              r109.0<1>:d   r58.1<0;0>:d      acc0.0<1;0>:d     280:w              
        or (8|M0)                r75.0<1>:d    r74.0<1;1,0>:d    8:w               {Compacted}
        or (8|M0)                r76.0<1>:d    r74.0<1;1,0>:d    16:w               {Compacted}
        or (8|M0)                r77.0<1>:d    r74.0<1;1,0>:d    24:w               {Compacted}
L1496:
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r110.0<1;1,0>:ud  r4.4<0;1,0>:ud   {F@1}
(f1.1)  cmp (8|M0)    (lt)f1.1   null<1>:ud    r73.0<1;1,0>:ud   r4.4<0;1,0>:ud  
(f1.1)  goto (8|M0)                          L1584                  L1584                
L1544:
        mov (8|M0)               r111.0<1>:ud  0xFF800000:ud                              {$12.src}
        mov (8|M0)               r112.0<1>:f   -inf:f                               {Compacted,$14.src}
        goto (8|M0)                          L1584                  L13984                
L1584:
        join (8|M0)                          L13984                                
L1600:
(W)     mov (1|M0)               a0.0<1>:ud    r4.5<0;1,0>:d                    {A@1}
        mul (8|M0)               acc0.0<1>:d   r110.0<1;1,0>:d   13824:w              
        add3 (8|M0)              r2.0<1>:d     acc0.0<1;0>:d     r58.1<0;0>:d      4608:w               {$14.src}
        sync.allrd                           ($7,$8)                
        send.ugm (8|M0)          r6       r74     null:0  a0.0        0x22201500           {ExBSO,$5} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$1.src}
        send.ugm (8|M0)          r8       r2      null:0  a0.0        0x22201500           {ExBSO,A@1,$9} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        sync.allrd                           ($10,$11)                
        send.ugm (8|M0)          r10      r75     null:0  a0.0        0x22201500           {ExBSO,$4} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        or (8|M0)                r3.0<1>:d     r2.0<1;1,0>:d     8:w               {Compacted,$12.src}
        send.ugm (8|M0)          r14      r76     null:0  a0.0        0x22201500           {ExBSO,$6} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        send.ugm (8|M0)          r12      r3      null:0  a0.0        0x22201500           {ExBSO,A@1,$2} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        or (8|M0)                r16.0<1>:d    r2.0<1;1,0>:d     16:w               {Compacted}
        send.ugm (8|M0)          r19      r77     null:0  a0.0        0x22201500           {ExBSO,$13} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        send.ugm (8|M0)          r17      r16     null:0  a0.0        0x22201500           {ExBSO,A@1,$15} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        or (8|M0)                r21.0<1>:d    r2.0<1;1,0>:d     24:w               {Compacted}
        send.ugm (8|M0)          r24      r78     null:0  a0.0        0x22201500           {ExBSO,$3} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        send.ugm (8|M0)          r22      r21     null:0  a0.0        0x22201500           {ExBSO,A@1,$10} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        add3 (8|M0)              r26.0<1>:d    acc0.0<1;0>:d     r58.2<0;0>:d      32:w              
        send.ugm (8|M0)          r29      r79     null:0  a0.0        0x22201500           {ExBSO,$11} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        send.ugm (8|M0)          r27      r26     null:0  a0.0        0x22201500           {ExBSO,A@1,$1} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        add3 (8|M0)              r31.0<1>:d    acc0.0<1;0>:d     r58.2<0;0>:d      40:w              
        send.ugm (8|M0)          r34      r80     null:0  a0.0        0x22201500           {ExBSO,$0} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        send.ugm (8|M0)          r32      r31     null:0  a0.0        0x22201500           {ExBSO,A@1,$7} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        add3 (8|M0)              r3.0<1>:d     acc0.0<1;0>:d     r58.2<0;0>:d      48:w               {$2.src}
        send.ugm (8|M0)          r38      r81     null:0  a0.0        0x22201500           {ExBSO,$8} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        send.ugm (8|M0)          r36      r3      null:0  a0.0        0x22201500           {ExBSO,A@1,$14} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        add3 (8|M0)              r2.0<1>:d     acc0.0<1;0>:d     r58.2<0;0>:d      56:w               {$9.src}
        send.ugm (8|M0)          r45      r82     null:0  a0.0        0x22201500           {ExBSO,$12} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        send.ugm (8|M0)          r40      r2      null:0  a0.0        0x22201500           {ExBSO,A@1,$5} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        add3 (8|M0)              r3.0<1>:d     acc0.0<1;0>:d     r58.2<0;0>:d      64:w               {$14.src}
        send.ugm (8|M0)          r49      r3      null:0  a0.0        0x22201500           {ExBSO,A@1,$9} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$15.src}
        mul (8|M0)               r16.0<1>:f    r6.0<1;1,0>:f     0x3DF15BF0:f               {$5.dst}
        mul (8|M0)               r21.0<1>:f    r7.0<1;1,0>:f     0x3DF15BF0:f               {$10.src}
        mov (8|M0)               r42.0<1>:hf   r8.0<1;1,0>:f                    {$9.dst}
        mov (8|M0)               r43.0<1>:hf   r9.0<1;1,0>:f                   
        mov (8|M0)               r4.0<1>:hf    r16.0<1;1,0>:f                   {F@4}
        sync.nop                             null                             {Compacted,$1.src}
        mov (8|M0)               r26.0<1>:hf   r21.0<1;1,0>:f                   {F@4}
        sync.nop                             null                             {Compacted,$7.src}
        mul (8|M0)               r31.0<1>:hf   r4.0<1;1,0>:hf    r42.0<1;1,0>:hf  {F@2}
        mul (8|M0)               r44.0<1>:hf   r26.0<1;1,0>:hf   r43.0<1;1,0>:hf  {F@2}
        mov (8|M0)               r6.0<2>:uw    r31.0<1;1,0>:uw                  {F@2}
        mov (8|M0)               r6.1<2>:uw    r44.0<1;1,0>:uw                  {F@1}
        sync.nop                             null                             {Compacted,$0.src}
        mul (8|M0)               r47.0<1>:f    r10.0<1;1,0>:f    0x3DF15BF0:f               {$4.dst}
        mul (8|M0)               r48.0<1>:f    r11.0<1;1,0>:f    0x3DF15BF0:f              
        send.slm (8|M0)          null     r56     r6:1    0x0            0x02000504           {A@1,$4} // wr:1+1, rd:0; store.slm.d32.a32
        mov (8|M0)               r8.0<1>:hf    r13.0<1;1,0>:f                   {$2.dst}
        mov (8|M0)               r4.0<1>:hf    r12.0<1;1,0>:f                  
        sync.nop                             null                             {Compacted,$5.src}
        mov (8|M0)               r2.0<1>:hf    r47.0<1;1,0>:f                   {F@4}
        mov (8|M0)               r7.0<1>:hf    r48.0<1;1,0>:f                   {F@4}
        mul (8|M0)               r9.0<1>:hf    r2.0<1;1,0>:hf    r4.0<1;1,0>:hf   {F@2}
        mul (8|M0)               r16.0<1>:hf   r7.0<1;1,0>:hf    r8.0<1;1,0>:hf   {F@2}
        send.ugm (8|M0)          r42      r83     null:0  a0.0        0x22201500           {ExBSO,$4} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        add3 (8|M0)              r10.0<1>:d    acc0.0<1;0>:d     r58.2<0;0>:d      72:w              
        mov (8|M0)               r26.0<2>:uw   r9.0<1;1,0>:uw                   {F@2}
        mov (8|M0)               r26.1<2>:uw   r16.0<1;1,0>:uw                  {F@1}
        send.ugm (8|M0)          r51      r10     null:0  a0.0        0x22201500           {ExBSO,A@3,$6} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        mul (8|M0)               r21.0<1>:f    r15.0<1;1,0>:f    0x3DF15BF0:f               {$6.dst}
        mul (8|M0)               r11.0<1>:f    r14.0<1;1,0>:f    0x3DF15BF0:f              
        send.slm (8|M0)          r7       r56     null:0  0x0            0x02100500           {$2} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          null     r56     r26:1   0x0            0x02000504           {A@1,$13} // wr:1+1, rd:0; store.slm.d32.a32
        mov (8|M0)               r12.0<1>:hf   r17.0<1;1,0>:f                   {$15.dst}
        mov (8|M0)               r2.0<1>:hf    r18.0<1;1,0>:f                  
        sync.nop                             null                             {Compacted,$4.src}
        mov (8|M0)               r6.0<1>:hf    r21.0<1;1,0>:f                   {F@4}
        sync.nop                             null                             {Compacted,$9.src}
        mov (8|M0)               r3.0<1>:hf    r11.0<1;1,0>:f                   {F@4}
        send.ugm (8|M0)          r13      r84     null:0  a0.0        0x22201500           {ExBSO,$13} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        mul (8|M0)               r8.0<1>:hf    r6.0<1;1,0>:hf    r2.0<1;1,0>:hf   {F@2}
        mul (8|M0)               r4.0<1>:hf    r3.0<1;1,0>:hf    r12.0<1;1,0>:hf  {F@2}
        mul (8|M0)               r9.0<1>:f     r19.0<1;1,0>:f    0x3DF15BF0:f               {$13.dst}
        mov (8|M0)               r16.0<2>:uw   r4.0<1;1,0>:uw                   {F@2}
        mov (8|M0)               r16.1<2>:uw   r8.0<1;1,0>:uw                  
        mul (8|M0)               r15.0<1>:f    r20.0<1;1,0>:f    0x3DF15BF0:f              
        send.slm (8|M0)          r21      r56     null:0  0x0            0x02100500           {$15} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          null     r56     r16:1   0x0            0x02000504           {A@1,$3} // wr:1+1, rd:0; store.slm.d32.a32
        mov (8|M0)               r17.0<1>:hf   r22.0<1;1,0>:f                   {$10.dst}
        mov (8|M0)               r18.0<1>:hf   r23.0<1;1,0>:f                  
        sync.nop                             null                             {Compacted,$6.src}
        mov (8|M0)               r10.0<1>:hf   r9.0<1;1,0>:f                    {F@4}
        mov (8|M0)               r11.0<1>:hf   r15.0<1;1,0>:f                   {F@4}
        mul (8|M0)               r2.0<1>:hf    r10.0<1;1,0>:hf   r17.0<1;1,0>:hf  {F@2}
        mul (8|M0)               r3.0<1>:hf    r11.0<1;1,0>:hf   r18.0<1;1,0>:hf  {F@2}
        mov (8|M0)               r19.0<2>:uw   r2.0<1;1,0>:uw                   {F@2}
        mov (8|M0)               r19.1<2>:uw   r3.0<1;1,0>:uw                   {F@1}
        mul (8|M0)               r6.0<1>:f     r24.0<1;1,0>:f    0x3DF15BF0:f               {$3.dst}
        mul (8|M0)               r12.0<1>:f    r25.0<1;1,0>:f    0x3DF15BF0:f              
        send.slm (8|M0)          r20      r56     null:0  0x0            0x02100500           {$10} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          null     r56     r19:1   0x0            0x02000504           {A@1,$11} // wr:1+1, rd:0; store.slm.d32.a32
        mov (8|M0)               r9.0<1>:hf    r27.0<1;1,0>:f                   {$1.dst}
        mov (8|M0)               r15.0<1>:hf   r28.0<1;1,0>:f                  
        mov (8|M0)               r4.0<1>:hf    r6.0<1;1,0>:f                    {F@4}
        mov (8|M0)               r8.0<1>:hf    r12.0<1;1,0>:f                   {F@4}
        mul (8|M0)               r10.0<1>:hf   r4.0<1;1,0>:hf    r9.0<1;1,0>:hf   {F@2}
        mul (8|M0)               r11.0<1>:hf   r8.0<1;1,0>:hf    r15.0<1;1,0>:hf  {F@2}
        mov (8|M0)               r2.0<2>:uw    r10.0<1;1,0>:uw                  {F@2}
        mov (8|M0)               r2.1<2>:uw    r11.0<1;1,0>:uw                  {F@1}
        sync.nop                             null                             {Compacted,$3.src}
        mul (8|M0)               r16.0<1>:f    r29.0<1;1,0>:f    0x3DF15BF0:f               {$11.dst}
        mul (8|M0)               r17.0<1>:f    r30.0<1;1,0>:f    0x3DF15BF0:f              
        send.slm (8|M0)          r22      r56     null:0  0x0            0x02100500           {$1} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          null     r56     r2:1    0x0            0x02000504           {A@1,$0} // wr:1+1, rd:0; store.slm.d32.a32
        mov (8|M0)               r18.0<1>:hf   r33.0<1;1,0>:f                   {$7.dst}
        mov (8|M0)               r12.0<1>:hf   r32.0<1;1,0>:f                  
        mov (8|M0)               r3.0<1>:hf    r16.0<1;1,0>:f                   {F@4}
        mov (8|M0)               r6.0<1>:hf    r17.0<1;1,0>:f                   {F@4}
        mul (8|M0)               r4.0<1>:hf    r3.0<1;1,0>:hf    r12.0<1;1,0>:hf  {F@2}
        mul (8|M0)               r8.0<1>:hf    r6.0<1;1,0>:hf    r18.0<1;1,0>:hf  {F@2}
        mov (8|M0)               r10.0<2>:uw   r4.0<1;1,0>:uw                   {F@2}
        mov (8|M0)               r10.1<2>:uw   r8.0<1;1,0>:uw                   {F@1}
        mul (8|M0)               r9.0<1>:f     r34.0<1;1,0>:f    0x3DF15BF0:f               {$0.dst}
        mul (8|M0)               r15.0<1>:f    r35.0<1;1,0>:f    0x3DF15BF0:f              
        send.slm (8|M0)          r23      r56     null:0  0x0            0x02100500           {$7} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          null     r56     r10:1   0x0            0x02000504           {A@1,$8} // wr:1+1, rd:0; store.slm.d32.a32
        sync.nop                             null                             {Compacted,$11.src}
        mov (8|M0)               r19.0<1>:hf   r37.0<1;1,0>:f                   {$14.dst}
        mov (8|M0)               r17.0<1>:hf   r36.0<1;1,0>:f                  
        mov (8|M0)               r11.0<1>:hf   r9.0<1;1,0>:f                    {F@4}
        mov (8|M0)               r16.0<1>:hf   r15.0<1;1,0>:f                   {F@4}
        sync.nop                             null                             {Compacted,$0.src}
        mul (8|M0)               r2.0<1>:hf    r11.0<1;1,0>:hf   r17.0<1;1,0>:hf  {F@2}
        mul (8|M0)               r3.0<1>:hf    r16.0<1;1,0>:hf   r19.0<1;1,0>:hf  {F@2}
        mov (8|M0)               r18.0<2>:uw   r2.0<1;1,0>:uw                   {F@2}
        mov (8|M0)               r18.1<2>:uw   r3.0<1;1,0>:uw                   {F@1}
        mul (8|M0)               r12.0<1>:f    r39.0<1;1,0>:f    0x3DF15BF0:f               {$8.dst}
        mul (8|M0)               r6.0<1>:f     r38.0<1;1,0>:f    0x3DF15BF0:f              
        send.slm (8|M0)          r24      r56     null:0  0x0            0x02100500           {$14} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          null     r56     r18:1   0x0            0x02000504           {A@1,$12} // wr:1+1, rd:0; store.slm.d32.a32
        mov (8|M0)               r9.0<1>:hf    r40.0<1;1,0>:f                   {$5.dst}
        mov (8|M0)               r15.0<1>:hf   r41.0<1;1,0>:f                  
        mov (8|M0)               r8.0<1>:hf    r12.0<1;1,0>:f                   {F@4}
        mov (8|M0)               r4.0<1>:hf    r6.0<1;1,0>:f                    {F@4}
        mul (8|M0)               r11.0<1>:hf   r8.0<1;1,0>:hf    r15.0<1;1,0>:hf  {F@2}
        sync.nop                             null                             {Compacted,$8.src}
        mul (8|M0)               r10.0<1>:hf   r4.0<1;1,0>:hf    r9.0<1;1,0>:hf   {F@2}
        mul (8|M0)               r17.0<1>:f    r46.0<1;1,0>:f    0x3DF15BF0:f               {$12.dst}
        mov (8|M0)               r2.0<2>:uw    r10.0<1;1,0>:uw                  {F@2}
        mov (8|M0)               r2.1<2>:uw    r11.0<1;1,0>:uw                 
        mul (8|M0)               r16.0<1>:f    r45.0<1;1,0>:f    0x3DF15BF0:f              
        send.slm (8|M0)          r25      r56     null:0  0x0            0x02100500           {$5} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          null     r56     r2:1    0x0            0x02000504           {A@1,$9} // wr:1+1, rd:0; store.slm.d32.a32
        mov (8|M0)               r19.0<1>:hf   r50.0<1;1,0>:f                   {$9.dst}
        mov (8|M0)               r12.0<1>:hf   r49.0<1;1,0>:f                  
        mov (8|M0)               r6.0<1>:hf    r17.0<1;1,0>:f                   {F@4}
        mov (8|M0)               r3.0<1>:hf    r16.0<1;1,0>:f                   {F@4}
        mul (8|M0)               r8.0<1>:hf    r6.0<1;1,0>:hf    r19.0<1;1,0>:hf  {F@2}
        mul (8|M0)               r4.0<1>:hf    r3.0<1;1,0>:hf    r12.0<1;1,0>:hf  {F@2}
        mul (8|M0)               r9.0<1>:f     r42.0<1;1,0>:f    0x3DF15BF0:f               {$4.dst}
        mov (8|M0)               r10.0<2>:uw   r4.0<1;1,0>:uw                   {F@2}
        mov (8|M0)               r10.1<2>:uw   r8.0<1;1,0>:uw                  
        send.slm (8|M0)          r26      r56     null:0  0x0            0x02100500           {$4} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          null     r56     r10:1   0x0            0x02000504           {A@1,$6} // wr:1+1, rd:0; store.slm.d32.a32
        mul (8|M0)               r15.0<1>:f    r43.0<1;1,0>:f    0x3DF15BF0:f              
        mov (8|M0)               r17.0<1>:hf   r51.0<1;1,0>:f                   {$6.dst}
        mov (8|M0)               r11.0<1>:hf   r9.0<1;1,0>:f                    {F@3}
        mov (8|M0)               r27.0<1>:uw   r7.0<2;1,0>:uw                   {$2.dst}
        mov (8|M0)               r18.0<1>:hf   r52.0<1;1,0>:f                   {$12.src}
        mov (8|M0)               r10.0<1>:uw   r7.1<2;1,0>:uw                   {$6.src}
        mov (8|M0)               r16.0<1>:hf   r15.0<1;1,0>:f                   {F@4}
        sync.nop                             null                             {Compacted,$9.src}
        mul (8|M0)               r2.0<1>:hf    r11.0<1;1,0>:hf   r17.0<1;1,0>:hf  {F@3}
        mul (8|M0)               r6.0<1>:f     r13.0<1;1,0>:f    0x3DF15BF0:f               {$13.dst}
        mul (8|M0)               r12.0<1>:f    r14.0<1;1,0>:f    0x3DF15BF0:f              
        mul (8|M0)               r3.0<1>:hf    r16.0<1;1,0>:hf   r18.0<1;1,0>:hf  {F@4}
        mov (8|M0)               acc2.0<1>:f   r27.0<1;1,0>:hf                  {I@2}
        mov (8|M0)               r19.0<2>:uw   r2.0<1;1,0>:uw                   {F@5}
        sync.nop                             null                             {Compacted,$15.dst}
        mov (8|M0)               r13.0<1>:uw   r21.0<2;1,0>:uw                  {F@4}
        mov (8|M0)               acc3.0<1>:f   r10.0<1;1,0>:hf                  {I@3}
        mov (8|M0)               r2.0<1>:uw    r21.1<2;1,0>:uw                 
        mov (8|M0)               r4.0<1>:hf    r6.0<1;1,0>:f                   
        sync.nop                             null                             {Compacted,$10.dst}
        mov (8|M0)               r14.0<1>:uw   r20.1<2;1,0>:uw                  {F@5}
        mov (8|M0)               r8.0<1>:hf    r12.0<1;1,0>:f                  
        mov (8|M0)               r19.1<2>:uw   r3.0<1;1,0>:uw                   {F@5}
        add (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   acc3.0<1;1,0>:f 
        mov (8|M0)               r6.0<1>:f     r2.0<1;1,0>:hf                   {I@3}
        mov (8|M0)               r12.0<1>:uw   r20.0<2;1,0>:uw                  {F@3}
        mov (8|M0)               acc3.0<1>:f   r13.0<1;1,0>:hf                 
        send.slm (8|M0)          r9       r56     null:0  0x0            0x02100500           {$2} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,I@2}
        send.slm (8|M0)          null     r56     r19:1   0x0            0x02000504           {$13} // wr:1+1, rd:0; store.slm.d32.a32
        mov (8|M0)               r10.0<1>:uw   r22.0<2;1,0>:uw                  {$1.dst}
        mov (8|M0)               r18.0<1>:f    r14.0<1;1,0>:hf                 
        add (8|M0)               r17.0<1>:f    acc2.0<1;1,0>:f   0.0:f               {Compacted}
        mov (8|M0)               acc2.0<1>:f   r12.0<1;1,0>:hf                  {I@2}
        add (8|M0)               acc3.0<1>:f   acc3.0<1;1,0>:f   r6.0<1;1,0>:f    {Compacted,F@5}
        mov (8|M0)               r19.0<1>:uw   r22.1<2;1,0>:uw                  {$13.src}
        mov (8|M0)               r16.0<1>:uw   r23.0<2;1,0>:uw                  {$7.dst}
        mov (8|M0)               r20.0<1>:uw   r23.1<2;1,0>:uw                 
        mov (8|M0)               r13.0<1>:f    r10.0<1;1,0>:hf                  {I@4}
        add (8|M0)               r7.0<1>:f     acc2.0<1;1,0>:f   r18.0<1;1,0>:f   {Compacted,F@5}
        add (8|M0)               acc3.0<1>:f   r17.0<1;1,0>:f    acc3.0<1;1,0>:f  {F@5}
        mov (8|M0)               acc2.0<1>:f   r19.0<1;1,0>:hf                  {I@3}
        mov (8|M0)               r14.0<1>:uw   r24.0<2;1,0>:uw                  {$14.dst}
        mov (8|M0)               r22.0<1>:uw   r24.1<2;1,0>:uw                 
        mov (8|M0)               r6.0<1>:f     r16.0<1;1,0>:hf                  {I@4}
        mov (8|M0)               r12.0<1>:f    r20.0<1;1,0>:hf                  {I@3}
        add (8|M0)               acc3.0<1>:f   acc3.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,F@5}
        add (8|M0)               acc2.0<1>:f   r13.0<1;1,0>:f    acc2.0<1;1,0>:f 
        sync.nop                             null                             {Compacted,$4.dst}
        mov (8|M0)               r20.0<1>:uw   r26.0<2;1,0>:uw                  {F@3}
        mov (8|M0)               r21.0<1>:uw   r26.1<2;1,0>:uw                 
        mov (8|M0)               r10.0<1>:f    r14.0<1;1,0>:hf                  {I@4}
        mov (8|M0)               r17.0<1>:f    r22.0<1;1,0>:hf                  {I@3}
        add (8|M0)               r6.0<1>:f     r6.0<1;1,0>:f     r12.0<1;1,0>:f   {Compacted}
        add (8|M0)               r3.0<1>:f     acc3.0<1;1,0>:f   acc2.0<1;1,0>:f 
        sync.nop                             null                             {Compacted,$2.dst}
        mov (8|M0)               r14.0<1>:uw   r9.0<2;1,0>:uw                   {F@4}
        mov (8|M0)               r22.0<1>:uw   r9.1<2;1,0>:uw                   {F@3}
        mov (8|M0)               acc3.0<1>:f   r20.0<1;1,0>:hf                  {I@4}
        mov (8|M0)               acc2.0<1>:f   r21.0<1;1,0>:hf                  {I@3}
        add3 (8|M0)              r9.0<1>:d     acc0.0<1;0>:d     r58.2<0;0>:d      80:w              
        mov (8|M0)               r18.0<1>:uw   r25.0<2;1,0>:uw                  {$5.dst}
        mov (8|M0)               r19.0<1>:uw   r25.1<2;1,0>:uw                 
        add (8|M0)               r7.0<1>:f     r3.0<1;1,0>:f     r6.0<1;1,0>:f    {Compacted,F@3}
        add (8|M0)               r12.0<1>:f    acc3.0<1;1,0>:f   acc2.0<1;1,0>:f 
        mov (8|M0)               r6.0<1>:f     r14.0<1;1,0>:hf                  {I@5}
        send.ugm (8|M0)          r13      r9      null:0  a0.0        0x22201500           {ExBSO,A@1,$15} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        add (8|M0)               r10.0<1>:f    r10.0<1;1,0>:f    r17.0<1;1,0>:f   {Compacted}
        mov (8|M0)               acc2.0<1>:f   r18.0<1;1,0>:hf                  {I@2}
        mov (8|M0)               acc3.0<1>:f   r19.0<1;1,0>:hf                  {I@1}
        add (8|M0)               r11.0<1>:f    r7.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,F@3}
        add (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   acc3.0<1;1,0>:f 
        send.slm (8|M0)          r15      r56     null:0  0x0            0x02100500           {$3} // wr:1+0, rd:1; load.slm.d32.a32
        mov (8|M0)               acc3.0<1>:f   r22.0<1;1,0>:hf                 
        send.ugm (8|M0)          r21      r85     null:0  a0.0        0x22201500           {ExBSO,A@1,$10} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        add (8|M0)               acc2.0<1>:f   r11.0<1;1,0>:f    acc2.0<1;1,0>:f 
        add3 (8|M0)              r11.0<1>:d    acc0.0<1;0>:d     r58.2<0;0>:d      88:w               {F@1}
        send.ugm (8|M0)          r25      r86     null:0  a0.0        0x22201500           {ExBSO,$11} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        send.ugm (8|M0)          r23      r11     null:0  a0.0        0x22201500           {ExBSO,A@1,$1} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        add (8|M0)               r7.0<1>:f     acc2.0<1;1,0>:f   r12.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r18.0<1>:uw   r15.0<2;1,0>:uw                  {$3.dst}
        add3 (8|M0)              r3.0<1>:d     acc0.0<1;0>:d     r58.2<0;0>:d      96:w              
        add (8|M0)               acc3.0<1>:f   r6.0<1;1,0>:f     acc3.0<1;1,0>:f 
        mov (8|M0)               r10.0<1>:f    r18.0<1;1,0>:hf                  {I@2}
        send.ugm (8|M0)          r17      r3      null:0  a0.0        0x22201500           {ExBSO,A@1,$0} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        mov (8|M0)               r19.0<1>:uw   r15.1<2;1,0>:uw                 
        send.ugm (8|M0)          r27      r87     null:0  a0.0        0x22201500           {ExBSO,$7} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        add (8|M0)               acc3.0<1>:f   r7.0<1;1,0>:f     acc3.0<1;1,0>:f 
        mov (8|M0)               acc2.0<1>:f   r19.0<1;1,0>:hf                  {I@1}
        add3 (8|M0)              r6.0<1>:d     acc0.0<1;0>:d     r58.2<0;0>:d      104:w              
        add (8|M0)               acc2.0<1>:f   r10.0<1;1,0>:f    acc2.0<1;1,0>:f 
        sync.nop                             null                             {Compacted,I@1}
        send.ugm (8|M0)          r15      r6      null:0  a0.0        0x22201500           {ExBSO,$8} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        add3 (8|M0)              r7.0<1>:d     acc0.0<1;0>:d     r58.2<0;0>:d      112:w               {F@3}
        add (8|M0)               r2.0<1>:f     acc3.0<1;1,0>:f   acc2.0<1;1,0>:f 
        send.ugm (8|M0)          r19      r88     null:0  a0.0        0x22201500           {ExBSO,A@3,$14} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,I@1}
        send.ugm (8|M0)          r29      r7      null:0  a0.0        0x22201500           {ExBSO,$12} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        send.ugm (8|M0)          r9       r89     null:0  a0.0        0x22201500           {ExBSO,A@2,$5} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        add3 (8|M0)              r12.0<1>:d    acc0.0<1;0>:d     r58.2<0;0>:d      120:w              
        send.ugm (8|M0)          r33      r90     null:0  a0.0        0x22201500           {ExBSO,$9} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        send.ugm (8|M0)          r31      r12     null:0  a0.0        0x22201500           {ExBSO,A@1,$4} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        add3 (8|M0)              r11.0<1>:d    acc0.0<1;0>:d     r58.2<0;0>:d      128:w               {$1.src}
        send.ugm (8|M0)          r37      r91     null:0  a0.0        0x22201500           {ExBSO,$6} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        send.ugm (8|M0)          r35      r11     null:0  a0.0        0x22201500           {ExBSO,A@1,$2} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        add3 (8|M0)              r3.0<1>:d     acc0.0<1;0>:d     r58.2<0;0>:d      136:w               {$0.src}
        send.ugm (8|M0)          r43      r92     null:0  a0.0        0x22201500           {ExBSO,$13} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        send.ugm (8|M0)          r39      r3      null:0  a0.0        0x22201500           {ExBSO,A@1,$3} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        add3 (8|M0)              r45.0<1>:d    acc0.0<1;0>:d     r58.2<0;0>:d      144:w              
        send.ugm (8|M0)          r50      r93     null:0  a0.0        0x22201500           {ExBSO,$15} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        send.ugm (8|M0)          r48      r45     null:0  a0.0        0x22201500           {ExBSO,A@1,$10} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$8.src}
        mov (8|M0)               r6.0<1>:hf    r13.0<1;1,0>:f                   {$15.dst}
        mov (8|M0)               r41.0<1>:hf   r14.0<1;1,0>:f                  
        mul (8|M0)               r42.0<1>:hf   r4.0<1;1,0>:hf    r6.0<1;1,0>:hf   {F@2}
        sync.nop                             null                             {Compacted,$12.src}
        mul (8|M0)               r7.0<1>:hf    r8.0<1;1,0>:hf    r41.0<1;1,0>:hf  {F@2}
        mov (8|M0)               r47.0<2>:uw   r42.0<1;1,0>:uw                  {F@2}
        mov (8|M0)               r47.1<2>:uw   r7.0<1;1,0>:uw                   {F@1}
        add3 (8|M0)              r14.0<1>:d    acc0.0<1;0>:d     r58.2<0;0>:d      152:w              
        send.slm (8|M0)          null     r56     r47:1   0x0            0x02000504           {A@2,$11} // wr:1+1, rd:0; store.slm.d32.a32
        sync.nop                             null                             {Compacted,$4.src}
        mul (8|M0)               r12.0<1>:f    r21.0<1;1,0>:f    0x3DF15BF0:f               {$10.dst}
        mul (8|M0)               r46.0<1>:f    r22.0<1;1,0>:f    0x3DF15BF0:f              
        sync.nop                             null                             {Compacted,$3.src}
        mov (8|M0)               r3.0<1>:hf    r12.0<1;1,0>:f                   {F@2}
        sync.nop                             null                             {Compacted,$2.src}
        mov (8|M0)               r11.0<1>:hf   r46.0<1;1,0>:f                   {F@2}
        mov (8|M0)               r4.0<1>:hf    r23.0<1;1,0>:f                   {$1.dst}
        mov (8|M0)               r6.0<1>:hf    r24.0<1;1,0>:f                  
        mul (8|M0)               r8.0<1>:hf    r3.0<1;1,0>:hf    r4.0<1;1,0>:hf   {F@2}
        mul (8|M0)               r13.0<1>:hf   r11.0<1;1,0>:hf   r6.0<1;1,0>:hf   {F@2}
        sync.nop                             null                             {Compacted,I@1}
        send.ugm (8|M0)          r41      r14     null:0  a0.0        0x22201500           {ExBSO,$11} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        mov (8|M0)               r22.0<2>:uw   r8.0<1;1,0>:uw                   {F@2}
        mov (8|M0)               r22.1<2>:uw   r13.0<1;1,0>:uw                  {F@1}
        mul (8|M0)               r21.0<1>:f    r25.0<1;1,0>:f    0x3DF15BF0:f               {$11.dst}
        mul (8|M0)               r7.0<1>:f     r26.0<1;1,0>:f    0x3DF15BF0:f              
        send.slm (8|M0)          r6       r56     null:0  0x0            0x02100500           {$1} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          null     r56     r22:1   0x0            0x02000504           {A@1,$0} // wr:1+1, rd:0; store.slm.d32.a32
        mov (8|M0)               r23.0<1>:hf   r17.0<1;1,0>:f                   {$0.dst}
        mov (8|M0)               r3.0<1>:hf    r18.0<1;1,0>:f                  
        mov (8|M0)               r12.0<1>:hf   r21.0<1;1,0>:f                   {F@4}
        sync.nop                             null                             {Compacted,$10.src}
        mov (8|M0)               r45.0<1>:hf   r7.0<1;1,0>:f                    {F@4}
        send.ugm (8|M0)          r24      r94     null:0  a0.0        0x22201500           {ExBSO,$0} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        mul (8|M0)               r4.0<1>:hf    r12.0<1;1,0>:hf   r23.0<1;1,0>:hf  {F@2}
        mul (8|M0)               r11.0<1>:hf   r45.0<1;1,0>:hf   r3.0<1;1,0>:hf   {F@2}
        mov (8|M0)               r26.0<2>:uw   r4.0<1;1,0>:uw                   {F@2}
        mov (8|M0)               r26.1<2>:uw   r11.0<1;1,0>:uw                  {F@1}
        mul (8|M0)               r8.0<1>:f     r27.0<1;1,0>:f    0x3DF15BF0:f               {$7.dst}
        mul (8|M0)               r13.0<1>:f    r28.0<1;1,0>:f    0x3DF15BF0:f              
        send.slm (8|M0)          r21      r56     null:0  0x0            0x02100500           {$7} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          null     r56     r26:1   0x0            0x02000504           {A@1,$8} // wr:1+1, rd:0; store.slm.d32.a32
        mov (8|M0)               r17.0<1>:hf   r15.0<1;1,0>:f                   {$8.dst}
        mov (8|M0)               r18.0<1>:hf   r16.0<1;1,0>:f                  
        mov (8|M0)               r7.0<1>:hf    r8.0<1;1,0>:f                    {F@4}
        sync.nop                             null                             {Compacted,$11.src}
        mov (8|M0)               r14.0<1>:hf   r13.0<1;1,0>:f                   {F@4}
        mul (8|M0)               r3.0<1>:hf    r7.0<1;1,0>:hf    r17.0<1;1,0>:hf  {F@2}
        mul (8|M0)               r12.0<1>:hf   r14.0<1;1,0>:hf   r18.0<1;1,0>:hf  {F@2}
        mov (8|M0)               r27.0<2>:uw   r3.0<1;1,0>:uw                   {F@2}
        mov (8|M0)               r27.1<2>:uw   r12.0<1;1,0>:uw                  {F@1}
        sync.nop                             null                             {Compacted,$0.src}
        mul (8|M0)               r22.0<1>:f    r19.0<1;1,0>:f    0x3DF15BF0:f               {$14.dst}
        mul (8|M0)               r23.0<1>:f    r20.0<1;1,0>:f    0x3DF15BF0:f              
        send.slm (8|M0)          r15      r56     null:0  0x0            0x02100500           {$14} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          null     r56     r27:1   0x0            0x02000504           {A@1,$12} // wr:1+1, rd:0; store.slm.d32.a32
        mov (8|M0)               r11.0<1>:hf   r29.0<1;1,0>:f                   {$12.dst}
        mov (8|M0)               r13.0<1>:hf   r30.0<1;1,0>:f                  
        mov (8|M0)               r4.0<1>:hf    r22.0<1;1,0>:f                   {F@4}
        mov (8|M0)               r8.0<1>:hf    r23.0<1;1,0>:f                   {F@4}
        mul (8|M0)               r7.0<1>:hf    r4.0<1;1,0>:hf    r11.0<1;1,0>:hf  {F@2}
        mul (8|M0)               r14.0<1>:hf   r8.0<1;1,0>:hf    r13.0<1;1,0>:hf  {F@2}
        mov (8|M0)               r3.0<2>:uw    r7.0<1;1,0>:uw                   {F@2}
        mov (8|M0)               r3.1<2>:uw    r14.0<1;1,0>:uw                  {F@1}
        mul (8|M0)               r16.0<1>:f    r9.0<1;1,0>:f     0x3DF15BF0:f               {$5.dst}
        mul (8|M0)               r17.0<1>:f    r10.0<1;1,0>:f    0x3DF15BF0:f              
        send.slm (8|M0)          r22      r56     null:0  0x0            0x02100500           {$5} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          null     r56     r3:1    0x0            0x02000504           {A@1,$9} // wr:1+1, rd:0; store.slm.d32.a32
        mov (8|M0)               r19.0<1>:hf   r31.0<1;1,0>:f                   {$4.dst}
        mov (8|M0)               r20.0<1>:hf   r32.0<1;1,0>:f                  
        mov (8|M0)               r12.0<1>:hf   r16.0<1;1,0>:f                   {F@4}
        mov (8|M0)               r18.0<1>:hf   r17.0<1;1,0>:f                   {F@4}
        mul (8|M0)               r4.0<1>:hf    r12.0<1;1,0>:hf   r19.0<1;1,0>:hf  {F@2}
        mul (8|M0)               r8.0<1>:hf    r18.0<1;1,0>:hf   r20.0<1;1,0>:hf  {F@2}
        mov (8|M0)               r7.0<2>:uw    r4.0<1;1,0>:uw                   {F@2}
        mov (8|M0)               r7.1<2>:uw    r8.0<1;1,0>:uw                   {F@1}
        mul (8|M0)               r11.0<1>:f    r33.0<1;1,0>:f    0x3DF15BF0:f               {$9.dst}
        mul (8|M0)               r9.0<1>:f     r34.0<1;1,0>:f    0x3DF15BF0:f              
        send.slm (8|M0)          r17      r56     null:0  0x0            0x02100500           {$4} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          null     r56     r7:1    0x0            0x02000504           {A@1,$6} // wr:1+1, rd:0; store.slm.d32.a32
        mov (8|M0)               r14.0<1>:hf   r35.0<1;1,0>:f                   {$2.dst}
        mov (8|M0)               r16.0<1>:hf   r36.0<1;1,0>:f                  
        mov (8|M0)               r10.0<1>:hf   r11.0<1;1,0>:f                   {F@4}
        mov (8|M0)               r13.0<1>:hf   r9.0<1;1,0>:f                    {F@4}
        sync.nop                             null                             {Compacted,$9.src}
        mul (8|M0)               r3.0<1>:hf    r10.0<1;1,0>:hf   r14.0<1;1,0>:hf  {F@2}
        mul (8|M0)               r12.0<1>:hf   r13.0<1;1,0>:hf   r16.0<1;1,0>:hf  {F@2}
        mov (8|M0)               r20.0<2>:uw   r3.0<1;1,0>:uw                   {F@2}
        mov (8|M0)               r20.1<2>:uw   r12.0<1;1,0>:uw                  {F@1}
        mul (8|M0)               r19.0<1>:f    r38.0<1;1,0>:f    0x3DF15BF0:f               {$6.dst}
        mul (8|M0)               r18.0<1>:f    r37.0<1;1,0>:f    0x3DF15BF0:f              
        send.slm (8|M0)          r23      r56     null:0  0x0            0x02100500           {$2} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          null     r56     r20:1   0x0            0x02000504           {A@1,$13} // wr:1+1, rd:0; store.slm.d32.a32
        mov (8|M0)               r11.0<1>:hf   r40.0<1;1,0>:f                   {$3.dst}
        mov (8|M0)               r9.0<1>:hf    r39.0<1;1,0>:f                  
        mov (8|M0)               r8.0<1>:hf    r19.0<1;1,0>:f                   {F@4}
        mov (8|M0)               r4.0<1>:hf    r18.0<1;1,0>:f                   {F@4}
        mul (8|M0)               r10.0<1>:hf   r8.0<1;1,0>:hf    r11.0<1;1,0>:hf  {F@2}
        sync.nop                             null                             {Compacted,$6.src}
        mul (8|M0)               r7.0<1>:hf    r4.0<1;1,0>:hf    r9.0<1;1,0>:hf   {F@2}
        mul (8|M0)               r14.0<1>:f    r44.0<1;1,0>:f    0x3DF15BF0:f               {$13.dst}
        mov (8|M0)               r3.0<2>:uw    r7.0<1;1,0>:uw                   {F@2}
        mov (8|M0)               r3.1<2>:uw    r10.0<1;1,0>:uw                 
        mul (8|M0)               r13.0<1>:f    r43.0<1;1,0>:f    0x3DF15BF0:f              
        send.slm (8|M0)          r26      r56     null:0  0x0            0x02100500           {$3} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          null     r56     r3:1    0x0            0x02000504           {A@1,$15} // wr:1+1, rd:0; store.slm.d32.a32
        mov (8|M0)               r19.0<1>:hf   r49.0<1;1,0>:f                   {$10.dst}
        mov (8|M0)               r18.0<1>:hf   r48.0<1;1,0>:f                  
        mov (8|M0)               r16.0<1>:hf   r14.0<1;1,0>:f                   {F@4}
        mov (8|M0)               r12.0<1>:hf   r13.0<1;1,0>:f                   {F@4}
        mul (8|M0)               r8.0<1>:hf    r16.0<1;1,0>:hf   r19.0<1;1,0>:hf  {F@2}
        mul (8|M0)               r4.0<1>:hf    r12.0<1;1,0>:hf   r18.0<1;1,0>:hf  {F@2}
        mul (8|M0)               r9.0<1>:f     r50.0<1;1,0>:f    0x3DF15BF0:f               {$15.dst}
        mov (8|M0)               r7.0<2>:uw    r4.0<1;1,0>:uw                   {F@2}
        mov (8|M0)               r7.1<2>:uw    r8.0<1;1,0>:uw                  
        mul (8|M0)               r11.0<1>:f    r51.0<1;1,0>:f    0x3DF15BF0:f              
        mov (8|M0)               r14.0<1>:hf   r41.0<1;1,0>:f                   {$11.dst}
        mov (8|M0)               r10.0<1>:hf   r9.0<1;1,0>:f                    {F@3}
        send.slm (8|M0)          r27      r56     null:0  0x0            0x02100500           {$10} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          null     r56     r7:1    0x0            0x02000504           {A@1,$11} // wr:1+1, rd:0; store.slm.d32.a32
        mov (8|M0)               r28.0<1>:uw   r6.0<2;1,0>:uw                   {$1.dst}
        mov (8|M0)               r20.0<1>:hf   r42.0<1;1,0>:f                   {$13.src}
        mov (8|M0)               r13.0<1>:hf   r11.0<1;1,0>:f                   {F@4}
        sync.nop                             null                             {Compacted,$15.src}
        mul (8|M0)               r3.0<1>:hf    r10.0<1;1,0>:hf   r14.0<1;1,0>:hf  {F@3}
        mov (8|M0)               r7.0<1>:uw    r6.1<2;1,0>:uw                   {$11.src}
        mul (8|M0)               r16.0<1>:f    r24.0<1;1,0>:f    0x3DF15BF0:f               {$0.dst}
        mul (8|M0)               r18.0<1>:f    r25.0<1;1,0>:f    0x3DF15BF0:f              
        mul (8|M0)               r12.0<1>:hf   r13.0<1;1,0>:hf   r20.0<1;1,0>:hf  {F@4}
        mov (8|M0)               acc3.0<1>:f   r28.0<1;1,0>:hf                  {I@2}
        sync.nop                             null                             {Compacted,$7.dst}
        mov (8|M0)               r14.0<1>:uw   r21.0<2;1,0>:uw                  {F@5}
        mov (8|M0)               r19.0<2>:uw   r3.0<1;1,0>:uw                  
        mov (8|M0)               acc2.0<1>:f   r7.0<1;1,0>:hf                   {I@3}
        mov (8|M0)               r3.0<1>:uw    r21.1<2;1,0>:uw                 
        mov (8|M0)               r4.0<1>:hf    r16.0<1;1,0>:f                   {F@5}
        mov (8|M0)               r8.0<1>:hf    r18.0<1;1,0>:f                   {F@5}
        sync.nop                             null                             {Compacted,$14.dst}
        mov (8|M0)               r20.0<1>:uw   r15.1<2;1,0>:uw                  {F@5}
        mov (8|M0)               r19.1<2>:uw   r12.0<1;1,0>:uw                 
        add (8|M0)               r10.0<1>:f    acc3.0<1;1,0>:f   acc2.0<1;1,0>:f 
        mov (8|M0)               r16.0<1>:f    r3.0<1;1,0>:hf                   {I@3}
        mov (8|M0)               r18.0<1>:uw   r15.0<2;1,0>:uw                  {F@3}
        mov (8|M0)               acc2.0<1>:f   r14.0<1;1,0>:hf                 
        send.slm (8|M0)          r9       r56     null:0  0x0            0x02100500           {$1} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,I@2}
        send.slm (8|M0)          null     r56     r19:1   0x0            0x02000504           {$7} // wr:1+1, rd:0; store.slm.d32.a32
        mov (8|M0)               r25.0<1>:uw   r22.1<2;1,0>:uw                  {$5.dst}
        mov (8|M0)               r7.0<1>:uw    r22.0<2;1,0>:uw                 
        mov (8|M0)               r24.0<1>:f    r20.0<1;1,0>:hf                 
        mov (8|M0)               r6.0<1>:f     r18.0<1;1,0>:hf                  {I@3}
        add (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r16.0<1;1,0>:f   {Compacted,F@4}
        add (8|M0)               acc3.0<1>:f   r2.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r15.0<1>:uw   r17.1<2;1,0>:uw                  {$4.dst}
        mov (8|M0)               r14.0<1>:uw   r17.0<2;1,0>:uw                  {F@5}
        mov (8|M0)               r3.0<1>:f     r25.0<1;1,0>:hf                  {I@4}
        mov (8|M0)               r13.0<1>:f    r7.0<1;1,0>:hf                   {I@3}
        add (8|M0)               r6.0<1>:f     r6.0<1;1,0>:f     r24.0<1;1,0>:f   {Compacted,F@5}
        add (8|M0)               acc2.0<1>:f   acc3.0<1;1,0>:f   acc2.0<1;1,0>:f 
        mov (8|M0)               r20.0<1>:uw   r23.1<2;1,0>:uw                  {$2.dst}
        mov (8|M0)               r18.0<1>:uw   r23.0<2;1,0>:uw                 
        mov (8|M0)               r16.0<1>:f    r15.0<1;1,0>:hf                  {I@4}
        mov (8|M0)               r10.0<1>:f    r14.0<1;1,0>:hf                  {I@3}
        add (8|M0)               r13.0<1>:f    r13.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,F@5}
        add (8|M0)               r2.0<1>:f     acc2.0<1;1,0>:f   r6.0<1;1,0>:f    {Compacted,F@5}
        mov (8|M0)               r22.0<1>:uw   r26.0<2;1,0>:uw                  {$3.dst}
        mov (8|M0)               r17.0<1>:uw   r26.1<2;1,0>:uw                 
        sync.nop                             null                             {Compacted,$7.src}
        mov (8|M0)               r19.0<1>:f    r20.0<1;1,0>:hf                  {I@4}
        mov (8|M0)               r7.0<1>:f     r18.0<1;1,0>:hf                  {I@3}
        add (8|M0)               r10.0<1>:f    r10.0<1;1,0>:f    r16.0<1;1,0>:f   {Compacted,F@5}
        add (8|M0)               r12.0<1>:f    r2.0<1;1,0>:f     r13.0<1;1,0>:f   {Compacted,F@4}
        mov (8|M0)               r3.0<1>:f     r22.0<1;1,0>:hf                  {I@2}
        mov (8|M0)               r14.0<1>:f    r17.0<1;1,0>:hf                  {I@1}
        add (8|M0)               acc3.0<1>:f   r7.0<1;1,0>:f     r19.0<1;1,0>:f   {Compacted,F@5}
        add (8|M0)               acc2.0<1>:f   r12.0<1;1,0>:f    r10.0<1;1,0>:f   {Compacted,F@4}
        add (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     r14.0<1;1,0>:f   {Compacted,F@3}
        add (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   acc3.0<1;1,0>:f 
        mov (8|M0)               r21.0<1>:uw   r27.1<2;1,0>:uw                  {$10.dst}
        add (8|M0)               r10.0<1>:f    acc2.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,F@2}
        add3 (8|M0)              r3.0<1>:d     acc0.0<1;0>:d     r58.2<0;0>:d      160:w               {F@1}
        mov (8|M0)               r20.0<1>:uw   r9.1<2;1,0>:uw                   {$1.dst}
        send.ugm (8|M0)          r23      r3      null:0  a0.0        0x22201500           {ExBSO,A@2,$8} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        send.slm (8|M0)          r11      r56     null:0  0x0            0x02100500           {$14} // wr:1+0, rd:1; load.slm.d32.a32
        mov (8|M0)               r18.0<1>:uw   r9.0<2;1,0>:uw                  
        mov (8|M0)               r16.0<1>:f    r21.0<1;1,0>:hf                 
        mov (8|M0)               r17.0<1>:f    r20.0<1;1,0>:hf                  {I@2}
        send.ugm (8|M0)          r20      r95     null:0  a0.0        0x22201500           {ExBSO,A@1,$12} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        add3 (8|M0)              r9.0<1>:d     acc0.0<1;0>:d     r58.2<0;0>:d      168:w              
        mov (8|M0)               r15.0<1>:uw   r27.0<2;1,0>:uw                 
        send.ugm (8|M0)          r25      r9      null:0  a0.0        0x22201500           {ExBSO,A@2,$5} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        mov (8|M0)               acc2.0<1>:f   r15.0<1;1,0>:hf                  {I@1}
        mov (8|M0)               acc3.0<1>:f   r18.0<1;1,0>:hf                 
        add (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r16.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r19.0<1>:uw   r11.0<2;1,0>:uw                  {$14.dst}
        mov (8|M0)               r22.0<1>:uw   r11.1<2;1,0>:uw                 
        add (8|M0)               r6.0<1>:f     r10.0<1;1,0>:f    acc2.0<1;1,0>:f 
        send.ugm (8|M0)          r10      r96     null:0  a0.0        0x22201500           {ExBSO,A@1,$9} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        add3 (8|M0)              r13.0<1>:d    acc0.0<1;0>:d     r58.2<0;0>:d      176:w              
        add (8|M0)               acc3.0<1>:f   acc3.0<1;1,0>:f   r17.0<1;1,0>:f   {Compacted}
        send.ugm (8|M0)          r16      r13     null:0  a0.0        0x22201500           {ExBSO,A@1,$4} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        mov (8|M0)               r7.0<1>:f     r19.0<1;1,0>:hf                 
        send.ugm (8|M0)          r18      r97     null:0  a0.0        0x22201500           {ExBSO,A@1,$6} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        add (8|M0)               acc3.0<1>:f   r6.0<1;1,0>:f     acc3.0<1;1,0>:f 
        add3 (8|M0)              r6.0<1>:d     acc0.0<1;0>:d     r58.2<0;0>:d      184:w               {F@1}
        mov (8|M0)               acc2.0<1>:f   r22.0<1;1,0>:hf                 
        sync.nop                             null                             {Compacted,I@1}
        send.ugm (8|M0)          r27      r6      null:0  a0.0        0x22201500           {ExBSO,$2} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        add (8|M0)               acc2.0<1>:f   r7.0<1;1,0>:f     acc2.0<1;1,0>:f 
        send.ugm (8|M0)          r31      r99     null:0  a0.0        0x22201500           {ExBSO,$13} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        add (8|M0)               r2.0<1>:f     acc3.0<1;1,0>:f   acc2.0<1;1,0>:f 
        send.ugm (8|M0)          r14      r98     null:0  a0.0        0x22201500           {ExBSO,$3} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        add3 (8|M0)              r7.0<1>:d     acc0.0<1;0>:d     r58.2<0;0>:d      192:w               {F@2}
        add3 (8|M0)              r3.0<1>:d     acc0.0<1;0>:d     r58.2<0;0>:d      200:w               {$8.src}
        send.ugm (8|M0)          r29      r7      null:0  a0.0        0x22201500           {ExBSO,A@2,$15} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        send.ugm (8|M0)          r33      r3      null:0  a0.0        0x22201500           {ExBSO,A@1,$10} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        send.ugm (8|M0)          r35      r100    null:0  a0.0        0x22201500           {ExBSO,$11} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        add3 (8|M0)              r9.0<1>:d     acc0.0<1;0>:d     r58.2<0;0>:d      208:w               {$5.src}
        send.ugm (8|M0)          r12      r101    null:0  a0.0        0x22201500           {ExBSO,$1} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        send.ugm (8|M0)          r37      r9      null:0  a0.0        0x22201500           {ExBSO,A@1,$7} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        add3 (8|M0)              r22.0<1>:d    acc0.0<1;0>:d     r58.2<0;0>:d      216:w              
        send.ugm (8|M0)          r43      r102    null:0  a0.0        0x22201500           {ExBSO,$14} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        send.ugm (8|M0)          r39      r22     null:0  a0.0        0x22201500           {ExBSO,A@1,$8} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        add3 (8|M0)              r45.0<1>:d    acc0.0<1;0>:d     r58.2<0;0>:d      224:w              
        send.ugm (8|M0)          r50      r103    null:0  a0.0        0x22201500           {ExBSO,$12} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        send.ugm (8|M0)          r48      r45     null:0  a0.0        0x22201500           {ExBSO,A@1,$5} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$2.src}
        mov (8|M0)               r6.0<1>:hf    r23.0<1;1,0>:f                   {$8.dst}
        mov (8|M0)               r41.0<1>:hf   r24.0<1;1,0>:f                  
        mul (8|M0)               r42.0<1>:hf   r4.0<1;1,0>:hf    r6.0<1;1,0>:hf   {F@2}
        sync.nop                             null                             {Compacted,$15.src}
        mul (8|M0)               r7.0<1>:hf    r8.0<1;1,0>:hf    r41.0<1;1,0>:hf  {F@2}
        sync.nop                             null                             {Compacted,$11.src}
        mov (8|M0)               r47.0<2>:uw   r42.0<1;1,0>:uw                  {F@2}
        mov (8|M0)               r47.1<2>:uw   r7.0<1;1,0>:uw                   {F@1}
        sync.nop                             null                             {Compacted,$10.src}
        mul (8|M0)               r3.0<1>:f     r20.0<1;1,0>:f    0x3DF15BF0:f               {$12.dst}
        mul (8|M0)               r46.0<1>:f    r21.0<1;1,0>:f    0x3DF15BF0:f              
        send.slm (8|M0)          null     r56     r47:1   0x0            0x02000504           {A@1,$0} // wr:1+1, rd:0; store.slm.d32.a32
        sync.nop                             null                             {Compacted,$7.src}
        mov (8|M0)               r9.0<1>:hf    r3.0<1;1,0>:f                    {F@2}
        mov (8|M0)               r4.0<1>:hf    r25.0<1;1,0>:f                   {$5.dst}
        mov (8|M0)               r6.0<1>:hf    r26.0<1;1,0>:f                  
        sync.nop                             null                             {Compacted,$8.src}
        mov (8|M0)               r22.0<1>:hf   r46.0<1;1,0>:f                   {F@4}
        add3 (8|M0)              r20.0<1>:d    acc0.0<1;0>:d     r58.2<0;0>:d      232:w              
        mul (8|M0)               r8.0<1>:hf    r9.0<1;1,0>:hf    r4.0<1;1,0>:hf   {F@3}
        mul (8|M0)               r23.0<1>:hf   r22.0<1;1,0>:hf   r6.0<1;1,0>:hf   {F@2}
        sync.nop                             null                             {Compacted,I@1}
        send.ugm (8|M0)          r41      r20     null:0  a0.0        0x22201500           {ExBSO,$0} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        mov (8|M0)               r24.0<2>:uw   r8.0<1;1,0>:uw                   {F@2}
        mov (8|M0)               r24.1<2>:uw   r23.0<1;1,0>:uw                  {F@1}
        mul (8|M0)               r21.0<1>:f    r10.0<1;1,0>:f    0x3DF15BF0:f               {$9.dst}
        mul (8|M0)               r7.0<1>:f     r11.0<1;1,0>:f    0x3DF15BF0:f              
        send.slm (8|M0)          r6       r56     null:0  0x0            0x02100500           {$9} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          null     r56     r24:1   0x0            0x02000504           {A@1,$4} // wr:1+1, rd:0; store.slm.d32.a32
        mov (8|M0)               r25.0<1>:hf   r16.0<1;1,0>:f                   {$4.dst}
        mov (8|M0)               r4.0<1>:hf    r17.0<1;1,0>:f                  
        mov (8|M0)               r3.0<1>:hf    r21.0<1;1,0>:f                   {F@4}
        sync.nop                             null                             {Compacted,$5.src}
        mov (8|M0)               r45.0<1>:hf   r7.0<1;1,0>:f                    {F@4}
        send.ugm (8|M0)          r10      r104    null:0  a0.0        0x22201500           {ExBSO,$4} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        mul (8|M0)               r9.0<1>:hf    r3.0<1;1,0>:hf    r25.0<1;1,0>:hf  {F@2}
        mul (8|M0)               r22.0<1>:hf   r45.0<1;1,0>:hf   r4.0<1;1,0>:hf   {F@2}
        mov (8|M0)               r26.0<2>:uw   r9.0<1;1,0>:uw                   {F@2}
        mov (8|M0)               r26.1<2>:uw   r22.0<1;1,0>:uw                  {F@1}
        mul (8|M0)               r8.0<1>:f     r18.0<1;1,0>:f    0x3DF15BF0:f               {$6.dst}
        mul (8|M0)               r23.0<1>:f    r19.0<1;1,0>:f    0x3DF15BF0:f              
        send.slm (8|M0)          r21      r56     null:0  0x0            0x02100500           {$6} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          null     r56     r26:1   0x0            0x02000504           {A@1,$2} // wr:1+1, rd:0; store.slm.d32.a32
        mov (8|M0)               r16.0<1>:hf   r27.0<1;1,0>:f                   {$2.dst}
        mov (8|M0)               r17.0<1>:hf   r28.0<1;1,0>:f                  
        mov (8|M0)               r7.0<1>:hf    r8.0<1;1,0>:f                    {F@4}
        sync.nop                             null                             {Compacted,$0.src}
        mov (8|M0)               r20.0<1>:hf   r23.0<1;1,0>:f                   {F@4}
        mul (8|M0)               r3.0<1>:hf    r7.0<1;1,0>:hf    r16.0<1;1,0>:hf  {F@2}
        mul (8|M0)               r4.0<1>:hf    r20.0<1;1,0>:hf   r17.0<1;1,0>:hf  {F@2}
        mov (8|M0)               r9.0<2>:uw    r3.0<1;1,0>:uw                   {F@2}
        mov (8|M0)               r9.1<2>:uw    r4.0<1;1,0>:uw                   {F@1}
        sync.nop                             null                             {Compacted,$4.src}
        mul (8|M0)               r24.0<1>:f    r14.0<1;1,0>:f    0x3DF15BF0:f               {$3.dst}
        mul (8|M0)               r18.0<1>:f    r15.0<1;1,0>:f    0x3DF15BF0:f              
        send.slm (8|M0)          r25      r56     null:0  0x0            0x02100500           {$13} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          null     r56     r9:1    0x0            0x02000504           {A@1,$3} // wr:1+1, rd:0; store.slm.d32.a32
        mov (8|M0)               r22.0<1>:hf   r29.0<1;1,0>:f                   {$15.dst}
        mov (8|M0)               r23.0<1>:hf   r30.0<1;1,0>:f                  
        mov (8|M0)               r8.0<1>:hf    r24.0<1;1,0>:f                   {F@4}
        mov (8|M0)               r19.0<1>:hf   r18.0<1;1,0>:f                   {F@4}
        mul (8|M0)               r7.0<1>:hf    r8.0<1;1,0>:hf    r22.0<1;1,0>:hf  {F@2}
        mul (8|M0)               r16.0<1>:hf   r19.0<1;1,0>:hf   r23.0<1;1,0>:hf  {F@2}
        mov (8|M0)               r3.0<2>:uw    r7.0<1;1,0>:uw                   {F@2}
        mov (8|M0)               r3.1<2>:uw    r16.0<1;1,0>:uw                  {F@1}
        mul (8|M0)               r17.0<1>:f    r31.0<1;1,0>:f    0x3DF15BF0:f               {$13.dst}
        mul (8|M0)               r14.0<1>:f    r32.0<1;1,0>:f    0x3DF15BF0:f              
        send.slm (8|M0)          r24      r56     null:0  0x0            0x02100500           {$15} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          null     r56     r3:1    0x0            0x02000504           {A@1,$10} // wr:1+1, rd:0; store.slm.d32.a32
        mov (8|M0)               r20.0<1>:hf   r34.0<1;1,0>:f                   {$10.dst}
        mov (8|M0)               r18.0<1>:hf   r33.0<1;1,0>:f                  
        mov (8|M0)               r4.0<1>:hf    r17.0<1;1,0>:f                   {F@4}
        mov (8|M0)               r15.0<1>:hf   r14.0<1;1,0>:f                   {F@4}
        mul (8|M0)               r8.0<1>:hf    r4.0<1;1,0>:hf    r18.0<1;1,0>:hf  {F@2}
        sync.nop                             null                             {Compacted,$3.src}
        mul (8|M0)               r9.0<1>:hf    r15.0<1;1,0>:hf   r20.0<1;1,0>:hf  {F@2}
        mov (8|M0)               r7.0<2>:uw    r8.0<1;1,0>:uw                   {F@2}
        mov (8|M0)               r7.1<2>:uw    r9.0<1;1,0>:uw                   {F@1}
        mul (8|M0)               r22.0<1>:f    r36.0<1;1,0>:f    0x3DF15BF0:f               {$11.dst}
        mul (8|M0)               r19.0<1>:f    r35.0<1;1,0>:f    0x3DF15BF0:f              
        send.slm (8|M0)          r26      r56     null:0  0x0            0x02100500           {$11} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          null     r56     r7:1    0x0            0x02000504           {A@1,$1} // wr:1+1, rd:0; store.slm.d32.a32
        mov (8|M0)               r23.0<1>:hf   r38.0<1;1,0>:f                   {$7.dst}
        mov (8|M0)               r17.0<1>:hf   r37.0<1;1,0>:f                  
        mov (8|M0)               r14.0<1>:hf   r22.0<1;1,0>:f                   {F@4}
        mov (8|M0)               r16.0<1>:hf   r19.0<1;1,0>:f                   {F@4}
        mul (8|M0)               r4.0<1>:hf    r14.0<1;1,0>:hf   r23.0<1;1,0>:hf  {F@2}
        sync.nop                             null                             {Compacted,$10.src}
        mul (8|M0)               r3.0<1>:hf    r16.0<1;1,0>:hf   r17.0<1;1,0>:hf  {F@2}
        mul (8|M0)               r18.0<1>:f    r13.0<1;1,0>:f    0x3DF15BF0:f               {$1.dst}
        mov (8|M0)               r8.0<2>:uw    r3.0<1;1,0>:uw                   {F@2}
        mov (8|M0)               r8.1<2>:uw    r4.0<1;1,0>:uw                  
        mul (8|M0)               r15.0<1>:f    r12.0<1;1,0>:f    0x3DF15BF0:f              
        send.slm (8|M0)          r27      r56     null:0  0x0            0x02100500           {$7} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          null     r56     r8:1    0x0            0x02000504           {A@1,$14} // wr:1+1, rd:0; store.slm.d32.a32
        mov (8|M0)               r20.0<1>:hf   r39.0<1;1,0>:f                   {$8.dst}
        mov (8|M0)               r22.0<1>:hf   r40.0<1;1,0>:f                  
        mov (8|M0)               r19.0<1>:hf   r18.0<1;1,0>:f                   {F@4}
        mov (8|M0)               r9.0<1>:hf    r15.0<1;1,0>:f                   {F@4}
        mul (8|M0)               r14.0<1>:hf   r19.0<1;1,0>:hf   r22.0<1;1,0>:hf  {F@2}
        sync.nop                             null                             {Compacted,$1.src}
        mul (8|M0)               r7.0<1>:hf    r9.0<1;1,0>:hf    r20.0<1;1,0>:hf  {F@2}
        mul (8|M0)               r16.0<1>:f    r43.0<1;1,0>:f    0x3DF15BF0:f               {$14.dst}
        mov (8|M0)               r3.0<2>:uw    r7.0<1;1,0>:uw                   {F@2}
        mov (8|M0)               r3.1<2>:uw    r14.0<1;1,0>:uw                 
        mul (8|M0)               r12.0<1>:f    r44.0<1;1,0>:f    0x3DF15BF0:f              
        send.slm (8|M0)          r18      r56     null:0  0x0            0x02100500           {$8} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          null     r56     r3:1    0x0            0x02000504           {A@1,$12} // wr:1+1, rd:0; store.slm.d32.a32
        mov (8|M0)               r17.0<1>:hf   r49.0<1;1,0>:f                   {$5.dst}
        mov (8|M0)               r15.0<1>:hf   r48.0<1;1,0>:f                  
        mov (8|M0)               r4.0<1>:hf    r16.0<1;1,0>:f                   {F@4}
        mov (8|M0)               r13.0<1>:hf   r12.0<1;1,0>:f                   {F@4}
        sync.nop                             null                             {Compacted,$14.src}
        mul (8|M0)               r8.0<1>:hf    r4.0<1;1,0>:hf    r15.0<1;1,0>:hf  {F@2}
        mul (8|M0)               r9.0<1>:hf    r13.0<1;1,0>:hf   r17.0<1;1,0>:hf  {F@2}
        mul (8|M0)               r19.0<1>:f    r50.0<1;1,0>:f    0x3DF15BF0:f               {$12.dst}
        mov (8|M0)               r7.0<2>:uw    r8.0<1;1,0>:uw                   {F@3}
        mov (8|M0)               r7.1<2>:uw    r9.0<1;1,0>:uw                   {F@2}
        mul (8|M0)               r20.0<1>:f    r51.0<1;1,0>:f    0x3DF15BF0:f              
        mov (8|M0)               r16.0<1>:hf   r41.0<1;1,0>:f                   {$0.dst}
        mov (8|M0)               r14.0<1>:hf   r19.0<1;1,0>:f                   {F@3}
        send.slm (8|M0)          r23      r56     null:0  0x0            0x02100500           {$5} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          null     r56     r7:1    0x0            0x02000504           {A@1,$0} // wr:1+1, rd:0; store.slm.d32.a32
        mov (8|M0)               r28.0<1>:uw   r6.0<2;1,0>:uw                   {$9.dst}
        mov (8|M0)               r22.0<1>:hf   r42.0<1;1,0>:f                  
        mov (8|M0)               r12.0<1>:hf   r20.0<1;1,0>:f                   {F@4}
        sync.nop                             null                             {Compacted,$12.src}
        mul (8|M0)               r3.0<1>:hf    r14.0<1;1,0>:hf   r16.0<1;1,0>:hf  {F@3}
        mov (8|M0)               r7.0<1>:uw    r6.1<2;1,0>:uw                   {$0.src}
        mul (8|M0)               r15.0<1>:f    r11.0<1;1,0>:f    0x3DF15BF0:f               {$4.dst}
        mul (8|M0)               r13.0<1>:f    r10.0<1;1,0>:f    0x3DF15BF0:f              
        mul (8|M0)               r4.0<1>:hf    r12.0<1;1,0>:hf   r22.0<1;1,0>:hf  {F@4}
        mov (8|M0)               r8.0<2>:uw    r3.0<1;1,0>:uw                   {F@4}
        mov (8|M0)               acc3.0<1>:f   r7.0<1;1,0>:hf                   {I@2}
        sync.nop                             null                             {Compacted,$6.dst}
        mov (8|M0)               r10.0<1>:uw   r21.0<2;1,0>:uw                  {F@3}
        mov (8|M0)               acc2.0<1>:f   r28.0<1;1,0>:hf                 
        mov (8|M0)               r3.0<1>:uw    r21.1<2;1,0>:uw                 
        mov (8|M0)               r17.0<1>:hf   r15.0<1;1,0>:f                  
        mov (8|M0)               r9.0<1>:hf    r13.0<1;1,0>:f                  
        mov (8|M0)               r8.1<2>:uw    r4.0<1;1,0>:uw                   {F@5}
        mov (8|M0)               r11.0<1>:f    r10.0<1;1,0>:hf                  {I@3}
        add (8|M0)               r12.0<1>:f    acc2.0<1;1,0>:f   acc3.0<1;1,0>:f 
        sync.nop                             null                             {Compacted,$13.dst}
        mov (8|M0)               r15.0<1>:uw   r25.1<2;1,0>:uw                  {F@4}
        mov (8|M0)               acc3.0<1>:f   r3.0<1;1,0>:hf                   {I@3}
        mov (8|M0)               r4.0<1>:uw    r25.0<2;1,0>:uw                 
        send.slm (8|M0)          r19      r56     null:0  0x0            0x02100500           {$9} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,I@3}
        send.slm (8|M0)          null     r56     r8:1    0x0            0x02000504           {$4} // wr:1+1, rd:0; store.slm.d32.a32
        mov (8|M0)               r22.0<1>:uw   r24.1<2;1,0>:uw                  {$15.dst}
        mov (8|M0)               r7.0<1>:uw    r24.0<2;1,0>:uw                 
        mov (8|M0)               r16.0<1>:f    r15.0<1;1,0>:hf                  {I@4}
        add (8|M0)               r11.0<1>:f    r11.0<1;1,0>:f    acc3.0<1;1,0>:f  {F@4}
        mov (8|M0)               acc2.0<1>:f   r4.0<1;1,0>:hf                   {I@3}
        add (8|M0)               acc3.0<1>:f   r2.0<1;1,0>:f     r12.0<1;1,0>:f   {Compacted,F@5}
        mov (8|M0)               r14.0<1>:uw   r26.0<2;1,0>:uw                  {$11.dst}
        mov (8|M0)               r25.0<1>:uw   r26.1<2;1,0>:uw                 
        mov (8|M0)               r3.0<1>:f     r22.0<1;1,0>:hf                  {I@4}
        mov (8|M0)               r10.0<1>:f    r7.0<1;1,0>:hf                   {I@3}
        add (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r16.0<1;1,0>:f   {Compacted,F@6}
        add (8|M0)               acc3.0<1>:f   acc3.0<1;1,0>:f   r11.0<1;1,0>:f   {Compacted,F@6}
        mov (8|M0)               r15.0<1>:uw   r27.1<2;1,0>:uw                  {$7.dst}
        mov (8|M0)               r4.0<1>:uw    r27.0<2;1,0>:uw                  {F@6}
        mov (8|M0)               r12.0<1>:f    r14.0<1;1,0>:hf                  {I@4}
        mov (8|M0)               r13.0<1>:f    r25.0<1;1,0>:hf                  {I@3}
        add (8|M0)               r10.0<1>:f    r10.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,F@5}
        add (8|M0)               r2.0<1>:f     acc3.0<1;1,0>:f   acc2.0<1;1,0>:f 
        mov (8|M0)               r22.0<1>:uw   r18.1<2;1,0>:uw                  {$8.dst}
        mov (8|M0)               r16.0<1>:uw   r18.0<2;1,0>:uw                  {F@6}
        mov (8|M0)               r11.0<1>:f    r15.0<1;1,0>:hf                  {I@4}
        mov (8|M0)               r7.0<1>:f     r4.0<1;1,0>:hf                   {I@3}
        add (8|M0)               r12.0<1>:f    r12.0<1;1,0>:f    r13.0<1;1,0>:f   {Compacted,F@5}
        sync.nop                             null                             {Compacted,$4.src}
        add (8|M0)               r8.0<1>:f     r2.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,F@4}
        mov (8|M0)               r14.0<1>:f    r22.0<1;1,0>:hf                  {I@2}
        mov (8|M0)               r3.0<1>:f     r16.0<1;1,0>:hf                  {I@1}
        add (8|M0)               acc3.0<1>:f   r7.0<1;1,0>:f     r11.0<1;1,0>:f   {Compacted,F@5}
        add (8|M0)               acc2.0<1>:f   r8.0<1;1,0>:f     r12.0<1;1,0>:f   {Compacted,F@4}
        add (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     r14.0<1;1,0>:f   {Compacted,F@3}
        add (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   acc3.0<1;1,0>:f 
        send.slm (8|M0)          r20      r56     null:0  0x0            0x02100500           {$6} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r8.0<1>:f     acc2.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,F@2}
        add3 (8|M0)              r3.0<1>:d     acc0.0<1;0>:d     r58.2<0;0>:d      240:w               {F@1}
        mov (8|M0)               r24.0<1>:uw   r23.1<2;1,0>:uw                  {$5.dst}
        mov (8|M0)               r21.0<1>:uw   r23.0<2;1,0>:uw                 
        send.ugm (8|M0)          r22      r3      null:0  a0.0        0x22201500           {ExBSO,A@1,$2} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        mov (8|M0)               acc3.0<1>:f   r24.0<1;1,0>:hf                 
        mov (8|M0)               acc2.0<1>:f   r21.0<1;1,0>:hf                 
        send.ugm (8|M0)          r24      r105    null:0  a0.0        0x22201500           {ExBSO,A@2,$13} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        add (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   acc3.0<1;1,0>:f 
        add3 (8|M0)              r13.0<1>:d    acc0.0<1;0>:d     r58.2<0;0>:d      248:w              
        mov (8|M0)               r15.0<1>:uw   r19.1<2;1,0>:uw                  {$9.dst}
        mov (8|M0)               r4.0<1>:uw    r19.0<2;1,0>:uw                 
        mov (8|M0)               r16.0<1>:uw   r20.0<2;1,0>:uw                  {$6.dst}
        mov (8|M0)               r18.0<1>:uw   r20.1<2;1,0>:uw                 
        send.ugm (8|M0)          r19      r13     null:0  a0.0        0x22201500           {ExBSO,A@1,$3} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        send.ugm (8|M0)          r26      r106    null:0  a0.0        0x22201500           {ExBSO,$15} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        add (8|M0)               r6.0<1>:f     r8.0<1;1,0>:f     acc2.0<1;1,0>:f 
        add3 (8|M0)              r8.0<1>:d     acc0.0<1;0>:d     r58.2<0;0>:d      256:w               {F@1}
        mov (8|M0)               acc3.0<1>:f   r15.0<1;1,0>:hf                 
        mov (8|M0)               r7.0<1>:f     r16.0<1;1,0>:hf                 
        send.ugm (8|M0)          r15      r8      null:0  a0.0        0x22201500           {ExBSO,A@1,$10} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        mov (8|M0)               acc2.0<1>:f   r4.0<1;1,0>:hf                  
        send.ugm (8|M0)          r28      r107    null:0  a0.0        0x22201500           {ExBSO,$11} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        add (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   acc3.0<1;1,0>:f 
        mov (8|M0)               acc3.0<1>:f   r18.0<1;1,0>:hf                 
        add (8|M0)               acc2.0<1>:f   r6.0<1;1,0>:f     acc2.0<1;1,0>:f 
        add3 (8|M0)              r6.0<1>:d     acc0.0<1;0>:d     r58.2<0;0>:d      264:w               {F@1}
        add (8|M0)               acc3.0<1>:f   r7.0<1;1,0>:f     acc3.0<1;1,0>:f 
        sync.nop                             null                             {Compacted,I@1}
        send.ugm (8|M0)          r10      r6      null:0  a0.0        0x22201500           {ExBSO,$1} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        send.ugm (8|M0)          r30      r108    null:0  a0.0        0x22201500           {ExBSO,$14} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        add (8|M0)               r2.0<1>:f     acc2.0<1;1,0>:f   acc3.0<1;1,0>:f 
        add3 (8|M0)              r7.0<1>:d     acc0.0<1;0>:d     r58.2<0;0>:d      272:w               {F@2}
        send.ugm (8|M0)          r34      r109    null:0  a0.0        0x22201500           {ExBSO,$12} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        send.ugm (8|M0)          r32      r7      null:0  a0.0        0x22201500           {ExBSO,A@1,$5} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        add3 (8|M0)              r3.0<1>:d     acc0.0<1;0>:d     r58.2<0;0>:d      280:w               {$2.src}
        send.ugm (8|M0)          r36      r3      null:0  a0.0        0x22201500           {ExBSO,A@1,$0} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        mov (8|M0)               r4.0<1>:hf    r22.0<1;1,0>:f                   {$2.dst}
        mov (8|M0)               r12.0<1>:hf   r23.0<1;1,0>:f                  
        sync.nop                             null                             {Compacted,$3.src}
        mul (8|M0)               r13.0<1>:hf   r9.0<1;1,0>:hf    r4.0<1;1,0>:hf   {F@2}
        sync.nop                             null                             {Compacted,$10.src}
        mul (8|M0)               r8.0<1>:hf    r17.0<1;1,0>:hf   r12.0<1;1,0>:hf  {F@2}
        sync.nop                             null                             {Compacted,$1.src}
        mov (8|M0)               r6.0<2>:uw    r13.0<1;1,0>:uw                  {F@2}
        mov (8|M0)               r6.1<2>:uw    r8.0<1;1,0>:uw                   {F@1}
        mul (8|M0)               r14.0<1>:f    r24.0<1;1,0>:f    0x3DF15BF0:f               {$13.dst}
        mul (8|M0)               r18.0<1>:f    r25.0<1;1,0>:f    0x3DF15BF0:f              
        send.slm (8|M0)          null     r56     r6:1    0x0            0x02000504           {A@1,$9} // wr:1+1, rd:0; store.slm.d32.a32
        sync.nop                             null                             {Compacted,$5.src}
        mov (8|M0)               r7.0<1>:hf    r14.0<1;1,0>:f                   {F@2}
        sync.nop                             null                             {Compacted,$7.src}
        mov (8|M0)               r5.0<1>:hf    r18.0<1;1,0>:f                   {F@2}
        mov (8|M0)               r21.0<1>:hf   r19.0<1;1,0>:f                   {$3.dst}
        mov (8|M0)               r3.0<1>:hf    r20.0<1;1,0>:f                   {$0.src}
        mul (8|M0)               r22.0<1>:hf   r7.0<1;1,0>:hf    r21.0<1;1,0>:hf  {F@2}
        mul (8|M0)               r4.0<1>:hf    r5.0<1;1,0>:hf    r3.0<1;1,0>:hf   {F@2}
        mov (8|M0)               r17.0<2>:uw   r22.0<1;1,0>:uw                  {F@2}
        mov (8|M0)               r17.1<2>:uw   r4.0<1;1,0>:uw                   {F@1}
        mul (8|M0)               r9.0<1>:f     r26.0<1;1,0>:f    0x3DF15BF0:f               {$15.dst}
        mul (8|M0)               r12.0<1>:f    r27.0<1;1,0>:f    0x3DF15BF0:f              
        send.slm (8|M0)          r18      r56     null:0  0x0            0x02100500           {$4} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          null     r56     r17:1   0x0            0x02000504           {A@1,$6} // wr:1+1, rd:0; store.slm.d32.a32
        sync.nop                             null                             {Compacted,$9.src}
        mov (8|M0)               r6.0<1>:hf    r15.0<1;1,0>:f                   {$10.dst}
        mov (8|M0)               r14.0<1>:hf   r16.0<1;1,0>:f                  
        mov (8|M0)               r8.0<1>:hf    r9.0<1;1,0>:f                    {F@4}
        mov (8|M0)               r13.0<1>:hf   r12.0<1;1,0>:f                   {F@4}
        mul (8|M0)               r7.0<1>:hf    r8.0<1;1,0>:hf    r6.0<1;1,0>:hf   {F@2}
        mul (8|M0)               r3.0<1>:hf    r13.0<1;1,0>:hf   r14.0<1;1,0>:hf  {F@2}
        mov (8|M0)               r20.0<2>:uw   r7.0<1;1,0>:uw                   {F@2}
        mov (8|M0)               r20.1<2>:uw   r3.0<1;1,0>:uw                   {F@1}
        mul (8|M0)               r5.0<1>:f     r28.0<1;1,0>:f    0x3DF15BF0:f               {$11.dst}
        mul (8|M0)               r19.0<1>:f    r29.0<1;1,0>:f    0x3DF15BF0:f              
        send.slm (8|M0)          r16      r56     null:0  0x0            0x02100500           {$2} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          null     r56     r20:1   0x0            0x02000504           {A@1,$13} // wr:1+1, rd:0; store.slm.d32.a32
        mov (8|M0)               r15.0<1>:hf   r11.0<1;1,0>:f                   {$1.dst}
        mov (8|M0)               r12.0<1>:hf   r10.0<1;1,0>:f                  
        mov (8|M0)               r4.0<1>:hf    r5.0<1;1,0>:f                    {F@4}
        mov (8|M0)               r9.0<1>:hf    r19.0<1;1,0>:f                   {F@4}
        mul (8|M0)               r6.0<1>:hf    r4.0<1;1,0>:hf    r12.0<1;1,0>:hf  {F@2}
        mul (8|M0)               r8.0<1>:hf    r9.0<1;1,0>:hf    r15.0<1;1,0>:hf  {F@2}
        mov (8|M0)               r7.0<2>:uw    r6.0<1;1,0>:uw                   {F@2}
        mov (8|M0)               r7.1<2>:uw    r8.0<1;1,0>:uw                   {F@1}
        mul (8|M0)               r13.0<1>:f    r30.0<1;1,0>:f    0x3DF15BF0:f               {$14.dst}
        mul (8|M0)               r14.0<1>:f    r31.0<1;1,0>:f    0x3DF15BF0:f              
        send.slm (8|M0)          r11      r56     null:0  0x0            0x02100500           {$3} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          null     r56     r7:1    0x0            0x02000504           {A@1,$15} // wr:1+1, rd:0; store.slm.d32.a32
        sync.nop                             null                             {Compacted,$6.src}
        mov (8|M0)               r17.0<1>:hf   r32.0<1;1,0>:f                   {$5.dst}
        mov (8|M0)               r10.0<1>:hf   r33.0<1;1,0>:f                  
        mov (8|M0)               r3.0<1>:hf    r13.0<1;1,0>:f                   {F@4}
        mov (8|M0)               r5.0<1>:hf    r14.0<1;1,0>:f                   {F@4}
        mul (8|M0)               r4.0<1>:hf    r3.0<1;1,0>:hf    r17.0<1;1,0>:hf  {F@2}
        mul (8|M0)               r9.0<1>:hf    r5.0<1;1,0>:hf    r10.0<1;1,0>:hf  {F@2}
        mov (8|M0)               r6.0<2>:uw    r4.0<1;1,0>:uw                   {F@2}
        mov (8|M0)               r6.1<2>:uw    r9.0<1;1,0>:uw                   {F@1}
        mul (8|M0)               r12.0<1>:f    r34.0<1;1,0>:f    0x3DF15BF0:f               {$12.dst}
        mul (8|M0)               r15.0<1>:f    r35.0<1;1,0>:f    0x3DF15BF0:f              
        send.slm (8|M0)          r20      r56     null:0  0x0            0x02100500           {$10} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          null     r56     r6:1    0x0            0x02000504           {A@1,$7} // wr:1+1, rd:0; store.slm.d32.a32
        mov (8|M0)               r19.0<1>:hf   r37.0<1;1,0>:f                   {$0.dst}
        mov (8|M0)               r14.0<1>:hf   r36.0<1;1,0>:f                  
        mov (8|M0)               r8.0<1>:hf    r12.0<1;1,0>:f                   {F@4}
        mov (8|M0)               r13.0<1>:hf   r15.0<1;1,0>:f                   {F@4}
        mul (8|M0)               r3.0<1>:hf    r8.0<1;1,0>:hf    r14.0<1;1,0>:hf  {F@2}
        mul (8|M0)               r5.0<1>:hf    r13.0<1;1,0>:hf   r19.0<1;1,0>:hf  {F@2}
        sync.nop                             null                             {Compacted,$15.src}
        mov (8|M0)               r7.0<2>:uw    r3.0<1;1,0>:uw                   {F@2}
        mov (8|M0)               r7.1<2>:uw    r5.0<1;1,0>:uw                   {F@1}
        send.slm (8|M0)          r10      r56     null:0  0x0            0x02100500           {$11} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          null     r56     r7:1    0x0            0x02000504           {A@1,$8} // wr:1+1, rd:0; store.slm.d32.a32
        mov (8|M0)               r4.0<1>:uw    r18.0<2;1,0>:uw                  {$4.dst}
        mov (8|M0)               r9.0<1>:uw    r18.1<2;1,0>:uw                 
        mov (8|M0)               r21.0<1>:uw   r16.1<2;1,0>:uw                  {$2.dst}
        mov (8|M0)               r17.0<1>:uw   r16.0<2;1,0>:uw                 
        mov (8|M0)               acc0.0<1>:f   r4.0<1;1,0>:hf                   {I@4}
        mov (8|M0)               acc1.0<1>:f   r9.0<1;1,0>:hf                   {I@3}
        send.slm (8|M0)          r13      r56     null:0  0x0            0x02100500           {$1} // wr:1+0, rd:1; load.slm.d32.a32
        mov (8|M0)               r8.0<1>:uw    r11.1<2;1,0>:uw                  {$3.dst}
        mov (8|M0)               r5.0<1>:uw    r11.0<2;1,0>:uw                 
        mov (8|M0)               acc3.0<1>:f   r21.0<1;1,0>:hf                  {I@4}
        mov (8|M0)               acc2.0<1>:f   r17.0<1;1,0>:hf                  {I@3}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mov (8|M0)               r16.0<1>:uw   r20.1<2;1,0>:uw                  {$10.dst}
        mov (8|M0)               r4.0<1>:uw    r20.0<2;1,0>:uw                  {F@5}
        mov (8|M0)               r9.0<1>:f     r8.0<1;1,0>:hf                   {I@4}
        mov (8|M0)               acc1.0<1>:f   r5.0<1;1,0>:hf                   {I@3}
        add (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   acc3.0<1;1,0>:f 
        add (8|M0)               acc0.0<1>:f   r2.0<1;1,0>:f     acc0.0<1;1,0>:f 
        mov (8|M0)               r19.0<1>:uw   r10.1<2;1,0>:uw                  {$11.dst}
        mov (8|M0)               r11.0<1>:uw   r10.0<2;1,0>:uw                 
        mov (8|M0)               r18.0<1>:f    r16.0<1;1,0>:hf                  {I@4}
        mov (8|M0)               r17.0<1>:f    r4.0<1;1,0>:hf                   {I@3}
        add (8|M0)               r14.0<1>:f    acc1.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted,F@6}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc2.0<1;1,0>:f 
        mov (8|M0)               r8.0<1>:uw    r13.0<2;1,0>:uw                  {$1.dst}
        mov (8|M0)               r12.0<1>:uw   r13.1<2;1,0>:uw                 
        mov (8|M0)               r5.0<1>:f     r19.0<1;1,0>:hf                  {I@4}
        mov (8|M0)               r3.0<1>:f     r11.0<1;1,0>:hf                  {I@3}
        add (8|M0)               r17.0<1>:f    r17.0<1;1,0>:f    r18.0<1;1,0>:f   {Compacted,F@5}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted,F@5}
        mov (8|M0)               acc2.0<1>:f   r8.0<1;1,0>:hf                   {I@2}
        mov (8|M0)               acc3.0<1>:f   r12.0<1;1,0>:hf                  {I@1}
        add (8|M0)               acc1.0<1>:f   r3.0<1;1,0>:f     r5.0<1;1,0>:f    {Compacted,F@5}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r17.0<1;1,0>:f   {Compacted,F@5}
        add (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   acc3.0<1;1,0>:f 
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        add (8|M0)               r112.0<1>:f   acc0.0<1;1,0>:f   acc2.0<1;1,0>:f 
        add (8|M0)               r111.0<1>:f   r112.0<1;1,0>:f   2.0793:f               {F@1}
L13984:
        join (8|M0)                          L14152                                
L14000:
        or (8|M0)                acc0.0<1>:d   r59.0<1;1,0>:d    r110.0<1;1,0>:d 
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r110.0<1;1,0>:ud  0x18:uw             
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$14.src}
        sync.allrd                           ($12,$14)                
        add (8|M0)               r3.0<1>:d     r2.0<1;1,0>:d     2048:w               {I@1}
        send.slm (8|M0)          null     r2      r112:1  0x0            0x02000504           {$14} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r3      r111:1  0x0            0x02000504           {A@1,$12} // wr:1+1, rd:0; store.slm.d32.a32
(~f1.1) goto (8|M0)                          L14152                  L14152                
L14128:
        add (8|M0)               r110.0<1>:d   r110.0<1;1,0>:d   8:w               {Compacted}
(W)     jmpi                                 L1496                                
L14152:
        join (8|M0)                          L18216                                
L14168:
        sync.nop                             null                             {Compacted,$14.src}
(W)     send.slm (1|M0)          r2       r53     null:0  0x0            0x0210001F           {$8} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$12.src}
(W)     mov (2|M0)               r3.10<1>:ub   r53.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$8.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$7} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        send.slm (8|M0)          r5       r62     null:0  0x0            0x02100500           {$1} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r6       r63     null:0  0x0            0x02100500           {$5} // wr:1+0, rd:1; load.slm.d32.a32
        sync.allwr                           ($1,$5)                
        sel (8|M0)    (ge)f0.0   r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {Compacted,$8.src}
        send.slm (8|M0)          null     r62     r7:1    0x0            0x02000504           {A@1,$9} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          r8       r65     null:0  0x0            0x02100500           {$4} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r9       r66     null:0  0x0            0x02100500           {$6} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$6.dst}
        sync.nop                             null                             {Compacted,$11.src}
        sel (8|M0)    (ge)f0.0   r10.0<1>:f    r8.0<1;1,0>:f     r9.0<1;1,0>:f    {Compacted,$4.dst}
        send.slm (8|M0)          null     r65     r10:1   0x0            0x02000504           {A@1,$11} // wr:1+1, rd:0; store.slm.d32.a32
        sync.nop                             null                             {Compacted,I@1}
(W)     send.slm (1|M0)          r2       r53     null:0  0x0            0x0210001F           {$14} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r11.2<1>:f    0.0:f                               {Compacted,$10.src}
(W)     mov (2|M0)               r11.10<1>:ub  r53.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$14.dst}
(W)     send.gtwy (1|M0)         null     r11     null:0  0x0            0x02000004           {A@2,$10} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        sync.nop                             null                             {Compacted,$7.src}
        send.slm (8|M0)          r3       r62     null:0  0x0            0x02100500           {$12} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r5       r67     null:0  0x0            0x02100500           {$2} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$2.dst}
        sel (8|M0)    (ge)f0.0   r6.0<1>:f     r3.0<1;1,0>:f     r5.0<1;1,0>:f    {Compacted,$12.dst}
        send.slm (8|M0)          null     r62     r6:1    0x0            0x02000504           {A@1,$13} // wr:1+1, rd:0; store.slm.d32.a32
        sync.nop                             null                             {Compacted,$9.src}
(W)     send.slm (1|M0)          r7       r53     null:0  0x0            0x0210001F           {$15} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r8.2<1>:f     0.0:f                               {Compacted}
(W)     mov (2|M0)               r8.10<1>:ub   r53.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r7.0<1;1,0>:ud                   {$15.dst}
(W)     send.gtwy (1|M0)         null     r8      null:0  0x0            0x02000004           {A@2,$0} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     mov (1|M0)               f1.1<1>:uw    r58.12<0;1,0>:uw                
(~f1.1) goto (8|M0)                          L14784                  L14784                
L14704:
        send.slm (8|M0)          r2       r62     null:0  0x0            0x02100500           {$3} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r3       r68     null:0  0x0            0x02100500           {$8} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$8.dst}
        sync.allrd                           ($7,$12)                
        sel (8|M0)    (ge)f0.0   r5.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,$3.dst}
        send.slm (8|M0)          null     r62     r5:1    0x0            0x02000504           {A@1,$7} // wr:1+1, rd:0; store.slm.d32.a32
L14784:
        join (8|M0)                          L18216                                
L14800:
(W)     send.slm (1|M0)          r2       r53     null:0  0x0            0x0210001F           {$1} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted}
(W)     mov (2|M0)               r3.10<1>:ub   r53.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$1.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$5} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(~f0.1) goto (8|M0)                          L14952                  L14952                
L14904:
        send.slm (8|M0)          r5       r62     null:0  0x0            0x02302500           {$9} // wr:1+0, rd:3; load.slm.d32x3.a32
        sync.nop                             null                             {Compacted,$9.dst}
        sel (8|M0)    (ge)f0.0   r2.0<1>:f     r5.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,I@2}
        send.slm (8|M0)          null     r62     r2:1    0x0            0x02000504           {A@1,$4} // wr:1+1, rd:0; store.slm.d32.a32
L14952:
        join (8|M0)                          L18216                                
L14968:
        sync.nop                             null                             {Compacted,$4.src}
(W)     send.slm (1|M0)          r2       r53     null:0  0x0            0x0210001F           {$6} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$5.src}
(W)     mov (2|M0)               r3.10<1>:ub   r53.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$6.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$11} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(~f0.0) goto (8|M0)                          L15144                  L15144                
L15080:
        sync.nop                             null                             {Compacted,$11.src}
        send.slm (8|M0)          r2       r62     null:0  0x0            0x02201500           {A@2,$14} // wr:1+0, rd:2; load.slm.d32x2.a32
        sync.nop                             null                             {Compacted,$14.dst}
        sync.nop                             null                             {Compacted,$12.src}
        sel (8|M0)    (ge)f0.0   r5.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,$7.src}
        send.slm (8|M0)          null     r62     r5:1    0x0            0x02000504           {A@1,$10} // wr:1+1, rd:0; store.slm.d32.a32
L15144:
        join (8|M0)                          L18216                                
L15160:
(W)     send.slm (1|M0)          r2       r53     null:0  0x0            0x0210001F           {$12} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$11.src}
(W)     mov (2|M0)               r3.10<1>:ub   r53.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$12.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$2} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        send.slm (8|M0)          r113     r60     null:0  0x0            0x02100500           {$13} // wr:1+0, rd:1; load.slm.d32.a32
        sync.allrd                           ($7,$10,$12)                
(W)     send.slm (1|M0)          r5       r53     null:0  0x0            0x0210001F           {$13} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r6.2<1>:f     0.0:f                               {Compacted,$13.src}
(W)     mov (2|M0)               r6.10<1>:ub   r53.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r5.0<1;1,0>:ud                   {$13.dst}
(W)     send.gtwy (1|M0)         null     r6      null:0  0x0            0x02000004           {A@2,$15} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r73.0<1;1,0>:ud   r4.4<0;1,0>:ud  
(W)     mov (1|M0)               f1.1<1>:uw    r58.11<0;1,0>:uw                
(W)     mov (1|M0)               r2.0<1>:hf    0x1:hf                             
(f1.0)  sel (8|M0)               r4.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw              {F@1}
(f1.1)  sel (8|M0)               r7.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        and (8|M0)    (ne)f1.0   null<1>:uw    r4.0<1;1,0>:uw    r7.0<1;1,0>:uw   {I@1}
(f1.0)  goto (8|M0)                          L15504                  L15504                
L15480:
        mov (8|M0)               r114.0<1>:f   0.0:f                               {Compacted,$0.src}
        goto (8|M0)                          L15504                  L15584                
L15504:
        join (8|M0)                          L15584                                
L15520:
        send.slm (8|M0)          r2       r61     null:0  0x0            0x02100500           {$8} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               acc0.0<1>:f   r2.0<1;1,0>:f     -r113.0<1;1,0>:f {Compacted,$8.dst}
        mul (8|M0)               r2.0<1>:f     acc0.0<1;1,0>:f   1.442695e+00:f              
        sync.nop                             null                             {Compacted,$0.src}
        math.exp (8|M0)          r114.0<1>:f   r2.0<1;1,0>:f                    {@1,$7}
L15584:
        join (8|M0)                          L18216                                
L15600:
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r73.0<1;1,0>:ud   r4.4<0;1,0>:ud  
(W)     mov (1|M0)               f1.0<1>:uw    r58.10<0;1,0>:uw                
(W)     mov (1|M0)               r2.0<1>:hf    0x1:hf                              {$7.src}
        sync.nop                             null                             {Compacted,$7.dst}
        send.slm (8|M0)          null     r61     r114:1  0x0            0x02000504           {$3} // wr:1+1, rd:0; store.slm.d32.a32
        sync.nop                             null                             {Compacted,$2.src}
(f1.1)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw              {F@1}
(f1.0)  sel (8|M0)               r4.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        send.slm (8|M0)          null     r62     r114:1  0x0            0x02000504           {$0} // wr:1+1, rd:0; store.slm.d32.a32
        and (8|M0)    (ne)f1.1   null<1>:uw    r3.0<1;1,0>:uw    r4.0<1;1,0>:uw   {I@1}
(f1.1)  goto (8|M0)                          L15784                  L15784                
L15760:
        mov (8|M0)               r115.0<1>:f   0.0:f                               {Compacted,$13.src}
        goto (8|M0)                          L15784                  L15864                
L15784:
        join (8|M0)                          L15864                                
L15800:
        send.slm (8|M0)          r2       r64     null:0  0x0            0x02100500           {$1} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               acc0.0<1>:f   r2.0<1;1,0>:f     -r113.0<1;1,0>:f {Compacted,$1.dst}
        mul (8|M0)               r2.0<1>:f     acc0.0<1;1,0>:f   1.442695e+00:f              
        sync.nop                             null                             {Compacted,$13.src}
        math.exp (8|M0)          r115.0<1>:f   r2.0<1;1,0>:f                    {@1,$5}
L15864:
        join (8|M0)                          L18216                                
L15880:
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r73.0<1;1,0>:ud   r4.4<0;1,0>:ud  
(W)     mov (1|M0)               f1.1<1>:uw    r58.9<0;1,0>:uw                 
(W)     mov (1|M0)               r2.0<1>:hf    0x1:hf                              {$5.src}
        sync.nop                             null                             {Compacted,$5.dst}
        send.slm (8|M0)          null     r64     r115:1  0x0            0x02000504           {$15} // wr:1+1, rd:0; store.slm.d32.a32
(f1.0)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw              {F@1}
(f1.1)  sel (8|M0)               r4.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        send.slm (8|M0)          null     r65     r115:1  0x0            0x02000504           {$13} // wr:1+1, rd:0; store.slm.d32.a32
        and (8|M0)    (ne)f1.0   null<1>:uw    r3.0<1;1,0>:uw    r4.0<1;1,0>:uw   {I@1}
(f1.0)  goto (8|M0)                          L16056                  L16056                
L16032:
        mov (8|M0)               r116.0<1>:f   0.0:f                               {Compacted,$6.src}
        goto (8|M0)                          L16056                  L16136                
L16056:
        join (8|M0)                          L16136                                
L16072:
        send.slm (8|M0)          r2       r69     null:0  0x0            0x02100500           {$11} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               acc0.0<1>:f   r2.0<1;1,0>:f     -r113.0<1;1,0>:f {Compacted,$11.dst}
        mul (8|M0)               r2.0<1>:f     acc0.0<1;1,0>:f   1.442695e+00:f              
        sync.nop                             null                             {Compacted,$6.src}
        math.exp (8|M0)          r116.0<1>:f   r2.0<1;1,0>:f                    {@1,$14}
L16136:
        join (8|M0)                          L18216                                
L16152:
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r73.0<1;1,0>:ud   r4.4<0;1,0>:ud  
(W)     mov (1|M0)               f1.0<1>:uw    r58.8<0;1,0>:uw                 
(W)     mov (1|M0)               r2.0<1>:hf    0x1:hf                              {$14.src}
        sync.nop                             null                             {Compacted,$14.dst}
        send.slm (8|M0)          null     r69     r116:1  0x0            0x02000504           {$2} // wr:1+1, rd:0; store.slm.d32.a32
(f1.1)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw              {F@1}
(f1.0)  sel (8|M0)               r4.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        send.slm (8|M0)          null     r70     r116:1  0x0            0x02000504           {$6} // wr:1+1, rd:0; store.slm.d32.a32
        and (8|M0)    (ne)f1.1   null<1>:uw    r3.0<1;1,0>:uw    r4.0<1;1,0>:uw   {I@1}
(f1.1)  goto (8|M0)                          L16328                  L16328                
L16304:
        mov (8|M0)               r117.0<1>:f   0.0:f                               {Compacted,$9.src}
        goto (8|M0)                          L16328                  L16408                
L16328:
        join (8|M0)                          L16408                                
L16344:
        send.slm (8|M0)          r2       r71     null:0  0x0            0x02100500           {$10} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               acc0.0<1>:f   r2.0<1;1,0>:f     -r113.0<1;1,0>:f {Compacted,$10.dst}
        mul (8|M0)               r2.0<1>:f     acc0.0<1;1,0>:f   1.442695e+00:f              
        sync.nop                             null                             {Compacted,$9.src}
        math.exp (8|M0)          r117.0<1>:f   r2.0<1;1,0>:f                    {@1,$12}
L16408:
        join (8|M0)                          L18216                                
L16424:
        sync.nop                             null                             {Compacted,$12.dst}
        send.slm (8|M0)          null     r71     r117:1  0x0            0x02000504           {$4} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r72     r117:1  0x0            0x02000504           {$9} // wr:1+1, rd:0; store.slm.d32.a32
(W)     send.slm (1|M0)          r2       r53     null:0  0x0            0x0210001F           {$3} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,I@5}
(W)     mov (2|M0)               r3.10<1>:ub   r53.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$3.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$0} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        send.slm (8|M0)          r5       r63     null:0  0x0            0x02100500           {$15} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$15.src}
        send.slm (8|M0)          r6       r62     null:0  0x0            0x02100500           {$13} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$13.dst}
        add (8|M0)               r6.0<1>:f     r6.0<1;1,0>:f     r5.0<1;1,0>:f    {Compacted,$15.dst}
        send.slm (8|M0)          null     r62     r6:1    0x0            0x02000504           {A@1,$11} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          r7       r66     null:0  0x0            0x02100500           {$14} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$0.src}
        send.slm (8|M0)          r8       r65     null:0  0x0            0x02100500           {$2} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$2.dst}
        add (8|M0)               r8.0<1>:f     r8.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,$14.dst}
        send.slm (8|M0)          null     r65     r8:1    0x0            0x02000504           {A@1,$5} // wr:1+1, rd:0; store.slm.d32.a32
        sync.nop                             null                             {Compacted,I@1}
(W)     send.slm (1|M0)          r2       r53     null:0  0x0            0x0210001F           {$6} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r9.2<1>:f     0.0:f                               {Compacted}
(W)     mov (2|M0)               r9.10<1>:ub   r53.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$6.dst}
(W)     send.gtwy (1|M0)         null     r9      null:0  0x0            0x02000004           {A@2,$1} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        send.slm (8|M0)          r3       r67     null:0  0x0            0x02100500           {$10} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r5       r62     null:0  0x0            0x02100500           {$12} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$12.dst}
        add (8|M0)               r5.0<1>:f     r5.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,$10.dst}
        send.slm (8|M0)          null     r62     r5:1    0x0            0x02000504           {A@1,$7} // wr:1+1, rd:0; store.slm.d32.a32
        sync.nop                             null                             {Compacted,$11.src}
(W)     send.slm (1|M0)          r6       r53     null:0  0x0            0x0210001F           {$4} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r7.2<1>:f     0.0:f                               {Compacted}
(W)     mov (2|M0)               r7.10<1>:ub   r53.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r6.0<1;1,0>:ud                   {$4.dst}
(W)     send.gtwy (1|M0)         null     r7      null:0  0x0            0x02000004           {A@2,$8} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     mov (1|M0)               f1.0<1>:uw    r58.12<0;1,0>:uw                
(~f1.0) goto (8|M0)                          L17048                  L17048                
L16984:
        send.slm (8|M0)          r2       r68     null:0  0x0            0x02100500           {$9} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r3       r62     null:0  0x0            0x02100500           {$3} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$3.dst}
        add (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     r2.0<1;1,0>:f    {Compacted,$9.dst}
        send.slm (8|M0)          null     r62     r3:1    0x0            0x02000504           {A@1,$0} // wr:1+1, rd:0; store.slm.d32.a32
L17048:
        join (8|M0)                          L18216                                
L17064:
(W)     send.slm (1|M0)          r2       r53     null:0  0x0            0x0210001F           {$15} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$0.src}
(W)     mov (2|M0)               r3.10<1>:ub   r53.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$15.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$13} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(~f0.1) goto (8|M0)                          L17224                  L17224                
L17168:
        sync.nop                             null                             {Compacted,$8.src}
        send.slm (8|M0)          r5       r62     null:0  0x0            0x02302500           {$11} // wr:1+0, rd:3; load.slm.d32x3.a32
        sync.nop                             null                             {Compacted,$11.dst}
        add (8|M0)               r2.0<1>:f     r5.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,I@2}
        send.slm (8|M0)          null     r62     r2:1    0x0            0x02000504           {A@1,$14} // wr:1+1, rd:0; store.slm.d32.a32
L17224:
        join (8|M0)                          L18216                                
L17240:
        sync.nop                             null                             {Compacted,$14.src}
(W)     send.slm (1|M0)          r2       r53     null:0  0x0            0x0210001F           {$2} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$13.src}
(W)     mov (2|M0)               r3.10<1>:ub   r53.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$2.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$5} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(~f0.0) goto (8|M0)                          L17408                  L17408                
L17352:
        sync.nop                             null                             {Compacted,$5.src}
        send.slm (8|M0)          r2       r62     null:0  0x0            0x02201500           {A@2,$6} // wr:1+0, rd:2; load.slm.d32x2.a32
        sync.nop                             null                             {Compacted,$6.dst}
        add (8|M0)               r5.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,$7.src}
        send.slm (8|M0)          null     r62     r5:1    0x0            0x02000504           {A@1,$12} // wr:1+1, rd:0; store.slm.d32.a32
L17408:
        join (8|M0)                          L18216                                
L17424:
(W)     send.slm (1|M0)          r2       r53     null:0  0x0            0x0210001F           {$1} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$5.src}
(W)     mov (2|M0)               r3.10<1>:ub   r53.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$1.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$10} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r73.0<1;1,0>:ud   r4.4<0;1,0>:ud  
(~f1.0) goto (8|M0)                          L18048                  L18048                
L17544:
        send.slm (8|M0)          r2       r60     null:0  0x0            0x02100500           {A@3,$7} // wr:1+0, rd:1; load.slm.d32.a32
        mul (8|M0)               r124.0<1>:d   r73.0<1;1,0>:d    1152:w               {Compacted}
        mov (8|M0)               r125.0<1>:f   r55.0<1;1,0>:f                   {Compacted}
        math.inv (8|M0)          r118.0<1>:f   r2.0<1;1,0>:f                    {$7}
L17592:
        add (8|M0)               r119.0<1>:d   r58.0<0;1,0>:d    r125.0<1;1,0>:d  {Compacted,F@1}
(W)     mov (1|M0)               r120.0<1>:d   0:w                              
        mov (8|M0)               r121.0<1>:hf  0.0:hf                             
L17632:
        mad (8|M0)               acc0.0<1>:d   r119.0<1;0>:d     r120.0<0;0>:d     3456:w               {I@1}
(W)     mov (1|M0)               a0.0<1>:ud    r4.5<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$4.src}
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$7.src}
(W)     shl (1|M0)               r4.0<1>:d     r120.0<0;1,0>:d   2:w               {Compacted}
        add (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     9216:w               {I@2}
        sync.allrd                           ($7,$12)                
        add (8|M0)               r5.0<1>:d     r57.0<1;1,0>:d    r4.0<0;1,0>:d    {Compacted,I@2}
        sync.nop                             null                             {Compacted,$10.src}
        send.ugm (8|M0)          r3       r2      null:0  a0.0        0x22100500           {ExBSO,A@2,$8} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.slm (8|M0)          r6       r5      null:0  0x0            0x02100500           {A@1,$9} // wr:1+0, rd:1; load.slm.d32.a32
(W)     add (1|M0)               r120.0<1>:d   r120.0<0;1,0>:d   1:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r120.0<0;1,0>:ud  r4.4<0;1,0>:ud   {I@1}
        sync.nop                             null                             {Compacted,$9.dst}
        mov (8|M0)               r7.0<1>:hf    r6.0<1;1,0>:f                    {$8.src}
        sync.nop                             null                             {Compacted,$8.dst}
        mov (8|M0)               r8.0<1>:hf    r3.0<1;1,0>:f                    {$5.src}
        mad (8|M0)               r121.0<1>:hf  r121.0<1;0>:hf    r7.0<1;0>:hf      r8.0<1>:hf       {F@1}
(f1.0)  goto.b (8|M0)                        L17880                  L17632                
L17880:
        join (8|M0)                          L18048                                
L17896:
        mov (8|M0)               acc0.0<1>:f   r121.0<1;1,0>:hf                 {F@1}
        add3 (8|M0)              acc2.0<1>:d   r124.0<1;0>:d     r58.0<0;0>:d      r125.0<1>:d     
(W)     mov (1|M0)               a0.0<1>:ud    r4.6<0;1,0>:d                    {A@1}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r125.0<1;1,0>:ud  0x40:uw             
        mul (8|M0)               r2.0<1>:f     r118.0<1;1,0>:f   acc0.0<1;1,0>:f  {$7.dst}
        shl (8|M0)               r3.0<1>:d     acc2.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r3      r2:1    a0.0        0x22000504           {ExBSO,A@1,$4} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
(~f1.1) goto (8|M0)                          L18048                  L18048                
L18024:
        add (8|M0)               r125.0<1>:d   r125.0<1;1,0>:d   8:w               {Compacted}
(W)     jmpi                                 L17592                                
L18048:
        join (8|M0)                          L18216                                
L18064:
        sync.nop                             null                             {Compacted,$4.src}
(W)     send.slm (1|M0)          r2       r53     null:0  0x0            0x0210001F           {$3} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$10.src}
(W)     mov (2|M0)               r3.10<1>:ub   r53.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$3.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$14} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r58.3<0;1,0>:d    0:w              
(~f1.0) goto (8|M0)                          L18216                  L18216                
L18192:
(W)     add (1|M0)               r58.3<1>:d    r58.3<0;1,0>:d    1:w               {Compacted}
(W)     jmpi                                 L904                                
L18216:
        join (8|M0)                          L18232                                
L18232:
(W)     mov (8|M0)               r127.0<1>:f   r53.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L18256:
(W)     mov (8|M0)              null<1>:ud    0x890FA7EE:ud                             
(W)     mov (8|M0)              null<1>:ud    0x20E475DA:ud                             
(W)     mov (8|M0)              null<1>:ud    0x0:ud                             
(W)     mov (8|M0)              null<1>:ud    0x1:ud                             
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
        illegal                
