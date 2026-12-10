L0:
(W)     mov (8|M0)               r255.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r255.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r255.2<1>:ud  r255.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r255    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r103.0<1>:ud  r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     shr (1|M0)               r104.0<1>:ud  r2.1<0;1,0>:ud    8:w               {A@1}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r104.0<0;1,0>:d   0:w               {I@1}
(f0.0)  goto (8|M0)                          L24648                  L24648                
L160:
(W)     and (1|M0)               r2.12<2>:b    r103.8<0;1,0>:b   7:w              
(W)     shl (1|M0)               r104.1<1>:d   r103.1<0;1,0>:d   6:w               {Compacted}
        mov (8|M0)               r4.0<1>:w     0x76543210:v                              
(W)     add (1|M0)               r4.4<1>:d     r2.0<0;1,0>:d     -1:w               {Compacted}
(W)     mov (1|M0)               r2.4<1>:d     r103.8<0;1,0>:ub                
(W)     mov (1|M0)               r3.0<1>:d     r2.12<0;1,0>:ub                  {I@5}
(W)     shr (1|M0)               r8.0<1>:ud    r2.1<0;1,0>:ud    1:w              
        mov (8|M0)               r5.0<1>:d     r4.0<1;1,0>:w                    {I@5}
(W)     shl (1|M0)               r104.2<1>:d   r103.6<0;1,0>:d   7:w              
(W)     shl (1|M0)               r2.3<1>:d     r2.4<0;1,0>:d     3:w               {I@5}
(W)     shl (1|M0)               r3.1<1>:d     r3.0<0;1,0>:d     3:w               {Compacted,I@5}
(W)     shr (1|M0)               r2.5<1>:ud    r2.4<0;1,0>:ud    3:w              
(W)     and (1|M0)               r3.12<2>:b    r103.8<0;1,0>:b   -2:w              
(W)     shl (1|M0)               r2.6<1>:d     r2.4<0;1,0>:d     2:w              
        add3 (8|M0)              r11.0<1>:d    r104.2<0;0>:d     r2.3<0;0>:d       r5.0<1>:d        {I@5}
(W)     or (1|M0)                r3.2<1>:d     r3.1<0;1,0>:d     r104.1<0;1,0>:d  {I@5}
        add (8|M0)               r112.0<1>:d   r3.1<0;1,0>:d     r5.0<1;1,0>:d    {Compacted}
(W)     mov (1|M0)               r111.2<1>:d   r3.12<0;1,0>:ub                  {I@5}
        add (8|M0)               r109.0<1>:d   r2.3<0;1,0>:d     r5.0<1;1,0>:d    {Compacted}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r2.5<0;1,0>:d     0:w              
        add (8|M0)               r6.0<1>:d     r3.2<0;1,0>:d     r5.0<1;1,0>:d    {Compacted,I@5}
        shl (8|M0)               r112.0<1>:d   r112.0<1;1,0>:d   2:w               {Compacted,I@5}
(W)     shl (1|M0)               r2.3<1>:d     r111.2<0;1,0>:d   3:w               {I@5}
(W)     and (1|M0)               r3.2<1>:d     r2.6<0;1,0>:d     4:w              
(W)     shl (1|M0)               r3.4<1>:d     r2.4<0;1,0>:d     9:w              
        sel (8|M0)    (lt)f0.0   r7.0<1>:ud    r6.0<1;1,0>:ud    r4.4<0;1,0>:ud   {Compacted,I@5}
(W)     shl (1|M0)               r4.4<1>:d     r3.0<0;1,0>:d     10:w               {Compacted}
(W)     shl (1|M0)               r3.0<1>:d     r2.5<0;1,0>:d     8:w               {Compacted}
        add (8|M0)               r116.0<1>:d   r2.3<0;1,0>:d     r5.0<1;1,0>:d    {Compacted,I@6}
(W)     or (1|M0)                r2.3<1>:d     r3.2<0;1,0>:d     1:w               {I@6}
        mul (8|M0)               acc0.0<1>:ud  r7.0<1;1,0>:ud    r8.0<0;1,0>:uw   {I@5}
(W&f0.1) sel (1|M0)              r104.3<1>:d   r1.0<0;1,0>:d     r1.2<0;1,0>:d   
(W&f0.1) sel (1|M0)              r104.4<1>:d   r1.1<0;1,0>:d     r1.3<0;1,0>:d   
        mach (8|M0)              r10.0<1>:ud   r7.0<1;1,0>:ud    r8.0<0;1,0>:ud   {AccWrEn,Compacted}
(W)     shl (1|M0)               r2.4<1>:d     r2.3<0;1,0>:d     10:w               {I@5}
(W)     shl (1|M0)               r120.1<1>:d   r2.3<0;1,0>:d     3:w              
(W)     or (1|M0)                r2.3<1>:d     r3.2<0;1,0>:d     3:w              
(W)     shl (1|M0)               r113.0<1>:d   r3.2<0;1,0>:d     3:w               {Compacted}
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mul (8|M0)               acc0.0<1>:ud  r11.0<1;1,0>:ud   r104.0<0;1,0>:uw
        cmp (8|M0)    (eq)f1.0   null<1>:w     r4.0<1;1,0>:w     2:w              
(W)     shl (1|M0)               r125.3<1>:d   r2.3<0;1,0>:d     3:w               {Compacted,I@5}
        mach (8|M0)              r13.0<1>:ud   r11.0<1;1,0>:ud   r104.0<0;1,0>:ud {AccWrEn,Compacted}
        cmp (8|M0)    (eq)f0.0   null<1>:w     r4.0<1;1,0>:w     4:w              
        cmp (8|M0)    (eq)f0.1   null<1>:w     r4.0<1;1,0>:w     3:w              
        add (8|M0)               r121.0<1>:d   r120.1<0;1,0>:d   r5.0<1;1,0>:d    {Compacted}
        or (8|M0)                r114.0<1>:d   r113.0<0;1,0>:d   r5.0<1;1,0>:d    {Compacted,I@7}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mul (8|M0)               r6.0<1>:d     r13.0<1;1,0>:d    0xB0:uw              {I@6}
        add (8|M0)               r126.0<1>:d   r125.3<0;1,0>:d   r5.0<1;1,0>:d    {Compacted}
        cmp (8|M0)    (eq)f1.1   null<1>:w     r4.0<1;1,0>:w     1:w              
(W)     mov (1|M0)               r205.14<1>:uw  f1.0<0;1,0>:uw                  {Compacted}
        mul (8|M0)               acc0.0<1>:ud  r12.0<1;1,0>:ud   0xB0:uw              {I@5}
(W)     mov (1|M0)               r205.12<1>:uw  f0.0<0;1,0>:uw                  {Compacted}
(W)     mov (1|M0)               r205.13<1>:uw  f0.1<0;1,0>:uw                 
        mach (8|M0)              r15.0<1>:ud   r12.0<1;1,0>:ud   0xB0:ud              {AccWrEn,Compacted}
        shl (8|M0)               r109.0<1>:d   r109.0<1;1,0>:d   2:w               {Compacted}
        shl (8|M0)               r116.0<1>:d   r116.0<1;1,0>:d   2:w               {Compacted}
(W)     or (1|M0)                r113.5<1>:d   r2.4<0;1,0>:d     268443648:d              
(W)     or (1|M0)                r113.6<1>:d   r2.4<0;1,0>:d     268443904:d              
        add (8|M0)               r7.0<1>:d     r15.0<1;1,0>:d    r6.0<1;1,0>:d    {Compacted,I@5}
(W)     or (1|M0)                r6.0<1>:d     r4.4<0;1,0>:d     268443648:d              
(W)     shl (1|M0)               r6.1<1>:d     r2.5<0;1,0>:d     9:w              
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     or (1|M0)                r113.7<1>:d   r2.4<0;1,0>:d     268444160:d              
(W)     or (1|M0)                r120.0<1>:d   r2.4<0;1,0>:d     268444416:d              
        shl (8|M0)               r121.0<1>:d   r121.0<1;1,0>:d   2:w               {Compacted}
(W)     add (1|M0)               r111.0<1>:d   r6.0<0;1,0>:d     r6.1<0;1,0>:d    {Compacted,I@5}
(W)     mov (1|M0)               r6.0<1>:f     0x10004400:f                               {I@1}
        addc (8|M0)              r107.0<1>:ud  r14.0<1;1,0>:ud   r1.4<0;1,0>:ud   {AccWrEn,Compacted}
        shl (8|M0)               r114.0<1>:d   r114.0<1;1,0>:d   2:w               {Compacted}
        cmp (8|M0)    (eq)f1.0   null<1>:w     r4.0<1;1,0>:w     5:w              
        cmp (8|M0)    (eq)f0.0   null<1>:w     r4.0<1;1,0>:w     7:w              
        add3 (8|M0)              r112.0<1>:d   r3.0<0;0>:d       r112.0<1;0>:d     r6.0<0>:d        {F@1}
(W)     or (1|M0)                r3.0<2>:b     r103.8<0;1,0>:b   1:w              
        shl (8|M0)               r126.0<1>:d   r126.0<1;1,0>:d   2:w               {Compacted}
        cmp (8|M0)    (eq)f0.1   null<1>:w     r4.0<1;1,0>:w     6:w              
        add3 (8|M0)              r108.0<1>:ud  acc0.0<1;0>:ud    r7.0<1;0>:ud      r1.5<0>:ud      
(W)     shl (1|M0)               r2.4<1>:d     r2.3<0;1,0>:d     10:w              
(W)     mov (1|M0)               r113.2<1>:d   r3.0<0;1,0>:ub                   {I@5}
(W)     or (1|M0)                r3.0<1>:d     r3.2<0;1,0>:d     2:w               {Compacted}
(W)     shl (1|M0)               r7.0<1>:d     r111.2<0;1,0>:d   9:w               {Compacted}
(W)     shl (1|M0)               r7.1<1>:d     r3.2<0;1,0>:d     10:w              
        add (8|M0)               r110.0<1>:d   r109.0<1;1,0>:d   268451840:d              
(W)     shl (1|M0)               r6.0<1>:d     r113.2<0;1,0>:d   3:w               {Compacted,I@5}
(W)     shl (1|M0)               r120.6<1>:d   r3.0<0;1,0>:d     3:w               {Compacted,I@5}
(W)     shl (1|M0)               r4.0<1>:d     r113.2<0;1,0>:d   9:w               {Compacted}
(W)     shl (1|M0)               r3.1<1>:d     r3.0<0;1,0>:d     10:w               {Compacted}
        add (8|M0)               r117.0<1>:d   r116.0<1;1,0>:d   268451840:d              
        add (8|M0)               r118.0<1>:d   r6.0<0;1,0>:d     r5.0<1;1,0>:d    {Compacted,I@5}
        add (8|M0)               r123.0<1>:d   r120.6<0;1,0>:d   r5.0<1;1,0>:d    {Compacted,I@5}
        add (8|M0)               r122.0<1>:d   r121.0<1;1,0>:d   268452864:d              
        add (8|M0)               r115.0<1>:d   r114.0<1;1,0>:d   268452864:d              
        add (8|M0)               r127.0<1>:d   r126.0<1;1,0>:d   268452864:d              
        shl (8|M0)               r118.0<1>:d   r118.0<1;1,0>:d   2:w               {Compacted,I@5}
        shl (8|M0)               r123.0<1>:d   r123.0<1;1,0>:d   2:w               {Compacted,I@5}
(W)     shl (1|M0)               r104.5<1>:d   r104.0<0;1,0>:d   3:w               {Compacted}
(W)     mov (1|M0)               r125.4<1>:f   0xF0F0F0F:f                              
(W)     mov (1|M0)               r125.5<1>:d   15:w                              
        add (8|M0)               r119.0<1>:d   r118.0<1;1,0>:d   268451840:d               {I@4}
        add (8|M0)               r124.0<1>:d   r123.0<1;1,0>:d   268452864:d               {I@4}
        mov (8|M0)               r128.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r129.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r130.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r131.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r132.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r133.0<1>:f   0.0:f                               {Compacted}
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
(W)     mov (1|M0)               r125.6<1>:d   0:w                              
(W)     or (1|M0)                r104.6<1>:d   r3.4<0;1,0>:d     268435456:d              
(W)     or (1|M0)                r104.7<1>:d   r3.4<0;1,0>:d     268435712:d              
        mov (8|M0)               r106.0<1>:f   r10.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r105.0<1>:f   r9.0<1;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r206.2<1>:uw  f1.1<0;1,0>:uw                  
(W)     or (1|M0)                r111.1<1>:d   r111.0<0;1,0>:d   256:w               {Compacted}
(W)     or (1|M0)                r120.7<1>:d   r2.4<0;1,0>:d     268443648:d              
(W)     or (1|M0)                r125.0<1>:d   r2.4<0;1,0>:d     268443904:d              
(W)     or (1|M0)                r125.1<1>:d   r2.4<0;1,0>:d     268444160:d              
(W)     or (1|M0)                r125.2<1>:d   r2.4<0;1,0>:d     268444416:d              
        add (8|M0)               r109.0<1>:d   r109.0<1;1,0>:d   268452352:d              
