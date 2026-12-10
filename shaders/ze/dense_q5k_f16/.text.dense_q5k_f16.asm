L0:
(W)     mov (8|M0)               r255.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r255.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r255.2<1>:ud  r255.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r255    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r112.0<1>:ud  r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     shr (1|M0)               r113.0<1>:ud  r2.1<0;1,0>:ud    8:w               {A@1}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r113.0<0;1,0>:d   0:w               {I@1}
(f0.0)  goto (8|M0)                          L24360                  L24360                
L160:
(W)     and (1|M0)               r2.12<2>:b    r112.8<0;1,0>:b   7:w              
(W)     shl (1|M0)               r113.1<1>:d   r112.1<0;1,0>:d   6:w               {Compacted}
        mov (8|M0)               r4.0<1>:w     0x76543210:v                              
(W)     add (1|M0)               r4.4<1>:d     r2.0<0;1,0>:d     -1:w               {Compacted}
(W)     mov (1|M0)               r2.4<1>:d     r112.8<0;1,0>:ub                
(W)     mov (1|M0)               r3.0<1>:d     r2.12<0;1,0>:ub                  {I@5}
(W)     shr (1|M0)               r8.0<1>:ud    r2.1<0;1,0>:ud    1:w              
        mov (8|M0)               r5.0<1>:d     r4.0<1;1,0>:w                    {I@5}
(W)     shl (1|M0)               r113.2<1>:d   r112.6<0;1,0>:d   7:w              
(W)     shl (1|M0)               r2.3<1>:d     r2.4<0;1,0>:d     3:w               {I@5}
(W)     shl (1|M0)               r3.1<1>:d     r3.0<0;1,0>:d     3:w               {Compacted,I@5}
(W)     shr (1|M0)               r2.5<1>:ud    r2.4<0;1,0>:ud    3:w              
(W)     shl (1|M0)               r2.6<1>:d     r2.4<0;1,0>:d     2:w              
(W)     and (1|M0)               r3.12<2>:b    r112.8<0;1,0>:b   -2:w              
        add3 (8|M0)              r11.0<1>:d    r113.2<0;0>:d     r2.3<0;0>:d       r5.0<1>:d        {I@5}
(W)     or (1|M0)                r3.2<1>:d     r3.1<0;1,0>:d     r113.1<0;1,0>:d  {I@5}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r2.5<0;1,0>:d     0:w               {I@5}
        cmp (8|M0)    (eq)f1.0   null<1>:w     r4.0<1;1,0>:w     2:w              
        cmp (8|M0)    (eq)f0.1   null<1>:w     r4.0<1;1,0>:w     3:w              
(W)     mov (1|M0)               r118.0<1>:d   r3.12<0;1,0>:ub                  {I@6}
        add (8|M0)               r6.0<1>:d     r3.2<0;1,0>:d     r5.0<1;1,0>:d    {Compacted,I@5}
(W)     and (1|M0)               r3.2<1>:d     r2.6<0;1,0>:d     4:w              
        cmp (8|M0)    (eq)f1.1   null<1>:w     r4.0<1;1,0>:w     1:w              
(W)     shl (1|M0)               r118.6<1>:d   r3.0<0;1,0>:d     10:w               {Compacted}
(W&f0.0) sel (1|M0)              r113.3<1>:d   r1.0<0;1,0>:d     r1.2<0;1,0>:d   
        sel (8|M0)    (lt)f0.0   r7.0<1>:ud    r6.0<1;1,0>:ud    r4.4<0;1,0>:ud   {Compacted,I@5}
(W&f0.0) sel (1|M0)              r113.4<1>:d   r1.1<0;1,0>:d     r1.3<0;1,0>:d   
        cmp (8|M0)    (eq)f0.0   null<1>:w     r4.0<1;1,0>:w     4:w              
(W)     shl (1|M0)               r113.7<1>:d   r3.2<0;1,0>:d     3:w               {I@7}
(W)     mov (1|M0)               r206.8<1>:uw  f1.0<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc0.0<1>:ud  r7.0<1;1,0>:ud    r8.0<0;1,0>:uw   {I@5}
(W)     mov (1|M0)               r206.7<1>:uw  f0.1<0;1,0>:uw                  
        cmp (8|M0)    (eq)f1.0   null<1>:w     r4.0<1;1,0>:w     5:w              
        mach (8|M0)              r10.0<1>:ud   r7.0<1;1,0>:ud    r8.0<0;1,0>:ud   {AccWrEn,Compacted}
        add (8|M0)               r8.0<1>:d     r2.3<0;1,0>:d     r5.0<1;1,0>:d    {Compacted}
(W)     shl (1|M0)               r2.3<1>:d     r118.0<0;1,0>:d   3:w               {Compacted}
(W)     mov (1|M0)               r206.6<1>:uw  f0.0<0;1,0>:uw                   {Compacted}
        cmp (8|M0)    (eq)f0.1   null<1>:w     r4.0<1;1,0>:w     6:w              
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mul (8|M0)               acc0.0<1>:ud  r11.0<1;1,0>:ud   r113.0<0;1,0>:uw
        mov (8|M0)               r115.0<1>:f   r10.0<1;1,0>:f                   {Compacted,I@7}
(W)     or (1|M0)                r10.0<2>:b    r112.8<0;1,0>:b   1:w               {F@1}
        mach (8|M0)              r13.0<1>:ud   r11.0<1;1,0>:ud   r113.0<0;1,0>:ud {AccWrEn,Compacted}
        cmp (8|M0)    (eq)f0.0   null<1>:w     r4.0<1;1,0>:w     7:w              
        mov (8|M0)               r114.0<1>:f   r9.0<1;1,0>:f                    {Compacted,I@5}
(W)     shl (1|M0)               r113.6<1>:d   r2.5<0;1,0>:d     9:w              
(W)     mov (1|M0)               r118.1<1>:d   r10.0<0;1,0>:ub                  {I@4}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mul (8|M0)               r6.0<1>:d     r13.0<1;1,0>:d    0xB0:uw              {I@5}
(W)     or (1|M0)                r13.0<1>:d    r3.2<0;1,0>:d     1:w               {Compacted}
(W)     or (1|M0)                r13.1<1>:d    r3.2<0;1,0>:d     2:w              
(W)     shl (1|M0)               r11.0<1>:d    r118.1<0;1,0>:d   3:w               {Compacted,I@5}
        mul (8|M0)               acc0.0<1>:ud  r12.0<1;1,0>:ud   0xB0:uw              {I@5}
        add (8|M0)               r9.0<1>:d     r2.3<0;1,0>:d     r5.0<1;1,0>:d    {Compacted,F@1}
(W)     shl (1|M0)               r118.2<1>:d   r13.0<0;1,0>:d    3:w               {Compacted,I@5}
        mach (8|M0)              r15.0<1>:ud   r12.0<1;1,0>:ud   0xB0:ud              {AccWrEn,Compacted}
(W)     shl (1|M0)               r118.3<1>:d   r13.1<0;1,0>:d    3:w               {I@6}
        add (8|M0)               r12.0<1>:d    r11.0<0;1,0>:d    r5.0<1;1,0>:d    {Compacted,I@6}
(W)     shl (1|M0)               r10.0<1>:d    r2.5<0;1,0>:d     8:w               {Compacted}
        add (8|M0)               acc2.0<1>:d   r118.2<0;1,0>:d   r5.0<1;1,0>:d    {I@5}
        add (8|M0)               r7.0<1>:d     r15.0<1;1,0>:d    r6.0<1;1,0>:d    {Compacted,I@5}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M0)               r6.0<1>:d     r3.1<0;1,0>:d     r5.0<1;1,0>:d    {Compacted}
(W)     or (1|M0)                r3.1<1>:d     r3.2<0;1,0>:d     3:w              
(W)     shl (1|M0)               r113.5<1>:d   r113.0<0;1,0>:d   3:w               {Compacted}
(W)     mov (1|M0)               r121.6<1>:d   8448:w                              
        addc (8|M0)              r116.0<1>:ud  r14.0<1;1,0>:ud   r1.4<0;1,0>:ud   {AccWrEn,Compacted,I@5}
        add (8|M0)               acc4.0<1>:d   r118.3<0;1,0>:d   r5.0<1;1,0>:d   
(W)     shl (1|M0)               r118.4<1>:d   r3.1<0;1,0>:d     3:w               {I@5}
        shl (8|M0)               r11.0<1>:d    r6.0<1;1,0>:d     2:w               {Compacted}
(W)     mov (1|M0)               r121.7<1>:f   0xF0F0F0F:f                              
        add3 (8|M0)              r117.0<1>:ud  acc0.0<1;0>:ud    r7.0<1;0>:ud      r1.5<0>:ud      
        or (8|M0)                acc0.0<1>:d   r113.7<0;1,0>:d   r5.0<1;1,0>:d   
        add (8|M0)               acc6.0<1>:d   r118.4<0;1,0>:d   r5.0<1;1,0>:d    {I@4}
(W)     mov (1|M0)               r128.0<1>:d   15:w                              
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
        mov (8|M0)               r192.0<1>:f   0.0:f                               {Compacted}
(W)     mov (1|M0)               r128.1<1>:d   0:w                              
(W)     shl (1|M0)               r118.5<1>:d   r2.4<0;1,0>:d     9:w              
(W)     shl (1|M0)               r121.0<1>:d   r118.0<0;1,0>:d   9:w               {Compacted}
(W)     shl (1|M0)               r121.1<1>:d   r3.2<0;1,0>:d     10:w              
(W)     mov (1|M0)               r206.9<1>:uw  f1.1<0;1,0>:uw                  
        shl (8|M0)               r119.0<1>:d   r8.0<1;1,0>:d     2:w               {Compacted}
(W)     add (1|M0)               r118.7<1>:d   r118.6<0;1,0>:d   r113.6<0;1,0>:d 
(W)     shl (1|M0)               r121.2<1>:d   r118.1<0;1,0>:d   9:w              
(W)     shl (1|M0)               r121.3<1>:d   r13.0<0;1,0>:d    10:w               {Compacted}
(W)     shl (1|M0)               r121.4<1>:d   r13.1<0;1,0>:d    10:w              
        shl (8|M0)               r123.0<1>:d   r9.0<1;1,0>:d     2:w               {Compacted}
        shl (8|M0)               r124.0<1>:d   r12.0<1;1,0>:d    2:w               {Compacted}
        shl (8|M0)               r125.0<1>:d   acc2.0<1;1,0>:d   2:w              
(W)     shl (1|M0)               r121.5<1>:d   r3.1<0;1,0>:d     10:w              
        shl (8|M0)               r126.0<1>:d   acc4.0<1;1,0>:d   2:w              
        add (8|M0)               r120.0<1>:d   r10.0<0;1,0>:d    r11.0<1;1,0>:d   {Compacted}
        shl (8|M0)               r122.0<1>:d   acc0.0<1;1,0>:d   2:w              
        shl (8|M0)               r127.0<1>:d   acc6.0<1;1,0>:d   2:w              
L1880:
(W)     shr (1|M0)               r3.0<1>:ud    r128.1<0;1,0>:ud  3:w              
(W)     and (1|M0)    (ne)f1.1   null<1>:d     r128.1<0;1,0>:d   1:w              
(W)     mov (1|M0)               r2.3<1>:f     0x10004600:f                              
(W)     and (1|M0)               r128.2<1>:d   r128.1<0;1,0>:d   7:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r3.0<0;1,0>:ud    0xB0:uw              {I@3}
(W)     mach (1|M0)              r5.0<1>:ud    r3.0<0;1,0>:ud    0xB0:ud              {AccWrEn}
(W&f1.1) sel (1|M0)              r128.3<1>:d   r2.3<0;1,0>:d     268435456:d               {F@1}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r128.2<0;1,0>:ud  0x4:uw              {I@4}
(W)     shl (1|M0)               r128.4<1>:d   r128.2<0;1,0>:d   3:w              
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r193.0<1>:ud  r116.0<1;1,0>:ud  r4.0<0;1,0>:ud   {AccWrEn,Compacted,I@1}
        add3 (8|M0)              r194.0<1>:ud  acc0.0<1;0>:ud    r117.0<1;0>:ud    r5.0<0>:ud      
        mov (8|M0)               r6.0<2>:d     r193.0<1;1,0>:d                  {I@2}
        mov (8|M0)               r6.1<2>:d     r194.0<1;1,0>:d                  {I@2}
        send.ugm (8|M0)          r195     r6      null:0  0x0            0x04403580           {A@1,$1} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r199.0<1>:f   r196.0<1;1,0>:f                  {Compacted,$1.dst}
        mov (8|M0)               r200.0<1>:f   r197.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r201.0<1>:uw  r195.0<2;1,0>:uw                
        mov (8|M0)               r201.8<1>:uw  r195.1<2;1,0>:uw                
