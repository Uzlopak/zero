L0:
(W)     mov (8|M0)               r255.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r255.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r255.2<1>:ud  r255.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r255    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r111.0<1>:ud  r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     shr (1|M0)               r112.0<1>:ud  r2.1<0;1,0>:ud    8:w               {A@1}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r112.0<0;1,0>:d   0:w               {I@1}
(f0.0)  goto (8|M0)                          L24312                  L24312                
L160:
(W)     shl (1|M0)               r112.1<1>:d   r111.1<0;1,0>:d   6:w               {Compacted}
(W)     and (1|M0)               r2.12<2>:b    r111.8<0;1,0>:b   7:w              
(W)     add (1|M0)               r3.2<1>:d     r2.0<0;1,0>:d     -1:w               {Compacted}
(W)     mov (1|M0)               r2.4<1>:d     r111.8<0;1,0>:ub                
        mov (8|M0)               r9.0<1>:w     0x76543210:v                              
(W)     shr (1|M0)               r2.6<1>:ud    r112.1<0;1,0>:ud  3:w               {I@5}
(W)     mov (1|M0)               r3.0<1>:d     r2.12<0;1,0>:ub                  {I@5}
(W)     shr (1|M0)               r4.0<1>:ud    r3.2<0;1,0>:ud    3:w               {I@5}
(W)     shl (1|M0)               r5.1<1>:d     r2.1<0;1,0>:d     2:w               {Compacted}
(W)     shl (1|M0)               r112.2<1>:d   r111.6<0;1,0>:d   7:w              
(W)     shl (1|M0)               r8.0<1>:d     r2.4<0;1,0>:d     3:w               {Compacted,I@7}
(W)     or (1|M0)                r3.1<1>:d     r2.6<0;1,0>:d     r3.0<0;1,0>:d    {I@5}
        mov (8|M0)               r10.0<1>:d    r9.0<1;1,0>:w                   
(W)     and (1|M0)               r3.8<2>:b     r111.8<0;1,0>:b   -2:w              
(W)     shl (1|M0)               r2.3<1>:d     r2.4<0;1,0>:d     2:w              
(W)     shr (1|M0)               r2.5<1>:ud    r2.4<0;1,0>:ud    3:w              
(W)     sel (1|M0)    (lt)f0.0   r5.0<1>:ud    r3.1<0;1,0>:ud    r4.0<0;1,0>:ud   {I@5}
        add3 (8|M0)              r11.0<1>:d    r112.2<0;0>:d     r8.0<0;0>:d       r10.0<1>:d       {I@5}
(W)     mov (1|M0)               r117.4<1>:d   r3.8<0;1,0>:ub                   {I@5}
(W)     and (1|M0)               r3.1<1>:d     r2.3<0;1,0>:d     4:w               {I@5}
(W)     shl (1|M0)               r3.3<1>:d     r2.4<0;1,0>:d     9:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r5.0<0;1,0>:ud    r5.2<0;1,0>:uw   {I@5}
        shl (8|M0)               r118.0<1>:d   r10.0<1;1,0>:d    2:w               {Compacted}
(W)     shl (1|M0)               r2.3<1>:d     r117.4<0;1,0>:d   3:w               {I@5}
(W)     mach (1|M0)              r7.0<1>:ud    r5.0<0;1,0>:ud    r5.1<0;1,0>:ud   {AccWrEn}
(W)     or (1|M0)                r117.0<1>:d   r3.3<0;1,0>:d     268435456:d               {I@5}
(W)     or (1|M0)                r117.1<1>:d   r3.3<0;1,0>:d     268435712:d              
(W)     shl (1|M0)               r3.3<1>:d     r2.5<0;1,0>:d     8:w              
        add (8|M0)               r122.0<1>:d   r2.3<0;1,0>:d     r10.0<1;1,0>:d   {Compacted,I@5}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        mul (8|M0)               acc0.0<1>:ud  r11.0<1;1,0>:ud   r112.0<0;1,0>:uw
(W)     or (1|M0)                r2.3<1>:d     r3.1<0;1,0>:d     1:w              
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r2.5<0;1,0>:d     0:w              
        mach (8|M0)              r13.0<1>:ud   r11.0<1;1,0>:ud   r112.0<0;1,0>:ud {AccWrEn,Compacted}
(W)     mov (1|M0)               r112.5<1>:ud  r6.0<0;1,0>:ud                   {I@5}
(W)     shl (1|M0)               r119.2<1>:d   r3.1<0;1,0>:d     3:w              
(W)     shl (1|M0)               r2.4<1>:d     r2.3<0;1,0>:d     10:w               {I@5}
(W)     shl (1|M0)               r126.3<1>:d   r2.3<0;1,0>:d     3:w               {Compacted}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mul (8|M0)               r14.0<1>:d    r13.0<1;1,0>:d    0xB0:uw              {I@6}
(W)     or (1|M0)                r2.3<1>:d     r3.1<0;1,0>:d     3:w              
        add (8|M0)               r115.0<1>:d   r8.0<0;1,0>:d     r10.0<1;1,0>:d   {Compacted}
        or (8|M0)                r120.0<1>:d   r119.2<0;1,0>:d   r10.0<1;1,0>:d   {Compacted,I@7}
        mul (8|M0)               acc0.0<1>:ud  r12.0<1;1,0>:ud   0xB0:uw              {I@5}
        add (8|M0)               r127.0<1>:d   r126.3<0;1,0>:d   r10.0<1;1,0>:d   {Compacted}
(W)     shl (1|M0)               r129.5<1>:d   r2.3<0;1,0>:d     3:w               {I@5}
        mach (8|M0)              r5.0<1>:ud    r12.0<1;1,0>:ud   0xB0:ud              {AccWrEn,Compacted}
(W&f0.1) sel (1|M0)              r112.3<1>:d   r1.0<0;1,0>:d     r1.2<0;1,0>:d   
(W&f0.1) sel (1|M0)              r112.4<1>:d   r1.1<0;1,0>:d     r1.3<0;1,0>:d   
        cmp (8|M0)    (eq)f1.0   null<1>:w     r9.0<1;1,0>:w     2:w              
        add (8|M0)               r132.0<1>:d   r129.5<0;1,0>:d   r10.0<1;1,0>:d   {Compacted,I@5}
        mov (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M0)               r6.0<1>:d     r5.0<1;1,0>:d     r14.0<1;1,0>:d   {Compacted,I@6}
(W)     shl (1|M0)               r5.1<1>:d     r2.5<0;1,0>:d     9:w              
        cmp (8|M0)    (eq)f0.0   null<1>:w     r9.0<1;1,0>:w     4:w              
        cmp (8|M0)    (eq)f0.1   null<1>:w     r9.0<1;1,0>:w     3:w              
        addc (8|M0)              r113.0<1>:ud  r4.0<1;1,0>:ud    r1.4<0;1,0>:ud   {AccWrEn,Compacted,I@5}
(W)     shl (1|M0)               r4.0<1>:d     r3.0<0;1,0>:d     10:w               {Compacted}
        cmp (8|M0)    (eq)f1.1   null<1>:w     r9.0<1;1,0>:w     1:w              
        shl (8|M0)               r122.0<1>:d   r122.0<1;1,0>:d   2:w               {Compacted}
(W)     or (1|M0)                r119.7<1>:d   r2.4<0;1,0>:d     268443648:d              
(W)     or (1|M0)                r126.0<1>:d   r2.4<0;1,0>:d     268443904:d              
(W)     or (1|M0)                r5.0<1>:d     r4.0<0;1,0>:d     268443648:d               {I@5}
(W)     shl (1|M0)               r4.0<1>:d     r3.0<0;1,0>:d     5:w               {Compacted}
(W)     or (1|M0)                r3.0<2>:b     r111.8<0;1,0>:b   1:w              
(W)     or (1|M0)                r126.1<1>:d   r2.4<0;1,0>:d     268444160:d              
(W)     or (1|M0)                r126.2<1>:d   r2.4<0;1,0>:d     268444416:d              
(W)     add (1|M0)               r117.2<1>:d   r5.0<0;1,0>:d     r5.1<0;1,0>:d    {I@5}
        add (8|M0)               r118.0<1>:d   r4.0<0;1,0>:d     r118.0<1;1,0>:d  {Compacted,I@5}
(W)     mov (1|M0)               r5.0<1>:f     0x10004400:f                               {I@2}
(W)     mov (1|M0)               r119.4<1>:d   r3.0<0;1,0>:ub                  
(W)     or (1|M0)                r3.0<1>:d     r3.1<0;1,0>:d     2:w               {Compacted}
        shl (8|M0)               r115.0<1>:d   r115.0<1;1,0>:d   2:w               {Compacted}
        shl (8|M0)               r120.0<1>:d   r120.0<1;1,0>:d   2:w               {Compacted}
        add3 (8|M0)              r118.0<1>:d   r3.3<0;0>:d       r118.0<1;0>:d     r5.0<0>:d        {A@1}
(W)     shl (1|M0)               r5.0<1>:d     r119.4<0;1,0>:d   3:w               {Compacted,I@5}
(W)     shl (1|M0)               r129.0<1>:d   r3.0<0;1,0>:d     3:w               {Compacted,I@5}
        shl (8|M0)               r127.0<1>:d   r127.0<1;1,0>:d   2:w               {Compacted}
        shl (8|M0)               r132.0<1>:d   r132.0<1;1,0>:d   2:w               {Compacted}
        add3 (8|M0)              r114.0<1>:ud  acc0.0<1;0>:ud    r6.0<1;0>:ud      r1.5<0>:ud      
        add (8|M0)               r124.0<1>:d   r5.0<0;1,0>:d     r10.0<1;1,0>:d   {Compacted,I@5}
        add (8|M0)               r130.0<1>:d   r129.0<0;1,0>:d   r10.0<1;1,0>:d   {Compacted,I@5}
(W)     shl (1|M0)               r2.4<1>:d     r2.3<0;1,0>:d     10:w              
(W)     shl (1|M0)               r4.0<1>:d     r119.4<0;1,0>:d   9:w               {Compacted}
(W)     shl (1|M0)               r3.2<1>:d     r3.0<0;1,0>:d     10:w               {Compacted}
        shl (8|M0)               r124.0<1>:d   r124.0<1;1,0>:d   2:w               {Compacted,I@5}
        shl (8|M0)               r130.0<1>:d   r130.0<1;1,0>:d   2:w               {Compacted,I@5}
(W)     shl (1|M0)               r6.0<1>:d     r117.4<0;1,0>:d   9:w               {Compacted}
(W)     shl (1|M0)               r6.1<1>:d     r3.1<0;1,0>:d     10:w               {Compacted}
(W)     mov (1|M0)               r212.4<1>:uw  f1.0<0;1,0>:uw                   {Compacted}
(W)     mov (1|M0)               r212.2<1>:uw  f0.0<0;1,0>:uw                   {Compacted}
(W)     mov (1|M0)               r212.3<1>:uw  f0.1<0;1,0>:uw                  
        add (8|M0)               r123.0<1>:d   r122.0<1;1,0>:d   268451840:d              
        add (8|M0)               r116.0<1>:d   r115.0<1;1,0>:d   268451840:d              
        add (8|M0)               r121.0<1>:d   r120.0<1;1,0>:d   268452864:d              
        add (8|M0)               r128.0<1>:d   r127.0<1;1,0>:d   268452864:d              
        add (8|M0)               r133.0<1>:d   r132.0<1;1,0>:d   268452864:d              
        add (8|M0)               r125.0<1>:d   r124.0<1;1,0>:d   268451840:d              
        add (8|M0)               r131.0<1>:d   r130.0<1;1,0>:d   268452864:d              
(W)     shl (1|M0)               r112.7<1>:d   r112.0<0;1,0>:d   3:w               {Compacted}
(W)     mov (1|M0)               r129.6<1>:f   0xF0F0F0F:f                              
(W)     mov (1|M0)               r129.7<1>:d   15:w                              
        mov (8|M0)               r134.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r135.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r136.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r137.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r138.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r139.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r140.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r141.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r142.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r143.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r144.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r145.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r146.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r147.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r148.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r149.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r150.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r151.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r152.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r153.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r154.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r155.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r156.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r157.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r158.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r159.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r160.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r161.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r162.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r163.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r164.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r165.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r166.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r167.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r168.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r169.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r170.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r171.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r172.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r173.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r174.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r175.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r176.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r177.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r178.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r179.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r180.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r181.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r182.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r183.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r184.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r185.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r186.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r187.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r188.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r189.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r190.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r191.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r192.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r193.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r194.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r195.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r196.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r197.0<1>:f   0.0:f                               {Compacted}
(W)     mov (1|M0)               r198.0<1>:d   0:w                              
(W)     mov (1|M0)               r112.6<1>:d   r7.0<0;1,0>:d                   
(W)     mov (1|M0)               r212.5<1>:uw  f1.1<0;1,0>:uw                  
(W)     or (1|M0)                r117.3<1>:d   r117.2<0;1,0>:d   256:w              
(W)     or (1|M0)                r129.1<1>:d   r2.4<0;1,0>:d     268443648:d              
(W)     or (1|M0)                r129.2<1>:d   r2.4<0;1,0>:d     268443904:d              
(W)     or (1|M0)                r129.3<1>:d   r2.4<0;1,0>:d     268444160:d              
(W)     or (1|M0)                r129.4<1>:d   r2.4<0;1,0>:d     268444416:d              
(W)     or (1|M0)                r119.5<1>:d   r4.0<0;1,0>:d     268435456:d              
(W)     or (1|M0)                r119.6<1>:d   r4.0<0;1,0>:d     268435712:d              
(W)     or (1|M0)                r126.4<1>:d   r3.2<0;1,0>:d     268443648:d              
(W)     or (1|M0)                r126.5<1>:d   r3.2<0;1,0>:d     268443904:d              
(W)     or (1|M0)                r126.6<1>:d   r3.2<0;1,0>:d     268444160:d              
(W)     or (1|M0)                r126.7<1>:d   r3.2<0;1,0>:d     268444416:d              
        cmp (8|M0)    (eq)f1.0   null<1>:w     r9.0<1;1,0>:w     5:w              
        cmp (8|M0)    (eq)f0.0   null<1>:w     r9.0<1;1,0>:w     7:w              
        cmp (8|M0)    (eq)f0.1   null<1>:w     r9.0<1;1,0>:w     6:w              
