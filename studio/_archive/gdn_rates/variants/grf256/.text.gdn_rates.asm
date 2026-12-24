// Variant grf256: ocloc compile of the shipped gdn_rates.cl with -cl-intel-256-GRF-per-thread, then disassembled. Not hand-edited.
L0:
(W)     mov (8|M0)               r255.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r255.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r255.2<1>:ud  r255.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r255    null:0  0x0            0x022843FD           {A@1,$0} // wr:1h+0, rd:2; oword aligned block read x4
(W)     mov (8|M0)               r128.0<1>:ud  r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:uw    r128.8<0;1,0>:ub  0x40:uw              {A@1}
        mov (8|M0)               r2.0<1>:w     0x76543210:v                               {$0.dst}
(W)     mov (1|M0)               r129.0<1>:d   r128.6<0;1,0>:d                 
(W)     shl (1|M0)               r179.0<1>:d   r128.1<0;1,0>:d   4:w               {Compacted}
(W)     mov (1|M0)               r129.1<1>:d   r128.8<0;1,0>:ub                
        mov (8|M0)               r180.0<1>:d   r2.0<1;1,0>:w                    {I@4}
(f0.1)  goto (8|M0)                          L472                  L472                
L200:
        mov (8|M0)               r205.0<1>:d   0:w                              
        mov (8|M0)               r206.0<1>:d   0:w                              
        mov (8|M0)               r207.0<1>:d   0:w                              
        mov (8|M0)               r208.0<1>:d   0:w                              
        mov (8|M0)               r209.0<1>:d   0:w                              
        mov (8|M0)               r210.0<1>:d   0:w                              
        mov (8|M0)               r211.0<1>:d   0:w                              
        mov (8|M0)               r212.0<1>:d   0:w                              
        mov (8|M0)               r213.0<1>:d   0:w                              
        mov (8|M0)               r214.0<1>:d   0:w                              
        mov (8|M0)               r215.0<1>:d   0:w                              
        mov (8|M0)               r216.0<1>:d   0:w                              
        mov (8|M0)               r217.0<1>:d   0:w                              
        mov (8|M0)               r218.0<1>:d   0:w                              
        mov (8|M0)               r219.0<1>:d   0:w                              
        mov (8|M0)               r220.0<1>:d   0:w                              
        goto (8|M0)                          L472                  L4200                
L472:
        join (8|M0)                          L4200                                
L488:
        add (8|M0)               acc0.0<1>:d   r179.0<0;1,0>:d   r180.0<1;1,0>:d 
(W)     shl (1|M0)               r129.2<1>:d   r129.0<0;1,0>:d   13:w               {Compacted}
        mov (8|M0)               r221.0<1>:ud  0x0:ud                             
        mov (8|M0)               r224.0<1>:ud  0x0:ud                             
        mov (8|M0)               r183.0<1>:ud  0x0:ud                             
        shl (8|M0)               r181.0<1>:d   acc0.0<1;1,0>:d   6:w              
        mov (8|M0)               r222.0<1>:ud  0x0:ud                             
        mov (8|M0)               r225.0<1>:ud  0x0:ud                             
        mov (8|M0)               r236.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r223.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r226.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r228.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r229.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r227.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r230.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r240.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r241.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r242.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r243.0<1>:f   0.0:f                               {Compacted}
(W)     mov (1|M0)               r129.3<1>:d   r129.1<0;1,0>:d                 
        add (8|M0)               r182.0<1>:d   r181.0<1;1,0>:d   512:w               {Compacted,I@4}
L720:
(W)     shl (1|M0)               r2.0<1>:d     r129.3<0;1,0>:d   7:w               {Compacted,I@2}
(W)     mov (1|M0)               a0.0<1>:ud    r2.5<0;1,0>:d                    {A@1}
        or (8|M0)                acc0.0<1>:d   r181.0<1;1,0>:d   r129.3<0;1,0>:d 
        or (8|M0)                acc2.0<1>:d   r182.0<1;1,0>:d   r129.3<0;1,0>:d  {I@4}
(W)     mov (1|M0)               a0.2<1>:ud    r2.7<0;1,0>:d                    {A@1}
(W)     or (1|M0)                r3.3<1>:d     r129.2<0;1,0>:d   r2.0<0;1,0>:d    {I@5}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r129.3<0;1,0>:ud  0x38:uw             
        shl (8|M0)               r54.0<1>:d    acc0.0<1;1,0>:d   5:w              
        shl (8|M0)               r141.0<1>:d   acc2.0<1;1,0>:d   5:w              
        shl (8|M0)               r53.0<1>:d    acc0.0<1;1,0>:d   1:w              
(W)     shl (1|M0)               r4.0<1>:d     r3.3<0;1,0>:d     2:w               {Compacted,I@5}
        shl (8|M0)               r140.0<1>:d   acc2.0<1;1,0>:d   1:w              
        send.ugm (8|M0)          r55      r54     null:0  a0.2        0x22804500           {ExBSO,A@5,$1} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.2]
        send.ugm (8|M0)          r142     r141    null:0  a0.2        0x22804500           {ExBSO,A@4,$2} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.2]
        add (8|M0)               r53.0<1>:d    r2.4<0;1,0>:d     r53.0<1;1,0>:d   {Compacted,I@3}
(W)     or (1|M0)                r15.0<1>:d    r4.0<0;1,0>:d     256:w               {Compacted,I@3}
(W)     mov (1|M0)               r5.0<1>:f     r4.0<0;1,0>:f                    {Compacted}
        add (8|M0)               r140.0<1>:d   r2.4<0;1,0>:d     r140.0<1;1,0>:d  {Compacted,I@3}
