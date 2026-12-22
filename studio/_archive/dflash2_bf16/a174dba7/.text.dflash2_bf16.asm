L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r3.0<1>:ud    r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     cmp (16|M0)   (eq)f0.0   null<1>:d     r1.7<0;1,0>:d     0:w               {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     shl (1|M0)               r2.6<1>:d     r3.6<0;1,0>:d     3:w               {I@3}
(W)     shl (1|M0)               r102.3<1>:d   r3.1<0;1,0>:d     4:w              
(W)     shl (1|M0)               r102.2<1>:d   r3.8<0;1,0>:ub    1:w              
(W)     add (1|M0)               r2.7<1>:d     r1.6<0;1,0>:d     -r2.6<0;1,0>:d   {I@3}
(W)     add (1|M0)               r102.1<1>:d   r102.3<0;1,0>:d   r102.2<0;1,0>:d  {I@2}
(~f0.0) goto (16|M0)                         L416                  L416                
L208:
        mov (16|M0)              r72.0<1>:ud   0x0:ud                             
        mov (16|M0)              r80.0<1>:ud   0x0:ud                             
        mov (16|M0)              r78.0<1>:ud   0x0:ud                             
        mov (16|M0)              r96.0<1>:ud   0x0:ud                             
        mov (16|M0)              r100.0<1>:ud  0x0:ud                             
        mov (16|M0)              r106.0<1>:ud  0x0:ud                             
        mov (16|M0)              r68.0<1>:ud   0x0:ud                             
        mov (16|M0)              r64.0<1>:ud   0x0:ud                             
        mov (16|M0)              r104.0<1>:f   0.0:f                               {Compacted}
        mov (16|M0)              r98.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r94.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r76.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r74.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r70.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r66.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r52.0<1>:f    0.0:f                               {Compacted}
        goto (16|M0)                         L416                  L2872                
L416:
        join (16|M0)                         L2872                                
L432:
(W)     sel (1|M0)    (lt)f0.0   r102.2<1>:ud  r2.7<0;1,0>:ud    0x8:uw             
(W)     mul (1|M0)               acc0.0<1>:d   r2.6<0;1,0>:d     r1.14<0;1,0>:uw 
(W)     add (1|M0)               r102.3<1>:d   r102.2<0;1,0>:d   -1:w               {I@2}
(W)     mach (1|M0)              r116.0<1>:d   r2.6<0;1,0>:d     r1.7<0;1,0>:d   
(W)     cmp (1|M0)    (ne)f1.1   r102.2<1>:d   r102.3<0;1,0>:d   0:w               {I@2}
        mov (16|M0)              r106.0<1>:f   0.0:f                               {Compacted}
        mov (16|M0)              r104.0<1>:f   0.0:f                               {Compacted}
(W)     mov (1|M0)               r102.2<1>:d   -r102.2<0;1,0>:d                 {I@1}
        mov (16|M0)              r100.0<1>:f   0.0:f                               {Compacted}
(W)     or (1|M0)                r102.2<1>:d   r102.2<0;1,0>:d   r2.6<0;1,0>:d    {I@1}
        mov (16|M0)              r98.0<1>:f    0.0:f                               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r102.2<0;1,0>:d   r1.14<0;1,0>:uw  {I@1}
(W)     mach (1|M0)              r115.0<1>:d   r102.2<0;1,0>:d   r1.7<0;1,0>:d   
(W)     sel (1|M0)    (lt)f0.0   r102.2<1>:ud  r102.3<0;1,0>:ud  0x2:uw             
        mov (16|M0)              r96.0<1>:f    0.0:f                               {Compacted}
(W)     or (1|M0)                r102.2<1>:d   r2.6<0;1,0>:d     r102.2<0;1,0>:d  {I@1}
        mov (16|M0)              r94.0<1>:f    0.0:f                               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r102.2<0;1,0>:d   r1.14<0;1,0>:uw  {I@1}
(W)     mach (1|M0)              r114.0<1>:d   r102.2<0;1,0>:d   r1.7<0;1,0>:d   
(W)     sel (1|M0)    (lt)f0.0   r102.2<1>:ud  r102.3<0;1,0>:ud  0x3:uw             
        mov (16|M0)              r78.0<1>:f    0.0:f                               {Compacted}
(W)     or (1|M0)                r102.2<1>:d   r2.6<0;1,0>:d     r102.2<0;1,0>:d  {I@1}
        mov (16|M0)              r76.0<1>:f    0.0:f                               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r102.2<0;1,0>:d   r1.14<0;1,0>:uw  {I@1}
(W)     mach (1|M0)              r113.0<1>:d   r102.2<0;1,0>:d   r1.7<0;1,0>:d   
(W)     sel (1|M0)    (lt)f0.0   r102.2<1>:ud  r102.3<0;1,0>:ud  0x4:uw             
        mov (16|M0)              r80.0<1>:f    0.0:f                               {Compacted}
(W)     or (1|M0)                r102.2<1>:d   r2.6<0;1,0>:d     r102.2<0;1,0>:d  {I@1}
        mov (16|M0)              r74.0<1>:f    0.0:f                               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r102.2<0;1,0>:d   r1.14<0;1,0>:uw  {I@1}
(W)     mach (1|M0)              r112.0<1>:d   r102.2<0;1,0>:d   r1.7<0;1,0>:d   
(W)     sel (1|M0)    (lt)f0.0   r102.2<1>:ud  r102.3<0;1,0>:ud  0x5:uw             
        mov (16|M0)              r72.0<1>:f    0.0:f                               {Compacted}
(W)     or (1|M0)                r102.2<1>:d   r2.6<0;1,0>:d     r102.2<0;1,0>:d  {I@1}
        mov (16|M0)              r70.0<1>:f    0.0:f                               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r102.2<0;1,0>:d   r1.14<0;1,0>:uw  {I@1}
(W)     mach (1|M0)              r111.0<1>:d   r102.2<0;1,0>:d   r1.7<0;1,0>:d   
(W)     sel (1|M0)    (lt)f0.0   r102.2<1>:ud  r102.3<0;1,0>:ud  0x6:uw             
        mov (16|M0)              r68.0<1>:f    0.0:f                               {Compacted}
(W)     or (1|M0)                r102.2<1>:d   r2.6<0;1,0>:d     r102.2<0;1,0>:d  {I@1}
        mov (16|M0)              r66.0<1>:f    0.0:f                               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r102.2<0;1,0>:d   r1.14<0;1,0>:uw  {I@1}
(W)     mach (1|M0)              r110.0<1>:d   r102.2<0;1,0>:d   r1.7<0;1,0>:d   
(W)     sel (1|M0)    (lt)f0.0   r102.2<1>:ud  r102.3<0;1,0>:ud  0x7:uw             
        mov (16|M0)              r64.0<1>:f    0.0:f                               {Compacted}
(W)     or (1|M0)                r102.0<1>:d   r2.6<0;1,0>:d     r102.2<0;1,0>:d  {I@1}
(W)     or (1|M0)                r102.2<1>:d   r102.1<0;1,0>:d   1:w              
(W)     mul (2|M0)               acc0.0<1>:d   r102.0<1;1,0>:d   r1.14<0;1,0>:uw  {Compacted,I@2}
        mov (16|M0)              r52.0<1>:f    0.0:f                               {Compacted}
(W)     mach (2|M0)              r103.0<1>:d   r102.0<1;1,0>:d   r1.7<0;1,0>:d    {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r102.2<0;1,0>:d   r1.14<0;1,0>:uw  {I@3}
(W)     mov (1|M0)               r2.5<1>:d     0:w                              
(W)     mach (1|M0)              r109.0<1>:d   r102.2<0;1,0>:d   r1.7<0;1,0>:d   
L1136:
(W)     add (1|M0)               r102.2<1>:d   r2.5<0;1,0>:d     r103.1<0;1,0>:d  {I@2}
(W)     add (1|M0)               r102.3<1>:d   r2.5<0;1,0>:d     r109.0<0;1,0>:d  {I@2}
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r102.4<1>:d   r102.2<0;1,0>:d   1:w               {I@3}
(W)     shl (1|M0)               r102.2<1>:d   r102.3<0;1,0>:d   1:w               {I@3}
(W)     add (1|M0)               r4.0<1>:d     r102.4<0;1,0>:d   r2.1<0;1,0>:d    {I@2}
(W)     add (1|M0)               r5.0<1>:d     r102.2<0;1,0>:d   r2.1<0;1,0>:d    {I@2}
(W)     send.ugm (1|M0)          r60      r4      null:0  a0.0        0x2240E500           {ExBSO,A@2,$1} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r54      r5      null:0  a0.0        0x2240E500           {ExBSO,A@1,$2} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     add (1|M0)               r11.1<1>:d    r2.5<0;1,0>:d     r115.0<0;1,0>:d 
(W)     add (1|M0)               r10.1<1>:d    r2.5<0;1,0>:d     r114.0<0;1,0>:d 
(W)     add (1|M0)               r8.1<1>:d     r2.5<0;1,0>:d     r112.0<0;1,0>:d 
(W)     add (1|M0)               r102.2<1>:d   r2.5<0;1,0>:d     r116.0<0;1,0>:d 
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r9.1<1>:d     r2.5<0;1,0>:d     r113.0<0;1,0>:d 
(W)     shl (1|M0)               r10.0<1>:d    r11.1<0;1,0>:d    2:w               {Compacted,I@6}
(W)     shl (1|M0)               r9.0<1>:d     r10.1<0;1,0>:d    2:w               {Compacted,I@6}
(W)     shl (1|M0)               r16.0<1>:d    r8.1<0;1,0>:d     2:w               {Compacted,I@6}
(W)     shl (1|M0)               r11.0<1>:d    r102.2<0;1,0>:d   2:w               {Compacted,I@6}
(W)     send.ugm (1|M0)          r28      r10     null:0  a0.0        0x2240E500           {ExBSO,A@4,$3} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r20      r9      null:0  a0.0        0x2240E500           {ExBSO,A@3,$4} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        sync.allrd                           ($1,$2)                
(W)     send.ugm (1|M0)          r4       r16     null:0  a0.0        0x2240E500           {ExBSO,A@2,$5} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r36      r11     null:0  a0.0        0x2240E500           {ExBSO,A@1,$6} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     shl (1|M0)               r8.0<1>:d     r9.1<0;1,0>:d     2:w               {Compacted}
(W)     add (1|M0)               r8.2<1>:d     r2.5<0;1,0>:d     r111.0<0;1,0>:d 
(W)     send.ugm (1|M0)          r12      r8      null:0  a0.0        0x2240E500           {ExBSO,A@1,$7} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     add (1|M0)               r44.0<1>:ud   r16.0<0;1,0>:ud   0x80:uw             
(W)     add (1|M0)               r47.0<1>:ud   r10.0<0;1,0>:ud   0x80:uw             
(W)     add (1|M0)               r46.0<1>:ud   r9.0<0;1,0>:ud    0x80:uw             
(W)     add (1|M0)               r48.0<1>:ud   r11.0<0;1,0>:ud   0x80:uw             
(W)     add (1|M0)               r45.0<1>:ud   r8.0<0;1,0>:ud    0x80:uw             
(W)     shl (1|M0)               r108.0<1>:d   r8.2<0;1,0>:d     2:w               {Compacted}
        sync.allrd                           ($3,$4,$6,$7)                
(W)     send.ugm (1|M0)          r8       r44     null:0  a0.0        0x2240E500           {ExBSO,A@1,$8} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r24      r46     null:0  a0.0        0x2240E500           {ExBSO,$9} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$5.src}
(W)     send.ugm (1|M0)          r16      r45     null:0  a0.0        0x2240E500           {ExBSO,$10} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r32      r47     null:0  a0.0        0x2240E500           {ExBSO,$11} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r40      r48     null:0  a0.0        0x2240E500           {ExBSO,$12} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     add (1|M0)               r102.2<1>:d   r2.5<0;1,0>:d     r110.0<0;1,0>:d 
        sync.allrd                           ($8,$10)                
        mov (16|M0)              r44.0<1>:d    r60.0<1;1,0>:uw                  {$1.dst}
        sync.allrd                           ($9,$11)                
        mov (16|M0)              r46.0<1>:d    r54.0<1;1,0>:uw                  {$2.dst}
        mov (16|M0)              r48.0<1>:d    r55.0<1;1,0>:uw                  {$12.src}
        shl (16|M0)              r58.0<1>:d    r44.0<1;1,0>:d    16:w               {Compacted,I@3}
        shl (16|M0)              r50.0<1>:d    r46.0<1;1,0>:d    16:w               {Compacted,I@3}
        mov (16|M0)              r44.0<1>:d    r61.0<1;1,0>:uw                 
        mov (16|M0)              r54.0<1>:d    r62.0<1;1,0>:uw                 
        shl (16|M0)              r46.0<1>:d    r44.0<1;1,0>:d    16:w               {Compacted,I@2}
        sync.nop                             null                             {Compacted,$3.dst}
        mad (16|M0)              r92.0<1>:f    r66.0<1;0>:f      r28.0<1;0>:f      r58.0<1>:f       {Compacted,F@3}
        mad (16|M0)              r86.0<1>:f    r68.0<1;0>:f      r28.0<1;0>:f      r50.0<1>:f       {Compacted}
        mad (16|M0)              r60.0<1>:f    r70.0<1;0>:f      r20.0<1;0>:f      r58.0<1>:f       {Compacted,$4.dst}
        mad (16|M0)              r84.0<1>:f    r72.0<1;0>:f      r20.0<1;0>:f      r50.0<1>:f       {Compacted}
        sync.nop                             null                             {Compacted,$6.dst}
        mad (16|M0)              acc0.0<1>:f   r52.0<1;0>:f      r36.0<1;0>:f      r58.0<1>:f       {Compacted,F@5}
        mad (16|M0)              acc2.0<1>:f   r64.0<1;0>:f      r36.0<1;0>:f      r50.0<1>:f       {Compacted}
        shl (16|M0)              r44.0<1>:d    r48.0<1;1,0>:d    16:w               {Compacted}
        mad (16|M0)              r72.0<1>:f    r76.0<1;0>:f      r4.0<1;0>:f       r58.0<1>:f       {Compacted,$5.dst}
        mad (16|M0)              r70.0<1>:f    r78.0<1;0>:f      r4.0<1;0>:f       r50.0<1>:f       {Compacted}
        mov (16|M0)              r48.0<1>:d    r56.0<1;1,0>:uw                 
        mov (16|M0)              r66.0<1>:d    r63.0<1;1,0>:uw                  {F@7}
        mad (16|M0)              r52.0<1>:f    r74.0<1;0>:f      r12.0<1;0>:f      r58.0<1>:f       {Compacted,$7.dst}
        mad (16|M0)              r82.0<1>:f    r80.0<1;0>:f      r12.0<1;0>:f      r50.0<1>:f       {Compacted}
        shl (16|M0)              r36.0<1>:d    r54.0<1;1,0>:d    16:w               {Compacted,A@5}
        shl (16|M0)              r28.0<1>:d    r48.0<1;1,0>:d    16:w               {Compacted,I@3}
        mad (16|M0)              r54.0<1>:f    acc0.0<1;0>:f     r38.0<1;0>:f      r46.0<1>:f       {I@2}
        mad (16|M0)              r68.0<1>:f    acc2.0<1;0>:f     r38.0<1;0>:f      r44.0<1>:f      
        mad (16|M0)              r38.0<1>:f    r92.0<1;0>:f      r30.0<1;0>:f      r46.0<1>:f       {Compacted}
        mad (16|M0)              r62.0<1>:f    r86.0<1;0>:f      r30.0<1;0>:f      r44.0<1>:f       {Compacted}
        mad (16|M0)              acc0.0<1>:f   r72.0<1;0>:f      r6.0<1;0>:f       r46.0<1>:f       {Compacted,F@7}
        mad (16|M0)              acc2.0<1>:f   r70.0<1;0>:f      r6.0<1;0>:f       r44.0<1>:f       {Compacted,F@7}
        mov (16|M0)              r64.0<1>:d    r57.0<1;1,0>:uw                 
        mad (16|M0)              r4.0<1>:f     r60.0<1;0>:f      r22.0<1;0>:f      r46.0<1>:f       {Compacted}
        mad (16|M0)              r60.0<1>:f    r84.0<1;0>:f      r22.0<1;0>:f      r44.0<1>:f       {Compacted}
        mad (16|M0)              r20.0<1>:f    r52.0<1;0>:f      r14.0<1;0>:f      r46.0<1>:f       {Compacted,F@7}
        mad (16|M0)              r52.0<1>:f    r82.0<1;0>:f      r14.0<1;0>:f      r44.0<1>:f       {Compacted,F@7}
        mad (16|M0)              r14.0<1>:f    acc0.0<1;0>:f     r8.0<1;0>:f       r36.0<1>:f       {$8.dst}
        mad (16|M0)              r12.0<1>:f    acc2.0<1;0>:f     r8.0<1;0>:f       r28.0<1>:f       {I@2}
(W)     add (1|M0)               r8.1<1>:d     r2.5<0;1,0>:d     r103.0<0;1,0>:d  {F@1}
        shl (16|M0)              r56.0<1>:d    r66.0<1;1,0>:d    16:w               {Compacted}
        shl (16|M0)              r48.0<1>:d    r64.0<1;1,0>:d    16:w               {Compacted,I@3}
        mad (16|M0)              acc0.0<1>:f   r4.0<1;0>:f       r24.0<1;0>:f      r36.0<1>:f       {Compacted,$9.dst}
        mad (16|M0)              acc2.0<1>:f   r60.0<1;0>:f      r24.0<1;0>:f      r28.0<1>:f       {Compacted}
        mad (16|M0)              r22.0<1>:f    r20.0<1;0>:f      r16.0<1;0>:f      r36.0<1>:f       {Compacted,$10.dst}
        mad (16|M0)              r20.0<1>:f    r52.0<1;0>:f      r16.0<1;0>:f      r28.0<1>:f       {Compacted}
(W)     shl (1|M0)               r8.0<1>:d     r102.2<0;1,0>:d   2:w               {Compacted}
(W)     shl (1|M0)               r16.0<1>:d    r8.1<0;1,0>:d     2:w               {Compacted,A@1}
        mad (16|M0)              r76.0<1>:f    r14.0<1;0>:f      r10.0<1;0>:f      r56.0<1>:f       {Compacted,I@4}
        mad (16|M0)              r78.0<1>:f    r12.0<1;0>:f      r10.0<1;0>:f      r48.0<1>:f       {Compacted,I@3}
(W)     send.ugm (1|M0)          r12      r8      null:0  a0.0        0x2240E500           {ExBSO,A@1,$13} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        mad (16|M0)              r70.0<1>:f    acc0.0<1;0>:f     r26.0<1;0>:f      r56.0<1>:f      
        mad (16|M0)              r72.0<1>:f    acc2.0<1;0>:f     r26.0<1;0>:f      r48.0<1>:f      
        sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          r4       r16     null:0  a0.0        0x2240E500           {ExBSO,$14} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        mad (16|M0)              r74.0<1>:f    r22.0<1;0>:f      r18.0<1;0>:f      r56.0<1>:f       {Compacted}
        mad (16|M0)              r80.0<1>:f    r20.0<1;0>:f      r18.0<1;0>:f      r48.0<1>:f       {Compacted}
(W)     send.ugm (1|M0)          r20      r108    null:0  a0.0        0x2240E500           {ExBSO,A@1,$15} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        mad (16|M0)              r64.0<1>:f    r54.0<1;0>:f      r40.0<1;0>:f      r36.0<1>:f       {Compacted,$12.dst}
        mad (16|M0)              r54.0<1>:f    r68.0<1;0>:f      r40.0<1;0>:f      r28.0<1>:f       {Compacted}
(W)     add (1|M0)               r31.0<1>:ud   r8.0<0;1,0>:ud    0x80:uw             
(W)     add (1|M0)               r30.0<1>:ud   r16.0<0;1,0>:ud   0x80:uw             
        mad (16|M0)              acc0.0<1>:f   r38.0<1;0>:f      r32.0<1;0>:f      r36.0<1>:f       {Compacted,$11.dst}
        mad (16|M0)              acc2.0<1>:f   r62.0<1;0>:f      r32.0<1;0>:f      r28.0<1>:f       {Compacted}
(W)     add (1|M0)               r32.0<1>:ud   r108.0<0;1,0>:ud  0x80:uw              {F@1}
        sync.nop                             null                             {Compacted,$14.src}
(W)     send.ugm (1|M0)          r16      r31     null:0  a0.0        0x2240E500           {ExBSO,A@2,$0} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$13.src}
(W)     send.ugm (1|M0)          r8       r30     null:0  a0.0        0x2240E500           {ExBSO,$1} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r24      r32     null:0  a0.0        0x2240E500           {ExBSO,A@1,$2} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     add (1|M0)               r2.5<1>:d     r2.5<0;1,0>:d     64:w              
        mad (16|M0)              r66.0<1>:f    acc0.0<1;0>:f     r34.0<1;0>:f      r56.0<1>:f      
        mad (16|M0)              r68.0<1>:f    acc2.0<1;0>:f     r34.0<1;0>:f      r48.0<1>:f      