(W)     or (1|M0)                r117.5<1>:d   r6.0<0;1,0>:d     268435456:d              
(W)     or (1|M0)                r119.3<1>:d   r6.0<0;1,0>:d     268435712:d              
(W)     or (1|M0)                r117.6<1>:d   r6.1<0;1,0>:d     268443648:d              
(W)     or (1|M0)                r117.7<1>:d   r6.1<0;1,0>:d     268443904:d              
(W)     or (1|M0)                r119.0<1>:d   r6.1<0;1,0>:d     268444160:d              
(W)     or (1|M0)                r119.1<1>:d   r6.1<0;1,0>:d     268444416:d              
        add (8|M0)               r122.0<1>:d   r122.0<1;1,0>:d   268452352:d              
        add (8|M0)               r115.0<1>:d   r115.0<1;1,0>:d   268452352:d              
        add (8|M0)               r120.0<1>:d   r120.0<1;1,0>:d   268453120:d              
        add (8|M0)               r127.0<1>:d   r127.0<1;1,0>:d   268453120:d              
        add (8|M0)               r132.0<1>:d   r132.0<1;1,0>:d   268453120:d              
        add (8|M0)               r124.0<1>:d   r124.0<1;1,0>:d   268452352:d              
        add (8|M0)               r130.0<1>:d   r130.0<1;1,0>:d   268453120:d              
// Cache 20 SLM bases in spare GRFs; the 256-GRF allocation is unchanged.
// Logical/native SIMD8: word token*8+lane holds that lane's channel pair.
// A 256-byte load covers all eight GRFs, with stride 8 between tokens.
// Issue each merged SLM read at the later original load to preserve register lifetimes.
        sync.nop                             null                             {A@1}
(W)     mov (1|M0)               r213.0<1>:ud  r119.0<0;1,0>:ud
(W)     mov (1|M0)               r214.0<1>:ud  r117.6<0;1,0>:ud
(W)     mov (1|M0)               r215.0<1>:ud  r119.1<0;1,0>:ud
(W)     mov (1|M0)               r216.0<1>:ud  r117.5<0;1,0>:ud
(W)     mov (1|M0)               r217.0<1>:ud  r117.7<0;1,0>:ud
(W)     mov (1|M0)               r218.0<1>:ud  r119.3<0;1,0>:ud
(W)     mov (1|M0)               r219.0<1>:ud  r119.5<0;1,0>:ud
(W)     mov (1|M0)               r220.0<1>:ud  r119.7<0;1,0>:ud
(W)     mov (1|M0)               r221.0<1>:ud  r119.6<0;1,0>:ud
(W)     mov (1|M0)               r222.0<1>:ud  r126.0<0;1,0>:ud
(W)     mov (1|M0)               r223.0<1>:ud  r126.1<0;1,0>:ud
(W)     mov (1|M0)               r224.0<1>:ud  r126.2<0;1,0>:ud
(W)     mov (1|M0)               r225.0<1>:ud  r126.4<0;1,0>:ud
(W)     mov (1|M0)               r226.0<1>:ud  r129.1<0;1,0>:ud
(W)     mov (1|M0)               r227.0<1>:ud  r126.5<0;1,0>:ud
(W)     mov (1|M0)               r228.0<1>:ud  r126.6<0;1,0>:ud
(W)     mov (1|M0)               r229.0<1>:ud  r126.7<0;1,0>:ud
(W)     mov (1|M0)               r230.0<1>:ud  r129.2<0;1,0>:ud
(W)     mov (1|M0)               r231.0<1>:ud  r129.3<0;1,0>:ud
(W)     mov (1|M0)               r232.0<1>:ud  r129.4<0;1,0>:ud
        sync.nop                             null                             {A@1}