(f1.1)  goto (8|M0)                          L2344                  L2344                
L2168:
(W)     add (1|M0)               r2.3<1>:d     r128.4<0;1,0>:d   -32:w              
        shr (8|M0)               acc0.0<1>:ud  r199.0<1;1,0>:ud  r2.3<0;1,0>:d    {A@1}
        shr (8|M0)               acc2.0<1>:ud  r200.0<1;1,0>:ud  r2.3<0;1,0>:d    {F@1}
        shr (8|M0)               acc4.0<1>:ud  r198.0<1;1,0>:ud  r2.3<0;1,0>:d   
        shr (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud  2:w              
        shr (8|M0)               r5.0<1>:ud    acc2.0<1;1,0>:ud  2:w              
        and (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     48:w               {Compacted,I@2}
        and (8|M0)               r5.0<1>:d     r5.0<1;1,0>:d     48:w               {Compacted,I@2}
        bfn.0xF8 (8|M0)          r202.0<1>:ud  acc4.0<1;0>:ud    r128.0<0;0>:ud    r4.0<1>:ud       {I@2} // s0&s1|s2
        shr (8|M0)               acc0.0<1>:ud  acc4.0<1;1,0>:ud  4:w              
        bfn.0xF8 (8|M0)          r203.0<1>:ud  acc0.0<1;0>:ud    r128.0<0;0>:ud    r5.0<1>:ud       {I@3} // s0&s1|s2
        goto (8|M0)                          L2344                  L2408                
L2344:
        join (8|M0)                          L2408                                
L2360:
        shr (8|M0)               r3.0<1>:ud    r199.0<1;1,0>:ud  r128.4<0;1,0>:d 
        shr (8|M0)               r4.0<1>:ud    r200.0<1;1,0>:ud  r128.4<0;1,0>:d 
        and (8|M0)               r202.0<1>:d   r3.0<1;1,0>:d     63:w               {Compacted,I@2}
        and (8|M0)               r203.0<1>:d   r4.0<1;1,0>:d     63:w               {Compacted,I@2}
L2408:
        join (8|M0)                          L9656                                
L2424:
(W)     shl (1|M0)               r2.3<1>:d     r128.2<0;1,0>:d   4:w              
        mov (8|M0)               r3.0<1>:f     r202.0<1;1,0>:ud                 {Compacted,I@4}
        mov (8|M0)               r4.0<1>:f     r201.0<1;1,0>:hf                 {I@3}
        addc (8|M0)              r9.0<1>:ud    r193.0<1;1,0>:ud  0x30:ud              {AccWrEn,Compacted}
        add3 (8|M0)              r5.0<1>:d     r128.3<0;0>:d     r119.0<1;0>:d     16384:w              
(W)     and (1|M0)               r11.0<1>:d    r2.3<0;1,0>:d     96:w               {Compacted,I@3}
        mov (8|M0)               acc2.0<1>:f   r201.8<1;1,0>:hf                
        mul (8|M0)               r4.0<1>:f     r4.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,F@2}
        add (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud  r194.0<1;1,0>:ud
        mov (8|M0)               r7.0<1>:f     r203.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r3.0<1>:ud    r9.0<1;1,0>:ud    r11.0<0;1,0>:ud  {AccWrEn,Compacted,A@2}
        add3 (8|M0)              r8.0<1>:d     r128.3<0;0>:d     r119.0<1;0>:d     16896:w              
        send.slm (8|M0)          null     r5      r4:1    0x0            0x02000504           {$2} // wr:1+1, rd:0; store.slm.d32.a32
(W)     mov (1|M0)               f1.1<1>:uw    r206.9<0;1,0>:uw                
        mul (8|M0)               r7.0<1>:f     -acc2.0<1;1,0>:f  r7.0<1;1,0>:f    {Compacted,F@1}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r4.0<1>:ud    r193.0<1;1,0>:ud  0x10:ud              {AccWrEn,Compacted,$2.src}
(W)     shl (1|M0)               r6.0<1>:d     r128.1<0;1,0>:d   2:w               {Compacted}
        send.slm (8|M0)          null     r8      r7:1    0x0            0x02000504           {A@1,$3} // wr:1+1, rd:0; store.slm.d32.a32
        add (8|M0)               r14.1<2>:ud   r12.0<1;1,0>:ud   r10.0<1;1,0>:ud  {Compacted,I@3}
        mov (8|M0)               r5.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r14.0<2>:d    r3.0<1;1,0>:d                   
(W)     and (1|M0)               r2.3<1>:d     r6.0<0;1,0>:d     4:w               {Compacted,I@4}
        add (8|M0)               r24.1<2>:ud   r5.0<1;1,0>:ud    r194.0<1;1,0>:ud {Compacted,I@3}
        mov (8|M0)               r24.0<2>:d    r4.0<1;1,0>:d                   
        send.ugm (8|M0)          r16      r14     null:0  0x0            0x04804580           {A@4,$4} // wr:2+0, rd:8; load.ugm.d32x8.a64
        send.ugm (8|M0)          r26      r24     null:0  0x0            0x04804580           {A@1,$5} // wr:2+0, rd:8; load.ugm.d32x8.a64
        shr (8|M0)               acc0.0<1>:ud  r16.0<1;1,0>:ud   r2.3<0;1,0>:d    {$4.dst}
        shr (8|M0)               acc2.0<1>:ud  r17.0<1;1,0>:ud   r2.3<0;1,0>:d   
        shr (8|M0)               acc4.0<1>:ud  r20.0<1;1,0>:ud   r2.3<0;1,0>:d   
        shr (8|M0)               r9.0<1>:ud    r18.0<1;1,0>:ud   r2.3<0;1,0>:d   
        shr (8|M0)               r5.0<1>:ud    r26.0<1;1,0>:ud   r128.2<0;1,0>:d  {$5.dst}
        shr (8|M0)               r4.0<1>:ud    r27.0<1;1,0>:ud   r128.2<0;1,0>:d 
        shr (8|M0)               r15.0<1>:ud   r30.0<1;1,0>:ud   r128.2<0;1,0>:d 
        shr (8|M0)               r14.0<1>:ud   r28.0<1;1,0>:ud   r128.2<0;1,0>:d 
        shr (8|M0)               r6.0<1>:ud    r29.0<1;1,0>:ud   r128.2<0;1,0>:d 
        shl (8|M0)               r5.0<1>:d     r5.0<1;1,0>:d     4:w               {Compacted,I@5}
        shl (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     4:w               {Compacted,I@5}
        shl (8|M0)               r15.0<1>:d    r15.0<1;1,0>:d    4:w               {Compacted,I@5}
        shl (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    4:w               {Compacted,I@5}
        shl (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     4:w               {Compacted,I@5}
        and (8|M0)               r5.0<1>:d     r5.0<1;1,0>:d     269488144:d               {I@5}
        and (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     269488144:d               {I@5}
        and (8|M0)               r15.0<1>:d    r15.0<1;1,0>:d    269488144:d               {I@5}
        and (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    269488144:d               {I@5}
        shr (8|M0)               acc6.0<1>:ud  r19.0<1;1,0>:ud   r2.3<0;1,0>:d   
        bfn.0xF8 (8|M0)          r5.0<1>:ud    acc0.0<1;0>:ud    r121.7<0;0>:ud    r5.0<1>:ud       {I@5} // s0&s1|s2
        bfn.0xF8 (8|M0)          r16.0<1>:ud   acc2.0<1;0>:ud    r121.7<0;0>:ud    r4.0<1>:ud       {I@5} // s0&s1|s2
        shr (8|M0)               r24.0<1>:ud   r31.0<1;1,0>:ud   r128.2<0;1,0>:d 
        and (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     269488144:d              
        bfn.0xF8 (8|M0)          r19.0<1>:ud   acc4.0<1;0>:ud    r121.7<0;0>:ud    r15.0<1>:ud      {I@7} // s0&s1|s2
        mov (8|M0)               r4.0<4>:ub    r5.3<4;1,0>:ub                   {I@5}
        mov (8|M0)               r3.0<4>:ub    r16.1<4;1,0>:ub                  {I@5}
        bfn.0xF8 (8|M0)          r17.0<1>:ud   r9.0<1;0>:ud      r121.7<0;0>:ud    r14.0<1>:ud      // s0&s1|s2
        shl (8|M0)               r24.0<1>:d    r24.0<1;1,0>:d    4:w               {Compacted,I@6}
        shr (8|M0)               r34.0<1>:ud   r33.0<1;1,0>:ud   r128.2<0;1,0>:d 
        mov (8|M0)               r7.0<4>:ub    r5.2<4;1,0>:ub                   {$3.src}
        bfn.0xF8 (8|M0)          r18.0<1>:ud   acc6.0<1;0>:ud    r121.7<0;0>:ud    r6.0<1>:ud       {I@7} // s0&s1|s2
        mov (8|M0)               r8.0<2>:hf    r3.0<4;1,0>:ub                   {I@6}
        mov (8|M0)               r6.0<2>:hf    r4.0<4;1,0>:ub                   {I@1}
        mov (8|M0)               r3.0<4>:ub    r17.3<4;1,0>:ub                  {F@2}
        shr (8|M0)               acc0.0<1>:ud  r21.0<1;1,0>:ud   r2.3<0;1,0>:d   
        and (8|M0)               r24.0<1>:d    r24.0<1;1,0>:d    269488144:d              
        shl (8|M0)               r34.0<1>:d    r34.0<1;1,0>:d    4:w               {Compacted}
        mov (8|M0)               r27.0<2>:hf   r7.0<4;1,0>:ub                  
        mov (8|M0)               r10.0<4>:ub   r16.3<4;1,0>:ub                 
        mov (8|M0)               r27.1<2>:uw   r6.0<2;1,0>:uw                   {A@1}
        mov (8|M0)               r7.0<2>:hf    r3.0<4;1,0>:ub                   {I@6}
        mov (8|M0)               r6.0<4>:ub    r17.2<4;1,0>:ub                 
        mov (8|M0)               r3.0<4>:ub    r19.1<4;1,0>:ub                  {F@1}
        bfn.0xF8 (8|M0)          r20.0<1>:ud   acc0.0<1;0>:ud    r121.7<0;0>:ud    r24.0<1>:ud      {I@6} // s0&s1|s2
        shr (8|M0)               acc0.0<1>:ud  r23.0<1;1,0>:ud   r2.3<0;1,0>:d   
        shr (8|M0)               r25.0<1>:ud   r32.0<1;1,0>:ud   r128.2<0;1,0>:d 
        and (8|M0)               r34.0<1>:d    r34.0<1;1,0>:d    269488144:d               {I@7}
        mov (8|M0)               r28.0<2>:hf   r16.0<4;1,0>:ub                 
        mov (8|M0)               r11.0<2>:hf   r10.0<4;1,0>:ub                  {I@7}
        mov (8|M0)               r9.0<4>:ub    r16.2<4;1,0>:ub                 
        mov (8|M0)               r31.0<2>:hf   r6.0<4;1,0>:ub                   {I@7}
        mov (8|M0)               r28.1<2>:uw   r8.0<2;1,0>:uw                   {F@3}
        mov (8|M0)               r10.0<4>:ub   r18.2<4;1,0>:ub                  {F@2}
        mov (8|M0)               r6.0<2>:hf    r3.0<4;1,0>:ub                   {I@7}
        mov (8|M0)               r8.0<4>:ub    r18.1<4;1,0>:ub                 
        shr (8|M0)               acc2.0<1>:ud  r22.0<1;1,0>:ud   r2.3<0;1,0>:d   
        mov (8|M0)               r3.0<4>:ub    r20.3<4;1,0>:ub                  {A@1}
        shl (8|M0)               r25.0<1>:d    r25.0<1;1,0>:d    4:w               {Compacted,I@7}
        bfn.0xF8 (8|M0)          r22.0<1>:ud   acc0.0<1;0>:ud    r121.7<0;0>:ud    r34.0<1>:ud      {I@7} // s0&s1|s2
        mov (8|M0)               r23.0<4>:ub   r5.1<4;1,0>:ub                  
        mov (8|M0)               r29.0<2>:hf   r9.0<4;1,0>:ub                   {I@7}
        mov (8|M0)               r33.0<2>:hf   r10.0<4;1,0>:ub                  {I@7}
        mov (8|M0)               r34.0<2>:hf   r19.0<4;1,0>:ub                  {I@2}
        mov (8|M0)               r9.0<2>:hf    r8.0<4;1,0>:ub                  
        mov (8|M0)               r10.0<4>:ub   r20.2<4;1,0>:ub                  {F@3}
        mov (8|M0)               r34.1<2>:uw   r6.0<2;1,0>:uw                   {F@2}
        mov (8|M0)               r8.0<4>:ub    r19.3<4;1,0>:ub                  {F@1}
        mov (8|M0)               r6.0<2>:hf    r3.0<4;1,0>:ub                   {I@2}
        and (8|M0)               r25.0<1>:d    r25.0<1;1,0>:d    269488144:d              
        mov (8|M0)               r3.0<4>:ub    r22.1<4;1,0>:ub                  {F@1}
        mov (8|M0)               r32.0<2>:hf   r18.0<4;1,0>:ub                 
        mov (8|M0)               r31.1<2>:uw   r7.0<2;1,0>:uw                  
        mov (8|M0)               r35.0<2>:hf   r23.0<4;1,0>:ub                 
        mov (8|M0)               r37.0<2>:hf   r10.0<4;1,0>:ub                 
        mov (8|M0)               r32.1<2>:uw   r9.0<2;1,0>:uw                   {F@3}
        mov (8|M0)               r7.0<4>:ub    r19.2<4;1,0>:ub                 
        mov (8|M0)               r37.1<2>:uw   r6.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r9.0<2>:hf    r8.0<4;1,0>:ub                   {A@3}
        bfn.0xF8 (8|M0)          r21.0<1>:ud   acc2.0<1;0>:ud    r121.7<0;0>:ud    r25.0<1>:ud      // s0&s1|s2
        mov (8|M0)               r6.0<2>:hf    r3.0<4;1,0>:ub                   {I@2}
        mov (8|M0)               r26.0<2>:hf   r5.0<4;1,0>:ub                  
(W)     shl (1|M0)               r3.0<1>:d     r128.1<0;1,0>:d   4:w               {Compacted,F@2}
        mov (8|M0)               r26.1<2>:uw   r35.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r35.0<2>:hf   r7.0<4;1,0>:ub                   {I@1}
        mov (8|M0)               r40.0<2>:hf   r22.0<4;1,0>:ub                 
        mov (8|M0)               r35.1<2>:uw   r9.0<2;1,0>:uw                   {F@2}
        mov (8|M0)               r40.1<2>:uw   r6.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r9.0<4>:ub    r21.2<4;1,0>:ub                 
        mov (8|M0)               r4.0<4>:ub    r17.1<4;1,0>:ub                 
        addc (8|M0)              r6.0<1>:ud    r114.0<1;1,0>:ud  r3.0<0;1,0>:ud   {AccWrEn,Compacted}
        mov (8|M0)               r10.0<4>:ub   r22.2<4;1,0>:ub                 
        mov (8|M0)               r7.0<4>:ub    r21.1<4;1,0>:ub                 
        mov (8|M0)               r39.0<2>:hf   r9.0<4;1,0>:ub                   {I@5}
        mov (8|M0)               r5.0<2>:hf    r4.0<4;1,0>:ub                   {I@4}
        add (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud  r115.0<1;1,0>:ud {F@2}
        mov (8|M0)               r4.0<4>:ub    r18.3<4;1,0>:ub                  {F@1}
        mov (8|M0)               r41.0<2>:hf   r10.0<4;1,0>:ub                  {I@4}
        mov (8|M0)               r8.0<2>:hf    r7.0<4;1,0>:ub                   {I@3}
        mov (8|M0)               r30.0<2>:hf   r17.0<4;1,0>:ub                 
        shl (8|M0)               r10.0<1>:d    r6.0<1;1,0>:d     2:w               {Compacted,F@3}
        mov (8|M0)               r7.0<4>:ub    r22.3<4;1,0>:ub                  {F@2}
        mov (8|M0)               r30.1<2>:uw   r5.0<2;1,0>:uw                   {F@1}
        shl (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     2:w               {Compacted,I@5}
        shr (8|M0)               r6.0<1>:ud    r6.0<1;1,0>:ud    30:w              
        mov (8|M0)               r5.0<2>:hf    r4.0<4;1,0>:ub                   {A@3}
        mov (8|M0)               r38.0<2>:hf   r21.0<4;1,0>:ub                 
        mov (8|M0)               r4.0<4>:ub    r20.1<4;1,0>:ub                  {F@2}
        mov (8|M0)               r38.1<2>:uw   r8.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r8.0<2>:hf    r7.0<4;1,0>:ub                   {I@1}
        or (8|M0)                r9.0<1>:d     r9.0<1;1,0>:d     r6.0<1;1,0>:d    {Compacted}
        addc (8|M0)              r7.0<1>:ud    r113.3<0;1,0>:ud  r10.0<1;1,0>:ud  {AccWrEn,Compacted,F@1}
        mov (8|M0)               r33.1<2>:uw   r5.0<2;1,0>:uw                  
        mov (8|M0)               r5.0<2>:hf    r4.0<4;1,0>:ub                   {I@1}
        mov (8|M0)               r4.0<4>:ub    r21.3<4;1,0>:ub                  {F@1}
(W)     add (1|M0)               r2.3<1>:d     r128.3<0;1,0>:d   r118.5<0;1,0>:d 
        mov (8|M0)               r41.1<2>:uw   r8.0<2;1,0>:uw                  
        add3 (8|M0)              r8.0<1>:ud    acc0.0<1;0>:ud    r113.4<0;0>:ud    r9.0<1>:ud      
        mov (8|M0)               r36.0<2>:hf   r20.0<4;1,0>:ub                 
        mov (8|M0)               r36.1<2>:uw   r5.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r5.0<2>:hf    r4.0<4;1,0>:ub                   {A@1}
        mov (8|M0)               r29.1<2>:uw   r11.0<2;1,0>:uw                 
(W)     mov (1|M0)               r4.0<1>:ud    r2.3<0;1,0>:ud                   {F@1}
(W)     mov (1|M0)               r11.1<2>:d    r8.0<0;1,0>:d                   
(W)     mov (1|M0)               r11.0<2>:f    r7.0<0;1,0>:f                    {Compacted,I@3}
        mov (8|M0)               r39.1<2>:uw   r5.0<2;1,0>:uw                  
(W)     or (1|M0)                r5.0<1>:d     r2.3<0;1,0>:d     256:w               {Compacted}
(W)     send.slm (1|M0)          null     r4      r26:8   0x0            0x0200E704           {A@4,$6} // wr:1+8, rd:0; store.slm.d64x32t.a32
(W)     mov (1|M0)               r2.4<2>:d     r7.1<0;1,0>:d                   
        sync.nop                             null                             {Compacted,$6.src}
(W)     mov (2|M0)               r4.0<1>:f     r11.0<1;1,0>:f                   {Compacted,A@1}
(W)     mov (1|M0)               r2.5<2>:d     r8.1<0;1,0>:d                   
(W)     send.slm (1|M0)          null     r5      r34:8   0x0            0x0200E704           {A@3,$7} // wr:1+8, rd:0; store.slm.d64x32t.a32
(W)     mov (1|M0)               r5.1<2>:d     r8.2<0;1,0>:d                    {$7.src}
(W)     mov (1|M0)               r5.0<2>:d     r7.2<0;1,0>:d                   
        sync.nop                             null                             {Compacted,F@1}
(W)     send.ugm (1|M0)          r12      r4      null:0  0x0            0x0220D580           {$8} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (2|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@3}
(W)     mov (1|M0)               r2.5<2>:d     r8.3<0;1,0>:d                   
(W)     mov (1|M0)               r2.4<2>:d     r7.3<0;1,0>:d                   
(W)     mov (1|M0)               r4.1<2>:d     r8.4<0;1,0>:d                    {$8.src}
(W)     mov (1|M0)               r4.0<2>:d     r7.4<0;1,0>:d                   
(W)     mov (2|M0)               r6.0<1>:f     r5.0<1;1,0>:f                    {Compacted,A@6}
(W)     send.ugm (1|M0)          r14      r3      null:0  0x0            0x0220D580           {A@5,$9} // wr:1+0, rd:2; load.ugm.d32x16t.a64
        sync.nop                             null                             {Compacted,$9.src}
(W)     mov (2|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@3}
(W)     mov (1|M0)               r2.5<2>:d     r8.6<0;1,0>:d                   
(W)     mov (2|M0)               r5.0<1>:f     r4.0<1;1,0>:f                    {Compacted,A@3}
        sync.nop                             null                             {Compacted,F@2}
(W)     send.ugm (1|M0)          r9       r6      null:0  0x0            0x0220D580           {$10} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (1|M0)               r2.4<2>:d     r7.6<0;1,0>:d                   
(W)     send.ugm (1|M0)          r32      r3      null:0  0x0            0x0220D580           {A@3,$11} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (1|M0)               r4.1<2>:d     r8.7<0;1,0>:d                    {F@1}
(W)     mov (1|M0)               r4.0<2>:d     r7.7<0;1,0>:d                   
(W)     mov (1|M0)               r6.1<2>:d     r8.5<0;1,0>:d                    {$10.src}
(W)     mov (1|M0)               r6.0<2>:d     r7.5<0;1,0>:d                   
        sync.nop                             null                             {Compacted,$11.src}
(W)     mov (2|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@5}
        mov (8|M0)               r16.0<1>:f    r12.0<1;1,0>:f                   {Compacted,$8.dst}
(W)     send.ugm (1|M0)          r11      r5      null:0  0x0            0x0220D580           {A@1,$12} // wr:1+0, rd:2; load.ugm.d32x16t.a64
        sync.nop                             null                             {Compacted,$12.src}
(W)     mov (2|M0)               r5.0<1>:f     r4.0<1;1,0>:f                    {Compacted,A@4}
        mov (8|M0)               r24.0<1>:f    r13.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r17.0<1>:f    r14.0<1;1,0>:f                   {Compacted,$9.dst}
        mov (8|M0)               r25.0<1>:f    r15.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r18.0<1>:f    r9.0<1;1,0>:f                    {Compacted,$10.dst}
(W)     mov (2|M0)               r9.0<1>:f     r6.0<1;1,0>:f                    {Compacted,A@2}
        mov (8|M0)               r19.0<1>:f    r32.0<1;1,0>:f                   {Compacted,$11.dst}
        mov (8|M0)               r27.0<1>:f    r33.0<1;1,0>:f                   {Compacted}
(W)     send.ugm (1|M0)          r32      r3      null:0  0x0            0x0220D580           {A@1,$13} // wr:1+0, rd:2; load.ugm.d32x16t.a64
        mov (8|M0)               r26.0<1>:f    r10.0<1;1,0>:f                   {Compacted}
(W)     send.ugm (1|M0)          r13      r9      null:0  0x0            0x0220D580           {$14} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (8|M0)               r3.0<1>:f     7.826805e-03:f                               {$13.src}
(W)     or (1|M0)                r6.0<1>:d     r128.3<0;1,0>:d   8192:w              
        mov (8|M0)               r34.0<1>:d    r3.2<0;1,0>:d                    {F@1}
        mov (8|M0)               r35.0<1>:d    r3.3<0;1,0>:d                   
        mov (8|M0)               r36.0<1>:d    r3.4<0;1,0>:d                   
        mov (8|M0)               r37.0<1>:d    r3.5<0;1,0>:d                   
        mov (8|M0)               r38.0<1>:d    r3.6<0;1,0>:d                   
        mov (8|M0)               r39.0<1>:d    r3.7<0;1,0>:d                   
        mov (8|M0)               r48.0<1>:f    r3.0<0;1,0>:f                    {Compacted}
        mov (8|M0)               r49.0<1>:d    r3.1<0;1,0>:d                   
        mov (8|M0)               r50.0<1>:d    r3.2<0;1,0>:d                   
        mov (8|M0)               r51.0<1>:d    r3.3<0;1,0>:d                   
        mov (8|M0)               r52.0<1>:d    r3.4<0;1,0>:d                   
        mov (8|M0)               r53.0<1>:d    r3.5<0;1,0>:d                   
        mov (8|M0)               r54.0<1>:d    r3.6<0;1,0>:d                   
        mov (8|M0)               r55.0<1>:d    r3.7<0;1,0>:d                   
(W)     add3 (1|M0)              r9.0<1>:d     r6.0<0;0>:d       r118.6<0;0>:d     r113.6<0>:d      {$14.src}
        mov (8|M0)               r20.0<1>:f    r11.0<1;1,0>:f                   {Compacted,$12.dst}
(W)     send.ugm (1|M0)          r10      r5      null:0  0x0            0x0220D580           {A@1,$15} // wr:1+0, rd:2; load.ugm.d32x16t.a64
        mov (8|M0)               r28.0<1>:f    r12.0<1;1,0>:f                   {Compacted}
(W)     add3 (1|M0)              r12.0<1>:d    r128.3<0;0>:d     r118.7<0;0>:d     8448:w               {F@1}
        mov (8|M0)               r22.0<1>:f    r32.0<1;1,0>:f                   {Compacted,$13.dst}
        mov (8|M0)               r30.0<1>:f    r33.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r32.0<1>:f    r3.0<0;1,0>:f                    {Compacted}
        mov (8|M0)               r21.0<1>:f    r13.0<1;1,0>:f                   {Compacted,$14.dst}
        mov (8|M0)               r33.0<1>:d    r3.1<0;1,0>:d                    {F@3}
        mov (8|M0)               r29.0<1>:f    r14.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r23.0<1>:f    r10.0<1;1,0>:f                   {Compacted,$15.dst}
        mov (8|M0)               r31.0<1>:f    r11.0<1;1,0>:f                   {Compacted}
        add3 (8|M0)              r11.0<1>:d    r128.3<0;0>:d     r120.0<1;0>:d     17408:w               {F@1}
        sync.nop                             null                             {Compacted,I@2}
        dpas.8x8 (8|M0)          r40:f         null:f            r32:hf            r16.0:hf         {$0}
(W)     send.slm (1|M0)          null     r9      r16:8   0x0            0x0200E704           {$1} // wr:1+8, rd:0; store.slm.d64x32t.a32
(W)     send.slm (1|M0)          null     r12     r24:8   0x0            0x0200E704           {$2} // wr:1+8, rd:0; store.slm.d64x32t.a32
        dpas.8x8 (8|M0)          r40:f         r40:f             r48:hf            r24.0:hf         {$0}
(f1.1)  sel (8|M0)               acc0.0<1>:f   r41.0<1;1,0>:f    r40.0<1;1,0>:f   {$0.dst}
(W)     mov (1|M0)               f1.1<1>:uw    r206.8<0;1,0>:uw                 {F@1}
(f1.1)  sel (8|M0)               acc0.0<1>:f   r42.0<1;1,0>:f    acc0.0<1;1,0>:f 
(W)     mov (1|M0)               f1.1<1>:uw    r206.7<0;1,0>:uw                 {F@1}
(f1.1)  sel (8|M0)               acc0.0<1>:f   r43.0<1;1,0>:f    acc0.0<1;1,0>:f 
(W)     mov (1|M0)               f1.1<1>:uw    r206.6<0;1,0>:uw                 {F@1}
(f1.1)  sel (8|M0)               acc0.0<1>:f   r44.0<1;1,0>:f    acc0.0<1;1,0>:f 
(f1.0)  sel (8|M0)               acc0.0<1>:f   r45.0<1;1,0>:f    acc0.0<1;1,0>:f 
(f0.1)  sel (8|M0)               acc0.0<1>:f   r46.0<1;1,0>:f    acc0.0<1;1,0>:f 
(f0.0)  sel (8|M0)               r3.0<1>:f     r47.0<1;1,0>:f    acc0.0<1;1,0>:f 
        send.slm (8|M0)          null     r11     r3:1    0x0            0x02000504           {A@1,$3} // wr:1+1, rd:0; store.slm.d32.a32
        sync.nop                             null                             {Compacted,$2.src}
(W)     send.slm (1|M0)          r12      r112    null:0  0x0            0x0210001F           {$4} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r13.2<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r13.10<1>:ub  r112.11<0;1,0>:ub                {F@1}
(W)     mov (8|M0)               null<1>:ud    r12.0<1;1,0>:ud                  {$4.dst}
(W)     send.gtwy (1|M0)         null     r13     null:0  0x0            0x02000004           {A@2,$5} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     or (1|M0)                r2.4<1>:d     r128.3<0;1,0>:d   r121.1<0;1,0>:d 
(W)     add (1|M0)               r2.3<1>:d     r128.3<0;1,0>:d   r121.0<0;1,0>:d  {Compacted}
(W)     or (1|M0)                r4.0<1>:d     r121.1<0;1,0>:d   r6.0<0;1,0>:d    {Compacted}
(W)     bfn.0xFE (1|M0)          r7.0<1>:ud    r128.3<0;0>:ud    r121.1<0;0>:ud    r121.6<0>:ud     // s0|s1|s2
(W)     add (1|M0)               r128.1<1>:d   r128.1<0;1,0>:d   1:w               {Compacted}
        sync.nop                             null                             {Compacted,$1.src}
(W)     add (1|M0)               r9.0<1>:ud    r2.4<0;1,0>:d     8832:w               {I@5}
(W)     add (1|M0)               r10.0<1>:d    r2.4<0;1,0>:d     8960:w              
(W)     add (1|M0)               r5.0<1>:ud    r4.0<0;1,0>:ud    0x80:uw              {I@5}
(W)     send.slm (1|M0)          r14      r4      null:0  0x0            0x0240E500           {$6} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     add (1|M0)               r4.0<1>:ud    r2.4<0;1,0>:d     9088:w               {$6.src}
(W)     send.slm (1|M0)          r34      r9      null:0  0x0            0x0240E500           {A@4,$7} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     mov (1|M0)               r9.0<1>:ud    r2.3<0;1,0>:ud                   {$7.src}
(W)     send.slm (1|M0)          r38      r10     null:0  0x0            0x0240E500           {A@4,$8} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     send.slm (1|M0)          r18      r5      null:0  0x0            0x0240E500           {A@3,$9} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     send.slm (1|M0)          r42      r4      null:0  0x0            0x0240E500           {A@2,$10} // wr:1+0, rd:4; load.slm.d32x32t.a32
        add3 (8|M0)              r5.0<1>:d     r128.3<0;0>:d     r122.0<1;0>:d     17408:w               {$9.src}
        sync.nop                             null                             {Compacted,$8.src}
(W)     add (1|M0)               r10.0<1>:ud   r9.0<0;1,0>:ud    0x80:uw              {I@2}
(W)     send.slm (1|M0)          r47      r9      null:0  0x0            0x0240E500           {$11} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     or (1|M0)                r4.0<1>:d     r2.3<0;1,0>:d     256:w               {Compacted,$10.src}
(W)     add (1|M0)               r3.0<1>:ud    r7.0<0;1,0>:ud    0x80:uw              {$3.src}
        send.slm (8|M0)          r11      r5      null:0  0x0            0x02100500           {A@4,$12} // wr:1+0, rd:1; load.slm.d32.a32
(W)     send.slm (1|M0)          r51      r10     null:0  0x0            0x0240E500           {A@3,$13} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     send.slm (1|M0)          r22      r7      null:0  0x0            0x0240E500           {$14} // wr:1+0, rd:4; load.slm.d32x32t.a32
        sync.nop                             null                             {Compacted,$12.src}
(W)     add (1|M0)               r5.0<1>:ud    r4.0<0;1,0>:ud    0x80:uw              {I@2}
(W)     send.slm (1|M0)          r55      r4      null:0  0x0            0x0240E500           {$15} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     send.slm (1|M0)          r26      r3      null:0  0x0            0x0240E500           {A@2,$0} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     add (1|M0)               r8.0<1>:d     r2.4<0;1,0>:d     8704:w              
        add3 (8|M0)              r7.0<1>:d     r128.3<0;0>:d     r122.0<1;0>:d     17664:w               {$14.src}
(W)     send.slm (1|M0)          r59      r5      null:0  0x0            0x0240E500           {A@3,$1} // wr:1+0, rd:4; load.slm.d32x32t.a32
        add3 (8|M0)              r3.0<1>:d     r128.3<0;0>:d     r123.0<1;0>:d     16384:w               {$0.src}
(W)     add (1|M0)               r2.3<1>:d     r128.3<0;1,0>:d   r121.2<0;1,0>:d 
(W)     send.slm (1|M0)          r30      r8      null:0  0x0            0x0240E500           {A@4,$2} // wr:1+0, rd:4; load.slm.d32x32t.a32
        send.slm (8|M0)          r12      r7      null:0  0x0            0x02100500           {A@3,$3} // wr:1+0, rd:1; load.slm.d32.a32
        add3 (8|M0)              r8.0<1>:d     r128.3<0;0>:d     r123.0<1;0>:d     16896:w               {$2.src}
        sync.nop                             null                             {Compacted,$5.src}
        send.slm (8|M0)          r13      r3      null:0  0x0            0x02100500           {A@3,$4} // wr:1+0, rd:1; load.slm.d32.a32
        sync.allwr                           ($9,$11,$13)                
        dpas.8x8 (8|M0)          r63:f         null:f            r47:hf            r14.0:hf         {$6}
        sync.nop                             null                             {Compacted,$1.src}
(W)     mov (1|M0)               r5.0<1>:ud    r2.3<0;1,0>:ud                   {I@2}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r128.1<0;1,0>:ud  r113.5<0;1,0>:ud
        send.slm (8|M0)          r46      r8      null:0  0x0            0x02100500           {A@3,$5} // wr:1+0, rd:1; load.slm.d32.a32
(W)     send.slm (1|M0)          r72      r5      null:0  0x0            0x0240E500           {A@2,$9} // wr:1+0, rd:4; load.slm.d32x32t.a32
        sync.nop                             null                             {Compacted,$3.dst}
        add (8|M0)               r11.0<1>:f    r11.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted,$12.dst}
        sync.allwr                           ($0,$1,$6,$15)                
        dpas.8x8 (8|M0)          r63:f         r63:f             r55:hf            r22.0:hf         {$14}
        sync.allwr                           ($7,$14)                
        dpas.8x8 (8|M0)          r63:f         r63:f             r47:hf            r30.0:hf         {$2}
        sync.allwr                           ($8,$10)                
        dpas.8x8 (8|M0)          r63:f         r63:f             r55:hf            r38.0:hf         {$2}
        sync.nop                             null                             {Compacted,$2.dst}
        mad (8|M0)               acc0.0<1>:f   r185.0<1;0>:f     r13.0<1;0>:f      r63.0<1>:f       {Compacted,$4.dst}
        mad (8|M0)               acc1.0<1>:f   r186.0<1;0>:f     r13.0<1;0>:f      r64.0<1>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   r187.0<1;0>:f     r13.0<1;0>:f      r65.0<1>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r188.0<1;0>:f     r13.0<1;0>:f      r66.0<1>:f       {Compacted}
        mad (8|M0)               acc4.0<1>:f   r189.0<1;0>:f     r13.0<1;0>:f      r67.0<1>:f       {Compacted}
        mad (8|M0)               acc5.0<1>:f   r190.0<1;0>:f     r13.0<1;0>:f      r68.0<1>:f       {Compacted}
        mad (8|M0)               acc6.0<1>:f   r191.0<1;0>:f     r13.0<1;0>:f      r69.0<1>:f       {Compacted}
        mad (8|M0)               acc7.0<1>:f   r192.0<1;0>:f     r13.0<1;0>:f      r70.0<1>:f       {Compacted}
(W)     add (1|M0)               r63.0<1>:ud   r5.0<0;1,0>:ud    0x80:uw              {F@7}
        add3 (8|M0)              r5.0<1>:d     r128.3<0;0>:d     r125.0<1;0>:d     17664:w               {$9.src}
        mad (8|M0)               r185.0<1>:f   acc0.0<1;0>:f     r46.0<1;0>:f      r11.0<0>:f       {Compacted,$5.dst}
        mad (8|M0)               r186.0<1>:f   acc1.0<1;0>:f     r46.0<1;0>:f      r11.1<0>:f       {Compacted}
        mad (8|M0)               r187.0<1>:f   acc2.0<1;0>:f     r46.0<1;0>:f      r11.2<0>:f       {Compacted}
        mad (8|M0)               r188.0<1>:f   acc3.0<1;0>:f     r46.0<1;0>:f      r11.3<0>:f       {Compacted}
        mad (8|M0)               r189.0<1>:f   acc4.0<1;0>:f     r46.0<1;0>:f      r11.4<0>:f       {Compacted}
        mad (8|M0)               r190.0<1>:f   acc5.0<1;0>:f     r46.0<1;0>:f      r11.5<0>:f       {Compacted}
        mad (8|M0)               r191.0<1>:f   acc6.0<1;0>:f     r46.0<1;0>:f      r11.6<0>:f       {Compacted}
        mad (8|M0)               r192.0<1>:f   acc7.0<1;0>:f     r46.0<1;0>:f      r11.7<0>:f       {Compacted}
        sync.nop                             null                             {Compacted,I@2}
(W)     send.slm (1|M0)          r76      r63     null:0  0x0            0x0240E500           {$11} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     or (1|M0)                r3.0<1>:d     r2.3<0;1,0>:d     256:w               {Compacted}
        add3 (8|M0)              r8.0<1>:d     r128.3<0;0>:d     r124.0<1;0>:d     16384:w              
        sync.nop                             null                             {Compacted,I@3}
        send.slm (8|M0)          r65      r5      null:0  0x0            0x02100500           {$12} // wr:1+0, rd:1; load.slm.d32.a32
(W)     add (1|M0)               r5.0<1>:d     r6.0<0;1,0>:d     r121.3<0;1,0>:d  {Compacted,$12.src}
        add3 (8|M0)              r9.0<1>:d     r128.3<0;0>:d     r124.0<1;0>:d     16896:w              
(W)     add (1|M0)               r7.0<1>:ud    r3.0<0;1,0>:ud    0x80:uw              {I@4}
(W)     send.slm (1|M0)          r80      r3      null:0  0x0            0x0240E500           {$13} // wr:1+0, rd:4; load.slm.d32x32t.a32
        send.slm (8|M0)          r4       r8      null:0  0x0            0x02100500           {A@4,$14} // wr:1+0, rd:1; load.slm.d32.a32
        add3 (8|M0)              r12.0<1>:d    r128.3<0;0>:d     r125.0<1;0>:d     17408:w              
        send.slm (8|M0)          r10      r9      null:0  0x0            0x02100500           {A@3,$15} // wr:1+0, rd:1; load.slm.d32.a32
(W)     send.slm (1|M0)          r84      r7      null:0  0x0            0x0240E500           {A@2,$0} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     add (1|M0)               r2.3<1>:d     r128.3<0;1,0>:d   r121.3<0;1,0>:d 
        sync.nop                             null                             {Compacted,$11.dst}
        dpas.8x8 (8|M0)          r88:f         null:f            r72:hf            r14.0:hf         {$9}
        sync.nop                             null                             {Compacted,$9.src}
(W)     send.slm (1|M0)          r14      r5      null:0  0x0            0x0240E500           {$1} // wr:1+0, rd:4; load.slm.d32x32t.a32
        send.slm (8|M0)          r64      r12     null:0  0x0            0x02100500           {A@2,$2} // wr:1+0, rd:1; load.slm.d32.a32
        sync.allwr                           ($0,$9)                
        dpas.8x8 (8|M0)          r88:f         r88:f             r80:hf            r22.0:hf         {$13}
(W)     add (1|M0)               r22.0<1>:ud   r5.0<0;1,0>:ud    0x80:uw              {$13.src}
(W)     send.slm (1|M0)          r18      r22     null:0  0x0            0x0240E500           {A@1,$3} // wr:1+0, rd:4; load.slm.d32x32t.a32
        sync.allwr                           ($1,$3,$13)                
        dpas.8x8 (8|M0)          r96:f         null:f            r47:hf            r14.0:hf         {Atomic}
        dpas.8x8 (8|M0)          r88:f         r88:f             r72:hf            r30.0:hf         {$1}
        dpas.8x8 (8|M0)          r88:f         r88:f             r80:hf            r38.0:hf         {$1}
        sync.nop                             null                             {Compacted,$1.dst}
        mad (8|M0)               acc0.0<1>:f   r177.0<1;0>:f     r4.0<1;0>:f       r88.0<1>:f       {Compacted,$14.dst}
        mad (8|M0)               acc1.0<1>:f   r178.0<1;0>:f     r4.0<1;0>:f       r89.0<1>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   r179.0<1;0>:f     r4.0<1;0>:f       r90.0<1>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r180.0<1;0>:f     r4.0<1;0>:f       r91.0<1>:f       {Compacted}
        mad (8|M0)               acc4.0<1>:f   r181.0<1;0>:f     r4.0<1;0>:f       r92.0<1>:f       {Compacted}
        mad (8|M0)               acc5.0<1>:f   r182.0<1;0>:f     r4.0<1;0>:f       r93.0<1>:f       {Compacted}
        mad (8|M0)               acc6.0<1>:f   r183.0<1;0>:f     r4.0<1;0>:f       r94.0<1>:f       {Compacted}
        mad (8|M0)               acc7.0<1>:f   r184.0<1;0>:f     r4.0<1;0>:f       r95.0<1>:f       {Compacted}
        mad (8|M0)               r177.0<1>:f   acc0.0<1;0>:f     r10.0<1;0>:f      r11.0<0>:f       {Compacted,$15.dst}
        mad (8|M0)               r178.0<1>:f   acc1.0<1;0>:f     r10.0<1;0>:f      r11.1<0>:f       {Compacted}
        mad (8|M0)               r179.0<1>:f   acc2.0<1;0>:f     r10.0<1;0>:f      r11.2<0>:f       {Compacted}
        mad (8|M0)               r180.0<1>:f   acc3.0<1;0>:f     r10.0<1;0>:f      r11.3<0>:f       {Compacted}
        mad (8|M0)               r181.0<1>:f   acc4.0<1;0>:f     r10.0<1;0>:f      r11.4<0>:f       {Compacted}
        mad (8|M0)               r182.0<1>:f   acc5.0<1;0>:f     r10.0<1;0>:f      r11.5<0>:f       {Compacted}
        mad (8|M0)               r183.0<1>:f   acc6.0<1;0>:f     r10.0<1;0>:f      r11.6<0>:f       {Compacted}
        mad (8|M0)               r184.0<1>:f   acc7.0<1;0>:f     r10.0<1;0>:f      r11.7<0>:f       {Compacted}
(W)     or (1|M0)                r3.0<1>:d     r2.3<0;1,0>:d     8448:w              
        sync.nop                             null                             {Compacted,$2.dst}
        add (8|M0)               r12.0<1>:f    r64.0<1;1,0>:f    r65.0<1;1,0>:f   {Compacted,$12.dst}
        sync.nop                             null                             {Compacted,F@1}
        dpas.8x8 (8|M0)          r63:f         null:f            r72:hf            r14.0:hf         {$4}
(W)     add3 (1|M0)              r8.0<1>:d     r128.3<0;0>:d     r121.3<0;0>:d     8704:w              
(W)     add3 (1|M0)              r11.0<1>:d    r128.3<0;0>:d     r121.3<0;0>:d     8960:w              
(W)     add (1|M0)               r7.0<1>:ud    r3.0<0;1,0>:ud    0x80:uw              {I@3}
(W)     send.slm (1|M0)          r23      r3      null:0  0x0            0x0240E500           {$5} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     or (1|M0)                r14.0<1>:d    r121.4<0;1,0>:d   r6.0<0;1,0>:d    {Compacted,$4.src}
(W)     add (1|M0)               r9.0<1>:ud    r8.0<0;1,0>:ud    0x80:uw              {I@4}
(W)     send.slm (1|M0)          r31      r8      null:0  0x0            0x0240E500           {$6} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     send.slm (1|M0)          r27      r7      null:0  0x0            0x0240E500           {A@3,$7} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     add (1|M0)               r5.0<1>:ud    r11.0<0;1,0>:ud   0x80:uw             
(W)     send.slm (1|M0)          r88      r11     null:0  0x0            0x0240E500           {$8} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     send.slm (1|M0)          r35      r9      null:0  0x0            0x0240E500           {A@2,$9} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     add (1|M0)               r15.0<1>:ud   r14.0<0;1,0>:ud   0x80:uw             
(W)     or (1|M0)                r2.3<1>:d     r128.3<0;1,0>:d   r121.4<0;1,0>:d 
(W)     send.slm (1|M0)          r92      r5      null:0  0x0            0x0240E500           {A@3,$10} // wr:1+0, rd:4; load.slm.d32x32t.a32
        sync.allwr                           ($4,$5,$7)                
        dpas.8x8 (8|M0)          r96:f         r96:f             r55:hf            r23.0:hf         {Atomic}
        dpas.8x8 (8|M0)          r63:f         r63:f             r80:hf            r23.0:hf         {$4}
        sync.nop                             null                             {Compacted,$4.src}
(W)     send.slm (1|M0)          r23      r14     null:0  0x0            0x0240E500           {$11} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     send.slm (1|M0)          r27      r15     null:0  0x0            0x0240E500           {A@2,$12} // wr:1+0, rd:4; load.slm.d32x32t.a32
        sync.allwr                           ($4,$6,$9,$11,$12)                
        dpas.8x8 (8|M0)          r104:f        null:f            r72:hf            r23.0:hf         {Atomic}
        dpas.8x8 (8|M0)          r96:f         r96:f             r47:hf            r31.0:hf         {Atomic}
        dpas.8x8 (8|M0)          r63:f         r63:f             r72:hf            r31.0:hf         {$6}
        sync.allwr                           ($6,$8,$10)                
        dpas.8x8 (8|M0)          r96:f         r96:f             r55:hf            r88.0:hf         {Atomic}
        dpas.8x8 (8|M0)          r63:f         r63:f             r80:hf            r88.0:hf         {$8}
        mad (8|M0)               acc0.0<1>:f   r169.0<1;0>:f     r13.0<1;0>:f      r96.0<1>:f       {Compacted,$8.dst}
        mad (8|M0)               acc1.0<1>:f   r170.0<1;0>:f     r13.0<1;0>:f      r97.0<1>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   r171.0<1;0>:f     r13.0<1;0>:f      r98.0<1>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r172.0<1;0>:f     r13.0<1;0>:f      r99.0<1>:f       {Compacted}
        mad (8|M0)               acc4.0<1>:f   r173.0<1;0>:f     r13.0<1;0>:f      r100.0<1>:f      {Compacted}
        mad (8|M0)               acc5.0<1>:f   r174.0<1;0>:f     r13.0<1;0>:f      r101.0<1>:f      {Compacted}
        mad (8|M0)               acc6.0<1>:f   r175.0<1;0>:f     r13.0<1;0>:f      r102.0<1>:f      {Compacted}
        mad (8|M0)               acc7.0<1>:f   r176.0<1;0>:f     r13.0<1;0>:f      r103.0<1>:f      {Compacted}
        sync.nop                             null                             {Compacted,A@1}
        dpas.8x8 (8|M0)          r96:f         null:f            r47:hf            r23.0:hf         {$13}
        mad (8|M0)               r169.0<1>:f   acc0.0<1;0>:f     r46.0<1;0>:f      r12.0<0>:f       {Compacted}
        mad (8|M0)               r170.0<1>:f   acc1.0<1;0>:f     r46.0<1;0>:f      r12.1<0>:f       {Compacted}
        mad (8|M0)               r171.0<1>:f   acc2.0<1;0>:f     r46.0<1;0>:f      r12.2<0>:f       {Compacted}
        mad (8|M0)               r172.0<1>:f   acc3.0<1;0>:f     r46.0<1;0>:f      r12.3<0>:f       {Compacted}
        mad (8|M0)               r173.0<1>:f   acc4.0<1;0>:f     r46.0<1;0>:f      r12.4<0>:f       {Compacted}
        mad (8|M0)               r174.0<1>:f   acc5.0<1;0>:f     r46.0<1;0>:f      r12.5<0>:f       {Compacted}
        mad (8|M0)               r175.0<1>:f   acc6.0<1;0>:f     r46.0<1;0>:f      r12.6<0>:f       {Compacted}
        mad (8|M0)               r176.0<1>:f   acc7.0<1;0>:f     r46.0<1;0>:f      r12.7<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r161.0<1;0>:f     r4.0<1;0>:f       r63.0<1>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   r162.0<1;0>:f     r4.0<1;0>:f       r64.0<1>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   r163.0<1;0>:f     r4.0<1;0>:f       r65.0<1>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r164.0<1;0>:f     r4.0<1;0>:f       r66.0<1>:f       {Compacted}
        mad (8|M0)               acc4.0<1>:f   r165.0<1;0>:f     r4.0<1;0>:f       r67.0<1>:f       {Compacted}
        mad (8|M0)               acc5.0<1>:f   r166.0<1;0>:f     r4.0<1;0>:f       r68.0<1>:f       {Compacted}
        mad (8|M0)               acc6.0<1>:f   r167.0<1;0>:f     r4.0<1;0>:f       r69.0<1>:f       {Compacted}
        mad (8|M0)               acc7.0<1>:f   r168.0<1;0>:f     r4.0<1;0>:f       r70.0<1>:f       {Compacted}
        mad (8|M0)               r161.0<1>:f   acc0.0<1;0>:f     r10.0<1;0>:f      r12.0<0>:f       {Compacted}
        mad (8|M0)               r162.0<1>:f   acc1.0<1;0>:f     r10.0<1;0>:f      r12.1<0>:f       {Compacted}
        mad (8|M0)               r163.0<1>:f   acc2.0<1;0>:f     r10.0<1;0>:f      r12.2<0>:f       {Compacted}
        mad (8|M0)               r164.0<1>:f   acc3.0<1;0>:f     r10.0<1;0>:f      r12.3<0>:f       {Compacted}
        mad (8|M0)               r165.0<1>:f   acc4.0<1;0>:f     r10.0<1;0>:f      r12.4<0>:f       {Compacted}
        mad (8|M0)               r166.0<1>:f   acc5.0<1;0>:f     r10.0<1;0>:f      r12.5<0>:f       {Compacted}
        mad (8|M0)               r167.0<1>:f   acc6.0<1;0>:f     r10.0<1;0>:f      r12.6<0>:f       {Compacted}
        mad (8|M0)               r168.0<1>:f   acc7.0<1;0>:f     r10.0<1;0>:f      r12.7<0>:f       {Compacted}
(W)     bfn.0xFE (1|M0)          r3.0<1>:ud    r128.3<0;0>:ud    r121.4<0;0>:ud    r121.6<0>:ud     // s0|s1|s2
(W)     add (1|M0)               r8.0<1>:d     r2.3<0;1,0>:d     8704:w               {I@2}
(W)     add (1|M0)               r5.0<1>:ud    r2.3<0;1,0>:d     8832:w              
(W)     add (1|M0)               r9.0<1>:d     r2.3<0;1,0>:d     8960:w              
(W)     add (1|M0)               r11.0<1>:ud   r2.3<0;1,0>:d     9088:w              
(W)     add (1|M0)               r7.0<1>:ud    r3.0<0;1,0>:ud    0x80:uw              {I@5}
(W)     send.slm (1|M0)          r31      r3      null:0  0x0            0x0240E500           {$14} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     send.slm (1|M0)          r63      r8      null:0  0x0            0x0240E500           {A@5,$15} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     send.slm (1|M0)          r67      r5      null:0  0x0            0x0240E500           {A@4,$0} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     send.slm (1|M0)          r88      r9      null:0  0x0            0x0240E500           {A@3,$1} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     send.slm (1|M0)          r35      r7      null:0  0x0            0x0240E500           {A@1,$2} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     send.slm (1|M0)          r92      r11     null:0  0x0            0x0240E500           {$3} // wr:1+0, rd:4; load.slm.d32x32t.a32
        add3 (8|M0)              r12.0<1>:d    r128.3<0;0>:d     r126.0<1;0>:d     17408:w               {A@1}
        add3 (8|M0)              r3.0<1>:d     r128.3<0;0>:d     r126.0<1;0>:d     17664:w               {$14.src}
        add3 (8|M0)              r8.0<1>:d     r128.3<0;0>:d     r127.0<1;0>:d     17664:w               {$15.src}
        add3 (8|M0)              r7.0<1>:d     r128.3<0;0>:d     r127.0<1;0>:d     17408:w               {$2.src}
        send.slm (8|M0)          r14      r12     null:0  0x0            0x02100500           {A@4,$4} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r15      r3      null:0  0x0            0x02100500           {A@3,$5} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r17      r8      null:0  0x0            0x02100500           {A@2,$6} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r16      r7      null:0  0x0            0x02100500           {A@1,$7} // wr:1+0, rd:1; load.slm.d32.a32
        sync.allwr                           ($2,$13,$14)                
        dpas.8x8 (8|M0)          r96:f         r96:f             r55:hf            r31.0:hf         {Atomic}
        dpas.8x8 (8|M0)          r104:f        r104:f            r80:hf            r31.0:hf         {$13}
        sync.nop                             null                             {Compacted,$5.dst}
        add (8|M0)               r14.0<1>:f    r14.0<1;1,0>:f    r15.0<1;1,0>:f   {Compacted,$4.dst}
        sync.allwr                           ($0,$13,$15)                
        dpas.8x8 (8|M0)          r96:f         r96:f             r47:hf            r63.0:hf         {Atomic}
        dpas.8x8 (8|M0)          r104:f        r104:f            r72:hf            r63.0:hf         {$15}
        sync.allwr                           ($1,$3,$15)                
        dpas.8x8 (8|M0)          r96:f         r96:f             r55:hf            r88.0:hf         {Atomic}
        dpas.8x8 (8|M0)          r104:f        r104:f            r80:hf            r88.0:hf         {$1}
        mad (8|M0)               acc0.0<1>:f   r153.0<1;0>:f     r13.0<1;0>:f      r96.0<1>:f       {Compacted,$1.dst}
        mad (8|M0)               acc1.0<1>:f   r154.0<1;0>:f     r13.0<1;0>:f      r97.0<1>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   r155.0<1;0>:f     r13.0<1;0>:f      r98.0<1>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r156.0<1;0>:f     r13.0<1;0>:f      r99.0<1>:f       {Compacted}
        mad (8|M0)               acc4.0<1>:f   r157.0<1;0>:f     r13.0<1;0>:f      r100.0<1>:f      {Compacted}
        mad (8|M0)               acc5.0<1>:f   r158.0<1;0>:f     r13.0<1;0>:f      r101.0<1>:f      {Compacted}
        mad (8|M0)               acc6.0<1>:f   r159.0<1;0>:f     r13.0<1;0>:f      r102.0<1>:f      {Compacted}
        mad (8|M0)               acc7.0<1>:f   r160.0<1;0>:f     r13.0<1;0>:f      r103.0<1>:f      {Compacted}
        mad (8|M0)               r153.0<1>:f   acc0.0<1;0>:f     r46.0<1;0>:f      r14.0<0>:f       {Compacted,F@7}
        mad (8|M0)               r154.0<1>:f   acc1.0<1;0>:f     r46.0<1;0>:f      r14.1<0>:f       {Compacted}
        mad (8|M0)               r155.0<1>:f   acc2.0<1;0>:f     r46.0<1;0>:f      r14.2<0>:f       {Compacted}
        mad (8|M0)               r156.0<1>:f   acc3.0<1;0>:f     r46.0<1;0>:f      r14.3<0>:f       {Compacted}
        mad (8|M0)               r157.0<1>:f   acc4.0<1;0>:f     r46.0<1;0>:f      r14.4<0>:f       {Compacted}
        mad (8|M0)               r158.0<1>:f   acc5.0<1;0>:f     r46.0<1;0>:f      r14.5<0>:f       {Compacted}
        mad (8|M0)               r159.0<1>:f   acc6.0<1;0>:f     r46.0<1;0>:f      r14.6<0>:f       {Compacted}
        mad (8|M0)               r160.0<1>:f   acc7.0<1;0>:f     r46.0<1;0>:f      r14.7<0>:f       {Compacted}
(W)     add (1|M0)               r18.0<1>:d    r6.0<0;1,0>:d     r121.5<0;1,0>:d  {Compacted}
        mad (8|M0)               acc0.0<1>:f   r145.0<1;0>:f     r4.0<1;0>:f       r104.0<1>:f      {Compacted}
        mad (8|M0)               acc1.0<1>:f   r146.0<1;0>:f     r4.0<1;0>:f       r105.0<1>:f      {Compacted}
        mad (8|M0)               acc2.0<1>:f   r147.0<1;0>:f     r4.0<1;0>:f       r106.0<1>:f      {Compacted}
        mad (8|M0)               acc3.0<1>:f   r148.0<1;0>:f     r4.0<1;0>:f       r107.0<1>:f      {Compacted}
        mad (8|M0)               acc4.0<1>:f   r149.0<1;0>:f     r4.0<1;0>:f       r108.0<1>:f      {Compacted}
        mad (8|M0)               acc5.0<1>:f   r150.0<1;0>:f     r4.0<1;0>:f       r109.0<1>:f      {Compacted}
        mad (8|M0)               acc6.0<1>:f   r151.0<1;0>:f     r4.0<1;0>:f       r110.0<1>:f      {Compacted}
        mad (8|M0)               acc7.0<1>:f   r152.0<1;0>:f     r4.0<1;0>:f       r111.0<1>:f      {Compacted}
(W)     add3 (1|M0)              r6.0<1>:d     r128.3<0;0>:d     r121.5<0;0>:d     8960:w              
(W)     add (1|M0)               r27.0<1>:ud   r18.0<0;1,0>:ud   0x80:uw              {I@2}
(W)     send.slm (1|M0)          r19      r18     null:0  0x0            0x0240E500           {$8} // wr:1+0, rd:4; load.slm.d32x32t.a32
        mad (8|M0)               r145.0<1>:f   acc0.0<1;0>:f     r10.0<1;0>:f      r14.0<0>:f       {Compacted}
        mad (8|M0)               r146.0<1>:f   acc1.0<1;0>:f     r10.0<1;0>:f      r14.1<0>:f       {Compacted}
        mad (8|M0)               r147.0<1>:f   acc2.0<1;0>:f     r10.0<1;0>:f      r14.2<0>:f       {Compacted}
        mad (8|M0)               r148.0<1>:f   acc3.0<1;0>:f     r10.0<1;0>:f      r14.3<0>:f       {Compacted}
        mad (8|M0)               r149.0<1>:f   acc4.0<1;0>:f     r10.0<1;0>:f      r14.4<0>:f       {Compacted}
        mad (8|M0)               r150.0<1>:f   acc5.0<1;0>:f     r10.0<1;0>:f      r14.5<0>:f       {Compacted}
        mad (8|M0)               r151.0<1>:f   acc6.0<1;0>:f     r10.0<1;0>:f      r14.6<0>:f       {Compacted}
        mad (8|M0)               r152.0<1>:f   acc7.0<1;0>:f     r10.0<1;0>:f      r14.7<0>:f       {Compacted}
(W)     add3 (1|M0)              r5.0<1>:d     r128.3<0;0>:d     r121.5<0;0>:d     8448:w              
(W)     add3 (1|M0)              r3.0<1>:d     r128.3<0;0>:d     r121.5<0;0>:d     8704:w              
        sync.nop                             null                             {Compacted,I@3}
(W)     send.slm (1|M0)          r23      r27     null:0  0x0            0x0240E500           {$9} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     add (1|M0)               r8.0<1>:ud    r6.0<0;1,0>:ud    0x80:uw              {$6.src}
(W)     send.slm (1|M0)          r63      r6      null:0  0x0            0x0240E500           {$10} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     add (1|M0)               r9.0<1>:ud    r5.0<0;1,0>:ud    0x80:uw              {I@3}
(W)     send.slm (1|M0)          r28      r5      null:0  0x0            0x0240E500           {$11} // wr:1+0, rd:4; load.slm.d32x32t.a32
        sync.nop                             null                             {Compacted,$7.src}
(W)     add (1|M0)               r7.0<1>:ud    r3.0<0;1,0>:ud    0x80:uw              {I@3}
(W)     send.slm (1|M0)          r36      r3      null:0  0x0            0x0240E500           {$12} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     send.slm (1|M0)          r67      r8      null:0  0x0            0x0240E500           {A@3,$13} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     send.slm (1|M0)          r32      r9      null:0  0x0            0x0240E500           {A@2,$14} // wr:1+0, rd:4; load.slm.d32x32t.a32
        sync.nop                             null                             {Compacted,$7.dst}
        add (8|M0)               r11.0<1>:f    r16.0<1;1,0>:f    r17.0<1;1,0>:f   {Compacted,$6.dst}
        sync.nop                             null                             {Compacted,I@1}
(W)     send.slm (1|M0)          r40      r7      null:0  0x0            0x0240E500           {$15} // wr:1+0, rd:4; load.slm.d32x32t.a32
        sync.nop                             null                             {Compacted,$9.dst}
        dpas.8x8 (8|M0)          r88:f         null:f            r47:hf            r19.0:hf         {$8}
        sync.allwr                           ($8,$14)                
        dpas.8x8 (8|M0)          r88:f         r88:f             r55:hf            r28.0:hf         {$11}
        sync.allwr                           ($11,$12,$15)                
        dpas.8x8 (8|M0)          r88:f         r88:f             r47:hf            r36.0:hf         {Atomic}
        dpas.8x8 (8|M0)          r47:f         null:f            r72:hf            r19.0:hf         {$12}
        sync.allwr                           ($10,$12,$13)                
        dpas.8x8 (8|M0)          r88:f         r88:f             r55:hf            r63.0:hf         {Atomic}
        dpas.8x8 (8|M0)          r47:f         r47:f             r80:hf            r28.0:hf         {$10}
        mad (8|M0)               acc0.0<1>:f   r137.0<1;0>:f     r13.0<1;0>:f      r88.0<1>:f       {Compacted,$10.dst}
        mad (8|M0)               acc1.0<1>:f   r138.0<1;0>:f     r13.0<1;0>:f      r89.0<1>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   r139.0<1;0>:f     r13.0<1;0>:f      r90.0<1>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r140.0<1;0>:f     r13.0<1;0>:f      r91.0<1>:f       {Compacted}
        mad (8|M0)               acc4.0<1>:f   r141.0<1;0>:f     r13.0<1;0>:f      r92.0<1>:f       {Compacted}
        mad (8|M0)               acc5.0<1>:f   r142.0<1;0>:f     r13.0<1;0>:f      r93.0<1>:f       {Compacted}
        mad (8|M0)               acc6.0<1>:f   r143.0<1;0>:f     r13.0<1;0>:f      r94.0<1>:f       {Compacted}
        mad (8|M0)               acc7.0<1>:f   r144.0<1;0>:f     r13.0<1;0>:f      r95.0<1>:f       {Compacted}
        dpas.8x8 (8|M0)          r47:f         r47:f             r72:hf            r36.0:hf         {$0}
        mad (8|M0)               r137.0<1>:f   acc0.0<1;0>:f     r46.0<1;0>:f      r11.0<0>:f       {Compacted,F@7}
        mad (8|M0)               r138.0<1>:f   acc1.0<1;0>:f     r46.0<1;0>:f      r11.1<0>:f       {Compacted}
        mad (8|M0)               r139.0<1>:f   acc2.0<1;0>:f     r46.0<1;0>:f      r11.2<0>:f       {Compacted}
        mad (8|M0)               r140.0<1>:f   acc3.0<1;0>:f     r46.0<1;0>:f      r11.3<0>:f       {Compacted}
        mad (8|M0)               r141.0<1>:f   acc4.0<1;0>:f     r46.0<1;0>:f      r11.4<0>:f       {Compacted}
        mad (8|M0)               r142.0<1>:f   acc5.0<1;0>:f     r46.0<1;0>:f      r11.5<0>:f       {Compacted}
        mad (8|M0)               r143.0<1>:f   acc6.0<1;0>:f     r46.0<1;0>:f      r11.6<0>:f       {Compacted}
        mad (8|M0)               r144.0<1>:f   acc7.0<1;0>:f     r46.0<1;0>:f      r11.7<0>:f       {Compacted}
        dpas.8x8 (8|M0)          r47:f         r47:f             r80:hf            r63.0:hf         {$0}
        mad (8|M0)               acc0.0<1>:f   r129.0<1;0>:f     r4.0<1;0>:f       r47.0<1>:f       {Compacted,$0.dst}
        mad (8|M0)               acc1.0<1>:f   r130.0<1;0>:f     r4.0<1;0>:f       r48.0<1>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   r131.0<1;0>:f     r4.0<1;0>:f       r49.0<1>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r132.0<1;0>:f     r4.0<1;0>:f       r50.0<1>:f       {Compacted}
        mad (8|M0)               acc4.0<1>:f   r133.0<1;0>:f     r4.0<1;0>:f       r51.0<1>:f       {Compacted}
        mad (8|M0)               acc5.0<1>:f   r134.0<1;0>:f     r4.0<1;0>:f       r52.0<1>:f       {Compacted}
        mad (8|M0)               acc6.0<1>:f   r135.0<1;0>:f     r4.0<1;0>:f       r53.0<1>:f       {Compacted}
        mad (8|M0)               acc7.0<1>:f   r136.0<1;0>:f     r4.0<1;0>:f       r54.0<1>:f       {Compacted}
        mad (8|M0)               r129.0<1>:f   acc0.0<1;0>:f     r10.0<1;0>:f      r11.0<0>:f       {Compacted}
        mad (8|M0)               r130.0<1>:f   acc1.0<1;0>:f     r10.0<1;0>:f      r11.1<0>:f       {Compacted}
        mad (8|M0)               r131.0<1>:f   acc2.0<1;0>:f     r10.0<1;0>:f      r11.2<0>:f       {Compacted}
        mad (8|M0)               r132.0<1>:f   acc3.0<1;0>:f     r10.0<1;0>:f      r11.3<0>:f       {Compacted}
        mad (8|M0)               r133.0<1>:f   acc4.0<1;0>:f     r10.0<1;0>:f      r11.4<0>:f       {Compacted}
        mad (8|M0)               r134.0<1>:f   acc5.0<1;0>:f     r10.0<1;0>:f      r11.5<0>:f       {Compacted}
        mad (8|M0)               r135.0<1>:f   acc6.0<1;0>:f     r10.0<1;0>:f      r11.6<0>:f       {Compacted}
        mad (8|M0)               r136.0<1>:f   acc7.0<1;0>:f     r10.0<1;0>:f      r11.7<0>:f       {Compacted}
(f1.1)  goto.b (8|M0)                        L9656                  L1880                
L9656:
        join (8|M0)                          L24360                                
L9672:
(W)     shl (1|M0)               r2.3<1>:d     r113.2<0;1,0>:d   2:w              
(W)     or (1|M0)                r128.6<1>:d   r113.7<0;1,0>:d   r113.1<0;1,0>:d 
(W)     shr (1|M0)               r2.4<1>:ud    r113.2<0;1,0>:ud  30:w              
(W)     addc (1|M0)              r204.0<1>:ud  r2.3<0;1,0>:ud    r1.6<0;1,0>:ud   {AccWrEn,A@3}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r128.6<0;1,0>:ud  r2.0<0;1,0>:ud   {I@3}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r128.5<1>:ud  r3.0<0;0>:ud      r2.4<0;0>:ud      r1.7<0>:ud       {I@1}
(~f1.0) goto (8|M0)                          L24360                  L24360                
L9792:
(W)     shl (1|M0)               r2.3<1>:d     r118.0<0;1,0>:d   5:w               {Compacted}
(W)     add (1|M0)               r128.7<1>:d   r2.0<0;1,0>:d     -r128.6<0;1,0>:d
(W)     addc (1|M0)              r205.0<1>:ud  r204.0<0;1,0>:ud  r2.3<0;1,0>:ud   {AccWrEn,I@2}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r128.7<0;1,0>:ud  0x1:uw              {I@2}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r128.6<0;1,0>:ud  r2.4<0;1,0>:uw  
(W)     mach (1|M0)              r5.0<1>:ud    r128.6<0;1,0>:ud  r2.2<0;1,0>:ud   {AccWrEn}
(W)     add (1|M0)               r204.1<1>:ud  r3.0<0;1,0>:ud    r128.5<0;1,0>:ud {I@3}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r6.1<1>:d     r5.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r204.2<1>:d   r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r6.0<1>:ud    r4.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r205.0<0;1,0>:ud  r204.2<0;1,0>:ud {AccWrEn,I@2}
(W)     or (1|M0)                r204.3<1>:d   r6.1<0;1,0>:d     r6.0<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r2.4<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r2.5<2>:ud    r8.0<0;0>:ud      r204.1<0;0>:ud    r204.3<0>:ud     {I@2}
(W)     mov (2|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r3      r185:1  0x0            0x0200B784           {A@1,$1} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f1.0) goto (8|M0)                          L11648                  L11648                
L10064:
(W)     or (1|M0)                r2.3<1>:d     r128.6<0;1,0>:d   1:w              
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r128.7<0;1,0>:d   2:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$1.src}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r205.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r204.1<0;0>:ud    r6.0<0>:ud       {I@2}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r186:1  0x0            0x0200B784           {A@1,$2} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(f0.1)  goto (8|M0)                          L11648                  L11648                
L10288:
(W)     or (1|M0)                r2.3<1>:d     r128.6<0;1,0>:d   2:w              
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r128.7<0;1,0>:ud  0x3:uw             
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
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r204.1<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$2.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r187:1  0x0            0x0200B784           {A@1,$3} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f0.0) goto (8|M0)                          L11648                  L11648                
L10520:
(W)     or (1|M0)                r2.3<1>:d     r128.6<0;1,0>:d   3:w              
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r128.7<0;1,0>:d   4:w              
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
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r204.1<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$3.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r188:1  0x0            0x0200B784           {A@1,$4} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(f1.1)  goto (8|M0)                          L11648                  L11648                
L10752:
(W)     or (1|M0)                r2.3<1>:d     r128.6<0;1,0>:d   4:w              
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r128.7<0;1,0>:ud  0x5:uw             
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
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r204.1<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$4.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r189:1  0x0            0x0200B784           {A@1,$5} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f0.1) goto (8|M0)                          L11648                  L11648                
L10984:
(W)     or (1|M0)                r2.3<1>:d     r128.6<0;1,0>:d   5:w              
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r128.7<0;1,0>:d   6:w              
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
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r204.1<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$5.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r190:1  0x0            0x0200B784           {A@1,$6} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(f0.0)  goto (8|M0)                          L11648                  L11648                
L11216:
(W)     or (1|M0)                r2.3<1>:d     r128.6<0;1,0>:d   6:w              
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r128.7<0;1,0>:ud  0x7:uw             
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
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r204.1<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$6.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r191:1  0x0            0x0200B784           {A@1,$7} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f1.1) goto (8|M0)                          L11648                  L11648                
L11448:
(W)     or (1|M0)                r2.3<1>:d     r128.6<0;1,0>:d   7:w              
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
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r204.1<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$7.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r192:1  0x0            0x0200B784           {A@1,$8} // wr:1+1, rd:0; store.ugm.d64x4t.a64
L11648:
        join (8|M0)                          L24360                                
L11664:
(W)     shl (1|M0)               r2.3<1>:d     r118.1<0;1,0>:d   5:w              
(W)     addc (1|M0)              r206.0<1>:ud  r204.0<0;1,0>:ud  r2.3<0;1,0>:ud   {AccWrEn,I@1}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$1.src}
(W)     addc (1|M0)              r4.0<1>:ud    r206.0<0;1,0>:ud  r204.2<0;1,0>:ud {AccWrEn,I@2}
(W)     add (1|M0)               r204.4<1>:ud  r3.0<0;1,0>:ud    r128.5<0;1,0>:ud {I@2}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r4.2<2>:d     r4.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r4.3<2>:ud    r5.0<0;0>:ud      r204.4<0;0>:ud    r204.3<0>:ud     {I@2}
(W)     mov (2|M0)               r6.0<1>:ud    r4.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r6      r177:1  0x0            0x0200B784           {A@1,$9} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f1.0) goto (8|M0)                          L13432                  L13432                
L11824:
(W)     or (1|M0)                r2.3<1>:d     r128.6<0;1,0>:d   1:w              
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r128.7<0;1,0>:d   2:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r206.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
        sync.nop                             null                             {Compacted,$9.src}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r204.4<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.allrd                           ($2,$3,$4,$5,$6,$7,$8)                
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r178:1  0x0            0x0200B784           {A@1,$10} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(f0.1)  goto (8|M0)                          L13432                  L13432                
L12072:
(W)     or (1|M0)                r2.3<1>:d     r128.6<0;1,0>:d   2:w              
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r128.7<0;1,0>:ud  0x3:uw             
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
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r204.4<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$10.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r179:1  0x0            0x0200B784           {A@1,$11} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f0.0) goto (8|M0)                          L13432                  L13432                
L12304:
(W)     or (1|M0)                r2.3<1>:d     r128.6<0;1,0>:d   3:w              
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r128.7<0;1,0>:d   4:w              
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
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r204.4<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$11.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r180:1  0x0            0x0200B784           {A@1,$12} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(f1.1)  goto (8|M0)                          L13432                  L13432                
L12536:
(W)     or (1|M0)                r2.3<1>:d     r128.6<0;1,0>:d   4:w              
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r128.7<0;1,0>:ud  0x5:uw             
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
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r204.4<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$12.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r181:1  0x0            0x0200B784           {A@1,$13} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f1.0) goto (8|M0)                          L13432                  L13432                
L12768:
(W)     or (1|M0)                r2.3<1>:d     r128.6<0;1,0>:d   5:w              
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r128.7<0;1,0>:d   6:w              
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
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r204.4<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$13.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r182:1  0x0            0x0200B784           {A@1,$14} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(f0.1)  goto (8|M0)                          L13432                  L13432                
L13000:
(W)     or (1|M0)                r2.3<1>:d     r128.6<0;1,0>:d   6:w              
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r128.7<0;1,0>:ud  0x7:uw             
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
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r204.4<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$14.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r183:1  0x0            0x0200B784           {A@1,$15} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f0.0) goto (8|M0)                          L13432                  L13432                
L13232:
(W)     or (1|M0)                r2.3<1>:d     r128.6<0;1,0>:d   7:w              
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
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r204.4<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$15.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r184:1  0x0            0x0200B784           {A@1,$0} // wr:1+1, rd:0; store.ugm.d64x4t.a64
L13432:
        join (8|M0)                          L24360                                