(W)     or (1|M0)                r111.3<1>:d   r7.0<0;1,0>:d     268435456:d              
(W)     or (1|M0)                r113.1<1>:d   r7.0<0;1,0>:d     268435712:d              
(W)     or (1|M0)                r111.4<1>:d   r7.1<0;1,0>:d     268443648:d              
(W)     or (1|M0)                r111.5<1>:d   r7.1<0;1,0>:d     268443904:d              
(W)     or (1|M0)                r111.6<1>:d   r7.1<0;1,0>:d     268444160:d              
(W)     or (1|M0)                r111.7<1>:d   r7.1<0;1,0>:d     268444416:d              
        add (8|M0)               r116.0<1>:d   r116.0<1;1,0>:d   268452352:d              
(W)     or (1|M0)                r113.3<1>:d   r4.0<0;1,0>:d     268435456:d              
(W)     or (1|M0)                r113.4<1>:d   r4.0<0;1,0>:d     268435712:d              
        add (8|M0)               r121.0<1>:d   r121.0<1;1,0>:d   268453120:d              
(W)     or (1|M0)                r120.2<1>:d   r3.1<0;1,0>:d     268443648:d              
(W)     or (1|M0)                r120.3<1>:d   r3.1<0;1,0>:d     268443904:d              
(W)     or (1|M0)                r120.4<1>:d   r3.1<0;1,0>:d     268444160:d              
(W)     or (1|M0)                r120.5<1>:d   r3.1<0;1,0>:d     268444416:d              
        add (8|M0)               r114.0<1>:d   r114.0<1;1,0>:d   268453120:d              
        add (8|M0)               r126.0<1>:d   r126.0<1;1,0>:d   268453120:d              
        add (8|M0)               r118.0<1>:d   r118.0<1;1,0>:d   268452352:d              
        add (8|M0)               r123.0<1>:d   r123.0<1;1,0>:d   268453120:d              