(W)     mov (1|M0)               r16.0<1>:f    r15.0<0;1,0>:f                   {Compacted,I@2}
(W)     add (1|M0)               r14.0<1>:ud   r5.0<0;1,0>:ud    0x80:uw              {F@2}
(W)     send.ugm (1|M0)          r6       r5      null:0  a0.0        0x2240E500           {ExBSO,$3} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     add (1|M0)               r40.0<1>:ud   r5.0<0;1,0>:ud    0x80:uw             
(W)     add (1|M0)               r28.0<1>:ud   r16.0<0;1,0>:ud   0x80:uw              {F@1}
(W)     send.ugm (1|M0)          r20      r16     null:0  a0.0        0x2240E500           {ExBSO,$4} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r10      r14     null:0  a0.0        0x2240E500           {ExBSO,A@3,$5} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     add (1|M0)               r52.0<1>:ud   r16.0<0;1,0>:ud   0x80:uw             
(W)     send.ugm (1|M0)          r24      r28     null:0  a0.0        0x2240E500           {ExBSO,A@2,$6} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
(W)     send.ugm (1|M0)          r32      r5      null:0  a0.0        0x2240E500           {ExBSO,$7} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r36      r40     null:0  a0.0        0x2240E500           {ExBSO,$8} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r44      r16     null:0  a0.0        0x2240E500           {ExBSO,$9} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r48      r52     null:0  a0.0        0x2240E500           {ExBSO,A@2,$10} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r63      r53     null:0  a0.0        0x22100B00           {ExBSO,$11} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        send.ugm (8|M0)          r150     r140    null:0  a0.0        0x22100B00           {ExBSO,$12} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        mov (8|M0)               r80.0<4>:ub   r55.1<4;1,0>:ub                  {$1.dst}
        mov (8|M0)               r83.0<4>:ub   r55.3<4;1,0>:ub                 
        mov (8|M0)               r85.0<4>:ub   r56.1<4;1,0>:ub                 
        mov (8|M0)               r88.0<4>:ub   r56.3<4;1,0>:ub                 
        mov (8|M0)               r90.0<4>:ub   r57.1<4;1,0>:ub                 
        mov (8|M0)               r93.0<4>:ub   r57.3<4;1,0>:ub                 
        mov (8|M0)               r95.0<4>:ub   r58.1<4;1,0>:ub                 
        mov (8|M0)               r98.0<4>:ub   r58.3<4;1,0>:ub                 
        mov (8|M0)               r159.0<4>:ub  r142.1<4;1,0>:ub                 {$2.dst}
        mov (8|M0)               r162.0<4>:ub  r142.3<4;1,0>:ub                
        mov (8|M0)               r164.0<4>:ub  r143.1<4;1,0>:ub                
        mov (8|M0)               r167.0<4>:ub  r143.3<4;1,0>:ub                
        mov (8|M0)               r169.0<4>:ub  r144.1<4;1,0>:ub                
        mov (8|M0)               r172.0<4>:ub  r144.3<4;1,0>:ub                
        mov (8|M0)               r174.0<4>:ub  r145.1<4;1,0>:ub                
        mov (8|M0)               r177.0<4>:ub  r145.3<4;1,0>:ub                
        mov (8|M0)               r82.0<4>:ub   r55.2<4;1,0>:ub                 
        mov (8|M0)               r87.0<4>:ub   r56.2<4;1,0>:ub                 
        mov (8|M0)               r92.0<4>:ub   r57.2<4;1,0>:ub                 
        mov (8|M0)               r97.0<4>:ub   r58.2<4;1,0>:ub                 
        mov (8|M0)               r161.0<4>:ub  r142.2<4;1,0>:ub                
        mov (8|M0)               r166.0<4>:ub  r143.2<4;1,0>:ub                
        mov (8|M0)               r171.0<4>:ub  r144.2<4;1,0>:ub                
        mov (8|M0)               r176.0<4>:ub  r145.2<4;1,0>:ub                
        mov (8|M0)               r81.0<2>:hf   r80.0<4;1,0>:b                  
        mov (8|M0)               r84.0<2>:hf   r83.0<4;1,0>:b                  
        mov (8|M0)               r86.0<2>:hf   r85.0<4;1,0>:b                  
        mov (8|M0)               r89.0<2>:hf   r88.0<4;1,0>:b                  
        mov (8|M0)               r91.0<2>:hf   r90.0<4;1,0>:b                  
        mov (8|M0)               r94.0<2>:hf   r93.0<4;1,0>:b                  
        mov (8|M0)               r96.0<2>:hf   r95.0<4;1,0>:b                  
        mov (8|M0)               r99.0<2>:hf   r98.0<4;1,0>:b                  
        mov (8|M0)               r160.0<2>:hf  r159.0<4;1,0>:b                 
        mov (8|M0)               r163.0<2>:hf  r162.0<4;1,0>:b                 
        mov (8|M0)               r165.0<2>:hf  r164.0<4;1,0>:b                 
        mov (8|M0)               r168.0<2>:hf  r167.0<4;1,0>:b                 
        mov (8|M0)               r170.0<2>:hf  r169.0<4;1,0>:b                 
        mov (8|M0)               r173.0<2>:hf  r172.0<4;1,0>:b                  {I@7}
        mov (8|M0)               r175.0<2>:hf  r174.0<4;1,0>:b                  {I@7}
        mov (8|M0)               r178.0<2>:hf  r177.0<4;1,0>:b                  {I@7}
        mov (8|M0)               r72.0<2>:hf   r55.0<4;1,0>:b                  
        mov (8|M0)               r74.0<2>:hf   r56.0<4;1,0>:b                  
        mov (8|M0)               r76.0<2>:hf   r57.0<4;1,0>:b                  
        mov (8|M0)               r78.0<2>:hf   r58.0<4;1,0>:b                  
        mov (8|M0)               r151.0<2>:hf  r142.0<4;1,0>:b                 
        mov (8|M0)               r153.0<2>:hf  r143.0<4;1,0>:b                 
        mov (8|M0)               r155.0<2>:hf  r144.0<4;1,0>:b                 
        mov (8|M0)               r157.0<2>:hf  r145.0<4;1,0>:b                 
        mov (8|M0)               r73.0<2>:hf   r82.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r75.0<2>:hf   r87.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r77.0<2>:hf   r92.0<4;1,0>:b                   {I@6}
        mov (8|M0)               r79.0<2>:hf   r97.0<4;1,0>:b                   {I@5}
        mov (8|M0)               r152.0<2>:hf  r161.0<4;1,0>:b                  {I@4}
        mov (8|M0)               r154.0<2>:hf  r166.0<4;1,0>:b                  {I@3}
        mov (8|M0)               r156.0<2>:hf  r171.0<4;1,0>:b                  {I@2}
        mov (8|M0)               r158.0<2>:hf  r176.0<4;1,0>:b                  {I@1}
        mov (8|M0)               r72.1<2>:uw   r81.0<2;1,0>:uw                 
        mov (8|M0)               r74.1<2>:uw   r86.0<2;1,0>:uw                 
        mov (8|M0)               r76.1<2>:uw   r91.0<2;1,0>:uw                 
        mov (8|M0)               r78.1<2>:uw   r96.0<2;1,0>:uw                 
        mov (8|M0)               r151.1<2>:uw  r160.0<2;1,0>:uw                
        mov (8|M0)               r153.1<2>:uw  r165.0<2;1,0>:uw                 {F@7}
        mov (8|M0)               r155.1<2>:uw  r170.0<2;1,0>:uw                 {F@7}
        mov (8|M0)               r157.1<2>:uw  r175.0<2;1,0>:uw                 {F@7}
        mov (8|M0)               r73.1<2>:uw   r84.0<2;1,0>:uw                  {F@7}
        mov (8|M0)               r75.1<2>:uw   r89.0<2;1,0>:uw                  {F@7}
        mov (8|M0)               r77.1<2>:uw   r94.0<2;1,0>:uw                  {F@6}
        mov (8|M0)               r79.1<2>:uw   r99.0<2;1,0>:uw                  {F@5}
        mov (8|M0)               r152.1<2>:uw  r163.0<2;1,0>:uw                 {F@4}
        mov (8|M0)               r154.1<2>:uw  r168.0<2;1,0>:uw                 {F@3}
        mov (8|M0)               r156.1<2>:uw  r173.0<2;1,0>:uw                 {F@2}
        mov (8|M0)               r158.1<2>:uw  r178.0<2;1,0>:uw                 {F@1}
        mov (8|M0)               r106.0<2>:hf  r62.0<4;1,0>:b                  
        mov (8|M0)               r123.0<4>:ub  r62.1<4;1,0>:ub                 
        mov (8|M0)               r125.0<4>:ub  r62.2<4;1,0>:ub                 
        mov (8|M0)               r126.0<4>:ub  r62.3<4;1,0>:ub                 
        mov (8|M0)               r138.0<1>:uw  r63.0<2;1,0>:uw                  {$11.dst}
        sync.nop                             null                             {Compacted,A@1}
        sync.allwr                           ($3,$5)                
        dpas.8x8 (8|M0)          r130:f        null:f            r72:hf            r6.0:hf          {Atomic}
        dpas.8x8 (8|M0)          r62:f         null:f            r151:hf           r6.0:hf          {$3}
        mov (8|M0)               r108.0<4>:ub  r59.1<4;1,0>:ub                 
        mov (8|M0)               r111.0<4>:ub  r59.3<4;1,0>:ub                 
        mov (8|M0)               r113.0<4>:ub  r60.1<4;1,0>:ub                 
        mov (8|M0)               r116.0<4>:ub  r60.3<4;1,0>:ub                 
        mov (8|M0)               r118.0<4>:ub  r61.1<4;1,0>:ub                 
        mov (8|M0)               r121.0<4>:ub  r61.3<4;1,0>:ub                 
        mov (8|M0)               r192.0<4>:ub  r146.1<4;1,0>:ub                
        mov (8|M0)               r195.0<4>:ub  r146.3<4;1,0>:ub                
        mov (8|M0)               r197.0<4>:ub  r147.1<4;1,0>:ub                
        mov (8|M0)               r200.0<4>:ub  r147.3<4;1,0>:ub                
        mov (8|M0)               r202.0<4>:ub  r148.1<4;1,0>:ub                
        mov (8|M0)               r4.0<4>:ub    r148.3<4;1,0>:ub                
        mov (8|M0)               r14.0<4>:ub   r149.1<4;1,0>:ub                
        mov (8|M0)               r17.0<4>:ub   r149.3<4;1,0>:ub                
        mov (8|M0)               r110.0<4>:ub  r59.2<4;1,0>:ub                 
        mov (8|M0)               r115.0<4>:ub  r60.2<4;1,0>:ub                 
        mov (8|M0)               r120.0<4>:ub  r61.2<4;1,0>:ub                 
        mov (8|M0)               r194.0<4>:ub  r146.2<4;1,0>:ub                
        mov (8|M0)               r199.0<4>:ub  r147.2<4;1,0>:ub                
        mov (8|M0)               r204.0<4>:ub  r148.2<4;1,0>:ub                
        sync.nop                             null                             {Compacted,$9.src}
        mov (8|M0)               r16.0<4>:ub   r149.2<4;1,0>:ub                 {$4.src}
        mov (8|M0)               r124.0<2>:hf  r123.0<4;1,0>:b                 
        mov (8|M0)               r127.0<2>:hf  r126.0<4;1,0>:b                 
        mov (8|M0)               r109.0<2>:hf  r108.0<4;1,0>:b                 
        mov (8|M0)               r112.0<2>:hf  r111.0<4;1,0>:b                 
        mov (8|M0)               r114.0<2>:hf  r113.0<4;1,0>:b                 
        mov (8|M0)               r117.0<2>:hf  r116.0<4;1,0>:b                 
        mov (8|M0)               r119.0<2>:hf  r118.0<4;1,0>:b                 
        mov (8|M0)               r122.0<2>:hf  r121.0<4;1,0>:b                 
        mov (8|M0)               r193.0<2>:hf  r192.0<4;1,0>:b                 
        mov (8|M0)               r196.0<2>:hf  r195.0<4;1,0>:b                 
        mov (8|M0)               r198.0<2>:hf  r197.0<4;1,0>:b                 
        mov (8|M0)               r201.0<2>:hf  r200.0<4;1,0>:b                 
        mov (8|M0)               r203.0<2>:hf  r202.0<4;1,0>:b                  {I@7}
        sync.nop                             null                             {Compacted,$7.src}
        mov (8|M0)               r5.0<2>:hf    r4.0<4;1,0>:b                    {I@7}
        mov (8|M0)               r15.0<2>:hf   r14.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r18.0<2>:hf   r17.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r100.0<2>:hf  r59.0<4;1,0>:b                  
        mov (8|M0)               r102.0<2>:hf  r60.0<4;1,0>:b                  
        mov (8|M0)               r104.0<2>:hf  r61.0<4;1,0>:b                  
        mov (8|M0)               r184.0<2>:hf  r146.0<4;1,0>:b                 
        mov (8|M0)               r186.0<2>:hf  r147.0<4;1,0>:b                 
        mov (8|M0)               r188.0<2>:hf  r148.0<4;1,0>:b                 
        mov (8|M0)               r190.0<2>:hf  r149.0<4;1,0>:b                 
        mov (8|M0)               r107.0<2>:hf  r125.0<4;1,0>:b                 
        mov (8|M0)               r101.0<2>:hf  r110.0<4;1,0>:b                  {I@7}
        mov (8|M0)               r103.0<2>:hf  r115.0<4;1,0>:b                  {I@6}
        mov (8|M0)               r105.0<2>:hf  r120.0<4;1,0>:b                  {I@5}
        mov (8|M0)               r185.0<2>:hf  r194.0<4;1,0>:b                  {I@4}
        mov (8|M0)               r187.0<2>:hf  r199.0<4;1,0>:b                  {I@3}
        mov (8|M0)               r189.0<2>:hf  r204.0<4;1,0>:b                  {I@2}
        mov (8|M0)               r191.0<2>:hf  r16.0<4;1,0>:b                   {I@1}
        mov (8|M0)               r106.1<2>:uw  r124.0<2;1,0>:uw                
        mov (8|M0)               r100.1<2>:uw  r109.0<2;1,0>:uw                
        mov (8|M0)               r102.1<2>:uw  r114.0<2;1,0>:uw                
        mov (8|M0)               r104.1<2>:uw  r119.0<2;1,0>:uw                
        mov (8|M0)               r184.1<2>:uw  r193.0<2;1,0>:uw                
        mov (8|M0)               r186.1<2>:uw  r198.0<2;1,0>:uw                 {F@7}
        mov (8|M0)               r188.1<2>:uw  r203.0<2;1,0>:uw                 {F@7}
        mov (8|M0)               r190.1<2>:uw  r15.0<2;1,0>:uw                  {F@7}
        mov (8|M0)               r107.1<2>:uw  r127.0<2;1,0>:uw                 {F@7}
        mov (8|M0)               r101.1<2>:uw  r112.0<2;1,0>:uw                 {F@7}
        mov (8|M0)               r103.1<2>:uw  r117.0<2;1,0>:uw                 {F@6}
        mov (8|M0)               r105.1<2>:uw  r122.0<2;1,0>:uw                 {F@5}
        mov (8|M0)               r185.1<2>:uw  r196.0<2;1,0>:uw                 {F@4}
        mov (8|M0)               r187.1<2>:uw  r201.0<2;1,0>:uw                 {F@3}
        mov (8|M0)               r189.1<2>:uw  r5.0<2;1,0>:uw                   {F@2}
        mov (8|M0)               r191.1<2>:uw  r18.0<2;1,0>:uw                  {F@1}
        sync.nop                             null                             {Compacted,A@5}
        sync.allwr                           ($3,$6)                
        dpas.8x8 (8|M0)          r130:f        r130:f            r100:hf           r20.0:hf         {$4}
        mov (8|M0)               r70.0<1>:uw   r150.0<2;1,0>:uw                 {$12.dst}
        mov (8|M0)               acc0.0<1>:f   r138.0<1;1,0>:hf                
        sync.nop                             null                             {Compacted,A@2}
        dpas.8x8 (8|M0)          r62:f         r62:f             r184:hf           r20.0:hf         {$13}
        mov (8|M0)               acc1.0<1>:f   r70.0<1;1,0>:hf                  {I@1}
        sync.allwr                           ($4,$7,$8,$13)                
        dpas.8x8 (8|M0)          r130:f        r130:f            r72:hf            r32.0:hf         {Atomic}
        dpas.8x8 (8|M0)          r62:f         r62:f             r151:hf           r32.0:hf         {$7}
        sync.allwr                           ($7,$9,$10)                
        dpas.8x8 (8|M0)          r130:f        r130:f            r100:hf           r44.0:hf         {Atomic}
        dpas.8x8 (8|M0)          r62:f         r62:f             r184:hf           r44.0:hf         {$9}
        mad (8|M0)               r228.0<1>:f   r228.0<1;0>:f     acc0.0<1;0>:f     r130.0<1>:f      {Compacted,$9.dst}
        mad (8|M0)               r229.0<1>:f   r229.0<1;0>:f     acc0.0<1;0>:f     r131.0<1>:f      {Compacted}
        mad (8|M0)               r227.0<1>:f   r227.0<1;0>:f     acc0.0<1;0>:f     r132.0<1>:f      {Compacted}
        mad (8|M0)               r230.0<1>:f   r230.0<1;0>:f     acc0.0<1;0>:f     r133.0<1>:f      {Compacted}
        mad (8|M0)               r240.0<1>:f   r240.0<1;0>:f     acc0.0<1;0>:f     r134.0<1>:f      {Compacted}
        mad (8|M0)               r241.0<1>:f   r241.0<1;0>:f     acc0.0<1;0>:f     r135.0<1>:f      {Compacted}
        mad (8|M0)               r242.0<1>:f   r242.0<1;0>:f     acc0.0<1;0>:f     r136.0<1>:f      {Compacted}
        mad (8|M0)               r243.0<1>:f   r243.0<1;0>:f     acc0.0<1;0>:f     r137.0<1>:f      {Compacted}
        mad (8|M0)               r221.0<1>:f   r221.0<1;0>:f     acc1.0<1;0>:f     r62.0<1>:f       {Compacted}
        mad (8|M0)               r224.0<1>:f   r224.0<1;0>:f     acc1.0<1;0>:f     r63.0<1>:f       {Compacted}
        mad (8|M0)               r183.0<1>:f   r183.0<1;0>:f     acc1.0<1;0>:f     r64.0<1>:f       {Compacted}
        mad (8|M0)               r222.0<1>:f   r222.0<1;0>:f     acc1.0<1;0>:f     r65.0<1>:f       {Compacted}
        mad (8|M0)               r225.0<1>:f   r225.0<1;0>:f     acc1.0<1;0>:f     r66.0<1>:f       {Compacted}
        mad (8|M0)               r236.0<1>:f   r236.0<1;0>:f     acc1.0<1;0>:f     r67.0<1>:f       {Compacted}
        mad (8|M0)               r223.0<1>:f   r223.0<1;0>:f     acc1.0<1;0>:f     r68.0<1>:f       {Compacted}
        mad (8|M0)               r226.0<1>:f   r226.0<1;0>:f     acc1.0<1;0>:f     r69.0<1>:f       {Compacted}