L13448:
(W)     or (1|M0)                r204.5<1>:d   r118.2<0;1,0>:d   r113.1<0;1,0>:d 
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r204.5<0;1,0>:ud  r2.0<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L24360                  L24360                
L13496:
(W)     mul (1|M0)               acc0.0<1>:ud  r204.5<0;1,0>:ud  r2.4<0;1,0>:uw  
(W)     add (1|M0)               r204.6<1>:d   r2.0<0;1,0>:d     -r204.5<0;1,0>:d
(W)     mach (1|M0)              r4.0<1>:ud    r204.5<0;1,0>:ud  r2.2<0;1,0>:ud   {AccWrEn}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r204.6<0;1,0>:ud  0x1:uw              {I@2}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r2.4<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r204.7<1>:d   r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.3<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r5.0<1>:ud    r205.0<0;1,0>:ud  r204.7<0;1,0>:ud {AccWrEn,I@2}
(W)     or (1|M0)                r205.1<1>:d   r2.4<0;1,0>:d     r2.3<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$9.src}
(W)     mov (1|M0)               r5.2<2>:d     r5.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r5.3<2>:ud    r6.0<0;0>:ud      r204.1<0;0>:ud    r205.1<0>:ud     {I@2}
(W)     mov (2|M0)               r7.0<1>:ud    r5.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r7      r169:1  0x0            0x0200B784           {A@1,$1} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f0.1) goto (8|M0)                          L15328                  L15328                
L13720:
(W)     or (1|M0)                r2.3<1>:d     r204.5<0;1,0>:d   1:w              
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r204.6<0;1,0>:d   2:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        sync.nop                             null                             {Compacted,$1.src}
(W)     addc (1|M0)              r7.0<1>:ud    r205.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r204.1<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.allrd                           ($0,$2,$3,$4,$5,$6,$7,$8,$10,$11,$12,$13,$14,$15)                
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r170:1  0x0            0x0200B784           {A@1,$9} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(f1.0)  goto (8|M0)                          L15328                  L15328                
L13968:
(W)     or (1|M0)                r2.3<1>:d     r204.5<0;1,0>:d   2:w              
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r204.6<0;1,0>:ud  0x3:uw             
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
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r204.1<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$9.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r171:1  0x0            0x0200B784           {A@1,$2} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f0.0) goto (8|M0)                          L15328                  L15328                
L14200:
(W)     or (1|M0)                r2.3<1>:d     r204.5<0;1,0>:d   3:w              
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r204.6<0;1,0>:d   4:w              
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
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r204.1<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$2.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r172:1  0x0            0x0200B784           {A@1,$3} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(f1.1)  goto (8|M0)                          L15328                  L15328                
L14432:
(W)     or (1|M0)                r2.3<1>:d     r204.5<0;1,0>:d   4:w              
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r204.6<0;1,0>:ud  0x5:uw             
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
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r204.1<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$3.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r173:1  0x0            0x0200B784           {A@1,$4} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f1.0) goto (8|M0)                          L15328                  L15328                
L14664:
(W)     or (1|M0)                r2.3<1>:d     r204.5<0;1,0>:d   5:w              
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r204.6<0;1,0>:d   6:w              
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
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r204.1<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$4.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r174:1  0x0            0x0200B784           {A@1,$5} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(f0.0)  goto (8|M0)                          L15328                  L15328                
L14896:
(W)     or (1|M0)                r2.3<1>:d     r204.5<0;1,0>:d   6:w              
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r204.6<0;1,0>:ud  0x7:uw             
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
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r204.1<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$5.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r175:1  0x0            0x0200B784           {A@1,$6} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f1.1) goto (8|M0)                          L15328                  L15328                
L15128:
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
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r204.1<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$6.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r176:1  0x0            0x0200B784           {A@1,$7} // wr:1+1, rd:0; store.ugm.d64x4t.a64
L15328:
        join (8|M0)                          L24360                                