L2464:
(W)     shr (1|M0)               r2.3<1>:ud    r198.0<0;1,0>:ud  3:w              
(W)     and (1|M0)               r198.1<1>:d   r198.0<0;1,0>:d   7:w               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    0xB0:uw              {I@2}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r198.1<0;1,0>:ud  0x4:uw              {I@2}
(W)     shl (1|M0)               r198.2<1>:d   r198.1<0;1,0>:d   3:w              
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    0xB0:ud              {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r199.0<1>:ud  r113.0<1;1,0>:ud  r3.0<0;1,0>:ud   {AccWrEn,Compacted,I@1}
        add3 (8|M0)              r200.0<1>:ud  acc0.0<1;0>:ud    r114.0<1;0>:ud    r4.0<0>:ud      
        mov (8|M0)               r6.0<2>:d     r199.0<1;1,0>:d                  {I@2}
        mov (8|M0)               r6.1<2>:d     r200.0<1;1,0>:d                  {I@2}
// Retain the exact header bits across eight K32 sub-blocks in spare GRFs.
(W) mov (1|M0) r245.0<1>:uw f1.1<0;1,0>:uw
(W) cmp (8|M0) (eq)f1.1 null<1>:ud r198.1<0;1,0>:ud 0:ud
(f1.1) send.ugm (8|M0)          r233     r6      null:0  0x0            0x04403580           {A@1,$2} // wr:2+0, rd:4; load.ugm.d32x4.a64
sync.nop null {$2.dst}
(W) mov (8|M0) r201.0<1>:ud r233.0<1;1,0>:ud
(W) mov (8|M0) r202.0<1>:ud r234.0<1;1,0>:ud
(W) mov (8|M0) r203.0<1>:ud r235.0<1;1,0>:ud
(W) mov (8|M0) r204.0<1>:ud r236.0<1;1,0>:ud
sync.nop null {I@1}
(W) mov (1|M0) f1.1<1>:uw r245.0<0;1,0>:uw
        mov (8|M0)               r205.0<1>:f   r202.0<1;1,0>:f                  {Compacted,$2.dst}
        mov (8|M0)               r206.0<1>:f   r203.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r207.0<1>:uw  r201.0<2;1,0>:uw                
        mov (8|M0)               r207.8<1>:uw  r201.1<2;1,0>:uw                
(f1.1)  goto (8|M0)                          L2872                  L2872                
L2696:
(W)     add (1|M0)               r2.3<1>:d     r198.2<0;1,0>:d   -32:w              
        shr (8|M0)               acc0.0<1>:ud  r205.0<1;1,0>:ud  r2.3<0;1,0>:d    {A@1}
        shr (8|M0)               acc2.0<1>:ud  r206.0<1;1,0>:ud  r2.3<0;1,0>:d    {F@1}
        shr (8|M0)               acc4.0<1>:ud  r204.0<1;1,0>:ud  r2.3<0;1,0>:d   
        shr (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud  2:w              
        shr (8|M0)               r5.0<1>:ud    acc2.0<1;1,0>:ud  2:w              
        and (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     48:w               {Compacted,I@2}
        and (8|M0)               r5.0<1>:d     r5.0<1;1,0>:d     48:w               {Compacted,I@2}
        bfn.0xF8 (8|M0)          r208.0<1>:ud  acc4.0<1;0>:ud    r129.7<0;0>:ud    r4.0<1>:ud       {I@2} // s0&s1|s2
        shr (8|M0)               acc0.0<1>:ud  acc4.0<1;1,0>:ud  4:w              
        bfn.0xF8 (8|M0)          r209.0<1>:ud  acc0.0<1;0>:ud    r129.7<0;0>:ud    r5.0<1>:ud       {I@3} // s0&s1|s2
        goto (8|M0)                          L2872                  L2936                
L2872:
        join (8|M0)                          L2936                                
L2888:
        shr (8|M0)               r3.0<1>:ud    r205.0<1;1,0>:ud  r198.2<0;1,0>:d 
        shr (8|M0)               r4.0<1>:ud    r206.0<1;1,0>:ud  r198.2<0;1,0>:d 
        and (8|M0)               r208.0<1>:d   r3.0<1;1,0>:d     63:w               {Compacted,I@2}
        and (8|M0)               r209.0<1>:d   r4.0<1;1,0>:d     63:w               {Compacted,I@2}
L2936:
        join (8|M0)                          L9720                                
L2952:
(W)     shl (1|M0)               r2.3<1>:d     r198.1<0;1,0>:d   4:w              
        addc (8|M0)              r7.0<1>:ud    r199.0<1;1,0>:ud  0x30:ud              {AccWrEn,Compacted}
        mov (8|M0)               r3.0<1>:f     r208.0<1;1,0>:ud                 {Compacted,I@5}
        mov (8|M0)               acc2.0<1>:f   r207.0<1;1,0>:hf                
        mov (8|M0)               acc3.0<1>:f   r207.8<1;1,0>:hf                
(W)     and (1|M0)               r9.0<1>:d     r2.3<0;1,0>:d     96:w               {Compacted,I@2}
        add (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud  r200.0<1;1,0>:ud
        mov (8|M0)               r6.0<1>:f     r209.0<1;1,0>:ud                 {Compacted}
        mul (8|M0)               r4.0<1>:f     acc2.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,F@4}
(W)     mov (1|M0)               f1.1<1>:uw    r212.5<0;1,0>:uw                
        addc (8|M0)              r10.0<1>:ud   r7.0<1;1,0>:ud    r9.0<0;1,0>:ud   {AccWrEn,Compacted,I@3}
        mul (8|M0)               r6.0<1>:f     -acc3.0<1;1,0>:f  r6.0<1;1,0>:f    {Compacted,F@2}
        sync.nop                             null                             {Compacted,F@2}
        send.slm (8|M0)          null     r116    r4:1    0x0            0x02000504           {$3} // wr:1+1, rd:0; store.slm.d32.a32
(W)     shl (1|M0)               r5.0<1>:d     r198.0<0;1,0>:d   2:w               {Compacted}
        mov (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r3.0<1>:ud    r199.0<1;1,0>:ud  0x10:ud              {AccWrEn,Compacted}
        sync.nop                             null                             {Compacted,F@1}
        send.slm (8|M0)          null     r115    r6:1    0x0            0x02000504           {$4} // wr:1+1, rd:0; store.slm.d32.a32
(W)     and (1|M0)               r2.3<1>:d     r5.0<0;1,0>:d     4:w               {Compacted,I@3}
        add (8|M0)               r12.1<2>:ud   r11.0<1;1,0>:ud   r8.0<1;1,0>:ud   {Compacted,I@3}
        mov (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,$3.src}
        mov (8|M0)               r12.0<2>:d    r10.0<1;1,0>:d                  
        add (8|M0)               r22.1<2>:ud   r4.0<1;1,0>:ud    r200.0<1;1,0>:ud {Compacted,I@2}
        mov (8|M0)               r22.0<2>:d    r3.0<1;1,0>:d                   
        sync.nop                             null                             {Compacted,$1.src}
// Issue the fifth-bit load before the nibble load; operand waits remain explicit.
sync.nop null {A@1}
// Retain the exact fifth-bit plane for the same eight sub-blocks.
(W) mov (1|M0) r245.0<1>:uw f1.1<0;1,0>:uw
(W) cmp (8|M0) (eq)f1.1 null<1>:ud r198.1<0;1,0>:ud 0:ud
(f1.1) send.ugm (8|M0)          r237      r22     null:0  0x0            0x04804580           {A@1,$6} // wr:2+0, rd:8; load.ugm.d32x8.a64
sync.nop null {$6.dst}
(W) mov (8|M0) r24.0<1>:ud r237.0<1;1,0>:ud
(W) mov (8|M0) r25.0<1>:ud r238.0<1;1,0>:ud
(W) mov (8|M0) r26.0<1>:ud r239.0<1;1,0>:ud
(W) mov (8|M0) r27.0<1>:ud r240.0<1;1,0>:ud
(W) mov (8|M0) r28.0<1>:ud r241.0<1;1,0>:ud
(W) mov (8|M0) r29.0<1>:ud r242.0<1;1,0>:ud
(W) mov (8|M0) r30.0<1>:ud r243.0<1;1,0>:ud
(W) mov (8|M0) r31.0<1>:ud r244.0<1;1,0>:ud
sync.nop null {I@1}
(W) mov (1|M0) f1.1<1>:uw r245.0<0;1,0>:uw
        send.ugm (8|M0)          r14      r12     null:0  0x0            0x04804580           {A@3,$5} // wr:2+0, rd:8; load.ugm.d32x8.a64
        shr (8|M0)               acc0.0<1>:ud  r14.0<1;1,0>:ud   r2.3<0;1,0>:d    {$5.dst}
        shr (8|M0)               acc2.0<1>:ud  r15.0<1;1,0>:ud   r2.3<0;1,0>:d   
        shr (8|M0)               acc4.0<1>:ud  r16.0<1;1,0>:ud   r2.3<0;1,0>:d   
        shr (8|M0)               acc6.0<1>:ud  r17.0<1;1,0>:ud   r2.3<0;1,0>:d   
        shr (8|M0)               r4.0<1>:ud    r24.0<1;1,0>:ud   r198.1<0;1,0>:d  {$6.dst}
        shr (8|M0)               r3.0<1>:ud    r25.0<1;1,0>:ud   r198.1<0;1,0>:d 
        shr (8|M0)               r22.0<1>:ud   r26.0<1;1,0>:ud   r198.1<0;1,0>:d 
        shr (8|M0)               r5.0<1>:ud    r27.0<1;1,0>:ud   r198.1<0;1,0>:d 
        shr (8|M0)               r23.0<1>:ud   r28.0<1;1,0>:ud   r198.1<0;1,0>:d 
        shl (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     4:w               {Compacted,I@5}
        shl (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     4:w               {Compacted,I@5}
        shl (8|M0)               r22.0<1>:d    r22.0<1;1,0>:d    4:w               {Compacted,I@5}
        shl (8|M0)               r5.0<1>:d     r5.0<1;1,0>:d     4:w               {Compacted,I@5}
        shr (8|M0)               r32.0<1>:ud   r29.0<1;1,0>:ud   r198.1<0;1,0>:d 
        and (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     269488144:d               {I@5}
        and (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     269488144:d               {I@5}
        and (8|M0)               r22.0<1>:d    r22.0<1;1,0>:d    269488144:d               {I@5}
        shl (8|M0)               r23.0<1>:d    r23.0<1;1,0>:d    4:w               {Compacted}
        and (8|M0)               r5.0<1>:d     r5.0<1;1,0>:d     269488144:d               {I@6}
        bfn.0xF8 (8|M0)          r4.0<1>:ud    acc0.0<1;0>:ud    r129.6<0;0>:ud    r4.0<1>:ud       {I@5} // s0&s1|s2
        bfn.0xF8 (8|M0)          r14.0<1>:ud   acc2.0<1;0>:ud    r129.6<0;0>:ud    r3.0<1>:ud       {I@5} // s0&s1|s2
        bfn.0xF8 (8|M0)          r15.0<1>:ud   acc4.0<1;0>:ud    r129.6<0;0>:ud    r22.0<1>:ud      {I@5} // s0&s1|s2
        shl (8|M0)               r32.0<1>:d    r32.0<1;1,0>:d    4:w               {Compacted}
        shr (8|M0)               acc0.0<1>:ud  r18.0<1;1,0>:ud   r2.3<0;1,0>:d   
        mov (8|M0)               r3.0<4>:ub    r4.3<4;1,0>:ub                   {I@5}
        mov (8|M0)               r7.0<4>:ub    r14.1<4;1,0>:ub                  {I@5}
        shr (8|M0)               r33.0<1>:ud   r30.0<1;1,0>:ud   r198.1<0;1,0>:d 
        and (8|M0)               r23.0<1>:d    r23.0<1;1,0>:d    269488144:d              
        bfn.0xF8 (8|M0)          r16.0<1>:ud   acc6.0<1;0>:ud    r129.6<0;0>:ud    r5.0<1>:ud       // s0&s1|s2
        mov (8|M0)               r6.0<4>:ub    r4.2<4;1,0>:ub                   {$4.src}
        mov (8|M0)               r5.0<2>:hf    r3.0<4;1,0>:ub                   {A@2}
        mov (8|M0)               r8.0<2>:hf    r7.0<4;1,0>:ub                  
        mov (8|M0)               r3.0<4>:ub    r15.1<4;1,0>:ub                  {F@2}
        shr (8|M0)               acc2.0<1>:ud  r19.0<1;1,0>:ud   r2.3<0;1,0>:d   
        and (8|M0)               r32.0<1>:d    r32.0<1;1,0>:d    269488144:d              
        shr (8|M0)               acc4.0<1>:ud  r21.0<1;1,0>:ud   r2.3<0;1,0>:d   
        mov (8|M0)               r26.0<2>:hf   r14.0<4;1,0>:ub                 
        shl (8|M0)               r33.0<1>:d    r33.0<1;1,0>:d    4:w               {Compacted}
        bfn.0xF8 (8|M0)          r17.0<1>:ud   acc0.0<1;0>:ud    r129.6<0;0>:ud    r23.0<1>:ud      // s0&s1|s2
        mov (8|M0)               r25.0<2>:hf   r6.0<4;1,0>:ub                   {I@7}
        mov (8|M0)               r24.0<2>:hf   r4.0<4;1,0>:ub                  
        mov (8|M0)               r9.0<4>:ub    r14.2<4;1,0>:ub                 
        mov (8|M0)               r21.0<4>:ub   r4.1<4;1,0>:ub                  
        mov (8|M0)               r26.1<2>:uw   r8.0<2;1,0>:uw                   {A@3}
        mov (8|M0)               r10.0<4>:ub   r14.3<4;1,0>:ub                 
        mov (8|M0)               r6.0<4>:ub    r15.3<4;1,0>:ub                  {F@2}
        shr (8|M0)               r34.0<1>:ud   r31.0<1;1,0>:ud   r198.1<0;1,0>:d 
        mov (8|M0)               r4.0<2>:hf    r3.0<4;1,0>:ub                   {I@5}
        mov (8|M0)               r8.0<4>:ub    r16.1<4;1,0>:ub                 
        mov (8|M0)               r3.0<4>:ub    r16.3<4;1,0>:ub                  {F@1}
        bfn.0xF8 (8|M0)          r18.0<1>:ud   acc2.0<1;0>:ud    r129.6<0;0>:ud    r32.0<1>:ud      // s0&s1|s2
        mov (8|M0)               r25.1<2>:uw   r5.0<2;1,0>:uw                  
        shr (8|M0)               acc0.0<1>:ud  r20.0<1;1,0>:ud   r2.3<0;1,0>:d   
        and (8|M0)               r33.0<1>:d    r33.0<1;1,0>:d    269488144:d              
        mov (8|M0)               r5.0<4>:ub    r15.2<4;1,0>:ub                 
        mov (8|M0)               r28.0<2>:hf   r15.0<4;1,0>:ub                 
        mov (8|M0)               r27.0<2>:hf   r9.0<4;1,0>:ub                  
        mov (8|M0)               r7.0<2>:hf    r6.0<4;1,0>:ub                   {I@7}
        mov (8|M0)               r11.0<2>:hf   r10.0<4;1,0>:ub                 
        shl (8|M0)               r34.0<1>:d    r34.0<1;1,0>:d    4:w               {Compacted,I@7}
        mov (8|M0)               r28.1<2>:uw   r4.0<2;1,0>:uw                   {F@4}
        mov (8|M0)               r9.0<2>:hf    r8.0<4;1,0>:ub                   {I@7}
        mov (8|M0)               r10.0<4>:ub   r16.2<4;1,0>:ub                  {F@2}
        mov (8|M0)               r4.0<2>:hf    r3.0<4;1,0>:ub                   {A@2}
        mov (8|M0)               r8.0<4>:ub    r17.3<4;1,0>:ub                  {F@2}
        mov (8|M0)               r3.0<4>:ub    r18.1<4;1,0>:ub                  {F@1}
        bfn.0xF8 (8|M0)          r19.0<1>:ud   acc0.0<1;0>:ud    r129.6<0;0>:ud    r33.0<1>:ud      // s0&s1|s2
        mov (8|M0)               r29.0<2>:hf   r5.0<4;1,0>:ub                  
        mov (8|M0)               r30.0<2>:hf   r16.0<4;1,0>:ub                 
        mov (8|M0)               r29.1<2>:uw   r7.0<2;1,0>:uw                   {F@2}
        and (8|M0)               r34.0<1>:d    r34.0<1;1,0>:d    269488144:d              
        mov (8|M0)               r31.0<2>:hf   r10.0<4;1,0>:ub                  {I@6}
        mov (8|M0)               r30.1<2>:uw   r9.0<2;1,0>:uw                   {F@2}
        mov (8|M0)               r7.0<4>:ub    r17.2<4;1,0>:ub                 
        mov (8|M0)               r5.0<4>:ub    r17.1<4;1,0>:ub                 
        mov (8|M0)               r31.1<2>:uw   r4.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r9.0<2>:hf    r8.0<4;1,0>:ub                   {A@4}
        mov (8|M0)               r4.0<2>:hf    r3.0<4;1,0>:ub                   {I@1}
        mov (8|M0)               r3.0<4>:ub    r19.3<4;1,0>:ub                  {F@1}
        bfn.0xF8 (8|M0)          r20.0<1>:ud   acc4.0<1;0>:ud    r129.6<0;0>:ud    r34.0<1>:ud      // s0&s1|s2
        mov (8|M0)               r33.0<2>:hf   r7.0<4;1,0>:ub                  
        mov (8|M0)               r6.0<2>:hf    r5.0<4;1,0>:ub                  
        mov (8|M0)               r34.0<2>:hf   r18.0<4;1,0>:ub                  {I@1}
        mov (8|M0)               r33.1<2>:uw   r9.0<2;1,0>:uw                   {F@3}
        mov (8|M0)               r5.0<4>:ub    r18.3<4;1,0>:ub                  {F@2}
        mov (8|M0)               r34.1<2>:uw   r4.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r9.0<4>:ub    r19.2<4;1,0>:ub                 
        mov (8|M0)               r4.0<2>:hf    r3.0<4;1,0>:ub                   {I@2}
(W)     shl (1|M0)               r2.3<1>:d     r198.0<0;1,0>:d   7:w               {Compacted}
        mov (8|M0)               r35.0<2>:hf   r21.0<4;1,0>:ub                 
        mov (8|M0)               r32.0<2>:hf   r17.0<4;1,0>:ub                 
        mov (8|M0)               r10.0<4>:ub   r18.2<4;1,0>:ub                 
        mov (8|M0)               r32.1<2>:uw   r6.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r7.0<4>:ub    r19.1<4;1,0>:ub                 
        mov (8|M0)               r37.0<2>:hf   r9.0<4;1,0>:ub                   {I@5}
        mov (8|M0)               r6.0<2>:hf    r5.0<4;1,0>:ub                   {I@2}
        mov (8|M0)               r37.1<2>:uw   r4.0<2;1,0>:uw                   {F@2}
        mov (8|M0)               r5.0<4>:ub    r20.1<4;1,0>:ub                  {F@1}
(W)     addc (1|M0)              r4.0<1>:ud    r112.5<0;1,0>:ud  r2.3<0;1,0>:ud   {AccWrEn}
        mov (8|M0)               r24.1<2>:uw   r35.0<2;1,0>:uw                 
        mov (8|M0)               r35.0<2>:hf   r10.0<4;1,0>:ub                  {I@1}
        mov (8|M0)               r8.0<2>:hf    r7.0<4;1,0>:ub                  
        mov (8|M0)               r35.1<2>:uw   r6.0<2;1,0>:uw                   {F@2}
        mov (8|M0)               r7.0<4>:ub    r20.3<4;1,0>:ub                  {F@1}
        mov (8|M0)               r6.0<2>:hf    r5.0<4;1,0>:ub                   {I@2}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,F@1}
        mov (8|M0)               r36.0<2>:hf   r19.0<4;1,0>:ub                 
        mov (8|M0)               r10.0<4>:ub   r20.2<4;1,0>:ub                 
        mov (8|M0)               r36.1<2>:uw   r8.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r8.0<2>:hf    r7.0<4;1,0>:ub                   {A@1}
(W)     shl (1|M0)               r4.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted}
(W)     add (1|M0)               r4.1<1>:ud    r5.0<0;1,0>:ud    r112.6<0;1,0>:ud
        mov (8|M0)               r38.0<2>:hf   r20.0<4;1,0>:ub                 
        mov (8|M0)               r39.0<2>:hf   r10.0<4;1,0>:ub                 
        mov (8|M0)               r38.1<2>:uw   r6.0<2;1,0>:uw                   {F@2}
        mov (8|M0)               r39.1<2>:uw   r8.0<2;1,0>:uw                   {F@1}
(W)     shr (1|M0)               r6.0<1>:ud    r4.0<0;1,0>:ud    30:w              
(W)     shl (1|M0)               r6.1<1>:d     r4.1<0;1,0>:d     2:w               {Compacted,I@4}
(W)     addc (1|M0)              r8.0<1>:ud    r4.2<0;1,0>:ud    r112.3<0;1,0>:ud {AccWrEn}
        mov (8|M0)               r27.1<2>:uw   r11.0<2;1,0>:uw                 
(W)     mov (1|M0)               r9.0<1>:f     r117.0<0;1,0>:f                  {Compacted}
(W)     mov (1|M0)               r3.0<1>:ud    r117.1<0;1,0>:ud                
(W)     or (1|M0)                r7.0<1>:d     r6.1<0;1,0>:d     r6.0<0;1,0>:d    {Compacted,I@4}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r8.2<2>:d     r8.0<0;1,0>:d                    {I@5}
(W)     send.slm (1|M0)          null     r9      r24:8   0x0            0x0200E704           {A@1,$7} // wr:1+8, rd:0; store.slm.d64x32t.a32
(W)     send.slm (1|M0)          null     r3      r32:8   0x0            0x0200E704           {A@4,$8} // wr:1+8, rd:0; store.slm.d64x32t.a32
(W)     add3 (1|M0)              r8.1<1>:ud    r10.0<0;0>:ud     r7.0<0;0>:ud      r112.4<0>:ud     {I@2}
(W)     mov (1|M0)               r8.3<2>:d     r8.1<0;1,0>:d                    {I@1}
        sync.nop                             null                             {Compacted,$8.src}
(W)     mov (2|M0)               r3.0<1>:ud    r8.2<1;1,0>:ud                   {I@1}
(W)     addc (1|M0)              r5.0<1>:ud    r3.0<0;1,0>:ud    0x80:ud              {AccWrEn,I@1}
// Each tiled half is 256 contiguous bytes; keep one SBID for all eight GRFs.
(W)     send.ugm (1|M0)          r11      r3      null:0  0x0            0x0280F580           {$9} // wr:1+0, rd:8; load.ugm.d32x64t.a64
(W)     add (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud  r3.1<0;1,0>:ud   {$7.src}
(W)     addc (1|M0)              r4.0<1>:ud    r8.0<0;1,0>:ud    0x100:ud              {AccWrEn}
(W)     mov (1|M0)               r19.0<1>:f    r5.0<0;1,0>:f                    {Compacted,I@3}
(W)     mov (1|M0)               r5.0<1>:ud    r117.2<0;1,0>:ud                 {F@1}
(W)     mov (1|M0)               r19.1<1>:ud   r9.0<0;1,0>:ud                   {I@3}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r2.4<2>:d     r4.0<0;1,0>:d                    {I@4}
(W)     mov (8|M0)               r4.0<1>:f     7.826805e-03:f                               {I@1}
(W)     mov (1|M0)               r9.0<1>:ud    r117.3<0;1,0>:ud                
(W)     add (1|M0)               r2.5<2>:ud    r6.0<0;1,0>:ud    r8.1<0;1,0>:ud  
        mov (8|M0)               r29.0<1>:f    r4.0<0;1,0>:f                    {Compacted,F@1}
        mov (8|M0)               r30.0<1>:d    r4.1<0;1,0>:d                   
        mov (8|M0)               r31.0<1>:d    r4.2<0;1,0>:d                   
(W)     mov (2|M0)               r7.0<1>:ud    r2.4<1;1,0>:ud                   {I@3}
        mov (8|M0)               r32.0<1>:d    r4.3<0;1,0>:d                   
        mov (8|M0)               r33.0<1>:d    r4.4<0;1,0>:d                   
        mov (8|M0)               r34.0<1>:d    r4.5<0;1,0>:d                   
        mov (8|M0)               r35.0<1>:d    r4.6<0;1,0>:d                   
(W)     addc (1|M0)              r10.0<1>:ud   r7.0<0;1,0>:ud    0x80:ud              {AccWrEn,I@5}
(W)     send.ugm (1|M0)          r20      r7      null:0  0x0            0x0280F580           {$11} // wr:1+0, rd:8; load.ugm.d32x64t.a64
        mov (8|M0)               r36.0<1>:d    r4.7<0;1,0>:d                   
        mov (8|M0)               r45.0<1>:f    r4.0<0;1,0>:f                    {Compacted}
        mov (8|M0)               r46.0<1>:d    r4.1<0;1,0>:d                   
(W)     add (1|M0)               r28.0<1>:ud   acc0.0<0;1,0>:ud  r7.1<0;1,0>:ud  
        sync.nop                             null                             {Compacted,$9.src}
(W)     mov (1|M0)               r3.0<1>:f     r10.0<0;1,0>:f                   {Compacted,I@4}
        mov (8|M0)               r47.0<1>:d    r4.2<0;1,0>:d                   
        mov (8|M0)               r48.0<1>:d    r4.3<0;1,0>:d                   
        mov (8|M0)               r49.0<1>:d    r4.4<0;1,0>:d                   
(W)     mov (1|M0)               r3.1<1>:ud    r28.0<0;1,0>:ud                  {I@4}
        mov (8|M0)               r50.0<1>:d    r4.5<0;1,0>:d                   
        mov (8|M0)               r51.0<1>:d    r4.6<0;1,0>:d                   
        mov (8|M0)               r52.0<1>:d    r4.7<0;1,0>:d                   
        sync.nop                             null                             {A@1}
        sync.nop                             null                             {Compacted,$9.dst}
        dpas.8x8 (8|M0)          r37:f         null:f            r29:hf            r11.0:hf         {$9}
(W)     send.slm (1|M0)          null     r5      r11:8   0x0            0x0200E704           {$13} // wr:1+8, rd:0; store.slm.d64x32t.a32
        sync.nop                             null                             {Compacted,A@1}
        sync.allwr                           ($9,$11)
        dpas.8x8 (8|M0)          r37:f         r37:f             r45:hf            r20.0:hf         {$11}
(W)     send.slm (1|M0)          null     r9      r20:8   0x0            0x0200E704           {$14} // wr:1+8, rd:0; store.slm.d64x32t.a32
(f1.1)  sel (8|M0)               acc0.0<1>:f   r38.0<1;1,0>:f    r37.0<1;1,0>:f   {$11.dst}
(W)     mov (1|M0)               f1.1<1>:uw    r212.4<0;1,0>:uw                 {F@1}
(f1.1)  sel (8|M0)               acc0.0<1>:f   r39.0<1;1,0>:f    acc0.0<1;1,0>:f 
(W)     mov (1|M0)               f1.1<1>:uw    r212.3<0;1,0>:uw                 {F@1}
(f1.1)  sel (8|M0)               acc0.0<1>:f   r40.0<1;1,0>:f    acc0.0<1;1,0>:f 
(W)     mov (1|M0)               f1.1<1>:uw    r212.2<0;1,0>:uw                 {F@1}
(f1.1)  sel (8|M0)               acc0.0<1>:f   r41.0<1;1,0>:f    acc0.0<1;1,0>:f 
(f1.0)  sel (8|M0)               acc0.0<1>:f   r42.0<1;1,0>:f    acc0.0<1;1,0>:f 
(f0.1)  sel (8|M0)               acc0.0<1>:f   r43.0<1;1,0>:f    acc0.0<1;1,0>:f 
(f0.0)  sel (8|M0)               r4.0<1>:f     r44.0<1;1,0>:f    acc0.0<1;1,0>:f 
        send.slm (8|M0)          null     r118    r4:1    0x0            0x02000504           {A@1,$15} // wr:1+1, rd:0; store.slm.d32.a32
(W)     send.slm (1|M0)          r10      r111    null:0  0x0            0x0210001F           {$0} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r11.2<1>:f    0.0:f                               {Compacted,$13.src}
(W)     mov (2|M0)               r11.10<1>:ub  r111.11<0;1,0>:ub                {F@1}
(W)     mov (8|M0)               null<1>:ud    r10.0<1;1,0>:ud                  {$0.dst}
(W)     send.gtwy (1|M0)         null     r11     null:0  0x0            0x02000004           {A@2,$2} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     mov (1|M0)               r6.0<1>:ud    r117.7<0;1,0>:ud                
(W)     mov (1|M0)               r4.0<1>:f     r119.0<0;1,0>:f                  {Compacted,$15.src}
(W)     mov (1|M0)               r3.0<1>:ud    r117.6<0;1,0>:ud                
(W)     mov (1|M0)               r9.0<1>:ud    r119.1<0;1,0>:ud                 {$14.src}
// The SIMD1 block message returns eight consecutive words in one GRF.
// Logical/native SIMD8 lane l consumes word l: unit word stride across SLM banks.
(W) send.slm (1|M0)          r10      r120    null:0  0x0            0x0210C500           {A@4,$3} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     add (1|M0)               r7.0<1>:ud    r6.0<0;1,0>:ud    0x80:uw              {I@3}
        sync.nop                             null                             {Compacted,F@1}
(W)     add (1|M0)               r8.0<1>:ud    r4.0<0;1,0>:ud    0x80:uw             
(W)     add (1|M0)               r5.0<1>:ud    r3.0<0;1,0>:ud    0x80:uw              {I@4}
        sync.nop                             null                             {A@3}
(W)     mov (1|M0)               r7.0<1>:ud    r117.5<0;1,0>:ud                 {$6.src}
(W)     send.slm (1|M0)          r28      r213    null:0  0x0            0x0280F500           {A@3,$7} // wr:1+0, rd:8; load.slm.d32x64t.a32
(W)     send.slm (1|M0)          r12      r214    null:0  0x0            0x0280F500           {A@2,$8} // wr:1+0, rd:8; load.slm.d32x64t.a32
(W)     mov (1|M0)               r8.0<1>:ud    r119.3<0;1,0>:ud                 {$7.src}
        sync.nop                             null                             {Compacted,$4.src}
(W)     add (1|M0)               r4.0<1>:ud    r7.0<0;1,0>:ud    0x80:uw              {I@2}
(W)     add (1|M0)               r3.0<1>:ud    r9.0<0;1,0>:ud    0x80:uw              {$5.src}
        sync.nop                             null                             {Compacted,$9.src}
(W)     add (1|M0)               r9.0<1>:ud    r8.0<0;1,0>:ud    0x80:uw              {I@3}
(W)     send.slm (1|M0)          r20      r217    null:0  0x0            0x0280F500           {$11} // wr:1+0, rd:8; load.slm.d32x64t.a32
(W)     send.slm (1|M0)          r44      r216    null:0  0x0            0x0280F500           {A@3,$12} // wr:1+0, rd:8; load.slm.d32x64t.a32
(W)     send.slm (1|M0)          r36      r215    null:0  0x0            0x0280F500           {A@2,$14} // wr:1+0, rd:8; load.slm.d32x64t.a32
(W)     send.slm (1|M0)          r52      r218    null:0  0x0            0x0280F500           {A@1,$15} // wr:1+0, rd:8; load.slm.d32x64t.a32
(W)     mov (1|M0)               r9.0<1>:ud    r119.5<0;1,0>:ud                 {$15.src}
        sync.nop                             null                             {Compacted,$8.src}
(W) send.slm (1|M0)          r5       r121    null:0  0x0            0x0210C500           {$0} // wr:1+0, rd:1; load.slm.d32x8t.a32
        sync.nop                             null                             {Compacted,$11.src}
(W) send.slm (1|M0)          r6       r123    null:0  0x0            0x0210C500           {$1} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W) send.slm (1|M0)          r11      r122    null:0  0x0            0x0210C500           {$2} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     add (1|M0)               r79.0<1>:ud   r9.0<0;1,0>:ud    0x80:uw              {I@1}
        sync.allwr                           ($8,$10,$12)
        dpas.8x8 (8|M0)          r60:f         null:f            r44:hf            r12.0:hf         {$5}
(W)     send.slm (1|M0)          r71      r219    null:0  0x0            0x0280F500           {A@1,$8} // wr:1+0, rd:8; load.slm.d32x64t.a32
        sync.nop                             null                             {Compacted,$0.dst}
        add (8|M0)               r5.0<1>:f     r5.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,$3.dst}
        sync.nop                             null                             {Compacted,$8.dst}
        dpas.8x8 (8|M0)          r80:f         null:f            r71:hf            r12.0:hf         {$3}
(W)     mov (1|M0)               r12.0<1>:ud   r119.7<0;1,0>:ud                 {$3.src}
        sync.nop                             null                             {A@1}
        sync.allwr                           ($5,$6,$13,$15)                
        sync.nop                             null                             {$11.dst}
        dpas.8x8 (8|M0)          r60:f         r60:f             r52:hf            r20.0:hf         {$11}
        sync.allwr                           ($4,$7)                
        dpas.8x8 (8|M0)          r60:f         r60:f             r44:hf            r28.0:hf         {$11}
        sync.allwr                           ($9,$11)                
        sync.nop                             null                             {$14.dst}
        dpas.8x8 (8|M0)          r60:f         r60:f             r52:hf            r36.0:hf         {$14}
        sync.nop                             null                             {Compacted,$14.dst}
        mad (8|M0)               acc0.0<1>:f   r190.0<1;0>:f     r6.0<1;0>:f       r60.0<1>:f       {Compacted,$1.dst}
        mad (8|M0)               acc1.0<1>:f   r191.0<1;0>:f     r6.0<1;0>:f       r61.0<1>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   r192.0<1;0>:f     r6.0<1;0>:f       r62.0<1>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r193.0<1;0>:f     r6.0<1;0>:f       r63.0<1>:f       {Compacted}
        mad (8|M0)               acc4.0<1>:f   r194.0<1;0>:f     r6.0<1;0>:f       r64.0<1>:f       {Compacted}
        mad (8|M0)               acc5.0<1>:f   r195.0<1;0>:f     r6.0<1;0>:f       r65.0<1>:f       {Compacted}
        mad (8|M0)               acc6.0<1>:f   r196.0<1;0>:f     r6.0<1;0>:f       r66.0<1>:f       {Compacted}
        mad (8|M0)               acc7.0<1>:f   r197.0<1;0>:f     r6.0<1;0>:f       r67.0<1>:f       {Compacted}
        sync.nop                             null                             {Compacted,$2.dst}
        mad (8|M0)               r190.0<1>:f   acc0.0<1;0>:f     r11.0<1;0>:f      r5.0<0>:f        {Compacted,F@7}
        mad (8|M0)               r191.0<1>:f   acc1.0<1;0>:f     r11.0<1;0>:f      r5.1<0>:f        {Compacted}
        mad (8|M0)               r192.0<1>:f   acc2.0<1;0>:f     r11.0<1;0>:f      r5.2<0>:f        {Compacted}
        mad (8|M0)               r193.0<1>:f   acc3.0<1;0>:f     r11.0<1;0>:f      r5.3<0>:f        {Compacted}
        mad (8|M0)               r194.0<1>:f   acc4.0<1;0>:f     r11.0<1;0>:f      r5.4<0>:f        {Compacted}
        mad (8|M0)               r195.0<1>:f   acc5.0<1;0>:f     r11.0<1;0>:f      r5.5<0>:f        {Compacted}
        mad (8|M0)               r196.0<1>:f   acc6.0<1;0>:f     r11.0<1;0>:f      r5.6<0>:f        {Compacted}
        mad (8|M0)               r197.0<1>:f   acc7.0<1;0>:f     r11.0<1;0>:f      r5.7<0>:f        {Compacted}
(W)     mov (1|M0)               r3.0<1>:ud    r119.6<0;1,0>:ud                
(W) send.slm (1|M0)          r4       r125    null:0  0x0            0x0210C500           {$12} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W) send.slm (1|M0)          r10      r124    null:0  0x0            0x0210C500           {$13} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W) send.slm (1|M0)          r8       r128    null:0  0x0            0x0210C500           {$14} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W) send.slm (1|M0)          r68      r127    null:0  0x0            0x0210C500           {$15} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     add (1|M0)               r7.0<1>:ud    r3.0<0;1,0>:ud    0x80:uw              {I@1}
(W)     send.slm (1|M0)          r60      r221    null:0  0x0            0x0280F500           {A@1,$2} // wr:1+0, rd:8; load.slm.d32x64t.a32
        sync.allwr                           ($0,$2)                
        dpas.8x8 (8|M0)          r80:f         r80:f             r60:hf            r20.0:hf         {$3}
(W)     add (1|M0)               r21.0<1>:ud   r12.0<0;1,0>:ud   0x80:uw              {$3.src}
(W)     send.slm (1|M0)          r13      r220    null:0  0x0            0x0280F500           {A@1,$4} // wr:1+0, rd:8; load.slm.d32x64t.a32
        sync.nop                             null                             {Compacted,$15.dst}
        sync.nop                             null                             {Compacted,$4.src}
        add (8|M0)               r21.0<1>:f    r8.0<1;1,0>:f     r68.0<1;1,0>:f   {Compacted,$14.dst}
        sync.allwr                           ($3,$4,$10)                
        dpas.8x8 (8|M0)          r95:f         null:f            r71:hf            r13.0:hf         {Atomic}
        dpas.8x8 (8|M0)          r80:f         r80:f             r71:hf            r28.0:hf         {$10}
        dpas.8x8 (8|M0)          r80:f         r80:f             r60:hf            r36.0:hf         {$10}
        sync.nop                             null                             {Compacted,$10.dst}
        mad (8|M0)               acc0.0<1>:f   r182.0<1;0>:f     r4.0<1;0>:f       r80.0<1>:f       {Compacted,$12.dst}
        mad (8|M0)               acc1.0<1>:f   r183.0<1;0>:f     r4.0<1;0>:f       r81.0<1>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   r184.0<1;0>:f     r4.0<1;0>:f       r82.0<1>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r185.0<1;0>:f     r4.0<1;0>:f       r83.0<1>:f       {Compacted}
        mad (8|M0)               acc4.0<1>:f   r186.0<1;0>:f     r4.0<1;0>:f       r84.0<1>:f       {Compacted}
        mad (8|M0)               acc5.0<1>:f   r187.0<1;0>:f     r4.0<1;0>:f       r85.0<1>:f       {Compacted}
        mad (8|M0)               acc6.0<1>:f   r188.0<1;0>:f     r4.0<1;0>:f       r86.0<1>:f       {Compacted}
        mad (8|M0)               acc7.0<1>:f   r189.0<1;0>:f     r4.0<1;0>:f       r87.0<1>:f       {Compacted}
        mad (8|M0)               r182.0<1>:f   acc0.0<1;0>:f     r10.0<1;0>:f      r5.0<0>:f        {Compacted,$13.dst}
        mad (8|M0)               r183.0<1>:f   acc1.0<1;0>:f     r10.0<1;0>:f      r5.1<0>:f        {Compacted}
        mad (8|M0)               r184.0<1>:f   acc2.0<1;0>:f     r10.0<1;0>:f      r5.2<0>:f        {Compacted}
        mad (8|M0)               r185.0<1>:f   acc3.0<1;0>:f     r10.0<1;0>:f      r5.3<0>:f        {Compacted}
        mad (8|M0)               r186.0<1>:f   acc4.0<1;0>:f     r10.0<1;0>:f      r5.4<0>:f        {Compacted}
        mad (8|M0)               r187.0<1>:f   acc5.0<1;0>:f     r10.0<1;0>:f      r5.5<0>:f        {Compacted}
        mad (8|M0)               r188.0<1>:f   acc6.0<1;0>:f     r10.0<1;0>:f      r5.6<0>:f        {Compacted}
        mad (8|M0)               r189.0<1>:f   acc7.0<1;0>:f     r10.0<1;0>:f      r5.7<0>:f        {Compacted}
(W)     mov (1|M0)               r9.0<1>:f     r126.0<0;1,0>:f                  {Compacted}
        sync.nop                             null                             {Compacted,F@7}
        dpas.8x8 (8|M0)          r87:f         null:f            r44:hf            r13.0:hf         {$5}
(W)     mov (1|M0)               r7.0<1>:ud    r126.1<0;1,0>:ud                
(W)     mov (1|M0)               r5.0<1>:ud    r126.2<0;1,0>:ud                 {F@7}
(W)     mov (1|M0)               r13.0<1>:ud   r126.4<0;1,0>:ud                 {$5.src}
(W)     add (1|M0)               r3.0<1>:ud    r9.0<0;1,0>:ud    0x80:uw              {F@1}
(W)     add (1|M0)               r38.0<1>:ud   r7.0<0;1,0>:ud    0x80:uw              {I@4}
(W)     add (1|M0)               r12.0<1>:ud   r5.0<0;1,0>:ud    0x80:uw              {I@4}
(W)     send.slm (1|M0)          r22      r222    null:0  0x0            0x0280F500           {A@3,$8} // wr:1+0, rd:8; load.slm.d32x64t.a32
(W)     send.slm (1|M0)          r30      r223    null:0  0x0            0x0280F500           {A@2,$10} // wr:1+0, rd:8; load.slm.d32x64t.a32
(W)     add (1|M0)               r14.0<1>:ud   r13.0<0;1,0>:ud   0x80:uw             
(W)     send.slm (1|M0)          r79      r224    null:0  0x0            0x0280F500           {A@2,$11} // wr:1+0, rd:8; load.slm.d32x64t.a32
(W)     mov (1|M0)               r18.0<1>:ud   r129.1<0;1,0>:ud                
(W) send.slm (1|M0)          r15      r132    null:0  0x0            0x0210C500           {$12} // wr:1+0, rd:1; load.slm.d32x8t.a32
        sync.allwr                           ($5,$6,$8)                
        dpas.8x8 (8|M0)          r87:f         r87:f             r52:hf            r22.0:hf         {Atomic}
        dpas.8x8 (8|M0)          r95:f         r95:f             r60:hf            r22.0:hf         {$5}
        sync.nop                             null                             {Compacted,$5.src}
(W)     send.slm (1|M0)          r22      r225    null:0  0x0            0x0280F500           {A@2,$14} // wr:1+0, rd:8; load.slm.d32x64t.a32
        sync.nop                             null                             {Compacted,$13.src}
(W) send.slm (1|M0)          r13      r131    null:0  0x0            0x0210C500           {$15} // wr:1+0, rd:1; load.slm.d32x8t.a32
        sync.nop                             null                             {Compacted,$14.src}
(W) send.slm (1|M0)          r14      r130    null:0  0x0            0x0210C500           {$0} // wr:1+0, rd:1; load.slm.d32x8t.a32
        sync.nop                             null                             {Compacted,$14.dst}
        dpas.8x8 (8|M0)          r103:f        null:f            r71:hf            r22.0:hf         {$13}
        sync.nop                             null                             {Compacted,$0.dst}
        add (8|M0)               r13.0<1>:f    r13.0<1;1,0>:f    r14.0<1;1,0>:f   {Compacted,$15.dst}
        sync.allwr                           ($5,$7,$10)                
        dpas.8x8 (8|M0)          r87:f         r87:f             r44:hf            r30.0:hf         {Atomic}
        dpas.8x8 (8|M0)          r95:f         r95:f             r71:hf            r30.0:hf         {$7}
        sync.allwr                           ($7,$9,$11)                
        dpas.8x8 (8|M0)          r87:f         r87:f             r52:hf            r79.0:hf         {Atomic}
        dpas.8x8 (8|M0)          r95:f         r95:f             r60:hf            r79.0:hf         {$9}
        mad (8|M0)               acc0.0<1>:f   r174.0<1;0>:f     r6.0<1;0>:f       r87.0<1>:f       {Compacted,$9.dst}
        mad (8|M0)               acc1.0<1>:f   r175.0<1;0>:f     r6.0<1;0>:f       r88.0<1>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   r176.0<1;0>:f     r6.0<1;0>:f       r89.0<1>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r177.0<1;0>:f     r6.0<1;0>:f       r90.0<1>:f       {Compacted}
        mad (8|M0)               acc4.0<1>:f   r178.0<1;0>:f     r6.0<1;0>:f       r91.0<1>:f       {Compacted}
        mad (8|M0)               acc5.0<1>:f   r179.0<1;0>:f     r6.0<1;0>:f       r92.0<1>:f       {Compacted}
        mad (8|M0)               acc6.0<1>:f   r180.0<1;0>:f     r6.0<1;0>:f       r93.0<1>:f       {Compacted}
        mad (8|M0)               acc7.0<1>:f   r181.0<1;0>:f     r6.0<1;0>:f       r94.0<1>:f       {Compacted}
        mad (8|M0)               r174.0<1>:f   acc0.0<1;0>:f     r11.0<1;0>:f      r21.0<0>:f       {Compacted}
        mad (8|M0)               r175.0<1>:f   acc1.0<1;0>:f     r11.0<1;0>:f      r21.1<0>:f       {Compacted}
        mad (8|M0)               r176.0<1>:f   acc2.0<1;0>:f     r11.0<1;0>:f      r21.2<0>:f       {Compacted}
        mad (8|M0)               r177.0<1>:f   acc3.0<1;0>:f     r11.0<1;0>:f      r21.3<0>:f       {Compacted}
        mad (8|M0)               r178.0<1>:f   acc4.0<1;0>:f     r11.0<1;0>:f      r21.4<0>:f       {Compacted}
        mad (8|M0)               r179.0<1>:f   acc5.0<1;0>:f     r11.0<1;0>:f      r21.5<0>:f       {Compacted}
        mad (8|M0)               r180.0<1>:f   acc6.0<1;0>:f     r11.0<1;0>:f      r21.6<0>:f       {Compacted}
        mad (8|M0)               r181.0<1>:f   acc7.0<1;0>:f     r11.0<1;0>:f      r21.7<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r166.0<1;0>:f     r4.0<1;0>:f       r95.0<1>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   r167.0<1;0>:f     r4.0<1;0>:f       r96.0<1>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   r168.0<1;0>:f     r4.0<1;0>:f       r97.0<1>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r169.0<1;0>:f     r4.0<1;0>:f       r98.0<1>:f       {Compacted}
        mad (8|M0)               acc4.0<1>:f   r170.0<1;0>:f     r4.0<1;0>:f       r99.0<1>:f       {Compacted}
        mad (8|M0)               acc5.0<1>:f   r171.0<1;0>:f     r4.0<1;0>:f       r100.0<1>:f      {Compacted}
        mad (8|M0)               acc6.0<1>:f   r172.0<1;0>:f     r4.0<1;0>:f       r101.0<1>:f      {Compacted}
        mad (8|M0)               acc7.0<1>:f   r173.0<1;0>:f     r4.0<1;0>:f       r102.0<1>:f      {Compacted}
        sync.nop                             null                             {Compacted,A@1}
        dpas.8x8 (8|M0)          r95:f         null:f            r44:hf            r22.0:hf         {$2}
        sync.nop                             null                             {Compacted,$2.src}
(W)     add (1|M0)               r27.0<1>:ud   r18.0<0;1,0>:ud   0x80:uw              {I@1}
        mad (8|M0)               r166.0<1>:f   acc0.0<1;0>:f     r10.0<1;0>:f      r21.0<0>:f       {Compacted}
        mad (8|M0)               r167.0<1>:f   acc1.0<1;0>:f     r10.0<1;0>:f      r21.1<0>:f       {Compacted}
        mad (8|M0)               r168.0<1>:f   acc2.0<1;0>:f     r10.0<1;0>:f      r21.2<0>:f       {Compacted}
        mad (8|M0)               r169.0<1>:f   acc3.0<1;0>:f     r10.0<1;0>:f      r21.3<0>:f       {Compacted}
        mad (8|M0)               r170.0<1>:f   acc4.0<1;0>:f     r10.0<1;0>:f      r21.4<0>:f       {Compacted}
        mad (8|M0)               r171.0<1>:f   acc5.0<1;0>:f     r10.0<1;0>:f      r21.5<0>:f       {Compacted}
        mad (8|M0)               r172.0<1>:f   acc6.0<1;0>:f     r10.0<1;0>:f      r21.6<0>:f       {Compacted}
        mad (8|M0)               r173.0<1>:f   acc7.0<1;0>:f     r10.0<1;0>:f      r21.7<0>:f       {Compacted}
(W)     mov (1|M0)               r3.0<1>:ud    r126.5<0;1,0>:ud                
(W)     mov (1|M0)               r9.0<1>:ud    r126.6<0;1,0>:ud                
(W)     mov (1|M0)               r8.0<1>:ud    r126.7<0;1,0>:ud                
        sync.nop                             null                             {A@1}
        sync.nop                             null                             {Compacted,I@4}
(W)     send.slm (1|M0)          r19      r226    null:0  0x0            0x0280F500           {$4} // wr:1+0, rd:8; load.slm.d32x64t.a32
(W)     add (1|M0)               r7.0<1>:ud    r3.0<0;1,0>:ud    0x80:uw              {I@3}
(W)     add (1|M0)               r5.0<1>:ud    r9.0<0;1,0>:ud    0x80:uw              {I@3}
(W)     add (1|M0)               r12.0<1>:ud   r8.0<0;1,0>:ud    0x80:uw              {I@3}
(W)     send.slm (1|M0)          r30      r227    null:0  0x0            0x0280F500           {A@3,$7} // wr:1+0, rd:8; load.slm.d32x64t.a32
(W)     send.slm (1|M0)          r79      r228    null:0  0x0            0x0280F500           {A@2,$9} // wr:1+0, rd:8; load.slm.d32x64t.a32
        sync.nop                             null                             {Compacted,$5.src}
(W) send.slm (1|M0)          r3       r133    null:0  0x0            0x0210C500           {$10} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     send.slm (1|M0)          r87      r229    null:0  0x0            0x0280F500           {A@1,$11} // wr:1+0, rd:8; load.slm.d32x64t.a32
        sync.allwr                           ($2,$5,$7,$13)                
        dpas.8x8 (8|M0)          r95:f         r95:f             r52:hf            r30.0:hf         {Atomic}
        dpas.8x8 (8|M0)          r103:f        r103:f            r60:hf            r30.0:hf         {$13}
        sync.allwr                           ($6,$9,$13)                
        dpas.8x8 (8|M0)          r95:f         r95:f             r44:hf            r79.0:hf         {Atomic}
        dpas.8x8 (8|M0)          r103:f        r103:f            r71:hf            r79.0:hf         {$6}
        sync.allwr                           ($6,$8,$11)                
        dpas.8x8 (8|M0)          r95:f         r95:f             r52:hf            r87.0:hf         {Atomic}
        dpas.8x8 (8|M0)          r103:f        r103:f            r60:hf            r87.0:hf         {$8}
        sync.nop                             null                             {Compacted,$4.dst}
        dpas.8x8 (8|M0)          r87:f         null:f            r44:hf            r19.0:hf         {$3}
        mad (8|M0)               acc0.0<1>:f   r158.0<1;0>:f     r6.0<1;0>:f       r95.0<1>:f       {Compacted,$8.dst}
        mad (8|M0)               acc1.0<1>:f   r159.0<1;0>:f     r6.0<1;0>:f       r96.0<1>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   r160.0<1;0>:f     r6.0<1;0>:f       r97.0<1>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r161.0<1;0>:f     r6.0<1;0>:f       r98.0<1>:f       {Compacted}
        mad (8|M0)               acc4.0<1>:f   r162.0<1;0>:f     r6.0<1;0>:f       r99.0<1>:f       {Compacted}
        mad (8|M0)               acc5.0<1>:f   r163.0<1;0>:f     r6.0<1;0>:f       r100.0<1>:f      {Compacted}
        mad (8|M0)               acc6.0<1>:f   r164.0<1;0>:f     r6.0<1;0>:f       r101.0<1>:f      {Compacted}
        mad (8|M0)               acc7.0<1>:f   r165.0<1;0>:f     r6.0<1;0>:f       r102.0<1>:f      {Compacted}
        mad (8|M0)               r158.0<1>:f   acc0.0<1;0>:f     r11.0<1;0>:f      r13.0<0>:f       {Compacted}
        mad (8|M0)               r159.0<1>:f   acc1.0<1;0>:f     r11.0<1;0>:f      r13.1<0>:f       {Compacted}
        mad (8|M0)               r160.0<1>:f   acc2.0<1;0>:f     r11.0<1;0>:f      r13.2<0>:f       {Compacted}
        mad (8|M0)               r161.0<1>:f   acc3.0<1;0>:f     r11.0<1;0>:f      r13.3<0>:f       {Compacted}
        mad (8|M0)               r162.0<1>:f   acc4.0<1;0>:f     r11.0<1;0>:f      r13.4<0>:f       {Compacted}
        mad (8|M0)               r163.0<1>:f   acc5.0<1;0>:f     r11.0<1;0>:f      r13.5<0>:f       {Compacted}
        mad (8|M0)               r164.0<1>:f   acc6.0<1;0>:f     r11.0<1;0>:f      r13.6<0>:f       {Compacted}
        mad (8|M0)               r165.0<1>:f   acc7.0<1;0>:f     r11.0<1;0>:f      r13.7<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r150.0<1;0>:f     r4.0<1;0>:f       r103.0<1>:f      {Compacted}
        mad (8|M0)               acc1.0<1>:f   r151.0<1;0>:f     r4.0<1;0>:f       r104.0<1>:f      {Compacted}
        mad (8|M0)               acc2.0<1>:f   r152.0<1;0>:f     r4.0<1;0>:f       r105.0<1>:f      {Compacted}
        mad (8|M0)               acc3.0<1>:f   r153.0<1;0>:f     r4.0<1;0>:f       r106.0<1>:f      {Compacted}
        mad (8|M0)               acc4.0<1>:f   r154.0<1;0>:f     r4.0<1;0>:f       r107.0<1>:f      {Compacted}
        mad (8|M0)               acc5.0<1>:f   r155.0<1;0>:f     r4.0<1;0>:f       r108.0<1>:f      {Compacted}
        mad (8|M0)               acc6.0<1>:f   r156.0<1;0>:f     r4.0<1;0>:f       r109.0<1>:f      {Compacted}
        mad (8|M0)               acc7.0<1>:f   r157.0<1;0>:f     r4.0<1;0>:f       r110.0<1>:f      {Compacted}
        mad (8|M0)               r150.0<1>:f   acc0.0<1;0>:f     r10.0<1;0>:f      r13.0<0>:f       {Compacted}
        mad (8|M0)               r151.0<1>:f   acc1.0<1;0>:f     r10.0<1;0>:f      r13.1<0>:f       {Compacted}
        mad (8|M0)               r152.0<1>:f   acc2.0<1;0>:f     r10.0<1;0>:f      r13.2<0>:f       {Compacted}
        mad (8|M0)               r153.0<1>:f   acc3.0<1;0>:f     r10.0<1;0>:f      r13.3<0>:f       {Compacted}
        mad (8|M0)               r154.0<1>:f   acc4.0<1;0>:f     r10.0<1;0>:f      r13.4<0>:f       {Compacted}
        mad (8|M0)               r155.0<1>:f   acc5.0<1;0>:f     r10.0<1;0>:f      r13.5<0>:f       {Compacted}
        mad (8|M0)               r156.0<1>:f   acc6.0<1;0>:f     r10.0<1;0>:f      r13.6<0>:f       {Compacted}
        mad (8|M0)               r157.0<1>:f   acc7.0<1;0>:f     r10.0<1;0>:f      r13.7<0>:f       {Compacted}
(W)     mov (1|M0)               r5.0<1>:ud    r129.2<0;1,0>:ud                
(W)     mov (1|M0)               r8.0<1>:ud    r129.3<0;1,0>:ud                
(W)     mov (1|M0)               r12.0<1>:ud   r129.4<0;1,0>:ud                
        sync.nop                             null                             {Compacted,$10.dst}
        add (8|M0)               r14.0<1>:f    r3.0<1;1,0>:f     r15.0<1;1,0>:f   {Compacted,$12.dst}
(W)     add (1|M0)               r7.0<1>:ud    r5.0<0;1,0>:ud    0x80:uw              {I@3}
(W)     add (1|M0)               r9.0<1>:ud    r8.0<0;1,0>:ud    0x80:uw              {I@3}
(W)     add (1|M0)               r13.0<1>:ud   r12.0<0;1,0>:ud   0x80:uw              {A@3}
(W)     send.slm (1|M0)          r28      r230    null:0  0x0            0x0280F500           {A@3,$0} // wr:1+0, rd:8; load.slm.d32x64t.a32
(W)     send.slm (1|M0)          r36      r231    null:0  0x0            0x0280F500           {A@2,$4} // wr:1+0, rd:8; load.slm.d32x64t.a32
(W)     send.slm (1|M0)          r79      r232    null:0  0x0            0x0280F500           {A@1,$5} // wr:1+0, rd:8; load.slm.d32x64t.a32
        sync.allwr                           ($0,$14)                
        dpas.8x8 (8|M0)          r87:f         r87:f             r52:hf            r28.0:hf         {$3}
        sync.allwr                           ($3,$4,$15)                
        dpas.8x8 (8|M0)          r87:f         r87:f             r44:hf            r36.0:hf         {Atomic}
        dpas.8x8 (8|M0)          r44:f         null:f            r71:hf            r19.0:hf         {$15}
        sync.allwr                           ($2,$5,$15)                
        dpas.8x8 (8|M0)          r87:f         r87:f             r52:hf            r79.0:hf         {Atomic}
        dpas.8x8 (8|M0)          r44:f         r44:f             r60:hf            r28.0:hf         {$2}
        mad (8|M0)               acc0.0<1>:f   r142.0<1;0>:f     r6.0<1;0>:f       r87.0<1>:f       {Compacted,$2.dst}
        mad (8|M0)               acc1.0<1>:f   r143.0<1;0>:f     r6.0<1;0>:f       r88.0<1>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   r144.0<1;0>:f     r6.0<1;0>:f       r89.0<1>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r145.0<1;0>:f     r6.0<1;0>:f       r90.0<1>:f       {Compacted}
        mad (8|M0)               acc4.0<1>:f   r146.0<1;0>:f     r6.0<1;0>:f       r91.0<1>:f       {Compacted}
        mad (8|M0)               acc5.0<1>:f   r147.0<1;0>:f     r6.0<1;0>:f       r92.0<1>:f       {Compacted}
        mad (8|M0)               acc6.0<1>:f   r148.0<1;0>:f     r6.0<1;0>:f       r93.0<1>:f       {Compacted}
        mad (8|M0)               acc7.0<1>:f   r149.0<1;0>:f     r6.0<1;0>:f       r94.0<1>:f       {Compacted}
        dpas.8x8 (8|M0)          r44:f         r44:f             r71:hf            r36.0:hf         {$6}
        mad (8|M0)               r142.0<1>:f   acc0.0<1;0>:f     r11.0<1;0>:f      r14.0<0>:f       {Compacted,F@7}
        mad (8|M0)               r143.0<1>:f   acc1.0<1;0>:f     r11.0<1;0>:f      r14.1<0>:f       {Compacted}
        mad (8|M0)               r144.0<1>:f   acc2.0<1;0>:f     r11.0<1;0>:f      r14.2<0>:f       {Compacted}
        mad (8|M0)               r145.0<1>:f   acc3.0<1;0>:f     r11.0<1;0>:f      r14.3<0>:f       {Compacted}
        mad (8|M0)               r146.0<1>:f   acc4.0<1;0>:f     r11.0<1;0>:f      r14.4<0>:f       {Compacted}
        mad (8|M0)               r147.0<1>:f   acc5.0<1;0>:f     r11.0<1;0>:f      r14.5<0>:f       {Compacted}
        mad (8|M0)               r148.0<1>:f   acc6.0<1;0>:f     r11.0<1;0>:f      r14.6<0>:f       {Compacted}
        mad (8|M0)               r149.0<1>:f   acc7.0<1;0>:f     r11.0<1;0>:f      r14.7<0>:f       {Compacted}
        dpas.8x8 (8|M0)          r44:f         r44:f             r60:hf            r79.0:hf         {$6}
        mad (8|M0)               acc0.0<1>:f   r134.0<1;0>:f     r4.0<1;0>:f       r44.0<1>:f       {Compacted,$6.dst}
        mad (8|M0)               acc1.0<1>:f   r135.0<1;0>:f     r4.0<1;0>:f       r45.0<1>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   r136.0<1;0>:f     r4.0<1;0>:f       r46.0<1>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r137.0<1;0>:f     r4.0<1;0>:f       r47.0<1>:f       {Compacted}
        mad (8|M0)               acc4.0<1>:f   r138.0<1;0>:f     r4.0<1;0>:f       r48.0<1>:f       {Compacted}
        mad (8|M0)               acc5.0<1>:f   r139.0<1;0>:f     r4.0<1;0>:f       r49.0<1>:f       {Compacted}
        mad (8|M0)               acc6.0<1>:f   r140.0<1;0>:f     r4.0<1;0>:f       r50.0<1>:f       {Compacted}
        mad (8|M0)               acc7.0<1>:f   r141.0<1;0>:f     r4.0<1;0>:f       r51.0<1>:f       {Compacted}
        mad (8|M0)               r134.0<1>:f   acc0.0<1;0>:f     r10.0<1;0>:f      r14.0<0>:f       {Compacted}
        mad (8|M0)               r135.0<1>:f   acc1.0<1;0>:f     r10.0<1;0>:f      r14.1<0>:f       {Compacted}
        mad (8|M0)               r136.0<1>:f   acc2.0<1;0>:f     r10.0<1;0>:f      r14.2<0>:f       {Compacted}
        mad (8|M0)               r137.0<1>:f   acc3.0<1;0>:f     r10.0<1;0>:f      r14.3<0>:f       {Compacted}
        mad (8|M0)               r138.0<1>:f   acc4.0<1;0>:f     r10.0<1;0>:f      r14.4<0>:f       {Compacted}
        mad (8|M0)               r139.0<1>:f   acc5.0<1;0>:f     r10.0<1;0>:f      r14.5<0>:f       {Compacted}
        mad (8|M0)               r140.0<1>:f   acc6.0<1;0>:f     r10.0<1;0>:f      r14.6<0>:f       {Compacted}
        mad (8|M0)               r141.0<1>:f   acc7.0<1;0>:f     r10.0<1;0>:f      r14.7<0>:f       {Compacted}
(W)     send.slm (1|M0)          r11      r111    null:0  0x0            0x0210001F           {$7} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r15.2<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r15.10<1>:ub  r111.11<0;1,0>:ub                {F@1}
(W)     mov (8|M0)               null<1>:ud    r11.0<1;1,0>:ud                  {$7.dst}
(W)     send.gtwy (1|M0)         null     r15     null:0  0x0            0x02000004           {A@2,$1} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     add (1|M0)               r198.0<1>:d   r198.0<0;1,0>:d   1:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r198.0<0;1,0>:ud  r112.7<0;1,0>:ud {I@1}
(f1.1)  goto.b (8|M0)                        L9720                  L2464                
L9720:
        join (8|M0)                          L24312                                
L9736:
(W)     shl (1|M0)               r2.3<1>:d     r112.2<0;1,0>:d   2:w              
(W)     or (1|M0)                r198.4<1>:d   r119.2<0;1,0>:d   r112.1<0;1,0>:d 
(W)     shr (1|M0)               r2.4<1>:ud    r112.2<0;1,0>:ud  30:w              
(W)     addc (1|M0)              r210.0<1>:ud  r2.3<0;1,0>:ud    r1.6<0;1,0>:ud   {AccWrEn,I@3}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r198.4<0;1,0>:ud  r2.0<0;1,0>:ud   {I@3}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r198.3<1>:ud  r3.0<0;0>:ud      r2.4<0;0>:ud      r1.7<0>:ud       {I@1}
(~f1.0) goto (8|M0)                          L24312                  L24312                
L9856:
(W)     shl (1|M0)               r2.3<1>:d     r117.4<0;1,0>:d   5:w              
(W)     add (1|M0)               r198.5<1>:d   r2.0<0;1,0>:d     -r198.4<0;1,0>:d
(W)     addc (1|M0)              r211.0<1>:ud  r210.0<0;1,0>:ud  r2.3<0;1,0>:ud   {AccWrEn,I@2}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r198.5<0;1,0>:ud  0x1:uw              {I@2}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r198.4<0;1,0>:ud  r2.4<0;1,0>:uw  
(W)     mach (1|M0)              r5.0<1>:ud    r198.4<0;1,0>:ud  r2.2<0;1,0>:ud   {AccWrEn}
(W)     add (1|M0)               r198.6<1>:ud  r3.0<0;1,0>:ud    r198.3<0;1,0>:ud {I@3}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r6.1<1>:d     r5.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r198.7<1>:d   r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r6.0<1>:ud    r4.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r211.0<0;1,0>:ud  r198.7<0;1,0>:ud {AccWrEn,I@2}
(W)     or (1|M0)                r210.1<1>:d   r6.1<0;1,0>:d     r6.0<0;1,0>:d    {Compacted,I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r2.4<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r2.5<2>:ud    r8.0<0;0>:ud      r198.6<0;0>:ud    r210.1<0>:ud     {I@2}
(W)     mov (2|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r3      r190:1  0x0            0x0200B784           {A@1,$8} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f1.0) goto (8|M0)                          L11712                  L11712                
L10128:
(W)     or (1|M0)                r2.3<1>:d     r198.4<0;1,0>:d   1:w              
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r198.5<0;1,0>:d   2:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$8.src}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r211.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r198.6<0;0>:ud    r6.0<0>:ud       {I@2}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r191:1  0x0            0x0200B784           {A@1,$9} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(f0.1)  goto (8|M0)                          L11712                  L11712                
L10352:
(W)     or (1|M0)                r2.3<1>:d     r198.4<0;1,0>:d   2:w              
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r198.5<0;1,0>:ud  0x3:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r211.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r198.6<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$9.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r192:1  0x0            0x0200B784           {A@1,$10} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f0.0) goto (8|M0)                          L11712                  L11712                
L10584:
(W)     or (1|M0)                r2.3<1>:d     r198.4<0;1,0>:d   3:w              
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r198.5<0;1,0>:d   4:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r211.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r198.6<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$10.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r193:1  0x0            0x0200B784           {A@1,$11} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(f1.1)  goto (8|M0)                          L11712                  L11712                
L10816:
(W)     or (1|M0)                r2.3<1>:d     r198.4<0;1,0>:d   4:w              
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r198.5<0;1,0>:ud  0x5:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r211.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r198.6<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$11.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r194:1  0x0            0x0200B784           {A@1,$12} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f0.1) goto (8|M0)                          L11712                  L11712                
L11048:
(W)     or (1|M0)                r2.3<1>:d     r198.4<0;1,0>:d   5:w              
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r198.5<0;1,0>:d   6:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r211.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r198.6<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$12.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r195:1  0x0            0x0200B784           {A@1,$13} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(f0.0)  goto (8|M0)                          L11712                  L11712                
L11280:
(W)     or (1|M0)                r2.3<1>:d     r198.4<0;1,0>:d   6:w              
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r198.5<0;1,0>:ud  0x7:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r211.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r198.6<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$13.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r196:1  0x0            0x0200B784           {A@1,$14} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f1.1) goto (8|M0)                          L11712                  L11712                
L11512:
(W)     or (1|M0)                r2.3<1>:d     r198.4<0;1,0>:d   7:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r211.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r198.6<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$14.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r197:1  0x0            0x0200B784           {A@1,$15} // wr:1+1, rd:0; store.ugm.d64x4t.a64
L11712:
        join (8|M0)                          L24312                                