(W)     cmp (16|M0)   (lt)f0.1   null<1>:d     r2.5<0;1,0>:ud    r1.7<0;1,0>:ud   {I@1}
        mad (16|M0)              r52.0<1>:f    r64.0<1;0>:f      r42.0<1;0>:f      r56.0<1>:f       {Compacted}
        mad (16|M0)              r64.0<1>:f    r54.0<1;0>:f      r42.0<1;0>:f      r48.0<1>:f       {Compacted}
        mad (16|M0)              acc0.0<1>:f   r94.0<1;0>:f      r20.0<1;0>:f      r58.0<1>:f       {Compacted,$15.dst}
        mad (16|M0)              acc2.0<1>:f   r96.0<1;0>:f      r20.0<1;0>:f      r50.0<1>:f       {Compacted}
        mad (16|M0)              r34.0<1>:f    r98.0<1;0>:f      r12.0<1;0>:f      r58.0<1>:f       {Compacted,$13.dst}
        mad (16|M0)              r20.0<1>:f    r100.0<1;0>:f     r12.0<1;0>:f      r50.0<1>:f       {Compacted}
        mad (16|M0)              r12.0<1>:f    r104.0<1;0>:f     r4.0<1;0>:f       r58.0<1>:f       {Compacted,$14.dst}
        mad (16|M0)              r38.0<1>:f    r106.0<1;0>:f     r4.0<1;0>:f       r50.0<1>:f       {Compacted}
        mad (16|M0)              r4.0<1>:f     acc0.0<1;0>:f     r22.0<1;0>:f      r46.0<1>:f      
        sync.nop                             null                             {Compacted,$1.src}
        mad (16|M0)              r30.0<1>:f    acc2.0<1;0>:f     r22.0<1;0>:f      r44.0<1>:f       {$0.src}
        mad (16|M0)              acc0.0<1>:f   r34.0<1;0>:f      r14.0<1;0>:f      r46.0<1>:f       {Compacted,F@6}
        mad (16|M0)              acc2.0<1>:f   r20.0<1;0>:f      r14.0<1;0>:f      r44.0<1>:f       {Compacted,F@6}
        mad (16|M0)              r14.0<1>:f    r12.0<1;0>:f      r6.0<1;0>:f       r46.0<1>:f       {Compacted,F@6}
        mad (16|M0)              r12.0<1>:f    r38.0<1;0>:f      r6.0<1;0>:f       r44.0<1>:f       {Compacted,F@6}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r16.0<1;0>:f      r36.0<1>:f       {$0.dst}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r16.0<1;0>:f      r28.0<1>:f      
        sync.nop                             null                             {Compacted,$2.dst}
        mad (16|M0)              r6.0<1>:f     r4.0<1;0>:f       r24.0<1;0>:f      r36.0<1>:f       {Compacted,F@7}
        mad (16|M0)              r4.0<1>:f     r30.0<1;0>:f      r24.0<1;0>:f      r28.0<1>:f       {Compacted,F@7}
        sync.nop                             null                             {Compacted,$1.dst}
        mad (16|M0)              r16.0<1>:f    r14.0<1;0>:f      r8.0<1;0>:f       r36.0<1>:f       {Compacted,F@6}
        mad (16|M0)              r14.0<1>:f    r12.0<1;0>:f      r8.0<1;0>:f       r28.0<1>:f       {Compacted,F@6}
        mad (16|M0)              r98.0<1>:f    acc0.0<1;0>:f     r18.0<1;0>:f      r56.0<1>:f      
        mad (16|M0)              r100.0<1>:f   acc2.0<1;0>:f     r18.0<1;0>:f      r48.0<1>:f      
        mad (16|M0)              r94.0<1>:f    r6.0<1;0>:f       r26.0<1;0>:f      r56.0<1>:f       {Compacted,F@6}
        mad (16|M0)              r96.0<1>:f    r4.0<1;0>:f       r26.0<1;0>:f      r48.0<1>:f       {Compacted,F@6}
        mad (16|M0)              r104.0<1>:f   r16.0<1;0>:f      r10.0<1;0>:f      r56.0<1>:f       {Compacted,F@6}
        mad (16|M0)              r106.0<1>:f   r14.0<1;0>:f      r10.0<1;0>:f      r48.0<1>:f       {Compacted,F@6}