L15344:
(W)     addc (1|M0)              r3.0<1>:ud    r206.0<0;1,0>:ud  r204.7<0;1,0>:ud {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r2.4<2>:d     r3.0<0;1,0>:d                    {I@2}
(W)     add3 (1|M0)              r2.5<2>:ud    r4.0<0;0>:ud      r204.4<0;0>:ud    r205.1<0>:ud     {I@2}
(W)     mov (2|M0)               r5.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r5      r161:1  0x0            0x0200B784           {A@1,$8} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f0.1) goto (8|M0)                          L17064                  L17064                
L15448:
(W)     or (1|M0)                r2.3<1>:d     r204.5<0;1,0>:d   1:w              
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r204.6<0;1,0>:d   2:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$8.src}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        sync.nop                             null                             {Compacted,$1.src}
(W)     addc (1|M0)              r7.0<1>:ud    r206.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r204.4<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.allrd                           ($0,$2,$3,$4,$5,$6,$7,$9,$10,$11,$12,$13,$14,$15)                
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r162:1  0x0            0x0200B784           {A@1,$10} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(f1.0)  goto (8|M0)                          L17064                  L17064                
L15704:
(W)     or (1|M0)                r2.3<1>:d     r204.5<0;1,0>:d   2:w              
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r204.6<0;1,0>:ud  0x3:uw             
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
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r204.4<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$10.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r163:1  0x0            0x0200B784           {A@1,$11} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f0.1) goto (8|M0)                          L17064                  L17064                
L15936:
(W)     or (1|M0)                r2.3<1>:d     r204.5<0;1,0>:d   3:w              
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r204.6<0;1,0>:d   4:w              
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
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r204.4<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$11.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r164:1  0x0            0x0200B784           {A@1,$12} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(f0.0)  goto (8|M0)                          L17064                  L17064                
L16168:
(W)     or (1|M0)                r2.3<1>:d     r204.5<0;1,0>:d   4:w              
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r204.6<0;1,0>:ud  0x5:uw             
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
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r204.4<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$12.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r165:1  0x0            0x0200B784           {A@1,$13} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f1.1) goto (8|M0)                          L17064                  L17064                
L16400:
(W)     or (1|M0)                r2.3<1>:d     r204.5<0;1,0>:d   5:w              
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r204.6<0;1,0>:d   6:w              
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
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r204.4<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$13.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r166:1  0x0            0x0200B784           {A@1,$14} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(f1.0)  goto (8|M0)                          L17064                  L17064                
L16632:
(W)     or (1|M0)                r2.3<1>:d     r204.5<0;1,0>:d   6:w              
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r204.6<0;1,0>:ud  0x7:uw             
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
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r204.4<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$14.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r167:1  0x0            0x0200B784           {A@1,$15} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f0.1) goto (8|M0)                          L17064                  L17064                
L16864:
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
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r204.4<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$15.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r168:1  0x0            0x0200B784           {A@1,$0} // wr:1+1, rd:0; store.ugm.d64x4t.a64
L17064:
        join (8|M0)                          L24360                                