(~f0.0) goto (8|M0)                          L3992                  L3992                
L3968:
(W)     add (1|M0)               r129.3<1>:d   r129.3<0;1,0>:d   8:w               {Compacted}
(W)     jmpi                                 L720                                
L3992:
        join (8|M0)                          L4200                                
L4008:
        mov (8|M0)               r213.0<1>:ud  r228.0<1;1,0>:ud                
        mov (8|M0)               r214.0<1>:ud  r229.0<1;1,0>:ud                
        mov (8|M0)               r215.0<1>:ud  r227.0<1;1,0>:ud                
        mov (8|M0)               r216.0<1>:ud  r230.0<1;1,0>:ud                
        mov (8|M0)               r217.0<1>:ud  r240.0<1;1,0>:ud                
        mov (8|M0)               r218.0<1>:ud  r241.0<1;1,0>:ud                 {F@7}
        mov (8|M0)               r219.0<1>:ud  r242.0<1;1,0>:ud                 {F@7}
        mov (8|M0)               r220.0<1>:ud  r243.0<1;1,0>:ud                 {F@7}
        mov (8|M0)               r205.0<1>:f   r221.0<1;1,0>:f                  {Compacted,F@7}
        mov (8|M0)               r206.0<1>:f   r224.0<1;1,0>:f                  {Compacted,F@7}
        mov (8|M0)               r207.0<1>:f   r183.0<1;1,0>:f                  {Compacted,F@7}
        mov (8|M0)               r208.0<1>:f   r222.0<1;1,0>:f                  {Compacted,F@7}
        mov (8|M0)               r209.0<1>:f   r225.0<1;1,0>:f                  {Compacted,F@7}
        mov (8|M0)               r210.0<1>:f   r236.0<1;1,0>:f                  {Compacted,F@7}
        mov (8|M0)               r211.0<1>:f   r223.0<1;1,0>:f                  {Compacted,F@7}
        mov (8|M0)               r212.0<1>:f   r226.0<1;1,0>:f                  {Compacted,F@7}