(f0.1)  goto.b (16|M0)                       L2872                  L1136                
L2872:
        join (16|M0)                         L2888                                
L2888:
(W)     mul (1|M0)               acc0.0<1>:d   r2.6<0;1,0>:d     r2.0<0;1,0>:uw   {Compacted,F@6}
(W)     mach (1|M0)              r4.0<1>:d     r2.6<0;1,0>:d     r2.0<0;1,0>:d    {Compacted,F@3}
(W)     cmp (16|M0)   (ne)f1.0   null<1>:d     r1.6<0;1,0>:d     r2.6<0;1,0>:d   
(W)     add (1|M0)               r102.2<1>:d   r4.0<0;1,0>:d     r102.1<0;1,0>:d  {I@2}
(W)     mov (16|M0)              r4.0<1>:f     0.0:f                               {Compacted,I@1}
        mov (16|M0)              r4.0<1>:f     r52.0<1;1,0>:f                   {Compacted}
(W)     add (8|M0)               r5.0<1>:f     r4.0<1;1,0>:f     r5.0<1;1,0>:f    {Compacted,F@1}
(W)     mov (1|M0)               r102.8<1>:hf  0x1:hf                             
(W)     mov (4|M0)               r4.0<1>:ud    r5.4<1;1,0>:ud                   {F@2}
(W)     add (4|M0)               r4.0<1>:f     r5.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(f1.0)  sel (16|M0)              acc0.0<1>:uw  r102.8<0;1,0>:uw  0x0:uw              {F@2}
(W)     add (1|M0)               r4.4<1>:f     r4.0<0;1,0>:f     r4.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r4.5<1>:f     r4.1<0;1,0>:f     r4.3<0;1,0>:f   
(W)     mov (8|M0)               r4.0<1>:w     0x76543210:v                               {A@1}
(W)     add (1|M0)               r102.3<1>:f   r4.4<0;1,0>:f     r4.5<0;1,0>:f   
(W)     add (8|M0)               r4.8<1>:w     r4.0<1;1,0>:w     8:w               {A@1}
        cmp (16|M0)   (eq)f0.1   null<1>:w     r4.0<1;1,0>:w     0:w               {I@1}