L11728:
(W)     shl (1|M0)               r2.3<1>:d     r119.4<0;1,0>:d   5:w              
(W)     addc (1|M0)              r212.0<1>:ud  r210.0<0;1,0>:ud  r2.3<0;1,0>:ud   {AccWrEn,I@1}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$8.src}
(W)     addc (1|M0)              r4.0<1>:ud    r212.0<0;1,0>:ud  r198.7<0;1,0>:ud {AccWrEn,I@2}
(W)     add (1|M0)               r210.2<1>:ud  r3.0<0;1,0>:ud    r198.3<0;1,0>:ud {I@2}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r4.2<2>:d     r4.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r4.3<2>:ud    r5.0<0;0>:ud      r210.2<0;0>:ud    r210.1<0>:ud     {I@2}
(W)     mov (2|M0)               r6.0<1>:ud    r4.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r6      r182:1  0x0            0x0200B784           {A@1,$0} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f1.0) goto (8|M0)                          L13496                  L13496                
L11888:
(W)     or (1|M0)                r2.3<1>:d     r198.4<0;1,0>:d   1:w              
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r198.5<0;1,0>:d   2:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r212.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
        sync.nop                             null                             {Compacted,$0.src}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r210.2<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.allrd                           ($9,$10,$11,$12,$13,$14,$15)                
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r183:1  0x0            0x0200B784           {A@1,$2} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(f0.1)  goto (8|M0)                          L13496                  L13496                
L12136:
(W)     or (1|M0)                r2.3<1>:d     r198.4<0;1,0>:d   2:w              
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r198.5<0;1,0>:ud  0x3:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r212.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r210.2<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$2.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r184:1  0x0            0x0200B784           {A@1,$3} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f0.0) goto (8|M0)                          L13496                  L13496                
L12368:
(W)     or (1|M0)                r2.3<1>:d     r198.4<0;1,0>:d   3:w              
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r198.5<0;1,0>:d   4:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r212.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r210.2<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$3.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r185:1  0x0            0x0200B784           {A@1,$4} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(f1.1)  goto (8|M0)                          L13496                  L13496                
L12600:
(W)     or (1|M0)                r2.3<1>:d     r198.4<0;1,0>:d   4:w              
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r198.5<0;1,0>:ud  0x5:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r212.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r210.2<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$4.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r186:1  0x0            0x0200B784           {A@1,$5} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f1.0) goto (8|M0)                          L13496                  L13496                
L12832:
(W)     or (1|M0)                r2.3<1>:d     r198.4<0;1,0>:d   5:w              
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r198.5<0;1,0>:d   6:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r212.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r210.2<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$5.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r187:1  0x0            0x0200B784           {A@1,$6} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(f0.1)  goto (8|M0)                          L13496                  L13496                
L13064:
(W)     or (1|M0)                r2.3<1>:d     r198.4<0;1,0>:d   6:w              
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r198.5<0;1,0>:ud  0x7:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r212.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r210.2<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$6.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r188:1  0x0            0x0200B784           {A@1,$7} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f0.0) goto (8|M0)                          L13496                  L13496                
L13296:
(W)     or (1|M0)                r2.3<1>:d     r198.4<0;1,0>:d   7:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r212.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r210.2<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$7.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r189:1  0x0            0x0200B784           {A@1,$8} // wr:1+1, rd:0; store.ugm.d64x4t.a64
L13496:
        join (8|M0)                          L24312                                