L2400:
(W)     shr (1|M0)               r2.3<1>:ud    r125.6<0;1,0>:ud  3:w              
(W)     and (1|M0)               r125.7<1>:d   r125.6<0;1,0>:d   7:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    0xB0:uw              {I@2}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r125.7<0;1,0>:ud  0x4:uw              {I@2}
(W)     shl (1|M0)               r201.0<1>:d   r125.7<0;1,0>:d   3:w               {Compacted}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    0xB0:ud              {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r192.0<1>:ud  r107.0<1;1,0>:ud  r3.0<0;1,0>:ud   {AccWrEn,Compacted,I@1}
        add3 (8|M0)              r193.0<1>:ud  acc0.0<1;0>:ud    r108.0<1;0>:ud    r4.0<0>:ud      
        mov (8|M0)               r6.0<2>:d     r192.0<1;1,0>:d                  {I@2}
        mov (8|M0)               r6.1<2>:d     r193.0<1;1,0>:d                  {I@2}
        send.ugm (8|M0)          r194     r6      null:0  0x0            0x04403580           {A@1,$2} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r198.0<1>:f   r195.0<1;1,0>:f                  {Compacted,$2.dst}
        mov (8|M0)               r199.0<1>:f   r196.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r200.0<1>:uw  r194.0<2;1,0>:uw                
        mov (8|M0)               r200.8<1>:uw  r194.1<2;1,0>:uw                
(f1.1)  goto (8|M0)                          L2800                  L2800                
L2632:
(W)     add (1|M0)               r2.3<1>:d     r201.0<0;1,0>:d   -32:w               {Compacted}
        shr (8|M0)               acc0.0<1>:ud  r198.0<1;1,0>:ud  r2.3<0;1,0>:d    {A@1}
        shr (8|M0)               acc2.0<1>:ud  r199.0<1;1,0>:ud  r2.3<0;1,0>:d    {F@1}
        shr (8|M0)               acc4.0<1>:ud  r197.0<1;1,0>:ud  r2.3<0;1,0>:d   
        shr (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud  2:w              
        shr (8|M0)               r5.0<1>:ud    acc2.0<1;1,0>:ud  2:w              
        and (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     48:w               {Compacted,I@2}
        and (8|M0)               r5.0<1>:d     r5.0<1;1,0>:d     48:w               {Compacted,I@2}
        bfn.0xF8 (8|M0)          r202.0<1>:ud  acc4.0<1;0>:ud    r125.5<0;0>:ud    r4.0<1>:ud       {I@2} // s0&s1|s2
        shr (8|M0)               acc0.0<1>:ud  acc4.0<1;1,0>:ud  4:w              
        bfn.0xF8 (8|M0)          r203.0<1>:ud  acc0.0<1;0>:ud    r125.5<0;0>:ud    r5.0<1>:ud       {I@3} // s0&s1|s2
        goto (8|M0)                          L2800                  L2864                
L2800:
        join (8|M0)                          L2864                                
L2816:
        shr (8|M0)               r3.0<1>:ud    r198.0<1;1,0>:ud  r201.0<0;1,0>:d 
        shr (8|M0)               r4.0<1>:ud    r199.0<1;1,0>:ud  r201.0<0;1,0>:d 
        and (8|M0)               r202.0<1>:d   r3.0<1;1,0>:d     63:w               {Compacted,I@2}
        and (8|M0)               r203.0<1>:d   r4.0<1;1,0>:d     63:w               {Compacted,I@2}
L2864:
        join (8|M0)                          L9936                                
L2880:
(W)     shl (1|M0)               r2.3<1>:d     r125.7<0;1,0>:d   4:w              
        addc (8|M0)              r7.0<1>:ud    r192.0<1;1,0>:ud  0x30:ud              {AccWrEn,Compacted}
        mov (8|M0)               r3.0<1>:f     r202.0<1;1,0>:ud                 {Compacted,I@5}
        mov (8|M0)               acc2.0<1>:f   r200.0<1;1,0>:hf                
        mov (8|M0)               acc3.0<1>:f   r200.8<1;1,0>:hf                
(W)     and (1|M0)               r9.0<1>:d     r2.3<0;1,0>:d     96:w               {Compacted,I@2}
        add (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud  r193.0<1;1,0>:ud
        mov (8|M0)               r6.0<1>:f     r203.0<1;1,0>:ud                 {Compacted}
        mul (8|M0)               r4.0<1>:f     acc2.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,F@4}
(W)     mov (1|M0)               f1.1<1>:uw    r206.2<0;1,0>:uw                
        addc (8|M0)              r10.0<1>:ud   r7.0<1;1,0>:ud    r9.0<0;1,0>:ud   {AccWrEn,Compacted,I@3}
        mul (8|M0)               r6.0<1>:f     -acc3.0<1;1,0>:f  r6.0<1;1,0>:f    {Compacted,F@2}
        sync.nop                             null                             {Compacted,F@2}
        send.slm (8|M0)          null     r110    r4:1    0x0            0x02000504           {$3} // wr:1+1, rd:0; store.slm.d32.a32
(W)     shl (1|M0)               r5.0<1>:d     r125.6<0;1,0>:d   2:w               {Compacted}
        mov (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r3.0<1>:ud    r192.0<1;1,0>:ud  0x10:ud              {AccWrEn,Compacted}
        sync.nop                             null                             {Compacted,F@1}
        send.slm (8|M0)          null     r109    r6:1    0x0            0x02000504           {$4} // wr:1+1, rd:0; store.slm.d32.a32
(W)     and (1|M0)               r2.3<1>:d     r5.0<0;1,0>:d     4:w               {Compacted,I@3}
        add (8|M0)               r12.1<2>:ud   r11.0<1;1,0>:ud   r8.0<1;1,0>:ud   {Compacted,I@3}
        mov (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,$3.src}
        mov (8|M0)               r12.0<2>:d    r10.0<1;1,0>:d                  
        add (8|M0)               r22.1<2>:ud   r4.0<1;1,0>:ud    r193.0<1;1,0>:ud {Compacted,I@2}
        mov (8|M0)               r22.0<2>:d    r3.0<1;1,0>:d                   
        sync.nop                             null                             {Compacted,$1.src}
        send.ugm (8|M0)          r14      r12     null:0  0x0            0x04804580           {A@3,$5} // wr:2+0, rd:8; load.ugm.d32x8.a64
        send.ugm (8|M0)          r24      r22     null:0  0x0            0x04804580           {A@1,$6} // wr:2+0, rd:8; load.ugm.d32x8.a64
        shr (8|M0)               acc0.0<1>:ud  r14.0<1;1,0>:ud   r2.3<0;1,0>:d    {$5.dst}
        shr (8|M0)               acc2.0<1>:ud  r15.0<1;1,0>:ud   r2.3<0;1,0>:d   
        shr (8|M0)               acc4.0<1>:ud  r16.0<1;1,0>:ud   r2.3<0;1,0>:d   
        shr (8|M0)               acc6.0<1>:ud  r17.0<1;1,0>:ud   r2.3<0;1,0>:d   
        shr (8|M0)               r4.0<1>:ud    r24.0<1;1,0>:ud   r125.7<0;1,0>:d  {$6.dst}
        shr (8|M0)               r3.0<1>:ud    r25.0<1;1,0>:ud   r125.7<0;1,0>:d 
        shr (8|M0)               r22.0<1>:ud   r26.0<1;1,0>:ud   r125.7<0;1,0>:d 
        shr (8|M0)               r5.0<1>:ud    r27.0<1;1,0>:ud   r125.7<0;1,0>:d 
        shr (8|M0)               r23.0<1>:ud   r28.0<1;1,0>:ud   r125.7<0;1,0>:d 
        shl (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     4:w               {Compacted,I@5}
        shl (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     4:w               {Compacted,I@5}
        shl (8|M0)               r22.0<1>:d    r22.0<1;1,0>:d    4:w               {Compacted,I@5}
        shl (8|M0)               r5.0<1>:d     r5.0<1;1,0>:d     4:w               {Compacted,I@5}
        shr (8|M0)               r32.0<1>:ud   r29.0<1;1,0>:ud   r125.7<0;1,0>:d 
        and (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     269488144:d               {I@5}
        and (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     269488144:d               {I@5}
        and (8|M0)               r22.0<1>:d    r22.0<1;1,0>:d    269488144:d               {I@5}
        shl (8|M0)               r23.0<1>:d    r23.0<1;1,0>:d    4:w               {Compacted}
        and (8|M0)               r5.0<1>:d     r5.0<1;1,0>:d     269488144:d               {I@6}
        bfn.0xF8 (8|M0)          r4.0<1>:ud    acc0.0<1;0>:ud    r125.4<0;0>:ud    r4.0<1>:ud       {I@5} // s0&s1|s2
        bfn.0xF8 (8|M0)          r14.0<1>:ud   acc2.0<1;0>:ud    r125.4<0;0>:ud    r3.0<1>:ud       {I@5} // s0&s1|s2
        bfn.0xF8 (8|M0)          r15.0<1>:ud   acc4.0<1;0>:ud    r125.4<0;0>:ud    r22.0<1>:ud      {I@5} // s0&s1|s2
        shl (8|M0)               r32.0<1>:d    r32.0<1;1,0>:d    4:w               {Compacted}
        shr (8|M0)               acc0.0<1>:ud  r18.0<1;1,0>:ud   r2.3<0;1,0>:d   
        mov (8|M0)               r3.0<4>:ub    r4.3<4;1,0>:ub                   {I@5}
        mov (8|M0)               r7.0<4>:ub    r14.1<4;1,0>:ub                  {I@5}
        shr (8|M0)               r33.0<1>:ud   r30.0<1;1,0>:ud   r125.7<0;1,0>:d 
        and (8|M0)               r23.0<1>:d    r23.0<1;1,0>:d    269488144:d              
        bfn.0xF8 (8|M0)          r16.0<1>:ud   acc6.0<1;0>:ud    r125.4<0;0>:ud    r5.0<1>:ud       // s0&s1|s2
        mov (8|M0)               r6.0<4>:ub    r4.2<4;1,0>:ub                   {$4.src}
        mov (8|M0)               r5.0<2>:hf    r3.0<4;1,0>:ub                   {A@2}
        mov (8|M0)               r8.0<2>:hf    r7.0<4;1,0>:ub                  
        mov (8|M0)               r3.0<4>:ub    r15.1<4;1,0>:ub                  {F@2}
        shr (8|M0)               acc2.0<1>:ud  r19.0<1;1,0>:ud   r2.3<0;1,0>:d   
        and (8|M0)               r32.0<1>:d    r32.0<1;1,0>:d    269488144:d              
        shr (8|M0)               acc4.0<1>:ud  r21.0<1;1,0>:ud   r2.3<0;1,0>:d   
        mov (8|M0)               r26.0<2>:hf   r14.0<4;1,0>:ub                 
        shl (8|M0)               r33.0<1>:d    r33.0<1;1,0>:d    4:w               {Compacted}
        bfn.0xF8 (8|M0)          r17.0<1>:ud   acc0.0<1;0>:ud    r125.4<0;0>:ud    r23.0<1>:ud      // s0&s1|s2
        mov (8|M0)               r25.0<2>:hf   r6.0<4;1,0>:ub                   {I@7}
        mov (8|M0)               r24.0<2>:hf   r4.0<4;1,0>:ub                  
        mov (8|M0)               r9.0<4>:ub    r14.2<4;1,0>:ub                 
        mov (8|M0)               r21.0<4>:ub   r4.1<4;1,0>:ub                  
        mov (8|M0)               r26.1<2>:uw   r8.0<2;1,0>:uw                   {A@3}
        mov (8|M0)               r10.0<4>:ub   r14.3<4;1,0>:ub                 
        mov (8|M0)               r6.0<4>:ub    r15.3<4;1,0>:ub                  {F@2}
        shr (8|M0)               r34.0<1>:ud   r31.0<1;1,0>:ud   r125.7<0;1,0>:d 
        mov (8|M0)               r4.0<2>:hf    r3.0<4;1,0>:ub                   {I@5}
        mov (8|M0)               r8.0<4>:ub    r16.1<4;1,0>:ub                 
        mov (8|M0)               r3.0<4>:ub    r16.3<4;1,0>:ub                  {F@1}
        bfn.0xF8 (8|M0)          r18.0<1>:ud   acc2.0<1;0>:ud    r125.4<0;0>:ud    r32.0<1>:ud      // s0&s1|s2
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
        bfn.0xF8 (8|M0)          r19.0<1>:ud   acc0.0<1;0>:ud    r125.4<0;0>:ud    r33.0<1>:ud      // s0&s1|s2
        mov (8|M0)               r29.0<2>:hf   r5.0<4;1,0>:ub                  
        mov (8|M0)               r30.0<2>:hf   r16.0<4;1,0>:ub                 
        mov (8|M0)               r29.1<2>:uw   r7.0<2;1,0>:uw                   {F@2}
        and (8|M0)               r34.0<1>:d    r34.0<1;1,0>:d    269488144:d              
        mov (8|M0)               r31.0<2>:hf   r10.0<4;1,0>:ub                  {I@6}
        mov (8|M0)               r5.0<4>:ub    r17.1<4;1,0>:ub                 
        mov (8|M0)               r30.1<2>:uw   r9.0<2;1,0>:uw                   {F@2}
        mov (8|M0)               r7.0<4>:ub    r17.2<4;1,0>:ub                 
        mov (8|M0)               r31.1<2>:uw   r4.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r9.0<2>:hf    r8.0<4;1,0>:ub                   {A@3}
        mov (8|M0)               r4.0<2>:hf    r3.0<4;1,0>:ub                   {I@1}
        mov (8|M0)               r3.0<4>:ub    r19.3<4;1,0>:ub                  {F@1}
        bfn.0xF8 (8|M0)          r20.0<1>:ud   acc4.0<1;0>:ud    r125.4<0;0>:ud    r34.0<1>:ud      // s0&s1|s2
        mov (8|M0)               r6.0<2>:hf    r5.0<4;1,0>:ub                  
        mov (8|M0)               r33.0<2>:hf   r7.0<4;1,0>:ub                  
        mov (8|M0)               r34.0<2>:hf   r18.0<4;1,0>:ub                  {I@1}
        mov (8|M0)               r5.0<4>:ub    r18.3<4;1,0>:ub                  {F@3}
        mov (8|M0)               r33.1<2>:uw   r9.0<2;1,0>:uw                   {F@2}
        mov (8|M0)               r34.1<2>:uw   r4.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r9.0<4>:ub    r19.2<4;1,0>:ub                 
        mov (8|M0)               r4.0<2>:hf    r3.0<4;1,0>:ub                   {I@2}
        mov (8|M0)               r35.0<2>:hf   r21.0<4;1,0>:ub                 
        mov (8|M0)               r32.0<2>:hf   r17.0<4;1,0>:ub                 
(W)     shl (1|M0)               r2.3<1>:d     r125.6<0;1,0>:d   4:w              
        mov (8|M0)               r10.0<4>:ub   r18.2<4;1,0>:ub                 
        mov (8|M0)               r32.1<2>:uw   r6.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r6.0<2>:hf    r5.0<4;1,0>:ub                   {I@1}
        mov (8|M0)               r37.0<2>:hf   r9.0<4;1,0>:ub                  
        mov (8|M0)               r5.0<4>:ub    r20.1<4;1,0>:ub                  {F@2}
        mov (8|M0)               r37.1<2>:uw   r4.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r24.1<2>:uw   r35.0<2;1,0>:uw                 
        addc (8|M0)              r4.0<1>:ud    r105.0<1;1,0>:ud  r2.3<0;1,0>:ud   {AccWrEn,Compacted}
        mov (8|M0)               r35.0<2>:hf   r10.0<4;1,0>:ub                  {I@2}
        mov (8|M0)               r35.1<2>:uw   r6.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r7.0<4>:ub    r19.1<4;1,0>:ub                 
        mov (8|M0)               r6.0<2>:hf    r5.0<4;1,0>:ub                   {I@2}
        add (8|M0)               r5.0<1>:ud    acc0.0<1;1,0>:ud  r106.0<1;1,0>:ud {F@1}
        mov (8|M0)               r38.0<2>:hf   r20.0<4;1,0>:ub                 
        mov (8|M0)               r36.0<2>:hf   r19.0<4;1,0>:ub                 
        mov (8|M0)               r8.0<2>:hf    r7.0<4;1,0>:ub                   {I@2}
        mov (8|M0)               r38.1<2>:uw   r6.0<2;1,0>:uw                   {F@3}
        mov (8|M0)               r7.0<4>:ub    r20.3<4;1,0>:ub                  {F@1}
        shl (8|M0)               r6.0<1>:d     r4.0<1;1,0>:d     2:w               {Compacted}
        shl (8|M0)               r5.0<1>:d     r5.0<1;1,0>:d     2:w               {Compacted,I@4}
        shr (8|M0)               r4.0<1>:ud    r4.0<1;1,0>:ud    30:w              
        mov (8|M0)               r10.0<4>:ub   r20.2<4;1,0>:ub                 
        mov (8|M0)               r36.1<2>:uw   r8.0<2;1,0>:uw                  
        mov (8|M0)               r8.0<2>:hf    r7.0<4;1,0>:ub                   {A@1}
        addc (8|M0)              r7.0<1>:ud    r104.3<0;1,0>:ud  r6.0<1;1,0>:ud   {AccWrEn,Compacted,F@1}
        or (8|M0)                r5.0<1>:d     r5.0<1;1,0>:d     r4.0<1;1,0>:d    {Compacted}
        mov (8|M0)               r39.0<2>:hf   r10.0<4;1,0>:ub                 
        mov (8|M0)               r27.1<2>:uw   r11.0<2;1,0>:uw                 
        mov (8|M0)               r39.1<2>:uw   r8.0<2;1,0>:uw                   {F@1}
(W)     mov (1|M0)               r9.0<1>:ud    r104.6<0;1,0>:ud                
        add3 (8|M0)              r8.0<1>:ud    acc0.0<1;0>:ud    r104.4<0;0>:ud    r5.0<1>:ud       {I@4}
(W)     mov (1|M0)               r10.0<2>:f    r7.0<0;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r3.0<1>:ud    r104.7<0;1,0>:ud                
(W)     mov (1|M0)               r2.4<2>:d     r7.1<0;1,0>:d                   
(W)     send.slm (1|M0)          null     r9      r24:8   0x0            0x0200E704           {A@4,$7} // wr:1+8, rd:0; store.slm.d64x32t.a32
(W)     mov (1|M0)               r10.1<2>:d    r8.0<0;1,0>:d                    {I@3}
(W)     mov (1|M0)               r2.5<2>:d     r8.1<0;1,0>:d                   
(W)     send.slm (1|M0)          null     r3      r32:8   0x0            0x0200E704           {A@4,$8} // wr:1+8, rd:0; store.slm.d64x32t.a32
(W)     mov (1|M0)               r4.0<2>:d     r7.2<0;1,0>:d                   
(W)     mov (1|M0)               r4.1<2>:d     r8.2<0;1,0>:d                   
        sync.nop                             null                             {Compacted,$7.src}
(W)     mov (2|M0)               r9.0<1>:f     r10.0<1;1,0>:f                   {Compacted,A@1}
        sync.nop                             null                             {Compacted,$8.src}
(W)     mov (2|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@3}
(W)     mov (1|M0)               r6.0<2>:d     r7.4<0;1,0>:d                   
(W)     mov (1|M0)               r6.1<2>:d     r8.4<0;1,0>:d                   
(W)     mov (1|M0)               r2.5<2>:d     r8.3<0;1,0>:d                   
        sync.nop                             null                             {Compacted,F@1}
(W)     send.ugm (1|M0)          r11      r9      null:0  0x0            0x0220D580           {$9} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (1|M0)               r2.4<2>:d     r7.3<0;1,0>:d                   
(W)     send.ugm (1|M0)          r13      r3      null:0  0x0            0x0220D580           {A@5,$10} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (2|M0)               r5.0<1>:f     r4.0<1;1,0>:f                    {Compacted}
(W)     mov (2|M0)               r4.0<1>:f     r6.0<1;1,0>:f                    {Compacted,A@3}
(W)     mov (1|M0)               r6.0<1>:f     r111.0<0;1,0>:f                  {Compacted}
        sync.nop                             null                             {Compacted,$10.src}
(W)     mov (2|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     mov (1|M0)               r2.5<2>:d     r8.6<0;1,0>:d                   
(W)     send.ugm (1|M0)          r31      r5      null:0  0x0            0x0220D580           {A@3,$11} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (1|M0)               r5.1<2>:d     r8.5<0;1,0>:d                    {$11.src}
(W)     mov (1|M0)               r5.0<2>:d     r7.5<0;1,0>:d                   
        sync.nop                             null                             {Compacted,$9.src}
(W)     send.ugm (1|M0)          r9       r3      null:0  0x0            0x0220D580           {A@4,$12} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (1|M0)               r2.4<2>:d     r7.6<0;1,0>:d                   
        sync.nop                             null                             {Compacted,$12.src}
(W)     mov (2|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
        mov (8|M0)               r15.0<1>:f    r11.0<1;1,0>:f                   {Compacted,$9.dst}
        mov (8|M0)               r23.0<1>:f    r12.0<1;1,0>:f                   {Compacted}
(W)     send.ugm (1|M0)          r11      r4      null:0  0x0            0x0220D580           {A@1,$13} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (1|M0)               r4.1<2>:d     r8.7<0;1,0>:d                    {$13.src}
(W)     mov (1|M0)               r4.0<2>:d     r7.7<0;1,0>:d                   
        mov (8|M0)               r16.0<1>:f    r13.0<1;1,0>:f                   {Compacted,$10.dst}
(W)     mov (2|M0)               r13.0<1>:f    r5.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r24.0<1>:f    r14.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r17.0<1>:f    r31.0<1;1,0>:f                   {Compacted,$11.dst}
(W)     mov (2|M0)               r5.0<1>:f     r4.0<1;1,0>:f                    {Compacted,A@1}
        mov (8|M0)               r25.0<1>:f    r32.0<1;1,0>:f                   {Compacted}
(W)     send.ugm (1|M0)          r31      r13     null:0  0x0            0x0220D580           {A@1,$14} // wr:1+0, rd:2; load.ugm.d32x16t.a64
        mov (8|M0)               r18.0<1>:f    r9.0<1;1,0>:f                    {Compacted,$12.dst}
        mov (8|M0)               r26.0<1>:f    r10.0<1;1,0>:f                   {Compacted}
(W)     send.ugm (1|M0)          r9       r3      null:0  0x0            0x0220D580           {A@1,$15} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (8|M0)               r3.0<1>:f     7.826805e-03:f                               {$15.src}
(W)     mov (1|M0)               r13.0<1>:ud   r111.1<0;1,0>:ud                 {$14.src}
        mov (8|M0)               r33.0<1>:d    r3.2<0;1,0>:d                    {F@1}
        mov (8|M0)               r34.0<1>:d    r3.3<0;1,0>:d                   
        mov (8|M0)               r35.0<1>:d    r3.4<0;1,0>:d                   
        mov (8|M0)               r36.0<1>:d    r3.5<0;1,0>:d                   
        mov (8|M0)               r37.0<1>:d    r3.6<0;1,0>:d                   
        mov (8|M0)               r38.0<1>:d    r3.7<0;1,0>:d                   
        mov (8|M0)               r4.0<1>:f     r3.0<0;1,0>:f                    {Compacted}
        mov (8|M0)               r7.0<1>:d     r3.3<0;1,0>:d                   
        mov (8|M0)               r8.0<1>:d     r3.4<0;1,0>:d                   
        mov (8|M0)               r19.0<1>:f    r11.0<1;1,0>:f                   {Compacted,$13.dst}
        mov (8|M0)               r27.0<1>:f    r12.0<1;1,0>:f                   {Compacted}
(W)     send.ugm (1|M0)          r11      r5      null:0  0x0            0x0220D580           {A@1,$0} // wr:1+0, rd:2; load.ugm.d32x16t.a64
        mov (8|M0)               r5.0<1>:d     r3.1<0;1,0>:d                    {$0.src}
        mov (8|M0)               r20.0<1>:f    r31.0<1;1,0>:f                   {Compacted,$14.dst}
        mov (8|M0)               r28.0<1>:f    r32.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r31.0<1>:f    r3.0<0;1,0>:f                    {Compacted}
        mov (8|M0)               r32.0<1>:d    r3.1<0;1,0>:d                    {F@2}
        mov (8|M0)               r21.0<1>:f    r9.0<1;1,0>:f                    {Compacted,$15.dst}
        mov (8|M0)               r29.0<1>:f    r10.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r9.0<1>:d     r3.5<0;1,0>:d                    {F@2}
        mov (8|M0)               r10.0<1>:d    r3.6<0;1,0>:d                    {F@1}
        mov (8|M0)               r22.0<1>:f    r11.0<1;1,0>:f                   {Compacted,$0.dst}
        mov (8|M0)               r30.0<1>:f    r12.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r11.0<1>:d    r3.7<0;1,0>:d                    {F@2}
        sync.nop                             null                             {Compacted,I@4}
        dpas.8x8 (8|M0)          r39:f         null:f            r31:hf            r15.0:hf         {$2}
(W)     send.slm (1|M0)          null     r6      r15:8   0x0            0x0200E704           {$3} // wr:1+8, rd:0; store.slm.d64x32t.a32
        mov (8|M0)               r6.0<1>:d     r3.2<0;1,0>:d                    {$3.src}
        sync.nop                             null                             {Compacted,F@1}
(W)     send.slm (1|M0)          null     r13     r23:8   0x0            0x0200E704           {$4} // wr:1+8, rd:0; store.slm.d64x32t.a32
        sync.nop                             null                             {Compacted,I@1}
        dpas.8x8 (8|M0)          r39:f         r39:f             r4:hf             r23.0:hf         {$2}
(f1.1)  sel (8|M0)               acc0.0<1>:f   r40.0<1;1,0>:f    r39.0<1;1,0>:f   {$2.dst}
(W)     mov (1|M0)               f1.1<1>:uw    r205.14<0;1,0>:uw                {F@1}
(f1.1)  sel (8|M0)               acc0.0<1>:f   r41.0<1;1,0>:f    acc0.0<1;1,0>:f 
(W)     mov (1|M0)               f1.1<1>:uw    r205.13<0;1,0>:uw                {F@1}
(f1.1)  sel (8|M0)               acc0.0<1>:f   r42.0<1;1,0>:f    acc0.0<1;1,0>:f 
(W)     mov (1|M0)               f1.1<1>:uw    r205.12<0;1,0>:uw                {F@1}
(f1.1)  sel (8|M0)               acc0.0<1>:f   r43.0<1;1,0>:f    acc0.0<1;1,0>:f 
(f1.0)  sel (8|M0)               acc0.0<1>:f   r44.0<1;1,0>:f    acc0.0<1;1,0>:f 
(f0.1)  sel (8|M0)               acc0.0<1>:f   r45.0<1;1,0>:f    acc0.0<1;1,0>:f 
(f0.0)  sel (8|M0)               r3.0<1>:f     r46.0<1;1,0>:f    acc0.0<1;1,0>:f 
        send.slm (8|M0)          null     r112    r3:1    0x0            0x02000504           {A@1,$5} // wr:1+1, rd:0; store.slm.d32.a32
(W)     send.slm (1|M0)          r4       r103    null:0  0x0            0x0210001F           {$6} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r5.2<1>:f     0.0:f                               {Compacted}
(W)     mov (2|M0)               r5.10<1>:ub   r103.11<0;1,0>:ub                {F@1}
(W)     mov (8|M0)               null<1>:ud    r4.0<1;1,0>:ud                   {$6.dst}
(W)     send.gtwy (1|M0)         null     r5      null:0  0x0            0x02000004           {A@2,$7} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     mov (1|M0)               r8.0<1>:ud    r111.5<0;1,0>:ud                
(W)     mov (1|M0)               r3.0<1>:ud    r111.6<0;1,0>:ud                 {$5.src}
(W)     mov (1|M0)               r6.0<1>:ud    r111.4<0;1,0>:ud                
(W)     mov (1|M0)               r5.0<1>:ud    r111.7<0;1,0>:ud                 {$7.src}
        send.slm (8|M0)          r42      r114    null:0  0x0            0x02100500           {$8} // wr:1+0, rd:1; load.slm.d32.a32
(W)     add (1|M0)               r17.0<1>:ud   r8.0<0;1,0>:ud    0x80:uw              {I@4}
        sync.nop                             null                             {Compacted,$4.src}
(W)     send.slm (1|M0)          r26      r3      null:0  0x0            0x0240E500           {A@4,$9} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     add (1|M0)               r4.0<1>:ud    r3.0<0;1,0>:ud    0x80:uw             
(W)     add (1|M0)               r7.0<1>:ud    r6.0<0;1,0>:ud    0x80:uw              {I@4}
(W)     send.slm (1|M0)          r18      r6      null:0  0x0            0x0240E500           {$10} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     send.slm (1|M0)          r13      r17     null:0  0x0            0x0240E500           {A@3,$11} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     mov (1|M0)               r17.0<1>:ud   r111.3<0;1,0>:ud                 {$11.src}
(W)     send.slm (1|M0)          r30      r4      null:0  0x0            0x0240E500           {A@3,$12} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     send.slm (1|M0)          r22      r7      null:0  0x0            0x0240E500           {A@2,$13} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     mov (1|M0)               r4.0<1>:ud    r113.1<0;1,0>:ud                 {$12.src}
(W)     send.slm (1|M0)          r34      r5      null:0  0x0            0x0240E500           {$14} // wr:1+0, rd:4; load.slm.d32x32t.a32
        sync.nop                             null                             {Compacted,$9.src}
(W)     add (1|M0)               r3.0<1>:ud    r17.0<0;1,0>:ud   0x80:uw              {I@2}
(W)     send.slm (1|M0)          r44      r17     null:0  0x0            0x0240E500           {$15} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     add (1|M0)               r6.0<1>:ud    r5.0<0;1,0>:ud    0x80:uw              {$10.src}
        sync.nop                             null                             {Compacted,$14.src}
(W)     add (1|M0)               r5.0<1>:ud    r4.0<0;1,0>:ud    0x80:uw              {I@3}
(W)     send.slm (1|M0)          r9       r8      null:0  0x0            0x0240E500           {$0} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     send.slm (1|M0)          r48      r3      null:0  0x0            0x0240E500           {A@3,$2} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     send.slm (1|M0)          r52      r4      null:0  0x0            0x0240E500           {$3} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     send.slm (1|M0)          r38      r6      null:0  0x0            0x0240E500           {A@2,$5} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     send.slm (1|M0)          r56      r5      null:0  0x0            0x0240E500           {A@1,$6} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     mov (1|M0)               r5.0<1>:ud    r113.3<0;1,0>:ud                 {$6.src}
        sync.nop                             null                             {Compacted,$13.src}
        send.slm (8|M0)          r7       r115    null:0  0x0            0x02100500           {$1} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$0.src}
        send.slm (8|M0)          r8       r117    null:0  0x0            0x02100500           {$4} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r43      r116    null:0  0x0            0x02100500           {$7} // wr:1+0, rd:1; load.slm.d32.a32
(W)     add (1|M0)               r79.0<1>:ud   r5.0<0;1,0>:ud    0x80:uw              {I@1}
(W)     send.slm (1|M0)          r71      r5      null:0  0x0            0x0240E500           {$8} // wr:1+0, rd:4; load.slm.d32x32t.a32
        sync.allwr                           ($2,$13,$15)                
        dpas.8x8 (8|M0)          r60:f         null:f            r44:hf            r18.0:hf         {$10}
(W)     send.slm (1|M0)          r75      r79     null:0  0x0            0x0240E500           {A@1,$13} // wr:1+0, rd:4; load.slm.d32x32t.a32
        sync.nop                             null                             {Compacted,$1.dst}
        add (8|M0)               r7.0<1>:f     r7.0<1;1,0>:f     r42.0<1;1,0>:f   {Compacted,$8.dst}
        sync.allwr                           ($0,$3,$6,$8,$10,$11,$13)                
        dpas.8x8 (8|M0)          r80:f         null:f            r71:hf            r18.0:hf         {Atomic}
        dpas.8x8 (8|M0)          r60:f         r60:f             r52:hf            r9.0:hf          {$0}
        sync.allwr                           ($9,$12)                
        dpas.8x8 (8|M0)          r60:f         r60:f             r44:hf            r26.0:hf         {$0}
        sync.allwr                           ($0,$5)                
        dpas.8x8 (8|M0)          r60:f         r60:f             r52:hf            r34.0:hf         {$14}
        sync.nop                             null                             {Compacted,$14.dst}
        mad (8|M0)               acc0.0<1>:f   r184.0<1;0>:f     r8.0<1;0>:f       r60.0<1>:f       {Compacted,$4.dst}
        mad (8|M0)               acc1.0<1>:f   r185.0<1;0>:f     r8.0<1;0>:f       r61.0<1>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   r186.0<1;0>:f     r8.0<1;0>:f       r62.0<1>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r187.0<1;0>:f     r8.0<1;0>:f       r63.0<1>:f       {Compacted}
        mad (8|M0)               acc4.0<1>:f   r188.0<1;0>:f     r8.0<1;0>:f       r64.0<1>:f       {Compacted}
        mad (8|M0)               acc5.0<1>:f   r189.0<1;0>:f     r8.0<1;0>:f       r65.0<1>:f       {Compacted}
        mad (8|M0)               acc6.0<1>:f   r190.0<1;0>:f     r8.0<1;0>:f       r66.0<1>:f       {Compacted}
        mad (8|M0)               acc7.0<1>:f   r191.0<1;0>:f     r8.0<1;0>:f       r67.0<1>:f       {Compacted}
        sync.nop                             null                             {Compacted,$7.dst}
        mad (8|M0)               r184.0<1>:f   acc0.0<1;0>:f     r43.0<1;0>:f      r7.0<0>:f        {Compacted,F@7}
        mad (8|M0)               r185.0<1>:f   acc1.0<1;0>:f     r43.0<1;0>:f      r7.1<0>:f        {Compacted}
        mad (8|M0)               r186.0<1>:f   acc2.0<1;0>:f     r43.0<1;0>:f      r7.2<0>:f        {Compacted}
        mad (8|M0)               r187.0<1>:f   acc3.0<1;0>:f     r43.0<1;0>:f      r7.3<0>:f        {Compacted}
        mad (8|M0)               r188.0<1>:f   acc4.0<1;0>:f     r43.0<1;0>:f      r7.4<0>:f        {Compacted}
        mad (8|M0)               r189.0<1>:f   acc5.0<1;0>:f     r43.0<1;0>:f      r7.5<0>:f        {Compacted}
        mad (8|M0)               r190.0<1>:f   acc6.0<1;0>:f     r43.0<1;0>:f      r7.6<0>:f        {Compacted}
        mad (8|M0)               r191.0<1>:f   acc7.0<1;0>:f     r43.0<1;0>:f      r7.7<0>:f        {Compacted}
(W)     mov (1|M0)               r6.0<1>:ud    r113.4<0;1,0>:ud                
        send.slm (8|M0)          r3       r119    null:0  0x0            0x02100500           {$15} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r42      r118    null:0  0x0            0x02100500           {$0} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r4       r122    null:0  0x0            0x02100500           {$2} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r68      r121    null:0  0x0            0x02100500           {$3} // wr:1+0, rd:1; load.slm.d32.a32
(W)     add (1|M0)               r17.0<1>:ud   r6.0<0;1,0>:ud    0x80:uw              {I@1}
(W)     send.slm (1|M0)          r60      r6      null:0  0x0            0x0240E500           {$4} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     send.slm (1|M0)          r64      r17     null:0  0x0            0x0240E500           {A@1,$5} // wr:1+0, rd:4; load.slm.d32x32t.a32
        sync.nop                             null                             {Compacted,$5.dst}
        dpas.8x8 (8|M0)          r80:f         r80:f             r60:hf            r9.0:hf          {$4}
(W)     mov (1|M0)               r9.0<1>:ud    r113.5<0;1,0>:ud                 {$4.src}
(W)     mov (1|M0)               r11.0<1>:ud   r113.7<0;1,0>:ud                
(W)     add (1|M0)               r10.0<1>:ud   r9.0<0;1,0>:ud    0x80:uw              {I@2}
(W)     send.slm (1|M0)          r18      r9      null:0  0x0            0x0240E500           {$6} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     add (1|M0)               r12.0<1>:ud   r11.0<0;1,0>:ud   0x80:uw              {I@2}
(W)     send.slm (1|M0)          r22      r10     null:0  0x0            0x0240E500           {A@2,$7} // wr:1+0, rd:4; load.slm.d32x32t.a32
        sync.nop                             null                             {Compacted,$3.dst}
        sync.nop                             null                             {Compacted,$7.src}
        add (8|M0)               r10.0<1>:f    r4.0<1;1,0>:f     r68.0<1;1,0>:f   {Compacted,$2.dst}
        sync.allwr                           ($4,$6,$7)                
        dpas.8x8 (8|M0)          r80:f         r80:f             r71:hf            r26.0:hf         {Atomic}
        dpas.8x8 (8|M0)          r95:f         null:f            r71:hf            r18.0:hf         {$4}
        dpas.8x8 (8|M0)          r80:f         r80:f             r60:hf            r34.0:hf         {$4}
        sync.nop                             null                             {Compacted,$4.src}
(W)     send.slm (1|M0)          r34      r11     null:0  0x0            0x0240E500           {$8} // wr:1+0, rd:4; load.slm.d32x32t.a32
        sync.nop                             null                             {Compacted,I@1}
(W)     send.slm (1|M0)          r38      r12     null:0  0x0            0x0240E500           {$9} // wr:1+0, rd:4; load.slm.d32x32t.a32
        sync.nop                             null                             {Compacted,$4.dst}
        mad (8|M0)               acc0.0<1>:f   r176.0<1;0>:f     r3.0<1;0>:f       r80.0<1>:f       {Compacted,$15.dst}
        mad (8|M0)               acc1.0<1>:f   r177.0<1;0>:f     r3.0<1;0>:f       r81.0<1>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   r178.0<1;0>:f     r3.0<1;0>:f       r82.0<1>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r179.0<1;0>:f     r3.0<1;0>:f       r83.0<1>:f       {Compacted}
        mad (8|M0)               acc4.0<1>:f   r180.0<1;0>:f     r3.0<1;0>:f       r84.0<1>:f       {Compacted}
        mad (8|M0)               acc5.0<1>:f   r181.0<1;0>:f     r3.0<1;0>:f       r85.0<1>:f       {Compacted}
        mad (8|M0)               acc6.0<1>:f   r182.0<1;0>:f     r3.0<1;0>:f       r86.0<1>:f       {Compacted}
        mad (8|M0)               acc7.0<1>:f   r183.0<1;0>:f     r3.0<1;0>:f       r87.0<1>:f       {Compacted}
        mad (8|M0)               r176.0<1>:f   acc0.0<1;0>:f     r42.0<1;0>:f      r7.0<0>:f        {Compacted,$0.dst}
        mad (8|M0)               r177.0<1>:f   acc1.0<1;0>:f     r42.0<1;0>:f      r7.1<0>:f        {Compacted}
        mad (8|M0)               r178.0<1>:f   acc2.0<1;0>:f     r42.0<1;0>:f      r7.2<0>:f        {Compacted}
        mad (8|M0)               r179.0<1>:f   acc3.0<1;0>:f     r42.0<1;0>:f      r7.3<0>:f        {Compacted}
        mad (8|M0)               r180.0<1>:f   acc4.0<1;0>:f     r42.0<1;0>:f      r7.4<0>:f        {Compacted}
        mad (8|M0)               r181.0<1>:f   acc5.0<1;0>:f     r42.0<1;0>:f      r7.5<0>:f        {Compacted}
        mad (8|M0)               r182.0<1>:f   acc6.0<1;0>:f     r42.0<1;0>:f      r7.6<0>:f        {Compacted}
        mad (8|M0)               r183.0<1>:f   acc7.0<1;0>:f     r42.0<1;0>:f      r7.7<0>:f        {Compacted}
(W)     mov (1|M0)               r5.0<1>:ud    r113.6<0;1,0>:ud                
        sync.nop                             null                             {Compacted,F@7}
        dpas.8x8 (8|M0)          r87:f         null:f            r44:hf            r18.0:hf         {$10}
(W)     mov (1|M0)               r7.0<1>:f     r120.0<0;1,0>:f                  {Compacted}
(W)     add (1|M0)               r6.0<1>:ud    r5.0<0;1,0>:ud    0x80:uw              {I@1}
(W)     send.slm (1|M0)          r26      r5      null:0  0x0            0x0240E500           {$11} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     add (1|M0)               r9.0<1>:ud    r7.0<0;1,0>:ud    0x80:uw              {F@1}
(W)     send.slm (1|M0)          r79      r7      null:0  0x0            0x0240E500           {$12} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     send.slm (1|M0)          r30      r6      null:0  0x0            0x0240E500           {A@2,$13} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     send.slm (1|M0)          r83      r9      null:0  0x0            0x0240E500           {A@1,$14} // wr:1+0, rd:4; load.slm.d32x32t.a32
        sync.allwr                           ($10,$11,$13)                
        dpas.8x8 (8|M0)          r87:f         r87:f             r52:hf            r26.0:hf         {Atomic}
        dpas.8x8 (8|M0)          r95:f         r95:f             r60:hf            r26.0:hf         {$10}
        sync.allwr                           ($8,$9,$10)                
        dpas.8x8 (8|M0)          r87:f         r87:f             r44:hf            r34.0:hf         {Atomic}
        dpas.8x8 (8|M0)          r95:f         r95:f             r71:hf            r34.0:hf         {$8}
        sync.allwr                           ($8,$12,$14)                
        dpas.8x8 (8|M0)          r87:f         r87:f             r52:hf            r79.0:hf         {Atomic}
        dpas.8x8 (8|M0)          r95:f         r95:f             r60:hf            r79.0:hf         {$12}
        mad (8|M0)               acc0.0<1>:f   r168.0<1;0>:f     r8.0<1;0>:f       r87.0<1>:f       {Compacted,$12.dst}
        mad (8|M0)               acc1.0<1>:f   r169.0<1;0>:f     r8.0<1;0>:f       r88.0<1>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   r170.0<1;0>:f     r8.0<1;0>:f       r89.0<1>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r171.0<1;0>:f     r8.0<1;0>:f       r90.0<1>:f       {Compacted}
        mad (8|M0)               acc4.0<1>:f   r172.0<1;0>:f     r8.0<1;0>:f       r91.0<1>:f       {Compacted}
        mad (8|M0)               acc5.0<1>:f   r173.0<1;0>:f     r8.0<1;0>:f       r92.0<1>:f       {Compacted}
        mad (8|M0)               acc6.0<1>:f   r174.0<1;0>:f     r8.0<1;0>:f       r93.0<1>:f       {Compacted}
        mad (8|M0)               acc7.0<1>:f   r175.0<1;0>:f     r8.0<1;0>:f       r94.0<1>:f       {Compacted}
        mad (8|M0)               r168.0<1>:f   acc0.0<1;0>:f     r43.0<1;0>:f      r10.0<0>:f       {Compacted}
        mad (8|M0)               r169.0<1>:f   acc1.0<1;0>:f     r43.0<1;0>:f      r10.1<0>:f       {Compacted}
        mad (8|M0)               r170.0<1>:f   acc2.0<1;0>:f     r43.0<1;0>:f      r10.2<0>:f       {Compacted}
        mad (8|M0)               r171.0<1>:f   acc3.0<1;0>:f     r43.0<1;0>:f      r10.3<0>:f       {Compacted}
        mad (8|M0)               r172.0<1>:f   acc4.0<1;0>:f     r43.0<1;0>:f      r10.4<0>:f       {Compacted}
        mad (8|M0)               r173.0<1>:f   acc5.0<1;0>:f     r43.0<1;0>:f      r10.5<0>:f       {Compacted}
        mad (8|M0)               r174.0<1>:f   acc6.0<1;0>:f     r43.0<1;0>:f      r10.6<0>:f       {Compacted}
        mad (8|M0)               r175.0<1>:f   acc7.0<1;0>:f     r43.0<1;0>:f      r10.7<0>:f       {Compacted}
(W)     mov (1|M0)               r14.0<1>:ud   r120.2<0;1,0>:ud                
        mad (8|M0)               acc0.0<1>:f   r160.0<1;0>:f     r3.0<1;0>:f       r95.0<1>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   r161.0<1;0>:f     r3.0<1;0>:f       r96.0<1>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   r162.0<1;0>:f     r3.0<1;0>:f       r97.0<1>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r163.0<1;0>:f     r3.0<1;0>:f       r98.0<1>:f       {Compacted}
        mad (8|M0)               acc4.0<1>:f   r164.0<1;0>:f     r3.0<1;0>:f       r99.0<1>:f       {Compacted}
        mad (8|M0)               acc5.0<1>:f   r165.0<1;0>:f     r3.0<1;0>:f       r100.0<1>:f      {Compacted}
        mad (8|M0)               acc6.0<1>:f   r166.0<1;0>:f     r3.0<1;0>:f       r101.0<1>:f      {Compacted}
        mad (8|M0)               acc7.0<1>:f   r167.0<1;0>:f     r3.0<1;0>:f       r102.0<1>:f      {Compacted}
(W)     add (1|M0)               r23.0<1>:ud   r14.0<0;1,0>:ud   0x80:uw              {I@1}
(W)     send.slm (1|M0)          r15      r14     null:0  0x0            0x0240E500           {$15} // wr:1+0, rd:4; load.slm.d32x32t.a32
        mad (8|M0)               r160.0<1>:f   acc0.0<1;0>:f     r42.0<1;0>:f      r10.0<0>:f       {Compacted}
        mad (8|M0)               r161.0<1>:f   acc1.0<1;0>:f     r42.0<1;0>:f      r10.1<0>:f       {Compacted}
        mad (8|M0)               r162.0<1>:f   acc2.0<1;0>:f     r42.0<1;0>:f      r10.2<0>:f       {Compacted}
        mad (8|M0)               r163.0<1>:f   acc3.0<1;0>:f     r42.0<1;0>:f      r10.3<0>:f       {Compacted}
        mad (8|M0)               r164.0<1>:f   acc4.0<1;0>:f     r42.0<1;0>:f      r10.4<0>:f       {Compacted}
        mad (8|M0)               r165.0<1>:f   acc5.0<1;0>:f     r42.0<1;0>:f      r10.5<0>:f       {Compacted}
        mad (8|M0)               r166.0<1>:f   acc6.0<1;0>:f     r42.0<1;0>:f      r10.6<0>:f       {Compacted}
        mad (8|M0)               r167.0<1>:f   acc7.0<1;0>:f     r42.0<1;0>:f      r10.7<0>:f       {Compacted}
(W)     mov (1|M0)               r5.0<1>:ud    r120.3<0;1,0>:ud                
(W)     mov (1|M0)               r9.0<1>:ud    r120.4<0;1,0>:ud                
        sync.nop                             null                             {Compacted,I@3}
(W)     send.slm (1|M0)          r19      r23     null:0  0x0            0x0240E500           {$0} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     mov (1|M0)               r4.0<1>:ud    r120.5<0;1,0>:ud                
        send.slm (8|M0)          r11      r124    null:0  0x0            0x02100500           {$2} // wr:1+0, rd:1; load.slm.d32.a32
(W)     add (1|M0)               r6.0<1>:ud    r5.0<0;1,0>:ud    0x80:uw              {I@3}
(W)     send.slm (1|M0)          r24      r5      null:0  0x0            0x0240E500           {$3} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     add (1|M0)               r7.0<1>:ud    r9.0<0;1,0>:ud    0x80:uw              {I@3}
(W)     send.slm (1|M0)          r32      r9      null:0  0x0            0x0240E500           {$4} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     add (1|M0)               r10.0<1>:ud   r4.0<0;1,0>:ud    0x80:uw              {A@3}
(W)     send.slm (1|M0)          r28      r6      null:0  0x0            0x0240E500           {A@3,$5} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     send.slm (1|M0)          r79      r4      null:0  0x0            0x0240E500           {$6} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     send.slm (1|M0)          r36      r7      null:0  0x0            0x0240E500           {A@2,$7} // wr:1+0, rd:4; load.slm.d32x32t.a32
        send.slm (8|M0)          r12      r123    null:0  0x0            0x02100500           {$8} // wr:1+0, rd:1; load.slm.d32.a32
(W)     send.slm (1|M0)          r83      r10     null:0  0x0            0x0240E500           {A@1,$9} // wr:1+0, rd:4; load.slm.d32x32t.a32
        send.slm (8|M0)          r13      r126    null:0  0x0            0x02100500           {$10} // wr:1+0, rd:1; load.slm.d32.a32
        sync.allwr                           ($0,$15)                
        dpas.8x8 (8|M0)          r87:f         null:f            r44:hf            r15.0:hf         {Atomic}
        dpas.8x8 (8|M0)          r95:f         null:f            r71:hf            r15.0:hf         {$15}
(W)     mov (1|M0)               r15.0<1>:ud   r120.7<0;1,0>:ud                 {$15.src}
        sync.nop                             null                             {Compacted,$3.src}
        send.slm (8|M0)          r5       r127    null:0  0x0            0x02100500           {$11} // wr:1+0, rd:1; load.slm.d32.a32
(W)     add (1|M0)               r16.0<1>:ud   r15.0<0;1,0>:ud   0x80:uw              {I@1}
        sync.nop                             null                             {Compacted,$8.dst}
        add (8|M0)               r11.0<1>:f    r11.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted,$2.dst}
        sync.allwr                           ($3,$5,$15)                
        dpas.8x8 (8|M0)          r87:f         r87:f             r52:hf            r24.0:hf         {Atomic}
        dpas.8x8 (8|M0)          r95:f         r95:f             r60:hf            r24.0:hf         {$3}
        sync.nop                             null                             {Compacted,$3.src}
(W)     send.slm (1|M0)          r24      r15     null:0  0x0            0x0240E500           {$12} // wr:1+0, rd:4; load.slm.d32x32t.a32
        sync.nop                             null                             {Compacted,I@1}
(W)     send.slm (1|M0)          r28      r16     null:0  0x0            0x0240E500           {$13} // wr:1+0, rd:4; load.slm.d32x32t.a32
        sync.allwr                           ($3,$4,$7)                
        dpas.8x8 (8|M0)          r87:f         r87:f             r44:hf            r32.0:hf         {Atomic}
        dpas.8x8 (8|M0)          r95:f         r95:f             r71:hf            r32.0:hf         {$4}
        sync.allwr                           ($4,$6,$9)                
        dpas.8x8 (8|M0)          r87:f         r87:f             r52:hf            r79.0:hf         {Atomic}
        dpas.8x8 (8|M0)          r95:f         r95:f             r60:hf            r79.0:hf         {$6}
        mad (8|M0)               acc0.0<1>:f   r152.0<1;0>:f     r8.0<1;0>:f       r87.0<1>:f       {Compacted,$6.dst}
        mad (8|M0)               acc1.0<1>:f   r153.0<1;0>:f     r8.0<1;0>:f       r88.0<1>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   r154.0<1;0>:f     r8.0<1;0>:f       r89.0<1>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r155.0<1;0>:f     r8.0<1;0>:f       r90.0<1>:f       {Compacted}
        mad (8|M0)               acc4.0<1>:f   r156.0<1;0>:f     r8.0<1;0>:f       r91.0<1>:f       {Compacted}
        mad (8|M0)               acc5.0<1>:f   r157.0<1;0>:f     r8.0<1;0>:f       r92.0<1>:f       {Compacted}
        mad (8|M0)               acc6.0<1>:f   r158.0<1;0>:f     r8.0<1;0>:f       r93.0<1>:f       {Compacted}
        mad (8|M0)               acc7.0<1>:f   r159.0<1;0>:f     r8.0<1;0>:f       r94.0<1>:f       {Compacted}
        mad (8|M0)               r152.0<1>:f   acc0.0<1;0>:f     r43.0<1;0>:f      r11.0<0>:f       {Compacted,F@7}
        mad (8|M0)               r153.0<1>:f   acc1.0<1;0>:f     r43.0<1;0>:f      r11.1<0>:f       {Compacted}
        mad (8|M0)               r154.0<1>:f   acc2.0<1;0>:f     r43.0<1;0>:f      r11.2<0>:f       {Compacted}
        mad (8|M0)               r155.0<1>:f   acc3.0<1;0>:f     r43.0<1;0>:f      r11.3<0>:f       {Compacted}
        mad (8|M0)               r156.0<1>:f   acc4.0<1;0>:f     r43.0<1;0>:f      r11.4<0>:f       {Compacted}
        mad (8|M0)               r157.0<1>:f   acc5.0<1;0>:f     r43.0<1;0>:f      r11.5<0>:f       {Compacted}
        mad (8|M0)               r158.0<1>:f   acc6.0<1;0>:f     r43.0<1;0>:f      r11.6<0>:f       {Compacted}
        mad (8|M0)               r159.0<1>:f   acc7.0<1;0>:f     r43.0<1;0>:f      r11.7<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r144.0<1;0>:f     r3.0<1;0>:f       r95.0<1>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   r145.0<1;0>:f     r3.0<1;0>:f       r96.0<1>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   r146.0<1;0>:f     r3.0<1;0>:f       r97.0<1>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r147.0<1;0>:f     r3.0<1;0>:f       r98.0<1>:f       {Compacted}
        mad (8|M0)               acc4.0<1>:f   r148.0<1;0>:f     r3.0<1;0>:f       r99.0<1>:f       {Compacted}
        mad (8|M0)               acc5.0<1>:f   r149.0<1;0>:f     r3.0<1;0>:f       r100.0<1>:f      {Compacted}
        mad (8|M0)               acc6.0<1>:f   r150.0<1;0>:f     r3.0<1;0>:f       r101.0<1>:f      {Compacted}
        mad (8|M0)               acc7.0<1>:f   r151.0<1;0>:f     r3.0<1;0>:f       r102.0<1>:f      {Compacted}
        mad (8|M0)               r144.0<1>:f   acc0.0<1;0>:f     r42.0<1;0>:f      r11.0<0>:f       {Compacted}
        mad (8|M0)               r145.0<1>:f   acc1.0<1;0>:f     r42.0<1;0>:f      r11.1<0>:f       {Compacted}
        mad (8|M0)               r146.0<1>:f   acc2.0<1;0>:f     r42.0<1;0>:f      r11.2<0>:f       {Compacted}
        mad (8|M0)               r147.0<1>:f   acc3.0<1;0>:f     r42.0<1;0>:f      r11.3<0>:f       {Compacted}
        mad (8|M0)               r148.0<1>:f   acc4.0<1;0>:f     r42.0<1;0>:f      r11.4<0>:f       {Compacted}
        mad (8|M0)               r149.0<1>:f   acc5.0<1;0>:f     r42.0<1;0>:f      r11.5<0>:f       {Compacted}
        mad (8|M0)               r150.0<1>:f   acc6.0<1;0>:f     r42.0<1;0>:f      r11.6<0>:f       {Compacted}
        mad (8|M0)               r151.0<1>:f   acc7.0<1;0>:f     r42.0<1;0>:f      r11.7<0>:f       {Compacted}
(W)     mov (1|M0)               r6.0<1>:f     r125.0<0;1,0>:f                  {Compacted}
        sync.nop                             null                             {Compacted,$13.dst}
        dpas.8x8 (8|M0)          r14:f         null:f            r44:hf            r24.0:hf         {$12}
(W)     mov (1|M0)               r7.0<1>:ud    r125.1<0;1,0>:ud                
(W)     mov (1|M0)               r10.0<1>:ud   r125.2<0;1,0>:ud                
        sync.nop                             null                             {Compacted,$11.dst}
        add (8|M0)               r12.0<1>:f    r5.0<1;1,0>:f     r13.0<1;1,0>:f   {Compacted,$10.dst}
(W)     add (1|M0)               r4.0<1>:ud    r6.0<0;1,0>:ud    0x80:uw              {F@2}
(W)     send.slm (1|M0)          r32      r6      null:0  0x0            0x0240E500           {$14} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     add (1|M0)               r9.0<1>:ud    r7.0<0;1,0>:ud    0x80:uw              {I@3}
(W)     send.slm (1|M0)          r79      r7      null:0  0x0            0x0240E500           {$15} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     add (1|M0)               r11.0<1>:ud   r10.0<0;1,0>:ud   0x80:uw              {I@3}
(W)     send.slm (1|M0)          r36      r4      null:0  0x0            0x0240E500           {A@3,$0} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     send.slm (1|M0)          r87      r10     null:0  0x0            0x0240E500           {$2} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     send.slm (1|M0)          r83      r9      null:0  0x0            0x0240E500           {A@2,$3} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     send.slm (1|M0)          r91      r11     null:0  0x0            0x0240E500           {A@1,$4} // wr:1+0, rd:4; load.slm.d32x32t.a32
        sync.allwr                           ($0,$14)                
        dpas.8x8 (8|M0)          r14:f         r14:f             r52:hf            r32.0:hf         {$12}
        sync.allwr                           ($3,$12,$15)                
        dpas.8x8 (8|M0)          r14:f         r14:f             r44:hf            r79.0:hf         {Atomic}
        dpas.8x8 (8|M0)          r44:f         null:f            r71:hf            r24.0:hf         {$15}
        sync.allwr                           ($2,$4,$15)                
        dpas.8x8 (8|M0)          r14:f         r14:f             r52:hf            r87.0:hf         {Atomic}
        dpas.8x8 (8|M0)          r44:f         r44:f             r60:hf            r32.0:hf         {$2}
        mad (8|M0)               acc0.0<1>:f   r136.0<1;0>:f     r8.0<1;0>:f       r14.0<1>:f       {Compacted,$2.dst}
        mad (8|M0)               acc1.0<1>:f   r137.0<1;0>:f     r8.0<1;0>:f       r15.0<1>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   r138.0<1;0>:f     r8.0<1;0>:f       r16.0<1>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r139.0<1;0>:f     r8.0<1;0>:f       r17.0<1>:f       {Compacted}
        mad (8|M0)               acc4.0<1>:f   r140.0<1;0>:f     r8.0<1;0>:f       r18.0<1>:f       {Compacted}
        mad (8|M0)               acc5.0<1>:f   r141.0<1;0>:f     r8.0<1;0>:f       r19.0<1>:f       {Compacted}
        mad (8|M0)               acc6.0<1>:f   r142.0<1;0>:f     r8.0<1;0>:f       r20.0<1>:f       {Compacted}
        mad (8|M0)               acc7.0<1>:f   r143.0<1;0>:f     r8.0<1;0>:f       r21.0<1>:f       {Compacted}
        dpas.8x8 (8|M0)          r44:f         r44:f             r71:hf            r79.0:hf         {$5}
        mad (8|M0)               r136.0<1>:f   acc0.0<1;0>:f     r43.0<1;0>:f      r12.0<0>:f       {Compacted,F@7}
        mad (8|M0)               r137.0<1>:f   acc1.0<1;0>:f     r43.0<1;0>:f      r12.1<0>:f       {Compacted}
        mad (8|M0)               r138.0<1>:f   acc2.0<1;0>:f     r43.0<1;0>:f      r12.2<0>:f       {Compacted}
        mad (8|M0)               r139.0<1>:f   acc3.0<1;0>:f     r43.0<1;0>:f      r12.3<0>:f       {Compacted}
        mad (8|M0)               r140.0<1>:f   acc4.0<1;0>:f     r43.0<1;0>:f      r12.4<0>:f       {Compacted}
        mad (8|M0)               r141.0<1>:f   acc5.0<1;0>:f     r43.0<1;0>:f      r12.5<0>:f       {Compacted}
        mad (8|M0)               r142.0<1>:f   acc6.0<1;0>:f     r43.0<1;0>:f      r12.6<0>:f       {Compacted}
        mad (8|M0)               r143.0<1>:f   acc7.0<1;0>:f     r43.0<1;0>:f      r12.7<0>:f       {Compacted}
        dpas.8x8 (8|M0)          r44:f         r44:f             r60:hf            r87.0:hf         {$5}
        mad (8|M0)               acc0.0<1>:f   r128.0<1;0>:f     r3.0<1;0>:f       r44.0<1>:f       {Compacted,$5.dst}
        mad (8|M0)               acc1.0<1>:f   r129.0<1;0>:f     r3.0<1;0>:f       r45.0<1>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   r130.0<1;0>:f     r3.0<1;0>:f       r46.0<1>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r131.0<1;0>:f     r3.0<1;0>:f       r47.0<1>:f       {Compacted}
        mad (8|M0)               acc4.0<1>:f   r132.0<1;0>:f     r3.0<1;0>:f       r48.0<1>:f       {Compacted}
        mad (8|M0)               acc5.0<1>:f   r133.0<1;0>:f     r3.0<1;0>:f       r49.0<1>:f       {Compacted}
        mad (8|M0)               acc6.0<1>:f   r134.0<1;0>:f     r3.0<1;0>:f       r50.0<1>:f       {Compacted}
        mad (8|M0)               acc7.0<1>:f   r135.0<1;0>:f     r3.0<1;0>:f       r51.0<1>:f       {Compacted}
        mad (8|M0)               r128.0<1>:f   acc0.0<1;0>:f     r42.0<1;0>:f      r12.0<0>:f       {Compacted}
        mad (8|M0)               r129.0<1>:f   acc1.0<1;0>:f     r42.0<1;0>:f      r12.1<0>:f       {Compacted}
        mad (8|M0)               r130.0<1>:f   acc2.0<1;0>:f     r42.0<1;0>:f      r12.2<0>:f       {Compacted}
        mad (8|M0)               r131.0<1>:f   acc3.0<1;0>:f     r42.0<1;0>:f      r12.3<0>:f       {Compacted}
        mad (8|M0)               r132.0<1>:f   acc4.0<1;0>:f     r42.0<1;0>:f      r12.4<0>:f       {Compacted}
        mad (8|M0)               r133.0<1>:f   acc5.0<1;0>:f     r42.0<1;0>:f      r12.5<0>:f       {Compacted}
        mad (8|M0)               r134.0<1>:f   acc6.0<1;0>:f     r42.0<1;0>:f      r12.6<0>:f       {Compacted}
        mad (8|M0)               r135.0<1>:f   acc7.0<1;0>:f     r42.0<1;0>:f      r12.7<0>:f       {Compacted}
(W)     send.slm (1|M0)          r13      r103    null:0  0x0            0x0210001F           {$6} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r14.2<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r14.10<1>:ub  r103.11<0;1,0>:ub                {F@1}
(W)     mov (8|M0)               null<1>:ud    r13.0<1;1,0>:ud                  {$6.dst}
(W)     send.gtwy (1|M0)         null     r14     null:0  0x0            0x02000004           {A@2,$1} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     add (1|M0)               r125.6<1>:d   r125.6<0;1,0>:d   1:w              
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r125.6<0;1,0>:ud  r104.5<0;1,0>:ud {I@1}
(f1.1)  goto.b (8|M0)                        L9936                  L2400                
L9936:
        join (8|M0)                          L24648                                
L9952:
(W)     shl (1|M0)               r2.3<1>:d     r104.2<0;1,0>:d   2:w              
(W)     or (1|M0)                r201.2<1>:d   r113.0<0;1,0>:d   r104.1<0;1,0>:d 
(W)     shr (1|M0)               r2.4<1>:ud    r104.2<0;1,0>:ud  30:w              
(W)     addc (1|M0)              r204.0<1>:ud  r2.3<0;1,0>:ud    r1.6<0;1,0>:ud   {AccWrEn,I@3}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r201.2<0;1,0>:ud  r2.0<0;1,0>:ud   {I@3}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r201.1<1>:ud  r3.0<0;0>:ud      r2.4<0;0>:ud      r1.7<0>:ud       {I@1}
(~f1.0) goto (8|M0)                          L24648                  L24648                
L10072:
(W)     shl (1|M0)               r2.3<1>:d     r111.2<0;1,0>:d   5:w              
(W)     add (1|M0)               r201.3<1>:d   r2.0<0;1,0>:d     -r201.2<0;1,0>:d
(W)     addc (1|M0)              r205.0<1>:ud  r204.0<0;1,0>:ud  r2.3<0;1,0>:ud   {AccWrEn,I@2}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r201.3<0;1,0>:ud  0x1:uw              {I@2}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r201.2<0;1,0>:ud  r2.4<0;1,0>:uw  
(W)     mach (1|M0)              r5.0<1>:ud    r201.2<0;1,0>:ud  r2.2<0;1,0>:ud   {AccWrEn}
(W)     add (1|M0)               r201.4<1>:ud  r3.0<0;1,0>:ud    r201.1<0;1,0>:ud {I@3}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r6.1<1>:d     r5.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r201.5<1>:d   r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r6.0<1>:ud    r4.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r205.0<0;1,0>:ud  r201.5<0;1,0>:ud {AccWrEn,I@2}
(W)     or (1|M0)                r201.6<1>:d   r6.1<0;1,0>:d     r6.0<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r2.4<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r2.5<2>:ud    r8.0<0;0>:ud      r201.4<0;0>:ud    r201.6<0>:ud     {I@2}
(W)     mov (2|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r3      r184:1  0x0            0x0200B784           {A@1,$7} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f1.0) goto (8|M0)                          L11936                  L11936                
L10352:
(W)     or (1|M0)                r2.3<1>:d     r201.2<0;1,0>:d   1:w              
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r201.3<0;1,0>:d   2:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$7.src}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r205.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r201.4<0;0>:ud    r6.0<0>:ud       {I@2}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r185:1  0x0            0x0200B784           {A@1,$8} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(f0.1)  goto (8|M0)                          L11936                  L11936                
L10576:
(W)     or (1|M0)                r2.3<1>:d     r201.2<0;1,0>:d   2:w              
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r201.3<0;1,0>:ud  0x3:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r205.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r201.4<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$8.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r186:1  0x0            0x0200B784           {A@1,$9} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f0.0) goto (8|M0)                          L11936                  L11936                
L10808:
(W)     or (1|M0)                r2.3<1>:d     r201.2<0;1,0>:d   3:w              
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r201.3<0;1,0>:d   4:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r205.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r201.4<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$9.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r187:1  0x0            0x0200B784           {A@1,$10} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(f1.1)  goto (8|M0)                          L11936                  L11936                
L11040:
(W)     or (1|M0)                r2.3<1>:d     r201.2<0;1,0>:d   4:w              
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r201.3<0;1,0>:ud  0x5:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r205.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r201.4<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$10.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r188:1  0x0            0x0200B784           {A@1,$11} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f0.1) goto (8|M0)                          L11936                  L11936                
L11272:
(W)     or (1|M0)                r2.3<1>:d     r201.2<0;1,0>:d   5:w              
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r201.3<0;1,0>:d   6:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r205.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r201.4<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$11.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r189:1  0x0            0x0200B784           {A@1,$12} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(f0.0)  goto (8|M0)                          L11936                  L11936                
L11504:
(W)     or (1|M0)                r2.3<1>:d     r201.2<0;1,0>:d   6:w              
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r201.3<0;1,0>:ud  0x7:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r205.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r201.4<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$12.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r190:1  0x0            0x0200B784           {A@1,$13} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f1.1) goto (8|M0)                          L11936                  L11936                
L11736:
(W)     or (1|M0)                r2.3<1>:d     r201.2<0;1,0>:d   7:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r205.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r201.4<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$13.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r191:1  0x0            0x0200B784           {A@1,$14} // wr:1+1, rd:0; store.ugm.d64x4t.a64
L11936:
        join (8|M0)                          L24648                                
L11952:
(W)     shl (1|M0)               r2.3<1>:d     r113.2<0;1,0>:d   5:w              
(W)     addc (1|M0)              r206.0<1>:ud  r204.0<0;1,0>:ud  r2.3<0;1,0>:ud   {AccWrEn,I@1}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$7.src}
(W)     addc (1|M0)              r4.0<1>:ud    r206.0<0;1,0>:ud  r201.5<0;1,0>:ud {AccWrEn,I@2}
(W)     add (1|M0)               r201.7<1>:ud  r3.0<0;1,0>:ud    r201.1<0;1,0>:ud {I@2}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r4.2<2>:d     r4.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r4.3<2>:ud    r5.0<0;0>:ud      r201.7<0;0>:ud    r201.6<0>:ud     {I@2}
(W)     mov (2|M0)               r6.0<1>:ud    r4.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r6      r176:1  0x0            0x0200B784           {A@1,$15} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f1.0) goto (8|M0)                          L13720                  L13720                
L12112:
(W)     or (1|M0)                r2.3<1>:d     r201.2<0;1,0>:d   1:w              
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r201.3<0;1,0>:d   2:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r206.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
        sync.nop                             null                             {Compacted,$15.src}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r201.7<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.allrd                           ($8,$9,$10,$11,$12,$13,$14)                
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r177:1  0x0            0x0200B784           {A@1,$0} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(f0.1)  goto (8|M0)                          L13720                  L13720                
L12360:
(W)     or (1|M0)                r2.3<1>:d     r201.2<0;1,0>:d   2:w              
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r201.3<0;1,0>:ud  0x3:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r206.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r201.7<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$0.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r178:1  0x0            0x0200B784           {A@1,$2} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f0.0) goto (8|M0)                          L13720                  L13720                
L12592:
(W)     or (1|M0)                r2.3<1>:d     r201.2<0;1,0>:d   3:w              
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r201.3<0;1,0>:d   4:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r206.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r201.7<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$2.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r179:1  0x0            0x0200B784           {A@1,$3} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(f1.1)  goto (8|M0)                          L13720                  L13720                
L12824:
(W)     or (1|M0)                r2.3<1>:d     r201.2<0;1,0>:d   4:w              
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r201.3<0;1,0>:ud  0x5:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r206.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r201.7<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$3.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r180:1  0x0            0x0200B784           {A@1,$4} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f1.0) goto (8|M0)                          L13720                  L13720                
L13056:
(W)     or (1|M0)                r2.3<1>:d     r201.2<0;1,0>:d   5:w              
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r201.3<0;1,0>:d   6:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r206.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r201.7<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$4.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r181:1  0x0            0x0200B784           {A@1,$5} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(f0.1)  goto (8|M0)                          L13720                  L13720                
L13288:
(W)     or (1|M0)                r2.3<1>:d     r201.2<0;1,0>:d   6:w              
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r201.3<0;1,0>:ud  0x7:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r206.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r201.7<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$5.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r182:1  0x0            0x0200B784           {A@1,$6} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f0.0) goto (8|M0)                          L13720                  L13720                
L13520:
(W)     or (1|M0)                r2.3<1>:d     r201.2<0;1,0>:d   7:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r206.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r201.7<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$6.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r183:1  0x0            0x0200B784           {A@1,$7} // wr:1+1, rd:0; store.ugm.d64x4t.a64
L13720:
        join (8|M0)                          L24648                                
