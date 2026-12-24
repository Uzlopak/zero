L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x024844FD           {A@1,$0} // wr:1h+0, rd:4; oword aligned block read x8
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x80:uw              {$0.src}
(W)     send.dc0 (8|M0)          r6       r127    null:0  0x0            0x021842FD           {A@1,$1} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r80.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     mul (1|M0)               acc0.0<1>:ud  r80.1<0;1,0>:ud   r3.0<0;1,0>:uw   {A@1}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r3.3<0;1,0>:d     0:w              
(W)     mach (1|M0)              r8.0<1>:ud    r80.1<0;1,0>:ud   r3.0<0;1,0>:ud   {AccWrEn}
(W)     shl (1|M0)               r4.0<1>:d     r80.6<0;1,0>:d    7:w               {Compacted}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (8|M0)               r67.0<1>:w    0x76543210:v                              
(W)     mov (1|M0)               r2.0<1>:f     r8.0<0;1,0>:f                    {Compacted,I@4}
(W)     add (1|M0)               r67.4<1>:d    r7.0<0;1,0>:d     r4.0<0;1,0>:d    {Compacted,I@2}
(f0.0)  goto (8|M0)                          L896                  L896                
L256:
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r3.6<0;1,0>:d     0:w              
(W)     mov (1|M0)               r34.2<1>:f    r3.4<0;1,0>:ud                  
(f1.1)  goto (8|M0)                          L712                  L712                
L304:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r4.0<1>:f     r3.6<0;1,0>:ud                   {Compacted,A@1}
(W)     mov (1|M0)               r3.3<1>:f     0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r4.1<1>:f     r4.0<0;1,0>:f                    {@2,$2}
(W)     mov (1|M0)               r3.0<1>:f     r80.1<0;1,0>:ud                  {Compacted}
        sync.allwr                           ($1,$2)                
(W)     mad (1|M0)               r6.1<1>:f     r4.1<0;0>:f       r3.3<0;0>:f       r4.1<0>:f        {F@2}
(W)     mov (1|M0)               r2.0<1>:ud    r4.0<0;1,0>:f                   
(W)     mov (1|M0)               r6.3<1>:ud    r3.0<0;1,0>:f                    {F@2}
(W)     mul (1|M0)               r6.2<1>:f     r3.0<0;1,0>:f     r6.1<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.4<1>:d     r3.6<0;1,0>:d     -r2.0<0;1,0>:d   {I@2}
(W)     add (1|M0)               r6.5<1>:d     r80.1<0;1,0>:d    -r6.3<0;1,0>:d   {I@2}
(W)     mov (1|M0)               r7.0<1>:ud    r6.2<0;1,0>:f                    {F@1}
(W)     mov (1|M0)               r8.0<1>:f     r6.4<0;1,0>:ud                   {Compacted,I@3}
(W)     mov (1|M0)               r8.1<1>:f     r6.5<0;1,0>:ud                   {I@2}
(W)     mov (1|M0)               r7.1<1>:f     r7.0<0;1,0>:ud                   {Compacted,I@1}
(W)     mad (1|M0)               r2.0<1>:f     r3.0<0;0>:f       r7.1<0;0>:f       -r4.0<0>:f       {Compacted,F@1}
(W)     mad (1|M0)               r2.1<1>:f     r8.1<0;0>:f       r7.1<0;0>:f       -r8.0<0>:f      
(W)     add (1|M0)               r9.0<1>:f     r2.0<0;1,0>:f     r2.1<0;1,0>:f    {Compacted,F@1}
(W)     mul (1|M0)               r10.0<1>:f    r6.1<0;1,0>:f     r9.0<0;1,0>:f    {Compacted,F@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r11.0<1>:ud   r10.0<0;1,0>:f                   {A@1}
(W)     add (1|M0)               r11.1<1>:d    r11.0<0;1,0>:d    r7.0<0;1,0>:d    {Compacted,I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r11.1<0;1,0>:d    r3.12<0;1,0>:uw  {I@1}
(W)     mach (1|M0)              r14.0<1>:d    r11.1<0;1,0>:d    r3.6<0;1,0>:d   
(W)     add (1|M0)               r12.0<1>:d    r80.1<0;1,0>:d    -r14.0<0;1,0>:d  {Compacted,I@1}
(W)     cmp (1|M0)    (ge)f1.1   r13.0<1>:ud   r12.0<0;1,0>:ud   r3.6<0;1,0>:ud   {I@1}
(W)     and (1|M0)               r4.0<1>:d     r3.6<0;1,0>:d     r13.0<0;1,0>:d   {Compacted,I@1}
(W)     add3 (1|M0)              r34.1<1>:d    r11.0<0;0>:d      r7.0<0;0>:d       -r13.0<0>:d     
(W)     add3 (1|M0)              r34.0<1>:d    r80.1<0;0>:d      -r14.0<0;0>:d     -r4.0<0>:d       {I@2}
        goto (8|M0)                          L712                  L744                
L712:
        join (8|M0)                          L744                                
L728:
(W)     mov (2|M0)               r34.0<1>:d    -1:w                              
L744:
        join (8|M0)                          L896                                
L760:
(W)     shr (1|M0)               r2.0<1>:ud    r3.5<0;1,0>:ud    1:w              
(W)     shr (1|M0)               r8.0<1>:ud    r3.6<0;1,0>:ud    1:w              
(W)     add3 (1|M0)              r4.0<1>:d     r2.0<0;0>:d       -r3.5<0;0>:d      r34.1<0>:d       {I@2}
        sync.nop                             null                             {Compacted,$1.dst}
(W)     add3 (1|M0)              r6.1<1>:d     r8.0<0;0>:d       -r3.6<0;0>:d      r34.0<0>:d       {I@2}
(W)     mov (1|M0)               r34.3<1>:f    r4.0<0;1,0>:d                    {Compacted,I@2}
(W)     mov (1|M0)               r6.1<1>:f     r6.1<0;1,0>:d                    {Compacted,I@1}
(W)     mov (1|M0)               r6.2<1>:f     r34.3<0;1,0>:f                   {F@2}
(W)     mov (1|M0)               r34.3<1>:f    r34.2<0;1,0>:f                  
        goto (8|M0)                          L896                  L968                
L896:
        join (8|M0)                          L968                                
L912:
(W)     mov (1|M0)               r34.3<1>:f    r80.1<0;1,0>:ud                 
        sync.nop                             null                             {Compacted,$1.dst}
(W)     mov (1|M0)               r6.2<1>:f     r34.3<0;1,0>:f                   {F@1}
(W)     mov (1|M0)               r6.1<1>:f     r6.2<0;1,0>:f                    {F@1}
L968:
        join (8|M0)                          L984                                
L984:
        mov (8|M0)               r86.0<1>:d    r67.0<1;1,0>:uw                 
(W)     mov (1|M0)               r3.0<1>:hf    -qnan(0x1F8):hf                             
        shl (8|M0)               r120.0<1>:d   r86.0<1;1,0>:d    3:w               {Compacted,I@1}
(W)     mov (1|M0)               r4.0<1>:f     16.0:f                               {Compacted}
        add (8|M0)               r2.0<1>:d     r120.0<1;1,0>:d   -8:w               {Compacted,I@1}
        cmp (8|M0)    (lt)f0.1   null<1>:uw    r67.0<1;1,0>:uw   0x5:uw             
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r2.0<1;1,0>:ud    0x1C:uw              {I@2}
(f0.0)  sel (8|M0)               r7.0<1>:d     r3.0<0;1,0>:w     -36:w               {F@2}
        cmp (8|M0)    (eq)f0.0   null<1>:w     r67.0<1;1,0>:w    0:w              
(~f0.0) sel (8|M0)               r81.0<1>:d    r7.0<1;1,0>:d     0:w               {I@2}
(f0.0)  sel (8|M0)               r117.0<1>:f   r4.0<0;1,0>:f     56.0:f               {F@1}
(f0.0)  goto (8|M0)                          L1200                  L1200                
L1152:
(~f0.1) mov (8|M0)               r56.0<1>:f    r6.1<0;1,0>:f                   
(f0.1)  mov (8|M0)               r56.0<1>:f    r6.2<0;1,0>:f                   
        goto (8|M0)                          L1200                  L1224                
L1200:
        join (8|M0)                          L1224                                
L1216:
        mov (8|M0)               r56.0<1>:f    r34.3<0;1,0>:f                   {Compacted}
L1224:
        join (8|M0)                          L1240                                
L1240:
        and (8|M0)    (eq)f1.1   r8.0<1>:d     r117.0<1;1,0>:d   2139095040:d               {F@4}
        add (8|M0)               acc0.0<1>:d   r81.0<1;1,0>:d    r120.0<1;1,0>:d  {I@6}
(W)     mov (1|M0)               r3.0<1>:f     0x4F800000:f                               {Compacted}
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   1:w              
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r8.0<1;1,0>:ud    0x64000000:ud              {I@3}
(f1.1)  sel (8|M0)               r9.0<1>:f     r3.0<0;1,0>:f     1.0:f               {F@1}
        cmp (8|M0)    (eq)f1.1   null<1>:d     r8.0<1;1,0>:d     0:w               {F@1}
        mov (8|M0)               r7.0<1>:f     r2.0<1;1,0>:ud                   {Compacted,I@3}
(f1.0)  mov (8|M0)               r9.0<1>:f     0x2F800000:f                              
        and (8|M0)    (eq)f1.0   null<1>:d     r117.0<1;1,0>:d   8388607:d               {F@1}
(W)     mov (1|M0)               r2.0<1>:hf    0x1:hf                             
        mul (8|M0)               r10.0<1>:f    r117.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted}
(f1.1)  sel (8|M0)               r11.0<1>:uw   r2.0<0;1,0>:uw    0x0:uw              {F@2}
(f1.0)  sel (8|M0)               r12.0<1>:uw   r2.0<0;1,0>:uw    0x0:uw             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r10.0<1>:f    r10.0<1;1,0>:f                   {$3}
        or (8|M0)     (ne)f1.1   null<1>:uw    r11.0<1;1,0>:uw   r12.0<1;1,0>:uw  {I@1}
        mul (8|M0)               acc0.0<1>:f   r10.0<1;1,0>:f    r7.0<1;1,0>:f    {Compacted,$3.dst}
(W)     mov (1|M0)               r31.4<1>:f    0x807FFFFF:f                              
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted}
(W)     not (1|M0)               f1.1<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
(W)     mov (1|M0)               r67.5<1>:d    8388607:d                              
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     r7.0<1;1,0>:f     r117.0<1;1,0>:f  {I@2}
(~f1.1) sel (8|M0)               r124.0<1>:f   acc0.0<1;1,0>:f   1.0:f              
        mul (8|M0)               acc0.0<1>:f   r124.0<1;1,0>:f   4097.0:f               {F@1}
        add (8|M0)               acc1.0<1>:f   r124.0<1;1,0>:f   -acc0.0<1;1,0>:f
        add (8|M0)               r21.0<1>:f    acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mul (8|M0)               r111.0<1>:f   r21.0<1;1,0>:f    0x41136000:f               {F@1}
        add (8|M0)               r55.0<1>:f    r124.0<1;1,0>:f   -r21.0<1;1,0>:f  {Compacted}
        mov (8|M0)               r8.0<1>:f     (abs)r111.0<1;1,0>:f             {Compacted,F@2}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r8.0<1;1,0>:ud    0x42819F00:ud              {F@1}
(~f1.0) cmp (8|M0)    (gt)f1.0   null<1>:ud    r124.0<1;1,0>:ud  0x7F7FFFFF:ud             
(f1.0)  goto (8|M0)                          L2032                  L2032                
L1696:
        mul (8|M0)               acc0.0<1>:f   r111.0<1;1,0>:f   1.442695e+00:f              
        mul (8|M0)               r2.0<1>:f     r55.0<1;1,0>:f    0xBA1C8896:f              
        add (8|M0)               r9.0<1>:f     acc0.0<1;1,0>:f   0x4B400000:f               {Compacted}
        mul (8|M0)               acc0.0<1>:f   r55.0<1;1,0>:f    0x41136000:f              
        add (8|M0)               acc2.0<1>:f   r9.0<1;1,0>:f     0xCB400000:f               {Compacted,F@2}
        mul (8|M0)               acc3.0<1>:f   r21.0<1;1,0>:f    0xBA1C8896:f              
        mul (8|M0)               acc1.0<1>:f   acc2.0<1;1,0>:f   0x3F317200:f              
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted}
        mul (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   0x35BFBE8E:f              
        add (8|M0)               acc1.0<1>:f   r111.0<1;1,0>:f   -acc1.0<1;1,0>:f
        add (8|M0)               acc0.0<1>:f   acc3.0<1;1,0>:f   acc0.0<1;1,0>:f 
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   -acc2.0<1;1,0>:f
        shl (8|M0)               r11.0<1>:d    r9.0<1;1,0>:d     23:w               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   0x3C07D9FE:f              
        add (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   0x3D2B8392:f              
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   0x3E2AACAC:f              
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   0x3EFFFF34:f              
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   9.999999e-01:f              
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r8.0<1>:f     acc0.0<1;1,0>:f   1.0:f               {Compacted,I@4}
        add (8|M0)               r119.0<1>:d   r11.0<1;1,0>:d    r8.0<1;1,0>:d    {Compacted,A@1}
        goto (8|M0)                          L2032                  L3416                
L2032:
        join (8|M0)                          L3416                                
L2048:
        shr (8|M0)               r77.0<1>:ud   r124.0<1;1,0>:ud  23:w              
        and (8|M0)               r82.0<1>:d    r124.0<1;1,0>:d   8388607:d              
        bfn.0xF8 (8|M0)          r2.0<1>:ud    r124.0<1;0>:ud    r67.5<0;0>:ud     r77.0<1>:ud      {I@2} // s0&s1|s2
        cmp (8|M0)    (eq)f1.1   null<1>:d     r2.0<1;1,0>:d     0:w               {I@1}
(f1.1)  goto (8|M0)                          L3392                  L3392                
L2128:
        cmp (8|M0)    (ne)f1.1   null<1>:d     r77.0<1;1,0>:d    255:w              
(~f1.1) cmp (8|M0)    (eq)f1.1   null<1>:d     r82.0<1;1,0>:d    0:w              
(f1.1)  goto (8|M0)                          L2208                  L2208                
L2176:
        add (8|M0)               r119.0<1>:f   r124.0<1;1,0>:f   10000.0:f              
        goto (8|M0)                          L2208                  L3416                
L2208:
        join (8|M0)                          L3392                                
L2224:
        cmp (8|M0)    (ne)f1.0   null<1>:d     r77.0<1;1,0>:d    255:w              
(f1.0)  goto (8|M0)                          L2288                  L2288                
L2256:
        mul (8|M0)               r119.0<1>:f   r124.0<1;1,0>:f   1e+08:f              
        goto (8|M0)                          L2288                  L3416                
L2288:
        join (8|M0)                          L3392                                
L2304:
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r124.0<1;1,0>:ud  0x43800000:ud             
(~f1.1) goto (8|M0)                          L3352                  L3352                
L2336:
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r124.0<1;1,0>:ud  0x1F7FFFFF:ud             
(~f1.0) goto (8|M0)                          L3312                  L3312                
L2368:
        mul (8|M0)               acc0.0<1>:f   r21.0<1;1,0>:f    0x4154A000:f              
        mul (8|M0)               acc1.0<1>:f   r55.0<1;1,0>:f    0xBAB10000:f              
        mul (8|M0)               acc2.0<1>:f   r21.0<1;1,0>:f    0xBAB10000:f              
        mul (8|M0)               acc3.0<1>:f   r55.0<1;1,0>:f    0x4154A000:f              
        add (8|M0)               r11.0<1>:f    acc0.0<1;1,0>:f   98304.0:f               {Compacted}
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   acc2.0<1;1,0>:f 
(W)     mov (1|M0)               a0.0<1>:ud    r6.0<0;1,0>:d                    {A@1}
        add (8|M0)               acc1.0<1>:f   acc3.0<1;1,0>:f   acc1.0<1;1,0>:f 
        shl (8|M0)               r7.0<1>:d     r11.0<1;1,0>:d    3:w               {Compacted,F@3}
        mul (8|M0)               acc2.0<1>:f   r124.0<1;1,0>:f   2.823814e-07:f              
        and (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     1016:w               {Compacted,I@1}
        add (8|M0)               acc3.0<1>:f   r11.0<1;1,0>:f    -98304.0:f               {Compacted}
        add (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     420:w               {Compacted,I@1}
        add (8|M0)               acc1.0<1>:f   acc2.0<1;1,0>:f   acc1.0<1;1,0>:f 
        sync.nop                             null                             {Compacted,I@1}
        send.ugm (8|M0)          r15      r7      null:0  a0.0        0x22201500           {ExBSO,$4} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -acc3.0<1;1,0>:f
        shl (8|M0)               r13.0<1>:d    r11.0<1;1,0>:d    10:w               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        asr (8|M0)               r119.0<1>:d   r13.0<1;1,0>:d    17:w               {Compacted,I@1}
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   5.550411e-02:f              
        add (8|M0)               r14.0<1>:f    acc1.0<1;1,0>:f   2.402265e-01:f              
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted,F@1}
        add (8|M0)               r14.0<1>:f    acc1.0<1;1,0>:f   6.931472e-01:f              
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted,F@1}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r15.0<1;1,0>:f   {Compacted,$4.dst}
        add (8|M0)               r38.0<1>:f    acc0.0<1;1,0>:f   r16.0<1;1,0>:f   {Compacted}
        add (8|M0)               r36.0<1>:f    r15.0<1;1,0>:f    r38.0<1;1,0>:f   {Compacted,F@1}
        shr (8|M0)               r2.0<1>:ud    r36.0<1;1,0>:ud   23:w               {F@1}
        and (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     255:w               {Compacted,I@1}
        add (8|M0)               r17.0<1>:d    acc0.0<1;1,0>:d   r119.0<1;1,0>:d 
        cmp (8|M0)    (lt)f1.1   null<1>:d     r17.0<1;1,0>:d    255:w               {I@1}
(~f1.1) goto (8|M0)                          L3272                  L3272                
L2784:
        cmp (8|M0)    (gt)f1.0   null<1>:d     r17.0<1;1,0>:d    0:w              
(f1.0)  goto (8|M0)                          L3216                  L3216                
L2816:
        cmp (8|M0)    (gt)f1.1   null<1>:d     r17.0<1;1,0>:d    -10:w              
(f1.1)  goto (8|M0)                          L3000                  L3000                
L2848:
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r17.0<1;1,0>:ud   0xFFFFFFDF:ud             
(~f1.0) goto (8|M0)                          L2960                  L2960                
L2880:
        shl (8|M0)               r2.0<1>:d     r119.0<1;1,0>:d   23:w               {Compacted}
        add (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     1602224128:d               {I@1}
        and (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2139095040:d              
        mul (8|M0)               acc0.0<1>:f   r36.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted,I@1}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   5.421011e-20:f               {Compacted}
        add (8|M0)               r119.0<1>:f   acc0.0<1;1,0>:f   0.0:f               {Compacted}
        goto (8|M0)                          L2960                  L3416                
L2960:
        join (8|M0)                          L3000                                
L2976:
        mov (8|M0)               r119.0<1>:f   0.0:f                               {Compacted}
        goto (8|M0)                          L3000                  L3416                
L3000:
        join (8|M0)                          L3216                                
L3016:
        mul (8|M0)               acc0.0<1>:f   r36.0<1;1,0>:f    4097.0:f              
        shl (8|M0)               r8.0<1>:d     r119.0<1;1,0>:d   23:w               {Compacted,F@2}
        add (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   -r36.0<1;1,0>:f  {Compacted}
        add (8|M0)               acc2.0<1>:d   r8.0<1;1,0>:d     1602224128:d               {I@1}
        add (8|M0)               r10.0<1>:f    r15.0<1;1,0>:f    -r36.0<1;1,0>:f  {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -acc1.0<1;1,0>:f
        and (8|M0)               r8.0<1>:d     acc2.0<1;1,0>:d   2139095040:d              
        add (8|M0)               acc1.0<1>:f   r38.0<1;1,0>:f    r10.0<1;1,0>:f   {Compacted,F@2}
        mul (8|M0)               acc2.0<1>:f   acc0.0<1;1,0>:f   r8.0<1;1,0>:f    {Compacted,I@1}
        add (8|M0)               acc0.0<1>:f   r36.0<1;1,0>:f    -acc0.0<1;1,0>:f
        mul (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   5.421011e-20:f               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r8.0<1;1,0>:f    {Compacted}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   5.421011e-20:f               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc2.0<1;1,0>:f   acc0.0<1;1,0>:f 
        add (8|M0)               r119.0<1>:f   acc0.0<1;1,0>:f   0.0:f               {Compacted}
        goto (8|M0)                          L3216                  L3416                
L3216:
        join (8|M0)                          L3272                                
L3232:
        shl (8|M0)               r8.0<1>:d     r17.0<1;1,0>:d    23:w               {Compacted,F@4}
        bfn.0xEA (8|M0)          r119.0<1>:ud  r8.0<1;0>:ud      r36.0<1;0>:ud     r31.4<0>:ud      {A@1} // s0|s1&s2
        goto (8|M0)                          L3272                  L3416                
L3272:
        join (8|M0)                          L3312                                
L3288:
        mov (8|M0)               r119.0<1>:f   inf:f                               {Compacted,I@3}
        goto (8|M0)                          L3312                  L3416                
L3312:
        join (8|M0)                          L3352                                
L3328:
        mov (8|M0)               r119.0<1>:f   1.0:f                               {Compacted}
        goto (8|M0)                          L3352                  L3416                
L3352:
        join (8|M0)                          L3392                                
L3368:
        mov (8|M0)               r119.0<1>:f   inf:f                               {Compacted}
        goto (8|M0)                          L3392                  L3416                
L3392:
        join (8|M0)                          L3416                                
L3408:
        mov (8|M0)               r119.0<1>:f   1.0:f                               {Compacted}
L3416:
        join (8|M0)                          L3432                                
L3432:
        and (8|M0)    (eq)f1.0   r2.0<1>:d     r119.0<1;1,0>:d   2139095040:d               {F@1}
(W)     mov (1|M0)               r3.0<1>:ud    0x4F800000:ud                             
(W)     mov (1|M0)               r4.0<1>:uw    0x1:uw                             
(W)     mov (1|M0)               r31.3<1>:ud   0x3F000000:ud                             
        cmp (8|M0)    (ge)f1.1   null<1>:ud    r2.0<1;1,0>:ud    0x64000000:ud              {I@4}
(f1.0)  sel (8|M0)               r7.0<1>:f     r3.0<0;1,0>:f     1.0:f               {I@4}
        cmp (8|M0)    (eq)f1.0   null<1>:d     r2.0<1;1,0>:d     0:w               {F@1}
(W)     mov (1|M0)               r31.2<1>:ud   0x3D2AAAAB:ud                             
(f1.1)  mov (8|M0)               r7.0<1>:ud    0x2F800000:ud                             
        and (8|M0)    (eq)f1.1   null<1>:d     r119.0<1;1,0>:d   8388607:d              
(f1.0)  sel (8|M0)               r9.0<1>:uw    r4.0<0;1,0>:uw    0x0:uw              {I@7}
        mul (8|M0)               r8.0<1>:f     r119.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,I@3}
(W)     mov (1|M0)               r31.1<1>:ud   0xBAB60B60:ud                             
(f1.1)  sel (8|M0)               r10.0<1>:uw   r4.0<0;1,0>:uw    0x0:uw             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r8.0<1>:f     r8.0<1;1,0>:f                    {$5}
        or (8|M0)     (ne)f1.0   null<1>:uw    r9.0<1;1,0>:uw    r10.0<1;1,0>:uw  {I@1}
        mul (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     r56.0<1;1,0>:f   {Compacted,$5.dst}
(W)     mov (1|M0)               r31.0<1>:ud   0x37D00AE2:ud                             
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
(W)     not (1|M0)               f1.0<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
(W)     mov (1|M0)               r30.7<1>:ud   0xB492923A:ud                             
(W)     mov (1|M0)               r30.6<1>:ud   0xAD47D74E:ud                             
(W)     mov (1|M0)               r30.5<1>:ud   0x310F74F6:ud                             
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:f     r56.0<1;1,0>:f    r119.0<1;1,0>:f  {I@4}
(W)     mov (1|M0)               r30.4<1>:f    0x3E2AAAAB:f                              
(W)     mov (1|M0)               r30.3<1>:f    8.333332e-03:f                              
(W)     mov (1|M0)               r30.2<1>:f    0xB95009D4:f                              
(~f1.0) sel (8|M0)               r50.0<1>:f    acc0.0<1;1,0>:f   1.0:f              
(W)     mov (1|M0)               r30.1<1>:f    2.725e-06:f                              
        cmp (8|M0)    (gt)f1.1   null<1>:f     (abs)r50.0<1;1,0>:f  10000.0:f            {F@2}
(W)     mov (1|M0)               r30.0<1>:f    1.589691e-10:f                              
(W)     mov (1|M0)               r67.7<1>:f    -2.505076e-08:f                              
(W)     mov (1|M0)               r67.6<1>:d    -2147483648:d                              
(W)     mov (1|M0)               r34.2<1>:f    0x3FC90FDA:f                              
(W)     mov (1|M0)               r34.1<1>:f    0x33A22168:f                              
(W)     mov (1|M0)               r34.0<1>:d    31:w                              
(W)     mov (1|M0)               r33.7<1>:d    8388608:d                              
(W)     mov (1|M0)               r33.6<1>:f    -1.666666e-01:f                              
(W)     mov (1|M0)               r33.5<1>:f    0x3C08876A:f                              
(W)     mov (1|M0)               r33.4<1>:f    0x362EDEF8:f                              
(W)     mov (1|M0)               r33.3<1>:f    0xB94FB7FF:f                              
(W)     mov (1|M0)               r33.2<1>:f    -5.126688e-12:f                              
(W)     mov (1|M0)               r33.1<1>:f    0xB4222000:f                              
(W)     mov (1|M0)               r33.0<1>:f    -9.675026e-04:f                              
(W)     mov (1|M0)               r31.7<1>:f    -3.140625e+00:f                              
(W)     mov (1|M0)               r31.6<1>:f    0x3EA2F983:f                              
(W)     mov (1|M0)               r31.5<1>:f    0x4B400000:f                               {Compacted}
        mov (8|M0)               r83.0<1>:f    (abs)r50.0<1;1,0>:f              {Compacted}
(f1.1)  goto (8|M0)                          L4560                  L4560                
L4176:
        add (8|M0)               acc0.0<1>:f   r50.0<1;1,0>:f    0x3FC90FDB:f              
        mad (8|M0)               r13.0<1>:f    r31.5<0;0>:f      (abs)r50.0<1;0>:f  r31.6<0>:f      {F@3}
        mad (8|M0)               r8.0<1>:f     r31.5<0;0>:f      acc0.0<1;0>:f     r31.6<0>:f      
        shl (8|M0)               r11.0<1>:d    r13.0<1;1,0>:d    31:w               {Compacted,F@2}
        shl (8|M0)               r7.0<1>:d     r8.0<1;1,0>:d     31:w               {Compacted,F@1}
        add (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     0xCB400000:f               {Compacted}
        add (8|M0)               acc1.0<1>:f   r13.0<1;1,0>:f    0xCB400000:f               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -0.5:f               {Compacted}
        mad (8|M0)               acc2.0<1>:f   (abs)r50.0<1;0>:f  acc1.0<1;0>:f    r31.7<0>:f      
        mad (8|M0)               acc3.0<1>:f   r50.0<1;0>:f      acc0.0<1;0>:f     r31.7<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     acc0.0<1;0>:f     r33.0<0>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     acc0.0<1;0>:f     r33.1<0>:f      
        mad (8|M0)               r9.0<1>:f     acc3.0<1;0>:f     acc0.0<1;0>:f     r33.2<0>:f      
        mad (8|M0)               acc0.0<1>:f   acc2.0<1;0>:f     acc1.0<1;0>:f     r33.0<0>:f      
        mul (8|M0)               r12.0<1>:f    r9.0<1;1,0>:f     r9.0<1;1,0>:f    {Compacted,F@2}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r33.1<0>:f      
        mad (8|M0)               acc2.0<1>:f   r33.3<0;0>:f      r12.0<1;0>:f      r33.4<0>:f       {F@2}
        mad (8|M0)               r8.0<1>:f     acc0.0<1;0>:f     acc1.0<1;0>:f     r33.2<0>:f       {I@1}
        mad (8|M0)               acc0.0<1>:f   r33.5<0;0>:f      acc2.0<1;0>:f     r12.0<1>:f       {Compacted}
        mul (8|M0)               r16.0<1>:f    r8.0<1;1,0>:f     r8.0<1;1,0>:f    {Compacted,F@2}
        mad (8|M0)               acc0.0<1>:f   r33.6<0;0>:f      acc0.0<1;0>:f     r12.0<1>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   r33.3<0;0>:f      r16.0<1;0>:f      r33.4<0>:f       {F@2}
        xor (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     r9.0<1;1,0>:d    {Compacted}
        mul (8|M0)               acc0.0<1>:f   r12.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   r33.5<0;0>:f      acc1.0<1;0>:f     r16.0<1>:f       {Compacted}
        mad (8|M0)               r85.0<1>:f    r7.0<1;0>:f       acc0.0<1;0>:f     r7.0<1>:f        {Compacted,I@1}
        mad (8|M0)               acc0.0<1>:f   r33.6<0;0>:f      acc1.0<1;0>:f     r16.0<1>:f       {Compacted}
        xor (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    r8.0<1;1,0>:d    {Compacted}
        mul (8|M0)               acc0.0<1>:f   r16.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (8|M0)               r9.0<1>:f     r11.0<1;0>:f      acc0.0<1;0>:f     r11.0<1>:f       {Compacted,I@1}
        bfn.0x78 (8|M0)          r84.0<1>:ud   r50.0<1;0>:ud     r67.6<0;0>:ud     r9.0<1>:ud       {F@1} // (~s0|~s1)^~s2
        goto (8|M0)                          L4560                  L7584                
L4560:
        join (8|M0)                          L7584                                
L4576:
        bfn.0xF8 (8|M0)          r2.0<1>:ud    r83.0<1;0>:ud     r67.5<0;0>:ud     r33.7<0>:ud      // s0&s1|s2
        shr (8|M0)               r8.0<1>:ud    r83.0<1;1,0>:ud   23:w              
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x63AB:uw              {I@2}
        mach (8|M0)              r7.0<1>:d     r2.0<1;1,0>:d     -28220501:d              
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x63AB:uw             
        mach (8|M0)              r9.0<1>:d     r2.0<1;1,0>:ud    0xFE5163AB:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x9041:uw             
        mach (8|M0)              r10.0<1>:d    r2.0<1;1,0>:d     1011060801:d              
(W)     mov (1|M0)               r3.0<1>:hf    -qnan(0x1E0):hf                             
        addc (8|M0)              r11.0<1>:ud   r10.0<1;1,0>:ud   r9.0<1;1,0>:ud   {AccWrEn,Compacted,I@1}
(W)     mov (1|M0)               r4.0<1>:f     0.5:f                               {Compacted}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x9041:uw             
        mach (8|M0)              r13.0<1>:d    r2.0<1;1,0>:ud    0x3C439041:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x9599:uw             
        add (8|M0)               r14.0<1>:d    r13.0<1;1,0>:d    r12.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r15.0<1>:d    r2.0<1;1,0>:d     -614296167:d              
        addc (8|M0)              r16.0<1>:ud   r14.0<1;1,0>:ud   r15.0<1;1,0>:ud  {AccWrEn,Compacted,I@1}
        mov (8|M0)               r17.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x9599:uw             
        mach (8|M0)              r18.0<1>:d    r2.0<1;1,0>:ud    0xDB629599:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0xDDC0:uw             
        add (8|M0)               r19.0<1>:d    r18.0<1;1,0>:d    r17.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r9.0<1>:d     r2.0<1;1,0>:d     -181084736:d              
        add (8|M0)               r17.0<1>:d    -r8.0<1;1,0>:d    24:w               {Compacted}
        addc (8|M0)              r20.0<1>:ud   r19.0<1;1,0>:ud   r9.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        and (8|M0)               r17.0<1>:d    r17.0<1;1,0>:d    31:w               {Compacted,I@2}
        mov (8|M0)               r21.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0xDDC0:uw             
        mach (8|M0)              r10.0<1>:d    r2.0<1;1,0>:ud    0xF534DDC0:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x57D1:uw             
        add (8|M0)               r13.0<1>:d    r10.0<1;1,0>:d    r21.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r14.0<1>:d    r2.0<1;1,0>:d     -64530479:d              
        addc (8|M0)              r22.0<1>:ud   r13.0<1;1,0>:ud   r14.0<1;1,0>:ud  {AccWrEn,Compacted,I@1}
        mov (8|M0)               r23.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x57D1:uw             
        mach (8|M0)              r15.0<1>:d    r2.0<1;1,0>:ud    0xFC2757D1:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x1529:uw             
        add (8|M0)               r18.0<1>:d    r15.0<1;1,0>:d    r23.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r9.0<1>:d     r2.0<1;1,0>:d     1313084713:d              
        addc (8|M0)              r24.0<1>:ud   r18.0<1;1,0>:ud   r9.0<1;1,0>:ud   {AccWrEn,Compacted,I@1}
        add (8|M0)               r9.0<1>:d     r8.0<1;1,0>:d     -120:w               {Compacted}
        mov (8|M0)               r25.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x1529:uw             
        mach (8|M0)              r10.0<1>:d    r2.0<1;1,0>:ud    0x4E441529:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x836E:uw             
        add (8|M0)               r19.0<1>:d    r10.0<1;1,0>:d    r25.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r13.0<1>:d    r2.0<1;1,0>:d     -1560706194:d              
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r9.0<1;1,0>:ud    0x1F:uw             
        addc (8|M0)              r26.0<1>:ud   r19.0<1;1,0>:ud   r13.0<1;1,0>:ud  {AccWrEn,Compacted,I@2}
        mov (8|M0)               r27.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x836E:uw             
        mach (8|M0)              r14.0<1>:d    r2.0<1;1,0>:ud    0xA2F9836E:ud              {AccWrEn}
(f1.0)  sel (8|M0)               r2.0<1>:d     r3.0<0;1,0>:w     0:w               {F@2}
(f1.0)  sel (8|M0)               r18.0<1>:d    r24.0<1;1,0>:d    r26.0<1;1,0>:d   {I@5}
        add3 (8|M0)              r32.0<1>:d    r2.0<1;0>:d       r8.0<1;0>:d       -120:w               {I@2}
(f1.0)  sel (8|M0)               r10.0<1>:d    r22.0<1;1,0>:d    r24.0<1;1,0>:d  
(f1.0)  sel (8|M0)               r28.0<1>:d    r20.0<1;1,0>:d    r22.0<1;1,0>:d  
(f1.0)  sel (8|M0)               r29.0<1>:d    r16.0<1;1,0>:d    r20.0<1;1,0>:d  
(f1.0)  sel (8|M0)               r13.0<1>:d    r11.0<1;1,0>:d    r16.0<1;1,0>:d  
(f1.0)  sel (8|M0)               r19.0<1>:d    r7.0<1;1,0>:d     r11.0<1;1,0>:d  
        add (8|M0)               r15.0<1>:d    r14.0<1;1,0>:d    r27.0<1;1,0>:d   {Compacted}
(f1.0)  mov (8|M0)               r15.0<1>:f    r26.0<1;1,0>:f                   {I@1}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r32.0<1;1,0>:ud   0x1F:uw              {F@1}
        and (8|M0)               r20.0<1>:d    r9.0<1;1,0>:d     31:w               {Compacted}
(f1.0)  sel (8|M0)               acc2.0<1>:d   r3.0<0;1,0>:w     0:w              
(f1.0)  mov (8|M0)               r15.0<1>:f    r18.0<1;1,0>:f                  
        add3 (8|M0)              r7.0<1>:d     acc2.0<1;0>:d     r2.0<1;0>:d       r9.0<1>:d       
(~f1.0) mov (8|M0)               r19.0<1>:f    r13.0<1;1,0>:f                  
(f1.0)  mov (8|M0)               r18.0<1>:f    r10.0<1;1,0>:f                  
(f1.0)  mov (8|M0)               r10.0<1>:f    r28.0<1;1,0>:f                  
(f1.0)  mov (8|M0)               r28.0<1>:f    r29.0<1;1,0>:f                  
(f1.0)  mov (8|M0)               r29.0<1>:f    r13.0<1;1,0>:f                  
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r7.0<1;1,0>:ud    0x1F:uw              {A@1}
(f1.0)  sel (8|M0)               r16.0<1>:d    r3.0<0;1,0>:w     0:w              
(f1.0)  mov (8|M0)               r15.0<1>:f    r18.0<1;1,0>:f                  
        add3 (8|M0)              r16.0<1>:d    r16.0<1;0>:d      acc2.0<1;0>:d     r32.0<1>:d       {I@1}
(~f1.0) mov (8|M0)               r19.0<1>:f    r29.0<1;1,0>:f                  
(f1.0)  mov (8|M0)               r18.0<1>:f    r10.0<1;1,0>:f                  
(f1.0)  mov (8|M0)               r10.0<1>:f    r28.0<1;1,0>:f                  
(f1.0)  mov (8|M0)               r28.0<1>:f    r29.0<1;1,0>:f                  
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r16.0<1;1,0>:ud   0x1F:uw              {A@1}
(f1.0)  sel (8|M0)               r11.0<1>:d    r18.0<1;1,0>:d    r15.0<1;1,0>:d  
(f1.0)  sel (8|M0)               r12.0<1>:d    r10.0<1;1,0>:d    r18.0<1;1,0>:d  
(f1.0)  sel (8|M0)               r13.0<1>:d    r3.0<0;1,0>:w     0:w              
        shl (8|M0)               r21.0<1>:d    r11.0<1;1,0>:d    r20.0<1;1,0>:d   {Compacted,I@3}
        shr (8|M0)               r22.0<1>:ud   r12.0<1;1,0>:ud   r17.0<1;1,0>:d   {I@3}
        cmp (8|M0)    (eq)f1.1   null<1>:d     r13.0<1;1,0>:d    -r16.0<1;1,0>:d  {I@3}
        or (8|M0)                r21.0<1>:d    r21.0<1;1,0>:d    r22.0<1;1,0>:d   {Compacted,I@2}
(f1.0)  sel (8|M0)               r2.0<1>:d     r28.0<1;1,0>:d    r10.0<1;1,0>:d  
(f1.0)  sel (8|M0)               r7.0<1>:d     r19.0<1;1,0>:d    r28.0<1;1,0>:d  
(f1.1)  sel (8|M0)               r8.0<1>:d     r11.0<1;1,0>:d    r21.0<1;1,0>:d   {I@3}
        shl (8|M0)               r14.0<1>:d    r12.0<1;1,0>:d    r20.0<1;1,0>:d   {Compacted}
        shr (8|M0)               r15.0<1>:ud   r2.0<1;1,0>:ud    r17.0<1;1,0>:d   {I@4}
        shr (8|M0)               r9.0<1>:ud    r8.0<1;1,0>:ud    29:w               {I@3}
        shr (8|M0)               r17.0<1>:ud   r7.0<1;1,0>:ud    r17.0<1;1,0>:d  
        or (8|M0)                r14.0<1>:d    r14.0<1;1,0>:d    r15.0<1;1,0>:d   {Compacted,I@3}
        and (8|M0)               r7.0<1>:d     r9.0<1;1,0>:d     1:w               {Compacted,I@3}
(f1.1)  mov (8|M0)               r14.0<1>:f    r12.0<1;1,0>:f                   {I@2}
        shl (8|M0)               r10.0<1>:d    r8.0<1;1,0>:d     2:w               {Compacted}
        mov (8|M0)               r24.0<1>:d    -r7.0<1;1,0>:d                   {I@2}
        shr (8|M0)               acc2.0<1>:ud  r14.0<1;1,0>:ud   30:w               {F@1}
        shl (8|M0)               r20.0<1>:d    r2.0<1;1,0>:d     r20.0<1;1,0>:d   {Compacted}
        bfn.0x1E (8|M0)          r21.0<1>:ud   r10.0<1;0>:ud     acc2.0<1;0>:ud    r24.0<1>:ud      {I@3} // (s0|s1)^s2
        or (8|M0)                r20.0<1>:d    r20.0<1;1,0>:d    r17.0<1;1,0>:d   {Compacted,I@2}
(f1.1)  mov (8|M0)               r20.0<1>:f    r2.0<1;1,0>:f                    {I@1}
        lzd (8|M0)               r2.0<1>:ud    r21.0<1;1,0>:ud                  {F@1}
        shl (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted}
        shr (8|M0)               acc2.0<1>:ud  r20.0<1;1,0>:ud   30:w              
        add (8|M0)               r12.0<1>:d    r2.0<1;1,0>:d     1:w               {Compacted,I@3}
        shl (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    2:w               {Compacted}
        bfn.0x78 (8|M0)          r13.0<1>:ud   r2.0<1;0>:ud      r34.0<0;0>:ud     r34.0<0>:ud      // (~s0|~s1)^~s2
        bfn.0x1E (8|M0)          r11.0<1>:ud   r14.0<1;0>:ud     acc2.0<1;0>:ud    r24.0<1>:ud      {I@5} // (s0|s1)^s2
        and (8|M0)               acc2.0<1>:d   r12.0<1;1,0>:d    31:w               {Compacted,I@4}
        xor (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    r24.0<1;1,0>:d   {Compacted,I@4}
        shr (8|M0)               r16.0<1>:ud   r11.0<1;1,0>:ud   r13.0<1;1,0>:d   {I@3}
        shl (8|M0)               r21.0<1>:d    r21.0<1;1,0>:d    acc2.0<1;1,0>:d 
        shl (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    acc2.0<1;1,0>:d 
        shr (8|M0)               r20.0<1>:ud   r20.0<1;1,0>:ud   r13.0<1;1,0>:d   {I@4}
        shl (8|M0)               r15.0<1>:d    r9.0<1;1,0>:d     31:w               {Compacted}
        or (8|M0)                r21.0<1>:d    r21.0<1;1,0>:d    r16.0<1;1,0>:d   {Compacted,I@4}
        or (8|M0)                r9.0<1>:d     r11.0<1;1,0>:d    r20.0<1;1,0>:d   {Compacted,I@3}
        shr (8|M0)               r22.0<1>:ud   r21.0<1;1,0>:ud   9:w               {I@2}
        shl (8|M0)               r21.0<1>:d    r21.0<1;1,0>:d    23:w               {Compacted}
        shr (8|M0)               r14.0<1>:ud   r9.0<1;1,0>:ud    9:w               {I@3}
        shl (8|M0)               r10.0<1>:d    r2.0<1;1,0>:d     23:w               {Compacted}
        or (8|M0)                r21.0<1>:d    r21.0<1;1,0>:d    r14.0<1;1,0>:d   {Compacted,I@2}
        add (8|M0)               acc2.0<1>:d   r22.0<1;1,0>:d    -r10.0<1;1,0>:d  {I@2}
        lzd (8|M0)               r16.0<1>:ud   r21.0<1;1,0>:ud                  {I@2}
        add3 (8|M0)              r17.0<1>:d    acc2.0<1;0>:d     r15.0<1;0>:d      r4.0<0>:d       
        add (8|M0)               acc2.0<1>:d   r16.0<1;1,0>:d    1:w               {Compacted,I@2}
        bfn.0x78 (8|M0)          r11.0<1>:ud   r16.0<1;0>:ud     r34.0<0;0>:ud     r34.0<0>:ud      // (~s0|~s1)^~s2
        and (8|M0)               acc2.0<1>:d   acc2.0<1;1,0>:d   31:w              
        shr (8|M0)               r11.0<1>:ud   r9.0<1;1,0>:ud    r11.0<1;1,0>:d   {I@2}
        shl (8|M0)               r21.0<1>:d    r21.0<1;1,0>:d    acc2.0<1;1,0>:d 
        add3 (8|M0)              r10.0<1>:d    r2.0<1;0>:d       r16.0<1;0>:d      1:w              
        or (8|M0)                r21.0<1>:d    r21.0<1;1,0>:d    r11.0<1;1,0>:d   {Compacted,I@2}
(W)     mov (1|M0)               r4.0<1>:f     -4.056482e+31:f                               {Compacted}
        mul (8|M0)               acc2.0<1>:f   r17.0<1;1,0>:f    0x3FC90FDA:f              
        shl (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    23:w               {Compacted,I@2}
        shr (8|M0)               r21.0<1>:ud   r21.0<1;1,0>:ud   9:w               {I@2}
(W)     mov (1|M0)               r13.0<1>:f    1.0:f                               {Compacted}
        mad (8|M0)               acc3.0<1>:f   -acc2.0<1;0>:f    r17.0<1;0>:f      r34.2<0>:f      
        add3 (8|M0)              r21.0<1>:d    r21.0<1;0>:d      -r10.0<1;0>:d     r4.0<0>:d        {A@1}
        shr (8|M0)               r2.0<1>:ud    r8.0<1;1,0>:ud    30:w              
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r17.0<1;0>:f      r34.1<0>:f       {Compacted}
        add3 (8|M0)              r20.0<1>:d    r21.0<1;0>:d      r15.0<1;0>:d      r13.0<0>:d       {A@2}
        add (8|M0)               r57.0<1>:d    r7.0<1;1,0>:d     r2.0<1;1,0>:d    {Compacted,I@2}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r20.0<1;0>:f      r34.2<0>:f       {Compacted,I@2}
        and (8|M0)    (eq)f1.1   null<1>:d     r57.0<1;1,0>:d    1:w               {I@1}
        add (8|M0)               r23.0<1>:f    acc2.0<1;1,0>:f   acc3.0<1;1,0>:f 
        add (8|M0)               acc2.0<1>:f   r23.0<1;1,0>:f    -acc2.0<1;1,0>:f {F@1}
        mul (8|M0)               r22.0<1>:f    r23.0<1;1,0>:f    r23.0<1;1,0>:f   {Compacted}
        add (8|M0)               r24.0<1>:f    acc3.0<1;1,0>:f   -acc2.0<1;1,0>:f
(f1.1)  goto (8|M0)                          L6784                  L6784                
L6648:
        mad (8|M0)               acc0.0<1>:f   r67.7<0;0>:f      r22.0<1;0>:f      r30.0<0>:f       {Compacted,F@2}
        mul (8|M0)               acc1.0<1>:f   r23.0<1;1,0>:f    r22.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   r30.1<0;0>:f      acc0.0<1;0>:f     r22.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r30.2<0;0>:f      acc0.0<1;0>:f     r22.0<1>:f       {Compacted}
        mad (8|M0)               r16.0<1>:f    r30.3<0;0>:f      acc0.0<1;0>:f     r22.0<1>:f       {Compacted}
        mul (8|M0)               acc0.0<1>:f   r16.0<1;1,0>:f    -acc1.0<1;1,0>:f {F@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r24.0<1;0>:f      r31.3<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   -r24.0<1;0>:f     acc0.0<1;0>:f     r22.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r30.4<0>:f      
        add (8|M0)               acc0.0<1>:f   r23.0<1;1,0>:f    -acc0.0<1;1,0>:f
        mov (8|M0)               r44.0<1>:f    -acc0.0<1;1,0>:f                 {Compacted}
        goto (8|M0)                          L6784                  L7040                
L6784:
        join (8|M0)                          L7040                                
L6800:
        mov (8|M0)               r7.0<1>:f     (abs)r23.0<1;1,0>:f              {Compacted}
        mad (8|M0)               acc0.0<1>:f   r30.5<0;0>:f      r22.0<1;0>:f      r30.6<0>:f      
        add (8|M0)               r11.0<1>:d    r7.0<1;1,0>:d     -1050253722:d               {F@2}
        mad (8|M0)               acc0.0<1>:f   r30.7<0;0>:f      acc0.0<1;0>:f     r22.0<1>:f       {Compacted}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r11.0<1;1,0>:ud   0xAE6667:ud              {I@1}
        add (8|M0)               r10.0<1>:d    r7.0<1;1,0>:d     -16777216:d              
        mad (8|M0)               acc0.0<1>:f   r31.0<0;0>:f      acc0.0<1;0>:f     r22.0<1>:f       {Compacted}
        mul (8|M0)               acc1.0<1>:f   r24.0<1;1,0>:f    -r23.0<1;1,0>:f  {Compacted}
        mad (8|M0)               acc0.0<1>:f   r31.1<0;0>:f      acc0.0<1;0>:f     r22.0<1>:f       {Compacted}
(f1.0)  sel (8|M0)               r17.0<1>:f    r10.0<1;1,0>:f    0.0:f               {I@1}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r7.0<1;1,0>:ud    0x3F480000:ud              {F@1}
        mad (8|M0)               acc0.0<1>:f   r31.2<0;0>:f      acc0.0<1;0>:f     r22.0<1>:f       {Compacted}
        mul (8|M0)               acc0.0<1>:f   r22.0<1;1,0>:f    acc0.0<1;1,0>:f 
(f1.0)  mov (8|M0)               r17.0<1>:ud   0x3E900000:ud                             
        mad (8|M0)               acc0.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r22.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   -r17.0<1;0>:f     r22.0<1;0>:f      r31.3<0>:f       {Compacted,I@1}
        add (8|M0)               acc2.0<1>:f   -r17.0<1;1,0>:f   1.0:f               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -acc1.0<1;1,0>:f
        add (8|M0)               r44.0<1>:f    acc2.0<1;1,0>:f   acc0.0<1;1,0>:f 
L7040:
        join (8|M0)                          L7584                                
L7056:
        shl (8|M0)               r8.0<1>:d     r57.0<1;1,0>:d    30:w               {Compacted}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r83.0<1;1,0>:ud   0x7F7FFFFF:ud             
        bfn.0x78 (8|M0)          r2.0<1>:ud    r8.0<1;0>:ud      r67.6<0;0>:ud     r44.0<1>:ud      {A@1} // (~s0|~s1)^~s2
        and (8|M0)               r121.0<1>:d   r8.0<1;1,0>:d     -2147483648:d              
(~f1.0) sel (8|M0)               r85.0<1>:f    r2.0<1;1,0>:f     qnan(0x0):f               {I@2}
(f1.1)  goto (8|M0)                          L7400                  L7400                
L7144:
        mov (8|M0)               r7.0<1>:f     (abs)r23.0<1;1,0>:f              {Compacted}
        mad (8|M0)               acc0.0<1>:f   r30.5<0;0>:f      r22.0<1;0>:f      r30.6<0>:f      
        add (8|M0)               r11.0<1>:d    r7.0<1;1,0>:d     -1050253722:d               {F@2}
        mad (8|M0)               acc0.0<1>:f   r30.7<0;0>:f      acc0.0<1;0>:f     r22.0<1>:f       {Compacted}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r11.0<1;1,0>:ud   0xAE6667:ud              {I@1}
        add (8|M0)               r10.0<1>:d    r7.0<1;1,0>:d     -16777216:d              
        mad (8|M0)               acc0.0<1>:f   r31.0<0;0>:f      acc0.0<1;0>:f     r22.0<1>:f       {Compacted}
        mul (8|M0)               acc1.0<1>:f   r24.0<1;1,0>:f    -r23.0<1;1,0>:f  {Compacted}
        mad (8|M0)               acc0.0<1>:f   r31.1<0;0>:f      acc0.0<1;0>:f     r22.0<1>:f       {Compacted}
(f1.1)  sel (8|M0)               r17.0<1>:f    r10.0<1;1,0>:f    0.0:f               {I@1}
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r7.0<1;1,0>:ud    0x3F480000:ud              {F@1}
        mad (8|M0)               acc0.0<1>:f   r31.2<0;0>:f      acc0.0<1;0>:f     r22.0<1>:f       {Compacted}
        mul (8|M0)               acc0.0<1>:f   r22.0<1;1,0>:f    acc0.0<1;1,0>:f 
(f1.1)  mov (8|M0)               r17.0<1>:ud   0x3E900000:ud                             
        mad (8|M0)               acc0.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r22.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   -r17.0<1;0>:f     r22.0<1;0>:f      r31.3<0>:f       {Compacted,I@1}
        add (8|M0)               acc2.0<1>:f   -r17.0<1;1,0>:f   1.0:f               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -acc1.0<1;1,0>:f
        add (8|M0)               r41.0<1>:f    acc2.0<1;1,0>:f   acc0.0<1;1,0>:f 
        goto (8|M0)                          L7400                  L7528                
L7400:
        join (8|M0)                          L7528                                
L7416:
        mad (8|M0)               acc0.0<1>:f   r67.7<0;0>:f      r22.0<1;0>:f      r30.0<0>:f       {Compacted}
        mul (8|M0)               acc1.0<1>:f   r23.0<1;1,0>:f    r22.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   r30.1<0;0>:f      acc0.0<1;0>:f     r22.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r30.2<0;0>:f      acc0.0<1;0>:f     r22.0<1>:f       {Compacted}
        mad (8|M0)               r16.0<1>:f    r30.3<0;0>:f      acc0.0<1;0>:f     r22.0<1>:f       {Compacted}
        mul (8|M0)               acc0.0<1>:f   r16.0<1;1,0>:f    -acc1.0<1;1,0>:f {F@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r24.0<1;0>:f      r31.3<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   -r24.0<1;0>:f     acc0.0<1;0>:f     r22.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r30.4<0>:f      
        add (8|M0)               r41.0<1>:f    r23.0<1;1,0>:f    -acc0.0<1;1,0>:f
L7528:
        join (8|M0)                          L7584                                
L7544:
        xor (8|M0)               r8.0<1>:d     r50.0<1;1,0>:d    r41.0<1;1,0>:d   {Compacted,F@1}
        bfn.0x96 (8|M0)          r2.0<1>:ud    r8.0<1;0>:ud      r121.0<1;0>:ud    r83.0<1>:ud      {I@1} // s0^s1^s2
(~f1.0) sel (8|M0)               r84.0<1>:f    r2.0<1;1,0>:f     qnan(0x0):f               {I@1}
L7584:
        join (8|M0)                          L7600                                
L7600:
        add (8|M0)               r2.0<1>:d     r120.0<1;1,0>:d   -7:w               {Compacted,F@1}
(W)     mov (1|M0)               r3.0<1>:f     qnan(0x3FFFF8):f                              
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r2.0<1;1,0>:ud    0x1C:uw              {I@1}
(f1.0)  sel (8|M0)               r7.0<1>:d     r3.0<0;1,0>:d     2147483612:d               {F@1}
(~f0.0) sel (8|M0)               r83.0<1>:d    r7.0<1;1,0>:d     0:w               {I@1}
(f0.0)  goto (8|M0)                          L7736                  L7736                
L7688:
(~f0.1) mov (8|M0)               r76.0<1>:f    r6.1<0;1,0>:f                   
(f0.1)  mov (8|M0)               r76.0<1>:f    r6.2<0;1,0>:f                   
        goto (8|M0)                          L7736                  L7760                
L7736:
        join (8|M0)                          L7760                                
L7752:
        mov (8|M0)               r76.0<1>:f    r34.3<0;1,0>:f                   {Compacted}
L7760:
        join (8|M0)                          L7776                                
L7776:
        and (8|M0)    (eq)f1.1   r8.0<1>:d     r117.0<1;1,0>:d   2139095040:d              
(W)     mov (1|M0)               r3.0<1>:f     0x4F800000:f                               {Compacted}
        add (8|M0)               acc0.0<1>:d   r120.0<1;1,0>:d   r83.0<1;1,0>:d   {I@6}
        and (8|M0)    (eq)f1.0   null<1>:d     r117.0<1;1,0>:d   8388607:d              
(f1.1)  sel (8|M0)               r9.0<1>:f     r3.0<0;1,0>:f     1.0:f               {F@1}
        cmp (8|M0)    (ge)f1.1   null<1>:ud    r8.0<1;1,0>:ud    0x64000000:ud              {A@1}
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   1:w              
        or (8|M0)                r2.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@1}
(f1.1)  mov (8|M0)               r9.0<1>:f     0x2F800000:f                              
        cmp (8|M0)    (eq)f1.1   null<1>:d     r8.0<1;1,0>:d     0:w               {F@1}
        mov (8|M0)               r7.0<1>:f     r2.0<1;1,0>:ud                   {Compacted,I@2}
(W)     mov (1|M0)               r2.0<1>:hf    0x1:hf                             
        mul (8|M0)               r10.0<1>:f    r117.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted}
(f1.1)  sel (8|M0)               r11.0<1>:uw   r2.0<0;1,0>:uw    0x0:uw              {F@2}
(f1.0)  sel (8|M0)               r12.0<1>:uw   r2.0<0;1,0>:uw    0x0:uw             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r10.0<1>:f    r10.0<1;1,0>:f                   {$6}
        or (8|M0)     (ne)f1.1   null<1>:uw    r11.0<1;1,0>:uw   r12.0<1;1,0>:uw  {I@1}
        mul (8|M0)               acc0.0<1>:f   r10.0<1;1,0>:f    r7.0<1;1,0>:f    {Compacted,$6.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted}
(W)     not (1|M0)               f1.0<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:f     r7.0<1;1,0>:f     r117.0<1;1,0>:f  {I@1}
(~f1.0) sel (8|M0)               r12.0<1>:f    acc0.0<1;1,0>:f   1.0:f              
        mul (8|M0)               acc0.0<1>:f   r12.0<1;1,0>:f    4097.0:f               {F@1}
        add (8|M0)               acc1.0<1>:f   r12.0<1;1,0>:f    -acc0.0<1;1,0>:f
        add (8|M0)               r43.0<1>:f    acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mul (8|M0)               r13.0<1>:f    r43.0<1;1,0>:f    0x41136000:f               {F@1}
        add (8|M0)               r69.0<1>:f    r12.0<1;1,0>:f    -r43.0<1;1,0>:f  {Compacted}
        mov (8|M0)               r8.0<1>:f     (abs)r13.0<1;1,0>:f              {Compacted,F@2}
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r8.0<1;1,0>:ud    0x42819F00:ud              {F@1}
(~f1.1) cmp (8|M0)    (gt)f1.1   null<1>:ud    r12.0<1;1,0>:ud   0x7F7FFFFF:ud             
(f1.1)  goto (8|M0)                          L8544                  L8544                
L8208:
        mul (8|M0)               acc0.0<1>:f   r13.0<1;1,0>:f    1.442695e+00:f              
        mul (8|M0)               r2.0<1>:f     r69.0<1;1,0>:f    0xBA1C8896:f              
        add (8|M0)               r9.0<1>:f     acc0.0<1;1,0>:f   0x4B400000:f               {Compacted}
        mul (8|M0)               acc0.0<1>:f   r69.0<1;1,0>:f    0x41136000:f              
        add (8|M0)               acc2.0<1>:f   r9.0<1;1,0>:f     0xCB400000:f               {Compacted,F@2}
        mul (8|M0)               acc3.0<1>:f   r43.0<1;1,0>:f    0xBA1C8896:f              
        mul (8|M0)               acc1.0<1>:f   acc2.0<1;1,0>:f   0x3F317200:f              
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted}
        mul (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   0x35BFBE8E:f              
        add (8|M0)               acc1.0<1>:f   r13.0<1;1,0>:f    -acc1.0<1;1,0>:f
        add (8|M0)               acc0.0<1>:f   acc3.0<1;1,0>:f   acc0.0<1;1,0>:f 
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   -acc2.0<1;1,0>:f
        shl (8|M0)               r11.0<1>:d    r9.0<1;1,0>:d     23:w               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   0x3C07D9FE:f              
        add (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   0x3D2B8392:f              
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   0x3E2AACAC:f              
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   0x3EFFFF34:f              
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   9.999999e-01:f              
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r8.0<1>:f     acc0.0<1;1,0>:f   1.0:f               {Compacted,I@4}
        add (8|M0)               r121.0<1>:d   r11.0<1;1,0>:d    r8.0<1;1,0>:d    {Compacted,A@1}
        goto (8|M0)                          L8544                  L9928                
L8544:
        join (8|M0)                          L9928                                
L8560:
        shr (8|M0)               r124.0<1>:ud  r12.0<1;1,0>:ud   23:w              
        and (8|M0)               r87.0<1>:d    r12.0<1;1,0>:d    8388607:d              
        bfn.0xF8 (8|M0)          r2.0<1>:ud    r12.0<1;0>:ud     r67.5<0;0>:ud     r124.0<1>:ud     {I@2} // s0&s1|s2
        cmp (8|M0)    (eq)f1.0   null<1>:d     r2.0<1;1,0>:d     0:w               {I@1}
(f1.0)  goto (8|M0)                          L9904                  L9904                
L8640:
        cmp (8|M0)    (ne)f1.0   null<1>:d     r124.0<1;1,0>:d   255:w              
(~f1.0) cmp (8|M0)    (eq)f1.0   null<1>:d     r87.0<1;1,0>:d    0:w              
(f1.0)  goto (8|M0)                          L8720                  L8720                
L8688:
        add (8|M0)               r121.0<1>:f   r12.0<1;1,0>:f    10000.0:f              
        goto (8|M0)                          L8720                  L9928                
L8720:
        join (8|M0)                          L9904                                
L8736:
        cmp (8|M0)    (ne)f1.1   null<1>:d     r124.0<1;1,0>:d   255:w              
(f1.1)  goto (8|M0)                          L8800                  L8800                
L8768:
        mul (8|M0)               r121.0<1>:f   r12.0<1;1,0>:f    1e+08:f              
        goto (8|M0)                          L8800                  L9928                
L8800:
        join (8|M0)                          L9904                                
L8816:
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r12.0<1;1,0>:ud   0x43800000:ud             
(~f1.0) goto (8|M0)                          L9864                  L9864                
L8848:
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r12.0<1;1,0>:ud   0x1F7FFFFF:ud             
(~f1.1) goto (8|M0)                          L9824                  L9824                
L8880:
        mul (8|M0)               acc0.0<1>:f   r43.0<1;1,0>:f    0x4154A000:f              
        mul (8|M0)               acc1.0<1>:f   r69.0<1;1,0>:f    0xBAB10000:f              
        mul (8|M0)               acc2.0<1>:f   r43.0<1;1,0>:f    0xBAB10000:f              
        mul (8|M0)               acc3.0<1>:f   r69.0<1;1,0>:f    0x4154A000:f              
        add (8|M0)               r11.0<1>:f    acc0.0<1;1,0>:f   98304.0:f               {Compacted}
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   acc2.0<1;1,0>:f 
(W)     mov (1|M0)               a0.0<1>:ud    r6.0<0;1,0>:d                    {A@1}
        add (8|M0)               acc1.0<1>:f   acc3.0<1;1,0>:f   acc1.0<1;1,0>:f 
        shl (8|M0)               r7.0<1>:d     r11.0<1;1,0>:d    3:w               {Compacted,F@3}
        mul (8|M0)               acc2.0<1>:f   r12.0<1;1,0>:f    2.823814e-07:f              
        and (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     1016:w               {Compacted,I@1}
        add (8|M0)               acc3.0<1>:f   r11.0<1;1,0>:f    -98304.0:f               {Compacted}
        add (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     420:w               {Compacted,I@1}
        add (8|M0)               acc1.0<1>:f   acc2.0<1;1,0>:f   acc1.0<1;1,0>:f 
        sync.nop                             null                             {Compacted,I@1}
        send.ugm (8|M0)          r115     r7      null:0  a0.0        0x22201500           {ExBSO,$7} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -acc3.0<1;1,0>:f
        shl (8|M0)               r13.0<1>:d    r11.0<1;1,0>:d    10:w               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        asr (8|M0)               r19.0<1>:d    r13.0<1;1,0>:d    17:w               {Compacted,I@1}
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   5.550411e-02:f              
        add (8|M0)               r14.0<1>:f    acc1.0<1;1,0>:f   2.402265e-01:f              
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted,F@1}
        add (8|M0)               r14.0<1>:f    acc1.0<1;1,0>:f   6.931472e-01:f              
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted,F@1}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r115.0<1;1,0>:f  {Compacted,$7.dst}
        add (8|M0)               r50.0<1>:f    acc0.0<1;1,0>:f   r116.0<1;1,0>:f  {Compacted}
        add (8|M0)               r118.0<1>:f   r115.0<1;1,0>:f   r50.0<1;1,0>:f   {Compacted,F@1}
        shr (8|M0)               r2.0<1>:ud    r118.0<1;1,0>:ud  23:w               {F@1}
        and (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     255:w               {Compacted,I@1}
        add (8|M0)               r41.0<1>:d    acc0.0<1;1,0>:d   r19.0<1;1,0>:d  
        cmp (8|M0)    (lt)f1.0   null<1>:d     r41.0<1;1,0>:d    255:w               {I@1}
(~f1.0) goto (8|M0)                          L9784                  L9784                
L9296:
        cmp (8|M0)    (gt)f1.1   null<1>:d     r41.0<1;1,0>:d    0:w              
(f1.1)  goto (8|M0)                          L9728                  L9728                
L9328:
        cmp (8|M0)    (gt)f1.0   null<1>:d     r41.0<1;1,0>:d    -10:w              
(f1.0)  goto (8|M0)                          L9512                  L9512                
L9360:
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r41.0<1;1,0>:ud   0xFFFFFFDF:ud             
(~f1.1) goto (8|M0)                          L9472                  L9472                
L9392:
        shl (8|M0)               r2.0<1>:d     r19.0<1;1,0>:d    23:w               {Compacted}
        add (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     1602224128:d               {I@1}
        and (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2139095040:d              
        mul (8|M0)               acc0.0<1>:f   r118.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,I@1}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   5.421011e-20:f               {Compacted}
        add (8|M0)               r121.0<1>:f   acc0.0<1;1,0>:f   0.0:f               {Compacted}
        goto (8|M0)                          L9472                  L9928                
L9472:
        join (8|M0)                          L9512                                
L9488:
        mov (8|M0)               r121.0<1>:f   0.0:f                               {Compacted}
        goto (8|M0)                          L9512                  L9928                
L9512:
        join (8|M0)                          L9728                                
L9528:
        mul (8|M0)               acc0.0<1>:f   r118.0<1;1,0>:f   4097.0:f              
        shl (8|M0)               r8.0<1>:d     r19.0<1;1,0>:d    23:w               {Compacted}
        add (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   -r118.0<1;1,0>:f {Compacted}
        add (8|M0)               acc2.0<1>:d   r8.0<1;1,0>:d     1602224128:d               {I@1}
        add (8|M0)               r10.0<1>:f    r115.0<1;1,0>:f   -r118.0<1;1,0>:f {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -acc1.0<1;1,0>:f
        and (8|M0)               r8.0<1>:d     acc2.0<1;1,0>:d   2139095040:d              
        add (8|M0)               acc1.0<1>:f   r50.0<1;1,0>:f    r10.0<1;1,0>:f   {Compacted,F@2}
        mul (8|M0)               acc2.0<1>:f   acc0.0<1;1,0>:f   r8.0<1;1,0>:f    {Compacted,I@1}
        add (8|M0)               acc0.0<1>:f   r118.0<1;1,0>:f   -acc0.0<1;1,0>:f
        mul (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   5.421011e-20:f               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r8.0<1;1,0>:f    {Compacted}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   5.421011e-20:f               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc2.0<1;1,0>:f   acc0.0<1;1,0>:f 
        add (8|M0)               r121.0<1>:f   acc0.0<1;1,0>:f   0.0:f               {Compacted}
        goto (8|M0)                          L9728                  L9928                
L9728:
        join (8|M0)                          L9784                                
L9744:
        shl (8|M0)               r8.0<1>:d     r41.0<1;1,0>:d    23:w               {Compacted,F@4}
        bfn.0xEA (8|M0)          r121.0<1>:ud  r8.0<1;0>:ud      r118.0<1;0>:ud    r31.4<0>:ud      {A@1} // s0|s1&s2
        goto (8|M0)                          L9784                  L9928                
L9784:
        join (8|M0)                          L9824                                
L9800:
        mov (8|M0)               r121.0<1>:f   inf:f                               {Compacted,I@3}
        goto (8|M0)                          L9824                  L9928                
L9824:
        join (8|M0)                          L9864                                
L9840:
        mov (8|M0)               r121.0<1>:f   1.0:f                               {Compacted}
        goto (8|M0)                          L9864                  L9928                
L9864:
        join (8|M0)                          L9904                                
L9880:
        mov (8|M0)               r121.0<1>:f   inf:f                               {Compacted}
        goto (8|M0)                          L9904                  L9928                
L9904:
        join (8|M0)                          L9928                                
L9920:
        mov (8|M0)               r121.0<1>:f   1.0:f                               {Compacted}
L9928:
        join (8|M0)                          L9944                                
L9944:
        and (8|M0)    (eq)f1.0   r2.0<1>:d     r121.0<1;1,0>:d   2139095040:d               {F@1}
(W)     mov (1|M0)               r3.0<1>:f     0x4F800000:f                               {Compacted}
        and (8|M0)    (eq)f1.1   null<1>:d     r121.0<1;1,0>:d   8388607:d              
(W)     mov (1|M0)               r4.0<1>:hf    0x1:hf                             
(f1.0)  sel (8|M0)               r7.0<1>:f     r3.0<0;1,0>:f     1.0:f               {F@2}
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r2.0<1;1,0>:ud    0x64000000:ud              {A@1}
(f1.1)  sel (8|M0)               r10.0<1>:uw   r4.0<0;1,0>:uw    0x0:uw             
(f1.0)  mov (8|M0)               r7.0<1>:f     0x2F800000:f                              
        cmp (8|M0)    (eq)f1.0   null<1>:d     r2.0<1;1,0>:d     0:w               {F@1}
        mul (8|M0)               r8.0<1>:f     r121.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
        math.inv (8|M0)          r8.0<1>:f     r8.0<1;1,0>:f                    {@1,$8}
(f1.0)  sel (8|M0)               r9.0<1>:uw    r4.0<0;1,0>:uw    0x0:uw             
        mul (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     r76.0<1;1,0>:f   {Compacted,$8.dst}
        or (8|M0)     (ne)f1.0   null<1>:uw    r9.0<1;1,0>:uw    r10.0<1;1,0>:uw  {I@1}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
(W)     not (1|M0)               f1.1<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     r76.0<1;1,0>:f    r121.0<1;1,0>:f  {I@1}
(~f1.1) sel (8|M0)               r51.0<1>:f    acc0.0<1;1,0>:f   1.0:f              
        cmp (8|M0)    (gt)f1.1   null<1>:f     (abs)r51.0<1;1,0>:f  10000.0:f            {F@1}
        mov (8|M0)               r106.0<1>:f   (abs)r51.0<1;1,0>:f              {Compacted}
(f1.1)  goto (8|M0)                          L10616                  L10616                
L10232:
        add (8|M0)               acc0.0<1>:f   r51.0<1;1,0>:f    0x3FC90FDB:f              
        mad (8|M0)               r13.0<1>:f    r31.5<0;0>:f      (abs)r51.0<1;0>:f  r31.6<0>:f     
        mad (8|M0)               r8.0<1>:f     r31.5<0;0>:f      acc0.0<1;0>:f     r31.6<0>:f      
        shl (8|M0)               r11.0<1>:d    r13.0<1;1,0>:d    31:w               {Compacted,F@2}
        shl (8|M0)               r7.0<1>:d     r8.0<1;1,0>:d     31:w               {Compacted,F@1}
        add (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     0xCB400000:f               {Compacted}
        add (8|M0)               acc1.0<1>:f   r13.0<1;1,0>:f    0xCB400000:f               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -0.5:f               {Compacted}
        mad (8|M0)               acc2.0<1>:f   (abs)r51.0<1;0>:f  acc1.0<1;0>:f    r31.7<0>:f      
        mad (8|M0)               acc3.0<1>:f   r51.0<1;0>:f      acc0.0<1;0>:f     r31.7<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     acc0.0<1;0>:f     r33.0<0>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     acc0.0<1;0>:f     r33.1<0>:f      
        mad (8|M0)               r9.0<1>:f     acc3.0<1;0>:f     acc0.0<1;0>:f     r33.2<0>:f      
        mad (8|M0)               acc0.0<1>:f   acc2.0<1;0>:f     acc1.0<1;0>:f     r33.0<0>:f      
        mul (8|M0)               r12.0<1>:f    r9.0<1;1,0>:f     r9.0<1;1,0>:f    {Compacted,F@2}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r33.1<0>:f      
        mad (8|M0)               acc2.0<1>:f   r33.3<0;0>:f      r12.0<1;0>:f      r33.4<0>:f       {F@2}
        mad (8|M0)               r8.0<1>:f     acc0.0<1;0>:f     acc1.0<1;0>:f     r33.2<0>:f       {I@1}
        mad (8|M0)               acc0.0<1>:f   r33.5<0;0>:f      acc2.0<1;0>:f     r12.0<1>:f       {Compacted}
        mul (8|M0)               r16.0<1>:f    r8.0<1;1,0>:f     r8.0<1;1,0>:f    {Compacted,F@2}
        mad (8|M0)               acc0.0<1>:f   r33.6<0;0>:f      acc0.0<1;0>:f     r12.0<1>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   r33.3<0;0>:f      r16.0<1;0>:f      r33.4<0>:f       {F@2}
        xor (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     r9.0<1;1,0>:d    {Compacted}
        mul (8|M0)               acc0.0<1>:f   r12.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   r33.5<0;0>:f      acc1.0<1;0>:f     r16.0<1>:f       {Compacted}
        mad (8|M0)               r88.0<1>:f    r7.0<1;0>:f       acc0.0<1;0>:f     r7.0<1>:f        {Compacted,I@1}
        mad (8|M0)               acc0.0<1>:f   r33.6<0;0>:f      acc1.0<1;0>:f     r16.0<1>:f       {Compacted}
        xor (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    r8.0<1;1,0>:d    {Compacted}
        mul (8|M0)               acc0.0<1>:f   r16.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (8|M0)               r9.0<1>:f     r11.0<1;0>:f      acc0.0<1;0>:f     r11.0<1>:f       {Compacted,I@1}
        bfn.0x78 (8|M0)          r87.0<1>:ud   r51.0<1;0>:ud     r67.6<0;0>:ud     r9.0<1>:ud       {F@1} // (~s0|~s1)^~s2
        goto (8|M0)                          L10616                  L13640                
L10616:
        join (8|M0)                          L13640                                
L10632:
        bfn.0xF8 (8|M0)          r2.0<1>:ud    r106.0<1;0>:ud    r67.5<0;0>:ud     r33.7<0>:ud      // s0&s1|s2
        shr (8|M0)               r8.0<1>:ud    r106.0<1;1,0>:ud  23:w              
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x63AB:uw              {I@2}
        mach (8|M0)              r7.0<1>:d     r2.0<1;1,0>:d     -28220501:d              
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x63AB:uw             
        mach (8|M0)              r9.0<1>:d     r2.0<1;1,0>:ud    0xFE5163AB:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x9041:uw             
        mach (8|M0)              r10.0<1>:d    r2.0<1;1,0>:d     1011060801:d              
(W)     mov (1|M0)               r3.0<1>:hf    -qnan(0x1E0):hf                             
        addc (8|M0)              r11.0<1>:ud   r10.0<1;1,0>:ud   r9.0<1;1,0>:ud   {AccWrEn,Compacted,I@1}
(W)     mov (1|M0)               r4.0<1>:f     0.5:f                               {Compacted}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x9041:uw             
        mach (8|M0)              r13.0<1>:d    r2.0<1;1,0>:ud    0x3C439041:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x9599:uw             
        add (8|M0)               r14.0<1>:d    r13.0<1;1,0>:d    r12.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r15.0<1>:d    r2.0<1;1,0>:d     -614296167:d              
        addc (8|M0)              r16.0<1>:ud   r14.0<1;1,0>:ud   r15.0<1;1,0>:ud  {AccWrEn,Compacted,I@1}
        mov (8|M0)               r17.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x9599:uw             
        mach (8|M0)              r18.0<1>:d    r2.0<1;1,0>:ud    0xDB629599:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0xDDC0:uw             
        add (8|M0)               r19.0<1>:d    r18.0<1;1,0>:d    r17.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r9.0<1>:d     r2.0<1;1,0>:d     -181084736:d              
        add (8|M0)               r17.0<1>:d    -r8.0<1;1,0>:d    24:w               {Compacted}
        addc (8|M0)              r20.0<1>:ud   r19.0<1;1,0>:ud   r9.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        and (8|M0)               r17.0<1>:d    r17.0<1;1,0>:d    31:w               {Compacted,I@2}
        mov (8|M0)               r21.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0xDDC0:uw             
        mach (8|M0)              r10.0<1>:d    r2.0<1;1,0>:ud    0xF534DDC0:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x57D1:uw             
        add (8|M0)               r13.0<1>:d    r10.0<1;1,0>:d    r21.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r14.0<1>:d    r2.0<1;1,0>:d     -64530479:d              
        addc (8|M0)              r22.0<1>:ud   r13.0<1;1,0>:ud   r14.0<1;1,0>:ud  {AccWrEn,Compacted,I@1}
        mov (8|M0)               r23.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x57D1:uw             
        mach (8|M0)              r15.0<1>:d    r2.0<1;1,0>:ud    0xFC2757D1:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x1529:uw             
        add (8|M0)               r18.0<1>:d    r15.0<1;1,0>:d    r23.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r9.0<1>:d     r2.0<1;1,0>:d     1313084713:d              
        addc (8|M0)              r24.0<1>:ud   r18.0<1;1,0>:ud   r9.0<1;1,0>:ud   {AccWrEn,Compacted,I@1}
        add (8|M0)               r9.0<1>:d     r8.0<1;1,0>:d     -120:w               {Compacted}
        mov (8|M0)               r25.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x1529:uw             
        mach (8|M0)              r10.0<1>:d    r2.0<1;1,0>:ud    0x4E441529:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x836E:uw             
        add (8|M0)               r19.0<1>:d    r10.0<1;1,0>:d    r25.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r13.0<1>:d    r2.0<1;1,0>:d     -1560706194:d              
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r9.0<1;1,0>:ud    0x1F:uw             
        addc (8|M0)              r26.0<1>:ud   r19.0<1;1,0>:ud   r13.0<1;1,0>:ud  {AccWrEn,Compacted,I@2}
        mov (8|M0)               r27.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x836E:uw             
        mach (8|M0)              r14.0<1>:d    r2.0<1;1,0>:ud    0xA2F9836E:ud              {AccWrEn}
(f1.1)  sel (8|M0)               r2.0<1>:d     r3.0<0;1,0>:w     0:w               {F@2}
(f1.1)  sel (8|M0)               r18.0<1>:d    r24.0<1;1,0>:d    r26.0<1;1,0>:d   {I@5}
        add3 (8|M0)              r32.0<1>:d    r2.0<1;0>:d       r8.0<1;0>:d       -120:w               {I@2}
(f1.1)  sel (8|M0)               r10.0<1>:d    r22.0<1;1,0>:d    r24.0<1;1,0>:d  
(f1.1)  sel (8|M0)               r28.0<1>:d    r20.0<1;1,0>:d    r22.0<1;1,0>:d  
(f1.1)  sel (8|M0)               r29.0<1>:d    r16.0<1;1,0>:d    r20.0<1;1,0>:d  
(f1.1)  sel (8|M0)               r13.0<1>:d    r11.0<1;1,0>:d    r16.0<1;1,0>:d  
(f1.1)  sel (8|M0)               r19.0<1>:d    r7.0<1;1,0>:d     r11.0<1;1,0>:d  
        add (8|M0)               r15.0<1>:d    r14.0<1;1,0>:d    r27.0<1;1,0>:d   {Compacted}
(f1.1)  mov (8|M0)               r15.0<1>:f    r26.0<1;1,0>:f                   {I@1}
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r32.0<1;1,0>:ud   0x1F:uw              {F@1}
        and (8|M0)               r20.0<1>:d    r9.0<1;1,0>:d     31:w               {Compacted}
(f1.1)  sel (8|M0)               acc2.0<1>:d   r3.0<0;1,0>:w     0:w              
(f1.1)  mov (8|M0)               r15.0<1>:f    r18.0<1;1,0>:f                  
        add3 (8|M0)              r7.0<1>:d     acc2.0<1;0>:d     r2.0<1;0>:d       r9.0<1>:d       
(~f1.1) mov (8|M0)               r19.0<1>:f    r13.0<1;1,0>:f                  
(f1.1)  mov (8|M0)               r18.0<1>:f    r10.0<1;1,0>:f                  
(f1.1)  mov (8|M0)               r10.0<1>:f    r28.0<1;1,0>:f                  
(f1.1)  mov (8|M0)               r28.0<1>:f    r29.0<1;1,0>:f                  
(f1.1)  mov (8|M0)               r29.0<1>:f    r13.0<1;1,0>:f                  
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r7.0<1;1,0>:ud    0x1F:uw              {A@1}
(f1.1)  sel (8|M0)               r16.0<1>:d    r3.0<0;1,0>:w     0:w              
(f1.1)  mov (8|M0)               r15.0<1>:f    r18.0<1;1,0>:f                  
        add3 (8|M0)              r16.0<1>:d    r16.0<1;0>:d      acc2.0<1;0>:d     r32.0<1>:d       {I@1}
(~f1.1) mov (8|M0)               r19.0<1>:f    r29.0<1;1,0>:f                  
(f1.1)  mov (8|M0)               r18.0<1>:f    r10.0<1;1,0>:f                  
(f1.1)  mov (8|M0)               r10.0<1>:f    r28.0<1;1,0>:f                  
(f1.1)  mov (8|M0)               r28.0<1>:f    r29.0<1;1,0>:f                  
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r16.0<1;1,0>:ud   0x1F:uw              {A@1}
(f1.1)  sel (8|M0)               r11.0<1>:d    r18.0<1;1,0>:d    r15.0<1;1,0>:d  
(f1.1)  sel (8|M0)               r12.0<1>:d    r10.0<1;1,0>:d    r18.0<1;1,0>:d  
(f1.1)  sel (8|M0)               r13.0<1>:d    r3.0<0;1,0>:w     0:w              
        shl (8|M0)               r21.0<1>:d    r11.0<1;1,0>:d    r20.0<1;1,0>:d   {Compacted,I@3}
        shr (8|M0)               r22.0<1>:ud   r12.0<1;1,0>:ud   r17.0<1;1,0>:d   {I@3}
        cmp (8|M0)    (eq)f1.0   null<1>:d     r13.0<1;1,0>:d    -r16.0<1;1,0>:d  {I@3}
        or (8|M0)                r21.0<1>:d    r21.0<1;1,0>:d    r22.0<1;1,0>:d   {Compacted,I@2}
(f1.1)  sel (8|M0)               r2.0<1>:d     r28.0<1;1,0>:d    r10.0<1;1,0>:d  
(f1.1)  sel (8|M0)               r7.0<1>:d     r19.0<1;1,0>:d    r28.0<1;1,0>:d  
(f1.0)  sel (8|M0)               r8.0<1>:d     r11.0<1;1,0>:d    r21.0<1;1,0>:d   {I@3}
        shl (8|M0)               r14.0<1>:d    r12.0<1;1,0>:d    r20.0<1;1,0>:d   {Compacted}
        shr (8|M0)               r15.0<1>:ud   r2.0<1;1,0>:ud    r17.0<1;1,0>:d   {I@4}
        shr (8|M0)               r9.0<1>:ud    r8.0<1;1,0>:ud    29:w               {I@3}
        shr (8|M0)               r17.0<1>:ud   r7.0<1;1,0>:ud    r17.0<1;1,0>:d  
        or (8|M0)                r14.0<1>:d    r14.0<1;1,0>:d    r15.0<1;1,0>:d   {Compacted,I@3}
        and (8|M0)               r7.0<1>:d     r9.0<1;1,0>:d     1:w               {Compacted,I@3}
(f1.0)  mov (8|M0)               r14.0<1>:f    r12.0<1;1,0>:f                   {I@2}
        shl (8|M0)               r10.0<1>:d    r8.0<1;1,0>:d     2:w               {Compacted}
        mov (8|M0)               r24.0<1>:d    -r7.0<1;1,0>:d                   {I@2}
        shr (8|M0)               acc2.0<1>:ud  r14.0<1;1,0>:ud   30:w               {F@1}
        shl (8|M0)               r20.0<1>:d    r2.0<1;1,0>:d     r20.0<1;1,0>:d   {Compacted}
        bfn.0x1E (8|M0)          r21.0<1>:ud   r10.0<1;0>:ud     acc2.0<1;0>:ud    r24.0<1>:ud      {I@3} // (s0|s1)^s2
        or (8|M0)                r20.0<1>:d    r20.0<1;1,0>:d    r17.0<1;1,0>:d   {Compacted,I@2}
(f1.0)  mov (8|M0)               r20.0<1>:f    r2.0<1;1,0>:f                    {I@1}
        lzd (8|M0)               r2.0<1>:ud    r21.0<1;1,0>:ud                  {F@1}
        shl (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted}
        shr (8|M0)               acc2.0<1>:ud  r20.0<1;1,0>:ud   30:w              
        add (8|M0)               r12.0<1>:d    r2.0<1;1,0>:d     1:w               {Compacted,I@3}
        shl (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    2:w               {Compacted}
        bfn.0x78 (8|M0)          r13.0<1>:ud   r2.0<1;0>:ud      r34.0<0;0>:ud     r34.0<0>:ud      // (~s0|~s1)^~s2
        bfn.0x1E (8|M0)          r11.0<1>:ud   r14.0<1;0>:ud     acc2.0<1;0>:ud    r24.0<1>:ud      {I@5} // (s0|s1)^s2
        and (8|M0)               acc2.0<1>:d   r12.0<1;1,0>:d    31:w               {Compacted,I@4}
        xor (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    r24.0<1;1,0>:d   {Compacted,I@4}
        shr (8|M0)               r16.0<1>:ud   r11.0<1;1,0>:ud   r13.0<1;1,0>:d   {I@3}
        shl (8|M0)               r21.0<1>:d    r21.0<1;1,0>:d    acc2.0<1;1,0>:d 
        shl (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    acc2.0<1;1,0>:d 
        shr (8|M0)               r20.0<1>:ud   r20.0<1;1,0>:ud   r13.0<1;1,0>:d   {I@4}
        shl (8|M0)               r15.0<1>:d    r9.0<1;1,0>:d     31:w               {Compacted}
        or (8|M0)                r21.0<1>:d    r21.0<1;1,0>:d    r16.0<1;1,0>:d   {Compacted,I@4}
        or (8|M0)                r9.0<1>:d     r11.0<1;1,0>:d    r20.0<1;1,0>:d   {Compacted,I@3}
        shr (8|M0)               r22.0<1>:ud   r21.0<1;1,0>:ud   9:w               {I@2}
        shl (8|M0)               r21.0<1>:d    r21.0<1;1,0>:d    23:w               {Compacted}
        shr (8|M0)               r14.0<1>:ud   r9.0<1;1,0>:ud    9:w               {I@3}
        shl (8|M0)               r10.0<1>:d    r2.0<1;1,0>:d     23:w               {Compacted}
        or (8|M0)                r21.0<1>:d    r21.0<1;1,0>:d    r14.0<1;1,0>:d   {Compacted,I@2}
        add (8|M0)               acc2.0<1>:d   r22.0<1;1,0>:d    -r10.0<1;1,0>:d  {I@2}
        lzd (8|M0)               r16.0<1>:ud   r21.0<1;1,0>:ud                  {I@2}
        add3 (8|M0)              r17.0<1>:d    acc2.0<1;0>:d     r15.0<1;0>:d      r4.0<0>:d       
        add (8|M0)               acc2.0<1>:d   r16.0<1;1,0>:d    1:w               {Compacted,I@2}
        bfn.0x78 (8|M0)          r11.0<1>:ud   r16.0<1;0>:ud     r34.0<0;0>:ud     r34.0<0>:ud      // (~s0|~s1)^~s2
        and (8|M0)               acc2.0<1>:d   acc2.0<1;1,0>:d   31:w              
        shr (8|M0)               r11.0<1>:ud   r9.0<1;1,0>:ud    r11.0<1;1,0>:d   {I@2}
        shl (8|M0)               r21.0<1>:d    r21.0<1;1,0>:d    acc2.0<1;1,0>:d 
        add3 (8|M0)              r10.0<1>:d    r2.0<1;0>:d       r16.0<1;0>:d      1:w              
        or (8|M0)                r21.0<1>:d    r21.0<1;1,0>:d    r11.0<1;1,0>:d   {Compacted,I@2}
(W)     mov (1|M0)               r4.0<1>:f     -4.056482e+31:f                               {Compacted}
        mul (8|M0)               acc2.0<1>:f   r17.0<1;1,0>:f    0x3FC90FDA:f              
        shl (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    23:w               {Compacted,I@2}
        shr (8|M0)               r21.0<1>:ud   r21.0<1;1,0>:ud   9:w               {I@2}
(W)     mov (1|M0)               r13.0<1>:f    1.0:f                               {Compacted}
        mad (8|M0)               acc3.0<1>:f   -acc2.0<1;0>:f    r17.0<1;0>:f      r34.2<0>:f      
        add3 (8|M0)              r21.0<1>:d    r21.0<1;0>:d      -r10.0<1;0>:d     r4.0<0>:d        {A@1}
        shr (8|M0)               r2.0<1>:ud    r8.0<1;1,0>:ud    30:w              
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r17.0<1;0>:f      r34.1<0>:f       {Compacted}
        add3 (8|M0)              r20.0<1>:d    r21.0<1;0>:d      r15.0<1;0>:d      r13.0<0>:d       {A@2}
        add (8|M0)               r60.0<1>:d    r7.0<1;1,0>:d     r2.0<1;1,0>:d    {Compacted,I@2}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r20.0<1;0>:f      r34.2<0>:f       {Compacted,I@2}
        and (8|M0)    (eq)f1.1   null<1>:d     r60.0<1;1,0>:d    1:w               {I@1}
        add (8|M0)               r24.0<1>:f    acc2.0<1;1,0>:f   acc3.0<1;1,0>:f 
        add (8|M0)               acc2.0<1>:f   r24.0<1;1,0>:f    -acc2.0<1;1,0>:f {F@1}
        mul (8|M0)               r23.0<1>:f    r24.0<1;1,0>:f    r24.0<1;1,0>:f   {Compacted}
        add (8|M0)               r25.0<1>:f    acc3.0<1;1,0>:f   -acc2.0<1;1,0>:f
(f1.1)  goto (8|M0)                          L12840                  L12840                
L12704:
        mad (8|M0)               acc0.0<1>:f   r67.7<0;0>:f      r23.0<1;0>:f      r30.0<0>:f       {Compacted,F@2}
        mul (8|M0)               acc1.0<1>:f   r24.0<1;1,0>:f    r23.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   r30.1<0;0>:f      acc0.0<1;0>:f     r23.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r30.2<0;0>:f      acc0.0<1;0>:f     r23.0<1>:f       {Compacted}
        mad (8|M0)               r16.0<1>:f    r30.3<0;0>:f      acc0.0<1;0>:f     r23.0<1>:f       {Compacted}
        mul (8|M0)               acc0.0<1>:f   r16.0<1;1,0>:f    -acc1.0<1;1,0>:f {F@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r25.0<1;0>:f      r31.3<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   -r25.0<1;0>:f     acc0.0<1;0>:f     r23.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r30.4<0>:f      
        add (8|M0)               acc0.0<1>:f   r24.0<1;1,0>:f    -acc0.0<1;1,0>:f
        mov (8|M0)               r47.0<1>:f    -acc0.0<1;1,0>:f                 {Compacted}
        goto (8|M0)                          L12840                  L13096                
L12840:
        join (8|M0)                          L13096                                
L12856:
        mov (8|M0)               r7.0<1>:f     (abs)r24.0<1;1,0>:f              {Compacted}
        mad (8|M0)               acc0.0<1>:f   r30.5<0;0>:f      r23.0<1;0>:f      r30.6<0>:f      
        add (8|M0)               r11.0<1>:d    r7.0<1;1,0>:d     -1050253722:d               {F@2}
        mad (8|M0)               acc0.0<1>:f   r30.7<0;0>:f      acc0.0<1;0>:f     r23.0<1>:f       {Compacted}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r11.0<1;1,0>:ud   0xAE6667:ud              {I@1}
        add (8|M0)               r10.0<1>:d    r7.0<1;1,0>:d     -16777216:d              
        mad (8|M0)               acc0.0<1>:f   r31.0<0;0>:f      acc0.0<1;0>:f     r23.0<1>:f       {Compacted}
        mul (8|M0)               acc1.0<1>:f   r25.0<1;1,0>:f    -r24.0<1;1,0>:f  {Compacted}
        mad (8|M0)               acc0.0<1>:f   r31.1<0;0>:f      acc0.0<1;0>:f     r23.0<1>:f       {Compacted}
(f1.0)  sel (8|M0)               r17.0<1>:f    r10.0<1;1,0>:f    0.0:f               {I@1}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r7.0<1;1,0>:ud    0x3F480000:ud              {F@1}
        mad (8|M0)               acc0.0<1>:f   r31.2<0;0>:f      acc0.0<1;0>:f     r23.0<1>:f       {Compacted}
        mul (8|M0)               acc0.0<1>:f   r23.0<1;1,0>:f    acc0.0<1;1,0>:f 
(f1.0)  mov (8|M0)               r17.0<1>:ud   0x3E900000:ud                             
        mad (8|M0)               acc0.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r23.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   -r17.0<1;0>:f     r23.0<1;0>:f      r31.3<0>:f       {Compacted,I@1}
        add (8|M0)               acc2.0<1>:f   -r17.0<1;1,0>:f   1.0:f               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -acc1.0<1;1,0>:f
        add (8|M0)               r47.0<1>:f    acc2.0<1;1,0>:f   acc0.0<1;1,0>:f 
L13096:
        join (8|M0)                          L13640                                
L13112:
        shl (8|M0)               r8.0<1>:d     r60.0<1;1,0>:d    30:w               {Compacted}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r106.0<1;1,0>:ud  0x7F7FFFFF:ud             
        bfn.0x78 (8|M0)          r2.0<1>:ud    r8.0<1;0>:ud      r67.6<0;0>:ud     r47.0<1>:ud      {A@1} // (~s0|~s1)^~s2
        and (8|M0)               r127.0<1>:d   r8.0<1;1,0>:d     -2147483648:d               {$1.src}
(~f1.0) sel (8|M0)               r88.0<1>:f    r2.0<1;1,0>:f     qnan(0x0):f               {I@2}
(f1.1)  goto (8|M0)                          L13456                  L13456                
L13200:
        mov (8|M0)               r7.0<1>:f     (abs)r24.0<1;1,0>:f              {Compacted}
        mad (8|M0)               acc0.0<1>:f   r30.5<0;0>:f      r23.0<1;0>:f      r30.6<0>:f      
        add (8|M0)               r11.0<1>:d    r7.0<1;1,0>:d     -1050253722:d               {F@2}
        mad (8|M0)               acc0.0<1>:f   r30.7<0;0>:f      acc0.0<1;0>:f     r23.0<1>:f       {Compacted}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r11.0<1;1,0>:ud   0xAE6667:ud              {I@1}
        add (8|M0)               r10.0<1>:d    r7.0<1;1,0>:d     -16777216:d              
        mad (8|M0)               acc0.0<1>:f   r31.0<0;0>:f      acc0.0<1;0>:f     r23.0<1>:f       {Compacted}
        mul (8|M0)               acc1.0<1>:f   r25.0<1;1,0>:f    -r24.0<1;1,0>:f  {Compacted}
        mad (8|M0)               acc0.0<1>:f   r31.1<0;0>:f      acc0.0<1;0>:f     r23.0<1>:f       {Compacted}
(f1.1)  sel (8|M0)               r17.0<1>:f    r10.0<1;1,0>:f    0.0:f               {I@1}
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r7.0<1;1,0>:ud    0x3F480000:ud              {F@1}
        mad (8|M0)               acc0.0<1>:f   r31.2<0;0>:f      acc0.0<1;0>:f     r23.0<1>:f       {Compacted}
        mul (8|M0)               acc0.0<1>:f   r23.0<1;1,0>:f    acc0.0<1;1,0>:f 
(f1.1)  mov (8|M0)               r17.0<1>:ud   0x3E900000:ud                             
        mad (8|M0)               acc0.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r23.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   -r17.0<1;0>:f     r23.0<1;0>:f      r31.3<0>:f       {Compacted,I@1}
        add (8|M0)               acc2.0<1>:f   -r17.0<1;1,0>:f   1.0:f               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -acc1.0<1;1,0>:f
        add (8|M0)               r42.0<1>:f    acc2.0<1;1,0>:f   acc0.0<1;1,0>:f 
        goto (8|M0)                          L13456                  L13584                
L13456:
        join (8|M0)                          L13584                                
L13472:
        mad (8|M0)               acc0.0<1>:f   r67.7<0;0>:f      r23.0<1;0>:f      r30.0<0>:f       {Compacted}
        mul (8|M0)               acc1.0<1>:f   r24.0<1;1,0>:f    r23.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   r30.1<0;0>:f      acc0.0<1;0>:f     r23.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r30.2<0;0>:f      acc0.0<1;0>:f     r23.0<1>:f       {Compacted}
        mad (8|M0)               r16.0<1>:f    r30.3<0;0>:f      acc0.0<1;0>:f     r23.0<1>:f       {Compacted}
        mul (8|M0)               acc0.0<1>:f   r16.0<1;1,0>:f    -acc1.0<1;1,0>:f {F@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r25.0<1;0>:f      r31.3<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   -r25.0<1;0>:f     acc0.0<1;0>:f     r23.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r30.4<0>:f      
        add (8|M0)               r42.0<1>:f    r24.0<1;1,0>:f    -acc0.0<1;1,0>:f
L13584:
        join (8|M0)                          L13640                                
L13600:
        xor (8|M0)               r8.0<1>:d     r51.0<1;1,0>:d    r42.0<1;1,0>:d   {Compacted,F@1}
        bfn.0x96 (8|M0)          r2.0<1>:ud    r8.0<1;0>:ud      r127.0<1;0>:ud    r106.0<1>:ud     {I@1} // s0^s1^s2
(~f1.0) sel (8|M0)               r87.0<1>:f    r2.0<1;1,0>:f     qnan(0x0):f               {I@1}
L13640:
        join (8|M0)                          L13656                                
L13656:
        add (8|M0)               r2.0<1>:d     r120.0<1;1,0>:d   -6:w               {Compacted,F@1}
(W)     mov (1|M0)               r3.0<1>:f     qnan(0x3FFFF8):f                              
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r2.0<1;1,0>:ud    0x1C:uw              {I@1}
(f1.1)  sel (8|M0)               r7.0<1>:d     r3.0<0;1,0>:d     2147483612:d               {F@1}
(~f0.0) sel (8|M0)               r89.0<1>:d    r7.0<1;1,0>:d     0:w               {I@1}
(f0.0)  goto (8|M0)                          L13792                  L13792                
L13744:
(~f0.1) mov (8|M0)               r78.0<1>:f    r6.1<0;1,0>:f                   
(f0.1)  mov (8|M0)               r78.0<1>:f    r6.2<0;1,0>:f                   
        goto (8|M0)                          L13792                  L13816                
L13792:
        join (8|M0)                          L13816                                
L13808:
        mov (8|M0)               r78.0<1>:f    r34.3<0;1,0>:f                   {Compacted}
L13816:
        join (8|M0)                          L13832                                
L13832:
        and (8|M0)    (eq)f1.0   r8.0<1>:d     r117.0<1;1,0>:d   2139095040:d              
        add (8|M0)               acc0.0<1>:d   r120.0<1;1,0>:d   r89.0<1;1,0>:d   {I@6}
(W)     mov (1|M0)               r3.0<1>:f     0x4F800000:f                               {Compacted}
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   1:w              
        cmp (8|M0)    (ge)f1.1   null<1>:ud    r8.0<1;1,0>:ud    0x64000000:ud              {I@3}
(f1.0)  sel (8|M0)               r9.0<1>:f     r3.0<0;1,0>:f     1.0:f               {F@1}
        or (8|M0)                r2.0<1>:d     r2.0<1;1,0>:d     4:w               {Compacted,I@2}
        and (8|M0)    (eq)f1.0   null<1>:d     r117.0<1;1,0>:d   8388607:d               {F@1}
(f1.1)  mov (8|M0)               r9.0<1>:f     0x2F800000:f                              
        cmp (8|M0)    (eq)f1.1   null<1>:d     r8.0<1;1,0>:d     0:w               {F@1}
        mov (8|M0)               r7.0<1>:f     r2.0<1;1,0>:ud                   {Compacted,I@3}
(W)     mov (1|M0)               r2.0<1>:hf    0x1:hf                             
        mul (8|M0)               r10.0<1>:f    r117.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted}
(f1.1)  sel (8|M0)               r11.0<1>:uw   r2.0<0;1,0>:uw    0x0:uw              {F@2}
(f1.0)  sel (8|M0)               r12.0<1>:uw   r2.0<0;1,0>:uw    0x0:uw             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r10.0<1>:f    r10.0<1;1,0>:f                   {$9}
        or (8|M0)     (ne)f1.1   null<1>:uw    r11.0<1;1,0>:uw   r12.0<1;1,0>:uw  {I@1}
        mul (8|M0)               acc0.0<1>:f   r10.0<1;1,0>:f    r7.0<1;1,0>:f    {Compacted,$9.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted}
(W)     not (1|M0)               f1.1<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     r7.0<1;1,0>:f     r117.0<1;1,0>:f  {I@1}
(~f1.1) sel (8|M0)               r15.0<1>:f    acc0.0<1;1,0>:f   1.0:f              
        mul (8|M0)               acc0.0<1>:f   r15.0<1;1,0>:f    4097.0:f               {F@1}
        add (8|M0)               acc1.0<1>:f   r15.0<1;1,0>:f    -acc0.0<1;1,0>:f
        add (8|M0)               r45.0<1>:f    acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mul (8|M0)               r18.0<1>:f    r45.0<1;1,0>:f    0x41136000:f               {F@1}
        add (8|M0)               r70.0<1>:f    r15.0<1;1,0>:f    -r45.0<1;1,0>:f  {Compacted}
        mov (8|M0)               r8.0<1>:f     (abs)r18.0<1;1,0>:f              {Compacted,F@2}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r8.0<1;1,0>:ud    0x42819F00:ud              {F@1}
(~f1.0) cmp (8|M0)    (gt)f1.0   null<1>:ud    r15.0<1;1,0>:ud   0x7F7FFFFF:ud             
(f1.0)  goto (8|M0)                          L14600                  L14600                
L14264:
        mul (8|M0)               acc0.0<1>:f   r18.0<1;1,0>:f    1.442695e+00:f              
        mul (8|M0)               r2.0<1>:f     r70.0<1;1,0>:f    0xBA1C8896:f              
        add (8|M0)               r9.0<1>:f     acc0.0<1;1,0>:f   0x4B400000:f               {Compacted}
        mul (8|M0)               acc0.0<1>:f   r70.0<1;1,0>:f    0x41136000:f              
        add (8|M0)               acc2.0<1>:f   r9.0<1;1,0>:f     0xCB400000:f               {Compacted,F@2}
        mul (8|M0)               acc3.0<1>:f   r45.0<1;1,0>:f    0xBA1C8896:f              
        mul (8|M0)               acc1.0<1>:f   acc2.0<1;1,0>:f   0x3F317200:f              
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted}
        mul (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   0x35BFBE8E:f              
        add (8|M0)               acc1.0<1>:f   r18.0<1;1,0>:f    -acc1.0<1;1,0>:f
        add (8|M0)               acc0.0<1>:f   acc3.0<1;1,0>:f   acc0.0<1;1,0>:f 
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   -acc2.0<1;1,0>:f
        shl (8|M0)               r11.0<1>:d    r9.0<1;1,0>:d     23:w               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   0x3C07D9FE:f              
        add (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   0x3D2B8392:f              
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   0x3E2AACAC:f              
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   0x3EFFFF34:f              
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   9.999999e-01:f              
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r8.0<1>:f     acc0.0<1;1,0>:f   1.0:f               {Compacted,I@4}
        add (8|M0)               r122.0<1>:d   r11.0<1;1,0>:d    r8.0<1;1,0>:d    {Compacted,A@1}
        goto (8|M0)                          L14600                  L15984                
L14600:
        join (8|M0)                          L15984                                
L14616:
        shr (8|M0)               r125.0<1>:ud  r15.0<1;1,0>:ud   23:w              
        and (8|M0)               r90.0<1>:d    r15.0<1;1,0>:d    8388607:d              
        bfn.0xF8 (8|M0)          r2.0<1>:ud    r15.0<1;0>:ud     r67.5<0;0>:ud     r125.0<1>:ud     {I@2} // s0&s1|s2
        cmp (8|M0)    (eq)f1.0   null<1>:d     r2.0<1;1,0>:d     0:w               {I@1}
(f1.0)  goto (8|M0)                          L15960                  L15960                
L14696:
        cmp (8|M0)    (ne)f1.1   null<1>:d     r125.0<1;1,0>:d   255:w              
(~f1.1) cmp (8|M0)    (eq)f1.1   null<1>:d     r90.0<1;1,0>:d    0:w              
(f1.1)  goto (8|M0)                          L14776                  L14776                
L14744:
        add (8|M0)               r122.0<1>:f   r15.0<1;1,0>:f    10000.0:f              
        goto (8|M0)                          L14776                  L15984                
L14776:
        join (8|M0)                          L15960                                
L14792:
        cmp (8|M0)    (ne)f1.1   null<1>:d     r125.0<1;1,0>:d   255:w              
(f1.1)  goto (8|M0)                          L14856                  L14856                
L14824:
        mul (8|M0)               r122.0<1>:f   r15.0<1;1,0>:f    1e+08:f              
        goto (8|M0)                          L14856                  L15984                
L14856:
        join (8|M0)                          L15960                                
L14872:
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r15.0<1;1,0>:ud   0x43800000:ud             
(~f1.0) goto (8|M0)                          L15920                  L15920                
L14904:
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r15.0<1;1,0>:ud   0x1F7FFFFF:ud             
(~f1.1) goto (8|M0)                          L15880                  L15880                
L14936:
        mul (8|M0)               acc0.0<1>:f   r45.0<1;1,0>:f    0x4154A000:f              
        mul (8|M0)               acc1.0<1>:f   r70.0<1;1,0>:f    0xBAB10000:f              
        mul (8|M0)               acc2.0<1>:f   r45.0<1;1,0>:f    0xBAB10000:f              
        mul (8|M0)               acc3.0<1>:f   r70.0<1;1,0>:f    0x4154A000:f              
        add (8|M0)               r11.0<1>:f    acc0.0<1;1,0>:f   98304.0:f               {Compacted}
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   acc2.0<1;1,0>:f 
(W)     mov (1|M0)               a0.0<1>:ud    r6.0<0;1,0>:d                    {A@1}
        add (8|M0)               acc1.0<1>:f   acc3.0<1;1,0>:f   acc1.0<1;1,0>:f 
        shl (8|M0)               r7.0<1>:d     r11.0<1;1,0>:d    3:w               {Compacted,F@3}
        mul (8|M0)               acc2.0<1>:f   r15.0<1;1,0>:f    2.823814e-07:f              
        and (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     1016:w               {Compacted,I@1}
        add (8|M0)               acc3.0<1>:f   r11.0<1;1,0>:f    -98304.0:f               {Compacted}
        add (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     420:w               {Compacted,I@1}
        add (8|M0)               acc1.0<1>:f   acc2.0<1;1,0>:f   acc1.0<1;1,0>:f 
        sync.nop                             null                             {Compacted,I@1}
        send.ugm (8|M0)          r113     r7      null:0  a0.0        0x22201500           {ExBSO,$10} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -acc3.0<1;1,0>:f
        shl (8|M0)               r13.0<1>:d    r11.0<1;1,0>:d    10:w               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        asr (8|M0)               r22.0<1>:d    r13.0<1;1,0>:d    17:w               {Compacted,I@1}
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   5.550411e-02:f              
        add (8|M0)               r14.0<1>:f    acc1.0<1;1,0>:f   2.402265e-01:f              
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted,F@1}
        add (8|M0)               r14.0<1>:f    acc1.0<1;1,0>:f   6.931472e-01:f              
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted,F@1}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r113.0<1;1,0>:f  {Compacted,$10.dst}
        add (8|M0)               r53.0<1>:f    acc0.0<1;1,0>:f   r114.0<1;1,0>:f  {Compacted}
        add (8|M0)               r119.0<1>:f   r113.0<1;1,0>:f   r53.0<1;1,0>:f   {Compacted,F@1}
        shr (8|M0)               r2.0<1>:ud    r119.0<1;1,0>:ud  23:w               {F@1}
        and (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     255:w               {Compacted,I@1}
        add (8|M0)               r42.0<1>:d    acc0.0<1;1,0>:d   r22.0<1;1,0>:d  
        cmp (8|M0)    (lt)f1.0   null<1>:d     r42.0<1;1,0>:d    255:w               {I@1}
(~f1.0) goto (8|M0)                          L15840                  L15840                
L15352:
        cmp (8|M0)    (gt)f1.1   null<1>:d     r42.0<1;1,0>:d    0:w              
(f1.1)  goto (8|M0)                          L15784                  L15784                
L15384:
        cmp (8|M0)    (gt)f1.0   null<1>:d     r42.0<1;1,0>:d    -10:w              
(f1.0)  goto (8|M0)                          L15568                  L15568                
L15416:
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r42.0<1;1,0>:ud   0xFFFFFFDF:ud             
(~f1.1) goto (8|M0)                          L15528                  L15528                
L15448:
        shl (8|M0)               r2.0<1>:d     r22.0<1;1,0>:d    23:w               {Compacted}
        add (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     1602224128:d               {I@1}
        and (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2139095040:d              
        mul (8|M0)               acc0.0<1>:f   r119.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,I@1}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   5.421011e-20:f               {Compacted}
        add (8|M0)               r122.0<1>:f   acc0.0<1;1,0>:f   0.0:f               {Compacted}
        goto (8|M0)                          L15528                  L15984                
L15528:
        join (8|M0)                          L15568                                
L15544:
        mov (8|M0)               r122.0<1>:f   0.0:f                               {Compacted}
        goto (8|M0)                          L15568                  L15984                
L15568:
        join (8|M0)                          L15784                                
L15584:
        mul (8|M0)               acc0.0<1>:f   r119.0<1;1,0>:f   4097.0:f              
        shl (8|M0)               r8.0<1>:d     r22.0<1;1,0>:d    23:w               {Compacted}
        add (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   -r119.0<1;1,0>:f {Compacted}
        add (8|M0)               acc2.0<1>:d   r8.0<1;1,0>:d     1602224128:d               {I@1}
        add (8|M0)               r10.0<1>:f    r113.0<1;1,0>:f   -r119.0<1;1,0>:f {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -acc1.0<1;1,0>:f
        and (8|M0)               r8.0<1>:d     acc2.0<1;1,0>:d   2139095040:d              
        add (8|M0)               acc1.0<1>:f   r53.0<1;1,0>:f    r10.0<1;1,0>:f   {Compacted,F@2}
        mul (8|M0)               acc2.0<1>:f   acc0.0<1;1,0>:f   r8.0<1;1,0>:f    {Compacted,I@1}
        add (8|M0)               acc0.0<1>:f   r119.0<1;1,0>:f   -acc0.0<1;1,0>:f
        mul (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   5.421011e-20:f               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r8.0<1;1,0>:f    {Compacted}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   5.421011e-20:f               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc2.0<1;1,0>:f   acc0.0<1;1,0>:f 
        add (8|M0)               r122.0<1>:f   acc0.0<1;1,0>:f   0.0:f               {Compacted}
        goto (8|M0)                          L15784                  L15984                
L15784:
        join (8|M0)                          L15840                                
L15800:
        shl (8|M0)               r8.0<1>:d     r42.0<1;1,0>:d    23:w               {Compacted,F@4}
        bfn.0xEA (8|M0)          r122.0<1>:ud  r8.0<1;0>:ud      r119.0<1;0>:ud    r31.4<0>:ud      {A@1} // s0|s1&s2
        goto (8|M0)                          L15840                  L15984                
L15840:
        join (8|M0)                          L15880                                
L15856:
        mov (8|M0)               r122.0<1>:f   inf:f                               {Compacted,I@3}
        goto (8|M0)                          L15880                  L15984                
L15880:
        join (8|M0)                          L15920                                
L15896:
        mov (8|M0)               r122.0<1>:f   1.0:f                               {Compacted}
        goto (8|M0)                          L15920                  L15984                
L15920:
        join (8|M0)                          L15960                                
L15936:
        mov (8|M0)               r122.0<1>:f   inf:f                               {Compacted}
        goto (8|M0)                          L15960                  L15984                
L15960:
        join (8|M0)                          L15984                                
L15976:
        mov (8|M0)               r122.0<1>:f   1.0:f                               {Compacted}
L15984:
        join (8|M0)                          L16000                                
L16000:
        and (8|M0)    (eq)f1.1   r2.0<1>:d     r122.0<1;1,0>:d   2139095040:d               {F@1}
(W)     mov (1|M0)               r3.0<1>:f     0x4F800000:f                               {Compacted}
(W)     mov (1|M0)               r4.0<1>:hf    0x1:hf                             
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r2.0<1;1,0>:ud    0x64000000:ud              {I@1}
(f1.1)  sel (8|M0)               r7.0<1>:f     r3.0<0;1,0>:f     1.0:f               {F@2}
        and (8|M0)    (eq)f1.1   null<1>:d     r122.0<1;1,0>:d   8388607:d               {F@1}
(f1.0)  mov (8|M0)               r7.0<1>:f     0x2F800000:f                              
        cmp (8|M0)    (eq)f1.0   null<1>:d     r2.0<1;1,0>:d     0:w               {F@1}
(f1.1)  sel (8|M0)               r10.0<1>:uw   r4.0<0;1,0>:uw    0x0:uw             
        mul (8|M0)               r8.0<1>:f     r122.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
(f1.0)  sel (8|M0)               r9.0<1>:uw    r4.0<0;1,0>:uw    0x0:uw             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r8.0<1>:f     r8.0<1;1,0>:f                    {$11}
        or (8|M0)     (ne)f1.0   null<1>:uw    r9.0<1;1,0>:uw    r10.0<1;1,0>:uw  {I@1}
        mul (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     r78.0<1;1,0>:f   {Compacted,$11.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
(W)     not (1|M0)               f1.0<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:f     r78.0<1;1,0>:f    r122.0<1;1,0>:f  {I@1}
(~f1.0) sel (8|M0)               r54.0<1>:f    acc0.0<1;1,0>:f   1.0:f              
        cmp (8|M0)    (gt)f1.1   null<1>:f     (abs)r54.0<1;1,0>:f  10000.0:f            {F@1}
        mov (8|M0)               r110.0<1>:f   (abs)r54.0<1;1,0>:f              {Compacted}
(f1.1)  goto (8|M0)                          L16680                  L16680                
L16296:
        add (8|M0)               acc0.0<1>:f   r54.0<1;1,0>:f    0x3FC90FDB:f              
        mad (8|M0)               r13.0<1>:f    r31.5<0;0>:f      (abs)r54.0<1;0>:f  r31.6<0>:f     
        mad (8|M0)               r8.0<1>:f     r31.5<0;0>:f      acc0.0<1;0>:f     r31.6<0>:f      
        shl (8|M0)               r11.0<1>:d    r13.0<1;1,0>:d    31:w               {Compacted,F@2}
        shl (8|M0)               r7.0<1>:d     r8.0<1;1,0>:d     31:w               {Compacted,F@1}
        add (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     0xCB400000:f               {Compacted}
        add (8|M0)               acc1.0<1>:f   r13.0<1;1,0>:f    0xCB400000:f               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -0.5:f               {Compacted}
        mad (8|M0)               acc2.0<1>:f   (abs)r54.0<1;0>:f  acc1.0<1;0>:f    r31.7<0>:f      
        mad (8|M0)               acc3.0<1>:f   r54.0<1;0>:f      acc0.0<1;0>:f     r31.7<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     acc0.0<1;0>:f     r33.0<0>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     acc0.0<1;0>:f     r33.1<0>:f      
        mad (8|M0)               r9.0<1>:f     acc3.0<1;0>:f     acc0.0<1;0>:f     r33.2<0>:f      
        mad (8|M0)               acc0.0<1>:f   acc2.0<1;0>:f     acc1.0<1;0>:f     r33.0<0>:f      
        mul (8|M0)               r12.0<1>:f    r9.0<1;1,0>:f     r9.0<1;1,0>:f    {Compacted,F@2}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r33.1<0>:f      
        mad (8|M0)               acc2.0<1>:f   r33.3<0;0>:f      r12.0<1;0>:f      r33.4<0>:f       {F@2}
        mad (8|M0)               r8.0<1>:f     acc0.0<1;0>:f     acc1.0<1;0>:f     r33.2<0>:f       {I@1}
        mad (8|M0)               acc0.0<1>:f   r33.5<0;0>:f      acc2.0<1;0>:f     r12.0<1>:f       {Compacted}
        mul (8|M0)               r16.0<1>:f    r8.0<1;1,0>:f     r8.0<1;1,0>:f    {Compacted,F@2}
        mad (8|M0)               acc0.0<1>:f   r33.6<0;0>:f      acc0.0<1;0>:f     r12.0<1>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   r33.3<0;0>:f      r16.0<1;0>:f      r33.4<0>:f       {F@2}
        xor (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     r9.0<1;1,0>:d    {Compacted}
        mul (8|M0)               acc0.0<1>:f   r12.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   r33.5<0;0>:f      acc1.0<1;0>:f     r16.0<1>:f       {Compacted}
        mad (8|M0)               r90.0<1>:f    r7.0<1;0>:f       acc0.0<1;0>:f     r7.0<1>:f        {Compacted,I@1}
        mad (8|M0)               acc0.0<1>:f   r33.6<0;0>:f      acc1.0<1;0>:f     r16.0<1>:f       {Compacted}
        xor (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    r8.0<1;1,0>:d    {Compacted}
        mul (8|M0)               acc0.0<1>:f   r16.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (8|M0)               r9.0<1>:f     r11.0<1;0>:f      acc0.0<1;0>:f     r11.0<1>:f       {Compacted,I@1}
        bfn.0x78 (8|M0)          r89.0<1>:ud   r54.0<1;0>:ud     r67.6<0;0>:ud     r9.0<1>:ud       {F@1} // (~s0|~s1)^~s2
        goto (8|M0)                          L16680                  L19704                
L16680:
        join (8|M0)                          L19704                                
L16696:
        bfn.0xF8 (8|M0)          r2.0<1>:ud    r110.0<1;0>:ud    r67.5<0;0>:ud     r33.7<0>:ud      // s0&s1|s2
        shr (8|M0)               r8.0<1>:ud    r110.0<1;1,0>:ud  23:w              
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x63AB:uw              {I@2}
        mach (8|M0)              r7.0<1>:d     r2.0<1;1,0>:d     -28220501:d              
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x63AB:uw             
        mach (8|M0)              r9.0<1>:d     r2.0<1;1,0>:ud    0xFE5163AB:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x9041:uw             
        mach (8|M0)              r10.0<1>:d    r2.0<1;1,0>:d     1011060801:d              
(W)     mov (1|M0)               r3.0<1>:hf    -qnan(0x1E0):hf                             
        addc (8|M0)              r11.0<1>:ud   r10.0<1;1,0>:ud   r9.0<1;1,0>:ud   {AccWrEn,Compacted,I@1}
(W)     mov (1|M0)               r4.0<1>:f     0.5:f                               {Compacted}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x9041:uw             
        mach (8|M0)              r13.0<1>:d    r2.0<1;1,0>:ud    0x3C439041:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x9599:uw             
        add (8|M0)               r14.0<1>:d    r13.0<1;1,0>:d    r12.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r15.0<1>:d    r2.0<1;1,0>:d     -614296167:d              
        addc (8|M0)              r16.0<1>:ud   r14.0<1;1,0>:ud   r15.0<1;1,0>:ud  {AccWrEn,Compacted,I@1}
        mov (8|M0)               r17.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x9599:uw             
        mach (8|M0)              r18.0<1>:d    r2.0<1;1,0>:ud    0xDB629599:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0xDDC0:uw             
        add (8|M0)               r19.0<1>:d    r18.0<1;1,0>:d    r17.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r9.0<1>:d     r2.0<1;1,0>:d     -181084736:d              
        add (8|M0)               r17.0<1>:d    -r8.0<1;1,0>:d    24:w               {Compacted}
        addc (8|M0)              r20.0<1>:ud   r19.0<1;1,0>:ud   r9.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        and (8|M0)               r17.0<1>:d    r17.0<1;1,0>:d    31:w               {Compacted,I@2}
        mov (8|M0)               r21.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0xDDC0:uw             
        mach (8|M0)              r10.0<1>:d    r2.0<1;1,0>:ud    0xF534DDC0:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x57D1:uw             
        add (8|M0)               r13.0<1>:d    r10.0<1;1,0>:d    r21.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r14.0<1>:d    r2.0<1;1,0>:d     -64530479:d              
        addc (8|M0)              r22.0<1>:ud   r13.0<1;1,0>:ud   r14.0<1;1,0>:ud  {AccWrEn,Compacted,I@1}
        mov (8|M0)               r23.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x57D1:uw             
        mach (8|M0)              r15.0<1>:d    r2.0<1;1,0>:ud    0xFC2757D1:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x1529:uw             
        add (8|M0)               r18.0<1>:d    r15.0<1;1,0>:d    r23.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r9.0<1>:d     r2.0<1;1,0>:d     1313084713:d              
        addc (8|M0)              r24.0<1>:ud   r18.0<1;1,0>:ud   r9.0<1;1,0>:ud   {AccWrEn,Compacted,I@1}
        add (8|M0)               r9.0<1>:d     r8.0<1;1,0>:d     -120:w               {Compacted}
        mov (8|M0)               r25.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x1529:uw             
        mach (8|M0)              r10.0<1>:d    r2.0<1;1,0>:ud    0x4E441529:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x836E:uw             
        add (8|M0)               r19.0<1>:d    r10.0<1;1,0>:d    r25.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r13.0<1>:d    r2.0<1;1,0>:d     -1560706194:d              
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r9.0<1;1,0>:ud    0x1F:uw             
        addc (8|M0)              r26.0<1>:ud   r19.0<1;1,0>:ud   r13.0<1;1,0>:ud  {AccWrEn,Compacted,I@2}
        mov (8|M0)               r27.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x836E:uw             
        mach (8|M0)              r14.0<1>:d    r2.0<1;1,0>:ud    0xA2F9836E:ud              {AccWrEn}
(f1.0)  sel (8|M0)               r2.0<1>:d     r3.0<0;1,0>:w     0:w               {F@2}
(f1.0)  sel (8|M0)               r18.0<1>:d    r24.0<1;1,0>:d    r26.0<1;1,0>:d   {I@5}
        add3 (8|M0)              r32.0<1>:d    r2.0<1;0>:d       r8.0<1;0>:d       -120:w               {I@2}
(f1.0)  sel (8|M0)               r10.0<1>:d    r22.0<1;1,0>:d    r24.0<1;1,0>:d  
(f1.0)  sel (8|M0)               r28.0<1>:d    r20.0<1;1,0>:d    r22.0<1;1,0>:d  
(f1.0)  sel (8|M0)               r29.0<1>:d    r16.0<1;1,0>:d    r20.0<1;1,0>:d  
(f1.0)  sel (8|M0)               r13.0<1>:d    r11.0<1;1,0>:d    r16.0<1;1,0>:d  
(f1.0)  sel (8|M0)               r19.0<1>:d    r7.0<1;1,0>:d     r11.0<1;1,0>:d  
        add (8|M0)               r15.0<1>:d    r14.0<1;1,0>:d    r27.0<1;1,0>:d   {Compacted}
(f1.0)  mov (8|M0)               r15.0<1>:f    r26.0<1;1,0>:f                   {I@1}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r32.0<1;1,0>:ud   0x1F:uw              {F@1}
        and (8|M0)               r20.0<1>:d    r9.0<1;1,0>:d     31:w               {Compacted}
(f1.0)  sel (8|M0)               acc2.0<1>:d   r3.0<0;1,0>:w     0:w              
(f1.0)  mov (8|M0)               r15.0<1>:f    r18.0<1;1,0>:f                  
        add3 (8|M0)              r7.0<1>:d     acc2.0<1;0>:d     r2.0<1;0>:d       r9.0<1>:d       
(~f1.0) mov (8|M0)               r19.0<1>:f    r13.0<1;1,0>:f                  
(f1.0)  mov (8|M0)               r18.0<1>:f    r10.0<1;1,0>:f                  
(f1.0)  mov (8|M0)               r10.0<1>:f    r28.0<1;1,0>:f                  
(f1.0)  mov (8|M0)               r28.0<1>:f    r29.0<1;1,0>:f                  
(f1.0)  mov (8|M0)               r29.0<1>:f    r13.0<1;1,0>:f                  
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r7.0<1;1,0>:ud    0x1F:uw              {A@1}
(f1.0)  sel (8|M0)               r16.0<1>:d    r3.0<0;1,0>:w     0:w              
(f1.0)  mov (8|M0)               r15.0<1>:f    r18.0<1;1,0>:f                  
        add3 (8|M0)              r16.0<1>:d    r16.0<1;0>:d      acc2.0<1;0>:d     r32.0<1>:d       {I@1}
(~f1.0) mov (8|M0)               r19.0<1>:f    r29.0<1;1,0>:f                  
(f1.0)  mov (8|M0)               r18.0<1>:f    r10.0<1;1,0>:f                  
(f1.0)  mov (8|M0)               r10.0<1>:f    r28.0<1;1,0>:f                  
(f1.0)  mov (8|M0)               r28.0<1>:f    r29.0<1;1,0>:f                  
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r16.0<1;1,0>:ud   0x1F:uw              {A@1}
(f1.0)  sel (8|M0)               r11.0<1>:d    r18.0<1;1,0>:d    r15.0<1;1,0>:d  
(f1.0)  sel (8|M0)               r12.0<1>:d    r10.0<1;1,0>:d    r18.0<1;1,0>:d  
(f1.0)  sel (8|M0)               r13.0<1>:d    r3.0<0;1,0>:w     0:w              
        shl (8|M0)               r21.0<1>:d    r11.0<1;1,0>:d    r20.0<1;1,0>:d   {Compacted,I@3}
        shr (8|M0)               r22.0<1>:ud   r12.0<1;1,0>:ud   r17.0<1;1,0>:d   {I@3}
        cmp (8|M0)    (eq)f1.1   null<1>:d     r13.0<1;1,0>:d    -r16.0<1;1,0>:d  {I@3}
        or (8|M0)                r21.0<1>:d    r21.0<1;1,0>:d    r22.0<1;1,0>:d   {Compacted,I@2}
(f1.0)  sel (8|M0)               r2.0<1>:d     r28.0<1;1,0>:d    r10.0<1;1,0>:d  
(f1.0)  sel (8|M0)               r7.0<1>:d     r19.0<1;1,0>:d    r28.0<1;1,0>:d  
(f1.1)  sel (8|M0)               r8.0<1>:d     r11.0<1;1,0>:d    r21.0<1;1,0>:d   {I@3}
        shl (8|M0)               r14.0<1>:d    r12.0<1;1,0>:d    r20.0<1;1,0>:d   {Compacted}
        shr (8|M0)               r15.0<1>:ud   r2.0<1;1,0>:ud    r17.0<1;1,0>:d   {I@4}
        shr (8|M0)               r9.0<1>:ud    r8.0<1;1,0>:ud    29:w               {I@3}
        shr (8|M0)               r17.0<1>:ud   r7.0<1;1,0>:ud    r17.0<1;1,0>:d  
        or (8|M0)                r14.0<1>:d    r14.0<1;1,0>:d    r15.0<1;1,0>:d   {Compacted,I@3}
        and (8|M0)               r7.0<1>:d     r9.0<1;1,0>:d     1:w               {Compacted,I@3}
(f1.1)  mov (8|M0)               r14.0<1>:f    r12.0<1;1,0>:f                   {I@2}
        shl (8|M0)               r10.0<1>:d    r8.0<1;1,0>:d     2:w               {Compacted}
        mov (8|M0)               r24.0<1>:d    -r7.0<1;1,0>:d                   {I@2}
        shr (8|M0)               acc2.0<1>:ud  r14.0<1;1,0>:ud   30:w               {F@1}
        shl (8|M0)               r20.0<1>:d    r2.0<1;1,0>:d     r20.0<1;1,0>:d   {Compacted}
        bfn.0x1E (8|M0)          r21.0<1>:ud   r10.0<1;0>:ud     acc2.0<1;0>:ud    r24.0<1>:ud      {I@3} // (s0|s1)^s2
        or (8|M0)                r20.0<1>:d    r20.0<1;1,0>:d    r17.0<1;1,0>:d   {Compacted,I@2}
(f1.1)  mov (8|M0)               r20.0<1>:f    r2.0<1;1,0>:f                    {I@1}
        lzd (8|M0)               r2.0<1>:ud    r21.0<1;1,0>:ud                  {F@1}
        shl (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted}
        shr (8|M0)               acc2.0<1>:ud  r20.0<1;1,0>:ud   30:w              
        add (8|M0)               r12.0<1>:d    r2.0<1;1,0>:d     1:w               {Compacted,I@3}
        shl (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    2:w               {Compacted}
        bfn.0x78 (8|M0)          r13.0<1>:ud   r2.0<1;0>:ud      r34.0<0;0>:ud     r34.0<0>:ud      // (~s0|~s1)^~s2
        bfn.0x1E (8|M0)          r11.0<1>:ud   r14.0<1;0>:ud     acc2.0<1;0>:ud    r24.0<1>:ud      {I@5} // (s0|s1)^s2
        and (8|M0)               acc2.0<1>:d   r12.0<1;1,0>:d    31:w               {Compacted,I@4}
        xor (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    r24.0<1;1,0>:d   {Compacted,I@4}
        shr (8|M0)               r16.0<1>:ud   r11.0<1;1,0>:ud   r13.0<1;1,0>:d   {I@3}
        shl (8|M0)               r21.0<1>:d    r21.0<1;1,0>:d    acc2.0<1;1,0>:d 
        shl (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    acc2.0<1;1,0>:d 
        shr (8|M0)               r20.0<1>:ud   r20.0<1;1,0>:ud   r13.0<1;1,0>:d   {I@4}
        shl (8|M0)               r15.0<1>:d    r9.0<1;1,0>:d     31:w               {Compacted}
        or (8|M0)                r21.0<1>:d    r21.0<1;1,0>:d    r16.0<1;1,0>:d   {Compacted,I@4}
        or (8|M0)                r9.0<1>:d     r11.0<1;1,0>:d    r20.0<1;1,0>:d   {Compacted,I@3}
        shr (8|M0)               r22.0<1>:ud   r21.0<1;1,0>:ud   9:w               {I@2}
        shl (8|M0)               r21.0<1>:d    r21.0<1;1,0>:d    23:w               {Compacted}
        shr (8|M0)               r14.0<1>:ud   r9.0<1;1,0>:ud    9:w               {I@3}
        shl (8|M0)               r10.0<1>:d    r2.0<1;1,0>:d     23:w               {Compacted}
        or (8|M0)                r21.0<1>:d    r21.0<1;1,0>:d    r14.0<1;1,0>:d   {Compacted,I@2}
        add (8|M0)               acc2.0<1>:d   r22.0<1;1,0>:d    -r10.0<1;1,0>:d  {I@2}
        lzd (8|M0)               r16.0<1>:ud   r21.0<1;1,0>:ud                  {I@2}
        add3 (8|M0)              r17.0<1>:d    acc2.0<1;0>:d     r15.0<1;0>:d      r4.0<0>:d       
        add (8|M0)               acc2.0<1>:d   r16.0<1;1,0>:d    1:w               {Compacted,I@2}
        bfn.0x78 (8|M0)          r11.0<1>:ud   r16.0<1;0>:ud     r34.0<0;0>:ud     r34.0<0>:ud      // (~s0|~s1)^~s2
        and (8|M0)               acc2.0<1>:d   acc2.0<1;1,0>:d   31:w              
        shr (8|M0)               r11.0<1>:ud   r9.0<1;1,0>:ud    r11.0<1;1,0>:d   {I@2}
        shl (8|M0)               r21.0<1>:d    r21.0<1;1,0>:d    acc2.0<1;1,0>:d 
        add3 (8|M0)              r10.0<1>:d    r2.0<1;0>:d       r16.0<1;0>:d      1:w              
        or (8|M0)                r21.0<1>:d    r21.0<1;1,0>:d    r11.0<1;1,0>:d   {Compacted,I@2}
(W)     mov (1|M0)               r4.0<1>:f     -4.056482e+31:f                               {Compacted}
        mul (8|M0)               acc2.0<1>:f   r17.0<1;1,0>:f    0x3FC90FDA:f              
        shl (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    23:w               {Compacted,I@2}
        shr (8|M0)               r21.0<1>:ud   r21.0<1;1,0>:ud   9:w               {I@2}
(W)     mov (1|M0)               r13.0<1>:f    1.0:f                               {Compacted}
        mad (8|M0)               acc3.0<1>:f   -acc2.0<1;0>:f    r17.0<1;0>:f      r34.2<0>:f      
        add3 (8|M0)              r21.0<1>:d    r21.0<1;0>:d      -r10.0<1;0>:d     r4.0<0>:d        {A@1}
        shr (8|M0)               r2.0<1>:ud    r8.0<1;1,0>:ud    30:w              
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r17.0<1;0>:f      r34.1<0>:f       {Compacted}
        add3 (8|M0)              r20.0<1>:d    r21.0<1;0>:d      r15.0<1;0>:d      r13.0<0>:d       {A@2}
        add (8|M0)               r73.0<1>:d    r7.0<1;1,0>:d     r2.0<1;1,0>:d    {Compacted,I@2}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r20.0<1;0>:f      r34.2<0>:f       {Compacted,I@2}
        and (8|M0)    (eq)f1.1   null<1>:d     r73.0<1;1,0>:d    1:w               {I@1}
        add (8|M0)               r25.0<1>:f    acc2.0<1;1,0>:f   acc3.0<1;1,0>:f 
        add (8|M0)               acc2.0<1>:f   r25.0<1;1,0>:f    -acc2.0<1;1,0>:f {F@1}
        mul (8|M0)               r26.0<1>:f    r25.0<1;1,0>:f    r25.0<1;1,0>:f   {Compacted}
        add (8|M0)               r36.0<1>:f    acc3.0<1;1,0>:f   -acc2.0<1;1,0>:f
(f1.1)  goto (8|M0)                          L18904                  L18904                
L18768:
        mad (8|M0)               acc0.0<1>:f   r67.7<0;0>:f      r26.0<1;0>:f      r30.0<0>:f       {Compacted,F@2}
        mul (8|M0)               acc1.0<1>:f   r25.0<1;1,0>:f    r26.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   r30.1<0;0>:f      acc0.0<1;0>:f     r26.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r30.2<0;0>:f      acc0.0<1;0>:f     r26.0<1>:f       {Compacted}
        mad (8|M0)               r16.0<1>:f    r30.3<0;0>:f      acc0.0<1;0>:f     r26.0<1>:f       {Compacted}
        mul (8|M0)               acc0.0<1>:f   r16.0<1;1,0>:f    -acc1.0<1;1,0>:f {F@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r36.0<1;0>:f      r31.3<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   -r36.0<1;0>:f     acc0.0<1;0>:f     r26.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r30.4<0>:f      
        add (8|M0)               acc0.0<1>:f   r25.0<1;1,0>:f    -acc0.0<1;1,0>:f
        mov (8|M0)               r49.0<1>:f    -acc0.0<1;1,0>:f                 {Compacted}
        goto (8|M0)                          L18904                  L19160                
L18904:
        join (8|M0)                          L19160                                
L18920:
        mov (8|M0)               r7.0<1>:f     (abs)r25.0<1;1,0>:f              {Compacted}
        mad (8|M0)               acc0.0<1>:f   r30.5<0;0>:f      r26.0<1;0>:f      r30.6<0>:f      
        add (8|M0)               r11.0<1>:d    r7.0<1;1,0>:d     -1050253722:d               {F@2}
        mad (8|M0)               acc0.0<1>:f   r30.7<0;0>:f      acc0.0<1;0>:f     r26.0<1>:f       {Compacted}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r11.0<1;1,0>:ud   0xAE6667:ud              {I@1}
        add (8|M0)               r10.0<1>:d    r7.0<1;1,0>:d     -16777216:d              
        mad (8|M0)               acc0.0<1>:f   r31.0<0;0>:f      acc0.0<1;0>:f     r26.0<1>:f       {Compacted}
        mul (8|M0)               acc1.0<1>:f   r36.0<1;1,0>:f    -r25.0<1;1,0>:f  {Compacted}
        mad (8|M0)               acc0.0<1>:f   r31.1<0;0>:f      acc0.0<1;0>:f     r26.0<1>:f       {Compacted}
(f1.0)  sel (8|M0)               r17.0<1>:f    r10.0<1;1,0>:f    0.0:f               {I@1}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r7.0<1;1,0>:ud    0x3F480000:ud              {F@1}
        mad (8|M0)               acc0.0<1>:f   r31.2<0;0>:f      acc0.0<1;0>:f     r26.0<1>:f       {Compacted}
        mul (8|M0)               acc0.0<1>:f   r26.0<1;1,0>:f    acc0.0<1;1,0>:f 
(f1.0)  mov (8|M0)               r17.0<1>:ud   0x3E900000:ud                             
        mad (8|M0)               acc0.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r26.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   -r17.0<1;0>:f     r26.0<1;0>:f      r31.3<0>:f       {Compacted,I@1}
        add (8|M0)               acc2.0<1>:f   -r17.0<1;1,0>:f   1.0:f               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -acc1.0<1;1,0>:f
        add (8|M0)               r49.0<1>:f    acc2.0<1;1,0>:f   acc0.0<1;1,0>:f 
L19160:
        join (8|M0)                          L19704                                
L19176:
        shl (8|M0)               r8.0<1>:d     r73.0<1;1,0>:d    30:w               {Compacted}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r110.0<1;1,0>:ud  0x7F7FFFFF:ud             
        bfn.0x78 (8|M0)          r2.0<1>:ud    r8.0<1;0>:ud      r67.6<0;0>:ud     r49.0<1>:ud      {A@1} // (~s0|~s1)^~s2
        and (8|M0)               r18.0<1>:d    r8.0<1;1,0>:d     -2147483648:d              
(~f1.0) sel (8|M0)               r90.0<1>:f    r2.0<1;1,0>:f     qnan(0x0):f               {I@2}
(f1.1)  goto (8|M0)                          L19520                  L19520                
L19264:
        mov (8|M0)               r7.0<1>:f     (abs)r25.0<1;1,0>:f              {Compacted}
        mad (8|M0)               acc0.0<1>:f   r30.5<0;0>:f      r26.0<1;0>:f      r30.6<0>:f      
        add (8|M0)               r11.0<1>:d    r7.0<1;1,0>:d     -1050253722:d               {F@2}
        mad (8|M0)               acc0.0<1>:f   r30.7<0;0>:f      acc0.0<1;0>:f     r26.0<1>:f       {Compacted}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r11.0<1;1,0>:ud   0xAE6667:ud              {I@1}
        add (8|M0)               r10.0<1>:d    r7.0<1;1,0>:d     -16777216:d              
        mad (8|M0)               acc0.0<1>:f   r31.0<0;0>:f      acc0.0<1;0>:f     r26.0<1>:f       {Compacted}
        mul (8|M0)               acc1.0<1>:f   r36.0<1;1,0>:f    -r25.0<1;1,0>:f  {Compacted}
        mad (8|M0)               acc0.0<1>:f   r31.1<0;0>:f      acc0.0<1;0>:f     r26.0<1>:f       {Compacted}
(f1.1)  sel (8|M0)               r17.0<1>:f    r10.0<1;1,0>:f    0.0:f               {I@1}
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r7.0<1;1,0>:ud    0x3F480000:ud              {F@1}
        mad (8|M0)               acc0.0<1>:f   r31.2<0;0>:f      acc0.0<1;0>:f     r26.0<1>:f       {Compacted}
        mul (8|M0)               acc0.0<1>:f   r26.0<1;1,0>:f    acc0.0<1;1,0>:f 
(f1.1)  mov (8|M0)               r17.0<1>:ud   0x3E900000:ud                             
        mad (8|M0)               acc0.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r26.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   -r17.0<1;0>:f     r26.0<1;0>:f      r31.3<0>:f       {Compacted,I@1}
        add (8|M0)               acc2.0<1>:f   -r17.0<1;1,0>:f   1.0:f               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -acc1.0<1;1,0>:f
        add (8|M0)               r43.0<1>:f    acc2.0<1;1,0>:f   acc0.0<1;1,0>:f 
        goto (8|M0)                          L19520                  L19648                
L19520:
        join (8|M0)                          L19648                                
L19536:
        mad (8|M0)               acc0.0<1>:f   r67.7<0;0>:f      r26.0<1;0>:f      r30.0<0>:f       {Compacted}
        mul (8|M0)               acc1.0<1>:f   r25.0<1;1,0>:f    r26.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   r30.1<0;0>:f      acc0.0<1;0>:f     r26.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r30.2<0;0>:f      acc0.0<1;0>:f     r26.0<1>:f       {Compacted}
        mad (8|M0)               r16.0<1>:f    r30.3<0;0>:f      acc0.0<1;0>:f     r26.0<1>:f       {Compacted}
        mul (8|M0)               acc0.0<1>:f   r16.0<1;1,0>:f    -acc1.0<1;1,0>:f {F@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r36.0<1;0>:f      r31.3<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   -r36.0<1;0>:f     acc0.0<1;0>:f     r26.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r30.4<0>:f      
        add (8|M0)               r43.0<1>:f    r25.0<1;1,0>:f    -acc0.0<1;1,0>:f
L19648:
        join (8|M0)                          L19704                                
L19664:
        xor (8|M0)               r8.0<1>:d     r54.0<1;1,0>:d    r43.0<1;1,0>:d   {Compacted,F@1}
        bfn.0x96 (8|M0)          r2.0<1>:ud    r8.0<1;0>:ud      r18.0<1;0>:ud     r110.0<1>:ud     {I@1} // s0^s1^s2
(~f1.0) sel (8|M0)               r89.0<1>:f    r2.0<1;1,0>:f     qnan(0x0):f               {I@1}
L19704:
        join (8|M0)                          L19720                                
L19720:
        add (8|M0)               r2.0<1>:d     r120.0<1;1,0>:d   -5:w               {Compacted,F@1}
(W)     mov (1|M0)               r3.0<1>:f     qnan(0x3FFFF8):f                              
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r2.0<1;1,0>:ud    0x1C:uw              {I@1}
(f1.0)  sel (8|M0)               r7.0<1>:d     r3.0<0;1,0>:d     2147483612:d               {F@1}
(~f0.0) sel (8|M0)               r98.0<1>:d    r7.0<1;1,0>:d     0:w               {I@1}
(f0.0)  goto (8|M0)                          L19856                  L19856                
L19808:
(~f0.1) mov (8|M0)               r79.0<1>:f    r6.1<0;1,0>:f                   
(f0.1)  mov (8|M0)               r79.0<1>:f    r6.2<0;1,0>:f                   
        goto (8|M0)                          L19856                  L19880                
L19856:
        join (8|M0)                          L19880                                
L19872:
        mov (8|M0)               r79.0<1>:f    r34.3<0;1,0>:f                   {Compacted}
L19880:
        join (8|M0)                          L19896                                
L19896:
        add (8|M0)               acc0.0<1>:d   r120.0<1;1,0>:d   r98.0<1;1,0>:d   {I@5}
        and (8|M0)    (eq)f1.1   r8.0<1>:d     r117.0<1;1,0>:d   2139095040:d              
(W)     mov (1|M0)               r3.0<1>:f     0x4F800000:f                               {Compacted}
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   1:w              
        or (8|M0)                r2.0<1>:d     r2.0<1;1,0>:d     6:w               {Compacted,I@1}
(f1.1)  sel (8|M0)               r9.0<1>:f     r3.0<0;1,0>:f     1.0:f               {F@1}
        cmp (8|M0)    (eq)f1.0   null<1>:d     r8.0<1;1,0>:d     0:w              
        and (8|M0)    (eq)f1.1   null<1>:d     r117.0<1;1,0>:d   8388607:d               {F@1}
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r8.0<1;1,0>:ud    0x64000000:ud             
        mov (8|M0)               r7.0<1>:f     r2.0<1;1,0>:ud                   {Compacted,I@4}
(W)     mov (1|M0)               r2.0<1>:hf    0x1:hf                             
(f1.0)  sel (8|M0)               r11.0<1>:uw   r2.0<0;1,0>:uw    0x0:uw              {F@1}
(f1.1)  sel (8|M0)               r12.0<1>:uw   r2.0<0;1,0>:uw    0x0:uw             
(f0.1)  mov (8|M0)               r9.0<1>:f     0x2F800000:f                              
        or (8|M0)     (ne)f1.0   null<1>:uw    r11.0<1;1,0>:uw   r12.0<1;1,0>:uw  {I@1}
        mul (8|M0)               r10.0<1>:f    r117.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted,F@1}
        math.inv (8|M0)          r10.0<1>:f    r10.0<1;1,0>:f                   {@1,$12}
(W)     not (1|M0)               f1.1<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc0.0<1>:f   r10.0<1;1,0>:f    r7.0<1;1,0>:f    {Compacted,$12.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted}
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     r7.0<1;1,0>:f     r117.0<1;1,0>:f  {I@1}
(~f1.1) sel (8|M0)               r16.0<1>:f    acc0.0<1;1,0>:f   1.0:f              
        mul (8|M0)               acc0.0<1>:f   r16.0<1;1,0>:f    4097.0:f               {F@1}
        add (8|M0)               acc1.0<1>:f   r16.0<1;1,0>:f    -acc0.0<1;1,0>:f
        add (8|M0)               r48.0<1>:f    acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mul (8|M0)               r21.0<1>:f    r48.0<1;1,0>:f    0x41136000:f               {F@1}
        add (8|M0)               r71.0<1>:f    r16.0<1;1,0>:f    -r48.0<1;1,0>:f  {Compacted}
        mov (8|M0)               r8.0<1>:f     (abs)r21.0<1;1,0>:f              {Compacted,F@2}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r8.0<1;1,0>:ud    0x42819F00:ud              {F@1}
(~f1.0) cmp (8|M0)    (gt)f1.0   null<1>:ud    r16.0<1;1,0>:ud   0x7F7FFFFF:ud             
(f1.0)  goto (8|M0)                          L20656                  L20656                
L20320:
        mul (8|M0)               acc0.0<1>:f   r21.0<1;1,0>:f    1.442695e+00:f              
        mul (8|M0)               r2.0<1>:f     r71.0<1;1,0>:f    0xBA1C8896:f              
        add (8|M0)               r9.0<1>:f     acc0.0<1;1,0>:f   0x4B400000:f               {Compacted}
        mul (8|M0)               acc0.0<1>:f   r71.0<1;1,0>:f    0x41136000:f              
        add (8|M0)               acc2.0<1>:f   r9.0<1;1,0>:f     0xCB400000:f               {Compacted,F@2}
        mul (8|M0)               acc3.0<1>:f   r48.0<1;1,0>:f    0xBA1C8896:f              
        mul (8|M0)               acc1.0<1>:f   acc2.0<1;1,0>:f   0x3F317200:f              
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted}
        mul (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   0x35BFBE8E:f              
        add (8|M0)               acc1.0<1>:f   r21.0<1;1,0>:f    -acc1.0<1;1,0>:f
        add (8|M0)               acc0.0<1>:f   acc3.0<1;1,0>:f   acc0.0<1;1,0>:f 
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   -acc2.0<1;1,0>:f
        shl (8|M0)               r11.0<1>:d    r9.0<1;1,0>:d     23:w               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   0x3C07D9FE:f              
        add (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   0x3D2B8392:f              
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   0x3E2AACAC:f              
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   0x3EFFFF34:f              
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   9.999999e-01:f              
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r8.0<1>:f     acc0.0<1;1,0>:f   1.0:f               {Compacted,I@4}
        add (8|M0)               r123.0<1>:d   r11.0<1;1,0>:d    r8.0<1;1,0>:d    {Compacted,A@1}
        goto (8|M0)                          L20656                  L22040                
L20656:
        join (8|M0)                          L22040                                
L20672:
        shr (8|M0)               r8.0<1>:ud    r16.0<1;1,0>:ud   23:w              
        and (8|M0)               r100.0<1>:d   r16.0<1;1,0>:d    8388607:d              
        bfn.0xF8 (8|M0)          r2.0<1>:ud    r16.0<1;0>:ud     r67.5<0;0>:ud     r8.0<1>:ud       {I@2} // s0&s1|s2
        cmp (8|M0)    (eq)f1.1   null<1>:d     r2.0<1;1,0>:d     0:w               {I@1}
(f1.1)  goto (8|M0)                          L22016                  L22016                
L20752:
        cmp (8|M0)    (ne)f0.1   null<1>:d     r8.0<1;1,0>:d     255:w              
(~f0.1) cmp (8|M0)    (eq)f0.1   null<1>:d     r100.0<1;1,0>:d   0:w              
(f0.1)  goto (8|M0)                          L20832                  L20832                
L20800:
        add (8|M0)               r123.0<1>:f   r16.0<1;1,0>:f    10000.0:f              
        goto (8|M0)                          L20832                  L22040                
L20832:
        join (8|M0)                          L22016                                
L20848:
        cmp (8|M0)    (ne)f1.0   null<1>:d     r8.0<1;1,0>:d     255:w              
(f1.0)  goto (8|M0)                          L20912                  L20912                
L20880:
        mul (8|M0)               r123.0<1>:f   r16.0<1;1,0>:f    1e+08:f              
        goto (8|M0)                          L20912                  L22040                
L20912:
        join (8|M0)                          L22016                                
L20928:
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r16.0<1;1,0>:ud   0x43800000:ud             
(~f0.1) goto (8|M0)                          L21976                  L21976                
L20960:
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r16.0<1;1,0>:ud   0x1F7FFFFF:ud             
(~f1.1) goto (8|M0)                          L21936                  L21936                
L20992:
        mul (8|M0)               acc0.0<1>:f   r48.0<1;1,0>:f    0x4154A000:f              
        mul (8|M0)               acc1.0<1>:f   r71.0<1;1,0>:f    0xBAB10000:f              
        mul (8|M0)               acc2.0<1>:f   r48.0<1;1,0>:f    0xBAB10000:f              
        mul (8|M0)               acc3.0<1>:f   r71.0<1;1,0>:f    0x4154A000:f              
        add (8|M0)               r11.0<1>:f    acc0.0<1;1,0>:f   98304.0:f               {Compacted}
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   acc2.0<1;1,0>:f 
(W)     mov (1|M0)               a0.0<1>:ud    r6.0<0;1,0>:d                    {A@1}
        add (8|M0)               acc1.0<1>:f   acc3.0<1;1,0>:f   acc1.0<1;1,0>:f 
        shl (8|M0)               r7.0<1>:d     r11.0<1;1,0>:d    3:w               {Compacted,F@3}
        mul (8|M0)               acc2.0<1>:f   r16.0<1;1,0>:f    2.823814e-07:f              
        and (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     1016:w               {Compacted,I@1}
        add (8|M0)               acc3.0<1>:f   r11.0<1;1,0>:f    -98304.0:f               {Compacted}
        add (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     420:w               {Compacted,I@1}
        add (8|M0)               acc1.0<1>:f   acc2.0<1;1,0>:f   acc1.0<1;1,0>:f 
        sync.nop                             null                             {Compacted,I@1}
        send.ugm (8|M0)          r111     r7      null:0  a0.0        0x22201500           {ExBSO,$13} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -acc3.0<1;1,0>:f
        shl (8|M0)               r13.0<1>:d    r11.0<1;1,0>:d    10:w               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        asr (8|M0)               r26.0<1>:d    r13.0<1;1,0>:d    17:w               {Compacted,I@1}
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   5.550411e-02:f              
        add (8|M0)               r14.0<1>:f    acc1.0<1;1,0>:f   2.402265e-01:f              
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted,F@1}
        add (8|M0)               r14.0<1>:f    acc1.0<1;1,0>:f   6.931472e-01:f              
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted,F@1}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r111.0<1;1,0>:f  {Compacted,$13.dst}
        add (8|M0)               r58.0<1>:f    acc0.0<1;1,0>:f   r112.0<1;1,0>:f  {Compacted}
        add (8|M0)               r121.0<1>:f   r111.0<1;1,0>:f   r58.0<1;1,0>:f   {Compacted,F@1}
        shr (8|M0)               r2.0<1>:ud    r121.0<1;1,0>:ud  23:w               {F@1}
        and (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     255:w               {Compacted,I@1}
        add (8|M0)               r44.0<1>:d    acc0.0<1;1,0>:d   r26.0<1;1,0>:d  
        cmp (8|M0)    (lt)f1.0   null<1>:d     r44.0<1;1,0>:d    255:w               {I@1}
(~f1.0) goto (8|M0)                          L21896                  L21896                
L21408:
        cmp (8|M0)    (gt)f0.1   null<1>:d     r44.0<1;1,0>:d    0:w              
(f0.1)  goto (8|M0)                          L21840                  L21840                
L21440:
        cmp (8|M0)    (gt)f1.1   null<1>:d     r44.0<1;1,0>:d    -10:w              
(f1.1)  goto (8|M0)                          L21624                  L21624                
L21472:
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r44.0<1;1,0>:ud   0xFFFFFFDF:ud             
(~f1.0) goto (8|M0)                          L21584                  L21584                
L21504:
        shl (8|M0)               r2.0<1>:d     r26.0<1;1,0>:d    23:w               {Compacted}
        add (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     1602224128:d               {I@1}
        and (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2139095040:d              
        mul (8|M0)               acc0.0<1>:f   r121.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,I@1}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   5.421011e-20:f               {Compacted}
        add (8|M0)               r123.0<1>:f   acc0.0<1;1,0>:f   0.0:f               {Compacted}
        goto (8|M0)                          L21584                  L22040                
L21584:
        join (8|M0)                          L21624                                
L21600:
        mov (8|M0)               r123.0<1>:f   0.0:f                               {Compacted}
        goto (8|M0)                          L21624                  L22040                
L21624:
        join (8|M0)                          L21840                                
L21640:
        mul (8|M0)               acc0.0<1>:f   r121.0<1;1,0>:f   4097.0:f              
        shl (8|M0)               r8.0<1>:d     r26.0<1;1,0>:d    23:w               {Compacted}
        add (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   -r121.0<1;1,0>:f {Compacted}
        add (8|M0)               acc2.0<1>:d   r8.0<1;1,0>:d     1602224128:d               {I@1}
        add (8|M0)               r10.0<1>:f    r111.0<1;1,0>:f   -r121.0<1;1,0>:f {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -acc1.0<1;1,0>:f
        and (8|M0)               r8.0<1>:d     acc2.0<1;1,0>:d   2139095040:d              
        add (8|M0)               acc1.0<1>:f   r58.0<1;1,0>:f    r10.0<1;1,0>:f   {Compacted,F@2}
        mul (8|M0)               acc2.0<1>:f   acc0.0<1;1,0>:f   r8.0<1;1,0>:f    {Compacted,I@1}
        add (8|M0)               acc0.0<1>:f   r121.0<1;1,0>:f   -acc0.0<1;1,0>:f
        mul (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   5.421011e-20:f               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r8.0<1;1,0>:f    {Compacted}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   5.421011e-20:f               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc2.0<1;1,0>:f   acc0.0<1;1,0>:f 
        add (8|M0)               r123.0<1>:f   acc0.0<1;1,0>:f   0.0:f               {Compacted}
        goto (8|M0)                          L21840                  L22040                
L21840:
        join (8|M0)                          L21896                                
L21856:
        shl (8|M0)               r8.0<1>:d     r44.0<1;1,0>:d    23:w               {Compacted,F@4}
        bfn.0xEA (8|M0)          r123.0<1>:ud  r8.0<1;0>:ud      r121.0<1;0>:ud    r31.4<0>:ud      {A@1} // s0|s1&s2
        goto (8|M0)                          L21896                  L22040                
L21896:
        join (8|M0)                          L21936                                
L21912:
        mov (8|M0)               r123.0<1>:f   inf:f                               {Compacted,I@3}
        goto (8|M0)                          L21936                  L22040                
L21936:
        join (8|M0)                          L21976                                
L21952:
        mov (8|M0)               r123.0<1>:f   1.0:f                               {Compacted}
        goto (8|M0)                          L21976                  L22040                
L21976:
        join (8|M0)                          L22016                                
L21992:
        mov (8|M0)               r123.0<1>:f   inf:f                               {Compacted}
        goto (8|M0)                          L22016                  L22040                
L22016:
        join (8|M0)                          L22040                                
L22032:
        mov (8|M0)               r123.0<1>:f   1.0:f                               {Compacted}
L22040:
        join (8|M0)                          L22056                                
L22056:
        and (8|M0)    (eq)f1.0   r2.0<1>:d     r123.0<1;1,0>:d   2139095040:d               {F@1}
(W)     mov (1|M0)               r3.0<1>:f     0x4F800000:f                               {Compacted}
(W)     mov (1|M0)               r4.0<1>:hf    0x1:hf                             
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r2.0<1;1,0>:ud    0x64000000:ud              {I@1}
(f1.0)  sel (8|M0)               r7.0<1>:f     r3.0<0;1,0>:f     1.0:f               {F@2}
        and (8|M0)    (eq)f1.0   null<1>:d     r123.0<1;1,0>:d   8388607:d               {F@1}
(f0.1)  mov (8|M0)               r7.0<1>:f     0x2F800000:f                              
        cmp (8|M0)    (eq)f0.1   null<1>:d     r2.0<1;1,0>:d     0:w               {F@1}
(f1.0)  sel (8|M0)               r10.0<1>:uw   r4.0<0;1,0>:uw    0x0:uw             
        mul (8|M0)               r8.0<1>:f     r123.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
(f0.1)  sel (8|M0)               r9.0<1>:uw    r4.0<0;1,0>:uw    0x0:uw             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r8.0<1>:f     r8.0<1;1,0>:f                    {$14}
        or (8|M0)     (ne)f0.1   null<1>:uw    r9.0<1;1,0>:uw    r10.0<1;1,0>:uw  {I@1}
        mul (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     r79.0<1;1,0>:f   {Compacted,$14.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
(W)     not (1|M0)               f1.1<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     r79.0<1;1,0>:f    r123.0<1;1,0>:f  {I@1}
(~f1.1) sel (8|M0)               r58.0<1>:f    acc0.0<1;1,0>:f   1.0:f              
        cmp (8|M0)    (gt)f1.1   null<1>:f     (abs)r58.0<1;1,0>:f  10000.0:f            {F@1}
        mov (8|M0)               r115.0<1>:f   (abs)r58.0<1;1,0>:f              {Compacted}
(f1.1)  goto (8|M0)                          L22736                  L22736                
L22352:
        add (8|M0)               acc0.0<1>:f   r58.0<1;1,0>:f    0x3FC90FDB:f              
        mad (8|M0)               r13.0<1>:f    r31.5<0;0>:f      (abs)r58.0<1;0>:f  r31.6<0>:f     
        mad (8|M0)               r8.0<1>:f     r31.5<0;0>:f      acc0.0<1;0>:f     r31.6<0>:f      
        shl (8|M0)               r11.0<1>:d    r13.0<1;1,0>:d    31:w               {Compacted,F@2}
        shl (8|M0)               r7.0<1>:d     r8.0<1;1,0>:d     31:w               {Compacted,F@1}
        add (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     0xCB400000:f               {Compacted}
        add (8|M0)               acc1.0<1>:f   r13.0<1;1,0>:f    0xCB400000:f               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -0.5:f               {Compacted}
        mad (8|M0)               acc2.0<1>:f   (abs)r58.0<1;0>:f  acc1.0<1;0>:f    r31.7<0>:f      
        mad (8|M0)               acc3.0<1>:f   r58.0<1;0>:f      acc0.0<1;0>:f     r31.7<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     acc0.0<1;0>:f     r33.0<0>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     acc0.0<1;0>:f     r33.1<0>:f      
        mad (8|M0)               r9.0<1>:f     acc3.0<1;0>:f     acc0.0<1;0>:f     r33.2<0>:f      
        mad (8|M0)               acc0.0<1>:f   acc2.0<1;0>:f     acc1.0<1;0>:f     r33.0<0>:f      
        mul (8|M0)               r12.0<1>:f    r9.0<1;1,0>:f     r9.0<1;1,0>:f    {Compacted,F@2}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r33.1<0>:f      
        mad (8|M0)               acc2.0<1>:f   r33.3<0;0>:f      r12.0<1;0>:f      r33.4<0>:f       {F@2}
        mad (8|M0)               r8.0<1>:f     acc0.0<1;0>:f     acc1.0<1;0>:f     r33.2<0>:f       {I@1}
        mad (8|M0)               acc0.0<1>:f   r33.5<0;0>:f      acc2.0<1;0>:f     r12.0<1>:f       {Compacted}
        mul (8|M0)               r16.0<1>:f    r8.0<1;1,0>:f     r8.0<1;1,0>:f    {Compacted,F@2}
        mad (8|M0)               acc0.0<1>:f   r33.6<0;0>:f      acc0.0<1;0>:f     r12.0<1>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   r33.3<0;0>:f      r16.0<1;0>:f      r33.4<0>:f       {F@2}
        xor (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     r9.0<1;1,0>:d    {Compacted}
        mul (8|M0)               acc0.0<1>:f   r12.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   r33.5<0;0>:f      acc1.0<1;0>:f     r16.0<1>:f       {Compacted}
        mad (8|M0)               r92.0<1>:f    r7.0<1;0>:f       acc0.0<1;0>:f     r7.0<1>:f        {Compacted,I@1}
        mad (8|M0)               acc0.0<1>:f   r33.6<0;0>:f      acc1.0<1;0>:f     r16.0<1>:f       {Compacted}
        xor (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    r8.0<1;1,0>:d    {Compacted}
        mul (8|M0)               acc0.0<1>:f   r16.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (8|M0)               r9.0<1>:f     r11.0<1;0>:f      acc0.0<1;0>:f     r11.0<1>:f       {Compacted,I@1}
        bfn.0x78 (8|M0)          r91.0<1>:ud   r58.0<1;0>:ud     r67.6<0;0>:ud     r9.0<1>:ud       {F@1} // (~s0|~s1)^~s2
        goto (8|M0)                          L22736                  L25760                
L22736:
        join (8|M0)                          L25760                                
L22752:
        bfn.0xF8 (8|M0)          r2.0<1>:ud    r115.0<1;0>:ud    r67.5<0;0>:ud     r33.7<0>:ud      // s0&s1|s2
        shr (8|M0)               r8.0<1>:ud    r115.0<1;1,0>:ud  23:w              
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x63AB:uw              {I@2}
        mach (8|M0)              r7.0<1>:d     r2.0<1;1,0>:d     -28220501:d              
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x63AB:uw             
        mach (8|M0)              r9.0<1>:d     r2.0<1;1,0>:ud    0xFE5163AB:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x9041:uw             
        mach (8|M0)              r10.0<1>:d    r2.0<1;1,0>:d     1011060801:d              
(W)     mov (1|M0)               r3.0<1>:hf    -qnan(0x1E0):hf                             
        addc (8|M0)              r11.0<1>:ud   r10.0<1;1,0>:ud   r9.0<1;1,0>:ud   {AccWrEn,Compacted,I@1}
(W)     mov (1|M0)               r4.0<1>:f     0.5:f                               {Compacted}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x9041:uw             
        mach (8|M0)              r13.0<1>:d    r2.0<1;1,0>:ud    0x3C439041:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x9599:uw             
        add (8|M0)               r14.0<1>:d    r13.0<1;1,0>:d    r12.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r15.0<1>:d    r2.0<1;1,0>:d     -614296167:d              
        addc (8|M0)              r16.0<1>:ud   r14.0<1;1,0>:ud   r15.0<1;1,0>:ud  {AccWrEn,Compacted,I@1}
        mov (8|M0)               r17.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x9599:uw             
        mach (8|M0)              r18.0<1>:d    r2.0<1;1,0>:ud    0xDB629599:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0xDDC0:uw             
        add (8|M0)               r19.0<1>:d    r18.0<1;1,0>:d    r17.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r9.0<1>:d     r2.0<1;1,0>:d     -181084736:d              
        add (8|M0)               r17.0<1>:d    -r8.0<1;1,0>:d    24:w               {Compacted}
        addc (8|M0)              r20.0<1>:ud   r19.0<1;1,0>:ud   r9.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        and (8|M0)               r17.0<1>:d    r17.0<1;1,0>:d    31:w               {Compacted,I@2}
        mov (8|M0)               r21.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0xDDC0:uw             
        mach (8|M0)              r10.0<1>:d    r2.0<1;1,0>:ud    0xF534DDC0:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x57D1:uw             
        add (8|M0)               r13.0<1>:d    r10.0<1;1,0>:d    r21.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r14.0<1>:d    r2.0<1;1,0>:d     -64530479:d              
        addc (8|M0)              r22.0<1>:ud   r13.0<1;1,0>:ud   r14.0<1;1,0>:ud  {AccWrEn,Compacted,I@1}
        mov (8|M0)               r23.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x57D1:uw             
        mach (8|M0)              r15.0<1>:d    r2.0<1;1,0>:ud    0xFC2757D1:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x1529:uw             
        add (8|M0)               r18.0<1>:d    r15.0<1;1,0>:d    r23.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r9.0<1>:d     r2.0<1;1,0>:d     1313084713:d              
        addc (8|M0)              r24.0<1>:ud   r18.0<1;1,0>:ud   r9.0<1;1,0>:ud   {AccWrEn,Compacted,I@1}
        add (8|M0)               r9.0<1>:d     r8.0<1;1,0>:d     -120:w               {Compacted}
        mov (8|M0)               r25.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x1529:uw             
        mach (8|M0)              r10.0<1>:d    r2.0<1;1,0>:ud    0x4E441529:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x836E:uw             
        add (8|M0)               r19.0<1>:d    r10.0<1;1,0>:d    r25.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r13.0<1>:d    r2.0<1;1,0>:d     -1560706194:d              
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r9.0<1;1,0>:ud    0x1F:uw             
        addc (8|M0)              r26.0<1>:ud   r19.0<1;1,0>:ud   r13.0<1;1,0>:ud  {AccWrEn,Compacted,I@2}
        mov (8|M0)               r27.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x836E:uw             
        mach (8|M0)              r14.0<1>:d    r2.0<1;1,0>:ud    0xA2F9836E:ud              {AccWrEn}
(f1.1)  sel (8|M0)               r2.0<1>:d     r3.0<0;1,0>:w     0:w               {F@2}
(f1.1)  sel (8|M0)               r18.0<1>:d    r24.0<1;1,0>:d    r26.0<1;1,0>:d   {I@5}
        add3 (8|M0)              r32.0<1>:d    r2.0<1;0>:d       r8.0<1;0>:d       -120:w               {I@2}
(f1.1)  sel (8|M0)               r10.0<1>:d    r22.0<1;1,0>:d    r24.0<1;1,0>:d  
(f1.1)  sel (8|M0)               r28.0<1>:d    r20.0<1;1,0>:d    r22.0<1;1,0>:d  
(f1.1)  sel (8|M0)               r29.0<1>:d    r16.0<1;1,0>:d    r20.0<1;1,0>:d  
(f1.1)  sel (8|M0)               r13.0<1>:d    r11.0<1;1,0>:d    r16.0<1;1,0>:d  
(f1.1)  sel (8|M0)               r19.0<1>:d    r7.0<1;1,0>:d     r11.0<1;1,0>:d  
        add (8|M0)               r15.0<1>:d    r14.0<1;1,0>:d    r27.0<1;1,0>:d   {Compacted}
(f1.1)  mov (8|M0)               r15.0<1>:f    r26.0<1;1,0>:f                   {I@1}
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r32.0<1;1,0>:ud   0x1F:uw              {F@1}
        and (8|M0)               r20.0<1>:d    r9.0<1;1,0>:d     31:w               {Compacted}
(f1.1)  sel (8|M0)               acc2.0<1>:d   r3.0<0;1,0>:w     0:w              
(f1.1)  mov (8|M0)               r15.0<1>:f    r18.0<1;1,0>:f                  
        add3 (8|M0)              r7.0<1>:d     acc2.0<1;0>:d     r2.0<1;0>:d       r9.0<1>:d       
(~f1.1) mov (8|M0)               r19.0<1>:f    r13.0<1;1,0>:f                  
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r7.0<1;1,0>:ud    0x1F:uw              {I@1}
(f1.1)  mov (8|M0)               r18.0<1>:f    r10.0<1;1,0>:f                  
(f1.1)  mov (8|M0)               r10.0<1>:f    r28.0<1;1,0>:f                  
(f1.1)  mov (8|M0)               r28.0<1>:f    r29.0<1;1,0>:f                  
(f0.1)  sel (8|M0)               r16.0<1>:d    r3.0<0;1,0>:w     0:w              
(f1.1)  mov (8|M0)               r29.0<1>:f    r13.0<1;1,0>:f                  
        add3 (8|M0)              r16.0<1>:d    r16.0<1;0>:d      acc2.0<1;0>:d     r32.0<1>:d       {I@1}
(f0.1)  mov (8|M0)               r15.0<1>:f    r18.0<1;1,0>:f                   {F@4}
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r16.0<1;1,0>:ud   0x1F:uw              {A@1}
(f0.1)  mov (8|M0)               r18.0<1>:f    r10.0<1;1,0>:f                  
(f0.1)  mov (8|M0)               r10.0<1>:f    r28.0<1;1,0>:f                  
(f0.1)  mov (8|M0)               r28.0<1>:f    r29.0<1;1,0>:f                  
(f1.1)  sel (8|M0)               r11.0<1>:d    r18.0<1;1,0>:d    r15.0<1;1,0>:d   {F@3}
(f1.1)  sel (8|M0)               r12.0<1>:d    r10.0<1;1,0>:d    r18.0<1;1,0>:d   {F@2}
(f1.1)  sel (8|M0)               r13.0<1>:d    r3.0<0;1,0>:w     0:w              
        shl (8|M0)               r21.0<1>:d    r11.0<1;1,0>:d    r20.0<1;1,0>:d   {Compacted,I@3}
        shr (8|M0)               r22.0<1>:ud   r12.0<1;1,0>:ud   r17.0<1;1,0>:d   {I@3}
        cmp (8|M0)    (eq)f1.0   null<1>:d     r13.0<1;1,0>:d    -r16.0<1;1,0>:d  {I@3}
        or (8|M0)                r21.0<1>:d    r21.0<1;1,0>:d    r22.0<1;1,0>:d   {Compacted,I@2}
(~f0.1) mov (8|M0)               r19.0<1>:f    r29.0<1;1,0>:f                  
(f1.1)  sel (8|M0)               r2.0<1>:d     r28.0<1;1,0>:d    r10.0<1;1,0>:d   {F@2}
(f1.0)  sel (8|M0)               r8.0<1>:d     r11.0<1;1,0>:d    r21.0<1;1,0>:d   {I@2}
        shl (8|M0)               r14.0<1>:d    r12.0<1;1,0>:d    r20.0<1;1,0>:d   {Compacted}
(f1.1)  sel (8|M0)               r7.0<1>:d     r19.0<1;1,0>:d    r28.0<1;1,0>:d   {F@1}
        shr (8|M0)               r15.0<1>:ud   r2.0<1;1,0>:ud    r17.0<1;1,0>:d   {I@4}
        shr (8|M0)               r9.0<1>:ud    r8.0<1;1,0>:ud    29:w               {I@4}
        shr (8|M0)               r17.0<1>:ud   r7.0<1;1,0>:ud    r17.0<1;1,0>:d   {I@3}
        or (8|M0)                r14.0<1>:d    r14.0<1;1,0>:d    r15.0<1;1,0>:d   {Compacted,I@3}
        and (8|M0)               r7.0<1>:d     r9.0<1;1,0>:d     1:w               {Compacted,I@3}
(f1.0)  mov (8|M0)               r14.0<1>:f    r12.0<1;1,0>:f                   {I@2}
        shl (8|M0)               r10.0<1>:d    r8.0<1;1,0>:d     2:w               {Compacted}
        mov (8|M0)               r24.0<1>:d    -r7.0<1;1,0>:d                   {I@2}
        shr (8|M0)               acc2.0<1>:ud  r14.0<1;1,0>:ud   30:w               {F@1}
        shl (8|M0)               r20.0<1>:d    r2.0<1;1,0>:d     r20.0<1;1,0>:d   {Compacted}
        bfn.0x1E (8|M0)          r21.0<1>:ud   r10.0<1;0>:ud     acc2.0<1;0>:ud    r24.0<1>:ud      {I@3} // (s0|s1)^s2
        or (8|M0)                r20.0<1>:d    r20.0<1;1,0>:d    r17.0<1;1,0>:d   {Compacted,I@2}
(f1.0)  mov (8|M0)               r20.0<1>:f    r2.0<1;1,0>:f                    {I@1}
        lzd (8|M0)               r2.0<1>:ud    r21.0<1;1,0>:ud                  {F@1}
        shl (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted}
        shr (8|M0)               acc2.0<1>:ud  r20.0<1;1,0>:ud   30:w              
        add (8|M0)               r12.0<1>:d    r2.0<1;1,0>:d     1:w               {Compacted,I@3}
        shl (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    2:w               {Compacted}
        bfn.0x78 (8|M0)          r13.0<1>:ud   r2.0<1;0>:ud      r34.0<0;0>:ud     r34.0<0>:ud      // (~s0|~s1)^~s2
        bfn.0x1E (8|M0)          r11.0<1>:ud   r14.0<1;0>:ud     acc2.0<1;0>:ud    r24.0<1>:ud      {I@5} // (s0|s1)^s2
        and (8|M0)               acc2.0<1>:d   r12.0<1;1,0>:d    31:w               {Compacted,I@4}
        xor (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    r24.0<1;1,0>:d   {Compacted,I@4}
        shr (8|M0)               r16.0<1>:ud   r11.0<1;1,0>:ud   r13.0<1;1,0>:d   {I@3}
        shl (8|M0)               r21.0<1>:d    r21.0<1;1,0>:d    acc2.0<1;1,0>:d 
        shl (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    acc2.0<1;1,0>:d 
        shr (8|M0)               r20.0<1>:ud   r20.0<1;1,0>:ud   r13.0<1;1,0>:d   {I@4}
        shl (8|M0)               r15.0<1>:d    r9.0<1;1,0>:d     31:w               {Compacted}
        or (8|M0)                r21.0<1>:d    r21.0<1;1,0>:d    r16.0<1;1,0>:d   {Compacted,I@4}
        or (8|M0)                r9.0<1>:d     r11.0<1;1,0>:d    r20.0<1;1,0>:d   {Compacted,I@3}
        shr (8|M0)               r22.0<1>:ud   r21.0<1;1,0>:ud   9:w               {I@2}
        shl (8|M0)               r21.0<1>:d    r21.0<1;1,0>:d    23:w               {Compacted}
        shr (8|M0)               r14.0<1>:ud   r9.0<1;1,0>:ud    9:w               {I@3}
        shl (8|M0)               r10.0<1>:d    r2.0<1;1,0>:d     23:w               {Compacted}
        or (8|M0)                r21.0<1>:d    r21.0<1;1,0>:d    r14.0<1;1,0>:d   {Compacted,I@2}
        add (8|M0)               acc2.0<1>:d   r22.0<1;1,0>:d    -r10.0<1;1,0>:d  {I@2}
        lzd (8|M0)               r16.0<1>:ud   r21.0<1;1,0>:ud                  {I@2}
        add3 (8|M0)              r17.0<1>:d    acc2.0<1;0>:d     r15.0<1;0>:d      r4.0<0>:d       
        add (8|M0)               acc2.0<1>:d   r16.0<1;1,0>:d    1:w               {Compacted,I@2}
        bfn.0x78 (8|M0)          r11.0<1>:ud   r16.0<1;0>:ud     r34.0<0;0>:ud     r34.0<0>:ud      // (~s0|~s1)^~s2
        and (8|M0)               acc2.0<1>:d   acc2.0<1;1,0>:d   31:w              
        shr (8|M0)               r11.0<1>:ud   r9.0<1;1,0>:ud    r11.0<1;1,0>:d   {I@2}
        shl (8|M0)               r21.0<1>:d    r21.0<1;1,0>:d    acc2.0<1;1,0>:d 
        add3 (8|M0)              r10.0<1>:d    r2.0<1;0>:d       r16.0<1;0>:d      1:w              
        or (8|M0)                r21.0<1>:d    r21.0<1;1,0>:d    r11.0<1;1,0>:d   {Compacted,I@2}
(W)     mov (1|M0)               r4.0<1>:f     -4.056482e+31:f                               {Compacted}
        mul (8|M0)               acc2.0<1>:f   r17.0<1;1,0>:f    0x3FC90FDA:f              
        shl (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    23:w               {Compacted,I@2}
        shr (8|M0)               r21.0<1>:ud   r21.0<1;1,0>:ud   9:w               {I@2}
(W)     mov (1|M0)               r13.0<1>:f    1.0:f                               {Compacted}
        mad (8|M0)               acc3.0<1>:f   -acc2.0<1;0>:f    r17.0<1;0>:f      r34.2<0>:f      
        add3 (8|M0)              r21.0<1>:d    r21.0<1;0>:d      -r10.0<1;0>:d     r4.0<0>:d        {A@1}
        shr (8|M0)               r2.0<1>:ud    r8.0<1;1,0>:ud    30:w              
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r17.0<1;0>:f      r34.1<0>:f       {Compacted}
        add3 (8|M0)              r20.0<1>:d    r21.0<1;0>:d      r15.0<1;0>:d      r13.0<0>:d       {A@2}
        add (8|M0)               r75.0<1>:d    r7.0<1;1,0>:d     r2.0<1;1,0>:d    {Compacted,I@2}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r20.0<1;0>:f      r34.2<0>:f       {Compacted,I@2}
        and (8|M0)    (eq)f1.1   null<1>:d     r75.0<1;1,0>:d    1:w               {I@1}
        add (8|M0)               r26.0<1>:f    acc2.0<1;1,0>:f   acc3.0<1;1,0>:f 
        add (8|M0)               acc2.0<1>:f   r26.0<1;1,0>:f    -acc2.0<1;1,0>:f {F@1}
        mul (8|M0)               r54.0<1>:f    r26.0<1;1,0>:f    r26.0<1;1,0>:f   {Compacted}
        add (8|M0)               r37.0<1>:f    acc3.0<1;1,0>:f   -acc2.0<1;1,0>:f
(f1.1)  goto (8|M0)                          L24960                  L24960                
L24824:
        mad (8|M0)               acc0.0<1>:f   r67.7<0;0>:f      r54.0<1;0>:f      r30.0<0>:f       {Compacted,F@2}
        mul (8|M0)               acc1.0<1>:f   r26.0<1;1,0>:f    r54.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   r30.1<0;0>:f      acc0.0<1;0>:f     r54.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r30.2<0;0>:f      acc0.0<1;0>:f     r54.0<1>:f       {Compacted}
        mad (8|M0)               r16.0<1>:f    r30.3<0;0>:f      acc0.0<1;0>:f     r54.0<1>:f       {Compacted}
        mul (8|M0)               acc0.0<1>:f   r16.0<1;1,0>:f    -acc1.0<1;1,0>:f {F@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r37.0<1;0>:f      r31.3<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   -r37.0<1;0>:f     acc0.0<1;0>:f     r54.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r30.4<0>:f      
        add (8|M0)               acc0.0<1>:f   r26.0<1;1,0>:f    -acc0.0<1;1,0>:f
        mov (8|M0)               r52.0<1>:f    -acc0.0<1;1,0>:f                 {Compacted}
        goto (8|M0)                          L24960                  L25216                
L24960:
        join (8|M0)                          L25216                                
L24976:
        mad (8|M0)               acc0.0<1>:f   r30.5<0;0>:f      r54.0<1;0>:f      r30.6<0>:f      
        mov (8|M0)               r7.0<1>:f     (abs)r26.0<1;1,0>:f              {Compacted}
        mad (8|M0)               acc0.0<1>:f   r30.7<0;0>:f      acc0.0<1;0>:f     r54.0<1>:f       {Compacted}
        add (8|M0)               r11.0<1>:d    r7.0<1;1,0>:d     -1050253722:d               {F@2}
        mad (8|M0)               acc0.0<1>:f   r31.0<0;0>:f      acc0.0<1;0>:f     r54.0<1>:f       {Compacted}
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r7.0<1;1,0>:ud    0x3F480000:ud             
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r11.0<1;1,0>:ud   0xAE6667:ud              {I@2}
        mad (8|M0)               acc0.0<1>:f   r31.1<0;0>:f      acc0.0<1;0>:f     r54.0<1>:f       {Compacted}
        add (8|M0)               r10.0<1>:d    r7.0<1;1,0>:d     -16777216:d              
        mad (8|M0)               acc0.0<1>:f   r31.2<0;0>:f      acc0.0<1;0>:f     r54.0<1>:f       {Compacted}
        mul (8|M0)               acc1.0<1>:f   r37.0<1;1,0>:f    -r26.0<1;1,0>:f  {Compacted}
(f1.0)  sel (8|M0)               r17.0<1>:f    r10.0<1;1,0>:f    0.0:f               {I@1}
        mul (8|M0)               acc0.0<1>:f   r54.0<1;1,0>:f    acc0.0<1;1,0>:f 
(f0.1)  mov (8|M0)               r17.0<1>:ud   0x3E900000:ud                              {F@2}
        mad (8|M0)               acc0.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r54.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   -r17.0<1;0>:f     r54.0<1;0>:f      r31.3<0>:f       {Compacted,I@1}
        add (8|M0)               acc2.0<1>:f   -r17.0<1;1,0>:f   1.0:f               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -acc1.0<1;1,0>:f
        add (8|M0)               r52.0<1>:f    acc2.0<1;1,0>:f   acc0.0<1;1,0>:f 
L25216:
        join (8|M0)                          L25760                                
L25232:
        shl (8|M0)               r8.0<1>:d     r75.0<1;1,0>:d    30:w               {Compacted}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r115.0<1;1,0>:ud  0x7F7FFFFF:ud             
        bfn.0x78 (8|M0)          r2.0<1>:ud    r8.0<1;0>:ud      r67.6<0;0>:ud     r52.0<1>:ud      {A@1} // (~s0|~s1)^~s2
        and (8|M0)               r24.0<1>:d    r8.0<1;1,0>:d     -2147483648:d              
(~f1.0) sel (8|M0)               r92.0<1>:f    r2.0<1;1,0>:f     qnan(0x0):f               {I@2}
(f1.1)  goto (8|M0)                          L25576                  L25576                
L25320:
        mad (8|M0)               acc0.0<1>:f   r30.5<0;0>:f      r54.0<1;0>:f      r30.6<0>:f      
        mov (8|M0)               r7.0<1>:f     (abs)r26.0<1;1,0>:f              {Compacted}
        mad (8|M0)               acc0.0<1>:f   r30.7<0;0>:f      acc0.0<1;0>:f     r54.0<1>:f       {Compacted}
        add (8|M0)               r11.0<1>:d    r7.0<1;1,0>:d     -1050253722:d               {F@2}
        mad (8|M0)               acc0.0<1>:f   r31.0<0;0>:f      acc0.0<1;0>:f     r54.0<1>:f       {Compacted}
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r7.0<1;1,0>:ud    0x3F480000:ud             
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r11.0<1;1,0>:ud   0xAE6667:ud              {I@2}
        mad (8|M0)               acc0.0<1>:f   r31.1<0;0>:f      acc0.0<1;0>:f     r54.0<1>:f       {Compacted}
        add (8|M0)               r10.0<1>:d    r7.0<1;1,0>:d     -16777216:d              
        mad (8|M0)               acc0.0<1>:f   r31.2<0;0>:f      acc0.0<1;0>:f     r54.0<1>:f       {Compacted}
        mul (8|M0)               acc1.0<1>:f   r37.0<1;1,0>:f    -r26.0<1;1,0>:f  {Compacted}
(f1.1)  sel (8|M0)               r17.0<1>:f    r10.0<1;1,0>:f    0.0:f               {I@1}
        mul (8|M0)               acc0.0<1>:f   r54.0<1;1,0>:f    acc0.0<1;1,0>:f 
(f0.1)  mov (8|M0)               r17.0<1>:ud   0x3E900000:ud                              {F@2}
        mad (8|M0)               acc0.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r54.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   -r17.0<1;0>:f     r54.0<1;0>:f      r31.3<0>:f       {Compacted,I@1}
        add (8|M0)               acc2.0<1>:f   -r17.0<1;1,0>:f   1.0:f               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -acc1.0<1;1,0>:f
        add (8|M0)               r46.0<1>:f    acc2.0<1;1,0>:f   acc0.0<1;1,0>:f 
        goto (8|M0)                          L25576                  L25704                
L25576:
        join (8|M0)                          L25704                                
L25592:
        mad (8|M0)               acc0.0<1>:f   r67.7<0;0>:f      r54.0<1;0>:f      r30.0<0>:f       {Compacted}
        mul (8|M0)               acc1.0<1>:f   r26.0<1;1,0>:f    r54.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   r30.1<0;0>:f      acc0.0<1;0>:f     r54.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r30.2<0;0>:f      acc0.0<1;0>:f     r54.0<1>:f       {Compacted}
        mad (8|M0)               r16.0<1>:f    r30.3<0;0>:f      acc0.0<1;0>:f     r54.0<1>:f       {Compacted}
        mul (8|M0)               acc0.0<1>:f   r16.0<1;1,0>:f    -acc1.0<1;1,0>:f {F@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r37.0<1;0>:f      r31.3<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   -r37.0<1;0>:f     acc0.0<1;0>:f     r54.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r30.4<0>:f      
        add (8|M0)               r46.0<1>:f    r26.0<1;1,0>:f    -acc0.0<1;1,0>:f
L25704:
        join (8|M0)                          L25760                                
L25720:
        xor (8|M0)               r8.0<1>:d     r58.0<1;1,0>:d    r46.0<1;1,0>:d   {Compacted,F@1}
        bfn.0x96 (8|M0)          r2.0<1>:ud    r8.0<1;0>:ud      r24.0<1;0>:ud     r115.0<1>:ud     {I@1} // s0^s1^s2
(~f1.0) sel (8|M0)               r91.0<1>:f    r2.0<1;1,0>:f     qnan(0x0):f               {I@1}
L25760:
        join (8|M0)                          L25776                                
L25776:
        add (8|M0)               r2.0<1>:d     r120.0<1;1,0>:d   -4:w               {Compacted,F@1}
(W)     mov (1|M0)               r3.0<1>:hf    -qnan(0x1F8):hf                             
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r2.0<1;1,0>:ud    0x1C:uw              {I@1}
        add (8|M0)               r99.0<1>:d    r120.0<1;1,0>:d   4:w               {Compacted}
(f0.1)  sel (8|M0)               r7.0<1>:d     r3.0<0;1,0>:w     -36:w               {F@1}
(~f0.0) sel (8|M0)               r103.0<1>:d   r7.0<1;1,0>:d     0:w               {I@1}
(f0.0)  goto (8|M0)                          L25936                  L25936                
L25872:
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r99.0<1;1,0>:ud   0x24:uw             
(~f1.1) mov (8|M0)               r81.0<1>:f    r6.1<0;1,0>:f                   
(f1.1)  mov (8|M0)               r81.0<1>:f    r6.2<0;1,0>:f                   
        goto (8|M0)                          L25936                  L25960                
L25936:
        join (8|M0)                          L25960                                
L25952:
        mov (8|M0)               r81.0<1>:f    r34.3<0;1,0>:f                   {Compacted}
L25960:
        join (8|M0)                          L25976                                
L25976:
        and (8|M0)    (eq)f1.1   r8.0<1>:d     r117.0<1;1,0>:d   2139095040:d               {F@2}
        add3 (8|M0)              acc0.0<1>:d   r103.0<1;0>:d     r120.0<1;0>:d     4:w               {I@7}
(W)     mov (1|M0)               r3.0<1>:f     0x4F800000:f                               {Compacted}
        and (8|M0)    (eq)f0.1   null<1>:d     r117.0<1;1,0>:d   8388607:d              
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   1:w              
(f1.1)  sel (8|M0)               r9.0<1>:f     r3.0<0;1,0>:f     1.0:f               {F@1}
        cmp (8|M0)    (eq)f1.1   null<1>:d     r8.0<1;1,0>:d     0:w               {A@1}
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r8.0<1;1,0>:ud    0x64000000:ud             
        mov (8|M0)               r7.0<1>:f     r2.0<1;1,0>:ud                   {Compacted,I@3}
(W)     mov (1|M0)               r2.0<1>:hf    0x1:hf                             
(f1.1)  sel (8|M0)               r11.0<1>:uw   r2.0<0;1,0>:uw    0x0:uw              {F@1}
(f0.1)  sel (8|M0)               r12.0<1>:uw   r2.0<0;1,0>:uw    0x0:uw             
(f1.0)  mov (8|M0)               r9.0<1>:f     0x2F800000:f                              
        or (8|M0)     (ne)f1.1   null<1>:uw    r11.0<1;1,0>:uw   r12.0<1;1,0>:uw  {I@1}
        mul (8|M0)               r10.0<1>:f    r117.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted,F@1}
        math.inv (8|M0)          r10.0<1>:f    r10.0<1;1,0>:f                   {@1,$15}
(W)     not (1|M0)               f0.1<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc0.0<1>:f   r10.0<1;1,0>:f    r7.0<1;1,0>:f    {Compacted,$15.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted}
(f0.1)  cmp (8|M0)    (eq)f0.1   null<1>:f     r7.0<1;1,0>:f     r117.0<1;1,0>:f  {I@1}
(~f0.1) sel (8|M0)               r17.0<1>:f    acc0.0<1;1,0>:f   1.0:f              
        mul (8|M0)               acc0.0<1>:f   r17.0<1;1,0>:f    4097.0:f               {F@1}
        add (8|M0)               acc1.0<1>:f   r17.0<1;1,0>:f    -acc0.0<1;1,0>:f
        add (8|M0)               r50.0<1>:f    acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mul (8|M0)               r25.0<1>:f    r50.0<1;1,0>:f    0x41136000:f               {F@1}
        add (8|M0)               r72.0<1>:f    r17.0<1;1,0>:f    -r50.0<1;1,0>:f  {Compacted}
        mov (8|M0)               r8.0<1>:f     (abs)r25.0<1;1,0>:f              {Compacted,F@2}
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r8.0<1;1,0>:ud    0x42819F00:ud              {F@1}
(~f1.1) cmp (8|M0)    (gt)f1.1   null<1>:ud    r17.0<1;1,0>:ud   0x7F7FFFFF:ud             
(f1.1)  goto (8|M0)                          L26728                  L26728                
L26392:
        mul (8|M0)               acc0.0<1>:f   r25.0<1;1,0>:f    1.442695e+00:f              
        mul (8|M0)               r2.0<1>:f     r72.0<1;1,0>:f    0xBA1C8896:f              
        add (8|M0)               r9.0<1>:f     acc0.0<1;1,0>:f   0x4B400000:f               {Compacted}
        mul (8|M0)               acc0.0<1>:f   r72.0<1;1,0>:f    0x41136000:f              
        add (8|M0)               acc2.0<1>:f   r9.0<1;1,0>:f     0xCB400000:f               {Compacted,F@2}
        mul (8|M0)               acc3.0<1>:f   r50.0<1;1,0>:f    0xBA1C8896:f              
        mul (8|M0)               acc1.0<1>:f   acc2.0<1;1,0>:f   0x3F317200:f              
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted}
        mul (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   0x35BFBE8E:f              
        add (8|M0)               acc1.0<1>:f   r25.0<1;1,0>:f    -acc1.0<1;1,0>:f
        add (8|M0)               acc0.0<1>:f   acc3.0<1;1,0>:f   acc0.0<1;1,0>:f 
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   -acc2.0<1;1,0>:f
        shl (8|M0)               r11.0<1>:d    r9.0<1;1,0>:d     23:w               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   0x3C07D9FE:f              
        add (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   0x3D2B8392:f              
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   0x3E2AACAC:f              
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   0x3EFFFF34:f              
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   9.999999e-01:f              
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r8.0<1>:f     acc0.0<1;1,0>:f   1.0:f               {Compacted,I@4}
        add (8|M0)               r125.0<1>:d   r11.0<1;1,0>:d    r8.0<1;1,0>:d    {Compacted,A@1}
        goto (8|M0)                          L26728                  L28112                
L26728:
        join (8|M0)                          L28112                                
L26744:
        shr (8|M0)               r16.0<1>:ud   r17.0<1;1,0>:ud   23:w              
        and (8|M0)               r102.0<1>:d   r17.0<1;1,0>:d    8388607:d              
        bfn.0xF8 (8|M0)          r2.0<1>:ud    r17.0<1;0>:ud     r67.5<0;0>:ud     r16.0<1>:ud      {I@2} // s0&s1|s2
        cmp (8|M0)    (eq)f0.1   null<1>:d     r2.0<1;1,0>:d     0:w               {I@1}
(f0.1)  goto (8|M0)                          L28088                  L28088                
L26824:
        cmp (8|M0)    (ne)f1.0   null<1>:d     r16.0<1;1,0>:d    255:w              
(~f1.0) cmp (8|M0)    (eq)f1.0   null<1>:d     r102.0<1;1,0>:d   0:w              
(f1.0)  goto (8|M0)                          L26904                  L26904                
L26872:
        add (8|M0)               r125.0<1>:f   r17.0<1;1,0>:f    10000.0:f              
        goto (8|M0)                          L26904                  L28112                
L26904:
        join (8|M0)                          L28088                                
L26920:
        cmp (8|M0)    (ne)f1.1   null<1>:d     r16.0<1;1,0>:d    255:w              
(f1.1)  goto (8|M0)                          L26984                  L26984                
L26952:
        mul (8|M0)               r125.0<1>:f   r17.0<1;1,0>:f    1e+08:f              
        goto (8|M0)                          L26984                  L28112                
L26984:
        join (8|M0)                          L28088                                
L27000:
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r17.0<1;1,0>:ud   0x43800000:ud             
(~f1.0) goto (8|M0)                          L28048                  L28048                
L27032:
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r17.0<1;1,0>:ud   0x1F7FFFFF:ud             
(~f0.1) goto (8|M0)                          L28008                  L28008                
L27064:
        mul (8|M0)               acc0.0<1>:f   r50.0<1;1,0>:f    0x4154A000:f              
        mul (8|M0)               acc1.0<1>:f   r72.0<1;1,0>:f    0xBAB10000:f              
        mul (8|M0)               acc2.0<1>:f   r50.0<1;1,0>:f    0xBAB10000:f              
        mul (8|M0)               acc3.0<1>:f   r72.0<1;1,0>:f    0x4154A000:f              
        add (8|M0)               r11.0<1>:f    acc0.0<1;1,0>:f   98304.0:f               {Compacted}
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   acc2.0<1;1,0>:f 
(W)     mov (1|M0)               a0.0<1>:ud    r6.0<0;1,0>:d                    {A@1}
        add (8|M0)               acc1.0<1>:f   acc3.0<1;1,0>:f   acc1.0<1;1,0>:f 
        shl (8|M0)               r7.0<1>:d     r11.0<1;1,0>:d    3:w               {Compacted,F@3}
        mul (8|M0)               acc2.0<1>:f   r17.0<1;1,0>:f    2.823814e-07:f              
        and (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     1016:w               {Compacted,I@1}
        add (8|M0)               acc3.0<1>:f   r11.0<1;1,0>:f    -98304.0:f               {Compacted}
        add (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     420:w               {Compacted,I@1}
        add (8|M0)               acc1.0<1>:f   acc2.0<1;1,0>:f   acc1.0<1;1,0>:f 
        sync.nop                             null                             {Compacted,I@1}
        send.ugm (8|M0)          r109     r7      null:0  a0.0        0x22201500           {ExBSO,$0} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -acc3.0<1;1,0>:f
        shl (8|M0)               r13.0<1>:d    r11.0<1;1,0>:d    10:w               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        asr (8|M0)               r29.0<1>:d    r13.0<1;1,0>:d    17:w               {Compacted,I@1}
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   5.550411e-02:f              
        add (8|M0)               r14.0<1>:f    acc1.0<1;1,0>:f   2.402265e-01:f              
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted,F@1}
        add (8|M0)               r14.0<1>:f    acc1.0<1;1,0>:f   6.931472e-01:f              
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted,F@1}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r109.0<1;1,0>:f  {Compacted,$0.dst}
        add (8|M0)               r62.0<1>:f    acc0.0<1;1,0>:f   r110.0<1;1,0>:f  {Compacted}
        add (8|M0)               r12.0<1>:f    r109.0<1;1,0>:f   r62.0<1;1,0>:f   {Compacted,F@1}
        shr (8|M0)               r2.0<1>:ud    r12.0<1;1,0>:ud   23:w               {F@1}
        and (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     255:w               {Compacted,I@1}
        add (8|M0)               r47.0<1>:d    acc0.0<1;1,0>:d   r29.0<1;1,0>:d  
        cmp (8|M0)    (lt)f1.1   null<1>:d     r47.0<1;1,0>:d    255:w               {I@1}
(~f1.1) goto (8|M0)                          L27968                  L27968                
L27480:
        cmp (8|M0)    (gt)f1.0   null<1>:d     r47.0<1;1,0>:d    0:w              
(f1.0)  goto (8|M0)                          L27912                  L27912                
L27512:
        cmp (8|M0)    (gt)f0.1   null<1>:d     r47.0<1;1,0>:d    -10:w              
(f0.1)  goto (8|M0)                          L27696                  L27696                
L27544:
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r47.0<1;1,0>:ud   0xFFFFFFDF:ud             
(~f1.1) goto (8|M0)                          L27656                  L27656                
L27576:
        shl (8|M0)               r2.0<1>:d     r29.0<1;1,0>:d    23:w               {Compacted}
        add (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     1602224128:d               {I@1}
        and (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2139095040:d              
        mul (8|M0)               acc0.0<1>:f   r12.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted,I@1}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   5.421011e-20:f               {Compacted}
        add (8|M0)               r125.0<1>:f   acc0.0<1;1,0>:f   0.0:f               {Compacted}
        goto (8|M0)                          L27656                  L28112                
L27656:
        join (8|M0)                          L27696                                
L27672:
        mov (8|M0)               r125.0<1>:f   0.0:f                               {Compacted}
        goto (8|M0)                          L27696                  L28112                
L27696:
        join (8|M0)                          L27912                                
L27712:
        mul (8|M0)               acc0.0<1>:f   r12.0<1;1,0>:f    4097.0:f              
        shl (8|M0)               r8.0<1>:d     r29.0<1;1,0>:d    23:w               {Compacted}
        add (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   -r12.0<1;1,0>:f  {Compacted}
        add (8|M0)               acc2.0<1>:d   r8.0<1;1,0>:d     1602224128:d               {I@1}
        add (8|M0)               r10.0<1>:f    r109.0<1;1,0>:f   -r12.0<1;1,0>:f  {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -acc1.0<1;1,0>:f
        and (8|M0)               r8.0<1>:d     acc2.0<1;1,0>:d   2139095040:d              
        add (8|M0)               acc1.0<1>:f   r62.0<1;1,0>:f    r10.0<1;1,0>:f   {Compacted,F@2}
        mul (8|M0)               acc2.0<1>:f   acc0.0<1;1,0>:f   r8.0<1;1,0>:f    {Compacted,I@1}
        add (8|M0)               acc0.0<1>:f   r12.0<1;1,0>:f    -acc0.0<1;1,0>:f
        mul (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   5.421011e-20:f               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r8.0<1;1,0>:f    {Compacted}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   5.421011e-20:f               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc2.0<1;1,0>:f   acc0.0<1;1,0>:f 
        add (8|M0)               r125.0<1>:f   acc0.0<1;1,0>:f   0.0:f               {Compacted}
        goto (8|M0)                          L27912                  L28112                
L27912:
        join (8|M0)                          L27968                                
L27928:
        shl (8|M0)               r8.0<1>:d     r47.0<1;1,0>:d    23:w               {Compacted,F@4}
        bfn.0xEA (8|M0)          r125.0<1>:ud  r8.0<1;0>:ud      r12.0<1;0>:ud     r31.4<0>:ud      {A@1} // s0|s1&s2
        goto (8|M0)                          L27968                  L28112                
L27968:
        join (8|M0)                          L28008                                
L27984:
        mov (8|M0)               r125.0<1>:f   inf:f                               {Compacted,I@3}
        goto (8|M0)                          L28008                  L28112                
L28008:
        join (8|M0)                          L28048                                
L28024:
        mov (8|M0)               r125.0<1>:f   1.0:f                               {Compacted}
        goto (8|M0)                          L28048                  L28112                
L28048:
        join (8|M0)                          L28088                                
L28064:
        mov (8|M0)               r125.0<1>:f   inf:f                               {Compacted}
        goto (8|M0)                          L28088                  L28112                
L28088:
        join (8|M0)                          L28112                                
L28104:
        mov (8|M0)               r125.0<1>:f   1.0:f                               {Compacted}
L28112:
        join (8|M0)                          L28128                                
L28128:
        and (8|M0)    (eq)f1.0   r2.0<1>:d     r125.0<1;1,0>:d   2139095040:d               {F@1}
(W)     mov (1|M0)               r3.0<1>:f     0x4F800000:f                               {Compacted}
        and (8|M0)    (eq)f1.1   null<1>:d     r125.0<1;1,0>:d   8388607:d              
(W)     mov (1|M0)               r4.0<1>:hf    0x1:hf                             
(f1.0)  sel (8|M0)               r7.0<1>:f     r3.0<0;1,0>:f     1.0:f               {F@2}
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r2.0<1;1,0>:ud    0x64000000:ud              {A@1}
(f1.1)  sel (8|M0)               r10.0<1>:uw   r4.0<0;1,0>:uw    0x0:uw             
(f1.0)  mov (8|M0)               r7.0<1>:f     0x2F800000:f                              
        cmp (8|M0)    (eq)f1.0   null<1>:d     r2.0<1;1,0>:d     0:w               {F@1}
        mul (8|M0)               r8.0<1>:f     r125.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
        math.inv (8|M0)          r8.0<1>:f     r8.0<1;1,0>:f                    {@1,$2}
(f1.0)  sel (8|M0)               r9.0<1>:uw    r4.0<0;1,0>:uw    0x0:uw             
        mul (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     r81.0<1;1,0>:f   {Compacted,$2.dst}
        or (8|M0)     (ne)f1.0   null<1>:uw    r9.0<1;1,0>:uw    r10.0<1;1,0>:uw  {I@1}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
(W)     not (1|M0)               f0.1<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
(f0.1)  cmp (8|M0)    (eq)f0.1   null<1>:f     r81.0<1;1,0>:f    r125.0<1;1,0>:f  {I@1}
(~f0.1) sel (8|M0)               r82.0<1>:f    acc0.0<1;1,0>:f   1.0:f              
        cmp (8|M0)    (gt)f0.1   null<1>:f     (abs)r82.0<1;1,0>:f  10000.0:f            {F@1}
        mov (8|M0)               r118.0<1>:f   (abs)r82.0<1;1,0>:f              {Compacted}
(f0.1)  goto (8|M0)                          L28800                  L28800                
L28416:
        add (8|M0)               acc0.0<1>:f   r82.0<1;1,0>:f    0x3FC90FDB:f              
        mad (8|M0)               r13.0<1>:f    r31.5<0;0>:f      (abs)r82.0<1;0>:f  r31.6<0>:f     
        mad (8|M0)               r8.0<1>:f     r31.5<0;0>:f      acc0.0<1;0>:f     r31.6<0>:f      
        shl (8|M0)               r11.0<1>:d    r13.0<1;1,0>:d    31:w               {Compacted,F@2}
        shl (8|M0)               r7.0<1>:d     r8.0<1;1,0>:d     31:w               {Compacted,F@1}
        add (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     0xCB400000:f               {Compacted}
        add (8|M0)               acc1.0<1>:f   r13.0<1;1,0>:f    0xCB400000:f               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -0.5:f               {Compacted}
        mad (8|M0)               acc2.0<1>:f   (abs)r82.0<1;0>:f  acc1.0<1;0>:f    r31.7<0>:f      
        mad (8|M0)               acc3.0<1>:f   r82.0<1;0>:f      acc0.0<1;0>:f     r31.7<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     acc0.0<1;0>:f     r33.0<0>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     acc0.0<1;0>:f     r33.1<0>:f      
        mad (8|M0)               r9.0<1>:f     acc3.0<1;0>:f     acc0.0<1;0>:f     r33.2<0>:f      
        mad (8|M0)               acc0.0<1>:f   acc2.0<1;0>:f     acc1.0<1;0>:f     r33.0<0>:f      
        mul (8|M0)               r12.0<1>:f    r9.0<1;1,0>:f     r9.0<1;1,0>:f    {Compacted,F@2}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r33.1<0>:f      
        mad (8|M0)               acc2.0<1>:f   r33.3<0;0>:f      r12.0<1;0>:f      r33.4<0>:f       {F@2}
        mad (8|M0)               r8.0<1>:f     acc0.0<1;0>:f     acc1.0<1;0>:f     r33.2<0>:f       {I@1}
        mad (8|M0)               acc0.0<1>:f   r33.5<0;0>:f      acc2.0<1;0>:f     r12.0<1>:f       {Compacted}
        mul (8|M0)               r16.0<1>:f    r8.0<1;1,0>:f     r8.0<1;1,0>:f    {Compacted,F@2}
        mad (8|M0)               acc0.0<1>:f   r33.6<0;0>:f      acc0.0<1;0>:f     r12.0<1>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   r33.3<0;0>:f      r16.0<1;0>:f      r33.4<0>:f       {F@2}
        xor (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     r9.0<1;1,0>:d    {Compacted}
        mul (8|M0)               acc0.0<1>:f   r12.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   r33.5<0;0>:f      acc1.0<1;0>:f     r16.0<1>:f       {Compacted}
        mad (8|M0)               r94.0<1>:f    r7.0<1;0>:f       acc0.0<1;0>:f     r7.0<1>:f        {Compacted,I@1}
        mad (8|M0)               acc0.0<1>:f   r33.6<0;0>:f      acc1.0<1;0>:f     r16.0<1>:f       {Compacted}
        xor (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    r8.0<1;1,0>:d    {Compacted}
        mul (8|M0)               acc0.0<1>:f   r16.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (8|M0)               r9.0<1>:f     r11.0<1;0>:f      acc0.0<1;0>:f     r11.0<1>:f       {Compacted,I@1}
        bfn.0x78 (8|M0)          r93.0<1>:ud   r82.0<1;0>:ud     r67.6<0;0>:ud     r9.0<1>:ud       {F@1} // (~s0|~s1)^~s2
        goto (8|M0)                          L28800                  L31824                
L28800:
        join (8|M0)                          L31824                                
L28816:
        bfn.0xF8 (8|M0)          r2.0<1>:ud    r118.0<1;0>:ud    r67.5<0;0>:ud     r33.7<0>:ud      // s0&s1|s2
        shr (8|M0)               r8.0<1>:ud    r118.0<1;1,0>:ud  23:w              
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x63AB:uw              {I@2}
        mach (8|M0)              r7.0<1>:d     r2.0<1;1,0>:d     -28220501:d              
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x63AB:uw             
        mach (8|M0)              r9.0<1>:d     r2.0<1;1,0>:ud    0xFE5163AB:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x9041:uw             
        mach (8|M0)              r10.0<1>:d    r2.0<1;1,0>:d     1011060801:d              
(W)     mov (1|M0)               r3.0<1>:hf    -qnan(0x1E0):hf                             
        addc (8|M0)              r11.0<1>:ud   r10.0<1;1,0>:ud   r9.0<1;1,0>:ud   {AccWrEn,Compacted,I@1}
(W)     mov (1|M0)               r4.0<1>:f     0.5:f                               {Compacted}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x9041:uw             
        mach (8|M0)              r13.0<1>:d    r2.0<1;1,0>:ud    0x3C439041:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x9599:uw             
        add (8|M0)               r14.0<1>:d    r13.0<1;1,0>:d    r12.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r15.0<1>:d    r2.0<1;1,0>:d     -614296167:d              
        addc (8|M0)              r16.0<1>:ud   r14.0<1;1,0>:ud   r15.0<1;1,0>:ud  {AccWrEn,Compacted,I@1}
        mov (8|M0)               r17.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x9599:uw             
        mach (8|M0)              r18.0<1>:d    r2.0<1;1,0>:ud    0xDB629599:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0xDDC0:uw             
        add (8|M0)               r19.0<1>:d    r18.0<1;1,0>:d    r17.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r9.0<1>:d     r2.0<1;1,0>:d     -181084736:d              
        add (8|M0)               r17.0<1>:d    -r8.0<1;1,0>:d    24:w               {Compacted}
        addc (8|M0)              r20.0<1>:ud   r19.0<1;1,0>:ud   r9.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        and (8|M0)               r17.0<1>:d    r17.0<1;1,0>:d    31:w               {Compacted,I@2}
        mov (8|M0)               r21.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0xDDC0:uw             
        mach (8|M0)              r10.0<1>:d    r2.0<1;1,0>:ud    0xF534DDC0:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x57D1:uw             
        add (8|M0)               r13.0<1>:d    r10.0<1;1,0>:d    r21.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r14.0<1>:d    r2.0<1;1,0>:d     -64530479:d              
        addc (8|M0)              r22.0<1>:ud   r13.0<1;1,0>:ud   r14.0<1;1,0>:ud  {AccWrEn,Compacted,I@1}
        mov (8|M0)               r23.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x57D1:uw             
        mach (8|M0)              r15.0<1>:d    r2.0<1;1,0>:ud    0xFC2757D1:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x1529:uw             
        add (8|M0)               r18.0<1>:d    r15.0<1;1,0>:d    r23.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r9.0<1>:d     r2.0<1;1,0>:d     1313084713:d              
        addc (8|M0)              r24.0<1>:ud   r18.0<1;1,0>:ud   r9.0<1;1,0>:ud   {AccWrEn,Compacted,I@1}
        add (8|M0)               r9.0<1>:d     r8.0<1;1,0>:d     -120:w               {Compacted}
        mov (8|M0)               r25.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x1529:uw             
        mach (8|M0)              r10.0<1>:d    r2.0<1;1,0>:ud    0x4E441529:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x836E:uw             
        add (8|M0)               r19.0<1>:d    r10.0<1;1,0>:d    r25.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r13.0<1>:d    r2.0<1;1,0>:d     -1560706194:d              
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r9.0<1;1,0>:ud    0x1F:uw             
        addc (8|M0)              r26.0<1>:ud   r19.0<1;1,0>:ud   r13.0<1;1,0>:ud  {AccWrEn,Compacted,I@2}
        mov (8|M0)               r27.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x836E:uw             
        mach (8|M0)              r14.0<1>:d    r2.0<1;1,0>:ud    0xA2F9836E:ud              {AccWrEn}
(f1.0)  sel (8|M0)               r2.0<1>:d     r3.0<0;1,0>:w     0:w               {F@2}
(f1.0)  sel (8|M0)               r18.0<1>:d    r24.0<1;1,0>:d    r26.0<1;1,0>:d   {I@5}
        add3 (8|M0)              r32.0<1>:d    r2.0<1;0>:d       r8.0<1;0>:d       -120:w               {I@2}
(f1.0)  sel (8|M0)               r10.0<1>:d    r22.0<1;1,0>:d    r24.0<1;1,0>:d  
(f1.0)  sel (8|M0)               r28.0<1>:d    r20.0<1;1,0>:d    r22.0<1;1,0>:d  
(f1.0)  sel (8|M0)               r29.0<1>:d    r16.0<1;1,0>:d    r20.0<1;1,0>:d  
(f1.0)  sel (8|M0)               r13.0<1>:d    r11.0<1;1,0>:d    r16.0<1;1,0>:d  
(f1.0)  sel (8|M0)               r19.0<1>:d    r7.0<1;1,0>:d     r11.0<1;1,0>:d  
        add (8|M0)               r15.0<1>:d    r14.0<1;1,0>:d    r27.0<1;1,0>:d   {Compacted}
(f1.0)  mov (8|M0)               r15.0<1>:f    r26.0<1;1,0>:f                   {I@1}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r32.0<1;1,0>:ud   0x1F:uw              {F@1}
        and (8|M0)               r20.0<1>:d    r9.0<1;1,0>:d     31:w               {Compacted}
(f1.0)  sel (8|M0)               acc2.0<1>:d   r3.0<0;1,0>:w     0:w              
(f1.0)  mov (8|M0)               r15.0<1>:f    r18.0<1;1,0>:f                  
        add3 (8|M0)              r7.0<1>:d     acc2.0<1;0>:d     r2.0<1;0>:d       r9.0<1>:d       
(~f1.0) mov (8|M0)               r19.0<1>:f    r13.0<1;1,0>:f                  
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r7.0<1;1,0>:ud    0x1F:uw              {I@1}
(f1.0)  mov (8|M0)               r18.0<1>:f    r10.0<1;1,0>:f                  
(f1.0)  mov (8|M0)               r10.0<1>:f    r28.0<1;1,0>:f                  
(f1.0)  mov (8|M0)               r28.0<1>:f    r29.0<1;1,0>:f                  
(f1.1)  sel (8|M0)               r16.0<1>:d    r3.0<0;1,0>:w     0:w              
(f1.0)  mov (8|M0)               r29.0<1>:f    r13.0<1;1,0>:f                  
        add3 (8|M0)              r16.0<1>:d    r16.0<1;0>:d      acc2.0<1;0>:d     r32.0<1>:d       {I@1}
(f1.1)  mov (8|M0)               r15.0<1>:f    r18.0<1;1,0>:f                   {F@4}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r16.0<1;1,0>:ud   0x1F:uw              {A@1}
(f1.1)  mov (8|M0)               r18.0<1>:f    r10.0<1;1,0>:f                  
(f1.1)  mov (8|M0)               r10.0<1>:f    r28.0<1;1,0>:f                  
(~f1.1) mov (8|M0)               r19.0<1>:f    r29.0<1;1,0>:f                  
(f1.0)  sel (8|M0)               r11.0<1>:d    r18.0<1;1,0>:d    r15.0<1;1,0>:d   {F@3}
(f1.0)  sel (8|M0)               r12.0<1>:d    r10.0<1;1,0>:d    r18.0<1;1,0>:d   {F@2}
(f1.0)  sel (8|M0)               r13.0<1>:d    r3.0<0;1,0>:w     0:w              
(f1.1)  mov (8|M0)               r28.0<1>:f    r29.0<1;1,0>:f                  
        shl (8|M0)               r21.0<1>:d    r11.0<1;1,0>:d    r20.0<1;1,0>:d   {Compacted,I@3}
        shr (8|M0)               r22.0<1>:ud   r12.0<1;1,0>:ud   r17.0<1;1,0>:d   {I@3}
        cmp (8|M0)    (eq)f1.1   null<1>:d     r13.0<1;1,0>:d    -r16.0<1;1,0>:d  {A@1}
        or (8|M0)                r21.0<1>:d    r21.0<1;1,0>:d    r22.0<1;1,0>:d   {Compacted,I@2}
(f1.0)  sel (8|M0)               r2.0<1>:d     r28.0<1;1,0>:d    r10.0<1;1,0>:d  
        shl (8|M0)               r14.0<1>:d    r12.0<1;1,0>:d    r20.0<1;1,0>:d   {Compacted}
(f1.1)  sel (8|M0)               r8.0<1>:d     r11.0<1;1,0>:d    r21.0<1;1,0>:d   {I@3}
(f1.0)  sel (8|M0)               r7.0<1>:d     r19.0<1;1,0>:d    r28.0<1;1,0>:d  
        shr (8|M0)               r15.0<1>:ud   r2.0<1;1,0>:ud    r17.0<1;1,0>:d   {I@4}
        shr (8|M0)               r9.0<1>:ud    r8.0<1;1,0>:ud    29:w               {I@3}
        shr (8|M0)               r17.0<1>:ud   r7.0<1;1,0>:ud    r17.0<1;1,0>:d   {I@3}
        or (8|M0)                r14.0<1>:d    r14.0<1;1,0>:d    r15.0<1;1,0>:d   {Compacted,I@3}
        and (8|M0)               r7.0<1>:d     r9.0<1;1,0>:d     1:w               {Compacted,I@3}
(f1.1)  mov (8|M0)               r14.0<1>:f    r12.0<1;1,0>:f                   {I@2}
        shl (8|M0)               r10.0<1>:d    r8.0<1;1,0>:d     2:w               {Compacted}
        mov (8|M0)               r24.0<1>:d    -r7.0<1;1,0>:d                   {I@2}
        shr (8|M0)               acc2.0<1>:ud  r14.0<1;1,0>:ud   30:w               {F@1}
        shl (8|M0)               r20.0<1>:d    r2.0<1;1,0>:d     r20.0<1;1,0>:d   {Compacted}
        bfn.0x1E (8|M0)          r21.0<1>:ud   r10.0<1;0>:ud     acc2.0<1;0>:ud    r24.0<1>:ud      {I@3} // (s0|s1)^s2
        or (8|M0)                r20.0<1>:d    r20.0<1;1,0>:d    r17.0<1;1,0>:d   {Compacted,I@2}
(f1.1)  mov (8|M0)               r20.0<1>:f    r2.0<1;1,0>:f                    {I@1}
        lzd (8|M0)               r2.0<1>:ud    r21.0<1;1,0>:ud                  {F@1}
        shl (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted}
        shr (8|M0)               acc2.0<1>:ud  r20.0<1;1,0>:ud   30:w              
        add (8|M0)               r12.0<1>:d    r2.0<1;1,0>:d     1:w               {Compacted,I@3}
        shl (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    2:w               {Compacted}
        bfn.0x78 (8|M0)          r13.0<1>:ud   r2.0<1;0>:ud      r34.0<0;0>:ud     r34.0<0>:ud      // (~s0|~s1)^~s2
        bfn.0x1E (8|M0)          r11.0<1>:ud   r14.0<1;0>:ud     acc2.0<1;0>:ud    r24.0<1>:ud      {I@5} // (s0|s1)^s2
        and (8|M0)               acc2.0<1>:d   r12.0<1;1,0>:d    31:w               {Compacted,I@4}
        xor (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    r24.0<1;1,0>:d   {Compacted,I@4}
        shr (8|M0)               r16.0<1>:ud   r11.0<1;1,0>:ud   r13.0<1;1,0>:d   {I@3}
        shl (8|M0)               r21.0<1>:d    r21.0<1;1,0>:d    acc2.0<1;1,0>:d 
        shl (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    acc2.0<1;1,0>:d 
        shr (8|M0)               r20.0<1>:ud   r20.0<1;1,0>:ud   r13.0<1;1,0>:d   {I@4}
        shl (8|M0)               r15.0<1>:d    r9.0<1;1,0>:d     31:w               {Compacted}
        or (8|M0)                r21.0<1>:d    r21.0<1;1,0>:d    r16.0<1;1,0>:d   {Compacted,I@4}
        or (8|M0)                r9.0<1>:d     r11.0<1;1,0>:d    r20.0<1;1,0>:d   {Compacted,I@3}
        shr (8|M0)               r22.0<1>:ud   r21.0<1;1,0>:ud   9:w               {I@2}
        shl (8|M0)               r21.0<1>:d    r21.0<1;1,0>:d    23:w               {Compacted}
        shr (8|M0)               r14.0<1>:ud   r9.0<1;1,0>:ud    9:w               {I@3}
        shl (8|M0)               r10.0<1>:d    r2.0<1;1,0>:d     23:w               {Compacted}
        or (8|M0)                r21.0<1>:d    r21.0<1;1,0>:d    r14.0<1;1,0>:d   {Compacted,I@2}
        add (8|M0)               acc2.0<1>:d   r22.0<1;1,0>:d    -r10.0<1;1,0>:d  {I@2}
        lzd (8|M0)               r16.0<1>:ud   r21.0<1;1,0>:ud                  {I@2}
        add3 (8|M0)              r17.0<1>:d    acc2.0<1;0>:d     r15.0<1;0>:d      r4.0<0>:d       
        add (8|M0)               acc2.0<1>:d   r16.0<1;1,0>:d    1:w               {Compacted,I@2}
        bfn.0x78 (8|M0)          r11.0<1>:ud   r16.0<1;0>:ud     r34.0<0;0>:ud     r34.0<0>:ud      // (~s0|~s1)^~s2
        and (8|M0)               acc2.0<1>:d   acc2.0<1;1,0>:d   31:w              
        shr (8|M0)               r11.0<1>:ud   r9.0<1;1,0>:ud    r11.0<1;1,0>:d   {I@2}
        shl (8|M0)               r21.0<1>:d    r21.0<1;1,0>:d    acc2.0<1;1,0>:d 
        add3 (8|M0)              r10.0<1>:d    r2.0<1;0>:d       r16.0<1;0>:d      1:w              
        or (8|M0)                r21.0<1>:d    r21.0<1;1,0>:d    r11.0<1;1,0>:d   {Compacted,I@2}
(W)     mov (1|M0)               r4.0<1>:f     -4.056482e+31:f                               {Compacted}
        mul (8|M0)               acc2.0<1>:f   r17.0<1;1,0>:f    0x3FC90FDA:f              
        shl (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    23:w               {Compacted,I@2}
        shr (8|M0)               r21.0<1>:ud   r21.0<1;1,0>:ud   9:w               {I@2}
(W)     mov (1|M0)               r13.0<1>:f    1.0:f                               {Compacted}
        mad (8|M0)               acc3.0<1>:f   -acc2.0<1;0>:f    r17.0<1;0>:f      r34.2<0>:f      
        add3 (8|M0)              r21.0<1>:d    r21.0<1;0>:d      -r10.0<1;0>:d     r4.0<0>:d        {A@1}
        shr (8|M0)               r2.0<1>:ud    r8.0<1;1,0>:ud    30:w              
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r17.0<1;0>:f      r34.1<0>:f       {Compacted}
        add3 (8|M0)              r20.0<1>:d    r21.0<1;0>:d      r15.0<1;0>:d      r13.0<0>:d       {A@2}
        add (8|M0)               r77.0<1>:d    r7.0<1;1,0>:d     r2.0<1;1,0>:d    {Compacted,I@2}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r20.0<1;0>:f      r34.2<0>:f       {Compacted,I@2}
        and (8|M0)    (eq)f0.1   null<1>:d     r77.0<1;1,0>:d    1:w               {I@1}
        add (8|M0)               r27.0<1>:f    acc2.0<1;1,0>:f   acc3.0<1;1,0>:f 
        add (8|M0)               acc2.0<1>:f   r27.0<1;1,0>:f    -acc2.0<1;1,0>:f {F@1}
        mul (8|M0)               r55.0<1>:f    r27.0<1;1,0>:f    r27.0<1;1,0>:f   {Compacted}
        add (8|M0)               r38.0<1>:f    acc3.0<1;1,0>:f   -acc2.0<1;1,0>:f
(f0.1)  goto (8|M0)                          L31024                  L31024                
L30888:
        mad (8|M0)               acc0.0<1>:f   r67.7<0;0>:f      r55.0<1;0>:f      r30.0<0>:f       {Compacted,F@2}
        mul (8|M0)               acc1.0<1>:f   r27.0<1;1,0>:f    r55.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   r30.1<0;0>:f      acc0.0<1;0>:f     r55.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r30.2<0;0>:f      acc0.0<1;0>:f     r55.0<1>:f       {Compacted}
        mad (8|M0)               r16.0<1>:f    r30.3<0;0>:f      acc0.0<1;0>:f     r55.0<1>:f       {Compacted}
        mul (8|M0)               acc0.0<1>:f   r16.0<1;1,0>:f    -acc1.0<1;1,0>:f {F@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r38.0<1;0>:f      r31.3<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   -r38.0<1;0>:f     acc0.0<1;0>:f     r55.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r30.4<0>:f      
        add (8|M0)               acc0.0<1>:f   r27.0<1;1,0>:f    -acc0.0<1;1,0>:f
        mov (8|M0)               r56.0<1>:f    -acc0.0<1;1,0>:f                 {Compacted}
        goto (8|M0)                          L31024                  L31280                
L31024:
        join (8|M0)                          L31280                                
L31040:
        mad (8|M0)               acc0.0<1>:f   r30.5<0;0>:f      r55.0<1;0>:f      r30.6<0>:f      
        mov (8|M0)               r7.0<1>:f     (abs)r27.0<1;1,0>:f              {Compacted}
        mad (8|M0)               acc0.0<1>:f   r30.7<0;0>:f      acc0.0<1;0>:f     r55.0<1>:f       {Compacted}
        add (8|M0)               r11.0<1>:d    r7.0<1;1,0>:d     -1050253722:d               {F@2}
        mad (8|M0)               acc0.0<1>:f   r31.0<0;0>:f      acc0.0<1;0>:f     r55.0<1>:f       {Compacted}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r7.0<1;1,0>:ud    0x3F480000:ud             
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r11.0<1;1,0>:ud   0xAE6667:ud              {I@2}
        mad (8|M0)               acc0.0<1>:f   r31.1<0;0>:f      acc0.0<1;0>:f     r55.0<1>:f       {Compacted}
        add (8|M0)               r10.0<1>:d    r7.0<1;1,0>:d     -16777216:d              
        mad (8|M0)               acc0.0<1>:f   r31.2<0;0>:f      acc0.0<1;0>:f     r55.0<1>:f       {Compacted}
        mul (8|M0)               acc1.0<1>:f   r38.0<1;1,0>:f    -r27.0<1;1,0>:f  {Compacted}
(f1.1)  sel (8|M0)               r17.0<1>:f    r10.0<1;1,0>:f    0.0:f               {I@1}
        mul (8|M0)               acc0.0<1>:f   r55.0<1;1,0>:f    acc0.0<1;1,0>:f 
(f1.0)  mov (8|M0)               r17.0<1>:ud   0x3E900000:ud                              {F@2}
        mad (8|M0)               acc0.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r55.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   -r17.0<1;0>:f     r55.0<1;0>:f      r31.3<0>:f       {Compacted,I@1}
        add (8|M0)               acc2.0<1>:f   -r17.0<1;1,0>:f   1.0:f               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -acc1.0<1;1,0>:f
        add (8|M0)               r56.0<1>:f    acc2.0<1;1,0>:f   acc0.0<1;1,0>:f 
L31280:
        join (8|M0)                          L31824                                
L31296:
        shl (8|M0)               r8.0<1>:d     r77.0<1;1,0>:d    30:w               {Compacted}
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r118.0<1;1,0>:ud  0x7F7FFFFF:ud             
        bfn.0x78 (8|M0)          r2.0<1>:ud    r8.0<1;0>:ud      r67.6<0;0>:ud     r56.0<1>:ud      {A@1} // (~s0|~s1)^~s2
        and (8|M0)               r25.0<1>:d    r8.0<1;1,0>:d     -2147483648:d              
(~f1.1) sel (8|M0)               r94.0<1>:f    r2.0<1;1,0>:f     qnan(0x0):f               {I@2}
(f0.1)  goto (8|M0)                          L31640                  L31640                
L31384:
        mad (8|M0)               acc0.0<1>:f   r30.5<0;0>:f      r55.0<1;0>:f      r30.6<0>:f      
        mov (8|M0)               r7.0<1>:f     (abs)r27.0<1;1,0>:f              {Compacted}
        mad (8|M0)               acc0.0<1>:f   r30.7<0;0>:f      acc0.0<1;0>:f     r55.0<1>:f       {Compacted}
        add (8|M0)               r11.0<1>:d    r7.0<1;1,0>:d     -1050253722:d               {F@2}
        mad (8|M0)               acc0.0<1>:f   r31.0<0;0>:f      acc0.0<1;0>:f     r55.0<1>:f       {Compacted}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r7.0<1;1,0>:ud    0x3F480000:ud             
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r11.0<1;1,0>:ud   0xAE6667:ud              {I@2}
        mad (8|M0)               acc0.0<1>:f   r31.1<0;0>:f      acc0.0<1;0>:f     r55.0<1>:f       {Compacted}
        add (8|M0)               r10.0<1>:d    r7.0<1;1,0>:d     -16777216:d              
        mad (8|M0)               acc0.0<1>:f   r31.2<0;0>:f      acc0.0<1;0>:f     r55.0<1>:f       {Compacted}
        mul (8|M0)               acc1.0<1>:f   r38.0<1;1,0>:f    -r27.0<1;1,0>:f  {Compacted}
(f0.1)  sel (8|M0)               r17.0<1>:f    r10.0<1;1,0>:f    0.0:f               {I@1}
        mul (8|M0)               acc0.0<1>:f   r55.0<1;1,0>:f    acc0.0<1;1,0>:f 
(f1.0)  mov (8|M0)               r17.0<1>:ud   0x3E900000:ud                              {F@2}
        mad (8|M0)               acc0.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r55.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   -r17.0<1;0>:f     r55.0<1;0>:f      r31.3<0>:f       {Compacted,I@1}
        add (8|M0)               acc2.0<1>:f   -r17.0<1;1,0>:f   1.0:f               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -acc1.0<1;1,0>:f
        add (8|M0)               r48.0<1>:f    acc2.0<1;1,0>:f   acc0.0<1;1,0>:f 
        goto (8|M0)                          L31640                  L31768                
L31640:
        join (8|M0)                          L31768                                
L31656:
        mad (8|M0)               acc0.0<1>:f   r67.7<0;0>:f      r55.0<1;0>:f      r30.0<0>:f       {Compacted}
        mul (8|M0)               acc1.0<1>:f   r27.0<1;1,0>:f    r55.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   r30.1<0;0>:f      acc0.0<1;0>:f     r55.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r30.2<0;0>:f      acc0.0<1;0>:f     r55.0<1>:f       {Compacted}
        mad (8|M0)               r16.0<1>:f    r30.3<0;0>:f      acc0.0<1;0>:f     r55.0<1>:f       {Compacted}
        mul (8|M0)               acc0.0<1>:f   r16.0<1;1,0>:f    -acc1.0<1;1,0>:f {F@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r38.0<1;0>:f      r31.3<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   -r38.0<1;0>:f     acc0.0<1;0>:f     r55.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r30.4<0>:f      
        add (8|M0)               r48.0<1>:f    r27.0<1;1,0>:f    -acc0.0<1;1,0>:f
L31768:
        join (8|M0)                          L31824                                
L31784:
        xor (8|M0)               r8.0<1>:d     r82.0<1;1,0>:d    r48.0<1;1,0>:d   {Compacted,F@1}
        bfn.0x96 (8|M0)          r2.0<1>:ud    r8.0<1;0>:ud      r25.0<1;0>:ud     r118.0<1>:ud     {I@1} // s0^s1^s2
(~f1.1) sel (8|M0)               r93.0<1>:f    r2.0<1;1,0>:f     qnan(0x0):f               {I@1}
L31824:
        join (8|M0)                          L31840                                
L31840:
        add (8|M0)               r2.0<1>:d     r120.0<1;1,0>:d   -3:w               {Compacted,F@1}
(W)     mov (1|M0)               r3.0<1>:hf    -qnan(0x1F8):hf                             
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r2.0<1;1,0>:ud    0x1C:uw              {I@1}
        add (8|M0)               r101.0<1>:d   r120.0<1;1,0>:d   5:w               {Compacted}
(f0.1)  sel (8|M0)               r7.0<1>:d     r3.0<0;1,0>:w     -36:w               {F@1}
(~f0.0) sel (8|M0)               r107.0<1>:d   r7.0<1;1,0>:d     0:w               {I@1}
(f0.0)  goto (8|M0)                          L32000                  L32000                
L31936:
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r101.0<1;1,0>:ud  0x24:uw             
(~f0.1) mov (8|M0)               r82.0<1>:f    r6.1<0;1,0>:f                   
(f0.1)  mov (8|M0)               r82.0<1>:f    r6.2<0;1,0>:f                   
        goto (8|M0)                          L32000                  L32024                
L32000:
        join (8|M0)                          L32024                                
L32016:
        mov (8|M0)               r82.0<1>:f    r34.3<0;1,0>:f                   {Compacted}
L32024:
        join (8|M0)                          L32040                                
L32040:
        and (8|M0)    (eq)f1.1   r8.0<1>:d     r117.0<1;1,0>:d   2139095040:d              
        add3 (8|M0)              acc0.0<1>:d   r107.0<1;0>:d     r120.0<1;0>:d     5:w               {I@7}
(W)     mov (1|M0)               r3.0<1>:f     0x4F800000:f                               {Compacted}
        and (8|M0)    (eq)f1.0   null<1>:d     r117.0<1;1,0>:d   8388607:d              
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   1:w              
        cmp (8|M0)    (eq)f0.1   null<1>:d     r8.0<1;1,0>:d     0:w               {A@3}
(f1.1)  sel (8|M0)               r9.0<1>:f     r3.0<0;1,0>:f     1.0:f               {F@1}
        mov (8|M0)               r7.0<1>:f     r2.0<1;1,0>:ud                   {Compacted,I@2}
        cmp (8|M0)    (ge)f1.1   null<1>:ud    r8.0<1;1,0>:ud    0x64000000:ud              {F@2}
(W)     mov (1|M0)               r2.0<1>:hf    0x1:hf                             
(f0.1)  sel (8|M0)               r11.0<1>:uw   r2.0<0;1,0>:uw    0x0:uw              {F@1}
(f1.0)  sel (8|M0)               r12.0<1>:uw   r2.0<0;1,0>:uw    0x0:uw             
(f1.1)  mov (8|M0)               r9.0<1>:f     0x2F800000:f                              
        or (8|M0)     (ne)f0.1   null<1>:uw    r11.0<1;1,0>:uw   r12.0<1;1,0>:uw  {I@1}
        mul (8|M0)               r10.0<1>:f    r117.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted,F@1}
        math.inv (8|M0)          r10.0<1>:f    r10.0<1;1,0>:f                   {@1,$3}
(W)     not (1|M0)               f1.0<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc0.0<1>:f   r10.0<1;1,0>:f    r7.0<1;1,0>:f    {Compacted,$3.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted}
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:f     r7.0<1;1,0>:f     r117.0<1;1,0>:f  {I@1}
(~f1.0) sel (8|M0)               r19.0<1>:f    acc0.0<1;1,0>:f   1.0:f              
        mul (8|M0)               acc0.0<1>:f   r19.0<1;1,0>:f    4097.0:f               {F@1}
        add (8|M0)               acc1.0<1>:f   r19.0<1;1,0>:f    -acc0.0<1;1,0>:f
        add (8|M0)               r53.0<1>:f    acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mul (8|M0)               r28.0<1>:f    r53.0<1;1,0>:f    0x41136000:f               {F@1}
        add (8|M0)               r74.0<1>:f    r19.0<1;1,0>:f    -r53.0<1;1,0>:f  {Compacted}
        mov (8|M0)               r8.0<1>:f     (abs)r28.0<1;1,0>:f              {Compacted,F@2}
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r8.0<1;1,0>:ud    0x42819F00:ud              {F@1}
(~f0.1) cmp (8|M0)    (gt)f0.1   null<1>:ud    r19.0<1;1,0>:ud   0x7F7FFFFF:ud             
(f0.1)  goto (8|M0)                          L32800                  L32800                
L32456:
        mul (8|M0)               acc0.0<1>:f   r28.0<1;1,0>:f    1.442695e+00:f              
        mul (8|M0)               r2.0<1>:f     r74.0<1;1,0>:f    0xBA1C8896:f              
        add (8|M0)               r9.0<1>:f     acc0.0<1;1,0>:f   0x4B400000:f               {Compacted}
        mul (8|M0)               acc0.0<1>:f   r74.0<1;1,0>:f    0x41136000:f              
        add (8|M0)               acc2.0<1>:f   r9.0<1;1,0>:f     0xCB400000:f               {Compacted,F@2}
        mul (8|M0)               acc3.0<1>:f   r53.0<1;1,0>:f    0xBA1C8896:f              
        mul (8|M0)               acc1.0<1>:f   acc2.0<1;1,0>:f   0x3F317200:f              
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted}
        mul (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   0x35BFBE8E:f              
        add (8|M0)               acc1.0<1>:f   r28.0<1;1,0>:f    -acc1.0<1;1,0>:f
        add (8|M0)               acc0.0<1>:f   acc3.0<1;1,0>:f   acc0.0<1;1,0>:f 
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   -acc2.0<1;1,0>:f
        shl (8|M0)               r11.0<1>:d    r9.0<1;1,0>:d     23:w               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   0x3C07D9FE:f              
        add (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   0x3D2B8392:f              
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   0x3E2AACAC:f              
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   0x3EFFFF34:f              
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   9.999999e-01:f              
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r8.0<1>:f     acc0.0<1;1,0>:f   1.0:f               {Compacted,I@4}
        sync.nop                             null                             {Compacted,$1.src}
        add (8|M0)               r127.0<1>:d   r11.0<1;1,0>:d    r8.0<1;1,0>:d    {Compacted,A@1}
        goto (8|M0)                          L32800                  L34200                
L32800:
        join (8|M0)                          L34200                                
L32816:
        shr (8|M0)               r20.0<1>:ud   r19.0<1;1,0>:ud   23:w              
        and (8|M0)               r106.0<1>:d   r19.0<1;1,0>:d    8388607:d              
        bfn.0xF8 (8|M0)          r2.0<1>:ud    r19.0<1;0>:ud     r67.5<0;0>:ud     r20.0<1>:ud      {I@2} // s0&s1|s2
        cmp (8|M0)    (eq)f1.0   null<1>:d     r2.0<1;1,0>:d     0:w               {I@1}
(f1.0)  goto (8|M0)                          L34176                  L34176                
L32896:
        cmp (8|M0)    (ne)f1.1   null<1>:d     r20.0<1;1,0>:d    255:w              
(~f1.1) cmp (8|M0)    (eq)f1.1   null<1>:d     r106.0<1;1,0>:d   0:w              
(f1.1)  goto (8|M0)                          L32976                  L32976                
L32944:
        add (8|M0)               r127.0<1>:f   r19.0<1;1,0>:f    10000.0:f               {$1.src}
        goto (8|M0)                          L32976                  L34200                
L32976:
        join (8|M0)                          L34176                                
L32992:
        cmp (8|M0)    (ne)f0.1   null<1>:d     r20.0<1;1,0>:d    255:w              
(f0.1)  goto (8|M0)                          L33056                  L33056                
L33024:
        mul (8|M0)               r127.0<1>:f   r19.0<1;1,0>:f    1e+08:f               {$1.src}
        goto (8|M0)                          L33056                  L34200                
L33056:
        join (8|M0)                          L34176                                
L33072:
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r19.0<1;1,0>:ud   0x43800000:ud             
(~f1.1) goto (8|M0)                          L34136                  L34136                
L33104:
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r19.0<1;1,0>:ud   0x1F7FFFFF:ud             
(~f1.0) goto (8|M0)                          L34096                  L34096                
L33136:
        mul (8|M0)               acc0.0<1>:f   r53.0<1;1,0>:f    0x4154A000:f              
        mul (8|M0)               acc1.0<1>:f   r74.0<1;1,0>:f    0xBAB10000:f              
        mul (8|M0)               acc2.0<1>:f   r53.0<1;1,0>:f    0xBAB10000:f              
        mul (8|M0)               acc3.0<1>:f   r74.0<1;1,0>:f    0x4154A000:f              
        add (8|M0)               r11.0<1>:f    acc0.0<1;1,0>:f   98304.0:f               {Compacted}
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   acc2.0<1;1,0>:f 
(W)     mov (1|M0)               a0.0<1>:ud    r6.0<0;1,0>:d                    {A@1}
        add (8|M0)               acc1.0<1>:f   acc3.0<1;1,0>:f   acc1.0<1;1,0>:f 
        shl (8|M0)               r7.0<1>:d     r11.0<1;1,0>:d    3:w               {Compacted,F@3}
        mul (8|M0)               acc2.0<1>:f   r19.0<1;1,0>:f    2.823814e-07:f              
        and (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     1016:w               {Compacted,I@1}
        add (8|M0)               acc3.0<1>:f   r11.0<1;1,0>:f    -98304.0:f               {Compacted}
        add (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     420:w               {Compacted,I@1}
        add (8|M0)               acc1.0<1>:f   acc2.0<1;1,0>:f   acc1.0<1;1,0>:f 
        sync.nop                             null                             {Compacted,I@1}
        send.ugm (8|M0)          r103     r7      null:0  a0.0        0x22201500           {ExBSO,$4} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -acc3.0<1;1,0>:f
        shl (8|M0)               r13.0<1>:d    r11.0<1;1,0>:d    10:w               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        asr (8|M0)               r36.0<1>:d    r13.0<1;1,0>:d    17:w               {Compacted,I@1}
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   5.550411e-02:f              
        add (8|M0)               r14.0<1>:f    acc1.0<1;1,0>:f   2.402265e-01:f              
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted,F@1}
        add (8|M0)               r14.0<1>:f    acc1.0<1;1,0>:f   6.931472e-01:f              
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted,F@1}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r103.0<1;1,0>:f  {Compacted,$4.dst}
        add (8|M0)               r74.0<1>:f    acc0.0<1;1,0>:f   r104.0<1;1,0>:f  {Compacted}
        add (8|M0)               r13.0<1>:f    r103.0<1;1,0>:f   r74.0<1;1,0>:f   {Compacted,A@1}
        shr (8|M0)               r2.0<1>:ud    r13.0<1;1,0>:ud   23:w               {F@1}
        and (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     255:w               {Compacted,I@1}
        add (8|M0)               r49.0<1>:d    acc0.0<1;1,0>:d   r36.0<1;1,0>:d  
        cmp (8|M0)    (lt)f0.1   null<1>:d     r49.0<1;1,0>:d    255:w               {I@1}
(~f0.1) goto (8|M0)                          L34048                  L34048                
L33552:
        cmp (8|M0)    (gt)f1.1   null<1>:d     r49.0<1;1,0>:d    0:w              
(f1.1)  goto (8|M0)                          L33984                  L33984                
L33584:
        cmp (8|M0)    (gt)f1.0   null<1>:d     r49.0<1;1,0>:d    -10:w              
(f1.0)  goto (8|M0)                          L33768                  L33768                
L33616:
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r49.0<1;1,0>:ud   0xFFFFFFDF:ud             
(~f0.1) goto (8|M0)                          L33728                  L33728                
L33648:
        shl (8|M0)               r2.0<1>:d     r36.0<1;1,0>:d    23:w               {Compacted}
        add (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     1602224128:d               {I@1}
        and (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2139095040:d              
        mul (8|M0)               acc0.0<1>:f   r13.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted,I@1}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   5.421011e-20:f               {Compacted}
        add (8|M0)               r127.0<1>:f   acc0.0<1;1,0>:f   0.0:f               {Compacted,$1.src}
        goto (8|M0)                          L33728                  L34200                
L33728:
        join (8|M0)                          L33768                                
L33744:
        mov (8|M0)               r127.0<1>:f   0.0:f                               {Compacted,$1.src}
        goto (8|M0)                          L33768                  L34200                
L33768:
        join (8|M0)                          L33984                                
L33784:
        mul (8|M0)               acc0.0<1>:f   r13.0<1;1,0>:f    4097.0:f              
        shl (8|M0)               r8.0<1>:d     r36.0<1;1,0>:d    23:w               {Compacted}
        add (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   -r13.0<1;1,0>:f  {Compacted}
        add (8|M0)               acc2.0<1>:d   r8.0<1;1,0>:d     1602224128:d               {I@1}
        add (8|M0)               r10.0<1>:f    r103.0<1;1,0>:f   -r13.0<1;1,0>:f  {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -acc1.0<1;1,0>:f
        and (8|M0)               r8.0<1>:d     acc2.0<1;1,0>:d   2139095040:d              
        add (8|M0)               acc1.0<1>:f   r74.0<1;1,0>:f    r10.0<1;1,0>:f   {Compacted,F@2}
        mul (8|M0)               acc2.0<1>:f   acc0.0<1;1,0>:f   r8.0<1;1,0>:f    {Compacted,I@1}
        add (8|M0)               acc0.0<1>:f   r13.0<1;1,0>:f    -acc0.0<1;1,0>:f
        mul (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   5.421011e-20:f               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r8.0<1;1,0>:f    {Compacted}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   5.421011e-20:f               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc2.0<1;1,0>:f   acc0.0<1;1,0>:f 
        add (8|M0)               r127.0<1>:f   acc0.0<1;1,0>:f   0.0:f               {Compacted,$1.src}
        goto (8|M0)                          L33984                  L34200                
L33984:
        join (8|M0)                          L34048                                
L34000:
        shl (8|M0)               r8.0<1>:d     r49.0<1;1,0>:d    23:w               {Compacted,F@4}
        sync.nop                             null                             {Compacted,$1.src}
        bfn.0xEA (8|M0)          r127.0<1>:ud  r8.0<1;0>:ud      r13.0<1;0>:ud     r31.4<0>:ud      {A@1} // s0|s1&s2
        goto (8|M0)                          L34048                  L34200                
L34048:
        join (8|M0)                          L34096                                
L34064:
        sync.nop                             null                             {Compacted,$1.src}
        mov (8|M0)               r127.0<1>:f   inf:f                               {Compacted,I@3}
        goto (8|M0)                          L34096                  L34200                
L34096:
        join (8|M0)                          L34136                                
L34112:
        mov (8|M0)               r127.0<1>:f   1.0:f                               {Compacted,$1.src}
        goto (8|M0)                          L34136                  L34200                
L34136:
        join (8|M0)                          L34176                                
L34152:
        mov (8|M0)               r127.0<1>:f   inf:f                               {Compacted,$1.src}
        goto (8|M0)                          L34176                  L34200                
L34176:
        join (8|M0)                          L34200                                
L34192:
        mov (8|M0)               r127.0<1>:f   1.0:f                               {Compacted,$1.src}
L34200:
        join (8|M0)                          L34216                                
L34216:
        and (8|M0)    (eq)f1.0   r2.0<1>:d     r127.0<1;1,0>:d   2139095040:d               {F@1}
(W)     mov (1|M0)               r3.0<1>:f     0x4F800000:f                               {Compacted}
        and (8|M0)    (eq)f0.1   null<1>:d     r127.0<1;1,0>:d   8388607:d              
(W)     mov (1|M0)               r4.0<1>:hf    0x1:hf                             
        cmp (8|M0)    (ge)f1.1   null<1>:ud    r2.0<1;1,0>:ud    0x64000000:ud              {I@2}
(f1.0)  sel (8|M0)               r7.0<1>:f     r3.0<0;1,0>:f     1.0:f               {F@2}
(f0.1)  sel (8|M0)               r10.0<1>:uw   r4.0<0;1,0>:uw    0x0:uw              {F@2}
(f1.1)  mov (8|M0)               r7.0<1>:f     0x2F800000:f                              
        cmp (8|M0)    (eq)f1.1   null<1>:d     r2.0<1;1,0>:d     0:w               {F@1}
        mul (8|M0)               r8.0<1>:f     r127.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
        math.inv (8|M0)          r8.0<1>:f     r8.0<1;1,0>:f                    {@1,$5}
(f1.1)  sel (8|M0)               r9.0<1>:uw    r4.0<0;1,0>:uw    0x0:uw             
        mul (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     r82.0<1;1,0>:f   {Compacted,$5.dst}
        or (8|M0)     (ne)f1.1   null<1>:uw    r9.0<1;1,0>:uw    r10.0<1;1,0>:uw  {I@1}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
(W)     not (1|M0)               f1.0<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:f     r82.0<1;1,0>:f    r127.0<1;1,0>:f  {I@1}
(~f1.0) sel (8|M0)               r83.0<1>:f    acc0.0<1;1,0>:f   1.0:f              
        cmp (8|M0)    (gt)f1.0   null<1>:f     (abs)r83.0<1;1,0>:f  10000.0:f            {F@1}
        mov (8|M0)               r122.0<1>:f   (abs)r83.0<1;1,0>:f              {Compacted}
(f1.0)  goto (8|M0)                          L34888                  L34888                
L34504:
        add (8|M0)               acc0.0<1>:f   r83.0<1;1,0>:f    0x3FC90FDB:f              
        mad (8|M0)               r13.0<1>:f    r31.5<0;0>:f      (abs)r83.0<1;0>:f  r31.6<0>:f     
        mad (8|M0)               r8.0<1>:f     r31.5<0;0>:f      acc0.0<1;0>:f     r31.6<0>:f      
        shl (8|M0)               r11.0<1>:d    r13.0<1;1,0>:d    31:w               {Compacted,F@2}
        shl (8|M0)               r7.0<1>:d     r8.0<1;1,0>:d     31:w               {Compacted,F@1}
        add (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     0xCB400000:f               {Compacted}
        add (8|M0)               acc1.0<1>:f   r13.0<1;1,0>:f    0xCB400000:f               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -0.5:f               {Compacted}
        mad (8|M0)               acc2.0<1>:f   (abs)r83.0<1;0>:f  acc1.0<1;0>:f    r31.7<0>:f      
        mad (8|M0)               acc3.0<1>:f   r83.0<1;0>:f      acc0.0<1;0>:f     r31.7<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     acc0.0<1;0>:f     r33.0<0>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     acc0.0<1;0>:f     r33.1<0>:f      
        mad (8|M0)               r9.0<1>:f     acc3.0<1;0>:f     acc0.0<1;0>:f     r33.2<0>:f      
        mad (8|M0)               acc0.0<1>:f   acc2.0<1;0>:f     acc1.0<1;0>:f     r33.0<0>:f      
        mul (8|M0)               r12.0<1>:f    r9.0<1;1,0>:f     r9.0<1;1,0>:f    {Compacted,F@2}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r33.1<0>:f      
        mad (8|M0)               acc2.0<1>:f   r33.3<0;0>:f      r12.0<1;0>:f      r33.4<0>:f       {F@2}
        mad (8|M0)               r8.0<1>:f     acc0.0<1;0>:f     acc1.0<1;0>:f     r33.2<0>:f       {I@1}
        mad (8|M0)               acc0.0<1>:f   r33.5<0;0>:f      acc2.0<1;0>:f     r12.0<1>:f       {Compacted}
        mul (8|M0)               r16.0<1>:f    r8.0<1;1,0>:f     r8.0<1;1,0>:f    {Compacted,F@2}
        mad (8|M0)               acc0.0<1>:f   r33.6<0;0>:f      acc0.0<1;0>:f     r12.0<1>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   r33.3<0;0>:f      r16.0<1;0>:f      r33.4<0>:f       {F@2}
        xor (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     r9.0<1;1,0>:d    {Compacted}
        mul (8|M0)               acc0.0<1>:f   r12.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   r33.5<0;0>:f      acc1.0<1;0>:f     r16.0<1>:f       {Compacted}
        mad (8|M0)               r96.0<1>:f    r7.0<1;0>:f       acc0.0<1;0>:f     r7.0<1>:f        {Compacted,I@1}
        mad (8|M0)               acc0.0<1>:f   r33.6<0;0>:f      acc1.0<1;0>:f     r16.0<1>:f       {Compacted}
        xor (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    r8.0<1;1,0>:d    {Compacted}
        mul (8|M0)               acc0.0<1>:f   r16.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (8|M0)               r9.0<1>:f     r11.0<1;0>:f      acc0.0<1;0>:f     r11.0<1>:f       {Compacted,I@1}
        bfn.0x78 (8|M0)          r95.0<1>:ud   r83.0<1;0>:ud     r67.6<0;0>:ud     r9.0<1>:ud       {F@1} // (~s0|~s1)^~s2
        goto (8|M0)                          L34888                  L37912                
L34888:
        join (8|M0)                          L37912                                
L34904:
        bfn.0xF8 (8|M0)          r2.0<1>:ud    r122.0<1;0>:ud    r67.5<0;0>:ud     r33.7<0>:ud      // s0&s1|s2
        shr (8|M0)               r8.0<1>:ud    r122.0<1;1,0>:ud  23:w              
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x63AB:uw              {I@2}
        mach (8|M0)              r7.0<1>:d     r2.0<1;1,0>:d     -28220501:d              
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x63AB:uw             
        mach (8|M0)              r9.0<1>:d     r2.0<1;1,0>:ud    0xFE5163AB:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x9041:uw             
        mach (8|M0)              r10.0<1>:d    r2.0<1;1,0>:d     1011060801:d              
(W)     mov (1|M0)               r3.0<1>:hf    -qnan(0x1E0):hf                             
        addc (8|M0)              r11.0<1>:ud   r10.0<1;1,0>:ud   r9.0<1;1,0>:ud   {AccWrEn,Compacted,I@1}
(W)     mov (1|M0)               r4.0<1>:f     0.5:f                               {Compacted}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x9041:uw             
        mach (8|M0)              r13.0<1>:d    r2.0<1;1,0>:ud    0x3C439041:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x9599:uw             
        add (8|M0)               r14.0<1>:d    r13.0<1;1,0>:d    r12.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r15.0<1>:d    r2.0<1;1,0>:d     -614296167:d              
        addc (8|M0)              r16.0<1>:ud   r14.0<1;1,0>:ud   r15.0<1;1,0>:ud  {AccWrEn,Compacted,I@1}
        mov (8|M0)               r17.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x9599:uw             
        mach (8|M0)              r18.0<1>:d    r2.0<1;1,0>:ud    0xDB629599:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0xDDC0:uw             
        add (8|M0)               r19.0<1>:d    r18.0<1;1,0>:d    r17.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r9.0<1>:d     r2.0<1;1,0>:d     -181084736:d              
        add (8|M0)               r17.0<1>:d    -r8.0<1;1,0>:d    24:w               {Compacted}
        addc (8|M0)              r20.0<1>:ud   r19.0<1;1,0>:ud   r9.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        and (8|M0)               r17.0<1>:d    r17.0<1;1,0>:d    31:w               {Compacted,I@2}
        mov (8|M0)               r21.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0xDDC0:uw             
        mach (8|M0)              r10.0<1>:d    r2.0<1;1,0>:ud    0xF534DDC0:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x57D1:uw             
        add (8|M0)               r13.0<1>:d    r10.0<1;1,0>:d    r21.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r14.0<1>:d    r2.0<1;1,0>:d     -64530479:d              
        addc (8|M0)              r22.0<1>:ud   r13.0<1;1,0>:ud   r14.0<1;1,0>:ud  {AccWrEn,Compacted,I@1}
        mov (8|M0)               r23.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x57D1:uw             
        mach (8|M0)              r15.0<1>:d    r2.0<1;1,0>:ud    0xFC2757D1:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x1529:uw             
        add (8|M0)               r18.0<1>:d    r15.0<1;1,0>:d    r23.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r9.0<1>:d     r2.0<1;1,0>:d     1313084713:d              
        addc (8|M0)              r24.0<1>:ud   r18.0<1;1,0>:ud   r9.0<1;1,0>:ud   {AccWrEn,Compacted,I@1}
        add (8|M0)               r9.0<1>:d     r8.0<1;1,0>:d     -120:w               {Compacted}
        mov (8|M0)               r25.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x1529:uw             
        mach (8|M0)              r10.0<1>:d    r2.0<1;1,0>:ud    0x4E441529:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x836E:uw             
        add (8|M0)               r19.0<1>:d    r10.0<1;1,0>:d    r25.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r13.0<1>:d    r2.0<1;1,0>:d     -1560706194:d              
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r9.0<1;1,0>:ud    0x1F:uw             
        addc (8|M0)              r26.0<1>:ud   r19.0<1;1,0>:ud   r13.0<1;1,0>:ud  {AccWrEn,Compacted,I@2}
        mov (8|M0)               r27.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x836E:uw             
        mach (8|M0)              r14.0<1>:d    r2.0<1;1,0>:ud    0xA2F9836E:ud              {AccWrEn}
(f0.1)  sel (8|M0)               r2.0<1>:d     r3.0<0;1,0>:w     0:w               {F@2}
(f0.1)  sel (8|M0)               r18.0<1>:d    r24.0<1;1,0>:d    r26.0<1;1,0>:d   {I@5}
        add3 (8|M0)              r32.0<1>:d    r2.0<1;0>:d       r8.0<1;0>:d       -120:w               {I@2}
(f0.1)  sel (8|M0)               r10.0<1>:d    r22.0<1;1,0>:d    r24.0<1;1,0>:d  
(f0.1)  sel (8|M0)               r28.0<1>:d    r20.0<1;1,0>:d    r22.0<1;1,0>:d  
(f0.1)  sel (8|M0)               r29.0<1>:d    r16.0<1;1,0>:d    r20.0<1;1,0>:d  
(f0.1)  sel (8|M0)               r13.0<1>:d    r11.0<1;1,0>:d    r16.0<1;1,0>:d  
(f0.1)  sel (8|M0)               r19.0<1>:d    r7.0<1;1,0>:d     r11.0<1;1,0>:d  
        add (8|M0)               r15.0<1>:d    r14.0<1;1,0>:d    r27.0<1;1,0>:d   {Compacted}
(f0.1)  mov (8|M0)               r15.0<1>:f    r26.0<1;1,0>:f                   {I@1}
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r32.0<1;1,0>:ud   0x1F:uw              {F@1}
        and (8|M0)               r20.0<1>:d    r9.0<1;1,0>:d     31:w               {Compacted}
(f0.1)  sel (8|M0)               acc2.0<1>:d   r3.0<0;1,0>:w     0:w              
(f0.1)  mov (8|M0)               r15.0<1>:f    r18.0<1;1,0>:f                  
        add3 (8|M0)              r7.0<1>:d     acc2.0<1;0>:d     r2.0<1;0>:d       r9.0<1>:d       
(~f0.1) mov (8|M0)               r19.0<1>:f    r13.0<1;1,0>:f                  
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r7.0<1;1,0>:ud    0x1F:uw              {I@1}
(f0.1)  mov (8|M0)               r18.0<1>:f    r10.0<1;1,0>:f                  
(f0.1)  mov (8|M0)               r10.0<1>:f    r28.0<1;1,0>:f                  
(f0.1)  mov (8|M0)               r28.0<1>:f    r29.0<1;1,0>:f                  
(f1.0)  sel (8|M0)               r16.0<1>:d    r3.0<0;1,0>:w     0:w              
(f0.1)  mov (8|M0)               r29.0<1>:f    r13.0<1;1,0>:f                  
        add3 (8|M0)              r16.0<1>:d    r16.0<1;0>:d      acc2.0<1;0>:d     r32.0<1>:d       {I@1}
(f1.0)  mov (8|M0)               r15.0<1>:f    r18.0<1;1,0>:f                   {F@4}
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r16.0<1;1,0>:ud   0x1F:uw              {A@1}
(f1.0)  mov (8|M0)               r18.0<1>:f    r10.0<1;1,0>:f                  
(f1.0)  mov (8|M0)               r10.0<1>:f    r28.0<1;1,0>:f                  
(~f1.0) mov (8|M0)               r19.0<1>:f    r29.0<1;1,0>:f                  
(f1.0)  mov (8|M0)               r28.0<1>:f    r29.0<1;1,0>:f                  
(f0.1)  sel (8|M0)               r11.0<1>:d    r18.0<1;1,0>:d    r15.0<1;1,0>:d   {F@4}
(f0.1)  sel (8|M0)               r12.0<1>:d    r10.0<1;1,0>:d    r18.0<1;1,0>:d   {F@3}
(f0.1)  sel (8|M0)               r13.0<1>:d    r3.0<0;1,0>:w     0:w              
(f0.1)  sel (8|M0)               r2.0<1>:d     r28.0<1;1,0>:d    r10.0<1;1,0>:d   {F@1}
(f0.1)  sel (8|M0)               r7.0<1>:d     r19.0<1;1,0>:d    r28.0<1;1,0>:d  
        shl (8|M0)               r21.0<1>:d    r11.0<1;1,0>:d    r20.0<1;1,0>:d   {Compacted,I@5}
        shr (8|M0)               r22.0<1>:ud   r12.0<1;1,0>:ud   r17.0<1;1,0>:d   {I@5}
        cmp (8|M0)    (eq)f0.1   null<1>:d     r13.0<1;1,0>:d    -r16.0<1;1,0>:d  {I@5}
        or (8|M0)                r21.0<1>:d    r21.0<1;1,0>:d    r22.0<1;1,0>:d   {Compacted,I@2}
        shl (8|M0)               r14.0<1>:d    r12.0<1;1,0>:d    r20.0<1;1,0>:d   {Compacted}
        shr (8|M0)               r15.0<1>:ud   r2.0<1;1,0>:ud    r17.0<1;1,0>:d  
(f0.1)  sel (8|M0)               r8.0<1>:d     r11.0<1;1,0>:d    r21.0<1;1,0>:d   {I@3}
        shr (8|M0)               r17.0<1>:ud   r7.0<1;1,0>:ud    r17.0<1;1,0>:d  
        shr (8|M0)               r9.0<1>:ud    r8.0<1;1,0>:ud    29:w               {I@2}
        or (8|M0)                r14.0<1>:d    r14.0<1;1,0>:d    r15.0<1;1,0>:d   {Compacted}
(f0.1)  mov (8|M0)               r14.0<1>:f    r12.0<1;1,0>:f                   {I@1}
        and (8|M0)               r7.0<1>:d     r9.0<1;1,0>:d     1:w               {Compacted}
        shl (8|M0)               r10.0<1>:d    r8.0<1;1,0>:d     2:w               {Compacted}
        shr (8|M0)               acc2.0<1>:ud  r14.0<1;1,0>:ud   30:w               {F@1}
        mov (8|M0)               r24.0<1>:d    -r7.0<1;1,0>:d                   {I@3}
        shl (8|M0)               r20.0<1>:d    r2.0<1;1,0>:d     r20.0<1;1,0>:d   {Compacted}
        bfn.0x1E (8|M0)          r21.0<1>:ud   r10.0<1;0>:ud     acc2.0<1;0>:ud    r24.0<1>:ud      {I@2} // (s0|s1)^s2
        or (8|M0)                r20.0<1>:d    r20.0<1;1,0>:d    r17.0<1;1,0>:d   {Compacted,I@2}
(f0.1)  mov (8|M0)               r20.0<1>:f    r2.0<1;1,0>:f                    {I@1}
        lzd (8|M0)               r2.0<1>:ud    r21.0<1;1,0>:ud                  {F@1}
        shl (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted}
        shr (8|M0)               acc2.0<1>:ud  r20.0<1;1,0>:ud   30:w              
        add (8|M0)               r12.0<1>:d    r2.0<1;1,0>:d     1:w               {Compacted,I@3}
        shl (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    2:w               {Compacted}
        bfn.0x78 (8|M0)          r13.0<1>:ud   r2.0<1;0>:ud      r34.0<0;0>:ud     r34.0<0>:ud      // (~s0|~s1)^~s2
        bfn.0x1E (8|M0)          r11.0<1>:ud   r14.0<1;0>:ud     acc2.0<1;0>:ud    r24.0<1>:ud      {I@5} // (s0|s1)^s2
        and (8|M0)               acc2.0<1>:d   r12.0<1;1,0>:d    31:w               {Compacted,I@4}
        xor (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    r24.0<1;1,0>:d   {Compacted,I@4}
        shr (8|M0)               r16.0<1>:ud   r11.0<1;1,0>:ud   r13.0<1;1,0>:d   {I@3}
        shl (8|M0)               r21.0<1>:d    r21.0<1;1,0>:d    acc2.0<1;1,0>:d 
        shl (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    acc2.0<1;1,0>:d 
        shr (8|M0)               r20.0<1>:ud   r20.0<1;1,0>:ud   r13.0<1;1,0>:d   {I@4}
        shl (8|M0)               r15.0<1>:d    r9.0<1;1,0>:d     31:w               {Compacted}
        or (8|M0)                r21.0<1>:d    r21.0<1;1,0>:d    r16.0<1;1,0>:d   {Compacted,I@4}
        or (8|M0)                r9.0<1>:d     r11.0<1;1,0>:d    r20.0<1;1,0>:d   {Compacted,I@3}
        shr (8|M0)               r22.0<1>:ud   r21.0<1;1,0>:ud   9:w               {I@2}
        shl (8|M0)               r21.0<1>:d    r21.0<1;1,0>:d    23:w               {Compacted}
        shr (8|M0)               r14.0<1>:ud   r9.0<1;1,0>:ud    9:w               {I@3}
        shl (8|M0)               r10.0<1>:d    r2.0<1;1,0>:d     23:w               {Compacted}
        or (8|M0)                r21.0<1>:d    r21.0<1;1,0>:d    r14.0<1;1,0>:d   {Compacted,I@2}
        add (8|M0)               acc2.0<1>:d   r22.0<1;1,0>:d    -r10.0<1;1,0>:d  {I@2}
        lzd (8|M0)               r16.0<1>:ud   r21.0<1;1,0>:ud                  {I@2}
        add3 (8|M0)              r17.0<1>:d    acc2.0<1;0>:d     r15.0<1;0>:d      r4.0<0>:d       
        add (8|M0)               acc2.0<1>:d   r16.0<1;1,0>:d    1:w               {Compacted,I@2}
        bfn.0x78 (8|M0)          r11.0<1>:ud   r16.0<1;0>:ud     r34.0<0;0>:ud     r34.0<0>:ud      // (~s0|~s1)^~s2
        and (8|M0)               acc2.0<1>:d   acc2.0<1;1,0>:d   31:w              
        shr (8|M0)               r11.0<1>:ud   r9.0<1;1,0>:ud    r11.0<1;1,0>:d   {I@2}
        shl (8|M0)               r21.0<1>:d    r21.0<1;1,0>:d    acc2.0<1;1,0>:d 
        add3 (8|M0)              r10.0<1>:d    r2.0<1;0>:d       r16.0<1;0>:d      1:w              
        or (8|M0)                r21.0<1>:d    r21.0<1;1,0>:d    r11.0<1;1,0>:d   {Compacted,I@2}
(W)     mov (1|M0)               r4.0<1>:f     -4.056482e+31:f                               {Compacted}
        mul (8|M0)               acc2.0<1>:f   r17.0<1;1,0>:f    0x3FC90FDA:f              
        shl (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    23:w               {Compacted,I@2}
        shr (8|M0)               r21.0<1>:ud   r21.0<1;1,0>:ud   9:w               {I@2}
(W)     mov (1|M0)               r13.0<1>:f    1.0:f                               {Compacted}
        mad (8|M0)               acc3.0<1>:f   -acc2.0<1;0>:f    r17.0<1;0>:f      r34.2<0>:f      
        add3 (8|M0)              r21.0<1>:d    r21.0<1;0>:d      -r10.0<1;0>:d     r4.0<0>:d        {A@1}
        shr (8|M0)               r2.0<1>:ud    r8.0<1;1,0>:ud    30:w              
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r17.0<1;0>:f      r34.1<0>:f       {Compacted}
        add3 (8|M0)              r20.0<1>:d    r21.0<1;0>:d      r15.0<1;0>:d      r13.0<0>:d       {A@2}
        add (8|M0)               r78.0<1>:d    r7.0<1;1,0>:d     r2.0<1;1,0>:d    {Compacted,I@2}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r20.0<1;0>:f      r34.2<0>:f       {Compacted,I@2}
        and (8|M0)    (eq)f1.0   null<1>:d     r78.0<1;1,0>:d    1:w               {I@1}
        add (8|M0)               r28.0<1>:f    acc2.0<1;1,0>:f   acc3.0<1;1,0>:f 
        add (8|M0)               acc2.0<1>:f   r28.0<1;1,0>:f    -acc2.0<1;1,0>:f {F@1}
        mul (8|M0)               r58.0<1>:f    r28.0<1;1,0>:f    r28.0<1;1,0>:f   {Compacted}
        add (8|M0)               r39.0<1>:f    acc3.0<1;1,0>:f   -acc2.0<1;1,0>:f
(f1.0)  goto (8|M0)                          L37112                  L37112                
L36976:
        mad (8|M0)               acc0.0<1>:f   r67.7<0;0>:f      r58.0<1;0>:f      r30.0<0>:f       {Compacted,F@2}
        mul (8|M0)               acc1.0<1>:f   r28.0<1;1,0>:f    r58.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   r30.1<0;0>:f      acc0.0<1;0>:f     r58.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r30.2<0;0>:f      acc0.0<1;0>:f     r58.0<1>:f       {Compacted}
        mad (8|M0)               r16.0<1>:f    r30.3<0;0>:f      acc0.0<1;0>:f     r58.0<1>:f       {Compacted}
        mul (8|M0)               acc0.0<1>:f   r16.0<1;1,0>:f    -acc1.0<1;1,0>:f {F@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r39.0<1;0>:f      r31.3<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   -r39.0<1;0>:f     acc0.0<1;0>:f     r58.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r30.4<0>:f      
        add (8|M0)               acc0.0<1>:f   r28.0<1;1,0>:f    -acc0.0<1;1,0>:f
        mov (8|M0)               r59.0<1>:f    -acc0.0<1;1,0>:f                 {Compacted}
        goto (8|M0)                          L37112                  L37368                
L37112:
        join (8|M0)                          L37368                                
L37128:
        mad (8|M0)               acc0.0<1>:f   r30.5<0;0>:f      r58.0<1;0>:f      r30.6<0>:f      
        mov (8|M0)               r7.0<1>:f     (abs)r28.0<1;1,0>:f              {Compacted}
        mad (8|M0)               acc0.0<1>:f   r30.7<0;0>:f      acc0.0<1;0>:f     r58.0<1>:f       {Compacted}
        add (8|M0)               r11.0<1>:d    r7.0<1;1,0>:d     -1050253722:d               {F@2}
        mad (8|M0)               acc0.0<1>:f   r31.0<0;0>:f      acc0.0<1;0>:f     r58.0<1>:f       {Compacted}
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r7.0<1;1,0>:ud    0x3F480000:ud             
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r11.0<1;1,0>:ud   0xAE6667:ud              {I@2}
        mad (8|M0)               acc0.0<1>:f   r31.1<0;0>:f      acc0.0<1;0>:f     r58.0<1>:f       {Compacted}
        add (8|M0)               r10.0<1>:d    r7.0<1;1,0>:d     -16777216:d              
        mad (8|M0)               acc0.0<1>:f   r31.2<0;0>:f      acc0.0<1;0>:f     r58.0<1>:f       {Compacted}
        mul (8|M0)               acc1.0<1>:f   r39.0<1;1,0>:f    -r28.0<1;1,0>:f  {Compacted}
(f0.1)  sel (8|M0)               r17.0<1>:f    r10.0<1;1,0>:f    0.0:f               {I@1}
        mul (8|M0)               acc0.0<1>:f   r58.0<1;1,0>:f    acc0.0<1;1,0>:f 
(f1.1)  mov (8|M0)               r17.0<1>:ud   0x3E900000:ud                              {F@2}
        mad (8|M0)               acc0.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r58.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   -r17.0<1;0>:f     r58.0<1;0>:f      r31.3<0>:f       {Compacted,I@1}
        add (8|M0)               acc2.0<1>:f   -r17.0<1;1,0>:f   1.0:f               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -acc1.0<1;1,0>:f
        add (8|M0)               r59.0<1>:f    acc2.0<1;1,0>:f   acc0.0<1;1,0>:f 
L37368:
        join (8|M0)                          L37912                                
L37384:
        shl (8|M0)               r8.0<1>:d     r78.0<1;1,0>:d    30:w               {Compacted}
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r122.0<1;1,0>:ud  0x7F7FFFFF:ud             
        bfn.0x78 (8|M0)          r2.0<1>:ud    r8.0<1;0>:ud      r67.6<0;0>:ud     r59.0<1>:ud      {A@1} // (~s0|~s1)^~s2
        and (8|M0)               r29.0<1>:d    r8.0<1;1,0>:d     -2147483648:d              
(~f0.1) sel (8|M0)               r96.0<1>:f    r2.0<1;1,0>:f     qnan(0x0):f               {I@2}
(f1.0)  goto (8|M0)                          L37728                  L37728                
L37472:
        mad (8|M0)               acc0.0<1>:f   r30.5<0;0>:f      r58.0<1;0>:f      r30.6<0>:f      
        mov (8|M0)               r7.0<1>:f     (abs)r28.0<1;1,0>:f              {Compacted}
        mad (8|M0)               acc0.0<1>:f   r30.7<0;0>:f      acc0.0<1;0>:f     r58.0<1>:f       {Compacted}
        add (8|M0)               r11.0<1>:d    r7.0<1;1,0>:d     -1050253722:d               {F@2}
        mad (8|M0)               acc0.0<1>:f   r31.0<0;0>:f      acc0.0<1;0>:f     r58.0<1>:f       {Compacted}
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r7.0<1;1,0>:ud    0x3F480000:ud             
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r11.0<1;1,0>:ud   0xAE6667:ud              {I@2}
        mad (8|M0)               acc0.0<1>:f   r31.1<0;0>:f      acc0.0<1;0>:f     r58.0<1>:f       {Compacted}
        add (8|M0)               r10.0<1>:d    r7.0<1;1,0>:d     -16777216:d              
        mad (8|M0)               acc0.0<1>:f   r31.2<0;0>:f      acc0.0<1;0>:f     r58.0<1>:f       {Compacted}
        mul (8|M0)               acc1.0<1>:f   r39.0<1;1,0>:f    -r28.0<1;1,0>:f  {Compacted}
(f1.0)  sel (8|M0)               r17.0<1>:f    r10.0<1;1,0>:f    0.0:f               {I@1}
        mul (8|M0)               acc0.0<1>:f   r58.0<1;1,0>:f    acc0.0<1;1,0>:f 
(f1.1)  mov (8|M0)               r17.0<1>:ud   0x3E900000:ud                              {F@2}
        mad (8|M0)               acc0.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r58.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   -r17.0<1;0>:f     r58.0<1;0>:f      r31.3<0>:f       {Compacted,I@1}
        add (8|M0)               acc2.0<1>:f   -r17.0<1;1,0>:f   1.0:f               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -acc1.0<1;1,0>:f
        add (8|M0)               r51.0<1>:f    acc2.0<1;1,0>:f   acc0.0<1;1,0>:f 
        goto (8|M0)                          L37728                  L37856                
L37728:
        join (8|M0)                          L37856                                
L37744:
        mad (8|M0)               acc0.0<1>:f   r67.7<0;0>:f      r58.0<1;0>:f      r30.0<0>:f       {Compacted}
        mul (8|M0)               acc1.0<1>:f   r28.0<1;1,0>:f    r58.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   r30.1<0;0>:f      acc0.0<1;0>:f     r58.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r30.2<0;0>:f      acc0.0<1;0>:f     r58.0<1>:f       {Compacted}
        mad (8|M0)               r16.0<1>:f    r30.3<0;0>:f      acc0.0<1;0>:f     r58.0<1>:f       {Compacted}
        mul (8|M0)               acc0.0<1>:f   r16.0<1;1,0>:f    -acc1.0<1;1,0>:f {F@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r39.0<1;0>:f      r31.3<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   -r39.0<1;0>:f     acc0.0<1;0>:f     r58.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r30.4<0>:f      
        add (8|M0)               r51.0<1>:f    r28.0<1;1,0>:f    -acc0.0<1;1,0>:f
L37856:
        join (8|M0)                          L37912                                
L37872:
        xor (8|M0)               r8.0<1>:d     r83.0<1;1,0>:d    r51.0<1;1,0>:d   {Compacted,F@1}
        bfn.0x96 (8|M0)          r2.0<1>:ud    r8.0<1;0>:ud      r29.0<1;0>:ud     r122.0<1>:ud     {I@1} // s0^s1^s2
(~f0.1) sel (8|M0)               r95.0<1>:f    r2.0<1;1,0>:f     qnan(0x0):f               {I@1}
L37912:
        join (8|M0)                          L37928                                
L37928:
        add (8|M0)               r2.0<1>:d     r120.0<1;1,0>:d   -2:w               {Compacted,F@1}
(W)     mov (1|M0)               r3.0<1>:hf    -qnan(0x1F8):hf                             
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r2.0<1;1,0>:ud    0x1C:uw              {I@1}
        add (8|M0)               r105.0<1>:d   r120.0<1;1,0>:d   6:w               {Compacted}
(f0.1)  sel (8|M0)               r7.0<1>:d     r3.0<0;1,0>:w     -36:w               {F@1}
(~f0.0) sel (8|M0)               r110.0<1>:d   r7.0<1;1,0>:d     0:w               {I@1}
(f0.0)  goto (8|M0)                          L38088                  L38088                
L38024:
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r105.0<1;1,0>:ud  0x24:uw             
(~f1.0) mov (8|M0)               r97.0<1>:f    r6.1<0;1,0>:f                   
(f1.0)  mov (8|M0)               r97.0<1>:f    r6.2<0;1,0>:f                   
        goto (8|M0)                          L38088                  L38112                
L38088:
        join (8|M0)                          L38112                                
L38104:
        mov (8|M0)               r97.0<1>:f    r34.3<0;1,0>:f                   {Compacted}
L38112:
        join (8|M0)                          L38128                                
L38128:
        and (8|M0)    (eq)f1.1   r8.0<1>:d     r117.0<1;1,0>:d   2139095040:d              
        add3 (8|M0)              acc0.0<1>:d   r110.0<1;0>:d     r120.0<1;0>:d     6:w               {I@7}
(W)     mov (1|M0)               r3.0<1>:f     0x4F800000:f                               {Compacted}
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   1:w              
(f1.1)  sel (8|M0)               r9.0<1>:f     r3.0<0;1,0>:f     1.0:f               {F@1}
        cmp (8|M0)    (eq)f1.0   null<1>:d     r8.0<1;1,0>:d     0:w               {I@3}
        and (8|M0)    (eq)f1.1   null<1>:d     r117.0<1;1,0>:d   8388607:d               {F@1}
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r8.0<1;1,0>:ud    0x64000000:ud             
        mov (8|M0)               r7.0<1>:f     r2.0<1;1,0>:ud                   {Compacted,I@4}
(W)     mov (1|M0)               r2.0<1>:hf    0x1:hf                             
(f1.0)  sel (8|M0)               r11.0<1>:uw   r2.0<0;1,0>:uw    0x0:uw              {F@1}
(f1.1)  sel (8|M0)               r12.0<1>:uw   r2.0<0;1,0>:uw    0x0:uw             
(f0.1)  mov (8|M0)               r9.0<1>:f     0x2F800000:f                              
        or (8|M0)     (ne)f1.0   null<1>:uw    r11.0<1;1,0>:uw   r12.0<1;1,0>:uw  {I@1}
        mul (8|M0)               r10.0<1>:f    r117.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted,F@1}
        math.inv (8|M0)          r10.0<1>:f    r10.0<1;1,0>:f                   {@1,$6}
(W)     not (1|M0)               f1.1<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc0.0<1>:f   r10.0<1;1,0>:f    r7.0<1;1,0>:f    {Compacted,$6.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted}
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     r7.0<1;1,0>:f     r117.0<1;1,0>:f  {I@1}
(~f1.1) sel (8|M0)               r20.0<1>:f    acc0.0<1;1,0>:f   1.0:f              
        mul (8|M0)               acc0.0<1>:f   r20.0<1;1,0>:f    4097.0:f               {F@1}
        add (8|M0)               acc1.0<1>:f   r20.0<1;1,0>:f    -acc0.0<1;1,0>:f
        add (8|M0)               r54.0<1>:f    acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mul (8|M0)               r35.0<1>:f    r54.0<1;1,0>:f    0x41136000:f               {F@1}
        add (8|M0)               r75.0<1>:f    r20.0<1;1,0>:f    -r54.0<1;1,0>:f  {Compacted}
        mov (8|M0)               r8.0<1>:f     (abs)r35.0<1;1,0>:f              {Compacted,F@2}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r8.0<1;1,0>:ud    0x42819F00:ud              {F@1}
(~f1.0) cmp (8|M0)    (gt)f1.0   null<1>:ud    r20.0<1;1,0>:ud   0x7F7FFFFF:ud             
(f1.0)  goto (8|M0)                          L38880                  L38880                
L38544:
        mul (8|M0)               acc0.0<1>:f   r35.0<1;1,0>:f    1.442695e+00:f              
        mul (8|M0)               r2.0<1>:f     r75.0<1;1,0>:f    0xBA1C8896:f              
        add (8|M0)               r9.0<1>:f     acc0.0<1;1,0>:f   0x4B400000:f               {Compacted}
        mul (8|M0)               acc0.0<1>:f   r75.0<1;1,0>:f    0x41136000:f              
        add (8|M0)               acc2.0<1>:f   r9.0<1;1,0>:f     0xCB400000:f               {Compacted,F@2}
        mul (8|M0)               acc3.0<1>:f   r54.0<1;1,0>:f    0xBA1C8896:f              
        mul (8|M0)               acc1.0<1>:f   acc2.0<1;1,0>:f   0x3F317200:f              
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted}
        mul (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   0x35BFBE8E:f              
        add (8|M0)               acc1.0<1>:f   r35.0<1;1,0>:f    -acc1.0<1;1,0>:f
        add (8|M0)               acc0.0<1>:f   acc3.0<1;1,0>:f   acc0.0<1;1,0>:f 
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   -acc2.0<1;1,0>:f
        shl (8|M0)               r11.0<1>:d    r9.0<1;1,0>:d     23:w               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   0x3C07D9FE:f              
        add (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   0x3D2B8392:f              
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   0x3E2AACAC:f              
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   0x3EFFFF34:f              
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   9.999999e-01:f              
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r8.0<1>:f     acc0.0<1;1,0>:f   1.0:f               {Compacted,I@4}
        add (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    r8.0<1;1,0>:d    {Compacted,A@1}
        goto (8|M0)                          L38880                  L40264                
L38880:
        join (8|M0)                          L40264                                
L38896:
        shr (8|M0)               r24.0<1>:ud   r20.0<1;1,0>:ud   23:w              
        and (8|M0)               r109.0<1>:d   r20.0<1;1,0>:d    8388607:d              
        bfn.0xF8 (8|M0)          r2.0<1>:ud    r20.0<1;0>:ud     r67.5<0;0>:ud     r24.0<1>:ud      {I@2} // s0&s1|s2
        cmp (8|M0)    (eq)f1.1   null<1>:d     r2.0<1;1,0>:d     0:w               {I@1}
(f1.1)  goto (8|M0)                          L40240                  L40240                
L38976:
        cmp (8|M0)    (ne)f0.1   null<1>:d     r24.0<1;1,0>:d    255:w              
(~f0.1) cmp (8|M0)    (eq)f0.1   null<1>:d     r109.0<1;1,0>:d   0:w              
(f0.1)  goto (8|M0)                          L39056                  L39056                
L39024:
        add (8|M0)               r11.0<1>:f    r20.0<1;1,0>:f    10000.0:f              
        goto (8|M0)                          L39056                  L40264                
L39056:
        join (8|M0)                          L40240                                
L39072:
        cmp (8|M0)    (ne)f1.0   null<1>:d     r24.0<1;1,0>:d    255:w              
(f1.0)  goto (8|M0)                          L39136                  L39136                
L39104:
        mul (8|M0)               r11.0<1>:f    r20.0<1;1,0>:f    1e+08:f              
        goto (8|M0)                          L39136                  L40264                
L39136:
        join (8|M0)                          L40240                                
L39152:
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r20.0<1;1,0>:ud   0x43800000:ud             
(~f0.1) goto (8|M0)                          L40200                  L40200                
L39184:
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r20.0<1;1,0>:ud   0x1F7FFFFF:ud             
(~f1.1) goto (8|M0)                          L40160                  L40160                
L39216:
        mul (8|M0)               acc0.0<1>:f   r54.0<1;1,0>:f    0x4154A000:f              
        mul (8|M0)               acc1.0<1>:f   r75.0<1;1,0>:f    0xBAB10000:f              
        mul (8|M0)               acc2.0<1>:f   r54.0<1;1,0>:f    0xBAB10000:f              
        mul (8|M0)               acc3.0<1>:f   r75.0<1;1,0>:f    0x4154A000:f              
        add (8|M0)               r11.0<1>:f    acc0.0<1;1,0>:f   98304.0:f               {Compacted}
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   acc2.0<1;1,0>:f 
(W)     mov (1|M0)               a0.0<1>:ud    r6.0<0;1,0>:d                    {A@1}
        add (8|M0)               acc1.0<1>:f   acc3.0<1;1,0>:f   acc1.0<1;1,0>:f 
        shl (8|M0)               r7.0<1>:d     r11.0<1;1,0>:d    3:w               {Compacted,F@3}
        mul (8|M0)               acc2.0<1>:f   r20.0<1;1,0>:f    2.823814e-07:f              
        and (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     1016:w               {Compacted,I@1}
        add (8|M0)               acc3.0<1>:f   r11.0<1;1,0>:f    -98304.0:f               {Compacted}
        add (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     420:w               {Compacted,I@1}
        add (8|M0)               acc1.0<1>:f   acc2.0<1;1,0>:f   acc1.0<1;1,0>:f 
        sync.nop                             null                             {Compacted,I@1}
        send.ugm (8|M0)          r101     r7      null:0  a0.0        0x22201500           {ExBSO,$7} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -acc3.0<1;1,0>:f
        shl (8|M0)               r13.0<1>:d    r11.0<1;1,0>:d    10:w               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        asr (8|M0)               r37.0<1>:d    r13.0<1;1,0>:d    17:w               {Compacted,I@1}
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   5.550411e-02:f              
        add (8|M0)               r14.0<1>:f    acc1.0<1;1,0>:f   2.402265e-01:f              
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted,F@1}
        add (8|M0)               r14.0<1>:f    acc1.0<1;1,0>:f   6.931472e-01:f              
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted,F@1}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r101.0<1;1,0>:f  {Compacted,$7.dst}
        add (8|M0)               r76.0<1>:f    acc0.0<1;1,0>:f   r102.0<1;1,0>:f  {Compacted}
        add (8|M0)               r14.0<1>:f    r101.0<1;1,0>:f   r76.0<1;1,0>:f   {Compacted,F@1}
        shr (8|M0)               r2.0<1>:ud    r14.0<1;1,0>:ud   23:w               {F@1}
        and (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     255:w               {Compacted,I@1}
        add (8|M0)               r52.0<1>:d    acc0.0<1;1,0>:d   r37.0<1;1,0>:d  
        cmp (8|M0)    (lt)f1.0   null<1>:d     r52.0<1;1,0>:d    255:w               {I@1}
(~f1.0) goto (8|M0)                          L40120                  L40120                
L39632:
        cmp (8|M0)    (gt)f0.1   null<1>:d     r52.0<1;1,0>:d    0:w              
(f0.1)  goto (8|M0)                          L40064                  L40064                
L39664:
        cmp (8|M0)    (gt)f1.1   null<1>:d     r52.0<1;1,0>:d    -10:w              
(f1.1)  goto (8|M0)                          L39848                  L39848                
L39696:
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r52.0<1;1,0>:ud   0xFFFFFFDF:ud             
(~f1.0) goto (8|M0)                          L39808                  L39808                
L39728:
        shl (8|M0)               r2.0<1>:d     r37.0<1;1,0>:d    23:w               {Compacted}
        add (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     1602224128:d               {I@1}
        and (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2139095040:d              
        mul (8|M0)               acc0.0<1>:f   r14.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted,I@1}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   5.421011e-20:f               {Compacted}
        add (8|M0)               r11.0<1>:f    acc0.0<1;1,0>:f   0.0:f               {Compacted}
        goto (8|M0)                          L39808                  L40264                
L39808:
        join (8|M0)                          L39848                                
L39824:
        mov (8|M0)               r11.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L39848                  L40264                
L39848:
        join (8|M0)                          L40064                                
L39864:
        mul (8|M0)               acc0.0<1>:f   r14.0<1;1,0>:f    4097.0:f              
        shl (8|M0)               r8.0<1>:d     r37.0<1;1,0>:d    23:w               {Compacted}
        add (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   -r14.0<1;1,0>:f  {Compacted}
        add (8|M0)               acc2.0<1>:d   r8.0<1;1,0>:d     1602224128:d               {I@1}
        add (8|M0)               r10.0<1>:f    r101.0<1;1,0>:f   -r14.0<1;1,0>:f  {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -acc1.0<1;1,0>:f
        and (8|M0)               r8.0<1>:d     acc2.0<1;1,0>:d   2139095040:d              
        add (8|M0)               acc1.0<1>:f   r76.0<1;1,0>:f    r10.0<1;1,0>:f   {Compacted,F@2}
        mul (8|M0)               acc2.0<1>:f   acc0.0<1;1,0>:f   r8.0<1;1,0>:f    {Compacted,I@1}
        add (8|M0)               acc0.0<1>:f   r14.0<1;1,0>:f    -acc0.0<1;1,0>:f
        mul (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   5.421011e-20:f               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r8.0<1;1,0>:f    {Compacted}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   5.421011e-20:f               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc2.0<1;1,0>:f   acc0.0<1;1,0>:f 
        add (8|M0)               r11.0<1>:f    acc0.0<1;1,0>:f   0.0:f               {Compacted}
        goto (8|M0)                          L40064                  L40264                
L40064:
        join (8|M0)                          L40120                                
L40080:
        shl (8|M0)               r8.0<1>:d     r52.0<1;1,0>:d    23:w               {Compacted,F@4}
        bfn.0xEA (8|M0)          r11.0<1>:ud   r8.0<1;0>:ud      r14.0<1;0>:ud     r31.4<0>:ud      {A@1} // s0|s1&s2
        goto (8|M0)                          L40120                  L40264                
L40120:
        join (8|M0)                          L40160                                
L40136:
        mov (8|M0)               r11.0<1>:f    inf:f                               {Compacted,I@3}
        goto (8|M0)                          L40160                  L40264                
L40160:
        join (8|M0)                          L40200                                
L40176:
        mov (8|M0)               r11.0<1>:f    1.0:f                               {Compacted}
        goto (8|M0)                          L40200                  L40264                
L40200:
        join (8|M0)                          L40240                                
L40216:
        mov (8|M0)               r11.0<1>:f    inf:f                               {Compacted}
        goto (8|M0)                          L40240                  L40264                
L40240:
        join (8|M0)                          L40264                                
L40256:
        mov (8|M0)               r11.0<1>:f    1.0:f                               {Compacted}
L40264:
        join (8|M0)                          L40280                                
L40280:
        and (8|M0)    (eq)f1.0   r2.0<1>:d     r11.0<1;1,0>:d    2139095040:d               {F@1}
(W)     mov (1|M0)               r3.0<1>:f     0x4F800000:f                               {Compacted}
(W)     mov (1|M0)               r4.0<1>:hf    0x1:hf                             
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r2.0<1;1,0>:ud    0x64000000:ud              {I@1}
(f1.0)  sel (8|M0)               r7.0<1>:f     r3.0<0;1,0>:f     1.0:f               {F@2}
        and (8|M0)    (eq)f1.0   null<1>:d     r11.0<1;1,0>:d    8388607:d               {F@1}
(f0.1)  mov (8|M0)               r7.0<1>:f     0x2F800000:f                              
        cmp (8|M0)    (eq)f0.1   null<1>:d     r2.0<1;1,0>:d     0:w               {F@1}
(f1.0)  sel (8|M0)               r10.0<1>:uw   r4.0<0;1,0>:uw    0x0:uw             
        mul (8|M0)               r8.0<1>:f     r11.0<1;1,0>:f    r7.0<1;1,0>:f    {Compacted}
(f0.1)  sel (8|M0)               r9.0<1>:uw    r4.0<0;1,0>:uw    0x0:uw             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r8.0<1>:f     r8.0<1;1,0>:f                    {$8}
        or (8|M0)     (ne)f0.1   null<1>:uw    r9.0<1;1,0>:uw    r10.0<1;1,0>:uw  {I@1}
        mul (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     r97.0<1;1,0>:f   {Compacted,$8.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
(W)     not (1|M0)               f1.1<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     r97.0<1;1,0>:f    r11.0<1;1,0>:f   {I@1}
(~f1.1) sel (8|M0)               r114.0<1>:f   acc0.0<1;1,0>:f   1.0:f              
        cmp (8|M0)    (gt)f1.1   null<1>:f     (abs)r114.0<1;1,0>:f  10000.0:f           {F@1}
        mov (8|M0)               r123.0<1>:f   (abs)r114.0<1;1,0>:f             {Compacted}
(f1.1)  goto (8|M0)                          L40960                  L40960                
L40576:
        add (8|M0)               acc0.0<1>:f   r114.0<1;1,0>:f   0x3FC90FDB:f              
        mad (8|M0)               r13.0<1>:f    r31.5<0;0>:f      (abs)r114.0<1;0>:f  r31.6<0>:f    
        mad (8|M0)               r8.0<1>:f     r31.5<0;0>:f      acc0.0<1;0>:f     r31.6<0>:f      
        shl (8|M0)               r11.0<1>:d    r13.0<1;1,0>:d    31:w               {Compacted,F@2}
        shl (8|M0)               r7.0<1>:d     r8.0<1;1,0>:d     31:w               {Compacted,F@1}
        add (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     0xCB400000:f               {Compacted}
        add (8|M0)               acc1.0<1>:f   r13.0<1;1,0>:f    0xCB400000:f               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -0.5:f               {Compacted}
        mad (8|M0)               acc2.0<1>:f   (abs)r114.0<1;0>:f  acc1.0<1;0>:f   r31.7<0>:f      
        mad (8|M0)               acc3.0<1>:f   r114.0<1;0>:f     acc0.0<1;0>:f     r31.7<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     acc0.0<1;0>:f     r33.0<0>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     acc0.0<1;0>:f     r33.1<0>:f      
        mad (8|M0)               r9.0<1>:f     acc3.0<1;0>:f     acc0.0<1;0>:f     r33.2<0>:f      
        mad (8|M0)               acc0.0<1>:f   acc2.0<1;0>:f     acc1.0<1;0>:f     r33.0<0>:f      
        mul (8|M0)               r12.0<1>:f    r9.0<1;1,0>:f     r9.0<1;1,0>:f    {Compacted,F@2}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r33.1<0>:f      
        mad (8|M0)               acc2.0<1>:f   r33.3<0;0>:f      r12.0<1;0>:f      r33.4<0>:f       {F@2}
        mad (8|M0)               r8.0<1>:f     acc0.0<1;0>:f     acc1.0<1;0>:f     r33.2<0>:f       {I@1}
        mad (8|M0)               acc0.0<1>:f   r33.5<0;0>:f      acc2.0<1;0>:f     r12.0<1>:f       {Compacted}
        mul (8|M0)               r16.0<1>:f    r8.0<1;1,0>:f     r8.0<1;1,0>:f    {Compacted,F@2}
        mad (8|M0)               acc0.0<1>:f   r33.6<0;0>:f      acc0.0<1;0>:f     r12.0<1>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   r33.3<0;0>:f      r16.0<1;0>:f      r33.4<0>:f       {F@2}
        xor (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     r9.0<1;1,0>:d    {Compacted}
        mul (8|M0)               acc0.0<1>:f   r12.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   r33.5<0;0>:f      acc1.0<1;0>:f     r16.0<1>:f       {Compacted}
        mad (8|M0)               r100.0<1>:f   r7.0<1;0>:f       acc0.0<1;0>:f     r7.0<1>:f        {Compacted,I@1}
        mad (8|M0)               acc0.0<1>:f   r33.6<0;0>:f      acc1.0<1;0>:f     r16.0<1>:f       {Compacted}
        xor (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    r8.0<1;1,0>:d    {Compacted}
        mul (8|M0)               acc0.0<1>:f   r16.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (8|M0)               r9.0<1>:f     r11.0<1;0>:f      acc0.0<1;0>:f     r11.0<1>:f       {Compacted,I@1}
        bfn.0x78 (8|M0)          r99.0<1>:ud   r114.0<1;0>:ud    r67.6<0;0>:ud     r9.0<1>:ud       {F@1} // (~s0|~s1)^~s2
        goto (8|M0)                          L40960                  L43984                
L40960:
        join (8|M0)                          L43984                                
L40976:
        bfn.0xF8 (8|M0)          r2.0<1>:ud    r123.0<1;0>:ud    r67.5<0;0>:ud     r33.7<0>:ud      // s0&s1|s2
        shr (8|M0)               r8.0<1>:ud    r123.0<1;1,0>:ud  23:w              
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x63AB:uw              {I@2}
        mach (8|M0)              r7.0<1>:d     r2.0<1;1,0>:d     -28220501:d              
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x63AB:uw             
        mach (8|M0)              r9.0<1>:d     r2.0<1;1,0>:ud    0xFE5163AB:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x9041:uw             
        mach (8|M0)              r10.0<1>:d    r2.0<1;1,0>:d     1011060801:d              
(W)     mov (1|M0)               r3.0<1>:hf    -qnan(0x1E0):hf                             
        addc (8|M0)              r11.0<1>:ud   r10.0<1;1,0>:ud   r9.0<1;1,0>:ud   {AccWrEn,Compacted,I@1}
(W)     mov (1|M0)               r4.0<1>:f     0.5:f                               {Compacted}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x9041:uw             
        mach (8|M0)              r13.0<1>:d    r2.0<1;1,0>:ud    0x3C439041:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x9599:uw             
        add (8|M0)               r14.0<1>:d    r13.0<1;1,0>:d    r12.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r15.0<1>:d    r2.0<1;1,0>:d     -614296167:d              
        addc (8|M0)              r16.0<1>:ud   r14.0<1;1,0>:ud   r15.0<1;1,0>:ud  {AccWrEn,Compacted,I@1}
        mov (8|M0)               r17.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x9599:uw             
        mach (8|M0)              r18.0<1>:d    r2.0<1;1,0>:ud    0xDB629599:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0xDDC0:uw             
        add (8|M0)               r19.0<1>:d    r18.0<1;1,0>:d    r17.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r9.0<1>:d     r2.0<1;1,0>:d     -181084736:d              
        add (8|M0)               r17.0<1>:d    -r8.0<1;1,0>:d    24:w               {Compacted}
        addc (8|M0)              r20.0<1>:ud   r19.0<1;1,0>:ud   r9.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        and (8|M0)               r17.0<1>:d    r17.0<1;1,0>:d    31:w               {Compacted,I@2}
        mov (8|M0)               r21.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0xDDC0:uw             
        mach (8|M0)              r10.0<1>:d    r2.0<1;1,0>:ud    0xF534DDC0:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x57D1:uw             
        add (8|M0)               r13.0<1>:d    r10.0<1;1,0>:d    r21.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r14.0<1>:d    r2.0<1;1,0>:d     -64530479:d              
        addc (8|M0)              r22.0<1>:ud   r13.0<1;1,0>:ud   r14.0<1;1,0>:ud  {AccWrEn,Compacted,I@1}
        mov (8|M0)               r23.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x57D1:uw             
        mach (8|M0)              r15.0<1>:d    r2.0<1;1,0>:ud    0xFC2757D1:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x1529:uw             
        add (8|M0)               r18.0<1>:d    r15.0<1;1,0>:d    r23.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r9.0<1>:d     r2.0<1;1,0>:d     1313084713:d              
        addc (8|M0)              r24.0<1>:ud   r18.0<1;1,0>:ud   r9.0<1;1,0>:ud   {AccWrEn,Compacted,I@1}
        add (8|M0)               r9.0<1>:d     r8.0<1;1,0>:d     -120:w               {Compacted}
        mov (8|M0)               r25.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x1529:uw             
        mach (8|M0)              r10.0<1>:d    r2.0<1;1,0>:ud    0x4E441529:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x836E:uw             
        add (8|M0)               r19.0<1>:d    r10.0<1;1,0>:d    r25.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r13.0<1>:d    r2.0<1;1,0>:d     -1560706194:d              
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r9.0<1;1,0>:ud    0x1F:uw             
        addc (8|M0)              r26.0<1>:ud   r19.0<1;1,0>:ud   r13.0<1;1,0>:ud  {AccWrEn,Compacted,I@2}
        mov (8|M0)               r27.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x836E:uw             
        mach (8|M0)              r14.0<1>:d    r2.0<1;1,0>:ud    0xA2F9836E:ud              {AccWrEn}
(f1.1)  sel (8|M0)               r2.0<1>:d     r3.0<0;1,0>:w     0:w               {F@2}
(f1.1)  sel (8|M0)               r18.0<1>:d    r24.0<1;1,0>:d    r26.0<1;1,0>:d   {I@5}
        add3 (8|M0)              r32.0<1>:d    r2.0<1;0>:d       r8.0<1;0>:d       -120:w               {I@2}
(f1.1)  sel (8|M0)               r10.0<1>:d    r22.0<1;1,0>:d    r24.0<1;1,0>:d  
(f1.1)  sel (8|M0)               r28.0<1>:d    r20.0<1;1,0>:d    r22.0<1;1,0>:d  
(f1.1)  sel (8|M0)               r29.0<1>:d    r16.0<1;1,0>:d    r20.0<1;1,0>:d  
(f1.1)  sel (8|M0)               r13.0<1>:d    r11.0<1;1,0>:d    r16.0<1;1,0>:d  
(f1.1)  sel (8|M0)               r19.0<1>:d    r7.0<1;1,0>:d     r11.0<1;1,0>:d  
        add (8|M0)               r15.0<1>:d    r14.0<1;1,0>:d    r27.0<1;1,0>:d   {Compacted}
(f1.1)  mov (8|M0)               r15.0<1>:f    r26.0<1;1,0>:f                   {I@1}
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r32.0<1;1,0>:ud   0x1F:uw              {F@1}
        and (8|M0)               r20.0<1>:d    r9.0<1;1,0>:d     31:w               {Compacted}
(f1.1)  sel (8|M0)               acc2.0<1>:d   r3.0<0;1,0>:w     0:w              
(f1.1)  mov (8|M0)               r15.0<1>:f    r18.0<1;1,0>:f                  
        add3 (8|M0)              r7.0<1>:d     acc2.0<1;0>:d     r2.0<1;0>:d       r9.0<1>:d       
(~f1.1) mov (8|M0)               r19.0<1>:f    r13.0<1;1,0>:f                  
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r7.0<1;1,0>:ud    0x1F:uw              {I@1}
(f1.1)  mov (8|M0)               r18.0<1>:f    r10.0<1;1,0>:f                  
(f1.1)  mov (8|M0)               r10.0<1>:f    r28.0<1;1,0>:f                  
(f1.1)  mov (8|M0)               r28.0<1>:f    r29.0<1;1,0>:f                  
(f0.1)  sel (8|M0)               r16.0<1>:d    r3.0<0;1,0>:w     0:w              
(f1.1)  mov (8|M0)               r29.0<1>:f    r13.0<1;1,0>:f                  
        add3 (8|M0)              r16.0<1>:d    r16.0<1;0>:d      acc2.0<1;0>:d     r32.0<1>:d       {I@1}
(f0.1)  mov (8|M0)               r15.0<1>:f    r18.0<1;1,0>:f                   {F@4}
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r16.0<1;1,0>:ud   0x1F:uw              {A@1}
(f0.1)  mov (8|M0)               r18.0<1>:f    r10.0<1;1,0>:f                  
(f0.1)  mov (8|M0)               r10.0<1>:f    r28.0<1;1,0>:f                  
(f0.1)  mov (8|M0)               r28.0<1>:f    r29.0<1;1,0>:f                  
(f1.1)  sel (8|M0)               r11.0<1>:d    r18.0<1;1,0>:d    r15.0<1;1,0>:d   {F@3}
(f1.1)  sel (8|M0)               r12.0<1>:d    r10.0<1;1,0>:d    r18.0<1;1,0>:d   {F@2}
(f1.1)  sel (8|M0)               r13.0<1>:d    r3.0<0;1,0>:w     0:w              
        shl (8|M0)               r21.0<1>:d    r11.0<1;1,0>:d    r20.0<1;1,0>:d   {Compacted,I@3}
        shr (8|M0)               r22.0<1>:ud   r12.0<1;1,0>:ud   r17.0<1;1,0>:d   {I@3}
        cmp (8|M0)    (eq)f1.0   null<1>:d     r13.0<1;1,0>:d    -r16.0<1;1,0>:d  {I@3}
        or (8|M0)                r21.0<1>:d    r21.0<1;1,0>:d    r22.0<1;1,0>:d   {Compacted,I@2}
(~f0.1) mov (8|M0)               r19.0<1>:f    r29.0<1;1,0>:f                  
(f1.1)  sel (8|M0)               r2.0<1>:d     r28.0<1;1,0>:d    r10.0<1;1,0>:d   {F@2}
(f1.0)  sel (8|M0)               r8.0<1>:d     r11.0<1;1,0>:d    r21.0<1;1,0>:d   {I@2}
        shl (8|M0)               r14.0<1>:d    r12.0<1;1,0>:d    r20.0<1;1,0>:d   {Compacted}
(f1.1)  sel (8|M0)               r7.0<1>:d     r19.0<1;1,0>:d    r28.0<1;1,0>:d   {F@1}
        shr (8|M0)               r15.0<1>:ud   r2.0<1;1,0>:ud    r17.0<1;1,0>:d   {I@4}
        shr (8|M0)               r9.0<1>:ud    r8.0<1;1,0>:ud    29:w               {I@4}
        shr (8|M0)               r17.0<1>:ud   r7.0<1;1,0>:ud    r17.0<1;1,0>:d   {I@3}
        or (8|M0)                r14.0<1>:d    r14.0<1;1,0>:d    r15.0<1;1,0>:d   {Compacted,I@3}
        and (8|M0)               r7.0<1>:d     r9.0<1;1,0>:d     1:w               {Compacted,I@3}
(f1.0)  mov (8|M0)               r14.0<1>:f    r12.0<1;1,0>:f                   {I@2}
        shl (8|M0)               r10.0<1>:d    r8.0<1;1,0>:d     2:w               {Compacted}
        mov (8|M0)               r24.0<1>:d    -r7.0<1;1,0>:d                   {I@2}
        shr (8|M0)               acc2.0<1>:ud  r14.0<1;1,0>:ud   30:w               {F@1}
        shl (8|M0)               r20.0<1>:d    r2.0<1;1,0>:d     r20.0<1;1,0>:d   {Compacted}
        bfn.0x1E (8|M0)          r21.0<1>:ud   r10.0<1;0>:ud     acc2.0<1;0>:ud    r24.0<1>:ud      {I@3} // (s0|s1)^s2
        or (8|M0)                r20.0<1>:d    r20.0<1;1,0>:d    r17.0<1;1,0>:d   {Compacted,I@2}
(f1.0)  mov (8|M0)               r20.0<1>:f    r2.0<1;1,0>:f                    {I@1}
        lzd (8|M0)               r2.0<1>:ud    r21.0<1;1,0>:ud                  {F@1}
        shl (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted}
        shr (8|M0)               acc2.0<1>:ud  r20.0<1;1,0>:ud   30:w              
        add (8|M0)               r12.0<1>:d    r2.0<1;1,0>:d     1:w               {Compacted,I@3}
        shl (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    2:w               {Compacted}
        bfn.0x78 (8|M0)          r13.0<1>:ud   r2.0<1;0>:ud      r34.0<0;0>:ud     r34.0<0>:ud      // (~s0|~s1)^~s2
        bfn.0x1E (8|M0)          r11.0<1>:ud   r14.0<1;0>:ud     acc2.0<1;0>:ud    r24.0<1>:ud      {I@5} // (s0|s1)^s2
        and (8|M0)               acc2.0<1>:d   r12.0<1;1,0>:d    31:w               {Compacted,I@4}
        xor (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    r24.0<1;1,0>:d   {Compacted,I@4}
        shr (8|M0)               r16.0<1>:ud   r11.0<1;1,0>:ud   r13.0<1;1,0>:d   {I@3}
        shl (8|M0)               r21.0<1>:d    r21.0<1;1,0>:d    acc2.0<1;1,0>:d 
        shl (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    acc2.0<1;1,0>:d 
        shr (8|M0)               r20.0<1>:ud   r20.0<1;1,0>:ud   r13.0<1;1,0>:d   {I@4}
        shl (8|M0)               r15.0<1>:d    r9.0<1;1,0>:d     31:w               {Compacted}
        or (8|M0)                r21.0<1>:d    r21.0<1;1,0>:d    r16.0<1;1,0>:d   {Compacted,I@4}
        or (8|M0)                r9.0<1>:d     r11.0<1;1,0>:d    r20.0<1;1,0>:d   {Compacted,I@3}
        shr (8|M0)               r22.0<1>:ud   r21.0<1;1,0>:ud   9:w               {I@2}
        shl (8|M0)               r21.0<1>:d    r21.0<1;1,0>:d    23:w               {Compacted}
        shr (8|M0)               r14.0<1>:ud   r9.0<1;1,0>:ud    9:w               {I@3}
        shl (8|M0)               r10.0<1>:d    r2.0<1;1,0>:d     23:w               {Compacted}
        or (8|M0)                r21.0<1>:d    r21.0<1;1,0>:d    r14.0<1;1,0>:d   {Compacted,I@2}
        add (8|M0)               acc2.0<1>:d   r22.0<1;1,0>:d    -r10.0<1;1,0>:d  {I@2}
        lzd (8|M0)               r16.0<1>:ud   r21.0<1;1,0>:ud                  {I@2}
        add3 (8|M0)              r17.0<1>:d    acc2.0<1;0>:d     r15.0<1;0>:d      r4.0<0>:d       
        add (8|M0)               acc2.0<1>:d   r16.0<1;1,0>:d    1:w               {Compacted,I@2}
        bfn.0x78 (8|M0)          r11.0<1>:ud   r16.0<1;0>:ud     r34.0<0;0>:ud     r34.0<0>:ud      // (~s0|~s1)^~s2
        and (8|M0)               acc2.0<1>:d   acc2.0<1;1,0>:d   31:w              
        shr (8|M0)               r11.0<1>:ud   r9.0<1;1,0>:ud    r11.0<1;1,0>:d   {I@2}
        shl (8|M0)               r21.0<1>:d    r21.0<1;1,0>:d    acc2.0<1;1,0>:d 
        add3 (8|M0)              r10.0<1>:d    r2.0<1;0>:d       r16.0<1;0>:d      1:w              
        or (8|M0)                r21.0<1>:d    r21.0<1;1,0>:d    r11.0<1;1,0>:d   {Compacted,I@2}
(W)     mov (1|M0)               r4.0<1>:f     -4.056482e+31:f                               {Compacted}
        mul (8|M0)               acc2.0<1>:f   r17.0<1;1,0>:f    0x3FC90FDA:f              
        shl (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    23:w               {Compacted,I@2}
        shr (8|M0)               r21.0<1>:ud   r21.0<1;1,0>:ud   9:w               {I@2}
(W)     mov (1|M0)               r13.0<1>:f    1.0:f                               {Compacted}
        mad (8|M0)               acc3.0<1>:f   -acc2.0<1;0>:f    r17.0<1;0>:f      r34.2<0>:f      
        add3 (8|M0)              r21.0<1>:d    r21.0<1;0>:d      -r10.0<1;0>:d     r4.0<0>:d        {A@1}
        shr (8|M0)               r2.0<1>:ud    r8.0<1;1,0>:ud    30:w              
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r17.0<1;0>:f      r34.1<0>:f       {Compacted}
        add3 (8|M0)              r20.0<1>:d    r21.0<1;0>:d      r15.0<1;0>:d      r13.0<0>:d       {A@2}
        add (8|M0)               r79.0<1>:d    r7.0<1;1,0>:d     r2.0<1;1,0>:d    {Compacted,I@2}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r20.0<1;0>:f      r34.2<0>:f       {Compacted,I@2}
        and (8|M0)    (eq)f1.1   null<1>:d     r79.0<1;1,0>:d    1:w               {I@1}
        add (8|M0)               r29.0<1>:f    acc2.0<1;1,0>:f   acc3.0<1;1,0>:f 
        add (8|M0)               acc2.0<1>:f   r29.0<1;1,0>:f    -acc2.0<1;1,0>:f {F@1}
        mul (8|M0)               r118.0<1>:f   r29.0<1;1,0>:f    r29.0<1;1,0>:f   {Compacted}
        add (8|M0)               r40.0<1>:f    acc3.0<1;1,0>:f   -acc2.0<1;1,0>:f
(f1.1)  goto (8|M0)                          L43184                  L43184                
L43048:
        mad (8|M0)               acc0.0<1>:f   r67.7<0;0>:f      r118.0<1;0>:f     r30.0<0>:f       {Compacted,F@2}
        mul (8|M0)               acc1.0<1>:f   r29.0<1;1,0>:f    r118.0<1;1,0>:f  {Compacted}
        mad (8|M0)               acc0.0<1>:f   r30.1<0;0>:f      acc0.0<1;0>:f     r118.0<1>:f      {Compacted}
        mad (8|M0)               acc0.0<1>:f   r30.2<0;0>:f      acc0.0<1;0>:f     r118.0<1>:f      {Compacted}
        mad (8|M0)               r16.0<1>:f    r30.3<0;0>:f      acc0.0<1;0>:f     r118.0<1>:f      {Compacted}
        mul (8|M0)               acc0.0<1>:f   r16.0<1;1,0>:f    -acc1.0<1;1,0>:f {F@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r40.0<1;0>:f      r31.3<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   -r40.0<1;0>:f     acc0.0<1;0>:f     r118.0<1>:f     
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r30.4<0>:f      
        add (8|M0)               acc0.0<1>:f   r29.0<1;1,0>:f    -acc0.0<1;1,0>:f
        mov (8|M0)               r72.0<1>:f    -acc0.0<1;1,0>:f                 {Compacted}
        goto (8|M0)                          L43184                  L43440                
L43184:
        join (8|M0)                          L43440                                
L43200:
        mad (8|M0)               acc0.0<1>:f   r30.5<0;0>:f      r118.0<1;0>:f     r30.6<0>:f      
        mov (8|M0)               r7.0<1>:f     (abs)r29.0<1;1,0>:f              {Compacted}
        mad (8|M0)               acc0.0<1>:f   r30.7<0;0>:f      acc0.0<1;0>:f     r118.0<1>:f      {Compacted}
        add (8|M0)               r11.0<1>:d    r7.0<1;1,0>:d     -1050253722:d               {F@2}
        mad (8|M0)               acc0.0<1>:f   r31.0<0;0>:f      acc0.0<1;0>:f     r118.0<1>:f      {Compacted}
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r7.0<1;1,0>:ud    0x3F480000:ud             
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r11.0<1;1,0>:ud   0xAE6667:ud              {I@2}
        mad (8|M0)               acc0.0<1>:f   r31.1<0;0>:f      acc0.0<1;0>:f     r118.0<1>:f      {Compacted}
        add (8|M0)               r10.0<1>:d    r7.0<1;1,0>:d     -16777216:d              
        mad (8|M0)               acc0.0<1>:f   r31.2<0;0>:f      acc0.0<1;0>:f     r118.0<1>:f      {Compacted}
        mul (8|M0)               acc1.0<1>:f   r40.0<1;1,0>:f    -r29.0<1;1,0>:f  {Compacted}
(f1.0)  sel (8|M0)               r17.0<1>:f    r10.0<1;1,0>:f    0.0:f               {I@1}
        mul (8|M0)               acc0.0<1>:f   r118.0<1;1,0>:f   acc0.0<1;1,0>:f 
(f0.1)  mov (8|M0)               r17.0<1>:ud   0x3E900000:ud                              {F@2}
        mad (8|M0)               acc0.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r118.0<1>:f     
        mad (8|M0)               acc1.0<1>:f   -r17.0<1;0>:f     r118.0<1;0>:f     r31.3<0>:f       {Compacted,I@1}
        add (8|M0)               acc2.0<1>:f   -r17.0<1;1,0>:f   1.0:f               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -acc1.0<1;1,0>:f
        add (8|M0)               r72.0<1>:f    acc2.0<1;1,0>:f   acc0.0<1;1,0>:f 
L43440:
        join (8|M0)                          L43984                                
L43456:
        shl (8|M0)               r8.0<1>:d     r79.0<1;1,0>:d    30:w               {Compacted}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r123.0<1;1,0>:ud  0x7F7FFFFF:ud             
        bfn.0x78 (8|M0)          r2.0<1>:ud    r8.0<1;0>:ud      r67.6<0;0>:ud     r72.0<1>:ud      {A@1} // (~s0|~s1)^~s2
        and (8|M0)               r32.0<1>:d    r8.0<1;1,0>:d     -2147483648:d              
(~f1.0) sel (8|M0)               r100.0<1>:f   r2.0<1;1,0>:f     qnan(0x0):f               {I@2}
(f1.1)  goto (8|M0)                          L43800                  L43800                
L43544:
        mad (8|M0)               acc0.0<1>:f   r30.5<0;0>:f      r118.0<1;0>:f     r30.6<0>:f      
        mov (8|M0)               r7.0<1>:f     (abs)r29.0<1;1,0>:f              {Compacted}
        mad (8|M0)               acc0.0<1>:f   r30.7<0;0>:f      acc0.0<1;0>:f     r118.0<1>:f      {Compacted}
        add (8|M0)               r11.0<1>:d    r7.0<1;1,0>:d     -1050253722:d               {F@2}
        mad (8|M0)               acc0.0<1>:f   r31.0<0;0>:f      acc0.0<1;0>:f     r118.0<1>:f      {Compacted}
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r7.0<1;1,0>:ud    0x3F480000:ud             
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r11.0<1;1,0>:ud   0xAE6667:ud              {I@2}
        mad (8|M0)               acc0.0<1>:f   r31.1<0;0>:f      acc0.0<1;0>:f     r118.0<1>:f      {Compacted}
        add (8|M0)               r10.0<1>:d    r7.0<1;1,0>:d     -16777216:d              
        mad (8|M0)               acc0.0<1>:f   r31.2<0;0>:f      acc0.0<1;0>:f     r118.0<1>:f      {Compacted}
        mul (8|M0)               acc1.0<1>:f   r40.0<1;1,0>:f    -r29.0<1;1,0>:f  {Compacted}
(f1.1)  sel (8|M0)               r17.0<1>:f    r10.0<1;1,0>:f    0.0:f               {I@1}
        mul (8|M0)               acc0.0<1>:f   r118.0<1;1,0>:f   acc0.0<1;1,0>:f 
(f0.1)  mov (8|M0)               r17.0<1>:ud   0x3E900000:ud                              {F@2}
        mad (8|M0)               acc0.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r118.0<1>:f     
        mad (8|M0)               acc1.0<1>:f   -r17.0<1;0>:f     r118.0<1;0>:f     r31.3<0>:f       {Compacted,I@1}
        add (8|M0)               acc2.0<1>:f   -r17.0<1;1,0>:f   1.0:f               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -acc1.0<1;1,0>:f
        add (8|M0)               r54.0<1>:f    acc2.0<1;1,0>:f   acc0.0<1;1,0>:f 
        goto (8|M0)                          L43800                  L43928                
L43800:
        join (8|M0)                          L43928                                
L43816:
        mad (8|M0)               acc0.0<1>:f   r67.7<0;0>:f      r118.0<1;0>:f     r30.0<0>:f       {Compacted}
        mul (8|M0)               acc1.0<1>:f   r29.0<1;1,0>:f    r118.0<1;1,0>:f  {Compacted}
        mad (8|M0)               acc0.0<1>:f   r30.1<0;0>:f      acc0.0<1;0>:f     r118.0<1>:f      {Compacted}
        mad (8|M0)               acc0.0<1>:f   r30.2<0;0>:f      acc0.0<1;0>:f     r118.0<1>:f      {Compacted}
        mad (8|M0)               r16.0<1>:f    r30.3<0;0>:f      acc0.0<1;0>:f     r118.0<1>:f      {Compacted}
        mul (8|M0)               acc0.0<1>:f   r16.0<1;1,0>:f    -acc1.0<1;1,0>:f {F@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r40.0<1;0>:f      r31.3<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   -r40.0<1;0>:f     acc0.0<1;0>:f     r118.0<1>:f     
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r30.4<0>:f      
        add (8|M0)               r54.0<1>:f    r29.0<1;1,0>:f    -acc0.0<1;1,0>:f
L43928:
        join (8|M0)                          L43984                                
L43944:
        xor (8|M0)               r8.0<1>:d     r114.0<1;1,0>:d   r54.0<1;1,0>:d   {Compacted,F@1}
        bfn.0x96 (8|M0)          r2.0<1>:ud    r8.0<1;0>:ud      r32.0<1;0>:ud     r123.0<1>:ud     {I@1} // s0^s1^s2
(~f1.0) sel (8|M0)               r99.0<1>:f    r2.0<1;1,0>:f     qnan(0x0):f               {I@1}
L43984:
        join (8|M0)                          L44000                                
L44000:
        add (8|M0)               r2.0<1>:d     r120.0<1;1,0>:d   -1:w               {Compacted,F@1}
(W)     mov (1|M0)               r3.0<1>:hf    -qnan(0x1F8):hf                             
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r2.0<1;1,0>:ud    0x1C:uw              {I@1}
        add (8|M0)               r108.0<1>:d   r120.0<1;1,0>:d   7:w               {Compacted}
(f0.1)  sel (8|M0)               r7.0<1>:d     r3.0<0;1,0>:w     -36:w               {F@1}
(~f0.0) sel (8|M0)               r126.0<1>:d   r7.0<1;1,0>:d     0:w               {I@1}
(f0.0)  goto (8|M0)                          L44160                  L44160                
L44096:
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r108.0<1;1,0>:ud  0x24:uw             
(~f1.1) mov (8|M0)               r107.0<1>:f   r6.1<0;1,0>:f                   
(f1.1)  mov (8|M0)               r107.0<1>:f   r6.2<0;1,0>:f                   
        goto (8|M0)                          L44160                  L44184                
L44160:
        join (8|M0)                          L44184                                
L44176:
        mov (8|M0)               r107.0<1>:f   r34.3<0;1,0>:f                   {Compacted}
L44184:
        join (8|M0)                          L44200                                
L44200:
        and (8|M0)    (eq)f1.0   r8.0<1>:d     r117.0<1;1,0>:d   2139095040:d              
        add3 (8|M0)              acc0.0<1>:d   r126.0<1;0>:d     r120.0<1;0>:d     7:w               {I@7}
(W)     mov (1|M0)               r3.0<1>:f     0x4F800000:f                               {Compacted}
        and (8|M0)    (eq)f0.0   null<1>:d     r117.0<1;1,0>:d   8388607:d              
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   1:w              
        cmp (8|M0)    (eq)f0.1   null<1>:d     r8.0<1;1,0>:d     0:w               {I@4}
(f1.0)  sel (8|M0)               r9.0<1>:f     r3.0<0;1,0>:f     1.0:f               {F@1}
        mov (8|M0)               r7.0<1>:f     r2.0<1;1,0>:ud                   {Compacted,I@2}
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r8.0<1;1,0>:ud    0x64000000:ud              {F@2}
(W)     mov (1|M0)               r2.0<1>:hf    0x1:hf                             
(f0.1)  sel (8|M0)               r11.0<1>:uw   r2.0<0;1,0>:uw    0x0:uw              {F@1}
(f0.0)  sel (8|M0)               r12.0<1>:uw   r2.0<0;1,0>:uw    0x0:uw             
(f1.0)  mov (8|M0)               r9.0<1>:f     0x2F800000:f                              
        or (8|M0)     (ne)f0.1   null<1>:uw    r11.0<1;1,0>:uw   r12.0<1;1,0>:uw  {I@1}
        mul (8|M0)               r10.0<1>:f    r117.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted,F@1}
        math.inv (8|M0)          r10.0<1>:f    r10.0<1;1,0>:f                   {@1,$9}
(W)     not (1|M0)               f1.1<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc0.0<1>:f   r10.0<1;1,0>:f    r7.0<1;1,0>:f    {Compacted,$9.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted}
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     r7.0<1;1,0>:f     r117.0<1;1,0>:f  {I@1}
(~f1.1) sel (8|M0)               r18.0<1>:f    acc0.0<1;1,0>:f   1.0:f              
        mul (8|M0)               acc0.0<1>:f   r18.0<1;1,0>:f    4097.0:f               {F@1}
        add (8|M0)               acc1.0<1>:f   r18.0<1;1,0>:f    -acc0.0<1;1,0>:f
        add (8|M0)               r51.0<1>:f    acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mul (8|M0)               r27.0<1>:f    r51.0<1;1,0>:f    0x41136000:f               {F@1}
        add (8|M0)               r73.0<1>:f    r18.0<1;1,0>:f    -r51.0<1;1,0>:f  {Compacted}
        mov (8|M0)               r8.0<1>:f     (abs)r27.0<1;1,0>:f              {Compacted,F@2}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r8.0<1;1,0>:ud    0x42819F00:ud              {F@1}
(~f1.0) cmp (8|M0)    (gt)f1.0   null<1>:ud    r18.0<1;1,0>:ud   0x7F7FFFFF:ud             
(f1.0)  goto (8|M0)                          L44952                  L44952                
L44616:
        mul (8|M0)               acc0.0<1>:f   r27.0<1;1,0>:f    1.442695e+00:f              
        mul (8|M0)               r2.0<1>:f     r73.0<1;1,0>:f    0xBA1C8896:f              
        add (8|M0)               r9.0<1>:f     acc0.0<1;1,0>:f   0x4B400000:f               {Compacted}
        mul (8|M0)               acc0.0<1>:f   r73.0<1;1,0>:f    0x41136000:f              
        add (8|M0)               acc2.0<1>:f   r9.0<1;1,0>:f     0xCB400000:f               {Compacted,F@2}
        mul (8|M0)               acc3.0<1>:f   r51.0<1;1,0>:f    0xBA1C8896:f              
        mul (8|M0)               acc1.0<1>:f   acc2.0<1;1,0>:f   0x3F317200:f              
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted}
        mul (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   0x35BFBE8E:f              
        add (8|M0)               acc1.0<1>:f   r27.0<1;1,0>:f    -acc1.0<1;1,0>:f
        add (8|M0)               acc0.0<1>:f   acc3.0<1;1,0>:f   acc0.0<1;1,0>:f 
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   -acc2.0<1;1,0>:f
        shl (8|M0)               r11.0<1>:d    r9.0<1;1,0>:d     23:w               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   0x3C07D9FE:f              
        add (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   0x3D2B8392:f              
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   0x3E2AACAC:f              
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   0x3EFFFF34:f              
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   9.999999e-01:f              
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r8.0<1>:f     acc0.0<1;1,0>:f   1.0:f               {Compacted,I@4}
        add (8|M0)               r126.0<1>:d   r11.0<1;1,0>:d    r8.0<1;1,0>:d    {Compacted,A@1}
        goto (8|M0)                          L44952                  L46336                
L44952:
        join (8|M0)                          L46336                                
L44968:
        shr (8|M0)               r17.0<1>:ud   r18.0<1;1,0>:ud   23:w              
        and (8|M0)               r104.0<1>:d   r18.0<1;1,0>:d    8388607:d              
        bfn.0xF8 (8|M0)          r2.0<1>:ud    r18.0<1;0>:ud     r67.5<0;0>:ud     r17.0<1>:ud      {I@2} // s0&s1|s2
        cmp (8|M0)    (eq)f0.1   null<1>:d     r2.0<1;1,0>:d     0:w               {I@1}
(f0.1)  goto (8|M0)                          L46312                  L46312                
L45048:
        cmp (8|M0)    (ne)f0.1   null<1>:d     r17.0<1;1,0>:d    255:w              
(~f0.1) cmp (8|M0)    (eq)f0.1   null<1>:d     r104.0<1;1,0>:d   0:w              
(f0.1)  goto (8|M0)                          L45128                  L45128                
L45096:
        add (8|M0)               r126.0<1>:f   r18.0<1;1,0>:f    10000.0:f              
        goto (8|M0)                          L45128                  L46336                
L45128:
        join (8|M0)                          L46312                                
L45144:
        cmp (8|M0)    (ne)f0.0   null<1>:d     r17.0<1;1,0>:d    255:w              
(f0.0)  goto (8|M0)                          L45208                  L45208                
L45176:
        mul (8|M0)               r126.0<1>:f   r18.0<1;1,0>:f    1e+08:f              
        goto (8|M0)                          L45208                  L46336                
L45208:
        join (8|M0)                          L46312                                
L45224:
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r18.0<1;1,0>:ud   0x43800000:ud             
(~f1.1) goto (8|M0)                          L46272                  L46272                
L45256:
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r18.0<1;1,0>:ud   0x1F7FFFFF:ud             
(~f1.0) goto (8|M0)                          L46232                  L46232                
L45288:
        mul (8|M0)               acc0.0<1>:f   r51.0<1;1,0>:f    0x4154A000:f              
        mul (8|M0)               acc1.0<1>:f   r73.0<1;1,0>:f    0xBAB10000:f              
        mul (8|M0)               acc2.0<1>:f   r51.0<1;1,0>:f    0xBAB10000:f              
        mul (8|M0)               acc3.0<1>:f   r73.0<1;1,0>:f    0x4154A000:f              
        add (8|M0)               r11.0<1>:f    acc0.0<1;1,0>:f   98304.0:f               {Compacted}
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   acc2.0<1;1,0>:f 
(W)     mov (1|M0)               a0.0<1>:ud    r6.0<0;1,0>:d                    {A@1}
        add (8|M0)               acc1.0<1>:f   acc3.0<1;1,0>:f   acc1.0<1;1,0>:f 
        shl (8|M0)               r7.0<1>:d     r11.0<1;1,0>:d    3:w               {Compacted,F@3}
        mul (8|M0)               acc2.0<1>:f   r18.0<1;1,0>:f    2.823814e-07:f              
        and (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     1016:w               {Compacted,I@1}
        add (8|M0)               acc3.0<1>:f   r11.0<1;1,0>:f    -98304.0:f               {Compacted}
        add (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     420:w               {Compacted,I@1}
        add (8|M0)               acc1.0<1>:f   acc2.0<1;1,0>:f   acc1.0<1;1,0>:f 
        sync.nop                             null                             {Compacted,I@1}
        send.ugm (8|M0)          r97      r7      null:0  a0.0        0x22201500           {ExBSO,$10} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -acc3.0<1;1,0>:f
        shl (8|M0)               r13.0<1>:d    r11.0<1;1,0>:d    10:w               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        asr (8|M0)               r32.0<1>:d    r13.0<1;1,0>:d    17:w               {Compacted,I@1}
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   5.550411e-02:f              
        add (8|M0)               r14.0<1>:f    acc1.0<1;1,0>:f   2.402265e-01:f              
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted,F@1}
        add (8|M0)               r14.0<1>:f    acc1.0<1;1,0>:f   6.931472e-01:f              
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted,F@1}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r97.0<1;1,0>:f   {Compacted,$10.dst}
        add (8|M0)               r61.0<1>:f    acc0.0<1;1,0>:f   r98.0<1;1,0>:f   {Compacted}
        add (8|M0)               r122.0<1>:f   r97.0<1;1,0>:f    r61.0<1;1,0>:f   {Compacted,F@1}
        shr (8|M0)               r2.0<1>:ud    r122.0<1;1,0>:ud  23:w               {F@1}
        and (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     255:w               {Compacted,I@1}
        add (8|M0)               r46.0<1>:d    acc0.0<1;1,0>:d   r32.0<1;1,0>:d  
        cmp (8|M0)    (lt)f0.1   null<1>:d     r46.0<1;1,0>:d    255:w               {I@1}
(~f0.1) goto (8|M0)                          L46192                  L46192                
L45704:
        cmp (8|M0)    (gt)f0.0   null<1>:d     r46.0<1;1,0>:d    0:w              
(f0.0)  goto (8|M0)                          L46136                  L46136                
L45736:
        cmp (8|M0)    (gt)f1.1   null<1>:d     r46.0<1;1,0>:d    -10:w              
(f1.1)  goto (8|M0)                          L45920                  L45920                
L45768:
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r46.0<1;1,0>:ud   0xFFFFFFDF:ud             
(~f1.0) goto (8|M0)                          L45880                  L45880                
L45800:
        shl (8|M0)               r2.0<1>:d     r32.0<1;1,0>:d    23:w               {Compacted}
        add (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     1602224128:d               {I@1}
        and (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2139095040:d              
        mul (8|M0)               acc0.0<1>:f   r122.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,I@1}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   5.421011e-20:f               {Compacted}
        add (8|M0)               r126.0<1>:f   acc0.0<1;1,0>:f   0.0:f               {Compacted}
        goto (8|M0)                          L45880                  L46336                
L45880:
        join (8|M0)                          L45920                                
L45896:
        mov (8|M0)               r126.0<1>:f   0.0:f                               {Compacted}
        goto (8|M0)                          L45920                  L46336                
L45920:
        join (8|M0)                          L46136                                
L45936:
        mul (8|M0)               acc0.0<1>:f   r122.0<1;1,0>:f   4097.0:f              
        shl (8|M0)               r7.0<1>:d     r32.0<1;1,0>:d    23:w               {Compacted}
        add (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   -r122.0<1;1,0>:f {Compacted}
        add (8|M0)               acc2.0<1>:d   r7.0<1;1,0>:d     1602224128:d               {I@1}
        add (8|M0)               r9.0<1>:f     r97.0<1;1,0>:f    -r122.0<1;1,0>:f {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -acc1.0<1;1,0>:f
        and (8|M0)               r7.0<1>:d     acc2.0<1;1,0>:d   2139095040:d              
        add (8|M0)               acc1.0<1>:f   r61.0<1;1,0>:f    r9.0<1;1,0>:f    {Compacted,F@2}
        mul (8|M0)               acc2.0<1>:f   acc0.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,I@1}
        add (8|M0)               acc0.0<1>:f   r122.0<1;1,0>:f   -acc0.0<1;1,0>:f
        mul (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   5.421011e-20:f               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   5.421011e-20:f               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc2.0<1;1,0>:f   acc0.0<1;1,0>:f 
        add (8|M0)               r126.0<1>:f   acc0.0<1;1,0>:f   0.0:f               {Compacted}
        goto (8|M0)                          L46136                  L46336                
L46136:
        join (8|M0)                          L46192                                
L46152:
        shl (8|M0)               r8.0<1>:d     r46.0<1;1,0>:d    23:w               {Compacted}
        bfn.0xEA (8|M0)          r126.0<1>:ud  r8.0<1;0>:ud      r122.0<1;0>:ud    r31.4<0>:ud      {A@1} // s0|s1&s2
        goto (8|M0)                          L46192                  L46336                
L46192:
        join (8|M0)                          L46232                                
L46208:
        mov (8|M0)               r126.0<1>:f   inf:f                               {Compacted,I@3}
        goto (8|M0)                          L46232                  L46336                
L46232:
        join (8|M0)                          L46272                                
L46248:
        mov (8|M0)               r126.0<1>:f   1.0:f                               {Compacted}
        goto (8|M0)                          L46272                  L46336                
L46272:
        join (8|M0)                          L46312                                
L46288:
        mov (8|M0)               r126.0<1>:f   inf:f                               {Compacted}
        goto (8|M0)                          L46312                  L46336                
L46312:
        join (8|M0)                          L46336                                
L46328:
        mov (8|M0)               r126.0<1>:f   1.0:f                               {Compacted}
L46336:
        join (8|M0)                          L46352                                
L46352:
        and (8|M0)    (eq)f0.1   r2.0<1>:d     r126.0<1;1,0>:d   2139095040:d               {F@1}
(W)     mov (1|M0)               r3.0<1>:f     0x4F800000:f                               {Compacted}
        and (8|M0)    (eq)f1.1   null<1>:d     r126.0<1;1,0>:d   8388607:d              
(W)     mov (1|M0)               r4.0<1>:hf    0x1:hf                             
        cmp (8|M0)    (eq)f0.0   null<1>:d     r2.0<1;1,0>:d     0:w               {Compacted,I@2}
        sync.nop                             null                             {Compacted,$1.dst}
(f0.1)  sel (8|M0)               r6.0<1>:f     r3.0<0;1,0>:f     1.0:f               {F@2}
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r2.0<1;1,0>:ud    0x64000000:ud              {F@1}
(f1.1)  sel (8|M0)               r9.0<1>:uw    r4.0<0;1,0>:uw    0x0:uw             
(f0.0)  sel (8|M0)               r8.0<1>:uw    r4.0<0;1,0>:uw    0x0:uw             
(f0.1)  mov (8|M0)               r6.0<1>:f     0x2F800000:f                              
        or (8|M0)     (ne)f0.0   null<1>:uw    r8.0<1;1,0>:uw    r9.0<1;1,0>:uw   {I@1}
        mul (8|M0)               r7.0<1>:f     r126.0<1;1,0>:f   r6.0<1;1,0>:f    {Compacted,F@1}
        math.inv (8|M0)          r7.0<1>:f     r7.0<1;1,0>:f                    {@1,$11}
(W)     not (1|M0)               f0.0<1>:uw    f0.0<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc0.0<1>:f   r7.0<1;1,0>:f     r107.0<1;1,0>:f  {Compacted,$11.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r6.0<1;1,0>:f    {Compacted}
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:f     r107.0<1;1,0>:f   r126.0<1;1,0>:f  {I@1}
(~f0.0) sel (8|M0)               r55.0<1>:f    acc0.0<1;1,0>:f   1.0:f              
        cmp (8|M0)    (gt)f0.0   null<1>:f     (abs)r55.0<1;1,0>:f  10000.0:f            {F@1}
        mov (8|M0)               r114.0<1>:f   (abs)r55.0<1;1,0>:f              {Compacted}
(f0.0)  goto (8|M0)                          L47024                  L47024                
L46640:
        add (8|M0)               acc0.0<1>:f   r55.0<1;1,0>:f    0x3FC90FDB:f              
        mad (8|M0)               r12.0<1>:f    r31.5<0;0>:f      (abs)r55.0<1;0>:f  r31.6<0>:f     
        mad (8|M0)               r8.0<1>:f     r31.5<0;0>:f      acc0.0<1;0>:f     r31.6<0>:f      
        shl (8|M0)               r10.0<1>:d    r12.0<1;1,0>:d    31:w               {Compacted,F@2}
        shl (8|M0)               r6.0<1>:d     r8.0<1;1,0>:d     31:w               {Compacted,F@1}
        add (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     0xCB400000:f               {Compacted}
        add (8|M0)               acc1.0<1>:f   r12.0<1;1,0>:f    0xCB400000:f               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -0.5:f               {Compacted}
        mad (8|M0)               acc2.0<1>:f   (abs)r55.0<1;0>:f  acc1.0<1;0>:f    r31.7<0>:f      
        mad (8|M0)               acc3.0<1>:f   r55.0<1;0>:f      acc0.0<1;0>:f     r31.7<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     acc0.0<1;0>:f     r33.0<0>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     acc0.0<1;0>:f     r33.1<0>:f      
        mad (8|M0)               r7.0<1>:f     acc3.0<1;0>:f     acc0.0<1;0>:f     r33.2<0>:f      
        mad (8|M0)               acc0.0<1>:f   acc2.0<1;0>:f     acc1.0<1;0>:f     r33.0<0>:f      
        mul (8|M0)               r9.0<1>:f     r7.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,F@2}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r33.1<0>:f      
        xor (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     r7.0<1;1,0>:d    {Compacted,I@1}
        mad (8|M0)               acc2.0<1>:f   r33.3<0;0>:f      r9.0<1;0>:f       r33.4<0>:f       {F@2}
        mad (8|M0)               r7.0<1>:f     acc0.0<1;0>:f     acc1.0<1;0>:f     r33.2<0>:f       {I@1}
        mad (8|M0)               acc0.0<1>:f   r33.5<0;0>:f      acc2.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               r13.0<1>:f    r7.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,F@2}
        mad (8|M0)               acc0.0<1>:f   r33.6<0;0>:f      acc0.0<1;0>:f     r9.0<1>:f        {Compacted}
        mad (8|M0)               acc1.0<1>:f   r33.3<0;0>:f      r13.0<1;0>:f      r33.4<0>:f       {F@2}
        mul (8|M0)               acc0.0<1>:f   r9.0<1;1,0>:f     acc0.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   r33.5<0;0>:f      acc1.0<1;0>:f     r13.0<1>:f       {Compacted}
        mad (8|M0)               r108.0<1>:f   r6.0<1;0>:f       acc0.0<1;0>:f     r6.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r33.6<0;0>:f      acc1.0<1;0>:f     r13.0<1>:f       {Compacted}
        xor (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    r7.0<1;1,0>:d    {Compacted}
        mul (8|M0)               acc0.0<1>:f   r13.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (8|M0)               r8.0<1>:f     r10.0<1;0>:f      acc0.0<1;0>:f     r10.0<1>:f       {Compacted,I@1}
        bfn.0x78 (8|M0)          r68.0<1>:ud   r55.0<1;0>:ud     r67.6<0;0>:ud     r8.0<1>:ud       {F@1} // (~s0|~s1)^~s2
        goto (8|M0)                          L47024                  L50040                
L47024:
        join (8|M0)                          L50040                                
L47040:
        bfn.0xF8 (8|M0)          r2.0<1>:ud    r114.0<1;0>:ud    r67.5<0;0>:ud     r33.7<0>:ud      // s0&s1|s2
        shr (8|M0)               r8.0<1>:ud    r114.0<1;1,0>:ud  23:w              
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x63AB:uw              {I@2}
        mach (8|M0)              r6.0<1>:d     r2.0<1;1,0>:d     -28220501:d              
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x63AB:uw             
        mach (8|M0)              r7.0<1>:d     r2.0<1;1,0>:ud    0xFE5163AB:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x9041:uw             
        mach (8|M0)              r9.0<1>:d     r2.0<1;1,0>:d     1011060801:d              
(W)     mov (1|M0)               r3.0<1>:hf    -qnan(0x1E0):hf                             
        addc (8|M0)              r10.0<1>:ud   r9.0<1;1,0>:ud    r7.0<1;1,0>:ud   {AccWrEn,Compacted,I@1}
(W)     mov (1|M0)               r4.0<1>:f     0.5:f                               {Compacted}
        mov (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x9041:uw             
        mach (8|M0)              r12.0<1>:d    r2.0<1;1,0>:ud    0x3C439041:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x9599:uw             
        add (8|M0)               r13.0<1>:d    r12.0<1;1,0>:d    r11.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r14.0<1>:d    r2.0<1;1,0>:d     -614296167:d              
        addc (8|M0)              r15.0<1>:ud   r13.0<1;1,0>:ud   r14.0<1;1,0>:ud  {AccWrEn,Compacted,I@1}
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x9599:uw             
        mach (8|M0)              r17.0<1>:d    r2.0<1;1,0>:ud    0xDB629599:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0xDDC0:uw             
        add (8|M0)               r18.0<1>:d    r17.0<1;1,0>:d    r16.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r7.0<1>:d     r2.0<1;1,0>:d     -181084736:d              
        add (8|M0)               r16.0<1>:d    -r8.0<1;1,0>:d    24:w               {Compacted}
        addc (8|M0)              r19.0<1>:ud   r18.0<1;1,0>:ud   r7.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        and (8|M0)               r16.0<1>:d    r16.0<1;1,0>:d    31:w               {Compacted,I@2}
        mov (8|M0)               r20.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0xDDC0:uw             
        mach (8|M0)              r9.0<1>:d     r2.0<1;1,0>:ud    0xF534DDC0:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x57D1:uw             
        add (8|M0)               r12.0<1>:d    r9.0<1;1,0>:d     r20.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r13.0<1>:d    r2.0<1;1,0>:d     -64530479:d              
        addc (8|M0)              r21.0<1>:ud   r12.0<1;1,0>:ud   r13.0<1;1,0>:ud  {AccWrEn,Compacted,I@1}
        mov (8|M0)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x57D1:uw             
        mach (8|M0)              r14.0<1>:d    r2.0<1;1,0>:ud    0xFC2757D1:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x1529:uw             
        add (8|M0)               r17.0<1>:d    r14.0<1;1,0>:d    r22.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r7.0<1>:d     r2.0<1;1,0>:d     1313084713:d              
        addc (8|M0)              r23.0<1>:ud   r17.0<1;1,0>:ud   r7.0<1;1,0>:ud   {AccWrEn,Compacted,I@1}
        add (8|M0)               r17.0<1>:d    r8.0<1;1,0>:d     -120:w               {Compacted}
        mov (8|M0)               r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x1529:uw             
        mach (8|M0)              r9.0<1>:d     r2.0<1;1,0>:ud    0x4E441529:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x836E:uw             
        add (8|M0)               r18.0<1>:d    r9.0<1;1,0>:d     r24.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r12.0<1>:d    r2.0<1;1,0>:d     -1560706194:d              
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r17.0<1;1,0>:ud   0x1F:uw             
        addc (8|M0)              r25.0<1>:ud   r18.0<1;1,0>:ud   r12.0<1;1,0>:ud  {AccWrEn,Compacted,I@2}
        and (8|M0)               r20.0<1>:d    r17.0<1;1,0>:d    31:w               {Compacted}
        mov (8|M0)               r26.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x836E:uw             
        mach (8|M0)              r13.0<1>:d    r2.0<1;1,0>:ud    0xA2F9836E:ud              {AccWrEn}
(f0.1)  sel (8|M0)               acc2.0<1>:d   r3.0<0;1,0>:w     0:w               {F@2}
        add (8|M0)               r14.0<1>:d    r13.0<1;1,0>:d    r26.0<1;1,0>:d   {Compacted,I@2}
        add3 (8|M0)              r13.0<1>:d    acc2.0<1;0>:d     r8.0<1;0>:d       -120:w              
(f0.1)  sel (8|M0)               r27.0<1>:d    r19.0<1;1,0>:d    r21.0<1;1,0>:d  
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r13.0<1;1,0>:ud   0x1F:uw              {I@2}
(f0.1)  sel (8|M0)               r28.0<1>:d    r15.0<1;1,0>:d    r19.0<1;1,0>:d  
(f0.1)  sel (8|M0)               r18.0<1>:d    r6.0<1;1,0>:d     r10.0<1;1,0>:d  
(f0.1)  sel (8|M0)               r12.0<1>:d    r10.0<1;1,0>:d    r15.0<1;1,0>:d  
(f1.0)  sel (8|M0)               r19.0<1>:d    r3.0<0;1,0>:w     0:w              
(f0.1)  sel (8|M0)               r7.0<1>:d     r23.0<1;1,0>:d    r25.0<1;1,0>:d  
        add3 (8|M0)              r6.0<1>:d     r19.0<1;0>:d      acc2.0<1;0>:d     r17.0<1>:d       {I@2}
(f0.1)  sel (8|M0)               r9.0<1>:d     r21.0<1;1,0>:d    r23.0<1;1,0>:d  
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r6.0<1;1,0>:ud    0x1F:uw              {I@2}
(f0.1)  mov (8|M0)               r14.0<1>:f    r25.0<1;1,0>:f                  
(f1.0)  mov (8|M0)               r14.0<1>:f    r7.0<1;1,0>:f                   
(f1.0)  mov (8|M0)               r7.0<1>:f     r9.0<1;1,0>:f                    {I@2}
(f0.0)  sel (8|M0)               acc2.0<1>:d   r3.0<0;1,0>:w     0:w              
(f1.0)  mov (8|M0)               r9.0<1>:f     r27.0<1;1,0>:f                  
        add3 (8|M0)              r10.0<1>:d    acc2.0<1;0>:d     r19.0<1;0>:d      r13.0<1>:d      
(f1.0)  mov (8|M0)               r27.0<1>:f    r28.0<1;1,0>:f                  
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r10.0<1;1,0>:ud   0x1F:uw              {I@1}
(f0.0)  mov (8|M0)               r14.0<1>:f    r7.0<1;1,0>:f                    {F@3}
(f1.0)  mov (8|M0)               r28.0<1>:f    r12.0<1;1,0>:f                  
(f0.0)  mov (8|M0)               r7.0<1>:f     r9.0<1;1,0>:f                    {F@4}
(f0.0)  mov (8|M0)               r9.0<1>:f     r27.0<1;1,0>:f                   {F@4}
(~f1.0) mov (8|M0)               r18.0<1>:f    r12.0<1;1,0>:f                  
(f1.1)  sel (8|M0)               r15.0<1>:d    r3.0<0;1,0>:w     0:w              
(f0.0)  mov (8|M0)               r27.0<1>:f    r28.0<1;1,0>:f                   {F@4}
(f1.1)  sel (8|M0)               r11.0<1>:d    r7.0<1;1,0>:d     r14.0<1;1,0>:d   {F@4}
(~f0.0) mov (8|M0)               r18.0<1>:f    r28.0<1;1,0>:f                  
(f1.1)  sel (8|M0)               r12.0<1>:d    r9.0<1;1,0>:d     r7.0<1;1,0>:d    {A@3}
(f1.1)  sel (8|M0)               r2.0<1>:d     r27.0<1;1,0>:d    r9.0<1;1,0>:d    {F@2}
        shl (8|M0)               r21.0<1>:d    r11.0<1;1,0>:d    r20.0<1;1,0>:d   {Compacted,I@3}
(f1.1)  sel (8|M0)               r6.0<1>:d     r18.0<1;1,0>:d    r27.0<1;1,0>:d   {F@1}
        shr (8|M0)               r22.0<1>:ud   r12.0<1;1,0>:ud   r16.0<1;1,0>:d   {I@4}
        cmp (8|M0)    (eq)f1.1   null<1>:d     r15.0<1;1,0>:d    -r10.0<1;1,0>:d 
        or (8|M0)                r21.0<1>:d    r21.0<1;1,0>:d    r22.0<1;1,0>:d   {Compacted,I@2}
        shl (8|M0)               r13.0<1>:d    r12.0<1;1,0>:d    r20.0<1;1,0>:d   {Compacted}
        shr (8|M0)               r14.0<1>:ud   r2.0<1;1,0>:ud    r16.0<1;1,0>:d  
(f1.1)  sel (8|M0)               r7.0<1>:d     r11.0<1;1,0>:d    r21.0<1;1,0>:d   {I@3}
        shr (8|M0)               r16.0<1>:ud   r6.0<1;1,0>:ud    r16.0<1;1,0>:d  
        shr (8|M0)               r8.0<1>:ud    r7.0<1;1,0>:ud    29:w               {I@2}
        or (8|M0)                r13.0<1>:d    r13.0<1;1,0>:d    r14.0<1;1,0>:d   {Compacted}
(f1.1)  mov (8|M0)               r13.0<1>:f    r12.0<1;1,0>:f                   {I@1}
        and (8|M0)               r6.0<1>:d     r8.0<1;1,0>:d     1:w               {Compacted}
        shl (8|M0)               r9.0<1>:d     r7.0<1;1,0>:d     2:w               {Compacted}
        shr (8|M0)               acc2.0<1>:ud  r13.0<1;1,0>:ud   30:w               {F@1}
        mov (8|M0)               r24.0<1>:d    -r6.0<1;1,0>:d                   {I@3}
        shl (8|M0)               r20.0<1>:d    r2.0<1;1,0>:d     r20.0<1;1,0>:d   {Compacted}
        bfn.0x1E (8|M0)          r14.0<1>:ud   r9.0<1;0>:ud      acc2.0<1;0>:ud    r24.0<1>:ud      {I@2} // (s0|s1)^s2
        or (8|M0)                r20.0<1>:d    r20.0<1;1,0>:d    r16.0<1;1,0>:d   {Compacted,I@2}
(f1.1)  mov (8|M0)               r20.0<1>:f    r2.0<1;1,0>:f                    {I@1}
        lzd (8|M0)               r2.0<1>:ud    r14.0<1;1,0>:ud                  {F@1}
        shl (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    2:w               {Compacted}
        shr (8|M0)               acc2.0<1>:ud  r20.0<1;1,0>:ud   30:w              
        add (8|M0)               r12.0<1>:d    r2.0<1;1,0>:d     1:w               {Compacted,I@3}
        shl (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    2:w               {Compacted}
        bfn.0x78 (8|M0)          r15.0<1>:ud   r2.0<1;0>:ud      r34.0<0;0>:ud     r34.0<0>:ud      // (~s0|~s1)^~s2
        bfn.0x1E (8|M0)          r11.0<1>:ud   r13.0<1;0>:ud     acc2.0<1;0>:ud    r24.0<1>:ud      {I@5} // (s0|s1)^s2
        and (8|M0)               acc2.0<1>:d   r12.0<1;1,0>:d    31:w               {Compacted,I@4}
        xor (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    r24.0<1;1,0>:d   {Compacted,I@4}
        shr (8|M0)               r16.0<1>:ud   r11.0<1;1,0>:ud   r15.0<1;1,0>:d   {I@3}
        shl (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    acc2.0<1;1,0>:d 
        shl (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    acc2.0<1;1,0>:d 
        shr (8|M0)               r20.0<1>:ud   r20.0<1;1,0>:ud   r15.0<1;1,0>:d   {I@4}
        shl (8|M0)               r10.0<1>:d    r8.0<1;1,0>:d     31:w               {Compacted}
        or (8|M0)                r14.0<1>:d    r14.0<1;1,0>:d    r16.0<1;1,0>:d   {Compacted,I@4}
        or (8|M0)                r8.0<1>:d     r11.0<1;1,0>:d    r20.0<1;1,0>:d   {Compacted,I@3}
        shr (8|M0)               r13.0<1>:ud   r14.0<1;1,0>:ud   9:w               {I@2}
        shl (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    23:w               {Compacted}
        shr (8|M0)               r18.0<1>:ud   r8.0<1;1,0>:ud    9:w               {I@3}
        shl (8|M0)               r9.0<1>:d     r2.0<1;1,0>:d     23:w               {Compacted}
        or (8|M0)                r14.0<1>:d    r14.0<1;1,0>:d    r18.0<1;1,0>:d   {Compacted,I@2}
        add (8|M0)               acc2.0<1>:d   r13.0<1;1,0>:d    -r9.0<1;1,0>:d   {I@2}
        lzd (8|M0)               r16.0<1>:ud   r14.0<1;1,0>:ud                  {I@2}
        add3 (8|M0)              r17.0<1>:d    acc2.0<1;0>:d     r10.0<1;0>:d      r4.0<0>:d       
        add (8|M0)               acc2.0<1>:d   r16.0<1;1,0>:d    1:w               {Compacted,I@2}
        bfn.0x78 (8|M0)          r11.0<1>:ud   r16.0<1;0>:ud     r34.0<0;0>:ud     r34.0<0>:ud      // (~s0|~s1)^~s2
        and (8|M0)               acc2.0<1>:d   acc2.0<1;1,0>:d   31:w              
        shr (8|M0)               r11.0<1>:ud   r8.0<1;1,0>:ud    r11.0<1;1,0>:d   {I@2}
        shl (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    acc2.0<1;1,0>:d 
        add3 (8|M0)              r19.0<1>:d    r2.0<1;0>:d       r16.0<1;0>:d      1:w              
        or (8|M0)                r14.0<1>:d    r14.0<1;1,0>:d    r11.0<1;1,0>:d   {Compacted,I@2}
(W)     mov (1|M0)               r4.0<1>:f     -4.056482e+31:f                               {Compacted}
        mul (8|M0)               acc2.0<1>:f   r17.0<1;1,0>:f    0x3FC90FDA:f              
        shl (8|M0)               r19.0<1>:d    r19.0<1;1,0>:d    23:w               {Compacted,I@2}
        shr (8|M0)               r14.0<1>:ud   r14.0<1;1,0>:ud   9:w               {I@2}
(W)     mov (1|M0)               r9.0<1>:f     1.0:f                               {Compacted}
        mad (8|M0)               acc3.0<1>:f   -acc2.0<1;0>:f    r17.0<1;0>:f      r34.2<0>:f      
        add3 (8|M0)              r14.0<1>:d    r14.0<1;0>:d      -r19.0<1;0>:d     r4.0<0>:d        {A@1}
        shr (8|M0)               r2.0<1>:ud    r7.0<1;1,0>:ud    30:w              
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r17.0<1;0>:f      r34.1<0>:f       {Compacted}
        add3 (8|M0)              r13.0<1>:d    r14.0<1;0>:d      r10.0<1;0>:d      r9.0<0>:d        {A@2}
        add (8|M0)               r45.0<1>:d    r6.0<1;1,0>:d     r2.0<1;1,0>:d    {Compacted,I@2}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r13.0<1;0>:f      r34.2<0>:f       {Compacted,I@2}
        and (8|M0)    (eq)f0.0   null<1>:d     r45.0<1;1,0>:d    1:w               {Compacted,I@1}
        add (8|M0)               r21.0<1>:f    acc2.0<1;1,0>:f   acc3.0<1;1,0>:f 
        add (8|M0)               acc2.0<1>:f   r21.0<1;1,0>:f    -acc2.0<1;1,0>:f {F@1}
        mul (8|M0)               r122.0<1>:f   r21.0<1;1,0>:f    r21.0<1;1,0>:f   {Compacted}
        add (8|M0)               r20.0<1>:f    acc3.0<1;1,0>:f   -acc2.0<1;1,0>:f
(f0.0)  goto (8|M0)                          L49240                  L49240                
L49104:
        mad (8|M0)               acc0.0<1>:f   r67.7<0;0>:f      r122.0<1;0>:f     r30.0<0>:f       {Compacted,F@2}
        mul (8|M0)               acc1.0<1>:f   r21.0<1;1,0>:f    r122.0<1;1,0>:f  {Compacted}
        mad (8|M0)               acc0.0<1>:f   r30.1<0;0>:f      acc0.0<1;0>:f     r122.0<1>:f      {Compacted}
        mad (8|M0)               acc0.0<1>:f   r30.2<0;0>:f      acc0.0<1;0>:f     r122.0<1>:f      {Compacted}
        mad (8|M0)               r16.0<1>:f    r30.3<0;0>:f      acc0.0<1;0>:f     r122.0<1>:f      {Compacted}
        mul (8|M0)               acc0.0<1>:f   r16.0<1;1,0>:f    -acc1.0<1;1,0>:f {F@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r20.0<1;0>:f      r31.3<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   -r20.0<1;0>:f     acc0.0<1;0>:f     r122.0<1>:f     
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r30.4<0>:f      
        add (8|M0)               acc0.0<1>:f   r21.0<1;1,0>:f    -acc0.0<1;1,0>:f
        mov (8|M0)               r40.0<1>:f    -acc0.0<1;1,0>:f                 {Compacted}
        goto (8|M0)                          L49240                  L49496                
L49240:
        join (8|M0)                          L49496                                
L49256:
        mad (8|M0)               acc0.0<1>:f   r30.5<0;0>:f      r122.0<1;0>:f     r30.6<0>:f      
        mov (8|M0)               r6.0<1>:f     (abs)r21.0<1;1,0>:f              {Compacted}
        mad (8|M0)               acc0.0<1>:f   r30.7<0;0>:f      acc0.0<1;0>:f     r122.0<1>:f      {Compacted}
        add (8|M0)               r10.0<1>:d    r6.0<1;1,0>:d     -1050253722:d               {F@2}
        mad (8|M0)               acc0.0<1>:f   r31.0<0;0>:f      acc0.0<1;0>:f     r122.0<1>:f      {Compacted}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r6.0<1;1,0>:ud    0x3F480000:ud             
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r10.0<1;1,0>:ud   0xAE6667:ud              {I@2}
        mad (8|M0)               acc0.0<1>:f   r31.1<0;0>:f      acc0.0<1;0>:f     r122.0<1>:f      {Compacted}
        add (8|M0)               r7.0<1>:d     r6.0<1;1,0>:d     -16777216:d              
        mad (8|M0)               acc0.0<1>:f   r31.2<0;0>:f      acc0.0<1;0>:f     r122.0<1>:f      {Compacted}
        mul (8|M0)               acc1.0<1>:f   r20.0<1;1,0>:f    -r21.0<1;1,0>:f  {Compacted}
(f1.1)  sel (8|M0)               r17.0<1>:f    r7.0<1;1,0>:f     0.0:f               {I@1}
        mul (8|M0)               acc0.0<1>:f   r122.0<1;1,0>:f   acc0.0<1;1,0>:f 
(f1.0)  mov (8|M0)               r17.0<1>:ud   0x3E900000:ud                              {F@2}
        mad (8|M0)               acc0.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r122.0<1>:f     
        mad (8|M0)               acc1.0<1>:f   -r17.0<1;0>:f     r122.0<1;0>:f     r31.3<0>:f       {Compacted,I@1}
        add (8|M0)               acc2.0<1>:f   -r17.0<1;1,0>:f   1.0:f               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -acc1.0<1;1,0>:f
        add (8|M0)               r40.0<1>:f    acc2.0<1;1,0>:f   acc0.0<1;1,0>:f 
L49496:
        join (8|M0)                          L50040                                
L49512:
        shl (8|M0)               r8.0<1>:d     r45.0<1;1,0>:d    30:w               {Compacted}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r114.0<1;1,0>:ud  0x7F7FFFFF:ud             
        bfn.0x78 (8|M0)          r2.0<1>:ud    r8.0<1;0>:ud      r67.6<0;0>:ud     r40.0<1>:ud      {A@1} // (~s0|~s1)^~s2
        and (8|M0)               r97.0<1>:d    r8.0<1;1,0>:d     -2147483648:d              
(~f1.0) sel (8|M0)               r108.0<1>:f   r2.0<1;1,0>:f     qnan(0x0):f               {I@2}
(f0.0)  goto (8|M0)                          L49856                  L49856                
L49600:
        mad (8|M0)               acc0.0<1>:f   r30.5<0;0>:f      r122.0<1;0>:f     r30.6<0>:f      
        mov (8|M0)               r6.0<1>:f     (abs)r21.0<1;1,0>:f              {Compacted}
        mad (8|M0)               acc0.0<1>:f   r30.7<0;0>:f      acc0.0<1;0>:f     r122.0<1>:f      {Compacted}
        add (8|M0)               r10.0<1>:d    r6.0<1;1,0>:d     -1050253722:d               {F@2}
        mad (8|M0)               acc0.0<1>:f   r31.0<0;0>:f      acc0.0<1;0>:f     r122.0<1>:f      {Compacted}
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r6.0<1;1,0>:ud    0x3F480000:ud             
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r10.0<1;1,0>:ud   0xAE6667:ud              {I@2}
        mad (8|M0)               acc0.0<1>:f   r31.1<0;0>:f      acc0.0<1;0>:f     r122.0<1>:f      {Compacted}
        add (8|M0)               r7.0<1>:d     r6.0<1;1,0>:d     -16777216:d              
        mad (8|M0)               acc0.0<1>:f   r31.2<0;0>:f      acc0.0<1;0>:f     r122.0<1>:f      {Compacted}
        mul (8|M0)               acc1.0<1>:f   r20.0<1;1,0>:f    -r21.0<1;1,0>:f  {Compacted}
(f0.1)  sel (8|M0)               r17.0<1>:f    r7.0<1;1,0>:f     0.0:f               {I@1}
        mul (8|M0)               acc0.0<1>:f   r122.0<1;1,0>:f   acc0.0<1;1,0>:f 
(f0.0)  mov (8|M0)               r17.0<1>:ud   0x3E900000:ud                              {F@2}
        mad (8|M0)               acc0.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r122.0<1>:f     
        mad (8|M0)               acc1.0<1>:f   -r17.0<1;0>:f     r122.0<1;0>:f     r31.3<0>:f       {Compacted,I@1}
        add (8|M0)               acc2.0<1>:f   -r17.0<1;1,0>:f   1.0:f               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -acc1.0<1;1,0>:f
        add (8|M0)               r39.0<1>:f    acc2.0<1;1,0>:f   acc0.0<1;1,0>:f 
        goto (8|M0)                          L49856                  L49984                
L49856:
        join (8|M0)                          L49984                                
L49872:
        mad (8|M0)               acc0.0<1>:f   r67.7<0;0>:f      r122.0<1;0>:f     r30.0<0>:f       {Compacted}
        mul (8|M0)               acc1.0<1>:f   r21.0<1;1,0>:f    r122.0<1;1,0>:f  {Compacted}
        mad (8|M0)               acc0.0<1>:f   r30.1<0;0>:f      acc0.0<1;0>:f     r122.0<1>:f      {Compacted}
        mad (8|M0)               acc0.0<1>:f   r30.2<0;0>:f      acc0.0<1;0>:f     r122.0<1>:f      {Compacted}
        mad (8|M0)               r16.0<1>:f    r30.3<0;0>:f      acc0.0<1;0>:f     r122.0<1>:f      {Compacted}
        mul (8|M0)               acc0.0<1>:f   r16.0<1;1,0>:f    -acc1.0<1;1,0>:f {F@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r20.0<1;0>:f      r31.3<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   -r20.0<1;0>:f     acc0.0<1;0>:f     r122.0<1>:f     
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r30.4<0>:f      
        add (8|M0)               r39.0<1>:f    r21.0<1;1,0>:f    -acc0.0<1;1,0>:f
L49984:
        join (8|M0)                          L50040                                
L50000:
        xor (8|M0)               r8.0<1>:d     r55.0<1;1,0>:d    r39.0<1;1,0>:d   {Compacted,F@1}
        bfn.0x96 (8|M0)          r2.0<1>:ud    r8.0<1;0>:ud      r97.0<1;0>:ud     r114.0<1>:ud     {I@1} // s0^s1^s2
(~f1.0) sel (8|M0)               r68.0<1>:f    r2.0<1;1,0>:f     qnan(0x0):f               {I@1}
L50040:
        join (8|M0)                          L50056                                
L50056:
(W)     shl (1|M0)               r2.0<1>:d     r67.4<0;1,0>:d    2:w               {Compacted,F@1}
        shl (8|M0)               r8.0<1>:d     r86.0<1;1,0>:d    6:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.0<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r2.1<1>:d     r4.2<0;1,0>:d     r2.0<0;1,0>:d    {I@3}
        add3 (8|M0)              r6.0<1>:d     r4.2<0;0>:d       r2.0<0;0>:d       r8.0<1>:d        {I@3}
        add3 (8|M0)              r7.0<1>:d     r2.1<0;0>:d       r8.0<1;0>:d       32:w               {I@2}
        send.ugm (8|M0)          r9       r6      null:0  a0.0        0x22804500           {ExBSO,A@2,$12} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.0]
        send.ugm (8|M0)          r17      r7      null:0  a0.0        0x22804500           {ExBSO,A@1,$13} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.3<0;1,0>:d                    {A@1}
        add (8|M0)               r25.0<1>:d    r8.0<1;1,0>:d     32:w               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r80.6<0;1,0>:d    r3.4<0;1,0>:uw  
(W)     and (1|M0)               r2.3<1>:d     r80.1<0;1,0>:d    7:w              
        send.ugm (8|M0)          r26      r8      null:0  a0.0        0x22804500           {ExBSO,$14} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.0]
        send.ugm (8|M0)          r34      r25     null:0  a0.0        0x22804500           {ExBSO,A@3,$15} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               a0.2<1>:ud    r5.2<0;1,0>:d                    {A@1}
(W)     mov (8|M0)               r127.0<1>:ud  r80.0<1;1,0>:ud                  {$1.src}
        mul (8|M0)               r42.0<1>:f    r9.0<1;1,0>:f     r9.0<1;1,0>:f    {Compacted,$12.dst}
        mul (8|M0)               r43.0<1>:f    r10.0<1;1,0>:f    r10.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r44.0<1>:f    r13.0<1;1,0>:f    r13.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r45.0<1>:f    r14.0<1;1,0>:f    r14.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   r17.0<1;1,0>:f    r17.0<1;1,0>:f   {Compacted,$13.dst}
        mul (8|M0)               acc3.0<1>:f   r18.0<1;1,0>:f    r18.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r48.0<1>:f    r21.0<1;1,0>:f    r21.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r6.0<1>:f     r22.0<1;1,0>:f    r22.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r7.0<1>:f     r11.0<1;1,0>:f    r11.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r49.0<1>:f    r15.0<1;1,0>:f    r15.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r50.0<1>:f    r19.0<1;1,0>:f    r19.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r51.0<1>:f    r23.0<1;1,0>:f    r23.0<1;1,0>:f   {Compacted}
        add (8|M0)               r46.0<1>:f    r42.0<1;1,0>:f    acc2.0<1;1,0>:f 
        add (8|M0)               r47.0<1>:f    r43.0<1;1,0>:f    acc3.0<1;1,0>:f 
        add (8|M0)               r48.0<1>:f    r44.0<1;1,0>:f    r48.0<1;1,0>:f   {Compacted,F@7}
        add (8|M0)               r6.0<1>:f     r45.0<1;1,0>:f    r6.0<1;1,0>:f    {Compacted,F@7}
        mul (8|M0)               r52.0<1>:f    r12.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r53.0<1>:f    r16.0<1;1,0>:f    r16.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r54.0<1>:f    r20.0<1;1,0>:f    r20.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r55.0<1>:f    r24.0<1;1,0>:f    r24.0<1;1,0>:f   {Compacted}
        add (8|M0)               r50.0<1>:f    r7.0<1;1,0>:f     r50.0<1;1,0>:f   {Compacted,F@7}
        add (8|M0)               r51.0<1>:f    r49.0<1;1,0>:f    r51.0<1;1,0>:f   {Compacted,F@7}
        add (8|M0)               r46.0<1>:f    r46.0<1;1,0>:f    r48.0<1;1,0>:f   {Compacted,F@7}
        add (8|M0)               r47.0<1>:f    r47.0<1;1,0>:f    r6.0<1;1,0>:f    {Compacted,F@7}
        add (8|M0)               r54.0<1>:f    r52.0<1;1,0>:f    r54.0<1;1,0>:f   {Compacted,F@6}
        add (8|M0)               r55.0<1>:f    r53.0<1;1,0>:f    r55.0<1;1,0>:f   {Compacted,F@6}
        add (8|M0)               acc3.0<1>:f   r50.0<1;1,0>:f    r51.0<1;1,0>:f   {Compacted,F@5}
        add (8|M0)               acc2.0<1>:f   r46.0<1;1,0>:f    r47.0<1;1,0>:f   {Compacted,F@4}
        add (8|M0)               r54.0<1>:f    r54.0<1;1,0>:f    r55.0<1;1,0>:f   {Compacted,F@3}
        add (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   acc3.0<1;1,0>:f 
(W)     mov (8|M0)               r42.0<1>:ud   0x0:ud                             
        add (8|M0)               r42.0<1>:f    acc2.0<1;1,0>:f   r54.0<1;1,0>:f   {Compacted,A@1}
(W)     mach (1|M0)              r44.0<1>:d    r80.6<0;1,0>:d    r3.2<0;1,0>:d   
(W)     mov (4|M0)               r7.0<1>:ud    r42.4<1;1,0>:ud                  {F@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r80.6<0;1,0>:ud   r3.2<0;1,0>:uw  
(W)     add (4|M0)               r43.0<1>:f    r42.0<1;1,0>:f    r7.0<1;1,0>:f    {I@2}
(W)     mach (1|M0)              r46.0<1>:ud   r80.6<0;1,0>:ud   r3.1<0;1,0>:ud   {AccWrEn}
(W)     add (1|M0)               r2.1<1>:f     r43.0<0;1,0>:f    r43.2<0;1,0>:f   {F@1}
(W)     add (1|M0)               r2.2<1>:f     r43.1<0;1,0>:f    r43.3<0;1,0>:f  
(W)     mov (1|M0)               r45.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r3.0<1>:f     r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(W)     shr (1|M0)               r2.1<1>:ud    r80.1<0;1,0>:ud   3:w               {F@1}
(W)     mul (1|M0)               r4.0<1>:f     r3.0<0;1,0>:f     0.0078125:f               {Compacted}
(W)     add (1|M0)               r2.2<1>:d     r45.0<0;1,0>:d    r2.1<0;1,0>:d    {I@1}
(W)     add (1|M0)               r5.0<1>:f     r4.0<0;1,0>:f     1e-06:f               {F@1}
(W)     shl (1|M0)               r4.0<1>:d     r2.2<0;1,0>:d     11:w               {Compacted,A@1}
(W)     math.rsqt (1|M0)         r6.0<1>:f     r5.0<0;1,0>:f                    {$0}
        sync.nop                             null                             {Compacted,$0.dst}
        mul (8|M0)               acc0.0<1>:f   r6.0<0;1,0>:f     r27.0<1;1,0>:f   {Compacted,$14.dst}
        mul (8|M0)               acc1.0<1>:f   r6.0<0;1,0>:f     r29.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   r6.0<0;1,0>:f     r31.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc3.0<1>:f   r6.0<0;1,0>:f     r33.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r48.0<1>:f    r6.0<0;1,0>:f     r35.0<1;1,0>:f   {Compacted,$15.dst}
        mul (8|M0)               r49.0<1>:f    r6.0<0;1,0>:f     r37.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r50.0<1>:f    r6.0<0;1,0>:f     r39.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r51.0<1>:f    r6.0<0;1,0>:f     r41.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r52.0<1>:f    r6.0<0;1,0>:f     r26.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r53.0<1>:f    r6.0<0;1,0>:f     r28.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r54.0<1>:f    r6.0<0;1,0>:f     r30.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r55.0<1>:f    r6.0<0;1,0>:f     r32.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r56.0<1>:f    r6.0<0;1,0>:f     r34.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r57.0<1>:f    r6.0<0;1,0>:f     r36.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r58.0<1>:f    r6.0<0;1,0>:f     r38.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r59.0<1>:f    r6.0<0;1,0>:f     r40.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r60.0<1>:f    r10.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mul (8|M0)               r61.0<1>:f    r12.0<1;1,0>:f    acc1.0<1;1,0>:f 
        mul (8|M0)               acc2.0<1>:f   r14.0<1;1,0>:f    acc2.0<1;1,0>:f 
        mul (8|M0)               r63.0<1>:f    r16.0<1;1,0>:f    acc3.0<1;1,0>:f 
        mul (8|M0)               acc0.0<1>:f   r18.0<1;1,0>:f    r48.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r65.0<1>:f    r20.0<1;1,0>:f    r49.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc3.0<1>:f   r22.0<1;1,0>:f    r50.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r24.0<1;1,0>:f    r51.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r28.0<1>:f    r9.0<1;1,0>:f     r52.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r29.0<1>:f    r11.0<1;1,0>:f    r53.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r32.0<1>:f    r13.0<1;1,0>:f    r54.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r33.0<1>:f    r15.0<1;1,0>:f    r55.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r36.0<1>:f    r17.0<1;1,0>:f    r56.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r37.0<1>:f    r19.0<1;1,0>:f    r57.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r40.0<1>:f    r21.0<1;1,0>:f    r58.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r41.0<1>:f    r23.0<1;1,0>:f    r59.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r6.0<1>:f     r85.0<1;1,0>:f    r60.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r7.0<1>:f     r88.0<1;1,0>:f    r61.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r27.0<1>:f    r90.0<1;1,0>:f    acc2.0<1;1,0>:f 
        mul (8|M0)               r30.0<1>:f    r92.0<1;1,0>:f    r63.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r31.0<1>:f    r94.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mul (8|M0)               r34.0<1>:f    r96.0<1;1,0>:f    r65.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r35.0<1>:f    r100.0<1;1,0>:f   acc3.0<1;1,0>:f 
        mul (8|M0)               r14.0<1>:f    r108.0<1;1,0>:f   acc1.0<1;1,0>:f 
        shl (8|M0)               r10.0<1>:w    r67.0<1;1,0>:w    8:w              
        mul (8|M0)               r18.0<1>:f    r89.0<1;1,0>:f    -acc2.0<1;1,0>:f
        mul (8|M0)               acc0.0<1>:f   r93.0<1;1,0>:f    -acc0.0<1;1,0>:f
        mul (8|M0)               acc3.0<1>:f   r99.0<1;1,0>:f    -acc3.0<1;1,0>:f
        mul (8|M0)               r47.0<1>:f    r68.0<1;1,0>:f    -acc1.0<1;1,0>:f
        mul (8|M0)               acc1.0<1>:f   r84.0<1;1,0>:f    -r60.0<1;1,0>:f  {Compacted}
        mul (8|M0)               acc2.0<1>:f   r87.0<1;1,0>:f    -r61.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r19.0<1>:f    r91.0<1;1,0>:f    -r63.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r23.0<1>:f    r95.0<1;1,0>:f    -r65.0<1;1,0>:f  {Compacted}
        mad (8|M0)               r9.0<1>:f     r6.0<1;0>:f       r28.0<1;0>:f      r84.0<1>:f       {Compacted}
        mad (8|M0)               r12.0<1>:f    r7.0<1;0>:f       r29.0<1;0>:f      r87.0<1>:f       {Compacted}
        mad (8|M0)               r13.0<1>:f    r27.0<1;0>:f      r32.0<1;0>:f      r89.0<1>:f       {Compacted}
        mad (8|M0)               r16.0<1>:f    r30.0<1;0>:f      r33.0<1;0>:f      r91.0<1>:f       {Compacted}
        mad (8|M0)               r17.0<1>:f    r31.0<1;0>:f      r36.0<1;0>:f      r93.0<1>:f       {Compacted}
        mad (8|M0)               r20.0<1>:f    r34.0<1;0>:f      r37.0<1;0>:f      r95.0<1>:f       {Compacted}
        mad (8|M0)               r6.0<1>:f     r35.0<1;0>:f      r40.0<1;0>:f      r99.0<1>:f       {Compacted}
        mad (8|M0)               r7.0<1>:f     r14.0<1;0>:f      r41.0<1;0>:f      r68.0<1>:f       {Compacted}
(W)     add (1|M0)               r2.2<1>:d     r4.5<0;1,0>:d     r4.0<0;1,0>:d    {I@2}
(W)     shl (1|M0)               r5.0<1>:d     r2.3<0;1,0>:d     2:w               {Compacted}
        mad (8|M0)               r39.0<1>:f    acc0.0<1;0>:f     r36.0<1;0>:f      r94.0<1>:f      
        mad (8|M0)               r42.0<1>:f    acc3.0<1;0>:f     r40.0<1;0>:f      r100.0<1>:f     
        mad (8|M0)               r21.0<1>:f    acc1.0<1;0>:f     r28.0<1;0>:f      r85.0<1>:f      
        mad (8|M0)               r24.0<1>:f    acc2.0<1;0>:f     r29.0<1;0>:f      r88.0<1>:f      
        add3 (8|M0)              acc0.0<1>:d   r4.5<0;0>:d       r10.0<1;0>:uw     r4.0<0>:d        {A@2}
        mov (8|M0)               r26.0<2>:hf   r12.0<1;1,0>:f                  
        mad (8|M0)               r30.0<1>:f    r18.0<1;0>:f      r32.0<1;0>:f      r90.0<1>:f       {Compacted}
        mov (8|M0)               r43.0<2>:hf   r13.0<1;1,0>:f                  
        mad (8|M0)               r31.0<1>:f    r19.0<1;0>:f      r33.0<1;0>:f      r92.0<1>:f       {Compacted}
        mad (8|M0)               r34.0<1>:f    r23.0<1;0>:f      r37.0<1;0>:f      r96.0<1>:f       {Compacted}
        mad (8|M0)               r35.0<1>:f    r47.0<1;0>:f      r41.0<1;0>:f      r108.0<1>:f      {Compacted}
        mov (8|M0)               r14.0<2>:hf   r9.0<1;1,0>:f                   
        mov (8|M0)               r22.0<2>:hf   r7.0<1;1,0>:f                   
        mov (8|M0)               r11.0<2>:hf   r16.0<1;1,0>:f                  
        mov (8|M0)               r15.0<2>:hf   r17.0<1;1,0>:f                  
        mov (8|M0)               r18.0<2>:hf   r20.0<1;1,0>:f                  
        mov (8|M0)               r19.0<2>:hf   r6.0<1;1,0>:f                   
        mov (8|M0)               r28.0<2>:hf   r21.0<1;1,0>:f                  
        add3 (8|M0)              r29.0<1>:d    acc0.0<1;0>:d     r5.0<0;0>:d       32:w               {I@2}
        add3 (8|M0)              r12.0<1>:d    acc0.0<1;0>:d     r5.0<0;0>:d       64:w              
        mov (8|M0)               r13.0<2>:hf   r30.0<1;1,0>:f                  
        add3 (8|M0)              r23.0<1>:d    r2.2<0;0>:d       r10.0<1;0>:uw     r5.0<0>:d        {F@7}
        mov (8|M0)               r9.0<2>:hf    r24.0<1;1,0>:f                  
        add3 (8|M0)              r7.0<1>:d     acc0.0<1;0>:d     r5.0<0;0>:d       128:w               {F@7}
        add3 (8|M0)              r16.0<1>:d    acc0.0<1;0>:d     r5.0<0;0>:d       96:w               {F@7}
        mov (8|M0)               r17.0<2>:hf   r39.0<1;1,0>:f                  
        mov (8|M0)               r20.0<2>:hf   r34.0<1;1,0>:f                  
        mov (8|M0)               r6.0<2>:hf    r31.0<1;1,0>:f                  
        mov (8|M0)               r28.1<2>:uw   r14.0<2;1,0>:uw                  {F@6}
        add3 (8|M0)              r21.0<1>:d    acc0.0<1;0>:d     r5.0<0;0>:d       192:w              
        mov (8|M0)               r13.1<2>:uw   r43.0<2;1,0>:uw                  {F@5}
        mov (8|M0)               r30.0<2>:hf   r35.0<1;1,0>:f                  
        mov (8|M0)               r9.1<2>:uw    r26.0<2;1,0>:uw                  {F@5}
        mov (8|M0)               r24.0<2>:hf   r42.0<1;1,0>:f                  
        mov (8|M0)               r17.1<2>:uw   r15.0<2;1,0>:uw                  {F@5}
        mov (8|M0)               r20.1<2>:uw   r18.0<2;1,0>:uw                  {F@4}
        mov (8|M0)               r6.1<2>:uw    r11.0<2;1,0>:uw                  {F@3}
        add3 (8|M0)              r14.0<1>:d    acc0.0<1;0>:d     r5.0<0;0>:d       160:w              
        mov (8|M0)               r30.1<2>:uw   r22.0<2;1,0>:uw                  {F@2}
        add3 (8|M0)              r26.0<1>:d    acc0.0<1;0>:d     r5.0<0;0>:d       224:w              
        mov (8|M0)               r24.1<2>:uw   r19.0<2;1,0>:uw                  {F@1}
        send.ugm (8|M0)          null     r23     r28:1   a0.0        0x22000504           {ExBSO,A@7,$1} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r29     r9:1    a0.0        0x22000504           {ExBSO,A@7,$2} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r12     r13:1   a0.0        0x22000504           {ExBSO,$3} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r16     r6:1    a0.0        0x22000504           {ExBSO,A@5,$4} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r7      r17:1   a0.0        0x22000504           {ExBSO,$5} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r14     r20:1   a0.0        0x22000504           {ExBSO,A@4,$6} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r21     r24:1   a0.0        0x22000504           {ExBSO,A@1,$7} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r26     r30:1   a0.0        0x22000504           {ExBSO,$8} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
(W)     add (1|M0)               r2.2<1>:d     r4.3<0;1,0>:d     r2.0<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r5.1<0;1,0>:d                    {A@1}
        add3 (8|M0)              r11.0<1>:d    r4.3<0;0>:d       r2.0<0;0>:d       r8.0<1>:d       
        add3 (8|M0)              r15.0<1>:d    r2.2<0;0>:d       r8.0<1;0>:d       32:w               {I@3}
(W)     add (1|M0)               r10.5<1>:d    r44.0<0;1,0>:d    r2.1<0;1,0>:d   
(W)     shr (1|M0)               r2.1<1>:ud    r3.2<0;1,0>:ud    1:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r80.6<0;1,0>:ud   r2.2<0;1,0>:uw   {I@1}
        send.ugm (8|M0)          r31      r11     null:0  a0.0        0x22804500           {ExBSO,$9} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.0]
        send.ugm (8|M0)          r47      r15     null:0  a0.0        0x22804500           {ExBSO,$10} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r55      r25     null:0  a0.0        0x22804500           {ExBSO,$11} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$9.dst}
        mul (8|M0)               r9.0<1>:f     r31.0<1;1,0>:f    r31.0<1;1,0>:f   {Compacted,$2.src}
        mul (8|M0)               r6.0<1>:f     r32.0<1;1,0>:f    r32.0<1;1,0>:f   {Compacted,$4.src}
        mul (8|M0)               r7.0<1>:f     r35.0<1;1,0>:f    r35.0<1;1,0>:f   {Compacted,$5.src}
        mul (8|M0)               r12.0<1>:f    r36.0<1;1,0>:f    r36.0<1;1,0>:f   {Compacted,$3.src}
        mul (8|M0)               acc2.0<1>:f   r47.0<1;1,0>:f    r47.0<1;1,0>:f   {Compacted,$10.dst}
        mul (8|M0)               acc3.0<1>:f   r48.0<1;1,0>:f    r48.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r16.0<1>:f    r51.0<1;1,0>:f    r51.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r17.0<1>:f    r52.0<1;1,0>:f    r52.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r18.0<1>:f    r33.0<1;1,0>:f    r33.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r19.0<1>:f    r37.0<1;1,0>:f    r37.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r11.0<1>:f    r49.0<1;1,0>:f    r49.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r15.0<1>:f    r53.0<1;1,0>:f    r53.0<1;1,0>:f   {Compacted}
        add (8|M0)               r13.0<1>:f    r9.0<1;1,0>:f     acc2.0<1;1,0>:f 
        add (8|M0)               r14.0<1>:f    r6.0<1;1,0>:f     acc3.0<1;1,0>:f  {$6.src}
        add (8|M0)               r16.0<1>:f    r7.0<1;1,0>:f     r16.0<1;1,0>:f   {Compacted,F@7}
        add (8|M0)               r17.0<1>:f    r12.0<1;1,0>:f    r17.0<1;1,0>:f   {Compacted,F@7}
        mul (8|M0)               r20.0<1>:f    r34.0<1;1,0>:f    r34.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r21.0<1>:f    r38.0<1;1,0>:f    r38.0<1;1,0>:f   {Compacted,$7.src}
        mul (8|M0)               r22.0<1>:f    r50.0<1;1,0>:f    r50.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r23.0<1>:f    r54.0<1;1,0>:f    r54.0<1;1,0>:f   {Compacted,$1.src}
        add (8|M0)               r11.0<1>:f    r18.0<1;1,0>:f    r11.0<1;1,0>:f   {Compacted,F@7}
        add (8|M0)               r15.0<1>:f    r19.0<1;1,0>:f    r15.0<1;1,0>:f   {Compacted,F@7}
        add (8|M0)               r13.0<1>:f    r13.0<1;1,0>:f    r16.0<1;1,0>:f   {Compacted,F@7}
        add (8|M0)               r14.0<1>:f    r14.0<1;1,0>:f    r17.0<1;1,0>:f   {Compacted,F@7}
        add (8|M0)               r22.0<1>:f    r20.0<1;1,0>:f    r22.0<1;1,0>:f   {Compacted,F@6}
        add (8|M0)               r23.0<1>:f    r21.0<1;1,0>:f    r23.0<1;1,0>:f   {Compacted,F@6}
        add (8|M0)               acc3.0<1>:f   r11.0<1;1,0>:f    r15.0<1;1,0>:f   {Compacted,F@5}
        add (8|M0)               acc2.0<1>:f   r13.0<1;1,0>:f    r14.0<1;1,0>:f   {Compacted,F@4}
        add (8|M0)               r22.0<1>:f    r22.0<1;1,0>:f    r23.0<1;1,0>:f   {Compacted,F@3}
        add (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   acc3.0<1;1,0>:f 
(W)     mov (8|M0)               r6.0<1>:ud    0x0:ud                             
        add (8|M0)               r6.0<1>:f     acc2.0<1;1,0>:f   r22.0<1;1,0>:f   {Compacted,A@1}
        send.ugm (8|M0)          r15      r8      null:0  a0.0        0x22804500           {ExBSO,A@1,$12} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.0]
(W)     mov (4|M0)               r4.0<1>:ud    r6.4<1;1,0>:ud                  
(W)     shl (1|M0)               r12.0<1>:d    r10.5<0;1,0>:d    11:w               {Compacted}
(W)     add (4|M0)               r7.0<1>:f     r6.0<1;1,0>:f     r4.0<1;1,0>:f    {I@2}
(W)     shl (1|M0)               r13.0<1>:d    r2.3<0;1,0>:d     5:w               {Compacted}
(W)     add (1|M0)               r2.4<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.5<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r11.0<1>:d    r4.6<0;1,0>:d     r12.0<0;1,0>:d   {Compacted,I@2}
(W)     add (1|M0)               r3.0<1>:f     r2.4<0;1,0>:f     r2.5<0;1,0>:f    {F@1}
        add3 (8|M0)              acc2.0<1>:d   r4.6<0;0>:d       r10.0<1;0>:uw     r12.0<0>:d      
(W)     mul (1|M0)               r5.0<1>:f     r3.0<0;1,0>:f     0.0078125:f               {Compacted,F@1}
(W)     mov (1|M0)               r13.1<1>:d    r46.0<0;1,0>:d                  
(W)     add (1|M0)               r9.0<1>:f     r5.0<0;1,0>:f     1e-06:f               {F@1}
        add3 (8|M0)              r6.0<1>:d     r11.0<0;0>:d      r10.0<1;0>:uw     r13.0<0>:d       {I@3}
        sync.nop                             null                             {Compacted,F@1}
(W)     math.rsqt (1|M0)         r10.4<1>:f    r9.0<0;1,0>:f                    {$13}
        sync.allwr                           ($11,$13)                
        mul (8|M0)               r26.0<1>:f    r10.4<0;1,0>:f    r56.0<1;1,0>:f   {Compacted,$8.src}
        mul (8|M0)               r27.0<1>:f    r10.4<0;1,0>:f    r58.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r12.0<1>:f    r10.4<0;1,0>:f    r60.0<1;1,0>:f   {Compacted,I@3}
        mul (8|M0)               r28.0<1>:f    r10.4<0;1,0>:f    r62.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r25.0<1>:f    r10.4<0;1,0>:f    r55.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r40.0<1>:f    r10.4<0;1,0>:f    r57.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r41.0<1>:f    r10.4<0;1,0>:f    r59.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r42.0<1>:f    r10.4<0;1,0>:f    r61.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r63.0<1>:f    r48.0<1;1,0>:f    r26.0<1;1,0>:f   {Compacted,F@7}
        mul (8|M0)               r64.0<1>:f    r50.0<1;1,0>:f    r27.0<1;1,0>:f   {Compacted,F@7}
        mul (8|M0)               r65.0<1>:f    r52.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted,F@7}
        mul (8|M0)               r56.0<1>:f    r47.0<1;1,0>:f    r25.0<1;1,0>:f   {Compacted,F@7}
        mul (8|M0)               r57.0<1>:f    r49.0<1;1,0>:f    r40.0<1;1,0>:f   {Compacted,F@7}
        mul (8|M0)               r47.0<1>:f    r99.0<1;1,0>:f    -r65.0<1;1,0>:f  {Compacted,F@3}
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
(W)     shr (1|M0)               r4.0<1>:ud    r80.1<0;1,0>:ud   4:w              
        mul (8|M0)               r7.0<1>:f     r10.4<0;1,0>:f    r16.0<1;1,0>:f   {Compacted,$12.dst}
        mul (8|M0)               r23.0<1>:f    r10.4<0;1,0>:f    r18.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r9.0<1>:f     r10.4<0;1,0>:f    r20.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r24.0<1>:f    r10.4<0;1,0>:f    r22.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r11.0<1>:f    r10.4<0;1,0>:f    r15.0<1;1,0>:f   {Compacted,I@3}
        mul (8|M0)               r29.0<1>:f    r10.4<0;1,0>:f    r17.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r30.0<1>:f    r10.4<0;1,0>:f    r19.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r39.0<1>:f    r10.4<0;1,0>:f    r21.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r43.0<1>:f    r32.0<1;1,0>:f    r7.0<1;1,0>:f    {Compacted,F@7}
        mul (8|M0)               r44.0<1>:f    r34.0<1;1,0>:f    r23.0<1;1,0>:f   {Compacted,F@7}
        mul (8|M0)               r45.0<1>:f    r36.0<1;1,0>:f    r9.0<1;1,0>:f    {Compacted,F@7}
        mul (8|M0)               r46.0<1>:f    r38.0<1;1,0>:f    r24.0<1;1,0>:f   {Compacted,F@7}
        mul (8|M0)               r15.0<1>:f    r54.0<1;1,0>:f    r28.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r22.0<1>:f    r100.0<1;1,0>:f   r65.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r16.0<1>:f    r31.0<1;1,0>:f    r11.0<1;1,0>:f   {Compacted,F@7}
        mul (8|M0)               r17.0<1>:f    r33.0<1;1,0>:f    r29.0<1;1,0>:f   {Compacted,F@7}
        mul (8|M0)               r19.0<1>:f    r96.0<1;1,0>:f    r64.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r20.0<1>:f    r35.0<1;1,0>:f    r30.0<1;1,0>:f   {Compacted,F@7}
        mul (8|M0)               r21.0<1>:f    r37.0<1;1,0>:f    r39.0<1;1,0>:f   {Compacted,F@7}
        mul (8|M0)               r7.0<1>:f     r85.0<1;1,0>:f    r43.0<1;1,0>:f   {Compacted,F@7}
        mul (8|M0)               r9.0<1>:f     r51.0<1;1,0>:f    r41.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r10.0<1>:f    r88.0<1;1,0>:f    r44.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r24.0<1>:f    r53.0<1;1,0>:f    r42.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r18.0<1>:f    r90.0<1;1,0>:f    r45.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r26.0<1>:f    r92.0<1;1,0>:f    r46.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r11.0<1>:f    r94.0<1;1,0>:f    r63.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r30.0<1>:f    r108.0<1;1,0>:f   r15.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r23.0<1>:f    r84.0<1;1,0>:f    -r43.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r27.0<1>:f    r87.0<1;1,0>:f    -r44.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r38.0<1>:f    r95.0<1;1,0>:f    -r64.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r34.0<1>:f    r91.0<1;1,0>:f    -r46.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r31.0<1>:f    r89.0<1;1,0>:f    -r45.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r35.0<1>:f    r93.0<1;1,0>:f    -r63.0<1;1,0>:f  {Compacted}
        mad (8|M0)               r33.0<1>:f    r19.0<1;0>:f      r57.0<1;0>:f      r95.0<1>:f       {Compacted}
        mul (8|M0)               r39.0<1>:f    r68.0<1;1,0>:f    -r15.0<1;1,0>:f  {Compacted}
        mad (8|M0)               r12.0<1>:f    r7.0<1;0>:f       r16.0<1;0>:f      r84.0<1>:f       {Compacted}
        mad (8|M0)               r25.0<1>:f    r10.0<1;0>:f      r17.0<1;0>:f      r87.0<1>:f       {Compacted}
        mad (8|M0)               r28.0<1>:f    r18.0<1;0>:f      r20.0<1;0>:f      r89.0<1>:f       {Compacted}
        mad (8|M0)               r29.0<1>:f    r26.0<1;0>:f      r21.0<1;0>:f      r91.0<1>:f       {Compacted}
        mad (8|M0)               r32.0<1>:f    r11.0<1;0>:f      r56.0<1;0>:f      r93.0<1>:f       {Compacted}
        mad (8|M0)               r7.0<1>:f     r22.0<1;0>:f      r9.0<1;0>:f       r99.0<1>:f       {Compacted}
        mad (8|M0)               r10.0<1>:f    r30.0<1;0>:f      r24.0<1;0>:f      r68.0<1>:f       {Compacted}
        mad (8|M0)               r41.0<1>:f    r47.0<1;0>:f      r9.0<1;0>:f       r100.0<1>:f      {Compacted}
        mad (8|M0)               r36.0<1>:f    r23.0<1;0>:f      r16.0<1;0>:f      r85.0<1>:f       {Compacted}
        mad (8|M0)               r37.0<1>:f    r31.0<1;0>:f      r20.0<1;0>:f      r90.0<1>:f       {Compacted}
        mad (8|M0)               r40.0<1>:f    r35.0<1;0>:f      r56.0<1;0>:f      r94.0<1>:f       {Compacted}
        mad (8|M0)               r19.0<1>:f    r39.0<1;0>:f      r24.0<1;0>:f      r108.0<1>:f      {Compacted}
        mov (8|M0)               r42.0<2>:hf   r12.0<1;1,0>:f                  
        mad (8|M0)               r18.0<1>:f    r27.0<1;0>:f      r17.0<1;0>:f      r88.0<1>:f       {Compacted}
        mad (8|M0)               r26.0<1>:f    r34.0<1;0>:f      r21.0<1;0>:f      r92.0<1>:f       {Compacted}
        mov (8|M0)               r15.0<2>:hf   r28.0<1;1,0>:f                  
        mad (8|M0)               r11.0<1>:f    r38.0<1;0>:f      r57.0<1;0>:f      r96.0<1>:f       {Compacted}
        mov (8|M0)               r22.0<2>:hf   r25.0<1;1,0>:f                  
        mov (8|M0)               r30.0<2>:hf   r29.0<1;1,0>:f                  
        mov (8|M0)               r16.0<2>:hf   r32.0<1;1,0>:f                  
        mov (8|M0)               r20.0<2>:hf   r7.0<1;1,0>:f                   
        mov (8|M0)               r17.0<2>:hf   r33.0<1;1,0>:f                  
        mov (8|M0)               r21.0<2>:hf   r10.0<1;1,0>:f                  
        mov (8|M0)               r23.0<2>:hf   r36.0<1;1,0>:f                  
        mov (8|M0)               r12.0<2>:hf   r37.0<1;1,0>:f                  
        add3 (8|M0)              r27.0<1>:d    acc2.0<1;0>:d     r13.0<0;0>:d      16:w              
        mov (8|M0)               r9.0<2>:hf    r18.0<1;1,0>:f                  
        mov (8|M0)               r24.0<2>:hf   r26.0<1;1,0>:f                  
        add3 (8|M0)              r28.0<1>:d    acc2.0<1;0>:d     r13.0<0;0>:d      20:w              
        mov (8|M0)               r25.0<2>:hf   r40.0<1;1,0>:f                  
        mov (8|M0)               r7.0<2>:hf    r11.0<1;1,0>:f                  
        mov (8|M0)               r10.0<2>:hf   r41.0<1;1,0>:f                  
        mov (8|M0)               r23.1<2>:uw   r42.0<2;1,0>:uw                  {F@7}
        mov (8|M0)               r12.1<2>:uw   r15.0<2;1,0>:uw                  {F@6}
        mov (8|M0)               r9.1<2>:uw    r22.0<2;1,0>:uw                  {F@5}
        mov (8|M0)               r18.0<2>:hf   r19.0<1;1,0>:f                  
        mov (8|M0)               r24.1<2>:uw   r30.0<2;1,0>:uw                  {F@5}
        add3 (8|M0)              r26.0<1>:d    acc2.0<1;0>:d     r13.0<0;0>:d      12:w              
        mov (8|M0)               r25.1<2>:uw   r16.0<2;1,0>:uw                  {F@4}
        mov (8|M0)               r7.1<2>:uw    r17.0<2;1,0>:uw                  {F@3}
        add3 (8|M0)              r11.0<1>:d    acc2.0<1;0>:d     r13.0<0;0>:d      28:w              
        mov (8|M0)               r10.1<2>:uw   r20.0<2;1,0>:uw                  {F@2}
        add3 (8|M0)              r15.0<1>:d    acc2.0<1;0>:d     r13.0<0;0>:d      8:w              
        add3 (8|M0)              r22.0<1>:d    acc2.0<1;0>:d     r13.0<0;0>:d      4:w              
        mov (8|M0)               r18.1<2>:uw   r21.0<2;1,0>:uw                  {F@1}
        add3 (8|M0)              r16.0<1>:d    acc2.0<1;0>:d     r13.0<0;0>:d      24:w              
        send.ugm (8|M0)          null     r6      r23:1   a0.0        0x22000504           {ExBSO,$14} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r22     r9:1    a0.0        0x22000504           {ExBSO,A@3,$15} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r15     r12:1   a0.0        0x22000504           {ExBSO,$0} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r26     r24:1   a0.0        0x22000504           {ExBSO,$1} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r27     r25:1   a0.0        0x22000504           {ExBSO,$2} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r28     r7:1    a0.0        0x22000504           {ExBSO,$3} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r16     r10:1   a0.0        0x22000504           {ExBSO,A@1,$4} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r11     r18:1   a0.0        0x22000504           {ExBSO,$5} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        add3 (8|M0)              r17.0<1>:d    r4.4<0;0>:d       r2.0<0;0>:d       r8.0<1>:d       
(W)     mach (1|M0)              r14.0<1>:ud   r80.6<0;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r6.1<1>:d     15:w                               {$14.src}
(W)     mov (1|M0)               r13.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        shl (8|M0)               r9.0<1>:d     r86.0<1;1,0>:d    8:w               {Compacted,$15.src}
(W)     add (1|M0)               r6.0<1>:d     r13.0<0;1,0>:d    r4.0<0;1,0>:d    {Compacted,I@2}
        bfn.0xEA (8|M0)          r9.0<1>:ud    r9.0<1;0>:ud      r80.1<0;0>:ud     r6.1<0>:ud       {I@2} // s0|s1&s2
        sync.nop                             null                             {Compacted,$3.src}
(W)     shl (1|M0)               r7.0<1>:d     r6.0<0;1,0>:d     12:w               {Compacted,I@2}
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
        shl (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     1:w               {Compacted,I@3}
(W)     add (1|M0)               r7.1<1>:d     r4.7<0;1,0>:d     r7.0<0;1,0>:d    {I@3}
        sync.nop                             null                             {Compacted,$0.src}
        add3 (8|M0)              r12.0<1>:d    r4.7<0;0>:d       r7.0<0;0>:d       r9.0<1>:d        {I@2}
        sync.nop                             null                             {Compacted,$4.src}
        add3 (8|M0)              r16.0<1>:d    r7.1<0;0>:d       r9.0<1;0>:d       32:w               {I@2}
        add3 (8|M0)              r18.0<1>:d    r7.1<0;0>:d       r9.0<1;0>:d       64:w               {$5.src}
        add3 (8|M0)              r19.0<1>:d    r7.1<0;0>:d       r9.0<1;0>:d       96:w              
(W)     add (1|M0)               r7.0<1>:d     r4.4<0;1,0>:d     r2.0<0;1,0>:d    {Compacted}
        add3 (8|M0)              r2.0<1>:d     r7.1<0;0>:d       r9.0<1;0>:d       192:w              
        add3 (8|M0)              r21.0<1>:d    r7.0<0;0>:d       r8.0<1;0>:d       16:w               {I@2}
        send.ugm (8|M0)          r29      r17     null:0  a0.2        0x22403500           {ExBSO,$6} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.2]
        mov (8|M0)               r5.0<1>:hf    r29.0<1;1,0>:f                   {$6.dst}
        mov (8|M0)               r3.0<1>:hf    r30.0<1;1,0>:f                  
        mov (8|M0)               r10.0<1>:hf   r31.0<1;1,0>:f                  
        mov (8|M0)               r11.0<1>:hf   r32.0<1;1,0>:f                  
        mov (8|M0)               r15.0<1>:ud   r5.0<1;1,0>:uw                   {F@4}
        mov (8|M0)               r17.0<1>:ud   r3.0<1;1,0>:uw                   {F@3}
        mov (8|M0)               r6.0<1>:ud    r10.0<1;1,0>:uw                  {F@2}
        mov (8|M0)               r20.0<1>:ud   r11.0<1;1,0>:uw                  {F@1}
        send.ugm (8|M0)          null     r12     r15:1   a0.0        0x22000B04           {ExBSO,A@4,$7} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r16     r17:1   a0.0        0x22000B04           {ExBSO,A@3,$8} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r18     r6:1    a0.0        0x22000B04           {ExBSO,A@2,$9} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r19     r20:1   a0.0        0x22000B04           {ExBSO,A@1,$10} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
        add3 (8|M0)              r5.0<1>:d     r7.1<0;0>:d       r9.0<1;0>:d       128:w              
        add3 (8|M0)              r12.0<1>:d    r7.1<0;0>:d       r9.0<1;0>:d       160:w               {$7.src}
        add3 (8|M0)              r15.0<1>:d    r7.1<0;0>:d       r9.0<1;0>:d       224:w              
        add3 (8|M0)              r17.0<1>:d    r7.0<0;0>:d       r8.0<1;0>:d       32:w               {$8.src}
        send.ugm (8|M0)          r22      r21     null:0  a0.2        0x22403500           {ExBSO,$11} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.2]
        mov (8|M0)               r3.0<1>:hf    r22.0<1;1,0>:f                   {$11.dst}
        mov (8|M0)               r10.0<1>:hf   r23.0<1;1,0>:f                  
        mov (8|M0)               r26.0<1>:hf   r24.0<1;1,0>:f                   {$1.src}
        mov (8|M0)               r11.0<1>:hf   r25.0<1;1,0>:f                  
        sync.nop                             null                             {Compacted,$2.src}
        mov (8|M0)               r27.0<1>:ud   r3.0<1;1,0>:uw                   {F@4}
        sync.nop                             null                             {Compacted,$9.src}
        mov (8|M0)               r6.0<1>:ud    r10.0<1;1,0>:uw                  {F@3}
        mov (8|M0)               r4.0<1>:ud    r26.0<1;1,0>:uw                  {F@2}
        mov (8|M0)               r16.0<1>:ud   r11.0<1;1,0>:uw                  {F@1}
        send.ugm (8|M0)          null     r5      r27:1   a0.0        0x22000B04           {ExBSO,A@4,$12} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r12     r6:1    a0.0        0x22000B04           {ExBSO,A@3,$13} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r2      r4:1    a0.0        0x22000B04           {ExBSO,A@2,$14} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r15     r16:1   a0.0        0x22000B04           {ExBSO,A@1,$15} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
(W)     and (1|M0)               r3.0<1>:d     r80.1<0;1,0>:d    15:w               {Compacted}
        shl (8|M0)               r24.0<1>:d    r86.0<1;1,0>:d    9:w               {Compacted}
        sync.nop                             null                             {Compacted,$12.src}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     1:w               {Compacted,I@2}
        or (8|M0)                acc0.0<1>:d   r24.0<1;1,0>:d    r5.0<0;1,0>:d    {I@1}
        add3 (8|M0)              r4.0<1>:d     r7.1<0;0>:d       acc0.0<1;0>:d     256:w               {$14.src}
        add3 (8|M0)              r11.0<1>:d    r7.1<0;0>:d       acc0.0<1;0>:d     288:w              
        add3 (8|M0)              r3.0<1>:d     r7.1<0;0>:d       acc0.0<1;0>:d     320:w              
        add3 (8|M0)              r5.0<1>:d     r7.1<0;0>:d       acc0.0<1;0>:d     352:w              
        send.ugm (8|M0)          r18      r17     null:0  a0.2        0x22403500           {ExBSO,$0} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.2]
        mov (8|M0)               r10.0<1>:hf   r18.0<1;1,0>:f                   {$0.dst}
        mov (8|M0)               r6.0<1>:hf    r19.0<1;1,0>:f                   {$13.src}
        mov (8|M0)               r12.0<1>:hf   r20.0<1;1,0>:f                  
        mov (8|M0)               r2.0<1>:hf    r21.0<1;1,0>:f                  
        mov (8|M0)               r9.0<1>:ud    r10.0<1;1,0>:uw                  {F@4}
        sync.nop                             null                             {Compacted,$15.src}
        mov (8|M0)               r15.0<1>:ud   r6.0<1;1,0>:uw                   {F@3}
        mov (8|M0)               r16.0<1>:ud   r12.0<1;1,0>:uw                  {F@2}
        mov (8|M0)               r17.0<1>:ud   r2.0<1;1,0>:uw                   {F@1}
        send.ugm (8|M0)          null     r4      r9:1    a0.0        0x22000B04           {ExBSO,A@4,$3} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r11     r15:1   a0.0        0x22000B04           {ExBSO,A@3,$4} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r3      r16:1   a0.0        0x22000B04           {ExBSO,A@2,$5} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r5      r17:1   a0.0        0x22000B04           {ExBSO,A@1,$6} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
        add3 (8|M0)              r18.0<1>:d    r7.0<0;0>:d       r8.0<1;0>:d       48:w              
        add3 (8|M0)              r11.0<1>:d    r7.1<0;0>:d       acc0.0<1;0>:d     384:w               {$4.src}
        add3 (8|M0)              r15.0<1>:d    r7.1<0;0>:d       acc0.0<1;0>:d     480:w              
        add3 (8|M0)              r3.0<1>:d     r7.1<0;0>:d       acc0.0<1;0>:d     416:w               {$5.src}
        add3 (8|M0)              r5.0<1>:d     r7.1<0;0>:d       acc0.0<1;0>:d     448:w               {$6.src}
        send.ugm (8|M0)          r19      r18     null:0  a0.2        0x22403500           {ExBSO,A@5,$1} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.2]
        mov (8|M0)               r10.0<1>:hf   r19.0<1;1,0>:f                   {$1.dst}
        mov (8|M0)               r4.0<1>:hf    r20.0<1;1,0>:f                   {$3.src}
        mov (8|M0)               r6.0<1>:hf    r21.0<1;1,0>:f                  
        mov (8|M0)               r9.0<1>:hf    r22.0<1;1,0>:f                  
        mov (8|M0)               r12.0<1>:ud   r10.0<1;1,0>:uw                  {F@4}
        mov (8|M0)               r2.0<1>:ud    r4.0<1;1,0>:uw                   {F@3}
        mov (8|M0)               r8.0<1>:ud    r6.0<1;1,0>:uw                   {F@2}
        mov (8|M0)               r16.0<1>:ud   r9.0<1;1,0>:uw                   {F@1}
        send.ugm (8|M0)          null     r11     r12:1   a0.0        0x22000B04           {ExBSO,A@4,$10} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r3      r2:1    a0.0        0x22000B04           {ExBSO,A@3,$11} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r5      r8:1    a0.0        0x22000B04           {ExBSO,A@2,$2} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r15     r16:1   a0.0        0x22000B04           {ExBSO,A@1,$7} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
(W)     mov (1|M0)               r10.0<1>:d    r14.0<0;1,0>:d                  
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT} // wr:1+0, rd:0; end of thread
L55432:
(W)     mov (16|M0)              null<1>:ud    0x7327F3BB:ud                             
(W)     mov (16|M0)              null<1>:ud    0x8C035CF8:ud                             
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