L13512:
(W)     or (1|M0)                r210.3<1>:d   r126.3<0;1,0>:d   r112.1<0;1,0>:d 
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r210.3<0;1,0>:ud  r2.0<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L24312                  L24312                
L13560:
(W)     mul (1|M0)               acc0.0<1>:ud  r210.3<0;1,0>:ud  r2.4<0;1,0>:uw  
(W)     add (1|M0)               r210.4<1>:d   r2.0<0;1,0>:d     -r210.3<0;1,0>:d
(W)     mach (1|M0)              r4.0<1>:ud    r210.3<0;1,0>:ud  r2.2<0;1,0>:ud   {AccWrEn}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r210.4<0;1,0>:ud  0x1:uw              {I@2}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r2.4<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r210.5<1>:d   r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.3<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r5.0<1>:ud    r211.0<0;1,0>:ud  r210.5<0;1,0>:ud {AccWrEn,I@2}
(W)     or (1|M0)                r210.6<1>:d   r2.4<0;1,0>:d     r2.3<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$0.src}
(W)     mov (1|M0)               r5.2<2>:d     r5.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r5.3<2>:ud    r6.0<0;0>:ud      r198.6<0;0>:ud    r210.6<0>:ud     {I@2}
(W)     mov (2|M0)               r7.0<1>:ud    r5.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r7      r174:1  0x0            0x0200B784           {A@1,$0} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f0.1) goto (8|M0)                          L15336                  L15336                
L13784:
(W)     or (1|M0)                r2.3<1>:d     r210.3<0;1,0>:d   1:w               {Compacted}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r210.4<0;1,0>:d   2:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        sync.nop                             null                             {Compacted,$0.src}
(W)     addc (1|M0)              r7.0<1>:ud    r211.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r198.6<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.allrd                           ($2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r175:1  0x0            0x0200B784           {A@1,$1} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(f1.0)  goto (8|M0)                          L15336                  L15336                
L14024:
(W)     or (1|M0)                r2.3<1>:d     r210.3<0;1,0>:d   2:w               {Compacted}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r210.4<0;1,0>:ud  0x3:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r211.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r198.6<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$1.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r176:1  0x0            0x0200B784           {A@1,$9} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f0.0) goto (8|M0)                          L15336                  L15336                
L14248:
(W)     or (1|M0)                r2.3<1>:d     r210.3<0;1,0>:d   3:w               {Compacted}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r210.4<0;1,0>:d   4:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r211.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r198.6<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$9.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r177:1  0x0            0x0200B784           {A@1,$10} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(f1.1)  goto (8|M0)                          L15336                  L15336                
L14472:
(W)     or (1|M0)                r2.3<1>:d     r210.3<0;1,0>:d   4:w               {Compacted}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r210.4<0;1,0>:ud  0x5:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r211.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r198.6<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$10.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r178:1  0x0            0x0200B784           {A@1,$11} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f1.0) goto (8|M0)                          L15336                  L15336                
L14696:
(W)     or (1|M0)                r2.3<1>:d     r210.3<0;1,0>:d   5:w               {Compacted}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r210.4<0;1,0>:d   6:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r211.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r198.6<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$11.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r179:1  0x0            0x0200B784           {A@1,$12} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(f0.0)  goto (8|M0)                          L15336                  L15336                
L14920:
(W)     or (1|M0)                r2.3<1>:d     r210.3<0;1,0>:d   6:w               {Compacted}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r210.4<0;1,0>:ud  0x7:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r211.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r198.6<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$12.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r180:1  0x0            0x0200B784           {A@1,$13} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f1.1) goto (8|M0)                          L15336                  L15336                
L15144:
(W)     or (1|M0)                r2.3<1>:d     r210.3<0;1,0>:d   7:w               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r211.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r198.6<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$13.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r181:1  0x0            0x0200B784           {A@1,$14} // wr:1+1, rd:0; store.ugm.d64x4t.a64
L15336:
        join (8|M0)                          L24312                                