L4200:
        join (8|M0)                          L4216                                
L4216:
(W)     shl (1|M0)               r2.0<1>:d     r129.1<0;1,0>:d   9:w               {Compacted}
        mov (8|M0)               r5.0<1>:f     r213.0<1;1,0>:f                  {Compacted,I@7}
        mov (8|M0)               r7.0<1>:f     r214.0<1;1,0>:f                  {Compacted,I@7}
        mov (8|M0)               r9.0<1>:f     r215.0<1;1,0>:f                  {Compacted,I@7}
        mov (8|M0)               r11.0<1>:f    r216.0<1;1,0>:f                  {Compacted,I@7}
(W)     or (1|M0)                r4.0<1>:d     r2.0<0;1,0>:d     268435456:d               {I@1}
(W)     or (1|M0)                r6.0<1>:d     r2.0<0;1,0>:d     268435488:d              
(W)     or (1|M0)                r8.0<1>:d     r2.0<0;1,0>:d     268435520:d              
(W)     or (1|M0)                r10.0<1>:d    r2.0<0;1,0>:d     268435552:d              
        mov (8|M0)               r13.0<1>:f    r217.0<1;1,0>:f                  {Compacted}
(W)     or (1|M0)                r12.0<1>:d    r2.0<0;1,0>:d     268435584:d              
(W)     send.slm (1|M0)          null     r4      r5:1    0x0            0x0200B704           {A@5,$14} // wr:1+1, rd:0; store.slm.d64x4t.a32
        mov (8|M0)               r15.0<1>:f    r218.0<1;1,0>:f                  {Compacted}