L17080:
(W)     or (1|M0)                r205.2<1>:d   r118.3<0;1,0>:d   r113.1<0;1,0>:d 
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r205.2<0;1,0>:ud  r2.0<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L24360                  L24360                
L17128:
(W)     mul (1|M0)               acc0.0<1>:ud  r205.2<0;1,0>:ud  r2.4<0;1,0>:uw  
(W)     add (1|M0)               r205.3<1>:d   r2.0<0;1,0>:d     -r205.2<0;1,0>:d
(W)     mach (1|M0)              r4.0<1>:ud    r205.2<0;1,0>:ud  r2.2<0;1,0>:ud   {AccWrEn}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r205.3<0;1,0>:ud  0x1:uw              {I@2}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r2.4<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r205.4<1>:d   r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.3<1>:ud    r3.0<0;1,0>:ud    30:w              
        sync.nop                             null                             {Compacted,$8.src}
(W)     addc (1|M0)              r5.0<1>:ud    r205.0<0;1,0>:ud  r205.4<0;1,0>:ud {AccWrEn,I@2}
(W)     or (1|M0)                r205.5<1>:d   r2.4<0;1,0>:d     r2.3<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r5.2<2>:d     r5.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r5.3<2>:ud    r6.0<0;0>:ud      r204.1<0;0>:ud    r205.5<0>:ud     {I@2}
        sync.nop                             null                             {Compacted,$1.src}