L15352:
(W)     addc (1|M0)              r3.0<1>:ud    r212.0<0;1,0>:ud  r210.5<0;1,0>:ud {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r2.4<2>:d     r3.0<0;1,0>:d                    {I@2}
(W)     add3 (1|M0)              r2.5<2>:ud    r4.0<0;0>:ud      r210.2<0;0>:ud    r210.6<0>:ud     {I@2}
(W)     mov (2|M0)               r5.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r5      r166:1  0x0            0x0200B784           {A@1,$15} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f0.1) goto (8|M0)                          L17016                  L17016                
L15456:
(W)     or (1|M0)                r2.3<1>:d     r210.3<0;1,0>:d   1:w               {Compacted}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r210.4<0;1,0>:d   2:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$15.src}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        sync.nop                             null                             {Compacted,$0.src}
(W)     addc (1|M0)              r7.0<1>:ud    r212.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r210.2<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.allrd                           ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14)                
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r167:1  0x0            0x0200B784           {A@1,$2} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(f1.0)  goto (8|M0)                          L17016                  L17016                
L15704:
(W)     or (1|M0)                r2.3<1>:d     r210.3<0;1,0>:d   2:w               {Compacted}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r210.4<0;1,0>:ud  0x3:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r212.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r210.2<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$2.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r168:1  0x0            0x0200B784           {A@1,$3} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f0.1) goto (8|M0)                          L17016                  L17016                
L15928:
(W)     or (1|M0)                r2.3<1>:d     r210.3<0;1,0>:d   3:w               {Compacted}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r210.4<0;1,0>:d   4:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r212.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r210.2<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$3.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r169:1  0x0            0x0200B784           {A@1,$4} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(f0.0)  goto (8|M0)                          L17016                  L17016                
L16152:
(W)     or (1|M0)                r2.3<1>:d     r210.3<0;1,0>:d   4:w               {Compacted}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r210.4<0;1,0>:ud  0x5:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r212.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r210.2<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$4.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r170:1  0x0            0x0200B784           {A@1,$5} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f1.1) goto (8|M0)                          L17016                  L17016                
L16376:
(W)     or (1|M0)                r2.3<1>:d     r210.3<0;1,0>:d   5:w               {Compacted}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r210.4<0;1,0>:d   6:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r212.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r210.2<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$5.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r171:1  0x0            0x0200B784           {A@1,$6} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(f1.0)  goto (8|M0)                          L17016                  L17016                
L16600:
(W)     or (1|M0)                r2.3<1>:d     r210.3<0;1,0>:d   6:w               {Compacted}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r210.4<0;1,0>:ud  0x7:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r212.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r210.2<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$6.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r172:1  0x0            0x0200B784           {A@1,$7} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f0.1) goto (8|M0)                          L17016                  L17016                
L16824:
(W)     or (1|M0)                r2.3<1>:d     r210.3<0;1,0>:d   7:w               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r212.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r210.2<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$7.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r173:1  0x0            0x0200B784           {A@1,$8} // wr:1+1, rd:0; store.ugm.d64x4t.a64
L17016:
        join (8|M0)                          L24312                                
