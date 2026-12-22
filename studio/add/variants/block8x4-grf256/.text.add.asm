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
(W)     mov (8|M0)               r254.0<1>:ud  r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.allwr                           ($0,$1)                
        mov (16|M0)              r2.0<1>:d     r1.0<1;1,0>:uw                   {A@1}
        mov (16|M0)              r7.0<1>:d     0:w                              
(W)     mul (1|M0)               acc0.0<1>:ud  r4.3<0;1,0>:ud    r254.2<0;1,0>:uw {I@4}
        mov (8|M0)               r9.0<2>:d     r2.0<1;1,0>:d                    {I@3}
(W)     mov (8|M0)               r18.0<1>:w    0x76543210:v                              
        mov (8|M0)               r9.1<2>:d     r7.0<1;1,0>:d                    {I@4}
(W)     mach (1|M0)              r12.0<1>:ud   r4.3<0;1,0>:ud    r254.1<0;1,0>:ud {AccWrEn}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r13.0<2>:f    r9.0<0;1,0>:f                    {Compacted,I@5}
        mov (8|M8)               r250.0<2>:d   r3.0<1;1,0>:d                   
(W)     mov (1|M0)               r13.1<2>:f    r9.1<0;1,0>:f                    {Compacted,I@4}
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (8|M0)               r255.0<1>:f   r254.0<1;1,0>:f                  {Compacted}
(W)     add (8|M0)               r18.8<1>:w    r18.0<1;1,0>:w    8:w              
        mov (8|M8)               r250.1<2>:d   r8.0<1;1,0>:d                   