L13736:
(W)     or (1|M0)                r204.1<1>:d   r120.1<0;1,0>:d   r104.1<0;1,0>:d 
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r204.1<0;1,0>:ud  r2.0<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L24648                  L24648                
L13784:
(W)     mul (1|M0)               acc0.0<1>:ud  r204.1<0;1,0>:ud  r2.4<0;1,0>:uw  
(W)     add (1|M0)               r204.2<1>:d   r2.0<0;1,0>:d     -r204.1<0;1,0>:d
(W)     mach (1|M0)              r4.0<1>:ud    r204.1<0;1,0>:ud  r2.2<0;1,0>:ud   {AccWrEn}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r204.2<0;1,0>:ud  0x1:uw              {I@2}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r2.4<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r204.3<1>:d   r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.3<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r5.0<1>:ud    r205.0<0;1,0>:ud  r204.3<0;1,0>:ud {AccWrEn,I@2}
(W)     or (1|M0)                r204.4<1>:d   r2.4<0;1,0>:d     r2.3<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$15.src}
(W)     mov (1|M0)               r5.2<2>:d     r5.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r5.3<2>:ud    r6.0<0;0>:ud      r201.4<0;0>:ud    r204.4<0>:ud     {I@2}
(W)     mov (2|M0)               r7.0<1>:ud    r5.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r7      r168:1  0x0            0x0200B784           {A@1,$15} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f0.1) goto (8|M0)                          L15616                  L15616                
L14008:
(W)     or (1|M0)                r2.3<1>:d     r204.1<0;1,0>:d   1:w              
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r204.2<0;1,0>:d   2:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        sync.nop                             null                             {Compacted,$15.src}
(W)     addc (1|M0)              r7.0<1>:ud    r205.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r201.4<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.allrd                           ($0,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14)                
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r169:1  0x0            0x0200B784           {A@1,$1} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(f1.0)  goto (8|M0)                          L15616                  L15616                
L14256:
(W)     or (1|M0)                r2.3<1>:d     r204.1<0;1,0>:d   2:w              
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r204.2<0;1,0>:ud  0x3:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r205.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r201.4<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$1.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r170:1  0x0            0x0200B784           {A@1,$8} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f0.0) goto (8|M0)                          L15616                  L15616                
L14488:
(W)     or (1|M0)                r2.3<1>:d     r204.1<0;1,0>:d   3:w              
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r204.2<0;1,0>:d   4:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r205.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r201.4<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$8.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r171:1  0x0            0x0200B784           {A@1,$9} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(f1.1)  goto (8|M0)                          L15616                  L15616                
L14720:
(W)     or (1|M0)                r2.3<1>:d     r204.1<0;1,0>:d   4:w              
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r204.2<0;1,0>:ud  0x5:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r205.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r201.4<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$9.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r172:1  0x0            0x0200B784           {A@1,$10} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f1.0) goto (8|M0)                          L15616                  L15616                
L14952:
(W)     or (1|M0)                r2.3<1>:d     r204.1<0;1,0>:d   5:w              
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r204.2<0;1,0>:d   6:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r205.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r201.4<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$10.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r173:1  0x0            0x0200B784           {A@1,$11} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(f0.0)  goto (8|M0)                          L15616                  L15616                
L15184:
(W)     or (1|M0)                r2.3<1>:d     r204.1<0;1,0>:d   6:w              
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r204.2<0;1,0>:ud  0x7:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r205.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r201.4<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$11.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r174:1  0x0            0x0200B784           {A@1,$12} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f1.1) goto (8|M0)                          L15616                  L15616                
L15416:
(W)     or (1|M0)                r2.3<1>:d     r204.1<0;1,0>:d   7:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r205.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r201.4<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$12.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r175:1  0x0            0x0200B784           {A@1,$13} // wr:1+1, rd:0; store.ugm.d64x4t.a64
L15616:
        join (8|M0)                          L24648                                