(f0.1)  sel (16|M0)              acc2.0<1>:uw  r102.8<0;1,0>:uw  0x0:uw             
        and (16|M0)   (ne)f0.1   null<1>:uw    acc2.0<1;1,0>:uw  acc0.0<1;1,0>:uw
(~f0.1) goto (16|M0)                         L3224                  L3224                
L3168:
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r6.0<1>:ud    r102.2<0;1,0>:d   2:w              
(W)     mov (1|M0)               r5.0<1>:f     r102.3<0;1,0>:f                  {Compacted}
(W)     send.ugm (1|M0)          null     r6      r5:1    a0.0        0x22008504           {ExBSO,A@1,$3} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L3224:
        join (16|M0)                         L3240                                
L3240:
(W)     mov (16|M0)              r5.0<1>:ud    0x0:ud                              {$3.src}
        mov (16|M0)              r5.0<1>:ud    r64.0<1;1,0>:ud                 
(W)     add (8|M0)               r6.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {Compacted,I@1}
(W)     mov (4|M0)               r5.0<1>:ud    r6.4<1;1,0>:ud                   {F@1}
(W)     add (4|M0)               r5.0<1>:f     r6.0<1;1,0>:f     r5.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r5.4<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r5.5<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r6.1<1>:f     r5.4<0;1,0>:f     r5.5<0;1,0>:f    {F@1}
(~f0.1) goto (16|M0)                         L3448                  L3448                
L3376:
(W)     shl (1|M0)               r102.2<1>:d   r102.2<0;1,0>:d   2:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r5.0<1>:f     r6.1<0;1,0>:f                    {Compacted,F@1}
(W)     or (1|M0)                r6.0<1>:ud    r102.2<0;1,0>:d   4:w               {I@2}
(W)     send.ugm (1|M0)          null     r6      r5:1    a0.0        0x22008504           {ExBSO,A@1,$4} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L3448:
        join (16|M0)                         L3464                                