(W)     or (1|M0)                r14.0<1>:d    r2.0<0;1,0>:d     268435616:d              
(W)     send.slm (1|M0)          null     r6      r7:1    0x0            0x0200B704           {A@5,$15} // wr:1+1, rd:0; store.slm.d64x4t.a32
        mov (8|M0)               r17.0<1>:f    r219.0<1;1,0>:f                  {Compacted}
(W)     or (1|M0)                r16.0<1>:d    r2.0<0;1,0>:d     268435648:d              
(W)     send.slm (1|M0)          null     r8      r9:1    0x0            0x0200B704           {A@5,$0} // wr:1+1, rd:0; store.slm.d64x4t.a32
        mov (8|M0)               r19.0<1>:f    r220.0<1;1,0>:f                  {Compacted}
(W)     or (1|M0)                r18.0<1>:d    r2.0<0;1,0>:d     268435680:d              
(W)     send.slm (1|M0)          null     r10     r11:1   0x0            0x0200B704           {A@5,$1} // wr:1+1, rd:0; store.slm.d64x4t.a32
        mov (8|M0)               r21.0<1>:f    r205.0<1;1,0>:f                  {Compacted}
(W)     or (1|M0)                r20.0<1>:d    r2.0<0;1,0>:d     268435712:d              
(W)     send.slm (1|M0)          null     r12     r13:1   0x0            0x0200B704           {A@5,$2} // wr:1+1, rd:0; store.slm.d64x4t.a32
        mov (8|M0)               r23.0<1>:f    r206.0<1;1,0>:f                  {Compacted}