L15632:
(W)     addc (1|M0)              r3.0<1>:ud    r206.0<0;1,0>:ud  r204.3<0;1,0>:ud {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r2.4<2>:d     r3.0<0;1,0>:d                    {I@2}
(W)     add3 (1|M0)              r2.5<2>:ud    r4.0<0;0>:ud      r201.7<0;0>:ud    r204.4<0>:ud     {I@2}
(W)     mov (2|M0)               r5.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r5      r160:1  0x0            0x0200B784           {A@1,$14} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f0.1) goto (8|M0)                          L17352                  L17352                
L15736:
(W)     or (1|M0)                r2.3<1>:d     r204.1<0;1,0>:d   1:w              
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r204.2<0;1,0>:d   2:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$14.src}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        sync.nop                             null                             {Compacted,$15.src}
(W)     addc (1|M0)              r7.0<1>:ud    r206.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r201.7<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13)                
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r161:1  0x0            0x0200B784           {A@1,$0} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(f1.0)  goto (8|M0)                          L17352                  L17352                
L15992:
(W)     or (1|M0)                r2.3<1>:d     r204.1<0;1,0>:d   2:w              
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r204.2<0;1,0>:ud  0x3:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r206.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r201.7<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$0.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r162:1  0x0            0x0200B784           {A@1,$2} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f0.1) goto (8|M0)                          L17352                  L17352                
L16224:
(W)     or (1|M0)                r2.3<1>:d     r204.1<0;1,0>:d   3:w              
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r204.2<0;1,0>:d   4:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r206.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r201.7<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$2.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r163:1  0x0            0x0200B784           {A@1,$3} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(f0.0)  goto (8|M0)                          L17352                  L17352                
L16456:
(W)     or (1|M0)                r2.3<1>:d     r204.1<0;1,0>:d   4:w              
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r204.2<0;1,0>:ud  0x5:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r206.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r201.7<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$3.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r164:1  0x0            0x0200B784           {A@1,$4} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f1.1) goto (8|M0)                          L17352                  L17352                
L16688:
(W)     or (1|M0)                r2.3<1>:d     r204.1<0;1,0>:d   5:w              
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r204.2<0;1,0>:d   6:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r206.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r201.7<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$4.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r165:1  0x0            0x0200B784           {A@1,$5} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(f1.0)  goto (8|M0)                          L17352                  L17352                
L16920:
(W)     or (1|M0)                r2.3<1>:d     r204.1<0;1,0>:d   6:w              
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r204.2<0;1,0>:ud  0x7:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r206.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r201.7<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$5.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r166:1  0x0            0x0200B784           {A@1,$6} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f0.1) goto (8|M0)                          L17352                  L17352                
L17152:
(W)     or (1|M0)                r2.3<1>:d     r204.1<0;1,0>:d   7:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r206.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r201.7<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$6.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r167:1  0x0            0x0200B784           {A@1,$7} // wr:1+1, rd:0; store.ugm.d64x4t.a64
L17352:
        join (8|M0)                          L24648                                