L3464:
(W)     add (1|M0)               r102.2<1>:d   r2.6<0;1,0>:d     1:w              
(W)     cmp (16|M0)   (gt)f0.1   null<1>:d     r2.7<0;1,0>:ud    0x1:uw             
(W)     mul (1|M0)               acc0.0<1>:d   r102.2<0;1,0>:d   r2.0<0;1,0>:uw   {Compacted,I@2}
(W)     mach (1|M0)              r5.0<1>:d     r102.2<0;1,0>:d   r2.0<0;1,0>:d    {Compacted,$4.src}
        cmp (16|M0)   (eq)f0.0   null<1>:w     r4.0<1;1,0>:w     0:w              
(W)     add (1|M0)               r102.2<1>:d   r5.0<0;1,0>:d     r102.1<0;1,0>:d  {I@2}
(W)     mov (16|M0)              r5.0<1>:f     0.0:f                               {Compacted,I@1}
        mov (16|M0)              r5.0<1>:f     r66.0<1;1,0>:f                   {Compacted}
(W)     add (8|M0)               r6.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {Compacted,F@1}
(W)     mov (1|M0)               r102.8<1>:hf  0x1:hf                             
(W)     mov (4|M0)               r5.0<1>:ud    r6.4<1;1,0>:ud                   {F@2}
(W)     add (4|M0)               r5.0<1>:f     r6.0<1;1,0>:f     r5.0<1;1,0>:f    {I@1}
(f0.0)  sel (16|M0)              acc0.0<1>:uw  r102.8<0;1,0>:uw  0x0:uw              {F@2}
(W)     add (1|M0)               r5.4<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r5.5<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r102.3<1>:f   r5.4<0;1,0>:f     r5.5<0;1,0>:f    {F@1}
(f0.1)  sel (16|M0)              acc2.0<1>:uw  r102.8<0;1,0>:uw  0x0:uw             
        and (16|M0)   (ne)f0.0   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(~f0.0) goto (16|M0)                         L3784                  L3784                
L3728:
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r6.0<1>:ud    r102.2<0;1,0>:d   2:w              
(W)     mov (1|M0)               r5.0<1>:f     r102.3<0;1,0>:f                  {Compacted,F@1}
(W)     send.ugm (1|M0)          null     r6      r5:1    a0.0        0x22008504           {ExBSO,A@1,$5} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L3784:
        join (16|M0)                         L3800                                
L3800:
(W)     mov (16|M0)              r5.0<1>:ud    0x0:ud                              {$5.src}
        mov (16|M0)              r5.0<1>:ud    r68.0<1;1,0>:ud                 
(W)     add (8|M0)               r6.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {Compacted,I@1}
(W)     mov (4|M0)               r5.0<1>:ud    r6.4<1;1,0>:ud                   {F@1}
(W)     add (4|M0)               r5.0<1>:f     r6.0<1;1,0>:f     r5.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r5.4<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r5.5<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r6.1<1>:f     r5.4<0;1,0>:f     r5.5<0;1,0>:f    {F@1}
(~f0.0) goto (16|M0)                         L4008                  L4008                
L3936:
(W)     shl (1|M0)               r102.2<1>:d   r102.2<0;1,0>:d   2:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r5.0<1>:f     r6.1<0;1,0>:f                    {Compacted,F@1}
(W)     add (1|M0)               r6.0<1>:ud    r102.2<0;1,0>:d   4:w               {I@2}
(W)     send.ugm (1|M0)          null     r6      r5:1    a0.0        0x22008504           {ExBSO,A@1,$6} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L4008:
        join (16|M0)                         L4024                                
L4024:
(W)     add (1|M0)               r102.2<1>:d   r2.6<0;1,0>:d     2:w              
(W)     cmp (16|M0)   (gt)f0.0   null<1>:d     r2.7<0;1,0>:ud    0x2:uw             
(W)     mul (1|M0)               acc0.0<1>:d   r102.2<0;1,0>:d   r2.0<0;1,0>:uw   {Compacted,I@2}
(W)     mach (1|M0)              r5.0<1>:d     r102.2<0;1,0>:d   r2.0<0;1,0>:d    {Compacted,$6.src}
        cmp (16|M0)   (eq)f1.1   null<1>:w     r4.0<1;1,0>:w     0:w              
(W)     add (1|M0)               r102.2<1>:d   r5.0<0;1,0>:d     r102.1<0;1,0>:d  {I@2}
(W)     mov (16|M0)              r5.0<1>:f     0.0:f                               {Compacted,I@1}
        mov (16|M0)              r5.0<1>:f     r70.0<1;1,0>:f                   {Compacted}