L17032:
(W)     or (1|M0)                r210.7<1>:d   r129.0<0;1,0>:d   r112.1<0;1,0>:d 
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r210.7<0;1,0>:ud  r2.0<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L24312                  L24312                
L17080:
(W)     mul (1|M0)               acc0.0<1>:ud  r210.7<0;1,0>:ud  r2.4<0;1,0>:uw  
(W)     add (1|M0)               r211.1<1>:d   r2.0<0;1,0>:d     -r210.7<0;1,0>:d
(W)     mach (1|M0)              r4.0<1>:ud    r210.7<0;1,0>:ud  r2.2<0;1,0>:ud   {AccWrEn}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r211.1<0;1,0>:ud  0x1:uw              {I@2}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r2.4<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r211.2<1>:d   r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.3<1>:ud    r3.0<0;1,0>:ud    30:w              
        sync.nop                             null                             {Compacted,$15.src}
(W)     addc (1|M0)              r5.0<1>:ud    r211.0<0;1,0>:ud  r211.2<0;1,0>:ud {AccWrEn,I@2}
(W)     or (1|M0)                r211.3<1>:d   r2.4<0;1,0>:d     r2.3<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r5.2<2>:d     r5.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r5.3<2>:ud    r6.0<0;0>:ud      r198.6<0;0>:ud    r211.3<0>:ud     {I@2}
        sync.nop                             null                             {Compacted,$0.src}