L17368:
(W)     or (1|M0)                r204.5<1>:d   r120.6<0;1,0>:d   r104.1<0;1,0>:d 
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r204.5<0;1,0>:ud  r2.0<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L24648                  L24648                
L17416:
(W)     mul (1|M0)               acc0.0<1>:ud  r204.5<0;1,0>:ud  r2.4<0;1,0>:uw  
(W)     add (1|M0)               r204.6<1>:d   r2.0<0;1,0>:d     -r204.5<0;1,0>:d
(W)     mach (1|M0)              r4.0<1>:ud    r204.5<0;1,0>:ud  r2.2<0;1,0>:ud   {AccWrEn}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r204.6<0;1,0>:ud  0x1:uw              {I@2}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r2.4<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r204.7<1>:d   r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.3<1>:ud    r3.0<0;1,0>:ud    30:w              
        sync.nop                             null                             {Compacted,$14.src}
(W)     addc (1|M0)              r5.0<1>:ud    r205.0<0;1,0>:ud  r204.7<0;1,0>:ud {AccWrEn,I@2}
(W)     or (1|M0)                r205.1<1>:d   r2.4<0;1,0>:d     r2.3<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r5.2<2>:d     r5.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r5.3<2>:ud    r6.0<0;0>:ud      r201.4<0;0>:ud    r205.1<0>:ud     {I@2}
        sync.nop                             null                             {Compacted,$15.src}
