L0:
(W)     mov (8|M0)               r255.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r255.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r255.2<1>:ud  r255.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r255    null:0  0x0            0x022843FD           {A@1,$0} // wr:1h+0, rd:2; oword aligned block read x4
(W)     add (1|M0)               r255.2<1>:ud  r255.2<0;1,0>:ud  0x40:uw              {$0.src}
(W)     send.dc0 (8|M0)          r4       r255    null:0  0x0            0x021842FD           {A@1,$1} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r101.0<1>:ud  r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     mul (1|M0)               acc0.0<1>:ud  r101.6<0;1,0>:ud  r2.12<0;1,0>:uw  {A@1}
(W)     mov (1|M0)               a0.0<1>:ud    r3.7<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r3.4<0;1,0>:d     0:w              
(W)     mach (1|M0)              r6.0<1>:ud    r101.6<0;1,0>:ud  r2.6<0;1,0>:ud   {AccWrEn}
(W)     mov (8|M0)               r7.0<1>:w     0x76543210:v                              
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$1.dst}
(W)     mov (1|M0)               r4.1<1>:d     r6.0<0;1,0>:d                    {I@3}
(W)     add (1|M0)               r4.1<1>:d     r5.0<0;1,0>:d     r101.1<0;1,0>:d  {I@2}
(W)     shl (1|M0)               r4.1<1>:d     r4.1<0;1,0>:d     11:w               {Compacted,I@1}
(W)     add (1|M0)               r5.0<1>:d     r3.5<0;1,0>:d     r4.1<0;1,0>:d    {I@1}
(W)     send.ugm (1|M0)          r217     r5      null:0  a0.0        0x2240E500           {ExBSO,A@1,$2} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     add (1|M0)               r5.0<1>:ud    r5.0<0;1,0>:ud    0x80:uw              {$2.src}
(W)     send.ugm (1|M0)          r221     r5      null:0  a0.0        0x2240E500           {ExBSO,A@1,$3} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     add3 (1|M0)              r5.0<1>:d     r3.5<0;0>:d       r4.1<0;0>:d       256:w               {$3.src}
(W)     send.ugm (1|M0)          r209     r5      null:0  a0.0        0x2240E500           {ExBSO,A@1,$4} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     add (1|M0)               r5.0<1>:ud    r5.0<0;1,0>:ud    0x80:uw              {$4.src}
(W)     send.ugm (1|M0)          r213     r5      null:0  a0.0        0x2240E500           {ExBSO,A@1,$5} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     add3 (1|M0)              r5.0<1>:d     r3.5<0;0>:d       r4.1<0;0>:d       512:w               {$5.src}
(W)     send.ugm (1|M0)          r201     r5      null:0  a0.0        0x2240E500           {ExBSO,A@1,$6} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     add (1|M0)               r5.0<1>:ud    r5.0<0;1,0>:ud    0x80:uw              {$6.src}
(W)     send.ugm (1|M0)          r205     r5      null:0  a0.0        0x2240E500           {ExBSO,A@1,$7} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     add3 (1|M0)              r5.0<1>:d     r3.5<0;0>:d       r4.1<0;0>:d       768:w               {$7.src}
(W)     send.ugm (1|M0)          r193     r5      null:0  a0.0        0x2240E500           {ExBSO,A@1,$8} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     add (1|M0)               r5.0<1>:ud    r5.0<0;1,0>:ud    0x80:uw              {$8.src}
(W)     send.ugm (1|M0)          r197     r5      null:0  a0.0        0x2240E500           {ExBSO,A@1,$9} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     add3 (1|M0)              r5.0<1>:d     r3.5<0;0>:d       r4.1<0;0>:d       1024:w               {$9.src}
(W)     send.ugm (1|M0)          r185     r5      null:0  a0.0        0x2240E500           {ExBSO,A@1,$10} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     add (1|M0)               r5.0<1>:ud    r5.0<0;1,0>:ud    0x80:uw              {$10.src}
(W)     send.ugm (1|M0)          r189     r5      null:0  a0.0        0x2240E500           {ExBSO,A@1,$11} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     add3 (1|M0)              r5.0<1>:d     r3.5<0;0>:d       r4.1<0;0>:d       1280:w               {$11.src}
(W)     send.ugm (1|M0)          r177     r5      null:0  a0.0        0x2240E500           {ExBSO,A@1,$12} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     add (1|M0)               r5.0<1>:ud    r5.0<0;1,0>:ud    0x80:uw              {$12.src}
(W)     send.ugm (1|M0)          r181     r5      null:0  a0.0        0x2240E500           {ExBSO,A@1,$13} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     add3 (1|M0)              r5.0<1>:d     r3.5<0;0>:d       r4.1<0;0>:d       1536:w               {$13.src}
(W)     send.ugm (1|M0)          r169     r5      null:0  a0.0        0x2240E500           {ExBSO,A@1,$14} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     add (1|M0)               r5.0<1>:ud    r5.0<0;1,0>:ud    0x80:uw              {$14.src}
(W)     send.ugm (1|M0)          r173     r5      null:0  a0.0        0x2240E500           {ExBSO,A@1,$15} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     add3 (1|M0)              r5.0<1>:d     r3.5<0;0>:d       r4.1<0;0>:d       1792:w               {$15.src}
(W)     send.ugm (1|M0)          r161     r5      null:0  a0.0        0x2240E500           {ExBSO,A@1,$0} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     add (1|M0)               r5.0<1>:ud    r5.0<0;1,0>:ud    0x80:uw              {$0.src}
(W)     send.ugm (1|M0)          r165     r5      null:0  a0.0        0x2240E500           {ExBSO,A@1,$1} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(~f0.0) goto (8|M0)                          L840                  L840                
L808:
(W)     mov (1|M0)               r226.5<1>:d   -1:w                              
        goto (8|M0)                          L840                  L1280                
L840:
        join (8|M0)                          L1280                                