(W)     add (8|M0)               r6.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {Compacted,F@1}
(W)     mov (1|M0)               r102.8<1>:hf  0x1:hf                             
(W)     mov (4|M0)               r5.0<1>:ud    r6.4<1;1,0>:ud                   {F@2}
(W)     add (4|M0)               r5.0<1>:f     r6.0<1;1,0>:f     r5.0<1;1,0>:f    {I@1}
(f1.1)  sel (16|M0)              acc0.0<1>:uw  r102.8<0;1,0>:uw  0x0:uw              {F@2}
(W)     add (1|M0)               r5.4<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r5.5<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r102.3<1>:f   r5.4<0;1,0>:f     r5.5<0;1,0>:f    {F@1}
(f0.0)  sel (16|M0)              acc2.0<1>:uw  r102.8<0;1,0>:uw  0x0:uw             
        and (16|M0)   (ne)f1.1   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(~f1.1) goto (16|M0)                         L4344                  L4344                
L4288:
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r6.0<1>:ud    r102.2<0;1,0>:d   2:w              
(W)     mov (1|M0)               r5.0<1>:f     r102.3<0;1,0>:f                  {Compacted,F@1}
(W)     send.ugm (1|M0)          null     r6      r5:1    a0.0        0x22008504           {ExBSO,A@1,$7} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L4344:
        join (16|M0)                         L4360                                
L4360:
(W)     mov (16|M0)              r5.0<1>:ud    0x0:ud                              {$7.src}
        mov (16|M0)              r5.0<1>:ud    r72.0<1;1,0>:ud                 
(W)     add (8|M0)               r6.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {Compacted,I@1}
(W)     mov (4|M0)               r5.0<1>:ud    r6.4<1;1,0>:ud                   {F@1}
(W)     add (4|M0)               r5.0<1>:f     r6.0<1;1,0>:f     r5.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r5.4<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r5.5<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r6.1<1>:f     r5.4<0;1,0>:f     r5.5<0;1,0>:f    {F@1}
(~f1.1) goto (16|M0)                         L4568                  L4568                
L4496:
(W)     shl (1|M0)               r102.2<1>:d   r102.2<0;1,0>:d   2:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r5.0<1>:f     r6.1<0;1,0>:f                    {Compacted,F@1}
(W)     or (1|M0)                r6.0<1>:ud    r102.2<0;1,0>:d   4:w               {I@2}
(W)     send.ugm (1|M0)          null     r6      r5:1    a0.0        0x22008504           {ExBSO,A@1,$8} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L4568:
        join (16|M0)                         L4584                                
L4584:
(W)     add (1|M0)               r102.2<1>:d   r2.6<0;1,0>:d     3:w              
(W)     cmp (16|M0)   (gt)f1.1   null<1>:d     r2.7<0;1,0>:ud    0x3:uw             
(W)     mul (1|M0)               acc0.0<1>:d   r102.2<0;1,0>:d   r2.0<0;1,0>:uw   {Compacted,I@2}
(W)     mach (1|M0)              r5.0<1>:d     r102.2<0;1,0>:d   r2.0<0;1,0>:d    {Compacted,$8.src}
        cmp (16|M0)   (eq)f1.0   null<1>:w     r4.0<1;1,0>:w     0:w              
(W)     add (1|M0)               r102.2<1>:d   r5.0<0;1,0>:d     r102.1<0;1,0>:d  {I@2}
(W)     mov (16|M0)              r5.0<1>:f     0.0:f                               {Compacted,I@1}
        mov (16|M0)              r5.0<1>:f     r74.0<1;1,0>:f                   {Compacted}
(W)     add (8|M0)               r6.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {Compacted,F@1}
(W)     mov (1|M0)               r102.8<1>:hf  0x1:hf                             
(W)     mov (4|M0)               r5.0<1>:ud    r6.4<1;1,0>:ud                   {F@2}
(W)     add (4|M0)               r5.0<1>:f     r6.0<1;1,0>:f     r5.0<1;1,0>:f    {I@1}
(f1.0)  sel (16|M0)              acc0.0<1>:uw  r102.8<0;1,0>:uw  0x0:uw              {F@2}
(W)     add (1|M0)               r5.4<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r5.5<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r102.3<1>:f   r5.4<0;1,0>:f     r5.5<0;1,0>:f    {F@1}
(f1.1)  sel (16|M0)              acc2.0<1>:uw  r102.8<0;1,0>:uw  0x0:uw             
        and (16|M0)   (ne)f1.0   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(~f1.0) goto (16|M0)                         L4904                  L4904                
L4848:
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r6.0<1>:ud    r102.2<0;1,0>:d   2:w              
(W)     mov (1|M0)               r5.0<1>:f     r102.3<0;1,0>:f                  {Compacted,F@1}
(W)     send.ugm (1|M0)          null     r6      r5:1    a0.0        0x22008504           {ExBSO,A@1,$9} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L4904:
        join (16|M0)                         L4920                                
L4920:
(W)     mov (16|M0)              r5.0<1>:ud    0x0:ud                              {$9.src}
        mov (16|M0)              r5.0<1>:ud    r80.0<1;1,0>:ud                 
(W)     add (8|M0)               r6.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {Compacted,I@1}
(W)     mov (4|M0)               r5.0<1>:ud    r6.4<1;1,0>:ud                   {F@1}
(W)     add (4|M0)               r5.0<1>:f     r6.0<1;1,0>:f     r5.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r5.4<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r5.5<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r6.1<1>:f     r5.4<0;1,0>:f     r5.5<0;1,0>:f    {F@1}
(~f1.0) goto (16|M0)                         L5128                  L5128                
L5056:
(W)     shl (1|M0)               r102.2<1>:d   r102.2<0;1,0>:d   2:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r5.0<1>:f     r6.1<0;1,0>:f                    {Compacted,F@1}
(W)     add (1|M0)               r6.0<1>:ud    r102.2<0;1,0>:d   4:w               {I@2}
(W)     send.ugm (1|M0)          null     r6      r5:1    a0.0        0x22008504           {ExBSO,A@1,$10} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L5128:
        join (16|M0)                         L5144                                
L5144:
(W)     add (1|M0)               r102.2<1>:d   r2.6<0;1,0>:d     4:w              
(W)     cmp (16|M0)   (gt)f1.0   null<1>:d     r2.7<0;1,0>:ud    0x4:uw             
(W)     mul (1|M0)               acc0.0<1>:d   r102.2<0;1,0>:d   r2.0<0;1,0>:uw   {Compacted,I@2}
(W)     mach (1|M0)              r5.0<1>:d     r102.2<0;1,0>:d   r2.0<0;1,0>:d    {Compacted,$10.src}
        cmp (16|M0)   (eq)f0.1   null<1>:w     r4.0<1;1,0>:w     0:w              
(W)     add (1|M0)               r102.2<1>:d   r5.0<0;1,0>:d     r102.1<0;1,0>:d  {I@2}
(W)     mov (16|M0)              r5.0<1>:f     0.0:f                               {Compacted,I@1}
        mov (16|M0)              r5.0<1>:f     r76.0<1;1,0>:f                   {Compacted}