(W)     mov (2|M0)               r7.0<1>:ud    r5.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r7      r152:1  0x0            0x0200B784           {A@1,$15} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f0.0) goto (8|M0)                          L19264                  L19264                
L17656:
(W)     or (1|M0)                r2.3<1>:d     r204.5<0;1,0>:d   1:w              
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r204.6<0;1,0>:d   2:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        sync.nop                             null                             {Compacted,$15.src}
(W)     addc (1|M0)              r7.0<1>:ud    r205.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r201.4<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14)                
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r153:1  0x0            0x0200B784           {A@1,$1} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(f1.1)  goto (8|M0)                          L19264                  L19264                
L17904:
(W)     or (1|M0)                r2.3<1>:d     r204.5<0;1,0>:d   2:w              
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r204.6<0;1,0>:ud  0x3:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r205.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r201.4<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$1.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r154:1  0x0            0x0200B784           {A@1,$8} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f1.0) goto (8|M0)                          L19264                  L19264                
L18136:
(W)     or (1|M0)                r2.3<1>:d     r204.5<0;1,0>:d   3:w              
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r204.6<0;1,0>:d   4:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r205.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r201.4<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$8.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r155:1  0x0            0x0200B784           {A@1,$9} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(f0.1)  goto (8|M0)                          L19264                  L19264                
L18368:
(W)     or (1|M0)                r2.3<1>:d     r204.5<0;1,0>:d   4:w              
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r204.6<0;1,0>:ud  0x5:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r205.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r201.4<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$9.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r156:1  0x0            0x0200B784           {A@1,$10} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f1.1) goto (8|M0)                          L19264                  L19264                
L18600:
(W)     or (1|M0)                r2.3<1>:d     r204.5<0;1,0>:d   5:w              
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r204.6<0;1,0>:d   6:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r205.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r201.4<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$10.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r157:1  0x0            0x0200B784           {A@1,$11} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(f1.0)  goto (8|M0)                          L19264                  L19264                
L18832:
(W)     or (1|M0)                r2.3<1>:d     r204.5<0;1,0>:d   6:w              
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r204.6<0;1,0>:ud  0x7:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r205.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r201.4<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$11.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r158:1  0x0            0x0200B784           {A@1,$12} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f0.1) goto (8|M0)                          L19264                  L19264                
L19064:
(W)     or (1|M0)                r2.3<1>:d     r204.5<0;1,0>:d   7:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r205.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r201.4<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$12.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r159:1  0x0            0x0200B784           {A@1,$13} // wr:1+1, rd:0; store.ugm.d64x4t.a64
L19264:
        join (8|M0)                          L24648                                