(W)     mov (2|M0)               r14.0<1>:f    r13.0<1;1,0>:f                   {Compacted,F@2}
(W)     addc (1|M0)              r15.0<1>:ud   r11.0<0;1,0>:ud   r14.0<0;1,0>:ud  {AccWrEn,A@1}
(W)     mov (1|M0)               r16.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r17.0<1>:ud   r15.0<0;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     add3 (1|M0)              r252.0<1>:ud  r16.0<0;0>:ud     r12.0<0;0>:ud     r14.1<0>:ud      {I@2}
(W)     add (1|M0)               r19.0<1>:d    r17.0<0;1,0>:d    -r18.0<0;1,0>:uw {I@2}
(W)     mov (1|M0)               r253.0<1>:ud  acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r20.0<1>:d    r19.0<0;1,0>:d    5:w               {Compacted,I@2}
(W)     shl (1|M0)               r21.0<1>:d    r20.0<0;1,0>:d    2:w               {Compacted,I@1}
(W)     add (1|M0)               r22.0<1>:d    r5.4<0;1,0>:d     r21.0<0;1,0>:d   {Compacted,I@1}
(W)     add3 (1|M0)              r24.0<1>:d    r5.4<0;0>:d       r21.0<0;0>:d      512:w              
(W)     add3 (1|M0)              r26.0<1>:d    r5.4<0;0>:d       r21.0<0;0>:d      1024:w              
(W)     add3 (1|M0)              r28.0<1>:d    r5.4<0;0>:d       r21.0<0;0>:d      1536:w              
(W)     add (1|M0)               r23.0<1>:d    r5.5<0;1,0>:d     r21.0<0;1,0>:d   {Compacted}
(W)     add (1|M0)               r30.0<1>:ud   r22.0<0;1,0>:ud   0x80:uw              {I@5}
(W)     add (1|M0)               r31.0<1>:ud   r22.0<0;1,0>:ud   0x100:uw             
(W)     add (1|M0)               r32.0<1>:ud   r22.0<0;1,0>:ud   0x180:uw             
(W)     add (1|M0)               r36.0<1>:ud   r24.0<0;1,0>:ud   0x80:uw              {I@7}
(W)     add (1|M0)               r37.0<1>:ud   r24.0<0;1,0>:ud   0x100:uw             
(W)     add (1|M0)               r38.0<1>:ud   r24.0<0;1,0>:ud   0x180:uw             
(W)     add (1|M0)               r42.0<1>:ud   r26.0<0;1,0>:ud   0x80:uw              {I@7}
(W)     add (1|M0)               r43.0<1>:ud   r26.0<0;1,0>:ud   0x100:uw             
(W)     add (1|M0)               r44.0<1>:ud   r26.0<0;1,0>:ud   0x180:uw             
(W)     add (1|M0)               r48.0<1>:ud   r28.0<0;1,0>:ud   0x80:uw              {I@7}
(W)     add (1|M0)               r49.0<1>:ud   r28.0<0;1,0>:ud   0x100:uw             
(W)     add (1|M0)               r50.0<1>:ud   r28.0<0;1,0>:ud   0x180:uw             
(W)     send.ugm (1|M0)          r54      r22     null:0  a0.0        0x2240E500           {ExBSO,$3} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r70      r24     null:0  a0.0        0x2240E500           {ExBSO,$4} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r86      r26     null:0  a0.0        0x2240E500           {ExBSO,$5} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r102     r28     null:0  a0.0        0x2240E500           {ExBSO,$6} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r58      r30     null:0  a0.0        0x2240E500           {ExBSO,$7} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r62      r31     null:0  a0.0        0x2240E500           {ExBSO,A@7,$8} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r66      r32     null:0  a0.0        0x2240E500           {ExBSO,A@7,$9} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r74      r36     null:0  a0.0        0x2240E500           {ExBSO,A@7,$10} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r78      r37     null:0  a0.0        0x2240E500           {ExBSO,A@7,$11} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r82      r38     null:0  a0.0        0x2240E500           {ExBSO,A@7,$12} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r90      r42     null:0  a0.0        0x2240E500           {ExBSO,A@6,$13} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r94      r43     null:0  a0.0        0x2240E500           {ExBSO,A@5,$14} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r98      r44     null:0  a0.0        0x2240E500           {ExBSO,A@4,$15} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r106     r48     null:0  a0.0        0x2240E500           {ExBSO,A@3,$0} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r110     r49     null:0  a0.0        0x2240E500           {ExBSO,A@2,$1} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r114     r50     null:0  a0.0        0x2240E500           {ExBSO,A@1,$2} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     add3 (1|M0)              r25.0<1>:d    r5.5<0;0>:d       r21.0<0;0>:d      512:w              
(W)     mov (1|M0)               a0.0<1>:ud    r6.0<0;1,0>:d                    {A@1}
(W)     add3 (1|M0)              r27.0<1>:d    r5.5<0;0>:d       r21.0<0;0>:d      1024:w              
(W)     add (1|M0)               r33.0<1>:ud   r23.0<0;1,0>:ud   0x80:uw             
(W)     add3 (1|M0)              r29.0<1>:d    r5.5<0;0>:d       r21.0<0;0>:d      1536:w              
(W)     add (1|M0)               r34.0<1>:ud   r23.0<0;1,0>:ud   0x100:uw             
(W)     add (1|M0)               r35.0<1>:ud   r23.0<0;1,0>:ud   0x180:uw             
(W)     add (1|M0)               r39.0<1>:ud   r25.0<0;1,0>:ud   0x80:uw              {I@7}
(W)     add (1|M0)               r40.0<1>:ud   r25.0<0;1,0>:ud   0x100:uw             
(W)     add (1|M0)               r41.0<1>:ud   r25.0<0;1,0>:ud   0x180:uw             
(W)     add (1|M0)               r45.0<1>:ud   r27.0<0;1,0>:ud   0x80:uw              {I@7}
(W)     send.ugm (1|M0)          r118     r23     null:0  a0.0        0x2240E500           {ExBSO,$3} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r122     r33     null:0  a0.0        0x2240E500           {ExBSO,A@7,$4} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     add (1|M0)               r46.0<1>:ud   r27.0<0;1,0>:ud   0x100:uw             
(W)     add (1|M0)               r47.0<1>:ud   r27.0<0;1,0>:ud   0x180:uw             
(W)     send.ugm (1|M0)          r126     r34     null:0  a0.0        0x2240E500           {ExBSO,A@7,$5} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r130     r35     null:0  a0.0        0x2240E500           {ExBSO,A@7,$6} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     add (1|M0)               r51.0<1>:ud   r29.0<0;1,0>:ud   0x80:uw             
(W)     send.ugm (1|M0)          r134     r25     null:0  a0.0        0x2240E500           {ExBSO,$7} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r138     r39     null:0  a0.0        0x2240E500           {ExBSO,A@7,$8} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     add (1|M0)               r52.0<1>:ud   r29.0<0;1,0>:ud   0x100:uw             
(W)     add (1|M0)               r53.0<1>:ud   r29.0<0;1,0>:ud   0x180:uw             
(W)     send.ugm (1|M0)          r142     r40     null:0  a0.0        0x2240E500           {ExBSO,A@7,$9} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r146     r41     null:0  a0.0        0x2240E500           {ExBSO,A@7,$10} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r150     r27     null:0  a0.0        0x2240E500           {ExBSO,$11} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r154     r45     null:0  a0.0        0x2240E500           {ExBSO,A@6,$12} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r158     r46     null:0  a0.0        0x2240E500           {ExBSO,A@5,$13} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r162     r47     null:0  a0.0        0x2240E500           {ExBSO,A@4,$14} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r166     r29     null:0  a0.0        0x2240E500           {ExBSO,$15} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r170     r51     null:0  a0.0        0x2240E500           {ExBSO,A@3,$0} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r174     r52     null:0  a0.0        0x2240E500           {ExBSO,A@2,$1} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r178     r53     null:0  a0.0        0x2240E500           {ExBSO,A@1,$2} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     add (1|M0)               r182.0<1>:d   r5.6<0;1,0>:d     r21.0<0;1,0>:d   {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.1<0;1,0>:d                    {A@1}
(W)     add3 (1|M0)              r183.0<1>:d   r5.6<0;0>:d       r21.0<0;0>:d      512:w              
(W)     add3 (1|M0)              r184.0<1>:d   r5.6<0;0>:d       r21.0<0;0>:d      1024:w              
(W)     add3 (1|M0)              r185.0<1>:d   r5.6<0;0>:d       r21.0<0;0>:d      1536:w              
(W)     add (1|M0)               r2.0<1>:ud    r182.0<0;1,0>:ud  0x100:uw              {I@5}
(W)     add (1|M0)               r6.0<1>:ud    r253.0<0;1,0>:ud  r252.0<0;1,0>:ud {Compacted}
(W)     add (1|M0)               r3.0<1>:ud    r183.0<0;1,0>:ud  0x100:uw              {I@5}
(W)     add (1|M0)               r4.0<1>:ud    r184.0<0;1,0>:ud  0x100:uw              {I@5}
(W)     add (1|M0)               r5.0<1>:ud    r185.0<0;1,0>:ud  0x100:uw              {I@5}
        add (16|M0)              r186.0<1>:f   r54.0<1;1,0>:f    r118.0<1;1,0>:f  {Compacted,$3.dst}
        add (16|M0)              r188.0<1>:f   r56.0<1;1,0>:f    r120.0<1;1,0>:f  {Compacted}
        sync.nop                             null                             {Compacted,$4.dst}
        add (16|M0)              r190.0<1>:f   r58.0<1;1,0>:f    r122.0<1;1,0>:f  {Compacted,$7.dst}
        add (16|M0)              r192.0<1>:f   r60.0<1;1,0>:f    r124.0<1;1,0>:f  {Compacted}
        sync.nop                             null                             {Compacted,$5.dst}
        add (16|M0)              r194.0<1>:f   r62.0<1;1,0>:f    r126.0<1;1,0>:f  {Compacted,$8.dst}
        add (16|M0)              r196.0<1>:f   r64.0<1;1,0>:f    r128.0<1;1,0>:f  {Compacted}
        sync.nop                             null                             {Compacted,$6.dst}
        add (16|M0)              r198.0<1>:f   r66.0<1;1,0>:f    r130.0<1;1,0>:f  {Compacted,$9.dst}
        add (16|M0)              r200.0<1>:f   r68.0<1;1,0>:f    r132.0<1;1,0>:f  {Compacted}
        add (16|M0)              r202.0<1>:f   r70.0<1;1,0>:f    r134.0<1;1,0>:f  {Compacted,$7.dst}
        add (16|M0)              r204.0<1>:f   r72.0<1;1,0>:f    r136.0<1;1,0>:f  {Compacted}
        sync.nop                             null                             {Compacted,$8.dst}
        add (16|M0)              r206.0<1>:f   r74.0<1;1,0>:f    r138.0<1;1,0>:f  {Compacted,$10.dst}
        add (16|M0)              r208.0<1>:f   r76.0<1;1,0>:f    r140.0<1;1,0>:f  {Compacted}
        sync.nop                             null                             {Compacted,$9.dst}
        add (16|M0)              r210.0<1>:f   r78.0<1;1,0>:f    r142.0<1;1,0>:f  {Compacted,$11.dst}
        add (16|M0)              r212.0<1>:f   r80.0<1;1,0>:f    r144.0<1;1,0>:f  {Compacted}
        sync.nop                             null                             {Compacted,$10.dst}
        add (16|M0)              r214.0<1>:f   r82.0<1;1,0>:f    r146.0<1;1,0>:f  {Compacted,$12.dst}
        add (16|M0)              r216.0<1>:f   r84.0<1;1,0>:f    r148.0<1;1,0>:f  {Compacted}
        add (16|M0)              r218.0<1>:f   r86.0<1;1,0>:f    r150.0<1;1,0>:f  {Compacted,$11.dst}
        add (16|M0)              r220.0<1>:f   r88.0<1;1,0>:f    r152.0<1;1,0>:f  {Compacted}
        sync.nop                             null                             {Compacted,$12.dst}
        add (16|M0)              r222.0<1>:f   r90.0<1;1,0>:f    r154.0<1;1,0>:f  {Compacted,$13.dst}
        add (16|M0)              r224.0<1>:f   r92.0<1;1,0>:f    r156.0<1;1,0>:f  {Compacted}
(W)     send.ugm (1|M0)          null     r182    r186:8  a0.0        0x2200E704           {ExBSO,$3} // wr:1+8, rd:0; store.ugm.d64x32t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$13.dst}
        add (16|M0)              r226.0<1>:f   r94.0<1;1,0>:f    r158.0<1;1,0>:f  {Compacted,$14.dst}
        add (16|M0)              r228.0<1>:f   r96.0<1;1,0>:f    r160.0<1;1,0>:f  {Compacted}
        sync.nop                             null                             {Compacted,$14.dst}
        add (16|M0)              r230.0<1>:f   r98.0<1;1,0>:f    r162.0<1;1,0>:f  {Compacted,$15.dst}
        add (16|M0)              r232.0<1>:f   r100.0<1;1,0>:f   r164.0<1;1,0>:f  {Compacted}
        sync.nop                             null                             {Compacted,I@5}
(W)     send.ugm (1|M0)          null     r2      r194:8  a0.0        0x2200E704           {ExBSO,$4} // wr:1+8, rd:0; store.ugm.d64x32t.a32.bss[a0.0]
        add (16|M0)              r234.0<1>:f   r102.0<1;1,0>:f   r166.0<1;1,0>:f  {Compacted,$15.dst}
        add (16|M0)              r236.0<1>:f   r104.0<1;1,0>:f   r168.0<1;1,0>:f  {Compacted}
        add (16|M0)              r238.0<1>:f   r106.0<1;1,0>:f   r170.0<1;1,0>:f  {Compacted,$0.dst}
        add (16|M0)              r240.0<1>:f   r108.0<1;1,0>:f   r172.0<1;1,0>:f  {Compacted}
(W)     send.ugm (1|M0)          null     r183    r202:8  a0.0        0x2200E704           {ExBSO,$5} // wr:1+8, rd:0; store.ugm.d64x32t.a32.bss[a0.0]
        add (16|M0)              r242.0<1>:f   r110.0<1;1,0>:f   r174.0<1;1,0>:f  {Compacted,$1.dst}
        add (16|M0)              r244.0<1>:f   r112.0<1;1,0>:f   r176.0<1;1,0>:f  {Compacted}
        add (16|M0)              r246.0<1>:f   r114.0<1;1,0>:f   r178.0<1;1,0>:f  {Compacted,$2.dst}
        add (16|M0)              r248.0<1>:f   r116.0<1;1,0>:f   r180.0<1;1,0>:f  {Compacted}
        sync.nop                             null                             {Compacted,I@3}
(W)     send.ugm (1|M0)          null     r3      r210:8  a0.0        0x2200E704           {ExBSO,$7} // wr:1+8, rd:0; store.ugm.d64x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r184    r218:8  a0.0        0x2200E704           {ExBSO,$8} // wr:1+8, rd:0; store.ugm.d64x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r4      r226:8  a0.0        0x2200E704           {ExBSO,A@2,$9} // wr:1+8, rd:0; store.ugm.d64x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r185    r234:8  a0.0        0x2200E704           {ExBSO,A@5,$10} // wr:1+8, rd:0; store.ugm.d64x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r5      r242:8  a0.0        0x2200E704           {ExBSO,A@1,$11} // wr:1+8, rd:0; store.ugm.d64x32t.a32.bss[a0.0]
(W)     send.gtwy (1|M0)         null     r255    null:0  0x0            0x02000010           {EOT} // wr:1+0, rd:0; end of thread
L2288:
(W)     mov (16|M0)              null<1>:ud    0xF104899A:ud                             
(W)     mov (16|M0)              null<1>:ud    0x4B9E3446:ud                             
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