(W)     or (1|M0)                r22.0<1>:d    r2.0<0;1,0>:d     268435744:d              
(W)     send.slm (1|M0)          null     r14     r15:1   0x0            0x0200B704           {A@5,$3} // wr:1+1, rd:0; store.slm.d64x4t.a32
        mov (8|M0)               r25.0<1>:f    r207.0<1;1,0>:f                  {Compacted}
(W)     or (1|M0)                r24.0<1>:d    r2.0<0;1,0>:d     268435776:d              
(W)     send.slm (1|M0)          null     r16     r17:1   0x0            0x0200B704           {A@5,$4} // wr:1+1, rd:0; store.slm.d64x4t.a32
        mov (8|M0)               r27.0<1>:f    r208.0<1;1,0>:f                  {Compacted}
(W)     or (1|M0)                r26.0<1>:d    r2.0<0;1,0>:d     268435808:d              
(W)     send.slm (1|M0)          null     r18     r19:1   0x0            0x0200B704           {A@5,$5} // wr:1+1, rd:0; store.slm.d64x4t.a32
        mov (8|M0)               r29.0<1>:f    r209.0<1;1,0>:f                  {Compacted}
(W)     or (1|M0)                r28.0<1>:d    r2.0<0;1,0>:d     268435840:d              
(W)     send.slm (1|M0)          null     r20     r21:1   0x0            0x0200B704           {A@5,$6} // wr:1+1, rd:0; store.slm.d64x4t.a32
        mov (8|M0)               r31.0<1>:f    r210.0<1;1,0>:f                  {Compacted}
(W)     or (1|M0)                r30.0<1>:d    r2.0<0;1,0>:d     268435872:d              
(W)     send.slm (1|M0)          null     r22     r23:1   0x0            0x0200B704           {A@5,$7} // wr:1+1, rd:0; store.slm.d64x4t.a32
        mov (8|M0)               r33.0<1>:f    r211.0<1;1,0>:f                  {Compacted}
(W)     or (1|M0)                r32.0<1>:d    r2.0<0;1,0>:d     268435904:d              
(W)     send.slm (1|M0)          null     r24     r25:1   0x0            0x0200B704           {A@5,$8} // wr:1+1, rd:0; store.slm.d64x4t.a32
        mov (8|M0)               r35.0<1>:f    r212.0<1;1,0>:f                  {Compacted}
(W)     or (1|M0)                r34.0<1>:d    r2.0<0;1,0>:d     268435936:d              
(W)     send.slm (1|M0)          null     r26     r27:1   0x0            0x0200B704           {A@5,$9} // wr:1+1, rd:0; store.slm.d64x4t.a32
(W)     send.slm (1|M0)          null     r28     r29:1   0x0            0x0200B704           {A@4,$10} // wr:1+1, rd:0; store.slm.d64x4t.a32
(W)     send.slm (1|M0)          null     r30     r31:1   0x0            0x0200B704           {A@3,$11} // wr:1+1, rd:0; store.slm.d64x4t.a32
(W)     send.slm (1|M0)          null     r32     r33:1   0x0            0x0200B704           {A@2,$12} // wr:1+1, rd:0; store.slm.d64x4t.a32
(W)     send.slm (1|M0)          null     r34     r35:1   0x0            0x0200B704           {A@1,$13} // wr:1+1, rd:0; store.slm.d64x4t.a32
(W)     send.slm (1|M0)          r36      r128    null:0  0x0            0x0210001F           {$14} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r37.2<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r37.10<1>:ub  r128.11<0;1,0>:ub                {F@1}
(W)     mov (8|M0)               null<1>:ud    r36.0<1;1,0>:ud                  {$14.dst}
(W)     send.gtwy (1|M0)         null     r37     null:0  0x0            0x02000004           {A@2,$15} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     shl (1|M0)               r129.4<1>:d   r129.1<0;1,0>:d   5:w              
        shl (8|M0)               r231.0<1>:d   r180.0<1;1,0>:d   2:w               {Compacted}