(W)     mov (2|M0)               r7.0<1>:ud    r5.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r7      r153:1  0x0            0x0200B784           {A@1,$1} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f0.0) goto (8|M0)                          L18976                  L18976                
L17368:
(W)     or (1|M0)                r2.3<1>:d     r205.2<0;1,0>:d   1:w              
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r205.3<0;1,0>:d   2:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        sync.nop                             null                             {Compacted,$1.src}
(W)     addc (1|M0)              r7.0<1>:ud    r205.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r204.1<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.allrd                           ($0,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r154:1  0x0            0x0200B784           {A@1,$9} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(f1.1)  goto (8|M0)                          L18976                  L18976                
L17616:
(W)     or (1|M0)                r2.3<1>:d     r205.2<0;1,0>:d   2:w              
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r205.3<0;1,0>:ud  0x3:uw             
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
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r204.1<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$9.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r155:1  0x0            0x0200B784           {A@1,$2} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f1.0) goto (8|M0)                          L18976                  L18976                
L17848:
(W)     or (1|M0)                r2.3<1>:d     r205.2<0;1,0>:d   3:w              
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r205.3<0;1,0>:d   4:w              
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
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r204.1<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$2.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r156:1  0x0            0x0200B784           {A@1,$3} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(f0.1)  goto (8|M0)                          L18976                  L18976                
L18080:
(W)     or (1|M0)                r2.3<1>:d     r205.2<0;1,0>:d   4:w              
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r205.3<0;1,0>:ud  0x5:uw             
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
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r204.1<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$3.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r157:1  0x0            0x0200B784           {A@1,$4} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f1.1) goto (8|M0)                          L18976                  L18976                
L18312:
(W)     or (1|M0)                r2.3<1>:d     r205.2<0;1,0>:d   5:w              
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r205.3<0;1,0>:d   6:w              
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
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r204.1<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$4.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r158:1  0x0            0x0200B784           {A@1,$5} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(f1.0)  goto (8|M0)                          L18976                  L18976                
L18544:
(W)     or (1|M0)                r2.3<1>:d     r205.2<0;1,0>:d   6:w              
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r205.3<0;1,0>:ud  0x7:uw             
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
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r204.1<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$5.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r159:1  0x0            0x0200B784           {A@1,$6} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f0.1) goto (8|M0)                          L18976                  L18976                
L18776:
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
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r204.1<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$6.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r160:1  0x0            0x0200B784           {A@1,$7} // wr:1+1, rd:0; store.ugm.d64x4t.a64
L18976:
        join (8|M0)                          L24360                                
