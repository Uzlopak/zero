// moe_router_block as the shipped .cl compiled with -cl-intel-256-GRF-per-thread (256 GRF); not hand-edited.
L0:
(W)     mov (8|M0)               r255.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r255.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r255.2<1>:ud  r255.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r255    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r3.0<1>:ud    r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     shl (1|M0)               r2.4<1>:d     r3.1<0;1,0>:d     4:w               {A@1}
(W)     shl (1|M0)               r2.5<1>:d     r3.8<0;1,0>:ub    1:w              
(W)     and (1|M0)               r2.3<1>:d     r1.7<0;1,0>:d     2147483647:d              
(W)     add (1|M0)               r2.6<1>:d     r2.4<0;1,0>:d     r2.5<0;1,0>:d    {I@2}
(W)     cmp (16|M0)   (lt)f1.1   null<1>:d     r2.6<0;1,0>:ud    r2.3<0;1,0>:ud   {I@1}
(~f1.1) goto (16|M0)                         L2952                  L2952                
L208:
(W)     add (1|M0)               r2.7<1>:d     r2.3<0;1,0>:d     -1:w              
(W)     or (1|M0)                r5.1<1>:d     r2.6<0;1,0>:d     1:w              
(W)     cmp (16|M0)   (lt)f1.0   null<1>:d     r1.6<0;1,0>:ud    0x80:uw             
(W)     mov (8|M0)               r4.0<1>:w     0x76543210:v                              
(W)     sel (1|M0)    (lt)f0.0   r5.0<1>:ud    r2.6<0;1,0>:ud    r2.7<0;1,0>:ud   {I@4}
(W)     sel (1|M0)    (lt)f0.0   r5.2<1>:ud    r5.1<0;1,0>:ud    r2.7<0;1,0>:ud   {I@4}
(W)     add (8|M0)               r4.8<1>:w     r4.0<1;1,0>:w     8:w               {I@3}
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r1.12<0;1,0>:uw  {Compacted,I@3}
(W)     mach (1|M0)              r6.0<1>:d     r5.0<0;1,0>:d     r1.6<0;1,0>:d    {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r5.2<0;1,0>:d     r1.12<0;1,0>:uw  {I@4}
(W)     mach (1|M0)              r7.0<1>:d     r5.2<0;1,0>:d     r1.6<0;1,0>:d   
(~f1.0) goto (16|M0)                         L440                  L440                
L384:
        mov (16|M0)              r8.0<1>:ud    0x0:ud                             
        mov (16|M0)              r10.0<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r6.4<1>:d     0:w                              
        goto (16|M0)                         L440                  L2200                
L440:
        join (16|M0)                         L2200                                
L456:
(W)     cmp (16|M0)   (gt)f1.0   null<1>:d     r1.7<0;1,0>:d     -1:w              
        mov (16|M0)              r12.0<1>:d    r4.0<1;1,0>:uw                   {I@7}
        mov (16|M0)              r8.0<1>:f     0.0:f                               {Compacted,I@6}
        mov (16|M0)              r10.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r5.3<1>:d     128:w                              
(W)     mov (1|M0)               r6.4<1>:d     0:w                              
L536:
(W)     shl (1|M0)               r30.0<1>:d    r6.4<0;1,0>:d     2:w               {Compacted,I@1}
(W)     mov (1|M0)               a0.0<1>:ud    r2.0<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r31.0<1>:ud   r30.0<0;1,0>:ud   0x80:uw              {I@2}
(W)     add (1|M0)               r32.0<1>:ud   r30.0<0;1,0>:ud   0x100:uw             
(W)     add (1|M0)               r33.0<1>:ud   r30.0<0;1,0>:ud   0x180:uw             
(W)     send.ugm (1|M0)          r14      r30     null:0  a0.0        0x2240E500           {ExBSO,$1} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r18      r31     null:0  a0.0        0x2240E500           {ExBSO,A@3,$2} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r22      r32     null:0  a0.0        0x2240E500           {ExBSO,A@2,$3} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r26      r33     null:0  a0.0        0x2240E500           {ExBSO,A@1,$4} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(f1.0)  goto (16|M0)                         L1504                  L1504                
L688:
        add (16|M0)              r34.0<1>:d    r6.0<0;1,0>:d     r12.0<1;1,0>:d   {Compacted}
        add (16|M0)              r100.0<1>:d   r7.0<0;1,0>:d     r12.0<1;1,0>:d   {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r2.1<0;1,0>:d                    {A@1}
        shl (16|M0)              r36.0<1>:d    r34.0<1;1,0>:d    1:w               {Compacted,I@3}
        shl (16|M0)              r102.0<1>:d   r100.0<1;1,0>:d   1:w               {Compacted,I@3}
        add (16|M0)              r42.0<1>:d    r36.0<1;1,0>:d    32:w               {Compacted,I@2}
        add (16|M0)              r64.0<1>:d    r36.0<1;1,0>:d    64:w               {Compacted}
        add (16|M0)              r70.0<1>:d    r36.0<1;1,0>:d    96:w               {Compacted}
        add (16|M0)              r76.0<1>:d    r36.0<1;1,0>:d    128:w               {Compacted}
        add (16|M0)              r82.0<1>:d    r36.0<1;1,0>:d    160:w               {Compacted}
        add (16|M0)              r88.0<1>:d    r36.0<1;1,0>:d    192:w               {Compacted}
        add (16|M0)              r94.0<1>:d    r36.0<1;1,0>:d    224:w               {Compacted}
        add (16|M0)              r108.0<1>:d   r102.0<1;1,0>:d   32:w               {Compacted,I@7}
        add (16|M0)              r130.0<1>:d   r102.0<1;1,0>:d   64:w               {Compacted}
        add (16|M0)              r136.0<1>:d   r102.0<1;1,0>:d   96:w               {Compacted}
        add (16|M0)              r142.0<1>:d   r102.0<1;1,0>:d   128:w               {Compacted}
        add (16|M0)              r148.0<1>:d   r102.0<1;1,0>:d   160:w               {Compacted}
        add (16|M0)              r154.0<1>:d   r102.0<1;1,0>:d   192:w               {Compacted}
        add (16|M0)              r160.0<1>:d   r102.0<1;1,0>:d   224:w               {Compacted}
        send.ugm (16|M0)         r38      r36     null:0  a0.0        0x24200B00           {ExBSO,$5} // wr:2+0, rd:2; load.ugm.d16u32.a32.bss[a0.0]
        send.ugm (16|M0)         r104     r102    null:0  a0.0        0x24200B00           {ExBSO,$6} // wr:2+0, rd:2; load.ugm.d16u32.a32.bss[a0.0]
        send.ugm (16|M0)         r44      r42     null:0  a0.0        0x24200B00           {ExBSO,$7} // wr:2+0, rd:2; load.ugm.d16u32.a32.bss[a0.0]
        send.ugm (16|M0)         r66      r64     null:0  a0.0        0x24200B00           {ExBSO,$8} // wr:2+0, rd:2; load.ugm.d16u32.a32.bss[a0.0]
        send.ugm (16|M0)         r72      r70     null:0  a0.0        0x24200B00           {ExBSO,$9} // wr:2+0, rd:2; load.ugm.d16u32.a32.bss[a0.0]
        send.ugm (16|M0)         r78      r76     null:0  a0.0        0x24200B00           {ExBSO,A@7,$10} // wr:2+0, rd:2; load.ugm.d16u32.a32.bss[a0.0]
        send.ugm (16|M0)         r84      r82     null:0  a0.0        0x24200B00           {ExBSO,A@7,$11} // wr:2+0, rd:2; load.ugm.d16u32.a32.bss[a0.0]
        send.ugm (16|M0)         r90      r88     null:0  a0.0        0x24200B00           {ExBSO,A@7,$12} // wr:2+0, rd:2; load.ugm.d16u32.a32.bss[a0.0]
        send.ugm (16|M0)         r96      r94     null:0  a0.0        0x24200B00           {ExBSO,A@7,$13} // wr:2+0, rd:2; load.ugm.d16u32.a32.bss[a0.0]
        send.ugm (16|M0)         r110     r108    null:0  a0.0        0x24200B00           {ExBSO,A@7,$14} // wr:2+0, rd:2; load.ugm.d16u32.a32.bss[a0.0]
        send.ugm (16|M0)         r132     r130    null:0  a0.0        0x24200B00           {ExBSO,A@6,$15} // wr:2+0, rd:2; load.ugm.d16u32.a32.bss[a0.0]
        send.ugm (16|M0)         r138     r136    null:0  a0.0        0x24200B00           {ExBSO,A@5,$0} // wr:2+0, rd:2; load.ugm.d16u32.a32.bss[a0.0]
        send.ugm (16|M0)         r144     r142    null:0  a0.0        0x24200B00           {ExBSO,A@4,$1} // wr:2+0, rd:2; load.ugm.d16u32.a32.bss[a0.0]
        send.ugm (16|M0)         r150     r148    null:0  a0.0        0x24200B00           {ExBSO,A@3,$2} // wr:2+0, rd:2; load.ugm.d16u32.a32.bss[a0.0]
        send.ugm (16|M0)         r156     r154    null:0  a0.0        0x24200B00           {ExBSO,A@2,$3} // wr:2+0, rd:2; load.ugm.d16u32.a32.bss[a0.0]
        send.ugm (16|M0)         r162     r160    null:0  a0.0        0x24200B00           {ExBSO,A@1,$4} // wr:2+0, rd:2; load.ugm.d16u32.a32.bss[a0.0]
        mov (16|M0)              r40.0<1>:d    r38.0<2;1,0>:uw                  {$5.dst}
        mov (16|M0)              r106.0<1>:d   r104.0<2;1,0>:uw                 {$6.dst}
        mov (16|M0)              r46.0<1>:d    r44.0<2;1,0>:uw                  {$7.dst}
        mov (16|M0)              r68.0<1>:d    r66.0<2;1,0>:uw                  {$8.dst}
        mov (16|M0)              r74.0<1>:d    r72.0<2;1,0>:uw                  {$9.dst}
        mov (16|M0)              r80.0<1>:d    r78.0<2;1,0>:uw                  {$10.dst}
        mov (16|M0)              r86.0<1>:d    r84.0<2;1,0>:uw                  {$11.dst}
        mov (16|M0)              r92.0<1>:d    r90.0<2;1,0>:uw                  {$12.dst}
        mov (16|M0)              r98.0<1>:d    r96.0<2;1,0>:uw                  {$13.dst}
        mov (16|M0)              r128.0<1>:d   r110.0<2;1,0>:uw                 {$14.dst}
        mov (16|M0)              r134.0<1>:d   r132.0<2;1,0>:uw                 {$15.dst}
        mov (16|M0)              r140.0<1>:d   r138.0<2;1,0>:uw                 {$0.dst}
        mov (16|M0)              r146.0<1>:d   r144.0<2;1,0>:uw                 {$1.dst}
        mov (16|M0)              r152.0<1>:d   r150.0<2;1,0>:uw                 {$2.dst}
        mov (16|M0)              r158.0<1>:d   r156.0<2;1,0>:uw                 {$3.dst}
        mov (16|M0)              r164.0<1>:d   r162.0<2;1,0>:uw                 {$4.dst}
        shl (16|M0)              r48.0<1>:d    r40.0<1;1,0>:d    16:w               {Compacted}
        shl (16|M0)              r112.0<1>:d   r106.0<1;1,0>:d   16:w               {Compacted}
        shl (16|M0)              r50.0<1>:d    r46.0<1;1,0>:d    16:w               {Compacted}
        shl (16|M0)              r52.0<1>:d    r68.0<1;1,0>:d    16:w               {Compacted}
        shl (16|M0)              r54.0<1>:d    r74.0<1;1,0>:d    16:w               {Compacted}
        shl (16|M0)              r56.0<1>:d    r80.0<1;1,0>:d    16:w               {Compacted}
        shl (16|M0)              r58.0<1>:d    r86.0<1;1,0>:d    16:w               {Compacted}
        shl (16|M0)              r60.0<1>:d    r92.0<1;1,0>:d    16:w               {Compacted}
        shl (16|M0)              r62.0<1>:d    r98.0<1;1,0>:d    16:w               {Compacted}
        shl (16|M0)              r114.0<1>:d   r128.0<1;1,0>:d   16:w               {Compacted}
        shl (16|M0)              r116.0<1>:d   r134.0<1;1,0>:d   16:w               {Compacted}
        shl (16|M0)              r118.0<1>:d   r140.0<1;1,0>:d   16:w               {Compacted}
        shl (16|M0)              r120.0<1>:d   r146.0<1;1,0>:d   16:w               {Compacted}
        shl (16|M0)              r122.0<1>:d   r152.0<1;1,0>:d   16:w               {Compacted}
        shl (16|M0)              r124.0<1>:d   r158.0<1;1,0>:d   16:w               {Compacted}
        shl (16|M0)              r126.0<1>:d   r164.0<1;1,0>:d   16:w               {Compacted}
        goto (16|M0)                         L1504                  L1776                
L1504:
        join (16|M0)                         L1776                                
L1520:
(W)     shl (1|M0)               r166.0<1>:d   r6.0<0;1,0>:d     2:w               {Compacted}
(W)     shl (1|M0)               r170.0<1>:d   r7.0<0;1,0>:d     2:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r2.1<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r167.0<1>:ud  r166.0<0;1,0>:ud  0x80:uw              {I@3}
(W)     add (1|M0)               r168.0<1>:ud  r166.0<0;1,0>:ud  0x100:uw             
(W)     add (1|M0)               r169.0<1>:ud  r166.0<0;1,0>:ud  0x180:uw             
(W)     add (1|M0)               r171.0<1>:ud  r170.0<0;1,0>:ud  0x80:uw              {I@5}
(W)     add (1|M0)               r172.0<1>:ud  r170.0<0;1,0>:ud  0x100:uw             
(W)     add (1|M0)               r173.0<1>:ud  r170.0<0;1,0>:ud  0x180:uw             
(W)     send.ugm (1|M0)          r48      r166    null:0  a0.0        0x2240E500           {ExBSO,$5} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r52      r167    null:0  a0.0        0x2240E500           {ExBSO,A@6,$6} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r112     r170    null:0  a0.0        0x2240E500           {ExBSO,$7} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r56      r168    null:0  a0.0        0x2240E500           {ExBSO,A@5,$8} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r60      r169    null:0  a0.0        0x2240E500           {ExBSO,A@4,$9} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r116     r171    null:0  a0.0        0x2240E500           {ExBSO,A@3,$10} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r120     r172    null:0  a0.0        0x2240E500           {ExBSO,A@2,$11} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r124     r173    null:0  a0.0        0x2240E500           {ExBSO,A@1,$12} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
L1776:
        join (16|M0)                         L2200                                
L1792:
        sync.allwr                           ($1,$5)                
        mad (16|M0)              acc0.0<1>:f   r10.0<1;0>:f      r14.0<1;0>:f      r48.0<1>:f       {Compacted,F@1}
        mad (16|M0)              acc2.0<1>:f   r8.0<1;0>:f       r14.0<1;0>:f      r112.0<1>:f      {Compacted,$7.dst}
(W)     add (1|M0)               r5.4<1>:d     r5.3<0;1,0>:d     128:w              
(W)     add (1|M0)               r6.0<1>:d     r6.0<0;1,0>:d     128:w               {Compacted}
(W)     add (1|M0)               r7.0<1>:d     r7.0<0;1,0>:d     128:w               {Compacted}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r16.0<1;0>:f      r50.0<1>:f      
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r16.0<1;0>:f      r114.0<1>:f     
(W)     cmp (16|M0)   (gt)f0.1   null<1>:d     r5.4<0;1,0>:ud    r1.6<0;1,0>:ud   {I@3}
(W)     add (1|M0)               r6.4<1>:d     r6.4<0;1,0>:d     128:w              
        sync.nop                             null                             {Compacted,$6.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r18.0<1;0>:f      r52.0<1>:f       {$2.dst}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r18.0<1;0>:f      r116.0<1>:f      {$10.dst}
(W)     mov (1|M0)               r6.5<1>:d     r5.3<0;1,0>:d                   
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r20.0<1;0>:f      r54.0<1>:f      
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r20.0<1;0>:f      r118.0<1>:f     
        sync.nop                             null                             {Compacted,$8.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r22.0<1;0>:f      r56.0<1>:f       {$3.dst}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r22.0<1;0>:f      r120.0<1>:f      {$11.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r24.0<1;0>:f      r58.0<1>:f      
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r24.0<1;0>:f      r122.0<1>:f     
        sync.nop                             null                             {Compacted,$9.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r26.0<1;0>:f      r60.0<1>:f       {$4.dst}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r26.0<1;0>:f      r124.0<1>:f      {$12.dst}
        mad (16|M0)              r10.0<1>:f    acc0.0<1;0>:f     r28.0<1;0>:f      r62.0<1>:f      
        mad (16|M0)              r8.0<1>:f     acc2.0<1;0>:f     r28.0<1;0>:f      r126.0<1>:f     
(f0.1)  goto (16|M0)                         L2200                  L2200                
L2168:
(W)     mov (1|M0)               r5.3<1>:d     r5.4<0;1,0>:d                   
(W)     jmpi                                 L536                                
L2200:
        join (16|M0)                         L2952                                
L2216:
(W)     cmp (16|M0)   (lt)f0.1   null<1>:d     r6.5<0;1,0>:ud    r1.6<0;1,0>:ud   {I@5}
(~f0.1) goto (16|M0)                         L2488                  L2488                
L2248:
(W)     mov (1|M0)               a0.0<1>:ud    r2.0<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r202.0<1>:d   r6.4<0;1,0>:d     2:w               {Compacted}
(W)     shl (1|M0)               r203.0<1>:d   r6.0<0;1,0>:d     2:w               {Compacted}
(W)     shl (1|M0)               r206.0<1>:d   r7.0<0;1,0>:d     2:w               {Compacted}
(W)     add (1|M0)               r6.5<1>:d     r6.5<0;1,0>:d     16:w              
(W)     send.ugm (1|M0)          r194     r202    null:0  a0.0        0x2220D500           {ExBSO,A@4,$13} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.1<0;1,0>:d                    {A@1}
(W)     cmp (16|M0)   (lt)f0.0   null<1>:d     r6.5<0;1,0>:ud    r1.6<0;1,0>:ud   {I@2}
(W)     send.ugm (1|M0)          r208     r203    null:0  a0.0        0x2220D500           {ExBSO,$14} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r212     r206    null:0  a0.0        0x2220D500           {ExBSO,$15} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
        sync.allwr                           ($13,$14)                
        mad (16|M0)              r10.0<1>:f    r10.0<1;0>:f      r194.0<1;0>:f     r208.0<1>:f      {Compacted,F@2}
        sync.nop                             null                             {Compacted,$15.dst}
        mad (16|M0)              r8.0<1>:f     r8.0<1;0>:f       r194.0<1;0>:f     r212.0<1>:f      {Compacted,F@2}
(~f0.0) goto (16|M0)                         L2488                  L2488                
L2440:
(W)     add (1|M0)               r6.0<1>:d     r6.0<0;1,0>:d     16:w               {Compacted}
(W)     add (1|M0)               r7.0<1>:d     r7.0<0;1,0>:d     16:w               {Compacted}
(W)     add (1|M0)               r6.4<1>:d     r6.4<0;1,0>:d     16:w              
(W)     jmpi                                 L2248                                
L2488:
        join (16|M0)                         L2952                                
L2504:
(W)     mov (16|M0)              r210.0<1>:ud  0x0:ud                             
        mov (16|M0)              r210.0<1>:ud  r10.0<1;1,0>:ud                  {F@2}
        cmp (16|M0)   (eq)f0.0   null<1>:w     r4.0<1;1,0>:w     0:w              
(W)     add (8|M0)               r207.0<1>:f   r210.0<1;1,0>:f   r211.0<1;1,0>:f  {Compacted,I@2}
(W)     mov (4|M0)               r223.0<1>:ud  r207.4<1;1,0>:ud                 {F@1}
(W)     add (4|M0)               r214.0<1>:f   r207.0<1;1,0>:f   r223.0<1;1,0>:f  {I@1}
(W)     add (1|M0)               r5.6<1>:f     r214.0<0;1,0>:f   r214.2<0;1,0>:f  {F@1}
(W)     add (1|M0)               r5.7<1>:f     r214.1<0;1,0>:f   r214.3<0;1,0>:f 
(W)     add (1|M0)               r5.5<1>:f     r5.6<0;1,0>:f     r5.7<0;1,0>:f    {F@1}
(~f0.0) goto (16|M0)                         L2712                  L2712                
L2656:
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r215.0<1>:ud  r2.6<0;1,0>:d     2:w              
(W)     mov (1|M0)               r216.0<1>:f   r5.5<0;1,0>:f                    {Compacted,F@1}
(W)     send.ugm (1|M0)          null     r215    r216:1  a0.0        0x22008504           {ExBSO,A@1,$0} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L2712:
        join (16|M0)                         L2952                                
L2728:
(W)     mov (16|M0)              r217.0<1>:ud  0x0:ud                             
        mov (16|M0)              r217.0<1>:ud  r8.0<1;1,0>:ud                  
(W)     cmp (16|M0)   (lt)f1.1   null<1>:d     r5.1<0;1,0>:ud    r2.3<0;1,0>:ud  
(W)     add (8|M0)               r219.0<1>:f   r217.0<1;1,0>:f   r218.0<1;1,0>:f  {Compacted,I@2}
(W)     mov (4|M0)               r224.0<1>:ud  r219.4<1;1,0>:ud                 {F@1}
(f1.1)  cmp (16|M0)   (eq)f1.1   null<1>:w     r4.0<1;1,0>:w     0:w              
(W)     add (4|M0)               r220.0<1>:f   r219.0<1;1,0>:f   r224.0<1;1,0>:f  {I@2}
(W)     add (1|M0)               r6.2<1>:f     r220.0<0;1,0>:f   r220.2<0;1,0>:f  {F@1}
(W)     add (1|M0)               r6.3<1>:f     r220.1<0;1,0>:f   r220.3<0;1,0>:f 
(W)     add (1|M0)               r6.1<1>:f     r6.2<0;1,0>:f     r6.3<0;1,0>:f    {F@1}
(~f1.1) goto (16|M0)                         L2952                  L2952                
L2896:
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r221.0<1>:ud  r5.1<0;1,0>:d     2:w              
(W)     mov (1|M0)               r222.0<1>:f   r6.1<0;1,0>:f                    {Compacted,F@1}
(W)     send.ugm (1|M0)          null     r221    r222:1  a0.0        0x22008504           {ExBSO,A@1,$13} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L2952:
        join (16|M0)                         L2968                                
L2968:
(W)     mov (8|M0)               r255.0<1>:f   r3.0<1;1,0>:f                    {Compacted}
(W)     send.gtwy (1|M0)         null     r255    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L2992:
(W)     mov (16|M0)              null<1>:ud    0x44C85980:ud                             
(W)     mov (16|M0)              null<1>:ud    0x9480DD56:ud                             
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