(W)     mov (1|M0)               r44.0<1>:f    2.524509e-29:f                              
(W)     mov (1|M0)               r48.0<1>:f    2.524663e-29:f                              
(W)     mov (1|M0)               r52.0<1>:f    2.524817e-29:f                              
(W)     mov (1|M0)               r56.0<1>:f    0x10000800:f                              
        add (8|M0)               acc0.0<1>:d   r129.4<0;1,0>:d   r231.0<1;1,0>:d  {I@1}
        add3 (8|M0)              r45.0<1>:d    r129.4<0;0>:d     r231.0<1;0>:d     r44.0<0>:d       {F@4}
        add3 (8|M0)              r49.0<1>:d    r129.4<0;0>:d     r231.0<1;0>:d     r48.0<0>:d       {F@3}
        add3 (8|M0)              r53.0<1>:d    r129.4<0;0>:d     r231.0<1;0>:d     r52.0<0>:d       {F@2}
(W)     mov (1|M0)               r60.0<1>:f    0x10000A00:f                              
        or (8|M0)                r39.0<1>:d    acc0.0<1;1,0>:d   268435456:d              
        send.slm (8|M0)          r46      r45     null:0  0x0            0x02100500           {A@4,$0} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r50      r49     null:0  0x0            0x02100500           {A@3,$1} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r54      r53     null:0  0x0            0x02100500           {A@2,$2} // wr:1+0, rd:1; load.slm.d32.a32
        add3 (8|M0)              r57.0<1>:d    r129.4<0;0>:d     r231.0<1;0>:d     r56.0<0>:d       {F@2}
        send.slm (8|M0)          r43      r39     null:0  0x0            0x02100500           {A@2,$3} // wr:1+0, rd:1; load.slm.d32.a32
(W)     mov (1|M0)               r64.0<1>:f    0x10000C00:f                              
        add3 (8|M0)              r61.0<1>:d    r129.4<0;0>:d     r231.0<1;0>:d     r60.0<0>:d       {F@2}
(W)     mov (1|M0)               r68.0<1>:f    0x10000E00:f                              
        sync.nop                             null                             {Compacted,I@2}
        send.slm (8|M0)          r58      r57     null:0  0x0            0x02100500           {$4} // wr:1+0, rd:1; load.slm.d32.a32
(W)     shl (1|M0)               r40.0<1>:d    r129.0<0;1,0>:d   8:w               {Compacted}
        add3 (8|M0)              r65.0<1>:d    r129.4<0;0>:d     r231.0<1;0>:d     r64.0<0>:d       {F@2}
        send.slm (8|M0)          r62      r61     null:0  0x0            0x02100500           {A@3,$5} // wr:1+0, rd:1; load.slm.d32.a32
        add3 (8|M0)              r69.0<1>:d    r129.4<0;0>:d     r231.0<1;0>:d     r68.0<0>:d       {F@1}
(W)     mov (1|M0)               r41.0<1>:d    16:w                              
(W)     add (1|M0)               r129.5<1>:d   r40.0<0;1,0>:d    r129.4<0;1,0>:d  {I@4}
        send.slm (8|M0)          r66      r65     null:0  0x0            0x02100500           {A@4,$6} // wr:1+0, rd:1; load.slm.d32.a32
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r179.0<0;1,0>:ud  0x20:uw             
        send.slm (8|M0)          r70      r69     null:0  0x0            0x02100500           {A@4,$7} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$3.dst}
        add (8|M0)               acc0.0<1>:f   r43.0<1;1,0>:f    r46.0<1;1,0>:f   {Compacted,$0.dst}
(W)     bfn.0xEA (1|M0)          r42.0<1>:ud   r129.5<0;0>:ud    r179.0<0;0>:ud    r41.0<0>:ud      {I@2} // s0|s1&s2
(W)     and (1|M0)               r179.1<1>:d   r179.0<0;1,0>:d   16:w               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r50.0<1;1,0>:f   {Compacted,$1.dst}
        add (8|M0)               r233.0<1>:d   r42.0<0;1,0>:d    r180.0<1;1,0>:d  {Compacted,I@2}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r54.0<1;1,0>:f   {Compacted,$2.dst}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r58.0<1;1,0>:f   {Compacted,$4.dst}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r62.0<1;1,0>:f   {Compacted,$5.dst}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r66.0<1;1,0>:f   {Compacted,$6.dst}
        add (8|M0)               r232.0<1>:f   acc0.0<1;1,0>:f   r70.0<1;1,0>:f   {Compacted,$7.dst}
(f1.0)  goto (8|M0)                          L5600                  L5600                
L5536:
(W)     mov (1|M0)               a0.0<1>:ud    r3.2<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$14.src}
        shl (8|M0)               r4.0<1>:d     r233.0<1;1,0>:d   2:w               {Compacted,I@3}
        send.ugm (8|M0)          null     r4      r232:1  a0.0        0x22000504           {ExBSO,A@1,$8} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        goto (8|M0)                          L5600                  L5664                
L5600:
        join (8|M0)                          L5664                                
L5616:
(W)     mov (1|M0)               a0.0<1>:ud    r3.1<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$8.src}
        shl (8|M0)               r4.0<1>:d     r233.0<1;1,0>:d   2:w               {Compacted,$14.src}
        send.ugm (8|M0)          null     r4      r232:1  a0.0        0x22000504           {ExBSO,A@1,$9} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L5664:
        join (8|M0)                          L5680                                