(W)     add (8|M0)               r6.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {Compacted,F@1}
(W)     mov (1|M0)               r102.8<1>:hf  0x1:hf                             
(W)     mov (4|M0)               r5.0<1>:ud    r6.4<1;1,0>:ud                   {F@2}
(W)     add (4|M0)               r5.0<1>:f     r6.0<1;1,0>:f     r5.0<1;1,0>:f    {I@1}
(f0.1)  sel (16|M0)              acc0.0<1>:uw  r102.8<0;1,0>:uw  0x0:uw              {F@2}
(W)     add (1|M0)               r5.4<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r5.5<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r102.3<1>:f   r5.4<0;1,0>:f     r5.5<0;1,0>:f    {F@1}
(f1.0)  sel (16|M0)              acc2.0<1>:uw  r102.8<0;1,0>:uw  0x0:uw             
        and (16|M0)   (ne)f0.1   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(~f0.1) goto (16|M0)                         L5464                  L5464                
L5408:
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r6.0<1>:ud    r102.2<0;1,0>:d   2:w              
(W)     mov (1|M0)               r5.0<1>:f     r102.3<0;1,0>:f                  {Compacted,F@1}
(W)     send.ugm (1|M0)          null     r6      r5:1    a0.0        0x22008504           {ExBSO,A@1,$11} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L5464:
        join (16|M0)                         L5480                                
L5480:
(W)     mov (16|M0)              r5.0<1>:ud    0x0:ud                              {$11.src}
        mov (16|M0)              r5.0<1>:ud    r78.0<1;1,0>:ud                 
(W)     add (8|M0)               r6.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {Compacted,I@1}
(W)     mov (4|M0)               r5.0<1>:ud    r6.4<1;1,0>:ud                   {F@1}
(W)     add (4|M0)               r5.0<1>:f     r6.0<1;1,0>:f     r5.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r5.4<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r5.5<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r6.1<1>:f     r5.4<0;1,0>:f     r5.5<0;1,0>:f    {F@1}
(~f0.1) goto (16|M0)                         L5688                  L5688                
L5616:
(W)     shl (1|M0)               r102.2<1>:d   r102.2<0;1,0>:d   2:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r5.0<1>:f     r6.1<0;1,0>:f                    {Compacted,F@1}
(W)     or (1|M0)                r6.0<1>:ud    r102.2<0;1,0>:d   4:w               {I@2}
(W)     send.ugm (1|M0)          null     r6      r5:1    a0.0        0x22008504           {ExBSO,A@1,$12} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L5688:
        join (16|M0)                         L5704                                
L5704:
(W)     add (1|M0)               r102.2<1>:d   r2.6<0;1,0>:d     5:w              
(W)     cmp (16|M0)   (gt)f0.1   null<1>:d     r2.7<0;1,0>:ud    0x5:uw             
(W)     mul (1|M0)               acc0.0<1>:d   r102.2<0;1,0>:d   r2.0<0;1,0>:uw   {Compacted,I@2}
(W)     mach (1|M0)              r5.0<1>:d     r102.2<0;1,0>:d   r2.0<0;1,0>:d    {Compacted,$12.src}
        cmp (16|M0)   (eq)f0.0   null<1>:w     r4.0<1;1,0>:w     0:w              
(W)     add (1|M0)               r102.2<1>:d   r5.0<0;1,0>:d     r102.1<0;1,0>:d  {I@2}
(W)     mov (16|M0)              r5.0<1>:f     0.0:f                               {Compacted,I@1}
        mov (16|M0)              r5.0<1>:f     r94.0<1;1,0>:f                   {Compacted}
(W)     add (8|M0)               r6.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {Compacted,F@1}
(W)     mov (1|M0)               r102.8<1>:hf  0x1:hf                             
(W)     mov (4|M0)               r5.0<1>:ud    r6.4<1;1,0>:ud                   {F@2}
(W)     add (4|M0)               r5.0<1>:f     r6.0<1;1,0>:f     r5.0<1;1,0>:f    {I@1}
(f0.0)  sel (16|M0)              acc0.0<1>:uw  r102.8<0;1,0>:uw  0x0:uw              {F@2}
(W)     add (1|M0)               r5.4<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r5.5<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r102.3<1>:f   r5.4<0;1,0>:f     r5.5<0;1,0>:f    {F@1}
(f0.1)  sel (16|M0)              acc2.0<1>:uw  r102.8<0;1,0>:uw  0x0:uw             
        and (16|M0)   (ne)f0.0   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(~f0.0) goto (16|M0)                         L6024                  L6024                
L5968:
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r6.0<1>:ud    r102.2<0;1,0>:d   2:w              
(W)     mov (1|M0)               r5.0<1>:f     r102.3<0;1,0>:f                  {Compacted,F@1}
(W)     send.ugm (1|M0)          null     r6      r5:1    a0.0        0x22008504           {ExBSO,A@1,$13} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L6024:
        join (16|M0)                         L6040                                
L6040:
(W)     mov (16|M0)              r5.0<1>:ud    0x0:ud                              {$13.src}
        mov (16|M0)              r5.0<1>:ud    r96.0<1;1,0>:ud                 
(W)     add (8|M0)               r6.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {Compacted,I@1}
(W)     mov (4|M0)               r5.0<1>:ud    r6.4<1;1,0>:ud                   {F@1}
(W)     add (4|M0)               r5.0<1>:f     r6.0<1;1,0>:f     r5.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r5.4<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r5.5<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r6.1<1>:f     r5.4<0;1,0>:f     r5.5<0;1,0>:f    {F@1}
(~f0.0) goto (16|M0)                         L6248                  L6248                
L6176:
(W)     shl (1|M0)               r102.2<1>:d   r102.2<0;1,0>:d   2:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r5.0<1>:f     r6.1<0;1,0>:f                    {Compacted,F@1}
(W)     add (1|M0)               r6.0<1>:ud    r102.2<0;1,0>:d   4:w               {I@2}
(W)     send.ugm (1|M0)          null     r6      r5:1    a0.0        0x22008504           {ExBSO,A@1,$14} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L6248:
        join (16|M0)                         L6264                                
L6264:
(W)     add (1|M0)               r102.2<1>:d   r2.6<0;1,0>:d     6:w              
(W)     cmp (16|M0)   (gt)f0.0   null<1>:d     r2.7<0;1,0>:ud    0x6:uw             
(W)     mul (1|M0)               acc0.0<1>:d   r102.2<0;1,0>:d   r2.0<0;1,0>:uw   {Compacted,I@2}
(W)     mach (1|M0)              r5.0<1>:d     r102.2<0;1,0>:d   r2.0<0;1,0>:d    {Compacted,$14.src}
        cmp (16|M0)   (eq)f1.1   null<1>:w     r4.0<1;1,0>:w     0:w              