L18992:
(W)     addc (1|M0)              r3.0<1>:ud    r206.0<0;1,0>:ud  r205.4<0;1,0>:ud {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r2.4<2>:d     r3.0<0;1,0>:d                    {I@2}
(W)     add3 (1|M0)              r2.5<2>:ud    r4.0<0;0>:ud      r204.4<0;0>:ud    r205.5<0>:ud     {I@2}
(W)     mov (2|M0)               r5.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r5      r145:1  0x0            0x0200B784           {A@1,$8} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f0.0) goto (8|M0)                          L20712                  L20712                
L19096:
(W)     or (1|M0)                r2.3<1>:d     r205.2<0;1,0>:d   1:w              
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r205.3<0;1,0>:d   2:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$8.src}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        sync.nop                             null                             {Compacted,$1.src}
(W)     addc (1|M0)              r7.0<1>:ud    r206.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r204.4<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.allrd                           ($0,$2,$3,$4,$5,$6,$7,$9,$10,$11,$12,$13,$14,$15)                
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r146:1  0x0            0x0200B784           {A@1,$10} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(f0.0)  goto (8|M0)                          L20712                  L20712                
L19352:
(W)     or (1|M0)                r2.3<1>:d     r205.2<0;1,0>:d   2:w              
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r205.3<0;1,0>:ud  0x3:uw             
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
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r204.4<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$10.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r147:1  0x0            0x0200B784           {A@1,$11} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f1.1) goto (8|M0)                          L20712                  L20712                
L19584:
(W)     or (1|M0)                r2.3<1>:d     r205.2<0;1,0>:d   3:w              
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r205.3<0;1,0>:d   4:w              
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
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r204.4<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$11.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r148:1  0x0            0x0200B784           {A@1,$12} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(f1.0)  goto (8|M0)                          L20712                  L20712                
L19816:
(W)     or (1|M0)                r2.3<1>:d     r205.2<0;1,0>:d   4:w              
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r205.3<0;1,0>:ud  0x5:uw             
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
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r204.4<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$12.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r149:1  0x0            0x0200B784           {A@1,$13} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f0.1) goto (8|M0)                          L20712                  L20712                
L20048:
(W)     or (1|M0)                r2.3<1>:d     r205.2<0;1,0>:d   5:w              
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r205.3<0;1,0>:d   6:w              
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
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r204.4<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$13.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r150:1  0x0            0x0200B784           {A@1,$14} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(f0.0)  goto (8|M0)                          L20712                  L20712                
L20280:
(W)     or (1|M0)                r2.3<1>:d     r205.2<0;1,0>:d   6:w              
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r205.3<0;1,0>:ud  0x7:uw             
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
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r204.4<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$14.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r151:1  0x0            0x0200B784           {A@1,$15} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f1.1) goto (8|M0)                          L20712                  L20712                
L20512:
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
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r204.4<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$15.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r152:1  0x0            0x0200B784           {A@1,$0} // wr:1+1, rd:0; store.ugm.d64x4t.a64
L20712:
        join (8|M0)                          L24360                                