(W)     mov (2|M0)               r7.0<1>:ud    r5.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r7      r158:1  0x0            0x0200B784           {A@1,$0} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f0.0) goto (8|M0)                          L18928                  L18928                
L17320:
(W)     or (1|M0)                r2.3<1>:d     r210.7<0;1,0>:d   1:w              
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r211.1<0;1,0>:d   2:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        sync.nop                             null                             {Compacted,$0.src}
(W)     addc (1|M0)              r7.0<1>:ud    r211.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r198.6<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.allrd                           ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r159:1  0x0            0x0200B784           {A@1,$1} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(f1.1)  goto (8|M0)                          L18928                  L18928                
L17568:
(W)     or (1|M0)                r2.3<1>:d     r210.7<0;1,0>:d   2:w              
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r211.1<0;1,0>:ud  0x3:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r211.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r198.6<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$1.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r160:1  0x0            0x0200B784           {A@1,$9} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f1.0) goto (8|M0)                          L18928                  L18928                
L17800:
(W)     or (1|M0)                r2.3<1>:d     r210.7<0;1,0>:d   3:w              
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r211.1<0;1,0>:d   4:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r211.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r198.6<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$9.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r161:1  0x0            0x0200B784           {A@1,$10} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(f0.1)  goto (8|M0)                          L18928                  L18928                
L18032:
(W)     or (1|M0)                r2.3<1>:d     r210.7<0;1,0>:d   4:w              
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r211.1<0;1,0>:ud  0x5:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r211.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r198.6<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$10.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r162:1  0x0            0x0200B784           {A@1,$11} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f1.1) goto (8|M0)                          L18928                  L18928                
L18264:
(W)     or (1|M0)                r2.3<1>:d     r210.7<0;1,0>:d   5:w              
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r211.1<0;1,0>:d   6:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r211.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r198.6<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$11.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r163:1  0x0            0x0200B784           {A@1,$12} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(f1.0)  goto (8|M0)                          L18928                  L18928                
L18496:
(W)     or (1|M0)                r2.3<1>:d     r210.7<0;1,0>:d   6:w              
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r211.1<0;1,0>:ud  0x7:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r211.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r198.6<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$12.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r164:1  0x0            0x0200B784           {A@1,$13} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f0.1) goto (8|M0)                          L18928                  L18928                
L18728:
(W)     or (1|M0)                r2.3<1>:d     r210.7<0;1,0>:d   7:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r211.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r198.6<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$13.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r165:1  0x0            0x0200B784           {A@1,$14} // wr:1+1, rd:0; store.ugm.d64x4t.a64
L18928:
        join (8|M0)                          L24312                                
L18944:
(W)     addc (1|M0)              r3.0<1>:ud    r212.0<0;1,0>:ud  r211.2<0;1,0>:ud {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r2.4<2>:d     r3.0<0;1,0>:d                    {I@2}
(W)     add3 (1|M0)              r2.5<2>:ud    r4.0<0;0>:ud      r210.2<0;0>:ud    r211.3<0>:ud     {I@2}
(W)     mov (2|M0)               r5.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r5      r150:1  0x0            0x0200B784           {A@1,$15} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f0.0) goto (8|M0)                          L20664                  L20664                
L19048:
(W)     or (1|M0)                r2.3<1>:d     r210.7<0;1,0>:d   1:w              
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r211.1<0;1,0>:d   2:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$15.src}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        sync.nop                             null                             {Compacted,$0.src}
(W)     addc (1|M0)              r7.0<1>:ud    r212.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r210.2<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.allrd                           ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14)                
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r151:1  0x0            0x0200B784           {A@1,$2} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(f0.0)  goto (8|M0)                          L20664                  L20664                
L19304:
(W)     or (1|M0)                r2.3<1>:d     r210.7<0;1,0>:d   2:w              
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r211.1<0;1,0>:ud  0x3:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r212.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r210.2<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$2.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r152:1  0x0            0x0200B784           {A@1,$3} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f1.1) goto (8|M0)                          L20664                  L20664                
L19536:
(W)     or (1|M0)                r2.3<1>:d     r210.7<0;1,0>:d   3:w              
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r211.1<0;1,0>:d   4:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r212.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r210.2<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$3.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r153:1  0x0            0x0200B784           {A@1,$4} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(f1.0)  goto (8|M0)                          L20664                  L20664                
L19768:
(W)     or (1|M0)                r2.3<1>:d     r210.7<0;1,0>:d   4:w              
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r211.1<0;1,0>:ud  0x5:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r212.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r210.2<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$4.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r154:1  0x0            0x0200B784           {A@1,$5} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f0.1) goto (8|M0)                          L20664                  L20664                
L20000:
(W)     or (1|M0)                r2.3<1>:d     r210.7<0;1,0>:d   5:w              
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r211.1<0;1,0>:d   6:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r212.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r210.2<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$5.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r155:1  0x0            0x0200B784           {A@1,$6} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(f0.0)  goto (8|M0)                          L20664                  L20664                
L20232:
(W)     or (1|M0)                r2.3<1>:d     r210.7<0;1,0>:d   6:w              
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r211.1<0;1,0>:ud  0x7:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r212.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r210.2<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$6.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r156:1  0x0            0x0200B784           {A@1,$7} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f1.1) goto (8|M0)                          L20664                  L20664                
L20464:
(W)     or (1|M0)                r2.3<1>:d     r210.7<0;1,0>:d   7:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r212.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r210.2<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$7.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r157:1  0x0            0x0200B784           {A@1,$8} // wr:1+1, rd:0; store.ugm.d64x4t.a64
L20664:
        join (8|M0)                          L24312                                
L20680:
(W)     or (1|M0)                r211.4<1>:d   r129.5<0;1,0>:d   r112.1<0;1,0>:d 
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r211.4<0;1,0>:ud  r2.0<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L24312                  L24312                
L20728:
(W)     mul (1|M0)               acc0.0<1>:ud  r211.4<0;1,0>:ud  r2.4<0;1,0>:uw  
(W)     add (1|M0)               r211.5<1>:d   r2.0<0;1,0>:d     -r211.4<0;1,0>:d
(W)     mach (1|M0)              r4.0<1>:ud    r211.4<0;1,0>:ud  r2.2<0;1,0>:ud   {AccWrEn}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r211.5<0;1,0>:ud  0x1:uw              {I@2}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r2.4<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r211.6<1>:d   r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.3<1>:ud    r3.0<0;1,0>:ud    30:w              
        sync.nop                             null                             {Compacted,$15.src}
(W)     addc (1|M0)              r5.0<1>:ud    r211.0<0;1,0>:ud  r211.6<0;1,0>:ud {AccWrEn,I@2}
(W)     or (1|M0)                r211.7<1>:d   r2.4<0;1,0>:d     r2.3<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r5.2<2>:d     r5.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r5.3<2>:ud    r6.0<0;0>:ud      r198.6<0;0>:ud    r211.7<0>:ud     {I@2}
        sync.nop                             null                             {Compacted,$0.src}
(W)     mov (2|M0)               r7.0<1>:ud    r5.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r7      r142:1  0x0            0x0200B784           {A@1,$0} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f1.1) goto (8|M0)                          L22576                  L22576                
L20968:
(W)     or (1|M0)                r2.3<1>:d     r211.4<0;1,0>:d   1:w              
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r211.5<0;1,0>:d   2:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        sync.nop                             null                             {Compacted,$0.src}
(W)     addc (1|M0)              r7.0<1>:ud    r211.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r198.6<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.allrd                           ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r143:1  0x0            0x0200B784           {A@1,$1} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(f0.1)  goto (8|M0)                          L22576                  L22576                
L21216:
(W)     or (1|M0)                r2.3<1>:d     r211.4<0;1,0>:d   2:w              
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r211.5<0;1,0>:ud  0x3:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r211.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r198.6<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$1.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r144:1  0x0            0x0200B784           {A@1,$9} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f0.0) goto (8|M0)                          L22576                  L22576                
L21448:
(W)     or (1|M0)                r2.3<1>:d     r211.4<0;1,0>:d   3:w              
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r211.5<0;1,0>:d   4:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r211.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r198.6<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$9.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r145:1  0x0            0x0200B784           {A@1,$10} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(f1.0)  goto (8|M0)                          L22576                  L22576                
L21680:
(W)     or (1|M0)                r2.3<1>:d     r211.4<0;1,0>:d   4:w              
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r211.5<0;1,0>:ud  0x5:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r211.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r198.6<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$10.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r146:1  0x0            0x0200B784           {A@1,$11} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f0.1) goto (8|M0)                          L22576                  L22576                
L21912:
(W)     or (1|M0)                r2.3<1>:d     r211.4<0;1,0>:d   5:w              
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r211.5<0;1,0>:d   6:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r211.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r198.6<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$11.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r147:1  0x0            0x0200B784           {A@1,$12} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(f0.0)  goto (8|M0)                          L22576                  L22576                
L22144:
(W)     or (1|M0)                r2.3<1>:d     r211.4<0;1,0>:d   6:w              
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r211.5<0;1,0>:ud  0x7:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r211.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r198.6<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$12.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r148:1  0x0            0x0200B784           {A@1,$13} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f1.0) goto (8|M0)                          L22576                  L22576                
L22376:
(W)     or (1|M0)                r2.3<1>:d     r211.4<0;1,0>:d   7:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r211.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r198.6<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$13.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r149:1  0x0            0x0200B784           {A@1,$14} // wr:1+1, rd:0; store.ugm.d64x4t.a64
L22576:
        join (8|M0)                          L24312                                
L22592:
(W)     addc (1|M0)              r3.0<1>:ud    r212.0<0;1,0>:ud  r211.6<0;1,0>:ud {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r2.4<2>:d     r3.0<0;1,0>:d                    {I@2}
(W)     add3 (1|M0)              r2.5<2>:ud    r4.0<0;0>:ud      r210.2<0;0>:ud    r211.7<0>:ud     {I@2}
(W)     mov (2|M0)               r5.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r5      r134:1  0x0            0x0200B784           {A@1,$15} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f1.1) goto (8|M0)                          L24312                  L24312                
L22696:
(W)     or (1|M0)                r2.3<1>:d     r211.4<0;1,0>:d   1:w              
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r211.5<0;1,0>:d   2:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$15.src}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        sync.nop                             null                             {Compacted,$0.src}
(W)     addc (1|M0)              r7.0<1>:ud    r212.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r210.2<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.allrd                           ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14)                
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r135:1  0x0            0x0200B784           {A@1,$0} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(f0.1)  goto (8|M0)                          L24312                  L24312                
L22952:
(W)     or (1|M0)                r2.3<1>:d     r211.4<0;1,0>:d   2:w              
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r211.5<0;1,0>:ud  0x3:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r212.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r210.2<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$0.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r136:1  0x0            0x0200B784           {A@1,$2} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f0.0) goto (8|M0)                          L24312                  L24312                
L23184:
(W)     or (1|M0)                r2.3<1>:d     r211.4<0;1,0>:d   3:w              
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r211.5<0;1,0>:d   4:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r212.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r210.2<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$2.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r137:1  0x0            0x0200B784           {A@1,$3} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(f1.1)  goto (8|M0)                          L24312                  L24312                
L23416:
(W)     or (1|M0)                r2.3<1>:d     r211.4<0;1,0>:d   4:w              
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r211.5<0;1,0>:ud  0x5:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r212.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r210.2<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$3.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r138:1  0x0            0x0200B784           {A@1,$4} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f1.0) goto (8|M0)                          L24312                  L24312                
L23648:
(W)     or (1|M0)                r2.3<1>:d     r211.4<0;1,0>:d   5:w              
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r211.5<0;1,0>:d   6:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r212.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r210.2<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$4.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r139:1  0x0            0x0200B784           {A@1,$5} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(f0.1)  goto (8|M0)                          L24312                  L24312                
L23880:
(W)     or (1|M0)                r2.3<1>:d     r211.4<0;1,0>:d   6:w              
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r211.5<0;1,0>:ud  0x7:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r212.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r210.2<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$5.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r140:1  0x0            0x0200B784           {A@1,$6} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f0.0) goto (8|M0)                          L24312                  L24312                
L24112:
(W)     or (1|M0)                r2.3<1>:d     r211.4<0;1,0>:d   7:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r212.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r210.2<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$6.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r141:1  0x0            0x0200B784           {A@1,$7} // wr:1+1, rd:0; store.ugm.d64x4t.a64
L24312:
        join (8|M0)                          L24328                                
L24328:
(W)     mov (8|M0)               r255.0<1>:f   r111.0<1;1,0>:f                  {Compacted}
(W)     send.gtwy (1|M0)         null     r255    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L24352:
(W)     mov (16|M0)              null<1>:ud    0x29795B26:ud                             
(W)     mov (16|M0)              null<1>:ud    0x6DE4DB67:ud                             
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