(W)     add (1|M0)               r102.2<1>:d   r5.0<0;1,0>:d     r102.1<0;1,0>:d  {I@2}
(W)     mov (16|M0)              r5.0<1>:f     0.0:f                               {Compacted,I@1}
        mov (16|M0)              r5.0<1>:f     r98.0<1;1,0>:f                   {Compacted}
(W)     add (8|M0)               r6.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {Compacted,F@1}
(W)     mov (1|M0)               r102.8<1>:hf  0x1:hf                             
(W)     mov (4|M0)               r5.0<1>:ud    r6.4<1;1,0>:ud                   {F@2}
(W)     add (4|M0)               r5.0<1>:f     r6.0<1;1,0>:f     r5.0<1;1,0>:f    {I@1}
(f1.1)  sel (16|M0)              acc0.0<1>:uw  r102.8<0;1,0>:uw  0x0:uw              {F@2}
(W)     add (1|M0)               r5.4<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r5.5<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r102.3<1>:f   r5.4<0;1,0>:f     r5.5<0;1,0>:f    {F@1}
(f0.0)  sel (16|M0)              acc2.0<1>:uw  r102.8<0;1,0>:uw  0x0:uw             
        and (16|M0)   (ne)f1.1   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(~f1.1) goto (16|M0)                         L6584                  L6584                
L6528:
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r6.0<1>:ud    r102.2<0;1,0>:d   2:w              
(W)     mov (1|M0)               r5.0<1>:f     r102.3<0;1,0>:f                  {Compacted,F@1}
(W)     send.ugm (1|M0)          null     r6      r5:1    a0.0        0x22008504           {ExBSO,A@1,$15} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L6584:
        join (16|M0)                         L6600                                
L6600:
(W)     mov (16|M0)              r5.0<1>:ud    0x0:ud                              {$15.src}
        mov (16|M0)              r5.0<1>:ud    r100.0<1;1,0>:ud                
(W)     add (8|M0)               r6.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {Compacted,I@1}
(W)     mov (4|M0)               r5.0<1>:ud    r6.4<1;1,0>:ud                   {F@1}
(W)     add (4|M0)               r5.0<1>:f     r6.0<1;1,0>:f     r5.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r5.4<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r5.5<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r6.1<1>:f     r5.4<0;1,0>:f     r5.5<0;1,0>:f    {F@1}
(~f1.1) goto (16|M0)                         L6808                  L6808                
L6736:
(W)     shl (1|M0)               r102.2<1>:d   r102.2<0;1,0>:d   2:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r5.0<1>:f     r6.1<0;1,0>:f                    {Compacted,F@1}
(W)     or (1|M0)                r6.0<1>:ud    r102.2<0;1,0>:d   4:w               {I@2}
(W)     send.ugm (1|M0)          null     r6      r5:1    a0.0        0x22008504           {ExBSO,A@1,$0} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L6808:
        join (16|M0)                         L6824                                
L6824:
(W)     add (1|M0)               r102.2<1>:d   r2.6<0;1,0>:d     7:w              
(W)     cmp (16|M0)   (gt)f1.1   null<1>:d     r2.7<0;1,0>:ud    0x7:uw             
(W)     mul (1|M0)               acc0.0<1>:d   r102.2<0;1,0>:d   r2.0<0;1,0>:uw   {Compacted,I@2}
(W)     mach (1|M0)              r5.0<1>:d     r102.2<0;1,0>:d   r2.0<0;1,0>:d    {Compacted,$0.src}
        cmp (16|M0)   (eq)f1.0   null<1>:w     r4.0<1;1,0>:w     0:w              
(W)     add (1|M0)               r7.0<1>:d     r5.0<0;1,0>:d     r102.1<0;1,0>:d  {Compacted,I@2}
(W)     mov (16|M0)              r5.0<1>:f     0.0:f                               {Compacted,I@1}
        mov (16|M0)              r5.0<1>:f     r104.0<1;1,0>:f                  {Compacted}
(W)     add (8|M0)               r6.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {Compacted,F@1}
(W)     mov (1|M0)               r2.0<1>:hf    0x1:hf                             
(W)     mov (4|M0)               r5.0<1>:ud    r6.4<1;1,0>:ud                   {F@2}
(f1.1)  sel (16|M0)              acc0.0<1>:uw  r2.0<0;1,0>:uw    0x0:uw              {F@1}
(W)     add (4|M0)               r5.0<1>:f     r6.0<1;1,0>:f     r5.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r5.4<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r5.5<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r7.1<1>:f     r5.4<0;1,0>:f     r5.5<0;1,0>:f    {F@1}
(f1.0)  sel (16|M0)              acc2.0<1>:uw  r2.0<0;1,0>:uw    0x0:uw             
        and (16|M0)   (ne)f1.0   null<1>:uw    acc2.0<1;1,0>:uw  acc0.0<1;1,0>:uw
(~f1.0) goto (16|M0)                         L7136                  L7136                
L7080:
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r4.0<1>:ud    r7.0<0;1,0>:d     2:w              
(W)     mov (1|M0)               r2.0<1>:f     r7.1<0;1,0>:f                    {Compacted,A@1}
(W)     send.ugm (1|M0)          null     r4      r2:1    a0.0        0x22008504           {ExBSO,A@1,$1} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L7136:
        join (16|M0)                         L7152                                
L7152:
(W)     mov (16|M0)              r4.0<1>:ud    0x0:ud                              {$1.src}
        mov (16|M0)              r4.0<1>:ud    r106.0<1;1,0>:ud                
(W)     add (8|M0)               r4.0<1>:f     r4.0<1;1,0>:f     r5.0<1;1,0>:f    {Compacted,I@1}
(W)     mov (4|M0)               r2.0<1>:ud    r4.4<1;1,0>:ud                   {F@1}
(W)     add (4|M0)               r2.0<1>:f     r4.0<1;1,0>:f     r2.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.5<1>:f     r2.0<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.6<1>:f     r2.1<0;1,0>:f     r2.3<0;1,0>:f   
(W)     add (1|M0)               r2.1<1>:f     r2.5<0;1,0>:f     r2.6<0;1,0>:f    {F@1}
(~f1.0) goto (16|M0)                         L7352                  L7352                
L7288:
(W)     shl (1|M0)               r2.0<1>:d     r7.0<0;1,0>:d     2:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r4.0<1>:ud    r2.0<0;1,0>:d     4:w               {I@2}
(W)     mov (1|M0)               r2.0<1>:f     r2.1<0;1,0>:f                    {Compacted,A@1}
(W)     send.ugm (1|M0)          null     r4      r2:1    a0.0        0x22008504           {ExBSO,A@1,$2} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L7352:
        join (16|M0)                         L7368                                
L7368:
(W)     mov (8|M0)               r112.0<1>:f   r3.0<1;1,0>:f                    {Compacted}
(W)     send.gtwy (1|M0)         null     r112    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L7392:
(W)     mov (16|M0)              null<1>:ud    0x72CA09DE:ud                             
(W)     mov (16|M0)              null<1>:ud    0x50105C72:ud                             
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