L856:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r4.1<1>:f     r3.4<0;1,0>:ud                   {A@1}
(W)     mov (1|M0)               r3.7<1>:f     r101.6<0;1,0>:ud                
(W)     mov (1|M0)               r3.5<1>:ud    r4.1<0;1,0>:f                    {F@2}
(W)     math.inv (1|M0)          r4.2<1>:f     r4.1<0;1,0>:f                    {$2}
(W)     add (1|M0)               r226.0<1>:d   r3.4<0;1,0>:d     -r3.5<0;1,0>:d   {I@1}
(W)     mov (1|M0)               r3.5<1>:f     0xB4C00000:f                               {Compacted,I@1}
(W)     mov (1|M0)               r4.4<1>:f     r226.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     mad (1|M0)               r4.6<1>:f     r4.2<0;0>:f       r3.5<0;0>:f       r4.2<0>:f        {F@2}
(W)     mov (1|M0)               r3.5<1>:ud    r3.7<0;1,0>:f                    {F@1}
(W)     mul (1|M0)               r4.2<1>:f     r3.7<0;1,0>:f     r4.6<0;1,0>:f   
(W)     add (1|M0)               r226.1<1>:d   r101.6<0;1,0>:d   -r3.5<0;1,0>:d   {I@1}
(W)     mov (1|M0)               r4.2<1>:ud    r4.2<0;1,0>:f                    {F@1}
(W)     mov (1|M0)               r4.5<1>:f     r226.1<0;1,0>:ud                 {I@2}
(W)     mov (1|M0)               r4.3<1>:f     r4.2<0;1,0>:ud                   {I@1}
(W)     mad (1|M0)               r3.7<1>:f     r3.7<0;0>:f       r4.3<0;0>:f       -r4.1<0>:f       {F@1}
(W)     mad (1|M0)               r3.5<1>:f     r4.5<0;0>:f       r4.3<0;0>:f       -r4.4<0>:f      
(W)     add (1|M0)               r3.5<1>:f     r3.7<0;1,0>:f     r3.5<0;1,0>:f    {F@1}
(W)     mul (1|M0)               r3.5<1>:f     r4.6<0;1,0>:f     r3.5<0;1,0>:f    {F@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r3.7<1>:ud    r3.5<0;1,0>:f                    {A@1}
(W)     add (1|M0)               r3.5<1>:d     r3.7<0;1,0>:d     r4.2<0;1,0>:d    {I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r3.5<0;1,0>:d     r3.8<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r226.0<1>:d   r3.5<0;1,0>:d     r3.4<0;1,0>:d   
(W)     add (1|M0)               r3.5<1>:d     r101.6<0;1,0>:d   -r226.0<0;1,0>:d {I@1}
(W)     cmp (1|M0)    (ge)f1.0   r3.4<1>:ud    r3.5<0;1,0>:ud    r3.4<0;1,0>:ud   {I@1}
(W)     add3 (1|M0)              r226.5<1>:d   r3.7<0;0>:d       r4.2<0;0>:d       -r3.4<0>:d       {I@1}
L1280:
        join (8|M0)                          L1296                                
L1296:
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r3.3<0;1,0>:d     0:w              
(W)     shl (1|M0)               r3.4<1>:d     r101.1<0;1,0>:d   3:w              
        mov (8|M0)               r143.0<1>:ud  0x0:ud                             
        mov (8|M0)               r144.0<1>:ud  0x0:ud                             
        mov (8|M0)               r145.0<1>:ud  0x0:ud                             
        mov (8|M0)               r146.0<1>:ud  0x0:ud                             
        mov (8|M0)               r147.0<1>:ud  0x0:ud                             
        mov (8|M0)               r148.0<1>:ud  0x0:ud                             
        mov (8|M0)               r149.0<1>:ud  0x0:ud                             
        mov (8|M0)               r150.0<1>:ud  0x0:ud                             
        mov (8|M0)               r135.0<1>:ud  0x0:ud                             
        mov (8|M0)               r136.0<1>:ud  0x0:ud                             
        mov (8|M0)               r137.0<1>:ud  0x0:ud                             
        mov (8|M0)               r138.0<1>:ud  0x0:ud                             
        mov (8|M0)               r139.0<1>:ud  0x0:ud                             
        mov (8|M0)               r140.0<1>:ud  0x0:ud                             
        mov (8|M0)               r141.0<1>:ud  0x0:ud                             
        mov (8|M0)               r142.0<1>:ud  0x0:ud                             
        mov (8|M0)               r127.0<1>:ud  0x0:ud                             
        mov (8|M0)               r128.0<1>:ud  0x0:ud                             
        mov (8|M0)               r129.0<1>:ud  0x0:ud                             
        mov (8|M0)               r130.0<1>:ud  0x0:ud                             
        mov (8|M0)               r131.0<1>:ud  0x0:ud                             
        mov (8|M0)               r132.0<1>:ud  0x0:ud                             
        mov (8|M0)               r133.0<1>:ud  0x0:ud                             
        mov (8|M0)               r134.0<1>:ud  0x0:ud                             
        mov (8|M0)               r118.0<1>:ud  0x0:ud                             
        mov (8|M0)               r119.0<1>:ud  0x0:ud                             
        mov (8|M0)               r120.0<1>:ud  0x0:ud                             
        mov (8|M0)               r121.0<1>:ud  0x0:ud                             
        mov (8|M0)               r122.0<1>:ud  0x0:ud                             
        mov (8|M0)               r123.0<1>:ud  0x0:ud                             
        mov (8|M0)               r124.0<1>:ud  0x0:ud                             
        mov (8|M0)               r125.0<1>:ud  0x0:ud                             
        mov (8|M0)               r110.0<1>:ud  0x0:ud                             
        mov (8|M0)               r111.0<1>:ud  0x0:ud                             
        mov (8|M0)               r112.0<1>:ud  0x0:ud                             
        mov (8|M0)               r113.0<1>:ud  0x0:ud                             
        mov (8|M0)               r114.0<1>:ud  0x0:ud                             
        mov (8|M0)               r115.0<1>:ud  0x0:ud                             
        mov (8|M0)               r116.0<1>:ud  0x0:ud                             
        mov (8|M0)               r117.0<1>:ud  0x0:ud                             
        mov (8|M0)               r102.0<1>:ud  0x0:ud                             
        mov (8|M0)               r103.0<1>:ud  0x0:ud                             
        mov (8|M0)               r104.0<1>:ud  0x0:ud                             
        mov (8|M0)               r105.0<1>:ud  0x0:ud                             
        mov (8|M0)               r106.0<1>:ud  0x0:ud                             
        mov (8|M0)               r107.0<1>:ud  0x0:ud                             
        mov (8|M0)               r108.0<1>:ud  0x0:ud                             
        mov (8|M0)               r109.0<1>:ud  0x0:ud                             
        mov (8|M0)               r93.0<1>:ud   0x0:ud                             
        mov (8|M0)               r94.0<1>:ud   0x0:ud                             
        mov (8|M0)               r95.0<1>:ud   0x0:ud                             
        mov (8|M0)               r96.0<1>:ud   0x0:ud                             
        mov (8|M0)               r97.0<1>:ud   0x0:ud                             
        mov (8|M0)               r98.0<1>:ud   0x0:ud                             
        mov (8|M0)               r99.0<1>:ud   0x0:ud                             
        mov (8|M0)               r100.0<1>:ud  0x0:ud                             
        mov (8|M0)               r77.0<1>:ud   0x0:ud                             
        mov (8|M0)               r78.0<1>:ud   0x0:ud                             
        mov (8|M0)               r79.0<1>:ud   0x0:ud                             
        mov (8|M0)               r80.0<1>:ud   0x0:ud                             
        mov (8|M0)               r81.0<1>:ud   0x0:ud                             
        mov (8|M0)               r82.0<1>:ud   0x0:ud                             
        mov (8|M0)               r83.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r84.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r69.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r70.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r71.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r72.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r73.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r74.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r75.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r76.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r61.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r62.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r63.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r64.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r65.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r66.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r67.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r68.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r53.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r54.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r55.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r56.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r57.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r58.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r59.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r60.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r45.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r46.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r47.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r48.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r49.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r50.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r51.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r52.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r37.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r38.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r39.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r40.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r41.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r42.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r43.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r44.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r29.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r30.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r31.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r32.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r33.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r34.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r35.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r36.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r21.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r22.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r23.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r24.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r25.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r26.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r27.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r28.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r13.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r14.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r15.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r16.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r17.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r18.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r19.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r20.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r243.0<1>:d   0:w                              
        mov (8|M0)               r242.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r225.0<1>:f   -1e+30:f                              
        add (8|M0)               r152.0<1>:d   r3.4<0;1,0>:d     r7.0<1;1,0>:uw  
(W)     mov (1|M0)               r226.8<1>:uw  f1.1<0;1,0>:uw                  
L2920:
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r243.0<0;1,0>:d   0:w               {I@3}
(W)     mov (1|M0)               r3.5<1>:d     r1.2<0;1,0>:d                   
(W)     mov (1|M0)               r4.1<1>:d     r1.3<0;1,0>:d                   
(W)     mov (1|M0)               r3.4<1>:d     r1.6<0;1,0>:d                   
(W)     mov (1|M0)               r3.7<1>:f     r1.7<0;1,0>:f                   
(W)     mov (1|M0)               r4.3<1>:d     r1.4<0;1,0>:d                   
(W)     mov (1|M0)               r4.5<1>:f     r1.5<0;1,0>:f                   
(W)     mov (1|M0)               r4.2<1>:d     r2.0<0;1,0>:d                   
(W&f1.0) sel (1|M0)              r3.3<1>:d     r2.7<0;1,0>:d     r3.1<0;1,0>:d   
(W)     mov (1|M0)               r4.4<1>:d     r2.1<0;1,0>:d                   
(W)     mov (1|M0)               r243.2<1>:uw  f1.0<0;1,0>:uw                   {Compacted}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r3.3<0;1,0>:d     0:w               {I@3}
(f1.1)  goto (8|M0)                          L16048                  L16048                
L3120:
(W)     mov (1|M0)               f0.0<1>:uw    r243.2<0;1,0>:uw                 {I@3}
(W)     mov (1|M0)               f1.0<1>:uw    r243.2<0;1,0>:uw                
(W&f0.0) sel (1|M0)              r226.3<1>:d   r3.5<0;1,0>:d     r3.4<0;1,0>:d   
(W&f0.0) sel (1|M0)              r3.4<1>:d     r3.0<0;1,0>:d     r3.2<0;1,0>:d   
(W&f1.0) sel (1|M0)              r4.7<1>:d     r4.5<0;1,0>:d     r4.4<0;1,0>:d    {F@1}
(W&f0.0) sel (1|M0)              r226.2<1>:d   r4.1<0;1,0>:d     r3.7<0;1,0>:d   
(W&f1.0) sel (1|M0)              r226.1<1>:d   r4.3<0;1,0>:d     r4.2<0;1,0>:d   
(W)     mov (1|M0)               r4.1<1>:f     0xBF317200:f                               {I@2}
(W)     mul (1|M0)               acc0.0<1>:ud  r226.5<0;1,0>:ud  r3.8<0;1,0>:uw  
(W)     mov (1|M0)               r4.2<1>:f     0xB5BFBE8E:f                               {I@2}
(W)     mach (1|M0)              r6.0<1>:ud    r226.5<0;1,0>:ud  r3.4<0;1,0>:ud   {AccWrEn,$3.src}
(W)     shr (1|M0)               r3.4<1>:ud    r3.4<0;1,0>:ud    1:w              
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$1.src}
(W)     mul (1|M0)               acc0.0<1>:ud  r226.5<0;1,0>:ud  r3.8<0;1,0>:uw   {I@2}
(W)     mov (1|M0)               r4.5<1>:d     r6.0<0;1,0>:d                   
(W)     mach (1|M0)              r6.0<1>:ud    r226.5<0;1,0>:ud  r3.4<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r4.6<1>:ud    r5.0<0;1,0>:ud                   {I@4}
(W)     mov (2|M0)               r3.4<1>:d     0:w                              
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r4.3<1>:d     r6.0<0;1,0>:d                    {I@4}
(W)     mov (1|M0)               r4.4<1>:ud    r5.0<0;1,0>:ud                   {I@2}
L3440:
(W)     shl (1|M0)               r3.7<1>:d     r3.5<0;1,0>:d     1:w              
(W)     mov (1|M0)               f1.1<1>:uw    r226.8<0;1,0>:uw                
(W)     or (1|M0)                r126.7<1>:d   r3.4<0;1,0>:d     1:w              
(W)     or (1|M0)                r126.6<1>:d   r3.4<0;1,0>:d     2:w              
(W)     or (1|M0)                r126.5<1>:d   r3.4<0;1,0>:d     3:w              
        sync.nop                             null                             {Compacted,$3.src}
(W)     addc (1|M0)              r5.0<1>:ud    r4.6<0;1,0>:ud    r3.7<0;1,0>:ud   {AccWrEn,I@5}
(W)     or (1|M0)                r126.4<1>:d   r3.4<0;1,0>:d     4:w              
(W)     or (1|M0)                r126.1<1>:d   r3.4<0;1,0>:d     7:w              
(W)     mov (1|M0)               r226.0<1>:ud  acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.1<1>:d     r5.0<0;1,0>:d     11:w               {Compacted,I@4}
(W)     add (1|M0)               r3.7<1>:ud    r226.0<0;1,0>:ud  r4.5<0;1,0>:ud   {I@2}
(W)     shr (1|M0)               r226.0<1>:ud  r5.0<0;1,0>:ud    21:w              
(W)     addc (1|M0)              r126.0<1>:ud  r5.1<0;1,0>:ud    r226.3<0;1,0>:ud {AccWrEn,I@3}
(W)     shl (1|M0)               r3.7<1>:d     r3.7<0;1,0>:d     11:w               {I@3}
(W)     mov (1|M0)               r126.2<2>:d   r126.0<0;1,0>:d                  {I@2}
(W)     or (1|M0)                r3.7<1>:d     r3.7<0;1,0>:d     r226.0<0;1,0>:d  {I@2}
(W)     mov (1|M0)               r226.0<1>:ud  acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r3.7<1>:ud    r226.0<0;0>:ud    r3.7<0;0>:ud      r226.2<0>:ud     {I@1}
(W)     mov (1|M0)               r126.3<2>:d   r3.7<0;1,0>:d                    {I@1}
(W)     mov (2|M0)               r85.0<1>:ud   r126.2<1;1,0>:ud                 {I@1}
(W)     addc (1|M0)              r86.0<1>:ud   r85.0<0;1,0>:ud   0x80:ud              {AccWrEn,I@1}
(W)     send.ugm (1|M0)          r5       r85     null:0  0x0            0x0240E580           {$5} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     add (1|M0)               r226.0<1>:ud  acc0.0<0;1,0>:ud  r85.1<0;1,0>:ud 
        sync.nop                             null                             {Compacted,$5.src}
(W)     mov (1|M0)               r85.0<1>:f    r86.0<0;1,0>:f                   {Compacted,I@2}
(W)     mov (1|M0)               r85.1<1>:ud   r226.0<0;1,0>:ud                 {I@1}
(W)     send.ugm (1|M0)          r9       r85     null:0  0x0            0x0240E580           {A@1,$7} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     addc (1|M0)              r85.0<1>:ud   r126.0<0;1,0>:ud  0x100:ud              {AccWrEn,$7.src}
(W)     mov (1|M0)               r226.0<1>:ud  acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r126.2<2>:d   r85.0<0;1,0>:d                   {I@2}
(W)     add (1|M0)               r126.3<2>:ud  r226.0<0;1,0>:ud  r3.7<0;1,0>:ud   {I@2}
(W)     mov (2|M0)               r151.0<1>:ud  r126.2<1;1,0>:ud                 {I@1}
(W)     addc (1|M0)              r153.0<1>:ud  r151.0<0;1,0>:ud  0x80:ud              {AccWrEn,I@1}
(W)     send.ugm (1|M0)          r85      r151    null:0  0x0            0x0240E580           {$12} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     add (1|M0)               r226.0<1>:ud  acc0.0<0;1,0>:ud  r151.1<0;1,0>:ud
        sync.nop                             null                             {Compacted,$12.src}
(W)     mov (1|M0)               r151.0<1>:f   r153.0<0;1,0>:f                  {Compacted,I@2}
(W)     mov (1|M0)               r151.1<1>:ud  r226.0<0;1,0>:ud                 {I@1}
(W)     send.ugm (1|M0)          r89      r151    null:0  0x0            0x0240E580           {A@1,$8} // wr:1+0, rd:4; load.ugm.d32x32t.a64
        sync.allwr                           ($2,$3,$7)                
        dpas.8x8 (8|M0)          r5:f          null:f            r217:hf           r5.0:hf          {$5}
        sync.allwr                           ($4,$5,$8)                
        dpas.8x8 (8|M0)          r5:f          r5:f              r209:hf           r85.0:hf         {$12}
(W)     addc (1|M0)              r85.0<1>:ud   r126.0<0;1,0>:ud  0x200:ud              {AccWrEn,$12.src}
(W)     mov (1|M0)               r226.0<1>:ud  acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r126.2<2>:d   r85.0<0;1,0>:d                   {I@2}
(W)     add (1|M0)               r126.3<2>:ud  r226.0<0;1,0>:ud  r3.7<0;1,0>:ud   {I@2}
(W)     mov (2|M0)               r151.0<1>:ud  r126.2<1;1,0>:ud                 {I@1}
(W)     addc (1|M0)              r153.0<1>:ud  r151.0<0;1,0>:ud  0x80:ud              {AccWrEn,I@1}
(W)     send.ugm (1|M0)          r85      r151    null:0  0x0            0x0240E580           {$14} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     add (1|M0)               r226.0<1>:ud  acc0.0<0;1,0>:ud  r151.1<0;1,0>:ud
        sync.nop                             null                             {Compacted,$14.src}
(W)     mov (1|M0)               r151.0<1>:f   r153.0<0;1,0>:f                  {Compacted,I@2}
(W)     mov (1|M0)               r151.1<1>:ud  r226.0<0;1,0>:ud                 {I@1}
(W)     send.ugm (1|M0)          r89      r151    null:0  0x0            0x0240E580           {A@1,$13} // wr:1+0, rd:4; load.ugm.d32x32t.a64
        sync.allwr                           ($6,$13,$14)                
        dpas.8x8 (8|M0)          r5:f          r5:f              r201:hf           r85.0:hf         {$12}
(W)     addc (1|M0)              r85.0<1>:ud   r126.0<0;1,0>:ud  0x300:ud              {AccWrEn,$12.src}
(W)     mov (1|M0)               r226.0<1>:ud  acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r126.2<2>:d   r85.0<0;1,0>:d                   {I@2}
(W)     add (1|M0)               r126.3<2>:ud  r226.0<0;1,0>:ud  r3.7<0;1,0>:ud   {I@2}
(W)     mov (2|M0)               r151.0<1>:ud  r126.2<1;1,0>:ud                 {I@1}
(W)     addc (1|M0)              r153.0<1>:ud  r151.0<0;1,0>:ud  0x80:ud              {AccWrEn,I@1}
(W)     send.ugm (1|M0)          r85      r151    null:0  0x0            0x0240E580           {$9} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     add (1|M0)               r226.0<1>:ud  acc0.0<0;1,0>:ud  r151.1<0;1,0>:ud
        sync.nop                             null                             {Compacted,$9.src}
(W)     mov (1|M0)               r151.0<1>:f   r153.0<0;1,0>:f                  {Compacted,I@2}
(W)     mov (1|M0)               r151.1<1>:ud  r226.0<0;1,0>:ud                 {I@1}
(W)     send.ugm (1|M0)          r89      r151    null:0  0x0            0x0240E580           {A@1,$4} // wr:1+0, rd:4; load.ugm.d32x32t.a64
        sync.allwr                           ($4,$9)                
        dpas.8x8 (8|M0)          r5:f          r5:f              r193:hf           r85.0:hf         {$12}
(W)     addc (1|M0)              r85.0<1>:ud   r126.0<0;1,0>:ud  0x400:ud              {AccWrEn,$12.src}
(W)     mov (1|M0)               r226.0<1>:ud  acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r126.2<2>:d   r85.0<0;1,0>:d                   {I@2}
(W)     add (1|M0)               r126.3<2>:ud  r226.0<0;1,0>:ud  r3.7<0;1,0>:ud   {I@2}
(W)     mov (2|M0)               r151.0<1>:ud  r126.2<1;1,0>:ud                 {I@1}
(W)     addc (1|M0)              r153.0<1>:ud  r151.0<0;1,0>:ud  0x80:ud              {AccWrEn,I@1}
(W)     send.ugm (1|M0)          r85      r151    null:0  0x0            0x0240E580           {$6} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     add (1|M0)               r226.0<1>:ud  acc0.0<0;1,0>:ud  r151.1<0;1,0>:ud
        sync.nop                             null                             {Compacted,$6.src}
(W)     mov (1|M0)               r151.0<1>:f   r153.0<0;1,0>:f                  {Compacted,I@2}
(W)     mov (1|M0)               r151.1<1>:ud  r226.0<0;1,0>:ud                 {I@1}
(W)     send.ugm (1|M0)          r89      r151    null:0  0x0            0x0240E580           {A@1,$15} // wr:1+0, rd:4; load.ugm.d32x32t.a64
        sync.allwr                           ($6,$10,$11,$15)                
        dpas.8x8 (8|M0)          r5:f          r5:f              r185:hf           r85.0:hf         {$12}
(W)     addc (1|M0)              r85.0<1>:ud   r126.0<0;1,0>:ud  0x500:ud              {AccWrEn,$12.src}
(W)     mov (1|M0)               r226.0<1>:ud  acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r126.2<2>:d   r85.0<0;1,0>:d                   {I@2}
(W)     add (1|M0)               r126.3<2>:ud  r226.0<0;1,0>:ud  r3.7<0;1,0>:ud   {I@2}
(W)     mov (2|M0)               r151.0<1>:ud  r126.2<1;1,0>:ud                 {I@1}
(W)     addc (1|M0)              r153.0<1>:ud  r151.0<0;1,0>:ud  0x80:ud              {AccWrEn,I@1}
(W)     send.ugm (1|M0)          r85      r151    null:0  0x0            0x0240E580           {$11} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     add (1|M0)               r226.0<1>:ud  acc0.0<0;1,0>:ud  r151.1<0;1,0>:ud
        sync.nop                             null                             {Compacted,$11.src}
(W)     mov (1|M0)               r151.0<1>:f   r153.0<0;1,0>:f                  {Compacted,I@2}
(W)     mov (1|M0)               r151.1<1>:ud  r226.0<0;1,0>:ud                 {I@1}
(W)     send.ugm (1|M0)          r89      r151    null:0  0x0            0x0240E580           {A@1,$0} // wr:1+0, rd:4; load.ugm.d32x32t.a64
        sync.allwr                           ($0,$11)                
        dpas.8x8 (8|M0)          r5:f          r5:f              r177:hf           r85.0:hf         {$12}
(W)     addc (1|M0)              r85.0<1>:ud   r126.0<0;1,0>:ud  0x600:ud              {AccWrEn,$12.src}
(W)     mov (1|M0)               r226.0<1>:ud  acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r126.2<2>:d   r85.0<0;1,0>:d                   {I@2}
(W)     add (1|M0)               r126.3<2>:ud  r226.0<0;1,0>:ud  r3.7<0;1,0>:ud   {I@2}
(W)     mov (2|M0)               r151.0<1>:ud  r126.2<1;1,0>:ud                 {I@1}
(W)     addc (1|M0)              r153.0<1>:ud  r151.0<0;1,0>:ud  0x80:ud              {AccWrEn,I@1}
(W)     send.ugm (1|M0)          r85      r151    null:0  0x0            0x0240E580           {$2} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     add (1|M0)               r226.0<1>:ud  acc0.0<0;1,0>:ud  r151.1<0;1,0>:ud
        sync.nop                             null                             {Compacted,$2.src}
(W)     mov (1|M0)               r151.0<1>:f   r153.0<0;1,0>:f                  {Compacted,I@2}
(W)     mov (1|M0)               r151.1<1>:ud  r226.0<0;1,0>:ud                 {I@1}
(W)     send.ugm (1|M0)          r89      r151    null:0  0x0            0x0240E580           {A@1,$1} // wr:1+0, rd:4; load.ugm.d32x32t.a64
        sync.allwr                           ($1,$2)                
        dpas.8x8 (8|M0)          r5:f          r5:f              r169:hf           r85.0:hf         {$12}
(W)     addc (1|M0)              r85.0<1>:ud   r126.0<0;1,0>:ud  0x700:ud              {AccWrEn,$12.src}
(W)     mov (1|M0)               r226.0<1>:ud  acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r126.2<2>:d   r85.0<0;1,0>:d                   {I@2}
(W)     add (1|M0)               r126.3<2>:ud  r226.0<0;1,0>:ud  r3.7<0;1,0>:ud   {I@2}
(W)     mov (2|M0)               r151.0<1>:ud  r126.2<1;1,0>:ud                 {I@1}
(W)     or (1|M0)                r126.3<1>:d   r3.4<0;1,0>:d     5:w              
(W)     or (1|M0)                r126.2<1>:d   r3.4<0;1,0>:d     6:w              
(W)     addc (1|M0)              r153.0<1>:ud  r151.0<0;1,0>:ud  0x80:ud              {AccWrEn,I@3}
(W)     send.ugm (1|M0)          r85      r151    null:0  0x0            0x0240E580           {$10} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     add (1|M0)               r226.0<1>:ud  acc0.0<0;1,0>:ud  r151.1<0;1,0>:ud
        sync.nop                             null                             {Compacted,$10.src}
(W)     mov (1|M0)               r151.0<1>:f   r153.0<0;1,0>:f                  {Compacted,I@2}
(W)     mov (1|M0)               r151.1<1>:ud  r226.0<0;1,0>:ud                 {I@1}
(W)     send.ugm (1|M0)          r89      r151    null:0  0x0            0x0240E580           {A@1,$3} // wr:1+0, rd:4; load.ugm.d32x32t.a64
        sync.allwr                           ($3,$10)                
        dpas.8x8 (8|M0)          r5:f          r5:f              r161:hf           r85.0:hf         {$12}
        mov (8|M0)               r91.0<1>:f    r5.0<1;1,0>:f                    {Compacted,$12.dst}
        mov (8|M0)               r90.0<1>:f    r6.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r89.0<1>:f    r7.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r88.0<1>:f    r8.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r87.0<1>:f    r9.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r86.0<1>:f    r10.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r85.0<1>:f    r11.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r92.0<1>:f    r12.0<1;1,0>:f                   {Compacted}
(f1.1)  goto (8|M0)                          L6080                  L6080                
L5384:
        cmp (8|M0)    (lt)f0.0   null<1>:d     r3.4<0;1,0>:d     r152.0<1;1,0>:d 
        cmp (8|M0)    (le)f1.0   null<1>:d     r3.4<0;1,0>:d     r152.0<1;1,0>:d 
(W)     mov (1|M0)               r226.0<1>:hf  -qnan(0x1FF):hf                             
(W)     mov (1|M0)               r226.9<1>:uw  f0.0<0;1,0>:uw                  
(W)     mov (1|M0)               r226.1<1>:uw  f1.0<0;1,0>:uw                   {Compacted}
        cmp (8|M0)    (le)f0.0   null<1>:d     r126.5<0;1,0>:d   r152.0<1;1,0>:d 
        cmp (8|M0)    (le)f1.0   null<1>:d     r126.6<0;1,0>:d   r152.0<1;1,0>:d 
(W)     mov (1|M0)               f1.1<1>:uw    r226.9<0;1,0>:uw                 {I@4}
(W)     mov (1|M0)               f0.1<1>:uw    r226.1<0;1,0>:uw                 {I@4}
(W)     mov (1|M0)               r226.13<1>:uw  f0.0<0;1,0>:uw                 
(W)     mov (1|M0)               r226.12<1>:uw  f1.0<0;1,0>:uw                  {Compacted}
        cmp (8|M0)    (le)f0.0   null<1>:d     r126.4<0;1,0>:d   r152.0<1;1,0>:d 
(f1.1)  cmp (8|M0)    (lt)f1.1   null<1>:d     r126.7<0;1,0>:d   r3.3<0;1,0>:d   
(f0.1)  cmp (8|M0)    (lt)f0.1   null<1>:d     r3.4<0;1,0>:d     r3.3<0;1,0>:d   
(W)     mov (1|M0)               r226.14<1>:uw  f0.0<0;1,0>:uw                  {Compacted}
(W)     mov (1|M0)               r226.9<1>:uw  f1.1<0;1,0>:uw                  
(W)     mov (1|M0)               f1.1<1>:uw    r226.13<0;1,0>:uw                {I@7}
(W)     mov (1|M0)               r226.1<1>:uw  f0.1<0;1,0>:uw                   {Compacted}
(W)     mov (1|M0)               f0.1<1>:uw    r226.12<0;1,0>:uw                {I@7}
        cmp (8|M0)    (le)f0.0   null<1>:d     r126.2<0;1,0>:d   r152.0<1;1,0>:d 
(W)     mov (1|M0)               f1.0<1>:uw    r226.1<0;1,0>:uw                 {I@3}
(f1.1)  cmp (8|M0)    (lt)f1.1   null<1>:d     r126.5<0;1,0>:d   r3.3<0;1,0>:d   
(f0.1)  cmp (8|M0)    (lt)f0.1   null<1>:d     r126.6<0;1,0>:d   r3.3<0;1,0>:d   
(f0.0)  cmp (8|M0)    (lt)f0.0   null<1>:d     r126.2<0;1,0>:d   r3.3<0;1,0>:d   
(f1.0)  sel (8|M0)               r12.0<1>:d    r226.0<0;1,0>:w   0:w               {F@1}
(W)     mov (1|M0)               f1.0<1>:uw    r226.9<0;1,0>:uw                
(W)     mov (1|M0)               r226.13<1>:uw  f1.1<0;1,0>:uw                 
(W)     mov (1|M0)               f1.1<1>:uw    r226.14<0;1,0>:uw               
(W)     mov (1|M0)               r226.12<1>:uw  f0.1<0;1,0>:uw                 
        cmp (8|M0)    (le)f0.1   null<1>:d     r126.3<0;1,0>:d   r152.0<1;1,0>:d 
(f0.0)  sel (8|M0)               r6.0<1>:d     r226.0<0;1,0>:w   0:w              
(f1.0)  sel (8|M0)               r11.0<1>:d    r226.0<0;1,0>:w   0:w              
(W)     mov (1|M0)               f1.0<1>:uw    r226.12<0;1,0>:uw                {I@4}
(f1.1)  cmp (8|M0)    (lt)f1.1   null<1>:d     r126.4<0;1,0>:d   r3.3<0;1,0>:d   
(f0.1)  cmp (8|M0)    (lt)f0.1   null<1>:d     r126.3<0;1,0>:d   r3.3<0;1,0>:d   
(f1.0)  sel (8|M0)               r10.0<1>:d    r226.0<0;1,0>:w   0:w              
(W)     mov (1|M0)               r226.14<1>:uw  f1.1<0;1,0>:uw                  {Compacted}
(W)     mov (1|M0)               f1.0<1>:uw    r226.13<0;1,0>:uw               
        cmp (8|M0)    (le)f1.1   null<1>:d     r126.1<0;1,0>:d   r152.0<1;1,0>:d 
(f0.1)  sel (8|M0)               r7.0<1>:d     r226.0<0;1,0>:w   0:w              
(f1.0)  sel (8|M0)               r9.0<1>:d     r226.0<0;1,0>:w   0:w              
(f1.1)  cmp (8|M0)    (lt)f1.1   null<1>:d     r126.1<0;1,0>:d   r3.3<0;1,0>:d   
(W)     mov (1|M0)               f1.0<1>:uw    r226.14<0;1,0>:uw                {I@6}
(f1.1)  sel (8|M0)               r5.0<1>:d     r226.0<0;1,0>:w   0:w              
(f1.0)  sel (8|M0)               r8.0<1>:d     r226.0<0;1,0>:w   0:w              
        goto (8|M0)                          L6080                  L6344                
L6080:
        join (8|M0)                          L6344                                
L6096:
(W)     cmp (1|M0)    (lt)f0.1   r226.0<1>:d   r3.4<0;1,0>:d     r3.3<0;1,0>:d   
(W)     cmp (1|M0)    (lt)f0.0   r126.7<1>:d   r126.7<0;1,0>:d   r3.3<0;1,0>:d   
(W)     cmp (1|M0)    (lt)f1.1   r226.6<1>:d   r126.6<0;1,0>:d   r3.3<0;1,0>:d   
(W)     cmp (1|M0)    (lt)f1.0   r243.5<1>:d   r126.5<0;1,0>:d   r3.3<0;1,0>:d   
(W)     cmp (1|M0)    (lt)f0.1   r243.4<1>:d   r126.4<0;1,0>:d   r3.3<0;1,0>:d   
(W)     cmp (1|M0)    (lt)f0.0   r243.3<1>:d   r126.3<0;1,0>:d   r3.3<0;1,0>:d   
(W)     cmp (1|M0)    (lt)f1.1   r243.2<1>:d   r126.2<0;1,0>:d   r3.3<0;1,0>:d   
(W)     cmp (1|M0)    (lt)f1.0   r226.7<1>:d   r126.1<0;1,0>:d   r3.3<0;1,0>:d   
        mov (8|M0)               r12.0<1>:f    r226.0<0;1,0>:f                  {Compacted,I@7}
        mov (8|M0)               r11.0<1>:d    r126.7<0;1,0>:d                  {I@7}
        mov (8|M0)               r10.0<1>:d    r226.6<0;1,0>:d                  {I@7}
        mov (8|M0)               r9.0<1>:d     r243.5<0;1,0>:d                  {I@7}
        mov (8|M0)               r8.0<1>:d     r243.4<0;1,0>:d                  {I@7}
        mov (8|M0)               r7.0<1>:d     r243.3<0;1,0>:d                  {I@7}
        mov (8|M0)               r6.0<1>:d     r243.2<0;1,0>:d                  {I@7}
        mov (8|M0)               r5.0<1>:d     r226.7<0;1,0>:d                  {I@7}
L6344:
        join (8|M0)                          L16048                                
L6360:
        mul (8|M0)               r151.0<1>:f   r91.0<1;1,0>:f    0x3DB504F3:f              
        cmp (8|M0)    (ne)f1.1   null<1>:d     r9.0<1;1,0>:d     0:w               {I@6}
        mul (8|M0)               r91.0<1>:f    r90.0<1;1,0>:f    0x3DB504F3:f              
        mul (8|M0)               acc2.0<1>:f   r89.0<1;1,0>:f    0x3DB504F3:f              
        mul (8|M0)               acc3.0<1>:f   r88.0<1;1,0>:f    0x3DB504F3:f              
        cmp (8|M0)    (ne)f0.0   null<1>:d     r10.0<1;1,0>:d    0:w              
        mul (8|M0)               acc4.0<1>:f   r87.0<1;1,0>:f    0x3DB504F3:f              
        mul (8|M0)               acc5.0<1>:f   r86.0<1;1,0>:f    0x3DB504F3:f              
        mul (8|M0)               acc6.0<1>:f   r85.0<1;1,0>:f    0x3DB504F3:f              
(f1.1)  sel (8|M0)               r157.0<1>:f   acc3.0<1;1,0>:f   -1e+30:f              
        cmp (8|M0)    (ne)f1.1   null<1>:d     r5.0<1;1,0>:d     0:w               {A@1}
(W)     addc (1|M0)              r5.0<1>:ud    r126.0<0;1,0>:ud  0x800:ud              {AccWrEn}
        mul (8|M0)               acc3.0<1>:f   r92.0<1;1,0>:f    0x3DB504F3:f              
(f0.0)  sel (8|M0)               r158.0<1>:f   acc2.0<1;1,0>:f   -1e+30:f              
        cmp (8|M0)    (ne)f0.0   null<1>:d     r6.0<1;1,0>:d     0:w               {F@1}
        cmp (8|M0)    (ne)f1.0   null<1>:d     r12.0<1;1,0>:d    0:w              
(W)     mov (1|M0)               r226.0<1>:ud  acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r126.2<2>:d   r5.0<0;1,0>:d                    {I@4}
(f1.1)  sel (8|M0)               r153.0<1>:f   acc3.0<1;1,0>:f   -1e+30:f              
        cmp (8|M0)    (ne)f0.1   null<1>:d     r11.0<1;1,0>:d    0:w              
(W)     add (1|M0)               r126.3<2>:ud  r226.0<0;1,0>:ud  r3.7<0;1,0>:ud   {I@3}
(f0.0)  sel (8|M0)               r154.0<1>:f   acc6.0<1;1,0>:f   -1e+30:f              
(f1.0)  sel (8|M0)               r160.0<1>:f   r151.0<1;1,0>:f   -1e+30:f              
        cmp (8|M0)    (ne)f1.0   null<1>:d     r8.0<1;1,0>:d     0:w               {F@1}
(W)     mov (1|M0)               f0.0<1>:uw    r226.8<0;1,0>:uw                
(W)     mov (2|M0)               r85.0<1>:ud   r126.2<1;1,0>:ud                 {I@3}
(f0.1)  sel (8|M0)               r159.0<1>:f   r91.0<1;1,0>:f    -1e+30:f              
        cmp (8|M0)    (ne)f0.1   null<1>:d     r7.0<1;1,0>:d     0:w               {F@1}
(W)     addc (1|M0)              r86.0<1>:ud   r85.0<0;1,0>:ud   0x80:ud              {AccWrEn,I@2}
(W)     send.ugm (1|M0)          r5       r85     null:0  0x0            0x0240E580           {A@2,$7} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(f1.0)  sel (8|M0)               r156.0<1>:f   acc4.0<1;1,0>:f   -1e+30:f              
(W)     add (1|M0)               r226.0<1>:ud  acc0.0<0;1,0>:ud  r85.1<0;1,0>:ud 
        sync.nop                             null                             {Compacted,$7.src}
(W)     mov (1|M0)               r85.0<1>:f    r86.0<0;1,0>:f                   {Compacted,I@2}
(f0.1)  sel (8|M0)               r155.0<1>:f   acc5.0<1;1,0>:f   -1e+30:f              
(W)     mov (1|M0)               r85.1<1>:ud   r226.0<0;1,0>:ud                 {I@1}
(W)     send.ugm (1|M0)          r9       r85     null:0  0x0            0x0240E580           {A@1,$8} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     addc (1|M0)              r85.0<1>:ud   r126.0<0;1,0>:ud  0x900:ud              {AccWrEn,$8.src}
(W)     mov (1|M0)               r226.0<1>:ud  acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r126.2<2>:d   r85.0<0;1,0>:d                   {I@2}
(W)     add (1|M0)               r126.3<2>:ud  r226.0<0;1,0>:ud  r3.7<0;1,0>:ud   {I@2}
(W)     mov (2|M0)               r151.0<1>:ud  r126.2<1;1,0>:ud                 {I@1}
(W)     addc (1|M0)              r227.0<1>:ud  r151.0<0;1,0>:ud  0x80:ud              {AccWrEn,I@1}
(W)     send.ugm (1|M0)          r85      r151    null:0  0x0            0x0240E580           {$5} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     add (1|M0)               r226.0<1>:ud  acc0.0<0;1,0>:ud  r151.1<0;1,0>:ud
        sync.nop                             null                             {Compacted,$5.src}
(W)     mov (1|M0)               r151.0<1>:f   r227.0<0;1,0>:f                  {Compacted,I@2}
(W)     mov (1|M0)               r151.1<1>:ud  r226.0<0;1,0>:ud                 {I@1}
(W)     send.ugm (1|M0)          r89      r151    null:0  0x0            0x0240E580           {A@1,$14} // wr:1+0, rd:4; load.ugm.d32x32t.a64
        sync.nop                             null                             {Compacted,$8.dst}
        dpas.8x8 (8|M0)          r5:f          null:f            r217:hf           r5.0:hf          {$7}
        sync.allwr                           ($7,$14)                
        dpas.8x8 (8|M0)          r5:f          r5:f              r209:hf           r85.0:hf         {$5}
(W)     addc (1|M0)              r85.0<1>:ud   r126.0<0;1,0>:ud  0xA00:ud              {AccWrEn,$5.src}
(W)     mov (1|M0)               r226.0<1>:ud  acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r126.2<2>:d   r85.0<0;1,0>:d                   {I@2}
(W)     add (1|M0)               r126.3<2>:ud  r226.0<0;1,0>:ud  r3.7<0;1,0>:ud   {I@2}
(W)     mov (2|M0)               r151.0<1>:ud  r126.2<1;1,0>:ud                 {I@1}
(W)     addc (1|M0)              r227.0<1>:ud  r151.0<0;1,0>:ud  0x80:ud              {AccWrEn,I@1}
(W)     send.ugm (1|M0)          r85      r151    null:0  0x0            0x0240E580           {$13} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     add (1|M0)               r226.0<1>:ud  acc0.0<0;1,0>:ud  r151.1<0;1,0>:ud
        sync.nop                             null                             {Compacted,$13.src}
(W)     mov (1|M0)               r151.0<1>:f   r227.0<0;1,0>:f                  {Compacted,I@2}
(W)     mov (1|M0)               r151.1<1>:ud  r226.0<0;1,0>:ud                 {I@1}
(W)     send.ugm (1|M0)          r89      r151    null:0  0x0            0x0240E580           {A@1,$9} // wr:1+0, rd:4; load.ugm.d32x32t.a64
        sync.allwr                           ($9,$13)                
        dpas.8x8 (8|M0)          r5:f          r5:f              r201:hf           r85.0:hf         {$5}
(W)     addc (1|M0)              r85.0<1>:ud   r126.0<0;1,0>:ud  0xB00:ud              {AccWrEn,$5.src}
(W)     mov (1|M0)               r226.0<1>:ud  acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r126.2<2>:d   r85.0<0;1,0>:d                   {I@2}
(W)     add (1|M0)               r126.3<2>:ud  r226.0<0;1,0>:ud  r3.7<0;1,0>:ud   {I@2}
(W)     mov (2|M0)               r151.0<1>:ud  r126.2<1;1,0>:ud                 {I@1}
(W)     addc (1|M0)              r227.0<1>:ud  r151.0<0;1,0>:ud  0x80:ud              {AccWrEn,I@1}
(W)     send.ugm (1|M0)          r85      r151    null:0  0x0            0x0240E580           {$4} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     add (1|M0)               r226.0<1>:ud  acc0.0<0;1,0>:ud  r151.1<0;1,0>:ud
        sync.nop                             null                             {Compacted,$4.src}
(W)     mov (1|M0)               r151.0<1>:f   r227.0<0;1,0>:f                  {Compacted,I@2}
(W)     mov (1|M0)               r151.1<1>:ud  r226.0<0;1,0>:ud                 {I@1}
(W)     send.ugm (1|M0)          r89      r151    null:0  0x0            0x0240E580           {A@1,$6} // wr:1+0, rd:4; load.ugm.d32x32t.a64
        sync.allwr                           ($4,$6)                
        dpas.8x8 (8|M0)          r5:f          r5:f              r193:hf           r85.0:hf         {$5}
(W)     addc (1|M0)              r85.0<1>:ud   r126.0<0;1,0>:ud  0xC00:ud              {AccWrEn,$5.src}
(W)     mov (1|M0)               r226.0<1>:ud  acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r126.2<2>:d   r85.0<0;1,0>:d                   {I@2}
(W)     add (1|M0)               r126.3<2>:ud  r226.0<0;1,0>:ud  r3.7<0;1,0>:ud   {I@2}
(W)     mov (2|M0)               r151.0<1>:ud  r126.2<1;1,0>:ud                 {I@1}
(W)     addc (1|M0)              r227.0<1>:ud  r151.0<0;1,0>:ud  0x80:ud              {AccWrEn,I@1}
(W)     send.ugm (1|M0)          r85      r151    null:0  0x0            0x0240E580           {$15} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     add (1|M0)               r226.0<1>:ud  acc0.0<0;1,0>:ud  r151.1<0;1,0>:ud
        sync.nop                             null                             {Compacted,$15.src}
(W)     mov (1|M0)               r151.0<1>:f   r227.0<0;1,0>:f                  {Compacted,I@2}
(W)     mov (1|M0)               r151.1<1>:ud  r226.0<0;1,0>:ud                 {I@1}
(W)     send.ugm (1|M0)          r89      r151    null:0  0x0            0x0240E580           {A@1,$11} // wr:1+0, rd:4; load.ugm.d32x32t.a64
        sync.allwr                           ($11,$15)                
        dpas.8x8 (8|M0)          r5:f          r5:f              r185:hf           r85.0:hf         {$5}
(W)     addc (1|M0)              r85.0<1>:ud   r126.0<0;1,0>:ud  0xD00:ud              {AccWrEn,$5.src}
(W)     mov (1|M0)               r226.0<1>:ud  acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r126.2<2>:d   r85.0<0;1,0>:d                   {I@2}
(W)     add (1|M0)               r126.3<2>:ud  r226.0<0;1,0>:ud  r3.7<0;1,0>:ud   {I@2}
(W)     mov (2|M0)               r151.0<1>:ud  r126.2<1;1,0>:ud                 {I@1}
(W)     addc (1|M0)              r227.0<1>:ud  r151.0<0;1,0>:ud  0x80:ud              {AccWrEn,I@1}
(W)     send.ugm (1|M0)          r85      r151    null:0  0x0            0x0240E580           {$0} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     add (1|M0)               r226.0<1>:ud  acc0.0<0;1,0>:ud  r151.1<0;1,0>:ud
        sync.nop                             null                             {Compacted,$0.src}
(W)     mov (1|M0)               r151.0<1>:f   r227.0<0;1,0>:f                  {Compacted,I@2}
(W)     mov (1|M0)               r151.1<1>:ud  r226.0<0;1,0>:ud                 {I@1}
(W)     send.ugm (1|M0)          r89      r151    null:0  0x0            0x0240E580           {A@1,$2} // wr:1+0, rd:4; load.ugm.d32x32t.a64
        sync.allwr                           ($0,$2)                
        dpas.8x8 (8|M0)          r5:f          r5:f              r177:hf           r85.0:hf         {$5}
(W)     addc (1|M0)              r85.0<1>:ud   r126.0<0;1,0>:ud  0xE00:ud              {AccWrEn,$5.src}
(W)     mov (1|M0)               r226.0<1>:ud  acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r126.2<2>:d   r85.0<0;1,0>:d                   {I@2}
(W)     add (1|M0)               r126.3<2>:ud  r226.0<0;1,0>:ud  r3.7<0;1,0>:ud   {I@2}
(W)     mov (2|M0)               r151.0<1>:ud  r126.2<1;1,0>:ud                 {I@1}
(W)     addc (1|M0)              r227.0<1>:ud  r151.0<0;1,0>:ud  0x80:ud              {AccWrEn,I@1}
(W)     send.ugm (1|M0)          r85      r151    null:0  0x0            0x0240E580           {$1} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     add (1|M0)               r226.0<1>:ud  acc0.0<0;1,0>:ud  r151.1<0;1,0>:ud
        sync.nop                             null                             {Compacted,$1.src}
(W)     mov (1|M0)               r151.0<1>:f   r227.0<0;1,0>:f                  {Compacted,I@2}
(W)     mov (1|M0)               r151.1<1>:ud  r226.0<0;1,0>:ud                 {I@1}
(W)     send.ugm (1|M0)          r89      r151    null:0  0x0            0x0240E580           {A@1,$10} // wr:1+0, rd:4; load.ugm.d32x32t.a64
        sync.allwr                           ($1,$10)                
        dpas.8x8 (8|M0)          r5:f          r5:f              r169:hf           r85.0:hf         {$5}
(W)     addc (1|M0)              r85.0<1>:ud   r126.0<0;1,0>:ud  0xF00:ud              {AccWrEn,$5.src}
(W)     mov (1|M0)               r226.0<1>:ud  acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r226.6<2>:d   r85.0<0;1,0>:d                   {I@2}
(W)     add (1|M0)               r226.7<2>:ud  r226.0<0;1,0>:ud  r3.7<0;1,0>:ud   {I@2}
(W)     or (1|M0)                r3.7<1>:d     r3.4<0;1,0>:d     10:w              
(W)     mov (2|M0)               r126.0<1>:ud  r226.6<1;1,0>:ud                 {I@2}
(W)     or (1|M0)                r226.7<1>:d   r3.4<0;1,0>:d     15:w              
(W)     addc (1|M0)              r151.0<1>:ud  r126.0<0;1,0>:ud  0x80:ud              {AccWrEn,I@2}
(W)     send.ugm (1|M0)          r85      r126    null:0  0x0            0x0240E580           {$3} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     add (1|M0)               r226.0<1>:ud  acc0.0<0;1,0>:ud  r126.1<0;1,0>:ud
        sync.nop                             null                             {Compacted,$3.src}
(W)     mov (1|M0)               r126.0<1>:f   r151.0<0;1,0>:f                  {Compacted,I@2}
(W)     mov (1|M0)               r126.1<1>:ud  r226.0<0;1,0>:ud                 {I@1}
(W)     send.ugm (1|M0)          r89      r126    null:0  0x0            0x0240E580           {A@1,$12} // wr:1+0, rd:4; load.ugm.d32x32t.a64
        sync.allwr                           ($3,$12)                
        dpas.8x8 (8|M0)          r5:f          r5:f              r161:hf           r85.0:hf         {$5}
(W)     or (1|M0)                r92.5<1>:d    r3.4<0;1,0>:d     8:w               {$5.src}
(W)     or (1|M0)                r92.4<1>:d    r3.4<0;1,0>:d     9:w              
(W)     or (1|M0)                r92.3<1>:d    r3.4<0;1,0>:d     11:w              
(W)     or (1|M0)                r92.2<1>:d    r3.4<0;1,0>:d     12:w              
(W)     or (1|M0)                r92.1<1>:d    r3.4<0;1,0>:d     13:w              
(W)     or (1|M0)                r92.0<1>:d    r3.4<0;1,0>:d     14:w               {Compacted}
        mov (8|M0)               r91.0<1>:f    r5.0<1;1,0>:f                    {Compacted,$5.dst}
        mov (8|M0)               r90.0<1>:f    r6.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r89.0<1>:f    r7.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r88.0<1>:f    r8.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r87.0<1>:f    r9.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r86.0<1>:f    r10.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r85.0<1>:f    r11.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r126.0<1>:f   r12.0<1;1,0>:f                   {Compacted}
(f0.0)  goto (8|M0)                          L9264                  L9264                
L8552:
        cmp (8|M0)    (lt)f0.1   null<1>:d     r92.5<0;1,0>:d    r152.0<1;1,0>:d  {I@7}
        cmp (8|M0)    (le)f1.1   null<1>:d     r92.5<0;1,0>:d    r152.0<1;1,0>:d 
(W)     mov (1|M0)               r92.12<1>:hf  -qnan(0x1FF):hf                             
(W)     mov (1|M0)               r243.3<1>:uw  f0.1<0;1,0>:uw                  
(W)     mov (1|M0)               r243.4<1>:uw  f1.1<0;1,0>:uw                  
        cmp (8|M0)    (le)f0.1   null<1>:d     r92.3<0;1,0>:d    r152.0<1;1,0>:d  {I@7}
        cmp (8|M0)    (le)f1.1   null<1>:d     r3.7<0;1,0>:d     r152.0<1;1,0>:d 
(W)     mov (1|M0)               f0.0<1>:uw    r243.3<0;1,0>:uw                 {I@4}
(W)     mov (1|M0)               f1.0<1>:uw    r243.4<0;1,0>:uw                 {I@4}
(W)     mov (1|M0)               r92.14<1>:uw  f0.1<0;1,0>:uw                   {Compacted}
(W)     mov (1|M0)               r92.15<1>:uw  f1.1<0;1,0>:uw                  
        cmp (8|M0)    (le)f0.1   null<1>:d     r92.2<0;1,0>:d    r152.0<1;1,0>:d 
(f0.0)  cmp (8|M0)    (lt)f0.0   null<1>:d     r92.4<0;1,0>:d    r3.3<0;1,0>:d   
(f1.0)  cmp (8|M0)    (lt)f1.0   null<1>:d     r92.5<0;1,0>:d    r3.3<0;1,0>:d   
(W)     mov (1|M0)               r92.13<1>:uw  f0.1<0;1,0>:uw                  
(W)     mov (1|M0)               r243.3<1>:uw  f0.0<0;1,0>:uw                  
(W)     mov (1|M0)               f0.0<1>:uw    r92.14<0;1,0>:uw                 {I@7}
(W)     mov (1|M0)               r243.4<1>:uw  f1.0<0;1,0>:uw                   {Compacted}
(W)     mov (1|M0)               f1.0<1>:uw    r92.15<0;1,0>:uw                 {I@7}
        cmp (8|M0)    (le)f0.1   null<1>:d     r92.0<0;1,0>:d    r152.0<1;1,0>:d 
(W)     mov (1|M0)               f1.1<1>:uw    r243.4<0;1,0>:uw                 {I@3}
(f0.0)  cmp (8|M0)    (lt)f0.0   null<1>:d     r92.3<0;1,0>:d    r3.3<0;1,0>:d   
(f1.0)  cmp (8|M0)    (lt)f1.0   null<1>:d     r3.7<0;1,0>:d     r3.3<0;1,0>:d   
(f0.1)  cmp (8|M0)    (lt)f0.1   null<1>:d     r92.0<0;1,0>:d    r3.3<0;1,0>:d   
(f1.1)  sel (8|M0)               r12.0<1>:d    r92.12<0;1,0>:w   0:w               {F@1}
(W)     mov (1|M0)               f1.1<1>:uw    r243.3<0;1,0>:uw                
(W)     mov (1|M0)               r92.14<1>:uw  f0.0<0;1,0>:uw                   {Compacted}
(W)     mov (1|M0)               f0.0<1>:uw    r92.13<0;1,0>:uw                
(W)     mov (1|M0)               r92.15<1>:uw  f1.0<0;1,0>:uw                  
        cmp (8|M0)    (le)f1.0   null<1>:d     r92.1<0;1,0>:d    r152.0<1;1,0>:d 
(f0.1)  sel (8|M0)               r6.0<1>:d     r92.12<0;1,0>:w   0:w              
(f1.1)  sel (8|M0)               r11.0<1>:d    r92.12<0;1,0>:w   0:w              
(W)     mov (1|M0)               f1.1<1>:uw    r92.15<0;1,0>:uw                 {I@4}
(f0.0)  cmp (8|M0)    (lt)f0.0   null<1>:d     r92.2<0;1,0>:d    r3.3<0;1,0>:d   
(f1.0)  cmp (8|M0)    (lt)f1.0   null<1>:d     r92.1<0;1,0>:d    r3.3<0;1,0>:d   
(f1.1)  sel (8|M0)               r10.0<1>:d    r92.12<0;1,0>:w   0:w              
(W)     mov (1|M0)               r92.13<1>:uw  f0.0<0;1,0>:uw                  
(W)     mov (1|M0)               f1.1<1>:uw    r92.14<0;1,0>:uw                
        cmp (8|M0)    (le)f0.0   null<1>:d     r226.7<0;1,0>:d   r152.0<1;1,0>:d 
(f1.0)  sel (8|M0)               r7.0<1>:d     r92.12<0;1,0>:w   0:w              
(f1.1)  sel (8|M0)               r9.0<1>:d     r92.12<0;1,0>:w   0:w              
(f0.0)  cmp (8|M0)    (lt)f0.0   null<1>:d     r226.7<0;1,0>:d   r3.3<0;1,0>:d   
(W)     mov (1|M0)               f1.1<1>:uw    r92.13<0;1,0>:uw                 {I@6}
(f0.0)  sel (8|M0)               r5.0<1>:d     r92.12<0;1,0>:w   0:w              
(f1.1)  sel (8|M0)               r8.0<1>:d     r92.12<0;1,0>:w   0:w              
        goto (8|M0)                          L9264                  L9520                
L9264:
        join (8|M0)                          L9520                                
L9280:
(W)     cmp (1|M0)    (lt)f0.1   r226.6<1>:d   r92.5<0;1,0>:d    r3.3<0;1,0>:d   
(W)     cmp (1|M0)    (lt)f0.0   r226.0<1>:d   r92.4<0;1,0>:d    r3.3<0;1,0>:d   
(W)     cmp (1|M0)    (lt)f1.1   r3.7<1>:d     r3.7<0;1,0>:d     r3.3<0;1,0>:d   
(W)     cmp (1|M0)    (lt)f1.0   r92.3<1>:d    r92.3<0;1,0>:d    r3.3<0;1,0>:d   
(W)     cmp (1|M0)    (lt)f0.1   r92.2<1>:d    r92.2<0;1,0>:d    r3.3<0;1,0>:d   
(W)     cmp (1|M0)    (lt)f0.0   r92.1<1>:d    r92.1<0;1,0>:d    r3.3<0;1,0>:d   
(W)     cmp (1|M0)    (lt)f1.1   r92.0<1>:d    r92.0<0;1,0>:d    r3.3<0;1,0>:d   
(W)     cmp (1|M0)    (lt)f1.0   r92.4<1>:d    r226.7<0;1,0>:d   r3.3<0;1,0>:d   
        mov (8|M0)               r12.0<1>:d    r226.6<0;1,0>:d                  {I@7}
        mov (8|M0)               r11.0<1>:f    r226.0<0;1,0>:f                  {Compacted,I@7}
        mov (8|M0)               r10.0<1>:d    r3.7<0;1,0>:d                    {I@7}
        mov (8|M0)               r9.0<1>:d     r92.3<0;1,0>:d                   {I@7}
        mov (8|M0)               r8.0<1>:d     r92.2<0;1,0>:d                   {I@7}
        mov (8|M0)               r7.0<1>:d     r92.1<0;1,0>:d                   {I@7}
        mov (8|M0)               r6.0<1>:f     r92.0<0;1,0>:f                   {Compacted,I@7}
        mov (8|M0)               r5.0<1>:d     r92.4<0;1,0>:d                   {I@6}
L9520:
        join (8|M0)                          L16048                                
L9536:
        cmp (8|M0)    (ne)f1.0   null<1>:d     r12.0<1;1,0>:d    0:w               {I@7}
        cmp (8|M0)    (ne)f0.1   null<1>:d     r11.0<1;1,0>:d    0:w               {F@2}
        cmp (8|M0)    (ne)f0.0   null<1>:d     r10.0<1;1,0>:d    0:w               {I@7}
        cmp (8|M0)    (ne)f1.1   null<1>:d     r9.0<1;1,0>:d     0:w               {I@7}
        mul (8|M0)               acc0.0<1>:f   r91.0<1;1,0>:f    0x3DB504F3:f              
        mul (8|M0)               acc1.0<1>:f   r90.0<1;1,0>:f    0x3DB504F3:f              
        mul (8|M0)               acc2.0<1>:f   r89.0<1;1,0>:f    0x3DB504F3:f              
        mul (8|M0)               acc3.0<1>:f   r88.0<1;1,0>:f    0x3DB504F3:f              
        mul (8|M0)               acc4.0<1>:f   r87.0<1;1,0>:f    0x3DB504F3:f              
(f1.0)  sel (8|M0)               r12.0<1>:f    acc0.0<1;1,0>:f   -1e+30:f               {I@4}
(f0.1)  sel (8|M0)               r11.0<1>:f    acc1.0<1;1,0>:f   -1e+30:f               {I@3}
        cmp (8|M0)    (ne)f1.0   null<1>:d     r8.0<1;1,0>:d     0:w               {F@2}
(f0.0)  sel (8|M0)               r10.0<1>:f    acc2.0<1;1,0>:f   -1e+30:f               {I@3}
(f1.1)  sel (8|M0)               acc3.0<1>:f   acc3.0<1;1,0>:f   -1e+30:f              
        cmp (8|M0)    (ne)f0.1   null<1>:d     r7.0<1;1,0>:d     0:w               {F@3}
        cmp (8|M0)    (ne)f0.0   null<1>:d     r6.0<1;1,0>:d     0:w               {F@2}
        cmp (8|M0)    (ne)f1.1   null<1>:d     r5.0<1;1,0>:d     0:w               {F@1}
        mul (8|M0)               acc5.0<1>:f   r86.0<1;1,0>:f    0x3DB504F3:f              
        mul (8|M0)               acc6.0<1>:f   r85.0<1;1,0>:f    0x3DB504F3:f              
        mul (8|M0)               acc7.0<1>:f   r126.0<1;1,0>:f   0x3DB504F3:f              
(f1.0)  sel (8|M0)               acc4.0<1>:f   acc4.0<1;1,0>:f   -1e+30:f              
        sel (8|M0)    (ge)f0.0   r88.0<1>:f    r159.0<1;1,0>:f   r11.0<1;1,0>:f   {Compacted}
(f0.1)  sel (8|M0)               acc5.0<1>:f   acc5.0<1;1,0>:f   -1e+30:f              
(f0.0)  sel (8|M0)               acc6.0<1>:f   acc6.0<1;1,0>:f   -1e+30:f              
(f1.1)  sel (8|M0)               r5.0<1>:f     acc7.0<1;1,0>:f   -1e+30:f               {I@1}
        sel (8|M0)    (ge)f0.0   r86.0<1>:f    r160.0<1;1,0>:f   r12.0<1;1,0>:f   {Compacted}
        sel (8|M0)    (ge)f0.0   r85.0<1>:f    r156.0<1;1,0>:f   acc4.0<1;1,0>:f 
        sel (8|M0)    (ge)f0.0   r91.0<1>:f    r158.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted}
        sel (8|M0)    (ge)f0.0   r126.0<1>:f   r157.0<1;1,0>:f   acc3.0<1;1,0>:f 
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   r155.0<1;1,0>:f   acc5.0<1;1,0>:f 
        sel (8|M0)    (ge)f0.0   acc7.0<1>:f   r154.0<1;1,0>:f   acc6.0<1;1,0>:f 
        sel (8|M0)    (ge)f0.0   acc2.0<1>:f   r153.0<1;1,0>:f   r5.0<1;1,0>:f    {Compacted,F@7}
        sel (8|M0)    (ge)f0.0   acc1.0<1>:f   r86.0<1;1,0>:f    r85.0<1;1,0>:f   {Compacted,F@6}
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   r88.0<1;1,0>:f    acc0.0<1;1,0>:f 
        sel (8|M0)    (ge)f0.0   acc7.0<1>:f   r91.0<1;1,0>:f    acc7.0<1;1,0>:f  {F@7}
        sel (8|M0)    (ge)f0.0   acc2.0<1>:f   r126.0<1;1,0>:f   acc2.0<1;1,0>:f  {F@7}
        sel (8|M0)    (ge)f0.0   acc1.0<1>:f   acc1.0<1;1,0>:f   acc7.0<1;1,0>:f 
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   acc0.0<1;1,0>:f   acc2.0<1;1,0>:f 
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        sel (8|M0)    (ge)f0.0   r151.0<1>:f   r225.0<1;1,0>:f   acc0.0<1;1,0>:f 
        add (8|M0)               acc0.0<1>:f   r225.0<1;1,0>:f   -r151.0<1;1,0>:f {Compacted,F@1}
        add (8|M0)               acc1.0<1>:f   r157.0<1;1,0>:f   -r151.0<1;1,0>:f {Compacted}
        add (8|M0)               acc2.0<1>:f   r156.0<1;1,0>:f   -r151.0<1;1,0>:f {Compacted}
        add (8|M0)               r90.0<1>:f    r155.0<1;1,0>:f   -r151.0<1;1,0>:f {Compacted}
        add (8|M0)               r91.0<1>:f    r154.0<1;1,0>:f   -r151.0<1;1,0>:f {Compacted}
        mul (8|M0)               acc7.0<1>:f   acc0.0<1;1,0>:f   1.442695e+00:f              
        add (8|M0)               r92.0<1>:f    r153.0<1;1,0>:f   -r151.0<1;1,0>:f {Compacted}
        add (8|M0)               acc3.0<1>:f   acc3.0<1;1,0>:f   -r151.0<1;1,0>:f {Compacted}
        cmp (8|M0)    (lt)f1.0   null<1>:f     acc0.0<1;1,0>:f   -105.0:f              
        add (8|M0)               r8.0<1>:f     acc4.0<1;1,0>:f   -r151.0<1;1,0>:f {Compacted}
        rndz (8|M0)              r86.0<1>:f    acc7.0<1;1,0>:f                  {Compacted}
        cmp (8|M0)    (gt)f0.1   null<1>:f     acc0.0<1;1,0>:f   105.0:f              
        add (8|M0)               r7.0<1>:f     acc5.0<1;1,0>:f   -r151.0<1;1,0>:f {Compacted}
        add (8|M0)               r6.0<1>:f     acc6.0<1;1,0>:f   -r151.0<1;1,0>:f {Compacted}
        add (8|M0)               acc7.0<1>:f   r11.0<1;1,0>:f    -r151.0<1;1,0>:f {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r86.0<1;0>:f      r4.1<0>:f        {Compacted,F@5}
        add (8|M0)               acc6.0<1>:f   r160.0<1;1,0>:f   -r151.0<1;1,0>:f {Compacted}
        add (8|M0)               acc4.0<1>:f   r12.0<1;1,0>:f    -r151.0<1;1,0>:f {Compacted}
        add (8|M0)               acc5.0<1>:f   r10.0<1;1,0>:f    -r151.0<1;1,0>:f {Compacted}
        mul (8|M0)               r11.0<1>:f    acc7.0<1;1,0>:f   1.442695e+00:f              
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r86.0<1;0>:f      r4.2<0>:f        {Compacted}
        sync.nop                             null                             {Compacted,F@1}
        math.exp (8|M0)          r86.0<1>:f    r86.0<1;1,0>:f                   {$9}
        mul (8|M0)               r85.0<1>:f    acc0.0<1;1,0>:f   1.442695e+00:f              
        mul (8|M0)               r87.0<1>:f    acc6.0<1;1,0>:f   1.442695e+00:f              
        mul (8|M0)               r12.0<1>:f    acc4.0<1;1,0>:f   1.442695e+00:f              
        math.exp (8|M0)          r232.0<1>:f   r11.0<1;1,0>:f                   {$4}
        math.exp (8|M0)          r85.0<1>:f    r85.0<1;1,0>:f                   {@3,$6}
        mul (8|M0)               r10.0<1>:f    acc5.0<1;1,0>:f   1.442695e+00:f              
        math.exp (8|M0)          r241.0<1>:f   r87.0<1;1,0>:f                   {@3,$15}
        sync.nop                             null                             {Compacted,$6.dst}
        mul (8|M0)               r86.0<1>:f    r86.0<1;1,0>:f    r85.0<1;1,0>:f   {Compacted,$9.dst}
        add (8|M0)               acc0.0<1>:f   r158.0<1;1,0>:f   -r151.0<1;1,0>:f {Compacted}
(f1.0)  mov (8|M0)               r86.0<1>:f    0.0:f                              
        math.exp (8|M0)          r233.0<1>:f   r12.0<1;1,0>:f                   {@5,$11}
        mul (8|M0)               r85.0<1>:f    acc0.0<1;1,0>:f   1.442695e+00:f              
(~f0.1) sel (8|M0)               r126.0<1>:f   r86.0<1;1,0>:f    inf:f               {F@2}
        add (8|M0)               acc4.0<1>:f   r159.0<1;1,0>:f   -r151.0<1;1,0>:f {Compacted}
        math.exp (8|M0)          r231.0<1>:f   r10.0<1;1,0>:f                   {$0}
        sync.nop                             null                             {Compacted,$5.dst}
        sync.nop                             null                             {Compacted,$15.src}
        mul (8|M0)               r87.0<1>:f    r15.0<1;1,0>:f    r126.0<1;1,0>:f  {Compacted,F@2}
        math.exp (8|M0)          r239.0<1>:f   r85.0<1;1,0>:f                   {$2}
        mul (8|M0)               r85.0<1>:f    acc1.0<1;1,0>:f   1.442695e+00:f               {$2.src}
        mul (8|M0)               r86.0<1>:f    acc4.0<1;1,0>:f   1.442695e+00:f              
        mov (8|M0)               r10.0<2>:hf   r231.0<1;1,0>:f                  {$0.dst}
        mul (8|M0)               r88.0<1>:f    r16.0<1;1,0>:f    r126.0<1;1,0>:f  {Compacted}
        math.exp (8|M0)          r238.0<1>:f   r85.0<1;1,0>:f                   {@4,$1}
        mul (8|M0)               r85.0<1>:f    acc2.0<1;1,0>:f   1.442695e+00:f               {$1.src}
        math.exp (8|M0)          r240.0<1>:f   r86.0<1;1,0>:f                   {@4,$10}
        mul (8|M0)               r89.0<1>:f    r17.0<1;1,0>:f    r126.0<1;1,0>:f  {Compacted}
        math.exp (8|M0)          r237.0<1>:f   r85.0<1;1,0>:f                   {@2,$3}
        mul (8|M0)               r85.0<1>:f    r90.0<1;1,0>:f    1.442695e+00:f               {$3.src}
        mul (8|M0)               r90.0<1>:f    r18.0<1;1,0>:f    r126.0<1;1,0>:f  {Compacted}
        math.exp (8|M0)          r236.0<1>:f   r85.0<1;1,0>:f                   {@2,$13}
        mul (8|M0)               r85.0<1>:f    r91.0<1;1,0>:f    1.442695e+00:f               {$13.src}
        mul (8|M0)               r91.0<1>:f    r19.0<1;1,0>:f    r126.0<1;1,0>:f  {Compacted}
        math.exp (8|M0)          r235.0<1>:f   r85.0<1;1,0>:f                   {@2,$14}
        mul (8|M0)               r85.0<1>:f    r92.0<1;1,0>:f    1.442695e+00:f               {$14.src}
        mul (8|M0)               r92.0<1>:f    r20.0<1;1,0>:f    r126.0<1;1,0>:f  {Compacted}
        math.exp (8|M0)          r234.0<1>:f   r85.0<1;1,0>:f                   {@2,$8}
        add (8|M0)               acc1.0<1>:f   r5.0<1;1,0>:f     -r151.0<1;1,0>:f {Compacted}
        mul (8|M0)               r5.0<1>:f     acc3.0<1;1,0>:f   1.442695e+00:f              
        mov (8|M0)               r9.0<2>:hf    r233.0<1;1,0>:f                  {$11.dst}
        math.exp (8|M0)          r230.0<1>:f   r5.0<1;1,0>:f                    {@2,$12}
        mul (8|M0)               r5.0<1>:f     r8.0<1;1,0>:f     1.442695e+00:f               {$12.src}
        mov (8|M0)               r8.0<2>:hf    r235.0<1;1,0>:f                  {$14.dst}
        math.exp (8|M0)          r229.0<1>:f   r5.0<1;1,0>:f                    {@2,$7}
        mul (8|M0)               r5.0<1>:f     r7.0<1;1,0>:f     1.442695e+00:f               {$7.src}
        mov (8|M0)               r7.0<2>:hf    r237.0<1;1,0>:f                  {$3.dst}
        sync.nop                             null                             {Compacted,$7.dst}
        mov (8|M0)               r11.0<2>:hf   r229.0<1;1,0>:f                  {$4.src}
        math.exp (8|M0)          r228.0<1>:f   r5.0<1;1,0>:f                    {@3,$5}
        mul (8|M0)               r5.0<1>:f     r6.0<1;1,0>:f     1.442695e+00:f               {$5.src}
        mov (8|M0)               r6.0<2>:hf    r239.0<1;1,0>:f                  {$2.dst}
        math.exp (8|M0)          r227.0<1>:f   r5.0<1;1,0>:f                    {@2,$9}
        mul (8|M0)               r5.0<1>:f     acc1.0<1;1,0>:f   1.442695e+00:f               {$9.src}
        sync.nop                             null                             {Compacted,$8.src}
        mov (8|M0)               r85.0<2>:hf   r240.0<1;1,0>:f                  {$10.dst}
        mov (8|M0)               r12.0<2>:hf   r227.0<1;1,0>:f                  {$9.dst}
        math.exp (8|M0)          r225.0<1>:f   r5.0<1;1,0>:f                    {@3,$4}
        sync.nop                             null                             {Compacted,$4.src}
        mov (8|M0)               r5.0<2>:hf    r241.0<1;1,0>:f                  {$15.dst}
        mov (8|M0)               r5.1<2>:uw    r85.0<2;1,0>:uw                  {A@1}
        sync.nop                             null                             {Compacted,$1.dst}
        mov (8|M0)               r85.0<2>:hf   r238.0<1;1,0>:f                  {I@1}
        mov (8|M0)               r6.1<2>:uw    r85.0<2;1,0>:uw                  {F@1}
        sync.nop                             null                             {Compacted,$13.dst}
        mov (8|M0)               r85.0<2>:hf   r236.0<1;1,0>:f                  {I@1}
        mov (8|M0)               r7.1<2>:uw    r85.0<2;1,0>:uw                  {F@1}
        sync.nop                             null                             {Compacted,$8.dst}
        mov (8|M0)               r85.0<2>:hf   r234.0<1;1,0>:f                  {I@1}
        mov (8|M0)               r8.1<2>:uw    r85.0<2;1,0>:uw                  {F@1}
        sync.nop                             null                             {Compacted,$4.dst}
        mov (8|M0)               r85.0<2>:hf   r232.0<1;1,0>:f                  {I@1}
        mov (8|M0)               r9.1<2>:uw    r85.0<2;1,0>:uw                  {F@1}
        sync.nop                             null                             {Compacted,$12.dst}
        mov (8|M0)               r85.0<2>:hf   r230.0<1;1,0>:f                  {I@1}
        mov (8|M0)               r10.1<2>:uw   r85.0<2;1,0>:uw                  {F@1}
        sync.nop                             null                             {Compacted,$5.dst}
        mov (8|M0)               r85.0<2>:hf   r228.0<1;1,0>:f                  {I@1}
        mov (8|M0)               r11.1<2>:uw   r85.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r85.0<2>:hf   r225.0<1;1,0>:f                  {I@1}
        mov (8|M0)               r12.1<2>:uw   r85.0<2;1,0>:uw                  {F@1}
(W)     addc (1|M0)              r85.0<1>:ud   r4.4<0;1,0>:ud    r3.5<0;1,0>:ud   {AccWrEn}
(W)     add (1|M0)               r3.5<1>:d     r3.5<0;1,0>:d     1:w              
(W)     mov (1|M0)               r226.0<1>:ud  acc0.0<0;1,0>:ud                 {Compacted}
(W)     shr (1|M0)               r226.6<1>:ud  r85.0<0;1,0>:ud   20:w               {I@3}
(W)     shl (1|M0)               r3.7<1>:d     r85.0<0;1,0>:d    12:w               {Compacted}
(W)     shl (1|M0)               r3.4<1>:d     r3.5<0;1,0>:d     4:w               {I@4}
(W)     add (1|M0)               r85.1<1>:ud   r226.0<0;1,0>:ud  r4.3<0;1,0>:ud   {I@4}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r3.4<0;1,0>:ud    r3.3<0;1,0>:ud   {I@2}
(W)     shl (1|M0)               r226.0<1>:d   r85.1<0;1,0>:d    12:w               {Compacted,I@2}
(W)     or (1|M0)                r85.1<1>:d    r226.0<0;1,0>:d   r226.6<0;1,0>:d  {I@1}
(W)     addc (1|M0)              r226.0<1>:ud  r3.7<0;1,0>:ud    r226.1<0;1,0>:ud {AccWrEn}
(W)     mov (1|M0)               r85.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r226.6<2>:d   r226.0<0;1,0>:d                  {I@2}
(W)     add3 (1|M0)              r3.7<1>:ud    r85.0<0;0>:ud     r85.1<0;0>:ud     r4.7<0>:ud       {I@2}
(W)     mov (1|M0)               r226.7<2>:f   r3.7<0;1,0>:f                    {I@1}
(W)     mov (2|M0)               r86.0<1>:ud   r226.6<1;1,0>:ud                 {F@1}
(W)     addc (1|M0)              r85.0<1>:ud   r86.0<0;1,0>:ud   0x80:ud              {AccWrEn,I@1}
(W)     send.ugm (1|M0)          r153     r86     null:0  0x0            0x0240E580           {$6} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     add (1|M0)               r86.0<1>:ud   acc0.0<0;1,0>:ud  r86.1<0;1,0>:ud  {$6.src}
(W)     mov (1|M0)               r86.1<1>:ud   r86.0<0;1,0>:ud                  {I@1}
(W)     mov (1|M0)               r86.0<1>:f    r85.0<0;1,0>:f                   {Compacted,I@1}
        mul (8|M0)               r85.0<1>:f    r13.0<1;1,0>:f    r126.0<1;1,0>:f  {Compacted}
(W)     send.ugm (1|M0)          r157     r86     null:0  0x0            0x0240E580           {A@2,$15} // wr:1+0, rd:4; load.ugm.d32x32t.a64
        mul (8|M0)               r86.0<1>:f    r14.0<1;1,0>:f    r126.0<1;1,0>:f  {Compacted,$15.src}
        sync.nop                             null                             {Compacted,A@1}
        sync.allwr                           ($6,$15)                
        dpas.8x8 (8|M0)          r13:f         r85:f             r5:hf             r153.0:hf        {$5}
(W)     addc (1|M0)              r85.0<1>:ud   r226.0<0;1,0>:ud  0x100:ud              {AccWrEn,$5.src}
        mul (8|M0)               r87.0<1>:f    r23.0<1;1,0>:f    r126.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r88.0<1>:f    r24.0<1;1,0>:f    r126.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r89.0<1>:f    r25.0<1;1,0>:f    r126.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r90.0<1>:f    r26.0<1;1,0>:f    r126.0<1;1,0>:f  {Compacted}
(W)     mov (1|M0)               r86.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r85.2<2>:d    r85.0<0;1,0>:d                   {I@2}
        mul (8|M0)               r91.0<1>:f    r27.0<1;1,0>:f    r126.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r92.0<1>:f    r28.0<1;1,0>:f    r126.0<1;1,0>:f  {Compacted}
(W)     add (1|M0)               r85.3<2>:ud   r86.0<0;1,0>:ud   r3.7<0;1,0>:ud   {I@2}
(W)     mov (2|M0)               r86.0<1>:ud   r85.2<1;1,0>:ud                  {I@1}
(W)     addc (1|M0)              r85.0<1>:ud   r86.0<0;1,0>:ud   0x80:ud              {AccWrEn,I@1}
(W)     send.ugm (1|M0)          r153     r86     null:0  0x0            0x0240E580           {$11} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     add (1|M0)               r86.0<1>:ud   acc0.0<0;1,0>:ud  r86.1<0;1,0>:ud  {$11.src}
(W)     mov (1|M0)               r86.1<1>:ud   r86.0<0;1,0>:ud                  {I@1}
(W)     mov (1|M0)               r86.0<1>:f    r85.0<0;1,0>:f                   {Compacted,I@1}
        mul (8|M0)               r85.0<1>:f    r21.0<1;1,0>:f    r126.0<1;1,0>:f  {Compacted}
(W)     send.ugm (1|M0)          r157     r86     null:0  0x0            0x0240E580           {A@2,$0} // wr:1+0, rd:4; load.ugm.d32x32t.a64
        mul (8|M0)               r86.0<1>:f    r22.0<1;1,0>:f    r126.0<1;1,0>:f  {Compacted,$0.src}
        sync.nop                             null                             {Compacted,A@1}
        sync.allwr                           ($0,$11)                
        dpas.8x8 (8|M0)          r21:f         r85:f             r5:hf             r153.0:hf        {$7}
(W)     addc (1|M0)              r85.0<1>:ud   r226.0<0;1,0>:ud  0x200:ud              {AccWrEn,$7.src}
        mul (8|M0)               r87.0<1>:f    r31.0<1;1,0>:f    r126.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r88.0<1>:f    r32.0<1;1,0>:f    r126.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r89.0<1>:f    r33.0<1;1,0>:f    r126.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r90.0<1>:f    r34.0<1;1,0>:f    r126.0<1;1,0>:f  {Compacted}
(W)     mov (1|M0)               r86.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r85.2<2>:d    r85.0<0;1,0>:d                   {I@2}
        mul (8|M0)               r91.0<1>:f    r35.0<1;1,0>:f    r126.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r92.0<1>:f    r36.0<1;1,0>:f    r126.0<1;1,0>:f  {Compacted}
(W)     add (1|M0)               r85.3<2>:ud   r86.0<0;1,0>:ud   r3.7<0;1,0>:ud   {I@2}
(W)     mov (2|M0)               r86.0<1>:ud   r85.2<1;1,0>:ud                  {I@1}
(W)     addc (1|M0)              r85.0<1>:ud   r86.0<0;1,0>:ud   0x80:ud              {AccWrEn,I@1}
(W)     send.ugm (1|M0)          r153     r86     null:0  0x0            0x0240E580           {$2} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     add (1|M0)               r86.0<1>:ud   acc0.0<0;1,0>:ud  r86.1<0;1,0>:ud  {$2.src}
(W)     mov (1|M0)               r86.1<1>:ud   r86.0<0;1,0>:ud                  {I@1}
(W)     mov (1|M0)               r86.0<1>:f    r85.0<0;1,0>:f                   {Compacted,I@1}
        mul (8|M0)               r85.0<1>:f    r29.0<1;1,0>:f    r126.0<1;1,0>:f  {Compacted}
(W)     send.ugm (1|M0)          r157     r86     null:0  0x0            0x0240E580           {A@2,$1} // wr:1+0, rd:4; load.ugm.d32x32t.a64
        mul (8|M0)               r86.0<1>:f    r30.0<1;1,0>:f    r126.0<1;1,0>:f  {Compacted,$1.src}
        sync.nop                             null                             {Compacted,A@1}
        sync.allwr                           ($1,$2)                
        dpas.8x8 (8|M0)          r29:f         r85:f             r5:hf             r153.0:hf        {$12}
(W)     addc (1|M0)              r85.0<1>:ud   r226.0<0;1,0>:ud  0x300:ud              {AccWrEn,$12.src}
        mul (8|M0)               r87.0<1>:f    r39.0<1;1,0>:f    r126.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r88.0<1>:f    r40.0<1;1,0>:f    r126.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r89.0<1>:f    r41.0<1;1,0>:f    r126.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r90.0<1>:f    r42.0<1;1,0>:f    r126.0<1;1,0>:f  {Compacted}
(W)     mov (1|M0)               r86.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r85.2<2>:d    r85.0<0;1,0>:d                   {I@2}
        mul (8|M0)               r91.0<1>:f    r43.0<1;1,0>:f    r126.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r92.0<1>:f    r44.0<1;1,0>:f    r126.0<1;1,0>:f  {Compacted}
(W)     add (1|M0)               r85.3<2>:ud   r86.0<0;1,0>:ud   r3.7<0;1,0>:ud   {I@2}
(W)     mov (2|M0)               r86.0<1>:ud   r85.2<1;1,0>:ud                  {I@1}
(W)     addc (1|M0)              r85.0<1>:ud   r86.0<0;1,0>:ud   0x80:ud              {AccWrEn,I@1}
(W)     send.ugm (1|M0)          r153     r86     null:0  0x0            0x0240E580           {$10} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     add (1|M0)               r86.0<1>:ud   acc0.0<0;1,0>:ud  r86.1<0;1,0>:ud  {$10.src}
(W)     mov (1|M0)               r86.1<1>:ud   r86.0<0;1,0>:ud                  {I@1}
(W)     mov (1|M0)               r86.0<1>:f    r85.0<0;1,0>:f                   {Compacted,I@1}
        mul (8|M0)               r85.0<1>:f    r37.0<1;1,0>:f    r126.0<1;1,0>:f  {Compacted}
(W)     send.ugm (1|M0)          r157     r86     null:0  0x0            0x0240E580           {A@2,$3} // wr:1+0, rd:4; load.ugm.d32x32t.a64
        mul (8|M0)               r86.0<1>:f    r38.0<1;1,0>:f    r126.0<1;1,0>:f  {Compacted,$3.src}
        sync.nop                             null                             {Compacted,A@1}
        sync.allwr                           ($3,$10)                
        dpas.8x8 (8|M0)          r37:f         r85:f             r5:hf             r153.0:hf        {$8}
(W)     addc (1|M0)              r85.0<1>:ud   r226.0<0;1,0>:ud  0x400:ud              {AccWrEn,$8.src}
        mul (8|M0)               r87.0<1>:f    r47.0<1;1,0>:f    r126.0<1;1,0>:f  {Compacted,$14.dst}
        mul (8|M0)               r88.0<1>:f    r48.0<1;1,0>:f    r126.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r89.0<1>:f    r49.0<1;1,0>:f    r126.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r90.0<1>:f    r50.0<1;1,0>:f    r126.0<1;1,0>:f  {Compacted}
(W)     mov (1|M0)               r86.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r85.2<2>:d    r85.0<0;1,0>:d                   {I@2}
        mul (8|M0)               r91.0<1>:f    r51.0<1;1,0>:f    r126.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r92.0<1>:f    r52.0<1;1,0>:f    r126.0<1;1,0>:f  {Compacted}
(W)     add (1|M0)               r85.3<2>:ud   r86.0<0;1,0>:ud   r3.7<0;1,0>:ud   {I@2}
(W)     mov (2|M0)               r86.0<1>:ud   r85.2<1;1,0>:ud                  {I@1}
(W)     addc (1|M0)              r85.0<1>:ud   r86.0<0;1,0>:ud   0x80:ud              {AccWrEn,I@1}
(W)     send.ugm (1|M0)          r153     r86     null:0  0x0            0x0240E580           {$6} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     add (1|M0)               r86.0<1>:ud   acc0.0<0;1,0>:ud  r86.1<0;1,0>:ud  {$6.src}
(W)     mov (1|M0)               r86.1<1>:ud   r86.0<0;1,0>:ud                  {I@1}
(W)     mov (1|M0)               r86.0<1>:f    r85.0<0;1,0>:f                   {Compacted,I@1}
        mul (8|M0)               r85.0<1>:f    r45.0<1;1,0>:f    r126.0<1;1,0>:f  {Compacted}
(W)     send.ugm (1|M0)          r157     r86     null:0  0x0            0x0240E580           {A@2,$15} // wr:1+0, rd:4; load.ugm.d32x32t.a64
        mul (8|M0)               r86.0<1>:f    r46.0<1;1,0>:f    r126.0<1;1,0>:f  {Compacted,$15.src}
        sync.nop                             null                             {Compacted,A@1}
        sync.allwr                           ($6,$15)                
        dpas.8x8 (8|M0)          r45:f         r85:f             r5:hf             r153.0:hf        {$14}
(W)     addc (1|M0)              r85.0<1>:ud   r226.0<0;1,0>:ud  0x500:ud              {AccWrEn,$14.src}
        mul (8|M0)               r87.0<1>:f    r55.0<1;1,0>:f    r126.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r88.0<1>:f    r56.0<1;1,0>:f    r126.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r89.0<1>:f    r57.0<1;1,0>:f    r126.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r90.0<1>:f    r58.0<1;1,0>:f    r126.0<1;1,0>:f  {Compacted}
(W)     mov (1|M0)               r86.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r85.2<2>:d    r85.0<0;1,0>:d                   {I@2}
        mul (8|M0)               r91.0<1>:f    r59.0<1;1,0>:f    r126.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r92.0<1>:f    r60.0<1;1,0>:f    r126.0<1;1,0>:f  {Compacted}
(W)     add (1|M0)               r85.3<2>:ud   r86.0<0;1,0>:ud   r3.7<0;1,0>:ud   {I@2}
(W)     mov (2|M0)               r86.0<1>:ud   r85.2<1;1,0>:ud                  {I@1}
(W)     addc (1|M0)              r85.0<1>:ud   r86.0<0;1,0>:ud   0x80:ud              {AccWrEn,I@1}
(W)     send.ugm (1|M0)          r153     r86     null:0  0x0            0x0240E580           {$5} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     add (1|M0)               r86.0<1>:ud   acc0.0<0;1,0>:ud  r86.1<0;1,0>:ud  {$5.src}
(W)     mov (1|M0)               r86.1<1>:ud   r86.0<0;1,0>:ud                  {I@1}
(W)     mov (1|M0)               r86.0<1>:f    r85.0<0;1,0>:f                   {Compacted,I@1}
        mul (8|M0)               r85.0<1>:f    r53.0<1;1,0>:f    r126.0<1;1,0>:f  {Compacted}
(W)     send.ugm (1|M0)          r157     r86     null:0  0x0            0x0240E580           {A@2,$11} // wr:1+0, rd:4; load.ugm.d32x32t.a64
        mul (8|M0)               r86.0<1>:f    r54.0<1;1,0>:f    r126.0<1;1,0>:f  {Compacted,$11.src}
        sync.nop                             null                             {Compacted,A@1}
        sync.allwr                           ($5,$11)                
        dpas.8x8 (8|M0)          r53:f         r85:f             r5:hf             r153.0:hf        {$13}
(W)     addc (1|M0)              r85.0<1>:ud   r226.0<0;1,0>:ud  0x600:ud              {AccWrEn,$13.src}
        mul (8|M0)               r87.0<1>:f    r63.0<1;1,0>:f    r126.0<1;1,0>:f  {Compacted,$9.dst}
        mul (8|M0)               r88.0<1>:f    r64.0<1;1,0>:f    r126.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r89.0<1>:f    r65.0<1;1,0>:f    r126.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r90.0<1>:f    r66.0<1;1,0>:f    r126.0<1;1,0>:f  {Compacted}
(W)     mov (1|M0)               r86.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r85.2<2>:d    r85.0<0;1,0>:d                   {I@2}
        mul (8|M0)               r91.0<1>:f    r67.0<1;1,0>:f    r126.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r92.0<1>:f    r68.0<1;1,0>:f    r126.0<1;1,0>:f  {Compacted}
(W)     add (1|M0)               r85.3<2>:ud   r86.0<0;1,0>:ud   r3.7<0;1,0>:ud   {I@2}
(W)     mov (2|M0)               r86.0<1>:ud   r85.2<1;1,0>:ud                  {I@1}
(W)     addc (1|M0)              r85.0<1>:ud   r86.0<0;1,0>:ud   0x80:ud              {AccWrEn,I@1}
(W)     send.ugm (1|M0)          r153     r86     null:0  0x0            0x0240E580           {$0} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     add (1|M0)               r86.0<1>:ud   acc0.0<0;1,0>:ud  r86.1<0;1,0>:ud  {$0.src}
(W)     mov (1|M0)               r86.1<1>:ud   r86.0<0;1,0>:ud                  {I@1}
(W)     mov (1|M0)               r86.0<1>:f    r85.0<0;1,0>:f                   {Compacted,I@1}
        mul (8|M0)               r85.0<1>:f    r61.0<1;1,0>:f    r126.0<1;1,0>:f  {Compacted}
(W)     send.ugm (1|M0)          r157     r86     null:0  0x0            0x0240E580           {A@2,$7} // wr:1+0, rd:4; load.ugm.d32x32t.a64
        mul (8|M0)               r86.0<1>:f    r62.0<1;1,0>:f    r126.0<1;1,0>:f  {Compacted,$7.src}
        sync.nop                             null                             {Compacted,A@1}
        sync.allwr                           ($0,$7)                
        dpas.8x8 (8|M0)          r61:f         r85:f             r5:hf             r153.0:hf        {$9}
(W)     addc (1|M0)              r85.0<1>:ud   r226.0<0;1,0>:ud  0x700:ud              {AccWrEn,$9.src}
        mul (8|M0)               r87.0<1>:f    r71.0<1;1,0>:f    r126.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r88.0<1>:f    r72.0<1;1,0>:f    r126.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r89.0<1>:f    r73.0<1;1,0>:f    r126.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r90.0<1>:f    r74.0<1;1,0>:f    r126.0<1;1,0>:f  {Compacted}
(W)     mov (1|M0)               r86.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r85.2<2>:d    r85.0<0;1,0>:d                   {I@2}
        mul (8|M0)               r91.0<1>:f    r75.0<1;1,0>:f    r126.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r92.0<1>:f    r76.0<1;1,0>:f    r126.0<1;1,0>:f  {Compacted}
(W)     add (1|M0)               r85.3<2>:ud   r86.0<0;1,0>:ud   r3.7<0;1,0>:ud   {I@2}
(W)     mov (2|M0)               r86.0<1>:ud   r85.2<1;1,0>:ud                  {I@1}
(W)     addc (1|M0)              r85.0<1>:ud   r86.0<0;1,0>:ud   0x80:ud              {AccWrEn,I@1}
(W)     send.ugm (1|M0)          r153     r86     null:0  0x0            0x0240E580           {$2} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     add (1|M0)               r86.0<1>:ud   acc0.0<0;1,0>:ud  r86.1<0;1,0>:ud  {$2.src}
(W)     mov (1|M0)               r86.1<1>:ud   r86.0<0;1,0>:ud                  {I@1}
(W)     mov (1|M0)               r86.0<1>:f    r85.0<0;1,0>:f                   {Compacted,I@1}
        mul (8|M0)               r85.0<1>:f    r69.0<1;1,0>:f    r126.0<1;1,0>:f  {Compacted}
(W)     send.ugm (1|M0)          r157     r86     null:0  0x0            0x0240E580           {A@2,$1} // wr:1+0, rd:4; load.ugm.d32x32t.a64
        mul (8|M0)               r86.0<1>:f    r70.0<1;1,0>:f    r126.0<1;1,0>:f  {Compacted,$1.src}
        sync.nop                             null                             {Compacted,A@1}
        sync.allwr                           ($1,$2)                
        dpas.8x8 (8|M0)          r69:f         r85:f             r5:hf             r153.0:hf        {$4}
(W)     addc (1|M0)              r85.0<1>:ud   r226.0<0;1,0>:ud  0x800:ud              {AccWrEn,$4.src}
        mul (8|M0)               r87.0<1>:f    r79.0<1;1,0>:f    r126.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r88.0<1>:f    r80.0<1;1,0>:f    r126.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r89.0<1>:f    r81.0<1;1,0>:f    r126.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r90.0<1>:f    r82.0<1;1,0>:f    r126.0<1;1,0>:f  {Compacted}
(W)     mov (1|M0)               r86.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r85.2<2>:d    r85.0<0;1,0>:d                   {I@2}
        mul (8|M0)               r91.0<1>:f    r83.0<1;1,0>:f    r126.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r92.0<1>:f    r84.0<1;1,0>:f    r126.0<1;1,0>:f  {Compacted}
(W)     add (1|M0)               r85.3<2>:ud   r86.0<0;1,0>:ud   r3.7<0;1,0>:ud   {I@2}
(W)     mov (2|M0)               r86.0<1>:ud   r85.2<1;1,0>:ud                  {I@1}
(W)     addc (1|M0)              r85.0<1>:ud   r86.0<0;1,0>:ud   0x80:ud              {AccWrEn,I@1}
(W)     send.ugm (1|M0)          r153     r86     null:0  0x0            0x0240E580           {$12} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     add (1|M0)               r86.0<1>:ud   acc0.0<0;1,0>:ud  r86.1<0;1,0>:ud  {$12.src}
(W)     mov (1|M0)               r86.1<1>:ud   r86.0<0;1,0>:ud                  {I@1}
(W)     mov (1|M0)               r86.0<1>:f    r85.0<0;1,0>:f                   {Compacted,I@1}
        mul (8|M0)               r85.0<1>:f    r77.0<1;1,0>:f    r126.0<1;1,0>:f  {Compacted}
(W)     send.ugm (1|M0)          r157     r86     null:0  0x0            0x0240E580           {A@2,$10} // wr:1+0, rd:4; load.ugm.d32x32t.a64
        mul (8|M0)               r86.0<1>:f    r78.0<1;1,0>:f    r126.0<1;1,0>:f  {Compacted,$10.src}
        sync.nop                             null                             {Compacted,A@1}
        sync.allwr                           ($10,$12)                
        dpas.8x8 (8|M0)          r77:f         r85:f             r5:hf             r153.0:hf        {$6}
(W)     addc (1|M0)              r85.0<1>:ud   r226.0<0;1,0>:ud  0x900:ud              {AccWrEn,$6.src}
        mul (8|M0)               r87.0<1>:f    r95.0<1;1,0>:f    r126.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r88.0<1>:f    r96.0<1;1,0>:f    r126.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r89.0<1>:f    r97.0<1;1,0>:f    r126.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r90.0<1>:f    r98.0<1;1,0>:f    r126.0<1;1,0>:f  {Compacted}
(W)     mov (1|M0)               r86.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r85.2<2>:d    r85.0<0;1,0>:d                   {I@2}
        mul (8|M0)               r91.0<1>:f    r99.0<1;1,0>:f    r126.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r92.0<1>:f    r100.0<1;1,0>:f   r126.0<1;1,0>:f  {Compacted}
(W)     add (1|M0)               r85.3<2>:ud   r86.0<0;1,0>:ud   r3.7<0;1,0>:ud   {I@2}
(W)     mov (2|M0)               r86.0<1>:ud   r85.2<1;1,0>:ud                  {I@1}
(W)     addc (1|M0)              r85.0<1>:ud   r86.0<0;1,0>:ud   0x80:ud              {AccWrEn,I@1}
(W)     send.ugm (1|M0)          r153     r86     null:0  0x0            0x0240E580           {$3} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     add (1|M0)               r86.0<1>:ud   acc0.0<0;1,0>:ud  r86.1<0;1,0>:ud  {$3.src}
(W)     mov (1|M0)               r86.1<1>:ud   r86.0<0;1,0>:ud                  {I@1}
(W)     mov (1|M0)               r86.0<1>:f    r85.0<0;1,0>:f                   {Compacted,I@1}
        mul (8|M0)               r85.0<1>:f    r93.0<1;1,0>:f    r126.0<1;1,0>:f  {Compacted}
(W)     send.ugm (1|M0)          r157     r86     null:0  0x0            0x0240E580           {A@2,$8} // wr:1+0, rd:4; load.ugm.d32x32t.a64
        mul (8|M0)               r86.0<1>:f    r94.0<1;1,0>:f    r126.0<1;1,0>:f  {Compacted,$8.src}
        sync.nop                             null                             {Compacted,A@1}
        sync.allwr                           ($3,$8)                
        dpas.8x8 (8|M0)          r93:f         r85:f             r5:hf             r153.0:hf        {$15}
(W)     addc (1|M0)              r85.0<1>:ud   r226.0<0;1,0>:ud  0xA00:ud              {AccWrEn,$15.src}
        mul (8|M0)               r87.0<1>:f    r104.0<1;1,0>:f   r126.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r88.0<1>:f    r105.0<1;1,0>:f   r126.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r89.0<1>:f    r106.0<1;1,0>:f   r126.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r90.0<1>:f    r107.0<1;1,0>:f   r126.0<1;1,0>:f  {Compacted}
(W)     mov (1|M0)               r86.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r85.2<2>:d    r85.0<0;1,0>:d                   {I@2}
        mul (8|M0)               r91.0<1>:f    r108.0<1;1,0>:f   r126.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r92.0<1>:f    r109.0<1;1,0>:f   r126.0<1;1,0>:f  {Compacted}
(W)     add (1|M0)               r85.3<2>:ud   r86.0<0;1,0>:ud   r3.7<0;1,0>:ud   {I@2}
(W)     mov (2|M0)               r86.0<1>:ud   r85.2<1;1,0>:ud                  {I@1}
(W)     addc (1|M0)              r85.0<1>:ud   r86.0<0;1,0>:ud   0x80:ud              {AccWrEn,I@1}
(W)     send.ugm (1|M0)          r153     r86     null:0  0x0            0x0240E580           {$14} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     add (1|M0)               r86.0<1>:ud   acc0.0<0;1,0>:ud  r86.1<0;1,0>:ud  {$14.src}
(W)     mov (1|M0)               r86.1<1>:ud   r86.0<0;1,0>:ud                  {I@1}
(W)     mov (1|M0)               r86.0<1>:f    r85.0<0;1,0>:f                   {Compacted,I@1}
        mul (8|M0)               r85.0<1>:f    r102.0<1;1,0>:f   r126.0<1;1,0>:f  {Compacted}
(W)     send.ugm (1|M0)          r157     r86     null:0  0x0            0x0240E580           {A@2,$5} // wr:1+0, rd:4; load.ugm.d32x32t.a64
        mul (8|M0)               r86.0<1>:f    r103.0<1;1,0>:f   r126.0<1;1,0>:f  {Compacted,$5.src}
        sync.nop                             null                             {Compacted,A@1}
        sync.allwr                           ($5,$14)                
        dpas.8x8 (8|M0)          r102:f        r85:f             r5:hf             r153.0:hf        {$11}
(W)     addc (1|M0)              r85.0<1>:ud   r226.0<0;1,0>:ud  0xB00:ud              {AccWrEn,$11.src}
        mul (8|M0)               r87.0<1>:f    r112.0<1;1,0>:f   r126.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r88.0<1>:f    r113.0<1;1,0>:f   r126.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r89.0<1>:f    r114.0<1;1,0>:f   r126.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r90.0<1>:f    r115.0<1;1,0>:f   r126.0<1;1,0>:f  {Compacted}
(W)     mov (1|M0)               r86.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r85.2<2>:d    r85.0<0;1,0>:d                   {I@2}
        mul (8|M0)               r91.0<1>:f    r116.0<1;1,0>:f   r126.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r92.0<1>:f    r117.0<1;1,0>:f   r126.0<1;1,0>:f  {Compacted}
(W)     add (1|M0)               r85.3<2>:ud   r86.0<0;1,0>:ud   r3.7<0;1,0>:ud   {I@2}
(W)     mov (2|M0)               r86.0<1>:ud   r85.2<1;1,0>:ud                  {I@1}
(W)     addc (1|M0)              r85.0<1>:ud   r86.0<0;1,0>:ud   0x80:ud              {AccWrEn,I@1}
(W)     send.ugm (1|M0)          r153     r86     null:0  0x0            0x0240E580           {$13} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     add (1|M0)               r86.0<1>:ud   acc0.0<0;1,0>:ud  r86.1<0;1,0>:ud  {$13.src}
(W)     mov (1|M0)               r86.1<1>:ud   r86.0<0;1,0>:ud                  {I@1}
(W)     mov (1|M0)               r86.0<1>:f    r85.0<0;1,0>:f                   {Compacted,I@1}
        mul (8|M0)               r85.0<1>:f    r110.0<1;1,0>:f   r126.0<1;1,0>:f  {Compacted}
(W)     send.ugm (1|M0)          r157     r86     null:0  0x0            0x0240E580           {A@2,$7} // wr:1+0, rd:4; load.ugm.d32x32t.a64
        mul (8|M0)               r86.0<1>:f    r111.0<1;1,0>:f   r126.0<1;1,0>:f  {Compacted,$7.src}
        sync.nop                             null                             {Compacted,A@1}
        sync.allwr                           ($7,$13)                
        dpas.8x8 (8|M0)          r110:f        r85:f             r5:hf             r153.0:hf        {$0}
(W)     addc (1|M0)              r85.0<1>:ud   r226.0<0;1,0>:ud  0xC00:ud              {AccWrEn,$0.src}
        mul (8|M0)               r87.0<1>:f    r120.0<1;1,0>:f   r126.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r88.0<1>:f    r121.0<1;1,0>:f   r126.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r89.0<1>:f    r122.0<1;1,0>:f   r126.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r90.0<1>:f    r123.0<1;1,0>:f   r126.0<1;1,0>:f  {Compacted}
(W)     mov (1|M0)               r86.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r85.2<2>:d    r85.0<0;1,0>:d                   {I@2}
        mul (8|M0)               r91.0<1>:f    r124.0<1;1,0>:f   r126.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r92.0<1>:f    r125.0<1;1,0>:f   r126.0<1;1,0>:f  {Compacted}
(W)     add (1|M0)               r85.3<2>:ud   r86.0<0;1,0>:ud   r3.7<0;1,0>:ud   {I@2}
(W)     mov (2|M0)               r86.0<1>:ud   r85.2<1;1,0>:ud                  {I@1}
(W)     addc (1|M0)              r85.0<1>:ud   r86.0<0;1,0>:ud   0x80:ud              {AccWrEn,I@1}
(W)     send.ugm (1|M0)          r153     r86     null:0  0x0            0x0240E580           {$9} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     add (1|M0)               r86.0<1>:ud   acc0.0<0;1,0>:ud  r86.1<0;1,0>:ud  {$9.src}
(W)     mov (1|M0)               r86.1<1>:ud   r86.0<0;1,0>:ud                  {I@1}
(W)     mov (1|M0)               r86.0<1>:f    r85.0<0;1,0>:f                   {Compacted,I@1}
        mul (8|M0)               r85.0<1>:f    r118.0<1;1,0>:f   r126.0<1;1,0>:f  {Compacted}
(W)     send.ugm (1|M0)          r157     r86     null:0  0x0            0x0240E580           {A@2,$4} // wr:1+0, rd:4; load.ugm.d32x32t.a64
        mul (8|M0)               r86.0<1>:f    r119.0<1;1,0>:f   r126.0<1;1,0>:f  {Compacted,$4.src}
        sync.nop                             null                             {Compacted,A@1}
        sync.allwr                           ($4,$9)                
        dpas.8x8 (8|M0)          r118:f        r85:f             r5:hf             r153.0:hf        {$2}
(W)     addc (1|M0)              r85.0<1>:ud   r226.0<0;1,0>:ud  0xD00:ud              {AccWrEn,$2.src}
        mul (8|M0)               r87.0<1>:f    r129.0<1;1,0>:f   r126.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r88.0<1>:f    r130.0<1;1,0>:f   r126.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r89.0<1>:f    r131.0<1;1,0>:f   r126.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r90.0<1>:f    r132.0<1;1,0>:f   r126.0<1;1,0>:f  {Compacted}
(W)     mov (1|M0)               r86.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r85.2<2>:d    r85.0<0;1,0>:d                   {I@2}
        mul (8|M0)               r91.0<1>:f    r133.0<1;1,0>:f   r126.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r92.0<1>:f    r134.0<1;1,0>:f   r126.0<1;1,0>:f  {Compacted}
(W)     add (1|M0)               r85.3<2>:ud   r86.0<0;1,0>:ud   r3.7<0;1,0>:ud   {I@2}
(W)     mov (2|M0)               r86.0<1>:ud   r85.2<1;1,0>:ud                  {I@1}
(W)     addc (1|M0)              r85.0<1>:ud   r86.0<0;1,0>:ud   0x80:ud              {AccWrEn,I@1}
(W)     send.ugm (1|M0)          r153     r86     null:0  0x0            0x0240E580           {$12} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     add (1|M0)               r86.0<1>:ud   acc0.0<0;1,0>:ud  r86.1<0;1,0>:ud  {$12.src}
(W)     mov (1|M0)               r86.1<1>:ud   r86.0<0;1,0>:ud                  {I@1}
(W)     mov (1|M0)               r86.0<1>:f    r85.0<0;1,0>:f                   {Compacted,I@1}
        mul (8|M0)               r85.0<1>:f    r127.0<1;1,0>:f   r126.0<1;1,0>:f  {Compacted}
(W)     send.ugm (1|M0)          r157     r86     null:0  0x0            0x0240E580           {A@2,$6} // wr:1+0, rd:4; load.ugm.d32x32t.a64
        mul (8|M0)               r86.0<1>:f    r128.0<1;1,0>:f   r126.0<1;1,0>:f  {Compacted,$6.src}
        sync.nop                             null                             {Compacted,A@1}
        sync.allwr                           ($6,$12)                
        dpas.8x8 (8|M0)          r127:f        r85:f             r5:hf             r153.0:hf        {$1}
(W)     addc (1|M0)              r85.0<1>:ud   r226.0<0;1,0>:ud  0xE00:ud              {AccWrEn,$1.src}
        mul (8|M0)               r87.0<1>:f    r137.0<1;1,0>:f   r126.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r88.0<1>:f    r138.0<1;1,0>:f   r126.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r89.0<1>:f    r139.0<1;1,0>:f   r126.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r90.0<1>:f    r140.0<1;1,0>:f   r126.0<1;1,0>:f  {Compacted}
(W)     mov (1|M0)               r86.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r85.2<2>:d    r85.0<0;1,0>:d                   {I@2}
        mul (8|M0)               r91.0<1>:f    r141.0<1;1,0>:f   r126.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r92.0<1>:f    r142.0<1;1,0>:f   r126.0<1;1,0>:f  {Compacted}
(W)     add (1|M0)               r85.3<2>:ud   r86.0<0;1,0>:ud   r3.7<0;1,0>:ud   {I@2}
(W)     mov (2|M0)               r86.0<1>:ud   r85.2<1;1,0>:ud                  {I@1}
(W)     addc (1|M0)              r85.0<1>:ud   r86.0<0;1,0>:ud   0x80:ud              {AccWrEn,I@1}
(W)     send.ugm (1|M0)          r153     r86     null:0  0x0            0x0240E580           {$8} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     add (1|M0)               r86.0<1>:ud   acc0.0<0;1,0>:ud  r86.1<0;1,0>:ud  {$8.src}
(W)     mov (1|M0)               r86.1<1>:ud   r86.0<0;1,0>:ud                  {I@1}
(W)     mov (1|M0)               r86.0<1>:f    r85.0<0;1,0>:f                   {Compacted,I@1}
        mul (8|M0)               r85.0<1>:f    r135.0<1;1,0>:f   r126.0<1;1,0>:f  {Compacted}
(W)     send.ugm (1|M0)          r157     r86     null:0  0x0            0x0240E580           {A@2,$15} // wr:1+0, rd:4; load.ugm.d32x32t.a64
        mul (8|M0)               r86.0<1>:f    r136.0<1;1,0>:f   r126.0<1;1,0>:f  {Compacted,$15.src}
        sync.nop                             null                             {Compacted,A@1}
        sync.allwr                           ($8,$15)                
        dpas.8x8 (8|M0)          r135:f        r85:f             r5:hf             r153.0:hf        {$10}
(W)     addc (1|M0)              r85.0<1>:ud   r226.0<0;1,0>:ud  0xF00:ud              {AccWrEn,$10.src}
        mul (8|M0)               r86.0<1>:f    r144.0<1;1,0>:f   r126.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r87.0<1>:f    r145.0<1;1,0>:f   r126.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r88.0<1>:f    r146.0<1;1,0>:f   r126.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r89.0<1>:f    r147.0<1;1,0>:f   r126.0<1;1,0>:f  {Compacted}
(W)     mov (1|M0)               r226.0<1>:ud  acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r226.6<2>:d   r85.0<0;1,0>:d                   {I@2}
        mul (8|M0)               r90.0<1>:f    r148.0<1;1,0>:f   r126.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r91.0<1>:f    r149.0<1;1,0>:f   r126.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r92.0<1>:f    r150.0<1;1,0>:f   r126.0<1;1,0>:f  {Compacted}
(W)     add (1|M0)               r226.7<2>:ud  r226.0<0;1,0>:ud  r3.7<0;1,0>:ud   {I@2}
(W)     mov (2|M0)               r85.0<1>:ud   r226.6<1;1,0>:ud                 {I@1}
(W)     addc (1|M0)              r226.0<1>:ud  r85.0<0;1,0>:ud   0x80:ud              {AccWrEn,I@1}
(W)     send.ugm (1|M0)          r153     r85     null:0  0x0            0x0240E580           {$14} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     add (1|M0)               r85.0<1>:ud   acc0.0<0;1,0>:ud  r85.1<0;1,0>:ud  {$14.src}
(W)     mov (1|M0)               r85.1<1>:ud   r85.0<0;1,0>:ud                  {I@1}
(W)     mov (1|M0)               r85.0<1>:f    r226.0<0;1,0>:f                  {Compacted,I@1}
(W)     send.ugm (1|M0)          r157     r85     null:0  0x0            0x0240E580           {A@1,$5} // wr:1+0, rd:4; load.ugm.d32x32t.a64
        mul (8|M0)               r85.0<1>:f    r143.0<1;1,0>:f   r126.0<1;1,0>:f  {Compacted,$5.src}
        sync.nop                             null                             {Compacted,F@1}
        sync.allwr                           ($5,$14)                
        dpas.8x8 (8|M0)          r143:f        r85:f             r5:hf             r153.0:hf        {$3}
        add (8|M0)               acc0.0<1>:f   r241.0<1;1,0>:f   r233.0<1;1,0>:f  {Compacted}
        add (8|M0)               acc1.0<1>:f   r237.0<1;1,0>:f   r229.0<1;1,0>:f  {Compacted}
        add (8|M0)               acc2.0<1>:f   r240.0<1;1,0>:f   r232.0<1;1,0>:f  {Compacted}
        add (8|M0)               acc3.0<1>:f   r236.0<1;1,0>:f   r228.0<1;1,0>:f  {Compacted}
        add (8|M0)               acc4.0<1>:f   r239.0<1;1,0>:f   r231.0<1;1,0>:f  {Compacted}
        add (8|M0)               acc5.0<1>:f   r235.0<1;1,0>:f   r227.0<1;1,0>:f  {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        add (8|M0)               acc1.0<1>:f   r238.0<1;1,0>:f   r230.0<1;1,0>:f  {Compacted}
        add (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   acc3.0<1;1,0>:f 
        add (8|M0)               acc3.0<1>:f   r234.0<1;1,0>:f   r225.0<1;1,0>:f  {Compacted}
        add (8|M0)               acc4.0<1>:f   acc4.0<1;1,0>:f   acc5.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r126.0<1;0>:f     r242.0<1>:f     
        mov (8|M0)               r225.0<1>:f   r151.0<1;1,0>:f                  {Compacted}
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   acc3.0<1;1,0>:f 
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc2.0<1;1,0>:f 
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc4.0<1;1,0>:f 
        add (8|M0)               r242.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
(~f0.1) goto (8|M0)                          L16048                  L16048                
L16024:
        mov (8|M0)               r225.0<1>:f   r151.0<1;1,0>:f                  {Compacted}
(W)     jmpi                                 L3440                                
L16048:
        join (8|M0)                          L16120                                
L16064:
(W)     mov (1|M0)               f0.1<1>:uw    r243.2<0;1,0>:uw                
(~f0.1) goto (8|M0)                          L16120                  L16120                
L16096:
(W)     add (1|M0)               r243.0<1>:d   r243.0<0;1,0>:d   1:w               {Compacted}
(W)     jmpi                                 L2920                                
L16120:
        join (8|M0)                          L16136                                
L16136:
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r152.0<1;1,0>:ud  r2.5<0;1,0>:ud  
(~f0.0) goto (8|M0)                          L17912                  L17912                
L16168:
(W)     mul (8|M0)               acc0.0<1>:ud  r152.0<1;1,0>:ud  r2.8<0;1,0>:uw   {A@2}
        sync.nop                             null                             {Compacted,$3.src}
        math.inv (8|M0)          r87.0<1>:f    r242.0<1;1,0>:f                  {$11}
        mach (8|M0)              r2.0<1>:ud    r152.0<1;1,0>:ud  r2.4<0;1,0>:ud   {Compacted}
(W)     shl (1|M0)               r85.0<1>:d    r101.6<0;1,0>:d   9:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r4.0<0;1,0>:d                    {A@1}
        asr (8|M0)               r5.0<1>:d     r152.0<1;1,0>:d   31:w               {Compacted,$1.src}
        sync.allwr                           ($5,$11)                
        mul (8|M0)               r5.0<1>:f     r13.0<1;1,0>:f    r87.0<1;1,0>:f   {Compacted,I@1}
        shl (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted}
        mul (8|M0)               r6.0<1>:f     r14.0<1;1,0>:f    r87.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r7.0<1>:f     r15.0<1;1,0>:f    r87.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r8.0<1>:f     r16.0<1;1,0>:f    r87.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r9.0<1>:f     r17.0<1;1,0>:f    r87.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:d   r3.6<0;1,0>:d     r2.0<1;1,0>:d    {I@1}
        mul (8|M0)               r10.0<1>:f    r18.0<1;1,0>:f    r87.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r11.0<1>:f    r19.0<1;1,0>:f    r87.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r12.0<1>:f    r20.0<1;1,0>:f    r87.0<1;1,0>:f   {Compacted}
        add3 (8|M0)              r2.0<1>:d     r3.6<0;0>:d       r2.0<1;0>:d       r85.0<0>:d      
        mul (8|M0)               r4.0<1>:f     r23.0<1;1,0>:f    r87.0<1;1,0>:f   {Compacted,$7.dst}
        mul (8|M0)               r3.0<1>:f     r22.0<1;1,0>:f    r87.0<1;1,0>:f   {Compacted,I@1}
        send.ugm (8|M0)          null     r2      r5:8    a0.0        0x22004504           {ExBSO,A@3,$13} // wr:1+8, rd:0; store.ugm.d32x8.a32.bss[a0.0]
        mul (8|M0)               r2.0<1>:f     r21.0<1;1,0>:f    r87.0<1;1,0>:f   {Compacted,$13.src}
        mul (8|M0)               r5.0<1>:f     r24.0<1;1,0>:f    r87.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r6.0<1>:f     r25.0<1;1,0>:f    r87.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r7.0<1>:f     r26.0<1;1,0>:f    r87.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r8.0<1>:f     r27.0<1;1,0>:f    r87.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r9.0<1>:f     r28.0<1;1,0>:f    r87.0<1;1,0>:f   {Compacted}
        add3 (8|M0)              r10.0<1>:d    acc0.0<1;0>:d     r85.0<0;0>:d      32:w              
        send.ugm (8|M0)          null     r10     r2:8    a0.0        0x22004504           {ExBSO,A@1,$7} // wr:1+8, rd:0; store.ugm.d32x8.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$7.src}
        mul (8|M0)               r2.0<1>:f     r29.0<1;1,0>:f    r87.0<1;1,0>:f   {Compacted,$12.dst}
        mul (8|M0)               r3.0<1>:f     r30.0<1;1,0>:f    r87.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r4.0<1>:f     r31.0<1;1,0>:f    r87.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r5.0<1>:f     r32.0<1;1,0>:f    r87.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r6.0<1>:f     r33.0<1;1,0>:f    r87.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r7.0<1>:f     r34.0<1;1,0>:f    r87.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r8.0<1>:f     r35.0<1;1,0>:f    r87.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r9.0<1>:f     r36.0<1;1,0>:f    r87.0<1;1,0>:f   {Compacted}
        add3 (8|M0)              r10.0<1>:d    acc0.0<1;0>:d     r85.0<0;0>:d      64:w              
        send.ugm (8|M0)          null     r10     r2:8    a0.0        0x22004504           {ExBSO,A@1,$0} // wr:1+8, rd:0; store.ugm.d32x8.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$0.src}
        mul (8|M0)               r3.0<1>:f     r37.0<1;1,0>:f    r87.0<1;1,0>:f   {Compacted,$8.dst}
        mul (8|M0)               r4.0<1>:f     r38.0<1;1,0>:f    r87.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r5.0<1>:f     r39.0<1;1,0>:f    r87.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r6.0<1>:f     r40.0<1;1,0>:f    r87.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r7.0<1>:f     r41.0<1;1,0>:f    r87.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r8.0<1>:f     r42.0<1;1,0>:f    r87.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r9.0<1>:f     r43.0<1;1,0>:f    r87.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r10.0<1>:f    r44.0<1;1,0>:f    r87.0<1;1,0>:f   {Compacted}
        add3 (8|M0)              r2.0<1>:d     acc0.0<1;0>:d     r85.0<0;0>:d      96:w              
        send.ugm (8|M0)          null     r2      r3:8    a0.0        0x22004504           {ExBSO,A@1,$9} // wr:1+8, rd:0; store.ugm.d32x8.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$9.src}
        mul (8|M0)               r3.0<1>:f     r45.0<1;1,0>:f    r87.0<1;1,0>:f   {Compacted,$14.dst}
        mul (8|M0)               r4.0<1>:f     r46.0<1;1,0>:f    r87.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r5.0<1>:f     r47.0<1;1,0>:f    r87.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r6.0<1>:f     r48.0<1;1,0>:f    r87.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r7.0<1>:f     r49.0<1;1,0>:f    r87.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r8.0<1>:f     r50.0<1;1,0>:f    r87.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r9.0<1>:f     r51.0<1;1,0>:f    r87.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r10.0<1>:f    r52.0<1;1,0>:f    r87.0<1;1,0>:f   {Compacted}
        add3 (8|M0)              r2.0<1>:d     acc0.0<1;0>:d     r85.0<0;0>:d      128:w              
        send.ugm (8|M0)          null     r2      r3:8    a0.0        0x22004504           {ExBSO,A@1,$4} // wr:1+8, rd:0; store.ugm.d32x8.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$4.src}
        mul (8|M0)               r3.0<1>:f     r53.0<1;1,0>:f    r87.0<1;1,0>:f   {Compacted,$13.dst}
        mul (8|M0)               r4.0<1>:f     r54.0<1;1,0>:f    r87.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r5.0<1>:f     r55.0<1;1,0>:f    r87.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r6.0<1>:f     r56.0<1;1,0>:f    r87.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r7.0<1>:f     r57.0<1;1,0>:f    r87.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r8.0<1>:f     r58.0<1;1,0>:f    r87.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r9.0<1>:f     r59.0<1;1,0>:f    r87.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r10.0<1>:f    r60.0<1;1,0>:f    r87.0<1;1,0>:f   {Compacted}
        add3 (8|M0)              r2.0<1>:d     acc0.0<1;0>:d     r85.0<0;0>:d      160:w              
        send.ugm (8|M0)          null     r2      r3:8    a0.0        0x22004504           {ExBSO,A@1,$2} // wr:1+8, rd:0; store.ugm.d32x8.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$2.src}
        mul (8|M0)               r3.0<1>:f     r61.0<1;1,0>:f    r87.0<1;1,0>:f   {Compacted,$9.dst}
        mul (8|M0)               r4.0<1>:f     r62.0<1;1,0>:f    r87.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r5.0<1>:f     r63.0<1;1,0>:f    r87.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r6.0<1>:f     r64.0<1;1,0>:f    r87.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r7.0<1>:f     r65.0<1;1,0>:f    r87.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r8.0<1>:f     r66.0<1;1,0>:f    r87.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r9.0<1>:f     r67.0<1;1,0>:f    r87.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r10.0<1>:f    r68.0<1;1,0>:f    r87.0<1;1,0>:f   {Compacted}
        add3 (8|M0)              r2.0<1>:d     acc0.0<1;0>:d     r85.0<0;0>:d      192:w              
        send.ugm (8|M0)          null     r2      r3:8    a0.0        0x22004504           {ExBSO,A@1,$12} // wr:1+8, rd:0; store.ugm.d32x8.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$12.src}
        mul (8|M0)               r3.0<1>:f     r69.0<1;1,0>:f    r87.0<1;1,0>:f   {Compacted,$4.dst}
        mul (8|M0)               r4.0<1>:f     r70.0<1;1,0>:f    r87.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r5.0<1>:f     r71.0<1;1,0>:f    r87.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r6.0<1>:f     r72.0<1;1,0>:f    r87.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r7.0<1>:f     r73.0<1;1,0>:f    r87.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r8.0<1>:f     r74.0<1;1,0>:f    r87.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r9.0<1>:f     r75.0<1;1,0>:f    r87.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r10.0<1>:f    r76.0<1;1,0>:f    r87.0<1;1,0>:f   {Compacted}
        add3 (8|M0)              r2.0<1>:d     acc0.0<1;0>:d     r85.0<0;0>:d      224:w              
        send.ugm (8|M0)          null     r2      r3:8    a0.0        0x22004504           {ExBSO,A@1,$6} // wr:1+8, rd:0; store.ugm.d32x8.a32.bss[a0.0]
        mul (8|M0)               r3.0<1>:f     r77.0<1;1,0>:f    r87.0<1;1,0>:f   {Compacted,$6.dst}
        mul (8|M0)               r4.0<1>:f     r78.0<1;1,0>:f    r87.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r5.0<1>:f     r79.0<1;1,0>:f    r87.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r6.0<1>:f     r80.0<1;1,0>:f    r87.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r7.0<1>:f     r81.0<1;1,0>:f    r87.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r8.0<1>:f     r82.0<1;1,0>:f    r87.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r9.0<1>:f     r83.0<1;1,0>:f    r87.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r10.0<1>:f    r84.0<1;1,0>:f    r87.0<1;1,0>:f   {Compacted}
        add3 (8|M0)              r2.0<1>:d     acc0.0<1;0>:d     r85.0<0;0>:d      256:w              
        send.ugm (8|M0)          null     r2      r3:8    a0.0        0x22004504           {ExBSO,A@1,$1} // wr:1+8, rd:0; store.ugm.d32x8.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$1.src}
        mul (8|M0)               r3.0<1>:f     r93.0<1;1,0>:f    r87.0<1;1,0>:f   {Compacted,$15.dst}
        mul (8|M0)               r4.0<1>:f     r94.0<1;1,0>:f    r87.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r5.0<1>:f     r95.0<1;1,0>:f    r87.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r6.0<1>:f     r96.0<1;1,0>:f    r87.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r7.0<1>:f     r97.0<1;1,0>:f    r87.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r8.0<1>:f     r98.0<1;1,0>:f    r87.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r9.0<1>:f     r99.0<1;1,0>:f    r87.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r10.0<1>:f    r100.0<1;1,0>:f   r87.0<1;1,0>:f   {Compacted}
        add3 (8|M0)              r2.0<1>:d     acc0.0<1;0>:d     r85.0<0;0>:d      288:w              
        send.ugm (8|M0)          null     r2      r3:8    a0.0        0x22004504           {ExBSO,A@1,$8} // wr:1+8, rd:0; store.ugm.d32x8.a32.bss[a0.0]
        mul (8|M0)               r3.0<1>:f     r102.0<1;1,0>:f   r87.0<1;1,0>:f   {Compacted,$8.src}
        mul (8|M0)               r4.0<1>:f     r103.0<1;1,0>:f   r87.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r5.0<1>:f     r104.0<1;1,0>:f   r87.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r6.0<1>:f     r105.0<1;1,0>:f   r87.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r7.0<1>:f     r106.0<1;1,0>:f   r87.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r8.0<1>:f     r107.0<1;1,0>:f   r87.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r9.0<1>:f     r108.0<1;1,0>:f   r87.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r10.0<1>:f    r109.0<1;1,0>:f   r87.0<1;1,0>:f   {Compacted}
        add3 (8|M0)              r2.0<1>:d     acc0.0<1;0>:d     r85.0<0;0>:d      320:w              
        send.ugm (8|M0)          null     r2      r3:8    a0.0        0x22004504           {ExBSO,A@1,$15} // wr:1+8, rd:0; store.ugm.d32x8.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$15.src}
        mul (8|M0)               r3.0<1>:f     r110.0<1;1,0>:f   r87.0<1;1,0>:f   {Compacted,$0.dst}
        mul (8|M0)               r4.0<1>:f     r111.0<1;1,0>:f   r87.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r5.0<1>:f     r112.0<1;1,0>:f   r87.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r6.0<1>:f     r113.0<1;1,0>:f   r87.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r7.0<1>:f     r114.0<1;1,0>:f   r87.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r8.0<1>:f     r115.0<1;1,0>:f   r87.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r9.0<1>:f     r116.0<1;1,0>:f   r87.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r10.0<1>:f    r117.0<1;1,0>:f   r87.0<1;1,0>:f   {Compacted}
        add3 (8|M0)              r2.0<1>:d     acc0.0<1;0>:d     r85.0<0;0>:d      352:w              
        send.ugm (8|M0)          null     r2      r3:8    a0.0        0x22004504           {ExBSO,A@1,$10} // wr:1+8, rd:0; store.ugm.d32x8.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$10.src}
        mul (8|M0)               r3.0<1>:f     r118.0<1;1,0>:f   r87.0<1;1,0>:f   {Compacted,$2.dst}
        mul (8|M0)               r4.0<1>:f     r119.0<1;1,0>:f   r87.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r5.0<1>:f     r120.0<1;1,0>:f   r87.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r6.0<1>:f     r121.0<1;1,0>:f   r87.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r7.0<1>:f     r122.0<1;1,0>:f   r87.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r8.0<1>:f     r123.0<1;1,0>:f   r87.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r9.0<1>:f     r124.0<1;1,0>:f   r87.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r10.0<1>:f    r125.0<1;1,0>:f   r87.0<1;1,0>:f   {Compacted}
        add3 (8|M0)              r2.0<1>:d     acc0.0<1;0>:d     r85.0<0;0>:d      384:w              
        send.ugm (8|M0)          null     r2      r3:8    a0.0        0x22004504           {ExBSO,A@1,$14} // wr:1+8, rd:0; store.ugm.d32x8.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$14.src}
        mul (8|M0)               r3.0<1>:f     r127.0<1;1,0>:f   r87.0<1;1,0>:f   {Compacted,$1.dst}
        mul (8|M0)               r4.0<1>:f     r128.0<1;1,0>:f   r87.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r5.0<1>:f     r129.0<1;1,0>:f   r87.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r6.0<1>:f     r130.0<1;1,0>:f   r87.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r7.0<1>:f     r131.0<1;1,0>:f   r87.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r8.0<1>:f     r132.0<1;1,0>:f   r87.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r9.0<1>:f     r133.0<1;1,0>:f   r87.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r10.0<1>:f    r134.0<1;1,0>:f   r87.0<1;1,0>:f   {Compacted}
        add3 (8|M0)              r2.0<1>:d     acc0.0<1;0>:d     r85.0<0;0>:d      416:w              
        send.ugm (8|M0)          null     r2      r3:8    a0.0        0x22004504           {ExBSO,A@1,$5} // wr:1+8, rd:0; store.ugm.d32x8.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$5.src}
        mul (8|M0)               r3.0<1>:f     r135.0<1;1,0>:f   r87.0<1;1,0>:f   {Compacted,$10.dst}
        mul (8|M0)               r4.0<1>:f     r136.0<1;1,0>:f   r87.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r5.0<1>:f     r137.0<1;1,0>:f   r87.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r6.0<1>:f     r138.0<1;1,0>:f   r87.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r7.0<1>:f     r139.0<1;1,0>:f   r87.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r8.0<1>:f     r140.0<1;1,0>:f   r87.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r9.0<1>:f     r141.0<1;1,0>:f   r87.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r10.0<1>:f    r142.0<1;1,0>:f   r87.0<1;1,0>:f   {Compacted}
        add3 (8|M0)              r2.0<1>:d     acc0.0<1;0>:d     r85.0<0;0>:d      448:w              
        send.ugm (8|M0)          null     r2      r3:8    a0.0        0x22004504           {ExBSO,A@1,$3} // wr:1+8, rd:0; store.ugm.d32x8.a32.bss[a0.0]
        mul (8|M0)               r3.0<1>:f     r143.0<1;1,0>:f   r87.0<1;1,0>:f   {Compacted,$3.dst}
        mul (8|M0)               r4.0<1>:f     r144.0<1;1,0>:f   r87.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r5.0<1>:f     r145.0<1;1,0>:f   r87.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r6.0<1>:f     r146.0<1;1,0>:f   r87.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r7.0<1>:f     r147.0<1;1,0>:f   r87.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r8.0<1>:f     r148.0<1;1,0>:f   r87.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r9.0<1>:f     r149.0<1;1,0>:f   r87.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r10.0<1>:f    r150.0<1;1,0>:f   r87.0<1;1,0>:f   {Compacted}
        add3 (8|M0)              r2.0<1>:d     acc0.0<1;0>:d     r85.0<0;0>:d      480:w              
        send.ugm (8|M0)          null     r2      r3:8    a0.0        0x22004504           {ExBSO,A@1,$11} // wr:1+8, rd:0; store.ugm.d32x8.a32.bss[a0.0]
L17912:
        join (8|M0)                          L17928                                
L17928:
(W)     mov (8|M0)               r240.0<1>:f   r101.0<1;1,0>:f                  {Compacted}
(W)     send.gtwy (1|M0)         null     r240    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L17952:
(W)     mov (16|M0)              null<1>:ud    0xC6070553:ud                             
(W)     mov (16|M0)              null<1>:ud    0x28BCF6C0:ud                             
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