L20728:
(W)     or (1|M0)                r205.6<1>:d   r118.4<0;1,0>:d   r113.1<0;1,0>:d 
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r205.6<0;1,0>:ud  r2.0<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L24360                  L24360                
L20776:
(W)     mul (1|M0)               acc0.0<1>:ud  r205.6<0;1,0>:ud  r2.4<0;1,0>:uw  
(W)     add (1|M0)               r205.7<1>:d   r2.0<0;1,0>:d     -r205.6<0;1,0>:d
(W)     mach (1|M0)              r4.0<1>:ud    r205.6<0;1,0>:ud  r2.2<0;1,0>:ud   {AccWrEn}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r205.7<0;1,0>:ud  0x1:uw              {I@2}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r2.4<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r206.1<1>:d   r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.3<1>:ud    r3.0<0;1,0>:ud    30:w              
        sync.nop                             null                             {Compacted,$8.src}
(W)     addc (1|M0)              r5.0<1>:ud    r205.0<0;1,0>:ud  r206.1<0;1,0>:ud {AccWrEn,I@2}
(W)     or (1|M0)                r206.2<1>:d   r2.4<0;1,0>:d     r2.3<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r5.2<2>:d     r5.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r5.3<2>:ud    r6.0<0;0>:ud      r204.1<0;0>:ud    r206.2<0>:ud     {I@2}
        sync.nop                             null                             {Compacted,$1.src}
(W)     mov (2|M0)               r7.0<1>:ud    r5.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r7      r137:1  0x0            0x0200B784           {A@1,$1} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f1.1) goto (8|M0)                          L22624                  L22624                
L21016:
(W)     or (1|M0)                r2.3<1>:d     r205.6<0;1,0>:d   1:w              
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r205.7<0;1,0>:d   2:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        sync.nop                             null                             {Compacted,$1.src}
(W)     addc (1|M0)              r7.0<1>:ud    r205.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r204.1<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.allrd                           ($0,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r138:1  0x0            0x0200B784           {A@1,$9} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(f0.1)  goto (8|M0)                          L22624                  L22624                
L21264:
(W)     or (1|M0)                r2.3<1>:d     r205.6<0;1,0>:d   2:w              
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r205.7<0;1,0>:ud  0x3:uw             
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
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r204.1<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$9.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r139:1  0x0            0x0200B784           {A@1,$2} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f0.0) goto (8|M0)                          L22624                  L22624                
L21496:
(W)     or (1|M0)                r2.3<1>:d     r205.6<0;1,0>:d   3:w              
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r205.7<0;1,0>:d   4:w              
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
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r204.1<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$2.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r140:1  0x0            0x0200B784           {A@1,$3} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(f1.0)  goto (8|M0)                          L22624                  L22624                
L21728:
(W)     or (1|M0)                r2.3<1>:d     r205.6<0;1,0>:d   4:w              
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r205.7<0;1,0>:ud  0x5:uw             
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
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r204.1<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$3.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r141:1  0x0            0x0200B784           {A@1,$4} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f0.1) goto (8|M0)                          L22624                  L22624                
L21960:
(W)     or (1|M0)                r2.3<1>:d     r205.6<0;1,0>:d   5:w              
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r205.7<0;1,0>:d   6:w              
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
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r204.1<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$4.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r142:1  0x0            0x0200B784           {A@1,$5} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(f0.0)  goto (8|M0)                          L22624                  L22624                
L22192:
(W)     or (1|M0)                r2.3<1>:d     r205.6<0;1,0>:d   6:w              
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r205.7<0;1,0>:ud  0x7:uw             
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
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r204.1<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$5.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r143:1  0x0            0x0200B784           {A@1,$6} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f1.0) goto (8|M0)                          L22624                  L22624                
L22424:
(W)     or (1|M0)                r2.3<1>:d     r205.6<0;1,0>:d   7:w              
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
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r204.1<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$6.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r144:1  0x0            0x0200B784           {A@1,$7} // wr:1+1, rd:0; store.ugm.d64x4t.a64
L22624:
        join (8|M0)                          L24360                                
L22640:
(W)     addc (1|M0)              r3.0<1>:ud    r206.0<0;1,0>:ud  r206.1<0;1,0>:ud {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r2.4<2>:d     r3.0<0;1,0>:d                    {I@2}
(W)     add3 (1|M0)              r2.5<2>:ud    r4.0<0;0>:ud      r204.4<0;0>:ud    r206.2<0>:ud     {I@2}
(W)     mov (2|M0)               r5.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r5      r129:1  0x0            0x0200B784           {A@1,$8} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f1.1) goto (8|M0)                          L24360                  L24360                
L22744:
(W)     or (1|M0)                r2.3<1>:d     r205.6<0;1,0>:d   1:w              
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r205.7<0;1,0>:d   2:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$8.src}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        sync.nop                             null                             {Compacted,$1.src}
(W)     addc (1|M0)              r7.0<1>:ud    r206.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r204.4<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.allrd                           ($0,$2,$3,$4,$5,$6,$7,$9,$10,$11,$12,$13,$14,$15)                
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r130:1  0x0            0x0200B784           {A@1,$1} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(f0.1)  goto (8|M0)                          L24360                  L24360                
L23000:
(W)     or (1|M0)                r2.3<1>:d     r205.6<0;1,0>:d   2:w              
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r205.7<0;1,0>:ud  0x3:uw             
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
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r204.4<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$1.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r131:1  0x0            0x0200B784           {A@1,$2} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f0.0) goto (8|M0)                          L24360                  L24360                
L23232:
(W)     or (1|M0)                r2.3<1>:d     r205.6<0;1,0>:d   3:w              
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r205.7<0;1,0>:d   4:w              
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
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r204.4<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$2.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r132:1  0x0            0x0200B784           {A@1,$3} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(f1.1)  goto (8|M0)                          L24360                  L24360                
L23464:
(W)     or (1|M0)                r2.3<1>:d     r205.6<0;1,0>:d   4:w              
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r205.7<0;1,0>:ud  0x5:uw             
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
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r204.4<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$3.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r133:1  0x0            0x0200B784           {A@1,$4} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f1.0) goto (8|M0)                          L24360                  L24360                
L23696:
(W)     or (1|M0)                r2.3<1>:d     r205.6<0;1,0>:d   5:w              
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r205.7<0;1,0>:d   6:w              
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
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r204.4<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$4.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r134:1  0x0            0x0200B784           {A@1,$5} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(f0.1)  goto (8|M0)                          L24360                  L24360                
L23928:
(W)     or (1|M0)                r2.3<1>:d     r205.6<0;1,0>:d   6:w              
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r205.7<0;1,0>:ud  0x7:uw             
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
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r204.4<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$5.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r135:1  0x0            0x0200B784           {A@1,$6} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f0.0) goto (8|M0)                          L24360                  L24360                
L24160:
(W)     or (1|M0)                r2.3<1>:d     r205.6<0;1,0>:d   7:w              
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
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r204.4<0;0>:ud    r6.0<0>:ud       {I@2}
        sync.nop                             null                             {Compacted,$6.src}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r136:1  0x0            0x0200B784           {A@1,$7} // wr:1+1, rd:0; store.ugm.d64x4t.a64
L24360:
        join (8|M0)                          L24376                                
L24376:
(W)     mov (8|M0)               r255.0<1>:f   r112.0<1;1,0>:f                  {Compacted}
(W)     send.gtwy (1|M0)         null     r255    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L24400:
(W)     mov (16|M0)              null<1>:ud    0xDFCF2771:ud                             
(W)     mov (16|M0)              null<1>:ud    0xEEE02EF9:ud                             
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