L19280:
(W)     addc (1|M0)              r3.0<1>:ud    r206.0<0;1,0>:ud  r204.7<0;1,0>:ud {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r2.4<2>:d     r3.0<0;1,0>:d                    {I@2}
(W)     add3 (1|M0)              r2.5<2>:ud    r4.0<0;0>:ud      r201.7<0;0>:ud    r205.1<0>:ud     {I@2}
(W)     mov (2|M0)               r5.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r5      r144:1  0x0            0x0200B784           {A@1,$14} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f0.0) goto (8|M0)                          L21000                  L21000                
L19384:
(W)     or (1|M0)                r2.3<1>:d     r204.5<0;1,0>:d   1:w              
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r204.6<0;1,0>:d   2:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$14.src}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        sync.nop                             null                             {Compacted,$15.src}
(W)     addc (1|M0)              r7.0<1>:ud    r206.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r201.7<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13)                
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r145:1  0x0            0x0200B784           {A@1,$0} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(f0.0)  goto (8|M0)                          L21000                  L21000                
L19640:
(W)     or (1|M0)                r2.3<1>:d     r204.5<0;1,0>:d   2:w              
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r204.6<0;1,0>:ud  0x3:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r206.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r201.7<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$0.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r146:1  0x0            0x0200B784           {A@1,$2} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f1.1) goto (8|M0)                          L21000                  L21000                
L19872:
(W)     or (1|M0)                r2.3<1>:d     r204.5<0;1,0>:d   3:w              
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r204.6<0;1,0>:d   4:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r206.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r201.7<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$2.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r147:1  0x0            0x0200B784           {A@1,$3} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(f1.0)  goto (8|M0)                          L21000                  L21000                
L20104:
(W)     or (1|M0)                r2.3<1>:d     r204.5<0;1,0>:d   4:w              
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r204.6<0;1,0>:ud  0x5:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r206.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r201.7<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$3.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r148:1  0x0            0x0200B784           {A@1,$4} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f0.1) goto (8|M0)                          L21000                  L21000                
L20336:
(W)     or (1|M0)                r2.3<1>:d     r204.5<0;1,0>:d   5:w              
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r204.6<0;1,0>:d   6:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r206.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r201.7<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$4.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r149:1  0x0            0x0200B784           {A@1,$5} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(f0.0)  goto (8|M0)                          L21000                  L21000                
L20568:
(W)     or (1|M0)                r2.3<1>:d     r204.5<0;1,0>:d   6:w              
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r204.6<0;1,0>:ud  0x7:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r206.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r201.7<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$5.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r150:1  0x0            0x0200B784           {A@1,$6} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f1.1) goto (8|M0)                          L21000                  L21000                
L20800:
(W)     or (1|M0)                r2.3<1>:d     r204.5<0;1,0>:d   7:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r206.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r201.7<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$6.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r151:1  0x0            0x0200B784           {A@1,$7} // wr:1+1, rd:0; store.ugm.d64x4t.a64
L21000:
        join (8|M0)                          L24648                                
L21016:
(W)     or (1|M0)                r205.2<1>:d   r125.3<0;1,0>:d   r104.1<0;1,0>:d 
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r205.2<0;1,0>:ud  r2.0<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L24648                  L24648                
L21064:
(W)     mul (1|M0)               acc0.0<1>:ud  r205.2<0;1,0>:ud  r2.4<0;1,0>:uw  
(W)     add (1|M0)               r205.3<1>:d   r2.0<0;1,0>:d     -r205.2<0;1,0>:d
(W)     mach (1|M0)              r4.0<1>:ud    r205.2<0;1,0>:ud  r2.2<0;1,0>:ud   {AccWrEn}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r205.3<0;1,0>:ud  0x1:uw              {I@2}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r2.4<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r205.4<1>:d   r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.3<1>:ud    r3.0<0;1,0>:ud    30:w              
        sync.nop                             null                             {Compacted,$14.src}
(W)     addc (1|M0)              r5.0<1>:ud    r205.0<0;1,0>:ud  r205.4<0;1,0>:ud {AccWrEn,I@2}
(W)     or (1|M0)                r205.5<1>:d   r2.4<0;1,0>:d     r2.3<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r5.2<2>:d     r5.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r5.3<2>:ud    r6.0<0;0>:ud      r201.4<0;0>:ud    r205.5<0>:ud     {I@2}
        sync.nop                             null                             {Compacted,$15.src}
(W)     mov (2|M0)               r7.0<1>:ud    r5.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r7      r136:1  0x0            0x0200B784           {A@1,$15} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f1.1) goto (8|M0)                          L22912                  L22912                
L21304:
(W)     or (1|M0)                r2.3<1>:d     r205.2<0;1,0>:d   1:w              
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r205.3<0;1,0>:d   2:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        sync.nop                             null                             {Compacted,$15.src}
(W)     addc (1|M0)              r7.0<1>:ud    r205.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r201.4<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14)                
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r137:1  0x0            0x0200B784           {A@1,$1} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(f0.1)  goto (8|M0)                          L22912                  L22912                
L21552:
(W)     or (1|M0)                r2.3<1>:d     r205.2<0;1,0>:d   2:w              
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r205.3<0;1,0>:ud  0x3:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r205.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r201.4<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$1.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r138:1  0x0            0x0200B784           {A@1,$8} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f0.0) goto (8|M0)                          L22912                  L22912                
L21784:
(W)     or (1|M0)                r2.3<1>:d     r205.2<0;1,0>:d   3:w              
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r205.3<0;1,0>:d   4:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r205.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r201.4<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$8.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r139:1  0x0            0x0200B784           {A@1,$9} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(f1.0)  goto (8|M0)                          L22912                  L22912                
L22016:
(W)     or (1|M0)                r2.3<1>:d     r205.2<0;1,0>:d   4:w              
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r205.3<0;1,0>:ud  0x5:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r205.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r201.4<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$9.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r140:1  0x0            0x0200B784           {A@1,$10} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f0.1) goto (8|M0)                          L22912                  L22912                
L22248:
(W)     or (1|M0)                r2.3<1>:d     r205.2<0;1,0>:d   5:w              
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r205.3<0;1,0>:d   6:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r205.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r201.4<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$10.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r141:1  0x0            0x0200B784           {A@1,$11} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(f0.0)  goto (8|M0)                          L22912                  L22912                
L22480:
(W)     or (1|M0)                r2.3<1>:d     r205.2<0;1,0>:d   6:w              
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r205.3<0;1,0>:ud  0x7:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r205.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r201.4<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$11.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r142:1  0x0            0x0200B784           {A@1,$12} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f1.0) goto (8|M0)                          L22912                  L22912                
L22712:
(W)     or (1|M0)                r2.3<1>:d     r205.2<0;1,0>:d   7:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r205.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r201.4<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$12.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r143:1  0x0            0x0200B784           {A@1,$13} // wr:1+1, rd:0; store.ugm.d64x4t.a64
L22912:
        join (8|M0)                          L24648                                
L22928:
(W)     addc (1|M0)              r3.0<1>:ud    r206.0<0;1,0>:ud  r205.4<0;1,0>:ud {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r2.4<2>:d     r3.0<0;1,0>:d                    {I@2}
(W)     add3 (1|M0)              r2.5<2>:ud    r4.0<0;0>:ud      r201.7<0;0>:ud    r205.5<0>:ud     {I@2}
(W)     mov (2|M0)               r5.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r5      r128:1  0x0            0x0200B784           {A@1,$14} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f1.1) goto (8|M0)                          L24648                  L24648                
L23032:
(W)     or (1|M0)                r2.3<1>:d     r205.2<0;1,0>:d   1:w              
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r205.3<0;1,0>:d   2:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$14.src}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        sync.nop                             null                             {Compacted,$15.src}
(W)     addc (1|M0)              r7.0<1>:ud    r206.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r201.7<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13)                
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r129:1  0x0            0x0200B784           {A@1,$15} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(f0.1)  goto (8|M0)                          L24648                  L24648                
L23288:
(W)     or (1|M0)                r2.3<1>:d     r205.2<0;1,0>:d   2:w              
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r205.3<0;1,0>:ud  0x3:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r206.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r201.7<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$15.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r130:1  0x0            0x0200B784           {A@1,$0} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f0.0) goto (8|M0)                          L24648                  L24648                
L23520:
(W)     or (1|M0)                r2.3<1>:d     r205.2<0;1,0>:d   3:w              
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r205.3<0;1,0>:d   4:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r206.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r201.7<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$0.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r131:1  0x0            0x0200B784           {A@1,$2} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(f1.1)  goto (8|M0)                          L24648                  L24648                
L23752:
(W)     or (1|M0)                r2.3<1>:d     r205.2<0;1,0>:d   4:w              
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r205.3<0;1,0>:ud  0x5:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r206.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r201.7<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$2.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r132:1  0x0            0x0200B784           {A@1,$3} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f1.0) goto (8|M0)                          L24648                  L24648                
L23984:
(W)     or (1|M0)                r2.3<1>:d     r205.2<0;1,0>:d   5:w              
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r205.3<0;1,0>:d   6:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r206.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r201.7<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$3.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r133:1  0x0            0x0200B784           {A@1,$4} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(f0.1)  goto (8|M0)                          L24648                  L24648                
L24216:
(W)     or (1|M0)                r2.3<1>:d     r205.2<0;1,0>:d   6:w              
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r205.3<0;1,0>:ud  0x7:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r206.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r201.7<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$4.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r134:1  0x0            0x0200B784           {A@1,$5} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f0.0) goto (8|M0)                          L24648                  L24648                
L24448:
(W)     or (1|M0)                r2.3<1>:d     r205.2<0;1,0>:d   7:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r206.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r201.7<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$5.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r135:1  0x0            0x0200B784           {A@1,$6} // wr:1+1, rd:0; store.ugm.d64x4t.a64
L24648:
        join (8|M0)                          L24664                                
L24664:
(W)     mov (8|M0)               r255.0<1>:f   r103.0<1;1,0>:f                  {Compacted}
(W)     send.gtwy (1|M0)         null     r255    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L24688:
(W)     mov (16|M0)              null<1>:ud    0x6EE52BEE:ud                             
(W)     mov (16|M0)              null<1>:ud    0xB682B2DA:ud                             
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