L5680:
        sync.allrd                           ($8,$9)                
(W)     mov (1|M0)               r4.0<1>:f     2.524432e-29:f                               {$14.src}
(W)     mov (1|M0)               r8.0<1>:f     2.524586e-29:f                               {$0.src}
(W)     mov (1|M0)               r12.0<1>:f    2.52474e-29:f                               {$2.src}
(W)     mov (1|M0)               r16.0<1>:f    0x10000700:f                               {$4.src}
(W)     mov (1|M0)               r20.0<1>:f    0x10000900:f                               {$6.src}
        add3 (8|M0)              r5.0<1>:d     r129.4<0;0>:d     r231.0<1;0>:d     r4.0<0>:d        {F@5}
        add3 (8|M0)              r9.0<1>:d     r129.4<0;0>:d     r231.0<1;0>:d     r8.0<0>:d        {F@4}
        add3 (8|M0)              r13.0<1>:d    r129.4<0;0>:d     r231.0<1;0>:d     r12.0<0>:d       {F@3}
        add3 (8|M0)              r17.0<1>:d    r129.4<0;0>:d     r231.0<1;0>:d     r16.0<0>:d       {F@2}
(W)     mov (1|M0)               r24.0<1>:f    0x10000B00:f                              
        sync.nop                             null                             {Compacted,$15.src}
        send.slm (8|M0)          r6       r5      null:0  0x0            0x02100500           {A@4,$14} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$1.src}
        send.slm (8|M0)          r10      r9      null:0  0x0            0x02100500           {A@3,$0} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$3.src}
        send.slm (8|M0)          r14      r13     null:0  0x0            0x02100500           {A@2,$2} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,I@1}
        sync.nop                             null                             {Compacted,$5.src}
        send.slm (8|M0)          r18      r17     null:0  0x0            0x02100500           {$4} // wr:1+0, rd:1; load.slm.d32.a32
        add3 (8|M0)              r21.0<1>:d    r129.4<0;0>:d     r231.0<1;0>:d     r20.0<0>:d       {F@2}
(W)     mov (1|M0)               r28.0<1>:f    0x10000D00:f                               {$10.src}
        add3 (8|M0)              r25.0<1>:d    r129.4<0;0>:d     r231.0<1;0>:d     r24.0<0>:d       {F@2}
(W)     mov (1|M0)               r32.0<1>:f    0x10000F00:f                               {$12.src}
(W)     mov (1|M0)               r36.0<1>:d    8:w                              
        sync.nop                             null                             {Compacted,$7.src}
        send.slm (8|M0)          r22      r21     null:0  0x0            0x02100500           {A@3,$6} // wr:1+0, rd:1; load.slm.d32.a32
        add3 (8|M0)              r29.0<1>:d    r129.4<0;0>:d     r231.0<1;0>:d     r28.0<0>:d       {F@2}
        send.slm (8|M0)          r26      r25     null:0  0x0            0x02100500           {A@3,$10} // wr:1+0, rd:1; load.slm.d32.a32
        add3 (8|M0)              r33.0<1>:d    r129.4<0;0>:d     r231.0<1;0>:d     r32.0<0>:d       {F@1}
(W)     bfn.0xFE (1|M0)          r37.0<1>:ud   r129.5<0;0>:ud    r179.1<0;0>:ud    r36.0<0>:ud      {I@3} // s0|s1|s2
        sync.nop                             null                             {Compacted,$0.dst}
        add (8|M0)               acc0.0<1>:f   r6.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,$14.dst}
        send.slm (8|M0)          r30      r29     null:0  0x0            0x02100500           {A@3,$11} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$13.src}
        send.slm (8|M0)          r34      r33     null:0  0x0            0x02100500           {A@2,$12} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r235.0<1>:d   r37.0<0;1,0>:d    r180.0<1;1,0>:d  {Compacted,I@1}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted,$2.dst}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r18.0<1;1,0>:f   {Compacted,$4.dst}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r22.0<1;1,0>:f   {Compacted,$6.dst}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r26.0<1;1,0>:f   {Compacted,$10.dst}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r30.0<1;1,0>:f   {Compacted,$11.dst}
        add (8|M0)               r234.0<1>:f   acc0.0<1;1,0>:f   r34.0<1;1,0>:f   {Compacted,$12.dst}
(f1.0)  goto (8|M0)                          L6312                  L6312                
L6256:
(W)     mov (1|M0)               a0.0<1>:ud    r3.2<0;1,0>:d                    {A@1}
        shl (8|M0)               r4.0<1>:d     r235.0<1;1,0>:d   2:w               {Compacted,I@3}
        send.ugm (8|M0)          null     r4      r234:1  a0.0        0x22000504           {ExBSO,A@1,$13} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        goto (8|M0)                          L6312                  L6368                
L6312:
        join (8|M0)                          L6368                                
L6328:
(W)     mov (1|M0)               a0.0<1>:ud    r3.1<0;1,0>:d                    {A@1}
        shl (8|M0)               r4.0<1>:d     r235.0<1;1,0>:d   2:w               {Compacted,$13.src}
        send.ugm (8|M0)          null     r4      r234:1  a0.0        0x22000504           {ExBSO,A@1,$15} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L6368:
        join (8|M0)                          L6384                                
L6384:
(W)     mov (8|M0)               r255.0<1>:f   r128.0<1;1,0>:f                  {Compacted}
(W)     send.gtwy (1|M0)         null     r255    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L6408:
(W)     mov (16|M0)              null<1>:ud    0x25E5DF17:ud                             
(W)     mov (16|M0)              null<1>:ud    0xE15803A1:ud                             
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
        illegal                
